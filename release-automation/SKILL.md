---
name: release-automation
description: "Android CI/CD 自動化：建置加速（Configuration Cache / Build Cache）、CI Quality Gates、Fastlane 發版、Play Console 分階段發布、Play Integrity API gate、執行時安全（Cert Pinning、Network Security Config、Root Detection），產出可重現的 release pipeline。使用時機：建立或調整 CI/CD pipeline、品質關卡、發版流程或執行時安全防護時；簽章與密鑰管理改用 supply-chain-security。"
metadata:
  display-name: "Release Automation"
  legacy-id: "release_automation"
---

# Release Automation

## 與官方 Android Skills 的分工

本技能負責從 commit 到 Play Store 的 CI/CD pipeline，以及執行時防護（Play Integrity、Network Security Config）的取捨。以下主題的具體步驟以 Google 官方技能為準（安裝方式見 repo README；未安裝時先執行 `scripts/install.ps1` 或 `scripts/install.sh`）：

| 主題 | 官方技能 |
|------|----------|
| exported 元件、PendingIntent、Intent redirection | `android-intent-security` |
| 權限最小化與請求流程 | `android-permissions-security` |
| Play 政策：Data safety、受限權限、前景服務（FGS）申報 | `play-policy-insights` |
| R8 keep 規則檢查與多餘規則清理 | `r8-analyzer` |

## Instructions

本 skill 處理「**從 commit 到 Play Store**」的整個 pipeline 自動化與應用層執行時安全。Secrets / Signing / SBOM / SCA 自 2026-04 起由 `@supply-chain-security` 接管；本 skill 只負責 pipeline 框架與執行時防護。

## When to Use

- Scenario E：發布準備與流程自動化
- Scenario G：CI 速度退化排查
- 需要 staged rollout、自動 promote、自動 hotfix
- 加上 Play Integrity 作為登入/支付前的裝置完整性檢查
- 強化 App 執行時的 network / TLS / root 防護

## When NOT to Use

- 依賴漏洞、SBOM、簽章密鑰管理 → `@supply-chain-security`
- 程式碼品質規範（Detekt/Ktlint）的「規則本身」→ `@coding-style-conventions`（本 skill 只負責把它接到 CI）
- 效能 benchmark 在 CI 的設定 → `@deep-performance-tuning`（本 skill 提供 gate 機制）
- App 內部資料加密 → `@data-layer-mastery`

## Example Prompts

- 「幫我建立 GitHub Actions 含 Lint/Detekt/Test/Macrobench 四道 gate」
- 「設定 Fastlane 從 internal 自動 promote 到 production，含 staged rollout」
- 「Configuration Cache 在 Gradle 9 開了之後 task 一直失敗，怎麼修？」
- 「登入前要做 Play Integrity 檢查，後端怎麼驗證 token？」
- 「我們該不該做 Certificate Pinning？要做的話怎麼避免舊版 App 斷線？」

## Workflow

1. **Build Foundation**：Configuration Cache + Build Cache + Parallel + Remote Cache。
2. **CI Gates**：Lint → Detekt → Unit Test → Instrumentation → Macrobench → Build。
3. **Release Pipeline**：Fastlane lane（internal → alpha → beta → production），各段 gate。
4. **Runtime Hardening**：NSC（禁 cleartext）、Play Integrity、Root/Tamper 弱信號；Cert Pinning 為**選用**（見 §Certificate Pinning 的前提條件）。
5. **Observability Hook**：rollout 後監看 `@observability-strategy` 的 SLO，超標自動停推。

## Practical Notes

> 版本號以 `android-skill-index` 技能的 [references/versions.md](../android-skill-index/references/versions.md) 為準（單一來源）；下表只記錄本技能特有的最低需求與注意事項。

| 元件 | 版本 | 備註 |
|------|------|------|
| GitHub Actions runner | ubuntu-24.04 | JDK 21 預裝 |
| GitHub Actions 主版本 | `actions/checkout@v7`、`actions/setup-java@v6`、`gradle/actions/setup-gradle@v6`、`actions/upload-artifact@v7`、`google-github-actions/auth@v3` | GitHub 已於 2026-09 公告停用 Node 20 runtime；`checkout@v4` 等舊主版本跑在 node20 上，要升級 |
| Gradle | 見 versions.md | Configuration Cache **預設不開**，需在 `gradle.properties` 設 `org.gradle.configuration-cache=true` |
| AGP | 見 versions.md | |
| Fastlane | 見 versions.md | 使用 `upload_to_play_store`（supply） |
| Play Integrity API | 見 versions.md | 取代已棄用 SafetyNet |

## Minimal Template

```
目標: <例：每次 PR < 12 分鐘 CI、release 全自動 staged rollout>
CI Gates: lint, detekt, unit, instrumentation, macrobench, build
Pipeline: feature branch → PR → main → internal → alpha → production
Rollout: 1% → 5% → 20% → 100%（每段觀察 24h SLO）
Runtime hardening: NSC（禁 cleartext）+ Play Integrity；Cert Pinning 選用（需明確威脅模型與伺服器端同意）
驗收: Quick Checklist
```

## Build Speed Optimization

### Configuration Cache（預設不開，需手動啟用）

Gradle 官方文件（Configuration Cache 啟用頁）明寫預設不使用 Configuration Cache；要在 `gradle.properties` 加 `org.gradle.configuration-cache=true` 才會生效。

```properties
# gradle.properties
org.gradle.configuration-cache=true
org.gradle.configuration-cache.problems=fail
org.gradle.parallel=true
org.gradle.caching=true
org.gradle.jvmargs=-Xmx4g -XX:+HeapDumpOnOutOfMemoryError -XX:+UseG1GC
```

常見破壞 Configuration Cache 的寫法：

```kotlin
// ❌ task action 內取 project
tasks.register("bad") {
    doLast { println(project.version) }
}

// ✅ 用 Provider
tasks.register("good") {
    val v = providers.provider { project.version.toString() }
    doLast { println(v.get()) }
}
```

### Build Cache（Local + Remote）

```kotlin
// settings.gradle.kts
buildCache {
    local { removeUnusedEntriesAfterDays = 7 }
    remote<HttpBuildCache> {
        url = uri(providers.gradleProperty("build.cache.url").get())
        isPush = providers.environmentVariable("CI").isPresent
        credentials {
            username = providers.environmentVariable("BUILD_CACHE_USER").get()
            password = providers.environmentVariable("BUILD_CACHE_PASS").get()
        }
    }
}
```

CI cache hit rate 目標 > 80%；可在 Gradle Enterprise / Develocity dashboard 監看。

### Module Graph 最小化

- `buildFeatures { viewBinding = false; dataBinding = false }`（除非真用到）
- `kotlin.incremental = true`、`android.useAndroidX = true`
- 避免單一模組 > 200 檔；定期重切分

## CI Quality Gates

### GitHub Actions（reusable workflow）

```yaml
# .github/workflows/ci.yml
name: CI
on:
  pull_request:
  push:
    branches: [main]

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true

jobs:
  validate:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v7
        with: { fetch-depth: 0 }

      - uses: actions/setup-java@v6
        with:
          distribution: temurin
          java-version: '21'

      - uses: gradle/actions/setup-gradle@v6
        with:
          cache-read-only: ${{ github.ref != 'refs/heads/main' }}

      # --scan 會把建置資料（含環境與依賴資訊）上傳到 scans.gradle.com，且需同意其服務條款；
      # 私有專案請先評估資料外流風險，不確定就拿掉此旗標
      - run: ./gradlew lintDebug detekt ktlintCheck testDebugUnitTest --scan

      - name: Upload reports
        if: always()
        uses: actions/upload-artifact@v7
        with:
          name: reports
          path: '**/build/reports/**'

  instrumentation:
    runs-on: ubuntu-24.04-large
    needs: validate
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-java@v6
        with: { distribution: temurin, java-version: '21' }
      - name: Run on Firebase Test Lab
        uses: google-github-actions/auth@v3
        with: { workload_identity_provider: ${{ secrets.WIP }}, service_account: ${{ secrets.SA }} }
      - run: |
          ./gradlew :app:bundleDebug :app:bundleDebugAndroidTest
          gcloud firebase test android run \
            --app app/build/outputs/bundle/debug/app-debug.aab \
            --test app/build/outputs/bundle/debugAndroidTest/app-debug-androidTest.aab \
            --device model=MediumPhone.arm,version=33

  macrobench:
    runs-on: ubuntu-24.04
    needs: validate
    if: github.ref == 'refs/heads/main'
    steps:
      - run: ./gradlew :benchmark:connectedReleaseAndroidTest
```

### Gate 矩陣

| Gate | Trigger | 失敗影響 |
|------|---------|----------|
| Lint / Detekt / Ktlint | 每 PR | 阻擋 merge |
| Unit Test + Coverage | 每 PR | 阻擋 merge（cov < 70% 警告） |
| Instrumentation (FTL) | 每 PR | 阻擋 merge |
| Macrobenchmark | merge to main | 退化 > 5% 阻擋 release |
| OSV-Scanner / SBOM | 每 PR | 見 `@supply-chain-security` |

### PR 大小提示（Danger）

```ruby
# Dangerfile
warn("PR 變更檔案 > 30，考慮拆分") if git.modified_files.count > 30
fail("缺少 PR description") if github.pr_body.length < 20
```

## Fastlane 發版

```ruby
# fastlane/Fastfile
default_platform(:android)

platform :android do
  desc "Build & upload to Internal track"
  lane :internal do
    gradle(task: "bundleRelease")
    upload_to_play_store(
      track: "internal",
      aab: "app/build/outputs/bundle/release/app-release.aab",
      skip_upload_metadata: true,
      skip_upload_changelogs: false,
      release_status: "completed"
    )
  end

  desc "Promote to Production with staged rollout"
  lane :promote do |options|
    upload_to_play_store(
      track: "internal",
      track_promote_to: "production",
      rollout: options[:rollout] || "0.05",   # 5% staged
      skip_upload_apk: true,
      skip_upload_aab: true,
      skip_upload_metadata: true,
      skip_upload_changelogs: true
    )
  end

  desc "Halt rollout (emergency)"
  lane :halt do
    # fastlane 文件列出 release_status 的合法值：completed / draft / halted / inProgress。
    # 注意：文件把 release_status 描述為「上傳新 apk/aab 時使用」，不上傳時能否暫停既有 release
    # 請先在 internal track 實際演練；來不及時直接到 Play Console 手動暫停發布。
    # 不要用 rollout: "0"：文件沒有這種暫停用法。
    upload_to_play_store(
      track: "production",
      release_status: "halted",
      skip_upload_apk: true,
      skip_upload_aab: true
    )
  end
end
```

Staged rollout 配套 SLO 自動停推：用排程 workflow 定期拉 crash 指標，低於門檻就執行 `fastlane halt` 並通知值班者；門檻與通知對象由 `@observability-strategy` 定義。

指標來源（Crashlytics 沒有可直接查 crash-free users 的公開 REST API，不要自己拼 URL）：

- **Play Developer Reporting API**（https://developers.google.com/play/developer/reporting ）：以程式取得 Play Console 的 Android vitals 資料，含 crash rate、ANR rate。
- **Crashlytics BigQuery export**（https://firebase.google.com/docs/crashlytics/bigquery-export ）：把 crash 事件匯出到 BigQuery，再用查詢自行計算指標。

實際的 API 呼叫方式依上述官方文件撰寫。

## Play Integrity API Gate

替代已棄用的 SafetyNet。客戶端向 Google Play 取得 token，**一律送後端解碼與判斷**；客戶端拿到 token 不做任何決策（客戶端程式可被竄改）。

### Standard 與 Classic 怎麼選

| | Standard request | Classic request |
|---|---|---|
| 適用 | 一般、可隨時做的檢查（例：登入、重要 API 呼叫）——**預設選這個** | 偶發的高價值動作（例：大額交易） |
| 流程 | 先 `prepareIntegrityToken`，之後每次請求帶 `requestHash` | 每次請求帶後端發的 `nonce` |
| 成本 | — | 延遲為數秒，不適合高頻呼叫 |

```kotlin
// 客戶端：兩種寫法都只負責取 token，再交給 send 送後端
import android.content.Context
import com.google.android.play.core.integrity.IntegrityManagerFactory
import com.google.android.play.core.integrity.IntegrityTokenRequest
import com.google.android.play.core.integrity.StandardIntegrityManager.PrepareIntegrityTokenRequest
import com.google.android.play.core.integrity.StandardIntegrityManager.StandardIntegrityTokenRequest

// Standard：requestHash 由「這次要保護的請求內容」算出，後端用它確認 token 綁定的是這個請求。
// 範例為精簡把 prepare 與 request 寫在一起；prepare 的時機與 token provider 的重用方式依官方 standard request 文件
fun requestStandardIntegrityToken(context: Context, cloudProjectNumber: Long, requestHash: String, send: (String) -> Unit) {
    val manager = IntegrityManagerFactory.createStandard(context)
    manager.prepareIntegrityToken(PrepareIntegrityTokenRequest.builder().setCloudProjectNumber(cloudProjectNumber).build())
        .addOnSuccessListener { provider ->
            provider.request(StandardIntegrityTokenRequest.builder().setRequestHash(requestHash).build())
                .addOnSuccessListener { send(it.token()) }
        }
}

// Classic：nonce 必須由後端產生並記錄，後端驗證時才能比對、防止 token 被重放
fun requestClassicIntegrityToken(context: Context, nonce: String, cloudProjectNumber: Long, send: (String) -> Unit) {
    val request = IntegrityTokenRequest.builder().setNonce(nonce).setCloudProjectNumber(cloudProjectNumber).build()
    IntegrityManagerFactory.create(context).requestIntegrityToken(request)
        .addOnSuccessListener { send(it.token()) }
}
```

範例省略失敗處理；錯誤碼與重試策略以官方 Play Integrity 文件為準。

### 後端驗證順序

1. 透過 Google Play 伺服器解碼 token（`decodeIntegrityToken`）。
2. **先核對 `requestDetails`，防重放**：`requestHash`（standard）或 `nonce`（classic）要和這次請求相符、套件名是自家 App、時間戳在可接受範圍內。這一步沒過，後面的 verdict 都不可信。
3. 再看 verdict：`deviceRecognitionVerdict` 含 `MEETS_DEVICE_INTEGRITY`、`appRecognitionVerdict` 為 `PLAY_RECOGNIZED`、`appLicensingVerdict` 為 `LICENSED`。
4. **分層執法**：上線初期只記錄 verdict 分布、不封鎖；看過真實分布後，再依動作的風險決定「放行 / 要求額外驗證 / 封鎖」，避免一次誤殺大量正常使用者。

### 驗證時機（不要放在 CI）

CI 產出的 build 不是從 Google Play 安裝，`appRecognitionVerdict` 與 `appLicensingVerdict` 不可能通過，在 CI 跑端到端驗證沒有意義。改為上傳到 Play **internal testing track**，從 Play 安裝後驗證雲端專案號、簽章與後端流程。

## 應用層執行時安全

### Certificate Pinning（選用，預設不做）

Android 官方（[Security with network protocols](https://developer.android.com/privacy-and-security/security-ssl)）的立場是 certificate pinning「is not recommended for Android apps」。原因：伺服器之後換 CA 或換憑證時，已安裝但沒更新的舊版 App 會直接連不上，只能靠發新版救。

**只有以下條件同時成立才做**：

- 有明確的威脅模型（說得出要防的是哪一種中間人攻擊、為什麼系統 CA 驗證不夠）。
- 伺服器 TLS 憑證的管理者知情並同意，憑證輪換流程會先通知 App 端。

**做法**：用下一節 Network Security Config 的 `<pin-set>` 實作。依官方建議放多組 backup pin（其中至少一把金鑰完全由你掌控），並設夠短的 `expiration`。

**不建議從 Remote Config 等遠端通道下發 pin**：下發通道本身也走網路，有能力做中間人攻擊的攻擊者，同樣能竄改下發的 pin。（舊版本技能的 `DynamicPinner` 範例也無法編譯：OkHttp 的 `CertificatePinner` 是 final 類別，不能繼承，已刪除。）

### Network Security Config

```xml
<!-- res/xml/network_security_config.xml -->
<network-security-config>
  <base-config cleartextTrafficPermitted="false">
    <trust-anchors>
      <certificates src="system" />
    </trust-anchors>
  </base-config>
  <!-- 以下 pin-set 為選用，先確認符合上一節的前提條件 -->
  <domain-config>
    <domain includeSubdomains="true">api.example.com</domain>
    <!-- expiration 填實際日期（yyyy-MM-dd）。過了這天 pinning 會整個失效、不再檢查，而且不會報錯；
         要在到期前發版更新 pin，並把到期日排進發版行事曆 -->
    <pin-set expiration="YYYY-MM-DD">
      <pin digest="SHA-256">PRIMARY_PIN==</pin>
      <pin digest="SHA-256">BACKUP_PIN_1==</pin>
      <pin digest="SHA-256">BACKUP_PIN_2==</pin>
    </pin-set>
  </domain-config>
  <debug-overrides>
    <trust-anchors>
      <certificates src="user" />
    </trust-anchors>
  </debug-overrides>
</network-security-config>
```

### Root / Tamper Detection（信號型）

不要把 root detection 當權限決策；當作風險信號上報後端。下面這類檔案路徑與 build tag 檢查很容易被繞過或誤判，**只能當弱信號**；真正的判斷交給後端解讀的 Play Integrity verdict。

```kotlin
class IntegritySignals {
    fun collect(): List<String> = buildList {
        if (File("/system/xbin/su").exists()) add("su_binary")
        if (File("/system/app/Magisk.apk").exists()) add("magisk")
        if (Build.TAGS?.contains("test-keys") == true) add("test_keys")
        if (Debug.isDebuggerConnected()) add("debugger_attached")
    }
}

// 真正的決策：呼叫 Play Integrity API（信任較高）
```

### R8 / ProGuard

```pro
# proguard-rules.pro
# 保留檔名與行號，crash 堆疊配合 mapping.txt 才能還原
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
```

keep 規則不是安全機制：舊版本技能「整包 keep DTO、keep Composer 子類別」的規則已刪除，這類規則只會阻止 R8 移除與最佳化那些類別。keep 規則的檢查與多餘規則清理見官方技能 `r8-analyzer`；R8 優化策略見 `@deep-performance-tuning`。

## Cross-Skill References

- `@supply-chain-security`：依賴掃描、SBOM、Signing 與 Secrets 管理（CI 用 OIDC 取簽章權限）。
- `@platform-modernization-2026`：Gradle 9 / AGP 9 升級時的 Configuration Cache 修復。
- `@coding-style-conventions`：CI Gate 中 Detekt / Ktlint 規則本身的維護。
- `@deep-performance-tuning`：Macrobenchmark 規則設計與 baseline；本 skill 把它接到 gate。
- `@observability-strategy`：rollout 自動停推的 SLO 來源與閾值定義。
- `@crash-monitoring`：rollout 期間實時 crash-free users 的拉取來源。

## Quick Checklist

- [ ] Configuration Cache（需手動啟用）+ Build Cache 雙開，CI cache hit > 80%
- [ ] CI 含 Lint / Detekt / Ktlint / Unit / Instrumentation / Macrobench 六道 gate
- [ ] GitHub Actions 已升到不依賴 Node 20 的主版本
- [ ] Fastlane lane：internal / promote / halt 全部可用（halt 已在 internal track 演練過）
- [ ] Staged rollout 從 1% 起，配 SLO 自動 halt
- [ ] Play Integrity：一般檢查用 standard request；後端先核對 `requestDetails` 再看 verdict；先收集 verdict 分布再啟用封鎖
- [ ] Play Integrity 端到端驗證在 internal testing track 做，不放 CI
- [ ] NSC 禁 cleartext
- [ ] （選用）若做 Cert Pinning：有威脅模型且伺服器端同意、用 NSC `<pin-set>`、多組 backup pin + `expiration`，不從遠端下發 pin
- [ ] R8 / ProGuard 開且 mapping.txt 上傳 Crashlytics
- [ ] Secrets 全走 OIDC + KMS（見 `@supply-chain-security`）
- [ ] Rollout watch workflow 與 Slack/PagerDuty 串接
