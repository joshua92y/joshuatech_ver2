& {
  # ===== T080 블록 R — kv platform/authentik 판정(쓰기 0) · 창 D · 운영자 =====
  # 설계: specs/003-platform-foundation/design/t080-design.md D7-1(공통 규약) · D7-2(이 블록) · D6(Secret 흐름) · C-7 · C-20 · §5-4 #5 · #6. 선례 = t075-blocks/o2-kv-judge.ps1(꼴만).
  # 목적: 블록 W(시드) 앞 · 뒤의 관찰(L2 · L4). 쓰기 0 — vault kv put · patch · delete 0 · 클립보드에 값을 올리는 길 0(빈 값 비움만).
  # 판정(설계 D7-2): ① kv metadata get kv/platform/authentik — 없음 = absent · 있음 = current_version · 그 판의 deletion_time · destroyed
  #   ② 현재 판이 살아 있으면 kv get → 키 이름만 남기고 값은 바로 버린다(해시도 내지 않는다) — 키 셋 = {bootstrap_password, bootstrap_token, secret_key} 면 present · 다르면 STOP
  #   ③ 현재 판이 지워졌거나 파기됐으면 STOP dead(version=n) — -cas=0 으로 쓸 수 없다(KV v2: metadata 가 있으면 「없는 키」가 아니다 · 사람 판정)
  #   ④ kv list kv/platform/authentik/ → 자식 이름만(정보 — LIST 는 READ 와 다르다)
  #   ⑤ kv/platform/db/authentik/owner → 키 셋 = {password, url, username} · 판(정보) — 다르면 STOP owner-keys
  # 끝 줄(마지막 출력): r1=absent | r1=present(keys=bootstrap_password,bootstrap_token,secret_key, version=<n>) | r1=STOP <분류> | r1=WAIT <분류>
  # 다음: absent → 블록 W / present → W 없이 L5(스냅샷) / STOP → 멈추고 사람 판정(덮어쓰지 않는다)
  # (r5 — Q4′) 모드 $env:JT_R1_EXPECT='purged'(LX10 — 블록 X2 뒤 · 비밀 아님 · 값은 purged 하나 · Ordinal · 그 밖 값 = r1=FAIL arg(JT_R1_EXPECT) — 클립보드 점검 · 정지점 앞):
  #   ② 의 키 이름만 보고 — 정확히 {secret_key} 이고 판 2 이상이며 metadata versions 에서 현재 판보다 작은 판 1 … n-1 이 모두 destroyed: true 면
  #   r1=purged(keys=secret_key, version=<n>, destroyed=1-<n-1>) · 키 셋이 셋 그대로 = STOP not-purged(keys=3) · 그 밖 키 셋(판 1 의 {secret_key} 포함 — X2 가 만드는 꼴이
  #   아니다 · 빌더 판단) = STOP present-unexpected · 옛 판 가운데 destroyed 가 아닌 판(soft delete 만 · 살아 있음 · 항목 없음) = STOP purged-incomplete(version=<k>)(가장 작은 판 ·
  #   undelete 는 destroyed 가 false 인 판만 되살린다 — Vault 문서 undelete-data) · 경로 없음 = STOP absent-unexpected(secret_key 까지 사라졌다 — absent 의 「다음 = W」로
  #   가지 않게 · 빌더 판단) · 현재 판 dead = STOP dead(version=n)(판정 3 그대로) · ④ ⑤ 그대로. 표식이 없으면(기본) 위 판정 그대로다 — {secret_key} 는 STOP present-unexpected
  #   (블록 W 가 이 판정 규칙을 공유하므로 W 동작 바뀜 0 — W 는 이 변수를 읽지 않는다). 다음(purged): V x purged(LX11 — 컨트롤러)
  # 사전(블록 밖 — 런북 docs/runbooks/bootstrap.md §3 T080): 창 C = 관리자 kubeconfig 로 kubectl -n vault port-forward svc/vault 18200:8200 ·
  #   창 D = 이 블록(VAULT_* 없음 — VAULT_ADDR=http://127.0.0.1:18200 만 허용 · ~/.vault-token 없음 · 모듈 로깅 정책 0 · 클립보드 기록 0 · 전사 0)
  # 실행: pwsh -NoProfile -File '<이 파일의 절대 경로>' — 정지점 = root 토큰(보안 입력 · 빈 입력 = 중단 · 붙인 직후 클립보드를 비운다) 하나뿐
  # 원칙: 값 · 해시 · 토큰은 화면 · argv · 파일 · 클립보드 · 전사에 0 · 출력은 Write-Host/Write-Warning 뿐 · 응답 문자열은 제어 문자를 ? 로 바꿔 낸다 · fail-closed ·
  #   모듈 로깅 4키 가드 + 실효 확인이 첫 단계(ConvertFrom-Json 보다 먼저) · 클립보드 점검이 root 토큰 정지점 · Vault 호출보다 먼저 · finally 가 env(VAULT_TOKEN 부터) · 변수 ·
  #   클립보드 · $Error(이 실행분)를 정리한 뒤 끝 줄을 낸다
  # 모의 하네스: pwsh -NoProfile -File <저장소>/specs/003-platform-foundation/design/t080-blocks/harness.ps1 -Only 'R-*,CB-R-*,ST-*-R'
  Set-PSDebug -Off
  $ErrorActionPreference = 'Stop'
  $WarningPreference = 'Continue'
  $PSNativeCommandUseErrorActionPreference = $false
  $WhatIfPreference = $false
  $ConfirmPreference = 'High'
  $PSDefaultParameterValues = @{}
  Set-StrictMode -Version 3.0
  $vaultAddr = 'http://127.0.0.1:18200'
  $kvPath = 'kv/platform/authentik'
  $ownerPath = 'kv/platform/db/authentik/owner'
  $clipWarn = '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 비밀번호 관리자의 클립보드 지우기 또는 Set-Clipboard -Value $null 로 직접 비운다'
  $end = ''
  $stage = 'start'
  $tokenOwned = $false
  $addrOwned = $false
  $errTop = $null
  if ($Error.Count -gt 0) { $errTop = $Error[0] }
  try {
    # ---------- 헬퍼(값을 출력하지 않는다) ----------
    $eq = { param($a, $b) [string]::Equals([string]$a, [string]$b, [StringComparison]::Ordinal) }
    $has = { param($list, $x) foreach ($i in @($list)) { if (& $eq $i $x) { return $true } }; $false }
    $prop = { param($o, $n)
      if ($null -eq $o) { return $null }
      $p = $o.PSObject.Properties[$n]
      if ($null -eq $p) { return $null }
      $p.Value }
    $parseJson = { param($lines)
      $t = (@($lines) | ForEach-Object { [string]$_ }) -join "`n"
      if ([string]::IsNullOrWhiteSpace($t)) { return $null }
      try { $t | ConvertFrom-Json -DateKind String } catch { $null } }
    $clean = { param($s) $t = ([string]$s) -replace '\p{Cc}', '?'; if ($t.Length -gt 80) { $t = $t.Substring(0, 80) + '…' }; $t }
    $firstErr = { param($lines)
      $c = @(@($lines) | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_.Length -gt 0 })
      $star = @($c | Where-Object { $_.StartsWith('* ', [StringComparison]::Ordinal) })
      $pick = '(오류 출력 없음)'
      if ($star.Count -gt 0) { $pick = $star[0] } elseif ($c.Count -gt 0) { $pick = $c[0] }
      & $clean $pick }
    $tilde = { param($s)
      $s = [string]$s
      if ([string]::IsNullOrEmpty($s)) { return '(경로 없음)' }
      if (-not [string]::IsNullOrEmpty($HOME) -and $s.StartsWith($HOME, [StringComparison]::OrdinalIgnoreCase)) { return '~' + $s.Substring($HOME.Length) }
      $s }
    $readSecret = { param($prompt)
      try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
      $ss = Read-Host $prompt -AsSecureString
      try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
      if ($null -eq $ss) { return '' }
      if ($ss.Length -eq 0) { $ss.Dispose(); return '' }
      try { ($ss | ConvertFrom-SecureString -AsPlainText) } finally { $ss.Dispose() } }
    # 클립보드 점검(설계 D7-1 · P-46 · §5-4 #5 · #6 — 블록 R · W · RV · S0 · S1 · P judge 에 같은 바이트로 들어 있다 · 하네스가 대조한다). 읽기만 한다(정확한 값 이름 · DWORD 만):
    #   정책 HKLM\SOFTWARE\Policies\Microsoft\Windows\System 의 AllowClipboardHistory · AllowCrossDeviceClipboard(Policy CSP Experience · Privacy) → 있으면 정책이 이긴다(0 = 꺼짐 확정 ·
    #   1 = 사용자 값으로) · 사용자 HKCU\Software\Microsoft\Clipboard 의 EnableClipboardHistory(기록) · EnableCloudClipboard · CloudClipboardAutomaticUpload(기기 간 동기화 —
    #   문서가 없는 추론 후보: 운영자 PC(빌드 26300)에서 두 이름 모두 값이 없어 확인하지 못했다 → 두 후보 모두 값이 없으면 꺼짐 확정이 아니라 unverified 로 적고 창 D 체크리스트가 사람 눈으로 본다).
    #   1 = 켜짐 → STOP · 0 = 꺼짐 · 키 없음(ItemNotFoundException) · 값 없음(PSArgumentException) = 기본(기록 = default-off · 동기화 = unverified) · 0 · 1 밖 DWORD · DWORD 아님 · 그 밖 읽기 예외 = 판독 불가 → STOP.
    #   돌려주는 것 = STOP 분류(빈 문자열 = 진행). STOP 이면 그 자리에서 안내를 낸다(값 0 — 이미 복사한 root 토큰 안내 포함 · §5-4 #5).
    $clipCheck = {
      $rd = { param($key, $name)
        try { $v = Get-ItemPropertyValue -LiteralPath $key -Name $name -ErrorAction Stop }
        catch [System.Management.Automation.ItemNotFoundException] { return 'absent' }
        catch [System.Management.Automation.PSArgumentException] { return 'absent' }
        catch { return 'unreadable' }
        if ($v -isnot [int]) { return 'unreadable' }
        if ($v -eq 0) { return '0' }
        if ($v -eq 1) { return '1' }
        'unreadable' }
      $judge = {
        $pol = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'
        $usr = 'HKCU:\Software\Microsoft\Clipboard'
        foreach ($kind in @('history', 'sync')) {
          $pn = 'AllowClipboardHistory'
          $un = @('EnableClipboardHistory')
          if ([string]::Equals($kind, 'sync', [StringComparison]::Ordinal)) { $pn = 'AllowCrossDeviceClipboard'; $un = @('EnableCloudClipboard', 'CloudClipboardAutomaticUpload') }
          $p = [string](& $rd $pol $pn)
          if ([string]::Equals($p, 'unreadable', [StringComparison]::Ordinal)) { return 'clipboard-unreadable' }
          if ([string]::Equals($p, '0', [StringComparison]::Ordinal)) { Write-Host "INFO clipboard-$kind=policy-off"; continue }
          $vals = @($un | ForEach-Object { [string](& $rd $usr $_) })
          if (@($vals | Where-Object { [string]::Equals($_, 'unreadable', [StringComparison]::Ordinal) }).Count -gt 0) { return 'clipboard-unreadable' }
          if (@($vals | Where-Object { [string]::Equals($_, '1', [StringComparison]::Ordinal) }).Count -gt 0) { return "clipboard-$kind-on" }
          if (@($vals | Where-Object { [string]::Equals($_, '0', [StringComparison]::Ordinal) }).Count -gt 0) { Write-Host "INFO clipboard-$kind=off"; continue }
          if ([string]::Equals($kind, 'sync', [StringComparison]::Ordinal)) { Write-Host 'INFO clipboard-sync=unverified(사용자 값 이름 미확인 — 추론 후보 둘 다 값 없음 · 꺼짐 확정 아님 · 창 D 체크리스트가 사람 눈으로 끔을 본다)' }
          else { Write-Host 'INFO clipboard-history=default-off' } }
        '' }
      $cls = [string](& $judge)
      if ($cls.Length -gt 0) {
        Write-Host "STOP $cls — 클립보드 기록 · 기기 간 동기화가 켜져 있거나 판독할 수 없다. 설정 → 시스템 → 클립보드에서 끄고 다시 돌린다(root 토큰은 아직 묻지 않았다 · Vault 호출 0)"
        if ($cls.EndsWith('-on', [StringComparison]::Ordinal)) { Write-Host '이미 root 토큰을 복사했다면 Win+V 기록 「모두 지우기」 · 동기화가 켜져 있었다면 root 토큰 노출 가능 — 사용자에게 보고한다(회전은 사용자 판단 — root revoke 는 T084 뒤 계획)' }
        else { Write-Host '레지스트리 값을 읽지 못했거나 0 · 1 밖이다 — 창 D 체크리스트로 클립보드 기록 · 동기화가 꺼져 있는지 사람이 확인하고 원인을 고친 뒤 다시 돌린다' } }
      $cls }
    # 경로 상태(값을 읽지 않는다): absent | live | dead | error
    $state = { param($path)
      $o = @(vault kv metadata get "-format=json" $path 2>&1)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      $errs = @($o | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] })
      $outs = @($o | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
      $noValue = @($errs | Where-Object { ([string]$_).StartsWith('No value found at ', [StringComparison]::Ordinal) }).Count -gt 0
      if ($rc -ne 0) {
        if ($outs.Count -eq 0 -and $noValue) { return [pscustomobject]@{ kind = 'absent'; why = ''; cv = 0 } }
        return [pscustomobject]@{ kind = 'error'; why = "metadata 조회 exit=$rc · $(& $firstErr $errs)"; cv = -1 } }
      $d = & $prop (& $parseJson $outs) 'data'
      if ($null -eq $d) { return [pscustomobject]@{ kind = 'error'; why = 'metadata 응답을 해석하지 못했다'; cv = -1 } }
      $cvs = [string](& $prop $d 'current_version')
      if ($cvs -cnotmatch '\A[0-9]{1,9}\z') { return [pscustomobject]@{ kind = 'error'; why = 'current_version 이 정수가 아니다'; cv = -1 } }
      $cv = [int]$cvs
      if ($cv -eq 0) { return [pscustomobject]@{ kind = 'dead'; why = 'current_version=0'; cv = 0 } }
      $ver = & $prop (& $prop $d 'versions') ([string]$cv)
      if ($null -eq $ver) { return [pscustomobject]@{ kind = 'dead'; why = "현재 판 $cv 항목이 versions 에 없다"; cv = $cv } }
      $des = & $prop $ver 'destroyed'
      if ($des -isnot [bool]) { return [pscustomobject]@{ kind = 'error'; why = "versions.$cv.destroyed 꼴이 기대와 다르다"; cv = $cv } }
      if ($des) { return [pscustomobject]@{ kind = 'dead'; why = "현재 판 $cv 이 파기(destroy)됐다"; cv = $cv } }
      if (-not [string]::IsNullOrEmpty([string](& $prop $ver 'deletion_time'))) { return [pscustomobject]@{ kind = 'dead'; why = "현재 판 $cv 에 deletion_time 이 있다"; cv = $cv } }
      [pscustomobject]@{ kind = 'live'; why = ''; cv = $cv } }
    # 현재 판의 키 이름만(값은 그 자리에서 버린다 — 해시도 만들지 않는다)
    $readKeys = { param($path)
      $o = @(vault kv get "-format=json" $path 2>$null)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      if ($rc -ne 0 -or $o.Count -eq 0) { return [pscustomobject]@{ names = $null; why = "kv get exit=$rc" } }
      $jr = & $parseJson $o
      $o = $null
      $dd = & $prop (& $prop $jr 'data') 'data'
      $jr = $null
      if ($null -eq $dd -or $dd -isnot [System.Management.Automation.PSCustomObject]) { return [pscustomobject]@{ names = $null; why = 'data.data 가 없거나 객체가 아니다' } }
      $n = @($dd.PSObject.Properties | ForEach-Object { $_.Name })
      $dd = $null
      [pscustomobject]@{ names = $n; why = '' } }
    $sameSet = { param($names, $want)
      $miss = @(@($want) | Where-Object { -not (& $has $names $_) })
      $extra = @(@($names) | Where-Object { -not (& $has $want $_) }).Count
      [pscustomobject]@{ ok = ($miss.Count -eq 0 -and $extra -eq 0); miss = $miss; extra = $extra } }
    # (r5 — Q4′ · LX10) 옛 판 판정(값을 읽지 않는다 — metadata 만): 현재 판 $cv 보다 작은 판 1 … $cv-1 이 모두 destroyed: true 인지 —
    #   돌려주는 것 = bad(destroyed 가 아닌 가장 작은 판 · 항목 없음 · destroyed 가 bool 이 아님 포함 / 0 = 모두 destroyed / -1 = 조회 실패) · why
    $oldVers = { param($path, $cv)
      $o = @(vault kv metadata get "-format=json" $path 2>&1)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      $outs = @($o | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
      $o = $null
      if ($rc -ne 0) { return [pscustomobject]@{ bad = -1; why = "metadata 조회 exit=$rc" } }
      $vs = & $prop (& $prop (& $parseJson $outs) 'data') 'versions'
      if ($null -eq $vs) { return [pscustomobject]@{ bad = -1; why = 'metadata versions 를 해석하지 못했다' } }
      for ($k = 1; $k -lt $cv; $k++) {
        $d0 = & $prop (& $prop $vs ([string]$k)) 'destroyed'
        if (-not (($d0 -is [bool]) -and $d0)) { return [pscustomobject]@{ bad = $k; why = '' } } }
      [pscustomobject]@{ bad = 0; why = '' } }
    # ---------- 0) 창 전제 — 모듈 로깅 4키 가드 + 실효 확인이 첫 단계(ConvertFrom-Json 보다 먼저 · t075 KB-2 · KB2-1 그대로) ----------
    $stage = 'module-logging'
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다(아무것도 묻지 않았다)'
      $end = 'r1=STOP pwsh-version'; return }
    $mlKeys = @('HKLM:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging', 'HKCU:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging')
    $mlWin = $false
    foreach ($mk in $mlKeys) { if ((& $prop (Get-ItemProperty $mk -ErrorAction SilentlyContinue) 'UseWindowsPowerShellPolicySetting') -eq 1) { $mlWin = $true } }
    if ($mlWin) { $mlKeys += @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging', 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging') }
    $mlOn = @($mlKeys | Where-Object { (& $prop (Get-ItemProperty $_ -ErrorAction SilentlyContinue) 'EnableModuleLogging') -eq 1 })
    Import-Module Microsoft.PowerShell.Utility, Microsoft.PowerShell.Security, Microsoft.PowerShell.Management
    $mlMods = @(Get-Module Microsoft.PowerShell.Utility, Microsoft.PowerShell.Security)
    $mlMgmt = @(Get-Module Microsoft.PowerShell.Management)
    $mlFe = @(Get-Command ForEach-Object -CommandType Cmdlet)
    $mlCore = $null
    if ($mlFe.Count -eq 1) { $mlCore = $mlFe[0].PSSnapIn }
    $mlEff = @(@($mlMods) + @($mlMgmt) | Where-Object { $_.LogPipelineExecutionDetails } | ForEach-Object { $_.Name })
    if ($null -ne $mlCore -and $mlCore.LogPipelineExecutionDetails) { $mlEff += 'Microsoft.PowerShell.Core' }
    $mlUser = ''
    if ($null -ne $PROFILE -and $null -ne $PROFILE.PSObject.Properties['CurrentUserAllHosts']) { $mlUser = Join-Path (Split-Path -Parent ([string]$PROFILE.CurrentUserAllHosts)) 'powershell.config.json' }
    $mlCfgOn = @(@((Join-Path $PSHOME 'powershell.config.json'), $mlUser) | Where-Object { $_.Length -gt 0 -and (Test-Path -LiteralPath $_) -and ((Get-Content -Raw -LiteralPath $_) -cmatch '(?i:ModuleLogging)|\x5Cu') } | ForEach-Object { if ($_.StartsWith($PSHOME, [StringComparison]::OrdinalIgnoreCase)) { 'system' } else { 'user' } })
    if ($mlOn.Count -gt 0 -or $mlMods.Count -ne 2 -or $mlMgmt.Count -ne 1 -or $null -eq $mlCore -or $mlUser.Length -eq 0 -or $mlEff.Count -gt 0 -or $mlCfgOn.Count -gt 0) {
      Write-Host "STOP PowerShell 모듈 로깅이 켜져 있거나 확인하지 못했다(정책 키 $($mlOn.Count) · 실효 켜짐: $($mlEff -join ', ') · 설정 파일(값 무관): $($mlCfgOn -join ', ') · 모듈 $($mlMods.Count)/2 · Management $($mlMgmt.Count)/1 · Core 스냅인 $(if ($null -ne $mlCore) { '확인' } else { '모름' }) · 사용자 설정 위치 $(if ($mlUser) { '확인' } else { '모름' })) — 켜진 채로는 kv · 토큰 응답 원문이 이벤트 로그(4103)에 남는다. 끈 창 · PC 에서 다시(아무것도 묻지 않았다)"
      $end = 'r1=STOP module-logging'; return }
    # ---------- 0′) env 인자(r5 — Q4′ · 비밀 아님 · 클립보드 점검 · 정지점 앞) ----------
    $stage = 'args'
    $expect = ''
    if ($null -ne $env:JT_R1_EXPECT) {
      if (-not (& $eq $env:JT_R1_EXPECT 'purged')) { Write-Host 'FAIL JT_R1_EXPECT 가 purged 가 아니다(대소문자 구분 · 값은 purged 하나 — LX10). 기본 판정은 이 변수를 지운 창에서(아무것도 묻지 않았다)'; $end = 'r1=FAIL arg(JT_R1_EXPECT)'; return }
      $expect = 'purged'
      Write-Host 'INFO 모드 purged(LX10 — 블록 X2 뒤 정리 확인 · 쓰기 0)' }
    # ---------- 1) 클립보드 점검(root 토큰 정지점 · Vault 호출보다 먼저) ----------
    $stage = 'clipboard'
    $cs = [string](& $clipCheck)
    if ($cs.Length -gt 0) { $end = "r1=STOP $cs"; return }
    # ---------- 2) Vault 전제 · 도달(토큰 없이) ----------
    $stage = 'vault'
    if (Test-Path "$HOME/.vault-token") { Write-Host 'STOP ~/.vault-token 이 있다 — vault login 흔적. 원인을 확인하고 지운 뒤 다시(아무것도 묻지 않았다)'; $end = 'r1=STOP vault-token-file'; return }
    $pre = @(Get-ChildItem Env: | Where-Object { $_.Name.StartsWith('VAULT_', [StringComparison]::OrdinalIgnoreCase) })
    $bad = @($pre | Where-Object { -not ([string]::Equals($_.Name, 'VAULT_ADDR', [StringComparison]::OrdinalIgnoreCase) -and (& $eq $_.Value $vaultAddr)) } | ForEach-Object { $_.Name })
    $pre = $null
    if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_* 환경 변수가 이미 있다: $($bad -join ', ') — 블록은 건드리지 않았다. 확인 뒤 새 창에서 다시(VAULT_ADDR=$vaultAddr 만 허용 · 아무것도 묻지 않았다)"; $end = 'r1=STOP vault-env'; return }
    $vcs = @(Get-Command vault -ErrorAction SilentlyContinue)
    if ($vcs.Count -eq 0) { Write-Host 'STOP vault CLI 를 찾을 수 없다(PATH) — 설치 · PATH 확인(아무것도 묻지 않았다)'; $end = 'r1=STOP vault-cli-missing'; return }
    $ver = @(vault version 2>$null)
    $global:LASTEXITCODE = 0
    $verLine = '(버전 출력 없음)'
    if ($ver.Count -gt 0) { $verLine = & $clean ([string]$ver[0]).Trim() }
    Write-Host "INFO vault CLI: $verLine · $([string]$vcs[0].CommandType) $(& $tilde $vcs[0].Source) — 판정 전용(쓰기 0)"
    $addrOwned = $true
    $env:VAULT_ADDR = $vaultAddr
    $st = $null
    $rc = 0
    foreach ($try in 1, 2) {
      $so = @(vault status "-format=json" 2>&1)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      $st = & $parseJson @($so | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
      $so = $null
      if ((& $prop $st 'initialized') -is [bool]) { break }
      if ($try -eq 1) { Write-Host 'WAIT Vault 에 닿지 않았다 — 5 초 뒤 한 번 더 본다(창 C port-forward 확인)'; Start-Sleep -Seconds 5 } }
    $ini = & $prop $st 'initialized'
    $sea = & $prop $st 'sealed'
    if ($ini -isnot [bool] -or $sea -isnot [bool]) { Write-Host "WAIT Vault 에 닿지 않았거나 status 응답을 해석하지 못했다(exit=$rc) — 창 C port-forward 를 확인하고 다시 돌린다(root 토큰은 아직 묻지 않았다)"; $end = 'r1=WAIT vault-unreachable'; return }
    if (-not $ini) { Write-Host 'STOP Vault 미초기화 — vault-unseal.md 확인(root 토큰은 아직 묻지 않았다)'; $end = 'r1=STOP vault-uninitialized'; return }
    if ($sea) { Write-Host 'STOP Vault sealed — vault-unseal.md §1 · §2 확인(root 토큰은 아직 묻지 않았다)'; $end = 'r1=STOP vault-sealed'; return }
    if ($rc -ne 0) { Write-Host "STOP vault status 가 unsealed 인데 exit=$rc — 판단 불가(root 토큰은 아직 묻지 않았다)"; $end = 'r1=STOP vault-status'; return }
    Write-Host "OK   Vault 도달 · 초기화됨 · unsealed(server $(& $clean (& $prop $st 'version')))"
    # ---------- 3) root 토큰(정지점 — 보안 입력) ----------
    $stage = 'root-token'
    $tok = ([string](& $readSecret 'root 토큰(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)')).Trim()
    if ($tok.Length -eq 0) { $tok = $null; Write-Host 'STOP 빈 입력 — 중단(아무것도 읽지 않았다)'; $end = 'r1=STOP input-empty(root-token)'; return }
    if ($tok -cnotmatch '\Ahvs\.[\x21-\x7E]+\z') { $tok = $null; Write-Host 'STOP 입력이 Vault 토큰 꼴(hvs. 로 시작하는 공백 없는 ASCII)이 아니다 — 다른 항목을 붙여 넣었다. Vault 로 보내지 않았다'; $end = 'r1=STOP token-form'; return }
    $tokenOwned = $true
    $env:VAULT_TOKEN = $tok
    $tok = $null
    $tl = @(vault token lookup "-format=json" 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $pol = @()
    if ($rc -eq 0) { $pol = @(& $prop (& $prop (& $parseJson $tl) 'data') 'policies') }
    $tl = $null
    if ($rc -ne 0) { Write-Host "STOP root 토큰 확인 실패(token lookup exit=$rc) — 비밀번호 관리자 항목 · 창 C 확인"; $end = 'r1=STOP token-lookup'; return }
    if (-not (& $has $pol 'root')) { Write-Host 'STOP 토큰 정책에 root 가 없다 — 이 블록은 root 토큰 전용이다'; $end = 'r1=STOP token-not-root'; return }
    Write-Host 'OK   토큰 정책에 root 포함 — 판정(읽기 전용)을 시작한다'
    # ---------- 4) 판정(읽기 전용) ----------
    $stage = 'judge'
    $s = & $state $kvPath
    if (& $eq $s.kind 'error') { Write-Host "STOP $kvPath — $($s.why) · 재시도하지 않는다(일시 오류여도 사람이 보고 다시 돌린다)"; $end = 'r1=STOP read-error(metadata)'; return }
    if (& $eq $s.kind 'dead') { Write-Host "STOP $kvPath — $($s.why) · metadata 가 있어 -cas=0 으로 쓸 수 없다(사람 판정 · 덮어쓰지 않는다)"; $end = "r1=STOP dead(version=$($s.cv))"; return }
    $result = 'absent'
    if ((& $eq $s.kind 'live') -and (& $eq $expect 'purged')) {
      # (r5 — Q4′ · LX10) 정리 확인: 키 이름만 → {secret_key} · 판 2 이상 · 옛 판 모두 destroyed
      $r = & $readKeys $kvPath
      if ($null -eq $r.names) { Write-Host "STOP $kvPath — live v$($s.cv) 인데 키를 읽지 못했다($($r.why))"; $end = 'r1=STOP read-error(kv-get)'; return }
      $k3 = & $sameSet $r.names @('bootstrap_password', 'bootstrap_token', 'secret_key')
      $k1 = & $sameSet $r.names @('secret_key')
      $r = $null
      if ($k3.ok) { Write-Host "STOP $kvPath — live v$($s.cv) 에 bootstrap 두 키가 아직 있다(정리 전이거나 되살아났다 — 블록 X2 를 다시 본다 · 값 미출력)"; $end = 'r1=STOP not-purged(keys=3)'; return }
      if (-not $k1.ok -or $s.cv -lt 2) { Write-Host "STOP $kvPath — live v$($s.cv) 의 키 셋 · 판이 정리 뒤 꼴({secret_key} 하나 · 판 2 이상 — 블록 X2 가 만든 꼴)이 아니다(secret_key $(if ($k1.miss.Count) { '없음' } else { '있음' }) · 여분 $($k1.extra)개 — 여분 이름 · 값 미출력 · 사람 판정)"; $end = 'r1=STOP present-unexpected'; return }
      $ov = & $oldVers $kvPath $s.cv
      if ($ov.bad -lt 0) { Write-Host "STOP $kvPath — 옛 판을 읽지 못했다($($ov.why)) · 재시도하지 않는다"; $end = 'r1=STOP read-error(metadata)'; return }
      if ($ov.bad -gt 0) { Write-Host "STOP $kvPath — 옛 판 v$($ov.bad) 이 destroyed 가 아니다(soft delete 만 · 살아 있음 · 항목 없음 — undelete 로 bootstrap 값이 되살아날 수 있다 · 블록 X2 를 다시 돌려 destroy 를 마친다 · 사람 판정)"; $end = "r1=STOP purged-incomplete(version=$($ov.bad))"; return }
      $result = "purged(keys=secret_key, version=$($s.cv), destroyed=1-$($s.cv - 1))"
      Write-Host "JUDGE $kvPath — live v$($s.cv) · 키 secret_key 하나 · 옛 판 1–$($s.cv - 1) 모두 destroyed(값 · 해시 미출력)" }
    elseif (& $eq $s.kind 'live') {
      $r = & $readKeys $kvPath
      if ($null -eq $r.names) { Write-Host "STOP $kvPath — live v$($s.cv) 인데 키를 읽지 못했다($($r.why))"; $end = 'r1=STOP read-error(kv-get)'; return }
      $k = & $sameSet $r.names @('bootstrap_password', 'bootstrap_token', 'secret_key')
      $r = $null
      if (-not $k.ok) { Write-Host "STOP $kvPath — live v$($s.cv) 의 키 셋이 {bootstrap_password, bootstrap_token, secret_key} 가 아니다(모자람: $(if ($k.miss.Count) { $k.miss -join ' · ' } else { '없음' }) · 여분 $($k.extra)개 — 여분 이름 · 값 미출력)"; $end = 'r1=STOP present-unexpected'; return }
      $result = "present(keys=bootstrap_password,bootstrap_token,secret_key, version=$($s.cv))"
      Write-Host "JUDGE $kvPath — live v$($s.cv) · 키 bootstrap_password · bootstrap_token · secret_key(값 · 해시 미출력)" }
    elseif (& $eq $expect 'purged') { Write-Host "STOP $kvPath — 경로가 없다(정리 뒤에는 secret_key 가 남아야 한다 — 블록 W 로 다시 시드하지 않는다 · 세션 서명 · embedded outpost 자격 · 사람 판정)"; $end = 'r1=STOP absent-unexpected'; return }
    else { Write-Host "JUDGE $kvPath — absent(경로 없음)" }
    $lo = @(vault kv list "-format=json" "$kvPath/" 2>&1)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $lerr = @($lo | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] })
    $lout = @($lo | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
    $lo = $null
    if ($rc -eq 0) { $kids = @(& $parseJson $lout | ForEach-Object { & $clean $_ }); Write-Host "INFO $kvPath/ 자식(LIST · 이름만 · 정보): $(if ($kids.Count) { $kids -join ' · ' } else { '(없음)' })" }
    elseif (@($lerr | Where-Object { ([string]$_).StartsWith('No value found at ', [StringComparison]::Ordinal) }).Count -gt 0) { Write-Host "INFO $kvPath/ 자식(LIST · 이름만 · 정보): (없음)" }
    else { Write-Host "INFO $kvPath/ 자식(LIST · 이름만 · 정보): 판독 불가(exit=$rc — 판정은 그대로)" }
    $os = & $state $ownerPath
    if (-not (& $eq $os.kind 'live')) { Write-Host "STOP $ownerPath — $($os.kind)$(if ($os.why) { ' · ' + $os.why }) — 키 셋 password · url · username 을 기대(사람 판정)"; $end = 'r1=STOP owner-keys'; return }
    $or = & $readKeys $ownerPath
    $ok2 = $false
    if ($null -ne $or.names) { $ok2 = (& $sameSet $or.names @('password', 'url', 'username')).ok }
    $or = $null
    if (-not $ok2) { Write-Host "STOP $ownerPath — live v$($os.cv) 의 키 셋이 {password, url, username} 이 아니다(이름 · 값 미출력 · 사람 판정)"; $end = 'r1=STOP owner-keys'; return }
    Write-Host "JUDGE $ownerPath — live v$($os.cv) · 키 password · url · username(값 미출력 · 정보)"
    $end = "r1=$result" }
  finally {
    if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }
    if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }
    Remove-Variable tok, tl, pol, st, so, s, r, k, or, lo, lerr, lout, kids, pre, bad, ver, verLine -ErrorAction SilentlyContinue
    try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (Test-Path "$HOME/.vault-token") { Write-Warning '~/.vault-token 이 생겼다 — 즉시 지우고 원인 확인' }
    Write-Host '창 종료 체크리스트(런북 bootstrap.md §3 T080 · 창 D): 창 C port-forward 종료(Ctrl+C) · 이 창을 닫는다(다음 블록도 새 프로세스로) · 끝 줄을 컨트롤러에게 붙인다'
    if (-not $end) { $end = "r1=STOP error($stage)" }
    Write-Host $end
  }
}
