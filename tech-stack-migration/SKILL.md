---
name: tech-stack-migration
description: "Android 技術棧遷移的權威指南：View→Compose（含 Fragment）、RxJava→Flow（含 backpressure / timeout 對照）、LiveData→StateFlow、Dagger→Hilt、kapt→KSP2、Accompanist 棄用對照、WorkManager API 演進、測試遷移。使用時機：要把舊技術漸進換成現代等價物時；Dagger→Hilt 與 kapt→KSP 以本技能為來源。"
metadata:
  display-name: "Tech Stack Migration"
  legacy-id: "tech_stack_migration"
---

# Tech Stack Migration

## 與官方 Android Skills 的分工

本技能負責遷移順序、風險控管與各技術間的對照決策。以下主題的具體步驟以 Google 官方技能為準（安裝方式見 repo README；未安裝時先執行 `scripts/install.ps1` 或 `scripts/install.sh`）：

| 主題 | 官方技能 |
|------|----------|
| View / XML→Compose 逐步遷移流程、主題遷移、互通 API | `migrate-xml-views-to-jetpack-compose` |
| AGP 9 下的 kapt→KSP（含 legacy-kapt）具體步驟 | `agp-9-upgrade` |
| 導入 Navigation 3、從 Navigation 2 遷移 | `navigation-3` |

## Instructions

當需要把舊技術棧漸進改為現代等價物時載入。本 skill 是 **Dagger→Hilt 遷移的權威來源**（DI mastery 與 platform_modernization 都指向這裡，避免講法不一致）；kapt→KSP 在 AGP 9 的具體步驟以官方 `agp-9-upgrade` 為準，本技能只負責遷移順序與風險。遷移前必先有測試安全網（→ `@testing-legacy-strategies`）。

## When to Use

- Scenario C：舊專案現代化
- View → Compose（含 Fragment → Composable）
- RxJava 全套 → Coroutines/Flow
- LiveData → StateFlow
- Dagger 2 → Hilt
- kapt → KSP2
- 用 Accompanist 的功能想換到主 Compose API
- WorkManager Listenable→Coroutine、RxJava 版改 Coroutines 版

## When NOT to Use

- Hilt 已就位後的進階使用 → `@dependency-injection-mastery`
- KMP 抽取（要把 Android 模組改 commonMain）→ `@kotlin-multiplatform`
- 平台版本升級（targetSdk、Gradle、Kotlin 主版本）→ `@platform-modernization-2026`
- 為舊代碼補測試 → `@testing-legacy-strategies`

## Example Prompts

- 「Fragment 改 Composable，complex navigation 怎麼處理？」
- 「我們用了 RxJava2 大量 backpressure，改 Flow 怎麼映射？」
- 「LiveData 過半 ViewModel 想統一改 StateFlow，有哪些坑？」
- 「Dagger 2 巨 graph 怎麼漸進改 Hilt 不爆掉？」
- 「Accompanist Pager / Permissions / SystemUiController 都棄用了，要換什麼？」

## Workflow

1. **建測試安全網**：先載 `@testing-legacy-strategies` 加 characterization tests + visual regression。
2. **設定回歸指標**：APK size、cold start、jank、crash-free 等基準。
3. **單一維度遷移**：一次只動一個技術（UI 或 Stream 或 DI）。
4. **可驗證 PR**：每個 PR ≤ 1 螢幕或 1 ViewModel 規模。
5. **指標驗收**：每次 merge 後對比基準，超出閾值停。

## Practical Notes

> 版本號以 `android-skill-index` 技能的 [references/versions.md](../android-skill-index/references/versions.md) 為準（單一來源）；下表只記錄本技能特有的最低需求與注意事項。

| 從 | 到 | 推薦時機 | 注意 |
|---|---|----------|------|
| View XML | Compose | 全部 | 用 `ComposeView` 漸進嵌入 |
| Fragment | Composable + Navigation 3 | 大多場景 | 複雜 lifecycle 維持 Fragment 殼 |
| RxJava 2/3 | Coroutines + Flow | Kotlin 程式碼庫建議改用 | 可用 `kotlinx-coroutines-rx3` 讓 Rx 與 Flow 互轉、漸進遷移；注意 backpressure / cancellation |
| LiveData | StateFlow / SharedFlow | Kotlin 程式碼庫建議改用 | LiveData 未棄用，ViewModel 中繼續使用仍正常；UI 端用 `collectAsStateWithLifecycle` |
| Dagger 2 | Hilt | 全部 | 從 Singleton 開始逐步遷移，舊存取點用 `EntryPoints.get(...)` |
| kapt | KSP 2.x | 全部 | DataBinding 仍綁 kapt；官方未宣告棄用，但建議改用 View Binding |
| Accompanist Pager | `androidx.compose.foundation.pager` | 立即 | 已主線化 |
| Accompanist SystemUiController | `enableEdgeToEdge()` + WindowInsets | 立即 | 配 `@platform-modernization-2026` |
| Accompanist Permissions | `androidx.activity.compose.rememberLauncher...` 或 Accompanist 仍維護版 | 視情況 | |
| WorkManager RxWorker | CoroutineWorker | 全部 | |

## Minimal Template

```
遷移範圍: <例：Fragment X 換 Composable>
測試安全網: characterization 5 cases + screenshot 3 states
回歸指標: cold start ms, jank %, crash-free
PR 拆分: 1 file ≈ 1 PR
驗收: Quick Checklist
```

## View → Compose

本節只保留遷移順序與決策；逐步遷移流程（截圖基準、Compose Preview、互通 API 細節、主題遷移）見官方 `migrate-xml-views-to-jetpack-compose`。

### Compose 嵌入 XML（過渡期）

```kotlin
class LegacyActivity : AppCompatActivity() {
    override fun onCreate(s: Bundle?) {
        super.onCreate(s)
        setContentView(R.layout.activity_legacy)
        findViewById<ComposeView>(R.id.compose_view).apply {
            setContent { AppTheme { NewFeatureCard(viewModel = ...) } }
        }
    }
}
```

Activity 裡的 `ComposeView` 不必另設策略：預設的 `DisposeOnDetachedFromWindowOrReleasedFromPool` 會在 View 脫離視窗時釋放 Composition（放在 `RecyclerView` 這類回收池中時，則在回收池脫離視窗或項目被丟棄時釋放）。真正需要設定的是 **Fragment**：Fragment 的 View 內使用 `ComposeView` 時要設 `ViewCompositionStrategy.DisposeOnViewTreeLifecycleDestroyed`，讓 Composition 跟著 Fragment 的 View 生命週期釋放。

### XML 嵌入 Compose

```kotlin
@Composable
fun MapView(modifier: Modifier = Modifier) {
    AndroidView(
        modifier = modifier,
        factory = { ctx -> MapView(ctx).apply { onCreate(null) } },
        update = { mv -> mv.getMapAsync { /* config */ } },
        onRelease = { mv -> mv.onDestroy() },
    )
}
```

`onRelease` 是選填：只有持有資源的 View（如 `MapView`）才需要在這裡釋放，避免 leak。若 `AndroidView` 放在 Lazy 列表裡、希望 View 被重用，則必須提供 `onReset`（沒有 `onReset` 就不會重用 View）。

### Fragment → Composable 完整步驟

| 步驟 | 動作 |
|------|------|
| 1 | Fragment 內 ViewModel 改用 `viewModel()` 並暴露 `StateFlow` |
| 2 | 抽出 UI 為 `@Composable` 接 state + callbacks |
| 3 | Fragment 改用 `ComposeView` 容器只渲染上述 Composable |
| 4 | 確認所有 Fragment lifecycle 行為（`onResume` 計時、`onPause` 暫停動畫）已搬到 Composable 的 `LaunchedEffect` / `DisposableEffect` |
| 5 | 上層 NavGraph 改 Compose Navigation，把 Fragment 殼移除 |
| 6 | 驗證 back stack、Activity result、結果回傳 |

`Activity Result API`：

```kotlin
val launcher = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
    viewModel.onMediaPicked(uri)
}
```

替代 `Fragment.startActivityForResult`。

## RxJava → Flow

### Operator 完整對照

| RxJava | Coroutines / Flow | 備註 |
|--------|-------------------|------|
| `Observable<T>` | `Flow<T>` | cold |
| `Single<T>` | `suspend fun (): T` | 單值 |
| `Maybe<T>` | `suspend fun (): T?` | 可空 |
| `Completable` | `suspend fun (): Unit` | 無回傳 |
| `Flowable<T>` + Backpressure | `Flow<T>` + `buffer / conflate / collectLatest` | 見下 |
| `flatMap` | `flatMapMerge` | 並行 |
| `concatMap` | `flatMapConcat` | 依序 |
| `switchMap` | `flatMapLatest` | 取消舊 |
| `combineLatest` | `combine` | |
| `zip` | `zip` | |
| `merge` | `merge` | |
| `debounce` | `debounce` | |
| `throttleFirst` | 無內建，需自行實作 | `sample` 不是 throttleFirst 的等價物 |
| `throttleLast` / `sample` | `sample` | 取每段時間窗內的最後一個值 |
| `subscribeOn(io)` | `flowOn(IO)` | 影響上游 |
| `observeOn(main)` | 在 main 的 coroutine scope 裡 `collect` | `flowOn` 只影響上游、不能取代 `observeOn`；下游在哪個執行緒跑由收集端的 coroutine context 決定 |
| `retry(3)` | `retry(3) { it is IOException }` | |
| `timeout(5s)` | `withTimeout(5_000)` 或 `timeout(5.seconds)` | Flow 的 `timeout` 仍標 `@FlowPreview`，需 opt-in |
| `onErrorReturn` | `catch { emit(default) }` | |
| `Disposable.dispose()` | `Job.cancel()` / scope 結束自清 | |

### Backpressure 映射

```kotlin
// RxJava: BackpressureStrategy.LATEST
upstream.toFlowable(BackpressureStrategy.LATEST)
    .observeOn(...).subscribe { ... }

// Flow 等價：collectLatest 或 conflate
upstream.conflate().collect { ... }       // 跳過中間值，只處理最新
upstream.buffer(64).collect { ... }       // 有限 buffer
upstream.collectLatest { value ->         // 上游新值來，取消當前 collect
    longRunning(value)
}
```

### 範例：Search debounce

```kotlin
// Before（RxJava）
RxTextView.textChanges(searchEt)
    .debounce(300, TimeUnit.MILLISECONDS)
    .switchMap { q -> api.search(q.toString()).toObservable() }
    .observeOn(AndroidSchedulers.mainThread())
    .subscribe { results -> updateUi(results) }

// After（Flow）
queryFlow
    .debounce(300.milliseconds)
    .flatMapLatest { q -> flow { emit(api.search(q)) } }
    .flowOn(Dispatchers.IO)
    .collect { results -> updateUi(results) }
```

### Test 遷移：TestScheduler → TestDispatcher

```kotlin
// Before
val scheduler = TestScheduler()
upstream.subscribeOn(scheduler).test()
scheduler.advanceTimeBy(300, TimeUnit.MILLISECONDS)

// After
@OptIn(ExperimentalCoroutinesApi::class)
@Test fun search() = runTest {
    val emissions = mutableListOf<List<Result>>()
    val job = launch { searchFlow.toList(emissions) }
    advanceTimeBy(300)
    runCurrent()   // 執行剛好排在 300ms 的 debounce 發送，少了這行 emissions 會是空的
    job.cancel()
    assertEquals(expected, emissions.last())
}
```

`runTest` 自動使用 `TestDispatcher`，`advanceTimeBy` / `runCurrent` 控時。注意 `advanceTimeBy(300)` 只執行排在 300ms **之前**的工作，剛好排在 300ms 的 debounce 發送不會跑，必須再呼叫 `runCurrent()`；否則 `emissions.last()` 會丟 `NoSuchElementException`。

## LiveData → StateFlow

### 步驟

```kotlin
// Step 1: ViewModel 內部加 StateFlow，舊 LiveData 改成投影
class MyViewModel : ViewModel() {
    private val _state = MutableStateFlow(UiState())
    val state: StateFlow<UiState> = _state.asStateFlow()

    @Deprecated("use state", ReplaceWith("state"))
    val stateLive: LiveData<UiState> = state.asLiveData(viewModelScope.coroutineContext)
}

// Step 2: 新 UI（Compose）直接 collect
@Composable
fun Screen(vm: MyViewModel = hiltViewModel()) {
    val s by vm.state.collectAsStateWithLifecycle()
}

// Step 3: 舊 Fragment 觀察 LiveData → 改觀察 StateFlow
viewLifecycleOwner.lifecycleScope.launch {
    repeatOnLifecycle(Lifecycle.State.STARTED) { vm.state.collect { render(it) } }
}

// Step 4: 移除 LiveData 投影
```

**坑**：`MediatorLiveData` / `Transformations.switchMap` 改 `combine` / `flatMapLatest`；`LiveData.observeForever` 在 Flow 沒有等價物，請改成 explicit `MutableSharedFlow(replay = 1)`。

## Dagger → Hilt（唯一權威）

### 共存策略

依官方 Hilt 遷移指南（https://dagger.dev/hilt/migration-guide）：**從 Singleton（Application 層）component 開始，由上往下逐步遷移**。尚未遷移的舊程式碼原本向自家 Dagger Component 取物件的存取點，改用 Hilt 的 `EntryPoints.get(...)` 取得。具體寫法以官方指南為準。

### 漸進步驟

| 階段 | 動作 |
|------|------|
| 1 | App 加 `@HiltAndroidApp`，先遷移 Singleton（Application 層）component |
| 2 | 全部 build 用 KSP（AGP 9 的具體步驟見官方 `agp-9-upgrade`） |
| 3 | 尚未遷移的舊存取點改用 `EntryPoints.get(...)` 取得 Hilt 提供的物件 |
| 4 | 一次處理一個 feature module：把該 module 的 Dagger Subcomponent 改 Hilt Module |
| 5 | 所有 feature 遷完後，移除過渡用的 `EntryPoints` 存取與舊 Dagger Component |

### 常見錯誤

- **`@AssistedInject` 與 Dagger 並存**：必須兩端都用 Hilt 版的 AssistedInject。
- **`@Subcomponent` 直接搬**：Hilt 用 `@DefineComponent` + `@DefineComponent.Builder`，不是 1:1 對應。
- **Custom Scope 衝突**：舊的自訂 scope（如 `@PerActivity`）優先用 `@AliasOf` 對應到 Hilt 內建 scope（如 `@ActivityScoped`），改動最輕；只有真的需要獨立生命週期時才建 Custom Component（見 `@dependency-injection-mastery`）。

## kapt → KSP2

kapt→KSP 在 AGP 9 的具體步驟以官方 `agp-9-upgrade` 為準，本技能只負責遷移順序與風險。本 skill 補充：

- **DataBinding** 仍依 kapt；官方未宣告棄用，但建議改用 View Binding（或改 Compose）。
- **Glide kapt-codegen** → 改 `glide-ksp` 或改用 Coil 3（KMP-ready）。
- **Moshi @JsonClass codegen** → moshi-ksp。

## Accompanist 棄用對照表

| Accompanist | 官方替代 |
|-------------|----------|
| `accompanist-pager` / `pager-indicators` | `androidx.compose.foundation.pager.HorizontalPager / VerticalPager` |
| `accompanist-systemuicontroller` | `enableEdgeToEdge()` + `WindowCompat.getInsetsController` |
| `accompanist-flowlayout` | `androidx.compose.foundation.layout.FlowRow / FlowColumn` |
| `accompanist-swiperefresh` | `material3.pulltorefresh.PullToRefreshBox` |
| `accompanist-placeholder` | 自寫或 `Modifier.placeholder()`（社群） |
| `accompanist-navigation-animation` | Navigation Compose 內建 transitions |
| `accompanist-permissions` | 仍維護，可繼續用；或 `rememberLauncherForActivityResult` |
| `accompanist-insets` | `WindowInsets` 與 `windowInsetsPadding` |

## WorkManager API 演進

```kotlin
// 舊 RxWorker
class MyRxWorker(ctx: Context, params: WorkerParameters) : RxWorker(ctx, params) {
    override fun createWork(): Single<Result> = api.sync()
        .map { Result.success() }
        .onErrorReturn { Result.retry() }
}

// 新 CoroutineWorker
@HiltWorker
class MyWorker @AssistedInject constructor(
    @Assisted ctx: Context, @Assisted params: WorkerParameters,
    private val repo: Repo,
) : CoroutineWorker(ctx, params) {
    override suspend fun doWork(): Result = runCatching { repo.sync() }
        .map { Result.success() }
        .getOrElse { Result.retry() }
}
```

`ListenableWorker` callback 風格也可改用 `await()` extension。

## Cross-Skill References

- `@testing-legacy-strategies`：遷移前的安全網。
- `@dependency-injection-mastery`：Hilt 已就位後的進階用法。
- `@platform-modernization-2026`：Kotlin/Gradle/AGP/KSP 主版本升級。
- `@kotlin-multiplatform`：把 Android-only 模組改 commonMain 的後續。
- `@deep-performance-tuning`：遷移後的回歸量測（cold start、jank）。

## Quick Checklist

- [ ] 遷移前已加 characterization test + screenshot test
- [ ] 設定回歸指標基線（cold start、APK size、jank、crash-free）
- [ ] 一次只動一個維度（UI / Stream / DI）
- [ ] Fragment 內的 `ComposeView` 設 `ViewCompositionStrategy.DisposeOnViewTreeLifecycleDestroyed`
- [ ] 持有資源的 `AndroidView`（如 `MapView`）在 `onRelease` 釋放；Lazy 列表中要重用則提供 `onReset`
- [ ] Flow 取代 RxJava 後 backpressure 行為驗證（conflate / collectLatest）
- [ ] StateFlow 用 `collectAsStateWithLifecycle` 觀察
- [ ] Dagger 與 Hilt 共存階段有明確收斂時間表
- [ ] kapt 全數移除，改 KSP 2.x（DataBinding 改 View Binding 或 Compose）
- [ ] Accompanist 棄用元件已換主線 API
- [ ] 遷移後跑 Macrobenchmark，無 > 5% 退化
