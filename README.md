# Android Skills 技能庫（2026-12）

為資深 Android 工程師設計的跨工具 skill 集合，遵循 [Agent Skills 開放規格](https://agentskills.io/specification)，可在 Claude Code、Codex、Antigravity、OpenCode、GitHub Copilot、Grok Build（原 Cursor）、Devin Desktop（原 Windsurf）、Cline、JetBrains Junie、Kiro 等工具的 CLI 與圖形介面使用（各工具教學見 [ANDROID_SKILLS_GUIDE.md](./ANDROID_SKILLS_GUIDE.md)）。

版本基準統一記錄在 [`android-skill-index/references/versions.md`](./android-skill-index/references/versions.md)（查證日 2026-12-02；AGP 9、targetSdk 36、Kotlin 2.4 等）。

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
| **`tech-stack-migration`** | View→Compose、RxJava→Flow、Dagger→Hilt、kapt→KSP2（**唯一權威**） |
| **`legacy-rapid-expansion`** | 舊架構中 Islanding 策略快速建新功能 |
| **`testing-legacy-strategies`** | Characterization、Robolectric、Roborazzi、Compose Preview Screenshot |
| **`crash-monitoring`** | Firebase Crashlytics（BoM 35.x）、ANR Watchdog、Timber、Play Console 警報聯動 |
| **`observability-strategy`** | SLI/SLO 設計、告警閾值矩陣、event schema、feedback loop（設計層） |
| **`deep-performance-tuning`** | Macrobenchmark、Baseline/Startup Profiles、Perfetto、JankStats、R8 |
| **`release-automation`** | CI Quality Gates、Configuration Cache 9、Fastlane、Play Integrity、Cert Pinning |
| **`supply-chain-security`** | OSV-Scanner、SBOM、SLSA、Sigstore、Signing & Secrets、License Compliance |

⏰ 標示為「年度更新」skill。

## 🆕 2026-12 更新紀錄

| 變更 | 說明 |
|------|------|
| 目錄改名為 kebab-case | `android_skill_index` → `android-skill-index` 等全部 17 個。開放規格要求 `name` 只能用小寫英數與連字號、且必須等於目錄名；不符合時 VS Code Copilot、Cursor、Cline、Roo Code 會直接載入失敗 |
| frontmatter 改為規格欄位 | 只保留 `name`、`description`、`metadata`；原本的 `id` / `type` / `next_review` 移入 `metadata`（`legacy-id`、`next-review`），避免上傳 claude.ai / Skills API 時報錯 |
| description 加入使用時機 | 每個 description 都寫「做什麼」與「使用時機」，且不再放版本號 |
| 版本基準集中 | 新增 `android-skill-index/references/versions.md` 為單一來源，各技能不再各自寫死版本 |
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

```powershell
pwsh -File scripts/install.ps1            # Windows；加 -DryRun 只列出不寫入
```

```bash
sh scripts/install.sh                     # macOS / Linux；加 --dry-run 只列出不寫入
```

腳本會把 17 個技能**複製**到以下目錄（repo 更新後重跑即可同步）：

| 目錄 | 會讀這個目錄的工具（依各家官方文件，2026-12 查證） |
|------|------|
| `~/.agents/skills/` | Codex、GitHub Copilot（VS Code / CLI）、OpenCode、Grok Build（原 Cursor）、Devin Desktop（原 Windsurf）、JetBrains Junie、Kiro CLI、Open Interpreter、Gemini CLI |
| `~/.claude/skills/` | Claude Code（它不讀 `~/.agents/skills`）；OpenCode、Grok Build、JetBrains AI Assistant 的 Claude Agent、VS Code Copilot 舊的 Local harness 也會讀 |
| `~/.gemini/config/skills/` | Antigravity（`~/.gemini` 存在時才安裝） |
| `~/.cline/skills/` | Cline（`~/.cline` 存在時才安裝） |

用複製而不是 symlink，是因為只有 Codex 官方文件明寫會跟隨 symlink，其他工具沒有說明。

**同名技能會不會重複出現**：兩個目錄放的是同一份內容，重複只影響清單顯示，不影響技能行為。各工具官方文件的說法（2026-12-02 查證）：

| 工具 | 同時讀 `~/.agents/skills` 與 `~/.claude/skills`？ | 同名時的行為 |
|------|------|------|
| OpenCode | 是 | 以 `.agents` 那份為準，不會重複 |
| VS Code Copilot | 1.143 起預設的 Copilot harness：否；舊的 Local harness（預計 2027-02 移除）：是 | Local harness 下，文件只寫到 Marketplace 安裝時兩份都會列出 |
| Grok Build（原 Cursor） | 是 | 文件未說明 |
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
