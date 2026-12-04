---
name: project-bootstrapping
description: "Android 新專案 / 新模組骨架：Gradle Convention Plugins、Version Catalog、Feature-based package、AGP 9 內建 Kotlin + KSP2 預設、CI 基礎 gate，產出可立即開發的標準化骨架。使用時機：從零建立 Android 專案，或在既有多模組 repo 新增 feature module、設定 Convention Plugins 與 Version Catalog 時。"
metadata:
  display-name: "Project Bootstrapping"
  legacy-id: "project_bootstrapping"
---

# Project Bootstrapping

## 與官方 Android Skills 的分工

本技能負責新專案 / 新模組的骨架、Convention Plugin 與模組邊界規則。以下主題的具體步驟以 Google 官方技能為準（安裝方式見 repo README；未安裝時先執行 `scripts/install.ps1` 或 `scripts/install.sh`）：

| 主題 | 官方技能 |
|------|----------|
| 既有專案升到 AGP 9（內建 Kotlin、新 DSL、kapt→KSP、gradle.properties 清理） | `agp-9-upgrade` |
| 測試環境建置（單元、Compose UI、截圖測試） | `testing-setup` |
| 用 `android` 命令列工具建立專案、管理 SDK 與模擬器 | `android-cli` |

## Instructions

當需要從零建立 Android 專案，或為既有 multi-module repo 增添新 feature module 時載入本 skill。它只負責「骨架」與「Convention」；應用層 DI、資料層、UI 細節分別由對應 mastery skill 處理。版本與工具鏈見 `android-skill-index` 技能的 [references/versions.md](../android-skill-index/references/versions.md)。

## When to Use

- Scenario A：從零建立新專案
- 需要為現有 repo 加 feature module 並套上一致 Convention
- 想把零散 build script 收斂成 Convention Plugins
- 將 Version Catalog 標準化為單一依賴來源

## When NOT to Use

- DI 細節（Hilt module / Custom Component） → `@dependency-injection-mastery`
- Detekt/Ktlint 規則本身的設計 → `@coding-style-conventions`（本 skill 只做接線）
- 平台版本升級（KSP2 遷移、Gradle 9 升級）→ `@platform-modernization-2026`
- 把舊專案改造成新架構 → `@tech-stack-migration`

## Example Prompts

- 「從公司模板建一個新 App，含 build-logic、Compose、Hilt」
- 「幫我寫 AndroidFeatureConventionPlugin，套上之後 feature module 一行就能用」
- 「Version Catalog 怎麼安排 bundles？哪些該綁一起？」
- 「Package 結構用 feature-based，core/feature 怎麼切？」

## Workflow

1. **Template Repo** 或 `gh repo create --template`。
2. **build-logic** 掛 5 個 Convention Plugin（application/library/compose/feature/hilt）。
3. **gradle/libs.versions.toml** 建立，作為唯一依賴來源。
4. **core / feature 雙層** package 結構就位。
5. **CI Gate 基線**（lint / detekt / ktlint / unit test / assemble）；後續細化交給 `@release-automation`。

## Practical Notes

> 版本號以 `android-skill-index` 技能的 [references/versions.md](../android-skill-index/references/versions.md) 為準（單一來源）；下表只記錄本技能特有的最低需求與注意事項。

- 預設工具鏈：Kotlin 2.4.x、KSP 2.3.x、Gradle 9.6+、AGP 9.5+（內建 Kotlin）、JDK 21、compileSdk 37.1、targetSdk 36、minSdk 24。
- 預設 UI：Compose BOM 2026.11.x + Material 3（Expressive 主題已穩定，部分元件仍為實驗性）。
- 預設 DI：Hilt 2.60+ via KSP（不用 kapt）。
- 預設 baseline：Macrobenchmark 模組 + 空白 Baseline Profile（後續 `@deep-performance-tuning` 接管）。
- 不在骨架塞 RxJava、Dagger 2、kapt、ViewBinding（除非明確需求）。

## Minimal Template

```
my-company-android-template/
├── app/
├── benchmark/                      # Macrobenchmark 模組（預埋）
├── build-logic/
│   ├── settings.gradle.kts
│   └── convention/
│       ├── build.gradle.kts
│       └── src/main/kotlin/
│           ├── AndroidApplicationConventionPlugin.kt
│           ├── AndroidLibraryConventionPlugin.kt
│           ├── AndroidComposeConventionPlugin.kt
│           ├── AndroidFeatureConventionPlugin.kt
│           └── AndroidHiltConventionPlugin.kt
├── core/
│   ├── common/         # Extensions / Utils（無 Android 依賴）
│   ├── data/           # Repository impl
│   ├── domain/         # 選用：UseCase（見下方 Package Structure 說明）
│   ├── network/        # Retrofit / Ktor
│   ├── database/       # Room
│   └── ui/             # Design System / Theme
├── feature/
│   └── sample/
├── gradle/libs.versions.toml
├── .editorconfig
├── config/detekt/detekt.yml
└── README.md
```

```bash
gh repo create my-new-app --template my-company/android-template --private
```

## Gradle Convention Plugins

### `build-logic/settings.gradle.kts`

```kotlin
dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
    versionCatalogs {
        create("libs") { from(files("../gradle/libs.versions.toml")) }
    }
}
rootProject.name = "build-logic"
include(":convention")
```

### `build-logic/convention/build.gradle.kts`

```kotlin
plugins { `kotlin-dsl` }

dependencies {
    compileOnly(libs.android.gradle.plugin)
    compileOnly(libs.kotlin.gradle.plugin)
    compileOnly(libs.ksp.gradle.plugin)
    compileOnly(libs.compose.compiler.gradle.plugin)
}

gradlePlugin {
    plugins {
        register("androidApplication") {
            id = "mycompany.android.application"
            implementationClass = "AndroidApplicationConventionPlugin"
        }
        register("androidLibrary") {
            id = "mycompany.android.library"
            implementationClass = "AndroidLibraryConventionPlugin"
        }
        register("androidCompose") {
            id = "mycompany.android.compose"
            implementationClass = "AndroidComposeConventionPlugin"
        }
        register("androidFeature") {
            id = "mycompany.android.feature"
            implementationClass = "AndroidFeatureConventionPlugin"
        }
        register("androidHilt") {
            id = "mycompany.android.hilt"
            implementationClass = "AndroidHiltConventionPlugin"
        }
    }
}
```

### `AndroidLibraryConventionPlugin.kt`

```kotlin
// AGP 9 新 DSL：LibraryExtension 要用 com.android.build.api.dsl 套件下的型別
import com.android.build.api.dsl.LibraryExtension

class AndroidLibraryConventionPlugin : Plugin<Project> {
    override fun apply(target: Project) = with(target) {
        with(pluginManager) {
            apply("com.android.library")
            // AGP 9 內建 Kotlin：不可再套用 org.jetbrains.kotlin.android，否則建置直接失敗
        }

        extensions.configure<LibraryExtension> {
            // Compose 1.13 起要求 API 37.1（minor SDK），用 compileSdk {} 區塊指定
            compileSdk {
                version = release(37) { minorApiLevel = 1 }
            }
            defaultConfig {
                minSdk = 24
                // AGP 9 起檔案不存在會直接建置失敗（Supplied consumer proguard configuration does not exist），
                // 所以每個 library 模組都要建立 consumer-rules.pro（空檔即可）；不需要的話刪掉這行
                consumerProguardFiles("consumer-rules.pro")
            }
            compileOptions {
                // 內建 Kotlin 的 jvmTarget 預設跟隨 targetCompatibility，不必另設 kotlinOptions
                // 注意：原本的 jvmToolchain(21) 拿掉後，編譯改用「執行 Gradle 的 JDK」；需要固定 JDK 時改在 Gradle toolchain 設定
                sourceCompatibility = JavaVersion.VERSION_21
                targetCompatibility = JavaVersion.VERSION_21
            }
        }
    }
}
```

> AGP 8.x 專案（尚未升 AGP 9）仍需 `apply("org.jetbrains.kotlin.android")` 與 `kotlinOptions`；升級步驟見 `@platform-modernization-2026` §AGP 9 升級。

> **根層 `build.gradle.kts` 要用 `apply false` 宣告 Kotlin 相關 plugin**（例如 catalog 的 `kotlin-compose`）。原因：AGP 9 內建 Kotlin 會在執行時自帶 Kotlin Gradle Plugin（KGP），根層沒宣告任何 Kotlin plugin 時，AGP 9.0–9.5 用的是它預設的 KGP 2.2.10，而不是 catalog 裡的 Kotlin 版本；根層宣告了版本 ≥ 2.2.10 的 Kotlin plugin 後，Gradle 才會把 KGP 對齊到該版本。來源：官方 [Migrate to built-in Kotlin](https://developer.android.com/build/migrate-to-built-in-kotlin)「Choose a Kotlin Gradle plugin version」。

### `AndroidHiltConventionPlugin.kt`（KSP-only，無 kapt）

```kotlin
class AndroidHiltConventionPlugin : Plugin<Project> {
    override fun apply(target: Project) = with(target) {
        with(pluginManager) {
            apply("com.google.devtools.ksp")
            apply("com.google.dagger.hilt.android")
        }

        dependencies {
            "implementation"(libs.findLibrary("hilt.android").get())
            "ksp"(libs.findLibrary("hilt.compiler").get())
        }
    }
}
```

> 範例中的 `libs.findLibrary(...)` 不是 Gradle 在 convention plugin 裡直接提供的：要自行定義一個 `Project.libs` extension 取得名為 `libs` 的 version catalog（Now in Android 寫在 build-logic 的 `ProjectExtensions.kt`）。

### `AndroidFeatureConventionPlugin.kt`（一行套滿 feature module）

```kotlin
class AndroidFeatureConventionPlugin : Plugin<Project> {
    override fun apply(target: Project) = with(target) {
        with(pluginManager) {
            apply("mycompany.android.library")
            apply("mycompany.android.compose")
            apply("mycompany.android.hilt")
        }
        dependencies {
            // domain 層是選用的；專案沒有 core:domain 模組時刪掉這行
            "implementation"(project(":core:domain"))
            "implementation"(project(":core:ui"))
            "implementation"(libs.findLibrary("androidx.lifecycle.runtimeCompose").get())
        }
    }
}
```

使用：

```kotlin
// feature/login/build.gradle.kts
plugins { id("mycompany.android.feature") }
android { namespace = "com.mycompany.feature.login" }
```

## Version Catalog（2026-12 基準）

```toml
# gradle/libs.versions.toml
[versions]
agp = "9.5.3"
kotlin = "2.4.21"
ksp = "2.3.14"                 # KSP 2.3 起版本號與 Kotlin 脫鉤
composeBom = "2026.11.01"
hilt = "2.60.1"
room = "2.8.5"                 # Room 3（androidx.room3）套件名不同、只支援 KSP，見 @data-layer-mastery
retrofit = "3.0.0"
okhttp = "5.4.0"
coroutines = "1.11.0"
lifecycle = "2.11.1"
navigation = "2.10.2"          # Navigation 3 是另一個函式庫（androidx.navigation3），見 @navigation-patterns
junit = "4.13.2"
truth = "1.4.4"

[libraries]
android-gradle-plugin = { group = "com.android.tools.build", name = "gradle", version.ref = "agp" }
kotlin-gradle-plugin = { group = "org.jetbrains.kotlin", name = "kotlin-gradle-plugin", version.ref = "kotlin" }
ksp-gradle-plugin = { group = "com.google.devtools.ksp", name = "com.google.devtools.ksp.gradle.plugin", version.ref = "ksp" }
compose-compiler-gradle-plugin = { group = "org.jetbrains.kotlin", name = "compose-compiler-gradle-plugin", version.ref = "kotlin" }

compose-bom = { group = "androidx.compose", name = "compose-bom", version.ref = "composeBom" }
compose-ui = { group = "androidx.compose.ui", name = "ui" }
compose-material3 = { group = "androidx.compose.material3", name = "material3" }
compose-ui-tooling-preview = { group = "androidx.compose.ui", name = "ui-tooling-preview" }

androidx-lifecycle-runtimeCompose = { group = "androidx.lifecycle", name = "lifecycle-runtime-compose", version.ref = "lifecycle" }

hilt-android = { group = "com.google.dagger", name = "hilt-android", version.ref = "hilt" }
hilt-compiler = { group = "com.google.dagger", name = "hilt-android-compiler", version.ref = "hilt" }

room-runtime = { group = "androidx.room", name = "room-runtime", version.ref = "room" }
room-ktx = { group = "androidx.room", name = "room-ktx", version.ref = "room" }
room-compiler = { group = "androidx.room", name = "room-compiler", version.ref = "room" }

retrofit = { group = "com.squareup.retrofit2", name = "retrofit", version.ref = "retrofit" }
okhttp-bom = { group = "com.squareup.okhttp3", name = "okhttp-bom", version.ref = "okhttp" }

[bundles]
compose = ["compose-ui", "compose-material3", "compose-ui-tooling-preview"]
room = ["room-runtime", "room-ktx"]

[plugins]
android-application = { id = "com.android.application", version.ref = "agp" }
android-library = { id = "com.android.library", version.ref = "agp" }
kotlin-compose = { id = "org.jetbrains.kotlin.plugin.compose", version.ref = "kotlin" }
ksp = { id = "com.google.devtools.ksp", version.ref = "ksp" }
hilt = { id = "com.google.dagger.hilt.android", version.ref = "hilt" }
```

## Package Structure（Feature-based）

```
com.example.app/
├── core/
│   ├── common/          # KMP-ready，不依 Android
│   ├── data/            # Repository impl + DataSource
│   ├── domain/          # 選用：UseCase, Model
│   ├── network/         # Retrofit/Ktor + Interceptor
│   ├── database/        # Room
│   └── ui/              # Design System, Theme（Material 3 Expressive）
├── feature/
│   ├── auth/
│   │   ├── data/  domain/（選用）  ui/
│   └── home/
│       ├── data/  ui/
└── app/                 # Application, NavHost, top-level DI
```

**domain 層是選用的**：官方架構指南（[Domain layer](https://developer.android.com/topic/architecture/domain-layer)）把它定位為 optional，只在需要時才加。判斷準則：同一段業務邏輯要被多個 ViewModel 重用，或邏輯複雜到值得獨立測試時才建；否則 ViewModel 直接呼叫 Repository，避免只轉手一次的空殼 UseCase。

**邊界規則**：
- `core:*` 不可依 `feature:*`
- feature 拆成 `api` / `impl` 兩個模組（Now in Android 的做法）：`api` 只放對外的導航 key / 介面，`impl` 放畫面與實作；feature 的 `impl` 只能依賴其他 feature 的 `api`，不可依賴其他 feature 的 `impl`
- `app` 是唯一可依所有 feature `impl` 的模組

## Cross-Skill References

- `@platform-modernization-2026`：版本基準與行為變更（Edge-to-Edge、Predictive Back）。本 skill 套用其 catalog。
- `@dependency-injection-mastery`：Hilt module 設計、Custom Component；本 skill 只套 Hilt plugin。
- `@coding-style-conventions`：Detekt/Ktlint 規則檔；本 skill 只串到 build。
- `@release-automation`：CI workflow 設計；本 skill 只列基線 gate。
- `@navigation-patterns`、`@ui-ux-engineering`、`@data-layer-mastery`：對應領域細節。

## Quick Checklist

- [ ] Template Repo 或 `gh repo create --template` 建立完成
- [ ] `build-logic` 包含 5 個 Convention Plugin（application/library/compose/feature/hilt）
- [ ] `gradle/libs.versions.toml` 為唯一依賴來源
- [ ] compileSdk 37.1、targetSdk = 36、JDK 21、AGP 9（未套用 kotlin-android）、KSP 2.3.x
- [ ] core / feature 邊界規則寫入 README
- [ ] benchmark 模組已預埋
- [ ] CI 基線 gate（lint/detekt/ktlint/unit/assemble）綠燈
- [ ] Detekt + Ktlint 規則檔位於 `config/`
