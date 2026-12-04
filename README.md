# Android Skills 技能庫（2026-12）

為資深 Android 工程師設計的跨工具 skill 集合，遵循 [Agent Skills 開放規格](https://agentskills.io/specification)，可在 Claude Code、Codex、Antigravity、OpenCode、GitHub Copilot、Grok Build（原 Cursor）、Devin Desktop（原 Windsurf）、Cline、JetBrains Junie、Kiro 等工具的 CLI 與圖形介面使用（各工具教學見 [ANDROID_SKILLS_GUIDE.md](./ANDROID_SKILLS_GUIDE.md)）。

版本基準統一記錄在 [`android-skill-index/references/versions.md`](./android-skill-index/references/versions.md)（查證日 2026-12-04；AGP 9、targetSdk 36、Kotlin 2.4 等）。

## 📖 閱讀順序

1. **首次使用者** → 看 [`android-skill-index/SKILL.md`](./android-skill-index/SKILL.md) 的 Scenario Router，從場景找技能組合。
2. **找 AI 工具用法** → 看下方「安裝與使用」，以及 [`ANDROID_SKILLS_GUIDE.md`](./ANDROID_SKILLS_GUIDE.md) 的工具教學。
3. **直接載入單一技能** → 在下方表格選擇技能名稱；文件內以 `@skill-name` 表示「參考該技能」。

## 🛠️ 技能列表（17 + 1 導航 = 18 項）

| Skill | 一句話描述 |
|-------|-----------|
| **`android-skill-index`** | 導航中樞，依場景推薦技能組合 |
| **`platform-modernization-2026`** ⏰ | 年度平台升級（AGP 9 內建 Kotlin、KSP2、targetSdk 36、16 KB、Edge-to-Edge、Predictive Back） |
| **`project-bootstrapping`** | 新專案/新模組骨架、Convention Plugins、Version Catalog |
| **`coding-style-conventions`** | Detekt 1.23.8（2.0 alpha） / Ktlint 1.4+、Compose Stability、Code Review Checklist |
| **`dependency-injection-mastery`** | Hilt、Custom Components、Multi-binding、KSP2 |
| **`data-layer-mastery`** | Room（含 Room 3）、Retrofit、Offline-First、Sync Manager、Proto DataStore |
| **`navigation-patterns`** | Navigation 2.x / Navigation 3 選型、Deep Links、Predictive Back、跨模組 Navigator |
| **`ui-ux-engineering`** | Material 3 Expressive、Edge-to-Edge、Adaptive、Compose Stability、a11y |
| **`kotlin-multiplatform`** | KMP、Ktor、SQLDelight、iOS Interop、CMP 決策、AGP 9 的 KMP plugin |
| **`tech-stack-migration`** | View→Compose、RxJava→Flow、Dagger→Hilt、kapt→KSP2 |
| **`legacy-rapid-expansion`** | 舊架構中 Islanding 策略快速建新功能 |
| **`testing-legacy-strategies`** | Characterization、Robolectric、Roborazzi、Compose Preview Screenshot |
| **`crash-monitoring`** | Firebase Crashlytics（BoM 35.x）、主執行緒阻塞 Watchdog、Timber、Play Console 警報聯動 |
| **`observability-strategy`** | SLI/SLO 設計、告警閾值矩陣、event schema、feedback loop（設計層） |
| **`deep-performance-tuning`** | Macrobenchmark、Baseline/Startup Profiles、Perfetto、JankStats、R8 |
| **`release-automation`** | CI Quality Gates、Configuration Cache 9、Fastlane、Play Integrity、Cert Pinning（選用） |
| **`supply-chain-security`** | OSV-Scanner、SBOM、SLSA、Sigstore、Signing & Secrets、License Compliance |

⏰ 標示為「年度更新」skill。

另外，安裝腳本預設會一併安裝 Google 官方的 [Android Skills](https://github.com/android/skills)（42 個，見下方「安裝與使用」）。官方技能負責單一主題的操作步驟（AGP 9 升級、Edge-to-Edge、Navigation 3、R8 規則檢查等），本 repo 的技能負責架構、決策與跨主題流程；兩邊怎麼對應見 [`android-skill-index/references/official-skills.md`](./android-skill-index/references/official-skills.md)。

## 🆕 2026-12 更新紀錄

| 變更 | 說明 |
|------|------|
| 目錄改名為 kebab-case | `android_skill_index` → `android-skill-index` 等全部 17 個。開放規格要求 `name` 只能用小寫英數與連字號、且必須等於目錄名；不符合時 VS Code Copilot、Cursor、Cline、Roo Code 會直接載入失敗 |
| frontmatter 改為規格欄位 | 只保留 `name`、`description`、`metadata`；原本的 `id` / `type` / `next_review` 移入 `metadata`（`legacy-id`、`next-review`），避免上傳 claude.ai / Skills API 時報錯 |
| description 加入使用時機 | 每個 description 都寫「做什麼」與「使用時機」，且不再放版本號 |
| 版本基準集中 | 新增 `android-skill-index/references/versions.md` 為單一來源，各技能不再各自寫死版本 |
| 整合官方 Android Skills | 安裝腳本預設下載固定版本的 [android/skills](https://github.com/android/skills)（v1.0.24）；重疊主題的操作步驟改為引用官方技能，本 repo 只保留架構與決策層 |
| 程式碼實測 | 各技能修正過的程式碼片段都在 AGP 9.5.3 + Kotlin 2.4.21 的最小專案中編譯過（範圍見 versions.md 的「本機實測紀錄」） |
| 內容修正 | Navigation 3 範例改用正確 API、Detekt 版本、Crashlytics 不存在的 API、targetSdk 36 / AGP 9 / 截圖測試等，詳見 git log |

外部引用更新：舊的底線名稱（如 `@android_skill_index`）改為連字號名稱（`@android-skill-index`）。

## 🆕 2026-04 重構紀錄

| 變更 | 從 | 到 |
|------|----|----|
| 改名 + 重新定位 | `observability_first` | `observability-strategy`（指標設計層） |
| 改名 + 收斂職責 | `devops_and_security` | `release-automation`（移出 Secrets/Signing） |
| 強化 + 接收 Secrets | `supply-chain-security` | `supply-chain-security`（職責擴張至 SBOM/SLSA/Sigstore） |
| 新增 | — | `platform-modernization-2026`（年度平台升級） |

外部引用更新：把舊的 `@observability_first` / `@devops_and_security` 改為新名。

## 🚀 安裝與使用

### 一鍵安裝到各工具（個人層級）

需要先裝好 git（用來下載官方技能；沒有 git 時腳本只安裝本 repo 的技能，並顯示警告）。在 repo 根目錄執行：

```powershell
pwsh -File scripts/install.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File scripts/install.ps1
```

```bash
sh scripts/install.sh
```

- 第一個指令：PowerShell 7（Windows 已實測；macOS / Linux 上的 PowerShell 7 沒有實測，這兩個系統建議用第三個指令）。
- 第二個指令：Windows 內建的 PowerShell 5.1（沒裝 PowerShell 7 時用這個）。
- 第三個指令：macOS、Linux、WSL、Git Bash。
- 參數：`-DryRun` / `--dry-run` 只列出會裝什麼、不寫入；`-NoOfficial` / `--no-official` 不安裝官方技能。

腳本做兩件事：

1. 把本 repo 的 17 個技能**複製**到下表的目錄。
2. 從 GitHub 下載 Google 官方 Android Skills，版本固定在 [`scripts/official-skills.ref`](./scripts/official-skills.ref)（目前 v1.0.24，42 個技能），核對 commit 後複製到同一批目錄，最後刪掉下載的暫存資料夾。

repo 或 `official-skills.ref` 更新後重跑即可同步。

用複製而不是 symlink，是因為只有 Codex 官方文件明寫會跟隨 symlink，其他工具沒有說明。

**跨電腦、跨系統的一致性**：

- **版本固定**：官方技能用 tag 加 commit 雙重鎖定，每台電腦裝到同一版。若官方把 tag 改指向別的 commit，腳本會拒絕安裝官方技能並顯示警告。
- **換行固定**：下載時強制 `core.autocrlf=false`（git 的換行轉換設定），不論那台電腦的 git 怎麼設定，官方檔案都保持原本的 LF。2026-12-04 實測：Windows 的 PowerShell 5.1、PowerShell 7、Git Bash，以及 WSL Ubuntu 裝出來的 42 個官方技能逐檔相同。本 repo 自己的技能則是照你 clone 下來的樣子複製（Windows 的 git 預設會把行尾轉成 CRLF，內容相同，只差行尾）。
- **Windows 路徑長度**：Windows 預設路徑上限 260 字元，官方 repo 最深的檔案路徑有 155 字元。腳本下載時對 git 開啟 `core.longpaths`，並放在很短的暫存資料夾，不需要改系統設定。
- **WSL**：WSL 的家目錄（`/home/<使用者>`）和 Windows 的家目錄（`C:\Users\<使用者>`）是兩個不同位置。在 WSL 裡執行只會裝給 WSL 裡的工具；Windows 上的工具要在 Windows 另外執行一次。
- **未實測**：macOS（腳本只用 POSIX sh 與 git、find、cp 等基本指令，沒用到 GNU 專屬參數，但沒有 Mac 可以實際驗證）。
- **不會自動刪除**：官方或本 repo 移除某個技能後，已安裝的舊資料夾不會被自動刪掉，需要手動刪除。
- **同名處理**：官方技能與本 repo 技能同名時保留本 repo 的版本並顯示警告（v1.0.24 沒有同名的情況）。

**其他安裝官方技能的方式**（擇一即可；用這些方式時，安裝本 repo 請加 `-NoOfficial` / `--no-official`，避免同一個技能出現兩份）。這些方式不受 `official-skills.ref` 控制，裝到的版本跟著官方更新：

| 方式 | 指令 | 說明 |
|------|------|------|
| Android CLI | `android skills add --all` | 裝到偵測到的各 agent 目錄；一個都沒偵測到時，裝到 `~/.gemini/antigravity/skills`。更新用 `android skills update --all`。CLI 安裝方式見 [Android CLI 官方頁](https://developer.android.com/tools/agents/android-cli) |
| Claude Code plugin | `/plugin marketplace add android/skills`，再 `/plugin install android-skills@android-skills` | 只給 Claude Code |
| Codex plugin | `codex plugin marketplace add android/skills`，再 `codex plugin add android-skills@android-skills` | 只給 Codex |

**同名技能會不會重複出現**：兩個目錄放的是同一份內容，重複只影響清單顯示，不影響技能行為。各工具官方文件的說法（2026-12-02 查證）：

| 工具 | 同時讀 `~/.agents/skills` 與 `~/.claude/skills`？ | 同名時的行為 |
|------|------|------|
| OpenCode | 是 | 以 `.agents` 那份為準，不會重複 |
| VS Code Copilot | 1.143 起預設的 Copilot harness：否；舊的 Local harness（預計 2027-02 移除）：是 | Local harness 下，文件只寫到 Marketplace 安裝時兩份都會列出 |
| Grok Build（原 Cursor） | 桌面版：是；TUI：否（讀 `~/.grok/skills` 與 `~/.agents/skills`） | 桌面版文件未說明 |
| Codex、Copilot CLI、Devin Desktop、Junie、Gemini CLI | 否，只讀 `.agents` | 不會重複 |

### 專案層級

只想讓某個 Android 專案使用時，把需要的技能資料夾放進該專案的 `.agents/skills/`（多數工具）與 `.claude/skills/`（Claude Code）。

### 呼叫方式

各工具都會依 `description` 自動判斷何時載入；也可以在對話中直接點名技能名稱，例如「用 android-skill-index 幫我規劃舊專案現代化」。Claude Code 另可用 `/android-skill-index` 直接呼叫。

### 不支援 Agent Skills 的工具（Aider 等）

```bash
# 把需要的 skill 檔案直接加進 context
/add data-layer-mastery/SKILL.md
/add observability-strategy/SKILL.md
```

詳細 18+ AI 工具教學請看 [`ANDROID_SKILLS_GUIDE.md`](./ANDROID_SKILLS_GUIDE.md)。
