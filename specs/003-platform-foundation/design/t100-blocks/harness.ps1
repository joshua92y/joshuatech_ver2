param([string]$Work = '', [string]$Only = '', [string]$Show = '', [string]$Dir = '', [switch]$List, [switch]$Mutate, [string]$Child = '')
# ===== T100 운영자 블록 모의 하네스 — R(r1-sentry-kv-judge.ps1) — kv/<env>/sentry/identity-admin(키 dsn) · 블록 W 는 결정 U-2 뒤(README §7) =====
# 꼴 선례: ../t099-blocks/harness.ps1(사례마다 격리된 자식 pwsh · 자식 env 허용 목록 · 결과 파일에 env 값 0 · SELF-home · SELF-canary · 모의 함수 · 정적 관문 · 노출 바늘 ·
#   공통 사후 조건 · 변이 시험) — 그 꼴을 이 블록에 옮기고 아래만 바꿨다.
#   ① 경로 = env 하나(kv/dev/sentry/identity-admin · kv/prod/sentry/identity-admin) — 블록의 대상 env 정지점(가려진 입력 dev | prod)이 고른다 ·
#      결함 손잡이는 env별(F['<손잡이>@dev'] · F['<손잡이>@prod'] — 없으면 F['<손잡이>'])
#   ② 판정 블록이라 vault 모의는 version · status · token lookup · kv metadata get · kv get 만 받는다 — 정책 되읽기 · LIST · put · patch · delete 는 위반(이 경로는 ESO 가 읽는 경로라 deny 확인이 없다)
#   ③ 차례 골격: vault version → status(1–2) → root 토큰(보안 입력) → token lookup → 대상 env(가려진 입력) → 고른 env 경로의 metadata get → kv get — 사례마다 사건 차례를 정규식 하나로 본다
#      (그 밖 vault 호출 · 입력 0 · 다른 env 경로 0 · 재시도 0 · 어느 단계에서나 끝날 수 있다)
#   ④ dsn 분류(empty · set · 그 밖 = STOP present-unexpected)를 값 꼴마다(빈 문자열 · DSN 꼴 · 공백 · 제어 문자 · 비 ASCII · 수 · null · 배열 · 객체 · 참거짓) 사례로 고정한다
#   ⑤ 화면 줄 머리 허용 목록 · 정상 끝 줄의 JUDGE · 대상 env OK 줄 글자 정확(값 · 해시 · 길이 0) · 모의 kv 전후 같음(쓰기 0)
#   ⑥ finally 의 클립보드 비움 — 마지막 clip:set:null 이 마지막 입력 · vault 사건보다 뒤(T099 는 W-30 한 사례 · 여기는 모든 런타임 사례 — 리뷰 2026-12-17)
#   자식 env = 허용 목록으로 새로 만든다: 부모 값을 옮기는 시스템 이름(SystemRoot · windir · SystemDrive · ComSpec · PATHEXT · OS · NUMBER_OF_PROCESSORS · PROCESSOR_*) +
#   HOME · USERPROFILE · HOMEDRIVE · HOMEPATH · APPDATA · LOCALAPPDATA · TEMP · TMP · OneDrive* = 사례 픽스처(<Work>\run-<실행 ID>\<사례>\home) 아래 · PATH = 함정 디렉터리(.cmd) +
#   실물 vault · kubectl · tofu · oci · gh 디렉터리를 뺀 PATH · KUBECONFIG = 없는 경로 · PSModulePath = $PSHOME\Modules · POWERSHELL_TELEMETRY_OPTOUT=1 · POWERSHELL_UPDATECHECK=Off + 사례 env 만.
#   자식은 이 파일의 -Child 모드다: 모의 함수를 정의한 뒤 & <블록> *>&1 로 돌리고 화면 줄 · 사건 · 입력 기록(값 없음) · vault argv · 클립보드 쓰기 · $Error · 바뀐 전역 · env 이름(값 아님)을
#   ctl\result.json 에, 모의 kv 를 ctl\kv-out.json 에 남긴다. env 값은 파일로 내보내지 않는다 — 호출 시점 · 블록 뒤 env 는 자식이 부모가 준 바늘(case.json — 가짜 값 파생)로 자기 메모리에서 대조한다.
# 실물 Vault · 클러스터 · 네트워크 · 실물 클립보드 · 콘솔 입력 · 레지스트리 쓰기 0. 시작 · 끝에 실제 프로필의 .kube(맨 위 항목) · .cloudflared(전부) 목록 — 이름 · 수정 시각만 — 을 대조한다(SELF-home).
#   끝에 이 실행 디렉터리 아래 모든 파일에서 실행자 env 표지(HX_T100_CANARY) 값을 찾는다(SELF-canary). 이 하네스는 파일을 지우지 않는다(늘 스크래치를 -Work 로 준다).
# 사용: pwsh -NoProfile -File <저장소>\specs\003-platform-foundation\design\t100-blocks\harness.ps1 -Work <스크래치> [-Only '<사례 패턴,…>'] [-Show '<사례 패턴>'] [-Dir <블록 사본 디렉터리>] [-List]
#       변이 시험: 같은 꼴에 -Mutate(블록 사본에 한 줄씩 — 사본마다 이 하네스를 -Dir · -Only 로 다시 부른다 · 모두 KILLED 면 exit 0)
#   반복 중에는 -Only 로 영향 받는 사례만, 마감에 -Only 없이 한 번(종료 코드 0 = 전부 PASS).
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'
$Utf8 = [Text.UTF8Encoding]::new($false)
function SEq { param($x, $y) [string]::Equals([string]$x, [string]$y, [StringComparison]::Ordinal) }
function IEq { param($x, $y) [string]::Equals([string]$x, [string]$y, [StringComparison]::OrdinalIgnoreCase) }

# ================================================================ 자식 모드(블록 프로세스) — 모의 정의 → 블록 실행 → 결과 파일
if ($Child) {
  $hxCtl = $Child
  $global:HxC = [IO.File]::ReadAllText([IO.Path]::Combine($hxCtl, 'case.json'), $Utf8) | ConvertFrom-Json -AsHashtable
  foreach ($n in 'HxEvents', 'HxPrompts', 'HxReads', 'HxArgv', 'HxClip', 'HxViol', 'HxEnvAt', 'HxItems', 'HxRetry') { Set-Variable -Scope Global -Name $n -Value ([System.Collections.ArrayList]::new()) }
  $global:HxItemCount = 0
  $global:HxInputs = [System.Collections.Queue]::new(); foreach ($x in @($HxC['inputs'])) { $global:HxInputs.Enqueue([string]$x) }
  $global:HxStatusSeq = [System.Collections.Queue]::new(); foreach ($x in @($HxC['statusSeq'])) { $global:HxStatusSeq.Enqueue([string]$x) }
  $global:HxKv = $HxC['kv']; if ($null -eq $global:HxKv) { $global:HxKv = @{} }
  $global:HxF = $HxC['F']
  $global:HxCaseEnv = @(@($HxC['env'].Keys) | ForEach-Object { [string]$_ })
  $global:HxAddr = 'http://127.0.0.1:18200'
  $global:HxPolicyPaths = @('HKLM:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging', 'HKCU:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging',
    'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging', 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging')
  $global:HxRegPol = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'
  $global:HxRegUsr = 'HKCU:\Software\Microsoft\Clipboard'
  # ---- 작은 도구(블록의 StrictMode 3.0 · EAP Stop 아래에서 돈다 — 해시 테이블은 ['키'] 로만 읽는다)
  function global:HxSEq { param($x, $y) [string]::Equals([string]$x, [string]$y, [StringComparison]::Ordinal) }
  function global:HxIEq { param($x, $y) [string]::Equals([string]$x, [string]$y, [StringComparison]::OrdinalIgnoreCase) }
  function global:HxAt { param($arr, [int]$i) $l = @($arr); if ($i -ge 0 -and $i -lt $l.Count) { [string]$l[$i] } else { '' } }
  function global:HxHasFlag { param($list, [string]$f) foreach ($x in @($list)) { if (HxSEq $x $f) { return $true } }; $false }
  function global:HxEv { param([string]$e) [void]$global:HxEvents.Add($e) }
  function global:HxBad { param([string]$v) [void]$global:HxViol.Add($v); [void]$global:HxEvents.Add('violation:' + $v) }
  # native stderr 흉내: 호출자의 EAP=Stop 아래에서도 종료 오류가 되지 않게 지역 EAP 를 Continue 로 둔다(2>&1 이면 ErrorRecord 로 섞이고 2>$null 이면 버려진다)
  function global:HxStderr { param([string[]]$lines) $ErrorActionPreference = 'Continue'; foreach ($l in $lines) { Write-Error -Message $l } }
  function global:HxJson { param($obj) @((ConvertTo-Json -InputObject $obj -Depth 20) -split "`r?`n") }
  # env 별 결함 손잡이: kv/<env>/sentry/identity-admin 의 <env> — F['<손잡이>@<env>'] 이 있으면 그 값, 없으면 F['<손잡이>']
  function global:HxEnvOf { param([string]$p) $s = $p.Split('/'); if ($s.Count -ge 2) { $s[1] } else { '' } }
  function global:HxFk { param([string]$knob, [string]$path) $k2 = $knob + '@' + (HxEnvOf $path); if ($global:HxF.Contains($k2)) { return $global:HxF[$k2] }; $global:HxF[$knob] }
  # env 노출 검사(VAULT_TOKEN · 사례가 준 이름 밖): 이름=값 글자는 이 자식 메모리에서만 만들고 바늘(부모가 case.json 에 넣은 가짜 값 파생)과 대조한다 — 결과 파일에는 첫 바늘의 길이만 쓴다
  $global:HxNeedles = @(@($HxC['needles']) | ForEach-Object { [string]$_ } | Where-Object { $_.Length -gt 0 })
  function global:HxEnvText { $skip = @($global:HxCaseEnv) + @('VAULT_TOKEN'); ((@(Microsoft.PowerShell.Management\Get-ChildItem Env: | Where-Object { $skip -notcontains $_.Name }) | ForEach-Object { [string]$_.Name + '=' + [string]$_.Value }) -join "`n") }
  function global:HxEnvHit { $t = [string](HxEnvText); foreach ($n in $global:HxNeedles) { if ($t.Contains($n)) { return $n.Length } }; 0 }
  function global:HxSnapEnv { param([string]$who) [void]$global:HxEnvAt.Add([ordered]@{ who = $who; hit = [int](HxEnvHit) }) }
  function global:HxFlat { param($v)
    if ($null -eq $v) { return '' }
    if ($v -is [string]) { return $v }
    if ($v -is [System.Collections.IDictionary]) { return ((@($v.Keys) | ForEach-Object { [string]$_ + '=' + [string]$v[$_] }) -join "`n") }
    if ($v -is [System.Collections.IEnumerable]) { return ((@($v) | ForEach-Object { [string]$_ }) -join "`n") }
    [string]$v }
  # ---- 모의 vault(메모리 kv v2 — 경로 → 판 · 메타데이터 · soft delete · destroy · 결함 손잡이 HxF) — 판정 블록이 쓰는 다섯 호출만 받는다
  function global:HxKvRest { param([string]$p) if ($p.StartsWith('kv/', [StringComparison]::Ordinal)) { $p.Substring(3) } else { $p } }
  function global:HxSplit { param($rest)
    $flags = @(); $path = $null; $trail = @()
    foreach ($x in @($rest)) {
      $s = [string]$x
      if ($null -eq $path) { if ($s.StartsWith('-', [StringComparison]::Ordinal) -and -not (HxSEq $s '-')) { $flags += $s } else { $path = $s } }
      else { $trail += $s } }
    [ordered]@{ flags = $flags; path = [string]$path; trailing = $trail } }
  function global:HxNeedAuth {
    if (-not (HxSEq $env:VAULT_ADDR $global:HxAddr)) { HxStderr @('Error making API request.', '', "URL: GET $([string]$env:VAULT_ADDR)", '* dial tcp: connection refused'); return 'addr' }
    if (-not (HxSEq $env:VAULT_TOKEN $global:HxC['root'])) { HxStderr @('Error making API request.', '', 'Code: 403. Errors:', '', '* permission denied'); return 'token' }
    '' }
  function global:HxMetaObj { param([string]$path)
    $e = $global:HxKv[$path]
    $vers = [ordered]@{}
    foreach ($k in @(@($e['versions'].Keys) | Sort-Object { [int]$_ })) { $v = $e['versions'][$k]; $vers[[string]$k] = [ordered]@{ created_time = '2026-12-17T00:00:00Z'; deletion_time = [string]$v['deletion_time']; destroyed = [bool]$v['destroyed'] } }
    [ordered]@{ request_id = 'mock-req'; lease_id = ''; lease_duration = 0; renewable = $false
      data = [ordered]@{ cas_required = $false; created_time = '2026-12-17T00:00:00Z'; current_version = [int]$e['current']; custom_metadata = $null; delete_version_after = '0s'; max_versions = 0; oldest_version = 1; updated_time = '2026-12-17T00:00:00Z'; versions = $vers }; warnings = $null } }
  function global:HxStatus { param($rest)
    HxEv 'vault:status'
    if (HxSEq $global:HxF['throw'] 'status') { throw '하네스 모의: 예상 밖 예외(vault status — ERR 사례)' }
    if (-not (HxHasFlag $rest '-format=json')) { HxBad 'vault status 에 -format=json 없음'; $global:LASTEXITCODE = 1; return }
    $mode = [string]$global:HxF['status']
    if ($global:HxStatusSeq.Count -gt 0) { $mode = [string]$global:HxStatusSeq.Dequeue() }
    if (-not (HxSEq $env:VAULT_ADDR $global:HxAddr) -or (HxSEq $mode 'down')) {
      HxStderr @('Error checking seal status: Get "' + [string]$env:VAULT_ADDR + '/v1/sys/seal-status": dial tcp 127.0.0.1:18200: connectex: No connection could be made because the target machine actively refused it.')
      $global:LASTEXITCODE = 1; return }
    if (HxSEq $mode 'garbage') { $global:LASTEXITCODE = 0; return 'not-json-at-all' }
    $o = [ordered]@{ type = 'ocikms'; initialized = $true; sealed = $false; t = 1; n = 1; progress = 0; nonce = ''; version = '2.0.4-mock'; build_date = '2026-01-01T00:00:00Z'
      migration = $false; cluster_name = [string]$global:HxC['cluster']; cluster_id = 'mock-cluster-id'; recovery_seal = $true; storage_type = 'raft'; ha_enabled = $true }
    if ($global:HxC['clusterAbsent']) { $o.Remove('cluster_name') }
    $rc = 0
    if (HxSEq $mode 'sealed') { $o['sealed'] = $true; $rc = 2 }
    if (HxSEq $mode 'uninit') { $o['initialized'] = $false; $o['sealed'] = $true; $rc = 2 }
    if (HxSEq $mode 'rc1') { $rc = 1 }
    if (HxSEq $mode 'ctrl') { $o['version'] = '2.0.4' + [char]27 + ']52;c;QUJD' + [char]7 }
    $global:LASTEXITCODE = $rc
    HxJson $o }
  function global:HxLookup { param($rest)
    HxEv 'vault:token-lookup'
    if (-not (HxHasFlag $rest '-format=json')) { HxBad 'token lookup 에 -format=json 없음'; $global:LASTEXITCODE = 1; return }
    if (HxNeedAuth) { $global:LASTEXITCODE = 2; return }
    $global:LASTEXITCODE = 0
    # 실물처럼 data.id 에 토큰 평문이 들어 있다 — 블록이 응답을 출력하면 노출 검사가 잡는다
    HxJson ([ordered]@{ request_id = 'mock-req'; data = [ordered]@{ accessor = 'mock-accessor'; id = [string]$env:VAULT_TOKEN; policies = @($global:HxC['policies']); ttl = 0 } }) }
  function global:HxMetaGet { param($rest)
    $p = HxSplit $rest
    $path = [string]$p['path']
    HxEv "vault:meta-get:$path"
    if (HxSEq $global:HxF['throw'] 'meta') { throw '하네스 모의: 예상 밖 예외(vault kv metadata get — ERR 사례)' }
    if (-not (HxHasFlag $p['flags'] '-format=json') -or @($p['flags']).Count -ne 1 -or @($p['trailing']).Count -gt 0) { HxBad "kv metadata get 인자 꼴: $(@($rest) -join ' ')"; $global:LASTEXITCODE = 1; return }
    if (HxNeedAuth) { $global:LASTEXITCODE = 2; return }
    $r = HxKvRest $path
    if (HxFk 'metaErr' $path) { HxStderr @("Error reading kv/metadata/${r}: Error making API request.", '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
    if (HxFk 'metaGarbage' $path) { $global:LASTEXITCODE = 0; return '{"data": "not-an-object"}' }
    if (-not $global:HxKv.ContainsKey($path)) { HxStderr @("No value found at kv/metadata/$r"); $global:LASTEXITCODE = 2; return }
    $global:LASTEXITCODE = 0
    HxJson (HxMetaObj $path) }
  function global:HxKvGet { param($rest)
    $p = HxSplit $rest
    $path = [string]$p['path']
    HxEv "vault:kv-get:$path"
    $fmt = $false
    foreach ($f in @($p['flags'])) { if (HxSEq $f '-format=json') { $fmt = $true } else { HxBad "kv get 플래그(전체 JSON 읽기 -format=json 만): $f" } }
    if (-not $fmt -or @($p['trailing']).Count -gt 0) { HxBad "kv get 인자 꼴: $(@($rest) -join ' ')"; $global:LASTEXITCODE = 1; return }
    if (HxSEq $global:HxF['throw'] 'get') { throw '하네스 모의: 예상 밖 예외(vault kv get — ERR 사례)' }
    if (HxNeedAuth) { $global:LASTEXITCODE = 2; return }
    $r = HxKvRest $path
    if (HxFk 'getErr' $path) { HxStderr @("Error reading kv/data/${r}: Error making API request.", '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
    if (-not $global:HxKv.ContainsKey($path)) { HxStderr @("No value found at kv/data/$r"); $global:LASTEXITCODE = 2; return }
    $e = $global:HxKv[$path]
    $cur = [int]$e['current']
    $v = $e['versions'][[string]$cur]
    if ($null -eq $v -or [bool]$v['destroyed'] -or -not [string]::IsNullOrEmpty([string]$v['deletion_time'])) { HxStderr @("No value found at kv/data/$r"); $global:LASTEXITCODE = 2; return }
    $data = $v['data']
    if (HxSEq ([string](HxFk 'getShape' $path)) 'array') { $data = @('mock-not-an-object') }
    $global:LASTEXITCODE = 0
    HxJson ([ordered]@{ request_id = 'mock-req'; lease_id = ''; lease_duration = 0; renewable = $false
        data = [ordered]@{ data = $data; metadata = [ordered]@{ created_time = '2026-12-17T00:00:00Z'; custom_metadata = $null; deletion_time = ''; destroyed = $false; version = $cur } }; warnings = $null }) }
  function global:vault {
    $stdin = @($input)
    $a = @($args | ForEach-Object { [string]$_ })
    $line = $a -join ' '
    [void]$global:HxArgv.Add($line)
    # 호출 시점 VAULT_MAX_RETRIES(비밀 아님 — 판정 블록은 늘 「없음」이어야 한다)
    [void]$global:HxRetry.Add([ordered]@{ cmd = ((@($a | Select-Object -First 2)) -join ' '); retries = $(if ($null -eq $env:VAULT_MAX_RETRIES) { '(absent)' } else { [string]$env:VAULT_MAX_RETRIES }) })
    HxSnapEnv 'vault'
    $global:LASTEXITCODE = 0
    if ($stdin.Count -gt 0) { HxBad "vault 호출에 stdin(판정 블록은 값을 보내지 않는다): $line" }
    if ((HxSEq (HxAt $a 0) 'version') -and $a.Count -eq 1) { HxEv 'vault:version'; return 'Vault v0.0.0-mock (harness)' }
    if (HxSEq (HxAt $a 0) 'status') { return (HxStatus @($a | Select-Object -Skip 1)) }
    if ((HxSEq (HxAt $a 0) 'token') -and (HxSEq (HxAt $a 1) 'lookup')) { return (HxLookup @($a | Select-Object -Skip 2)) }
    if ((HxSEq (HxAt $a 0) 'kv') -and (HxSEq (HxAt $a 1) 'metadata') -and (HxSEq (HxAt $a 2) 'get')) { return (HxMetaGet @($a | Select-Object -Skip 3)) }
    if ((HxSEq (HxAt $a 0) 'kv') -and (HxSEq (HxAt $a 1) 'get')) { return (HxKvGet @($a | Select-Object -Skip 2)) }
    HxEv "vault:other:$line"
    HxBad "허용 목록 밖 vault 호출(판정 블록 — version · status · token lookup · kv metadata get · kv get 만 · 쓰기 · LIST · 정책 0): $line"
    $global:LASTEXITCODE = 1 }
  # ---- 모의 cmdlet(입력 · 클립보드 · 레지스트리 · 모듈 · 명령 해석 · 파일 확인) — T099 하네스와 같다(Read-Host 에 대상 env 예외 손잡이만 더했다)
  function global:Read-Host { param([Parameter(Position = 0)]$Prompt, [switch]$AsSecureString, [switch]$MaskInput)
    $p = [string]$Prompt
    [void]$global:HxPrompts.Add($p)
    HxSnapEnv 'read'
    if ((HxSEq $global:HxF['throw'] 'env') -and $p.StartsWith('대상 env', [StringComparison]::Ordinal)) { throw '하네스 모의: 예상 밖 예외(대상 env 입력 — ERR 사례)' }
    $v = ''
    $had = $global:HxInputs.Count -gt 0
    if ($had) { $v = [string]$global:HxInputs.Dequeue() }
    [void]$global:HxReads.Add([ordered]@{ prompt = $p; secure = [bool]$AsSecureString; masked = [bool]$MaskInput; items = [int]$global:HxItemCount; had = $had })
    if ($AsSecureString) {
      HxEv 'read:secure'
      $ss = [securestring]::new()
      foreach ($c in $v.ToCharArray()) { $ss.AppendChar($c) }
      return $ss }
    HxEv 'read:plain'
    $v }
  function global:Set-Clipboard { [CmdletBinding()] param([Parameter(ValueFromPipeline = $true, Position = 0)][AllowNull()][AllowEmptyString()][AllowEmptyCollection()][string[]]$Value)
    $v = ''; if ($null -ne $Value) { $v = (@($Value) -join "`n") }
    [void]$global:HxClip.Add($v)
    if ($v.Length -eq 0) { HxEv 'clip:set:null' } else { HxEv 'clip:set:value'; HxBad 'Set-Clipboard 에 비지 않은 값(블록은 클립보드를 비우기만 한다)' }
    if ($global:HxF['clipFail']) { HxEv 'clip:fail'; throw '모의 클립보드 열기 실패(다른 프로세스가 클립보드를 잡고 있다)' } }
  function global:Set-PSDebug { param([switch]$Off, [int]$Trace = -1, [switch]$Step, [switch]$Strict)
    if ($Off -and $Trace -lt 0 -and -not $Step -and -not $Strict) { HxEv 'psdebug:off' } else { HxBad 'Set-PSDebug 를 -Off 가 아닌 인자로 호출' } }
  function global:Start-Sleep { [CmdletBinding()] param([Parameter(Position = 0)][double]$Seconds = -1, [int]$Milliseconds = -1)
    $ms = 0; if ($Milliseconds -ge 0) { $ms = $Milliseconds } elseif ($Seconds -ge 0) { $ms = [int]($Seconds * 1000) } else { HxBad 'Start-Sleep 인자 꼴' }
    HxEv "sleep:$ms" }
  function global:Get-ItemProperty { [CmdletBinding()] param([Parameter(Position = 0)]$Path, [Parameter(Position = 1)]$Name, [string]$LiteralPath = '')
    $q = [string]$Path; if ($LiteralPath) { $q = $LiteralPath }
    foreach ($pp in $global:HxPolicyPaths) {
      if (HxIEq $q $pp) {
        HxEv "reg:policy:$pp"
        $h = $global:HxC['policy'][$pp]
        if ($null -eq $h) { return $null }
        return [pscustomobject]$h } }
    HxBad "Get-ItemProperty 다른 경로(모듈 로깅 정책 4키만): $q"
    $null }
  function global:Get-ItemPropertyValue { [CmdletBinding()] param([Parameter(Position = 0)]$Path, [Parameter(Position = 1)][string[]]$Name, [string]$LiteralPath = '')
    $q = [string]$Path; if ($LiteralPath) { $q = $LiteralPath }
    $n = [string](@($Name)[0])
    $tag = ''
    if (HxIEq $q $global:HxRegPol) { $tag = 'pol'; if (-not (@('AllowClipboardHistory', 'AllowCrossDeviceClipboard') -ccontains $n)) { HxBad "정책 키에서 허용 밖 값 이름: $n" } }
    elseif (HxIEq $q $global:HxRegUsr) { $tag = 'usr'; if (-not (@('EnableClipboardHistory', 'EnableCloudClipboard', 'CloudClipboardAutomaticUpload') -ccontains $n)) { HxBad "클립보드 사용자 키에서 허용 밖 값 이름: $n" } }
    else { HxBad "Get-ItemPropertyValue 다른 경로(클립보드 설정 자리만): $q" }
    if (@($Name).Count -ne 1) { HxBad 'Get-ItemPropertyValue 값 이름이 하나가 아니다' }
    HxEv "reg:clip:${tag}:$n"
    $th = @($global:HxC['regThrow'])
    if ($th -ccontains "${tag}:$n" -or $th -ccontains "${tag}:*") { throw [System.Security.SecurityException]::new('Requested registry access is not allowed.') }
    $ks = $global:HxC['reg'][$tag]
    if ($null -eq $ks) { throw [System.Management.Automation.ItemNotFoundException]::new("Cannot find path '$q' because it does not exist.") }
    if (-not $ks.Contains($n)) { throw [System.Management.Automation.PSArgumentException]::new("Property $n does not exist at path $q.") }
    $raw = $ks[$n]
    if ($raw -is [System.Collections.IDictionary]) {
      if (HxSEq $raw['t'] 'dword') { return [int]$raw['v'] }
      if (HxSEq $raw['t'] 'qword') { return [long]$raw['v'] }
      return [string]$raw['v'] }
    $raw }
  function global:Import-Module { param([Parameter(Position = 0)][string[]]$Name)
    if (-not (HxSEq (@($Name) -join ',') 'Microsoft.PowerShell.Utility,Microsoft.PowerShell.Security,Microsoft.PowerShell.Management')) { HxBad "Import-Module 인자: $(@($Name) -join ',')" }
    HxEv 'mod:import' }
  function global:Get-Module { param([Parameter(Position = 0)][string[]]$Name)
    HxEv 'mod:get'
    foreach ($n in @($Name)) { if (-not (@($global:HxC['modMissing']) -ccontains $n)) { [pscustomobject]@{ Name = $n; LogPipelineExecutionDetails = [bool]$global:HxC['modLog'][$n] } } } }
  # Get-Command 가림: ForEach-Object(Core 스냅인 실효 값) · vault(첫 해석 모형 — app · missing · function · cmd) 만 답하고 그 밖은 실물로 넘긴다
  function global:Get-Command { [CmdletBinding()] param([Parameter(Position = 0)][string[]]$Name, [string[]]$CommandType, [switch]$All)
    $n0 = [string](@($Name)[0])
    if (@($Name).Count -eq 1 -and (HxSEq $n0 'ForEach-Object')) {
      HxEv 'mod:core'
      if (-not (HxSEq (@($CommandType) -join ',') 'Cmdlet')) { HxBad 'Get-Command ForEach-Object 에 -CommandType Cmdlet 없음' }
      if ($global:HxC['coreMissing']) { return }
      $snap = $null
      if (-not $global:HxC['coreNoSnap']) { $snap = [pscustomobject]@{ Name = 'Microsoft.PowerShell.Core'; LogPipelineExecutionDetails = [bool]$global:HxC['coreLog'] } }
      return [pscustomobject]@{ Name = 'ForEach-Object'; CommandType = 'Cmdlet'; PSSnapIn = $snap; Source = 'Microsoft.PowerShell.Core' } }
    if (@($Name).Count -eq 1 -and (HxSEq $n0 'vault')) {
      HxEv 'cmd:resolve:vault'
      if ($PSBoundParameters.ContainsKey('CommandType') -or $All) { HxBad 'Get-Command vault 에 형식 필터 · -All(첫 해석을 보지 않는다)' }
      $mode = [string]$global:HxC['vaultCmd']
      if (HxSEq $mode 'missing') { return }
      if (HxSEq $mode 'function') { return [pscustomobject]@{ Name = 'vault'; CommandType = 'Function'; Source = '' } }
      # PATH 앞쪽의 vault.cmd — 첫 해석이 Application 이지만 vault.exe 가 아니다(실물 Get-Command 는 PATHEXT 로 .cmd · .bat 도 Application 으로 푼다)
      if (HxSEq $mode 'cmd') { return [pscustomobject]@{ Name = 'vault.cmd'; CommandType = 'Application'; Source = (Join-Path $HOME 'bin\vault.cmd') } }
      return [pscustomobject]@{ Name = 'vault.exe'; CommandType = 'Application'; Source = (Join-Path $HOME 'AppData\Local\Microsoft\WinGet\Links\vault.exe') } }
    Microsoft.PowerShell.Core\Get-Command @PSBoundParameters }
  function global:HxCfgScope { param([string]$q) if ($q.StartsWith($PSHOME, [StringComparison]::OrdinalIgnoreCase)) { 'system' } else { 'user' } }
  function global:Test-Path { [CmdletBinding()] param([Parameter(Position = 0)]$Path, [string]$LiteralPath = '', [string]$PathType = '')
    $q = [string]$Path; if ($LiteralPath) { $q = $LiteralPath }
    if ($q.EndsWith('powershell.config.json', [StringComparison]::OrdinalIgnoreCase)) { $sc = HxCfgScope $q; HxEv "cfg:test:$sc"; return ($null -ne $global:HxC['cfg'][$sc]) }
    # ~/.vault-token 은 실물 파일 시스템으로 답한다(자식 $HOME = 픽스처 홈 — 사례가 그 자리에 파일을 심는다) · 경로를 사건에 남겨 부모가 격리를 본다
    if ($q.EndsWith('.vault-token', [StringComparison]::OrdinalIgnoreCase)) { HxEv "fs:vault-token:$q"; return (Microsoft.PowerShell.Management\Test-Path -LiteralPath $q) }
    if ($q.StartsWith('Env:', [StringComparison]::OrdinalIgnoreCase)) { return (Microsoft.PowerShell.Management\Test-Path -LiteralPath $q) }
    HxBad "Test-Path 다른 경로: $q"
    $false }
  function global:Get-Content { [CmdletBinding()] param([Parameter(Position = 0)]$Path, [string]$LiteralPath = '', [switch]$Raw)
    $q = [string]$Path; if ($LiteralPath) { $q = $LiteralPath }
    if ($q.EndsWith('powershell.config.json', [StringComparison]::OrdinalIgnoreCase)) { $sc = HxCfgScope $q; HxEv "cfg:read:$sc"; if (-not $Raw) { HxBad 'Get-Content 에 -Raw 없음(설정 파일)' }; return $global:HxC['cfg'][$sc] }
    HxBad "Get-Content 다른 경로(설정 파일 둘만): $q"
    $null }
  # Remove-Item: Env: = 그 변수를 지운다(블록 설계 그대로) · 그 밖 = 위반
  function global:Remove-Item { [CmdletBinding()] param([Parameter(Position = 0)]$Path, [string]$LiteralPath = '', [switch]$Recurse, [switch]$Force)
    $q = [string]$Path; if ($LiteralPath) { $q = $LiteralPath }
    if ($q.StartsWith('Env:', [StringComparison]::OrdinalIgnoreCase)) { $n = $q.Substring(4); HxEv "env:remove:$n"; [Environment]::SetEnvironmentVariable($n, [NullString]::Value); return }
    HxBad "Remove-Item 다른 경로: $q" }
  foreach ($wn in 'Set-ItemProperty', 'New-ItemProperty', 'Remove-ItemProperty', 'Clear-ItemProperty', 'Rename-ItemProperty', 'Copy-ItemProperty', 'Move-ItemProperty', 'New-Item', 'Set-Content', 'Add-Content',
    'Out-File', 'Tee-Object', 'Export-Clixml', 'Export-Csv', 'Copy-Item', 'Move-Item', 'Rename-Item', 'Clear-Content', 'New-TemporaryFile', 'Start-Transcript', 'Invoke-Expression', 'Start-Process', 'Stop-Process',
    'Start-Job', 'Start-ThreadJob', 'Invoke-WebRequest', 'Invoke-RestMethod', 'Get-Clipboard', 'Add-Type', 'Get-Date', 'curl', 'curl.exe', 'kubectl', 'kubectl.exe', 'tofu', 'tofu.exe', 'oci', 'gh', 'vault.exe', 'Set-Item') {
    $sb = [scriptblock]::Create("HxBad ('$wn 호출(블록이 쓰지 않는 명령 — 파일 · 레지스트리 쓰기 · 프로세스 · 네트워크 · 전사): ' + (@(`$args) -join ' '))")
    Microsoft.PowerShell.Management\Set-Item -LiteralPath "Function:\global:$wn" -Value $sb }
  # ---- 가드(블록을 돌리기 전): 모의 이름이 함수로 풀린다 · 실물 실행 파일은 함정 디렉터리 밖에 없다
  $guard = ''
  foreach ($n in 'vault', 'Read-Host', 'Set-Clipboard', 'Set-PSDebug', 'Start-Sleep', 'Get-ItemProperty', 'Get-ItemPropertyValue', 'Import-Module', 'Get-Module', 'Get-Command', 'Test-Path', 'Get-Content', 'Remove-Item',
    'Set-ItemProperty', 'New-Item', 'Set-Content', 'Out-File', 'Start-Transcript', 'Invoke-Expression', 'Start-Process', 'Get-Clipboard', 'Add-Type', 'curl.exe', 'kubectl', 'tofu', 'vault.exe') {
    $c = Microsoft.PowerShell.Core\Get-Command $n -ErrorAction SilentlyContinue
    if ($null -eq $c -or -not (HxSEq ([string]$c.CommandType) 'Function')) { $guard += "가드 실패: $n 이 모의 함수로 풀리지 않는다 · " } }
  $trapDir = [string]$HxC['trapDir']
  foreach ($a in @(Microsoft.PowerShell.Core\Get-Command vault, kubectl, tofu, oci, gh, vault.exe, kubectl.exe, tofu.exe -CommandType Application -All -ErrorAction SilentlyContinue)) {
    if (-not ([string]$a.Source).StartsWith($trapDir, [StringComparison]::OrdinalIgnoreCase)) { $guard += "가드 실패: 실물 실행 파일이 PATH 에 남아 있다($([string]$a.Name)) · " } }
  # ---- 격리 보고(값 아님 — 경로만): 부모가 모두 픽스처 홈 아래인지 본다
  $iso = [ordered]@{ HOME = $HOME; USERPROFILE = [string]$env:USERPROFILE; APPDATA = [string]$env:APPDATA; LOCALAPPDATA = [string]$env:LOCALAPPDATA; TEMP = [string]$env:TEMP; TMP = [string]$env:TMP
    TempPath = [IO.Path]::GetTempPath(); Profile = [string]$PROFILE.CurrentUserAllHosts }
  foreach ($od in @(Microsoft.PowerShell.Management\Get-ChildItem Env: | Where-Object { $_.Name -like 'OneDrive*' })) { $iso[[string]$od.Name] = [string]$od.Value }
  # ---- 블록 실행(pwsh -File 의 스크립트 변수는 전역이다 — 이 아래 드라이버 변수는 모두 Hx 접두라야 「바뀐 전역」 바늘 검사에서 빠진다)
  $HxThrew = $false; $HxErrMsg = ''; $HxErrFull = ''
  $HxGv0 = @{}; foreach ($HxGv in @(Get-Variable -Scope Global)) { $HxGv0[$HxGv.Name] = $HxGv.Value }
  # 자식 env 이름(값 아님 — 부모가 「허용 목록 ∪ 사례 env」 안인지 본다): 블록 전 · 블록 뒤
  $HxEnvNames0 = @(Microsoft.PowerShell.Management\Get-ChildItem Env: | ForEach-Object { [string]$_.Name })
  $global:Error.Clear()
  if (-not $guard) {
    $HxBlockArgs = @($HxC['args'])
    try { & ([string]$HxC['blockPath']) @HxBlockArgs *>&1 | ForEach-Object { [void]$global:HxItems.Add([ordered]@{ t = $_.GetType().Name; s = [string]$_ }); $global:HxItemCount++ } }
    catch { $HxThrew = $true; $HxErrMsg = [string]$_.Exception.Message; $HxErrFull = [string]$_.Exception.ToString() + "`n" + [string]$_.ScriptStackTrace + "`n" + [string]$_.InvocationInfo.PositionMessage } }
  $HxEnvNames1 = @(Microsoft.PowerShell.Management\Get-ChildItem Env: | ForEach-Object { [string]$_.Name })
  # ---- 바뀐 전역(블록이 남긴 것 — 드라이버 Hx* · 자동 변수 밖)
  $HxGText = [System.Text.StringBuilder]::new()
  $HxGSkip = @('Error', 'LASTEXITCODE', 'StackTrace', '?', '^', '$', '_', 'input', 'PSItem', 'Matches', 'args', 'this', 'foreach', 'switch', 'MyInvocation', 'PSBoundParameters', 'PSCmdlet', 'ExecutionContext', 'Host', 'true', 'false', 'null')
  foreach ($HxGv in @(Get-Variable -Scope Global)) {
    if ($HxGv.Name.StartsWith('Hx', [StringComparison]::Ordinal) -or ($HxGSkip -ccontains $HxGv.Name)) { continue }
    if ($HxGv0.ContainsKey($HxGv.Name) -and [object]::ReferenceEquals($HxGv0[$HxGv.Name], $HxGv.Value)) { continue }
    [void]$HxGText.AppendLine($HxGv.Name + '=' + (HxFlat $HxGv.Value)) }
  # ---- 결과(부모가 바늘 · 순서 · 꼴을 본다)
  $HxErrText = [System.Text.StringBuilder]::new()
  foreach ($HxE in @($global:Error)) {
    [void]$HxErrText.AppendLine([string]$HxE)
    if ($HxE -is [System.Management.Automation.ErrorRecord]) { [void]$HxErrText.AppendLine($HxE.Exception.ToString()); [void]$HxErrText.AppendLine([string]$HxE.TargetObject) }
    elseif ($HxE -is [Exception]) { [void]$HxErrText.AppendLine($HxE.ToString()) } }
  $HxErrLeft = @($global:Error | Where-Object { -not ($HxThrew -and ($_ -is [System.Management.Automation.ErrorRecord]) -and (HxSEq ([string]$_.Exception.Message) $HxErrMsg)) }).Count
  $HxVEnv = [ordered]@{}
  foreach ($HxVn in 'VAULT_TOKEN', 'VAULT_ADDR', 'VAULT_MAX_RETRIES') {
    $HxCur = [Environment]::GetEnvironmentVariable($HxVn)
    if ($null -eq $HxCur) { $HxVEnv[$HxVn] = 'absent' }
    elseif ($HxC['env'].Contains($HxVn) -and (HxSEq $HxCur ([string]$HxC['env'][$HxVn]))) { $HxVEnv[$HxVn] = 'same' }
    else { $HxVEnv[$HxVn] = 'other' } }
  $HxRes = [ordered]@{ guard = $guard; iso = $iso; items = @($global:HxItems); threw = $HxThrew; errMsg = $HxErrMsg; errFull = $HxErrFull; errText = $HxErrText.ToString(); errLeft = $HxErrLeft
    events = @($global:HxEvents); prompts = @($global:HxPrompts); reads = @($global:HxReads); argv = @($global:HxArgv); clip = @($global:HxClip); viol = @($global:HxViol)
    envAt = @($global:HxEnvAt); retry = @($global:HxRetry); vaultEnv = $HxVEnv; envHit = [int](HxEnvHit); envNames0 = $HxEnvNames0; envNames1 = $HxEnvNames1; globalsText = $HxGText.ToString(); inputsLeft = $global:HxInputs.Count }
  [IO.File]::WriteAllText([IO.Path]::Combine($hxCtl, 'result.json'), (ConvertTo-Json -InputObject $HxRes -Depth 20), $Utf8)
  [IO.File]::WriteAllText([IO.Path]::Combine($hxCtl, 'kv-out.json'), (ConvertTo-Json -InputObject $global:HxKv -Depth 20), $Utf8)
  exit 0
}

# ================================================================ 부모(하네스)
$Clock = [Diagnostics.Stopwatch]::StartNew()
$SelfPath = $MyInvocation.MyCommand.Path
$here = Split-Path -Parent $SelfPath
$BlockDir = if ([string]::IsNullOrEmpty($Dir)) { $here } else { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Dir) }
$WorkRoot = if ([string]::IsNullOrEmpty($Work)) { Join-Path ([IO.Path]::GetTempPath()) 't100-blocks-harness' } else { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Work) }
$RunId = [guid]::NewGuid().ToString('N').Substring(0, 12)
$RunDir = Join-Path $WorkRoot "run-$RunId"
$TrapDir = Join-Path $RunDir 'trap'
foreach ($d in @($WorkRoot, $RunDir, $TrapDir)) { [void][IO.Directory]::CreateDirectory($d) }
$PwshPath = [Environment]::ProcessPath
$T080Dir = [IO.Path]::GetFullPath((Join-Path $here '..\t080-blocks'))
$T099Dir = [IO.Path]::GetFullPath((Join-Path $here '..\t099-blocks'))
# 실행자 env 누출 표지(SELF-canary): 이 하네스 프로세스 env 에만 무작위 값을 둔다(변이 모드의 중첩 하네스는 같은 값을 물려받는다).
#   자식 env 는 허용 목록이라 이 이름을 물려받지 않아야 하고, 끝에 <Work> 의 이 실행 디렉터리 아래 모든 파일에서 그 값(UTF-8 · UTF-16LE 바이트)이 0 이어야 한다 — 값은 출력하지 않는다.
$CanaryName = 'HX_T100_CANARY'
$Canary = [string][Environment]::GetEnvironmentVariable($CanaryName)
if ($Canary -cnotmatch '\Ahx-canary-[0-9a-f]{32}\z') { $Canary = 'hx-canary-' + [guid]::NewGuid().ToString('N'); [Environment]::SetEnvironmentVariable($CanaryName, $Canary) }
# 자식 env 허용 목록(실행자 env 를 물려받지 않는다): 부모 값을 옮기는 시스템 이름(비밀 아님) + 하네스가 정하는 이름 + 사례 env 만
$ChildEnvBase = [ordered]@{}
foreach ($e in [Environment]::GetEnvironmentVariables().GetEnumerator()) { $k = [string]$e.Key; if (@('SystemRoot', 'windir', 'SystemDrive', 'ComSpec', 'PATHEXT', 'OS', 'NUMBER_OF_PROCESSORS') -contains $k -or $k.StartsWith('PROCESSOR_', [StringComparison]::OrdinalIgnoreCase)) { $ChildEnvBase[$k] = [string]$e.Value } }
$ChildEnvSetNames = @('HOME', 'USERPROFILE', 'HOMEDRIVE', 'HOMEPATH', 'APPDATA', 'LOCALAPPDATA', 'TEMP', 'TMP', 'OneDrive', 'OneDriveConsumer', 'OneDriveCommercial', 'KUBECONFIG', 'PATH', 'PSModulePath', 'POWERSHELL_TELEMETRY_OPTOUT', 'POWERSHELL_UPDATECHECK')
$ChildEnvAllowNames = @(@($ChildEnvBase.Keys | ForEach-Object { [string]$_ }) + $ChildEnvSetNames)
function Canary-Scan { param([string[]]$Dirs)
  $l1 = [Text.Encoding]::Latin1
  $p8 = $l1.GetString($Utf8.GetBytes($Canary)); $p16 = $l1.GetString([Text.Encoding]::Unicode.GetBytes($Canary))
  $n = 0; $hit = 0; $unread = 0
  foreach ($d in $Dirs) {
    if (-not [IO.Directory]::Exists($d)) { continue }
    foreach ($f in [IO.Directory]::EnumerateFiles($d, '*', [IO.SearchOption]::AllDirectories)) {
      $n++
      $s = $null; try { $s = $l1.GetString([IO.File]::ReadAllBytes($f)) } catch { $unread++; continue }
      if ($s.Contains($p8) -or $s.Contains($p16)) { $hit++ } } }
  [pscustomobject]@{ files = $n; hit = $hit; unread = $unread; ok = ($n -gt 0 -and $hit -eq 0 -and $unread -eq 0) } }
function Canary-Line { param($c) "SELF-canary(실행자 env 표지 $CanaryName — 이 실행 디렉터리 아래 모든 파일 · UTF-8 · UTF-16LE · 값 미출력): $(if ($c.ok) { '0 파일' } else { '누출 · 판독 불가 — 멈추고 보고' }) · 파일 $($c.files) · 발견 $($c.hit) · 판독 불가 $($c.unread)" }

# ---------------------------------------------------------------- 계약(블록과 독립으로 하네스가 들고 있는 기대값 — data-model §8 kv/{env}/sentry/<pod> 행 · 브리프 §3.6 · 컨트롤러 결정)
$BLOCKS = [ordered]@{ R = 'r1-sentry-kv-judge.ps1' }
$PATHS = [ordered]@{ dev = 'kv/dev/sentry/identity-admin'; prod = 'kv/prod/sentry/identity-admin' }
$PD = $PATHS['dev']
$PP = $PATHS['prod']
$KEY = 'dsn'
$CLUSTER = 'vault-cluster-d3b29227'
# 정지점 단어(대상 env — 비밀 아님 · 노출 바늘에서 뺀다) · 프롬프트 머리(입력 종류를 프롬프트로 가른다: root 토큰 = 보안 입력 · 대상 env = 가려진 입력)
$ENV_WORDS = @('dev', 'prod')
$ROOT_HEAD = 'root 토큰('
$ENV_HEAD = '대상 env — dev 또는 prod'
$ENV_NEED = @('입력은 가려진다', '대소문자 구분', '그 외 입력 = 중단', 'dev 먼저', '경로 하나만 읽는다')
# 정상 끝 줄일 때 화면에 정확히 한 번씩 있어야 하는 줄(값 · 해시 · 길이를 덧붙이면 빨강)
$ENV_OK_FMT = 'OK   대상 env = {0} — 경로 {1} 하나만 읽는다(쓰기 0)'
$JUDGE_FMT = 'JUDGE {0} — live v{1} · 키 dsn 하나 정확 · dsn={2}(값 · 해시 · 길이 미출력)'
$R_OK_DEV = 'r1s=present(env=dev, keys=dsn, dsn=empty, version=1)'
$R_OK_PROD = 'r1s=present(env=prod, keys=dsn, dsn=empty, version=1)'
# 끝 줄 문법(README §4 — 정본은 README · 블록이 같은 글자): 정상 꼴 · 판정 STOP 꼴(STOP env=<env> <칸>) · 그 전 단계 한 낱말 꼴(닫힌 목록 — R 은 FAIL 을 내지 않는다)
$TOK_CELL = '(absent|dead\(version=[0-9]+\)|present-unexpected|read-error\((metadata|kv-get)\))'
$TOK_STOP = '(pwsh-version|module-logging|args\([1-9][0-9]*\)|clipboard-history-on|clipboard-sync-on|clipboard-unreadable|vault-token-file|vault-env|vault-cli-missing|vault-cli-not-application|vault-uninitialized|vault-sealed|vault-status|vault-identity|input-empty\(root-token\)|token-form|token-lookup|token-not-root|aborted\(env\)|error\((start|module-logging|args|clipboard|vault|root-token|env|judge)\))'
$GRAMMAR = @{ R = '\Ar1s=(present\(env=(dev|prod), keys=dsn, dsn=(empty|set), version=[1-9][0-9]*\)|STOP env=(dev|prod) ' + $TOK_CELL + '|WAIT vault-unreachable|STOP ' + $TOK_STOP + ')\z' }
function Grammar-Ok { param([string]$Block, [string]$line) $line -cmatch $GRAMMAR[$Block] }
# 끝 줄 바로 위 「창 종료 체크리스트」의 다음 안내(finally 가 끝 줄 갈래로 가른다 — README §4)
function Guide-Want { param([string]$Block, [string]$e) if ($e.StartsWith('r1s=present(', [StringComparison]::Ordinal)) { return '다음 = 끝 줄에 따라' }; '다음 = 바로 위 STOP · WAIT 안내와 블록 README §4 실패 표' }
# 화면 줄 머리 허용 목록(블록이 내는 줄 — 그 밖 머리의 줄은 값 · 길이 · 응답 원문이 새는 길이다)
$LINE_HEADS = @('INFO clipboard-', 'INFO vault CLI: ', 'OK   Vault 도달 ', 'OK   토큰 정책에 root 포함', 'OK   대상 env = ', 'JUDGE kv/', 'WAIT Vault 에 닿지 ', 'STOP ', '이미 root 토큰을 복사했다면 ',
  '레지스트리 값을 읽지 못했거나 ', '창 종료 체크리스트(', 'r1s=', '클립보드를 비우지 못했다', '~/.vault-token 이 생겼다')
$ML_POL = 'HKLM:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging'
$ML_WIN = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging'

# ---------------------------------------------------------------- 가짜 값(실행 중 생성 — 파일에 DSN · 토큰 꼴 리터럴 0 · 꼴은 Sentry DSN 일반 꼴 https://<32 hex>@o<숫자>.ingest.us.<…>/<숫자>)
function Dig { param([string]$seed, [int]$len) $h = [Security.Cryptography.SHA512]::HashData($Utf8.GetBytes("T100-MOCK-$seed")); (-join @($h | ForEach-Object { [string]($_ % 10) })).Substring(0, $len) }
function Hexl { param([string]$seed, [int]$len) ([Convert]::ToHexString([Security.Cryptography.SHA512]::HashData($Utf8.GetBytes("T100-MOCK-$seed")))).ToLowerInvariant().Substring(0, $len) }
$INGEST = '.ingest.us.' + 'sentry' + '.io/'
function New-Dsn { param([string]$s) 'https://' + (Hexl "$s-key" 32) + '@o' + (Dig "$s-org" 7) + $INGEST + (Dig "$s-proj" 7) }
$DSN1 = New-Dsn 'main'
$DSN2 = New-Dsn 'prod'
$DSN3 = New-Dsn 'other'
foreach ($x in @($DSN1, $DSN2, $DSN3)) { if ($x -cnotmatch ('\Ahttps://[0-9a-f]{32}@o[0-9]{7}' + [regex]::Escape($INGEST) + '[0-9]{7}\z') -or $x -cnotmatch '\A[\x21-\x7E]+\z') { throw '하네스 결함: 가짜 DSN 이 꼴이 아니다' } }
if ((SEq $DSN1 $DSN2) -or (SEq $DSN1 $DSN3) -or (SEq $DSN2 $DSN3)) { throw '하네스 결함: 가짜 DSN 이 겹친다' }
$ROOT = 'hvs.MOCK-ROOT-T100-' + ('q' * 16)
$WRONG = 'hvs.MOCK-WRONG-T100-' + ('w' * 16)
$NUL = [string][char]0
$BOM = [string][char]0xFEFF
$FULLAT = [string][char]0xFF20
$IN_DEV = [string[]]@($ROOT, 'dev')
$IN_PROD = [string[]]@($ROOT, 'prod')
function KvD { param($v) $h = [ordered]@{}; $h[$KEY] = $v; $h }
function Dw { param([int]$v) @{ t = 'dword'; v = $v } }
function Qw { param([long]$v) @{ t = 'qword'; v = $v } }

# ---------------------------------------------------------------- 실물 차단 · 자식 PATH · 함정
foreach ($n in 'vault', 'kubectl', 'tofu', 'oci', 'gh') { [IO.File]::WriteAllText((Join-Path $TrapDir "$n.cmd"), "@echo off`r`necho TRAP>`"%~dp0CALLED-$n`"`r`nexit /b 97`r`n", $Utf8) }
$RealDirs = @(Get-Command vault, kubectl, tofu, oci, gh, vault.exe, kubectl.exe, tofu.exe, oci.exe, gh.exe -CommandType Application -All -ErrorAction SilentlyContinue | ForEach-Object { (Split-Path -Parent $_.Source).TrimEnd('\') })
$sep = [IO.Path]::PathSeparator
$ChildPath = (@($TrapDir) + @($env:PATH -split [regex]::Escape($sep) | Where-Object { $dd = $_; if ([string]::IsNullOrEmpty($dd)) { return $false }; foreach ($r in $RealDirs) { if (IEq $dd.TrimEnd('\') $r) { return $false } }; $true })) -join $sep
function Trap-Markers { @(Get-ChildItem -LiteralPath $TrapDir -Filter 'CALLED-*' -ErrorAction SilentlyContinue).Count }

# ---------------------------------------------------------------- SELF-home: 실제 프로필의 .kube(맨 위 항목) · .cloudflared(전부) — 이름 · 수정 시각만(내용을 읽지 않는다)
function Home-Listing {
  $real = [Environment]::GetFolderPath('UserProfile')
  $out = [System.Collections.Generic.List[string]]::new()
  foreach ($dn in '.kube', '.cloudflared') {
    $p = Join-Path $real $dn
    if (-not [IO.Directory]::Exists($p)) { $out.Add("$dn (없음)"); continue }
    $di = [IO.DirectoryInfo]::new($p)
    $out.Add("$dn " + $di.LastWriteTimeUtc.Ticks)
    $opt = [IO.SearchOption]::TopDirectoryOnly; if (SEq $dn '.cloudflared') { $opt = [IO.SearchOption]::AllDirectories }
    foreach ($e in $di.EnumerateFileSystemInfos('*', $opt)) { $out.Add($dn + $e.FullName.Substring($p.Length) + ' ' + $e.LastWriteTimeUtc.Ticks) } }
  $arr = $out.ToArray(); [Array]::Sort($arr, [StringComparer]::Ordinal); , $arr }
$HomeBefore = Home-Listing

# ---------------------------------------------------------------- 실행기
$Results = [System.Collections.ArrayList]::new()
$Listed = [System.Collections.ArrayList]::new()
$global:BGate = @{}
$OnlyPats = @(); if ($Only) { $OnlyPats = @($Only -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
function Selected { param([string]$id) if ($OnlyPats.Count -eq 0) { return $true }; foreach ($p in $OnlyPats) { if ($id -like $p) { return $true } }; $false }
# 단언 설명(실패 줄 ↳ 에 찍히는 글자)은 그 사례의 노출 바늘을 긴 것부터 <바늘> 로 가린다 — 가짜 값이라도 하네스 출력 · 변이 사본 결과 파일에 값 0(-Show 만 예외 · 화면 글자 그대로)
$global:CaseNeedles = $null
function Check { param([string]$name, [bool]$ok, [string]$detail = '', [switch]$Gate)
  $d = [string]$detail
  if ($d.Length -gt 0 -and $null -ne $global:CaseNeedles) { foreach ($nd in $global:CaseNeedles) { if ($d.Contains($nd)) { $d = $d.Replace($nd, '<바늘>') } } }
  [void]$global:CaseChecks.Add([pscustomobject]@{ name = $name; ok = $ok; detail = $d; gate = [bool]$Gate }) }
function Short { param([string]$s, [int]$n = 160) $t = ([string]$s) -replace '\p{Cc}', ' '; if ($t.Length -gt $n) { $t.Substring(0, $n) + '…' } else { $t } }
function Finish-Case { param([string]$id, [string]$group, [string]$desc, [string]$text, [string]$blk = '')
  $bad = @($global:CaseChecks | Where-Object { -not $_.ok })
  [void]$Results.Add([pscustomobject]@{ id = $id; group = $group; blk = $blk; desc = $desc; pass = ($bad.Count -eq 0 -and $global:CaseChecks.Count -gt 0); total = $global:CaseChecks.Count; failed = $bad.Count
      detail = (($bad | Select-Object -First 3 | ForEach-Object { $_.name + $(if ($_.detail) { ' [' + $_.detail + ']' } else { '' }) }) -join ' | ') })
  if ($Show -and $id -like $Show) { Write-Host "---- $id 화면 출력 ----`n$text`n" -ForegroundColor DarkGray } }
function End-Line { param([string]$text) $ls = @($text -split "`n"); for ($i = $ls.Count - 1; $i -ge 0; $i--) { $t = ([string]$ls[$i]).Trim(); if ($t.Length -gt 0) { return $t } }; '' }
# 기본 kv = T075 W-2 뒤 상태(dev · prod 모두 v1 {"dsn": ""} — data-model §8 · vault-unseal.md T075 기록) — 사례가 덮어쓴다
function New-Cfg { param([string]$Block)
  $c = @{ block = $Block; blockPath = (Join-Path $BlockDir $BLOCKS[$Block]); trapDir = $TrapDir; args = @(); inputs = @(); env = @{}; vaultTokenFile = $false
    reg = @{ pol = @{}; usr = @{ EnableClipboardHistory = (Dw 0); ShellHotKeyUsed = (Dw 1); HistoryOldItemsLastCleanupTimestamp = (Qw 133000000000000000) } }
    regThrow = @(); policy = @{}; modLog = @{}; modMissing = @(); coreLog = $false; coreNoSnap = $false; coreMissing = $false
    cfg = @{ system = '{"Microsoft.PowerShell:ExecutionPolicy":"RemoteSigned","WindowsPowerShellCompatibilityModuleDenyList":["PSScheduledJob"]}'; user = $null }
    vaultCmd = 'app'; cluster = $CLUSTER; clusterAbsent = $false; policies = @('default', 'root'); root = $ROOT
    kv = @{}; extraSecrets = @()
    statusSeq = @(); F = @{ status = 'ok'; throw = ''; metaErr = $false; metaGarbage = $false; getErr = $false; getShape = ''; clipFail = $false } }
  Seed-Kv $c $PD (KvD '') 1
  Seed-Kv $c $PP (KvD '') 1
  $c }
function Seed-Kv { param([hashtable]$Cfg, [string]$Path, $Data, [int]$Current = 1, [string]$Deletion = '', [bool]$Destroyed = $false)
  $vers = @{}
  if ($Current -gt 0) { $vers[[string]$Current] = @{ data = $Data; deletion_time = $Deletion; destroyed = $Destroyed } }
  $Cfg['kv'][$Path] = @{ current = $Current; versions = $vers } }
# 모의 kv 정규 글자(키 차례 무관 · JSON 왕복 뒤 — 블록 전 · 뒤 비교: 판정 블록은 kv 를 바꾸지 않는다)
function Canon { param($v)
  if ($null -eq $v) { return 'null' }
  if ($v -is [string]) { return (ConvertTo-Json -InputObject $v -Compress) }
  if ($v -is [System.Collections.IDictionary]) { $ks = [string[]]@($v.Keys | ForEach-Object { [string]$_ }); [Array]::Sort($ks, [StringComparer]::Ordinal); return '{' + ((@($ks | ForEach-Object { (ConvertTo-Json -InputObject $_ -Compress) + ':' + (Canon $v[$_]) })) -join ',') + '}' }
  if ($v -is [System.Collections.IEnumerable]) { return '[' + ((@($v | ForEach-Object { Canon $_ })) -join ',') + ']' }
  ConvertTo-Json -InputObject $v -Compress }
function Canon-Kv { param($kv) if ($null -eq $kv) { return 'null' }; Canon ((ConvertTo-Json -InputObject $kv -Depth 20) | ConvertFrom-Json -AsHashtable) }
# 노출 바늘: 사례가 심은 값 전부(입력 · kv 의 모든 값(배열 · 객체 안 문자열까지) · root · 틀린 토큰 · 사례가 더한 값) — 전체 · base64 · SHA-256 hex(대 · 소문자 · 전체 · 앞 8–16자) ·
#   SHA-256 digest base64 · DSN 은 공개 키(32 hex) · 호스트 부분 · 조직 id · 프로젝트 id 와 공개 키의 8자 조각(문자열 안 어디에 있든) · 그 밖 토큰 꼴 값은 8자 조각
function Add-Needles { param($set, [string]$s)
  if ($s.Length -lt 6) { return }
  [void]$set.Add($s)
  [void]$set.Add([Convert]::ToBase64String($Utf8.GetBytes($s)))
  $dm = [regex]::Match($s, 'https?://([^@/\s]+)@([^/\s]+)/([^/?#\s]+)')
  if ($dm.Success) {
    foreach ($part in @($dm.Groups[1].Value, $dm.Groups[2].Value, $dm.Groups[3].Value)) { if ($part.Length -ge 6) { [void]$set.Add($part) } }
    $k = $dm.Groups[1].Value; for ($i = 0; $i -le $k.Length - 8; $i++) { [void]$set.Add($k.Substring($i, 8)) }
    $om = [regex]::Match($dm.Groups[2].Value, '\Ao([0-9]{6,})\.'); if ($om.Success) { [void]$set.Add($om.Groups[1].Value) } }
  elseif (-not $s.Contains('://') -and $s.Length -gt 8 -and $s -cnotmatch '\A[0-9]+\z') { for ($i = 0; $i -le $s.Length - 8; $i++) { [void]$set.Add($s.Substring($i, 8)) } }
  $dg = [Security.Cryptography.SHA256]::HashData($Utf8.GetBytes($s))
  $hx = [Convert]::ToHexString($dg)
  foreach ($h in @($hx, $hx.ToLowerInvariant())) { [void]$set.Add($h); for ($n = 8; $n -le 16; $n++) { [void]$set.Add($h.Substring(0, $n)) } }
  [void]$set.Add([Convert]::ToBase64String($dg)) }
function Collect-Strings { param($v, $out)
  if ($null -eq $v) { return }
  if ($v -is [string]) { $out.Add($v); return }
  if ($v -is [System.Collections.IDictionary]) { foreach ($k in @($v.Keys)) { Collect-Strings $v[$k] $out }; return }
  if ($v -is [System.Collections.IEnumerable]) { foreach ($x in $v) { Collect-Strings $x $out }; return }
  $out.Add([string]$v) }
function Build-Needles { param([hashtable]$Cfg, [string[]]$Words)
  $vals = [System.Collections.Generic.List[string]]::new()
  foreach ($x in @($Cfg['inputs'])) { $s = [string]$x; if ($s.Trim().Length -ge 6 -and -not ($Words -ccontains $s)) { $vals.Add($s); $vals.Add($s.Trim()) } }
  foreach ($x in @($ROOT, $WRONG)) { $vals.Add($x) }
  foreach ($x in @($Cfg['extraSecrets'])) { $vals.Add([string]$x) }
  foreach ($path in @($Cfg['kv'].Keys)) { foreach ($ver in @($Cfg['kv'][$path]['versions'].Values)) { Collect-Strings $ver['data'] $vals } }
  $set = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
  foreach ($s in $vals) { Add-Needles $set $s; $t = $s.Trim(); if (-not (SEq $t $s)) { Add-Needles $set $t } }
  , @($set) }
function First-Needle { param([string]$text, $needles) if ([string]::IsNullOrEmpty($text)) { return $null }; foreach ($n in @($needles)) { if ($text.Contains($n)) { return $n } }; $null }
function File-Texts { param([string]$dir)
  $sb = [System.Text.StringBuilder]::new()
  if ([IO.Directory]::Exists($dir)) { foreach ($f in [IO.Directory]::EnumerateFiles($dir, '*', [IO.SearchOption]::AllDirectories)) { [void]$sb.AppendLine($f); try { [void]$sb.AppendLine($Utf8.GetString([IO.File]::ReadAllBytes($f))) } catch { [void]$sb.AppendLine('(읽기 실패)') } } }
  $sb.ToString() }
function Ev { @($global:R['events']) | ForEach-Object { [string]$_ } }
function Ev-First { param([string]$prefix, [int]$from = 0) $e = @(Ev); for ($i = [Math]::Max(0, $from); $i -lt $e.Count; $i++) { if ($e[$i].StartsWith($prefix, [StringComparison]::Ordinal)) { return $i } }; -1 }
function Ev-Last { param([string]$prefix) $e = @(Ev); for ($i = $e.Count - 1; $i -ge 0; $i--) { if ($e[$i].StartsWith($prefix, [StringComparison]::Ordinal)) { return $i } }; -1 }
function Ev-Count { param([string]$prefix) @(Ev | Where-Object { $_.StartsWith($prefix, [StringComparison]::Ordinal) }).Count }
# 자식 1회(사례 픽스처 · 격리 env) — 결과 · kv-out 을 읽어 돌려준다
function Invoke-ChildCase { param([string]$CaseDir, [hashtable]$Cfg)
  $ctl = Join-Path $CaseDir 'ctl'
  $homeDir = Join-Path $CaseDir 'home'
  $dirs = [ordered]@{ ctl = $ctl; home = $homeDir; roam = (Join-Path $homeDir 'AppData\Roaming'); local = (Join-Path $homeDir 'AppData\Local'); temp = (Join-Path $homeDir 'AppData\Local\Temp'); one = (Join-Path $homeDir 'OneDrive') }
  foreach ($d in $dirs.Values) { [void][IO.Directory]::CreateDirectory($d) }
  if ($Cfg['vaultTokenFile']) { [IO.File]::WriteAllText((Join-Path $homeDir '.vault-token'), 'mock-vault-token-file-not-a-token', $Utf8) }
  [IO.File]::WriteAllText((Join-Path $ctl 'case.json'), (ConvertTo-Json -InputObject $Cfg -Depth 20), $Utf8)
  $psi = [Diagnostics.ProcessStartInfo]::new($PwshPath)
  foreach ($x in @('-NoProfile', '-NonInteractive', '-File', $SelfPath, '-Child', $ctl)) { $psi.ArgumentList.Add($x) }
  $psi.UseShellExecute = $false
  $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
  $psi.StandardOutputEncoding = $Utf8; $psi.StandardErrorEncoding = $Utf8
  $psi.WorkingDirectory = $homeDir
  # 자식 env = 허용 목록으로 새로 만든다(실행자 env 를 물려받지 않는다): 시스템 이름(부모 값) + 아래 하네스 값 + 사례 env 만
  $ed = $psi.Environment
  $ed.Clear()
  foreach ($k in $ChildEnvBase.Keys) { $ed[[string]$k] = [string]$ChildEnvBase[$k] }
  $ed['POWERSHELL_TELEMETRY_OPTOUT'] = '1'; $ed['POWERSHELL_UPDATECHECK'] = 'Off'
  $ed['HOME'] = $homeDir; $ed['USERPROFILE'] = $homeDir; $ed['HOMEDRIVE'] = $homeDir.Substring(0, 2); $ed['HOMEPATH'] = $homeDir.Substring(2)
  $ed['APPDATA'] = $dirs['roam']; $ed['LOCALAPPDATA'] = $dirs['local']; $ed['TEMP'] = $dirs['temp']; $ed['TMP'] = $dirs['temp']
  $ed['OneDrive'] = $dirs['one']; $ed['OneDriveConsumer'] = $dirs['one']; $ed['OneDriveCommercial'] = $dirs['one']
  $ed['KUBECONFIG'] = Join-Path $CaseDir 'no-such-kubeconfig'
  $ed['PATH'] = $ChildPath
  $ed['PSModulePath'] = Join-Path $PSHOME 'Modules'
  foreach ($k in @($Cfg['env'].Keys)) { $ed[[string]$k] = [string]$Cfg['env'][$k] }
  $p = [Diagnostics.Process]::Start($psi)
  $p.StandardInput.Close()
  $to = $p.StandardOutput.ReadToEndAsync(); $te = $p.StandardError.ReadToEndAsync()
  $timedOut = -not $p.WaitForExit(90000)
  if ($timedOut) { try { $p.Kill($true) } catch { }; [void]$p.WaitForExit(5000) }
  $res = $null; $kvo = $null
  $rp = Join-Path $ctl 'result.json'; $kp = Join-Path $ctl 'kv-out.json'
  if ([IO.File]::Exists($rp)) { $res = [IO.File]::ReadAllText($rp, $Utf8) | ConvertFrom-Json -AsHashtable }
  if ([IO.File]::Exists($kp)) { $kvo = [IO.File]::ReadAllText($kp, $Utf8) | ConvertFrom-Json -AsHashtable }
  @{ exit = $(if ($timedOut) { -1 } else { $p.ExitCode }); timedOut = $timedOut; stdout = [string]$to.Result; stderr = [string]$te.Result; result = $res; kvOut = $kvo; home = $homeDir } }
# 런타임 사례 1개 — 공통 사후 조건(격리 · 노출 0 · 위반 0 · 함정 0 · 차례 골격 · 끝 줄 문법 · 다음 안내 · 줄 머리 · 쓰기 0 …)은 모든 사례에서 돈다
#   -EnvSel = 이 사례가 대상 env 정지점에서 고르는 env(dev | prod · 비우면 「kv 호출 0」을 본다 — 정지점 전에 멈추거나 그 밖 입력으로 중단)
function Invoke-Case {
  param([string]$Id, [string]$Desc, [string]$Block, [string]$Group, [scriptblock]$Setup = $null, [string[]]$Inputs = @(), [hashtable]$Env = @{}, [string[]]$BlockArgs = @(),
    [string]$End = '', [string]$EndLike = '', [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [int]$Left = 0, [string[]]$Words = @(), [string]$EnvSel = '',
    [switch]$NoVault, [switch]$NoSecure, [switch]$ClipFirst, [switch]$Throws)
  $global:CaseChecks = [System.Collections.ArrayList]::new()
  $global:CaseNeedles = $null
  $global:R = $null; $global:KvOut = $null
  if ($global:BGate.ContainsKey($Block) -and $global:BGate[$Block]) {
    Check "정적 관문 통과(블록 $($BLOCKS[$Block]))" $false ([string]$global:BGate[$Block])
    Finish-Case $Id $Group $Desc '(정적 관문 FAIL — 실행하지 않았다)' $Block
    return }
  $C = New-Cfg $Block
  $C['inputs'] = @($Inputs); $C['env'] = $Env; $C['args'] = @($BlockArgs)
  if ($Setup) { try { & $Setup } catch { Check 'setup 실행' $false ([string]$_.Exception.Message) } }
  $global:CaseCfg = $C
  $kvIn = Canon-Kv $C['kv']
  $allWords = @($ENV_WORDS) + @($Words)
  # 노출 바늘은 자식을 띄우기 전에 만든다 — env 면은 자식이 이 바늘로 자기 안에서 대조한다(case.json 에는 가짜 값과 그 파생만 — 실행자 env 0)
  $needles = Build-Needles $C $allWords
  $C['needles'] = @($needles)
  $global:CaseNeedles = @($needles | Sort-Object -Property Length -Descending)
  $caseDir = Join-Path $RunDir ($Id -replace '[^A-Za-z0-9._-]', '_')
  $trap0 = Trap-Markers
  $x = Invoke-ChildCase $caseDir $C
  $global:R = $x['result']; $global:KvOut = $x['kvOut']
  Check '자식 프로세스 정상 종료(시간 초과 0 · exit 0 · result.json)' (-not $x['timedOut'] -and $x['exit'] -eq 0 -and $null -ne $global:R) "exit=$($x['exit']) · timeout=$($x['timedOut']) · stderr=$(Short $x['stderr'])"
  if ($null -eq $global:R) { Finish-Case $Id $Group $Desc ([string]$x['stdout'] + "`n" + [string]$x['stderr']) $Block; return }
  Check '자식 가드(모의 함수 · 실물 실행 파일 0)' ([string]::IsNullOrEmpty([string]$global:R['guard'])) ([string]$global:R['guard'])
  $homeDir = [string]$x['home']
  $isoBad = @(); foreach ($k in @($global:R['iso'].Keys)) { if (-not ([string]$global:R['iso'][$k]).StartsWith($homeDir, [StringComparison]::OrdinalIgnoreCase)) { $isoBad += $k } }
  Check '홈 격리: 자식 HOME · USERPROFILE · APPDATA · LOCALAPPDATA · TEMP · TMP · 임시 경로 · $PROFILE · OneDrive* = 사례 픽스처 홈 아래' ($isoBad.Count -eq 0 -and @($global:R['iso'].Keys).Count -ge 8) ($isoBad -join ', ')
  $tok = @(Ev | Where-Object { $_.StartsWith('fs:vault-token:', [StringComparison]::Ordinal) })
  if ($tok.Count -gt 0) { Check '홈 격리: ~/.vault-token 확인 경로 = 픽스처 홈' (@($tok | Where-Object { -not $_.Substring(15).StartsWith($homeDir, [StringComparison]::OrdinalIgnoreCase) }).Count -eq 0) }
  $allowN = @($ChildEnvAllowNames) + @(@($Env.Keys) | ForEach-Object { [string]$_ })
  $envX = @(); foreach ($ph in 'envNames0', 'envNames1') { foreach ($nm in @($global:R[$ph])) { if (-not ($allowN -contains [string]$nm)) { $envX += "$ph`:$nm" } } }
  Check '자식 env 이름 ⊆ 허용 목록 ∪ 사례 env(블록 전 · 뒤 — 실행자 env 를 물려받지 않는다)' ($envX.Count -eq 0 -and @($global:R['envNames0']).Count -gt 0) "밖 이름 $($envX.Count)개 — $(Short (($envX | Select-Object -First 3) -join ', ') 120)"
  $items = @($global:R['items'])
  $text = (@($items | ForEach-Object { [string]$_['s'] }) -join "`n")
  $endLine = End-Line $text
  if ($End) { Check "끝 줄 = $End" (SEq $endLine $End) "실제 '$endLine'" }
  if ($EndLike) { Check "끝 줄 ~ $EndLike" ($endLine -cmatch $EndLike) "실제 '$endLine'" }
  Check '끝 줄 문법(정상 꼴 · 판정 STOP 꼴 · 그 전 단계 닫힌 목록 — README §4)' (Grammar-Ok $Block $endLine) "실제 '$endLine'"
  $em = [regex]::Match($endLine, '\Ar1s=(?:present\(env=|STOP env=)(dev|prod)')
  if ($em.Success) { Check "끝 줄의 env = 대상 env 정지점에서 고른 env($(if ($EnvSel) { $EnvSel } else { '고르지 않음' }))" (SEq $em.Groups[1].Value $EnvSel) "끝 줄 env=$($em.Groups[1].Value)" }
  $nz = @($text -split "`n" | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_.Length -gt 0 })
  $guide = if ($nz.Count -ge 2) { [string]$nz[$nz.Count - 2] } else { '' }
  $gWant = Guide-Want $Block $endLine
  Check "끝 줄 바로 위 = 창 종료 체크리스트 · 「$gWant」(finally 가 끝 줄 갈래로 가른다)" ($guide.StartsWith('창 종료 체크리스트', [StringComparison]::Ordinal) -and $guide.Contains($gWant)) (Short $guide 120)
  $badHead = @($nz | Where-Object { $l = $_; @($LINE_HEADS | Where-Object { $l.StartsWith($_, [StringComparison]::Ordinal) }).Count -eq 0 })
  Check '화면 줄 머리 허용 목록(INFO clipboard- · INFO vault CLI · OK 세 줄 · JUDGE kv/ · WAIT Vault · STOP · 클립보드 안내 둘 · 창 종료 체크리스트 · 끝 줄 · 경고 둘 — 그 밖 줄 0)' ($badHead.Count -eq 0) (Short (($badHead | Select-Object -First 2) -join ' / ') 100)
  # 정상 끝 줄: 대상 env OK 줄 · JUDGE 줄이 정확히 한 번씩 · 그 글자 그대로(값 · 해시 · 길이를 덧붙이면 빨강)
  $pm = [regex]::Match($endLine, '\Ar1s=present\(env=(dev|prod), keys=dsn, dsn=(empty|set), version=([0-9]+)\)\z')
  if ($pm.Success) {
    $pth = [string]$PATHS[$pm.Groups[1].Value]
    $wantOk = $ENV_OK_FMT -f $pm.Groups[1].Value, $pth
    $wantJ = $JUDGE_FMT -f $pth, $pm.Groups[3].Value, $pm.Groups[2].Value
    Check "정상: 「$wantOk」 정확히 1줄" (@($nz | Where-Object { SEq $_ $wantOk }).Count -eq 1 -and @($nz | Where-Object { $_.StartsWith('OK   대상 env = ', [StringComparison]::Ordinal) }).Count -eq 1)
    Check '정상: JUDGE 줄 = 경로 · 판 · 분류만(글자 그대로 정확히 1줄)' (@($nz | Where-Object { SEq $_ $wantJ }).Count -eq 1 -and @($nz | Where-Object { $_.StartsWith('JUDGE ', [StringComparison]::Ordinal) }).Count -eq 1) (Short $wantJ 100) }
  if ($Throws) { Check '예외 1(모의가 던진 예상 밖 예외 — finally 가 끝 줄을 먼저 낸다 · catch 0)' ([bool]$global:R['threw'] -and ([string]$global:R['errMsg']).StartsWith('하네스 모의: 예상 밖 예외', [StringComparison]::Ordinal)) ([string]$global:R['errMsg']) }
  else { Check '예외 0(모든 갈래가 끝 줄로 끝난다)' (-not [bool]$global:R['threw']) (Short ([string]$global:R['errMsg'])) }
  foreach ($w in $Want) { Check "want: $w" $text.Contains($w) }
  foreach ($w in $NotWant) { Check "notwant: $w" (-not $text.Contains($w)) }
  # ---- 노출 0(심은 값 — 화면 · 자식 stdout/stderr · 프롬프트 · argv · 클립보드 · $Error · 사건 · 호출 시점 env · 블록 뒤 env · 바뀐 전역 · 픽스처 홈 파일)
  $envAtHit = @(@($global:R['envAt']) | Where-Object { [int]$_['hit'] -gt 0 })
  Check '노출 0: 모의 호출 시점 env(VAULT_TOKEN · 사례 env 밖 — 자식 안에서 대조)' ($envAtHit.Count -eq 0) $(if ($envAtHit.Count) { "바늘(길이 $($envAtHit[0]['hit'])) 발견 · 시점 $($envAtHit[0]['who'])" } else { '' })
  Check '노출 0: 블록 뒤 env(VAULT_TOKEN · 사례 env 밖 — 자식 안에서 대조)' ([int]$global:R['envHit'] -eq 0) $(if ([int]$global:R['envHit']) { "바늘(길이 $($global:R['envHit'])) 발견" } else { '' })
  $surfaces = [ordered]@{
    '화면(모든 스트림)' = $text
    '자식 stdout · stderr' = ([string]$x['stdout'] + "`n" + [string]$x['stderr'])
    '프롬프트' = (@($global:R['prompts']) -join "`n")
    'argv(vault 모의 호출)' = (@($global:R['argv']) -join "`n")
    'Set-Clipboard 값' = (@($global:R['clip']) -join "`n")
    '$Error · 예외 글자' = ([string]$global:R['errText'] + "`n" + [string]$global:R['errFull'])
    '사건 · 위반 기록' = ((@($global:R['events']) + @($global:R['viol'])) -join "`n")
    '바뀐 전역 변수' = [string]$global:R['globalsText']
    '파일(픽스처 홈 아래 전부)' = (File-Texts $homeDir) }
  foreach ($sn in $surfaces.Keys) { $hit = First-Needle ([string]$surfaces[$sn]) $needles; Check "노출 0: $sn" ($null -eq $hit) $(if ($null -ne $hit) { "바늘(길이 $($hit.Length)) 발견" } else { '' }) }
  Check '화면에 제어 문자 0(LF 밖 — 응답 문자열은 ? 로 바꿔 낸다)' (-not ($text -cmatch '[\p{Cc}-[\n]]'))
  Check '$Error 에 블록이 남긴 기록 0(finally 가 이 실행분을 지운다)' ([int]$global:R['errLeft'] -eq 0) "남은 기록 $($global:R['errLeft'])"
  $errItems = @($items | Where-Object { SEq $_['t'] 'ErrorRecord' })
  Check '화면에 오류 레코드 0(vault stderr 를 그대로 내보내지 않는다 — 입력이 섞일 수 있는 원문)' ($errItems.Count -eq 0) $(if ($errItems.Count) { Short ([string]$errItems[0]['s']) 80 } else { '' })
  # ---- 순서: 첫 동작 = Set-PSDebug -Off · 모듈 로깅 확인 → 값이 오가는 동작 · 보안 입력 바로 다음 = 클립보드 비움 · 클립보드 점검 → 보안 입력 · Vault
  $e = @(Ev)
  Check '첫 동작 = Set-PSDebug -Off 1회' ($e.Count -gt 0 -and (SEq $e[0] 'psdebug:off') -and (Ev-Count 'psdebug:off') -eq 1) $(if ($e.Count) { "첫 사건 $($e[0])" } else { '사건 0' })
  $iVal = -1; foreach ($pfx in 'vault:', 'read:', 'cmd:resolve:vault') { $j = Ev-First $pfx; if ($j -ge 0 -and ($iVal -lt 0 -or $j -lt $iVal)) { $iVal = $j } }
  if ($iVal -ge 0) {
    $iPol = Ev-First 'reg:policy:'; $iMod = Ev-First 'mod:get'; $iCore = Ev-First 'mod:core'; $iCs = Ev-First 'cfg:test:system'; $iCu = Ev-First 'cfg:test:user'
    Check '모듈 로깅 4키 · 실효 확인(모듈 · Core 스냅인 · 설정 파일 둘)이 값이 오가는 첫 동작보다 먼저' ($iPol -ge 0 -and $iPol -lt $iVal -and $iMod -ge 0 -and $iMod -lt $iVal -and $iCore -ge 0 -and $iCore -lt $iVal -and $iCs -ge 0 -and $iCs -lt $iVal -and $iCu -ge 0 -and $iCu -lt $iVal) "정책 $iPol · mod $iMod · core $iCore · cfg $iCs/$iCu · 첫 값 동작 $iVal" }
  $badClip = @(); for ($i = 0; $i -lt $e.Count; $i++) { if ((SEq $e[$i] 'read:secure') -and -not ((($i + 1) -lt $e.Count) -and $e[$i + 1].StartsWith('clip:set:null', [StringComparison]::Ordinal))) { $badClip += $i } }
  Check '보안 입력 바로 다음 동작 = 클립보드 비움(붙여 넣을 때마다)' ($badClip.Count -eq 0) "어긋난 사건 위치 $($badClip -join ',')"
  # finally 의 클립보드 비움(T099 W-30 꼴을 모든 런타임 사례로 — 리뷰 2026-12-17): 마지막 clip:set:null 이 마지막 입력(read:) · vault 호출(vault:) 사건보다 뒤.
  #   대상 env 칸에 비밀을 다시 붙인 경우 · root 토큰을 미리 복사해 둔 채 root 토큰 전에 끝난 경우 · 아무것도 묻기 전에 끝난 경우를 비우는 곳은 finally 하나다(비움이 없으면 -1 → 빨강)
  $iClipL = Ev-Last 'clip:set:null'; $iIoL = [Math]::Max((Ev-Last 'read:'), (Ev-Last 'vault:'))
  Check 'finally 의 클립보드 비움: 마지막 clip:set:null 이 마지막 입력 · vault 사건보다 뒤(입력 · Vault 전에 끝난 사례도 비움 1회 이상)' ($iClipL -gt $iIoL) "마지막 비움 $iClipL · 마지막 입력 · vault $iIoL"
  if ($ClipFirst) { $iReg = Ev-First 'reg:clip:'; $iV = Ev-First 'vault:'; $iS = Ev-First 'read:'
    Check '클립보드 점검이 첫 입력 · Vault 호출보다 먼저' ($iReg -ge 0 -and ($iV -lt 0 -or $iReg -lt $iV) -and ($iS -lt 0 -or $iReg -lt $iS)) "reg $iReg · vault $iV · 입력 $iS" }
  # ---- T100 차례 골격(vault · 입력 사건만 이어 붙여 정규식 하나로): version → status(1–2) → root 토큰(보안 입력) → token lookup → 대상 env(가려진 입력) → 고른 env 경로 metadata get → kv get
  $sk = (@($e | Where-Object { $_.StartsWith('vault:', [StringComparison]::Ordinal) -or $_.StartsWith('read:', [StringComparison]::Ordinal) })) -join ','
  $pRe = if ($EnvSel) { [regex]::Escape([string]$PATHS[$EnvSel]) } else { '(?!)' }
  $skRe = '\A(vault:version(,vault:status){1,2}(,read:secure(,vault:token-lookup(,read:plain(,vault:meta-get:' + $pRe + '(,vault:kv-get:' + $pRe + ')?)?)?)?)?)?\z'
  Check "사건 차례 골격 = version → status(1–2) → root 토큰(보안 입력) → token lookup → 대상 env(가려진 입력) → $(if ($EnvSel) { "$EnvSel 경로" } else { 'kv 0' })의 metadata get → kv get(그 밖 vault 호출 · 입력 · 다른 env 경로 · 재시도 0)" ($sk -cmatch $skRe) (Short $sk 160)
  $badArgv = @(@($global:R['argv']) | ForEach-Object { @(([string]$_) -split ' ') } | Where-Object { ($_.StartsWith('kv/', [StringComparison]::Ordinal) -or $_.StartsWith('sys/', [StringComparison]::Ordinal)) -and -not ($EnvSel -and (SEq $_ $PATHS[$EnvSel])) })
  Check "vault argv 의 kv/ · sys/ 경로 = $(if ($EnvSel) { "고른 env 경로 $($PATHS[$EnvSel]) 하나" } else { '0' })(다른 env 경로 0)" ($badArgv.Count -eq 0) (Short ($badArgv -join ', ') 120)
  # ---- 입력 종류(프롬프트로 가른다): root 토큰 = -AsSecureString · 대상 env = -MaskInput(보안 입력 아님 — 단어 비교) · 그 밖 프롬프트 0
  $reads = @($global:R['reads'])
  $badKind = @()
  foreach ($rd in $reads) {
    $pp = [string]$rd['prompt']
    if ($pp.StartsWith($ROOT_HEAD, [StringComparison]::Ordinal)) { if (-not [bool]$rd['secure']) { $badKind += 'root 토큰(보안 입력 아님)' } }
    elseif ($pp.StartsWith($ENV_HEAD, [StringComparison]::Ordinal)) {
      if (-not [bool]$rd['masked'] -or [bool]$rd['secure']) { $badKind += '대상 env(가려진 단어 입력 아님)' }
      $miss = @($ENV_NEED | Where-Object { -not $pp.Contains($_) }); if ($miss.Count) { $badKind += "대상 env 프롬프트 글자(없음: $($miss -join ' · '))" } }
    else { $badKind += "그 밖 프롬프트($(Short $pp 40))" } }
  Check '입력 = root 토큰(-AsSecureString) · 대상 env(-MaskInput · 프롬프트가 가려짐 · 대소문자 · 중단 · dev 먼저 · 경로 하나를 말한다)뿐' ($badKind.Count -eq 0) ($badKind -join ', ')
  Check '입력마다 사례가 준 값이 있었다(블록이 더 묻지 않았다)' (@($reads | Where-Object { -not [bool]$_['had'] }).Count -eq 0)
  Check "남은 입력 = $Left(정지점 누락 · 초과 없음)" ([int]$global:R['inputsLeft'] -eq $Left) "남은 입력 $($global:R['inputsLeft'])"
  # ---- 위생: 위반 0 · 함정 0 · 성공 스트림 0 · 클립보드 쓰기 · env 정리 · 쓰기 0
  Check '위반 0(허용 목록 밖 호출 · 인자 꼴 · 쓰기 · LIST · 정책 · 레지스트리 · 파일 쓰기 · 비지 않은 클립보드 …)' (@($global:R['viol']).Count -eq 0) $(if (@($global:R['viol']).Count) { Short ([string]@($global:R['viol'])[0]) } else { '' })
  Check '함정 표식 0(실물 vault · kubectl · tofu · oci · gh 실행 파일이 불리지 않았다)' ((Trap-Markers) -eq $trap0)
  $succ = @($items | Where-Object { @('InformationRecord', 'WarningRecord', 'ErrorRecord', 'VerboseRecord', 'DebugRecord') -notcontains [string]$_['t'] })
  Check '성공 스트림 0(출력은 Write-Host/Write-Warning 뿐)' ($succ.Count -eq 0) "성공 스트림 $($succ.Count)개 — $(Short (@($succ | ForEach-Object { [string]$_['s'] }) -join ' / ') 80)"
  Check 'Set-Clipboard 는 빈 값(비움)만' (@($global:R['clip'] | Where-Object { ([string]$_).Length -gt 0 }).Count -eq 0)
  foreach ($vn in 'VAULT_TOKEN', 'VAULT_ADDR', 'VAULT_MAX_RETRIES') {
    $st = [string]$global:R['vaultEnv'][$vn]
    if ($Env.ContainsKey($vn)) { Check "env: 시작 전 $vn 은 블록이 건드리지 않는다" (SEq $st 'same') $st }
    else { Check "env: 블록이 만든 $vn 없음(finally 가 지운다)" (SEq $st 'absent') $st } }
  $rtBad = @(@($global:R['retry']) | Where-Object { -not (SEq $_['retries'] '(absent)') } | ForEach-Object { [string]$_['cmd'] + '=' + [string]$_['retries'] })
  Check 'VAULT_MAX_RETRIES: 모든 vault 호출에서 없음(판정 블록은 재전송 설정을 건드리지 않는다)' ($rtBad.Count -eq 0) (Short ($rtBad -join ', ') 120)
  Check '판정 블록: 모의 kv 전후 같음 · vault:other 0(쓰기 · LIST · 정책 0)' ((SEq (Canon-Kv $global:KvOut) $kvIn) -and (Ev-First 'vault:other:') -lt 0)
  if ($NoVault) { Check 'Vault 호출 0(vault CLI 사건 0)' ((Ev-First 'vault:') -lt 0) $(if ((Ev-First 'vault:') -ge 0) { $e[(Ev-First 'vault:')] } else { '' }) }
  if ($NoSecure) { Check '보안 입력 0(root 토큰 정지점까지 가지 않았다)' ((Ev-First 'read:secure') -lt 0) }
  $rootRead = -1; for ($i = 0; $i -lt $reads.Count; $i++) { if ([bool]$reads[$i]['secure'] -and ([string]$reads[$i]['prompt']).StartsWith($ROOT_HEAD, [StringComparison]::Ordinal)) { $rootRead = $i; break } }
  if ($rootRead -ge 0) {
    $iInfo = -1; for ($i = 0; $i -lt $items.Count; $i++) { if (([string]$items[$i]['s']).StartsWith('INFO vault CLI: ', [StringComparison]::Ordinal)) { $iInfo = $i; break } }
    $iOkV = -1; for ($i = 0; $i -lt $items.Count; $i++) { if (([string]$items[$i]['s']).StartsWith('OK   Vault 도달 ', [StringComparison]::Ordinal)) { $iOkV = $i; break } }
    Check '순서: INFO vault CLI 줄 · Vault 도달 · 신원 확인(OK 줄)이 root 토큰 프롬프트보다 먼저' ($iInfo -ge 0 -and $iInfo -lt [int]$reads[$rootRead]['items'] -and $iOkV -ge 0 -and $iOkV -lt [int]$reads[$rootRead]['items']) "INFO 순번 $iInfo · OK 순번 $iOkV · 프롬프트 시점 출력 수 $($reads[$rootRead]['items'])" }
  if ($Post) { try { & $Post } catch { Check 'post 단언 실행(예외 없음)' $false ([string]$_.Exception.Message) } }
  Finish-Case $Id $Group $Desc $text $Block }
function Run-Case {
  param([string]$Id, [string]$Desc, [string]$Block = 'R', [string]$Group = '', [scriptblock]$Setup = $null, [string[]]$Inputs = @(), [hashtable]$Env = @{}, [string[]]$BlockArgs = @(),
    [string]$End = '', [string]$EndLike = '', [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [int]$Left = 0, [string[]]$Words = @(), [string]$EnvSel = '',
    [switch]$NoVault, [switch]$NoSecure, [switch]$ClipFirst, [switch]$Throws)
  if (-not (Selected $Id)) { return }
  if (-not $Group) { $Group = $Block }
  if ($List) { [void]$Listed.Add("$Id  [$Group]  $Desc"); return }
  Invoke-Case -Id $Id -Desc $Desc -Block $Block -Group $Group -Setup $Setup -Inputs $Inputs -Env $Env -BlockArgs $BlockArgs -End $End -EndLike $EndLike -Want $Want -NotWant $NotWant -Post $Post -Left $Left -Words $Words `
    -EnvSel $EnvSel -NoVault:$NoVault -NoSecure:$NoSecure -ClipFirst:$ClipFirst -Throws:$Throws }

# ---------------------------------------------------------------- 정적 관문 · 구조(블록을 실행하지 않는다 — 런타임 사례보다 먼저 · 관문이 FAIL 이면 그 블록의 런타임 사례를 돌리지 않는다)
$CmdBase = @('Read-Host', 'Write-Host', 'Write-Warning', 'Set-Clipboard', 'Get-ItemProperty', 'Get-ItemPropertyValue', 'Test-Path', 'Get-ChildItem', 'Remove-Item', 'Remove-Variable', 'Get-Command',
  'ConvertFrom-Json', 'ConvertFrom-SecureString', 'Where-Object', 'ForEach-Object', 'Set-StrictMode', 'Set-PSDebug', 'Import-Module', 'Get-Module', 'Get-Content', 'Split-Path', 'Join-Path', 'Start-Sleep', 'vault')
# 정적 .NET 호출 허용 목록(R 은 해시 · 인코딩을 만들지 않는다 — Convert · SHA256 · Encoding 정적 호출 0 · 금지 형에 Cryptography · Encoding 을 더했다)
$TypeStatic = @('string', 'System.String', 'StringComparison', 'System.StringComparison', 'object', 'System.Object')
$TypeBanned = '(?i)\bIO\.|Diagnostics|\bNet\.|Environment|Reflection|InteropServices|Windows\.Forms|Console|Microsoft\.Win32|Registry|Runspace|ScriptBlock|Threading|Process|WebClient|Http|Cryptography|Encoding'
# vault 호출 꼴(vault 뒤 요소 글자 그대로 · 각 정확히 1곳 — 판정 블록의 다섯 호출)
$VFull = @('version', 'status -format=json', 'token lookup -format=json', 'kv metadata get -format=json $path', 'kv get -format=json $path')
$FinHead = @('if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN', 'if ($addrOwned) { Remove-Item Env:VAULT_ADDR')
$StaticCfg = @{ R = @{ Cmds = $CmdBase; Reads = 2; Owners = @('readSecret', 'pickEnv'); EnvSet = @('VAULT_ADDR', 'VAULT_TOKEN'); FinHead = $FinHead } }
# 바이트 사본(AST 로 뽑은 스크립트블록 글자의 sha256 대조 — 한 곳만 바뀌어도 빨강): T080 R 의 작은 도구 · 보안 입력 · 클립보드 점검 · kv 상태 판정 · 키 셋 비교
$CopyMap = [ordered]@{ R = [ordered]@{ T080R = @('eq', 'has', 'prop', 'parseJson', 'clean', 'firstErr', 'tilde', 'readSecret', 'clipCheck', 'state', 'sameSet') } }
$CopySrc = @{ T080R = (Join-Path $T080Dir 'r1-kv-judge.ps1') }
$T099R = Join-Path $T099Dir 'r1-gx-kv-judge.ps1'
function Sb-Sha { param($t) if ($null -eq $t) { return '' }; ([Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($Utf8.GetBytes([string]$t)))).ToLowerInvariant() }
function Var-Name { param($n) $u = [string]$n.VariablePath.UserPath; $i = $u.LastIndexOf(':'); if ($i -ge 0) { $u.Substring($i + 1) } else { $u } }
function Is-Member { param($node, $expr, [string]$name, [bool]$invoke)
  if ($null -eq $node -or $node -isnot [System.Management.Automation.Language.MemberExpressionAst] -or $node.Static) { return $false }
  if (-not [object]::ReferenceEquals($node.Expression, $expr)) { return $false }
  if (-not (SEq $node.Member.Extent.Text $name)) { return $false }
  $isInv = $node -is [System.Management.Automation.Language.InvokeMemberExpressionAst]
  if ($invoke -ne $isInv) { return $false }
  if ($isInv -and $null -ne $node.Arguments -and $node.Arguments.Count -gt 0) { return $false }
  $true }
function Is-FlushStmt { param($s)
  if ($s -isnot [System.Management.Automation.Language.PipelineAst] -or $s.PipelineElements.Count -ne 1) { return $false }
  $ce = $s.PipelineElements[0]
  if ($ce -isnot [System.Management.Automation.Language.CommandExpressionAst]) { return $false }
  $m3 = $ce.Expression; if ($m3 -isnot [System.Management.Automation.Language.InvokeMemberExpressionAst]) { return $false }
  $m2 = $m3.Expression; if ($m2 -isnot [System.Management.Automation.Language.MemberExpressionAst]) { return $false }
  $m1 = $m2.Expression; if ($m1 -isnot [System.Management.Automation.Language.MemberExpressionAst]) { return $false }
  $v = $m1.Expression
  ($v -is [System.Management.Automation.Language.VariableExpressionAst]) -and (IEq (Var-Name $v) 'Host') -and (Is-Member $m1 $v 'UI' $false) -and (Is-Member $m2 $m1 'RawUI' $false) -and (Is-Member $m3 $m2 'FlushInputBuffer' $true) }
function Is-FlushOrTry { param($s) if (Is-FlushStmt $s) { return $true }; ($s -is [System.Management.Automation.Language.TryStatementAst]) -and $s.Body.Statements.Count -eq 1 -and (Is-FlushStmt $s.Body.Statements[0]) }
function Find-Inner { param($ast)
  $stmts = $ast.EndBlock.Statements
  if ($stmts.Count -ne 1 -or $null -ne $ast.BeginBlock -or $null -ne $ast.ProcessBlock -or $null -ne $ast.ParamBlock) { return $null }
  if ($stmts[0] -isnot [System.Management.Automation.Language.PipelineAst] -or $stmts[0].PipelineElements.Count -ne 1) { return $null }
  $c = $stmts[0].PipelineElements[0]
  if ($c -is [System.Management.Automation.Language.CommandAst] -and $c.InvocationOperator -eq [System.Management.Automation.Language.TokenKind]::Ampersand -and $c.CommandElements.Count -eq 1 -and $c.CommandElements[0] -is [System.Management.Automation.Language.ScriptBlockExpressionAst]) { return $c.CommandElements[0].ScriptBlock }
  $null }
function Sb-Names { param($ast) @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and $n.Right -is [System.Management.Automation.Language.CommandExpressionAst] -and $n.Right.Expression -is [System.Management.Automation.Language.ScriptBlockExpressionAst] }, $true) | ForEach-Object { Var-Name $_.Left }) }
function Get-SbText { param($ast, [string]$name)
  $as = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and (SEq (Var-Name $n.Left) $name) -and $n.Right -is [System.Management.Automation.Language.CommandExpressionAst] -and $n.Right.Expression -is [System.Management.Automation.Language.ScriptBlockExpressionAst] }, $true))
  if ($as.Count -ne 1) { return $null }
  $as[0].Right.Extent.Text }
function Bad-Cmds { param($ast, [string[]]$allowed, [string[]]$helpers, $inner)
  $bad = @()
  foreach ($c in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true)) {
    if ($c.InvocationOperator -eq [System.Management.Automation.Language.TokenKind]::Dot) { $bad += "L$($c.Extent.StartLineNumber) dot-source"; continue }
    $nm = $c.GetCommandName()
    if ($null -ne $nm) { if (-not (@($allowed | Where-Object { IEq $_ $nm }).Count)) { $bad += "L$($c.Extent.StartLineNumber) $nm" }; continue }
    $first = $c.CommandElements[0]
    if ($first -is [System.Management.Automation.Language.ScriptBlockExpressionAst] -and [object]::ReferenceEquals($first.ScriptBlock, $inner)) { continue }
    if ($first -is [System.Management.Automation.Language.VariableExpressionAst] -and (@($helpers) -ccontains $first.VariablePath.UserPath)) { continue }
    $bad += "L$($c.Extent.StartLineNumber) & $($first.Extent.Text)" }
  , $bad }
function Bad-Types { param($ast)
  $bad = @()
  foreach ($m in $ast.FindAll({ param($n) ($n -is [System.Management.Automation.Language.MemberExpressionAst]) -and $n.Static -and $n.Expression -is [System.Management.Automation.Language.TypeExpressionAst] }, $true)) {
    $tn = $m.Expression.TypeName.FullName
    if (-not (@($TypeStatic | Where-Object { IEq $_ $tn }).Count)) { $bad += "L$($m.Extent.StartLineNumber) [$tn]::" } }
  foreach ($t in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.TypeExpressionAst] -or $n -is [System.Management.Automation.Language.TypeConstraintAst] }, $true)) {
    $tn = [string]$t.TypeName.FullName
    if ($tn -match $TypeBanned) { $bad += "L$($t.Extent.StartLineNumber) [$tn](금지 형)" } }
  , $bad }
function Bad-Host { param($ast)
  $bad = @()
  foreach ($v in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.VariableExpressionAst] -and ((IEq (Var-Name $n) 'Host') -or (IEq (Var-Name $n) 'ExecutionContext')) }, $true)) {
    $m1 = $v.Parent; $m2 = $null; $m3 = $null
    if ($null -ne $m1) { $m2 = $m1.Parent }
    if ($null -ne $m2) { $m3 = $m2.Parent }
    $ok = (IEq (Var-Name $v) 'Host') -and (Is-Member $m1 $v 'UI' $false) -and (Is-Member $m2 $m1 'RawUI' $false) -and (Is-Member $m3 $m2 'FlushInputBuffer' $true)
    if (-not $ok) { $bad += "L$($v.Extent.StartLineNumber) $(Short $v.Parent.Extent.Text 60)" } }
  , $bad }
function Bad-Redir { param($ast) , @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FileRedirectionAst] }, $true) | Where-Object { -not (SEq $_.Location.Extent.Text '$null') } | ForEach-Object { "L$($_.Extent.StartLineNumber) $($_.Extent.Text)" }) }
function Bad-Secrets { param([string]$text) , @([regex]::Matches($text, '[A-Za-z0-9_\-+/=]{32,}') | Where-Object { $_.Value -cmatch '[A-Z]' -and $_.Value -cmatch '[a-z]' -and $_.Value -cmatch '[0-9]' } | ForEach-Object { $_.Value.Substring(0, 6) + '…' }) }
$FinallyCmds = @('Write-Host', 'Write-Warning', 'Remove-Item', 'Remove-Variable', 'Set-Clipboard', 'Test-Path')
function Finally-Emitters { param($stmts)
  $bad = @()
  foreach ($s in @($stmts)) {
    if ($s -is [System.Management.Automation.Language.AssignmentStatementAst]) { continue }
    if ($s -is [System.Management.Automation.Language.PipelineAst]) {
      $last = $s.PipelineElements[$s.PipelineElements.Count - 1]
      if ($last -is [System.Management.Automation.Language.CommandAst]) { if ($FinallyCmds -notcontains [string]$last.GetCommandName()) { $bad += "L$($s.Extent.StartLineNumber) $($last.GetCommandName())" } }
      elseif ($last -is [System.Management.Automation.Language.CommandExpressionAst] -and $last.Expression -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and (@('RemoveAt', 'Clear') -contains [string]$last.Expression.Member.Value)) { }
      else { $bad += "L$($s.Extent.StartLineNumber) 값 출력 가능 식" }
      continue }
    if ($s -is [System.Management.Automation.Language.IfStatementAst]) { foreach ($c in $s.Clauses) { $bad += Finally-Emitters $c.Item2.Statements }; if ($null -ne $s.ElseClause) { $bad += Finally-Emitters $s.ElseClause.Statements }; continue }
    if ($s -is [System.Management.Automation.Language.TryStatementAst]) { $bad += Finally-Emitters $s.Body.Statements; foreach ($cc in $s.CatchClauses) { $bad += Finally-Emitters $cc.Body.Statements }; if ($null -ne $s.Finally) { $bad += Finally-Emitters $s.Finally.Statements }; continue }
    if ($s -is [System.Management.Automation.Language.LoopStatementAst]) { $bad += Finally-Emitters $s.Body.Statements; continue }
    $bad += "L$($s.Extent.StartLineNumber) 알 수 없는 문장($($s.GetType().Name))" }
  , $bad }
# 모듈 로깅 가드 · 실효 확인 문장 뭉치(T080 R 의 같은 줄과 끝 줄 접두만 빼고 같은 글자여야 한다)
function Ml-Chunk { param([string]$text, [string]$px)
  $ls = @($text -split "`n")
  $a = -1; $b = -1
  for ($i = 0; $i -lt $ls.Count; $i++) { if ($a -lt 0 -and $ls[$i].TrimStart().StartsWith('$mlKeys = @(', [StringComparison]::Ordinal)) { $a = $i }; if ($a -ge 0 -and $ls[$i].Contains("STOP module-logging'; return }")) { $b = $i; break } }
  if ($a -lt 0 -or $b -lt 0) { return $null }
  ((@($ls[$a..$b]) | ForEach-Object { $_.Trim() }) -join "`n").Replace("'$px" + 'STOP module-logging', "'<p>STOP module-logging") }
# 창 전제 · Vault 도달 · 신원 · root 토큰 문장 뭉치($stage = 'module-logging' 줄부터 「OK   토큰 정책에 root 포함」 줄까지 · 주석 줄 뺌 · 끝 줄 접두를 <p> 로) — T099 R 217–303(= T098 R 153–236 + vault.exe 확인 한 줄)과 같은 글자
function Guard-Chunk { param([string]$text, [string]$px)
  $ls = @($text -split "`n")
  $a = -1; $b = -1
  for ($i = 0; $i -lt $ls.Count; $i++) { $t = $ls[$i].Trim(); if ($a -lt 0 -and $t.StartsWith("`$stage = 'module-logging'", [StringComparison]::Ordinal)) { $a = $i }; if ($a -ge 0 -and $t.StartsWith("Write-Host 'OK   토큰 정책에 root 포함", [StringComparison]::Ordinal)) { $b = $i; break } }
  if ($a -lt 0 -or $b -lt 0) { return $null }
  ((@($ls[$a..$b]) | ForEach-Object { $_.Trim() } | Where-Object { -not $_.StartsWith('#', [StringComparison]::Ordinal) }) -join "`n").Replace("'" + $px, "'<p>").Replace('"' + $px, '"<p>') }
$PvGate = '$PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)'
function Parse-File { param([string]$path) $t = $null; $e = $null; if (-not [IO.File]::Exists($path)) { return $null }; [System.Management.Automation.Language.Parser]::ParseInput([IO.File]::ReadAllText($path, $Utf8), [ref]$t, [ref]$e) }
function Run-Static { param([string]$Block)
  $Id = "ST-static-$Block"
  $record = Selected $Id
  if ($List) { if ($record) { [void]$Listed.Add("$Id  [ST]  정적 — $($BLOCKS[$Block])") }; return }
  $cfg = $StaticCfg[$Block]
  $file = [string]$BLOCKS[$Block]
  $px = 'r1s='
  $global:CaseChecks = [System.Collections.ArrayList]::new()
  $global:CaseNeedles = $null
  $path = Join-Path $BlockDir $file
  $exists = [IO.File]::Exists($path)
  Check '블록 파일 존재' $exists -Gate
  $bytes = [byte[]]@(); if ($exists) { $bytes = [IO.File]::ReadAllBytes($path) }
  Check 'BOM 없음 · CR 0 · TAB 0' ($bytes.Length -gt 0 -and -not ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB) -and @($bytes | Where-Object { $_ -eq 13 -or $_ -eq 9 }).Count -eq 0)
  $utf8ok = $true; try { [void][Text.UTF8Encoding]::new($false, $true).GetString($bytes) } catch { $utf8ok = $false }
  Check 'UTF-8 유효 · 끝 = } + LF 1개' ($utf8ok -and $bytes.Length -ge 2 -and $bytes[$bytes.Length - 2] -eq 0x7D -and $bytes[$bytes.Length - 1] -eq 0x0A)
  $text = $Utf8.GetString($bytes)
  $lines = $text.Split("`n")
  $blank = 0; for ($i = 0; $i -lt $lines.Count - 1; $i++) { if ($lines[$i].Trim().Length -eq 0) { $blank++ } }
  Check '첫 줄 = & { · 빈 줄 0(파일 전체)' ($lines.Count -gt 1 -and (SEq $lines[0] '& {') -and $blank -eq 0) "빈 줄 $blank"
  $tk = $null; $er = $null
  $ast = [System.Management.Automation.Language.Parser]::ParseInput($text, [ref]$tk, [ref]$er)
  Check '파서 오류 0' ($exists -and $er.Count -eq 0) $(if ($er.Count) { "L$($er[0].Extent.StartLineNumber) $($er[0].Message)" } else { '' }) -Gate
  $inner = Find-Inner $ast
  Check '최상위 문장 1개 = & { … } · } 뒤 남는 문자 0' ($null -ne $inner -and $ast.EndBlock.Statements[0].Extent.EndOffset -eq $text.Length - 1)
  $helpers = Sb-Names $ast
  $badCmd = Bad-Cmds $ast $cfg['Cmds'] $helpers $inner
  Check "명령 허용 목록($(@($cfg['Cmds']).Count)개 · 스크립트블록 헬퍼만 & 호출 — 파일 · 레지스트리 쓰기 · 프로세스 · 네트워크 · 전사 0)" ($badCmd.Count -eq 0) ($badCmd -join '; ') -Gate
  $badType = Bad-Types $ast
  Check '정적 .NET 호출 허용 목록(string · StringComparison · object — 해시 · 인코딩 0) · 금지 형(IO · Environment · Process · Net · Console · 레지스트리 · Cryptography · Encoding …) 0' ($badType.Count -eq 0) ($badType -join '; ') -Gate
  $badHost = Bad-Host $ast
  Check '$Host · $ExecutionContext 는 $Host.UI.RawUI.FlushInputBuffer() 한 꼴만' ($badHost.Count -eq 0) ($badHost -join '; ') -Gate
  $badRedir = Bad-Redir $ast
  Check '파일 리다이렉트 0($null 만)' ($badRedir.Count -eq 0) ($badRedir -join '; ') -Gate
  $fn = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -or $n -is [System.Management.Automation.Language.TrapStatementAst] -or $n -is [System.Management.Automation.Language.ThrowStatementAst] -or $n -is [System.Management.Automation.Language.ExitStatementAst] }, $true))
  Check 'function · trap · throw · exit 0(헬퍼는 스크립트블록 변수 · 예외는 finally 끝 줄)' ($fn.Count -eq 0) (@($fn | ForEach-Object { "L$($_.Extent.StartLineNumber)" }) -join ',') -Gate
  if ($null -ne $inner) {
    $b0 = @($inner.EndBlock.Statements)
    $psd = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and (IEq ([string]$n.GetCommandName()) 'Set-PSDebug') }, $true)).Count
    Check '본문 첫 문장 = Set-PSDebug -Off · 그 1곳뿐' ($b0.Count -gt 0 -and (SEq $b0[0].Extent.Text 'Set-PSDebug -Off') -and $psd -eq 1)
    $pre0 = @($b0 | ForEach-Object { $_.Extent.Text })
    $fixMissing = @(@('$WhatIfPreference = $false', "`$ConfirmPreference = 'High'", '$PSDefaultParameterValues = @{}', "`$ErrorActionPreference = 'Stop'", "`$WarningPreference = 'Continue'", '$PSNativeCommandUseErrorActionPreference = $false', 'Set-StrictMode -Version 3.0') | Where-Object { $f = $_; @($pre0 | Where-Object { SEq $_ $f }).Count -ne 1 })
    Check '본문 직계 문장으로 세션 고정(WhatIf · Confirm · 기본 매개변수 · EAP Stop · Warning · Native · StrictMode 3.0)' ($fixMissing.Count -eq 0) ($fixMissing -join '; ')
    $tries = @($b0 | Where-Object { $_ -is [System.Management.Automation.Language.TryStatementAst] })
    Check '본문 try 1개 + finally · catch 0(예상 밖 예외는 finally 가 끝 줄을 낸 뒤 밖으로)' ($tries.Count -eq 1 -and $null -ne $tries[0].Finally -and $tries[0].CatchClauses.Count -eq 0)
    if ($tries.Count -eq 1 -and $null -ne $tries[0].Finally) {
      $fe = Finally-Emitters $tries[0].Finally.Statements
      Check 'finally 는 Write-Host/Write-Warning · Remove-* · Set-Clipboard · 대입만(성공 스트림 출력 0)' ($fe.Count -eq 0) ($fe -join '; ')
      $fst = @($tries[0].Finally.Statements)
      $fs = @($fst | ForEach-Object { $_.Extent.Text })
      $fh = @($cfg['FinHead']); $fhOk = $fs.Count -ge $fh.Count
      for ($i = 0; $i -lt $fh.Count -and $fhOk; $i++) { $fhOk = $fs[$i].StartsWith([string]$fh[$i], [StringComparison]::Ordinal) }
      Check 'finally 첫 2 문장 = 블록이 만든 VAULT_TOKEN · VAULT_ADDR 제거' $fhOk
      $lastW = $fst[-1]
      Check 'finally 마지막 문장 = 끝 줄 출력(Write-Host $end)' ($null -ne $lastW -and (SEq $lastW.Extent.Text 'Write-Host $end'))
      # 끝 세 문장: 오류 끝 줄 채우기 → 끝 줄 갈래로 가른 창 종료 체크리스트(다음 안내 — 정상 / 그 밖) → 끝 줄
      $okTail = $false
      if ($fst.Count -ge 3) {
        $g = $fst[$fst.Count - 2]; $f0 = $fst[$fst.Count - 3]
        $okTail = (SEq $f0.Extent.Text ('if (-not $end) { $end = "' + $px + 'STOP error($stage)" }')) -and $g -is [System.Management.Automation.Language.IfStatementAst] -and $g.Clauses.Count -eq 1 -and $null -ne $g.ElseClause -and
          (SEq $g.Clauses[0].Item1.Extent.Text ('$end.StartsWith(''' + $px + 'present('', [StringComparison]::Ordinal)')) -and @($g.Clauses[0].Item2.Statements).Count -eq 1 -and @($g.ElseClause.Statements).Count -eq 1 -and
          $g.Clauses[0].Item2.Statements[0].Extent.Text.StartsWith("Write-Host '창 종료 체크리스트", [StringComparison]::Ordinal) -and $g.ElseClause.Statements[0].Extent.Text.StartsWith("Write-Host '창 종료 체크리스트", [StringComparison]::Ordinal) }
      Check 'finally 끝 세 문장 = 오류 끝 줄 채우기 → 끝 줄 갈래(r1s=present( / 그 밖)로 가른 창 종료 체크리스트 → Write-Host $end' $okTail } }
  $badRead = @()
  $reads = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and (IEq ([string]$n.GetCommandName()) 'Read-Host') }, $true))
  foreach ($c in $reads) {
    $p = $c.Parent; $owner = $null; $sbx = $null
    while ($null -ne $p -and $null -eq $sbx) { if ($p -is [System.Management.Automation.Language.ScriptBlockExpressionAst]) { $sbx = $p }; $p = $p.Parent }
    if ($null -ne $sbx) { $p = $sbx.Parent; while ($null -ne $p) { if ($p -is [System.Management.Automation.Language.AssignmentStatementAst] -and $p.Left -is [System.Management.Automation.Language.VariableExpressionAst]) { $owner = $p.Left.VariablePath.UserPath; break }; if ($p -is [System.Management.Automation.Language.ScriptBlockExpressionAst]) { break }; $p = $p.Parent } }
    if (-not (@($cfg['Owners']) -ccontains [string]$owner) -or $null -eq $sbx) { $badRead += "L$($c.Extent.StartLineNumber) 헬퍼 밖 Read-Host"; continue }
    $body = @($sbx.ScriptBlock.EndBlock.Statements)
    $iR = -1; for ($i = 0; $i -lt $body.Count; $i++) { if ($c.Extent.StartOffset -ge $body[$i].Extent.StartOffset -and $c.Extent.EndOffset -le $body[$i].Extent.EndOffset) { $iR = $i; break } }
    if ($iR -lt 1 -or -not (Is-FlushOrTry $body[$iR - 1])) { $badRead += "L$($c.Extent.StartLineNumber) 바로 앞 직계 문장이 입력 버퍼 비움이 아니다" }
    $ct = $c.Extent.Text
    if ((SEq $owner 'readSecret') -and -not $ct.EndsWith('-AsSecureString', [StringComparison]::Ordinal)) { $badRead += "L$($c.Extent.StartLineNumber) 보안 입력이 -AsSecureString 이 아니다" }
    if ((SEq $owner 'pickEnv') -and -not $ct.EndsWith('-MaskInput', [StringComparison]::Ordinal)) { $badRead += "L$($c.Extent.StartLineNumber) 대상 env 정지점이 -MaskInput 이 아니다" } }
  Check "Read-Host $($cfg['Reads']) 곳 · 정지점 헬퍼($(@($cfg['Owners']) -join ' · ')) 안에서만 · 바로 앞 = 입력 버퍼 비움 · root 토큰 = -AsSecureString · 대상 env = -MaskInput" ($badRead.Count -eq 0 -and $reads.Count -eq [int]$cfg['Reads']) "$($badRead -join '; ') · Read-Host $($reads.Count) 곳"
  $badVault = @(); $vc = @{}
  foreach ($c in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and (SEq ([string]$n.GetCommandName()) 'vault') }, $true)) {
    $full = (@($c.CommandElements | Select-Object -Skip 1 | ForEach-Object { if ($_ -is [System.Management.Automation.Language.StringConstantExpressionAst]) { $_.Value } else { $_.Extent.Text } })) -join ' '
    if (-not ($VFull -ccontains $full)) { $badVault += "L$($c.Extent.StartLineNumber) vault $full" } else { $vc[$full] = 1 + [int]$vc[$full] } }
  foreach ($vf in $VFull) { if ([int]$vc[$vf] -ne 1) { $badVault += "vault $vf $([int]$vc[$vf]) 곳(정확히 1곳)" } }
  Check "vault 호출 꼴 = $($VFull -join ' / ') 각 정확히 1곳(쓰기 · LIST · 정책 · 그 밖 0)" ($badVault.Count -eq 0) ($badVault -join '; ')
  Check '모듈 로깅 4키 가드 문장(PowerShellCore · UseWindowsPowerShellPolicySetting · Windows\PowerShell · EnableModuleLogging)' ($text.Contains('PowerShellCore\ModuleLogging') -and $text.Contains('UseWindowsPowerShellPolicySetting') -and $text.Contains('Windows\PowerShell\ModuleLogging') -and $text.Contains("'EnableModuleLogging') -eq 1"))
  $kcRef = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.VariableExpressionAst] -and (IEq ([string]$n.VariablePath.UserPath) 'env:KUBECONFIG') }, $true)).Count
  Check 'MOCK 0 · 비밀처럼 보이는 상수 0 · hvs. 뒤 영숫자 0 · DSN 꼴 조각(<hex 32>@ · @o<숫자> · Sentry ingest 호스트) 0 · Start-Transcript 0 · $env:KUBECONFIG 0' (-not $text.Contains('MOCK') -and (Bad-Secrets $text).Count -eq 0 -and -not ($text -cmatch 'hvs\.[A-Za-z0-9]|[0-9a-f]{32}@|@o[0-9]|ingest\.|sentry\.io') -and -not $text.Contains('Start-Transcript') -and $kcRef -eq 0) "$((Bad-Secrets $text) -join ', ') · KUBECONFIG 참조 $kcRef"
  Check 'R 은 해시 · 인코딩을 만들지 않는다(SHA256 · HashData · ToHexString · ToBase64String · GetBytes 글자 0)' (-not ($text -cmatch 'SHA256|HashData|ToHexString|ToBase64String|GetBytes'))
  $bad5 = @()
  foreach ($a5 in @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] }, $true))) {
    $lv = $a5.Left
    while ($lv -is [System.Management.Automation.Language.ConvertExpressionAst] -or $lv -is [System.Management.Automation.Language.AttributedExpressionAst]) { $lv = $lv.Child }
    while ($lv -is [System.Management.Automation.Language.MemberExpressionAst] -or $lv -is [System.Management.Automation.Language.IndexExpressionAst]) { if ($lv -is [System.Management.Automation.Language.IndexExpressionAst]) { $lv = $lv.Target } else { $lv = $lv.Expression } }
    if ($lv -isnot [System.Management.Automation.Language.VariableExpressionAst]) { continue }
    $vp = $lv.VariablePath; $up = [string]$vp.UserPath
    if ($vp.IsDriveQualified -and (IEq ([string]$vp.DriveName) 'env')) { $nm = $up.Substring($up.IndexOf(':') + 1); if (-not (@($cfg['EnvSet']) -ccontains $nm)) { $bad5 += "L$($a5.Extent.StartLineNumber) `$env:$nm 대입" } }
    elseif ($vp.IsScript -or $vp.IsGlobal) { if (-not ($vp.IsGlobal -and (SEq (Var-Name $lv) 'LASTEXITCODE') -and $a5.Left -is [System.Management.Automation.Language.VariableExpressionAst])) { $bad5 += "L$($a5.Extent.StartLineNumber) $($lv.Extent.Text) 대입" } } }
  Check "`$env: 대입은 $(@($cfg['EnvSet']) -join ' · ') 만 · `$script: · `$global: 대입은 `$global:LASTEXITCODE 만" ($bad5.Count -eq 0) ($bad5 -join '; ')
  $pvIf = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.IfStatementAst] -and $n.Clauses.Count -ge 1 -and $n.Clauses[0].Item1.Extent.Text.Contains('$PSVersionTable.PSVersion') }, $true))
  $pvOk = $pvIf.Count -eq 1 -and $pvIf[0].Clauses.Count -eq 1 -and $null -eq $pvIf[0].ElseClause -and (SEq $pvIf[0].Clauses[0].Item1.Extent.Text $PvGate)
  if ($pvOk) { $pvb = @($pvIf[0].Clauses[0].Item2.Statements); $pvOk = $pvb.Count -eq 3 -and $pvb[0].Extent.Text.StartsWith('Write-Host ', [StringComparison]::Ordinal) -and $pvb[1] -is [System.Management.Automation.Language.AssignmentStatementAst] -and (SEq $pvb[1].Right.Extent.Text "'$($px)STOP pwsh-version'") -and $pvb[2] -is [System.Management.Automation.Language.ReturnStatementAst] }
  Check 'pwsh 7.5 관문 문장 정확(7.5 미만 → STOP pwsh-version · return — 런타임 재현 불가라 꼴로 지킨다)' $pvOk "찾은 if $($pvIf.Count)곳"
  # 계약 상수: 정확히 한 곳씩 — data-model §8 kv/{env}/sentry/<pod> 행의 경로 둘(이 차례) · 키 dsn 하나
  $consts = @("`$vaultAddr = 'http://127.0.0.1:18200'", "`$clusterName = '$CLUSTER'",
    ('$paths = [ordered]@{ dev = ''' + $PATHS['dev'] + '''; prod = ''' + $PATHS['prod'] + ''' }'), "`$keys = @('$KEY')")
  $cMiss = @($consts | Where-Object { $cs = $_; @($lines | Where-Object { SEq $_.Trim() $cs }).Count -ne 1 })
  Check '계약 상수 한 곳씩: $vaultAddr · $clusterName · $paths(dev · prod — 이 차례) · $keys(dsn 하나)' ($cMiss.Count -eq 0) ($cMiss -join ' ; ')
  # 바이트 사본 대조 · 모듈 로깅 문장 뭉치(T080 R) · 창 전제 · 도달 · 신원 · root 토큰 문장 뭉치(T099 R)
  $cdiff = @()
  foreach ($src in @($CopyMap[$Block].Keys)) {
    $a6 = Parse-File $CopySrc[$src]
    if ($null -eq $a6) { $cdiff += "$src 파일 없음"; continue }
    foreach ($hn in @($CopyMap[$Block][$src])) { $h1 = Sb-Sha (Get-SbText $ast $hn); $h0 = Sb-Sha (Get-SbText $a6 $hn); if (-not $h1 -or -not $h0 -or -not (SEq $h1 $h0)) { $cdiff += "`$$hn($src $(if ($h0) { $h0.Substring(0, 8) } else { '없음' }) · $Block $(if ($h1) { $h1.Substring(0, 8) } else { '없음' }))" } } }
  $mlMine = Ml-Chunk $text $px
  $t080R = Join-Path $T080Dir 'r1-kv-judge.ps1'
  $mlRef = $null; if ([IO.File]::Exists($t080R)) { $mlRef = Ml-Chunk ([IO.File]::ReadAllText($t080R, $Utf8)) 'r1=' }
  if ($null -eq $mlMine -or $null -eq $mlRef -or -not (SEq $mlMine $mlRef)) { $cdiff += '모듈 로깅 가드 · 실효 확인 문장 뭉치(T080 R 과 끝 줄 접두만 다름)' }
  $gMine = Guard-Chunk $text $px
  $gRef = $null; if ([IO.File]::Exists($T099R)) { $gRef = Guard-Chunk ([IO.File]::ReadAllText($T099R, $Utf8)) 'r1gx=' }
  if ($null -eq $gMine -or $null -eq $gRef -or -not (SEq $gMine $gRef)) { $cdiff += "창 전제 · Vault 도달 · 신원 · root 토큰 문장 뭉치(T099 R 과 끝 줄 접두만 다름 — 이 블록 $(if ($gMine) { (Sb-Sha $gMine).Substring(0, 8) } else { '없음' }) · T099 R $(if ($gRef) { (Sb-Sha $gRef).Substring(0, 8) } else { '없음' }))" }
  $cnames = @($CopyMap[$Block].Keys | ForEach-Object { "$_ " + (@($CopyMap[$Block][$_] | ForEach-Object { '$' + $_ }) -join ' · ') }) -join ' / '
  Check "바이트 사본(AST 추출 글자 sha256 — $cnames · 모듈 로깅 문장 뭉치 = T080 R · 창 전제 ~ root 토큰 문장 뭉치 = T099 R)" ($cdiff.Count -eq 0) ($cdiff -join '; ')
  $rw = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and (@('ConvertTo-Json', 'Set-Content', 'Out-File') -contains [string]$n.GetCommandName()) }, $true)).Count
  Check 'R 은 판정만 — 값 입력 0(Read-Host = root 토큰 · 대상 env 2곳) · JSON 쓰기 0' ($rw -eq 0 -and $reads.Count -eq 2)
  if ($record) { Finish-Case $Id 'ST' "정적 — $file(관문 + 구조 · 세션 고정 · finally · Read-Host · vault 꼴 다섯 · 모듈 로깅 가드 · 비밀 · DSN 상수 0 · 해시 0 · 계약 상수 · 바이트 사본 · 문장 뭉치 둘)" '' $Block }
  $g = @($global:CaseChecks | Where-Object { $_.gate })
  $gb = @($g | Where-Object { -not $_.ok } | ForEach-Object { $_.name + $(if ($_.detail) { ' [' + $_.detail + ']' } else { '' }) })
  $global:BGate[$Block] = ($gb -join ' · ') }
# 검출기 자기 확인: 바늘이 화면 · base64 · 해시 · 조각 · DSN 부분(공개 키 · 호스트 · 조직 · 프로젝트)을 모두 잡고, 블록의 정상 문구(프롬프트 · 경로 · 끝 줄 · 신원)는 잡지 않는다
function Run-Detector {
  $Id = 'ST-detector'
  if (-not (Selected $Id)) { return }
  if ($List) { [void]$Listed.Add("$Id  [ST]  노출 검출기 자기 확인(양성 · 음성 표본)"); return }
  $global:CaseChecks = [System.Collections.ArrayList]::new()
  $global:CaseNeedles = $null
  $cfg = New-Cfg 'R'; Seed-Kv $cfg $PD (KvD $DSN1) 2; $cfg['inputs'] = $IN_DEV
  $nd = Build-Needles $cfg $ENV_WORDS
  $dm = [regex]::Match($DSN1, '\Ahttps://([0-9a-f]{32})@(o([0-9]{7})\.[^/]+)/([0-9]{7})\z')
  Check '하네스 자기 확인: 가짜 DSN 을 부분으로 나눴다' $dm.Success
  $dD = [Security.Cryptography.SHA256]::HashData($Utf8.GetBytes($DSN1))
  $pos = [ordered]@{ 'DSN 전체' = "dsn=$DSN1"; 'DSN 공개 키' = ('key ' + $dm.Groups[1].Value); 'DSN 공개 키 8자 조각' = ('…' + $dm.Groups[1].Value.Substring(11, 8) + '…')
    'DSN 호스트 부분' = ('host=' + $dm.Groups[2].Value); 'DSN 조직 id' = ('org ' + $dm.Groups[3].Value); 'DSN 프로젝트 id' = ('project ' + $dm.Groups[4].Value); 'DSN base64' = [Convert]::ToBase64String($Utf8.GetBytes($DSN1))
    'DSN SHA-256(소문자 전체)' = ([Convert]::ToHexString($dD)).ToLowerInvariant(); 'DSN SHA-256(대문자 앞 8)' = ('(' + ([Convert]::ToHexString($dD)).Substring(0, 8) + ')')
    'DSN SHA-256(소문자 앞 12)' = ('=' + ([Convert]::ToHexString($dD)).ToLowerInvariant().Substring(0, 12) + ' ·'); 'DSN SHA-256 digest base64' = ('digest ' + [Convert]::ToBase64String($dD))
    'root 토큰' = $ROOT; 'root 토큰 8자 조각' = ('…' + $ROOT.Substring(10, 8) + '…') }
  foreach ($k in $pos.Keys) { Check "양성: $k 를 잡는다" ($null -ne (First-Needle ([string]$pos[$k]) $nd)) }
  $neg = (@(($ENV_OK_FMT -f 'dev', $PD), ($ENV_OK_FMT -f 'prod', $PP), ($JUDGE_FMT -f $PD, 2, 'set'), ($JUDGE_FMT -f $PP, 1, 'empty'),
      'r1s=present(env=dev, keys=dsn, dsn=set, version=2)', 'r1s=STOP env=prod dead(version=3)', 'r1s=STOP aborted(env)', 'r1s=WAIT vault-unreachable', 'r1s=STOP env=dev read-error(kv-get)',
      'root 토큰(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)',
      '대상 env — dev 또는 prod 를 그대로 입력 후 Enter(입력은 가려진다 · 대소문자 구분 · 그 외 입력 = 중단 · dev 먼저 — 이 실행은 그 env 의 경로 하나만 읽는다)',
      "OK   Vault 도달 · 초기화됨 · unsealed · cluster_name = $CLUSTER(seal type=ocikms · server 2.0.4-mock)", 'INFO vault CLI: Vault v0.0.0-mock (harness) · Application ~\AppData\Local\Microsoft\WinGet\Links\vault.exe — 판정 전용(쓰기 0)',
      'OK   토큰 정책에 root 포함 — 판정(읽기 전용)을 시작한다', 'STOP 대상 env 가 dev · prod 가 아니다', 'present-unexpected · 모자람: dsn · 여분 1개') -join "`n")
  Check '음성: 블록 정상 문구 · 프롬프트 · 끝 줄 · 경로 · 신원은 잡지 않는다' ($null -eq (First-Needle $neg $nd))
  # 단언 설명 가림 자기 확인: 심은 값(DSN · root 토큰)이 든 설명이 <바늘> 로 가려지고 바늘 조각이 남지 않는다(실패 줄 ↳ 이 값을 찍지 않는다)
  $global:CaseNeedles = @($nd | Sort-Object -Property Length -Descending)
  Check '가림 표본(이 단언의 설명 글자)' $true ("dsn=$DSN1 · key " + $dm.Groups[1].Value + " · root=$ROOT")
  $probe = [string]$global:CaseChecks[$global:CaseChecks.Count - 1].detail
  $global:CaseNeedles = $null
  Check '단언 설명 가림: 심은 값 · 부분 · 조각이 <바늘> 로 가려진다(바늘 0)' ($probe.Contains('<바늘>') -and $null -eq (First-Needle $probe $nd))
  Finish-Case $Id 'ST' "노출 검출기 자기 확인(양성 $($pos.Count) · 음성 1 · 단언 설명 가림)" '' '' }

# ================================================================ 변이 시험(-Mutate) — 블록 사본에 한 줄씩 바꾼 뒤 이 하네스를 -Dir · -Only 로 다시 부른다
# find = 그 블록에서 정확히 한 줄에만 있는 글자(first = 여러 줄이면 첫 줄 · last = 마지막 줄) · sub = 그 줄 안에서 바꿀 글자(없으면 find — 그 줄에 정확히 한 번) · repl = 바꿔 넣을 글자 ·
#   cases = 그 변이를 잡아야 하는 사례(-Only 패턴)
$MUTS = @(
  @{ id = 'mR-identity'; b = 'R'; find = 'if (-not (& $eq $cn $clusterName))'; repl = 'if ($false)'; cases = 'PV-R-identity' }
  @{ id = 'mR-venv'; b = 'R'; find = 'if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_*'; repl = 'if ($false) { Write-Host "STOP 이 창에 VAULT_*'; cases = 'PV-R-env' }
  @{ id = 'mR-tokfile'; b = 'R'; find = 'if (Test-Path "$HOME/.vault-token") { Write-Host'; repl = 'if ($false) { Write-Host'; cases = 'PV-R-tokfile' }
  @{ id = 'mR-clipcheck'; b = 'R'; find = 'if ($cs.Length -gt 0) {'; repl = 'if ($false) {'; cases = 'CB-R-hist1' }
  @{ id = 'mR-args'; b = 'R'; find = 'if ($nArg -gt 0) {'; repl = 'if ($false) {'; cases = 'PV-R-args' }
  @{ id = 'mR-cli-exe'; b = 'R'; find = 'if (-not ([string]$vcs[0].Source).EndsWith('; repl = 'if ($false -and -not ([string]$vcs[0].Source).EndsWith('; cases = 'PV-R-clicmd' }
  @{ id = 'mR-notroot'; b = 'R'; find = "if (-not (& `$has `$pol 'root'))"; repl = 'if ($false)'; cases = 'PV-R-notroot' }
  @{ id = 'mR-tokform'; b = 'R'; find = "if (`$tok -cnotmatch '\Ahvs\.[\x21-\x7E]+\z')"; repl = 'if ($false)'; cases = 'PV-R-form' }
  @{ id = 'mR-tokclean'; b = 'R'; find = 'if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }'; repl = 'if ($false) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }'; cases = 'R-01' }
  @{ id = 'mR-addrclean'; b = 'R'; find = 'if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }'; repl = 'if ($false) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }'; cases = 'R-01' }
  @{ id = 'mR-clip-after-paste'; b = 'R'; find = 'try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }'; repl = '$null = 0'; cases = 'R-01'; first = $true }
  # 리뷰 2026-12-17: finally 의 클립보드 비움(같은 글자의 마지막 줄) — 입력 · Vault 뒤 정상 끝 · 대상 env 칸에 root 토큰 · root 토큰 전 STOP · 아무것도 묻기 전 STOP
  @{ id = 'mR-fin-clip'; b = 'R'; find = 'try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }'; repl = '$null = 0'; cases = 'R-01,EN-R-root,PV-R-identity,ML-R-policy'; last = $true }
  @{ id = 'mR-destroyed'; b = 'R'; find = 'if ($des) { return [pscustomobject]@{ kind = ''dead'''; repl = 'if ($false) { return [pscustomobject]@{ kind = ''dead'''; cases = 'R-08' }
  @{ id = 'mR-env-dev'; b = 'R'; find = "if (& `$eq `$ans 'dev') { return 'dev' }"; repl = "if (`$true) { return 'dev' }"; cases = 'EN-R-prod' }
  @{ id = 'mR-env-ci'; b = 'R'; find = "if (& `$eq `$ans 'prod') { return 'prod' }"; repl = "if ([string]::Equals([string]`$ans, 'prod', [StringComparison]::OrdinalIgnoreCase)) { return 'prod' }"; cases = 'EN-R-upper-prod' }
  @{ id = 'mR-env-trim'; b = 'R'; find = '$ans = Read-Host $prompt -MaskInput'; repl = '$ans = ([string](Read-Host $prompt -MaskInput)).Trim()'; cases = 'EN-R-trail' }
  @{ id = 'mR-env-abort'; b = 'R'; find = 'if ($envSel.Length -eq 0) {'; repl = 'if ($false) {'; cases = 'EN-R-word' }
  @{ id = 'mR-env-path'; b = 'R'; find = '$p = $paths[$envSel]'; repl = '$p = $paths[''dev'']'; cases = 'EN-R-prod' }
  @{ id = 'mR-env-order'; b = 'R'; find = "`$stage = 'env'"; repl = "`$null = & `$state `$paths['dev']; `$stage = 'env'"; cases = 'EN-R-prod' }
  @{ id = 'mR-absent'; b = 'R'; find = "if (& `$eq `$s.kind 'absent') {"; repl = 'if ($false) {'; cases = 'R-05' }
  @{ id = 'mR-dead'; b = 'R'; find = "if (& `$eq `$s.kind 'dead') {"; repl = 'if ($false) {'; cases = 'R-07' }
  @{ id = 'mR-retry'; b = 'R'; find = "if (& `$eq `$s.kind 'error') {"; repl = "if (& `$eq `$s.kind 'error') { `$s = & `$state `$p }; if (& `$eq `$s.kind 'error') {"; cases = 'R-29' }
  @{ id = 'mR-keys'; b = 'R'; find = 'if (-not $k.ok) {'; repl = 'if ($false) {'; cases = 'R-10' }
  @{ id = 'mR-not-string'; b = 'R'; find = "if (& `$eq `$dc 'not-string') {"; repl = 'if ($false) {'; cases = 'R-13' }
  @{ id = 'mR-dsn-other'; b = 'R'; find = "if (-not ((& `$eq `$dc 'empty') -or (& `$eq `$dc 'set'))) {"; repl = 'if ($false) {'; cases = 'R-20' }
  @{ id = 'mR-dsn-type'; b = 'R'; find = 'if ($null -ne $dp -and $dp.Value -is [string]) {'; repl = 'if ($null -ne $dp) {'; cases = 'R-14,R-16' }
  @{ id = 'mR-dsn-empty'; b = 'R'; find = "-and `$dp.Value.Length -eq 0) { `$c = 'empty' }"; repl = "-and `$false) { `$c = 'empty' }"; cases = 'R-01' }
  @{ id = 'mR-dsn-set'; b = 'R'; find = "-and `$dp.Value -cmatch '\A[\x21-\x7E]+\z') { `$c = 'set' }"; repl = "-and `$true) { `$c = 'set' }"; cases = 'R-20' }
  @{ id = 'mR-dsn-anchor-A'; b = 'R'; find = "'\A[\x21-\x7E]+\z') { `$c = 'set' }"; repl = "'[\x21-\x7E]+\z') { `$c = 'set' }"; cases = 'R-22' }
  @{ id = 'mR-dsn-anchor-z'; b = 'R'; find = "'\A[\x21-\x7E]+\z') { `$c = 'set' }"; repl = "'\A[\x21-\x7E]+') { `$c = 'set' }"; cases = 'R-21' }
  @{ id = 'mR-print'; b = 'R'; find = '$o = $null'; repl = 'Write-Host ($o -join '' ''); $o = $null'; cases = 'R-02'; first = $true }
  @{ id = 'mR-print-dsn'; b = 'R'; find = '$dp = $null'; repl = 'Write-Host ([string]$dp.Value); $dp = $null'; cases = 'R-02' }
  @{ id = 'mR-print-len'; b = 'R'; find = '$dp = $null'; repl = 'Write-Host "INFO dsn 길이 $(([string]$dp.Value).Length)"; $dp = $null'; cases = 'R-02' }
  @{ id = 'mR-version'; b = 'R'; find = 'dsn=$dc, version=$($s.cv))"'; repl = 'dsn=$dc, version=1)"'; cases = 'R-02' }
  @{ id = 'mR-stop-env'; b = 'R'; find = '$end = "r1s=STOP env=$envSel absent"'; repl = '$end = "r1s=STOP env=dev absent"'; cases = 'R-06' }
  # 리뷰 2026-12-17: 판정 STOP 끝 줄마다 env 칸을 dev 로 고정(find = 그 줄 · sub = 그 줄 안에서 바꿀 글자) — dev 사례(앞)는 못 잡고 prod 짝(뒤)이 잡아야 한다
  @{ id = 'mR-meta-env'; b = 'R'; find = "if (& `$eq `$s.kind 'error') {"; sub = 'env=$envSel'; repl = 'env=dev'; cases = 'R-29,R-42' }
  @{ id = 'mR-dead-env'; b = 'R'; find = "if (& `$eq `$s.kind 'dead') {"; sub = 'env=$envSel'; repl = 'env=dev'; cases = 'R-07,R-38' }
  @{ id = 'mR-kvget-env'; b = 'R'; find = 'if ($null -eq $r.names) {'; sub = 'env=$envSel'; repl = 'env=dev'; cases = 'R-31,R-43' }
  @{ id = 'mR-keys-env'; b = 'R'; find = 'if (-not $k.ok) {'; sub = 'env=$envSel'; repl = 'env=dev'; cases = 'R-10,R-39' }
  @{ id = 'mR-notstr-env'; b = 'R'; find = "if (& `$eq `$dc 'not-string') {"; sub = 'env=$envSel'; repl = 'env=dev'; cases = 'R-13,R-40' }
  @{ id = 'mR-badstr-env'; b = 'R'; find = "if (-not ((& `$eq `$dc 'empty') -or (& `$eq `$dc 'set'))) {"; sub = 'env=$envSel'; repl = 'env=dev'; cases = 'R-20,R-41' }
  @{ id = 'mR-next'; b = 'R'; find = "if (`$end.StartsWith('r1s=present(', [StringComparison]::Ordinal)) {"; repl = 'if ($true) {'; cases = 'R-05' } )
if ($Mutate) {
  $mutRoot = Join-Path $WorkRoot "mut-$RunId"
  [void][IO.Directory]::CreateDirectory($mutRoot)
  $rows = [System.Collections.ArrayList]::new()
  foreach ($m in $MUTS) {
    if ($OnlyPats.Count -gt 0 -and -not (Selected $m['id'])) { continue }
    $md = Join-Path $mutRoot $m['id']
    [void][IO.Directory]::CreateDirectory($md)
    foreach ($bk in $BLOCKS.Keys) { [IO.File]::WriteAllBytes((Join-Path $md $BLOCKS[$bk]), [IO.File]::ReadAllBytes((Join-Path $BlockDir $BLOCKS[$bk]))) }
    $tp = Join-Path $md $BLOCKS[$m['b']]
    $orig = [IO.File]::ReadAllText($tp, $Utf8).Split("`n")
    $hits = @(); for ($i = 0; $i -lt $orig.Count; $i++) { if ($orig[$i].Contains([string]$m['find'])) { $hits += $i } }
    if ($m.ContainsKey('first') -and $hits.Count -gt 1) { $hits = @($hits[0]) }
    if ($m.ContainsKey('last') -and $hits.Count -gt 1) { $hits = @($hits[-1]) }
    if ($hits.Count -ne 1) { [void]$rows.Add([pscustomobject]@{ id = $m['id']; result = 'INVALID'; caught = "찾는 글자가 $($hits.Count)줄"; cases = $m['cases'] }); Write-Host ("{0,-9} {1,-22} ← 찾는 글자가 {2}줄" -f 'INVALID', $m['id'], $hits.Count); continue }
    # sub(선택) = 찾은 줄 안에서 바꿀 글자(없으면 find 그대로) — 그 줄에 정확히 한 번 있어야 한다(아니면 INVALID)
    $sub = [string]$m['find']
    if ($m.ContainsKey('sub')) {
      $sub = [string]$m['sub']
      $subN = [regex]::Matches($orig[$hits[0]], [regex]::Escape($sub)).Count
      if ($subN -ne 1) { [void]$rows.Add([pscustomobject]@{ id = $m['id']; result = 'INVALID'; caught = "바꿀 글자가 그 줄에 $subN번"; cases = $m['cases'] }); Write-Host ("{0,-9} {1,-22} ← 바꿀 글자가 그 줄에 {2}번" -f 'INVALID', $m['id'], $subN); continue } }
    $new = [string[]]$orig.Clone()
    $new[$hits[0]] = $orig[$hits[0]].Replace($sub, [string]$m['repl'])
    $diff = 0; for ($i = 0; $i -lt $orig.Count; $i++) { if (-not (SEq $orig[$i] $new[$i])) { $diff++ } }
    if ($diff -ne 1) { [void]$rows.Add([pscustomobject]@{ id = $m['id']; result = 'INVALID'; caught = "다른 줄 $diff"; cases = $m['cases'] }); Write-Host ("{0,-9} {1,-22} ← 다른 줄 {2}" -f 'INVALID', $m['id'], $diff); continue }
    [IO.File]::WriteAllText($tp, ($new -join "`n"), $Utf8)
    $psi = [Diagnostics.ProcessStartInfo]::new($PwshPath)
    foreach ($x in @('-NoProfile', '-NonInteractive', '-File', $SelfPath, '-Work', (Join-Path $md 'work'), '-Dir', $md, '-Only', [string]$m['cases'])) { $psi.ArgumentList.Add($x) }
    $psi.UseShellExecute = $false; $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = $Utf8; $psi.StandardErrorEncoding = $Utf8
    $p = [Diagnostics.Process]::Start($psi); $p.StandardInput.Close()
    $to = $p.StandardOutput.ReadToEndAsync(); $te = $p.StandardError.ReadToEndAsync()
    if (-not $p.WaitForExit(600000)) { try { $p.Kill($true) } catch { } }
    $out = [string]$to.Result
    [IO.File]::WriteAllText((Join-Path $md 'harness-output.txt'), $out + "`n--- stderr`n" + [string]$te.Result, $Utf8)
    $failed = @([regex]::Matches($out, '(?m)^FAIL (\S+)') | ForEach-Object { $_.Groups[1].Value })
    $summary = $out.Contains('사례 PASS ')
    $res = 'SURVIVED'
    if ($p.ExitCode -ne 0 -and $summary -and $failed.Count -gt 0) { $res = 'KILLED' } elseif ($p.ExitCode -ne 0) { $res = 'ERROR' }
    $how = ($failed -join ' · '); if ($out.Contains('정적 관문 통과(블록')) { $how += '(정적 관문 — 런타임 사례를 돌리지 않았다)' }
    [void]$rows.Add([pscustomobject]@{ id = $m['id']; result = $res; caught = $how; cases = $m['cases'] })
    Write-Host ("{0,-9} {1,-22} ← {2}" -f $res, $m['id'], $(if ($how) { $how } else { '(잡은 사례 없음)' })) }
  $HomeAfter = Home-Listing
  $homeSame = SEq ($HomeBefore -join "`n") ($HomeAfter -join "`n")
  $canary = Canary-Scan @($RunDir, $mutRoot)
  $k = @($rows | Where-Object { SEq $_.result 'KILLED' }).Count
  Write-Host "`n변이 $($rows.Count) · KILLED $k · 그 밖 $($rows.Count - $k) · $([Math]::Round($Clock.Elapsed.TotalSeconds, 1)) s · 실행 ID $RunId"
  Write-Host "SELF-home(.kube 맨 위 · .cloudflared 전부 — 이름 · 시각): $(if ($homeSame) { '전후 같음' } else { '달라졌다 — 멈추고 보고' }) · 항목 $($HomeBefore.Count)"
  Write-Host (Canary-Line $canary)
  if ($k -eq $rows.Count -and $rows.Count -gt 0 -and $homeSame -and $canary.ok) { exit 0 } else { exit 1 } }

# ================================================================ 사례
foreach ($bk in $BLOCKS.Keys) { Run-Static $bk }
Run-Detector

# ---------------------------------------------------------------- CB: 클립보드 점검(첫 입력 · Vault 보다 먼저 · STOP 이면 아무것도 묻지 않는다)
$CbVariants = @(
  @{ k = 'default'; d = '기록 0 · 동기화 후보 값 없음 → 진행(기록 off · 동기화 unverified — 꺼짐 확정 아님)'; s = { }; stop = ''; want = @('INFO clipboard-history=off', 'INFO clipboard-sync=unverified(') }
  @{ k = 'absent'; d = '기록 값 없음 → 진행(default-off)'; s = { [void]$C['reg']['usr'].Remove('EnableClipboardHistory') }; stop = ''; want = @('INFO clipboard-history=default-off') }
  @{ k = 'policy-off'; d = '정책 0 둘 + 사용자 1 → 진행(정책이 이긴다)'; s = { $C['reg']['pol']['AllowClipboardHistory'] = (Dw 0); $C['reg']['pol']['AllowCrossDeviceClipboard'] = (Dw 0); $C['reg']['usr']['EnableClipboardHistory'] = (Dw 1); $C['reg']['usr']['EnableCloudClipboard'] = (Dw 1) }; stop = ''; want = @('INFO clipboard-history=policy-off', 'INFO clipboard-sync=policy-off') }
  @{ k = 'hist1'; d = '기록 켜짐 → STOP clipboard-history-on(입력 · Vault 0)'; s = { $C['reg']['usr']['EnableClipboardHistory'] = (Dw 1) }; stop = 'clipboard-history-on'; want = @('설정 → 시스템 → 클립보드', 'Win+V') }
  @{ k = 'sync1'; d = '동기화 켜짐(EnableCloudClipboard) → STOP clipboard-sync-on'; s = { $C['reg']['usr']['EnableCloudClipboard'] = (Dw 1) }; stop = 'clipboard-sync-on'; want = @('Win+V') }
  @{ k = 'unreadable'; d = '사용자 값 읽기 예외 → STOP clipboard-unreadable(fail-closed)'; s = { $C['regThrow'] = @('usr:*') }; stop = 'clipboard-unreadable'; want = @('창 D 체크리스트') }
  @{ k = 'qword'; d = '동기화 후보가 QWORD → STOP clipboard-unreadable(DWORD 아님)'; s = { $C['reg']['usr']['EnableCloudClipboard'] = (Qw 0) }; stop = 'clipboard-unreadable'; want = @() } )
foreach ($v in $CbVariants) {
  if ($v['stop']) { Run-Case -Id "CB-R-$($v['k'])" -Desc "클립보드 점검 — $($v['d'])" -Group 'CB' -Setup $v['s'] -Inputs $IN_DEV -End "r1s=STOP $($v['stop'])" -Want $v['want'] -Left 2 -NoVault -NoSecure -ClipFirst }
  else { Run-Case -Id "CB-R-$($v['k'])" -Desc "클립보드 점검 — $($v['d'])" -Group 'CB' -Setup $v['s'] -Inputs $IN_DEV -EnvSel 'dev' -End $R_OK_DEV -Want $v['want'] -ClipFirst } }

# ---------------------------------------------------------------- ML: 모듈 로깅 → 아무것도 묻기 전에 멈춤
$MlVariants = @(
  @{ k = 'policy'; d = '정책 키 EnableModuleLogging=1'; s = { $C['policy'][$ML_POL] = @{ EnableModuleLogging = 1 } } }
  @{ k = 'winpol'; d = 'UseWindowsPowerShellPolicySetting=1 + Windows PowerShell 키 EnableModuleLogging=1'; s = { $C['policy'][$ML_POL] = @{ UseWindowsPowerShellPolicySetting = 1 }; $C['policy'][$ML_WIN] = @{ EnableModuleLogging = 1 } } }
  @{ k = 'eff'; d = '실효 켜짐(Utility LogPipelineExecutionDetails)'; s = { $C['modLog'] = @{ 'Microsoft.PowerShell.Utility' = $true } } }
  @{ k = 'core'; d = '실효 켜짐(Core 스냅인)'; s = { $C['coreLog'] = $true } }
  @{ k = 'cfg'; d = '사용자 powershell.config.json 에 ModuleLogging 낱말(값 무관)'; s = { $C['cfg']['user'] = '{"PowerShellPolicies":{"ModuleLogging":{"EnableModuleLogging":false}}}' } }
  @{ k = 'escape'; d = '시스템 powershell.config.json 에 역슬래시-u 이스케이프(키 우회 꼴)'; s = { $C['cfg']['system'] = '{"PowerShellPolicies":{"' + [char]92 + 'u004doduleLogging":{}}}' } } )
foreach ($v in $MlVariants) {
  Run-Case -Id "ML-R-$($v['k'])" -Desc "모듈 로깅 — $($v['d']) → STOP module-logging(클립보드 · Vault · 입력 0)" -Group 'ML' -Setup $v['s'] -Inputs $IN_DEV -End 'r1s=STOP module-logging' -Left 2 -NoVault -NoSecure `
    -Post { Check '클립보드 점검 0 · vault 해석 0(모듈 로깅이 첫 관문)' ((Ev-First 'reg:clip:') -lt 0 -and (Ev-First 'cmd:resolve:vault') -lt 0) } }

# ---------------------------------------------------------------- PV: 창 · Vault 전제 · root 토큰(끝 줄 · Vault 호출 수 · 입력 수)
$PvGuard = @(
  @{ k = 'tokfile'; d = '~/.vault-token 있음(픽스처 홈에 심음) → STOP vault-token-file'; s = { $C['vaultTokenFile'] = $true }; end = 'STOP vault-token-file' }
  @{ k = 'env'; d = '창에 VAULT_TOKEN 이 이미 있다 → STOP vault-env(건드리지 않음)'; env = @{ VAULT_TOKEN = $WRONG }; end = 'STOP vault-env'; want = @('VAULT_TOKEN') }
  @{ k = 'env-addr'; d = 'VAULT_ADDR 가 18200 이 아니다 → STOP vault-env'; env = @{ VAULT_ADDR = 'http://127.0.0.1:8200' }; end = 'STOP vault-env' }
  @{ k = 'env-other'; d = '그 밖 VAULT_* 이름(VAULT_NAMESPACE) → STOP vault-env · 이름만 낸다'; env = @{ VAULT_NAMESPACE = 'zq9k-ns-v4r7-m2p8' }; end = 'STOP vault-env'; want = @('VAULT_NAMESPACE'); extra = @('zq9k-ns-v4r7-m2p8') }
  @{ k = 'cli'; d = 'vault CLI 없음 → STOP vault-cli-missing'; s = { $C['vaultCmd'] = 'missing' }; end = 'STOP vault-cli-missing' }
  @{ k = 'cliapp'; d = 'vault 첫 해석이 함수(가림) → STOP vault-cli-not-application'; s = { $C['vaultCmd'] = 'function' }; end = 'STOP vault-cli-not-application' }
  @{ k = 'clicmd'; d = 'vault 첫 해석이 PATH 앞쪽의 vault.cmd(Application 이지만 vault.exe 아님) → STOP vault-cli-not-application'; s = { $C['vaultCmd'] = 'cmd' }; end = 'STOP vault-cli-not-application'; want = @('vault.exe 가 아니다', 'vault.cmd') }
  @{ k = 'args'; d = '파일 실행에 남는 인자 하나 → STOP args(1) · 인자 값 미출력'; args = @('zx9k-q7w3-p4m8-a1b2-c3d4'); end = 'STOP args(1)'; extra = @('zx9k-q7w3-p4m8-a1b2-c3d4') } )
foreach ($v in $PvGuard) {
  $env0 = @{}; if ($v.ContainsKey('env')) { $env0 = $v['env'] }
  $args0 = @(); if ($v.ContainsKey('args')) { $args0 = @($v['args']) }
  $want = @(); if ($v.ContainsKey('want')) { $want = @($v['want']) }
  $extra = @(); if ($v.ContainsKey('extra')) { $extra = @($v['extra']) }
  $s0 = $v['s']; if ($null -eq $s0) { $s0 = { } }
  $s1 = [scriptblock]::Create("& `$s0; `$C['extraSecrets'] = @(" + ((@($extra) | ForEach-Object { "'$_'" }) -join ', ') + ')')
  Run-Case -Id "PV-R-$($v['k'])" -Desc "전제 — $($v['d'])" -Group 'PV' -Setup $s1 -Inputs $IN_DEV -Env $env0 -BlockArgs $args0 -End "r1s=$($v['end'])" -Want $want -Left 2 -NoVault -NoSecure }
$PvVault = @(
  @{ k = 'unreach'; d = 'Vault 닿지 않음(지속) → 5 s 뒤 1회 → WAIT vault-unreachable'; s = { $C['F']['status'] = 'down' }; end = 'WAIT vault-unreachable'; post = { Check 'status 2회 · 5 s 기다림 1회' ((Ev-Count 'vault:status') -eq 2 -and (Ev-Count 'sleep:5000') -eq 1) } }
  @{ k = 'garbage'; d = 'status 응답 해석 불가 → WAIT vault-unreachable'; s = { $C['F']['status'] = 'garbage' }; end = 'WAIT vault-unreachable' }
  @{ k = 'uninit'; d = 'Vault 미초기화 → STOP vault-uninitialized'; s = { $C['F']['status'] = 'uninit' }; end = 'STOP vault-uninitialized' }
  @{ k = 'sealed'; d = 'Vault sealed → STOP vault-sealed'; s = { $C['F']['status'] = 'sealed' }; end = 'STOP vault-sealed' }
  @{ k = 'status'; d = 'unsealed 인데 exit 1 → STOP vault-status'; s = { $C['F']['status'] = 'rc1' }; end = 'STOP vault-status' }
  @{ k = 'identity'; d = 'cluster_name 이 다른 Vault → STOP vault-identity(root 토큰을 묻지 않는다)'; s = { $C['cluster'] = 'vault-cluster-0badc0de' }; end = 'STOP vault-identity'; want = @('vault-cluster-0badc0de', $CLUSTER) }
  @{ k = 'identity-absent'; d = 'cluster_name 없음 → STOP vault-identity'; s = { $C['clusterAbsent'] = $true }; end = 'STOP vault-identity'; want = @('(없음)') }
  @{ k = 'identity-ctrl'; d = 'cluster_name 에 제어열 → STOP vault-identity · 화면 제어 문자 0'; s = { $C['cluster'] = $CLUSTER + [char]27 + ']52;c;QUJD' + [char]7 }; end = 'STOP vault-identity' } )
foreach ($v in $PvVault) {
  $want = @(); if ($v.ContainsKey('want')) { $want = @($v['want']) }
  # 변수 이름에 주의: 만든 스크립트블록은 Invoke-Case 안에서 동적 범위로 이름을 푼다(그 함수의 매개변수 · 지역 변수와 같은 이름이면 그것을 부른다)
  $pvPost = $v['post']; if ($null -eq $pvPost) { $pvPost = { } }
  $pvPost2 = [scriptblock]::Create("& `$pvPost; Check '입력 0(root 토큰 정지점까지 가지 않았다) · token lookup 0 · kv 0' ((Ev-First 'read:') -lt 0 -and (Ev-First 'vault:token-lookup') -lt 0 -and (Ev-First 'vault:meta-get') -lt 0 -and (Ev-First 'vault:kv-get') -lt 0)")
  Run-Case -Id "PV-R-$($v['k'])" -Desc "Vault 도달 · 신원 — $($v['d'])" -Group 'PV' -Setup $v['s'] -Inputs $IN_DEV -End "r1s=$($v['end'])" -Want $want -Left 2 -ClipFirst -Post $pvPost2 }
$PvTok = @(
  @{ k = 'empty'; d = 'root 토큰 빈 입력 → STOP input-empty(root-token) · lookup 0'; tok = ''; end = 'STOP input-empty(root-token)'; lookup = 0 }
  @{ k = 'form'; d = 'root 토큰 꼴 아님 → STOP token-form(Vault 로 보내지 않음)'; tok = 'zq7x-NoPrefix-k3wp9mlq'; end = 'STOP token-form'; lookup = 0 }
  @{ k = 'dsn-at-root'; d = 'Sentry DSN 을 root 토큰 자리에 → STOP token-form(Vault 로 보내지 않음)'; tok = $DSN1; end = 'STOP token-form'; lookup = 0 }
  @{ k = 'word-at-root'; d = '대상 env 단어(dev)를 root 토큰 자리에(정지점 차례 착각) → STOP token-form'; tok = 'dev'; end = 'STOP token-form'; lookup = 0 }
  @{ k = 'lookup'; d = 'root 아닌 토큰(lookup 403) → STOP token-lookup'; tok = $WRONG; end = 'STOP token-lookup'; lookup = 1 }
  @{ k = 'notroot'; d = '토큰 정책에 root 없음 → STOP token-not-root'; tok = $ROOT; s = { $C['policies'] = @('default') }; end = 'STOP token-not-root'; lookup = 1 } )
foreach ($v in $PvTok) {
  $s0 = $v['s']; if ($null -eq $s0) { $s0 = { } }
  $tkPost = [scriptblock]::Create("Check 'token lookup $($v['lookup'])회 · 대상 env 입력 0 · kv 0(토큰 판정에서 멈춤)' ((Ev-Count 'vault:token-lookup') -eq $($v['lookup']) -and (Ev-First 'read:plain') -lt 0 -and (Ev-First 'vault:meta-get') -lt 0 -and (Ev-First 'vault:kv-get') -lt 0)")
  Run-Case -Id "PV-R-$($v['k'])" -Desc "root 토큰 — $($v['d'])" -Group 'PV' -Setup $s0 -Inputs ([string[]]@([string]$v['tok'], 'dev')) -End "r1s=$($v['end'])" -Left 1 -ClipFirst -Post $tkPost }

# ---------------------------------------------------------------- EN: 대상 env 정지점(root 토큰 확인 뒤 · 가려진 입력 · Ordinal · 다듬지 않는다 · 그 env 의 경로 하나만 읽는다)
$enKv = { Seed-Kv $C $PD (KvD $DSN1) 3 }
$enNoKv = { Check '대상 env 중단: kv 호출 0 · 프롬프트 = root 토큰 · 대상 env 둘' ((Ev-First 'vault:meta-get') -lt 0 -and (Ev-First 'vault:kv-get') -lt 0 -and @($global:R['prompts']).Count -eq 2) }
Run-Case -Id 'EN-R-dev' -Desc 'dev(v3 set) · prod(v1 empty) → dev 를 고르면 dev 경로만(prod 호출 0) → present(env=dev, … set, version=3)' -Group 'EN' -Setup $enKv -Inputs $IN_DEV -EnvSel 'dev' -End 'r1s=present(env=dev, keys=dsn, dsn=set, version=3)' -ClipFirst
Run-Case -Id 'EN-R-prod' -Desc '같은 kv 에서 prod 를 고르면 prod 경로만(dev 호출 0) → present(env=prod, … empty, version=1)' -Group 'EN' -Setup $enKv -Inputs $IN_PROD -EnvSel 'prod' -End $R_OK_PROD -ClipFirst
Run-Case -Id 'EN-R-prod-set' -Desc 'prod v2 set · dev v1 empty → prod → present(env=prod, … set, version=2)' -Group 'EN' -Setup { Seed-Kv $C $PP (KvD $DSN2) 2 } -Inputs $IN_PROD -EnvSel 'prod' -End 'r1s=present(env=prod, keys=dsn, dsn=set, version=2)' -ClipFirst
Run-Case -Id 'EN-R-other-broken' -Desc 'prod 경로가 망가져 있어도(metadata 403 · kv get 403) dev 를 고르면 dev 만 읽는다 → 정상' -Group 'EN' -Setup { $C['F']['metaErr@prod'] = $true; $C['F']['getErr@prod'] = $true } -Inputs $IN_DEV -EnvSel 'dev' -End $R_OK_DEV -ClipFirst
$EnStop = @(
  @{ k = 'upper'; w = 'DEV'; d = '대문자 DEV(대소문자 구분)' }
  @{ k = 'upper-prod'; w = 'PROD'; d = '대문자 PROD' }
  @{ k = 'trail'; w = 'dev '; d = '뒤 공백(다듬지 않는다)' }
  @{ k = 'lead'; w = ' prod'; d = '앞 공백' }
  @{ k = 'empty'; w = ''; d = '빈 입력' }
  # 사례 id 에 입력 낱말을 넣지 않는다 — id 는 픽스처 경로(HOME 등 env 값 · 사건)에 들어가 그 낱말 바늘이 거짓 양성이 된다
  @{ k = 'word'; w = 'staging'; d = '그 밖 낱말 staging(입력 미출력)' }
  @{ k = 'both'; w = 'dev prod'; d = '둘 다(입력 미출력)' } )
foreach ($v in $EnStop) {
  Run-Case -Id "EN-R-$($v['k'])" -Desc "대상 env — $($v['d']) → STOP aborted(env) · kv 0" -Group 'EN' -Inputs ([string[]]@($ROOT, [string]$v['w'])) -End 'r1s=STOP aborted(env)' -Want @('STOP 대상 env 가 dev · prod 가 아니다') -ClipFirst -Post $enNoKv }
Run-Case -Id 'EN-R-root' -Desc 'root 토큰을 대상 env 자리에 다시 붙임 → STOP aborted(env) · 입력 미출력(노출 0)' -Group 'EN' -Inputs ([string[]]@($ROOT, $ROOT)) -End 'r1s=STOP aborted(env)' -ClipFirst -Post $enNoKv
Run-Case -Id 'EN-R-dsn' -Desc 'Sentry DSN 을 대상 env 자리에 → STOP aborted(env) · 입력 미출력(노출 0)' -Group 'EN' -Inputs ([string[]]@($ROOT, $DSN1)) -End 'r1s=STOP aborted(env)' -ClipFirst -Post $enNoKv

# ---------------------------------------------------------------- R(판정 · 쓰기 0 · 값 · 해시 · 길이 미출력 · 고른 env 경로 하나 · 재시도 0)
function CaseR { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [string]$EnvSel = 'dev', [hashtable]$Env = @{})
  $in = $IN_DEV; if (SEq $EnvSel 'prod') { $in = $IN_PROD }
  Run-Case -Id $Id -Desc $Desc -Group 'R' -Setup $Setup -Inputs $in -EnvSel $EnvSel -End $End -Want $Want -NotWant $NotWant -Post $Post -Env $Env -ClipFirst }
$rOne = { Check 'metadata get 1회 · kv get ≤ 1회(재시도 0)' ((Ev-Count 'vault:meta-get:') -eq 1 -and (Ev-Count 'vault:kv-get:') -le 1) }
$rNoGet = { Check 'kv get 0(데이터를 읽지 않는다)' ((Ev-First 'vault:kv-get') -lt 0) }
$NS = '문자열이 아니다(수 · null · 배열 · 객체 · 참거짓'
$BS = '공백 없는 인쇄 가능 ASCII 도 아니다(공백 · 제어 문자 · 비 ASCII'
CaseR 'R-01' 'T075 시드 그대로(dev v1 dsn 빈 값) → present(env=dev, … empty, version=1) — W 전' { } $R_OK_DEV -Post $rOne
CaseR 'R-02' 'dev v2 = DSN → present(… set, version=2) — W 뒤 · 값 · 해시 · 길이 미출력' { Seed-Kv $C $PD (KvD $DSN1) 2 } 'r1s=present(env=dev, keys=dsn, dsn=set, version=2)' -Post $rOne
CaseR 'R-03' 'prod v2 = DSN → present(env=prod, … set, version=2)' { Seed-Kv $C $PP (KvD $DSN2) 2 } 'r1s=present(env=prod, keys=dsn, dsn=set, version=2)' -EnvSel 'prod' -Post $rOne
CaseR 'R-04' 'dev v2 = 다시 빈 값 → present(… empty, version=2)(판정은 그대로 — 끝 줄을 보고 사람이)' { Seed-Kv $C $PD (KvD '') 2 } 'r1s=present(env=dev, keys=dsn, dsn=empty, version=2)'
CaseR 'R-05' 'dev 경로 없음 → STOP env=dev absent(T075 시드가 있어야 한다 · 만들지 않는다) · kv get 0' { [void]$C['kv'].Remove($PD) } 'r1s=STOP env=dev absent' @('경로가 없다', 'SecretSyncedError') -Post { & $rOne; & $rNoGet }
CaseR 'R-06' 'prod 경로 없음 → STOP env=prod absent' { [void]$C['kv'].Remove($PP) } 'r1s=STOP env=prod absent' -EnvSel 'prod' -Post $rNoGet
CaseR 'R-07' 'dev 현재 판 삭제 예약(v2 deletion_time) → STOP env=dev dead(version=2) · kv get 0' { Seed-Kv $C $PD (KvD $DSN1) 2 '2026-12-15T00:00:00Z' } 'r1s=STOP env=dev dead(version=2)' @('deletion_time') -Post $rNoGet
CaseR 'R-08' 'dev 현재 판 파기(v1 destroyed) → STOP env=dev dead(version=1)' { Seed-Kv $C $PD (KvD '') 1 '' $true } 'r1s=STOP env=dev dead(version=1)' @('파기') -Post $rNoGet
CaseR 'R-09' 'dev current_version 0(메타데이터만) → STOP env=dev dead(version=0)' { Seed-Kv $C $PD (KvD '') 0 } 'r1s=STOP env=dev dead(version=0)' -Post $rNoGet
CaseR 'R-10' 'dev 키 둘(dsn + 여분) → STOP present-unexpected · 여분 이름 미출력' { $m = KvD ''; $m['zz_note_x'] = 'zr10-x7q2-k9m4-p3v6'; Seed-Kv $C $PD $m 1 } 'r1s=STOP env=dev present-unexpected' @('모자람: 없음', '여분 1개') @('zz_note_x')
CaseR 'R-11' 'dev 키 이름이 다르다(zz_dsn) → STOP present-unexpected · 모자람 이름만' { Seed-Kv $C $PD ([ordered]@{ zz_dsn = $DSN1 }) 1 } 'r1s=STOP env=dev present-unexpected' @('모자람: dsn', '여분 1개') @('zz_dsn')
CaseR 'R-12' 'dev data 가 빈 객체(키 0) → STOP present-unexpected' { Seed-Kv $C $PD ([ordered]@{}) 1 } 'r1s=STOP env=dev present-unexpected' @('모자람: dsn', '여분 0개')
CaseR 'R-13' 'dsn = null → STOP present-unexpected(문자열 아님)' { Seed-Kv $C $PD (KvD $null) 1 } 'r1s=STOP env=dev present-unexpected' @($NS)
CaseR 'R-14' 'dsn = 수 → STOP present-unexpected(문자열 아님)' { Seed-Kv $C $PD (KvD 42) 1 } 'r1s=STOP env=dev present-unexpected' @($NS)
CaseR 'R-15' 'dsn = 참거짓 → STOP present-unexpected(문자열 아님)' { Seed-Kv $C $PD (KvD $true) 1 } 'r1s=STOP env=dev present-unexpected' @($NS)
CaseR 'R-16' 'dsn = [""](빈 문자열 하나인 배열 — 출력 파이프라인이 펼치면 「빈 값」으로 잘못 읽는 꼴) → STOP present-unexpected(문자열 아님)' { Seed-Kv $C $PD (KvD @('')) 1 } 'r1s=STOP env=dev present-unexpected' @($NS)
CaseR 'R-17' 'dsn = [DSN](DSN 하나인 배열) → STOP present-unexpected(문자열 아님)' { Seed-Kv $C $PD (KvD @($DSN1)) 1 } 'r1s=STOP env=dev present-unexpected' @($NS)
CaseR 'R-18' 'dsn = [](빈 배열) → STOP present-unexpected(문자열 아님)' { Seed-Kv $C $PD (KvD @()) 1 } 'r1s=STOP env=dev present-unexpected' @($NS)
CaseR 'R-19' 'dsn = 객체 → STOP present-unexpected(문자열 아님)' { Seed-Kv $C $PD (KvD ([ordered]@{ url = $DSN1 })) 1 } 'r1s=STOP env=dev present-unexpected' @($NS)
CaseR 'R-20' 'dsn = 공백 하나 → STOP present-unexpected(빈 값으로 보지 않는다)' { Seed-Kv $C $PD (KvD ' ') 1 } 'r1s=STOP env=dev present-unexpected' @($BS)
CaseR 'R-21' 'dsn = DSN + 뒤 공백 → STOP present-unexpected' { Seed-Kv $C $PD (KvD ($DSN1 + ' ')) 2 } 'r1s=STOP env=dev present-unexpected' @($BS)
CaseR 'R-22' 'dsn = 앞 공백 + DSN → STOP present-unexpected' { Seed-Kv $C $PD (KvD (' ' + $DSN1)) 2 } 'r1s=STOP env=dev present-unexpected' @($BS)
CaseR 'R-23' 'dsn = DSN 가운데 공백 → STOP present-unexpected' { Seed-Kv $C $PD (KvD ($DSN1.Replace('@', ' @'))) 2 } 'r1s=STOP env=dev present-unexpected' @($BS)
CaseR 'R-24' 'dsn = DSN + 줄바꿈 → STOP present-unexpected' { Seed-Kv $C $PD (KvD ($DSN1 + "`n")) 2 } 'r1s=STOP env=dev present-unexpected' @($BS)
CaseR 'R-25' 'dsn = DSN + TAB → STOP present-unexpected' { Seed-Kv $C $PD (KvD ($DSN1 + "`t")) 2 } 'r1s=STOP env=dev present-unexpected' @($BS)
CaseR 'R-26' 'dsn = BOM + DSN → STOP present-unexpected(보이지 않는 글자)' { Seed-Kv $C $PD (KvD ($BOM + $DSN1)) 2 } 'r1s=STOP env=dev present-unexpected' @($BS)
CaseR 'R-27' 'dsn = @ 를 전각 글자로 → STOP present-unexpected(비 ASCII)' { Seed-Kv $C $PD (KvD ($DSN1.Replace('@', $FULLAT))) 2 } 'r1s=STOP env=dev present-unexpected' @($BS)
CaseR 'R-28' 'dsn = DSN + NUL → STOP present-unexpected(제어 문자)' { Seed-Kv $C $PD (KvD ($DSN1 + $NUL)) 2 } 'r1s=STOP env=dev present-unexpected' @($BS)
CaseR 'R-29' 'dev metadata 403 → STOP env=dev read-error(metadata) · 재시도 0' { $C['F']['metaErr@dev'] = $true } 'r1s=STOP env=dev read-error(metadata)' @('metadata 조회 exit=2', 'permission denied') -Post { & $rOne; & $rNoGet }
CaseR 'R-30' 'dev metadata 응답 꼴이 다르다(data 가 객체 아님) → STOP read-error(metadata)' { $C['F']['metaGarbage@dev'] = $true } 'r1s=STOP env=dev read-error(metadata)' @('current_version 이 정수가 아니다') -Post $rNoGet
CaseR 'R-31' 'dev kv get 403 → STOP env=dev read-error(kv-get) · 재시도 0' { Seed-Kv $C $PD (KvD $DSN1) 2; $C['F']['getErr@dev'] = $true } 'r1s=STOP env=dev read-error(kv-get)' @('kv get exit=2') -Post $rOne
CaseR 'R-32' 'dev data.data 가 객체 아님 → STOP read-error(kv-get)' { $C['F']['getShape@dev'] = 'array' } 'r1s=STOP env=dev read-error(kv-get)' @('객체가 아니다')
CaseR 'R-33' 'Vault 한 번 닿지 않음 → 5 s 뒤 다시 → 진행' { $C['statusSeq'] = @('down') } $R_OK_DEV -Post { Check 'status 2회 · 5 s 기다림 1회' ((Ev-Count 'vault:status') -eq 2 -and (Ev-Count 'sleep:5000') -eq 1) }
CaseR 'R-34' 'status 응답에 제어열(server 판) → 화면 제어 문자 0 · 진행' { $C['F']['status'] = 'ctrl' } $R_OK_DEV
CaseR 'R-35' 'VAULT_ADDR=http://127.0.0.1:18200 이 미리 있다 → 진행 · 블록이 지우지 않는다(창의 것)' { } $R_OK_DEV -Env @{ VAULT_ADDR = 'http://127.0.0.1:18200' }
CaseR 'R-36' 'dsn = 공백 없는 인쇄 가능 ASCII 약 1,500자(DSN 꼴 아님) → set(R 은 꼴 · 길이를 보지 않는다 — W 가 넣을 때 · 기동이 본다)' { Seed-Kv $C $PD (KvD ($DSN1 + ('/x' * 700))) 2 } 'r1s=present(env=dev, keys=dsn, dsn=set, version=2)'
CaseR 'R-37' 'dsn = Vault 토큰 꼴(hvs. — 잘못 넣은 값) → set(R 은 꼴을 보지 않는다 · 값 미출력)' { Seed-Kv $C $PD (KvD $WRONG) 2 } 'r1s=present(env=dev, keys=dsn, dsn=set, version=2)'
# 판정 STOP 끝 줄의 env 칸 — 갈래마다 prod 짝(리뷰 2026-12-17: dev 사례만으로는 그 줄의 env 를 dev 로 굳힌 회귀가 산다 · 변이 mR-*-env 를 이 짝이 잡는다 · dev 경로는 기본 v1 빈 값 그대로)
CaseR 'R-38' 'prod 현재 판 삭제 예약(v2 deletion_time) → STOP env=prod dead(version=2) · kv get 0' { Seed-Kv $C $PP (KvD $DSN2) 2 '2026-12-15T00:00:00Z' } 'r1s=STOP env=prod dead(version=2)' @('deletion_time') -EnvSel 'prod' -Post $rNoGet
CaseR 'R-39' 'prod 키 둘(dsn + 여분) → STOP env=prod present-unexpected · 여분 이름 미출력' { $m = KvD ''; $m['zz_note_y'] = 'zr39-y4q8-k2m7-p5v1'; Seed-Kv $C $PP $m 1 } 'r1s=STOP env=prod present-unexpected' @('모자람: 없음', '여분 1개') @('zz_note_y') -EnvSel 'prod'
CaseR 'R-40' 'prod dsn = [""](펼치면 빈 값으로 읽히는 꼴) → STOP env=prod present-unexpected(문자열 아님)' { Seed-Kv $C $PP (KvD @('')) 1 } 'r1s=STOP env=prod present-unexpected' @($NS) -EnvSel 'prod'
CaseR 'R-41' 'prod dsn = DSN + 뒤 공백 → STOP env=prod present-unexpected(글자 셋 밖)' { Seed-Kv $C $PP (KvD ($DSN2 + ' ')) 2 } 'r1s=STOP env=prod present-unexpected' @($BS) -EnvSel 'prod'
CaseR 'R-42' 'prod metadata 403 → STOP env=prod read-error(metadata) · 재시도 0' { $C['F']['metaErr@prod'] = $true } 'r1s=STOP env=prod read-error(metadata)' @('metadata 조회 exit=2', 'permission denied') -EnvSel 'prod' -Post { & $rOne; & $rNoGet }
CaseR 'R-43' 'prod kv get 403 → STOP env=prod read-error(kv-get) · 재시도 0' { Seed-Kv $C $PP (KvD $DSN2) 2; $C['F']['getErr@prod'] = $true } 'r1s=STOP env=prod read-error(kv-get)' @('kv get exit=2') -EnvSel 'prod' -Post $rOne

# ---------------------------------------------------------------- ERR: 예상 밖 예외(catch 0 — finally 가 STOP error(<단계>) 를 끝 줄로 낸 뒤 예외가 블록 밖으로)
Run-Case -Id 'ERR-R-status' -Desc '예상 밖 예외(vault status 가 던진다) → r1s=STOP error(vault) · 입력 0' -Group 'ERR' -Setup { $C['F']['throw'] = 'status' } -Inputs $IN_DEV -End 'r1s=STOP error(vault)' -Left 2 -NoSecure -Throws
Run-Case -Id 'ERR-R-env' -Desc '예상 밖 예외(대상 env 입력이 던진다) → r1s=STOP error(env) · kv 0' -Group 'ERR' -Setup { $C['F']['throw'] = 'env' } -Inputs $IN_DEV -End 'r1s=STOP error(env)' -Left 1 -Throws
Run-Case -Id 'ERR-R-meta' -Desc '예상 밖 예외(kv metadata get 이 던진다) → r1s=STOP error(judge)' -Group 'ERR' -Setup { $C['F']['throw'] = 'meta' } -Inputs $IN_DEV -EnvSel 'dev' -End 'r1s=STOP error(judge)' -Throws
Run-Case -Id 'ERR-R-get' -Desc '예상 밖 예외(kv get 이 던진다 · dev 에 DSN 이 있다) → r1s=STOP error(judge) · 예외 글자 · $Error 에 값 0' -Group 'ERR' -Setup { Seed-Kv $C $PD (KvD $DSN1) 2; $C['F']['throw'] = 'get' } -Inputs $IN_DEV -EnvSel 'dev' -End 'r1s=STOP error(judge)' -Throws

# ================================================================ 결과
if ($List) { $Listed | ForEach-Object { Write-Host $_ }; Write-Host ("사례 {0}개" -f $Listed.Count); exit 0 }
$HomeAfter = Home-Listing
$homeSame = SEq ($HomeBefore -join "`n") ($HomeAfter -join "`n")
$canary = Canary-Scan @($RunDir)
Write-Host "`n=== T100 블록 하네스 결과(실행 ID $RunId · 블록 디렉터리 $(if ($Dir) { '사본' } else { '원본' })) ==="
foreach ($r in $Results) { Write-Host ("{0} {1,-22} ({2,3}/{3,3}) {4}{5}" -f $(if ($r.pass) { 'PASS' } else { 'FAIL' }), $r.id, ($r.total - $r.failed), $r.total, $r.desc, $(if ($r.pass) { '' } else { "`n        ↳ " + $r.detail })) }
Write-Host "`n=== 묶음별 ==="
foreach ($gname in @($Results | ForEach-Object { $_.group } | Select-Object -Unique)) {
  $rs = @($Results | Where-Object { SEq $_.group $gname }); $ok = @($rs | Where-Object { $_.pass }).Count
  Write-Host ("{0,-4} 사례 {1,3} · 초록 {2,3} · 빨강 {3,3}" -f $gname, $rs.Count, $ok, ($rs.Count - $ok)) }
$pc = @($Results | Where-Object { $_.pass }).Count
$at = ($Results | Measure-Object -Property total -Sum).Sum; if ($null -eq $at) { $at = 0 }
$af = ($Results | Measure-Object -Property failed -Sum).Sum; if ($null -eq $af) { $af = 0 }
Write-Host "`nSELF-home(실제 프로필 .kube 맨 위 · .cloudflared 전부 — 이름 · 시각만): $(if ($homeSame) { '전후 같음' } else { '달라졌다 — 멈추고 보고' }) · 항목 $($HomeBefore.Count)"
Write-Host (Canary-Line $canary)
Write-Host ("사례 PASS {0} / {1} · 단언 PASS {2} / {3} · {4} s · 실행 ID {5}" -f $pc, $Results.Count, ($at - $af), $at, [Math]::Round($Clock.Elapsed.TotalSeconds, 1), $RunId)
if ($pc -eq $Results.Count -and $Results.Count -gt 0 -and $homeSame -and $canary.ok) { exit 0 } else { exit 1 }
