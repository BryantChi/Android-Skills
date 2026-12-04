---
name: platform-modernization-2026
description: "Android 年度平台升級任務集：AGP 9 內建 Kotlin 與新 DSL、kapt→KSP2、targetSdk 36 與 Android 17 預備、Edge-to-Edge 不可退出、Predictive Back 預設啟用、大螢幕方向限制、16 KB page size 期限、Foreground Service Types，產出可逐步推進的升級檢核表。使用時機：要升級 AGP / Gradle / Kotlin 工具鏈、提高 compileSdk / targetSdk，或處理平台強制行為變更造成的建置失敗與畫面問題時。"
metadata:
  display-name: "Platform Modernization 2026"
  legacy-id: "platform_modernization_2026"
  next-review: "2027-04"
---

# Platform Modernization 2026

## 與官方 Android Skills 的分工

本技能負責年度平台升級的順序規劃、行為變更盤點與升級檢核表。以下主題的具體步驟以 Google 官方技能為準（安裝方式見 repo README；未安裝時先執行 `scripts/install.ps1` 或 `scripts/install.sh`）：

| 主題 | 官方技能 |
|------|----------|
| AGP 9 升級操作（內建 Kotlin、新 DSL、kapt→KSP / legacy-kapt、BuildConfig、gradle.properties 旗標清理、R8 嚴格預設） | `agp-9-upgrade` |
| Edge-to-Edge 與 insets 處理 | `edge-to-edge` |
| Predictive Back / 返回手勢（`NavigationBackHandler`） | `navigation-event` |
| Foreground Service 申報與其他 Play 政策審查 | `play-policy-insights` |
| Play Billing Library 版本升級 | `play-billing-library-version-upgrade` |
| 權限最小化（Photo Picker 取代媒體權限） | `android-permissions-security` |

## Instructions

當專案需要追上 Android / Kotlin / Gradle 年度升級時載入本 skill。它聚焦「平台層」的強制與行為變更（compileSdk、targetSdk、API 強制執行、工具鏈版本），不取代各領域 skill。**本 skill 為短壽命設計，每年汰換一版**（檔名與 description 都標年度）。

## When to Use

- Scenario M：版本/平台升級（AGP 8.x → 9.x、targetSdk 35 → 36、預備 Android 17 / API 37、Kotlin 2.x 小版本）
- 升 targetSdk 36 前的影響面評估（Play 自 2026-08-31 起要求新 App 與更新 target API 36）
- AGP 9 內建 Kotlin 導致 `org.jetbrains.kotlin.android` 套用失敗
- 從 kapt 全量遷移到 KSP2（KSP1 自 KSP 2.3.0 起 deprecated）
- 處理 Edge-to-Edge 無法退出、Predictive Back 預設啟用後的 layout/動畫破圖
- 16 KB page size 期限（2027-02-01）前的 native lib 檢查

## When NOT to Use

- 純架構/領域問題（DI、資料層、UI）→ 看對應 mastery skill
- 既有 Compose/RxJava/View 等技術棧的「程式語意」遷移 → 看 `tech-stack-migration`
- 全新專案從 0 建立 → 看 `project-bootstrapping`（會直接套用本 skill 的版本基準）

## Example Prompts

- 「我們專案要升 targetSdk 到 36，幫我列升級檢核表」
- 「升 AGP 9 後報 `Cannot add extension with name 'kotlin'`，怎麼改？」
- 「kapt 還在用，要遷到 KSP2 怎麼推？哪些套件已支援？」
- 「target 36 之後 `windowOptOutEdgeToEdgeEnforcement` 沒作用了，畫面被 system bar 蓋住怎麼辦？」
- 「Foreground Service 啟動報 ForegroundServiceTypeException，怎麼宣告 type？」

## Workflow

1. **盤點現況**：跑 `./gradlew dependencyUpdates`（versions plugin）+ `./gradlew :app:dependencies` 列出舊版工具鏈與 library。
2. **分批升級**：先升 Gradle/AGP（建構鏈）→ 再升 Kotlin/KSP（編譯鏈）→ 最後升 compileSdk/targetSdk（執行時行為）。每批一個 PR，CI 綠燈再下一批。
3. **行為變更回歸**：對照 §「Android 16 行為變更」「Android 17 預備」「Foreground Service Types」逐項驗證。
4. **更新 Baseline Profile**：升級後重跑 Macrobenchmark 產生新 Baseline Profile，避免效能退化。

## Practical Notes

> 版本號以 `android-skill-index` 技能的 [references/versions.md](../android-skill-index/references/versions.md) 為準（單一來源）；下表只記錄本技能特有的最低需求與注意事項。

| 元件 | 推薦版本 | 備註 |
|------|----------|------|
| Kotlin | 2.4.x | K2 編譯器自 2.0 起穩定 |
| KSP | 2.3.x | 2.3.0 起版本號與 Kotlin 脫鉤、KSP1 deprecated；避開有已知 regression 的 2.3.13 |
| Gradle | 9.x | AGP 9.5 最低需求 Gradle 9.6.0；Configuration Cache 建議開啟 |
| AGP | 9.5.x | 內建 Kotlin、預設新 DSL（可暫時 `android.newDsl=false` 退出，舊 API 預計 AGP 10 移除）；最高支援 API 37 |
| compileSdk | 37.1 | Compose 1.12 起要求 compileSdk 37（AGP 9.2.0+）；Compose 1.13 起要求 37.1（AGP 9.3.1+） |
| targetSdk | 36 | Play 自 2026-08-31 起強制（Wear OS / Automotive 為 35，TV / XR 為 34） |
| minSdk（範例） | 24 | Firebase BoM 35 起 minSdk 24；Hilt 2.60 起 minSdk 23 |
| JDK（建構） | 21（AGP 9 最低 17） | |

## Minimal Template

`gradle/libs.versions.toml`（升級基準）：

```toml
[versions]
agp = "9.5.3"
kotlin = "2.4.21"
ksp = "2.3.14"
composeBom = "2026.11.01"
hilt = "2.60.1"

[plugins]
android-application = { id = "com.android.application", version.ref = "agp" }
# AGP 9 內建 Kotlin：不再宣告 org.jetbrains.kotlin.android
kotlin-compose = { id = "org.jetbrains.kotlin.plugin.compose", version.ref = "kotlin" }
ksp = { id = "com.google.devtools.ksp", version.ref = "ksp" }
hilt = { id = "com.google.dagger.hilt.android", version.ref = "hilt" }
```

`app/build.gradle.kts`：

```kotlin
plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.compose)   // Compose 編譯器 plugin 仍要套用
    alias(libs.plugins.ksp)
    alias(libs.plugins.hilt)
}

android {
    // Compose 1.13（BOM 2026.11）起要求 API 37.1 這個 minor SDK；minor 版本要用 compileSdk {} 區塊（CompileSdkSpec，AGP 8.13+）指定
    compileSdk {
        version = release(37) {
            minorApiLevel = 1
        }
    }
    defaultConfig {
        minSdk = 24
        targetSdk = 36
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }
    // AGP 9 內建 Kotlin 的 jvmTarget 預設跟隨 compileOptions.targetCompatibility，
    // 舊的 kotlinOptions { jvmTarget = ... } 刪除即可
}
```

`gradle.properties`：

```properties
org.gradle.configuration-cache=true
org.gradle.caching=true
org.gradle.parallel=true
kotlin.code.style=official
```

## AGP 9 升級

官方文件：[Migrate to built-in Kotlin](https://developer.android.com/build/migrate-to-built-in-kotlin)、[AGP 9.0 release notes](https://developer.android.com/build/releases/agp-9-0-0-release-notes)。

> 逐步操作（gradle.properties 遷移旗標清理、R8 嚴格預設翻轉、自訂 BuildConfig 欄位、kapt 改 KSP 還是暫用 legacy-kapt 的判斷、純 Java 模組關閉內建 Kotlin）以官方 `agp-9-upgrade` 為準；本節只保留升級順序上必須先知道的重點。

### 內建 Kotlin

AGP 9 自己就能編譯 Kotlin。還套用 `org.jetbrains.kotlin.android` 會直接建置失敗：

```console
Failed to apply plugin 'org.jetbrains.kotlin.android'.
> Cannot add extension with name 'kotlin', as there is an extension already registered with that name.
```

官方遷移 4 步：

1. 從根層、模組層 build 檔與 `libs.versions.toml` 移除 `kotlin-android` plugin（convention plugin 裡的 `pluginManager.apply("org.jetbrains.kotlin.android")` 也要刪）。
2. 有 kapt 的話優先改 KSP；暫時改不了，把 `kotlin-kapt` 換成 `com.android.legacy-kapt`（版本同 AGP）。
3. `android.kotlinOptions {}` 改成頂層的 `kotlin { compilerOptions { ... } }`。
4. 額外的 Kotlin 原始碼資料夾只能加到 `android.sourceSets` 的 `kotlin.directories`。

暫時退出：`gradle.properties` 設 `android.builtInKotlin=false`，**且必須同時設** `android.newDsl=false`（`kotlin-android` 與新 DSL 不相容）。建置會顯示警告，**AGP 10 起無法再退出**，只能當過渡。

Kotlin Gradle Plugin（KGP）版本：AGP 9.0–9.5 預設與最低都是 2.2.10；AGP 9.6 起預設 2.4.20、最低 2.2.10。根層 plugins 宣告了 `kotlin-compose` 等 Kotlin plugin 時，KGP 版本會對齊它。

### 新 DSL 與其他

- **預設新 DSL**：舊的 variant API 與 `BaseExtension` 等型別預設不可用（`android.newDsl=false` 可暫時退出，舊 API 預計在 AGP 10 移除）；第三方 Gradle plugin 若還依賴舊 API，要先升級或替換。
- **Configuration Cache**：task action 不可捕捉 `Project` reference；改用 `Provider<T>` 與 `@Input/@OutputFile`。
- **Build features 最小化**：`buildFeatures { viewBinding = false; dataBinding = false }`（除非真的用到）。
- **Repository 集中宣告**：`settings.gradle.kts` 用 `dependencyResolutionManagement { repositoriesMode.set(FAIL_ON_PROJECT_REPOS) }`。
- **JDK 21**：CI 改 `actions/setup-java@v4` + `distribution: 'temurin'`、`java-version: '21'`。

## kapt → KSP2 遷移

```kotlin
// Before
plugins { id("kotlin-kapt") }
dependencies {
    kapt(libs.hilt.compiler)
    kapt(libs.room.compiler)
}

// After
plugins { alias(libs.plugins.ksp) }
dependencies {
    ksp(libs.hilt.compiler)
    ksp(libs.room.compiler)
}
```

**遷移檢核**：
- [ ] AGP 9 下的最低版本：KSP ≥ 2.3.6、Hilt ≥ 2.59.2（官方 `agp-9-upgrade` Step 1）；Room 2.6+ 支援 KSP；Room 3 只支援 KSP，不再支援 kapt / JavaAP
- [ ] Glide / Moshi-codegen / DataBinding 是否已支援 KSP；DataBinding 仍依賴 kapt → 改用 ViewBinding 或 Compose
- [ ] `kapt.use.k2` 屬性自 Kotlin 2.2.20 起 deprecated，整個移除 kapt block
- [ ] `ksp.useKSP2` 屬性已 deprecated，從 `gradle.properties` 移除
- [ ] 量測：記錄遷移前後的建構時間（降幅依專案而異，無官方數字）

## Android 16 行為變更（targetSdk 36）

官方文件：[Behavior changes: apps targeting Android 16](https://developer.android.com/about/versions/16/behavior-changes-16)。

### Edge-to-Edge 無法退出

targetSdk 35 起 App 一律 edge-to-edge 顯示，system bar 透明且覆蓋內容。targetSdk 35 時還能用 `windowOptOutEdgeToEdgeEnforcement` 退出；**targetSdk 36 跑在 Android 16 裝置上，這個屬性已 deprecated 且失效**，必須主動處理 inset。

```kotlin
// Activity.onCreate：super.onCreate 之後、setContent 之前
enableEdgeToEdge()

// Compose
Scaffold(
    contentWindowInsets = WindowInsets.safeDrawing,
) { padding -> /* ... */ }
```

處理 inset 的原則：
- Scaffold 內容區用 lambda 給的 innerPadding 加 padding，並搭配 `consumeWindowInsets`，避免子元件再加一次造成雙重 padding。
- 不要用 `WindowInsets.systemBars` 當內容 padding：它只含 status / navigation bar，不含瀏海挖孔（display cutout）與鍵盤（IME），橫向與輸入畫面會被蓋住；改用 `safeDrawing` 系列（如 `Modifier.safeDrawingPadding()`）。
- 細節（IME、adaptive scaffold、系統列對比）以官方 `edge-to-edge` 為準；視覺規範見 `@ui-ux-engineering` 的「Edge-to-Edge」章節。

### Predictive Back 預設啟用

targetSdk 36 跑在 Android 16 以上時，系統 predictive back 動畫（back-to-home、cross-task、cross-activity）預設啟用，且 **`onBackPressed` 不再被呼叫、`KEYCODE_BACK` 不再派發**。所有返回邏輯改走 callback：

```kotlin
// 自訂 back handling
val callback = object : OnBackPressedCallback(true) {
    override fun handleOnBackProgressed(backEvent: BackEventCompat) { /* 動畫進度 */ }
    override fun handleOnBackPressed() { /* 完成 */ }
    override fun handleOnBackCancelled() { /* 取消 */ }
}
onBackPressedDispatcher.addCallback(this, callback)
```

Compose 端首選 `NavigationBackHandler`（`androidx.navigationevent`，寫法見官方 `navigation-event`；既有的 `PredictiveBackHandler` 仍可用、未棄用）。導航整合請見 `@navigation-patterns`。尚未遷移完成時，可在 `<application>` 或 `<activity>` 暫時設 `android:enableOnBackInvokedCallback="false"` 關掉系統動畫（`OnBackPressedCallback` 仍會被呼叫）。

### 大螢幕方向與尺寸限制

螢幕最短邊 ≥ 600dp（平板、折疊機展開）時，targetSdk 36 的 App 宣告的 `screenOrientation`、`resizeableActivity`、長寬比限制會被系統忽略。暫時退出可用 `PROPERTY_COMPAT_ALLOW_RESTRICTED_RESIZABILITY`，但 **targetSdk 37 會移除這個退出選項**（遊戲類除外），應直接做 adaptive layout（見 `@ui-ux-engineering`）。

### Foreground Service Types

啟動 foreground service 必須在 manifest 宣告 type，否則 `startForeground()` 會拋 `MissingForegroundServiceTypeException`（[官方說明](https://developer.android.com/develop/background-work/services/fgs/declare)）。權限要用 `<uses-permission>` 宣告；`<service android:permission>` 的意思是「呼叫端要有什麼權限才能啟動它」，放在那裡等於 App 沒宣告權限，執行時會拋 `SecurityException`。

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_LOCATION" />

    <application>
        <service
            android:name=".LocationService"
            android:foregroundServiceType="location"
            android:exported="false" />
    </application>
</manifest>
```

```kotlin
ServiceCompat.startForeground(
    this,
    NOTIFICATION_ID,
    notification,
    ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION,
)
```

支援 type：`camera`、`connectedDevice`、`dataSync`、`health`、`location`、`mediaPlayback`、`mediaProcessing`、`mediaProjection`、`microphone`、`phoneCall`、`remoteMessaging`、`shortService`、`specialUse`、`systemExempted`（[完整清單與各自權限](https://developer.android.com/develop/background-work/services/fgs/service-types)）。`shortService` 不需 type 專屬權限，但仍需 `FOREGROUND_SERVICE`。

`specialUse` 類型還要在該 `<service>` 內加 `<property android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE" ...>` 說明用途；target Android 14 以上，每個用到的 FGS type 都要在 Play Console（App content）完成申報。政策審查細節見官方 `play-policy-insights`。

### 16 KB Page Size

新裝置開始使用 16 KB 記憶體分頁，App 內的 native lib（`.so`）必須 16 KB 對齊。**2027-02-01 起，target API 35 以上、不支援 16 KB 的更新無法在 Play 發布**（只有 Java/Kotlin、沒有 native 碼的 App 不受影響）。AGP 8.5.1+ 與 NDK r28+ 預設就會對齊；第三方含 `.so` 的套件需升到已對齊的版本。檢查：

```bash
./gradlew :app:assembleRelease
# 官方腳本：對 APK 內所有 arm64-v8a 的 .so 逐一輸出 ALIGNED / UNALIGNED
check_elf_alignment.sh app/build/outputs/apk/release/app-release.apk
# 或用 build-tools 的 zipalign（35.0.0+）：最後一行顯示 "Verification successful" 代表全部對齊
zipalign -c -P 16 -v 4 app/build/outputs/apk/release/app-release.apk
```

要單獨檢查某個 `.so`：`llvm-objdump -p libfoo.so | grep LOAD`，LOAD 段的對齊值不可小於 `2**14`（16 KB）。來源：[官方 Page sizes 指南](https://developer.android.com/guide/practices/page-sizes)。

## Android 17 預備（targetSdk 37）

Android 17（API 37）已於 2026-06-16 正式發布。Play 尚未公告 2027 年的 targetSdk 期限。變更分兩組，盤點時要分開看：

**對所有 App 生效（不論 targetSdk，裝置升到 Android 17 就會遇到）**（[官方清單](https://developer.android.com/about/versions/17/behavior-changes-all)）：
- App 記憶體上限
- WebOTP 格式的簡訊驗證碼延遲 3 小時
- 背景播放音訊的基本限制
- 每個 App 的 Keystore 數量上限
- 跨 profile 的 loopback 流量被封鎖
- `usesCleartextTraffic` 的棄用計畫（預告）

**只對 targetSdk 37 以上生效**（[官方清單](https://developer.android.com/about/versions/17/behavior-changes-17)）：
- 大螢幕方向/尺寸限制的退出選項移除（見上節）
- Certificate Transparency（CT）預設開啟；ECH（Encrypted Client Hello）預設啟用
- 存取區域網路需要 `ACCESS_LOCAL_NETWORK` 權限
- 一般 SMS 驗證碼延遲 3 小時才可讀取（改用 SMS Retriever / User Consent API）
- `System.load` 載入的 native lib 必須是唯讀檔（Safer Native DCL）
- 背景音訊更嚴格：必須有 foreground service，且該 service 具備 while-in-use 能力，或 App 持有 exact alarm 權限並使用 `USAGE_ALARM`
- 不能再透過反射修改 `static final` 欄位
- `MessageQueue` 改為 lock-free 新實作：用反射存取其私有欄位的程式（部分舊版測試或監控工具）會失效
- Widget 的 RemoteViews 有記憶體上限
- `setContentCaptureEnabled` 已 deprecated
- 背景啟動 Activity 的限制再強化

## Photo Picker / Selected Photos Access

避免 `READ_MEDIA_IMAGES` 權限引發的權限疲勞。

```kotlin
val pickMedia = registerForActivityResult(
    PickVisualMedia()
) { uri -> /* 使用者授權的單張圖 */ }

pickMedia.launch(PickVisualMediaRequest(PickVisualMedia.ImageOnly))
```

對於需多張且持續存取的相簿類 App，使用 `PickMultipleVisualMedia` 或 `READ_MEDIA_VISUAL_USER_SELECTED`（Android 14+）的部分授權。

## Privacy Sandbox（部分技術退場中）

> 現況：developer.android.com 的 Privacy Sandbox 頁頂端標示「Some Privacy Sandbox technologies are being phased out」。投入下列任一項之前，先查官方狀態頁確認該技術是否仍在推進。

- **SDK Runtime**：第三方廣告 SDK 需打包為 SDK Bundle，分離程序執行；自家 App 不直接受影響但 SDK 升級需對齊。
- **Topics / Protected Audience**：替代 cross-app advertising ID，需在 manifest 宣告 `<uses-permission android:name="android.permission.ACCESS_ADSERVICES_TOPICS" />` 與相關 ad-services-config XML。
- 評估清單：是否使用 `AdvertisingIdClient` → 規劃替代信號。

## 常見升級失敗排查

| 症狀 | 根因 | 解法 |
|------|------|------|
| `Cannot add extension with name 'kotlin'` | AGP 9 內建 Kotlin 與 `kotlin-android` 衝突 | 移除 `org.jetbrains.kotlin.android`（見 §AGP 9 升級） |
| `kotlinOptions` 無法解析 | AGP 9 新 DSL | 改 `kotlin { compilerOptions { ... } }` |
| `Configuration cache problems found` | task 用了 Project reference | 改用 `providers.gradleProperty(...)` |
| KSP 處理器報錯或找不到產生的類別 | KSP 版本過舊或踩到已知 regression | KSP 2.3+ 版本號已與 Kotlin 脫鉤，升到最新 2.3.x（避開 2.3.13） |
| Activity 內容被 status bar 蓋住 | edge-to-edge 強制 + 未處理 inset | `enableEdgeToEdge()` + `WindowInsets.safeDrawing` padding |
| 返回鍵沒反應 | target 36 起 `onBackPressed` 不再被呼叫 | 改用 `OnBackPressedCallback` / `BackHandler` |
| `MissingForegroundServiceTypeException` | manifest 未宣告 `foregroundServiceType` | manifest 宣告 type + `<uses-permission>`，再用 ServiceCompat.startForeground |
| 啟動 foreground service 拋 `SecurityException` | 權限寫在 `<service android:permission>` 而不是 `<uses-permission>` | 改用 `<uses-permission>` 宣告 `FOREGROUND_SERVICE` 與 type 專屬權限 |
| Native crash on 16 KB device | .so 未 16 KB align | NDK r28+ 重編、第三方升級 |
| `kapt` build 仍跑 | 殘留 plugin 或 dataBinding | 移除 kotlin-kapt、改 ViewBinding |

## Cross-Skill References

- `@project-bootstrapping`：新專案直接套用本 skill 的版本基準與 Convention Plugin。
- `@tech-stack-migration`：技術棧語意層遷移（View→Compose、RxJava→Flow）由它負責，本 skill 只管平台版本。
- `@ui-ux-engineering`：Edge-to-Edge 視覺規範、Adaptive layout、Material 3 Expressive 細節。
- `@navigation-patterns`：Predictive Back 與 Navigation 2.x / Navigation 3 整合。
- `@release-automation`：CI 端 JDK/Gradle 版本切換、Configuration Cache 設定。
- `@supply-chain-security`：升級伴隨的依賴審查與 SBOM 重生。

## Quick Checklist

- [ ] Gradle 9.6+ / AGP 9.5+ / JDK 21 已升級且 CI 綠燈
- [ ] 已移除 `org.jetbrains.kotlin.android`，`kotlinOptions` 改為 `kotlin { compilerOptions }`，未依賴 `builtInKotlin=false` 過渡
- [ ] `gradle.properties` 已移除遷移期旗標 `android.builtInKotlin`、`android.newDsl`、`android.uniquePackageNames`、`android.enableAppCompileTimeRClass`，且沒有加入 `android.disallowKotlinSourceSets=false`（官方 `agp-9-upgrade` Step 6 與 Guidelines）
- [ ] kapt 全數移除，改用 KSP2，並記錄遷移前後建構時間
- [ ] compileSdk 37.1（`compileSdk { version = release(37) { minorApiLevel = 1 } }`）、targetSdk = 36
- [ ] Edge-to-Edge：所有畫面用 `WindowInsets.safeDrawing` 或對應 padding，不依賴 opt-out
- [ ] Predictive Back：沒有依賴 `onBackPressed`，自訂 back handling 已遷移到 callback
- [ ] 大螢幕：不依賴 `screenOrientation` / `resizeableActivity` 鎖定
- [ ] Foreground Service：每個 service 宣告正確 `foregroundServiceType` 與權限
- [ ] 16 KB page size：所有 native .so 對齊（2027-02-01 期限）
- [ ] Android 17（target 37）變更已盤點
- [ ] Photo Picker 已替換 `READ_MEDIA_IMAGES`（如適用）
- [ ] Play Billing Library 版本期限見 versions.md；升級步驟用官方 `play-billing-library-version-upgrade`
- [ ] Baseline Profile 已重新生成，效能無回歸
- [ ] `next_review: 2027-04` 到期前重新審視本 skill
