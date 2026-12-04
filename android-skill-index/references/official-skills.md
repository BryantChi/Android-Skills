# Google 官方 Android Skills 對照表

官方技能庫：[android/skills](https://github.com/android/skills)，本 repo 固定使用的版本記錄在 `scripts/official-skills.ref`（目前 v1.0.24，42 個技能）。`scripts/install.ps1` / `scripts/install.sh` 預設會把它們和本 repo 的技能裝到同一批目錄。

## 分工原則

- **官方技能 = 單一主題的操作步驟**：怎麼升 AGP 9、怎麼做 Edge-to-Edge、怎麼審 R8 規則。內容由 Google 維護，主題重疊時，具體步驟以官方為準。
- **本 repo 技能 = 架構、決策與跨主題流程**：選哪個方案、門檻怎麼訂、多個主題怎麼排順序、團隊檢核表，以及官方沒涵蓋的領域（DI、資料層、KMP、CI/CD、供應鏈、可觀測性）。
- **衝突時**：API 用法與步驟看官方；版本號看本 repo 的 [versions.md](versions.md)（官方技能內寫的版本可能較舊，例如 `navigation-event` 寫的 1.0.0）。官方技能彼此也可能有出入（例如 `android-intent-security` 與 `android-permissions-security` 對 `grantUriPermissions` 的說法不同），遇到時以 developer.android.com 原文為準。

## 有重疊的官方技能

| 官方技能 | 負責的內容 | 搭配的本 repo 技能 |
|----------|------------|--------------------|
| `agp-9-upgrade` | AGP 9 升級：內建 Kotlin、新 DSL、kapt 轉 KSP、BuildConfig、gradle.properties 旗標清理、R8 預設變更 | `platform-modernization-2026`、`project-bootstrapping`、`tech-stack-migration` |
| `edge-to-edge` | Edge-to-Edge 與 insets、IME、系統列 | `ui-ux-engineering`、`platform-modernization-2026` |
| `adaptive` | 自適應版面、NavigationSuiteScaffold、Navigation 3 的 SceneStrategy 多窗格 | `ui-ux-engineering`、`navigation-patterns` |
| `navigation-3` | Navigation 3 導入與從 Navigation 2 遷移 | `navigation-patterns`、`tech-stack-migration` |
| `navigation-event` | 返回手勢與 Predictive Back（`NavigationBackHandler`） | `navigation-patterns`、`ui-ux-engineering`、`platform-modernization-2026` |
| `jetpack-compose-performance` | Compose 重組效能、Stability、延後讀取狀態 | `ui-ux-engineering`、`coding-style-conventions`、`deep-performance-tuning` |
| `migrate-xml-views-to-jetpack-compose` | 單一 XML 畫面轉 Compose 的逐步流程、主題遷移 | `tech-stack-migration`、`legacy-rapid-expansion` |
| `r8-analyzer` | 檢查 keep 規則是否多餘或過寬 | `deep-performance-tuning`、`crash-monitoring`、`release-automation` |
| `anr-audit-and-fix` | ANR 靜態審查與 ANR trace 判讀 | `crash-monitoring`、`deep-performance-tuning` |
| `android-profiler` | 錄製與分析 Perfetto trace 等效能資料 | `deep-performance-tuning` |
| `testing-setup` | 建立測試環境（單元、Compose UI、截圖測試） | `testing-legacy-strategies`、`project-bootstrapping` |
| `android-intent-security` | exported 元件、PendingIntent、Intent 轉導 | `release-automation` |
| `android-permissions-security` | 權限最小化、權限請求流程、FileProvider | `release-automation`、`platform-modernization-2026` |
| `android-jni-security` | JNI / native 程式碼安全 | `supply-chain-security` |
| `play-policy-insights` | Play 政策檢查（Data safety、受限權限、前景服務申報） | `release-automation`、`platform-modernization-2026` |
| `play-billing-library-version-upgrade` | Play Billing Library 升版 | `platform-modernization-2026` |
| `android-cli` | Android CLI 安裝與使用 | `project-bootstrapping` |

## 沒有重疊的官方技能（直接使用）

| 領域 | 官方技能 |
|------|----------|
| 相機、媒體 | `camerax`、`media3-cast-integration` |
| 裝置端 AI | `appfunctions`、`litert-lm`、`litert-runtime`、`ml-kit-genai-prompt-api`、`mlkit-agent-api` |
| 身分與憑證 | `credential-holder`、`credential-issuer`、`credential-verifier`、`phone-number-verification`、`restore-credentials`、`verified-email` |
| 手寫筆 | `ink-app-builder`、`ink-custom-brush-builder` |
| 桌面小工具 | `glance-appwidget-updates-and-memory`、`glance-canonical-layouts` |
| 其他裝置 | `android-for-cars-parked-apps`、`leanback-to-compose-tv-migration`、`wear-compose-m3`、`wear-widgets`、`display-glasses-with-jetpack-compose-glimmer`、`projected-hardware` |
| 其他 | `ios-to-android`（從 iOS 程式碼移植功能）、`engage-sdk-integration`（Play Engage SDK） |

## 沒有對應官方技能的本 repo 技能

`dependency-injection-mastery`、`data-layer-mastery`、`kotlin-multiplatform`、`observability-strategy`：官方 v1.0.24 沒有這些主題的技能，以本 repo 內容為主。
