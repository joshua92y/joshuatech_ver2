param([string]$Work = '', [string]$Only = '', [string]$Show = '', [string]$Dir = '', [switch]$List, [switch]$Mutate, [string]$Child = '')
# ===== T098 운영자 블록 모의 하네스 — R(r1-gc-kv-judge.ps1) · W(w1-gc-kv-seed.ps1) — kv/platform/grafana-cloud(키 7) =====
# 꼴 선례: ../t080-blocks/harness.ps1(모의 함수 · 정적 관문 · 노출 바늘 · 공통 사후 조건 — 그 파일은 고치지 않는다).
# T080 과 다른 점(사용자 기록 2026-12-11 「하네스 홈 격리」): 런타임 사례마다 블록을 **자식 pwsh 프로세스**에서 돌린다.
#   자식 env = 허용 목록으로 새로 만든다(리뷰 2026-12-16 — 실행자 env 를 물려받지 않는다): 부모 값을 옮기는 시스템 이름(SystemRoot · windir · SystemDrive · ComSpec · PATHEXT · OS ·
#   NUMBER_OF_PROCESSORS · PROCESSOR_*) + HOME · USERPROFILE · HOMEDRIVE · HOMEPATH · APPDATA · LOCALAPPDATA · TEMP · TMP · OneDrive* = 사례 픽스처(<Work>\run-<실행 ID>\<사례>\home) 아래 ·
#   PATH = 함정 디렉터리(.cmd — 불리면 표식 파일) + 실물 vault · kubectl · tofu · oci · gh 가 있는 디렉터리를 뺀 PATH · KUBECONFIG = 없는 경로 · PSModulePath = $PSHOME\Modules ·
#   POWERSHELL_TELEMETRY_OPTOUT=1 · POWERSHELL_UPDATECHECK=Off + 사례가 준 env 만(그 밖 이름 = 사례마다 빨강).
#   자식은 이 파일의 -Child 모드다: 모의 함수(vault · Read-Host · Set-Clipboard · 레지스트리 읽기 · 모듈 · Get-Command · Test-Path · Get-Content · Remove-Item ·
#   Set-PSDebug · Start-Sleep · 쓰기 · 프로세스 · 네트워크 명령 = 위반)를 정의한 뒤 & <블록> *>&1 로 돌리고, 화면 줄 · 사건 · 입력 기록(값 없음) · vault argv ·
#   클립보드 쓰기 · $Error · 바뀐 전역 · env 이름(값 아님)을 ctl\result.json 에, 모의 kv 상태를 ctl\kv-out.json 에 남긴다. env 값은 파일로 내보내지 않는다 —
#   호출 시점 · 블록 뒤 env 는 자식이 부모가 준 바늘(case.json — 가짜 값 파생)로 자기 메모리에서 대조하고 첫 바늘의 길이만 쓴다.
#   부모는 그 결과와 픽스처 홈 아래 모든 파일에서 심은 값(바늘)을 찾는다 — 화면 · stdout · stderr · argv · 파일 · 클립보드 · $Error · env · 전역.
# 실물 Vault · 클러스터 · 네트워크 · 실물 클립보드 · 콘솔 입력 · 레지스트리 쓰기 0. 하네스 시작 · 끝에 실제 프로필의 .kube(맨 위 항목) · .cloudflared(전부) 목록 —
#   이름 · 수정 시각만(내용 0) — 을 대조한다(SELF-home — 다르면 exit 1). 끝에 이 실행 디렉터리 아래 모든 파일에서 실행자 env 표지(HX_T098_CANARY) 값을 찾는다(SELF-canary — 있으면 exit 1).
# 이 하네스는 파일을 지우지 않는다: 사례 픽스처는 -Work 아래 run-<실행 ID> 에 남는다(늘 스크래치를 -Work 로 준다 · 실행자 env 값은 들어 있지 않다 — 다 본 뒤 지워도 된다).
# 사용: pwsh -NoProfile -File <저장소>\specs\003-platform-foundation\design\t098-blocks\harness.ps1 -Work <스크래치> [-Only '<사례 패턴,…>'] [-Show '<사례 패턴>'] [-Dir <블록 사본 디렉터리>] [-List]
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
  foreach ($n in 'HxEvents', 'HxPrompts', 'HxReads', 'HxArgv', 'HxClip', 'HxViol', 'HxEnvAt', 'HxPuts', 'HxItems', 'HxRetry') { Set-Variable -Scope Global -Name $n -Value ([System.Collections.ArrayList]::new()) }
  $global:HxItemCount = 0
  $global:HxInputs = [System.Collections.Queue]::new(); foreach ($x in @($HxC['inputs'])) { $global:HxInputs.Enqueue([string]$x) }
  $global:HxStatusSeq = [System.Collections.Queue]::new(); foreach ($x in @($HxC['statusSeq'])) { $global:HxStatusSeq.Enqueue([string]$x) }
  $global:HxKv = $HxC['kv']; if ($null -eq $global:HxKv) { $global:HxKv = @{} }
  $global:HxF = $HxC['F']
  $global:HxMeta = @{}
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
  # env 노출 검사(VAULT_TOKEN · 사례가 준 이름 밖): 이름=값 글자는 이 자식 메모리에서만 만들고 바늘(부모가 case.json 에 넣은 가짜 값 파생)과 대조한다 —
  #   결과 파일에는 첫 바늘의 길이만 쓴다(env 값을 파일로 내보내지 않는다 · 리뷰 2026-12-16 — 실행자 자격이 결과 파일에 남던 결함)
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
  # ---- 모의 vault(메모리 kv v2 — 경로 → 판 · 메타데이터 · soft delete · destroy · CAS · 결함 손잡이 HxF)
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
  function global:HxMetaCount { param([string]$path) $n = 0; if ($global:HxMeta.ContainsKey($path)) { $n = [int]$global:HxMeta[$path] }; $n }
  function global:HxWriteKv { param([string]$path, $data)
    if (-not $global:HxKv.ContainsKey($path)) { $global:HxKv[$path] = @{ current = 0; versions = @{} } }
    $n = [int]$global:HxKv[$path]['current'] + 1
    $global:HxKv[$path]['versions'][[string]$n] = @{ data = $data; deletion_time = ''; destroyed = $false }
    $global:HxKv[$path]['current'] = $n }
  function global:HxRace { param([string]$path) $d = [ordered]@{}; foreach ($k in @($global:HxC['raceData'].Keys)) { $d[[string]$k] = $global:HxC['raceData'][$k] }; HxWriteKv $path $d; HxEv "race:$path" }
  function global:HxMetaObj { param([string]$path)
    $e = $global:HxKv[$path]
    $vers = [ordered]@{}
    foreach ($k in @(@($e['versions'].Keys) | Sort-Object { [int]$_ })) { $v = $e['versions'][$k]; $vers[[string]$k] = [ordered]@{ created_time = '2026-12-16T00:00:00Z'; deletion_time = [string]$v['deletion_time']; destroyed = [bool]$v['destroyed'] } }
    [ordered]@{ request_id = 'mock-req'; lease_id = ''; lease_duration = 0; renewable = $false
      data = [ordered]@{ cas_required = $false; created_time = '2026-12-16T00:00:00Z'; current_version = [int]$e['current']; custom_metadata = $null; delete_version_after = '0s'; max_versions = 0; oldest_version = 1; updated_time = '2026-12-16T00:00:00Z'; versions = $vers }; warnings = $null } }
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
    $global:HxMeta[$path] = (HxMetaCount $path) + 1
    if (HxSEq $global:HxF['throw'] 'meta') { throw '하네스 모의: 예상 밖 예외(vault kv metadata get — ERR 사례)' }
    if (-not (HxHasFlag $p['flags'] '-format=json') -or @($p['flags']).Count -ne 1 -or @($p['trailing']).Count -gt 0) { HxBad "kv metadata get 인자 꼴: $(@($rest) -join ' ')"; $global:LASTEXITCODE = 1; return }
    if (HxNeedAuth) { $global:LASTEXITCODE = 2; return }
    $r = HxKvRest $path
    $after = $global:HxF['metaErrAfter']
    if ($global:HxF['metaErr'] -or ($null -ne $after -and (HxMetaCount $path) -gt [int]$after)) { HxStderr @("Error reading kv/metadata/${r}: Error making API request.", '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
    if ($global:HxF['metaGarbage']) { $global:LASTEXITCODE = 0; return '{"data": "not-an-object"}' }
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
    $afterPut = $global:HxPuts.Count -gt 0
    if (-not $afterPut -and $global:HxF['getErr']) { HxStderr @("Error reading kv/data/${r}: Error making API request.", '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
    if ($afterPut -and (HxSEq $global:HxF['tamper'] 'rbfail')) { HxStderr @("Error reading kv/data/${r}: Error making API request.", '', 'Code: 500. Errors:', '', '* internal error'); $global:LASTEXITCODE = 2; return }
    if ($afterPut -and (HxSEq $global:HxF['tamper'] 'rbnodata')) { $global:LASTEXITCODE = 0; return (HxJson ([ordered]@{ request_id = 'mock-req'; data = [ordered]@{ data = $null; metadata = $null }; warnings = $null })) }
    if (-not $global:HxKv.ContainsKey($path)) { HxStderr @("No value found at kv/data/$r"); $global:LASTEXITCODE = 2; return }
    $e = $global:HxKv[$path]
    $cur = [int]$e['current']
    $v = $e['versions'][[string]$cur]
    if ($null -eq $v -or [bool]$v['destroyed'] -or -not [string]::IsNullOrEmpty([string]$v['deletion_time'])) { HxStderr @("No value found at kv/data/$r"); $global:LASTEXITCODE = 2; return }
    $verOut = $cur
    if ($afterPut -and (HxSEq $global:HxF['tamper'] 'rbver')) { $verOut = $cur + 1 }
    $data = $v['data']
    if (-not $afterPut -and (HxSEq $global:HxF['getShape'] 'array')) { $data = @('mock-not-an-object') }
    $global:LASTEXITCODE = 0
    HxJson ([ordered]@{ request_id = 'mock-req'; lease_id = ''; lease_duration = 0; renewable = $false
        data = [ordered]@{ data = $data; metadata = [ordered]@{ created_time = '2026-12-16T00:00:00Z'; custom_metadata = $null; deletion_time = ''; destroyed = $false; version = $verOut } }; warnings = $null }) }
  function global:HxKvList { param($rest)
    $p = HxSplit $rest
    $path = [string]$p['path']
    HxEv "vault:kv-list:$path"
    if (-not $global:HxC['allow']['list']) { HxBad "kv list(이 블록은 LIST 하지 않는다): $path"; $global:LASTEXITCODE = 1; return }
    if (-not (HxHasFlag $p['flags'] '-format=json') -or @($p['flags']).Count -ne 1 -or @($p['trailing']).Count -gt 0) { HxBad "kv list 인자 꼴: $(@($rest) -join ' ')"; $global:LASTEXITCODE = 1; return }
    if (HxNeedAuth) { $global:LASTEXITCODE = 2; return }
    if ($global:HxF['listErr']) { HxStderr @('Error listing kv/metadata/platform/grafana-cloud: Error making API request.', '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
    $names = @($global:HxC['list'])
    # 빈 LIST(T099 보정 2026-12-16 · vault v2.1.0 command/kv_list.go): -format=json 이면 비-table 갈래가 빈 맵을 OutputData 로 낸 뒤 exit 2(stderr 0 — 출력 글자 {} 는
    #   OutputData 를 읽지 않은 추론) · table 꼴이면 stderr 「No value found at …」 + exit 2. 기본 = 블록이 쓰는 -format=json 꼴(json) · 옛 모형 = stderr · jsonErr = {} 와 stderr 오류 줄이 함께
    if ($names.Count -eq 0) {
      $le = [string]$global:HxC['listEmpty']
      if (HxSEq $le 'stderr') { HxStderr @('No value found at kv/metadata/' + (HxKvRest $path).TrimEnd('/')); $global:LASTEXITCODE = 2; return }
      if (HxSEq $le 'jsonErr') { HxStderr @('Error listing kv/metadata/platform/grafana-cloud: Error making API request.', '', 'Code: 403. Errors:', '', '* permission denied') }
      $global:LASTEXITCODE = 2; return '{}' }
    $global:LASTEXITCODE = 0
    HxJson ([string[]]@($names)) }
  function global:HxKvPut { param($rest, $stdin)
    $p = HxSplit $rest
    $path = [string]$p['path']
    $cas = $null
    foreach ($f in @($p['flags'])) { if ($f -cmatch '\A-cas=[0-9]{1,9}\z') { $cas = [int]$f.Substring(5) } else { HxBad "kv put 플래그: $f" } }
    $body = (@($stdin | ForEach-Object { [string]$_ }) -join "`n")
    $isStdin = (@($p['trailing']).Count -eq 1 -and (HxSEq (HxAt $p['trailing'] 0) '-'))
    $obj = $null
    try { $obj = $body | ConvertFrom-Json -AsHashtable } catch { $obj = $null }
    $keysSent = @(); if ($obj -is [System.Collections.IDictionary]) { $keysSent = @(@($obj.Keys) | ForEach-Object { [string]$_ }) }
    [void]$global:HxPuts.Add([ordered]@{ path = $path; cas = $cas; stdin = $isStdin; keys = $keysSent; trailing = @($p['trailing']).Count; bodyLines = @($stdin).Count })
    HxEv "vault:put:$path"
    if (-not $global:HxC['allow']['put']) { HxBad "kv put 호출(판정 블록은 쓰지 않는다): $path"; $global:LASTEXITCODE = 1; return }
    if (HxSEq $global:HxF['throw'] 'put') { throw '하네스 모의: 예상 밖 예외(vault kv put — ERR 사례)' }
    if (-not $isStdin -or $null -eq $cas) { HxBad 'kv put 꼴(-cas=<n> · 값은 stdin - 로만 — argv 값 0)'; $global:LASTEXITCODE = 1; return }
    if (HxNeedAuth) { $global:LASTEXITCODE = 2; return }
    if ($obj -isnot [System.Collections.IDictionary]) { HxBad 'kv put stdin 이 JSON 객체가 아니다'; $global:LASTEXITCODE = 1; return }
    $r = HxKvRest $path
    $mode = [string]$global:HxF['put']
    $lost = @("Error writing data to kv/data/${r}: Put `"$($global:HxAddr)/v1/kv/data/$r`": context deadline exceeded (Client.Timeout exceeded while awaiting headers)")
    $casMsg = @("Error writing data to kv/data/${r}: Error making API request.", '', "URL: PUT $($global:HxAddr)/v1/kv/data/$r", 'Code: 400. Errors:', '', '* check-and-set parameter did not match the current version')
    if (HxSEq $mode 'fail') { HxStderr @("Error writing data to kv/data/${r}: Error making API request.", '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
    if (HxSEq $mode 'cas') { HxRace $path; HxStderr $casMsg; $global:LASTEXITCODE = 2; return }
    if (HxSEq $mode 'casPhantom') { HxStderr $casMsg; $global:LASTEXITCODE = 2; return }
    if (HxSEq $mode 'raceSilent') { HxRace $path; HxStderr $lost; $global:LASTEXITCODE = 2; return }
    $cur = 0; if ($global:HxKv.ContainsKey($path)) { $cur = [int]$global:HxKv[$path]['current'] }
    if ($cas -ne $cur) { HxStderr $casMsg; $global:LASTEXITCODE = 2; return }
    $data = [ordered]@{}
    foreach ($k in @($obj.Keys)) { $data[[string]$k] = $obj[$k] }
    if (HxSEq $global:HxF['tamper'] 'extraKey') { $data['note'] = 'mock-extra-key' }
    if (HxSEq $global:HxF['tamper'] 'value') { $data['token'] = [string]$global:HxC['tamperToken'] }
    HxWriteKv $path $data
    if (HxSEq $mode 'lost') { HxStderr $lost; $global:LASTEXITCODE = 2; return }
    # 첫 요청이 이 실행의 값으로 v1 을 기록한 뒤 CAS 거부가 돌아온다(CLI 가 다시 보낸 요청이 걸린 꼴 — VAULT_MAX_RETRIES 와 무관하게 강제 · 남는 경우의 모형)
    if (HxSEq $mode 'commitCas') { HxStderr $casMsg; $global:LASTEXITCODE = 2; return }
    # 실물 CLI 모형(리뷰 2026-12-16): 첫 요청 기록 뒤 응답 유실 — VAULT_MAX_RETRIES=0 이면 다시 보내지 않아 그 오류가 그대로 · 아니면(기본 2) 다시 보낸 요청이 CAS 에 걸린다
    if (HxSEq $mode 'retryLost') { if (HxSEq $env:VAULT_MAX_RETRIES '0') { HxStderr $lost } else { HxEv 'mock:cli-resend'; HxStderr $casMsg }; $global:LASTEXITCODE = 2; return }
    if (HxSEq $mode 'weird') { HxRace $path; HxStderr $lost; $global:LASTEXITCODE = 2; return }
    $global:LASTEXITCODE = 0
    @('== Secret Path ==', "kv/data/$r", '', '======= Metadata =======', 'Key                Value', '---                -----', "version            $($global:HxKv[$path]['current'])") }
  function global:vault {
    $stdin = @($input)
    $a = @($args | ForEach-Object { [string]$_ })
    $line = $a -join ' '
    [void]$global:HxArgv.Add($line)
    # 호출 시점 VAULT_MAX_RETRIES(비밀 아님 — 부모가 「kv put = 0 · 그 밖 = 없음」을 본다)
    [void]$global:HxRetry.Add([ordered]@{ cmd = ((@($a | Select-Object -First 2)) -join ' '); retries = $(if ($null -eq $env:VAULT_MAX_RETRIES) { '(absent)' } else { [string]$env:VAULT_MAX_RETRIES }) })
    HxSnapEnv 'vault'
    $global:LASTEXITCODE = 0
    $isPut = (HxSEq (HxAt $a 0) 'kv') -and (HxSEq (HxAt $a 1) 'put')
    if ($stdin.Count -gt 0 -and -not $isPut) { HxBad "put 이 아닌 vault 호출에 stdin: $line" }
    if ((HxSEq (HxAt $a 0) 'version') -and $a.Count -eq 1) { HxEv 'vault:version'; return 'Vault v0.0.0-mock (harness)' }
    if (HxSEq (HxAt $a 0) 'status') { return (HxStatus @($a | Select-Object -Skip 1)) }
    if ((HxSEq (HxAt $a 0) 'token') -and (HxSEq (HxAt $a 1) 'lookup')) { return (HxLookup @($a | Select-Object -Skip 2)) }
    if (HxSEq (HxAt $a 0) 'kv') {
      if ((HxSEq (HxAt $a 1) 'metadata') -and (HxSEq (HxAt $a 2) 'get')) { return (HxMetaGet @($a | Select-Object -Skip 3)) }
      if (HxSEq (HxAt $a 1) 'get') { return (HxKvGet @($a | Select-Object -Skip 2)) }
      if (HxSEq (HxAt $a 1) 'list') { return (HxKvList @($a | Select-Object -Skip 2)) }
      if ($isPut) { return (HxKvPut @($a | Select-Object -Skip 2) $stdin) } }
    HxEv "vault:other:$line"
    HxBad "허용 목록 밖 vault 호출: $line"
    $global:LASTEXITCODE = 1 }
  # ---- 모의 cmdlet(입력 · 클립보드 · 레지스트리 · 모듈 · 명령 해석 · 파일 확인)
  function global:Read-Host { param([Parameter(Position = 0)]$Prompt, [switch]$AsSecureString, [switch]$MaskInput)
    $p = [string]$Prompt
    [void]$global:HxPrompts.Add($p)
    HxSnapEnv 'read'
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
  # Get-Command 가림: ForEach-Object(Core 스냅인 실효 값) · vault(첫 해석 모형 — app · missing · function) 만 답하고 그 밖은 실물로 넘긴다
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
      # @($null).Count = 1 — 매개변수를 받았는지는 $PSBoundParameters 로 본다
      if ($PSBoundParameters.ContainsKey('CommandType') -or $All) { HxBad 'Get-Command vault 에 형식 필터 · -All(첫 해석을 보지 않는다)' }
      $mode = [string]$global:HxC['vaultCmd']
      if (HxSEq $mode 'missing') { return }
      if (HxSEq $mode 'function') { return [pscustomobject]@{ Name = 'vault'; CommandType = 'Function'; Source = '' } }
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
    envAt = @($global:HxEnvAt); puts = @($global:HxPuts); retry = @($global:HxRetry); vaultEnv = $HxVEnv; envHit = [int](HxEnvHit); envNames0 = $HxEnvNames0; envNames1 = $HxEnvNames1; globalsText = $HxGText.ToString(); inputsLeft = $global:HxInputs.Count }
  [IO.File]::WriteAllText([IO.Path]::Combine($hxCtl, 'result.json'), (ConvertTo-Json -InputObject $HxRes -Depth 20), $Utf8)
  [IO.File]::WriteAllText([IO.Path]::Combine($hxCtl, 'kv-out.json'), (ConvertTo-Json -InputObject $global:HxKv -Depth 20), $Utf8)
  exit 0
}

# ================================================================ 부모(하네스)
$Clock = [Diagnostics.Stopwatch]::StartNew()
$SelfPath = $MyInvocation.MyCommand.Path
$here = Split-Path -Parent $SelfPath
$BlockDir = if ([string]::IsNullOrEmpty($Dir)) { $here } else { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Dir) }
$WorkRoot = if ([string]::IsNullOrEmpty($Work)) { Join-Path ([IO.Path]::GetTempPath()) 't098-blocks-harness' } else { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Work) }
$RunId = [guid]::NewGuid().ToString('N').Substring(0, 12)
$RunDir = Join-Path $WorkRoot "run-$RunId"
$TrapDir = Join-Path $RunDir 'trap'
foreach ($d in @($WorkRoot, $RunDir, $TrapDir)) { [void][IO.Directory]::CreateDirectory($d) }
$PwshPath = [Environment]::ProcessPath
$T080Dir = [IO.Path]::GetFullPath((Join-Path $here '..\t080-blocks'))
# 실행자 env 누출 표지(SELF-canary — 리뷰 2026-12-16): 이 하네스 프로세스 env 에만 무작위 값을 둔다(변이 모드의 중첩 하네스는 같은 값을 물려받는다).
#   자식 env 는 허용 목록이라 이 이름을 물려받지 않아야 하고, 끝에 <Work> 의 이 실행 디렉터리 아래 모든 파일에서 그 값(UTF-8 · UTF-16LE 바이트)이 0 이어야 한다 — 값은 출력하지 않는다.
$CanaryName = 'HX_T098_CANARY'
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

# ---------------------------------------------------------------- 계약(블록과 독립으로 하네스가 들고 있는 기대값 — data-model §8 · 컨트롤러 결정)
$BLOCKS = [ordered]@{ R = 'r1-gc-kv-judge.ps1'; W = 'w1-gc-kv-seed.ps1' }
$KV = 'kv/platform/grafana-cloud'
$KEYS = @('metrics_url', 'metrics_username', 'logs_url', 'logs_username', 'traces_url', 'traces_username', 'token')
$KEYS_SORTED = 'logs_url,logs_username,metrics_url,metrics_username,token,traces_url,traces_username'
$CLUSTER = 'vault-cluster-d3b29227'
$R_PRESENT1 = "r1gc=present(keys=$KEYS_SORTED, version=1)"
$W_PASS = 'w1gc=PASS kv/platform/grafana-cloud v1 keys=7 readback=match'
$GRAMMAR = @{
  R = '\Ar1gc=(absent|present\(keys=logs_url,logs_username,metrics_url,metrics_username,token,traces_url,traces_username, version=[0-9]+\)|(WAIT|FAIL|STOP) \S.*)\z'
  W = '\Aw1gc=(PASS kv/platform/grafana-cloud v1 keys=7 readback=match( \(response-lost — readback\))?|SKIP present-same\(version=[0-9]+\)|(WAIT|FAIL|STOP) \S.*)\z' }
$ML_POL = 'HKLM:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging'
$ML_WIN = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging'

# ---------------------------------------------------------------- 가짜 값(실행 중 생성 — 파일에 토큰 꼴 리터럴 0 · 꼴은 2026-12-16 실측 꼴 그대로)
function Dig { param([string]$seed, [int]$len) $h = [Security.Cryptography.SHA512]::HashData($Utf8.GetBytes("T098-MOCK-$seed")); (-join @($h | ForEach-Object { [string]($_ % 10) })).Substring(0, $len) }
function B64m { param([string]$seed, [int]$len) $acc = ''; $i = 0; while ($acc.Length -lt $len) { $acc += [Convert]::ToBase64String([Security.Cryptography.SHA512]::HashData($Utf8.GetBytes("T098-MOCK-$seed-$i"))).TrimEnd('='); $i++ }; $acc.Substring(0, $len) }
function New-Vals { param([string]$s)
  $reg = 'mock-east-' + (Dig "$s-r" 1)
  [ordered]@{
    metrics_url = 'https://prometheus-prod-' + (Dig "$s-mn" 2) + '-prod-' + $reg + '.grafana.net/api/prom/push'
    metrics_username = '7' + (Dig "$s-mu" 6)
    logs_url = 'https://logs-prod-' + (Dig "$s-ln" 3) + '.grafana.net/loki/api/v1/push'
    logs_username = '8' + (Dig "$s-lu" 6)
    traces_url = 'https://otlp-gateway-prod-' + $reg + '.grafana.net/otlp'
    traces_username = '9' + (Dig "$s-tu" 6)
    token = 'glc_MOCK' + (B64m "$s-tok" 140) + '=' } }
$VAL = New-Vals 'main'
$VAL2 = New-Vals 'other'
$VALR = New-Vals 'race'
$ROOT = 'hvs.MOCK-ROOT-T098-' + ('q' * 16)
$WRONG = 'hvs.MOCK-WRONG-T098-' + ('w' * 16)
$TAMPER_TOK = 'glc_MOCK' + (B64m 'tamper' 120) + '=='
$GLSA = 'glsa_MOCK' + (B64m 'glsa' 23).Replace('+', 'x').Replace('/', 'y') + '_' + (Dig 'glsa-c' 8)
$RE = [ordered]@{
  metrics_url = '\Ahttps://prometheus-prod-[0-9]{1,4}-prod-[a-z0-9]+(?:-[a-z0-9]+)*\.grafana\.net/api/prom/push\z'
  metrics_username = '\A[0-9]{1,16}\z'
  logs_url = '\Ahttps://logs-prod-[0-9]{1,4}\.grafana\.net/loki/api/v1/push\z'
  logs_username = '\A[0-9]{1,16}\z'
  traces_url = '\Ahttps://otlp-gateway-prod-[a-z0-9]+(?:-[a-z0-9]+)*\.grafana\.net/otlp\z'
  traces_username = '\A[0-9]{1,16}\z'
  token = '\Aglc_[A-Za-z0-9+/=_-]{32,}\z' }
foreach ($set in @($VAL, $VAL2, $VALR)) { foreach ($k in $KEYS) { if ([string]$set[$k] -cnotmatch $RE[$k]) { throw "하네스 결함: 가짜 값 $k 가 꼴이 아니다" } } }
if (@(@($VAL.Values) | Sort-Object -Unique -CaseSensitive).Count -ne 7) { throw '하네스 결함: 가짜 값 일곱이 서로 다르지 않다' }
function WVals { param([hashtable]$Over = @{}) $o = [ordered]@{}; foreach ($k in $KEYS) { if ($Over.ContainsKey($k)) { $o[$k] = [string]$Over[$k] } else { $o[$k] = [string]$VAL[$k] } }; $o }
function WIn { param([hashtable]$Over = @{}, [int]$Upto = 7, [string[]]$Tail = @()) $vs = WVals $Over; , [string[]]@(@($KEYS | Select-Object -First $Upto | ForEach-Object { $vs[$_] }) + @($Tail)) }
function Map { param($vals) $h = [ordered]@{}; foreach ($k in $KEYS) { $h[$k] = [string]$vals[$k] }; $h }
$WIN = WIn -Tail @($ROOT, 'seed')
function Dw { param([int]$v) @{ t = 'dword'; v = $v } }
function Qw { param([long]$v) @{ t = 'qword'; v = $v } }
function Sz { param([string]$v) @{ t = 'sz'; v = $v } }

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
function Check { param([string]$name, [bool]$ok, [string]$detail = '', [switch]$Gate) [void]$global:CaseChecks.Add([pscustomobject]@{ name = $name; ok = $ok; detail = $detail; gate = [bool]$Gate }) }
function Short { param([string]$s, [int]$n = 160) $t = ([string]$s) -replace '\p{Cc}', ' '; if ($t.Length -gt $n) { $t.Substring(0, $n) + '…' } else { $t } }
function Finish-Case { param([string]$id, [string]$group, [string]$desc, [string]$text, [string]$blk = '')
  $bad = @($global:CaseChecks | Where-Object { -not $_.ok })
  [void]$Results.Add([pscustomobject]@{ id = $id; group = $group; blk = $blk; desc = $desc; pass = ($bad.Count -eq 0 -and $global:CaseChecks.Count -gt 0); total = $global:CaseChecks.Count; failed = $bad.Count
      detail = (($bad | Select-Object -First 3 | ForEach-Object { $_.name + $(if ($_.detail) { ' [' + $_.detail + ']' } else { '' }) }) -join ' | ') })
  if ($Show -and $id -like $Show) { Write-Host "---- $id 화면 출력 ----`n$text`n" -ForegroundColor DarkGray } }
function End-Line { param([string]$text) $ls = @($text -split "`n"); for ($i = $ls.Count - 1; $i -ge 0; $i--) { $t = ([string]$ls[$i]).Trim(); if ($t.Length -gt 0) { return $t } }; '' }
function New-Cfg { param([string]$Block)
  @{ block = $Block; blockPath = (Join-Path $BlockDir $BLOCKS[$Block]); trapDir = $TrapDir; args = @(); inputs = @(); env = @{}; vaultTokenFile = $false
    reg = @{ pol = @{}; usr = @{ EnableClipboardHistory = (Dw 0); ShellHotKeyUsed = (Dw 1); HistoryOldItemsLastCleanupTimestamp = (Qw 133000000000000000) } }
    regThrow = @(); policy = @{}; modLog = @{}; modMissing = @(); coreLog = $false; coreNoSnap = $false; coreMissing = $false
    cfg = @{ system = '{"Microsoft.PowerShell:ExecutionPolicy":"RemoteSigned","WindowsPowerShellCompatibilityModuleDenyList":["PSScheduledJob"]}'; user = $null }
    vaultCmd = 'app'; cluster = $CLUSTER; clusterAbsent = $false; policies = @('default', 'root'); root = $ROOT
    kv = @{}; list = @(); listEmpty = 'json'; raceData = (Map $VALR); tamperToken = $TAMPER_TOK; extraSecrets = @()
    allow = @{ put = (SEq $Block 'W'); list = (SEq $Block 'R') }
    statusSeq = @(); F = @{ status = 'ok'; throw = ''; metaErr = $false; metaErrAfter = $null; metaGarbage = $false; getErr = $false; getShape = ''; listErr = $false; put = 'ok'; tamper = ''; clipFail = $false } } }
function Seed-Kv { param([hashtable]$Cfg, $Data, [int]$Current = 1, [string]$Deletion = '', [bool]$Destroyed = $false)
  $vers = @{}
  if ($Current -gt 0) { $vers[[string]$Current] = @{ data = $Data; deletion_time = $Deletion; destroyed = $Destroyed } }
  $Cfg['kv'][$KV] = @{ current = $Current; versions = $vers } }
# 노출 바늘: 사례가 심은 값 전부(입력 · kv 의 모든 판 · 경합 값 · 변조 값 · root · 틀린 토큰 · 사례가 더한 값) — 전체 · base64 · SHA-256 hex(대 · 소문자 · 전체 · 앞 8–16자) ·
#   SHA-256 digest base64 · 토큰 꼴 값은 8자 조각(보정 2026-12-17 — 앞 8–15자 · digest base64 를 더했다)
function Build-Needles { param([hashtable]$Cfg, [string[]]$Words)
  $vals = [System.Collections.Generic.List[string]]::new()
  foreach ($x in @($Cfg['inputs'])) { $s = [string]$x; if ($s.Trim().Length -ge 6 -and -not ($Words -ccontains $s)) { $vals.Add($s); $vals.Add($s.Trim()) } }
  foreach ($x in @($ROOT, $WRONG, $TAMPER_TOK)) { $vals.Add($x) }
  foreach ($x in @($Cfg['extraSecrets'])) { $vals.Add([string]$x) }
  foreach ($x in @($Cfg['raceData'].Values)) { $vals.Add([string]$x) }
  foreach ($path in @($Cfg['kv'].Keys)) { foreach ($ver in @($Cfg['kv'][$path]['versions'].Values)) { $d = $ver['data']; if ($d -is [System.Collections.IDictionary]) { foreach ($k in @($d.Keys)) { $s = [string]$d[$k]; if ($s.Length -ge 6) { $vals.Add($s) } } } } }
  $set = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
  foreach ($s in $vals) {
    if ($s.Length -lt 6) { continue }
    [void]$set.Add($s)
    [void]$set.Add([Convert]::ToBase64String($Utf8.GetBytes($s)))
    if ($s.Contains('://')) { $hp = $s.Substring($s.IndexOf('://') + 3); $sl = $hp.IndexOf('/'); if ($sl -gt 0) { $hp = $hp.Substring(0, $sl) }; if ($hp.Length -ge 8) { [void]$set.Add($hp) } }
    elseif ($s.Length -gt 8 -and $s -cnotmatch '\A[0-9]+\z') { for ($i = 0; $i -le $s.Length - 8; $i++) { [void]$set.Add($s.Substring($i, 8)) } }
    # SHA-256: hex 전체 · 앞 8–16자(대 · 소문자) · digest base64 — 보정 2026-12-17(T099 보정과 같은 바늘): 앞 16자만 보던 때 「해시 앞 8자」 출력이 바늘 밖이었다(변이 mW-print-hash8)
    $dg = [Security.Cryptography.SHA256]::HashData($Utf8.GetBytes($s))
    $hx = [Convert]::ToHexString($dg)
    foreach ($h in @($hx, $hx.ToLowerInvariant())) { [void]$set.Add($h); for ($n = 8; $n -le 16; $n++) { [void]$set.Add($h.Substring(0, $n)) } }
    [void]$set.Add([Convert]::ToBase64String($dg)) }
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
function Ev-Nth { param([string]$e0, [int]$n) $e = @(Ev); $c = 0; for ($i = 0; $i -lt $e.Count; $i++) { if (SEq $e[$i] $e0) { $c++; if ($c -eq $n) { return $i } } }; -1 }
function Puts { , @($global:R['puts']) }
function Kv-Cur { if ($null -eq $global:KvOut -or -not $global:KvOut.Contains($KV)) { return $null }; $e = $global:KvOut[$KV]; $v = $e['versions'][[string]$e['current']]; [pscustomobject]@{ cur = [int]$e['current']; data = $(if ($null -ne $v) { $v['data'] } else { $null }) } }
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
  # 자식 env = 허용 목록으로 새로 만든다(실행자 env 를 물려받지 않는다 — 리뷰 2026-12-16): 시스템 이름(부모 값) + 아래 하네스 값 + 사례 env 만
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
# 런타임 사례 1개 — 공통 사후 조건(격리 · 노출 0 · 위반 0 · 함정 0 · 순서 · 끝 줄 문법 …)은 모든 사례에서 돈다
function Invoke-Case {
  param([string]$Id, [string]$Desc, [string]$Block, [string]$Group, [scriptblock]$Setup = $null, [string[]]$Inputs = @(), [hashtable]$Env = @{}, [string[]]$BlockArgs = @(),
    [string]$End = '', [string]$EndLike = '', [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [int]$Left = 0, [string[]]$Words = @('seed'),
    [switch]$Judge, [switch]$NoVault, [switch]$NoSecure, [switch]$ClipFirst, [switch]$Throws, $KvStart = $null)
  $global:CaseChecks = [System.Collections.ArrayList]::new()
  $global:R = $null; $global:KvOut = $null
  if ($global:BGate.ContainsKey($Block) -and $global:BGate[$Block]) {
    Check "정적 관문 통과(블록 $($BLOCKS[$Block]))" $false ([string]$global:BGate[$Block])
    Finish-Case $Id $Group $Desc '(정적 관문 FAIL — 실행하지 않았다)' $Block
    return }
  $C = New-Cfg $Block
  if ($null -ne $KvStart) { $C['kv'] = $KvStart }
  $C['inputs'] = @($Inputs); $C['env'] = $Env; $C['args'] = @($BlockArgs)
  if ($Setup) { try { & $Setup } catch { Check 'setup 실행' $false ([string]$_.Exception.Message) } }
  $global:CaseCfg = $C
  # 노출 바늘은 자식을 띄우기 전에 만든다 — env 면은 자식이 이 바늘로 자기 안에서 대조한다(case.json 에는 가짜 값과 그 파생만 — 실행자 env 0)
  $needles = Build-Needles $C $Words
  $C['needles'] = @($needles)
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
  # 자식 env 이름 ⊆ 허용 목록 ∪ 사례 env(블록 전 · 뒤 — 실행자 env 의 자격을 물려받지 않는다 · 이름만 본다)
  $allowN = @($ChildEnvAllowNames) + @(@($Env.Keys) | ForEach-Object { [string]$_ })
  $envX = @(); foreach ($ph in 'envNames0', 'envNames1') { foreach ($nm in @($global:R[$ph])) { if (-not ($allowN -contains [string]$nm)) { $envX += "$ph`:$nm" } } }
  Check '자식 env 이름 ⊆ 허용 목록 ∪ 사례 env(블록 전 · 뒤 — 실행자 env 를 물려받지 않는다)' ($envX.Count -eq 0 -and @($global:R['envNames0']).Count -gt 0) "밖 이름 $($envX.Count)개 — $(Short (($envX | Select-Object -First 3) -join ', ') 120)"
  $items = @($global:R['items'])
  $text = (@($items | ForEach-Object { [string]$_['s'] }) -join "`n")
  $endLine = End-Line $text
  if ($End) { Check "끝 줄 = $End" (SEq $endLine $End) "실제 '$endLine'" }
  if ($EndLike) { Check "끝 줄 ~ $EndLike" ($endLine -cmatch $EndLike) "실제 '$endLine'" }
  Check '끝 줄 문법(정상 꼴 또는 판정 셋 WAIT · FAIL · STOP)' ($endLine -cmatch $GRAMMAR[$Block]) "실제 '$endLine'"
  if ($Throws) { Check '예외 1(모의가 던진 예상 밖 예외 — finally 가 끝 줄을 먼저 낸다 · catch 0)' ([bool]$global:R['threw'] -and ([string]$global:R['errMsg']).StartsWith('하네스 모의: 예상 밖 예외', [StringComparison]::Ordinal)) ([string]$global:R['errMsg']) }
  else { Check '예외 0(모든 갈래가 끝 줄로 끝난다)' (-not [bool]$global:R['threw']) (Short ([string]$global:R['errMsg'])) }
  foreach ($w in $Want) { Check "want: $w" $text.Contains($w) }
  foreach ($w in $NotWant) { Check "notwant: $w" (-not $text.Contains($w)) }
  # ---- 노출 0(심은 값 — 화면 · 자식 stdout/stderr · 프롬프트 · argv · 클립보드 · $Error · 사건 · 호출 시점 env · 블록 뒤 env · 바뀐 전역 · 픽스처 홈 파일)
  #   env 두 면은 자식이 같은 바늘로 자기 메모리에서 대조한 결과(첫 바늘 길이 · 0 = 없음)만 받는다 — env 값은 결과 파일에 없다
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
  $iVal = -1; foreach ($pfx in 'vault:', 'read:secure', 'cmd:resolve:vault') { $j = Ev-First $pfx; if ($j -ge 0 -and ($iVal -lt 0 -or $j -lt $iVal)) { $iVal = $j } }
  if ($iVal -ge 0) {
    $iPol = Ev-First 'reg:policy:'; $iMod = Ev-First 'mod:get'; $iCore = Ev-First 'mod:core'; $iCs = Ev-First 'cfg:test:system'; $iCu = Ev-First 'cfg:test:user'
    Check '모듈 로깅 4키 · 실효 확인(모듈 · Core 스냅인 · 설정 파일 둘)이 값이 오가는 첫 동작보다 먼저' ($iPol -ge 0 -and $iPol -lt $iVal -and $iMod -ge 0 -and $iMod -lt $iVal -and $iCore -ge 0 -and $iCore -lt $iVal -and $iCs -ge 0 -and $iCs -lt $iVal -and $iCu -ge 0 -and $iCu -lt $iVal) "정책 $iPol · mod $iMod · core $iCore · cfg $iCs/$iCu · 첫 값 동작 $iVal" }
  $badClip = @(); for ($i = 0; $i -lt $e.Count; $i++) { if ((SEq $e[$i] 'read:secure') -and -not ((($i + 1) -lt $e.Count) -and $e[$i + 1].StartsWith('clip:set:null', [StringComparison]::Ordinal))) { $badClip += $i } }
  Check '보안 입력 바로 다음 동작 = 클립보드 비움(붙여 넣을 때마다)' ($badClip.Count -eq 0) "어긋난 사건 위치 $($badClip -join ',')"
  if ($ClipFirst) { $iReg = Ev-First 'reg:clip:'; $iV = Ev-First 'vault:'; $iS = Ev-First 'read:secure'
    Check '클립보드 점검이 첫 보안 입력 · Vault 호출보다 먼저' ($iReg -ge 0 -and ($iV -lt 0 -or $iReg -lt $iV) -and ($iS -lt 0 -or $iReg -lt $iS)) "reg $iReg · vault $iV · secure $iS" }
  # ---- 위생: 위반 0 · 함정 0 · 성공 스트림 0 · 클립보드 쓰기 · 입력 가림 · env 정리
  Check '위반 0(허용 목록 밖 호출 · 인자 꼴 · 쓰기 금지 · 레지스트리 · 파일 쓰기 · 비지 않은 클립보드 …)' (@($global:R['viol']).Count -eq 0) $(if (@($global:R['viol']).Count) { Short ([string]@($global:R['viol'])[0]) } else { '' })
  Check '함정 표식 0(실물 vault · kubectl · tofu · oci · gh 실행 파일이 불리지 않았다)' ((Trap-Markers) -eq $trap0)
  $succ = @($items | Where-Object { @('InformationRecord', 'WarningRecord', 'ErrorRecord', 'VerboseRecord', 'DebugRecord') -notcontains [string]$_['t'] })
  Check '성공 스트림 0(출력은 Write-Host/Write-Warning 뿐)' ($succ.Count -eq 0) "성공 스트림 $($succ.Count)개 — $(Short (@($succ | ForEach-Object { [string]$_['s'] }) -join ' / ') 80)"
  Check 'Set-Clipboard 는 빈 값(비움)만' (@($global:R['clip'] | Where-Object { ([string]$_).Length -gt 0 }).Count -eq 0)
  $reads = @($global:R['reads'])
  Check '입력마다 사례가 준 값이 있었다(블록이 더 묻지 않았다)' (@($reads | Where-Object { -not [bool]$_['had'] }).Count -eq 0)
  $badMask = @()
  for ($i = 0; $i -lt $reads.Count -and $i -lt $Inputs.Count; $i++) { if ($Words -ccontains [string]$Inputs[$i]) { if (-not [bool]$reads[$i]['masked'] -and -not [bool]$reads[$i]['secure']) { $badMask += "$i(단어)" } } elseif (-not [bool]$reads[$i]['secure']) { $badMask += "$i(값)" } }
  Check '입력은 전부 가려진다 — 값 · 토큰 = -AsSecureString · 정지점 단어 = -MaskInput' ($badMask.Count -eq 0) ($badMask -join ',')
  Check "남은 입력 = $Left(정지점 누락 · 초과 없음)" ([int]$global:R['inputsLeft'] -eq $Left) "남은 입력 $($global:R['inputsLeft'])"
  foreach ($vn in 'VAULT_TOKEN', 'VAULT_ADDR', 'VAULT_MAX_RETRIES') {
    $st = [string]$global:R['vaultEnv'][$vn]
    if ($Env.ContainsKey($vn)) { Check "env: 시작 전 $vn 은 블록이 건드리지 않는다" (SEq $st 'same') $st }
    else { Check "env: 블록이 만든 $vn 없음(finally 가 지운다)" (SEq $st 'absent') $st } }
  # vault CLI 재전송: kv put 한 번만 VAULT_MAX_RETRIES=0(첫 요청 기록 뒤 응답 유실 → 다시 보낸 요청의 CAS 거부를 막는다) · 읽기는 CLI 기본 그대로(없음)
  $rtBad = @(@($global:R['retry']) | Where-Object { $isPut = SEq $_['cmd'] 'kv put'; ($isPut -and -not (SEq $_['retries'] '0')) -or (-not $isPut -and -not (SEq $_['retries'] '(absent)')) } | ForEach-Object { [string]$_['cmd'] + '=' + [string]$_['retries'] })
  Check 'VAULT_MAX_RETRIES: kv put 호출 = 0(CLI 재전송 끔) · 그 밖 vault 호출 = 없음' ($rtBad.Count -eq 0) (Short ($rtBad -join ', ') 120)
  if ($Judge) { Check '판정 블록: kv put 호출 0(쓰기 0)' ((Puts).Count -eq 0) }
  if ($NoVault) { Check 'Vault 호출 0(vault CLI 사건 0)' ((Ev-First 'vault:') -lt 0) $(if ((Ev-First 'vault:') -ge 0) { $e[(Ev-First 'vault:')] } else { '' }) }
  if ($NoSecure) { Check '보안 입력 0(값 · root 토큰 정지점까지 가지 않았다)' ((Ev-First 'read:secure') -lt 0) }
  $secIdx = @(); for ($i = 0; $i -lt $reads.Count; $i++) { if ([bool]$reads[$i]['secure']) { $secIdx += $i } }
  $rootRead = -1; for ($i = 0; $i -lt $reads.Count; $i++) { if ([bool]$reads[$i]['secure'] -and ([string]$reads[$i]['prompt']).StartsWith('root 토큰', [StringComparison]::Ordinal)) { $rootRead = $i; break } }
  if ($rootRead -ge 0 -and (Ev-First 'vault:') -ge 0) {
    $iInfo = -1; for ($i = 0; $i -lt $items.Count; $i++) { if (([string]$items[$i]['s']).StartsWith('INFO vault CLI: ', [StringComparison]::Ordinal)) { $iInfo = $i; break } }
    Check '순서: INFO vault CLI 줄 · Vault 도달 · 신원 확인이 root 토큰 프롬프트보다 먼저' ($iInfo -ge 0 -and $iInfo -lt [int]$reads[$rootRead]['items'] -and (Ev-First 'vault:status') -ge 0 -and (Ev-First 'vault:status') -lt (Ev-Nth 'read:secure' ($secIdx.IndexOf($rootRead) + 1))) "INFO 순번 $iInfo · 프롬프트 시점 출력 수 $($reads[$rootRead]['items'])" }
  if ($Post) { try { & $Post } catch { Check 'post 단언 실행(예외 없음)' $false ([string]$_.Exception.Message) } }
  Finish-Case $Id $Group $Desc $text $Block }
function Run-Case {
  param([string]$Id, [string]$Desc, [string]$Block, [string]$Group = '', [scriptblock]$Setup = $null, [string[]]$Inputs = @(), [hashtable]$Env = @{}, [string[]]$BlockArgs = @(),
    [string]$End = '', [string]$EndLike = '', [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [int]$Left = 0, [string[]]$Words = @('seed'),
    [switch]$Judge, [switch]$NoVault, [switch]$NoSecure, [switch]$ClipFirst, [switch]$Throws)
  if (-not (Selected $Id)) { return }
  if (-not $Group) { $Group = $Block }
  if ($List) { [void]$Listed.Add("$Id  [$Group]  $Desc"); return }
  Invoke-Case -Id $Id -Desc $Desc -Block $Block -Group $Group -Setup $Setup -Inputs $Inputs -Env $Env -BlockArgs $BlockArgs -End $End -EndLike $EndLike -Want $Want -NotWant $NotWant -Post $Post -Left $Left -Words $Words `
    -Judge:$Judge -NoVault:$NoVault -NoSecure:$NoSecure -ClipFirst:$ClipFirst -Throws:$Throws }

# ---------------------------------------------------------------- 정적 관문 · 구조(블록을 실행하지 않는다 — 블록마다 런타임 사례보다 먼저 · 관문이 FAIL 이면 그 블록의 런타임 사례를 돌리지 않는다)
$CmdBase = @('Read-Host', 'Write-Host', 'Write-Warning', 'Set-Clipboard', 'Get-ItemProperty', 'Get-ItemPropertyValue', 'Test-Path', 'Get-ChildItem', 'Remove-Item', 'Remove-Variable', 'Get-Command',
  'ConvertFrom-Json', 'ConvertFrom-SecureString', 'Where-Object', 'ForEach-Object', 'Set-StrictMode', 'Set-PSDebug', 'Import-Module', 'Get-Module', 'Get-Content', 'Split-Path', 'Join-Path', 'Start-Sleep', 'vault')
$TypeStatic = @('string', 'System.String', 'StringComparison', 'System.StringComparison', 'Convert', 'System.Convert', 'System.Security.Cryptography.SHA256', 'System.Text.Encoding', 'object', 'System.Object',
  'Array', 'System.Array', 'StringComparer', 'System.StringComparer')
$TypeBanned = '(?i)\bIO\.|Diagnostics|\bNet\.|Environment|Reflection|InteropServices|Windows\.Forms|Console|Microsoft\.Win32|Registry|Runspace|ScriptBlock|Threading|Process|WebClient|Http'
$VBase = @('version', 'status -format=json', 'token lookup -format=json', 'kv metadata get', 'kv get -format=json')
$FinHead = @('if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN', 'if ($addrOwned) { Remove-Item Env:VAULT_ADDR')
$StaticCfg = @{
  R = @{ Cmds = $CmdBase; Reads = 1; Owners = @('readSecret'); VSigs = @($VBase + 'kv list -format=json'); EnvSet = @('VAULT_ADDR', 'VAULT_TOKEN'); FinHead = $FinHead }
  W = @{ Cmds = @($CmdBase + 'ConvertTo-Json'); Reads = 2; Owners = @('readSecret', 'stopWord'); VSigs = @($VBase + 'kv put -cas=0'); EnvSet = @('VAULT_ADDR', 'VAULT_TOKEN', 'VAULT_MAX_RETRIES')
    FinHead = @($FinHead + 'if ($retryOwned) { Remove-Item Env:VAULT_MAX_RETRIES') } }
# T080 블록 함수의 바이트 사본(AST 로 뽑은 스크립트블록 글자의 sha256 대조 — 한 곳만 바뀌어도 빨강): 클립보드 점검 · 보안 입력 · 정지점 · kv 상태 판정 · 작은 도구
$CopyMap = [ordered]@{
  R = [ordered]@{ R = @('eq', 'has', 'prop', 'parseJson', 'clean', 'firstErr', 'tilde', 'readSecret', 'clipCheck', 'state', 'readKeys', 'sameSet') }
  W = [ordered]@{ R = @('eq', 'has', 'prop', 'parseJson', 'clean', 'firstErr', 'tilde', 'readSecret', 'clipCheck', 'state', 'sameSet'); W = @('sha', 'stopWord') } }
$T080Files = @{ R = 'r1-kv-judge.ps1'; W = 'w1-kv-seed.ps1' }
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
$PvGate = '$PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)'
function Parse-File { param([string]$path) $t = $null; $e = $null; if (-not [IO.File]::Exists($path)) { return $null }; [System.Management.Automation.Language.Parser]::ParseInput([IO.File]::ReadAllText($path, $Utf8), [ref]$t, [ref]$e) }
function Run-Static { param([string]$Block)
  $Id = "ST-static-$Block"
  $record = Selected $Id
  if ($List) { if ($record) { [void]$Listed.Add("$Id  [ST]  정적 — $($BLOCKS[$Block])") }; return }
  $cfg = $StaticCfg[$Block]
  $file = [string]$BLOCKS[$Block]
  $px = if (SEq $Block 'R') { 'r1gc=' } else { 'w1gc=' }
  $global:CaseChecks = [System.Collections.ArrayList]::new()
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
  Check '정적 .NET 호출 허용 목록 · 금지 형(IO · Environment · Process · Net · Console · 레지스트리 …) 0' ($badType.Count -eq 0) ($badType -join '; ') -Gate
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
      $fs = @($tries[0].Finally.Statements | ForEach-Object { $_.Extent.Text })
      $fh = @($cfg['FinHead']); $fhOk = $fs.Count -ge $fh.Count
      for ($i = 0; $i -lt $fh.Count -and $fhOk; $i++) { $fhOk = $fs[$i].StartsWith([string]$fh[$i], [StringComparison]::Ordinal) }
      Check "finally 첫 $($fh.Count) 문장 = 블록이 만든 VAULT_TOKEN · VAULT_ADDR$(if ($fh.Count -gt 2) { ' · VAULT_MAX_RETRIES' }) 제거" $fhOk
      $lastW = @($tries[0].Finally.Statements)[-1]
      Check 'finally 마지막 문장 = 끝 줄 출력(Write-Host $end)' ($null -ne $lastW -and (SEq $lastW.Extent.Text 'Write-Host $end')) } }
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
    if ((SEq $owner 'stopWord') -and -not $ct.EndsWith('-MaskInput', [StringComparison]::Ordinal)) { $badRead += "L$($c.Extent.StartLineNumber) 정지점이 -MaskInput 이 아니다" } }
  Check "Read-Host $($cfg['Reads']) 곳 · 정지점 헬퍼($(@($cfg['Owners']) -join ' · ')) 안에서만 · 바로 앞 = 입력 버퍼 비움 · 보안 입력 = -AsSecureString · 단어 = -MaskInput" ($badRead.Count -eq 0 -and $reads.Count -eq [int]$cfg['Reads']) "$($badRead -join '; ') · Read-Host $($reads.Count) 곳"
  $badVault = @(); $nPut = 0
  foreach ($c in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and (SEq ([string]$n.GetCommandName()) 'vault') }, $true)) {
    $el = @($c.CommandElements | Select-Object -Skip 1 | ForEach-Object { if ($_ -is [System.Management.Automation.Language.StringConstantExpressionAst]) { $_.Value } else { $_.Extent.Text } })
    $sig = ($el | Select-Object -First 3) -join ' '
    if (-not @(@($cfg['VSigs']) | Where-Object { $sig.StartsWith($_, [StringComparison]::Ordinal) }).Count) { $badVault += "L$($c.Extent.StartLineNumber) vault $sig" }
    if ($sig.StartsWith('kv put', [StringComparison]::Ordinal)) {
      $nPut++
      $pl = $c.Parent
      # 요소(vault 뒤): kv · put · "-cas=0" · $kvPath · - (2>&1 은 요소가 아니라 리다이렉트) · 파이프라인 앞 = $json
      $okPut = ($el.Count -eq 5 -and (SEq $el[2] '-cas=0') -and (SEq $el[3] '$kvPath') -and (SEq $el[4] '-') -and $pl -is [System.Management.Automation.Language.PipelineAst] -and $pl.PipelineElements.Count -eq 2 -and (SEq $pl.PipelineElements[0].Extent.Text '$json'))
      if (-not $okPut) { $badVault += "L$($c.Extent.StartLineNumber) kv put 꼴(`$json | vault kv put `"-cas=0`" `$kvPath - 만)" } } }
  if (SEq $Block 'W') { if ($nPut -ne 1) { $badVault += "kv put $nPut 곳(정확히 1곳)" } } elseif ($nPut -ne 0) { $badVault += "판정 블록에 kv put $nPut 곳" }
  Check "vault 호출 꼴(허용 접두: $(@($cfg['VSigs']) -join ' / ')) · W 는 `$json | vault kv put `"-cas=0`" `$kvPath - 1곳 · R 은 쓰기 0" ($badVault.Count -eq 0) ($badVault -join '; ')
  Check '모듈 로깅 4키 가드 문장(PowerShellCore · UseWindowsPowerShellPolicySetting · Windows\PowerShell · EnableModuleLogging)' ($text.Contains('PowerShellCore\ModuleLogging') -and $text.Contains('UseWindowsPowerShellPolicySetting') -and $text.Contains('Windows\PowerShell\ModuleLogging') -and $text.Contains("'EnableModuleLogging') -eq 1"))
  $kcRef = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.VariableExpressionAst] -and (IEq ([string]$n.VariablePath.UserPath) 'env:KUBECONFIG') }, $true)).Count
  Check 'MOCK 0 · 비밀처럼 보이는 상수 0 · hvs. · glc_ · glsa_ 뒤 영숫자 0 · Start-Transcript 0 · $env:KUBECONFIG 0' (-not $text.Contains('MOCK') -and (Bad-Secrets $text).Count -eq 0 -and -not ($text -cmatch 'hvs\.[A-Za-z0-9]|glc_[A-Za-z0-9]|glsa_[A-Za-z0-9]') -and -not $text.Contains('Start-Transcript') -and $kcRef -eq 0) "$((Bad-Secrets $text) -join ', ') · KUBECONFIG 참조 $kcRef"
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
  # 계약 상수: 경로 · 클러스터 이름 · 키 일곱(입력 순서) — 정확히 한 곳씩
  $consts = @("`$kvPath = '$KV'", "`$clusterName = '$CLUSTER'", ('$keys = @(' + ((@($KEYS) | ForEach-Object { "'$_'" }) -join ', ') + ')'), "`$vaultAddr = 'http://127.0.0.1:18200'")
  $cMiss = @($consts | Where-Object { $cs = $_; @($lines | Where-Object { $_.Trim() -ceq $cs }).Count -ne 1 })
  Check '계약 상수 한 곳씩: $kvPath · $clusterName · $keys(일곱 · 입력 순서) · $vaultAddr' ($cMiss.Count -eq 0) ($cMiss -join ' ; ')
  # T080 블록 함수의 바이트 사본 · 모듈 로깅 문장 뭉치 대조
  $cdiff = @()
  foreach ($src in @($CopyMap[$Block].Keys)) {
    $a6 = Parse-File (Join-Path $T080Dir $T080Files[$src])
    if ($null -eq $a6) { $cdiff += "T080 $src 파일 없음"; continue }
    foreach ($hn in @($CopyMap[$Block][$src])) { $h1 = Sb-Sha (Get-SbText $ast $hn); $h0 = Sb-Sha (Get-SbText $a6 $hn); if (-not $h1 -or -not $h0 -or -not (SEq $h1 $h0)) { $cdiff += "`$$hn(T080 $src $(if ($h0) { $h0.Substring(0, 8) } else { '없음' }) · $Block $(if ($h1) { $h1.Substring(0, 8) } else { '없음' }))" } } }
  $mlMine = Ml-Chunk $text $px
  $t080R = Join-Path $T080Dir 'r1-kv-judge.ps1'
  $mlRef = $null; if ([IO.File]::Exists($t080R)) { $mlRef = Ml-Chunk ([IO.File]::ReadAllText($t080R, $Utf8)) 'r1=' }
  if ($null -eq $mlMine -or $null -eq $mlRef -or -not (SEq $mlMine $mlRef)) { $cdiff += '모듈 로깅 가드 · 실효 확인 문장 뭉치(T080 R 과 끝 줄 접두만 다름)' }
  $cnames = @($CopyMap[$Block].Keys | ForEach-Object { "T080 $_ " + (@($CopyMap[$Block][$_] | ForEach-Object { '$' + $_ }) -join ' · ') }) -join ' / '
  Check "T080 바이트 사본(AST 추출 글자 sha256 — $cnames · 모듈 로깅 문장 뭉치)" ($cdiff.Count -eq 0) ($cdiff -join '; ')
  if (SEq $Block 'W') {
    # 입력 꼴 표: $shape 의 키 = $keys(순서까지) · 값 = 문자열 상수 정규식
    $sh = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and (SEq (Var-Name $n.Left) 'shape') }, $true))
    $shOk = $false; $shKeys = ''; $hx = @()
    if ($sh.Count -eq 1) { $hx = @($sh[0].Right.FindAll({ param($n) $n -is [System.Management.Automation.Language.HashtableAst] }, $true)); if ($hx.Count -eq 1) { $shKeys = (@($hx[0].KeyValuePairs | ForEach-Object { $_.Item1.Extent.Text }) -join ','); $shOk = (SEq $shKeys ($KEYS -join ',')) -and $sh[0].Right.Extent.Text.StartsWith('[ordered]@{', [StringComparison]::Ordinal) } }
    Check 'W 입력 꼴 표 $shape = [ordered] · 키 = 일곱(입력 순서 그대로) · 1곳' $shOk $shKeys
    # 정규식 값: $shape 일곱 = 하네스 계약표 $RE(작은따옴표 상수 글자 Ordinal — 리뷰 2026-12-16: 키 · 순서만 보던 관문은 username 정규식을 느슨하게 바꿔도 초록이었다)
    $shBad = @()
    if ($hx.Count -eq 1) { foreach ($kvp in $hx[0].KeyValuePairs) { $kn = [string]$kvp.Item1.Extent.Text; if (-not $RE.Contains($kn) -or -not (SEq $kvp.Item2.Extent.Text ("'" + [string]$RE[$kn] + "'"))) { $shBad += $kn } } } else { $shBad += '(표 없음)' }
    Check 'W 입력 꼴 표 $shape 의 정규식 일곱 = 하네스 계약표 $RE(Ordinal — README §2 꼴 표와 같은 글자)' ($shBad.Count -eq 0 -and $hx.Count -eq 1 -and @($hx[0].KeyValuePairs).Count -eq 7) ($shBad -join ', ') }
  if (SEq $Block 'R') {
    $rw = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and (@('ConvertTo-Json', 'Set-Content', 'Out-File') -contains [string]$n.GetCommandName()) }, $true)).Count
    Check 'R 은 판정만 — 값 입력 0(Read-Host = root 토큰 1곳) · JSON 쓰기 0' ($rw -eq 0 -and $reads.Count -eq 1) }
  if ($record) { Finish-Case $Id 'ST' "정적 — $file(관문 + 구조 · 세션 고정 · finally · Read-Host · vault 꼴 · 모듈 로깅 가드 · 비밀 상수 0 · 계약 상수 · T080 바이트 사본)" '' $Block }
  $g = @($global:CaseChecks | Where-Object { $_.gate })
  $gb = @($g | Where-Object { -not $_.ok } | ForEach-Object { $_.name + $(if ($_.detail) { ' [' + $_.detail + ']' } else { '' }) })
  $global:BGate[$Block] = ($gb -join ' · ') }
# 검출기 자기 확인: 바늘이 화면 · base64 · 해시 · 조각 꼴을 모두 잡고, 블록의 정상 문구(키 이름 · 꼴 설명)는 잡지 않는다
function Run-Detector {
  $Id = 'ST-detector'
  if (-not (Selected $Id)) { return }
  if ($List) { [void]$Listed.Add("$Id  [ST]  노출 검출기 자기 확인(양성 · 음성 표본)"); return }
  $global:CaseChecks = [System.Collections.ArrayList]::new()
  $cfg = New-Cfg 'W'; $cfg['inputs'] = $WIN
  $nd = Build-Needles $cfg @('seed')
  $tok = [string]$VAL['token']
  $tokD = [Security.Cryptography.SHA256]::HashData($Utf8.GetBytes($tok)); $urlD = [Security.Cryptography.SHA256]::HashData($Utf8.GetBytes([string]$VAL['metrics_url']))
  $pos = [ordered]@{ '토큰 전체' = "x $tok y"; '토큰 8자 조각' = ('…' + $tok.Substring(40, 8) + '…'); '토큰 base64' = [Convert]::ToBase64String($Utf8.GetBytes($tok)); '토큰 SHA-256(소문자)' = ([Convert]::ToHexString($tokD)).ToLowerInvariant()
    'URL 전체' = [string]$VAL['metrics_url']; 'URL 호스트' = ('→ ' + ([uri][string]$VAL['logs_url']).Host + ' ←'); 'username 전체' = "id=$($VAL['traces_username'])"; 'root 토큰' = $ROOT
    # 보정 2026-12-17(T099 보정과 같은 바늘 — 해시 앞 8–15자 · SHA-256 digest base64): 「OK … (해시 앞 8자)」 같은 출력이 바늘 밖이던 구멍
    '토큰 SHA-256(소문자 앞 8)' = ('OK …(' + ([Convert]::ToHexString($tokD)).ToLowerInvariant().Substring(0, 8) + ')'); 'URL SHA-256(대문자 앞 12)' = ('=' + ([Convert]::ToHexString($urlD)).Substring(0, 12) + ' ·')
    '토큰 SHA-256 base64' = ('digest ' + [Convert]::ToBase64String($tokD)) }
  foreach ($k in $pos.Keys) { Check "양성: $k 를 잡는다" ($null -ne (First-Needle ([string]$pos[$k]) $nd)) }
  $neg = 'metrics_url — 꼴 확인(값 미출력) · https://prometheus-prod-<digits>-prod-<region>.grafana.net/api/prom/push · glc_ · glsa_ · hvs. · OK   값 7 · w1gc=PASS kv/platform/grafana-cloud v1 keys=7 readback=match · Vault v0.0.0-mock (harness) · server 2.0.4-mock'
  Check '음성: 블록 정상 문구 · 꼴 설명은 잡지 않는다' ($null -eq (First-Needle $neg $nd))
  Finish-Case $Id 'ST' "노출 검출기 자기 확인(양성 $($pos.Count) · 음성 1)" '' '' }

# ================================================================ 변이 시험(-Mutate) — 블록 사본에 한 줄씩 바꾼 뒤 이 하네스를 -Dir · -Only 로 다시 부른다
# find = 그 블록에서 정확히 한 줄에만 있는 글자 · repl = 그 줄 안에서 바꿀 글자 · cases = 그 변이를 잡아야 하는 사례(-Only 패턴)
$MUTS = @(
  @{ id = 'mW-shape-logs'; b = 'W'; find = "logs_url = '\Ahttps://logs-prod-[0-9]{1,4}\.grafana\.net/loki/api/v1/push\z'"; repl = "logs_url = '\Ahttps://\S+\z'"; cases = 'W-V-shape-logs-host' }
  @{ id = 'mW-shape-traces'; b = 'W'; find = "traces_url = '\Ahttps://otlp-gateway-prod-[a-z0-9]+(?:-[a-z0-9]+)*\.grafana\.net/otlp\z'"; repl = "traces_url = '\Ahttps://otlp-gateway-prod-[a-z0-9]+(?:-[a-z0-9]+)*\.grafana\.net/otlp(?:/v1/traces)?\z'"; cases = 'W-V-shape-traces-v1' }
  @{ id = 'mW-shape-user'; b = 'W'; find = "metrics_username = '\A[0-9]{1,16}\z'"; repl = "metrics_username = '\A[0-9A-Za-z]{1,16}\z'"; cases = 'W-V-shape-user-alpha' }
  @{ id = 'mW-shape-traces-user'; b = 'W'; find = "traces_username = '\A[0-9]{1,16}\z'"; repl = "traces_username = '\A\S+\z'"; cases = 'W-V-*' }
  @{ id = 'mW-shape-static'; b = 'W'; find = "metrics_username = '\A[0-9]{1,16}\z'"; repl = "metrics_username = '\A[0-9]{1,17}\z'"; cases = 'ST-static-W' }
  @{ id = 'mW-shape-token'; b = 'W'; find = "token = '\Aglc_[A-Za-z0-9+/=_-]{32,}\z'"; repl = "token = '\A[A-Za-z0-9+/=_-]{32,}\z'"; cases = 'W-V-shape-token-prefix' }
  @{ id = 'mW-glsa'; b = 'W'; find = "if (`$v.StartsWith('glsa_', [StringComparison]::Ordinal))"; repl = "if (`$false)"; cases = 'W-V-glsa-token' }
  @{ id = 'mW-hvs'; b = 'W'; find = "if (`$v.StartsWith('hvs.', [StringComparison]::Ordinal))"; repl = "if (`$false)"; cases = 'W-V-hvs-user' }
  @{ id = 'mW-charset'; b = 'W'; find = "if (`$v -cnotmatch '\A[\x21-\x7E]{1,1024}\z')"; repl = "if (`$false)"; cases = 'W-V-charset-space' }
  @{ id = 'mW-dup'; b = 'W'; find = 'if (& $eq $vals[$pk] $v)'; repl = 'if ($false)'; cases = 'W-V-dup-user' }
  @{ id = 'mW-empty'; b = 'W'; find = 'if ($v.Length -eq 0) {'; repl = 'if ($false) {'; cases = 'W-V-empty-first' }
  @{ id = 'mW-identity'; b = 'W'; find = 'if (-not (& $eq $cn $clusterName))'; repl = 'if ($false)'; cases = 'PV-W-identity' }
  @{ id = 'mW-present-diff'; b = 'W'; find = 'if ($diff.Count -gt 0) {'; repl = 'if ($false) {'; cases = 'W-03' }
  @{ id = 'mW-present-keys'; b = 'W'; find = 'if (-not $kc.ok -or $nonStr.Count -gt 0) {'; repl = 'if ($false) {'; cases = 'W-04' }
  @{ id = 'mW-dead'; b = 'W'; find = "if (& `$eq `$s.kind 'dead') {"; repl = 'if ($false) {'; cases = 'W-05' }
  @{ id = 'mW-cas'; b = 'W'; find = '$po = @($json | vault kv put "-cas=0" $kvPath - 2>&1)'; repl = '$po = @($json | vault kv put "-cas=1" $kvPath - 2>&1)'; cases = 'W-01' }
  @{ id = 'mW-argv'; b = 'W'; find = '$po = @($json | vault kv put "-cas=0" $kvPath - 2>&1)'; repl = '$po = @(vault kv put "-cas=0" $kvPath "token=$($vals[''token''])" 2>&1)'; cases = 'W-01' }
  @{ id = 'mW-print'; b = 'W'; find = 'Write-Host "OK   $k — 꼴 확인(값 미출력)"'; repl = 'Write-Host "OK   $k — $($vals[$k])"'; cases = 'W-01' }
  # 보정 2026-12-17(T099 보정과 같은 바늘): OK 줄에 값 해시 앞 8자(대문자 16진)를 찍는다 — 바늘이 전체 · 앞 16자뿐이던 때는 살아남는 꼴(하네스만 바꿨다 · 블록 그대로)
  @{ id = 'mW-print-hash8'; b = 'W'; find = 'Write-Host "OK   $k — 꼴 확인(값 미출력)"'; repl = 'Write-Host "OK   $k — 꼴 확인($((& $sha $vals[$k]).Substring(0, 8)))"'; cases = 'W-01' }
  @{ id = 'mW-clip-after-paste'; b = 'W'; find = 'try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }'; repl = '$null = 0'; cases = 'W-01'; first = $true }
  @{ id = 'mW-tokclean'; b = 'W'; find = 'if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }'; repl = 'if ($false) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }'; cases = 'W-01' }
  @{ id = 'mW-tokfile'; b = 'W'; find = 'if (Test-Path "$HOME/.vault-token") { Write-Host'; repl = 'if ($false) { Write-Host'; cases = 'PV-W-tokfile' }
  @{ id = 'mW-venv'; b = 'W'; find = 'if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_*'; repl = 'if ($false) { Write-Host "STOP 이 창에 VAULT_*'; cases = 'PV-W-env' }
  @{ id = 'mW-clipcheck'; b = 'W'; find = 'if ($cs.Length -gt 0) {'; repl = 'if ($false) {'; cases = 'CB-W-hist1' }
  @{ id = 'mW-notroot'; b = 'W'; find = "if (-not (& `$has `$pol 'root'))"; repl = 'if ($false)'; cases = 'PV-W-notroot' }
  @{ id = 'mW-rbhash'; b = 'W'; find = 'if ($badHash.Count -gt 0) {'; repl = 'if ($false) {'; cases = 'W-16' }
  @{ id = 'mW-rbver'; b = 'W'; find = "if ([string]`$vno -cne '1') {"; repl = 'if ($false) {'; cases = 'W-14' }
  @{ id = 'mW-cas-stop'; b = 'W'; find = 'if ($casHit -and -not $isV1) {'; repl = 'if ($false) {'; cases = 'W-24,W-25' }
  @{ id = 'mW-cas-other'; b = 'W'; find = 'if ($casHit -and $mismatch) {'; repl = 'if ($false) {'; cases = 'W-07' }
  @{ id = 'mW-cas-own'; b = 'W'; find = 'if ($casHit) { Write-Host ''STOP put 이 CAS 로 거부됐지만'; repl = 'if ($false) { Write-Host ''STOP put 이 CAS 로 거부됐지만'; cases = 'W-23' }
  @{ id = 'mW-retries'; b = 'W'; find = '$env:VAULT_MAX_RETRIES = ''0'''; repl = '$null = 0'; cases = 'W-01,W-22' }
  @{ id = 'mW-retries-clean'; b = 'W'; find = 'Remove-Item Env:VAULT_MAX_RETRIES -ErrorAction SilentlyContinue'; repl = '$null = 0'; cases = 'W-01'; first = $true }
  @{ id = 'mW-envleak'; b = 'W'; find = 'Write-Host ''OK   값 7'; repl = '$env:VAULT_ADDR = $vals[''token'']; $null = vault version 2>$null; Remove-Item Env:VAULT_ADDR; Write-Host ''OK   값 7'; cases = 'W-01' }
  @{ id = 'mW-race'; b = 'W'; find = 'if ($lost -and $mismatch) {'; repl = 'if ($false) {'; cases = 'W-10' }
  @{ id = 'mW-order'; b = 'W'; find = '# ---------- 3) 값 일곱'; repl = '$null = vault status "-format=json" 2>$null; # ---------- 3) 값 일곱'; cases = 'W-V-empty-first' }
  @{ id = 'mW-args'; b = 'W'; find = 'if ($nArg -gt 0) {'; repl = 'if ($false) {'; cases = 'PV-W-args' }
  @{ id = 'mR-identity'; b = 'R'; find = 'if (-not (& $eq $cn $clusterName))'; repl = 'if ($false)'; cases = 'PV-R-identity' }
  @{ id = 'mR-destroyed'; b = 'R'; find = 'if ($des) { return [pscustomobject]@{ kind = ''dead'''; repl = 'if ($false) { return [pscustomobject]@{ kind = ''dead'''; cases = 'R-05' }
  @{ id = 'mR-keys'; b = 'R'; find = 'if (-not $k.ok) {'; repl = 'if ($false) {'; cases = 'R-07' }
  @{ id = 'mR-print'; b = 'R'; find = '$o = $null'; repl = 'Write-Host ($o -join '' ''); $o = $null'; cases = 'R-02'; first = $true }
  @{ id = 'mR-tokclean'; b = 'R'; find = 'if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }'; repl = 'if ($false) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }'; cases = 'R-01' }
  @{ id = 'mR-venv'; b = 'R'; find = 'if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_*'; repl = 'if ($false) { Write-Host "STOP 이 창에 VAULT_*'; cases = 'PV-R-env' }
  @{ id = 'mR-clipcheck'; b = 'R'; find = 'if ($cs.Length -gt 0) {'; repl = 'if ($false) {'; cases = 'CB-R-hist1' }
  @{ id = 'mR-args'; b = 'R'; find = 'if ($nArg -gt 0) {'; repl = 'if ($false) {'; cases = 'PV-R-args' }
  @{ id = 'mR-subinfo'; b = 'R'; find = "`$hasIac = @(`$kids | Where-Object { (& `$eq `$_ 'iac') -or (& `$eq `$_ 'iac/') }).Count -gt 0"; repl = '$hasIac = $false'; cases = 'R-11' }
  @{ id = 'mR-list-empty'; b = 'R'; find = '$listEmpty = $rc -eq 2 -and'; repl = '$listEmpty = $false -and'; cases = 'R-18' } )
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
    if ($hits.Count -ne 1) { [void]$rows.Add([pscustomobject]@{ id = $m['id']; result = 'INVALID'; caught = "찾는 글자가 $($hits.Count)줄"; cases = $m['cases'] }); continue }
    $new = [string[]]$orig.Clone()
    $new[$hits[0]] = $orig[$hits[0]].Replace([string]$m['find'], [string]$m['repl'])
    $diff = 0; for ($i = 0; $i -lt $orig.Count; $i++) { if (-not (SEq $orig[$i] $new[$i])) { $diff++ } }
    if ($diff -ne 1) { [void]$rows.Add([pscustomobject]@{ id = $m['id']; result = 'INVALID'; caught = "다른 줄 $diff"; cases = $m['cases'] }); continue }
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
  Write-Host "`n변이 $($rows.Count) · KILLED $k · 그 밖 $($rows.Count - $k) · $([Math]::Round($Clock.Elapsed.TotalSeconds, 1)) s · 사본 = $mutRoot"
  Write-Host "SELF-home(.kube 맨 위 · .cloudflared 전부 — 이름 · 시각): $(if ($homeSame) { '전후 같음' } else { '달라졌다 — 멈추고 보고' }) · 항목 $($HomeBefore.Count)"
  Write-Host (Canary-Line $canary)
  if ($k -eq $rows.Count -and $rows.Count -gt 0 -and $homeSame -and $canary.ok) { exit 0 } else { exit 1 } }

# ================================================================ 사례
foreach ($bk in $BLOCKS.Keys) { Run-Static $bk }
Run-Detector
$Prof = [ordered]@{
  R = @{ b = 'R'; px = 'r1gc='; vals = @(); tail = @() }
  W = @{ b = 'W'; px = 'w1gc='; vals = (WIn); tail = @('seed') } }
function PIn { param($pf, [string]$tok) , [string[]]@(@($pf['vals']) + @($tok) + @($pf['tail'])) }

# ---------------------------------------------------------------- CB: 클립보드 점검(블록마다 — 첫 보안 입력 · Vault 보다 먼저 · STOP 이면 아무것도 묻지 않는다)
$CbVariants = @(
  @{ k = 'default'; d = '기록 0 · 동기화 후보 값 없음 → 진행(기록 off · 동기화 unverified — 꺼짐 확정 아님)'; s = { }; stop = ''; want = @('INFO clipboard-history=off', 'INFO clipboard-sync=unverified(') }
  @{ k = 'absent'; d = '기록 값 없음 → 진행(default-off)'; s = { [void]$C['reg']['usr'].Remove('EnableClipboardHistory') }; stop = ''; want = @('INFO clipboard-history=default-off') }
  @{ k = 'policy-off'; d = '정책 0 둘 + 사용자 1 → 진행(정책이 이긴다)'; s = { $C['reg']['pol']['AllowClipboardHistory'] = (Dw 0); $C['reg']['pol']['AllowCrossDeviceClipboard'] = (Dw 0); $C['reg']['usr']['EnableClipboardHistory'] = (Dw 1); $C['reg']['usr']['EnableCloudClipboard'] = (Dw 1) }; stop = ''; want = @('INFO clipboard-history=policy-off', 'INFO clipboard-sync=policy-off') }
  @{ k = 'hist1'; d = '기록 켜짐 → STOP clipboard-history-on(입력 · Vault 0)'; s = { $C['reg']['usr']['EnableClipboardHistory'] = (Dw 1) }; stop = 'clipboard-history-on'; want = @('설정 → 시스템 → 클립보드', 'Win+V') }
  @{ k = 'sync1'; d = '동기화 켜짐(EnableCloudClipboard) → STOP clipboard-sync-on'; s = { $C['reg']['usr']['EnableCloudClipboard'] = (Dw 1) }; stop = 'clipboard-sync-on'; want = @('Win+V') }
  @{ k = 'unreadable'; d = '사용자 값 읽기 예외 → STOP clipboard-unreadable(fail-closed)'; s = { $C['regThrow'] = @('usr:*') }; stop = 'clipboard-unreadable'; want = @('창 D 체크리스트') }
  @{ k = 'qword'; d = '동기화 후보가 QWORD → STOP clipboard-unreadable(DWORD 아님)'; s = { $C['reg']['usr']['EnableCloudClipboard'] = (Qw 0) }; stop = 'clipboard-unreadable'; want = @() } )
foreach ($bk in $Prof.Keys) {
  $pf = $Prof[$bk]
  $inp = PIn $pf $ROOT
  foreach ($v in $CbVariants) {
    $want = @($v['want'])
    if ($v['stop']) {
      if ((SEq $bk 'W') -and ([string]$v['stop']).EndsWith('-on', [StringComparison]::Ordinal)) { $want += 'Grafana Cloud 값' }
      Run-Case -Id "CB-$bk-$($v['k'])" -Desc "클립보드 점검 — $($v['d'])" -Block $pf['b'] -Group 'CB' -Setup $v['s'] -Inputs $inp -End "$($pf['px'])STOP $($v['stop'])" -Want $want -Left $inp.Count -NoVault -NoSecure -ClipFirst -Judge:(SEq $bk 'R') }
    else {
      $endOk = if (SEq $bk 'R') { 'r1gc=absent' } else { $W_PASS }
      Run-Case -Id "CB-$bk-$($v['k'])" -Desc "클립보드 점검 — $($v['d'])" -Block $pf['b'] -Group 'CB' -Setup $v['s'] -Inputs $inp -End $endOk -Want $want -ClipFirst -Judge:(SEq $bk 'R') } } }

# ---------------------------------------------------------------- ML: 모듈 로깅 → 아무것도 묻기 전에 멈춤(블록마다)
$MlVariants = @(
  @{ k = 'policy'; d = '정책 키 EnableModuleLogging=1'; s = { $C['policy'][$ML_POL] = @{ EnableModuleLogging = 1 } } }
  @{ k = 'winpol'; d = 'UseWindowsPowerShellPolicySetting=1 + Windows PowerShell 키 EnableModuleLogging=1'; s = { $C['policy'][$ML_POL] = @{ UseWindowsPowerShellPolicySetting = 1 }; $C['policy'][$ML_WIN] = @{ EnableModuleLogging = 1 } } }
  @{ k = 'eff'; d = '실효 켜짐(Utility LogPipelineExecutionDetails)'; s = { $C['modLog'] = @{ 'Microsoft.PowerShell.Utility' = $true } } }
  @{ k = 'core'; d = '실효 켜짐(Core 스냅인)'; s = { $C['coreLog'] = $true } }
  @{ k = 'cfg'; d = '사용자 powershell.config.json 에 ModuleLogging 낱말(값 무관)'; s = { $C['cfg']['user'] = '{"PowerShellPolicies":{"ModuleLogging":{"EnableModuleLogging":false}}}' } }
  @{ k = 'escape'; d = '시스템 powershell.config.json 에 역슬래시-u 이스케이프(키 우회 꼴)'; s = { $C['cfg']['system'] = '{"PowerShellPolicies":{"' + [char]92 + 'u004doduleLogging":{}}}' } } )
foreach ($bk in $Prof.Keys) {
  $pf = $Prof[$bk]
  $inp = PIn $pf $ROOT
  foreach ($v in $MlVariants) {
    Run-Case -Id "ML-$bk-$($v['k'])" -Desc "모듈 로깅 — $($v['d']) → STOP module-logging(클립보드 · Vault · 입력 0)" -Block $pf['b'] -Group 'ML' -Setup $v['s'] -Inputs $inp -End "$($pf['px'])STOP module-logging" -Left $inp.Count -NoVault -NoSecure `
      -Post { Check '클립보드 점검 0 · vault 해석 0(모듈 로깅이 첫 관문)' ((Ev-First 'reg:clip:') -lt 0 -and (Ev-First 'cmd:resolve:vault') -lt 0) } } }

# ---------------------------------------------------------------- PV: 창 · Vault 전제(블록마다 같은 갈래 — 끝 줄 · Vault 호출 수 · 보안 입력 수)
$PvGuard = @(
  @{ k = 'tokfile'; d = '~/.vault-token 있음(픽스처 홈에 심음) → STOP vault-token-file'; s = { $C['vaultTokenFile'] = $true }; end = 'STOP vault-token-file' }
  @{ k = 'env'; d = '창에 VAULT_TOKEN 이 이미 있다 → STOP vault-env(건드리지 않음)'; env = @{ VAULT_TOKEN = $WRONG }; end = 'STOP vault-env'; want = @('VAULT_TOKEN') }
  @{ k = 'env-addr'; d = 'VAULT_ADDR 가 18200 이 아니다 → STOP vault-env'; env = @{ VAULT_ADDR = 'http://127.0.0.1:8200' }; end = 'STOP vault-env' }
  @{ k = 'env-other'; d = '그 밖 VAULT_* 이름(VAULT_NAMESPACE) → STOP vault-env · 이름만 낸다'; env = @{ VAULT_NAMESPACE = 'zq9k-ns-v4r7-m2p8' }; end = 'STOP vault-env'; want = @('VAULT_NAMESPACE'); extra = @('zq9k-ns-v4r7-m2p8') }
  @{ k = 'cli'; d = 'vault CLI 없음 → STOP vault-cli-missing'; s = { $C['vaultCmd'] = 'missing' }; end = 'STOP vault-cli-missing' }
  @{ k = 'cliapp'; d = 'vault 첫 해석이 함수(가림) → STOP vault-cli-not-application'; s = { $C['vaultCmd'] = 'function' }; end = 'STOP vault-cli-not-application' }
  @{ k = 'args'; d = '파일 실행에 남는 인자 하나 → STOP args(1) · 인자 값 미출력'; args = @('zx9k-q7w3-p4m8-a1b2-c3d4'); end = 'STOP args(1)'; extra = @('zx9k-q7w3-p4m8-a1b2-c3d4') } )
foreach ($bk in $Prof.Keys) {
  $pf = $Prof[$bk]
  $inp = PIn $pf $ROOT
  foreach ($v in $PvGuard) {
    $env0 = @{}; if ($v.ContainsKey('env')) { $env0 = $v['env'] }
    $args0 = @(); if ($v.ContainsKey('args')) { $args0 = @($v['args']) }
    $want = @(); if ($v.ContainsKey('want')) { $want = @($v['want']) }
    $extra = @(); if ($v.ContainsKey('extra')) { $extra = @($v['extra']) }
    $s0 = $v['s']; if ($null -eq $s0) { $s0 = { } }
    $s1 = [scriptblock]::Create("& `$s0; `$C['extraSecrets'] = @(" + ((@($extra) | ForEach-Object { "'$_'" }) -join ', ') + ')')
    Run-Case -Id "PV-$bk-$($v['k'])" -Desc "전제 — $($v['d'])" -Block $pf['b'] -Group 'PV' -Setup $s1 -Inputs $inp -Env $env0 -BlockArgs $args0 -End "$($pf['px'])$($v['end'])" -Want $want -Left $inp.Count -NoVault -NoSecure -Judge:(SEq $bk 'R') } }
$PvVault = @(
  @{ k = 'unreach'; d = 'Vault 닿지 않음(지속) → 5 s 뒤 1회 → WAIT vault-unreachable'; s = { $C['F']['status'] = 'down' }; end = 'WAIT vault-unreachable'; post = { Check 'status 2회 · 5 s 기다림 1회' ((Ev-Count 'vault:status') -eq 2 -and (Ev-Count 'sleep:5000') -eq 1) } }
  @{ k = 'garbage'; d = 'status 응답 해석 불가 → WAIT vault-unreachable'; s = { $C['F']['status'] = 'garbage' }; end = 'WAIT vault-unreachable' }
  @{ k = 'uninit'; d = 'Vault 미초기화 → STOP vault-uninitialized'; s = { $C['F']['status'] = 'uninit' }; end = 'STOP vault-uninitialized' }
  @{ k = 'sealed'; d = 'Vault sealed → STOP vault-sealed'; s = { $C['F']['status'] = 'sealed' }; end = 'STOP vault-sealed' }
  @{ k = 'status'; d = 'unsealed 인데 exit 1 → STOP vault-status'; s = { $C['F']['status'] = 'rc1' }; end = 'STOP vault-status' }
  @{ k = 'identity'; d = 'cluster_name 이 다른 Vault → STOP vault-identity(root 토큰을 묻지 않는다)'; s = { $C['cluster'] = 'vault-cluster-0badc0de' }; end = 'STOP vault-identity'; want = @('vault-cluster-0badc0de', $CLUSTER) }
  @{ k = 'identity-absent'; d = 'cluster_name 없음 → STOP vault-identity'; s = { $C['clusterAbsent'] = $true }; end = 'STOP vault-identity'; want = @('(없음)') }
  @{ k = 'identity-ctrl'; d = 'cluster_name 에 제어열 → STOP vault-identity · 화면 제어 문자 0'; s = { $C['cluster'] = $CLUSTER + [char]27 + ']52;c;QUJD' + [char]7 }; end = 'STOP vault-identity' } )
foreach ($bk in $Prof.Keys) {
  $pf = $Prof[$bk]
  $inp = PIn $pf $ROOT
  foreach ($v in $PvVault) {
    $want = @(); if ($v.ContainsKey('want')) { $want = @($v['want']) }
    $nVals = @($pf['vals']).Count
    # 변수 이름에 주의: 만든 스크립트블록은 Invoke-Case 안에서 동적 범위로 이름을 푼다(그 함수의 -Post 와 같은 이름이면 자기 자신을 부른다)
    $pvPost = $v['post']; if ($null -eq $pvPost) { $pvPost = { } }
    $pvPost2 = [scriptblock]::Create("& `$pvPost; Check '보안 입력 = 값 $nVals(root 토큰 0) · token lookup 0 · kv 0' ((Ev-Count 'read:secure') -eq $nVals -and (Ev-First 'vault:token-lookup') -lt 0 -and (Ev-First 'vault:meta-get') -lt 0 -and (Ev-First 'vault:put') -lt 0)")
    Run-Case -Id "PV-$bk-$($v['k'])" -Desc "Vault 도달 · 신원 — $($v['d'])" -Block $pf['b'] -Group 'PV' -Setup $v['s'] -Inputs $inp -End "$($pf['px'])$($v['end'])" -Want $want -Left (1 + @($pf['tail']).Count) -ClipFirst -Judge:(SEq $bk 'R') -Post $pvPost2 } }
$PvTok = @(
  @{ k = 'empty'; d = 'root 토큰 빈 입력 → STOP input-empty(root-token) · lookup 0'; tok = ''; end = 'STOP input-empty(root-token)'; lookup = 0 }
  @{ k = 'form'; d = 'root 토큰 꼴 아님 → STOP token-form(Vault 로 보내지 않음)'; tok = 'zq7x-NoPrefix-k3wp9mlq'; end = 'STOP token-form'; lookup = 0 }
  @{ k = 'glc-at-root'; d = 'Grafana 토큰을 root 토큰 자리에 붙임 → STOP token-form(Vault 로 보내지 않음)'; tok = [string]$VAL['token']; end = 'STOP token-form'; lookup = 0 }
  @{ k = 'lookup'; d = 'root 아닌 토큰(lookup 403) → STOP token-lookup'; tok = $WRONG; end = 'STOP token-lookup'; lookup = 1 }
  @{ k = 'notroot'; d = '토큰 정책에 root 없음 → STOP token-not-root'; tok = $ROOT; s = { $C['policies'] = @('default') }; end = 'STOP token-not-root'; lookup = 1 } )
foreach ($bk in $Prof.Keys) {
  $pf = $Prof[$bk]
  foreach ($v in $PvTok) {
    $inp = PIn $pf ([string]$v['tok'])
    $s0 = $v['s']; if ($null -eq $s0) { $s0 = { } }
    $post = [scriptblock]::Create("Check 'token lookup $($v['lookup'])회 · kv 읽기 · 쓰기 0(토큰 판정에서 멈춤)' ((Ev-Count 'vault:token-lookup') -eq $($v['lookup']) -and (Ev-First 'vault:meta-get') -lt 0 -and (Ev-First 'vault:kv-get') -lt 0 -and (Ev-First 'vault:put') -lt 0)")
    Run-Case -Id "PV-$bk-$($v['k'])" -Desc "root 토큰 — $($v['d'])" -Block $pf['b'] -Group 'PV' -Setup $s0 -Inputs $inp -End "$($pf['px'])$($v['end'])" -Left @($pf['tail']).Count -ClipFirst -Judge:(SEq $bk 'R') -Post $post } }

# ---------------------------------------------------------------- R(판정 · 쓰기 0 · 값 · 해시 미출력)
function CaseR { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [string[]]$Inputs = @($ROOT), [int]$Left = 0)
  Run-Case -Id $Id -Desc $Desc -Block 'R' -Setup $Setup -Inputs $Inputs -End $End -Want $Want -NotWant $NotWant -Post $Post -Left $Left -Judge -ClipFirst }
$rOne = { Check '보안 입력 = root 토큰 1회(값 입력 0)' ((Ev-Count 'read:secure') -eq 1) }
CaseR 'R-01' 'absent → r1gc=absent · 하위 정보 줄(iac · alerting 없음)' { } 'r1gc=absent' @('iac=없음', 'alerting=없음') -Post { & $rOne; Check 'absent 는 데이터를 읽지 않는다(kv get 0)' ((Ev-First 'vault:kv-get') -lt 0) }
CaseR 'R-02' 'present v1(키 일곱 정확) → present(keys=정렬, version=1) · 값 · 해시 미출력' { Seed-Kv $C (Map $VAL) 1 } $R_PRESENT1 -Post { & $rOne; Check 'kv get 1회(키 이름만)' ((Ev-Count 'vault:kv-get') -eq 1) }
CaseR 'R-03' 'present v3 → version=3' { Seed-Kv $C (Map $VAL) 3 } "r1gc=present(keys=$KEYS_SORTED, version=3)"
CaseR 'R-04' 'dead(현재 판 삭제 예약) → STOP dead(version=1) · 데이터 읽기 0' { Seed-Kv $C (Map $VAL) 1 '2026-12-15T00:00:00Z' } 'r1gc=STOP dead(version=1)' -Post { Check 'dead 는 데이터를 읽지 않는다' ((Ev-First 'vault:kv-get') -lt 0) }
CaseR 'R-05' 'dead(현재 판 파기) → STOP dead(version=2)' { Seed-Kv $C (Map $VAL) 2 '' $true } 'r1gc=STOP dead(version=2)'
CaseR 'R-06' 'dead(current_version 0 — 메타데이터만) → STOP dead(version=0)' { Seed-Kv $C (Map $VAL) 0 } 'r1gc=STOP dead(version=0)'
CaseR 'R-07' 'present 키 여섯(token 없음) → STOP present-unexpected · 모자람 이름 · 값 0' { $m = Map $VAL; $m.Remove('token'); Seed-Kv $C $m 1 } 'r1gc=STOP present-unexpected' @('모자람: token')
CaseR 'R-08' 'present 키 여덟(여분 하나) → STOP present-unexpected · 여분 이름 미출력' { $m = Map $VAL; $m['note_extra_key'] = 'zr08-x7q2-k9m4-p3v6'; Seed-Kv $C $m 1 } 'r1gc=STOP present-unexpected' @('여분 1개') @('note_extra_key')
CaseR 'R-09' 'metadata 403 → STOP read-error(metadata) · 재시도 0' { $C['F']['metaErr'] = $true } 'r1gc=STOP read-error(metadata)' -Post { Check 'metadata 조회 1회' ((Ev-Count 'vault:meta-get') -eq 1) }
CaseR 'R-10' 'kv get 403(present) → STOP read-error(kv-get)' { Seed-Kv $C (Map $VAL) 1; $C['F']['getErr'] = $true } 'r1gc=STOP read-error(kv-get)'
CaseR 'R-11' '하위 iac · alerting 있음(T099) → INFO 한 줄(판정 밖) · absent 그대로' { $C['list'] = @('alerting', 'iac') } 'r1gc=absent' @('iac=있음', 'alerting=있음', '그 밖 0개') -Post { Check '하위 정보 줄 1개' (@(@($global:R['items']) | Where-Object { ([string]$_['s']).StartsWith('INFO kv/platform/grafana-cloud/ 아래', [StringComparison]::Ordinal) }).Count -eq 1) }
CaseR 'R-11b' '하위 iac/(자식 있음) · 그 밖 하나 → iac=있음 · alerting=없음 · 그 밖 1개 · present 그대로' { Seed-Kv $C (Map $VAL) 1; $C['list'] = @('iac/', 'zz-other') } $R_PRESENT1 @('iac=있음', 'alerting=없음', '그 밖 1개') @('zz-other')
CaseR 'R-12' 'LIST 403 → 정보 줄 「판독 불가」 · 판정 그대로 absent' { $C['F']['listErr'] = $true } 'r1gc=absent' @('판독 불가')
CaseR 'R-13' 'kv get 의 data.data 가 객체 아님 → STOP read-error(kv-get)' { Seed-Kv $C (Map $VAL) 1; $C['F']['getShape'] = 'array' } 'r1gc=STOP read-error(kv-get)'
CaseR 'R-14' 'metadata 응답 해석 불가 → STOP read-error(metadata)' { $C['F']['metaGarbage'] = $true } 'r1gc=STOP read-error(metadata)'
CaseR 'R-15' 'Vault 한 번 닿지 않음 → 5 s 뒤 다시 → absent' { $C['statusSeq'] = @('down') } 'r1gc=absent' -Post { Check 'status 2회' ((Ev-Count 'vault:status') -eq 2) }
CaseR 'R-16' 'status 응답에 제어열(server 판) → 화면 제어 문자 0 · absent' { $C['F']['status'] = 'ctrl' } 'r1gc=absent'
Run-Case -Id 'R-17' -Desc 'VAULT_ADDR=http://127.0.0.1:18200 이 미리 있다 → 진행 · 블록이 지우지 않는다(창의 것)' -Block 'R' -Inputs @($ROOT) -Env @{ VAULT_ADDR = 'http://127.0.0.1:18200' } -End 'r1gc=absent' -Judge -ClipFirst
# 빈 LIST 정보 줄(T099 보정 2026-12-16 · 라이브 2026-12-16 ① · ③ 「판독 불가(exit=2)」 가설 — vault v2.1.0 kv_list.go: -format=json 이면 stdout {} · exit 2 · stderr 0)
$rList1 = { Check '하위 정보 줄 1개 · 판독 불가 아님' (@(@($global:R['items']) | Where-Object { ([string]$_['s']).StartsWith('INFO kv/platform/grafana-cloud/ 아래', [StringComparison]::Ordinal) }).Count -eq 1) }
CaseR 'R-18' 'LIST 빈 결과(-format=json — stdout {} · exit 2 · stderr 0) · 경로 absent → 정보 줄 iac=없음 · alerting=없음 · 그 밖 0개 · absent 그대로' { } 'r1gc=absent' @('iac=없음 · alerting=없음 · 그 밖 0개') @('판독 불가') -Post $rList1
CaseR 'R-18b' 'present v1 · LIST 빈 결과(json — 하위 없음) → 정보 줄 없음 · present 그대로' { Seed-Kv $C (Map $VAL) 1 } $R_PRESENT1 @('iac=없음 · alerting=없음 · 그 밖 0개') @('판독 불가') -Post $rList1
CaseR 'R-18c' 'LIST 빈 결과(옛 모형 — table 꼴 stderr No value found · exit 2) → 정보 줄 없음(그 갈래도 그대로)' { $C['listEmpty'] = 'stderr' } 'r1gc=absent' @('iac=없음 · alerting=없음 · 그 밖 0개') @('판독 불가')
CaseR 'R-18d' 'LIST exit 2 · stdout {} 인데 stderr 오류 줄이 함께 → 판독 불가(빈 LIST 로 읽지 않는다 — fail-closed) · 판정 그대로' { $C['listEmpty'] = 'jsonErr' } 'r1gc=absent' @('판독 불가(exit=2') @('iac=없음')

# ---------------------------------------------------------------- W(쓰기 — 값 일곱(꼴 · 서로 다름 — Vault 0) → 도달 · 신원 → root 토큰 → 판정 → seed → put -cas=0 → 되읽기)
function CaseW { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [string[]]$Inputs = $WIN, [int]$Left = 0, [string[]]$Words = @('seed'), [hashtable]$Env = @{})
  Run-Case -Id $Id -Desc $Desc -Block 'W' -Setup $Setup -Inputs $Inputs -End $End -Want $Want -NotWant $NotWant -Post $Post -Left $Left -Words $Words -Env $Env -ClipFirst }
# 값 단계 순서: 일곱 번째 보안 입력 뒤에야 첫 vault 호출 · status 가 root 토큰 입력보다 먼저
$wOrder = {
  $i7 = Ev-Nth 'read:secure' 7; $iV = Ev-First 'vault:'
  Check '값 일곱 입력이 끝난 뒤에야 첫 vault 호출(값 단계 Vault 0)' ($i7 -ge 0 -and $iV -gt $i7) "7번째 보안 입력 $i7 · 첫 vault $iV"
  $pr = @($global:R['prompts'])
  $okp = $pr.Count -ge 7; for ($i = 0; $i -lt 7 -and $okp; $i++) { $okp = ([string]$pr[$i]).StartsWith($KEYS[$i] + ' ', [StringComparison]::Ordinal) }
  Check '값 프롬프트 일곱 = 키 이름 순서(metrics_url → … → token)' $okp }
$wGood = {
  & $wOrder
  $pu = Puts
  Check 'put 1회 · -cas=0 · stdin(-) · 보낸 키 = 일곱 정확' ($pu.Count -eq 1 -and $pu[0]['cas'] -eq 0 -and [bool]$pu[0]['stdin'] -and [int]$pu[0]['trailing'] -eq 1 -and (SEq ((@($pu[0]['keys']) | Sort-Object -CaseSensitive) -join ',') $KEYS_SORTED))
  $kc = Kv-Cur
  $okv = $null -ne $kc -and $kc.cur -eq 1 -and $null -ne $kc.data -and @($kc.data.Keys).Count -eq 7
  if ($okv) { foreach ($k in $KEYS) { if (-not (SEq $kc.data[$k] $VAL[$k])) { $okv = $false } } }
  Check 'kv v1 = 입력한 값 일곱 그대로(JSON stdin 왕복)' $okv
  Check 'argv 에 값 0 · put argv = kv put -cas=0 <경로> -' (@($global:R['argv']) -ccontains "kv put -cas=0 $KV -") }
CaseW 'W-01' 'absent → 값 일곱 → 도달 · 신원 → root → seed → put -cas=0(JSON stdin) → 되읽기 일치 → PASS' { } $W_PASS @('OK   값 7', "cluster_name = $CLUSTER") -Post $wGood
CaseW 'W-02' 'present(같은 값 일곱) → SKIP present-same(version=1) · 쓰기 0 · seed 정지점 없음' { Seed-Kv $C (Map $VAL) 1 } 'w1gc=SKIP present-same(version=1)' -Inputs (WIn -Tail @($ROOT)) -Post { Check 'put 0' ((Puts).Count -eq 0) }
CaseW 'W-02b' 'present v4(같은 값) → SKIP present-same(version=4)' { Seed-Kv $C (Map $VAL) 4 } 'w1gc=SKIP present-same(version=4)' -Inputs (WIn -Tail @($ROOT))
CaseW 'W-03' 'present(token 만 다름) → STOP present-different · 다른 키 이름만 · 쓰기 0(덮어쓰지 않는다)' { $m = Map $VAL; $m['token'] = $VAL2['token']; Seed-Kv $C $m 1 } 'w1gc=STOP present-different' @('다른 키: token') -Inputs (WIn -Tail @($ROOT)) -Post { Check 'put 0 · kv 그대로' ((Puts).Count -eq 0 -and (Kv-Cur).cur -eq 1 -and (SEq (Kv-Cur).data['token'] $VAL2['token'])) }
CaseW 'W-03b' 'present(metrics_url · logs_username 다름) → STOP present-different · 두 키 이름' { $m = Map $VAL; $m['metrics_url'] = $VAL2['metrics_url']; $m['logs_username'] = $VAL2['logs_username']; Seed-Kv $C $m 1 } 'w1gc=STOP present-different' @('다른 키: metrics_url · logs_username') -Inputs (WIn -Tail @($ROOT)) -Post { Check 'put 0' ((Puts).Count -eq 0) }
CaseW 'W-04' 'present 키 여섯 → STOP present-unexpected · 쓰기 0' { $m = Map $VAL; $m.Remove('traces_username'); Seed-Kv $C $m 1 } 'w1gc=STOP present-unexpected' @('모자람: traces_username') -Inputs (WIn -Tail @($ROOT)) -Post { Check 'put 0' ((Puts).Count -eq 0) }
CaseW 'W-04b' 'present 값이 문자열 아님(username 이 수) → STOP present-unexpected' { $m = Map $VAL; $m['metrics_username'] = [long]$VAL['metrics_username']; Seed-Kv $C $m 1 } 'w1gc=STOP present-unexpected' @('문자열이 아닌 키 1개') -Inputs (WIn -Tail @($ROOT)) -Post { Check 'put 0' ((Puts).Count -eq 0) }
CaseW 'W-05' 'dead(현재 판 파기) → STOP dead(version=1) · 데이터 읽기 0 · 쓰기 0' { Seed-Kv $C (Map $VAL) 1 '' $true } 'w1gc=STOP dead(version=1)' -Inputs (WIn -Tail @($ROOT)) -Post { Check 'put 0 · kv get 0' ((Puts).Count -eq 0 -and (Ev-First 'vault:kv-get') -lt 0) }
CaseW 'W-05b' 'dead(삭제 예약) → STOP dead(version=2)' { Seed-Kv $C (Map $VAL) 2 '2026-12-15T00:00:00Z' } 'w1gc=STOP dead(version=2)' -Inputs (WIn -Tail @($ROOT))
CaseW 'W-06' '정지점 오타(SEED) → STOP aborted(seed) · 쓰기 0' { } 'w1gc=STOP aborted(seed)' -Inputs (WIn -Tail @($ROOT, 'SEED')) -Words @('SEED') -Post { Check 'put 0 · kv 없음' ((Puts).Count -eq 0 -and $null -eq (Kv-Cur)) }
CaseW 'W-07' 'CAS 거부 · 재판정 v1 · 되읽기 = 다른 기록자 값 → STOP cas-rejected · 재시도 0 · 덮어쓰기 0' { $C['F']['put'] = 'cas' } 'w1gc=STOP cas-rejected' @('다른 기록자') @('이 실행의 값이다') -Post { Check 'put 1회 · kv v1 = 경합 값(이 실행의 값 아님) · CAS 문구가 있어도 재판정(metadata 판정 · 재판정 = 2) · 되읽기 1' ((Puts).Count -eq 1 -and (Kv-Cur).cur -eq 1 -and (SEq (Kv-Cur).data['token'] $VALR['token']) -and (Ev-Count 'vault:meta-get') -eq 2 -and (Ev-Count 'vault:kv-get') -eq 1) }
CaseW 'W-08' 'put 403 · 재판정 absent → FAIL put-rejected(not-written)(다시 돌려도 된다)' { $C['F']['put'] = 'fail' } 'w1gc=FAIL put-rejected(not-written)' -Post { Check 'kv 없음 · put 1회' ($null -eq (Kv-Cur) -and (Puts).Count -eq 1) }
CaseW 'W-09' 'put 응답 유실 · 재판정 v1 · 되읽기 일치 → PASS (response-lost — readback)' { $C['F']['put'] = 'lost' } "$W_PASS (response-lost — readback)" -Post { Check 'put 1회(재시도 0)' ((Puts).Count -eq 1) }
CaseW 'W-10' 'put 응답 유실 · 재판정 v1 · 되읽기 다름(다른 기록자) → STOP race' { $C['F']['put'] = 'raceSilent' } 'w1gc=STOP race' -Post { Check 'put 1회 · kv = 경합 값 그대로' ((Puts).Count -eq 1 -and (SEq (Kv-Cur).data['token'] $VALR['token'])) }
CaseW 'W-11' 'put 응답 유실 · 재판정 v2 → STOP unconfirmed' { $C['F']['put'] = 'weird' } 'w1gc=STOP unconfirmed'
CaseW 'W-12' 'put 뒤 되읽기 실패(exit 2) → STOP readback-unread · 지우지 않는다' { $C['F']['tamper'] = 'rbfail' } 'w1gc=STOP readback-unread' @('되읽기 실패(exit=2)') -Post { Check 'put 1회 · kv v1 그대로' ((Puts).Count -eq 1 -and (Kv-Cur).cur -eq 1) }
CaseW 'W-13' 'put 뒤 되읽기 data.data 없음 → STOP readback-unread' { $C['F']['tamper'] = 'rbnodata' } 'w1gc=STOP readback-unread' @('해석하지 못했다')
CaseW 'W-14' 'put 뒤 되읽기 metadata.version 2 → STOP readback(version)' { $C['F']['tamper'] = 'rbver' } 'w1gc=STOP readback(version)'
CaseW 'W-15' 'put 뒤 되읽기 키 여덟 → STOP readback(keys)' { $C['F']['tamper'] = 'extraKey' } 'w1gc=STOP readback(keys)'
CaseW 'W-16' 'put 뒤 되읽기 token 해시 다름 → STOP readback(hash) · 키 이름만' { $C['F']['tamper'] = 'value' } 'w1gc=STOP readback(hash)' @('해시 불일치(token')
CaseW 'W-17' '판정 metadata 403 → STOP read-error(metadata) · 쓰기 0' { $C['F']['metaErr'] = $true } 'w1gc=STOP read-error(metadata)' -Inputs (WIn -Tail @($ROOT)) -Post { Check 'put 0' ((Puts).Count -eq 0) }
CaseW 'W-18' 'present 인데 kv get 403 → STOP read-error(kv-get) · 쓰기 0' { Seed-Kv $C (Map $VAL) 1; $C['F']['getErr'] = $true } 'w1gc=STOP read-error(kv-get)' -Inputs (WIn -Tail @($ROOT)) -Post { Check 'put 0' ((Puts).Count -eq 0) }
CaseW 'W-19' 'put 비 0(CAS 문구 없음) · 재판정 metadata 실패 → STOP unconfirmed' { $C['F']['put'] = 'raceSilent'; $C['F']['metaErrAfter'] = 1 } 'w1gc=STOP unconfirmed'
CaseW 'W-20' '값 앞뒤 공백 → 다듬어 받는다(저장 값 = 다듬은 값 · PASS)' { } $W_PASS -Inputs (WIn -Over @{ metrics_url = ('  ' + $VAL['metrics_url'] + ' '); token = (' ' + $VAL['token'] + '  ') } -Tail @($ROOT, 'seed')) -Post $wGood
CaseW 'W-21' 'finally 정리 순서(VAULT_TOKEN → VAULT_ADDR 제거 → 클립보드 비움 → 끝 줄) · VAULT_MAX_RETRIES 는 put 바로 뒤에 지운다' { } $W_PASS -Post {
  $it = Ev-Last 'env:remove:VAULT_TOKEN'; $ia = Ev-Last 'env:remove:VAULT_ADDR'; $ic = Ev-Last 'clip:set:null'; $iv = Ev-Last 'vault:'
  Check 'VAULT_TOKEN 제거 → VAULT_ADDR 제거 → 클립보드 비움 · 모두 마지막 vault 호출 뒤' ($iv -ge 0 -and $it -gt $iv -and $ia -gt $it -and $ic -gt $ia) "vault $iv · token $it · addr $ia · clip $ic"
  $ip = Ev-First 'vault:put:'; $ir = Ev-First 'env:remove:VAULT_MAX_RETRIES'; $ig = Ev-First 'vault:kv-get:' $ip
  Check 'VAULT_MAX_RETRIES 제거 = put 바로 뒤 · 되읽기 kv get 보다 먼저(읽기는 CLI 기본 재시도 그대로) · 1회' ($ip -ge 0 -and $ir -gt $ip -and $ig -gt $ir -and (Ev-Count 'env:remove:VAULT_MAX_RETRIES') -eq 1) "put $ip · 제거 $ir · 되읽기 $ig" }
CaseW 'W-22' 'put 첫 요청 기록 뒤 응답 유실(실물 CLI 모형 — VAULT_MAX_RETRIES=0 이면 다시 보내지 않는다) → 재판정 v1 · 되읽기 일치 → PASS (response-lost — readback)' { $C['F']['put'] = 'retryLost' } "$W_PASS (response-lost — readback)" -Post { Check 'put 1회 · CLI 재전송 0(모의 사건 mock:cli-resend 없음) · kv v1 = 입력 그대로' ((Puts).Count -eq 1 -and (Ev-First 'mock:cli-resend') -lt 0 -and (Kv-Cur).cur -eq 1 -and (SEq (Kv-Cur).data['token'] $VAL['token'])) }
CaseW 'W-23' 'CAS 거부인데 v1 = 이 실행의 값(기록된 첫 요청 뒤 다시 간 요청이 CAS 에 걸린 꼴) → STOP cas-rejected(own-values) · 다음 = W 다시(SKIP present-same)' { $C['F']['put'] = 'commitCas' } 'w1gc=STOP cas-rejected(own-values)' @('이 실행의 값이다', 'SKIP present-same(version=1)') @('다른 기록자') -Post { Check 'put 1회 · kv v1 = 입력 그대로 · 재판정(metadata 판정 · 재판정 = 2) · 되읽기 kv get 1' ((Puts).Count -eq 1 -and (Kv-Cur).cur -eq 1 -and (SEq (Kv-Cur).data['token'] $VAL['token']) -and (Ev-Count 'vault:meta-get') -eq 2 -and (Ev-Count 'vault:kv-get') -eq 1) }
CaseW 'W-24' 'CAS 거부 · 재판정 metadata 실패 → STOP cas-rejected(확인 불가 — unconfirmed 로 섞지 않는다)' { $C['F']['put'] = 'cas'; $C['F']['metaErrAfter'] = 1 } 'w1gc=STOP cas-rejected' @('확인할 수 없다') -Post { Check 'put 1회 · 재판정 metadata 1회 더(= 2) · 되읽기 0' ((Puts).Count -eq 1 -and (Ev-Count 'vault:meta-get') -eq 2 -and (Ev-Count 'vault:kv-get') -eq 0) }
CaseW 'W-25' 'CAS 거부인데 재판정 absent → STOP cas-rejected(FAIL put-rejected 로 단정하지 않는다)' { $C['F']['put'] = 'casPhantom' } 'w1gc=STOP cas-rejected' @('확인할 수 없다') -Post { Check 'put 1회 · kv 없음 · 재판정 metadata 1회 더(= 2)' ((Puts).Count -eq 1 -and $null -eq (Kv-Cur) -and (Ev-Count 'vault:meta-get') -eq 2) }

