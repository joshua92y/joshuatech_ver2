# tests/scripts/grafana-config.tests.ps1 — infra/grafana(T099) 정적 계약 시험.
# 실행: pwsh -NoProfile -File tests/scripts/grafana-config.tests.ps1
# 종료 0 = 전부 통과, 1 = 실패. 자격 · 클러스터 · Vault · Grafana API를 쓰지 않는다. 실행하는 외부 명령은 tofu 셋과 env 격리 탐침
#   하나뿐이다: `fmt -check`(실제 디렉터리) · `init -backend=false` · `validate -json`(backend.tf를 뺀 임시 사본 — tests/infra/tofu.tests.ps1
#   1b와 같은 무자격 방식) · iso-env-1의 pwsh 자식(env 이름별 있음/없음만 찍는다). 네트워크는 사본에 .terraform/providers가 없을 때
#   init이 provider를 받는 데에만 쓴다.
#   tofu 자식 프로세스의 HOME · USERPROFILE · APPDATA · LOCALAPPDATA는 하네스가 만든 빈 임시 디렉터리이고, VAULT_* · GRAFANA_* · TOFU_*와
#   TF_IN_AUTOMATION을 뺀 TF_* 전부(TF_DATA_DIR · TF_PLUGIN_CACHE_DIR · TF_CLI_ARGS* · TF_CLI_CONFIG_FILE · TF_TOKEN_* · TF_VAR_* 등)와
#   TERRAFORM_CONFIG(레거시 CLI 설정 경로)를 자식 env에서 뺀다(이름만 다루고 값은 읽지 않는다) — 그래서 운영자 홈의 CLI 설정 · 자격 · 캐시에 닿지 않는다(iso-env-1이 실제 자식으로 증명).
#
# 무엇을 고정하나:
#   - 알림 규칙 13개(이름 · 순서), 규칙마다 runbook_url = docs/runbooks/incident-response.md#<이름의 kebab-case>
#   - annotation 실제 값 = runbook_base_url 기본값(GitHub main 절대 URL — 2026-12-11 사용자 결정) + 위 경로: 절대 접두와 #<slug> 접미를
#     둘 다 본다(runbook-url-abs) · 슬러그마다 incident-response.md에 `#### <slug>` 제목이 정확히 하나(runbook-anchors)
#   - kebab 변환기 = tests/scripts/runbooks.tests.ps1의 ConvertTo-Kebab과 바이트 단위로 같은 정의(kebab-parity) · 13개 + 약어 짝(kebab-1)
#   - Vault 경계(vault-deny-1): infra/vault/policies.tf eso-platform에 grafana-cloud/* deny 두 줄 — 이 스택의 두 경로는 deny로 풀리고
#     Alloy의 kv/platform/grafana-cloud 자체는 read로 풀린다(Vault glob 최장 접두 규칙을 하네스 안에서 재현)
#   - README 운영자 선행 조건: deny apply · 정책 되읽기가 값 쓰기보다 먼저(readme-pre-1) · 런북 링크 판정 = 슬러그 집합(runbook_url
#     13개마다 origin/main 판 incident-response.md에 `#### <slug>` 정확히 하나) · 읽기 전용 블록 · apply 블록과 분리 · PR #2 병합 뒤
#     정보용(T099 보정 2026-12-24 — 사용자 결정 UD-1 = A: 첫 apply는 main 병합을 기다리지 않는다 — 새 문장 + 결정 표지가 한 줄 · 옛
#     「main에 들어간 뒤에만」 문장 0 · 블록 안 옛 관문 문구 「1)로 간다」 0 — readme-pre-2) ·
#     NodeMemoryHigh 노드 조인 라이브 실측 항목(readme-live-1 — 조인이 비면 경보가 조용히 OK)
#   - README kv 시드 · 시험 알림(T099 보정 2026-12-16): 값 쓰기 항목 = T099 운영자 블록 쌍(specs/003-platform-foundation/design/t099-blocks/ — 파일 둘 실재) ·
#     런북 bootstrap.md §4 T099 링크 · 「apply 조건」 · 운영자 절차의 kv 시드 선행 줄(readme-pre-3) · 운영자 절차 다음 절 「첫 apply 뒤 시험 알림」(UI 경로 VD ·
#     이메일 · Discord 각 한 번 · 못 받으면 다시 apply 0 · provisioned contact point 를 UI 에서 고치지 않는다 — readme-test-1)
#   - README 운영자 절차(readme-op-1..8 · T099 보정 2026-12-16): 창 시작 체크리스트 = docs/runbooks/vault-unseal.md §0 제목으로 가리킴(옛
#     infra/vault/backend.tf 머리 절차 0 아님 — 1) · root 토큰 줄 = §0 절대 규칙 1 꼴(.TrimEnd + 다음 줄 클립보드 비우기 — 2) · -flag=value는
#     따옴표(절대 규칙 3 — 3) · plan 블록과 apply 블록 분리 + 정지점(요약 넷 = 개수 줄 · 주소 줄 · contact point 가림 줄 · 2)의
#     alert_email 줄 → 「plan 확인됨」 → Read-Host apply 정지점 · 기대 개수 · 주소 = .tf 자원 인스턴스 — 4) · 토큰 전 Vault 신원 확인(§0
#     「도달 경로」 seal-status 명령 글자 그대로 + cluster_name — 5) · plan 파일(webhook 평문) 모든 갈래 삭제 + 창 종료 Test-Path · tofu
#     show 0(6) · apply 뒤 확인 plan = No changes.(7) · 첫 apply 전 알림 정책 UI 사전 확인(VD 표지 — 8). vault-unseal.md는 읽기만 한다(§0
#     제목 · 명령 글자 대조 — 정본과 어긋나면 FAIL).
#   - tofu validate(validate-1 · 2 · 3): 사본 init · validate가 통과하고 경고는 알려진 사용 중단 2종뿐, 속성 이름 오타 변이는 invalid
#   - 규칙마다 plan §Observability & Rollback 표의 그 행(조건 칸 원문)을 고정하고, 그 칸의 백틱 조각이 식 안에 글자 그대로 있는지,
#     칸의 지속시간(없으면 0s)이 `for`와 같은지 본다 — 표가 바뀌면 이 시험이 먼저 빨개진다(정본은 표 한 곳).
#   - MetricsAbsent = absent() 6개(각각 label_replace로 구분 — 합집합이 한 시리즈로 뭉치지 않게) · for 30m
#   - 승인 문면 편차(T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9 · dev-cnpg-1 · summary-1): plan 표(불변)는 CNPG 백업 지표를 in-core
#     cnpg_collector_last_available_backup_timestamp로 적었지만 백업은 barman-cloud 플러그인이 만들어 그 값은 0에 머문다(라이브 회차 2 prom-11).
#     CnpgBackupStale 식과 MetricsAbsent 입력 4/6은 플러그인 지표 barman_cloud_cloudnative_pg_io_last_available_backup_timestamp를 쓴다. plan 칸은
#     원문 그대로 고정하고($RulePins Cond), 칸의 백틱 조각을 식과 대조할 때만 $PlanMetricDeviations 치환(이 한 쌍 · 두 규칙)을 거친다.
#     PlatformBackupStale 요약은 {{ $labels.exported_component }}를 쓴다 — Alloy가 대상 라벨 component(pod 라벨 app.kubernetes.io/component)를
#     붙이고 honor_labels 기본값 false라 textfile 지표 자신의 component 라벨은 수집 때 exported_component로 바뀐다(식은 그대로).
#   - mute timing 일요일 03:00–05:00 Asia/Seoul · contact point(이메일 + Discord ← Vault) · 알림 정책(하위 정책에 mute timing)
#   - provider 핀(grafana ~> 4.45.0 · vault ~> 5.11.0)과 잠금 파일, 서비스 계정 토큰은 Vault ephemeral로만(상태 파일 0)
#   - 대시보드 JSON 3개(파싱 · uid · datasource 변수 · 필수 지표(ESO externalsecret_status_condition 포함) · 컨슈머 lag 없음)
#   - 리터럴 비밀 0(토큰 접두 · Discord webhook URL · 개인키 · tfvars/tfstate 파일)
#   - 회귀 사례(reg-*): 메모리 안에서 원문을 한 군데 바꿔 해당 사례가 실제로 FAIL하는지 확인한다(검사가 공허하지 않다는 증거).
#
# 매개변수(자가 검증용 · 생략 시 저장소 경로): -StackDir · -PlanPath · -GitignorePath · -VaultPoliciesPath · -IncidentDocPath · -RunbooksTestPath ·
#   -VaultUnsealPath
param(
    [string]$StackDir,
    [string]$PlanPath,
    [string]$GitignorePath,
    [string]$VaultPoliciesPath,
    [string]$IncidentDocPath,
    [string]$RunbooksTestPath,
    [string]$VaultUnsealPath
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path

function Resolve-InputPath([string]$value, [string]$default) {
    if ([string]::IsNullOrEmpty($value)) { return $default }
    $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($value)
}
$StackDir = Resolve-InputPath $StackDir (Join-Path $repo 'infra/grafana')
$PlanPath = Resolve-InputPath $PlanPath (Join-Path $repo 'specs/003-platform-foundation/plan.md')
$GitignorePath = Resolve-InputPath $GitignorePath (Join-Path $repo '.gitignore')
$VaultPoliciesPath = Resolve-InputPath $VaultPoliciesPath (Join-Path $repo 'infra/vault/policies.tf')
$IncidentDocPath = Resolve-InputPath $IncidentDocPath (Join-Path $repo 'docs/runbooks/incident-response.md')
$RunbooksTestPath = Resolve-InputPath $RunbooksTestPath (Join-Path $repo 'tests/scripts/runbooks.tests.ps1')
$VaultUnsealPath = Resolve-InputPath $VaultUnsealPath (Join-Path $repo 'docs/runbooks/vault-unseal.md')

# ---- 기대값(계약) -------------------------------------------------------------------------------------------------

# 이름과 순서 = tasks.md T099 · plan 표의 순서.
$ExpectedRuleNames = [string[]]@(
    'NodeMemoryHigh', 'ArgoAppOutOfSync', 'ArgoAppUnhealthy', 'CnpgBackupStale', 'PlatformBackupStale', 'PvcUsageHigh',
    'VaultSealed', 'CertExpiringSoon', 'QuotaNearLimit', 'NodeDiskLow', 'OutboxOldestPending', 'MetricsAbsent', 'UpgradeJobFailed')

# kebab 변환기 자체의 고정(변환 규칙이 바뀌어 T114 앵커와 어긋나지 않게) — 13개 전부(kebab-1 · rules-runbook).
$ExpectedSlugs = [string[]]@(
    'node-memory-high', 'argo-app-out-of-sync', 'argo-app-unhealthy', 'cnpg-backup-stale', 'platform-backup-stale',
    'pvc-usage-high', 'vault-sealed', 'cert-expiring-soon', 'quota-near-limit', 'node-disk-low', 'outbox-oldest-pending',
    'metrics-absent', 'upgrade-job-failed')

# 약어 경계 짝(F6): 약어가 들어간 이름도 T114 앵커와 같은 슬러그가 되는지 본다(runbooks.tests.ps1 rb-0-kebab과 같은 PVCUsageHigh 짝 포함).
$KebabPairs = @(
    @('NodeMemoryHigh', 'node-memory-high'),
    @('PVCUsageHigh', 'pvc-usage-high'),
    @('OOMKilled', 'oom-killed'),
    @('ArgoAppOutOfSync', 'argo-app-out-of-sync'))

$RunbookPrefix = 'docs/runbooks/incident-response.md#'
# annotation 실제 값의 절대 접두(F2 — 2026-12-11 사용자 결정: GitHub main 절대 URL 유지 · 승인 문면(상대 경로)과의 편차는 build-notes 기록).
$RunbookAbsPrefix = 'https://github.com/joshua92y/joshuatech_ver2/blob/main/' + $RunbookPrefix

# Vault 경계(F1): eso-platform의 grafana-cloud deny 두 줄(한 줄 꼴 · 공백 정규화 뒤 원문 그대로).
$VaultGrafanaDenyLines = [string[]]@(
    'path "kv/data/platform/grafana-cloud/*" { capabilities = ["deny"] }',
    'path "kv/metadata/platform/grafana-cloud/*" { capabilities = ["deny"] }')
# Alloy(T098)가 ESO store vault-platform으로 읽는 경로 — deny 뒤에도 read로 풀려야 한다(data-model §8).
$VaultAlloyPaths = [string[]]@('kv/data/platform/grafana-cloud', 'kv/metadata/platform/grafana-cloud')

# README 런북 링크 판정 블록(readme-pre-2 · fix-r2 N5): 제목 개수가 아니라 슬러그 집합을 본다 — alert-rules.json runbook_url의 `#` 뒤
# 13개마다 origin/main 판 incident-response.md에 `#### <slug>` 줄이 정확히 하나(runbook-anchors와 같은 규칙). 아래 줄은 판정 블록 안에
# 원문 그대로(TrimEnd 뒤 ordinal) 정확히 한 번씩 있어야 하고, 블록의 코드 줄(주석 밖)에는 금지 조각이 없어야 한다(읽기 전용).
# T099 보정 2026-12-24(사용자 결정 UD-1 = A): 이 블록은 첫 apply의 관문이 아니라 모노레포 PR #2가 main에 병합된 뒤 돌리는 정보용 확인이다 —
# 병합 전까지 알림 링크 13개는 404(받아들인 위험). 운영자 절차의 문장 = $ReadmeLinkRule + $ReadmeUd1Marker(한 줄 · 정확히 하나 · 판정 블록 앞),
# 옛 문장 $ReadmeLinkRuleOld는 README 어디에도 0, 판정 블록 주석에 $ReadmeJudgeInfoFrags가 모두 있고 블록 안에 옛 관문 문구 $ReadmeJudgeGateOld 0.
$ReadmeLinkRule = '첫 apply는 `docs/runbooks/incident-response.md`와 앵커 13개가 main에 들어가기를 기다리지 않는다'
$ReadmeLinkRuleOld = '첫 apply는 `docs/runbooks/incident-response.md`와 앵커 13개가 main에 들어간 뒤에만 한다'
$ReadmeUd1Marker = '(T099 보정 2026-12-24 — 사용자 결정 UD-1 = A)'
$ReadmeJudgeInfoFrags = [string[]]@('PR #2', '정보용')
$ReadmeJudgeGateOld = '1)로 간다'
$ReadmeJudgeLines = [string[]]@(
    'git cat-file -e origin/main:docs/runbooks/incident-response.md; "incident-response.md on origin/main: exit=$LASTEXITCODE (기대 0)"',
    '$slugs = @((Get-Content -Raw -Encoding utf8 infra/grafana/alert-rules.json | ConvertFrom-Json).rules | ForEach-Object { ($_.runbook_url -split ''#'', 2)[1] })',
    '$doc = @(git show origin/main:docs/runbooks/incident-response.md | ForEach-Object { $_.TrimEnd() })',
    '$bad = @($slugs | Where-Object { $h = "#### $_"; @($doc | Where-Object { [string]::Equals($_, $h, [StringComparison]::Ordinal) }).Count -ne 1 })',
    '"slugs=$($slugs.Count) (기대 13) · 정확히 하나가 아닌 슬러그=[$($bad -join '', '')] (기대 빈 목록)"')
$ReadmeJudgeForbidden = [string[]]@(
    'tofu', 'VAULT_', 'Select-String', 'Remove-Item', 'Set-Content', 'Out-File', 'Add-Content', 'New-Item', 'Invoke-WebRequest',
    'git push', 'git pull', 'git commit', 'git checkout', 'git switch', 'git reset', 'git merge', ' > ', ' >> ')

# README 운영자 절차(readme-op-1..8 · T099 보정 2026-12-16): 블록 역할을 정하는 고정 줄과 vault-unseal.md §0 대조 조각. README · vault-unseal.md
# 원문과 글자 그대로(ordinal) 비교한다 — 홑따옴표 문자열이라 백틱(`r · `n)과 $는 글자 그대로다.
#   블록 역할: 1) 신원 확인 = $ReadmeSealHttpCmd · 2) plan = $ReadmePlanCmd · 3) apply = $ReadmeApplyCmd · 4) 확인 plan = $ReadmeVerifyCmd ·
#   5) 창 종료 = $ReadmePlanFileTest로 시작하는 줄.
$ReadmeOpSection = '## 운영자 절차(plan · apply — 에이전트는 실행하지 않는다)'
$ReadmeChecklistRef = '「창 시작 체크리스트(창 B·C·D 첫 줄)」'
$UnsealChecklistHeading = '### 창 시작 체크리스트(창 B·C·D 첫 줄)'
$ReadmeTokenCode = '$env:VAULT_TOKEN = (Read-Host -AsSecureString ''VAULT_TOKEN'' | ConvertFrom-SecureString -AsPlainText).TrimEnd("`r", "`n")'
$ReadmeClipCode = 'Set-Clipboard -Value '' '''
$ReadmeVaultAddr = '$env:VAULT_ADDR = ''http://127.0.0.1:18200'''
$ReadmeSealHttpCmd = 'curl.exe -s -o NUL -w "%{http_code}`n" http://127.0.0.1:18200/v1/sys/seal-status'
$ReadmeSealBodyCmd = 'curl.exe -s http://127.0.0.1:18200/v1/sys/seal-status'
# 기대 cluster_name = bootstrap.md §3 T044 「git 밖 라이브 상태」(vault-unseal.md §1 「T044 실측」 · O-10 · O-8 · W-7 블록과 같은 값).
$VaultClusterName = 'vault-cluster-d3b29227'
$ReadmeSealJudge = '$ss = ' + $ReadmeSealBodyCmd + ' | ConvertFrom-Json; "initialized=$($ss.initialized) (기대 True) · sealed=$($ss.sealed) (기대 False) · cluster_name=$($ss.cluster_name) (기대 ' + $VaultClusterName + ')"'
$ReadmePlanCmd = 'tofu "-chdir=infra/grafana" plan "-out=t099.tfplan"'
$ReadmeApplyCmd = 'tofu "-chdir=infra/grafana" apply t099.tfplan'
$ReadmeVerifyCmd = 'tofu "-chdir=infra/grafana" plan "-detailed-exitcode"'
$ReadmePlanFileRm = 'Remove-Item infra/grafana/t099.tfplan -ErrorAction SilentlyContinue'
$ReadmePlanFileTest = 'Test-Path infra/grafana/t099.tfplan'
# 정지점 요약 3 = contact point 가림 줄(T099 보정 2026-12-16 · 리뷰 r2): grafana 4.45.x의 grafana_contact_point `discord` · `email`은 set 중첩
# 블록(nesting_mode = set)이고 sensitive 속성(discord.url · discord.settings · email.settings)을 품는다 — OpenTofu는 그런 블록의 내용 전체를
# 아래 주석 두 줄로 가린다. 그래서 `addresses` 줄 · `url = (sensitive value)` 줄은 plan에 나오지 않는다(옛 요약 3 · 4는 붙일 수 없었다).
# 출력 꼴 = 스크래치 실측(tofu 1.12.6 · grafana 4.45.2 · 로컬 상태 · 닫힌 루프백 provider) — 실제 plan 확인(VD). 조각은 README 원문 그대로(ordinal).
$ReadmeHiddenBlockFrags = [string[]]@(
    '`+ discord {`', '`+ email {`',
    '`# At least one attribute in this block is (or was) sensitive,`', '`# so its contents will not be displayed.`',
    '스크래치 실측(tofu 1.12.6 · grafana 4.45.2) — 실제 plan 확인(VD)', '「contact point 가림 아님」')
# 정지점 요약 4 = 2) plan 블록이 plan 줄 뒤에 찍는 비밀 아닌 확인 줄(contact point 이메일 주소는 plan에서 가려진다). 이 접두로 시작하는 코드 줄.
$ReadmeAlertEmailEcho = '"alert_email=$env:TF_VAR_alert_email'
# README 운영자 준비물 4 = kv 시드 블록 쌍(readme-pre-3 · T099 보정 2026-12-16): 값 쓰기 항목이 블록 폴더 · 파일 둘 · 런북 bootstrap.md §4 T099 절 ·
# 「apply 조건」을 가리키고, 그 파일 · 제목이 저장소에 있다. 운영자 절차에도 같은 링크 + 「apply 조건」 줄이 신원 확인 블록(1))보다 앞에 있다.
$ReadmeSeedBlockDir = 'specs/003-platform-foundation/design/t099-blocks/'
$ReadmeSeedBlockFiles = [string[]]@('r1-gx-kv-judge.ps1', 'w1-gx-kv-seed.ps1')
$BootstrapT099Heading = '### T099 — Grafana IaC 자격 kv 시드(kv/platform/grafana-cloud/iac · alerting)'
$ReadmeSeedRunbookLink = '](../../docs/runbooks/bootstrap.md#t099--grafana-iac-자격-kv-시드kvplatformgrafana-cloudiac--alerting)'
# README 첫 apply 뒤 시험 알림(readme-test-1 · T099 보정 2026-12-16): 운영자 절차 다음 절 · UI 경로 VD 표지 · 이메일과 Discord 각 한 번 · 못 받으면 다시 apply 0 ·
# provisioned contact point 를 UI 에서 고치지 않는다. 조각은 README 원문 그대로(ordinal).
$ReadmeTestSection = '## 첫 apply 뒤 시험 알림(운영자 · UI — 에이전트는 실행하지 않는다)'
$ReadmeTestFrags = [string[]]@('`/alerting/notifications`', '`jt-platform`', '시험 알림 화면 경로는 공식 문서 기준 — 실제 화면 확인(VD)', '이메일 1번 · Discord 1번',
    '도착하지 않으면 다시 apply하지 않는다', 'UI에서 고치지 않는다', '`alert_email`')

# Invoke-TofuIsolated env 격리 증명(iso-env-1 · fix-r2 N6): 부모에 잠시 두는 합성 이름. 자식에서 전부 없어야 한다.
# 실제 자격 이름(VAULT_TOKEN · GRAFANA_AUTH 등)은 건드리지 않는다 — VAULT_ · GRAFANA_ 접두는 합성 이름으로만 본다.
$IsoProbeNames = [string[]]@(
    'TF_DATA_DIR', 'TF_PLUGIN_CACHE_DIR', 'TF_CLI_ARGS', 'TF_CLI_ARGS_init', 'TF_CLI_CONFIG_FILE', 'TF_LOG_PATH', 'TF_VAR_t099_probe',
    'TF_TOKEN_t099_probe_invalid', 'TOFU_T099_PROBE', 'VAULT_T099_PROBE', 'GRAFANA_T099_PROBE', 'TERRAFORM_CONFIG')

# 승인 문면(plan 표 · 불변)과의 지표 편차(T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9). From = plan 칸 원문의 지표 · To = 규칙 식이 쓰는
# 지표 · Rules = 치환을 받는 규칙(그 밖의 규칙 식에는 From · To 둘 다 없어야 한다 — dev-cnpg-1). 근거: CNPG 백업은 barman-cloud 플러그인이 만들어
# in-core cnpg_collector_* 값은 0에 머물고 플러그인 지표가 신선하다(라이브 회차 2 prom-11). 두 지표 모두 gitops 스크레이프 keep 목록에 있다.
$PlanMetricDeviations = @(
    [pscustomobject]@{
        Id    = 'DJ-T096-1'
        From  = 'cnpg_collector_last_available_backup_timestamp'
        To    = 'barman_cloud_cloudnative_pg_io_last_available_backup_timestamp'
        Rules = [string[]]@('CnpgBackupStale', 'MetricsAbsent')
    })
# 편차를 기록하는 표지 — README 「알림 규칙」 절에 이 표지와 From · To가 함께 든 줄이 있어야 한다(dev-cnpg-1).
$DeviationMarker = '(T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9)'

# MetricsAbsent의 absent() 대상 6개 — plan 표 원문(같은 순서)과, 그 원문에 편차를 적용한 규칙 식의 대상.
$PlanAbsentSelectors = [string[]]@(
    'outbox_oldest_pending_seconds{namespace="jt-prod"}',
    'platform_backup_last_success_timestamp',
    'vault_core_unsealed',
    'cnpg_collector_last_available_backup_timestamp',
    'certmanager_certificate_expiration_timestamp_seconds',
    'argocd_app_info')
$ExpectedAbsentSelectors = [string[]]@(
    'outbox_oldest_pending_seconds{namespace="jt-prod"}',
    'platform_backup_last_success_timestamp',
    'vault_core_unsealed',
    'barman_cloud_cloudnative_pg_io_last_available_backup_timestamp',
    'certmanager_certificate_expiration_timestamp_seconds',
    'argocd_app_info')

# 요약 annotation이 쓰는 라벨(T096 회차 2 보정 2026-12-23 — summary-1): 요약의 {{ $labels.<이름> }} 목록(나오는 순서)을 규칙별로 고정한다.
#   PlatformBackupStale = exported_component(수집 뒤 라벨 이름 — 머리 주석) · CnpgBackupStale = namespace · pod(job platform/postgresql 대상 라벨).
$SummaryLabelPins = [ordered]@{
    'CnpgBackupStale'     = [string[]]@('namespace', 'pod')
    'PlatformBackupStale' = [string[]]@('exported_component')
}
# CnpgBackupStale 요약이 플러그인 기록이라는 것을 밝히는 조각.
$CnpgSummaryFrag = 'barman-cloud 플러그인'

# 규칙별 고정: Cond = plan 표 조건 칸 원문(마크다운 그대로) · Expr = 규칙 식 전문(골든).
# 백틱 없는 칸(예: "< 21d")의 임계는 Expr 골든이 그 값을 PromQL로 옮긴 형태를 고정한다(26h = 26*3600 · 21d = 21*86400).
$absentExpr = ($ExpectedAbsentSelectors | ForEach-Object {
        $metric = ($_ -split '\{', 2)[0]
        'label_replace(absent(' + $_ + '), "absent_metric", "' + $metric + '", "", "")'
    }) -join ' or '
$RulePins = [ordered]@{
    'NodeMemoryHigh'      = @{
        Cond = '`node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes > 9.5*2^30`(노드 A) / `> 8.5*2^30`(노드 B), 10m'
        Expr = '((node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes > 9.5*2^30) * on(instance) group_left(nodename) node_uname_info{nodename="joshtech-api"}) or ((node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes > 8.5*2^30) * on(instance) group_left(nodename) node_uname_info{nodename="joshtech-cache"})'
    }
    'ArgoAppOutOfSync'    = @{
        Cond = '15m'
        Expr = 'argocd_app_info{sync_status!="Synced"}'
    }
    'ArgoAppUnhealthy'    = @{
        Cond = '`argocd_app_info{health_status=~"Degraded\|Missing\|Unknown"}` 15m'
        Expr = 'argocd_app_info{health_status=~"Degraded|Missing|Unknown"}'
    }
    'CnpgBackupStale'     = @{
        # Cond = plan 칸 원문(불변 — in-core 지표) · Expr = 편차 DJ-T096-1을 적용한 식(플러그인 지표 · T096 회차 2 보정 2026-12-23)
        Cond = '`time() - cnpg_collector_last_available_backup_timestamp > 26*3600`'
        Expr = 'time() - barman_cloud_cloudnative_pg_io_last_available_backup_timestamp > 26*3600'
    }
    'PlatformBackupStale' = @{
        Cond = 'textfile `platform_backup_last_success_timestamp` > 26h'
        Expr = 'time() - platform_backup_last_success_timestamp > 26*3600'
    }
    'PvcUsageHigh'        = @{
        Cond = '`kubelet_volume_stats_used_bytes / kubelet_volume_stats_capacity_bytes > 0.8`'
        Expr = 'kubelet_volume_stats_used_bytes / kubelet_volume_stats_capacity_bytes > 0.8'
    }
    'VaultSealed'         = @{
        Cond = '`vault_core_unsealed == 0` 5m'
        Expr = 'vault_core_unsealed == 0'
    }
    'CertExpiringSoon'    = @{
        Cond = '< 21d'
        Expr = 'certmanager_certificate_expiration_timestamp_seconds - time() < 21*86400'
    }
    'QuotaNearLimit'      = @{
        Cond = 'used/hard > 0.9'
        Expr = 'kube_resourcequota{type="used"} / ignoring(type) kube_resourcequota{type="hard"} > 0.9'
    }
    'NodeDiskLow'         = @{
        Cond = 'avail/size < 0.15'
        Expr = 'node_filesystem_avail_bytes{fstype!~"tmpfs|overlay|squashfs"} / node_filesystem_size_bytes{fstype!~"tmpfs|overlay|squashfs"} < 0.15'
    }
    'OutboxOldestPending' = @{
        Cond = '`outbox_oldest_pending_seconds > 60`'
        Expr = 'outbox_oldest_pending_seconds > 60'
    }
    'MetricsAbsent'       = @{
        Cond = '`absent(outbox_oldest_pending_seconds{namespace="jt-prod"})` · `absent(platform_backup_last_success_timestamp)` · `absent(vault_core_unsealed)` · `absent(cnpg_collector_last_available_backup_timestamp)` · `absent(certmanager_certificate_expiration_timestamp_seconds)` · `absent(argocd_app_info)` — 합집합 6개 조건, 각 30m'
        Expr = $absentExpr
    }
    'UpgradeJobFailed'    = @{
        Cond = '`kube_job_status_failed{namespace="system-upgrade"} > 0`'
        Expr = 'kube_job_status_failed{namespace="system-upgrade"} > 0'
    }
}

$ExpectedTfFiles = [string[]]@('alerting.tf', 'backend.tf', 'dashboards.tf', 'data.tf', 'outputs.tf', 'providers.tf', 'variables.tf', 'versions.tf')
$ExpectedDashboards = [string[]]@('node-ram-budget', 'pod-error-rate', 'outbox-kafka')

# 대시보드별 필수 지표(부분 문자열)와 금지 지표. ESO externalsecret_status_condition은 plan §Observability 「알림 없는 대시보드 지표」(F4).
$DashboardRequired = @{
    'node-ram-budget' = [string[]]@('node_memory_MemTotal_bytes', 'node_memory_MemAvailable_bytes', 'node_uname_info{nodename="joshtech-api"}',
        'node_uname_info{nodename="joshtech-cache"}', 'kube_node_status_allocatable{resource="memory"}',
        'kube_pod_container_resource_requests{resource="memory"}', 'container_memory_working_set_bytes')
    'pod-error-rate'  = [string[]]@('traefik_service_request_duration_seconds_count{code=~"5.."}', 'kube_pod_container_status_restarts_total',
        'kube_pod_status_ready{condition="false"}', 'kube_pod_container_status_last_terminated_reason{reason="OOMKilled"}',
        'externalsecret_status_condition{condition="Ready",status="False"} > 0')
    'outbox-kafka'    = [string[]]@('outbox_pending', 'outbox_oldest_pending_seconds', 'outbox_dead_total', 'kafka_server_replicamanager_underreplicatedpartitions')
}
# 컨슈머 lag은 SP-2(kafkaExporter) — 지금 대시보드에 넣으면 영원히 빈 패널이다.
$DashboardForbidden = [string[]]@('kafka_consumergroup', 'consumergroup_lag', 'kafka_consumer_')

# 노드 예산 패널의 임계(바이트): A 예산 9 GiB · 경보 9.5 GiB / B 예산 8 GiB · 경보 8.5 GiB.
$GiB = [long]1073741824
$NodeBudgetSteps = @{
    'joshtech-api'   = [long[]]@((9 * $GiB), [long](9.5 * $GiB))
    'joshtech-cache' = [long[]]@((8 * $GiB), [long](8.5 * $GiB))
}

# 리터럴 비밀 패턴(어느 파일에서든 하나라도 나오면 FAIL). 합성 시험값은 소스에서 조각을 이어 만든다.
$SecretPatterns = [string[]]@(
    'glsa_[A-Za-z0-9_]{8,}',                         # Grafana 서비스 계정 토큰
    'glc_[A-Za-z0-9+/=_-]{8,}',                      # Grafana Cloud access policy 토큰
    '\bhv[sbr]\.[A-Za-z0-9_-]{8,}',                  # Vault 토큰
    '(?i)discord(app)?\.com/api/webhooks/',          # Discord webhook URL
    '-----BEGIN [A-Z ]*PRIVATE KEY-----',
    '(?m)^\s*auth\s*=\s*"',                          # provider auth 리터럴
    '(?m)^\s*url\s*=\s*"https://discord'
)

# ---- 도우미 ----------------------------------------------------------------------------------------------------------

function New-Case([string]$id, [bool]$ok, [string]$detail) {
    [pscustomobject]@{ Id = $id; Ok = $ok; Detail = $detail }
}

function Test-Same([string]$a, [string]$b) { [string]::Equals($a, $b, [StringComparison]::Ordinal) }

# 배열 매개변수는 $null이면 빈 배열로 읽는다(@($null)은 원소 1개라 집합 비교를 속인다).
function Get-Arr([string[]]$a) { if ($null -eq $a) { , [string[]]@() } else { , $a } }

function Test-SetEqual([string[]]$actual, [string[]]$expected) {
    $a = Get-Arr $actual
    $e = Get-Arr $expected
    $sa = [Collections.Generic.HashSet[string]]::new($a, [StringComparer]::Ordinal)
    $sa.Count -eq $a.Count -and $e.Count -eq $sa.Count -and $sa.SetEquals($e)
}

function Test-SeqEqual([string[]]$actual, [string[]]$expected) {
    [Linq.Enumerable]::SequenceEqual[string]((Get-Arr $actual), (Get-Arr $expected), [StringComparer]::Ordinal)
}

# 알림 이름 → 앵커 슬러그. 아래 정의는 tests/scripts/runbooks.tests.ps1(T114)의 ConvertTo-Kebab과 바이트 단위로 같아야 한다(사례 kebab-parity).
function ConvertTo-Kebab([string]$name) {
    $s = [regex]::Replace($name, '(?<=[a-z0-9])(?=[A-Z])', '-')
    $s = [regex]::Replace($s, '(?<=[A-Z])(?=[A-Z][a-z])', '-')
    return $s.ToLowerInvariant()
}

# 줄 정규화: 앞뒤 공백 제거 · 연속 공백 하나로 · 전체 줄 주석(# //)과 빈 줄 제거.
function Get-NormLines([string]$text) {
    $out = [Collections.Generic.List[string]]::new()
    foreach ($raw in ($text -split "\r?\n")) {
        $t = ($raw.Trim() -creplace '[ \t]+', ' ')
        if ($t.Length -eq 0 -or $t.StartsWith('#', [StringComparison]::Ordinal) -or $t.StartsWith('//', [StringComparison]::Ordinal)) { continue }
        $out.Add($t)
    }
    , [string[]]$out.ToArray()
}

# 깊이 0에서 머리 줄 패턴과 맞는 블록(머리 ~ 닫는 줄)을 모두 돌려준다. 문자열 안 중괄호는 한 줄 안에서 짝이 맞는다는 전제다
# (이 스택은 heredoc · 블록 주석을 쓰지 않는다 — hcl-1이 강제).
function Get-Blocks([string[]]$lines, [string]$headerPattern) {
    $blocks = [Collections.Generic.List[object]]::new()
    $depth = 0
    $cur = $null
    foreach ($l in $lines) {
        if ($null -eq $cur -and $depth -eq 0 -and $l -cmatch $headerPattern) { $cur = [Collections.Generic.List[string]]::new() }
        if ($null -ne $cur) { $cur.Add($l) }
        $depth += ([regex]::Matches($l, '\{')).Count - ([regex]::Matches($l, '\}')).Count
        if ($depth -lt 0) { $depth = 0 }
        if ($null -ne $cur -and $depth -eq 0) { $blocks.Add([string[]]$cur.ToArray()); $cur = $null }
    }
    , [object[]]$blocks.ToArray()
}

function Get-Inner([string[]]$block) {
    if ($null -eq $block -or $block.Count -le 2) { return , [string[]]@() }
    , [string[]]$block[1..($block.Count - 2)]
}

function Test-HasLine([string[]]$lines, [string]$line) { $null -ne $lines -and [Array]::IndexOf($lines, $line) -ge 0 }

function Get-LineCount([string[]]$lines, [string]$line) { @((Get-Arr $lines) | Where-Object { Test-Same $_ $line }).Count }

# 블록 안쪽 줄 가운데 중첩 블록 · 맵 바깥(깊이 0)의 속성 줄만.
function Get-TopLines([string[]]$inner) {
    $depth = 0
    $out = [Collections.Generic.List[string]]::new()
    foreach ($l in (Get-Arr $inner)) {
        $delta = ([regex]::Matches($l, '\{')).Count - ([regex]::Matches($l, '\}')).Count
        if ($depth -eq 0 -and $delta -eq 0) { $out.Add($l) }
        $depth += $delta
        if ($depth -lt 0) { $depth = 0 }
    }
    , [string[]]$out.ToArray()
}

# 하나뿐인 블록만 증거로 쓴다(없거나 둘 이상이면 $null).
function Get-OnlyBlock([string[]]$lines, [string]$headerPattern) {
    $b = Get-Blocks $lines $headerPattern
    if ($b.Count -ne 1) { return $null }
    , [string[]]$b[0]
}

function Read-Stack([string]$dir) {
    $files = [Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) { return , $files }
    $root = (Resolve-Path -LiteralPath $dir).Path
    $strict = [Text.UTF8Encoding]::new($false, $true)
    foreach ($f in Get-ChildItem -LiteralPath $root -Recurse -File -Force) {
        $rel = [IO.Path]::GetRelativePath($root, $f.FullName).Replace('\', '/')
        if ($rel.StartsWith('.terraform/', [StringComparison]::Ordinal)) { continue }
        $bytes = [IO.File]::ReadAllBytes($f.FullName)
        try { $text = $strict.GetString($bytes) } catch { $text = "<<invalid-utf8>>" }
        $files[$rel] = $text
    }
    , $files
}

function ConvertFrom-JsonText([string]$text) {
    $text | ConvertFrom-Json -DateKind String -Depth 64
}

# plan 알림 표: 머리 줄 `| 지표 | 알림 규칙 | 조건 |` 바로 아래 구분선 다음부터 표가 끝날 때까지.
function Get-PlanAlertRows([string]$planText) {
    $lines = [string[]]($planText -split "\r?\n")
    $headers = @(for ($i = 0; $i -lt $lines.Count; $i++) { if (Test-Same $lines[$i].Trim() '| 지표 | 알림 규칙 | 조건 |') { $i } })
    if ($headers.Count -ne 1) { return $null }
    $rows = [Collections.Generic.List[object]]::new()
    for ($i = $headers[0] + 2; $i -lt $lines.Count; $i++) {
        $t = $lines[$i].Trim()
        if (-not $t.StartsWith('|', [StringComparison]::Ordinal)) { break }
        $m = [regex]::Match($t, '^\|[^`|]*\|\s*`(?<name>[A-Za-z]+)`\s*\|\s*(?<cond>.*?)\s*\|$')
        if (-not $m.Success) { $rows.Add([pscustomobject]@{ Name = '<unparsed>'; Cond = $t }); continue }
        $rows.Add([pscustomobject]@{ Name = $m.Groups['name'].Value; Cond = $m.Groups['cond'].Value })
    }
    , [object[]]$rows.ToArray()
}

function Get-CondFragments([string]$cond) {
    , [string[]]@([regex]::Matches($cond, '`([^`]+)`') | ForEach-Object { $_.Groups[1].Value.Replace('\|', '|') })
}

# plan 칸 조각 → 규칙 식과 대조할 꼴: 그 규칙이 $PlanMetricDeviations의 Rules에 있으면 From → To(ordinal 치환), 아니면 그대로.
function ConvertTo-DeviatedFragment([string]$rule, [string]$frag) {
    foreach ($d in $PlanMetricDeviations) {
        if (@($d.Rules | Where-Object { Test-Same $_ $rule }).Count -gt 0) { $frag = $frag.Replace($d.From, $d.To) }
    }
    $frag
}

function Get-CondDurations([string]$cond) {
    $rest = [regex]::Replace($cond, '`[^`]*`', ' ')
    , [string[]]@([regex]::Matches($rest, '(?<![\w.*^])(\d+m)(?!\w)') | ForEach-Object { $_.Groups[1].Value })
}

# infra/vault/policies.tf의 eso-platform heredoc → 규칙 목록. 줄은 한 줄 꼴 `path "<p>" { capabilities = [...] }`만 받는다(다른 꼴 ·
# `+` 세그먼트 · 가운데 `*` · 같은 경로 중복 = 해석 불가 → Error, fail closed). 전체 행 주석만 지운다(tofu.tests.ps1 vt-* 와 같은 전처리).
function Get-EsoPlatformAcl([string]$text) {
    if ([string]::IsNullOrEmpty($text)) { return [pscustomobject]@{ Error = 'policies.tf를 읽지 못했다'; Lines = [string[]]@(); Rules = @() } }
    $code = ($text -replace "`r`n", "`n") -replace '(?m)^[ \t]*(#|//).*$', ''
    $ms = [regex]::Matches($code, '(?ms)^[ \t]*"eso-platform"[ \t]*=[ \t]*<<-?EOT[ \t]*$(.*?)^[ \t]*EOT[ \t]*$')
    if ($ms.Count -ne 1) { return [pscustomobject]@{ Error = "eso-platform heredoc $($ms.Count)개(정확히 1이어야 한다)"; Lines = [string[]]@(); Rules = @() } }
    $lines = [string[]]@(($ms[0].Groups[1].Value -split "`n") | ForEach-Object { $_.Trim() -creplace '[ \t]+', ' ' } | Where-Object { $_.Length -gt 0 })
    $rules = [Collections.Generic.List[object]]::new()
    foreach ($l in $lines) {
        $m = [regex]::Match($l, '^path "(?<p>[^"]+)" \{ capabilities = \[(?<c>"[a-z]+"(?:, "[a-z]+")*)\] \}$')
        if (-not $m.Success) { return [pscustomobject]@{ Error = "해석할 수 없는 정책 줄: $l"; Lines = $lines; Rules = @() } }
        $p = $m.Groups['p'].Value
        if ($p.Contains('+') -or $p.TrimEnd('*').Contains('*') -or $p.EndsWith('**', [StringComparison]::Ordinal)) {
            return [pscustomobject]@{ Error = "하네스가 재현하지 않는 패턴(+ 세그먼트 · 가운데 *): $p"; Lines = $lines; Rules = @() }
        }
        if (@($rules | Where-Object { Test-Same $_.Path $p }).Count -gt 0) { return [pscustomobject]@{ Error = "같은 경로 규칙 중복: $p"; Lines = $lines; Rules = @() } }
        $caps = [string[]]@([regex]::Matches($m.Groups['c'].Value, '"([a-z]+)"') | ForEach-Object { $_.Groups[1].Value })
        [Array]::Sort($caps, [StringComparer]::Ordinal)
        $rules.Add([pscustomobject]@{ Path = $p; Glob = $p.EndsWith('*', [StringComparison]::Ordinal); Prefix = $p.TrimEnd('*'); Caps = ($caps -join ',') })
    }
    [pscustomobject]@{ Error = $null; Lines = $lines; Rules = [object[]]$rules.ToArray() }
}

# Vault ACL 한 정책 안의 규칙 선택(`+` 없는 경우): 정확한 경로 규칙이 먼저, 없으면 접두가 맞는 glob 가운데 가장 긴 접두가 이긴다.
# 맞는 규칙이 없으면 '<none>'(= 권한 없음).
function Resolve-VaultCaps([object[]]$rules, [string]$path) {
    $exact = @($rules | Where-Object { -not $_.Glob -and (Test-Same $_.Path $path) })
    if ($exact.Count -eq 1) { return $exact[0].Caps }
    $globs = @($rules | Where-Object { $_.Glob -and $path.StartsWith($_.Prefix, [StringComparison]::Ordinal) } | Sort-Object { $_.Prefix.Length } -Descending)
    if ($globs.Count -eq 0) { return '<none>' }
    $globs[0].Caps
}

# 마크다운 `## <제목>` 절(제목 줄 다음 ~ 다음 `## ` 직전)의 줄들. 제목이 정확히 하나가 아니면 $null.
function Get-MdSection([string]$text, [string]$heading) {
    $lines = [string[]]($text -split "\n")
    $idx = @(for ($i = 0; $i -lt $lines.Count; $i++) { if (Test-Same $lines[$i].TrimEnd() $heading) { $i } })
    if ($idx.Count -ne 1) { return $null }
    $out = [Collections.Generic.List[string]]::new()
    for ($i = $idx[0] + 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i].StartsWith('## ', [StringComparison]::Ordinal)) { break }
        $out.Add($lines[$i])
    }
    , [string[]]$out.ToArray()
}

# 번호 목록 항목(`<n>. ` 머리 줄 + 들여쓴 이어지는 줄)을 항목 문자열 목록으로. 번호 없는 줄은 항목을 닫는다.
function Get-NumberedItems([string[]]$lines) {
    $items = [Collections.Generic.List[string]]::new()
    $cur = $null
    foreach ($l in (Get-Arr $lines)) {
        if ($l -cmatch '^\d+\. ') { if ($null -ne $cur) { $items.Add($cur) }; $cur = $l; continue }
        if ($null -ne $cur -and $l -cmatch '^\s+\S') { $cur += "`n" + $l; continue }
        if ($null -ne $cur) { $items.Add($cur); $cur = $null }
    }
    if ($null -ne $cur) { $items.Add($cur) }
    , [string[]]$items.ToArray()
}

# 마크다운 `## <접두>…` 절(제목 줄이 접두로 시작하는 줄이 정확히 하나) — 제목 끝말이 바뀔 수 있는 남의 문서 절(vault-unseal.md `## §0 `)에 쓴다.
# 줄은 TrimEnd. 제목이 정확히 하나가 아니면 $null.
function Get-MdSectionByPrefix([string]$text, [string]$prefix) {
    $lines = [string[]]($text -split "\n")
    $idx = @(for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i].StartsWith($prefix, [StringComparison]::Ordinal)) { $i } })
    if ($idx.Count -ne 1) { return $null }
    $out = [Collections.Generic.List[string]]::new()
    for ($i = $idx[0] + 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i].StartsWith('## ', [StringComparison]::Ordinal)) { break }
        $out.Add($lines[$i].TrimEnd())
    }
    , [string[]]$out.ToArray()
}

# 절 줄 목록 → 코드 블록(``` 줄이 차례로 열고 닫는다). Start · End = 여는 · 닫는 줄의 절 안 번호, Lines = 그 사이 줄(TrimEnd).
# Unclosed = 닫히지 않은 블록의 여는 줄 번호(-1 = 없음).
function Get-Fences([string[]]$sec) {
    $s = Get-Arr $sec
    $list = [Collections.Generic.List[object]]::new()
    $open = -1
    for ($i = 0; $i -lt $s.Count; $i++) {
        if (-not $s[$i].StartsWith('```', [StringComparison]::Ordinal)) { continue }
        if ($open -lt 0) { $open = $i; continue }
        $lines = [string[]]@(if ($i - $open -gt 1) { $s[($open + 1)..($i - 1)] | ForEach-Object { $_.TrimEnd() } })
        $list.Add([pscustomobject]@{ Start = $open; End = $i; Lines = $lines })
        $open = -1
    }
    [pscustomobject]@{ Fences = [object[]]$list.ToArray(); Unclosed = $open }
}

# 코드 줄의 명령 부분: 전체 행 주석 · 빈 줄 = '', 줄 끝 주석은 ' # '(앞뒤 공백) 앞까지. 문자열 안 '#'은 앞뒤 공백 없이 쓰인다(판정 블록).
function Get-CodePart([string]$line) {
    $t = $line.Trim()
    if ($t.StartsWith('#', [StringComparison]::Ordinal)) { return '' }
    $k = $t.IndexOf(' # ', [StringComparison]::Ordinal)
    if ($k -ge 0) { return $t.Substring(0, $k).TrimEnd() }
    $t
}

# 첫 plan의 add 대상 = .tf의 자원 인스턴스 주소(정규화 줄). for_each는 toset(local.dashboard_names)만 locals의 dashboard_names 목록으로
# 펼친다(그 줄은 시험 dash-tf가 고정). 그 밖의 for_each · count · 머리 꼴은 '<해석 불가 …>' 표지 — README 기대와 맞지 않아 실패한다(fail closed).
function Get-TfInstanceAddresses([string[]]$tfLines) {
    $all = Get-Arr $tfLines
    $names = [string[]]@($all | Where-Object { $_ -cmatch '^dashboard_names = \[' } | ForEach-Object { [regex]::Matches($_, '"([^"]+)"') } | ForEach-Object { $_.Groups[1].Value })
    $out = [Collections.Generic.List[string]]::new()
    foreach ($b in (Get-Blocks $all '^resource "')) {
        $m = [regex]::Match($b[0], '^resource "(?<t>[a-z0-9_]+)" "(?<n>[a-z0-9_]+)" \{$')
        if (-not $m.Success) { $out.Add("<해석 불가 머리: $($b[0])>"); continue }
        $addr = $m.Groups['t'].Value + '.' + $m.Groups['n'].Value
        $meta = [string[]]@((Get-TopLines (Get-Inner $b)) | Where-Object { $_ -cmatch '^(for_each|count) = ' })
        if ($meta.Count -eq 0) { $out.Add($addr) }
        elseif ($meta.Count -eq 1 -and (Test-Same $meta[0] 'for_each = toset(local.dashboard_names)') -and $names.Count -gt 0) {
            foreach ($k in $names) { $out.Add($addr + '["' + $k + '"]') }
        }
        else { $out.Add("<해석 불가 for_each/count: $addr>") }
    }
    , [string[]]$out.ToArray()
}

# tofu 자식 프로세스(격리): 홈 · 앱 데이터 env를 $isoRoot 아래 빈 디렉터리로 바꾸고, VAULT_* · GRAFANA_* · TOFU_*와 TF_IN_AUTOMATION을
# 뺀 TF_* 전부를 뺀다(이름 기준 — 값은 읽지 않는다). TF_DATA_DIR · TF_PLUGIN_CACHE_DIR · TF_CLI_ARGS* · TF_LOG_PATH · TF_CLI_CONFIG_FILE ·
# TF_TOKEN_* · TF_VAR_*는 절대 경로 · 인자 · 자격이라 홈을 바꿔도 따라오지 않으므로 지운다(사례 iso-env-1 · fix-r2 N6). TF_IN_AUTOMATION은
# 1로 준다. stdout · stderr는 UTF-8로 읽는다(validate -json 원문에 한글 진단이 섞여도 깨지지 않게). 시간 한도를 넘으면 죽이고 -1.
function Invoke-TofuIsolated([string]$exe, [string[]]$argv, [string]$isoRoot, [int]$timeoutMs = 300000) {
    $psi = [Diagnostics.ProcessStartInfo]::new($exe)
    foreach ($a in $argv) { $psi.ArgumentList.Add($a) }
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = [Text.UTF8Encoding]::new($false)
    $psi.StandardErrorEncoding = [Text.UTF8Encoding]::new($false)
    foreach ($k in @($psi.Environment.Keys)) {
        # TERRAFORM_CONFIG = OpenTofu 레거시 CLI 설정 경로(TF_CLI_CONFIG_FILE이 없을 때 읽는다 — 2026-12-11 점검 N7 실측)
        if (($k -match '^(VAULT_|GRAFANA_|TOFU_|TF_)' -and $k -notmatch '^TF_IN_AUTOMATION$') -or $k -eq 'TERRAFORM_CONFIG') { [void]$psi.Environment.Remove($k) }
    }
    $psi.Environment['HOME'] = Join-Path $isoRoot 'home'
    $psi.Environment['USERPROFILE'] = Join-Path $isoRoot 'home'
    $psi.Environment['APPDATA'] = Join-Path $isoRoot 'appdata'
    $psi.Environment['LOCALAPPDATA'] = Join-Path $isoRoot 'localappdata'
    $psi.Environment['TF_IN_AUTOMATION'] = '1'
    $p = [Diagnostics.Process]::Start($psi)
    $o = $p.StandardOutput.ReadToEndAsync()
    $e = $p.StandardError.ReadToEndAsync()
    if (-not $p.WaitForExit($timeoutMs)) {
        try { $p.Kill($true) } catch { }
        return [pscustomobject]@{ Code = -1; Out = ''; Err = "시간 한도 $timeoutMs ms 초과" }
    }
    $p.WaitForExit()
    [pscustomobject]@{ Code = $p.ExitCode; Out = $o.Result; Err = $e.Result }
}

# ---- 사례 --------------------------------------------------------------------------------------------------------

function Invoke-Group([string]$id, [scriptblock]$body) {
    try { & $body }
    catch { New-Case $id $false "처리되지 않은 예외: $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }
}

# $ctx: 스택 밖 입력 원문(키 '<plan>' · '<gitignore>' · '<vault-policies>' · '<incident-doc>' · '<runbooks-test>' · '<vault-unseal>' · '<self>') —
# 회귀 변이가 바꿀 수 있다.
function Invoke-StackCases($stack, $ctx) {
    $planText = $ctx['<plan>']
    $gitignoreText = $ctx['<gitignore>']
    $tfNames =[string[]]@($stack.Keys | Where-Object { $_ -cmatch '^[^/]+\.tf$' } | Sort-Object)
    $tfText = @{}
    foreach ($n in $tfNames) { $tfText[$n] = Get-NormLines $stack[$n] }
    $tfAll = [string[]]@(foreach ($n in $tfNames) { $tfText[$n] })
    function Get-Tf([string]$name) { if ($tfText.ContainsKey($name)) { , [string[]]$tfText[$name] } else { , [string[]]@() } }

    # --- 파일 구성 ---
    Invoke-Group 'files-tf' {
        $allTf = [string[]]@($stack.Keys | Where-Object { $_ -cmatch '\.tf$' })
        New-Case 'files-tf' (Test-SetEqual $allTf $ExpectedTfFiles) "*.tf 집합이 정확히 [$($ExpectedTfFiles -join ', ')]여야 한다(실제: $($allTf -join ', '))"
    }
    Invoke-Group 'files-req' {
        $missing = @('.terraform.lock.hcl', 'README.md', 'alert-rules.json') | Where-Object { -not $stack.ContainsKey($_) }
        New-Case 'files-req' ($missing.Count -eq 0) "필수 파일 없음: $($missing -join ', ')"
    }
    Invoke-Group 'files-forbidden' {
        $bad = @($stack.Keys | Where-Object {
                $_ -cmatch '(?i)(\.tfvars(\.json)?$|\.tfstate|\.pem$|\.key$|(^|/)\.env)' -and $_ -cnotmatch '\.auto\.tfvars\.example$'
            })
        New-Case 'files-forbidden' ($bad.Count -eq 0) "금지 파일(변수 · 상태 · 키): $($bad -join ', ')"
    }
    Invoke-Group 'enc-1' {
        $bad = @($stack.Keys | Where-Object {
                $t = $stack[$_]
                (Test-Same $t '<<invalid-utf8>>') -or $t.StartsWith([string][char]0xFEFF, [StringComparison]::Ordinal) -or $t.Contains("`r")
            })
        New-Case 'enc-1' ($bad.Count -eq 0) "UTF-8(BOM 없음) · LF가 아닌 파일: $($bad -join ', ')"
    }
    Invoke-Group 'hcl-1' {
        $bad = @($tfNames | Where-Object { $stack[$_] -cmatch '<<-?[A-Z]|/\*' })
        New-Case 'hcl-1' ($bad.Count -eq 0) "heredoc · 블록 주석 금지(중괄호 파서 전제): $($bad -join ', ')"
    }

    # --- provider 핀 · 잠금 ---
    Invoke-Group 'prov-1' {
        $v = Get-Tf 'versions.tf'
        $tb = Get-OnlyBlock $v '^terraform \{$'
        $rp = if ($tb) { Get-OnlyBlock (Get-Inner $tb) '^required_providers \{$' }
        $g = if ($rp) { Get-OnlyBlock (Get-Inner $rp) '^grafana = \{$' }
        $h = if ($rp) { Get-OnlyBlock (Get-Inner $rp) '^vault = \{$' }
        $sources = @($v | Where-Object { $_ -cmatch '^source = ' })
        $ok = $null -ne $tb -and (Test-HasLine $tb 'required_version = ">= 1.12.6"') -and
            $null -ne $g -and (Test-HasLine $g 'source = "grafana/grafana"') -and (Test-HasLine $g 'version = "~> 4.45.0"') -and
            $null -ne $h -and (Test-HasLine $h 'source = "hashicorp/vault"') -and (Test-HasLine $h 'version = "~> 5.11.0"') -and
            $sources.Count -eq 2 -and @($tfAll | Where-Object { $_ -cmatch '^required_providers \{$' }).Count -eq 1
        New-Case 'prov-1' $ok 'versions.tf: required_version ">= 1.12.6" · grafana/grafana "~> 4.45.0" · hashicorp/vault "~> 5.11.0" · provider 정확히 2'
    }
    Invoke-Group 'prov-2' {
        $lock = if ($stack.ContainsKey('.terraform.lock.hcl')) { Get-NormLines $stack['.terraform.lock.hcl'] } else { [string[]]@() }
        $names = [string[]]@($lock | ForEach-Object { if ($_ -cmatch '^provider "([^"]+)" \{$') { $Matches[1] } })
        $g = Get-OnlyBlock $lock '^provider "registry\.opentofu\.org/grafana/grafana" \{$'
        $h = Get-OnlyBlock $lock '^provider "registry\.opentofu\.org/hashicorp/vault" \{$'
        function Test-LockBlock($b, [string]$versionPattern, [string]$constraint) {
            $null -ne $b -and @($b | Where-Object { $_ -cmatch $versionPattern }).Count -eq 1 -and
            (Test-HasLine $b "constraints = `"$constraint`"") -and
            @($b | Where-Object { $_ -cmatch '^"h1:[A-Za-z0-9+/=]+",$' }).Count -ge 1 -and
            @($b | Where-Object { $_ -cmatch '^"zh:[0-9a-f]{64}",$' }).Count -ge 1
        }
        $ok = (Test-SetEqual $names @('registry.opentofu.org/grafana/grafana', 'registry.opentofu.org/hashicorp/vault')) -and
            (Test-LockBlock $g '^version = "4\.45\.\d+"$' '~> 4.45.0') -and (Test-LockBlock $h '^version = "5\.11\.\d+"$' '~> 5.11.0')
        New-Case 'prov-2' $ok ".terraform.lock.hcl: grafana 4.45.x(~> 4.45.0) · vault 5.11.x(~> 5.11.0) 둘뿐 · h1/zh 해시 존재(실제 provider: $($names -join ', '))"
    }
    Invoke-Group 'prov-3' {
        $p = Get-Tf 'providers.tf'
        $gb = Get-Blocks $tfAll '^provider "grafana" \{$'
        $g = if ($gb.Count -eq 1) { Get-Inner $gb[0] } else { $null }
        $ok = $null -ne $g -and $g.Count -eq 2 -and (Test-HasLine $g 'url = var.grafana_url') -and
            (Test-HasLine $g 'auth = ephemeral.vault_kv_secret_v2.grafana_iac.data["token"]') -and
            (Get-Blocks $p '^provider "grafana" \{$').Count -eq 1
        New-Case 'prov-3' $ok 'provider "grafana"는 providers.tf에 하나 · 속성은 url = var.grafana_url, auth = ephemeral.vault_kv_secret_v2.grafana_iac.data["token"] 둘뿐'
    }
    Invoke-Group 'prov-4' {
        $p = Get-Tf 'providers.tf'
        $eph = Get-Blocks $tfAll '^ephemeral '
        $e = Get-OnlyBlock $p '^ephemeral "vault_kv_secret_v2" "grafana_iac" \{$'
        $loc = Get-OnlyBlock $p '^locals \{$'
        $dataVault = Get-Blocks $tfAll '^data "vault_'
        $dataRefsIac = @($dataVault | Where-Object { ($_ -join "`n") -cmatch 'vault_grafana_iac_name|grafana-cloud/iac' })
        $vp = Get-OnlyBlock $tfAll '^provider "vault" \{$'
        $ok = $eph.Count -eq 1 -and $null -ne $e -and (Test-HasLine $e 'mount = local.vault_kv_mount') -and
            (Test-HasLine $e 'name = local.vault_grafana_iac_name') -and
            $null -ne $loc -and (Test-HasLine $loc 'vault_kv_mount = "kv"') -and
            (Test-HasLine $loc 'vault_grafana_iac_name = "platform/grafana-cloud/iac"') -and
            (Test-HasLine $loc 'vault_alerting_name = "platform/grafana-cloud/alerting"') -and
            $dataRefsIac.Count -eq 0 -and $null -ne $vp -and
            @($tfAll | Where-Object { $_ -cmatch 'grafana-cloud/iac' }).Count -eq 1
        New-Case 'prov-4' $ok '서비스 계정 토큰은 ephemeral vault_kv_secret_v2.grafana_iac(kv · platform/grafana-cloud/iac)로만 읽는다 — data 소스(상태 파일 저장)로 읽지 않는다'
    }

    # --- 변수 ---
    Invoke-Group 'vars-1' {
        $v = Get-Tf 'variables.tf'
        $b = Get-OnlyBlock $v '^variable "alert_email" \{$'
        $secretVars = @($tfAll | Where-Object { $_ -cmatch '^variable "[^"]*(?i:token|secret|webhook|password|auth|key)[^"]*" \{$' })
        $ok = $null -ne $b -and @($b | Where-Object { $_ -cmatch '^default\s*=' }).Count -eq 0 -and
            (Test-HasLine $b 'nullable = false') -and (Get-Blocks (Get-Inner $b) '^validation \{$').Count -eq 1 -and
            $secretVars.Count -eq 0
        New-Case 'vars-1' $ok 'variable alert_email: default 없음 · nullable = false · validation 1 / 토큰 · webhook 류 변수 0(비밀은 Vault에서만)'
    }
    Invoke-Group 'vars-2' {
        $v = Get-Tf 'variables.tf'
        $b = Get-OnlyBlock $v '^variable "runbook_base_url" \{$'
        $ok = $null -ne $b -and (Test-HasLine $b 'default = "https://github.com/joshua92y/joshuatech_ver2/blob/main/"') -and
            (Get-Blocks (Get-Inner $b) '^validation \{$').Count -eq 1
        New-Case 'vars-2' $ok 'variable runbook_base_url: 기본값 = 공개 저장소 main의 blob 루트(끝 /) · validation 1'
    }

    # --- 알림 규칙 데이터 ---
    $rules = $null
    $rulesError = ''
    try {
        $doc = if ($stack.ContainsKey('alert-rules.json')) { ConvertFrom-JsonText $stack['alert-rules.json'] } else { $null }
        $rootKeys = if ($doc) { [string[]]@($doc.PSObject.Properties.Name) } else { [string[]]@() }
        if ($doc -and (Test-SeqEqual $rootKeys @('rules')) -and $doc.rules -is [array]) { $rules = @($doc.rules) }
        else { $rulesError = "최상위 키: $($rootKeys -join ', ')" }
    }
    catch { $rulesError = "파싱 실패: $($_.Exception.Message)" }
    New-Case 'rules-json' ($null -ne $rules) "alert-rules.json이 파싱되고 최상위 키는 rules(배열) 하나뿐이어야 한다 — $rulesError"
    $byName = [Collections.Generic.Dictionary[string, object]]::new([StringComparer]::Ordinal)
    if ($rules) { foreach ($r in $rules) { if ($r.name -is [string] -and -not $byName.ContainsKey($r.name)) { $byName[$r.name] = $r } } }
    function Get-Rule([string]$n) { if ($byName.ContainsKey($n)) { $byName[$n] } else { $null } }

    Invoke-Group 'rules-names' {
        $names = [string[]]@(if ($rules) { $rules | ForEach-Object { [string]$_.name } })
        New-Case 'rules-names' (Test-SeqEqual $names $ExpectedRuleNames) "규칙 13개의 이름 · 순서가 계약과 같아야 한다(실제 $($names.Count)개: $($names -join ', '))"
    }
    Invoke-Group 'rules-keys' {
        $bad = @(if ($rules) {
                $rules | Where-Object {
                    $keys = [string[]]@($_.PSObject.Properties.Name)
                    -not (Test-SetEqual $keys @('name', 'for', 'expr', 'summary', 'runbook_url')) -or
                    @($_.PSObject.Properties | Where-Object { $_.Value -isnot [string] -or $_.Value.Trim().Length -eq 0 }).Count -gt 0
                }
            })
        New-Case 'rules-keys' ($null -ne $rules -and $rules.Count -gt 0 -and $bad.Count -eq 0) '규칙 객체 키는 정확히 name · for · expr · summary · runbook_url이고 값은 빈 문자열이 아닌 문자열'
    }
    Invoke-Group 'rules-runbook' {
        $kebabOk = Test-SeqEqual ([string[]]@($ExpectedRuleNames | ForEach-Object { ConvertTo-Kebab $_ })) $ExpectedSlugs
        $bad = @(if ($rules) { $rules | Where-Object { -not (Test-Same ([string]$_.runbook_url) ($RunbookPrefix + (ConvertTo-Kebab ([string]$_.name)))) } | ForEach-Object { $_.name } })
        New-Case 'rules-runbook' ($kebabOk -and $null -ne $rules -and $rules.Count -gt 0 -and $bad.Count -eq 0) "runbook_url = $RunbookPrefix<이름의 kebab-case>여야 한다(어긋난 규칙: $($bad -join ', '))"
    }

    # --- kebab 규칙 = T114(runbooks.tests.ps1)와 같은 정의(F6) ---
    Invoke-Group 'kebab-1' {
        $got = [string[]]@($ExpectedRuleNames | ForEach-Object { ConvertTo-Kebab $_ })
        $bad = @($KebabPairs | Where-Object { -not (Test-Same (ConvertTo-Kebab $_[0]) $_[1]) } | ForEach-Object { "$($_[0]) -> $(ConvertTo-Kebab $_[0])" })
        New-Case 'kebab-1' ((Test-SeqEqual $got $ExpectedSlugs) -and $bad.Count -eq 0) "13개 이름 → 13개 슬러그(실제: $($got -join ', ')) · 약어 짝 어긋남: $($bad -join ' | ')"
    }
    Invoke-Group 'kebab-parity' {
        # 정의 블록(열 0 `function ConvertTo-Kebab([string]$name) {` ~ 열 0 `}`)을 두 파일에서 원문 그대로 떼어 ordinal로 비교한다.
        $rx = '(?ms)^function ConvertTo-Kebab\(\[string\]\$name\) \{\n.*?^\}'
        $mine = [regex]::Matches([string]$ctx['<self>'], $rx)
        $theirs = [regex]::Matches([string]$ctx['<runbooks-test>'], $rx)
        $ok = $mine.Count -eq 1 -and $theirs.Count -eq 1 -and (Test-Same $mine[0].Value $theirs[0].Value)
        New-Case 'kebab-parity' $ok "ConvertTo-Kebab 정의가 tests/scripts/runbooks.tests.ps1과 바이트 단위로 같아야 한다(정의 수: 이 파일 $($mine.Count) · runbooks $($theirs.Count))"
    }

    # --- runbook_url 실제 값(F2): 절대 접두(GitHub main) + #<slug> 접미, 앵커는 incident-response.md에 정확히 하나 ---
    Invoke-Group 'runbook-url-abs' {
        $v = Get-Tf 'variables.tf'
        $b = Get-OnlyBlock $v '^variable "runbook_base_url" \{$'
        $defs = [string[]]@(if ($b) { $b | ForEach-Object { if ($_ -cmatch '^default = "([^"]*)"$') { $Matches[1] } } })
        $problems = [Collections.Generic.List[string]]::new()
        if ($defs.Count -ne 1) { $problems.Add("runbook_base_url 기본값 $($defs.Count)개") }
        if ($null -eq $rules -or $rules.Count -ne $ExpectedRuleNames.Count) { $problems.Add('규칙 13개가 없다') }
        elseif ($defs.Count -eq 1) {
            foreach ($r in $rules) {
                $eff = $defs[0] + [string]$r.runbook_url
                $slug = ConvertTo-Kebab ([string]$r.name)
                $ok = $eff.StartsWith($RunbookAbsPrefix, [StringComparison]::Ordinal) -and $eff.EndsWith('#' + $slug, [StringComparison]::Ordinal) -and
                    (Test-Same $eff ($RunbookAbsPrefix + $slug))
                if (-not $ok) { $problems.Add("$($r.name): $eff") }
            }
        }
        New-Case 'runbook-url-abs' ($problems.Count -eq 0) "annotation runbook_url = $RunbookAbsPrefix<slug>(절대 접두 · #<slug> 접미) — $($problems -join ' / ')"
    }
    Invoke-Group 'runbook-anchors' {
        $docLines = [string[]]@(([string]$ctx['<incident-doc>']) -split "\n" | ForEach-Object { $_.TrimEnd() })
        $slugs = [string[]]@(if ($rules) { $rules | ForEach-Object { ([string]$_.runbook_url -split '#', 2)[-1] } })
        $bad = @($slugs | Where-Object { $h = "#### $_"; @($docLines | Where-Object { Test-Same $_ $h }).Count -ne 1 })
        New-Case 'runbook-anchors' ($slugs.Count -eq $ExpectedRuleNames.Count -and $bad.Count -eq 0) "incident-response.md에 '#### <slug>' 제목이 정확히 하나가 아닌 슬러그: $($bad -join ', ')(슬러그 $($slugs.Count)개)"
    }

    # 구조 검사(PromQL 파서 대용 — promtool이 없는 환경에서 괄호 · 따옴표 짝만 본다. 문법 자체는 라이브 평가에서 확인한다).
    Invoke-Group 'rules-syntax' {
        $bad = @(if ($rules) {
                $rules | Where-Object {
                    $e = [string]$_.expr
                    $stackChars = [Collections.Generic.Stack[char]]::new()
                    $inQuote = $false
                    $broken = $false
                    foreach ($ch in $e.ToCharArray()) {
                        if ($ch -eq [char]'"') { $inQuote = -not $inQuote; continue }
                        if ($inQuote) { continue }
                        if ('([{'.Contains($ch)) { $stackChars.Push($ch) }
                        elseif (')]}'.Contains($ch)) {
                            $want = @{ [char]')' = [char]'('; [char]']' = [char]'['; [char]'}' = [char]'{' }[$ch]
                            if ($stackChars.Count -eq 0 -or $stackChars.Pop() -ne $want) { $broken = $true; break }
                        }
                    }
                    $broken -or $inQuote -or $stackChars.Count -ne 0
                } | ForEach-Object { $_.name }
            })
        New-Case 'rules-syntax' ($null -ne $rules -and $rules.Count -gt 0 -and $bad.Count -eq 0) "괄호 · 따옴표 짝이 맞지 않는 식: $($bad -join ', ')"
    }

    # --- plan 표 고정 ---
    $planRows = Get-PlanAlertRows $planText
    Invoke-Group 'plan-table' {
        $names = [string[]]@(if ($planRows) { $planRows | ForEach-Object { $_.Name } })
        New-Case 'plan-table' ($null -ne $planRows -and (Test-SeqEqual $names $ExpectedRuleNames)) "plan 알림 표의 행이 정확히 13개 규칙(같은 순서)이어야 한다(실제: $($names -join ', '))"
    }
    foreach ($name in $RulePins.Keys) {
        $pin = $RulePins[$name]
        Invoke-Group "pin-$name" {
            $row = @(if ($planRows) { $planRows | Where-Object { Test-Same $_.Name $name } })
            $r = Get-Rule $name
            $problems = [Collections.Generic.List[string]]::new()
            if ($row.Count -ne 1) { $problems.Add("plan 행 $($row.Count)개") }
            elseif (-not (Test-Same $row[0].Cond $pin.Cond)) { $problems.Add("plan 조건 칸이 고정값과 다르다: [$($row[0].Cond)]") }
            if ($null -eq $r) { $problems.Add('규칙 없음') }
            else {
                $expr = [string]$r.expr
                if (-not (Test-Same $expr $pin.Expr)) { $problems.Add("식이 골든과 다르다: [$expr]") }
                if ($row.Count -eq 1) {
                    foreach ($frag in (Get-CondFragments $row[0].Cond)) {
                        # 편차 규칙(DJ-T096-1)은 plan 원문 조각에 From → To를 적용한 꼴을 식에서 찾는다(T096 회차 2 보정 2026-12-23)
                        $want = ConvertTo-DeviatedFragment $name $frag
                        if (-not $expr.Contains($want, [StringComparison]::Ordinal)) {
                            $note = if (Test-Same $want $frag) { '' } else { " (plan 원문 [$frag] — 편차 DJ-T096-1 치환 뒤)" }
                            $problems.Add("plan 조각 없음: [$want]$note")
                        }
                    }
                    $durs = Get-CondDurations $row[0].Cond
                    if ($durs.Count -gt 1) { $problems.Add("plan 칸 지속시간이 여럿: $($durs -join ', ')") }
                    $wantFor = if ($durs.Count -eq 1) { $durs[0] } else { '0s' }
                    if (-not (Test-Same ([string]$r.for) $wantFor)) { $problems.Add("for = $($r.for), plan = $wantFor") }
                }
            }
            New-Case "pin-$name" ($problems.Count -eq 0) ($problems -join ' / ')
        }
    }
    Invoke-Group 'absent-1' {
        $r = Get-Rule 'MetricsAbsent'
        $expr = if ($r) { [string]$r.expr } else { '' }
        $wraps = [regex]::Matches($expr, 'label_replace\(absent\((?<sel>[^()]*)\), "absent_metric", "(?<label>[a-z_]+)", "", ""\)')
        $sels = [string[]]@($wraps | ForEach-Object { $_.Groups['sel'].Value })
        $labels = [string[]]@($wraps | ForEach-Object { $_.Groups['label'].Value })
        $labelsMatch = @($wraps | Where-Object { -not (Test-Same $_.Groups['label'].Value (($_.Groups['sel'].Value -split '\{', 2)[0])) }).Count -eq 0
        $ok = $null -ne $r -and ([regex]::Matches($expr, 'absent\(')).Count -eq 6 -and (Test-SeqEqual $sels $ExpectedAbsentSelectors) -and
            (Test-SetEqual $labels ([string[]]@($labels | Select-Object -Unique))) -and $labelsMatch -and (Test-Same ([string]$r.for) '30m')
        New-Case 'absent-1' $ok "MetricsAbsent: absent() 정확히 6개 · 각각 label_replace(absent_metric = 지표 이름)로 구분 · for 30m(실제 대상: $($sels -join ', '))"
    }
    Invoke-Group 'absent-2' {
        $row = @(if ($planRows) { $planRows | Where-Object { Test-Same $_.Name 'MetricsAbsent' } })
        $planSels = [string[]]@(if ($row.Count -eq 1) {
                (Get-CondFragments $row[0].Cond) | ForEach-Object { if ($_ -cmatch '^absent\((.+)\)$') { $Matches[1] } }
            })
        $mapped = [string[]]@($planSels | ForEach-Object { ConvertTo-DeviatedFragment 'MetricsAbsent' $_ })
        New-Case 'absent-2' ((Test-SeqEqual $planSels $PlanAbsentSelectors) -and (Test-SeqEqual $mapped $ExpectedAbsentSelectors)) "plan 표의 absent() 대상 6개가 plan 원문 목록과 같고, 편차 DJ-T096-1 치환 뒤 규칙 식 대상과 같아야 한다(plan: $($planSels -join ', ') · 치환 뒤: $($mapped -join ', '))"
    }
    # 편차 기록(T096 회차 2 보정 2026-12-23 — DJ-T096-1): ① plan 칸(불변 원문)에는 From이 그대로 있다(칸이 바뀌면 편차 표를 다시 본다) ·
    #   ② 편차 규칙의 식에는 To가 있고 From이 없다 · ③ 그 밖의 규칙 식에는 From · To 둘 다 없다 · ④ README 「알림 규칙」 절에 표지 + From + To 줄.
    Invoke-Group 'dev-cnpg-1' {
        $problems = [Collections.Generic.List[string]]::new()
        $readmeText = if ($stack.ContainsKey('README.md')) { $stack['README.md'] } else { '' }
        $ruleSec = [string[]](Get-Arr (Get-MdSection $readmeText '## 알림 규칙'))
        foreach ($d in $PlanMetricDeviations) {
            foreach ($rn in $d.Rules) {
                $row = @(if ($planRows) { $planRows | Where-Object { Test-Same $_.Name $rn } })
                if ($row.Count -ne 1 -or -not $row[0].Cond.Contains($d.From, [StringComparison]::Ordinal)) { $problems.Add("plan 행 $rn 칸에 $($d.From)이 없다 — 편차 $($d.Id) 표를 다시 본다") }
                $r = Get-Rule $rn
                $expr = if ($r) { [string]$r.expr } else { '' }
                if (-not $expr.Contains($d.To, [StringComparison]::Ordinal)) { $problems.Add("$rn 식에 $($d.To) 없음") }
                if ($expr.Contains($d.From, [StringComparison]::Ordinal)) { $problems.Add("$rn 식에 아직 $($d.From)") }
            }
            foreach ($r in @(if ($rules) { $rules })) {
                $n = [string]$r.name
                if (@($d.Rules | Where-Object { Test-Same $_ $n }).Count -gt 0) { continue }
                $e = [string]$r.expr
                if ($e.Contains($d.From, [StringComparison]::Ordinal) -or $e.Contains($d.To, [StringComparison]::Ordinal)) { $problems.Add("편차 밖 규칙 $n 식에 $($d.From) 또는 $($d.To)") }
            }
            $noted = @($ruleSec | Where-Object { $_.Contains($DeviationMarker, [StringComparison]::Ordinal) -and $_.Contains($d.From, [StringComparison]::Ordinal) -and $_.Contains($d.To, [StringComparison]::Ordinal) })
            if ($noted.Count -lt 1) { $problems.Add("README 「알림 규칙」 절에 표지 $DeviationMarker + $($d.From) + $($d.To)가 든 줄이 없다") }
        }
        New-Case 'dev-cnpg-1' ($problems.Count -eq 0) "승인 문면 편차 DJ-T096-1(plan 칸 = in-core 원문 · CnpgBackupStale · MetricsAbsent 식 = 플러그인 지표 · README 기록) — $($problems -join ' / ')"
    }
    # 요약 라벨(T096 회차 2 보정 2026-12-23 — prom-9): 규칙별 {{ $labels.<이름> }} 목록 = $SummaryLabelPins · CnpgBackupStale 요약 = 플러그인 기록 표현.
    Invoke-Group 'summary-1' {
        $problems = [Collections.Generic.List[string]]::new()
        foreach ($rn in $SummaryLabelPins.Keys) {
            $r = Get-Rule $rn
            if ($null -eq $r) { $problems.Add("$rn 규칙 없음"); continue }
            $got = [string[]]@([regex]::Matches([string]$r.summary, '\{\{ \$labels\.(?<l>[A-Za-z_][A-Za-z0-9_]*) \}\}') | ForEach-Object { $_.Groups['l'].Value })
            if (-not (Test-SeqEqual $got $SummaryLabelPins[$rn])) { $problems.Add("$rn 요약 라벨 [$($got -join ', ')] (기대 [$($SummaryLabelPins[$rn] -join ', ')])") }
        }
        $c = Get-Rule 'CnpgBackupStale'
        if ($null -ne $c -and -not ([string]$c.summary).Contains($CnpgSummaryFrag, [StringComparison]::Ordinal)) { $problems.Add("CnpgBackupStale 요약에 [$CnpgSummaryFrag] 없음") }
        New-Case 'summary-1' ($problems.Count -eq 0) "요약 라벨 고정(PlatformBackupStale = exported_component · CnpgBackupStale = namespace/pod · 플러그인 기록) — $($problems -join ' / ')"
    }

    # --- 규칙 그룹 배선(HCL) ---
    Invoke-Group 'tf-rule' {
        $a = Get-Tf 'alerting.tf'
        $all = Get-Blocks $tfAll '^resource "grafana_rule_group" '
        $g = Get-OnlyBlock $a '^resource "grafana_rule_group" "platform" \{$'
        $want = [string[]]@(
            'name = "jt-platform"', 'folder_uid = grafana_folder.platform.uid', 'interval_seconds = 60', 'dynamic "rule" {',
            'for_each = local.alert_rules', 'name = rule.value.name', 'uid = "jt-${split("#", rule.value.runbook_url)[1]}"',
            'condition = "B"', 'for = rule.value.for', 'no_data_state = "OK"', 'exec_err_state = "Error"', 'is_paused = false',
            'team = "platform"', 'summary = rule.value.summary', 'runbook_url = "${var.runbook_base_url}${rule.value.runbook_url}"',
            'ref_id = "A"', 'datasource_uid = data.grafana_data_source.prometheus.uid', 'expr = rule.value.expr', 'instant = true',
            'range = false', 'ref_id = "B"', 'datasource_uid = "__expr__"', 'type = "math"',
            'expression = "is_number($A) || is_nan($A) || is_inf($A)"')
        $missing = @(if ($g) { $want | Where-Object { -not (Test-HasLine $g $_) } } else { $want })
        $static = @(if ($g) { $g | Where-Object { $_ -cmatch '^rule \{$' } })
        $ok = $all.Count -eq 1 -and $null -ne $g -and $missing.Count -eq 0 -and $static.Count -eq 0 -and
            (Get-LineCount $g 'dynamic "rule" {') -eq 1 -and (Get-LineCount $g 'runbook_url = "${var.runbook_base_url}${rule.value.runbook_url}"') -eq 1
        New-Case 'tf-rule' $ok "grafana_rule_group 하나(alerting.tf)가 alert-rules.json 13개를 dynamic으로 펼친다 — 빠진 줄: $($missing -join ' | ')"
    }
    Invoke-Group 'tf-rule-src' {
        $a = Get-Tf 'alerting.tf'
        $src = 'alert_rules = jsondecode(file("${path.module}/alert-rules.json")).rules'
        $ok = (Get-LineCount $a $src) -eq 1 -and (Get-LineCount $tfAll $src) -eq 1 -and
            @($tfAll | Where-Object { $_ -cmatch '^alert_rules\s*=' }).Count -eq 1
        New-Case 'tf-rule-src' $ok "규칙 원천은 alerting.tf locals의 [$src] 한 줄뿐"
    }

    # --- mute timing · contact point · 알림 정책 ---
    Invoke-Group 'mute-1' {
        $a = Get-Tf 'alerting.tf'
        $all = Get-Blocks $tfAll '^resource "grafana_mute_timing" '
        $m = Get-OnlyBlock $a '^resource "grafana_mute_timing" "upgrade_window" \{$'
        $iv = Get-Blocks (Get-Inner $m) '^intervals \{$'
        $ivb = if ($iv.Count -eq 1) { [string[]]$iv[0] } else { $null }
        $tm = Get-Blocks (Get-Inner $ivb) '^times \{$'
        $ok = $all.Count -eq 1 -and $null -ne $m -and (Test-HasLine $m 'name = "k3s-upgrade-window"') -and $null -ne $ivb -and
            (Test-HasLine $ivb 'weekdays = ["sunday"]') -and (Test-HasLine $ivb 'location = "Asia/Seoul"') -and
            $tm.Count -eq 1 -and (Test-HasLine $tm[0] 'start = "03:00"') -and (Test-HasLine $tm[0] 'end = "05:00"') -and
            @($m | Where-Object { $_ -cmatch '^(months|days_of_month|years) =' }).Count -eq 0
        New-Case 'mute-1' $ok 'mute timing 하나: k3s-upgrade-window = 일요일 03:00–05:00 Asia/Seoul(KST) · intervals 1 · times 1 · 월 · 일 · 연 제한 없음'
    }
    Invoke-Group 'contact-1' {
        $a = Get-Tf 'alerting.tf'
        $d = Get-Tf 'data.tf'
        $all = Get-Blocks $tfAll '^resource "grafana_contact_point" '
        $c = Get-OnlyBlock $a '^resource "grafana_contact_point" "platform" \{$'
        $inner = Get-Inner $c
        $email = Get-Blocks $inner '^email \{$'
        $discord = Get-Blocks $inner '^discord \{$'
        $other = @((Get-Blocks $inner '^[a-z_]+ \{$') | Where-Object { $_[0] -cnotmatch '^(email|discord) \{$' })
        $dv = Get-OnlyBlock $d '^data "vault_kv_secret_v2" "alerting" \{$'
        $ok = $all.Count -eq 1 -and $null -ne $c -and (Test-HasLine $c 'name = "jt-platform"') -and
            $email.Count -eq 1 -and (Test-HasLine $email[0] 'addresses = [var.alert_email]') -and
            $discord.Count -eq 1 -and (Test-HasLine $discord[0] 'url = data.vault_kv_secret_v2.alerting.data["discord_webhook_url"]') -and
            $other.Count -eq 0 -and $null -ne $dv -and (Test-HasLine $dv 'mount = local.vault_kv_mount') -and
            (Test-HasLine $dv 'name = local.vault_alerting_name')
        New-Case 'contact-1' $ok 'contact point jt-platform = email(var.alert_email) 1 + discord(Vault kv platform/grafana-cloud/alerting.discord_webhook_url) 1, 그 밖의 통합 0'
    }
    Invoke-Group 'policy-1' {
        $a = Get-Tf 'alerting.tf'
        $all = Get-Blocks $tfAll '^resource "grafana_notification_policy" '
        $p = Get-OnlyBlock $a '^resource "grafana_notification_policy" "platform" \{$'
        $children = Get-Blocks (Get-Inner $p) '^policy \{$'
        $child = if ($children.Count -eq 1) { [string[]]$children[0] } else { $null }
        $matchers = Get-Blocks (Get-Inner $child) '^matcher \{$'
        $rootLines = Get-TopLines (Get-Inner $p)
        $childLines = Get-TopLines (Get-Inner $child)
        $ok = $all.Count -eq 1 -and $null -ne $p -and (Test-HasLine $rootLines 'contact_point = grafana_contact_point.platform.name') -and
            @($rootLines | Where-Object { $_ -cmatch '^(mute_timings|active_timings) =' }).Count -eq 0 -and
            $null -ne $child -and (Test-HasLine $childLines 'contact_point = grafana_contact_point.platform.name') -and
            (Test-HasLine $childLines 'mute_timings = [grafana_mute_timing.upgrade_window.name]') -and
            @($child | Where-Object { $_ -cmatch '^active_timings =' }).Count -eq 0 -and
            $matchers.Count -eq 1 -and (Test-HasLine $matchers[0] 'label = "team"') -and (Test-HasLine $matchers[0] 'match = "="') -and
            (Test-HasLine $matchers[0] 'value = "platform"')
        New-Case 'policy-1' $ok '알림 정책: 루트 → jt-platform · 하위 정책 1(team = platform → jt-platform · mute k3s-upgrade-window)'
    }

    # --- 비밀 ---
    Invoke-Group 'secrets-1' {
        $hits = [Collections.Generic.List[string]]::new()
        foreach ($k in $stack.Keys) {
            foreach ($pat in $SecretPatterns) { if ($stack[$k] -cmatch $pat) { $hits.Add("$k ~ $pat") } }
        }
        New-Case 'secrets-1' ($hits.Count -eq 0) "리터럴 비밀 패턴: $($hits -join ' ; ')"
    }
    Invoke-Group 'secrets-2' {
        $gi = Get-NormLines $gitignoreText
        $missing = @('.terraform/', '*.tfstate', '*.tfvars', '*.tfplan') | Where-Object { -not (Test-HasLine $gi $_) }
        New-Case 'secrets-2' ($missing.Count -eq 0) ".gitignore에 없는 줄: $($missing -join ', ')"
    }

    # --- Vault 경계(F1): 이 스택의 두 경로는 「ESO 밖」(data-model §8) — eso-platform deny로 강제, Alloy 경로는 그대로 read ---
    Invoke-Group 'vault-deny-1' {
        $problems = [Collections.Generic.List[string]]::new()
        $acl = Get-EsoPlatformAcl ([string]$ctx['<vault-policies>'])
        if ($acl.Error) { $problems.Add($acl.Error) }
        else {
            foreach ($want in $VaultGrafanaDenyLines) { if ((Get-LineCount $acl.Lines $want) -ne 1) { $problems.Add("deny 줄이 정확히 하나가 아니다: $want") } }
            $loc = Get-OnlyBlock (Get-Tf 'providers.tf') '^locals \{$'
            $names = [string[]]@(foreach ($k in 'vault_grafana_iac_name', 'vault_alerting_name') {
                    @($loc | ForEach-Object { if ($_ -cmatch ('^' + $k + ' = "([^"]+)"$')) { $Matches[1] } })
                })
            if ($names.Count -ne 2) { $problems.Add("providers.tf locals의 Vault 경로 $($names.Count)개(2)") }
            $expect = [ordered]@{}
            foreach ($n in $names) { $expect["kv/data/$n"] = 'deny'; $expect["kv/metadata/$n"] = 'deny' }
            foreach ($p in $VaultAlloyPaths) { $expect[$p] = 'read' }
            $expect['kv/data/platform/access/tester-m2m'] = 'deny'
            foreach ($p in $expect.Keys) {
                $got = Resolve-VaultCaps $acl.Rules $p
                if (-not (Test-Same $got $expect[$p])) { $problems.Add("$p -> [$got](기대 [$($expect[$p])])") }
            }
        }
        New-Case 'vault-deny-1' ($problems.Count -eq 0) "eso-platform: grafana-cloud/* deny 두 줄 · 이 스택 경로 = deny · kv/platform/grafana-cloud 자체 = read — $($problems -join ' / ')"
    }

    # --- README 운영자 선행 조건(F1 · F2)과 라이브 실측 항목(F5) ---
    $readme = if ($stack.ContainsKey('README.md')) { $stack['README.md'] } else { '' }
    Invoke-Group 'readme-pre-1' {
        $items = Get-NumberedItems (Get-MdSection $readme '## 운영자 준비물(apply 전)')
        $denyFrags = [string[]]@('`kv/data/platform/grafana-cloud/*`', '`kv/metadata/platform/grafana-cloud/*`', '`vault policy read eso-platform`', '**뒤에만**')
        $denyIdx = @(for ($i = 0; $i -lt $items.Count; $i++) { $it = $items[$i]; if (@($denyFrags | Where-Object { -not $it.Contains($_, [StringComparison]::Ordinal) }).Count -eq 0) { $i } })
        $writeIdx = @(for ($i = 0; $i -lt $items.Count; $i++) { if ($items[$i].Contains('`kv/platform/grafana-cloud/iac` — 키 `token`', [StringComparison]::Ordinal)) { $i } })
        $ok = $denyIdx.Count -eq 1 -and $writeIdx.Count -eq 1 -and $denyIdx[0] -lt $writeIdx[0]
        New-Case 'readme-pre-1' $ok "README 운영자 준비물: deny apply · 정책 되읽기 항목(1개)이 값 쓰기 항목(1개)보다 앞이어야 한다(deny 항목 $($denyIdx -join ',') · 쓰기 항목 $($writeIdx -join ',') · 항목 $($items.Count)개)"
    }
    Invoke-Group 'readme-pre-2' {
        # 런북 링크 판정(F2 · fix-r2 N5): 판정은 슬러그 집합 비교($ReadmeJudgeLines)이고, 읽기 전용 코드 블록 하나에만 있으며, 그 블록은
        # apply 블록과 다른 블록이고 그보다 앞이다. 링크 확인 문장은 판정 블록보다 앞이다.
        # T099 보정 2026-12-24(사용자 결정 UD-1 = A): 문장 = 「첫 apply는 main 병합을 기다리지 않는다」 + 결정 표지(한 줄) · 옛 「main에 들어간 뒤에만」
        # 문장은 README 전체에 0 · 판정 블록은 PR #2 병합 뒤 정보용(주석 조각) · 블록 안에 옛 관문 문구(1)로 간다) 0.
        $sec = [string[]](Get-Arr (Get-MdSection $readme '## 운영자 절차(plan · apply — 에이전트는 실행하지 않는다)'))
        $problems = [Collections.Generic.List[string]]::new()
        # 코드 블록: ``` 줄이 차례로 열고 닫는다(닫히지 않은 블록 = 문제).
        $fences = [Collections.Generic.List[object]]::new()
        $open = -1
        for ($i = 0; $i -lt $sec.Count; $i++) {
            if (-not $sec[$i].StartsWith('```', [StringComparison]::Ordinal)) { continue }
            if ($open -lt 0) { $open = $i; continue }
            $fenceLines = [string[]]@(if ($i - $open -gt 1) { $sec[($open + 1)..($i - 1)] | ForEach-Object { $_.TrimEnd() } })
            $fences.Add([pscustomobject]@{ Start = $open; Lines = $fenceLines })
            $open = -1
        }
        if ($open -ge 0) { $problems.Add("닫히지 않은 코드 블록(절 안 줄 $open)") }
        function Find-Fences([string]$frag) { , [object[]]@($fences | Where-Object { @($_.Lines | Where-Object { $_.Contains($frag, [StringComparison]::Ordinal) }).Count -gt 0 }) }
        $judge = Find-Fences 'git cat-file -e origin/main:docs/runbooks/incident-response.md'
        # apply 블록 = apply 고정 줄이 든 블록(T099 보정 2026-12-16 — -chdir도 따옴표: 이전 조각 'tofu -chdir=infra/grafana apply ')
        $apply = Find-Fences $ReadmeApplyCmd
        $iRule = @(for ($i = 0; $i -lt $sec.Count; $i++) { if ($sec[$i].Contains($ReadmeLinkRule, [StringComparison]::Ordinal)) { $i } })
        if ($judge.Count -ne 1) { $problems.Add("판정 블록 $($judge.Count)개(1)") }
        if ($apply.Count -ne 1) { $problems.Add("apply 블록 $($apply.Count)개(1)") }
        if ($iRule.Count -ne 1) { $problems.Add("링크 확인 문장 [$ReadmeLinkRule] $($iRule.Count)개(1)") }
        elseif (-not $sec[$iRule[0]].Contains($ReadmeUd1Marker, [StringComparison]::Ordinal)) { $problems.Add("링크 확인 문장 줄에 결정 표지 $ReadmeUd1Marker 없음") }
        if ($readme.Contains($ReadmeLinkRuleOld, [StringComparison]::Ordinal)) { $problems.Add("옛 문장 [$ReadmeLinkRuleOld]이 README에 남아 있다(UD-1 = A와 어긋남)") }
        if ($judge.Count -eq 1 -and $apply.Count -eq 1) {
            $j = $judge[0]
            if ($j.Start -ge $apply[0].Start) { $problems.Add('판정 블록이 apply 블록과 같은 블록이거나 그 뒤다') }
            if ($iRule.Count -eq 1 -and $iRule[0] -ge $j.Start) { $problems.Add('링크 확인 문장이 판정 블록 뒤다') }
            foreach ($need in $ReadmeJudgeLines) { if ((Get-LineCount $j.Lines $need) -ne 1) { $problems.Add("판정 블록에 정확히 한 번 있지 않은 줄: $need") } }
            $code = [string[]]@($j.Lines | Where-Object { -not $_.TrimStart().StartsWith('#', [StringComparison]::Ordinal) })
            foreach ($ban in $ReadmeJudgeForbidden) {
                $hit = @($code | Where-Object { $_.Contains($ban, [StringComparison]::Ordinal) })
                if ($hit.Count -gt 0) { $problems.Add("판정 블록(읽기 전용) 코드 줄에 금지 조각 '$ban': $($hit -join ' ; ')") }
            }
            $comment = (@($j.Lines | Where-Object { $_.TrimStart().StartsWith('#', [StringComparison]::Ordinal) }) -join "`n")
            foreach ($need in $ReadmeJudgeInfoFrags) { if (-not $comment.Contains($need, [StringComparison]::Ordinal)) { $problems.Add("판정 블록 주석에 없음(정보용 표지): $need") } }
            $gate = @($j.Lines | Where-Object { $_.Contains($ReadmeJudgeGateOld, [StringComparison]::Ordinal) })
            if ($gate.Count -gt 0) { $problems.Add("판정 블록에 옛 관문 문구 '$ReadmeJudgeGateOld': $($gate -join ' ; ')") }
        }
        New-Case 'readme-pre-2' ($problems.Count -eq 0) "README 운영자 절차: 런북 링크 판정 = 슬러그 집합(alert-rules.json runbook_url 13개 · origin/main 판에 '#### <slug>' 정확히 하나) · 읽기 전용 블록 · apply 블록과 다른 블록이고 그보다 앞 · PR #2 병합 뒤 정보용(UD-1 = A — 첫 apply는 기다리지 않는다) — $($problems -join ' / ')"
    }
    Invoke-Group 'readme-pre-3' {
        # 값 쓰기는 손 명령이 아니라 T099 운영자 블록 쌍(R → W → R)으로 한다 — 쓰기 항목(4)이 블록 폴더 · 파일 둘 · 런북 절 링크 · 「apply 조건」을 가리키고,
        # 블록 파일 둘과 런북 제목이 저장소에 있다. 운영자 절차에는 같은 링크와 「apply 조건」이 든 줄이 신원 확인 블록(1))보다 앞에 정확히 하나 있다.
        $problems = [Collections.Generic.List[string]]::new()
        $items = Get-NumberedItems (Get-MdSection $readme '## 운영자 준비물(apply 전)')
        $w = @($items | Where-Object { $_.Contains('`kv/platform/grafana-cloud/iac` — 키 `token`', [StringComparison]::Ordinal) })
        if ($w.Count -ne 1) { $problems.Add("값 쓰기 항목 $($w.Count)개(1)") }
        else {
            foreach ($need in @('`' + $ReadmeSeedBlockDir + '`') + @($ReadmeSeedBlockFiles | ForEach-Object { '`' + $_ + '`' }) + @($ReadmeSeedRunbookLink, '「apply 조건」')) {
                if (-not $w[0].Contains($need, [StringComparison]::Ordinal)) { $problems.Add("값 쓰기 항목에 없음: $need") }
            }
        }
        foreach ($f in $ReadmeSeedBlockFiles) {
            if (-not (Test-Path -LiteralPath (Join-Path $repo ($ReadmeSeedBlockDir + $f)) -PathType Leaf)) { $problems.Add("블록 파일 없음: $ReadmeSeedBlockDir$f") }
        }
        $bsPath = Join-Path $repo 'docs/runbooks/bootstrap.md'
        $bs = if (Test-Path -LiteralPath $bsPath -PathType Leaf) { [string[]]([IO.File]::ReadAllText($bsPath, [Text.UTF8Encoding]::new($false)) -split "\r?\n") } else { [string[]]@() }
        if ((Get-LineCount $bs $BootstrapT099Heading) -ne 1) { $problems.Add("docs/runbooks/bootstrap.md에 제목 [$BootstrapT099Heading]이 정확히 하나가 아니다") }
        $op = [string[]](Get-Arr (Get-MdSection $readme '## 운영자 절차(plan · apply — 에이전트는 실행하지 않는다)'))
        $opHit = @(for ($i = 0; $i -lt $op.Count; $i++) { if ($op[$i].Contains($ReadmeSeedRunbookLink, [StringComparison]::Ordinal) -and $op[$i].Contains('「apply 조건」', [StringComparison]::Ordinal)) { $i } })
        $idAt = @(for ($i = 0; $i -lt $op.Count; $i++) { if ($op[$i].Contains($ReadmeSealHttpCmd, [StringComparison]::Ordinal)) { $i } })
        if ($opHit.Count -ne 1) { $problems.Add("운영자 절차에 런북 링크 + 「apply 조건」 줄 $($opHit.Count)개(1)") }
        elseif ($idAt.Count -lt 1 -or $opHit[0] -ge $idAt[0]) { $problems.Add('운영자 절차의 kv 시드 선행 줄이 신원 확인 블록(1))보다 앞이 아니다') }
        New-Case 'readme-pre-3' ($problems.Count -eq 0) "README 운영자 준비물 4(값 쓰기) = T099 시드 블록 쌍(폴더 · 파일 둘 실재) · 런북 bootstrap.md §4 T099 · 「apply 조건」 · 운영자 절차 선행 줄 — $($problems -join ' / ')"
    }
    Invoke-Group 'readme-test-1' {
        # 첫 apply 뒤 시험 알림(운영자 · UI): 운영자 절차 바로 다음 절이고, UI 경로 VD 표지 · 이메일 · Discord 각 한 번 · 못 받으면 다시 apply 0 · provisioned contact point 를
        # UI 에서 고치지 않는다는 조각이 모두 있다. 절 안에는 코드 블록이 없다(운영자 절차 5)가 절의 마지막 코드 블록이라는 readme-op-6 과 겹치지 않게 따로 둔 절).
        $problems = [Collections.Generic.List[string]]::new()
        $lines = [string[]]($readme -split "\n" | ForEach-Object { $_.TrimEnd() })
        $h2 = @(for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i].StartsWith('## ', [StringComparison]::Ordinal)) { $i } })
        $iOp = @($h2 | Where-Object { Test-Same $lines[$_] '## 운영자 절차(plan · apply — 에이전트는 실행하지 않는다)' })
        $iT = @($h2 | Where-Object { Test-Same $lines[$_] $ReadmeTestSection })
        if ($iT.Count -ne 1) { $problems.Add("절 [$ReadmeTestSection] $($iT.Count)개(1)") }
        elseif ($iOp.Count -ne 1 -or [Array]::IndexOf([int[]]$h2, [int]$iT[0]) -ne [Array]::IndexOf([int[]]$h2, [int]$iOp[0]) + 1) { $problems.Add('시험 알림 절이 운영자 절차 바로 다음 ## 절이 아니다') }
        else {
            $sec = [string[]](Get-Arr (Get-MdSection $readme $ReadmeTestSection))
            $secText = $sec -join "`n"
            foreach ($need in $ReadmeTestFrags) { if (-not $secText.Contains($need, [StringComparison]::Ordinal)) { $problems.Add("시험 알림 절에 없음: $need") } }
            if (@($sec | Where-Object { $_.StartsWith('```', [StringComparison]::Ordinal) }).Count -gt 0) { $problems.Add('시험 알림 절에 코드 블록이 있다') }
        }
        New-Case 'readme-test-1' ($problems.Count -eq 0) "README 첫 apply 뒤 시험 알림(UI · 이메일 · Discord 각 한 번 · VD 표지 · 다시 apply 0 · UI에서 고치지 않는다) — $($problems -join ' / ')"
    }
    Invoke-Group 'readme-live-1' {
        $problems = [Collections.Generic.List[string]]::new()
        $r = Get-Rule 'NodeMemoryHigh'
        $expr = if ($r) { [string]$r.expr } else { '' }
        # 규칙 식에서 임계를 뺀 노드별 조인 질의를 만든다(README · 대시보드 stat 패널이 같은 질의여야 한다).
        $ms = @([regex]::Matches($expr, '\(\((?<lhs>[^()]+?) > [0-9.*^]+\) (?<join>\* on\(instance\) group_left\(nodename\) node_uname_info\{nodename="(?<node>[^"]+)"\})\)'))
        $nodes = [string[]]@($ms | ForEach-Object { $_.Groups['node'].Value })
        if (-not (Test-SeqEqual $nodes @('joshtech-api', 'joshtech-cache'))) { $problems.Add("NodeMemoryHigh 식에서 노드 조인을 떼지 못했다(노드: $($nodes -join ', '))") }
        $queries = [ordered]@{}
        foreach ($m in $ms) { $queries[$m.Groups['node'].Value] = '(' + $m.Groups['lhs'].Value + ') ' + $m.Groups['join'].Value }
        $countQ = 'count by (nodename) (node_uname_info{nodename=~"' + ($nodes -join '|') + '"})'
        $sec = Get-MdSection $readme '## 라이브 실측(T096 인계)'
        $secText = if ($null -ne $sec) { $sec -join "`n" } else { '' }
        if ($null -eq $sec) { $problems.Add("README 절 '## 라이브 실측(T096 인계)' 없음") }
        foreach ($need in @("``$countQ`` → 정확히 2 시리즈") + @($queries.Values | ForEach-Object { "``$_`` → 정확히 1 시리즈" }) + @('`jt-node-ram-budget`', '`no_data_state = OK`')) {
            if (-not $secText.Contains($need, [StringComparison]::Ordinal)) { $problems.Add("README에 없음: $need") }
        }
        $dash = $null
        try { if ($stack.ContainsKey('dashboards/node-ram-budget.json')) { $dash = ConvertFrom-JsonText $stack['dashboards/node-ram-budget.json'] } } catch { $dash = $null }
        foreach ($node in $queries.Keys) {
            $stat = @(if ($dash) { @($dash.panels) | Where-Object { (Test-Same ([string]$_.type) 'stat') -and @(@($_.targets) | Where-Object { Test-Same ([string]$_.expr) $queries[$node] }).Count -eq 1 } })
            if ($stat.Count -ne 1) { $problems.Add("node-ram-budget stat 패널 중 식이 [$($queries[$node])]인 것 $($stat.Count)개(1)") }
        }
        New-Case 'readme-live-1' ($problems.Count -eq 0) "NodeMemoryHigh 노드 조인 라이브 실측(T096 인계 · 조인이 비면 경보가 조용히 OK) — $($problems -join ' / ')"
    }

    # --- README 운영자 절차(T099 보정 2026-12-16 · readme-op-1..8) ---
    # 절의 코드 블록을 역할 고정 줄(상수)로 찾는다. vault-unseal.md(<vault-unseal>)는 §0(`## §0 ` 절)에서 가리킴 · 같은 꼴을 대조하는 데에만 읽는다.
    $opSec = [string[]](Get-Arr (Get-MdSection $readme $ReadmeOpSection))
    $opFx = Get-Fences $opSec
    $opFences = [object[]]$opFx.Fences
    $unseal = [string]$ctx['<vault-unseal>']
    $unsealS0 = [string[]](Get-Arr (Get-MdSectionByPrefix $unseal '## §0 '))
    $unsealS0Text = $unsealS0 -join "`n"
    function Find-OpFences([string]$frag) { , [object[]]@($opFences | Where-Object { @($_.Lines | Where-Object { $_.Contains($frag, [StringComparison]::Ordinal) }).Count -gt 0 }) }
    function Find-OpFencesLead([string]$prefix) { , [object[]]@($opFences | Where-Object { @($_.Lines | Where-Object { $_.Trim().StartsWith($prefix, [StringComparison]::Ordinal) }).Count -gt 0 }) }
    function Find-OpLines([string]$frag) { , [int[]]@(for ($i = 0; $i -lt $opSec.Count; $i++) { if ($opSec[$i].Contains($frag, [StringComparison]::Ordinal)) { $i } }) }
    function Get-OpFenceAt([int]$line) { , [object[]]@($opFences | Where-Object { $_.Start -lt $line -and $_.End -gt $line }) }
    function Find-LeadIndex([string[]]$lines, [string]$prefix, [string]$suffix) {
        $ls = Get-Arr $lines
        for ($k = 0; $k -lt $ls.Count; $k++) {
            $t = $ls[$k].Trim()
            if ($t.StartsWith($prefix, [StringComparison]::Ordinal) -and $t.EndsWith($suffix, [StringComparison]::Ordinal)) { return $k }
        }
        -1
    }
    $tokLines = Find-OpLines '$env:VAULT_TOKEN ='

    Invoke-Group 'readme-op-1' {
        # 창 시작 체크리스트는 vault-unseal.md §0 정본을 제목으로 가리킨다(줄 번호는 바뀐다). 옛 가리킴(infra/vault/backend.tf 머리 절차 0 —
        # 2026-10-15 전 꼴: Windows PowerShell 전사 키만 읽는다)은 절 어디에도 없다. 가리킴은 토큰 줄보다 앞이다.
        $problems = [Collections.Generic.List[string]]::new()
        $refAll = Find-OpLines $ReadmeChecklistRef
        $ref = [int[]]@($refAll | Where-Object { $opSec[$_].Contains('docs/runbooks/vault-unseal.md', [StringComparison]::Ordinal) })
        if ($ref.Count -ne 1) { $problems.Add("docs/runbooks/vault-unseal.md $ReadmeChecklistRef 가리킴 줄 $($ref.Count)개(1)") }
        elseif ($tokLines.Count -gt 0 -and $ref[0] -ge $tokLines[0]) { $problems.Add('창 시작 체크리스트 가리킴이 토큰 줄보다 뒤다') }
        if ((Get-LineCount $unsealS0 $UnsealChecklistHeading) -ne 1) { $problems.Add("vault-unseal.md §0에 제목 [$UnsealChecklistHeading]이 정확히 하나가 아니다") }
        foreach ($old in 'infra/vault/backend.tf', '머리 절차 0') {
            $hits = Find-OpLines $old
            if ($hits.Count -gt 0) { $problems.Add("옛 체크리스트 가리킴 [$old] $($hits.Count)줄") }
        }
        New-Case 'readme-op-1' ($problems.Count -eq 0) "README 운영자 절차: 창 시작 체크리스트 = docs/runbooks/vault-unseal.md §0 $ReadmeChecklistRef(토큰 줄보다 앞 · 옛 backend.tf 머리 절차 0 없음) — $($problems -join ' / ')"
    }
    Invoke-Group 'readme-op-2' {
        # root 토큰 줄 = vault-unseal.md §0 절대 규칙 1과 같은 꼴: .TrimEnd("`r", "`n")(PM 붙여넣기의 끝 줄바꿈) · 바로 다음 줄에서 클립보드를
        # 비운다. 두 조각은 vault-unseal.md §0에도 글자 그대로 있어야 한다(같은 꼴이라는 주장의 근거).
        $problems = [Collections.Generic.List[string]]::new()
        if ($tokLines.Count -ne 1) { $problems.Add("토큰 대입 줄(`$env:VAULT_TOKEN =) $($tokLines.Count)개(1)") }
        else {
            $i = $tokLines[0]
            $t = $opSec[$i].Trim()
            if (-not $t.StartsWith($ReadmeTokenCode, [StringComparison]::Ordinal)) { $problems.Add("토큰 줄이 §0 절대 규칙 1 꼴이 아니다: $t") }
            $next = if ($i + 1 -lt $opSec.Count) { $opSec[$i + 1].Trim() } else { '' }
            if (-not $next.StartsWith($ReadmeClipCode, [StringComparison]::Ordinal)) { $problems.Add("토큰 줄 바로 다음 줄이 클립보드 비우기가 아니다: $next") }
            $at = Get-OpFenceAt $i
            if ($at.Count -ne 1) { $problems.Add('토큰 줄이 코드 블록 밖이다') }
        }
        foreach ($need in $ReadmeTokenCode, $ReadmeClipCode) {
            if (-not $unsealS0Text.Contains($need, [StringComparison]::Ordinal)) { $problems.Add("vault-unseal.md §0(절대 규칙 1)에 없음: $need") }
        }
        New-Case 'readme-op-2' ($problems.Count -eq 0) "README 운영자 절차: root 토큰 줄 = vault-unseal.md §0 절대 규칙 1 꼴(.TrimEnd · 다음 줄 클립보드 비우기) — $($problems -join ' / ')"
    }
    Invoke-Group 'readme-op-3' {
        # -flag=value 인자는 따옴표로 감싼다(vault-unseal.md §0 절대 규칙 3 — 따옴표 없는 -out=t099.tfplan은 PowerShell이 가른다). 절의 모든
        # 코드 블록 줄(주석 포함)을 본다. plan 줄은 정확히 하나다.
        $problems = [Collections.Generic.List[string]]::new()
        foreach ($f in $opFences) {
            foreach ($l in $f.Lines) { if ($l -cmatch '(?:^|\s)-[A-Za-z][A-Za-z0-9_-]*=') { $problems.Add("따옴표 없는 -flag=value: $($l.Trim())") } }
        }
        $pl = Find-OpLines $ReadmePlanCmd
        if ($pl.Count -ne 1) { $problems.Add("plan 줄 [$ReadmePlanCmd] $($pl.Count)개(1)") }
        New-Case 'readme-op-3' ($problems.Count -eq 0) "README 운영자 절차: -flag=value 인자는 따옴표로 감싼다(vault-unseal.md §0 절대 규칙 3) — $($problems -join ' / ')"
    }
    Invoke-Group 'readme-op-4' {
        # plan → 검토 → apply(.claude/rules/infra.md): plan 블록과 apply 블록은 다른 블록이고 plan이 앞이다. 그 사이 글(정지점)에 「plan 확인됨」과
        # 운영자가 컨트롤러에 붙일 요약 넷이 목록 항목(줄 머리 '- ') 정확히 넷으로, 차례로 있다: 개수 줄 · 주소 줄 · contact point 가림 줄
        # ($ReadmeHiddenBlockFrags) · 2)의 `alert_email=` 줄(T099 보정 2026-12-16 · 리뷰 r2 — 옛 `addresses` 줄 · `url = (sensitive value)` 줄은
        # plan에 나오지 않아 붙일 수 없었다. 그 항목을 다섯째로 되살리면 FAIL). 2) plan 블록은 plan 줄 뒤에 $ReadmeAlertEmailEcho 줄 하나를 찍는다.
        # 기대 개수 · 주소 = .tf의 자원 인스턴스(첫 plan = 전부 add — Get-TfInstanceAddresses · 주소는 요약 2 항목에서만 읽는다). apply 블록은
        # Read-Host 정지점으로 시작해 } else { 로 끝나는 한 문장(if … else)이다 — 통째로 붙여도 정지점을 건너뛰지 않고, 줄 단위로 들어가면 다음
        # 줄이 답이 되어 중단 쪽으로 간다.
        $problems = [Collections.Generic.List[string]]::new()
        if ($opFx.Unclosed -ge 0) { $problems.Add("닫히지 않은 코드 블록(절 안 줄 $($opFx.Unclosed))") }
        $pf = Find-OpFences $ReadmePlanCmd
        $af = Find-OpFences $ReadmeApplyCmd
        if ($pf.Count -ne 1) { $problems.Add("plan 블록 $($pf.Count)개(1)") }
        if ($af.Count -ne 1) { $problems.Add("apply 블록 $($af.Count)개(1)") }
        if ($pf.Count -eq 1 -and $af.Count -eq 1) {
            $p = $pf[0]
            $a = $af[0]
            if ($p.Start -ge $a.Start) { $problems.Add('plan 블록이 apply 블록과 같은 블록이거나 그 뒤다') }
            else {
                $code = [string[]]@($a.Lines | Where-Object { (Get-CodePart $_).Length -gt 0 })
                $first = if ($code.Count -gt 0) { $code[0].Trim() } else { '' }
                $last = if ($code.Count -gt 0) { $code[-1].Trim() } else { '' }
                $gateOk = $first.StartsWith('if ((Read-Host ''', [StringComparison]::Ordinal) -and $first.Contains('「plan 확인됨」', [StringComparison]::Ordinal) -and
                    $first.EndsWith(") -ceq 'apply') {", [StringComparison]::Ordinal)
                if (-not $gateOk) { $problems.Add("apply 블록 첫 코드 줄이 정지점 [if ((Read-Host '…「plan 확인됨」…') -ceq 'apply') {]이 아니다: $first") }
                if (-not $last.StartsWith('} else {', [StringComparison]::Ordinal)) { $problems.Add("apply 블록 끝 코드 줄이 [} else {]로 시작하지 않는다(정지점 if … else 한 문장): $last") }
                $gap = [string[]]@(if ($a.Start - $p.End -gt 1) { $opSec[($p.End + 1)..($a.Start - 1)] })
                $gapText = $gap -join "`n"
                if (-not $gapText.Contains('「plan 확인됨」', [StringComparison]::Ordinal)) { $problems.Add('정지점 글(plan 블록과 apply 블록 사이)에 없음: 「plan 확인됨」') }
                $want = Get-TfInstanceAddresses $tfAll
                $countLine = '`Plan: ' + $want.Count + ' to add, 0 to change, 0 to destroy.`'
                $bullets = [string[]]@($gap | Where-Object { $_.StartsWith('- ', [StringComparison]::Ordinal) })
                if ($bullets.Count -ne 4) { $problems.Add("정지점 요약 항목(줄 머리 '- ') $($bullets.Count)개(4 — 개수 줄 · 주소 줄 · contact point 가림 줄 · alert_email 줄)") }
                else {
                    if (-not $bullets[0].Contains($countLine, [StringComparison]::Ordinal)) { $problems.Add("요약 1(개수 줄)에 없음: $countLine") }
                    $got = [string[]]@([regex]::Matches($bullets[1], '`([a-z][a-z0-9]*_[a-z0-9_]+\.[a-z0-9_]+(?:\["[^"]+"\])?)`') | ForEach-Object { $_.Groups[1].Value })
                    if (-not (Test-SetEqual $got $want)) { $problems.Add("요약 2(주소 줄) 기대 주소 [$($got -join ', ')] ≠ .tf 자원 인스턴스 [$($want -join ', ')]") }
                    foreach ($need in $ReadmeHiddenBlockFrags) {
                        if (-not $bullets[2].Contains($need, [StringComparison]::Ordinal)) { $problems.Add("요약 3(contact point 가림 줄)에 없음: $need") }
                    }
                    if (-not $bullets[3].Contains('`alert_email=`', [StringComparison]::Ordinal)) { $problems.Add('요약 4(2)의 alert_email 줄)에 없음: `alert_email=`') }
                }
                $planAt = Find-LeadIndex $p.Lines $ReadmePlanCmd ''
                $echoAt = [int[]]@(for ($k = 0; $k -lt $p.Lines.Count; $k++) { if ($p.Lines[$k].Trim().StartsWith($ReadmeAlertEmailEcho, [StringComparison]::Ordinal)) { $k } })
                if ($echoAt.Count -ne 1 -or $planAt -lt 0 -or $echoAt[0] -le $planAt) {
                    $problems.Add("2) plan 블록: plan 줄 뒤에 [$ReadmeAlertEmailEcho…] 줄이 정확히 하나가 아니다(contact point 이메일 주소는 plan에서 가려진다 — 줄 $($echoAt -join ',') · plan 줄 $planAt)")
                }
            }
        }
        New-Case 'readme-op-4' ($problems.Count -eq 0) "README 운영자 절차: plan 블록(+ alert_email 확인 줄) → 정지점(「plan 확인됨」 · 요약 넷 = 개수 줄 · 주소 줄 = .tf · contact point 가림 줄 · alert_email 줄) → apply 블록(Read-Host 정지점 if … else) — $($problems -join ' / ')"
    }
    Invoke-Group 'readme-op-5' {
        # root 토큰을 넣기 전 Vault 신원 확인: vault-unseal.md §0 「도달 경로(유일)」의 seal-status 명령 두 줄 글자 그대로(HTTP 200 · 본문) + 같은
        # 응답의 cluster_name = $VaultClusterName(O-10 · O-8 · W-7 블록과 같은 판정). 신원 블록은 토큰 블록보다 앞의 다른 블록이고 읽기
        # 전용이다(VAULT_TOKEN · tofu 0).
        $problems = [Collections.Generic.List[string]]::new()
        $idf = Find-OpFences $ReadmeSealHttpCmd
        $tf = [object[]]@()
        if ($tokLines.Count -eq 1) { $tf = Get-OpFenceAt $tokLines[0] }
        if ($idf.Count -ne 1) { $problems.Add("신원 확인 블록(seal-status HTTP 코드 줄) $($idf.Count)개(1)") }
        if ($tf.Count -ne 1) { $problems.Add('토큰 줄이 든 코드 블록을 찾지 못했다') }
        if ($idf.Count -eq 1) {
            $b = $idf[0]
            $trim = [string[]]@($b.Lines | ForEach-Object { $_.Trim() })
            if ($tf.Count -eq 1 -and $b.Start -ge $tf[0].Start) { $problems.Add('신원 확인 블록이 토큰 블록과 같은 블록이거나 그 뒤다') }
            if ((Get-LineCount $trim $ReadmeVaultAddr) -ne 1) { $problems.Add("신원 블록에 [$ReadmeVaultAddr] 줄이 정확히 하나가 아니다") }
            if (@($trim | Where-Object { $_.StartsWith($ReadmeSealHttpCmd, [StringComparison]::Ordinal) }).Count -ne 1) { $problems.Add("신원 블록에 [$ReadmeSealHttpCmd]로 시작하는 줄이 정확히 하나가 아니다") }
            if ((Get-LineCount $trim $ReadmeSealJudge) -ne 1) { $problems.Add("신원 블록에 판정 줄 [$ReadmeSealJudge]이 정확히 하나가 아니다") }
            $rw = @($b.Lines | Where-Object { $c = Get-CodePart $_; $c.Contains('VAULT_TOKEN', [StringComparison]::Ordinal) -or $c -cmatch '(?<![\w-])tofu\s' })
            if ($rw.Count -gt 0) { $problems.Add("신원 블록(읽기 전용)에 토큰 · tofu 줄: $($rw -join ' ; ')") }
        }
        foreach ($need in $ReadmeSealHttpCmd, $ReadmeSealBodyCmd) {
            if (-not $unsealS0Text.Contains($need, [StringComparison]::Ordinal)) { $problems.Add("vault-unseal.md §0(도달 경로)에 없음: $need") }
        }
        if (-not $unseal.Contains($VaultClusterName, [StringComparison]::Ordinal)) { $problems.Add("vault-unseal.md에 없음: $VaultClusterName") }
        New-Case 'readme-op-5' ($problems.Count -eq 0) "README 운영자 절차: root 토큰 전 Vault 신원 확인(seal-status 200 · cluster_name $VaultClusterName — vault-unseal.md §0 명령 그대로) — $($problems -join ' / ')"
    }
    Invoke-Group 'readme-op-6' {
        # plan 파일 t099.tfplan은 Vault data 소스 결과(Discord webhook URL)를 평문으로 담는다 → 고지 문장 한 줄 · 모든 갈래 삭제(2) plan 앞의 이전
        # 파일 · 2) plan 오류 · 3) finally = apply 성공 · 오류 · Ctrl+C · 3) else = 정지점 중단 · 5) 창 종료) · 5)의 Test-Path … False ·
        # 코드 줄에 tofu show · -json 0(plan 파일을 열지 않는다). 5)는 절의 마지막 코드 블록이다.
        $problems = [Collections.Generic.List[string]]::new()
        $noteFrags = [string[]]@('`t099.tfplan`', 'Discord webhook URL', '평문', '`tofu show`', 'JSON', '어느 갈래든')
        $notes = @($opSec | Where-Object { $l = $_; @($noteFrags | Where-Object { -not $l.Contains($_, [StringComparison]::Ordinal) }).Count -eq 0 })
        if ($notes.Count -ne 1) { $problems.Add("plan 파일 고지 문장(조각 $($noteFrags -join ' · ')이 모두 든 줄) $($notes.Count)개(1)") }
        $pf = Find-OpFences $ReadmePlanCmd
        $af = Find-OpFences $ReadmeApplyCmd
        $ef = Find-OpFencesLead $ReadmePlanFileTest
        if ($pf.Count -eq 1) {
            $planAt = Find-LeadIndex $pf[0].Lines $ReadmePlanCmd ''
            $preAt = Find-LeadIndex $pf[0].Lines $ReadmePlanFileRm ''
            if ($preAt -lt 0 -or $preAt -ge $planAt) { $problems.Add('2) plan 블록: plan 줄 앞에 이전 plan 파일 삭제 줄이 없다') }
            $onErr = @($pf[0].Lines | Where-Object { $_.Contains('-ne 0', [StringComparison]::Ordinal) -and $_.Contains($ReadmePlanFileRm, [StringComparison]::Ordinal) })
            if ($onErr.Count -ne 1) { $problems.Add('2) plan 블록: plan 오류(exit ≠ 0) 때 plan 파일을 지우는 줄이 정확히 하나가 아니다') }
        }
        else { $problems.Add("plan 블록 $($pf.Count)개(1)") }
        if ($af.Count -eq 1) {
            $fin = @($af[0].Lines | Where-Object { $_.Trim().StartsWith('finally {', [StringComparison]::Ordinal) -and $_.Contains($ReadmePlanFileRm, [StringComparison]::Ordinal) })
            if ($fin.Count -ne 1) { $problems.Add('3) apply 블록: finally에서 plan 파일을 지우지 않는다(apply 성공 · 오류 · Ctrl+C)') }
            $els = @($af[0].Lines | Where-Object { $_.Trim().StartsWith('} else {', [StringComparison]::Ordinal) -and $_.Contains($ReadmePlanFileRm, [StringComparison]::Ordinal) })
            if ($els.Count -ne 1) { $problems.Add('3) apply 블록: 정지점 중단(else)에서 plan 파일을 지우지 않는다') }
        }
        else { $problems.Add("apply 블록 $($af.Count)개(1)") }
        if ($ef.Count -eq 1) {
            $e = $ef[0]
            $rmAt = Find-LeadIndex $e.Lines $ReadmePlanFileRm ''
            $tpAt = Find-LeadIndex $e.Lines $ReadmePlanFileTest '# False'
            if ($rmAt -lt 0 -or $tpAt -lt 0 -or $rmAt -ge $tpAt) { $problems.Add("5) 창 종료 블록: [$ReadmePlanFileRm] 뒤에 [$ReadmePlanFileTest … # False] 줄이 있어야 한다") }
            # 컨트롤러 보정 2026-12-16(검사 low): 5)의 삭제 · Test-Path는 저장소 루트 기준 상대 경로라, 창 위치가 다르면 삭제는 조용히 건너뛰고
            #   Test-Path는 그래도 False를 찍는다(webhook 평문 plan 파일이 남아도 종료 확인이 통과한 것처럼 보인다) → 삭제 줄 앞에 저장소 루트 확인 줄.
            $rootLead = '"저장소 루트=$(Test-Path infra/grafana/alert-rules.json)'
            $rootAt = Find-LeadIndex $e.Lines $rootLead ''
            if ($rootAt -lt 0 -or ($rmAt -ge 0 -and $rootAt -ge $rmAt)) { $problems.Add("5) 창 종료 블록: 삭제 줄 앞에 저장소 루트 확인 줄([$rootLead …])이 있어야 한다") }
            if (@($opFences | Where-Object { $_.Start -gt $e.Start }).Count -gt 0) { $problems.Add('5) 창 종료 블록이 절의 마지막 코드 블록이 아니다') }
            if ($af.Count -eq 1 -and $e.Start -le $af[0].Start) { $problems.Add('5) 창 종료 블록이 apply 블록보다 앞이다') }
        }
        else { $problems.Add("창 종료 블록(줄 머리 [$ReadmePlanFileTest]) $($ef.Count)개(1)") }
        foreach ($f in $opFences) {
            foreach ($l in $f.Lines) {
                $c = Get-CodePart $l
                if ($c -cmatch '(?<![\w-])tofu\s' -and ($c -cmatch '\sshow(\s|$)' -or $c.Contains('-json', [StringComparison]::Ordinal))) { $problems.Add("plan 파일을 여는 tofu 줄(show · -json): $c") }
            }
        }
        New-Case 'readme-op-6' ($problems.Count -eq 0) "README 운영자 절차: plan 파일(webhook 평문) 고지 · 모든 갈래 삭제 · 창 종료 Test-Path False · tofu show 0 — $($problems -join ' / ')"
    }
    Invoke-Group 'readme-op-7' {
        # apply 뒤 확인 plan: -out 없이(파일 0) 다시 plan → 'No changes.'여야 하고, 차이는 보고만 한다(다시 apply하지 않는다).
        $problems = [Collections.Generic.List[string]]::new()
        $vf = Find-OpFences $ReadmeVerifyCmd
        $af = Find-OpFences $ReadmeApplyCmd
        if ($vf.Count -ne 1) { $problems.Add("확인 plan 블록 [$ReadmeVerifyCmd] $($vf.Count)개(1)") }
        elseif ($af.Count -ne 1 -or $vf[0].Start -le $af[0].Start) { $problems.Add('확인 plan 블록이 apply 블록 뒤의 다른 블록이 아니다') }
        else {
            $bad = @($vf[0].Lines | Where-Object { $c = Get-CodePart $_; $c.Contains('-out=', [StringComparison]::Ordinal) -or $c.Contains(' apply', [StringComparison]::Ordinal) })
            if ($bad.Count -gt 0) { $problems.Add("확인 plan 블록에 -out · apply: $($bad -join ' ; ')") }
            $after = [string[]]@(if ($vf[0].End + 1 -lt $opSec.Count) { $opSec[($vf[0].End + 1)..($opSec.Count - 1)] })
            $verdict = @($after | Where-Object { $_.Contains('`No changes.`', [StringComparison]::Ordinal) -and $_.Contains('다시 apply하지 않는다', [StringComparison]::Ordinal) })
            if ($verdict.Count -ne 1) { $problems.Add("확인 plan 블록 뒤 판정 문장(``No changes.`` · 다시 apply하지 않는다) $($verdict.Count)개(1)") }
        }
        New-Case 'readme-op-7' ($problems.Count -eq 0) "README 운영자 절차: apply 뒤 확인 plan(-out 없이) = No changes. · 차이는 보고만(다시 apply하지 않는다) — $($problems -join ' / ')"
    }
    Invoke-Group 'readme-op-8' {
        # 첫 apply 전 알림 정책 사전 확인(읽기 전용 · UI): grafana_notification_policy가 조직의 정책 트리 전체를 대체하므로 기본 정책 · 기본
        # contact point · mute timing 0 말고 다른 것이 있으면 멈춘다. UI 경로는 저장소에 정본이 없어 VD 표지를 단다. 위치 = 신원 확인 블록 앞.
        $problems = [Collections.Generic.List[string]]::new()
        $idf = Find-OpFences $ReadmeSealHttpCmd
        $end = if ($idf.Count -ge 1) { $idf[0].Start } else { $opSec.Count }
        $preText = if ($end -gt 0) { ($opSec[0..($end - 1)]) -join "`n" } else { '' }
        foreach ($need in '알림 정책 사전 확인', '첫 apply 전', '`/alerting/routes`', '`/alerting/notifications`', '공식 문서 기준 — 실제 화면 확인(VD)', '하나라도 있으면 멈추고') {
            if (-not $preText.Contains($need, [StringComparison]::Ordinal)) { $problems.Add("신원 확인 블록 앞(첫 apply 전 확인)에 없음: $need") }
        }
        New-Case 'readme-op-8' ($problems.Count -eq 0) "README 운영자 절차: 첫 apply 전 알림 정책 UI 사전 확인(기본 정책 · 기본 contact point · mute timing 0 — 다르면 멈춤 · VD 표지) — $($problems -join ' / ')"
    }

    # --- 대시보드 ---
    Invoke-Group 'dash-files' {
        $files = [string[]]@($stack.Keys | Where-Object { $_ -cmatch '^dashboards/' })
        $want = [string[]]@($ExpectedDashboards | ForEach-Object { "dashboards/$_.json" })
        New-Case 'dash-files' (Test-SetEqual $files $want) "dashboards/는 정확히 JSON 3개(실제: $($files -join ', '))"
    }
    foreach ($dn in $ExpectedDashboards) {
        Invoke-Group "dash-$dn" {
            $key = "dashboards/$dn.json"
            $problems = [Collections.Generic.List[string]]::new()
            $doc = $null
            if (-not $stack.ContainsKey($key)) { $problems.Add('파일 없음') }
            else { try { $doc = ConvertFrom-JsonText $stack[$key] } catch { $problems.Add("JSON 파싱 실패: $($_.Exception.Message)") } }
            if ($doc) {
                $names = [string[]]@($doc.PSObject.Properties.Name)
                if (-not (Test-Same ([string]$doc.uid) "jt-$dn")) { $problems.Add("uid = $($doc.uid)") }
                if ([string]::IsNullOrWhiteSpace([string]$doc.title)) { $problems.Add('title 없음') }
                if ($names -ccontains 'id' -and $null -ne $doc.id) { $problems.Add('id는 없거나 null이어야 한다') }
                if ($doc.schemaVersion -isnot [long] -and $doc.schemaVersion -isnot [int]) { $problems.Add('schemaVersion 없음') }
                $vars = @($doc.templating.list | Where-Object { (Test-Same ([string]$_.name) 'datasource') -and (Test-Same ([string]$_.type) 'datasource') -and (Test-Same ([string]$_.query) 'prometheus') })
                if ($vars.Count -ne 1) { $problems.Add('datasource 템플릿 변수(type datasource · query prometheus) 1개가 아니다') }
                $panels = @($doc.panels)
                $queryPanels = @($panels | Where-Object { -not (Test-Same ([string]$_.type) 'text') -and -not (Test-Same ([string]$_.type) 'row') })
                if ($queryPanels.Count -lt 3) { $problems.Add("질의 패널 $($queryPanels.Count)개(3 이상)") }
                $ids = @($panels | ForEach-Object { $_.id })
                if (@($ids | Select-Object -Unique).Count -ne $ids.Count) { $problems.Add('패널 id 중복') }
                foreach ($pn in $queryPanels) {
                    if (-not ((Test-Same ([string]$pn.datasource.type) 'prometheus') -and (Test-Same ([string]$pn.datasource.uid) '${datasource}'))) { $problems.Add("패널 [$($pn.title)] datasource가 `${datasource} 변수가 아니다") }
                    $targets = @($pn.targets)
                    if ($targets.Count -eq 0) { $problems.Add("패널 [$($pn.title)] targets 없음") }
                    foreach ($t in $targets) {
                        if ([string]::IsNullOrWhiteSpace([string]$t.expr)) { $problems.Add("패널 [$($pn.title)] 빈 expr") }
                        if ($null -ne $t.datasource -and -not (Test-Same ([string]$t.datasource.uid) '${datasource}')) { $problems.Add("패널 [$($pn.title)] target datasource 고정 uid") }
                    }
                }
                $exprs = (@($queryPanels | ForEach-Object { @($_.targets) | ForEach-Object { [string]$_.expr } }) -join "`n")
                foreach ($need in $DashboardRequired[$dn]) { if (-not $exprs.Contains($need, [StringComparison]::Ordinal)) { $problems.Add("필수 지표 없음: $need") } }
                foreach ($ban in $DashboardForbidden) { if ($stack[$key].Contains($ban, [StringComparison]::Ordinal)) { $problems.Add("금지(SP-2) 지표: $ban") } }
                if (Test-Same $dn 'node-ram-budget') {
                    foreach ($node in $NodeBudgetSteps.Keys) {
                        $p = @($queryPanels | Where-Object { @($_.targets | Where-Object { ([string]$_.expr).Contains("nodename=`"$node`"", [StringComparison]::Ordinal) }).Count -gt 0 -and (Test-Same ([string]$_.type) 'stat') })
                        $steps = [long[]]@(if ($p.Count -eq 1) { @($p[0].fieldConfig.defaults.thresholds.steps) | Where-Object { $null -ne $_.value } | ForEach-Object { [long]$_.value } })
                        if (-not [Linq.Enumerable]::SequenceEqual[long]($steps, $NodeBudgetSteps[$node])) { $problems.Add("$node 예산 stat 패널 임계가 [$($NodeBudgetSteps[$node] -join ', ')]가 아니다(실제 [$($steps -join ', ')])") }
                    }
                }
            }
            New-Case "dash-$dn" ($problems.Count -eq 0) ($problems -join ' / ')
        }
    }
    Invoke-Group 'dash-tf' {
        $d = Get-Tf 'dashboards.tf'
        $all = Get-Blocks $tfAll '^resource "grafana_dashboard" '
        $b = Get-OnlyBlock $d '^resource "grafana_dashboard" "platform" \{$'
        $f = Get-OnlyBlock $d '^resource "grafana_folder" "platform" \{$'
        $ok = $all.Count -eq 1 -and $null -ne $b -and (Test-HasLine $b 'for_each = toset(local.dashboard_names)') -and
            (Test-HasLine $b 'folder = grafana_folder.platform.uid') -and
            (Test-HasLine $b 'config_json = file("${path.module}/dashboards/${each.key}.json")') -and
            (Get-LineCount $d 'dashboard_names = ["node-ram-budget", "pod-error-rate", "outbox-kafka"]') -eq 1 -and
            $null -ne $f -and (Test-HasLine $f 'uid = "jt-platform"') -and (Get-Blocks $tfAll '^resource "grafana_folder" ').Count -eq 1
        New-Case 'dash-tf' $ok 'grafana_dashboard 하나가 dashboard_names 3개를 for_each로 dashboards/<이름>.json에서 읽어 폴더 jt-platform에 둔다'
    }
}

# ---- 회귀(검사가 공허하지 않음) -----------------------------------------------------------------------------------

$fakeWebhook = 'https://discord' + '.com/api/webhooks/0/t099-synthetic'
$fakeSaToken = 'gl' + 'sa_' + 't099_synthetic_placeholder'
$Regressions = @(
    @{ Id = 'reg-rule-name'; File = 'alert-rules.json'; Find = '"name": "NodeMemoryHigh"'; Replace = '"name": "NodeMemHigh"'; Expect = @('rules-names') }
    @{ Id = 'reg-rule-extra-key'; File = 'alert-rules.json'; Find = '"name": "UpgradeJobFailed"'; Replace = '"name": "UpgradeJobFailed", "x": "y"'; Expect = @('rules-keys') }
    @{ Id = 'reg-runbook-slug'; File = 'alert-rules.json'; Find = 'incident-response.md#node-memory-high"'; Replace = 'incident-response.md#nodememoryhigh"'; Expect = @('rules-runbook') }
    @{ Id = 'reg-absent-for'; File = 'alert-rules.json'; Find = '"for": "30m"'; Replace = '"for": "15m"'; Expect = @('absent-1', 'pin-MetricsAbsent') }
    @{ Id = 'reg-absent-drop'; File = 'alert-rules.json'; Find = ' or label_replace(absent(argocd_app_info), \"absent_metric\", \"argocd_app_info\", \"\", \"\")'; Replace = ''; Expect = @('absent-1', 'pin-MetricsAbsent') }
    @{ Id = 'reg-syntax'; File = 'alert-rules.json'; Find = '"expr": "vault_core_unsealed == 0"'; Replace = '"expr": "(vault_core_unsealed == 0"'; Expect = @('rules-syntax') }
    @{ Id = 'reg-threshold'; File = 'alert-rules.json'; Find = '> 9.5*2^30'; Replace = '> 9*2^30'; Expect = @('pin-NodeMemoryHigh') }
    @{ Id = 'reg-for'; File = 'alert-rules.json'; Find = '"for": "5m"'; Replace = '"for": "0s"'; Expect = @('pin-VaultSealed') }
    @{ Id = 'reg-plan-row'; File = '<plan>'; Find = '`vault_core_unsealed == 0` 5m'; Replace = '`vault_core_unsealed == 0` 10m'; Expect = @('pin-VaultSealed') }
    @{ Id = 'reg-mute-end'; File = 'alerting.tf'; Find = '"05:00"'; Replace = '"06:00"'; Expect = @('mute-1') }
    @{ Id = 'reg-mute-tz'; File = 'alerting.tf'; Find = '"Asia/Seoul"'; Replace = '"UTC"'; Expect = @('mute-1') }
    @{ Id = 'reg-mute-unbound'; File = 'alerting.tf'; Find = 'mute_timings'; Replace = 'active_timings'; Expect = @('policy-1') }
    @{ Id = 'reg-webhook-literal'; File = 'alerting.tf'; Find = 'data.vault_kv_secret_v2.alerting.data["discord_webhook_url"]'; Replace = "`"$fakeWebhook`""; Expect = @('secrets-1', 'contact-1') }
    @{ Id = 'reg-token-literal'; File = 'providers.tf'; Find = 'ephemeral.vault_kv_secret_v2.grafana_iac.data["token"]'; Replace = "`"$fakeSaToken`""; Expect = @('secrets-1', 'prov-3') }
    @{ Id = 'reg-token-in-state'; File = 'providers.tf'; Find = 'ephemeral "vault_kv_secret_v2" "grafana_iac"'; Replace = 'data "vault_kv_secret_v2" "grafana_iac"'; Expect = @('prov-4') }
    @{ Id = 'reg-provider-pin'; File = 'versions.tf'; Find = '"~> 4.45.0"'; Replace = '"~> 4.44.0"'; Expect = @('prov-1') }
    @{ Id = 'reg-email-default'; File = 'variables.tf'; Find = 'variable "alert_email" {'; Replace = "variable `"alert_email`" {`n  default = `"ops@example.com`""; Expect = @('vars-1') }
    @{ Id = 'reg-dash-json'; File = 'dashboards/outbox-kafka.json'; Find = '"panels"'; Replace = '"panels" ::'; Expect = @('dash-outbox-kafka') }
    @{ Id = 'reg-dash-lag'; File = 'dashboards/outbox-kafka.json'; Find = 'sum(kafka_server_replicamanager_underreplicatedpartitions)'; Replace = 'sum(kafka_consumergroup_lag)'; Expect = @('dash-outbox-kafka') }
    @{ Id = 'reg-nodata'; File = 'alerting.tf'; Find = '= "OK"'; Replace = '= "Alerting"'; Expect = @('tf-rule') }
    @{ Id = 'reg-lock-constraint'; File = '.terraform.lock.hcl'; Find = 'constraints = "~> 4.45.0"'; Replace = 'constraints = "~> 4.44.0"'; Expect = @('prov-2') }
    @{ Id = 'reg-iac-path'; File = 'providers.tf'; Find = '"platform/grafana-cloud/iac"'; Replace = '"platform/grafana/iac"'; Expect = @('prov-4') }
    @{ Id = 'reg-matcher'; File = 'alerting.tf'; Find = 'value = "platform"'; Replace = 'value = "ops"'; Expect = @('policy-1') }
    @{ Id = 'reg-extra-integration'; File = 'alerting.tf'; Find = '  discord {'; Replace = "  slack {`n    url = `"x`"`n  }`n`n  discord {"; Expect = @('contact-1') }
    @{ Id = 'reg-dash-ds'; File = 'dashboards/node-ram-budget.json'; Find = '"datasource": { "type": "prometheus", "uid": "${datasource}" },'; Replace = '"datasource": { "type": "prometheus", "uid": "t099-fixed-uid" },'; Expect = @('dash-node-ram-budget') }
    @{ Id = 'reg-budget-step'; File = 'dashboards/node-ram-budget.json'; Find = '10200547328'; Replace = '10737418240'; Expect = @('dash-node-ram-budget') }
    @{ Id = 'reg-dash-list'; File = 'dashboards.tf'; Find = ', "outbox-kafka"]'; Replace = ']'; Expect = @('dash-tf') }
    @{ Id = 'reg-tfvars-file'; File = 'secrets.auto.tfvars'; NewFile = $true; Find = '';Replace = 'alert_email = "ops@example.com"'; Expect = @('files-forbidden') }
    @{ Id = 'reg-heredoc'; File = 'variables.tf'; Find = 'description = "contact point'; Replace = "description = <<-EOT`n    contact point`n  EOT`n  # 「"; Expect = @('hcl-1') }
    # T099 고침 회차(2026-12-11 · 리뷰 F1–F6)
    @{ Id = 'reg-vault-deny-drop'; File = '<vault-policies>'; Find = 'path "kv/metadata/platform/grafana-cloud/*" { capabilities = ["deny"] }'; Replace = ''; Expect = @('vault-deny-1') }
    @{ Id = 'reg-vault-alloy-path'; File = '<vault-policies>'; Find = 'path "kv/data/platform/grafana-cloud/*" { capabilities = ["deny"] }'; Replace = "path `"kv/data/platform/grafana-cloud/*`" { capabilities = [`"deny`"] }`n      path `"kv/data/platform/grafana-cloud`" { capabilities = [`"deny`"] }"; Expect = @('vault-deny-1') }
    @{ Id = 'reg-readme-deny-order'; File = 'README.md'; Find = '`vault policy read eso-platform`'; Replace = '`vault policy list`'; Expect = @('readme-pre-1') }
    @{ Id = 'reg-readme-main'; File = 'README.md'; Find = 'git cat-file -e origin/main:docs/runbooks/incident-response.md'; Replace = 'git cat-file -e origin/dev:docs/runbooks/incident-response.md'; Expect = @('readme-pre-2') }
    @{ Id = 'reg-runbook-base'; File = 'variables.tf'; Find = '/joshuatech_ver2/blob/main/"'; Replace = '/joshuatech_ver2/blob/dev/"'; Expect = @('vars-2', 'runbook-url-abs') }
    @{ Id = 'reg-runbook-slug-abs'; File = 'alert-rules.json'; Find = 'incident-response.md#vault-sealed"'; Replace = 'incident-response.md#vaultsealed"'; Expect = @('rules-runbook', 'runbook-url-abs', 'runbook-anchors') }
    @{ Id = 'reg-anchor-missing'; File = '<incident-doc>'; Find = '#### vault-sealed'; Replace = '#### vault-sealed-old'; Expect = @('runbook-anchors') }
    @{ Id = 'reg-kebab-drift'; File = '<runbooks-test>'; Find = "'(?<=[A-Z])(?=[A-Z][a-z])', '-')"; Replace = "'(?<=[A-Z])(?=[A-Z][a-z0-9])', '-')"; Expect = @('kebab-parity') }
    @{ Id = 'reg-dash-eso'; File = 'dashboards/pod-error-rate.json'; Find = 'externalsecret_status_condition{condition=\"Ready\",status=\"False\"}'; Replace = 'externalsecret_status_condition{condition=\"Ready\"}'; Expect = @('dash-pod-error-rate') }
    @{ Id = 'reg-readme-live'; File = 'README.md'; Find = 'count by (nodename)'; Replace = 'count by (instance)'; Expect = @('readme-live-1') }
    @{ Id = 'reg-stat-join'; File = 'dashboards/node-ram-budget.json'; Find = 'node_uname_info{nodename=\"joshtech-api\"}",'; Replace = 'node_uname_info{nodename=\"joshtech-api\", job=\"x\"}",'; Expect = @('readme-live-1') }
    # T099 고침 2회차(2026-12-11 · fix-r2 N5): 판정 = 슬러그 집합 · 읽기 전용 · apply 블록과 분리
    @{ Id = 'reg-readme-slugset'; File = 'README.md'; Find = '.Count -ne 1 })'; Replace = '.Count -lt 1 })'; Expect = @('readme-pre-2') }
    @{ Id = 'reg-readme-count-only'; File = 'README.md'; Find = '$doc = @(git show origin/main:docs/runbooks/incident-response.md | ForEach-Object { $_.TrimEnd() })'; Replace = '(git show origin/main:docs/runbooks/incident-response.md | Select-String -CaseSensitive ''^#### [a-z0-9-]+$'').Count   # 기대 13'; Expect = @('readme-pre-2') }
    @{ Id = 'reg-readme-judge-merged'; File = 'README.md'; Find = ('(기대 빈 목록)"' + "`n" + '```' + "`n`n" + '```powershell'); Replace = '(기대 빈 목록)"'; Expect = @('readme-pre-2') }
    @{ Id = 'reg-readme-judge-write'; File = 'README.md'; Find = 'git fetch origin main'; Replace = "git fetch origin main`ntofu -chdir=infra/grafana init -input=false"; Expect = @('readme-pre-2') }
    # T099 보정 2026-12-24(사용자 결정 UD-1 = A): 옛 관문 문장 · 결정 표지 없음 · 판정 블록을 다시 첫 apply 관문으로 되돌리면 FAIL
    @{ Id = 'reg-readme-ud1-old'; File = 'README.md'; Find = $ReadmeLinkRule; Replace = $ReadmeLinkRuleOld; Expect = @('readme-pre-2') }
    @{ Id = 'reg-readme-ud1-marker'; File = 'README.md'; Find = ('런북 링크 확인' + $ReadmeUd1Marker); Replace = '런북 링크 확인(T099 보정)'; Expect = @('readme-pre-2') }
    @{ Id = 'reg-readme-judge-gate'; File = 'README.md'; Find = '# 링크 확인(읽기 전용 · 정보용 — PR #2 병합 뒤'; Replace = '# 판정(읽기 전용 — 첫 apply 전): 출력 두 줄이 모두 기대값일 때만 아래 1)로 간다('; Expect = @('readme-pre-2') }
    # T099 보정 2026-12-16(readme-op-1..8): 운영자 절차의 결함을 되살리면 해당 사례가 FAIL한다 · <vault-unseal> 변이 = 정본 §0과 어긋남
    @{ Id = 'reg-readme-op-checklist'; File = 'README.md'; Find = 'docs/runbooks/vault-unseal.md §0 「창 시작 체크리스트(창 B·C·D 첫 줄)」'; Replace = 'infra/vault/backend.tf 머리 절차 0'; Expect = @('readme-op-1') }
    @{ Id = 'reg-unseal-checklist-heading'; File = '<vault-unseal>'; Find = $UnsealChecklistHeading; Replace = '### 창 시작 체크리스트'; Expect = @('readme-op-1') }
    @{ Id = 'reg-readme-op-trimend'; File = 'README.md'; Find = '-AsPlainText).TrimEnd("`r", "`n")   # PM에서'; Replace = '-AsPlainText)   # PM에서'; Expect = @('readme-op-2') }
    @{ Id = 'reg-readme-op-clip'; File = 'README.md'; Find = ("`n" + $ReadmeClipCode); Replace = "`n# 클립보드 비우기 생략"; Expect = @('readme-op-2') }
    @{ Id = 'reg-unseal-token-form'; File = '<vault-unseal>'; Find = $ReadmeTokenCode; Replace = '$env:VAULT_TOKEN = (Read-Host -AsSecureString ''VAULT_TOKEN'' | ConvertFrom-SecureString -AsPlainText)'; Expect = @('readme-op-2') }
    @{ Id = 'reg-readme-op-quote-out'; File = 'README.md'; Find = 'plan "-out=t099.tfplan"'; Replace = 'plan -out=t099.tfplan'; Expect = @('readme-op-3') }
    @{ Id = 'reg-readme-op-quote-chdir'; File = 'README.md'; Find = 'tofu "-chdir=infra/grafana" init'; Replace = 'tofu -chdir=infra/grafana init'; Expect = @('readme-op-3') }
    @{ Id = 'reg-readme-op-merged'; File = 'README.md'; Find = '; $planRc = $LASTEXITCODE'; Replace = ('; $planRc = $LASTEXITCODE' + "`n" + $ReadmeApplyCmd); Expect = @('readme-op-4') }
    @{ Id = 'reg-readme-op-gate'; File = 'README.md'; Find = ") -ceq 'apply') {"; Replace = ") -ne 'q') {"; Expect = @('readme-op-4') }
    @{ Id = 'reg-readme-op-addr'; File = 'README.md'; Find = ' · `grafana_mute_timing.upgrade_window`'; Replace = ''; Expect = @('readme-op-4') }
    @{ Id = 'reg-readme-op-tf-addr'; File = 'dashboards.tf'; Find = ', "outbox-kafka"]'; Replace = ', "outbox-kafka", "t099-extra"]'; Expect = @('readme-op-4') }
    @{ Id = 'reg-readme-op-cluster'; File = 'README.md'; Find = "(기대 $VaultClusterName)"; Replace = '(기대 아무 Vault)'; Expect = @('readme-op-5') }
    @{ Id = 'reg-readme-op-identity-token'; File = 'README.md'; Find = $ReadmeVaultAddr; Replace = ($ReadmeVaultAddr + "`n" + '$env:VAULT_TOKEN = $null'); Expect = @('readme-op-5') }
    @{ Id = 'reg-unseal-seal-cmd'; File = '<vault-unseal>'; Find = $ReadmeSealHttpCmd; Replace = 'curl.exe -s http://127.0.0.1:18200/v1/sys/health'; Expect = @('readme-op-5') }
    @{ Id = 'reg-readme-op-finally'; File = 'README.md'; Find = ('finally { ' + $ReadmePlanFileRm + ';'); Replace = 'finally {'; Expect = @('readme-op-6') }
    @{ Id = 'reg-readme-op-plan-error'; File = 'README.md'; Find = ('if ($planRc -ne 0) { ' + $ReadmePlanFileRm + ' }'); Replace = 'if ($planRc -ne 0) { ''plan 실패'' }'; Expect = @('readme-op-6') }
    @{ Id = 'reg-readme-op-endcheck'; File = 'README.md'; Find = ($ReadmePlanFileTest + '   # False'); Replace = '# (끝 확인 생략)'; Expect = @('readme-op-6') }
    @{ Id = 'reg-readme-op-show'; File = 'README.md'; Find = $ReadmeVerifyCmd; Replace = 'tofu "-chdir=infra/grafana" show t099.tfplan'; Expect = @('readme-op-6', 'readme-op-7') }
    @{ Id = 'reg-readme-op-notice'; File = 'README.md'; Find = '암호화되지 않은 채(평문)'; Replace = '암호화되지 않은 채'; Expect = @('readme-op-6') }
    @{ Id = 'reg-readme-op-reapply'; File = 'README.md'; Find = '다시 apply하지 않는다'; Replace = '다시 apply한다'; Expect = @('readme-op-7') }
    @{ Id = 'reg-readme-op-policy-vd'; File = 'README.md'; Find = '공식 문서 기준 — 실제 화면 확인(VD)'; Replace = '공식 문서 기준'; Expect = @('readme-op-8') }
    # T099 보정 2026-12-16 r2(리뷰: contact point `email` · `discord`는 plan에서 블록째 가려진다 — 옛 요약 3 · 4는 plan에 없는 줄을 붙이라 했다)
    @{ Id = 'reg-readme-op-hidden-old'; File = 'README.md'; Find = ("`n" + '- contact point 가림 줄'); Replace = ("`n" + '- contact point `email` 블록의 `addresses` 줄(목록이 여러 줄이면 `]`까지) — `TF_VAR_alert_email`로 넣은 주소 하나다.' + "`n" + '- contact point 가림 줄'); Expect = @('readme-op-4') }
    @{ Id = 'reg-readme-op-hidden-comment'; File = 'README.md'; Find = '`# so its contents will not be displayed.`'; Replace = '`url = (sensitive value)`'; Expect = @('readme-op-4') }
    @{ Id = 'reg-readme-op-hidden-vd'; File = 'README.md'; Find = '스크래치 실측(tofu 1.12.6 · grafana 4.45.2) — 실제 plan 확인(VD)'; Replace = '스크래치 실측(tofu 1.12.6 · grafana 4.45.2)'; Expect = @('readme-op-4') }
    @{ Id = 'reg-readme-op-email-echo'; File = 'README.md'; Find = ("`n" + $ReadmeAlertEmailEcho); Replace = ("`n" + '# ' + $ReadmeAlertEmailEcho); Expect = @('readme-op-4') }
    @{ Id = 'reg-readme-op-email-bullet'; File = 'README.md'; Find = ("`n" + '- `alert_email=` 줄'); Replace = ("`n" + '- 이메일 확인 줄'); Expect = @('readme-op-4') }
    # T099 보정 2026-12-16(readme-pre-3 · readme-test-1): 값 쓰기 = T099 블록 쌍 · 「apply 조건」 · 운영자 절차 선행 줄 · 첫 apply 뒤 시험 알림 절
    @{ Id = 'reg-readme-seed-dir'; File = 'README.md'; Find = '`specs/003-platform-foundation/design/t099-blocks/`'; Replace = '`specs/003-platform-foundation/design/t098-blocks/`'; Expect = @('readme-pre-3') }
    @{ Id = 'reg-readme-seed-apply'; File = 'README.md'; Find = '「apply 조건」(W'; Replace = '「머지 조건」(W'; Expect = @('readme-pre-3') }
    @{ Id = 'reg-readme-seed-op'; File = 'README.md'; Find = '의 「apply 조건」을 채운 뒤에만 1)로 간다'; Replace = '의 조건을 채운 뒤에만 1)로 간다'; Expect = @('readme-pre-3') }
    @{ Id = 'reg-readme-test-vd'; File = 'README.md'; Find = '시험 알림 화면 경로는 공식 문서 기준 — 실제 화면 확인(VD)'; Replace = '시험 알림 화면 경로는 공식 문서 기준'; Expect = @('readme-test-1') }
    @{ Id = 'reg-readme-test-both'; File = 'README.md'; Find = '이메일 1번 · Discord 1번'; Replace = '이메일 1번'; Expect = @('readme-test-1') }
    @{ Id = 'reg-readme-test-reapply'; File = 'README.md'; Find = '도착하지 않으면 다시 apply하지 않는다'; Replace = '도착하지 않으면 다시 apply한다'; Expect = @('readme-test-1') }
    # T096 회차 2 보정 2026-12-23(DJ-T096-1 · prom-9): 편차를 되돌리거나 · plan 칸을 바꾸거나 · README 기록을 지우거나 · 요약 라벨을 옛 이름으로 두면 FAIL
    @{ Id = 'reg-cnpg-expr-incore'; File = 'alert-rules.json'; Find = '"expr": "time() - barman_cloud_cloudnative_pg_io_last_available_backup_timestamp > 26*3600"'; Replace = '"expr": "time() - cnpg_collector_last_available_backup_timestamp > 26*3600"'; Expect = @('pin-CnpgBackupStale', 'dev-cnpg-1') }
    @{ Id = 'reg-absent-cnpg-incore'; File = 'alert-rules.json'; Find = 'label_replace(absent(barman_cloud_cloudnative_pg_io_last_available_backup_timestamp), \"absent_metric\", \"barman_cloud_cloudnative_pg_io_last_available_backup_timestamp\"'; Replace = 'label_replace(absent(cnpg_collector_last_available_backup_timestamp), \"absent_metric\", \"cnpg_collector_last_available_backup_timestamp\"'; Expect = @('absent-1', 'pin-MetricsAbsent', 'dev-cnpg-1') }
    @{ Id = 'reg-absent-cnpg-label'; File = 'alert-rules.json'; Find = '\"absent_metric\", \"barman_cloud_cloudnative_pg_io_last_available_backup_timestamp\"'; Replace = '\"absent_metric\", \"cnpg_collector_last_available_backup_timestamp\"'; Expect = @('absent-1', 'pin-MetricsAbsent', 'dev-cnpg-1') }
    @{ Id = 'reg-deviation-leak'; File = 'alert-rules.json'; Find = '"expr": "outbox_oldest_pending_seconds > 60"'; Replace = '"expr": "outbox_oldest_pending_seconds > 60 unless on() barman_cloud_cloudnative_pg_io_last_available_backup_timestamp"'; Expect = @('dev-cnpg-1') }
    @{ Id = 'reg-plan-cnpg-cell'; File = '<plan>'; Find = '`time() - cnpg_collector_last_available_backup_timestamp > 26*3600`'; Replace = '`time() - barman_cloud_cloudnative_pg_io_last_available_backup_timestamp > 26*3600`'; Expect = @('pin-CnpgBackupStale', 'dev-cnpg-1') }
    @{ Id = 'reg-readme-deviation'; File = 'README.md'; Find = $DeviationMarker; Replace = '(보정)'; Expect = @('dev-cnpg-1') }
    @{ Id = 'reg-backup-summary-label'; File = 'alert-rules.json'; Find = '{{ $labels.exported_component }}'; Replace = '{{ $labels.component }}'; Expect = @('summary-1') }
    @{ Id = 'reg-cnpg-summary-plugin'; File = 'alert-rules.json'; Find = $CnpgSummaryFrag; Replace = 'CNPG'; Expect = @('summary-1') }
)

function Invoke-RegressionCases($stack, $ctx) {
    foreach ($reg in $Regressions) {
        Invoke-Group $reg.Id {
            $copy = [Collections.Generic.Dictionary[string, string]]::new($stack, [StringComparer]::Ordinal)
            $ctxCopy = [Collections.Generic.Dictionary[string, string]]::new($ctx, [StringComparer]::Ordinal)
            # `$reg.Add`는 Hashtable.Add 메서드(참)로 풀리므로 반드시 인덱서로 읽는다.
            if ($reg.ContainsKey('NewFile') -and $reg['NewFile'] -eq $true) {
                # 새 파일 추가형 변이: 같은 이름이 이미 있으면 공허하다.
                if ($copy.ContainsKey($reg.File)) { return New-Case $reg.Id $false "추가할 파일이 이미 있다: $($reg.File)" }
                $copy[$reg.File] = $reg.Replace
                $results = @(Invoke-StackCases $copy $ctxCopy)
                $notFailed = @($reg.Expect | Where-Object { $e = $_; @($results | Where-Object { (Test-Same $_.Id $e) -and -not $_.Ok }).Count -eq 0 })
                return New-Case $reg.Id ($notFailed.Count -eq 0) "변이 뒤에도 FAIL하지 않은 사례: $($notFailed -join ', ')"
            }
            # File이 '<'로 시작하면 스택 밖 입력($ctx의 그 키), 아니면 스택 파일이다.
            $inCtx = $reg.File.StartsWith('<', [StringComparison]::Ordinal)
            $source = if ($inCtx) { if ($ctxCopy.ContainsKey($reg.File)) { $ctxCopy[$reg.File] } else { $null } } elseif ($copy.ContainsKey($reg.File)) { $copy[$reg.File] } else { $null }
            $present = $null -ne $source -and $source.Contains($reg.Find, [StringComparison]::Ordinal)
            if (-not $present) { return New-Case $reg.Id $false "변이 대상 문자열이 원문에 없다(공허한 변이): $($reg.File) :: $($reg.Find)" }
            $idx = $source.IndexOf($reg.Find, [StringComparison]::Ordinal)
            $mutated = $source.Substring(0, $idx) + $reg.Replace + $source.Substring($idx + $reg.Find.Length)
            if ($inCtx) { $ctxCopy[$reg.File] = $mutated } else { $copy[$reg.File] = $mutated }
            $results = @(Invoke-StackCases $copy $ctxCopy)
            $notFailed = @($reg.Expect | Where-Object { $e = $_; @($results | Where-Object { (Test-Same $_.Id $e) -and -not $_.Ok }).Count -eq 0 })
            New-Case $reg.Id ($notFailed.Count -eq 0) "변이 뒤에도 FAIL하지 않은 사례: $($notFailed -join ', ')"
        }
    }
}

# ---- 실행 ----------------------------------------------------------------------------------------------------------

function Read-TextOrEmpty([string]$path) {
    if (Test-Path -LiteralPath $path -PathType Leaf) { [IO.File]::ReadAllText($path, [Text.UTF8Encoding]::new($false)) } else { '' }
}

$stack = Read-Stack $StackDir
$ctx = [Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
$ctx['<plan>'] = Read-TextOrEmpty $PlanPath
$ctx['<gitignore>'] = Read-TextOrEmpty $GitignorePath
$ctx['<vault-policies>'] = Read-TextOrEmpty $VaultPoliciesPath
$ctx['<incident-doc>'] = Read-TextOrEmpty $IncidentDocPath
$ctx['<runbooks-test>'] = Read-TextOrEmpty $RunbooksTestPath
$ctx['<vault-unseal>'] = Read-TextOrEmpty $VaultUnsealPath
$ctx['<self>'] = Read-TextOrEmpty $PSCommandPath

$results = [Collections.Generic.List[object]]::new()
$results.Add((New-Case 'stack-dir' ($stack.Count -gt 0) "스택 디렉터리가 없거나 비었다: $StackDir"))
$results.Add((New-Case 'plan-file' ($ctx['<plan>'].Length -gt 0) "plan 파일을 읽지 못했다: $PlanPath"))
$missingInputs = @(@(@('<vault-policies>', $VaultPoliciesPath), @('<incident-doc>', $IncidentDocPath), @('<runbooks-test>', $RunbooksTestPath), @('<vault-unseal>', $VaultUnsealPath)) |
        Where-Object { $ctx[$_[0]].Length -eq 0 } | ForEach-Object { $_[1] })
$results.Add((New-Case 'input-files' ($missingInputs.Count -eq 0) "스택 밖 입력 파일을 읽지 못했다: $($missingInputs -join ', ')"))
foreach ($c in @(Invoke-StackCases $stack $ctx)) { $results.Add($c) }

# tofu 사례(fmt-1 · validate-1/2/3). tofu가 없으면 FAIL(fail closed — tests/infra/tofu.tests.ps1과 같은 전제).
# 자식 프로세스의 홈 · 앱 데이터는 $work 아래 빈 디렉터리다(Invoke-TofuIsolated). $work는 끝에 지운다.
$tofu = Get-Command -Name tofu -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
$work = Join-Path ([IO.Path]::GetTempPath()) ('grafana-config-' + [guid]::NewGuid().ToString('N'))
try {
    foreach ($d in 'home', 'appdata', 'localappdata', 'stack') { New-Item -ItemType Directory -Path (Join-Path $work $d) -Force | Out-Null }
    $tofuReady = $null -ne $tofu -and $stack.Count -gt 0
    $why = if ($null -eq $tofu) { 'tofu가 PATH에 없다' } else { '스택 디렉터리 없음' }

    # iso-env-1(fix-r2 N6): Invoke-TofuIsolated의 env 격리를 실제 자식 프로세스로 증명한다(tofu 대신 같은 함수로 pwsh를 띄운다).
    # 부모에 $IsoProbeNames(합성 값 — 경로는 $work 아래, 비밀 아님)와 대조군 T099_ISO_CANARY를 잠시 둔다. 자식은 이름별 있음/없음과
    # TF_IN_AUTOMATION · 홈 · 앱 데이터 경로만 찍는다. 기대: 탐침 이름 전부 없음 · 대조군 있음(env 전달 자체는 된다 — 공허하지 않음) ·
    # TF_IN_AUTOMATION=1 · HOME/USERPROFILE/APPDATA/LOCALAPPDATA = $work 아래. 부모 env는 finally에서 원래 값(없었으면 없음)으로 되돌린다.
    $isoNames = [string[]]@($IsoProbeNames + 'T099_ISO_CANARY')
    $isoSaved = @{}
    foreach ($n in $isoNames) { $isoSaved[$n] = [Environment]::GetEnvironmentVariable($n) }
    try {
        foreach ($n in $isoNames) {
            $val = if ($n -match '_(DIR|PATH|FILE)$') { Join-Path $work ('probe-' + $n.ToLowerInvariant()) } elseif ($n -like 'TF_CLI_ARGS*') { '-no-color' } else { 't099-probe' }
            [Environment]::SetEnvironmentVariable($n, $val)
        }
        $pwshExe = [Environment]::ProcessPath
        $probe = '$n = @(' + (($isoNames | ForEach-Object { "'$_'" }) -join ', ') + '); foreach ($x in $n) { $x + ''='' + $(if ($null -eq [Environment]::GetEnvironmentVariable($x)) { ''absent'' } else { ''present'' }) }; ' +
            'foreach ($x in ''TF_IN_AUTOMATION'', ''HOME'', ''USERPROFILE'', ''APPDATA'', ''LOCALAPPDATA'') { $x + ''='' + [Environment]::GetEnvironmentVariable($x) }'
        $r = Invoke-TofuIsolated $pwshExe @('-NoProfile', '-NonInteractive', '-Command', $probe) $work 120000
        $seen = @{}
        foreach ($l in ($r.Out -split "\r?\n")) { $kv = $l.Split('=', 2); if ($kv.Count -eq 2) { $seen[$kv[0]] = $kv[1] } }
        $problems = [Collections.Generic.List[string]]::new()
        if ($r.Code -ne 0) { $problems.Add("자식 exit $($r.Code): $($r.Err.Trim())") }
        foreach ($n in $IsoProbeNames) { if (-not (Test-Same ([string]$seen[$n]) 'absent')) { $problems.Add("$n=$([string]$seen[$n])") } }
        if (-not (Test-Same ([string]$seen['T099_ISO_CANARY']) 'present')) { $problems.Add("대조군 T099_ISO_CANARY=$([string]$seen['T099_ISO_CANARY'])(present여야 공허하지 않다)") }
        if (-not (Test-Same ([string]$seen['TF_IN_AUTOMATION']) '1')) { $problems.Add("TF_IN_AUTOMATION=$([string]$seen['TF_IN_AUTOMATION'])") }
        foreach ($pair in @(@('HOME', 'home'), @('USERPROFILE', 'home'), @('APPDATA', 'appdata'), @('LOCALAPPDATA', 'localappdata'))) {
            if (-not (Test-Same ([string]$seen[$pair[0]]) (Join-Path $work $pair[1]))) { $problems.Add("$($pair[0])가 격리 경로가 아니다") }
        }
        $results.Add((New-Case 'iso-env-1' ($problems.Count -eq 0) "Invoke-TofuIsolated 자식 env: TF_IN_AUTOMATION 밖의 TF_* · TOFU_* · VAULT_* · GRAFANA_* 없음 · 홈 격리 — 새어 든 것: $($problems -join ' / ')"))
    }
    catch { $results.Add((New-Case 'iso-env-1' $false "처리되지 않은 예외: $($_.Exception.Message)")) }
    finally {
        foreach ($n in $isoNames) {
            if ($null -eq $isoSaved[$n]) { Remove-Item -LiteralPath "Env:$n" -ErrorAction SilentlyContinue }
            else { [Environment]::SetEnvironmentVariable($n, $isoSaved[$n]) }
        }
    }

    # fmt-1: tofu fmt -check(실제 디렉터리 · 읽기만).
    if (-not $tofuReady) { $results.Add((New-Case 'fmt-1' $false $why)) }
    else {
        $f = Invoke-TofuIsolated $tofu.Source @('fmt', '-check', '-recursive', '-no-color', $StackDir) $work
        $results.Add((New-Case 'fmt-1' ($f.Code -eq 0) "tofu fmt -check 실패(exit $($f.Code)): $(($f.Out + $f.Err).Trim())"))
    }

    # validate-1 · 2 · 3(F3): tests/infra/tofu.tests.ps1 1b와 같은 무자격 사본 — 메모리의 스택 원문에서 backend.tf만 뺀 사본(규칙 JSON ·
    # 대시보드 JSON 포함 — file()이 validate 때 평가된다) + .terraform/providers(있으면 복사, 없으면 init이 registry에서 받는다).
    # 실제 디렉터리에서 init하지 않는다(운영자가 S3 백엔드로 init한 뒤면 -backend=false도 ~/.aws 프로파일을 읽는다).
    $copyDir = Join-Path $work 'stack'
    $initOk = $false
    if (-not $tofuReady) { $results.Add((New-Case 'validate-1' $false $why)) }
    else {
        $utf8 = [Text.UTF8Encoding]::new($false)
        foreach ($k in $stack.Keys) {
            if (Test-Same $k 'backend.tf') { continue }
            $dst = Join-Path $copyDir $k
            New-Item -ItemType Directory -Path (Split-Path -Parent $dst) -Force | Out-Null
            [IO.File]::WriteAllText($dst, $stack[$k], $utf8)
        }
        $prov = Join-Path $StackDir '.terraform/providers'
        if (Test-Path -LiteralPath $prov -PathType Container) {
            New-Item -ItemType Directory -Path (Join-Path $copyDir '.terraform') -Force | Out-Null
            Copy-Item -LiteralPath $prov -Destination (Join-Path $copyDir '.terraform/providers') -Recurse
        }
        $i = Invoke-TofuIsolated $tofu.Source @("-chdir=$copyDir", 'init', '-backend=false', '-input=false', '-no-color') $work
        $initOk = $i.Code -eq 0
        $results.Add((New-Case 'validate-1' $initOk "tofu init -backend=false(무자격 사본) 실패(exit $($i.Code)): $($i.Err.Trim())"))
    }
    function Invoke-ValidateJson {
        $v = Invoke-TofuIsolated $tofu.Source @("-chdir=$copyDir", 'validate', '-json', '-no-color') $work
        $j = $null
        try { $j = $v.Out | ConvertFrom-Json -Depth 64 } catch { $j = $null }
        [pscustomobject]@{ Code = $v.Code; Json = $j; Raw = ($v.Out + $v.Err) }
    }
    # 알려진 경고 = vault provider 5.11.0의 data vault_kv_secret_v2 사용 중단 2종(data.tf 주석). 그 밖의 경고 · 오류는 FAIL.
    $knownWarnings = [string[]]@('Deprecated Resource @ data.vault_kv_secret_v2.alerting', 'Value derived from a deprecated source @ grafana_contact_point.platform')
    if (-not $initOk) { $results.Add((New-Case 'validate-2' $false 'validate-1(init) 실패')) }
    else {
        $v = Invoke-ValidateJson
        $diags = @(if ($v.Json) { @($v.Json.diagnostics) })
        $unknown = @($diags | Where-Object { -not ((Test-Same ([string]$_.severity) 'warning') -and ($knownWarnings -ccontains "$($_.summary) @ $($_.address)")) } | ForEach-Object { "$($_.severity): $($_.summary) @ $($_.address)" })
        $ok = $v.Code -eq 0 -and $null -ne $v.Json -and $v.Json.valid -eq $true -and $v.Json.error_count -eq 0 -and $unknown.Count -eq 0
        $results.Add((New-Case 'validate-2' $ok "tofu validate -json: valid · 오류 0 · 경고는 알려진 2종만(exit $($v.Code) · 모르는 진단: $($unknown -join ' | '))"))
    }
    # validate-3: 같은 사본에서 속성 이름 오타 하나(정적 하네스의 고정 줄 밖) — validate가 invalid로 잡는다(validate-2가 공허하지 않다는 증거).
    if (-not $initOk) { $results.Add((New-Case 'validate-3' $false 'validate-1(init) 실패')) }
    else {
        $alerting = Join-Path $copyDir 'alerting.tf'
        $src = [IO.File]::ReadAllText($alerting, [Text.UTF8Encoding]::new($false))
        $find = 'use_discord_username = false'
        if (-not $src.Contains($find, [StringComparison]::Ordinal)) { $results.Add((New-Case 'validate-3' $false "변이 대상 없음(공허한 변이): $find")) }
        else {
            [IO.File]::WriteAllText($alerting, $src.Replace($find, 'use_discord_usernam = false'), [Text.UTF8Encoding]::new($false))
            $v = Invoke-ValidateJson
            $errs = @(if ($v.Json) { @($v.Json.diagnostics) | Where-Object { (Test-Same ([string]$_.severity) 'error') -and (Test-Same ([string]$_.summary) 'Unsupported argument') } })
            $ok = $v.Code -ne 0 -and $null -ne $v.Json -and $v.Json.valid -eq $false -and $errs.Count -ge 1
            $results.Add((New-Case 'validate-3' $ok "속성 이름 오타 변이(use_discord_usernam)를 validate가 Unsupported argument로 잡아야 한다(exit $($v.Code))"))
        }
    }
}
finally {
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}

# 회귀는 원본이 통과할 때만 의미가 있다 — 원본 사례 실패가 있으면 회귀 사례도 그대로 돌려 결과를 보인다(변이가 공허한지 함께 드러난다).
foreach ($c in @(Invoke-RegressionCases $stack $ctx)) { $results.Add($c) }

$failed = 0
foreach ($r in $results) {
    if ($r.Ok) { Write-Host "PASS $($r.Id)" }
    else { $failed++; Write-Host "FAIL $($r.Id) -- $($r.Detail)" }
}
Write-Host "`n$($results.Count - $failed) passed, $failed failed"
if ($failed -gt 0) { exit 1 }
exit 0
