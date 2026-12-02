# 把本 repo 的技能安裝到各 AI agent 的個人層級 skill 目錄（Windows PowerShell）。
# 用法：pwsh -File scripts/install.ps1 [-DryRun]
#
# 為什麼用「複製」而不是 symlink/junction：
#   只有 Codex 官方文件明寫會跟隨 symlink；其他工具沒有說明，Windows 建 symlink 還需要開發人員模式。
#   複製在所有工具上都能讀到，代價是 repo 更新後要重跑本腳本。
param([switch]$DryRun)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$home_ = [Environment]::GetFolderPath('UserProfile')

# 一律安裝：~/.agents/skills 是跨工具慣例目錄（Codex、Gemini CLI、OpenCode、Copilot、Cursor、Roo Code、Devin/Windsurf 會讀）；
# ~/.claude/skills 給 Claude Code（Claude Code 不讀 ~/.agents/skills）。
$targets = @(
    (Join-Path $home_ '.agents\skills'),
    (Join-Path $home_ '.claude\skills')
)
# 只在該工具已安裝（設定目錄存在）時才安裝，避免替沒用的工具建資料夾
if (Test-Path (Join-Path $home_ '.gemini')) { $targets += (Join-Path $home_ '.gemini\config\skills') }  # Antigravity
if (Test-Path (Join-Path $home_ '.cline'))  { $targets += (Join-Path $home_ '.cline\skills') }          # Cline

# 技能 = repo 根目錄下含 SKILL.md 的資料夾
$skills = Get-ChildItem -Path $repo -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') }

foreach ($target in $targets) {
    Write-Host "== $target"
    if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $target | Out-Null }
    foreach ($skill in $skills) {
        $dest = Join-Path $target $skill.Name
        Write-Host "   $($skill.Name)"
        if ($DryRun) { continue }
        # 先刪再複製，確保 repo 已刪除的檔案（例如被移走的 references）不會殘留
        if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
        Copy-Item -Recurse -Path $skill.FullName -Destination $dest
    }
}
Write-Host "完成：$($skills.Count) 個技能 × $($targets.Count) 個目錄$(if ($DryRun) { '（DryRun，未寫入）' })"
