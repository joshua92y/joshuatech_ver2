# tests/platform/workers-usage.tests.ps1 하네스 단위 테스트(T097 — Cloudflare Workers 일 요청 수 · Image Transformations 월 누계, 운영자 주간 검사).
# Run: pwsh -NoProfile -File tests/scripts/workers-usage-tests.tests.ps1
# Exit 0 = all pass, 1 = failures. 외부 테스트 프레임워크 없음(tests/scripts/ram-budget-tests.tests.ps1과 같은 구조).
# 배치 이유: 러너 tests/platform/run-platform-tests.ps1은 자기 폴더의 *.tests.ps1을 발견·실행하므로 이 파일은 tests/scripts/에 둔다.
#
# 무엇을 지키나(tasks.md T097 · T101 · spec SC-007 · plan A12 자격 매트릭스 — Cloudflare `Account Analytics:Read` 토큰):
#   - 토큰(CF_ANALYTICS_TOKEN)이 없으면 두 단언 SKIP(PASS 아님) · curl 호출 0 — 자동 스케줄이 없고 운영자가 워크스테이션에서 주 1회 돌린다.
#   - 토큰이 있는데 계정(CF_ACCOUNT_ID, 32자 16진)이 없거나 틀리면 FAIL · curl 호출 0. curl 부재 · 7.55.0 미만은 [env] FAIL.
#   - 토큰은 argv · 임시 파일 · 출력 어디에도 없다 — Authorization 헤더는 curl의 stdin(-H @-)으로만 건넨다(가짜 curl이 stdin에서 확인한다).
#     curl은 -q(.curlrc 무시) · --proto =https · 리다이렉트 미추적 · 프록시/TLS 신뢰/키 기록 환경 변수(이름 끝 _PROXY · SSLKEYLOGFILE ·
#     CURL_CA_BUNDLE · SSL_CERT_FILE · SSL_CERT_DIR)를 자식 환경에서 뺀다(이름만 note 줄에 적는다).
#   - wu-1: 지난 7일(UTC, 오늘 포함)의 날짜별 Workers 요청 수 < 100,000(같은 날짜의 행은 더한다 · 경계 100,000 = FAIL).
#     wu-2: 당월 Image Transformations 고유 변환 수 < 5,000(행의 `transformations` 합 · 경계 5,000 = FAIL). 필터는 날짜(date_geq = 당월 1일 ·
#     date_leq = 오늘, 'YYYY-MM-DD' · 변수 형식 `Date`) — 2026-12-24 운영자 실행: datetime_geq 거부(unknown arg) → -Introspect로 filter 입력
#     필드(Date)와 결과 필드(date · transformations)를 확인했고 `units`는 거부됐다(unknown field). 옛 datetime 꼴 · `units`가 이미지 쿼리에 남지 않는다.
#     wu-2 detail의 창은 실제 날짜('YYYY-MM-01..YYYY-MM-DD')다. transformations가 음이 아닌 정수가 아닌 행은 FAIL이다.
#   - GraphQL 오류 · HTTP ≠ 200 · JSON 아님 · 계정 0/2개 · 데이터셋 없음 · 데이터셋 값 null(빈 목록만 0건 — 리뷰 F6) · 읽을 수 없는 행은
#     FAIL(fail closed). 임시 파일 잔존 0.
#   - 모르는 인자(오타 스위치 '-Introspct' 등)는 오류 한 줄(인자 이름만 — 값은 개수만) · curl 호출 0 · exit 1(fail closed — 리뷰 nit).
#   - -Introspect(운영자 1회용 읽기 전용 모드): 인트로스펙션 쿼리(__schema · __type)만 보낸다 — 데이터 쿼리 0 · 계정 id · 변수 없음.
#     출력은 모두 'schema '로 시작하는 줄(스키마 이름만 — 데이터 행 · PASS/FAIL 줄 · 빈 줄 없음), 성공 exit 0 · 실패(토큰 없음 · GraphQL 오류 ·
#     필드 없음 · GraphQL 이름이 아닌 형식 이름) exit 1. 같은 curl 경로(stdin 토큰 · -q · https만 · 리다이렉트 없음 · 프록시/TLS 변수 제외)를 쓴다.
#     토큰을 되풀이하는 GraphQL 오류는 <token>으로 가리고, 프록시 변수가 있으면 첫 줄이 이름만 적은 'schema note:' 줄이다(리뷰 nit — W17 · W18).
#
# 방식 1 — E2E 케이스(W*): 케이스마다 임시 픽스처(%TEMP%/wutest-<guid>)에 하네스 사본(repo/tests/platform/workers-usage.tests.ps1) ·
#   가짜 curl(bin/curl.cmd 심 → bin/fake-curl.ps1 · 응답 curl-resp/<workers|images|Intro*>.{exit,code,body,err} · 판 curl-version.txt ·
#   기대 토큰 expected-token.txt · 기록 curl-calls.log)를 만들고 사본을 자식 pwsh로 실행한다. 자식 PATH = 픽스처 bin + 지금 PATH에서
#   kubectl.* · oci.* · curl.* 파일이 있는 디렉터리를 뺀 나머지 — 실제 curl · 네트워크에 닿지 않는다(실행마다 첫 curl이 심인지 확인).
#   자식의 HOME · USERPROFILE · APPDATA · LOCALAPPDATA는 픽스처 home/이다(운영자의 실제 홈 · ~/.cloudflared · ~/.curlrc에 닿지 않는다).
# 방식 2 — 함수 케이스(WF*): 하네스 파일을 AST로 읽어 최상위 함수만 동적 모듈에 넣고 순수 함수를 표로 시험한다.
#
# 환경 변수: WORKERS_USAGE_HARNESS_SCRIPT(변이 시험 — 요약 줄에 ' (script override: …)') · WORKERS_USAGE_HARNESS_TESTS_ONLY(쉼표 목록 — ' (filtered: …)').
# 실행 시간: E2E 케이스 하나에 가짜 curl 0–6번(-Introspect 케이스가 6번) → 케이스당 약 2–8초, 전체 약 1–1.5분(메모리가 빠듯하면 더 걸린다).
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$scriptOverride = -not [string]::IsNullOrEmpty($env:WORKERS_USAGE_HARNESS_SCRIPT)
$harnessPath = if ($scriptOverride) { $env:WORKERS_USAGE_HARNESS_SCRIPT } else { Join-Path $repo 'tests/platform/workers-usage.tests.ps1' }
$token = 't097-synthetic-analytics-token'
$account = 'aaaaaaaabbbbbbbbccccccccdddddddd'
$endpoint = 'https://api.cloudflare.com/client/v4/graphql'
$sep = [IO.Path]::PathSeparator
$ci = [Globalization.CultureInfo]::InvariantCulture
$script:pass = 0
$script:fail = 0
$script:fixtures = @()
$script:known = @()
$script:only = @()
if (-not [string]::IsNullOrWhiteSpace($env:WORKERS_USAGE_HARNESS_TESTS_ONLY)) {
    $script:only = @($env:WORKERS_USAGE_HARNESS_TESTS_ONLY.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_.Length -gt 0 })
}
$script:sw = [Diagnostics.Stopwatch]::StartNew()

function Assert([string]$name, [bool]$cond, [string]$detail) {
    if ($cond) { $script:pass++; Write-Host "PASS $name" }
    else { $script:fail++; Write-Host "FAIL $name -- $detail" }
}
function Test-Same([string]$a, [string]$b) { return [string]::Equals($a, $b, [StringComparison]::Ordinal) }
function Has-Text([string]$s, [string]$needle) { return ($null -ne $s -and $s.IndexOf($needle, [StringComparison]::Ordinal) -ge 0) }
function In-Set($arr, [string]$v) { foreach ($x in @($arr)) { if (Test-Same "$x" $v) { return $true } }; return $false }
function Test-Case([string]$id, [string]$title, [scriptblock]$body) {
    $caseId = $id
    $script:known += $caseId
    if ($script:only.Count -gt 0 -and @($script:only | Where-Object { Test-Same $_ $caseId }).Count -eq 0) { return }
    Write-Host "-- ${caseId}: $title"
    $caseWatch = [Diagnostics.Stopwatch]::StartNew()
    try { . $body }
    catch { $script:fail++; Write-Host "FAIL $caseId -- unhandled $($_.Exception.GetType().Name): $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }
    Write-Host "   [$caseId took $($caseWatch.Elapsed.TotalSeconds.ToString('0.0', $ci))s]"
}

# ---------- 가짜 curl(픽스처 bin/fake-curl.ps1) — 실제 네트워크에 닿지 않는다 ----------
$fakeCurl = @'
# 가짜 curl(tests/scripts/workers-usage-tests.tests.ps1이 픽스처 bin/에 쓴다).
# --version: ..\curl-version.txt를 낸다. POST: --data-binary @<파일>의 본문으로 key(인트로스펙션 연산 이름 Intro* | workers | images)를 정하고 ..\curl-resp\<key>.{exit,code,body,err}로
# 답한다(-o 파일에 본문, -w @<형식 파일>의 %{http_code}를 코드로 바꿔 stdout). stdin(-H @-)의 Authorization 줄은 ..\expected-token.txt와 대조만 하고
# 값은 기록하지 않는다. 기록: ..\curl-calls.log(줄 = kind TAB auth TAB ctype TAB 보인 환경 변수 TAB 인자들(0x1F) TAB 본문)
$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetDirectoryName($PSScriptRoot)
$utf8 = [Text.UTF8Encoding]::new($false)
function Split-CommandLine([string]$s) {
    $bs = [char]92; $dq = [char]34
    $res = [Collections.Generic.List[string]]::new()
    $sb = [Text.StringBuilder]::new(); $inQ = $false; $have = $false; $i = 0
    while ($i -lt $s.Length) {
        $c = $s[$i]
        if ($c -eq $bs) {
            $n = 0
            while ($i -lt $s.Length -and $s[$i] -eq $bs) { $n++; $i++ }
            if ($i -lt $s.Length -and $s[$i] -eq $dq) {
                if ($n -ge 2) { [void]$sb.Append($bs, [int][Math]::Floor($n / 2)) }
                if ($n % 2 -eq 1) { [void]$sb.Append($dq); $i++ }
            } else { [void]$sb.Append($bs, $n) }
            $have = $true
            continue
        }
        if ($c -eq $dq) { $inQ = -not $inQ; $have = $true; $i++; continue }
        if (-not $inQ -and ($c -eq [char]32 -or $c -eq [char]9)) { if ($have) { $res.Add($sb.ToString()); [void]$sb.Clear(); $have = $false }; $i++; continue }
        [void]$sb.Append($c); $have = $true; $i++
    }
    if ($have) { $res.Add($sb.ToString()) }
    return , $res.ToArray()
}
function After([string[]]$a, [string]$flag) { for ($i = 0; $i -lt $a.Count - 1; $i++) { if ([string]::Equals($a[$i], $flag, [StringComparison]::Ordinal)) { return $a[$i + 1] } }; return $null }
$argv = Split-CommandLine ([string]$env:FAKE_CURL_ARGV)
$stdin = ''
try { $stdin = [Console]::In.ReadToEnd() } catch { $stdin = '' }
$seen = @()
foreach ($n in @('HTTPS_PROXY', 'HTTP_PROXY', 'ALL_PROXY', 'NO_PROXY', 'FTP_PROXY', 'SSLKEYLOGFILE', 'CURL_CA_BUNDLE', 'SSL_CERT_FILE', 'SSL_CERT_DIR')) {
    if (-not [string]::IsNullOrEmpty([Environment]::GetEnvironmentVariable($n))) { $seen += $n }
}
$logPath = [IO.Path]::Combine($root, 'curl-calls.log')
function Write-Log([string]$kind, [string]$auth, [string]$ctype, [string]$body) {
    $line = "$kind`t$auth`t$ctype`t$($seen -join ',')`t$($argv -join [string][char]31)`t$($body -replace "`r", '' -replace "`n", ' ')"
    for ($j = 0; $j -lt 40; $j++) { try { [IO.File]::AppendAllText($logPath, $line + "`n", $utf8); break } catch { [Threading.Thread]::Sleep(25) } }
}
if ($argv -contains '--version') {
    Write-Log 'version' '-' '-' ''
    [Console]::Out.Write([IO.File]::ReadAllText([IO.Path]::Combine($root, 'curl-version.txt'), $utf8))
    exit 0
}
$bodyArg = After $argv '--data-binary'; $outArg = After $argv '-o'; $fmtArg = After $argv '-w'
$body = ''
if ($null -ne $bodyArg -and $bodyArg.StartsWith('@', [StringComparison]::Ordinal)) { $body = [IO.File]::ReadAllText($bodyArg.Substring(1), $utf8) }
# 인트로스펙션 연산(query Intro<이름>)을 먼저 가른다 — 데이터 쿼리로 잘못 분류되지 않게
$im = [regex]::Match($body, 'query (Intro[A-Za-z]+)')
$kind = if ($im.Success) { $im.Groups[1].Value } elseif ($body.Contains('workersInvocationsAdaptive')) { 'workers' } elseif ($body.Contains('imagesUniqueTransformations')) { 'images' } else { 'unknown' }
$expected = [IO.File]::ReadAllText([IO.Path]::Combine($root, 'expected-token.txt'), $utf8)
$lines = @(($stdin -replace "`r", '') -split "`n")
$auth = 'absent'
foreach ($l in $lines) { if ($l.StartsWith('Authorization:', [StringComparison]::OrdinalIgnoreCase)) { $auth = if ([string]::Equals($l, "Authorization: Bearer $expected", [StringComparison]::Ordinal)) { 'match' } else { 'mismatch' } } }
$ctype = if ($lines -contains 'Content-Type: application/json') { 'json' } else { 'none' }
Write-Log $kind $auth $ctype $body
$dir = [IO.Path]::Combine($root, 'curl-resp')
$exitPath = [IO.Path]::Combine($dir, "$kind.exit")
if (-not [IO.File]::Exists($exitPath)) { [Console]::Error.WriteLine("fake-curl: no fixture response for: $kind"); exit 1 }
$code = [int]([IO.File]::ReadAllText($exitPath, $utf8).Trim())
if ($code -ne 0) { [Console]::Error.Write([IO.File]::ReadAllText([IO.Path]::Combine($dir, "$kind.err"), $utf8)); exit $code }
if ($null -ne $outArg) { [IO.File]::WriteAllText($outArg, [IO.File]::ReadAllText([IO.Path]::Combine($dir, "$kind.body"), $utf8), $utf8) }
$http = [IO.File]::ReadAllText([IO.Path]::Combine($dir, "$kind.code"), $utf8).Trim()
if ($null -ne $fmtArg -and $fmtArg.StartsWith('@', [StringComparison]::Ordinal)) { [Console]::Out.Write([IO.File]::ReadAllText($fmtArg.Substring(1), $utf8).Replace('%{http_code}', $http)) }
exit 0
'@
$crlf = "`r`n"
$shim = (@('@echo off', 'set "FAKE_CURL_ARGV=%*"', "`"$([Environment]::ProcessPath)`" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File `"%~dp0fake-curl.ps1`"", 'exit /b %ERRORLEVEL%') -join $crlf) + $crlf

function Get-SafePath {
    $keep = [Collections.Generic.List[string]]::new()
    foreach ($p in "$env:PATH".Split($sep)) {
        if ([string]::IsNullOrWhiteSpace($p)) { continue }
        try { if (-not [IO.Directory]::Exists($p)) { continue } } catch { continue }
        $hit = $false
        foreach ($pat in @('kubectl.*', 'oci.*', 'curl.*', 'kubectl', 'oci', 'curl')) {
            try { if (@([IO.Directory]::EnumerateFiles($p, $pat)).Count -gt 0) { $hit = $true; break } } catch { $hit = $true; break }
        }
        if (-not $hit) { $keep.Add($p) }
    }
    return ($keep -join $sep)
}
$script:safePath = Get-SafePath
function Find-FirstCommand([string]$pathValue, [string]$name) {
    $exts = @('') + @("$env:PATHEXT".Split(';') | Where-Object { $_.Length -gt 0 }) + @('.ps1')
    foreach ($p in "$pathValue".Split($sep)) {
        if ([string]::IsNullOrWhiteSpace($p)) { continue }
        foreach ($e in $exts) {
            $cand = $null
            try { $cand = Join-Path $p ($name + $e) } catch { continue }
            if (Test-Path -LiteralPath $cand -PathType Leaf) { return $cand }
        }
    }
    return $null
}

# ---------- 시나리오 ----------
function Json($o) { return (ConvertTo-Json -InputObject $o -Depth 30 -Compress) }
function Get-Window([DateTime]$now) {
    $today = [DateTime]::new($now.Year, $now.Month, $now.Day, 0, 0, 0, [DateTimeKind]::Utc)
    $dates = @(for ($i = 6; $i -ge 0; $i--) { $today.AddDays(-$i).ToString('yyyy-MM-dd', $ci) })
    $m = [DateTime]::new($now.Year, $now.Month, 1, 0, 0, 0, [DateTimeKind]::Utc)
    # monthDate · today = wu-2 날짜 필터 값(date_geq · date_leq — 'YYYY-MM-DD')
    return @{ dates = $dates; label = "$($dates[0])..$($dates[6])"; since = $today.AddDays(-6).ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", $ci); month = $m.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", $ci)
        monthDate = $m.ToString('yyyy-MM-dd', $ci); today = $today.ToString('yyyy-MM-dd', $ci) }
}
# Workers 행 = @(날짜 인덱스 0..6, 요청 수) — 인덱스 6 = 오늘
function New-WorkersBody([object[]]$rows, $w) {
    $items = @(foreach ($r in $rows) { [ordered]@{ sum = [ordered]@{ requests = $r[1] }; dimensions = [ordered]@{ date = $w.dates[[int]$r[0]] } } })
    return (Json ([ordered]@{ data = [ordered]@{ viewer = [ordered]@{ accounts = @([ordered]@{ workersInvocationsAdaptive = $items }) } }; errors = $null }))
}
function New-ImagesBody([object[]]$counts) {
    # 결과 필드 = transformations(2026-12-24 -Introspect: AccountImagesUniqueTransformations.transformations: uint64!)
    $items = @(foreach ($u in $counts) { [ordered]@{ transformations = $u } })
    return (Json ([ordered]@{ data = [ordered]@{ viewer = [ordered]@{ accounts = @([ordered]@{ imagesUniqueTransformations = $items }) } }; errors = $null }))
}
# 좋은 주: 날짜별 1200 · 1000+500 · 900 · 2100 · 1800 · 1300 · 400(오늘) → 최대 2100(인덱스 3), 행 8개
$goodWorkersRows = @(@(0, 1200), @(1, 1000), @(1, 500), @(2, 900), @(3, 2100), @(4, 1800), @(5, 1300), @(6, 400))
function New-Responses($w) {
    return @{
        workers = @{ exit = 0; code = '200'; body = (New-WorkersBody $goodWorkersRows $w); err = '' }
        images  = @{ exit = 0; code = '200'; body = (New-ImagesBody @(7, 5)); err = '' }
    }
}
# 인트로스펙션 형식 참조: TyN = 이름 있는 형식(kind · name) · TyW = 감싼 형식(NON_NULL | LIST)
function TyN([string]$kind, [string]$name) { return [ordered]@{ kind = $kind; name = $name; ofType = $null } }
function TyW([string]$kind, $inner) { return [ordered]@{ kind = $kind; name = $null; ofType = $inner } }
function IntroOk($o) { return @{ exit = 0; code = '200'; body = (Json $o); err = '' } }
$imgFilter = 'AccountImagesUniqueTransformationsFilter_InputObject'
$imgResult = 'AccountImagesUniqueTransformations'
$imgDims = 'AccountImagesUniqueTransformationsDimensions'
$imgSum = 'AccountImagesUniqueTransformationsSum'
# 인트로스펙션 5단계 응답(Query → viewer → account → 필터 · 결과 형식 → 한 단계 아래 형식). 데이터 응답(workers · images)도 둔다 —
# -Introspect가 데이터 쿼리를 보내면 기록에 workers/images 종류가 남아 단언이 잡는다.
function New-IntroResponses($w) {
    $resp = New-Responses $w
    $resp['IntroQueryType'] = IntroOk ([ordered]@{ data = [ordered]@{ __schema = [ordered]@{ queryType = [ordered]@{ name = 'Query'; fields = @(
                        [ordered]@{ name = 'cost'; type = (TyN 'SCALAR' 'Float') },
                        [ordered]@{ name = 'viewer'; type = (TyN 'OBJECT' 'viewer') }) } } } })
    $resp['IntroViewer'] = IntroOk ([ordered]@{ data = [ordered]@{ __type = [ordered]@{ name = 'viewer'; kind = 'OBJECT'; fields = @(
                    [ordered]@{ name = 'budget'; type = (TyN 'SCALAR' 'uint64') },
                    [ordered]@{ name = 'accounts'; type = (TyW 'NON_NULL' (TyW 'LIST' (TyW 'NON_NULL' (TyN 'OBJECT' 'account')))) }) } } })
    $resp['IntroAccount'] = IntroOk ([ordered]@{ data = [ordered]@{ __type = [ordered]@{ name = 'account'; kind = 'OBJECT'; fields = @(
                    [ordered]@{ name = 'workersInvocationsAdaptive'; args = @([ordered]@{ name = 'limit'; type = (TyW 'NON_NULL' (TyN 'SCALAR' 'uint64')) }); type = (TyW 'LIST' (TyN 'OBJECT' 'AccountWorkersInvocationsAdaptive')) },
                    [ordered]@{ name = 'imagesUniqueTransformations'; args = @(
                            [ordered]@{ name = 'filter'; type = (TyW 'NON_NULL' (TyN 'INPUT_OBJECT' $imgFilter)) },
                            [ordered]@{ name = 'limit'; type = (TyW 'NON_NULL' (TyN 'SCALAR' 'uint64')) },
                            [ordered]@{ name = 'orderBy'; type = (TyW 'LIST' (TyW 'NON_NULL' (TyN 'ENUM' 'AccountImagesUniqueTransformationsOrderBy'))) })
                        type = (TyW 'NON_NULL' (TyW 'LIST' (TyW 'NON_NULL' (TyN 'OBJECT' $imgResult))))
                    },
                    [ordered]@{ name = 'imagesRequestsAdaptiveGroups'; args = @(); type = (TyW 'LIST' (TyN 'OBJECT' 'AccountImagesRequestsAdaptiveGroups')) }) } } })
    $resp['IntroDataset'] = IntroOk ([ordered]@{ data = [ordered]@{
                filterType = [ordered]@{ name = $imgFilter; kind = 'INPUT_OBJECT'; inputFields = @(
                        [ordered]@{ name = 'date_geq'; type = (TyN 'SCALAR' 'Date') },
                        [ordered]@{ name = 'date_leq'; type = (TyN 'SCALAR' 'Date') },
                        [ordered]@{ name = 'AND'; type = (TyW 'LIST' (TyW 'NON_NULL' (TyN 'INPUT_OBJECT' $imgFilter))) }) }
                resultType = [ordered]@{ name = $imgResult; kind = 'OBJECT'; fields = @(
                        [ordered]@{ name = 'units'; type = (TyW 'NON_NULL' (TyN 'SCALAR' 'uint64')) },
                        [ordered]@{ name = 'dimensions'; type = (TyN 'OBJECT' $imgDims) },
                        [ordered]@{ name = 'sum'; type = (TyN 'OBJECT' $imgSum) }) }
            } })
    $resp['IntroNested'] = IntroOk ([ordered]@{ data = [ordered]@{
                n0 = [ordered]@{ name = $imgDims; kind = 'OBJECT'; fields = @([ordered]@{ name = 'date'; type = (TyN 'SCALAR' 'Date') }) }
                n1 = [ordered]@{ name = $imgSum; kind = 'OBJECT'; fields = @([ordered]@{ name = 'units'; type = (TyN 'SCALAR' 'uint64') }) }
            } })
    return $resp
}
$introLines = @(
    'schema path: Query.viewer -> viewer.accounts -> account',
    'schema image-fields: account has imagesRequestsAdaptiveGroups, imagesUniqueTransformations',
    "schema field: account.imagesUniqueTransformations: [$imgResult!]! (OBJECT)",
    "schema arg: imagesUniqueTransformations(filter: $imgFilter!) (INPUT_OBJECT)",
    'schema arg: imagesUniqueTransformations(limit: uint64!) (SCALAR)',
    'schema arg: imagesUniqueTransformations(orderBy: [AccountImagesUniqueTransformationsOrderBy!]) (ENUM)',
    "schema filter-input: $imgFilter.date_geq: Date (SCALAR)",
    "schema filter-input: $imgFilter.date_leq: Date (SCALAR)",
    "schema filter-input: $imgFilter.AND: [$imgFilter!] (INPUT_OBJECT)",
    "schema result-field: $imgResult.units: uint64! (SCALAR)",
    "schema result-field: $imgResult.dimensions: $imgDims (OBJECT)",
    "schema result-field: $imgResult.sum: $imgSum (OBJECT)",
    "schema nested-field: $imgResult.dimensions -> $imgDims.date: Date (SCALAR)",
    "schema nested-field: $imgResult.sum -> $imgSum.units: uint64 (SCALAR)",
    'schema done: introspection only (5 request(s)) -- no data query was sent, no data rows printed'
)

# ---------- 픽스처 ----------
function New-Fixture($responses, [bool]$withCurl = $true, [string]$version = "curl 8.10.1 (Windows) libcurl/8.10.1 Schannel zlib/1.3`nRelease-Date: 2024-09-18`n") {
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('wutest-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    $script:fixtures += $dir
    $utf8 = [Text.UTF8Encoding]::new($false)
    foreach ($sub in @('bin', 'tmp', 'curl-resp', 'repo/tests/platform', 'home/AppData/Roaming', 'home/AppData/Local')) { New-Item -ItemType Directory -Path (Join-Path $dir $sub) -Force | Out-Null }
    [IO.File]::WriteAllText((Join-Path $dir 'marker.txt'), 'workers-usage harness fixture', $utf8)
    if ($withCurl) {
        [IO.File]::WriteAllText((Join-Path $dir 'bin/curl.cmd'), $shim, $utf8)
        [IO.File]::WriteAllText((Join-Path $dir 'bin/fake-curl.ps1'), $fakeCurl, $utf8)
    }
    [IO.File]::WriteAllText((Join-Path $dir 'curl-version.txt'), $version, $utf8)
    [IO.File]::WriteAllText((Join-Path $dir 'expected-token.txt'), $token, $utf8)
    foreach ($k in @($responses.Keys)) {
        $v = $responses[$k]
        [IO.File]::WriteAllText((Join-Path $dir "curl-resp/$k.exit"), "$([int]$v.exit)", $utf8)
        [IO.File]::WriteAllText((Join-Path $dir "curl-resp/$k.code"), [string]$v.code, $utf8)
        [IO.File]::WriteAllText((Join-Path $dir "curl-resp/$k.body"), [string]$v.body, $utf8)
        [IO.File]::WriteAllText((Join-Path $dir "curl-resp/$k.err"), [string]$v.err, $utf8)
    }
    if (Test-Path -LiteralPath $harnessPath -PathType Leaf) { Copy-Item -LiteralPath $harnessPath -Destination (Join-Path $dir 'repo/tests/platform/workers-usage.tests.ps1') }
    return $dir
}
function Remove-Fixture {
    foreach ($f in $script:fixtures) {
        $leaf = Split-Path $f -Leaf
        if (-not $leaf.StartsWith('wutest-', [StringComparison]::Ordinal) -or -not (Test-Path -LiteralPath (Join-Path $f 'marker.txt') -PathType Leaf)) { Write-Host "NOTE: not removing unrecognized fixture path $f"; continue }
        for ($i = 0; $i -lt 5; $i++) {
            Remove-Item -LiteralPath $f -Recurse -Force -ErrorAction SilentlyContinue
            if (-not (Test-Path -LiteralPath $f)) { break }
            Start-Sleep -Milliseconds 400
        }
    }
    $script:fixtures = @()
}
$guardNames = @('SSLKEYLOGFILE', 'CURL_CA_BUNDLE', 'SSL_CERT_FILE', 'SSL_CERT_DIR')
# $envSet: 이름 → 값($null = 지움). 기본: 토큰 · 계정 = 합성 값. 이 프로세스에서 물려받는 프록시 · TLS 변수는 자식에게서 지운다(결정적 실행).
# $scriptArgs: 하네스 사본에 넘길 인자(예: @('-Introspect')) — -File <사본> 뒤에 붙는다.
function Invoke-Harness([string]$dir, [hashtable]$envSet = @{}, [bool]$withCurl = $true, [int]$timeoutSec = 120, [string[]]$scriptArgs = @()) {
    $h = Join-Path $dir 'repo/tests/platform/workers-usage.tests.ps1'
    if (-not (Test-Path -LiteralPath $h -PathType Leaf)) { return @{ out = "<missing harness: $harnessPath>"; err = ''; code = 127; wall = 0.0; timedOut = $false } }
    $bin = Join-Path $dir 'bin'
    $childPath = $bin + $sep + $script:safePath
    $first = Find-FirstCommand $childPath 'curl'
    if ($withCurl) {
        if (-not [string]::Equals($first, (Join-Path $bin 'curl.cmd'), [StringComparison]::OrdinalIgnoreCase)) { return @{ out = "<refusing to run: the first curl on the child PATH is '$first', not the fixture shim>"; err = ''; code = 125; wall = 0.0; timedOut = $false } }
    } elseif ($null -ne $first) { return @{ out = "<refusing to run: 'curl' is reachable on the child PATH ($first)>"; err = ''; code = 125; wall = 0.0; timedOut = $false } }
    $psi = [Diagnostics.ProcessStartInfo]::new([Environment]::ProcessPath)
    foreach ($x in @(@('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $h) + @($scriptArgs))) { $psi.ArgumentList.Add([string]$x) }
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.Environment['PATH'] = $childPath
    $psi.Environment['TMP'] = Join-Path $dir 'tmp'
    $psi.Environment['TEMP'] = Join-Path $dir 'tmp'
    foreach ($k in @($psi.Environment.Keys)) { if ($k.EndsWith('_PROXY', [StringComparison]::OrdinalIgnoreCase) -or (In-Set $guardNames $k.ToUpperInvariant())) { [void]$psi.Environment.Remove($k) } }
    $psi.Environment['CF_ANALYTICS_TOKEN'] = $token
    $psi.Environment['CF_ACCOUNT_ID'] = $account
    foreach ($k in @($envSet.Keys)) { if ($null -eq $envSet[$k]) { [void]$psi.Environment.Remove([string]$k) } else { $psi.Environment[[string]$k] = [string]$envSet[$k] } }
    # 자식의 홈 = 픽스처 home/($envSet이 덮을 수 없다 — 실제 홈의 ~/.cloudflared · ~/.curlrc 등에 닿지 않는다)
    $fixtureHome = Join-Path $dir 'home'
    $psi.Environment['HOME'] = $fixtureHome
    $psi.Environment['USERPROFILE'] = $fixtureHome
    $psi.Environment['APPDATA'] = Join-Path $fixtureHome 'AppData\Roaming'
    $psi.Environment['LOCALAPPDATA'] = Join-Path $fixtureHome 'AppData\Local'
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $p = [Diagnostics.Process]::Start($psi)
    $ot = $p.StandardOutput.ReadToEndAsync()
    $et = $p.StandardError.ReadToEndAsync()
    $timedOut = -not $p.WaitForExit($timeoutSec * 1000)
    if ($timedOut) { try { $p.Kill($true) } catch { }; $null = $p.WaitForExit(10000) } else { $p.WaitForExit() }
    $null = $ot.Wait(15000); $null = $et.Wait(15000)
    $wall = $sw.Elapsed.TotalSeconds
    $code = if ($timedOut) { 124 } else { $p.ExitCode }
    $out = if ($ot.IsCompleted) { $ot.Result } else { '<stdout not drained>' }
    $err = if ($et.IsCompleted) { $et.Result } else { '<stderr not drained>' }
    $p.Dispose()
    return @{ out = ($out -replace "`r`n", "`n"); err = ($err -replace "`r`n", "`n"); code = $code; wall = $wall; timedOut = $timedOut }
}

# ---------- 결과 도우미 ----------
function Get-Lines($r) { return @(($r.out.TrimEnd("`n")) -split "`n") }
function Format-Result($r) {
    $lines = @(Get-Lines $r)
    $tail = if ($lines.Count -gt 14) { @('...') + $lines[($lines.Count - 14)..($lines.Count - 1)] } else { $lines }
    return "code=$($r.code) wall=$([Math]::Round([double]$r.wall, 1))s timedOut=$($r.timedOut) out=[$($tail -join ' | ')] err=[$($r.err.Trim())]"
}
function Get-Summary($r) { $l = @(Get-Lines $r); if ($l.Count -eq 0) { return '' }; return [string]$l[$l.Count - 1] }
function Get-IdResult($r, [string]$id) {
    $hits = @(@(Get-Lines $r) | Where-Object { $l = $_; @(@('PASS', 'FAIL', 'SKIP') | Where-Object { $l.StartsWith("$_ ${id}: ", [StringComparison]::Ordinal) }).Count -gt 0 })
    if ($hits.Count -ne 1) { return @{ n = $hits.Count; status = ''; detail = ''; line = ($hits -join ' || ') } }
    $l = [string]$hits[0]
    return @{ n = 1; status = $l.Substring(0, 4); detail = $l.Substring(("XXXX ${id}: ").Length); line = $l }
}
function Assert-IdExact([string]$name, $r, [string]$id, [string]$status, [string[]]$details) {
    $x = Get-IdResult $r $id
    Assert $name ($x.n -eq 1 -and (Test-Same $x.status $status) -and (In-Set $details $x.detail)) "expected [$status ${id}: $($details -join '] or [')] :: got $($x.n) line(s) [$($x.line)]"
}
function Assert-Id([string]$name, $r, [string]$id, [string]$status, [string[]]$has = @()) {
    $x = Get-IdResult $r $id
    $bad = @()
    if ($x.n -ne 1) { $bad += "expected exactly 1 line for $id, got $($x.n)" }
    elseif (-not (Test-Same $x.status $status)) { $bad += "status $($x.status) (expected $status)" }
    foreach ($h in $has) { if (-not (Has-Text $x.detail $h)) { $bad += "detail lacks [$h]" } }
    Assert $name ($bad.Count -eq 0) "$($bad -join '; ') :: line=[$($x.line)]"
}
function Get-CurlCalls([string]$dir) {
    $p = Join-Path $dir 'curl-calls.log'
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { return @() }
    return @(foreach ($l in [IO.File]::ReadAllLines($p)) {
            if ($l.Trim().Length -eq 0) { continue }
            $f = $l.Split([char[]]@([char]9), 6)
            @{ kind = $f[0]; auth = $f[1]; ctype = $f[2]; env = $f[3]; argv = @($f[4].Split([char]31)); body = $(if ($f.Count -ge 6) { $f[5] } else { '' }) }
        })
}
# 모든 실행 공통: 끝까지 돌았다 · 토큰이 출력 · argv · 본문에 없다 · 계정 id가 출력에 없다 · 픽스처 tmp/ 잔존 0 ·
#   POST 호출마다 인자 계약(-q 첫 인자 · -s -S · --max-time 30 · --proto =https · -X POST · -H @- · --data-binary @ · -o · -w @ · 끝 = 엔드포인트 ·
#   -L · -k · -x · -u · -K · --insecure · --location · --proxy · --config 없음) · Authorization = 기대 토큰(stdin) · Content-Type json · 프록시/TLS 변수 미전달
function Assert-Run([string]$id, $r, [string]$dir) {
    $lines = @(Get-Lines $r)
    $last = if ($lines.Count -gt 0) { $lines[$lines.Count - 1] } else { '' }
    Assert "${id}-end: ran to completion (last line is the 'N passed, N failed, N skipped' summary)" ((-not $r.timedOut) -and [regex]::IsMatch($last, '\A\d+ passed, \d+ failed, \d+ skipped\z')) (Format-Result $r)
    Assert-RunCommon $id $r $dir
}
# -Introspect 실행 공통: 끝까지 돌았다 · 모든 출력 줄이 'schema '로 시작(빈 줄 · PASS/FAIL · 요약 줄 없음 · stderr 비어 있음) + Assert-RunCommon +
#   POST마다 인트로스펙션 쿼리만(query Intro<이름> { … __schema | __type( … }) — 데이터 선택(viewer { · accounts( · accountTag · 데이터셋 호출 ·
#   limit: · filter:) 없음 · 본문에 계정 id 없음 · variables = {}
function Assert-IntrospectRun([string]$id, $r, [string]$dir) {
    $lines = @(Get-Lines $r)
    $notSchema = @($lines | Where-Object { -not ([string]$_).StartsWith('schema ', [StringComparison]::Ordinal) })
    Assert "${id}-end: ran to completion and every output line starts with 'schema ' (no data rows, no PASS/FAIL/summary lines, no blank lines, empty stderr)" ((-not $r.timedOut) -and $lines.Count -gt 0 -and $notSchema.Count -eq 0 -and $r.err.Trim().Length -eq 0) (Format-Result $r)
    Assert-RunCommon $id $r $dir
    $badq = @()
    foreach ($c in @(Get-PostBodies $dir)) {
        if (-not ([string]$c['kind']).StartsWith('Intro', [StringComparison]::Ordinal)) { $badq += "data call kind $($c['kind'])"; continue }
        $o = $null
        try { $o = $c['body'] | ConvertFrom-Json -Depth 30 -DateKind String } catch { $badq += "body is not JSON ($($c['kind']))"; continue }
        $q = [string]$o.query
        if (-not [regex]::IsMatch($q, '\Aquery Intro[A-Za-z]+ \{ ') -or -not ((Has-Text $q '__schema {') -or (Has-Text $q '__type(name: "'))) { $badq += "not an introspection query [$q]" }
        foreach ($f in @('viewer {', 'accounts(', 'accountTag', 'workersInvocationsAdaptive', 'imagesUniqueTransformations(', 'limit:', 'filter:')) { if (Has-Text $q $f) { $badq += "query selects data ($f) [$q]" } }
        if (Has-Text $c['body'] $account) { $badq += "account id in the request body ($($c['kind']))" }
        if ($null -eq $o.variables -or @($o.variables.PSObject.Properties).Count -ne 0) { $badq += "variables not {} ($($c['kind']))" }
    }
    Assert "${id}-intro: every POST is an introspection query (__schema / __type only) -- no data selection, no account id, variables {}" ($badq.Count -eq 0) ($badq -join ' || ')
}
function Assert-RunCommon([string]$id, $r, [string]$dir) {
    $all = $r.out + "`n" + $r.err
    Assert "${id}-mask: neither the token nor the account id appears in the output" (-not (Has-Text $all $token) -and -not (Has-Text $all $account)) (Format-Result $r)
    $calls = @(Get-CurlCalls $dir)
    $bad = @()
    foreach ($c in $calls) {
        $a = @($c['argv'])
        if (Has-Text (($a -join ' ') + ' ' + $c['body']) $token) { $bad += "token in argv/body ($($c['kind']))" }
        if (Test-Same $c['kind'] 'version') { if (-not (Test-Same ($a -join ' ') '-q --version')) { $bad += "version call argv [$($a -join ' ')]" }; continue }
        $shape = ($a.Count -eq 18) -and (Test-Same $a[0] '-q') -and (Test-Same $a[1] '-s') -and (Test-Same $a[2] '-S') -and (Test-Same $a[3] '--max-time') -and (Test-Same $a[4] '30') -and
        (Test-Same $a[5] '--proto') -and (Test-Same $a[6] '=https') -and (Test-Same $a[7] '-X') -and (Test-Same $a[8] 'POST') -and (Test-Same $a[9] '-H') -and (Test-Same $a[10] '@-') -and
        (Test-Same $a[11] '--data-binary') -and $a[12].StartsWith('@', [StringComparison]::Ordinal) -and (Test-Same $a[13] '-o') -and (Test-Same $a[15] '-w') -and $a[16].StartsWith('@', [StringComparison]::Ordinal) -and
        (Test-Same $a[17] $endpoint)
        if (-not $shape) { $bad += "POST argv shape [$($a -join ' ')]" }
        $forbidden = @($a | Where-Object { In-Set @('-L', '-k', '-x', '-u', '-K', '--insecure', '--location', '--proxy', '--config', '--trace', '--trace-ascii', '-v', '--verbose') $_ })
        if ($forbidden.Count -gt 0) { $bad += "forbidden flag(s) $($forbidden -join ',')" }
        if (-not (Test-Same $c['auth'] 'match')) { $bad += "Authorization via stdin = $($c['auth']) ($($c['kind']))" }
        if (-not (Test-Same $c['ctype'] 'json')) { $bad += "Content-Type via stdin = $($c['ctype'])" }
        if (-not [string]::IsNullOrEmpty($c['env'])) { $bad += "curl saw $($c['env'])" }
    }
    Assert "${id}-curl: curl calls keep the token off argv (stdin -H @-), use https only, no redirects/proxy/insecure flags, and see no proxy/TLS/key-log env" ($bad.Count -eq 0) ($bad -join ' || ')
    $left = @(Get-ChildItem -LiteralPath (Join-Path $dir 'tmp') -File -Recurse -ErrorAction SilentlyContinue)
    Assert "${id}-tmp: no temp file left (request body · response · write-out format files removed)" ($left.Count -eq 0) "left: $((@($left | ForEach-Object { $_.Name })) -join ', ')"
}
function Get-PostBodies([string]$dir) { return @(@(Get-CurlCalls $dir) | Where-Object { -not (Test-Same $_['kind'] 'version') }) }

function Import-HarnessModule([string]$path) {
    $tokens = $null; $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($path, [ref]$tokens, [ref]$errors)
    if (@($errors).Count -gt 0) { throw "harness does not parse: $(@($errors)[0].Message)" }
    $funcs = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false))
    $text = (@($funcs | ForEach-Object { $_.Extent.Text }) -join "`n") + "`nExport-ModuleMember -Function @()`n"
    return (New-Module -Name ('wuharness-' + [guid]::NewGuid().ToString('N')) -ScriptBlock ([scriptblock]::Create($text)))
}
function Test-ModuleHas($mod, [string]$fn) { return [bool](& $mod { param($n) $null -ne (Get-Command -Name $n -CommandType Function -ErrorAction SilentlyContinue) } $fn) }

$skipText = 'operator weekly run (no automatic schedule): CF_ANALYTICS_TOKEN is not set -- SKIP, not PASS (Account Analytics:Read token; T101 records the first run in report.md)'
$badAccountText = 'CF_ACCOUNT_ID is not set or not a 32-hex Cloudflare account id (CF_ANALYTICS_TOKEN is set -- refusing to guess the account)'
function Want-Wu1($w) { return "Workers requests per UTC day $($w.label) (7 day(s)): max 2100 on $($w.dates[3]), today so far 400 -- every day < 100000 (Workers Free daily limit; 8 row(s))" }
# wu-2 창 = 실제 날짜 필터 값(당월 1일..오늘 — 'YYYY-MM-DD')
function Want-Wu2($w) { return "Image Transformations month-to-date ($($w.monthDate)..$($w.today)): 12 unique transformation(s) < 5000 (Free monthly limit; 2 row(s))" }
$unknownArgText = 'unknown argument(s) -Introspct (known: -Introspect) -- nothing was sent (fail closed)'

try {
    Test-Case 'W01' 'no CF_ANALYTICS_TOKEN -> wu-1/wu-2 SKIP (operator weekly run, not PASS); curl never called; exit 0' {
        $w = Get-Window ([DateTime]::UtcNow)
        $d = New-Fixture (New-Responses $w)
        $r = Invoke-Harness $d @{ CF_ANALYTICS_TOKEN = $null }
        Assert-Run 'W01' $r $d
        Assert 'W01-1: exit 0, summary "0 passed, 0 failed, 2 skipped"' ($r.code -eq 0 -and (Test-Same (Get-Summary $r) '0 passed, 0 failed, 2 skipped')) (Format-Result $r)
        foreach ($id in @('wu-1', 'wu-2')) { Assert-IdExact "W01-$id SKIP" $r $id 'SKIP' @($skipText) }
        Assert 'W01-2: curl never called' (@(Get-CurlCalls $d).Count -eq 0) 'curl was called'
        Assert 'W01-3: no report line' (@(Get-Lines $r | Where-Object { $_.StartsWith('report: ', [StringComparison]::Ordinal) }).Count -eq 0) (Format-Result $r)
    }
    Test-Case 'W02' 'token + account + good responses -> wu-1/wu-2 PASS (summed per date, max/today, month-to-date units); curl: version + 2 POSTs with the token only on stdin; variables carry the account and the windows; report line' {
        $w0 = Get-Window ([DateTime]::UtcNow)
        $d = New-Fixture (New-Responses $w0)
        $r = Invoke-Harness $d
        $w1 = Get-Window ([DateTime]::UtcNow)
        Assert-Run 'W02' $r $d
        Assert 'W02-1: exit 0, summary "2 passed, 0 failed, 0 skipped"' ($r.code -eq 0 -and (Test-Same (Get-Summary $r) '2 passed, 0 failed, 0 skipped')) (Format-Result $r)
        Assert-IdExact 'W02-2: wu-1 PASS exact' $r 'wu-1' 'PASS' @((Want-Wu1 $w0), (Want-Wu1 $w1))
        Assert-IdExact 'W02-3: wu-2 PASS exact' $r 'wu-2' 'PASS' @((Want-Wu2 $w0), (Want-Wu2 $w1))
        $calls = @(Get-CurlCalls $d)
        Assert 'W02-4: three curl calls in order: version, workers, images' ($calls.Count -eq 3 -and (Test-Same $calls[0]['kind'] 'version') -and (Test-Same $calls[1]['kind'] 'workers') -and (Test-Same $calls[2]['kind'] 'images')) "kinds=[$((@($calls | ForEach-Object { $_['kind'] })) -join ',')]"
        $bodies = @(Get-PostBodies $d)
        # -DateKind String: ConvertFrom-Json은 ISO 날짜-시각 문자열을 DateTime으로 바꾼다 — 원문 그대로 비교한다
        $vars = @($bodies | ForEach-Object { ($_['body'] | ConvertFrom-Json -Depth 20 -DateKind String).variables })
        $nowS = [DateTimeOffset]::UtcNow
        $okW = ($vars.Count -eq 2) -and (Test-Same ([string]$vars[0].accountTag) $account) -and ((Test-Same ([string]$vars[0].since) $w0.since) -or (Test-Same ([string]$vars[0].since) $w1.since))
        $untilW = if ($vars.Count -ge 1) { [DateTimeOffset]::Parse([string]$vars[0].until, $ci) } else { [DateTimeOffset]::MinValue }
        Assert 'W02-5: workers variables = account, since = today-6 00:00Z, until = now (seconds)' ($okW -and [Math]::Abs(($nowS - $untilW).TotalSeconds) -lt 120 -and [regex]::IsMatch([string]$vars[0].until, '\A\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ\z')) "vars=[$((@($vars | ForEach-Object { Json $_ })) -join ' | ')]"
        # wu-2 = 날짜 필터: since = 당월 1일 · until = 오늘(UTC) — 둘 다 'YYYY-MM-DD'(시각 없음). 실행이 자정을 넘으면 w0/w1 중 하나와 같다.
        $okI = ($vars.Count -eq 2) -and (Test-Same ([string]$vars[1].accountTag) $account) -and
        (((Test-Same ([string]$vars[1].since) $w0.monthDate) -and (Test-Same ([string]$vars[1].until) $w0.today)) -or ((Test-Same ([string]$vars[1].since) $w1.monthDate) -and (Test-Same ([string]$vars[1].until) $w1.today))) -and
        [regex]::IsMatch([string]$vars[1].since, '\A\d{4}-\d\d-01\z') -and [regex]::IsMatch([string]$vars[1].until, '\A\d{4}-\d\d-\d\d\z')
        Assert 'W02-6: images variables = account, since = first of the UTC month (YYYY-MM-01), until = UTC today (YYYY-MM-DD) -- dates, not date-times' $okI "vars=[$((@($vars | ForEach-Object { Json $_ })) -join ' | ')]"
        $q = @($bodies | ForEach-Object { ($_['body'] | ConvertFrom-Json -Depth 20).query })
        Assert 'W02-7: queries ask the documented datasets and fields (workers by datetime; images by date_geq/date_leq with Date variables, selecting transformations)' ($q.Count -eq 2 -and (Has-Text $q[0] 'workersInvocationsAdaptive(limit: 10000, filter: {datetime_geq: $since, datetime_leq: $until})') -and (Has-Text $q[0] 'sum { requests }') -and (Has-Text $q[0] 'dimensions { date }') -and (Has-Text $q[0] 'accounts(filter: {accountTag: $accountTag})') -and (Has-Text $q[1] 'query ImagesMonth($accountTag: string, $since: Date, $until: Date)') -and (Has-Text $q[1] 'imagesUniqueTransformations(limit: 10000, filter: {date_geq: $since, date_leq: $until})') -and (Has-Text $q[1] '{ transformations }')) "q=[$($q -join ' || ')]"
        Assert 'W02-7b: the rejected datetime form is gone from the images query (operator run 2026-12-24: unknown arg datetime_geq)' ($q.Count -eq 2 -and -not (Has-Text $q[1] 'datetime')) "q=[$($q -join ' || ')]"
        Assert 'W02-7c: the rejected units field is gone from the images query (operator run 2026-12-24 06:32Z: unknown field "units")' ($q.Count -eq 2 -and -not (Has-Text $q[1] 'units')) "q=[$($q -join ' || ')]"
        $rep = @(Get-Lines $r | Where-Object { $_.StartsWith('report: ', [StringComparison]::Ordinal) })
        Assert 'W02-8: one report line for report.md (operator pastes it; values, no ids)' ($rep.Count -eq 1 -and [regex]::IsMatch($rep[0], '\Areport: \| \d{4}-\d\d-\d\d \d\d:\d\d UTC \| Workers max/day 2100 \(\d{4}-\d\d-\d\d\), today 400 \| Image Transformations MTD 12 \| wu-1 PASS, wu-2 PASS \|\z')) "report=[$($rep -join ' || ')]"
    }
    Test-Case 'W03' 'a day at exactly 100000 requests -> wu-1 FAIL naming that date (99999 on another day is below the limit); wu-2 PASS' {
        $w = Get-Window ([DateTime]::UtcNow)
        $resp = New-Responses $w
        $resp.workers.body = New-WorkersBody @(@(2, 100000), @(4, 99999), @(6, 10)) $w
        $d = New-Fixture $resp
        $r = Invoke-Harness $d
        Assert-Run 'W03' $r $d
        Assert-IdExact 'W03-1: wu-1 FAIL at the boundary' $r 'wu-1' 'FAIL' @("Workers requests reached the Free daily limit 100000 on $($w.dates[2]) (100000) -- window $($w.label)")
        Assert 'W03-2: exit 1' ($r.code -eq 1) (Format-Result $r)
    }
    Test-Case 'W04' 'month-to-date unique transformations exactly 5000 -> wu-2 FAIL; wu-1 PASS' {
        $w = Get-Window ([DateTime]::UtcNow)
        $resp = New-Responses $w
        $resp.images.body = New-ImagesBody @(4000, 1000)
        $d = New-Fixture $resp
        $r = Invoke-Harness $d
        Assert-Run 'W04' $r $d
        Assert-IdExact 'W04-1: wu-2 FAIL at the boundary' $r 'wu-2' 'FAIL' @("Image Transformations month-to-date ($($w.monthDate)..$($w.today)): 5000 unique transformation(s) >= 5000 (Free monthly limit; 2 row(s))")
        Assert-IdExact 'W04-2: wu-1 PASS' $r 'wu-1' 'PASS' @((Want-Wu1 $w))
    }
    Test-Case 'W05' 'GraphQL errors (workers) and HTTP 403 (images) -> both FAIL with the reason' {
        $w = Get-Window ([DateTime]::UtcNow)
        $resp = New-Responses $w
        $resp.workers.body = Json ([ordered]@{ data = $null; errors = @([ordered]@{ message = 'cannot query field workersInvocationsAdaptive on type account' }, [ordered]@{ message = 'second error' }) })
        $resp.images = @{ exit = 0; code = '403'; body = '{"success":false,"errors":[{"code":10000,"message":"Authentication error"}]}'; err = '' }
        $d = New-Fixture $resp
        $r = Invoke-Harness $d
        Assert-Run 'W05' $r $d
        Assert-IdExact 'W05-1: wu-1 FAIL GraphQL error' $r 'wu-1' 'FAIL' @('GraphQL error: cannot query field workersInvocationsAdaptive on type account; second error')
        Assert-IdExact 'W05-2: wu-2 FAIL HTTP 403' $r 'wu-2' 'FAIL' @("HTTP 403 from ${endpoint}: {`"success`":false,`"errors`":[{`"code`":10000,`"message`":`"Authentication error`"}]}")
        $rep = @(Get-Lines $r | Where-Object { $_.StartsWith('report: ', [StringComparison]::Ordinal) })
        Assert 'W05-3: report line shows ? for unreadable values' ($rep.Count -eq 1 -and (Has-Text $rep[0] '| Workers max/day ?, today ? | Image Transformations MTD ? | wu-1 FAIL, wu-2 FAIL |')) "report=[$($rep -join ' || ')]"
    }
    Test-Case 'W06' 'token set but CF_ACCOUNT_ID missing -> wu-1/wu-2 FAIL; curl never called' {
        $w = Get-Window ([DateTime]::UtcNow)
        $d = New-Fixture (New-Responses $w)
        $r = Invoke-Harness $d @{ CF_ACCOUNT_ID = $null }
        Assert-Run 'W06' $r $d
        foreach ($id in @('wu-1', 'wu-2')) { Assert-IdExact "W06-$id FAIL" $r $id 'FAIL' @($badAccountText) }
        Assert 'W06-1: curl never called' (@(Get-CurlCalls $d).Count -eq 0) 'curl was called'
        $d2 = New-Fixture (New-Responses $w)
        $r2 = Invoke-Harness $d2 @{ CF_ACCOUNT_ID = 'AAAAAAAABBBBBBBBCCCCCCCCDDDDDDDD' }
        Assert-IdExact 'W06-2: upper-case id is not the 32 lower-hex form -> FAIL' $r2 'wu-1' 'FAIL' @($badAccountText)
    }
    Test-Case 'W07' 'proxy / key-log variables in the environment -> a note names them, curl never sees them; both PASS' {
        $w = Get-Window ([DateTime]::UtcNow)
        $d = New-Fixture (New-Responses $w)
        $r = Invoke-Harness $d @{ HTTPS_PROXY = 'http://192.0.2.10:3128'; no_proxy = 'localhost'; SSLKEYLOGFILE = (Join-Path $d 'keys.log') }
        Assert-Run 'W07' $r $d
        Assert 'W07-1: note line lists the withheld names (ordinal sort, names only)' (@(Get-Lines $r) -contains 'note: not passing HTTPS_PROXY, SSLKEYLOGFILE, no_proxy to curl (proxy / TLS trust / key-log variables would reroute or expose the token)') (Format-Result $r)
        Assert-IdExact 'W07-2: wu-1 PASS' $r 'wu-1' 'PASS' @((Want-Wu1 $w))
        Assert 'W07-3: the proxy address is not echoed' (-not (Has-Text $r.out '192.0.2.10')) (Format-Result $r)
    }
    Test-Case 'W08' 'curl not on PATH -> wu-1/wu-2 FAIL [env]' {
        $w = Get-Window ([DateTime]::UtcNow)
        $d = New-Fixture (New-Responses $w) $false
        $r = Invoke-Harness $d @{} $false
        Assert-Run 'W08' $r $d
        foreach ($id in @('wu-1', 'wu-2')) { Assert-IdExact "W08-$id FAIL" $r $id 'FAIL' @('[env] curl not found on PATH') }
    }
    Test-Case 'W09' 'curl 7.50.0 (no -H @-) -> wu-1/wu-2 FAIL [env]; only the version call' {
        $w = Get-Window ([DateTime]::UtcNow)
        $d = New-Fixture (New-Responses $w) $true "curl 7.50.0 (x86_64-pc-win32) libcurl/7.50.0`n"
        $r = Invoke-Harness $d
        Assert-Run 'W09' $r $d
        foreach ($id in @('wu-1', 'wu-2')) { Assert-IdExact "W09-$id FAIL" $r $id 'FAIL' @('[env] curl 7.50.0 is older than 7.55.0 (-H @- reads the token header from stdin)') }
        Assert 'W09-1: only the version call' (@(Get-CurlCalls $d).Count -eq 1) "calls=$(@(Get-CurlCalls $d).Count)"
    }
    Test-Case 'W10' 'curl exit 6 for the workers query -> wu-1 FAIL [env] with curl stderr; wu-2 PASS' {
        $w = Get-Window ([DateTime]::UtcNow)
        $resp = New-Responses $w
        $resp.workers = @{ exit = 6; code = ''; body = ''; err = 'curl: (6) Could not resolve host: api.cloudflare.com' }
        $d = New-Fixture $resp
        $r = Invoke-Harness $d
        Assert-Run 'W10' $r $d
        Assert-IdExact 'W10-1: wu-1 FAIL [env]' $r 'wu-1' 'FAIL' @("[env] curl exit 6 for POST ${endpoint}: curl: (6) Could not resolve host: api.cloudflare.com")
        Assert-IdExact 'W10-2: wu-2 PASS' $r 'wu-2' 'PASS' @((Want-Wu2 $w))
    }
    Test-Case 'W11' 'account not visible (accounts = []) and dataset missing -> FAIL with the reason' {
        $w = Get-Window ([DateTime]::UtcNow)
        $resp = New-Responses $w
        $resp.workers.body = Json ([ordered]@{ data = [ordered]@{ viewer = [ordered]@{ accounts = @() } }; errors = $null })
        $resp.images.body = Json ([ordered]@{ data = [ordered]@{ viewer = [ordered]@{ accounts = @([ordered]@{ other = 1 }) } }; errors = $null })
        $d = New-Fixture $resp
        $r = Invoke-Harness $d
        Assert-Run 'W11' $r $d
        Assert-IdExact 'W11-1: wu-1 FAIL account' $r 'wu-1' 'FAIL' @('account not visible to this token (data.viewer.accounts has 0 entries)')
        Assert-IdExact 'W11-2: wu-2 FAIL dataset' $r 'wu-2' 'FAIL' @('data.viewer.accounts[0] has no imagesUniqueTransformations (confirm the dataset name on the first operator run)')
    }
    Test-Case 'W12' 'workers dataset null without errors -> wu-1 FAIL "is null" (not "0 requests" PASS — review F6); images dataset [] -> wu-2 PASS 0; report line shows ? for Workers' {
        $w = Get-Window ([DateTime]::UtcNow)
        $resp = New-Responses $w
        $resp.workers.body = '{"data":{"viewer":{"accounts":[{"workersInvocationsAdaptive":null}]}},"errors":null}'
        $resp.images.body = '{"data":{"viewer":{"accounts":[{"imagesUniqueTransformations":[]}]}},"errors":null}'
        $d = New-Fixture $resp
        $r = Invoke-Harness $d
        Assert-Run 'W12' $r $d
        Assert-IdExact 'W12-1: wu-1 FAIL null dataset' $r 'wu-1' 'FAIL' @('data.viewer.accounts[0].workersInvocationsAdaptive is null (only an empty list means 0 rows; null is not evidence)')
        Assert-IdExact 'W12-2: wu-2 PASS 0 (empty list)' $r 'wu-2' 'PASS' @("Image Transformations month-to-date ($($w.monthDate)..$($w.today)): 0 unique transformation(s) < 5000 (Free monthly limit; 0 row(s))")
        Assert 'W12-3: exit 1' ($r.code -eq 1) (Format-Result $r)
        $rep = @(Get-Lines $r | Where-Object { $_.StartsWith('report: ', [StringComparison]::Ordinal) })
        Assert 'W12-4: report line shows ? for Workers and 0 for images' ($rep.Count -eq 1 -and (Has-Text $rep[0] '| Workers max/day ?, today ? | Image Transformations MTD 0 | wu-1 FAIL, wu-2 PASS |')) "report=[$($rep -join ' || ')]"
    }
    Test-Case 'W13' '-Introspect -> only "schema " lines (field args, filter input fields, result fields, one nested level); 5 introspection POSTs, no data query; exit 0; works without CF_ACCOUNT_ID' {
        $w = Get-Window ([DateTime]::UtcNow)
        $d = New-Fixture (New-IntroResponses $w)
        $r = Invoke-Harness $d @{} $true 120 @('-Introspect')
        Assert-IntrospectRun 'W13' $r $d
        Assert 'W13-1: exit 0' ($r.code -eq 0) (Format-Result $r)
        $lines = @(Get-Lines $r)
        $diff = @(for ($i = 0; $i -lt [Math]::Max($lines.Count, $introLines.Count); $i++) { if ($i -ge $lines.Count -or $i -ge $introLines.Count -or -not (Test-Same $lines[$i] $introLines[$i])) { "#$i got [$(if ($i -lt $lines.Count) { $lines[$i] })] want [$(if ($i -lt $introLines.Count) { $introLines[$i] })]" } })
        Assert 'W13-2: output = exactly the expected schema lines in order' ($diff.Count -eq 0) ($diff -join ' || ')
        $calls = @(Get-CurlCalls $d)
        $kinds = (@($calls | ForEach-Object { $_['kind'] })) -join ','
        Assert 'W13-3: curl calls = version + IntroQueryType, IntroViewer, IntroAccount, IntroDataset, IntroNested (no workers/images data call)' (Test-Same $kinds 'version,IntroQueryType,IntroViewer,IntroAccount,IntroDataset,IntroNested') "kinds=[$kinds]"
        $qs = @{}
        foreach ($c in @(Get-PostBodies $d)) { try { $qs[[string]$c['kind']] = [string](($c['body'] | ConvertFrom-Json -Depth 30).query) } catch { } }
        $want = @(
            @('IntroViewer', '__type(name: "viewer")'), @('IntroAccount', '__type(name: "account")'), @('IntroAccount', 'args { name type { kind name ofType'),
            @('IntroDataset', "filterType: __type(name: `"$imgFilter`") { name kind inputFields {"), @('IntroDataset', "resultType: __type(name: `"$imgResult`") { name kind fields {"),
            @('IntroNested', "n0: __type(name: `"$imgDims`")"), @('IntroNested', "n1: __type(name: `"$imgSum`")"), @('IntroQueryType', '__schema { queryType { name fields {'))
        $miss = @($want | Where-Object { -not (Has-Text $qs[$_[0]] $_[1]) } | ForEach-Object { "$($_[0]) lacks [$($_[1])]" })
        Assert 'W13-4: each step asks for the type found by the previous step (inline GraphQL names)' ($miss.Count -eq 0) ($miss -join ' || ')
        $d2 = New-Fixture (New-IntroResponses $w)
        $r2 = Invoke-Harness $d2 @{ CF_ACCOUNT_ID = $null } $true 120 @('-Introspect')
        $l2 = @(Get-Lines $r2)
        Assert 'W13-5: CF_ACCOUNT_ID unset -> introspection still runs (the account id is not needed), exit 0' ($r2.code -eq 0 -and $l2.Count -gt 0 -and (Test-Same $l2[$l2.Count - 1] $introLines[$introLines.Count - 1])) (Format-Result $r2)
    }
    Test-Case 'W14' '-Introspect without CF_ANALYTICS_TOKEN -> one "schema error:" line, curl never called, exit 1' {
        $w = Get-Window ([DateTime]::UtcNow)
        $d = New-Fixture (New-IntroResponses $w)
        $r = Invoke-Harness $d @{ CF_ANALYTICS_TOKEN = $null } $true 120 @('-Introspect')
        Assert-IntrospectRun 'W14' $r $d
        Assert 'W14-1: exit 1, output = the one error line' ($r.code -eq 1 -and (Test-Same ((@(Get-Lines $r)) -join ' || ') 'schema error: CF_ANALYTICS_TOKEN is not set (-Introspect needs the Account Analytics:Read token in this shell)')) (Format-Result $r)
        Assert 'W14-2: curl never called' (@(Get-CurlCalls $d).Count -eq 0) 'curl was called'
    }
    Test-Case 'W15' '-Introspect: GraphQL error at the account step (account id masked) and a missing dataset field -> "schema error:" after the lines so far, no further POST, exit 1' {
        $w = Get-Window ([DateTime]::UtcNow)
        $resp = New-IntroResponses $w
        $resp['IntroAccount'] = IntroOk ([ordered]@{ data = $null; errors = @([ordered]@{ message = "introspection is not allowed for account $account" }) })
        $d = New-Fixture $resp
        $r = Invoke-Harness $d @{} $true 120 @('-Introspect')
        Assert-IntrospectRun 'W15' $r $d
        Assert 'W15-1: exit 1, lines = path + error (account id masked)' ($r.code -eq 1 -and (Test-Same ((@(Get-Lines $r)) -join ' || ') 'schema path: Query.viewer -> viewer.accounts -> account || schema error: IntroAccount: GraphQL error: introspection is not allowed for account <account>')) (Format-Result $r)
        Assert 'W15-2: no POST after the failing step' (Test-Same ((@(Get-CurlCalls $d | ForEach-Object { $_['kind'] })) -join ',') 'version,IntroQueryType,IntroViewer,IntroAccount') "kinds=[$((@(Get-CurlCalls $d | ForEach-Object { $_['kind'] })) -join ',')]"
        $resp2 = New-IntroResponses $w
        $resp2['IntroAccount'] = IntroOk ([ordered]@{ data = [ordered]@{ __type = [ordered]@{ name = 'account'; kind = 'OBJECT'; fields = @(
                            [ordered]@{ name = 'imagesRequestsAdaptiveGroups'; args = @(); type = (TyW 'LIST' (TyN 'OBJECT' 'AccountImagesRequestsAdaptiveGroups')) },
                            [ordered]@{ name = 'workersInvocationsAdaptive'; args = @(); type = (TyW 'LIST' (TyN 'OBJECT' 'AccountWorkersInvocationsAdaptive')) }) } } })
        $d2 = New-Fixture $resp2
        $r2 = Invoke-Harness $d2 @{} $true 120 @('-Introspect')
        Assert-IntrospectRun 'W15b' $r2 $d2
        Assert 'W15-3: missing field -> image-fields line names what exists, then the error; exit 1' ($r2.code -eq 1 -and (Test-Same ((@(Get-Lines $r2)) -join ' || ') 'schema path: Query.viewer -> viewer.accounts -> account || schema image-fields: account has imagesRequestsAdaptiveGroups || schema error: IntroAccount: account has no field imagesUniqueTransformations')) (Format-Result $r2)
    }
    Test-Case 'W16' 'images GraphQL error naming an unknown filter arg (the live failure shape) -> wu-2 FAIL with the error text (fail closed); wu-1 PASS; exit 1' {
        $w = Get-Window ([DateTime]::UtcNow)
        $resp = New-Responses $w
        $resp.images.body = '{"data":null,"errors":[{"message":"error parsing args for \"imagesUniqueTransformations\": filter: unknown arg date_geq"}]}'
        $d = New-Fixture $resp
        $r = Invoke-Harness $d
        Assert-Run 'W16' $r $d
        Assert-IdExact 'W16-1: wu-2 FAIL with the GraphQL error text' $r 'wu-2' 'FAIL' @('GraphQL error: error parsing args for "imagesUniqueTransformations": filter: unknown arg date_geq')
        Assert-IdExact 'W16-2: wu-1 PASS' $r 'wu-1' 'PASS' @((Want-Wu1 $w))
        Assert 'W16-3: exit 1' ($r.code -eq 1) (Format-Result $r)
    }
    Test-Case 'W17' '-Introspect: an introspection GraphQL error that echoes the token -> printed as <token> in the one "schema error:" line; no further POST; exit 1 (review nit)' {
        $w = Get-Window ([DateTime]::UtcNow)
        $resp = New-IntroResponses $w
        $resp['IntroQueryType'] = IntroOk ([ordered]@{ data = $null; errors = @([ordered]@{ message = "token $token may not introspect this schema" }) })
        $d = New-Fixture $resp
        $r = Invoke-Harness $d @{} $true 120 @('-Introspect')
        Assert-IntrospectRun 'W17' $r $d
        Assert 'W17-1: exit 1, output = the one error line with the token shown as <token>' ($r.code -eq 1 -and (Test-Same ((@(Get-Lines $r)) -join ' || ') 'schema error: IntroQueryType: GraphQL error: token <token> may not introspect this schema')) (Format-Result $r)
        $kinds = (@(Get-CurlCalls $d | ForEach-Object { $_['kind'] })) -join ','
        Assert 'W17-2: no POST after the failing first step' (Test-Same $kinds 'version,IntroQueryType') "kinds=[$kinds]"
    }
    Test-Case 'W18' '-Introspect with a synthetic HTTPS_PROXY -> the first line is the "schema note: not passing HTTPS_PROXY ..." line (names only), curl children never see it, the W13 schema lines follow; exit 0 (review nit)' {
        $w = Get-Window ([DateTime]::UtcNow)
        $d = New-Fixture (New-IntroResponses $w)
        $r = Invoke-Harness $d @{ HTTPS_PROXY = 'http://192.0.2.10:3128' } $true 120 @('-Introspect')
        Assert-IntrospectRun 'W18' $r $d
        $lines = @(Get-Lines $r)
        $rest = if ($lines.Count -gt 1) { ($lines[1..($lines.Count - 1)]) -join ' || ' } else { '' }
        Assert 'W18-1: exit 0; line 1 = the note naming HTTPS_PROXY only; then exactly the W13 schema lines' ($r.code -eq 0 -and $lines.Count -eq ($introLines.Count + 1) -and (Test-Same $lines[0] 'schema note: not passing HTTPS_PROXY to curl (proxy / TLS trust / key-log variables would reroute or expose the token)') -and (Test-Same $rest ($introLines -join ' || '))) (Format-Result $r)
        $calls = @(Get-CurlCalls $d)
        $saw = @($calls | Where-Object { -not [string]::IsNullOrEmpty($_['env']) } | ForEach-Object { "$($_['kind'])=$($_['env'])" })
        Assert 'W18-2: six curl children (version + 5 introspection POSTs) and none saw HTTPS_PROXY' ($calls.Count -eq 6 -and $saw.Count -eq 0) "calls=$($calls.Count) saw=[$($saw -join ', ')]"
        Assert 'W18-3: the proxy address is not echoed' (-not (Has-Text ($r.out + "`n" + $r.err) '192.0.2.10')) (Format-Result $r)
    }
    Test-Case 'W19' 'a mistyped switch (-Introspct) -> one error line naming only the argument, curl never called, exit 1; with -Introspect the line starts "schema error:" and a value argument is only counted (review nit)' {
        $w = Get-Window ([DateTime]::UtcNow)
        $d = New-Fixture (New-Responses $w)
        $r = Invoke-Harness $d @{} $true 120 @('-Introspct')
        Assert-RunCommon 'W19' $r $d
        Assert 'W19-1: exit 1, output = the one error line, empty stderr' ($r.code -eq 1 -and (Test-Same ((@(Get-Lines $r)) -join ' || ') "error: $unknownArgText") -and $r.err.Trim().Length -eq 0) (Format-Result $r)
        Assert 'W19-2: curl never called (not even --version)' (@(Get-CurlCalls $d).Count -eq 0) "calls=$(@(Get-CurlCalls $d).Count)"
        # 값 인자로 합성 토큰을 넘긴다 — 오류 줄에 값이 나오지 않는다(개수만)
        $d2 = New-Fixture (New-IntroResponses $w)
        $r2 = Invoke-Harness $d2 @{} $true 120 @('-Introspect', '-Tokn', $token)
        Assert-RunCommon 'W19b' $r2 $d2
        Assert 'W19-3: -Introspect + an unknown name + a value -> one "schema error:" line naming -Tokn, the value only counted; exit 1; curl never called' ($r2.code -eq 1 -and (Test-Same ((@(Get-Lines $r2)) -join ' || ') 'schema error: unknown argument(s) -Tokn + 1 value(s) not shown (known: -Introspect) -- nothing was sent (fail closed)') -and @(Get-CurlCalls $d2).Count -eq 0) (Format-Result $r2)
    }

    # ================= 함수 케이스 =================
    $mod = $null
    try { $mod = Import-HarnessModule $harnessPath } catch { Write-Host "NOTE: harness module import failed: $($_.Exception.Message)" }
    function Mod([string]$fn) { if ($null -eq $mod -or -not (Test-ModuleHas $mod $fn)) { throw "harness function $fn not found" }; return $mod }
    function Rows($o) { return @(($o | ConvertTo-Json -Depth 20 -Compress | ConvertFrom-Json -Depth 20 -DateKind String)) }

    Test-Case 'WF1' 'Get-UsageWindows: 7 UTC dates ending today (month and year boundaries), since = today-6 00:00Z, month start' {
        $m = Mod 'Get-UsageWindows'
        $x = & $m { Get-UsageWindows ([DateTime]::new(2027, 1, 3, 5, 6, 7, [DateTimeKind]::Utc)) 7 }
        Assert 'WF1-1: dates 2026-12-28..2027-01-03, since, until, month' ((Test-Same ($x.dates -join ',') '2026-12-28,2026-12-29,2026-12-30,2026-12-31,2027-01-01,2027-01-02,2027-01-03') -and (Test-Same $x.since '2026-12-28T00:00:00Z') -and (Test-Same $x.until '2027-01-03T05:06:07Z') -and (Test-Same $x.month '2027-01-01T00:00:00Z') -and (Test-Same $x.label '2026-12-28..2027-01-03')) "dates=$($x.dates -join ',') since=$($x.since) until=$($x.until) month=$($x.month) label=$($x.label)"
        # wu-2 날짜 필터 값: monthDate(당월 1일) · today(오늘) — 'YYYY-MM-DD'. 운영자 실행 시각 2026-12-24 06:01Z · 월말 23:59:59Z · 월초 00:00Z(geq = leq)
        $bad = @()
        foreach ($c in @(@(2027, 1, 3, 5, 6, 7, '2027-01-01', '2027-01-03'), @(2026, 12, 24, 6, 1, 0, '2026-12-01', '2026-12-24'), @(2026, 12, 31, 23, 59, 59, '2026-12-01', '2026-12-31'), @(2027, 3, 1, 0, 0, 0, '2027-03-01', '2027-03-01'))) {
            $y = & $m { param($t) Get-UsageWindows $t 7 } ([DateTime]::new($c[0], $c[1], $c[2], $c[3], $c[4], $c[5], [DateTimeKind]::Utc))
            if (-not (Test-Same ([string]$y.monthDate) $c[6]) -or -not (Test-Same ([string]$y.today) $c[7])) { $bad += "$($c[0])-$($c[1])-$($c[2])T$($c[3]):$($c[4]):$($c[5])Z -> monthDate=[$($y.monthDate)] today=[$($y.today)] want [$($c[6])] [$($c[7])]" }
        }
        Assert 'WF1-2: monthDate = first of the UTC month, today = UTC date (YYYY-MM-DD) for mid-month, month-end 23:59:59Z and month-start 00:00Z clocks' ($bad.Count -eq 0) ($bad -join ' || ')
    }
    Test-Case 'WF2' 'Test-WorkersDaily: rows summed per date, boundary 99999 PASS / 100000 FAIL, tie -> earliest date, no rows -> PASS 0, unreadable row -> FAIL' {
        $m = Mod 'Test-WorkersDaily'
        $win = @{ label = 'L'; dates = @('2026-12-05', '2026-12-06', '2026-12-07', '2026-12-08', '2026-12-09', '2026-12-10', '2026-12-11') }
        # 이름을 R로 두지 않는다: 별칭 r(Invoke-History)이 함수보다 먼저 해석된다
        function WRows([object[]]$pairs) { return @(foreach ($p in $pairs) { [ordered]@{ sum = [ordered]@{ requests = $p[1] }; dimensions = [ordered]@{ date = $p[0] } } }) }
        $a = & $m { param($r, $w) Test-WorkersDaily $r $w } (Rows (WRows @(@('2026-12-06', 60000), @('2026-12-06', 39999), @('2026-12-11', 5)))) $win
        Assert 'WF2-1: 60000 + 39999 = 99999 PASS' ((Test-Same $a.status 'PASS') -and (Test-Same $a.detail 'Workers requests per UTC day L (7 day(s)): max 99999 on 2026-12-06, today so far 5 -- every day < 100000 (Workers Free daily limit; 3 row(s))') -and $a.max -eq 99999 -and $a.today -eq 5) "$($a.status) :: $($a.detail)"
        $b = & $m { param($r, $w) Test-WorkersDaily $r $w } (Rows (WRows @(@('2026-12-06', 60000), @('2026-12-06', 40000)))) $win
        Assert 'WF2-2: 100000 FAIL' ((Test-Same $b.status 'FAIL') -and (Test-Same $b.detail 'Workers requests reached the Free daily limit 100000 on 2026-12-06 (100000) -- window L')) "$($b.status) :: $($b.detail)"
        $c = & $m { param($r, $w) Test-WorkersDaily $r $w } (Rows (WRows @(@('2026-12-08', 700), @('2026-12-07', 700)))) $win
        Assert 'WF2-3: tie -> earliest date; today 0' ((Test-Same $c.status 'PASS') -and (Has-Text $c.detail 'max 700 on 2026-12-07, today so far 0')) "$($c.status) :: $($c.detail)"
        $e = & $m { param($r, $w) Test-WorkersDaily $r $w } @() $win
        Assert 'WF2-4: no rows -> PASS 0' ((Test-Same $e.status 'PASS') -and (Test-Same $e.detail 'Workers requests per UTC day L (7 day(s)): no invocation rows (0 requests) -- every day < 100000 (Workers Free daily limit)')) "$($e.status) :: $($e.detail)"
        $f = & $m { param($r, $w) Test-WorkersDaily $r $w } (Rows (WRows @(, @('2026-12-08', 'lots')))) $win
        Assert 'WF2-5: non-numeric requests -> FAIL' ((Test-Same $f.status 'FAIL') -and (Has-Text $f.detail "unreadable Workers row: requests 'lots'")) "$($f.status) :: $($f.detail)"
        $g = & $m { param($r, $w) Test-WorkersDaily $r $w } (Rows (WRows @(, @('8 Dec', 1)))) $win
        Assert 'WF2-6: bad date -> FAIL' ((Test-Same $g.status 'FAIL') -and (Has-Text $g.detail "unreadable Workers row: date '8 Dec'")) "$($g.status) :: $($g.detail)"
    }
    Test-Case 'WF3' 'Test-ImagesMonthly: transformations summed, 4999 PASS / 5000 FAIL, no rows -> 0 PASS, window = the real dates, not a non-negative integer -> FAIL' {
        $m = Mod 'Test-ImagesMonthly'
        $win = @{ monthDate = '2026-12-01'; today = '2026-12-24' }
        function U([object[]]$u) { return @(foreach ($x in $u) { [ordered]@{ transformations = $x } }) }
        $a = & $m { param($r, $w) Test-ImagesMonthly $r $w } (Rows (U @(4999))) $win
        $b = & $m { param($r, $w) Test-ImagesMonthly $r $w } (Rows (U @(2500, 2500))) $win
        $c = & $m { param($r, $w) Test-ImagesMonthly $r $w } @() $win
        $e = & $m { param($r, $w) Test-ImagesMonthly $r $w } (Rows (U @('x'))) $win
        Assert 'WF3-1: 4999 PASS' ((Test-Same $a.status 'PASS') -and (Test-Same $a.detail 'Image Transformations month-to-date (2026-12-01..2026-12-24): 4999 unique transformation(s) < 5000 (Free monthly limit; 1 row(s))') -and $a.transformations -eq 4999) "$($a.status) :: $($a.detail)"
        Assert 'WF3-2: 2500 + 2500 FAIL' ((Test-Same $b.status 'FAIL') -and (Test-Same $b.detail 'Image Transformations month-to-date (2026-12-01..2026-12-24): 5000 unique transformation(s) >= 5000 (Free monthly limit; 2 row(s))')) "$($b.status) :: $($b.detail)"
        Assert 'WF3-3: no rows -> 0 PASS' ((Test-Same $c.status 'PASS') -and (Test-Same $c.detail 'Image Transformations month-to-date (2026-12-01..2026-12-24): 0 unique transformation(s) < 5000 (Free monthly limit; 0 row(s))') -and $c.transformations -eq 0) "$($c.status) :: $($c.detail)"
        Assert 'WF3-4: non-numeric -> FAIL' ((Test-Same $e.status 'FAIL') -and (Test-Same $e.detail "unreadable Image Transformations row: transformations 'x' (not a non-negative integer)") -and $null -eq $e.transformations) "$($e.status) :: $($e.detail)"
        # 응답 원문(JSON) 그대로 — 형식(수 · 문자열 · bool · null · 객체 · 속성 없음)을 정확히 고정한다
        function JRows([string]$json) { return @($json | ConvertFrom-Json -Depth 20 -DateKind String) }
        $bad = @()
        foreach ($c2 in @('{"transformations":1.5}', '{"transformations":-1}', '{"transformations":"-1"}', '{"transformations":"1.5"}', '{"transformations":"1e3"}', '{"transformations":" 12"}', '{"transformations":""}',
                '{"transformations":true}', '{"transformations":null}', '{"units":7}', '{"transformations":{"a":1}}', '{"transformations":[3]}')) {
            $x = & $m { param($r, $w) Test-ImagesMonthly $r $w } (JRows "[{`"transformations`":1},$c2]") $win
            if (-not (Test-Same $x.status 'FAIL') -or -not ([string]$x.detail).StartsWith("unreadable Image Transformations row: transformations '", [StringComparison]::Ordinal) -or -not ([string]$x.detail).EndsWith("' (not a non-negative integer)", [StringComparison]::Ordinal) -or $null -ne $x.transformations) { $bad += "$c2 -> $($x.status) :: $($x.detail)" }
        }
        Assert 'WF3-5: a row whose transformations is not a non-negative integer (fraction, negative, exponent/space/empty string, bool, null, missing, object, list) -> FAIL even after a good row (fail closed)' ($bad.Count -eq 0) ($bad -join ' || ')
        $f = & $m { param($r, $w) Test-ImagesMonthly $r $w } (JRows '[{"transformations":"12"},{"transformations":3},{"transformations":2.0}]') $win
        Assert 'WF3-6: a digits-only string (uint64 serialized as a string) and an integral JSON number count -> 17 PASS' ((Test-Same $f.status 'PASS') -and (Test-Same $f.detail 'Image Transformations month-to-date (2026-12-01..2026-12-24): 17 unique transformation(s) < 5000 (Free monthly limit; 3 row(s))')) "$($f.status) :: $($f.detail)"
    }
    Test-Case 'WF4' 'Read-GraphQLResponse: curl exit, HTTP 500, non-JSON, errors[], accounts 2, dataset missing, dataset null (FAIL — review F6), empty list (ok, 0 rows), ok' {
        $m = Mod 'Read-GraphQLResponse'
        $okBody = '{"data":{"viewer":{"accounts":[{"ds":[{"units":1},{"units":2}]}]}},"errors":null}'
        # 열: curl exit · stderr · HTTP · 본문 · ok · 오류 접두(ok면 '') · 행 수(ok일 때)
        $cases = @(
            @(7, 'curl: (7) Failed to connect', '', '', $false, '[env] curl exit 7 for POST E: curl: (7) Failed to connect', 0),
            @(0, '', '500', 'oops', $false, 'HTTP 500 from E: oops', 0),
            @(0, '', '200', '<html>', $false, 'response from E is not JSON', 0),
            @(0, '', '200', '{"data":null,"errors":[{"message":"a"},{"message":"b"}]}', $false, 'GraphQL error: a; b', 0),
            @(0, '', '200', '{"data":{"viewer":{"accounts":[{},{}]}},"errors":null}', $false, 'account not visible to this token (data.viewer.accounts has 2 entries)', 0),
            @(0, '', '200', '{"data":{"viewer":{"accounts":[{"x":1}]}},"errors":[]}', $false, 'data.viewer.accounts[0] has no ds (confirm the dataset name on the first operator run)', 0),
            @(0, '', '200', '{"data":{"viewer":{"accounts":[{"ds":null}]}},"errors":null}', $false, 'data.viewer.accounts[0].ds is null (only an empty list means 0 rows; null is not evidence)', 0),
            @(0, '', '200', '{"data":{"viewer":{"accounts":[{"ds":[]}]}}}', $true, '', 0),
            @(0, '', '200', $okBody, $true, '', 2)
        )
        $bad = @()
        foreach ($c in $cases) {
            $x = & $m { param($e1, $e2, $hc, $b) Read-GraphQLResponse $e1 $e2 $hc $b 'ds' 'E' } $c[0] $c[1] $c[2] $c[3]
            if ($x.ok -ne $c[4] -or ($c[4] -and @($x.rows).Count -ne $c[6]) -or (-not $c[4] -and -not ([string]$x.error).StartsWith($c[5], [StringComparison]::Ordinal))) { $bad += "[$($c[2])/$($c[3])] ok=$($x.ok) rows=$(@($x.rows).Count) err=[$($x.error)] want [$($c[5])]" }
        }
        Assert 'WF4-1: response table' ($bad.Count -eq 0) ($bad -join ' || ')
    }
    Test-Case 'WF5' 'Get-CurlVersion / Test-AccountId / Get-WithheldEnvNames' {
        $m = Mod 'Get-CurlVersion'
        $bad = @()
        foreach ($c in @(@("curl 8.10.1 (Windows) libcurl/8.10.1`nRelease-Date", $true, '8.10.1'), @('curl 7.55.0 (x)', $true, '7.55.0'), @('curl 7.54.9 (x)', $false, '7.54.9'), @('nonsense', $false, ''), @('', $false, ''))) {
            $x = & $m { param($t) Get-CurlVersion $t } $c[0]
            if ($x.ok -ne $c[1] -or -not (Test-Same $x.version $c[2])) { $bad += "[$($c[0])] ok=$($x.ok) v=$($x.version) reason=$($x.reason)" }
        }
        Assert 'WF5-1: curl version gate (>= 7.55.0)' ($bad.Count -eq 0) ($bad -join ' || ')
        $a = Mod 'Test-AccountId'
        $bad = @()
        foreach ($c in @(@($account, $true), @('0123456789abcdef0123456789abcdef', $true), @('AAAAAAAABBBBBBBBCCCCCCCCDDDDDDDD', $false), @('abc', $false), @("$account ", $false), @('', $false))) {
            if ((& $a { param($v) Test-AccountId $v } $c[0]) -ne $c[1]) { $bad += "[$($c[0])]" }
        }
        Assert 'WF5-2: account id = 32 lower-case hex' ($bad.Count -eq 0) ($bad -join ', ')
        $g = Mod 'Get-WithheldEnvNames'
        $x = @(& $g { param($n) Get-WithheldEnvNames $n } @('PATH', 'HTTPS_PROXY', 'https_proxy', 'No_Proxy', 'PROXY', 'MY_PROXY_HOST', 'SSLKEYLOGFILE', 'ssl_cert_file', 'CURL_CA_BUNDLE', 'SSL_CERT_DIR', 'CURL_HOME'))
        Assert 'WF5-3: names ending _PROXY (any case) + the four TLS/key-log names, ordinal sort' (Test-Same ($x -join ',') 'CURL_CA_BUNDLE,HTTPS_PROXY,No_Proxy,SSLKEYLOGFILE,SSL_CERT_DIR,https_proxy,ssl_cert_file') "got [$($x -join ',')]"
    }
    Test-Case 'WF6' 'Get-ImagesRequest at a fixed clock (2026-12-24 06:01Z): date_geq/date_leq filter, Date variables (the introspected filter type), selects transformations, since 2026-12-01, until 2026-12-24; no datetime form, no units' {
        $m = Mod 'Get-ImagesRequest'
        $x = & $m { param($a) Get-ImagesRequest (Get-UsageWindows ([DateTime]::new(2026, 12, 24, 6, 1, 0, [DateTimeKind]::Utc)) 7) $a } $account
        $wantQ = 'query ImagesMonth($accountTag: string, $since: Date, $until: Date) { viewer { accounts(filter: {accountTag: $accountTag}) { imagesUniqueTransformations(limit: 10000, filter: {date_geq: $since, date_leq: $until}) { transformations } } } }'
        Assert 'WF6-1: query text exact (date_geq / date_leq; variable types Date as introspected 2026-12-24; result field transformations)' (Test-Same ([string]$x.query) $wantQ) "got [$($x.query)]"
        Assert 'WF6-2: no datetime form and no units field in the images query' (-not (Has-Text ([string]$x.query) 'datetime') -and -not (Has-Text ([string]$x.query) 'units')) "got [$($x.query)]"
        $vj = ConvertTo-Json -InputObject $x.variables -Compress
        Assert 'WF6-3: variables (ordered) = accountTag, since 2026-12-01, until 2026-12-24' (Test-Same $vj "{`"accountTag`":`"$account`",`"since`":`"2026-12-01`",`"until`":`"2026-12-24`"}") "got [$vj]"
        $y = & $m { param($a) Get-ImagesRequest (Get-UsageWindows ([DateTime]::new(2027, 3, 1, 0, 0, 0, [DateTimeKind]::Utc)) 7) $a } $account
        Assert 'WF6-4: first day of the month -> since = until = 2027-03-01' ((Test-Same ([string]$y.variables.since) '2027-03-01') -and (Test-Same ([string]$y.variables.until) '2027-03-01')) "got since=[$($y.variables.since)] until=[$($y.variables.until)]"
    }
    Test-Case 'WF7' 'Format-TypeRef / Get-NamedType / Test-GraphQLName' {
        $m = Mod 'Format-TypeRef'
        $tA = Rows (TyW 'NON_NULL' (TyW 'LIST' (TyW 'NON_NULL' (TyN 'OBJECT' 'Foo'))))
        $tB = Rows (TyN 'SCALAR' 'Date')
        $tC = Rows (TyW 'LIST' (TyN 'ENUM' 'E'))
        $tD = Rows (TyW 'NON_NULL' $null)
        $bad = @()
        foreach ($c in @(@($tA, '[Foo!]!', 'Foo', 'OBJECT'), @($tB, 'Date', 'Date', 'SCALAR'), @($tC, '[E]', 'E', 'ENUM'), @($tD, '?!', '', ''))) {
            $f = & $m { param($t) Format-TypeRef $t } $c[0][0]
            $n = & $m { param($t) Get-NamedType $t } $c[0][0]
            if (-not (Test-Same $f $c[1]) -or -not (Test-Same ([string]$n.name) $c[2]) -or -not (Test-Same ([string]$n.kind) $c[3])) { $bad += "want [$($c[1])] [$($c[2])] [$($c[3])] got [$f] [$($n.name)] [$($n.kind)]" }
        }
        $nul = & $m { Format-TypeRef $null }
        Assert 'WF7-1: GraphQL notation and innermost named type; null -> ?' ($bad.Count -eq 0 -and (Test-Same $nul '?')) "$($bad -join ' || ') null=[$nul]"
        $bad = @()
        foreach ($c in @(@('account', $true), @('Foo_Bar1', $true), @('_x', $true), @('a"b', $false), @('', $false), @('1abc', $false), @('a b', $false), @('a){x}', $false), @("a`n", $false))) {
            if ((& $m { param($v) Test-GraphQLName $v } $c[0]) -ne $c[1]) { $bad += "[$($c[0])]" }
        }
        Assert 'WF7-2: Test-GraphQLName = /\A[_A-Za-z][_0-9A-Za-z]*\z/ (names are inlined into the next query only when they pass)' ($bad.Count -eq 0) ($bad -join ', ')
    }
    Test-Case 'WF8' 'Invoke-ImagesIntrospection with a fake poster: a non-GraphQL type name stops before the next query; no filter argument -> note line and a result-only dataset query' {
        $m = Mod 'Invoke-ImagesIntrospection'
        $w = Get-Window ([DateTime]::UtcNow)
        function New-Poster([hashtable]$resp, $sent) {
            return {
                param($q)
                $sent.Add([string]$q)
                $op = [regex]::Match([string]$q, '\Aquery (Intro[A-Za-z]+) ').Groups[1].Value
                if (-not $resp.ContainsKey($op)) { return @{ ok = $false; obj = $null; error = "no fixture for [$op]" } }
                return @{ ok = $true; obj = ([string]$resp[$op].body | ConvertFrom-Json -Depth 30 -DateKind String); error = '' }
            }.GetNewClosure()
        }
        $resp = New-IntroResponses $w
        $resp['IntroQueryType'] = IntroOk ([ordered]@{ data = [ordered]@{ __schema = [ordered]@{ queryType = [ordered]@{ name = 'Query'; fields = @([ordered]@{ name = 'viewer'; type = (TyN 'OBJECT' 'viewer") { x }') }) } } } })
        $sent = [Collections.Generic.List[string]]::new()
        $a = & $m { param($p) Invoke-ImagesIntrospection $p } (New-Poster $resp $sent)
        Assert 'WF8-1: injected type name -> not ok, error names the step and refuses, only 1 request sent' ((-not $a.ok) -and ([string]$a.error).StartsWith('IntroQueryType: unexpected type name', [StringComparison]::Ordinal) -and (Has-Text ([string]$a.error) 'refusing') -and $sent.Count -eq 1 -and $a.requests -eq 1) "ok=$($a.ok) err=[$($a.error)] sent=$($sent.Count) requests=$($a.requests)"
        $resp2 = New-IntroResponses $w
        $resp2['IntroAccount'] = IntroOk ([ordered]@{ data = [ordered]@{ __type = [ordered]@{ name = 'account'; kind = 'OBJECT'; fields = @(
                            [ordered]@{ name = 'imagesUniqueTransformations'; args = @([ordered]@{ name = 'limit'; type = (TyN 'SCALAR' 'uint64') }); type = (TyW 'LIST' (TyN 'OBJECT' $imgResult)) }) } } })
        $resp2['IntroDataset'] = IntroOk ([ordered]@{ data = [ordered]@{ resultType = [ordered]@{ name = $imgResult; kind = 'OBJECT'; fields = @([ordered]@{ name = 'units'; type = (TyN 'SCALAR' 'uint64') }) } } })
        $sent2 = [Collections.Generic.List[string]]::new()
        $b = & $m { param($p) Invoke-ImagesIntrospection $p } (New-Poster $resp2 $sent2)
        $wantB = @('path: Query.viewer -> viewer.accounts -> account', 'image-fields: account has imagesUniqueTransformations', "field: account.imagesUniqueTransformations: [$imgResult] (OBJECT)", 'arg: imagesUniqueTransformations(limit: uint64) (SCALAR)', 'filter-input: (imagesUniqueTransformations has no filter argument)', "result-field: $imgResult.units: uint64 (SCALAR)")
        $dsQ = @($sent2 | Where-Object { $_.StartsWith('query IntroDataset ', [StringComparison]::Ordinal) })
        Assert 'WF8-2: no filter argument -> ok, note line, 4 requests (no nested query), dataset query asks only resultType' ($b.ok -and (Test-Same (@($b.lines) -join ' || ') ($wantB -join ' || ')) -and $b.requests -eq 4 -and $sent2.Count -eq 4 -and $dsQ.Count -eq 1 -and -not (Has-Text $dsQ[0] 'filterType') -and (Has-Text $dsQ[0] "resultType: __type(name: `"$imgResult`")")) "ok=$($b.ok) err=[$($b.error)] requests=$($b.requests) lines=[$(@($b.lines) -join ' || ')] ds=[$($dsQ -join ' || ')]"
    }
    Test-Case 'WF9' 'Get-ArgumentProblem: no extra argument -> $null; names (-x / --x: a letter, then letters/digits/_, at most 24) shown in order; anything else (values, -a=b, over-long — a dash-prefixed 32-hex account id included) only counted, never shown' {
        $m = Mod 'Get-ArgumentProblem'
        $none = & $m { Get-ArgumentProblem @() }
        Assert 'WF9-1: no extra argument -> $null' ($null -eq $none) "got [$none]"
        $tail = '(known: -Introspect) -- nothing was sent (fail closed)'
        $long = '-' + ('a' * 25)
        # 리뷰 low(2026-12-24): a–f로 시작하는 32자 16진 계정 id에 '-'를 붙이면 이름 꼴(이전 상한 32)로 보여 가려지지 않은 채 찍혔다 — 상한 24로 줄여 개수만 센다.
        $acctLike = '-' + 'abcdef0123456789abcdef0123456789'
        $bad = @()
        foreach ($c in @(
                @(@('-Introspct'), $unknownArgText),
                @(@('-Foo', 'bar', '--x'), "unknown argument(s) -Foo --x + 1 value(s) not shown $tail"),
                @(@($token), "unknown argument(s) 1 value(s) not shown $tail"),
                @(@('-a=b', '-Token:abc', $long, ''), "unknown argument(s) 4 value(s) not shown $tail"),
                @(@($acctLike), "unknown argument(s) 1 value(s) not shown $tail"),
                @(@(('--' + $acctLike.Substring(1))), "unknown argument(s) 1 value(s) not shown $tail"),
                @(@(('-' + ('a' * 24))), "unknown argument(s) -$('a' * 24) $tail"))) {
            $x = & $m { param($e) Get-ArgumentProblem $e } $c[0]
            if (-not (Test-Same ([string]$x) $c[1])) { $bad += "[$(@($c[0]) -join ' ')] got [$x] want [$($c[1])]" }
        }
        Assert 'WF9-2: message table (names shown, values counted)' ($bad.Count -eq 0) ($bad -join ' || ')
    }

    foreach ($o in $script:only) {
        if (@($script:known | Where-Object { Test-Same $_ $o }).Count -eq 0) { $script:fail++; Write-Host "FAIL filter -- unknown case id '$o' in WORKERS_USAGE_HARNESS_TESTS_ONLY (known: $($script:known -join ','))" }
    }
} finally {
    Remove-Fixture
}

Write-Host "elapsed: $([Math]::Round($script:sw.Elapsed.TotalSeconds, 1)) s"
$suffix = ''
if ($script:only.Count -gt 0) { $suffix += " (filtered: $($script:only -join ','))" }
if ($scriptOverride) { $suffix += " (script override: $([IO.Path]::GetFileName($harnessPath)))" }
Write-Host "`n$($script:pass) passed, $($script:fail) failed$suffix"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }
