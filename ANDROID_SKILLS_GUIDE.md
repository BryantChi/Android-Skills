# Android Skills 完整使用教學

這份指南詳細說明如何在各種 AI 工具中使用這 17 個 Android 技能（含 `android-skill-index` 導航技能）。

## 🆕 Latest Updates（2026-12）

- 技能資料夾改為小寫連字號命名（例如 `android_skill_index` → `android-skill-index`），符合 [agentskills.io](https://agentskills.io) 開放規格，各家工具才能正確載入。
- 新增安裝腳本 `scripts/install.ps1`、`scripts/install.sh`，一次裝到各工具的技能目錄；預設一併安裝固定版本的 Google 官方 [Android Skills](https://github.com/android/skills)（v1.0.24，42 個）。
- 與官方技能重疊的主題，操作步驟改為引用官方技能，本 repo 只保留架構與決策層；對照表見 [`official-skills.md`](./android-skill-index/references/official-skills.md)。
- 各工具教學依 2026-12-02 官方文件全面改寫，主要變動：
  - **改名 / 取代**：Cursor → Grok Build、Windsurf → Devin Desktop（Cascade 已移除）、Gemini CLI → Antigravity CLI、Amazon Q Developer → Kiro
  - **停止服務**：Roo Code（2026-05-15）；ChatGPT Custom GPT 將於 2026-12-11 退役
  - **改為原生支援技能**：Open Interpreter（Rust 版）、Open WebUI、JetBrains Junie、Kiro
  - **設定改變**：Codex 不再需要 `[features] skills = true`；Aider 的 `--sonnet` 等捷徑參數已棄用

## 2026-04 重構紀錄

本套 skill 在 2026-04 進行重構：

| 變更 | 從 | 到 |
|------|----|----|
| 改名 + 重新定位 | `observability_first` | `observability-strategy`（指標設計層） |
| 改名 + 收斂職責 | `devops_and_security` | `release-automation`（移出 Secrets/Signing） |
| 強化 + 接收 Secrets | `supply-chain-security` | `supply-chain-security`（內容擴張至 ~250 行） |
| 新增 | — | `platform-modernization-2026`（年度更新，AGP 9 內建 Kotlin / KSP2 / targetSdk 36 / 16 KB） |

外部引用更新：把舊的 `@observability_first` / `@devops_and_security` 改為新名。

版本基準：統一記錄在 [`android-skill-index/references/versions.md`](./android-skill-index/references/versions.md)（查證日 2026-12-04）。

---

## 📚 目錄

1. [Skills 總覽](#skills-總覽)
2. [通用使用原則](#通用使用原則)
3. [安裝技能](#安裝技能)
4. [各 AI 工具教學](#各-ai-工具教學)
   - [三種支援程度](#三種支援程度)
   - [總覽表](#總覽表)
   - [原生支援技能的工具](#原生支援技能的工具)：Claude Code、Codex、GitHub Copilot、Antigravity、Gemini CLI、Grok Build（原 Cursor）、Devin Desktop（原 Windsurf）、Cline、OpenCode、JetBrains、Kiro（原 Amazon Q）、Open Interpreter、Open WebUI
   - [上傳型：網頁版服務](#上傳型網頁版服務)：claude.ai、ChatGPT
   - [不支援技能的工具](#不支援技能的工具)：Aider、LLM CLI、Fabric、Ollama、Google AI Studio
   - [已停止服務：Roo Code](#已停止服務roo-code)
5. [場景導向完整範例](#場景導向完整範例)
6. [進階整合技巧](#進階整合技巧)
7. [常見問題](#常見問題)

---

## Skills 總覽

| # | Skill 名稱 | 用途簡述 | 檔案路徑 |
|---|-----------|---------|---------|
| 1 | `android-skill-index` | 技能導航中心 | `android-skill-index/SKILL.md` |
| 2 | `platform-modernization-2026` ⏰ | 年度平台升級（AGP 9 內建 Kotlin / KSP2 / targetSdk 36 / 16 KB / Edge-to-Edge / Predictive Back） | `platform-modernization-2026/SKILL.md` |
| 3 | `coding-style-conventions` | 代碼規範、Detekt 1.23.8（2.0 alpha） / Ktlint 1.4+ / Compose Stability | `coding-style-conventions/SKILL.md` |
| 4 | `project-bootstrapping` | 專案快速建置、Convention Plugins、Version Catalog | `project-bootstrapping/SKILL.md` |
| 5 | `ui-ux-engineering` | Material 3 Expressive、Edge-to-Edge、Adaptive、a11y | `ui-ux-engineering/SKILL.md` |
| 6 | `dependency-injection-mastery` | Hilt、Custom Components、Multibinding、KSP2 | `dependency-injection-mastery/SKILL.md` |
| 7 | `data-layer-mastery` | Room（含 Room 3）、Retrofit、Offline-First、Sync Manager、Proto DataStore | `data-layer-mastery/SKILL.md` |
| 8 | `navigation-patterns` | Navigation 2.x / Navigation 3 選型、Deep Links、Predictive Back | `navigation-patterns/SKILL.md` |
| 9 | `legacy-rapid-expansion` | 舊專案快速擴充、Islanding | `legacy-rapid-expansion/SKILL.md` |
| 10 | `tech-stack-migration` | View→Compose、Rx→Flow、Dagger→Hilt、kapt→KSP2 | `tech-stack-migration/SKILL.md` |
| 11 | `testing-legacy-strategies` | Characterization、Robolectric、Roborazzi、Compose Preview Screenshot | `testing-legacy-strategies/SKILL.md` |
| 12 | `deep-performance-tuning` | Macrobenchmark、Baseline/Startup Profiles、Perfetto、JankStats、R8 | `deep-performance-tuning/SKILL.md` |
| 13 | `release-automation` | CI Quality Gates、Configuration Cache 9、Fastlane、Play Integrity、Cert Pinning（選用） | `release-automation/SKILL.md` |
| 14 | `crash-monitoring` | Firebase Crashlytics（BoM 35.x）、主執行緒阻塞 Watchdog、Timber、Play Console 警報聯動 | `crash-monitoring/SKILL.md` |
| 15 | `kotlin-multiplatform` | KMP 2.1、Ktor 3.x、SQLDelight 2.x、iOS Interop、CMP 決策 | `kotlin-multiplatform/SKILL.md` |
| 16 | `observability-strategy` | SLI/SLO 設計、告警閾值矩陣、event schema、feedback loop（設計層） | `observability-strategy/SKILL.md` |
| 17 | `supply-chain-security` | OSV-Scanner、SBOM、SLSA、Sigstore、Signing & Secrets、License | `supply-chain-security/SKILL.md` |

⏰ 標示為「年度更新」skill；2027-04 前需重新審視。

---

## 通用使用原則

### 原則 1：Context 管理 (不浪費 Token)

```
❌ 錯誤做法：把 17 個檔案全部丟給 AI
   → Token 浪費、AI 注意力分散、回應品質下降

✅ 正確做法：根據任務只載入 2-3 個相關技能
   → Token 節省、AI 專注、回應精準
```

### 原則 2：使用場景路由 (Scenario Router)

先參考 `android-skill-index/SKILL.md` 選擇技能組合：

| 場景 | 描述 | 建議載入的技能 |
|------|------|--------------|
| A | 從零建立新專案 | `project-bootstrapping` + `coding-style-conventions` + `ui-ux-engineering` |
| B | 舊專案加新功能 | `legacy-rapid-expansion` + `navigation-patterns` + `ui-ux-engineering` |
| C | 舊專案全面現代化 | `testing-legacy-strategies` + `tech-stack-migration` + `dependency-injection-mastery` |
| D | 效能問題排查 | `observability-strategy` + `deep-performance-tuning` + `crash-monitoring` |
| E | App 發布準備 | `release-automation` + `supply-chain-security` + `deep-performance-tuning` + `crash-monitoring` |
| F | 跨平台共享邏輯 | `kotlin-multiplatform` + `data-layer-mastery` + `dependency-injection-mastery` |
| G | AI-assisted CI / Quality Gates | `coding-style-conventions` + `release-automation` + `testing-legacy-strategies` |
| H | Performance-by-default | `deep-performance-tuning` + `project-bootstrapping` + `release-automation` |
| I | Observability-first | `observability-strategy` + `crash-monitoring` + `deep-performance-tuning` |
| J | Supply Chain Security | `supply-chain-security` + `release-automation` |
| K | Compose-first + Interop | `tech-stack-migration` + `ui-ux-engineering` + `legacy-rapid-expansion` |
| L | 多模組治理 | `project-bootstrapping` + `dependency-injection-mastery` + `navigation-patterns` |
| **M** | **版本/平台升級**（新） | `platform-modernization-2026` + `project-bootstrapping` + `tech-stack-migration` |
| **N** | **供應鏈合規**（新） | `supply-chain-security` + `release-automation` |
| **O** | **可觀測性建模**（新） | `observability-strategy` + `crash-monitoring` + `deep-performance-tuning` |

### 原則 3：明確引用章節

```
❌ 模糊指令：
   「幫我優化這段代碼」

✅ 明確指令：
   「請參考 @ui-ux-engineering 中的【Accessibility】章節，
    檢查這個按鈕的 contentDescription 和觸控目標大小」
```

### 原則 4：強制 Checklist 驗收

```
「任務完成後，請逐一對照 @coding-style-conventions 中的 Quick Checklist，
 確認每一項都符合規範」
```

---

## 安裝技能

在本 repo 根目錄執行安裝腳本（需要 git），一次把本 repo 的 17 個技能和 Google 官方的 42 個 Android Skills 複製到各工具會讀的目錄：

```powershell
powershell -ExecutionPolicy Bypass -File scripts/install.ps1
```

```bash
sh scripts/install.sh
```

- 第一個指令給 Windows（PowerShell 5.1 與 7 都可以；有 PowerShell 7 也可用 `pwsh -File scripts/install.ps1`）。
- 第二個指令給 macOS、Linux、WSL、Git Bash。
- 不想裝官方技能時加 `-NoOfficial` / `--no-official`；只想看會裝什麼加 `-DryRun` / `--dry-run`。

腳本會裝到 `~/.agents/skills`、`~/.claude/skills`，以及（該工具已安裝時）`~/.gemini/config/skills`、`~/.cline/skills`。官方技能的版本固定在 `scripts/official-skills.ref`，每台電腦裝到的內容相同。跨系統注意事項（WSL、Windows 路徑長度、換行）與其他安裝官方技能的方式（Android CLI、Claude Code / Codex plugin），見 [README 的安裝說明](./README.md#-安裝與使用)。

**注意**：腳本是「複製」不是「連結」。之後修改了 repo 裡的 SKILL.md，要重跑一次腳本，各工具才會讀到新版。

---

## 各 AI 工具教學

> 查證日 2026-12-02。AI 工具改名、合併、停止服務非常頻繁，每個工具都附官方文件連結；與官方不一致時以官方為準。

### 三種支援程度

| 類型 | 意思 | 怎麼用 |
|------|------|--------|
| **原生支援** | 工具會自己掃描技能目錄，平常只讀每個技能的 `description`（一兩句說明），判斷任務相關時才載入整份 SKILL.md，所以很省 token | 跑完安裝腳本就能用：直接描述任務讓它自動觸發，或手動指定技能 |
| **上傳型** | 網頁版服務，技能要打包上傳到帳號 | 上傳後自動觸發 |
| **不支援** | 工具沒有技能機制 | 把 SKILL.md 當唯讀參考檔或 system prompt 餵進去，一次只餵 2–3 份 |

### 總覽表

| 工具 | 2026-12 現況 | 讀取的個人技能目錄 | 手動指定技能 | 安裝腳本涵蓋 |
|------|-------------|--------------------|--------------|:---:|
| Claude Code | 維護中 | `~/.claude/skills` | `/技能名` | ✅ |
| Codex（CLI / IDE 擴充 / ChatGPT 桌面版） | 維護中；Codex App 於 2026-07-09 併入 ChatGPT 桌面版 | `~/.agents/skills` | `$技能名`、`/skills` | ✅ |
| GitHub Copilot（VS Code / CLI） | 維護中；VS Code 舊 Local harness 預計 2027-02 移除 | `~/.copilot/skills`、`~/.agents/skills` | `/技能名` | ✅ |
| Antigravity（App / IDE / CLI `agy`） | 維護中；已取代 Gemini CLI | `~/.gemini/config/skills` | `/技能名` | ✅ |
| Gemini CLI | 2026-06-18 起由 Antigravity CLI 取代，只剩企業授權與付費 API key 用戶可用 | `~/.gemini/skills`、`~/.agents/skills` | 自動觸發（會跳同意提示） | ✅ |
| Grok Build（原 Cursor） | 2026-11-30 改名 | 桌面版：`~/.agents/skills`、`~/.cursor/skills`、`~/.claude/skills`；TUI：`~/.grok/skills`、`~/.agents/skills` | `/` 選單（TUI：`/技能名`） | ✅ |
| Devin Desktop（原 Windsurf） | 2026-06-02 改名；Cascade 已移除 | `~/.config/devin/skills`、`~/.agents/skills` | `/技能名` | ✅ |
| Cline | 維護中 | `~/.cline/skills`（不讀 `~/.agents`） | `/技能名` | ✅（需 `~/.cline` 已存在） |
| OpenCode | V2 | `~/.config/opencode/skills`、`~/.claude/skills`、`~/.agents/skills` | `@技能ID` | ✅ |
| JetBrains Junie | 維護中 | `~/.junie/skills`、`~/.agents/skills` | `/技能名`、`$技能名` | ✅ |
| JetBrains AI Assistant | 技能只限 Claude Agent 與 Codex 兩個代理 | Claude Agent：`~/.claude/skills`；Codex 代理：`~/.codex/skills` | `$技能名` | 部分 |
| Kiro（原 Amazon Q Developer） | Q Developer IDE 外掛 2027-04-30 停止支援；Q CLI 已改名 Kiro CLI | `~/.kiro/skills`；Kiro CLI 3.7.1+ 也讀 `~/.agents/skills` | `/技能名` | 部分 |
| Open Interpreter | 已改寫為 Rust 版（基於 Codex） | `~/.agents/skills` | 見官方文件 | ✅ |
| Open WebUI | 維護中 | 不讀本機目錄，需匯入 | `$技能名`、`/` 選單 | ❌ 手動匯入 |
| claude.ai | 維護中 | 上傳 ZIP | 自動觸發 | ❌ 手動上傳 |
| ChatGPT | 上傳技能限 Business、Enterprise、Healthcare、Edu；Custom GPT 2026-12-11 退役 | 上傳 | 自動觸發，或 `@技能名` | ❌ 手動上傳 |
| Aider、LLM CLI、Fabric、Ollama、Google AI Studio | 不支援技能 | — | 手動餵檔 | — |
| Roo Code | **2026-05-15 已停止服務** | — | — | — |

---

### 原生支援技能的工具

共通用法：直接描述任務，工具會依 `description` 自動挑技能；想指定時，用該工具的手動指定語法（見總覽表）。不確定該用哪些技能時，先叫 `android-skill-index`。

#### Claude Code

```bash
# macOS / Linux / WSL
curl -fsSL https://claude.ai/install.sh | bash
```

```powershell
# Windows PowerShell
irm https://claude.ai/install.ps1 | iex
```

- **技能目錄**：個人 `~/.claude/skills/`，專案 `.claude/skills/`。Claude Code **不讀** `~/.agents/skills`，所以安裝腳本另外裝一份到這裡。
- **使用**：`/coding-style-conventions 檢查目前開啟的檔案`，或直接描述任務讓它自動觸發。
- **帳號同步**：用同一個帳號登入時，claude.ai 已啟用的技能會自動同步到 `~/.claude/skills/synced/`（v2.1.273 起）。
- **專案規則檔**：`CLAUDE.md`；v2.1.277 起，找不到 `CLAUDE.md` 時會改讀 `AGENTS.md`。
- **官方文件**：<https://code.claude.com/docs/en/skills>

#### Codex（OpenAI）

```bash
# macOS / Linux
curl -fsSL https://chatgpt.com/codex/install.sh | sh
# 或用 npm
npm install -g @openai/codex
```

```powershell
# Windows
powershell -ExecutionPolicy ByPass -c "irm https://chatgpt.com/codex/install.ps1 | iex"
```

- **技能目錄**：個人 `~/.agents/skills/`；專案 `.agents/skills/`（從目前資料夾一路往上找到 repo 根目錄）。
- **使用**：輸入 `$android-skill-index` 提及技能，`/skills` 列出全部技能；也會自動觸發。**已不需要**舊教學的 `[features] skills = true` 設定。
- **介面**：CLI、IDE 擴充（VS Code 等），以及新版 ChatGPT 桌面版裡的 Codex 分頁（原 Codex App 已於 2026-07-09 併入）。
- **專案規則檔**：`AGENTS.md`；全域 `~/.codex/AGENTS.md`。
- **官方文件**：<https://learn.chatgpt.com/docs/build-skills>（舊網址 developers.openai.com/codex 會自動轉到這裡）

#### GitHub Copilot（VS Code / Copilot CLI）

- **安裝**：
  - VS Code：點狀態列的 Copilot 圖示 →「Use AI Features」→ 登入（沒有訂閱會自動加入免費方案）。
  - CLI：`npm install -g @github/copilot`，或 `winget install GitHub.Copilot`、`brew install --cask copilot-cli`。
- **技能目錄**：個人 `~/.copilot/skills/`、`~/.agents/skills/`；專案 `.github/skills/`、`.agents/skills/`（CLI 另外讀 `.claude/skills/`）。
- **VS Code 的轉換期**：1.143 起新工作階段預設用「Copilot harness」（和 Copilot CLI 共用同一套執行環境）。舊的 Local harness 才會讀 `~/.claude/skills`，預計 2027-02 移除；`*.prompt.md` 提示檔在新 harness 不再讀取，要改寫成技能。
- **使用**：自動觸發，或 `/技能名`；CLI 用 `/skills list`、`/skills reload` 管理。
- **專案規則檔**：`.github/copilot-instructions.md`、`AGENTS.md`；只套用到特定檔案的規則放 `.github/instructions/*.instructions.md`，用 `applyTo` 指定範圍。
- **官方文件**：<https://code.visualstudio.com/docs/agents/reference/agent-skills-reference>、<https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-skills>

#### Antigravity（Google）

- **安裝**：App / IDE 從 <https://antigravity.google/download> 下載；CLI（指令 `agy`）：

```bash
# macOS / Linux
curl -fsSL https://antigravity.google/cli/install.sh | bash
```

```powershell
# Windows
irm https://antigravity.google/cli/install.ps1 | iex
```

- **技能目錄**：全域 `~/.gemini/config/skills/`；專案 `.agents/skills/`（舊的 `.agent/skills` 仍相容）。IDE 也相容舊路徑 `~/.gemini/antigravity/skills/`，也就是本指南舊版使用的路徑。
- **使用**：自動觸發，或 `/技能名`；CLI 新增技能後執行 `/skills reload`。
- **專案規則檔**：`AGENTS.md`、`GEMINI.md`、`.agents/rules/*.md`。`rules/` 裡的檔案**必須**有 `trigger` frontmatter，否則會被默默忽略。
- **從 Gemini CLI 遷移**：專案層級的 `.gemini/skills/` 要手動搬到 `.agents/skills/`；舊 extensions 用 `agy plugin import gemini` 轉換。
- **官方文件**：<https://antigravity.google/docs/skills>

#### Gemini CLI（已被 Antigravity CLI 取代）

- **現況**：2026-06-18 起由 Antigravity CLI 取代。Google AI Pro / Ultra 訂閱者與免費個人用戶已不能使用；Gemini Code Assist 企業授權與付費 API key 用戶仍可用。**新使用者請直接用 Antigravity。**
- **技能目錄**：`~/.gemini/skills/` 或 `~/.agents/skills/`；同一層級同名時 `.agents` 優先。
- **使用**：預設啟用；模型要用技能時會跳出同意提示；用 `/skills list|enable|disable|reload` 管理。
- **專案規則檔**：`GEMINI.md`。
- **官方文件**：<https://geminicli.com/docs/cli/skills/>

#### Grok Build（原 Cursor）

- **現況**：SpaceX 於 2026-08-14 完成收購 Cursor（[官方部落格](https://cursor.com/blog/joining-spacex)），2026-11-30 改名 Grok Build（官方論壇公告；cursor.com changelog 頂端也有「Cursor is now Grok Build」橫幅）。桌面版改稱 Grok Build desktop app（文件裡叫 Agents Window）；終端機版本是 Grok Build TUI，原本用 Cursor CLI 的人改用它，指令是 `grok`（安裝腳本也會建立 `agent` 這個別名）。
- **安裝**：
  - 桌面版：<https://cursor.com/download>（查證時頁面文字仍寫 Cursor，尚未跟著改名）
  - TUI（macOS / Linux）：`curl -fsSL https://x.ai/cli/unified/install.sh | bash`
  - TUI（Windows PowerShell）：`irm https://x.ai/cli/unified/install.ps1 | iex`
- **技能目錄**：桌面版和 TUI 讀的目錄不同，**只有 `~/.agents/skills/` 兩邊都讀**（安裝腳本已涵蓋）。
  - 桌面版：個人 `~/.agents/skills/`、`~/.cursor/skills/`，並相容 `~/.claude/skills/`、`~/.codex/skills/`；專案 `.agents/skills/`、`.cursor/skills/`。
  - TUI：個人 `~/.grok/skills/`、`~/.agents/skills/`；專案 `.grok/skills/`。
- **使用**：自動觸發。桌面版在對話框輸入 `/` 從選單挑技能；TUI 用 `/技能名`，`/skills` 開啟管理介面。舊教學的 `@技能名` 寫法官方文件沒有提到。
- **專案規則檔**：兩邊都讀 `AGENTS.md`（專案根目錄與子目錄）。
  - 桌面版：`.cursor/rules/*.mdc`，只認 `.mdc` 副檔名，放 `.md` 會被忽略。
  - TUI：`.grok/rules/*.md`，並相容讀 `.cursor/rules/`、`.claude/rules/` 底下的 `*.md`（不讀 `.mdc`）。
  - 想兩邊共用的規則，最簡單是寫進 `AGENTS.md`。
- **官方文件**：<https://docs.grok.com/build/agents-window/skills>、<https://docs.grok.com/build/agents-window/rules>、<https://docs.grok.com/build/features/skills-plugins-marketplaces>
- **查證限制**：grok.com 的正式改名公告頁在查證時回應 403（拒絕自動存取），改名日期取自官方論壇公告。

#### Devin Desktop（原 Windsurf）

- **現況**：2026-06-02 改名；原本的 Cascade 已在 v3.9.19 移除，改由 Devin Local 擔任代理。指令 `surf` 改為 `devin-desktop`（舊指令仍可用）。
- **安裝**：<https://devin.ai/download>
- **技能目錄**：個人 `~/.config/devin/skills/`、`~/.agents/skills/`；專案 `.devin/skills/`、`.agents/skills/`（舊的 `.windsurf/skills/` 仍會讀）。
- **使用**：自動觸發，或 `/技能名`。
- **專案規則檔**：`AGENTS.md`、`.devin/rules/*.md`（用 frontmatter 的 `trigger` 決定何時套用：`always_on`、`glob`、`model_decision`、`manual`）；舊的 `.windsurf/rules/`、`.windsurfrules` 仍會匯入。
- **官方文件**：<https://docs.devin.ai/desktop/cascade/skills>

#### Cline

- **安裝**：VS Code 擴充商店搜尋「Cline」；CLI 用 `npm install -g cline`，再執行 `cline auth`。
- **技能目錄**：個人 `~/.cline/skills/`（**不讀** `~/.agents/skills`）；專案 `.cline/skills/`、`.claude/skills/`。同名時個人層級優先。
- **安裝腳本提醒**：腳本只在 `~/.cline` 已存在時才裝到 Cline。若輸出沒有列出 `~/.cline/skills`，先手動建立 `~/.cline` 資料夾再重跑。
- **使用**：自動觸發，或 `/技能名`；Skills 面板可以個別開關每個技能。
- **專案規則檔**：`.clinerules/` 資料夾、`AGENTS.md`。
- **官方文件**：<https://docs.cline.bot/features/skills>

#### OpenCode

```bash
curl -fsSL https://opencode.ai/v2/install | bash
# 或
npm install -g @opencode/cli
```

- **現況**：已進入 V2；舊 npm 套件名 `opencode-ai` 已不在官方 README，照舊指令可能裝到 V1。
- **npm 12 注意**：npm 12 預設只執行白名單（`allow-scripts`）內套件的安裝腳本，而 `@opencode/cli` 必須靠 postinstall 腳本完成安裝；被擋下時執行 `opencode` 會出現「postinstall script was not run」。改用 `npm install -g @opencode/cli --allow-scripts=@opencode/cli`，或直接用上面的 curl 安裝。
- **技能目錄**：個人 `~/.config/opencode/skills/`、`~/.claude/skills/`、`~/.agents/skills/`；兩邊有同名技能時以 `.agents` 那份為準。技能 ID 取自資料夾路徑。
- **使用**：自動觸發，或在提示裡寫 `@技能ID`。內建 `plan` agent 只規劃不改檔，用 **Shift+Tab** 切換（或 `/agents`）。
- **專案規則檔**：`AGENTS.md`；沒有時改讀 `CLAUDE.md`。
- **官方文件**：<https://opencode.ai/docs/skills>

#### JetBrains（Junie / AI Assistant）

- **Junie**（JetBrains 的編碼代理，官方建議在 IDE 的 AI Chat 裡選用）：
  - CLI 安裝：`curl -fsSL https://junie.jetbrains.com/install.sh | bash`
  - 技能目錄：`~/.junie/skills/`、`~/.agents/skills/`；專案 `.junie/skills/`、`.agents/skills/`。
  - 使用：自動觸發，或 `/技能名`、`$技能名`。
  - 規則檔：`AGENTS.md`、`.junie/AGENTS.md`。
- **AI Assistant 2026.3**：
  - 技能只支援 Claude Agent 與 Codex 兩個代理。Claude Agent 讀 `~/.claude/skills/`（腳本已涵蓋）；Codex 代理讀 `~/.codex/skills/`（腳本**沒有**裝到這裡，要用時手動複製）。專案層級用 `.agents/skills/`。
  - 使用：自動觸發，或 `$技能名`；在 Settings | Tools | AI Assistant | Skills 管理。
  - 規則檔：`.aiassistant/rules/*.md`。
- **官方文件**：<https://junie.jetbrains.com/docs/agent-skills.html>、<https://www.jetbrains.com/help/ai-assistant/agent-skills.html>

#### Kiro（原 Amazon Q Developer）

- **現況**：Amazon Q Developer 的 IDE 外掛 2027-04-30 停止支援，而且不支援技能；Q Developer CLI 已改名 Kiro CLI（指令 `kiro-cli`，舊版用 `q update` 升級）。
- **安裝 Kiro CLI**（macOS / Linux）：`curl -fsSL https://cli.kiro.dev/install | bash`。官方安裝頁把這行列在 macOS 段落，但腳本本身也支援 Linux。
- **技能目錄**：IDE 與 CLI 都讀 `~/.kiro/skills/`、專案 `.kiro/skills/`，同名時專案層級優先。
  - Kiro CLI 3.7.1 起也讀 `~/.agents/skills/` 與專案 `.agents/skills/`；同一層級同名時 `.kiro` 那份優先。
  - **Kiro IDE 官方文件與 changelog 都沒寫會讀 `~/.agents/skills`**，用 IDE 時請手動複製到 `~/.kiro/skills/`。
- **使用**：自動觸發，或 `/技能名`（名稱後面的文字會當作額外脈絡）。
- **自訂 agent**：官方兩頁文件說法相反。技能頁寫「預設不載入技能，要在 `resources` 加 `skill://` 路徑」；設定參考頁則寫「預設會繼承 steering、技能與 `AGENTS.md`」，可用 `kiro-cli settings chat.disableInheritingDefaultResources true` 關閉。若技能沒被載入，在 agent 的 `resources` 明確加上 `skill://.kiro/skills/**/SKILL.md` 最保險。
- **專案規則檔**：`.kiro/steering/*.md`（全域 `~/.kiro/steering/`）、`AGENTS.md`。舊的 `.amazonq` 資料夾只有 Kiro CLI 官方寫明仍會讀。
- **官方文件**：<https://kiro.dev/docs/skills/>

#### Open Interpreter

- **現況**：主 repo 已改寫為 Rust 版（基於 Codex），原 Python 版移交社群維護。`pip install open-interpreter` 只會裝到 2024 年就停止更新的 0.4.3。
- **安裝**：

```bash
# macOS / Linux
curl -fsSL https://www.openinterpreter.com/install | sh
```

```powershell
# Windows
irm https://www.openinterpreter.com/install.ps1 | iex
```

- **技能目錄**：個人 `~/.agents/skills/`、專案 `.agents/skills/`；也讀 `AGENTS.md`。安裝後輸入 `i` 或 `interpreter` 啟動。
- **官方文件**：<https://github.com/openinterpreter/open-interpreter>

#### Open WebUI（搭配 Ollama 等本地模型）

- **匯入技能**：Workspace > Skills，可匯入 `.md`、`.zip` 或整個資料夾。
- **使用**：在 Workspace > Models 把技能綁定到某個模型；或聊天時輸入 `$`、`/`，或從 + 選單挑技能。
- **注意**：要做到「只在需要時才載入整份技能」，模型必須開啟 native function calling 等功能；沒開的話，選中的技能會整份塞進 system prompt。本地小模型 context 有限，一次只綁 1–2 個技能。
- **官方文件**：<https://docs.openwebui.com/features/workspace/skills>

---

### 上傳型：網頁版服務

#### claude.ai

1. Settings > Capabilities 開啟「Code execution and file creation」（新介面叫「Create and edit files」）。
2. 把技能資料夾壓成 ZIP。ZIP 最上層必須就是技能資料夾，且資料夾名稱要和 `name` 一致：

```powershell
Compress-Archive -Path coding-style-conventions -DestinationPath coding-style-conventions.zip
```

3. Customize > Skills →「+」→「Create skill」→「Upload a skill」，選擇 ZIP。

- 所有方案（Free、Pro、Max、Team、Enterprise 等）都可用，上傳後自動觸發。
- 本 repo 的 frontmatter 只用規格允許的欄位，符合上傳要求。
- 用同一帳號登入的 Claude Code 會自動同步已啟用的技能。
- **官方文件**：<https://support.claude.com/en/articles/12512180-use-skills-in-claude>

#### ChatGPT

- **上傳技能**：側邊欄 Plugins → Skills 分頁 → Add → Upload from your computer。上傳後會先掃描，結果可能是「Needs Review」或「Blocked」。
- **適用方案**：說明中心列的是 Business、Enterprise、Healthcare、Edu，沒有列 Plus、Pro（Plugins 目錄本身則各方案都有）。
- **使用**：ChatGPT 會自動挑選技能，也可以輸入 `@` 手動選。
- **哪些介面能用**：官方文件分兩種情況寫，不是互相矛盾：
  - 「單獨技能」（learn.chatgpt.com 的寫法）：只在 ChatGPT 桌面版、Codex CLI 與 IDE 擴充可用。
  - 包進 plugin 的技能：網頁、桌面、手機版都能用。
  - 從網頁側邊欄上傳到工作區的技能，能不能在網頁和手機直接用，說明中心只寫「依產品與介面而異」，沒有明說。要確保各介面都能用，就把技能包成 plugin。
- **Custom GPT 將於 2026-12-11 退役**（FedRAMP 與核准延期的 Enterprise 工作區延到 2027-02-28）。舊教學「用 Custom GPT 模擬技能」的做法已不適用；官方遷移方式是轉成 plugin，GPT 的 instructions 會變成 plugin 裡的一個技能。
- **官方文件**：<https://help.openai.com/en/articles/20001066-skills-in-chatgpt>、<https://help.openai.com/en/articles/20001519-custom-gpt-retirement-and-migration-faq>

---

### 不支援技能的工具

原則：只餵當下需要的 2–3 份 SKILL.md，並以「唯讀」方式提供，避免 AI 去改技能檔。

#### Aider

```bash
# 安裝
python -m pip install aider-install
aider-install

# 啟動時以唯讀方式載入技能
aider --model sonnet \
  --read ~/.agents/skills/testing-legacy-strategies/SKILL.md \
  --read ~/.agents/skills/tech-stack-migration/SKILL.md
```

- **對話中追加技能**：`/read ~/.agents/skills/coding-style-conventions/SKILL.md`（唯讀）。`/add` 是加入「可編輯」的檔案，用在要修改的程式碼，不要用來載入技能。
- **每次都自動載入**：在 `.aider.conf.yml` 寫 `read: [<技能路徑>/coding-style-conventions/SKILL.md]`。Aider 不會自動讀 `AGENTS.md`，也要用 `read:` 指定。
- **模型參數**：`--sonnet`、`--opus`、`--4o`、`--deepseek` 這類捷徑已棄用（而且仍指向舊模型），改用 `--model sonnet`、`--model opus`。
- **官方文件**：<https://aider.chat/docs/usage/conventions.html>

#### LLM CLI（simonw/llm）

```bash
pipx install llm
llm install llm-anthropic     # 舊外掛名 llm-claude-3 已封存

# 技能當 system prompt，程式碼當附加內容
llm --sf ~/.agents/skills/coding-style-conventions/SKILL.md \
    -f app/src/main/kotlin/com/example/UserRepository.kt \
    "依照規範 review 這個檔案，只列出不符合的地方"
```

- `--sf`（system fragment）把檔案當 system prompt；`-f` 把檔案當一般內容附加，可以重複多次；`-s` 只接受直接寫的字串，不能放檔案。
- 用 uv、pipx、brew 升級 llm 會清掉用 `llm install` 裝的外掛，官方建議改用 `llm install -U llm` 升級。
- **官方文件**：<https://llm.datasette.io/en/stable/usage.html>

#### Fabric

- **安裝**：`brew install fabric-ai`（裝好的指令名是 `fabric-ai`，可加 `alias fabric='fabric-ai'`）、`winget install danielmiessler.Fabric`。
- **把技能做成自訂 pattern**（pattern 是 Fabric 的提示詞範本）：先執行 `fabric --setup`，在 Tools 選單的 Custom Patterns 指定一個目錄，再把 SKILL.md 複製成該目錄下的 `system.md`：

```bash
mkdir -p ~/my-custom-patterns/android-review
cp ~/.agents/skills/coding-style-conventions/SKILL.md ~/my-custom-patterns/android-review/system.md
cat app/src/main/kotlin/com/example/UserRepository.kt | fabric --pattern android-review
```

- 自訂 pattern 不會被 `--updatepatterns` 覆蓋，同名時優先於內建 pattern。
- **官方文件**：<https://github.com/danielmiessler/Fabric>

#### Ollama

Ollama 本身不支援技能，有三種用法：

1. **搭配 Open WebUI**（原生支援技能，見上方）。
2. **讓支援技能的工具改用 Ollama 的模型**：`ollama launch` 可讓 Claude Code、Codex、OpenCode 等工具使用本地模型，技能仍由那些工具載入。
3. **用 Modelfile 做專用模型**：把一份 SKILL.md 的內容寫進 `SYSTEM`。

```
FROM <模型名稱>
SYSTEM """
（貼上 coding-style-conventions/SKILL.md 的內容）
"""
```

```bash
ollama create android-review -f ./Modelfile
ollama run android-review
```

- **官方文件**：<https://docs.ollama.com/modelfile>

#### Google AI Studio

- 不支援技能。把 SKILL.md 的內容貼到右上角 Run settings 面板的 System Instructions。
- **官方文件**：<https://aistudio.google.com/docs/ai-studio-quickstart>

---

### 已停止服務：Roo Code

Roo Code 的 VS Code 擴充於 2026-05-15 停止服務，官方 GitHub repo 已封存。官方建議改用 Cline 或社群分支 ZooCode。改用 Cline 時，技能目錄是 `~/.cline/skills/`（見上方 Cline 段落）。

---

## 場景導向完整範例

以下提示詞在任何原生支援技能的工具都能用。寫成 `/技能名` 的地方代表「手動指定技能」，請換成你的工具的語法：

- Claude Code、Copilot、Antigravity、Devin Desktop、Cline、Junie、Kiro：`/技能名`
- Codex：`$技能名`
- OpenCode：`@技能ID`
- Grok Build：輸入 `/` 從選單挑

工具支援自動觸發時，也可以不指定技能，直接描述任務。

### 場景 A：從零建立新專案

#### 在原生支援技能的工具中

```
Step 1: 規劃
/android-skill-index 我要建立一個新的電商 App，
需要 Auth、Product、Cart、Checkout 四個功能，
請告訴我應該使用哪些技能和步驟

Step 2: 專案骨架
/project-bootstrapping 請建立完整的專案結構，包含：
- build-logic/ 目錄
- Convention Plugins（android-library、compose-feature）
- Version Catalog
- 模組結構

Step 3: 規範設定
/coding-style-conventions 請設定：
- Detekt 配置
- Ktlint 配置
- .editorconfig

Step 4: Design System
/ui-ux-engineering 請建立基礎 Design System：
- Color Scheme（Light / Dark）
- Typography
- Spacing Tokens
- 基礎 Components

Step 5: 驗收
請對照所有使用到的技能的 Quick Checklist，確認專案設定完整
```

#### 使用 Aider

```bash
# 啟動
aider --model sonnet \
  --read ~/.agents/skills/android-skill-index/SKILL.md \
  --read ~/.agents/skills/project-bootstrapping/SKILL.md \
  --read ~/.agents/skills/coding-style-conventions/SKILL.md \
  --read ~/.agents/skills/ui-ux-engineering/SKILL.md

# 執行
我要建立一個電商 App 專案，請依照載入的技能：
1. 先依照 project-bootstrapping 建立專案骨架
2. 再依照 coding-style-conventions 設定 linter
3. 最後依照 ui-ux-engineering 建立 Design System

請建立所有必要的檔案
```

---

### 場景 C：舊專案現代化

#### 使用 Aider

```bash
# Step 1: 啟動
aider --model sonnet \
  --read ~/.agents/skills/testing-legacy-strategies/SKILL.md \
  --read ~/.agents/skills/tech-stack-migration/SKILL.md \
  --read ~/.agents/skills/coding-style-conventions/SKILL.md

# Step 2: 分析目標
/add app/src/main/kotlin/legacy/PaymentManager.kt

請分析這個類別：
1. 列出所有公開方法
2. 識別使用的 RxJava 操作
3. 找出潛在的問題點

# Step 3: 建立測試
/add app/src/test/kotlin/legacy/PaymentManagerTest.kt

依照 testing-legacy-strategies 的 Characterization Tests 指南，
為 PaymentManager 的每個公開方法建立測試

# Step 4: 執行測試
/run ./gradlew test --tests "*PaymentManagerTest*"

# Step 5: 遷移
測試通過了。現在依照 tech-stack-migration：
1. 將 Observable 改為 Flow
2. 將 subscribe 改為 collect
3. 處理錯誤使用 catch

# Step 6: 再次測試
/run ./gradlew test --tests "*PaymentManagerTest*"

# Step 7: 程式碼風格
依照 coding-style-conventions 的 Quick Checklist 檢查最終程式碼
```

---

### 場景 G：AI-assisted CI / Quality Gates

#### 使用 Aider

```bash
# Step 1: 啟動並載入技能
aider --model sonnet \
  --read ~/.agents/skills/coding-style-conventions/SKILL.md \
  --read ~/.agents/skills/release-automation/SKILL.md \
  --read ~/.agents/skills/testing-legacy-strategies/SKILL.md

# Step 2: 建立 CI Gate
請建立 CI Gate：lint、detekt、unit test、assemble

# Step 3: 驗收
請對照三份技能的 Quick Checklist 驗收
```

---

### 場景 H：Performance-by-default

#### 在原生支援技能的工具中

```
Step 1: 設定效能基準
/deep-performance-tuning 請建立 Baseline Profile 與 Macrobenchmark

Step 2: 新專案預設
/project-bootstrapping 請將效能量測流程納入專案骨架

Step 3: CI Gate
/release-automation 將效能門檻納入 CI Gate
```

---

### 場景 I：Observability-first

#### 在原生支援技能的工具中

```
Step 1: 指標與事件
/observability-strategy 請定義關鍵流程與事件欄位

Step 2: Crash / ANR
/crash-monitoring 建立 Crashlytics 與 ANR 告警

Step 3: 效能指標
/deep-performance-tuning 加入效能量測與回歸規則
```

---

### 場景 J：Supply Chain Security

#### 使用 Aider

```bash
# Step 1: 依賴治理
aider --model sonnet \
  --read ~/.agents/skills/supply-chain-security/SKILL.md \
  --read ~/.agents/skills/release-automation/SKILL.md

# Step 2: SCA + Gate
請建立依賴掃描與風險門檻，納入 CI
```

---

### 場景 K：Compose-first + Legacy Interop

#### 在原生支援技能的工具中

```
Step 1: 互通策略
/tech-stack-migration 請設計 Compose / View 共存策略

Step 2: UI 規範
/ui-ux-engineering 建立 Design System 與 a11y 驗收

Step 3: 舊專案橋接
/legacy-rapid-expansion 設計 Bridge 與 Feature Toggle
```

---

### 場景 L：多模組擴展與導航治理

#### 在原生支援技能的工具中

```
Step 1: 模組骨架
/project-bootstrapping 請規劃模組與 Convention Plugins

Step 2: DI 邊界
/dependency-injection-mastery 建立 API / impl 分離

Step 3: 導航治理
/navigation-patterns 設計跨模組導航介面
```

---

## 進階整合技巧

以下範例用 LLM CLI（見上方「不支援技能的工具」）呼叫模型，每次執行都會產生 API 費用。

### 1. Git Pre-commit Hook

```bash
#!/bin/bash
# .git/hooks/pre-commit
# 對 staged 的 Kotlin 檔案做 AI review。
# 只會印出意見，不會擋下 commit：llm 只有執行失敗才回傳非 0，不會因為「發現問題」而失敗。
SKILL=~/.agents/skills/coding-style-conventions/SKILL.md
STAGED=$(git diff --cached --name-only --diff-filter=ACM | grep '\.kt$')

for file in $STAGED; do
  echo "== AI review: $file"
  llm --sf "$SKILL" -f "$file" "依照規範快速檢查，只回報嚴重問題"
done
```

### 2. VS Code Task

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Android: Code Review",
      "type": "shell",
      "command": "llm --sf ${userHome}/.agents/skills/coding-style-conventions/SKILL.md -f ${file} '依照規範 Review 程式碼'",
      "problemMatcher": []
    },
    {
      "label": "Android: Generate Tests",
      "type": "shell",
      "command": "aider --model sonnet --read ${userHome}/.agents/skills/testing-legacy-strategies/SKILL.md ${file} --message '為這個類別生成 Characterization Tests'",
      "problemMatcher": []
    }
  ]
}
```

### 3. PowerShell 函數（Windows）

```powershell
# 放進 $PROFILE
function Invoke-AndroidReview {
    param([string]$FilePath)
    $skill = "$env:USERPROFILE\.agents\skills\coding-style-conventions\SKILL.md"
    llm --sf $skill -f $FilePath "依照規範 Review 程式碼"
}

Set-Alias -Name android-review -Value Invoke-AndroidReview
```

---

## 常見問題

### Q1：Token 不夠怎麼辦？
- 原生支援技能的工具平常只讀 `description`，需要時才載入整份 SKILL.md，本身就很省 token。
- 不支援技能的工具，一次只餵 2–3 份；用 `android-skill-index` 的場景路由挑組合。
- Aider 用 `--read` / `/read`（唯讀）載入技能，不要用 `/add`。

### Q2：AI 沒有遵循規範怎麼辦？
- 在指令最後加上：「請逐一對照 Quick Checklist」。
- 分步驟執行，每一步都驗證。
- 明確指定要參考的章節。

### Q3：如何更新技能內容？
1. 編輯 repo 裡對應的 SKILL.md（建議用 Git 追蹤變更）。
2. 重跑安裝腳本：腳本是「複製」，各工具目錄裡的副本不會自動更新。
3. claude.ai、ChatGPT、Open WebUI 這類上傳型服務，要重新上傳。

### Q4：哪個工具最推薦？
- **Claude 使用者**：Claude Code
- **OpenAI 使用者**：Codex（CLI 或 ChatGPT 桌面版的 Codex 分頁）
- **GitHub / VS Code 使用者**：GitHub Copilot
- **Google 使用者**：Antigravity（Gemini CLI 已被取代）
- **JetBrains 使用者**：Junie
- **圖形化 AI IDE**：Grok Build（原 Cursor）、Devin Desktop（原 Windsurf）、Cline
- **開源 CLI**：OpenCode
- **完全本地**：Ollama + Open WebUI
- **團隊共享**：把需要的技能放進專案 repo 的 `.agents/skills/`（Claude Code 另放 `.claude/skills/`），或上傳到 claude.ai

### Q5：同一個技能在清單裡出現兩次？
安裝腳本同時裝到 `~/.agents/skills` 與 `~/.claude/skills`，同時讀兩個目錄的工具可能列出兩份。兩份內容完全相同，只影響清單顯示。各工具的處理方式見 [README](./README.md)。
