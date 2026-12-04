---
name: crash-monitoring
description: "Android Crash / ANR / 結構化日誌的實作層：Firebase Crashlytics 安裝與 mapping 上傳、Custom Keys、崩潰前同步收尾、主執行緒阻塞 Watchdog、Memory Warning、Timber、Play Console 與 Firebase 警報聯動。使用時機：安裝或設定 Crashlytics、捕捉 ANR、接結構化日誌、設定崩潰警報等實作工作時；指標與 SLO 設計改用 observability-strategy。"
metadata:
  display-name: "Crash Monitoring"
  legacy-id: "crash_monitoring"
---

# Crash Monitoring

## 與官方 Android Skills 的分工

本技能負責 Crashlytics 安裝與接線、自訂事件與結構化日誌、警報聯動的實作。以下主題的具體步驟以 Google 官方技能為準（安裝方式見 repo README；未安裝時先執行 `scripts/install.ps1` 或 `scripts/install.sh`）：

| 主題 | 官方技能 |
|------|----------|
| ANR 靜態審查與 trace 診斷 | `anr-audit-and-fix` |
| R8 keep 規則檢查與多餘規則清理 | `r8-analyzer` |

## Instructions

當問題涉及 Crashlytics 設定、ANR 捕捉、結構化日誌、警報聯動的「實作」時載入。指標策略、SLO、告警門檻設計請載入 `@observability-strategy`，本 skill 只負責「怎麼裝、怎麼接、怎麼讓 dashboard 收到」。

## When to Use

- Scenario D：效能問題排查
- Scenario E：發布前監控準備
- 規劃 Custom Keys，以及致命崩潰前的同步收尾
- 自寫主執行緒阻塞 Watchdog（自訂事件，前景閾值對齊 input dispatch 5 秒）
- Memory Warning / Background Crash 等冷門信號
- Play Console + Firebase 雙向警報聯動

## When NOT to Use

- SLO 設計、告警閾值矩陣、event schema 設計 → `@observability-strategy`
- 效能根因（Macrobenchmark / Perfetto） → `@deep-performance-tuning`
- CI rollout 自動 halt → `@release-automation`
- App 內加密/防竄改信號 → `@release-automation`

## Example Prompts

- 「Crashlytics 怎麼裝？BuildConfig 與 mapping.txt 上傳要怎麼設？」
- 「想用 Custom Keys 紀錄 build variant 與 user tier，方便在控制台篩選」
- 「Play Console 的 ANR 和自寫 watchdog 抓到的數字對不起來，閾值該怎麼訂？」
- 「Memory Warning 信號怎麼接、要不要當 non-fatal 上報？」
- 「Play Console 看到 ANR 暴增但 Firebase 沒警報，怎麼聯動？」

## Workflow

1. **SDK 安裝**：Firebase BoM 35.x、`firebase.crashlytics` plugin、native symbols（NDK）。
2. **Mapping & Symbols**：CI 自動上傳 R8 mapping.txt 與 NDK 符號表。
3. **User & Custom Keys**：登入後 `setUserId(hash)`；常駐 Custom Keys（tier、locale、ab buckets）。
4. **ANR / Memory / Background** 三類冷門信號接 watchdog。
5. **Timber tree** 統一 log 並橋到 Crashlytics non-fatal。
6. **Velocity / Custom alerts** 在 Firebase Console + Play Console 雙設定，互校。

## Practical Notes

> 版本號以 `android-skill-index` 技能的 [references/versions.md](../android-skill-index/references/versions.md) 為準（單一來源）；下表只記錄本技能特有的最低需求與注意事項。

| 元件 | 版本 | 備註 |
|------|------|------|
| Firebase BoM | 35.x | BoM 是「一個版本號鎖整組 Firebase 函式庫」；35.x 對應 Crashlytics SDK 21.x。BoM 34 起移除 `-ktx` 模組，BoM 35 起 minSdk 24 |
| Crashlytics Gradle Plugin | 3.0+ | 負責上傳 R8 mapping 與 NDK 符號表 |
| 主執行緒阻塞 Watchdog（自寫） | — | 自訂事件，不取代系統 ANR；前景 5s 對齊 input dispatch timeout，背景 10s 為自訂值 |
| Timber | 5.x | Kotlin extensions |
| Play Console Vitals | 持續更新 | 為 ANR rate 真相之源（24-48h 延遲） |

## Minimal Template

```
SDK: Firebase BoM 35.x（Crashlytics SDK 21.x）+ NDK symbols
User scope: setUserId(SHA-256(uid)), 不存原值
Custom Keys: build, build_type, locale, user_tier, ab_buckets
Main-thread watchdog: 5s foreground / 10s background（自訂事件，系統 ANR 由 Crashlytics / Play 回報）
Memory: onTrimMemory 只在 UI_HIDDEN / BACKGROUND 釋放快取，不當警報
Logger: Timber + CrashlyticsTree (INFO+ → log; WARN+ → non-fatal)
Alerts: Crashlytics velocity（單一 issue，門檻於 console 設定）+ Play Console threshold + Slack hook
驗收: Quick Checklist
```

## Crashlytics 安裝

```kotlin
// build.gradle.kts (root)
plugins {
    alias(libs.plugins.google.services) apply false    // com.google.gms.google-services
    alias(libs.plugins.firebase.crashlytics) apply false // com.google.firebase.crashlytics（Gradle plugin 3.x）
}

// app/build.gradle.kts
plugins {
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
}

android {
    buildTypes {
        release {
            // R8 規則檢查見 @deep-performance-tuning 與官方 r8-analyzer
            isMinifyEnabled = true
            isShrinkResources = true
        }
    }
}

dependencies {
    implementation(platform(libs.firebase.bom))   // 版本見 versions.md（Firebase BoM）
    implementation("com.google.firebase:firebase-crashlytics")
    implementation("com.google.firebase:firebase-crashlytics-ndk")  // 若有 native
    implementation("com.google.firebase:firebase-analytics")
}

// CI 上傳 mapping.txt 自動處理：crashlytics plugin 在 :app:assembleRelease 時上傳
// NDK symbols：./gradlew :app:uploadCrashlyticsSymbolFileRelease
```

## Custom Keys

```kotlin
class CrashlyticsUserScope @Inject constructor(
    private val crashlytics: FirebaseCrashlytics,
) {
    fun bind(user: User?) {
        if (user == null) {
            crashlytics.setUserId("")
            return
        }
        crashlytics.setUserId(user.id.sha256())   // 不存原值
        crashlytics.setCustomKeys {
            key("user_tier", user.tier.name)
            key("locale", Locale.getDefault().toLanguageTag())
            key("build", BuildConfig.VERSION_NAME)
            key("build_type", BuildConfig.BUILD_TYPE)
        }
    }
}
```

### 實驗分組 Keys

> 注意：Firebase 的「Custom Signals」是 **Remote Config** 的 `setCustomSignals`（用來做 Remote Config 條件投放），不是 Crashlytics 功能。Crashlytics 端要篩選，一律用 Custom Keys。

```kotlin
// 實驗分組與網路狀態寫成 Custom Keys，崩潰時可在控制台依 key 篩選
crashlytics.setCustomKeys {
    key("ab_checkout_v3", "treatment")
    key("network", connectivityType())
}
```

### 流程上下文 log

```kotlin
crashlytics.log("checkout: payment_started method=$method amount=$amount")
try {
    processPayment()
} catch (e: PaymentException) {
    crashlytics.setCustomKeys {
        key("payment_amount", amount.toLong())
        key("payment_method", method.name)
    }
    crashlytics.recordException(e)
}
```

## 致命崩潰前的同步收尾

Crashlytics **沒有**公開的「致命崩潰 callback」API（官方 `FirebaseCrashlytics` reference 只有 `log`、`recordException`、`setCustomKeys`、`setUserId` 等），崩潰捕捉由 SDK 自動處理。需要在崩潰前 flush buffer 時，改用 Java 標準的 `Thread.setDefaultUncaughtExceptionHandler` 串接：

```kotlin
class CrashFlushHandler(
    private val sessionEnder: SessionEnder,
    private val previous: Thread.UncaughtExceptionHandler?,
) : Thread.UncaughtExceptionHandler {
    override fun uncaughtException(thread: Thread, throwable: Throwable) {
        // 收尾失敗不可吞掉原始崩潰，所以包在 runCatching 裡
        runCatching { sessionEnder.flushSync() }
        // 一定要交回前一個 handler（Crashlytics 的），否則崩潰不會被上報
        if (previous != null) {
            previous.uncaughtException(thread, throwable)
        } else {
            // 沒有前一個 handler 時程序不會自己結束，必須手動終止，否則 App 會卡在半崩潰狀態
            Process.killProcess(Process.myPid())
            exitProcess(10)
        }
    }
}

// Application.onCreate()：在 Firebase 自動初始化之後安裝。官方沒有保證此時 previous 一定是 Crashlytics 的 handler，
// 建議在 debug build 斷言 previous 不為 null，並用一次測試崩潰確認 Crashlytics 仍收得到報告
Thread.setDefaultUncaughtExceptionHandler(
    CrashFlushHandler(sessionEnder, Thread.getDefaultUncaughtExceptionHandler())
)
```

注意：handler 內 **只做短時間的同步收尾**，不可做網路 IO 或等待其他執行緒；處理完必須交回前一個 handler。

## ANR Analysis

### StrictMode（debug only）

```kotlin
class App : Application() {
    override fun onCreate() {
        super.onCreate()
        if (BuildConfig.DEBUG) installStrictMode()
        installMainThreadWatchdog()
        installMemoryCallback()
    }
}

private fun installStrictMode() {
    StrictMode.setThreadPolicy(
        StrictMode.ThreadPolicy.Builder()
            .detectDiskReads()
            .detectDiskWrites()
            .detectNetwork()
            .penaltyLog()
            .penaltyDeath()
            .build()
    )
    StrictMode.setVmPolicy(
        StrictMode.VmPolicy.Builder()
            .detectLeakedClosableObjects()
            .detectActivityLeaks()
            .penaltyLog()
            .build()
    )
}
```

### 主執行緒阻塞 Watchdog（自訂事件，不是系統 ANR）

系統 ANR 不需要自己抓：Crashlytics 已會回報 Android 11+ 裝置的 ANR（它用 `getHistoricalProcessExitReasons` 收集，見 [Crashlytics troubleshooting](https://firebase.google.com/docs/crashlytics/troubleshooting)）；要自己讀系統 ANR 資料，用 `ApplicationExitInfo`（Android 11+）。ANR 的程式碼審查與 trace 診斷見官方 `anr-audit-and-fix`。

下面的 watchdog 定位為「主執行緒長時間阻塞」的**自訂事件**：事件與例外名稱刻意不叫 ANR，避免和 Crashlytics / Play 的系統 ANR 重複計數或混在同一個 issue。

```kotlin
class MainThreadWatchdog(
    private val foregroundTimeoutMs: Long = 5_000,
    private val backgroundTimeoutMs: Long = 10_000,
    private val onBlocked: (Array<StackTraceElement>) -> Unit,
) : Thread("main-thread-watchdog") {
    private val mainHandler = Handler(Looper.getMainLooper())
    @Volatile private var tick = 0L
    @Volatile private var inForeground = true

    fun setForeground(value: Boolean) { inForeground = value }

    override fun run() {
        while (!isInterrupted) {
            val current = tick
            mainHandler.post { tick++ }
            val sleep = if (inForeground) foregroundTimeoutMs else backgroundTimeoutMs
            try { sleep(sleep) } catch (_: InterruptedException) { return }
            if (current == tick) {
                val stack = Looper.getMainLooper().thread.stackTrace
                onBlocked(stack)
                // 同一次阻塞只回報一次：等主執行緒恢復後才進下一輪
                while (current == tick && !isInterrupted) try { sleep(500) } catch (_: InterruptedException) { return }
            }
        }
    }
}

// 例外類別名稱會成為 Crashlytics issue 標題，所以不用 Anr 字樣，避免被誤認為系統 ANR
class MainThreadBlockedException(stack: Array<StackTraceElement>) : RuntimeException("Main thread blocked") {
    init { stackTrace = stack }
}
```

接到 Application + ProcessLifecycleOwner：

```kotlin
val watchdog = MainThreadWatchdog { stack ->
    crashlytics.log("main_thread_blocked")
    crashlytics.recordException(MainThreadBlockedException(stack))   // 以 non-fatal 上報
}.apply { isDaemon = true; start() }

ProcessLifecycleOwner.get().lifecycle.addObserver(object : DefaultLifecycleObserver {
    override fun onStart(owner: LifecycleOwner) { watchdog.setForeground(true) }
    override fun onStop(owner: LifecycleOwner) { watchdog.setForeground(false) }
})
```

系統 ANR 依類型有各自的逾時：input dispatch 預設 5 秒；broadcast、service 另有門檻，且隨 intent 旗標與平台版本而異（見官方 [Diagnose and fix ANRs](https://developer.android.com/topic/performance/anrs/diagnose-and-fix-anrs)）。Android vitals 目前只把 input dispatch 類型算進「使用者感知 ANR」，所以前景 watchdog 用 5 秒對齊它；背景 10 秒是自訂值，只用來抓長時間阻塞，不代表系統門檻。

## Memory Warning

`onTrimMemory` 不適合當記憶體警報來源：

- level 數值是 `TRIM_MEMORY_RUNNING_CRITICAL` = 15、`TRIM_MEMORY_UI_HIDDEN` = 20、`TRIM_MEMORY_BACKGROUND` = 40。常見寫法 `level >= TRIM_MEMORY_RUNNING_CRITICAL` 在 App 一進背景（收到 UI_HIDDEN）就成立，會把每次切到背景都誤報成「記憶體吃緊」。
- `TRIM_MEMORY_RUNNING_*` 系列在 API 35 已標 deprecated，API 34 起系統不再送出。

建議只在收到 `TRIM_MEMORY_UI_HIDDEN` / `TRIM_MEMORY_BACKGROUND` 時釋放快取，不上報成事件或 non-fatal。真實記憶體壓力改看 [Android vitals](https://developer.android.com/topic/performance/vitals) 的記憶體用量指標。

## Background Crash 加旗標

背景啟動時 crash 與 foreground crash 的優先級不同；前景 crash 對體驗更敏感。

```kotlin
crashlytics.setCustomKeys {
    key("app_state", if (ProcessLifecycleOwner.get().lifecycle.currentState.isAtLeast(Lifecycle.State.STARTED)) "foreground" else "background")
}
```

## Structured Logging（Timber + CrashlyticsTree）

```kotlin
class App : Application() {
    @Inject lateinit var crashlyticsTree: CrashlyticsTree
    override fun onCreate() {
        super.onCreate()
        Timber.plant(if (BuildConfig.DEBUG) Timber.DebugTree() else crashlyticsTree)
    }
}

class CrashlyticsTree @Inject constructor(
    private val crashlytics: FirebaseCrashlytics,
) : Timber.Tree() {
    override fun log(priority: Int, tag: String?, message: String, t: Throwable?) {
        if (priority < Log.INFO) return
        crashlytics.log("[$tag] $message")
        if (priority >= Log.WARN && t != null) {
            crashlytics.recordException(t)
        }
    }
}
```

| Level | 使用場景 |
|-------|----------|
| VERBOSE | API body / state machine trace（debug only） |
| DEBUG | 開發除錯 |
| INFO | 重要里程碑（login success / payment started） |
| WARN | 潛在問題（retry / cache miss） |
| ERROR | 可恢復錯誤（network timeout） |

避免在 `Timber.e()` 帶整個物件 `toString()`，太肥；只帶必要 key。

## Dashboard & Alerting

### Crashlytics Velocity Alert

Velocity alert 針對的是**單一 issue**（一群相似的 crash 或 ANR）急遽增加，不是整體崩潰率或 ANR rate 警報（[官方說明](https://firebase.google.com/docs/crashlytics/velocity-alerts)）。門檻以受影響比例與最少受影響使用者數定義，在 Firebase console → Settings → Alerts 設定，數值以 console 為準。整體 crash / ANR rate 的告警門檻設計見 `@observability-strategy`。

### Crashlytics Issue Alert

新 issue 出現 + impact > N users → Slack via webhook。

### Play Console Vitals 雙保險

```yaml
# .github/workflows/play-vitals-watch.yml
on: { schedule: [{ cron: '0 */2 * * *' }] }
jobs:
  check:
    runs-on: ubuntu-24.04
    steps:
      - uses: google-github-actions/auth@v2
      - run: |
          rate=$(gcloud play androidpublisher v3 ... metrics anrRate)
          if (( $(echo "$rate >= 0.47" | bc -l) )); then
            curl -X POST $SLACK_WEBHOOK -d '{"text":"Play Console ANR rate '$rate'% above Vitals 不良行為門檻（bad behavior threshold）"}'
          fi
```

Play Console 有 24-48h 延遲，但分母真實；Firebase 即時但採樣可能不全。兩者比對發現偏差 → 檢查 SDK 初始化失敗或事件去重問題（→ `@observability-strategy`）。

## Cross-Skill References

- `@observability-strategy`：SLO 設計、告警閾值矩陣、event schema、feedback loop。本 skill 是其「實作層」。
- `@deep-performance-tuning`：根因定位（Macrobenchmark / Perfetto）。
- `@release-automation`：rollout 自動 halt、Play Console 操作；本 skill 提供觸發信號。
- `@supply-chain-security`：mapping.txt 上傳鏈、簽章 token；本 skill 只用結果。
- `@platform-modernization-2026`：Android 14+ 行為變更（ForegroundServiceTypeException 等）。

## Quick Checklist

- [ ] Firebase BoM 35.x，Crashlytics + NDK symbols 安裝
- [ ] R8 mapping.txt 與 NDK symbols 在 CI 自動上傳
- [ ] `setUserId` 用 hash，不存原 PII
- [ ] Custom Keys：build / tier / locale / ab_buckets 常駐
- [ ] 主執行緒阻塞 Watchdog 前景 5s（對齊 input dispatch）/ 背景自訂閾值，事件名稱不叫 ANR
- [ ] StrictMode 僅 debug 開啟
- [ ] `onTrimMemory` 只用 UI_HIDDEN / BACKGROUND 釋放快取，不當記憶體警報
- [ ] Background vs Foreground crash 區分（custom key `app_state`）
- [ ] Timber + CrashlyticsTree：INFO 進 log，WARN+ 進 non-fatal
- [ ] Velocity Alert（單一 issue）已設定 + Play Console Vitals 警報雙設定 + Slack hook
- [ ] Play Console vs Crashlytics 數據定期對校（差異 > 10% 警示）
