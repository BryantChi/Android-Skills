# Android 版本基準（單一來源）

本技能庫所有技能的版本號以本檔為準；各技能的 Practical Notes 只記錄該技能特有的最低需求與注意事項，不再各自寫死版本。

- **查證日**：2026-12-04（實測組合見文末「本機實測紀錄」）
- **下次檢視**：2027-04（與 `platform-modernization-2026` 的 `next-review` 同步）
- **更新方式**：改版時只改本檔，並把「查證日」一起更新；任何一行查不到官方來源就標「未驗證」，不要沿用舊值。

## 工具鏈

| 元件 | 基準版本 | 備註 | 官方來源 |
|------|----------|------|----------|
| Kotlin | 2.4.x（查證時最新 2.4.21） | K2 編譯器自 2.0 起穩定 | [Kotlin releases](https://kotlinlang.org/docs/releases.html) |
| KSP | 2.3.x（查證時最新 2.3.15，2026-12-03 發布） | 2.3.0 起版本號與 Kotlin 脫鉤、KSP1 deprecated；2.3.13 有已知 regression；AGP 9 下最低 2.3.6（官方 `agp-9-upgrade` 技能） | [KSP releases](https://github.com/google/ksp/releases) |
| Gradle | 9.x（查證時最新 9.9.3） | Gradle 10 尚未發布 | [Gradle releases](https://gradle.org/releases/) |
| AGP | 9.5.x（查證時最新 9.5.3） | 內建 Kotlin、預設新 DSL（舊 API 預計 AGP 10 移除）；最低 Gradle 9.6.0、JDK 17；最高支援 API 37 | [AGP release notes](https://developer.android.com/build/releases/gradle-plugin) |
| JDK（建構） | 21 | AGP 9 最低 17 | 同上 |

## 平台與 Play 要求

| 項目 | 基準 | 備註 | 官方來源 |
|------|------|------|----------|
| compileSdk | 37.1 | Compose 1.12 起要求 compileSdk 37（AGP 9.2.0+）；Compose 1.13 起要求 37.1（AGP 9.3.1+），用 `compileSdk { version = release(37) { minorApiLevel = 1 } }` 指定（Groovy 要寫 `it.minorApiLevel = 1`；此 DSL 自 AGP 8.13 起提供）。37.1 的出處是 compose-ui 1.13.0-alpha03 的 release notes；Android 17 setup 頁仍只寫 `compileSdk = 37` | [Compose release notes](https://developer.android.com/jetpack/androidx/releases/compose-ui) |
| targetSdk | 36 | Play 自 2026-08-31 起要求新 App 與更新 target 36（Wear OS / Automotive 35，TV / XR 34）；查證日時官方頁面尚未公告 2027 年要求（不要預先假設 target 37 的期限） | [Target API level requirements](https://developer.android.com/google/play/requirements/target-sdk) |
| minSdk（範例） | 24 | Firebase BoM 35 起 minSdk 24；Hilt 2.60 起 minSdk 23 | 見下方各函式庫 |
| Android 17（API 37） | 2026-06-16 正式發布 | target 37 的行為變更見 `platform-modernization-2026` | [Android 17](https://developer.android.com/about/versions) |
| 16 KB page size | 2027-02-01 起強制 | target 35+、含 native 碼的更新不支援 16 KB 將無法發布 | [Page sizes](https://developer.android.com/guide/practices/page-sizes) |

## Jetpack / Compose

| 元件 | 基準版本 | 備註 | 官方來源 |
|------|----------|------|----------|
| Compose BOM | 2026.12.00 | 對應 runtime / foundation / ui 1.13.1、material3 1.5.0、material3-adaptive 1.3.0（讀自 BOM 的 pom）；需 compileSdk 37 以上 | [BOM mapping](https://developer.android.com/develop/ui/compose/bom/bom-mapping) |
| Material 3 | 1.5.0 | Expressive 主題已穩定；LoadingIndicator、MaterialShapes 等元件仍為實驗性 | [material3 release notes](https://developer.android.com/jetpack/androidx/releases/compose-material3) |
| Navigation 2.x | 2.10.2 | `androidx.navigation:navigation-compose` | [Navigation release notes](https://developer.android.com/jetpack/androidx/releases/navigation) |
| Navigation 3 | 1.2.2 | 獨立函式庫 `androidx.navigation3`，需 compileSdk 36+ | [Navigation 3 release notes](https://developer.android.com/jetpack/androidx/releases/navigation3) |
| Lifecycle | 2.11.1 | 含 `lifecycle-viewmodel-navigation3` | [Lifecycle release notes](https://developer.android.com/jetpack/androidx/releases/lifecycle) |
| Activity | 1.13.0 | `PredictiveBackHandler` 未棄用，但返回處理首選 NavigationEvent（見下一列） | [Activity release notes](https://developer.android.com/jetpack/androidx/releases/activity) |
| NavigationEvent | 1.2.0 | `androidx.navigationevent:navigationevent-compose`，提供 `NavigationBackHandler` | [NavigationEvent release notes](https://developer.android.com/jetpack/androidx/releases/navigationevent) |
| Room 2.x | 2.8.5 | 2.7.0 起支援 KMP | [Room release notes](https://developer.android.com/jetpack/androidx/releases/room) |
| Room 3 | 3.0.3 | `androidx.room3` 套件名、只支援 KSP、移除 SupportSQLite（改 `SQLiteDriver`）；官方 KMP 頁的資料庫方案 | [Room 3 release notes](https://developer.android.com/jetpack/androidx/releases/room3) |

## 第三方函式庫與工具

| 元件 | 基準版本 | 備註 | 官方來源 |
|------|----------|------|----------|
| Dagger / Hilt | 2.61 | 2.60 移除 Multidex 支援、minSdk 23；2.61 預設啟用多項嚴格檢查（重複 map key、`@AssistedInject` 所在 library 必須跑 Dagger 處理器、拒絕 private Kotlin 類別與成員），升級前先看 release notes；AGP 9 下最低 2.59.2（官方 `agp-9-upgrade` 技能）。Compose 用的 `hiltViewModel` 在 `androidx.hilt:hilt-lifecycle-viewmodel-compose` 1.4.0 | [Dagger releases](https://github.com/google/dagger/releases) |
| Firebase BoM | 35.2.0 | 對應 Crashlytics SDK 21.1.0、Crashlytics Gradle plugin 3.0.8；BoM 34 起移除 `-ktx` 模組 | [Firebase Android release notes](https://firebase.google.com/support/release-notes/android) |
| kotlinx.coroutines | 1.11.0 | 查證時找到的最新版 | [coroutines releases](https://github.com/Kotlin/kotlinx.coroutines/releases) |
| Retrofit | 3.0.0 | 與 2.x 二進位相容；pom 依賴的是 OkHttp 4.12.0（要用 OkHttp 5 需自行宣告） | [Retrofit releases](https://github.com/square/retrofit/releases) |
| OkHttp | 5.5.1 | 5.x 自 2025-07 起穩定；`CertificatePinner` 是 final 類別，不能繼承 | [OkHttp changelog](https://square.github.io/okhttp/changelogs/changelog) |
| Ktor | 3.6.2 | | [Ktor releases](https://github.com/ktorio/ktor/releases) |
| SQLDelight | 2.4.1 | | [SQLDelight releases](https://github.com/sqldelight/sqldelight/releases) |
| Compose Multiplatform | 1.13.0 | iOS、Android、Desktop 為 Stable，Web 為 Beta；iOS 自 1.8.0（2025-05）起 Stable。1.13.0 對應 Kotlin 2.4.20、Jetpack Compose 1.13.0 | [CMP releases](https://github.com/JetBrains/compose-multiplatform/releases)、[支援平台](https://kotlinlang.org/docs/multiplatform/supported-platforms.html) |
| Detekt | 1.23.8 / 2.0.0-alpha | 1.23.8 官方相容表對應 Kotlin 2.0.21；2.0 alpha 改 plugin ID `dev.detekt` | [Detekt compatibility](https://detekt.dev/docs/introduction/compatibility) |
| Compose Rules（`io.nlopez.compose.rules:detekt`） | 0.4.23（搭 Detekt 1.23.8）/ 0.5.0+（搭 Detekt 2.0 alpha） | 版本必須和 Detekt 成對，混用會不相容 | [compose-rules detekt](https://mrmans0n.github.io/compose-rules/detekt/) |
| ktlint | 1.8.0 | 2.0 仍為 alpha | [ktlint releases](https://github.com/pinterest/ktlint/releases) |
| Roborazzi | 1.81.0 | 更新頻繁；JUnit rule 建構子是 `RoborazziRule(composeRule, captureRoot, RoborazziRule.Options())` | [Roborazzi releases](https://github.com/takahirom/roborazzi/releases) |
| Paparazzi | 2.0.0-alpha05.1 | 1.3.5 是最後正式版，但不支援 AGP 9 / Gradle 9；2.0 仍為 alpha | [Paparazzi releases](https://github.com/cashapp/paparazzi/releases) |
| Fastlane | 2.242.0（2026-11-16） | 上傳 Play 用 `upload_to_play_store`（別名 supply）；`release_status` 可用 `halted` | [fastlane releases](https://github.com/fastlane/fastlane/releases) |

## 測試、效能與 Play 函式庫

| 元件 | 基準版本 | 備註 | 官方來源 |
|------|----------|------|----------|
| Robolectric | 4.18.1 | 4.13 不支援 SDK 35，4.14 起支援；4.16 起支援 SDK 36（需 JDK 21） | [Robolectric releases](https://github.com/robolectric/robolectric/releases) |
| androidx.benchmark / baselineprofile 外掛 | 1.5.0 | Macrobenchmark 與 Baseline Profile 產生器 | [Benchmark release notes](https://developer.android.com/jetpack/androidx/releases/benchmark) |
| androidx.profileinstaller | 1.4.1 | 被測 App 需要它，Baseline Profile 才裝得上去 | [ProfileInstaller release notes](https://developer.android.com/jetpack/androidx/releases/profileinstaller) |
| UiAutomator | 2.4.1 | `UiObject2` 沒有 `waitForExists`，等待元件用 `device.wait(Until.hasObject(...), timeout)` | [Test release notes](https://developer.android.com/jetpack/androidx/releases/test-uiautomator) |
| LeakCanary | 2.14 | 3.0 仍為 alpha；2.14 的 `onHeapAnalyzedListener` 已標 deprecated | [LeakCanary releases](https://github.com/square/leakcanary/releases) |
| DataStore | 1.3.0 | 支援 Proto 與 kotlinx.serialization JSON | [DataStore release notes](https://developer.android.com/jetpack/androidx/releases/datastore) |
| Play Integrity | 1.6.0 | 一般檢查用 standard request；classic 只用於偶發高價值動作 | [Play Integrity](https://developer.android.com/google/play/integrity/overview) |
| Play Billing Library | 9.1.0 | 期限（新 App 與更新）：PBL 7 已於 2026-11-01（延長期限）到期，目前至少要 PBL 8；PBL 8 期限 2027-08-31（延長 2027-11-01） | [Deprecation FAQ](https://developer.android.com/google/play/billing/deprecation-faq) |

## Gradle 外掛

AGP 9 移除了部分舊 variant API（例如 `applicationVariants`），舊版第三方外掛可能因此失效；先升外掛，真的不行才暫用 `android.newDsl=false` 退回舊 DSL。

| 外掛（plugin id） | 基準版本 | 備註 | 官方來源 |
|------|----------|------|----------|
| Ktlint Gradle（`org.jlleitschuh.gradle.ktlint`） | 14.2.0 | 13.1.0 起支援 Gradle 9；14.1.0 起支援 AGP 新 DSL / 內建 Kotlin | [Plugin Portal](https://plugins.gradle.org/plugin/org.jlleitschuh.gradle.ktlint) |
| Kover（`org.jetbrains.kotlinx.kover`） | 0.9.11 | 0.9.4 起支援 AGP 9、0.9.5 修 AGP 9 variant 問題；避開 0.9.10（修正被 0.9.11 撤回） | [Kover releases](https://github.com/Kotlin/kotlinx-kover/releases) |
| CycloneDX（`org.cyclonedx.bom`） | 3.6.1 | 測試涵蓋 Gradle 9.4–9.6；AGP 9 相容性官方未說明；3.3.0 起未產出 SBOM 會讓建置失敗 | [CycloneDX Gradle releases](https://github.com/CycloneDX/cyclonedx-gradle-plugin/releases) |
| License Report（`com.github.jk1.dependency-license-report`） | 3.1.6 | 3.1.2 起 `checkLicense` 任務標為不相容 Configuration Cache | [License Report releases](https://github.com/jk1/Gradle-License-Report/releases) |
| Google Services（`com.google.gms.google-services`） | 4.6.0 | 需 AGP 7.3.0+，AGP 9 相容性官方未明寫；4.6.0 移除 4.5.0 才加入的 reCAPTCHA site key 處理 | [Firebase Android release notes](https://firebase.google.com/support/release-notes/android) |

## 官方 Android Skills

| 項目 | 基準 | 備註 | 官方來源 |
|------|------|------|----------|
| `android/skills` | v1.0.24（2026-11-23，commit `7f7b217`） | 42 個技能；本 repo 的 `scripts/official-skills.ref` 固定安裝這個版本，升級時改該檔並重跑安裝腳本。官方技能內寫的版本號（例如 `navigation-event` 的 1.0.0）可能比本檔舊，以本檔為準 | [android/skills](https://github.com/android/skills) |

## 未驗證項目

以下項目本次查證沒有找到官方明文，使用前請自行確認：

- CycloneDX、Google Services 外掛與 AGP 9 的相容性（官方沒有聲明，也沒找到已知問題）
- Play 2027 年 targetSdk 要求（查證日時尚未公告）
- API 37.1 平台的正式發布公告：`sdkmanager` 已可下載 `platforms;android-37.1`（revision 1），AGP 9.5.3 也能用它編譯，但沒找到 Android 官方的 37.1 發布頁

## 本機實測紀錄（2026-12-04）

以下組合在 Windows 11 + JDK 21 上建立最小專案（app、Hilt library、R8 三個模組）實際編譯並通過 `assembleRelease`；技能內修正過的程式碼片段都在這個專案裡編譯過。

- AGP 9.5.3 + Gradle 9.7.0 + Kotlin 2.4.21（內建 Kotlin）
- Compose BOM 2026.12.00（runtime / foundation / ui 1.13.1、material3 1.5.0、adaptive-layout 1.3.0）
- Hilt 2.61 + KSP 2.3.15（Hilt 2.60.1 + KSP 2.3.14 也通過）；`hilt-lifecycle-viewmodel-compose` 1.4.0
- `compileSdk { version = release(37) { minorApiLevel = 1 } }`，app 與 library 模組都可用
- 測試相關只到「編譯通過」的程度：Robolectric 4.18.1、Roborazzi 1.81.0（`RoborazziRule` 建構子）；實際執行過的只有 kotlinx-coroutines-test 1.11.0 的 debounce 測試（`advanceTimeBy` 後不加 `runCurrent()` 會失敗，加了才通過）

沒有實測的部分（例如 Paparazzi 2.0 alpha、KMP、iOS）仍只依官方文件。
