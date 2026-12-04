---
name: data-layer-mastery
description: "Android 資料層：Room Migration / Paging / FTS（含 Room 3 差異）、Retrofit + OkHttp 統一錯誤處理、Offline-First 單一資料來源、Sync Manager + WorkManager、Proto DataStore、Room 與 SQLDelight 決策矩陣。使用時機：處理本地儲存、網路呼叫、快取一致性、離線同步或 DataStore 問題時。"
metadata:
  display-name: "Data Layer Mastery"
  legacy-id: "data_layer_mastery"
---

# Data Layer Mastery

## Instructions

當問題涉及本地儲存、網路、快取一致性、Offline-First 架構時載入。本 skill 預設 Android-only 專案使用 Room；KMP 專案的 SQLDelight 路線由 `@kotlin-multiplatform` 接管，本 skill 提供決策矩陣指向它。

## When to Use

- Scenario A：新專案資料層建立
- Scenario D：資料層效能/一致性瓶頸
- Scenario F：KMP 共享資料層的「Android 端」
- 設計 Sync Manager 與 WorkManager 整合
- SharedPreferences → DataStore 遷移（Preferences 或 Protobuf）
- App 內加密儲存（本技能負責；`@release-automation`、`@supply-chain-security` 都指向這裡）

## When NOT to Use

- KMP 共用資料層的 commonMain 設計 → `@kotlin-multiplatform`
- 純效能 profiling（Macrobenchmark）→ `@deep-performance-tuning`

## Example Prompts

- 「Room 加欄位的 Migration 怎麼寫，怎麼測？」
- 「我們網路錯誤處理散落各 Repository，幫我統一」
- 「Offline-first 但要保證同步順序，WorkManager 怎麼配？」
- 「該用 Preferences DataStore 還是 Protobuf DataStore？」
- 「KMP 專案要不要從 Room 換 SQLDelight？」

## Workflow

1. **選庫**：對照 Room vs SQLDelight 決策矩陣（見 §「決策矩陣」）。
2. **Schema + Migration**：匯出 schema；每次改 schema 優先用 `@AutoMigration`，複雜變更才手寫 Migration，並建 `MigrationTestHelper` 測試。
3. **Network**：統一 `NetworkResult` + interceptor stack（auth header / logging）；401 換 token 交給 OkHttp `Authenticator`。
4. **Repository (SSOT)**：local 為單一來源，remote fetch → save local → flow emit。
5. **Sync Manager**：WorkManager 編排背景同步，含衝突策略與失敗退避。

## Practical Notes

> 版本號以 `android-skill-index` 技能的 [references/versions.md](../android-skill-index/references/versions.md) 為準（單一來源）；下表只記錄本技能特有的最低需求與注意事項。

| 元件 | 版本 / 推薦 | 備註 |
|------|------------|------|
| Room | 2.7+（KMP-ready）；Room 3 見 §Room 3 | KSP2 編譯 |
| Retrofit | 2.11+ / 3.x | 3.x 與 2.x 二進位相容；配 Kotlinx Serialization Converter |
| OkHttp | 4.12+ / 5.x | call timeout、event listener |
| Ktor Client | 3.x | KMP 場景 |
| DataStore Preferences | 1.1+ | 簡單 key-value |
| DataStore Proto | 1.1+ + protobuf-kotlin | 結構化、版本化、推薦預設 |
| Paging | 3.3+ | Compose 整合用 `LazyPagingItems` |
| WorkManager | 2.10+ | KSP 編譯、含 expedited |

## Minimal Template

```
目標: <例：商品列表離線可看，背景每 30 分鐘同步>
本地: Room (entity + dao) 或 Proto DataStore (settings)
遠端: Retrofit + Kotlinx Serialization
快取策略: read-through (local-first emit, fetch update)
同步: WorkManager periodic + OneTime on connectivity
錯誤模型: NetworkResult<T> + DomainError sealed
驗收: Quick Checklist
```

## Room vs SQLDelight 決策矩陣

| 因素 | Room | SQLDelight |
|------|------|------------|
| Android-only 專案 | ✅ 預設 | 可用但無優勢 |
| KMP（Android + iOS）共享 schema | ⚠️ Room 2.7+ 已支援 KMP；iOS 端成熟度以官方 release notes 為準 | ✅ 成熟 |
| 寫 SQL（vs 註解） | 註解為主 | 純 SQL |
| 編譯期檢查 | ✅（query 驗證） | ✅ |
| 與 AndroidX 生態（Paging、WorkManager） | ✅ 原生 | 需 wrapper |
| Reactive（Flow） | ✅ 內建 | ✅ Coroutines extension |
| Migration 工具 | ✅ MigrationTestHelper | 手寫 .sqm |
| **建議** | **Android-only / Compose-first** | **真 KMP 跨 iOS / 純 SQL 偏好** |

選擇 SQLDelight 後請載入 `@kotlin-multiplatform` 看 commonMain 設計。

## Room 3

Room 3.0 於 2026-07-01 成為穩定版（[release notes](https://developer.android.com/jetpack/androidx/releases/room3)）。它是**新的套件**，不是 Room 2 的小版本升級：

| 項目 | Room 2.x | Room 3 |
|------|----------|--------|
| 套件 / artifact | `androidx.room` | `androidx.room3` |
| 註解處理 | KSP、kapt、JavaAP | **只支援 KSP**，只產生 Kotlin 程式碼 |
| DAO 函式 | 可同步呼叫 | 必須是 `suspend`，或回傳 `Flow` 等響應式型別 |
| SQLite 存取層 | SupportSQLite | 移除 SupportSQLite，改用 `SQLiteDriver`；過渡期可用 `room3-sqlite-wrapper` |
| 目標平台 | Android、KMP | 另新增 JS / Wasm |

**升級判斷**：
- 新專案、已全面 KSP + coroutines 的專案 → 可直接評估 Room 3。
- 還有同步 DAO、kapt、或直接使用 SupportSQLite API（含第三方加密庫依賴它）的專案 → 先留在 Room 2.x，把這些依賴清掉再升。
- 套件名改變代表 import 全部要換；用 IDE 的全域取代前先確認 schema 匯出與 Migration 測試（見下節）都在。

## Room 進階

### Migration 與測試

**優先 `@AutoMigration`**：Room 依匯出的 schema JSON 自動產生遷移，前提是每個版本的 schema 都有匯出（用 Room Gradle Plugin 的 `schemaDirectory` 設定）並納入版控。只有自動遷移處理不了的複雜變更（例如要搬移或轉換既有資料）才手寫 Migration。官方說明見 [Migrate your Room database](https://developer.android.com/training/data-storage/room/migrating-db-versions)。

下方手寫範例是 **Room 2.x 寫法**（`SupportSQLiteDatabase`）；Room 3 的 migration API 不同（改用 `SQLiteConnection`），以官方頁為準。

```kotlin
val MIGRATION_1_2 = object : Migration(1, 2) {
    override fun migrate(db: SupportSQLiteDatabase) {
        db.execSQL("ALTER TABLE users ADD COLUMN avatar_url TEXT")
    }
}

val MIGRATION_2_3 = object : Migration(2, 3) {
    override fun migrate(db: SupportSQLiteDatabase) {
        db.execSQL("CREATE TABLE users_new (id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL, email TEXT NOT NULL)")
        db.execSQL("INSERT INTO users_new (id, name, email) SELECT id, name, COALESCE(email,'') FROM users")
        db.execSQL("DROP TABLE users")
        db.execSQL("ALTER TABLE users_new RENAME TO users")
    }
}
```

```kotlin
// androidTest/.../MigrationsTest.kt
@get:Rule val helper = MigrationTestHelper(
    InstrumentationRegistry.getInstrumentation(),
    AppDatabase::class.java,
)

@Test fun migrate1To3() {
    helper.createDatabase(TEST_DB, 1).apply {
        execSQL("INSERT INTO users (id, name, email) VALUES ('u1', 'Alice', NULL)")
        close()
    }
    val db = helper.runMigrationsAndValidate(TEST_DB, 3, true, MIGRATION_1_2, MIGRATION_2_3)
    val cursor = db.query("SELECT email FROM users WHERE id = 'u1'")
    cursor.moveToFirst()
    assertEquals("", cursor.getString(0))
}
```

### Paging 3 + Compose

```kotlin
@Dao interface UserDao {
    @Query("SELECT * FROM users ORDER BY name") fun pagingSource(): PagingSource<Int, UserEntity>
}

class UserRepository @Inject constructor(private val dao: UserDao) {
    fun pagedUsers(): Flow<PagingData<User>> = Pager(
        config = PagingConfig(pageSize = 30, prefetchDistance = 10, enablePlaceholders = false),
        pagingSourceFactory = { dao.pagingSource() },
    ).flow.map { it.map(UserEntity::toDomain) }
}

@Composable
fun UserListScreen(viewModel: UserListViewModel = hiltViewModel()) {
    val items = viewModel.users.collectAsLazyPagingItems()
    LazyColumn {
        items(items.itemCount, key = items.itemKey { it.id }) { i ->
            items[i]?.let { UserRow(it) }
        }
    }
}
```

### Full-Text Search

```kotlin
@Fts4(contentEntity = ArticleEntity::class)
@Entity(tableName = "articles_fts")
data class ArticleFtsEntity(@ColumnInfo("title") val title: String, @ColumnInfo("content") val content: String)

@Dao interface ArticleDao {
    @Query("SELECT * FROM articles WHERE rowid IN (SELECT rowid FROM articles_fts WHERE articles_fts MATCH :query)")
    fun search(query: String): Flow<List<ArticleEntity>>
}
```

## Network Layer

### NetworkResult + safeApiCall

```kotlin
sealed interface NetworkResult<out T> {
    data class Success<T>(val data: T) : NetworkResult<T>
    data class HttpError(val code: Int, val body: String?) : NetworkResult<Nothing>
    data object NetworkUnavailable : NetworkResult<Nothing>
    data class Unknown(val cause: Throwable) : NetworkResult<Nothing>
}

suspend fun <T> safeApiCall(block: suspend () -> T): NetworkResult<T> = try {
    NetworkResult.Success(block())
} catch (e: HttpException) {
    NetworkResult.HttpError(e.code(), e.response()?.errorBody()?.string())
} catch (e: IOException) {
    NetworkResult.NetworkUnavailable
} catch (e: CancellationException) {
    throw e
} catch (e: Throwable) {
    NetworkResult.Unknown(e)
}
```

### Interceptor Stack

```kotlin
@Provides @Singleton
fun okHttp(
    @AuthenticatedToken tokenProvider: TokenProvider,
): OkHttpClient = OkHttpClient.Builder()
    .callTimeout(30, TimeUnit.SECONDS)
    .connectTimeout(10, TimeUnit.SECONDS)
    .addInterceptor(AuthInterceptor(tokenProvider))   // 只負責加上 Authorization header，不處理 401
    .addInterceptor(HttpLoggingInterceptor().apply {
        level = if (BuildConfig.DEBUG) BODY else NONE
    })
    .addNetworkInterceptor(EtagCacheInterceptor())
    .eventListenerFactory(OkHttpEventListenerFactory(metrics))
    .build()
```

**401 換 token 不要寫在 Interceptor 裡**，改用 OkHttp 的 `Authenticator`：伺服器回 401 時 OkHttp 會呼叫它，回傳帶新憑證的請求就會自動重送，回傳 `null` 則放棄重試。實作時注意兩點：

- **避免無限重試**：如果原請求已經帶過 `Authorization` 仍然 401，代表換來的 token 也無效，直接回傳 `null`。
- **處理併發 refresh**：多個請求同時拿到 401 時，只能有一個去 refresh（加鎖），其他請求等它完成後改用新 token，不要各自 refresh 互相覆蓋。

寫法見 OkHttp 官方文件 Recipes 的 Handling authentication 段落。

不要用第三方 RetryInterceptor 包退避策略；交給 OkHttp `callTimeout` + WorkManager backoff，更可控。

## Offline-First Repository (SSOT)

```kotlin
class ApiHttpException(val code: Int) : java.io.IOException("HTTP $code")

class UserRepository @Inject constructor(
    private val remote: UserRemoteDataSource,
    private val local: UserLocalDataSource,
    @IoDispatcher private val io: CoroutineDispatcher,
) {
    fun observeUser(id: String): Flow<User?> = local.observeUser(id)

    suspend fun refresh(id: String): Result<Unit> = withContext(io) {
        when (val r = safeApiCall { remote.fetchUser(id) }) {
            is NetworkResult.Success -> {
                local.upsert(r.data.toEntity())
                Result.success(Unit)
            }
            // retrofit2.HttpException 的建構子只接受 Response<*>，不能只傳狀態碼，所以用自訂例外
            is NetworkResult.HttpError -> Result.failure(ApiHttpException(r.code))
            // 離線也要回 failure：若回 success，SyncWorker 會以為同步完成而不再重試
            is NetworkResult.NetworkUnavailable -> Result.failure(java.io.IOException("offline"))
            is NetworkResult.Unknown -> Result.failure(r.cause)
        }
    }
}
```

UI 永遠 collect 自 local；refresh 失敗不影響顯示，只回報為 snackbar/state。

離線時的分工：官方 [offline-first 指南](https://developer.android.com/topic/architecture/data-layer/offline-first) 要求「表示沒有連線」的錯誤要重試，所以 Repository 一律回 failure，Worker 層遇到失敗回 `Result.retry()`，交給 WorkManager 的 backoff 重排（見下節 `SyncWorker`）。UI 層若想容忍離線（例如下拉更新時不跳錯誤），由呼叫端判斷錯誤類型自行處理；注意上面的 `ApiHttpException` 也是 `IOException` 的子類別，判斷「離線」時要先把它排除。

## Sync Manager（WorkManager）

```kotlin
class SyncWorker @AssistedInject constructor(
    @Assisted ctx: Context,
    @Assisted params: WorkerParameters,
    private val userRepo: UserRepository,
    private val orderRepo: OrderRepository,
) : CoroutineWorker(ctx, params) {
    override suspend fun doWork(): Result {
        val results = listOf(
            userRepo.refresh(currentUserId),
            orderRepo.syncPending(),
        )
        return if (results.all { it.isSuccess }) Result.success() else Result.retry()
    }
}

object SyncScheduler {
    fun schedulePeriodic(ctx: Context) {
        val req = PeriodicWorkRequestBuilder<SyncWorker>(30, TimeUnit.MINUTES)
            .setConstraints(Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .setRequiresBatteryNotLow(true)
                .build())
            .setBackoffCriteria(BackoffPolicy.EXPONENTIAL, 5, TimeUnit.MINUTES)
            .build()
        WorkManager.getInstance(ctx)
            .enqueueUniquePeriodicWork("sync", ExistingPeriodicWorkPolicy.UPDATE, req)
    }

    fun syncOnConnectivity(ctx: Context) {
        val req = OneTimeWorkRequestBuilder<SyncWorker>()
            .setConstraints(Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build())
            .setExpedited(OutOfQuotaPolicy.RUN_AS_NON_EXPEDITED_WORK_REQUEST)
            .build()
        WorkManager.getInstance(ctx).enqueueUniqueWork("sync_now", ExistingWorkPolicy.KEEP, req)
    }
}
```

**衝突策略**：local 帶 `lastUpdatedAt` 時間戳；同步時 server-wins 或 client-wins 或 merge，依業務寫入 SyncPolicy。

## DataStore：Preferences vs Proto

### Preferences DataStore（簡單 key-value）

```kotlin
val Context.settings by preferencesDataStore(
    name = "settings",
    produceMigrations = { ctx -> listOf(SharedPreferencesMigration(ctx, "old_prefs")) },
)

private val DARK_THEME = booleanPreferencesKey("dark_theme")

class SettingsRepository @Inject constructor(@ApplicationContext private val ctx: Context) {
    val darkTheme: Flow<Boolean> = ctx.settings.data.map { it[DARK_THEME] ?: false }
    suspend fun setDarkTheme(v: Boolean) { ctx.settings.edit { it[DARK_THEME] = v } }
}
```

### Protobuf DataStore（推薦預設）

```proto
// app/src/main/proto/user_settings.proto
syntax = "proto3";
option java_package = "com.example.proto";
option java_multiple_files = true;
message UserSettings {
  bool dark_theme = 1;
  string locale = 2;
  int32 sync_interval_min = 3;
}
```

```kotlin
object UserSettingsSerializer : Serializer<UserSettings> {
    override val defaultValue: UserSettings = UserSettings.getDefaultInstance()
    override suspend fun readFrom(input: InputStream): UserSettings =
        try {
            UserSettings.parseFrom(input)
        } catch (e: InvalidProtocolBufferException) {
            // 官方範例寫法：檔案內容無法解析時轉拋 DataStore 的 CorruptionException，讓 DataStore 認得這是「檔案損毀」
            throw CorruptionException("Cannot read proto.", e)
        }
    override suspend fun writeTo(t: UserSettings, output: OutputStream) = t.writeTo(output)
}

val Context.userSettings by dataStore("user_settings.pb", UserSettingsSerializer)
```

選用：是結構化資料、需版本化、要型別安全 → Proto；單純開關/字串 → Preferences。DataStore 也正式支援用 kotlinx.serialization 存成 JSON 格式（寫法見[官方 DataStore 頁](https://developer.android.com/topic/libraries/architecture/datastore)，版本見 versions.md）。

## 加密儲存

本技能是 App 內加密儲存的唯一負責技能（`@release-automation`、`@supply-chain-security` 都指向這裡）。

- `androidx.security:security-crypto`（`EncryptedSharedPreferences`、`EncryptedFile` 等）自 1.1.0-alpha07 起**全部 API 已棄用**，官方建議改用平台 API 並直接使用 Android Keystore 管理金鑰。新程式不要再引入它；既有使用處列入遷移計畫。
- 金鑰交給 Android Keystore 產生與保管，不要把金鑰或 API key 寫死在程式碼或資源檔（詳見官方技能 `android-jni-security`）。
- 具體的 Keystore 用法以 [Android Keystore 官方文件](https://developer.android.com/privacy-and-security/keystore) 為準。

## Cross-Skill References

- `@kotlin-multiplatform`：跨 iOS 共享 → SQLDelight + Ktor，本 skill 提供 Android-side 接合。
- `@dependency-injection-mastery`：Repository / DataSource / OkHttpClient 的 Hilt module 設計。
- `@navigation-patterns`：以 type-safe routes 帶資料 ID 而非整個物件。
- `@deep-performance-tuning`：DAO query 慢時用 Macrobenchmark + Perfetto 分析。
- `@supply-chain-security`：CI 中的 Secrets 管理；App 內不要寫死 API key（官方技能 `android-jni-security`）。

## Quick Checklist

- [ ] Room schema 已匯出（`schemaDirectory`）並納入版控；變更優先 `@AutoMigration`，複雜變更手寫 Migration；皆有 MigrationTestHelper 測試
- [ ] 所有 API 呼叫包在 `safeApiCall`，回 `NetworkResult<T>`
- [ ] 401 由 OkHttp `Authenticator` 處理：已帶過 Authorization 仍 401 就回 `null`；併發 refresh 只執行一次
- [ ] Repository 為 SSOT；UI 永遠 collect 自 local；離線回 failure，由 Worker `Result.retry()`
- [ ] WorkManager 同步含 backoff + connectivity constraint
- [ ] SharedPreferences 已遷移到 DataStore（Proto 為預設），Proto Serializer 會把解析失敗轉成 `CorruptionException`
- [ ] 不再使用已棄用的 `androidx.security:security-crypto`；金鑰交給 Android Keystore
- [ ] 大量資料列表用 Paging 3 + LazyPagingItems
- [ ] 跨 KMP 場景已選 Room 2.7+ KMP 或 SQLDelight，並記錄理由
