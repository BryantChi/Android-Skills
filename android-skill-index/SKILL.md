---
name: android-skill-index
description: "Android 技能庫的導航中樞：依場景把需求路由到 2-3 個技能組合，附技能相依圖與易混淆技能的邊界對照。使用時機：Android 任務橫跨多個領域、不確定該載入哪個技能，或要依場景（新專案、舊專案擴充、效能、發布、平台升級）規劃技能組合時。"
metadata:
  display-name: "Android Skill Index"
  legacy-id: "android_skill_index"
---

# Android Skill Index

導航中樞：當不確定該載入哪些技能時，從這裡開始。本檔案不含具體實作，只負責**指路**。

## 與官方 Android Skills 的分工

本 repo 的技能負責架構、決策與跨主題流程；Google 官方 [android/skills](https://github.com/android/skills) 負責單一主題的操作步驟（AGP 9 升級、Edge-to-Edge、Navigation 3、R8 規則檢查等）。主題重疊時，具體步驟以官方技能為準，版本號以 [references/versions.md](references/versions.md) 為準。

- 每個官方技能對應到哪個本 repo 技能：見 [references/official-skills.md](references/official-skills.md)
- 安裝：`scripts/install.ps1` / `scripts/install.sh` 預設會一起安裝固定版本的官方技能（加 `-NoOfficial` / `--no-official` 可略過）

## Instructions

- 先簡述目標與現況（新專案 / 舊專案 / 效能 / 發布）。
- 從 §「Scenario Router」找到最接近的場景。
- 一次載入 **2-3 個** 技能，不要全部塞給 AI。
- 任務結束前回到 §「Skill Dependency Graph」確認沒漏。

## When to Use

- 不確定該載入哪些 skill
- 跨多個領域的任務需要組合
- 想依情境快速建立流程

## When NOT to Use

- 已經確定要用某個 skill → 直接載入它，不用先過本 skill
- 純單一明確問題（例如 "Detekt 規則怎麼寫"） → 直接 `@coding-style-conventions`

## Example Prompts

- 「我有舊專案要現代化，請推薦技能組合」
- 「效能很差，要先用哪些 skill 排查？」
- 「準備上 Play Store production，哪些 skill 要過？」

## Workflow

1. 在 Scenario Router 找場景。
2. 依順序載入對應 skill 並執行。
3. 完成後對照 Skill Dependency Graph 與 Boundary Table 確認無漏。

## Minimal Template

```
目標: <例：上線新支付>
現況: <例：targetSdk 33、無 Macrobenchmark>
情境: <Scenario E + Scenario M>
建議技能: platform-modernization-2026, deep-performance-tuning, release-automation
驗收: 各 skill 的 Quick Checklist
```

---

## Quick Reference

17 個 skill（含本 index 共 17；外部視角為 16 + index = 17）：

| Skill | 一句話 | 主要場景 |
|-------|--------|----------|
| `platform-modernization-2026` ⏰ | 年度平台升級（AGP 9/KSP2/targetSdk 36/Edge-to-Edge） | M |
| `project-bootstrapping` | 新專案/新模組骨架、Convention Plugins | A |
| `coding-style-conventions` | Detekt 1.23.8（2.0 alpha）、Ktlint 1.4+、Compose Stability、Code Review | A, C, G |
| `dependency-injection-mastery` | Hilt 進階、Custom Components、KSP2 | A, C, F |
| `data-layer-mastery` | Room（含 Room 3）、Retrofit、Offline-First、Sync Manager | A, D, F |
| `navigation-patterns` | Navigation 2.x / Navigation 3 選型、Deep Links、Predictive Back | A, B |
| `ui-ux-engineering` | Material 3 Expressive、Edge-to-Edge、Adaptive、a11y | A, B, D |
| `kotlin-multiplatform` | KMP 2.1、Ktor 3、SQLDelight 2、iOS Interop、CMP | F |
| `tech-stack-migration` | View→Compose、RxJava→Flow、Dagger→Hilt、kapt→KSP2 | C |
| `legacy-rapid-expansion` | 舊架構 Islanding 策略快速建新功能 | B, K |
| `testing-legacy-strategies` | Characterization、Robolectric、Roborazzi、Coverage 量化 | C, F, G |
| `crash-monitoring` | Crashlytics（BoM 35.x）、主執行緒阻塞 Watchdog、Timber、警報聯動（實作層） | D, E, I |
| `observability-strategy` | SLI/SLO 設計、告警閾值矩陣、feedback loop（設計層） | I, O |
| `deep-performance-tuning` | Macrobenchmark、Baseline/Startup Profiles、Perfetto、R8 | D, E, H |
| `release-automation` | CI Gates、Configuration Cache 9、Fastlane、Play Integrity、Cert Pinning（選用） | E, G, H |
| `supply-chain-security` | OSV-Scanner、SBOM、SLSA、Sigstore、Signing & Secrets、License | E, J, N |

⏰ = 年度更新 skill；2027-04 前需重新審視。

---

## Scenario Router

### 🚀 場景 A：從零建立新專案
```
1. project-bootstrapping        → 骨架 + Convention Plugins
2. coding-style-conventions     → Detekt/Ktlint + Compose Stability
3. dependency-injection-mastery → Hilt module 設計
4. ui-ux-engineering            → Design System (M3 Expressive)
5. data-layer-mastery           → Room + Retrofit + Sync
6. navigation-patterns          → Compose Navigation 3
```

### 🔧 場景 B：舊專案加新功能模組
```
1. legacy-rapid-expansion       → Islanding + Bridge
2. ui-ux-engineering            → XmlBridgeTheme 過渡
3. navigation-patterns          → Compose Navigation 接 Wrapper Activity
4. testing-legacy-strategies    → 邊界 characterization tests
```

### 🔄 場景 C：舊專案全面現代化
```
1. testing-legacy-strategies    → Characterization Tests + Visual Regression
2. coding-style-conventions     → Baseline 規範 + Compose Stability
3. tech-stack-migration         → 技術棧遷移（Dagger→Hilt 以它為準）
4. dependency-injection-mastery → Hilt 共存與收斂
5. deep-performance-tuning      → 遷移後回歸量測
```

### ⚡ 場景 D：效能問題排查
```
1. observability-strategy       → 先確認指標與基準
2. deep-performance-tuning      → Perfetto + Macrobenchmark 定位
3. ui-ux-engineering            → Compose Stability 修法
4. data-layer-mastery           → DAO/網路熱區優化
```

### 📦 場景 E：App 發布準備
```
1. release-automation           → CI Gates + Fastlane + Staged Rollout
2. supply-chain-security        → SBOM + SCA + Signing
3. deep-performance-tuning      → Macrobenchmark gate
4. crash-monitoring             → Crashlytics + Velocity Alert
5. observability-strategy       → SLO 與 rollout halt 條件
```

### 🌐 場景 F：跨平台共享邏輯
```
1. kotlin-multiplatform         → 共享邊界決策 + Setup
2. data-layer-mastery           → Room vs SQLDelight 決策
3. dependency-injection-mastery → 跨平台 DI 接合
4. testing-legacy-strategies    → commonTest 安全網
```

### 🧭 場景 G：CI / Quality Gates
```
1. coding-style-conventions     → Detekt/Ktlint/Lint 規則
2. release-automation           → CI workflow + Quality Gates
3. testing-legacy-strategies    → 覆蓋率 gate
4. supply-chain-security        → OSV-Scanner / SBOM CI
```

### 📈 場景 H：Performance-by-default
```
1. deep-performance-tuning      → Macrobench + Baseline/Startup Profiles
2. project-bootstrapping        → 預設 benchmark 模組
3. release-automation           → CI 退化 > 5% 阻擋
```

### 🔍 場景 I：Observability-first（既有實作層）
```
1. observability-strategy       → SLI/SLO/告警閾值
2. crash-monitoring             → Crashlytics/ANR 實作
3. deep-performance-tuning      → 效能信號接入
```

### 🧱 場景 J：Supply Chain Compliance
```
1. supply-chain-security        → 依賴/SBOM/SLSA/Sigstore
2. release-automation           → CI gate + 簽章流程
3. coding-style-conventions     → SuppressLint 與 baseline 治理
```

### 🧩 場景 K：Compose-first + Legacy Interop
```
1. tech-stack-migration         → ComposeView/AndroidView/Fragment
2. ui-ux-engineering            → Material 3 + a11y
3. legacy-rapid-expansion       → 島內新代碼策略
```

### 🧭 場景 L：多模組擴展與導航治理
```
1. project-bootstrapping        → 模組與 Convention Plugins
2. dependency-injection-mastery → 模組邊界與 EntryPoint
3. navigation-patterns          → 跨模組 Navigator API
```

### ⏰ 場景 M：版本/平台升級（**新**）
```
1. platform-modernization-2026  → AGP 9 內建 Kotlin / KSP2 / targetSdk 36 / 16 KB
2. project-bootstrapping        → 重整 Convention Plugin
3. tech-stack-migration         → 過時 API 替換
4. deep-performance-tuning      → 升級後 Baseline Profile 重生
```

### 🛡️ 場景 N：供應鏈合規（**新**）
```
1. supply-chain-security        → SBOM / SLSA / Sigstore / OSV
2. release-automation           → CI 串接 + 簽章 OIDC
3. observability-strategy       → 簽章/掃描事件納入告警
```

### 🔭 場景 O：可觀測性建模（**新**）
```
1. observability-strategy       → SLI/SLO/event schema/feedback loop
2. crash-monitoring             → 實作層接入
3. deep-performance-tuning      → 效能 metric 上報
4. release-automation           → SLO 違反自動 halt rollout
```

---

## Skill Dependency Graph

```
                    ┌─────────────────────────────────────┐
                    │       coding-style-conventions      │  ← 所有技能的基礎
                    └──────────────────┬──────────────────┘
                                       │
        ┌───────────────────┬──────────┼──────────┬───────────────────┐
        ▼                   ▼          ▼          ▼                   ▼
┌──────────────┐  ┌──────────────┐  ┌──────┐  ┌──────────────┐  ┌──────────────┐
│ project_     │  │ legacy_      │  │ tech_│  │ deep_perfor- │  │ platform_    │
│ bootstrapping│  │ rapid_       │  │ stack│  │ mance_tuning │  │ modernizati- │
│              │  │ expansion    │  │ _mig │  │              │  │ on_2026 ⏰   │
└──────┬───────┘  └──────┬───────┘  └──┬───┘  └──────┬───────┘  └──────┬───────┘
       │                 │             │             │                 │
   ┌───┴────────┬────────┴───┐    ┌────┴───┐    ┌────┴───┐         ┌──┴─┐
   ▼            ▼            ▼    ▼        ▼    ▼        ▼         ▼    ▼
┌──────┐  ┌──────────┐  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────────┐
│ ui_ux│  │dependency│  │data_ │ │testi-│ │crash_│ │relea-│ │navigation│
│ _eng │  │_injectio-│  │layer_│ │ng_   │ │monit-│ │se_   │ │_patterns │
│      │  │n_mastery │  │maste-│ │legacy│ │oring │ │autom-│ │          │
│      │  │          │  │ry    │ │      │ │      │ │ation │ │          │
└──┬───┘  └──────────┘  └──┬───┘ └──────┘ └──┬───┘ └──┬───┘ └──────────┘
   │                       │                 │        │
   │                       ▼                 ▼        ▼
   │                  ┌──────────┐    ┌──────────────┐
   │                  │ kotlin_  │    │observability_│
   │                  │ multipla-│    │ strategy     │  ← 設計層
   │                  │ tform    │    └──────┬───────┘
   │                  └──────────┘           │
   │                                         ▼
   └──────────────────────────────────► 指向 crash-monitoring
                                              + deep-performance-tuning
                                              （實作層）

                                ┌──────────────────────┐
                                │ supply-chain-security │  ← 含 Signing/Secrets
                                └──────────────────────┘
                                              │
                                              ▼
                                     接到 release-automation 與 CI
```

---

## Skill 邊界對照表（易混淆組合）

當你不確定某個任務該載哪個 skill，先看這張表：

| 易混淆 | 領域分工 |
|--------|----------|
| `observability-strategy` ↔ `crash-monitoring` | **strategy 設計** SLI/SLO/告警閾值/event schema；**monitoring 實作** Crashlytics SDK / 主執行緒阻塞 Watchdog / Timber。談「該量什麼、警報多嚴」→ strategy；談「怎麼裝、怎麼接、怎麼讓 dashboard 收到」→ monitoring。|
| `release-automation` ↔ `supply-chain-security` | **release-automation** = CI workflow / Build Speed / Fastlane / Play Console / 應用層執行時安全（Cert Pinning / NSC / Root）。**supply-chain-security** = 依賴掃描 / SBOM / SLSA / Sigstore / Signing & Secrets / License。Secrets/Signing 在 supply_chain。|
| `testing-legacy-strategies` ↔ `legacy-rapid-expansion` | **testing** 為「給舊代碼補測試」；**rapid_expansion** 為「在舊代碼旁建新功能孤島」。先 testing 再 rapid_expansion。|
| `data-layer-mastery` ↔ `kotlin-multiplatform` | Android-only 用 Room → data_layer；KMP 跨 iOS 用 SQLDelight → kmp（data_layer 提供決策矩陣指向 kmp）。|
| `dependency-injection-mastery` ↔ `tech-stack-migration` | Hilt **遷移步驟**（從 Dagger 2）→ tech-stack-migration（以它為準）；Hilt 已就位後的進階用法 → di_mastery。|
| `project-bootstrapping` ↔ `platform-modernization-2026` | bootstrapping 處理「新專案/新模組」骨架；platform_modernization 處理「升級既有專案到新平台版本」。新專案會直接套後者的版本基準。|
| `coding-style-conventions` ↔ `release-automation` | conventions 提供 **規則檔**（detekt.yml / .editorconfig / lint baseline）；release-automation 把它**接進 CI gate**。|
| `coding-style-conventions` ↔ `ui-ux-engineering` | conventions 處理 Compose **命名/順序/Stability config**；ui_ux 處理 Compose **Theme/Token/Component/Pattern**。|
| `navigation-patterns` ↔ `ui-ux-engineering` | navigation 處理路由邏輯與 Predictive Back **行為**；ui_ux 處理 Predictive Back **動畫視覺** 與 Adaptive layout 視覺。|

---

## 2026-04 重構紀錄

| 變更 | 從 | 到 | 影響 |
|------|----|----|------|
| 改名 + 重新定位 | `observability_first` | `observability-strategy` | 舊引用 `@observability_first` 需改 |
| 改名 + 收斂職責 | `devops_and_security` | `release-automation` | 舊引用 `@devops_and_security` 需改 |
| 強化（接收 Secrets） | `supply-chain-security` | `supply-chain-security`（同名擴張） | 內容由 78 行擴至 ~250 行 |
| 新增 | — | `platform-modernization-2026` ⏰ | 年度更新；2027-04 前需重審 |

整體版本基準統一記錄在 [references/versions.md](references/versions.md)（查證日 2026-12-04），各技能不再各自寫死版本號。

---

## How to Use

1. **確認場景**：從上方 Scenario Router 選最接近的。
2. **載入 2-3 個 skill**：避免一次塞太多。
3. **走 skill 的 Workflow**：每個 skill 都有固定 6 段（Instructions → When to Use → When NOT to Use → Example Prompts → Workflow → Practical Notes → Minimal Template → 領域章節 → Cross-Skill References → Quick Checklist）。
4. **以 Quick Checklist 收尾**：當作 self-review 與 PR description 模板。

---

## AI Tool Compatibility

所有 SKILL.md 採標準 Markdown，含 frontmatter、章節階層、程式碼塊、checklist；任何支援 context 的 AI 工具都能讀。

| 工具 | 引用方式 |
|------|----------|
| Claude Code（plugin） | Skill tool / `@skill_name` |
| Antigravity / Cursor / Windsurf | `@skill_name` |
| Aider / 其他 CLI | `/add skills/<name>/SKILL.md` |
| Copilot | 開啟對應 SKILL.md tab 作為 context |
| Web Chat | 複製貼上單一 skill 內容 |

詳細 18+ 工具教學請見 `ANDROID_SKILLS_GUIDE.md`。

### Best Practices

1. **Context Management**：依 Scenario Router 載 2-3 個，不要全塞。
2. **Focusing**：明確引用章節，例「@deep-performance-tuning 的 Macrobenchmark 章節」。
3. **Enforce Checklists**：任務結束前要求 AI 檢查對應 skill 的 Quick Checklist。

---

## Quick Checklist（載入前自我檢查）

- [ ] 我已用一句話描述「目標 + 現況」
- [ ] 我從 Scenario Router 找到對應場景（A-O）
- [ ] 我只載入該場景列出的 2-3 個 skill
- [ ] 任務結束時對照各 skill 的 Quick Checklist 收尾
- [ ] 跨 skill 衝突時先看 §「Skill 邊界對照表」
