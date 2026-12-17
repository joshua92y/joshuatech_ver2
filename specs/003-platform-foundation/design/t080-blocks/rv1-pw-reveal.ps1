& {
  # ===== T080 블록 RV — akadmin 비밀번호(kv platform/authentik bootstrap_password) 꺼내기 · 창 D · 운영자 =====
  # 설계: specs/003-platform-foundation/design/t080-design.md D7-1 · D7-3a(이 블록) · C-7 · §0-5 #4(명시 확인) · §5-4 #5 · #6 · #8 · #9 · #12.
  # 쓰임(r5c — U-7 · UJ-1): L11(akadmin UI 로그인 · TOTP 등록 — 선택) · LX7(필수 — 블록 X revoke(LX6) 뒤 옛 bootstrap 비밀번호로 port-forward UI 에 들어가
  #   akadmin 비밀번호를 운영자 UI 로 바꾸는 로그인 · 옛 T116 3단계가 정리 안으로 옮겨 왔다) — 둘 다 블록 X2(LX9) 전이다. LX9 뒤에는 키가 없어 rv=FAIL read(exit=<rc>)로
  #   끝난다(클립보드 쓰기 0 · 하네스 RV-X01 · 코드 바뀜 0). LX7 에서 이 블록은 ① · ②(옛 비밀번호 로그인)에만 든다 — 새 값의 복사 둘(④ 넣기 · ⑤ 사생활 창 확인)은 이 블록 밖이고
  #   ⑧(Set-Clipboard -Value $null)이 비운다(설계 D7-3a · D9 LX7). 판정 블록 R 과 섞지 않는 따로 부르는 꺼내기 블록이다 —
  #   블록 R 에는 값을 올리는 코드 경로가 없다(클립보드는 빈 값 비움만) · 값을 클립보드에 올리는 블록은 RV 하나다(블록 X 는 값을 올리지 않는다).
  # 정지점(입력 순서): ① reveal(타자 단어 · 대소문자 구분) ② root 토큰(보안 입력 — 아래 1 의 클립보드 점검을 지난 뒤에만 묻는다: root 토큰도 보통 클립보드로 붙여 넣는다)
  # 순서: 모듈 로깅 가드 → ① → 1. 클립보드 점검(D7-1 공통 함수 — 켜짐 · 판독 불가면 STOP · root 토큰 입력 · Vault 호출 0) → STA 확인 → Vault 도달 → ② →
  #   2. vault kv get -field=bootstrap_password 의 stdout 을 변수로만 받는다(다른 키 · 전체 JSON 0) → VAULT_TOKEN 을 바로 지운다 → 꼴 ^[A-Za-z0-9_-]{48}$ (어긋나면 올리지 않고 FAIL form)
  #   3. 클립보드에 올린다 — 값(UnicodeText)과 함께 문서화된 제외 형식 셋: ExcludeClipboardContentFromMonitorProcessing(기록 · 동기화 모두 제외) · CanIncludeInClipboardHistory = 0 ·
  #      CanUploadToCloudClipboard = 0(Microsoft Learn 「Cloud Clipboard and Clipboard History Formats」 — DWORD = 4바이트 LE MemoryStream · Set-Clipboard 는 이 형식을 넣지 못한다).
  #      방법 = System.Windows.Forms.DataObject + Clipboard.SetDataObject(…, $true)(pwsh 7.6 기본 STA — §5-4 #9 실측 꼴). 형 셋(Console · Windows.Forms.Clipboard)은 짧은 이름으로 쓴다
  #      (모의 하네스가 형 가속기로 가짜에 묶는 이름 — 실행 때는 System. 접두로 실물에 풀린다).
  #   4. done 입력(끝 신호 — 정지점이 아니다 · 화면에 보이지 않는다) 또는 120 s 가운데 먼저 오는 것 → 비우고 Get-Clipboard 가 빈 값인지 본다(아니면 한 번 더 비우고 WARN).
  #      Read-Host 에는 시한이 없어 [Console]::KeyAvailable 을 200 ms 간격으로 폴링한다(시계 = Get-Date · 간격 = Start-Sleep).
  # finally(Ctrl+C · 예외 포함): 첫 문장이 클립보드 비움이다 — about_Try_Catch_Finally(PowerShell 7.6) 「A finally block runs even if you use CTRL+C to stop the script」.
  #   Ctrl+C 뒤에는 finally 의 출력(끝 줄)이 보이지 않을 수 있다(같은 문서 — 하네스는 출력이 아니라 모의 클립보드 비움 사건으로 판정한다 · §5-4 #8).
  #   창 닫기 · 프로세스 종료에는 finally 가 돌지 않아 값이 클립보드에 남는다 → 런북 한 줄 「RV 를 창 닫기로 끝냈으면 Set-Clipboard -Value $null」.
  # 끝 줄: rv=DONE cleared=<done|timeout> | rv=STOP <분류> | rv=FAIL <분류> | rv=WAIT <분류>
  # 쓰지 않는 것: argv · 파일 · 전사 · 화면의 값 0 · 해시 0 · vault kv get 전체 JSON 0(-field 하나만) · 비밀번호 관리자에 사본 0(C-7).
  # 사전 · 창 · 실행: 블록 R 머리 주석과 같다(창 C port-forward 18200 · 창 D 체크리스트 — 클립보드 기록 0 · pwsh -NoProfile -File '<이 파일의 절대 경로>').
  # 모의 하네스: pwsh -NoProfile -File <저장소>/specs/003-platform-foundation/design/t080-blocks/harness.ps1 -Only 'RV-*,CB-RV-*,ST-*-RV'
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
  $waitSec = 120
  $clipWarn = '클립보드를 비우지 못했다 — 값이 클립보드에 남아 있을 수 있다. Win+V 기록 · Set-Clipboard -Value $null 로 직접 비운다'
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
    # ---------- 0) 창 전제 — 모듈 로깅 4키 가드 + 실효 확인이 첫 단계 ----------
    $stage = 'module-logging'
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다(아무것도 묻지 않았다)'
      $end = 'rv=STOP pwsh-version'; return }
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
      Write-Host "STOP PowerShell 모듈 로깅이 켜져 있거나 확인하지 못했다(정책 키 $($mlOn.Count) · 실효 켜짐: $($mlEff -join ', ') · 설정 파일(값 무관): $($mlCfgOn -join ', ') · 모듈 $($mlMods.Count)/2 · Management $($mlMgmt.Count)/1 · Core 스냅인 $(if ($null -ne $mlCore) { '확인' } else { '모름' }) · 사용자 설정 위치 $(if ($mlUser) { '확인' } else { '모름' })) — 켜진 채로는 kv 응답 원문이 이벤트 로그(4103)에 남는다. 끈 창 · PC 에서 다시(아무것도 묻지 않았다)"
      $end = 'rv=STOP module-logging'; return }
    # ---------- 1) 정지점 ① reveal ----------
    $stage = 'reveal'
    if (-not (& $stopWord "꺼내기 확인: $kvPath 의 bootstrap_password(akadmin)를 클립보드에 $waitSec 초까지 올린다(기록 · 동기화 제외 형식과 함께)" 'reveal')) { Write-Host 'STOP 정지점에서 중단 — Vault 호출 0 · 클립보드 쓰기 0'; $end = 'rv=STOP aborted(reveal)'; return }
    # ---------- 2) 클립보드 점검(정지점 ① 뒤 · ② 앞 — Vault 를 부르기 전) ----------
    $stage = 'clipboard'
    $cs = [string](& $clipCheck)
    if ($cs.Length -gt 0) { $end = "rv=STOP $cs"; return }
    $apt = [string][Threading.Thread]::CurrentThread.GetApartmentState()
    if (-not (& $eq $apt 'STA')) { Write-Host "FAIL 이 창의 아파트먼트가 STA 가 아니다($apt) — 클립보드 형식 셋을 올릴 수 없다. pwsh 를 -MTA 없이 새로 열고 다시(Vault 호출 0)"; $end = "rv=FAIL apartment($apt)"; return }
    # ---------- 3) Vault 전제 · 도달(토큰 없이) ----------
    $stage = 'vault'
    if (Test-Path "$HOME/.vault-token") { Write-Host 'STOP ~/.vault-token 이 있다 — vault login 흔적. 원인을 확인하고 지운 뒤 다시(아무것도 묻지 않았다)'; $end = 'rv=STOP vault-token-file'; return }
    $pre = @(Get-ChildItem Env: | Where-Object { $_.Name.StartsWith('VAULT_', [StringComparison]::OrdinalIgnoreCase) })
    $bad = @($pre | Where-Object { -not ([string]::Equals($_.Name, 'VAULT_ADDR', [StringComparison]::OrdinalIgnoreCase) -and (& $eq $_.Value $vaultAddr)) } | ForEach-Object { $_.Name })
    $pre = $null
    if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_* 환경 변수가 이미 있다: $($bad -join ', ') — 블록은 건드리지 않았다. 확인 뒤 새 창에서 다시(VAULT_ADDR=$vaultAddr 만 허용 · 아무것도 묻지 않았다)"; $end = 'rv=STOP vault-env'; return }
    $vcs = @(Get-Command vault -ErrorAction SilentlyContinue)
    if ($vcs.Count -eq 0) { Write-Host 'STOP vault CLI 를 찾을 수 없다(PATH) — 설치 · PATH 확인(아무것도 묻지 않았다)'; $end = 'rv=STOP vault-cli-missing'; return }
    $ver = @(vault version 2>$null)
    $global:LASTEXITCODE = 0
    $verLine = '(버전 출력 없음)'
    if ($ver.Count -gt 0) { $verLine = & $clean ([string]$ver[0]).Trim() }
    Write-Host "INFO vault CLI: $verLine · $([string]$vcs[0].CommandType) $(& $tilde $vcs[0].Source) — 꺼내기 전용(-field 하나 · 쓰기 0)"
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
    if ($ini -isnot [bool] -or $sea -isnot [bool]) { Write-Host "WAIT Vault 에 닿지 않았거나 status 응답을 해석하지 못했다(exit=$rc) — 창 C port-forward 를 확인하고 다시 돌린다(root 토큰은 아직 묻지 않았다)"; $end = 'rv=WAIT vault-unreachable'; return }
    if (-not $ini) { Write-Host 'STOP Vault 미초기화 — vault-unseal.md 확인(root 토큰은 아직 묻지 않았다)'; $end = 'rv=STOP vault-uninitialized'; return }
    if ($sea) { Write-Host 'STOP Vault sealed — vault-unseal.md §1 · §2 확인(root 토큰은 아직 묻지 않았다)'; $end = 'rv=STOP vault-sealed'; return }
    if ($rc -ne 0) { Write-Host "STOP vault status 가 unsealed 인데 exit=$rc — 판단 불가(root 토큰은 아직 묻지 않았다)"; $end = 'rv=STOP vault-status'; return }
    Write-Host "OK   Vault 도달 · 초기화됨 · unsealed(server $(& $clean (& $prop $st 'version')))"
    # ---------- 4) root 토큰(정지점 ② — 보안 입력) ----------
    $stage = 'root-token'
    $tok = ([string](& $readSecret 'root 토큰(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)')).Trim()
    if ($tok.Length -eq 0) { $tok = $null; Write-Host 'STOP 빈 입력 — 중단(아무것도 읽지 않았다)'; $end = 'rv=STOP input-empty(root-token)'; return }
    if ($tok -cnotmatch '\Ahvs\.[\x21-\x7E]+\z') { $tok = $null; Write-Host 'STOP 입력이 Vault 토큰 꼴(hvs. 로 시작하는 공백 없는 ASCII)이 아니다 — 다른 항목을 붙여 넣었다. Vault 로 보내지 않았다'; $end = 'rv=STOP token-form'; return }
    $tokenOwned = $true
    $env:VAULT_TOKEN = $tok
    $tok = $null
    $tl = @(vault token lookup "-format=json" 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $pol = @()
    if ($rc -eq 0) { $pol = @(& $prop (& $prop (& $parseJson $tl) 'data') 'policies') }
    $tl = $null
    if ($rc -ne 0) { Write-Host "STOP root 토큰 확인 실패(token lookup exit=$rc) — 비밀번호 관리자 항목 · 창 C 확인"; $end = 'rv=STOP token-lookup'; return }
    if (-not (& $has $pol 'root')) { Write-Host 'STOP 토큰 정책에 root 가 없다 — 이 블록은 root 토큰 전용이다'; $end = 'rv=STOP token-not-root'; return }
    # ---------- 5) -field 하나만 메모리로 → VAULT_TOKEN 즉시 제거 → 꼴 ----------
    $stage = 'read'
    $o = @(vault kv get "-field=bootstrap_password" $kvPath 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue
    $tokenOwned = $false
    if ($rc -ne 0) { $o = $null; Write-Host "FAIL kv 읽기 실패(kv get -field exit=$rc — 경로 · 키 · 권한) — 클립보드에 올리지 않았다"; $end = "rv=FAIL read(exit=$rc)"; return }
    if ($o.Count -ne 1) { $o = $null; Write-Host 'FAIL 값이 한 줄이 아니다 — 클립보드에 올리지 않았다(값 미출력)'; $end = 'rv=FAIL form'; return }
    $pw = [string]$o[0]
    $o = $null
    if ($pw -cnotmatch '\A[A-Za-z0-9_-]{48}\z') { $pw = $null; Write-Host 'FAIL 값 꼴이 48자 base64url 이 아니다(블록 W 가 만든 꼴이 아니다) — 클립보드에 올리지 않았다(값 미출력 · 사람 판정)'; $end = 'rv=FAIL form'; return }
    # ---------- 6) 클립보드에 올린다(값 + 제외 형식 셋) ----------
    $stage = 'clipboard-write'
    Add-Type -AssemblyName System.Windows.Forms
    $do = [Windows.Forms.DataObject]::new()
    $do.SetData([Windows.Forms.DataFormats]::UnicodeText, $true, $pw)
    foreach ($f in @('ExcludeClipboardContentFromMonitorProcessing', 'CanIncludeInClipboardHistory', 'CanUploadToCloudClipboard')) { $do.SetData($f, $false, [IO.MemoryStream]::new([byte[]]@(0, 0, 0, 0))) }
    $pw = $null
    try { [Windows.Forms.Clipboard]::SetDataObject($do, $true) }
    catch { $do = $null; Write-Host 'FAIL 클립보드에 올리지 못했다(다른 프로세스가 잡고 있다 등) — finally 가 비운다'; $end = 'rv=FAIL clipboard-write'; return }
    $do = $null
    Write-Host "OK   akadmin 비밀번호를 클립보드에 올렸다(기록 · 동기화 제외 형식 셋과 함께 · 값 미출력) — 브라우저에 붙여 넣은 뒤 done 입력 후 Enter(화면에 보이지 않는다) · $waitSec 초가 지나면 자동으로 비운다"
    # ---------- 7) done 또는 시한(키 폴링 — 끝 신호) ----------
    $stage = 'wait'
    try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
    $deadline = (Get-Date).AddSeconds($waitSec)
    $typed = ''
    $how = 'timeout'
    while ((Get-Date) -lt $deadline) {
      if ([Console]::KeyAvailable) {
        $kk = [Console]::ReadKey($true)
        if ($kk.Key -eq [ConsoleKey]::Enter) {
          if (& $eq $typed 'done') { $how = 'done'; break }
          Write-Host 'INFO done 이 아니다 — 다시 입력한다(남은 시간 안 · 시간이 지나면 자동으로 비운다)'
          $typed = '' }
        elseif ($kk.Key -eq [ConsoleKey]::Backspace) { if ($typed.Length -gt 0) { $typed = $typed.Substring(0, $typed.Length - 1) } }
        elseif ($typed.Length -lt 16) { $typed += [string]$kk.KeyChar } }
      else { Start-Sleep -Milliseconds 200 } }
    $typed = ''
    $kk = $null
    # ---------- 8) 비움 → 확인 ----------
    $stage = 'clear'
    Set-Clipboard -Value $null
    $now = Get-Clipboard
    if (-not [string]::IsNullOrEmpty((@($now) -join ''))) {
      $now = $null
      Set-Clipboard -Value $null
      Write-Warning '클립보드 비움 뒤에도 값이 남아 있었다 — 한 번 더 비웠다(값 미출력 · 남아 있으면 Win+V 로 직접 확인)' }
    $now = $null
    Write-Host "OK   클립보드를 비웠다($(if (& $eq $how 'done') { 'done 입력' } else { "$waitSec 초 시한" }))"
    $end = "rv=DONE cleared=$how" }
  finally {
    try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
    if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }
    if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }
    Remove-Variable pw, o, do, now, typed, kk, tok, tl, pol, st, so, pre, bad, ver, verLine -ErrorAction SilentlyContinue
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (Test-Path "$HOME/.vault-token") { Write-Warning '~/.vault-token 이 생겼다 — 즉시 지우고 원인 확인' }
    Write-Host '창 종료 체크리스트(런북 bootstrap.md §3 T080 · 창 D): Win+V 로 기록이 비었는지 본다 · 창 C port-forward 종료(Ctrl+C) · 이 창을 닫는다 · 창 닫기로 끝냈다면 새 창에서 Set-Clipboard -Value $null'
    if (-not $end) { $end = "rv=STOP error($stage)" }
    Write-Host $end
  }
}
