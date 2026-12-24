# tests/platform/workers-usage.tests.ps1 — Cloudflare Workers Free 한도 주간 검사(T097 · SC-007 · T101): Workers 일 요청 수 < 100k · Image Transformations 월 < 5,000
# Run (운영자 워크스테이션 · 주 1회 · 자동 스케줄 없음 — tasks.md T097 · T101):
#     $env:CF_ANALYTICS_TOKEN = <Account Analytics:Read 토큰 — 비밀번호 관리자에서 이 셸에만>; $env:CF_ACCOUNT_ID = <32자 16진 계정 id>
#     pwsh -NoProfile -File tests/platform/workers-usage.tests.ps1
#     → 마지막 줄 앞의 'report: | … |' 한 줄을 report.md(T101 기록 표)에 옮긴다. 끝나면 두 변수를 지운다(Remove-Item Env:CF_ANALYTICS_TOKEN, Env:CF_ACCOUNT_ID).
#     tests/platform/run-platform-tests.ps1이 인자 없이 부를 때는 토큰이 없으므로 두 단언이 SKIP이다(PASS 아님 · exit 0).
# Exit 0 = FAIL 0(PASS/SKIP만), 1 = FAIL ≥ 1. 외부 프레임워크 없음. 출력: `PASS|FAIL|SKIP <id>: …`, note · report 줄, 마지막 줄 `N passed, N failed, N skipped`.
# 인자: -Introspect만 받는다. 모르는 인자(오타 스위치 '-Introspct' · 값 등)는 오류 한 줄 `error: unknown argument(s) …`(-Introspect와 함께면
#   `schema error: …`) + exit 1 — 토큰을 읽거나 curl을 부르기 전에 멈춘다(fail closed). 그 줄에는 인자 이름만 적고 값은 개수만 적는다
#   (토큰을 인자로 잘못 붙여 넣어도 출력에 나오지 않게).
# 인트로스펙션 모드(운영자 1회용 · 읽기 전용 — 데이터셋 스키마를 모를 때):
#     pwsh -NoProfile -File tests/platform/workers-usage.tests.ps1 -Introspect      (CF_ANALYTICS_TOKEN만 필요 — 계정 id는 보내지 않는다)
#     GraphQL 인트로스펙션(__schema · __type)만 같은 curl 경로로 보내고 스키마 이름만 적는다: Query.viewer → viewer.accounts → 계정 형식,
#     계정 형식에서 이름에 image가 든 필드, `imagesUniqueTransformations`의 인자(이름 · 형식) · filter 입력 형식의 inputFields(이름 · 형식 · 종류) ·
#     결과 형식의 필드와 그 OBJECT 필드(sum · dimensions 등) 한 단계 아래 필드. 데이터 쿼리 0 · 데이터 행 0. 모든 줄이 `schema `로 시작한다
#     (그대로 붙여 넣어도 된다). 성공 exit 0 · 실패(토큰 없음 · curl · GraphQL 오류 · 필드 없음 · GraphQL 이름이 아닌 형식 이름) `schema error: …` + exit 1.
#     다음 쿼리에 끼우는 형식 이름은 GraphQL 이름(/\A[_A-Za-z][_0-9A-Za-z]*\z/)일 때만 쓴다 — 아니면 거기서 멈춘다.
#
# 단언:
#   wu-1  지난 7일(UTC — 오늘 포함, 오늘은 지금까지)의 날짜별 Workers 요청 수(계정 전체 · 스크립트 합) < 100,000(Workers Free 일 한도 · 100,000 = FAIL).
#         GraphQL Analytics `workersInvocationsAdaptive`(sum.requests · dimensions.date)를 datetime_geq = 6일 전 00:00Z · datetime_leq = 지금으로 조회하고
#         같은 날짜의 행은 더한다. 행 0 = 0건(PASS — 계정이 보이고 오류가 없고 데이터셋 값이 빈 목록일 때만; 값이 null이면 FAIL — 0건 증거가 아니다).
#   wu-2  당월(UTC 날짜 — 1일 ~ 오늘, 오늘은 지금까지) Image Transformations 고유 변환 수 < 5,000(Free 월 한도 · 5,000 = FAIL) —
#         `imagesUniqueTransformations`의 행마다 `transformations`(uint64)를 더한다. 필터는 날짜다: date_geq = 당월 1일 · date_leq = 오늘
#         (UTC · 둘 다 'YYYY-MM-DD' · 변수 형식 `Date` — 인트로스펙션한 filter 입력 필드 형식 그대로). detail의 창은 그 두 날짜('YYYY-MM-01..YYYY-MM-DD')다.
#         행이 날짜별로 나뉘어 오면(결과 형식에 date 필드가 있다) 합 = 일별 고유 수의 합 = 월 고유 수의 상한이다(엄격한 쪽 — 넘으면 운영자가
#         대시보드로 확인한다). transformations가 음이 아닌 정수(JSON 정수 값 또는 숫자만 든 문자열)가 아닌 행은 FAIL이다(fail closed).
#         계정 형식에는 `imagesUniqueTransformationsAccumulatedSinceStartOfMonth`도 있으나 쓰지 않는다(스키마를 읽지 않았다 — 인자 · 필드 미확인).
# 게이트(자격 = 운영자 몫 — plan A12 자격 매트릭스 「Cloudflare = Account Analytics:Read 토큰」):
#   CF_ANALYTICS_TOKEN 없음 → 두 단언 SKIP(PASS 아님 · curl 호출 0). 토큰은 있는데 CF_ACCOUNT_ID가 없거나 32자 소문자 16진이 아님 → FAIL(계정을 추측하지 않는다).
#   curl 없음 · 7.55.0 미만(-H @- 미지원) → [env] FAIL. 그 밖의 실패(curl 종료 코드 ≠ 0 · HTTP ≠ 200 · JSON 아님 · GraphQL errors · 계정 ≠ 1개 ·
#   데이터셋 없음 · 데이터셋 값 null · 읽을 수 없는 행)는 그 단언의 FAIL이다(fail closed).
# 자격 취급:
#   - 토큰은 이 프로세스 메모리와 curl의 stdin에만 있다: Authorization 헤더를 `-H @-`로 stdin에 쓰고 닫는다 — argv · 임시 파일 · 출력에 없다.
#     요청 본문(쿼리 + 변수 — 계정 id 포함, 비밀 아님) · 응답 · write-out 형식은 %TEMP%\workers-usage-<guid>-*에 두고 finally에서 지운다.
#   - curl: `-q`(.curlrc 무시 — 프록시 · trace 설정 주입 차단) · `-s -S` · `--max-time 30` · `--proto =https` · `-X POST` · 리다이렉트 미추적(-L 없음).
#     이름이 _PROXY로 끝나는 변수(대소문자 무관)와 SSLKEYLOGFILE · CURL_CA_BUNDLE · SSL_CERT_FILE · SSL_CERT_DIR는 curl 자식 환경에서 뺀다
#     (토큰이 프록시를 거치거나 TLS 키가 기록되지 않게 — 이름만 note 줄에 적는다, 값은 적지 않는다).
#   - 출력 마스킹: 토큰 → <token>, 계정 id → <account>, 홈 디렉터리 → ~ (ordinal).
# 검증 후 결정(VD — 운영자 실행에서 확인해 T101 report.md에 적는다): 데이터셋 · 필드 이름 · 변수 형식 · Free 계정의 조회 가능 기간(7일 창).
#   이름이 다르면 GraphQL errors 또는 「has no <dataset>」 FAIL로 드러난다.
#   wu-1(운영자 실행 2026-12-24 06:01 UTC · 06:32 UTC 재확인): `workersInvocationsAdaptive`의 datetime_geq/datetime_leq(변수 형식 `string` —
#   Cloudflare 문서 예제의 꼴) · sum.requests · dimensions.date가 받아들여졌다(행 0 = 0건 PASS).
#   wu-2: 06:01 UTC 실행에서 filter가 datetime_geq를 거부했다(unknown arg). 2026-12-24 06:32 UTC -Introspect로 확인(확정): 인자 = filter
#   (AccountImagesUniqueTransformationsFilter_InputObject!) · limit(uint64!) · orderBy, filter 입력 필드 = AND · OR · date · date_geq · date_gt ·
#   date_in · date_leq · date_lt · date_neq · date_notin(형식 Date — _in/_notin은 [Date!]), 결과 형식 AccountImagesUniqueTransformations의 필드 =
#   date(Date!) · transformations(uint64!). 같은 시각의 일반 실행은 date 필터를 받아들이고 `units`를 거부했다(unknown field "units") → 결과 필드를
#   transformations로, 날짜 변수 형식을 Date로 바꿨다. 다음 운영자 실행이 이 쿼리를 처음 재는 실행이다 — 다른 인자 · 필드가 거부되면 wu-2는
#   그 GraphQL 오류 문장으로 FAIL이다(fail closed).
param([switch]$Introspect)
# ---------- 인자 계약(리뷰 nit — tests/platform/reboot.tests.ps1 Get-ArgumentProblem 선례의 최소판): 토큰 · curl에 닿기 전에 판정한다 ----------
# $args(매개변수에 묶이지 않은 인자) → 사유 한 줄, 없으면 $null. 이름(-x · --x: 글자 하나 + 글자/숫자/_ 31개까지)만 적고 그 밖(값 · -a=b ·
#   긴 이름 · 빈 문자열)은 개수만 적는다 — 토큰을 인자로 잘못 붙여 넣어도 출력에 나오지 않게.
function Get-ArgumentProblem([object[]]$extra) {
    $names = [Collections.Generic.List[string]]::new(); $hidden = 0
    foreach ($a in @($extra)) {
        if ($null -eq $a) { continue }
        $s = [string]$a
        # 이름 상한 24자(리뷰 low 2026-12-24): '-'를 붙인 32자 16진 계정 id(a–f로 시작)가 이름 꼴로 보여 가려지지 않은 채 찍히지 않게 한다 — 그보다 길면 개수만 센다.
        if ([regex]::IsMatch($s, '\A--?[A-Za-z][A-Za-z0-9_]{0,23}\z')) { $names.Add($s) } else { $hidden++ }
    }
    if ($names.Count -eq 0 -and $hidden -eq 0) { return $null }
    $what = @()
    if ($names.Count -gt 0) { $what += ($names -join ' ') }
    if ($hidden -gt 0) { $what += "$hidden value(s) not shown" }
    return "unknown argument(s) $($what -join ' + ') (known: -Introspect) -- nothing was sent (fail closed)"
}
$argProblem = Get-ArgumentProblem $args
if ($null -ne $argProblem) { Write-Host "$(if ($Introspect) { 'schema ' })error: $argProblem"; exit 1 }
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$script:pass = 0
$script:fail = 0
$script:skip = 0
$script:token = $null
$script:account = $null
$script:curl = $null

$tokenEnvName = 'CF_ANALYTICS_TOKEN'
$accountEnvName = 'CF_ACCOUNT_ID'
$endpoint = 'https://api.cloudflare.com/client/v4/graphql'
$workersDailyLimit = 100000
$imagesMonthlyLimit = 5000
$windowDays = 7
$workersDataset = 'workersInvocationsAdaptive'
$imagesDataset = 'imagesUniqueTransformations'
$curlTimeoutSec = 30
$workersQuery = 'query WorkersDaily($accountTag: string, $since: string, $until: string) { viewer { accounts(filter: {accountTag: $accountTag}) { workersInvocationsAdaptive(limit: 10000, filter: {datetime_geq: $since, datetime_leq: $until}) { sum { requests } dimensions { date } } } } }'
# wu-2 쿼리는 Get-ImagesRequest가 만든다(날짜 필터 — 하네스 함수 케이스가 고정 시계로 본문을 시험한다)

# ---------- 결과 헬퍼 ----------
function Clip([string]$s, [int]$max = 600) {
    if ($null -eq $s) { return '' }
    $s = (($s -replace "`r`n", ' ') -replace "`n", ' ') -replace "`r", ' '
    if ($s.Length -gt $max) { return $s.Substring(0, $max) + '...' } else { return $s }
}
function Pass([string]$id, [string]$detail) { $script:pass++; Write-Host "PASS ${id}: $(Clip $detail)" }
function Fail([string]$id, [string]$detail) { $script:fail++; Write-Host "FAIL ${id}: $(Clip $detail)" }
function Skip([string]$id, [string]$detail) { $script:skip++; Write-Host "SKIP ${id}: $(Clip $detail)" }
function Write-Status([string]$id, [string]$status, [string]$detail) {
    switch ($status) { 'PASS' { Pass $id $detail } 'SKIP' { Skip $id $detail } default { Fail $id $detail } }
}
function Eq([string]$a, [string]$b) { return [string]::Equals($a, $b, [StringComparison]::Ordinal) }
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
# 속성 값이 JSON null인가($true) — Prop은 빈 배열도 함수 반환에서 $null로 풀리므로 null과 빈 목록을 가르려면 값을 반환하지 않고 그 자리에서 본다.
#   속성이 없으면 $false(없음은 Has-Prop이 따로 가른다). $null을 왼쪽에 둔다(오른쪽 배열은 원소 비교가 된다).
function Test-PropNull($obj, [string]$name) {
    if ($null -eq $obj) { return $false }
    if ($obj -is [Collections.IDictionary]) { foreach ($k in $obj.Keys) { if (Eq "$k" $name) { return ($null -eq $obj[$k]) } }; return $false }
    foreach ($p in $obj.PSObject.Properties) { if (Eq $p.Name $name) { return ($null -eq $p.Value) } }
    return $false
}
function PropPath($obj, [string[]]$path) { $cur = $obj; foreach ($n in $path) { $cur = Prop $cur $n; if ($null -eq $cur) { return $null } }; return $cur }
function PropArr($obj, [string[]]$path) { $v = PropPath $obj $path; if ($null -eq $v) { return @() }; return @($v) }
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
function Mask-Text([string]$s) {
    if ([string]::IsNullOrEmpty($s)) { return $s }
    $pairs = @()
    if (-not [string]::IsNullOrEmpty($script:token)) { $pairs += , @($script:token, '<token>') }
    if (-not [string]::IsNullOrEmpty($script:account)) { $pairs += , @($script:account, '<account>') }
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
    }
}

# ---------- 순수 함수(하네스 함수 케이스가 직접 부른다) ----------
function Test-AccountId([string]$v) { return ($null -ne $v) -and [regex]::IsMatch($v, '\A[0-9a-f]{32}\z') }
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
# 조회 창(UTC) → @{ dates(오래된 날짜부터 $days개 — 마지막 = 오늘); since(첫 날 00:00Z); until(지금 — 초); month(당월 1일 00:00Z — 참고 값); label;
#   monthDate(당월 1일 'YYYY-MM-DD'); today(오늘 'YYYY-MM-DD') } — monthDate · today = wu-2 날짜 필터 값이자 wu-2 detail의 창
function Get-UsageWindows([DateTime]$nowUtc, [int]$days) {
    $c = [Globalization.CultureInfo]::InvariantCulture
    $u = $nowUtc.ToUniversalTime()
    $today = [DateTime]::new($u.Year, $u.Month, $u.Day, 0, 0, 0, [DateTimeKind]::Utc)
    $dates = @(for ($i = $days - 1; $i -ge 0; $i--) { $today.AddDays(-$i).ToString('yyyy-MM-dd', $c) })
    $month = [DateTime]::new($u.Year, $u.Month, 1, 0, 0, 0, [DateTimeKind]::Utc)
    return @{ dates = $dates; since = $today.AddDays( - ($days - 1)).ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", $c); until = $u.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", $c)
        month = $month.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", $c); label = "$($dates[0])..$($dates[$dates.Count - 1])"
        monthDate = $month.ToString('yyyy-MM-dd', $c); today = $today.ToString('yyyy-MM-dd', $c) }
}
# wu-2 요청 → @{ query; variables(순서 = accountTag · since · until) }. 날짜 필터(date_geq = 당월 1일 · date_leq = 오늘 — 'YYYY-MM-DD').
#   날짜 변수 형식 `Date`와 결과 필드 `transformations`는 2026-12-24 -Introspect로 확인했다(filter 입력 필드 형식 Date · 결과 필드 date ·
#   transformations — `units`는 unknown field로 거부됐다). accountTag는 wu-1과 같은 `string`(받아들여짐). 선택은 transformations 하나 — 행 합만 쓴다.
function Get-ImagesRequest($window, [string]$accountTag) {
    $q = 'query ImagesMonth($accountTag: string, $since: Date, $until: Date) { viewer { accounts(filter: {accountTag: $accountTag}) { imagesUniqueTransformations(limit: 10000, filter: {date_geq: $since, date_leq: $until}) { transformations } } } }'
    return @{ query = $q; variables = [ordered]@{ accountTag = $accountTag; since = [string]$window.monthDate; until = [string]$window.today } }
}
# curl 결과 + 응답 본문 → @{ ok; obj(파싱한 JSON); error } — curl 종료 코드 · HTTP · JSON · GraphQL errors까지(데이터 모양은 보지 않는다)
function Read-GraphQLEnvelope([int]$curlExit, [string]$curlErr, [string]$httpCode, [string]$body, [string]$endpointShown) {
    if ($curlExit -ne 0) { return @{ ok = $false; obj = $null; error = "[env] curl exit $curlExit for POST ${endpointShown}: $(Clip (First-Line $curlErr) 200)" } }
    if (-not (Eq $httpCode '200')) { return @{ ok = $false; obj = $null; error = "HTTP $httpCode from ${endpointShown}: $(Clip $body 200)" } }
    if ([string]::IsNullOrWhiteSpace($body)) { return @{ ok = $false; obj = $null; error = "response from $endpointShown is not JSON: empty body" } }
    $obj = $null
    # 날짜 문자열은 문자열 그대로 둔다(-DateKind String, pwsh 7.5+) — 없으면 ISO 날짜-시각이 DateTime으로 바뀌어 date 형식 검사가 깨진다
    $jsonArgs = @{ Depth = 64 }
    if ((Get-Command ConvertFrom-Json).Parameters.ContainsKey('DateKind')) { $jsonArgs['DateKind'] = 'String' }
    try { $obj = $body | ConvertFrom-Json @jsonArgs } catch { return @{ ok = $false; obj = $null; error = "response from $endpointShown is not JSON: $(Clip $_.Exception.Message 200)" } }
    $errs = @(PropArr $obj @('errors'))
    if ($errs.Count -gt 0) { return @{ ok = $false; obj = $null; error = "GraphQL error: $((@($errs | ForEach-Object { [string](Prop $_ 'message') })) -join '; ')" } }
    return @{ ok = $true; obj = $obj; error = '' }
}
# curl 결과 + 응답 본문 → @{ ok; rows; error }
function Read-GraphQLResponse([int]$curlExit, [string]$curlErr, [string]$httpCode, [string]$body, [string]$dataset, [string]$endpointShown) {
    $envl = Read-GraphQLEnvelope $curlExit $curlErr $httpCode $body $endpointShown
    if (-not $envl.ok) { return @{ ok = $false; rows = @(); error = $envl.error } }
    $obj = $envl.obj
    $accounts = @(PropArr $obj @('data', 'viewer', 'accounts'))
    if ($accounts.Count -ne 1) { return @{ ok = $false; rows = @(); error = "account not visible to this token (data.viewer.accounts has $($accounts.Count) entries)" } }
    if (-not (Has-Prop $accounts[0] $dataset)) { return @{ ok = $false; rows = @(); error = "data.viewer.accounts[0] has no $dataset (confirm the dataset name on the first operator run)" } }
    # 값이 null이면 0건이 아니다 — 빈 목록만 0건이다(리뷰 F6: null이 'no invocation rows (0 requests)' PASS로 숨지 않게)
    if (Test-PropNull $accounts[0] $dataset) { return @{ ok = $false; rows = @(); error = "data.viewer.accounts[0].$dataset is null (only an empty list means 0 rows; null is not evidence)" } }
    return @{ ok = $true; rows = @(PropArr $accounts[0] @($dataset)); error = '' }
}
# Workers 행 → @{ status; detail; max; maxDate; today }
function Test-WorkersDaily($rows, $window, [int]$limit = 100000) {
    $list = @($rows | Where-Object { $null -ne $_ })
    $per = [Collections.Generic.Dictionary[string, decimal]]::new([StringComparer]::Ordinal)
    foreach ($row in $list) {
        $dRaw = PropPath $row @('dimensions', 'date'); $date = [string]$dRaw
        if (-not [regex]::IsMatch($date, '\A\d{4}-\d\d-\d\d\z')) { return @{ status = 'FAIL'; detail = "unreadable Workers row: date '$dRaw'"; max = $null; maxDate = ''; today = $null } }
        $rRaw = PropPath $row @('sum', 'requests'); $req = ConvertTo-Decimal $rRaw
        if ($null -eq $req -or $req -lt 0) { return @{ status = 'FAIL'; detail = "unreadable Workers row: requests '$rRaw'"; max = $null; maxDate = ''; today = $null } }
        if ($per.ContainsKey($date)) { $per[$date] += $req } else { $per[$date] = $req }
    }
    $keys = [Collections.Generic.List[string]]::new($per.Keys); $keys.Sort([StringComparer]::Ordinal)
    $over = @($keys | Where-Object { $per[$_] -ge $limit })
    $dates = @($window.dates)
    $todayKey = [string]$dates[$dates.Count - 1]
    $today = if ($per.ContainsKey($todayKey)) { $per[$todayKey] } else { [decimal]0 }
    if ($over.Count -gt 0) {
        return @{ status = 'FAIL'; detail = "Workers requests reached the Free daily limit $limit on $((@($over | ForEach-Object { "$_ ($(Format-Count $per[$_]))" })) -join ', ') -- window $($window.label)"; max = $null; maxDate = ''; today = $today }
    }
    if ($list.Count -eq 0) {
        return @{ status = 'PASS'; detail = "Workers requests per UTC day $($window.label) ($($dates.Count) day(s)): no invocation rows (0 requests) -- every day < $limit (Workers Free daily limit)"; max = [decimal]0; maxDate = '-'; today = $today }
    }
    $max = [decimal]-1; $maxDate = ''
    foreach ($k in $keys) { if ($per[$k] -gt $max) { $max = $per[$k]; $maxDate = $k } }   # 오래된 날짜부터 — 동률이면 앞 날짜
    return @{ status = 'PASS'; detail = "Workers requests per UTC day $($window.label) ($($dates.Count) day(s)): max $(Format-Count $max) on $maxDate, today so far $(Format-Count $today) -- every day < $limit (Workers Free daily limit; $($list.Count) row(s))"
        max = $max; maxDate = $maxDate; today = $today }
}
# 속성 값을 풀지 않고 그대로 돌려준다(속성 없음 = $null). Prop은 한 원소 배열을 함수 반환에서 원소로 풀어 [3]을 3으로 읽는다 —
#   ConvertTo-Count가 목록을 거부할 수 있게 쉼표 연산자로 감싸 돌려준다.
function PropRaw($obj, [string]$name) {
    if ($null -eq $obj) { return $null }
    if ($obj -is [Collections.IDictionary]) { foreach ($k in $obj.Keys) { if (Eq "$k" $name) { return , $obj[$k] } }; return $null }
    foreach ($p in $obj.PSObject.Properties) { if (Eq $p.Name $name) { return , $p.Value } }
    return $null
}
# 음이 아닌 정수 → [decimal], 아니면 $null(fail closed). 받는 것: JSON 정수 값(2.0 같은 정수 값의 수 포함)과 숫자만 든 문자열(uint64를
#   문자열로 내는 직렬화 — ASCII 숫자 20자리까지). 거부: 소수 · 음수 · 지수 표기 · 공백 · 빈 문자열 · bool · null · 객체 · 목록.
function ConvertTo-Count($v) {
    if ($v -is [array] -or $null -eq $v) { return $null }
    if ($v -is [string] -and -not [regex]::IsMatch($v, '\A[0-9]{1,20}\z')) { return $null }
    $d = ConvertTo-Decimal $v
    if ($null -eq $d -or $d -lt 0 -or $d -ne [decimal]::Truncate($d)) { return $null }
    return $d
}
# Image Transformations 행 → @{ status; detail; transformations(행 합 — 읽을 수 없는 행이 있으면 $null) }. 창 = 날짜 필터 값(당월 1일..오늘)
function Test-ImagesMonthly($rows, $window, [int]$limit = 5000) {
    $list = @($rows | Where-Object { $null -ne $_ })
    $sum = [decimal]0
    foreach ($row in $list) {
        $raw = PropRaw $row 'transformations'; $u = ConvertTo-Count $raw
        if ($null -eq $u) {
            $shown = if ($raw -is [array]) { '[list]' } elseif ($raw -is [Management.Automation.PSCustomObject] -or $raw -is [Collections.IDictionary]) { '{object}' } else { [string]$raw }
            return @{ status = 'FAIL'; detail = "unreadable Image Transformations row: transformations '$shown' (not a non-negative integer)"; transformations = $null }
        }
        $sum += $u
    }
    $base = "Image Transformations month-to-date ($($window.monthDate)..$($window.today)): $(Format-Count $sum) unique transformation(s)"
    if ($sum -ge $limit) { return @{ status = 'FAIL'; detail = "$base >= $limit (Free monthly limit; $($list.Count) row(s))"; transformations = $sum } }
    return @{ status = 'PASS'; detail = "$base < $limit (Free monthly limit; $($list.Count) row(s))"; transformations = $sum }
}

# ---------- -Introspect 순수 함수(스키마 이름만 — 데이터 쿼리 없음) ----------
# 인트로스펙션 형식 참조(kind · name · ofType) → GraphQL 표기(NON_NULL → T! · LIST → [T] · 이름). null · 이름 없음 · 너무 깊음 → ?
function Format-TypeRef($t, [int]$depth = 0) {
    if ($null -eq $t -or $depth -gt 10) { return '?' }
    $kind = [string](Prop $t 'kind')
    if (Eq $kind 'NON_NULL') { return (Format-TypeRef (Prop $t 'ofType') ($depth + 1)) + '!' }
    if (Eq $kind 'LIST') { return '[' + (Format-TypeRef (Prop $t 'ofType') ($depth + 1)) + ']' }
    $n = [string](Prop $t 'name')
    if ([string]::IsNullOrEmpty($n)) { return '?' }
    return $n
}
# 감싼 형식(NON_NULL · LIST)을 벗긴 가장 안쪽 형식 → @{ name; kind } (없으면 둘 다 '')
function Get-NamedType($t) {
    $cur = $t
    for ($i = 0; $i -le 10 -and $null -ne $cur; $i++) {
        $kind = [string](Prop $cur 'kind')
        if ((Eq $kind 'NON_NULL') -or (Eq $kind 'LIST')) { $cur = Prop $cur 'ofType'; continue }
        return @{ name = [string](Prop $cur 'name'); kind = $kind }
    }
    return @{ name = ''; kind = '' }
}
# GraphQL 이름인가 — 서버가 돌려준 형식 이름을 다음 쿼리에 끼우기 전에 본다(따옴표 · 괄호 · 공백 · 줄바꿈이 쿼리에 들어가지 않게)
function Test-GraphQLName([string]$s) { return ($null -ne $s) -and [regex]::IsMatch($s, '\A[_A-Za-z][_0-9A-Za-z]*\z') }
function Find-ByName($items, [string]$name) {
    foreach ($x in @($items)) { if ($null -ne $x -and (Eq ([string](Prop $x 'name')) $name)) { return $x } }
    return $null
}
function New-IntroResult([bool]$ok, $lines, [string]$err, [int]$requests) { return @{ ok = $ok; lines = @($lines.ToArray()); error = $err; requests = $requests } }
# 이름 검사 실패 문장($null = 통과)
function Get-NameError([string]$step, [string]$name, [string]$what) {
    if (Test-GraphQLName $name) { return $null }
    return "${step}: unexpected type name '$(Clip $name 80)' for $what (not a GraphQL name -- refusing to build the next query)"
}
# 인트로스펙션 단계(요청은 $post가 보낸다 — param($query) → @{ ok; obj; error }):
#   IntroQueryType(Query 형식의 viewer) → IntroViewer(viewer 형식의 accounts) → IntroAccount(계정 형식의 필드 · 인자) →
#   IntroDataset(filter 입력 형식 · 결과 형식 — 별칭 filterType · resultType) → IntroNested(결과 형식의 OBJECT 필드 형식 — 별칭 n0, n1, …).
#   반환 @{ ok; lines('schema ' 접두 없이 — 호출자가 붙인다); error('<단계>: <이유>'); requests }. 데이터 쿼리는 만들지 않는다.
function Invoke-ImagesIntrospection([scriptblock]$post, [string]$dataset = 'imagesUniqueTransformations') {
    $tr = 'kind name ofType { kind name ofType { kind name ofType { kind name ofType { kind name ofType { kind name } } } } }'
    $lines = [Collections.Generic.List[string]]::new()
    $n = 0
    # 1. Query 형식의 viewer 필드 → viewer 형식 이름
    $n++; $e = & $post ('query IntroQueryType { __schema { queryType { name fields { name type { ' + $tr + ' } } } } }')
    if (-not $e.ok) { return (New-IntroResult $false $lines "IntroQueryType: $($e.error)" $n) }
    $qt = PropPath $e.obj @('data', '__schema', 'queryType')
    $qtName = [string](Prop $qt 'name')
    $vf = Find-ByName (PropArr $qt @('fields')) 'viewer'
    if ($null -eq $vf) { return (New-IntroResult $false $lines 'IntroQueryType: the query type has no field viewer' $n) }
    $vt = Get-NamedType (Prop $vf 'type')
    $ne = Get-NameError 'IntroQueryType' $vt.name "${qtName}.viewer"; if ($null -ne $ne) { return (New-IntroResult $false $lines $ne $n) }
    # 2. viewer 형식의 accounts 필드 → 계정 형식 이름
    $n++; $e = & $post ('query IntroViewer { __type(name: "' + $vt.name + '") { name kind fields { name type { ' + $tr + ' } } } }')
    if (-not $e.ok) { return (New-IntroResult $false $lines "IntroViewer: $($e.error)" $n) }
    $vty = PropPath $e.obj @('data', '__type')
    if ($null -eq $vty) { return (New-IntroResult $false $lines "IntroViewer: __type($($vt.name)) is null" $n) }
    $af = Find-ByName (PropArr $vty @('fields')) 'accounts'
    if ($null -eq $af) { return (New-IntroResult $false $lines "IntroViewer: $($vt.name) has no field accounts" $n) }
    $at = Get-NamedType (Prop $af 'type')
    $ne = Get-NameError 'IntroViewer' $at.name "$($vt.name).accounts"; if ($null -ne $ne) { return (New-IntroResult $false $lines $ne $n) }
    $lines.Add("path: ${qtName}.viewer -> $($vt.name).accounts -> $($at.name)")
    # 3. 계정 형식의 필드(인자 포함) → 데이터셋 필드 · 인자 · filter 형식 · 결과 형식
    $n++; $e = & $post ('query IntroAccount { __type(name: "' + $at.name + '") { name kind fields { name args { name type { ' + $tr + ' } } type { ' + $tr + ' } } } }')
    if (-not $e.ok) { return (New-IntroResult $false $lines "IntroAccount: $($e.error)" $n) }
    $aty = PropPath $e.obj @('data', '__type')
    if ($null -eq $aty) { return (New-IntroResult $false $lines "IntroAccount: __type($($at.name)) is null" $n) }
    $afields = @(PropArr $aty @('fields'))
    $img = [Collections.Generic.List[string]]::new()
    foreach ($f in $afields) { $fn = [string](Prop $f 'name'); if ($fn.IndexOf('image', [StringComparison]::OrdinalIgnoreCase) -ge 0 -and -not $img.Contains($fn)) { $img.Add($fn) } }
    $img.Sort([StringComparer]::Ordinal)
    $lines.Add("image-fields: $($at.name) has $(if ($img.Count -gt 0) { $img -join ', ' } else { 'none' })")
    $df = Find-ByName $afields $dataset
    if ($null -eq $df) { return (New-IntroResult $false $lines "IntroAccount: $($at.name) has no field $dataset" $n) }
    $dt = Get-NamedType (Prop $df 'type')
    $lines.Add("field: $($at.name).${dataset}: $(Format-TypeRef (Prop $df 'type')) ($($dt.kind))")
    $dargs = @(PropArr $df @('args'))
    if ($dargs.Count -eq 0) { $lines.Add("arg: $dataset has no arguments") }
    foreach ($a in $dargs) { $ant = Get-NamedType (Prop $a 'type'); $lines.Add("arg: ${dataset}($([string](Prop $a 'name')): $(Format-TypeRef (Prop $a 'type'))) ($($ant.kind))") }
    $fa = Find-ByName $dargs 'filter'
    $ft = if ($null -ne $fa) { Get-NamedType (Prop $fa 'type') } else { $null }
    $wantFilter = ($null -ne $ft) -and (Eq $ft.kind 'INPUT_OBJECT')
    $wantResult = Eq $dt.kind 'OBJECT'
    if ($wantFilter) { $ne = Get-NameError 'IntroAccount' $ft.name "the filter argument of $dataset"; if ($null -ne $ne) { return (New-IntroResult $false $lines $ne $n) } }
    if ($wantResult) { $ne = Get-NameError 'IntroAccount' $dt.name "the result of $dataset"; if ($null -ne $ne) { return (New-IntroResult $false $lines $ne $n) } }
    # 4. filter 입력 형식 · 결과 형식(별칭 둘을 한 요청에 — 해당하는 것만)
    $parts = @()
    if ($wantFilter) { $parts += 'filterType: __type(name: "' + $ft.name + '") { name kind inputFields { name type { ' + $tr + ' } } }' }
    if ($wantResult) { $parts += 'resultType: __type(name: "' + $dt.name + '") { name kind fields { name type { ' + $tr + ' } } }' }
    $dsData = $null
    if ($parts.Count -gt 0) {
        $n++; $e = & $post ('query IntroDataset { ' + ($parts -join ' ') + ' }')
        if (-not $e.ok) { return (New-IntroResult $false $lines "IntroDataset: $($e.error)" $n) }
        $dsData = Prop $e.obj 'data'
    }
    if ($wantFilter) {
        $fo = Prop $dsData 'filterType'
        if ($null -eq $fo) { return (New-IntroResult $false $lines "IntroDataset: __type($($ft.name)) is null" $n) }
        $inf = @(PropArr $fo @('inputFields'))
        if ($inf.Count -eq 0) { $lines.Add("filter-input: $($ft.name) has no input fields") }
        foreach ($x in $inf) { $xt = Get-NamedType (Prop $x 'type'); $lines.Add("filter-input: $($ft.name).$([string](Prop $x 'name')): $(Format-TypeRef (Prop $x 'type')) ($($xt.kind))") }
    } elseif ($null -eq $fa) { $lines.Add("filter-input: ($dataset has no filter argument)") }
    else { $lines.Add("filter-input: (the filter argument type $($ft.name) is $($ft.kind), not INPUT_OBJECT)") }
    $nested = [Collections.Generic.List[object]]::new()
    if ($wantResult) {
        $ro = Prop $dsData 'resultType'
        if ($null -eq $ro) { return (New-IntroResult $false $lines "IntroDataset: __type($($dt.name)) is null" $n) }
        $rf = @(PropArr $ro @('fields'))
        if ($rf.Count -eq 0) { $lines.Add("result-field: $($dt.name) has no fields") }
        foreach ($x in $rf) {
            $xn = [string](Prop $x 'name'); $xt = Get-NamedType (Prop $x 'type')
            $lines.Add("result-field: $($dt.name).${xn}: $(Format-TypeRef (Prop $x 'type')) ($($xt.kind))")
            if (Eq $xt.kind 'OBJECT') {
                $ne = Get-NameError 'IntroDataset' $xt.name "$($dt.name).${xn}"; if ($null -ne $ne) { return (New-IntroResult $false $lines $ne $n) }
                $nested.Add(@{ field = $xn; type = $xt.name })
            }
        }
    } else { $lines.Add("result-field: (the result type $($dt.name) is $($dt.kind), not OBJECT)") }
    # 5. 결과 형식의 OBJECT 필드 형식 — 한 단계 아래(sum · dimensions 등)
    if ($nested.Count -gt 0) {
        $np = @(for ($i = 0; $i -lt $nested.Count; $i++) { 'n' + $i + ': __type(name: "' + $nested[$i].type + '") { name kind fields { name type { ' + $tr + ' } } }' })
        $n++; $e = & $post ('query IntroNested { ' + ($np -join ' ') + ' }')
        if (-not $e.ok) { return (New-IntroResult $false $lines "IntroNested: $($e.error)" $n) }
        for ($i = 0; $i -lt $nested.Count; $i++) {
            $no = PropPath $e.obj @('data', "n$i")
            if ($null -eq $no) { return (New-IntroResult $false $lines "IntroNested: __type($($nested[$i].type)) is null" $n) }
            $nf = @(PropArr $no @('fields'))
            if ($nf.Count -eq 0) { $lines.Add("nested-field: $($dt.name).$($nested[$i].field) -> $($nested[$i].type) has no fields") }
            foreach ($x in $nf) { $xt = Get-NamedType (Prop $x 'type'); $lines.Add("nested-field: $($dt.name).$($nested[$i].field) -> $($nested[$i].type).$([string](Prop $x 'name')): $(Format-TypeRef (Prop $x 'type')) ($($xt.kind))") }
        }
    }
    return (New-IntroResult $true $lines '' $n)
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
# GraphQL POST 한 번 → @{ code(curl 종료); err(마스킹한 stderr); http(코드); body(마스킹한 응답) }. 임시 파일(본문 · 응답 · 형식)은 finally에서 지운다.
function Invoke-GraphQLRaw([string]$query, $variables, [string[]]$withhold) {
    $utf8 = [Text.UTF8Encoding]::new($false)
    $tmp = [IO.Path]::GetTempPath(); $tag = [guid]::NewGuid().ToString('N')
    $bodyFile = Join-Path $tmp "workers-usage-$tag-body.json"; $outFile = Join-Path $tmp "workers-usage-$tag-out.json"; $fmtFile = Join-Path $tmp "workers-usage-$tag-fmt.txt"
    try {
        [IO.File]::WriteAllText($bodyFile, (ConvertTo-Json -InputObject ([ordered]@{ query = $query; variables = $variables }) -Depth 10 -Compress), $utf8)
        [IO.File]::WriteAllText($fmtFile, '%{http_code}', $utf8)
        $argv = @('-q', '-s', '-S', '--max-time', "$curlTimeoutSec", '--proto', '=https', '-X', 'POST', '-H', '@-', '--data-binary', "@$bodyFile", '-o', $outFile, '-w', "@$fmtFile", $endpoint)
        $r = Invoke-Process $script:curl $argv "Authorization: Bearer $($script:token)`nContent-Type: application/json`n" $withhold ($curlTimeoutSec + 15)
        $resp = if (Test-Path -LiteralPath $outFile -PathType Leaf) { Mask-Text ([IO.File]::ReadAllText($outFile, $utf8)) } else { '' }
        return @{ code = $r.code; err = $r.err; http = $r.out.Trim(); body = $resp }
    } finally { Remove-WithRetry @($bodyFile, $outFile, $fmtFile) }
}
# 데이터 쿼리 한 번 → Read-GraphQLResponse 결과
function Invoke-GraphQL([string]$query, $variables, [string]$dataset, [string[]]$withhold) {
    $x = Invoke-GraphQLRaw $query $variables $withhold
    return (Read-GraphQLResponse $x.code $x.err $x.http $x.body $dataset $endpoint)
}
# curl 찾기 + 판 확인(≥ 7.55.0). 성공 = $null(그리고 $script:curl 설정), 실패 = '[env] …' 문장
function Resolve-Curl([string[]]$withhold) {
    $c = Get-Command curl -CommandType Application -ErrorAction SilentlyContinue
    if ($null -eq $c) { return '[env] curl not found on PATH' }
    $script:curl = @($c)[0].Source
    $vr = Invoke-Process $script:curl @('-q', '--version') '' $withhold 30
    if ($vr.code -ne 0) { return "[env] 'curl -q --version' failed (exit $($vr.code)): $(Clip (First-Line $vr.err) 200)" }
    $cv = Get-CurlVersion $vr.out
    if (-not $cv.ok) { return "[env] $($cv.reason)" }
    return $null
}
# -Introspect 출력 한 줄: 'schema ' 접두 · 마스킹(토큰 · 계정 id · 홈) · 줄바꿈 제거
function Write-Schema([string]$s) { Write-Host "schema $(Clip (Mask-Text $s) 2000)" }

$withhold = @(Get-WithheldEnvNames @([Environment]::GetEnvironmentVariables().Keys | ForEach-Object { [string]$_ }))

# ---------- -Introspect: 스키마 이름만(운영자 1회용 · 읽기 전용 · 데이터 쿼리 0 · 모든 줄 'schema ') ----------
if ($Introspect) {
    $ie = $null
    $tok = [Environment]::GetEnvironmentVariable($tokenEnvName)
    if ([string]::IsNullOrWhiteSpace($tok)) { $ie = "$tokenEnvName is not set (-Introspect needs the Account Analytics:Read token in this shell)" }
    else {
        $script:token = $tok
        # 계정 id는 보내지 않는다 — 셸에 있으면 출력 마스킹에만 쓴다(32자 16진일 때만 — 짧은 값이 다른 글자를 가리지 않게)
        $acct = [Environment]::GetEnvironmentVariable($accountEnvName)
        if (Test-AccountId $acct) { $script:account = $acct }
        $ie = Resolve-Curl $withhold
    }
    $ok = $false
    if ($null -ne $ie) { Write-Schema "error: $ie" }
    else {
        if ($withhold.Count -gt 0) { Write-Schema "note: not passing $($withhold -join ', ') to curl (proxy / TLS trust / key-log variables would reroute or expose the token)" }
        # 요청 = 인트로스펙션 쿼리만 · variables {} — 데이터 쿼리와 같은 curl 경로(stdin 토큰 · -q · https만 · 리다이렉트 없음 · 변수 제외 · 임시 파일 삭제)
        $post = { param($q) $x = Invoke-GraphQLRaw $q ([ordered]@{}) $withhold; return (Read-GraphQLEnvelope $x.code $x.err $x.http $x.body $endpoint) }
        $res = Invoke-ImagesIntrospection $post $imagesDataset
        foreach ($l in @($res.lines)) { Write-Schema $l }
        if ($res.ok) { $ok = $true; Write-Schema "done: introspection only ($($res.requests) request(s)) -- no data query was sent, no data rows printed" }
        else { Write-Schema "error: $($res.error)" }
    }
    $script:token = $null   # 출력(마스킹)이 끝난 뒤에 지운다
    if ($ok) { exit 0 } else { exit 1 }
}

# ---------- 0. 게이트 ----------
$ids = @('wu-1', 'wu-2')
$gate = $null
$tok = [Environment]::GetEnvironmentVariable($tokenEnvName)
if ([string]::IsNullOrWhiteSpace($tok)) {
    $gate = @('SKIP', "operator weekly run (no automatic schedule): $tokenEnvName is not set -- SKIP, not PASS (Account Analytics:Read token; T101 records the first run in report.md)")
} else {
    $script:token = $tok
    $acct = [Environment]::GetEnvironmentVariable($accountEnvName)
    if (-not (Test-AccountId $acct)) { $gate = @('FAIL', "$accountEnvName is not set or not a 32-hex Cloudflare account id ($tokenEnvName is set -- refusing to guess the account)") }
    else {
        $script:account = $acct
        $ce = Resolve-Curl $withhold
        if ($null -ne $ce) { $gate = @('FAIL', $ce) }
    }
}
if ($null -ne $gate) { foreach ($id in $ids) { Write-Status $id $gate[0] $gate[1] } }
else {
    if ($withhold.Count -gt 0) { Write-Host "note: not passing $($withhold -join ', ') to curl (proxy / TLS trust / key-log variables would reroute or expose the token)" }
    $win = Get-UsageWindows ([DateTime]::UtcNow) $windowDays
    # ---------- wu-1 Workers 일 요청 수 ----------
    $wq = Invoke-GraphQL $workersQuery ([ordered]@{ accountTag = $script:account; since = $win.since; until = $win.until }) $workersDataset $withhold
    $w1 = if ($wq.ok) { Test-WorkersDaily $wq.rows $win $workersDailyLimit } else { @{ status = 'FAIL'; detail = $wq.error; max = $null; maxDate = ''; today = $null } }
    Write-Status 'wu-1' $w1.status $w1.detail
    # ---------- wu-2 Image Transformations 월 누계 ----------
    $ir = Get-ImagesRequest $win $script:account
    $iq = Invoke-GraphQL $ir.query $ir.variables $imagesDataset $withhold
    $w2 = if ($iq.ok) { Test-ImagesMonthly $iq.rows $win $imagesMonthlyLimit } else { @{ status = 'FAIL'; detail = $iq.error; transformations = $null } }
    Write-Status 'wu-2' $w2.status $w2.detail
    # ---------- report.md 한 줄(운영자가 T101 표에 옮긴다 — 값만, id 없음) ----------
    $wPart = if ($null -ne $w1.max) { "Workers max/day $(Format-Count $w1.max) ($($w1.maxDate)), today $(Format-Count $w1.today)" } elseif ($null -ne $w1.today) { "Workers max/day >= $workersDailyLimit, today $(Format-Count $w1.today)" } else { 'Workers max/day ?, today ?' }
    $iPart = if ($null -ne $w2.transformations) { "Image Transformations MTD $(Format-Count $w2.transformations)" } else { 'Image Transformations MTD ?' }
    Write-Host "report: | $([DateTime]::UtcNow.ToString('yyyy-MM-dd HH:mm', [Globalization.CultureInfo]::InvariantCulture)) UTC | $wPart | $iPart | wu-1 $($w1.status), wu-2 $($w2.status) |"
}
$script:token = $null   # 메모리에서 지운다(프로세스가 곧 끝나지만 이후 코드가 쓰지 않게)

# ---------- 요약 ----------
Write-Host ''
Write-Host "$script:pass passed, $script:fail failed, $script:skip skipped"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }
