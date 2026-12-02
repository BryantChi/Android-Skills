---
name: navigation-patterns
description: "Compose 導航：Navigation 2.x（NavHost / NavController）與 Navigation 3（NavDisplay / 自持 back stack）的選型與遷移、Type-safe routes、Deep Links / App Links、跨模組 Navigator API、Predictive Back、ViewModel 生命週期、Navigation Testing。使用時機：處理路由設計、導航函式庫選型或遷移、Deep Link、跨模組導航、返回行為或導航測試時。"
metadata:
  display-name: "Navigation Patterns"
  legacy-id: "navigation_patterns"
---

# Navigation Patterns

## Instructions

當問題涉及路由設計、Deep Link、跨模組導航、Predictive Back、Back Stack 行為、Navigation 測試時載入。Adaptive layout（list-detail / supporting pane）由 `@ui-ux-engineering` 接管，本 skill 提供導航接合。

**先分清楚兩個函式庫**：Navigation 3 不是 navigation-compose 的 3.x 版，而是另一個獨立函式庫，API 完全不同。

| | Navigation 2.x | Navigation 3 |
|---|---|---|
| Artifact | `androidx.navigation:navigation-compose` | `androidx.navigation3:navigation3-runtime` / `navigation3-ui` |
| 核心 API | `NavHost` + `NavController` + `composable<T>` | `NavDisplay` + 自己持有的 back stack（`rememberNavBackStack`）+ `entry<T>` |
| Back stack | 由 NavController 管理 | 就是一個 list，`add` / `removeLastOrNull` 直接操作 |
| 適用 | 既有 Nav2 專案 | 新專案；或決定遷移的舊專案（官方遷移指南假設一次性遷移，不涵蓋漸進式並存） |

本文 §Type-safe Routes 到 §Navigation Testing 的範例都是 **Navigation 2.x**；Navigation 3 的寫法集中在 §Navigation 3。

## When to Use

- Scenario A：新專案導航設計
- Scenario B：舊專案擴充與導航橋接
- Predictive Back 強制執行後 layout 與動畫需要重整
- 多模組環境跨 feature 的導航介面設計
- Navigation Testing 與 NavBackStackEntry ViewModel 洩漏排查

## When NOT to Use

- Adaptive layout 視覺設計（List-Detail Pane） → `@ui-ux-engineering`
- Activity → Compose 整體遷移 → `@tech-stack-migration`
- Edge-to-Edge 與 system bar inset → `@platform-modernization-2026` + `@ui-ux-engineering`

## Example Prompts

- 「Navigation 3 出了之後，我該怎麼從 2.8 升上來？」
- 「Deep Link 從 https://example.com/product/123 進來要直接帶 type-safe arg」
- 「Predictive Back 的進度動畫怎麼接？」
- 「跨模組想呼 feature:checkout 但不能直接 import，怎麼做？」
- 「Bottom Nav 切換時 ViewModel 沒被清掉，記憶體一直漲」

## Workflow

1. **路由型別化**：所有路由用 `@Serializable` data class，禁字串路由。
2. **Deep Link 規劃**：先列 URI matrix（domain × path × query），再對應到 route。
3. **跨模組 API**：`core:navigation` 定義 `Navigator` 介面，feature module 提供導航 token / serializable route。
4. **Back Handling**：自訂返回用 `PredictiveBackHandler`（Nav3 的 `NavDisplay` 已內建返回與 predictive back，不要再自刻一套）；ViewModel 不持有 NavController / back stack。
5. **Testing**：Nav2 用 `TestNavHostController` + `composeTestRule`，驗證 route + arguments + back stack；Nav3 的 back stack 是自己持有的 list，直接斷言其內容。

## Practical Notes

> 版本號以 `android-skill-index` 技能的 [references/versions.md](../android-skill-index/references/versions.md) 為準（單一來源）；下表只記錄本技能特有的最低需求與注意事項。

| 元件 | 版本 | 備註 |
|------|------|------|
| Navigation 2.x | `navigation-compose` 2.8+ | type-safe routes 從 2.8 起支援 |
| Navigation 3 | `navigation3-*` 1.x | 需 compileSdk 36+；ViewModel 綁 entry 需另加 `androidx.lifecycle:lifecycle-viewmodel-navigation3` |
| `PredictiveBackHandler` | `androidx.activity:activity-compose` | 穩定、未棄用；底層新 API 為 `androidx.navigationevent`（`NavigationBackHandler`） |
| Predictive back | targetSdk 36 + Android 16 裝置預設啟用 | 此時 `onBackPressed` 不再被呼叫；暫時退出可設 `enableOnBackInvokedCallback="false"` |
| Type-safe routes | `@Serializable` + Kotlinx Serialization | 不用 String 路徑 |
| Navigation Testing | `androidx.navigation:navigation-testing` | 可注入 fake destinations |

## Minimal Template

```
路由清單: <Home, Detail(productId), Checkout, Login>
Deep Link 矩陣:
  - https://example.com/product/{id}  → DetailRoute(id)
  - app://example/checkout            → CheckoutRoute
跨模組導航介面: core:navigation/Navigator.kt
Back Handling: PredictiveBackHandler in screens with custom back
測試: TestNavHostController in androidTest/
驗收: Quick Checklist
```

## Type-safe Routes（Navigation 2.8+）

`@Serializable` route 的概念在 Nav3 也通用（Nav3 的 key 另需實作 `NavKey`），但下面的 `NavHost` / `composable<T>` / `toRoute()` 只屬於 Nav2。

```kotlin
@Serializable data object HomeRoute
@Serializable data class DetailRoute(val productId: String, val highlight: Boolean = false)
@Serializable data class CheckoutRoute(val cartId: String)

NavHost(navController, startDestination = HomeRoute) {
    composable<HomeRoute> {
        HomeScreen(onProductClick = { id -> navController.navigate(DetailRoute(id)) })
    }
    composable<DetailRoute> { entry ->
        val route: DetailRoute = entry.toRoute()
        DetailScreen(route)
    }
}
```

**禁止**：`navController.navigate("detail/${id}")` 字串路由，沒有編譯期保證。

## Deep Links / App Links

### Manifest

```xml
<activity android:name=".MainActivity" android:launchMode="singleTop">
    <intent-filter android:autoVerify="true">
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="https" android:host="example.com" />
        <data android:pathPrefix="/product" />
        <data android:pathPrefix="/checkout" />
    </intent-filter>
</activity>
```

### `assetlinks.json`

```json
[{
  "relation": ["delegate_permission/common.handle_all_urls"],
  "target": {
    "namespace": "android_app",
    "package_name": "com.example.app",
    "sha256_cert_fingerprints": ["AA:BB:..."]
  }
}]
```

驗證：

```bash
adb shell pm get-app-links com.example.app
# Domain verification state: example.com -> verified
```

### 與 type-safe route 結合

```kotlin
composable<DetailRoute>(
    deepLinks = listOf(navDeepLink<DetailRoute>(basePath = "https://example.com/product"))
) { entry ->
    val route: DetailRoute = entry.toRoute()
    DetailScreen(route)
}
```

`navDeepLink<DetailRoute>` 會自動把 `/product/{productId}?highlight={highlight}` 路徑映射到 data class 欄位。

### 進入時驗證

```kotlin
class DetailViewModel @AssistedInject constructor(
    @Assisted private val productId: String,
    private val productRepo: ProductRepository,
) : ViewModel() {
    init {
        require(productId.isNotBlank()) { "Invalid productId from deep link" }
    }
}
```

deep link 進入的參數一律當作 untrusted input 校驗。

## Multi-Module Navigation

### 介面在 `core:navigation`

```kotlin
// core:navigation
@Serializable sealed interface NavigationCommand {
    @Serializable data class ToDetail(val productId: String) : NavigationCommand
    @Serializable data class ToCheckout(val cartId: String) : NavigationCommand
    @Serializable data object Back : NavigationCommand
}

interface Navigator {
    val commands: Flow<NavigationCommand>
    suspend fun navigate(command: NavigationCommand)
}

@Singleton
class NavigatorImpl @Inject constructor() : Navigator {
    private val _commands = MutableSharedFlow<NavigationCommand>(extraBufferCapacity = 8)
    override val commands = _commands.asSharedFlow()
    override suspend fun navigate(command: NavigationCommand) { _commands.emit(command) }
}
```

### feature 端只發 command，**不持有 NavController**

```kotlin
// feature:home
class HomeViewModel @Inject constructor(private val navigator: Navigator) : ViewModel() {
    fun onProductClick(id: String) {
        viewModelScope.launch { navigator.navigate(NavigationCommand.ToDetail(id)) }
    }
}
```

### app 模組單一處 collect

```kotlin
@Composable
fun AppNavHost(
    navigator: Navigator,
    // 預設自己建立；測試時可注入 TestNavHostController
    navController: NavHostController = rememberNavController(),
) {
    LaunchedEffect(Unit) {
        navigator.commands.collect { cmd ->
            when (cmd) {
                is NavigationCommand.ToDetail -> navController.navigate(DetailRoute(cmd.productId))
                is NavigationCommand.ToCheckout -> navController.navigate(CheckoutRoute(cmd.cartId))
                NavigationCommand.Back -> navController.popBackStack()
            }
        }
    }
    NavHost(navController, startDestination = HomeRoute) { /* ... */ }
}
```

## Predictive Back Animation

targetSdk 36 且跑在 Android 16 以上裝置時，系統 predictive back 動畫預設啟用，`onBackPressed` 不再被呼叫、`KEYCODE_BACK` 不再派發；所有返回邏輯必須走 `OnBackPressedCallback` / `BackHandler` / `PredictiveBackHandler`。尚未完成遷移時，可在 `AndroidManifest.xml` 暫時退出：

```xml
<!-- 暫時退出系統動畫；OnBackPressedCallback 與 Compose BackHandler 仍會被呼叫 -->
<application android:enableOnBackInvokedCallback="false">
```

### Compose 端

```kotlin
@Composable
fun EditScreen(state: EditState, onBack: () -> Unit) {
    PredictiveBackHandler(enabled = state.hasUnsavedChanges) { progress ->
        try {
            progress.collect { event ->
                // 0.0 → 1.0；可同步動畫進度
                animatableOffset.snapTo(event.progress * screenWidth)
            }
            // 完成
            confirmDiscard()
            onBack()
        } catch (_: CancellationException) {
            // 使用者取消（鬆手返回）
            animatableOffset.animateTo(0f)
        }
    }
}
```

### 返回轉場客製（Navigation 2.x）

Nav2 在 `NavHost` 上用 `popEnterTransition` / `popExitTransition` 客製返回轉場（Nav3 的寫法見 §Navigation 3）：

```kotlin
NavHost(
    navController,
    startDestination = HomeRoute,
    popExitTransition = { slideOutHorizontally { it } + fadeOut() },
    popEnterTransition = { slideInHorizontally { -it } + fadeIn() },
)
```

## NavBackStackEntry ViewModel 生命週期

### 常見洩漏：ViewModel 持有 Context / Activity

```kotlin
// ❌ 洩漏
class DetailViewModel(val activity: Activity) : ViewModel()

// ✅ 用 hiltViewModel + savedStateHandle
class DetailViewModel @Inject constructor(savedStateHandle: SavedStateHandle) : ViewModel() {
    private val productId: String = savedStateHandle.toRoute<DetailRoute>().productId
}
```

### Bottom Nav 切換造成 ViewModel 不被清

```kotlin
NavHost(navController, startDestination = HomeRoute) {
    // ❌ 預設 saveState = false 但 popUpTo 設 saveState = true 時 ViewModel 不釋放
    // 解法：明確界定哪些 tab 需保留 state
}

bottomNavController.navigate(item.route) {
    popUpTo(bottomNavController.graph.findStartDestination().id) {
        saveState = item.preserveState   // 不是所有 tab 都要 saveState
    }
    launchSingleTop = true
    restoreState = item.preserveState
}
```

### 在 nested graph 共享 ViewModel

```kotlin
@Composable
fun CheckoutFlowScreen(navController: NavController) {
    val parentEntry = remember(navController) {
        navController.getBackStackEntry<CheckoutRoute>()
    }
    val sharedVm = hiltViewModel<CheckoutViewModel>(parentEntry)
}
```

避免在子畫面取 root ViewModel；用最近的 graph entry。

## Navigation Testing

```kotlin
// 測試替身：不發任何導航指令，讓測試直接操作 navController
class FakeNavigator : Navigator {
    override val commands: Flow<NavigationCommand> = emptyFlow()
    override suspend fun navigate(command: NavigationCommand) = Unit
}

@HiltAndroidTest
class NavigationTest {
    @get:Rule(order = 0) val hiltRule = HiltAndroidRule(this)
    @get:Rule(order = 1) val composeRule = createAndroidComposeRule<HiltTestActivity>()

    @Test fun deepLinkToDetail_arrivesWithProductId() {
        val navController = TestNavHostController(ApplicationProvider.getApplicationContext())
            .apply { navigatorProvider.addNavigator(ComposeNavigator()) }

        composeRule.setContent {
            AppTheme { AppNavHost(navigator = FakeNavigator(), navController = navController) }
        }

        composeRule.runOnUiThread {
            navController.handleDeepLink(
                NavDeepLinkRequest.Builder
                    .fromUri(Uri.parse("https://example.com/product/p-42"))
                    .build()
            )
        }

        val current: DetailRoute = navController.currentBackStackEntry!!.toRoute()
        assertEquals("p-42", current.productId)
    }
}
```

## Navigation 3

官方文件：[Get started](https://developer.android.com/guide/navigation/navigation-3/get-started)、[Migration guide](https://developer.android.com/guide/navigation/navigation-3/migration-guide)。

### 依賴

```kotlin
dependencies {
    implementation(libs.androidx.navigation3.runtime)   // androidx.navigation3:navigation3-runtime
    implementation(libs.androidx.navigation3.ui)        // androidx.navigation3:navigation3-ui
    // ViewModel 綁定到單一 entry 時才需要
    implementation(libs.androidx.lifecycle.viewmodel.navigation3) // androidx.lifecycle:lifecycle-viewmodel-navigation3
    implementation(libs.kotlinx.serialization.core)     // 搭配 org.jetbrains.kotlin.plugin.serialization
}
```

### 最小範例

```kotlin
// 每個 key 都要 @Serializable + NavKey，rememberNavBackStack 才能在設定變更與程序被殺後還原
@Serializable data object HomeKey : NavKey
@Serializable data class DetailKey(val productId: String) : NavKey

@Composable
fun AppNavDisplay() {
    val backStack = rememberNavBackStack(HomeKey)

    NavDisplay(
        backStack = backStack,
        // 返回手勢與 predictive back 由 NavDisplay 內建處理；這裡只負責改 back stack
        onBack = { backStack.removeLastOrNull() },
        entryDecorators = listOf(
            // 自己傳 entryDecorators 時，預設的 saveable state decorator 要自己放回來
            rememberSaveableStateHolderNavEntryDecorator(),
            // 每個 entry 一個 ViewModelStore，entry 被 pop 時 ViewModel 一起清除
            rememberViewModelStoreNavEntryDecorator(),
        ),
        entryProvider = entryProvider {
            entry<HomeKey> {
                HomeScreen(onProductClick = dropUnlessResumed { backStack.add(DetailKey("p-42")) })
            }
            entry<DetailKey> { key -> DetailScreen(key.productId) }
        },
    )
}
```

`dropUnlessResumed` 用來擋住轉場期間的連點，避免同一個畫面被 push 兩次。

### 轉場動畫

`NavDisplay` 層級用 `transitionSpec`（前進）、`popTransitionSpec`（返回）、`predictivePopTransitionSpec`（predictive back 手勢）；單一 entry 用 metadata 覆寫（`NavDisplay.TransitionKey` / `PopTransitionKey` / `PredictivePopTransitionKey`）：

```kotlin
NavDisplay(
    backStack = backStack,
    onBack = { backStack.removeLastOrNull() },
    transitionSpec = {
        slideInHorizontally(initialOffsetX = { it }) togetherWith
            slideOutHorizontally(targetOffsetX = { -it })
    },
    popTransitionSpec = {
        slideInHorizontally(initialOffsetX = { -it }) togetherWith
            slideOutHorizontally(targetOffsetX = { it })
    },
    predictivePopTransitionSpec = {
        slideInHorizontally(initialOffsetX = { -it }) togetherWith
            slideOutHorizontally(targetOffsetX = { it })
    },
    entryProvider = entryProvider { /* ... */ },
)
```

### Deep Link（1.2.0 起）

Nav3 提供比對工具（`androidx.navigation3.runtime.deeplink`），但**不會自動處理 Intent**：要在 Activity 的 `onCreate` / `onNewIntent` 自己比對，再組出初始 back stack。官方文件：[Deep links](https://developer.android.com/guide/navigation/navigation-3/deep-links)。

```kotlin
val detailMatcher = UriDeepLinkMatcher(
    DeepLinkUri("example.com/product/{productId}"),
    serializer<DetailKey>(),
).withBackStack { match -> listOf(HomeKey, match.key) }   // 從 deep link 進來時補上 Home，返回才不會直接離開 App

// Activity.onCreate / onNewIntent
val request = DeepLinkRequest(intent = intent)
val match = listOf(detailMatcher).mapNotNull { it.match(request) }.maxOrNull()
val initialBackStack: List<NavKey> = when (match) {
    null -> listOf(HomeKey)
    is BackStackMatchResult<*, *> -> {
        @Suppress("UNCHECKED_CAST")
        match.backStack as List<NavKey>
    }
    else -> listOf(match.key as NavKey)
}
```

deep link 帶進來的參數一樣要當 untrusted input 校驗（見 §進入時驗證）。

### 從 Navigation 2 遷移

官方遷移指南**假設一次性完成**，不涵蓋 Nav2 與 Nav3 漸進式並存的做法。對照：

| Navigation 2 | Navigation 3 |
|---|---|
| `NavHost` | `NavDisplay` |
| `composable<T>` | `entry<T>` |
| `navigation()` 巢狀圖 | 刪除，改為扁平的 key |
| `dialog<T>` | `entry<T>(metadata = DialogSceneStrategy.dialog())` + `DialogSceneStrategy` |
| `navDeepLink<T>` | `UriDeepLinkMatcher`；自訂參數型別用 `DeepLinkSerializer` 取代 `NavType` |
| 經 `savedStateHandle` 回傳結果 | `ResultEventBus`（需在 `entryDecorators` 加 `rememberResultEventBusNavEntryDecorator()`；只在記憶體中，程序被殺後不保留） |

官方遷移指南**不涵蓋**：超過一層的巢狀導航、在多個 back stack 間移動的共用畫面、自訂 destination 型別。專案有這些情況時，先評估是否值得遷移。

## Cross-Skill References

- `@ui-ux-engineering`：Adaptive layout（List-Detail Pane）的視覺設計，本 skill 接其導航。
- `@platform-modernization-2026`：`enableOnBackInvokedCallback`、Edge-to-Edge inset 處理。
- `@dependency-injection-mastery`：`Navigator` singleton 與 Hilt 整合。
- `@tech-stack-migration`：Activity/Fragment 改 Compose Navigation 的橋接。
- `@data-layer-mastery`：route 帶 ID 而非整個物件，由 ViewModel 從 repo 載入。

## Quick Checklist

- [ ] 已確認專案用 Navigation 2.x 還是 Navigation 3，沒有兩者混用
- [ ] 所有路由為 `@Serializable` data class，無字串路由（Nav3 另需實作 `NavKey`）
- [ ] Deep Link 與 type-safe route 對應且驗證 host
- [ ] `assetlinks.json` 部署且 `adb shell pm get-app-links` 顯示 verified
- [ ] 沒有依賴 `onBackPressed`（targetSdk 36 + Android 16 起不再被呼叫）
- [ ] 自訂 back 用 `PredictiveBackHandler`，含 cancellation 還原
- [ ] 跨模組透過 `Navigator` 介面，feature 不持 NavController
- [ ] Bottom Nav 的 saveState/restoreState 經設計，無 ViewModel 洩漏
- [ ] Nested graph 用 `getBackStackEntry<Route>()` 取共享 VM
- [ ] Navigation Testing 至少覆蓋 deep link 與 back behavior
