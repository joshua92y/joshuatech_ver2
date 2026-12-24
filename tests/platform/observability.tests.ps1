# tests/platform/observability.tests.ps1 — US7 관측 검사(T096 · 시험 먼저 — FAIL 확인): Grafana Cloud(Prometheus · Loki · Tempo · 알림 규칙 · mute timing ·
#   사용량) + Sentry. 문면 밖 단언(absent() 입력 · node_uname 조인 · 신선도 · CNPG 두 지표 · Tempo 24 h · runbook_url 절대 URL)은 quickstart US7
#   「T096 보정 2026-12-15」 표시와 결정 DJ-T096-1…5 · DJ-T096-10(r3 · 라이브 회차 1(2026-12-16))을 따른다(tasks.md는 불변).
#   (T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9) 라이브 회차 2 뒤: CnpgBackupStale · MetricsAbsent 입력 4/6 = barman-cloud 플러그인 지표(alert-rules.json —
#   prom-5 · prom-11은 그 파일에서 읽으므로 코드는 그대로다) · prom-9 선택 · 집계 라벨 = exported_component(tasks.md 문면의 component가 아니다 — 아래 prom-9).
# Run (라이브 창 — 사용자 동석. 값은 화면 · argv · 파일 · 클립보드에 내지 않는다):
#     $env:GRAFANA_VIEWER_TOKEN = (Read-Host -AsSecureString 'Grafana Viewer SA token (glsa_...)' | ConvertFrom-SecureString -AsPlainText)
#     $env:SENTRY_READ_TOKEN = (Read-Host -AsSecureString 'Sentry read-only token (empty = SKIP)' | ConvertFrom-SecureString -AsPlainText)
#     pwsh -NoProfile -File tests/platform/observability.tests.ps1
#     Remove-Item Env:GRAFANA_VIEWER_TOKEN, Env:SENTRY_READ_TOKEN -ErrorAction SilentlyContinue
#   tests/platform/run-platform-tests.ps1이 인자 없이 부를 때는 토큰이 없으므로 20개 단언이 전부 SKIP이다(PASS 아님 · curl 호출 0 · exit 0).
# Exit 0 = FAIL 0(PASS/SKIP만), 1 = FAIL ≥ 1. 외부 프레임워크 없음(골격 = tests/platform/workers-usage.tests.ps1).
# 출력: `PASS|FAIL|SKIP <id>: …` · 기록 줄 `obs <id>: …`(수에 들지 않는다) · note 줄 · 마지막 줄 `N passed, N failed, N skipped`.
#
# 단언(소유 과제 = 결과가 비었을 때의 [gate] 판정 대상):
#   prom-1   count(kube_node_status_allocatable{resource="memory"}) = 2이고 그 시리즈가 서로 다른 노드 2개
#            (count(count by (node) (…)) = 2 — 한 노드의 중복 스크레이프는 두 노드가 아니다 · r1 L8)                       T098
#   prom-2…7 MetricsAbsent의 absent() 입력 6개(infra/grafana/alert-rules.json의 MetricsAbsent 식에서 읽는다 — 식 순서)마다 count(<선택자>) ≥ 1   T098
#   prom-8   count(outbox_pending) ≥ 1(tasks.md 문면) · count(outbox_dead_total) ≥ 1(quickstart US7 Explore 줄 · r1 H2a — relay 9464의
#            이름표 없는 Counter라 프로세스 시작부터 0으로 나온다). 하나라도 비면 그 이름을 적어 [gate] until T098              T098
#   prom-9   platform_backup_last_success_timestamp{exported_component=~"k3s|vault"}: exported_component마다 정확히 1 시리즈 · 값 > 0 ·
#            나이 < 26 h(T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9: platform-backup.sh는 component="<c>"를 쓰지만 Alloy가 대상 라벨
#            component(pod 라벨 app.kubernetes.io/component = metrics)를 붙이고 honor_labels 기본값 false라 수집 뒤 그 라벨은 exported_component다 —
#            회차 2의 component 선택자는 0 시리즈였다)                                                                  T098
#   prom-10  node_uname 조인(infra/grafana/README.md 「라이브 실측(T096 인계)」 1–3 — 질의 글자 그대로): 1 = nodename joshtech-api ·
#            joshtech-cache 둘 · 값 1 · 2 · 3 = 각 정확히 1 시리즈(조인이 비면 NodeMemoryHigh가 조용히 정상 — fail-open)        T098
#   prom-11  CNPG 백업 신선도(VD-T098-l · DJ-T096-1): CnpgBackupStale 식(alert-rules.json — 'time() - <지표> > 26*3600')이 쓰는 지표가 1 시리즈 이상 ·
#            값 > 0 · 나이 < 26 h. in-core cnpg_collector_… · 플러그인 barman_cloud_cloudnative_pg_io_… 두 값을 함께 적는다. 쓰는 지표가 낡았는데
#            다른 쪽이 신선하면 FAIL 문구가 「CnpgBackupStale과 MetricsAbsent 입력을 그 지표로 바꾼다」를 적는다. 회차 2(2026-12-23) 뒤 그 전환을
#            했다(T096 회차 2 보정 2026-12-23 — DJ-T096-1): 쓰는 지표 = 플러그인 지표 · in-core 값(0)은 기록만 한다                T098
#   logs-1   Loki {namespace="jt-prod",app="identity-admin"} 최근 15분 ≥ 1줄(query_range limit=1 · 줄 내용은 출력하지 않는다)      T098
#   traces-1 Tempo {resource.service.name="identity-admin"} 최근 24 h ≥ 1(limit 20)                                      T098(G-PR3/4)
#   rules-1  규칙 그룹 jt-platform(정확히 1개)의 규칙 이름 = tasks.md T096의 13개(빠짐 · 남음 · 중복 0)                         T099
#   rules-2  13개 annotation runbook_url = https://github.com/joshua92y/joshuatech_ver2/blob/main/docs/runbooks/incident-response.md#<kebab(이름)>
#            (T099 사용자 결정 2026-12-11의 절대 URL — tasks 문면의 상대 경로와 다르다 · quickstart 보정)                       T099
#   rules-3  13개 state inactive(= Normal) · isPaused 아님 · health ok 또는 nodata(NoData = OK 규칙) — MetricsAbsent가 firing/pending이면
#            absent_metric을 적는다. 멈춘 규칙은 Grafana가 isPaused true · state inactive · health ok로 돌려주므로 따로 본다(r1 H1).
#            health unknown(아직 평가 전)도 FAIL이다. isPaused가 없거나 · null이거나 · JSON 불리언이 아니면 응답 모양 어긋남 = [env](그 규칙
#            이름을 적는다 — PASS도 「paused」도 아니다 · r2 N1)                                                          T099
#   mute-1   mute timing이 정확히 1개 = k3s-upgrade-window · 일요일 03:00–05:00 Asia/Seoul(그 밖의 제한 0). 개수가 어긋나면 다른 timing의
#            이름을 적는다(r1 L2)                                                                                          T099
#   usage-1  사용량 데이터 소스 sum(grafanacloud_instance_active_series) < 8000(8000 = FAIL). 시리즈가 비면 소유 과제 판정 — 원인 둘(아직
#            지표 수집 없음 · 사용량 지표 이름이 다름 — VD DJ-T096-4)을 함께 적는다. 값 0은 그대로 비교(r3 · 라이브 회차 1(2026-12-16):
#            수집 전에는 이 시리즈가 0이 아니라 아예 없다 · DJ-T096-10)                                                      T098
#   usage-2  최근 30일 로그 + 트레이스 수집량 < 40 GB(10^9 바이트 · 평균 바이트/초 × 30 d · 40 GB = FAIL). 수집량 시리즈가 비면 소유 과제
#            판정 — 원인 둘(아직 로그 · 트레이스 수집 없음 · 사용량 지표 이름이 다름 — VD DJ-T096-4)을 함께 적는다. 값 0은 그대로 비교(r2 L9)  T098
#   sentry-1 Sentry 프로젝트의 최근 24 h 이벤트 ≥ 1, 그 가운데 비어 있지 않은 request_id 태그 ≥ 1                               T100
#   obs pvc-1        count(kubelet_volume_stats_capacity_bytes) 기록(DJ-T096-2 — local-path PV는 0일 수 있다 · NodeDiskLow가 대신)
#   obs traces-prod  jt-prod 트레이스 수 기록(prod OTLP 내보내기는 G-PR4 뒤)
#   obs usage-names  사용량 데이터 소스의 grafanacloud_(instance|logs|traces)_* 지표 이름(VD DJ-T096-4 확정용 — usage-1 · usage-2가 쓰는 이름.
#                    instance는 r3 · 라이브 회차 1(2026-12-16)에 더했다: 수집 뒤 usage-1 지표 이름을 확인한다). 줄 상한은 이 줄만 4000자다
#                    (다른 줄은 600자 · r3 리뷰(2026-12-16): ordinal 정렬로 instance 이름이 앞에 와서 600자에서 자르면 뒤쪽 logs · traces 이름이
#                    사라진다 — 이 줄이 필요한 회차 2는 수집 뒤다). 넘치면 앞 4000자 + '...'로 잘린 것이 보인다(그때는 Explore에서 같은 질의를 본다)
# [gate] 판정(tests/platform/ram-budget.tests.ps1 Test-ReportCommitted와 같은 규칙): 결과가 비면 tasks.md의 소유 과제 줄(정확히 1줄)을 본다 —
#   미체크 → `FAIL <id>: [gate] until <Txxx> (<무엇>; <Txxx> unchecked in tasks.md)`(빨강 증거) · 체크 → `FAIL <id>: <Txxx> is checked in tasks.md but <무엇>` ·
#   tasks.md를 못 읽음 · 줄 ≠ 1 → FAIL(상태 모름). 비지 않은데 틀리면(수 · 나이 · 이름 · 상태) 그냥 FAIL.
#   HTTP ≠ 200(401 · 403 · 404 …) · curl 오류 · JSON 아님 · API status ≠ success · 응답 모양 어긋남(규칙 응답이 페이지로 나뉨 —
#   data.groupNextToken · timeintervals 응답에 items 없음 · 규칙의 isPaused가 없거나 불리언 아님 · Loki 스트림 values가 배열 아님) = `[env]` FAIL
#   (빨강 증거 아님 — 빈 목록으로 읽어 [gate]를 내거나 모양을 추측해 PASS를 내면 빨강 증거를 위조한다).
# 빨강 서명(T098 머지 · T099 apply · T100 전, 토큰 있음): prom-1…11 · logs-1 · traces-1 = [gate] until T098 · rules-1…3 · mute-1 = [gate] until T099 ·
#   sentry-1 = [gate] until T100 · exit 1. usage-1(r3 · 라이브 회차 1(2026-12-16) · DJ-T096-10): 지표 수집이 아직 하나도 없으면
#   grafanacloud_instance_active_series 시리즈 자체가 없어 [gate] until T098이고 그 문구가 두 원인(아직 지표 수집 없음 · 사용량 지표 이름이 다름 —
#   VD DJ-T096-4)을 함께 적는다. 이때(아무 수집 없음 — 회차 1) Grafana 단언 19개가 모두 FAIL이고 sentry-1은 Sentry 토큰이 있으면
#   [gate] until T100(끝 줄 「0 passed, 20 failed, 0 skipped」), 없으면 SKIP(끝 줄 「0 passed, 19 failed, 1 skipped」 — 하네스는 이 끝 줄을
#   O20-4에서 같은 산술로 본다)이다. 사용량 시리즈가 있으면(값 0 포함) usage-1은 보통 판정(< 8000 PASS)이다.
#   usage-2(r2 L9): 수집량 시리즈가 아직 없으면 [gate] until T098이고 그 문구가 두 원인(아직 수집 없음 · 사용량 지표 이름이 다름 —
#   VD DJ-T096-4 · obs usage-names 줄로 이름을 확정)을 함께 적는다. 시리즈가 있으면(값 0 포함) 30일 합계 < 40 GB로 PASS다.
#   T098을 체크한 뒤에도 비면 usage-1 · usage-2 모두 두 원인을 적은 그냥 FAIL이다.
#   토큰 없음 = 전부 SKIP · exit 0.
#
# 자격 · 입력(env — 비밀은 둘뿐이고 값은 이 프로세스 메모리와 curl의 stdin에만 있다):
#   GRAFANA_VIEWER_TOKEN  스택 서비스 계정 joshuatech-grafana-viewer(역할 Viewer)의 토큰. 없으면 Grafana 단언 19개 SKIP(PASS 아님). 있는데
#                         '\Aglsa_[A-Za-z0-9_]+\z'가 아니면 FAIL · 보내지 않는다(glc_ Cloud Access Policy 토큰 혼동 · 줄바꿈 헤더 주입 방지).
#   SENTRY_READ_TOKEN     Sentry 읽기 전용 토큰(CI의 SENTRY_AUTH_TOKEN과 다른 이름). 없으면 sentry-1 SKIP. 공백 · 비 ASCII가 있으면 FAIL · 보내지 않는다.
#   비밀 아님(선택): GRAFANA_URL(기본 https://joshuatech.grafana.net/ — infra/grafana/variables.tf grafana_url과 같은 정규식, 틀리면 FAIL · 보내지 않음) ·
#     GRAFANA_PROM_UID · GRAFANA_LOGS_UID · GRAFANA_TRACES_UID · GRAFANA_USAGE_UID(데이터 소스 uid — 첫 출처. 넷 다 있고 GRAFANA_NAMESPACE도
#     있으면 데이터 소스 · 네임스페이스 조회를 전부 건너뛴다) · GRAFANA_NAMESPACE(알림 API 네임스페이스) · SENTRY_API_URL(기본 https://sentry.io/ · 지역 https://<xx>.sentry.io/) ·
#     SENTRY_ORG(기본 joshtech) · SENTRY_PROJECT(기본 joshtech-admin — docs/runbooks/bootstrap.md의 실제 프로젝트 이름).
#   - Authorization 헤더는 `-H @-`로 curl의 stdin에 쓰고 닫는다 — argv · 임시 파일 · 출력에 없다. Grafana 토큰은 GRAFANA_URL 호스트에만,
#     Sentry 토큰은 SENTRY_API_URL 호스트에만 간다. 응답 · write-out 형식은 %TEMP%\observability-<guid>-*에 두고 finally에서 지운다 — 세 번 지워도
#     남으면 그 파일 경로만 적은 note 줄을 낸다(내용은 적지 않는다 · r1 L7).
#   - curl: `-q -s -S --max-time 30 --proto =https -G -H @- -o <응답> -w @<형식> [--data-raw <이름>=<퍼센트 인코딩 값>]… <URL>` — GET만 · 리다이렉트 미추적 ·
#     .curlrc 무시 · 질의 인자는 인코딩해서 argv에 & · 공백 · 따옴표가 없다. 이름이 _PROXY로 끝나는 변수와 SSLKEYLOGFILE · CURL_CA_BUNDLE · SSL_CERT_FILE ·
#     SSL_CERT_DIR는 curl 자식 환경에서 뺀다(이름만 note 줄에). 두 토큰 변수 GRAFANA_VIEWER_TOKEN · SENTRY_READ_TOKEN도 늘 뺀다(curl은 stdin 헤더만 쓴다 —
#     심층 방어 · r1 L6). curl 없음 · 7.55.0 미만(-H @- 미지원) = [env] FAIL.
#   - 출력 마스킹: 두 토큰 → <token>, 홈 디렉터리 → ~ (ordinal). 로그 줄 · 트레이스 · 이벤트 내용과 노드 instance 라벨은 출력하지 않는다(수 · 나이 · 이름만).
# API(Viewer 서비스 계정 Bearer · 스택 Grafana 경유 — 첫 라이브에서 확인할 VD):
#   데이터 소스 uid(이름 정확 일치 grafanacloud-<stack>-prom · -logs · -traces · grafanacloud-usage): ① GRAFANA_*_UID ② GET api/frontend/settings의
#   .datasources[<이름>].uid(Viewer도 읽는다 — 네임스페이스와 같은 응답 · 한 번만 부른다 · r1 M2) ③ 거기 없거나 settings가 실패한 이름만
#   GET api/datasources(Viewer 기본 역할에는 datasources:read가 없을 수 있다 — 403). 둘 다 안 되면 두 사유를 함께 적는다.
#   GET api/datasources/proxy/uid/<uid>/api/v1/query(query만 — 클라이언트 시계 time=을 싣지 않는다 · 신선도는 서버가 돌려준 시료 시각으로 · r1 L5) ·
#   …/loki/api/v1/query_range(query · start · end(ns) · limit=1 · direction=backward) · …/api/search(q · start · end(s) · limit=20) ·
#   GET api/prometheus/grafana/api/v1/rules(data.groupNextToken이 있으면 [env] — 한 페이지만 읽는다 · r1 L1) ·
#   GET apis/notifications.alerting.grafana.app/v1beta1/namespaces/<ns>/timeintervals(items 없으면 [env]) · Sentry GET api/0/projects/<org>/<project>/events/(statsPeriod=24h).
# 라이브 VD(첫 실행에서 확인해 report에 적는다): VD-7(Viewer 서비스 계정이 Free 사용자 석을 쓰는가 — 스택 Users/Service accounts 화면) ·
#   settings의 datasources 맵 · Viewer의 /api/datasources 권한 · 네임스페이스(stacks-<id>)와 timeintervals API 판(v1beta1) · 규칙 state/health/isPaused 글자 ·
#   규칙 응답 페이지 나눔 · 사용량 지표 이름(DJ-T096-4 — obs usage-names) · Sentry 지역 URL · 프로젝트 slug · CNPG in-core 대 플러그인(prom-11 — DJ-T096-1) ·
#   PVC 시리즈 수(obs pvc-1 — DJ-T096-2).
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$script:pass = 0
$script:fail = 0
$script:skip = 0
$script:secrets = @()
$script:curl = $null
$script:tasksCache = $null
$repoRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$tasksRel = 'specs/003-platform-foundation/tasks.md'
$tasksPath = Join-Path $repoRoot $tasksRel
$rulesRel = 'infra/grafana/alert-rules.json'
$rulesPath = Join-Path $repoRoot $rulesRel
$curlTimeoutSec = 30

# ---------- 계약(하네스 tests/scripts/observability-tests.tests.ps1의 정적 드리프트 OS01–OS08이 저장소 원문과 대조한다) ----------
function Get-ObservabilityContract {
    return @{
        RuleGroup          = 'jt-platform'
        RuleNames          = @('NodeMemoryHigh', 'ArgoAppOutOfSync', 'ArgoAppUnhealthy', 'CnpgBackupStale', 'PlatformBackupStale', 'PvcUsageHigh', 'VaultSealed',
            'CertExpiringSoon', 'QuotaNearLimit', 'NodeDiskLow', 'OutboxOldestPending', 'MetricsAbsent', 'UpgradeJobFailed')
        RunbookPrefix      = 'https://github.com/joshua92y/joshuatech_ver2/blob/main/docs/runbooks/incident-response.md#'
        MuteName           = 'k3s-upgrade-window'
        MuteWeekday        = 'sunday'
        MuteStart          = '03:00'
        MuteEnd            = '05:00'
        MuteLocation       = 'Asia/Seoul'
        GrafanaUrlDefault  = 'https://joshuatech.grafana.net/'
        GrafanaUrlPattern  = '^https://[a-z0-9-]+\.grafana\.net/$'
        AllocSelector      = 'kube_node_status_allocatable{resource="memory"}'
        AllocNodesQuery    = 'count(count by (node) (kube_node_status_allocatable{resource="memory"}))'
        NodeCount          = 2
        OutboxSelectors    = @('outbox_pending', 'outbox_dead_total')
        BackupSelector     = 'platform_backup_last_success_timestamp{exported_component=~"k3s|vault"}'   # T096 회차 2 보정 2026-12-23(prom-9)
        BackupLabel        = 'exported_component'   # 수집 뒤 라벨 이름(platform-backup.sh의 component — 머리 주석 prom-9) · 하네스 OS10
        BackupComponents   = @('k3s', 'vault')
        MaxAgeSec          = 93600
        JoinQueries        = @(
            'count by (nodename) (node_uname_info{nodename=~"joshtech-api|joshtech-cache"})',
            '(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) * on(instance) group_left(nodename) node_uname_info{nodename="joshtech-api"}',
            '(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) * on(instance) group_left(nodename) node_uname_info{nodename="joshtech-cache"}')
        NodeNames          = @('joshtech-api', 'joshtech-cache')
        CnpgMetrics        = @('cnpg_collector_last_available_backup_timestamp', 'barman_cloud_cloudnative_pg_io_last_available_backup_timestamp')
        PvcQuery           = 'count(kubelet_volume_stats_capacity_bytes)'
        LokiSelector       = '{namespace="jt-prod",app="identity-admin"}'
        LokiWindowSec      = 900
        TempoQuery         = '{resource.service.name="identity-admin"}'
        TempoProdQuery     = '{resource.service.name="identity-admin" && resource.k8s.namespace.name="jt-prod"}'
        TempoWindowSec     = 86400
        TempoLimit         = 20
        ActiveSeriesQuery  = 'sum(grafanacloud_instance_active_series)'
        ActiveSeriesLimit  = 8000
        UsageLogsMetric    = 'grafanacloud_logs_instance_bytes_received_per_second'
        UsageTracesMetric  = 'grafanacloud_traces_instance_bytes_received_per_second'
        UsageWindow        = '30d'
        UsageWindowSec     = 2592000
        UsageBytesLimit    = [decimal]40000000000
        UsageNamesQuery    = 'count by (__name__) ({__name__=~"grafanacloud_(instance|logs|traces)_.+"})'
        UsageNamesMaxChars = 4000   # obs usage-names 줄만의 상한(다른 줄은 Clip 기본 600 · r3 리뷰 2026-12-16)
        TimeIntervalsPath  = 'apis/notifications.alerting.grafana.app/v1beta1/namespaces/{0}/timeintervals'
        SentryApiDefault   = 'https://sentry.io/'
        SentryOrgDefault   = 'joshtech'
        SentryProjDefault  = 'joshtech-admin'
        SentryPeriod       = '24h'
        Owners             = @{ prom = 'T098'; logs = 'T098'; traces = 'T098'; rules = 'T099'; mute = 'T099'; usage = 'T098'; sentry = 'T100' }
    }
}

# ---------- 결과 헬퍼 ----------
function Clip([string]$s, [int]$max = 600) {
    if ($null -eq $s) { return '' }
    $s = (($s -replace "`r`n", ' ') -replace "`n", ' ') -replace "`r", ' '
    if ($s.Length -gt $max) { return $s.Substring(0, $max) + '...' } else { return $s }
}
function Pass([string]$id, [string]$detail) { $script:pass++; Write-Host "PASS ${id}: $(Clip (Mask-Text $detail))" }
function Fail([string]$id, [string]$detail) { $script:fail++; Write-Host "FAIL ${id}: $(Clip (Mask-Text $detail))" }
function Skip([string]$id, [string]$detail) { $script:skip++; Write-Host "SKIP ${id}: $(Clip (Mask-Text $detail))" }
# 기록 줄 — 상한은 기본 600자. obs usage-names만 계약 UsageNamesMaxChars(4000)를 넘긴다(r3 리뷰 2026-12-16 — 머리 주석 obs usage-names).
function Obs([string]$id, [string]$text, [int]$max = 600) { Write-Host "obs ${id}: $(Clip (Mask-Text $text) $max)" }
function Write-Status([string]$id, [string]$status, [string]$detail) {
    switch -Exact -CaseSensitive ($status) { 'PASS' { Pass $id $detail } 'SKIP' { Skip $id $detail } default { Fail $id $detail } }
}
# 판정 블록 하나를 돌려 @(status, detail)을 쓴다. 예외는 그 단언의 FAIL(다음 단언은 계속).
function Invoke-Check([string]$id, [scriptblock]$body) {
    try { $res = @(& $body); Write-Status $id ([string]$res[0]) ([string]$res[1]) }
    catch { Fail $id "unhandled $($_.Exception.GetType().Name): $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }
}
function Eq([string]$a, [string]$b) { return [string]::Equals($a, $b, [StringComparison]::Ordinal) }
function In-List($arr, [string]$v) { foreach ($x in @($arr)) { if (Eq "$x" $v) { return $true } }; return $false }
function Prop($obj, [string]$name) {
    if ($null -eq $obj) { return $null }
    if ($obj -is [Collections.IDictionary]) { foreach ($k in $obj.Keys) { if (Eq "$k" $name) { return $obj[$k] } }; return $null }
    foreach ($p in $obj.PSObject.Properties) { if (Eq $p.Name $name) { return $p.Value } }
    return $null
}
function Has-Prop($obj, [string]$name) {
    if ($null -eq $obj) { return $false }
    if ($obj -is [Collections.IDictionary]) { foreach ($k in $obj.Keys) { if (Eq "$k" $name) { return $true } }; return $false }
    foreach ($p in $obj.PSObject.Properties) { if (Eq $p.Name $name) { return $true } }
    return $false
}
function PropPath($obj, [string[]]$path) { $cur = $obj; foreach ($n in $path) { $cur = Prop $cur $n; if ($null -eq $cur) { return $null } }; return $cur }
function PropArr($obj, [string[]]$path) { $v = PropPath $obj $path; if ($null -eq $v) { return @() }; return @($v) }
# 배열이어야 할 속성 값의 원소 수 → @{ ok; n } — 함수 반환을 거치지 않고 그 자리에서 센다. Prop/PropArr은 배열의 배열을 한 단계 펼치므로
#   원소가 하나인 [[ts, line]]이 [ts, line] 두 원소로 세진다(r1 L4 — Loki values).
#   속성이 없거나 null = 0개(ok — r1과 같다) · 배열 = 원소 수(ok) · 그 밖(문자열 · 객체 · 수 · 불리언) = ok false — 1로 세지 않는다.
#   호출부가 그 필드 이름을 적어 [env]로 FAIL한다(r2 N3 — 응답 모양 어긋남).
function Get-ArrayCount($obj, [string]$name) {
    if ($null -eq $obj) { return @{ ok = $true; n = 0 } }
    $v = $null; $found = $false
    if ($obj -is [Collections.IDictionary]) { foreach ($k in $obj.Keys) { if (Eq "$k" $name) { $v = $obj[$k]; $found = $true } } }
    else { foreach ($p in $obj.PSObject.Properties) { if (Eq $p.Name $name) { $v = $p.Value; $found = $true } } }
    if (-not $found -or $null -eq $v) { return @{ ok = $true; n = 0 } }
    if ($v -is [array]) { return @{ ok = $true; n = $v.Count } }
    return @{ ok = $false; n = 0 }
}
function First-Line([string]$s) { if ([string]::IsNullOrEmpty($s)) { return '' }; return (($s -replace "`r", '') -split "`n" | Where-Object { $_.Trim().Length -gt 0 } | Select-Object -First 1) }
function ConvertTo-Decimal($v) {
    if ($null -eq $v -or $v -is [bool]) { return $null }
    if ($v -is [string]) {
        $d = [decimal]0
        if ([decimal]::TryParse($v, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$d)) { return $d }
        return $null
    }
    if ($v -is [int] -or $v -is [long] -or $v -is [double] -or $v -is [decimal] -or $v -is [single] -or $v -is [System.Numerics.BigInteger]) {
        try { return [decimal]$v } catch { return $null }
    }
    return $null
}
function Format-Count([decimal]$d) { return $d.ToString('0.####', [Globalization.CultureInfo]::InvariantCulture) }
function Format-Hours([decimal]$sec) { return ([Math]::Round($sec / 3600, 1, [MidpointRounding]::AwayFromZero)).ToString('0.0', [Globalization.CultureInfo]::InvariantCulture) }
function Format-GB([decimal]$bytes) { return ([Math]::Round($bytes / 1000000000, 2, [MidpointRounding]::AwayFromZero)).ToString('0.00', [Globalization.CultureInfo]::InvariantCulture) }
function Mask-Text([string]$s) {
    if ([string]::IsNullOrEmpty($s)) { return $s }
    $pairs = @()
    foreach ($t in @($script:secrets)) { if (-not [string]::IsNullOrEmpty([string]$t)) { $pairs += , @([string]$t, '<token>') } }
    foreach ($h in @($HOME, $env:USERPROFILE)) { if (-not [string]::IsNullOrWhiteSpace($h)) { $pairs += , @($h, '~') } }
    foreach ($p in $pairs) {
        $s = $s.Replace([string]$p[0], [string]$p[1], [StringComparison]::Ordinal)
        $s = $s.Replace(([string]$p[0]).Replace('\', '/'), [string]$p[1], [StringComparison]::Ordinal)
    }
    return $s
}
function Remove-WithRetry([string[]]$paths) {
    foreach ($p in $paths) {
        if ([string]::IsNullOrWhiteSpace($p)) { continue }
        for ($i = 1; $i -le 3; $i++) {
            if (-not (Test-Path -LiteralPath $p)) { break }
            try { Remove-Item -LiteralPath $p -Force -ErrorAction Stop; break } catch { Start-Sleep -Milliseconds 300 }
        }
        # r1 L7: 세 번 지워도 남은 임시 파일은 경로만 알린다(내용은 읽지도 적지도 않는다 — 응답 본문일 수 있다)
        if (Test-Path -LiteralPath $p) { Write-Host "note: could not remove temp file $(Mask-Text $p) after 3 attempts -- delete it by hand (response body or write-out format)" }
    }
}

# ---------- 순수 함수(하네스 함수 케이스가 직접 부른다) ----------
function Test-GrafanaToken([string]$v) { return ($null -ne $v) -and [regex]::IsMatch($v, '\Aglsa_[A-Za-z0-9_]+\z') }
function Test-GrafanaUrl([string]$v) {
    $c = Get-ObservabilityContract
    return ($null -ne $v) -and -not [regex]::IsMatch($v, '\s') -and [regex]::IsMatch($v, $c.GrafanaUrlPattern)
}
function Test-SentryToken([string]$v) { return ($null -ne $v) -and [regex]::IsMatch($v, '\A[\x21-\x7E]+\z') }
function Test-SentryUrl([string]$v) { return ($null -ne $v) -and [regex]::IsMatch($v, '\Ahttps://([a-z]{2}\.)?sentry\.io/\z') }
function Test-Slug([string]$v) { return ($null -ne $v) -and [regex]::IsMatch($v, '\A[a-z0-9][a-z0-9_-]{0,49}\z') }
function Test-Uid([string]$v) { return ($null -ne $v) -and [regex]::IsMatch($v, '\A[A-Za-z0-9_-]{1,64}\z') }
function Test-ApiNamespace([string]$v) { return ($null -ne $v) -and [regex]::IsMatch($v, '\A(default|stacks-[0-9]+|org-[0-9]+)\z') }
# 알림 이름 → 런북 앵커 슬러그(tests/scripts/runbooks.tests.ps1 정본과 바이트 일치 — 하네스 OS05)
function ConvertTo-Kebab([string]$name) {
    $s = [regex]::Replace($name, '(?<=[a-z0-9])(?=[A-Z])', '-')
    $s = [regex]::Replace($s, '(?<=[A-Z])(?=[A-Z][a-z])', '-')
    return $s.ToLowerInvariant()
}
# `curl -q --version` 첫 줄 → @{ ok; version; reason } (≥ 7.55.0 — -H @-로 stdin에서 헤더를 읽는 최소 판)
function Get-CurlVersion([string]$text) {
    $m = [regex]::Match((First-Line $text), '\Acurl (\d+)\.(\d+)\.(\d+)(\s|\z)')
    if (-not $m.Success) { return @{ ok = $false; version = ''; reason = "could not read the curl version from 'curl -q --version'" } }
    $ver = "$($m.Groups[1].Value).$($m.Groups[2].Value).$($m.Groups[3].Value)"
    if ([version]$ver -lt [version]'7.55.0') { return @{ ok = $false; version = $ver; reason = "curl $ver is older than 7.55.0 (-H @- reads the token header from stdin)" } }
    return @{ ok = $true; version = $ver; reason = '' }
}
# curl 자식 환경에서 뺄 이름: 끝이 _PROXY(대소문자 무관) + TLS 신뢰 · 키 기록 넷(대소문자 무관). ordinal 정렬
function Get-WithheldEnvNames([string[]]$names) {
    $tls = @('SSLKEYLOGFILE', 'CURL_CA_BUNDLE', 'SSL_CERT_FILE', 'SSL_CERT_DIR')
    $l = [Collections.Generic.List[string]]::new()
    foreach ($n in @($names)) {
        if ([string]::IsNullOrEmpty($n)) { continue }
        if ($n.EndsWith('_PROXY', [StringComparison]::OrdinalIgnoreCase) -or @($tls | Where-Object { [string]::Equals($_, $n, [StringComparison]::OrdinalIgnoreCase) }).Count -gt 0) {
            if (-not $l.Contains($n)) { $l.Add($n) }
        }
    }
    $l.Sort([StringComparer]::Ordinal)
    return @($l.ToArray())
}
# curl 결과 + 응답 본문(이미 가림) → @{ ok; obj; error }. 배열은 배열로 둔다(-NoEnumerate — 빈 목록 [] 과 null을 가른다).
function Read-HttpJson([int]$curlExit, [string]$curlErr, [string]$httpCode, [string]$body, [string]$shown) {
    if ($curlExit -ne 0) { return @{ ok = $false; obj = $null; error = "[env] curl exit $curlExit for GET ${shown}: $(Clip (First-Line $curlErr) 200)" } }
    if (-not (Eq $httpCode '200')) { return @{ ok = $false; obj = $null; error = "[env] HTTP $httpCode from GET ${shown}: $(Clip $body 200)" } }
    if ([string]::IsNullOrWhiteSpace($body)) { return @{ ok = $false; obj = $null; error = "[env] response from GET $shown is not JSON: empty body" } }
    $jsonArgs = @{ Depth = 100; NoEnumerate = $true }
    if ((Get-Command ConvertFrom-Json).Parameters.ContainsKey('DateKind')) { $jsonArgs['DateKind'] = 'String' }
    $obj = $null
    try { $obj = $body | ConvertFrom-Json @jsonArgs } catch { return @{ ok = $false; obj = $null; error = "[env] response from GET $shown is not JSON: $(Clip $_.Exception.Message 200)" } }
    return @{ ok = $true; obj = $obj; error = $null }
}
# Prometheus instant 응답 → @{ ok; series = @(@{ labels; ts; value }); error } (value NaN · ±Inf = $null)
function Read-PromVector($obj) {
    $status = [string](Prop $obj 'status')
    if (-not (Eq $status 'success')) { return @{ ok = $false; series = @(); error = "[env] Prometheus API status '$status': $([string](Prop $obj 'errorType')): $([string](Prop $obj 'error'))" } }
    $data = Prop $obj 'data'
    $rt = [string](Prop $data 'resultType')
    if (-not (Eq $rt 'vector')) { return @{ ok = $false; series = @(); error = "[env] Prometheus resultType '$rt' (expected vector)" } }
    if (-not (Has-Prop $data 'result')) { return @{ ok = $false; series = @(); error = '[env] Prometheus response has no data.result' } }
    $list = [Collections.Generic.List[object]]::new()
    foreach ($item in @(PropArr $data @('result'))) {
        $val = @(PropArr $item @('value'))
        if ($val.Count -ne 2) { return @{ ok = $false; series = @(); error = '[env] unreadable Prometheus sample' } }
        $ts = ConvertTo-Decimal $val[0]
        if ($null -eq $ts) { return @{ ok = $false; series = @(); error = '[env] unreadable Prometheus sample' } }
        $list.Add(@{ labels = (Prop $item 'metric'); ts = $ts; value = (ConvertTo-Decimal ([string]$val[1])) })
    }
    return @{ ok = $true; series = @($list.ToArray()); error = $null }
}
# Loki query_range 응답 → @{ ok; n(로그 줄 수); error }
function Read-LokiStreams($obj) {
    $status = [string](Prop $obj 'status')
    if (-not (Eq $status 'success')) { return @{ ok = $false; n = 0; error = "[env] Loki API status '$status'" } }
    $data = Prop $obj 'data'
    $rt = [string](Prop $data 'resultType')
    if (-not (Eq $rt 'streams')) { return @{ ok = $false; n = 0; error = "[env] Loki resultType '$rt' (expected streams)" } }
    if (-not (Has-Prop $data 'result')) { return @{ ok = $false; n = 0; error = '[env] Loki response has no data.result' } }
    $n = 0
    foreach ($s in @(PropArr $data @('result'))) {
        $vc = Get-ArrayCount $s 'values'   # 값 [[ts, line] …]을 펼치지 않고 센다(r1 L4) · 배열이 아니면 [env](r2 N3)
        if (-not $vc.ok) { return @{ ok = $false; n = 0; error = '[env] Loki stream values is not an array' } }
        $n += $vc.n
    }
    return @{ ok = $true; n = $n; error = $null }
}
# Tempo 검색 응답 → @{ ok; n(트레이스 수); error }. 빈 결과는 traces가 빠지거나 null일 수 있다 — metrics가 있으면 0으로 읽는다.
function Read-TempoSearch($obj) {
    if ($null -eq $obj -or $obj -is [array]) { return @{ ok = $false; n = 0; error = '[env] Tempo search response is not a JSON object' } }
    if (Has-Prop $obj 'traces') { return @{ ok = $true; n = @(PropArr $obj @('traces')).Count; error = $null } }
    if (Has-Prop $obj 'metrics') { return @{ ok = $true; n = 0; error = $null } }
    return @{ ok = $false; n = 0; error = '[env] Tempo search response has neither traces nor metrics' }
}
# Grafana 규칙 응답 → @{ ok; groups; error }
function Read-RuleGroups($obj) {
    $status = [string](Prop $obj 'status')
    if (-not (Eq $status 'success')) { return @{ ok = $false; groups = @(); error = "[env] Grafana rules API status '$status'" } }
    $data = Prop $obj 'data'
    if (-not (Has-Prop $data 'groups')) { return @{ ok = $false; groups = @(); error = '[env] Grafana rules response has no data.groups' } }
    # r1 L1: 페이지가 나뉜 응답이면 jt-platform 그룹이 다음 페이지에 있을 수 있다 — 한 페이지만으로 판정하지 않는다
    if (-not [string]::IsNullOrEmpty([string](Prop $data 'groupNextToken'))) { return @{ ok = $false; groups = @(); error = '[env] Grafana rules API response is paginated (data.groupNextToken is set) -- this check reads one page only (pagination not supported)' } }
    return @{ ok = $true; groups = @(PropArr $data @('groups')); error = $null }
}
# timeintervals 응답 → @{ ok; items; error }. items가 없으면 [env](빈 목록으로 읽으면 [gate]가 되어 빨강 증거를 위조한다 — r1 B6) · null/[] = 0개.
function Read-TimeIntervals($obj) {
    if ($null -eq $obj -or $obj -is [array]) { return @{ ok = $false; items = @(); error = '[env] timeintervals response is not a JSON object' } }
    if (-not (Has-Prop $obj 'items')) { return @{ ok = $false; items = @(); error = '[env] timeintervals response has no items' } }
    return @{ ok = $true; items = @(PropArr $obj @('items')); error = $null }
}
# GET /api/frontend/settings 응답 + 이름 표(키 → 이름) → 키 → @{ uid; error }(.datasources[<이름>].uid — r1 M2 · uid 꼴 검사)
function Resolve-DataSourcesFromSettings($obj, $names) {
    $res = [ordered]@{}
    $map = Prop $obj 'datasources'
    foreach ($k in @($names.Keys)) {
        $n = [string]$names[$k]
        if ($null -eq $map) { $res[$k] = @{ uid = $null; error = '[env] GET /api/frontend/settings has no datasources map' }; continue }
        if (-not (Has-Prop $map $n)) { $res[$k] = @{ uid = $null; error = "[env] data source $n not in GET /api/frontend/settings" }; continue }
        $uid = [string](Prop (Prop $map $n) 'uid')
        if (-not (Test-Uid $uid)) { $res[$k] = @{ uid = $null; error = "[env] data source $n has an unusable uid in GET /api/frontend/settings (expected [A-Za-z0-9_-]{1,64})" }; continue }
        $res[$k] = @{ uid = $uid; error = $null }
    }
    return $res
}
# GET /api/datasources 목록 + 이름 표(키 → 이름) → 키 → @{ uid; error }(이름 정확 일치 1개 · uid 꼴 검사)
function Resolve-DataSources($list, $names) {
    $items = @(@($list) | Where-Object { $null -ne $_ })
    $res = [ordered]@{}
    foreach ($k in @($names.Keys)) {
        $n = [string]$names[$k]
        $hits = @($items | Where-Object { Eq ([string](Prop $_ 'name')) $n })
        if ($hits.Count -eq 0) { $res[$k] = @{ uid = $null; error = "[env] data source $n not found in GET /api/datasources ($($items.Count) data sources)" }; continue }
        if ($hits.Count -gt 1) { $res[$k] = @{ uid = $null; error = "[env] $($hits.Count) data sources named $n in GET /api/datasources (expected exactly 1)" }; continue }
        $uid = [string](Prop $hits[0] 'uid')
        if (-not (Test-Uid $uid)) { $res[$k] = @{ uid = $null; error = "[env] data source $n has an unusable uid (expected [A-Za-z0-9_-]{1,64})" }; continue }
        $res[$k] = @{ uid = $uid; error = $null }
    }
    return $res
}
# alert-rules.json 문서 → MetricsAbsent의 absent() 선택자 6개(식 순서) → @{ ok; selectors; error }
function Get-AbsentSelectors($doc) {
    $hits = @(PropArr $doc @('rules') | Where-Object { Eq ([string](Prop $_ 'name')) 'MetricsAbsent' })
    if ($hits.Count -ne 1) { return @{ ok = $false; selectors = @(); error = "expected exactly 1 rule named MetricsAbsent, found $($hits.Count)" } }
    $expr = [string](Prop $hits[0] 'expr')
    $sels = @([regex]::Matches($expr, 'absent\((?<s>[^()]*)\)') | ForEach-Object { $_.Groups['s'].Value })
    if ($sels.Count -ne 6) { return @{ ok = $false; selectors = @(); error = "MetricsAbsent has $($sels.Count) absent() selector(s) (expected exactly 6)" } }
    foreach ($s in $sels) {
        if (-not [regex]::IsMatch($s, '\A[a-zA-Z_:][a-zA-Z0-9_:]*(\{[^{}]*\})?\z')) { return @{ ok = $false; selectors = @(); error = "MetricsAbsent absent() selector is not a plain metric selector: $s" } }
    }
    $set = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($s in $sels) { [void]$set.Add($s) }
    if ($set.Count -ne $sels.Count) { return @{ ok = $false; selectors = @(); error = 'MetricsAbsent repeats an absent() selector' } }
    return @{ ok = $true; selectors = $sels; error = $null }
}
# alert-rules.json 문서 → CnpgBackupStale이 쓰는 지표 이름 → @{ ok; metric; error }
function Get-CnpgAlertMetric($doc) {
    $hits = @(PropArr $doc @('rules') | Where-Object { Eq ([string](Prop $_ 'name')) 'CnpgBackupStale' })
    if ($hits.Count -ne 1) { return @{ ok = $false; metric = $null; error = "expected exactly 1 rule named CnpgBackupStale, found $($hits.Count)" } }
    $m = [regex]::Match([string](Prop $hits[0] 'expr'), '\Atime\(\) - (?<m>[a-zA-Z_:][a-zA-Z0-9_:]*) > 26\*3600\z')
    if (-not $m.Success) { return @{ ok = $false; metric = $null; error = "CnpgBackupStale expr is not 'time() - <metric> > 26*3600'" } }
    return @{ ok = $true; metric = $m.Groups['m'].Value; error = $null }
}
# 소유 과제 줄 판정(tests/platform/ram-budget.tests.ps1과 같은 규칙 · 같은 문구): 줄 맨 앞의 '- [ ] T0NN ' · '- [X] T0NN ' · '- [x] T0NN '만 센다(ordinal).
#   정확히 1줄이어야 한다(0 · 2+ = error — fail closed). 반환 @{ state = 'unchecked' | 'checked' | $null; error }
function Get-TaskLineState($lines, [string]$task) {
    $unchecked = 0; $checked = 0
    foreach ($l in @($lines)) {
        $s = [string]$l
        if ($s.StartsWith("- [ ] $task ", [StringComparison]::Ordinal)) { $unchecked++ }
        elseif ($s.StartsWith("- [X] $task ", [StringComparison]::Ordinal) -or $s.StartsWith("- [x] $task ", [StringComparison]::Ordinal)) { $checked++ }
    }
    $n = $unchecked + $checked
    if ($n -ne 1) { return @{ state = $null; error = "tasks.md has $n task line(s) for $task (expected exactly 1 line starting with '- [ ] $task ', '- [X] $task ' or '- [x] $task ')" } }
    if ($checked -eq 1) { return @{ state = 'checked'; error = $null } }
    return @{ state = 'unchecked'; error = $null }
}
# 결과가 빈 단언 → @(status, detail): 소유 과제 미체크 = [gate](실패로 센다) · 체크 = FAIL · 상태 모름 = FAIL. $getTasks : { } → @{ lines; error }
function Resolve-EmptyResult([string]$what, [string]$task, [scriptblock]$getTasks) {
    $t = & $getTasks
    if ($null -ne $t.error) { return @('FAIL', "$what, and the state of $task is unknown: $($t.error)") }
    $st = Get-TaskLineState $t.lines $task
    if ($null -ne $st.error) { return @('FAIL', "$what, and $($st.error)") }
    if (Eq ([string]$st.state) 'checked') { return @('FAIL', "$task is checked in tasks.md but $what") }
    return @('FAIL', "[gate] until $task ($what; $task unchecked in tasks.md)")
}
function Get-Label($series, [string]$name) { return [string](Prop $series.labels $name) }
# count() · sum() 한 값 결과 → @{ kind = 'error' | 'empty' | 'value'; n; error }
function Get-SingleValue($r, [string]$what) {
    if (-not $r.ok) { return @{ kind = 'error'; n = $null; error = $r.error } }
    $s = @($r.series)
    if ($s.Count -eq 0) { return @{ kind = 'empty'; n = $null; error = $null } }
    if ($s.Count -ne 1 -or $null -eq $s[0].value) { return @{ kind = 'error'; n = $null; error = "[env] unreadable single-value result for $what ($($s.Count) series)" } }
    return @{ kind = 'value'; n = [decimal]$s[0].value; error = $null }
}
# 시계열 신선도: 값 = 마지막 성공 시각(unix 초), 나이 = 시료 시각(질의 time = 서버의 time()) − 값 → @{ n; fresh; text }
#   fresh = 1 시리즈 이상 · 값 0 없음 · 읽을 수 없는 값 없음 · 5분 넘게 미래인 값 없음 · 가장 오래된 나이 < $maxAgeSec
function Get-Freshness($series, [int]$maxAgeSec) {
    $list = @(@($series) | Where-Object { $null -ne $_ })
    if ($list.Count -eq 0) { return @{ n = 0; fresh = $false; text = '0 series' } }
    $zero = 0; $bad = 0; $future = 0; $oldest = $null
    foreach ($s in $list) {
        if ($null -eq $s.value -or $null -eq $s.ts) { $bad++; continue }
        if ([decimal]$s.value -le 0) { $zero++; continue }
        $age = [decimal]$s.ts - [decimal]$s.value
        if ($age -lt -300) { $future++; continue }
        if ($age -lt 0) { $age = [decimal]0 }
        if ($null -eq $oldest -or $age -gt $oldest) { $oldest = $age }
    }
    $parts = @("$($list.Count) series")
    if ($zero -gt 0) { $parts += "$zero with value 0 (no backup recorded)" }
    if ($bad -gt 0) { $parts += "$bad unreadable" }
    if ($future -gt 0) { $parts += "$future in the future" }
    if ($null -ne $oldest) { $parts += "oldest $(Format-Hours $oldest) h" }
    $fresh = ($zero -eq 0 -and $bad -eq 0 -and $future -eq 0 -and $null -ne $oldest -and $oldest -lt $maxAgeSec)
    return @{ n = $list.Count; fresh = $fresh; text = ($parts -join ', ') }
}
# prom-1: count(<선택자>) = 2 이고 count(count by (node) (<선택자>)) = 2(r1 L8 — 한 노드의 중복 스크레이프는 두 노드가 아니다) → @(status, detail)
function Test-NodeAllocatable($rSeries, $rNodes, $c, [string]$task, [scriptblock]$getTasks) {
    $sel = [string]$c.AllocSelector
    $s = Get-SingleValue $rSeries "count($sel)"
    if (Eq $s.kind 'error') { return @('FAIL', $s.error) }
    if (Eq $s.kind 'empty') { return (Resolve-EmptyResult "0 series for $sel" $task $getTasks) }
    $n = Get-SingleValue $rNodes $c.AllocNodesQuery
    if (Eq $n.kind 'error') { return @('FAIL', $n.error) }
    $nodes = if (Eq $n.kind 'empty') { [decimal]0 } else { $n.n }
    $want = [int]$c.NodeCount
    $text = "${sel}: $(Format-Count $s.n) series on $(Format-Count $nodes) distinct node(s)"
    if ($s.n -eq $want -and $nodes -eq $want) { return @('PASS', "$text (exactly $want -- one per node)") }
    return @('FAIL', "$text (expected exactly $want series on $want distinct nodes -- one per node)")
}
# prom-8: 지표마다 count(<지표>) ≥ 1(r1 H2a — outbox_pending · outbox_dead_total). $byMetric: 지표 이름 → 질의 결과.
#   비어 있는 지표가 있으면 그 이름들을 적어 소유 과제로 판정한다([gate] · 체크 FAIL · 상태 모름). 질의 오류는 그 지표 이름을 붙여 FAIL.
function Test-OutboxPresent($byMetric, $c, [string]$task, [scriptblock]$getTasks) {
    $parts = @(); $empty = @()
    foreach ($m in @($c.OutboxSelectors)) {
        $v = Get-SingleValue $byMetric[$m] "count($m)"
        if (Eq $v.kind 'error') { return @('FAIL', "${m}: $($v.error)") }
        if ((Eq $v.kind 'empty') -or $v.n -lt 1) { $empty += $m; continue }
        $parts += "${m}: $(Format-Count $v.n) series"
    }
    if ($empty.Count -gt 0) { return (Resolve-EmptyResult "0 series for $($empty -join ' and ')" $task $getTasks) }
    return @('PASS', "$($parts -join '; ') (>= 1 each -- relay 9464 outbox_* metrics)")
}
# prom-2…7: count(<선택자>) → @(status, detail). $exact > 0 = 정확히 그 수, 0 = 1 이상.
function Test-SeriesPresent($r, [string]$sel, [int]$exact, [string]$note, [string]$task, [scriptblock]$getTasks) {
    $c = Get-SingleValue $r "count($sel)"
    if (Eq $c.kind 'error') { return @('FAIL', $c.error) }
    if (Eq $c.kind 'empty') { return (Resolve-EmptyResult "0 series for $sel" $task $getTasks) }
    $n = Format-Count $c.n
    if ($exact -gt 0) {
        if ($c.n -eq $exact) { return @('PASS', "${sel}: $n series (exactly $exact$note)") }
        return @('FAIL', "${sel}: $n series (expected exactly $exact$note)")
    }
    if ($c.n -ge 1) { return @('PASS', "${sel}: $n series (>= 1$note)") }
    return (Resolve-EmptyResult "0 series for $sel" $task $getTasks)
}
# prom-9: 플랫폼 백업 두 구성 요소 → @(status, detail). 구성 요소는 계약 BackupLabel(exported_component)로 가른다 — 대상 라벨 component(= metrics)로
#   가르지 않는다(T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9).
function Test-PlatformBackup($r, $c, [string]$task, [scriptblock]$getTasks) {
    if (-not $r.ok) { return @('FAIL', $r.error) }
    $all = @($r.series)
    if ($all.Count -eq 0) { return (Resolve-EmptyResult "0 series for $($c.BackupSelector)" $task $getTasks) }
    $maxH = Format-Count ([decimal]$c.MaxAgeSec / 3600)
    $lbl = [string]$c.BackupLabel
    $parts = @(); $problems = @()
    foreach ($comp in $c.BackupComponents) {
        $sub = @($all | Where-Object { Eq (Get-Label $_ $lbl) $comp })
        $f = Get-Freshness $sub $c.MaxAgeSec
        if ($sub.Count -ne 1) { $problems += "$lbl=$comp $($sub.Count) series (expected exactly 1)" }
        elseif (-not $f.fresh) { $problems += "$lbl=$comp $($f.text) (expected < $maxH h)" }
        $parts += "$lbl=$comp $($f.text)"
    }
    if ($problems.Count -gt 0) { return @('FAIL', "$($c.BackupSelector): $($problems -join '; ')") }
    return @('PASS', "$($c.BackupSelector): $($parts -join '; ') (each exactly 1 series, < $maxH h)")
}
# prom-10: node_uname 조인 셋(질의 결과 3개 — 순서 = 계약 JoinQueries) → @(status, detail)
function Test-NodeJoin($rs, $c, [string]$task, [scriptblock]$getTasks) {
    $rs = @($rs)
    foreach ($r in $rs) { if (-not $r.ok) { return @('FAIL', $r.error) } }
    if (@($rs | Where-Object { @($_.series).Count -gt 0 }).Count -eq 0) { return (Resolve-EmptyResult '0 series for the node_uname_info join -- infra/grafana/README.md live checks 1-3' $task $getTasks) }
    $problems = @()
    $q1 = @($rs[0].series)
    $names = [Collections.Generic.List[string]]::new()
    foreach ($s in $q1) { $names.Add((Get-Label $s 'nodename')) }
    $names.Sort([StringComparer]::Ordinal)
    $vals = @($q1 | ForEach-Object { if ($null -eq $_.value) { '?' } else { Format-Count $_.value } })
    $want = [Collections.Generic.List[string]]::new([string[]]@($c.NodeNames)); $want.Sort([StringComparer]::Ordinal)
    # 이름 비교는 ordinal(r1 L3 — -ceq는 문화권 비교라 U+00AD · U+200B · U+FEFF 같은 무시 문자를 건너뛴다)
    $ok1 = ($q1.Count -eq $want.Count) -and (Eq ($names.ToArray() -join ',') ($want.ToArray() -join ',')) -and (@($q1 | Where-Object { $null -eq $_.value -or $_.value -ne 1 }).Count -eq 0)
    if (-not $ok1) { $problems += "check 1 nodename [$($names.ToArray() -join ', ')] values [$($vals -join ', ')] (expected $($c.NodeNames -join ', ') with value 1 each)" }
    for ($i = 1; $i -le 2; $i++) {
        $n = @($rs[$i].series).Count
        if ($n -ne 1) { $problems += "check $($i + 1) (nodename=`"$($c.NodeNames[$i - 1])`") $n series (expected exactly 1)" }
    }
    if ($problems.Count -gt 0) { return @('FAIL', "node_uname_info join: $($problems -join '; ')") }
    return @('PASS', "node_uname_info join: check 1 nodename $($c.NodeNames -join ', ') (value 1 each); check 2 (nodename=`"$($c.NodeNames[0])`") 1 series; check 3 (nodename=`"$($c.NodeNames[1])`") 1 series -- infra/grafana/README.md live checks 1-3")
}
# prom-11: CNPG 백업 신선도 — $byMetric: 지표 이름 → 질의 결과, $inUse = CnpgBackupStale이 쓰는 지표 → @(status, detail)
function Test-CnpgBackup($byMetric, [string]$inUse, $c, [string]$task, [scriptblock]$getTasks) {
    $metrics = @($c.CnpgMetrics)
    if (-not (In-List $metrics $inUse)) { return @('FAIL', "CnpgBackupStale metric '$inUse' is not one of $($metrics -join ', ')") }
    $other = @($metrics | Where-Object { -not (Eq $_ $inUse) })[0]
    foreach ($m in @($inUse, $other)) { if (-not $byMetric[$m].ok) { return @('FAIL', "${m}: $($byMetric[$m].error)") } }
    $fu = Get-Freshness $byMetric[$inUse].series $c.MaxAgeSec
    $fo = Get-Freshness $byMetric[$other].series $c.MaxAgeSec
    $maxH = Format-Count ([decimal]$c.MaxAgeSec / 3600)
    $rec = "CnpgBackupStale uses ${inUse}: $($fu.text); ${other}: $($fo.text) (recorded -- VD-T098-l)"
    if ($fu.n -eq 0 -and $fo.n -eq 0) { return (Resolve-EmptyResult "0 series for $($metrics[0]) and $($metrics[1])" $task $getTasks) }
    if ($fu.fresh) { return @('PASS', "$rec -- the in-use metric is < $maxH h old") }
    if ($fo.fresh) { return @('FAIL', "$rec -- the in-use metric is not fresh while $other is: switch CnpgBackupStale and the MetricsAbsent input to it (DJ-T096-1)") }
    return @('FAIL', "$rec -- the in-use metric must have >= 1 series, every value > 0 and < $maxH h old")
}
# logs-1: Loki 결과(Read-LokiStreams 또는 오류) → @(status, detail)
function Test-LokiResult($r, $c, [string]$task, [scriptblock]$getTasks) {
    if (-not $r.ok) { return @('FAIL', $r.error) }
    $min = Format-Count ([decimal]$c.LokiWindowSec / 60)
    if ($r.n -lt 1) { return (Resolve-EmptyResult "0 log lines for $($c.LokiSelector) in the last $min min" $task $getTasks) }
    return @('PASS', "$($c.LokiSelector): >= 1 log line in the last $min min (query_range limit=1)")
}
# traces-1: Tempo 결과(Read-TempoSearch 또는 오류) → @(status, detail)
function Test-TempoResult($r, $c, [string]$task, [scriptblock]$getTasks) {
    if (-not $r.ok) { return @('FAIL', $r.error) }
    $h = Format-Count ([decimal]$c.TempoWindowSec / 3600)
    if ($r.n -lt 1) { return (Resolve-EmptyResult "0 traces for $($c.TempoQuery) in the last $h h" $task $getTasks) }
    return @('PASS', "$($c.TempoQuery): $($r.n) trace(s) in the last $h h (limit $($c.TempoLimit))")
}
function Get-Rules($group, [string]$name) { return @(PropArr $group @('rules') | Where-Object { Eq ([string](Prop $_ 'name')) $name }) }
# rules-1: 그룹의 규칙 이름 = 기대 13개(빠짐 · 남음 · 중복 0)
function Test-RuleNames($group, [string[]]$expected, [string]$groupName) {
    $names = @(PropArr $group @('rules') | ForEach-Object { [string](Prop $_ 'name') })
    $missing = @($expected | Where-Object { -not (In-List $names $_) })
    $unexpected = [Collections.Generic.List[string]]::new(); $dups = [Collections.Generic.List[string]]::new()
    $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($n in $names) {
        if (-not $seen.Add($n)) { if (-not $dups.Contains($n)) { $dups.Add($n) }; continue }
        if (-not (In-List $expected $n)) { $unexpected.Add($n) }
    }
    if ($missing.Count -eq 0 -and $unexpected.Count -eq 0 -and $dups.Count -eq 0 -and $names.Count -eq $expected.Count) {
        return @('PASS', "rule group ${groupName}: $($expected.Count) rules = the $($expected.Count) names of tasks.md T096")
    }
    $parts = @()
    if ($missing.Count -gt 0) { $parts += "missing [$($missing -join ', ')]" }
    if ($unexpected.Count -gt 0) { $parts += "unexpected [$($unexpected.ToArray() -join ', ')]" }
    if ($dups.Count -gt 0) { $parts += "duplicated [$($dups.ToArray() -join ', ')]" }
    return @('FAIL', "rule group ${groupName}: $($names.Count) rule(s) -- $($parts -join '; ')")
}
# rules-2: 13개 runbook_url = 절대 접두 + kebab(이름)
function Test-RunbookUrls($group, [string[]]$expected, [string]$prefix) {
    $problems = @()
    foreach ($name in $expected) {
        $hits = @(Get-Rules $group $name)
        if ($hits.Count -eq 0) { $problems += "$name rule missing"; continue }
        $want = $prefix + (ConvertTo-Kebab $name)
        foreach ($h in $hits) {
            $url = [string](PropPath $h @('annotations', 'runbook_url'))
            if ([string]::IsNullOrEmpty($url)) { $problems += "$name <no runbook_url>" }
            elseif (-not (Eq $url $want)) { $problems += "$name '$url'" }
        }
    }
    if ($problems.Count -eq 0) { return @('PASS', "$($expected.Count) rules: runbook_url = $prefix<kebab(name)>") }
    return @('FAIL', "runbook_url must be $prefix<kebab(name)>: $($problems -join '; ')")
}
# rules-3: 13개 Normal(state inactive) · 멈추지 않음 · health ok/nodata. MetricsAbsent가 Normal이 아니면 발화 인스턴스의 absent_metric을 적는다.
#   멈춘 규칙은 isPaused true · state inactive · health ok로 돌아온다(r1 H1) → 「<이름> paused」.
#   isPaused는 JSON 불리언이어야 한다(현행 Grafana는 omitempty 없이 늘 싣는다) — 없음 · null · 불리언 아님(문자열 "false" 포함)은 응답 모양
#   어긋남이라 그룹 전체를 [env] FAIL로 하고 그 규칙 이름을 적는다(PASS도 「paused」도 아니다 — r2 N1 · 머리 주석의 [env] 원칙).
function Test-RuleStates($group, [string[]]$expected) {
    $problems = @()
    $shape = [Collections.Generic.List[string]]::new()
    foreach ($name in $expected) {
        $hits = @(Get-Rules $group $name)
        if ($hits.Count -eq 0) { $problems += "$name rule missing"; continue }
        foreach ($h in $hits) {
            $state = [string](Prop $h 'state'); $health = [string](Prop $h 'health')
            if (-not (Eq $state 'inactive')) {
                $p = "$name state $state"
                if (Eq $name 'MetricsAbsent') {
                    $am = [Collections.Generic.List[string]]::new()
                    foreach ($a in @(PropArr $h @('alerts'))) { $v = [string](PropPath $a @('labels', 'absent_metric')); if ($v.Length -gt 0 -and -not $am.Contains($v)) { $am.Add($v) } }
                    $am.Sort([StringComparer]::Ordinal)
                    if ($am.Count -gt 0) { $p += " (absent_metric: $($am.ToArray() -join ', '))" }
                }
                $problems += $p
            }
            $pv = Prop $h 'isPaused'
            if (-not (Has-Prop $h 'isPaused') -or -not ($pv -is [bool])) { if (-not $shape.Contains($name)) { $shape.Add($name) } }
            elseif ($pv) { $problems += "$name paused" }
            if (-not (In-List @('ok', 'nodata') $health)) { $problems += "$name health $health" }
        }
    }
    if ($shape.Count -gt 0) { return @('FAIL', "[env] isPaused missing or not a boolean for $($shape.ToArray() -join ', ') (rules API response shape)") }
    if ($problems.Count -eq 0) { return @('PASS', "$($expected.Count) rules Normal (state inactive, not paused, health ok or nodata); MetricsAbsent not firing/pending") }
    return @('FAIL', "not Normal: $($problems -join '; ')")
}
# mute-1: timeintervals 항목 → @(status, detail)
function Test-MuteTiming($items, $c, [string]$ns, [string]$task, [scriptblock]$getTasks) {
    $list = @(@($items) | Where-Object { $null -ne $_ })
    $name = [string]$c.MuteName
    if ($list.Count -eq 0) { return (Resolve-EmptyResult "0 mute timings -- $name not found" $task $getTasks) }
    $named = @($list | Where-Object { Eq ([string](PropPath $_ @('spec', 'name'))) $name })
    if ($list.Count -ne 1 -or $named.Count -ne 1) {
        # r1 L2: 다른 timing의 이름을 적는다(판정은 그대로 「정확히 1개」)
        $others = [Collections.Generic.List[string]]::new()
        foreach ($i in $list) { $on = [string](PropPath $i @('spec', 'name')); if ([string]::IsNullOrEmpty($on)) { $on = '<unnamed>' }; if (-not (Eq $on $name) -and -not $others.Contains($on)) { $others.Add($on) } }
        $others.Sort([StringComparer]::Ordinal)
        $msg = "$($list.Count) mute timing(s), $($named.Count) named $name (expected exactly 1: $name)"
        if ($others.Count -gt 0) { $msg += "; other timing(s): [$($others.ToArray() -join ', ')]" }
        return @('FAIL', $msg)
    }
    $ti = @(PropArr $named[0] @('spec', 'time_intervals'))
    if ($ti.Count -ne 1) { return @('FAIL', "${name}: $($ti.Count) time_intervals (expected exactly 1)") }
    $t = $ti[0]; $problems = @()
    $wd = @(PropArr $t @('weekdays') | ForEach-Object { [string]$_ })
    if (-not ($wd.Count -eq 1 -and (Eq $wd[0] $c.MuteWeekday))) { $problems += "weekdays [$($wd -join ', ')] (expected [$($c.MuteWeekday)])" }
    $times = @(PropArr $t @('times') | ForEach-Object { "$([string](Prop $_ 'start_time'))-$([string](Prop $_ 'end_time'))" })
    $wantT = "$($c.MuteStart)-$($c.MuteEnd)"
    if (-not ($times.Count -eq 1 -and (Eq $times[0] $wantT))) { $problems += "times [$($times -join ', ')] (expected [$wantT])" }
    $loc = [string](Prop $t 'location')
    if (-not (Eq $loc $c.MuteLocation)) { $problems += "location '$loc' (expected $($c.MuteLocation))" }
    foreach ($f in @('days_of_month', 'months', 'years')) { if (@(PropArr $t @($f)).Count -gt 0) { $problems += "extra restriction $f" } }
    if ($problems.Count -gt 0) { return @('FAIL', "${name}: $($problems -join '; ')") }
    return @('PASS', "${name}: $($c.MuteWeekday) $wantT $($c.MuteLocation) (the only mute timing; namespace $ns)")
}
# usage-1: 활성 시리즈 < 한도. 시리즈가 비면 usage-2와 같은 소유 과제 판정(r3 · 라이브 회차 1(2026-12-16) · DJ-T096-10 — 지표 수집이 하나도
#   없으면 사용량 데이터 소스는 grafanacloud_instance_active_series를 0이 아니라 아예 내지 않는다. 지표 수집을 만드는 과제 = T098): 원인 둘(아직
#   지표 수집 없음 · 사용량 지표 이름이 다름 — VD DJ-T096-4)을 함께 적는다. 값 0인 시리즈 · 질의 오류는 그대로(보통 비교 · [env] FAIL).
function Test-ActiveSeries($r, $c, [string]$task, [scriptblock]$getTasks) {
    $q = [string]$c.ActiveSeriesQuery
    $v = Get-SingleValue $r $q
    if (Eq $v.kind 'error') { return @('FAIL', $v.error) }
    if (Eq $v.kind 'empty') { return (Resolve-EmptyResult "0 series for $q -- no metric ingestion yet, or the usage metric name differs (VD DJ-T096-4; see the obs usage-names line)" $task $getTasks) }
    if ($v.n -lt $c.ActiveSeriesLimit) { return @('PASS', "$q = $(Format-Count $v.n) < $($c.ActiveSeriesLimit)") }
    return @('FAIL', "$q = $(Format-Count $v.n) >= $($c.ActiveSeriesLimit)")
}
# usage-2: 30일 로그 + 트레이스 수집량 < 40 GB(평균 바이트/초 × 30 d). 시리즈가 비면 다른 단언과 같은 소유 과제 판정(r2 L9 — 로그 · 트레이스
#   수집을 만드는 T098): 원인 둘(아직 수집 없음 · 사용량 지표 이름이 다름 — VD DJ-T096-4)을 함께 적는다. 값 0인 시리즈는 그대로 비교한다.
function Test-IngestBytes($rLogs, $rTraces, $c, [string]$task, [scriptblock]$getTasks) {
    $vals = @{}; $empty = @()
    foreach ($p in @(@([string]$c.UsageLogsMetric, $rLogs), @([string]$c.UsageTracesMetric, $rTraces))) {
        $v = Get-SingleValue $p[1] $p[0]
        if (Eq $v.kind 'error') { return @('FAIL', "$($p[0]): $($v.error)") }
        if (Eq $v.kind 'empty') { $empty += $p[0]; continue }
        $vals[$p[0]] = $v.n
    }
    if ($empty.Count -gt 0) { return (Resolve-EmptyResult "0 series for $($empty -join ' and ') -- no log/trace ingestion yet, or the usage metric name differs (VD DJ-T096-4; see the obs usage-names line)" $task $getTasks) }
    $l = [decimal]$vals[[string]$c.UsageLogsMetric]; $t = [decimal]$vals[[string]$c.UsageTracesMetric]; $sum = $l + $t
    $lim = Format-Count ([decimal]$c.UsageBytesLimit / 1000000000)
    $text = "30-day ingest: logs $(Format-GB $l) GB + traces $(Format-GB $t) GB = $(Format-GB $sum) GB"
    $how = "(avg bytes/s x 30 d: $($c.UsageLogsMetric) + $($c.UsageTracesMetric))"
    if ($sum -lt [decimal]$c.UsageBytesLimit) { return @('PASS', "$text < $lim GB $how") }
    return @('FAIL', "$text >= $lim GB $how")
}
# sentry-1: 이벤트 목록 → @(status, detail)
function Test-SentryEvents($obj, [string]$label, [string]$task, [scriptblock]$getTasks) {
    if (-not ($obj -is [array])) { return @('FAIL', '[env] Sentry events response is not a JSON array') }
    $events = @($obj | Where-Object { $null -ne $_ })
    if ($events.Count -eq 0) { return (Resolve-EmptyResult "0 events for $label in the last 24 h" $task $getTasks) }
    $with = @($events | Where-Object { @(PropArr $_ @('tags') | Where-Object { (Eq ([string](Prop $_ 'key')) 'request_id') -and -not [string]::IsNullOrEmpty([string](Prop $_ 'value')) }).Count -gt 0 })
    if ($with.Count -ge 1) { return @('PASS', "${label}: $($events.Count) event(s) in the last 24 h, $($with.Count) with a request_id tag") }
    return @('FAIL', "${label}: $($events.Count) event(s) in the last 24 h, none with a request_id tag")
}

# ---------- 자식 프로세스(ArgumentList · stdin 텍스트 후 닫음 · 환경 변수 제외 · 시간 상한 · 출력 마스킹) ----------
function Invoke-Process([string]$exe, [string[]]$argv, [string]$stdinText, [string[]]$withhold, [int]$timeoutSec) {
    $utf8 = [Text.UTF8Encoding]::new($false)   # BOM 없음 — stdin 첫 줄(Authorization 헤더) 앞에 BOM이 붙으면 헤더가 깨진다
    $psi = [Diagnostics.ProcessStartInfo]::new($exe)
    foreach ($a in @($argv)) { $psi.ArgumentList.Add([string]$a) }
    $psi.UseShellExecute = $false
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardInputEncoding = $utf8
    $psi.StandardOutputEncoding = $utf8
    $psi.StandardErrorEncoding = $utf8
    foreach ($n in @($withhold)) { if (-not [string]::IsNullOrEmpty($n)) { [void]$psi.Environment.Remove($n) } }
    # r1 L6: curl은 토큰을 stdin 헤더로만 받는다 — 두 토큰 변수는 자식 환경에 남기지 않는다(심층 방어)
    foreach ($n in @('GRAFANA_VIEWER_TOKEN', 'SENTRY_READ_TOKEN')) { [void]$psi.Environment.Remove($n) }
    $out = ''; $err = ''; $code = -1; $p = $null
    try {
        $p = [Diagnostics.Process]::Start($psi)
        $ot = $p.StandardOutput.ReadToEndAsync()
        $et = $p.StandardError.ReadToEndAsync()
        try { if (-not [string]::IsNullOrEmpty($stdinText)) { $p.StandardInput.Write($stdinText) }; $p.StandardInput.Close() } catch { }
        $timedOut = -not $p.WaitForExit($timeoutSec * 1000)
        if ($timedOut) { try { $p.Kill($true) } catch { }; [void]$p.WaitForExit(5000) } else { $p.WaitForExit() }
        [void]$ot.Wait(10000); [void]$et.Wait(10000)
        $out = if ($ot.IsCompleted) { $ot.Result } else { '' }
        $err = if ($et.IsCompleted) { $et.Result } else { '' }
        $code = if ($timedOut) { -1 } else { $p.ExitCode }
        if ($timedOut) { $err = "timed out after ${timeoutSec}s (process tree killed). $err" }
    } catch { $err = "could not start curl: $($_.Exception.Message)"; $code = -1 }
    finally { if ($null -ne $p) { $p.Dispose() } }
    return @{ out = (Mask-Text $out); err = (Mask-Text $err.Trim()); code = $code }
}
# GET 한 번 → Read-HttpJson 결과. $base는 끝이 / · $path는 앞 / 없음 · $params = @(@(이름, 값) …)(값은 퍼센트 인코딩해서 -G --data-raw로).
#   임시 파일(응답 · 형식)은 finally에서 지운다. 토큰은 stdin 헤더로만.
function Invoke-Get([string]$base, [string]$path, [object[]]$params, [string]$token) {
    $utf8 = [Text.UTF8Encoding]::new($false)
    $tmp = [IO.Path]::GetTempPath(); $tag = [guid]::NewGuid().ToString('N')
    $outFile = Join-Path $tmp "observability-$tag-out.json"; $fmtFile = Join-Path $tmp "observability-$tag-fmt.txt"
    $shown = '/' + $path
    try {
        [IO.File]::WriteAllText($fmtFile, '%{http_code}', $utf8)
        $argv = [Collections.Generic.List[string]]::new()
        foreach ($a in @('-q', '-s', '-S', '--max-time', "$curlTimeoutSec", '--proto', '=https', '-G', '-H', '@-', '-o', $outFile, '-w', "@$fmtFile")) { $argv.Add($a) }
        foreach ($p in @($params)) { if ($null -ne $p) { $argv.Add('--data-raw'); $argv.Add("$($p[0])=$([Uri]::EscapeDataString([string]$p[1]))") } }
        $argv.Add($base + $path)
        $r = Invoke-Process $script:curl $argv.ToArray() "Authorization: Bearer $token`nAccept: application/json`n" $script:withhold ($curlTimeoutSec + 15)
        $resp = if (Test-Path -LiteralPath $outFile -PathType Leaf) { Mask-Text ([IO.File]::ReadAllText($outFile, $utf8)) } else { '' }
        return (Read-HttpJson $r.code $r.err ($r.out.Trim()) $resp $shown)
    } finally { Remove-WithRetry @($outFile, $fmtFile) }
}
# 데이터 소스 프록시 Prometheus instant 질의 → @{ ok; series; error }. time=을 싣지 않는다 — 서버 시각으로 평가되고, 신선도는
#   서버가 돌려준 시료 시각으로 판정한다(r1 L5 — 클라이언트 시계 오차가 판정에 끼지 않게).
function Invoke-PromQuery([string]$dsKey, [string]$expr) {
    $path = "api/datasources/proxy/uid/$($script:ds[$dsKey].uid)/api/v1/query"
    $h = Invoke-Get $script:gUrl $path @(, @('query', $expr)) $script:gTok
    if (-not $h.ok) { return @{ ok = $false; series = @(); error = $h.error } }
    return (Read-PromVector $h.obj)
}

# ---------- 0. 게이트 ----------
$C = Get-ObservabilityContract
$grafanaIds = @('prom-1', 'prom-2', 'prom-3', 'prom-4', 'prom-5', 'prom-6', 'prom-7', 'prom-8', 'prom-9', 'prom-10', 'prom-11', 'logs-1', 'traces-1',
    'rules-1', 'rules-2', 'rules-3', 'mute-1', 'usage-1', 'usage-2')
$promIds = @($grafanaIds | Where-Object { $_.StartsWith('prom-', [StringComparison]::Ordinal) })
$dsHint = ' (set GRAFANA_PROM_UID, GRAFANA_LOGS_UID, GRAFANA_TRACES_UID and GRAFANA_USAGE_UID to skip the lookup -- VD)'
$nsHint = ' (set GRAFANA_NAMESPACE, e.g. stacks-<stack id>, to skip the lookup -- VD)'
$script:gTok = $null; $script:gUrl = $null; $script:sTok = $null
$gGate = $null
$tok = [Environment]::GetEnvironmentVariable('GRAFANA_VIEWER_TOKEN')
if ([string]::IsNullOrWhiteSpace($tok)) {
    $gGate = @('SKIP', 'GRAFANA_VIEWER_TOKEN is not set -- SKIP, not PASS (Grafana Viewer service-account token; live run with the user present -- T096 VD-7 / T102)')
} elseif (-not (Test-GrafanaToken $tok)) {
    $gGate = @('FAIL', 'GRAFANA_VIEWER_TOKEN is set but is not a Grafana service-account token (glsa_ followed by [A-Za-z0-9_]; a glc_ Cloud Access Policy token is refused) -- not sent')
} else {
    $script:secrets += $tok
    $u = [Environment]::GetEnvironmentVariable('GRAFANA_URL')
    if ($null -eq $u) { $u = $C.GrafanaUrlDefault }
    if (-not (Test-GrafanaUrl $u)) { $gGate = @('FAIL', "GRAFANA_URL is not a Grafana Cloud stack URL ($($C.GrafanaUrlPattern) -- infra/grafana/variables.tf) -- not sent") }
    else { $script:gTok = $tok; $script:gUrl = $u }
}
$sGate = $null
$stok = [Environment]::GetEnvironmentVariable('SENTRY_READ_TOKEN')
if ([string]::IsNullOrWhiteSpace($stok)) {
    $sGate = @('SKIP', 'SENTRY_READ_TOKEN is not set -- SKIP, not PASS (Sentry read-only auth token; live run -- T096 / T102)')
} elseif (-not (Test-SentryToken $stok)) {
    $sGate = @('FAIL', 'SENTRY_READ_TOKEN is set but contains whitespace or characters outside printable ASCII -- not sent')
} else {
    $script:secrets += $stok
    $sApi = [Environment]::GetEnvironmentVariable('SENTRY_API_URL'); if ($null -eq $sApi) { $sApi = $C.SentryApiDefault }
    $sOrg = [Environment]::GetEnvironmentVariable('SENTRY_ORG'); if ($null -eq $sOrg) { $sOrg = $C.SentryOrgDefault }
    $sProj = [Environment]::GetEnvironmentVariable('SENTRY_PROJECT'); if ($null -eq $sProj) { $sProj = $C.SentryProjDefault }
    if (-not (Test-SentryUrl $sApi)) { $sGate = @('FAIL', 'SENTRY_API_URL is not https://sentry.io/ or a regional https://<xx>.sentry.io/ -- not sent') }
    elseif (-not (Test-Slug $sOrg)) { $sGate = @('FAIL', 'SENTRY_ORG is not a Sentry slug ([a-z0-9][a-z0-9_-]*) -- not sent') }
    elseif (-not (Test-Slug $sProj)) { $sGate = @('FAIL', 'SENTRY_PROJECT is not a Sentry slug ([a-z0-9][a-z0-9_-]*) -- not sent') }
    else { $script:sTok = $stok }
}
$script:withhold = @(Get-WithheldEnvNames @([Environment]::GetEnvironmentVariables().Keys | ForEach-Object { [string]$_ }))
if ($null -eq $gGate -or $null -eq $sGate) {
    $envFail = $null
    $cc = Get-Command curl -CommandType Application -ErrorAction SilentlyContinue
    if ($null -eq $cc) { $envFail = @('FAIL', '[env] curl not found on PATH') }
    else {
        $script:curl = @($cc)[0].Source
        $vr = Invoke-Process $script:curl @('-q', '--version') '' $script:withhold 30
        if ($vr.code -ne 0) { $envFail = @('FAIL', "[env] 'curl -q --version' failed (exit $($vr.code)): $(Clip (First-Line $vr.err) 200)") }
        else { $cv = Get-CurlVersion $vr.out; if (-not $cv.ok) { $envFail = @('FAIL', "[env] $($cv.reason)") } }
    }
    if ($null -ne $envFail) { if ($null -eq $gGate) { $gGate = $envFail }; if ($null -eq $sGate) { $sGate = $envFail } }
}
if (($null -eq $gGate -or $null -eq $sGate) -and $script:withhold.Count -gt 0) {
    Write-Host "note: not passing $($script:withhold -join ', ') to curl (proxy / TLS trust / key-log variables would reroute or expose the token)"
}
# tasks.md(소유 과제 줄) — 결과가 빈 단언이 처음 부를 때 한 번 읽는다
$getTasks = {
    if ($null -eq $script:tasksCache) {
        try {
            if (-not (Test-Path -LiteralPath $tasksPath -PathType Leaf)) { $script:tasksCache = @{ lines = @(); error = "tasks.md is not a readable file: $tasksRel" } }
            else { $script:tasksCache = @{ lines = @([IO.File]::ReadAllText($tasksPath, [Text.UTF8Encoding]::new($false)) -split "`r?`n"); error = $null } }
        } catch { $script:tasksCache = @{ lines = @(); error = "tasks.md unreadable ($tasksRel): $(Clip (Mask-Text (([string]$_.Exception.Message).Replace($tasksPath, $tasksRel))) 200)" } }
    }
    return $script:tasksCache
}

# ---------- 1. Grafana ----------
if ($null -ne $gGate) { foreach ($id in $grafanaIds) { Write-Status $id $gGate[0] $gGate[1] } }
else {
    $script:nowS = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $stack = [regex]::Match($script:gUrl, '\Ahttps://(?<s>[a-z0-9-]+)\.').Groups['s'].Value
    # 1a. 데이터 소스 uid(r1 M2): ① GRAFANA_*_UID ② GET /api/frontend/settings의 .datasources[<이름>].uid(Viewer도 읽는다 — 1f의 네임스페이스와
    #     같은 응답이라 한 번만 부른다) ③ 거기서 못 푼 이름만 GET /api/datasources(Viewer에게 403일 수 있다). 둘 다 안 되면 두 사유를 함께 적는다.
    $dsNames = [ordered]@{ prom = "grafanacloud-$stack-prom"; logs = "grafanacloud-$stack-logs"; traces = "grafanacloud-$stack-traces"; usage = 'grafanacloud-usage' }
    $dsEnv = [ordered]@{ prom = 'GRAFANA_PROM_UID'; logs = 'GRAFANA_LOGS_UID'; traces = 'GRAFANA_TRACES_UID'; usage = 'GRAFANA_USAGE_UID' }
    $script:ds = @{}
    $need = @()
    foreach ($k in @($dsNames.Keys)) {
        $v = [Environment]::GetEnvironmentVariable($dsEnv[$k])
        if ([string]::IsNullOrWhiteSpace($v)) { $need += $k }
        elseif (Test-Uid $v) { $script:ds[$k] = @{ uid = $v; error = $null } }
        else { $script:ds[$k] = @{ uid = $null; error = "$($dsEnv[$k]) is not a data source uid (expected [A-Za-z0-9_-]{1,64}) -- not sent" } }
    }
    $nsEnv = [Environment]::GetEnvironmentVariable('GRAFANA_NAMESPACE')
    $fs = $null
    if ($need.Count -gt 0 -or [string]::IsNullOrWhiteSpace($nsEnv)) { $fs = Invoke-Get $script:gUrl 'api/frontend/settings' @() $script:gTok }
    if ($need.Count -gt 0) {
        $fromSettings = if ($fs.ok) { Resolve-DataSourcesFromSettings $fs.obj $dsNames } else { $null }
        $still = @()
        foreach ($k in $need) {
            if ($null -ne $fromSettings -and $null -eq $fromSettings[$k].error) { $script:ds[$k] = @{ uid = $fromSettings[$k].uid; error = $null } } else { $still += $k }
        }
        if ($still.Count -gt 0) {
            $h = Invoke-Get $script:gUrl 'api/datasources' @() $script:gTok
            $res = if ($h.ok) { Resolve-DataSources $h.obj $dsNames } else { $null }
            foreach ($k in $still) {
                $e1 = if ($fs.ok) { $fromSettings[$k].error } else { $fs.error }
                $e2 = if ($h.ok) { $res[$k].error } else { $h.error }
                $script:ds[$k] = if ($null -eq $e2) { @{ uid = $res[$k].uid; error = $null } } else { @{ uid = $null; error = "$e1; $e2$dsHint" } }
            }
        }
    }
    # alert-rules.json(T099) — absent() 입력과 CnpgBackupStale 지표를 여기서 읽는다
    $rulesDoc = $null; $rulesErr = $null
    try { $rulesDoc = [IO.File]::ReadAllText($rulesPath, [Text.UTF8Encoding]::new($false)) | ConvertFrom-Json -Depth 20 }
    catch { $rulesErr = Clip (Mask-Text (([string]$_.Exception.Message).Replace($rulesPath, $rulesRel))) 200 }
    if ($null -eq $rulesErr -and $null -eq $rulesDoc) { $rulesErr = "$rulesRel is empty" }   # 빈 파일은 ConvertFrom-Json이 오류 없이 $null을 낸다

    # 1b. Prometheus(prom-1 … prom-11 · obs pvc-1)
    if ($null -ne $script:ds.prom.error) {
        foreach ($id in $promIds) { Fail $id $script:ds.prom.error }
        Obs 'pvc-1' "not recorded -- $($script:ds.prom.error)"
    } else {
        $r1 = Invoke-PromQuery 'prom' "count($($C.AllocSelector))"
        $r1n = Invoke-PromQuery 'prom' $C.AllocNodesQuery
        Invoke-Check 'prom-1' { Test-NodeAllocatable $r1 $r1n $C $C.Owners.prom $getTasks }
        $ab = if ($null -ne $rulesErr) { @{ ok = $false; selectors = @(); error = $rulesErr } } else { Get-AbsentSelectors $rulesDoc }
        if (-not $ab.ok) { for ($i = 0; $i -lt 6; $i++) { Fail "prom-$($i + 2)" "cannot derive the MetricsAbsent absent() inputs from ${rulesRel}: $($ab.error)" } }
        else {
            for ($i = 0; $i -lt 6; $i++) {
                $sel = [string]$ab.selectors[$i]
                $ri = Invoke-PromQuery 'prom' "count($sel)"
                Invoke-Check "prom-$($i + 2)" { Test-SeriesPresent $ri $sel 0 " -- MetricsAbsent input $($i + 1)/6" $C.Owners.prom $getTasks }
            }
        }
        $r8 = @{}
        foreach ($m in $C.OutboxSelectors) { $r8[$m] = Invoke-PromQuery 'prom' "count($m)" }
        Invoke-Check 'prom-8' { Test-OutboxPresent $r8 $C $C.Owners.prom $getTasks }
        $r9 = Invoke-PromQuery 'prom' $C.BackupSelector
        Invoke-Check 'prom-9' { Test-PlatformBackup $r9 $C $C.Owners.prom $getTasks }
        $rj = @(foreach ($q in $C.JoinQueries) { Invoke-PromQuery 'prom' $q })
        Invoke-Check 'prom-10' { Test-NodeJoin $rj $C $C.Owners.prom $getTasks }
        $cm = if ($null -ne $rulesErr) { @{ ok = $false; metric = $null; error = $rulesErr } } else { Get-CnpgAlertMetric $rulesDoc }
        if (-not $cm.ok) { Fail 'prom-11' "cannot read the CnpgBackupStale metric from ${rulesRel}: $($cm.error)" }
        else {
            $byMetric = @{}
            foreach ($m in $C.CnpgMetrics) { $byMetric[$m] = Invoke-PromQuery 'prom' $m }
            Invoke-Check 'prom-11' { Test-CnpgBackup $byMetric $cm.metric $C $C.Owners.prom $getTasks }
        }
        $rp = Invoke-PromQuery 'prom' $C.PvcQuery
        $pv = Get-SingleValue $rp $C.PvcQuery
        $pvNote = '(record only -- PvcUsageHigh input; 0 = local-path volumes report no kubelet volume stats, accepted gap DJ-T096-2: NodeDiskLow covers the node root FS)'
        if (Eq $pv.kind 'error') { Obs 'pvc-1' "not recorded -- $($pv.error)" }
        else { Obs 'pvc-1' "$($C.PvcQuery) = $(if (Eq $pv.kind 'empty') { '0' } else { Format-Count $pv.n }) $pvNote" }
    }

    # 1c. Loki(logs-1)
    if ($null -ne $script:ds.logs.error) { Fail 'logs-1' $script:ds.logs.error }
    else {
        $path = "api/datasources/proxy/uid/$($script:ds.logs.uid)/loki/api/v1/query_range"
        $h = Invoke-Get $script:gUrl $path @(@('query', $C.LokiSelector), @('start', "$($script:nowS - $C.LokiWindowSec)000000000"), @('end', "$($script:nowS)000000000"), @('limit', '1'), @('direction', 'backward')) $script:gTok
        $rl = if ($h.ok) { Read-LokiStreams $h.obj } else { @{ ok = $false; n = 0; error = $h.error } }
        Invoke-Check 'logs-1' { Test-LokiResult $rl $C $C.Owners.logs $getTasks }
    }

    # 1d. Tempo(traces-1 · obs traces-prod)
    if ($null -ne $script:ds.traces.error) {
        Fail 'traces-1' $script:ds.traces.error
        Obs 'traces-prod' "not recorded -- $($script:ds.traces.error)"
    } else {
        $path = "api/datasources/proxy/uid/$($script:ds.traces.uid)/api/search"
        $tw = @(@('start', "$($script:nowS - $C.TempoWindowSec)"), @('end', "$($script:nowS)"), @('limit', "$($C.TempoLimit)"))
        $h = Invoke-Get $script:gUrl $path (@(, @('q', $C.TempoQuery)) + $tw) $script:gTok
        $rt = if ($h.ok) { Read-TempoSearch $h.obj } else { @{ ok = $false; n = 0; error = $h.error } }
        Invoke-Check 'traces-1' { Test-TempoResult $rt $C $C.Owners.traces $getTasks }
        $h = Invoke-Get $script:gUrl $path (@(, @('q', $C.TempoProdQuery)) + $tw) $script:gTok
        $rtp = if ($h.ok) { Read-TempoSearch $h.obj } else { @{ ok = $false; n = 0; error = $h.error } }
        if ($rtp.ok) { Obs 'traces-prod' "$($C.TempoProdQuery): $($rtp.n) trace(s) in the last $(Format-Count ([decimal]$C.TempoWindowSec / 3600)) h (record only -- prod OTLP export starts after G-PR4)" }
        else { Obs 'traces-prod' "not recorded -- $($rtp.error)" }
    }

    # 1e. 알림 규칙(rules-1 … rules-3)
    $h = Invoke-Get $script:gUrl 'api/prometheus/grafana/api/v1/rules' @() $script:gTok
    $rg = if ($h.ok) { Read-RuleGroups $h.obj } else { @{ ok = $false; groups = @(); error = $h.error } }
    if (-not $rg.ok) { foreach ($id in @('rules-1', 'rules-2', 'rules-3')) { Fail $id $rg.error } }
    else {
        $groups = @($rg.groups | Where-Object { Eq ([string](Prop $_ 'name')) $C.RuleGroup })
        if ($groups.Count -eq 0) {
            foreach ($id in @('rules-1', 'rules-2', 'rules-3')) { Invoke-Check $id { Resolve-EmptyResult "rule group $($C.RuleGroup) not found -- 0 of $($C.RuleNames.Count) rules" $C.Owners.rules $getTasks } }
        } elseif ($groups.Count -gt 1) {
            foreach ($id in @('rules-1', 'rules-2', 'rules-3')) { Fail $id "$($groups.Count) rule groups named $($C.RuleGroup) (expected exactly 1)" }
        } else {
            $g = $groups[0]
            Invoke-Check 'rules-1' { Test-RuleNames $g $C.RuleNames $C.RuleGroup }
            Invoke-Check 'rules-2' { Test-RunbookUrls $g $C.RuleNames $C.RunbookPrefix }
            Invoke-Check 'rules-3' { Test-RuleStates $g $C.RuleNames }
        }
    }

    # 1f. mute timing(mute-1) — 네임스페이스: GRAFANA_NAMESPACE → 없으면 1a에서 받은 GET /api/frontend/settings의 namespace(다시 부르지 않는다).
    #     네임스페이스는 URL 경로 조각이 되므로 default · stacks-<n> · org-<n>만 받는다(r1 B7).
    $ns = $null; $nsErr = $null
    if (-not [string]::IsNullOrWhiteSpace($nsEnv)) {
        if (Test-ApiNamespace $nsEnv) { $ns = $nsEnv } else { $nsErr = 'GRAFANA_NAMESPACE is not a Grafana API namespace (default, stacks-<n> or org-<n>) -- not sent' }
    } elseif (-not $fs.ok) { $nsErr = "$($fs.error)$nsHint" }
    else {
        $v = [string](Prop $fs.obj 'namespace')
        if (Test-ApiNamespace $v) { $ns = $v } else { $nsErr = "[env] GET /api/frontend/settings has no usable namespace$nsHint" }
    }
    if ($null -ne $nsErr) { Fail 'mute-1' $nsErr }
    else {
        $h = Invoke-Get $script:gUrl ([string]::Format($C.TimeIntervalsPath, $ns)) @() $script:gTok
        $ti = if ($h.ok) { Read-TimeIntervals $h.obj } else { @{ ok = $false; items = @(); error = $h.error } }
        if (-not $ti.ok) { Fail 'mute-1' $ti.error }
        else {
            $items = @($ti.items)
            Invoke-Check 'mute-1' { Test-MuteTiming $items $C $ns $C.Owners.mute $getTasks }
        }
    }

    # 1g. 사용량(usage-1 · usage-2 · obs usage-names)
    if ($null -ne $script:ds.usage.error) {
        Fail 'usage-1' $script:ds.usage.error; Fail 'usage-2' $script:ds.usage.error
        Obs 'usage-names' "not recorded -- $($script:ds.usage.error)"
    } else {
        $ru = Invoke-PromQuery 'usage' $C.ActiveSeriesQuery
        Invoke-Check 'usage-1' { Test-ActiveSeries $ru $C $C.Owners.usage $getTasks }
        $rLogs = Invoke-PromQuery 'usage' "sum(avg_over_time($($C.UsageLogsMetric)[$($C.UsageWindow)])) * $($C.UsageWindowSec)"
        $rTr = Invoke-PromQuery 'usage' "sum(avg_over_time($($C.UsageTracesMetric)[$($C.UsageWindow)])) * $($C.UsageWindowSec)"
        Invoke-Check 'usage-2' { Test-IngestBytes $rLogs $rTr $C $C.Owners.usage $getTasks }
        $rn = Invoke-PromQuery 'usage' $C.UsageNamesQuery
        if (-not $rn.ok) { Obs 'usage-names' "not recorded -- $($rn.error)" }
        else {
            $nl = [Collections.Generic.List[string]]::new()
            foreach ($s in @($rn.series)) { $x = Get-Label $s '__name__'; if ($x.Length -gt 0 -and -not $nl.Contains($x)) { $nl.Add($x) } }
            $nl.Sort([StringComparer]::Ordinal)
            # r3 리뷰(2026-12-16): ordinal 정렬로 instance 이름이 앞에 온다 — 600자에서 자르면 뒤쪽 logs · traces 이름(DJ-T096-4)이 사라지므로
            #   이 줄만 UsageNamesMaxChars(4000)까지 싣는다. 넘치면 Clip이 '...'를 붙여 잘린 것이 보인다. 'not recorded' 줄은 기본 600 그대로.
            Obs 'usage-names' "$(if ($nl.Count -gt 0) { $nl.ToArray() -join ', ' } else { '(none)' }) (usage metrics visible to this token -- VD DJ-T096-4)" $C.UsageNamesMaxChars
        }
    }
}

# ---------- 2. Sentry ----------
if ($null -ne $sGate) { Write-Status 'sentry-1' $sGate[0] $sGate[1] }
else {
    $path = "api/0/projects/$sOrg/$sProj/events/"
    $h = Invoke-Get $sApi $path @(, @('statsPeriod', $C.SentryPeriod)) $script:sTok
    if (-not $h.ok) { Fail 'sentry-1' $h.error }
    else { Invoke-Check 'sentry-1' { Test-SentryEvents $h.obj "$sOrg/$sProj" $C.Owners.sentry $getTasks } }
}
$script:secrets = @(); $script:gTok = $null; $script:sTok = $null   # 메모리에서 지운다(이후 코드가 쓰지 않게)

# ---------- 요약 ----------
Write-Host ''
Write-Host "$script:pass passed, $script:fail failed, $script:skip skipped"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }
