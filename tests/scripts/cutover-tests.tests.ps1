# tests/platform/cutover.tests.ps1 하네스 단위 테스트(T103 — US8 v1 정리·도메인 전환 단언, test-first).
# Run: pwsh -NoProfile -File tests/scripts/cutover-tests.tests.ps1
# Exit 0 = all pass, 1 = failures. 외부 테스트 프레임워크 없음(tests/scripts/cluster-tests.tests.ps1과 같은 구조).
# 배치 이유: 러너 tests/platform/run-platform-tests.ps1은 자기 폴더의 *.tests.ps1을 발견·실행하므로 이 파일은 tests/scripts/에 둔다.
#
# 무엇을 지키나(tasks.md T103 · spec US8 AC1–AC4 · quickstart §US8 · .claude/rules/infra.md):
#   - 결과 줄은 항상 23개(ID마다 정확히 1줄) — 요약 'N passed, N failed, N skipped'의 합도 23이다. 어떤 도구가 없어도 줄이 빠지지 않는다.
#   - 운영자 자격이 필요한 부분(SSH 6줄 · 구 부트 볼륨)은 -Operator 없이는 SKIP이고 ssh · cloudflared · 운영자 프로파일 oci를 부르지 않는다.
#     svc-verify 세션이 없으면(oci 없음 · session validate 실패) oci-* 3줄은 SKIP이고 instance list를 부르지 않는다.
#     Render · Fly는 -RenderDeleted · -FlyDeleted 확인 입력이 있을 때만 PASS, 없으면 SKIP이다. 어느 SKIP도 PASS로 세지 않는다.
#   - 그 밖(gh · DNS · HTTP · 기록 파일)은 SKIP 경로가 없다 — 도구 부재(C04) · 조회 실패(C10) · 기록 파일 문제(C08)는 FAIL(fail closed).
#     세션이 있는데 instance list가 실패하거나(C10) 운영자 bv · attachment 목록이 실패해도(C10 · C09) SKIP이 아니라 FAIL이다.
#   - 기록값(OCID 2 · 컴파트먼트 · AD · shape · 노드 A IP · admin/traefik 선언)은 저장소 infra/ 파일에서 읽는다 — 이 하네스는 합성 기록
#     (합성 OCID · RFC 5737 IP)을 픽스처 repo/infra/에 두고 그 값으로 대조되는지 본다.
#   - 외부 호출은 읽기 전용 허용 목록뿐이다(gh api --method GET · oci session validate · instance/boot-volume/attachment list · dig · curl GET ·
#     cloudflared --version · ssh 고정 원격 명령) — 응답표 밖 호출 0.
#   - 출력에 jt-ops 공개 키 본문 · Access 토큰 파일 내용이 나오지 않는다(지문만).
#   - 실제 ~/.cloudflared는 어떤 실행도 건드리지 못한다: Invoke-Harness가 모든 실행에 픽스처 -CloudflaredTokenDir를 넘기고(첫째 겹),
#     하네스 모드에서 명시 경로가 없으면 cutover.tests.ps1이 토큰 삭제를 거부한다(둘째 겹 · F12). 이 두 겹은 시험 대상이 지켜야 성립하므로
#     변이 사본에서는 무너질 수 있다 — 셋째 겹은 시험 대상과 무관한 자식 홈 격리다(HOME · USERPROFILE · HOMEDRIVE+HOMEPATH · APPDATA ·
#     LOCALAPPDATA · OneDrive · OneDriveConsumer · OneDriveCommercial = 픽스처 home/ · C00; 덮어쓰기를 따르지 않는 GetFolderPath ·
#     HKCU 'Volatile Environment'라는 이름이 든 사본은 실행하지 않는다 — 이름으로만 본다). 셋째 겹이 막지 않는 길(2026-12-11 실측 — 실제 프로필):
#     USERNAME · [Environment]::UserName으로 만든 경로, GetEnvironmentVariable(<이름>, 'User')(HKCU\Environment), HKLM ProfileList,
#     CIM Win32_UserProfile, 이어 붙여 만든 위 이름, 부모에게서 그대로 물려받아 값에 실제 프로필이 든 다른 환경 변수(자식 PATH의 사용자
#     디렉터리 — $script:safePath · PNPM_HOME · GOPATH 등) — 대표 예일 뿐 전부가 아니다 · 목록은 Get-ChildHomeEnv 주석. 이 길은 넷째 겹(사후 탐지)인 자가 점검 SELF-cloudflared만
#     잡는다 — 실제 ~/.cloudflared 목록(이름 + LastWriteTimeUtc만, 내용은 읽지 않는다)을 실행 앞뒤로 비교해 달라지면 FAIL.
#
# 방식 1 — E2E 케이스(C*): 임시 픽스처(%TEMP%/cutovertest-<guid>)에
#     하네스 사본 repo/tests/platform/cutover.tests.ps1(CUTOVER_HARNESS_SCRIPT가 있으면 그 파일의 사본) · 합성 기록 repo/infra/oci/{import,providers,instances}.tf ·
#     repo/infra/cloudflare/{variables,dns}.tf · 가짜 도구 심 bin/<도구>.cmd → bin/fake-tool.ps1 · 응답표 responses.tsv + resp/ ·
#     가짜 홈 home/(.ssh/jt-ops · jt-ops.pub 합성 · .cloudflared 토큰 2 + cert.pem · AppData/{Roaming,Local} · OneDrive/) · 프로세스 표 procs.tsv · tmp/
#   를 만들고 하네스 사본을 자식 pwsh로 실행한다(HOME · USERPROFILE · HOMEDRIVE+HOMEPATH · APPDATA · LOCALAPPDATA · OneDrive* = 픽스처 home/ 아래,
#   TMP/TEMP = 픽스처 tmp/, JT_CUTOVER_RESOLVER=dig, JT_CUTOVER_PROCESS_FIXTURE = procs.tsv,
#   실행마다 시간 상한 — 넘기면 트리째 종료). 자식 PATH = 픽스처 bin + 지금 PATH에서 gh · dig · curl · oci · ssh · cloudflared 파일이 있는 디렉터리를
#   뺀 나머지 — 실제 GitHub · OCI · DNS · HTTP · SSH에 닿지 않는다. 실행마다 자식 PATH에서 처음 찾히는 도구가 픽스처 심(케이스가 뺀 도구는 없음)인지
#   확인하고, 아니면 실행하지 않는다. DNS는 dig로 고정한다(Resolve-DnsName 경로는 실제 DNS를 부르므로 E2E에서 쓰지 않는다 — F06이 본다).
# 가짜 도구: 심이 넘긴 원래 명령줄(FAKE_ARGV = cmd의 %*)을 Windows 규칙으로 나누고, '<도구> <인자를 공백 하나로 이은 것>'에서 픽스처 루트를
#   '<FIX>'로 바꾼 문자열(key)을 응답표에서 ordinal로 찾는다. 없으면 exit 1 + 'fake-tool: no fixture response'(기록 served = default).
#   모든 호출은 calls.log(도구 TAB served TAB 종료코드 TAB argv TAB key)에 남는다. key는 공백으로 이어 인자 경계가 사라지므로, Assert-Run이
#   argv(원소 목록)를 기대 원소 목록과 하나씩 대조한다 — 예: ProxyCommand 한 원소를 여러 원소로 쪼개는 회귀(key는 같다)를 잡는다.
# 방식 2 — 함수 케이스(F*): 하네스 파일을 AST로 읽어 최상위 함수 정의와 계약 상수를 동적 모듈에 넣고 판정 함수를 표로 시험한다
#   (최상위 문장은 실행하지 않는다). F06은 모듈 안에 Resolve-DnsName 함수를 정의해 실제 DNS 없이 그 경로를 본다.
#
# 환경 변수:
#   CUTOVER_HARNESS_SCRIPT      시험할 하네스(기본 tests/platform/cutover.tests.ps1) — 설정되면 요약 줄 끝에 ' (script override: <파일 이름>)'.
#   CUTOVER_HARNESS_TESTS_ONLY  쉼표로 나눈 케이스 ID만 실행한다. 요약 줄 끝에 ' (filtered: …)'. 모르는 ID가 있으면 FAIL.
# 실행 시간: E2E 케이스 하나에 가짜 도구 호출 약 20–25번(호출마다 cmd + pwsh 하나 — 0.4–0.5초) → 케이스당 약 10–15초, 전체 약 2–3분.
#   자식 홈 격리는 케이스당 약 +1.5–2초다(빈 LOCALAPPDATA라 pwsh 모듈 분석 캐시가 없다 — 2026-12-11 C02 A/B 12.7초 대 10.9초).
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$scriptOverride = -not [string]::IsNullOrEmpty($env:CUTOVER_HARNESS_SCRIPT)
$harnessPath = if ($scriptOverride) { $env:CUTOVER_HARNESS_SCRIPT } else { Join-Path $repo 'tests/platform/cutover.tests.ps1' }
$sep = [IO.Path]::PathSeparator
$utf8 = [Text.UTF8Encoding]::new($false)
$script:pass = 0
$script:fail = 0
$script:fixtures = @()
$script:known = @()
$script:only = @()
if (-not [string]::IsNullOrWhiteSpace($env:CUTOVER_HARNESS_TESTS_ONLY)) {
    $script:only = @($env:CUTOVER_HARNESS_TESTS_ONLY.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_.Length -gt 0 })
}
$script:sw = [Diagnostics.Stopwatch]::StartNew()

function Assert([string]$name, [bool]$cond, [string]$detail) {
    if ($cond) { $script:pass++; Write-Host "PASS $name" }
    else { $script:fail++; Write-Host "FAIL $name -- $detail" }
}
# 내용 비교는 ordinal로만 한다(-ceq는 문화권 비교라 무시 가능 문자를 건너뛴다).
function Test-Same([string]$a, [string]$b) { return [string]::Equals($a, $b, [StringComparison]::Ordinal) }
function Has-Text([string]$s, [string]$needle) { return ($null -ne $s -and $s.IndexOf($needle, [StringComparison]::Ordinal) -ge 0) }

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

# ---------- 자가 점검(넷째 겹 · 사후 탐지): 실제 ~/.cloudflared 목록을 실행 앞뒤로 비교한다 ----------
# 이름 + LastWriteTimeUtc만 본다(파일 내용은 열지 않는다). 무엇이든 달라지면(생김 · 사라짐 · 추가 · 삭제 · 시각 변경 · 목록 못 읽음) 마지막에 FAIL이다.
# 감시 대상 = 실제 프로필([Environment]::GetFolderPath('UserProfile') — USERPROFILE 덮어쓰기를 따르지 않는다, 2026-12-11 실측) · $HOME · %USERPROFILE%의 .cloudflared.
# 실행 중에 운영자의 cloudflared 클라이언트가 토큰을 새로 받아도 FAIL로 보인다 — 그때는 FAIL 문구의 이름 · 종류를 보고 판단한다.
function Get-WatchDirs {
    $res = [Collections.Generic.List[string]]::new()
    foreach ($h in @([Environment]::GetFolderPath('UserProfile'), $HOME, $env:USERPROFILE)) {
        if ([string]::IsNullOrWhiteSpace($h)) { continue }
        $p = Join-Path $h '.cloudflared'
        if (@($res | Where-Object { [string]::Equals($_, $p, [StringComparison]::OrdinalIgnoreCase) }).Count -eq 0) { $res.Add($p) }
    }
    return $res.ToArray()   # 호출 측이 @()로 모은다(쉼표로 감싸면 파이프라인에 배열 하나로 간다)
}
function Get-DirSnapshot([string]$path) {
    $e = [Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
    if (-not (Test-Path -LiteralPath $path -PathType Container)) {
        if (Test-Path -LiteralPath $path) { return @{ path = $path; exists = $true; entries = $null; error = 'exists but is not a directory' } }
        return @{ path = $path; exists = $false; entries = $e; error = $null }
    }
    try {
        foreach ($i in @(Get-ChildItem -LiteralPath $path -Force -ErrorAction Stop)) { $e[$i.Name] = "$($i.LastWriteTimeUtc.Ticks)$(if ($i.PSIsContainer) { '/dir' })" }
    } catch { return @{ path = $path; exists = $true; entries = $null; error = $_.Exception.Message } }
    return @{ path = $path; exists = $true; entries = $e; error = $null }
}
# 두 스냅숏의 차이(문자열 목록 — 비어 있으면 같다). 목록을 못 읽었으면 '같다'고 보지 않는다(fail closed).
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
    return $d   # 호출 측이 @()로 모은다
}
$script:watchBefore = @(Get-WatchDirs | ForEach-Object { Get-DirSnapshot $_ })

# ---------- 계약값(하네스 기대) ----------
$ids = @('v1-wf', 'v1-secrets', 'oci-instances', 'oci-running', 'oci-shape', 'dns-api', 'dns-mainapi', 'dns-admin', 'dns-traefik', 'dns-origin',
    'dns-apex', 'dns-preview', 'http-apex', 'http-preview', 'ssh-client', 'ssh-a-os', 'ssh-a-keys', 'ssh-b-os', 'ssh-b-keys', 'ssh-logout',
    'old-bv', 'v1-render', 'v1-fly')
$operatorIds = @('ssh-client', 'ssh-a-os', 'ssh-a-keys', 'ssh-b-os', 'ssh-b-keys', 'ssh-logout', 'old-bv')
$V1Repo = 'joshua92y/joshtech'
$tools = @('gh', 'dig', 'curl', 'oci', 'ssh', 'cloudflared')
$remoteCmd = 'echo ==user==; id -un; echo ==os-id==; lsb_release -is; echo ==os-release==; lsb_release -rs; echo ==authorized_keys==; cat ~ubuntu/.ssh/authorized_keys; echo ==end=='
# 합성 기록(실제 OCID · IP 아님 — RFC 5737 · 'synthetic' 표기)
$syn = @{
    nodeA   = 'ocid1.instance.oc1.ap-chuncheon-1.t103-synthetic-node-a'
    nodeB   = 'ocid1.instance.oc1.ap-chuncheon-1.t103-synthetic-node-b'
    comp    = 'ocid1.tenancy.oc1..t103-synthetic-tenancy'
    ad      = 't103:AP-SYNTHETIC-AD-1'
    nameA   = 't103_node_a'
    nameB   = 't103_node_b'
    shape   = 'VM.Standard.A1.Flex'
    nodeAIp = '192.0.2.10'
}
$cfIp1 = '104.16.0.1'; $cfIp2 = '104.16.0.2'; $cfIp3 = '172.64.0.1'; $cfIp4 = '172.64.0.2'   # Cloudflare 공표 대역 안(프록시 응답 모사)
$nonCfIp = '198.51.100.7'                                                                    # RFC 5737 — Cloudflare 대역 밖
$reqId = '00000000-0000-4000-8000-000000000103'

# ---------- 합성 기록 파일 ----------
function New-ImportTf([string[]]$nodes = @('node_a', 'node_b'), [string[]]$extra = @()) {
    $l = @('# 합성 기록(tests/scripts/cutover-tests.tests.ps1) — 실제 OCID 아님', '')
    foreach ($n in $nodes) {
        $id = if (Test-Same $n 'node_a') { $syn.nodeA } elseif (Test-Same $n 'node_b') { $syn.nodeB } else { "ocid1.instance.oc1.ap-chuncheon-1.t103-synthetic-$n" }
        $l += @('import {', "  to = oci_core_instance.$n", "  id = `"$id`"", '}', '')
    }
    $l += @('import {', '  to = oci_core_vcn.main', '  id = "ocid1.vcn.oc1.ap-chuncheon-1.t103-synthetic-vcn"', '}', '')
    $l += @($extra)
    return ($l -join "`n") + "`n"
}
function New-ProvidersTf([string]$comp = $syn.comp) {
    $l = @('variable "oci_auth" {', '  type    = string', '  default = "APIKey"', '}', '')
    if (-not [string]::IsNullOrEmpty($comp)) { $l += @('variable "compartment_ocid" {', '  type    = string', "  default = `"$comp`"", '}', '') }
    return ($l -join "`n") + "`n"
}
function New-InstanceBlock([string]$key, [string]$name, [string]$shape = $syn.shape, [string]$ocpus = '2', [string]$mem = '13', [switch]$NoShapeConfig, [switch]$DupDisplayName) {
    $l = @("resource `"oci_core_instance`" `"$key`" {", "  availability_domain = `"$($syn.ad)`"", '  compartment_id      = var.compartment_ocid',
        "  display_name        = `"$name`"")
    if ($DupDisplayName) { $l += "  display_name        = `"$name-dup`"" }
    $l += @("  shape               = `"$shape`"", '', '  create_vnic_details {', "    display_name = `"$name`"", '  }', '')
    if (-not $NoShapeConfig) { $l += @('  shape_config {', "    memory_in_gbs = $mem", "    ocpus         = $ocpus", '  }') }
    $l += @('}', '')
    return ($l -join "`n")
}
function New-InstancesTf([string]$a = $null, [string]$b = $null) {
    if ($null -eq $a -or $a.Length -eq 0) { $a = New-InstanceBlock 'node_a' $syn.nameA }
    if ($null -eq $b -or $b.Length -eq 0) { $b = New-InstanceBlock 'node_b' $syn.nameB }
    return "# 합성 기록`n`n" + $a + "`n" + $b
}
function New-CfVariablesTf([string]$ip = $syn.nodeAIp) {
    return (@('variable "zone_name" {', '  type    = string', '  default = "joshuatech.dev"', '}', '', 'variable "node_a_reserved_ip" {',
            '  description = "합성 — RFC 5737"', '  type        = string', "  default     = `"$ip`"", '}', '') -join "`n") + "`n"
}
function New-CfDnsTf([string[]]$hosts = @('auth', 'admin', 'argo', 'vault', 'traefik'), [string]$content = 'var.node_a_reserved_ip', [string]$proxied = 'true') {
    $set = (@($hosts | ForEach-Object { "`"$_`"" })) -join ', '
    return (@('locals {', "  node_a_hosts = toset([$set])", '  tunnel_hosts = toset(["ssh-a", "ssh-b", "k8s"])', '}', '',
            'resource "cloudflare_dns_record" "node_a" {', '  for_each = local.node_a_hosts', '', '  zone_id = local.zone_id',
            '  name    = "${each.key}.${var.zone_name}"', '  type    = "A"', "  content = $content", "  proxied = $proxied", '  ttl     = 1', '}', '',
            'resource "cloudflare_dns_record" "tunnel" {', '  for_each = local.tunnel_hosts', '  type    = "CNAME"', '  proxied = true', '}', '') -join "`n") + "`n"
}
function Get-DefaultRecordFiles {
    return [ordered]@{
        'repo/infra/oci/import.tf'          = (New-ImportTf)
        'repo/infra/oci/providers.tf'       = (New-ProvidersTf)
        'repo/infra/oci/instances.tf'       = (New-InstancesTf)
        'repo/infra/cloudflare/variables.tf' = (New-CfVariablesTf)
        'repo/infra/cloudflare/dns.tf'      = (New-CfDnsTf)
    }
}

# ---------- 합성 SSH 공개 키(낮은 엔트로피 바이트로 실행 중에 만든다 — 실제 키 아님) ----------
function New-SshBlob([string]$type, [int]$seed, [int]$len = 32) {
    $ms = [IO.MemoryStream]::new()
    $put = {
        param([byte[]]$b)
        $n = $b.Length
        $ms.Write([byte[]]@((($n -shr 24) -band 255), (($n -shr 16) -band 255), (($n -shr 8) -band 255), ($n -band 255)), 0, 4)
        $ms.Write($b, 0, $b.Length)
    }
    & $put ([Text.Encoding]::ASCII.GetBytes($type))
    & $put ([byte[]]@(for ($i = 0; $i -lt $len; $i++) { [byte](($seed + $i) % 256) }))
    if (Test-Same $type 'sk-ssh-ed25519@openssh.com') { & $put ([Text.Encoding]::ASCII.GetBytes('ssh:')) }
    return , $ms.ToArray()
}
function New-PubLine([string]$type, [byte[]]$blob, [string]$comment = 't103-synthetic') { return "$type $([Convert]::ToBase64String($blob)) $comment".TrimEnd() }
function Get-Fp([byte[]]$blob) { return 'SHA256:' + [Convert]::ToBase64String([Security.Cryptography.SHA256]::HashData($blob)).TrimEnd('=') }
$jtBlob = New-SshBlob 'ssh-ed25519' 1
$jtLine = New-PubLine 'ssh-ed25519' $jtBlob 'jt-ops-t103-synthetic'
$jtB64 = [Convert]::ToBase64String($jtBlob)
$jtFp = Get-Fp $jtBlob
$v1Blob = New-SshBlob 'ssh-rsa' 101 64
$v1Line = New-PubLine 'ssh-rsa' $v1Blob 'v1-t103-synthetic'
$v1Fp = Get-Fp $v1Blob
$otherEdBlob = New-SshBlob 'ssh-ed25519' 33
$otherEdLine = New-PubLine 'ssh-ed25519' $otherEdBlob
$skBlob = New-SshBlob 'sk-ssh-ed25519@openssh.com' 7
$skLine = New-PubLine 'sk-ssh-ed25519@openssh.com' $skBlob 'sk-t103-synthetic'
$tokenText = 't103-synthetic-token-file'

# ---------- 가짜 도구(픽스처 bin/fake-tool.ps1로 쓴다) ----------
$fakeTool = @'
# 가짜 외부 도구(tests/scripts/cutover-tests.tests.ps1이 픽스처 bin/에 쓴다). 실제 GitHub · OCI · DNS · HTTP · SSH에 닿지 않는다.
# 입력: ..\responses.tsv(줄 = 번호 TAB 종료코드 TAB key) + ..\resp\<번호>.out · <번호>.err
# 기록: ..\calls.log(줄 = 도구 TAB served TAB 종료코드 TAB argv TAB key — argv = 원소 수 + U+001F로 이은 원소들: 인자 경계를 그대로 남긴다)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = [Text.UTF8Encoding]::new($false)
try { [Console]::OutputEncoding = $utf8 } catch { }
# 인자는 심이 넘긴 원래 명령줄(FAKE_ARGV = cmd의 %*)에서 읽는다 — pwsh -File이 '-'로 시작하고 ':'가 든 인자를 쪼개므로 $args를 쓰지 않는다.
# 나누기는 Windows 명령줄 규칙(CommandLineToArgvW)이다.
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
$tool = [string]$env:FAKE_TOOL
$argv = Split-CommandLine ([string]$env:FAKE_ARGV)
$key = ($tool + ' ' + ($argv -join ' ')).TrimEnd().Replace($root, '<FIX>', [StringComparison]::OrdinalIgnoreCase)
$out = ''; $err = ''; $code = 1; $served = 'default'
$hit = $null
foreach ($row in [IO.File]::ReadAllLines((Join-Path $root 'responses.tsv'), $utf8)) {
    $f = $row.Split([char[]]@([char]9), 3)
    if ($f.Count -eq 3 -and [string]::Equals($f[2], $key, [StringComparison]::Ordinal)) { $hit = $f; break }
}
if ($null -ne $hit) {
    $out = [IO.File]::ReadAllText((Join-Path $root "resp\$($hit[0]).out"), $utf8)
    $err = [IO.File]::ReadAllText((Join-Path $root "resp\$($hit[0]).err"), $utf8)
    $code = [int]$hit[1]; $served = 'fixture'
} else { $err = "fake-tool: no fixture response for: $key" }
$us = [string][char]0x1F
$argvField = "$(@($argv).Count)" + (-join @(@($argv) | ForEach-Object { $us + ([string]$_).Replace($root, '<FIX>', [StringComparison]::OrdinalIgnoreCase) }))
$line = "$tool`t$served`t$code`t$argvField`t$key"
for ($i = 0; $i -lt 40; $i++) { try { [IO.File]::AppendAllText((Join-Path $root 'calls.log'), $line + "`n", $utf8); break } catch { Start-Sleep -Milliseconds 25 } }
if (-not [string]::IsNullOrEmpty($err)) { [Console]::Error.WriteLine($err) }
if (-not [string]::IsNullOrEmpty($out)) { [Console]::Out.Write($out) }
exit $code
'@

# <도구>.cmd 심: CRLF, BOM 없음(@echo off가 1행이어야 한다). 도구 이름은 FAKE_TOOL, 받은 명령줄(%*)은 FAKE_ARGV로 넘긴다.
function New-Shim([string]$tool) {
    return (@(
            '@echo off'
            "set `"FAKE_TOOL=$tool`""
            'set "FAKE_ARGV=%*"'
            "`"$([Environment]::ProcessPath)`" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File `"%~dp0fake-tool.ps1`""
            'exit /b %ERRORLEVEL%'
        ) -join "`r`n") + "`r`n"
}

# ---------- 자식 PATH(실제 도구를 가린다) ----------
function Get-SafePath {
    $keep = [Collections.Generic.List[string]]::new()
    foreach ($p in "$env:PATH".Split($sep)) {
        if ([string]::IsNullOrWhiteSpace($p)) { continue }
        try { if (-not [IO.Directory]::Exists($p)) { continue } } catch { continue }
        $hit = $false
        foreach ($t in $tools) {
            foreach ($pat in @("$t.*", $t)) {
                try { if (@([IO.Directory]::EnumerateFiles($p, $pat)).Count -gt 0) { $hit = $true; break } } catch { $hit = $true; break }
            }
            if ($hit) { break }
        }
        if (-not $hit) { $keep.Add($p) }
    }
    return ($keep -join $sep)
}
$script:safePath = Get-SafePath
# 자식 PATH에서 처음 찾히는 명령(디렉터리 순 · 확장자 '' → PATHEXT → .ps1). 없으면 $null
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

# ---------- 응답표 조각 ----------
function Json($o) { return (ConvertTo-Json -InputObject $o -Depth 30 -Compress) }
function R-Json($o) { return @{ out = (Json $o); err = ''; code = 0 } }
function R-Raw([string]$out, [int]$code = 0, [string]$err = '') { return @{ out = $out; err = $err; code = $code } }
function R-Err([string]$err, [int]$code = 1) { return @{ out = ''; err = $err; code = $code } }

function K-Gh([string]$path) { return "gh api --method GET $path" }
$kWfList = K-Gh "repos/$V1Repo/contents/.github/workflows"
$kSecrets = K-Gh "repos/$V1Repo/actions/secrets"
function K-WfFile([string]$name) { return (K-Gh "repos/$V1Repo/contents/.github/workflows/$name") }
$kOciValidate = 'oci session validate --profile svc-verify'
$kOciList = "oci --profile svc-verify --auth security_token compute instance list --compartment-id $($syn.comp) --all --output json"
function K-Bv([string]$profile = 'DEFAULT') { return "oci --profile $profile bv boot-volume list --compartment-id $($syn.comp) --availability-domain $($syn.ad) --all --output json" }
function K-Att([string]$profile = 'DEFAULT') { return "oci --profile $profile compute boot-volume-attachment list --compartment-id $($syn.comp) --availability-domain $($syn.ad) --all --output json" }
function K-Dig([string]$name, [string]$type) { return "dig +nocmd +noall +comments +answer +time=5 +tries=2 $name $type" }
function K-Curl([string]$url) { return "curl -sS -i --max-time 20 --proto =https $url" }
$kCf = 'cloudflared --version'
# ssh 인자 원소(경계의 단일 출처) — ProxyCommand와 원격 명령은 공백이 든 한 원소다. key는 이 원소들을 공백으로 이은 것이다.
function Ssh-Argv([string]$alias, [string]$fqdn) {
    return @('-o', "ProxyCommand=cloudflared access ssh --hostname $fqdn", '-o', 'IdentitiesOnly=yes', '-i', '<FIX>\home\.ssh\jt-ops', '-o', 'StrictHostKeyChecking=yes',
        '-o', 'ConnectTimeout=30', '-o', 'ServerAliveInterval=15', '-o', 'ServerAliveCountMax=4', '-l', 'ubuntu', $alias, $remoteCmd)
}
function K-Ssh([string]$alias, [string]$fqdn) { return 'ssh ' + ((Ssh-Argv $alias $fqdn) -join ' ') }
$kSshA = K-Ssh 'ssh-a' 'ssh-a.joshuatech.dev'
$kSshB = K-Ssh 'ssh-b' 'ssh-b.joshuatech.dev'
$sshArgvByKey = @{ $kSshA = (Ssh-Argv 'ssh-a' 'ssh-a.joshuatech.dev'); $kSshB = (Ssh-Argv 'ssh-b' 'ssh-b.joshuatech.dev') }
$apexUrl = 'https://joshuatech.dev/api/health'
$previewUrl = 'https://preview.joshuatech.dev/'

# GitHub contents API 모사: 디렉터리 목록 · 파일(base64, 60자마다 줄바꿈 — GitHub 형식)
function To-GhBase64([string]$text) {
    $b = [Convert]::ToBase64String($utf8.GetBytes($text))
    $parts = @(for ($i = 0; $i -lt $b.Length; $i += 60) { $b.Substring($i, [Math]::Min(60, $b.Length - $i)) })
    return (($parts -join "`n") + "`n")
}
function New-GhFile([string]$name, [string]$text) {
    return [ordered]@{ name = $name; path = ".github/workflows/$name"; type = 'file'; encoding = 'base64'; content = (To-GhBase64 $text) }
}
$wfListing = @(
    [ordered]@{ name = 'README.md'; path = '.github/workflows/README.md'; type = 'file' },
    [ordered]@{ name = 'deploy-api.yml'; path = '.github/workflows/deploy-api.yml'; type = 'file' },
    [ordered]@{ name = 'deploy-web.yaml'; path = '.github/workflows/deploy-web.yaml'; type = 'file' },
    [ordered]@{ name = 'scripts'; path = '.github/workflows/scripts'; type = 'dir' }
)
$wfApiGood = (@('name: Deploy API', 'on:', '  workflow_dispatch:', '    inputs:', '      reason:', "        description: 'manual only - it''s v1'", '        required: false',
        'jobs:', '  deploy:', '    runs-on: ubuntu-latest', '    steps:', '      - run: echo deploy') -join "`n") + "`n"
$wfWebGood = (@('name: Deploy Web', "'on': [workflow_dispatch]  # v1 frozen (T012)", 'jobs:', '  deploy:', '    runs-on: ubuntu-latest', '    steps:', '      - run: echo web') -join "`n") + "`n"
$wfApiRed = (@('name: Deploy API', 'on:', '  push:', '    branches: [main]', '  workflow_dispatch:', 'jobs:', '  deploy:', '    runs-on: ubuntu-latest') -join "`n") + "`n"

# OCI CLI JSON 모사
function New-Inst([string]$id, [string]$name, [string]$state, [string]$shape = $syn.shape, [double]$ocpus = 2, [double]$mem = 13) {
    return [ordered]@{ 'availability-domain' = $syn.ad; 'display-name' = $name; id = $id; 'lifecycle-state' = $state; shape = $shape; 'shape-config' = [ordered]@{ ocpus = $ocpus; 'memory-in-gbs' = $mem } }
}
function New-Bv([string]$id, [string]$name, [string]$state, [int]$gb = 100) { return [ordered]@{ id = $id; 'display-name' = $name; 'lifecycle-state' = $state; 'size-in-gbs' = $gb } }
function New-Att([string]$id, [string]$bv, [string]$inst, [string]$state) { return [ordered]@{ id = $id; 'boot-volume-id' = $bv; 'instance-id' = $inst; 'lifecycle-state' = $state } }
$bvA = 'ocid1.bootvolume.oc1.ap-chuncheon-1.t103-synthetic-bv-a'
$bvB = 'ocid1.bootvolume.oc1.ap-chuncheon-1.t103-synthetic-bv-b'
$bvOld = 'ocid1.bootvolume.oc1.ap-chuncheon-1.t103-synthetic-bv-old'
$goodBvs = @((New-Bv $bvA 't103_node_a (Boot Volume)' 'AVAILABLE'), (New-Bv $bvB 't103_node_b (Boot Volume)' 'AVAILABLE'), (New-Bv 'ocid1.bootvolume.oc1.ap-chuncheon-1.t103-synthetic-bv-gone' 'deleted v1 volume' 'TERMINATED' 47))
$goodAtts = @((New-Att 'ocid1.instanceattach.t103-synthetic-a' $bvA $syn.nodeA 'ATTACHED'), (New-Att 'ocid1.instanceattach.t103-synthetic-b' $bvB $syn.nodeB 'ATTACHED'),
    (New-Att 'ocid1.instanceattach.t103-synthetic-old' 'ocid1.bootvolume.oc1.ap-chuncheon-1.t103-synthetic-bv-gone' $syn.nodeA 'DETACHED'))

# dig +noall +comments +answer 출력 모사
function Dig-Out([string]$status, [object[]]$records = @()) {
    $l = @(';; Got answer:', ";; ->>HEADER<<- opcode: QUERY, status: $status, id: 4103",
        ";; flags: qr rd ra; QUERY: 1, ANSWER: $(@($records).Count), AUTHORITY: 0, ADDITIONAL: 1", '', ';; OPT PSEUDOSECTION:', '; EDNS: version: 0, flags:; udp: 1232')
    if (@($records).Count -gt 0) {
        $l += ';; ANSWER SECTION:'
        foreach ($r in $records) { $l += "$($r[0]).`t300`tIN`t$($r[1])`t$($r[2])" }
    }
    return @{ out = (($l -join "`n") + "`n"); err = ''; code = 0 }
}
function DigA([string]$name, [string[]]$ips) { return (Dig-Out 'NOERROR' @($ips | ForEach-Object { , @($name, 'A', $_) })) }
# curl -i 출력 모사(첫 응답 블록 + 본문)
function Curl-Out([string]$status, [System.Collections.IDictionary]$headers, [string]$body = '') {
    $l = @("HTTP/2 $status")
    foreach ($k in $headers.Keys) { $l += "${k}: $($headers[$k])" }
    return @{ out = (($l -join "`r`n") + "`r`n`r`n" + $body); err = ''; code = 0 }
}
$apexGood = Curl-Out '200' ([ordered]@{ date = 'Fri, 11 Dec 2026 03:00:00 GMT'; 'content-type' = 'application/json'; 'cache-control' = 'no-store'; 'x-content-type-options' = 'nosniff'; 'x-request-id' = $reqId; server = 'cloudflare'; 'cf-ray' = '8d00000000000103-ICN' }) '{"status":"ok","upstream":"identity-admin","upstream_ms":12,"checks":{}}'
$previewGood = Curl-Out '302' ([ordered]@{ date = 'Fri, 11 Dec 2026 03:00:00 GMT'; location = 'https://joshua-tech.cloudflareaccess.com/cdn-cgi/access/login/preview.joshuatech.dev?kid=t103synthetic&redirect_url=%2F'; server = 'cloudflare'; 'cf-ray' = '8d00000000000104-ICN' })

function Ssh-Out([string]$user = 'ubuntu', [string]$osId = 'Ubuntu', [string]$release = '24.04', [string[]]$ak = @($jtLine), [switch]$NoEnd) {
    $l = @('==user==', $user, '==os-id==', $osId, '==os-release==', $release, '==authorized_keys==') + @($ak)
    if (-not $NoEnd) { $l += '==end==' }
    return @{ out = (($l -join "`n") + "`n"); err = ''; code = 0 }
}

# 기본 응답표 = US8 완료 뒤 기대 상태(-Operator면 운영자 응답까지)
function New-Responses([switch]$Operator) {
    $r = [ordered]@{}
    $r[$kWfList] = R-Json $wfListing
    $r[(K-WfFile 'deploy-api.yml')] = R-Json (New-GhFile 'deploy-api.yml' $wfApiGood)
    $r[(K-WfFile 'deploy-web.yaml')] = R-Json (New-GhFile 'deploy-web.yaml' $wfWebGood)
    $r[$kSecrets] = R-Json ([ordered]@{ total_count = 0; secrets = @() })
    $r[$kOciValidate] = R-Raw "Session is valid until 2026-12-11 13:00:00`n"
    $r[$kOciList] = R-Json ([ordered]@{ data = @((New-Inst $syn.nodeA $syn.nameA 'RUNNING'), (New-Inst $syn.nodeB $syn.nameB 'RUNNING'),
                (New-Inst 'ocid1.instance.oc1.ap-chuncheon-1.t103-synthetic-old' 'v1-leftover' 'TERMINATED')) })
    $r[(K-Dig 'api.joshuatech.dev' 'A')] = Dig-Out 'NXDOMAIN'
    $r[(K-Dig 'api.joshuatech.dev' 'AAAA')] = Dig-Out 'NXDOMAIN'
    $r[(K-Dig 'mainapi.joshuatech.dev' 'A')] = Dig-Out 'NOERROR'
    $r[(K-Dig 'mainapi.joshuatech.dev' 'AAAA')] = Dig-Out 'NOERROR'
    $r[(K-Dig 'admin.joshuatech.dev' 'A')] = DigA 'admin.joshuatech.dev' @($cfIp1, $cfIp2)
    $r[(K-Dig 'traefik.joshuatech.dev' 'A')] = DigA 'traefik.joshuatech.dev' @($cfIp3)
    $r[(K-Dig 'joshuatech.dev' 'A')] = DigA 'joshuatech.dev' @($cfIp1, $cfIp4)
    $r[(K-Dig 'preview.joshuatech.dev' 'A')] = DigA 'preview.joshuatech.dev' @($cfIp3)
    $r[(K-Curl $apexUrl)] = $apexGood
    $r[(K-Curl $previewUrl)] = $previewGood
    if ($Operator) {
        $r[$kCf] = R-Raw "cloudflared version 2026.5.1 (built 2026-05-12-0900 UTC)`n"
        $r[$kSshA] = Ssh-Out
        $r[$kSshB] = Ssh-Out
        $r[(K-Bv)] = R-Json ([ordered]@{ data = $goodBvs })
        $r[(K-Att)] = R-Json ([ordered]@{ data = $goodAtts })
    }
    return $r
}

# ---------- 픽스처 ----------
# $files: 상대 경로 → 내용(값이 $null이면 그 파일을 쓰지 않는다). $omit: 심을 두지 않을 도구. $procs: procs.tsv 줄(pid TAB 명령줄; '<null>' = 읽을 수 없음).
function New-Fixture($responses, [System.Collections.IDictionary]$files = $null, [string[]]$omit = @(), [string[]]$procs = @(), [switch]$NoTokens) {
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('cutovertest-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    $script:fixtures += $dir
    foreach ($sub in @('bin', 'tmp', 'resp', 'home/.ssh', 'home/.cloudflared', 'home/AppData/Roaming', 'home/AppData/Local', 'home/OneDrive', 'repo/tests/platform', 'repo/infra/oci', 'repo/infra/cloudflare')) { New-Item -ItemType Directory -Path (Join-Path $dir $sub) -Force | Out-Null }
    $tsv = [Text.StringBuilder]::new(); $n = 0
    foreach ($k in @($responses.Keys)) {
        $n++; $v = $responses[$k]; $ks = [string]$k
        if ($ks.IndexOf([char]9) -ge 0 -or $ks.IndexOf([char]10) -ge 0 -or $ks.IndexOf([char]13) -ge 0) { throw "fixture key contains a tab or a line break: $ks" }
        [IO.File]::WriteAllText((Join-Path $dir "resp/$n.out"), [string]$v.out, $utf8)
        [IO.File]::WriteAllText((Join-Path $dir "resp/$n.err"), [string]$v.err, $utf8)
        [void]$tsv.Append("$n`t$([int]$v.code)`t$ks`n")
    }
    [IO.File]::WriteAllText((Join-Path $dir 'responses.tsv'), $tsv.ToString(), $utf8)
    foreach ($t in $tools) { if (@($omit | Where-Object { Test-Same $_ $t }).Count -eq 0) { [IO.File]::WriteAllText((Join-Path $dir "bin/$t.cmd"), (New-Shim $t), $utf8) } }
    [IO.File]::WriteAllText((Join-Path $dir 'bin/fake-tool.ps1'), $fakeTool, $utf8)
    [IO.File]::WriteAllText((Join-Path $dir 'procs.tsv'), ((@($procs) -join "`n") + $(if (@($procs).Count -gt 0) { "`n" } else { '' })), $utf8)
    [IO.File]::WriteAllText((Join-Path $dir 'home/.ssh/jt-ops'), "t103-synthetic-private-key-placeholder (not a key)`n", $utf8)
    [IO.File]::WriteAllText((Join-Path $dir 'home/.ssh/jt-ops.pub'), "$jtLine`n", $utf8)
    if (-not $NoTokens) {
        [IO.File]::WriteAllText((Join-Path $dir 'home/.cloudflared/ssh-a.joshuatech.dev-t103synthetic-token'), $tokenText, $utf8)
        [IO.File]::WriteAllText((Join-Path $dir 'home/.cloudflared/joshua-tech.cloudflareaccess.com-org-token'), $tokenText, $utf8)
    }
    [IO.File]::WriteAllText((Join-Path $dir 'home/.cloudflared/cert.pem'), "t103-synthetic-cert-placeholder`n", $utf8)
    if (Test-Path -LiteralPath $harnessPath -PathType Leaf) { Copy-Item -LiteralPath $harnessPath -Destination (Join-Path $dir 'repo/tests/platform/cutover.tests.ps1') }
    $all = Get-DefaultRecordFiles
    if ($null -ne $files) { foreach ($rel in @($files.Keys)) { $all[$rel] = $files[$rel] } }
    foreach ($rel in @($all.Keys)) { if ($null -ne $all[$rel]) { [IO.File]::WriteAllText((Join-Path $dir $rel), [string]$all[$rel], $utf8) } }
    return $dir
}
# 이 실행이 만든 cutovertest-* 디렉터리만, responses.tsv가 있는지 확인하고 지운다
function Remove-Fixture {
    foreach ($f in $script:fixtures) {
        $leaf = Split-Path $f -Leaf
        if (-not $leaf.StartsWith('cutovertest-', [StringComparison]::Ordinal) -or -not (Test-Path -LiteralPath (Join-Path $f 'responses.tsv') -PathType Leaf)) {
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
# 운영자 모드 인자(픽스처 키 · 토큰 디렉터리 — 실제 ~/.ssh · ~/.cloudflared를 가리키지 않는다)
function Get-OperatorArgs([string]$dir) {
    return @('-Operator', '-JtOpsKeyPath', (Join-Path $dir 'home\.ssh\jt-ops'), '-CloudflaredTokenDir', (Join-Path $dir 'home\.cloudflared'))
}

# 자식 홈 격리(셋째 겹 — 시험 대상과 무관): 자식 pwsh(와 그 아래 가짜 도구 심)의 HOME · USERPROFILE · HOMEDRIVE+HOMEPATH · APPDATA · LOCALAPPDATA ·
#   OneDrive · OneDriveConsumer · OneDriveCommercial을 픽스처 home/ 아래로 돌린다 — 시험 대상(또는 변이 사본)이 $HOME · ~ · %USERPROFILE% ·
#   %OneDrive%로 만든 경로는 실제 홈이 아니라 픽스처에 떨어진다.
#   실측(2026-12-11, pwsh 7 · Windows): $HOME · ~ · $PROFILE · %USERPROFILE% 확장 · GetFolderPath(ApplicationData|LocalApplicationData)는 이 환경을
#   따르지만 [Environment]::GetFolderPath('UserProfile')와 HKCU 'Volatile Environment' 키는 따르지 않는다(실제 프로필) — 그래서 그 이름이 든
#   사본은 Invoke-Harness가 실행하지 않는다($homeBypassNames · C00-guard · C00-guard-volatile). 이 거부는 문자열 이름으로만 본다(이어 붙인 이름은 못 막는다).
#   막지 않는 길(같은 실측에서 실제 프로필을 돌려준 것 — 이름 거부도 없다): USERNAME · [Environment]::UserName으로 만든 경로
#   ("$env:SystemDrive\Users\$env:USERNAME"), [Environment]::GetEnvironmentVariable(<이름>, 'User')(HKCU\Environment — 예: OneDrive),
#   HKLM ProfileList의 ProfileImagePath, CIM Win32_UserProfile.LocalPath, 부모에게서 그대로 물려받아 값에 실제 프로필이 든 다른 환경 변수
#   (자식 PATH의 사용자 디렉터리 — $script:safePath · PNPM_HOME · GOPATH 등 — 대표 예일 뿐 전부가 아니다). 이런 사본이 실제 ~/.cloudflared를 바꾸면 사후 탐지(SELF-cloudflared)만 잡는다.
function Get-ChildHomeEnv([string]$dir) {
    $h = [IO.Path]::GetFullPath((Join-Path $dir 'home'))
    $root = [IO.Path]::GetPathRoot($h)
    return [ordered]@{
        HOME               = $h
        USERPROFILE        = $h
        HOMEDRIVE          = $root.TrimEnd('\', '/')
        HOMEPATH           = $h.Substring($root.TrimEnd('\', '/').Length)
        APPDATA            = Join-Path $h 'AppData\Roaming'
        LOCALAPPDATA       = Join-Path $h 'AppData\Local'
        OneDrive           = Join-Path $h 'OneDrive'
        OneDriveConsumer   = Join-Path $h 'OneDrive'
        OneDriveCommercial = Join-Path $h 'OneDrive'
    }
}
# 사본에 이 이름(대소문자 무시)이 들어 있으면 실행하지 않는다 — 환경 덮어쓰기를 따르지 않고 실제 프로필을 돌려주는 출처(위 실측).
$homeBypassNames = @('GetFolderPath', 'Volatile Environment')

# 하네스 사본을 자식 pwsh로 실행한다. 환경은 자식에게만 준다(이 프로세스의 환경은 바꾸지 않는다).
function Invoke-Harness([string]$dir, [string[]]$harnessArgs = @(), [string[]]$omit = @(), [int]$timeoutSec = 240) {
    $h = Join-Path $dir 'repo/tests/platform/cutover.tests.ps1'
    if (-not (Test-Path -LiteralPath $h -PathType Leaf)) { return @{ out = "<missing harness: $harnessPath>"; err = ''; code = 127; wall = 0.0; timedOut = $false } }
    $hText = [IO.File]::ReadAllText($h)
    foreach ($bn in $homeBypassNames) {
        if ($hText.IndexOf($bn, [StringComparison]::OrdinalIgnoreCase) -ge 0) {
            return @{ out = "<refusing to run: the harness copy names $bn, which returns the real profile regardless of the home environment override (home isolation bypass)>"; err = ''; code = 125; wall = 0.0; timedOut = $false }
        }
    }
    $childPath = (Join-Path $dir 'bin') + $sep + $script:safePath
    foreach ($t in $tools) {
        $first = Find-FirstCommand $childPath $t
        $omitted = @($omit | Where-Object { Test-Same $_ $t }).Count -gt 0
        if ($omitted) {
            if ($null -ne $first) { return @{ out = "<refusing to run: '$t' is reachable on the child PATH ($first)>"; err = ''; code = 125; wall = 0.0; timedOut = $false } }
        } elseif (-not [string]::Equals($first, (Join-Path (Join-Path $dir 'bin') "$t.cmd"), [StringComparison]::OrdinalIgnoreCase)) {
            return @{ out = "<refusing to run: the first $t on the child PATH is '$first', not the fixture shim>"; err = ''; code = 125; wall = 0.0; timedOut = $false }
        }
    }
    # 안전: 모든 실행에 픽스처 토큰 디렉터리를 넘긴다 — 게이트가 회귀(또는 변이)해도 실제 ~/.cloudflared의 Access 토큰을 지우지 못하게.
    #   2026-12-11 변이 시험에서 게이트를 뺀 사본이 기본 경로(실제 홈)의 *-token을 지운 일이 있다. 둘째 겹 = 하네스 모드에서 명시 경로를
    #   요구하는 cutover.tests.ps1의 Resolve-TokenDir(F12). 두 겹 모두 시험 대상이 지켜야 성립하므로, 셋째 겹은 아래 자식 홈 격리(C00)다.
    $argsAll = @($harnessArgs)
    if (@($argsAll | Where-Object { Test-Same ([string]$_) '-CloudflaredTokenDir' }).Count -eq 0) { $argsAll += @('-CloudflaredTokenDir', (Join-Path $dir 'home\.cloudflared')) }
    $psi = [Diagnostics.ProcessStartInfo]::new([Environment]::ProcessPath)
    foreach ($x in @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $h) + $argsAll) { $psi.ArgumentList.Add([string]$x) }
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.RedirectStandardInput = $true
    $psi.Environment['PATH'] = $childPath
    $homeEnv = Get-ChildHomeEnv $dir
    foreach ($k in @($homeEnv.Keys)) { $psi.Environment[$k] = $homeEnv[$k] }
    $psi.Environment['TMP'] = Join-Path $dir 'tmp'
    $psi.Environment['TEMP'] = Join-Path $dir 'tmp'
    $psi.Environment['JT_CUTOVER_RESOLVER'] = 'dig'
    $psi.Environment['JT_CUTOVER_PROCESS_FIXTURE'] = Join-Path $dir 'procs.tsv'
    foreach ($k in @('OCI_CLI_AUTH', 'OCI_CLI_PROFILE', 'OCI_CLI_CONFIG_FILE', 'KUBECONFIG')) { [void]$psi.Environment.Remove($k) }
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $p = [Diagnostics.Process]::Start($psi)
    $p.StandardInput.Close()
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
    $tail = if ($lines.Count -gt 30) { @('...') + $lines[($lines.Count - 30)..($lines.Count - 1)] } else { $lines }
    return "code=$($r.code) wall=$([Math]::Round([double]$r.wall, 1))s timedOut=$($r.timedOut) out=[$($tail -join ' | ')] err=[$($r.err.Trim())]"
}
# id의 결과 줄('PASS|FAIL|SKIP <id>: <detail>') → @{ n = 줄 수; status; detail; line }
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
# 여러 ID를 한 상태로(문구는 보지 않는다)
function Assert-Ids([string]$name, $r, [string[]]$idList, [string]$status) {
    $bad = @()
    foreach ($id in $idList) { $x = Get-IdResult $r $id; if ($x.n -ne 1 -or -not (Test-Same $x.status $status)) { $bad += "$id=[$($x.line)]" } }
    Assert $name ($bad.Count -eq 0) "expected $status for all: $($bad -join ' || ')"
}
# calls.log 줄(도구 TAB served TAB code TAB argv TAB key) → @{ tool; served; code; argv(string[] — 읽을 수 없으면 $null); key }
function ConvertFrom-ArgvField([string]$field) {
    $parts = $field.Split([char]0x1F)
    $n = 0
    if (-not [int]::TryParse($parts[0], [Globalization.NumberStyles]::None, [Globalization.CultureInfo]::InvariantCulture, [ref]$n) -or $parts.Count -ne $n + 1) { return $null }
    if ($n -eq 0) { return , [string[]]@() }
    return , [string[]]$parts[1..$n]
}
function Get-Calls([string]$dir) {
    $p = Join-Path $dir 'calls.log'
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { return @() }
    return @(foreach ($l in [IO.File]::ReadAllLines($p)) {
            if ($l.Trim().Length -eq 0) { continue }
            $f = $l.Split([char[]]@([char]9), 5)
            @{ tool = $f[0]; served = $(if ($f.Count -ge 2) { $f[1] } else { '' }); code = $(if ($f.Count -ge 3) { $f[2] } else { '' })
                argv = $(if ($f.Count -ge 4) { ConvertFrom-ArgvField $f[3] } else { $null }); key = $(if ($f.Count -ge 5) { $f[4] } else { '' }) }
        })
}
# 호출의 기대 인자 원소: ssh는 Ssh-Argv(공백이 든 원소 2개), 나머지(gh · oci · dig · curl · cloudflared)는 어느 인자에도 공백이 없으므로 key를 공백으로 나눈 것.
function Get-ExpectedArgv($c) {
    $tool = [string]$c['tool']; $key = [string]$c['key']
    if (Test-Same $tool 'ssh') { if ($sshArgvByKey.ContainsKey($key)) { return , [string[]]$sshArgvByKey[$key] }; return $null }
    if (-not $key.StartsWith("$tool ", [StringComparison]::Ordinal)) { return $null }
    return , [string[]]$key.Substring($tool.Length + 1).Split(' ')
}
function Test-ArgvExact($c) {
    $exp = Get-ExpectedArgv $c
    $got = $c['argv']
    if ($null -eq $exp -or $null -eq $got -or $exp.Count -ne $got.Count) { return $false }
    for ($i = 0; $i -lt $exp.Count; $i++) { if (-not (Test-Same $exp[$i] $got[$i])) { return $false } }
    return $true
}
function Format-Calls($calls) { return 'calls=[' + ((@(@($calls) | Select-Object -First 60 | ForEach-Object { "$($_['served']):$($_['key'])" })) -join ' | ') + ']' }
function Count-Key($calls, [string]$key) { return @(@($calls) | Where-Object { Test-Same ([string]$_['key']) $key }).Count }
function Count-Tool($calls, [string]$tool) { return @(@($calls) | Where-Object { Test-Same ([string]$_['tool']) $tool }).Count }
# 읽기 전용 허용 목록(도구별 — 정규식 전체 일치)
$allowed = @{
    gh          = @('\Agh api --method GET repos/joshua92y/joshtech/(contents/\.github/workflows(/[^ ]+)?|actions/secrets)\z')
    oci         = @('\Aoci session validate --profile svc-verify\z',
        '\Aoci --profile svc-verify --auth security_token compute instance list --compartment-id \S+ --all --output json\z',
        '\Aoci --profile \S+ (bv boot-volume list|compute boot-volume-attachment list) --compartment-id \S+ --availability-domain \S+ --all --output json\z')
    dig         = @('\Adig \+nocmd \+noall \+comments \+answer \+time=5 \+tries=2 [a-z0-9.-]+ (A|AAAA)\z')
    curl        = @('\Acurl -sS -i --max-time 20 --proto =https https://[a-z0-9.-]+/\S*\z')
    cloudflared = @('\Acloudflared --version\z')
    ssh         = @(('\A' + [regex]::Escape($kSshA) + '\z'), ('\A' + [regex]::Escape($kSshB) + '\z'))
}
function Test-AllowedCall($c) {
    $list = $allowed[[string]$c['tool']]
    if ($null -eq $list) { return $false }
    foreach ($re in $list) { if ([regex]::IsMatch([string]$c['key'], $re)) { return $true } }
    return $false
}
# 모든 실행 공통: 끝까지 돌았다(요약 줄) · 결과 줄 23개(ID마다 1줄) · 요약 합 23 · 응답표 밖 호출 0 · 허용 목록 밖 호출 0 · 키 본문 · 토큰 내용 출력 0
function Assert-Run([string]$id, $r, [string]$dir) {
    $lines = @(Get-Lines $r)
    $last = if ($lines.Count -gt 0) { $lines[$lines.Count - 1] } else { '' }
    $m = [regex]::Match($last, '\A(\d+) passed, (\d+) failed, (\d+) skipped\z')
    Assert "${id}-end: ran to completion (no timeout; last line is the 'N passed, N failed, N skipped' summary)" ((-not $r.timedOut) -and $m.Success) (Format-Result $r)
    $sum = if ($m.Success) { [int]$m.Groups[1].Value + [int]$m.Groups[2].Value + [int]$m.Groups[3].Value } else { -1 }
    $missing = @($ids | Where-Object { (Get-IdResult $r $_).n -ne 1 })
    $resultLines = @($lines | Where-Object { [regex]::IsMatch($_, '\A(PASS|FAIL|SKIP) [a-z0-9-]+: ') })
    Assert "${id}-ids: exactly one result line per id (23 ids, 23 result lines, summary total 23)" ($missing.Count -eq 0 -and $resultLines.Count -eq 23 -and $sum -eq 23) "missing/duplicated=[$($missing -join ',')] resultLines=$($resultLines.Count) summaryTotal=$sum"
    $calls = @(Get-Calls $dir)
    $unserved = @($calls | Where-Object { Test-Same ([string]$_['served']) 'default' })
    Assert "${id}-served: every external call matched a fixture response (no call outside the scenario)" ($unserved.Count -eq 0) "outside: $((@($unserved | ForEach-Object { $_['key'] })) -join ' || ')"
    $bad = @($calls | Where-Object { -not (Test-AllowedCall $_) })
    Assert "${id}-ro: every external call is on the read-only allowlist" ($bad.Count -eq 0) "not allowed: $((@($bad | ForEach-Object { $_['key'] })) -join ' || ')"
    $split = @($calls | Where-Object { -not (Test-ArgvExact $_) })
    Assert "${id}-argv: every external call's argv matches the expected elements one by one (argument boundaries, not just the space-joined key)" ($split.Count -eq 0) "boundary mismatch: $((@($split | ForEach-Object { "$($_['tool']) got $(@($_['argv']).Count) element(s) [$((@($_['argv'])) -join ' | ')]" })) -join ' || ')"
    $leak = @()
    foreach ($s in @($jtB64, $tokenText, [Convert]::ToBase64String($v1Blob))) { if ((Has-Text $r.out $s) -or (Has-Text $r.err $s)) { $leak += $s.Substring(0, 12) + '...' } }
    Assert "${id}-noleak: output carries no public-key body and no token-file content (fingerprints only)" ($leak.Count -eq 0) "leaked: $($leak -join ', ')"
}
function Get-TokenNames([string]$dir) { return @(Get-ChildItem -LiteralPath (Join-Path $dir 'home/.cloudflared') -File | ForEach-Object { $_.Name } | Sort-Object) }

# ---------- 함수 케이스용: 하네스의 최상위 함수 + 계약 상수만 동적 모듈에 정의한다(최상위 문장은 실행하지 않는다) ----------
$constNames = [string[]]@('V1Repo', 'Zone', 'CloudflareIpv4', 'CloudflaredPin', 'AccessLoginHost', 'AccessLoginPathPrefix', 'ExpectedOsId', 'ExpectedOsRelease',
    'JtOpsKeyTypes', 'SshKeyTypes', 'RemoteCommand', 'SvcVerifyProfile')
function Import-HarnessModule([string]$path) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "harness file not found: $path" }
    $tokens = $null; $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($path, [ref]$tokens, [ref]$errors)
    if (@($errors).Count -gt 0) { throw "harness does not parse: $(@($errors)[0].Message)" }
    $funcs = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false))
    $consts = @($ast.EndBlock.Statements | Where-Object {
            $_ -is [System.Management.Automation.Language.AssignmentStatementAst] -and $_.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and
            [Array]::IndexOf($constNames, [string]$_.Left.VariablePath.UserPath) -ge 0 })
    $found = @($consts | ForEach-Object { [string]$_.Left.VariablePath.UserPath })
    $miss = @($constNames | Where-Object { [Array]::IndexOf($found, $_) -lt 0 })
    if ($miss.Count -gt 0) { throw "harness lacks contract constant(s): $($miss -join ', ')" }
    $text = ((@($consts | ForEach-Object { $_.Extent.Text }) + @($funcs | ForEach-Object { $_.Extent.Text }) + @('Export-ModuleMember -Function @()')) -join "`n")
    return (New-Module -Name ('cutoverharness-' + [guid]::NewGuid().ToString('N')) -ScriptBlock ([scriptblock]::Create($text)))
}
function Test-ModuleHas($mod, [string]$fn) { return [bool](& $mod { param($n) $null -ne (Get-Command -Name $n -CommandType Function -ErrorAction SilentlyContinue) } $fn) }
function Require-Functions($mod, [string[]]$names) {
    $miss = @($names | Where-Object { -not (Test-ModuleHas $mod $_) })
    if ($miss.Count -gt 0) { throw "harness lacks function(s): $($miss -join ', ')" }
}
$script:mod = $null
function Get-Mod {
    if ($null -eq $script:mod) { $script:mod = Import-HarnessModule $harnessPath }
    return $script:mod
}
function Fmt($v) { if ($null -eq $v) { return '<null>' }; return (@($v) | ForEach-Object { "$_" }) -join ',' }

# ================================================================ E2E 케이스 ================================================================

Test-Case 'C00' 'child home isolation: the child pwsh sees HOME · USERPROFILE · ~ · HOMEDRIVE+HOMEPATH · APPDATA · LOCALAPPDATA · OneDrive* inside <fixture>\home; a harness naming GetFolderPath or ''Volatile Environment'' is refused' {
    # 막지 않는 길(USERNAME으로 만든 경로 · GetEnvironmentVariable(…, 'User') · HKLM ProfileList · Win32_UserProfile)은 여기서 시험하지 않는다 —
    #   실제 프로필을 돌려주므로(Get-ChildHomeEnv 주석의 실측) 사후 탐지 SELF-cloudflared만 잡는다.
    $dir = New-Fixture (New-Responses)
    $hc = Join-Path $dir 'repo/tests/platform/cutover.tests.ps1'
    # 탐침(시험 대상 대신 픽스처 사본 자리에 둔다): 홈에서 나오는 위치를 찍기만 한다 — 아무것도 쓰거나 지우지 않는다
    $probe = @(
        '"HOME=$HOME"'
        '"USERPROFILE=$env:USERPROFILE"'
        '"TILDE=$((Resolve-Path -Path ''~'').ProviderPath)"'
        '"HOMEDRIVEPATH=$env:HOMEDRIVE$env:HOMEPATH"'
        '"APPDATA=$env:APPDATA"'
        '"LOCALAPPDATA=$env:LOCALAPPDATA"'
        '"ONEDRIVE=$env:OneDrive"'
        '"ONEDRIVECONSUMER=$env:OneDriveConsumer"'
        '"ONEDRIVECOMMERCIAL=$env:OneDriveCommercial"'
        '"TOKENDIR=$(Join-Path $HOME ''.cloudflared'')"'
    ) -join "`n"
    [IO.File]::WriteAllText($hc, $probe + "`n", $utf8)
    $r = Invoke-Harness $dir
    $fixHome = [IO.Path]::GetFullPath((Join-Path $dir 'home'))
    $realProfile = [Environment]::GetFolderPath('UserProfile')
    $got = @{}
    foreach ($l in @(Get-Lines $r)) { $i = $l.IndexOf('='); if ($i -gt 0) { $got[$l.Substring(0, $i)] = $l.Substring($i + 1) } }
    $bad = @()
    foreach ($k in @('HOME', 'USERPROFILE', 'TILDE', 'HOMEDRIVEPATH', 'APPDATA', 'LOCALAPPDATA', 'ONEDRIVE', 'ONEDRIVECONSUMER', 'ONEDRIVECOMMERCIAL', 'TOKENDIR')) {
        $v = [string]$got[$k]
        $inside = (Test-Same $v $fixHome) -or $v.StartsWith($fixHome + '\', [StringComparison]::OrdinalIgnoreCase)
        if (-not $inside) { $bad += "$k=[$($v.Replace($realProfile, '<real-profile>', [StringComparison]::OrdinalIgnoreCase))]" }
    }
    Assert 'C00-home: every home-derived location in the child is inside <fixture>\home (so $HOME/.cloudflared of any harness copy is the fixture)' ($r.code -eq 0 -and $bad.Count -eq 0) "outside the fixture home: $($bad -join ' ; ') :: code=$($r.code) out=[$(((@(Get-Lines $r) | Select-Object -First 3) -join ' | ').Replace($realProfile, '<real-profile>', [StringComparison]::OrdinalIgnoreCase))]"
    # GetFolderPath('UserProfile')는 USERPROFILE을 따르지 않는다(실측) — 그 이름이 든 사본은 실행하지 않는다(탐침은 찍기만 하므로 실행돼도 무해)
    [IO.File]::WriteAllText($hc, "`"P=`$([Environment]::GetFolderPath('UserProfile'))`"`n", $utf8)
    $g = Invoke-Harness $dir
    Assert 'C00-guard: a harness copy that names GetFolderPath is refused (exit 125, not started)' ($g.code -eq 125 -and (Has-Text $g.out 'GetFolderPath') -and -not (Has-Text $g.out 'P=')) "code=$($g.code) out=[$($g.out.Replace($realProfile, '<real-profile>', [StringComparison]::OrdinalIgnoreCase))]"
    # HKCU 'Volatile Environment'도 덮어쓰기를 따르지 않는다(실측 — 실제 프로필) — 그 이름이 든 사본도 실행하지 않는다(탐침은 찍기만 한다)
    [IO.File]::WriteAllText($hc, "`"V=`$((Get-ItemProperty 'HKCU:\Volatile Environment').USERPROFILE)`"`n", $utf8)
    $v = Invoke-Harness $dir
    Assert 'C00-guard-volatile: a harness copy that names the HKCU ''Volatile Environment'' key is refused (exit 125, not started)' ($v.code -eq 125 -and (Has-Text $v.out 'Volatile Environment') -and -not (Has-Text $v.out 'V=')) "code=$($v.code) out=[$($v.out.Replace($realProfile, '<real-profile>', [StringComparison]::OrdinalIgnoreCase))]"
}

Test-Case 'C01' 'default run (no switches) against the post-US8 state: agent-runnable items PASS, operator-only and confirmation items SKIP' {
    $dir = New-Fixture (New-Responses)
    $r = Invoke-Harness $dir
    Assert-Run 'C01' $r $dir
    Assert 'C01-exit: exit 0 (no FAIL; SKIP allowed)' ($r.code -eq 0) (Format-Result $r)
    Assert 'C01-summary: 14 passed, 0 failed, 9 skipped' (Test-Same (Get-Lines $r)[-1] '14 passed, 0 failed, 9 skipped') (Format-Result $r)
    Assert-Id 'C01-v1-wf: PASS names both workflow files and ignores README.md / the subdirectory' $r 'v1-wf' 'PASS' @('2 workflow file(s)', 'deploy-api.yml', 'deploy-web.yaml', 'README.md')
    Assert-Id 'C01-v1-secrets: PASS total_count 0' $r 'v1-secrets' 'PASS' @('total_count 0')
    Assert-Id 'C01-oci-instances: PASS (2 recorded OCIDs; TERMINATED leftovers ignored)' $r 'oci-instances' 'PASS' @($syn.nameA, $syn.nameB)
    Assert-Id 'C01-oci-running: PASS' $r 'oci-running' 'PASS' @('RUNNING')
    Assert-Id 'C01-oci-shape: PASS (shape · 2 OCPU · 13 GB from the record)' $r 'oci-shape' 'PASS' @($syn.shape)
    Assert-Ids 'C01-dns: api · mainapi empty, admin · traefik · apex · preview proxied, origin declared' $r @('dns-api', 'dns-mainapi', 'dns-admin', 'dns-traefik', 'dns-origin', 'dns-apex', 'dns-preview') 'PASS'
    Assert-Id 'C01-http-apex: PASS with cf-ray + x-request-id' $r 'http-apex' 'PASS' @('cf-ray', 'x-request-id', '200')
    Assert-Id 'C01-http-preview: PASS 302 Access' $r 'http-preview' 'PASS' @('302', 'joshua-tech.cloudflareaccess.com')
    foreach ($id in $operatorIds) { Assert-Id "C01-$id-skip: SKIP names -Operator" $r $id 'SKIP' @('-Operator') }
    Assert-Id 'C01-render-skip: SKIP names -RenderDeleted' $r 'v1-render' 'SKIP' @('-RenderDeleted')
    Assert-Id 'C01-fly-skip: SKIP names -FlyDeleted' $r 'v1-fly' 'SKIP' @('-FlyDeleted')
    $calls = @(Get-Calls $dir)
    Assert 'C01-no-operator-calls: no ssh · cloudflared · operator-profile oci call without -Operator' ((Count-Tool $calls 'ssh') -eq 0 -and (Count-Tool $calls 'cloudflared') -eq 0 -and (Count-Key $calls (K-Bv)) -eq 0 -and (Count-Key $calls (K-Att)) -eq 0) (Format-Calls $calls)
    Assert 'C01-tokens-untouched: Access token files are not deleted without -Operator' ((Get-TokenNames $dir).Count -eq 3) "tokens=[$((Get-TokenNames $dir) -join ',')]"
    Assert 'C01-oci-calls: svc-verify validate once, instance list once' ((Count-Key $calls $kOciValidate) -eq 1 -and (Count-Key $calls $kOciList) -eq 1) (Format-Calls $calls)
    Assert 'C01-gh-calls: listing + 2 workflow files + secrets = 4 gh calls (README.md and the subdirectory are not fetched)' ((Count-Tool $calls 'gh') -eq 4) (Format-Calls $calls)
}

Test-Case 'C02' 'red: pre-cutover state (push trigger, secrets left, v1 records, DNS-only, Pages CNAME, no Workers header)' {
    $resp = New-Responses
    $resp[(K-WfFile 'deploy-api.yml')] = R-Json (New-GhFile 'deploy-api.yml' $wfApiRed)
    $resp[$kSecrets] = R-Json ([ordered]@{ total_count = 2; secrets = @([ordered]@{ name = 'SSH_PRIVATE_KEY' }, [ordered]@{ name = 'CF_API_TOKEN' }) })
    $resp[(K-Dig 'api.joshuatech.dev' 'A')] = DigA 'api.joshuatech.dev' @($nonCfIp)
    $resp[(K-Dig 'mainapi.joshuatech.dev' 'A')] = Dig-Out 'NOERROR' @(, @('mainapi.joshuatech.dev', 'CNAME', 'v1-api.t103-synthetic.example.'))
    $resp[(K-Dig 'admin.joshuatech.dev' 'A')] = DigA 'admin.joshuatech.dev' @($syn.nodeAIp)
    $resp[(K-Dig 'joshuatech.dev' 'A')] = Dig-Out 'NOERROR' @(@('joshuatech.dev', 'CNAME', 'joshtech-frontend.pages.dev.'), @('joshtech-frontend.pages.dev', 'A', $cfIp2))
    $resp[(K-Dig 'preview.joshuatech.dev' 'A')] = Dig-Out 'NXDOMAIN'
    $resp[(K-Curl $apexUrl)] = Curl-Out '200' ([ordered]@{ 'content-type' = 'text/html'; server = 'cloudflare'; 'cf-ray' = '8d00000000000105-ICN' }) '<html>v1</html>'
    $resp[(K-Curl $previewUrl)] = Curl-Out '404' ([ordered]@{ server = 'cloudflare'; 'cf-ray' = '8d00000000000106-ICN' })
    $dir = New-Fixture $resp
    $r = Invoke-Harness $dir
    Assert-Run 'C02' $r $dir
    Assert 'C02-exit: exit 1 (FAIL present)' ($r.code -eq 1) (Format-Result $r)
    Assert-Id 'C02-v1-wf: FAIL names the file and its push trigger' $r 'v1-wf' 'FAIL' @('deploy-api.yml', 'push', 'workflow_dispatch')
    Assert-Id 'C02-v1-secrets: FAIL counts the remaining secrets by name' $r 'v1-secrets' 'FAIL' @('2 secret', 'SSH_PRIVATE_KEY', 'CF_API_TOKEN')
    Assert-Id 'C02-dns-api: FAIL still resolves (address not printed)' $r 'dns-api' 'FAIL' @('api.joshuatech.dev', 'A x1') @($nonCfIp)
    Assert-Id 'C02-dns-mainapi: FAIL CNAME left' $r 'dns-mainapi' 'FAIL' @('CNAME x1')
    Assert-Id 'C02-dns-admin: FAIL answers the node A origin directly (DNS-only)' $r 'dns-admin' 'FAIL' @('node A') @($syn.nodeAIp)
    Assert-Id 'C02-dns-traefik: still PASS (independent)' $r 'dns-traefik' 'PASS'
    Assert-Id 'C02-dns-apex: FAIL CNAME in the answer (Pages / DNS-only), even though the A is a Cloudflare address' $r 'dns-apex' 'FAIL' @('CNAME')
    Assert-Id 'C02-dns-preview: FAIL NXDOMAIN' $r 'dns-preview' 'FAIL' @('NXDOMAIN')
    Assert-Id 'C02-http-apex: FAIL no x-request-id (not the BFF Worker)' $r 'http-apex' 'FAIL' @('no x-request-id', 'cf-ray present')
    Assert-Id 'C02-http-preview: FAIL status 404 (expected 302)' $r 'http-preview' 'FAIL' @('404', '302')
    Assert-Ids 'C02-unaffected: oci-* and dns-origin still PASS' $r @('oci-instances', 'oci-running', 'oci-shape', 'dns-origin') 'PASS'
}

Test-Case 'C03' 'svc-verify session absent -> oci-* SKIP without listing; -RenderDeleted alone -> render PASS, fly SKIP' {
    $resp = New-Responses
    $resp[$kOciValidate] = R-Err "ERROR: The session token has expired. Run oci session refresh or oci session authenticate.`n" 1
    $resp.Remove($kOciList)
    $dir = New-Fixture $resp
    $r = Invoke-Harness $dir @('-RenderDeleted')
    Assert-Run 'C03' $r $dir
    Assert 'C03-exit: exit 0' ($r.code -eq 0) (Format-Result $r)
    foreach ($id in @('oci-instances', 'oci-running', 'oci-shape')) { Assert-Id "C03-$id-skip: SKIP names svc-verify and the session refresh" $r $id 'SKIP' @('svc-verify', 'oci session authenticate') }
    Assert 'C03-no-list: no instance list call when the session is absent' ((Count-Key @(Get-Calls $dir) $kOciList) -eq 0) (Format-Calls @(Get-Calls $dir))
    Assert-Id 'C03-render: PASS on -RenderDeleted (user confirmation; T105)' $r 'v1-render' 'PASS' @('portfolio-django-admin', 'my-db')
    Assert-Id 'C03-fly: SKIP without -FlyDeleted' $r 'v1-fly' 'SKIP' @('-FlyDeleted')
}

Test-Case 'C04' 'tools missing (gh · dig · curl · oci): agent items fail closed, oci SKIP, records still evaluated' {
    $dir = New-Fixture (New-Responses) -omit @('gh', 'dig', 'curl', 'oci')
    $r = Invoke-Harness $dir @() @('gh', 'dig', 'curl', 'oci')
    Assert-Run 'C04' $r $dir
    Assert 'C04-exit: exit 1' ($r.code -eq 1) (Format-Result $r)
    Assert-Id 'C04-v1-wf: FAIL gh missing' $r 'v1-wf' 'FAIL' @('gh CLI not on PATH')
    Assert-Id 'C04-v1-secrets: FAIL gh missing' $r 'v1-secrets' 'FAIL' @('gh CLI not on PATH')
    foreach ($id in @('dns-api', 'dns-mainapi', 'dns-admin', 'dns-traefik', 'dns-apex', 'dns-preview')) { Assert-Id "C04-${id}: FAIL dig forced but missing (no fallback to another resolver)" $r $id 'FAIL' @('dig') }
    Assert-Id 'C04-dns-origin: still PASS (static record)' $r 'dns-origin' 'PASS'
    Assert-Id 'C04-http-apex: FAIL curl missing' $r 'http-apex' 'FAIL' @('curl')
    Assert-Id 'C04-http-preview: FAIL curl missing' $r 'http-preview' 'FAIL' @('curl')
    foreach ($id in @('oci-instances', 'oci-running', 'oci-shape')) { Assert-Id "C04-$id-skip: SKIP oci CLI absent" $r $id 'SKIP' @('oci CLI not on PATH') }
}

Test-Case 'C05' 'operator run, everything as expected (+ -RenderDeleted -FlyDeleted): 23 PASS, Access tokens deleted, cert.pem kept' {
    $dir = New-Fixture (New-Responses -Operator)
    $r = Invoke-Harness $dir ((Get-OperatorArgs $dir) + @('-RenderDeleted', '-FlyDeleted'))
    Assert-Run 'C05' $r $dir
    Assert 'C05-exit: exit 0' ($r.code -eq 0) (Format-Result $r)
    Assert 'C05-summary: 23 passed, 0 failed, 0 skipped' (Test-Same (Get-Lines $r)[-1] '23 passed, 0 failed, 0 skipped') (Format-Result $r)
    # N1: ProxyCommand는 맨이름 cloudflared를 ssh가 따로 해석한다 — PASS 문구는 'PATH 첫 cloudflared · ssh도 같다고 가정'까지만 말한다
    Assert-Id 'C05-ssh-client: PASS pinned 2026.5.1, worded as the first cloudflared on PATH with the ssh resolution stated as an assumption' $r 'ssh-client' 'PASS' @('2026.5.1', 'first cloudflared on PATH', 'assumes ssh resolves') @('uses this client')
    Assert-Id 'C05-ssh-a-os: PASS Ubuntu 24.04' $r 'ssh-a-os' 'PASS' @('Ubuntu', '24.04')
    Assert-Id 'C05-ssh-a-keys: PASS one jt-ops line (fingerprint shown)' $r 'ssh-a-keys' 'PASS' @($jtFp, '1 line')
    Assert-Id 'C05-ssh-b-keys: PASS' $r 'ssh-b-keys' 'PASS' @($jtFp)
    Assert-Id 'C05-ssh-logout: PASS deleted 2 token files, no access client left' $r 'ssh-logout' 'PASS' @('deleted 2')
    Assert-Id 'C05-old-bv: PASS 0 unattached (TERMINATED ignored)' $r 'old-bv' 'PASS' @('0 boot volume')
    Assert-Id 'C05-render: PASS' $r 'v1-render' 'PASS'
    Assert-Id 'C05-fly: PASS' $r 'v1-fly' 'PASS' @('joshtech-api')
    $names = @(Get-TokenNames $dir)
    Assert 'C05-tokens: *-token files deleted, cert.pem (tunnel cert) kept' ($names.Count -eq 1 -and (Test-Same $names[0] 'cert.pem')) "left=[$($names -join ',')]"
    $calls = @(Get-Calls $dir)
    Assert 'C05-ssh-calls: exactly one ssh per node with the pinned ProxyCommand · jt-ops key · strict host key (exact key here; element boundaries in C05-argv)'((Count-Key $calls $kSshA) -eq 1 -and (Count-Key $calls $kSshB) -eq 1 -and (Count-Tool $calls 'ssh') -eq 2) (Format-Calls $calls)
    Assert 'C05-oci-operator: boot-volume and attachment lists via the operator profile (DEFAULT), once each' ((Count-Key $calls (K-Bv)) -eq 1 -and (Count-Key $calls (K-Att)) -eq 1) (Format-Calls $calls)
}

Test-Case 'C06' 'operator run, findings: unpinned client, 22.04, v1 key left, listener left, old boot volume' {
    $resp = New-Responses -Operator
    $resp[$kCf] = R-Raw "cloudflared version 2026.8.3 (built 2026-08-28-1200 UTC)`n"
    $resp[$kSshA] = Ssh-Out -release '22.04'
    $resp[$kSshB] = Ssh-Out -ak @($jtLine, $v1Line)
    $resp[(K-Bv)] = R-Json ([ordered]@{ data = @($goodBvs) + @(New-Bv $bvOld 'joshtech_cache (Boot Volume)' 'AVAILABLE' 47) })
    $dir = New-Fixture $resp -procs @("4242`tC:\t103\cloudflared.exe access tcp --hostname k8s.joshuatech.dev --url 127.0.0.1:6443")
    $r = Invoke-Harness $dir (Get-OperatorArgs $dir)
    Assert-Run 'C06' $r $dir
    Assert 'C06-exit: exit 1' ($r.code -eq 1) (Format-Result $r)
    Assert-Id 'C06-ssh-client: FAIL names installed and pinned versions' $r 'ssh-client' 'FAIL' @('2026.8.3', '2026.5.1')
    Assert-Id 'C06-ssh-a-os: FAIL 22.04' $r 'ssh-a-os' 'FAIL' @('22.04')
    Assert-Id 'C06-ssh-a-keys: PASS (independent of the OS)' $r 'ssh-a-keys' 'PASS'
    Assert-Id 'C06-ssh-b-os: PASS' $r 'ssh-b-os' 'PASS'
    Assert-Id 'C06-ssh-b-keys: FAIL other key listed by fingerprint' $r 'ssh-b-keys' 'FAIL' @('other', $v1Fp, '2 non-blank line')
    Assert-Id 'C06-ssh-logout: FAIL listener left (PID, subcommand; no command line)' $r 'ssh-logout' 'FAIL' @('4242', 'access tcp') @('127.0.0.1:6443')
    Assert-Id 'C06-old-bv: FAIL 1 unattached boot volume' $r 'old-bv' 'FAIL' @('not attached', 'joshtech_cache (Boot Volume)')
    Assert 'C06-tokens: tokens still deleted although the logout check failed' ((Get-TokenNames $dir).Count -eq 1) "left=[$((Get-TokenNames $dir) -join ',')]"
}

Test-Case 'C07' 'operator run without -JtOpsKeyPath: ssh items FAIL as a usage error, no ssh call' {
    $dir = New-Fixture (New-Responses -Operator)
    $r = Invoke-Harness $dir @('-Operator', '-CloudflaredTokenDir', (Join-Path $dir 'home\.cloudflared'))
    Assert-Run 'C07' $r $dir
    Assert 'C07-exit: exit 1' ($r.code -eq 1) (Format-Result $r)
    foreach ($id in @('ssh-a-os', 'ssh-a-keys', 'ssh-b-os', 'ssh-b-keys')) { Assert-Id "C07-${id}: FAIL names -JtOpsKeyPath" $r $id 'FAIL' @('-JtOpsKeyPath') }
    Assert-Id 'C07-ssh-client: still evaluated (PASS)' $r 'ssh-client' 'PASS'
    Assert-Id 'C07-ssh-logout: still ends the Access session' $r 'ssh-logout' 'PASS' @('deleted 2')
    Assert 'C07-no-ssh: no ssh call' ((Count-Tool @(Get-Calls $dir) 'ssh') -eq 0) (Format-Calls @(Get-Calls $dir))
}

Test-Case 'C08' 'record files broken: oci-* FAIL without calling oci, dns-origin FAIL, proxied checks unaffected' {
    $files = [ordered]@{ 'repo/infra/oci/import.tf' = (New-ImportTf @('node_a')); 'repo/infra/cloudflare/dns.tf' = (New-CfDnsTf @('auth', 'argo', 'vault', 'traefik')) }
    $dir = New-Fixture (New-Responses) $files
    $r = Invoke-Harness $dir
    Assert-Run 'C08' $r $dir
    Assert 'C08-exit: exit 1' ($r.code -eq 1) (Format-Result $r)
    foreach ($id in @('oci-instances', 'oci-running', 'oci-shape')) { Assert-Id "C08-${id}: FAIL record (not SKIP)" $r $id 'FAIL' @('node_b') }
    Assert 'C08-no-oci: no oci call when the record is unreadable' ((Count-Tool @(Get-Calls $dir) 'oci') -eq 0) (Format-Calls @(Get-Calls $dir))
    Assert-Id 'C08-dns-origin: FAIL admin not declared' $r 'dns-origin' 'FAIL' @('admin')
    Assert-Ids 'C08-dns-live: proxied checks still PASS' $r @('dns-admin', 'dns-traefik', 'dns-apex', 'dns-preview') 'PASS'
}

Test-Case 'C09' 'operator run, ssh to node A fails (exit 255) and the attachment list fails (exit 1): node A items · old-bv FAIL, node B still checked, logout still runs' {
    $resp = New-Responses -Operator
    $resp[$kSshA] = R-Err "Host key verification failed.`n" 255
    $resp[(K-Att)] = R-Err "ServiceError: status 500, InternalServerError (t103 synthetic)`n" 1
    $dir = New-Fixture $resp
    $r = Invoke-Harness $dir (Get-OperatorArgs $dir)
    Assert-Run 'C09' $r $dir
    Assert 'C09-exit: exit 1' ($r.code -eq 1) (Format-Result $r)
    Assert-Id 'C09-ssh-a-os: FAIL exit 255' $r 'ssh-a-os' 'FAIL' @('exit 255')
    Assert-Id 'C09-ssh-a-keys: FAIL exit 255' $r 'ssh-a-keys' 'FAIL' @('exit 255')
    Assert-Ids 'C09-node-b: PASS' $r @('ssh-b-os', 'ssh-b-keys') 'PASS'
    Assert-Id 'C09-ssh-logout: PASS' $r 'ssh-logout' 'PASS' @('deleted 2')
    Assert-Id 'C09-old-bv: FAIL on the attachment list exit 1 (a failed call is FAIL, not SKIP)' $r 'old-bv' 'FAIL' @('boot-volume-attachment list', 'exit 1')
}

Test-Case 'C10' 'tools present but the calls fail (gh exit 1 · svc-verify valid + instance list exit 1 · operator boot-volume list exit 1): FAIL, never SKIP' {
    $resp = New-Responses -Operator
    $resp[$kWfList] = R-Err "HTTP 502: Bad Gateway (t103 synthetic)`n" 1
    $resp[$kSecrets] = R-Err "HTTP 502: Bad Gateway (t103 synthetic)`n" 1
    $resp[$kOciList] = R-Err "ServiceError: status 500, InternalServerError (t103 synthetic)`n" 1
    $resp[(K-Bv)] = R-Err "ServiceError: status 500, InternalServerError (t103 synthetic)`n" 1
    $dir = New-Fixture $resp
    $r = Invoke-Harness $dir (Get-OperatorArgs $dir)
    Assert-Run 'C10' $r $dir
    Assert 'C10-exit: exit 1' ($r.code -eq 1) (Format-Result $r)
    Assert-Id 'C10-v1-wf: FAIL on the listing exit 1 (not SKIP)' $r 'v1-wf' 'FAIL' @('contents/.github/workflows', 'exit 1')
    Assert-Id 'C10-v1-secrets: FAIL on exit 1 (not SKIP)' $r 'v1-secrets' 'FAIL' @('actions/secrets', 'exit 1')
    foreach ($id in @('oci-instances', 'oci-running', 'oci-shape')) { Assert-Id "C10-${id}: FAIL when the session is valid but the instance list exits 1 (not SKIP)" $r $id 'FAIL' @('instance list', 'exit 1') }
    Assert-Id 'C10-old-bv: FAIL on the boot-volume list exit 1 (not SKIP)' $r 'old-bv' 'FAIL' @('boot-volume list', 'exit 1')
    $calls = @(Get-Calls $dir)
    Assert 'C10-calls: one listing · no workflow file fetched after it failed · validate + instance list once · bv list once, no attachment list after it failed' ((Count-Key $calls $kWfList) -eq 1 -and (Count-Tool $calls 'gh') -eq 2 -and (Count-Key $calls $kOciValidate) -eq 1 -and (Count-Key $calls $kOciList) -eq 1 -and (Count-Key $calls (K-Bv)) -eq 1 -and (Count-Key $calls (K-Att)) -eq 0) (Format-Calls $calls)
    Assert-Ids 'C10-unaffected: dns · http · ssh items still PASS' $r @('dns-api', 'dns-mainapi', 'dns-admin', 'dns-traefik', 'dns-origin', 'dns-apex', 'dns-preview', 'http-apex', 'http-preview', 'ssh-client', 'ssh-a-os', 'ssh-a-keys', 'ssh-b-os', 'ssh-b-keys', 'ssh-logout') 'PASS'
}

# ================================================================ 함수 케이스 ================================================================

Test-Case 'F01' 'Get-WorkflowEvents: the top-level on: key in every YAML form; anything unclear fails closed' {
    $m = Get-Mod; Require-Functions $m @('Get-WorkflowEvents')
    $wd = 'workflow_dispatch'
    $rows = @(
        @('scalar', "on: workflow_dispatch`n", @($wd)),
        @('flow seq', "on: [workflow_dispatch]`n", @($wd)),
        @('block map', "on:`n  workflow_dispatch:`njobs:`n  a: 1`n", @($wd)),
        @('block map with inputs and an apostrophe', "on:`n  workflow_dispatch:`n    inputs:`n      x:`n        description: 'it''s: #1'`n", @($wd)),
        @('double-quoted key + {}', "`"on`":`n  workflow_dispatch: {}`n", @($wd)),
        @('single-quoted key', "'on': workflow_dispatch`n", @($wd)),
        @('block seq indented', "on:`n  - workflow_dispatch`n", @($wd)),
        @('block seq at column 0', "on:`n- workflow_dispatch`njobs: {}`n", @($wd)),
        @('flow map', "on: { workflow_dispatch: {} }`n", @($wd)),
        @('trailing comment', "on: workflow_dispatch # manual only`n", @($wd)),
        @('flow seq push + dispatch', "on: [push, workflow_dispatch]`n", @('push', $wd)),
        @('block map push + dispatch', "on:`n  push:`n    branches: [main]`n  workflow_dispatch:`n", @('push', $wd)),
        @('commented-out push', "on:`n  workflow_dispatch:`n  # push:`n  #   branches: [main]`n", @($wd)),
        @('push only', "on: push`n", @('push')),
        @('no on key', "name: x`njobs: {}`n", 'ERR'),
        @('two on keys', "on: workflow_dispatch`non: push`n", 'ERR'),
        @('on with no value', "on:`njobs: {}`n", 'ERR'),
        @('anchor', "on: &t workflow_dispatch`n", 'ERR'),
        @('alias', "on: *t`n", 'ERR'),
        @('unclosed flow seq', "on: [workflow_dispatch`n", 'ERR'),
        @('tab indentation', "on:`n`tworkflow_dispatch:`n", 'ERR'),
        @('mixed seq and map', "on:`n  - push`n  workflow_dispatch:`n", 'ERR'),
        @('duplicate event key', "on:`n  workflow_dispatch:`n  workflow_dispatch:`n", 'ERR'),
        @('leading document marker', "---`non: workflow_dispatch`n", @($wd)),
        @('second document', "on: workflow_dispatch`n---`non: push`n", 'ERR'),
        @('dedent below the first child', "on:`n    workflow_dispatch:`n  push:`n", 'ERR'),
        @('nested flow map', "on: {workflow_dispatch: {inputs: {a: {type: string}}}, push: {branches: [main]}}`n", @($wd, 'push')),
        @('block scalar', "on: |`n  push`n", 'ERR'),
        @('space before colon', "name: x`non :`n  workflow_dispatch:`n", @($wd)),
        @('merge key', "on:`n  <<: *base`n", 'ERR'),
        @('CRLF', "on:`r`n  workflow_dispatch:`r`njobs: {}`r`n", @($wd)),
        @('BOM', (([string][char]0xFEFF) + "on: workflow_dispatch`n"), @($wd)),
        @('case-variant event', "on: Workflow_Dispatch`n", @('Workflow_Dispatch')),
        @('complex key', "on:`n  ? workflow_dispatch`n", 'ERR'),
        @('nested on is not the trigger', "jobs:`n  on: push`non: workflow_dispatch`n", @($wd)),
        @('quoted scalar', "on: 'workflow_dispatch'`n", @($wd)),
        @('quoted flow item', "on: [ `"workflow_dispatch`" ]`n", @($wd)),
        @('schedule list under a key', "on:`n  workflow_dispatch:`n    inputs: {}`n  schedule:`n    - cron: '0 0 * * *'`n", @($wd, 'schedule')),
        @('nested content under a seq item', "on:`n  - push`n    branches: [main]`n", 'ERR'),
        @('empty flow seq', "on: []`n", 'ERR'),
        @('null value', "on: null`n", 'ERR'),
        @('flow document', "{on: push}`n", 'ERR'),
        @('top-level non-key line', "on: workflow_dispatch`njust text`n", 'ERR')
    )
    foreach ($row in $rows) {
        $res = & $m { param($t) Get-WorkflowEvents $t } $row[1]
        if ($row[2] -is [string] -and (Test-Same $row[2] 'ERR')) {
            Assert "F01-$($row[0]): unparseable -> ok=false with a reason" ($null -ne $res -and -not $res.ok -and -not [string]::IsNullOrWhiteSpace([string]$res.error)) "ok=$($res.ok) events=[$(Fmt $res.events)] error=[$($res.error)]"
        } else {
            $want = (@($row[2]) -join ',')
            Assert "F01-$($row[0]): events = [$want]" ($null -ne $res -and $res.ok -and (Test-Same ((@($res.events) -join ',')) $want)) "ok=$($res.ok) events=[$(Fmt $res.events)] error=[$($res.error)]"
        }
    }
}

Test-Case 'F02' 'Get-WorkflowsVerdict · Select-WorkflowFiles · ConvertFrom-GhFileContent · Get-SecretsVerdict' {
    $m = Get-Mod; Require-Functions $m @('Get-WorkflowsVerdict', 'Select-WorkflowFiles', 'ConvertFrom-GhFileContent', 'Get-SecretsVerdict')
    $sel = & $m { param($l) Select-WorkflowFiles $l } ((Json $wfListing) | ConvertFrom-Json -NoEnumerate)
    Assert 'F02-select: .yml/.yaml files only; README.md and the directory ignored' ($null -eq $sel.error -and (Test-Same ((@($sel.files | ForEach-Object { $_.name })) -join ',') 'deploy-api.yml,deploy-web.yaml') -and (Has-Text ((@($sel.ignored)) -join ',') 'README.md')) "files=[$(Fmt @($sel.files | ForEach-Object { $_.name }))] ignored=[$(Fmt $sel.ignored)] error=[$($sel.error)]"
    $selObj = & $m { param($l) Select-WorkflowFiles $l } ('{"message":"Not Found"}' | ConvertFrom-Json -NoEnumerate)
    Assert 'F02-select-not-array: a non-array listing is an error' (-not [string]::IsNullOrEmpty([string]$selObj.error)) "error=[$($selObj.error)]"
    $dec = & $m { param($o) ConvertFrom-GhFileContent $o } ((Json (New-GhFile 'a.yml' $wfApiGood)) | ConvertFrom-Json)
    Assert 'F02-decode: base64 with GitHub line breaks decodes to the text' ($null -eq $dec.error -and (Test-Same $dec.text $wfApiGood)) "error=[$($dec.error)]"
    $decBad = & $m { param($o) ConvertFrom-GhFileContent $o } ('{"encoding":"none","content":""}' | ConvertFrom-Json)
    Assert 'F02-decode-none: encoding none (file > 1 MB) is an error' (-not [string]::IsNullOrEmpty([string]$decBad.error)) "error=[$($decBad.error)]"
    $ok = @(& $m { param($e) Get-WorkflowsVerdict $e } @(@{ name = 'a.yml'; text = $wfApiGood; error = $null }, @{ name = 'b.yaml'; text = $wfWebGood; error = $null }))
    Assert 'F02-verdict-pass' ((Test-Same $ok[0] 'PASS') -and (Has-Text $ok[1] '2 workflow file(s)')) "v=[$($ok -join ' | ')]"
    $bad = @(& $m { param($e) Get-WorkflowsVerdict $e } @(@{ name = 'a.yml'; text = $wfApiRed; error = $null }, @{ name = 'b.yaml'; text = "on: [`n"; error = $null }, @{ name = 'c.yml'; text = $null; error = 'gh api failed (exit 1)' }))
    Assert 'F02-verdict-fail: every offender on one line' ((Test-Same $bad[0] 'FAIL') -and (Has-Text $bad[1] 'a.yml') -and (Has-Text $bad[1] 'push') -and (Has-Text $bad[1] 'b.yaml') -and (Has-Text $bad[1] 'unparseable') -and (Has-Text $bad[1] 'c.yml')) "v=[$($bad -join ' | ')]"
    $none = @(& $m { param($e) Get-WorkflowsVerdict $e } @())
    Assert 'F02-verdict-empty: no workflow file is FAIL (an empty listing is not evidence)' (Test-Same $none[0] 'FAIL') "v=[$($none -join ' | ')]"
    $s0 = @(& $m { param($o) Get-SecretsVerdict $o } ('{"total_count":0,"secrets":[]}' | ConvertFrom-Json))
    $s2 = @(& $m { param($o) Get-SecretsVerdict $o } ('{"total_count":1,"secrets":[{"name":"X"}]}' | ConvertFrom-Json))
    $sx = @(& $m { param($o) Get-SecretsVerdict $o } ('{"secrets":[]}' | ConvertFrom-Json))
    $sm = @(& $m { param($o) Get-SecretsVerdict $o } ('{"total_count":0,"secrets":[{"name":"X"}]}' | ConvertFrom-Json))
    Assert 'F02-secrets: 0 PASS · 1 FAIL · missing total_count FAIL · count/list disagreement FAIL' ((Test-Same $s0[0] 'PASS') -and (Test-Same $s2[0] 'FAIL') -and (Test-Same $sx[0] 'FAIL') -and (Test-Same $sm[0] 'FAIL')) "0=[$($s0 -join '|')] 1=[$($s2 -join '|')] x=[$($sx -join '|')] m=[$($sm -join '|')]"
}

Test-Case 'F03' 'Read-OciRecord: two recorded instances from import.tf, compartment, AD · display name · shape from instances.tf' {
    $m = Get-Mod; Require-Functions $m @('Read-OciRecord')
    $mk = {
        param([string]$imp, [string]$prov, [string]$inst)
        $d = Join-Path ([IO.Path]::GetTempPath()) ('cutovertest-rec-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $d | Out-Null
        # [string] 매개변수는 $null을 ''로 바꾼다 — 빈 값 = 그 파일을 쓰지 않는다
        if (-not [string]::IsNullOrEmpty($imp)) { [IO.File]::WriteAllText((Join-Path $d 'import.tf'), $imp, $utf8) }
        if (-not [string]::IsNullOrEmpty($prov)) { [IO.File]::WriteAllText((Join-Path $d 'providers.tf'), $prov, $utf8) }
        if (-not [string]::IsNullOrEmpty($inst)) { [IO.File]::WriteAllText((Join-Path $d 'instances.tf'), $inst, $utf8) }
        try { return (& $m { param($p) Read-OciRecord $p } $d) }
        finally { Remove-Item -LiteralPath $d -Recurse -Force -ErrorAction SilentlyContinue }
    }
    $good = & $mk (New-ImportTf) (New-ProvidersTf) (New-InstancesTf)
    $na = if ($good.ok) { $good.nodes['node_a'] } else { $null }
    $nb = if ($good.ok) { $good.nodes['node_b'] } else { $null }
    Assert 'F03-good: ok, compartment, both nodes with id · ad · name · shape · ocpus · memory (4-space display_name in a sub-block ignored)' ($good.ok -and (Test-Same $good.compartment $syn.comp) -and (Test-Same $na.id $syn.nodeA) -and (Test-Same $nb.id $syn.nodeB) -and
        (Test-Same $na.ad $syn.ad) -and (Test-Same $na.displayName $syn.nameA) -and (Test-Same $na.shape $syn.shape) -and ([double]$na.ocpus -eq 2) -and ([double]$na.memory -eq 13)) "ok=$($good.ok) error=[$($good.error)] comp=[$($good.compartment)] a=[$($na.id)|$($na.ad)|$($na.displayName)|$($na.shape)|$($na.ocpus)|$($na.memory)]"
    $bad = @(
        @('missing node_b import', (New-ImportTf @('node_a')), (New-ProvidersTf), (New-InstancesTf), 'node_b'),
        @('extra instance import', (New-ImportTf @('node_a', 'node_b', 'node_c')), (New-ProvidersTf), (New-InstancesTf), 'node_c'),
        @('duplicate node_a import', (New-ImportTf @('node_a', 'node_a', 'node_b')), (New-ProvidersTf), (New-InstancesTf), 'node_a'),
        @('no compartment variable', (New-ImportTf), (New-ProvidersTf $null), (New-InstancesTf), 'compartment_ocid'),
        @('compartment not an OCID', (New-ImportTf), (New-ProvidersTf 'not-an-ocid'), (New-InstancesTf), 'compartment_ocid'),
        @('no shape_config', (New-ImportTf), (New-ProvidersTf), (New-InstancesTf (New-InstanceBlock 'node_a' $syn.nameA -NoShapeConfig)), 'node_a'),
        @('duplicate top-level display_name', (New-ImportTf), (New-ProvidersTf), (New-InstancesTf $null (New-InstanceBlock 'node_b' $syn.nameB -DupDisplayName)), 'node_b'),
        @('instances.tf missing', (New-ImportTf), (New-ProvidersTf), $null, 'instances.tf'),
        @('import.tf missing', $null, (New-ProvidersTf), (New-InstancesTf), 'import.tf')
    )
    foreach ($b in $bad) {
        $res = & $mk $b[1] $b[2] $b[3]
        Assert "F03-$($b[0]): ok=false, reason names [$($b[4])]" ((-not $res.ok) -and (Has-Text ([string]$res.error) $b[4])) "ok=$($res.ok) error=[$($res.error)]"
    }
}

Test-Case 'F04' 'Read-CloudflareRecord + Get-OriginVerdict: node A IP from variables.tf, admin · traefik declared proxied A -> var.node_a_reserved_ip' {
    $m = Get-Mod; Require-Functions $m @('Read-CloudflareRecord', 'Get-OriginVerdict')
    $mk = {
        param([string]$vars, [string]$dns)
        $d = Join-Path ([IO.Path]::GetTempPath()) ('cutovertest-cf-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $d | Out-Null
        if (-not [string]::IsNullOrEmpty($vars)) { [IO.File]::WriteAllText((Join-Path $d 'variables.tf'), $vars, $utf8) }
        if (-not [string]::IsNullOrEmpty($dns)) { [IO.File]::WriteAllText((Join-Path $d 'dns.tf'), $dns, $utf8) }
        try {
            $rec = & $m { param($p) Read-CloudflareRecord $p } $d
            $v = @(& $m { param($c) Get-OriginVerdict $c @('admin', 'traefik') } $rec)
            return @{ rec = $rec; v = $v }
        } finally { Remove-Item -LiteralPath $d -Recurse -Force -ErrorAction SilentlyContinue }
    }
    $g = & $mk (New-CfVariablesTf) (New-CfDnsTf)
    Assert 'F04-good: node A IP read, origin PASS' ((Test-Same $g.rec.nodeAIp $syn.nodeAIp) -and (Test-Same $g.v[0] 'PASS')) "ip=[$($g.rec.nodeAIp)] ipErr=[$($g.rec.nodeAIpError)] v=[$($g.v -join ' | ')]"
    $rows = @(
        @('admin missing', (New-CfVariablesTf), (New-CfDnsTf @('auth', 'traefik')), 'admin'),
        @('proxied false', (New-CfVariablesTf), (New-CfDnsTf -proxied 'false'), 'proxied'),
        @('literal content', (New-CfVariablesTf), (New-CfDnsTf -content '"192.0.2.99"'), 'node_a_reserved_ip'),
        @('dns.tf missing', (New-CfVariablesTf), $null, 'dns.tf')
    )
    foreach ($row in $rows) {
        $x = & $mk $row[1] $row[2]
        Assert "F04-$($row[0]): origin FAIL names [$($row[3])]" ((Test-Same $x.v[0] 'FAIL') -and (Has-Text $x.v[1] $row[3])) "v=[$($x.v -join ' | ')]"
    }
    $badIp = & $mk (New-CfVariablesTf '192.0.2.300') (New-CfDnsTf)
    Assert 'F04-bad-ip: node A IP that is not an IPv4 address -> nodeAIp null + error' ($null -eq $badIp.rec.nodeAIp -and -not [string]::IsNullOrEmpty([string]$badIp.rec.nodeAIpError)) "ip=[$($badIp.rec.nodeAIp)] err=[$($badIp.rec.nodeAIpError)]"
}

Test-Case 'F05' 'Test-CloudflareIpv4 + the constant equals the Cloudflare IPv4 list of infra/bootstrap/traefik-config.yaml' {
    $m = Get-Mod; Require-Functions $m @('Test-CloudflareIpv4')
    $rows = @(@('104.16.0.1', $true), @('104.23.255.255', $true), @('104.24.0.1', $true), @('172.64.0.1', $true), @('172.71.255.255', $true), @('198.41.128.1', $true),
        @('131.0.72.255', $true), @('131.0.76.0', $false), @('8.8.8.8', $false), @('192.0.2.10', $false), @('198.51.100.7', $false), @('2606:4700::1', $false), @('not-an-ip', $false), @('', $false))
    $bad = @()
    foreach ($row in $rows) { $got = [bool](& $m { param($ip) Test-CloudflareIpv4 $ip } $row[0]); if ($got -ne $row[1]) { $bad += "$($row[0])=$got" } }
    Assert 'F05-table: range membership' ($bad.Count -eq 0) "wrong: $($bad -join ', ')"
    $repoList = @([regex]::Matches([IO.File]::ReadAllText((Join-Path $repo 'infra/bootstrap/traefik-config.yaml')), '(?m)^\s*-\s*(\d+\.\d+\.\d+\.\d+/\d+)\s*$') | ForEach-Object { $_.Groups[1].Value } | Sort-Object)
    $const = @((& $m { $CloudflareIpv4 }) | Sort-Object)
    Assert 'F05-constant: $CloudflareIpv4 = the 15 IPv4 CIDRs of infra/bootstrap/traefik-config.yaml (same source list)' ($repoList.Count -eq 15 -and (Test-Same ($const -join ',') ($repoList -join ','))) "const=[$($const -join ',')] repo=[$($repoList -join ',')]"
}

Test-Case 'F06' 'DNS: ConvertFrom-DigOutput · ConvertFrom-DnsClientResult · Select-Resolver · Invoke-DnsClientLookup (shadowed Resolve-DnsName)' {
    $m = Get-Mod; Require-Functions $m @('ConvertFrom-DigOutput', 'ConvertFrom-DnsClientResult', 'Select-Resolver', 'Invoke-DnsClientLookup')
    $dig = {
        param($o)
        return (& $m { param($t, $c) ConvertFrom-DigOutput $t $c } $o.out $o.code)
    }
    $a = & $dig (DigA 'admin.joshuatech.dev' @($cfIp1, $cfIp2))
    Assert 'F06-dig-a: NOERROR + 2 A' ($a.ok -and (Test-Same $a.status 'NOERROR') -and @($a.records).Count -eq 2 -and (Test-Same (@($a.records | ForEach-Object { "$($_.type)=$($_.data)" }) -join ',') "A=$cfIp1,A=$cfIp2")) "ok=$($a.ok) status=$($a.status) recs=[$(@($a.records | ForEach-Object { "$($_.type)=$($_.data)" }) -join ',')] err=[$($a.error)]"
    $nx = & $dig (Dig-Out 'NXDOMAIN')
    Assert 'F06-dig-nx: NXDOMAIN ok, 0 records' ($nx.ok -and (Test-Same $nx.status 'NXDOMAIN') -and @($nx.records).Count -eq 0) "ok=$($nx.ok) status=$($nx.status)"
    $cn = & $dig (Dig-Out 'NOERROR' @(@('joshuatech.dev', 'CNAME', 'x.pages.dev.'), @('x.pages.dev', 'A', $cfIp2)))
    Assert 'F06-dig-cname: CNAME + A kept as records' ($cn.ok -and (Test-Same (@($cn.records | ForEach-Object { $_.type }) -join ',') 'CNAME,A')) "recs=[$(@($cn.records | ForEach-Object { $_.type }) -join ',')]"
    $sf = & $dig (Dig-Out 'SERVFAIL')
    Assert 'F06-dig-servfail: not ok (an empty SERVFAIL is not an empty answer)' (-not $sf.ok) "ok=$($sf.ok)"
    $to = & $dig (R-Raw ";; communications error to 10.0.0.53#53: timed out`n;; no servers could be reached`n" 9)
    Assert 'F06-dig-timeout: exit 9 not ok' (-not $to.ok) "ok=$($to.ok)"
    $nh = & $dig (R-Raw "admin.joshuatech.dev.`t300`tIN`tA`t$cfIp1`n")
    Assert 'F06-dig-noheader: no HEADER status line -> not ok' (-not $nh.ok) "ok=$($nh.ok)"
    $junk = & $dig (R-Raw ";; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 1`ngarbage line`n")
    Assert 'F06-dig-junk: unparseable answer line -> not ok' (-not $junk.ok) "ok=$($junk.ok)"
    # Resolve-DnsName 정규화(합성 레코드 · 오류 기록)
    $recs = @([pscustomobject]@{ Name = 'admin.joshuatech.dev'; Type = 'A'; Section = 'Answer'; IPAddress = $cfIp1 }, [pscustomobject]@{ Name = 'joshuatech.dev'; Type = 'SOA'; Section = 'Authority'; IPAddress = $null })
    $d1 = & $m { param($r) ConvertFrom-DnsClientResult $r $null } $recs
    Assert 'F06-dnsclient-answer: Answer A kept, Authority SOA dropped' ($d1.ok -and (Test-Same $d1.status 'NOERROR') -and @($d1.records).Count -eq 1 -and (Test-Same $d1.records[0].data $cfIp1)) "ok=$($d1.ok) n=$(@($d1.records).Count)"
    $d2 = & $m { param($r) ConvertFrom-DnsClientResult $r $null } @([pscustomobject]@{ Name = 'joshuatech.dev'; Type = 'SOA'; Section = 'Authority' })
    Assert 'F06-dnsclient-nodata: only SOA in Authority -> NOERROR, 0 records' ($d2.ok -and @($d2.records).Count -eq 0) "ok=$($d2.ok)"
    # 섀도 Resolve-DnsName — 모듈 안에서만 보인다(실제 DNS 없음). 인자 기록 + 이름별 행동
    & $m {
        $script:dnsCalls = [Collections.Generic.List[string]]::new()
        function script:Resolve-DnsName {
            [CmdletBinding()]
            param([string]$Name, [string]$Type, [switch]$DnsOnly, [switch]$NoHostsFile)
            $script:dnsCalls.Add("$Name|$Type|$($DnsOnly.IsPresent)|$($NoHostsFile.IsPresent)")
            switch ($Name) {
                'api.joshuatech.dev' { Write-Error -Message "${Name} : DNS name does not exist" -ErrorId 'DNS_ERROR_RCODE_NAME_ERROR,Microsoft.DnsClient.Commands.ResolveDnsName' -Category ResourceUnavailable }
                'broken.joshuatech.dev' { Write-Error -Message "${Name} : DNS server failure" -ErrorId 'DNS_ERROR_RCODE_SERVER_FAILURE,Microsoft.DnsClient.Commands.ResolveDnsName' -Category OperationTimeout }
                default { [pscustomobject]@{ Name = $Name; Type = 'A'; Section = 'Answer'; IPAddress = '104.16.0.9' } }
            }
        }
    }
    $l1 = & $m { Invoke-DnsClientLookup 'api.joshuatech.dev' 'A' }
    $l2 = & $m { Invoke-DnsClientLookup 'broken.joshuatech.dev' 'A' }
    $l3 = & $m { Invoke-DnsClientLookup 'admin.joshuatech.dev' 'A' }
    $calls = @(& $m { $script:dnsCalls })
    Assert 'F06-lookup-nx: NAME_ERROR -> NXDOMAIN ok' ($l1.ok -and (Test-Same $l1.status 'NXDOMAIN')) "ok=$($l1.ok) status=$($l1.status) err=[$($l1.error)]"
    Assert 'F06-lookup-servfail: other DNS error -> not ok' (-not $l2.ok -and (Has-Text ([string]$l2.error) 'SERVER_FAILURE')) "ok=$($l2.ok) err=[$($l2.error)]"
    Assert 'F06-lookup-answer: record converted' ($l3.ok -and @($l3.records).Count -eq 1 -and (Test-Same $l3.records[0].data '104.16.0.9')) "ok=$($l3.ok)"
    Assert 'F06-lookup-args: -Type passed, -DnsOnly and -NoHostsFile set (no LLMNR/NetBIOS, no hosts file)' ($calls.Count -eq 3 -and (Test-Same $calls[0] 'api.joshuatech.dev|A|True|True')) "calls=[$($calls -join ' ; ')]"
    $sel = @(
        @('', $true, $true, 'dig', $false), @('', $false, $true, 'Resolve-DnsName', $false), @('', $false, $false, '', $true),
        @('dig', $false, $true, '', $true), @('dig', $true, $false, 'dig', $false), @('Resolve-DnsName', $true, $true, 'Resolve-DnsName', $false),
        @('Resolve-DnsName', $true, $false, '', $true), @('nslookup', $true, $true, '', $true)
    )
    $bad = @()
    foreach ($s in $sel) {
        $x = & $m { param($o, $d, $c) Select-Resolver $o $d $c } $s[0] $s[1] $s[2]
        $isErr = -not [string]::IsNullOrEmpty([string]$x.error)
        if ($isErr -ne $s[4] -or (-not $s[4] -and -not (Test-Same ([string]$x.name) $s[3]))) { $bad += "[$($s[0])|dig=$($s[1])|dnsclient=$($s[2])] -> name=$($x.name) error=$($x.error)" }
    }
    Assert 'F06-select: dig first, Resolve-DnsName second, override honoured, no silent fallback, unknown override is an error' ($bad.Count -eq 0) ($bad -join ' ; ')
}

Test-Case 'F07' 'Get-EmptyVerdict · Get-ProxiedVerdict' {
    $m = Get-Mod; Require-Functions $m @('Get-EmptyVerdict', 'Get-ProxiedVerdict')
    $res = { param([string]$status, [object[]]$recs = @(), [bool]$ok = $true) return @{ ok = $ok; status = $status; records = @($recs | ForEach-Object { @{ type = $_[0]; data = $_[1] } }); error = $(if ($ok) { $null } else { 'lookup failed (synthetic)' }) } }
    $ev = { param($a, $aaaa) return @(& $m { param($x, $y) Get-EmptyVerdict 'api.joshuatech.dev' $x $y } $a $aaaa) }
    $rows = @(
        @('nx/nx', (& $res 'NXDOMAIN'), (& $res 'NXDOMAIN'), 'PASS'),
        @('noerror-empty/nx', (& $res 'NOERROR'), (& $res 'NXDOMAIN'), 'PASS'),
        @('A present', (& $res 'NOERROR' @(, @('A', $nonCfIp))), (& $res 'NXDOMAIN'), 'FAIL'),
        @('AAAA present', (& $res 'NXDOMAIN'), (& $res 'NOERROR' @(, @('AAAA', '2001:db8::1'))), 'FAIL'),
        @('lookup failed', (& $res 'SERVFAIL' @() $false), (& $res 'NXDOMAIN'), 'FAIL')
    )
    foreach ($row in $rows) { $v = & $ev $row[1] $row[2]; Assert "F07-empty-$($row[0]): $($row[3])" (Test-Same $v[0] $row[3]) "v=[$($v -join ' | ')]" }
    $pv = { param($a) return @(& $m { param($x, $ip) Get-ProxiedVerdict 'admin.joshuatech.dev' $x $ip } $a $syn.nodeAIp) }
    $prow = @(
        @('all Cloudflare', (& $res 'NOERROR' @(@('A', $cfIp1), @('A', $cfIp3))), 'PASS', ''),
        @('node A direct', (& $res 'NOERROR' @(, @('A', $syn.nodeAIp))), 'FAIL', 'node A'),
        @('one outside', (& $res 'NOERROR' @(@('A', $cfIp1), @('A', $nonCfIp))), 'FAIL', 'outside'),
        @('CNAME in answer', (& $res 'NOERROR' @(@('CNAME', 'x.pages.dev.'), @('A', $cfIp1))), 'FAIL', 'CNAME'),
        @('no A', (& $res 'NOERROR'), 'FAIL', 'no A'),
        @('NXDOMAIN', (& $res 'NXDOMAIN'), 'FAIL', 'NXDOMAIN'),
        @('lookup failed', (& $res 'SERVFAIL' @() $false), 'FAIL', 'lookup failed')
    )
    foreach ($row in $prow) {
        $v = & $pv $row[1]
        Assert "F07-proxied-$($row[0]): $($row[2])" ((Test-Same $v[0] $row[2]) -and (Has-Text $v[1] $row[3]) -and -not (Has-Text $v[1] $syn.nodeAIp) -and -not (Has-Text $v[1] $nonCfIp)) "v=[$($v -join ' | ')]"
    }
}

Test-Case 'F08' 'HTTP: ConvertFrom-HttpHead · Get-ApexVerdict · Get-PreviewVerdict' {
    $m = Get-Mod; Require-Functions $m @('ConvertFrom-HttpHead', 'Get-ApexVerdict', 'Get-PreviewVerdict')
    $h = & $m { param($t) ConvertFrom-HttpHead $t } $apexGood.out
    Assert 'F08-head: status + lower-cased header names' ((Test-Same ([string]$h.status) '200') -and (Test-Same ([string]$h.headers['x-request-id']) $reqId) -and (Test-Same ([string]$h.headers['cf-ray']) '8d00000000000103-ICN')) "status=$($h.status) keys=[$((@($h.headers.Keys)) -join ',')]"
    $av = { param($c) return @(& $m { param($x) Get-ApexVerdict $x } $c) }
    $mkApex = { param([string]$st, [System.Collections.IDictionary]$hd) return (Curl-Out $st $hd '{}') }
    $rows = @(
        @('200 good', $apexGood, 'PASS', '200'),
        @('503 from the BFF', (& $mkApex '503' ([ordered]@{ 'X-Request-Id' = $reqId; 'CF-Ray' = '8d00000000000107-ICN' })), 'PASS', '503'),
        @('no x-request-id', (& $mkApex '200' ([ordered]@{ 'cf-ray' = '8d00000000000108-ICN' })), 'FAIL', 'no x-request-id'),
        @('x-request-id not a UUID', (& $mkApex '200' ([ordered]@{ 'x-request-id' = 'abc'; 'cf-ray' = '8d00000000000109-ICN' })), 'FAIL', 'not a UUID'),
        @('no cf-ray', (& $mkApex '200' ([ordered]@{ 'x-request-id' = $reqId })), 'FAIL', 'cf-ray'),
        @('522', (& $mkApex '522' ([ordered]@{ 'cf-ray' = '8d00000000000110-ICN' })), 'FAIL', '522'),
        @('curl exit 28', (R-Raw '' 28 'curl: (28) Operation timed out'), 'FAIL', 'exit 28')
    )
    foreach ($row in $rows) { $v = & $av $row[1]; Assert "F08-apex-$($row[0]): $($row[2])" ((Test-Same $v[0] $row[2]) -and (Has-Text $v[1] $row[3])) "v=[$($v -join ' | ')]" }
    $pv = { param($c) return @(& $m { param($x) Get-PreviewVerdict $x } $c) }
    $mkPrev = { param([string]$st, [System.Collections.IDictionary]$hd) return (Curl-Out $st $hd '') }
    $prow = @(
        @('302 Access', $previewGood, 'PASS', 'joshua-tech.cloudflareaccess.com'),
        @('200', (& $mkPrev '200' ([ordered]@{ 'cf-ray' = '8d00000000000111-ICN' })), 'FAIL', '200'),
        @('302 elsewhere', (& $mkPrev '302' ([ordered]@{ location = 'https://evil.example/cdn-cgi/access/login/x'; 'cf-ray' = '8d00000000000112-ICN' })), 'FAIL', 'Location'),
        @('302 lookalike host', (& $mkPrev '302' ([ordered]@{ location = 'https://joshua-tech.cloudflareaccess.com.example/cdn-cgi/access/login/x'; 'cf-ray' = '8d00000000000113-ICN' })), 'FAIL', 'Location'),
        @('302 without cf-ray', (& $mkPrev '302' ([ordered]@{ location = 'https://joshua-tech.cloudflareaccess.com/cdn-cgi/access/login/preview.joshuatech.dev' })), 'FAIL', 'cf-ray'),
        @('curl exit 6', (R-Raw '' 6 'curl: (6) Could not resolve host'), 'FAIL', 'exit 6')
    )
    foreach ($row in $prow) { $v = & $pv $row[1]; Assert "F08-preview-$($row[0]): $($row[2])" ((Test-Same $v[0] $row[2]) -and (Has-Text $v[1] $row[3])) "v=[$($v -join ' | ')]" }
    $pass = & $pv $previewGood
    Assert 'F08-preview-no-query: the Location query (kid/meta) is not printed' (-not (Has-Text $pass[1] 'kid=')) "v=[$($pass -join ' | ')]"
}

Test-Case 'F09' 'SSH: Get-SshKeyInfo · Get-AuthorizedKeysVerdict · ConvertFrom-SshSections · ConvertFrom-CloudflaredVersion' {
    $m = Get-Mod; Require-Functions $m @('Get-SshKeyInfo', 'Get-AuthorizedKeysVerdict', 'ConvertFrom-SshSections', 'ConvertFrom-CloudflaredVersion')
    $ki = & $m { param($l) Get-SshKeyInfo $l } $jtLine
    Assert 'F09-key: ed25519 parsed with the ssh-keygen style fingerprint' ($ki.ok -and (Test-Same $ki.type 'ssh-ed25519') -and (Test-Same $ki.fingerprint $jtFp)) "ok=$($ki.ok) type=$($ki.type) fp=$($ki.fingerprint) err=[$($ki.error)]"
    $ks = & $m { param($l) Get-SshKeyInfo $l } $skLine
    Assert 'F09-key-sk: sk-ssh-ed25519 parsed' ($ks.ok -and (Test-Same $ks.type 'sk-ssh-ed25519@openssh.com')) "ok=$($ks.ok) err=[$($ks.error)]"
    $kopt = & $m { param($l) Get-SshKeyInfo $l } ('no-port-forwarding,from="192.0.2.0/24" ' + $jtLine)
    Assert 'F09-key-options: options prefix tolerated' ($kopt.ok -and (Test-Same $kopt.fingerprint $jtFp)) "ok=$($kopt.ok) err=[$($kopt.error)]"
    $mismatch = 'ssh-ed25519 ' + [Convert]::ToBase64String($v1Blob)
    $kmm = & $m { param($l) Get-SshKeyInfo $l } $mismatch
    Assert 'F09-key-mismatch: declared type differs from the blob type -> not ok' (-not $kmm.ok) "ok=$($kmm.ok)"
    $kb64 = & $m { param($l) Get-SshKeyInfo $l } 'ssh-ed25519 !!!notbase64!!!'
    Assert 'F09-key-badb64: not ok' (-not $kb64.ok) "ok=$($kb64.ok)"
    $jt = $ki
    $akv = { param([string[]]$lines) return @(& $m { param($l, $j) Get-AuthorizedKeysVerdict $l $j } $lines $jt) }
    $rows = @(
        @('only jt-ops', @($jtLine), 'PASS', $jtFp),
        @('only jt-ops with CR and blank lines', @('', "$jtLine`r", '  '), 'PASS', '1 line'),
        @('jt-ops with options', @("no-agent-forwarding $jtLine"), 'PASS', $jtFp),
        @('jt-ops + v1', @($jtLine, $v1Line), 'FAIL', $v1Fp),
        @('v1 only', @($v1Line), 'FAIL', 'jt-ops x0'),
        @('jt-ops twice', @($jtLine, $jtLine), 'FAIL', '2 non-blank line'),
        @('comment line', @('# old key removed', $jtLine), 'FAIL', 'unparseable'),
        @('other ed25519', @($otherEdLine), 'FAIL', 'other'),
        @('empty file', @(), 'FAIL', '0 non-blank line')
    )
    foreach ($row in $rows) {
        $v = & $akv $row[1]
        Assert "F09-ak-$($row[0]): $($row[2])" ((Test-Same $v[0] $row[2]) -and (Has-Text $v[1] $row[3]) -and -not (Has-Text $v[1] $jtB64)) "v=[$($v -join ' | ')]"
    }
    $sec = & $m { param($t) ConvertFrom-SshSections $t } (Ssh-Out -ak @($jtLine, $v1Line)).out
    Assert 'F09-sections: user · os · release · 2 key lines, complete' ($sec.complete -and (Test-Same $sec.user 'ubuntu') -and (Test-Same $sec.osId 'Ubuntu') -and (Test-Same $sec.osRelease '24.04') -and @($sec.ak).Count -eq 2) "complete=$($sec.complete) user=$($sec.user) os=$($sec.osId) rel=$($sec.osRelease) ak=$(@($sec.ak).Count)"
    $inc = & $m { param($t) ConvertFrom-SshSections $t } (Ssh-Out -NoEnd).out
    Assert 'F09-sections-incomplete: no ==end== marker -> complete=false' (-not $inc.complete) "complete=$($inc.complete)"
    $vrows = @(@("cloudflared version 2026.5.1 (built 2026-05-12-0900 UTC)`n", '2026.5.1'), @("cloudflared version 2026.8.3 (built 2026-08-28-1200 UTC)", '2026.8.3'), @('something else', $null))
    foreach ($row in $vrows) {
        $got = & $m { param($t) ConvertFrom-CloudflaredVersion $t } $row[0]
        Assert "F09-cfver-[$($row[1])]" ((($null -eq $row[1]) -and ($null -eq $got)) -or (Test-Same ([string]$got) ([string]$row[1]))) "got=[$got]"
    }
}

Test-Case 'F10' 'OCI: ConvertFrom-OciList · Get-InstanceVerdicts · Get-BootVolumeVerdict' {
    $m = Get-Mod; Require-Functions $m @('ConvertFrom-OciList', 'Get-InstanceVerdicts', 'Get-BootVolumeVerdict')
    $e = & $m { ConvertFrom-OciList '' }
    Assert 'F10-list-empty: the CLI prints nothing for an empty list -> ok, 0 items' ($e.ok -and @($e.data).Count -eq 0) "ok=$($e.ok) err=[$($e.error)]"
    $bad = & $m { ConvertFrom-OciList 'not json' }
    Assert 'F10-list-bad: unparseable -> not ok' (-not $bad.ok) "ok=$($bad.ok)"
    $rec = @{ ok = $true; compartment = $syn.comp; nodes = [ordered]@{
            node_a = @{ id = $syn.nodeA; ad = $syn.ad; displayName = $syn.nameA; shape = $syn.shape; ocpus = 2; memory = 13 }
            node_b = @{ id = $syn.nodeB; ad = $syn.ad; displayName = $syn.nameB; shape = $syn.shape; ocpus = 2; memory = 13 } } }
    $iv = {
        param([object[]]$insts)
        $data = @((Json ([ordered]@{ data = @($insts) })) | ConvertFrom-Json | ForEach-Object { $_.data })
        return (& $m { param($d, $r) Get-InstanceVerdicts $d $r } $data $rec)
    }
    $g = & $iv @((New-Inst $syn.nodeA $syn.nameA 'RUNNING'), (New-Inst $syn.nodeB $syn.nameB 'RUNNING'), (New-Inst 'ocid1.instance.oc1.x.t103-synthetic-z' 'z' 'TERMINATED'))
    Assert 'F10-inst-good: 3 PASS' ((Test-Same $g.instances[0] 'PASS') -and (Test-Same $g.running[0] 'PASS') -and (Test-Same $g.shape[0] 'PASS')) "i=[$($g.instances -join '|')] r=[$($g.running -join '|')] s=[$($g.shape -join '|')]"
    $st = & $iv @((New-Inst $syn.nodeA $syn.nameA 'RUNNING'), (New-Inst $syn.nodeB $syn.nameB 'STOPPED'))
    Assert 'F10-inst-stopped: running FAIL names the node' ((Test-Same $st.instances[0] 'PASS') -and (Test-Same $st.running[0] 'FAIL') -and (Has-Text $st.running[1] 'STOPPED')) "r=[$($st.running -join '|')]"
    $ex = & $iv @((New-Inst $syn.nodeA $syn.nameA 'RUNNING'), (New-Inst $syn.nodeB $syn.nameB 'RUNNING'), (New-Inst 'ocid1.instance.oc1.x.t103-synthetic-z' 'unexpected' 'RUNNING'))
    Assert 'F10-inst-extra: an unrecorded live instance fails the OCID set' ((Test-Same $ex.instances[0] 'FAIL') -and (Has-Text $ex.instances[1] 'unexpected')) "i=[$($ex.instances -join '|')]"
    $mi = & $iv @(, (New-Inst $syn.nodeA $syn.nameA 'RUNNING'))
    Assert 'F10-inst-missing: a recorded OCID absent fails all three' ((Test-Same $mi.instances[0] 'FAIL') -and (Test-Same $mi.running[0] 'FAIL') -and (Test-Same $mi.shape[0] 'FAIL') -and (Has-Text $mi.instances[1] $syn.nameB)) "i=[$($mi.instances -join '|')]"
    $sh = & $iv @((New-Inst $syn.nodeA $syn.nameA 'RUNNING' $syn.shape 4 24), (New-Inst $syn.nodeB $syn.nameB 'RUNNING' 'VM.Standard.E2.1.Micro'))
    Assert 'F10-inst-shape: OCPU/memory and shape drift FAIL' ((Test-Same $sh.shape[0] 'FAIL') -and (Has-Text $sh.shape[1] 'VM.Standard.E2.1.Micro') -and (Has-Text $sh.shape[1] '4')) "s=[$($sh.shape -join '|')]"
    $em = & $iv @()
    Assert 'F10-inst-empty: empty list FAIL' ((Test-Same $em.instances[0] 'FAIL') -and (Test-Same $em.running[0] 'FAIL')) "i=[$($em.instances -join '|')]"
    $bvv = {
        param([object[]]$bvs, [object[]]$atts)
        $b = @((Json ([ordered]@{ data = @($bvs) })) | ConvertFrom-Json | ForEach-Object { $_.data })
        $a = @((Json ([ordered]@{ data = @($atts) })) | ConvertFrom-Json | ForEach-Object { $_.data })
        return @(& $m { param($x, $y, $r) Get-BootVolumeVerdict $x $y $r } $b $a $rec)
    }
    $v1 = & $bvv $goodBvs $goodAtts
    Assert 'F10-bv-good: PASS' (Test-Same $v1[0] 'PASS') "v=[$($v1 -join ' | ')]"
    $v2 = & $bvv (@($goodBvs) + @(New-Bv $bvOld 'old (Boot Volume)' 'AVAILABLE' 47)) $goodAtts
    Assert 'F10-bv-old: an unattached live volume FAIL' ((Test-Same $v2[0] 'FAIL') -and (Has-Text $v2[1] 'old (Boot Volume)')) "v=[$($v2 -join ' | ')]"
    $v3 = & $bvv $goodBvs @($goodAtts | Where-Object { -not (Test-Same $_['instance-id'] $syn.nodeB) })
    Assert 'F10-bv-unattached-node: a recorded instance without an ATTACHED boot volume FAIL' ((Test-Same $v3[0] 'FAIL') -and (Has-Text $v3[1] $syn.nameB)) "v=[$($v3 -join ' | ')]"
    $v4 = & $bvv @() @()
    Assert 'F10-bv-empty: empty lists FAIL (not evidence)' (Test-Same $v4[0] 'FAIL') "v=[$($v4 -join ' | ')]"
}

Test-Case 'F12' 'Resolve-TokenDir: harness mode never falls back to the real ~/.cloudflared' {
    $m = Get-Mod; Require-Functions $m @('Resolve-TokenDir')
    $fakeHome = Join-Path ([IO.Path]::GetTempPath()) 't103-not-a-real-home'
    $a = & $m { param($g, $f, $h) Resolve-TokenDir $g $f $h } 'X:\fixture\.cloudflared' 'X:\fixture\procs.tsv' $fakeHome
    Assert 'F12-explicit: an explicit directory is used as given' ((Test-Same ([string]$a.dir) 'X:\fixture\.cloudflared') -and [string]::IsNullOrEmpty([string]$a.error)) "dir=[$($a.dir)] error=[$($a.error)]"
    $b = & $m { param($g, $f, $h) Resolve-TokenDir $g $f $h } '' 'X:\fixture\procs.tsv' $fakeHome
    Assert 'F12-harness-default: no directory in harness mode -> error, no path' ($null -eq $b.dir -and (Has-Text ([string]$b.error) '-CloudflaredTokenDir')) "dir=[$($b.dir)] error=[$($b.error)]"
    $c = & $m { param($g, $f, $h) Resolve-TokenDir $g $f $h } '' '' $fakeHome
    Assert 'F12-operator-default: outside harness mode the default is <home>/.cloudflared' ((Test-Same ([string]$c.dir) (Join-Path $fakeHome '.cloudflared')) -and [string]::IsNullOrEmpty([string]$c.error)) "dir=[$($c.dir)] error=[$($c.error)]"
}

Test-Case 'F11' 'contract constants' {
    $m = Get-Mod
    $c = & $m { @{ repo = $V1Repo; zone = $Zone; pin = $CloudflaredPin; host = $AccessLoginHost; prefix = $AccessLoginPathPrefix; os = $ExpectedOsId; rel = $ExpectedOsRelease; jt = @($JtOpsKeyTypes); cmd = $RemoteCommand; svc = $SvcVerifyProfile } }
    Assert 'F11-values: repo · zone · pin 2026.5.1 · Access team domain · Ubuntu 24.04 · jt-ops key types · svc-verify' ((Test-Same $c.repo $V1Repo) -and (Test-Same $c.zone 'joshuatech.dev') -and (Test-Same $c.pin '2026.5.1') -and
        (Test-Same $c.host 'joshua-tech.cloudflareaccess.com') -and (Test-Same $c.prefix '/cdn-cgi/access/login/') -and (Test-Same $c.os 'Ubuntu') -and (Test-Same $c.rel '24.04') -and
        (Test-Same ((@($c.jt) | Sort-Object) -join ',') 'sk-ssh-ed25519@openssh.com,ssh-ed25519') -and (Test-Same $c.svc 'svc-verify')) "c=[$($c.repo)|$($c.zone)|$($c.pin)|$($c.host)|$($c.prefix)|$($c.os)|$($c.rel)|$((@($c.jt)) -join ',')|$($c.svc)]"
    Assert 'F11-remote-command: the fixed read-only remote command (no sudo, no write)' ((Test-Same $c.cmd $remoteCmd) -and -not (Has-Text $c.cmd 'sudo') -and -not (Has-Text $c.cmd '>')) "cmd=[$($c.cmd)]"
}

Test-Case 'S01' 'self-check: Get-DirSnapshot · Compare-DirSnapshot see appeared · added · removed · modified · disappeared (names + LastWriteTimeUtc only)' {
    $d = Join-Path ([IO.Path]::GetTempPath()) ('cutovertest-watch-' + [guid]::NewGuid().ToString('N'))
    $w = Join-Path $d '.cloudflared'
    New-Item -ItemType Directory -Path $d | Out-Null
    try {
        $t = [DateTime]::new(2026, 12, 1, 0, 0, 0, [DateTimeKind]::Utc)
        $s0 = Get-DirSnapshot $w
        New-Item -ItemType Directory -Path $w | Out-Null
        foreach ($n in @('ssh-a.example-t103synthetic-token', 'cert.pem')) { [IO.File]::WriteAllText((Join-Path $w $n), 'x', $utf8); [IO.File]::SetLastWriteTimeUtc((Join-Path $w $n), $t) }
        $s1 = Get-DirSnapshot $w
        $same = @(Compare-DirSnapshot $s1 (Get-DirSnapshot $w))
        Assert 'S01-same: an untouched directory -> no difference' ($same.Count -eq 0) "diff=[$($same -join '; ')]"
        $ap = @(Compare-DirSnapshot $s0 $s1)
        Assert 'S01-appeared: absent -> present is a difference' ($ap.Count -gt 0 -and (Has-Text ($ap -join ';') 'appeared')) "diff=[$($ap -join '; ')]"
        [IO.File]::SetLastWriteTimeUtc((Join-Path $w 'cert.pem'), $t.AddSeconds(1))
        $mo = @(Compare-DirSnapshot $s1 (Get-DirSnapshot $w))
        Assert 'S01-modified: a changed LastWriteTimeUtc is named' ($mo.Count -eq 1 -and (Has-Text $mo[0] 'modified') -and (Has-Text $mo[0] 'cert.pem')) "diff=[$($mo -join '; ')]"
        $s2 = Get-DirSnapshot $w
        Remove-Item -LiteralPath (Join-Path $w 'ssh-a.example-t103synthetic-token') -Force
        [IO.File]::WriteAllText((Join-Path $w 'k8s.example-t103synthetic-token'), 'x', $utf8)
        $ch = @(Compare-DirSnapshot $s2 (Get-DirSnapshot $w))
        $cj = $ch -join '; '
        Assert 'S01-removed-added: a deleted and a new token file are both named' ($ch.Count -eq 2 -and (Has-Text $cj 'removed ssh-a.example-t103synthetic-token') -and (Has-Text $cj 'added k8s.example-t103synthetic-token')) "diff=[$cj]"
        $s3 = Get-DirSnapshot $w
        Remove-Item -LiteralPath $w -Recurse -Force
        $gone = @(Compare-DirSnapshot $s3 (Get-DirSnapshot $w))
        Assert 'S01-disappeared: present -> absent is a difference' ($gone.Count -gt 0 -and (Has-Text ($gone -join ';') 'disappeared')) "diff=[$($gone -join '; ')]"
        $unread = @(Compare-DirSnapshot @{ path = $w; exists = $true; entries = $null; error = 'access denied (synthetic)' } @{ path = $w; exists = $true; entries = $null; error = 'access denied (synthetic)' })
        Assert 'S01-unreadable: an unreadable listing is a difference (fail closed), not "unchanged"' ($unread.Count -gt 0 -and (Has-Text ($unread -join ';') 'unreadable')) "diff=[$($unread -join '; ')]"
        $wd = @(Get-WatchDirs)
        Assert 'S01-watch-dirs: the watch list holds the real profile''s .cloudflared (GetFolderPath ignores a USERPROFILE override) and $HOME/.cloudflared' ((@($wd | Where-Object { Test-Same $_ (Join-Path ([Environment]::GetFolderPath('UserProfile')) '.cloudflared') }).Count -eq 1) -and (@($wd | Where-Object { [string]::Equals($_, (Join-Path $HOME '.cloudflared'), [StringComparison]::OrdinalIgnoreCase) }).Count -eq 1)) "n=$($wd.Count)"
    } finally { Remove-Item -LiteralPath $d -Recurse -Force -ErrorAction SilentlyContinue }
}

# ---------- 정리 · 자가 점검 · 요약 ----------
Remove-Fixture
if ($null -ne $script:mod) { Remove-Module $script:mod -Force -ErrorAction SilentlyContinue }
# 실제 ~/.cloudflared(이름 + LastWriteTimeUtc) — 필터와 무관하게 늘 본다
$watchDiff = @()
$watchEntries = 0
foreach ($b in $script:watchBefore) {
    $a = Get-DirSnapshot $b.path
    if ($null -ne $a.entries) { $watchEntries += $a.entries.Count }
    $shownPath = $b.path.Replace([Environment]::GetFolderPath('UserProfile'), '~', [StringComparison]::OrdinalIgnoreCase)
    $watchDiff += @(Compare-DirSnapshot $b $a | ForEach-Object { "${shownPath}: $_" })
}
Assert "SELF-cloudflared: the real ~/.cloudflared listing is unchanged by this run ($(@($script:watchBefore).Count) dir(s), $watchEntries entr(ies); names + LastWriteTimeUtc only, contents not read)" ($watchDiff.Count -eq 0) "CHANGED -- $($watchDiff -join '; ') (if a live cloudflared client refreshed a token during the run, judge by the names; otherwise treat as a harness isolation breach)"
$unknown = @($script:only | Where-Object { $o = $_; @($script:known | Where-Object { Test-Same $_ $o }).Count -eq 0 })
if ($unknown.Count -gt 0) { $script:fail++; Write-Host "FAIL filter -- unknown case id(s) in CUTOVER_HARNESS_TESTS_ONLY: $($unknown -join ', ')" }
Write-Host "   [total $($script:sw.Elapsed.TotalSeconds.ToString('0.0', [Globalization.CultureInfo]::InvariantCulture))s]"
$suffix = ''
if ($script:only.Count -gt 0) { $suffix += " (filtered: $($script:only -join ','))" }
if ($scriptOverride) { $suffix += " (script override: $([IO.Path]::GetFileName($harnessPath)))" }
Write-Host "$script:pass passed, $script:fail failed$suffix"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }
