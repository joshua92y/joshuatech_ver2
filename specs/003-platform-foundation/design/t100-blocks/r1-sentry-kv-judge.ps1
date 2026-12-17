& {
  # ===== T100 블록 R — kv/<env>/sentry/identity-admin 판정(identity-admin Sentry DSN · 키 dsn 하나 · env 하나 · 쓰기 0) · 창 D · 운영자 =====
  # 선례: t099-blocks/r1-gx-kv-judge.ps1(꼴 · 가드 · 끝 줄 규약 — 세션 고정 · 헬퍼 · 모듈 로깅 · 남는 인자 · 클립보드 · Vault 전제 · 도달 · 신원 · root 토큰 줄은 그 파일에서 줄 번호로 잘라 붙였다 ·
  #   하네스가 그 문장 뭉치를 대조한다) · t080-blocks/r1-kv-judge.ps1(공통 함수의 바이트 사본 — 하네스가 sha256 으로 대조한다) · t075-blocks/w2-kv-seed.ps1(대상 env 정지점의 꼴)
  # 목적: 블록 W(DSN 시드 — 결정 U-2 뒤에 만든다 · 블록 README §7) 앞 · 뒤의 관찰. 쓰기 0 — vault kv put · patch · delete 0 · 값 입력 0(정지점 = root 토큰 · 대상 env 둘) ·
  #   클립보드에 값을 올리는 길 0(빈 값 비움만).
  # 계약: data-model.md §8 kv/{env}/sentry/<pod> = {dsn}(store vault-{env} · <pod>-env — 빈 값 = Sentry 끔 · 경로가 없으면 <pod>-env 가 SecretSyncedError · 실값은 T100) ·
  #   T075 W-2 가 dev(2026-11-19) · prod(2026-11-20) 모두 v1 {"dsn": ""} 을 넣었다(vault-unseal.md T075 기록) ·
  #   소비 = ExternalSecret identity-admin-env 의 sentry_dsn ← <env>/sentry/identity-admin dsn → env SENTRY_DSN(contracts/gitops-repo.md) → configure_sentry() 는 빈 문자열이면 끈다.
  # 판정: ① 대상 env 정지점(root 토큰 확인 뒤 · 가려진 입력 dev | prod · Ordinal · 다듬지 않는다 · 그 밖 = 중단) → 그 env 의 경로 하나만 읽는다(다른 env 경로 0)
  #   ② kv metadata get → 없음 = STOP absent(T075 시드가 있어야 한다 · 만들지 않는다) · 현재 판이 지워졌거나 파기됐거나 v0 = STOP dead(version=n) · 조회 오류 = STOP read-error(metadata) · 재시도 0
  #   ③ 살아 있으면 kv get → 키 이름과 dsn 의 분류만 남기고 값은 바로 버린다(해시 · 길이도 만들지 않는다) — 키 셋이 정확히 dsn 하나이고 dsn 이 빈 문자열(empty)이거나
  #   공백 없는 인쇄 가능 ASCII 한 글자 이상(set — 꼴은 보지 않는다: W 가 넣을 때 · 기동의 configure_sentry() 가 본다)이면 present · 그 밖(키 어긋남 · 문자열 아님 · 공백 · 제어 문자 · 비 ASCII) =
  #   STOP present-unexpected · 읽기 오류 = STOP read-error(kv-get)
  # 끝 줄(마지막 출력): r1s=present(env=<dev|prod>, keys=dsn, dsn=<empty|set>, version=<n>) | r1s=STOP env=<dev|prod> <absent | dead(version=<n>) | present-unexpected | read-error(metadata) | read-error(kv-get)> |
  #   r1s=STOP <분류> | r1s=WAIT vault-unreachable(전부 = 블록 README §4 — R 은 FAIL 을 내지 않는다: 쓰기 0)
  # 다음: dsn=empty = W 전 → 블록 W(결정 U-2 뒤) · dsn=set = W 뒤 → 끝 줄을 컨트롤러에게 / STOP · WAIT → 블록 README §4 실패 표(덮어쓰지 않는다 · vault kv get 으로 값을 화면에 내지 않는다)
  # 사전(블록 밖 — 런북 docs/runbooks/bootstrap.md §4 T100 절은 결정 U-2 뒤에 쓴다 · 그때까지 블록 README §3): 창 A 터널 · 창 C = 관리자 kubeconfig 로 kubectl -n vault port-forward svc/vault 18200:8200 ·
  #   창 D = 블록마다 새 창(VAULT_* 없음 — VAULT_ADDR=http://127.0.0.1:18200 만 허용 · ~/.vault-token 없음 · 모듈 로깅 0 · 클립보드 기록 · 동기화 0 · 전사 0)
  # 실행: pwsh -NoProfile -File '<이 파일의 절대 경로>'(파일로만 · 인자 0 · 붙여 넣지 않는다) — 정지점 = ① root 토큰(보안 입력 · 빈 입력 = 중단 · 붙인 직후 클립보드를 비운다)
  #   ② 대상 env(가려진 입력 dev | prod — root 토큰 확인 뒤). root 토큰은 Vault 도달 · 초기화 · unsealed · cluster_name = vault-cluster-d3b29227(신원 — vault-unseal.md §0 · T076 W-7 리뷰 S-09)을
  #   본 뒤에만 묻는다
  # 원칙: 값 · 해시 · 길이 · 토큰은 화면 · argv · 파일 · 클립보드 · 전사에 0 · 출력은 Write-Host/Write-Warning 뿐 · 응답 문자열은 제어 문자를 ? 로 바꿔 낸다 · fail-closed ·
  #   모듈 로깅 4키 가드 + 실효 확인이 첫 단계 · 클립보드 점검이 root 토큰 정지점 · Vault 호출보다 먼저 · finally 가 env(VAULT_TOKEN 부터) · 변수 · 클립보드 · $Error(이 실행분)를
  #   정리한 뒤 끝 줄 갈래로 가른 창 종료 체크리스트(다음 안내)와 끝 줄을 낸다
  # 모의 하네스: pwsh -NoProfile -File <저장소>\specs\003-platform-foundation\design\t100-blocks\harness.ps1 -Work <스크래치>(블록 하나 — 반복 중 -Only '<사례 패턴>' · 마감은 -Only 없이)
  Set-PSDebug -Off
  $ErrorActionPreference = 'Stop'
  $WarningPreference = 'Continue'
  $PSNativeCommandUseErrorActionPreference = $false
  $WhatIfPreference = $false
  $ConfirmPreference = 'High'
  $PSDefaultParameterValues = @{}
  Set-StrictMode -Version 3.0
  $vaultAddr = 'http://127.0.0.1:18200'
  $clusterName = 'vault-cluster-d3b29227'
  $paths = [ordered]@{ dev = 'kv/dev/sentry/identity-admin'; prod = 'kv/prod/sentry/identity-admin' }
  $keys = @('dsn')
  $clipWarn = '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 비밀번호 관리자의 클립보드 지우기 또는 Set-Clipboard -Value $null 로 직접 비운다'
  $end = ''
  $stage = 'start'
  $tokenOwned = $false
  $addrOwned = $false
  $errTop = $null
  if ($Error.Count -gt 0) { $errTop = $Error[0] }
  try {
    # ---------- 헬퍼(값을 출력하지 않는다 — t080-blocks/r1-kv-judge.ps1 의 바이트 사본 · 하네스 ST-static-R 이 sha256 으로 대조한다) ----------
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
    # 클립보드 점검(t080-blocks 블록 R · W 의 $clipCheck 바이트 사본 — 하네스가 T080 R 과 sha256 으로 대조한다). 읽기만 한다(정확한 값 이름 · DWORD 만):
    #   정책 HKLM\SOFTWARE\Policies\Microsoft\Windows\System 의 AllowClipboardHistory · AllowCrossDeviceClipboard → 있으면 정책이 이긴다(0 = 꺼짐 확정 · 1 = 사용자 값으로) ·
    #   사용자 HKCU\Software\Microsoft\Clipboard 의 EnableClipboardHistory(기록) · EnableCloudClipboard · CloudClipboardAutomaticUpload(기기 간 동기화 — 문서가 없는 추론 후보 두 이름 ·
    #   둘 다 값이 없으면 꺼짐 확정이 아니라 unverified 로 적고 창 D 체크리스트가 사람 눈으로 본다). 1 = 켜짐 → STOP · 0 = 꺼짐 · 키 · 값 없음 = 기본(기록 default-off · 동기화 unverified) ·
    #   0 · 1 밖 DWORD · DWORD 아님 · 그 밖 읽기 예외 = 판독 불가 → STOP. 돌려주는 것 = STOP 분류(빈 문자열 = 진행). STOP 이면 그 자리에서 안내를 낸다(값 0).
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
    $sameSet = { param($names, $want)
      $miss = @(@($want) | Where-Object { -not (& $has $names $_) })
      $extra = @(@($names) | Where-Object { -not (& $has $want $_) }).Count
      [pscustomobject]@{ ok = ($miss.Count -eq 0 -and $extra -eq 0); miss = $miss; extra = $extra } }
    # 대상 env 정지점(t075-blocks/w2-kv-seed.ps1 $pickEnv 꼴 — throw 대신 빈 문자열을 돌려준다): 가려진 입력 · 다듬지 않는다 · Ordinal(대소문자 구분) — dev | prod | ''(그 밖 = 중단 · 입력은 내지 않는다)
    $pickEnv = { param($prompt)
      try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
      $ans = Read-Host $prompt -MaskInput
      if (& $eq $ans 'dev') { return 'dev' }
      if (& $eq $ans 'prod') { return 'prod' }
      '' }
    # 현재 판의 키 이름과 dsn 의 분류만(t080-blocks/r1-kv-judge.ps1 $readKeys 꼴 + dsn 분류 — 값은 그 자리에서 버린다 · 해시 · 길이도 만들지 않는다). dsn 분류:
    #   empty = 빈 문자열(Sentry 끔 — T075 W-2 시드) · set = 공백 없는 인쇄 가능 ASCII 한 글자 이상(꼴은 보지 않는다 — W 가 넣을 때 · 기동의 configure_sentry() 가 본다) ·
    #   bad-string = 그 밖 문자열(공백 · 제어 문자 · 비 ASCII) · not-string = 문자열 아님(수 · null · 배열 · 객체 · 참거짓) · none = dsn 키 없음(키 셋 판정이 먼저 잡는다).
    #   값은 속성 객체(.Value)로만 본다 — 출력 파이프라인을 거치면 [""] 같은 배열이 펼쳐져 「빈 문자열」로 잘못 읽힌다
    $readDsn = { param($path)
      $o = @(vault kv get "-format=json" $path 2>$null)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      if ($rc -ne 0 -or $o.Count -eq 0) { return [pscustomobject]@{ names = $null; dsn = ''; why = "kv get exit=$rc" } }
      $jr = & $parseJson $o
      $o = $null
      $dd = & $prop (& $prop $jr 'data') 'data'
      $jr = $null
      if ($null -eq $dd -or $dd -isnot [System.Management.Automation.PSCustomObject]) { return [pscustomobject]@{ names = $null; dsn = ''; why = 'data.data 가 없거나 객체가 아니다' } }
      $n = @($dd.PSObject.Properties | ForEach-Object { $_.Name })
      $dp = $dd.PSObject.Properties['dsn']
      $dd = $null
      $c = 'none'
      if ($null -ne $dp) { $c = 'not-string' }
      if ($null -ne $dp -and $dp.Value -is [string]) { $c = 'bad-string' }
      if ((& $eq $c 'bad-string') -and $dp.Value.Length -eq 0) { $c = 'empty' }
      if ((& $eq $c 'bad-string') -and $dp.Value -cmatch '\A[\x21-\x7E]+\z') { $c = 'set' }
      $dp = $null
      [pscustomobject]@{ names = $n; dsn = $c; why = '' } }
    # ---------- 0) 창 전제 — 모듈 로깅 4키 가드 + 실효 확인이 첫 단계(ConvertFrom-Json 보다 먼저 · t075 KB-2 · KB2-1 그대로) ----------
    $stage = 'module-logging'
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다(아무것도 묻지 않았다)'
      $end = 'r1s=STOP pwsh-version'; return }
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
      $end = 'r1s=STOP module-logging'; return }
    # ---------- 0′) 남는 인자(T076 W-7 꼴 — 파일 실행의 인자는 $script:args 로 들어와 조용히 버려진다 · 붙여 넣은 값이 인자로 들어갔을 수 있다 — 값 미출력 · 아무것도 묻기 전) ----------
    $stage = 'args'
    $nArg = @($script:args | Where-Object { $null -ne $_ }).Count
    if ($nArg -gt 0) { Write-Host "STOP 파일 실행에 남는 인자 ${nArg}개 — 이 블록은 인자를 받지 않는다(값 미출력 · 아무것도 묻지 · 읽지 않았다). 인자에 비밀을 넣었다면 그 창을 닫고 사용자에게 보고한다 · 인자 없이 새 창에서 다시"; $end = "r1s=STOP args($nArg)"; return }
    # ---------- 1) 클립보드 점검(root 토큰 정지점 · Vault 호출보다 먼저) ----------
    $stage = 'clipboard'
    $cs = [string](& $clipCheck)
    if ($cs.Length -gt 0) { $end = "r1s=STOP $cs"; return }
    # ---------- 2) Vault 전제 · 도달 · 신원(토큰 없이) ----------
    $stage = 'vault'
    if (Test-Path "$HOME/.vault-token") { Write-Host 'STOP ~/.vault-token 이 있다 — vault login 흔적. 원인을 확인하고 지운 뒤 다시(아무것도 묻지 않았다)'; $end = 'r1s=STOP vault-token-file'; return }
    $pre = @(Get-ChildItem Env: | Where-Object { $_.Name.StartsWith('VAULT_', [StringComparison]::OrdinalIgnoreCase) })
    $bad = @($pre | Where-Object { -not ([string]::Equals($_.Name, 'VAULT_ADDR', [StringComparison]::OrdinalIgnoreCase) -and (& $eq $_.Value $vaultAddr)) } | ForEach-Object { $_.Name })
    $pre = $null
    if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_* 환경 변수가 이미 있다: $($bad -join ', ') — 블록은 건드리지 않았다(이름만 · 값 미출력). 확인 뒤 새 창에서 다시(VAULT_ADDR=$vaultAddr 만 허용 · 아무것도 묻지 않았다)"; $end = 'r1s=STOP vault-env'; return }
    $vcs = @(Get-Command vault -ErrorAction SilentlyContinue)
    if ($vcs.Count -eq 0) { Write-Host 'STOP vault CLI 를 찾을 수 없다(PATH) — 설치 · PATH 확인(아무것도 묻지 않았다)'; $end = 'r1s=STOP vault-cli-missing'; return }
    if (-not (& $eq ([string]$vcs[0].CommandType) 'Application')) { Write-Host "STOP vault 의 첫 해석이 실행 파일(Application)이 아니다($(& $clean ([string]$vcs[0].CommandType))) — 같은 이름의 함수 · 별칭이 가리면 root 토큰이 그쪽으로 간다. 그 정의를 걷어낸 새 창에서 다시(아무것도 묻지 않았다)"; $end = 'r1s=STOP vault-cli-not-application'; return }
    # 보정 2026-12-17(위 두 줄은 T098 사본 그대로 · 이 한 줄만 더했다): PATH 앞쪽의 vault.cmd · vault.bat 도 Application 으로 풀린다 — 첫 해석의 파일이 vault.exe 여야 한다
    if (-not ([string]$vcs[0].Source).EndsWith('\vault.exe', [StringComparison]::OrdinalIgnoreCase)) { Write-Host "STOP vault 의 첫 해석이 vault.exe 가 아니다($(& $clean (& $tilde $vcs[0].Source))) — PATH 앞쪽의 같은 이름 스크립트(vault.cmd · vault.bat 등)가 먼저 풀리면 root 토큰이 그 스크립트로 간다. 그 파일을 걷어내거나 PATH 를 고친 새 창에서 다시(아무것도 묻지 않았다)"; $end = 'r1s=STOP vault-cli-not-application'; return }
    $ver = @(vault version 2>$null)
    $global:LASTEXITCODE = 0
    $verLine = '(버전 출력 없음)'
    if ($ver.Count -gt 0) { $verLine = & $clean ([string]$ver[0]).Trim() }
    Write-Host "INFO vault CLI: $verLine · $([string]$vcs[0].CommandType) $(& $tilde $vcs[0].Source) — 판정 전용(쓰기 0)"
    $addrOwned = -not (Test-Path Env:VAULT_ADDR)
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
    if ($ini -isnot [bool] -or $sea -isnot [bool]) { Write-Host "WAIT Vault 에 닿지 않았거나 status 응답을 해석하지 못했다(exit=$rc) — 창 C port-forward 를 확인하고 다시 돌린다(root 토큰은 아직 묻지 않았다)"; $end = 'r1s=WAIT vault-unreachable'; return }
    if (-not $ini) { Write-Host 'STOP Vault 미초기화 — vault-unseal.md 확인(root 토큰은 아직 묻지 않았다)'; $end = 'r1s=STOP vault-uninitialized'; return }
    if ($sea) { Write-Host 'STOP Vault sealed — vault-unseal.md §1 · §2 확인(root 토큰은 아직 묻지 않았다)'; $end = 'r1s=STOP vault-sealed'; return }
    if ($rc -ne 0) { Write-Host "STOP vault status 가 unsealed 인데 exit=$rc — 판단 불가(root 토큰은 아직 묻지 않았다)"; $end = 'r1s=STOP vault-status'; return }
    $cn = [string](& $prop $st 'cluster_name')
    if (-not (& $eq $cn $clusterName)) { Write-Host "STOP Vault cluster_name = $(if ($cn.Length -gt 0) { & $clean $cn } else { '(없음)' }) — 기대 $clusterName(이 클러스터의 Vault 가 아니다 — 창 C 의 kubeconfig · 컨텍스트를 확인하고 사용자에게 보고 · root 토큰은 아직 묻지 않았다)"; $end = 'r1s=STOP vault-identity'; return }
    Write-Host "OK   Vault 도달 · 초기화됨 · unsealed · cluster_name = $clusterName(seal type=$(& $clean (& $prop $st 'type')) · server $(& $clean (& $prop $st 'version')))"
    # ---------- 3) root 토큰(정지점 — 보안 입력) ----------
    $stage = 'root-token'
    $tok = ([string](& $readSecret 'root 토큰(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)')).Trim()
    if ($tok.Length -eq 0) { $tok = $null; Write-Host 'STOP 빈 입력 — 중단(아무것도 읽지 않았다)'; $end = 'r1s=STOP input-empty(root-token)'; return }
    if ($tok -cnotmatch '\Ahvs\.[\x21-\x7E]+\z') { $tok = $null; Write-Host 'STOP 입력이 Vault 토큰 꼴(hvs. 로 시작하는 공백 없는 ASCII)이 아니다 — 다른 항목을 붙여 넣었다. Vault 로 보내지 않았다'; $end = 'r1s=STOP token-form'; return }
    $tokenOwned = $true
    $env:VAULT_TOKEN = $tok
    $tok = $null
    $tl = @(vault token lookup "-format=json" 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $pol = @()
    if ($rc -eq 0) { $pol = @(& $prop (& $prop (& $parseJson $tl) 'data') 'policies') }
    $tl = $null
    if ($rc -ne 0) { Write-Host "STOP root 토큰 확인 실패(token lookup exit=$rc) — 비밀번호 관리자 항목 · 창 C 확인"; $end = 'r1s=STOP token-lookup'; return }
    if (-not (& $has $pol 'root')) { Write-Host 'STOP 토큰 정책에 root 가 없다 — 이 블록은 root 토큰 전용이다'; $end = 'r1s=STOP token-not-root'; return }
    Write-Host 'OK   토큰 정책에 root 포함 — 판정(읽기 전용)을 시작한다'
    # ---------- 4) 대상 env 정지점(root 토큰 확인 뒤 · 가려진 입력 — dev | prod 그대로 · 그 밖 = 중단 · 이 실행은 그 env 의 경로 하나만 읽는다) ----------
    $stage = 'env'
    $envSel = [string](& $pickEnv '대상 env — dev 또는 prod 를 그대로 입력 후 Enter(입력은 가려진다 · 대소문자 구분 · 그 외 입력 = 중단 · dev 먼저 — 이 실행은 그 env 의 경로 하나만 읽는다)')
    if ($envSel.Length -eq 0) { Write-Host 'STOP 대상 env 가 dev · prod 가 아니다 — 중단(입력은 내지 않는다 · 경로를 읽지 않았다). 새 창 D 에서 다시'; $end = 'r1s=STOP aborted(env)'; return }
    $p = $paths[$envSel]
    Write-Host "OK   대상 env = $envSel — 경로 $p 하나만 읽는다(쓰기 0)"
    # ---------- 5) 판정(읽기 전용 — 키 이름과 dsn 의 분류만 · 값 · 해시 · 길이 0 · 재시도 0) ----------
    $stage = 'judge'
    $s = & $state $p
    if (& $eq $s.kind 'error') { Write-Host "STOP $p — $($s.why) · 재시도하지 않는다(일시 오류여도 사람이 보고 다시 돌린다)"; $end = "r1s=STOP env=$envSel read-error(metadata)"; return }
    if (& $eq $s.kind 'dead') { Write-Host "STOP $p — $($s.why) · 사람 판정(되살리거나 지우지 않는다)"; $end = "r1s=STOP env=$envSel dead(version=$($s.cv))"; return }
    if (& $eq $s.kind 'absent') { Write-Host "STOP $p — 경로가 없다(T075 W-2 가 dev · prod 모두 dsn 빈 값 v1 을 넣었다 — 없으면 ExternalSecret identity-admin-env 가 SecretSyncedError · 사람 판정 · 만들지 않는다)"; $end = "r1s=STOP env=$envSel absent"; return }
    $r = & $readDsn $p
    if ($null -eq $r.names) { Write-Host "STOP $p — live v$($s.cv) 인데 키를 읽지 못했다($($r.why))"; $end = "r1s=STOP env=$envSel read-error(kv-get)"; return }
    $k = & $sameSet $r.names $keys
    $dc = [string]$r.dsn
    $r = $null
    if (-not $k.ok) { Write-Host "STOP $p — live v$($s.cv) 의 키 셋이 dsn 하나가 아니다(모자람: $(if ($k.miss.Count) { $k.miss -join ' · ' } else { '없음' }) · 여분 $($k.extra)개 — 여분 이름 · 값 미출력 · 사람 판정)"; $end = "r1s=STOP env=$envSel present-unexpected"; return }
    if (& $eq $dc 'not-string') { Write-Host "STOP $p — live v$($s.cv) 의 dsn 이 문자열이 아니다(수 · null · 배열 · 객체 · 참거짓 — 값 미출력 · 사람 판정)"; $end = "r1s=STOP env=$envSel present-unexpected"; return }
    if (-not ((& $eq $dc 'empty') -or (& $eq $dc 'set'))) { Write-Host "STOP $p — live v$($s.cv) 의 dsn 이 빈 문자열도 · 공백 없는 인쇄 가능 ASCII 도 아니다(공백 · 제어 문자 · 비 ASCII — 값 · 길이 미출력 · 사람 판정)"; $end = "r1s=STOP env=$envSel present-unexpected"; return }
    Write-Host "JUDGE $p — live v$($s.cv) · 키 dsn 하나 정확 · dsn=$dc(값 · 해시 · 길이 미출력)"
    $end = "r1s=present(env=$envSel, keys=dsn, dsn=$dc, version=$($s.cv))" }
  finally {
    if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }
    if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }
    Remove-Variable tok, tl, pol, st, so, s, r, k, dc, envSel, p, pre, bad, ver, verLine, cn -ErrorAction SilentlyContinue
    try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (Test-Path "$HOME/.vault-token") { Write-Warning '~/.vault-token 이 생겼다 — 즉시 지우고 원인 확인' }
    if (-not $end) { $end = "r1s=STOP error($stage)" }
    if ($end.StartsWith('r1s=present(', [StringComparison]::Ordinal)) { Write-Host '창 종료 체크리스트(블록 README §4 · 창 D): 이 창을 닫는다 · 다음 = 끝 줄에 따라(dsn=empty = W 전 — 블록 W 는 결정 U-2 뒤에 만든다 · dsn=set = W 뒤 — 어느 쪽이든 끝 줄을 컨트롤러에게 붙인다) · 창 C port-forward 는 다음 블록이 남았으면 그대로 · 마지막 블록 뒤면 종료(Ctrl+C)' }
    else { Write-Host '창 종료 체크리스트(블록 README §4 · 창 D): 이 창을 닫는다 · 다음 = 바로 위 STOP · WAIT 안내와 블록 README §4 실패 표(덮어쓰지 않는다 · vault kv get 으로 값을 화면에 내지 않는다) · 끝 줄을 컨트롤러에게 붙인다' }
    Write-Host $end
  }
}
