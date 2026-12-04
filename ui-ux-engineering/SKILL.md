---
name: ui-ux-engineering
description: "Compose UI 工程化：Material 3 Expressive、Edge-to-Edge、Adaptive（List-Detail / Supporting Pane）、Spacing / Typography token、Predictive Back 動畫、Compose Stability、Haptic Feedback、無障礙自動化測試，產出可長期維護的 Design System。使用時機：處理 Compose UI 架構、Design System、Material 3、Edge-to-Edge、Adaptive 版面、互動模式或無障礙時。"
metadata:
  display-name: "UI/UX Engineering"
  legacy-id: "ui_ux_engineering"
---

# UI/UX Engineering

## 與官方 Android Skills 的分工

本技能負責 Design System（token / theme / component 分層）、UI 模式選型與無障礙驗收流程。以下主題的具體步驟以 Google 官方技能為準（安裝方式見 repo README；未安裝時先執行 `scripts/install.ps1` 或 `scripts/install.sh`）：

| 主題 | 官方技能 |
|------|----------|
| Edge-to-Edge、insets、IME、系統列對比 | `edge-to-edge` |
| 自適應版面、NavigationSuiteScaffold、Navigation 3 多窗格 | `adaptive` |
| Compose Stability / Strong Skipping、重組效能 | `jetpack-compose-performance` |
| 返回手勢 / Predictive Back（`NavigationBackHandler`） | `navigation-event` |

## Instructions

當問題涉及 Compose UI 架構、Design System、複雜互動模式、Edge-to-Edge、Adaptive、a11y 時載入。本 skill 不處理導航（→ `@navigation-patterns`）、不處理效能 profiling（→ `@deep-performance-tuning`）。Material 3 Expressive 的 dynamic color 與 motion token 為 2026 預設。

## When to Use

- Scenario A：新專案 Design System 建立
- Scenario B：舊專案新增 UI 功能
- Scenario D：UI 重組過多 / 卡頓的視覺面排查（profiling 端在 `@deep-performance-tuning`）
- Edge-to-Edge 強制執行後 layout 重整
- 把 Figma Token 帶進來、版本化
- a11y 自動化掃描

## When NOT to Use

- 導航與 Predictive Back 路由邏輯 → `@navigation-patterns`
- Compose 命名與 modifier 順序規則 → `@coding-style-conventions`
- Macrobenchmark / Baseline Profile → `@deep-performance-tuning`
- 平台升級造成的行為變更 → `@platform-modernization-2026`

## Example Prompts

- 「Material 3 Expressive 的 dynamic color 怎麼接？需要 fallback palette 嗎？」
- 「升 targetSdk 36 後底部被導覽列蓋住，opt-out 也沒用了，Edge-to-Edge 該怎麼處理？」
- 「平板要做 List-Detail Pane，Compose Adaptive 怎麼用？」
- 「Compose 重組過多，stability config 怎麼配？」
- 「TalkBack 自動化測試，Espresso Accessibility 怎麼接 CI？」

## Workflow

1. **Token 層**：Color / Typography / Spacing / Shape / Motion 五類 token 定義。
2. **Theme**：`MaterialTheme` + Expressive 擴充 + `CompositionLocalProvider` 提供自家 token。
3. **Component 層**：基於 token 封裝 Button/Card/TextField 等基礎元件。
4. **Pattern 層**：Adaptive、Collapsing、Shared Element、List-Detail。
5. **a11y + Edge-to-Edge** 收尾，Espresso Accessibility CI gate。

## Practical Notes

> 版本號以 `android-skill-index` 技能的 [references/versions.md](../android-skill-index/references/versions.md) 為準（單一來源）；下表只記錄本技能特有的最低需求與注意事項。

| 元件 | 推薦 |
|------|------|
| Material 3 | 見 versions.md（需含 Expressive） |
| `androidx.compose.material3.adaptive` | 見 versions.md |
| Dynamic Color | Android 12+ 啟用、低版本 fallback |
| Edge-to-Edge | targetSdk 35 強制；targetSdk 36 起 `windowOptOutEdgeToEdgeEnforcement` 失效、不可退出 |
| Predictive Back | 視覺由本 skill；路由由 navigation skill |
| Haptic | `HapticFeedback.performHapticFeedback(HapticFeedbackType.Confirm)` |
| Accessibility 測試 | Espresso Accessibility + Compose semantics test |

## Minimal Template

```
Token: colors / typography / spacing / shape / motion
Theme: AppTheme(dynamicColor = true) with fallback
Components: Button, Card, TextField, EmptyState, LoadingState, ErrorState
Patterns: AdaptivePane, CollapsingTopBar, SharedElement, ListDetailLayout
a11y: contentDescription audit, 48dp touch target, contrast >= 4.5:1
驗收: Quick Checklist
```

## Design System：Token 與 Theme

### Color（Material 3 Expressive + Dynamic Color）

```kotlin
@Composable
fun AppTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    dynamicColor: Boolean = true,
    content: @Composable () -> Unit,
) {
    val colorScheme = when {
        dynamicColor && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S -> {
            val ctx = LocalContext.current
            if (darkTheme) dynamicDarkColorScheme(ctx) else dynamicLightColorScheme(ctx)
        }
        darkTheme -> ExpressiveDarkColorScheme  // brand fallback
        else -> ExpressiveLightColorScheme
    }

    CompositionLocalProvider(
        LocalSpacing provides Spacing(),
        LocalShape provides AppShapes(),
        LocalMotion provides MotionTokens(),
    ) {
        MaterialTheme(
            colorScheme = colorScheme,
            typography = ExpressiveTypography,
            shapes = MaterialTheme.shapes,
            content = content,
        )
    }
}
```

Expressive palette 含 `surfaceContainerHighest`、`surfaceContainerLow`、`onSurfaceVariant`，比舊 M3 顏色更層次。

### Spacing / Shape / Motion Token

```kotlin
@Immutable data class Spacing(
    val xxs: Dp = 2.dp,
    val xs: Dp = 4.dp,
    val sm: Dp = 8.dp,
    val md: Dp = 16.dp,
    val lg: Dp = 24.dp,
    val xl: Dp = 32.dp,
    val xxl: Dp = 48.dp,
)
val LocalSpacing = staticCompositionLocalOf { Spacing() }

@Immutable data class MotionTokens(
    val short: AnimationSpec<Float> = tween(150, easing = FastOutSlowInEasing),
    val medium: AnimationSpec<Float> = tween(300, easing = FastOutSlowInEasing),
)
val LocalMotion = staticCompositionLocalOf { MotionTokens() }
```

Material 3 Expressive 的強調型動態不要自訂 easing 數值，直接讀主題內建的 `MaterialTheme.motionScheme`（舊範例用的 `EmphasizedEasing` 並不存在，會編譯失敗）：

```kotlin
// 空間型動畫（位移、尺寸）與效果型動畫（透明度、顏色）分開取 spec，數值由 M3 主題統一管理
@Composable fun spatial(): FiniteAnimationSpec<Float> = MaterialTheme.motionScheme.defaultSpatialSpec()
@Composable fun effects(): FiniteAnimationSpec<Float> = MaterialTheme.motionScheme.fastEffectsSpec()
```

### Figma Token Sync（版本化）

```
config/design-tokens/
├── tokens.v3.json        # Figma 匯出（Style Dictionary 格式）
└── README.md             # 紀錄 Figma 檔案 URL + commit hash
```

```kotlin
// build-logic plugin: 把 tokens.json 編譯為 Kotlin object
// gradle task: ./gradlew generateDesignTokens
```

每次 Figma 改動 → 提 PR 改 `tokens.v3.json` + 更新 commit hash + 重新 codegen。

## Edge-to-Edge（targetSdk 35 強制、36 不可退出）

```kotlin
override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    enableEdgeToEdge()    // androidx.activity:activity-compose
    setContent { AppTheme { App() } }
}
```

三條最常踩錯的決策（insets 的具體寫法、IME、各元件處理方式以官方 `edge-to-edge` 技能為準）：

1. **M3 元件自己會處理 insets**：`BottomAppBar`、`NavigationBar` 已內建系統列留白，外面不要再加 `Modifier.windowInsetsPadding(WindowInsets.navigationBars)`。
2. **`Scaffold` 的 `innerPadding` 要同時 consume**：套用 `innerPadding` 時一併呼叫 `consumeWindowInsets(innerPadding)`，告訴子畫面「這段 insets 已經處理過」；漏掉的話，子畫面若再處理 insets 會出現雙倍留白。
3. **系統列圖示深淺交給 `enableEdgeToEdge()`**：使用 `ComponentActivity.enableEdgeToEdge()` 時，它會自動處理狀態列 / 導覽列的圖示顏色，不要再手動設 `isAppearanceLightStatusBars` / `isAppearanceLightNavigationBars`。只有改用 `WindowCompat` 版本的 `enableEdgeToEdge` 時才需要手動設定（寫法見官方技能）。

## Adaptive（List-Detail / Supporting Pane）

```kotlin
@OptIn(ExperimentalMaterial3AdaptiveApi::class)
@Composable
fun ProductListDetail() {
    val navigator = rememberListDetailPaneScaffoldNavigator<String>()
    // navigateTo / navigateBack 是 suspend 函式，必須在 coroutine 裡呼叫
    val scope = rememberCoroutineScope()
    // NavigableListDetailPaneScaffold 內建返回處理，不需要再自己寫 BackHandler
    NavigableListDetailPaneScaffold(
        navigator = navigator,
        listPane = {
            AnimatedPane {
                ProductList(onClick = { id -> scope.launch { navigator.navigateTo(ListDetailPaneScaffoldRole.Detail, id) } })
            }
        },
        detailPane = {
            AnimatedPane {
                // 目的地攜帶的資料欄位是 contentKey（舊版叫 content）
                navigator.currentDestination?.contentKey?.let { id -> ProductDetail(id) } ?: EmptyDetailPane()
            }
        },
    )
}
```

寬度 compact 與 medium（< 840dp）一次只顯示 list 或 detail 其中一個；expanded（≥ 840dp）才並排顯示。

專案若使用 Navigation 3，多窗格改用官方 `adaptive` 技能中的 SceneStrategy 做法。

## Complex UI Patterns

### Collapsing Top App Bar（Material 3 內建）

```kotlin
val scrollBehavior = TopAppBarDefaults.exitUntilCollapsedScrollBehavior()

Scaffold(
    modifier = Modifier.nestedScroll(scrollBehavior.nestedScrollConnection),
    topBar = {
        LargeTopAppBar(
            title = { Text("Products") },
            scrollBehavior = scrollBehavior,
        )
    },
) { padding ->
    LazyColumn(contentPadding = padding) { /* items */ }
}
```

不需要再手寫 nested scroll 計算。

### Shared Element Transition

`ProductList` 的 `imageModifier` 參數型別必須宣告為 `@Composable (String) -> Modifier`：lambda 裡呼叫的 `rememberSharedContentState` 是 composable 函式，若宣告成一般的 `(String) -> Modifier` 會編譯失敗。

```kotlin
SharedTransitionLayout {
    AnimatedContent(targetState = screen, label = "shared") { target ->
        when (target) {
            is Screen.List -> ProductList(
                onClick = { /* ... */ },
                imageModifier = { id ->
                    Modifier.sharedElement(
                        rememberSharedContentState("image-$id"),
                        animatedVisibilityScope = this@AnimatedContent,
                    )
                },
            )
            is Screen.Detail -> ProductDetail(
                imageModifier = Modifier.sharedElement(
                    rememberSharedContentState("image-${target.id}"),
                    animatedVisibilityScope = this@AnimatedContent,
                ),
            )
        }
    }
}
```

### Predictive Back 視覺

導航與 cancellation 路徑見 `@navigation-patterns`。返回手勢的處理首選 `NavigationBackHandler`（做法見官方 `navigation-event` 技能）；下面的 `PredictiveBackHandler` 並未棄用、仍可使用，但已不是首選。以下範例示範把手勢 progress（0..1）接到動畫：

```kotlin
val offset = remember { Animatable(0f) }
PredictiveBackHandler { progress ->
    progress.collect { offset.snapTo(it.progress * 200f) }
}
Box(Modifier.offset { IntOffset(offset.value.toInt(), 0) }) { content() }
```

## Compose Stability（避免不必要重組）

啟用 Compiler Metrics（在 `@coding-style-conventions` 已介紹），報告可用來了解每個參數被判定為 stable 或 unstable：

```
# build/compose-reports/MyComposable-composables.txt
restartable scheme("[androidx.compose.ui.UiComposable]") fun MyCard(
  stable user: User
  unstable items: List<Item>     ← 在 Strong Skipping 下不代表有問題
  stable onClick: Function0<Unit>
)
```

判讀原則（依官方 `jetpack-compose-performance` 技能）：

- **Strong Skipping 自 Kotlin 2.0.20 起預設開啟**。開啟後 unstable 參數也能 skip：Compose 用 `===`（是不是同一個物件，O(1)）比較；stable 參數則用 `.equals()`（逐欄位比較）。
- **不要把 `List` 換成 `ImmutableList`，也不要為了「消除 unstable」替含集合的 model 加 `@Stable` / `@Immutable`**：這會讓比較從 O(1) 的 `===` 變成 O(N) 的逐元素 `.equals()`，集合大或用在 Lazy 列表時反而更慢。
- unstable 參數的數量不是效能指標；是否真的卡頓要用 trace / benchmark 量測（`@deep-performance-tuning`）。延後讀取狀態、Lazy key 等具體優化手法見官方 `jetpack-compose-performance`。

## Haptic Feedback（Material 3 Expressive 整合）

```kotlin
val haptic = LocalHapticFeedback.current

Button(onClick = {
    haptic.performHapticFeedback(HapticFeedbackType.Confirm)
    onConfirm()
}) { Text("Submit") }
```

`HapticFeedbackType` 含 `Confirm`、`Reject`、`GestureEnd`、`SegmentTick`。系統會依裝置強度調整。

## Accessibility 自動化

### Compose Semantics 測試

```kotlin
composeTestRule.setContent { AppTheme { ProductCard(product = sample, onClick = {}) } }
composeTestRule.onNodeWithContentDescription("商品 ${sample.name}").assertHasClickAction()
composeTestRule.onAllNodes(isFocusable()).assertCountEquals(3)
```

### Espresso Accessibility（整體掃描）

```kotlin
@Before fun enableA11y() {
    AccessibilityChecks.enable()
        .setRunChecksFromRootView(true)
        .setSuppressingResultMatcher(
            allOf(
                matchesViews(withId(R.id.decorative_image)),
                matchesCheckNames(`is`("DuplicateClickableBoundsCheck")),
            )
        )
}

@Test fun productScreen_passesAccessibility() {
    onView(withId(R.id.compose_view)).check(matches(isDisplayed()))
    // AccessibilityChecks 會在每次 ViewAction 時驗證
}
```

CI 跑 `./gradlew :app:connectedDebugAndroidTest -PaccessibilityChecks=true` 為 a11y gate。注意 `-PaccessibilityChecks` 不是 Gradle 或 AGP 的標準屬性，只是傳入一個專案屬性；要讓它真的開關檢查，專案必須自行接線（例如在 build script 讀這個屬性、再傳給測試）。

### a11y Checklist

- 所有可互動元素 `contentDescription` 或 `Modifier.semantics { contentDescription = ... }`
- 觸控目標 ≥ 48dp（用 `Modifier.minimumInteractiveComponentSize()` 或 `Modifier.size(48.dp)`）
- 顏色對比 ≥ 4.5:1（normal text）/ 3:1（large text）
- 動態字體：`Text(fontSize = MaterialTheme.typography.bodyLarge.fontSize)`，避免 hard-code sp
- 圖片裝飾性 `contentDescription = null`

## Cross-Skill References

- `@coding-style-conventions`：Compose 命名/順序與 Stability config 規則。本 skill 教 token 與 component。
- `@navigation-patterns`：路由與 Predictive Back 邏輯；本 skill 教視覺。
- `@platform-modernization-2026`：Edge-to-Edge（targetSdk 36 不可退出）/ Predictive Back（targetSdk 36 預設啟用）的行為變更。
- `@deep-performance-tuning`：UI 卡頓的 Macrobenchmark / Perfetto 定位。
- `@dependency-injection-mastery`：Theme 配置 / Feature flag 透過 DI 注入。

## Quick Checklist

- [ ] Theme 採 Material 3 Expressive + dynamic color，含 fallback palette
- [ ] Spacing / Shape / Motion token 透過 CompositionLocal 提供
- [ ] Figma token 版本化、commit hash 記錄、自動 codegen
- [ ] `enableEdgeToEdge()` + `WindowInsets.safeDrawing` 全畫面套用
- [ ] Adaptive 用 `ListDetailPaneScaffold` / `SupportingPaneScaffold`
- [ ] 不以 unstable 參數數量為目標；重組效能問題用 trace / benchmark 驗證（見官方 `jetpack-compose-performance`）
- [ ] Predictive Back 視覺 + cancellation 處理
- [ ] Haptic Feedback 套於 confirm/reject 等關鍵互動
- [ ] Espresso Accessibility 在 CI gate；contrast / 48dp / contentDescription 全覆蓋
