param([string]$Work = '', [string]$Only = '', [string]$Show = '', [string]$Dir = '', [switch]$List, [switch]$Mutate, [string]$Child = '')
# ===== T099 운영자 블록 모의 하네스 — R(r1-gx-kv-judge.ps1) · W(w1-gx-kv-seed.ps1) — kv/platform/grafana-cloud/iac(token) · kv/platform/grafana-cloud/alerting(discord_webhook_url) =====
# 꼴 선례: ../t098-blocks/harness.ps1(사례마다 격리된 자식 pwsh · 자식 env 허용 목록 · 결과 파일에 env 값 0 · SELF-home · SELF-canary · 모의 함수 · 정적 관문 · 노출 바늘 ·
#   공통 사후 조건 · 변이 시험) — 그 꼴을 이 쌍에 옮기고 아래만 더했다.
#   ① 경로 둘(iac · alerting — 키 하나씩): 결함 손잡이는 경로별(F['<손잡이>@iac'] · F['<손잡이>@alerting'] — 없으면 F['<손잡이>']) · 경합 · 변조 값도 경로별
#   ② 정책 되읽기 모의: vault read -format=json sys/policies/acl/eso-platform → data.policy = infra/vault/policies.tf 의 eso-platform heredoc 을 <<-EOT 처럼 들여쓰기를 걷은 글자
#      (사례가 변형을 준다 — deny 없음 · 한 줄 없음 · 바뀜 · 덮는 줄 · 여러 줄 꼴 · 공백 변형 · 정책 없음 · 403 · 해석 불가 ·
#      리뷰 보정 2026-12-16: 한 줄 규칙 꼴 밖 — 블록 주석 · 이스케이프 · # 주석 · ${ 보간 · {{ 템플릿 · 줄 머리 · 꼬리 주석)
#   ②′ 보정 2026-12-17: 내장 default 정책 되읽기 모의(sys/policies/acl/default — 기본 글자 $POL_DEFAULT · DF 묶음) · vault 첫 해석 vault.cmd 모형(PV clicmd) ·
#      W 값 프롬프트 글자($PROMPT_HEAD · $PROMPT_NEED) · 정규식 글자 셋 고정 사례(W-V-tok-underscore · -hook-id-letter · -hook-host-dot) · 바늘 = 해시 앞 8–16자 · digest base64
#   ③ 차례: W = 가드 → 도달 · 신원 → root → deny 확인(eso-platform → default) → 경로별 판정 → 값 둘 → 대조 → seed → 경로마다 put · 되읽기. 사례마다 「deny 확인이 경로 판정 · 값 입력보다 먼저」 ·
#      「첫 값 입력 → seed 정지점(없으면 끝) 사이 Vault 호출 0」 · 「vault argv 의 kv · sys 경로 = 두 경로 · 정책 경로 둘만(옆 경로 kv/platform/grafana-cloud 0 · LIST 0)」 ·
#      「끝 줄 바로 위 = 창 종료 체크리스트 · 끝 줄 갈래에 맞는 『다음』」을 본다.
#   자식 env = 허용 목록으로 새로 만든다: 부모 값을 옮기는 시스템 이름(SystemRoot · windir · SystemDrive · ComSpec · PATHEXT · OS · NUMBER_OF_PROCESSORS · PROCESSOR_*) +
#   HOME · USERPROFILE · HOMEDRIVE · HOMEPATH · APPDATA · LOCALAPPDATA · TEMP · TMP · OneDrive* = 사례 픽스처(<Work>\run-<실행 ID>\<사례>\home) 아래 · PATH = 함정 디렉터리(.cmd) +
#   실물 vault · kubectl · tofu · oci · gh 디렉터리를 뺀 PATH · KUBECONFIG = 없는 경로 · PSModulePath = $PSHOME\Modules · POWERSHELL_TELEMETRY_OPTOUT=1 · POWERSHELL_UPDATECHECK=Off + 사례 env 만.
#   자식은 이 파일의 -Child 모드다: 모의 함수를 정의한 뒤 & <블록> *>&1 로 돌리고 화면 줄 · 사건 · 입력 기록(값 없음) · vault argv · 클립보드 쓰기 · $Error · 바뀐 전역 · env 이름(값 아님)을
#   ctl\result.json 에, 모의 kv 를 ctl\kv-out.json 에 남긴다. env 값은 파일로 내보내지 않는다 — 호출 시점 · 블록 뒤 env 는 자식이 부모가 준 바늘(case.json — 가짜 값 파생)로 자기 메모리에서 대조한다.
# 실물 Vault · 클러스터 · 네트워크 · 실물 클립보드 · 콘솔 입력 · 레지스트리 쓰기 0. 시작 · 끝에 실제 프로필의 .kube(맨 위 항목) · .cloudflared(전부) 목록 — 이름 · 수정 시각만 — 을 대조한다(SELF-home).
#   끝에 이 실행 디렉터리 아래 모든 파일에서 실행자 env 표지(HX_T099_CANARY) 값을 찾는다(SELF-canary). 이 하네스는 파일을 지우지 않는다(늘 스크래치를 -Work 로 준다).
# 사용: pwsh -NoProfile -File <저장소>\specs\003-platform-foundation\design\t099-blocks\harness.ps1 -Work <스크래치> [-Only '<사례 패턴,…>'] [-Show '<사례 패턴>'] [-Dir <블록 사본 디렉터리>] [-List]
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
  $global:HxPolicyPath = 'sys/policies/acl/eso-platform'
  $global:HxDefaultPath = 'sys/policies/acl/default'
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
  # 경로별 결함 손잡이: F['<손잡이>@<경로 끝 이름>'] 이 있으면 그 값, 없으면 F['<손잡이>']
  function global:HxLeaf { param([string]$p) $i = $p.LastIndexOf('/'); if ($i -ge 0) { $p.Substring($i + 1) } else { $p } }
  function global:HxFk { param([string]$knob, [string]$path) $k2 = $knob + '@' + (HxLeaf $path); if ($global:HxF.Contains($k2)) { return $global:HxF[$k2] }; $global:HxF[$knob] }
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
  # ---- 모의 vault(메모리 kv v2 — 경로 → 판 · 메타데이터 · soft delete · destroy · CAS · 정책 되읽기 · 결함 손잡이 HxF)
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
  function global:HxRace { param([string]$path) $src = $global:HxC['raceData'][(HxLeaf $path)]; $d = [ordered]@{}; foreach ($k in @($src.Keys)) { $d[[string]$k] = $src[$k] }; HxWriteKv $path $d; HxEv "race:$path" }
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
  # 정책 되읽기(vault read -format=json sys/policies/acl/<이름> — eso-platform · default 둘만 · 실물 sys/policies/acl/:name 응답의 data.name · data.policy 꼴)
  #   eso-platform = policyMode · policyText / default(보정 2026-12-17) = defaultMode · defaultText — 모드 = ok | absent | err | garbage | notString
  function global:HxPolicyRead { param($rest)
    $p = HxSplit $rest
    $path = [string]$p['path']
    HxEv "vault:policy-read:$path"
    if (HxSEq $global:HxF['throw'] 'policy') { throw '하네스 모의: 예상 밖 예외(vault read 정책 — ERR 사례)' }
    $isDef = HxSEq $path $global:HxDefaultPath
    if (-not (HxHasFlag $p['flags'] '-format=json') -or @($p['flags']).Count -ne 1 -or @($p['trailing']).Count -gt 0 -or -not ((HxSEq $path $global:HxPolicyPath) -or $isDef)) { HxBad "vault read 인자 꼴(-format=json $($global:HxPolicyPath) · $($global:HxDefaultPath) 만): $(@($rest) -join ' ')"; $global:LASTEXITCODE = 1; return }
    if (HxNeedAuth) { $global:LASTEXITCODE = 2; return }
    $mode = [string]$global:HxC['policyMode']; $pv = [string]$global:HxC['policyText']; $pname = 'eso-platform'
    if ($isDef) { $mode = [string]$global:HxC['defaultMode']; $pv = [string]$global:HxC['defaultText']; $pname = 'default' }
    if (HxSEq $mode 'err') { HxStderr @("Error reading ${path}: Error making API request.", '', "URL: GET $($global:HxAddr)/v1/$path", 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
    if (HxSEq $mode 'absent') { HxStderr @("No value found at $path"); $global:LASTEXITCODE = 2; return }
    if (HxSEq $mode 'garbage') { $global:LASTEXITCODE = 0; return 'not-json-at-all {' }
    # 문자열 아닌 꼴 = JSON 객체(한 원소 배열은 PowerShell 출력이 펼쳐 문자열이 되므로 쓰지 않는다)
    if (HxSEq $mode 'notString') { $pv = [ordered]@{ rules = 'mock-policy-not-a-string' } }
    $global:LASTEXITCODE = 0
    HxJson ([ordered]@{ request_id = 'mock-req'; lease_id = ''; lease_duration = 0; renewable = $false; data = [ordered]@{ name = $pname; policy = $pv }; warnings = $null }) }
  function global:HxMetaGet { param($rest)
    $p = HxSplit $rest
    $path = [string]$p['path']
    HxEv "vault:meta-get:$path"
    $global:HxMeta[$path] = (HxMetaCount $path) + 1
    if (HxSEq $global:HxF['throw'] 'meta') { throw '하네스 모의: 예상 밖 예외(vault kv metadata get — ERR 사례)' }
    if (-not (HxHasFlag $p['flags'] '-format=json') -or @($p['flags']).Count -ne 1 -or @($p['trailing']).Count -gt 0) { HxBad "kv metadata get 인자 꼴: $(@($rest) -join ' ')"; $global:LASTEXITCODE = 1; return }
    if (HxNeedAuth) { $global:LASTEXITCODE = 2; return }
    $r = HxKvRest $path
    $after = HxFk 'metaErrAfter' $path
    if ((HxFk 'metaErr' $path) -or ($null -ne $after -and (HxMetaCount $path) -gt [int]$after)) { HxStderr @("Error reading kv/metadata/${r}: Error making API request.", '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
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
    # 「put 뒤」는 경로마다 센다(그 경로에 put 이 한 번이라도 있었으면 되읽기 · 재판정 갈래)
    $afterPut = @($global:HxPuts | Where-Object { HxSEq $_['path'] $path }).Count -gt 0
    $tamper = [string](HxFk 'tamper' $path)
    if (-not $afterPut -and (HxFk 'getErr' $path)) { HxStderr @("Error reading kv/data/${r}: Error making API request.", '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
    if ($afterPut -and (HxSEq $tamper 'rbfail')) { HxStderr @("Error reading kv/data/${r}: Error making API request.", '', 'Code: 500. Errors:', '', '* internal error'); $global:LASTEXITCODE = 2; return }
    if ($afterPut -and (HxSEq $tamper 'rbnodata')) { $global:LASTEXITCODE = 0; return (HxJson ([ordered]@{ request_id = 'mock-req'; data = [ordered]@{ data = $null; metadata = $null }; warnings = $null })) }
    if (-not $global:HxKv.ContainsKey($path)) { HxStderr @("No value found at kv/data/$r"); $global:LASTEXITCODE = 2; return }
    $e = $global:HxKv[$path]
    $cur = [int]$e['current']
    $v = $e['versions'][[string]$cur]
    if ($null -eq $v -or [bool]$v['destroyed'] -or -not [string]::IsNullOrEmpty([string]$v['deletion_time'])) { HxStderr @("No value found at kv/data/$r"); $global:LASTEXITCODE = 2; return }
    $verOut = $cur
    if ($afterPut -and (HxSEq $tamper 'rbver')) { $verOut = $cur + 1 }
    $data = $v['data']
    if (-not $afterPut -and (HxSEq ([string](HxFk 'getShape' $path)) 'array')) { $data = @('mock-not-an-object') }
    $global:LASTEXITCODE = 0
    HxJson ([ordered]@{ request_id = 'mock-req'; lease_id = ''; lease_duration = 0; renewable = $false
        data = [ordered]@{ data = $data; metadata = [ordered]@{ created_time = '2026-12-16T00:00:00Z'; custom_metadata = $null; deletion_time = ''; destroyed = $false; version = $verOut } }; warnings = $null }) }
  function global:HxKvList { param($rest)
    $p = HxSplit $rest
    HxEv "vault:kv-list:$([string]$p['path'])"
    HxBad "kv list(이 쌍은 LIST 하지 않는다 — 경로마다 metadata get): $([string]$p['path'])"
    $global:LASTEXITCODE = 1 }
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
    $mode = [string](HxFk 'put' $path)
    $tamper = [string](HxFk 'tamper' $path)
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
    if (HxSEq $tamper 'extraKey') { $data['note'] = 'mock-extra-key' }
    if (HxSEq $tamper 'value') { $k0 = [string](@($data.Keys)[0]); $data[$k0] = [string]$global:HxC['tamperVals'][(HxLeaf $path)] }
    HxWriteKv $path $data
    if (HxSEq $mode 'lost') { HxStderr $lost; $global:LASTEXITCODE = 2; return }
    # 첫 요청이 이 실행의 값으로 v1 을 기록한 뒤 CAS 거부가 돌아온다(CLI 가 다시 보낸 요청이 걸린 꼴 — VAULT_MAX_RETRIES 와 무관하게 강제)
    if (HxSEq $mode 'commitCas') { HxStderr $casMsg; $global:LASTEXITCODE = 2; return }
    # 실물 CLI 모형: 첫 요청 기록 뒤 응답 유실 — VAULT_MAX_RETRIES=0 이면 다시 보내지 않아 그 오류가 그대로 · 아니면(기본 2) 다시 보낸 요청이 CAS 에 걸린다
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
    if (HxSEq (HxAt $a 0) 'read') { return (HxPolicyRead @($a | Select-Object -Skip 1)) }
    if (HxSEq (HxAt $a 0) 'kv') {
      if ((HxSEq (HxAt $a 1) 'metadata') -and (HxSEq (HxAt $a 2) 'get')) { return (HxMetaGet @($a | Select-Object -Skip 3)) }
      if (HxSEq (HxAt $a 1) 'get') { return (HxKvGet @($a | Select-Object -Skip 2)) }
      if (HxSEq (HxAt $a 1) 'list') { return (HxKvList @($a | Select-Object -Skip 2)) }
      if ($isPut) { return (HxKvPut @($a | Select-Object -Skip 2) $stdin) } }
    HxEv "vault:other:$line"
    HxBad "허용 목록 밖 vault 호출: $line"
    $global:LASTEXITCODE = 1 }
  # ---- 모의 cmdlet(입력 · 클립보드 · 레지스트리 · 모듈 · 명령 해석 · 파일 확인) — T098 하네스와 같다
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
      # 보정 2026-12-17: PATH 앞쪽의 vault.cmd — 첫 해석이 Application 이지만 vault.exe 가 아니다(실물 Get-Command 는 PATHEXT 로 .cmd · .bat 도 Application 으로 푼다)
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
$WorkRoot = if ([string]::IsNullOrEmpty($Work)) { Join-Path ([IO.Path]::GetTempPath()) 't099-blocks-harness' } else { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Work) }
$RunId = [guid]::NewGuid().ToString('N').Substring(0, 12)
$RunDir = Join-Path $WorkRoot "run-$RunId"
$TrapDir = Join-Path $RunDir 'trap'
foreach ($d in @($WorkRoot, $RunDir, $TrapDir)) { [void][IO.Directory]::CreateDirectory($d) }
$PwshPath = [Environment]::ProcessPath
$T080Dir = [IO.Path]::GetFullPath((Join-Path $here '..\t080-blocks'))
$T098Dir = [IO.Path]::GetFullPath((Join-Path $here '..\t098-blocks'))
$RepoRoot = [IO.Path]::GetFullPath((Join-Path $here '..\..\..\..'))
$PoliciesTf = Join-Path $RepoRoot 'infra\vault\policies.tf'
# 실행자 env 누출 표지(SELF-canary): 이 하네스 프로세스 env 에만 무작위 값을 둔다(변이 모드의 중첩 하네스는 같은 값을 물려받는다).
#   자식 env 는 허용 목록이라 이 이름을 물려받지 않아야 하고, 끝에 <Work> 의 이 실행 디렉터리 아래 모든 파일에서 그 값(UTF-8 · UTF-16LE 바이트)이 0 이어야 한다 — 값은 출력하지 않는다.
$CanaryName = 'HX_T099_CANARY'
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

# ---------------------------------------------------------------- 계약(블록과 독립으로 하네스가 들고 있는 기대값 — data-model §8 · infra/vault/policies.tf · 컨트롤러 결정)
$BLOCKS = [ordered]@{ R = 'r1-gx-kv-judge.ps1'; W = 'w1-gx-kv-seed.ps1' }
$PATHS = [ordered]@{ iac = 'kv/platform/grafana-cloud/iac'; alerting = 'kv/platform/grafana-cloud/alerting' }
$KEYOF = [ordered]@{ iac = 'token'; alerting = 'discord_webhook_url' }
$VKEYS = @('token', 'discord_webhook_url')
$KI = $PATHS['iac']
$KA = $PATHS['alerting']
$SIBLING = 'kv/platform/grafana-cloud'
$CLUSTER = 'vault-cluster-d3b29227'
$POLICY_PATH = 'sys/policies/acl/eso-platform'
# 내장 default 정책(보정 2026-12-17 — README §7 열린 질문 해소): ESO 토큰에도 붙는다(roles.tf token_no_default_policy 없음) — 블록이 eso-platform 다음에 같은 꼴로 되읽는다
$DEFAULT_PATH = 'sys/policies/acl/default'
# deny 확인의 줄 꼴(리뷰 보정 2026-12-16 — 정규화 뒤 줄 전체 · 대소문자 구분 · 블록 $denyState 와 독립으로 들고 있는 기대 · README §1 과 같은 글자):
#   Get-EsoPlatformAcl(tests/scripts/grafana-config.tests.ps1 403줄)의 한 줄 규칙 문법 + 경로 글자 허용 목록(영숫자 · _ · . · / · - 와 끝 * 하나).
#   꼴 밖 = 주석(# · // · /* */) · 역슬래시(HCL 이스케이프 — grafana-cloud 글자를 숨긴다) · $ { }(HCL1 ${…} 보간은 따옴표 · 줄바꿈을 삼켜 뒤 줄을 경로 글자로 만들고 ·
#   {{…}} 는 요청 때 펼쳐지는 정책 템플릿) · + 세그먼트 · 가운데 * · ** · 공백. 꼴 안의 줄만 HCL1 이 줄마다 규칙 하나로 읽는다.
$RULE_FORM = '\Apath "[A-Za-z0-9_./-]+\*?" \{ capabilities = \["[a-z]+"(?:, "[a-z]+")*\] \}\z'
# W 값 프롬프트(보정 2026-12-17 — 그 칸에 무엇을 붙이는지 프롬프트가 말한다): 머리 = 키 이름 + 무엇 · 조각 = 와야 하는 것 · 아닌 것 · 경로(README §2 「값 프롬프트」와 같은 글자)
$PROMPT_HEAD = [ordered]@{ token = 'token — Grafana 스택 서비스 계정 토큰'; discord_webhook_url = 'discord_webhook_url — Discord 채널 webhook URL' }
$PROMPT_NEED = [ordered]@{
  token = @('역할 Admin', 'glsa_ 로 시작', 'Viewer 계정 joshuatech-grafana-viewer 의 토큰이 아니다', 'Vault root 토큰이 아니다', ('→ ' + $PATHS['iac'] + '('))
  discord_webhook_url = @('https://discord.com/api/webhooks/ 로 시작', ('→ ' + $PATHS['alerting'] + '(')) }
$R_ABSENT = 'r1gx=iac=absent alerting=absent'
$R_PRESENT11 = 'r1gx=iac=present(keys=token, version=1) alerting=present(keys=discord_webhook_url, version=1)'
$W_PASS = 'w1gx=PASS iac=seeded(v1) alerting=seeded(v1) readback=match'
$W_SKIP11 = 'w1gx=SKIP iac=present-same(version=1) alerting=present-same(version=1)'
# 끝 줄 문법(README §3 — 정본은 README · 블록 · 런북이 같은 글자): 정상 꼴 · 두 경로 꼴(iac=<칸> alerting=<칸>) · 판정 셋 한 낱말 꼴(WAIT · FAIL · STOP <분류 — 공백 없음>)
$TOK_R = '(absent|present\(keys=(token|discord_webhook_url), version=[0-9]+\)|dead\(version=[0-9]+\)|present-unexpected|read-error\((metadata|kv-get)\))'
$TOK_W = '(absent|present\(keys=(token|discord_webhook_url), version=[0-9]+\)|present-same\(version=[0-9]+\)|present-different|present-unexpected|dead\(version=[0-9]+\)|read-error\((metadata|kv-get)\)|seeded\(v1(, response-lost)?\)|put-rejected\(not-written\)|cas-rejected(\(own-values\))?|unconfirmed|race|readback-unread|readback\((keys|hash|version)\))'
$GRAMMAR = @{
  R = '\Ar1gx=(iac=(absent|present\(keys=token, version=[0-9]+\)) alerting=(absent|present\(keys=discord_webhook_url, version=[0-9]+\))|STOP iac=' + $TOK_R + ' alerting=' + $TOK_R + '|(WAIT|FAIL|STOP) \S+)\z'
  W = '\Aw1gx=(PASS iac=(seeded\(v1(, response-lost)?\)|present-same\(version=[0-9]+\)) alerting=(seeded\(v1(, response-lost)?\)|present-same\(version=[0-9]+\)) readback=match|SKIP iac=present-same\(version=[0-9]+\) alerting=present-same\(version=[0-9]+\)|(STOP|FAIL) iac=' + $TOK_W + ' alerting=' + $TOK_W + '|(WAIT|FAIL|STOP) \S+)\z' }
# 두 경로 칸의 STOP 분류(이 가운데 하나라도 있으면 판정 낱말 = STOP) · FAIL 분류(put-rejected(not-written)만)
$STOP_TOK = @('present-unexpected', 'present-different', 'read-error(metadata)', 'read-error(kv-get)', 'cas-rejected', 'cas-rejected(own-values)', 'unconfirmed', 'race', 'readback-unread', 'readback(keys)', 'readback(hash)', 'readback(version)')
function Is-StopTok { param([string]$t) $t.StartsWith('dead(', [StringComparison]::Ordinal) -or ($STOP_TOK -ccontains $t) }
# 문법 + 판정 낱말과 칸의 짝: R 두 경로 STOP ⇔ STOP 칸 ≥ 1 · R 정상 = STOP 칸 0 / W PASS = seeded ≥ 1 · 나머지 present-same · SKIP = 둘 다 present-same · FAIL = put-rejected ≥ 1 · STOP 칸 0 ·
#   그 밖 칸은 absent · seeded · present-same 만 / W 두 경로 STOP = STOP 칸 ≥ 1 / 칸의 keys= 는 그 경로의 키(iac = token · alerting = discord_webhook_url)
function Grammar-Ok { param([string]$Block, [string]$line)
  if ($line -cnotmatch $GRAMMAR[$Block]) { return $false }
  $m = [regex]::Match($line, '\A(?:r1gx|w1gx)=(?:(?<v>PASS|SKIP|STOP|FAIL) )?iac=(?<a>.+) alerting=(?<b>.+?)(?<rb> readback=match)?\z')
  if (-not $m.Success) { return $true }
  $a = $m.Groups['a'].Value; $b = $m.Groups['b'].Value; $v = $m.Groups['v'].Value; $rb = $m.Groups['rb'].Success
  if ($a.StartsWith('present(keys=', [StringComparison]::Ordinal) -and -not $a.StartsWith('present(keys=token,', [StringComparison]::Ordinal)) { return $false }
  if ($b.StartsWith('present(keys=', [StringComparison]::Ordinal) -and -not $b.StartsWith('present(keys=discord_webhook_url,', [StringComparison]::Ordinal)) { return $false }
  $nStop = @(@($a, $b) | Where-Object { Is-StopTok $_ }).Count
  if (SEq $Block 'R') { if ($v.Length -eq 0) { return ($nStop -eq 0 -and -not $rb) }; return ((SEq $v 'STOP') -and $nStop -ge 1 -and -not $rb) }
  $isSeed = { param($t) $t.StartsWith('seeded(', [StringComparison]::Ordinal) }
  $isSame = { param($t) $t.StartsWith('present-same(', [StringComparison]::Ordinal) }
  if (SEq $v 'PASS') { return ($rb -and (@(@($a, $b) | Where-Object { -not ((& $isSeed $_) -or (& $isSame $_)) }).Count -eq 0) -and (@(@($a, $b) | Where-Object { & $isSeed $_ }).Count -ge 1)) }
  if (SEq $v 'SKIP') { return ((-not $rb) -and (& $isSame $a) -and (& $isSame $b)) }
  if (SEq $v 'FAIL') { return ((-not $rb) -and $nStop -eq 0 -and (@(@($a, $b) | Where-Object { SEq $_ 'put-rejected(not-written)' }).Count -ge 1) -and (@(@($a, $b) | Where-Object { -not ((SEq $_ 'put-rejected(not-written)') -or (SEq $_ 'absent') -or (& $isSeed $_) -or (& $isSame $_)) }).Count -eq 0)) }
  if (SEq $v 'STOP') { return ((-not $rb) -and $nStop -ge 1) }
  $false }
# 끝 줄 바로 위 「창 종료 체크리스트」의 다음 안내(finally 가 끝 줄 갈래로 가른다 — README §4)
function Guide-Want { param([string]$Block, [string]$e)
  if (SEq $Block 'R') { if ($e.StartsWith('r1gx=iac=', [StringComparison]::Ordinal)) { return '다음 = 끝 줄에 따라' }; return '다음 = 바로 위 STOP · WAIT 안내와 런북 §4 T099 실패 표' }
  if ($e.StartsWith('w1gx=PASS ', [StringComparison]::Ordinal) -or $e.StartsWith('w1gx=SKIP ', [StringComparison]::Ordinal)) { return '다음 = 블록 R 을 새 창 D 에서' }
  '다음 = 바로 위 STOP · FAIL · WAIT 안내와 런북 §4 T099 실패 표' }
$ML_POL = 'HKLM:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging'
$ML_WIN = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging'

# ---------------------------------------------------------------- eso-platform 정책 글자(정본 = infra/vault/policies.tf heredoc — 블록의 $denyLines 상수와 모의 정책 글자가 여기서 나온다)
#   줄 정규화 = 앞뒤 공백 제거 · 공백 · TAB 연속을 한 칸으로 · 빈 줄 제거(정규화는 tests/scripts/grafana-config.tests.ps1 Get-EsoPlatformAcl 과 같다)
#   heredoc 본문은 원문 그대로 뽑는다(리뷰 보정 2026-12-16): tofu 가 Vault 로 보내는 글자다 — heredoc 안의 # · // 줄도 정책 글자로 가고 블록은 그 줄을 꼴 밖으로 멈춘다.
#   Get-EsoPlatformAcl 은 policies.tf 원문의 전체 행 주석을 먼저 지운다(그 시험의 목적은 규칙 해석) — 여기서 지우면 라이브 STOP 을 하네스가 못 본다(ST-static 「정책 글자 꼴」)
function Norm-Line { param([string]$s) $s.Trim() -creplace '[ \t]+', ' ' }
function Get-PolicyHeredoc {
  if (-not [IO.File]::Exists($PoliciesTf)) { return $null }
  $t = [IO.File]::ReadAllText($PoliciesTf, $Utf8) -replace "`r`n", "`n"
  $ms = [regex]::Matches($t, '(?ms)^[ \t]*"eso-platform"[ \t]*=[ \t]*<<-EOT[ \t]*\n(.*?)\n[ \t]*EOT[ \t]*$')
  if ($ms.Count -ne 1) { return $null }
  , [string[]]@($ms[0].Groups[1].Value -split "`n" | Where-Object { $_.Trim().Length -gt 0 }) }
$PolRaw = Get-PolicyHeredoc
if ($null -eq $PolRaw -or $PolRaw.Count -lt 2) { throw "하네스 결함: $PoliciesTf 에서 eso-platform heredoc(<<-EOT)을 찾지 못했다" }
# <<-EOT = 공통 들여쓰기를 걷는다(OpenTofu 들여쓴 heredoc) — 실물 Vault 가 돌려줄 글자의 기본 가정(README §7 라이브 확인 항목)
$minInd = [int](@($PolRaw | ForEach-Object { $_.Length - $_.TrimStart(' ').Length }) | Measure-Object -Minimum).Minimum
$POL_LINES = [string[]]@($PolRaw | ForEach-Object { $_.Substring($minInd) })
$POL_OK = ($POL_LINES -join "`n") + "`n"
$DENY = [string[]]@($POL_LINES | ForEach-Object { Norm-Line $_ } | Where-Object { $_.Contains('grafana-cloud') })
if ($DENY.Count -ne 2 -or -not $DENY[0].Contains('"kv/data/platform/grafana-cloud/*"') -or -not $DENY[1].Contains('"kv/metadata/platform/grafana-cloud/*"') -or -not $DENY[0].EndsWith('{ capabilities = ["deny"] }', [StringComparison]::Ordinal) -or -not $DENY[1].EndsWith('{ capabilities = ["deny"] }', [StringComparison]::Ordinal)) {
  throw '하네스 결함: policies.tf eso-platform 의 grafana-cloud 줄이 data · metadata deny 두 줄(이 차례)이 아니다' }
$IDX_DATA = [Array]::IndexOf([string[]]@($POL_LINES | ForEach-Object { Norm-Line $_ }), $DENY[0])
$IDX_META = [Array]::IndexOf([string[]]@($POL_LINES | ForEach-Object { Norm-Line $_ }), $DENY[1])
function Pol { param([string[]]$Lines, [string]$Eol = "`n") (($Lines -join $Eol) + $Eol) }
function PolSkip { param([int[]]$Skip) , [string[]]@(for ($i = 0; $i -lt $POL_LINES.Count; $i++) { if ($Skip -notcontains $i) { $POL_LINES[$i] } }) }
function PolSet { param([int]$At, [string[]]$With) , [string[]]@(for ($i = 0; $i -lt $POL_LINES.Count; $i++) { if ($i -eq $At) { $With } else { $POL_LINES[$i] } }) }
# deny 두 줄(IDX_DATA · IDX_META — 붙어 있다고 가정하지 않는다)의 앞 · 뒤에 줄을 끼운다(그 사이 줄도 감싸진다)
function PolAround { param([string[]]$Before, [string[]]$After)
  $lo = [Math]::Min($IDX_DATA, $IDX_META); $hi = [Math]::Max($IDX_DATA, $IDX_META)
  , [string[]]@(for ($i = 0; $i -lt $POL_LINES.Count; $i++) { if ($i -eq $lo) { $Before }; $POL_LINES[$i]; if ($i -eq $hi) { $After } }) }
# 꼴 밖 변형(리뷰 보정 2026-12-16): HCL1 정책 파서에서 deny 가 효력을 잃거나 덮이는데도 「deny 두 줄 각 한 번 · grafana-cloud 가 든 그 밖 줄 0」은 통과하던 꼴 + 앵커
$BS = [string][char]92
$DN_FORM = [ordered]@{
  blockcomment = (Pol (PolAround @('/*') @('*/')))
  escape = (Pol (@($POL_LINES) + @('path "kv/data/platform/grafana' + $BS + 'u002dcloud/iac" { capabilities = ["read"] }')))
  'hash-lead' = (Pol (@('# eso-platform (managed by OpenTofu)') + @($POL_LINES)))
  'hash-tail' = (Pol (PolSet $IDX_DATA @($POL_LINES[$IDX_DATA] + ' # T099')))
  interp = (Pol (PolAround @('path "kv/zz${" { capabilities = ["deny"] }') @('path "}" { capabilities = ["read"] }')))
  template = (Pol (@($POL_LINES) + @('path "kv/data/platform/{{identity.entity.metadata.zone}}/iac" { capabilities = ["read"] }')))
  'inline-head' = (Pol (PolAround @('/* path "kv/zz/a" { capabilities = ["read"] }') @('*/ path "kv/zz/b" { capabilities = ["read"] }')))
  'inline-tail' = (Pol (PolAround @('path "kv/zz/a" { capabilities = ["read"] } /*') @('path "kv/zz/b" { capabilities = ["read"] } */'))) }
# 하네스 자기 확인: 변형마다 꼴 밖 줄이 기대 수만큼(꼴 정규식 $RULE_FORM 으로 — 블록과 독립) · escape 는 실제 역슬래시 + u002d(Edit 도구가 역슬래시-u 를 글자로 바꾸는 함정)
$DN_FORM_BAD = [ordered]@{ blockcomment = 2; escape = 1; 'hash-lead' = 1; 'hash-tail' = 1; interp = 2; template = 1; 'inline-head' = 2; 'inline-tail' = 2 }
foreach ($fk in $DN_FORM.Keys) {
  $nb = @(([string]$DN_FORM[$fk]) -split "`n" | ForEach-Object { Norm-Line $_ } | Where-Object { $_.Length -gt 0 -and $_ -cnotmatch $RULE_FORM }).Count
  if ($nb -ne [int]$DN_FORM_BAD[$fk]) { throw "하네스 결함: 꼴 밖 변형 $fk 의 꼴 밖 줄 $nb(기대 $($DN_FORM_BAD[$fk]))" } }
if (-not ([string]$DN_FORM['escape']).Contains('grafana' + [char]92 + 'u002dcloud/iac') -or ([string]$DN_FORM['escape']).Contains('grafana-cloud/iac')) { throw '하네스 결함: escape 변형이 역슬래시-u002d 글자가 아니다' }
$DN_TEXT = [ordered]@{
  ok = $POL_OK
  none = (Pol (PolSkip @($IDX_DATA, $IDX_META)))
  'data-only' = (Pol (PolSkip @($IDX_META)))
  'meta-only' = (Pol (PolSkip @($IDX_DATA)))
  'cap-read' = (Pol (PolSet $IDX_DATA @($POL_LINES[$IDX_DATA].Replace('["deny"]', '["read"]'))))
  'path-noslash' = (Pol (PolSet $IDX_DATA @($POL_LINES[$IDX_DATA].Replace('grafana-cloud/*', 'grafana-cloud*'))))
  'override-exact' = (Pol (@($POL_LINES) + @('path "kv/data/platform/grafana-cloud/iac" { capabilities = ["read"] }')))
  'override-glob' = (Pol (@($POL_LINES) + @('path "kv/metadata/platform/grafana-cloud/a*" { capabilities = ["read"] }')))
  dup = (Pol (@($POL_LINES) + @($POL_LINES[$IDX_DATA])))
  multiline = (Pol (PolSet $IDX_DATA @('path "kv/data/platform/grafana-cloud/*" {', '  capabilities = ["deny"]', '}')))
  json = ('{"path":{' + ((@($POL_LINES | ForEach-Object { $mm = [regex]::Match((Norm-Line $_), '^path "([^"]+)" \{ capabilities = \["([a-z]+)"\] \}$'); '"' + $mm.Groups[1].Value + '":{"capabilities":["' + $mm.Groups[2].Value + '"]}' })) -join ',') + '}}')
  ws = ("`r`n  `r`n" + ((@($POL_LINES | ForEach-Object { '   ' + $_.Replace(' ', "`t  ") + " `t" })) -join "`r`n") + "`r`n`r`n")
  order = (Pol ([string[]]@($POL_LINES[($POL_LINES.Count - 1)..0]))) }
foreach ($fk in $DN_FORM.Keys) { $DN_TEXT[$fk] = $DN_FORM[$fk] }

# ---------------------------------------------------------------- 내장 default 정책 글자(보정 2026-12-17 — 모의 기본값 · DF 묶음의 바탕)
#   Vault 소스 vault/policy_store.go 의 defaultPolicy 상수를 기억으로 옮긴 꼴이다(이 빌드에서 소스 · 실물을 다시 읽지 않았다 — 실물 글자는 README §7 라이브 확인 항목).
#   들어 있는 것: # 주석 · 여러 줄 HCL 규칙 · identity/entity/id/{{identity.entity.id}} · identity/entity/name/{{identity.entity.name}} 템플릿 · cubbyhole/* · sys/… · identity/oidc/provider/+/authorize.
#   블록은 이 글자를 통과시켜야 한다(grafana-cloud 0 · 역슬래시 0 · kv 로 시작하는 경로의 {{ 0).
$POL_DEFAULT = @'

# Allow tokens to look up their own properties
path "auth/token/lookup-self" {
    capabilities = ["read"]
}

# Allow tokens to renew themselves
path "auth/token/renew-self" {
    capabilities = ["update"]
}

# Allow tokens to revoke themselves
path "auth/token/revoke-self" {
    capabilities = ["update"]
}

# Allow a token to look up its own capabilities on a path
path "sys/capabilities-self" {
    capabilities = ["update"]
}

# Allow a token to look up its own entity by id or name
path "identity/entity/id/{{identity.entity.id}}" {
  capabilities = ["read"]
}
path "identity/entity/name/{{identity.entity.name}}" {
  capabilities = ["read"]
}


# Allow a token to look up its resultant ACL from all policies. This is useful
# for UIs. It is an internal path because the format may change at any time
# based on how the internal ACL features and capabilities change.
path "sys/internal/ui/resultant-acl" {
    capabilities = ["read"]
}

# Allow a token to renew a lease via lease_id in the request body; old path for
# old clients, new path for newer
path "sys/renew" {
    capabilities = ["update"]
}
path "sys/leases/renew" {
    capabilities = ["update"]
}

# Allow looking up lease properties. This requires knowing the lease ID ahead
# of time and does not divulge any sensitive information.
path "sys/leases/lookup" {
    capabilities = ["update"]
}

# Allow a token to manage its own cubbyhole
path "cubbyhole/*" {
    capabilities = ["create", "read", "update", "delete", "list"]
}

# Allow a token to wrap arbitrary values in a response-wrapping token
path "sys/wrapping/wrap" {
    capabilities = ["update"]
}

# Allow a token to look up the creation time and TTL of a given
# response-wrapping token
path "sys/wrapping/lookup" {
    capabilities = ["update"]
}

# Allow a token to unwrap a response-wrapping token. This is a convenience to
# avoid client token swapping since this is also part of the response wrapping
# policy.
path "sys/wrapping/unwrap" {
    capabilities = ["update"]
}

# Allow general purpose tools
path "sys/tools/hash" {
    capabilities = ["update"]
}
path "sys/tools/hash/*" {
    capabilities = ["update"]
}

# Allow checking the status of a Control Group request if the user has the
# accessor
path "sys/control-group/request" {
    capabilities = ["update"]
}

# Allow a token to make requests to the Authorization Endpoint for OIDC providers.
path "identity/oidc/provider/+/authorize" {
    capabilities = ["read", "update"]
}
'@
# 하네스 자기 확인: 기본 글자에 템플릿 · 주석 · cubbyhole · sys 줄이 있고(통과해야 할 꼴이 실제로 들어 있다) grafana-cloud · 역슬래시 · "kv 는 없다
if (-not ($POL_DEFAULT.Contains('identity/entity/id/{{identity.entity.id}}') -and $POL_DEFAULT.Contains('# Allow') -and $POL_DEFAULT.Contains('path "cubbyhole/*"') -and $POL_DEFAULT.Contains('path "sys/')) -or
  $POL_DEFAULT.IndexOf('grafana-cloud', [StringComparison]::OrdinalIgnoreCase) -ge 0 -or $POL_DEFAULT.Contains([string][char]92) -or $POL_DEFAULT.Contains('"kv')) { throw '하네스 결함: 기본 default 정책 글자가 기대한 꼴이 아니다' }
# 기본 글자 끝에 규칙 줄을 더한다(DF 변형)
function Def-Add { param([string[]]$Lines) $POL_DEFAULT.TrimEnd("`n") + "`n" + ($Lines -join "`n") + "`n" }

# ---------------------------------------------------------------- 가짜 값(실행 중 생성 — 파일에 토큰 꼴 리터럴 0 · 꼴은 README §2 기본 꼴 · 실물 꼴은 라이브 확인 항목)
function Dig { param([string]$seed, [int]$len) $h = [Security.Cryptography.SHA512]::HashData($Utf8.GetBytes("T099-MOCK-$seed")); (-join @($h | ForEach-Object { [string]($_ % 10) })).Substring(0, $len) }
function B64m { param([string]$seed, [int]$len) $acc = ''; $i = 0; while ($acc.Length -lt $len) { $acc += [Convert]::ToBase64String([Security.Cryptography.SHA512]::HashData($Utf8.GetBytes("T099-MOCK-$seed-$i"))).TrimEnd('='); $i++ }; $acc.Substring(0, $len) }
function Alnum { param([string]$seed, [int]$len) (B64m $seed ($len * 2)).Replace('+', '').Replace('/', '').Substring(0, $len) }
function Hexl { param([string]$seed, [int]$len) ([Convert]::ToHexString([Security.Cryptography.SHA512]::HashData($Utf8.GetBytes("T099-MOCK-$seed")))).ToLowerInvariant().Substring(0, $len) }
function B64u { param([string]$seed, [int]$len) (B64m $seed $len).Replace('+', '-').Replace('/', '_') }
$SA_PREFIX = 'gl' + 'sa_'
$HOOK_PREFIX = 'https://discord' + '.com/api/webhooks/'
function New-Vals { param([string]$s)
  [ordered]@{
    token = $SA_PREFIX + 'MOCK' + (Alnum "$s-sa" 28) + '_' + (Hexl "$s-ck" 8)
    discord_webhook_url = $HOOK_PREFIX + '1' + (Dig "$s-id" 18) + '/MOCK' + (B64u "$s-wt" 64) } }
$VAL = New-Vals 'main'
$VAL2 = New-Vals 'other'
$VALR = New-Vals 'race'
$VALT = New-Vals 'tamper'
$VALX = New-Vals 'cross'
$ROOT = 'hvs.MOCK-ROOT-T099-' + ('q' * 16)
$WRONG = 'hvs.MOCK-WRONG-T099-' + ('w' * 16)
$GLC = 'gl' + 'c_MOCK' + (B64m 'glc' 140) + '='
$RE = [ordered]@{
  token = '\Aglsa_[A-Za-z0-9]{32}_[0-9a-f]{8}\z'
  discord_webhook_url = '\Ahttps://discord\.com/api/webhooks/[0-9]{17,20}/[A-Za-z0-9_-]{60,80}\z' }
foreach ($set in @($VAL, $VAL2, $VALR, $VALT, $VALX)) { foreach ($k in $VKEYS) { if ([string]$set[$k] -cnotmatch $RE[$k]) { throw "하네스 결함: 가짜 값 $k 가 꼴이 아니다" } } }
if ((SEq $VAL['token'] $VAL2['token']) -or (SEq $VAL['discord_webhook_url'] $VAL2['discord_webhook_url'])) { throw '하네스 결함: 가짜 값 두 벌이 같다' }
function WVals { param([hashtable]$Over = @{}) $o = [ordered]@{}; foreach ($k in $VKEYS) { if ($Over.ContainsKey($k)) { $o[$k] = [string]$Over[$k] } else { $o[$k] = [string]$VAL[$k] } }; $o }
# W 입력 차례: root 토큰 → 값(token → discord_webhook_url — -Upto 개) → 꼬리(기본 'seed')
function WIn { param([hashtable]$Over = @{}, [int]$Upto = 2, [string[]]$Tail = @('seed'), [string]$Root = $ROOT) $vs = WVals $Over; , [string[]]@(@($Root) + @($VKEYS | Select-Object -First $Upto | ForEach-Object { $vs[$_] }) + @($Tail)) }
$WIN = WIn
function KvD { param([string]$k, $v) $h = [ordered]@{}; $h[$k] = $v; $h }
function DI { param($v = $VAL['token']) KvD 'token' $v }
function DA { param($v = $VAL['discord_webhook_url']) KvD 'discord_webhook_url' $v }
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
    policyMode = 'ok'; policyText = $POL_OK; defaultMode = 'ok'; defaultText = $POL_DEFAULT
    kv = @{}; raceData = @{ iac = (DI $VALR['token']); alerting = (DA $VALR['discord_webhook_url']) }; tamperVals = @{ iac = [string]$VALT['token']; alerting = [string]$VALT['discord_webhook_url'] }; extraSecrets = @()
    allow = @{ put = (SEq $Block 'W') }
    statusSeq = @(); F = @{ status = 'ok'; throw = ''; metaErr = $false; metaErrAfter = $null; metaGarbage = $false; getErr = $false; getShape = ''; put = 'ok'; tamper = ''; clipFail = $false } } }
function Seed-Kv { param([hashtable]$Cfg, [string]$Path, $Data, [int]$Current = 1, [string]$Deletion = '', [bool]$Destroyed = $false)
  $vers = @{}
  if ($Current -gt 0) { $vers[[string]$Current] = @{ data = $Data; deletion_time = $Deletion; destroyed = $Destroyed } }
  $Cfg['kv'][$Path] = @{ current = $Current; versions = $vers } }
# 노출 바늘: 사례가 심은 값 전부(입력 · kv 의 모든 판 · 경합 값 · 변조 값 · root · 틀린 토큰 · 사례가 더한 값) — 전체 · base64 · SHA-256 hex(대 · 소문자 · 전체 · 앞 8–16자) ·
#   SHA-256 digest base64 · webhook URL 은 id · 토큰 부분과 토큰의 8자 조각(호스트 discord.com 은 공개 상수라 바늘이 아니다) · 그 밖 토큰 꼴 값은 8자 조각
function Add-Needles { param($set, [string]$s)
  if ($s.Length -lt 6) { return }
  [void]$set.Add($s)
  [void]$set.Add([Convert]::ToBase64String($Utf8.GetBytes($s)))
  $wh = [regex]::Match($s, '/api/(?:v[0-9]+/)?webhooks/([0-9]+)/([^/?#]+)')
  if ($wh.Success) {
    foreach ($part in @($wh.Groups[1].Value, $wh.Groups[2].Value)) { if ($part.Length -ge 6) { [void]$set.Add($part) } }
    $t = $wh.Groups[2].Value; for ($i = 0; $i -le $t.Length - 8; $i++) { [void]$set.Add($t.Substring($i, 8)) } }
  elseif (-not $s.Contains('://') -and $s.Length -gt 8 -and $s -cnotmatch '\A[0-9]+\z') { for ($i = 0; $i -le $s.Length - 8; $i++) { [void]$set.Add($s.Substring($i, 8)) } }
  # SHA-256: hex 전체 · 앞 8–16자(대 · 소문자) · digest base64 — 보정 2026-12-17: 앞 16자만 보던 때 「해시 앞 8자」 출력이 바늘 밖이었다(변이 mW-print-hash8)
  $dg = [Security.Cryptography.SHA256]::HashData($Utf8.GetBytes($s))
  $hx = [Convert]::ToHexString($dg)
  foreach ($h in @($hx, $hx.ToLowerInvariant())) { [void]$set.Add($h); for ($n = 8; $n -le 16; $n++) { [void]$set.Add($h.Substring(0, $n)) } }
  [void]$set.Add([Convert]::ToBase64String($dg)) }
function Build-Needles { param([hashtable]$Cfg, [string[]]$Words)
  $vals = [System.Collections.Generic.List[string]]::new()
  foreach ($x in @($Cfg['inputs'])) { $s = [string]$x; if ($s.Trim().Length -ge 6 -and -not ($Words -ccontains $s)) { $vals.Add($s); $vals.Add($s.Trim()) } }
  foreach ($x in @($ROOT, $WRONG, $GLC)) { $vals.Add($x) }
  foreach ($x in @($Cfg['extraSecrets'])) { $vals.Add([string]$x) }
  foreach ($x in @($Cfg['tamperVals'].Values)) { $vals.Add([string]$x) }
  foreach ($rd in @($Cfg['raceData'].Values)) { foreach ($x in @($rd.Values)) { $vals.Add([string]$x) } }
  foreach ($path in @($Cfg['kv'].Keys)) { foreach ($ver in @($Cfg['kv'][$path]['versions'].Values)) { $d = $ver['data']; if ($d -is [System.Collections.IDictionary]) { foreach ($k in @($d.Keys)) { $s = [string]$d[$k]; if ($s.Length -ge 6) { $vals.Add($s) } } } } }
  $set = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
  foreach ($s in $vals) { Add-Needles $set $s }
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
function PutsAt { param([string]$Path) , @(@($global:R['puts']) | Where-Object { SEq $_['path'] $Path }) }
function Kv-Cur { param([string]$Path) if ($null -eq $global:KvOut -or -not $global:KvOut.Contains($Path)) { return $null }; $e = $global:KvOut[$Path]; $v = $e['versions'][[string]$e['current']]; [pscustomobject]@{ cur = [int]$e['current']; data = $(if ($null -ne $v) { $v['data'] } else { $null }) } }
# 그 경로의 put 이 정확히 1회 · -cas=0 · stdin(-) · 보낸 키 = 그 하나
function PutOk { param([string]$Path, [string]$Key) $pu = PutsAt $Path; ($pu.Count -eq 1 -and $pu[0]['cas'] -eq 0 -and [bool]$pu[0]['stdin'] -and [int]$pu[0]['trailing'] -eq 1 -and (SEq (@($pu[0]['keys']) -join ',') $Key)) }
# 그 경로의 현재 판 = $Ver · 키 하나($Key) · 값 = $Val
function KvIs { param([string]$Path, [string]$Key, [string]$Val, [int]$Ver = 1) $kc = Kv-Cur $Path; ($null -ne $kc -and $kc.cur -eq $Ver -and $null -ne $kc.data -and @($kc.data.Keys).Count -eq 1 -and (SEq $kc.data[$Key] $Val)) }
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
# 런타임 사례 1개 — 공통 사후 조건(격리 · 노출 0 · 위반 0 · 함정 0 · 순서 · 끝 줄 문법 · 다음 안내 …)은 모든 사례에서 돈다
function Invoke-Case {
  param([string]$Id, [string]$Desc, [string]$Block, [string]$Group, [scriptblock]$Setup = $null, [string[]]$Inputs = @(), [hashtable]$Env = @{}, [string[]]$BlockArgs = @(),
    [string]$End = '', [string]$EndLike = '', [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [int]$Left = 0, [string[]]$Words = @('seed'),
    [switch]$Judge, [switch]$NoVault, [switch]$NoSecure, [switch]$NoValues, [switch]$ClipFirst, [switch]$Throws, $KvStart = $null)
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
  Check '끝 줄 문법(정상 꼴 · 두 경로 꼴 · 판정 셋 — 판정 낱말과 칸이 맞는다 · README §3)' (Grammar-Ok $Block $endLine) "실제 '$endLine'"
  $nz = @($text -split "`n" | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_.Length -gt 0 })
  $guide = if ($nz.Count -ge 2) { [string]$nz[$nz.Count - 2] } else { '' }
  $gWant = Guide-Want $Block $endLine
  Check "끝 줄 바로 위 = 창 종료 체크리스트 · 「$gWant」(finally 가 끝 줄 갈래로 가른다)" ($guide.StartsWith('창 종료 체크리스트', [StringComparison]::Ordinal) -and $guide.Contains($gWant)) (Short $guide 120)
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
  $iVal = -1; foreach ($pfx in 'vault:', 'read:secure', 'cmd:resolve:vault') { $j = Ev-First $pfx; if ($j -ge 0 -and ($iVal -lt 0 -or $j -lt $iVal)) { $iVal = $j } }
  if ($iVal -ge 0) {
    $iPol = Ev-First 'reg:policy:'; $iMod = Ev-First 'mod:get'; $iCore = Ev-First 'mod:core'; $iCs = Ev-First 'cfg:test:system'; $iCu = Ev-First 'cfg:test:user'
    Check '모듈 로깅 4키 · 실효 확인(모듈 · Core 스냅인 · 설정 파일 둘)이 값이 오가는 첫 동작보다 먼저' ($iPol -ge 0 -and $iPol -lt $iVal -and $iMod -ge 0 -and $iMod -lt $iVal -and $iCore -ge 0 -and $iCore -lt $iVal -and $iCs -ge 0 -and $iCs -lt $iVal -and $iCu -ge 0 -and $iCu -lt $iVal) "정책 $iPol · mod $iMod · core $iCore · cfg $iCs/$iCu · 첫 값 동작 $iVal" }
  $badClip = @(); for ($i = 0; $i -lt $e.Count; $i++) { if ((SEq $e[$i] 'read:secure') -and -not ((($i + 1) -lt $e.Count) -and $e[$i + 1].StartsWith('clip:set:null', [StringComparison]::Ordinal))) { $badClip += $i } }
  Check '보안 입력 바로 다음 동작 = 클립보드 비움(붙여 넣을 때마다)' ($badClip.Count -eq 0) "어긋난 사건 위치 $($badClip -join ',')"
  if ($ClipFirst) { $iReg = Ev-First 'reg:clip:'; $iV = Ev-First 'vault:'; $iS = Ev-First 'read:secure'
    Check '클립보드 점검이 첫 보안 입력 · Vault 호출보다 먼저' ($iReg -ge 0 -and ($iV -lt 0 -or $iReg -lt $iV) -and ($iS -lt 0 -or $iReg -lt $iS)) "reg $iReg · vault $iV · secure $iS" }
  # ---- T099 차례: deny 확인(정책 되읽기)이 경로 판정 · 값 입력보다 먼저 · 첫 값 입력 → seed 정지점(없으면 끝) 사이 Vault 0 · vault 경로 = 두 경로 · 정책 경로만
  $iPolR = Ev-First ('vault:policy-read:' + $POLICY_PATH)
  $iDefR = Ev-First ('vault:policy-read:' + $DEFAULT_PATH)
  $iMeta = Ev-First 'vault:meta-get:'
  $iVal1 = Ev-Nth 'read:secure' 2
  # 보정 2026-12-17(내장 default 정책): default 되읽기 = eso-platform 되읽기 뒤 · 경로 판정 · 값 입력보다 먼저 · 정책마다 되읽기 1번까지(재시도 0)
  Check '정책 되읽기는 정책마다 1번까지(eso-platform · default — 재시도 0)' ((Ev-Count ('vault:policy-read:' + $POLICY_PATH)) -le 1 -and (Ev-Count ('vault:policy-read:' + $DEFAULT_PATH)) -le 1) "eso-platform $(Ev-Count ('vault:policy-read:' + $POLICY_PATH)) · default $(Ev-Count ('vault:policy-read:' + $DEFAULT_PATH))"
  if ($iDefR -ge 0) { Check 'default 정책 되읽기는 eso-platform 되읽기 뒤(eso-platform deny 확인이 먼저)' ($iPolR -ge 0 -and $iPolR -lt $iDefR) "eso-platform $iPolR · default $iDefR" }
  if ($iMeta -ge 0) { Check 'deny 확인(정책 되읽기 eso-platform → default)이 첫 경로 판정(kv metadata get)보다 먼저' ($iPolR -ge 0 -and $iPolR -lt $iMeta -and $iDefR -ge 0 -and $iDefR -lt $iMeta) "eso-platform $iPolR · default $iDefR · metadata $iMeta" }
  if ($iVal1 -ge 0) {
    Check 'deny 확인(eso-platform · default) · 경로 판정이 첫 값 입력보다 먼저(Admin 토큰은 ESO 가 읽을 수 있는 동안 묻지 않는다)' ($iPolR -ge 0 -and $iPolR -lt $iVal1 -and $iDefR -ge 0 -and $iDefR -lt $iVal1 -and $iMeta -ge 0 -and $iMeta -lt $iVal1) "eso-platform $iPolR · default $iDefR · metadata $iMeta · 첫 값 입력 $iVal1"
    $iSeed = Ev-First 'read:plain'
    $stopAt = if ($iSeed -ge 0) { $iSeed } else { $e.Count }
    $mid = @(); for ($i = $iVal1 + 1; $i -lt $stopAt; $i++) { if ($e[$i].StartsWith('vault:', [StringComparison]::Ordinal)) { $mid += $e[$i] } }
    Check '첫 값 입력 → seed 정지점(없으면 끝) 사이 Vault 호출 0(입력과 꼴 · 대조 판정 사이 Vault 0)' ($mid.Count -eq 0) (Short ($mid -join ', ') 120) }
  $okPaths = @(@($PATHS.Values) + @($POLICY_PATH, $DEFAULT_PATH) | ForEach-Object { [string]$_ })
  $badArgv = @(@($global:R['argv']) | ForEach-Object { @(([string]$_) -split ' ') } | Where-Object { ($_.StartsWith('kv/', [StringComparison]::Ordinal) -or $_.StartsWith('sys/', [StringComparison]::Ordinal)) -and -not ($okPaths -ccontains $_) })
  Check 'vault 경로 = 두 경로 · 정책 경로 둘(eso-platform · default)만(옆 경로 kv/platform/grafana-cloud 0)' ($badArgv.Count -eq 0) (Short ($badArgv -join ', ') 120)
  # ---- 위생: 위반 0 · 함정 0 · 성공 스트림 0 · 클립보드 쓰기 · 입력 가림 · env 정리
  Check '위반 0(허용 목록 밖 호출 · 인자 꼴 · 쓰기 금지 · LIST · 레지스트리 · 파일 쓰기 · 비지 않은 클립보드 …)' (@($global:R['viol']).Count -eq 0) $(if (@($global:R['viol']).Count) { Short ([string]@($global:R['viol'])[0]) } else { '' })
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
  if ($NoSecure) { Check '보안 입력 0(root 토큰 · 값 정지점까지 가지 않았다)' ((Ev-First 'read:secure') -lt 0) }
  if ($NoValues) {
    $valPr = @(@($global:R['prompts']) | Where-Object { ([string]$_).StartsWith('token ', [StringComparison]::Ordinal) -or ([string]$_).StartsWith('discord_webhook_url ', [StringComparison]::Ordinal) })
    Check '값 입력 0(값 프롬프트 0 · 보안 입력 = root 토큰까지 ≤ 1)' ($valPr.Count -eq 0 -and (Ev-Count 'read:secure') -le 1) "값 프롬프트 $($valPr.Count) · 보안 입력 $(Ev-Count 'read:secure')" }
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
    [switch]$Judge, [switch]$NoVault, [switch]$NoSecure, [switch]$NoValues, [switch]$ClipFirst, [switch]$Throws)
  if (-not (Selected $Id)) { return }
  if (-not $Group) { $Group = $Block }
  if ($List) { [void]$Listed.Add("$Id  [$Group]  $Desc"); return }
  Invoke-Case -Id $Id -Desc $Desc -Block $Block -Group $Group -Setup $Setup -Inputs $Inputs -Env $Env -BlockArgs $BlockArgs -End $End -EndLike $EndLike -Want $Want -NotWant $NotWant -Post $Post -Left $Left -Words $Words `
    -Judge:$Judge -NoVault:$NoVault -NoSecure:$NoSecure -NoValues:$NoValues -ClipFirst:$ClipFirst -Throws:$Throws }

# ---------------------------------------------------------------- 정적 관문 · 구조(블록을 실행하지 않는다 — 블록마다 런타임 사례보다 먼저 · 관문이 FAIL 이면 그 블록의 런타임 사례를 돌리지 않는다)
$CmdBase = @('Read-Host', 'Write-Host', 'Write-Warning', 'Set-Clipboard', 'Get-ItemProperty', 'Get-ItemPropertyValue', 'Test-Path', 'Get-ChildItem', 'Remove-Item', 'Remove-Variable', 'Get-Command',
  'ConvertFrom-Json', 'ConvertFrom-SecureString', 'Where-Object', 'ForEach-Object', 'Set-StrictMode', 'Set-PSDebug', 'Import-Module', 'Get-Module', 'Get-Content', 'Split-Path', 'Join-Path', 'Start-Sleep', 'vault')
$TypeStatic = @('string', 'System.String', 'StringComparison', 'System.StringComparison', 'Convert', 'System.Convert', 'System.Security.Cryptography.SHA256', 'System.Text.Encoding', 'object', 'System.Object',
  'Array', 'System.Array', 'StringComparer', 'System.StringComparer')
$TypeBanned = '(?i)\bIO\.|Diagnostics|\bNet\.|Environment|Reflection|InteropServices|Windows\.Forms|Console|Microsoft\.Win32|Registry|Runspace|ScriptBlock|Threading|Process|WebClient|Http'
$VBase = @('version', 'status -format=json', 'token lookup -format=json', 'kv metadata get', 'kv get -format=json', 'read -format=json $policyPath', 'read -format=json $defaultPath')
$FinHead = @('if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN', 'if ($addrOwned) { Remove-Item Env:VAULT_ADDR')
$StaticCfg = @{
  R = @{ Cmds = $CmdBase; Reads = 1; Owners = @('readSecret'); VSigs = $VBase; EnvSet = @('VAULT_ADDR', 'VAULT_TOKEN'); FinHead = $FinHead }
  W = @{ Cmds = @($CmdBase + 'ConvertTo-Json'); Reads = 2; Owners = @('readSecret', 'stopWord'); VSigs = @($VBase + 'kv put -cas=0'); EnvSet = @('VAULT_ADDR', 'VAULT_TOKEN', 'VAULT_MAX_RETRIES')
    FinHead = @($FinHead + 'if ($retryOwned) { Remove-Item Env:VAULT_MAX_RETRIES') } }
# 바이트 사본(AST 로 뽑은 스크립트블록 글자의 sha256 대조 — 한 곳만 바뀌어도 빨강): T080 R · W 의 작은 도구 · 보안 입력 · 정지점 · 클립보드 점검 · kv 상태 판정 + T098 W 의 $readData
$CopyMap = [ordered]@{
  R = [ordered]@{ T080R = @('eq', 'has', 'prop', 'parseJson', 'clean', 'firstErr', 'tilde', 'readSecret', 'clipCheck', 'state', 'readKeys', 'sameSet') }
  W = [ordered]@{ T080R = @('eq', 'has', 'prop', 'parseJson', 'clean', 'firstErr', 'tilde', 'readSecret', 'clipCheck', 'state', 'sameSet'); T080W = @('sha', 'stopWord'); T098W = @('readData') } }
$CopySrc = @{ T080R = (Join-Path $T080Dir 'r1-kv-judge.ps1'); T080W = (Join-Path $T080Dir 'w1-kv-seed.ps1'); T098W = (Join-Path $T098Dir 'w1-gc-kv-seed.ps1') }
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
  $px = if (SEq $Block 'R') { 'r1gx=' } else { 'w1gx=' }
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
      $fst = @($tries[0].Finally.Statements)
      $fs = @($fst | ForEach-Object { $_.Extent.Text })
      $fh = @($cfg['FinHead']); $fhOk = $fs.Count -ge $fh.Count
      for ($i = 0; $i -lt $fh.Count -and $fhOk; $i++) { $fhOk = $fs[$i].StartsWith([string]$fh[$i], [StringComparison]::Ordinal) }
      Check "finally 첫 $($fh.Count) 문장 = 블록이 만든 VAULT_TOKEN · VAULT_ADDR$(if ($fh.Count -gt 2) { ' · VAULT_MAX_RETRIES' }) 제거" $fhOk
      $lastW = $fst[-1]
      Check 'finally 마지막 문장 = 끝 줄 출력(Write-Host $end)' ($null -ne $lastW -and (SEq $lastW.Extent.Text 'Write-Host $end'))
      # 끝 세 문장: 오류 끝 줄 채우기 → 끝 줄 갈래로 가른 창 종료 체크리스트(다음 안내 — PASS · SKIP(W) · 정상(R) / 그 밖) → 끝 줄
      $okTail = $false
      if ($fst.Count -ge 3) {
        $g = $fst[$fst.Count - 2]; $f0 = $fst[$fst.Count - 3]
        $okTail = (SEq $f0.Extent.Text ('if (-not $end) { $end = "' + $px + 'STOP error($stage)" }')) -and $g -is [System.Management.Automation.Language.IfStatementAst] -and $g.Clauses.Count -eq 1 -and $null -ne $g.ElseClause -and
          $g.Clauses[0].Item1.Extent.Text.StartsWith('$end.StartsWith(''' + $px, [StringComparison]::Ordinal) -and @($g.Clauses[0].Item2.Statements).Count -eq 1 -and @($g.ElseClause.Statements).Count -eq 1 -and
          $g.Clauses[0].Item2.Statements[0].Extent.Text.StartsWith("Write-Host '창 종료 체크리스트", [StringComparison]::Ordinal) -and $g.ElseClause.Statements[0].Extent.Text.StartsWith("Write-Host '창 종료 체크리스트", [StringComparison]::Ordinal) }
      Check 'finally 끝 세 문장 = 오류 끝 줄 채우기 → 끝 줄 갈래로 가른 창 종료 체크리스트(다음 안내) → Write-Host $end' $okTail } }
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
  $badVault = @(); $nPut = 0; $nPol = 0; $nDef = 0
  foreach ($c in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and (SEq ([string]$n.GetCommandName()) 'vault') }, $true)) {
    $el = @($c.CommandElements | Select-Object -Skip 1 | ForEach-Object { if ($_ -is [System.Management.Automation.Language.StringConstantExpressionAst]) { $_.Value } else { $_.Extent.Text } })
    $sig = ($el | Select-Object -First 3) -join ' '
    if (-not @(@($cfg['VSigs']) | Where-Object { $sig.StartsWith($_, [StringComparison]::Ordinal) }).Count) { $badVault += "L$($c.Extent.StartLineNumber) vault $sig" }
    # 정책 되읽기 둘(보정 2026-12-17): read "-format=json" $policyPath(eso-platform — $denyState) · read "-format=json" $defaultPath(내장 default — $defaultState) — 각 정확히 1곳 · 인자 셋
    if ($sig.StartsWith('read ', [StringComparison]::Ordinal)) {
      if ($el.Count -ne 3) { $badVault += "L$($c.Extent.StartLineNumber) vault read 꼴(read `"-format=json`" `$policyPath · `$defaultPath 만)" }
      elseif (SEq $sig 'read -format=json $policyPath') { $nPol++ } elseif (SEq $sig 'read -format=json $defaultPath') { $nDef++ } }
    if ($sig.StartsWith('kv put', [StringComparison]::Ordinal)) {
      $nPut++
      $pl = $c.Parent
      # 요소(vault 뒤): kv · put · "-cas=0" · $p · - (2>&1 은 요소가 아니라 리다이렉트) · 파이프라인 앞 = $json
      $okPut = ($el.Count -eq 5 -and (SEq $el[2] '-cas=0') -and (SEq $el[3] '$p') -and (SEq $el[4] '-') -and $pl -is [System.Management.Automation.Language.PipelineAst] -and $pl.PipelineElements.Count -eq 2 -and (SEq $pl.PipelineElements[0].Extent.Text '$json'))
      if (-not $okPut) { $badVault += "L$($c.Extent.StartLineNumber) kv put 꼴(`$json | vault kv put `"-cas=0`" `$p - 만)" } } }
  if (SEq $Block 'W') { if ($nPut -ne 1) { $badVault += "kv put $nPut 곳(정확히 1곳)" } } elseif ($nPut -ne 0) { $badVault += "판정 블록에 kv put $nPut 곳" }
  if ($nPol -ne 1) { $badVault += "정책 되읽기 vault read $nPol 곳(정확히 1곳 — `$denyState 안)" }
  if ($nDef -ne 1) { $badVault += "default 정책 되읽기 vault read $nDef 곳(정확히 1곳 — `$defaultState 안)" }
  Check "vault 호출 꼴(허용 접두: $(@($cfg['VSigs']) -join ' / ')) · 정책 되읽기 eso-platform 1곳 · default 1곳 · W 는 `$json | vault kv put `"-cas=0`" `$p - 1곳 · R 은 쓰기 0 · LIST 0" ($badVault.Count -eq 0) ($badVault -join '; ')
  Check '모듈 로깅 4키 가드 문장(PowerShellCore · UseWindowsPowerShellPolicySetting · Windows\PowerShell · EnableModuleLogging)' ($text.Contains('PowerShellCore\ModuleLogging') -and $text.Contains('UseWindowsPowerShellPolicySetting') -and $text.Contains('Windows\PowerShell\ModuleLogging') -and $text.Contains("'EnableModuleLogging') -eq 1"))
  $kcRef = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.VariableExpressionAst] -and (IEq ([string]$n.VariablePath.UserPath) 'env:KUBECONFIG') }, $true)).Count
  Check 'MOCK 0 · 비밀처럼 보이는 상수 0 · hvs. · glc_ · glsa_ 뒤 영숫자 0 · discord.com/api/webhooks/<숫자> 0 · Start-Transcript 0 · $env:KUBECONFIG 0' (-not $text.Contains('MOCK') -and (Bad-Secrets $text).Count -eq 0 -and -not ($text -cmatch 'hvs\.[A-Za-z0-9]|glc_[A-Za-z0-9]|glsa_[A-Za-z0-9]|discord(app)?\.com/api/(v[0-9]+/)?webhooks/[0-9]') -and -not $text.Contains('Start-Transcript') -and $kcRef -eq 0) "$((Bad-Secrets $text) -join ', ') · KUBECONFIG 참조 $kcRef"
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
  # 계약 상수: 정확히 한 곳씩 — $denyLines = infra/vault/policies.tf eso-platform heredoc 의 grafana-cloud 줄 둘(정규화 뒤 글자 그대로 · 이 차례 — 정책이 바뀌면 여기가 먼저 빨개진다)
  $consts = @("`$vaultAddr = 'http://127.0.0.1:18200'", "`$clusterName = '$CLUSTER'", "`$policyPath = '$POLICY_PATH'", "`$defaultPath = '$DEFAULT_PATH'",
    ('$paths = [ordered]@{ iac = ''' + $PATHS['iac'] + '''; alerting = ''' + $PATHS['alerting'] + ''' }'),
    ('$keyOf = [ordered]@{ iac = ''' + $KEYOF['iac'] + '''; alerting = ''' + $KEYOF['alerting'] + ''' }'),
    ('$denyLines = @(' + ((@($DENY) | ForEach-Object { "'" + $_ + "'" }) -join ', ') + ')'))
  $cMiss = @($consts | Where-Object { $cs = $_; @($lines | Where-Object { SEq $_.Trim() $cs }).Count -ne 1 })
  Check '계약 상수 한 곳씩: $vaultAddr · $clusterName · $policyPath · $defaultPath · $paths(두 경로 · 이 차례) · $keyOf · $denyLines(= infra/vault/policies.tf eso-platform 의 grafana-cloud deny 두 줄)' ($cMiss.Count -eq 0) ($cMiss -join ' ; ')
  # 바이트 사본 대조 · 모듈 로깅 문장 뭉치 · $denyState 는 R · W 같은 글자
  $cdiff = @()
  foreach ($src in @($CopyMap[$Block].Keys)) {
    $a6 = Parse-File $CopySrc[$src]
    if ($null -eq $a6) { $cdiff += "$src 파일 없음"; continue }
    foreach ($hn in @($CopyMap[$Block][$src])) { $h1 = Sb-Sha (Get-SbText $ast $hn); $h0 = Sb-Sha (Get-SbText $a6 $hn); if (-not $h1 -or -not $h0 -or -not (SEq $h1 $h0)) { $cdiff += "`$$hn($src $(if ($h0) { $h0.Substring(0, 8) } else { '없음' }) · $Block $(if ($h1) { $h1.Substring(0, 8) } else { '없음' }))" } } }
  $mlMine = Ml-Chunk $text $px
  $t080R = Join-Path $T080Dir 'r1-kv-judge.ps1'
  $mlRef = $null; if ([IO.File]::Exists($t080R)) { $mlRef = Ml-Chunk ([IO.File]::ReadAllText($t080R, $Utf8)) 'r1=' }
  if ($null -eq $mlMine -or $null -eq $mlRef -or -not (SEq $mlMine $mlRef)) { $cdiff += '모듈 로깅 가드 · 실효 확인 문장 뭉치(T080 R 과 끝 줄 접두만 다름)' }
  $cnames = @($CopyMap[$Block].Keys | ForEach-Object { "$_ " + (@($CopyMap[$Block][$_] | ForEach-Object { '$' + $_ }) -join ' · ') }) -join ' / '
  Check "바이트 사본(AST 추출 글자 sha256 — $cnames · 모듈 로깅 문장 뭉치)" ($cdiff.Count -eq 0) ($cdiff -join '; ')
  $dzMine = Get-SbText $ast 'denyState'
  $dzOther = $null
  $otherAst = Parse-File (Join-Path $BlockDir $BLOCKS[$(if (SEq $Block 'R') { 'W' } else { 'R' })])
  if ($null -ne $otherAst) { $dzOther = Get-SbText $otherAst 'denyState' }
  Check '$denyState(정책 되읽기 · 줄 정규화 · deny 두 줄 판정) 1곳 · R 과 W 가 같은 글자(sha256)' ($null -ne $dzMine -and $null -ne $dzOther -and (SEq (Sb-Sha $dzMine) (Sb-Sha $dzOther))) "이 블록 $(if ($dzMine) { (Sb-Sha $dzMine).Substring(0, 8) } else { '없음' }) · 다른 블록 $(if ($dzOther) { (Sb-Sha $dzOther).Substring(0, 8) } else { '없음' })"
  # 보정 2026-12-17: $defaultState(내장 default 정책 되읽기 · grafana-cloud(대소문자 무시) · 역슬래시 · kv 경로 {{ 판정) 1곳 · R = W
  $dfMine = Get-SbText $ast 'defaultState'
  $dfOther = $null; if ($null -ne $otherAst) { $dfOther = Get-SbText $otherAst 'defaultState' }
  Check '$defaultState(내장 default 정책 되읽기 · grafana-cloud · 역슬래시 · kv 경로 {{ 판정) 1곳 · R 과 W 가 같은 글자(sha256)' ($null -ne $dfMine -and $null -ne $dfOther -and (SEq (Sb-Sha $dfMine) (Sb-Sha $dfOther))) "이 블록 $(if ($dfMine) { (Sb-Sha $dfMine).Substring(0, 8) } else { '없음' }) · 다른 블록 $(if ($dfOther) { (Sb-Sha $dfOther).Substring(0, 8) } else { '없음' })"
  # 줄 꼴(리뷰 보정 2026-12-16): $denyState 의 꼴 정규식 = 하네스 계약 $RULE_FORM(-cnotmatch · 글자 그대로 — 뜻이 같은 글자 바꿈도 여기서 잡는다) ·
  #   정책 글자(policies.tf eso-platform heredoc 원문 — tofu 가 보내는 글자 · 주석 줄 포함)의 모든 줄이 그 꼴(아니면 라이브 deny 확인이 deny-missing 으로 멈춘다)
  Check '$denyState 줄 꼴 정규식 = 하네스 계약 $RULE_FORM(-cnotmatch · 글자 그대로 — README §1)' ($null -ne $dzMine -and $dzMine.Contains("-cnotmatch '" + $RULE_FORM + "'"))
  $pfBad = @($POL_LINES | ForEach-Object { Norm-Line $_ } | Where-Object { $_ -cnotmatch $RULE_FORM }).Count
  Check '정책 글자(policies.tf eso-platform heredoc 원문 — 주석 줄도 tofu 가 그대로 보낸다) 모든 줄 = 한 줄 규칙 꼴(라이브 deny 확인이 통과할 꼴)' ($pfBad -eq 0 -and $POL_LINES.Count -ge 2) "꼴 밖 줄 ${pfBad}개 · 줄 $($POL_LINES.Count)개"
  if (SEq $Block 'W') {
    # 입력 꼴 표: $shape 의 키 = token · discord_webhook_url(입력 차례) · 값 = 하네스 계약표 $RE(작은따옴표 상수 글자 Ordinal — README §2 꼴 표와 같은 글자)
    $sh = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and (SEq (Var-Name $n.Left) 'shape') }, $true))
    $shOk = $false; $shKeys = ''; $hx = @()
    if ($sh.Count -eq 1) { $hx = @($sh[0].Right.FindAll({ param($n) $n -is [System.Management.Automation.Language.HashtableAst] }, $true)); if ($hx.Count -eq 1) { $shKeys = (@($hx[0].KeyValuePairs | ForEach-Object { $_.Item1.Extent.Text }) -join ','); $shOk = (SEq $shKeys ($VKEYS -join ',')) -and $sh[0].Right.Extent.Text.StartsWith('[ordered]@{', [StringComparison]::Ordinal) } }
    Check 'W 입력 꼴 표 $shape = [ordered] · 키 = token · discord_webhook_url(입력 차례) · 1곳' $shOk $shKeys
    $shBad = @()
    if ($hx.Count -eq 1) { foreach ($kvp in $hx[0].KeyValuePairs) { $kn = [string]$kvp.Item1.Extent.Text; if (-not $RE.Contains($kn) -or -not (SEq $kvp.Item2.Extent.Text ("'" + [string]$RE[$kn] + "'"))) { $shBad += $kn } } } else { $shBad += '(표 없음)' }
    Check 'W 입력 꼴 표 $shape 의 정규식 둘 = 하네스 계약표 $RE(Ordinal — README §2 꼴 표와 같은 글자)' ($shBad.Count -eq 0 -and $hx.Count -eq 1 -and @($hx[0].KeyValuePairs).Count -eq 2) ($shBad -join ', ') }
  if (SEq $Block 'R') {
    $rw = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and (@('ConvertTo-Json', 'Set-Content', 'Out-File') -contains [string]$n.GetCommandName()) }, $true)).Count
    Check 'R 은 판정만 — 값 입력 0(Read-Host = root 토큰 1곳) · JSON 쓰기 0' ($rw -eq 0 -and $reads.Count -eq 1) }
  if ($record) { Finish-Case $Id 'ST' "정적 — $file(관문 + 구조 · 세션 고정 · finally · Read-Host · vault 꼴 · 모듈 로깅 가드 · 비밀 상수 0 · 계약 상수(policies.tf deny) · 바이트 사본 · `$denyState R = W · `$defaultState R = W · 줄 꼴 = `$RULE_FORM · 정책 글자 꼴)" '' $Block }
  $g = @($global:CaseChecks | Where-Object { $_.gate })
  $gb = @($g | Where-Object { -not $_.ok } | ForEach-Object { $_.name + $(if ($_.detail) { ' [' + $_.detail + ']' } else { '' }) })
  $global:BGate[$Block] = ($gb -join ' · ') }
# 검출기 자기 확인: 바늘이 화면 · base64 · 해시 · 조각 · webhook id · 토큰 부분을 모두 잡고, 블록의 정상 문구(키 이름 · 꼴 설명 · 끝 줄)는 잡지 않는다
function Run-Detector {
  $Id = 'ST-detector'
  if (-not (Selected $Id)) { return }
  if ($List) { [void]$Listed.Add("$Id  [ST]  노출 검출기 자기 확인(양성 · 음성 표본)"); return }
  $global:CaseChecks = [System.Collections.ArrayList]::new()
  $cfg = New-Cfg 'W'; $cfg['inputs'] = $WIN
  $nd = Build-Needles $cfg @('seed')
  $tok = [string]$VAL['token']; $hook = [string]$VAL['discord_webhook_url']
  $hm = [regex]::Match($hook, '/webhooks/([0-9]+)/(.+)\z')
  $tokD = [Security.Cryptography.SHA256]::HashData($Utf8.GetBytes($tok)); $hookD = [Security.Cryptography.SHA256]::HashData($Utf8.GetBytes($hook))
  $pos = [ordered]@{ '토큰 전체' = "x $tok y"; '토큰 8자 조각' = ('…' + $tok.Substring(20, 8) + '…'); '토큰 base64' = [Convert]::ToBase64String($Utf8.GetBytes($tok)); '토큰 SHA-256(소문자)' = ([Convert]::ToHexString($tokD)).ToLowerInvariant()
    'webhook 전체' = "url=$hook"; 'webhook id' = ('id=' + $hm.Groups[1].Value); 'webhook 토큰 부분' = ('/' + $hm.Groups[2].Value + '?'); 'webhook 토큰 8자 조각' = ('…' + $hm.Groups[2].Value.Substring(30, 8) + '…')
    'webhook SHA-256(대문자 앞 16)' = ([Convert]::ToHexString($hookD)).Substring(0, 16); 'root 토큰' = $ROOT
    # 보정 2026-12-17(노출 바늘): 해시 앞 8–15자 · SHA-256 digest base64 — 「SAME … (해시 앞 8자)」 같은 출력이 바늘 밖이던 구멍
    '토큰 SHA-256(소문자 앞 8)' = ('SAME …(' + ([Convert]::ToHexString($tokD)).ToLowerInvariant().Substring(0, 8) + ')'); 'webhook SHA-256(대문자 앞 12)' = ('=' + ([Convert]::ToHexString($hookD)).Substring(0, 12) + ' ·')
    '토큰 SHA-256 base64' = ('digest ' + [Convert]::ToBase64String($tokD)) }
  foreach ($k in $pos.Keys) { Check "양성: $k 를 잡는다" ($null -ne (First-Needle ([string]$pos[$k]) $nd)) }
  $neg = 'token — kv/platform/grafana-cloud/iac 값(비밀번호 관리자에서 복사) · discord_webhook_url — 꼴 확인(값 미출력) · https://discord.com/api/webhooks/<숫자 17–20>/<영숫자 · _ · - 60–80> · glsa_ + 영숫자 32 · glc_ · hvs. · OK   값 2 · ' + $W_PASS + ' · ' + $R_PRESENT11 + ' · Vault v0.0.0-mock (harness) · server 2.0.4-mock · deny 두 줄(data · metadata) 각 한 번 · ' +
    ((@($PROMPT_HEAD.Values) + @($PROMPT_NEED['token']) + @($PROMPT_NEED['discord_webhook_url'])) -join ' · ')
  Check '음성: 블록 정상 문구 · 꼴 설명 · 끝 줄은 잡지 않는다' ($null -eq (First-Needle $neg $nd))
  Finish-Case $Id 'ST' "노출 검출기 자기 확인(양성 $($pos.Count) · 음성 1)" '' '' }

# ================================================================ 변이 시험(-Mutate) — 블록 사본에 한 줄씩 바꾼 뒤 이 하네스를 -Dir · -Only 로 다시 부른다
# find = 그 블록에서 정확히 한 줄에만 있는 글자(first = 여러 줄이면 첫 줄) · repl = 그 줄 안에서 바꿀 글자 · cases = 그 변이를 잡아야 하는 사례(-Only 패턴)
$MUTS = @(
  @{ id = 'mW-deny-off'; b = 'W'; find = "if (-not (& `$eq `$dz.kind 'ok')) {"; repl = 'if ($false) {'; cases = 'DN-W-none' }
  @{ id = 'mW-deny-err'; b = 'W'; find = "if (& `$eq `$dz.kind 'error') {"; repl = 'if ($false) {'; cases = 'DN-W-err' }
  @{ id = 'mW-deny-once'; b = 'W'; find = "`$denyLines[0] }).Count -ne 1) { `$miss += 'data' }"; repl = "`$denyLines[0] }).Count -lt 1) { `$miss += 'data' }"; cases = 'DN-W-dup' }
  @{ id = 'mW-deny-meta'; b = 'W'; find = "if (@(`$ls | Where-Object { & `$eq `$_ `$denyLines[1] }).Count -ne 1) { `$miss += 'metadata' }"; repl = "if (`$false) { `$miss += 'metadata' }"; cases = 'DN-W-data-only' }
  @{ id = 'mW-deny-other'; b = 'W'; find = "`$other = @(`$ls | Where-Object { `$_.Contains('grafana-cloud') -and -not (& `$has `$denyLines `$_) }).Count"; repl = '$other = 0'; cases = 'DN-W-override-exact' }
  @{ id = 'mW-deny-norm'; b = 'W'; find = "-creplace '[ \t]+', ' '"; repl = "-creplace ' +', ' '"; cases = 'DN-W-ws' }
  # 줄 꼴(리뷰 보정 2026-12-16): 꼴 검사 끔 · 경로 글자 허용 목록을 Get-EsoPlatformAcl 문법 그대로([^"]+) · 역슬래시만 뺀 꼴([^"\\]+ — 리뷰 제안의 최소 보정) · 앵커 둘 · 뜻이 같은 글자 바꿈
  @{ id = 'mW-deny-form'; b = 'W'; find = '{ $_ -cnotmatch ''\Apath "'; repl = '{ $false -and $_ -cnotmatch ''\Apath "'; cases = 'DN-W-blockcomment' }
  @{ id = 'mW-deny-path-any'; b = 'W'; find = 'path "[A-Za-z0-9_./-]+\*?" \{'; repl = 'path "[^"]+" \{'; cases = 'DN-W-escape' }
  @{ id = 'mW-deny-path-bs'; b = 'W'; find = 'path "[A-Za-z0-9_./-]+\*?" \{'; repl = 'path "[^"\\]+" \{'; cases = 'DN-W-interp,DN-W-template' }
  @{ id = 'mW-deny-form-A'; b = 'W'; find = '-cnotmatch ''\Apath "'; repl = '-cnotmatch ''path "'; cases = 'DN-W-inline-head' }
  @{ id = 'mW-deny-form-z'; b = 'W'; find = '\] \}\z'''; repl = '\] \}'''; cases = 'DN-W-inline-tail' }
  @{ id = 'mW-deny-form-static'; b = 'W'; find = '+\*?" \{ capabilities'; repl = '+\*{0,1}" \{ capabilities'; cases = 'ST-static-W' }
  # 내장 default 정책(보정 2026-12-17): STOP 끔 · 조회 오류 STOP 끔 · grafana-cloud 대소문자 구분으로 · 역슬래시 조건 끔 · kv 경로 {{ 조건 끔
  @{ id = 'mW-default-off'; b = 'W'; find = "if (-not (& `$eq `$df.kind 'ok')) {"; repl = 'if ($false) {'; cases = 'DF-W-gc' }
  @{ id = 'mW-default-err'; b = 'W'; find = "if (& `$eq `$df.kind 'error') {"; repl = 'if ($false) {'; cases = 'DF-W-err' }
  @{ id = 'mW-default-ci'; b = 'W'; find = "'grafana-cloud', [StringComparison]::OrdinalIgnoreCase"; repl = "'grafana-cloud', [StringComparison]::Ordinal"; cases = 'DF-W-gc-upper' }
  @{ id = 'mW-default-bs'; b = 'W'; find = '$nBs = @('; repl = '$nBs = 0; $null = @('; cases = 'DF-W-bs' }
  @{ id = 'mW-default-tpl'; b = 'W'; find = '$nTpl = @('; repl = '$nTpl = 0; $null = @('; cases = 'DF-W-kvtpl' }
  @{ id = 'mW-shape-ci'; b = 'W'; find = 'if ($v -cnotmatch $shape[$k]) {'; repl = 'if ($v -notmatch $shape[$k]) {'; cases = 'W-V-tok-upper' }
  @{ id = 'mW-shape-tok-A'; b = 'W'; find = "token = '\Aglsa_"; repl = "token = 'glsa_"; cases = 'W-V-tok-lead' }
  @{ id = 'mW-shape-tok-z'; b = 'W'; find = "_[0-9a-f]{8}\z'"; repl = "_[0-9a-f]{8}'"; cases = 'W-V-tok-trail' }
  @{ id = 'mW-shape-tok-len'; b = 'W'; find = "glsa_[A-Za-z0-9]{32}_"; repl = "glsa_[A-Za-z0-9]{31,33}_"; cases = 'W-V-tok-short,W-V-tok-long' }
  @{ id = 'mW-shape-hook-A'; b = 'W'; find = "discord_webhook_url = '\Ahttps://"; repl = "discord_webhook_url = 'https://"; cases = 'W-V-hook-lead' }
  @{ id = 'mW-shape-hook-z'; b = 'W'; find = "{60,80}\z'"; repl = "{60,80}'"; cases = 'W-V-hook-slash' }
  @{ id = 'mW-shape-hook-host'; b = 'W'; find = "= '\Ahttps://discord\.com/api/"; repl = "= '\Ahttps://(?:discord|discordapp)\.com/api/"; cases = 'W-V-hook-discordapp' }
  @{ id = 'mW-shape-hook-ver'; b = 'W'; find = '\.com/api/webhooks/[0-9]{17,20}/'; repl = '\.com/api/(?:v[0-9]+/)?webhooks/[0-9]{17,20}/'; cases = 'W-V-hook-v10' }
  @{ id = 'mW-shape-hook-id'; b = 'W'; find = 'webhooks/[0-9]{17,20}/'; repl = 'webhooks/[0-9]{1,20}/'; cases = 'W-V-hook-id16' }
  @{ id = 'mW-shape-hook-len'; b = 'W'; find = '[A-Za-z0-9_-]{60,80}\z'; repl = '[A-Za-z0-9_-]{60,}\z'; cases = 'W-V-hook-tok81' }
  @{ id = 'mW-shape-static'; b = 'W'; find = "_[0-9a-f]{8}\z'"; repl = "_[0-9a-f]{8,8}\z'"; cases = 'ST-static-W' }
  # 보정 2026-12-17(글자 셋 고정): 정규식 글자 셋을 넓히면 정적 $shape = $RE 단언만이 아니라 런타임 사례도 빨개진다
  #   (사례를 넣기 전 cases 'W-V-*' 39개로 돌린 셋 모두 SURVIVED — README §6 「결과」)
  @{ id = 'mW-shape-tok-charset'; b = 'W'; find = 'glsa_[A-Za-z0-9]{32}_'; repl = 'glsa_[A-Za-z0-9_]{32}_'; cases = 'W-V-tok-underscore' }
  @{ id = 'mW-shape-hook-idchar'; b = 'W'; find = 'webhooks/[0-9]{17,20}/'; repl = 'webhooks/[0-9A-Za-z]{17,20}/'; cases = 'W-V-hook-id-letter' }
  @{ id = 'mW-shape-hook-hostdot'; b = 'W'; find = 'discord\.com'; repl = 'discord.com'; cases = 'W-V-hook-host-dot' }
  @{ id = 'mW-glc'; b = 'W'; find = "if (`$v.StartsWith('glc_', [StringComparison]::Ordinal))"; repl = 'if ($false)'; cases = 'W-V-glc-token' }
  @{ id = 'mW-hvs'; b = 'W'; find = "if (`$v.StartsWith('hvs.', [StringComparison]::Ordinal))"; repl = 'if ($false)'; cases = 'W-V-hvs-token' }
  @{ id = 'mW-charset'; b = 'W'; find = "if (`$v -cnotmatch '\A[\x21-\x7E]{1,1024}\z')"; repl = 'if ($false)'; cases = 'W-V-charset-space' }
  @{ id = 'mW-dup'; b = 'W'; find = 'if (& $eq $vals[$pv] $v)'; repl = 'if ($false)'; cases = 'W-V-dup' }
  @{ id = 'mW-empty'; b = 'W'; find = 'if ($v.Length -eq 0) {'; repl = 'if ($false) {'; cases = 'W-V-empty-token' }
  @{ id = 'mW-identity'; b = 'W'; find = 'if (-not (& $eq $cn $clusterName))'; repl = 'if ($false)'; cases = 'PV-W-identity' }
  @{ id = 'mW-judge-stop'; b = 'W'; find = 'if ($nStop -gt 0) {'; repl = 'if ($false) {'; cases = 'W-09' }
  @{ id = 'mW-present-keys'; b = 'W'; find = 'if (-not $kc.ok -or $curVal -isnot [string]) {'; repl = 'if ($false) {'; cases = 'W-07,W-08' }
  @{ id = 'mW-dead'; b = 'W'; find = "if (& `$eq `$s.kind 'dead') {"; repl = 'if ($false) {'; cases = 'W-09' }
  @{ id = 'mW-compare'; b = 'W'; find = 'if (& $eq (& $sha $vals[$keyOf[$pk]]) $csha[$pk]) {'; repl = 'if ($true) {'; cases = 'W-05' }
  @{ id = 'mW-present-diff'; b = 'W'; find = 'if ($nDiff -gt 0) {'; repl = 'if ($false) {'; cases = 'W-05' }
  @{ id = 'mW-cas'; b = 'W'; find = '$po = @($json | vault kv put "-cas=0" $p - 2>&1)'; repl = '$po = @($json | vault kv put "-cas=1" $p - 2>&1)'; cases = 'W-01' }
  @{ id = 'mW-argv'; b = 'W'; find = '$po = @($json | vault kv put "-cas=0" $p - 2>&1)'; repl = '$po = @(vault kv put "-cas=0" $p "$k=$($vals[$k])" 2>&1)'; cases = 'W-01' }
  @{ id = 'mW-print'; b = 'W'; find = 'Write-Host "OK   $k — 꼴 확인(값 미출력)"'; repl = 'Write-Host "OK   $k — $($vals[$k])"'; cases = 'W-01' }
  # 보정 2026-12-17(노출 바늘): SAME 줄에 입력 값 해시 앞 8자(대문자 16진)를 찍는다 — 바늘이 전체 · 앞 16자뿐이던 때는 살아남는 꼴
  @{ id = 'mW-print-hash8'; b = 'W'; find = 'SHA-256 같음(값 · 해시 미출력)'; repl = 'SHA-256 같음($((& $sha $vals[$keyOf[$pk]]).Substring(0, 8)))'; cases = 'W-02' }
  @{ id = 'mW-clip-after-paste'; b = 'W'; find = 'try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }'; repl = '$null = 0'; cases = 'W-01'; first = $true }
  @{ id = 'mW-tokclean'; b = 'W'; find = 'if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }'; repl = 'if ($false) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }'; cases = 'W-01' }
  @{ id = 'mW-tokfile'; b = 'W'; find = 'if (Test-Path "$HOME/.vault-token") { Write-Host'; repl = 'if ($false) { Write-Host'; cases = 'PV-W-tokfile' }
  @{ id = 'mW-venv'; b = 'W'; find = 'if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_*'; repl = 'if ($false) { Write-Host "STOP 이 창에 VAULT_*'; cases = 'PV-W-env' }
  @{ id = 'mW-clipcheck'; b = 'W'; find = 'if ($cs.Length -gt 0) {'; repl = 'if ($false) {'; cases = 'CB-W-hist1' }
  @{ id = 'mW-notroot'; b = 'W'; find = "if (-not (& `$has `$pol 'root'))"; repl = 'if ($false)'; cases = 'PV-W-notroot' }
  @{ id = 'mW-rbkeys'; b = 'W'; find = 'if (-not $rk.ok) {'; repl = 'if ($false) {'; cases = 'W-24' }
  @{ id = 'mW-rbhash'; b = 'W'; find = 'if (-not $hashOk) {'; repl = 'if ($false) {'; cases = 'W-25' }
  @{ id = 'mW-rbver'; b = 'W'; find = "if ([string]`$vno -cne '1') {"; repl = 'if ($false) {'; cases = 'W-23' }
  @{ id = 'mW-cas-stop'; b = 'W'; find = 'if ($casHit -and -not $isV1) {'; repl = 'if ($false) {'; cases = 'W-14,W-15' }
  @{ id = 'mW-cas-other'; b = 'W'; find = 'if ($casHit -and $mismatch) {'; repl = 'if ($false) {'; cases = 'W-12' }
  @{ id = 'mW-cas-own'; b = 'W'; find = 'if ($casHit) { Write-Host "STOP $p put 이 CAS 로 거부됐지만'; repl = 'if ($false) { Write-Host "STOP $p put 이 CAS 로 거부됐지만'; cases = 'W-13' }
  @{ id = 'mW-retries'; b = 'W'; find = '$env:VAULT_MAX_RETRIES = ''0'''; repl = '$null = 0'; cases = 'W-01,W-18' }
  @{ id = 'mW-retries-clean'; b = 'W'; find = 'Remove-Item Env:VAULT_MAX_RETRIES -ErrorAction SilentlyContinue'; repl = '$null = 0'; cases = 'W-01'; first = $true }
  @{ id = 'mW-envleak'; b = 'W'; find = 'Write-Host ''OK   값 2'; repl = '$env:VAULT_ADDR = $vals[''token'']; $null = vault version 2>$null; Remove-Item Env:VAULT_ADDR; Write-Host ''OK   값 2'; cases = 'W-01' }
  @{ id = 'mW-race'; b = 'W'; find = 'if ($lost -and $mismatch) {'; repl = 'if ($false) {'; cases = 'W-19' }
  @{ id = 'mW-order'; b = 'W'; find = 'if ($v.Length -eq 0) {'; repl = '$null = vault status "-format=json" 2>$null; if ($v.Length -eq 0) {'; cases = 'W-01' }
  @{ id = 'mW-args'; b = 'W'; find = 'if ($nArg -gt 0) {'; repl = 'if ($false) {'; cases = 'PV-W-args' }
  # 보정 2026-12-17: vault 첫 해석 파일 = vault.exe(Source 끝 \vault.exe) 점검 끔
  @{ id = 'mW-cli-exe'; b = 'W'; find = 'if (-not ([string]$vcs[0].Source).EndsWith('; repl = 'if ($false -and -not ([string]$vcs[0].Source).EndsWith('; cases = 'PV-W-clicmd' }
  @{ id = 'mW-next'; b = 'W'; find = "if (`$end.StartsWith('w1gx=PASS ', [StringComparison]::Ordinal) -or"; repl = 'if ($true -or'; cases = 'W-05' }
  @{ id = 'mW-break'; b = 'W'; find = "`$res[`$pk] = 'put-rejected(not-written)'; break }"; repl = "`$res[`$pk] = 'put-rejected(not-written)' }"; cases = 'W-16' }
  @{ id = 'mW-verdict-fail'; b = 'W'; find = "}).Count -eq 0) { `$verdict = 'FAIL' }"; repl = "}).Count -eq 0) { `$verdict = 'STOP' }"; cases = 'W-16' }
  @{ id = 'mR-deny-off'; b = 'R'; find = "if (-not (& `$eq `$dz.kind 'ok')) {"; repl = 'if ($false) {'; cases = 'DN-R-none' }
  @{ id = 'mR-deny-norm'; b = 'R'; find = "-creplace '[ \t]+', ' '"; repl = "-creplace ' +', ' '"; cases = 'DN-R-ws' }
  @{ id = 'mR-deny-form'; b = 'R'; find = '{ $_ -cnotmatch ''\Apath "'; repl = '{ $false -and $_ -cnotmatch ''\Apath "'; cases = 'DN-R-blockcomment' }
  @{ id = 'mR-default-off'; b = 'R'; find = "if (-not (& `$eq `$df.kind 'ok')) {"; repl = 'if ($false) {'; cases = 'DF-R-gc' }
  @{ id = 'mR-identity'; b = 'R'; find = 'if (-not (& $eq $cn $clusterName))'; repl = 'if ($false)'; cases = 'PV-R-identity' }
  @{ id = 'mR-destroyed'; b = 'R'; find = 'if ($des) { return [pscustomobject]@{ kind = ''dead'''; repl = 'if ($false) { return [pscustomobject]@{ kind = ''dead'''; cases = 'R-05' }
  @{ id = 'mR-keys'; b = 'R'; find = 'if (-not $k.ok) {'; repl = 'if ($false) {'; cases = 'R-07' }
  @{ id = 'mR-print'; b = 'R'; find = '$o = $null'; repl = 'Write-Host ($o -join '' ''); $o = $null'; cases = 'R-02'; first = $true }
  @{ id = 'mR-tokclean'; b = 'R'; find = 'if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }'; repl = 'if ($false) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }'; cases = 'R-01' }
  @{ id = 'mR-venv'; b = 'R'; find = 'if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_*'; repl = 'if ($false) { Write-Host "STOP 이 창에 VAULT_*'; cases = 'PV-R-env' }
  @{ id = 'mR-clipcheck'; b = 'R'; find = 'if ($cs.Length -gt 0) {'; repl = 'if ($false) {'; cases = 'CB-R-hist1' }
  @{ id = 'mR-args'; b = 'R'; find = 'if ($nArg -gt 0) {'; repl = 'if ($false) {'; cases = 'PV-R-args' }
  @{ id = 'mR-cli-exe'; b = 'R'; find = 'if (-not ([string]$vcs[0].Source).EndsWith('; repl = 'if ($false -and -not ([string]$vcs[0].Source).EndsWith('; cases = 'PV-R-clicmd' }
  @{ id = 'mR-continue'; b = 'R'; find = '$res[$pk] = "dead(version=$($s.cv))"; $nStop++; continue }'; repl = '$res[$pk] = "dead(version=$($s.cv))"; $nStop++; break }'; cases = 'R-04' }
  @{ id = 'mR-stop-word'; b = 'R'; find = "`$end = `"r1gx=`$(if (`$nStop -gt 0) { 'STOP ' })iac="; repl = "`$end = `"r1gx=`$(if (`$false) { 'STOP ' })iac="; cases = 'R-04' } )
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
    if ($hits.Count -ne 1) { [void]$rows.Add([pscustomobject]@{ id = $m['id']; result = 'INVALID'; caught = "찾는 글자가 $($hits.Count)줄"; cases = $m['cases'] }); Write-Host ("{0,-9} {1,-22} ← 찾는 글자가 {2}줄" -f 'INVALID', $m['id'], $hits.Count); continue }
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
# 블록별 입력: R = root 토큰 하나 · W = root 토큰 → 값 둘(token → discord_webhook_url) → seed
$Prof = [ordered]@{
  R = @{ b = 'R'; px = 'r1gx='; tail = @(); ok = $R_ABSENT }
  W = @{ b = 'W'; px = 'w1gx='; tail = @(@($VKEYS | ForEach-Object { [string]$VAL[$_] }) + @('seed')); ok = $W_PASS } }
function PIn { param($pf, [string]$tok) , [string[]]@(@($tok) + @($pf['tail'])) }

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
      if ((SEq $bk 'W') -and ([string]$v['stop']).EndsWith('-on', [StringComparison]::Ordinal)) { $want += 'Grafana 값(서비스 계정 토큰 · Discord webhook URL)' }
      Run-Case -Id "CB-$bk-$($v['k'])" -Desc "클립보드 점검 — $($v['d'])" -Block $pf['b'] -Group 'CB' -Setup $v['s'] -Inputs $inp -End "$($pf['px'])STOP $($v['stop'])" -Want $want -Left $inp.Count -NoVault -NoSecure -ClipFirst -Judge:(SEq $bk 'R') }
    else { Run-Case -Id "CB-$bk-$($v['k'])" -Desc "클립보드 점검 — $($v['d'])" -Block $pf['b'] -Group 'CB' -Setup $v['s'] -Inputs $inp -End $pf['ok'] -Want $want -ClipFirst -Judge:(SEq $bk 'R') } } }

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
  @{ k = 'clicmd'; d = 'vault 첫 해석이 PATH 앞쪽의 vault.cmd(Application 이지만 vault.exe 아님 — 보정 2026-12-17) → STOP vault-cli-not-application'; s = { $C['vaultCmd'] = 'cmd' }; end = 'STOP vault-cli-not-application'; want = @('vault.exe 가 아니다', 'vault.cmd') }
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
    # 변수 이름에 주의: 만든 스크립트블록은 Invoke-Case 안에서 동적 범위로 이름을 푼다(그 함수의 -Post 와 같은 이름이면 자기 자신을 부른다)
    $pvPost = $v['post']; if ($null -eq $pvPost) { $pvPost = { } }
    $pvPost2 = [scriptblock]::Create("& `$pvPost; Check '보안 입력 0(root 토큰 · 값 정지점까지 가지 않았다) · token lookup 0 · 정책 · kv 0' ((Ev-Count 'read:secure') -eq 0 -and (Ev-First 'vault:token-lookup') -lt 0 -and (Ev-First 'vault:policy-read') -lt 0 -and (Ev-First 'vault:meta-get') -lt 0 -and (Ev-First 'vault:put') -lt 0)")
    Run-Case -Id "PV-$bk-$($v['k'])" -Desc "Vault 도달 · 신원 — $($v['d'])" -Block $pf['b'] -Group 'PV' -Setup $v['s'] -Inputs $inp -End "$($pf['px'])$($v['end'])" -Want $want -Left $inp.Count -ClipFirst -Judge:(SEq $bk 'R') -Post $pvPost2 } }
$PvTok = @(
  @{ k = 'empty'; d = 'root 토큰 빈 입력 → STOP input-empty(root-token) · lookup 0'; tok = ''; end = 'STOP input-empty(root-token)'; lookup = 0 }
  @{ k = 'form'; d = 'root 토큰 꼴 아님 → STOP token-form(Vault 로 보내지 않음)'; tok = 'zq7x-NoPrefix-k3wp9mlq'; end = 'STOP token-form'; lookup = 0 }
  @{ k = 'sa-at-root'; d = 'Grafana 서비스 계정 토큰(glsa_)을 root 토큰 자리에 → STOP token-form(Vault 로 보내지 않음)'; tok = [string]$VAL['token']; end = 'STOP token-form'; lookup = 0 }
  @{ k = 'hook-at-root'; d = 'Discord webhook URL 을 root 토큰 자리에 → STOP token-form(Vault 로 보내지 않음)'; tok = [string]$VAL['discord_webhook_url']; end = 'STOP token-form'; lookup = 0 }
  @{ k = 'lookup'; d = 'root 아닌 토큰(lookup 403) → STOP token-lookup'; tok = $WRONG; end = 'STOP token-lookup'; lookup = 1 }
  @{ k = 'notroot'; d = '토큰 정책에 root 없음 → STOP token-not-root'; tok = $ROOT; s = { $C['policies'] = @('default') }; end = 'STOP token-not-root'; lookup = 1 } )
foreach ($bk in $Prof.Keys) {
  $pf = $Prof[$bk]
  foreach ($v in $PvTok) {
    $inp = PIn $pf ([string]$v['tok'])
    $s0 = $v['s']; if ($null -eq $s0) { $s0 = { } }
    $post = [scriptblock]::Create("Check 'token lookup $($v['lookup'])회 · 정책 되읽기 · kv 읽기 · 쓰기 0(토큰 판정에서 멈춤)' ((Ev-Count 'vault:token-lookup') -eq $($v['lookup']) -and (Ev-First 'vault:policy-read') -lt 0 -and (Ev-First 'vault:meta-get') -lt 0 -and (Ev-First 'vault:kv-get') -lt 0 -and (Ev-First 'vault:put') -lt 0)")
    Run-Case -Id "PV-$bk-$($v['k'])" -Desc "root 토큰 — $($v['d'])" -Block $pf['b'] -Group 'PV' -Setup $s0 -Inputs $inp -End "$($pf['px'])$($v['end'])" -Left @($pf['tail']).Count -ClipFirst -NoValues -Judge:(SEq $bk 'R') -Post $post } }

# ---------------------------------------------------------------- DN: deny 확인(eso-platform 정책 되읽기 — 경로 판정 · 값 입력보다 먼저 · STOP 이면 값 프롬프트 0)
$DnVariants = @(
  @{ k = 'none'; d = 'grafana-cloud deny 두 줄 없음(T099 보정 전 정책 — access deny 만)'; t = 'none'; end = 'STOP deny-missing'; want = @('정확히 한 번이 아닌 줄: data · metadata') }
  @{ k = 'data-only'; d = 'metadata deny 줄 없음(한 줄만 apply)'; t = 'data-only'; end = 'STOP deny-missing'; want = @('정확히 한 번이 아닌 줄: metadata ') }
  @{ k = 'meta-only'; d = 'data deny 줄 없음'; t = 'meta-only'; end = 'STOP deny-missing'; want = @('정확히 한 번이 아닌 줄: data ') }
  @{ k = 'cap-read'; d = 'data 줄의 capabilities 가 read(바뀜)'; t = 'cap-read'; end = 'STOP deny-missing'; want = @('그 밖 줄 1개') }
  @{ k = 'path-noslash'; d = 'deny 경로가 grafana-cloud*(가운데 / 없음 — 바뀜 · Alloy 경로까지 막는다)'; t = 'path-noslash'; end = 'STOP deny-missing' }
  @{ k = 'override-exact'; d = 'iac 정확 경로 read 줄이 더 있다(정확 경로가 glob deny 를 이긴다)'; t = 'override-exact'; end = 'STOP deny-missing'; want = @('정확히 한 번이 아닌 줄: 없음', '그 밖 줄 1개') }
  @{ k = 'override-glob'; d = '더 긴 glob(kv/metadata/platform/grafana-cloud/a*) read 줄'; t = 'override-glob'; end = 'STOP deny-missing'; want = @('그 밖 줄 1개') }
  @{ k = 'dup'; d = 'data deny 줄이 두 번(정확히 한 번이 아님)'; t = 'dup'; end = 'STOP deny-missing'; want = @('정확히 한 번이 아닌 줄: data ') }
  @{ k = 'multiline'; d = 'data deny 를 여러 줄 HCL 블록으로(한 줄 꼴 아님 — fail-closed)'; t = 'multiline'; end = 'STOP deny-missing' }
  @{ k = 'json'; d = 'JSON 꼴 정책(한 줄 꼴 아님 — fail-closed)'; t = 'json'; end = 'STOP deny-missing' }
  # 꼴 밖(리뷰 보정 2026-12-16 — 보정 전 블록은 이 여덟 가운데 hash-tail 밖 일곱을 ok 로 받았다: W 는 값을 묻고 썼다 · 빨강 실행 a417cf32d5d8): 모든 줄이 한 줄 규칙 꼴이어야 한다($RULE_FORM)
  @{ k = 'blockcomment'; d = 'deny 두 줄을 /* · */ 줄로 감쌌다(HCL1 블록 주석 — deny 효력 0)'; t = 'blockcomment'; end = 'STOP deny-missing'; want = @('한 줄 규칙 꼴이 아닌 줄 2개 · deny 두 줄 중 정확히 한 번이 아닌 줄: 없음 · grafana-cloud 를 덮을 수 있는 그 밖 줄 0개') }
  @{ k = 'escape'; d = 'iac 정확 경로 read 줄의 - 를 역슬래시-u002d 로(HCL 이스케이프 — grafana-cloud 글자가 안 보이는 덮개)'; t = 'escape'; end = 'STOP deny-missing'; want = @('한 줄 규칙 꼴이 아닌 줄 1개 · deny 두 줄 중 정확히 한 번이 아닌 줄: 없음 · grafana-cloud 를 덮을 수 있는 그 밖 줄 0개') }
  @{ k = 'hash-lead'; d = '맨 앞 # 주석 줄(뜻은 같다 — 블록은 주석을 해석하지 않고 꼴 밖으로 멈춘다 · fail-closed)'; t = 'hash-lead'; end = 'STOP deny-missing'; want = @('한 줄 규칙 꼴이 아닌 줄 1개 · deny 두 줄 중 정확히 한 번이 아닌 줄: 없음 · grafana-cloud 를 덮을 수 있는 그 밖 줄 0개') }
  @{ k = 'hash-tail'; d = 'data deny 줄 끝 # 주석'; t = 'hash-tail'; end = 'STOP deny-missing'; want = @('한 줄 규칙 꼴이 아닌 줄 1개 · deny 두 줄 중 정확히 한 번이 아닌 줄: data · grafana-cloud 를 덮을 수 있는 그 밖 줄 1개') }
  @{ k = 'interp'; d = 'deny 두 줄 앞에 ${ 를 여는 줄 · 뒤에 } 로 닫는 줄(HCL1 보간이 따옴표 · 줄바꿈을 삼켜 deny 두 줄이 경로 글자가 된다 — 역슬래시 0)'; t = 'interp'; end = 'STOP deny-missing'; want = @('한 줄 규칙 꼴이 아닌 줄 2개 · deny 두 줄 중 정확히 한 번이 아닌 줄: 없음 · grafana-cloud 를 덮을 수 있는 그 밖 줄 0개') }
  @{ k = 'template'; d = '정책 템플릿 경로 read 줄(kv/data/platform/{{identity.entity.metadata.zone}}/iac — 요청 때 grafana-cloud 로 펼쳐질 수 있다)'; t = 'template'; end = 'STOP deny-missing'; want = @('한 줄 규칙 꼴이 아닌 줄 1개 · deny 두 줄 중 정확히 한 번이 아닌 줄: 없음 · grafana-cloud 를 덮을 수 있는 그 밖 줄 0개') }
  @{ k = 'inline-head'; d = '규칙 줄 머리에 /* · */ 를 붙여 deny 두 줄을 감쌌다(꼴 앞 앵커)'; t = 'inline-head'; end = 'STOP deny-missing'; want = @('한 줄 규칙 꼴이 아닌 줄 2개 · deny 두 줄 중 정확히 한 번이 아닌 줄: 없음 · grafana-cloud 를 덮을 수 있는 그 밖 줄 0개') }
  @{ k = 'inline-tail'; d = '규칙 줄 꼬리에 /* · */ 를 붙여 deny 두 줄을 감쌌다(꼴 뒤 앵커)'; t = 'inline-tail'; end = 'STOP deny-missing'; want = @('한 줄 규칙 꼴이 아닌 줄 2개 · deny 두 줄 중 정확히 한 번이 아닌 줄: 없음 · grafana-cloud 를 덮을 수 있는 그 밖 줄 0개') }
  @{ k = 'absent'; d = '정책 eso-platform 없음(No value found)'; t = 'ok'; mode = 'absent'; end = 'STOP deny-missing'; want = @('정책 eso-platform 이 없다') }
  @{ k = 'err'; d = '정책 조회 403 → STOP read-error(policy)(deny-missing 과 가른다)'; t = 'ok'; mode = 'err'; end = 'STOP read-error(policy)'; want = @('정책 조회 exit=2', 'permission denied') }
  @{ k = 'garbage'; d = '정책 응답 해석 불가 → STOP read-error(policy)'; t = 'ok'; mode = 'garbage'; end = 'STOP read-error(policy)' }
  @{ k = 'notstring'; d = 'data.policy 가 문자열 아님 → STOP read-error(policy)'; t = 'ok'; mode = 'notString'; end = 'STOP read-error(policy)' }
  @{ k = 'ws'; d = '공백 변형(CRLF · TAB · 겹친 공백 · 들여쓰기 · 앞뒤 빈 줄) → 정규화 뒤 같다 → 진행'; t = 'ws'; end = '' }
  @{ k = 'order'; d = '줄 차례가 다르다(deny 가 맨 앞) → 진행(줄 집합으로 본다)'; t = 'order'; end = '' } )
foreach ($bk in $Prof.Keys) {
  $pf = $Prof[$bk]
  $inp = PIn $pf $ROOT
  foreach ($v in $DnVariants) {
    $mode = 'ok'; if ($v.ContainsKey('mode')) { $mode = [string]$v['mode'] }
    $want = @(); if ($v.ContainsKey('want')) { $want = @($v['want']) }
    $s1 = [scriptblock]::Create("`$C['policyText'] = [string]`$DN_TEXT['$($v['t'])']; `$C['policyMode'] = '$mode'")
    if ($v['end']) {
      $post = [scriptblock]::Create("Check '정책 되읽기 eso-platform 1 · default 0(eso-platform 에서 멈춤) · 경로 판정 0(kv metadata · kv get 0) · 쓰기 0' ((Ev-Count 'vault:policy-read:$POLICY_PATH') -eq 1 -and (Ev-Count 'vault:policy-read:$DEFAULT_PATH') -eq 0 -and (Ev-First 'vault:meta-get') -lt 0 -and (Ev-First 'vault:kv-get') -lt 0 -and (Ev-First 'vault:put') -lt 0); Check '프롬프트 = root 토큰 하나(값 프롬프트 0)' (@(`$global:R['prompts']).Count -eq 1)")
      Run-Case -Id "DN-$bk-$($v['k'])" -Desc "deny 확인 — $($v['d']) → $($v['end'])(값을 묻지 않는다)" -Block $pf['b'] -Group 'DN' -Setup $s1 -Inputs $inp -End "$($pf['px'])$($v['end'])" -Want $want -Left (@($pf['tail']).Count) -ClipFirst -NoValues -Judge:(SEq $bk 'R') -Post $post }
    else { Run-Case -Id "DN-$bk-$($v['k'])" -Desc "deny 확인 — $($v['d'])" -Block $pf['b'] -Group 'DN' -Setup $s1 -Inputs $inp -End $pf['ok'] -Want @('OK   deny 확인') -ClipFirst -Judge:(SEq $bk 'R') } } }

# ---------------------------------------------------------------- DF: 내장 default 정책 확인(보정 2026-12-17 — README §7 열린 질문 해소)
#   ESO 토큰(역할 eso-platform)에는 default 정책도 붙고, 다른 패턴끼리는 우선순위가 가장 높은 것 하나만 쓴다 — default 의 정확 경로 · 더 긴 glob 이 eso-platform 의 grafana-cloud/* deny 를 이긴다.
#   블록은 eso-platform 확인(ok) 뒤 · 경로 판정 · 값 입력보다 먼저 sys/policies/acl/default 를 같은 꼴로 되읽고 ① grafana-cloud(대소문자 무시) ② 역슬래시 ③ kv 로 시작하는 경로 문자열의 {{ 가 든 줄이
#   하나라도 있으면 STOP default-policy · 조회 · 해석 실패 = STOP read-error(default-policy). 기본 default 글자($POL_DEFAULT — 주석 · identity 템플릿 · cubbyhole · sys 줄)는 통과한다.
$BSC = [string][char]92
$DfVariants = @(
  @{ k = 'stock'; d = '기본 default 정책 글자(주석 · identity/entity/id/{{identity.entity.id}} · identity/entity/name/{{…}} · cubbyhole/* · sys/… · identity/oidc/provider/+/authorize) → 통과'; t = $POL_DEFAULT; end = '' }
  @{ k = 'gc'; d = 'iac 정확 경로 read 규칙(여러 줄 HCL — 정확 경로가 eso-platform 의 glob deny 를 이긴다)'; t = (Def-Add @('path "kv/data/platform/grafana-cloud/iac" {', '    capabilities = ["read"]', '}')); end = 'STOP default-policy'; want = @('grafana-cloud 가 든 줄 1개 · 역슬래시가 든 줄 0개 · kv 경로 템플릿({{)이 든 줄 0개') }
  @{ k = 'gc-upper'; d = '대문자 GRAFANA-CLOUD 경로(대소문자 무시로 본다 — fail-closed)'; t = (Def-Add @('path "kv/metadata/platform/GRAFANA-CLOUD/*" {', '    capabilities = ["list"]', '}')); end = 'STOP default-policy'; want = @('grafana-cloud 가 든 줄 1개 · 역슬래시가 든 줄 0개') }
  @{ k = 'bs'; d = 'iac 경로의 - 를 역슬래시-u002d 로(HCL 이스케이프 — grafana-cloud 글자가 안 보이는 덮개)'; t = (Def-Add @(('path "kv/data/platform/grafana' + $BSC + 'u002dcloud/iac" {'), '    capabilities = ["read"]', '}')); end = 'STOP default-policy'; want = @('grafana-cloud 가 든 줄 0개 · 역슬래시가 든 줄 1개 · kv 경로 템플릿({{)이 든 줄 0개') }
  @{ k = 'kvtpl'; d = 'kv 경로 템플릿(kv/data/platform/{{identity.entity.metadata.zone}}/iac — 요청 때 grafana-cloud 로 펼쳐질 수 있다)'; t = (Def-Add @('path "kv/data/platform/{{identity.entity.metadata.zone}}/iac" {', '    capabilities = ["read"]', '}')); end = 'STOP default-policy'; want = @('grafana-cloud 가 든 줄 0개 · 역슬래시가 든 줄 0개 · kv 경로 템플릿({{)이 든 줄 1개') }
  @{ k = 'err'; d = 'default 정책 조회 403 → STOP read-error(default-policy)'; t = $POL_DEFAULT; mode = 'err'; end = 'STOP read-error(default-policy)'; want = @('default 정책 조회 exit=2', 'permission denied') }
  @{ k = 'absent'; d = 'default 정책 없음(No value found — 내장 정책은 지울 수 없어 예상 밖) → STOP read-error(default-policy)'; t = $POL_DEFAULT; mode = 'absent'; end = 'STOP read-error(default-policy)'; want = @('default 정책 조회 exit=2', 'No value found at') }
  @{ k = 'notstring'; d = 'default 의 data.policy 가 문자열 아님 → STOP read-error(default-policy)'; t = $POL_DEFAULT; mode = 'notString'; end = 'STOP read-error(default-policy)'; want = @('문자열이 아니다') } )
$DfText = [ordered]@{}; foreach ($v in $DfVariants) { $DfText[[string]$v['k']] = [string]$v['t'] }
# 하네스 자기 확인: 변형 글자가 겨냥한 조건 하나만 갖는다(기본 글자 + 더한 줄 — 조건 셋을 블록과 독립으로 센다)
foreach ($v in $DfVariants) {
  $tt = [string]$v['t']; $ls0 = @($tt -split "`r?`n")
  $c3 = @(@($ls0 | Where-Object { $_.IndexOf('grafana-cloud', [StringComparison]::OrdinalIgnoreCase) -ge 0 }).Count, @($ls0 | Where-Object { $_.Contains($BSC) }).Count, @($ls0 | Where-Object { $_ -cmatch '(?i)"/?kv[^"]*\{\{' }).Count) -join ','
  $w3 = switch ([string]$v['k']) { 'gc' { '1,0,0' } 'gc-upper' { '1,0,0' } 'bs' { '0,1,0' } 'kvtpl' { '0,0,1' } default { '0,0,0' } }
  if (-not (SEq $c3 $w3)) { throw "하네스 결함: default 변형 $($v['k']) 의 조건 수 $c3(기대 $w3)" } }
foreach ($bk in $Prof.Keys) {
  $pf = $Prof[$bk]
  $inp = PIn $pf $ROOT
  foreach ($v in $DfVariants) {
    $mode = 'ok'; if ($v.ContainsKey('mode')) { $mode = [string]$v['mode'] }
    $want = @(); if ($v.ContainsKey('want')) { $want = @($v['want']) }
    $s1 = [scriptblock]::Create("`$C['defaultText'] = [string]`$DfText['$($v['k'])']; `$C['defaultMode'] = '$mode'")
    if ($v['end']) {
      $post = [scriptblock]::Create("Check '정책 되읽기 eso-platform 1 · default 1 · 경로 판정 0(kv metadata · kv get 0) · 쓰기 0' ((Ev-Count 'vault:policy-read:$POLICY_PATH') -eq 1 -and (Ev-Count 'vault:policy-read:$DEFAULT_PATH') -eq 1 -and (Ev-First 'vault:meta-get') -lt 0 -and (Ev-First 'vault:kv-get') -lt 0 -and (Ev-First 'vault:put') -lt 0); Check '프롬프트 = root 토큰 하나(값 프롬프트 0)' (@(`$global:R['prompts']).Count -eq 1)")
      Run-Case -Id "DF-$bk-$($v['k'])" -Desc "default 정책 — $($v['d']) → $($v['end'])(값을 묻지 않는다)" -Block $pf['b'] -Group 'DF' -Setup $s1 -Inputs $inp -End "$($pf['px'])$($v['end'])" -Want (@('OK   deny 확인') + $want) -Left (@($pf['tail']).Count) -ClipFirst -NoValues -Judge:(SEq $bk 'R') -Post $post }
    else {
      $post = [scriptblock]::Create("Check '정책 되읽기 eso-platform 1 · default 1(통과 뒤 경로 판정)' ((Ev-Count 'vault:policy-read:$POLICY_PATH') -eq 1 -and (Ev-Count 'vault:policy-read:$DEFAULT_PATH') -eq 1 -and (Ev-First 'vault:meta-get') -ge 0)")
      Run-Case -Id "DF-$bk-$($v['k'])" -Desc "default 정책 — $($v['d'])" -Block $pf['b'] -Group 'DF' -Setup $s1 -Inputs $inp -End $pf['ok'] -Want @('OK   deny 확인', 'OK   default 정책 확인') -ClipFirst -Judge:(SEq $bk 'R') -Post $post } } }

# ---------------------------------------------------------------- R(판정 · 쓰기 0 · 값 · 해시 미출력 · 경로마다 따로)
function CaseR { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [string[]]$Inputs = @($ROOT), [int]$Left = 0, [hashtable]$Env = @{})
  Run-Case -Id $Id -Desc $Desc -Block 'R' -Setup $Setup -Inputs $Inputs -End $End -Want $Want -NotWant $NotWant -Post $Post -Left $Left -Env $Env -Judge -ClipFirst -NoValues }
$rOne = { Check '보안 입력 = root 토큰 1회(값 입력 0) · 정책 되읽기 eso-platform 1 · default 1 · metadata 경로마다 1' ((Ev-Count 'read:secure') -eq 1 -and (Ev-Count "vault:policy-read:$POLICY_PATH") -eq 1 -and (Ev-Count "vault:policy-read:$DEFAULT_PATH") -eq 1 -and (Ev-Count "vault:meta-get:$KI") -eq 1 -and (Ev-Count "vault:meta-get:$KA") -eq 1) }
CaseR 'R-01' '두 경로 absent → r1gx=iac=absent alerting=absent · kv get 0' { } $R_ABSENT @('OK   deny 확인', "JUDGE $KI — absent", "JUDGE $KA — absent") -Post { & $rOne; Check 'absent 는 데이터를 읽지 않는다(kv get 0)' ((Ev-First 'vault:kv-get') -lt 0) }
CaseR 'R-02' 'iac present v1 · alerting absent → iac=present(keys=token, version=1) · 값 · 해시 미출력' { Seed-Kv $C $KI (DI) 1 } 'r1gx=iac=present(keys=token, version=1) alerting=absent' -Post { & $rOne; Check 'kv get = iac 1회(키 이름만)' ((Ev-Count "vault:kv-get:$KI") -eq 1 -and (Ev-Count "vault:kv-get:$KA") -eq 0) }
CaseR 'R-03' '두 경로 present(iac v1 · alerting v3) → 두 칸 present' { Seed-Kv $C $KI (DI) 1; Seed-Kv $C $KA (DA) 3 } 'r1gx=iac=present(keys=token, version=1) alerting=present(keys=discord_webhook_url, version=3)' -Post $rOne
CaseR 'R-04' 'iac dead(현재 판 삭제 예약) → STOP iac=dead(version=1) · alerting 도 판정한다' { Seed-Kv $C $KI (DI) 1 '2026-12-15T00:00:00Z' } 'r1gx=STOP iac=dead(version=1) alerting=absent' -Post { & $rOne; Check 'dead 는 데이터를 읽지 않는다' ((Ev-First 'vault:kv-get') -lt 0) }
CaseR 'R-05' 'alerting dead(현재 판 파기 v2) · iac present v1 → STOP iac=present(…) alerting=dead(version=2)' { Seed-Kv $C $KI (DI) 1; Seed-Kv $C $KA (DA) 2 '' $true } 'r1gx=STOP iac=present(keys=token, version=1) alerting=dead(version=2)'
CaseR 'R-06' 'iac dead(current_version 0 — 메타데이터만) → STOP iac=dead(version=0)' { Seed-Kv $C $KI (DI) 0 } 'r1gx=STOP iac=dead(version=0) alerting=absent'
CaseR 'R-07' 'iac 키 둘(token + 여분) → STOP iac=present-unexpected · 여분 이름 미출력' { $m = DI; $m['zz_note_x'] = 'zr07-x7q2-k9m4-p3v6'; Seed-Kv $C $KI $m 1 } 'r1gx=STOP iac=present-unexpected alerting=absent' @('여분 1개', '모자람: 없음') @('zz_note_x')
CaseR 'R-08' 'alerting 키 이름이 다르다(zz_hook) → STOP alerting=present-unexpected · 모자람 이름만' { Seed-Kv $C $KA (KvD 'zz_hook' $VAL['discord_webhook_url']) 1 } 'r1gx=STOP iac=absent alerting=present-unexpected' @('모자람: discord_webhook_url', '여분 1개') @('zz_hook')
CaseR 'R-09' 'alerting metadata 403 → STOP alerting=read-error(metadata) · 재시도 0 · iac 판정은 한다' { $C['F']['metaErr@alerting'] = $true } 'r1gx=STOP iac=absent alerting=read-error(metadata)' -Post $rOne
CaseR 'R-10' 'iac present 인데 kv get 403 → STOP iac=read-error(kv-get)' { Seed-Kv $C $KI (DI) 1; $C['F']['getErr@iac'] = $true } 'r1gx=STOP iac=read-error(kv-get) alerting=absent'
CaseR 'R-11' 'iac 의 data.data 가 객체 아님 → STOP iac=read-error(kv-get)' { Seed-Kv $C $KI (DI) 1; $C['F']['getShape@iac'] = 'array' } 'r1gx=STOP iac=read-error(kv-get) alerting=absent'
CaseR 'R-12' 'alerting metadata 응답 해석 불가 → STOP alerting=read-error(metadata)' { $C['F']['metaGarbage@alerting'] = $true } 'r1gx=STOP iac=absent alerting=read-error(metadata)'
CaseR 'R-13' 'Vault 한 번 닿지 않음 → 5 s 뒤 다시 → 진행' { $C['statusSeq'] = @('down') } $R_ABSENT -Post { Check 'status 2회' ((Ev-Count 'vault:status') -eq 2) }
CaseR 'R-14' 'status 응답에 제어열(server 판) → 화면 제어 문자 0 · 진행' { $C['F']['status'] = 'ctrl' } $R_ABSENT
CaseR 'R-15' 'VAULT_ADDR=http://127.0.0.1:18200 이 미리 있다 → 진행 · 블록이 지우지 않는다(창의 것)' { } $R_ABSENT -Env @{ VAULT_ADDR = 'http://127.0.0.1:18200' }
CaseR 'R-16' '두 경로 모두 STOP(iac dead · alerting 키 어긋남) → 두 칸 모두 낸다' { Seed-Kv $C $KI (DI) 1 '2026-12-15T00:00:00Z'; Seed-Kv $C $KA (KvD 'zz_hook' 'zr16-hook-q8w2') 1 } 'r1gx=STOP iac=dead(version=1) alerting=present-unexpected' @() @('zz_hook')
CaseR 'R-17' '옆 경로 kv/platform/grafana-cloud(T098 키 일곱) present · 두 경로 absent → 진행 · 옆 경로 호출 0 · 그대로' { Seed-Kv $C $SIBLING ([ordered]@{ token = $GLC; metrics_url = 'https://prometheus-prod-01-prod-mock.grafana.net/api/prom/push' }) 1 } $R_ABSENT -Post { Check '옆 경로 kv 그대로(v1)' ((Kv-Cur $SIBLING).cur -eq 1) }
CaseR 'R-18' 'iac present 인데 token 값이 문자열 아님 → R 은 키 이름만 본다(present — 값 꼴은 W 가 본다)' { Seed-Kv $C $KI (KvD 'token' 12345) 1 } 'r1gx=iac=present(keys=token, version=1) alerting=absent'

# ---------------------------------------------------------------- W(쓰기 — 가드 → 도달 · 신원 → root → deny → 경로별 판정 → 값 둘 → 대조 → seed → 경로마다 put -cas=0 → 되읽기)
function CaseW { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [string[]]$Inputs = $WIN, [int]$Left = 0, [string[]]$Words = @('seed'), [hashtable]$Env = @{}, [switch]$NoValues)
  Run-Case -Id $Id -Desc $Desc -Block 'W' -Setup $Setup -Inputs $Inputs -End $End -Want $Want -NotWant $NotWant -Post $Post -Left $Left -Words $Words -Env $Env -ClipFirst -NoValues:$NoValues }
$wPrompts = {
  $pr = @($global:R['prompts'])
  Check '프롬프트 차례 = root 토큰 → token → discord_webhook_url(값은 deny 확인 · 경로 판정 뒤)' ($pr.Count -ge 3 -and ([string]$pr[0]).StartsWith('root 토큰', [StringComparison]::Ordinal) -and ([string]$pr[1]).StartsWith($PROMPT_HEAD['token'], [StringComparison]::Ordinal) -and ([string]$pr[2]).StartsWith($PROMPT_HEAD['discord_webhook_url'], [StringComparison]::Ordinal))
  # 보정 2026-12-17: 값 프롬프트가 무엇을 붙이는지 말한다(token = 역할 Admin 서비스 계정 토큰 · glsa_ · Viewer 계정 · Vault root 토큰이 아님 / webhook = Discord 채널 webhook URL · 경로)
  $pmiss = @(); if ($pr.Count -ge 3) { for ($i = 1; $i -le 2; $i++) { $pk0 = $VKEYS[$i - 1]; foreach ($f in @($PROMPT_NEED[$pk0])) { if (-not ([string]$pr[$i]).Contains($f)) { $pmiss += "${pk0}: $f" } } } }
  Check '값 프롬프트 글자 — token = Grafana 스택 서비스 계정 토큰(역할 Admin · glsa_ · Viewer joshuatech-grafana-viewer 아님 · Vault root 토큰 아님) · discord_webhook_url = Discord 채널 webhook URL · 경로' ($pr.Count -ge 3 -and $pmiss.Count -eq 0) (Short ($pmiss -join ' | ') 160) }
$wGood = {
  & $wPrompts
  $pu = Puts
  Check 'put 2회(iac → alerting) · 경로마다 -cas=0 · stdin(-) · 보낸 키 = 그 하나' ($pu.Count -eq 2 -and (SEq $pu[0]['path'] $KI) -and (SEq $pu[1]['path'] $KA) -and (PutOk $KI 'token') -and (PutOk $KA 'discord_webhook_url'))
  Check 'kv v1 = 입력 그대로(JSON stdin 왕복 · 경로마다 키 하나)' ((KvIs $KI 'token' $VAL['token']) -and (KvIs $KA 'discord_webhook_url' $VAL['discord_webhook_url']))
  Check 'argv = kv put -cas=0 <경로> -(값 0)' ((@($global:R['argv']) -ccontains "kv put -cas=0 $KI -") -and (@($global:R['argv']) -ccontains "kv put -cas=0 $KA -")) }
$wNoWrite = { Check 'put 0 · seed 정지점 0' ((Puts).Count -eq 0 -and (Ev-First 'read:plain') -lt 0) }
CaseW 'W-01' '두 경로 absent → deny 확인 → 판정 → 값 둘 → seed → put -cas=0 둘(JSON stdin) → 되읽기 일치 → PASS' { } $W_PASS @('OK   값 2', 'OK   deny 확인', "cluster_name = $CLUSTER", "PLAN $KI · $KA") -Post $wGood
CaseW 'W-02' 'iac present-same v1 · alerting absent(부분 재실행) → PASS iac=present-same(version=1) alerting=seeded(v1) · put = alerting 만' { Seed-Kv $C $KI (DI) 1 } 'w1gx=PASS iac=present-same(version=1) alerting=seeded(v1) readback=match' @("SAME $KI") -Post { & $wPrompts; Check 'put 1회 = alerting · iac 그대로 v1' ((Puts).Count -eq 1 -and (PutOk $KA 'discord_webhook_url') -and (KvIs $KI 'token' $VAL['token']) -and (KvIs $KA 'discord_webhook_url' $VAL['discord_webhook_url'])) }
CaseW 'W-03' 'iac absent · alerting present-same v2 → PASS iac=seeded(v1) alerting=present-same(version=2)' { Seed-Kv $C $KA (DA) 2 } 'w1gx=PASS iac=seeded(v1) alerting=present-same(version=2) readback=match' -Post { Check 'put 1회 = iac 만 · alerting 그대로 v2' ((Puts).Count -eq 1 -and (PutOk $KI 'token') -and (KvIs $KA 'discord_webhook_url' $VAL['discord_webhook_url'] 2)) }
CaseW 'W-04' '두 경로 present-same(v1 · v1) → SKIP · 쓰기 0 · seed 정지점 없음' { Seed-Kv $C $KI (DI) 1; Seed-Kv $C $KA (DA) 1 } $W_SKIP11 @('SKIP 두 경로 모두') -Left 1 -Post { & $wPrompts; & $wNoWrite }
CaseW 'W-05' 'iac present-different · alerting absent → STOP iac=present-different alerting=absent · 쓰기 0(다른 경로도 쓰지 않는다)' { Seed-Kv $C $KI (DI $VAL2['token']) 1 } 'w1gx=STOP iac=present-different alerting=absent' @("DIFF $KI") -Left 1 -Post { & $wNoWrite; Check 'kv iac = 그 값 그대로 · alerting 없음' ((KvIs $KI 'token' $VAL2['token']) -and $null -eq (Kv-Cur $KA)) }
CaseW 'W-06' 'iac present-same · alerting present-different → STOP iac=present-same(version=1) alerting=present-different' { Seed-Kv $C $KI (DI) 1; Seed-Kv $C $KA (DA $VAL2['discord_webhook_url']) 1 } 'w1gx=STOP iac=present-same(version=1) alerting=present-different' -Left 1 -Post $wNoWrite
CaseW 'W-07' 'iac 키 어긋남(여분) → STOP iac=present-unexpected · 값 프롬프트 0' { $m = DI; $m['zz_note_x'] = 'zw07-x7q2-k9m4-p3v6'; Seed-Kv $C $KI $m 1 } 'w1gx=STOP iac=present-unexpected alerting=absent' @('값은 묻지 않았다') @('zz_note_x') -Left 3 -NoValues -Post $wNoWrite
CaseW 'W-08' 'iac token 값이 문자열 아님(수) → STOP iac=present-unexpected · 값 프롬프트 0' { Seed-Kv $C $KI (KvD 'token' 12345) 1 } 'w1gx=STOP iac=present-unexpected alerting=absent' @('문자열') -Left 3 -NoValues -Post $wNoWrite
CaseW 'W-09' 'iac dead(현재 판 파기) → STOP iac=dead(version=1) · 값 프롬프트 0 · kv get 0' { Seed-Kv $C $KI (DI) 1 '' $true } 'w1gx=STOP iac=dead(version=1) alerting=absent' -Left 3 -NoValues -Post { & $wNoWrite; Check 'kv get 0' ((Ev-First 'vault:kv-get') -lt 0) }
CaseW 'W-10' 'iac present · alerting dead(삭제 예약 v2) → STOP iac=present(keys=token, version=1) alerting=dead(version=2)(대조 전)' { Seed-Kv $C $KI (DI) 1; Seed-Kv $C $KA (DA) 2 '2026-12-15T00:00:00Z' } 'w1gx=STOP iac=present(keys=token, version=1) alerting=dead(version=2)' -Left 3 -NoValues -Post $wNoWrite
CaseW 'W-11' '정지점 오타(SEED) → STOP aborted(seed) · 쓰기 0' { } 'w1gx=STOP aborted(seed)' -Inputs (WIn -Tail @('SEED')) -Words @('SEED') -Post { Check 'put 0 · kv 없음' ((Puts).Count -eq 0 -and $null -eq (Kv-Cur $KI) -and $null -eq (Kv-Cur $KA)) }
CaseW 'W-12' 'iac CAS 거부 · 재판정 v1 · 되읽기 = 다른 기록자 → STOP iac=cas-rejected alerting=absent · alerting 쓰지 않음' { $C['F']['put@iac'] = 'cas' } 'w1gx=STOP iac=cas-rejected alerting=absent' @('다른 기록자') @('이 실행의 값이다') -Post { Check 'put 1회(iac) · kv iac = 경합 값 · CAS 문구가 있어도 재판정(iac metadata 2) · 되읽기 1 · alerting 없음' ((Puts).Count -eq 1 -and (KvIs $KI 'token' $VALR['token']) -and (Ev-Count "vault:meta-get:$KI") -eq 2 -and (Ev-Count "vault:kv-get:$KI") -eq 1 -and $null -eq (Kv-Cur $KA)) }
CaseW 'W-13' 'iac CAS 거부인데 v1 = 이 실행의 값 → STOP iac=cas-rejected(own-values) · 다음 = W 다시' { $C['F']['put@iac'] = 'commitCas' } 'w1gx=STOP iac=cas-rejected(own-values) alerting=absent' @('이 실행의 값이다', '이 W 를 새 창 D 에서 다시') @('다른 기록자') -Post { Check 'put 1회 · kv iac v1 = 입력 그대로 · 재판정 2 · 되읽기 1' ((Puts).Count -eq 1 -and (KvIs $KI 'token' $VAL['token']) -and (Ev-Count "vault:meta-get:$KI") -eq 2 -and (Ev-Count "vault:kv-get:$KI") -eq 1) }
CaseW 'W-14' 'iac CAS 거부인데 재판정 absent → STOP iac=cas-rejected(FAIL 로 단정하지 않는다)' { $C['F']['put@iac'] = 'casPhantom' } 'w1gx=STOP iac=cas-rejected alerting=absent' @('확인할 수 없다') -Post { Check 'put 1회 · kv 없음 · 재판정 2' ((Puts).Count -eq 1 -and $null -eq (Kv-Cur $KI) -and (Ev-Count "vault:meta-get:$KI") -eq 2) }
CaseW 'W-15' 'iac CAS 거부 · 재판정 metadata 실패 → STOP iac=cas-rejected · 되읽기 0' { $C['F']['put@iac'] = 'cas'; $C['F']['metaErrAfter@iac'] = 1 } 'w1gx=STOP iac=cas-rejected alerting=absent' @('확인할 수 없다') -Post { Check 'put 1회 · 재판정 1회 더(= 2) · 되읽기 0' ((Puts).Count -eq 1 -and (Ev-Count "vault:meta-get:$KI") -eq 2 -and (Ev-Count 'vault:kv-get') -eq 0) }
CaseW 'W-16' 'iac put 403 · 재판정 absent → FAIL iac=put-rejected(not-written) alerting=absent(다시 돌려도 된다)' { $C['F']['put@iac'] = 'fail' } 'w1gx=FAIL iac=put-rejected(not-written) alerting=absent' -Post { Check 'put 1회 · kv 없음' ((Puts).Count -eq 1 -and $null -eq (Kv-Cur $KI) -and $null -eq (Kv-Cur $KA)) }
CaseW 'W-17' 'iac put 응답 유실 · 재판정 v1 · 되읽기 일치 → PASS iac=seeded(v1, response-lost)' { $C['F']['put@iac'] = 'lost' } 'w1gx=PASS iac=seeded(v1, response-lost) alerting=seeded(v1) readback=match' -Post { Check 'put 2회(재시도 0)' ((Puts).Count -eq 2) }
CaseW 'W-18' 'alerting put 첫 요청 기록 뒤 응답 유실(실물 CLI 모형 — VAULT_MAX_RETRIES=0 이면 다시 보내지 않는다) → PASS alerting=seeded(v1, response-lost)' { $C['F']['put@alerting'] = 'retryLost' } 'w1gx=PASS iac=seeded(v1) alerting=seeded(v1, response-lost) readback=match' -Post { Check 'put 2회 · CLI 재전송 0(mock:cli-resend 없음) · kv 입력 그대로' ((Puts).Count -eq 2 -and (Ev-First 'mock:cli-resend') -lt 0 -and (KvIs $KA 'discord_webhook_url' $VAL['discord_webhook_url'])) }
CaseW 'W-19' 'iac put 응답 유실 · 재판정 v1 · 되읽기 다름(다른 기록자) → STOP iac=race' { $C['F']['put@iac'] = 'raceSilent' } 'w1gx=STOP iac=race alerting=absent' -Post { Check 'put 1회 · kv iac = 경합 값 그대로' ((Puts).Count -eq 1 -and (KvIs $KI 'token' $VALR['token'])) }
CaseW 'W-20' 'iac put 응답 유실 · 재판정 v2 → STOP iac=unconfirmed' { $C['F']['put@iac'] = 'weird' } 'w1gx=STOP iac=unconfirmed alerting=absent'
CaseW 'W-21' 'iac put 뒤 되읽기 실패(exit 2) → STOP iac=readback-unread · 지우지 않는다 · alerting 쓰지 않음' { $C['F']['tamper@iac'] = 'rbfail' } 'w1gx=STOP iac=readback-unread alerting=absent' @('되읽기 실패(exit=2)') -Post { Check 'put 1회 · kv iac v1 그대로' ((Puts).Count -eq 1 -and (Kv-Cur $KI).cur -eq 1) }
CaseW 'W-22' 'alerting put 뒤 되읽기 data.data 없음 → STOP iac=seeded(v1) alerting=readback-unread' { $C['F']['tamper@alerting'] = 'rbnodata' } 'w1gx=STOP iac=seeded(v1) alerting=readback-unread' @('해석하지 못했다')
CaseW 'W-23' 'iac 되읽기 metadata.version 2 → STOP iac=readback(version)' { $C['F']['tamper@iac'] = 'rbver' } 'w1gx=STOP iac=readback(version) alerting=absent'
CaseW 'W-24' 'alerting 되읽기 키 둘 → STOP iac=seeded(v1) alerting=readback(keys)' { $C['F']['tamper@alerting'] = 'extraKey' } 'w1gx=STOP iac=seeded(v1) alerting=readback(keys)'
CaseW 'W-25' 'iac 되읽기 token 해시 다름 → STOP iac=readback(hash) · 키 이름만' { $C['F']['tamper@iac'] = 'value' } 'w1gx=STOP iac=readback(hash) alerting=absent' @('해시 불일치(token')
CaseW 'W-26' '판정 alerting metadata 403 → STOP iac=absent alerting=read-error(metadata) · 값 프롬프트 0' { $C['F']['metaErr@alerting'] = $true } 'w1gx=STOP iac=absent alerting=read-error(metadata)' -Left 3 -NoValues -Post $wNoWrite
CaseW 'W-27' 'iac present 인데 kv get 403 → STOP iac=read-error(kv-get) · 값 프롬프트 0' { Seed-Kv $C $KI (DI) 1; $C['F']['getErr@iac'] = $true } 'w1gx=STOP iac=read-error(kv-get) alerting=absent' -Left 3 -NoValues -Post $wNoWrite
CaseW 'W-28' 'iac 쓴 뒤 alerting put 403 → FAIL iac=seeded(v1) alerting=put-rejected(not-written)' { $C['F']['put@alerting'] = 'fail' } 'w1gx=FAIL iac=seeded(v1) alerting=put-rejected(not-written)' -Post { Check 'put 2회 · iac v1 = 입력 · alerting 없음' ((Puts).Count -eq 2 -and (KvIs $KI 'token' $VAL['token']) -and $null -eq (Kv-Cur $KA)) }
CaseW 'W-29' '값 앞뒤 공백 → 다듬어 받는다(저장 값 = 다듬은 값 · PASS)' { } $W_PASS -Inputs (WIn -Over @{ token = ('  ' + $VAL['token'] + ' '); discord_webhook_url = (' ' + $VAL['discord_webhook_url'] + '  ') }) -Post $wGood
CaseW 'W-30' 'finally 정리 차례(VAULT_TOKEN → VAULT_ADDR → 클립보드 비움 → 끝 줄) · VAULT_MAX_RETRIES 는 put 마다 바로 뒤에 지운다' { } $W_PASS -Post {
  $it = Ev-Last 'env:remove:VAULT_TOKEN'; $ia = Ev-Last 'env:remove:VAULT_ADDR'; $ic = Ev-Last 'clip:set:null'; $iv = Ev-Last 'vault:'
  Check 'VAULT_TOKEN 제거 → VAULT_ADDR 제거 → 클립보드 비움 · 모두 마지막 vault 호출 뒤' ($iv -ge 0 -and $it -gt $iv -and $ia -gt $it -and $ic -gt $ia) "vault $iv · token $it · addr $ia · clip $ic"
  $ev = @(Ev); $okR = (Ev-Count 'env:remove:VAULT_MAX_RETRIES') -eq 2
  for ($i = 0; $i -lt $ev.Count -and $okR; $i++) { if ($ev[$i].StartsWith('vault:put:', [StringComparison]::Ordinal)) { $okR = ($i + 1 -lt $ev.Count) -and (SEq $ev[$i + 1] 'env:remove:VAULT_MAX_RETRIES') } }
  Check 'VAULT_MAX_RETRIES 제거 = put 마다 바로 다음 사건(되읽기 · 재판정보다 먼저) · 2회' $okR }
