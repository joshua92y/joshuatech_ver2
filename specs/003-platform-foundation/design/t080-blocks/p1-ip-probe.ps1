& {
  # ===== T080 블록 P — VD-T080-ip · VD-T080-akip 측정(운영자 · G2 직후 L16): probe(측정 — 공개 호스트 요청 셋) · 창 D =====
  # 설계: specs/003-platform-foundation/design/t080-design.md D7-1 · D7-6(이 블록) · C-25 · C-30 · D9 L16 · r5(Q4′ · U-6 (가) — 2026-12-07 사용자 답).
  # (r5 — U-6 (가) · C-30) 이 블록은 probe 만 갖는다 — L16 은 bootstrap 정리(LX) 뒤라 옛 judge 의 자격(Vault bootstrap_token)이 없다. Authentik 쪽 분류(옛 judge post 의
  #   client_ip)는 블록 V ak-ip 가 Authentik server 요청 로그로 대신하고, 옛 judge pre 의 공개 GET / 판정은 블록 V g2(L15)가 이미 본다 — 그래서 judge 모드 · 판 상수 ·
  #   클립보드 점검 · Vault · port-forward 코드 경로가 없다(빌드 4 에서 지웠다 · U-6 = (나)면 설계 D7-6 의 judge 절로 되살린다).
  # 순서(L16): 이 블록 probe(운영자) → 블록 V ip(Traefik 줄 — 같은 표식 · 에이전트) → 블록 V ak-ip(Authentik 줄 — 같은 표식 · 에이전트).
  # 실행: $env:JT_P1_MODE='probe'; pwsh -NoProfile -File '<이 파일의 절대 경로>'(Vault · port-forward · 클립보드 0 · 정지점 probe 하나) · 그 밖 값(없앤 judge 포함) = p1 - FAIL arg(JT_P1_MODE)
  # probe: 정지점 probe → 표식 GET 1회(/__t080-ip-<무작위 12> — Authentik 404 기대) → 실패 로그인 둘(flow executor default-authentication-flow · akadmin + 틀린 비밀번호(RNG 24바이트 ·
  #   출력 · argv 0 — 본문은 stdin) · 시도마다 새 쿠키 jar(임시 파일 · finally 삭제) · 둘째 시도는 모든 요청에 X-Forwarded-For: 198.51.100.23(RFC 5737)) → p1 probe DONE marker=<표식> since=<ISO>
  #   (r5 — U-6 (가)) 실행기 요청마다 질의 query 에 시도 표식: <실행기>?query=t080ip%3D<표식 12자><시도>(시도 1 · 2) — 표식 12자는 표식 GET 경로와 같은 값이라 블록 V ak-ip 가
  #   JT_V1_MARKER 하나로 Authentik 요청 로그(LoggingMiddleware — 전체 경로 · 질의)에서 시도별 줄을 찾는다. query 는 흐름 계획의 원래 질의로만 쓰이고 모르는 키는 쓰이지 않는다
  #   (ak11 flows/views/executor.py:76 · :176 · 리다이렉트도 질의를 그대로 잇는다 :399 · :459 · lib/utils/urls.py:40–51 — 판독 · 추론).
  #   since = 첫 요청 30 초 전(운영자 PC 시계 · 초 단위 UTC — 기록). 실패 둘은 akadmin · 그 IP 의 reputation 을 −2 낮춘다(만료 86400 s — 기록 · 2026.11.0 은 그 뒤 같은 (IP, 사용자명)의
  #   성공 로그인이 음수 점수를 0 으로 되돌린다 — ak11 policies/reputation/signals.py:51–86).
  # flow executor 꼴(Authentik 2026.11.0 원문 — 로컬 사본 · 2026.8.7 과 뜻 같음 · 라이브 P 가 VD 로 확인):
  #   GET  /api/v3/flows/executor/<slug>/?query=… → 200 challenge JSON(flow_info · component · response_errors — flows/challenge.py:72–78 · query 는 필수 매개변수 · executor.py:76 · :282)
  #   식별 ak-stage-identification: POST {component, uid_field} — password_fields 가 true 면 password 도 함께(stages/identification/stage.py:114–147)
  #   식별 성공 = stage_ok 가 같은 실행기 URL 로 302(executor.py:434–459 redirect_with_qs — 질의를 잇는다 · to_stage_response :596–618 — URL 이 다르면 200 xak-flow-redirect{to}) → 다시 GET
  #   비밀번호 ak-stage-password: POST {component, password} — 틀리면 200 같은 단계 + response_errors.password(stages/password/stage.py:90–103 · :150 · :192)
  #   동봉 실패 = 200 식별 + non_field_errors 'Failed to authenticate.'(identification/stage.py:236–263) · 두 길 모두 login_failed 신호(password/stage.py:44–88 → events/signals.py:94–110)
  #   CSRF: 실행기는 DRF APIView(as_view = csrf_exempt) · SessionAuthentication 은 로그인한 세션에만 CSRF 를 강제 — 익명 POST 에는 토큰이 필요 없다(추론 · 라이브 확인)
  #   모르는 component · 비밀번호 뒤 다른 곳으로 redirect = 실패가 아닌 결과일 수 있어 STOP · FAIL(fail-closed — 아래 끝 줄 표)
  # 끝 줄: p1 probe DONE marker=<표식> since=<ISO> | p1 probe WAIT|FAIL|STOP <분류> | 모드 인자 오류 = p1 - FAIL arg(JT_P1_MODE) — 분류 이름은 하네스가 정확한 문자열로 대조한다(BJ-5 ⑥).
  # 원칙: 값 · 비밀번호 · 쿠키 · IP 값 출력 0 · 응답 문자열 제어 문자 → ? · fail-closed · 공개 호스트 요청은 자격 0 · cf-mitigated · 429 · 52x 를 판정 셋으로 먼저 가른다 ·
  #   Vault · 클립보드(비움 포함) · 비밀 입력 0(하네스 정적 관문이 그 명령을 허용 목록에서 뺀다).
  # 모의 하네스: pwsh -NoProfile -File <저장소>/specs/003-platform-foundation/design/t080-blocks/harness.ps1 -Work <스크래치> -Only 'PP-*,CB-PP-*,ST-*-PP,ST-static-P,ST-adminsys'
  Set-PSDebug -Off
  $ErrorActionPreference = 'Stop'
  $WarningPreference = 'Continue'
  $PSNativeCommandUseErrorActionPreference = $false
  $WhatIfPreference = $false
  $ConfirmPreference = 'High'
  $PSDefaultParameterValues = @{}
  Set-StrictMode -Version 3.0
  $akBase = 'https://auth.joshuatech.dev'
  $execPath = '/api/v3/flows/executor/default-authentication-flow/'
  $xffIp = '198.51.100.23'
  $mode = '-'
  $pfx = 'p1 -'
  $end = ''
  $stage = 'start'
  $tmp = ''
  $tmps = [System.Collections.ArrayList]::new()
  $errTop = $null
  if ($Error.Count -gt 0) { $errTop = $Error[0] }
  try {
    # ---------- 헬퍼(값을 출력하지 않는다) ----------
    $eq = { param($a, $b) [string]::Equals([string]$a, [string]$b, [StringComparison]::Ordinal) }
    $prop = { param($o, $n)
      if ($null -eq $o) { return $null }
      $p = $o.PSObject.Properties[$n]
      if ($null -eq $p) { return $null }
      $p.Value }
    $clean = { param($s) $t = ([string]$s) -replace '\p{Cc}', '?'; if ($t.Length -gt 80) { $t = $t.Substring(0, 80) + '…' }; $t }
    $tilde = { param($s)
      $s = [string]$s
      if ([string]::IsNullOrEmpty($s)) { return '(경로 없음)' }
      if (-not [string]::IsNullOrEmpty($HOME) -and $s.StartsWith($HOME, [StringComparison]::OrdinalIgnoreCase)) { return '~' + $s.Substring($HOME.Length) }
      $s }
    $stopWord = { param($msg, $word)
      try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
      $ans = Read-Host "$msg — 진행하려면 $word 입력 후 Enter(입력은 가려진다 · 대소문자 구분 · 그 외 입력 = 중단)" -MaskInput
      [string]::Equals([string]$ans, [string]$word, [StringComparison]::Ordinal) }
    # ---------- 공용 함수(블록 V 와 같은 바이트 — $pubReq · $edge · $mkMarker · $locPath · $eq · $prop · $clean · 하네스가 대조한다) ----------
    # 공개 호스트 요청 1회 — curl.exe(첫 인자 -q · --max-time 20 · --proto =https · 자격 헤더 0 · 리다이렉트 따라가지 않음) · 본문은 임시 파일($tmp) → 판정 키만 ·
    #   쿠키 jar($jar — 임시 파일) · X-Forwarded-For($xff — 문서용 값) · 요청 본문($body — JSON · stdin(--data-binary @-) 이라 argv 에 값 0 · 있으면 POST).
    #   돌려주는 것 = rc · code · cfm(cf-mitigated 헤더 값) · loc(Location) · cache(cf-cache-status) · json
    $pubReq = { param($method, $path, $jar, $body, $xff)
      Clear-Content -LiteralPath $tmp
      $ca = @('-q', '-sS', '--max-time', '20', '--proto', '=https', '-o', $tmp, '-w', '%{http_code}\n%header{cf-mitigated}\n%header{location}\n%header{cf-cache-status}\n')
      if ($jar) { $ca += @('-c', $jar, '-b', $jar) }
      if ($xff) { $ca += @('-H', ('X-Forwarded-For: ' + $xff)) }
      if (& $eq $method 'HEAD') { $ca += '-I' }
      if ($null -ne $body) { $ca += @('-H', 'Content-Type: application/json', '--data-binary', '@-') }
      $ca += ($akBase + $path)
      if ($null -ne $body) { $out = @($body | curl.exe @ca 2>$null) } else { $out = @(curl.exe @ca 2>$null) }
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      $w = @(@($out) | ForEach-Object { ([string]$_).TrimEnd("`r") })
      $out = $null
      $code = ''
      $cfm = ''
      $loc = ''
      $cache = ''
      if ($rc -eq 0 -and $w.Count -ge 1) { $code = $w[0].Trim() }
      if ($rc -eq 0 -and $w.Count -ge 2) { $cfm = $w[1].Trim() }
      if ($rc -eq 0 -and $w.Count -ge 3) { $loc = $w[2].Trim() }
      if ($rc -eq 0 -and $w.Count -ge 4) { $cache = $w[3].Trim() }
      $w = $null
      if ($code -cnotmatch '\A[0-9]{3}\z') { return [pscustomobject]@{ rc = $rc; code = ''; cfm = ''; loc = ''; cache = ''; json = $null } }
      $txt = Get-Content -Raw -LiteralPath $tmp
      $j = $null
      if (-not [string]::IsNullOrWhiteSpace([string]$txt)) { try { $j = ([string]$txt) | ConvertFrom-Json -DateKind String } catch { $j = $null } }
      $txt = $null
      [pscustomobject]@{ rc = $rc; code = $code; cfm = $cfm; loc = $loc; cache = $cache; json = $j } }
    # 공개 응답의 엣지 판정(D7-1 — cf-mitigated · 429 · 52x 를 판정 셋으로 먼저 가른다) — 돌려주는 것 = 찾음(kind · what) 또는 $null(엣지 통과)
    $edge = { param($r, $what)
      if ($r.rc -ne 0) { return [pscustomobject]@{ kind = 'FAIL'; what = "$what(curl-exit=$($r.rc))" } }
      if ($r.cfm.Length -gt 0) { return [pscustomobject]@{ kind = 'STOP'; what = 'edge-blocked' } }
      if (& $eq $r.code '429') { return [pscustomobject]@{ kind = 'WAIT'; what = 'rate-limited' } }
      if ($r.code -cmatch '\A52[0-9]\z') { return [pscustomobject]@{ kind = 'FAIL'; what = "origin-52x($($r.code))" } }
      $null }
    # 표식 경로(비밀 아님): /__t080-ip-<영숫자 12> — RandomNumberGenerator 바이트 mod 62(알파벳은 실행 중에 만든다)
    $mkMarker = {
      $al = (-join [char[]](65..90)) + (-join [char[]](97..122)) + (-join [char[]](48..57))
      $rb = [Security.Cryptography.RandomNumberGenerator]::GetBytes(12)
      '/__t080-ip-' + (-join @($rb | ForEach-Object { $al[[int]$_ % 62] })) }
    # Location · redirect 대상의 경로만(질의 · 조각 · 호스트를 뗀다)
    $locPath = { param($l)
      $m = [regex]::Match([string]$l, '\A(?:https?://[^/?#]+)?(/[^?#]*)')
      if (-not $m.Success) { return '' }
      $m.Groups[1].Value }
    # ---------- P 전용 ----------
    # 실패 로그인 1회(새 쿠키 jar · 단계는 응답 component 를 따라간다 — 모르는 component = FAIL · 비밀번호 뒤 거부가 아닌 응답 = STOP) — 돌려주는 것 = kind(OK · WAIT · FAIL · STOP) · what
    #   $q = 이 시도의 실행기 URL(경로 + 질의) — 모든 요청(GET · POST · 리다이렉트 뒤 GET)이 같은 URL 을 쓴다
    $tryLogin = { param($jar, $pw, $xff, $q)
      $r = & $pubReq 'GET' $q $jar $null $xff
      $idSent = $false
      $pwSent = $false
      for ($step = 1; $step -le 6; $step++) {
        $x = & $edge $r 'executor'
        if ($null -ne $x) { return $x }
        if (& $eq $r.code '302') {
          if ($pwSent -or -not (& $eq (& $locPath $r.loc) $execPath)) { return [pscustomobject]@{ kind = 'STOP'; what = 'executor(redirect)' } }
          $r = & $pubReq 'GET' $q $jar $null $xff
          continue }
        if (-not (& $eq $r.code '200')) { return [pscustomobject]@{ kind = 'FAIL'; what = "executor($($r.code))" } }
        if ($null -eq $r.json) { return [pscustomobject]@{ kind = 'FAIL'; what = 'executor(unparsed)' } }
        $comp = [string](& $prop $r.json 'component')
        $errs = & $prop $r.json 'response_errors'
        if ($pwSent) {
          if (((& $eq $comp 'ak-stage-password') -or (& $eq $comp 'ak-stage-identification')) -and $null -ne $errs) { return [pscustomobject]@{ kind = 'OK'; what = "rejected($comp)" } }
          if (& $eq $comp 'ak-stage-access-denied') { return [pscustomobject]@{ kind = 'FAIL'; what = 'executor(access-denied)' } }
          return [pscustomobject]@{ kind = 'STOP'; what = 'executor(not-rejected)' } }
        if (& $eq $comp 'xak-flow-redirect') {
          if (-not (& $eq (& $locPath (& $prop $r.json 'to')) $execPath)) { return [pscustomobject]@{ kind = 'STOP'; what = 'executor(redirect)' } }
          $r = & $pubReq 'GET' $q $jar $null $xff
          continue }
        if (& $eq $comp 'ak-stage-identification') {
          if ($idSent) { return [pscustomobject]@{ kind = 'FAIL'; what = 'executor(uid-rejected)' } }
          $idSent = $true
          $pwf = & $prop $r.json 'password_fields'
          if ($pwf -is [bool] -and $pwf) {
            $pwSent = $true
            $r = & $pubReq 'POST' $q $jar ('{"component":"ak-stage-identification","uid_field":"akadmin","password":"' + $pw + '"}') $xff }
          else { $r = & $pubReq 'POST' $q $jar '{"component":"ak-stage-identification","uid_field":"akadmin"}' $xff }
          continue }
        if (& $eq $comp 'ak-stage-password') {
          $pwSent = $true
          $r = & $pubReq 'POST' $q $jar ('{"component":"ak-stage-password","password":"' + $pw + '"}') $xff
          continue }
        Write-Host "INFO 실행기 component=$(& $clean $comp)(이 블록이 아는 단계 밖 — fail-closed)"
        return [pscustomobject]@{ kind = 'FAIL'; what = 'executor(component)' } }
      [pscustomobject]@{ kind = 'FAIL'; what = 'executor(loop)' } }
    # ---------- 0) 창 전제 — 모듈 로깅 4키 가드 + 실효 확인이 첫 단계 ----------
    $stage = 'module-logging'
    if (& $eq $env:JT_P1_MODE 'probe') { $mode = 'probe'; $pfx = 'p1 probe' }
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다(아무것도 묻지 않았다)'
      $end = "$pfx STOP pwsh-version"; return }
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
      Write-Host "STOP PowerShell 모듈 로깅이 켜져 있거나 확인하지 못했다(정책 키 $($mlOn.Count) · 실효 켜짐: $($mlEff -join ', ') · 설정 파일(값 무관): $($mlCfgOn -join ', ') · 모듈 $($mlMods.Count)/2 · Management $($mlMgmt.Count)/1 · Core 스냅인 $(if ($null -ne $mlCore) { '확인' } else { '모름' }) · 사용자 설정 위치 $(if ($mlUser) { '확인' } else { '모름' })) — 켜진 채로는 실행기 응답 원문이 이벤트 로그(4103)에 남는다. 끈 창 · PC 에서 다시(아무것도 묻지 않았다)"
      $end = "$pfx STOP module-logging"; return }
    # ---------- 1) env 인자(정지점 앞) ----------
    $stage = 'args'
    if (& $eq $mode '-') { Write-Host 'FAIL JT_P1_MODE 가 probe 가 아니다(대소문자 구분) — 옛 judge 모드는 없앴다(U-6 (가) — L16 은 bootstrap 정리 뒤라 그 자격이 없다 · Authentik 쪽 분류는 블록 V ak-ip). $env:JT_P1_MODE 를 probe 로 정한 뒤 다시(아무것도 묻지 않았다)'; $end = 'p1 - FAIL arg(JT_P1_MODE)'; return }
    # ---------- 2) curl 환경 가드 · 실행 파일(값이 오가기 전) ----------
    $stage = 'curl'
    $netBad = @(Get-ChildItem Env: | Where-Object { $_.Name.EndsWith('_PROXY', [StringComparison]::OrdinalIgnoreCase) -or @('SSLKEYLOGFILE', 'CURL_CA_BUNDLE', 'SSL_CERT_FILE', 'SSL_CERT_DIR') -contains $_.Name } | ForEach-Object { $_.Name })
    if ($netBad.Count -gt 0) { Write-Host "STOP 이 창에 curl 동작을 바꾸는 환경 변수가 있다: $($netBad -join ', ') — 값은 내지 않는다. 그 변수를 지운 새 창에서 다시(아무것도 보내지 않았다)"; $end = "$pfx STOP curl-env"; return }
    $ccs = @(Get-Command curl.exe -ErrorAction SilentlyContinue)
    if ($ccs.Count -eq 0) { Write-Host 'STOP curl.exe 를 찾을 수 없다(PATH)'; $end = "$pfx STOP curl-missing"; return }
    if (-not (& $eq ([string]$ccs[0].CommandType) 'Application')) { Write-Host "STOP curl.exe 의 첫 해석이 실행 파일이 아니다($([string]$ccs[0].CommandType)) — 별칭 · 함수가 가린다. 새 창에서 다시(아무것도 보내지 않았다)"; $end = "$pfx STOP curl-not-application"; return }
    $cv = @(curl.exe -q --version 2>$null)
    $global:LASTEXITCODE = 0
    $cm = $null
    if ($cv.Count -gt 0) { $cm = [regex]::Match([string]$cv[0], '\Acurl ([0-9]+)\.([0-9]+)') }
    if ($null -eq $cm -or -not $cm.Success -or [int]$cm.Groups[1].Value -lt 7 -or ([int]$cm.Groups[1].Value -eq 7 -and [int]$cm.Groups[2].Value -lt 84)) { Write-Host 'STOP curl 7.84 이상이 필요하다(-w %header{}) — 아무것도 보내지 않았다'; $end = "$pfx STOP curl-version"; return }
    Write-Host "INFO curl $($cm.Groups[1].Value).$($cm.Groups[2].Value) · $([string]$ccs[0].CommandType) $(& $tilde $ccs[0].Source) — 모드 probe · 공개 호스트만(자격 0)"
    # ---------- 3) probe(측정 — Vault · 클립보드 · port-forward 0) ----------
    $stage = 'probe-stop'
    if (-not (& $stopWord '측정 확인: 공개 호스트 auth. 에 표식 GET 1회 + akadmin 실패 로그인 둘(둘째 XFF 198.51.100.23)을 보낸다 — reputation −2 · 86400 s' 'probe')) { Write-Host 'STOP 정지점에서 중단 — 공개 호스트 요청 0'; $end = 'p1 probe STOP aborted(probe)'; return }
    $stage = 'probe'
    $sinceTxt = [DateTimeOffset]::new([datetime](Get-Date)).AddSeconds(-30).UtcDateTime.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [Globalization.CultureInfo]::InvariantCulture)
    $tmp = [string](New-TemporaryFile).FullName
    [void]$tmps.Add($tmp)
    $mk = [string](& $mkMarker)
    Write-Host "INFO 표식 $mk(비밀 아님 — 블록 V ip · ak-ip 에 JT_V1_MARKER 로 넘긴다) · since $sinceTxt"
    # ① 표식 GET 1회
    $r = & $pubReq 'GET' $mk $null $null $null
    $x = & $edge $r 'marker'
    if ($null -ne $x) { Write-Host "$($x.kind) $($x.what) — 남은 요청 0(다시 돌리면 표식부터 새로)"; $end = "p1 probe $($x.kind) $($x.what)"; return }
    if (-not (& $eq $r.code '404')) { Write-Host "FAIL 표식 GET 기대 404 실제 $($r.code) — 4xx 가 아니면 Traefik 액세스 로그(400–599)에 남지 않는다 · 남은 요청 0"; $end = "p1 probe FAIL marker($($r.code))"; return }
    Write-Host "OK   표식 GET 404 · cf-cache-status=$(& $clean $r.cache)"
    # ② 실패 로그인 둘(둘째 = XFF)
    foreach ($try in 1, 2) {
      $xff = $null
      if ($try -eq 2) { $xff = $xffIp }
      $jar = [string](New-TemporaryFile).FullName
      [void]$tmps.Add($jar)
      # (r5 — U-6 (가)) 시도 표식 = 질의 query 의 값 t080ip=<표식 12자><시도>(URL 인코딩 %3D) — 블록 V ak-ip 가 JT_V1_MARKER 하나로 시도별 Authentik 요청 줄을 찾는다
      $q = $execPath + '?query=t080ip%3D' + $mk.Substring(11) + [string]$try
      $pw = [Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(24)).TrimEnd('=').Replace('+', '-').Replace('/', '_')
      $res = & $tryLogin $jar $pw $xff $q
      $pw = $null
      if (-not (& $eq $res.kind 'OK')) { Write-Host "$($res.kind) $($res.what) — 시도 $try 에서 멈춤(남은 요청 0)"; $end = "p1 probe $($res.kind) $($res.what)"; return }
      Write-Host "OK   실패 로그인 $try — $($res.what)$(if ($xff) { ' · X-Forwarded-For 문서용 값' } else { ' · 헤더 없음' })" }
    $end = "p1 probe DONE marker=$mk since=$sinceTxt" }
  finally {
    foreach ($t in @($tmps)) { Remove-Item -LiteralPath $t -ErrorAction SilentlyContinue }
    Remove-Variable r, x, pw, res, jar -ErrorAction SilentlyContinue
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (-not $end) { $end = "$pfx STOP error($stage)" }
    Write-Host $end
  }
}
