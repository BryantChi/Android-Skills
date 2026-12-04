# 把本 repo 的技能，以及固定版本的 Google 官方 Android Skills，安裝到各 AI agent 的個人層級 skill 目錄。
# 支援 Windows PowerShell 5.1 與 PowerShell 7（已在 Windows 實測；macOS / Linux 上的 PowerShell 7 未實測，這兩個系統建議用 install.sh）。
# 用法：pwsh -File scripts/install.ps1 [-DryRun] [-NoOfficial]
#      （沒有 pwsh 時：powershell -ExecutionPolicy Bypass -File scripts/install.ps1）
#
# 為什麼用「複製」而不是 symlink/junction：
#   只有 Codex 官方文件明寫會跟隨 symlink；其他工具沒有說明，Windows 建 symlink 還需要開發人員模式。
#   複製在所有工具上都能讀到，代價是 repo 更新後要重跑本腳本。
#
# 官方技能的版本固定在 scripts/official-skills.ref（tag 與 commit），每台電腦裝到的內容都相同；
# 下載後會核對 commit，tag 被改指向別的 commit 時不安裝。
param([switch]$DryRun, [switch]$NoOfficial)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$home_ = [Environment]::GetFolderPath('UserProfile')

# 路徑一律用 [IO.Path]::Combine 組合：在 macOS / Linux 的 pwsh 上分隔符號會是 /，不會出現寫死的反斜線
function Join-Parts([string[]]$parts) { [IO.Path]::Combine($parts) }

# 一律安裝：~/.agents/skills 是跨工具慣例目錄（Codex、Copilot、OpenCode、Grok Build、Devin Desktop、Junie、Kiro CLI 等會讀）；
# ~/.claude/skills 給 Claude Code（Claude Code 不讀 ~/.agents/skills）。
$targets = @(
    (Join-Parts @($home_, '.agents', 'skills')),
    (Join-Parts @($home_, '.claude', 'skills'))
)
# 只在該工具已安裝（設定目錄存在）時才安裝，避免替沒用的工具建資料夾
if (Test-Path -LiteralPath (Join-Parts @($home_, '.gemini'))) { $targets += (Join-Parts @($home_, '.gemini', 'config', 'skills')) }  # Antigravity
if (Test-Path -LiteralPath (Join-Parts @($home_, '.cline')))  { $targets += (Join-Parts @($home_, '.cline', 'skills')) }             # Cline

# 本 repo 的技能 = repo 根目錄下含 SKILL.md 的資料夾
$skills = @(Get-ChildItem -LiteralPath $repo -Directory | Where-Object { Test-Path -LiteralPath (Join-Parts @($_.FullName, 'SKILL.md')) })
$ownNames = @{}
foreach ($s in $skills) { $ownNames[$s.Name] = $true }

# ---- 下載官方技能（失敗只警告，仍會安裝本 repo 的技能）----
$official = @()          # 每筆是含 SKILL.md 的資料夾（DirectoryInfo）
$officialNote = '未安裝（-NoOfficial）'
$tmp = $null
try {
    if (-not $NoOfficial) {
        # Get-Content 會自動去掉 CRLF 的 \r，ref 檔不論是哪種換行都能正確讀取
        $refLine = @(Get-Content -LiteralPath (Join-Parts @($repo, 'scripts', 'official-skills.ref')) | Where-Object { $_.Trim() })[0]
        $ref, $commit = $refLine.Trim() -split '\s+'
        if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
            $officialNote = '未安裝：找不到 git'
        } else {
            # 暫存資料夾名稱刻意取短：官方 repo 最深路徑約 155 字元，Windows 預設路徑上限 260 字元
            $tmp = Join-Parts @([IO.Path]::GetTempPath(), ('as-' + [IO.Path]::GetRandomFileName().Substring(0, 8)))
            $src = Join-Parts @($tmp, 'src')
            Write-Host "下載官方 Android Skills $ref ..."
            # git 的進度與錯誤訊息寫在 stderr；Windows PowerShell 5.1 在 Stop 模式下可能把它當成例外，
            # 所以這一段改用 Continue，成功與否只看 $LASTEXITCODE。
            # core.autocrlf=false：保持官方檔案原本的 LF，不受各電腦 git 設定影響，安裝結果才會一致
            # core.longpaths=true：讓 Windows 上的 git 能寫入超過 260 字元的路徑
            $ErrorActionPreference = 'Continue'
            & git -c advice.detachedHead=false clone --quiet --depth 1 --branch $ref `
                -c core.autocrlf=false -c core.longpaths=true `
                https://github.com/android/skills.git $src
            $cloneOk = ($LASTEXITCODE -eq 0)
            $head = if ($cloneOk) { (& git -C $src rev-parse HEAD).Trim() } else { $null }
            $ErrorActionPreference = 'Stop'

            if (-not $cloneOk) {
                $officialNote = '未安裝：無法從 GitHub 下載（檢查網路或 git 設定）'
            } elseif ($head -ne $commit) {
                $officialNote = "未安裝：tag $ref 指向 $head，與 official-skills.ref 記錄的 $commit 不符"
            } else {
                $seen = @{}
                $skipped = @()
                $found = Get-ChildItem -LiteralPath $src -Recurse -Force -File -Filter 'SKILL.md' |
                    Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' } |
                    Sort-Object FullName
                foreach ($f in $found) {
                    $dir = $f.Directory
                    # 與本 repo 技能同名時保留本 repo 版本；官方內部重名時只裝第一個
                    if ($ownNames.ContainsKey($dir.Name)) { $skipped += "$($dir.Name)(與本 repo 同名)"; continue }
                    if ($seen.ContainsKey($dir.Name)) { $skipped += "$($dir.Name)(官方內部重名)"; continue }
                    $seen[$dir.Name] = $true
                    $official += $dir
                }
                $officialNote = "$ref（$($official.Count) 個）"
                if ($skipped.Count -gt 0) { Write-Warning "略過官方技能：$($skipped -join ', ')" }
            }
        }
        if ($officialNote.StartsWith('未安裝')) { Write-Warning "官方技能$officialNote" }
    }

    # 先刪再複製，確保來源已刪除的檔案（例如被移走的 references）不會殘留
    function Copy-Skill($from, $dest) {
        if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
        Copy-Item -LiteralPath $from -Destination $dest -Recurse
    }

    foreach ($target in $targets) {
        Write-Host "== $target"
        if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $target | Out-Null }
        foreach ($skill in $skills) {
            Write-Host "   $($skill.Name)"
            if (-not $DryRun) { Copy-Skill $skill.FullName (Join-Parts @($target, $skill.Name)) }
        }
        foreach ($dir in $official) {
            Write-Host "   $($dir.Name)（官方）"
            if (-not $DryRun) { Copy-Skill $dir.FullName (Join-Parts @($target, $dir.Name)) }
        }
    }
    $suffix = if ($DryRun) { '（DryRun，未寫入）' } else { '' }
    Write-Host "完成：本 repo 技能 $($skills.Count) 個 + 官方技能 $officialNote，裝到 $($targets.Count) 個目錄$suffix"
} finally {
    # 不論成功、失敗或按 Ctrl+C 中斷，都清掉暫存的官方 repo
    if ($tmp -and (Test-Path -LiteralPath $tmp)) { Remove-Item -LiteralPath $tmp -Recurse -Force }
}