CaseW 'W-31' 'iac put 비 0(CAS 문구 없음) · 재판정 metadata 실패 → STOP iac=unconfirmed' { $C['F']['put@iac'] = 'raceSilent'; $C['F']['metaErrAfter@iac'] = 1 } 'w1gx=STOP iac=unconfirmed alerting=absent'
CaseW 'W-32' '옆 경로 kv/platform/grafana-cloud(T098) present · 두 경로 absent → PASS · 옆 경로 호출 0 · 그대로' { Seed-Kv $C $SIBLING ([ordered]@{ token = $GLC; metrics_url = 'https://prometheus-prod-01-prod-mock.grafana.net/api/prom/push' }) 1 } $W_PASS -Post { & $wGood; Check '옆 경로 kv 그대로(v1 · 키 둘)' ((Kv-Cur $SIBLING).cur -eq 1 -and @((Kv-Cur $SIBLING).data.Keys).Count -eq 2) }
CaseW 'W-33' 'iac dead(current_version 0) → STOP iac=dead(version=0) · 값 프롬프트 0' { Seed-Kv $C $KI (DI) 0 } 'w1gx=STOP iac=dead(version=0) alerting=absent' -Left 3 -NoValues -Post $wNoWrite
CaseW 'W-34' 'iac present-same v3 · alerting absent → PASS iac=present-same(version=3) alerting=seeded(v1)' { Seed-Kv $C $KI (DI) 3 } 'w1gx=PASS iac=present-same(version=3) alerting=seeded(v1) readback=match'
CaseW 'W-35' '정책 되읽기에 다른 정책 줄이 더 있어도(access deny 셋째 쌍 등) grafana-cloud 줄만 맞으면 진행' { $C['policyText'] = (Pol (@($POL_LINES) + @('path "kv/data/platform/zz-other/*" { capabilities = ["deny"] }'))) } $W_PASS -Post $wGood

# ---------------------------------------------------------------- W-V: 값 단계(꼴 · 서로 다름 · 붙여 넣기 사고 — 그 칸에서 멈춤 · 입력 뒤 Vault 0 · 쓰기 0)
function CaseV { param([string]$Id, [string]$Desc, [int]$Upto, [hashtable]$Over, [string]$End, [string[]]$Want = @(), [string[]]$NotWant = @())
  $n = 1 + $Upto
  $post = [scriptblock]::Create("Check '보안 입력 = $n(root + 값 $Upto — 그 칸에서 멈춤)' ((Ev-Count 'read:secure') -eq $n); Check 'put 0 · seed 정지점 0 · 첫 값 입력 뒤 vault 호출 0' ((Puts).Count -eq 0 -and (Ev-First 'read:plain') -lt 0 -and (Ev-First 'vault:' (Ev-Nth 'read:secure' 2)) -lt 0)")
  Run-Case -Id $Id -Desc $Desc -Block 'W' -Group 'WV' -Inputs (WIn -Over $Over -Upto $Upto -Tail @()) -End $End -Want $Want -NotWant $NotWant -ClipFirst -Post $post }
$TK = [string]$VAL['token']; $HK = [string]$VAL['discord_webhook_url']
$HK_ID = [regex]::Match($HK, '/webhooks/([0-9]+)/').Groups[1].Value
$HK_TOK = [regex]::Match($HK, '/webhooks/[0-9]+/(.+)\z').Groups[1].Value
CaseV 'W-V-empty-token' 'token 빈 입력 → STOP input-empty(token)' 1 @{ token = '' } 'w1gx=STOP input-empty(token)'
CaseV 'W-V-empty-hook' 'discord_webhook_url 빈 입력 → STOP input-empty(discord_webhook_url)' 2 @{ discord_webhook_url = '' } 'w1gx=STOP input-empty(discord_webhook_url)'
CaseV 'W-V-hvs-token' 'hvs.(Vault 토큰)를 token 칸에 → STOP vault-token-pasted(token)' 1 @{ token = $WRONG } 'w1gx=STOP vault-token-pasted(token)'
CaseV 'W-V-hvs-hook' 'root 토큰(hvs.)을 webhook 칸에 → STOP vault-token-pasted(discord_webhook_url)' 2 @{ discord_webhook_url = $ROOT } 'w1gx=STOP vault-token-pasted(discord_webhook_url)'
CaseV 'W-V-glc-token' 'glc_(Access Policy — T098 몫)를 token 칸에 → STOP access-policy-token(token)' 1 @{ token = $GLC } 'w1gx=STOP access-policy-token(token)' @('glc_')
CaseV 'W-V-glc-hook' 'glc_ 를 webhook 칸에 → STOP access-policy-token(discord_webhook_url)' 2 @{ discord_webhook_url = $GLC } 'w1gx=STOP access-policy-token(discord_webhook_url)'
CaseV 'W-V-charset-space' 'token 가운데 공백 → STOP charset(token)' 1 @{ token = ($TK.Substring(0, 20) + ' ' + $TK.Substring(20)) } 'w1gx=STOP charset(token)'
CaseV 'W-V-charset-tab' 'webhook 가운데 TAB → STOP charset(discord_webhook_url)' 2 @{ discord_webhook_url = ($HK.Substring(0, 40) + [char]9 + $HK.Substring(40)) } 'w1gx=STOP charset(discord_webhook_url)'
CaseV 'W-V-charset-fullwidth' 'token 에 전각 글자(ASCII 밖) → STOP charset(token)' 1 @{ token = ($TK.Substring(0, 10) + [string][char]0xFF21 + $TK.Substring(11)) } 'w1gx=STOP charset(token)'
CaseV 'W-V-charset-bom' 'webhook 앞 U+FEFF(Trim 이 지우지 않는 글자) → STOP charset(discord_webhook_url)' 2 @{ discord_webhook_url = ([string][char]0xFEFF + $HK) } 'w1gx=STOP charset(discord_webhook_url)'
CaseV 'W-V-charset-long' 'token 1025자 → STOP charset(token)' 1 @{ token = ($TK + ('x' * (1025 - $TK.Length))) } 'w1gx=STOP charset(token)'
CaseV 'W-V-tok-noprefix' 'token 접두 glsa_ 없음 → STOP shape(token)' 1 @{ token = $TK.Substring(5) } 'w1gx=STOP shape(token)'
CaseV 'W-V-tok-upper' 'token 접두가 대문자 GLSA_(대소문자 구분 — -cnotmatch) → STOP shape(token)' 1 @{ token = ('GLSA_' + $TK.Substring(5)) } 'w1gx=STOP shape(token)'
CaseV 'W-V-tok-hexupper' 'token 검사 합 16진이 대문자 → STOP shape(token)' 1 @{ token = ($TK.Substring(0, $TK.Length - 8) + $TK.Substring($TK.Length - 8).ToUpperInvariant().Replace('0', 'A').Replace('1', 'B')) } 'w1gx=STOP shape(token)'
CaseV 'W-V-tok-short' 'token 본문 31자 → STOP shape(token)' 1 @{ token = ($TK.Substring(0, 36) + $TK.Substring(37)) } 'w1gx=STOP shape(token)'
CaseV 'W-V-tok-long' 'token 본문 33자 → STOP shape(token)' 1 @{ token = ($TK.Substring(0, 37) + 'Q' + $TK.Substring(37)) } 'w1gx=STOP shape(token)'
CaseV 'W-V-tok-nock' 'token 검사 합(_ + 16진 8) 없음 → STOP shape(token)' 1 @{ token = $TK.Substring(0, 37) } 'w1gx=STOP shape(token)'
CaseV 'W-V-tok-lead' 'token 앞에 글자 하나(앵커 \A) → STOP shape(token)' 1 @{ token = ('x' + $TK) } 'w1gx=STOP shape(token)'
CaseV 'W-V-tok-trail' 'token 뒤에 글자 하나(앵커 \z) → STOP shape(token)' 1 @{ token = ($TK + 'x') } 'w1gx=STOP shape(token)'
CaseV 'W-V-tok-nonhex' 'token 검사 합에 16진 밖 글자(g) → STOP shape(token)' 1 @{ token = ($TK.Substring(0, $TK.Length - 1) + 'g') } 'w1gx=STOP shape(token)'
CaseV 'W-V-tok-sep' 'token 검사 합 앞 구분이 - → STOP shape(token)' 1 @{ token = ($TK.Substring(0, 37) + '-' + $TK.Substring(38)) } 'w1gx=STOP shape(token)'
# 글자 셋 고정(보정 2026-12-17): 길이 · 자리 수는 그대로 두고 글자 하나만 셋 밖으로 — 정규식 글자 셋을 넓히면(변이 mW-shape-tok-charset · -hook-idchar · -hook-hostdot)
#   정적 $shape = $RE 단언만이 아니라 이 런타임 사례도 빨개진다
$TK_US = $TK.Substring(0, 20) + '_' + $TK.Substring(21)
$HK_ID_A = $HK_ID.Substring(0, 9) + 'a' + $HK_ID.Substring(10)
if ($TK_US.Length -ne $TK.Length -or $TK_US.Substring(5, 32) -cnotmatch '\A[A-Za-z0-9]{15}_[A-Za-z0-9]{16}\z' -or $HK_ID_A.Length -ne $HK_ID.Length -or $HK_ID_A -cnotmatch '\A[0-9]{9}a[0-9]+\z' -or -not $HK.Contains('//discord.com/')) { throw '하네스 결함: 글자 셋 고정 사례 값의 길이 · 자리가 기대와 다르다' }
CaseV 'W-V-tok-underscore' 'token 본문 32자 가운데 _(길이 같음 · 영숫자 밖 — 글자 셋 고정) → STOP shape(token)' 1 @{ token = $TK_US } 'w1gx=STOP shape(token)'
CaseV 'W-V-hook-http' 'webhook http:// → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = $HK.Replace('https://', 'http://') } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-discordapp' 'webhook 호스트 discordapp.com(옛 호스트) → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = $HK.Replace('//discord.com/', '//discordapp.com/') } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-ptb' 'webhook 호스트 ptb.discord.com → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = $HK.Replace('//discord.com/', '//ptb.discord.com/') } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-canary' 'webhook 호스트 canary.discord.com → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = $HK.Replace('//discord.com/', '//canary.discord.com/') } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-v10' 'webhook 경로에 판(/api/v10/webhooks/) → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = $HK.Replace('/api/webhooks/', '/api/v10/webhooks/') } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-query' 'webhook 끝 쿼리(?wait=true) → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = ($HK + '?wait=true') } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-slash' 'webhook 끝 /(앵커 \z) → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = ($HK + '/') } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-suffix' 'webhook 끝 /slack(호환 엔드포인트) → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = ($HK + '/slack') } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-id16' 'webhook id 16자리 → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = $HK.Replace("/$HK_ID/", '/' + $HK_ID.Substring(0, 16) + '/') } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-id21' 'webhook id 21자리 → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = $HK.Replace("/$HK_ID/", '/' + $HK_ID + '12/') } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-tok59' 'webhook 토큰 59자 → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = $HK.Replace("/$HK_TOK", '/' + $HK_TOK.Substring(0, 59)) } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-tok81' 'webhook 토큰 81자 → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = ($HK + ('k' * (81 - $HK_TOK.Length))) } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-tokdot' 'webhook 토큰에 . → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = ($HK.Substring(0, $HK.Length - 5) + '.' + $HK.Substring($HK.Length - 4)) } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-upper' 'webhook 호스트 대문자 Discord.com(대소문자 구분 — -cnotmatch) → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = $HK.Replace('//discord.com/', '//Discord.com/') } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-lead' 'webhook 앞에 글자 하나(앵커 \A) → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = ('x' + $HK) } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-id-letter' 'webhook id 가운데 글자 하나(자리 수 같음 · 숫자 밖 — 글자 셋 고정) → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = $HK.Replace("/$HK_ID/", "/$HK_ID_A/") } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-hook-host-dot' 'webhook 호스트 discordXcom(점 자리에 다른 글자 — 정규식의 \. 고정) → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = $HK.Replace('//discord.com/', '//discordXcom/') } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-cross-hook-in-token' 'webhook URL 을 token 칸에(칸 바꿔 붙이기) → STOP shape(token)' 1 @{ token = $HK } 'w1gx=STOP shape(token)'
CaseV 'W-V-cross-token-in-hook' '다른 서비스 계정 토큰(glsa_)을 webhook 칸에 → STOP shape(discord_webhook_url)' 2 @{ discord_webhook_url = [string]$VALX['token'] } 'w1gx=STOP shape(discord_webhook_url)'
CaseV 'W-V-dup' '같은 클립보드를 두 번(token 을 webhook 칸에 또) → STOP duplicate(token,discord_webhook_url)(꼴보다 먼저)' 2 @{ discord_webhook_url = $TK } 'w1gx=STOP duplicate(token,discord_webhook_url)'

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
$R_I1 = 'r1gx=iac=present(keys=token, version=1) alerting=absent'
Run-Scenario 'SC-01' '정상 차례: R absent → W PASS → R present v1 둘 → W 다시 = SKIP' @(
  @{ b = 'R'; in = @($ROOT); end = $R_ABSENT }
  @{ b = 'W'; in = $WIN; end = $W_PASS; post = $wGood }
  @{ b = 'R'; in = @($ROOT); end = $R_PRESENT11 }
  @{ b = 'W'; in = (WIn -Tail @()); end = $W_SKIP11; post = { Check 'put 0(재실행은 쓰지 않는다)' ((Puts).Count -eq 0) } } )
Run-Scenario 'SC-02' '값 꼴 STOP 은 아무것도 쓰지 않는다: R absent → W STOP shape(discord_webhook_url) → R absent' @(
  @{ b = 'R'; in = @($ROOT); end = $R_ABSENT }
  @{ b = 'W'; in = (WIn -Over @{ discord_webhook_url = ($HK + '/') } -Tail @()); end = 'w1gx=STOP shape(discord_webhook_url)'; post = { Check 'put 0' ((Puts).Count -eq 0) } }
  @{ b = 'R'; in = @($ROOT); end = $R_ABSENT } )
Run-Scenario 'SC-03' '다른 값으로 다시 시드하려 하면 멈춘다: R → W PASS → W(token 다름) STOP iac=present-different → R present v1 둘' @(
  @{ b = 'R'; in = @($ROOT); end = $R_ABSENT }
  @{ b = 'W'; in = $WIN; end = $W_PASS }
  @{ b = 'W'; in = (WIn -Over @{ token = $VAL2['token'] } -Tail @()); end = 'w1gx=STOP iac=present-different alerting=present-same(version=1)'; post = { Check 'put 0 · kv iac = 첫 값 그대로' ((Puts).Count -eq 0 -and (KvIs $KI 'token' $VAL['token'])) } }
  @{ b = 'R'; in = @($ROOT); end = $R_PRESENT11 } )
Run-Scenario 'SC-04' '부분 재실행: R → W FAIL(alerting put 거부) → R iac present · alerting absent → W 다시 = PASS iac=present-same(version=1) alerting=seeded(v1) → R present v1 둘' @(
  @{ b = 'R'; in = @($ROOT); end = $R_ABSENT }
  @{ b = 'W'; in = $WIN; end = 'w1gx=FAIL iac=seeded(v1) alerting=put-rejected(not-written)'; setup = { $C['F']['put@alerting'] = 'fail' } }
  @{ b = 'R'; in = @($ROOT); end = $R_I1 }
  @{ b = 'W'; in = $WIN; end = 'w1gx=PASS iac=present-same(version=1) alerting=seeded(v1) readback=match'; post = { Check 'put 1회 = alerting 만' ((Puts).Count -eq 1 -and (PutOk $KA 'discord_webhook_url')) } }
  @{ b = 'R'; in = @($ROOT); end = $R_PRESENT11 } )
Run-Scenario 'SC-05' 'CAS 거부인데 v1 = 이 실행의 값: R → W STOP iac=cas-rejected(own-values) → W 다시 = PASS iac=present-same(version=1) alerting=seeded(v1) → R' @(
  @{ b = 'R'; in = @($ROOT); end = $R_ABSENT }
  @{ b = 'W'; in = $WIN; end = 'w1gx=STOP iac=cas-rejected(own-values) alerting=absent'; setup = { $C['F']['put@iac'] = 'commitCas' } }
  @{ b = 'W'; in = $WIN; end = 'w1gx=PASS iac=present-same(version=1) alerting=seeded(v1) readback=match' }
  @{ b = 'R'; in = @($ROOT); end = $R_PRESENT11 } )
Run-Scenario 'SC-06' 'deny 먼저: R STOP deny-missing(T099 보정 전 정책) → (infra/vault apply · 되읽기) R absent → W PASS → R present v1 둘' @(
  @{ b = 'R'; in = @($ROOT); end = 'r1gx=STOP deny-missing'; setup = { $C['policyText'] = [string]$DN_TEXT['none'] } }
  @{ b = 'R'; in = @($ROOT); end = $R_ABSENT }
  @{ b = 'W'; in = $WIN; end = $W_PASS }
  @{ b = 'R'; in = @($ROOT); end = $R_PRESENT11 } )
Run-Scenario 'SC-07' 'CAS 거부 · 다른 기록자: R → W STOP iac=cas-rejected → W 다시(같은 비밀번호 관리자 값) = STOP iac=present-different(값 대조 · 쓰기 0) → R iac present(R 만으로는 구별 안 됨)' @(
  @{ b = 'R'; in = @($ROOT); end = $R_ABSENT }
  @{ b = 'W'; in = $WIN; end = 'w1gx=STOP iac=cas-rejected alerting=absent'; setup = { $C['F']['put@iac'] = 'cas' } }
  @{ b = 'W'; in = (WIn -Tail @()); end = 'w1gx=STOP iac=present-different alerting=absent'; post = { Check 'put 0 · kv iac = 다른 기록자 값 그대로' ((Puts).Count -eq 0 -and (KvIs $KI 'token' $VALR['token'])) } }
  @{ b = 'R'; in = @($ROOT); end = $R_I1 } )
Run-Case -Id 'ERR-R' -Desc '예상 밖 예외(vault status 가 던진다) → finally 가 r1gx=STOP error(vault) 를 낸 뒤 예외가 블록 밖으로(catch 0)' -Block 'R' -Group 'ERR' -Setup { $C['F']['throw'] = 'status' } -Inputs @($ROOT) -End 'r1gx=STOP error(vault)' -Left 1 -NoSecure -Throws -Judge
Run-Case -Id 'ERR-R-deny' -Desc '예상 밖 예외(정책 되읽기가 던진다) → r1gx=STOP error(deny)' -Block 'R' -Group 'ERR' -Setup { $C['F']['throw'] = 'policy' } -Inputs @($ROOT) -End 'r1gx=STOP error(deny)' -Throws -Judge -NoValues
Run-Case -Id 'ERR-W-status' -Desc '예상 밖 예외(vault status) → w1gx=STOP error(vault) · 입력 0' -Block 'W' -Group 'ERR' -Setup { $C['F']['throw'] = 'status' } -Inputs $WIN -End 'w1gx=STOP error(vault)' -Left 4 -NoSecure -Throws
Run-Case -Id 'ERR-W-deny' -Desc '예상 밖 예외(정책 되읽기) → w1gx=STOP error(deny) · 값 프롬프트 0' -Block 'W' -Group 'ERR' -Setup { $C['F']['throw'] = 'policy' } -Inputs $WIN -End 'w1gx=STOP error(deny)' -Left 3 -Throws -NoValues
Run-Case -Id 'ERR-W-put' -Desc '예상 밖 예외(put — 값이 JSON 에 든 뒤) → w1gx=STOP error(put) · 예외 글자 · $Error 에 값 0' -Block 'W' -Group 'ERR' -Setup { $C['F']['throw'] = 'put' } -Inputs $WIN -End 'w1gx=STOP error(put)' -Throws -Post { Check 'kv 쓰기 0' ($null -eq (Kv-Cur $KI) -and $null -eq (Kv-Cur $KA)) }

# ================================================================ 결과
if ($List) { $Listed | ForEach-Object { Write-Host $_ }; Write-Host ("사례 {0}개" -f $Listed.Count); exit 0 }
$HomeAfter = Home-Listing
$homeSame = SEq ($HomeBefore -join "`n") ($HomeAfter -join "`n")
$canary = Canary-Scan @($RunDir)
Write-Host "`n=== T099 블록 하네스 결과(실행 ID $RunId · 블록 디렉터리 $(if ($Dir) { '사본' } else { '원본' })) ==="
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