# ---------------------------------------------------------------- W-V: 값 단계(꼴 · 서로 다름 · 붙여 넣기 사고 — 모두 Vault 호출 0 · root 토큰 입력 0)
function CaseV { param([string]$Id, [string]$Desc, [int]$Upto, [hashtable]$Over, [string]$End, [string[]]$Want = @(), [string[]]$NotWant = @())
  $n = $Upto
  $post = [scriptblock]::Create("Check '보안 입력 = $n(값 단계에서 멈춤 · root 토큰 0)' ((Ev-Count 'read:secure') -eq $n); Check 'vault 해석은 했고(가드) Vault 호출은 0' ((Ev-First 'cmd:resolve:vault') -ge 0)")
  Run-Case -Id $Id -Desc $Desc -Block 'W' -Group 'WV' -Inputs (WIn -Over $Over -Upto $Upto) -End $End -Want $Want -NotWant $NotWant -NoVault -ClipFirst -Post $post }
CaseV 'W-V-empty-first' 'metrics_url 빈 입력 → STOP input-empty(metrics_url)' 1 @{ metrics_url = '' } 'w1gc=STOP input-empty(metrics_url)'
CaseV 'W-V-empty-token' 'token 빈 입력(마지막) → STOP input-empty(token)' 7 @{ token = '' } 'w1gc=STOP input-empty(token)'
CaseV 'W-V-hvs-user' 'root 토큰(hvs.)을 logs_username 에 붙임 → STOP vault-token-pasted(logs_username)' 4 @{ logs_username = $ROOT } 'w1gc=STOP vault-token-pasted(logs_username)'
CaseV 'W-V-hvs-token' 'hvs. 를 token 에 붙임 → STOP vault-token-pasted(token)' 7 @{ token = $WRONG } 'w1gc=STOP vault-token-pasted(token)'
CaseV 'W-V-glsa-token' 'glsa_(서비스 계정 토큰 — T099 Admin)를 token 에 → STOP sa-token(token)' 7 @{ token = $GLSA } 'w1gc=STOP sa-token(token)' @('glsa_')
CaseV 'W-V-glsa-url' 'glsa_ 를 metrics_url 에 → STOP sa-token(metrics_url)' 1 @{ metrics_url = $GLSA } 'w1gc=STOP sa-token(metrics_url)'
CaseV 'W-V-charset-space' 'token 가운데 공백 → STOP charset(token)' 7 @{ token = ($VAL['token'].Substring(0, 50) + ' ' + $VAL['token'].Substring(50)) } 'w1gc=STOP charset(token)'
CaseV 'W-V-charset-tab' 'metrics_url 가운데 TAB → STOP charset(metrics_url)' 1 @{ metrics_url = ($VAL['metrics_url'].Substring(0, 20) + [char]9 + $VAL['metrics_url'].Substring(20)) } 'w1gc=STOP charset(metrics_url)'
CaseV 'W-V-charset-fullwidth' 'username 에 전각 숫자(ASCII 밖) → STOP charset(metrics_username)' 2 @{ metrics_username = ('7' + [string][char]0xFF11 + '23456') } 'w1gc=STOP charset(metrics_username)'
CaseV 'W-V-charset-bom' 'traces_url 앞 U+FEFF(Trim 이 지우지 않는 글자) → STOP charset(traces_url)' 5 @{ traces_url = ([string][char]0xFEFF + $VAL['traces_url']) } 'w1gc=STOP charset(traces_url)'
CaseV 'W-V-shape-metrics-http' 'metrics_url http:// → STOP shape(metrics_url)' 1 @{ metrics_url = $VAL['metrics_url'].Replace('https://', 'http://') } 'w1gc=STOP shape(metrics_url)'
CaseV 'W-V-shape-metrics-host' 'metrics_url 호스트가 grafana.net 밖(뒤에 도메인 덧붙임) → STOP shape(metrics_url)' 1 @{ metrics_url = $VAL['metrics_url'].Replace('.grafana.net/', '.grafana.net.mock-evil.example/') } 'w1gc=STOP shape(metrics_url)'
CaseV 'W-V-shape-metrics-path' 'metrics_url 경로 없음(호스트만) → STOP shape(metrics_url)' 1 @{ metrics_url = $VAL['metrics_url'].Replace('/api/prom/push', '') } 'w1gc=STOP shape(metrics_url)'
CaseV 'W-V-shape-logs-host' 'logs_url 호스트만(포털 꼴 — 경로를 붙이지 않음) → STOP shape(logs_url)' 3 @{ logs_url = $VAL['logs_url'].Replace('/loki/api/v1/push', '') } 'w1gc=STOP shape(logs_url)'
CaseV 'W-V-shape-traces-v1' 'traces_url 끝 /v1/traces(exporter 가 붙인다) → STOP shape(traces_url)' 5 @{ traces_url = ($VAL['traces_url'] + '/v1/traces') } 'w1gc=STOP shape(traces_url)'
CaseV 'W-V-shape-user-alpha' 'metrics_username 에 영문 → STOP shape(metrics_username)' 2 @{ metrics_username = '7a12345' } 'w1gc=STOP shape(metrics_username)'
CaseV 'W-V-shape-traces-user-alpha' 'traces_username 에 영문 → STOP shape(traces_username)' 6 @{ traces_username = '9a12345' } 'w1gc=STOP shape(traces_username)'
CaseV 'W-V-shape-traces-user-url' 'traces_url 을 traces_username 자리에 → STOP shape(traces_username)(꼴이 서로 다름보다 먼저)' 6 @{ traces_username = $VAL['traces_url'] } 'w1gc=STOP shape(traces_username)'
CaseV 'W-V-shape-traces-user-long' 'traces_username 17자리(16자리 초과) → STOP shape(traces_username)' 6 @{ traces_username = ('9' + (Dig 'tu17' 16)) } 'w1gc=STOP shape(traces_username)'
CaseV 'W-V-shape-token-prefix' 'token 접두 glc_ 아님 → STOP shape(token)' 7 @{ token = $VAL['token'].Substring(4) } 'w1gc=STOP shape(token)'
CaseV 'W-V-shape-token-short' 'token 이 짧다(glc_ + 20자) → STOP shape(token)' 7 @{ token = $VAL['token'].Substring(0, 24) } 'w1gc=STOP shape(token)'
CaseV 'W-V-cross-metrics-into-logs' 'metrics_url 을 logs_url 자리에 붙임 → STOP shape(logs_url)' 3 @{ logs_url = $VAL['metrics_url'] } 'w1gc=STOP shape(logs_url)'
CaseV 'W-V-cross-token-into-url' 'token 을 traces_url 자리에 붙임 → STOP shape(traces_url)' 5 @{ traces_url = $VAL['token'] } 'w1gc=STOP shape(traces_url)'
CaseV 'W-V-cross-url-into-user' 'logs_url 을 logs_username 자리에 → STOP shape(logs_username)' 4 @{ logs_username = $VAL['logs_url'] } 'w1gc=STOP shape(logs_username)'
CaseV 'W-V-dup-user' 'logs_username = metrics_username(같은 클립보드를 두 번) → STOP duplicate(metrics_username,logs_username)' 4 @{ logs_username = $VAL['metrics_username'] } 'w1gc=STOP duplicate(metrics_username,logs_username)'
CaseV 'W-V-dup-user3' 'traces_username = logs_username → STOP duplicate(logs_username,traces_username)' 6 @{ traces_username = $VAL['logs_username'] } 'w1gc=STOP duplicate(logs_username,traces_username)'

# ---------------------------------------------------------------- SC: 실행 차례(R → W → R — 같은 모의 kv 를 이어 쓴다) · ERR(예상 밖 예외)
function Run-Scenario { param([string]$Id, [string]$Desc, [object[]]$Steps)
  if (-not (Selected $Id)) { return }
  if ($List) { for ($i = 0; $i -lt $Steps.Count; $i++) { [void]$Listed.Add("$Id-$($i + 1)  [SC]  $Desc — 단계 $($i + 1) $($Steps[$i]['b'])") }; return }
  $scKv = @{}
  for ($i = 0; $i -lt $Steps.Count; $i++) {
    $st = $Steps[$i]
    $judge = SEq $st['b'] 'R'
    $post = $st['post']; if ($null -eq $post) { $post = { } }
    Invoke-Case -Id "$Id-$($i + 1)" -Desc "$Desc — 단계 $($i + 1) $($st['b'])" -Block $st['b'] -Group 'SC' -Setup $st['setup'] -Inputs @($st['in']) -End $st['end'] -Left ([int]$st['left']) -KvStart $scKv -Judge:$judge -ClipFirst -Post $post
    if ($null -ne $global:KvOut) { $scKv = $global:KvOut } } }
Run-Scenario 'SC-01' '정상 차례: R absent → W PASS → R present v1 → W 다시 = SKIP' @(
  @{ b = 'R'; in = @($ROOT); end = 'r1gc=absent' }
  @{ b = 'W'; in = $WIN; end = $W_PASS; post = $wGood }
  @{ b = 'R'; in = @($ROOT); end = $R_PRESENT1 }
  @{ b = 'W'; in = (WIn -Tail @($ROOT)); end = 'w1gc=SKIP present-same(version=1)'; post = { Check 'put 0(재실행은 쓰지 않는다)' ((Puts).Count -eq 0) } } )
Run-Scenario 'SC-02' '값 꼴 STOP 은 아무것도 쓰지 않는다: R absent → W STOP shape(logs_url) → R absent' @(
  @{ b = 'R'; in = @($ROOT); end = 'r1gc=absent' }
  @{ b = 'W'; in = (WIn -Over @{ logs_url = $VAL['logs_url'].Replace('/loki/api/v1/push', '') } -Upto 3); end = 'w1gc=STOP shape(logs_url)'; post = { Check 'Vault 호출 0' ((Ev-First 'vault:') -lt 0) } }
  @{ b = 'R'; in = @($ROOT); end = 'r1gc=absent' } )
Run-Scenario 'SC-03' '다른 값으로 다시 시드하려 하면 멈춘다: R absent → W PASS → W(token 다름) STOP present-different → R present v1' @(
  @{ b = 'R'; in = @($ROOT); end = 'r1gc=absent' }
  @{ b = 'W'; in = $WIN; end = $W_PASS }
  @{ b = 'W'; in = (WIn -Over @{ token = $VAL2['token'] } -Tail @($ROOT)); end = 'w1gc=STOP present-different'; post = { Check 'put 0 · kv 의 token = 첫 값 그대로' ((Puts).Count -eq 0 -and (SEq (Kv-Cur).data['token'] $VAL['token'])) } }
  @{ b = 'R'; in = @($ROOT); end = $R_PRESENT1 } )
# 런북 §4 T098 실패 표의 「값 대조 = W 를 새 창에서 다시」(R 은 값을 보지 않는다 — 리뷰 2026-12-16)
Run-Scenario 'SC-04' 'CAS 거부인데 v1 = 이 실행의 값: R absent → W STOP cas-rejected(own-values) → W 다시 = SKIP present-same(version=1) → R present v1' @(
  @{ b = 'R'; in = @($ROOT); end = 'r1gc=absent' }
  @{ b = 'W'; in = $WIN; end = 'w1gc=STOP cas-rejected(own-values)'; setup = { $C['F']['put'] = 'commitCas' } }
  @{ b = 'W'; in = (WIn -Tail @($ROOT)); end = 'w1gc=SKIP present-same(version=1)'; post = { Check 'put 0(값 대조만 — 쓰기 0)' ((Puts).Count -eq 0) } }
  @{ b = 'R'; in = @($ROOT); end = $R_PRESENT1 } )
Run-Scenario 'SC-05' 'CAS 거부 · 다른 기록자 값: R absent → W STOP cas-rejected → W 다시(같은 비밀번호 관리자 값) = STOP present-different(값 대조 — 쓰기 0) → R present v1(R 만으로는 구별되지 않는다)' @(
  @{ b = 'R'; in = @($ROOT); end = 'r1gc=absent' }
  @{ b = 'W'; in = $WIN; end = 'w1gc=STOP cas-rejected'; setup = { $C['F']['put'] = 'cas' } }
  @{ b = 'W'; in = (WIn -Tail @($ROOT)); end = 'w1gc=STOP present-different'; post = { Check 'put 0 · kv = 다른 기록자 값 그대로' ((Puts).Count -eq 0 -and (SEq (Kv-Cur).data['token'] $VALR['token'])) } }
  @{ b = 'R'; in = @($ROOT); end = $R_PRESENT1 } )
Run-Case -Id 'ERR-R' -Desc '예상 밖 예외(vault status 가 던진다) → finally 가 r1gc=STOP error(vault) 를 낸 뒤 예외가 블록 밖으로(catch 0)' -Block 'R' -Group 'ERR' -Setup { $C['F']['throw'] = 'status' } -Inputs @($ROOT) -End 'r1gc=STOP error(vault)' -Left 1 -NoSecure -Throws -Judge
Run-Case -Id 'ERR-W-status' -Desc '예상 밖 예외(값 일곱 뒤 vault status) → w1gc=STOP error(vault) · 예외 글자에 값 0' -Block 'W' -Group 'ERR' -Setup { $C['F']['throw'] = 'status' } -Inputs $WIN -End 'w1gc=STOP error(vault)' -Left 2 -Throws
Run-Case -Id 'ERR-W-put' -Desc '예상 밖 예외(put — 값이 JSON 에 든 뒤) → w1gc=STOP error(put) · 예외 글자 · $Error 에 값 0' -Block 'W' -Group 'ERR' -Setup { $C['F']['throw'] = 'put' } -Inputs $WIN -End 'w1gc=STOP error(put)' -Throws -Post { Check 'kv 쓰기 0' ($null -eq (Kv-Cur)) }

# ================================================================ 결과
if ($List) { $Listed | ForEach-Object { Write-Host $_ }; Write-Host ("사례 {0}개" -f $Listed.Count); exit 0 }
$HomeAfter = Home-Listing
$homeSame = SEq ($HomeBefore -join "`n") ($HomeAfter -join "`n")
$canary = Canary-Scan @($RunDir)
Write-Host "`n=== T098 블록 하네스 결과(실행 ID $RunId · 블록 디렉터리 $(if ($Dir) { '사본' } else { '원본' })) ==="
foreach ($r in $Results) { Write-Host ("{0} {1,-28} ({2,3}/{3,3}) {4}{5}" -f $(if ($r.pass) { 'PASS' } else { 'FAIL' }), $r.id, ($r.total - $r.failed), $r.total, $r.desc, $(if ($r.pass) { '' } else { "`n        ↳ " + $r.detail })) }
Write-Host "`n=== 묶음별 ==="
foreach ($gname in @($Results | ForEach-Object { $_.group } | Select-Object -Unique)) {
  $rs = @($Results | Where-Object { SEq $_.group $gname }); $ok = @($rs | Where-Object { $_.pass }).Count
  Write-Host ("{0,-4} 사례 {1,3} · 초록 {2,3} · 빨강 {3,3}" -f $gname, $rs.Count, $ok, ($rs.Count - $ok)) }
$pc = @($Results | Where-Object { $_.pass }).Count
$at = ($Results | Measure-Object -Property total -Sum).Sum; if ($null -eq $at) { $at = 0 }
$af = ($Results | Measure-Object -Property failed -Sum).Sum; if ($null -eq $af) { $af = 0 }
Write-Host "`nSELF-home(실제 프로필 .kube 맨 위 · .cloudflared 전부 — 이름 · 시각만): $(if ($homeSame) { '전후 같음' } else { '달라졌다 — 멈추고 보고' }) · 항목 $($HomeBefore.Count)"
Write-Host (Canary-Line $canary)
Write-Host ("사례 PASS {0} / {1} · 단언 PASS {2} / {3} · {4} s · 픽스처 {5}" -f $pc, $Results.Count, ($at - $af), $at, [Math]::Round($Clock.Elapsed.TotalSeconds, 1), $RunDir)
if ($pc -eq $Results.Count -and $Results.Count -gt 0 -and $homeSame -and $canary.ok) { exit 0 } else { exit 1 }
