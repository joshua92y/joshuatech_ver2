& {
  # ===== T080 블록 W — kv platform/authentik 시드(secret_key · bootstrap_token · bootstrap_password) · 창 D · 운영자 =====
  # 설계: specs/003-platform-foundation/design/t080-design.md D7-1 · D7-3(이 블록) · C-7 · D6 · §5-4 #5 · #6. 선례 = t075-blocks/w2-kv-seed.ps1(꼴만 — 값 · 경로는 T080 설계).
  # 계약: data-model.md §8 kv platform/authentik = secret_key · bootstrap_password · bootstrap_token(dm:159). 소비 = ES authentik-secret-key(server · worker) · authentik-bootstrap(worker).
  # ⚠ 받아들인 위험(사용자 결정 2026-12-03 — 설계 §0-1 Q4): bootstrap_token = 만료 없는 superuser API 토큰 · bootstrap_password = akadmin 평문 비밀번호 — G2 전 bootstrap 정리(LX9 — 아래 줄)에서 지운다.
  # ⚠ (r5c — U-7 · Q4′ 2026-12-07) 이 블록이 쓴 bootstrap 두 값은 G1 전용 — 블록 X2 가 지운다(LX9 — G2 전 정리 · 설계 §5-2 · D9 LX0–LX11).
  # ⚠ secret_key 를 다시 만들지 않는다(-cas=0 — 이미 있으면 쓰기 0 · 바꾸면 모든 세션이 무효이고 embedded outpost 의 API 자격이기도 하다).
  # ⚠ akadmin 로그인 · TOTP 등록 · 교체 때 비밀번호는 블록 RV 가 꺼낸다 — 이 블록은 값을 내지 않는다 · 비밀번호 관리자에 사본을 두지 않는다(C-7 · P-20).
  # 정지점(입력 순서): ① root 토큰(보안 입력) ② seed(쓰기 확인 — 쓸 것이 없으면 나오지 않는다 · 대소문자 구분). 비밀번호 입력 정지점은 없다(블록이 만든다).
  # 판정 단계(② 앞 · 블록 R 과 같은 규칙): absent 가 아니면 쓰기 0 — present(키 셋 정확) = w1=SKIP present · 그 밖 = STOP.
  # 값(모두 RandomNumberGenerator · ② 뒤에 만든다): secret_key = 60바이트 → base64(80자 · 개행 없음) · bootstrap_token = 48바이트 → base64url(64자 · 패딩 없음) ·
  #   bootstrap_password = 36바이트 → base64url(48자 · 패딩 없음). 셋이 서로 다르다 — 길이가 달라 문자열은 늘 다르므로 RNG 바이트의 앞 36바이트(가장 짧은 길이)를 Ordinal 로 대조한다
  #   (같은 흐름을 되풀이하는 RNG 고장 탐지 — 같으면 그 값만 다시 만들고 그래도 같으면 STOP rng · 빌더 판단 · B2-log).
  # 쓰기: vault kv put -cas=0 kv/platform/authentik -(JSON stdin — 세 키 · argv 에 값 0) → 되읽기: kv get → data.data 키 셋 정확히 셋 · 값마다 SHA-256 Ordinal 일치 · metadata.version = 1
  # 응답 유실: put 종료 코드가 0 이 아니면 값 없이 다시 판정한다 — metadata 없음 = 쓰지 않음(FAIL — 다시 돌려도 된다) / v1 + 되읽기 해시 일치 = 기록됨(응답 유실 — 이 실행의 값) /
  #   v1 인데 다름 = 경합 STOP race / 그 밖 = 결과 미확인 STOP unconfirmed
  # 끝 줄: w1=PASS kv/platform/authentik v1 keys=3 readback=match password=rng48 | w1=SKIP present | w1=STOP <분류> | w1=FAIL <분류> | w1=WAIT <분류>
  # 다음: 블록 R(r1=present(…, version=1)) → L5 스냅샷(platform-backup.sh --pre-upgrade — Vault 스냅샷에 secret_key 첫 사본)
  # 사전 · 창 · 실행 · 원칙: 블록 R 머리 주석과 같다(창 C port-forward 18200 · 창 D · pwsh -NoProfile -File '<이 파일의 절대 경로>').
  # 모의 하네스: pwsh -NoProfile -File <저장소>/specs/003-platform-foundation/design/t080-blocks/harness.ps1 -Only 'W-*,CB-W-*,ST-*-W'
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
  $clipWarn = '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 비밀번호 관리자의 클립보드 지우기 또는 Set-Clipboard -Value $null 로 직접 비운다'
  $end = ''
  $stage = 'start'
  $tokenOwned = $false
  $addrOwned = $false
  $bk = $null
  $bt = $null
  $bp = $null
  $errTop = $null
  if ($Error.Count -gt 0) { $errTop = $Error[0] }
  try {
    # ---------- 헬퍼(값을 출력하지 않는다 — 돌려주는 것은 판정 · 불리언 · 해시뿐이고 해시도 출력하지 않는다) ----------
    $eq = { param($a, $b) [string]::Equals([string]$a, [string]$b, [StringComparison]::Ordinal) }
    $has = { param($list, $x) foreach ($i in @($list)) { if (& $eq $i $x) { return $true } }; $false }
    $sha = { param($s) [Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData([System.Text.Encoding]::UTF8.GetBytes([string]$s))) }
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
    $stopWord = { param($msg, $word)
      try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
      $ans = Read-Host "$msg — 진행하려면 $word 입력 후 Enter(입력은 가려진다 · 대소문자 구분 · 그 외 입력 = 중단)" -MaskInput
      [string]::Equals([string]$ans, [string]$word, [StringComparison]::Ordinal) }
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
    # RNG 바이트 앞 36바이트의 SHA-256(서로 다름 대조용 — 출력하지 않는다)
    $pfx = { param($b) [Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData([byte[]]$b[0..35])) }
    # ---------- 0) 창 전제 — 모듈 로깅 4키 가드 + 실효 확인이 첫 단계 ----------
    $stage = 'module-logging'
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다(아무것도 묻지 않았다)'
      $end = 'w1=STOP pwsh-version'; return }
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
      $end = 'w1=STOP module-logging'; return }
    # ---------- 1) 클립보드 점검(root 토큰 정지점 · Vault 호출보다 먼저) ----------
    $stage = 'clipboard'
    $cs = [string](& $clipCheck)
    if ($cs.Length -gt 0) { $end = "w1=STOP $cs"; return }
    # ---------- 2) Vault 전제 · 도달(토큰 없이) ----------
    $stage = 'vault'
    if (Test-Path "$HOME/.vault-token") { Write-Host 'STOP ~/.vault-token 이 있다 — vault login 흔적. 원인을 확인하고 지운 뒤 다시(아무것도 묻지 않았다)'; $end = 'w1=STOP vault-token-file'; return }
    $pre = @(Get-ChildItem Env: | Where-Object { $_.Name.StartsWith('VAULT_', [StringComparison]::OrdinalIgnoreCase) })
    $bad = @($pre | Where-Object { -not ([string]::Equals($_.Name, 'VAULT_ADDR', [StringComparison]::OrdinalIgnoreCase) -and (& $eq $_.Value $vaultAddr)) } | ForEach-Object { $_.Name })
    $pre = $null
    if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_* 환경 변수가 이미 있다: $($bad -join ', ') — 블록은 건드리지 않았다. 확인 뒤 새 창에서 다시(VAULT_ADDR=$vaultAddr 만 허용 · 아무것도 묻지 않았다)"; $end = 'w1=STOP vault-env'; return }
    $vcs = @(Get-Command vault -ErrorAction SilentlyContinue)
    if ($vcs.Count -eq 0) { Write-Host 'STOP vault CLI 를 찾을 수 없다(PATH) — 설치 · PATH 확인(아무것도 묻지 않았다)'; $end = 'w1=STOP vault-cli-missing'; return }
    $ver = @(vault version 2>$null)
    $global:LASTEXITCODE = 0
    $verLine = '(버전 출력 없음)'
    if ($ver.Count -gt 0) { $verLine = & $clean ([string]$ver[0]).Trim() }
    Write-Host "INFO vault CLI: $verLine · $([string]$vcs[0].CommandType) $(& $tilde $vcs[0].Source) — JSON stdin 꼴은 T045 · T054 · T056 · T057 · T075 블록의 되읽기 해시 일치로 확인한 꼴이다"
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
    if ($ini -isnot [bool] -or $sea -isnot [bool]) { Write-Host "WAIT Vault 에 닿지 않았거나 status 응답을 해석하지 못했다(exit=$rc) — 창 C port-forward 를 확인하고 다시 돌린다(root 토큰은 아직 묻지 않았다)"; $end = 'w1=WAIT vault-unreachable'; return }
    if (-not $ini) { Write-Host 'STOP Vault 미초기화 — vault-unseal.md 확인(root 토큰은 아직 묻지 않았다)'; $end = 'w1=STOP vault-uninitialized'; return }
    if ($sea) { Write-Host 'STOP Vault sealed — vault-unseal.md §1 · §2 확인(root 토큰은 아직 묻지 않았다)'; $end = 'w1=STOP vault-sealed'; return }
    if ($rc -ne 0) { Write-Host "STOP vault status 가 unsealed 인데 exit=$rc — 판단 불가(root 토큰은 아직 묻지 않았다)"; $end = 'w1=STOP vault-status'; return }
    Write-Host "OK   Vault 도달 · 초기화됨 · unsealed(server $(& $clean (& $prop $st 'version')))"
    # ---------- 3) root 토큰(정지점 ① — 보안 입력) ----------
    $stage = 'root-token'
    $tok = ([string](& $readSecret 'root 토큰(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)')).Trim()
    if ($tok.Length -eq 0) { $tok = $null; Write-Host 'STOP 빈 입력 — 중단(아무것도 쓰지 않았다)'; $end = 'w1=STOP input-empty(root-token)'; return }
    if ($tok -cnotmatch '\Ahvs\.[\x21-\x7E]+\z') { $tok = $null; Write-Host 'STOP 입력이 Vault 토큰 꼴(hvs. 로 시작하는 공백 없는 ASCII)이 아니다 — 다른 항목을 붙여 넣었다. Vault 로 보내지 않았다 · 아무것도 쓰지 않았다'; $end = 'w1=STOP token-form'; return }
    $tokenOwned = $true
    $env:VAULT_TOKEN = $tok
    $tok = $null
    $tl = @(vault token lookup "-format=json" 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $pol = @()
    if ($rc -eq 0) { $pol = @(& $prop (& $prop (& $parseJson $tl) 'data') 'policies') }
    $tl = $null
    if ($rc -ne 0) { Write-Host "STOP root 토큰 확인 실패(token lookup exit=$rc) — 비밀번호 관리자 항목 · 창 C 확인. 아무것도 쓰지 않았다"; $end = 'w1=STOP token-lookup'; return }
    if (-not (& $has $pol 'root')) { Write-Host 'STOP 토큰 정책에 root 가 없다 — 이 블록은 root 토큰 전용이다. 아무것도 쓰지 않았다'; $end = 'w1=STOP token-not-root'; return }
    Write-Host 'OK   토큰 정책에 root 포함 — 쓰기 보호 판정(읽기 전용)을 시작한다'
    # ---------- 4) 판정(블록 R 과 같은 규칙 — absent 가 아니면 쓰기 0) ----------
    $stage = 'judge'
    $s = & $state $kvPath
    if (& $eq $s.kind 'error') { Write-Host "STOP $kvPath — $($s.why) · 쓰기 0(사람 판정)"; $end = 'w1=STOP read-error(metadata)'; return }
    if (& $eq $s.kind 'dead') { Write-Host "STOP $kvPath — $($s.why) · metadata 가 있어 -cas=0 으로 쓸 수 없다 · 쓰기 0(사람 판정 · 덮어쓰지 않는다)"; $end = "w1=STOP dead(version=$($s.cv))"; return }
    if (& $eq $s.kind 'live') {
      $r = & $readKeys $kvPath
      if ($null -eq $r.names) { Write-Host "STOP $kvPath — live v$($s.cv) 인데 키를 읽지 못했다($($r.why)) · 쓰기 0"; $end = 'w1=STOP read-error(kv-get)'; return }
      $k = & $sameSet $r.names @('bootstrap_password', 'bootstrap_token', 'secret_key')
      $r = $null
      if (-not $k.ok) { Write-Host "STOP $kvPath — live v$($s.cv) 의 키 셋이 셋이 아니다(모자람: $(if ($k.miss.Count) { $k.miss -join ' · ' } else { '없음' }) · 여분 $($k.extra)개 — 이름 · 값 미출력) · 쓰기 0(사람 판정)"; $end = 'w1=STOP present-unexpected'; return }
      Write-Host "SKIP $kvPath — 이미 v$($s.cv) · 키 셋 정확(값 미출력) — secret_key 를 다시 만들지 않는다(CAS 0 · 회전이 아니다) · 쓰기 0"
      $end = 'w1=SKIP present'; return }
    Write-Host "PLAN $kvPath — absent → 생성 예정(-cas=0 · 키 secret_key · bootstrap_token · bootstrap_password · 값은 정지점 뒤에 이 블록이 만든다 · 화면에 나오지 않는다)"
    # ---------- 5) 쓰기 확인(정지점 ② — 값은 아직 만들지도 않았다) ----------
    $stage = 'seed'
    if (-not (& $stopWord "쓰기 확인: $kvPath 를 -cas=0 으로 한 번 쓴다(그 사이 생겼으면 거부 — 덮어쓰기 없음)" 'seed')) { Write-Host 'STOP 정지점에서 중단 — kv 쓰기 0건 · 값을 만들지 않았다'; $end = 'w1=STOP aborted(seed)'; return }
    # ---------- 6) 값(RNG) → 서로 다름(앞 36바이트) → 꼴 ----------
    $stage = 'rng'
    $bk = [Security.Cryptography.RandomNumberGenerator]::GetBytes(60)
    $bt = [Security.Cryptography.RandomNumberGenerator]::GetBytes(48)
    $bp = [Security.Cryptography.RandomNumberGenerator]::GetBytes(36)
    $hk = & $pfx $bk
    if (& $eq (& $pfx $bt) $hk) {
      [Array]::Clear($bt, 0, $bt.Length)
      $bt = [Security.Cryptography.RandomNumberGenerator]::GetBytes(48)
      if (& $eq (& $pfx $bt) $hk) { Write-Host 'STOP RNG 가 같은 값을 되풀이했다(bootstrap_token · 다시 만들어도 같음) — 생성기 이상 신호 · 쓰지 않았다(사용자에게 보고)'; $end = 'w1=STOP rng'; return } }
    $ht = & $pfx $bt
    $hp = & $pfx $bp
    if ((& $eq $hp $hk) -or (& $eq $hp $ht)) {
      [Array]::Clear($bp, 0, $bp.Length)
      $bp = [Security.Cryptography.RandomNumberGenerator]::GetBytes(36)
      $hp = & $pfx $bp
      if ((& $eq $hp $hk) -or (& $eq $hp $ht)) { Write-Host 'STOP RNG 가 같은 값을 되풀이했다(bootstrap_password · 다시 만들어도 같음) — 생성기 이상 신호 · 쓰지 않았다(사용자에게 보고)'; $end = 'w1=STOP rng'; return } }
    $hk = $null; $ht = $null; $hp = $null
    $sk = [Convert]::ToBase64String($bk)
    $tk = [Convert]::ToBase64String($bt).TrimEnd('=').Replace('+', '-').Replace('/', '_')
    $pw = [Convert]::ToBase64String($bp).TrimEnd('=').Replace('+', '-').Replace('/', '_')
    [Array]::Clear($bk, 0, $bk.Length); [Array]::Clear($bt, 0, $bt.Length); [Array]::Clear($bp, 0, $bp.Length)
    if ($sk -cnotmatch '\A[A-Za-z0-9+/]{80}\z' -or $tk -cnotmatch '\A[A-Za-z0-9_-]{64}\z' -or $pw -cnotmatch '\A[A-Za-z0-9_-]{48}\z') { $sk = $null; $tk = $null; $pw = $null; Write-Host 'STOP 만든 값이 설계 꼴(80 · 64 · 48자)이 아니다 — 쓰지 않았다(생성기 이상 신호)'; $end = 'w1=STOP rng-form'; return }
    $want = [ordered]@{ bootstrap_password = (& $sha $pw); bootstrap_token = (& $sha $tk); secret_key = (& $sha $sk) }
    $json = [ordered]@{ bootstrap_password = $pw; bootstrap_token = $tk; secret_key = $sk } | ConvertTo-Json -Compress
    $sk = $null; $tk = $null; $pw = $null
    # ---------- 7) 쓰기(-cas=0 · JSON stdin) → 응답 유실이면 값 없이 재판정 ----------
    $stage = 'put'
    $null = $json | vault kv put "-cas=0" $kvPath - 2>$null
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $json = $null
    $lost = $false
    if ($rc -ne 0) {
      $m = & $state $kvPath
      if (& $eq $m.kind 'absent') { Write-Host "FAIL put 이 거부됐다(exit=$rc) · 재판정 metadata 없음 = 쓰지 않았다 — 원인(권한 · 연결)을 확인한 뒤 다시 돌려도 된다"; $end = 'w1=FAIL put-rejected(not-written)'; return }
      if (-not ((& $eq $m.kind 'live') -and $m.cv -eq 1)) { Write-Host "STOP put exit=$rc · 재판정 $($m.kind)(current_version=$($m.cv)) — 결과 미확인(지우지 말고 블록 R 로 본다 · 사람 판정)"; $end = 'w1=STOP unconfirmed'; return }
      $lost = $true
      Write-Host "INFO put exit=$rc · 재판정 live v1 — 되읽기로 이 실행의 값인지 가른다" }
    # ---------- 8) 되읽기(키 셋 정확히 셋 · SHA-256 Ordinal · metadata.version = 1) ----------
    $stage = 'readback'
    $o = @(vault kv get "-format=json" $kvPath 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    if ($rc -ne 0 -or $o.Count -eq 0) { $o = $null; Write-Host "STOP 되읽기 실패(exit=$rc) — 기록 여부 미확인(지우지 말고 블록 R 로 본다)"; $end = 'w1=STOP readback-unread'; return }
    $jr = & $parseJson $o
    $o = $null
    $dd = & $prop (& $prop $jr 'data') 'data'
    $vno = & $prop (& $prop (& $prop $jr 'data') 'metadata') 'version'
    $jr = $null
    if ($null -eq $dd -or $dd -isnot [System.Management.Automation.PSCustomObject]) { $dd = $null; Write-Host 'STOP 되읽기 응답을 해석하지 못했다(원문 미출력) — 블록 R 로 본다'; $end = 'w1=STOP readback-unread'; return }
    $kc = & $sameSet @($dd.PSObject.Properties | ForEach-Object { $_.Name }) @('bootstrap_password', 'bootstrap_token', 'secret_key')
    $badHash = @()
    if ($kc.ok) { foreach ($kn in @($want.Keys)) { if (-not (& $eq (& $sha (& $prop $dd $kn)) $want[$kn])) { $badHash += $kn } } }
    $dd = $null
    $want = $null
    if (-not $kc.ok -or $badHash.Count -gt 0 -or [string]$vno -cne '1') {
      if ($lost) { Write-Host 'STOP put 응답 유실 뒤 재판정 v1 의 값이 이 실행의 값과 다르다 = 다른 기록자(경합 · 값 · 해시 미출력) — 덮어쓰지 않았다'; $end = 'w1=STOP race'; return }
      if (-not $kc.ok) { Write-Host "FAIL 되읽기 키 셋이 셋이 아니다(모자람 $($kc.miss.Count) · 여분 $($kc.extra) — 이름 · 값 미출력)"; $end = 'w1=FAIL readback(keys)'; return }
      if ($badHash.Count -gt 0) { Write-Host "FAIL 되읽기 해시 불일치($($badHash -join ' · ') — 값 · 해시 미출력)"; $end = 'w1=FAIL readback(hash)'; return }
      Write-Host "FAIL 되읽기 metadata.version 이 1 이 아니다($(& $clean $vno))"; $end = 'w1=FAIL readback(version)'; return }
    Write-Host "OK   $kvPath v1 — 키 셋 정확 · 값마다 SHA-256 일치(값 · 해시 미출력)$(if ($lost) { ' · put 응답 유실 뒤 되읽기로 이 실행의 값임을 확인' })"
    $end = 'w1=PASS kv/platform/authentik v1 keys=3 readback=match password=rng48'
    if ($lost) { $end += ' (response-lost — readback)' } }
  finally {
    if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }
    if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }
    if ($null -ne $bk) { [Array]::Clear($bk, 0, $bk.Length) }
    if ($null -ne $bt) { [Array]::Clear($bt, 0, $bt.Length) }
    if ($null -ne $bp) { [Array]::Clear($bp, 0, $bp.Length) }
    Remove-Variable sk, tk, pw, json, want, dd, jr, o, bk, bt, bp, hk, ht, hp, tok, tl, pol, st, so, s, r, k, m, kc, pre, bad, ver, verLine -ErrorAction SilentlyContinue
    try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (Test-Path "$HOME/.vault-token") { Write-Warning '~/.vault-token 이 생겼다 — 즉시 지우고 원인 확인' }
    Write-Host '창 종료 체크리스트(런북 bootstrap.md §3 T080 · 창 D): 창 C port-forward 종료(Ctrl+C) · 이 창을 닫는다 · 다음 = 블록 R(새 프로세스) → L5 스냅샷 · 끝 줄을 컨트롤러에게 붙인다'
    if (-not $end) { $end = "w1=STOP error($stage)" }
    Write-Host $end
  }
}
