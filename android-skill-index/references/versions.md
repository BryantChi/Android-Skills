# Android 版本基準（單一來源）

本技能庫所有技能的版本號以本檔為準；各技能的 Practical Notes 只記錄該技能特有的最低需求與注意事項，不再各自寫死版本。

- **查證日**：2026-12-02
- **下次檢視**：2027-04（與 `platform-modernization-2026` 的 `next-review` 同步）
- **更新方式**：改版時只改本檔，並把「查證日」一起更新；任何一行查不到官方來源就標「未驗證」，不要沿用舊值。

## 工具鏈

| 元件 | 基準版本 | 備註 | 官方來源 |
|------|----------|------|----------|
| Kotlin | 2.4.x（查證時最新 2.4.21） | K2 編譯器自 2.0 起穩定 | [Kotlin releases](https://kotlinlang.org/docs/releases.html) |
| KSP | 2.3.x（查證時最新 2.3.14） | 2.3.0 起版本號與 Kotlin 脫鉤、KSP1 deprecated；2.3.13 有已知 regression | [KSP releases](https://github.com/google/ksp/releases) |
| Gradle | 9.x（查證時最新 9.9.3） | Gradle 10 尚未發布 | [Gradle releases](https://gradle.org/releases/) |
| AGP | 9.5.x（查證時最新 9.5.3） | 內建 Kotlin、預設新 DSL（舊 API 預計 AGP 10 移除）；最低 Gradle 9.6.0、JDK 17；最高支援 API 37 | [AGP release notes](https://developer.android.com/build/releases/gradle-plugin) |
| JDK（建構） | 21 | AGP 9 最低 17 | 同上 |

## 平台與 Play 要求

| 項目 | 基準 | 備註 | 官方來源 |
|------|------|------|----------|
| compileSdk | 37.1 | Compose 1.12 起要求 compileSdk 37（AGP 9.2.0+）；Compose 1.13 起要求 37.1（AGP 9.3.1+），用 `compileSdk { version = release(37) { minorApiLevel = 1 } }` 指定 | [Compose release notes](https://developer.android.com/jetpack/androidx/releases/compose-ui) |
| targetSdk | 36 | Play 自 2026-08-31 起要求新 App 與更新 target 36（Wear OS / Automotive 35，TV / XR 34）；2027 年要求尚未公告 | [Target API level requirements](https://developer.android.com/google/play/requirements/target-sdk) |
| minSdk（範例） | 24 | Firebase BoM 35 起 minSdk 24；Hilt 2.60 起 minSdk 23 | 見下方各函式庫 |
| Android 17（API 37） | 2026-06-16 正式發布 | target 37 的行為變更見 `platform-modernization-2026` | [Android 17](https://developer.android.com/about/versions) |
| 16 KB page size | 2027-02-01 起強制 | target 35+、含 native 碼的更新不支援 16 KB 將無法發布 | [Page sizes](https://developer.android.com/guide/practices/page-sizes) |

## Jetpack / Compose

| 元件 | 基準版本 | 備註 | 官方來源 |
|------|----------|------|----------|
| Compose BOM | 2026.11.01 | 對應 material3 1.5.0、foundation 1.13.0 | [BOM mapping](https://developer.android.com/develop/ui/compose/bom/bom-mapping) |
| Material 3 | 1.5.0 | Expressive 主題已穩定；LoadingIndicator、MaterialShapes 等元件仍為實驗性 | [material3 release notes](https://developer.android.com/jetpack/androidx/releases/compose-material3) |
| Navigation 2.x | 2.10.2 | `androidx.navigation:navigation-compose` | [Navigation release notes](https://developer.android.com/jetpack/androidx/releases/navigation) |
| Navigation 3 | 1.2.2 | 獨立函式庫 `androidx.navigation3`，需 compileSdk 36+ | [Navigation 3 release notes](https://developer.android.com/jetpack/androidx/releases/navigation3) |
| Lifecycle | 2.11.1 | 含 `lifecycle-viewmodel-navigation3` | [Lifecycle release notes](https://developer.android.com/jetpack/androidx/releases/lifecycle) |
| Activity | 1.13.0 | `PredictiveBackHandler` 未棄用 | [Activity release notes](https://developer.android.com/jetpack/androidx/releases/activity) |
| Room 2.x | 2.8.5 | 2.7.0 起支援 KMP | [Room release notes](https://developer.android.com/jetpack/androidx/releases/room) |
| Room 3 | 3.0.3 | `androidx.room3` 套件名、只支援 KSP、移除 SupportSQLite（改 `SQLiteDriver`） | [Room 3 release notes](https://developer.android.com/jetpack/androidx/releases/room3) |

## 第三方函式庫與工具

| 元件 | 基準版本 | 備註 | 官方來源 |
|------|----------|------|----------|
| Dagger / Hilt | 2.60.1 | 2.60 移除 Multidex 支援、minSdk 23 | [Dagger releases](https://github.com/google/dagger/releases) |
| Firebase BoM | 35.2.0 | 對應 Crashlytics SDK 21.1.0、Crashlytics Gradle plugin 3.0.8；BoM 34 起移除 `-ktx` 模組 | [Firebase Android release notes](https://firebase.google.com/support/release-notes/android) |
| kotlinx.coroutines | 1.11.0 | 查證時找到的最新版 | [coroutines releases](https://github.com/Kotlin/kotlinx.coroutines/releases) |
| Retrofit | 3.0.0 | 與 2.x 二進位相容 | [Retrofit releases](https://github.com/square/retrofit/releases) |
| OkHttp | 5.4.0 | 5.x 自 2025-07 起穩定；查證時找到的最新版 | [OkHttp changelog](https://square.github.io/okhttp/changelogs/changelog) |
| Ktor | 3.6.2 | | [Ktor releases](https://github.com/ktorio/ktor/releases) |
| SQLDelight | 2.4.1 | | [SQLDelight releases](https://github.com/sqldelight/sqldelight/releases) |
| Compose Multiplatform | 1.13.0 | iOS 穩定度未查證 | [CMP releases](https://github.com/JetBrains/compose-multiplatform/releases) |
| Detekt | 1.23.8 / 2.0.0-alpha | 1.23.8 官方相容表對應 Kotlin 2.0.21；2.0 alpha 改 plugin ID `dev.detekt` | [Detekt compatibility](https://detekt.dev/docs/introduction/compatibility) |
| Compose Rules（`io.nlopez.compose.rules:detekt`） | 0.4.23（搭 Detekt 1.23.8）/ 0.5.0+（搭 Detekt 2.0 alpha） | 版本必須和 Detekt 成對，混用會不相容 | [compose-rules detekt](https://mrmans0n.github.io/compose-rules/detekt/) |
| ktlint | 1.8.0 | 2.0 仍為 alpha | [ktlint releases](https://github.com/pinterest/ktlint/releases) |
| Roborazzi | 1.80.0 | 更新頻繁 | [Roborazzi releases](https://github.com/takahirom/roborazzi/releases) |
| Paparazzi | 1.3.5（最後正式版）/ 2.0 alpha | | [Paparazzi releases](https://github.com/cashapp/paparazzi/releases) |

## 未驗證項目

以下項目本次查證沒有找到官方明文，使用前請自行確認：

- Gradle Ktlint plugin、Kover、CycloneDX Gradle plugin、dependency-license-report、google-services plugin 的最新版
- Compose Multiplatform 的 iOS 穩定度
- Play 2027 年 targetSdk 要求
