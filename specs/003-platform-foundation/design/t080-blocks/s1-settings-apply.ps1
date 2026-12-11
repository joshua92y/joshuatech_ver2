& {
  # ===== T080 블록 S1 — Authentik 관리 설정 PATCH(event_retention · avatars · impersonation · 빈 base_url) → 되읽기 · 창 D · 운영자 · G1 뒤 L9 =====
  # 설계: specs/003-platform-foundation/design/t080-design.md D7-1 · D7-5(이 블록) · C-14 · §5-4 #5 · #6 · #7. 쓰기 전 확인은 블록 S0 의 HTTP 함수 바이트 사본이다
  #   ($http · $det · $verCheck · $apiGet · $settingsGet · $clean + 그 헬퍼 $eq · $prop — 하네스가 S0 와 글자까지 대조한다).
  # 전제: 같은 창 구성에서 블록 S0 pre 가 PASS(운영자가 끝 줄을 확인한 뒤 돈다) · 창 C = port-forward --address 127.0.0.1 svc/authentik-server <port>:9000 · 창 C' = Vault 18200 ·
  #   창 D = $env:JT_AK_PF_PORT='<port>'; pwsh -NoProfile -File '<이 파일의 절대 경로>'
  # 정지점: 클립보드 점검(D7-1 공통 — STOP 이면 root 토큰을 묻지 않는다) → ① root 토큰 → bootstrap_token 만 메모리 · VAULT_TOKEN 바로 제거 → 쓰기 전 확인(GET) → ② apply
  # 쓰기 전 확인: GET /api/v3/admin/version/ 200 · 2026.11.0(401 · 403 → STOP token-unrecognized · 쓰기 0) · 설정 넷 읽기(빈 base_url 여부)
  # 쓰기(② 뒤 · 재시도 0): PATCH /api/v3/admin/settings/ {"event_retention":"days=90","avatars":"initials","impersonation":false}(+ base_url 이 빈 값이면 "base_url":"https://auth.joshuatech.dev")
  #   (r5 — Q2′) 본문 키 넷 · 경로 · 상태 코드는 2026.11.0 에서 같다. base_url 은 빈 값을 400 으로 거부한다(schema.yml PatchedSettingsRequest:54919 · base_url minLength 1 :54927–54932 ·
  #   admin/api/settings.py:104–105 normalize_base_url) — 이 블록은 빈 값을 보내지 않는다(빈 값일 때 폴백 값을 더할 뿐 — 사실상 닿지 않는 갈래 · VD-T080-baseurl).
  #   설정 캐시: get_system_settings 는 프로세스 메모리 캐시다(admin/utils.py:8–11 · root/cache.py:25–30 — 만료 30 s 기본 · 만료 뒤 첫 접근도 옛 값을 돌려주고 뒤에서 갱신) —
  #   PATCH 직후 다른 프로세스의 새 이벤트가 잠시 옛 보존 기간으로 만들어질 수 있다 → 블록 S0 post 의 newest WAIT 1회 → INFO 보류 꼴이 받는다(S1 뒤 따로 기다리지 않는다 · 〔q2p R4 V-2〕).
  #   설정 PATCH 는 감사 이벤트를 만들지 않는다(두 판 공통 · 〔q2p R2 §5 8〕).
  # 쓰임(r5c — UJ-1): L9 뿐(S0 pre → 이 블록 → S0 post). LX6 뒤에는 STOP token-unrecognized · LX9 뒤에는 FAIL kv-read(exit=<rc>)가 기대다 — 정리 뒤에는 쓰지 않는다.
  # 응답: 200 → 되읽기 / 400 → FAIL rejected(400)(U-3) / 403 → 본문 detail 을 [string]::Equals($d, 'Token invalid/expired', [StringComparison]::Ordinal) 로만 대조 — 같으면 STOP ·
  #   그 밖 FAIL rejected(403) · 해석 실패 · detail 없음 FAIL rejected(403-unparsed) · 본문 출력 0 / 401 → STOP / curl 52 · 56 · 28(응답 유실) → PATCH 를 다시 보내지 않고
  #   GET 되읽기로 재판정(같으면 PASS 3/3 (response-lost — readback) · 다르면 FAIL) / curl 7 → WAIT(보내지 않았다)
  # 되읽기: 같은 GET → 세 값(넷) 정확 · 끝 줄 s1=PASS 3/3(+ 그 앞 INFO base_url) | s1=FAIL <키> 기대 <값> 실제 <값> | s1=FAIL <분류> | s1=STOP <분류> | s1=WAIT <분류>
  # 다음: 블록 S0 post(같은 port-forward)
  # 원칙: 블록 R 머리 주석과 같다(값 · 토큰 · 해시 출력 0 · 응답 문자열 제어 문자 → ? · fail-closed · 자격 헤더는 stdin 으로만 · 127.0.0.1 만).
  # 모의 하네스: pwsh -NoProfile -File <저장소>/specs/003-platform-foundation/design/t080-blocks/harness.ps1 -Only 'S1-*,CB-S1-*,ST-*-S1'
  Set-PSDebug -Off
  $ErrorActionPreference = 'Stop'
  $WarningPreference = 'Continue'
  $PSNativeCommandUseErrorActionPreference = $false
  $WhatIfPreference = $false
  $ConfirmPreference = 'High'
  $PSDefaultParameterValues = @{}
  Set-StrictMode -Version 3.0
  # PATCH 본문(JSON — 큰따옴표가 든 비밀 아닌 문자열)을 curl.exe 인자로 넘긴다 — 세션 설정이 Legacy 여도 따옴표가 지워지지 않게 이 블록 범위에서 Standard 로 고정한다
  $PSNativeCommandArgumentPassing = 'Standard'
  $vaultAddr = 'http://127.0.0.1:18200'
  $kvPath = 'kv/platform/authentik'
  $akVer = '2026.11.0'
  $akBase = 'https://auth.joshuatech.dev'
  $clipWarn = '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 비밀번호 관리자의 클립보드 지우기 또는 Set-Clipboard -Value $null 로 직접 비운다'
  $end = ''
  $stage = 'start'
  $tokenOwned = $false
  $addrOwned = $false
  $tmpOwned = $false
  $tmp = ''
  $bt = $null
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
    # ---------- HTTP 함수(블록 S0 의 바이트 사본 — 하네스가 대조한다) ----------
    # HTTP 1회 — curl.exe(첫 인자 -q · --max-time 20 · --proto =http · 127.0.0.1 만) · 본문은 임시 파일($tmp)로 받아 판정 키만 읽는다 · 자격은 $auth 일 때 stdin 헤더(-H @-)로만.
    #   돌려주는 것 = rc(curl 종료 코드) · code(HTTP 상태 — 실패면 빈 값) · json(본문 JSON · 빈 본문 · 해석 실패 = $null)
    $http = { param($method, $path, $auth, $body)
      Clear-Content -LiteralPath $tmp
      $ca = @('-q', '-sS', '--max-time', '20', '--proto', '=http', '-o', $tmp, '-w', '%{http_code}')
      $hdr = @()
      if ($auth) { $hdr += ('Authorization: Bearer ' + $bt) }
      if ($null -ne $body) { $hdr += 'Content-Type: application/json'; $ca += @('-X', $method, '--data-raw', $body) }
      if ($hdr.Count -gt 0) { $ca += @('-H', '@-') }
      $ca += ($base + $path)
      if ($hdr.Count -gt 0) { $out = @($hdr | curl.exe @ca 2>$null) } else { $out = @(curl.exe @ca 2>$null) }
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      $hdr = $null
      $code = ''
      if ($rc -eq 0) { $code = ((@($out) | ForEach-Object { [string]$_ }) -join '').Trim() }
      $out = $null
      if ($code -cnotmatch '\A[0-9]{3}\z') { return [pscustomobject]@{ rc = $rc; code = ''; json = $null } }
      $txt = Get-Content -Raw -LiteralPath $tmp
      $j = $null
      if (-not [string]::IsNullOrWhiteSpace([string]$txt)) { try { $j = ([string]$txt) | ConvertFrom-Json -DateKind String } catch { $j = $null } }
      $txt = $null
      [pscustomobject]@{ rc = $rc; code = $code; json = $j } }
    # 403 본문 detail 대조(문화권 비교 -eq · -ceq 금지 — Ordinal 만 · 본문 출력 0)
    $det = { param($r)
      if ($null -eq $r.json) { return 'unparsed' }
      $d = & $prop $r.json 'detail'
      if ($null -eq $d -or $d -isnot [string]) { return 'unparsed' }
      if ([string]::Equals($d, 'Token invalid/expired', [StringComparison]::Ordinal)) { return 'token' }
      'other' }
    # 판정 2(토큰 인식 관문): 401 · 403 = STOP token-unrecognized(본문을 보지 않는다 — akadmin 은 superuser 라 이 GET 에서 권한 403 은 나오지 않는다 · fail-closed)
    $verCheck = {
      $r = & $http 'GET' '/api/v3/admin/version/' $true $null
      if ($r.rc -eq 7) { return [pscustomobject]@{ kind = 'WAIT'; what = 'port-forward-not-running'; code = '' } }
      if ($r.rc -ne 0) { return [pscustomobject]@{ kind = 'FAIL'; what = "version(curl-exit=$($r.rc))"; code = '' } }
      if ((& $eq $r.code '401') -or (& $eq $r.code '403')) { return [pscustomobject]@{ kind = 'STOP'; what = 'token-unrecognized'; code = $r.code } }
      if (& $eq $r.code '404') { return [pscustomobject]@{ kind = 'FAIL'; what = 'path'; code = $r.code } }
      if (-not (& $eq $r.code '200')) { return [pscustomobject]@{ kind = 'FAIL'; what = "version 기대 200 실제 $($r.code)"; code = $r.code } }
      if ($null -eq $r.json) { return [pscustomobject]@{ kind = 'FAIL'; what = 'version(unparsed)'; code = $r.code } }
      $vc = [string](& $prop $r.json 'version_current')
      if (-not (& $eq $vc $akVer)) { return [pscustomobject]@{ kind = 'FAIL'; what = "version_current 기대 $akVer 실제 $(& $clean $vc)"; code = $r.code } }
      [pscustomobject]@{ kind = 'PASS'; what = $vc; code = $r.code } }
    # 판정 3–7 의 GET: 401 = STOP · 403 = detail 대조($det) · 404 = FAIL path · 200 아님 = FAIL · 비JSON = FAIL
    $apiGet = { param($path)
      $r = & $http 'GET' $path $true $null
      if ($r.rc -eq 7) { return [pscustomobject]@{ kind = 'WAIT'; what = 'port-forward-not-running'; json = $null } }
      if ($r.rc -ne 0) { return [pscustomobject]@{ kind = 'FAIL'; what = "get(curl-exit=$($r.rc))"; json = $null } }
      if (& $eq $r.code '401') { return [pscustomobject]@{ kind = 'STOP'; what = 'token-unrecognized'; json = $null } }
      if (& $eq $r.code '403') {
        $d = [string](& $det $r)
        if (& $eq $d 'token') { return [pscustomobject]@{ kind = 'STOP'; what = 'token-unrecognized'; json = $null } }
        if (& $eq $d 'unparsed') { return [pscustomobject]@{ kind = 'FAIL'; what = 'permission(unparsed)'; json = $null } }
        return [pscustomobject]@{ kind = 'FAIL'; what = 'permission'; json = $null } }
      if (& $eq $r.code '404') { return [pscustomobject]@{ kind = 'FAIL'; what = 'path'; json = $null } }
      if (-not (& $eq $r.code '200')) { return [pscustomobject]@{ kind = 'FAIL'; what = "get 기대 200 실제 $($r.code)"; json = $null } }
      if ($null -eq $r.json) { return [pscustomobject]@{ kind = 'FAIL'; what = 'get(unparsed)'; json = $null } }
      [pscustomobject]@{ kind = 'PASS'; what = ''; json = $r.json } }
    # 판정 3: 설정 넷(비밀 아님 — 값 출력은 $clean 을 거친다)
    $settingsGet = {
      $r = & $apiGet '/api/v3/admin/settings/'
      if (-not (& $eq $r.kind 'PASS')) { return [pscustomobject]@{ kind = $r.kind; what = $r.what; er = $null; av = $null; im = $null; bu = $null } }
      $j = $r.json
      [pscustomobject]@{ kind = 'PASS'; what = ''; er = (& $prop $j 'event_retention'); av = (& $prop $j 'avatars'); im = (& $prop $j 'impersonation'); bu = (& $prop $j 'base_url') } }
    # ---------- S1 전용 헬퍼 ----------
    $show = { param($v) if ($null -eq $v -or ([string]$v).Length -eq 0) { return '(빈 값)' }; if ($v -is [bool]) { if ($v) { return 'true' } else { return 'false' } }; & $clean $v }
    $tokMsg = 'STOP token-unrecognized — Authentik 이 bootstrap 토큰을 알아보지 못한다(본문 미출력) · 쓰기 0 · G2 금지 — 블록 S0 pre 와 블록 V g1 의 bootstrap 판정을 함께 본다(사용자 판단)'
    $pfMsg = 'WAIT port-forward 에 닿지 않는다(curl exit 7) — 창 C 의 port-forward 를 확인하고 다시 돌린다(쓰기 0)'
    # ---------- 0) 창 전제 — 모듈 로깅 4키 가드 + 실효 확인이 첫 단계 ----------
    $stage = 'module-logging'
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다(아무것도 묻지 않았다)'
      $end = 's1=STOP pwsh-version'; return }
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
      Write-Host "STOP PowerShell 모듈 로깅이 켜져 있거나 확인하지 못했다(정책 키 $($mlOn.Count) · 실효 켜짐: $($mlEff -join ', ') · 설정 파일(값 무관): $($mlCfgOn -join ', ') · 모듈 $($mlMods.Count)/2 · Management $($mlMgmt.Count)/1 · Core 스냅인 $(if ($null -ne $mlCore) { '확인' } else { '모름' }) · 사용자 설정 위치 $(if ($mlUser) { '확인' } else { '모름' })) — 켜진 채로는 kv · API 응답 원문이 이벤트 로그(4103)에 남는다. 끈 창 · PC 에서 다시(아무것도 묻지 않았다)"
      $end = 's1=STOP module-logging'; return }
    # ---------- 1) env 인자(클립보드 점검 · root 토큰 정지점 앞) ----------
    $stage = 'args'
    $port = [string]$env:JT_AK_PF_PORT
    if ($port -cnotmatch '\A[1-9][0-9]{3,4}\z' -or [int]$port -gt 65535) { Write-Host 'FAIL JT_AK_PF_PORT 가 1000–65535 의 포트 번호가 아니다 — 창 C port-forward 의 로컬 포트를 넣는다(아무것도 묻지 않았다)'; $end = 's1=FAIL arg(JT_AK_PF_PORT)'; return }
    # ---------- 2) curl 환경 가드 · 실행 파일(값이 오가기 전) ----------
    $stage = 'curl'
    $netBad = @(Get-ChildItem Env: | Where-Object { $_.Name.EndsWith('_PROXY', [StringComparison]::OrdinalIgnoreCase) -or @('SSLKEYLOGFILE', 'CURL_CA_BUNDLE', 'SSL_CERT_FILE', 'SSL_CERT_DIR') -contains $_.Name } | ForEach-Object { $_.Name })
    if ($netBad.Count -gt 0) { Write-Host "STOP 이 창에 curl 동작을 바꾸는 환경 변수가 있다: $($netBad -join ', ') — 값은 내지 않는다. 그 변수를 지운 새 창에서 다시(아무것도 묻지 않았다)"; $end = 's1=STOP curl-env'; return }
    $ccs = @(Get-Command curl.exe -ErrorAction SilentlyContinue)
    if ($ccs.Count -eq 0) { Write-Host 'STOP curl.exe 를 찾을 수 없다(PATH)'; $end = 's1=STOP curl-missing'; return }
    if (-not (& $eq ([string]$ccs[0].CommandType) 'Application')) { Write-Host "STOP curl.exe 의 첫 해석이 실행 파일이 아니다($([string]$ccs[0].CommandType)) — 별칭 · 함수가 가린다. 새 창에서 다시(아무것도 묻지 않았다)"; $end = 's1=STOP curl-not-application'; return }
    $cv = @(curl.exe -q --version 2>$null)
    $global:LASTEXITCODE = 0
    $cm = $null
    if ($cv.Count -gt 0) { $cm = [regex]::Match([string]$cv[0], '\Acurl ([0-9]+)\.([0-9]+)') }
    if ($null -eq $cm -or -not $cm.Success -or [int]$cm.Groups[1].Value -lt 7 -or ([int]$cm.Groups[1].Value -eq 7 -and [int]$cm.Groups[2].Value -lt 55)) { Write-Host 'STOP curl 7.55 이상이 필요하다(-H @- 헤더 stdin) — 아무것도 보내지 않았다'; $end = 's1=STOP curl-version'; return }
    Write-Host "INFO curl $($cm.Groups[1].Value).$($cm.Groups[2].Value) · $([string]$ccs[0].CommandType) $(& $tilde $ccs[0].Source) — 127.0.0.1:$port 만 · PATCH 1회 · 자격은 stdin 헤더로만"
    # ---------- 3) 클립보드 점검(root 토큰 정지점 · Vault 호출보다 먼저) ----------
    $stage = 'clipboard'
    $cs = [string](& $clipCheck)
    if ($cs.Length -gt 0) { $end = "s1=STOP $cs"; return }
    # ---------- 4) Vault 전제 · 도달(토큰 없이) ----------
    $stage = 'vault'
    if (Test-Path "$HOME/.vault-token") { Write-Host 'STOP ~/.vault-token 이 있다 — vault login 흔적. 원인을 확인하고 지운 뒤 다시(아무것도 묻지 않았다)'; $end = 's1=STOP vault-token-file'; return }
    $pre = @(Get-ChildItem Env: | Where-Object { $_.Name.StartsWith('VAULT_', [StringComparison]::OrdinalIgnoreCase) })
    $bad = @($pre | Where-Object { -not ([string]::Equals($_.Name, 'VAULT_ADDR', [StringComparison]::OrdinalIgnoreCase) -and (& $eq $_.Value $vaultAddr)) } | ForEach-Object { $_.Name })
    $pre = $null
    if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_* 환경 변수가 이미 있다: $($bad -join ', ') — 블록은 건드리지 않았다. 확인 뒤 새 창에서 다시(VAULT_ADDR=$vaultAddr 만 허용 · 아무것도 묻지 않았다)"; $end = 's1=STOP vault-env'; return }
    $vcs = @(Get-Command vault -ErrorAction SilentlyContinue)
    if ($vcs.Count -eq 0) { Write-Host 'STOP vault CLI 를 찾을 수 없다(PATH) — 설치 · PATH 확인(아무것도 묻지 않았다)'; $end = 's1=STOP vault-cli-missing'; return }
    $ver = @(vault version 2>$null)
    $global:LASTEXITCODE = 0
    $verLine = '(버전 출력 없음)'
    if ($ver.Count -gt 0) { $verLine = & $clean ([string]$ver[0]).Trim() }
    Write-Host "INFO vault CLI: $verLine · $([string]$vcs[0].CommandType) $(& $tilde $vcs[0].Source) — bootstrap_token 한 필드만 읽는다(kv 쓰기 0)"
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
    if ($ini -isnot [bool] -or $sea -isnot [bool]) { Write-Host "WAIT Vault 에 닿지 않았거나 status 응답을 해석하지 못했다(exit=$rc) — 창 C port-forward 를 확인하고 다시 돌린다(root 토큰은 아직 묻지 않았다)"; $end = 's1=WAIT vault-unreachable'; return }
    if (-not $ini) { Write-Host 'STOP Vault 미초기화 — vault-unseal.md 확인(root 토큰은 아직 묻지 않았다)'; $end = 's1=STOP vault-uninitialized'; return }
    if ($sea) { Write-Host 'STOP Vault sealed — vault-unseal.md §1 · §2 확인(root 토큰은 아직 묻지 않았다)'; $end = 's1=STOP vault-sealed'; return }
    if ($rc -ne 0) { Write-Host "STOP vault status 가 unsealed 인데 exit=$rc — 판단 불가(root 토큰은 아직 묻지 않았다)"; $end = 's1=STOP vault-status'; return }
    Write-Host "OK   Vault 도달 · 초기화됨 · unsealed(server $(& $clean (& $prop $st 'version')))"
    # ---------- 5) root 토큰(정지점 ①) → bootstrap_token 만 메모리 → VAULT_TOKEN 즉시 제거 ----------
    $stage = 'root-token'
    $tok = ([string](& $readSecret 'root 토큰(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)')).Trim()
    if ($tok.Length -eq 0) { $tok = $null; Write-Host 'STOP 빈 입력 — 중단(아무것도 읽지 않았다)'; $end = 's1=STOP input-empty(root-token)'; return }
    if ($tok -cnotmatch '\Ahvs\.[\x21-\x7E]+\z') { $tok = $null; Write-Host 'STOP 입력이 Vault 토큰 꼴(hvs. 로 시작하는 공백 없는 ASCII)이 아니다 — 다른 항목을 붙여 넣었다. Vault 로 보내지 않았다'; $end = 's1=STOP token-form'; return }
    $tokenOwned = $true
    $env:VAULT_TOKEN = $tok
    $tok = $null
    $tl = @(vault token lookup "-format=json" 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $pol = @()
    if ($rc -eq 0) { $pol = @(& $prop (& $prop (& $parseJson $tl) 'data') 'policies') }
    $tl = $null
    if ($rc -ne 0) { Write-Host "STOP root 토큰 확인 실패(token lookup exit=$rc) — 비밀번호 관리자 항목 · 창 C 확인"; $end = 's1=STOP token-lookup'; return }
    if (-not (& $has $pol 'root')) { Write-Host 'STOP 토큰 정책에 root 가 없다 — 이 블록은 root 토큰 전용이다'; $end = 's1=STOP token-not-root'; return }
    $stage = 'kv-read'
    $o = @(vault kv get "-field=bootstrap_token" $kvPath 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue
    $tokenOwned = $false
    if ($rc -ne 0) { $o = $null; Write-Host "FAIL kv 에서 bootstrap_token 을 읽지 못했다(kv get -field exit=$rc — 경로 · 키 · 권한) — 아무것도 보내지 않았다"; $end = "s1=FAIL kv-read(exit=$rc)"; return }
    if ($o.Count -ne 1 -or ([string]$o[0]) -cnotmatch '\A[A-Za-z0-9_-]{64}\z') { $o = $null; Write-Host 'FAIL bootstrap_token 꼴이 64자 base64url 이 아니다(블록 W 가 만든 꼴이 아니다) — 보내지 않았다(값 미출력)'; $end = 's1=FAIL bootstrap-token-form'; return }
    $bt = [string]$o[0]
    $o = $null
    Write-Host 'OK   bootstrap_token 을 메모리로 읽었다(값 미출력) · VAULT_TOKEN 제거'
    # ---------- 6) 쓰기 전 확인(GET — S0 함수의 바이트 사본) ----------
    $stage = 'pre-check'
    $tmp = [string](New-TemporaryFile).FullName
    $tmpOwned = $true
    $base = "http://127.0.0.1:$port"
    $v = & $verCheck
    if ($v.code) { Write-Host "INFO version GET status=$($v.code)" }
    if (& $eq $v.what 'token-unrecognized') { Write-Host $tokMsg; $end = 's1=STOP token-unrecognized'; return }
    if (& $eq $v.what 'port-forward-not-running') { Write-Host $pfMsg; $end = 's1=WAIT port-forward-not-running'; return }
    if (-not (& $eq $v.kind 'PASS')) { Write-Host "$($v.kind) $($v.what) — 쓰기 0"; $end = "s1=$($v.kind) $($v.what)"; return }
    $s = & $settingsGet
    if (& $eq $s.what 'token-unrecognized') { Write-Host $tokMsg; $end = 's1=STOP token-unrecognized'; return }
    if (& $eq $s.what 'port-forward-not-running') { Write-Host $pfMsg; $end = 's1=WAIT port-forward-not-running'; return }
    if (-not (& $eq $s.kind 'PASS')) { Write-Host "$($s.kind) 설정 읽기 $($s.what) — 쓰기 0(본문 미출력)"; $end = "s1=$($s.kind) $($s.what)"; return }
    Write-Host "INFO 지금 settings event_retention=$(& $show $s.er) · avatars=$(& $show $s.av) · impersonation=$(& $show $s.im) · base_url=$(& $show $s.bu)"
    $addBase = ($null -eq $s.bu -or ([string]$s.bu).Length -eq 0)
    $body = '{"event_retention":"days=90","avatars":"initials","impersonation":false}'
    if ($addBase) { $body = '{"event_retention":"days=90","avatars":"initials","impersonation":false,"base_url":"https://auth.joshuatech.dev"}' }
    Write-Host "PLAN PATCH /api/v3/admin/settings/ — event_retention=days=90 · avatars=initials · impersonation=false$(if ($addBase) { ' · base_url=https://auth.joshuatech.dev(지금 빈 값 — VD-T080-baseurl 폴백)' } else { ' · base_url 은 그대로' }) · 1회(재시도 0)"
    # ---------- 7) 정지점 ② apply → PATCH 1회 ----------
    $stage = 'apply'
    if (-not (& $stopWord '쓰기 확인: 위 PATCH 를 한 번 보낸다' 'apply')) { Write-Host 'STOP 정지점에서 중단 — PATCH 0'; $end = 's1=STOP aborted(apply)'; return }
    $stage = 'patch'
    $p = & $http 'PATCH' '/api/v3/admin/settings/' $true $body
    $lost = $false
    if ($p.rc -ne 0) {
      if (@(52, 56, 28) -contains $p.rc) { $lost = $true; Write-Host "INFO PATCH 응답 유실(curl exit=$($p.rc)) — 다시 보내지 않고 GET 되읽기로 판정한다" }
      elseif ($p.rc -eq 7) { Write-Host $pfMsg; $end = 's1=WAIT port-forward-not-running'; return }
      else { Write-Host "FAIL PATCH 요청 실패(curl exit=$($p.rc)) — 다시 보내지 않는다 · 블록 S0 post 로 상태를 본다"; $end = "s1=FAIL patch(curl-exit=$($p.rc))"; return } }
    elseif (& $eq $p.code '400') { Write-Host 'FAIL PATCH 400 — 값이 거부됐다(본문 미출력 · U-3)'; $end = 's1=FAIL rejected(400)'; return }
    elseif (& $eq $p.code '401') { Write-Host $tokMsg; $end = 's1=STOP token-unrecognized'; return }
    elseif (& $eq $p.code '403') {
      $d = [string](& $det $p)
      if (& $eq $d 'token') { Write-Host $tokMsg; $end = 's1=STOP token-unrecognized'; return }
      if (& $eq $d 'unparsed') { Write-Host 'FAIL PATCH 403 — 본문을 해석하지 못했다(본문 미출력 · U-3)'; $end = 's1=FAIL rejected(403-unparsed)'; return }
      Write-Host 'FAIL PATCH 403 — 권한 거부(본문 미출력 · superuser 라 기대 밖 · U-3)'; $end = 's1=FAIL rejected(403)'; return }
    elseif (-not (& $eq $p.code '200')) { Write-Host "FAIL PATCH 기대 200 실제 $($p.code)(본문 미출력)"; $end = "s1=FAIL rejected($($p.code))"; return }
    $p = $null
    # ---------- 8) 되읽기(같은 GET) ----------
    $stage = 'readback'
    $s2 = & $settingsGet
    if (& $eq $s2.what 'token-unrecognized') { Write-Host $tokMsg; $end = 's1=STOP token-unrecognized'; return }
    if (& $eq $s2.what 'port-forward-not-running') { Write-Host $pfMsg; $end = 's1=WAIT port-forward-not-running'; return }
    if (-not (& $eq $s2.kind 'PASS')) { Write-Host "$($s2.kind) 되읽기 $($s2.what)(본문 미출력)"; $end = "s1=$($s2.kind) readback($($s2.what))"; return }
    if (-not (& $eq $s2.er 'days=90')) { $end = "s1=FAIL event_retention 기대 days=90 실제 $(& $show $s2.er)"; return }
    if (-not (& $eq $s2.av 'initials')) { $end = "s1=FAIL avatars 기대 initials 실제 $(& $show $s2.av)"; return }
    if (-not ($s2.im -is [bool] -and -not $s2.im)) { $end = "s1=FAIL impersonation 기대 false 실제 $(& $show $s2.im)"; return }
    if ($addBase -and -not (& $eq $s2.bu $akBase)) { $end = "s1=FAIL base_url 기대 $akBase 실제 $(& $show $s2.bu)"; return }
    Write-Host "INFO base_url=$(& $show $s2.bu)"
    $end = 's1=PASS 3/3'
    if ($lost) { $end += ' (response-lost — readback)' } }
  finally {
    if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }
    if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }
    if ($tmpOwned) { Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue }
    Remove-Variable bt, tok, tl, pol, st, so, o, p, v, s, s2, pre, bad, ver, verLine -ErrorAction SilentlyContinue
    try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (Test-Path "$HOME/.vault-token") { Write-Warning '~/.vault-token 이 생겼다 — 즉시 지우고 원인 확인' }
    Write-Host '창 종료 체크리스트(런북 bootstrap.md §3 T080 · 창 D): 다음 = 블록 S0 post(같은 port-forward · 새 프로세스) · 그 뒤 창 C · C'' 종료(Ctrl+C) · 이 창을 닫는다 · 끝 줄을 컨트롤러에게 붙인다'
    if (-not $end) { $end = "s1=STOP error($stage)" }
    Write-Host $end
  }
}
