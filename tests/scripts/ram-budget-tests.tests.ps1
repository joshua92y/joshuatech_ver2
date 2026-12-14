# tests/platform/ram-budget.tests.ps1 하네스 단위 테스트(T097 — 노드 RAM 예산 · 상위 pod 5 · requests 합계 · 배치 단언 · OCI svc-verify 비용/예산).
# Run: pwsh -NoProfile -File tests/scripts/ram-budget-tests.tests.ps1
# Exit 0 = all pass, 1 = failures. 외부 테스트 프레임워크 없음(tests/scripts/cluster-tests.tests.ps1 · data-tests.tests.ps1과 같은 구조).
# 배치 이유: 러너 tests/platform/run-platform-tests.ps1은 자기 폴더의 *.tests.ps1을 발견·실행하므로 이 파일은 tests/scripts/에 둔다.
#
# 무엇을 지키나(tasks.md T097 · spec SC-005 · SC-009 · plan A14 · A12 자격 매트릭스):
#   - kubectl top nodes 표본(러너 모드 1회 · -Measure 3회, 간격 기본 600 s — 시험용 손잡이 RAM_BUDGET_TESTS_INTERVAL_SEC로만 줄인다)의 Mi를
#     ÷ 1024 해 GiB로 환산하고 노드 A(role=platform) ≤ 9 GiB · 노드 B(role=data) ≤ 8 GiB를 표본마다 판정한다(경계 = 같음은 통과).
#   - 상위 pod 5개(표본 최대값 순) · 노드별 memory requests 합계(kube_pod_container_resource_requests와 같은 정의를 API에서 계산 ·
#     네이티브 사이드카는 따로) · 배치 단언(cert-manager 3 · CNPG operator · barman-cloud 플러그인 Deployment의 pod = 노드 B · 템플릿 nodeSelector role=data).
#   - OCI(svc-verify 세션 · 운영자 자격): JT_OCI_TENANCY_OCID가 없거나 oci CLI가 없거나 세션이 없거나 만료됐으면 SKIP(PASS 아님) ·
#     형식이 틀린 테넌시는 FAIL · 세션 검사의 그 밖의 실패(사용법 오류 exit 2 · 프로필 없음 · 시작 실패 · 시간 초과)는 [env] FAIL(리뷰 F4) ·
#     그 밖의 조회 실패 · 기준 위반은 FAIL. 호출 인자는 읽기 전용 넷뿐이다.
#   - -Measure에서 시험용 간격 손잡이가 적용되면 ram-0은 FAIL이다(줄인 간격은 SC-005 증거가 아니다 — 리뷰 F2).
#   - -Measure의 표본 대기는 Wait-UntilDue뿐이다(리뷰 N1): 잠이 일찍 깨도(Windows 타이머 해상도 — 실측 −10.9 ms) 시계를 다시 읽고 다시 자서
#     표본 시작 ≥ 앞 시작 + 간격이다(F16 — 주입한 가짜 시계 · 잠 + 하네스 파일 AST, C02-3 — 허용 오차 없는 1 s 간격).
#   - ram-report.md는 -Measure이고 노드 표본이 전부 있을 때만 쓴다(실패면 이전 파일을 그대로 둔다). 하네스 실행은 픽스처 사본 경로에만 쓴다 —
#     실제 specs/003-platform-foundation/ram-report.md는 이 하네스 실행 전후로 바뀌지 않는다(마지막 단언).
#   - report-0(리뷰 F1 — T101 산출물): 커밋된 ram-report.md가 SC-005 측정(제목 · 표본 3 · 간격 ≥ 600 s · 손잡이 배너 없음)이면 PASS(과제 상태를
#     보지 않는다). 없거나 어긋나면 tasks.md의 T101 줄을 보고 미체크면 `FAIL report-0: [gate] until T101 (…; T101 unchecked in tasks.md)`(실패로
#     센다 — identity.tests.ps1의 [gate]와 같다), 체크면 `T101 is checked in tasks.md but …` FAIL, tasks.md 문제면 FAIL.
#   - 클러스터 게이트(리뷰 F3): kubectl 없음 · KUBECONFIG 경로 목록 · 파일 없음 · 미설정은 gate-1/2 FAIL + kubectl 호출 0 + 클러스터 단언 전부
#     'cluster unavailable (…)' FAIL.
#   - 모든 kubectl 호출은 읽기 전용(get · top · auth whoami) + --kubeconfig 픽스처 명시 + --request-timeout=30s, 응답표 밖 호출 0,
#     출력에 픽스처 kubeconfig 경로 · 픽스처 경로 · 테넌시 OCID · 예산 OCID가 없다, 픽스처 tmp/에 잔존 파일 0.
#
# 방식 1 — E2E 케이스(C*): 케이스마다 임시 픽스처(%TEMP%/ramtest-<guid>)에
#     하네스 사본  repo/tests/platform/ram-budget.tests.ps1  (RAM_BUDGET_HARNESS_SCRIPT가 있으면 그 파일의 사본)
#     보고 경로   repo/specs/003-platform-foundation/ram-report.md — 사본의 기본 경로($PSScriptRoot/../../specs/…)가 픽스처 안을 가리킨다
#                 (기본 = 유효한 보고 픽스처 · 케이스가 없음 · 손잡이 보고 · 이전 파일을 고른다).
#     과제 목록   repo/specs/003-platform-foundation/tasks.md — T101 줄 하나(기본 체크 · 케이스가 미체크 · 없음 · 둘 · 파일 없음을 고른다).
#     가짜 kubectl bin/kubectl.cmd 심 → bin/fake-kubectl.ps1 · 응답표 responses.tsv + resp/ (같은 key 여러 줄 = 호출 순서대로 하나씩 · 남으면 마지막 줄)
#     가짜 oci     bin/oci.cmd 심 → bin/fake-oci.ps1 · 응답표 oci-responses.tsv + oci-resp/ (key = 전역 옵션을 뗀 명령 단어) · 기록 oci-calls.log
#     홈         home/ — 자식의 HOME · USERPROFILE · APPDATA · LOCALAPPDATA를 여기로 돌린다(운영자의 실제 홈 · ~/.oci · ~/.kube에 닿지 않는다).
#   를 만들고 사본을 자식 pwsh로 실행한다(KUBECONFIG = 더미 파일, TMP/TEMP = 픽스처 tmp/, 실행마다 시간 상한).
#   자식 PATH = 픽스처 bin + 지금 PATH에서 kubectl.* · oci.* · curl.* 파일이 있는 디렉터리를 뺀 나머지 — 실제 kubectl · oci(svc-verify 세션) · curl에
#   닿지 않는다. 실행마다 자식 PATH에서 처음 찾히는 kubectl · oci가 픽스처 심인지(심을 두지 않는 케이스는 그 명령이 없는지) 확인하고 아니면 실행하지 않는다.
# 방식 2 — 함수 케이스(F*): 하네스 파일을 AST로 읽어 최상위 함수 정의만 동적 모듈에 넣고(최상위 문장은 실행하지 않는다) 순수 함수를 표로 시험한다.
#
# 환경 변수:
#   RAM_BUDGET_HARNESS_SCRIPT      시험할 하네스(기본 tests/platform/ram-budget.tests.ps1) — 변이 시험용. 설정되면 요약 줄 끝에
#                                  ' (script override: <파일 이름>)'이 붙어 run-all의 'N passed, 0 failed' 판정을 통과하지 못한다.
#   RAM_BUDGET_HARNESS_TESTS_ONLY  쉼표로 나눈 케이스 ID(예: C01,F03)만 실행한다. 요약 줄 끝에 ' (filtered: …)'가 붙는다. 모르는 ID는 FAIL.
# 실행 시간: E2E 케이스 하나에 가짜 kubectl 0–10번 + 가짜 oci 0–4번(호출마다 cmd + pwsh 하나 — 0.4–0.6초) → 케이스당 약 3–10초, 전체 약 3–4분.
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$scriptOverride = -not [string]::IsNullOrEmpty($env:RAM_BUDGET_HARNESS_SCRIPT)
$harnessPath = if ($scriptOverride) { $env:RAM_BUDGET_HARNESS_SCRIPT } else { Join-Path $repo 'tests/platform/ram-budget.tests.ps1' }
$realReport = Join-Path $repo 'specs/003-platform-foundation/ram-report.md'
$expectedUser = 'system:serviceaccount:kube-system:agent-view'
$tenancy = 'ocid1.tenancy.oc1..t097synthetictenancy'
$budgetId = 'ocid1.budget.oc1.t097synthetic.budget'
$nodeA = 'jt-node-a'
$nodeB = 'jt-node-b'
$sep = [IO.Path]::PathSeparator
$script:pass = 0
$script:fail = 0
$script:fixtures = @()
$script:known = @()
$script:only = @()
if (-not [string]::IsNullOrWhiteSpace($env:RAM_BUDGET_HARNESS_TESTS_ONLY)) {
    $script:only = @($env:RAM_BUDGET_HARNESS_TESTS_ONLY.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_.Length -gt 0 })
}
$script:sw = [Diagnostics.Stopwatch]::StartNew()

function Assert([string]$name, [bool]$cond, [string]$detail) {
    if ($cond) { $script:pass++; Write-Host "PASS $name" }
    else { $script:fail++; Write-Host "FAIL $name -- $detail" }
}
# 내용 비교는 ordinal로만 한다(-ceq는 문화권 비교라 무시 가능 문자를 건너뛴다).
function Test-Same([string]$a, [string]$b) { return [string]::Equals($a, $b, [StringComparison]::Ordinal) }
function Has-Text([string]$s, [string]$needle) { return ($null -ne $s -and $s.IndexOf($needle, [StringComparison]::Ordinal) -ge 0) }
function In-Set($arr, [string]$v) { foreach ($x in @($arr)) { if (Test-Same "$x" $v) { return $true } }; return $false }

# 케이스 격리 + 선택 실행. 한 케이스에서 예외가 나도 나머지는 계속 실행된다.
function Test-Case([string]$id, [string]$title, [scriptblock]$body) {
    $caseId = $id
    $script:known += $caseId
    if ($script:only.Count -gt 0 -and @($script:only | Where-Object { Test-Same $_ $caseId }).Count -eq 0) { return }
    Write-Host "-- ${caseId}: $title"
    $caseWatch = [Diagnostics.Stopwatch]::StartNew()
    try { . $body }
    catch { $script:fail++; Write-Host "FAIL $caseId -- unhandled $($_.Exception.GetType().Name): $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }
    Write-Host "   [$caseId took $($caseWatch.Elapsed.TotalSeconds.ToString('0.0', [Globalization.CultureInfo]::InvariantCulture))s]"
}

# ---------- 가짜 명령 공통: Windows 명령줄 나누기(심이 넘긴 %*를 CommandLineToArgvW 규칙으로) ----------
$splitCommandLine = @'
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
# 같은 key의 응답 줄이 여럿이면 호출 순서대로 하나씩(이 key의 이전 호출 수 = 기록 파일의 같은 key 줄 수), 다 쓰면 마지막 줄을 되풀이한다.
function Find-Response([string]$tsvPath, [string]$logPath, [int]$keyField, [string]$key, $utf8) {
    $prior = 0
    if ([IO.File]::Exists($logPath)) {
        foreach ($l in [IO.File]::ReadAllLines($logPath, $utf8)) {
            $f = $l.Split([char[]]@([char]9))
            if ($f.Count -gt $keyField -and [string]::Equals($f[$keyField], $key, [StringComparison]::Ordinal)) { $prior++ }
        }
    }
    $hits = [Collections.Generic.List[object]]::new()
    foreach ($row in [IO.File]::ReadAllLines($tsvPath, $utf8)) {
        $f = $row.Split([char[]]@([char]9), 3)
        if ($f.Count -eq 3 -and [string]::Equals($f[2], $key, [StringComparison]::Ordinal)) { $hits.Add($f) }
    }
    if ($hits.Count -eq 0) { return $null }
    return $hits[[Math]::Min($prior, $hits.Count - 1)]
}
'@

# ---------- 가짜 kubectl(픽스처 bin/fake-kubectl.ps1) ----------
$fakeKubectl = @'
# 가짜 kubectl(tests/scripts/ram-budget-tests.tests.ps1이 픽스처 bin/에 쓴다). 실제 클러스터에 닿지 않는다.
# 입력: ..\responses.tsv(줄 = 번호 TAB 종료코드 TAB key) + ..\resp\<번호>.out · <번호>.err
# 기록: ..\calls.log(줄 = served TAB 종료코드 TAB kubeconfig TAB request-timeout TAB key)
$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetDirectoryName($PSScriptRoot)
$utf8 = [Text.UTF8Encoding]::new($false)
try { [Console]::OutputEncoding = $utf8 } catch { }
'@ + "`n" + $splitCommandLine + @'

$argv = Split-CommandLine ([string]$env:FAKE_KUBECTL_ARGV)
$kc = $null; $rt = $null
$rest = [Collections.Generic.List[string]]::new()
foreach ($x in $argv) {
    if ($x.StartsWith('--kubeconfig=', [StringComparison]::Ordinal)) { $kc = $x.Substring(13); continue }
    if ($x.StartsWith('--request-timeout=', [StringComparison]::Ordinal)) { $rt = $x.Substring(18); continue }
    $rest.Add($x)
}
$key = $rest -join ' '
$logPath = [IO.Path]::Combine($root, 'calls.log')
$out = ''; $err = ''; $code = 1; $served = 'default'
$hit = Find-Response ([IO.Path]::Combine($root, 'responses.tsv')) $logPath 4 $key $utf8
if ($null -ne $hit) {
    $out = [IO.File]::ReadAllText([IO.Path]::Combine($root, 'resp', "$($hit[0]).out"), $utf8)
    $err = [IO.File]::ReadAllText([IO.Path]::Combine($root, 'resp', "$($hit[0]).err"), $utf8)
    $code = [int]$hit[1]; $served = 'fixture'
} else { $err = "fake-kubectl: no fixture response for: $key" }
$line = "$served`t$code`t$kc`t$rt`t$key"
for ($i = 0; $i -lt 40; $i++) { try { [IO.File]::AppendAllText($logPath, $line + "`n", $utf8); break } catch { [Threading.Thread]::Sleep(25) } }
if (-not [string]::IsNullOrEmpty($err)) { [Console]::Error.WriteLine($err) }
if (-not [string]::IsNullOrEmpty($out)) { [Console]::Out.Write($out) }
exit $code
'@

# ---------- 가짜 oci(픽스처 bin/fake-oci.ps1) ----------
# 모듈 cmdlet을 쓰지 않는다(.NET만): 하네스가 oci 자식의 PSModulePath에서 pwsh 7 모듈 경로를 빼므로 cmdlet 자동 적재에 기대지 않는다.
$fakeOci = @'
# 가짜 oci(tests/scripts/ram-budget-tests.tests.ps1이 픽스처 bin/에 쓴다). 실제 OCI · svc-verify 세션에 닿지 않는다.
# key = 전역 옵션(--profile · --auth · --config-file · --region과 그 값)을 뗀 뒤 첫 옵션 앞까지의 명령 단어(예: 'budgets budget budget list').
# 입력: ..\oci-responses.tsv(줄 = 번호 TAB 종료코드 TAB key) + ..\oci-resp\<번호>.out · .err   기록: ..\oci-calls.log(줄 = served TAB key TAB 인자들(0x1F로 이음))
$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetDirectoryName($PSScriptRoot)
$utf8 = [Text.UTF8Encoding]::new($false)
'@ + "`n" + $splitCommandLine + @'

$argv = Split-CommandLine ([string]$env:FAKE_OCI_ARGV)
$words = [Collections.Generic.List[string]]::new()
$i = 0
while ($i -lt $argv.Count) {
    $a = $argv[$i]
    if ([string]::Equals($a, '--profile', [StringComparison]::Ordinal) -or [string]::Equals($a, '--auth', [StringComparison]::Ordinal) -or
        [string]::Equals($a, '--config-file', [StringComparison]::Ordinal) -or [string]::Equals($a, '--region', [StringComparison]::Ordinal)) {
        if ($words.Count -gt 0) { break }
        $i += 2; continue
    }
    if ($a.StartsWith('-', [StringComparison]::Ordinal)) { break }
    $words.Add($a); $i++
}
$key = $words -join ' '
$logPath = [IO.Path]::Combine($root, 'oci-calls.log')
$out = ''; $err = ''; $code = 1; $served = 'default'
$hit = Find-Response ([IO.Path]::Combine($root, 'oci-responses.tsv')) $logPath 1 $key $utf8
if ($null -ne $hit) {
    $out = [IO.File]::ReadAllText([IO.Path]::Combine($root, 'oci-resp', "$($hit[0]).out"), $utf8)
    $err = [IO.File]::ReadAllText([IO.Path]::Combine($root, 'oci-resp', "$($hit[0]).err"), $utf8)
    $code = [int]$hit[1]; $served = 'fixture'
} else { $err = "fake-oci: no fixture response for: $key" }
$line = "$served`t$key`t" + ($argv -join [string][char]31)
for ($j = 0; $j -lt 40; $j++) { try { [IO.File]::AppendAllText($logPath, $line + "`n", $utf8); break } catch { [Threading.Thread]::Sleep(25) } }
if (-not [string]::IsNullOrEmpty($err)) { [Console]::Error.Write($err) }
if (-not [string]::IsNullOrEmpty($out)) { [Console]::Out.Write($out) }
exit $code
'@

# .cmd 심: CRLF, BOM 없음(@echo off가 1행이어야 한다). 받은 명령줄(%*)을 환경 변수로 넘기고 현재 pwsh로 가짜 스크립트를 실행해 종료 코드를 돌려준다.
$crlf = "`r`n"
function New-Shim([string]$envName, [string]$scriptName) {
    return (@(
            '@echo off'
            "set `"$envName=%*`""
            "`"$([Environment]::ProcessPath)`" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File `"%~dp0$scriptName`""
            'exit /b %ERRORLEVEL%'
        ) -join $crlf) + $crlf
}

# ---------- 자식 PATH(실제 kubectl · oci · curl을 가린다) ----------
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

# ---------- 응답 조각 ----------
function Json($o) { return (ConvertTo-Json -InputObject $o -Depth 30 -Compress) }
function R-Json($o) { return @{ out = (Json $o); err = ''; code = 0 } }
function R-Raw([string]$out) { return @{ out = $out; err = ''; code = 0 } }
function R-Err([string]$err, [int]$code = 1) { return @{ out = ''; err = $err; code = $code } }
function New-List([object[]]$items) { return [ordered]@{ apiVersion = 'v1'; kind = 'List'; items = @(@($items) | Where-Object { $null -ne $_ }) } }
function New-Node([string]$name, [string]$role) {
    return [ordered]@{ apiVersion = 'v1'; kind = 'Node'; metadata = [ordered]@{ name = $name; labels = [ordered]@{ 'kubernetes.io/hostname' = $name; role = $role } }
        status = [ordered]@{ conditions = @([ordered]@{ type = 'Ready'; status = 'True' }) } }
}
# 컨테이너 정의 = @(이름, memory request 또는 $null, restartPolicy 또는 $null)
function New-Container([object[]]$c) {
    $x = [ordered]@{ name = [string]$c[0]; resources = [ordered]@{} }
    if ($null -ne $c[1]) { $x.resources['requests'] = [ordered]@{ cpu = '10m'; memory = [string]$c[1] } }
    if ($c.Count -ge 3 -and $null -ne $c[2]) { $x['restartPolicy'] = [string]$c[2] }
    return $x
}
function New-Pod([string]$ns, [string]$name, [string]$node, [string]$phase, [object[]]$containers, [object[]]$inits = @(), $labels = $null) {
    $spec = [ordered]@{ containers = @(foreach ($c in $containers) { New-Container $c }) }
    if (@($inits).Count -gt 0) { $spec['initContainers'] = @(foreach ($c in $inits) { New-Container $c }) }
    if (-not [string]::IsNullOrEmpty($node)) { $spec['nodeName'] = $node }
    $meta = [ordered]@{ name = $name; namespace = $ns }
    if ($null -ne $labels) { $meta['labels'] = $labels }
    return [ordered]@{ apiVersion = 'v1'; kind = 'Pod'; metadata = $meta; spec = $spec; status = [ordered]@{ phase = $phase } }
}
function New-Deploy([string]$ns, [string]$name, $matchLabels, $nodeSelector, $matchExpressions = $null) {
    $sel = [ordered]@{ matchLabels = $matchLabels }
    if ($null -ne $matchExpressions) { $sel['matchExpressions'] = $matchExpressions }
    $tspec = [ordered]@{ containers = @([ordered]@{ name = 'main' }) }
    if ($null -ne $nodeSelector) { $tspec['nodeSelector'] = $nodeSelector }
    return [ordered]@{ apiVersion = 'apps/v1'; kind = 'Deployment'; metadata = [ordered]@{ name = $name; namespace = $ns }
        spec = [ordered]@{ replicas = 1; selector = $sel; template = [ordered]@{ metadata = [ordered]@{ labels = $matchLabels }; spec = $tspec } } }
}
function L-Cm([string]$component) { return [ordered]@{ 'app.kubernetes.io/name' = $(if (Test-Same $component 'controller') { 'cert-manager' } else { "$component" }); 'app.kubernetes.io/instance' = 'cert-manager'; 'app.kubernetes.io/component' = $component } }
function Top-NodesText([object[]]$rows) {
    $lines = @('NAME          CPU(cores)   CPU(%)   MEMORY(bytes)   MEMORY(%)')
    foreach ($r in $rows) { $lines += ('{0,-13} {1,-12} {2,-8} {3,-15} {4}' -f $r[0], '250m', '6%', $r[1], '50%') }
    return ($lines -join "`n") + "`n"
}
function Top-PodsText([object[]]$rows) {
    $lines = @('NAMESPACE      NAME                                       CPU(cores)   MEMORY(bytes)')
    foreach ($r in $rows) { $lines += ('{0,-14} {1,-42} {2,-12} {3}' -f $r[0], $r[1], '5m', $r[2]) }
    return ($lines -join "`n") + "`n"
}

# ---------- 기본 시나리오(라이브 모양 — 노드 A = jt-node-a(platform) · B = jt-node-b(data)) ----------
# 노드 표본(Mi): 1 = A 6267 · B 3012 / 2 = A 6349 · B 3050 / 3 = A 6328 · B 3001
$goodNodeMi = @(@(6267, 3012), @(6349, 3050), @(6328, 3001))
# pod top 표본(Mi) — 표본 최대값 순 상위 5 = kafka · authentik · pg-main · argocd · identity-admin-web(vault는 6위)
$goodPodTop = @(
    @('data', 'jt-kafka-dual-role-0', @(1500, 1510, 1490)),
    @('identity', 'authentik-server-7c9f8-x2k4p', @(700, 690, 720)),
    @('data', 'pg-main-1', @(410, 420, 415)),
    @('argocd', 'argocd-application-controller-0', @(300, 310, 305)),
    @('jt-dev', 'identity-admin-web-5f6d7-q8r9s', @(150, 160, 155)),
    @('vault', 'vault-0', @(120, 118, 121)),
    @('cert-manager', 'cert-manager-6b7d8-c1m2n', @(40, 41, 40))
)
function New-GoodPods {
    return @(
        # 노드 A: requests 2048 + 512 + 256 + 1024 + 256 = 4096Mi = 4.00 GiB (authentik의 둘째 컨테이너는 request 없음)
        (New-Pod 'data' 'jt-kafka-dual-role-0' $nodeA 'Running' @(, @('kafka', '2Gi')))
        (New-Pod 'argocd' 'argocd-application-controller-0' $nodeA 'Running' @(, @('application-controller', '512Mi')))
        (New-Pod 'vault' 'vault-0' $nodeA 'Running' @(, @('vault', '256Mi')))
        (New-Pod 'identity' 'authentik-server-7c9f8-x2k4p' $nodeA 'Running' @(@('server', '1Gi'), @('metrics', $null)))
        (New-Pod 'jt-dev' 'identity-admin-web-5f6d7-q8r9s' $nodeA 'Running' @(, @('web', '256Mi')))
        (New-Pod 'jt-dev' 'identity-admin-migrate-x7k2m' $nodeA 'Succeeded' @(, @('migrate', '256Mi')))   # 종료 pod — 세지 않는다
        # 노드 B: 64 + 64 + 32 + 200 + 100 + 2048 = 2508Mi = 2.45 GiB · 사이드카 128Mi = 0.13 GiB
        (New-Pod 'cert-manager' 'cert-manager-6b7d8-c1m2n' $nodeB 'Running' @(, @('cert-manager-controller', '64Mi')) @() (L-Cm 'controller'))
        (New-Pod 'cert-manager' 'cert-manager-cainjector-5d6e7-c3j4k' $nodeB 'Running' @(, @('cert-manager-cainjector', '64Mi')) @() (L-Cm 'cainjector'))
        (New-Pod 'cert-manager' 'cert-manager-webhook-7f8a9-w5h6k' $nodeB 'Running' @(, @('cert-manager-webhook', '32Mi')) @() (L-Cm 'webhook'))
        (New-Pod 'cnpg-system' 'cnpg-cloudnative-pg-6c5d4-o7p8q' $nodeB 'Running' @(, @('manager', '200Mi')) @() ([ordered]@{ 'app.kubernetes.io/name' = 'cloudnative-pg'; 'app.kubernetes.io/instance' = 'cnpg' }))
        (New-Pod 'cnpg-system' 'plugin-barman-cloud-8e9f0-b1c2d' $nodeB 'Running' @(, @('barman-cloud', '100Mi')) @() ([ordered]@{ 'app.kubernetes.io/name' = 'plugin-barman-cloud'; 'app.kubernetes.io/instance' = 'plugin-barman-cloud' }))
        (New-Pod 'data' 'pg-main-1' $nodeB 'Running' @(, @('postgres', '2Gi')) @(@('bootstrap-controller', $null), @('plugin-barman-cloud', '128Mi', 'Always')))
        (New-Pod 'data' 'old-job-p0q1r' $nodeB 'Failed' @(, @('job', '512Mi')))   # 종료 pod — 세지 않는다
        (New-Pod 'jt-prod' 'identity-admin-web-pending' '' 'Pending' @(, @('web', '256Mi')))   # 스케줄 전 — 어느 노드에도 넣지 않는다
    )
}
function New-GoodDeploys {
    return @(
        (New-Deploy 'cert-manager' 'cert-manager' (L-Cm 'controller') ([ordered]@{ 'kubernetes.io/os' = 'linux'; role = 'data' }))
        (New-Deploy 'cert-manager' 'cert-manager-cainjector' (L-Cm 'cainjector') ([ordered]@{ 'kubernetes.io/os' = 'linux'; role = 'data' }))
        (New-Deploy 'cert-manager' 'cert-manager-webhook' (L-Cm 'webhook') ([ordered]@{ 'kubernetes.io/os' = 'linux'; role = 'data' }))
        (New-Deploy 'cnpg-system' 'cnpg-cloudnative-pg' ([ordered]@{ 'app.kubernetes.io/name' = 'cloudnative-pg'; 'app.kubernetes.io/instance' = 'cnpg' }) ([ordered]@{ role = 'data' }))
        (New-Deploy 'cnpg-system' 'plugin-barman-cloud' ([ordered]@{ 'app.kubernetes.io/name' = 'plugin-barman-cloud'; 'app.kubernetes.io/instance' = 'plugin-barman-cloud' }) ([ordered]@{ role = 'data' }))
        (New-Deploy 'argocd' 'argocd-server' ([ordered]@{ 'app.kubernetes.io/name' = 'argocd-server' }) $null)   # 대상 밖 — 판정에 쓰지 않는다
    )
}
function Get-TopNodesResp([int]$i) { return R-Raw (Top-NodesText @(@($nodeA, "$($goodNodeMi[$i][0])Mi"), @($nodeB, "$($goodNodeMi[$i][1])Mi"))) }
function Get-TopPodsResp([int]$i) {
    $rows = @($goodPodTop | Sort-Object -Property @{ Expression = { [int]$_[2][$i] }; Descending = $true } | ForEach-Object { , @($_[0], $_[1], "$($_[2][$i])Mi") })
    return R-Raw (Top-PodsText $rows)
}
# kubectl 응답 = key → 응답 목록(같은 key의 n번째 호출 = n번째 응답)
function New-KubeResponses {
    $r = [ordered]@{}
    $r['auth whoami -o json'] = @(R-Json ([ordered]@{ apiVersion = 'authentication.k8s.io/v1'; kind = 'SelfSubjectReview'; status = [ordered]@{ userInfo = [ordered]@{ username = $expectedUser } } }))
    $r['get nodes -o json'] = @(R-Json (New-List @((New-Node $nodeA 'platform'), (New-Node $nodeB 'data'))))
    $r['top nodes'] = @((Get-TopNodesResp 0), (Get-TopNodesResp 1), (Get-TopNodesResp 2))
    $r['top pods -A --sort-by=memory'] = @((Get-TopPodsResp 0), (Get-TopPodsResp 1), (Get-TopPodsResp 2))
    $r['get pods -A -o json'] = @(R-Json (New-List (New-GoodPods)))
    $r['get deployments.apps -A -o json'] = @(R-Json (New-List (New-GoodDeploys)))
    return $r
}
# 조회 key 표. 이름이 $Qk · $Qo인 이유: PowerShell 변수 이름은 대소문자를 가리지 않아 $K · $O로 두면 케이스 본문의 $k · $o가 가린다.
$Qk = @{ whoami ='auth whoami -o json'; nodes = 'get nodes -o json'; topNodes = 'top nodes'; topPods = 'top pods -A --sort-by=memory'; pods = 'get pods -A -o json'; deploys = 'get deployments.apps -A -o json' }
$runnerSeq = @($Qk.whoami, $Qk.nodes, $Qk.topNodes, $Qk.topPods, $Qk.pods, $Qk.deploys)
$measureSeq = @($Qk.whoami, $Qk.nodes, $Qk.topNodes, $Qk.topPods, $Qk.topNodes, $Qk.topPods, $Qk.topNodes, $Qk.topPods, $Qk.pods, $Qk.deploys)

$Qo = @{ validate ='session validate'; usage = 'usage-api usage-summary request-summarized-usages'; budgets = 'budgets budget budget list'; rules = 'budgets budget alert-rule list' }
function New-UsageItems([object[]]$rows) { return [ordered]@{ data = [ordered]@{ 'group-by' = @('service'); items = @(foreach ($x in $rows) { [ordered]@{ service = $x[0]; currency = $x[1]; 'computed-amount' = $x[2]; 'time-usage-started' = 'fixture' } }) } } }
function New-Budget([object]$amount = 35, [string]$reset = 'MONTHLY', [string]$state = 'ACTIVE', [int]$rules = 4, [string]$id = $budgetId, [string]$name = 'joshuatech-budget') {
    return [ordered]@{ id = $id; 'display-name' = $name; amount = $amount; 'reset-period' = $reset; 'lifecycle-state' = $state; 'alert-rule-count' = $rules; 'target-type' = 'COMPARTMENT' }
}
function New-Rule([string]$type, $threshold, [string]$ttype = 'PERCENTAGE', [string]$state = 'ACTIVE') {
    return [ordered]@{ type = $type; threshold = $threshold; 'threshold-type' = $ttype; 'lifecycle-state' = $state; 'display-name' = "joshuatech-budget-$($type.ToLowerInvariant())-$threshold" }
}
$goodRules = @((New-Rule 'ACTUAL' 10), (New-Rule 'ACTUAL' 50), (New-Rule 'ACTUAL' 100), (New-Rule 'FORECAST' 100))
function New-OciResponses {
    $r = [ordered]@{}
    $r[$Qo.validate] = @(@{ out = ''; err = 'Session is valid until 2026-12-11 13:00:00'; code = 0 })
    $r[$Qo.usage] = @(R-Json (New-UsageItems @(@('Compute', 'SGD', 1.2345), @('Block Storage', 'SGD', 0.5), @('Object Storage', 'SGD', 0.01), @('Networking', 'SGD', 0))))
    $r[$Qo.budgets] = @(R-Json ([ordered]@{ data = @(New-Budget) }))
    $r[$Qo.rules] = @(R-Json ([ordered]@{ data = $goodRules }))
    return $r
}

# ---------- 커밋된 ram-report.md · tasks.md 픽스처(report-0 — 리뷰 F1) ----------
# 보고 본문: Format-Report와 같은 꼴의 줄(report-0이 보는 것 = 제목 · '- 표본:' 머리 · 손잡이 배너 · '표본 시각(UTC):' 줄). $times = Format-Utc 꼴.
function New-ReportText([string[]]$times, [int]$interval = 600, [bool]$knob = $false) {
    $L = [Collections.Generic.List[string]]::new()
    $L.Add('# RAM 실측 보고 — 003-platform-foundation (T097 · SC-005)'); $L.Add(''); $L.Add('> 자동 생성 — 하네스 픽스처'); $L.Add('')
    $L.Add("- 측정 시작(UTC): $($times[0])")
    $L.Add("- 표본: $($times.Count)회 · 간격 $interval s(``kubectl top nodes`` · ``kubectl top pods -A --sort-by=memory``)")
    $L.Add('- 단위: GiB = `kubectl top`의 Mi ÷ 1024 — 표는 소수 둘째 자리(반올림), 판정은 반올림 전 값')
    if ($knob) { $L.Add("- ⚠ 간격 재정의 ``RAM_BUDGET_TESTS_INTERVAL_SEC=$interval``(시험 하네스 전용) — SC-005 측정이 아니다. 이 보고로 T101을 판정하지 않는다.") }
    $L.Add(''); $L.Add('## 노드 사용 RAM'); $L.Add('')
    $L.Add("| A ``$nodeA`` | platform | 6.12 | 6.20 | 6.18 | 6.17 | 6.20 | ≤ 9 | PASS | 4.00 | 0.00 | ≈ 8.6 |")
    $L.Add('')
    $L.Add("표본 시각(UTC): $((@(for ($i = 0; $i -lt $times.Count; $i++) { "$($i + 1) = $($times[$i])" })) -join ' · ')")
    $L.Add('')
    return ($L -join "`n")
}
$validTimes = @('2026-12-20T03:00:00.000Z', '2026-12-20T03:10:00.250Z', '2026-12-20T03:20:00.500Z')
$validReport = New-ReportText $validTimes
$knobReport = New-ReportText @('2026-12-20T03:00:00.000Z', '2026-12-20T03:00:01.004Z', '2026-12-20T03:00:02.010Z') 1 $true
# tasks.md: $t101 = 'checked' | 'unchecked' | 'none'(T101 줄 없음) | 'dup'(두 줄). 'T1010' 줄은 T101로 세지 않아야 한다(머리 맞춤 규칙).
function New-TasksText([string]$t101) {
    $L = @('# Tasks (ram-budget harness fixture)', '', '- [X] T097 [P] [US7] fixture')
    switch ($t101) {
        'checked' { $L += '- [X] T101 [US7] fixture' }
        'unchecked' { $L += '- [ ] T101 [US7] fixture' }
        'dup' { $L += @('- [ ] T101 [US7] fixture', '- [X] T101 [US7] fixture') }
        'none' { }
        default { throw "unknown T101 fixture state '$t101'" }
    }
    $L += '- [X] T1010 [US7] fixture (a longer id is not T101)'
    return ($L -join "`n") + "`n"
}
$reportRel = 'specs/003-platform-foundation/ram-report.md'

# ---------- 픽스처 ----------
function Write-Table([string]$dir, [string]$tsvName, [string]$respDir, $responses) {
    $utf8 = [Text.UTF8Encoding]::new($false)
    $tsv = [Text.StringBuilder]::new(); $n = 0
    foreach ($k in @($responses.Keys)) {
        $ks = [string]$k
        if ($ks.IndexOf([char]9) -ge 0 -or $ks.IndexOf([char]10) -ge 0 -or $ks.IndexOf([char]13) -ge 0) { throw "fixture key contains a tab or a line break: $ks" }
        foreach ($v in @($responses[$k])) {
            $n++
            [IO.File]::WriteAllText((Join-Path $dir "$respDir/$n.out"), [string]$v.out, $utf8)
            [IO.File]::WriteAllText((Join-Path $dir "$respDir/$n.err"), [string]$v.err, $utf8)
            [void]$tsv.Append("$n`t$([int]$v.code)`t$ks`n")
        }
    }
    [IO.File]::WriteAllText((Join-Path $dir $tsvName), $tsv.ToString(), $utf8)
}
# $existingReport · $t101: 형식 없는 매개변수 — [string]으로 두면 $null이 ''로 바뀌어 늘 빈 파일이 생긴다.
#   $existingReport: 기본 = 유효한 보고($validReport — 호출 때 평가) · $null = 파일 없음 · 그 밖의 문자열 = 그 본문.
#   $t101: New-TasksText의 상태 · $null = tasks.md 없음.   $withKubectl: $false면 kubectl 심을 두지 않는다(자식 PATH에 kubectl 없음).
function New-Fixture($kube, $oci, [bool]$withOci = $true, $existingReport = $validReport, $t101 = 'checked', [bool]$withKubectl = $true) {
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('ramtest-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    $script:fixtures += $dir
    $utf8 = [Text.UTF8Encoding]::new($false)
    foreach ($sub in @('bin', 'tmp', 'resp', 'oci-resp', 'repo/tests/platform', 'repo/specs/003-platform-foundation', 'home/AppData/Roaming', 'home/AppData/Local')) { New-Item -ItemType Directory -Path (Join-Path $dir $sub) -Force | Out-Null }
    Write-Table $dir 'responses.tsv' 'resp' $kube
    Write-Table $dir 'oci-responses.tsv' 'oci-resp' $oci
    [IO.File]::WriteAllText((Join-Path $dir 'kubeconfig.yaml'), "apiVersion: v1`nkind: Config`n", $utf8)
    if ($withKubectl) {
        [IO.File]::WriteAllText((Join-Path $dir 'bin/kubectl.cmd'), (New-Shim 'FAKE_KUBECTL_ARGV' 'fake-kubectl.ps1'), $utf8)
        [IO.File]::WriteAllText((Join-Path $dir 'bin/fake-kubectl.ps1'), $fakeKubectl, $utf8)
    }
    if ($withOci) {
        [IO.File]::WriteAllText((Join-Path $dir 'bin/oci.cmd'), (New-Shim 'FAKE_OCI_ARGV' 'fake-oci.ps1'), $utf8)
        [IO.File]::WriteAllText((Join-Path $dir 'bin/fake-oci.ps1'), $fakeOci, $utf8)
    }
    if ($null -ne $existingReport) { [IO.File]::WriteAllText((Join-Path $dir 'repo/specs/003-platform-foundation/ram-report.md'), [string]$existingReport, $utf8) }
    if ($null -ne $t101) { [IO.File]::WriteAllText((Join-Path $dir 'repo/specs/003-platform-foundation/tasks.md'), (New-TasksText ([string]$t101)), $utf8) }
    if (Test-Path -LiteralPath $harnessPath -PathType Leaf) { Copy-Item -LiteralPath $harnessPath -Destination (Join-Path $dir 'repo/tests/platform/ram-budget.tests.ps1') }
    return $dir
}
function Remove-Fixture {
    foreach ($f in $script:fixtures) {
        $leaf = Split-Path $f -Leaf
        if (-not $leaf.StartsWith('ramtest-', [StringComparison]::Ordinal) -or -not (Test-Path -LiteralPath (Join-Path $f 'responses.tsv') -PathType Leaf)) {
            Write-Host "NOTE: not removing unrecognized fixture path $f"
            continue
        }
        for ($i = 0; $i -lt 5; $i++) {
            Remove-Item -LiteralPath $f -Recurse -Force -ErrorAction SilentlyContinue
            if (-not (Test-Path -LiteralPath $f)) { break }
            Start-Sleep -Milliseconds 400
        }
    }
    $script:fixtures = @()
}
function Get-ReportPath([string]$dir) { return (Join-Path $dir 'repo/specs/003-platform-foundation/ram-report.md') }

# 하네스 사본을 자식 pwsh로 실행한다. $envSet: 이름 → 값($null = 지움). 기본: 테넌시 = 합성 값, 간격 손잡이 없음.
#   자식의 HOME · USERPROFILE · APPDATA · LOCALAPPDATA = 픽스처 home/(실제 홈의 ~/.oci · ~/.kube · ~/.cloudflared에 닿지 않는다 — $envSet이 덮을 수 없다).
#   $withKubectl = $false: 자식 PATH에 kubectl이 하나도 없어야 실행한다(게이트 1 시험).
function Invoke-Harness([string]$dir, [string[]]$harnessArgs = @(), [hashtable]$envSet = @{}, [bool]$withOci = $true, [int]$timeoutSec = 180, [bool]$withKubectl = $true) {
    $h = Join-Path $dir 'repo/tests/platform/ram-budget.tests.ps1'
    if (-not (Test-Path -LiteralPath $h -PathType Leaf)) { return @{ out = "<missing harness: $harnessPath>"; err = ''; code = 127; wall = 0.0; timedOut = $false } }
    $bin = Join-Path $dir 'bin'
    $childPath = $bin + $sep + $script:safePath
    $first = Find-FirstCommand $childPath 'kubectl'
    if ($withKubectl) {
        if (-not [string]::Equals($first, (Join-Path $bin 'kubectl.cmd'), [StringComparison]::OrdinalIgnoreCase)) { return @{ out = "<refusing to run: the first kubectl on the child PATH is '$first', not the fixture shim>"; err = ''; code = 125; wall = 0.0; timedOut = $false } }
    } elseif ($null -ne $first) { return @{ out = "<refusing to run: 'kubectl' is reachable on the child PATH ($first)>"; err = ''; code = 125; wall = 0.0; timedOut = $false } }
    $firstOci = Find-FirstCommand $childPath 'oci'
    if ($withOci) {
        if (-not [string]::Equals($firstOci, (Join-Path $bin 'oci.cmd'), [StringComparison]::OrdinalIgnoreCase)) { return @{ out = "<refusing to run: the first oci on the child PATH is '$firstOci', not the fixture shim>"; err = ''; code = 125; wall = 0.0; timedOut = $false } }
    } elseif ($null -ne $firstOci) { return @{ out = "<refusing to run: 'oci' is reachable on the child PATH ($firstOci)>"; err = ''; code = 125; wall = 0.0; timedOut = $false } }
    $psi = [Diagnostics.ProcessStartInfo]::new([Environment]::ProcessPath)
    foreach ($x in @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $h) + @($harnessArgs)) { $psi.ArgumentList.Add([string]$x) }
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.Environment['KUBECONFIG'] = Join-Path $dir 'kubeconfig.yaml'
    $psi.Environment['PATH'] = $childPath
    $psi.Environment['TMP'] = Join-Path $dir 'tmp'
    $psi.Environment['TEMP'] = Join-Path $dir 'tmp'
    foreach ($k in @('OCI_CLI_AUTH', 'OCI_CLI_PROFILE', 'OCI_CLI_CONFIG_FILE', 'RAM_BUDGET_TESTS_INTERVAL_SEC')) { [void]$psi.Environment.Remove($k) }
    $psi.Environment['JT_OCI_TENANCY_OCID'] = $tenancy
    foreach ($k in @($envSet.Keys)) {
        if ($null -eq $envSet[$k]) { [void]$psi.Environment.Remove([string]$k) } else { $psi.Environment[[string]$k] = [string]$envSet[$k] }
    }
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
    if ($timedOut) {
        try { $p.Kill($true) } catch { }
        $null = $p.WaitForExit(10000)
    } else { $p.WaitForExit() }
    $null = $ot.Wait(15000)
    $null = $et.Wait(15000)
    $wall = $sw.Elapsed.TotalSeconds
    $code = if ($timedOut) { 124 } else { $p.ExitCode }
    $out = if ($ot.IsCompleted) { $ot.Result } else { '<stdout not drained>' }
    $err = if ($et.IsCompleted) { $et.Result } else { '<stderr not drained>' }
    $p.Dispose()
    return @{ out = ($out -replace "`r`n", "`n"); err = ($err -replace "`r`n", "`n"); code = $code; wall = $wall; timedOut = $timedOut }
}

# ---------- 결과 · 호출 기록 도우미 ----------
function Get-Lines($r) { return @(($r.out.TrimEnd("`n")) -split "`n") }
function Format-Result($r) {
    $lines = @(Get-Lines $r)
    $tail = if ($lines.Count -gt 22) { @('...') + $lines[($lines.Count - 22)..($lines.Count - 1)] } else { $lines }
    return "code=$($r.code) wall=$([Math]::Round([double]$r.wall, 1))s timedOut=$($r.timedOut) out=[$($tail -join ' | ')] err=[$($r.err.Trim())]"
}
function Get-Summary($r) { $l = @(Get-Lines $r); if ($l.Count -eq 0) { return '' }; return [string]$l[$l.Count - 1] }
function Get-IdResult($r, [string]$id) {
    $hits = @(@(Get-Lines $r) | Where-Object { $l = $_; @(@('PASS', 'FAIL', 'SKIP') | Where-Object { $l.StartsWith("$_ ${id}: ", [StringComparison]::Ordinal) }).Count -gt 0 })
    if ($hits.Count -ne 1) { return @{ n = $hits.Count; status = ''; detail = ''; line = ($hits -join ' || ') } }
    $l = [string]$hits[0]
    return @{ n = 1; status = $l.Substring(0, 4); detail = $l.Substring(("XXXX ${id}: ").Length); line = $l }
}
function Assert-Id([string]$name, $r, [string]$id, [string]$status, [string[]]$has = @(), [string[]]$hasNot = @()) {
    $x = Get-IdResult $r $id
    $bad = @()
    if ($x.n -ne 1) { $bad += "expected exactly 1 line for $id, got $($x.n)" }
    elseif (-not (Test-Same $x.status $status)) { $bad += "status $($x.status) (expected $status)" }
    foreach ($h in $has) { if (-not (Has-Text $x.detail $h)) { $bad += "detail lacks [$h]" } }
    foreach ($h in $hasNot) { if (Has-Text $x.detail $h) { $bad += "detail contains [$h]" } }
    Assert $name ($bad.Count -eq 0) "$($bad -join '; ') :: line=[$($x.line)]"
}
function Assert-IdExact([string]$name, $r, [string]$id, [string]$status, [string]$detail) {
    $x = Get-IdResult $r $id
    Assert $name ($x.n -eq 1 -and (Test-Same $x.status $status) -and (Test-Same $x.detail $detail)) "expected [$status ${id}: $detail] :: got $($x.n) line(s) [$($x.line)]"
}
function Get-Calls([string]$dir) {
    $p = Join-Path $dir 'calls.log'
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { return @() }
    return @(foreach ($l in [IO.File]::ReadAllLines($p)) {
            if ($l.Trim().Length -eq 0) { continue }
            $f = $l.Split([char[]]@([char]9), 5)
            @{ served = $f[0]; code = $(if ($f.Count -ge 2) { $f[1] } else { '' }); kubeconfig = $(if ($f.Count -ge 3) { $f[2] } else { '' }); requestTimeout = $(if ($f.Count -ge 4) { $f[3] } else { '' }); key = $(if ($f.Count -ge 5) { $f[4] } else { '' }) }
        })
}
function Get-OciCalls([string]$dir) {
    $p = Join-Path $dir 'oci-calls.log'
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { return @() }
    return @(foreach ($l in [IO.File]::ReadAllLines($p)) {
            if ($l.Trim().Length -eq 0) { continue }
            $f = $l.Split([char[]]@([char]9), 3)
            @{ served = $f[0]; key = $f[1]; argv = @($(if ($f.Count -ge 3) { $f[2].Split([char]31) } else { @() })) }
        })
}
# 빈 호출 목록은 인자로 넘길 때 $null로 풀린다 — $null 원소를 거른다
function Format-Calls($calls) { return 'calls=[' + ((@(@($calls) | Where-Object { $null -ne $_ } | ForEach-Object { "$($_['served']):$($_['key'])" })) -join ' | ') + ']' }
function Count-Key($calls, [string]$key) { return @(@($calls) | Where-Object { Test-Same ([string]$_['key']) $key }).Count }
function Test-ReadOnlyKey([string]$key) {
    $t = @($key.Split(' '))
    if ($t.Count -ge 1 -and ((Test-Same $t[0] 'get') -or (Test-Same $t[0] 'top'))) { return $true }
    if ($t.Count -ge 2 -and (Test-Same $t[0] 'auth') -and (Test-Same $t[1] 'whoami')) { return $true }
    return $false
}
$ociMutating = @('create', 'update', 'delete', 'put', 'patch', 'terminate', 'change-compartment', 'bulk-delete', 'bulk-upload', 'reset', 'authenticate', 'refresh', 'import', 'export')
# 모든 실행 공통: 끝까지 돌았다 · kubectl 읽기 전용 · 응답표 밖 호출 0 · 픽스처 kubeconfig + 30s 명시 · oci 호출은 허용된 넷 + 변경 동사 0 + --profile svc-verify ·
#   tmp/ 잔존 0 · 출력에 픽스처 kubeconfig 경로 · 픽스처 경로 · 테넌시 · 예산 OCID 없음 · 보고 임시 파일 잔존 0
function Assert-Run([string]$id, $r, [string]$dir) {
    $lines = @(Get-Lines $r)
    $last = if ($lines.Count -gt 0) { $lines[$lines.Count - 1] } else { '' }
    Assert "${id}-end: harness ran to completion (no timeout; last line is the 'N passed, N failed, N skipped' summary)" ((-not $r.timedOut) -and [regex]::IsMatch($last, '\A\d+ passed, \d+ failed, \d+ skipped\z')) (Format-Result $r)
    $calls = @(Get-Calls $dir)
    $notRo = @($calls | Where-Object { -not (Test-ReadOnlyKey ([string]$_['key'])) })
    Assert "${id}-ro: every kubectl call used a read-only verb (get / top / auth whoami)" ($notRo.Count -eq 0) "not read-only: $((@($notRo | ForEach-Object { $_['key'] })) -join ' || ')"
    $unserved = @($calls | Where-Object { Test-Same ([string]$_['served']) 'default' })
    Assert "${id}-served: every kubectl call matched a fixture response" ($unserved.Count -eq 0) "outside: $((@($unserved | ForEach-Object { $_['key'] })) -join ' || ')"
    $kc = Join-Path $dir 'kubeconfig.yaml'
    $badKc = @($calls | Where-Object { -not [string]::Equals([string]$_['kubeconfig'], $kc, [StringComparison]::OrdinalIgnoreCase) -or -not (Test-Same ([string]$_['requestTimeout']) '30s') })
    Assert "${id}-kc: every kubectl call named the fixture kubeconfig (--kubeconfig) and --request-timeout=30s" ($badKc.Count -eq 0) "without: $((@($badKc | ForEach-Object { $_['key'] })) -join ' || ')"
    $oc = @(Get-OciCalls $dir)
    $badOci = @()
    foreach ($c in $oc) {
        if (-not (In-Set @($Qo.Values) ([string]$c['key']))) { $badOci += "key '$($c['key'])'" }
        if (Test-Same ([string]$c['served']) 'default') { $badOci += "unserved '$($c['key'])'" }
        $a = @($c['argv'])
        if (-not ($a -join ' ').StartsWith('--profile svc-verify ', [StringComparison]::Ordinal)) { $badOci += "argv does not start with --profile svc-verify: $($a -join ' ')" }
        $mut = @($a | Where-Object { In-Set $ociMutating $_ })
        if ($mut.Count -gt 0) { $badOci += "mutating token(s) $($mut -join ',')" }
    }
    Assert "${id}-oci: oci calls are only the four read-only commands, start with --profile svc-verify, all served" ($badOci.Count -eq 0) ($badOci -join '; ')
    $left = @(Get-ChildItem -LiteralPath (Join-Path $dir 'tmp') -File -Recurse -ErrorAction SilentlyContinue)
    $tmpReports = @(Get-ChildItem -LiteralPath (Join-Path $dir 'repo/specs/003-platform-foundation') -File -ErrorAction SilentlyContinue | Where-Object { -not (Test-Same $_.Name 'ram-report.md') -and -not (Test-Same $_.Name 'tasks.md') })
    Assert "${id}-tmp: no temp file left (fixture tmp/ empty, no report temp file beside ram-report.md)" ($left.Count -eq 0 -and $tmpReports.Count -eq 0) "left: $((@($left) + @($tmpReports) | ForEach-Object { $_.Name }) -join ', ')"
    $all = $r.out + "`n" + $r.err
    $leak = @()
    foreach ($needle in @($kc, $kc.Replace('\', '/'), $dir, $tenancy, $budgetId)) { if (Has-Text $all $needle) { $leak += $needle } }
    Assert "${id}-mask: output carries neither the kubeconfig/fixture path nor the tenancy or budget OCID" ($leak.Count -eq 0) "leaked: $($leak -join ' || ')"
}
function Assert-KubeSeq([string]$name, [string]$dir, [string[]]$want) {
    $got = @(@(Get-Calls $dir) | ForEach-Object { [string]$_['key'] })
    Assert $name ((Test-Same ($got -join ' | ') ($want -join ' | '))) "got [$($got -join ' | ')] want [$($want -join ' | ')]"
}
function Get-MonthArgs([DateTime]$now) {
    $s = [DateTime]::new($now.Year, $now.Month, 1, 0, 0, 0, [DateTimeKind]::Utc)
    $e = $s.AddMonths(1)
    $ci = [Globalization.CultureInfo]::InvariantCulture
    return @{ start = $s.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", $ci); end = $e.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", $ci); label = $s.ToString('yyyy-MM-dd', $ci) + '..' + $e.ToString('yyyy-MM-dd', $ci) }
}
# oci 인자 4종(정확 일치). $months = 실행 전후의 월 범위 둘(자정 경계 대비 — 어느 하나와 같으면 통과)
function Assert-OciArgv([string]$name, [string]$dir, [string[]]$keys, $months) {
    $oc = @(Get-OciCalls $dir)
    $bad = @()
    if ($oc.Count -ne $keys.Count) { $bad += "expected $($keys.Count) oci call(s) [$($keys -join ' | ')], got $($oc.Count) [$((@($oc | ForEach-Object { $_['key'] })) -join ' | ')]" }
    for ($i = 0; $i -lt [Math]::Min($oc.Count, $keys.Count); $i++) {
        $got = (@($oc[$i]['argv']) -join ' ')
        $want = @(switch ($keys[$i]) {
                $Qo.validate { '--profile svc-verify session validate --local' }
                $Qo.usage { foreach ($m in $months) { "--profile svc-verify --auth security_token usage-api usage-summary request-summarized-usages --tenant-id $tenancy --time-usage-started $($m.start) --time-usage-ended $($m.end) --granularity MONTHLY --query-type COST --group-by [`"service`"] --output json" } }
                $Qo.budgets { "--profile svc-verify --auth security_token budgets budget budget list --compartment-id $tenancy --target-type ALL --all --output json" }
                $Qo.rules { "--profile svc-verify --auth security_token budgets budget alert-rule list --budget-id $budgetId --all --output json" }
            })
        if (-not (In-Set $want $got)) { $bad += "call $($i + 1): got [$got] want [$($want -join '] or [')]" }
    }
    Assert $name ($bad.Count -eq 0) ($bad -join ' || ')
}
function Get-FileState([string]$p) {
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { return 'absent' }
    return 'sha256:' + (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash
}

# ---------- 함수 케이스용: 하네스의 최상위 함수만 동적 모듈에 정의한다(최상위 문장은 실행하지 않는다) ----------
function Import-HarnessModule([string]$path) {
    $tokens = $null; $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($path, [ref]$tokens, [ref]$errors)
    if (@($errors).Count -gt 0) { throw "harness does not parse: $(@($errors)[0].Message)" }
    $funcs = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false))
    $text = (@($funcs | ForEach-Object { $_.Extent.Text }) -join "`n") + "`nExport-ModuleMember -Function @()`n"
    return (New-Module -Name ('ramharness-' + [guid]::NewGuid().ToString('N')) -ScriptBlock ([scriptblock]::Create($text)))
}
function Test-ModuleHas($mod, [string]$fn) { return [bool](& $mod { param($n) $null -ne (Get-Command -Name $n -CommandType Function -ErrorAction SilentlyContinue) } $fn) }
function ConvertFrom-Fixture($o) { return ((Json $o) | ConvertFrom-Json -Depth 64) }

# 기대 문구(머리 주석 계약)
$want = @{
    'gate-1'   = 'kubectl found'
    'gate-2'   = 'KUBECONFIG set (single existing file)'
    'gate-3'   = "context user is $expectedUser"
    'ram-0r'   = 'runner mode: 1 sample, ram-report.md not written -- run with -Measure for 3 samples 600 s apart (operator, T101)'
    'ram-1r'   = "node A $nodeA (role=platform) <= 9 GiB in all 1 sample(s): 6.12 GiB (6267Mi); max 6.12, mean 6.12 GiB"
    'ram-2r'   = "node B $nodeB (role=data) <= 8 GiB in all 1 sample(s): 2.94 GiB (3012Mi); max 2.94, mean 2.94 GiB"
    'ram-1m'   = "node A $nodeA (role=platform) <= 9 GiB in all 3 sample(s): 6.12 / 6.20 / 6.18 GiB (6267Mi / 6349Mi / 6328Mi); max 6.20, mean 6.17 GiB"
    'ram-2m'   = "node B $nodeB (role=data) <= 8 GiB in all 3 sample(s): 2.94 / 2.98 / 2.93 GiB (3012Mi / 3050Mi / 3001Mi); max 2.98, mean 2.95 GiB"
    'ram-3'    = "memory requests of non-terminal pods (spec.containers, kube_pod_container_resource_requests equivalent): node A $nodeA 4.00 GiB (plan A14 ~8.6), node B $nodeB 2.45 GiB (plan A14 ~3.6); native sidecars: A 0.00, B 0.13 GiB; 11 pod(s) counted, 1 unscheduled, 1 container(s) without a memory request"
    'ram-4r'   = 'top 5 pods by max memory over 1 sample(s): data/jt-kafka-dual-role-0 1.46 GiB (A); identity/authentik-server-7c9f8-x2k4p 0.68 GiB (A); data/pg-main-1 0.40 GiB (B); argocd/argocd-application-controller-0 0.29 GiB (A); jt-dev/identity-admin-web-5f6d7-q8r9s 0.15 GiB (A)'
    'ram-4m'   = 'top 5 pods by max memory over 3 sample(s): data/jt-kafka-dual-role-0 1.47 GiB (A); identity/authentik-server-7c9f8-x2k4p 0.70 GiB (A); data/pg-main-1 0.41 GiB (B); argocd/argocd-application-controller-0 0.30 GiB (A); jt-dev/identity-admin-web-5f6d7-q8r9s 0.16 GiB (A)'
    'place-1'  = "on node B $nodeB (role=data): cert-manager/cert-manager 1 pod(s), cert-manager/cert-manager-cainjector 1 pod(s), cert-manager/cert-manager-webhook 1 pod(s); pod template nodeSelector role=data"
    'place-2'  = "on node B $nodeB (role=data): cnpg-system/cnpg-cloudnative-pg 1 pod(s); pod template nodeSelector role=data"
    'place-3'  = "on node B $nodeB (role=data): cnpg-system/plugin-barman-cloud 1 pod(s); pod template nodeSelector role=data"
    'oci-2'    = '1 budget: amount 35, reset MONTHLY, ACTIVE, alert-rule-count 4 (amount in the tenancy currency, SGD per plan; budgets carry no currency field)'
    'oci-3'    = '4 alert rules: ACTUAL 10% / ACTUAL 50% / ACTUAL 100% / FORECAST 100% (threshold-type PERCENTAGE, ACTIVE)'
    'report-r' = 'runner mode -- specs/003-platform-foundation/ram-report.md is written only with -Measure'
    'oci-skip-tenancy' = 'operator-only: JT_OCI_TENANCY_OCID is not set (svc-verify usage/budget reads need the tenancy OCID and a live svc-verify session) -- SKIP, not PASS'
    'oci-skip-cli'     = 'oci CLI not found on PATH (no svc-verify session here) -- SKIP, not PASS'
    'oci-bad-tenancy'  = 'JT_OCI_TENANCY_OCID is not a tenancy OCID (expected ocid1.tenancy.oc1..<id>) -- refusing to call OCI'
    # report-0(리뷰 F1) — 커밋된 보고 판정 · 소유 과제 T101 게이트
    'report-0-valid'   = "${reportRel}: 3 samples at 2026-12-20T03:00:00.000Z, 2026-12-20T03:10:00.250Z, 2026-12-20T03:20:00.500Z UTC (gaps 600.25 s, 600.25 s; >= 600 s), no harness interval override"
    'report-0-absent'  = "$reportRel absent"
    'report-0-knob'    = "$reportRel is not an SC-005 measurement: harness interval override banner present (RAM_BUDGET_TESTS_INTERVAL_SEC); sample header says 3 sample(s), interval 1 s (expected 3, >= 600 s); samples 1 and 2 only 1.004 s apart (expected >= 600 s); samples 2 and 3 only 1.006 s apart (expected >= 600 s)"
    # 클러스터 게이트(리뷰 F3)
    'gate-1-missing'   = 'kubectl not found on PATH -- no cluster access'
    'gate-2-list'      = 'KUBECONFIG must be a single file path (path list not supported)'
    'gate-2-notfound'  = 'KUBECONFIG file not found -- no cluster'
}
function Want-Oci1($m) { return "month-to-date Compute 1.2345 SGD <= 3 SGD (usage-api COST, MONTHLY $($m.label), 4 service row(s))" }
# report-0 게이트 문구(스크립트 Test-ReportCommitted와 같은 꼴): 미체크 = [gate](실패로 센다), 체크 = FAIL
function Want-Gate([string]$what) { return "[gate] until T101 ($what -- T101 runs 'ram-budget.tests.ps1 -Measure' (3 samples 600 s apart) and commits the report; T101 unchecked in tasks.md)" }
function Want-Checked([string]$what) { return "T101 is checked in tasks.md but $what" }
$allIds = @('gate-1', 'gate-2', 'gate-3', 'ram-0', 'ram-1', 'ram-2', 'ram-3', 'ram-4', 'place-1', 'place-2', 'place-3', 'oci-1', 'oci-2', 'oci-3', 'report-1', 'report-0')
$clusterIds = @('ram-1', 'ram-2', 'ram-3', 'ram-4', 'place-1', 'place-2', 'place-3')

$realBefore = Get-FileState $realReport
try {
    # ================= E2E: 러너 모드(인자 없음) — 전부 갖춘 라이브 모양 =================
    Test-Case 'C01' 'runner mode, everything in place (valid committed ram-report.md, T101 checked) -> 14 PASS + ram-0/report-1 SKIP; 6 kubectl calls in order; 4 read-only oci calls with exact argv; report left as is' {
        $m0 = Get-MonthArgs ([DateTime]::UtcNow)
        $d = New-Fixture (New-KubeResponses) (New-OciResponses)
        $r = Invoke-Harness $d
        $m1 = Get-MonthArgs ([DateTime]::UtcNow)
        Assert-Run 'C01' $r $d
        Assert 'C01-1: exit 0 and summary "14 passed, 0 failed, 2 skipped"' ($r.code -eq 0 -and (Test-Same (Get-Summary $r) '14 passed, 0 failed, 2 skipped')) (Format-Result $r)
        Assert-IdExact 'C01-report-0 PASS (committed report is an SC-005 measurement)' $r 'report-0' 'PASS' $want['report-0-valid']
        foreach ($id in @('gate-1', 'gate-2', 'gate-3', 'ram-3', 'place-1', 'place-2', 'place-3', 'oci-2', 'oci-3')) { Assert-IdExact "C01-$id exact" $r $id 'PASS' $want[$id] }
        Assert-IdExact 'C01-ram-0 SKIP runner mode' $r 'ram-0' 'SKIP' $want['ram-0r']
        Assert-IdExact 'C01-ram-1 node A one sample' $r 'ram-1' 'PASS' $want['ram-1r']
        Assert-IdExact 'C01-ram-2 node B one sample' $r 'ram-2' 'PASS' $want['ram-2r']
        Assert-IdExact 'C01-ram-4 top 5 one sample' $r 'ram-4' 'PASS' $want['ram-4r']
        $x = Get-IdResult $r 'oci-1'
        Assert 'C01-oci-1 exact (month range of this run)' ($x.n -eq 1 -and (Test-Same $x.status 'PASS') -and ((Test-Same $x.detail (Want-Oci1 $m0)) -or (Test-Same $x.detail (Want-Oci1 $m1)))) "line=[$($x.line)]"
        Assert-IdExact 'C01-report-1 SKIP runner mode' $r 'report-1' 'SKIP' $want['report-r']
        Assert-KubeSeq 'C01-seq: whoami, nodes, top nodes, top pods, pods, deployments (one sample, each once)' $d $runnerSeq
        Assert-OciArgv 'C01-oci-argv: validate --local, usage-api (tenant, month range, MONTHLY, COST, group-by service), budget list (ALL, --all), alert-rule list (budget id)' $d @($Qo.validate, $Qo.usage, $Qo.budgets, $Qo.rules) @($m0, $m1)
        Assert 'C01-noreport: runner mode does not rewrite the committed ram-report.md' (Test-Same ([IO.File]::ReadAllText((Get-ReportPath $d), [Text.UTF8Encoding]::new($false))) $validReport) 'ram-report.md changed in the fixture'
        Assert 'C01-ids: every id printed exactly once' (@($allIds | Where-Object { (Get-IdResult $r $_).n -ne 1 }).Count -eq 0) (Format-Result $r)
    }

    # ================= E2E: -Measure(간격 손잡이 1 s) — 3 표본 · 보고서 =================
    Test-Case 'C02' '-Measure with the interval knob at 1 s (no committed report, T101 unchecked) -> ram-0 FAIL "harness interval override" (not PASS — review F2); 3 samples >= 1 s apart; ram-report.md written (UTF-8 no BOM, LF) with the node table, top 5, judgement rows and the override banner; report-0 rejects that report as [gate] until T101' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses) $true $null 'unchecked'
        $r = Invoke-Harness $d @('-Measure') @{ RAM_BUDGET_TESTS_INTERVAL_SEC = '1' }
        Assert-Run 'C02' $r $d
        Assert 'C02-1: exit 1 and summary "14 passed, 2 failed, 0 skipped" (ram-0 knob FAIL + report-0 [gate])' ($r.code -eq 1 -and (Test-Same (Get-Summary $r) '14 passed, 2 failed, 0 skipped')) (Format-Result $r)
        Assert 'C02-2: note line names the knob as harness-only' (@(Get-Lines $r) -contains 'note: RAM_BUDGET_TESTS_INTERVAL_SEC=1 applied (harness knob: samples 1 s apart -- not an SC-005 measurement)') (Format-Result $r)
        Assert-IdExact 'C02-ram-1 three samples' $r 'ram-1' 'PASS' $want['ram-1m']
        Assert-IdExact 'C02-ram-2 three samples' $r 'ram-2' 'PASS' $want['ram-2m']
        Assert-IdExact 'C02-ram-3' $r 'ram-3' 'PASS' $want['ram-3']
        Assert-IdExact 'C02-ram-4 three samples' $r 'ram-4' 'PASS' $want['ram-4m']
        $x = Get-IdResult $r 'ram-0'
        Assert 'C02-ram-0: FAIL "harness interval override -- not an SC-005 measurement (RAM_BUDGET_TESTS_INTERVAL_SEC=1) -- 3 sample(s) at <t1>, <t2>, <t3> UTC (interval 1 s)"' ($x.n -eq 1 -and (Test-Same $x.status 'FAIL') -and [regex]::IsMatch($x.detail, '\Aharness interval override -- not an SC-005 measurement \(RAM_BUDGET_TESTS_INTERVAL_SEC=1\) -- 3 sample\(s\) at \d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z, \d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z, \d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z UTC \(interval 1 s\)\z')) "line=[$($x.line)]"
        Assert-Id 'C02-report-0: [gate] until T101 -- the knob report this run wrote is not an SC-005 measurement (banner, header interval 1 s, gaps)' $r 'report-0' 'FAIL' @("[gate] until T101 ($reportRel is not an SC-005 measurement: harness interval override banner present (RAM_BUDGET_TESTS_INTERVAL_SEC); sample header says 3 sample(s), interval 1 s (expected 3, >= 600 s); samples 1 and 2 only ", "; T101 unchecked in tasks.md)")
        $times = @(@(Get-Lines $r) | ForEach-Object { $m = [regex]::Match($_, '\Asample (\d)/3 at (\S+)\z'); if ($m.Success) { [DateTimeOffset]::Parse($m.Groups[2].Value, [Globalization.CultureInfo]::InvariantCulture) } })
        # 허용 오차 없음(리뷰 N1): 표본 시작은 Wait-UntilDue가 due(= 앞 시작 + 1 s) 이상을 확인한 시계 값이고, Format-Utc는 ms 아래를 버리므로 찍힌 값끼리도 ≥ 1.000 s다
        Assert 'C02-3: three "sample k/3 at <UTC>" progress lines, each >= 1.000 s after the previous (no early-wake tolerance)' ($times.Count -eq 3 -and ($times[1] - $times[0]).TotalSeconds -ge 1.0 -and ($times[2] - $times[1]).TotalSeconds -ge 1.0) "times=[$($times -join ', ')] :: $(Format-Result $r)"
        Assert-KubeSeq 'C02-seq: whoami, nodes, (top nodes, top pods) x3, pods, deployments' $d $measureSeq
        $x = Get-IdResult $r 'report-1'
        Assert 'C02-report-1: PASS "wrote specs/003-platform-foundation/ram-report.md (<n> bytes; 3 samples)"' ($x.n -eq 1 -and (Test-Same $x.status 'PASS') -and [regex]::IsMatch($x.detail, '\Awrote specs/003-platform-foundation/ram-report\.md \(\d+ bytes; 3 samples\)\z')) "line=[$($x.line)]"
        $rp = Get-ReportPath $d
        $bytes = if (Test-Path -LiteralPath $rp -PathType Leaf) { [IO.File]::ReadAllBytes($rp) } else { [byte[]]@() }
        $text = [Text.UTF8Encoding]::new($false).GetString($bytes)
        Assert 'C02-4: report exists, UTF-8 without BOM, LF only, size matches report-1' ($bytes.Length -gt 0 -and -not ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) -and $text.IndexOf("`r") -lt 0 -and (Has-Text $x.detail "($($bytes.Length) bytes;")) "bytes=$($bytes.Length) :: $($x.line)"
        $rl = @($text -split "`n")
        Assert 'C02-5: report title line' ($rl.Count -gt 0 -and (Test-Same $rl[0] '# RAM 실측 보고 — 003-platform-foundation (T097 · SC-005)')) "first=[$($rl[0])]"
        Assert 'C02-6: node table rows (sample GiB, mean, max, budget, verdict, requests, sidecars, plan A14)' (($rl -contains "| A ``$nodeA`` | platform | 6.12 | 6.20 | 6.18 | 6.17 | 6.20 | ≤ 9 | PASS | 4.00 | 0.00 | ≈ 8.6 |") -and ($rl -contains "| B ``$nodeB`` | data | 2.94 | 2.98 | 2.93 | 2.95 | 2.98 | ≤ 8 | PASS | 2.45 | 0.13 | ≈ 3.6 |")) ($rl -join ' / ')
        Assert 'C02-7: node table header has 3 sample columns' ($rl -contains '| 노드 | 역할 | 표본 1 | 표본 2 | 표본 3 | 평균 | 최대 | 예산 | 판정 | requests 합계 | 사이드카 requests | plan A14 requests |') ($rl -join ' / ')
        Assert 'C02-8: top-5 rows (rank, pod, node letter, per-sample GiB, max, requests)' (($rl -contains '| 1 | `data/jt-kafka-dual-role-0` | A | 1.46 | 1.47 | 1.46 | 1.47 | 2.00 |') -and ($rl -contains '| 3 | `data/pg-main-1` | B | 0.40 | 0.41 | 0.41 | 0.41 | 2.00 |') -and ($rl -contains '| 5 | `jt-dev/identity-admin-web-5f6d7-q8r9s` | A | 0.15 | 0.16 | 0.15 | 0.16 | 0.25 |')) ($rl -join ' / ')
        # report-1 · report-0은 보고를 쓴 뒤에 판정하므로 표에 없다; ram-0은 손잡이 때문에 FAIL 행이다(리뷰 F2)
        $judged = @($allIds | Where-Object { -not (Test-Same $_ 'report-1') -and -not (Test-Same $_ 'report-0') } | Where-Object { $id = $_; $st = if (Test-Same $id 'ram-0') { 'FAIL' } else { 'PASS' }; @($rl | Where-Object { $_.StartsWith("| $id | $st | ", [StringComparison]::Ordinal) }).Count -ne 1 })
        Assert 'C02-9: judgement table has one row per id except report-1/report-0 (14 rows: ram-0 FAIL, the rest PASS)' ($judged.Count -eq 0 -and @($rl | Where-Object { $_.StartsWith('| report-1 |', [StringComparison]::Ordinal) -or $_.StartsWith('| report-0 |', [StringComparison]::Ordinal) }).Count -eq 0) "missing: $($judged -join ', ')"
        Assert 'C02-10: override banner present (harness knob is visible in the report)' (@($rl | Where-Object { (Has-Text $_ 'RAM_BUDGET_TESTS_INTERVAL_SEC=1') -and (Has-Text $_ 'SC-005') }).Count -ge 1) ($rl -join ' / ')
        $leak = @(@($tenancy, $budgetId, 'ocid1.', $d, (Join-Path $d 'kubeconfig.yaml'), $HOME) | Where-Object { -not [string]::IsNullOrEmpty($_) -and (Has-Text $text $_) })
        Assert 'C02-11: report carries no OCID, fixture path, kubeconfig path or home directory' ($leak.Count -eq 0) "leaked: $($leak -join ' || ')"
        Assert 'C02-12: three sample times listed in the report' (@($rl | Where-Object { [regex]::IsMatch($_, '\A표본 시각\(UTC\): 1 = \S+ · 2 = \S+ · 3 = \S+\z') }).Count -eq 1) ($rl -join ' / ')
    }

    # ================= E2E: 예산 경계와 초과 =================
    Test-Case 'C03' '-Measure (knob 0, T101 checked): node A 9216Mi in sample 1 (= 9 GiB, PASS boundary) and 9318Mi in sample 2 -> ram-1 FAIL "over 9 GiB in 1 of 3"; node B 8192Mi (= 8 GiB) PASS; report still written with the FAIL row; ram-0 FAIL (knob); report-0 FAIL (T101 checked, knob report)' {
        $k = New-KubeResponses
        $k[$Qk.topNodes] = @((R-Raw (Top-NodesText @(@($nodeA, '9216Mi'), @($nodeB, '8192Mi')))), (R-Raw (Top-NodesText @(@($nodeA, '9318Mi'), @($nodeB, '3050Mi')))), (Get-TopNodesResp 2))
        $d = New-Fixture $k (New-OciResponses)
        $r = Invoke-Harness $d @('-Measure') @{ RAM_BUDGET_TESTS_INTERVAL_SEC = '0' }
        Assert-Run 'C03' $r $d
        Assert 'C03-1: exit 1, summary "13 passed, 3 failed, 0 skipped" (ram-0 knob, ram-1 over budget, report-0 knob report)' ($r.code -eq 1 -and (Test-Same (Get-Summary $r) '13 passed, 3 failed, 0 skipped')) (Format-Result $r)
        Assert-Id 'C03-6: ram-0 FAIL knob 0 is a harness override' $r 'ram-0' 'FAIL' @('harness interval override -- not an SC-005 measurement (RAM_BUDGET_TESTS_INTERVAL_SEC=0) -- 3 sample(s) at ')
        Assert-Id 'C03-7: report-0 FAIL "T101 is checked in tasks.md but … not an SC-005 measurement" (not [gate])' $r 'report-0' 'FAIL' @("T101 is checked in tasks.md but $reportRel is not an SC-005 measurement: harness interval override banner present (RAM_BUDGET_TESTS_INTERVAL_SEC); sample header says 3 sample(s), interval 0 s (expected 3, >= 600 s); samples 1 and 2 only ") @('[gate]')
        Assert-IdExact 'C03-2: ram-1 FAIL names the sample count and shows Mi' $r 'ram-1' 'FAIL' "node A $nodeA (role=platform) over 9 GiB in 1 of 3 sample(s): 9.00 / 9.10 / 6.18 GiB (9216Mi / 9318Mi / 6328Mi); max 9.10, mean 8.09 GiB"
        Assert-IdExact 'C03-3: ram-2 PASS at exactly 8 GiB' $r 'ram-2' 'PASS' "node B $nodeB (role=data) <= 8 GiB in all 3 sample(s): 8.00 / 2.98 / 2.93 GiB (8192Mi / 3050Mi / 3001Mi); max 8.00, mean 4.64 GiB"
        $text = [IO.File]::ReadAllText((Get-ReportPath $d), [Text.UTF8Encoding]::new($false))
        Assert 'C03-4: report written; node A row says FAIL; judgement row ram-1 FAIL' ((Has-Text $text "| A ``$nodeA`` | platform | 9.00 | 9.10 | 6.18 | 8.09 | 9.10 | ≤ 9 | FAIL |") -and (Has-Text $text '| ram-1 | FAIL | ')) $text
        Assert 'C03-5: no override banner wording missing (knob 0 is still a harness knob)' (Has-Text $text 'RAM_BUDGET_TESTS_INTERVAL_SEC=0') $text
    }

    # ================= E2E: 표본 실패 → 보고서를 쓰지 않는다(이전 파일 보존) =================
    Test-Case 'C04' '-Measure (knob 0): sample 2 kubectl top nodes fails -> ram-0 FAIL, ram-1/2 FAIL "no value in sample(s) 2", report-1 FAIL "not written", the previous ram-report.md is left byte-identical' {
        $k = New-KubeResponses
        $k[$Qk.topNodes] = @((Get-TopNodesResp 0), (R-Err 'error: Metrics API not available'), (Get-TopNodesResp 2))
        $prev = "# previous report (fixture)`n"
        $d = New-Fixture $k (New-OciResponses) $true $prev
        $r = Invoke-Harness $d @('-Measure') @{ RAM_BUDGET_TESTS_INTERVAL_SEC = '0' }
        Assert-Run 'C04' $r $d
        Assert 'C04-1: exit 1' ($r.code -eq 1) (Format-Result $r)
        Assert-Id 'C04-2: ram-0 FAIL names sample 2 and the kubectl error' $r 'ram-0' 'FAIL' @('sample 2: kubectl top nodes failed (exit 1): error: Metrics API not available')
        Assert-Id 'C04-3: ram-1 FAIL no value in sample 2' $r 'ram-1' 'FAIL' @("node A $nodeA (role=platform): no value in sample(s) 2 (")
        Assert-Id 'C04-4: ram-2 FAIL no value in sample 2' $r 'ram-2' 'FAIL' @("node B $nodeB (role=data): no value in sample(s) 2 (")
        Assert-Id 'C04-5: report-1 FAIL not written' $r 'report-1' 'FAIL' @('not written (the previous file is left as is): ', 'sample 2')
        Assert 'C04-6: previous ram-report.md unchanged' (Test-Same ([IO.File]::ReadAllText((Get-ReportPath $d), [Text.UTF8Encoding]::new($false))) $prev) 'report was overwritten'
        Assert-IdExact 'C04-7: ram-3 unaffected' $r 'ram-3' 'PASS' $want['ram-3']
        Assert-IdExact 'C04-8: report-0 judges the previous file (T101 checked) -> FAIL listing every missing part' $r 'report-0' 'FAIL' (Want-Checked "$reportRel is not an SC-005 measurement: first line is not the T097 report title; 0 sample header line(s) (expected exactly 1); 0 sample-time line(s) (expected exactly 1)")
    }

    # ================= E2E: kubectl top 형식 계약(fail closed) =================
    Test-Case 'C05' 'runner mode: kubectl top nodes prints a non-Mi unit and top pods prints <unknown> -> ram-1, ram-2, ram-4 FAIL (unit contract); ram-3 and place-* still PASS' {
        $k = New-KubeResponses
        $k[$Qk.topNodes] = @(R-Raw (Top-NodesText @(@($nodeA, '6Gi'), @($nodeB, '3012Mi'))))
        $k[$Qk.topPods] = @(R-Raw (Top-PodsText @(@('data', 'jt-kafka-dual-role-0', '<unknown>'), @('vault', 'vault-0', '120Mi'))))
        $d = New-Fixture $k (New-OciResponses)
        $r = Invoke-Harness $d
        Assert-Run 'C05' $r $d
        Assert-Id 'C05-1: ram-1 FAIL unit contract' $r 'ram-1' 'FAIL' @("node A $nodeA (role=platform): no value in sample(s) 1 (", "memory '6Gi' is not '<n>Mi'")
        Assert-Id 'C05-2: ram-2 FAIL (same unreadable sample)' $r 'ram-2' 'FAIL' @("node B $nodeB (role=data): no value in sample(s) 1 (")
        Assert-Id 'C05-3: ram-4 FAIL <unknown>' $r 'ram-4' 'FAIL' @('sample 1', "memory '<unknown>' is not '<n>Mi'")
        foreach ($id in @('ram-3', 'place-1', 'place-2', 'place-3')) { Assert-IdExact "C05-$id unaffected" $r $id 'PASS' $want[$id] }
    }

    # ================= E2E: 배치 단언 실패 3종 =================
    Test-Case 'C06' 'runner mode: webhook pod on node A, CNPG operator template without nodeSelector, plugin Deployment missing -> place-1/2/3 FAIL with the exact reason; ram-* unaffected' {
        $k = New-KubeResponses
        $pods = @(New-GoodPods | ForEach-Object { if (Test-Same $_.metadata.name 'cert-manager-webhook-7f8a9-w5h6k') { $_.spec.nodeName = $nodeA }; $_ })
        $deps = @(New-GoodDeploys | Where-Object { -not (Test-Same $_.metadata.name 'plugin-barman-cloud') } | ForEach-Object { if (Test-Same $_.metadata.name 'cnpg-cloudnative-pg') { $_.spec.template.spec.Remove('nodeSelector') }; $_ })
        $k[$Qk.pods] = @(R-Json (New-List $pods))
        $k[$Qk.deploys] = @(R-Json (New-List $deps))
        $d = New-Fixture $k (New-OciResponses)
        $r = Invoke-Harness $d
        Assert-Run 'C06' $r $d
        Assert-IdExact 'C06-1: place-1 FAIL webhook pod on node A' $r 'place-1' 'FAIL' "cert-manager/cert-manager-webhook: pod cert-manager-webhook-7f8a9-w5h6k on node $nodeA (expected node B $nodeB, role=data)"
        Assert-IdExact 'C06-2: place-2 FAIL template nodeSelector missing' $r 'place-2' 'FAIL' "cnpg-system/cnpg-cloudnative-pg: pod template nodeSelector role='' (expected data)"
        Assert-IdExact 'C06-3: place-3 FAIL Deployment missing' $r 'place-3' 'FAIL' 'cnpg-system/plugin-barman-cloud: Deployment not found'
        Assert-Id 'C06-4: ram-3 still PASS (webhook request now counts on node A)' $r 'ram-3' 'PASS' @("node A $nodeA 4.03 GiB", "node B $nodeB 2.42 GiB")
        Assert-IdExact 'C06-5: ram-1 unaffected' $r 'ram-1' 'PASS' $want['ram-1r']
    }

    # ================= E2E: OCI 게이트 =================
    Test-Case 'C07' 'runner mode, JT_OCI_TENANCY_OCID unset -> oci-1..3 SKIP (operator-only, not PASS); oci never called; exit 0' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses)
        $r = Invoke-Harness $d @() @{ JT_OCI_TENANCY_OCID = $null }
        Assert-Run 'C07' $r $d
        Assert 'C07-1: exit 0, summary "11 passed, 0 failed, 5 skipped"' ($r.code -eq 0 -and (Test-Same (Get-Summary $r) '11 passed, 0 failed, 5 skipped')) (Format-Result $r)
        foreach ($id in @('oci-1', 'oci-2', 'oci-3')) { Assert-IdExact "C07-$id SKIP" $r $id 'SKIP' $want['oci-skip-tenancy'] }
        Assert 'C07-2: oci never called' (@(Get-OciCalls $d).Count -eq 0) (Format-Calls (Get-OciCalls $d))
    }
    Test-Case 'C08' 'runner mode, malformed JT_OCI_TENANCY_OCID -> oci-1..3 FAIL; oci never called' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses)
        $r = Invoke-Harness $d @() @{ JT_OCI_TENANCY_OCID = 'ocid1.compartment.oc1..t097synthetic' }
        Assert-Run 'C08' $r $d
        Assert 'C08-1: exit 1' ($r.code -eq 1) (Format-Result $r)
        foreach ($id in @('oci-1', 'oci-2', 'oci-3')) { Assert-IdExact "C08-$id FAIL" $r $id 'FAIL' $want['oci-bad-tenancy'] }
        Assert 'C08-2: oci never called' (@(Get-OciCalls $d).Count -eq 0) (Format-Calls (Get-OciCalls $d))
        Assert 'C08-3: the malformed value is not echoed' (-not (Has-Text $r.out 'ocid1.compartment')) (Format-Result $r)
    }
    Test-Case 'C09' 'runner mode, no oci on PATH -> oci-1..3 SKIP "oci CLI not found"' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses) $false
        $r = Invoke-Harness $d @() @{} $false
        Assert-Run 'C09' $r $d
        foreach ($id in @('oci-1', 'oci-2', 'oci-3')) { Assert-IdExact "C09-$id SKIP" $r $id 'SKIP' $want['oci-skip-cli'] }
        Assert 'C09-1: exit 0' ($r.code -eq 0) (Format-Result $r)
    }
    Test-Case 'C10' 'runner mode, svc-verify session expired (validate --local exit 1) -> oci-1..3 SKIP with the reason; exactly one oci call' {
        $o = New-OciResponses
        $o[$Qo.validate] = @(R-Err 'Session has expired')
        $d = New-Fixture (New-KubeResponses) $o
        $r = Invoke-Harness $d
        Assert-Run 'C10' $r $d
        foreach ($id in @('oci-1', 'oci-2', 'oci-3')) { Assert-IdExact "C10-$id SKIP" $r $id 'SKIP' "svc-verify session is not valid (oci session validate --local exit 1: Session has expired) -- renew with 'oci session authenticate --profile-name svc-verify'; SKIP, not PASS" }
        Assert-OciArgv 'C10-1: only the validate call' $d @($Qo.validate) @()
    }

    # ================= E2E: OCI 기준 위반 · 조회 실패 =================
    Test-Case 'C11' 'runner mode: Compute 3.01 SGD, two budgets -> oci-1 FAIL, oci-2 FAIL, oci-3 FAIL "not evaluated"; no alert-rule call' {
        $o = New-OciResponses
        $o[$Qo.usage] = @(R-Json (New-UsageItems @(@('Compute', 'SGD', 3.01), @('Block Storage', 'SGD', 0.5))))
        $o[$Qo.budgets] = @(R-Json ([ordered]@{ data = @((New-Budget), (New-Budget 10 'MONTHLY' 'ACTIVE' 0 'ocid1.budget.oc1.t097synthetic.second' 'extra-budget')) }))
        $d = New-Fixture (New-KubeResponses) $o
        $m0 = Get-MonthArgs ([DateTime]::UtcNow)
        $r = Invoke-Harness $d
        $m1 = Get-MonthArgs ([DateTime]::UtcNow)
        Assert-Run 'C11' $r $d
        $x = Get-IdResult $r 'oci-1'
        Assert 'C11-1: oci-1 FAIL "month-to-date Compute 3.01 SGD > 3 SGD"' ($x.n -eq 1 -and (Test-Same $x.status 'FAIL') -and ((Test-Same $x.detail "month-to-date Compute 3.01 SGD > 3 SGD (usage-api COST, MONTHLY $($m0.label), 2 service row(s))") -or (Test-Same $x.detail "month-to-date Compute 3.01 SGD > 3 SGD (usage-api COST, MONTHLY $($m1.label), 2 service row(s))"))) "line=[$($x.line)]"
        Assert-IdExact 'C11-2: oci-2 FAIL two budgets' $r 'oci-2' 'FAIL' 'expected exactly 1 budget, got 2 (joshuatech-budget, extra-budget)'
        Assert-IdExact 'C11-3: oci-3 FAIL not evaluated' $r 'oci-3' 'FAIL' 'not evaluated: oci-2 did not identify exactly one budget'
        Assert-OciArgv 'C11-4: validate, usage, budget list -- no alert-rule list' $d @($Qo.validate, $Qo.usage, $Qo.budgets) @($m0, $m1)
        Assert 'C11-5: the second budget OCID is not printed' (-not (Has-Text $r.out 'ocid1.budget')) (Format-Result $r)
    }
    Test-Case 'C12' 'runner mode: usage-api fails (session text), budget amount 30, alert rules ACTUAL 10/80/100 + FORECAST 100 -> oci-1 FAIL with the masked CLI text, oci-2 FAIL, oci-3 FAIL set mismatch' {
        $o = New-OciResponses
        $o[$Qo.usage] = @(R-Err "ServiceError: NotAuthorizedOrNotFound for tenant $tenancy")
        $o[$Qo.budgets] = @(R-Json ([ordered]@{ data = @(New-Budget 30) }))
        $o[$Qo.rules] = @(R-Json ([ordered]@{ data = @((New-Rule 'ACTUAL' 10), (New-Rule 'ACTUAL' 80), (New-Rule 'ACTUAL' 100), (New-Rule 'FORECAST' 100.0)) }))
        $d = New-Fixture (New-KubeResponses) $o
        $r = Invoke-Harness $d
        Assert-Run 'C12' $r $d
        Assert-IdExact 'C12-1: oci-1 FAIL, tenancy masked' $r 'oci-1' 'FAIL' 'oci usage-api usage-summary request-summarized-usages failed (exit 1): ServiceError: NotAuthorizedOrNotFound for tenant <tenancy>'
        Assert-IdExact 'C12-2: oci-2 FAIL amount' $r 'oci-2' 'FAIL' '1 budget with problems: amount 30 (expected 35)'
        Assert-IdExact 'C12-3: oci-3 FAIL set mismatch' $r 'oci-3' 'FAIL' 'alert rules [ACTUAL 10, ACTUAL 100, ACTUAL 80, FORECAST 100] != expected [ACTUAL 10, ACTUAL 50, ACTUAL 100, FORECAST 100]'
    }

    # ================= E2E: 신원 게이트 =================
    Test-Case 'C13' 'runner mode: whoami reports another user -> gate-3 FAIL; ram-1..4 and place-1..3 FAIL "cluster unavailable"; one kubectl call; OCI still evaluated' {
        $k = New-KubeResponses
        $k[$Qk.whoami] = @(R-Json ([ordered]@{ status = [ordered]@{ userInfo = [ordered]@{ username = 'system:admin' } } }))
        $d = New-Fixture $k (New-OciResponses)
        $r = Invoke-Harness $d
        Assert-Run 'C13' $r $d
        Assert-IdExact 'C13-1: gate-3 FAIL' $r 'gate-3' 'FAIL' "context user is 'system:admin', expected $expectedUser (admin/other kubeconfig refused)"
        foreach ($id in @('ram-1', 'ram-2', 'ram-3', 'ram-4', 'place-1', 'place-2', 'place-3')) { Assert-IdExact "C13-$id cluster unavailable" $r $id 'FAIL' 'cluster unavailable (context user is not agent-view)' }
        Assert-IdExact 'C13-2: ram-0 still SKIP (runner mode)' $r 'ram-0' 'SKIP' $want['ram-0r']
        Assert-KubeSeq 'C13-3: exactly one kubectl call (whoami)' $d @($Qk.whoami)
        foreach ($id in @('oci-2', 'oci-3')) { Assert-IdExact "C13-$id PASS (independent of the cluster)" $r $id 'PASS' $want[$id] }
    }
    Test-Case 'C14' '-Measure with KUBECONFIG unset (no committed report, T101 checked) -> gate-2 FAIL, no kubectl call, ram-0 FAIL, report-1 FAIL "not written: cluster unavailable", report-0 FAIL "T101 is checked … absent"' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses) $true $null
        $r = Invoke-Harness $d @('-Measure') @{ KUBECONFIG = $null; RAM_BUDGET_TESTS_INTERVAL_SEC = '0' }
        Assert-Run 'C14' $r $d
        Assert-IdExact 'C14-1: gate-2 FAIL' $r 'gate-2' 'FAIL' 'KUBECONFIG is not set -- no cluster (agent-view token kubeconfig required)'
        Assert-IdExact 'C14-2: ram-0 FAIL' $r 'ram-0' 'FAIL' 'cluster unavailable (KUBECONFIG not set)'
        Assert-IdExact 'C14-3: report-1 FAIL' $r 'report-1' 'FAIL' 'not written (the previous file is left as is): cluster unavailable (KUBECONFIG not set)'
        Assert 'C14-4: no kubectl call' (@(Get-Calls $d).Count -eq 0) (Format-Calls (Get-Calls $d))
        Assert 'C14-5: no report file' (-not (Test-Path -LiteralPath (Get-ReportPath $d))) 'report exists'
        Assert-IdExact 'C14-6: report-0 FAIL, T101 checked but no report (file check needs no cluster)' $r 'report-0' 'FAIL' (Want-Checked $want['report-0-absent'])
    }
    Test-Case 'C15' 'runner mode: pod list forbidden -> ram-3 and place-1..3 FAIL with the kubectl error; ram-4 PASS with unknown node letters' {
        $k = New-KubeResponses
        $k[$Qk.pods] = @(R-Err "Error from server (Forbidden): pods is forbidden: User `"$expectedUser`" cannot list resource `"pods`" in API group `"`" at the cluster scope")
        $d = New-Fixture $k (New-OciResponses)
        $r = Invoke-Harness $d
        Assert-Run 'C15' $r $d
        Assert-Id 'C15-1: ram-3 FAIL pod list' $r 'ram-3' 'FAIL' @('kubectl get pods -A failed (exit 1): Error from server (Forbidden)')
        foreach ($id in @('place-1', 'place-2', 'place-3')) { Assert-Id "C15-$id FAIL pod list" $r $id 'FAIL' @('kubectl get pods -A failed (exit 1)') }
        Assert-IdExact 'C15-2: ram-4 PASS with node letter -' $r 'ram-4' 'PASS' ($want['ram-4r'] -replace ' \((A|B)\)', ' (-)')
    }

    # ================= E2E: report-0 — T101 산출물(커밋된 ram-report.md) · 소유 과제 게이트(리뷰 F1) =================
    Test-Case 'C16' 'runner mode, no ram-report.md and T101 unchecked (the live state before T101) -> report-0 "FAIL [gate] until T101 (…)", counted as failed; exit 1; summary "13 passed, 1 failed, 2 skipped"; no report created' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses) $true $null 'unchecked'
        $r = Invoke-Harness $d
        Assert-Run 'C16' $r $d
        Assert 'C16-1: exit 1 and summary "13 passed, 1 failed, 2 skipped" ([gate] counts as failed — identity.tests.ps1 rule)' ($r.code -eq 1 -and (Test-Same (Get-Summary $r) '13 passed, 1 failed, 2 skipped')) (Format-Result $r)
        Assert-IdExact 'C16-2: report-0 FAIL [gate] until T101' $r 'report-0' 'FAIL' (Want-Gate $want['report-0-absent'])
        Assert 'C16-3: the [gate] line is the only FAIL line' (@(@(Get-Lines $r) | Where-Object { $_.StartsWith('FAIL ', [StringComparison]::Ordinal) }).Count -eq 1) (Format-Result $r)
        Assert 'C16-4: runner mode creates no ram-report.md' (-not (Test-Path -LiteralPath (Get-ReportPath $d))) 'ram-report.md exists in the fixture'
        Assert-IdExact 'C16-5: report-1 still SKIP (runner mode)' $r 'report-1' 'SKIP' $want['report-r']
    }
    Test-Case 'C17' 'runner mode, no ram-report.md but T101 checked -> report-0 FAIL "T101 is checked in tasks.md but … absent" (no [gate]); exit 1' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses) $true $null 'checked'
        $r = Invoke-Harness $d
        Assert-Run 'C17' $r $d
        Assert-IdExact 'C17-1: report-0 FAIL checked + absent' $r 'report-0' 'FAIL' (Want-Checked $want['report-0-absent'])
        Assert 'C17-2: exit 1, summary "13 passed, 1 failed, 2 skipped"' ($r.code -eq 1 -and (Test-Same (Get-Summary $r) '13 passed, 1 failed, 2 skipped')) (Format-Result $r)
    }
    Test-Case 'C18' 'runner mode, committed report carries the harness-knob banner (3 samples 1 s apart) -> report-0 FAIL listing banner, header interval and gaps: T101 checked -> FAIL; T101 unchecked -> [gate] until T101' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses) $true $knobReport 'checked'
        $r = Invoke-Harness $d
        Assert-Run 'C18' $r $d
        Assert-IdExact 'C18-1: T101 checked -> FAIL with every problem' $r 'report-0' 'FAIL' (Want-Checked $want['report-0-knob'])
        Assert 'C18-2: exit 1' ($r.code -eq 1) (Format-Result $r)
        $d2 = New-Fixture (New-KubeResponses) (New-OciResponses) $true $knobReport 'unchecked'
        $r2 = Invoke-Harness $d2
        Assert-Run 'C18b' $r2 $d2
        Assert-IdExact 'C18-3: T101 unchecked -> [gate] until T101 with the same problems' $r2 'report-0' 'FAIL' (Want-Gate $want['report-0-knob'])
        Assert 'C18-4: the knob report is left as is (runner mode never writes)' (Test-Same ([IO.File]::ReadAllText((Get-ReportPath $d2), [Text.UTF8Encoding]::new($false))) $knobReport) 'report changed'
    }
    Test-Case 'C19' 'runner mode, valid committed report with T101 unchecked, and again with no tasks.md at all -> report-0 PASS both times (a present, valid report is judged on its own; tasks.md is read only when the report is absent or invalid — cluster.tests.ps1 rule)' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses) $true $validReport 'unchecked'
        $r = Invoke-Harness $d
        Assert-Run 'C19' $r $d
        Assert-IdExact 'C19-1: valid report, T101 unchecked -> PASS' $r 'report-0' 'PASS' $want['report-0-valid']
        $d2 = New-Fixture (New-KubeResponses) (New-OciResponses) $true $validReport $null
        $r2 = Invoke-Harness $d2
        Assert-Run 'C19b' $r2 $d2
        Assert-IdExact 'C19-2: valid report, no tasks.md -> PASS (tasks.md not read)' $r2 'report-0' 'PASS' $want['report-0-valid']
        Assert 'C19-3: exit 0 both times' ($r.code -eq 0 -and $r2.code -eq 0) "$(Format-Result $r) || $(Format-Result $r2)"
    }
    Test-Case 'C20' 'runner mode, no report and tasks.md missing / without a T101 line -> report-0 FAIL "state of T101 is unknown" (fail closed; neither PASS nor [gate])' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses) $true $null $null
        $r = Invoke-Harness $d
        Assert-Run 'C20' $r $d
        Assert-IdExact 'C20-1: tasks.md missing -> FAIL' $r 'report-0' 'FAIL' "$($want['report-0-absent']), and the state of T101 is unknown: tasks.md is not a readable file: specs/003-platform-foundation/tasks.md"
        $d2 = New-Fixture (New-KubeResponses) (New-OciResponses) $true $null 'none'
        $r2 = Invoke-Harness $d2
        Assert-Run 'C20b' $r2 $d2
        Assert-IdExact 'C20-2: no T101 line (T1010 does not count) -> FAIL' $r2 'report-0' 'FAIL' "$($want['report-0-absent']), and tasks.md has 0 task line(s) for T101 (expected exactly 1 line starting with '- [ ] T101 ', '- [X] T101 ' or '- [x] T101 ')"
    }

    # ================= E2E: 클러스터 게이트 분기(리뷰 F3) — kubectl 호출 0 · 클러스터 단언 전부 'cluster unavailable' =================
    Test-Case 'C21' 'runner mode, KUBECONFIG names a file that does not exist -> gate-2 FAIL "file not found", gate-3 and ram-*/place-* FAIL "cluster unavailable (KUBECONFIG file not found)"; no kubectl call; exit 1' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses)
        $r = Invoke-Harness $d @() @{ KUBECONFIG = (Join-Path $d 'no-such-kubeconfig.yaml') }
        Assert-Run 'C21' $r $d
        Assert-IdExact 'C21-1: gate-1 PASS' $r 'gate-1' 'PASS' $want['gate-1']
        Assert-IdExact 'C21-2: gate-2 FAIL file not found' $r 'gate-2' 'FAIL' $want['gate-2-notfound']
        Assert-IdExact 'C21-3: gate-3 FAIL cluster unavailable' $r 'gate-3' 'FAIL' 'cluster unavailable (KUBECONFIG file not found)'
        foreach ($id in $clusterIds) { Assert-IdExact "C21-$id cluster unavailable" $r $id 'FAIL' 'cluster unavailable (KUBECONFIG file not found)' }
        Assert 'C21-4: no kubectl call' (@(Get-Calls $d).Count -eq 0) (Format-Calls (Get-Calls $d))
        Assert 'C21-5: exit 1' ($r.code -eq 1) (Format-Result $r)
    }
    Test-Case 'C22' 'runner mode, KUBECONFIG is a path list of two existing files -> gate-2 FAIL "single file path", cluster asserts FAIL "cluster unavailable (KUBECONFIG is a path list)"; no kubectl call; exit 1' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses)
        $kc2 = Join-Path $d 'kubeconfig-2.yaml'
        [IO.File]::WriteAllText($kc2, "apiVersion: v1`nkind: Config`n", [Text.UTF8Encoding]::new($false))
        $r = Invoke-Harness $d @() @{ KUBECONFIG = ((Join-Path $d 'kubeconfig.yaml') + $sep + $kc2) }
        Assert-Run 'C22' $r $d
        Assert-IdExact 'C22-1: gate-2 FAIL path list' $r 'gate-2' 'FAIL' $want['gate-2-list']
        Assert-IdExact 'C22-2: gate-3 FAIL cluster unavailable' $r 'gate-3' 'FAIL' 'cluster unavailable (KUBECONFIG is a path list)'
        foreach ($id in $clusterIds) { Assert-IdExact "C22-$id cluster unavailable" $r $id 'FAIL' 'cluster unavailable (KUBECONFIG is a path list)' }
        Assert 'C22-3: no kubectl call' (@(Get-Calls $d).Count -eq 0) (Format-Calls (Get-Calls $d))
        Assert 'C22-4: exit 1; the second kubeconfig path is not echoed' ($r.code -eq 1 -and -not (Has-Text ($r.out + $r.err) $kc2)) (Format-Result $r)
    }
    Test-Case 'C23' 'runner mode, no kubectl on the child PATH (no shim; the real kubectl is filtered out) -> gate-1 FAIL "kubectl not found", gate-2 PASS, gate-3 and cluster asserts FAIL "cluster unavailable (kubectl missing)"; no kubectl call; exit 1' {
        $d = New-Fixture (New-KubeResponses) (New-OciResponses) $true $validReport 'checked' $false
        $r = Invoke-Harness $d @() @{} $true 180 $false
        Assert-Run 'C23' $r $d
        Assert-IdExact 'C23-1: gate-1 FAIL kubectl missing' $r 'gate-1' 'FAIL' $want['gate-1-missing']
        Assert-IdExact 'C23-2: gate-2 PASS (the kubeconfig file itself is fine)' $r 'gate-2' 'PASS' $want['gate-2']
        Assert-IdExact 'C23-3: gate-3 FAIL cluster unavailable' $r 'gate-3' 'FAIL' 'cluster unavailable (kubectl missing)'
        foreach ($id in $clusterIds) { Assert-IdExact "C23-$id cluster unavailable" $r $id 'FAIL' 'cluster unavailable (kubectl missing)' }
        Assert 'C23-4: no kubectl call (no calls.log)' (-not (Test-Path -LiteralPath (Join-Path $d 'calls.log'))) (Format-Calls (Get-Calls $d))
        Assert 'C23-5: exit 1; OCI and report-0 still evaluated (independent of the cluster)' ($r.code -eq 1 -and (Test-Same (Get-IdResult $r 'oci-2').status 'PASS') -and (Test-Same (Get-IdResult $r 'report-0').status 'PASS')) (Format-Result $r)
    }

    # ================= E2E: svc-verify 세션 게이트 — SKIP은 세션 부재 · 만료뿐(리뷰 F4) =================
    Test-Case 'C24' 'runner mode, oci does not know `session validate --local` (click usage error, exit 2) -> oci-1..3 FAIL "[env] … exit 2: Error: No such option: --local" (not SKIP); only the validate call; exit 1' {
        $o = New-OciResponses
        $o[$Qo.validate] = @(R-Err "Usage: oci session validate [OPTIONS]`nTry 'oci session validate -h' for help.`n`nError: No such option: --local`n" 2)
        $d = New-Fixture (New-KubeResponses) $o
        $r = Invoke-Harness $d
        Assert-Run 'C24' $r $d
        foreach ($id in @('oci-1', 'oci-2', 'oci-3')) { Assert-IdExact "C24-$id [env] FAIL" $r $id 'FAIL' '[env] oci --profile svc-verify session validate --local failed (exit 2: Error: No such option: --local) -- not an expired or absent session (CLI, profile or config problem)' }
        Assert-OciArgv 'C24-1: only the validate call' $d @($Qo.validate) @()
        Assert 'C24-2: exit 1' ($r.code -eq 1) (Format-Result $r)
    }
    Test-Case 'C25' 'runner mode, svc-verify profile missing from the OCI config (exit 1, "ERROR: Profile … not found", after a permissions warning) -> oci-1..3 FAIL [env] with the home directory masked; exit 1' {
        $o = New-OciResponses
        $o[$Qo.validate] = @(R-Err 'placeholder' 1)
        $d = New-Fixture (New-KubeResponses) $o
        # 응답 1번 = validate(New-OciResponses의 첫 key): 픽스처 홈 경로가 든 실제 꼴의 문구로 바꾼다 — 출력에서는 ~로 가려져야 한다
        $cfg = Join-Path $d 'home\.oci\config'
        [IO.File]::WriteAllText((Join-Path $d 'oci-resp/1.err'), "WARNING: Permissions on $cfg are too open.`nERROR: Profile 'svc-verify' not found in config file $cfg For more info about config file and how to get required information, see https://docs.oracle.com/en-us/iaas/Content/API/Concepts/sdkconfig.htm`n", [Text.UTF8Encoding]::new($false))
        $r = Invoke-Harness $d
        Assert-Run 'C25' $r $d
        foreach ($id in @('oci-1', 'oci-2', 'oci-3')) { Assert-Id "C25-$id [env] FAIL profile missing" $r $id 'FAIL' @("[env] oci --profile svc-verify session validate --local failed (exit 1: ERROR: Profile 'svc-verify' not found in config file ~\.oci\config For more info", '-- not an expired or absent session (CLI, profile or config problem)') }
        Assert-OciArgv 'C25-1: only the validate call' $d @($Qo.validate) @()
        Assert 'C25-2: exit 1' ($r.code -eq 1) (Format-Result $r)
    }

    # ================= 함수 케이스 =================
    $mod = $null
    try { $mod = Import-HarnessModule $harnessPath } catch { Write-Host "NOTE: harness module import failed: $($_.Exception.Message)" }
    function Mod([string]$fn) { if ($null -eq $mod -or -not (Test-ModuleHas $mod $fn)) { throw "harness function $fn not found" }; return $mod }

    Test-Case 'F01' 'ConvertTo-MemoryBytes: Kubernetes quantity grammar (binary/decimal suffixes, exponent, fractions); invalid -> $null' {
        $m = Mod 'ConvertTo-MemoryBytes'
        $table = @(
            @('256Mi', '268435456'), @('1Gi', '1073741824'), @('1.5Gi', '1610612736'), @('0.5Gi', '536870912'), @('512M', '512000000'), @('1G', '1000000000'),
            @('134217728', '134217728'), @('1e9', '1000000000'), @('1E3', '1000'), @('100m', '0.1'), @('1k', '1000'), @('1Ki', '1024'), @('2Ti', '2199023255552'),
            @('1Ei', '1152921504606846976'), @('.5Ki', '512'), @('+1Mi', '1048576'),
            @('', $null), @('abc', $null), @('-1Gi', $null), @('1.2.3', $null), @('1 Gi', $null), @('1gi', $null), @('Mi', $null), @('1KiB', $null), @('1e', $null), @('1e99', $null)
        )
        $bad = @()
        foreach ($t in $table) {
            $got = & $m { param($q) ConvertTo-MemoryBytes $q } $t[0]
            $gotS = if ($null -eq $got) { $null } else { ([decimal]$got).ToString([Globalization.CultureInfo]::InvariantCulture) }
            # 값 비교는 decimal 수치로 한다(1.5 × 1Gi = 1610612736.0 — decimal은 소수 자릿수를 보존하지만 같은 수다)
            $same = if ($null -eq $t[1]) { $null -eq $got } else { ($null -ne $got) -and ([decimal]$got -eq [decimal]::Parse($t[1], [Globalization.CultureInfo]::InvariantCulture)) -and ($got -is [decimal]) }
            if (-not $same) { $bad += "'$($t[0])' -> '$gotS' (want '$($t[1])')" }
        }
        Assert 'F01-1: quantity table' ($bad.Count -eq 0) ($bad -join '; ')
    }
    Test-Case 'F02' 'Read-TopNodes / Read-TopPods: header lookup (extra or reordered columns), Mi only, field-count mismatch, duplicates, missing column, no rows -> error' {
        $m = Mod 'Read-TopNodes'
        $ok = & $m { param($t) Read-TopNodes $t } "NAME   MEMORY(bytes)   CPU(cores)   EXTRA`nn1   100Mi   1m   x`nn2   200Mi   2m   y`n"
        Assert 'F02-1: reordered/extra columns parse by header name' ($ok.ok -and $ok.mi['n1'] -eq 100 -and $ok.mi['n2'] -eq 200) "ok=$($ok.ok) err=$($ok.error)"
        $cases = @(
            @("NAME  CPU(cores)  MEMORY(bytes)`nn1  1m  1Gi`n", "memory '1Gi' is not '<n>Mi'"),
            @("NAME  CPU(cores)  MEMORY(bytes)`nn1  1m`n", 'unexpected row (2 fields, header has 3)'),
            @("NAME  CPU(cores)  MEMORY(bytes)`nn1  1m  1Mi`nn1  1m  2Mi`n", "duplicate row 'n1'"),
            @("NAME  CPU(cores)`nn1  1m`n", 'kubectl top output has no MEMORY(bytes) column'),
            @("NAME  CPU(cores)  MEMORY(bytes)`n", 'kubectl top output has no rows'),
            @('', 'kubectl top output has no rows'),
            @("NAME  CPU(cores)  MEMORY(bytes)`nn1  1m  <unknown>`n", "memory '<unknown>' is not '<n>Mi'")
        )
        $bad = @()
        foreach ($c in $cases) { $x = & $m { param($t) Read-TopNodes $t } $c[0]; if ($x.ok -or -not (Has-Text $x.error $c[1])) { $bad += "[$($c[0] -replace "`n", '\n')] ok=$($x.ok) err=[$($x.error)] want [$($c[1])]" } }
        Assert 'F02-2: node table errors (fail closed)' ($bad.Count -eq 0) ($bad -join ' || ')
        $p = & $m { param($t) Read-TopPods $t } "NAMESPACE  NAME  CPU(cores)  MEMORY(bytes)`nns1  a  1m  10Mi`nns2  a  1m  20Mi`n"
        Assert 'F02-3: pod table keys ns/name' ($p.ok -and $p.mi['ns1/a'] -eq 10 -and $p.mi['ns2/a'] -eq 20) "ok=$($p.ok) err=$($p.error)"
        $p2 = & $m { param($t) Read-TopPods $t } "NAME  CPU(cores)  MEMORY(bytes)`na  1m  10Mi`n"
        Assert 'F02-4: pod table without NAMESPACE column -> error' ((-not $p2.ok) -and (Has-Text $p2.error 'no NAMESPACE column')) "err=$($p2.error)"
    }
    Test-Case 'F03' 'Test-NodeBudget: boundaries (9216Mi PASS / 9217Mi FAIL, 8192Mi PASS / 8193Mi FAIL), rounding away from zero, missing sample' {
        $m = Mod 'Test-NodeBudget'
        function S([object[]]$pairs) { return @(foreach ($p in $pairs) { if ($null -eq $p) { @{ ok = $false; error = 'boom'; mi = @{} } } else { @{ ok = $true; error = ''; mi = @{ 'n' = [int64]$p } } } }) }
        $r1 = & $m { param($s) Test-NodeBudget 'A' 'platform' 'n' $s 9 } (S @(9216))
        $r2 = & $m { param($s) Test-NodeBudget 'A' 'platform' 'n' $s 9 } (S @(9217))
        $r3 = & $m { param($s) Test-NodeBudget 'B' 'data' 'n' $s 8 } (S @(8192))
        $r4 = & $m { param($s) Test-NodeBudget 'B' 'data' 'n' $s 8 } (S @(8193))
        Assert 'F03-1: 9216Mi = 9.00 GiB PASS' ((Test-Same $r1[0] 'PASS') -and (Test-Same $r1[1] 'node A n (role=platform) <= 9 GiB in all 1 sample(s): 9.00 GiB (9216Mi); max 9.00, mean 9.00 GiB')) "$($r1 -join ' :: ')"
        Assert 'F03-2: 9217Mi FAIL (display 9.00 but Mi shows the overrun)' ((Test-Same $r2[0] 'FAIL') -and (Test-Same $r2[1] 'node A n (role=platform) over 9 GiB in 1 of 1 sample(s): 9.00 GiB (9217Mi); max 9.00, mean 9.00 GiB')) "$($r2 -join ' :: ')"
        Assert 'F03-3: 8192Mi PASS' (Test-Same $r3[0] 'PASS') "$($r3 -join ' :: ')"
        Assert 'F03-4: 8193Mi FAIL' (Test-Same $r4[0] 'FAIL') "$($r4 -join ' :: ')"
        $r5 = & $m { param($s) Test-NodeBudget 'A' 'platform' 'n' $s 9 } (S @(128, 128, 512))
        Assert 'F03-5: 0.125 rounds away from zero to 0.13; mean of 128/128/512 = 0.25' (Test-Same $r5[1] 'node A n (role=platform) <= 9 GiB in all 3 sample(s): 0.13 / 0.13 / 0.50 GiB (128Mi / 128Mi / 512Mi); max 0.50, mean 0.25 GiB') "$($r5 -join ' :: ')"
        $r6 = & $m { param($s) Test-NodeBudget 'A' 'platform' 'n' $s 9 } (S @(100, $null, $null))
        Assert 'F03-6: missing samples listed (FAIL)' ((Test-Same $r6[0] 'FAIL') -and (Test-Same $r6[1] 'node A n (role=platform): no value in sample(s) 2, 3 (boom)')) "$($r6 -join ' :: ')"
        $r7 = & $m { param($s) Test-NodeBudget 'A' 'platform' 'other' $s 9 } (S @(100))
        Assert 'F03-7: node absent from a sample -> FAIL' ((Test-Same $r7[0] 'FAIL') -and (Has-Text $r7[1] 'no value in sample(s) 1 (node other not in kubectl top nodes)')) "$($r7 -join ' :: ')"
    }
    Test-Case 'F04' 'Get-PodMemoryRequests / Measure-NodeRequests: terminal pods excluded, sidecars separate, non-sidecar init excluded, unknown node and unparseable request -> error' {
        $m = Mod 'Measure-NodeRequests'
        $pods = @(ConvertFrom-Fixture (New-List (New-GoodPods))).items
        $x = & $m { param($p, $a, $b) Measure-NodeRequests $p $a $b } $pods $nodeA $nodeB
        Assert 'F04-1: good set sums (A 4096Mi, B 2508Mi, sidecar B 128Mi, 11 pods, 1 unscheduled, 1 missing)' ($x.ok -and $x.containers[$nodeA] -eq [decimal]4294967296 -and $x.containers[$nodeB] -eq [decimal]2629828608 -and $x.sidecars[$nodeB] -eq [decimal]134217728 -and $x.sidecars[$nodeA] -eq 0 -and $x.pods -eq 11 -and $x.unscheduled -eq 1 -and $x.missing -eq 1) "ok=$($x.ok) A=$($x.containers[$nodeA]) B=$($x.containers[$nodeB]) sc=$($x.sidecars[$nodeB]) pods=$($x.pods) uns=$($x.unscheduled) miss=$($x.missing) err=$($x.errors -join '; ')"
        $odd = @(ConvertFrom-Fixture (New-List @((New-Pod 'x' 'p1' 'ghost-node' 'Running' @(, @('c', '1Mi'))), (New-Pod 'x' 'p2' $nodeA 'Running' @(, @('c', '1.5.5Mi')))))).items
        $y = & $m { param($p, $a, $b) Measure-NodeRequests $p $a $b } $odd $nodeA $nodeB
        Assert 'F04-2: unknown node + unparseable request -> not ok, both reasons' ((-not $y.ok) -and (Has-Text ($y.errors -join '; ') 'pod x/p1 is on unknown node ghost-node') -and (Has-Text ($y.errors -join '; ') "pod x/p2 container c: unparseable memory request '1.5.5Mi'")) "errors=$($y.errors -join '; ')"
        $g = Mod 'Get-PodMemoryRequests'
        $pod = (ConvertFrom-Fixture (New-Pod 'x' 'p' $nodeA 'Running' @(@('a', '1Gi'), @('b', '512Mi')) @(@('init', '4Gi'), @('side', '64Mi', 'Always'), @('side2', $null, 'Always'))))
        $z = & $g { param($p) Get-PodMemoryRequests $p } $pod
        Assert 'F04-3: containers 1.5 GiB, sidecar 64Mi (regular init excluded)' ($z.ok -and $z.containers -eq [decimal]1610612736 -and $z.sidecars -eq [decimal]67108864 -and $z.missing -eq 0) "ok=$($z.ok) c=$($z.containers) s=$($z.sidecars) m=$($z.missing) e=$($z.error)"
    }
    Test-Case 'F05' 'Test-Placement: matchExpressions unevaluable, empty selector, unscheduled pod, terminal pod ignored, two pods one on node A' {
        $m = Mod 'Test-Placement'
        $dep = { param($ml, $ns, $me) ConvertFrom-Fixture (New-List @(New-Deploy 'cnpg-system' 'cnpg-cloudnative-pg' $ml $ns $me)) }
        $lbl = [ordered]@{ 'app.kubernetes.io/name' = 'cloudnative-pg' }
        $target = @('cnpg-system/cnpg-cloudnative-pg')
        $p = { param([object[]]$list) (ConvertFrom-Fixture (New-List $list)).items }
        $r1 = & $m { param($t, $d, $pp, $b) Test-Placement $t $d $pp $b 'data' } $target @((& $dep $lbl ([ordered]@{ role = 'data' }) @([ordered]@{ key = 'x'; operator = 'Exists' }))).items @(& $p @((New-Pod 'cnpg-system' 'a' $nodeB 'Running' @(, @('c', '1Mi')) @() $lbl))) $nodeB
        Assert 'F05-1: matchExpressions -> FAIL unevaluable' ((Test-Same $r1[0] 'FAIL') -and (Test-Same $r1[1] 'cnpg-system/cnpg-cloudnative-pg: selector uses matchExpressions (unevaluable)')) "$($r1 -join ' :: ')"
        $r2 = & $m { param($t, $d, $pp, $b) Test-Placement $t $d $pp $b 'data' } $target @((& $dep ([ordered]@{}) ([ordered]@{ role = 'data' }) $null)).items @() $nodeB
        Assert 'F05-2: empty matchLabels -> FAIL' ((Test-Same $r2[0] 'FAIL') -and (Test-Same $r2[1] 'cnpg-system/cnpg-cloudnative-pg: empty selector')) "$($r2 -join ' :: ')"
        $pods3 = @(& $p @((New-Pod 'cnpg-system' 'a' '' 'Pending' @(, @('c', '1Mi')) @() $lbl), (New-Pod 'cnpg-system' 'old' $nodeA 'Succeeded' @(, @('c', '1Mi')) @() $lbl)))
        $r3 = & $m { param($t, $d, $pp, $b) Test-Placement $t $d $pp $b 'data' } $target @((& $dep $lbl ([ordered]@{ role = 'data' }) $null)).items $pods3 $nodeB
        Assert 'F05-3: unscheduled pod -> FAIL; Succeeded pod on A ignored' ((Test-Same $r3[0] 'FAIL') -and (Test-Same $r3[1] 'cnpg-system/cnpg-cloudnative-pg: pod a is not scheduled (no spec.nodeName)')) "$($r3 -join ' :: ')"
        $pods4 = @(& $p @((New-Pod 'cnpg-system' 'a' $nodeB 'Running' @(, @('c', '1Mi')) @() $lbl), (New-Pod 'cnpg-system' 'b' $nodeA 'Running' @(, @('c', '1Mi')) @() $lbl), (New-Pod 'other-ns' 'c' $nodeA 'Running' @(, @('c', '1Mi')) @() $lbl)))
        $r4 = & $m { param($t, $d, $pp, $b) Test-Placement $t $d $pp $b 'data' } $target @((& $dep $lbl ([ordered]@{ role = 'data' }) $null)).items $pods4 $nodeB
        Assert 'F05-4: one of two pods on node A -> FAIL naming it (other namespace ignored)' ((Test-Same $r4[0] 'FAIL') -and (Test-Same $r4[1] "cnpg-system/cnpg-cloudnative-pg: pod b on node $nodeA (expected node B $nodeB, role=data)")) "$($r4 -join ' :: ')"
        $r5 = & $m { param($t, $d, $pp, $b) Test-Placement $t $d $pp $b 'data' } $target @((& $dep $lbl ([ordered]@{ role = 'data' }) $null)).items @() $nodeB
        Assert 'F05-5: no matching pod -> FAIL' ((Test-Same $r5[0] 'FAIL') -and (Test-Same $r5[1] 'cnpg-system/cnpg-cloudnative-pg: no non-terminal pod matches the selector')) "$($r5 -join ' :: ')"
    }
    Test-Case 'F06' 'Test-OciCompute: empty rows, no Compute row, null amount, other currency, exactly 3 PASS, 3.0001 FAIL, string amount, camelCase key' {
        $m = Mod 'Test-OciCompute'
        function U([object[]]$rows) { return (ConvertFrom-Fixture (New-UsageItems $rows)) }
        $cases = @(
            @((ConvertFrom-Fixture ([ordered]@{ data = [ordered]@{ items = @() } })), 'FAIL', 'no usage rows for R (an empty result is not evidence; usage data can lag up to 48 h)'),
            @((U @(, @('Block Storage', 'SGD', 1))), 'FAIL', "no 'Compute' row among 1 service row(s) (Block Storage) -- two A1 instances always produce Compute usage"),
            @((U @(, @('Compute', 'SGD', $null))), 'FAIL', 'Compute row: computed-amount is missing or not a number'),
            @((U @(, @('Compute', 'USD', 1))), 'FAIL', "Compute row: currency 'USD' (expected SGD)"),
            @((U @(, @('Compute', 'SGD', 3))), 'PASS', 'month-to-date Compute 3 SGD <= 3 SGD (usage-api COST, MONTHLY R, 1 service row(s))'),
            @((U @(, @('Compute', 'SGD', 3.0001))), 'FAIL', 'month-to-date Compute 3.0001 SGD > 3 SGD (usage-api COST, MONTHLY R, 1 service row(s))'),
            @((U @(@('Compute', 'SGD', '1.5'), @('Compute', 'SGD', 0.25))), 'PASS', 'month-to-date Compute 1.75 SGD <= 3 SGD (usage-api COST, MONTHLY R, 2 service row(s))'),
            @((ConvertFrom-Fixture ([ordered]@{ data = [ordered]@{ items = @([ordered]@{ service = 'Compute'; currency = 'SGD'; computedAmount = 0.5 }) } })), 'PASS', 'month-to-date Compute 0.5 SGD <= 3 SGD (usage-api COST, MONTHLY R, 1 service row(s))'),
            @((ConvertFrom-Fixture ([ordered]@{ opc = 'x' })), 'FAIL', 'usage-api response has no data.items')
        )
        $bad = @()
        foreach ($c in $cases) { $x = & $m { param($o) Test-OciCompute $o 'R' } $c[0]; if (-not ((Test-Same $x[0] $c[1]) -and (Test-Same $x[1] $c[2]))) { $bad += "got [$($x -join ' :: ')] want [$($c[1]) :: $($c[2])]" } }
        Assert 'F06-1: compute table' ($bad.Count -eq 0) ($bad -join ' || ')
    }
    Test-Case 'F07' 'Test-OciBudgets / Test-OciAlertRules: reset period, state, rule count, duplicates, threshold 10.0, ABSOLUTE type, INACTIVE rule' {
        $b = Mod 'Test-OciBudgets'
        function B([object[]]$list) { return (ConvertFrom-Fixture ([ordered]@{ data = @($list) })) }
        $x1 = & $b { param($o) Test-OciBudgets $o } (B @(New-Budget 35 'MONTHLY' 'INACTIVE' 3))
        Assert 'F07-1: inactive + 3 rules -> FAIL with both problems; id still returned' ((Test-Same $x1.status 'FAIL') -and (Test-Same $x1.detail "1 budget with problems: lifecycle-state INACTIVE (expected ACTIVE); alert-rule-count 3 (expected 4)") -and (Test-Same $x1.budgetId $budgetId)) "$($x1.status) :: $($x1.detail) :: $($x1.budgetId)"
        $x2 = & $b { param($o) Test-OciBudgets $o } (B @())
        Assert 'F07-2: zero budgets -> FAIL, no id' ((Test-Same $x2.status 'FAIL') -and (Test-Same $x2.detail 'expected exactly 1 budget, got 0 ()') -and [string]::IsNullOrEmpty($x2.budgetId)) "$($x2.status) :: $($x2.detail)"
        $x3 = & $b { param($o) Test-OciBudgets $o } (B @(New-Budget 35.0 'MONTHLY'))
        Assert 'F07-3: amount 35.0 equals 35' (Test-Same $x3.status 'PASS') "$($x3.status) :: $($x3.detail)"
        $a = Mod 'Test-OciAlertRules'
        function A([object[]]$list) { return (ConvertFrom-Fixture ([ordered]@{ data = @($list) })) }
        $y1 = & $a { param($o) Test-OciAlertRules $o } (A @((New-Rule 'ACTUAL' 10.0), (New-Rule 'ACTUAL' 50), (New-Rule 'ACTUAL' 100), (New-Rule 'FORECAST' 100)))
        Assert 'F07-4: threshold 10.0 normalises to 10 -> PASS' ((Test-Same $y1[0] 'PASS') -and (Test-Same $y1[1] $want['oci-3'])) "$($y1 -join ' :: ')"
        $y2 = & $a { param($o) Test-OciAlertRules $o } (A @((New-Rule 'ACTUAL' 10), (New-Rule 'ACTUAL' 10), (New-Rule 'ACTUAL' 50), (New-Rule 'ACTUAL' 100), (New-Rule 'FORECAST' 100)))
        Assert 'F07-5: duplicate rule -> FAIL' ((Test-Same $y2[0] 'FAIL') -and (Has-Text $y2[1] 'alert rules [ACTUAL 10, ACTUAL 10, ACTUAL 100, ACTUAL 50, FORECAST 100] != expected')) "$($y2 -join ' :: ')"
        $y3 = & $a { param($o) Test-OciAlertRules $o } (A @((New-Rule 'ACTUAL' 10 'ABSOLUTE'), (New-Rule 'ACTUAL' 50), (New-Rule 'ACTUAL' 100), (New-Rule 'FORECAST' 100 'PERCENTAGE' 'INACTIVE')))
        Assert 'F07-6: ABSOLUTE threshold type and INACTIVE rule -> FAIL naming both' ((Test-Same $y3[0] 'FAIL') -and (Test-Same $y3[1] 'alert rule ACTUAL 10: threshold-type ABSOLUTE (expected PERCENTAGE); alert rule FORECAST 100: lifecycle-state INACTIVE (expected ACTIVE)')) "$($y3 -join ' :: ')"
        $y4 = & $a { param($o) Test-OciAlertRules $o } (ConvertFrom-Fixture ([ordered]@{ opc = 1 }))
        Assert 'F07-7: no data -> FAIL' ((Test-Same $y4[0] 'FAIL') -and (Test-Same $y4[1] 'alert-rule list response has no data')) "$($y4 -join ' :: ')"
    }
    Test-Case 'F08' 'Get-MonthRange (December -> next January, leap February) and Test-TenancyOcid' {
        $m = Mod 'Get-MonthRange'
        $d1 = & $m { Get-MonthRange ([DateTime]::new(2026, 12, 31, 23, 59, 59, [DateTimeKind]::Utc)) }
        $d2 = & $m { Get-MonthRange ([DateTime]::new(2028, 2, 29, 0, 0, 0, [DateTimeKind]::Utc)) }
        Assert 'F08-1: 2026-12 -> 2027-01' ((Test-Same $d1.start '2026-12-01T00:00:00Z') -and (Test-Same $d1.end '2027-01-01T00:00:00Z') -and (Test-Same $d1.label '2026-12-01..2027-01-01')) "$($d1.start) $($d1.end) $($d1.label)"
        Assert 'F08-2: 2028-02 -> 2028-03' ((Test-Same $d2.start '2028-02-01T00:00:00Z') -and (Test-Same $d2.end '2028-03-01T00:00:00Z')) "$($d2.start) $($d2.end)"
        $t = Mod 'Test-TenancyOcid'
        $bad = @()
        foreach ($c in @(@($tenancy, $true), @('ocid1.tenancy.oc1..aaaa1111', $true), @('ocid1.compartment.oc1..aaaa', $false), @('OCID1.TENANCY.OC1..AAAA', $false), @('ocid1.tenancy.oc1..', $false), @('ocid1.tenancy.oc1..a b', $false), @(' ocid1.tenancy.oc1..aaaa', $false), @('', $false))) {
            $g = & $t { param($v) Test-TenancyOcid $v } $c[0]
            if ($g -ne $c[1]) { $bad += "'$($c[0])' -> $g" }
        }
        Assert 'F08-3: tenancy OCID shape' ($bad.Count -eq 0) ($bad -join '; ')
    }
    Test-Case 'F09' 'Resolve-IntervalKnob: unset/default, valid 0..599 applied with a note, anything else ignored with a note' {
        $m = Mod 'Resolve-IntervalKnob'
        $bad = @()
        foreach ($c in @(@($null, 600, $false), @('', 600, $false), @('1', 1, $true), @('0', 0, $true), @('599', 599, $true), @('600', 600, $false), @('601', 600, $false), @('-1', 600, $false), @('abc', 600, $false), @(' 5', 600, $false), @('1.5', 600, $false))) {
            $x = & $m { param($v) Resolve-IntervalKnob $v 600 } $c[0]
            $noteOk = if ($c[2]) { Test-Same $x.note "note: RAM_BUDGET_TESTS_INTERVAL_SEC=$($c[0]) applied (harness knob: samples $($c[0]) s apart -- not an SC-005 measurement)" } elseif ([string]::IsNullOrEmpty($c[0])) { $null -eq $x.note } else { Has-Text $x.note 'ignored (must be an integer 0..599)' }
            if ($x.value -ne $c[1] -or $x.applied -ne $c[2] -or -not $noteOk) { $bad += "'$($c[0])' -> value=$($x.value) applied=$($x.applied) note=[$($x.note)]" }
        }
        Assert 'F09-1: knob table' ($bad.Count -eq 0) ($bad -join ' || ')
    }
    Test-Case 'F10' 'Format-MdCell: pipes escaped, line breaks flattened' {
        $m = Mod 'Format-MdCell'
        $x = & $m { Format-MdCell "a|b`nc`r`nd" }
        Assert 'F10-1: escape' (Test-Same $x 'a\|b c d') "got [$x]"
    }
    Test-Case 'F11' 'Test-MeasureSamples (ram-0): gaps >= interval and no knob -> PASS; harness knob -> FAIL even with clean samples (review F2); short gap, missing sample, node-sample error -> FAIL' {
        $m = Mod 'Test-MeasureSamples'
        $t0 = [DateTime]::new(2026, 12, 20, 3, 0, 0, [DateTimeKind]::Utc)
        function MS([double[]]$offsets, [int[]]$badAt = @()) {
            $i = 0
            return @(foreach ($o in $offsets) { $i++; @{ index = $i; start = $t0.AddSeconds($o); nodes = $(if ($badAt -contains $i) { @{ ok = $false; error = 'boom'; mi = @{} } } else { @{ ok = $true; error = ''; mi = @{} } }) } })
        }
        $a = & $m { param($s) Test-MeasureSamples $s 3 600 $false } (MS @(0, 600, 1200.5))
        Assert 'F11-1: 600 s apart, no knob -> PASS exact' ((Test-Same $a[0] 'PASS') -and (Test-Same $a[1] '3 samples at 2026-12-20T03:00:00.000Z, 2026-12-20T03:10:00.000Z, 2026-12-20T03:20:00.500Z UTC (interval 600 s)')) "$($a -join ' :: ')"
        $b = & $m { param($s) Test-MeasureSamples $s 3 5 $true } (MS @(0, 5, 10))
        Assert 'F11-2: knob applied -> FAIL "harness interval override -- not an SC-005 measurement" even though every gap meets the (reduced) interval' ((Test-Same $b[0] 'FAIL') -and (Test-Same $b[1] 'harness interval override -- not an SC-005 measurement (RAM_BUDGET_TESTS_INTERVAL_SEC=5) -- 3 sample(s) at 2026-12-20T03:00:00.000Z, 2026-12-20T03:00:05.000Z, 2026-12-20T03:00:10.000Z UTC (interval 5 s)')) "$($b -join ' :: ')"
        $c = & $m { param($s) Test-MeasureSamples $s 3 5 $false } (MS @(0, 5, 10))
        Assert 'F11-3: same samples without the knob flag -> PASS (the flag alone decides)' (Test-Same $c[0] 'PASS') "$($c -join ' :: ')"
        $e = & $m { param($s) Test-MeasureSamples $s 3 600 $false } (MS @(0, 599.5, 1200))
        Assert 'F11-4: 599.5 s gap -> FAIL' ((Test-Same $e[0] 'FAIL') -and (Test-Same $e[1] 'samples 1 and 2 only 599.5 s apart (interval 600 s) -- 3 sample(s) at 2026-12-20T03:00:00.000Z, 2026-12-20T03:09:59.500Z, 2026-12-20T03:20:00.000Z UTC (interval 600 s)')) "$($e -join ' :: ')"
        $f = & $m { param($s) Test-MeasureSamples $s 3 600 $false } (MS @(0, 600))
        Assert 'F11-5: 2 of 3 samples -> FAIL' ((Test-Same $f[0] 'FAIL') -and (Has-Text $f[1] 'collected 2 of 3 samples -- 2 sample(s) at ')) "$($f -join ' :: ')"
        $g = & $m { param($s) Test-MeasureSamples $s 3 600 $false } (MS @(0, 600, 1200) @(2))
        Assert 'F11-6: node sample 2 failed -> FAIL naming it' ((Test-Same $g[0] 'FAIL') -and $g[1].StartsWith('sample 2: boom -- 3 sample(s) at ', [StringComparison]::Ordinal)) "$($g -join ' :: ')"
    }
    Test-Case 'F12' 'Test-RamReport (report-0): valid report and exact 600 s boundary ok (CRLF too); knob banner, header interval, short gap, sample count, title, duplicate or unreadable sample-time entries, empty file -> problems' {
        $m = Mod 'Test-RamReport'
        $v = & $m { param($t) Test-RamReport $t 3 600 } $validReport
        Assert 'F12-1: valid fixture -> ok, summary exact' ($v.ok -and (Test-Same $v.summary '3 samples at 2026-12-20T03:00:00.000Z, 2026-12-20T03:10:00.250Z, 2026-12-20T03:20:00.500Z UTC (gaps 600.25 s, 600.25 s; >= 600 s), no harness interval override')) "ok=$($v.ok) summary=[$($v.summary)] problems=[$(@($v.problems) -join '; ')]"
        $prefix = "$reportRel is not an SC-005 measurement: "
        $cases = @(
            @((New-ReportText @('2026-12-20T03:00:00.000Z', '2026-12-20T03:10:00.000Z', '2026-12-20T03:20:00.000Z')), ''),
            @(($validReport -replace "`n", "`r`n"), ''),
            @($knobReport, $want['report-0-knob'].Substring($prefix.Length)),
            @((New-ReportText @('2026-12-20T03:00:00.000Z', '2026-12-20T03:09:59.999Z', '2026-12-20T03:20:00.000Z')), 'samples 1 and 2 only 599.999 s apart (expected >= 600 s)'),
            @((New-ReportText @('2026-12-20T03:00:00.000Z', '2026-12-20T03:10:00.000Z')), 'sample header says 2 sample(s), interval 600 s (expected 3, >= 600 s); 2 sample time(s) (expected 3)'),
            @(($validReport -replace '\A# RAM 실측 보고', '# RAM report'), 'first line is not the T097 report title'),
            @(($validReport + "표본 시각(UTC): 1 = 2026-12-20T03:00:00.000Z`n"), '2 sample-time line(s) (expected exactly 1)'),
            @(($validReport.Replace('2 = 2026-12-20T03:10:00.250Z', '2 = 2026-12-20 03:10')), 'sample-time entry 2 unreadable'),
            @(($validReport.Replace('2 = 2026-12-20T03:10:00.250Z', '3 = 2026-12-20T03:10:00.250Z')), 'sample-time entry 2 unreadable'),
            @(($validReport + "- 메모: RAM_BUDGET_TESTS_INTERVAL_SEC가 남아 있었다`n"), 'harness interval override banner present (RAM_BUDGET_TESTS_INTERVAL_SEC)'),
            @(($validReport.Replace('- 표본: 3회 · 간격 600 s', '- 표본: 3회 · 간격 60 s')), 'sample header says 3 sample(s), interval 60 s (expected 3, >= 600 s)'),
            @('', 'empty file')
        )
        $bad = @()
        $n = 0
        foreach ($c in $cases) {
            $n++
            $x = & $m { param($t) Test-RamReport $t 3 600 } $c[0]
            $got = @($x.problems) -join '; '
            if (-not (Test-Same $got $c[1]) -or ($x.ok -ne [string]::IsNullOrEmpty($c[1]))) { $bad += "case $n -> ok=$($x.ok) problems=[$got] want [$($c[1])]" }
        }
        Assert 'F12-2: report table' ($bad.Count -eq 0) ($bad -join ' || ')
    }
    Test-Case 'F13' 'Get-TaskLineState and Test-ReportCommitted (report-0 gate): valid report never reads tasks.md; absent/invalid -> [gate] while T101 unchecked, FAIL when checked, FAIL when the T101 state is unknown' {
        $g = Mod 'Get-TaskLineState'
        $bad = @()
        foreach ($c in @(
                @(@('- [ ] T101 x'), 'unchecked', 0), @(@('- [X] T101 x'), 'checked', 0), @(@('- [x] T101 x'), 'checked', 0),
                @(@('  - [ ] T101 x'), '', 0), @(@('- [ ] T1010 x'), '', 0), @(@('- [ ] T101'), '', 0), @(@('* [ ] T101 x'), '', 0),
                @(@('- [ ] T101 a', '- [X] T101 b'), '', 2))) {
            $x = & $g { param($l) Get-TaskLineState $l 'T101' } $c[0]
            $wantErr = if ([string]::IsNullOrEmpty($c[1])) { "tasks.md has $($c[2]) task line(s) for T101 (expected exactly 1 line starting with '- [ ] T101 ', '- [X] T101 ' or '- [x] T101 ')" } else { $null }
            if (-not (Test-Same ([string]$x.state) $c[1]) -or -not (Test-Same ([string]$x.error) ([string]$wantErr))) { $bad += "[$($c[0] -join ' / ')] -> state=[$($x.state)] error=[$($x.error)]" }
        }
        Assert 'F13-1: task line table (exact prefix, one line only)' ($bad.Count -eq 0) ($bad -join ' || ')
        $m = Mod 'Test-ReportCommitted'
        $okRep = @{ exists = $true; text = $validReport; error = $null }
        $absent = @{ exists = $false; text = $null; error = $null }
        $knob = @{ exists = $true; text = $knobReport; error = $null }
        $unread = @{ exists = $true; text = $null; error = 'access denied' }
        $tUnchecked = { @{ lines = @('- [ ] T101 x'); error = $null } }
        $tChecked = { @{ lines = @('- [X] T101 x'); error = $null } }
        $tError = { @{ lines = @(); error = 'tasks.md is not a readable file: specs/003-platform-foundation/tasks.md' } }
        $tDup = { @{ lines = @('- [ ] T101 a', '- [x] T101 b'); error = $null } }
        $tThrow = { throw 'tasks.md must not be read for a valid report' }
        function TRC($rep, $tasks) { return @(& $m { param($r, $t) Test-ReportCommitted $r $t 'specs/003-platform-foundation/ram-report.md' 'T101' 3 600 } $rep $tasks) }
        $rows = @(
            @($okRep, $tThrow, 'PASS', $want['report-0-valid']),
            @($okRep, $tChecked, 'PASS', $want['report-0-valid']),
            @($absent, $tUnchecked, 'FAIL', (Want-Gate $want['report-0-absent'])),
            @($absent, $tChecked, 'FAIL', (Want-Checked $want['report-0-absent'])),
            @($knob, $tUnchecked, 'FAIL', (Want-Gate $want['report-0-knob'])),
            @($knob, $tChecked, 'FAIL', (Want-Checked $want['report-0-knob'])),
            @($unread, $tChecked, 'FAIL', (Want-Checked "$reportRel unreadable: access denied")),
            @($absent, $tError, 'FAIL', "$($want['report-0-absent']), and the state of T101 is unknown: tasks.md is not a readable file: specs/003-platform-foundation/tasks.md"),
            @($absent, $tDup, 'FAIL', "$($want['report-0-absent']), and tasks.md has 2 task line(s) for T101 (expected exactly 1 line starting with '- [ ] T101 ', '- [X] T101 ' or '- [x] T101 ')")
        )
        $bad = @()
        $n = 0
        foreach ($row in $rows) {
            $n++
            $x = $null
            try { $x = TRC $row[0] $row[1] } catch { $x = @('EXCEPTION', $_.Exception.Message) }
            if (-not ((Test-Same ([string]$x[0]) $row[2]) -and (Test-Same ([string]$x[1]) $row[3]))) { $bad += "row $n -> [$($x -join ' :: ')] want [$($row[2]) :: $($row[3])]" }
        }
        Assert 'F13-2: report x T101 state table' ($bad.Count -eq 0) ($bad -join ' || ')
    }
    Test-Case 'F14' 'Format-Report -> Test-RamReport agreement: a 600 s run without the knob is accepted, the same run with the knob banner and a 1 s knob run are rejected (writer and validator cannot drift)' {
        $f = Mod 'Format-Report'
        $t = Mod 'Test-RamReport'
        $t0 = [DateTime]::new(2026, 12, 20, 3, 0, 0, [DateTimeKind]::Utc)
        function Ctx([double[]]$offsets, [int]$interval, [bool]$knob) {
            $i = 0
            $s = @(foreach ($o in $offsets) { $i++; @{ index = $i; start = $t0.AddSeconds($o); nodes = @{ ok = $true; error = ''; mi = @{ $nodeA = [int64]6267; $nodeB = [int64]3012 } }; pods = @{ ok = $true; error = ''; mi = @{} } } })
            return @{ samples = $s; interval = $interval; knobApplied = $knob; roles = @{ ok = $true; platform = $nodeA; data = $nodeB; error = '' }
                budget = @{ platform = [decimal]9; data = [decimal]8 }; plan = @{ platform = '8.6'; data = '3.6' }; verdict = @{ platform = 'PASS'; data = 'PASS' }
                requests = @{ ok = $false; errors = @() }; requestsError = 'not evaluated'; top = @{ ok = $false; rows = @(); error = 'not evaluated' }
                results = @(@{ id = 'ram-1'; status = 'PASS'; detail = 'x' }) }
        }
        $text1 = & $f { param($c) Format-Report $c } (Ctx @(0, 600, 1200) 600 $false)
        $v1 = & $t { param($x) Test-RamReport $x 3 600 } $text1
        Assert 'F14-1: a written 600 s report passes report-0' ($v1.ok -and (Test-Same $v1.summary '3 samples at 2026-12-20T03:00:00.000Z, 2026-12-20T03:10:00.000Z, 2026-12-20T03:20:00.000Z UTC (gaps 600 s, 600 s; >= 600 s), no harness interval override')) "ok=$($v1.ok) problems=[$(@($v1.problems) -join '; ')] summary=[$($v1.summary)]"
        $text2 = & $f { param($c) Format-Report $c } (Ctx @(0, 600, 1200) 600 $true)
        $v2 = & $t { param($x) Test-RamReport $x 3 600 } $text2
        Assert 'F14-2: the banner alone makes a written report fail report-0' ((-not $v2.ok) -and (Test-Same (@($v2.problems) -join '; ') 'harness interval override banner present (RAM_BUDGET_TESTS_INTERVAL_SEC)')) "problems=[$(@($v2.problems) -join '; ')]"
        $text3 = & $f { param($c) Format-Report $c } (Ctx @(0, 1, 2) 1 $true)
        $v3 = & $t { param($x) Test-RamReport $x 3 600 } $text3
        Assert 'F14-3: a written 1 s knob report fails with banner, header and both gaps' ((-not $v3.ok) -and (Test-Same (@($v3.problems) -join '; ') 'harness interval override banner present (RAM_BUDGET_TESTS_INTERVAL_SEC); sample header says 3 sample(s), interval 1 s (expected 3, >= 600 s); samples 1 and 2 only 1 s apart (expected >= 600 s); samples 2 and 3 only 1 s apart (expected >= 600 s)')) "problems=[$(@($v3.problems) -join '; ')]"
    }
    Test-Case 'F15' 'Resolve-OciSessionGate (review F4): exit 0 -> continue; exit 1 with an expired/absent-session line (also after warnings) -> SKIP; usage error exit 2, missing profile, other profile, start failure, timeout, silent exit, exit 3 -> [env] FAIL' {
        $m = Mod 'Resolve-OciSessionGate'
        $skip = { param($line) "svc-verify session is not valid (oci session validate --local exit 1: $line) -- renew with 'oci session authenticate --profile-name svc-verify'; SKIP, not PASS" }
        $fail = { param($code, $why) "[env] oci --profile svc-verify session validate --local failed (exit ${code}: $why) -- not an expired or absent session (CLI, profile or config problem)" }
        $rows = @(
            @(0, 'Session is valid until 2026-12-11 13:00:00', $null, $null),
            @(1, 'Session has expired', 'SKIP', (& $skip 'Session has expired')),
            @(1, "WARNING: Permissions on ~\.oci\config are too open.`nSession has expired", 'SKIP', (& $skip 'Session has expired')),
            @(1, 'ERROR: No security_token_file was found in config for profile: svc-verify', 'SKIP', (& $skip 'ERROR: No security_token_file was found in config for profile: svc-verify')),
            @(1, "ERROR: 'security_token_file' not found: ~\.oci\sessions\svc-verify\token", 'SKIP', (& $skip "ERROR: 'security_token_file' not found: ~\.oci\sessions\svc-verify\token")),
            @(1, 'ERROR: No security_token_file was found in config for profile: DEFAULT', 'FAIL', (& $fail 1 'ERROR: No security_token_file was found in config for profile: DEFAULT')),
            @(2, "Usage: oci session validate [OPTIONS]`nTry 'oci session validate -h' for help.`n`nError: No such option: --local", 'FAIL', (& $fail 2 'Error: No such option: --local')),
            @(1, "ERROR: Profile 'svc-verify' not found in config file ~\.oci\config", 'FAIL', (& $fail 1 "ERROR: Profile 'svc-verify' not found in config file ~\.oci\config")),
            @(-1, 'could not start oci.exe: The system cannot find the file specified.', 'FAIL', (& $fail -1 'could not start oci.exe: The system cannot find the file specified.')),
            @(-1, "timed out after 120s (process tree killed). partial`nmore", 'FAIL', (& $fail -1 'timed out after 120s (process tree killed). partial')),
            @(1, '', 'FAIL', (& $fail 1 '(no output)')),
            @(3, 'Session has expired', 'FAIL', (& $fail 3 'Session has expired'))
        )
        $bad = @()
        $n = 0
        foreach ($row in $rows) {
            $n++
            $x = & $m { param($r) Resolve-OciSessionGate $r 'svc-verify' } @{ code = [int]$row[0]; err = [string]$row[1]; out = '' }
            if ($null -eq $row[2]) { if ($null -ne $x) { $bad += "row $n -> [$($x -join ' :: ')] want continue" }; continue }
            if ($null -eq $x -or -not ((Test-Same ([string]$x[0]) $row[2]) -and (Test-Same ([string]$x[1]) $row[3]))) { $bad += "row $n -> [$(@($x) -join ' :: ')] want [$($row[2]) :: $($row[3])]" }
        }
        Assert 'F15-1: session gate table' ($bad.Count -eq 0) ($bad -join ' || ')
    }
    Test-Case 'F16' 'Wait-UntilDue (review N1): a sleep that wakes early (Windows timer granularity, -10.9 ms measured) -> reads the clock again and sleeps again -> sample start >= due, so spacing >= interval; due reached or past -> no sleep; -Measure waits only through it' {
        $m = Mod 'Wait-UntilDue'
        $t0 = [DateTime]::new(2026, 12, 20, 3, 0, 0, [DateTimeKind]::Utc)
        # 가짜 시계 · 잠(주입): k번째 잠은 요청 ms에서 $early[k] ms를 덜 자고 깬다(없으면 정확히). 시계는 tick 단위로만 움직인다(AddMilliseconds의 반올림을 피한다).
        #   잠이 12번을 넘으면 던진다 — 끝나지 않는 고리(0 ms 잠 · 시계를 다시 읽지 않음)가 하네스를 붙잡지 않고 이 행의 FAIL로 드러난다.
        #   F16-1은 잠 요청 ms 순서까지 고정한다(의도 — 남은 시간만큼 한 번에 잔다) — 다른 대기 방식(예: 20 ms 폴링)으로 바꾸면 이 표를 함께 고친다.
        function Run-Wait([int]$interval, [double]$nowAfterSec, [double[]]$early) {
            $st = @{ t = $t0.AddTicks([int64]($nowAfterSec * 10000000)); asked = [Collections.Generic.List[int]]::new(); early = $early }
            $now = { $st.t }.GetNewClosure()
            $sleep = {
                param($ms)
                if ($st.asked.Count -ge 12) { throw 'sleep called more than 12 times (the wait does not end)' }
                $k = $st.asked.Count
                $st.asked.Add([int]$ms)
                $e = if ($k -lt $st.early.Count) { [double]$st.early[$k] } else { [double]0 }
                $st.t = $st.t.AddTicks([int64](([double]$ms - $e) * 10000))
            }.GetNewClosure()
            $due = $t0.AddSeconds($interval)
            $start = & $m { param($d, $n, $s) Wait-UntilDue $d $n $s } $due $now $sleep
            return @{ start = $start; due = $due; asked = @($st.asked); clock = $st.t }
        }
        # 행 = 간격 s · 앞 표본 시작(t0) 뒤 지금(s) · 일찍 깨는 ms 목록 · 기대 잠 요청(ms) · 기대 표본 시작(t0 뒤 s)
        $rows = @(
            @(600, 0.5, @(10.9), @(599500, 11), 600.0001),        # 실측 꼴: 첫 잠이 10.9 ms 일찍 깬다 → 남은 11 ms를 다시 잔다
            @(600, 0.5, @(10.9, 0.5), @(599500, 11, 1), 600.0006), # 두 번 일찍 깬다 → 세 번째 잠(1 ms 미만 남음도 1 ms로 올린다)
            @(600, 599.9998, @(), @(1), 600.0008),                  # 남은 0.2 ms → 1 ms(0 ms 잠으로 헛돌지 않는다)
            @(600, 600, @(), @(), 600),                             # 정확히 due → 자지 않는다(같음은 통과)
            @(0, 0.3, @(), @(), 0.3)                                # 간격 0(손잡이) · due가 지났다 → 자지 않는다
        )
        $bad = @()
        $n = 0
        foreach ($row in $rows) {
            $n++
            try {
                $x = Run-Wait $row[0] $row[1] $row[2]
                $wantStart = $t0.AddTicks([int64]([double]$row[4] * 10000000))
                $gap = if ($x.start -is [DateTime]) { ($x.start - $t0).TotalSeconds } else { [double]::NaN }
                $problems = @()
                if (-not ($x.start -is [DateTime])) { $problems += "start is not a DateTime ($(if ($null -eq $x.start) { 'null' } else { $x.start.GetType().Name }))" }
                elseif ($x.start -lt $x.due) { $problems += "start $(($x.start - $t0).TotalSeconds) s < due $($row[0]) s (spacing below the interval)" }
                if (($x.start -is [DateTime]) -and $x.start -ne $x.clock) { $problems += "start is not the clock reading that ended the wait (start $gap s, clock $(($x.clock - $t0).TotalSeconds) s)" }
                if (-not (Test-Same ($x.asked -join ',') ($row[3] -join ','))) { $problems += "sleeps [$($x.asked -join ',')] want [$($row[3] -join ',')]" }
                if (($x.start -is [DateTime]) -and $x.start -ne $wantStart) { $problems += "start $gap s want $($row[4]) s" }
                if ($problems.Count -gt 0) { $bad += "row $n -> $($problems -join '; ')" }
            } catch { $bad += "row $n -> EXCEPTION $($_.Exception.Message)" }
        }
        Assert 'F16-1: early-waking sleep -> waits again -> spacing >= interval (wait table)' ($bad.Count -eq 0) ($bad -join ' || ')
        # -Measure의 표본 대기는 이 함수로만 한다: 하네스 파일의 Start-Sleep은 Wait-UntilDue 안에만 있고, 최상위에서 Wait-UntilDue를 한 번 불러 그 값을 $start에 넣는다
        $tk = $null; $pe = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($harnessPath, [ref]$tk, [ref]$pe)
        function Owner($node) { $p = $node.Parent; while ($null -ne $p -and -not ($p -is [System.Management.Automation.Language.FunctionDefinitionAst])) { $p = $p.Parent }; if ($null -eq $p) { return '<top>' }; return $p.Name }
        $sleepCalls = @($ast.FindAll({ param($a) ($a -is [System.Management.Automation.Language.CommandAst]) -and ([string]::Equals([string]$a.GetCommandName(), 'Start-Sleep', [StringComparison]::OrdinalIgnoreCase) -or [string]::Equals([string]$a.GetCommandName(), 'sleep', [StringComparison]::OrdinalIgnoreCase)) }, $true))
        $waitCalls = @($ast.FindAll({ param($a) ($a -is [System.Management.Automation.Language.CommandAst]) -and [string]::Equals([string]$a.GetCommandName(), 'Wait-UntilDue', [StringComparison]::OrdinalIgnoreCase) }, $true))
        $sleepOwners = @($sleepCalls | ForEach-Object { Owner $_ })
        $assigned = @($waitCalls | Where-Object { (Test-Same (Owner $_) '<top>') -and ($_.Parent.Parent -is [System.Management.Automation.Language.AssignmentStatementAst]) -and (Test-Same ([string]$_.Parent.Parent.Left.Extent.Text) '$start') })
        Assert 'F16-2: Start-Sleep only inside Wait-UntilDue; the sampling loop assigns $start = Wait-UntilDue … once' ((Test-Same ($sleepOwners -join ',') 'Wait-UntilDue') -and $waitCalls.Count -eq 1 -and $assigned.Count -eq 1) "Start-Sleep owners=[$($sleepOwners -join ',')] Wait-UntilDue calls=$($waitCalls.Count) assigned-to-start=$($assigned.Count)"
    }

    foreach ($o in $script:only) {
        if (@($script:known | Where-Object { Test-Same $_ $o }).Count -eq 0) { $script:fail++; Write-Host "FAIL filter -- unknown case id '$o' in RAM_BUDGET_HARNESS_TESTS_ONLY (known: $($script:known -join ','))" }
    }
} finally {
    Remove-Fixture
}
# 실제 보고 파일은 이 하네스가 건드리지 않는다(픽스처 사본만 쓴다)
$realAfter = Get-FileState $realReport
Assert 'Z01: the real specs/003-platform-foundation/ram-report.md is unchanged by this harness run' (Test-Same $realBefore $realAfter) "before=$realBefore after=$realAfter"

Write-Host "elapsed: $([Math]::Round($script:sw.Elapsed.TotalSeconds, 1)) s"
$suffix = ''
if ($script:only.Count -gt 0) { $suffix += " (filtered: $($script:only -join ','))" }
if ($scriptOverride) { $suffix += " (script override: $([IO.Path]::GetFileName($harnessPath)))" }
Write-Host "`n$($script:pass) passed, $($script:fail) failed$suffix"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }
