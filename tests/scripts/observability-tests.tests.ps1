# tests/platform/observability.tests.ps1 하네스 단위 테스트(T096 — US7 관측 검사: Grafana Cloud Prometheus · Loki · Tempo · 알림 규칙 · mute timing ·
#   사용량 + Sentry, 시험 먼저).
# Run: pwsh -NoProfile -File tests/scripts/observability-tests.tests.ps1
# Exit 0 = all pass, 1 = failures. 외부 테스트 프레임워크 없음(tests/scripts/workers-usage-tests.tests.ps1과 같은 구조).
# 배치 이유: 러너 tests/platform/run-platform-tests.ps1은 자기 폴더의 *.tests.ps1을 발견·실행하므로 이 파일은 tests/scripts/에 둔다.
#
# 무엇을 지키나(tasks.md T096 · quickstart US7(T096 보정 2026-12-15) · 결정 DJ-T096-1…5 · DJ-T096-10 · plan §Observability 표 · T099 infra/grafana):
#   - 토큰(GRAFANA_VIEWER_TOKEN)이 없으면 Grafana 단언 19개 SKIP(PASS 아님) · SENTRY_READ_TOKEN이 없으면 sentry-1 SKIP · 둘 다 없으면 curl 호출 0 · exit 0.
#   - 토큰이 glsa_ 꼴이 아니면(glc_ Cloud Access Policy 토큰 혼동) · GRAFANA_URL이 infra/grafana/variables.tf 정규식과 다르면 Grafana 단언 FAIL · 전송 0.
#   - 토큰은 argv · 임시 파일 · 출력 어디에도 없다 — Authorization 헤더는 curl의 stdin(-H @-)으로만(가짜 curl이 호스트별 기대 토큰과 대조 ·
#     Grafana 토큰은 Grafana 호스트에만 · Sentry 토큰은 sentry.io에만). curl은 -q · --proto =https · 리다이렉트 미추적 · 프록시/TLS 변수 제외 ·
#     질의는 -G --data-raw <이름>=<퍼센트 인코딩 값>(argv에 & · 공백 · 따옴표 없음).
#   - 단언 id 20개와 문구(빨강 서명 [gate] until T098 · T099 · T100 포함) · [env] 분류 · 경계(8000 · 40 GB · 26 h) · 결측(0 · 2 · 12 · 14 · 중복).
#   - 정적 드리프트: 규칙 이름 13 = alert-rules.json = plan 표 · absent() 입력 6 = MetricsAbsent 식 · runbook_url 절대 접두 = variables.tf 기본값 +
#     alert-rules.json 상대 경로 · node_uname 조인 질의 = infra/grafana/README.md 「라이브 실측(T096 인계)」 1–3 · mute timing · 규칙 그룹 이름 = alerting.tf ·
#     GRAFANA_URL 정규식 · 기본 URL · 데이터 소스 이름 = variables.tf · ConvertTo-Kebab = tests/scripts/runbooks.tests.ps1(바이트 일치) · 소유 과제 줄 존재 ·
#     quickstart US7 「(T096 보정 2026-12-15)」 문단(OS09 — 단언 범위 · T102 · T097 위임 · 실행 명령 뒤 토큰 지우기).
#   - r1(2026-12-15 독립 리뷰 「고친 뒤 커밋」) 추가: 멈춘 규칙(isPaused) FAIL(H1 · OF7-6) · outbox_dead_total 존재(H2a · OF16 · prom-8) ·
#     settings의 datasources로 uid 찾기 + /api/datasources 403 대비(M2 · O14 · OF18 · O09b) · 규칙 응답 페이지 나눔 [env](L1 · O13 · OF4-5) ·
#     mute 다른 이름 표시(L2) · ordinal 이름 비교(L3 · OF11-4) · Loki 줄 수(L4 · OF4-4) · instant 질의 time= 없음(L5 · O04-8) · curl 자식 환경에
#     토큰 변수 없음(L6 · 모든 실행의 -curl — 가짜 curl이 이름만 기록) · 임시 파일 잔존 note(L7 · OF15) · 노드 2개 구분(L8 · OF17) ·
#     리뷰 맹점 B1 조인 검사 1(OF11-2 · 3) · B2 구성 요소마다 정확히 1(OF12) · B3 Sentry 배열 아님(OF13-1) · B4 조인 질의 하나만 빔 ≠ [gate](OF11-5) ·
#     B5 홈 경로 가림(OF14) · B6 items 없음 = [env](O13 · OF4-6) · B7 네임스페이스 검사(O15 · OF2-2).
#   - r2(2026-12-15 재리뷰 「커밋 가능」 · Low 넷) 추가: isPaused 없음 · null · 불리언 아님 = [env](N1 · OF7-8…11) · Loki values가 배열 아님 = [env]
#     (N3 · OF4-7) · usage-2 수집량 시리즈 없음 = 소유 과제 T098 [gate](L9 · OF9-3…5) · quickstart Cloudflare 줄 CPU p95 = T095(N2 · OS09) ·
#     재리뷰 M2 부분 경로 케이스 O97–O99 → O16–O18.
#   - r3(2026-12-16 라이브 회차 1 · DJ-T096-10) 추가: 지표 수집이 하나도 없으면 사용량 데이터 소스가 grafanacloud_instance_active_series를 0이
#     아니라 아예 내지 않는다 → usage-1 빈 결과 = 소유 과제 T098 판정 · 두 원인(아직 지표 수집 없음 · 사용량 지표 이름이 다름)을 함께 적는다
#     (O19 회차 1 출력 줄 단위 재현 · O20 T098 체크 뒤 그냥 FAIL · OF9-6…10) · obs usage-names 질의를 grafanacloud_(instance|logs|traces)_로
#     넓힘(O04-4 · O04-10 · O19-3 · O20-3). O05는 사용량 시리즈가 있는 변형으로 남는다.
#   - r3 리뷰(2026-12-16) 추가: obs usage-names 줄만 4000자까지 싣는다 — 넓힌 질의로 instance 이름이 ordinal 정렬 앞쪽에 와서, 600자에서
#     자르면 뒤쪽 logs · traces 이름(DJ-T096-4 확정용 · 회차 2는 수집 뒤)이 사라진다(O21 — instance 16 + logs/traces 4 = 600자 넘는 줄 전부 ·
#     4001자 목록 = 앞 4000자 + '...'). 다른 줄의 600자 상한과 O19 회차 1 재현 줄은 그대로다. O19-4: stderr가 비어 있다(녹취는 콘솔 —
#     stdout과 stderr를 함께 담으므로 stdout만 대조하면 stderr에 더한 줄을 놓친다).
#   - 회차 2 보정(T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9) 추가: CnpgBackupStale · MetricsAbsent 입력 4/6 = barman-cloud 플러그인 지표(in-core
#     cnpg_collector_*는 0 — 행복 경로 픽스처도 0 · O04 prom-11 PASS = 플러그인 지표 판정) · 옛 식(in-core)이면 회차 2 prom-11 줄 글자 그대로(O12) ·
#     플러그인 지표 26 h = 낡음(O07) · Test-CnpgBackup 표(OF19) · prom-9 선택자 = exported_component(Alloy 대상 라벨 component = metrics가 있어
#     textfile 자신의 component는 수집 때 exported_component로 바뀐다 — 픽스처 시리즈는 두 라벨을 함께 싣는다 · OF12-4 · 5) · 회차 1 재현 O19는
#     prom-5 · prom-9 기대 줄도 바꾼다 · 정적 OS02-3 · 4(CnpgBackupStale 지표 = 플러그인 = MetricsAbsent 입력 4/6) · OS09-4(quickstart 표지) ·
#     OS10(prom-9 라벨 = PlatformBackupStale 요약 라벨 = 'exported_' + platform-backup.sh의 원래 라벨).
#
# 방식 1 — E2E 케이스(O*): 케이스마다 임시 픽스처(%TEMP%/obstest-<guid>)에 하네스 사본(repo/tests/platform/observability.tests.ps1) ·
#   repo/infra/grafana/alert-rules.json(실물 사본 또는 변형) · repo/specs/003-platform-foundation/tasks.md(합성 — 미체크 · 체크 · 0줄 · 2줄) ·
#   가짜 curl(bin/curl.cmd 심 → bin/fake-curl.ps1 · 라우팅 표 routes.json(키 = 호스트+경로 ? time · start · end를 뺀 질의 인자) · 판 curl-version.txt ·
#   호스트별 기대 토큰 · 기록 curl-calls.log)을 만들고 사본을 자식 pwsh로 실행한다. 자식 PATH = 픽스처 bin + 지금 PATH에서 kubectl.* · oci.* · curl.*
#   파일이 있는 디렉터리를 뺀 나머지(실행마다 첫 curl이 심인지 확인). 자식의 HOME · USERPROFILE · HOMEDRIVE+HOMEPATH · APPDATA · LOCALAPPDATA ·
#   OneDrive* = 픽스처 home/, TMP · TEMP = 픽스처 tmp/, GRAFANA_* · SENTRY_* · 프록시 · TLS · KUBECONFIG · OCI_CLI_* 변수는 지우고 합성 값만 준다.
#   사본에 GetFolderPath · 'Volatile Environment'(덮어쓰기를 따르지 않고 실제 프로필을 돌려주는 출처 — 2026-12-11 실측)가 있으면 실행하지 않는다.
# 방식 2 — 함수 케이스(OF*): 하네스 파일을 AST로 읽어 최상위 함수만 동적 모듈에 넣고 순수 함수를 표로 시험한다.
# 방식 3 — 정적 드리프트(OS*): 하네스 계약(Get-ObservabilityContract)과 저장소 원문을 대조한다(읽기 전용).
# 자기 점검 SELF-home: 실제 프로필의 .kube · .cloudflared 목록(이름 + LastWriteTimeUtc만 — 내용은 열지 않는다)을 실행 앞뒤로 비교한다.
#
# 환경 변수: OBSERVABILITY_HARNESS_SCRIPT(변이 시험 — 요약 줄에 ' (script override: …)') · OBSERVABILITY_HARNESS_TESTS_ONLY(쉼표 목록 — ' (filtered: …)').
# 실행 시간: 가짜 curl 호출 하나가 pwsh 한 번(약 0.4–0.8초) — 무거운 실행(호출 29번) 17개(r3: O19 추가 · O20은 호출 7번 · r3 리뷰: O21은 호출 7번
#   실행 두 번) → 전체 약 6–8분(CPU 혼잡 시 더).
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$scriptOverride = -not [string]::IsNullOrEmpty($env:OBSERVABILITY_HARNESS_SCRIPT)
$harnessPath = if ($scriptOverride) { $env:OBSERVABILITY_HARNESS_SCRIPT } else { Join-Path $repo 'tests/platform/observability.tests.ps1' }
$grafanaToken = 'glsa_t096_synthetic_fixture_not_a_token'
$sentryToken = 't096-synthetic-sentry-read-token-5e7a'
$gHost = 'joshuatech.grafana.net'
$sHost = 'sentry.io'
$prefix = 'https://github.com/joshua92y/joshuatech_ver2/blob/main/docs/runbooks/incident-response.md#'
$T0 = 1765800000   # 합성 시료 시각(unix 초) — 신선도는 시료 시각 기준(질의 time = 서버 time())
$sep = [IO.Path]::PathSeparator
$ci = [Globalization.CultureInfo]::InvariantCulture
$utf8 = [Text.UTF8Encoding]::new($false)
$script:pass = 0
$script:fail = 0
$script:fixtures = @()
$script:known = @()
$script:only = @()
if (-not [string]::IsNullOrWhiteSpace($env:OBSERVABILITY_HARNESS_TESTS_ONLY)) {
    $script:only = @($env:OBSERVABILITY_HARNESS_TESTS_ONLY.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_.Length -gt 0 })
}
$script:sw = [Diagnostics.Stopwatch]::StartNew()

function Assert([string]$name, [bool]$cond, [string]$detail) {
    if ($cond) { $script:pass++; Write-Host "PASS $name" }
    else { $script:fail++; Write-Host "FAIL $name -- $detail" }
}
function Test-Same([string]$a, [string]$b) { return [string]::Equals($a, $b, [StringComparison]::Ordinal) }
function Has-Text([string]$s, [string]$needle) { return ($null -ne $s -and $s.IndexOf($needle, [StringComparison]::Ordinal) -ge 0) }
function In-Set($arr, [string]$v) { foreach ($x in @($arr)) { if (Test-Same "$x" $v) { return $true } }; return $false }
function Test-SeqEqual([string[]]$a, [string[]]$b) {
    $a = @($a); $b = @($b)
    if ($a.Count -ne $b.Count) { return $false }
    for ($i = 0; $i -lt $a.Count; $i++) { if (-not (Test-Same $a[$i] $b[$i])) { return $false } }
    return $true
}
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
# 이 하네스가 쓰는 슬러그 변환기(tests/scripts/runbooks.tests.ps1 정본과 같은 두 정규식 — OS05가 시험 대상의 사본을 정본과 바이트로 묶는다).
function Kebab([string]$name) {
    $s = [regex]::Replace($name, '(?<=[a-z0-9])(?=[A-Z])', '-')
    $s = [regex]::Replace($s, '(?<=[A-Z])(?=[A-Z][a-z])', '-')
    return $s.ToLowerInvariant()
}

# ---------- 자기 점검(사후 탐지): 실제 프로필의 .kube · .cloudflared 목록을 실행 앞뒤로 비교한다 ----------
function Get-WatchDirs {
    $res = [Collections.Generic.List[string]]::new()
    foreach ($h in @([Environment]::GetFolderPath('UserProfile'), $HOME, $env:USERPROFILE)) {
        if ([string]::IsNullOrWhiteSpace($h)) { continue }
        foreach ($sub in @('.kube', '.cloudflared')) {
            $p = Join-Path $h $sub
            if (@($res | Where-Object { [string]::Equals($_, $p, [StringComparison]::OrdinalIgnoreCase) }).Count -eq 0) { $res.Add($p) }
        }
    }
    return $res.ToArray()
}
function Get-DirSnapshot([string]$path) {
    $e = [Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
    if (-not (Test-Path -LiteralPath $path -PathType Container)) {
        if (Test-Path -LiteralPath $path) { return @{ path = $path; exists = $true; entries = $null; error = 'exists but is not a directory' } }
        return @{ path = $path; exists = $false; entries = $e; error = $null }
    }
    try { foreach ($i in @(Get-ChildItem -LiteralPath $path -Force -ErrorAction Stop)) { $e[$i.Name] = "$($i.LastWriteTimeUtc.Ticks)$(if ($i.PSIsContainer) { '/dir' })" } }
    catch { return @{ path = $path; exists = $true; entries = $null; error = $_.Exception.Message } }
    return @{ path = $path; exists = $true; entries = $e; error = $null }
}
function Compare-DirSnapshot($before, $after) {
    $d = @()
    foreach ($s in @(@('before', $before), @('after', $after))) { if (-not [string]::IsNullOrEmpty([string]$s[1].error)) { $d += "listing unreadable ($($s[0])): $($s[1].error)" } }
    if ($d.Count -gt 0) { return $d }
    if ($before.exists -and -not $after.exists) { return @('directory disappeared') }
    if (-not $before.exists -and $after.exists) { $d += 'directory appeared' }
    foreach ($k in @($before.entries.Keys)) {
        if (-not $after.entries.ContainsKey($k)) { $d += "removed $k" }
        elseif (-not (Test-Same $before.entries[$k] $after.entries[$k])) { $d += "modified $k" }
    }
    foreach ($k in @($after.entries.Keys)) { if (-not $before.entries.ContainsKey($k)) { $d += "added $k" } }
    return $d
}
$script:watchBefore = @(Get-WatchDirs | ForEach-Object { Get-DirSnapshot $_ })

# ---------- 가짜 curl(픽스처 bin/fake-curl.ps1) — 실제 네트워크에 닿지 않는다 ----------
$fakeCurl = @'
# 가짜 curl(tests/scripts/observability-tests.tests.ps1이 픽스처 bin/에 쓴다).
# --version: ..\curl-version.txt를 낸다. GET: 마지막 인자 = URL, -G의 --data-raw <이름>=<퍼센트 인코딩 값>을 풀어 라우팅 키(호스트 + 경로 ? time · start ·
# end를 뺀 인자들 — 순서 그대로 &로 잇는다)를 만들고 ..\routes.json에서 응답({exit; code; body; err})을 찾는다(없으면 exit 7 · 'no route').
# -o 파일에 본문, -w @<형식 파일>의 %{http_code}를 코드로 바꿔 stdout. stdin(-H @-)의 Authorization 줄은 호스트별 기대 토큰
# (..\expected-grafana-token.txt · ..\expected-sentry-token.txt)과 대조만 하고 값은 기록하지 않는다. 호출 때마다 TEMP 아래 파일에 토큰이 있는지 본다.
# 기록: ..\curl-calls.log(줄 = 키 TAB auth TAB accept TAB 보인 환경 변수 TAB tmp 토큰 TAB 인자들(0x1F) TAB 전체 질의 인자(&))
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
# 이름만 기록한다(값은 읽어 비었는지만 본다) — 프록시 · TLS · 키 기록 변수와 두 토큰 변수(r1 L6: curl 자식 환경에 토큰이 없어야 한다)
foreach ($n in @('HTTPS_PROXY', 'HTTP_PROXY', 'ALL_PROXY', 'NO_PROXY', 'FTP_PROXY', 'SSLKEYLOGFILE', 'CURL_CA_BUNDLE', 'SSL_CERT_FILE', 'SSL_CERT_DIR', 'GRAFANA_VIEWER_TOKEN', 'SENTRY_READ_TOKEN')) {
    if (-not [string]::IsNullOrEmpty([Environment]::GetEnvironmentVariable($n))) { $seen += $n }
}
function Same([string]$a, [string]$b) { return [string]::Equals($a, $b, [StringComparison]::Ordinal) }
$gTok = [IO.File]::ReadAllText([IO.Path]::Combine($root, 'expected-grafana-token.txt'), $utf8)
$sTok = [IO.File]::ReadAllText([IO.Path]::Combine($root, 'expected-sentry-token.txt'), $utf8)
# TEMP 아래 파일(형식 파일 · 그 밖)에 토큰 글자가 있는가
$tmpTok = 'no'
try {
    foreach ($f in [IO.Directory]::EnumerateFiles([string]$env:TEMP, '*', [IO.SearchOption]::AllDirectories)) {
        $t = ''
        try { $t = [IO.File]::ReadAllText($f, $utf8) } catch { continue }
        if ($t.Contains($gTok) -or $t.Contains($sTok)) { $tmpTok = 'yes'; break }
    }
} catch { $tmpTok = 'scan-error' }
$logPath = [IO.Path]::Combine($root, 'curl-calls.log')
function Write-Log([string]$key, [string]$auth, [string]$accept, [string]$params) {
    $line = "$key`t$auth`t$accept`t$($seen -join ',')`t$tmpTok`t$($argv -join [string][char]31)`t$params"
    for ($j = 0; $j -lt 40; $j++) { try { [IO.File]::AppendAllText($logPath, $line + "`n", $utf8); break } catch { [Threading.Thread]::Sleep(25) } }
}
if (@($argv | Where-Object { Same $_ '--version' }).Count -gt 0) {
    Write-Log 'version' '-' '-' ''
    [Console]::Out.Write([IO.File]::ReadAllText([IO.Path]::Combine($root, 'curl-version.txt'), $utf8))
    exit 0
}
$url = if ($argv.Count -gt 0) { $argv[$argv.Count - 1] } else { '' }
$u = $null
try { $u = [Uri]::new($url) } catch { $u = $null }
$hostName = if ($null -ne $u) { $u.Host } else { '?' }
$path = if ($null -ne $u) { $u.AbsolutePath } else { $url }
$keep = [Collections.Generic.List[string]]::new(); $all = [Collections.Generic.List[string]]::new()
for ($i = 0; $i -lt $argv.Count - 1; $i++) {
    if ([string]::Equals($argv[$i], '--data-raw', [StringComparison]::Ordinal)) {
        $kv = $argv[$i + 1]; $eq = $kv.IndexOf('=')
        $k = if ($eq -ge 0) { $kv.Substring(0, $eq) } else { $kv }
        $v = if ($eq -ge 0) { [Uri]::UnescapeDataString($kv.Substring($eq + 1)) } else { '' }
        $all.Add("$k=$v")
        if (@(@('time', 'start', 'end') | Where-Object { Same $_ $k }).Count -eq 0) { $keep.Add("$k=$v") }
    }
}
$key = "$hostName$path"
if ($keep.Count -gt 0) { $key += '?' + ($keep -join '&') }
$expected = if ((Same $hostName 'sentry.io') -or $hostName.EndsWith('.sentry.io', [StringComparison]::Ordinal)) { $sTok } else { $gTok }
$lines = @(($stdin -replace "`r", '') -split "`n")
$auth = 'absent'
foreach ($l in $lines) { if ($l.StartsWith('Authorization:', [StringComparison]::OrdinalIgnoreCase)) { $auth = if ([string]::Equals($l, "Authorization: Bearer $expected", [StringComparison]::Ordinal)) { 'match' } else { 'mismatch' } } }
$accept = if (@($lines | Where-Object { Same $_ 'Accept: application/json' }).Count -gt 0) { 'json' } else { 'none' }
Write-Log $key $auth $accept ($all -join '&')
$routes = [IO.File]::ReadAllText([IO.Path]::Combine($root, 'routes.json'), $utf8) | ConvertFrom-Json -AsHashtable
if (-not $routes.ContainsKey($key)) { [Console]::Error.WriteLine("fake-curl: no route for $key"); exit 7 }
$rt = $routes[$key]
if ([int]$rt['exit'] -ne 0) { [Console]::Error.Write([string]$rt['err']); exit ([int]$rt['exit']) }
$outArg = After $argv '-o'; $fmtArg = After $argv '-w'
if ($null -ne $outArg) { [IO.File]::WriteAllText($outArg, [string]$rt['body'], $utf8) }
if ($null -ne $fmtArg -and $fmtArg.StartsWith('@', [StringComparison]::Ordinal)) { [Console]::Out.Write([IO.File]::ReadAllText($fmtArg.Substring(1), $utf8).Replace('%{http_code}', [string]$rt['code'])) }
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

# ---------- 응답 조립 ----------
function Json($o) { return (ConvertTo-Json -InputObject $o -Depth 40 -Compress) }
function Resp([string]$body, [string]$code = '200', [int]$exit = 0, [string]$err = '') { return @{ exit = $exit; code = $code; body = $body; err = $err } }
function S([string]$v, $labels = $null, $ts = $null) { return @{ v = $v; labels = $labels; ts = $ts } }
function Vec([object[]]$samples) {
    $res = @(foreach ($s in @($samples)) {
            $lab = if ($null -ne $s.labels) { $s.labels } else { [ordered]@{} }
            $t = if ($null -ne $s.ts) { $s.ts } else { $T0 }
            [ordered]@{ metric = $lab; value = @($t, [string]$s.v) }
        })
    return (Json ([ordered]@{ status = 'success'; data = [ordered]@{ resultType = 'vector'; result = $res } }))
}
function Cnt([string]$n) { return (Vec @(S $n)) }
$EmptyVec = Vec @()
function KProm([string]$expr, [string]$uid = 'uid-prom') { return "$gHost/api/datasources/proxy/uid/$uid/api/v1/query?query=$expr" }
function KUsage([string]$expr) { return (KProm $expr 'uid-usage') }
function KLoki([string]$sel) { return "$gHost/api/datasources/proxy/uid/uid-logs/loki/api/v1/query_range?query=$sel&limit=1&direction=backward" }
function KTempo([string]$q) { return "$gHost/api/datasources/proxy/uid/uid-traces/api/search?q=$q&limit=20" }
$KDs = "$gHost/api/datasources"
$KRules = "$gHost/api/prometheus/grafana/api/v1/rules"
$KSettings = "$gHost/api/frontend/settings"
$KMute = "$gHost/apis/notifications.alerting.grafana.app/v1beta1/namespaces/stacks-123456/timeintervals"
$KSentry = "$sHost/api/0/projects/joshtech/joshtech-admin/events/?statsPeriod=24h"

$ruleNames = @('NodeMemoryHigh', 'ArgoAppOutOfSync', 'ArgoAppUnhealthy', 'CnpgBackupStale', 'PlatformBackupStale', 'PvcUsageHigh', 'VaultSealed',
    'CertExpiringSoon', 'QuotaNearLimit', 'NodeDiskLow', 'OutboxOldestPending', 'MetricsAbsent', 'UpgradeJobFailed')
# 입력 4/6 = barman-cloud 플러그인 지표(T096 회차 2 보정 2026-12-23 — DJ-T096-1: 백업은 플러그인이 만들어 in-core cnpg_collector_*는 0에 머문다)
$absentSels = @('outbox_oldest_pending_seconds{namespace="jt-prod"}', 'platform_backup_last_success_timestamp', 'vault_core_unsealed',
    'barman_cloud_cloudnative_pg_io_last_available_backup_timestamp', 'certmanager_certificate_expiration_timestamp_seconds', 'argocd_app_info')
$absentCounts = @('1', '2', '1', '1', '5', '20')
$selAlloc = 'kube_node_status_allocatable{resource="memory"}'
$qAllocNodes = "count(count by (node) ($selAlloc))"   # r1 L8: 서로 다른 노드 수
# prom-9(T096 회차 2 보정 2026-12-23): Alloy가 대상 라벨 component(= pod 라벨 app.kubernetes.io/component = metrics)를 붙이고 honor_labels가 false라
#   textfile 지표 자신의 component="k3s|vault"는 수집 때 exported_component가 된다 — 픽스처 시리즈는 component = metrics와 exported_component를 함께 싣는다
$lblBackup = 'exported_component'
$selBackup = 'platform_backup_last_success_timestamp{exported_component=~"k3s|vault"}'
function BackupLabels([string]$comp) { return [ordered]@{ __name__ = 'platform_backup_last_success_timestamp'; component = 'metrics'; exported_component = $comp } }
$joinQ = @(
    'count by (nodename) (node_uname_info{nodename=~"joshtech-api|joshtech-cache"})',
    '(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) * on(instance) group_left(nodename) node_uname_info{nodename="joshtech-api"}',
    '(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) * on(instance) group_left(nodename) node_uname_info{nodename="joshtech-cache"}')
$mCnpg = 'cnpg_collector_last_available_backup_timestamp'
$mBarman = 'barman_cloud_cloudnative_pg_io_last_available_backup_timestamp'
$qPvc = 'count(kubelet_volume_stats_capacity_bytes)'
$lokiSel = '{namespace="jt-prod",app="identity-admin"}'
$tempoQ = '{resource.service.name="identity-admin"}'
$tempoProdQ = '{resource.service.name="identity-admin" && resource.k8s.namespace.name="jt-prod"}'
$qActive = 'sum(grafanacloud_instance_active_series)'
$mActive = 'grafanacloud_instance_active_series'
$mLogs = 'grafanacloud_logs_instance_bytes_received_per_second'
$mTraces = 'grafanacloud_traces_instance_bytes_received_per_second'
$qLogs = "sum(avg_over_time($mLogs[30d])) * 2592000"
$qTraces = "sum(avg_over_time($mTraces[30d])) * 2592000"
# r3(DJ-T096-10): usage-1 지표 이름도 확정하도록 grafanacloud_instance_*를 더한 질의(가짜 curl은 이 글자 그대로를 라우팅 키로 받는다)
$qNames = 'count by (__name__) ({__name__=~"grafanacloud_(instance|logs|traces)_.+"})'
# 라이브 회차 1(2026-12-16)에 옛 질의(logs|traces)가 돌려준 사용량 지표 이름 둘(수집 전 — 수집량 지표는 아직 없었다)
$liveUsageNames = @('grafanacloud_logs_instance_query_bytes:rate5m', 'grafanacloud_traces_instance_queries_per_second')

function Rule([string]$name, [string]$state = 'inactive', [string]$health = 'nodata', $url = $null, $alerts = @(), $paused = $false) {
    $u = if ($null -ne $url) { [string]$url } else { $prefix + (Kebab $name) }
    return [ordered]@{ state = $state; name = $name; query = '[]'; duration = 0; annotations = [ordered]@{ runbook_url = $u; summary = 's' }
        labels = [ordered]@{ team = 'platform' }; alerts = @($alerts); health = $health; type = 'alerting'; isPaused = $paused; lastEvaluation = '2026-12-15T00:00:00Z'; evaluationTime = 0.01 }
}
function RGroup([string]$name, $rules, [string]$file = 'JoshuaTech Platform') { return [ordered]@{ name = $name; file = $file; rules = @($rules); interval = 60 } }
# $next: data.groupNextToken(r1 L1 — 비어 있지 않으면 페이지가 나뉜 응답)
function Groups($groups, $next = $null) {
    $data = [ordered]@{ groups = @($groups) }
    if ($null -ne $next) { $data['groupNextToken'] = [string]$next }
    return (Json ([ordered]@{ status = 'success'; data = $data }))
}
function Good-Rules { return @(foreach ($n in $ruleNames) { Rule $n 'inactive' $(if (Test-Same $n 'VaultSealed') { 'ok' } else { 'nodata' }) }) }
function Mute([string]$name = 'k3s-upgrade-window', $weekdays = @('sunday'), [string]$start = '03:00', [string]$end = '05:00', [string]$loc = 'Asia/Seoul') {
    return [ordered]@{ metadata = [ordered]@{ name = 'mt-' + [guid]::NewGuid().ToString('N').Substring(0, 8); namespace = 'stacks-123456' }
        spec = [ordered]@{ name = $name; time_intervals = @([ordered]@{ weekdays = @($weekdays); times = @([ordered]@{ start_time = $start; end_time = $end }); location = $loc }) } }
}
function Mutes($items) { return (Json ([ordered]@{ kind = 'TimeIntervalList'; apiVersion = 'notifications.alerting.grafana.app/v1beta1'; metadata = [ordered]@{}; items = @($items) })) }
function Loki([int]$n) {
    $res = @(if ($n -gt 0) { [ordered]@{ stream = [ordered]@{ namespace = 'jt-prod'; app = 'identity-admin' }; values = @(for ($i = 0; $i -lt $n; $i++) { , @("$($T0)000000000", '{"event":"request","request_id":"synthetic"}') }) } })
    return (Json ([ordered]@{ status = 'success'; data = [ordered]@{ resultType = 'streams'; result = $res; stats = [ordered]@{} } }))
}
function Tempo([int]$n) {
    $tr = @(for ($i = 0; $i -lt $n; $i++) { [ordered]@{ traceID = "t$i"; rootServiceName = 'identity-admin'; rootTraceName = 'GET /health'; startTimeUnixNano = '1'; durationMs = 5 } })
    return (Json ([ordered]@{ traces = $tr; metrics = [ordered]@{ inspectedBytes = '100'; completedJobs = 1; totalJobs = 1 } }))
}
function Sentry($events) { return (Json @($events)) }
function Ev([string]$id, $tags) { return [ordered]@{ eventID = $id; dateCreated = '2026-12-15T00:00:00Z'; tags = @($tags) } }
function Tag([string]$k, [string]$v) { return [ordered]@{ key = $k; value = $v } }
$dsBody = Json @(
    [ordered]@{ id = 1; uid = 'uid-prom'; name = 'grafanacloud-joshuatech-prom'; type = 'prometheus' },
    [ordered]@{ id = 2; uid = 'uid-logs'; name = 'grafanacloud-joshuatech-logs'; type = 'loki' },
    [ordered]@{ id = 3; uid = 'uid-traces'; name = 'grafanacloud-joshuatech-traces'; type = 'tempo' },
    [ordered]@{ id = 4; uid = 'uid-usage'; name = 'grafanacloud-usage'; type = 'prometheus' },
    [ordered]@{ id = 5; uid = 'uid-ash'; name = 'grafanacloud-joshuatech-alert-state-history'; type = 'loki' })
# GET /api/frontend/settings(r1 M2): .namespace + .datasources(이름 → {type; name; uid}) — Viewer도 읽는 데이터 소스 uid의 1차 출처
function Settings([string]$ns = 'stacks-123456', [bool]$withDs = $true) {
    $o = [ordered]@{ namespace = $ns; appUrl = 'https://joshuatech.grafana.net/'; buildInfo = [ordered]@{ version = '12.3.0' } }
    if ($withDs) {
        $m = [ordered]@{}
        foreach ($d in @(@('grafanacloud-joshuatech-prom', 'prometheus', 'uid-prom'), @('grafanacloud-joshuatech-logs', 'loki', 'uid-logs'), @('grafanacloud-joshuatech-traces', 'tempo', 'uid-traces'),
                @('grafanacloud-usage', 'prometheus', 'uid-usage'), @('grafanacloud-joshuatech-alert-state-history', 'loki', 'uid-ash'))) { $m[$d[0]] = [ordered]@{ type = $d[1]; name = $d[0]; uid = $d[2] } }
        $o['datasources'] = $m
    }
    return (Json $o)
}

# 행복 경로 라우팅 표(호출 순서 = 하네스 순서)
function New-Routes {
    $r = [ordered]@{}
    $r[$KDs] = Resp $dsBody
    $r[(KProm "count($selAlloc)")] = Resp (Cnt '2')
    $r[(KProm $qAllocNodes)] = Resp (Cnt '2')
    for ($i = 0; $i -lt 6; $i++) { $r[(KProm "count($($absentSels[$i]))")] = Resp (Cnt $absentCounts[$i]) }
    $r[(KProm 'count(outbox_pending)')] = Resp (Cnt '2')
    $r[(KProm 'count(outbox_dead_total)')] = Resp (Cnt '2')
    $r[(KProm $selBackup)] = Resp (Vec @((S "$($T0 - 18000)" (BackupLabels 'k3s')), (S "$($T0 - 14400)" (BackupLabels 'vault'))))
    $r[(KProm $joinQ[0])] = Resp (Vec @((S '1' ([ordered]@{ nodename = 'joshtech-api' })), (S '1' ([ordered]@{ nodename = 'joshtech-cache' }))))
    $r[(KProm $joinQ[1])] = Resp (Vec @(S '8053063680' ([ordered]@{ instance = 'joshtech-api'; nodename = 'joshtech-api' })))
    $r[(KProm $joinQ[2])] = Resp (Vec @(S '4294967296' ([ordered]@{ instance = 'joshtech-cache'; nodename = 'joshtech-cache' })))
    # in-core = 0(플러그인이 백업을 만들면 그 값은 0에 머문다 — 라이브 회차 2) · 플러그인 = 6 h 전(T096 회차 2 보정 2026-12-23 — DJ-T096-1)
    $r[(KProm $mCnpg)] = Resp (Vec @(S '0' ([ordered]@{ __name__ = $mCnpg; namespace = 'data'; pod = 'pg-main-1' })))
    $r[(KProm $mBarman)] = Resp (Vec @(S "$($T0 - 21600)" ([ordered]@{ __name__ = $mBarman; namespace = 'data'; pod = 'pg-main-1' })))
    $r[(KProm $qPvc)] = Resp $EmptyVec
    $r[(KLoki $lokiSel)] = Resp (Loki 1)
    $r[(KTempo $tempoQ)] = Resp (Tempo 3)
    $r[(KTempo $tempoProdQ)] = Resp (Tempo 0)
    $r[$KRules] = Resp (Groups @((RGroup 'jt-platform' (Good-Rules)), (RGroup 'other-group' @((Rule 'SomeoneElse')) 'Other Folder')))
    $r[$KSettings] = Resp (Settings)
    $r[$KMute] = Resp (Mutes @(Mute))
    $r[(KUsage $qActive)] = Resp (Cnt '4321')
    $r[(KUsage $qLogs)] = Resp (Cnt '12340000000')
    $r[(KUsage $qTraces)] = Resp (Cnt '1200000000')
    # r3: 넓힌 질의의 응답에 grafanacloud_instance_* 이름이 섞여 온다(정렬 전 순서 — 출력은 ordinal 정렬)
    $r[(KUsage $qNames)] = Resp (Vec @((S '1' ([ordered]@{ __name__ = $mLogs })), (S '1' ([ordered]@{ __name__ = $mTraces })), (S '1' ([ordered]@{ __name__ = $mActive }))))
    $r[$KSentry] = Resp (Sentry @((Ev 'e1' @((Tag 'level' 'error'), (Tag 'request_id' 'r-1'))), (Ev 'e2' @((Tag 'level' 'error')))))
    return $r
}
# 빨강 상태(T098 머지 · T099 apply · T100 전): 모든 시리즈 · 로그 · 트레이스 · 규칙 그룹 · mute timing · Sentry 이벤트가 비어 있다. 사용량은 실제 값
#   (사용량 시리즈가 있는 변형 — 수집이 하나도 없는 라이브 회차 1의 모양은 New-LiveRound1Routes · r3).
function New-EmptyRoutes {
    $r = New-Routes
    foreach ($k in @($r.Keys)) {
        if ($k.StartsWith("$gHost/api/datasources/proxy/uid/uid-prom/", [StringComparison]::Ordinal)) { $r[$k] = Resp $EmptyVec }
    }
    $r[(KLoki $lokiSel)] = Resp (Loki 0)
    $r[(KTempo $tempoQ)] = Resp (Tempo 0)
    $r[$KRules] = Resp (Groups @((RGroup 'other-group' @((Rule 'SomeoneElse')) 'Other Folder')))
    $r[$KMute] = Resp (Mutes @())
    $r[$KSentry] = Resp '[]'
    return $r
}
# 라이브 회차 1(2026-12-16 · r3 · DJ-T096-10)의 응답 모양: 어디에도 수집이 없는 스택 — New-EmptyRoutes에 더해 사용량 데이터 소스도
#   grafanacloud_instance_active_series와 로그 · 트레이스 수집량 시리즈를 내지 않는다(값 0인 시리즈가 아니라 빈 벡터). usage-names 질의는
#   그때 보인 이름 둘만 돌려준다(정렬 전 순서를 뒤집어 둔다 — 출력은 ordinal 정렬). 이 응답은 모형 가정이다: 회차 1은 옛 질의(logs|traces)를
#   보냈으므로 넓힌 질의(instance 포함)의 실제 응답은 수집 전에도 grafanacloud_instance_* 이름을 더 담을 수 있다 — 회차 2 판독은 상태 줄 20개 ·
#   끝 줄을 이 케이스와 대조하고 obs usage-names 줄은 VD 기록으로만 본다.
function New-LiveRound1Routes {
    $r = New-EmptyRoutes
    foreach ($q in @($qActive, $qLogs, $qTraces)) { $r[(KUsage $q)] = Resp $EmptyVec }
    $r[(KUsage $qNames)] = Resp (Vec @((S '1' ([ordered]@{ __name__ = $liveUsageNames[1] })), (S '1' ([ordered]@{ __name__ = $liveUsageNames[0] }))))
    return $r
}

# ---------- tasks.md 합성 ----------
function New-Tasks([string]$t098 = '- [ ] T098', [string]$t099 = '- [ ] T099', [string]$t100 = '- [ ] T100') {
    $lines = @('# Tasks (synthetic fixture)', '', '- [X] T097 [P] [US7] ram-budget', '- [ ] T096 [P] [US7] observability')
    foreach ($l in @($t098, $t099, $t100)) { foreach ($x in @($l -split "`n")) { if ($x.Length -gt 0) { $lines += "$x [US7] synthetic task line" } } }
    return (($lines -join "`n") + "`n")
}

# ---------- 픽스처 ----------
function New-Fixture($routes, $tasks = (New-Tasks), [bool]$withCurl = $true, [string]$version = "curl 8.10.1 (Windows) libcurl/8.10.1 Schannel zlib/1.3`nRelease-Date: 2024-09-18`n", $alertRules = $null) {
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('obstest-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    $script:fixtures += $dir
    foreach ($sub in @('bin', 'tmp', 'repo/tests/platform', 'repo/infra/grafana', 'repo/specs/003-platform-foundation', 'home/AppData/Roaming', 'home/AppData/Local', 'home/OneDrive', 'home/.kube', 'home/.cloudflared')) {
        New-Item -ItemType Directory -Path (Join-Path $dir $sub) -Force | Out-Null
    }
    [IO.File]::WriteAllText((Join-Path $dir 'marker.txt'), 'observability harness fixture', $utf8)
    if ($withCurl) {
        [IO.File]::WriteAllText((Join-Path $dir 'bin/curl.cmd'), $shim, $utf8)
        [IO.File]::WriteAllText((Join-Path $dir 'bin/fake-curl.ps1'), $fakeCurl, $utf8)
    }
    [IO.File]::WriteAllText((Join-Path $dir 'curl-version.txt'), $version, $utf8)
    [IO.File]::WriteAllText((Join-Path $dir 'expected-grafana-token.txt'), $grafanaToken, $utf8)
    [IO.File]::WriteAllText((Join-Path $dir 'expected-sentry-token.txt'), $sentryToken, $utf8)
    [IO.File]::WriteAllText((Join-Path $dir 'routes.json'), (ConvertTo-Json -InputObject $routes -Depth 10), $utf8)
    if ($null -ne $tasks) { [IO.File]::WriteAllText((Join-Path $dir 'repo/specs/003-platform-foundation/tasks.md'), $tasks, $utf8) }
    $ar = if ($null -ne $alertRules) { $alertRules } else { [IO.File]::ReadAllText((Join-Path $repo 'infra/grafana/alert-rules.json'), $utf8) }
    [IO.File]::WriteAllText((Join-Path $dir 'repo/infra/grafana/alert-rules.json'), $ar, $utf8)
    if (Test-Path -LiteralPath $harnessPath -PathType Leaf) { Copy-Item -LiteralPath $harnessPath -Destination (Join-Path $dir 'repo/tests/platform/observability.tests.ps1') }
    return $dir
}
function Remove-Fixture {
    foreach ($f in $script:fixtures) {
        $leaf = Split-Path $f -Leaf
        if (-not $leaf.StartsWith('obstest-', [StringComparison]::Ordinal) -or -not (Test-Path -LiteralPath (Join-Path $f 'marker.txt') -PathType Leaf)) { Write-Host "NOTE: not removing unrecognized fixture path $f"; continue }
        for ($i = 0; $i -lt 5; $i++) {
            Remove-Item -LiteralPath $f -Recurse -Force -ErrorAction SilentlyContinue
            if (-not (Test-Path -LiteralPath $f)) { break }
            Start-Sleep -Milliseconds 400
        }
    }
    $script:fixtures = @()
}
$guardNames = @('SSLKEYLOGFILE', 'CURL_CA_BUNDLE', 'SSL_CERT_FILE', 'SSL_CERT_DIR', 'KUBECONFIG')
$homeBypassNames = @('GetFolderPath', 'Volatile Environment')
function Get-ChildHomeEnv([string]$dir) {
    $h = [IO.Path]::GetFullPath((Join-Path $dir 'home'))
    $root = [IO.Path]::GetPathRoot($h)
    return [ordered]@{
        HOME = $h; USERPROFILE = $h; HOMEDRIVE = $root.TrimEnd('\', '/'); HOMEPATH = $h.Substring($root.TrimEnd('\', '/').Length)
        APPDATA = Join-Path $h 'AppData\Roaming'; LOCALAPPDATA = Join-Path $h 'AppData\Local'
        OneDrive = Join-Path $h 'OneDrive'; OneDriveConsumer = Join-Path $h 'OneDrive'; OneDriveCommercial = Join-Path $h 'OneDrive'
    }
}
# $envSet: 이름 → 값($null = 지움). 기본: 두 토큰 = 합성 값. 물려받은 GRAFANA_* · SENTRY_* · 프록시 · TLS · KUBECONFIG · OCI_CLI_*는 먼저 지운다.
function Invoke-Harness([string]$dir, [hashtable]$envSet = @{}, [bool]$withCurl = $true, [int]$timeoutSec = 300) {
    $h = Join-Path $dir 'repo/tests/platform/observability.tests.ps1'
    if (-not (Test-Path -LiteralPath $h -PathType Leaf)) { return @{ out = "<missing harness: $harnessPath>"; err = ''; code = 127; wall = 0.0; timedOut = $false } }
    $hText = [IO.File]::ReadAllText($h)
    foreach ($bn in $homeBypassNames) {
        if ($hText.IndexOf($bn, [StringComparison]::OrdinalIgnoreCase) -ge 0) { return @{ out = "<refusing to run: the harness copy names $bn (home isolation bypass)>"; err = ''; code = 125; wall = 0.0; timedOut = $false } }
    }
    $bin = Join-Path $dir 'bin'
    $childPath = $bin + $sep + $script:safePath
    $first = Find-FirstCommand $childPath 'curl'
    if ($withCurl) {
        if (-not [string]::Equals($first, (Join-Path $bin 'curl.cmd'), [StringComparison]::OrdinalIgnoreCase)) { return @{ out = "<refusing to run: the first curl on the child PATH is '$first', not the fixture shim>"; err = ''; code = 125; wall = 0.0; timedOut = $false } }
    } elseif ($null -ne $first) { return @{ out = "<refusing to run: 'curl' is reachable on the child PATH ($first)>"; err = ''; code = 125; wall = 0.0; timedOut = $false } }
    $psi = [Diagnostics.ProcessStartInfo]::new([Environment]::ProcessPath)
    foreach ($x in @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $h)) { $psi.ArgumentList.Add([string]$x) }
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.RedirectStandardInput = $true
    foreach ($k in @($psi.Environment.Keys)) {
        $ku = $k.ToUpperInvariant()
        if ($ku.EndsWith('_PROXY') -or (In-Set $guardNames $ku) -or $ku.StartsWith('GRAFANA_') -or $ku.StartsWith('SENTRY_') -or $ku.StartsWith('OCI_CLI_')) { [void]$psi.Environment.Remove($k) }
    }
    $psi.Environment['PATH'] = $childPath
    $psi.Environment['TMP'] = Join-Path $dir 'tmp'
    $psi.Environment['TEMP'] = Join-Path $dir 'tmp'
    $psi.Environment['GRAFANA_VIEWER_TOKEN'] = $grafanaToken
    $psi.Environment['SENTRY_READ_TOKEN'] = $sentryToken
    foreach ($k in @($envSet.Keys)) { if ($null -eq $envSet[$k]) { [void]$psi.Environment.Remove([string]$k) } else { $psi.Environment[[string]$k] = [string]$envSet[$k] } }
    $homeEnv = Get-ChildHomeEnv $dir   # $envSet이 덮을 수 없다
    foreach ($k in @($homeEnv.Keys)) { $psi.Environment[$k] = $homeEnv[$k] }
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $p = [Diagnostics.Process]::Start($psi)
    $p.StandardInput.Close()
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
    $tail = if ($lines.Count -gt 16) { @('...') + $lines[($lines.Count - 16)..($lines.Count - 1)] } else { $lines }
    return "code=$($r.code) wall=$([Math]::Round([double]$r.wall, 1))s timedOut=$($r.timedOut) out=[$($tail -join ' | ')] err=[$($r.err.Trim())]"
}
function Get-Summary($r) { $l = @(Get-Lines $r); if ($l.Count -eq 0) { return '' }; return [string]$l[$l.Count - 1] }
function Get-IdResult($r, [string]$id) {
    $hits = @(@(Get-Lines $r) | Where-Object { $l = $_; @(@('PASS', 'FAIL', 'SKIP') | Where-Object { $l.StartsWith("$_ ${id}: ", [StringComparison]::Ordinal) }).Count -gt 0 })
    if ($hits.Count -ne 1) { return @{ n = $hits.Count; status = ''; detail = ''; line = ($hits -join ' || ') } }
    $l = [string]$hits[0]
    return @{ n = 1; status = $l.Substring(0, 4); detail = $l.Substring(("XXXX ${id}: ").Length); line = $l }
}
function Get-Obs($r, [string]$id) { return @(@(Get-Lines $r) | Where-Object { $_.StartsWith("obs ${id}: ", [StringComparison]::Ordinal) } | ForEach-Object { $_.Substring(("obs ${id}: ").Length) }) }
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
            $f = $l.Split([char[]]@([char]9), 7)
            @{ key = $f[0]; auth = $f[1]; accept = $f[2]; env = $f[3]; tmpTok = $f[4]; argv = @($f[5].Split([char]31)); params = $(if ($f.Count -ge 7) { $f[6] } else { '' }) }
        })
}
function Get-Param($call, [string]$name) {
    foreach ($kv in @(([string]$call['params']).Split('&'))) { $i = $kv.IndexOf('='); if ($i -gt 0 -and (Test-Same $kv.Substring(0, $i) $name)) { return $kv.Substring($i + 1) } }
    return $null
}
$allIds = @('prom-1', 'prom-2', 'prom-3', 'prom-4', 'prom-5', 'prom-6', 'prom-7', 'prom-8', 'prom-9', 'prom-10', 'prom-11', 'logs-1', 'traces-1', 'rules-1', 'rules-2', 'rules-3', 'mute-1', 'usage-1', 'usage-2', 'sentry-1')
$grafanaIds = @($allIds | Where-Object { -not (Test-Same $_ 'sentry-1') })
# 모든 실행 공통: 끝까지 돌았다 · 두 토큰이 출력에 없다 · GET 호출마다 인자 계약(-q 첫 인자 · -s -S · --max-time 30 · --proto =https · -G · -H @- · -o <TEMP의 observability-*> ·
#   -w @<TEMP의 observability-*> · --data-raw <이름>=<값> 쌍 · 끝 = https URL · 금지 플래그 0 · 토큰 글자 0) · Authorization = 호스트별 기대 토큰(stdin) · Accept json ·
#   프록시/TLS 변수 미전달 · 호출 때 TEMP의 어떤 파일에도 토큰 없음 · 실행 뒤 픽스처 tmp/ 잔존 0
function Assert-Run([string]$id, $r, [string]$dir) {
    $lines = @(Get-Lines $r)
    $last = if ($lines.Count -gt 0) { $lines[$lines.Count - 1] } else { '' }
    Assert "${id}-end: ran to completion (last line is the 'N passed, N failed, N skipped' summary)" ((-not $r.timedOut) -and [regex]::IsMatch($last, '\A\d+ passed, \d+ failed, \d+ skipped\z')) (Format-Result $r)
    $all = $r.out + "`n" + $r.err
    Assert "${id}-mask: neither token appears in the output" (-not (Has-Text $all $grafanaToken) -and -not (Has-Text $all $sentryToken)) (Format-Result $r)
    $tmpDir = [IO.Path]::GetFullPath((Join-Path $dir 'tmp'))
    $bad = @()
    foreach ($c in @(Get-CurlCalls $dir)) {
        $a = @($c['argv'])
        $joined = ($a -join ' ') + ' ' + $c['params']
        if ((Has-Text $joined $grafanaToken) -or (Has-Text $joined $sentryToken)) { $bad += "token in argv ($($c['key']))" }
        if (-not (Test-Same $c['tmpTok'] 'no')) { $bad += "token in a TEMP file during the call ($($c['key']): $($c['tmpTok']))" }
        if (Test-Same $c['key'] 'version') { if (-not (Test-Same ($a -join ' ') '-q --version')) { $bad += "version call argv [$($a -join ' ')]" }; continue }
        $shape = ($a.Count -ge 15) -and (($a.Count - 15) % 2 -eq 0) -and (Test-Same $a[0] '-q') -and (Test-Same $a[1] '-s') -and (Test-Same $a[2] '-S') -and (Test-Same $a[3] '--max-time') -and (Test-Same $a[4] '30') -and
        (Test-Same $a[5] '--proto') -and (Test-Same $a[6] '=https') -and (Test-Same $a[7] '-G') -and (Test-Same $a[8] '-H') -and (Test-Same $a[9] '@-') -and (Test-Same $a[10] '-o') -and (Test-Same $a[12] '-w')
        if ($shape) {
            $outOk = $a[11].StartsWith((Join-Path $tmpDir 'observability-'), [StringComparison]::OrdinalIgnoreCase)
            $fmtOk = $a[13].StartsWith('@' + (Join-Path $tmpDir 'observability-'), [StringComparison]::OrdinalIgnoreCase)
            if (-not ($outOk -and $fmtOk)) { $bad += "temp files outside TEMP or not observability-* [$($a[11])] [$($a[13])]" }
            for ($i = 14; $i -lt $a.Count - 1; $i += 2) {
                if (-not (Test-Same $a[$i] '--data-raw') -or -not [regex]::IsMatch($a[$i + 1], '\A[a-zA-Z]+=[A-Za-z0-9._~%-]*\z')) { $bad += "query argument [$($a[$i]) $($a[$i + 1])]" }
            }
            if (-not $a[$a.Count - 1].StartsWith('https://', [StringComparison]::Ordinal) -or $a[$a.Count - 1].Contains('?')) { $bad += "URL [$($a[$a.Count - 1])]" }
        } else { $bad += "GET argv shape [$($a -join ' ')]" }
        $forbidden = @($a | Where-Object { In-Set @('-L', '-k', '-x', '-u', '-K', '-b', '--insecure', '--location', '--proxy', '--config', '--trace', '--trace-ascii', '-v', '--verbose', '-d', '--data', '-F') $_ })
        if ($forbidden.Count -gt 0) { $bad += "forbidden flag(s) $($forbidden -join ',')" }
        if (-not (Test-Same $c['auth'] 'match')) { $bad += "Authorization via stdin = $($c['auth']) ($($c['key']))" }
        if (-not (Test-Same $c['accept'] 'json')) { $bad += "Accept via stdin = $($c['accept'])" }
        if (-not [string]::IsNullOrEmpty($c['env'])) { $bad += "curl saw $($c['env'])" }
    }
    Assert "${id}-curl: curl calls keep the tokens off argv and TEMP files (stdin -H @-, per-host token), use https only, -G --data-raw encoded queries, no redirects/proxy/insecure flags, no proxy/TLS env" ($bad.Count -eq 0) ($bad -join ' || ')
    $left = @(Get-ChildItem -LiteralPath (Join-Path $dir 'tmp') -File -Recurse -ErrorAction SilentlyContinue)
    Assert "${id}-tmp: no temp file left (response and write-out format files removed)" ($left.Count -eq 0) "left: $((@($left | ForEach-Object { $_.Name })) -join ', ')"
}
function Get-Keys([string]$dir) { return @(@(Get-CurlCalls $dir) | ForEach-Object { [string]$_['key'] }) }

# ---------- AST 모듈 ----------
function Import-HarnessModule([string]$path) {
    $tokens = $null; $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($path, [ref]$tokens, [ref]$errors)
    if (@($errors).Count -gt 0) { throw "harness does not parse: $(@($errors)[0].Message)" }
    $funcs = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false))
    $text = (@($funcs | ForEach-Object { $_.Extent.Text }) -join "`n") + "`nExport-ModuleMember -Function @()`n"
    return (New-Module -Name ('obsharness-' + [guid]::NewGuid().ToString('N')) -ScriptBlock ([scriptblock]::Create($text)))
}
function Test-ModuleHas($mod, [string]$fn) { return [bool](& $mod { param($n) $null -ne (Get-Command -Name $n -CommandType Function -ErrorAction SilentlyContinue) } $fn) }

# ---------- 기대 문구 ----------
$skipGrafana = 'GRAFANA_VIEWER_TOKEN is not set -- SKIP, not PASS (Grafana Viewer service-account token; live run with the user present -- T096 VD-7 / T102)'
$skipSentry = 'SENTRY_READ_TOKEN is not set -- SKIP, not PASS (Sentry read-only auth token; live run -- T096 / T102)'
$badToken = 'GRAFANA_VIEWER_TOKEN is set but is not a Grafana service-account token (glsa_ followed by [A-Za-z0-9_]; a glc_ Cloud Access Policy token is refused) -- not sent'
$badUrl = 'GRAFANA_URL is not a Grafana Cloud stack URL (^https://[a-z0-9-]+\.grafana\.net/$ -- infra/grafana/variables.tf) -- not sent'
function Want-Pass([string]$id) {
    switch -CaseSensitive ($id) {
        'prom-1' { return 'kube_node_status_allocatable{resource="memory"}: 2 series on 2 distinct node(s) (exactly 2 -- one per node)' }
        'prom-2' { return 'outbox_oldest_pending_seconds{namespace="jt-prod"}: 1 series (>= 1 -- MetricsAbsent input 1/6)' }
        'prom-3' { return 'platform_backup_last_success_timestamp: 2 series (>= 1 -- MetricsAbsent input 2/6)' }
        'prom-4' { return 'vault_core_unsealed: 1 series (>= 1 -- MetricsAbsent input 3/6)' }
        'prom-5' { return 'barman_cloud_cloudnative_pg_io_last_available_backup_timestamp: 1 series (>= 1 -- MetricsAbsent input 4/6)' }
        'prom-6' { return 'certmanager_certificate_expiration_timestamp_seconds: 5 series (>= 1 -- MetricsAbsent input 5/6)' }
        'prom-7' { return 'argocd_app_info: 20 series (>= 1 -- MetricsAbsent input 6/6)' }
        'prom-8' { return 'outbox_pending: 2 series; outbox_dead_total: 2 series (>= 1 each -- relay 9464 outbox_* metrics)' }
        'prom-9' { return 'platform_backup_last_success_timestamp{exported_component=~"k3s|vault"}: exported_component=k3s 1 series, oldest 5.0 h; exported_component=vault 1 series, oldest 4.0 h (each exactly 1 series, < 26 h)' }
        'prom-10' { return 'node_uname_info join: check 1 nodename joshtech-api, joshtech-cache (value 1 each); check 2 (nodename="joshtech-api") 1 series; check 3 (nodename="joshtech-cache") 1 series -- infra/grafana/README.md live checks 1-3' }
        'prom-11' { return 'CnpgBackupStale uses barman_cloud_cloudnative_pg_io_last_available_backup_timestamp: 1 series, oldest 6.0 h; cnpg_collector_last_available_backup_timestamp: 1 series, 1 with value 0 (no backup recorded) (recorded -- VD-T098-l) -- the in-use metric is < 26 h old' }
        'logs-1' { return '{namespace="jt-prod",app="identity-admin"}: >= 1 log line in the last 15 min (query_range limit=1)' }
        'traces-1' { return '{resource.service.name="identity-admin"}: 3 trace(s) in the last 24 h (limit 20)' }
        'rules-1' { return 'rule group jt-platform: 13 rules = the 13 names of tasks.md T096' }
        'rules-2' { return "13 rules: runbook_url = $prefix<kebab(name)>" }
        'rules-3' { return '13 rules Normal (state inactive, not paused, health ok or nodata); MetricsAbsent not firing/pending' }
        'mute-1' { return 'k3s-upgrade-window: sunday 03:00-05:00 Asia/Seoul (the only mute timing; namespace stacks-123456)' }
        'usage-1' { return 'sum(grafanacloud_instance_active_series) = 4321 < 8000' }
        'usage-2' { return "30-day ingest: logs 12.34 GB + traces 1.20 GB = 13.54 GB < 40 GB (avg bytes/s x 30 d: $mLogs + $mTraces)" }
        'sentry-1' { return 'joshtech/joshtech-admin: 2 event(s) in the last 24 h, 1 with a request_id tag' }
    }
    throw "no expected PASS text for $id"
}
$obsPvc0 = 'count(kubelet_volume_stats_capacity_bytes) = 0 (record only -- PvcUsageHigh input; 0 = local-path volumes report no kubelet volume stats, accepted gap DJ-T096-2: NodeDiskLow covers the node root FS)'
$obsProd0 = '{resource.service.name="identity-admin" && resource.k8s.namespace.name="jt-prod"}: 0 trace(s) in the last 24 h (record only -- prod OTLP export starts after G-PR4)'
$obsNames = "$mActive, $mLogs, $mTraces (usage metrics visible to this token -- VD DJ-T096-4)"
# r3: 라이브 회차 1(2026-12-16) 3단계 실행 출력 — .superpowers/t096/live/2026-12-16-round1.md 코드 블록을 글자 그대로 옮겼다(토큰 입력 줄 제외).
#   O19는 이 가운데 usage-1 줄 하나만 새 [gate] 줄로 바꿔 전체 출력과 줄 단위로 대조한다(나머지 22줄 · 빈 줄 · 끝 줄은 그대로).
$liveRound1Text = @'
FAIL prom-1: [gate] until T098 (0 series for kube_node_status_allocatable{resource="memory"}; T098 unchecked in tasks.md)
FAIL prom-2: [gate] until T098 (0 series for outbox_oldest_pending_seconds{namespace="jt-prod"}; T098 unchecked in tasks.md)
FAIL prom-3: [gate] until T098 (0 series for platform_backup_last_success_timestamp; T098 unchecked in tasks.md)
FAIL prom-4: [gate] until T098 (0 series for vault_core_unsealed; T098 unchecked in tasks.md)
FAIL prom-5: [gate] until T098 (0 series for cnpg_collector_last_available_backup_timestamp; T098 unchecked in tasks.md)
FAIL prom-6: [gate] until T098 (0 series for certmanager_certificate_expiration_timestamp_seconds; T098 unchecked in tasks.md)
FAIL prom-7: [gate] until T098 (0 series for argocd_app_info; T098 unchecked in tasks.md)
FAIL prom-8: [gate] until T098 (0 series for outbox_pending and outbox_dead_total; T098 unchecked in tasks.md)
FAIL prom-9: [gate] until T098 (0 series for platform_backup_last_success_timestamp{component=~"k3s|vault"}; T098 unchecked in tasks.md)
FAIL prom-10: [gate] until T098 (0 series for the node_uname_info join -- infra/grafana/README.md live checks 1-3; T098 unchecked in tasks.md)
FAIL prom-11: [gate] until T098 (0 series for cnpg_collector_last_available_backup_timestamp and barman_cloud_cloudnative_pg_io_last_available_backup_timestamp; T098 unchecked in tasks.md)
obs pvc-1: count(kubelet_volume_stats_capacity_bytes) = 0 (record only -- PvcUsageHigh input; 0 = local-path volumes report no kubelet volume stats, accepted gap DJ-T096-2: NodeDiskLow covers the node root FS)
FAIL logs-1: [gate] until T098 (0 log lines for {namespace="jt-prod",app="identity-admin"} in the last 15 min; T098 unchecked in tasks.md)
FAIL traces-1: [gate] until T098 (0 traces for {resource.service.name="identity-admin"} in the last 24 h; T098 unchecked in tasks.md)
obs traces-prod: {resource.service.name="identity-admin" && resource.k8s.namespace.name="jt-prod"}: 0 trace(s) in the last 24 h (record only -- prod OTLP export starts after G-PR4)
FAIL rules-1: [gate] until T099 (rule group jt-platform not found -- 0 of 13 rules; T099 unchecked in tasks.md)
FAIL rules-2: [gate] until T099 (rule group jt-platform not found -- 0 of 13 rules; T099 unchecked in tasks.md)
FAIL rules-3: [gate] until T099 (rule group jt-platform not found -- 0 of 13 rules; T099 unchecked in tasks.md)
FAIL mute-1: [gate] until T099 (0 mute timings -- k3s-upgrade-window not found; T099 unchecked in tasks.md)
FAIL usage-1: 0 series for sum(grafanacloud_instance_active_series) (usage data source)
FAIL usage-2: [gate] until T098 (0 series for grafanacloud_logs_instance_bytes_received_per_second and grafanacloud_traces_instance_bytes_received_per_second -- no log/trace ingestion yet, or the usage metric name differs (VD DJ-T096-4; see the obs usage-names line); T098 unchecked in tasks.md)
obs usage-names: grafanacloud_logs_instance_query_bytes:rate5m, grafanacloud_traces_instance_queries_per_second (usage metrics visible to this token -- VD DJ-T096-4)
FAIL sentry-1: [gate] until T100 (0 events for joshtech/joshtech-admin in the last 24 h; T100 unchecked in tasks.md)

0 passed, 20 failed, 0 skipped
'@
$liveRound1Recorded = @(($liveRound1Text -replace "`r", '') -split "`n")
$liveUsage1Old = 'FAIL usage-1: 0 series for sum(grafanacloud_instance_active_series) (usage data source)'
# DJ-T096-10: 빈 결과의 <무엇> — usage-2(r2 L9)와 같은 꼴로 두 원인을 적는다
$liveUsage1What = "0 series for $qActive -- no metric ingestion yet, or the usage metric name differs (VD DJ-T096-4; see the obs usage-names line)"
$liveUsage1Gate = "[gate] until T098 ($liveUsage1What; T098 unchecked in tasks.md)"
# T096 회차 2 보정 2026-12-23(DJ-T096-1 · prom-9): 회차 1 뒤 MetricsAbsent 입력 4/6이 플러그인 지표로, prom-9 선택자가 exported_component로 바뀌었다 —
#   기록 원문은 그대로 두고 기대 줄에서만 두 줄을 바꾼다(usage-1과 같은 방식 · prom-11 줄은 두 지표 이름 순서 = 계약 CnpgMetrics라 그대로다)
$liveProm5Old = 'FAIL prom-5: [gate] until T098 (0 series for cnpg_collector_last_available_backup_timestamp; T098 unchecked in tasks.md)'
$liveProm9Old = 'FAIL prom-9: [gate] until T098 (0 series for platform_backup_last_success_timestamp{component=~"k3s|vault"}; T098 unchecked in tasks.md)'
$liveRound1Swaps = @(
    @($liveUsage1Old, "FAIL usage-1: $liveUsage1Gate"),
    @($liveProm5Old, "FAIL prom-5: [gate] until T098 (0 series for $($absentSels[3]); T098 unchecked in tasks.md)"),
    @($liveProm9Old, "FAIL prom-9: [gate] until T098 (0 series for $selBackup; T098 unchecked in tasks.md)"))
$liveRound1Want = @($liveRound1Recorded | ForEach-Object { $line = $_; $hit = @($liveRound1Swaps | Where-Object { Test-Same $_[0] $line }); if ($hit.Count -eq 1) { $hit[0][1] } else { $line } })
# 라이브 회차 2(2026-12-23) prom-11 줄 — 고치기 전 식(CnpgBackupStale = in-core)이 낸 그대로(컨트롤러 기록 · O12가 옛 식 변형으로 재현한다)
$liveRound2Prom11 = 'CnpgBackupStale uses cnpg_collector_last_available_backup_timestamp: 1 series, 1 with value 0 (no backup recorded); barman_cloud_cloudnative_pg_io_last_available_backup_timestamp: 1 series, oldest 10.2 h (recorded -- VD-T098-l) -- the in-use metric is not fresh while barman_cloud_cloudnative_pg_io_last_available_backup_timestamp is: switch CnpgBackupStale and the MetricsAbsent input to it (DJ-T096-1)'
$liveObsNames = "$($liveUsageNames -join ', ') (usage metrics visible to this token -- VD DJ-T096-4)"
# 두 줄 목록의 차이(줄 번호 · 받은 줄 · 기대 줄) — 같으면 빈 목록
function Get-LineDiffs($got, $want) {
    $got = @($got); $want = @($want)
    $d = @()
    for ($i = 0; $i -lt [Math]::Max($got.Count, $want.Count); $i++) {
        $g = if ($i -lt $got.Count) { [string]$got[$i] } else { $null }
        $w = if ($i -lt $want.Count) { [string]$want[$i] } else { $null }
        if ($null -eq $g -or $null -eq $w -or -not (Test-Same $g $w)) { $d += "line $($i + 1): got [$(if ($null -eq $g) { '<none>' } else { $g })] want [$(if ($null -eq $w) { '<none>' } else { $w })]" }
    }
    return $d
}
# ordinal 정렬 사본(시험 대상 obs usage-names의 List.Sort(StringComparer.Ordinal)과 같은 순서 · r3 리뷰 O21)
function Get-OrdinalSorted([string[]]$a) { $l = [Collections.Generic.List[string]]::new([string[]]@($a)); $l.Sort([StringComparer]::Ordinal); return $l.ToArray() }
function Want-Empty([string]$id) {
    switch -CaseSensitive ($id) {
        'prom-1' { return @('T098', "0 series for $selAlloc") }
        'prom-8' { return @('T098', '0 series for outbox_pending and outbox_dead_total') }
        'prom-9' { return @('T098', "0 series for $selBackup") }
        'prom-10' { return @('T098', '0 series for the node_uname_info join -- infra/grafana/README.md live checks 1-3') }
        'prom-11' { return @('T098', "0 series for $mCnpg and $mBarman") }
        'logs-1' { return @('T098', "0 log lines for $lokiSel in the last 15 min") }
        'traces-1' { return @('T098', "0 traces for $tempoQ in the last 24 h") }
        'rules-1' { return @('T099', 'rule group jt-platform not found -- 0 of 13 rules') }
        'rules-2' { return @('T099', 'rule group jt-platform not found -- 0 of 13 rules') }
        'rules-3' { return @('T099', 'rule group jt-platform not found -- 0 of 13 rules') }
        'mute-1' { return @('T099', '0 mute timings -- k3s-upgrade-window not found') }
        'sentry-1' { return @('T100', '0 events for joshtech/joshtech-admin in the last 24 h') }
    }
    if ($id -match '\Aprom-([2-7])\z') { return @('T098', "0 series for $($absentSels[[int]$Matches[1] - 2])") }
    throw "no expected empty text for $id"
}
$emptyIds = @($allIds | Where-Object { -not (In-Set @('usage-1', 'usage-2') $_) })
$dsHint = ' (set GRAFANA_PROM_UID, GRAFANA_LOGS_UID, GRAFANA_TRACES_UID and GRAFANA_USAGE_UID to skip the lookup -- VD)'
$nsHint = ' (set GRAFANA_NAMESPACE, e.g. stacks-<stack id>, to skip the lookup -- VD)'
# 행복 경로 호출 순서(r1 M2: settings 한 번이 데이터 소스 uid와 네임스페이스를 함께 준다 — /api/datasources는 settings에 없을 때만)
function Expected-Keys {
    $k = @('version', $KSettings, (KProm "count($selAlloc)"), (KProm $qAllocNodes))
    foreach ($s in $absentSels) { $k += (KProm "count($s)") }
    $k += @((KProm 'count(outbox_pending)'), (KProm 'count(outbox_dead_total)'), (KProm $selBackup), (KProm $joinQ[0]), (KProm $joinQ[1]), (KProm $joinQ[2]), (KProm $mCnpg), (KProm $mBarman), (KProm $qPvc),
        (KLoki $lokiSel), (KTempo $tempoQ), (KTempo $tempoProdQ), $KRules, $KMute, (KUsage $qActive), (KUsage $qLogs), (KUsage $qTraces), (KUsage $qNames), $KSentry)
    return $k
}

try {
    # ================= E2E 케이스 =================
    Test-Case 'O01' 'no tokens -> 20 SKIP (19 Grafana + sentry-1, not PASS); curl never called (not even --version); exit 0' {
        $d = New-Fixture (New-Routes)
        $r = Invoke-Harness $d @{ GRAFANA_VIEWER_TOKEN = $null; SENTRY_READ_TOKEN = $null }
        Assert-Run 'O01' $r $d
        Assert 'O01-1: exit 0, summary "0 passed, 0 failed, 20 skipped"' ($r.code -eq 0 -and (Test-Same (Get-Summary $r) '0 passed, 0 failed, 20 skipped')) (Format-Result $r)
        foreach ($id in $grafanaIds) { Assert-IdExact "O01-$id SKIP" $r $id 'SKIP' @($skipGrafana) }
        Assert-IdExact 'O01-sentry-1 SKIP' $r 'sentry-1' 'SKIP' @($skipSentry)
        Assert 'O01-2: curl never called' (@(Get-CurlCalls $d).Count -eq 0) "calls=$(@(Get-CurlCalls $d).Count)"
        Assert 'O01-3: no obs lines' (@(Get-Lines $r | Where-Object { $_.StartsWith('obs ', [StringComparison]::Ordinal) }).Count -eq 0) (Format-Result $r)
    }
    Test-Case 'O02' 'Grafana token not glsa_ (glc_ access-policy token, newline injection) -> 19 Grafana FAIL "not sent"; sentry-1 SKIP; curl never called' {
        foreach ($bad in @('glc_synthetic_fixture', "glsa_abc`nX-Injected: 1", 'glsa_')) {
            $d = New-Fixture (New-Routes)
            $r = Invoke-Harness $d @{ GRAFANA_VIEWER_TOKEN = $bad; SENTRY_READ_TOKEN = $null }
            Assert-Run 'O02' $r $d
            $tag = ($bad -replace "`n", '\n').Substring(0, 5)
            Assert "O02-1 [$tag]: exit 1, summary ""0 passed, 19 failed, 1 skipped""" ($r.code -eq 1 -and (Test-Same (Get-Summary $r) '0 passed, 19 failed, 1 skipped')) (Format-Result $r)
            foreach ($id in $grafanaIds) { Assert-IdExact "O02-$id [$tag] FAIL not sent" $r $id 'FAIL' @($badToken) }
            Assert "O02-2 [$tag]: curl never called" (@(Get-CurlCalls $d).Count -eq 0) "calls=$(@(Get-CurlCalls $d).Count)"
            Assert "O02-3 [$tag]: the bad token is not echoed" (-not (Has-Text $r.out $bad.Split("`n")[0]) -or (Test-Same $bad 'glsa_')) (Format-Result $r)
        }
    }
    Test-Case 'O03' 'GRAFANA_URL not https://<stack>.grafana.net/ (http, other host, no trailing slash, trailing newline) -> 19 Grafana FAIL "not sent"; curl never called' {
        foreach ($u in @('http://joshuatech.grafana.net/', 'https://grafana.example.com/', 'https://joshuatech.grafana.net', "https://joshuatech.grafana.net/`n")) {
            $d = New-Fixture (New-Routes)
            $r = Invoke-Harness $d @{ GRAFANA_URL = $u; SENTRY_READ_TOKEN = $null }
            Assert-Run 'O03' $r $d
            $tag = $u.Trim()
            foreach ($id in @('prom-1', 'rules-1', 'usage-2')) { Assert-IdExact "O03-$id [$tag] FAIL" $r $id 'FAIL' @($badUrl) }
            Assert "O03-1 [$tag]: 19 FAIL, curl never called" ((Test-Same (Get-Summary $r) '0 passed, 19 failed, 1 skipped') -and @(Get-CurlCalls $d).Count -eq 0) (Format-Result $r)
        }
    }
    Test-Case 'O04' 'happy path -> 20 PASS (exact details), obs lines, call sequence (29 calls), windows (Loki 15 min ns, Tempo 24 h), instant queries carry only query= (no client-clock time=), Grafana token only to Grafana, Sentry token only to sentry.io' {
        $d = New-Fixture (New-Routes)
        $before = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
        $r = Invoke-Harness $d
        $after = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
        Assert-Run 'O04' $r $d
        Assert 'O04-1: exit 0, summary "20 passed, 0 failed, 0 skipped"' ($r.code -eq 0 -and (Test-Same (Get-Summary $r) '20 passed, 0 failed, 0 skipped')) (Format-Result $r)
        foreach ($id in $allIds) { Assert-IdExact "O04-$id PASS exact" $r $id 'PASS' @((Want-Pass $id)) }
        Assert 'O04-2: obs pvc-1 records 0 kubelet volume series (DJ-T096-2)' (Test-SeqEqual (Get-Obs $r 'pvc-1') @($obsPvc0)) "got [$((Get-Obs $r 'pvc-1') -join ' || ')]"
        Assert 'O04-3: obs traces-prod records the jt-prod trace count (record only)' (Test-SeqEqual (Get-Obs $r 'traces-prod') @($obsProd0)) "got [$((Get-Obs $r 'traces-prod') -join ' || ')]"
        Assert 'O04-4: obs usage-names lists the usage metric names' (Test-SeqEqual (Get-Obs $r 'usage-names') @($obsNames)) "got [$((Get-Obs $r 'usage-names') -join ' || ')]"
        $keys = @(Get-Keys $d); $want = @(Expected-Keys)
        Assert "O04-5: exactly the $($want.Count) expected calls in order" (Test-SeqEqual $keys $want) "got [$($keys -join ' || ')]"
        $calls = @(Get-CurlCalls $d)
        $loki = @($calls | Where-Object { Test-Same $_['key'] (KLoki $lokiSel) })
        $okL = $false
        if ($loki.Count -eq 1) {
            $s = [decimal](Get-Param $loki[0] 'start'); $e = [decimal](Get-Param $loki[0] 'end')
            $okL = ($e - $s -eq [decimal]900000000000) -and ($e / 1000000000 -ge $before - 5) -and ($e / 1000000000 -le $after + 5) -and [regex]::IsMatch((Get-Param $loki[0] 'end'), '\A\d{19}\z')
        }
        Assert 'O04-6: Loki window = last 15 min in nanoseconds (end = now)' $okL "params=[$($loki | ForEach-Object { $_['params'] })]"
        $tempo = @($calls | Where-Object { Test-Same $_['key'] (KTempo $tempoQ) })
        $okT = $false
        if ($tempo.Count -eq 1) { $s = [decimal](Get-Param $tempo[0] 'start'); $e = [decimal](Get-Param $tempo[0] 'end'); $okT = ($e - $s -eq 86400) -and ($e -ge $before - 5) -and ($e -le $after + 5) }
        Assert 'O04-7: Tempo window = last 24 h in seconds' $okT "params=[$($tempo | ForEach-Object { $_['params'] })]"
        # r1 L5: instant 질의는 클라이언트 시계 time=을 싣지 않는다(서버 시각으로 평가 · 신선도는 서버가 돌려준 시료 시각으로 판정)
        $qCalls = @($calls | Where-Object { $_['key'].Contains('/api/v1/query?') })
        $badQ = @($qCalls | Where-Object { $p = [string]$_['params']; ($null -ne (Get-Param $_ 'time')) -or -not $p.StartsWith('query=', [StringComparison]::Ordinal) -or @($p.Split('&')).Count -ne 1 })
        Assert 'O04-8: every instant query (17 Prometheus + 4 usage) carries only query= (no client-clock time=)' ($qCalls.Count -eq 21 -and $badQ.Count -eq 0) "instant calls=$($qCalls.Count), with other params=$($badQ.Count) [$((@($badQ | Select-Object -First 2 | ForEach-Object { $_['params'] })) -join ' || ')]"
        $sentryCalls = @($calls | Where-Object { $_['key'].StartsWith($sHost, [StringComparison]::Ordinal) })
        Assert 'O04-9: one Sentry call to https://sentry.io/ (statsPeriod=24h) with the Sentry token' ($sentryCalls.Count -eq 1 -and (Test-Same $sentryCalls[0]['argv'][-1] "https://$sHost/api/0/projects/joshtech/joshtech-admin/events/")) "sentry calls=[$($sentryCalls | ForEach-Object { $_['argv'][-1] })]"
        # r3(DJ-T096-10): usage-names 질의는 grafanacloud_instance_*도 덮는다 — 가짜 curl이 받은 query= 글자 그대로 · 그 응답의 instance 이름이 기록 줄에 온다
        $un = @($calls | Where-Object { $_['key'].StartsWith((KUsage 'count by (__name__)'), [StringComparison]::Ordinal) })
        $unQ = if ($un.Count -eq 1) { Get-Param $un[0] 'query' } else { $null }
        Assert 'O04-10: [r3] one usage-names call whose query= is the widened grafanacloud_(instance|logs|traces)_ query; the instance name reaches the obs line' ($un.Count -eq 1 -and (Test-Same $unQ $qNames) -and (Has-Text ((Get-Obs $r 'usage-names') -join ' || ') $mActive)) "calls=$($un.Count) query=[$unQ] obs=[$((Get-Obs $r 'usage-names') -join ' || ')]"
    }
    Test-Case 'O05' 'red signature variant with usage series present (everything else empty, owner tasks unchecked) -> [gate] until T098 / T099 / T100 lines; usage-1/usage-2 judged normally (PASS); exit 1 -- the nothing-ingested variant (live round 1) is O19' {
        $d = New-Fixture (New-EmptyRoutes)
        $r = Invoke-Harness $d
        Assert-Run 'O05' $r $d
        Assert 'O05-1: exit 1, summary "2 passed, 18 failed, 0 skipped"' ($r.code -eq 1 -and (Test-Same (Get-Summary $r) '2 passed, 18 failed, 0 skipped')) (Format-Result $r)
        foreach ($id in $emptyIds) { $w = Want-Empty $id; Assert-IdExact "O05-$id [gate]" $r $id 'FAIL' @("[gate] until $($w[0]) ($($w[1]); $($w[0]) unchecked in tasks.md)") }
        Assert-IdExact 'O05-usage-1 PASS' $r 'usage-1' 'PASS' @((Want-Pass 'usage-1'))
        Assert-IdExact 'O05-usage-2 PASS' $r 'usage-2' 'PASS' @((Want-Pass 'usage-2'))
    }
    Test-Case 'O06' 'empty results with owner lines checked (T098 [X]) / duplicated (T099 x2) / missing (T100 0 lines) -> plain FAIL, never [gate]; usage-2 ingest series empty with T098 checked -> FAIL naming both causes (r2 L9 wiring)' {
        $rt = New-EmptyRoutes
        $rt[(KUsage $qLogs)] = Resp $EmptyVec
        $rt[(KUsage $qTraces)] = Resp $EmptyVec
        $d = New-Fixture $rt (New-Tasks '- [X] T098' "- [ ] T099`n- [x] T099" '')
        $r = Invoke-Harness $d
        Assert-Run 'O06' $r $d
        Assert-IdExact 'O06-usage-2: [L9] empty ingest series, T098 checked -> FAIL naming both metrics and both causes' $r 'usage-2' 'FAIL' @("T098 is checked in tasks.md but 0 series for $mLogs and $mTraces -- no log/trace ingestion yet, or the usage metric name differs (VD DJ-T096-4; see the obs usage-names line)")
        Assert-IdExact 'O06-usage-1: active series still judged (PASS)' $r 'usage-1' 'PASS' @((Want-Pass 'usage-1'))
        foreach ($id in $emptyIds) {
            $w = Want-Empty $id
            $want = switch -CaseSensitive ($w[0]) {
                'T098' { "T098 is checked in tasks.md but $($w[1])" }
                'T099' { "$($w[1]), and tasks.md has 2 task line(s) for T099 (expected exactly 1 line starting with '- [ ] T099 ', '- [X] T099 ' or '- [x] T099 ')" }
                'T100' { "$($w[1]), and tasks.md has 0 task line(s) for T100 (expected exactly 1 line starting with '- [ ] T100 ', '- [X] T100 ' or '- [x] T100 ')" }
            }
            Assert-IdExact "O06-$id plain FAIL" $r $id 'FAIL' @($want)
        }
        Assert 'O06-1: no [gate] line at all' (@(Get-Lines $r | Where-Object { Has-Text $_ '[gate]' }).Count -eq 0) (Format-Result $r)
        $d2 = New-Fixture (New-EmptyRoutes) $null
        $r2 = Invoke-Harness $d2
        Assert-IdExact 'O06-2: tasks.md missing -> FAIL, state unknown' $r2 'prom-8' 'FAIL' @('0 series for outbox_pending and outbox_dead_total, and the state of T098 is unknown: tasks.md is not a readable file: specs/003-platform-foundation/tasks.md')
    }
    Test-Case 'O07' 'boundaries and anomalies -> FAIL with the reason: allocatable 3, backup 26 h, join 2, CNPG plugin metric (in use) 26 h with in-core 0 (stale, no switch hint), 14 rules (missing/unexpected/duplicated), relative runbook_url, MetricsAbsent firing, 2 mute timings, 8000 series, 40 GB, Sentry without request_id' {
        $rt = New-Routes
        $rt[(KProm "count($selAlloc)")] = Resp (Cnt '3')
        $rt[(KProm $selBackup)] = Resp (Vec @((S "$($T0 - 3600)" (BackupLabels 'k3s')), (S "$($T0 - 93600)" (BackupLabels 'vault'))))
        $rt[(KProm $joinQ[1])] = Resp (Vec @((S '1' ([ordered]@{ instance = 'a' })), (S '2' ([ordered]@{ instance = 'b' }))))
        # T096 회차 2 보정 2026-12-23(DJ-T096-1): 쓰는 지표 = 플러그인 — 26.0 h(경계 = 낡음) · in-core 0 → 둘 다 신선하지 않다(바꿀 곳 안내 없음)
        $rt[(KProm $mBarman)] = Resp (Vec @(S "$($T0 - 93600)" ([ordered]@{ pod = 'pg-main-1' })))
        $rules = @(Good-Rules | Where-Object { -not (Test-Same $_.name 'UpgradeJobFailed') })
        $rules = @($rules | ForEach-Object { if (Test-Same $_.name 'MetricsAbsent') { Rule 'MetricsAbsent' 'firing' 'ok' $null @([ordered]@{ labels = [ordered]@{ alertname = 'MetricsAbsent'; absent_metric = 'vault_core_unsealed' }; state = 'Alerting' }, [ordered]@{ labels = [ordered]@{ alertname = 'MetricsAbsent'; absent_metric = 'argocd_app_info' }; state = 'Alerting' }) } elseif (Test-Same $_.name 'ArgoAppOutOfSync') { Rule 'ArgoAppOutOfSync' 'inactive' 'nodata' 'docs/runbooks/incident-response.md#argo-app-out-of-sync' } else { $_ } })
        $rules += @((Rule 'NodeMemoryHigh' 'pending' 'ok'), (Rule 'ExtraRule'))
        $rt[$KRules] = Resp (Groups @(RGroup 'jt-platform' $rules))
        $rt[$KMute] = Resp (Mutes @((Mute), (Mute 'other-window')))
        $rt[(KUsage $qActive)] = Resp (Cnt '8000')
        $rt[(KUsage $qLogs)] = Resp (Cnt '38000000000')
        $rt[(KUsage $qTraces)] = Resp (Cnt '2000000000')
        $rt[$KSentry] = Resp (Sentry @((Ev 'e1' @((Tag 'level' 'error'))), (Ev 'e2' @((Tag 'request_id' '')))))
        $d = New-Fixture $rt
        $r = Invoke-Harness $d
        Assert-Run 'O07' $r $d
        Assert-IdExact 'O07-prom-1: 3 series on 2 nodes != 2' $r 'prom-1' 'FAIL' @('kube_node_status_allocatable{resource="memory"}: 3 series on 2 distinct node(s) (expected exactly 2 series on 2 distinct nodes -- one per node)')
        Assert-IdExact 'O07-prom-9: vault 26.0 h = stale' $r 'prom-9' 'FAIL' @("${selBackup}: ${lblBackup}=vault 1 series, oldest 26.0 h (expected < 26 h)")
        Assert-IdExact 'O07-prom-10: join check 2 has 2 series' $r 'prom-10' 'FAIL' @('node_uname_info join: check 2 (nodename="joshtech-api") 2 series (expected exactly 1)')
        Assert-IdExact 'O07-prom-11: plugin metric (in use) 26.0 h, in-core 0 -> stale, no switch hint (DJ-T096-1 applied)' $r 'prom-11' 'FAIL' @("CnpgBackupStale uses ${mBarman}: 1 series, oldest 26.0 h; ${mCnpg}: 1 series, 1 with value 0 (no backup recorded) (recorded -- VD-T098-l) -- the in-use metric must have >= 1 series, every value > 0 and < 26 h old")
        Assert-IdExact 'O07-rules-1: 14 rules, missing/unexpected/duplicated' $r 'rules-1' 'FAIL' @('rule group jt-platform: 14 rule(s) -- missing [UpgradeJobFailed]; unexpected [ExtraRule]; duplicated [NodeMemoryHigh]')
        Assert-IdExact 'O07-rules-2: relative runbook_url (T096 text form) is not the T099 absolute form' $r 'rules-2' 'FAIL' @("runbook_url must be $prefix<kebab(name)>: ArgoAppOutOfSync 'docs/runbooks/incident-response.md#argo-app-out-of-sync'; UpgradeJobFailed rule missing")
        Assert-IdExact 'O07-rules-3: MetricsAbsent firing (absent_metric named), pending duplicate' $r 'rules-3' 'FAIL' @('not Normal: NodeMemoryHigh state pending; MetricsAbsent state firing (absent_metric: argocd_app_info, vault_core_unsealed); UpgradeJobFailed rule missing')
        Assert-IdExact 'O07-mute-1: 2 mute timings, the extra one named (r1 L2)' $r 'mute-1' 'FAIL' @('2 mute timing(s), 1 named k3s-upgrade-window (expected exactly 1: k3s-upgrade-window); other timing(s): [other-window]')
        Assert-IdExact 'O07-usage-1: 8000 = limit' $r 'usage-1' 'FAIL' @('sum(grafanacloud_instance_active_series) = 8000 >= 8000')
        Assert-IdExact 'O07-usage-2: 40 GB = limit' $r 'usage-2' 'FAIL' @("30-day ingest: logs 38.00 GB + traces 2.00 GB = 40.00 GB >= 40 GB (avg bytes/s x 30 d: $mLogs + $mTraces)")
        Assert-IdExact 'O07-sentry-1: events but no non-empty request_id tag' $r 'sentry-1' 'FAIL' @('joshtech/joshtech-admin: 2 event(s) in the last 24 h, none with a request_id tag')
        Assert-IdExact 'O07-prom-8 still PASS' $r 'prom-8' 'PASS' @((Want-Pass 'prom-8'))
        Assert 'O07-1: exit 1' ($r.code -eq 1) (Format-Result $r)
    }
    Test-Case 'O08' 'HTTP 401 (body echoes the token) on settings, /api/datasources (fallback) and rules; 403 on Sentry -> [env] FAIL per dependent id naming both lookups, the masked body and the override hint; nothing else called' {
        $rt = New-Routes
        $echo = "{`"message`":`"invalid API key`",`"token`":`"$grafanaToken`"}"
        foreach ($k in @($KDs, $KRules, $KSettings)) { $rt[$k] = Resp $echo '401' }
        $rt[$KSentry] = Resp "{`"detail`":`"You do not have permission`",`"auth`":`"Bearer $sentryToken`"}" '403'
        $d = New-Fixture $rt
        $r = Invoke-Harness $d
        Assert-Run 'O08' $r $d
        $b401 = '{"message":"invalid API key","token":"<token>"}'
        $both401 = "[env] HTTP 401 from GET /api/frontend/settings: $b401; [env] HTTP 401 from GET /api/datasources: $b401$dsHint"
        foreach ($id in @('prom-1', 'prom-5', 'prom-8', 'prom-11', 'logs-1', 'traces-1', 'usage-1', 'usage-2')) { Assert-IdExact "O08-$id [env] settings + datasources 401" $r $id 'FAIL' @($both401) }
        foreach ($id in @('rules-1', 'rules-2', 'rules-3')) { Assert-IdExact "O08-$id [env] rules 401" $r $id 'FAIL' @("[env] HTTP 401 from GET /api/prometheus/grafana/api/v1/rules: $b401") }
        Assert-IdExact 'O08-mute-1 [env] settings 401' $r 'mute-1' 'FAIL' @("[env] HTTP 401 from GET /api/frontend/settings: $b401$nsHint")
        Assert-IdExact 'O08-sentry-1 [env] 403 (masked)' $r 'sentry-1' 'FAIL' @('[env] HTTP 403 from GET /api/0/projects/joshtech/joshtech-admin/events/: {"detail":"You do not have permission","auth":"Bearer <token>"}')
        Assert 'O08-1: obs lines say not recorded' ((Test-SeqEqual (Get-Obs $r 'pvc-1') @("not recorded -- $both401"))) "pvc=[$((Get-Obs $r 'pvc-1') -join ' || ')]"
        Assert 'O08-2: calls = version, settings (once), datasources (fallback), rules, Sentry (no proxy query without a uid)' (Test-SeqEqual (Get-Keys $d) @('version', $KSettings, $KDs, $KRules, $KSentry)) "got [$((Get-Keys $d) -join ' || ')]"
        Assert 'O08-3: summary "0 passed, 20 failed, 0 skipped", exit 1' ($r.code -eq 1 -and (Test-Same (Get-Summary $r) '0 passed, 20 failed, 0 skipped')) (Format-Result $r)
    }
    Test-Case 'O09' 'data source uid / namespace overrides skip the lookups (403 on /api/datasources would not matter); proxy and key-log variables are withheld with a note; datasource missing by name -> [env]' {
        $rt = New-Routes
        $rt[$KDs] = Resp '{"message":"Permission denied"}' '403'
        $rt[$KSettings] = Resp '{"message":"no"}' '500'
        $d = New-Fixture $rt
        $r = Invoke-Harness $d @{ GRAFANA_PROM_UID = 'uid-prom'; GRAFANA_LOGS_UID = 'uid-logs'; GRAFANA_TRACES_UID = 'uid-traces'; GRAFANA_USAGE_UID = 'uid-usage'; GRAFANA_NAMESPACE = 'stacks-123456'; HTTPS_PROXY = 'http://192.0.2.10:3128'; SSLKEYLOGFILE = (Join-Path $d 'keys.log') }
        Assert-Run 'O09' $r $d
        Assert 'O09-1: 20 PASS' ($r.code -eq 0 -and (Test-Same (Get-Summary $r) '20 passed, 0 failed, 0 skipped')) (Format-Result $r)
        $keys = @(Get-Keys $d)
        Assert 'O09-2: /api/datasources and /api/frontend/settings never called (28 calls)' (-not (In-Set $keys $KDs) -and -not (In-Set $keys $KSettings) -and $keys.Count -eq 28) "got $($keys.Count) [$($keys -join ' || ')]"
        Assert 'O09-3: note line names the withheld variables (names only)' (In-Set @(Get-Lines $r) 'note: not passing HTTPS_PROXY, SSLKEYLOGFILE to curl (proxy / TLS trust / key-log variables would reroute or expose the token)') (Format-Result $r)
        Assert 'O09-4: the proxy address is not echoed' (-not (Has-Text $r.out '192.0.2.10')) (Format-Result $r)
        # settings에 datasources 맵이 없으면 /api/datasources로 넘어가고(fallback), 실패 문구는 두 출처를 모두 적는다(r1 M2)
        $rt2 = New-Routes
        $rt2[$KSettings] = Resp (Settings 'stacks-123456' $false)
        $rt2[$KDs] = Resp (Json @([ordered]@{ uid = 'uid-prom'; name = 'grafanacloud-joshuatech-prom' }, [ordered]@{ uid = 'uid-x'; name = 'grafanacloud-joshuatech-prom' }, [ordered]@{ uid = 'bad/uid'; name = 'grafanacloud-joshuatech-logs' }, [ordered]@{ uid = 'uid-traces'; name = 'grafanacloud-joshuatech-traces' }))
        $d2 = New-Fixture $rt2
        $r2 = Invoke-Harness $d2 @{ SENTRY_READ_TOKEN = $null }
        Assert-Run 'O09b' $r2 $d2
        $noMap = '[env] GET /api/frontend/settings has no datasources map; '
        Assert-IdExact 'O09-5: two data sources with the prom name -> [env] (both lookups named)' $r2 'prom-1' 'FAIL' @("$noMap[env] 2 data sources named grafanacloud-joshuatech-prom in GET /api/datasources (expected exactly 1)$dsHint")
        Assert-IdExact 'O09-6: unusable uid -> [env]' $r2 'logs-1' 'FAIL' @("$noMap[env] data source grafanacloud-joshuatech-logs has an unusable uid (expected [A-Za-z0-9_-]{1,64})$dsHint")
        Assert-IdExact 'O09-7: usage data source absent -> [env]' $r2 'usage-1' 'FAIL' @("$noMap[env] data source grafanacloud-usage not found in GET /api/datasources (4 data sources)$dsHint")
        Assert-IdExact 'O09-8: traces resolved by the fallback -> PASS' $r2 'traces-1' 'PASS' @((Want-Pass 'traces-1'))
        $k2 = @(Get-Keys $d2)
        Assert 'O09-9: settings first, then /api/datasources once (fallback)' ($k2.Count -ge 3 -and (Test-Same $k2[1] $KSettings) -and (Test-Same $k2[2] $KDs) -and @($k2 | Where-Object { Test-Same $_ $KDs }).Count -eq 1 -and @($k2 | Where-Object { Test-Same $_ $KSettings }).Count -eq 1) "got [$($k2 -join ' || ')]"
    }
    Test-Case 'O10' 'Sentry token only -> 19 Grafana SKIP, Grafana never called; sentry-1 PASS with the Sentry token on sentry.io; regional SENTRY_API_URL honoured' {
        $rt = New-Routes
        $rt["de.$sHost/api/0/projects/joshtech/joshtech-admin/events/?statsPeriod=24h"] = $rt[$KSentry]
        $d = New-Fixture $rt
        $r = Invoke-Harness $d @{ GRAFANA_VIEWER_TOKEN = $null }
        Assert-Run 'O10' $r $d
        Assert 'O10-1: summary "1 passed, 0 failed, 19 skipped", exit 0' ($r.code -eq 0 -and (Test-Same (Get-Summary $r) '1 passed, 0 failed, 19 skipped')) (Format-Result $r)
        Assert-IdExact 'O10-2: sentry-1 PASS' $r 'sentry-1' 'PASS' @((Want-Pass 'sentry-1'))
        Assert 'O10-3: calls = version + Sentry only' (Test-SeqEqual (Get-Keys $d) @('version', $KSentry)) "got [$((Get-Keys $d) -join ' || ')]"
        $d2 = New-Fixture $rt
        $r2 = Invoke-Harness $d2 @{ GRAFANA_VIEWER_TOKEN = $null; SENTRY_API_URL = 'https://de.sentry.io/' }
        Assert-Run 'O10b' $r2 $d2
        Assert 'O10-4: regional URL used' ((Test-SeqEqual (Get-Keys $d2) @('version', "de.$sHost/api/0/projects/joshtech/joshtech-admin/events/?statsPeriod=24h")) -and (Get-IdResult $r2 'sentry-1').status -eq 'PASS') "got [$((Get-Keys $d2) -join ' || ')] $(Format-Result $r2)"
        $d3 = New-Fixture $rt
        $r3 = Invoke-Harness $d3 @{ GRAFANA_VIEWER_TOKEN = $null; SENTRY_API_URL = 'https://sentry.example.com/' }
        Assert-IdExact 'O10-5: non-sentry.io URL refused, not sent' $r3 'sentry-1' 'FAIL' @('SENTRY_API_URL is not https://sentry.io/ or a regional https://<xx>.sentry.io/ -- not sent')
        Assert 'O10-6: nothing sent' (@(Get-CurlCalls $d3).Count -eq 0) "calls=$(@(Get-CurlCalls $d3).Count)"
    }
    Test-Case 'O11' 'curl not on PATH -> 20 FAIL [env]; curl 7.50.0 -> 20 FAIL [env], only the version call' {
        $d = New-Fixture (New-Routes) (New-Tasks) $false
        $r = Invoke-Harness $d @{} $false
        Assert-Run 'O11' $r $d
        foreach ($id in @('prom-1', 'rules-1', 'sentry-1')) { Assert-IdExact "O11-$id [env]" $r $id 'FAIL' @('[env] curl not found on PATH') }
        Assert 'O11-1: 20 FAIL' (Test-Same (Get-Summary $r) '0 passed, 20 failed, 0 skipped') (Format-Result $r)
        $d2 = New-Fixture (New-Routes) (New-Tasks) $true "curl 7.50.0 (x86_64-pc-win32) libcurl/7.50.0`n"
        $r2 = Invoke-Harness $d2
        Assert-Run 'O11b' $r2 $d2
        foreach ($id in @('prom-1', 'mute-1', 'sentry-1')) { Assert-IdExact "O11-$id old curl" $r2 $id 'FAIL' @('[env] curl 7.50.0 is older than 7.55.0 (-H @- reads the token header from stdin)') }
        Assert 'O11-2: only the version call' (Test-SeqEqual (Get-Keys $d2) @('version')) "got [$((Get-Keys $d2) -join ' || ')]"
    }
    Test-Case 'O12' 'alert-rules.json drives the derived selectors: MetricsAbsent with 5 absent() -> prom-2..7 FAIL (not derived); CnpgBackupStale on the in-core metric (the pre-fix form) with in-core 0 and the plugin metric 10.2 h old -> prom-11 = the live round 2 line verbatim (switch hint); unreadable file -> FAIL' {
        $doc = [IO.File]::ReadAllText((Join-Path $repo 'infra/grafana/alert-rules.json'), $utf8) | ConvertFrom-Json -Depth 20
        foreach ($x in $doc.rules) {
            if (Test-Same $x.name 'MetricsAbsent') { $x.expr = ($x.expr -replace ' or label_replace\(absent\(argocd_app_info\), "absent_metric", "argocd_app_info", "", ""\)\z', '') }
            # T096 회차 2 보정 2026-12-23: 실물 식은 플러그인 지표다 — 고치기 전 꼴(in-core)로 되돌린 변형이 회차 2 줄을 낸다
            if (Test-Same $x.name 'CnpgBackupStale') { $x.expr = "time() - $mCnpg > 26*3600" }
        }
        $rt = New-Routes
        $rt[(KProm $mCnpg)] = Resp (Vec @(S '0' ([ordered]@{ pod = 'pg-main-1' })))
        $rt[(KProm $mBarman)] = Resp (Vec @(S "$($T0 - 36720)" ([ordered]@{ pod = 'pg-main-1' })))
        $d = New-Fixture $rt (New-Tasks) $true "curl 8.10.1 (Windows)`n" (ConvertTo-Json -InputObject $doc -Depth 20)
        $r = Invoke-Harness $d @{ SENTRY_READ_TOKEN = $null }
        Assert-Run 'O12' $r $d
        $derive = 'cannot derive the MetricsAbsent absent() inputs from infra/grafana/alert-rules.json: MetricsAbsent has 5 absent() selector(s) (expected exactly 6)'
        foreach ($i in 2..7) { Assert-IdExact "O12-prom-$i not derived" $r "prom-$i" 'FAIL' @($derive) }
        Assert-IdExact 'O12-prom-11: pre-fix form (in-core) -> the live round 2 line verbatim (switch hint, DJ-T096-1)' $r 'prom-11' 'FAIL' @($liveRound2Prom11)
        Assert 'O12-1: no count() call for a MetricsAbsent input' (@(Get-Keys $d | Where-Object { Has-Text $_ 'count(vault_core_unsealed)' }).Count -eq 0) "got [$((Get-Keys $d) -join ' || ')]"
        $d2 = New-Fixture (New-Routes) (New-Tasks) $true "curl 8.10.1 (Windows)`n" '{ not json'
        $r2 = Invoke-Harness $d2 @{ SENTRY_READ_TOKEN = $null }
        Assert-Id 'O12-2: unreadable alert-rules.json -> prom-2 FAIL' $r2 'prom-2' 'FAIL' @('cannot derive the MetricsAbsent absent() inputs from infra/grafana/alert-rules.json: ')
        Assert-Id 'O12-3: unreadable alert-rules.json -> prom-11 FAIL' $r2 'prom-11' 'FAIL' @('cannot read the CnpgBackupStale metric from infra/grafana/alert-rules.json: ')
        Assert-IdExact 'O12-4: other ids unaffected (prom-1 PASS)' $r2 'prom-1' 'PASS' @((Want-Pass 'prom-1'))
        # 빈 파일: ConvertFrom-Json은 오류 없이 $null을 낸다 — 「규칙 0개」가 아니라 「파일이 비었다」로 드러나야 한다
        $d3 = New-Fixture (New-Routes) (New-Tasks) $true "curl 8.10.1 (Windows)`n" ''
        $r3 = Invoke-Harness $d3 @{ SENTRY_READ_TOKEN = $null }
        Assert-IdExact 'O12-5: empty alert-rules.json -> prom-2 FAIL naming the empty file' $r3 'prom-2' 'FAIL' @('cannot derive the MetricsAbsent absent() inputs from infra/grafana/alert-rules.json: infra/grafana/alert-rules.json is empty')
        Assert-IdExact 'O12-6: empty alert-rules.json -> prom-11 FAIL naming the empty file' $r3 'prom-11' 'FAIL' @('cannot read the CnpgBackupStale metric from infra/grafana/alert-rules.json: infra/grafana/alert-rules.json is empty')
    }
    Test-Case 'O13' 'API shape guards (r1 L1 · B6): paginated rules response (data.groupNextToken) -> rules-1..3 [env] naming pagination; timeintervals response without items -> mute-1 [env], never [gate]' {
        $rt = New-Routes
        $rt[$KRules] = Resp (Groups @(RGroup 'jt-platform' (Good-Rules)) 'page-2-token')
        $rt[$KMute] = Resp '{"kind":"TimeIntervalList","apiVersion":"notifications.alerting.grafana.app/v1beta1","metadata":{}}'
        $d = New-Fixture $rt
        $r = Invoke-Harness $d @{ SENTRY_READ_TOKEN = $null }
        Assert-Run 'O13' $r $d
        foreach ($id in @('rules-1', 'rules-2', 'rules-3')) { Assert-IdExact "O13-$id [L1] paginated -> [env]" $r $id 'FAIL' @('[env] Grafana rules API response is paginated (data.groupNextToken is set) -- this check reads one page only (pagination not supported)') }
        Assert-IdExact 'O13-mute-1 [B6] no items -> [env] (a [gate] here would forge the red evidence)' $r 'mute-1' 'FAIL' @('[env] timeintervals response has no items')
        Assert-IdExact 'O13-1: unrelated ids unaffected (prom-1 PASS)' $r 'prom-1' 'PASS' @((Want-Pass 'prom-1'))
    }
    Test-Case 'O14' 'datasource discovery (r1 M2): /api/datasources 403 (Viewer without datasources:read) but GET /api/frontend/settings carries .datasources -> the red signature still reaches the normal [gate] lines; /api/datasources never called' {
        $rt = New-EmptyRoutes
        $rt[$KDs] = Resp '{"accessErrorId":"ACE0001","message":"You''ll need additional permissions to perform this action. Permissions needed: datasources:read"}' '403'
        $d = New-Fixture $rt
        $r = Invoke-Harness $d
        Assert-Run 'O14' $r $d
        Assert 'O14-1: exit 1, summary "2 passed, 18 failed, 0 skipped"' ($r.code -eq 1 -and (Test-Same (Get-Summary $r) '2 passed, 18 failed, 0 skipped')) (Format-Result $r)
        foreach ($id in $emptyIds) { $w = Want-Empty $id; Assert-IdExact "O14-$id [gate] (not [env])" $r $id 'FAIL' @("[gate] until $($w[0]) ($($w[1]); $($w[0]) unchecked in tasks.md)") }
        $keys = @(Get-Keys $d)
        Assert 'O14-2: settings called once, /api/datasources never' (@($keys | Where-Object { Test-Same $_ $KSettings }).Count -eq 1 -and -not (In-Set $keys $KDs)) "got [$($keys -join ' || ')]"
    }
    Test-Case 'O15' 'namespace validation (r1 B7): settings namespace with a path segment / GRAFANA_NAMESPACE with a path segment -> mute-1 [env] / not sent; timeintervals never called with it' {
        $rt = New-Routes
        $rt[$KSettings] = Resp (Settings 'stacks-123456/../evil')
        $d = New-Fixture $rt
        $r = Invoke-Harness $d @{ SENTRY_READ_TOKEN = $null }
        Assert-Run 'O15' $r $d
        Assert-IdExact 'O15-1: settings namespace not usable -> mute-1 [env]' $r 'mute-1' 'FAIL' @("[env] GET /api/frontend/settings has no usable namespace$nsHint")
        Assert 'O15-2: no timeintervals call' (@(Get-Keys $d | Where-Object { Has-Text $_ '/timeintervals' }).Count -eq 0) "got [$((Get-Keys $d) -join ' || ')]"
        Assert-IdExact 'O15-3: data sources still resolved from the same settings (prom-1 PASS)' $r 'prom-1' 'PASS' @((Want-Pass 'prom-1'))
        $d2 = New-Fixture (New-Routes)
        $r2 = Invoke-Harness $d2 @{ SENTRY_READ_TOKEN = $null; GRAFANA_NAMESPACE = 'stacks-1/../x' }
        Assert-Run 'O15b' $r2 $d2
        Assert-IdExact 'O15-4: GRAFANA_NAMESPACE not usable -> mute-1 FAIL, not sent' $r2 'mute-1' 'FAIL' @('GRAFANA_NAMESPACE is not a Grafana API namespace (default, stacks-<n> or org-<n>) -- not sent')
        Assert 'O15-5: no timeintervals call' (@(Get-Keys $d2 | Where-Object { Has-Text $_ '/timeintervals' }).Count -eq 0) "got [$((Get-Keys $d2) -join ' || ')]"
    }
    # O16–O18: 재리뷰(리뷰 2 · rr1)가 덧붙인 M2 부분 경로 케이스 O97–O99를 옮겨 왔다(evidence/rr1/extra-cases.ps1.txt — 번호만 바꿈)
    Test-Case 'O16' 'M2 (rr1 O97): settings 200 but not JSON -> data sources from /api/datasources; mute-1 [env] naming settings' {
        $rt = New-Routes
        $rt[$KSettings] = Resp '<html>login</html>'
        $d = New-Fixture $rt
        $r = Invoke-Harness $d @{ SENTRY_READ_TOKEN = $null }
        Assert-Run 'O16' $r $d
        Assert-IdExact 'O16-1: prom-1 PASS via fallback' $r 'prom-1' 'PASS' @((Want-Pass 'prom-1'))
        Assert-Id 'O16-2: mute-1 [env] settings not JSON' $r 'mute-1' 'FAIL' @('[env] response from GET /api/frontend/settings is not JSON: ', $nsHint)
        $k = @(Get-Keys $d)
        Assert 'O16-3: settings once, datasources once' (@($k | Where-Object { Test-Same $_ $KSettings }).Count -eq 1 -and @($k | Where-Object { Test-Same $_ $KDs }).Count -eq 1) "got [$($k -join ' || ')]"
        Assert 'O16-4: summary 18 passed 1 failed 1 skipped' (Test-Same (Get-Summary $r) '18 passed, 1 failed, 1 skipped') (Format-Result $r)
    }
    Test-Case 'O17' 'M2 partial (rr1 O98): settings lacks grafanacloud-usage, /api/datasources 403 -> usage-1/2 [env] naming both lookups; the rest PASS from settings' {
        $rt = New-Routes
        $rt[$KSettings] = Resp '{"namespace":"stacks-123456","datasources":{"grafanacloud-joshuatech-prom":{"type":"prometheus","name":"grafanacloud-joshuatech-prom","uid":"uid-prom"},"grafanacloud-joshuatech-logs":{"type":"loki","name":"grafanacloud-joshuatech-logs","uid":"uid-logs"},"grafanacloud-joshuatech-traces":{"type":"tempo","name":"grafanacloud-joshuatech-traces","uid":"uid-traces"}}}'
        $rt[$KDs] = Resp '{"message":"Permissions needed: datasources:read"}' '403'
        $d = New-Fixture $rt
        $r = Invoke-Harness $d @{ SENTRY_READ_TOKEN = $null }
        Assert-Run 'O17' $r $d
        $want = "[env] data source grafanacloud-usage not in GET /api/frontend/settings; [env] HTTP 403 from GET /api/datasources: {`"message`":`"Permissions needed: datasources:read`"}$dsHint"
        Assert-IdExact 'O17-1: usage-1 [env] both' $r 'usage-1' 'FAIL' @($want)
        Assert-IdExact 'O17-2: usage-2 [env] both' $r 'usage-2' 'FAIL' @($want)
        Assert 'O17-3: obs usage-names not recorded' (Test-SeqEqual (Get-Obs $r 'usage-names') @("not recorded -- $want")) "got [$((Get-Obs $r 'usage-names') -join ' || ')]"
        foreach ($id in @('prom-1', 'logs-1', 'traces-1', 'rules-1', 'mute-1')) { Assert-IdExact "O17-$id PASS" $r $id 'PASS' @((Want-Pass $id)) }
        Assert 'O17-4: summary 17 passed 2 failed 1 skipped' (Test-Same (Get-Summary $r) '17 passed, 2 failed, 1 skipped') (Format-Result $r)
    }
    Test-Case 'O18' 'M2 partial (rr1 O99): settings lacks grafanacloud-usage, /api/datasources 200 with another prom uid -> usage from the fallback, prom keeps the settings uid; all PASS' {
        $rt = New-Routes
        $rt[$KSettings] = Resp '{"namespace":"stacks-123456","datasources":{"grafanacloud-joshuatech-prom":{"type":"prometheus","name":"grafanacloud-joshuatech-prom","uid":"uid-prom"},"grafanacloud-joshuatech-logs":{"type":"loki","name":"grafanacloud-joshuatech-logs","uid":"uid-logs"},"grafanacloud-joshuatech-traces":{"type":"tempo","name":"grafanacloud-joshuatech-traces","uid":"uid-traces"}}}'
        $rt[$KDs] = Resp (Json @([ordered]@{ uid = 'uid-prom-other'; name = 'grafanacloud-joshuatech-prom' }, [ordered]@{ uid = 'uid-usage'; name = 'grafanacloud-usage' }))
        $d = New-Fixture $rt
        $r = Invoke-Harness $d
        Assert-Run 'O18' $r $d
        Assert 'O18-1: 20 PASS' ($r.code -eq 0 -and (Test-Same (Get-Summary $r) '20 passed, 0 failed, 0 skipped')) (Format-Result $r)
        $k = @(Get-Keys $d)
        Assert 'O18-2: no proxy call with uid-prom-other; datasources once' (@($k | Where-Object { Has-Text $_ 'uid-prom-other' }).Count -eq 0 -and @($k | Where-Object { Test-Same $_ $KDs }).Count -eq 1) "got [$($k -join ' || ')]"
    }
    # O19–O20: r3(2026-12-16 라이브 회차 1 · DJ-T096-10) — 수집 전 사용량 데이터 소스는 활성 시리즈를 0이 아니라 아예 내지 않는다
    Test-Case 'O19' 'live round 1 replay (2026-12-16, r3 DJ-T096-10): nothing ingested anywhere (the usage data source returns no active-series and no ingest series -- absent, not 0), owners T098/T099/T100 unchecked, Sentry token set -> the recorded output line for line except usage-1 = [gate] until T098 naming both causes and prom-5/prom-9 naming the round-2 inputs (plugin metric, exported_component); end line "0 passed, 20 failed, 0 skipped"; exit 1; the widened usage-names query is the one sent' {
        $st = @($liveRound1Recorded | ForEach-Object { $mm = [regex]::Match($_, '\A(PASS|FAIL|SKIP) (?<id>[a-z0-9-]+): '); if ($mm.Success) { $mm.Groups['id'].Value } })
        $ob = @($liveRound1Recorded | Where-Object { $_.StartsWith('obs ', [StringComparison]::Ordinal) })
        # T096 회차 2 보정 2026-12-23: 바꾸는 옛 줄 셋(usage-1 · prom-5 · prom-9)이 기록에 정확히 한 번씩 있고, 기대 줄과 기록이 그 세 줄에서만 다르다
        $swapOnce = @($liveRound1Swaps | Where-Object { $old = $_[0]; @($liveRound1Recorded | Where-Object { Test-Same $_ $old }).Count -ne 1 })
        $wantDiff = @(Get-LineDiffs $liveRound1Recorded $liveRound1Want)
        Assert 'O19-0: fixture = the recorded transcript (25 lines: 20 status lines in id order, 3 obs lines, a blank line, the end line; the old usage-1, prom-5 and prom-9 lines occur exactly once each and are the only lines the expectation changes)' ((Test-SeqEqual $st $allIds) -and $ob.Count -eq 3 -and $liveRound1Recorded.Count -eq 25 -and $swapOnce.Count -eq 0 -and $wantDiff.Count -eq 3 -and (Test-Same $liveRound1Recorded[23] '') -and (Test-Same $liveRound1Recorded[24] '0 passed, 20 failed, 0 skipped')) "ids=[$($st -join ',')] obs=$($ob.Count) lines=$($liveRound1Recorded.Count) swaps-not-once=$($swapOnce.Count) want-diff=$($wantDiff.Count)"
        $d = New-Fixture (New-LiveRound1Routes)
        $r = Invoke-Harness $d
        Assert-Run 'O19' $r $d
        Assert 'O19-1: exit 1, end line "0 passed, 20 failed, 0 skipped"' ($r.code -eq 1 -and (Test-Same (Get-Summary $r) '0 passed, 20 failed, 0 skipped')) (Format-Result $r)
        Assert-IdExact 'O19-usage-1: [r3] no active-series series, T098 unchecked -> [gate] until T098 naming both causes (DJ-T096-10)' $r 'usage-1' 'FAIL' @($liveUsage1Gate)
        foreach ($l in $liveRound1Want) {
            $m = [regex]::Match($l, '\A(?<s>PASS|FAIL|SKIP) (?<id>[a-z0-9-]+): (?<d>.*)\z')
            if ($m.Success -and -not (Test-Same $m.Groups['id'].Value 'usage-1')) { Assert-IdExact "O19-$($m.Groups['id'].Value) = the live line" $r $m.Groups['id'].Value $m.Groups['s'].Value @($m.Groups['d'].Value) }
            $o = [regex]::Match($l, '\Aobs (?<id>[a-z0-9-]+): (?<t>.*)\z')
            if ($o.Success) { Assert "O19-obs-$($o.Groups['id'].Value) = the live line" (Test-SeqEqual (Get-Obs $r $o.Groups['id'].Value) @($o.Groups['t'].Value)) "got [$((Get-Obs $r $o.Groups['id'].Value) -join ' || ')]" }
        }
        $diffs = @(Get-LineDiffs (Get-Lines $r) $liveRound1Want)
        Assert 'O19-2: the whole output = the recorded transcript with only the usage-1, prom-5 and prom-9 lines replaced (line for line -- nothing added, dropped or reordered)' ($diffs.Count -eq 0) "$($diffs.Count) line(s) differ: $((@($diffs | Select-Object -First 5)) -join ' || ')"
        $keys = @(Get-Keys $d); $want = @(Expected-Keys)
        Assert "O19-3: the $($want.Count) expected calls in order -- the usage-names call is the widened grafanacloud_(instance|logs|traces)_ query" (Test-SeqEqual $keys $want) "got [$($keys -join ' || ')]"
        Assert 'O19-4: stderr is empty (the live transcript is the console -- stdout and stderr together)' ([string]::IsNullOrEmpty($r.err)) (Format-Result $r)
    }
    Test-Case 'O20' 'T098 ticked but still nothing ingested (r3 DJ-T096-10): active-series series absent with T098 checked -> plain FAIL "T098 is checked in tasks.md but ..." naming both causes, never [gate]; usage-2 likewise; T099 lines keep [gate]; no Sentry token -> end line "0 passed, 19 failed, 1 skipped"' {
        # 호출을 7번으로 줄인다: prom · logs · traces uid는 꼴이 틀린 값(보내지 않는다 — 그 13줄은 이 케이스의 관심 밖) · 사용량 uid와 네임스페이스는 env로 준다
        $d = New-Fixture (New-LiveRound1Routes) (New-Tasks '- [X] T098')
        $r = Invoke-Harness $d @{ SENTRY_READ_TOKEN = $null; GRAFANA_PROM_UID = 'not/a-uid'; GRAFANA_LOGS_UID = 'not/a-uid'; GRAFANA_TRACES_UID = 'not/a-uid'; GRAFANA_USAGE_UID = 'uid-usage'; GRAFANA_NAMESPACE = 'stacks-123456' }
        Assert-Run 'O20' $r $d
        Assert-IdExact 'O20-usage-1: [r3] T098 checked, active series still absent -> plain FAIL naming both causes' $r 'usage-1' 'FAIL' @("T098 is checked in tasks.md but $liveUsage1What")
        Assert-IdExact 'O20-usage-2: T098 checked, ingest series still absent -> plain FAIL naming both causes (r2 L9)' $r 'usage-2' 'FAIL' @("T098 is checked in tasks.md but 0 series for $mLogs and $mTraces -- no log/trace ingestion yet, or the usage metric name differs (VD DJ-T096-4; see the obs usage-names line)")
        foreach ($id in @('rules-1', 'rules-2', 'rules-3', 'mute-1')) { $w = Want-Empty $id; Assert-IdExact "O20-$id [gate] until T099 (still unchecked)" $r $id 'FAIL' @("[gate] until $($w[0]) ($($w[1]); $($w[0]) unchecked in tasks.md)") }
        Assert-IdExact 'O20-prom-1: malformed uid -> not sent (out of scope here)' $r 'prom-1' 'FAIL' @('GRAFANA_PROM_UID is not a data source uid (expected [A-Za-z0-9_-]{1,64}) -- not sent')
        Assert-IdExact 'O20-sentry-1 SKIP' $r 'sentry-1' 'SKIP' @($skipSentry)
        Assert 'O20-1: no "[gate] until T098" line at all' (@(Get-Lines $r | Where-Object { Has-Text $_ '[gate] until T098' }).Count -eq 0) (Format-Result $r)
        Assert 'O20-2: obs usage-names = the live names (sorted)' (Test-SeqEqual (Get-Obs $r 'usage-names') @($liveObsNames)) "got [$((Get-Obs $r 'usage-names') -join ' || ')]"
        Assert 'O20-3: calls = version, rules, mute and the 4 usage queries (widened usage-names query; nothing for the malformed uids, no settings, no Sentry)' (Test-SeqEqual (Get-Keys $d) @('version', $KRules, $KMute, (KUsage $qActive), (KUsage $qLogs), (KUsage $qTraces), (KUsage $qNames))) "got [$((Get-Keys $d) -join ' || ')]"
        Assert 'O20-4: exit 1, end line "0 passed, 19 failed, 1 skipped"' ($r.code -eq 1 -and (Test-Same (Get-Summary $r) '0 passed, 19 failed, 1 skipped')) (Format-Result $r)
    }
    # O21: r3 리뷰(2026-12-16) — 넓힌 usage-names 질의는 grafanacloud_instance_* 이름을 ordinal 정렬 앞쪽에 둔다. 기록 줄을 600자에서 자르면
    #   뒤쪽 logs · traces 이름(DJ-T096-4 확정용 — 회차 2는 수집 뒤)이 사라지므로 이 줄만 4000자까지 싣는다(넘치면 '...'로 보이게 자른다).
    #   실행 두 번 · 각 호출 7번(O20과 같은 env — prom · logs · traces uid는 꼴이 틀린 값 · 사용량 uid와 네임스페이스는 env · Sentry 없음).
    Test-Case 'O21' 'obs usage-names carries long name lists (r3 review 2026-12-16): 16 grafanacloud_instance_* + 4 logs/traces names (over 600 chars) -> every name whole, the logs/traces names (sorted last) not cut; a 4001-char list -> exactly its first 4000 chars and a visible "..."' {
        $tail = ' (usage metrics visible to this token -- VD DJ-T096-4)'
        $lt = @($mLogs, $liveUsageNames[0], $mTraces, $liveUsageNames[1])   # logs · traces 이름 4개 — 계약의 수집량 지표 둘 + 라이브 회차 1에 보인 둘
        $synth = { param([int]$i) 'grafanacloud_instance_synthetic_usage_metric_{0:D3}' -f $i }   # 합성 이름(실제 Grafana Cloud 지표 이름이 아니다 · 48자)
        $envO21 = @{ SENTRY_READ_TOKEN = $null; GRAFANA_PROM_UID = 'not/a-uid'; GRAFANA_LOGS_UID = 'not/a-uid'; GRAFANA_TRACES_UID = 'not/a-uid'; GRAFANA_USAGE_UID = 'uid-usage'; GRAFANA_NAMESPACE = 'stacks-123456' }
        function Names-Line([string[]]$names) { return ((@(Get-OrdinalSorted $names)) -join ', ') + $tail }
        function Names-Routes([string[]]$names) { $rt = New-Routes; $rt[(KUsage $qNames)] = Resp (Vec @($names | ForEach-Object { S '1' ([ordered]@{ __name__ = $_ }) })); return $rt }
        function Distinct-Count([string[]]$names) { return [Collections.Generic.HashSet[string]]::new([string[]]@($names), [StringComparer]::Ordinal).Count }
        $wholeRx = { param([string]$line, [string]$n) [regex]::IsMatch($line, '(?:\A|, )' + [regex]::Escape($n) + '(?:, | \()') }
        # (가) 리뷰 재현 꼴: instance 16개(활성 시리즈 + 합성 15) + logs · traces 4개. 응답 순서는 정렬과 다르게(logs · traces 먼저 · instance 거꾸로)
        $inst = @($mActive) + @(1..15 | ForEach-Object { & $synth $_ })
        $namesA = @($lt) + @($inst[($inst.Count - 1)..0])
        $wantA = Names-Line $namesA
        $cut600 = $wantA.Substring(0, [Math]::Min(600, $wantA.Length))
        $lostAt600 = @($lt | Where-Object { -not (& $wholeRx $cut600 $_) })
        Assert 'O21-0: fixture -- 16 instance + 4 logs/traces names, all distinct; the line is over 600 chars and a 600-char cut would lose all 4 logs/traces names' ($inst.Count -eq 16 -and (Distinct-Count $namesA) -eq 20 -and $wantA.Length -gt 600 -and $lostAt600.Count -eq 4) "instance=$($inst.Count) distinct=$(Distinct-Count $namesA) len=$($wantA.Length) lost-at-600=$($lostAt600.Count)"
        $d = New-Fixture (Names-Routes $namesA)
        $r = Invoke-Harness $d $envO21
        Assert-Run 'O21a' $r $d
        $got = @(Get-Obs $r 'usage-names')
        Assert 'O21-1: exactly one obs usage-names line = every name sorted and whole, then the tail (no cut)' ($got.Count -eq 1 -and (Test-Same $got[0] $wantA)) "lines=$($got.Count) len=[$((@($got | ForEach-Object { $_.Length })) -join ',')] (want $($wantA.Length)) endsWithDots=[$((@($got | ForEach-Object { $_.EndsWith('...', [StringComparison]::Ordinal) })) -join ',')]"
        $miss = @($lt | Where-Object { $n = $_; @($got | Where-Object { & $wholeRx $_ $n }).Count -ne 1 })
        Assert 'O21-2: each of the 4 logs/traces names appears whole (bounded by ", " or " (") -- DJ-T096-4 can be settled from the line' ($miss.Count -eq 0) "missing or cut: [$($miss -join ', ')]"
        Assert 'O21-3: 7 calls -- version, rules, mute and the 4 usage queries (one usage-names call)' (Test-SeqEqual (Get-Keys $d) @('version', $KRules, $KMute, (KUsage $qActive), (KUsage $qLogs), (KUsage $qTraces), (KUsage $qNames))) "got [$((Get-Keys $d) -join ' || ')]"
        # (나) 상한 경계: 이름 목록 + 꼬리 = 정확히 4001자 → 앞 4000자 + '...'(상한은 정확히 4000 · 넘치면 잘린 것이 보인다)
        $cap = 4000
        $namesB = [Collections.Generic.List[string]]::new([string[]]$lt)
        $k = 0
        while ((Names-Line (@($namesB.ToArray()) + @(& $synth ($k + 1)))).Length -le $cap + 1) { $k++; $namesB.Add((& $synth $k)) }
        $short = ($cap + 1) - (Names-Line $namesB.ToArray()).Length
        if ($k -gt 0 -and $short -gt 0) { $namesB[4] = $namesB[4] + ('x' * $short) }   # 첫 합성 이름(_001)을 늘려 정확히 4001자로(정렬 순서 그대로)
        $textB = Names-Line $namesB.ToArray()
        Assert 'O21-4: fixture -- the name list plus the tail is exactly 4001 chars, names distinct' ($k -gt 0 -and $textB.Length -eq $cap + 1 -and (Distinct-Count $namesB.ToArray()) -eq $namesB.Count) "k=$k len=$($textB.Length) names=$($namesB.Count)"
        $d = New-Fixture (Names-Routes $namesB.ToArray())
        $r = Invoke-Harness $d $envO21
        Assert-Run 'O21b' $r $d
        $got = @(Get-Obs $r 'usage-names')
        Assert 'O21-5: a 4001-char list -> the obs line is exactly its first 4000 chars and "..." (the cap is 4000; a cut is visible)' ($got.Count -eq 1 -and (Test-Same $got[0] ($textB.Substring(0, $cap) + '...'))) "lines=$($got.Count) len=[$((@($got | ForEach-Object { $_.Length })) -join ',')] (want $($cap + 3))"
    }

    # ================= 함수 케이스 =================
    $mod = $null
    try { $mod = Import-HarnessModule $harnessPath } catch { Write-Host "NOTE: harness module import failed: $($_.Exception.Message)" }
    function Mod([string]$fn) { if ($null -eq $mod -or -not (Test-ModuleHas $mod $fn)) { throw "harness function $fn not found" }; return $mod }
    function Obj([string]$json) { return ($json | ConvertFrom-Json -Depth 40 -NoEnumerate -DateKind String) }
    $getUnchecked = { @{ lines = @('- [ ] T098 x', '- [X] T099 y'); error = $null } }

    Test-Case 'OF1' 'ConvertTo-Kebab: the 13 rule names and acronym boundaries' {
        $m = Mod 'ConvertTo-Kebab'
        $bad = @()
        $pairs = @(@('NodeMemoryHigh', 'node-memory-high'), @('ArgoAppOutOfSync', 'argo-app-out-of-sync'), @('MetricsAbsent', 'metrics-absent'), @('UpgradeJobFailed', 'upgrade-job-failed'),
            @('PVCUsageHigh', 'pvc-usage-high'), @('HTTPServerError', 'http-server-error'), @('Node2Disk', 'node2-disk'))
        foreach ($p in $pairs) { $x = & $m { param($n) ConvertTo-Kebab $n } $p[0]; if (-not (Test-Same $x $p[1])) { $bad += "$($p[0]) -> $x" } }
        Assert 'OF1-1: kebab table' ($bad.Count -eq 0) ($bad -join ', ')
    }
    Test-Case 'OF2' 'Test-GrafanaToken / Test-GrafanaUrl / Test-SentryToken / Test-Slug' {
        $m = Mod 'Test-GrafanaToken'
        $bad = @()
        foreach ($c in @(@($grafanaToken, $true), @('glsa_A1_b2', $true), @('glsa_', $false), @('glc_abc', $false), @('GLSA_abc', $false), @("glsa_abc`n", $false), @('glsa_ab c', $false), @('glsa_ab-c', $false), @('', $false))) {
            if ((& $m { param($v) Test-GrafanaToken $v } $c[0]) -ne $c[1]) { $bad += "token [$($c[0] -replace "`n", '\n')]" }
        }
        foreach ($c in @(@('https://joshuatech.grafana.net/', $true), @('https://a-1.grafana.net/', $true), @('https://joshuatech.grafana.net', $false), @('http://joshuatech.grafana.net/', $false), @("https://joshuatech.grafana.net/`n", $false), @('https://JOSHUATECH.grafana.net/', $false), @('https://x.grafana.net.evil.com/', $false), @('https://x.grafana.net/a/', $false))) {
            if ((& $m { param($v) Test-GrafanaUrl $v } $c[0]) -ne $c[1]) { $bad += "url [$($c[0] -replace "`n", '\n')]" }
        }
        foreach ($c in @(@($sentryToken, $true), @('tok+/=:~x', $true), @('a b', $false), @("a`n", $false), @('', $false), @('é', $false))) {
            if ((& $m { param($v) Test-SentryToken $v } $c[0]) -ne $c[1]) { $bad += "sentry [$($c[0] -replace "`n", '\n')]" }
        }
        foreach ($c in @(@('https://sentry.io/', $true), @('https://de.sentry.io/', $true), @('https://us.sentry.io/', $true), @('https://sentry.io', $false), @('https://evil.io/', $false), @('https://de.sentry.io.evil/', $false), @('http://sentry.io/', $false))) {
            if ((& $m { param($v) Test-SentryUrl $v } $c[0]) -ne $c[1]) { $bad += "sentry url [$($c[0])]" }
        }
        foreach ($c in @(@('joshtech', $true), @('joshtech-admin', $true), @('a_b', $true), @('-x', $false), @('A', $false), @('a/b', $false), @('', $false))) {
            if ((& $m { param($v) Test-Slug $v } $c[0]) -ne $c[1]) { $bad += "slug [$($c[0])]" }
        }
        Assert 'OF2-1: credential and URL gates' ($bad.Count -eq 0) ($bad -join ', ')
        # r1 B7: 네임스페이스는 URL 경로 조각이 된다 — default · stacks-<n> · org-<n>만(경로 · 대문자 · 줄바꿈 · 빈 값 거부)
        $bad = @()
        foreach ($c in @(@('stacks-123456', $true), @('default', $true), @('org-1', $true), @('stacks-1/../x', $false), @('stacks-', $false), @('Stacks-1', $false), @("stacks-1`n", $false), @('', $false), @('../stacks-1', $false))) {
            if ((& $m { param($v) Test-ApiNamespace $v } $c[0]) -ne $c[1]) { $bad += "ns [$($c[0] -replace "`n", '\n')]" }
        }
        Assert 'OF2-2: [B7] Grafana API namespace gate (path segment)' ($bad.Count -eq 0) ($bad -join ', ')
    }
    Test-Case 'OF3' 'Get-AbsentSelectors / Get-CnpgAlertMetric on rule documents (6 exact, 5, 7, duplicate, missing rule, two MetricsAbsent, bad selector)' {
        $m = Mod 'Get-AbsentSelectors'
        function Doc([string[]]$sels, [string]$cnpg = 'time() - cnpg_collector_last_available_backup_timestamp > 26*3600', [int]$copies = 1) {
            $expr = (@($sels | ForEach-Object { "label_replace(absent($_), `"absent_metric`", `"x`", `"`", `"`")" }) -join ' or ')
            $rules = @([ordered]@{ name = 'CnpgBackupStale'; expr = $cnpg })
            for ($i = 0; $i -lt $copies; $i++) { $rules += [ordered]@{ name = 'MetricsAbsent'; expr = $expr } }
            return (Obj (Json ([ordered]@{ rules = $rules })))
        }
        $a = & $m { param($d) Get-AbsentSelectors $d } (Doc $absentSels)
        Assert 'OF3-1: 6 selectors in expression order' ($a.ok -and (Test-SeqEqual $a.selectors $absentSels)) "ok=$($a.ok) sels=$($a.selectors -join ',') err=$($a.error)"
        $cases = @(
            @((Doc $absentSels[0..4]), 'MetricsAbsent has 5 absent() selector(s) (expected exactly 6)'),
            @((Doc ($absentSels + @('up'))), 'MetricsAbsent has 7 absent() selector(s) (expected exactly 6)'),
            @((Doc ($absentSels[0..4] + @('vault_core_unsealed'))), 'MetricsAbsent repeats an absent() selector'),
            @((Doc $absentSels 'x' 0), 'expected exactly 1 rule named MetricsAbsent, found 0'),
            @((Doc $absentSels 'x' 2), 'expected exactly 1 rule named MetricsAbsent, found 2'),
            @((Doc ($absentSels[0..4] + @('rate(x[5m])'))), 'MetricsAbsent has 5 absent() selector(s) (expected exactly 6)'),
            @((Doc ($absentSels[0..4] + @('x{a="b",}c'))), 'MetricsAbsent absent() selector is not a plain metric selector: x{a="b",}c'))
        $bad = @()
        foreach ($c in $cases) { $x = & $m { param($d) Get-AbsentSelectors $d } $c[0]; if ($x.ok -or -not (Test-Same $x.error $c[1])) { $bad += "want [$($c[1])] got ok=$($x.ok) [$($x.error)]" } }
        Assert 'OF3-2: derivation failures' ($bad.Count -eq 0) ($bad -join ' || ')
        $c2 = Mod 'Get-CnpgAlertMetric'
        $ok = & $c2 { param($d) Get-CnpgAlertMetric $d } (Doc $absentSels)
        $sw = & $c2 { param($d) Get-CnpgAlertMetric $d } (Doc $absentSels "time() - $mBarman > 26*3600")
        $no = & $c2 { param($d) Get-CnpgAlertMetric $d } (Doc $absentSels 'time() - cnpg_collector_last_available_backup_timestamp > 25*3600')
        Assert 'OF3-3: CnpgBackupStale metric (in-core, barman, other threshold -> error)' ($ok.ok -and (Test-Same $ok.metric $mCnpg) -and $sw.ok -and (Test-Same $sw.metric $mBarman) -and -not $no.ok -and (Test-Same $no.error "CnpgBackupStale expr is not 'time() - <metric> > 26*3600'")) "ok=$($ok.metric) sw=$($sw.metric) no=$($no.error)"
    }
    Test-Case 'OF4' 'Read-PromVector / Read-LokiStreams / Read-TempoSearch / Read-HttpJson' {
        $m = Mod 'Read-PromVector'
        $bad = @()
        $cases = @(
            @('{"status":"error","errorType":"bad_data","error":"parse error"}', $false, "[env] Prometheus API status 'error': bad_data: parse error", 0),
            @('{"status":"success","data":{"resultType":"matrix","result":[]}}', $false, "[env] Prometheus resultType 'matrix' (expected vector)", 0),
            @('{"status":"success","data":{"resultType":"vector"}}', $false, '[env] Prometheus response has no data.result', 0),
            @('{"status":"success","data":{"resultType":"vector","result":[{"metric":{},"value":[1]}]}}', $false, '[env] unreadable Prometheus sample', 0),
            @('{"status":"success","data":{"resultType":"vector","result":[]}}', $true, '', 0),
            @('{"status":"success","data":{"resultType":"vector","result":[{"metric":{"a":"b"},"value":[1765800000.5,"NaN"]},{"metric":{},"value":[1765800000,"3"]}]}}', $true, '', 2))
        foreach ($c in $cases) {
            $x = & $m { param($o) Read-PromVector $o } (Obj $c[0])
            if ($x.ok -ne $c[1] -or ($c[1] -and @($x.series).Count -ne $c[3]) -or (-not $c[1] -and -not (Test-Same $x.error $c[2]))) { $bad += "[$($c[0])] ok=$($x.ok) n=$(@($x.series).Count) err=[$($x.error)]" }
        }
        $v = & $m { param($o) Read-PromVector $o } (Obj $cases[5][0])
        if ($null -ne $v.series[0].value -or $v.series[1].value -ne 3 -or $v.series[0].ts -ne [decimal]1765800000.5) { $bad += 'NaN -> null value, 3 -> 3, ts kept' }
        Assert 'OF4-1: Prometheus vector table' ($bad.Count -eq 0) ($bad -join ' || ')
        $l = Mod 'Read-LokiStreams'
        $bad = @()
        foreach ($c in @(@((Loki 0), $true, 0), @((Loki 2), $true, 2), @('{"status":"success","data":{"resultType":"matrix","result":[]}}', $false, -1), @('{"status":"error"}', $false, -1))) {
            $x = & $l { param($o) Read-LokiStreams $o } (Obj $c[0]); if ($x.ok -ne $c[1] -or ($c[1] -and $x.n -ne $c[2])) { $bad += "[$($c[0])] ok=$($x.ok) n=$($x.n) err=$($x.error)" }
        }
        foreach ($c in @(@((Tempo 0), $true, 0), @((Tempo 4), $true, 4), @('{"metrics":{"inspectedBytes":"0"}}', $true, 0), @('{"traces":null,"metrics":{}}', $true, 0), @('{"message":"x"}', $false, -1), @('[]', $false, -1))) {
            $x = & $l { param($o) Read-TempoSearch $o } (Obj $c[0]); if ($x.ok -ne $c[1] -or ($c[1] -and $x.n -ne $c[2])) { $bad += "tempo [$($c[0])] ok=$($x.ok) n=$($x.n) err=$($x.error)" }
        }
        Assert 'OF4-2: Loki streams / Tempo search' ($bad.Count -eq 0) ($bad -join ' || ')
        $h = Mod 'Read-HttpJson'
        $bad = @()
        foreach ($c in @(@(7, 'curl: (7) Failed', '', '', '[env] curl exit 7 for GET /p: curl: (7) Failed'), @(0, '', '500', 'oops', '[env] HTTP 500 from GET /p: oops'), @(0, '', '200', '', '[env] response from GET /p is not JSON: empty body'), @(0, '', '200', '<html>', '[env] response from GET /p is not JSON: '))) {
            $x = & $h { param($a, $b, $cc, $dd) Read-HttpJson $a $b $cc $dd '/p' } $c[0] $c[1] $c[2] $c[3]
            if ($x.ok -or -not ([string]$x.error).StartsWith($c[4], [StringComparison]::Ordinal)) { $bad += "[$($c[2])/$($c[3])] ok=$($x.ok) err=[$($x.error)]" }
        }
        $ok = & $h { Read-HttpJson 0 '' '200' '[]' '/p' }
        if (-not $ok.ok -or $null -eq $ok.obj -or @($ok.obj).Count -ne 0 -or -not ($ok.obj -is [array])) { $bad += "[] must parse to an empty array (ok=$($ok.ok))" }
        Assert 'OF4-3: HTTP/JSON reader ([env] on curl exit, non-200, empty, non-JSON; [] stays an array)' ($bad.Count -eq 0) ($bad -join ' || ')
        # r1 L4: 값 배열의 배열을 펼치지 않는다 — 스트림 1개 · 줄 1개 = 1(펼치면 [ts, line] 두 원소가 2로 세진다)
        $one = & $l { param($o) Read-LokiStreams $o } (Obj (Loki 1))
        $three = & $l { param($o) Read-LokiStreams $o } (Obj (Loki 3))
        Assert 'OF4-4: [L4] Loki counts log lines, not flattened [ts, line] elements (1 -> 1, 3 -> 3)' ($one.ok -and $one.n -eq 1 -and $three.ok -and $three.n -eq 3) "1 line -> $($one.n), 3 lines -> $($three.n)"
        # r1 L1: 페이지가 나뉜 규칙 응답(data.groupNextToken)은 한 페이지만 읽고 판정하지 않는다 — [env]
        $g = Mod 'Read-RuleGroups'
        $bad = @()
        $pg = & $g { param($o) Read-RuleGroups $o } (Obj '{"status":"success","data":{"groups":[{"name":"other","rules":[]}],"groupNextToken":"abc"}}')
        if ($pg.ok -or -not (Test-Same $pg.error '[env] Grafana rules API response is paginated (data.groupNextToken is set) -- this check reads one page only (pagination not supported)')) { $bad += "token abc -> ok=$($pg.ok) err=[$($pg.error)]" }
        $e0 = & $g { param($o) Read-RuleGroups $o } (Obj '{"status":"success","data":{"groups":[],"groupNextToken":""}}')
        if (-not $e0.ok -or @($e0.groups).Count -ne 0) { $bad += "empty token -> ok=$($e0.ok) err=[$($e0.error)]" }
        $g1 = & $g { param($o) Read-RuleGroups $o } (Obj '{"status":"success","data":{"groups":[{"name":"g"}]}}')
        if (-not $g1.ok -or @($g1.groups).Count -ne 1) { $bad += "no token -> ok=$($g1.ok) n=$(@($g1.groups).Count)" }
        Assert 'OF4-5: [L1] paginated rules response -> [env]; empty or absent token -> read' ($bad.Count -eq 0) ($bad -join ' || ')
        # r1 B6: timeintervals 응답에 items가 없으면 [env](빈 목록으로 읽으면 [gate]가 되어 빨강 증거를 위조한다). items가 null · []이면 0개.
        $t = Mod 'Read-TimeIntervals'
        $bad = @()
        foreach ($c in @(@('{"kind":"TimeIntervalList","metadata":{}}', $false, '[env] timeintervals response has no items', 0), @('{"items":null}', $true, '', 0), @('{"items":[]}', $true, '', 0),
                @((Mutes @(Mute)), $true, '', 1), @('[]', $false, '[env] timeintervals response is not a JSON object', 0))) {
            $x = & $t { param($o) Read-TimeIntervals $o } (Obj $c[0])
            if ($x.ok -ne $c[1] -or ($c[1] -and @($x.items).Count -ne $c[3]) -or (-not $c[1] -and -not (Test-Same $x.error $c[2]))) { $bad += "[$($c[0])] ok=$($x.ok) n=$(@($x.items).Count) err=[$($x.error)]" }
        }
        Assert 'OF4-6: [B6] timeintervals reader (no items -> [env]; null/[] -> 0 items)' ($bad.Count -eq 0) ($bad -join ' || ')
        # r2 N3: 배열이어야 할 values가 배열이 아니면(문자열 · 객체 · 수) 1로 세지 않고 [env] — 필드 이름을 적는다. null · 키 없음은 오늘처럼 0줄(ok).
        $bad = @()
        foreach ($c in @(@('"garbage"', $false, 0), @('{}', $false, 0), @('0', $false, 0), @('true', $false, 0), @('null', $true, 0), @('<absent>', $true, 0), @('[]', $true, 0), @('[["1765800000000000000","a"]]', $true, 1))) {
            $vals = if (Test-Same $c[0] '<absent>') { '' } else { ',"values":' + $c[0] }
            $x = & $l { param($o) Read-LokiStreams $o } (Obj ('{"status":"success","data":{"resultType":"streams","result":[{"stream":{"app":"identity-admin"}' + $vals + '}]}}'))
            $okRow = if ($c[1]) { $x.ok -and $x.n -eq $c[2] } else { (-not $x.ok) -and (Test-Same $x.error '[env] Loki stream values is not an array') }
            if (-not $okRow) { $bad += "values=$($c[0]) -> ok=$($x.ok) n=$($x.n) err=[$($x.error)]" }
        }
        Assert 'OF4-7: [N3] Loki values string/object/number/bool -> [env] "Loki stream values is not an array"; null/absent/[] -> 0 lines; one pair -> 1' ($bad.Count -eq 0) ($bad -join ' || ')
    }
    Test-Case 'OF5' 'Get-TaskLineState / Resolve-EmptyResult: unchecked -> [gate], [X]/[x] -> plain FAIL, 0/2 lines/indented/longer id -> unknown, tasks unreadable' {
        $m = Mod 'Resolve-EmptyResult'
        $bad = @()
        $cases = @(
            @(@('- [ ] T098 a'), "[gate] until T098 (W; T098 unchecked in tasks.md)"),
            @(@('- [X] T098 a'), 'T098 is checked in tasks.md but W'),
            @(@('- [x] T098 a'), 'T098 is checked in tasks.md but W'),
            @(@('  - [ ] T098 a', '- [ ] T0980 b', '* [ ] T098 c', '- [ ] T098'), "W, and tasks.md has 0 task line(s) for T098 (expected exactly 1 line starting with '- [ ] T098 ', '- [X] T098 ' or '- [x] T098 ')"),
            @(@('- [ ] T098 a', '- [X] T098 b'), "W, and tasks.md has 2 task line(s) for T098 (expected exactly 1 line starting with '- [ ] T098 ', '- [X] T098 ' or '- [x] T098 ')"))
        foreach ($c in $cases) {
            $lines = $c[0]
            $x = @(& $m { param($ls) Resolve-EmptyResult 'W' 'T098' ({ @{ lines = $ls; error = $null } }.GetNewClosure()) } $lines)
            if (-not (Test-Same $x[0] 'FAIL') -or -not (Test-Same $x[1] $c[1])) { $bad += "[$($lines -join '|')] -> $($x -join ' :: ')" }
        }
        $y = @(& $m { Resolve-EmptyResult 'W' 'T099' { @{ lines = @(); error = 'tasks.md is not a readable file: specs/003-platform-foundation/tasks.md' } } })
        if (-not (Test-Same $y[1] 'W, and the state of T099 is unknown: tasks.md is not a readable file: specs/003-platform-foundation/tasks.md')) { $bad += "unreadable -> $($y -join ' :: ')" }
        Assert 'OF5-1: owner-task gate table' ($bad.Count -eq 0) ($bad -join ' || ')
    }
    Test-Case 'OF6' 'Get-Freshness: 26 h boundary (93599 s fresh, 93600 s stale), value 0, NaN, future, empty, oldest of several' {
        $m = Mod 'Get-Freshness'
        function Ser([object[]]$pairs) { return @(foreach ($p in $pairs) { @{ labels = $null; ts = [decimal]$p[0]; value = $(if ($null -eq $p[1]) { $null } else { [decimal]$p[1] }) } }) }
        $bad = @()
        $cases = @(
            @((Ser @(, @(100000, (100000 - 93599)))), $true, '1 series, oldest 26.0 h'),
            @((Ser @(, @(100000, (100000 - 93600)))), $false, '1 series, oldest 26.0 h'),
            @((Ser @(@(100000, 96400), @(100000, 82000))), $true, '2 series, oldest 5.0 h'),
            @((Ser @(, @(100000, 0))), $false, '1 series, 1 with value 0 (no backup recorded)'),
            @((Ser @(@(100000, 0), @(100000, 96400))), $false, '2 series, 1 with value 0 (no backup recorded), oldest 1.0 h'),
            @((Ser @(, @(100000, $null))), $false, '1 series, 1 unreadable'),
            @((Ser @(, @(100000, 100400))), $false, '1 series, 1 in the future'),
            @(@(), $false, '0 series'))
        foreach ($c in $cases) {
            $x = & $m { param($s) Get-Freshness $s 93600 } $c[0]
            if ($x.fresh -ne $c[1] -or -not (Test-Same $x.text $c[2])) { $bad += "want $($c[1]) [$($c[2])] got $($x.fresh) [$($x.text)]" }
        }
        Assert 'OF6-1: freshness table' ($bad.Count -eq 0) ($bad -join ' || ')
    }
    Test-Case 'OF7' 'Test-RuleNames / Test-RunbookUrls / Test-RuleStates on synthetic groups (12 rules, duplicate, wrong slug, missing annotation, health error, recovering)' {
        $n = Mod 'Test-RuleNames'
        $twelve = Obj (Json (RGroup 'jt-platform' @(Good-Rules | Select-Object -First 12)))
        $a = @(& $n { param($g, $e) Test-RuleNames $g $e 'jt-platform' } $twelve $ruleNames)
        Assert 'OF7-1: 12 rules -> FAIL missing [UpgradeJobFailed]' ((Test-Same $a[0] 'FAIL') -and (Test-Same $a[1] 'rule group jt-platform: 12 rule(s) -- missing [UpgradeJobFailed]')) ($a -join ' :: ')
        $good = Obj (Json (RGroup 'jt-platform' (Good-Rules)))
        $b = @(& $n { param($g, $e) Test-RuleNames $g $e 'jt-platform' } $good $ruleNames)
        Assert 'OF7-2: 13 rules -> PASS' ((Test-Same $b[0] 'PASS') -and (Test-Same $b[1] (Want-Pass 'rules-1'))) ($b -join ' :: ')
        $u = Mod 'Test-RunbookUrls'
        $rs = @(Good-Rules)
        $rs[0] = Rule 'NodeMemoryHigh' 'inactive' 'ok' ($prefix + 'node-memory-hi')
        $rs[1] = [ordered]@{ name = 'ArgoAppOutOfSync'; state = 'inactive'; health = 'ok'; annotations = [ordered]@{ summary = 's' } }
        $rs[2] = Rule 'ArgoAppUnhealthy' 'inactive' 'ok' ($prefix.Replace('/main/', '/dev/') + 'argo-app-unhealthy')
        $c = @(& $u { param($g, $e, $p) Test-RunbookUrls $g $e $p } (Obj (Json (RGroup 'jt-platform' $rs))) $ruleNames $prefix)
        Assert 'OF7-3: wrong slug, missing annotation, wrong branch -> FAIL listing each' ((Test-Same $c[0] 'FAIL') -and (Test-Same $c[1] "runbook_url must be $prefix<kebab(name)>: NodeMemoryHigh '$($prefix)node-memory-hi'; ArgoAppOutOfSync <no runbook_url>; ArgoAppUnhealthy '$($prefix.Replace('/main/', '/dev/'))argo-app-unhealthy'")) ($c -join ' :: ')
        $s = Mod 'Test-RuleStates'
        $rs = @(Good-Rules)
        $rs[6] = Rule 'VaultSealed' 'inactive' 'error'
        $rs[3] = Rule 'CnpgBackupStale' 'recovering' 'ok'
        $rs[11] = Rule 'MetricsAbsent' 'pending' 'ok' $null @([ordered]@{ labels = [ordered]@{ absent_metric = 'outbox_oldest_pending_seconds' } })
        $e = @(& $s { param($g, $x) Test-RuleStates $g $x } (Obj (Json (RGroup 'jt-platform' $rs))) $ruleNames)
        Assert 'OF7-4: health error, recovering, MetricsAbsent pending -> FAIL' ((Test-Same $e[0] 'FAIL') -and (Test-Same $e[1] 'not Normal: CnpgBackupStale state recovering; VaultSealed health error; MetricsAbsent state pending (absent_metric: outbox_oldest_pending_seconds)')) ($e -join ' :: ')
        $f = @(& $s { param($g, $x) Test-RuleStates $g $x } $good $ruleNames)
        Assert 'OF7-5: all inactive with ok/nodata, isPaused false -> PASS' ((Test-Same $f[0] 'PASS') -and (Test-Same $f[1] (Want-Pass 'rules-3'))) ($f -join ' :: ')
        # r1 H1: 멈춘 규칙은 Grafana가 isPaused true · state inactive · health ok로 돌려준다 — Normal이 아니다
        $rs = @(Good-Rules)
        $rs[6] = Rule 'VaultSealed' 'inactive' 'ok' $null @() $true
        $p = @(& $s { param($g, $x) Test-RuleStates $g $x } (Obj (Json (RGroup 'jt-platform' $rs))) $ruleNames)
        Assert 'OF7-6: [H1] paused rule (isPaused true, inactive, ok) -> FAIL "<name> paused"' ((Test-Same $p[0] 'FAIL') -and (Test-Same $p[1] 'not Normal: VaultSealed paused')) ($p -join ' :: ')
        $rs = @(Good-Rules)
        $rs[6] = Rule 'VaultSealed' 'inactive' 'unknown'
        $q = @(& $s { param($g, $x) Test-RuleStates $g $x } (Obj (Json (RGroup 'jt-platform' $rs))) $ruleNames)
        Assert 'OF7-7: health unknown (not yet evaluated) still FAILs' ((Test-Same $q[0] 'FAIL') -and (Test-Same $q[1] 'not Normal: VaultSealed health unknown')) ($q -join ' :: ')
        # r2 N1: isPaused가 없거나 · null이거나 · JSON 불리언이 아니면 응답 모양 어긋남 = [env](PASS도 「paused」도 아니다). 규칙 이름을 적는다.
        #   mH1b(`if ($pv -eq $true)`)는 셋 다 PASS로, 「없음 무시」 변이는 없음 행을 PASS로 만든다 — 둘 다 여기서 빨강.
        $shape = '[env] isPaused missing or not a boolean for VaultSealed (rules API response shape)'
        $rs = @(Good-Rules); $rs[6] = Rule 'VaultSealed' 'inactive' 'ok'; $rs[6].Remove('isPaused')
        $x = @(& $s { param($g, $e) Test-RuleStates $g $e } (Obj (Json (RGroup 'jt-platform' $rs))) $ruleNames)
        Assert 'OF7-8: [N1] isPaused missing -> [env] naming the rule' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] $shape)) ($x -join ' :: ')
        $rs = @(Good-Rules); $rs[6] = Rule 'VaultSealed' 'inactive' 'ok' $null @() $null
        $x = @(& $s { param($g, $e) Test-RuleStates $g $e } (Obj (Json (RGroup 'jt-platform' $rs))) $ruleNames)
        Assert 'OF7-9: [N1] isPaused null -> [env] naming the rule' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] $shape)) ($x -join ' :: ')
        $rs = @(Good-Rules); $rs[6] = Rule 'VaultSealed' 'inactive' 'ok' $null @() 'false'
        $x = @(& $s { param($g, $e) Test-RuleStates $g $e } (Obj (Json (RGroup 'jt-platform' $rs))) $ruleNames)
        Assert 'OF7-10: [N1] isPaused "false" (a string, not a JSON boolean) -> [env] naming the rule' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] $shape)) ($x -join ' :: ')
        $rs = @(Good-Rules); $rs[0] = Rule 'NodeMemoryHigh' 'inactive' 'nodata'; $rs[0].Remove('isPaused')
        $rs[11] = Rule 'MetricsAbsent' 'firing' 'ok' $null @([ordered]@{ labels = [ordered]@{ absent_metric = 'argocd_app_info' } })
        $x = @(& $s { param($g, $e) Test-RuleStates $g $e } (Obj (Json (RGroup 'jt-platform' $rs))) $ruleNames)
        Assert 'OF7-11: [N1] a shape mismatch is [env] even when another rule is firing (cannot judge the group)' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] '[env] isPaused missing or not a boolean for NodeMemoryHigh (rules API response shape)')) ($x -join ' :: ')
    }
    Test-Case 'OF8' 'Test-MuteTiming: wrong location / weekday / time, two intervals, extra restriction, none -> [gate] (unchecked T099)' {
        $m = Mod 'Test-MuteTiming'
        $con = & (Mod 'Get-ObservabilityContract') { Get-ObservabilityContract }
        $gt = { @{ lines = @('- [ ] T099 a'); error = $null } }
        $two = Mute; $two.spec.time_intervals += [ordered]@{ weekdays = @('saturday') }
        $extra = Mute; $extra.spec.time_intervals[0]['months'] = @('january')
        $cases = @(
            @(@((Mute 'k3s-upgrade-window' @('sunday') '03:00' '05:00' 'UTC')), "k3s-upgrade-window: location 'UTC' (expected Asia/Seoul)"),
            @(@((Mute 'k3s-upgrade-window' @('saturday', 'sunday'))), 'k3s-upgrade-window: weekdays [saturday, sunday] (expected [sunday])'),
            @(@((Mute 'k3s-upgrade-window' @('sunday') '02:00' '05:00')), 'k3s-upgrade-window: times [02:00-05:00] (expected [03:00-05:00])'),
            @(@($two), 'k3s-upgrade-window: 2 time_intervals (expected exactly 1)'),
            @(@($extra), 'k3s-upgrade-window: extra restriction months'),
            @(@(), '[gate] until T099 (0 mute timings -- k3s-upgrade-window not found; T099 unchecked in tasks.md)'),
            @(@((Mute 'other')), '1 mute timing(s), 0 named k3s-upgrade-window (expected exactly 1: k3s-upgrade-window); other timing(s): [other]'),
            @(@((Mute), (Mute)), '2 mute timing(s), 2 named k3s-upgrade-window (expected exactly 1: k3s-upgrade-window)'))
        $bad = @()
        foreach ($c in $cases) {
            $items = @(foreach ($i in $c[0]) { Obj (Json $i) })
            $x = @(& $m { param($it, $cc, $g) Test-MuteTiming $it $cc 'stacks-1' 'T099' $g } $items $con $gt)
            if (-not (Test-Same $x[0] 'FAIL') -or -not (Test-Same $x[1] $c[1])) { $bad += "want [$($c[1])] got [$($x -join ' :: ')]" }
        }
        Assert 'OF8-1: mute timing table' ($bad.Count -eq 0) ($bad -join ' || ')
    }
    Test-Case 'OF9' 'Test-ActiveSeries 7999/8000 · empty active series -> owner-task gate T098 naming both causes (r3 DJ-T096-10 · live round 1) · Test-IngestBytes 39999999999/40000000000 · empty ingest series -> owner-task gate T098 naming both causes (r2 L9) · value 0 -> normal comparison (both)' {
        $a = Mod 'Test-ActiveSeries'
        function Q($v) { if ($null -eq $v) { return @{ ok = $true; series = @(); error = $null } }; return @{ ok = $true; series = @(@{ labels = $null; ts = [decimal]$T0; value = [decimal]$v }); error = $null } }
        $con = & (Mod 'Get-ObservabilityContract') { Get-ObservabilityContract }
        $gtU = { @{ lines = @('- [ ] T098 x'); error = $null } }
        $gtC = { @{ lines = @('- [X] T098 x'); error = $null } }
        # r3: 값 · 오류 결과는 tasks.md를 보지 않는다 — 부르면 던지는 $getTasks로 판정 경로를 가린다
        $gtNo = { throw 'getTasks consulted for a non-empty usage-1 result' }
        function ActS($q, $g) { return @(& $a { param($r, $c, $gg) Test-ActiveSeries $r $c 'T098' $gg } $q $con $g) }
        $x1 = ActS (Q '7999') $gtNo
        $x2 = ActS (Q '8000') $gtNo
        Assert 'OF9-1: active series boundary (7999 PASS, 8000 FAIL)' ((Test-Same $x1[0] 'PASS') -and (Test-Same $x1[1] "$qActive = 7999 < 8000") -and (Test-Same $x2[0] 'FAIL') -and (Test-Same $x2[1] "$qActive = 8000 >= 8000")) "$($x1 -join ':') | $($x2 -join ':')"
        $b = Mod 'Test-IngestBytes'
        $y1 = @(& $b { param($l, $t, $c, $g) Test-IngestBytes $l $t $c 'T098' $g } (Q '39999999999') (Q '0') $con $gtU)
        $y2 = @(& $b { param($l, $t, $c, $g) Test-IngestBytes $l $t $c 'T098' $g } (Q '20000000000') (Q '20000000000') $con $gtU)
        Assert 'OF9-2: 40 GB boundary (decimal GB): 39999999999 PASS, 40000000000 FAIL' ((Test-Same $y1[0] 'PASS') -and (Test-Same $y2[0] 'FAIL')) "$($y1 -join ':') | $($y2 -join ':')"
        # r2 L9: 수집량 시리즈가 비면 다른 단언과 같은 소유 과제 규칙(T098 — 로그 · 트레이스 수집) · 두 원인(아직 수집 없음 / 지표 이름 다름 — VD)을 함께 적는다
        $cause = 'no log/trace ingestion yet, or the usage metric name differs (VD DJ-T096-4; see the obs usage-names line)'
        $y3 = @(& $b { param($l, $t, $c, $g) Test-IngestBytes $l $t $c 'T098' $g } (Q $null) (Q '1') $con $gtU)
        Assert 'OF9-3: [L9] logs series empty, T098 unchecked -> [gate] until T098 naming both causes' ((Test-Same $y3[0] 'FAIL') -and (Test-Same $y3[1] "[gate] until T098 (0 series for $mLogs -- $cause; T098 unchecked in tasks.md)")) ($y3 -join ' :: ')
        $y4 = @(& $b { param($l, $t, $c, $g) Test-IngestBytes $l $t $c 'T098' $g } (Q $null) (Q $null) $con $gtC)
        Assert 'OF9-4: [L9] both series empty, T098 checked -> FAIL naming both metrics and both causes' ((Test-Same $y4[0] 'FAIL') -and (Test-Same $y4[1] "T098 is checked in tasks.md but 0 series for $mLogs and $mTraces -- $cause")) ($y4 -join ' :: ')
        $y5 = @(& $b { param($l, $t, $c, $g) Test-IngestBytes $l $t $c 'T098' $g } (Q '0') (Q '0') $con $gtU)
        Assert 'OF9-5: [L9] series present with value 0 -> normal comparison PASS (not a gate)' ((Test-Same $y5[0] 'PASS') -and (Test-Same $y5[1] "30-day ingest: logs 0.00 GB + traces 0.00 GB = 0.00 GB < 40 GB (avg bytes/s x 30 d: $mLogs + $mTraces)")) ($y5 -join ' :: ')
        # r3(DJ-T096-10 · 라이브 회차 1 2026-12-16): 활성 시리즈가 비면(수집 전에는 0이 아니라 없다) usage-2와 같은 소유 과제 규칙 · 두 원인을 함께 적는다
        $x = ActS (Q $null) $gtU
        Assert 'OF9-6: [r3] active series empty, T098 unchecked -> [gate] until T098 naming both causes' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] $liveUsage1Gate)) ($x -join ' :: ')
        $x = ActS (Q $null) $gtC
        Assert 'OF9-7: [r3] active series empty, T098 checked -> plain FAIL naming both causes' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] "T098 is checked in tasks.md but $liveUsage1What")) ($x -join ' :: ')
        $x = ActS (Q $null) { @{ lines = @(); error = 'tasks.md is not a readable file: specs/003-platform-foundation/tasks.md' } }
        $y = ActS (Q $null) { @{ lines = @('- [ ] T098 a', '- [X] T098 b'); error = $null } }
        Assert 'OF9-8: [r3] active series empty, tasks.md unreadable / 2 T098 lines -> FAIL with the state unknown (like every owner judgement)' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] "$liveUsage1What, and the state of T098 is unknown: tasks.md is not a readable file: specs/003-platform-foundation/tasks.md") -and (Test-Same $y[0] 'FAIL') -and (Test-Same $y[1] "$liveUsage1What, and tasks.md has 2 task line(s) for T098 (expected exactly 1 line starting with '- [ ] T098 ', '- [X] T098 ' or '- [x] T098 ')")) "$($x -join ' :: ') | $($y -join ' :: ')"
        $x = ActS (Q '0') $gtNo
        Assert 'OF9-9: [r3] active series present with value 0 -> normal comparison PASS (not a gate; tasks.md not consulted)' ((Test-Same $x[0] 'PASS') -and (Test-Same $x[1] "$qActive = 0 < 8000")) ($x -join ' :: ')
        $x = ActS @{ ok = $false; series = @(); error = '[env] HTTP 502 from GET /x: bad gateway' } $gtNo
        $y = ActS @{ ok = $true; error = $null; series = @(@{ labels = $null; ts = [decimal]$T0; value = [decimal]1 }, @{ labels = $null; ts = [decimal]$T0; value = [decimal]2 }) } $gtNo
        Assert 'OF9-10: [r3] query error / two series -> the existing [env] FAIL, unchanged (tasks.md not consulted)' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] '[env] HTTP 502 from GET /x: bad gateway') -and (Test-Same $y[0] 'FAIL') -and (Test-Same $y[1] "[env] unreadable single-value result for $qActive (2 series)")) "$($x -join ' :: ') | $($y -join ' :: ')"
    }
    Test-Case 'OF10' 'Resolve-DataSources / Get-CurlVersion / Get-WithheldEnvNames' {
        $m = Mod 'Resolve-DataSources'
        $names = [ordered]@{ prom = 'p'; logs = 'l'; traces = 't'; usage = 'u' }
        $list = Obj (Json @([ordered]@{ uid = 'P1'; name = 'p' }, [ordered]@{ uid = 'L1'; name = 'l' }, [ordered]@{ uid = 'L2'; name = 'l' }, [ordered]@{ uid = '../x'; name = 't' }))
        $x = & $m { param($ls, $n) Resolve-DataSources $ls $n } $list $names
        $ok = (Test-Same $x['prom'].uid 'P1') -and $null -eq $x['prom'].error -and (Test-Same $x['logs'].error '[env] 2 data sources named l in GET /api/datasources (expected exactly 1)') -and
            (Test-Same $x['traces'].error '[env] data source t has an unusable uid (expected [A-Za-z0-9_-]{1,64})') -and (Test-Same $x['usage'].error '[env] data source u not found in GET /api/datasources (4 data sources)')
        Assert 'OF10-1: data source resolution' $ok "prom=$($x['prom'].uid)/$($x['prom'].error) logs=$($x['logs'].error) traces=$($x['traces'].error) usage=$($x['usage'].error)"
        $v = Mod 'Get-CurlVersion'
        $bad = @()
        foreach ($c in @(@("curl 8.10.1 (Windows) libcurl/8.10.1`nRelease-Date", $true, '8.10.1'), @('curl 7.55.0 (x)', $true, '7.55.0'), @('curl 7.54.9 (x)', $false, '7.54.9'), @('nonsense', $false, ''))) {
            $y = & $v { param($t) Get-CurlVersion $t } $c[0]; if ($y.ok -ne $c[1] -or -not (Test-Same $y.version $c[2])) { $bad += "[$($c[0])]" }
        }
        $g = Mod 'Get-WithheldEnvNames'
        $w = @(& $g { param($n) Get-WithheldEnvNames $n } @('PATH', 'HTTPS_PROXY', 'no_proxy', 'SSLKEYLOGFILE', 'ssl_cert_dir', 'CURL_CA_BUNDLE', 'CURL_HOME'))
        if (-not (Test-Same ($w -join ',') 'CURL_CA_BUNDLE,HTTPS_PROXY,SSLKEYLOGFILE,no_proxy,ssl_cert_dir')) { $bad += "withheld [$($w -join ',')]" }
        Assert 'OF10-2: curl version gate and withheld names' ($bad.Count -eq 0) ($bad -join ' || ')
    }
    # ---------- r1 함수 케이스(리뷰 맹점 B1–B7 · 경화 L3 · L4 · L7 · L8 · H2 · M2) ----------
    # 질의 결과(Read-PromVector 꼴): $rows = @(@(<라벨 hashtable 또는 $null>, <값>) …) — 시료 시각 = $T0
    function QR([object[]]$rows) { return @{ ok = $true; error = $null; series = @(foreach ($x in $rows) { @{ labels = $(if ($null -ne $x[0]) { [pscustomobject]$x[0] } else { $null }); ts = [decimal]$T0; value = $(if ($null -eq $x[1]) { $null } else { [decimal]$x[1] }) } }) } }
    function QEmpty { return @{ ok = $true; error = $null; series = @() } }
    $gt098 = { @{ lines = @('- [ ] T098 x'); error = $null } }
    Test-Case 'OF11' 'Test-NodeJoin: check 1 is evaluated (B1: nodenames + value 1), one empty query is a plain FAIL not [gate] (B4), nodename compared ordinally (L3)' {
        $m = Mod 'Test-NodeJoin'
        $con = & (Mod 'Get-ObservabilityContract') { Get-ObservabilityContract }
        function J($a, $b, $c) { return @(& $m { param($x, $cc, $g) Test-NodeJoin $x $cc 'T098' $g } @($a, $b, $c) $con $gt098) }
        $q1 = QR @(@(@{ nodename = 'joshtech-api' }, 1), @(@{ nodename = 'joshtech-cache' }, 1))
        $q2 = QR @(, @(@{ nodename = 'joshtech-api' }, 8053063680))
        $q3 = QR @(, @(@{ nodename = 'joshtech-cache' }, 4294967296))
        $x = J $q1 $q2 $q3
        Assert 'OF11-1: all three checks hold -> PASS' ((Test-Same $x[0] 'PASS') -and (Test-Same $x[1] (Want-Pass 'prom-10'))) ($x -join ' :: ')
        $x = J (QR @(, @(@{ nodename = 'joshtech-api' }, 1))) $q2 $q3
        Assert 'OF11-2: [B1] check 1 with one nodename -> FAIL' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] 'node_uname_info join: check 1 nodename [joshtech-api] values [1] (expected joshtech-api, joshtech-cache with value 1 each)')) ($x -join ' :: ')
        $x = J (QR @(@(@{ nodename = 'joshtech-api' }, 1), @(@{ nodename = 'joshtech-cache' }, 2))) $q2 $q3
        Assert 'OF11-3: [B1] check 1 with a value 2 -> FAIL' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] 'node_uname_info join: check 1 nodename [joshtech-api, joshtech-cache] values [1, 2] (expected joshtech-api, joshtech-cache with value 1 each)')) ($x -join ' :: ')
        $x = J (QR @(@(@{ nodename = ('joshtech-api' + [char]0xFEFF) }, 1), @(@{ nodename = 'joshtech-cache' }, 1))) $q2 $q3
        Assert 'OF11-4: [L3] nodename with an ignorable code point (U+FEFF) is not joshtech-api (ordinal) -> FAIL' ((Test-Same $x[0] 'FAIL') -and ([string]$x[1]).StartsWith('node_uname_info join: check 1 nodename [', [StringComparison]::Ordinal)) "status=$($x[0])"
        $x = J $q1 (QEmpty) $q3
        Assert 'OF11-5: [B4] one empty join query -> plain FAIL (not [gate])' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] 'node_uname_info join: check 2 (nodename="joshtech-api") 0 series (expected exactly 1)')) ($x -join ' :: ')
        $x = J (QEmpty) (QEmpty) (QEmpty)
        Assert 'OF11-6: all three empty -> [gate] until T098' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] '[gate] until T098 (0 series for the node_uname_info join -- infra/grafana/README.md live checks 1-3; T098 unchecked in tasks.md)')) ($x -join ' :: ')
    }
    Test-Case 'OF12' 'Test-PlatformBackup: exactly one series per exported_component (B2 — a duplicate fresh series or a missing component FAILs; T096 round 2 — the target label component=metrics is not the backup component)' {
        $m = Mod 'Test-PlatformBackup'
        $con = & (Mod 'Get-ObservabilityContract') { Get-ObservabilityContract }
        function P($rows) { return @(& $m { param($r, $cc, $g) Test-PlatformBackup $r $cc 'T098' $g } (QR $rows) $con $gt098) }
        $x = P @(@(@{ exported_component = 'k3s'; instance = 'a' }, ($T0 - 3600)), @(@{ exported_component = 'k3s'; instance = 'b' }, ($T0 - 3600)), @(@{ exported_component = 'vault' }, ($T0 - 3600)))
        Assert 'OF12-1: [B2] two fresh k3s series -> FAIL' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] "${selBackup}: ${lblBackup}=k3s 2 series (expected exactly 1)")) ($x -join ' :: ')
        $x = P @(, @(@{ exported_component = 'k3s' }, ($T0 - 3600)))
        Assert 'OF12-2: [B2] vault missing -> FAIL' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] "${selBackup}: ${lblBackup}=vault 0 series (expected exactly 1)")) ($x -join ' :: ')
        $x = P @(@(@{ exported_component = 'k3s' }, ($T0 - 3600)), @(@{ exported_component = 'vault' }, ($T0 - 7200)))
        Assert 'OF12-3: one fresh series each -> PASS' ((Test-Same $x[0] 'PASS') -and (Test-Same $x[1] "${selBackup}: ${lblBackup}=k3s 1 series, oldest 1.0 h; ${lblBackup}=vault 1 series, oldest 2.0 h (each exactly 1 series, < 26 h)")) ($x -join ' :: ')
        # T096 회차 2 보정 2026-12-23(prom-9): textfile의 원래 라벨 component만 있는 시리즈는 세지 않는다(수집 뒤에는 그 꼴로 오지 않는다) ·
        #   대상 라벨 component = metrics와 exported_component를 함께 실은 시리즈(라이브 꼴)는 exported_component로 센다
        $x = P @(@(@{ component = 'k3s' }, ($T0 - 3600)), @(@{ component = 'vault' }, ($T0 - 3600)))
        Assert 'OF12-4: [round 2] only the raw component label (k3s, vault) -> FAIL 0 series per exported_component' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] "${selBackup}: ${lblBackup}=k3s 0 series (expected exactly 1); ${lblBackup}=vault 0 series (expected exactly 1)")) ($x -join ' :: ')
        $x = P @(@(@{ component = 'metrics'; exported_component = 'k3s' }, ($T0 - 3600)), @(@{ component = 'metrics'; exported_component = 'vault' }, ($T0 - 7200)))
        Assert 'OF12-5: [round 2] live shape (component=metrics + exported_component) -> PASS' ((Test-Same $x[0] 'PASS') -and (Test-Same $x[1] "${selBackup}: ${lblBackup}=k3s 1 series, oldest 1.0 h; ${lblBackup}=vault 1 series, oldest 2.0 h (each exactly 1 series, < 26 h)")) ($x -join ' :: ')
    }
    Test-Case 'OF13' 'Test-SentryEvents: a JSON object (HTTP 200, not an array) is [env] even when it carries a request_id tag (B3); array -> judged; [] -> [gate] until T100' {
        $m = Mod 'Test-SentryEvents'
        $gt100 = { @{ lines = @('- [ ] T100 x'); error = $null } }
        $obj = '{"detail":"x","tags":[{"key":"request_id","value":"r"}]}' | ConvertFrom-Json -Depth 20 -NoEnumerate
        $arr1 = '[{"eventID":"a","tags":[{"key":"request_id","value":"r"}]}]' | ConvertFrom-Json -Depth 20 -NoEnumerate
        $arr0 = '[]' | ConvertFrom-Json -Depth 20 -NoEnumerate
        $x = @(& $m { param($o, $g) Test-SentryEvents $o 'o/p' 'T100' $g } $obj $gt100)
        Assert 'OF13-1: [B3] JSON object -> [env] FAIL' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] '[env] Sentry events response is not a JSON array')) ($x -join ' :: ')
        $x = @(& $m { param($o, $g) Test-SentryEvents $o 'o/p' 'T100' $g } $arr1 $gt100)
        Assert 'OF13-2: one event with request_id -> PASS' ((Test-Same $x[0] 'PASS') -and (Test-Same $x[1] 'o/p: 1 event(s) in the last 24 h, 1 with a request_id tag')) ($x -join ' :: ')
        $x = @(& $m { param($o, $g) Test-SentryEvents $o 'o/p' 'T100' $g } $arr0 $gt100)
        Assert 'OF13-3: [] -> [gate] until T100' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] '[gate] until T100 (0 events for o/p in the last 24 h; T100 unchecked in tasks.md)')) ($x -join ' :: ')
    }
    Test-Case 'OF14' 'Mask-Text: home path (both slash forms) -> ~ (B5), token -> <token>' {
        $m = Mod 'Mask-Text'
        $h = [string]$HOME
        $a = & $m { param($s) Mask-Text $s } ($h + '\obs-probe\x.json')
        $b = & $m { param($s) Mask-Text $s } ($h.Replace('\', '/') + '/obs-probe/x.json')
        $c = & $m { $script:secrets = @('tok-r1-synthetic'); try { Mask-Text 'a tok-r1-synthetic b' } finally { $script:secrets = @() } }
        # 실패 문구에 실제 홈 경로를 싣지 않는다(불리언만)
        Assert 'OF14-1: [B5] home path with backslashes -> ~' (Test-Same $a '~\obs-probe\x.json') "masked=$(Test-Same $a '~\obs-probe\x.json')"
        Assert 'OF14-2: [B5] home path with forward slashes -> ~' (Test-Same $b '~/obs-probe/x.json') "masked=$(Test-Same $b '~/obs-probe/x.json')"
        Assert 'OF14-3: token -> <token>' (Test-Same $c 'a <token> b') "got [$c]"
    }
    Test-Case 'OF15' 'Remove-WithRetry: a temp file that survives 3 delete attempts -> one note line naming the file, no content (L7); a removable file -> silent' {
        $m = Mod 'Remove-WithRetry'
        $d = New-Fixture (New-Routes)
        $p = Join-Path $d 'tmp\observability-r1-locked-out.json'
        [IO.File]::WriteAllText($p, 'R1-LOCKED-CONTENT-MARKER', $utf8)
        $fs = [IO.File]::Open($p, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::None)
        $out = @()
        try { $out = @(& $m { param($x) Remove-WithRetry @($x) } $p 6>&1 | ForEach-Object { "$_" }) } finally { $fs.Dispose() }
        $notes = @($out | Where-Object { $_.StartsWith('note: could not remove temp file ', [StringComparison]::Ordinal) })
        Assert 'OF15-1: [L7] locked file -> exactly one note line naming it, without its content' ($notes.Count -eq 1 -and (Has-Text $notes[0] 'observability-r1-locked-out.json') -and (Has-Text $notes[0] 'after 3 attempts') -and -not (Has-Text $notes[0] 'R1-LOCKED-CONTENT-MARKER')) "notes=$($notes.Count) out=[$((@($out | ForEach-Object { $_ -replace [regex]::Escape([string]$HOME), '~' })) -join ' || ')]"
        $out2 = @(& $m { param($x) Remove-WithRetry @($x) } $p 6>&1 | ForEach-Object { "$_" })
        Assert 'OF15-2: unlocked -> removed, no note' ($out2.Count -eq 0 -and -not (Test-Path -LiteralPath $p)) "out=$($out2.Count) exists=$(Test-Path -LiteralPath $p)"
    }
    Test-Case 'OF16' 'Test-OutboxPresent (H2a): outbox_pending and outbox_dead_total each >= 1 series; any empty -> [gate] until T098 naming it; query error -> FAIL' {
        $m = Mod 'Test-OutboxPresent'
        $con = & (Mod 'Get-ObservabilityContract') { Get-ObservabilityContract }
        function O($pend, $dead) { return @(& $m { param($b, $cc, $g) Test-OutboxPresent $b $cc 'T098' $g } @{ outbox_pending = $pend; outbox_dead_total = $dead } $con $gt098) }
        $x = O (QR @(, @($null, 2))) (QR @(, @($null, 2)))
        Assert 'OF16-1: both present -> PASS' ((Test-Same $x[0] 'PASS') -and (Test-Same $x[1] (Want-Pass 'prom-8'))) ($x -join ' :: ')
        $x = O (QR @(, @($null, 2))) (QEmpty)
        Assert 'OF16-2: outbox_dead_total empty -> [gate] naming it' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] '[gate] until T098 (0 series for outbox_dead_total; T098 unchecked in tasks.md)')) ($x -join ' :: ')
        $x = O (QEmpty) (QEmpty)
        Assert 'OF16-3: both empty -> [gate] naming both' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] '[gate] until T098 (0 series for outbox_pending and outbox_dead_total; T098 unchecked in tasks.md)')) ($x -join ' :: ')
        $x = O (QR @(, @($null, 2))) @{ ok = $false; series = @(); error = '[env] boom' }
        Assert 'OF16-4: query error -> FAIL naming the metric' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] 'outbox_dead_total: [env] boom')) ($x -join ' :: ')
    }
    Test-Case 'OF17' 'Test-NodeAllocatable (L8): exactly 2 series on 2 distinct nodes (a duplicate scrape of one node is not two nodes)' {
        $m = Mod 'Test-NodeAllocatable'
        $con = & (Mod 'Get-ObservabilityContract') { Get-ObservabilityContract }
        function A($s, $n) { return @(& $m { param($a, $b, $cc, $g) Test-NodeAllocatable $a $b $cc 'T098' $g } $s $n $con $gt098) }
        $two = QR @(, @($null, 2))
        $x = A $two $two
        Assert 'OF17-1: 2 series on 2 nodes -> PASS' ((Test-Same $x[0] 'PASS') -and (Test-Same $x[1] (Want-Pass 'prom-1'))) ($x -join ' :: ')
        $x = A $two (QR @(, @($null, 1)))
        Assert 'OF17-2: [L8] 2 series on 1 node -> FAIL' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] "${selAlloc}: 2 series on 1 distinct node(s) (expected exactly 2 series on 2 distinct nodes -- one per node)")) ($x -join ' :: ')
        $x = A $two (QEmpty)
        Assert 'OF17-3: no node label -> 0 distinct nodes -> FAIL' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] "${selAlloc}: 2 series on 0 distinct node(s) (expected exactly 2 series on 2 distinct nodes -- one per node)")) ($x -join ' :: ')
        $x = A (QEmpty) (QEmpty)
        Assert 'OF17-4: no series -> [gate] until T098' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] "[gate] until T098 (0 series for $selAlloc; T098 unchecked in tasks.md)")) ($x -join ' :: ')
    }
    Test-Case 'OF18' 'Resolve-DataSourcesFromSettings (M2): .datasources[<name>].uid from GET /api/frontend/settings; missing map / missing name / unusable uid -> [env] per key' {
        $m = Mod 'Resolve-DataSourcesFromSettings'
        $names = [ordered]@{ prom = 'grafanacloud-joshuatech-prom'; logs = 'grafanacloud-joshuatech-logs'; traces = 'grafanacloud-joshuatech-traces'; usage = 'grafanacloud-usage' }
        $x = & $m { param($o, $n) Resolve-DataSourcesFromSettings $o $n } (Obj (Settings)) $names
        Assert 'OF18-1: all four resolved' ((Test-Same $x['prom'].uid 'uid-prom') -and (Test-Same $x['logs'].uid 'uid-logs') -and (Test-Same $x['traces'].uid 'uid-traces') -and (Test-Same $x['usage'].uid 'uid-usage') -and @($x.Values | Where-Object { $null -ne $_.error }).Count -eq 0) "prom=$($x['prom'].uid) logs=$($x['logs'].uid) traces=$($x['traces'].uid) usage=$($x['usage'].uid)"
        $y = & $m { param($o, $n) Resolve-DataSourcesFromSettings $o $n } (Obj (Settings 'stacks-1' $false)) $names
        Assert 'OF18-2: no datasources map -> [env] for each key' (@($y.Values | Where-Object { Test-Same $_.error '[env] GET /api/frontend/settings has no datasources map' }).Count -eq 4) "errors=[$((@($y.Values | ForEach-Object { $_.error })) -join ' | ')]"
        $doc = Obj (Settings); $doc.datasources.PSObject.Properties.Remove('grafanacloud-usage'); $doc.datasources.'grafanacloud-joshuatech-prom'.uid = '../x'
        $z = & $m { param($o, $n) Resolve-DataSourcesFromSettings $o $n } $doc $names
        Assert 'OF18-3: missing name and unusable uid -> [env] naming the data source' ((Test-Same $z['usage'].error '[env] data source grafanacloud-usage not in GET /api/frontend/settings') -and (Test-Same $z['prom'].error '[env] data source grafanacloud-joshuatech-prom has an unusable uid in GET /api/frontend/settings (expected [A-Za-z0-9_-]{1,64})') -and (Test-Same $z['logs'].uid 'uid-logs')) "usage=[$($z['usage'].error)] prom=[$($z['prom'].error)]"
    }
    Test-Case 'OF19' 'Test-CnpgBackup (T096 round 2, DJ-T096-1): the in-use metric decides; the live round 2 values (in-core 0, plugin 10.2 h) PASS with the plugin metric in use and FAIL with the switch hint with in-core in use; both stale -> plain FAIL; both empty -> [gate]; a metric outside the two -> FAIL' {
        $m = Mod 'Test-CnpgBackup'
        $con = & (Mod 'Get-ObservabilityContract') { Get-ObservabilityContract }
        function C($inUse, $cn, $bm) { return @(& $m { param($b, $u, $cc, $g) Test-CnpgBackup $b $u $cc 'T098' $g } @{ $mCnpg = $cn; $mBarman = $bm } $inUse $con $gt098) }
        $zero = QR @(, @(@{ namespace = 'data'; pod = 'pg-main-1' }, 0))
        $b102 = QR @(, @(@{ namespace = 'data'; pod = 'pg-main-1' }, ($T0 - 36720)))
        $b26 = QR @(, @(@{ namespace = 'data'; pod = 'pg-main-1' }, ($T0 - 93600)))
        $x = C $mBarman $zero $b102
        Assert 'OF19-1: plugin metric in use, live round 2 values -> PASS (in-core 0 recorded)' ((Test-Same $x[0] 'PASS') -and (Test-Same $x[1] "CnpgBackupStale uses ${mBarman}: 1 series, oldest 10.2 h; ${mCnpg}: 1 series, 1 with value 0 (no backup recorded) (recorded -- VD-T098-l) -- the in-use metric is < 26 h old")) ($x -join ' :: ')
        $x = C $mCnpg $zero $b102
        Assert 'OF19-2: in-core in use, live round 2 values -> FAIL = the live round 2 line (switch hint)' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] $liveRound2Prom11)) ($x -join ' :: ')
        $x = C $mBarman $zero $b26
        Assert 'OF19-3: plugin metric 26.0 h, in-core 0 -> plain FAIL (no switch hint)' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] "CnpgBackupStale uses ${mBarman}: 1 series, oldest 26.0 h; ${mCnpg}: 1 series, 1 with value 0 (no backup recorded) (recorded -- VD-T098-l) -- the in-use metric must have >= 1 series, every value > 0 and < 26 h old")) ($x -join ' :: ')
        $x = C $mBarman (QEmpty) (QEmpty)
        Assert 'OF19-4: both empty -> [gate] until T098 naming both (contract order)' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] "[gate] until T098 (0 series for $mCnpg and $mBarman; T098 unchecked in tasks.md)")) ($x -join ' :: ')
        $x = C 'up' $zero $b102
        Assert 'OF19-5: a metric outside the two -> FAIL naming both' ((Test-Same $x[0] 'FAIL') -and (Test-Same $x[1] "CnpgBackupStale metric 'up' is not one of $mCnpg, $mBarman")) ($x -join ' :: ')
    }

    # ================= 정적 드리프트 =================
    $con = $null
    try { $con = & (Mod 'Get-ObservabilityContract') { Get-ObservabilityContract } } catch { Write-Host "NOTE: contract unavailable: $($_.Exception.Message)" }
    function Read-Repo([string]$rel) { return [IO.File]::ReadAllText((Join-Path $repo $rel), $utf8) }
    function Get-PlanAlertNames([string]$planText) {
        $lines = [string[]]($planText -split "\r?\n")
        $headers = @(for ($i = 0; $i -lt $lines.Count; $i++) { if (Test-Same $lines[$i].Trim() '| 지표 | 알림 규칙 | 조건 |') { $i } })
        if ($headers.Count -ne 1) { return @("<plan header count $($headers.Count)>") }
        $names = @()
        for ($i = $headers[0] + 2; $i -lt $lines.Count; $i++) {
            $t = $lines[$i].Trim()
            if (-not $t.StartsWith('|', [StringComparison]::Ordinal)) { break }
            $m = [regex]::Match($t, '^\|[^`|]*\|\s*`(?<name>[A-Za-z]+)`\s*\|')
            $names += $(if ($m.Success) { $m.Groups['name'].Value } else { '<unparsed>' })
        }
        return $names
    }
    $realRules = Read-Repo 'infra/grafana/alert-rules.json' | ConvertFrom-Json -Depth 20

    Test-Case 'OS01' 'rule names: contract (13, tasks.md order) = infra/grafana/alert-rules.json = plan §Observability table' {
        if ($null -eq $con) { throw 'contract unavailable' }
        $json = @($realRules.rules | ForEach-Object { [string]$_.name })
        $plan = @(Get-PlanAlertNames (Read-Repo 'specs/003-platform-foundation/plan.md'))
        Assert 'OS01-1: contract = alert-rules.json' (Test-SeqEqual $con.RuleNames $json) "contract=[$($con.RuleNames -join ',')] json=[$($json -join ',')]"
        Assert 'OS01-2: contract = plan table' (Test-SeqEqual $con.RuleNames $plan) "plan=[$($plan -join ',')]"
        Assert 'OS01-3: 13 names, this harness agrees' ($con.RuleNames.Count -eq 13 -and (Test-SeqEqual $con.RuleNames $ruleNames)) "n=$($con.RuleNames.Count)"
    }
    Test-Case 'OS02' 'absent() inputs: Get-AbsentSelectors(real alert-rules.json) = the six absent(...) arguments of the MetricsAbsent expression' {
        $x = & (Mod 'Get-AbsentSelectors') { param($d) Get-AbsentSelectors $d } $realRules
        $expr = [string](@($realRules.rules | Where-Object { Test-Same $_.name 'MetricsAbsent' })[0].expr)
        $raw = @([regex]::Matches($expr, 'absent\((?<s>[^()]*)\)') | ForEach-Object { $_.Groups['s'].Value })
        Assert 'OS02-1: derived = expression, 6' ($x.ok -and $raw.Count -eq 6 -and (Test-SeqEqual $x.selectors $raw)) "derived=[$($x.selectors -join ',')] raw=[$($raw -join ',')] err=$($x.error)"
        Assert 'OS02-2: this harness agrees' (Test-SeqEqual $raw $absentSels) "raw=[$($raw -join ',')]"
        $cn = & (Mod 'Get-CnpgAlertMetric') { param($d) Get-CnpgAlertMetric $d } $realRules
        # T096 회차 2 보정 2026-12-23(DJ-T096-1 적용): 쓰는 지표 = 플러그인 지표 · 그 지표가 MetricsAbsent 입력 4/6이다(부재 감시가 알림이 쓰는 지표를 본다)
        Assert 'OS02-3: CnpgBackupStale metric = the barman-cloud plugin metric (DJ-T096-1 applied), one of the two recorded CNPG metrics' ($cn.ok -and (In-Set $con.CnpgMetrics $cn.metric) -and (Test-Same $cn.metric $mBarman) -and (Test-SeqEqual $con.CnpgMetrics @($mCnpg, $mBarman))) "metric=$($cn.metric) err=$($cn.error)"
        Assert 'OS02-4: MetricsAbsent input 4/6 = the CnpgBackupStale metric (no absent() input names the in-core metric)' ($x.ok -and $cn.ok -and (Test-Same ([string]$x.selectors[3]) $cn.metric) -and @($x.selectors | Where-Object { Test-Same $_ $mCnpg }).Count -eq 0) "input4=$(if ($x.ok) { $x.selectors[3] }) metric=$($cn.metric)"
    }
    Test-Case 'OS03' 'runbook_url: contract prefix = variables.tf runbook_base_url default + the alert-rules.json relative path; each relative path = #kebab(name)' {
        $vars = Read-Repo 'infra/grafana/variables.tf'
        $m = [regex]::Match($vars, '(?s)variable "runbook_base_url" \{.*?default\s*=\s*"(?<d>[^"]+)"')
        $rels = @($realRules.rules | ForEach-Object { [string]$_.runbook_url })
        $bad = @($realRules.rules | Where-Object { -not (Test-Same ([string]$_.runbook_url) ('docs/runbooks/incident-response.md#' + (Kebab ([string]$_.name)))) } | ForEach-Object { $_.name })
        Assert 'OS03-1: prefix = base default + docs/runbooks/incident-response.md#' ($m.Success -and (Test-Same $con.RunbookPrefix ($m.Groups['d'].Value + 'docs/runbooks/incident-response.md#')) -and (Test-Same $con.RunbookPrefix $prefix)) "contract=[$($con.RunbookPrefix)] base=[$($m.Groups['d'].Value)]"
        Assert 'OS03-2: alert-rules.json runbook_url = docs/runbooks/incident-response.md#kebab(name)' ($rels.Count -eq 13 -and $bad.Count -eq 0) "bad=[$($bad -join ',')]"
    }
    Test-Case 'OS04' 'node_uname join queries 1-3 = infra/grafana/README.md 「라이브 실측(T096 인계)」 items 1-3 (backticked, verbatim)' {
        $readme = Read-Repo 'infra/grafana/README.md'
        $sec = [regex]::Match($readme, '(?ms)^## 라이브 실측\(T096 인계\)\s*$(?<b>.*?)^## ')
        $items = @(for ($i = 1; $i -le 3; $i++) { $mm = [regex]::Match($sec.Groups['b'].Value, "(?m)^$i\. ``(?<q>[^``]+)``"); if ($mm.Success) { $mm.Groups['q'].Value } else { "<item $i missing>" } })
        Assert 'OS04-1: contract JoinQueries = README items 1-3' ($sec.Success -and (Test-SeqEqual $con.JoinQueries $items) -and (Test-SeqEqual $con.JoinQueries $joinQ)) "readme=[$($items -join ' || ')] contract=[$($con.JoinQueries -join ' || ')]"
        $rule = [string](@($realRules.rules | Where-Object { Test-Same $_.name 'NodeMemoryHigh' })[0].expr)
        Assert 'OS04-2: NodeMemoryHigh joins on the same node names' ((Has-Text $rule 'node_uname_info{nodename=\"joshtech-api\"}') -or ((Has-Text $rule 'node_uname_info{nodename="joshtech-api"}') -and (Has-Text $rule 'node_uname_info{nodename="joshtech-cache"}'))) $rule
    }
    Test-Case 'OS05' 'ConvertTo-Kebab definition is byte-identical to tests/scripts/runbooks.tests.ps1 (and to this harness''s two regexes)' {
        $rx = '(?ms)^function ConvertTo-Kebab\(\[string\]\$name\) \{\r?\n.*?^\}'
        $mine = [regex]::Matches([IO.File]::ReadAllText($harnessPath, $utf8), $rx)
        $theirs = [regex]::Matches((Read-Repo 'tests/scripts/runbooks.tests.ps1'), $rx)
        Assert 'OS05-1: exactly one definition each, identical' ($mine.Count -eq 1 -and $theirs.Count -eq 1 -and (Test-Same $mine[0].Value $theirs[0].Value)) "defs: harness $($mine.Count), runbooks $($theirs.Count)"
    }
    Test-Case 'OS06' 'mute timing and rule group: contract = infra/grafana/alerting.tf (k3s-upgrade-window · sunday · 03:00-05:00 · Asia/Seoul · group jt-platform)' {
        $tf = Read-Repo 'infra/grafana/alerting.tf'
        $mt = [regex]::Match($tf, '(?s)resource "grafana_mute_timing" "upgrade_window" \{(?<b>.*?)\n\}')
        $b = $mt.Groups['b'].Value
        $ok = $mt.Success -and (Has-Text $b "name = `"$($con.MuteName)`"") -and (Has-Text $b "weekdays = [`"$($con.MuteWeekday)`"]") -and (Has-Text $b "location = `"$($con.MuteLocation)`"") -and
            (Has-Text $b "start = `"$($con.MuteStart)`"") -and (Has-Text $b "end   = `"$($con.MuteEnd)`"")
        Assert 'OS06-1: mute timing block' $ok "block=[$($b -replace '\s+', ' ')]"
        $rg = [regex]::Match($tf, '(?s)resource "grafana_rule_group" "platform" \{\s*name\s*=\s*"(?<n>[^"]+)"')
        Assert 'OS06-2: rule group name' ($rg.Success -and (Test-Same $rg.Groups['n'].Value $con.RuleGroup) -and (Test-Same $con.RuleGroup 'jt-platform')) "tf=$($rg.Groups['n'].Value) contract=$($con.RuleGroup)"
    }
    Test-Case 'OS07' 'GRAFANA_URL: contract pattern and default = infra/grafana/variables.tf grafana_url; prom data source name = prometheus_datasource_name default' {
        $vars = Read-Repo 'infra/grafana/variables.tf'
        $blk = [regex]::Match($vars, '(?s)variable "grafana_url" \{(?<b>.*?)\n\}').Groups['b'].Value
        $def = [regex]::Match($blk, 'default\s*=\s*"(?<d>[^"]+)"').Groups['d'].Value
        $rx = [regex]::Match($blk, 'regex\("(?<r>(?:[^"\\]|\\.)*)"').Groups['r'].Value.Replace('\\', '\')
        Assert 'OS07-1: pattern and default' ((Test-Same $con.GrafanaUrlPattern $rx) -and (Test-Same $con.GrafanaUrlDefault $def)) "tf=[$rx] [$def] contract=[$($con.GrafanaUrlPattern)] [$($con.GrafanaUrlDefault)]"
        $pd = [regex]::Match($vars, '(?s)variable "prometheus_datasource_name" \{.*?default\s*=\s*"(?<d>[^"]+)"').Groups['d'].Value
        $stack = [regex]::Match($def, '\Ahttps://(?<s>[a-z0-9-]+)\.grafana\.net/\z').Groups['s'].Value
        Assert 'OS07-2: grafanacloud-<stack>-prom = prometheus_datasource_name default' (Test-Same "grafanacloud-$stack-prom" $pd) "stack=$stack tf=$pd"
    }
    Test-Case 'OS08' 'owner tasks T098 · T099 · T100 each have exactly one task line in the real tasks.md; the T096 line carries the Loki selector and Tempo service name' {
        $tl = @((Read-Repo 'specs/003-platform-foundation/tasks.md') -split "\r?\n")
        $m = Mod 'Get-TaskLineState'
        $bad = @()
        foreach ($t in @($con.Owners.Values | Sort-Object -Unique)) { $s = & $m { param($l, $t) Get-TaskLineState $l $t } $tl $t; if ($null -ne $s.error) { $bad += "${t}: $($s.error)" } }
        Assert 'OS08-1: owner lines resolvable (exactly 1 each)' ($bad.Count -eq 0 -and (Test-SeqEqual @($con.Owners.Values | Sort-Object -Unique) @('T098', 'T099', 'T100'))) ($bad -join ' || ')
        $t096 = @($tl | Where-Object { $_.StartsWith('- [ ] T096 ', [StringComparison]::Ordinal) -or $_.StartsWith('- [X] T096 ', [StringComparison]::Ordinal) })
        Assert 'OS08-2: T096 text carries the Loki selector and service.name=identity-admin' ($t096.Count -eq 1 -and (Has-Text $t096[0] "``$($con.LokiSelector)``") -and (Has-Text $t096[0] 'service.name=identity-admin') -and (Test-Same $con.LokiSelector $lokiSel) -and (Test-Same $con.TempoQuery $tempoQ)) "contract loki=$($con.LokiSelector) tempo=$($con.TempoQuery)"
    }
    Test-Case 'OS09' 'quickstart US7 「(T096 보정 2026-12-15)」 paragraph (r1 H2b): names only what the script asserts, hands dashboards to T102 and the Cloudflare line to T097 workers-usage, gives the run command and the token cleanup' {
        $qs = @((Read-Repo 'specs/003-platform-foundation/quickstart.md') -split "\r?\n")
        $para = @($qs | Where-Object { $_.StartsWith('(T096 보정 2026-12-15)', [StringComparison]::Ordinal) })
        $t = if ($para.Count -eq 1) { [string]$para[0] } else { '' }
        # r2 N2: Cloudflare 줄의 일 요청 수 = T097 workers-usage(wu-1) · CPU p95 = T095(US5 E2E 대시보드 캡처) — T095가 문단에 있어야 한다
        $need = @('`pwsh -NoProfile -File tests/platform/observability.tests.ps1`', '`Remove-Item Env:GRAFANA_VIEWER_TOKEN, Env:SENTRY_READ_TOKEN`', 'T102', '`tests/platform/workers-usage.tests.ps1`', 'T095') + @($con.OutboxSelectors | ForEach-Object { "``$_``" })
        $missing = @($need | Where-Object { -not (Has-Text $t $_) })
        Assert 'OS09-1: exactly one paragraph; run command, cleanup, T102 · T097 workers-usage · T095 hand-offs and both outbox metrics present' ($para.Count -eq 1 -and $missing.Count -eq 0) "paragraphs=$($para.Count) missing=[$($missing -join ' | ')]"
        Assert 'OS09-2: the old overclaim 「위 조회는 … 단언한다」 is gone' (-not (Has-Text $t '위 조회는 `tests/platform/observability.tests.ps1`이 단언한다')) 'old overclaim sentence still present'
        $cleanup = $t.IndexOf('Remove-Item Env:GRAFANA_VIEWER_TOKEN', [StringComparison]::Ordinal); $run = $t.IndexOf('pwsh -NoProfile -File tests/platform/observability.tests.ps1', [StringComparison]::Ordinal)
        Assert 'OS09-3: the cleanup step comes after the run command' ($run -ge 0 -and $cleanup -gt $run) "run=$run cleanup=$cleanup"
        # T096 회차 2 보정 2026-12-23: 같은 문단이 prom-9 라벨(exported_component)과 CnpgBackupStale = 플러그인 지표를 표지와 함께 적는다
        $need4 = @('(T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9)', "``$($con.BackupLabel)``", "``$mBarman``")
        $miss4 = @($need4 | Where-Object { -not (Has-Text $t $_) })
        Assert 'OS09-4: [round 2] the paragraph carries the round-2 marker, the exported_component label and the plugin metric' ($para.Count -eq 1 -and $miss4.Count -eq 0) "missing=[$($miss4 -join ' | ')]"
    }
    Test-Case 'OS10' 'prom-9 label (T096 round 2): contract BackupLabel = exported_component = the PlatformBackupStale summary label = ''exported_'' + the label platform-backup.sh writes; BackupSelector = <metric>{<BackupLabel>=~"k3s|vault"}' {
        if ($null -eq $con) { throw 'contract unavailable' }
        $sum = [string](@($realRules.rules | Where-Object { Test-Same $_.name 'PlatformBackupStale' })[0].summary)
        $sumLabels = @([regex]::Matches($sum, '\{\{ \$labels\.(?<l>[A-Za-z_][A-Za-z0-9_]*) \}\}') | ForEach-Object { $_.Groups['l'].Value })
        $pb = Read-Repo 'infra/bootstrap/platform-backup.sh'
        $raw = @([regex]::Matches($pb, 'platform_backup_last_success_timestamp\{(?<l>[a-z_]+)="%s"\}') | ForEach-Object { $_.Groups['l'].Value } | Select-Object -Unique)
        $wantSel = 'platform_backup_last_success_timestamp{' + $con.BackupLabel + '=~"' + (@($con.BackupComponents) -join '|') + '"}'
        Assert 'OS10-1: contract BackupLabel = exported_component and BackupSelector is built from it' ((Test-Same $con.BackupLabel $lblBackup) -and (Test-Same $con.BackupSelector $wantSel) -and (Test-Same $con.BackupSelector $selBackup)) "label=$($con.BackupLabel) selector=$($con.BackupSelector)"
        Assert 'OS10-2: PlatformBackupStale summary uses exactly that label' ((Test-SeqEqual $sumLabels @($con.BackupLabel))) "summary labels=[$($sumLabels -join ',')]"
        Assert 'OS10-3: platform-backup.sh writes the raw label the ingest rename prefixes (exported_<raw>)' ($raw.Count -eq 1 -and (Test-Same $con.BackupLabel ('exported_' + $raw[0]))) "raw=[$($raw -join ',')]"
    }

    foreach ($o in $script:only) {
        if (@($script:known | Where-Object { Test-Same $_ $o }).Count -eq 0) { $script:fail++; Write-Host "FAIL filter -- unknown case id '$o' in OBSERVABILITY_HARNESS_TESTS_ONLY (known: $($script:known -join ','))" }
    }
} finally {
    Remove-Fixture
}

# ---------- 자기 점검: 실제 .kube · .cloudflared 목록이 그대로인가 ----------
$watchAfter = @(Get-WatchDirs | ForEach-Object { Get-DirSnapshot $_ })
$diffs = @()
for ($i = 0; $i -lt $script:watchBefore.Count; $i++) { foreach ($x in @(Compare-DirSnapshot $script:watchBefore[$i] $watchAfter[$i])) { $diffs += "$(Split-Path $script:watchBefore[$i].path -Leaf): $x" } }
Assert 'SELF-home: the real profile .kube and .cloudflared listings (names + times) are unchanged' ($diffs.Count -eq 0) ($diffs -join '; ')

Write-Host "elapsed: $([Math]::Round($script:sw.Elapsed.TotalSeconds, 1)) s"
$suffix = ''
if ($script:only.Count -gt 0) { $suffix += " (filtered: $($script:only -join ','))" }
if ($scriptOverride) { $suffix += " (script override: $([IO.Path]::GetFileName($harnessPath)))" }
Write-Host "`n$($script:pass) passed, $($script:fail) failed$suffix"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }
