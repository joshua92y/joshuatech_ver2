# tests/platform/cutover.tests.ps1 — US8 v1 정리·도메인 전환 단언 (T103, test-first)
# Run(에이전트 · tester · 러너): pwsh -NoProfile -File tests/platform/cutover.tests.ps1 [-RenderDeleted] [-FlyDeleted]
#      (보통은 tests/platform/run-platform-tests.ps1이 인자 없이 실행한다 — 이 파일은 kubectl을 쓰지 않는다)
# Run(운영자 전용): pwsh -NoProfile -File tests/platform/cutover.tests.ps1 -Operator -JtOpsKeyPath <jt-ops 개인 키 경로> [-RenderDeleted] [-FlyDeleted]
# Exit 0 = 실패 0(SKIP 허용), 1 = 실패 ≥ 1. 외부 프레임워크 없음(cluster.tests.ps1과 같은 자체 완결 구조 — 러너는 flat 발견만).
# 출력: 항목별 `PASS|FAIL|SKIP <id>: …` 한 줄(항상 23줄 — ID마다 정확히 1줄), 마지막 줄 `N passed, N failed, N skipped`.
# 단위 테스트: tests/scripts/cutover-tests.tests.ps1(가짜 gh · dig · curl · oci · ssh · cloudflared 심 · 합성 기록 — 실제 외부 접근 없음).
#
# 단언(tasks.md T103 · spec US8 AC1–AC4 · quickstart §US8):
#   v1-wf          gh api(GET) repos/joshua92y/joshtech/contents/.github/workflows — 기본 브랜치의 *.yml|*.yaml 파일마다 최상위 on: 의 이벤트 집합이
#                  정확히 [workflow_dispatch](AC1). on: 은 자체 해석기(Get-WorkflowEvents)로 읽는다 — 스칼라 · 흐름/블록 시퀀스 · 블록/흐름 매핑 ·
#                  따옴표 키 · 주석을 다루고, 앵커 · 별칭 · 태그 · 블록 스칼라 · 병합 키 · 복합 키 · 여러 문서 · 탭 들여쓰기처럼 확신할 수 없는 모양은
#                  "unparseable"로 FAIL이다(fail closed). 파일 0개도 FAIL(빈 목록은 증거가 아니다). 다른 브랜치의 워크플로는 보지 않는다(과제 문면 = contents API 기본 브랜치).
#   v1-secrets     gh api(GET) repos/joshua92y/joshtech/actions/secrets — total_count 0 · 목록 0(T012에서 삭제, T105는 잔여 확인).
#   oci-instances  oci --profile svc-verify(세션 토큰) compute instance list — TERMINATED가 아닌 인스턴스 OCID 집합 = 기록값 2개 정확히(AC2).
#   oci-running    기록된 두 인스턴스가 RUNNING.
#   oci-shape      기록된 두 인스턴스의 shape · OCPU · 메모리 = instances.tf 기록값(AC2 "OCID·shape·메모리가 그대로").
#   dns-api · dns-mainapi   A · AAAA 질의 모두 빈 응답(NXDOMAIN 또는 NOERROR 무응답 — SERVFAIL · 시간 초과는 빈 응답이 아니라 FAIL).
#   dns-admin · dns-traefik · dns-apex · dns-preview
#                  A 레코드 ≥ 1, 전부 Cloudflare IPv4 공표 대역 안, 노드 A IP 직접 응답 0, CNAME 0(프록시 레코드는 CNAME을 드러내지 않는다 —
#                  CNAME이 보이면 DNS-only 또는 Pages 잔재다. Pages 주소도 Cloudflare 대역이라 A만 보면 가짜 PASS가 된다).
#   dns-origin     정적: infra/cloudflare/dns.tf node_a_hosts ⊇ {admin, traefik}, 그 리소스가 type A · content = var.node_a_reserved_ip · proxied = true,
#                  variables.tf node_a_reserved_ip가 IPv4 — "오리진 노드 A"는 프록시 뒤라 DNS로 보이지 않으므로 desired state로 증명한다
#                  (라이브 표류는 tests/infra/tofu.tests.ps1의 0-변경 plan이 잡는다).
#   http-apex      curl GET https://joshuatech.dev/api/health(리디렉션 미추적) → 200(또는 identity-admin 장애 시 BFF의 503) + cf-ray + x-request-id(UUID —
#                  BFF가 crypto.randomUUID()로 단다: v1 Pages · 다른 오리진과 가르는 표식).
#   http-preview   curl GET https://preview.joshuatech.dev/ → 302, Location = https://joshua-tech.cloudflareaccess.com/cdn-cgi/access/login/… + cf-ray.
#   ssh-client     (운영자) PATH의 cloudflared --version = 2026.5.1(plan A12 · FR-044 핀). 주의: 런북 bootstrap.md T039 ⑥은 운영자 워크스테이션을
#                  2026.8.3으로 두고 핀 유지/폐기를 서비스 토큰 VD 뒤로 미뤘다 — 그 결정 전에는 이 항목이 FAIL이 정상이다(값을 바꾸지 않는다).
#   ssh-a-os · ssh-b-os     (운영자) 터널 경유 SSH에서 lsb_release -is/-rs = Ubuntu / 24.04.
#   ssh-a-keys · ssh-b-keys (운영자) 세션 사용자 ubuntu, ~ubuntu/.ssh/authorized_keys의 비어 있지 않은 줄이 정확히 1줄이고 그 키(형식 + 본문)가 jt-ops
#                  공개 키와 같다(구 키 0). 출력은 지문(SHA256:…)만 — 키 본문 · 주석은 찍지 않는다.
#   ssh-logout     (운영자) Access 세션 종료: 토큰 디렉터리(기본 ~/.cloudflared)의 *-token 파일(*-org-token 포함)을 지우고(cert.pem 등 다른 파일은
#                  건드리지 않는다) `cloudflared access …` 프로세스가 남지 않았는지 본다(5초 유예). cloudflared에는 `access logout` 하위 명령이 없다
#                  (.claude/rules/infra.md jt-ops 규칙 — 2026.8.3 실측) — 과제 문면의 "cloudflared access logout"을 규칙의 종료 절차로 이행한다.
#                  리스너가 남아 있으면 FAIL(PID · 하위 명령만 출력 — 명령줄은 찍지 않는다).
#   old-bv         (운영자) 운영자 OCI 프로파일로 bv boot-volume list + compute boot-volume-attachment list(기록된 AD마다) — 살아 있는(TERMINATED ·
#                  TERMINATING 아닌) 부트 볼륨 가운데 ATTACHED 아닌 것 0개, 기록된 두 인스턴스마다 ATTACHED 부트 볼륨 정확히 1개.
#                  svc-verify(그룹 joshuatech-verify: read instance-family)에는 volume-family 읽기가 없어 운영자 자격이 필요하다.
#   v1-render · v1-fly      사용자 확인 입력 -RenderDeleted(웹서비스 portfolio-django-admin · Postgres my-db) · -FlyDeleted(앱 joshtech-api) — T105.
#
# 기록값(저장소 안의 단일 출처 — 이 파일에 OCID · IP 리터럴을 두지 않는다):
#   infra/oci/import.tf      import { to = oci_core_instance.node_a|node_b  id = "<OCID>" } — 인스턴스 import는 정확히 그 둘이어야 한다
#   infra/oci/providers.tf   variable "compartment_ocid" default(루트 컴파트먼트 = 테넌시)
#   infra/oci/instances.tf   resource "oci_core_instance" "node_a|node_b"의 최상위(2칸 들여쓰기) availability_domain · display_name · shape + shape_config의 ocpus · memory_in_gbs
#   infra/cloudflare/variables.tf · dns.tf   node_a_reserved_ip default · node_a_hosts · cloudflare_dns_record.node_a
#   기록 파일을 못 읽으면 그 항목은 FAIL이다(세션이 없어도 SKIP이 아니다 — 저장소 상태 문제).
#
# 게이트(어느 SKIP도 PASS로 세지 않는다):
#   - gh · DNS · HTTP · 기록 파일: SKIP 경로 없음. gh · curl · 리졸버 부재와 조회 실패는 FAIL(fail closed).
#     gh는 컨트롤러 세션의 gh(읽기 전용 GET만 — 머지 결정 동작은 .claude/rules/infra.md에 따라 금지).
#   - oci-*: 기록값을 읽은 뒤 oci CLI가 없거나 `oci session validate --profile svc-verify`가 실패하면 SKIP(세션 미제공 — 운영자가
#     `oci session authenticate --profile-name svc-verify`로 연다). 세션이 있는데 instance list가 실패하면 FAIL.
#     OCI_CLI_AUTH가 설정돼 있으면 그 값을 존중하고, 아니면 --auth security_token을 붙인다(cluster.tests.ps1과 같은 규칙).
#   - -Operator가 없으면 ssh-* 6줄 · old-bv는 SKIP이고 ssh · cloudflared · 운영자 프로파일 oci를 부르지 않으며 토큰 파일도 건드리지 않는다.
#     -Operator는 운영자만 준다 — 운영자 자격(jt-ops 개인 키 · 운영자 OCI 프로파일)을 쓰기 때문이다. 에이전트 · tester · 러너는 절대 주지 않는다
#     (.claude/rules/infra.md 자격 경계). -Operator인데 -JtOpsKeyPath가 없거나 파일이 없으면 SKIP이 아니라 FAIL(사용 오류)이다.
#
# 운영자 모드 세부:
#   - SSH: ssh -o ProxyCommand="cloudflared access ssh --hostname ssh-{a,b}.joshuatech.dev" -o IdentitiesOnly=yes -i <jt-ops 키>
#     -o StrictHostKeyChecking=yes -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=4 -l ubuntu <-SshHostA|-SshHostB> '<고정 원격 명령>'.
#     ProxyCommand의 맨이름 cloudflared는 ssh가 따로 해석한다 — ssh-client는 PowerShell이 PATH에서 처음 찾은 cloudflared를 보고, ssh도 같은 파일로
#     해석한다고 가정한다 — 검증하지 않았다(PASS 문구의 '(not verified here)'와 같은 수준). 어긋날 수 있는 이유도 추정이다: Win32-OpenSSH가
#     ProxyCommand를 어떻게 띄우는지(CreateProcess 직접 · 셸 경유)는 확인하지 않았고, CreateProcess가 파일 이름만으로 찾는다면 문서상
#     ssh.exe 디렉터리 · 현재 디렉터리 · System32 · System · Windows 디렉터리를 PATH보다 먼저 보므로(여기서 확인하지 않음) 다른 파일이 잡힐 수 있다.
#     호스트 별칭(기본 ssh-a · ssh-b — 런북 T039 ⑤a의 ~/.ssh/config)은 known_hosts 조회에만 쓰인다. 알려지지 않은 호스트 키는 거부된다(묻지 않는다). passphrase · Access 브라우저 로그인은 대화형이다(stderr는 콘솔로).
#     원격 명령은 읽기 전용 고정 문자열($RemoteCommand — sudo · 쓰기 없음).
#   - -JtOpsPublicKeyPath를 주지 않으면 <-JtOpsKeyPath>.pub을 읽는다(공개 키만 — 개인 키 내용은 읽지 않는다). 형식은 ssh-ed25519 또는
#     sk-ssh-ed25519@openssh.com만(.claude/rules/infra.md jt-ops 규칙 · host-prep.sh NEW_PUBKEY와 같은 제한).
#   - -CloudflaredTokenDir: Access 토큰 캐시 디렉터리(기본 ~/.cloudflared · Windows %USERPROFILE%\.cloudflared). -OperatorOciProfile: 기본 DEFAULT.
#
# 환경 변수:
#   JT_CUTOVER_RESOLVER         DNS 리졸버 고정: dig | Resolve-DnsName. 미설정 = dig가 PATH에 있으면 dig, 없으면 Resolve-DnsName(Windows DnsClient),
#                               둘 다 없으면 dns-* FAIL. 고정한 리졸버가 없으면 다른 리졸버로 넘어가지 않고 FAIL이다.
#                               dig = `dig +nocmd +noall +comments +answer +time=5 +tries=2 <이름> <형식>`(HEADER status로 NXDOMAIN · SERVFAIL을 가른다 —
#                               +short는 SERVFAIL도 빈 출력이라 쓰지 않는다). Resolve-DnsName = -DnsOnly -NoHostsFile(hosts 파일 · LLMNR 미사용).
#   JT_CUTOVER_PROCESS_FIXTURE  하네스 전용 — ssh-logout이 Get-Process 대신 읽는 프로세스 표(줄 = PID TAB 명령줄). 운영에서는 설정하지 않는다.
#                               설정돼 있으면(하네스 모드) -CloudflaredTokenDir 없이는 토큰을 지우지 않고 ssh-logout FAIL이다(Resolve-TokenDir) —
#                               하네스가 실제 ~/.cloudflared를 건드리지 못하게 하는 둘째 겹(첫째 겹 = 하네스가 늘 픽스처 경로를 넘긴다).
#
# 비밀 · 개인 정보: 토큰 · 키 본문 · 명령줄은 출력하지 않는다. 비-Cloudflare 주소(옛 오리진 등)와 노드 A IP는 FAIL 문구에 찍지 않는다(개수 · 종류만).
#   네이티브 stdout/stderr는 반환 전에 홈 디렉터리 → ~ 로 마스킹한다.
param(
    [switch]$Operator,
    [string]$JtOpsKeyPath = '',
    [string]$JtOpsPublicKeyPath = '',
    [string]$SshHostA = 'ssh-a',
    [string]$SshHostB = 'ssh-b',
    [string]$CloudflaredTokenDir = '',
    [string]$OperatorOciProfile = 'DEFAULT',
    [switch]$RenderDeleted,
    [switch]$FlyDeleted
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false   # 자식 프로세스의 0이 아닌 종료 코드를 예외로 바꾸지 않는다
$script:pass = 0
$script:fail = 0
$script:skip = 0

# ---------- 계약값 ----------
$V1Repo = 'joshua92y/joshtech'
$Zone = 'joshuatech.dev'
# Cloudflare 공표 IPv4 대역(https://www.cloudflare.com/ips-v4) — infra/bootstrap/traefik-config.yaml trustedIPs · tests/infra/tofu.tests.ps1과 같은 목록
# (하네스 F05가 traefik-config.yaml과 집합 일치를 단언한다 — 목록이 바뀌면 세 곳을 함께 고친다).
$CloudflareIpv4 = @(
    '173.245.48.0/20', '103.21.244.0/22', '103.22.200.0/22', '103.31.4.0/22', '141.101.64.0/18',
    '108.162.192.0/18', '190.93.240.0/20', '188.114.96.0/20', '197.234.240.0/22', '198.41.128.0/17',
    '162.158.0.0/15', '104.16.0.0/13', '104.24.0.0/14', '172.64.0.0/13', '131.0.72.0/22'
)
# 미결 L3(사용자 결정 · T106/T107): 핀 유지(워크스테이션을 2026.5.1로 교체) vs 폐기(승인 문서 개정) — bootstrap.md T039 ⑥(2026.8.3 유지)과 충돌, 결정 전 값은 그대로.
$CloudflaredPin = '2026.5.1'                              # plan A12 · spec FR-044 — 워크스테이션 클라이언트 핀(머리 주석 ssh-client 주의)
$AccessLoginHost = 'joshua-tech.cloudflareaccess.com'    # Zero Trust 팀 도메인(계약) — Location 호스트 정확 일치
$AccessLoginPathPrefix = '/cdn-cgi/access/login/'
$ExpectedOsId = 'Ubuntu'
$ExpectedOsRelease = '24.04'
$JtOpsKeyTypes = @('ssh-ed25519', 'sk-ssh-ed25519@openssh.com')
$SshKeyTypes = @('ssh-ed25519', 'sk-ssh-ed25519@openssh.com', 'ssh-rsa', 'ssh-dss', 'ecdsa-sha2-nistp256', 'ecdsa-sha2-nistp384', 'ecdsa-sha2-nistp521', 'sk-ecdsa-sha2-nistp256@openssh.com')
# 원격 명령(읽기 전용 · 고정): 세션 사용자 · OS · authorized_keys를 구획 표식으로 나눠 한 번에 읽는다(노드마다 SSH 1회 — passphrase 입력 1회).
$RemoteCommand = 'echo ==user==; id -un; echo ==os-id==; lsb_release -is; echo ==os-release==; lsb_release -rs; echo ==authorized_keys==; cat ~ubuntu/.ssh/authorized_keys; echo ==end=='
$SvcVerifyProfile = 'svc-verify'
$ToolTimeoutSec = 60
$OciTimeoutSec = 120
$LogoutGraceSec = 5
$repoRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))

# ---------- 결과 헬퍼 ----------
function Clip([string]$s, [int]$max = 800) {
    if ($null -eq $s) { return '' }
    $s = ($s -replace "`r`n", ' ') -replace "`n", ' '
    if ($s.Length -gt $max) { return $s.Substring(0, $max) + '...' } else { return $s }
}
function Emit([string]$id, [string]$status, [string]$detail) {
    switch ($status) {
        'PASS' { $script:pass++ }
        'SKIP' { $script:skip++ }
        default { $script:fail++; $status = 'FAIL' }
    }
    Write-Host "$status ${id}: $(Clip $detail)"
}
function Pass([string]$id, [string]$detail) { Emit $id 'PASS' $detail }
function Fail([string]$id, [string]$detail) { Emit $id 'FAIL' $detail }
function Skip([string]$id, [string]$detail) { Emit $id 'SKIP' $detail }
# 단언 래퍼: $body는 @('PASS'|'FAIL'|'SKIP', detail)을 돌려준다(마지막 두 원소 — 본문의 우발적 출력이 앞에 섞여도 판정이 흔들리지 않는다).
# 예외는 FAIL이다.
function Check([string]$id, [scriptblock]$body) {
    $status = 'FAIL'; $detail = ''
    try {
        $r = @(& $body)
        if ($r.Count -lt 2) { throw "assertion body returned $($r.Count) value(s), expected (status, detail)" }
        $status = [string]$r[$r.Count - 2]; $detail = [string]$r[$r.Count - 1]
    } catch { $status = 'FAIL'; $detail = "unhandled $($_.Exception.GetType().Name): $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }
    Emit $id $status $detail
}

# ---------- 문자열 · JSON 헬퍼(전부 ordinal) ----------
function Eq([string]$a, [string]$b) { return [string]::Equals($a, $b, [StringComparison]::Ordinal) }
function Contains($arr, [string]$v) { foreach ($x in @($arr)) { if (Eq "$x" $v) { return $true } }; return $false }
function First-Line([string]$s) {
    foreach ($l in @("$s" -split "\r?\n")) { if ($l.Trim().Length -gt 0) { return $l.Trim() } }
    return ''
}
function Prop($obj, [string]$name) {
    if ($null -eq $obj) { return $null }
    if ($obj -is [System.Collections.IDictionary]) {
        foreach ($k in $obj.Keys) { if (Eq "$k" $name) { return $obj[$k] } }
        return $null
    }
    foreach ($p in $obj.PSObject.Properties) { if (Eq $p.Name $name) { return $p.Value } }
    return $null
}
function PropArr($obj, [string]$name) { $v = Prop $obj $name; if ($null -eq $v) { return @() }; return @($v) }
function Mask-Text([string]$s) {
    if ([string]::IsNullOrEmpty($s)) { return $s }
    foreach ($h in @($HOME, $env:USERPROFILE)) {
        if ([string]::IsNullOrWhiteSpace($h)) { continue }
        $s = $s.Replace($h, '~', [StringComparison]::OrdinalIgnoreCase)
        $s = $s.Replace($h.Replace('\', '/'), '~', [StringComparison]::OrdinalIgnoreCase)
    }
    return $s
}
function Format-Ocid([string]$id) { if ([string]::IsNullOrEmpty($id)) { return '' }; if ($id.Length -le 8) { return $id }; return '...' + $id.Substring($id.Length - 8) }

# ---------- 도구 실행 ----------
# PATH에서 처음 찾히는 실행 파일(Application — .exe · .cmd 등 PATHEXT). 없으면 $null
function Resolve-Tool([string]$name) {
    $c = @(Get-Command -Name $name -CommandType Application -ErrorAction SilentlyContinue)
    if ($c.Count -eq 0) { return $null }
    return [string]$c[0].Source
}
# 비대화형 실행: stdin = 즉시 EOF(oci 세션 만료 시 "re-authenticate? [Y/n]"이 Abort로 끝난다), stdout/stderr UTF-8 수집, 시간 상한(넘으면 트리째 종료).
# -Oci: Windows oci.exe는 키 파일 권한 검사를 Windows PowerShell 5.1로 하는데 pwsh 7의 모듈 경로($PSHOME)가 섞이면 실패한다 — 자식 환경에서만 뺀다.
function Invoke-Process([string]$exe, [string[]]$argList, [int]$timeoutSec = 60, [switch]$Oci) {
    $psi = [Diagnostics.ProcessStartInfo]::new($exe)
    foreach ($a in @($argList)) { $psi.ArgumentList.Add([string]$a) }
    $psi.UseShellExecute = $false
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = [Text.UTF8Encoding]::new($false)
    $psi.StandardErrorEncoding = [Text.UTF8Encoding]::new($false)
    if ($Oci -and $IsWindows -and -not [string]::IsNullOrEmpty($env:PSModulePath)) {
        $psi.Environment['PSModulePath'] = (@($env:PSModulePath -split [IO.Path]::PathSeparator) | Where-Object { -not $_.StartsWith($PSHOME, [StringComparison]::OrdinalIgnoreCase) }) -join [IO.Path]::PathSeparator
    }
    $p = $null
    try { $p = [Diagnostics.Process]::Start($psi) }
    catch { return @{ out = ''; err = "failed to start $([IO.Path]::GetFileName($exe)): $($_.Exception.Message)"; code = -1; timedOut = $false } }
    $out = ''; $err = ''; $code = -1; $timedOut = $false
    try {
        try { $p.StandardInput.Close() } catch { }
        $ot = $p.StandardOutput.ReadToEndAsync()
        $et = $p.StandardError.ReadToEndAsync()
        $timedOut = -not $p.WaitForExit($timeoutSec * 1000)
        if ($timedOut) {
            try { $p.Kill($true) } catch { }
            [void]$p.WaitForExit(5000)
        } else { $p.WaitForExit() }
        [void]$ot.Wait(5000); [void]$et.Wait(5000)
        if ($ot.IsCompleted) { $out = $ot.Result }
        if ($et.IsCompleted) { $err = $et.Result }
        $code = if ($timedOut) { -1 } else { $p.ExitCode }
        if ($timedOut) { $err = "timed out after ${timeoutSec}s (process tree killed). $err" }
    } finally { $p.Dispose() }
    return @{ out = (Mask-Text $out); err = (Mask-Text "$err".Trim()); code = $code; timedOut = $timedOut }
}
# 대화형 실행(ssh): stdin · stderr는 콘솔 그대로(passphrase · Access 로그인 안내가 운영자에게 보인다), stdout만 수집.
function Invoke-Interactive([string]$exe, [string[]]$argList) {
    $prev = [Console]::OutputEncoding
    $out = @(); $code = -1; $err = ''
    try {
        try { [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false) } catch { }
        $out = & $exe @argList
        $code = $LASTEXITCODE
    } catch { $err = $_.Exception.Message; $code = -1 }
    finally { try { [Console]::OutputEncoding = $prev } catch { } }
    return @{ out = (Mask-Text (@($out | ForEach-Object { "$_" }) -join "`n")); err = (Mask-Text $err); code = $code }
}
function ConvertFrom-JsonStrict([string]$text, [string]$what, [switch]$NoEnumerate) {
    if ([string]::IsNullOrWhiteSpace($text)) { throw "empty output from $what (expected JSON)" }
    try {
        if ($NoEnumerate) { return , ($text | ConvertFrom-Json -Depth 64 -NoEnumerate) }
        return ($text | ConvertFrom-Json -Depth 64)
    } catch { throw "JSON parse failed for ${what}: $($_.Exception.Message)" }
}

# ---------- 기록 파일(HCL — tofu fmt 모양을 가정한 정규식 · 정확히 1회 일치만 인정) ----------
function Read-RecordText([string]$path) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return $null }
    return ([IO.File]::ReadAllText($path) -replace "`r`n", "`n")
}
# 블록 본문들: 머리 정규식(줄 시작) + '{' 줄부터 0열 '}' 줄까지
function Get-HclBlocks([string]$text, [string]$headPattern) {
    return @([regex]::Matches($text, "(?ms)^$headPattern\s*\{[^\n]*\n(.*?)^\}") | ForEach-Object { $_.Groups[1].Value })
}
# 블록 본문에서 정확히 $indent칸 들여쓴 속성 줄의 값(따옴표 문자열 또는 숫자). 반환 @(값 목록)
function Get-HclAttr([string]$body, [string]$name, [int]$indent, [switch]$Number) {
    $sp = ' ' * $indent
    $val = if ($Number) { '([0-9]+(?:\.[0-9]+)?)' } else { '"([^"]*)"' }
    return @([regex]::Matches($body, "(?m)^$sp$([regex]::Escape($name))[ \t]*=[ \t]*$val[ \t]*$") | ForEach-Object { $_.Groups[1].Value })
}
function Read-OciRecord([string]$dir) {
    $res = @{ ok = $false; error = $null; compartment = $null; nodes = [ordered]@{} }
    $probs = @()
    $t = @{}
    foreach ($f in @('import.tf', 'providers.tf', 'instances.tf')) {
        $x = Read-RecordText (Join-Path $dir $f)
        if ($null -eq $x) { $probs += "infra/oci/$f not found" } else { $t[$f] = $x }
    }
    if ($probs.Count -gt 0) { $res.error = $probs -join '; '; return $res }
    # import.tf — oci_core_instance import는 정확히 node_a · node_b 하나씩
    $imports = [ordered]@{}
    foreach ($b in @(Get-HclBlocks $t['import.tf'] 'import')) {
        $to = @([regex]::Matches($b, '(?m)^\s*to\s*=\s*(\S+)\s*$') | ForEach-Object { $_.Groups[1].Value })
        $id = @([regex]::Matches($b, '(?m)^\s*id\s*=\s*"([^"]*)"\s*$') | ForEach-Object { $_.Groups[1].Value })
        if ($to.Count -ne 1 -or -not $to[0].StartsWith('oci_core_instance.', [StringComparison]::Ordinal)) { continue }
        $n = $to[0].Substring('oci_core_instance.'.Length)
        if (-not $imports.Contains($n)) { $imports[$n] = @() }
        $imports[$n] += , $(if ($id.Count -eq 1) { $id[0] } else { $null })
    }
    foreach ($n in @($imports.Keys)) { if (-not (Contains @('node_a', 'node_b') $n)) { $probs += "infra/oci/import.tf: unexpected instance import oci_core_instance.$n (the record is exactly node_a and node_b)" } }
    $ids = @{}
    foreach ($n in @('node_a', 'node_b')) {
        $list = @(if ($imports.Contains($n)) { $imports[$n] })   # if 문 출력은 풀린다 — @()로 감싸야 원소 1개가 문자열이 되지 않는다
        if ($list.Count -ne 1) { $probs += "infra/oci/import.tf: expected exactly one import for oci_core_instance.$n, found $($list.Count)"; continue }
        if ([string]::IsNullOrEmpty($list[0]) -or -not $list[0].StartsWith('ocid1.instance.', [StringComparison]::Ordinal)) { $probs += "infra/oci/import.tf: oci_core_instance.$n id is not an instance OCID"; continue }
        $ids[$n] = $list[0]
    }
    # providers.tf — variable "compartment_ocid" default
    $cb = @(Get-HclBlocks $t['providers.tf'] 'variable\s+"compartment_ocid"')
    if ($cb.Count -ne 1) { $probs += "infra/oci/providers.tf: expected exactly one variable `"compartment_ocid`" block, found $($cb.Count)" }
    else {
        $d = @([regex]::Matches($cb[0], '(?m)^\s*default\s*=\s*"([^"]*)"\s*$') | ForEach-Object { $_.Groups[1].Value })
        if ($d.Count -ne 1 -or -not $d[0].StartsWith('ocid1.', [StringComparison]::Ordinal)) { $probs += 'infra/oci/providers.tf: compartment_ocid default is missing or not an OCID' }
        else { $res.compartment = $d[0] }
    }
    # instances.tf — 최상위(2칸) 속성 + shape_config(4칸)
    foreach ($n in @('node_a', 'node_b')) {
        $rb = @(Get-HclBlocks $t['instances.tf'] "resource\s+`"oci_core_instance`"\s+`"$n`"")
        if ($rb.Count -ne 1) { $probs += "infra/oci/instances.tf ${n}: expected exactly one resource block, found $($rb.Count)"; continue }
        $node = @{ id = $ids[$n] }
        foreach ($pair in @(@('availability_domain', 'ad'), @('display_name', 'displayName'), @('shape', 'shape'))) {
            $v = @(Get-HclAttr $rb[0] $pair[0] 2)
            if ($v.Count -ne 1) { $probs += "infra/oci/instances.tf ${n}: top-level $($pair[0]) found $($v.Count) time(s) (expected 1)" } else { $node[$pair[1]] = $v[0] }
        }
        $sc = @([regex]::Matches($rb[0], '(?ms)^  shape_config\s*\{[^\n]*\n(.*?)^  \}') | ForEach-Object { $_.Groups[1].Value })
        if ($sc.Count -ne 1) { $probs += "infra/oci/instances.tf ${n}: shape_config block found $($sc.Count) time(s) (expected 1)" }
        else {
            foreach ($pair in @(@('ocpus', 'ocpus'), @('memory_in_gbs', 'memory'))) {
                $v = @(Get-HclAttr $sc[0] $pair[0] 4 -Number)
                if ($v.Count -ne 1) { $probs += "infra/oci/instances.tf ${n}: shape_config.$($pair[0]) found $($v.Count) time(s) (expected 1)" }
                else { $node[$pair[1]] = [double]::Parse($v[0], [Globalization.CultureInfo]::InvariantCulture) }
            }
        }
        $res.nodes[$n] = $node
    }
    if ($probs.Count -gt 0) { $res.error = $probs -join '; '; return $res }
    $res.ok = $true
    return $res
}
function Test-Ipv4Text([string]$s) {
    if ($null -eq $s -or -not [regex]::IsMatch($s, '\A\d{1,3}(\.\d{1,3}){3}\z')) { return $false }
    foreach ($o in $s.Split('.')) { if ([int]$o -gt 255) { return $false } }
    return $true
}
function Read-CloudflareRecord([string]$dir) {
    $res = @{ nodeAIp = $null; nodeAIpError = $null; hosts = @(); dnsError = $null; forEach = $false; typeA = $false; contentVar = $false; proxied = $false }
    $vars = Read-RecordText (Join-Path $dir 'variables.tf')
    if ($null -eq $vars) { $res.nodeAIpError = 'infra/cloudflare/variables.tf not found' }
    else {
        $vb = @(Get-HclBlocks $vars 'variable\s+"node_a_reserved_ip"')
        if ($vb.Count -ne 1) { $res.nodeAIpError = "infra/cloudflare/variables.tf: expected exactly one variable `"node_a_reserved_ip`" block, found $($vb.Count)" }
        else {
            $d = @([regex]::Matches($vb[0], '(?m)^\s*default\s*=\s*"([^"]*)"\s*$') | ForEach-Object { $_.Groups[1].Value })
            if ($d.Count -ne 1 -or -not (Test-Ipv4Text $d[0])) { $res.nodeAIpError = 'infra/cloudflare/variables.tf: node_a_reserved_ip default is missing or not an IPv4 address' }
            else { $res.nodeAIp = $d[0] }
        }
    }
    $dns = Read-RecordText (Join-Path $dir 'dns.tf')
    if ($null -eq $dns) { $res.dnsError = 'infra/cloudflare/dns.tf not found'; return $res }
    $hs = @([regex]::Matches($dns, '(?m)^\s*node_a_hosts\s*=\s*toset\(\[([^\]]*)\]\)\s*$') | ForEach-Object { $_.Groups[1].Value })
    if ($hs.Count -ne 1) { $res.dnsError = "infra/cloudflare/dns.tf: node_a_hosts = toset([...]) found $($hs.Count) time(s) (expected 1)"; return $res }
    $res.hosts = @([regex]::Matches($hs[0], '"([^"]*)"') | ForEach-Object { $_.Groups[1].Value })
    $rb = @(Get-HclBlocks $dns 'resource\s+"cloudflare_dns_record"\s+"node_a"')
    if ($rb.Count -ne 1) { $res.dnsError = "infra/cloudflare/dns.tf: resource cloudflare_dns_record.node_a found $($rb.Count) time(s) (expected 1)"; return $res }
    $res.forEach = [regex]::IsMatch($rb[0], '(?m)^\s*for_each\s*=\s*local\.node_a_hosts\s*$')
    $res.typeA = [regex]::IsMatch($rb[0], '(?m)^\s*type\s*=\s*"A"\s*$')
    $res.contentVar = [regex]::IsMatch($rb[0], '(?m)^\s*content\s*=\s*var\.node_a_reserved_ip\s*$')
    $res.proxied = [regex]::IsMatch($rb[0], '(?m)^\s*proxied\s*=\s*true\s*$')
    return $res
}
function Get-OriginVerdict($cf, [string[]]$hosts) {
    if (-not [string]::IsNullOrEmpty([string]$cf.dnsError)) { return @('FAIL', "infra/cloudflare record unreadable: $($cf.dnsError)") }
    $probs = @()
    $missing = @($hosts | Where-Object { -not (Contains $cf.hosts $_) })
    if ($missing.Count -gt 0) { $probs += "not in node_a_hosts: $($missing -join ', ')" }
    if (-not $cf.forEach) { $probs += 'cloudflare_dns_record.node_a does not iterate local.node_a_hosts' }
    if (-not $cf.typeA) { $probs += 'cloudflare_dns_record.node_a type is not "A"' }
    if (-not $cf.contentVar) { $probs += 'cloudflare_dns_record.node_a content is not var.node_a_reserved_ip' }
    if (-not $cf.proxied) { $probs += 'cloudflare_dns_record.node_a proxied is not true' }
    if (-not [string]::IsNullOrEmpty([string]$cf.nodeAIpError)) { $probs += $cf.nodeAIpError }
    if ($probs.Count -gt 0) { return @('FAIL', "origin node A not declared for $($hosts -join ', '): $($probs -join '; ')") }
    return @('PASS', "$($hosts -join ', ') declared in infra/cloudflare/dns.tf node_a_hosts -> type A, content var.node_a_reserved_ip (node A reserved IP), proxied = true (desired state; live drift = tests/infra/tofu.tests.ps1 0-change plan)")
}

# ---------- 워크플로 on: 해석(YAML 부분 집합 — 확신할 수 없으면 오류) ----------
function Test-YamlBlankOrComment([string]$line) { $t = $line.Trim(); return ($t.Length -eq 0 -or $t.StartsWith('#', [StringComparison]::Ordinal)) }
# 들여쓰기 칸 수(공백만). 들여쓰기에 탭이 섞이면 -1
function Get-YamlIndent([string]$line) {
    $i = 0
    while ($i -lt $line.Length -and ($line[$i] -eq [char]32 -or $line[$i] -eq [char]9)) { if ($line[$i] -eq [char]9) { return -1 }; $i++ }
    return $i
}
# 따옴표 밖 주석 제거(# 앞이 공백이거나 줄 시작). 따옴표는 토큰 시작(줄 시작 · 공백 · [ { , 뒤)에서만 연다. 닫히지 않은 따옴표 = $null
function Remove-YamlComment([string]$s) {
    if ($null -eq $s) { return $null }
    $inS = $false; $inD = $false
    for ($i = 0; $i -lt $s.Length; $i++) {
        $c = $s[$i]
        if ($inD) { if ($c -eq [char]92) { $i++ } elseif ($c -eq [char]34) { $inD = $false }; continue }
        if ($inS) {
            if ($c -eq [char]39) { if ($i + 1 -lt $s.Length -and $s[$i + 1] -eq [char]39) { $i++ } else { $inS = $false } }
            continue
        }
        $prev = if ($i -eq 0) { [char]32 } else { $s[$i - 1] }
        $tokStart = [char]::IsWhiteSpace($prev) -or $prev -eq [char]'[' -or $prev -eq [char]'{' -or $prev -eq [char]','
        if ($c -eq [char]34 -and $tokStart) { $inD = $true; continue }
        if ($c -eq [char]39 -and $tokStart) { $inS = $true; continue }
        if ($c -eq [char]'#' -and [char]::IsWhiteSpace($prev)) { return $s.Substring(0, $i).TrimEnd() }
        if ($c -eq [char]'#' -and $i -eq 0) { return '' }
    }
    if ($inS -or $inD) { return $null }
    return $s.TrimEnd()
}
# 스칼라 토큰 → 값(따옴표 벗김). 이스케이프가 든 큰따옴표 · 짝 없는 따옴표는 $null
function ConvertFrom-YamlScalar([string]$t) {
    if ($null -eq $t) { return $null }
    $t = $t.Trim()
    if ($t.Length -ge 2 -and $t[0] -eq [char]34 -and $t[$t.Length - 1] -eq [char]34) {
        $inner = $t.Substring(1, $t.Length - 2)
        if ($inner.IndexOf([char]92) -ge 0 -or $inner.IndexOf([char]34) -ge 0) { return $null }
        return $inner
    }
    if ($t.Length -ge 2 -and $t[0] -eq [char]39 -and $t[$t.Length - 1] -eq [char]39) { return $t.Substring(1, $t.Length - 2).Replace("''", "'") }
    if ($t.Length -gt 0 -and ($t[0] -eq [char]34 -or $t[0] -eq [char]39)) { return $null }
    return $t
}
# 'key: rest' 줄(들여쓰기 뗀 본문) → @{ key = 원문 키 토큰; rest } 또는 $null. 평문 키는 영숫자 · _로 시작해야 한다(지시자로 시작하는 키 = 해석 거부).
function Get-YamlMapKey([string]$body) {
    $m = [regex]::Match($body, '\A(?<k>"[^"\\]*"|''(?:[^'']|'''')*''|[A-Za-z0-9_][^:#]*?)[ \t]*:(?<rest>(?:[ \t].*)?)\z')
    if (-not $m.Success) { return $null }
    return @{ key = $m.Groups['k'].Value; rest = $m.Groups['rest'].Value }
}
# 흐름 컬렉션 안쪽을 깊이 0의 쉼표로 나눈다(따옴표 · [] · {} 깊이 추적). 짝이 안 맞으면 $null
function Split-YamlFlow([string]$inner) {
    $items = [Collections.Generic.List[string]]::new()
    $sb = [Text.StringBuilder]::new(); $depth = 0; $inS = $false; $inD = $false
    for ($i = 0; $i -lt $inner.Length; $i++) {
        $c = $inner[$i]
        if ($inD) { [void]$sb.Append($c); if ($c -eq [char]92 -and $i + 1 -lt $inner.Length) { $i++; [void]$sb.Append($inner[$i]) } elseif ($c -eq [char]34) { $inD = $false }; continue }
        if ($inS) { [void]$sb.Append($c); if ($c -eq [char]39) { $inS = $false }; continue }
        if ($c -eq [char]34) { $inD = $true; [void]$sb.Append($c); continue }
        if ($c -eq [char]39) { $inS = $true; [void]$sb.Append($c); continue }
        if ($c -eq [char]'[' -or $c -eq [char]'{') { $depth++ }
        elseif ($c -eq [char]']' -or $c -eq [char]'}') { $depth--; if ($depth -lt 0) { return $null } }
        if ($c -eq [char]',' -and $depth -eq 0) { $items.Add($sb.ToString()); [void]$sb.Clear(); continue }
        [void]$sb.Append($c)
    }
    if ($depth -ne 0 -or $inS -or $inD) { return $null }
    $items.Add($sb.ToString())
    return , $items.ToArray()
}
# 여는 괄호(0번 글자)의 짝이 마지막 글자인가(따옴표 안 괄호 무시)
function Test-YamlFlowClosesAtEnd([string]$s) {
    $depth = 0; $inS = $false; $inD = $false
    for ($i = 0; $i -lt $s.Length; $i++) {
        $c = $s[$i]
        if ($inD) { if ($c -eq [char]92) { $i++ } elseif ($c -eq [char]34) { $inD = $false }; continue }
        if ($inS) { if ($c -eq [char]39) { $inS = $false }; continue }
        if ($c -eq [char]34) { $inD = $true; continue }
        if ($c -eq [char]39) { $inS = $true; continue }
        if ($c -eq [char]'[' -or $c -eq [char]'{') { $depth++ }
        elseif ($c -eq [char]']' -or $c -eq [char]'}') { $depth--; if ($depth -eq 0) { return ($i -eq $s.Length - 1) } }
    }
    return $false
}
function Test-YamlEventName([string]$ev) { return ($null -ne $ev -and [regex]::IsMatch($ev, '\A[A-Za-z0-9_-]+\z') -and -not (Contains @('null', 'Null', 'NULL', 'true', 'false') $ev)) }
# on: 한 줄 값(흐름 시퀀스 · 흐름 매핑 · 스칼라) → @{ ok; events; error }
function ConvertFrom-YamlInlineEvents([string]$rest) {
    $bad = { param($why) return @{ ok = $false; events = @(); error = $why } }
    $c0 = $rest[0]
    if ('&*!|>%@`?'.IndexOf($c0) -ge 0) { return (& $bad "on: value starts with '$c0' (anchor / alias / tag / block scalar -- not supported)") }
    $evs = [Collections.Generic.List[string]]::new()
    if ($c0 -eq [char]'[' -or $c0 -eq [char]'{') {
        if (-not (Test-YamlFlowClosesAtEnd $rest)) { return (& $bad 'flow collection on on: is not closed at the end of the line (multi-line flow is not supported)') }
        $inner = $rest.Substring(1, $rest.Length - 2)
        $parts = Split-YamlFlow $inner
        if ($null -eq $parts) { return (& $bad 'unbalanced flow collection on on:') }
        foreach ($p in $parts) {
            $p = $p.Trim()
            if ($p.Length -eq 0) { return (& $bad 'empty entry in the on: flow collection') }
            if ($c0 -eq [char]'[') {
                if ('[]{}'.IndexOfAny($p.ToCharArray()) -ge 0 -or $p.IndexOf(':') -ge 0) { return (& $bad "flow sequence entry is not an event name: $p") }
                $ev = ConvertFrom-YamlScalar $p
            } else {
                $km = [regex]::Match($p, '\A(?<k>"[^"\\]*"|''(?:[^'']|'''')*''|[A-Za-z0-9_][^:\s]*)(?:[ \t]*:(?:[ \t].*)?)?\z')
                if (-not $km.Success) { return (& $bad "flow mapping entry has no readable key: $p") }
                $ev = ConvertFrom-YamlScalar $km.Groups['k'].Value
            }
            if (-not (Test-YamlEventName $ev)) { return (& $bad "not an event name: $p") }
            if ($evs.Contains($ev)) { return (& $bad "duplicate event $ev") }
            $evs.Add($ev)
        }
    } else {
        $ev = ConvertFrom-YamlScalar $rest
        if (-not (Test-YamlEventName $ev)) { return (& $bad "on: scalar is not an event name: $rest") }
        $evs.Add($ev)
    }
    if ($evs.Count -eq 0) { return (& $bad 'on: lists no event') }
    return @{ ok = $true; events = @($evs.ToArray()); error = $null }
}
function Get-WorkflowEvents([string]$text) {
    $bad = { param($why) return @{ ok = $false; events = @(); error = $why } }
    if ($null -eq $text) { return (& $bad 'no text') }
    if ($text.Length -gt 0 -and $text[0] -eq [char]0xFEFF) { $text = $text.Substring(1) }
    $lines = @($text -split "\r?\n")
    $onIdx = @(); $seen = $false; $prevTopEmpty = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $l = $lines[$i]
        if (Test-YamlBlankOrComment $l) { continue }
        $c0 = $l[0]
        if ($c0 -eq [char]32) { continue }
        if ($c0 -eq [char]9) { return (& $bad "line $($i + 1): tab indentation") }
        if ([regex]::IsMatch($l, '\A---(\s|\z)')) {
            if ($seen) { return (& $bad "line $($i + 1): a second YAML document (---) -- not supported") }
            $after = Remove-YamlComment $l.Substring(3)
            if ($null -eq $after -or $after.Trim().Length -gt 0) { return (& $bad "line $($i + 1): content after the --- marker") }
            continue
        }
        if ([regex]::IsMatch($l, '\A\.\.\.(\s|\z)')) { return (& $bad "line $($i + 1): document end marker (...)") }
        $seen = $true
        if ($c0 -eq [char]'-') {
            # 0열 시퀀스 항목은 바로 앞 최상위 키의 값이 비었을 때만(그 키의 블록 시퀀스) 허용한다
            if (-not $prevTopEmpty -or -not [regex]::IsMatch($l, '\A-( |\z)')) { return (& $bad "line $($i + 1): top-level sequence item without an empty parent key") }
            continue
        }
        $k = Get-YamlMapKey $l
        if ($null -eq $k) { return (& $bad "line $($i + 1): not a 'key:' line at the top level") }
        $key = ConvertFrom-YamlScalar $k.key
        $restNoComment = Remove-YamlComment $k.rest
        $prevTopEmpty = ($null -ne $restNoComment -and $restNoComment.Trim().Length -eq 0)
        if (Eq $key 'on') { $onIdx += $i }
    }
    if ($onIdx.Count -eq 0) { return (& $bad 'no top-level on: key') }
    if ($onIdx.Count -gt 1) { return (& $bad "top-level on: appears $($onIdx.Count) times") }
    $i0 = $onIdx[0]
    $rest = Remove-YamlComment (Get-YamlMapKey $lines[$i0]).rest
    if ($null -eq $rest) { return (& $bad 'unterminated quote on the on: line') }
    $rest = $rest.Trim()
    # 블록 내용: 다음 최상위 줄 전까지의 들여쓴 줄 + 0열 '- ' 항목
    $child = [Collections.Generic.List[object]]::new()
    for ($j = $i0 + 1; $j -lt $lines.Count; $j++) {
        $l = $lines[$j]
        if (Test-YamlBlankOrComment $l) { continue }
        if ($l[0] -eq [char]32 -or $l[0] -eq [char]9) { $child.Add(@($j, $l)); continue }
        if ($l[0] -eq [char]'-' -and -not [regex]::IsMatch($l, '\A---(\s|\z)')) { $child.Add(@($j, $l)); continue }
        break
    }
    if ($rest.Length -gt 0) {
        if ($child.Count -gt 0) { return (& $bad 'on: has both an inline value and indented content') }
        return (ConvertFrom-YamlInlineEvents $rest)
    }
    if ($child.Count -eq 0) { return (& $bad 'on: has no value') }
    $n = Get-YamlIndent ([string]$child[0][1])
    if ($n -lt 0) { return (& $bad "line $([int]$child[0][0] + 1): tab in indentation") }
    $mode = ''
    $evs = [Collections.Generic.List[string]]::new()
    foreach ($c in $child) {
        $ln = [int]$c[0] + 1; $line = [string]$c[1]
        $ind = Get-YamlIndent $line
        if ($ind -lt 0) { return (& $bad "line ${ln}: tab in indentation") }
        if ($ind -lt $n) { return (& $bad "line ${ln}: indentation below the first on: entry") }
        if ($ind -gt $n) {
            if (-not (Eq $mode 'map')) { return (& $bad "line ${ln}: nested content under a sequence item") }
            continue
        }
        $body = $line.Substring($n)
        if ((Eq $body '-') -or $body.StartsWith('- ', [StringComparison]::Ordinal)) {
            if (Eq $mode 'map') { return (& $bad "line ${ln}: sequence item mixed into the on: mapping") }
            $mode = 'seq'
            $v = Remove-YamlComment $body.Substring(1)
            if ($null -eq $v) { return (& $bad "line ${ln}: unterminated quote") }
            $v = $v.Trim()
            if ($v.Length -eq 0 -or '[{&*!|>?'.IndexOf($v[0]) -ge 0 -or $v.IndexOf(': ') -ge 0 -or $v.EndsWith(':')) { return (& $bad "line ${ln}: sequence item is not a plain event name") }
            $ev = ConvertFrom-YamlScalar $v
        } else {
            if (Eq $mode 'seq') { return (& $bad "line ${ln}: mapping key mixed into the on: sequence") }
            $mode = 'map'
            if ($body.StartsWith('?', [StringComparison]::Ordinal) -or $body.StartsWith('<<', [StringComparison]::Ordinal)) { return (& $bad "line ${ln}: complex or merge key") }
            $kk = Get-YamlMapKey $body
            if ($null -eq $kk) { return (& $bad "line ${ln}: not a 'key:' line under on:") }
            $ev = ConvertFrom-YamlScalar $kk.key
        }
        if (-not (Test-YamlEventName $ev)) { return (& $bad "line ${ln}: not an event name") }
        if ($evs.Contains($ev)) { return (& $bad "line ${ln}: duplicate event $ev") }
        $evs.Add($ev)
    }
    if ($evs.Count -eq 0) { return (& $bad 'on: lists no event') }
    return @{ ok = $true; events = @($evs.ToArray()); error = $null }
}
# contents 목록 → .yml/.yaml 파일만(GitHub가 워크플로로 읽는 것). 목록이 배열이 아니면 오류
function Select-WorkflowFiles($listing) {
    if ($null -eq $listing -or -not ($listing -is [array])) { return @{ files = @(); ignored = @(); error = 'the contents listing is not a JSON array (GitHub answers with an object for a file path or an error)' } }
    $files = @(); $ignored = @()
    foreach ($e in $listing) {
        $type = [string](Prop $e 'type'); $name = [string](Prop $e 'name'); $path = [string](Prop $e 'path')
        if ((Eq $type 'file') -and ($name.EndsWith('.yml', [StringComparison]::OrdinalIgnoreCase) -or $name.EndsWith('.yaml', [StringComparison]::OrdinalIgnoreCase))) { $files += @{ name = $name; path = $path } }
        elseif (Eq $type 'dir') { $ignored += "$name/" }
        else { $ignored += $name }
    }
    return @{ files = $files; ignored = $ignored; error = $null }
}
function ConvertFrom-GhFileContent($obj) {
    $enc = [string](Prop $obj 'encoding'); $content = [string](Prop $obj 'content')
    if (-not (Eq $enc 'base64')) { return @{ text = $null; error = "contents encoding '$enc' (expected base64 -- files over 1 MB are not inlined)" } }
    try { $bytes = [Convert]::FromBase64String(($content -replace '\s', '')) }
    catch { return @{ text = $null; error = 'contents are not valid base64' } }
    return @{ text = [Text.UTF8Encoding]::new($false).GetString($bytes); error = $null }
}
# $entries: @(@{ name; text; error }) — 파일마다 on: 이벤트 집합 = [workflow_dispatch] 정확히
function Get-WorkflowsVerdict($entries) {
    $list = @($entries | Where-Object { $null -ne $_ })
    if ($list.Count -eq 0) { return @('FAIL', 'no .yml/.yaml workflow file in .github/workflows on the default branch (an empty listing is not evidence of the dispatch-only v1 workflows)') }
    $bad = @(); $names = @()
    foreach ($e in $list) {
        $name = [string]$e.name
        $names += $name
        if (-not [string]::IsNullOrEmpty([string]$e.error)) { $bad += "${name}: $($e.error)"; continue }
        $ev = Get-WorkflowEvents ([string]$e.text)
        if (-not $ev.ok) { $bad += "${name}: unparseable on: ($($ev.error)) -- fail closed"; continue }
        $got = @($ev.events)
        if (-not ($got.Count -eq 1 -and (Eq $got[0] 'workflow_dispatch'))) { $bad += "${name}: on = [$($got -join ', ')] (expected exactly [workflow_dispatch])" }
    }
    if ($bad.Count -gt 0) { return @('FAIL', ($bad -join '; ')) }
    return @('PASS', "$($list.Count) workflow file(s) on the default branch, on = workflow_dispatch only: $($names -join ', ')")
}
function Get-SecretsVerdict($obj) {
    $tc = Prop $obj 'total_count'
    $secrets = @(PropArr $obj 'secrets')
    if ($null -eq $tc -or -not ($tc -is [int] -or $tc -is [long])) { return @('FAIL', "repos/$V1Repo actions secrets: unparseable response (no integer total_count)") }
    $names = @($secrets | ForEach-Object { [string](Prop $_ 'name') })
    if ([long]$tc -eq 0 -and $secrets.Count -eq 0) { return @('PASS', "repos/$V1Repo actions secrets: total_count 0 (v1 secrets deleted at T012)") }
    if ([long]$tc -ne $secrets.Count -and $secrets.Count -lt 30) { return @('FAIL', "repos/$V1Repo actions secrets: total_count $tc but $($secrets.Count) listed [$($names -join ', ')]") }
    return @('FAIL', "$tc secret(s) remain in repos/$V1Repo actions secrets: $($names -join ', ')")
}

# ---------- DNS ----------
function ConvertTo-IpUInt([string]$ip) {
    if (-not (Test-Ipv4Text $ip)) { return $null }
    $b = @($ip.Split('.') | ForEach-Object { [uint64]$_ })
    return ($b[0] * 16777216) + ($b[1] * 65536) + ($b[2] * 256) + $b[3]
}
function Test-CidrContains([string]$cidr, [string]$ip) {
    $parts = "$cidr".Split('/')
    if ($parts.Count -ne 2) { return $false }
    $net = ConvertTo-IpUInt $parts[0]; $target = ConvertTo-IpUInt $ip
    $bits = 0
    if ($null -eq $net -or $null -eq $target -or -not [int]::TryParse($parts[1], [ref]$bits) -or $bits -lt 0 -or $bits -gt 32) { return $false }
    if ($bits -eq 0) { return $true }
    $mask = ([uint64]4294967295 -shl (32 - $bits)) -band [uint64]4294967295
    return (($net -band $mask) -eq ($target -band $mask))
}
function Test-CloudflareIpv4([string]$ip) {
    if ($null -eq (ConvertTo-IpUInt $ip)) { return $false }
    foreach ($c in $CloudflareIpv4) { if (Test-CidrContains $c $ip) { return $true } }
    return $false
}
# dig +nocmd +noall +comments +answer 출력 → @{ ok; status; records = @(@{ type; data }); error }
function ConvertFrom-DigOutput([string]$text, [int]$code) {
    if ($code -ne 0) { return @{ ok = $false; status = $null; records = @(); error = "dig exit ${code}: $(Clip (First-Line $text) 200)" } }
    $st = @([regex]::Matches("$text", '(?m)^;; ->>HEADER<<-.*\bstatus: ([A-Z]+)') | ForEach-Object { $_.Groups[1].Value })
    if ($st.Count -ne 1) { return @{ ok = $false; status = $null; records = @(); error = "dig output has $($st.Count) HEADER status line(s) (expected 1)" } }
    $recs = @()
    foreach ($l in @("$text" -split "\r?\n")) {
        $t = $l.Trim()
        if ($t.Length -eq 0 -or $t.StartsWith(';', [StringComparison]::Ordinal)) { continue }
        $f = @($t -split '\s+')
        if ($f.Count -lt 5 -or -not (Eq $f[2] 'IN')) { return @{ ok = $false; status = $st[0]; records = @(); error = "unparseable dig answer line: $(Clip $t 120)" } }
        $recs += @{ type = $f[3]; data = $f[4] }
    }
    if (-not (Contains @('NOERROR', 'NXDOMAIN') $st[0])) { return @{ ok = $false; status = $st[0]; records = $recs; error = "DNS status $($st[0])" } }
    return @{ ok = $true; status = $st[0]; records = $recs; error = $null }
}
# Resolve-DnsName 결과(레코드 · 오류 기록) → 같은 모양. Answer 구역의 A · AAAA · CNAME만 남긴다.
# NXDOMAIN = 오류 ID DNS_ERROR_RCODE_NAME_ERROR, 레코드 없음 = DNS_INFO_NO_RECORDS 또는 Authority SOA만 — 그 밖의 오류는 not ok.
function ConvertFrom-DnsClientResult($records, $errorRecord) {
    if ($null -ne $errorRecord) {
        $fq = [string]$errorRecord.FullyQualifiedErrorId
        if ($fq.StartsWith('DNS_ERROR_RCODE_NAME_ERROR', [StringComparison]::Ordinal)) { return @{ ok = $true; status = 'NXDOMAIN'; records = @(); error = $null } }
        if ($fq.StartsWith('DNS_INFO_NO_RECORDS', [StringComparison]::Ordinal)) { return @{ ok = $true; status = 'NOERROR'; records = @(); error = $null } }
        return @{ ok = $false; status = $null; records = @(); error = "Resolve-DnsName failed: $fq ($(Clip (First-Line ([string]$errorRecord.Exception.Message)) 160))" }
    }
    $recs = @()
    foreach ($r in @($records)) {
        if ($null -eq $r) { continue }
        if (-not (Eq ([string](Prop $r 'Section')) 'Answer')) { continue }
        $type = [string](Prop $r 'Type')
        $data = switch ($type) { 'A' { [string](Prop $r 'IPAddress') } 'AAAA' { [string](Prop $r 'IPAddress') } 'CNAME' { [string](Prop $r 'NameHost') } default { '' } }
        $recs += @{ type = $type; data = $data }
    }
    return @{ ok = $true; status = 'NOERROR'; records = $recs; error = $null }
}
function Invoke-DnsClientLookup([string]$name, [string]$type) {
    try {
        $recs = @(Resolve-DnsName -Name $name -Type $type -DnsOnly -NoHostsFile -ErrorAction Stop)
        return (ConvertFrom-DnsClientResult $recs $null)
    } catch { return (ConvertFrom-DnsClientResult @() $_) }
}
# 리졸버 선택: 지정(JT_CUTOVER_RESOLVER)은 그대로 따르고 없으면 오류(다른 리졸버로 넘어가지 않는다). 미지정 = dig → Resolve-DnsName → 오류.
function Select-Resolver([string]$override, [bool]$hasDig, [bool]$hasDnsClient) {
    if (-not [string]::IsNullOrEmpty($override)) {
        if (Eq $override 'dig') { if ($hasDig) { return @{ name = 'dig'; error = $null } }; return @{ name = $null; error = 'dig not on PATH (JT_CUTOVER_RESOLVER=dig)' } }
        if (Eq $override 'Resolve-DnsName') { if ($hasDnsClient) { return @{ name = 'Resolve-DnsName'; error = $null } }; return @{ name = $null; error = 'Resolve-DnsName (DnsClient) unavailable (JT_CUTOVER_RESOLVER=Resolve-DnsName)' } }
        return @{ name = $null; error = "unknown JT_CUTOVER_RESOLVER value '$override' (dig | Resolve-DnsName)" }
    }
    if ($hasDig) { return @{ name = 'dig'; error = $null } }
    if ($hasDnsClient) { return @{ name = 'Resolve-DnsName'; error = $null } }
    return @{ name = $null; error = 'no DNS resolver: dig is not on PATH and Resolve-DnsName (DnsClient) is unavailable' }
}
function Format-RecordCounts($records) {
    $order = [Collections.Generic.List[string]]::new(); $cnt = @{}
    foreach ($r in @($records)) { $t = [string]$r.type; if (-not $cnt.ContainsKey($t)) { $cnt[$t] = 0; $order.Add($t) }; $cnt[$t]++ }
    return (@($order | ForEach-Object { "$_ x$($cnt[$_])" }) -join ', ')
}
# v1 전용 레코드: A · AAAA 질의 모두 빈 응답이어야 한다(주소는 찍지 않는다 — 개수 · 종류만)
function Get-EmptyVerdict([string]$name, $resA, $resAAAA) {
    $parts = @(); $st = @()
    foreach ($pair in @(@('A', $resA), @('AAAA', $resAAAA))) {
        $t = $pair[0]; $res = $pair[1]
        if ($null -eq $res -or -not $res.ok) { return @('FAIL', "$name $t lookup failed: $(if ($null -ne $res) { $res.error } else { 'no result' })") }
        $st += "$t=$($res.status)"
        if (@($res.records).Count -gt 0) { $parts += "$t query -> $(Format-RecordCounts $res.records)" }
    }
    if ($parts.Count -gt 0) { return @('FAIL', "$name still resolves: $($parts -join '; ') (expected an empty answer -- v1-only record removed, T104)") }
    return @('PASS', "${name}: empty answer for A and AAAA ($($st -join ', '))")
}
# 프록시 레코드: A ≥ 1 · 전부 Cloudflare 대역 · 노드 A 직접 0 · CNAME 0
function Get-ProxiedVerdict([string]$name, $res, [string]$nodeAIp) {
    if ($null -eq $res -or -not $res.ok) { return @('FAIL', "$name A lookup failed: $(if ($null -ne $res) { $res.error } else { 'no result' })") }
    if (Eq $res.status 'NXDOMAIN') { return @('FAIL', "${name}: NXDOMAIN (expected Cloudflare proxy addresses)") }
    $recs = @($res.records)
    $cn = @($recs | Where-Object { Eq ([string]$_.type) 'CNAME' })
    if ($cn.Count -gt 0) { return @('FAIL', "$name answer carries CNAME x$($cn.Count) -- a proxied record answers with Cloudflare A records only (CNAME = DNS-only record or Pages remnant)") }
    $as = @($recs | Where-Object { Eq ([string]$_.type) 'A' } | ForEach-Object { [string]$_.data })
    if ($as.Count -eq 0) { return @('FAIL', "${name}: no A record (status $($res.status))") }
    if (-not [string]::IsNullOrEmpty($nodeAIp) -and (Contains $as $nodeAIp)) { return @('FAIL', "$name answers the node A origin address directly (DNS-only, not proxied)") }
    $out = @($as | Where-Object { -not (Test-CloudflareIpv4 $_) })
    if ($out.Count -gt 0) { return @('FAIL', "${name}: $($out.Count) of $($as.Count) A record(s) outside the Cloudflare IPv4 ranges (not proxied)") }
    return @('PASS', "$name A = [$($as -join ', ')] (all within the Cloudflare IPv4 ranges -- proxied)")
}

# ---------- HTTP ----------
# curl -i 출력 → @{ ok; status; headers(소문자 이름 → 첫 값) }. 1xx 블록과 프록시 CONNECT 응답 블록은 건너뛴다.
function ConvertFrom-HttpHead([string]$text) {
    $lines = @("$text" -split "\r?\n")
    $i = 0
    while ($i -lt $lines.Count) {
        while ($i -lt $lines.Count -and $lines[$i].Length -eq 0) { $i++ }
        if ($i -ge $lines.Count) { break }
        $m = [regex]::Match($lines[$i], '\AHTTP/\S+\s+(\d{3})(.*)\z')
        if (-not $m.Success) { break }
        $status = $m.Groups[1].Value
        $headers = @{}
        $j = $i + 1
        while ($j -lt $lines.Count -and $lines[$j].Length -gt 0) {
            $idx = $lines[$j].IndexOf(':')
            if ($idx -gt 0) { $hn = $lines[$j].Substring(0, $idx).Trim().ToLowerInvariant(); if (-not $headers.ContainsKey($hn)) { $headers[$hn] = $lines[$j].Substring($idx + 1).Trim() } }
            $j++
        }
        if ($status.StartsWith('1', [StringComparison]::Ordinal) -or $m.Groups[2].Value.IndexOf('Connection established', [StringComparison]::OrdinalIgnoreCase) -ge 0) { $i = $j; continue }
        return @{ ok = $true; status = $status; headers = $headers }
    }
    return @{ ok = $false; status = $null; headers = @{} }
}
# Location = https://<팀 도메인>/cdn-cgi/access/login/… (호스트 정확 일치 · 경로 접두). 반환 @(ok, 출력용 문자열 — 질의 제외)
function Test-AccessLocation([string]$location) {
    $uri = $null
    try { $uri = [Uri]::new($location) } catch { return @($false, 'unparseable Location header') }
    if (-not $uri.IsAbsoluteUri) { return @($false, 'relative Location header') }
    $safe = "$($uri.Scheme)://$($uri.Host)$($uri.AbsolutePath)"
    $ok = (Eq $uri.Scheme 'https') -and [string]::Equals($uri.Host, $AccessLoginHost, [StringComparison]::OrdinalIgnoreCase) -and
    $uri.AbsolutePath.StartsWith($AccessLoginPathPrefix, [StringComparison]::Ordinal)
    return @($ok, $safe)
}
function Get-ApexVerdict($c) {
    $url = "https://$Zone/api/health"
    if ($c.code -ne 0) { return @('FAIL', "GET ${url}: curl exit $($c.code): $(Clip $c.err 200)") }
    $h = ConvertFrom-HttpHead $c.out
    if (-not $h.ok) { return @('FAIL', "GET ${url}: no HTTP status line in the curl output") }
    if (-not (Contains @('200', '503') $h.status)) { return @('FAIL', "GET $url -> $($h.status) (expected 200, or 503 from the BFF when identity-admin is down)") }
    if ([string]::IsNullOrEmpty([string]$h.headers['cf-ray'])) { return @('FAIL', "GET $url -> $($h.status) without cf-ray (not served through the Cloudflare edge)") }
    $rid = [string]$h.headers['x-request-id']
    if ([string]::IsNullOrEmpty($rid)) { return @('FAIL', "GET $url -> $($h.status), cf-ray present, but no x-request-id (not the BFF Worker -- v1 Pages or another origin)") }
    if (-not [regex]::IsMatch($rid, '\A[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}\z')) { return @('FAIL', "GET $url -> x-request-id '$(Clip $rid 60)' is not a UUID (the BFF sets crypto.randomUUID())") }
    $note = if (Eq $h.status '503') { ' (503: the BFF answered; identity-admin upstream unavailable)' } else { '' }
    return @('PASS', "GET $url -> $($h.status), cf-ray present, x-request-id UUID (BFF on Workers)$note")
}
function Get-PreviewVerdict($c) {
    $url = "https://preview.$Zone/"
    if ($c.code -ne 0) { return @('FAIL', "GET ${url}: curl exit $($c.code): $(Clip $c.err 200)") }
    $h = ConvertFrom-HttpHead $c.out
    if (-not $h.ok) { return @('FAIL', "GET ${url}: no HTTP status line in the curl output") }
    if (-not (Eq $h.status '302')) { return @('FAIL', "GET $url -> $($h.status) (expected 302 to the Cloudflare Access login)") }
    $loc = [string]$h.headers['location']
    if ([string]::IsNullOrEmpty($loc)) { return @('FAIL', "GET $url -> 302 without a Location header") }
    $t = Test-AccessLocation $loc
    if (-not $t[0]) { return @('FAIL', "GET $url -> 302 but Location is not the Access login: $($t[1])") }
    if ([string]::IsNullOrEmpty([string]$h.headers['cf-ray'])) { return @('FAIL', "GET $url -> 302 Access without cf-ray") }
    return @('PASS', "GET $url -> 302 Location $($t[1]) (Access in front of the preview Worker), cf-ray present")
}

# ---------- SSH ----------
# 공개 키 줄(앞에 옵션이 있어도 된다) → @{ ok; type; blob(base64); fingerprint('SHA256:…' — ssh-keygen -l과 같은 꼴); error }
function Get-SshKeyInfo([string]$text) {
    $alt = (@($SshKeyTypes | ForEach-Object { [regex]::Escape($_) })) -join '|'
    $m = [regex]::Match("$text".Trim(), "(?:\A|\s)($alt)\s+([A-Za-z0-9+/]+={0,3})(?:\s|\z)")
    if (-not $m.Success) { return @{ ok = $false; error = 'no recognised key type followed by a base64 key body' } }
    $type = $m.Groups[1].Value; $b64 = $m.Groups[2].Value
    $bytes = $null
    try { $bytes = [Convert]::FromBase64String($b64) } catch { return @{ ok = $false; error = 'key body is not base64' } }
    if ($bytes.Length -lt 4) { return @{ ok = $false; error = 'key body too short' } }
    $len = ([int]$bytes[0] -shl 24) -bor ([int]$bytes[1] -shl 16) -bor ([int]$bytes[2] -shl 8) -bor [int]$bytes[3]
    if ($len -le 0 -or 4 + $len -gt $bytes.Length) { return @{ ok = $false; error = 'key body has no type string' } }
    $embedded = [Text.Encoding]::ASCII.GetString($bytes, 4, $len)
    if (-not (Eq $embedded $type)) { return @{ ok = $false; error = "declared type $type but the key body says $embedded" } }
    $fp = 'SHA256:' + [Convert]::ToBase64String([Security.Cryptography.SHA256]::HashData($bytes)).TrimEnd('=')
    return @{ ok = $true; type = $type; blob = $b64; fingerprint = $fp; error = $null }
}
function Get-AuthorizedKeysVerdict([string[]]$lines, $jt) {
    $nb = @(@($lines) | ForEach-Object { ([string]$_).TrimEnd("`r") } | Where-Object { $_.Trim().Length -gt 0 })
    $j = 0; $others = @(); $unp = 0
    foreach ($l in $nb) {
        $info = Get-SshKeyInfo $l
        if (-not $info.ok) { $unp++ }
        elseif ((Eq $info.type $jt.type) -and (Eq $info.blob $jt.blob)) { $j++ }
        else { $others += "$($info.type) $($info.fingerprint)" }
    }
    if ($nb.Count -eq 1 -and $j -eq 1) { return @('PASS', "~ubuntu/.ssh/authorized_keys = 1 line = jt-ops ($($jt.type) $($jt.fingerprint))") }
    $o = if ($others.Count -gt 0) { " [$($others -join ', ')]" } else { '' }
    return @('FAIL', "~ubuntu/.ssh/authorized_keys has $($nb.Count) non-blank line(s): jt-ops x$j, other key(s) x$($others.Count)$o, unparseable x$unp -- expected exactly the one jt-ops line (old keys 0)")
}
# 원격 명령 출력 → @{ complete; user; osId; osRelease; ak(줄 목록) }. 표식 다섯이 순서대로 정확히 한 번씩 있어야 complete
function ConvertFrom-SshSections([string]$text) {
    $markers = @('==user==', '==os-id==', '==os-release==', '==authorized_keys==', '==end==')
    $sec = @{}; $seen = @(); $cur = $null
    foreach ($l in @("$text" -split "\r?\n")) {
        $t = $l.TrimEnd("`r")
        if (Contains $markers $t.Trim()) { $cur = $t.Trim(); $seen += $cur; if (-not $sec.ContainsKey($cur)) { $sec[$cur] = @() }; continue }
        if ($null -ne $cur) { $sec[$cur] += , $t }
    }
    $complete = (Eq ($seen -join ',') ($markers -join ','))
    $first = { param($k) if (-not $sec.ContainsKey($k)) { return '' }; foreach ($x in $sec[$k]) { if ($x.Trim().Length -gt 0) { return $x.Trim() } }; return '' }
    $ak = [string[]]@(if ($sec.ContainsKey('==authorized_keys==')) { $sec['==authorized_keys=='] })
    return @{ complete = $complete; user = (& $first '==user=='); osId = (& $first '==os-id=='); osRelease = (& $first '==os-release=='); ak = $ak }
}
function ConvertFrom-CloudflaredVersion([string]$text) {
    $m = [regex]::Match("$text", '(?m)^cloudflared version (\S+)')
    if ($m.Success) { return $m.Groups[1].Value }
    return $null
}
# cloudflared Access 클라이언트 프로세스(명령줄에 'access <하위 명령>') — PID · 하위 명령만 돌려준다(명령줄은 돌려주지 않는다)
function Get-AccessClientProcesses {
    $rows = @()
    if (-not [string]::IsNullOrEmpty($env:JT_CUTOVER_PROCESS_FIXTURE)) {
        foreach ($l in [IO.File]::ReadAllLines($env:JT_CUTOVER_PROCESS_FIXTURE)) {
            if ($l.Trim().Length -eq 0) { continue }
            $f = $l.Split([char[]]@([char]9), 2)
            $rows += @{ pid = $f[0]; cmd = $(if ($f.Count -lt 2 -or (Eq $f[1] '<null>')) { $null } else { $f[1] }) }
        }
    } else {
        foreach ($p in @(Get-Process -Name cloudflared -ErrorAction SilentlyContinue)) {
            $cmd = $null
            try { $cmd = [string]$p.CommandLine } catch { $cmd = $null }
            $rows += @{ pid = [string]$p.Id; cmd = $cmd }
        }
    }
    $hits = @()
    foreach ($r in $rows) {
        if ([string]::IsNullOrEmpty([string]$r.cmd)) { $hits += "PID $($r.pid) (command line unreadable)"; continue }
        $m = [regex]::Match([string]$r.cmd, '(?i)(?:\A|\s)access\s+([a-z-]+)')
        if ($m.Success) { $hits += "PID $($r.pid) (access $($m.Groups[1].Value.ToLowerInvariant()))" }
    }
    return $hits   # 호출 측이 @()로 모은다(쉼표로 감싸면 빈 목록도 원소 1개가 된다)
}
# 토큰 디렉터리 결정: -CloudflaredTokenDir가 있으면 그 경로, 없으면 ~/.cloudflared. 단 하네스 모드(JT_CUTOVER_PROCESS_FIXTURE 설정)에서는
# 명시 경로만 받는다 — 게이트가 회귀해도 하네스 실행이 실제 운영자 토큰 캐시를 지우지 못하게(2026-12-11 T103 변이 시험에서 실제로 일어났다).
function Resolve-TokenDir([string]$given, [string]$fixtureEnv, [string]$homeDir) {
    if (-not [string]::IsNullOrWhiteSpace($given)) { return @{ dir = $given; error = $null } }
    if (-not [string]::IsNullOrEmpty($fixtureEnv)) { return @{ dir = $null; error = 'harness mode (JT_CUTOVER_PROCESS_FIXTURE set) requires an explicit -CloudflaredTokenDir -- refusing to touch the real Access token cache' } }
    return @{ dir = (Join-Path $homeDir '.cloudflared'); error = $null }
}
# Access 세션 종료(cloudflared에 access logout이 없다 — .claude/rules/infra.md): *-token 삭제 + access 프로세스 0 확인
function Invoke-AccessLogout([string]$dir) {
    $deleted = 0; $errs = @(); $left = @()
    $shown = Mask-Text $dir
    if (Test-Path -LiteralPath $dir -PathType Container) {
        foreach ($f in @(Get-ChildItem -LiteralPath $dir -File | Where-Object { $_.Name.EndsWith('-token', [StringComparison]::Ordinal) })) {
            try { Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop; $deleted++ } catch { $errs += $f.Name }
        }
        $left = @(Get-ChildItem -LiteralPath $dir -File | Where-Object { $_.Name.EndsWith('-token', [StringComparison]::Ordinal) } | ForEach-Object { $_.Name })
    }
    $procs = @(Get-AccessClientProcesses)
    $sw = [Diagnostics.Stopwatch]::StartNew()
    while ($procs.Count -gt 0 -and $sw.Elapsed.TotalSeconds -lt $LogoutGraceSec) { Start-Sleep -Milliseconds 500; $procs = @(Get-AccessClientProcesses) }
    if ($errs.Count -gt 0 -or $left.Count -gt 0) { return @('FAIL', "could not delete $(@($errs + $left | Select-Object -Unique).Count) cached Access token file(s) in ${shown}: $((@($errs + $left | Select-Object -Unique)) -join ', ') -- delete them by hand") }
    if ($procs.Count -gt 0) { return @('FAIL', "cloudflared Access client process(es) still running: $($procs -join ', ') -- stop the listener(s) to end the Access session (.claude/rules/infra.md jt-ops key rules); deleted $deleted cached token file(s) in $shown") }
    return @('PASS', "Access session ended: deleted $deleted cached token file(s) (*-token incl. *-org-token) in $shown; no cloudflared access process left (cloudflared has no 'access logout' subcommand -- .claude/rules/infra.md)")
}

# ---------- OCI ----------
# oci list 출력 → @{ ok; data; error }. 빈 목록이면 CLI는 아무것도 찍지 않는다(빈 출력 = 0개).
function ConvertFrom-OciList([string]$out) {
    if ([string]::IsNullOrWhiteSpace($out)) { return @{ ok = $true; data = @(); error = $null } }
    $obj = $null
    try { $obj = $out | ConvertFrom-Json -Depth 64 } catch { return @{ ok = $false; data = @(); error = "oci output is not JSON: $(Clip $_.Exception.Message 160)" } }
    $data = Prop $obj 'data'
    if ($null -eq $data) { return @{ ok = $false; data = @(); error = 'oci output has no data array' } }
    return @{ ok = $true; data = @($data); error = $null }
}
function Get-InstanceVerdicts($data, $record) {
    $live = @(@($data) | Where-Object { $null -ne $_ -and -not (Eq ([string](Prop $_ 'lifecycle-state')) 'TERMINATED') })
    $nodes = @($record.nodes.Values)
    $recIds = @($nodes | ForEach-Object { [string]$_.id })
    $byId = @{}
    foreach ($x in $live) { $byId[[string](Prop $x 'id')] = $x }
    $missing = @($nodes | Where-Object { -not $byId.ContainsKey([string]$_.id) } | ForEach-Object { "$($_.displayName) ($(Format-Ocid $_.id))" })
    $extra = @($live | Where-Object { -not (Contains $recIds ([string](Prop $_ 'id'))) } | ForEach-Object { "$([string](Prop $_ 'display-name')) ($([string](Prop $_ 'lifecycle-state')), $(Format-Ocid ([string](Prop $_ 'id'))))" })
    $inst = if ($missing.Count -gt 0 -or $extra.Count -gt 0) {
        @('FAIL', "live instance OCIDs differ from the record (infra/oci/import.tf): recorded but absent [$($missing -join ', ')]; live but unrecorded [$($extra -join ', ')]")
    } else { @('PASS', "$($live.Count) live instance OCID(s) = the 2 recorded (infra/oci/import.tf): $((@($nodes | ForEach-Object { "$($_.displayName) ($(Format-Ocid $_.id))" })) -join ', ')") }
    $notRun = @(); $runOk = @()
    $shapeBad = @(); $shapeOk = @()
    foreach ($n in $nodes) {
        $x = if ($byId.ContainsKey([string]$n.id)) { $byId[[string]$n.id] } else { $null }
        if ($null -eq $x) { $notRun += "$($n.displayName): absent"; $shapeBad += "$($n.displayName): absent"; continue }
        $st = [string](Prop $x 'lifecycle-state')
        if (Eq $st 'RUNNING') { $runOk += "$($n.displayName) RUNNING" } else { $notRun += "$($n.displayName): $st" }
        $sh = [string](Prop $x 'shape')
        $sc = Prop $x 'shape-config'
        $oc = Prop $sc 'ocpus'; $mem = Prop $sc 'memory-in-gbs'
        $d = @()
        if (-not (Eq $sh $n.shape)) { $d += "shape $sh (record $($n.shape))" }
        if ($null -eq $oc -or [double]$oc -ne [double]$n.ocpus) { $d += "ocpus $oc (record $($n.ocpus))" }
        if ($null -eq $mem -or [double]$mem -ne [double]$n.memory) { $d += "memory $mem GB (record $($n.memory))" }
        if ($d.Count -gt 0) { $shapeBad += "$($n.displayName): $($d -join ', ')" } else { $shapeOk += "$($n.displayName) $sh $oc OCPU / $mem GB" }
    }
    $run = if ($notRun.Count -gt 0) { @('FAIL', "recorded instance(s) not RUNNING: $($notRun -join '; ')") } else { @('PASS', ($runOk -join ', ')) }
    $shape = if ($shapeBad.Count -gt 0) { @('FAIL', "shape/OCPU/memory differ from infra/oci/instances.tf: $($shapeBad -join '; ')") } else { @('PASS', "$($shapeOk -join '; ') -- as recorded in infra/oci/instances.tf (spec US8 AC2)") }
    return @{ instances = $inst; running = $run; shape = $shape }
}
function Get-BootVolumeVerdict($bvs, $atts, $record) {
    $nodes = @($record.nodes.Values)
    $attached = @(@($atts) | Where-Object { $null -ne $_ -and (Eq ([string](Prop $_ 'lifecycle-state')) 'ATTACHED') })
    $attachedIds = @($attached | ForEach-Object { [string](Prop $_ 'boot-volume-id') })
    $probs = @()
    foreach ($n in $nodes) {
        $c = @($attached | Where-Object { Eq ([string](Prop $_ 'instance-id')) ([string]$n.id) }).Count
        if ($c -ne 1) { $probs += "$($n.displayName): $c ATTACHED boot volume(s) (expected 1)" }
    }
    $all = @(@($bvs) | Where-Object { $null -ne $_ })
    $live = @($all | Where-Object { -not (Contains @('TERMINATED', 'TERMINATING') ([string](Prop $_ 'lifecycle-state'))) })
    $old = @($live | Where-Object { -not (Contains $attachedIds ([string](Prop $_ 'id'))) })
    if ($old.Count -gt 0) { $probs += "$($old.Count) boot volume(s) not attached to any instance: $((@($old | ForEach-Object { "$([string](Prop $_ 'display-name')) ($([string](Prop $_ 'lifecycle-state')), $([string](Prop $_ 'size-in-gbs')) GB)" })) -join ', ')" }
    if ($probs.Count -gt 0) { return @('FAIL', ($probs -join '; ')) }
    return @('PASS', "0 boot volume(s) not attached: $($live.Count) live boot volume(s), each ATTACHED to a recorded instance ($((@($nodes | ForEach-Object { $_.displayName })) -join ', ')); $($all.Count - $live.Count) TERMINATED/TERMINATING ignored")
}

# ============================== 실행 ==============================
$ociRec = Read-OciRecord (Join-Path $repoRoot 'infra/oci')
$cfRec = Read-CloudflareRecord (Join-Path $repoRoot 'infra/cloudflare')

# ---------- 1. v1 저장소(gh, 읽기 전용 GET) ----------
$gh = Resolve-Tool 'gh'
if ($null -eq $gh) {
    Fail 'v1-wf' 'gh CLI not on PATH -- cannot read the v1 repository workflows (fail closed)'
    Fail 'v1-secrets' 'gh CLI not on PATH -- cannot read the v1 repository secrets (fail closed)'
} else {
    $script:wfIgnored = @()
    Check 'v1-wf' {
        $r = Invoke-Process $gh @('api', '--method', 'GET', "repos/$V1Repo/contents/.github/workflows") $ToolTimeoutSec
        if ($r.code -ne 0) { return @('FAIL', "gh api repos/$V1Repo/contents/.github/workflows failed (exit $($r.code)): $(Clip $r.err 240)") }
        $sel = Select-WorkflowFiles (ConvertFrom-JsonStrict $r.out 'gh api contents listing' -NoEnumerate)
        if (-not [string]::IsNullOrEmpty([string]$sel.error)) { return @('FAIL', $sel.error) }
        $entries = @()
        foreach ($f in @($sel.files)) {
            $enc = (@(([string]$f.path).Split('/') | ForEach-Object { [Uri]::EscapeDataString($_) })) -join '/'
            $fr = Invoke-Process $gh @('api', '--method', 'GET', "repos/$V1Repo/contents/$enc") $ToolTimeoutSec
            if ($fr.code -ne 0) { $entries += @{ name = $f.name; text = $null; error = "gh api failed (exit $($fr.code)): $(Clip $fr.err 160)" }; continue }
            $obj = $null
            try { $obj = ConvertFrom-JsonStrict $fr.out "gh api contents/$($f.path)" } catch { $entries += @{ name = $f.name; text = $null; error = $_.Exception.Message }; continue }
            $dec = ConvertFrom-GhFileContent $obj
            $entries += @{ name = $f.name; text = $dec.text; error = $dec.error }
        }
        $v = @(Get-WorkflowsVerdict $entries)
        $ign = if (@($sel.ignored).Count -gt 0) { " (ignored, not .yml/.yaml: $((@($sel.ignored)) -join ', '))" } else { '' }
        return @($v[0], "$($v[1])$ign")
    }
    Check 'v1-secrets' {
        $r = Invoke-Process $gh @('api', '--method', 'GET', "repos/$V1Repo/actions/secrets") $ToolTimeoutSec
        if ($r.code -ne 0) { return @('FAIL', "gh api repos/$V1Repo/actions/secrets failed (exit $($r.code)): $(Clip $r.err 240)") }
        return (Get-SecretsVerdict (ConvertFrom-JsonStrict $r.out 'gh api actions/secrets'))
    }
}

# ---------- 2. OCI 인스턴스(svc-verify 세션 — 없으면 SKIP) ----------
$ociIds = @('oci-instances', 'oci-running', 'oci-shape')
$ociExe = Resolve-Tool 'oci'
if (-not $ociRec.ok) {
    foreach ($id in $ociIds) { Fail $id "infra/oci record unreadable: $($ociRec.error)" }
} elseif ($null -eq $ociExe) {
    foreach ($id in $ociIds) { Skip $id "oci CLI not on PATH -- svc-verify session not provided (operator: install the OCI CLI, then oci session authenticate --profile-name $SvcVerifyProfile)" }
} else {
    $val = Invoke-Process $ociExe @('session', 'validate', '--profile', $SvcVerifyProfile) $OciTimeoutSec -Oci
    if ($val.code -ne 0) {
        foreach ($id in $ociIds) { Skip $id "$SvcVerifyProfile session not available (oci session validate exit $($val.code): $(Clip (First-Line ($val.err + "`n" + $val.out)) 160)) -- operator: oci session authenticate --profile-name $SvcVerifyProfile" }
    } else {
        $auth = if ([string]::IsNullOrWhiteSpace($env:OCI_CLI_AUTH)) { @('--auth', 'security_token') } else { @() }
        $lr = Invoke-Process $ociExe (@('--profile', $SvcVerifyProfile) + $auth + @('compute', 'instance', 'list', '--compartment-id', $ociRec.compartment, '--all', '--output', 'json')) $OciTimeoutSec -Oci
        $parsed = if ($lr.code -eq 0) { ConvertFrom-OciList $lr.out } else { @{ ok = $false; error = "oci compute instance list failed (exit $($lr.code)): $(Clip ($lr.err + ' ' + $lr.out).Trim() 240)" } }
        if (-not $parsed.ok) { foreach ($id in $ociIds) { Fail $id $parsed.error } }
        else {
            $iv = Get-InstanceVerdicts $parsed.data $ociRec
            Emit 'oci-instances' $iv.instances[0] $iv.instances[1]
            Emit 'oci-running' $iv.running[0] $iv.running[1]
            Emit 'oci-shape' $iv.shape[0] $iv.shape[1]
        }
    }
}

# ---------- 3. DNS ----------
$script:digExe = Resolve-Tool 'dig'
$override = [string]$env:JT_CUTOVER_RESOLVER
$hasDnsClient = if (Eq $override 'dig') { $false } else { $null -ne (Get-Command -Name 'Resolve-DnsName' -ErrorAction SilentlyContinue) }
$script:resolver = Select-Resolver $override ($null -ne $script:digExe) $hasDnsClient
$script:dnsCache = @{}
function Resolve-DnsRecords([string]$name, [string]$type) {
    $key = "$name|$type"
    if ($script:dnsCache.ContainsKey($key)) { return $script:dnsCache[$key] }
    $res = $null
    if (-not [string]::IsNullOrEmpty([string]$script:resolver.error)) { $res = @{ ok = $false; status = $null; records = @(); error = $script:resolver.error } }
    elseif (Eq $script:resolver.name 'dig') {
        $r = Invoke-Process $script:digExe @('+nocmd', '+noall', '+comments', '+answer', '+time=5', '+tries=2', $name, $type) $ToolTimeoutSec
        $res = ConvertFrom-DigOutput $(if ($r.code -eq 0) { $r.out } else { "$($r.out)`n$($r.err)" }) $r.code
    } else { $res = Invoke-DnsClientLookup $name $type }
    $script:dnsCache[$key] = $res
    return $res
}
foreach ($h in @('api', 'mainapi')) {
    Check "dns-$h" { Get-EmptyVerdict "$h.$Zone" (Resolve-DnsRecords "$h.$Zone" 'A') (Resolve-DnsRecords "$h.$Zone" 'AAAA') }
}
foreach ($h in @('admin', 'traefik')) {
    Check "dns-$h" {
        if ([string]::IsNullOrEmpty($cfRec.nodeAIp)) { return @('FAIL', "node A reserved IP record unreadable: $($cfRec.nodeAIpError)") }
        return (Get-ProxiedVerdict "$h.$Zone" (Resolve-DnsRecords "$h.$Zone" 'A') $cfRec.nodeAIp)
    }
}
Check 'dns-origin' { Get-OriginVerdict $cfRec @('admin', 'traefik') }
Check 'dns-apex' {
    if ([string]::IsNullOrEmpty($cfRec.nodeAIp)) { return @('FAIL', "node A reserved IP record unreadable: $($cfRec.nodeAIpError)") }
    return (Get-ProxiedVerdict $Zone (Resolve-DnsRecords $Zone 'A') $cfRec.nodeAIp)
}
Check 'dns-preview' {
    if ([string]::IsNullOrEmpty($cfRec.nodeAIp)) { return @('FAIL', "node A reserved IP record unreadable: $($cfRec.nodeAIpError)") }
    return (Get-ProxiedVerdict "preview.$Zone" (Resolve-DnsRecords "preview.$Zone" 'A') $cfRec.nodeAIp)
}

# ---------- 4. HTTP(curl GET · 리디렉션 미추적) ----------
$curlExe = Resolve-Tool 'curl'
if ($null -eq $curlExe) {
    Fail 'http-apex' 'curl not on PATH -- cannot check the Workers headers (fail closed)'
    Fail 'http-preview' 'curl not on PATH -- cannot check the preview Access redirect (fail closed)'
} else {
    Check 'http-apex' { Get-ApexVerdict (Invoke-Process $curlExe @('-sS', '-i', '--max-time', '20', '--proto', '=https', "https://$Zone/api/health") $ToolTimeoutSec) }
    Check 'http-preview' { Get-PreviewVerdict (Invoke-Process $curlExe @('-sS', '-i', '--max-time', '20', '--proto', '=https', "https://preview.$Zone/") $ToolTimeoutSec) }
}

# ---------- 5. 운영자 전용: SSH(jt-ops · cloudflared) · Access 세션 종료 ----------
$sshIds = @('ssh-a-os', 'ssh-a-keys', 'ssh-b-os', 'ssh-b-keys')
if (-not $Operator) {
    Skip 'ssh-client' "operator-only: the workstation cloudflared client pin ($CloudflaredPin) is checked in the operator SSH session -- operator: rerun with -Operator -JtOpsKeyPath <jt-ops key>"
    foreach ($id in $sshIds) { Skip $id 'operator-only: needs the jt-ops key and a cloudflared Access login -- operator: rerun with -Operator -JtOpsKeyPath <jt-ops key>' }
    Skip 'ssh-logout' 'operator-only: the Access session is ended after the operator SSH checks -- operator: rerun with -Operator'
} else {
    $cfExe = Resolve-Tool 'cloudflared'
    Check 'ssh-client' {
        if ($null -eq $cfExe) { return @('FAIL', "cloudflared not on PATH (the ssh ProxyCommand client; pinned $CloudflaredPin)") }
        $r = Invoke-Process $cfExe @('--version') $ToolTimeoutSec
        $ver = ConvertFrom-CloudflaredVersion $r.out
        if ($null -eq $ver) { return @('FAIL', "cannot read 'cloudflared --version' (exit $($r.code)): $(Clip (First-Line ($r.out + "`n" + $r.err)) 160)") }
        if (Eq $ver $CloudflaredPin) { return @('PASS', "first cloudflared on PATH = $ver (pinned $CloudflaredPin -- plan A12 / FR-044); assumes ssh resolves the ProxyCommand's bare 'cloudflared' to this same file (not verified here)") }
        return @('FAIL', "cloudflared on PATH is $ver, pinned $CloudflaredPin (plan A12 / FR-044; docs/runbooks/bootstrap.md T039 step 6 kept 2026.8.3 pending the service-token VD -- settle that decision, do not edit the pin here)")
    }
    # jt-ops 키(공개 키만 읽는다)
    $keyProblem = $null; $jt = $null; $keyFull = $null
    if ([string]::IsNullOrWhiteSpace($JtOpsKeyPath)) { $keyProblem = 'operator mode needs -JtOpsKeyPath <jt-ops private key path> (usage error -- not a SKIP: -Operator was given)' }
    else {
        $keyFull = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($JtOpsKeyPath)
        if (-not (Test-Path -LiteralPath $keyFull -PathType Leaf)) { $keyProblem = "-JtOpsKeyPath file not found: $(Mask-Text $keyFull)" }
        else {
            $pubPath = if ([string]::IsNullOrWhiteSpace($JtOpsPublicKeyPath)) { "$keyFull.pub" } else { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($JtOpsPublicKeyPath) }
            if (-not (Test-Path -LiteralPath $pubPath -PathType Leaf)) { $keyProblem = "jt-ops public key not found: $(Mask-Text $pubPath) (pass -JtOpsPublicKeyPath)" }
            else {
                $pubLines = @([IO.File]::ReadAllLines($pubPath) | Where-Object { $_.Trim().Length -gt 0 })
                if ($pubLines.Count -ne 1) { $keyProblem = "jt-ops public key file has $($pubLines.Count) non-blank line(s) (expected 1)" }
                else {
                    $jt = Get-SshKeyInfo $pubLines[0]
                    if (-not $jt.ok) { $keyProblem = "jt-ops public key unreadable: $($jt.error)" }
                    elseif (-not (Contains $JtOpsKeyTypes $jt.type)) { $keyProblem = "jt-ops key type $($jt.type) is neither sk-ssh-ed25519@openssh.com (FIDO2) nor ssh-ed25519 (.claude/rules/infra.md jt-ops key rules)" }
                }
            }
        }
    }
    $sshExe = Resolve-Tool 'ssh'
    $givenTokenDir = if ([string]::IsNullOrWhiteSpace($CloudflaredTokenDir)) { '' } else { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($CloudflaredTokenDir) }
    $tokenSel = Resolve-TokenDir $givenTokenDir $env:JT_CUTOVER_PROCESS_FIXTURE $HOME
    try {
        foreach ($node in @(@{ tag = 'a'; alias = $SshHostA; fqdn = "ssh-a.$Zone" }, @{ tag = 'b'; alias = $SshHostB; fqdn = "ssh-b.$Zone" })) {
            $osId = "ssh-$($node.tag)-os"; $keysId = "ssh-$($node.tag)-keys"
            $pre = if ($null -ne $keyProblem) { $keyProblem } elseif ($null -eq $sshExe) { 'ssh not on PATH' } elseif ($null -eq $cfExe) { 'cloudflared not on PATH (needed as the ssh ProxyCommand)' } else { $null }
            if ($null -ne $pre) { Fail $osId $pre; Fail $keysId $pre; continue }
            $sshArgs = @('-o', "ProxyCommand=cloudflared access ssh --hostname $($node.fqdn)", '-o', 'IdentitiesOnly=yes', '-i', $keyFull,
                '-o', 'StrictHostKeyChecking=yes', '-o', 'ConnectTimeout=30', '-o', 'ServerAliveInterval=15', '-o', 'ServerAliveCountMax=4',
                '-l', 'ubuntu', $node.alias, $RemoteCommand)
            Write-Host "--- ssh $($node.alias) via $($node.fqdn) (jt-ops key; the Access login may open a browser)"
            $r = Invoke-Interactive $sshExe $sshArgs
            if ($r.code -ne 0) {
                $d = "ssh $($node.alias) exit $($r.code) (see the ssh/cloudflared messages above)$(if (-not [string]::IsNullOrEmpty($r.err)) { ': ' + (Clip $r.err 160) })"
                Fail $osId $d; Fail $keysId $d; continue
            }
            $sec = ConvertFrom-SshSections $r.out
            if (-not $sec.complete) { $d = "ssh $($node.alias): incomplete output (section markers missing)"; Fail $osId $d; Fail $keysId $d; continue }
            Check $osId {
                if ((Eq $sec.osId $ExpectedOsId) -and (Eq $sec.osRelease $ExpectedOsRelease)) { return @('PASS', "$($node.alias): lsb_release = $($sec.osId) $($sec.osRelease)") }
                return @('FAIL', "$($node.alias): lsb_release = $($sec.osId) $($sec.osRelease) (expected $ExpectedOsId $ExpectedOsRelease)")
            }
            Check $keysId {
                if (-not (Eq $sec.user 'ubuntu')) { return @('FAIL', "$($node.alias): session user is '$($sec.user)' (expected ubuntu)") }
                $v = @(Get-AuthorizedKeysVerdict $sec.ak $jt)
                return @($v[0], "$($node.alias) (jt-ops key login as ubuntu): $($v[1])")
            }
        }
    } finally {
        Check 'ssh-logout' {
            if (-not [string]::IsNullOrEmpty([string]$tokenSel.error)) { return @('FAIL', $tokenSel.error) }
            return (Invoke-AccessLogout $tokenSel.dir)
        }
    }
}

# ---------- 6. 운영자 전용: 구 부트 볼륨(운영자 OCI 프로파일) ----------
# 미결 M1(사용자 결정 · T106/T107): 운영자 OCI 프로파일 사용이 .claude/rules/infra.md Harness exception(tofu.tests.ps1 하나)과 충돌 — (a) svc-verify에 boot volume 읽기 추가 · (b) 규칙에 운영자 실행 예외 명시, 결정 전 코드는 그대로.
if (-not $Operator) {
    Skip 'old-bv' "operator-only: boot volumes need volume-family read, which $SvcVerifyProfile lacks -- operator: rerun with -Operator [-OperatorOciProfile <profile>]"
} else {
    Check 'old-bv' {
        if (-not $ociRec.ok) { return @('FAIL', "infra/oci record unreadable: $($ociRec.error)") }
        if ($null -eq $ociExe) { return @('FAIL', 'oci CLI not on PATH') }
        $ads = @(@($ociRec.nodes.Values | ForEach-Object { [string]$_.ad }) | Select-Object -Unique)
        $bvs = @(); $atts = @()
        foreach ($ad in $ads) {
            $base = @('--compartment-id', $ociRec.compartment, '--availability-domain', $ad, '--all', '--output', 'json')
            $r1 = Invoke-Process $ociExe (@('--profile', $OperatorOciProfile, 'bv', 'boot-volume', 'list') + $base) $OciTimeoutSec -Oci
            if ($r1.code -ne 0) { return @('FAIL', "oci bv boot-volume list failed (exit $($r1.code)): $(Clip ($r1.err + ' ' + $r1.out).Trim() 240)") }
            $p1 = ConvertFrom-OciList $r1.out
            if (-not $p1.ok) { return @('FAIL', "oci bv boot-volume list: $($p1.error)") }
            $r2 = Invoke-Process $ociExe (@('--profile', $OperatorOciProfile, 'compute', 'boot-volume-attachment', 'list') + $base) $OciTimeoutSec -Oci
            if ($r2.code -ne 0) { return @('FAIL', "oci compute boot-volume-attachment list failed (exit $($r2.code)): $(Clip ($r2.err + ' ' + $r2.out).Trim() 240)") }
            $p2 = ConvertFrom-OciList $r2.out
            if (-not $p2.ok) { return @('FAIL', "oci compute boot-volume-attachment list: $($p2.error)") }
            $bvs += @($p1.data); $atts += @($p2.data)
        }
        return (Get-BootVolumeVerdict $bvs $atts $ociRec)
    }
}

# ---------- 7. Render · Fly(사용자 확인 입력 — T105) ----------
if ($RenderDeleted) { Pass 'v1-render' 'user-confirmed (-RenderDeleted): Render web service portfolio-django-admin and Postgres my-db deleted, no backup (user decision) -- record the time in docs/runbooks/bootstrap.md section 5 (T105)' }
else { Skip 'v1-render' 'needs the user confirmation: after the Render dashboard shows no service (portfolio-django-admin, my-db), rerun with -RenderDeleted (T105)' }
if ($FlyDeleted) { Pass 'v1-fly' 'user-confirmed (-FlyDeleted): Fly app joshtech-api deleted, no backup (user decision) -- record the time in docs/runbooks/bootstrap.md section 5 (T105)' }
else { Skip 'v1-fly' 'needs the user confirmation: after the Fly dashboard shows no app (joshtech-api), rerun with -FlyDeleted (T105)' }

# ---------- 요약 ----------
Write-Host ''
Write-Host "$script:pass passed, $script:fail failed, $script:skip skipped"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }
