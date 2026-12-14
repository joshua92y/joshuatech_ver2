# tests/platform/ram-budget.tests.ps1 — US7 노드 RAM 예산(SC-005) · 상위 pod · requests 합계 · 배치 단언 · OCI 비용/예산(SC-009) (T097, test-first)
# Run (러너 모드 — tests/platform/run-platform-tests.ps1이 인자 없이 호출한다):
#     $env:KUBECONFIG=<agent-view 토큰 kubeconfig>; pwsh -NoProfile -File tests/platform/ram-budget.tests.ps1
#     → kubectl top 표본 1회(대기 없음)로 예산 · requests · 상위 pod · 배치 · OCI를 판정한다. ram-report.md는 쓰지 않는다(ram-0 · report-1 SKIP)
#       대신 커밋된 ram-report.md(T101 산출물)를 report-0이 판정한다 — T101 전에는 `FAIL report-0: [gate] until T101 (…)`(빨강 관찰 — 아래).
#       다른 플랫폼 테스트를 20분 붙잡지 않기 위한 모드다(reboot.tests.ps1의 평상시 모드와 같은 이유).
# Run (측정 — 운영자 또는 tester, T101):
#     pwsh -NoProfile -File tests/platform/ram-budget.tests.ps1 -Measure
#     → `kubectl top nodes` · `kubectl top pods -A --sort-by=memory`를 600 s 간격으로 3회(앞 표본 시작 + 600 s — 대기는 Wait-UntilDue가
#       시계 ≥ due를 다시 확인하며 끝내므로 잠이 일찍 깨도 간격 ≥ 600 s다, 리뷰 N1) → 판정 +
#       specs/003-platform-foundation/ram-report.md 표를 통째로 다시 쓴다(약 20분). 노드 표본이 하나라도 비면 보고를 쓰지 않는다(이전 파일 보존).
# Exit 0 = FAIL 0(PASS/SKIP만), 1 = FAIL ≥ 1. 외부 프레임워크 없음(tests/platform/cluster.tests.ps1과 같은 자체 완결 구조 — 러너는 flat 발견).
# 출력: 항목별 `PASS|FAIL|SKIP <id>: …` 한 줄, 진행 줄 `sample k/N at <UTC>` · `waiting …`, 마지막 줄 `N passed, N failed, N skipped`.
#
# 단위(plan Constraints · A14 · SC-005): `kubectl top`의 MEMORY(bytes)는 언제나 `<정수>Mi`다 — Mi ÷ 1024 = GiB. 다른 단위 · `<unknown>`은 형식 계약
#   위반으로 그 표본을 버린다(fail closed). 표시는 소수 둘째 자리(MidpointRounding.AwayFromZero)이고 판정은 반올림 전 값이다 — 그래서 FAIL 줄에는
#   Mi 원값을 함께 적는다(9217Mi는 9.00으로 보이지만 9 GiB를 넘는다). 예산은 표본마다 판정한다(한 표본이라도 넘으면 FAIL — 평균과 최대는 기록).
#   spec SC-005의 「10분 평균 × 3회」와 과제 문면 「10분 간격 3회」 가운데 과제 문면을 따른다(quickstart US7의 `for i in 1 2 3; … sleep 600` 루프와 같다).
#
# 접근 계약(contracts/hostnames-and-access.md §에이전트 자격 · plan A12):
#   - 클러스터: `$env:KUBECONFIG`(SA agent-view 단기 토큰)만. 미설정 · 경로 목록 · 파일 없음 · kubectl 부재 · whoami ≠ agent-view는 전부 FAIL(fail closed).
#     모든 kubectl 호출에 --kubeconfig · --request-timeout=30s를 명시한다. 동사는 auth whoami · get · top뿐이다(변경 동사 0).
#   - requests 합계는 Prometheus를 부르지 않는다: 과제 문면의 `kube_pod_container_resource_requests{resource="memory"}`(kube-state-metrics — 컨테이너
#     하나당 한 시계열)를 노드별로 더한 값과 정의가 같은 합을 API(`kubectl get pods -A`)의 `spec.containers[].resources.requests.memory`에서 계산한다.
#     KSM은 종료된 pod도 내보내지만 노드 RAM을 쥐지 않으므로 phase Succeeded · Failed는 뺀다(쿼리의 phase 필터와 같다). 스케줄 전 pod(nodeName 없음)는
#     어느 노드에도 넣지 않고 수만 센다. memory request가 없는 컨테이너는 0(KSM 시계열 없음)이다. 네이티브 사이드카(`spec.initContainers`의
#     restartPolicy: Always — 예: CNPG 인스턴스의 plugin-barman-cloud)는 KSM이 kube_pod_init_container_resource_requests로 따로 내므로 별도 열이다.
#   - OCI: 읽기 전용 사용자 svc-verify의 세션 토큰(1 h)만 — `--profile svc-verify --auth security_token`(OCI_CLI_AUTH 값과 무관하게 명시). 운영자 자격이라
#     다음이면 oci-1..3을 SKIP한다(PASS 아님): JT_OCI_TENANCY_OCID 미설정 · oci CLI 없음 · `oci --profile svc-verify session validate --local`(로컬 만료 확인 —
#     네트워크 0)이 세션 부재 · 만료로 끝남 — exit 1이고 stderr의 한 줄이 oci_cli/cli_session.py validate의 문구 셋 가운데 하나일 때만
#     ('Session has expired' · "ERROR: No security_token_file was found in config for profile: svc-verify" · "ERROR: 'security_token_file' not found: …").
#     그 밖의 0이 아닌 종료(사용법 오류 exit 2 — `--local`을 모르는 판 · 프로필 없음 · 설정 파일 없음 · 시작 실패 · 시간 초과)는 자격 부재가 아니라 환경
#     오류라 oci-1..3 `[env] … FAIL`이다(Resolve-OciSessionGate). 형식이 틀린 테넌시 값은 FAIL이고(값은 출력하지 않는다) 그 밖의 조회 실패 · 기준 위반도 FAIL이다. 호출은 읽기 넷뿐:
#       session validate --local · usage-api usage-summary request-summarized-usages(--tenant-id · 당월 1일 00:00Z ~ 다음 달 1일 · MONTHLY · COST ·
#       --group-by ["service"] — quickstart US7 문면) · budgets budget budget list(--compartment-id = 테넌시 · --target-type ALL · --all) ·
#       budgets budget alert-rule list(--budget-id · --all). 명령 꼴은 OCI CLI 3.91.0 실측(2026-12-14 첫 라이브 실행 — 「budgets budget list」는
#       `No such command 'list'` exit 2): 그룹 budgets 아래 budget 그룹이 다시 budget · alert-rule 하위 그룹을 둔다(quickstart · tasks 문면의
#       「budgets budget list」는 옛 꼴 — quickstart는 보정 · tasks.md는 문면 그대로).
#     Windows oci.exe는 키 파일 권한 검사를 Windows PowerShell 5.1로 한다 — 자식 환경의 PSModulePath에서 pwsh 7 경로($PSHOME)를 뺀다(이 프로세스의
#     환경은 바꾸지 않는다). stdin은 즉시 닫는다(세션 만료 재인증 프롬프트가 EOF로 끝나 브라우저가 열리지 않는다).
#     검증 후 결정(VD — 첫 운영자 실행에서 확인): 미래 시각을 끝으로 둔 MONTHLY 범위를 usage-api가 받는지 · Compute 행의 금액 키(computed-amount) ·
#     A1 두 대가 당월 Compute 행을 반드시 만드는지(없으면 FAIL로 드러난다).
#   - 출력 마스킹: kubeconfig 경로 → <KUBECONFIG>, 테넌시 OCID → <tenancy>, 예산 OCID → <budget-ocid>, 홈 디렉터리 → ~ (ordinal).
#     ram-report.md는 공개 저장소에 커밋되므로 OCID · 개인 경로 · 토큰이 들어가지 않는다(노드 · pod 이름과 수치만).
#   - 자식 프로세스는 ProcessStartInfo(ArgumentList — JSON 인자 인용 보존)로 띄우고 시간 상한을 넘기면 트리째 종료한다. 임시 파일 없음
#     (보고서만 같은 디렉터리의 `ram-report.md.tmp-<guid>`에 쓴 뒤 교체 — 실패하면 지운다).
#
# 단언(16 = gate 3 + ram 5 + place 3 + oci 3 + report 2):
#   gate-1..3  kubectl 존재 · KUBECONFIG 단일 파일 · whoami = system:serviceaccount:kube-system:agent-view
#   ram-0      (-Measure) 표본 3개가 모두 노드 값을 가졌고 앞 표본 시작에서 간격 이상 떨어졌다(Wait-UntilDue가 보장 — 그래도 판정은 한다) ·
#              시험용 간격 손잡이가 적용되면 FAIL
#              ('harness interval override -- not an SC-005 measurement') · 러너 모드는 SKIP
#   ram-1      노드 A(role=platform) ≤ 9 GiB — 표본마다          ram-2   노드 B(role=data) ≤ 8 GiB — 표본마다
#   ram-3      노드별 memory requests 합계(위 정의 · plan A14 기준 A ≈ 8.6 · B ≈ 3.6 GiB 병기) — 계산 불가(조회 실패 · 해석 불가 · 모르는 노드)면 FAIL
#   ram-4      상위 pod 5개(표본 최대값 순 · 동률은 ns/name ordinal) — 표본 하나라도 읽을 수 없거나 pod가 5개 미만이면 FAIL
#   place-1    cert-manager · cert-manager-cainjector · cert-manager-webhook(ns cert-manager, T042)   place-2  cnpg-cloudnative-pg(ns cnpg-system, T052)
#   place-3    plugin-barman-cloud(ns cnpg-system, T052) — Deployment 존재 · selector가 matchLabels만 · 템플릿 nodeSelector role=data ·
#              selector에 맞는 종료되지 않은 pod ≥ 1 · 그 pod 전부 spec.nodeName = 노드 B(plan A14 — 우연한 배치로 PASS하지 않도록 nodeSelector도 본다)
#   oci-1      당월 Compute(usage-api COST · service = Compute 행 합 · 통화 SGD) ≤ 3 SGD
#   oci-2      예산 정확히 1개 · amount 35 · reset-period MONTHLY · ACTIVE · alert-rule-count 4
#   oci-3      알림 규칙 = {ACTUAL 10 · ACTUAL 50 · ACTUAL 100 · FORECAST 100}(중복 없음) · 전부 PERCENTAGE · ACTIVE(infra/oci/budget.tf)
#   report-1   (-Measure) ram-report.md를 썼다 · 러너 모드는 SKIP
#   report-0   (두 모드 — report-1 뒤) specs/003-platform-foundation/ram-report.md(T101 산출물)가 SC-005 측정이다(Test-RamReport): 제목 줄 ·
#              '- 표본: 3회 · 간격 ≥ 600 s' 머리 줄 정확히 1 · 손잡이 배너(RAM_BUDGET_TESTS_INTERVAL_SEC) 없음 · '표본 시각(UTC):' 줄 정확히 1(1..3 순서 ·
#              Format-Utc 꼴) · 연속 표본 간격 ≥ 600 s. 유효하면 PASS이고 과제 상태를 보지 않는다(cluster.tests.ps1의 「Job이 있으면 과제 상태는 보지
#              않는다」와 같다). 없거나 · 읽을 수 없거나 · 어긋나면 그때만 tasks.md의 소유 과제 T101 줄(정확히 1줄 — Get-TaskLineState)을 본다:
#                미체크 → `FAIL report-0: [gate] until T101 (<사유> -- …; T101 unchecked in tasks.md)` — 실패로 센다(identity.tests.ps1의 [gate] =
#                         구현 부재 · 올바른 이유의 빨강과 같은 셈 — 헌법 II 빨강 관찰. PASS도 SKIP도 아니다)
#                체크   → `FAIL report-0: T101 is checked in tasks.md but <사유>`
#                tasks.md를 읽지 못함 · T101 줄 ≠ 1 → FAIL(`…, and the state of T101 is unknown: …` · `…, and tasks.md has N task line(s) …`)
#              클러스터가 필요 없다(파일 판정 — 클러스터 게이트 실패와 무관하게 돈다). -Measure에서는 이번 실행이 쓴(또는 남긴) 파일을 판정한다 —
#              쓰는 쪽(Format-Report)과 읽는 쪽(Test-RamReport)이 어긋나면 T101 실행에서 바로 드러난다. 손잡이 실행의 보고는 배너 때문에 늘 거부된다.
#   오늘 기대(T101 전 · 보고 없음 · OCI 자격 없음 · RAM 예산 안 — 추론): 러너 모드 끝 줄 `10 passed, 1 failed, 5 skipped` · exit 1
#     (FAIL = report-0 [gate] 하나). 그 밖의 FAIL(게이트 · 예산 · 배치)은 「잘못된 이유의 빨강」이라 T101 빨강 증거로 쓰지 않는다.
#
# 시험용 손잡이(tests/scripts/ram-budget-tests.tests.ps1 전용 — 줄이기만 가능, -Measure에서만 읽는다): 환경 변수 RAM_BUDGET_TESTS_INTERVAL_SEC.
#   정수 0..599일 때만 적용하고 'note: … applied (harness knob …)' 줄을 낸다. 적용되면 ram-0은 FAIL이다(표본이 멀쩡해도 — 줄인 간격은 SC-005 증거가
#   아니고, 운영자 · tester 셸에 남은 변수가 PASS 증거를 만들면 안 된다: 리뷰 F2). 보고서는 그대로 쓰되 머리에 배너가 남고 report-0이 그 보고를
#   거부한다. 그 밖의 값은 'note: … ignored …' 줄을 내고 600 s를 쓴다. 실제 측정에서는 설정하지 않는다.
param([switch]$Measure)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false   # 자식 프로세스의 0이 아닌 종료 코드를 예외로 바꾸지 않는다
$script:pass = 0
$script:fail = 0
$script:skip = 0
$script:clusterReason = $null      # $null = 게이트 통과; 문자열이면 모든 클러스터 단언이 그 사유로 FAIL
$script:kubectl = $null            # kubectl 실행 파일 경로(게이트 1)
$script:kubeconfig = $null         # $env:KUBECONFIG(게이트 2)
$script:ociExe = $null             # oci 실행 파일 경로(OCI 게이트)
$script:tenancy = $null            # 테넌시 OCID(마스킹 대상 — 형식 검사를 통과한 뒤에만 채운다)
$script:budgetOcids = @()          # 예산 OCID(마스킹 대상)
$script:results = [Collections.Generic.List[object]]::new()   # 보고서 판정 표(id · status · detail)

$expectedUser = 'system:serviceaccount:kube-system:agent-view'
$nodeBudgetGiB = @{ platform = [decimal]9; data = [decimal]8 }   # SC-005
$planRequestsGiB = @{ platform = '8.6'; data = '3.6' }           # plan A14 requests 추정(표시 전용)
$measureSamples = 3
$measureIntervalSec = 600
$topPodCount = 5
$placementRole = 'data'
$placementTargets = @(
    @{ id = 'place-1'; deployments = @('cert-manager/cert-manager', 'cert-manager/cert-manager-cainjector', 'cert-manager/cert-manager-webhook') }
    @{ id = 'place-2'; deployments = @('cnpg-system/cnpg-cloudnative-pg') }
    @{ id = 'place-3'; deployments = @('cnpg-system/plugin-barman-cloud') }
)
$ociProfile = 'svc-verify'
$reportRel = 'specs/003-platform-foundation/ram-report.md'
$reportPath = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../specs/003-platform-foundation/ram-report.md'))
$reportOwnerTask = 'T101'          # report-0 소유 과제(ram-report.md를 측정 · 커밋하는 과제)
$tasksRel = 'specs/003-platform-foundation/tasks.md'
$tasksPath = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../specs/003-platform-foundation/tasks.md'))
$ci = [Globalization.CultureInfo]::InvariantCulture

# ---------- 결과 헬퍼 ----------
function Clip([string]$s, [int]$max = 1000) {
    if ($null -eq $s) { return '' }
    $s = (($s -replace "`r`n", ' ') -replace "`n", ' ') -replace "`r", ' '
    if ($s.Length -gt $max) { return $s.Substring(0, $max) + '...' } else { return $s }
}
function Write-Result([string]$status, [string]$id, [string]$detail) {
    $d = Clip $detail
    $script:results.Add(@{ id = $id; status = $status; detail = $d })
    Write-Host "$status ${id}: $d"
}
function Pass([string]$id, [string]$detail) { $script:pass++; Write-Result 'PASS' $id $detail }
function Fail([string]$id, [string]$detail) { $script:fail++; Write-Result 'FAIL' $id $detail }
function Skip([string]$id, [string]$detail) { $script:skip++; Write-Result 'SKIP' $id $detail }
function Write-Status([string]$id, $pair) {
    switch ([string]$pair[0]) { 'PASS' { Pass $id ([string]$pair[1]) } 'SKIP' { Skip $id ([string]$pair[1]) } default { Fail $id ([string]$pair[1]) } }
}
# 클러스터 단언 래퍼: 게이트 실패면 사유와 함께 FAIL(fail closed). $body는 @('PASS'|'FAIL'|'SKIP', detail)을 돌려준다. 예외는 FAIL이다.
function ClusterAssert([string]$id, [scriptblock]$body) {
    if ($null -ne $script:clusterReason) { Fail $id "cluster unavailable ($script:clusterReason)"; return }
    $st = 'FAIL'; $dt = ''
    try {
        $res = @(& $body)
        if ($res.Count -lt 2) { throw "assertion body returned $($res.Count) value(s), expected (status, detail)" }
        $st = [string]$res[$res.Count - 2]; $dt = [string]$res[$res.Count - 1]
    } catch { $st = 'FAIL'; $dt = "unhandled $($_.Exception.GetType().Name): $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }
    Write-Status $id @($st, $dt)
}

# ---------- 문자열 · 집합 · JSON 접근(전부 ordinal) ----------
function Eq([string]$a, [string]$b) { return [string]::Equals($a, $b, [StringComparison]::Ordinal) }
function SortOrd($arr) {
    $l = [Collections.Generic.List[string]]::new()
    foreach ($x in @($arr)) { if ($null -ne $x) { $l.Add([string]$x) } }
    $l.Sort([StringComparer]::Ordinal)
    return @($l.ToArray())
}
function Prop($obj, [string]$name) {
    if ($null -eq $obj) { return $null }
    if ($obj -is [Collections.IDictionary]) { foreach ($k in $obj.Keys) { if (Eq "$k" $name) { return $obj[$k] } }; return $null }
    foreach ($p in $obj.PSObject.Properties) { if (Eq $p.Name $name) { return $p.Value } }
    return $null
}
# 속성이 있는가(값이 빈 배열 · $null이어도 $true) — 빈 배열은 함수 반환에서 $null로 풀리므로 Prop만으로는 「없음」과 구별되지 않는다
function Has-Prop($obj, [string]$name) {
    if ($null -eq $obj) { return $false }
    if ($obj -is [Collections.IDictionary]) { foreach ($k in $obj.Keys) { if (Eq "$k" $name) { return $true } }; return $false }
    foreach ($p in $obj.PSObject.Properties) { if (Eq $p.Name $name) { return $true } }
    return $false
}
function PropPath($obj, [string[]]$path) { $cur = $obj; foreach ($n in $path) { $cur = Prop $cur $n; if ($null -eq $cur) { return $null } }; return $cur }
function PropArr($obj, [string[]]$path) { $v = PropPath $obj $path; if ($null -eq $v) { return @() }; return @($v) }
function PropNames($obj) {
    if ($null -eq $obj) { return @() }
    if ($obj -is [Collections.IDictionary]) { return @($obj.Keys | ForEach-Object { "$_" }) }
    return @($obj.PSObject.Properties | ForEach-Object { $_.Name })
}
function Items($listObj) { return @(PropArr $listObj @('items')) }
function Name($obj) { return [string](PropPath $obj @('metadata', 'name')) }
function Ns($obj) { return [string](PropPath $obj @('metadata', 'namespace')) }
function Label($obj, [string]$key) { $v = PropPath $obj @('metadata', 'labels', $key); if ($null -eq $v) { return $null }; return [string]$v }
function First-Line([string]$s) { if ([string]::IsNullOrEmpty($s)) { return '' }; return (($s -replace "`r", '') -split "`n" | Where-Object { $_.Trim().Length -gt 0 } | Select-Object -First 1) }
# 숫자 · 숫자 문자열 → [decimal](불가 = $null)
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
function Format-Amount([decimal]$d) { return $d.ToString('0.####', [Globalization.CultureInfo]::InvariantCulture) }
# 바이트 → GiB 표시(소수 둘째 자리 · 0.5는 0에서 먼 쪽으로)
function Format-GiB([decimal]$bytes) {
    return ([Math]::Round($bytes / [decimal]1073741824, 2, [MidpointRounding]::AwayFromZero)).ToString('0.00', [Globalization.CultureInfo]::InvariantCulture)
}
function Format-Utc([DateTime]$t) { return $t.ToUniversalTime().ToString("yyyy-MM-dd'T'HH:mm:ss.fff'Z'", [Globalization.CultureInfo]::InvariantCulture) }
# Markdown 표 칸: | 이스케이프 · 줄바꿈 평탄화
function Format-MdCell([string]$s) {
    if ($null -eq $s) { return '' }
    return ((($s -replace "`r`n", ' ') -replace "`n", ' ') -replace "`r", ' ').Replace('|', '\|')
}

# ---------- 출력 마스킹(ordinal; \ 와 / 두 표기) ----------
function Mask-Text([string]$s) {
    if ([string]::IsNullOrEmpty($s)) { return $s }
    $pairs = @()
    foreach ($kc in @($script:kubeconfig, $env:KUBECONFIG)) { if (-not [string]::IsNullOrWhiteSpace($kc)) { $pairs += , @($kc, '<KUBECONFIG>') } }
    if (-not [string]::IsNullOrWhiteSpace($script:tenancy)) { $pairs += , @($script:tenancy, '<tenancy>') }
    foreach ($b in @($script:budgetOcids)) { if (-not [string]::IsNullOrWhiteSpace($b)) { $pairs += , @($b, '<budget-ocid>') } }
    foreach ($h in @($HOME, $env:USERPROFILE)) { if (-not [string]::IsNullOrWhiteSpace($h)) { $pairs += , @($h, '~') } }
    foreach ($p in $pairs) {
        $s = $s.Replace([string]$p[0], [string]$p[1], [StringComparison]::Ordinal)
        $s = $s.Replace(([string]$p[0]).Replace('\', '/'), [string]$p[1], [StringComparison]::Ordinal)
    }
    return $s
}

# ---------- 자식 프로세스(ArgumentList · stdin 즉시 닫음 · 시간 상한 · 출력 마스킹) ----------
function Invoke-Process([string]$exe, [string[]]$argv, [hashtable]$envSet = @{}, [int]$timeoutSec = 60) {
    $utf8 = [Text.UTF8Encoding]::new($false)
    $psi = [Diagnostics.ProcessStartInfo]::new($exe)
    foreach ($a in @($argv)) { $psi.ArgumentList.Add([string]$a) }
    $psi.UseShellExecute = $false
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = $utf8
    $psi.StandardErrorEncoding = $utf8
    foreach ($k in @($envSet.Keys)) { if ($null -eq $envSet[$k]) { [void]$psi.Environment.Remove([string]$k) } else { $psi.Environment[[string]$k] = [string]$envSet[$k] } }
    $out = ''; $err = ''; $code = -1; $p = $null
    try {
        $p = [Diagnostics.Process]::Start($psi)
        $ot = $p.StandardOutput.ReadToEndAsync()
        $et = $p.StandardError.ReadToEndAsync()
        try { $p.StandardInput.Close() } catch { }
        $timedOut = -not $p.WaitForExit($timeoutSec * 1000)
        if ($timedOut) { try { $p.Kill($true) } catch { }; [void]$p.WaitForExit(5000) } else { $p.WaitForExit() }
        [void]$ot.Wait(10000); [void]$et.Wait(10000)
        $out = if ($ot.IsCompleted) { $ot.Result } else { '' }
        $err = if ($et.IsCompleted) { $et.Result } else { '' }
        $code = if ($timedOut) { -1 } else { $p.ExitCode }
        if ($timedOut) { $err = "timed out after ${timeoutSec}s (process tree killed). $err" }
    } catch {
        # .NET 시작 실패 문구에는 실행 파일 전체 경로와 작업 디렉터리가 들어간다 — 파일 이름 · <cwd>로 바꾼다(이 줄은 [env] FAIL 근거로 출력 · 보고서에 실린다)
        $msg = [string]$_.Exception.Message
        if (-not [string]::IsNullOrEmpty($exe)) { $msg = $msg.Replace($exe, [IO.Path]::GetFileName($exe), [StringComparison]::OrdinalIgnoreCase) }
        if (-not [string]::IsNullOrEmpty([Environment]::CurrentDirectory)) { $msg = $msg.Replace([Environment]::CurrentDirectory, '<cwd>', [StringComparison]::OrdinalIgnoreCase) }
        $err = "could not start $([IO.Path]::GetFileName($exe)): $msg"; $code = -1
    }
    finally { if ($null -ne $p) { $p.Dispose() } }
    return @{ out = (Mask-Text $out); err = (Mask-Text $err.Trim()); code = $code }
}
function Format-NativeError([string]$what, $r) { return "$what failed (exit $($r.code)): $(Clip ((([string]$r.err) + ' ' + ([string]$r.out)).Trim()) 300)" }
function Invoke-Kubectl([string[]]$kArgs) {
    return Invoke-Process $script:kubectl (@("--kubeconfig=$script:kubeconfig", '--request-timeout=30s') + @($kArgs)) @{} 60
}
function ConvertFrom-JsonStrict([string]$text, [string]$what) {
    if ([string]::IsNullOrWhiteSpace($text)) { throw "empty output from $what (expected JSON)" }
    try { return ($text | ConvertFrom-Json -Depth 64) } catch { throw "JSON parse failed for ${what}: $($_.Exception.Message)" }
}
# 목록 조회(-o json) → @{ ok; obj; error } (예외 대신 사유 — 여러 단언이 같은 결과를 쓴다)
function Get-KubeJson([string[]]$kArgs, [string]$what) {
    $r = Invoke-Kubectl (@($kArgs) + @('-o', 'json'))
    if ($r.code -ne 0) { return @{ ok = $false; obj = $null; error = (Format-NativeError $what $r) } }
    try { return @{ ok = $true; obj = (ConvertFrom-JsonStrict $r.out $what); error = '' } } catch { return @{ ok = $false; obj = $null; error = (Mask-Text $_.Exception.Message) } }
}
# oci — 자식 환경의 PSModulePath에서 pwsh 7 모듈 경로를 뺀다(머리 주석). 경로 비교는 Windows 파일 시스템이라 OrdinalIgnoreCase.
function Invoke-Oci([string[]]$ociArgs) {
    $mp = (@("$env:PSModulePath".Split([IO.Path]::PathSeparator) | Where-Object { $_.Length -gt 0 -and -not $_.StartsWith($PSHOME, [StringComparison]::OrdinalIgnoreCase) })) -join [IO.Path]::PathSeparator
    return Invoke-Process $script:ociExe $ociArgs @{ PSModulePath = $mp } 120
}
function Invoke-OciJson([string[]]$ociArgs, [string]$key) {
    $r = Invoke-Oci $ociArgs
    if ($r.code -ne 0) { return @{ ok = $false; obj = $null; error = "oci $key failed (exit $($r.code)): $(Clip ((([string]$r.out) + ' ' + ([string]$r.err)).Trim()) 240)" } }
    try { return @{ ok = $true; obj = (ConvertFrom-JsonStrict $r.out "oci $key"); error = '' } } catch { return @{ ok = $false; obj = $null; error = (Mask-Text $_.Exception.Message) } }
}

# ---------- 순수 함수(하네스 함수 케이스가 직접 부른다) ----------
# Kubernetes quantity → 바이트([decimal]); 해석 불가 · 음수 · 지수 범위 밖은 $null
function ConvertTo-MemoryBytes([string]$q) {
    if ([string]::IsNullOrEmpty($q)) { return $null }
    $m = [regex]::Match($q, '\A\+?(?<num>\d+(?:\.\d*)?|\.\d+)(?:(?<bin>Ki|Mi|Gi|Ti|Pi|Ei)|(?<dec>[numkMGTPE])|[eE](?<exp>[+-]?\d{1,3}))?\z')
    if (-not $m.Success) { return $null }
    $n = [decimal]0
    if (-not [decimal]::TryParse($m.Groups['num'].Value, [Globalization.NumberStyles]::AllowDecimalPoint, [Globalization.CultureInfo]::InvariantCulture, [ref]$n)) { return $null }
    try {
        if ($m.Groups['bin'].Success) {
            $mult = @{ Ki = [decimal]1024; Mi = [decimal]1048576; Gi = [decimal]1073741824; Ti = [decimal]1099511627776; Pi = [decimal]1125899906842624; Ei = [decimal]1152921504606846976 }
            return [decimal]($n * $mult[$m.Groups['bin'].Value])
        }
        if ($m.Groups['dec'].Success) {
            $suffix = $m.Groups['dec'].Value
            $mult = switch -CaseSensitive ($suffix) {
                'n' { [decimal]0.000000001 } 'u' { [decimal]0.000001 } 'm' { [decimal]0.001 } 'k' { [decimal]1000 } 'M' { [decimal]1000000 }
                'G' { [decimal]1000000000 } 'T' { [decimal]1000000000000 } 'P' { [decimal]1000000000000000 } 'E' { [decimal]1000000000000000000 }
            }
            return [decimal]($n * $mult)
        }
        if ($m.Groups['exp'].Success) {
            $e = [int]$m.Groups['exp'].Value
            if ($e -gt 18 -or $e -lt -9) { return $null }
            $v = $n
            if ($e -ge 0) { for ($i = 0; $i -lt $e; $i++) { $v = $v * 10 } } else { for ($i = 0; $i -lt -$e; $i++) { $v = $v / 10 } }
            return [decimal]$v
        }
        return [decimal]$n
    } catch { return $null }
}
# kubectl top 표 → @{ ok; rows(열 이름 → 값); error }. 열은 머리 줄의 이름으로 찾는다(순서 · 추가 열 무관), 행의 칸 수는 머리와 같아야 한다.
function Read-TopTable([string]$text, [string[]]$required) {
    $lines = @((("$text") -replace "`r", '') -split "`n" | Where-Object { $_.Trim().Length -gt 0 })
    if ($lines.Count -eq 0) { return @{ ok = $false; rows = @(); error = 'kubectl top output has no rows' } }
    $hdr = @([regex]::Split($lines[0].Trim(), '\s+'))
    foreach ($req in $required) {
        if ([Array]::IndexOf([string[]]$hdr, $req) -lt 0) { return @{ ok = $false; rows = @(); error = "kubectl top output has no $req column (header: $($lines[0].Trim()))" } }
    }
    if ($lines.Count -lt 2) { return @{ ok = $false; rows = @(); error = 'kubectl top output has no rows' } }
    $rows = [Collections.Generic.List[object]]::new()
    for ($i = 1; $i -lt $lines.Count; $i++) {
        $f = @([regex]::Split($lines[$i].Trim(), '\s+'))
        if ($f.Count -ne $hdr.Count) { return @{ ok = $false; rows = @(); error = "unexpected row ($($f.Count) fields, header has $($hdr.Count)): $($lines[$i].Trim())" } }
        $row = [Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
        for ($j = 0; $j -lt $hdr.Count; $j++) { if (-not $row.ContainsKey($hdr[$j])) { $row[$hdr[$j]] = $f[$j] } }
        $rows.Add($row)
    }
    return @{ ok = $true; rows = $rows.ToArray(); error = '' }
}
function ConvertFrom-TopMi([string]$label, [string]$value) {
    $m = [regex]::Match($value, '\A(\d{1,15})Mi\z')
    if (-not $m.Success) { return @{ ok = $false; error = "${label}: memory '$value' is not '<n>Mi' (kubectl top unit contract; fail closed)" } }
    return @{ ok = $true; mi = [int64]$m.Groups[1].Value }
}
# kubectl top nodes → @{ ok; mi(노드 이름 → Mi, ordinal); error }
function Read-TopNodes([string]$text) {
    $t = Read-TopTable $text @('NAME', 'MEMORY(bytes)')
    $mi = [Collections.Generic.Dictionary[string, object]]::new([StringComparer]::Ordinal)
    if (-not $t.ok) { return @{ ok = $false; mi = $mi; error = $t.error } }
    foreach ($row in $t.rows) {
        $name = $row['NAME']
        if ($mi.ContainsKey($name)) { return @{ ok = $false; mi = $mi; error = "duplicate row '$name'" } }
        $v = ConvertFrom-TopMi "node $name" $row['MEMORY(bytes)']
        if (-not $v.ok) { return @{ ok = $false; mi = $mi; error = $v.error } }
        $mi[$name] = $v.mi
    }
    return @{ ok = $true; mi = $mi; error = '' }
}
# kubectl top pods -A → @{ ok; mi('ns/name' → Mi, ordinal); error }
function Read-TopPods([string]$text) {
    $t = Read-TopTable $text @('NAMESPACE', 'NAME', 'MEMORY(bytes)')
    $mi = [Collections.Generic.Dictionary[string, object]]::new([StringComparer]::Ordinal)
    if (-not $t.ok) { return @{ ok = $false; mi = $mi; error = $t.error } }
    foreach ($row in $t.rows) {
        $key = "$($row['NAMESPACE'])/$($row['NAME'])"
        if ($mi.ContainsKey($key)) { return @{ ok = $false; mi = $mi; error = "duplicate row '$key'" } }
        $v = ConvertFrom-TopMi "pod $key" $row['MEMORY(bytes)']
        if (-not $v.ok) { return @{ ok = $false; mi = $mi; error = $v.error } }
        $mi[$key] = $v.mi
    }
    return @{ ok = $true; mi = $mi; error = '' }
}
# 노드 목록 → @{ ok; platform; data; error } — 정확히 2개, role=platform 하나 · role=data 하나
function Resolve-NodeRoles($nodesObj) {
    $nodes = @(Items $nodesObj)
    $platform = @($nodes | Where-Object { Eq ([string](Label $_ 'role')) 'platform' })
    $data = @($nodes | Where-Object { Eq ([string](Label $_ 'role')) 'data' })
    if ($nodes.Count -ne 2 -or $platform.Count -ne 1 -or $data.Count -ne 1) {
        $seen = @($nodes | ForEach-Object { "$(Name $_)=$((Label $_ 'role') ?? '<none>')" })
        return @{ ok = $false; error = "expected exactly 2 nodes labelled role=platform and role=data, got $($nodes.Count): $($seen -join ', ')" }
    }
    return @{ ok = $true; platform = (Name $platform[0]); data = (Name $data[0]); error = '' }
}
# 노드 하나의 예산 판정. $samples = 표본마다 @{ ok; mi; error }(Read-TopNodes 결과). 반환 @(status, detail)
function Test-NodeBudget([string]$letter, [string]$role, [string]$name, $samples, [decimal]$budgetGiB) {
    $label = "node $letter $name (role=$role)"
    $list = @($samples)
    if ($list.Count -eq 0) { return @('FAIL', "${label}: no samples") }
    $missing = [Collections.Generic.List[string]]::new(); $reasons = [Collections.Generic.List[string]]::new(); $mis = [Collections.Generic.List[int64]]::new()
    for ($i = 0; $i -lt $list.Count; $i++) {
        $s = $list[$i]
        if (-not $s.ok) { $missing.Add([string]($i + 1)); if (-not $reasons.Contains([string]$s.error)) { $reasons.Add([string]$s.error) }; continue }
        if (-not $s.mi.ContainsKey($name)) { $missing.Add([string]($i + 1)); $why = "node $name not in kubectl top nodes"; if (-not $reasons.Contains($why)) { $reasons.Add($why) }; continue }
        $mis.Add([int64]$s.mi[$name])
    }
    if ($missing.Count -gt 0) { return @('FAIL', "${label}: no value in sample(s) $($missing -join ', ') ($($reasons -join '; '))") }
    $limit = $budgetGiB * [decimal]1073741824
    $over = @($mis | Where-Object { ([decimal]$_ * [decimal]1048576) -gt $limit }).Count
    $sum = [decimal]0; $max = [int64]0
    foreach ($v in $mis) { $sum += [decimal]$v; if ($v -gt $max) { $max = $v } }
    $mean = ($sum / [decimal]$mis.Count) * [decimal]1048576
    $gib = @($mis | ForEach-Object { Format-GiB ([decimal]$_ * [decimal]1048576) }) -join ' / '
    $raw = @($mis | ForEach-Object { "${_}Mi" }) -join ' / '
    $budget = Format-Amount $budgetGiB
    $tail = "$gib GiB ($raw); max $(Format-GiB ([decimal]$max * [decimal]1048576)), mean $(Format-GiB $mean) GiB"
    if ($over -gt 0) { return @('FAIL', "$label over $budget GiB in $over of $($mis.Count) sample(s): $tail") }
    return @('PASS', "$label <= $budget GiB in all $($mis.Count) sample(s): $tail")
}
# pod 하나의 memory requests → @{ ok; containers(바이트); sidecars(바이트); missing(request 없는 일반 컨테이너 수); error }
function Get-PodMemoryRequests($pod) {
    $key = "$(Ns $pod)/$(Name $pod)"
    $c = [decimal]0; $s = [decimal]0; $missing = 0; $errs = [Collections.Generic.List[string]]::new()
    foreach ($ct in @(PropArr $pod @('spec', 'containers'))) {
        $q = PropPath $ct @('resources', 'requests', 'memory')
        if ($null -eq $q) { $missing++; continue }
        $b = ConvertTo-MemoryBytes ([string]$q)
        if ($null -eq $b) { $errs.Add("pod $key container $([string](Prop $ct 'name')): unparseable memory request '$q'"); continue }
        $c += $b
    }
    foreach ($ct in @(PropArr $pod @('spec', 'initContainers'))) {
        if (-not (Eq ([string](Prop $ct 'restartPolicy')) 'Always')) { continue }   # 일반 init 컨테이너는 본 컨테이너 시작 전에 끝난다
        $q = PropPath $ct @('resources', 'requests', 'memory')
        if ($null -eq $q) { continue }
        $b = ConvertTo-MemoryBytes ([string]$q)
        if ($null -eq $b) { $errs.Add("pod $key init container $([string](Prop $ct 'name')): unparseable memory request '$q'"); continue }
        $s += $b
    }
    return @{ ok = ($errs.Count -eq 0); containers = $c; sidecars = $s; missing = $missing; error = ($errs -join '; ') }
}
function Test-PodTerminal($pod) { $ph = [string](PropPath $pod @('status', 'phase')); return ((Eq $ph 'Succeeded') -or (Eq $ph 'Failed')) }
# 노드별 requests 합 → @{ ok; containers(노드 → 바이트); sidecars; perPod('ns/name' → 바이트); pods; unscheduled; missing; errors }
function Measure-NodeRequests($pods, [string]$nodeAName, [string]$nodeBName) {
    $res = @{ ok = $true; containers = @{ $nodeAName = [decimal]0; $nodeBName = [decimal]0 }; sidecars = @{ $nodeAName = [decimal]0; $nodeBName = [decimal]0 }
        perPod = @{}; pods = 0; unscheduled = 0; missing = 0; errors = @() }
    $errs = [Collections.Generic.List[string]]::new()
    foreach ($pod in @($pods)) {
        if (Test-PodTerminal $pod) { continue }
        $key = "$(Ns $pod)/$(Name $pod)"
        $r = Get-PodMemoryRequests $pod
        if (-not $r.ok) { $errs.Add($r.error); continue }
        $res.perPod[$key] = $r.containers
        $node = [string](PropPath $pod @('spec', 'nodeName'))
        if ([string]::IsNullOrEmpty($node)) { $res.unscheduled++; continue }
        if (-not ((Eq $node $nodeAName) -or (Eq $node $nodeBName))) { $errs.Add("pod $key is on unknown node $node"); continue }
        $res.containers[$node] += $r.containers
        $res.sidecars[$node] += $r.sidecars
        $res.pods++
        $res.missing += $r.missing
    }
    $res.errors = @($errs.ToArray())
    $res.ok = ($errs.Count -eq 0)
    return $res
}
# 상위 pod. $podSamples = 표본마다 Read-TopPods 결과, $letterOf · $reqOf = 'ns/name' → 노드 글자 · requests 바이트(없으면 '-' · $null)
function Get-TopPodRows($podSamples, [hashtable]$letterOf, [hashtable]$reqOf, [int]$n) {
    $list = @($podSamples)
    $bad = @()
    for ($i = 0; $i -lt $list.Count; $i++) { if (-not $list[$i].ok) { $bad += "sample $($i + 1): $($list[$i].error)" } }
    if ($bad.Count -gt 0) { return @{ ok = $false; rows = @(); error = ($bad -join '; ') } }
    $keys = [Collections.Generic.List[string]]::new()
    foreach ($s in $list) { foreach ($k in $s.mi.Keys) { if (-not $keys.Contains($k)) { $keys.Add($k) } } }
    if ($keys.Count -lt $n) { return @{ ok = $false; rows = @(); error = "only $($keys.Count) pod(s) in kubectl top pods (expected at least $n)" } }
    $entries = [Collections.Generic.List[object]]::new()
    foreach ($k in $keys) {
        $vals = [Collections.Generic.List[object]]::new()   # 표본 순서 그대로(빠진 표본 = $null — 파이프라인 출력은 $null을 떨굴 수 있어 List에 직접 넣는다)
        foreach ($s in $list) { if ($s.mi.ContainsKey($k)) { $vals.Add([int64]$s.mi[$k]) } else { $vals.Add($null) } }
        $max = [int64]0; foreach ($v in $vals) { if ($null -ne $v -and $v -gt $max) { $max = $v } }
        $letter = if ($null -ne $letterOf -and $letterOf.ContainsKey($k)) { [string]$letterOf[$k] } else { '-' }
        $req = if ($null -ne $reqOf -and $reqOf.ContainsKey($k)) { $reqOf[$k] } else { $null }
        $entries.Add([pscustomobject]@{ key = $k; values = $vals.ToArray(); max = $max; letter = $letter; req = $req })
    }
    $arr = $entries.ToArray()
    [Array]::Sort($arr, [Comparison[object]] { param($x, $y) $c = $y.max.CompareTo($x.max); if ($c -ne 0) { return $c }; return [string]::CompareOrdinal($x.key, $y.key) })
    return @{ ok = $true; rows = @($arr[0..($n - 1)]); error = '' }
}
# 배치 단언. $refs = 'ns/Deployment' 목록. 반환 @(status, detail)
function Test-Placement($refs, $deployments, $pods, [string]$nodeB, [string]$role) {
    $problems = [Collections.Generic.List[string]]::new(); $parts = [Collections.Generic.List[string]]::new()
    foreach ($ref in @($refs)) {
        $ns = $ref.Substring(0, $ref.IndexOf('/')); $dn = $ref.Substring($ref.IndexOf('/') + 1)
        $dep = $null
        foreach ($d in @($deployments)) { if ((Eq (Ns $d) $ns) -and (Eq (Name $d) $dn)) { $dep = $d; break } }
        if ($null -eq $dep) { $problems.Add("${ref}: Deployment not found"); continue }
        if (@(PropArr $dep @('spec', 'selector', 'matchExpressions')).Count -gt 0) { $problems.Add("${ref}: selector uses matchExpressions (unevaluable)"); continue }
        $ml = PropPath $dep @('spec', 'selector', 'matchLabels')
        $keys = @(PropNames $ml)
        if ($keys.Count -eq 0) { $problems.Add("${ref}: empty selector"); continue }
        $nsel = [string](PropPath $dep @('spec', 'template', 'spec', 'nodeSelector', 'role'))
        if (-not (Eq $nsel $role)) { $problems.Add("${ref}: pod template nodeSelector role='$nsel' (expected $role)") }
        $matched = @(@($pods) | Where-Object {
                $pd = $_
                (Eq (Ns $pd) $ns) -and -not (Test-PodTerminal $pd) -and (@($keys | Where-Object { -not (Eq ([string](Label $pd $_)) ([string](Prop $ml $_))) }).Count -eq 0)
            })
        if ($matched.Count -eq 0) { $problems.Add("${ref}: no non-terminal pod matches the selector"); continue }
        foreach ($pd in $matched) {
            $node = [string](PropPath $pd @('spec', 'nodeName'))
            if ([string]::IsNullOrEmpty($node)) { $problems.Add("${ref}: pod $(Name $pd) is not scheduled (no spec.nodeName)") }
            elseif (-not (Eq $node $nodeB)) { $problems.Add("${ref}: pod $(Name $pd) on node $node (expected node B $nodeB, role=$role)") }
        }
        $parts.Add("$ref $($matched.Count) pod(s)")
    }
    if ($problems.Count -gt 0) { return @('FAIL', ($problems -join '; ')) }
    return @('PASS', "on node B $nodeB (role=$role): $($parts -join ', '); pod template nodeSelector role=$role")
}
# 당월 범위(UTC) → @{ start; end; label }
function Get-MonthRange([DateTime]$nowUtc) {
    $s = [DateTime]::new($nowUtc.Year, $nowUtc.Month, 1, 0, 0, 0, [DateTimeKind]::Utc)
    $e = $s.AddMonths(1)
    $c = [Globalization.CultureInfo]::InvariantCulture
    return @{ start = $s.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", $c); end = $e.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", $c); label = $s.ToString('yyyy-MM-dd', $c) + '..' + $e.ToString('yyyy-MM-dd', $c) }
}
function Test-TenancyOcid([string]$v) { return ($null -ne $v) -and [regex]::IsMatch($v, '\Aocid1\.tenancy\.oc1\.\.[a-z0-9]{1,200}\z') }
# 시험용 간격 손잡이 → @{ value; applied; note }
function Resolve-IntervalKnob([string]$raw, [int]$default) {
    if ([string]::IsNullOrEmpty($raw)) { return @{ value = $default; applied = $false; note = $null } }
    $v = 0
    if ([regex]::IsMatch($raw, '\A\d{1,3}\z') -and [int]::TryParse($raw, [ref]$v) -and $v -ge 0 -and $v -lt $default) {
        return @{ value = $v; applied = $true; note = "note: RAM_BUDGET_TESTS_INTERVAL_SEC=$v applied (harness knob: samples $v s apart -- not an SC-005 measurement)" }
    }
    return @{ value = $default; applied = $false; note = "note: RAM_BUDGET_TESTS_INTERVAL_SEC='$(Clip $raw 20)' ignored (must be an integer 0..$($default - 1)) -- using $default s" }
}
# -Measure 표본 대기(리뷰 N1). $due = 앞 표본 시작 + 간격. 반환 = 대기를 끝낸 시계 값(UTC) — 호출자는 이 값을 다음 표본의 시작으로 쓴다.
#   Windows의 Start-Sleep은 타이머 해상도 때문에 요청보다 일찍 깰 수 있다(실측 −10.9 ms → 간격 599.99 s → ram-0 · report-0이 그 측정을 거부).
#   그래서 한 번 자고 끝내지 않는다: 깰 때마다 시계를 다시 읽고, 시계 ≥ due가 될 때까지 남은 ms(올림 · 최소 1 ms)를 다시 잔다.
#   연속 표본 간격 ≥ 간격은 이 고리가 보장한다(반환값 ≥ due = 앞 시작 + 간격). $now · $sleep은 시험용 주입점(ram-budget-tests F16 — 가짜 시계 · 잠).
function Wait-UntilDue([DateTime]$due, [scriptblock]$now = { [DateTime]::UtcNow }, [scriptblock]$sleep = { param($ms) Start-Sleep -Milliseconds $ms }) {
    while ($true) {
        $t = [DateTime](& $now)
        if ($t -ge $due) { return $t }
        & $sleep ([int][Math]::Max(1, [Math]::Ceiling(($due - $t).TotalMilliseconds)))
    }
}
# -Measure 표본 판정(ram-0). $samples = 표본마다 @{ start([DateTime] UTC); nodes = @{ ok; error } }. 반환 @(status, detail)
#   손잡이가 적용됐으면 표본이 멀쩡해도 FAIL이다(머리 주석 「시험용 손잡이」 — 리뷰 F2). FAIL 근거 뒤에는 표본 시각을 붙인다.
function Test-MeasureSamples($samples, [int]$expected, [int]$interval, [bool]$knobApplied) {
    $list = @($samples)
    $bad = [Collections.Generic.List[string]]::new()
    if ($knobApplied) { $bad.Add("harness interval override -- not an SC-005 measurement (RAM_BUDGET_TESTS_INTERVAL_SEC=$interval)") }
    if ($list.Count -ne $expected) { $bad.Add("collected $($list.Count) of $expected samples") }
    for ($j = 0; $j -lt $list.Count; $j++) {
        if (-not $list[$j].nodes.ok) { $bad.Add("sample $($j + 1): $($list[$j].nodes.error)") }
        if ($j -gt 0) {
            $gap = ($list[$j].start - $list[$j - 1].start).TotalSeconds
            if ($gap -lt $interval) { $bad.Add("samples $j and $($j + 1) only $([Math]::Round($gap, 3)) s apart (interval $interval s)") }
        }
    }
    $times = (@($list | ForEach-Object { Format-Utc $_.start })) -join ', '
    if ($bad.Count -gt 0) {
        $tail = if ($list.Count -gt 0) { " -- $($list.Count) sample(s) at $times UTC (interval $interval s)" } else { '' }
        return @('FAIL', (($bad -join '; ') + $tail))
    }
    return @('PASS', "$($list.Count) samples at $times UTC (interval $interval s)")
}
# 커밋된 ram-report.md 본문 판정(report-0 — 순수 함수). 반환 @{ ok; problems(ASCII 문자열 목록); summary }. 문구는 ASCII만 — 출력이 파이프일 때
#   콘솔 코드 페이지로 한국어가 깨지지 않게(보고서 줄은 출력하지 않고 번호 · 수치만 적는다). 머리 주석 「report-0」의 조건을 그대로 센다.
function Test-RamReport([string]$text, [int]$samples = 3, [int]$minGapSec = 600) {
    $ci = [Globalization.CultureInfo]::InvariantCulture
    if ([string]::IsNullOrWhiteSpace($text)) { return @{ ok = $false; problems = @('empty file'); summary = '' } }
    $problems = [Collections.Generic.List[string]]::new()
    $lines = @(($text -replace "`r", '') -split "`n")
    if (-not (Eq $lines[0] '# RAM 실측 보고 — 003-platform-foundation (T097 · SC-005)')) { $problems.Add('first line is not the T097 report title') }
    if (@($lines | Where-Object { $_.IndexOf('RAM_BUDGET_TESTS_INTERVAL_SEC', [StringComparison]::Ordinal) -ge 0 }).Count -gt 0) { $problems.Add('harness interval override banner present (RAM_BUDGET_TESTS_INTERVAL_SEC)') }
    $hdr = @($lines | Where-Object { $_.StartsWith('- 표본: ', [StringComparison]::Ordinal) })
    if ($hdr.Count -ne 1) { $problems.Add("$($hdr.Count) sample header line(s) (expected exactly 1)") }
    else {
        $hm = [regex]::Match($hdr[0], '\A- 표본: (\d{1,4})회 · 간격 (\d{1,7}) s')
        if (-not $hm.Success) { $problems.Add('sample header line unreadable') }
        elseif ([int]$hm.Groups[1].Value -ne $samples -or [int]$hm.Groups[2].Value -lt $minGapSec) {
            $problems.Add("sample header says $($hm.Groups[1].Value) sample(s), interval $($hm.Groups[2].Value) s (expected $samples, >= $minGapSec s)")
        }
    }
    $tl = @($lines | Where-Object { $_.StartsWith('표본 시각(UTC): ', [StringComparison]::Ordinal) })
    $times = [Collections.Generic.List[DateTime]]::new()
    if ($tl.Count -ne 1) { $problems.Add("$($tl.Count) sample-time line(s) (expected exactly 1)") }
    else {
        $entries = @($tl[0].Substring('표본 시각(UTC): '.Length).Split([string[]]@(' · '), [StringSplitOptions]::None))
        $unreadable = 0
        for ($k = 0; $k -lt $entries.Count; $k++) {
            $em = [regex]::Match($entries[$k], '\A(\d{1,3}) = (\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z)\z')
            $dt = [DateTime]::MinValue
            if (-not $em.Success -or [int]$em.Groups[1].Value -ne ($k + 1) -or
                -not [DateTime]::TryParseExact($em.Groups[2].Value, "yyyy-MM-dd'T'HH:mm:ss.fff'Z'", $ci, [Globalization.DateTimeStyles]'AssumeUniversal, AdjustToUniversal', [ref]$dt)) {
                $problems.Add("sample-time entry $($k + 1) unreadable"); $unreadable++; continue
            }
            $times.Add($dt)
        }
        if ($unreadable -eq 0) {
            if ($times.Count -ne $samples) { $problems.Add("$($times.Count) sample time(s) (expected $samples)") }
            for ($k = 1; $k -lt $times.Count; $k++) {
                $gap = [Math]::Round(($times[$k] - $times[$k - 1]).TotalSeconds, 3)
                if ($gap -lt $minGapSec) { $problems.Add("samples $k and $($k + 1) only $(([decimal]$gap).ToString('0.###', $ci)) s apart (expected >= $minGapSec s)") }
            }
        }
    }
    if ($problems.Count -gt 0) { return @{ ok = $false; problems = @($problems.ToArray()); summary = '' } }
    $gaps = @(for ($k = 1; $k -lt $times.Count; $k++) { ([decimal][Math]::Round(($times[$k] - $times[$k - 1]).TotalSeconds, 3)).ToString('0.###', $ci) + ' s' })
    $shown = @($times | ForEach-Object { Format-Utc $_ })
    return @{ ok = $true; problems = @(); summary = "$($times.Count) samples at $($shown -join ', ') UTC (gaps $($gaps -join ', '); >= $minGapSec s), no harness interval override" }
}
# 소유 과제 줄 판정(tests/platform/cluster.tests.ps1의 Get-TaskLineState와 같은 규칙 · 같은 문구): 줄 맨 앞의 '- [ ] T0NN ' · '- [X] T0NN ' ·
#   '- [x] T0NN '만 센다(ordinal — 들여쓴 줄 · '* [ ]' · 더 긴 번호 · 뒤 공백 없는 줄 끝은 세지 않는다). 정확히 1줄이어야 한다(0 · 2+ = error — fail closed).
#   반환 @{ state = 'unchecked' | 'checked' | $null; error }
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
# report-0 판정(순수 함수 — 읽기는 주입). $report = @{ exists; text; error(읽기 실패 문구 또는 $null) } · $getTasks : { } → @{ lines; error }
#   유효한 보고면 PASS — tasks.md는 읽지 않는다. 그 밖에는 소유 과제 줄로 [gate](미체크 — 실패로 센다) · FAIL(체크) · FAIL(상태 모름)을 가른다.
#   반환 @(status, detail)
function Test-ReportCommitted($report, [scriptblock]$getTasks, [string]$rel, [string]$task, [int]$samples, [int]$minGapSec) {
    $what = $null
    if (-not $report.exists) { $what = "$rel absent" }
    elseif ($null -ne $report.error) { $what = "$rel unreadable: $($report.error)" }
    else {
        $v = Test-RamReport ([string]$report.text) $samples $minGapSec
        if ($v.ok) { return @('PASS', "${rel}: $($v.summary)") }
        $what = "$rel is not an SC-005 measurement: $(@($v.problems) -join '; ')"
    }
    $t = & $getTasks
    if ($null -ne $t.error) { return @('FAIL', "$what, and the state of $task is unknown: $($t.error)") }
    $st = Get-TaskLineState $t.lines $task
    if ($null -ne $st.error) { return @('FAIL', "$what, and $($st.error)") }
    if (Eq ([string]$st.state) 'checked') { return @('FAIL', "$task is checked in tasks.md but $what") }
    return @('FAIL', "[gate] until $task ($what -- $task runs 'ram-budget.tests.ps1 -Measure' ($samples samples $minGapSec s apart) and commits the report; $task unchecked in tasks.md)")
}
# svc-verify 세션 게이트(리뷰 F4 — 순수 함수). $r = `oci --profile <p> session validate --local` 결과 @{ code; out; err }(Invoke-Process — 이미 가림).
#   반환 $null(세션 유효 — 계속) 또는 @(status, detail). SKIP은 exit 1이고 출력의 한 줄이 oci_cli/cli_session.py validate의 세션 부재 · 만료 문구일 때만
#   (권한 경고 줄이 앞에 와도 된다). 그 밖은 [env] FAIL — 근거 줄은 시작 실패 · 시간 초과(-1)면 첫 줄, 아니면 마지막 줄(click 사용법 오류의 'Error: …').
function Resolve-OciSessionGate($r, [string]$profileName) {
    if ($r.code -eq 0) { return $null }
    $lines = @((([string]$r.err) + "`n" + ([string]$r.out)) -replace "`r", '' -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_.Length -gt 0 })
    if ($r.code -eq 1) {
        foreach ($l in $lines) {
            if ((Eq $l 'Session has expired') -or (Eq $l "ERROR: No security_token_file was found in config for profile: $profileName") -or
                $l.StartsWith("ERROR: 'security_token_file' not found: ", [StringComparison]::Ordinal)) {
                return @('SKIP', "svc-verify session is not valid (oci session validate --local exit 1: $(Clip $l 200)) -- renew with 'oci session authenticate --profile-name $profileName'; SKIP, not PASS")
            }
        }
    }
    $why = if ($r.code -eq -1) { First-Line ([string]$r.err) } elseif ($lines.Count -gt 0) { $lines[$lines.Count - 1] } else { '(no output)' }
    return @('FAIL', "[env] oci --profile $profileName session validate --local failed (exit $($r.code): $(Clip $why 200)) -- not an expired or absent session (CLI, profile or config problem)")
}
# usage-api 응답 → @(status, detail)
function Test-OciCompute($obj, [string]$rangeLabel, [string]$service = 'Compute', [string]$currency = 'SGD', [decimal]$max = 3) {
    $data = Prop $obj 'data'
    if ($null -eq $data -or -not (Has-Prop $data 'items')) { return @('FAIL', 'usage-api response has no data.items') }
    $items = @(PropArr $data @('items'))
    if ($items.Count -eq 0) { return @('FAIL', "no usage rows for $rangeLabel (an empty result is not evidence; usage data can lag up to 48 h)") }
    $rows = @($items | Where-Object { Eq ([string](Prop $_ 'service')) $service })
    if ($rows.Count -eq 0) {
        $svc = [Collections.Generic.List[string]]::new()
        foreach ($it in $items) { $n = [string](Prop $it 'service'); if (-not $svc.Contains($n)) { $svc.Add($n) } }
        return @('FAIL', "no '$service' row among $($items.Count) service row(s) ($($svc -join ', ')) -- two A1 instances always produce $service usage")
    }
    $total = [decimal]0; $problems = [Collections.Generic.List[string]]::new()
    foreach ($row in $rows) {
        $raw = if (Has-Prop $row 'computed-amount') { Prop $row 'computed-amount' } else { Prop $row 'computedAmount' }
        $amt = ConvertTo-Decimal $raw
        if ($null -eq $amt) { $p = "$service row: computed-amount is missing or not a number"; if (-not $problems.Contains($p)) { $problems.Add($p) } }
        else { $total += $amt }
        $cur = [string](Prop $row 'currency')
        if (-not (Eq $cur $currency)) { $p = "$service row: currency '$cur' (expected $currency)"; if (-not $problems.Contains($p)) { $problems.Add($p) } }
    }
    if ($problems.Count -gt 0) { return @('FAIL', ($problems -join '; ')) }
    $tail = "(usage-api COST, MONTHLY $rangeLabel, $($items.Count) service row(s))"
    if ($total -gt $max) { return @('FAIL', "month-to-date $service $(Format-Amount $total) $currency > $(Format-Amount $max) $currency $tail") }
    return @('PASS', "month-to-date $service $(Format-Amount $total) $currency <= $(Format-Amount $max) $currency $tail")
}
# budgets budget budget list 응답 → @{ status; detail; budgetId }
function Test-OciBudgets($obj, [decimal]$amount = 35, [int]$ruleCount = 4) {
    if (-not (Has-Prop $obj 'data')) { return @{ status = 'FAIL'; detail = 'budget list response has no data'; budgetId = $null } }
    $list = @(PropArr $obj @('data'))
    if ($list.Count -ne 1) {
        $names = @($list | ForEach-Object { [string](Prop $_ 'display-name') })
        return @{ status = 'FAIL'; detail = "expected exactly 1 budget, got $($list.Count) ($($names -join ', '))"; budgetId = $null }
    }
    $b = $list[0]
    $problems = [Collections.Generic.List[string]]::new()
    $amtRaw = Prop $b 'amount'; $amt = ConvertTo-Decimal $amtRaw
    $amtShow = if ($null -eq $amt) { "'$amtRaw'" } else { Format-Amount $amt }
    if ($null -eq $amt -or $amt -ne $amount) { $problems.Add("amount $amtShow (expected $(Format-Amount $amount))") }
    $reset = [string](Prop $b 'reset-period')
    if (-not (Eq $reset 'MONTHLY')) { $problems.Add("reset-period $reset (expected MONTHLY)") }
    $state = [string](Prop $b 'lifecycle-state')
    if (-not (Eq $state 'ACTIVE')) { $problems.Add("lifecycle-state $state (expected ACTIVE)") }
    $cntRaw = Prop $b 'alert-rule-count'; $cnt = ConvertTo-Decimal $cntRaw
    $cntShow = if ($null -eq $cnt) { "'$cntRaw'" } else { Format-Amount $cnt }
    if ($null -eq $cnt -or $cnt -ne [decimal]$ruleCount) { $problems.Add("alert-rule-count $cntShow (expected $ruleCount)") }
    $id = [string](Prop $b 'id')
    if ($problems.Count -gt 0) { return @{ status = 'FAIL'; detail = "1 budget with problems: $($problems -join '; ')"; budgetId = $id } }
    return @{ status = 'PASS'; detail = "1 budget: amount $amtShow, reset $reset, $state, alert-rule-count $cntShow (amount in the tenancy currency, SGD per plan; budgets carry no currency field)"; budgetId = $id }
}
# budgets budget alert-rule list 응답 → @(status, detail)
function Test-OciAlertRules($obj, [string[]]$expected = @('ACTUAL 10', 'ACTUAL 50', 'ACTUAL 100', 'FORECAST 100')) {
    if (-not (Has-Prop $obj 'data')) { return @('FAIL', 'alert-rule list response has no data') }
    $rules = @(PropArr $obj @('data'))
    $keys = [Collections.Generic.List[string]]::new(); $problems = [Collections.Generic.List[string]]::new()
    foreach ($r in $rules) {
        $th = ConvertTo-Decimal (Prop $r 'threshold')
        $key = "$([string](Prop $r 'type')) $(if ($null -eq $th) { '?' } else { Format-Amount $th })"
        $keys.Add($key)
        $tt = [string](Prop $r 'threshold-type')
        if (-not (Eq $tt 'PERCENTAGE')) { $problems.Add("alert rule ${key}: threshold-type $tt (expected PERCENTAGE)") }
        $st = [string](Prop $r 'lifecycle-state')
        if (-not (Eq $st 'ACTIVE')) { $problems.Add("alert rule ${key}: lifecycle-state $st (expected ACTIVE)") }
    }
    $sortedGot = @(SortOrd $keys.ToArray()); $sortedWant = @(SortOrd $expected)
    if ($keys.Count -ne $expected.Count -or -not (Eq ($sortedGot -join "`n") ($sortedWant -join "`n"))) {
        $problems.Insert(0, "alert rules [$($sortedGot -join ', ')] != expected [$($expected -join ', ')]")
    }
    if ($problems.Count -gt 0) { return @('FAIL', ($problems -join '; ')) }
    return @('PASS', "$($expected.Count) alert rules: $((@($expected | ForEach-Object { "$_%" })) -join ' / ') (threshold-type PERCENTAGE, ACTIVE)")
}
# ram-report.md 본문(한국어 — 공개 저장소의 specs/ 문서). $ctx = 수집 결과 + 판정 표
function Format-Report($ctx) {
    $n = @($ctx.samples).Count
    $sampleHdr = @(1..$n | ForEach-Object { "표본 $_" })
    $L = [Collections.Generic.List[string]]::new()
    $L.Add('# RAM 실측 보고 — 003-platform-foundation (T097 · SC-005)')
    $L.Add('')
    $L.Add('> 자동 생성 — `pwsh -NoProfile -File tests/platform/ram-budget.tests.ps1 -Measure`가 실행마다 이 파일 전체를 다시 쓴다. 손으로 고치지 않는다(T101은 이 표를 근거로 완화 여부를 정하고 결론은 `report.md`에 적는다).')
    $L.Add('')
    $L.Add("- 측정 시작(UTC): $(Format-Utc $ctx.samples[0].start)")
    $L.Add("- 표본: ${n}회 · 간격 $($ctx.interval) s(``kubectl top nodes`` · ``kubectl top pods -A --sort-by=memory``)")
    $L.Add('- 단위: GiB = `kubectl top`의 Mi ÷ 1024 — 표는 소수 둘째 자리(반올림), 판정은 반올림 전 값')
    $L.Add('- 예산(SC-005): 노드 A(`role=platform`) ≤ 9 GiB · 노드 B(`role=data`) ≤ 8 GiB — 표본마다 판정(한 표본이라도 넘으면 FAIL)')
    if ($ctx.knobApplied) { $L.Add("- ⚠ 간격 재정의 ``RAM_BUDGET_TESTS_INTERVAL_SEC=$($ctx.interval)``(시험 하네스 전용) — SC-005 측정이 아니다. 이 보고로 T101을 판정하지 않는다.") }
    $L.Add('')
    $L.Add('## 노드 사용 RAM')
    $L.Add('')
    $L.Add("| 노드 | 역할 | $($sampleHdr -join ' | ') | 평균 | 최대 | 예산 | 판정 | requests 합계 | 사이드카 requests | plan A14 requests |")
    $L.Add("|---|---|$((@(1..$n | ForEach-Object { '---:' })) -join '|')|---:|---:|---:|---|---:|---:|---:|")
    foreach ($role in @('platform', 'data')) {
        $letter = if (Eq $role 'platform') { 'A' } else { 'B' }
        $name = $ctx.roles[$role]
        $mis = @(foreach ($s in $ctx.samples) { [int64]$s.nodes.mi[$name] })
        $sum = [decimal]0; $max = [int64]0; foreach ($v in $mis) { $sum += [decimal]$v; if ($v -gt $max) { $max = $v } }
        $cells = @($mis | ForEach-Object { Format-GiB ([decimal]$_ * [decimal]1048576) })
        $req = if ($ctx.requests.ok) { Format-GiB $ctx.requests.containers[$name] } else { '—' }
        $side = if ($ctx.requests.ok) { Format-GiB $ctx.requests.sidecars[$name] } else { '—' }
        $verdict = [string]$ctx.verdict[$role]
        $L.Add("| $letter ``$name`` | $role | $($cells -join ' | ') | $(Format-GiB (($sum / [decimal]$mis.Count) * [decimal]1048576)) | $(Format-GiB ([decimal]$max * [decimal]1048576)) | ≤ $(Format-Amount $ctx.budget[$role]) | $verdict | $req | $side | ≈ $($ctx.plan[$role]) |")
    }
    $L.Add('')
    $L.Add("표본 시각(UTC): $((@(for ($i = 0; $i -lt $n; $i++) { "$($i + 1) = $(Format-Utc $ctx.samples[$i].start)" })) -join ' · ')")
    $L.Add('')
    if ($ctx.requests.ok) {
        $L.Add("- requests 합계: 그 노드에 배치된 종료되지 않은 pod(phase ≠ Succeeded · Failed)의 ``spec.containers[].resources.requests.memory`` 합. kube-state-metrics ``kube_pod_container_resource_requests{resource=`"memory`"}``를 노드별로 더한 값과 정의가 같고, Prometheus 대신 API(``kubectl get pods -A``)에서 계산했다. 센 pod $($ctx.requests.pods)개 · memory request가 없는 컨테이너 $($ctx.requests.missing)개(0으로 셈) · 스케줄되지 않은 pod $($ctx.requests.unscheduled)개(어느 노드에도 넣지 않음).")
    } else {
        $L.Add("- requests 합계: 계산하지 못했다 — $(Format-MdCell $ctx.requestsError)")
    }
    $L.Add('- 사이드카 requests: `spec.initContainers` 가운데 `restartPolicy: Always`(네이티브 사이드카 — 예: CNPG 인스턴스의 `plugin-barman-cloud`)의 합. KSM은 이 값을 `kube_pod_init_container_resource_requests`로 따로 낸다.')
    $L.Add('')
    $L.Add('## 상위 pod 5개(표본 최대값 순)')
    $L.Add('')
    if ($ctx.top.ok) {
        $L.Add("| 순위 | pod | 노드 | $($sampleHdr -join ' | ') | 최대 | requests |")
        $L.Add("|---:|---|---|$((@(1..$n | ForEach-Object { '---:' })) -join '|')|---:|---:|")
        $rank = 0
        foreach ($row in $ctx.top.rows) {
            $rank++
            $cells = @(foreach ($v in $row.values) { if ($null -eq $v) { '—' } else { Format-GiB ([decimal]$v * [decimal]1048576) } })
            $req = if ($null -eq $row.req) { '—' } else { Format-GiB $row.req }
            $L.Add("| $rank | ``$($row.key)`` | $($row.letter) | $($cells -join ' | ') | $(Format-GiB ([decimal]$row.max * [decimal]1048576)) | $req |")
        }
    } else {
        $L.Add("계산하지 못했다 — $(Format-MdCell $ctx.top.error)")
    }
    $L.Add('')
    $L.Add('## 판정')
    $L.Add('')
    $L.Add('| 항목 | 결과 | 내용 |')
    $L.Add('|---|---|---|')
    foreach ($r in $ctx.results) { $L.Add("| $($r.id) | $($r.status) | $(Format-MdCell $r.detail) |") }
    $L.Add('')
    return ($L -join "`n")
}

# ---------- 0. 게이트(fail closed) ----------
$k = Get-Command kubectl -CommandType Application -ErrorAction SilentlyContinue
if ($null -ne $k) { $script:kubectl = @($k)[0].Source; Pass 'gate-1' 'kubectl found' }
else { Fail 'gate-1' 'kubectl not found on PATH -- no cluster access'; $script:clusterReason = 'kubectl missing' }

$kc = $env:KUBECONFIG
if ([string]::IsNullOrWhiteSpace($kc)) {
    Fail 'gate-2' 'KUBECONFIG is not set -- no cluster (agent-view token kubeconfig required)'
    if ($null -eq $script:clusterReason) { $script:clusterReason = 'KUBECONFIG not set' }
} elseif ($kc.IndexOf([IO.Path]::PathSeparator) -ge 0) {
    Fail 'gate-2' 'KUBECONFIG must be a single file path (path list not supported)'
    if ($null -eq $script:clusterReason) { $script:clusterReason = 'KUBECONFIG is a path list' }
} elseif (-not (Test-Path -LiteralPath $kc -PathType Leaf)) {
    Fail 'gate-2' 'KUBECONFIG file not found -- no cluster'
    if ($null -eq $script:clusterReason) { $script:clusterReason = 'KUBECONFIG file not found' }
} else { $script:kubeconfig = $kc; Pass 'gate-2' 'KUBECONFIG set (single existing file)' }

if ($null -eq $script:clusterReason) {
    try {
        $r = Invoke-Kubectl @('auth', 'whoami', '-o', 'json')
        if ($r.code -ne 0) { throw (Format-NativeError 'kubectl auth whoami' $r) }
        $who = ConvertFrom-JsonStrict $r.out 'kubectl auth whoami'
        $username = [string](PropPath $who @('status', 'userInfo', 'username'))
        if (Eq $username $expectedUser) { Pass 'gate-3' "context user is $expectedUser" }
        else { Fail 'gate-3' "context user is '$username', expected $expectedUser (admin/other kubeconfig refused)"; $script:clusterReason = 'context user is not agent-view' }
    } catch {
        Fail 'gate-3' "kubectl auth whoami unusable -- cluster unreachable or not agent-view: $(Mask-Text $_.Exception.Message)"
        $script:clusterReason = 'cluster unreachable (whoami failed)'
    }
} else { Fail 'gate-3' "cluster unavailable ($script:clusterReason)" }

# ---------- 1. 표본 수집 ----------
$knob = Resolve-IntervalKnob $env:RAM_BUDGET_TESTS_INTERVAL_SEC $measureIntervalSec
if ($Measure) {
    $sampleCount = $measureSamples; $interval = $knob.value
    if ($null -ne $knob.note) { Write-Host $knob.note }
} else {
    $sampleCount = 1; $interval = 0
    if (-not [string]::IsNullOrEmpty($env:RAM_BUDGET_TESTS_INTERVAL_SEC)) { Write-Host 'note: RAM_BUDGET_TESTS_INTERVAL_SEC ignored outside -Measure' }
}
$samples = [Collections.Generic.List[object]]::new()
$roles = @{ ok = $false; error = 'not evaluated' }
$podsRes = @{ ok = $false; obj = $null; error = 'not evaluated' }
$depsRes = @{ ok = $false; obj = $null; error = 'not evaluated' }
if ($null -eq $script:clusterReason) {
    $nodesRes = Get-KubeJson @('get', 'nodes') 'kubectl get nodes'
    $roles = if ($nodesRes.ok) { Resolve-NodeRoles $nodesRes.obj } else { @{ ok = $false; error = $nodesRes.error } }
    for ($i = 1; $i -le $sampleCount; $i++) {
        if ($i -gt 1) {
            $due = $samples[$samples.Count - 1].start.AddSeconds($interval)   # 앞 표본 시작 + 간격
            $waitMs = ($due - [DateTime]::UtcNow).TotalMilliseconds
            if ($waitMs -gt 0) { Write-Host "waiting $([int][Math]::Ceiling($waitMs / 1000)) s until sample $i/$sampleCount (due $(Format-Utc $due))" }
            # 연속 표본 간격 ≥ interval은 Wait-UntilDue의 재확인 고리가 보장한다(일찍 깨면 다시 잔다 — 리뷰 N1). 표본 시작 = 그 고리가 ≥ due로 확인한 시계 값
            $start = Wait-UntilDue $due
        } else { $start = [DateTime]::UtcNow }
        Write-Host "sample $i/$sampleCount at $(Format-Utc $start)"
        $tn = Invoke-Kubectl @('top', 'nodes')
        $nodeSample = if ($tn.code -ne 0) { @{ ok = $false; mi = @{}; error = (Format-NativeError 'kubectl top nodes' $tn) } } else { Read-TopNodes $tn.out }
        $tp = Invoke-Kubectl @('top', 'pods', '-A', '--sort-by=memory')
        $podSample = if ($tp.code -ne 0) { @{ ok = $false; mi = @{}; error = (Format-NativeError 'kubectl top pods -A' $tp) } } else { Read-TopPods $tp.out }
        $samples.Add(@{ index = $i; start = $start; nodes = $nodeSample; pods = $podSample })
    }
    $podsRes = Get-KubeJson @('get', 'pods', '-A') 'kubectl get pods -A'
    $depsRes = Get-KubeJson @('get', 'deployments.apps', '-A') 'kubectl get deployments.apps -A'
}
$nodeSamples = @($samples | ForEach-Object { $_.nodes })
$podSamples = @($samples | ForEach-Object { $_.pods })

# ---------- 2. 판정: 표본 · 예산 · requests · 상위 pod ----------
if (-not $Measure) { Skip 'ram-0' 'runner mode: 1 sample, ram-report.md not written -- run with -Measure for 3 samples 600 s apart (operator, T101)' }
else {
    ClusterAssert 'ram-0' { return (Test-MeasureSamples $samples.ToArray() $sampleCount $interval $knob.applied) }
}
$verdict = @{ platform = 'FAIL'; data = 'FAIL' }
foreach ($pair in @(@('ram-1', 'platform', 'A'), @('ram-2', 'data', 'B'))) {
    $role = $pair[1]; $letter = $pair[2]
    ClusterAssert $pair[0] {
        if (-not $roles.ok) { return @('FAIL', "node roles unresolved: $($roles.error)") }
        $res = Test-NodeBudget $letter $role $roles[$role] $nodeSamples $nodeBudgetGiB[$role]
        $verdict[$role] = [string]$res[0]
        return $res
    }
}
$requests = @{ ok = $false; errors = @() }
$requestsError = 'not evaluated'
ClusterAssert 'ram-3' {
    if (-not $roles.ok) { $script:requestsError = "node roles unresolved: $($roles.error)"; return @('FAIL', $script:requestsError) }
    if (-not $podsRes.ok) { $script:requestsError = $podsRes.error; return @('FAIL', $podsRes.error) }
    $script:requests = Measure-NodeRequests (Items $podsRes.obj) $roles.platform $roles.data
    if (-not $script:requests.ok) { $script:requestsError = ($script:requests.errors -join '; '); return @('FAIL', $script:requestsError) }
    $a = $roles.platform; $b = $roles.data; $q = $script:requests
    return @('PASS', ("memory requests of non-terminal pods (spec.containers, kube_pod_container_resource_requests equivalent): " +
            "node A $a $(Format-GiB $q.containers[$a]) GiB (plan A14 ~$($planRequestsGiB.platform)), node B $b $(Format-GiB $q.containers[$b]) GiB (plan A14 ~$($planRequestsGiB.data)); " +
            "native sidecars: A $(Format-GiB $q.sidecars[$a]), B $(Format-GiB $q.sidecars[$b]) GiB; " +
            "$($q.pods) pod(s) counted, $($q.unscheduled) unscheduled, $($q.missing) container(s) without a memory request"))
}
$top = @{ ok = $false; rows = @(); error = 'not evaluated' }
ClusterAssert 'ram-4' {
    $letterOf = @{}
    if ($podsRes.ok -and $roles.ok) {
        foreach ($pd in @(Items $podsRes.obj)) {
            $node = [string](PropPath $pd @('spec', 'nodeName'))
            $letterOf["$(Ns $pd)/$(Name $pd)"] = if (Eq $node $roles.platform) { 'A' } elseif (Eq $node $roles.data) { 'B' } else { '-' }
        }
    }
    $reqOf = if ($script:requests.ok) { $script:requests.perPod } else { @{} }
    $script:top = Get-TopPodRows $podSamples $letterOf $reqOf $topPodCount
    if (-not $script:top.ok) { return @('FAIL', $script:top.error) }
    return @('PASS', "top $topPodCount pods by max memory over $($podSamples.Count) sample(s): $((@($script:top.rows | ForEach-Object { "$($_.key) $(Format-GiB ([decimal]$_.max * [decimal]1048576)) GiB ($($_.letter))" })) -join '; ')")
}

# ---------- 3. 배치 단언(노드 B = role=data) ----------
foreach ($target in $placementTargets) {
    ClusterAssert $target.id {
        if (-not $roles.ok) { return @('FAIL', "node roles unresolved: $($roles.error)") }
        if (-not $podsRes.ok) { return @('FAIL', $podsRes.error) }
        if (-not $depsRes.ok) { return @('FAIL', $depsRes.error) }
        return (Test-Placement $target.deployments (Items $depsRes.obj) (Items $podsRes.obj) $roles.data $placementRole)
    }
}

# ---------- 4. OCI 비용 · 예산(svc-verify 세션 — 운영자 자격) ----------
$ociIds = @('oci-1', 'oci-2', 'oci-3')
$ociGate = $null
$tenancyRaw = $env:JT_OCI_TENANCY_OCID
if ([string]::IsNullOrWhiteSpace($tenancyRaw)) {
    $ociGate = @('SKIP', 'operator-only: JT_OCI_TENANCY_OCID is not set (svc-verify usage/budget reads need the tenancy OCID and a live svc-verify session) -- SKIP, not PASS')
} elseif (-not (Test-TenancyOcid $tenancyRaw)) {
    $ociGate = @('FAIL', 'JT_OCI_TENANCY_OCID is not a tenancy OCID (expected ocid1.tenancy.oc1..<id>) -- refusing to call OCI')
} else {
    $script:tenancy = $tenancyRaw
    $oc = Get-Command oci -CommandType Application -ErrorAction SilentlyContinue
    if ($null -eq $oc) { $ociGate = @('SKIP', 'oci CLI not found on PATH (no svc-verify session here) -- SKIP, not PASS') }
    else {
        $script:ociExe = @($oc)[0].Source
        $v = Invoke-Oci @('--profile', $ociProfile, 'session', 'validate', '--local')
        $ociGate = Resolve-OciSessionGate $v $ociProfile   # $null = 유효 · SKIP = 세션 부재 · 만료만 · 그 밖 = [env] FAIL(리뷰 F4)
    }
}
if ($null -ne $ociGate) { foreach ($id in $ociIds) { Write-Status $id $ociGate } }
else {
    $auth = @('--profile', $ociProfile, '--auth', 'security_token')
    $range = Get-MonthRange ([DateTime]::UtcNow)
    $u = Invoke-OciJson ($auth + @('usage-api', 'usage-summary', 'request-summarized-usages', '--tenant-id', $script:tenancy, '--time-usage-started', $range.start,
            '--time-usage-ended', $range.end, '--granularity', 'MONTHLY', '--query-type', 'COST', '--group-by', '["service"]', '--output', 'json')) 'usage-api usage-summary request-summarized-usages'
    if (-not $u.ok) { Fail 'oci-1' $u.error } else { Write-Status 'oci-1' (Test-OciCompute $u.obj $range.label) }
    $bl = Invoke-OciJson ($auth + @('budgets', 'budget', 'budget', 'list', '--compartment-id', $script:tenancy, '--target-type', 'ALL', '--all', '--output', 'json')) 'budgets budget budget list'
    $budgetId = $null
    if (-not $bl.ok) { Fail 'oci-2' $bl.error }
    else {
        $script:budgetOcids = @(@(PropArr $bl.obj @('data')) | ForEach-Object { [string](Prop $_ 'id') } | Where-Object { $_.Length -gt 0 })
        $bx = Test-OciBudgets $bl.obj
        Write-Status 'oci-2' @($bx.status, $bx.detail)
        $budgetId = $bx.budgetId
    }
    if ([string]::IsNullOrEmpty($budgetId)) { Fail 'oci-3' 'not evaluated: oci-2 did not identify exactly one budget' }
    else {
        $rl = Invoke-OciJson ($auth + @('budgets', 'budget', 'alert-rule', 'list', '--budget-id', $budgetId, '--all', '--output', 'json')) 'budgets budget alert-rule list'
        if (-not $rl.ok) { Fail 'oci-3' $rl.error } else { Write-Status 'oci-3' (Test-OciAlertRules $rl.obj) }
    }
}

# ---------- 5. ram-report.md(-Measure에서만) ----------
if (-not $Measure) { Skip 'report-1' "runner mode -- $reportRel is written only with -Measure" }
else {
    $why = $null
    if ($null -ne $script:clusterReason) { $why = "cluster unavailable ($script:clusterReason)" }
    elseif (-not $roles.ok) { $why = "node roles unresolved: $($roles.error)" }
    else {
        $bad = @()
        if ($samples.Count -ne $sampleCount) { $bad += "collected $($samples.Count) of $sampleCount samples" }
        for ($j = 0; $j -lt $samples.Count; $j++) {
            $ns_ = $samples[$j].nodes
            if (-not $ns_.ok) { $bad += "sample $($j + 1): $($ns_.error)" }
            elseif (-not ($ns_.mi.ContainsKey($roles.platform) -and $ns_.mi.ContainsKey($roles.data))) { $bad += "sample $($j + 1): a node is missing from kubectl top nodes" }
        }
        if ($bad.Count -gt 0) { $why = "node samples incomplete: $($bad -join '; ')" }
    }
    if ($null -ne $why) { Fail 'report-1' "not written (the previous file is left as is): $why" }
    else {
        $tmp = $null
        try {
            $ctx = @{
                samples = @($samples); interval = $interval; knobApplied = $knob.applied; roles = $roles; budget = $nodeBudgetGiB; plan = $planRequestsGiB
                verdict = $verdict; requests = $requests; requestsError = $requestsError; top = $top; results = @($script:results)
            }
            $text = Format-Report $ctx
            $bytes = [Text.UTF8Encoding]::new($false).GetBytes($text)
            $dir = [IO.Path]::GetDirectoryName($reportPath)
            if (-not [IO.Directory]::Exists($dir)) { throw "directory $reportRel/.. does not exist" }
            $tmp = "$reportPath.tmp-$([guid]::NewGuid().ToString('N'))"
            [IO.File]::WriteAllBytes($tmp, $bytes)
            [IO.File]::Move($tmp, $reportPath, $true)
            $tmp = $null
            Pass 'report-1' "wrote $reportRel ($($bytes.Length) bytes; $($samples.Count) samples)"
        } catch {
            Fail 'report-1' "not written (the previous file is left as is): write failed: $(Mask-Text $_.Exception.Message)"
        } finally {
            if ($null -ne $tmp -and (Test-Path -LiteralPath $tmp)) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
        }
    }
}

# ---------- 6. 커밋된 ram-report.md — T101 산출물(두 모드 · 클러스터 불필요 · 리뷰 F1) ----------
# 판정은 머리 주석 「report-0」. 읽기 실패 문구의 전체 경로는 저장소 상대 경로로 바꾼다(픽스처 · 개인 경로가 출력에 남지 않게).
$repState = @{ exists = $false; text = $null; error = $null }
try {
    if (Test-Path -LiteralPath $reportPath -PathType Leaf) { $repState.exists = $true; $repState.text = [IO.File]::ReadAllText($reportPath, [Text.UTF8Encoding]::new($false)) }
} catch { $repState.exists = $true; $repState.error = Clip (Mask-Text (([string]$_.Exception.Message).Replace($reportPath, $reportRel))) 200 }
$getTasks = {
    try {
        if (-not (Test-Path -LiteralPath $tasksPath -PathType Leaf)) { return @{ lines = @(); error = "tasks.md is not a readable file: $tasksRel" } }
        return @{ lines = @([IO.File]::ReadAllText($tasksPath, [Text.UTF8Encoding]::new($false)) -split "`r?`n"); error = $null }
    } catch { return @{ lines = @(); error = "tasks.md unreadable ($tasksRel): $(Clip (Mask-Text (([string]$_.Exception.Message).Replace($tasksPath, $tasksRel))) 200)" } }
}
try { Write-Status 'report-0' @(Test-ReportCommitted $repState $getTasks $reportRel $reportOwnerTask $measureSamples $measureIntervalSec) }
catch { Fail 'report-0' "unhandled $($_.Exception.GetType().Name): $(Mask-Text $_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }

# ---------- 요약 ----------
Write-Host ''
Write-Host "$script:pass passed, $script:fail failed, $script:skip skipped"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }
