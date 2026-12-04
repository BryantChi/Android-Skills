---
name: dependency-injection-mastery
description: "Hilt 進階用法：Assisted Injection、Custom Components / Scopes、Multi-binding、EntryPoint 跨模組安全、KSP 處理器、@UninstallModules 測試策略，產出可測試的多模組 DI 架構。使用時機：Hilt 已就位後的 scope 設計、跨模組存取、multi-binding 或測試替換問題時；Dagger→Hilt 遷移改用 tech-stack-migration。"
metadata:
  display-name: "Dependency Injection Mastery"
  legacy-id: "dependency_injection_mastery"
---

# Dependency Injection Mastery

## Instructions

當問題涉及 Hilt 進階模式、scope 設計、跨模組存取、測試替換時載入。Dagger 2 → Hilt 的「遷移步驟」由 `@tech-stack-migration` 為唯一權威來源，本 skill 不重複（去重）；本 skill 處理 Hilt 已就位後的進階使用。

## When to Use

- Scenario A：新專案 DI 架構建立
- Scenario C：舊專案模組拆分，Hilt 已存在
- Scenario F：KMP 共用模組與 Android 端 DI 整合
- 設計 User Session / Tenant Session 等 Custom Scope
- 多模組間以「介面 + 建構子注入」存取服務；Hilt 無法注入的類別才用 EntryPoint
- 用 Multi-binding 做 plugin 架構

## When NOT to Use

- Dagger 2 → Hilt 遷移步驟 → `@tech-stack-migration`
- Hilt plugin 安裝、KSP 設定（Convention Plugin）→ `@project-bootstrapping`
- 平台升級造成的 KSP 版本問題 → `@platform-modernization-2026`

## Example Prompts

- 「ViewModel 要吃導航參數又要用 Hilt，怎麼接 Assisted？」
- 「想做 User Session Scope，登入後的服務都該綁這個 scope」
- 「多種支付方式想用 plugin 架構，Multi-binding 怎麼設計？」
- 「跨 module 想取得 feature 的服務，又不想直接 import，EntryPoint 怎麼用？」
- 「unit test 想 fake repository，`@TestInstallIn` 怎麼配？」

## Workflow

1. **盤生命週期**：列出實際 scope（App / User / Activity / Screen），對應到 Hilt 內建 component 或 Custom Component。
2. **設計 Module 邊界**：依模組（network / database / repository / usecase）分檔，避免一檔過大。
3. **Qualifier**：相同型別不同實例（IO/Default/Main dispatcher、Auth/NoAuth client）用 qualifier 區分。
4. **跨模組存取**：介面放 `core` 的 api 模組、實作模組提供綁定、使用端用建構子注入（dependency inversion）；`@EntryPoint` 只用於 ContentProvider 等 Hilt 不支援注入的類別。遠離 `applicationContext.applicationContext as App`。
5. **測試**：`@TestInstallIn(replaces = [RealModule::class])` + `HiltAndroidRule`，可重組整個 graph。

## Practical Notes

> 版本號以 `android-skill-index` 技能的 [references/versions.md](../android-skill-index/references/versions.md) 為準（單一來源）；下表只記錄本技能特有的最低需求與注意事項。

| 項目 | 推薦做法 |
|------|----------|
| 編譯器 | KSP 2.x（**不用 kapt**） |
| Hilt 版本 | 2.52+ |
| Compose ViewModel | `hiltViewModel<VM, Factory> { factory.create(...) }`，來自 `androidx.hilt:hilt-lifecycle-viewmodel-compose`（import `androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel`） |
| Worker | `@HiltWorker` + `HiltWorkerFactory`；Application 需實作 `Configuration.Provider`，並移除 WorkManager 預設 initializer |
| 第三方無法注入 | `@EntryPoint` from non-Hilt class |
| 測試替換 | `@TestInstallIn(replaces = [...])` |
| Scope 過度設計風險 | **能用 `@Singleton` 解決就不要建 Custom Component** |

## Minimal Template

```
目標: <例：登入後的服務綁 User Session>
Scope 對應:
  - SingletonComponent: Network, Database, Analytics
  - ActivityRetainedComponent: NavigationRouter
  - ViewModelComponent: 表單 state holder
  - UserSessionComponent (custom): UserPreferences, FeatureFlags
Module 結構:
  - core:network/di/NetworkModule
  - core:database/di/DatabaseModule
  - feature:checkout/di/CheckoutBindModule
Qualifier: @IoDispatcher, @AuthenticatedClient
測試替換: @TestInstallIn 在 androidTest/
驗收: Quick Checklist
```

## 選型：Hilt 還是其他 DI

只列有出處的事實；本技能內容以 Hilt 為主。

- **Android-only 專案**：Android 官方推薦 Hilt（[Dependency injection with Hilt](https://developer.android.com/training/dependency-injection/hilt-android)）。
- **業界案例**：Cash App（[Cash Android Moves to Metro](https://code.cash.app/cash-android-moves-to-metro)）與 Square（[Metro Migration at Square Android](https://engineering.block.xyz/blog/metro-migration-at-square-android)）已從 Dagger 2 + Anvil 遷到 Metro，並公開了建置時間的量測數據。但要注意：
  - 兩家都是從 **Dagger + Anvil** 遷移，不是從 Hilt 遷移，不能直接套用到 Hilt 專案的評估。
  - Square 的文章指出 Metro 目前沒有提供穩定的擴充點（extension points），擴充需求要自行承擔變動風險。
- **KMP 共享層**：【推論】Hilt 綁定 Android，KMP 的 commonMain 需要 Hilt 以外的方案（例如 Koin、kotlin-inject、Metro）——依據：Hilt 的元件階層建立在 Android 類別上；尚未逐一查證各方案的 KMP 支援現況，選用前請查各自官方文件。

## Assisted Injection

### Compose ViewModel 接導航參數

`SavedStateHandle` 由 Hilt 照一般依賴注入，只有導航參數（`productId`）標 `@Assisted`。`hiltViewModel` 來自 `androidx.hilt:hilt-lifecycle-viewmodel-compose`。

```kotlin
import androidx.compose.runtime.Composable
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import dagger.assisted.Assisted
import dagger.assisted.AssistedFactory
import dagger.assisted.AssistedInject
import dagger.hilt.android.lifecycle.HiltViewModel

@HiltViewModel(assistedFactory = DetailViewModel.Factory::class)
class DetailViewModel @AssistedInject constructor(
    @Assisted private val productId: String,
    savedStateHandle: SavedStateHandle,
    private val repository: ProductRepository,
) : ViewModel() {
    @AssistedFactory
    interface Factory { fun create(productId: String): DetailViewModel }
}

@Composable
fun DetailScreen(productId: String) {
    val viewModel = hiltViewModel<DetailViewModel, DetailViewModel.Factory> { factory -> factory.create(productId) }
}
```

### WorkManager

```kotlin
@HiltWorker
class SyncWorker @AssistedInject constructor(
    @Assisted context: Context,
    @Assisted params: WorkerParameters,
    private val repository: Repository,
) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result = runCatching { repository.sync() }
        .map { Result.success() }
        .getOrElse { Result.retry() }
}
```

用 `@HiltWorker` 時，Application 必須實作 `Configuration.Provider`、把注入的 `HiltWorkerFactory` 設進 WorkManager 設定，並從 AndroidManifest 移除 WorkManager 的預設 initializer（因為改了 WorkManager 的設定）。步驟見官方 [Hilt and Jetpack integrations](https://developer.android.com/training/dependency-injection/hilt-jetpack)。

## Custom Hilt Components — 決策矩陣

| 情境 | 建議 |
|------|------|
| 同 App 全程都需要的服務 | `@Singleton` 即可 |
| 跨多個 Activity，但 Activity 重建不重生 | `@ActivityRetainedScoped` |
| 單一 Activity / Fragment / ViewModel 範圍 | 內建對應 scope |
| 登入後才存在、登出時應釋放的服務 | 先用 `@Singleton` 的 session holder 保存可為 null 的狀態（登出時清空）；真的有一整組服務要跟著獨立生命週期建立與釋放，才考慮 Custom Component |
| 多租戶 app 切換 tenant 時釋放 | 同上：先評估 session holder，真有獨立生命週期再用 Custom Component |
| 「我覺得這樣比較乾淨」但無生命週期理由 | ❌ 不要做 |

Dagger 官方（[Hilt custom components](https://dagger.dev/hilt/custom-components)）提醒：不是每個情境都值得一個 custom component，每多一個 component 就多一份理解與維護成本。

### User Session 範例（確定需要 Custom Component 時）

```kotlin
@Scope
@Retention(AnnotationRetention.RUNTIME)
annotation class UserSessionScope

@DefineComponent(parent = SingletonComponent::class)
@UserSessionScope
interface UserSessionComponent

@DefineComponent.Builder
interface UserSessionComponentBuilder {
    fun setUser(@BindsInstance user: User): UserSessionComponentBuilder
    fun build(): UserSessionComponent
}

@EntryPoint
@InstallIn(UserSessionComponent::class)
interface UserSessionEntryPoint {
    fun userPreferences(): UserPreferences
    fun featureFlagSource(): FeatureFlagSource
}

@Singleton
class UserSessionManager @Inject constructor(
    private val componentBuilder: Provider<UserSessionComponentBuilder>,
) {
    // 下方 entryPoint() 是 public inline 函式，會被內嵌到呼叫端，不能存取 private 成員；
    // 改成 @PublishedApi internal 才能編譯，且仍不對模組外公開
    @PublishedApi internal var component: UserSessionComponent? = null

    fun login(user: User) {
        component = componentBuilder.get().setUser(user).build()
    }

    fun logout() {
        component = null
    }

    inline fun <reified T> entryPoint(extract: UserSessionEntryPoint.() -> T): T {
        val c = checkNotNull(component) { "Not logged in" }
        return EntryPoints.get(c, UserSessionEntryPoint::class.java).extract()
    }
}
```

## Multi-binding（Plugin 架構）

### Set

```kotlin
interface PaymentProcessor { fun supports(type: String): Boolean; fun process(amount: Long): Result<Unit> }

@Module
@InstallIn(SingletonComponent::class)
abstract class PaymentBindingModule {
    @Binds @IntoSet abstract fun creditCard(impl: CreditCardProcessor): PaymentProcessor
    @Binds @IntoSet abstract fun paypal(impl: PayPalProcessor): PaymentProcessor
}

class PaymentService @Inject constructor(
    private val processors: Set<@JvmSuppressWildcards PaymentProcessor>,
) {
    fun process(type: String, amount: Long): Result<Unit> =
        processors.first { it.supports(type) }.process(amount)
}
```

### Map（按 key 取）

```kotlin
@MapKey annotation class PaymentTypeKey(val value: PaymentType)

@Module
@InstallIn(SingletonComponent::class)
abstract class PaymentMapModule {
    @Binds @IntoMap @PaymentTypeKey(PaymentType.CREDIT_CARD)
    abstract fun bindCreditCard(impl: CreditCardProcessor): PaymentProcessor
}

class PaymentService @Inject constructor(
    private val processors: Map<PaymentType, @JvmSuppressWildcards Provider<PaymentProcessor>>,
) {
    // Provider 延遲建構，未使用的 processor 不會被生成
    fun process(type: PaymentType, amount: Long) = processors.getValue(type).get().process(amount)
}
```

## 跨模組存取與 EntryPoint

當 `feature:a` 想用 `feature:b` 的服務，**不要直接 import**。依官方模組化指南的 dependency inversion：介面放 `core` 的 api 模組，`feature:b`（或其 impl 模組）實作並用 Hilt module 綁定，`feature:a` 只依賴介面、用**建構子注入**取得（見下方 §Module Organization 的 API/Impl 分離）。

`@EntryPoint` 不是跨模組存取的工具，它只用在 Hilt 不支援注入的類別（例如 ContentProvider、第三方 callback）：

```kotlin
@EntryPoint
@InstallIn(SingletonComponent::class)
interface AnalyticsEntryPoint {
    fun analytics(): Analytics
}

// 非 Hilt class（如某 Util object 或第三方 callback）需要服務時
class LegacyCallback(private val context: Context) {
    private val analytics by lazy {
        EntryPointAccessors
            .fromApplication(context, AnalyticsEntryPoint::class.java)
            .analytics()
    }
}
```

## Qualifier 與 Dispatcher 注入

```kotlin
@Qualifier @Retention(AnnotationRetention.BINARY) annotation class IoDispatcher
@Qualifier @Retention(AnnotationRetention.BINARY) annotation class DefaultDispatcher
@Qualifier @Retention(AnnotationRetention.BINARY) annotation class MainDispatcher

@Module
@InstallIn(SingletonComponent::class)
object DispatcherModule {
    @Provides @IoDispatcher fun io(): CoroutineDispatcher = Dispatchers.IO
    @Provides @DefaultDispatcher fun default(): CoroutineDispatcher = Dispatchers.Default
    @Provides @MainDispatcher fun main(): CoroutineDispatcher = Dispatchers.Main.immediate
}
```

注入：

```kotlin
class Repository @Inject constructor(
    @IoDispatcher private val io: CoroutineDispatcher,
    private val api: Api,
) {
    suspend fun load() = withContext(io) { api.fetch() }
}
```

## 測試替換策略（@TestInstallIn / @UninstallModules）

```kotlin
// androidTest/.../FakeRepositoryModule.kt
@Module
@TestInstallIn(
    components = [SingletonComponent::class],
    replaces = [RepositoryModule::class],
)
abstract class FakeRepositoryModule {
    @Binds abstract fun fake(impl: FakeUserRepository): UserRepository
}

@HiltAndroidTest
class LoginScreenTest {
    @get:Rule val hiltRule = HiltAndroidRule(this)
    @Inject lateinit var repository: UserRepository

    @Before fun setup() = hiltRule.inject()
}
```

單一測試需更精細替換時用 `@UninstallModules(RealModule::class)` + `@BindValue`：

```kotlin
@UninstallModules(RepositoryModule::class)
@HiltAndroidTest
class CheckoutFlowTest {
    @BindValue val userRepository: UserRepository = mockk(relaxed = true)
}
```

## Module Organization（多模組）

```
core/network/di/NetworkModule.kt           # OkHttp, Retrofit base
core/network/di/AuthInterceptorModule.kt
core/database/di/DatabaseModule.kt          # Room
core/data/di/RepositoryModule.kt            # Binds Repository impls
core/domain/di/UseCaseModule.kt             # 通常不需要，UseCase 用 constructor inject
feature/checkout/di/CheckoutModule.kt       # feature-local providers
app/di/AppModule.kt                         # Application-level
```

**API/Impl 分離**：

```
core:network:api    -> 介面與 DTO
core:network:impl   -> Retrofit 實作 + Hilt module（@InstallIn(SingletonComponent::class)）
feature:* 只 implementation core:network:api
app implementation core:network:impl
```

## Cross-Skill References

- `@tech-stack-migration`：**Dagger 2 → Hilt 遷移的唯一權威**。本 skill 不重複，遇到遷移問題請載入它。
- `@project-bootstrapping`：Convention Plugin 套 Hilt + KSP；本 skill 是 Hilt 已就位後的進階。
- `@platform-modernization-2026`：KSP 版本與 Kotlin 版本的對齊。
- `@kotlin-multiplatform`：KMP 端 commonMain 的 expect/actual + 平台 DI 接合。
- `@testing-legacy-strategies`：Hilt test rule 在舊代碼覆寫的策略。

## Quick Checklist

- [ ] kapt 完全移除，全用 KSP 2.x
- [ ] ViewModel 動態參數一律用 `@AssistedInject` + `hiltViewModel<VM, Factory>`
- [ ] Custom Component 僅在「真有獨立生命週期」時建立（先評估 `@Singleton` session holder），並有對應的 lifecycle owner
- [ ] 跨模組存取走 `core` 介面 + 建構子注入，禁止直接 import 對方 impl；`@EntryPoint` 只用於 Hilt 不支援注入的類別
- [ ] 用 `@HiltWorker` 時 Application 已實作 `Configuration.Provider` 並移除預設 initializer
- [ ] Qualifier 區分同型別不同實例
- [ ] Dispatcher 一律用 `@IoDispatcher` 等 qualifier 注入，不直接寫 `Dispatchers.IO`
- [ ] 測試用 `@TestInstallIn` 替換整個 module；單一 case 用 `@UninstallModules` + `@BindValue`
- [ ] 無 circular dependency；用 `Lazy<T>` 或 `Provider<T>` 打破
- [ ] Multi-binding 使用 `Provider<T>` 避免不必要的初始化
