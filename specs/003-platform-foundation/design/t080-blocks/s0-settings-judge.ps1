& {
  # ===== T080 블록 S0 — Authentik 관리 설정 · 토큰 · OOBE 선점 · 이벤트 판정(GET 만 · 쓰기 0) · 창 D · 운영자 · G1 뒤 L9(pre · post) · LX5(post) =====
  # 설계: specs/003-platform-foundation/design/t080-design.md D7-1 · D7-4(이 블록) · C-14 · C-6 · §5-4 #5 · #6 · #7 · r5(Q2′ 2026.11.0 · Q4′) · r5b(QJ-7′ · C5-2) · r5c(UJ-1).
  #   쓰기 블록 S1 은 이 블록의 HTTP 함수를 바이트 그대로 쓴다.
  # 쓰임(r5c — UJ-1): L9(pre → S1 → post) · LX5(post — bootstrap 토큰이 사라지기 전 마지막 읽기 판정 · 블록 X revoke 앞). LX6(토큰 삭제) 뒤에는 토큰이 0 이라
  #   돌리면 STOP token-unrecognized 가 기대다(보안 사건 아님 — 런북) · LX9(Vault 정리) 뒤에는 FAIL kv-read(exit=<rc>)(키 없음). 그 뒤 관리 확인은 LX8 psql · V x · R purged 가 한다.
  # (r5b — QJ-7′) post 단계에 시스템 정보 GET(PostgreSQL INFO)을 두지 않는다 — 그 응답은 요청 헤더(Authorization: Bearer 포함)를 그대로 되돌린다(R-28) ·
  #   JIT · TLS 기록 = D9 L10 운영자 psql(판정 · 끝 줄 바뀜 0) · 하네스 정적 사례 ST-adminsys 가 블록 소스(주석 포함)의 그 경로 문자열 0 을 지킨다.
  # 전제: 창 C = 관리자 kubeconfig 로 kubectl -n identity port-forward --address 127.0.0.1 svc/authentik-server <port>:9000 · 창 C' = kubectl -n vault port-forward svc/vault 18200:8200 ·
  #   창 D = $env:JT_AK_PF_PORT='<port>'; $env:JT_S0_PHASE='pre'(S1 전) 또는 'post'(S1 뒤); pwsh -NoProfile -File '<이 파일의 절대 경로>'
  #   운영자가 akadmin 으로 UI 에 한 번이라도 들어간 뒤(U-3 · L11)에는 $env:JT_S0_UI_LOGGED_IN='1'(값은 1 만 · 그 밖 = FAIL arg) — 첫 pre 는 표식 없이 돌린다(그래야 login=0 기록이 남는다).
  # 순서: 모듈 로깅 가드 → env 인자 판정(클립보드 · root 토큰 앞 — §5-4 #7 ②) → curl 환경 가드(이름 끝 _PROXY · SSLKEYLOGFILE · CURL_CA_BUNDLE · SSL_CERT_FILE · SSL_CERT_DIR —
  #   이름만 내고 멈춤) · curl.exe 첫 해석 = Application → 클립보드 점검(D7-1 공통) → Vault → ① root 토큰 → kv/platform/authentik 의 bootstrap_token 만 메모리로(-field 하나) →
  #   VAULT_TOKEN 바로 제거(KB-4) → 판정(GET 만 · http://127.0.0.1:<port> · --proto =http · 자격 헤더는 stdin 으로만 · 본문은 임시 파일 → 판정 키만 · finally 삭제)
  # 판정: 1 /-/health/ready/ 200(503 · curl 7 → 10 s 뒤 1회 → WAIT) · 2 /api/v3/admin/version/ = 2026.11.0(401 · 403 → STOP token-unrecognized — 본문을 보지 않는다 · G2 금지) ·
  #   3 /api/v3/admin/settings/(값 출력) · 4 /api/v3/core/tokens/ — identifier authentik-bootstrap-token 정확히 1(intent api · expiring false) · 그 밖 = 수 · 접두(앞 두 마디) · managed 수 ·
  #   5 /api/v3/outposts/service_connections/all/ = 0 · 6 OOBE 선점 — akadmin 정확히 1 · email = contact@joshuatech.dev · is_active · internal 사용자 = {akadmin} ·
  #   login 이벤트(actions=login — 정확한 선택 필터 · 부분 일치 action= 는 쓰지 않는다) = 0(표식이 켜져 있으면 판정하지 않고 INFO login=<n>) ·
  #   7 가장 새 이벤트(configuration_warning 제외)의 expires − created 일수 분류(d90 · d365 · other(<n>d) · other(none)) · events_365d(expires > now + 300일 · 최대 50쪽 · 넘으면 ≥5000)
  #   3–7 의 403 은 본문 detail 을 [string]::Equals($d, 'Token invalid/expired', [StringComparison]::Ordinal) 로만 대조한다 — 같으면 STOP · 그 밖 FAIL permission · 해석 실패 · detail 없음 = FAIL permission(unparsed) · 본문 출력 0.
  #   events 질의 근거(Authentik 2026.11.0 원문 — 로컬 사본 · 2026.8.7 과 뜻 같음 · 〔q2p R2 §1〕): events/api/events.py — username = user.username · context.username · 그 사용자 모델 참조
  #   (:90–92 · :137–146) · actions = 정확한 선택(:118–123 — 부분 일치 action= :117 · :130–135 는 쓰지 않는다) · 기본 정렬 -created(:182) · ordering_fields 지정 없음 = 직렬화 필드(created ·
  #   expires — :61–76)로 정렬(api/ordering.py:7–36 — DRF OrderingFilter) · page_size 상한 100(api/pagination.py:25–31 · admin/models.py:111–118 기본 20 · 상한 100) ·
  #   응답 pagination{next · count · …} · results(api/pagination.py:40–53)
  #   경로(ak11 schema.yml — 경로 블록이 8.7 과 같다 · 〔q2p R2 §1〕): /admin/settings/:160 · /admin/version/:263 · /core/tokens/:4265 · /core/users/:4664(username · type 필터) ·
  #   /events/events/:8238 · /outposts/service_connections/all/:11859 · version 응답 = admin/api/version.py:17–52(version_current — 쓰는 키는 이것 하나)
  # 단계별 기대: pre = 1–6 통과(설정 · 이벤트는 정보) · post = 1–6 + 설정 넷 정확(days=90 · initials · false · base_url) + newest=d90(아니면 30 s 뒤 1회 — 그래도 아니면 INFO 로 보류 · FAIL 아님).
  # 끝 줄: s0 <pre|post> PASS(정보 줄은 그 앞) | s0 <단계> WAIT <항목> | s0 <단계> FAIL <항목> 기대 <값> 실제 <값> | s0 <단계> STOP <분류> — STOP 이 FAIL · WAIT 에 가려지지 않게 찾은 것 가운데 STOP 을 먼저 낸다.
  # 원칙: 블록 R 머리 주석과 같다(값 · 토큰 · 해시 출력 0 · 응답 문자열 제어 문자 → ? · fail-closed · 판정 블록 = PATCH · POST · 표식 요청 · 클립보드 쓰기 0).
  # 모의 하네스: pwsh -NoProfile -File <저장소>/specs/003-platform-foundation/design/t080-blocks/harness.ps1 -Only 'S0-*,CB-S0-*,ST-*-S0*'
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
  $akVer = '2026.11.0'
  $akEmail = 'contact@joshuatech.dev'
  $akBase = 'https://auth.joshuatech.dev'
  $clipWarn = '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 비밀번호 관리자의 클립보드 지우기 또는 Set-Clipboard -Value $null 로 직접 비운다'
  $ph = '-'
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
    # ---------- HTTP 함수(블록 S1 이 바이트 그대로 쓴다 — $http · $det · $verCheck · $apiGet · $settingsGet · $clean + 위 헬퍼 $eq · $prop · 하네스가 대조한다) ----------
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
    # ---------- S0 전용 헬퍼 ----------
    $show = { param($v) if ($null -eq $v -or ([string]$v).Length -eq 0) { return '(빈 값)' }; if ($v -is [bool]) { if ($v) { return 'true' } else { return 'false' } }; & $clean $v }
    $num = { param($v) if ($v -is [long] -or $v -is [int]) { return [long]$v }; -1 }
    $finds = [System.Collections.ArrayList]::new()
    $take = { param($r) if (-not (& $eq $r.kind 'PASS')) { [void]$finds.Add([pscustomobject]@{ kind = [string]$r.kind; what = [string]$r.what }); Write-Host "$($r.kind) $($r.what)" } }
    $isAbort = { param($r) (& $eq $r.what 'token-unrecognized') -or (& $eq $r.what 'port-forward-not-running') }
    $tokMsg = 'STOP token-unrecognized — Authentik 이 bootstrap 토큰을 알아보지 못한다(본문 미출력) · G2 금지 · 원인 후보 = bootstrap 미적용 · 토큰 불일치 · akadmin 비활성 — 보안 사건 여부와 재설치는 사용자 판단(블록 V g1 의 bootstrap 판정과 함께 본다)'
    $pfMsg = 'WAIT port-forward 에 닿지 않는다(curl exit 7) — 창 C 의 port-forward 를 확인하고(pod is not running 이면 기다렸다가) 다시 돌린다'
    # 가장 새 이벤트(configuration_warning 제외)의 만료 일수 분류
    $classify = { param($j)
      foreach ($e in @(& $prop $j 'results')) {
        if (& $eq (& $prop $e 'action') 'configuration_warning') { continue }
        try { $c = [DateTimeOffset]::Parse([string](& $prop $e 'created'), [Globalization.CultureInfo]::InvariantCulture); $x = [DateTimeOffset]::Parse([string](& $prop $e 'expires'), [Globalization.CultureInfo]::InvariantCulture) }
        catch { return 'other(unparsed)' }
        $d = ($x - $c).TotalDays
        if ($d -ge 89 -and $d -le 91) { return 'd90' }
        if ($d -ge 364 -and $d -le 366) { return 'd365' }
        return "other($([Math]::Round($d))d)" }
      'other(none)' }
    # ---------- 0) 창 전제 — 모듈 로깅 4키 가드 + 실효 확인이 첫 단계 ----------
    $stage = 'module-logging'
    if ((& $eq $env:JT_S0_PHASE 'pre') -or (& $eq $env:JT_S0_PHASE 'post')) { $ph = [string]$env:JT_S0_PHASE }
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다(아무것도 묻지 않았다)'
      $end = "s0 $ph STOP pwsh-version"; return }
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
      $end = "s0 $ph STOP module-logging"; return }
    # ---------- 1) env 인자(클립보드 점검 · root 토큰 정지점 앞) ----------
    $stage = 'args'
    if (& $eq $ph '-') { Write-Host 'FAIL JT_S0_PHASE 가 pre · post 가 아니다(대소문자 구분) — $env:JT_S0_PHASE 를 정한 뒤 다시(아무것도 묻지 않았다)'; $end = 's0 - FAIL arg(JT_S0_PHASE)'; return }
    $port = [string]$env:JT_AK_PF_PORT
    if ($port -cnotmatch '\A[1-9][0-9]{3,4}\z' -or [int]$port -gt 65535) { Write-Host 'FAIL JT_AK_PF_PORT 가 1000–65535 의 포트 번호가 아니다 — 창 C port-forward 의 로컬 포트를 넣는다(아무것도 묻지 않았다)'; $end = "s0 $ph FAIL arg(JT_AK_PF_PORT)"; return }
    $ui = $false
    if ($null -ne $env:JT_S0_UI_LOGGED_IN) {
      if (& $eq $env:JT_S0_UI_LOGGED_IN '1') { $ui = $true }
      else { Write-Host 'FAIL JT_S0_UI_LOGGED_IN 은 1 만 받는다(UI 로그인 뒤 표식 · 비밀 아님) — 고친 뒤 다시(아무것도 묻지 않았다)'; $end = "s0 $ph FAIL arg(JT_S0_UI_LOGGED_IN)"; return } }
    # ---------- 2) curl 환경 가드 · 실행 파일(값이 오가기 전) ----------
    $stage = 'curl'
    $netBad = @(Get-ChildItem Env: | Where-Object { $_.Name.EndsWith('_PROXY', [StringComparison]::OrdinalIgnoreCase) -or @('SSLKEYLOGFILE', 'CURL_CA_BUNDLE', 'SSL_CERT_FILE', 'SSL_CERT_DIR') -contains $_.Name } | ForEach-Object { $_.Name })
    if ($netBad.Count -gt 0) { Write-Host "STOP 이 창에 curl 동작을 바꾸는 환경 변수가 있다: $($netBad -join ', ') — 값은 내지 않는다. 그 변수를 지운 새 창에서 다시(아무것도 묻지 않았다)"; $end = "s0 $ph STOP curl-env"; return }
    $ccs = @(Get-Command curl.exe -ErrorAction SilentlyContinue)
    if ($ccs.Count -eq 0) { Write-Host 'STOP curl.exe 를 찾을 수 없다(PATH)'; $end = "s0 $ph STOP curl-missing"; return }
    if (-not (& $eq ([string]$ccs[0].CommandType) 'Application')) { Write-Host "STOP curl.exe 의 첫 해석이 실행 파일이 아니다($([string]$ccs[0].CommandType)) — 별칭 · 함수가 가린다. 새 창에서 다시(아무것도 묻지 않았다)"; $end = "s0 $ph STOP curl-not-application"; return }
    $cv = @(curl.exe -q --version 2>$null)
    $global:LASTEXITCODE = 0
    $cm = $null
    if ($cv.Count -gt 0) { $cm = [regex]::Match([string]$cv[0], '\Acurl ([0-9]+)\.([0-9]+)') }
    if ($null -eq $cm -or -not $cm.Success -or [int]$cm.Groups[1].Value -lt 7 -or ([int]$cm.Groups[1].Value -eq 7 -and [int]$cm.Groups[2].Value -lt 55)) { Write-Host 'STOP curl 7.55 이상이 필요하다(-H @- 헤더 stdin) — 아무것도 보내지 않았다'; $end = "s0 $ph STOP curl-version"; return }
    Write-Host "INFO curl $($cm.Groups[1].Value).$($cm.Groups[2].Value) · $([string]$ccs[0].CommandType) $(& $tilde $ccs[0].Source) — 127.0.0.1:$port 만 · GET 만 · 자격은 stdin 헤더로만"
    # ---------- 3) 클립보드 점검(root 토큰 정지점 · Vault 호출보다 먼저) ----------
    $stage = 'clipboard'
    $cs = [string](& $clipCheck)
    if ($cs.Length -gt 0) { $end = "s0 $ph STOP $cs"; return }
    # ---------- 4) Vault 전제 · 도달(토큰 없이) ----------
    $stage = 'vault'
    if (Test-Path "$HOME/.vault-token") { Write-Host 'STOP ~/.vault-token 이 있다 — vault login 흔적. 원인을 확인하고 지운 뒤 다시(아무것도 묻지 않았다)'; $end = "s0 $ph STOP vault-token-file"; return }
    $pre = @(Get-ChildItem Env: | Where-Object { $_.Name.StartsWith('VAULT_', [StringComparison]::OrdinalIgnoreCase) })
    $bad = @($pre | Where-Object { -not ([string]::Equals($_.Name, 'VAULT_ADDR', [StringComparison]::OrdinalIgnoreCase) -and (& $eq $_.Value $vaultAddr)) } | ForEach-Object { $_.Name })
    $pre = $null
    if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_* 환경 변수가 이미 있다: $($bad -join ', ') — 블록은 건드리지 않았다. 확인 뒤 새 창에서 다시(VAULT_ADDR=$vaultAddr 만 허용 · 아무것도 묻지 않았다)"; $end = "s0 $ph STOP vault-env"; return }
    $vcs = @(Get-Command vault -ErrorAction SilentlyContinue)
    if ($vcs.Count -eq 0) { Write-Host 'STOP vault CLI 를 찾을 수 없다(PATH) — 설치 · PATH 확인(아무것도 묻지 않았다)'; $end = "s0 $ph STOP vault-cli-missing"; return }
    $ver = @(vault version 2>$null)
    $global:LASTEXITCODE = 0
    $verLine = '(버전 출력 없음)'
    if ($ver.Count -gt 0) { $verLine = & $clean ([string]$ver[0]).Trim() }
    Write-Host "INFO vault CLI: $verLine · $([string]$vcs[0].CommandType) $(& $tilde $vcs[0].Source) — bootstrap_token 한 필드만 읽는다(쓰기 0)"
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
    if ($ini -isnot [bool] -or $sea -isnot [bool]) { Write-Host "WAIT Vault 에 닿지 않았거나 status 응답을 해석하지 못했다(exit=$rc) — 창 C port-forward 를 확인하고 다시 돌린다(root 토큰은 아직 묻지 않았다)"; $end = "s0 $ph WAIT vault-unreachable"; return }
    if (-not $ini) { Write-Host 'STOP Vault 미초기화 — vault-unseal.md 확인(root 토큰은 아직 묻지 않았다)'; $end = "s0 $ph STOP vault-uninitialized"; return }
    if ($sea) { Write-Host 'STOP Vault sealed — vault-unseal.md §1 · §2 확인(root 토큰은 아직 묻지 않았다)'; $end = "s0 $ph STOP vault-sealed"; return }
    if ($rc -ne 0) { Write-Host "STOP vault status 가 unsealed 인데 exit=$rc — 판단 불가(root 토큰은 아직 묻지 않았다)"; $end = "s0 $ph STOP vault-status"; return }
    Write-Host "OK   Vault 도달 · 초기화됨 · unsealed(server $(& $clean (& $prop $st 'version')))"
    # ---------- 5) root 토큰(정지점 ①) → bootstrap_token 만 메모리 → VAULT_TOKEN 즉시 제거 ----------
    $stage = 'root-token'
    $tok = ([string](& $readSecret 'root 토큰(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)')).Trim()
    if ($tok.Length -eq 0) { $tok = $null; Write-Host 'STOP 빈 입력 — 중단(아무것도 읽지 않았다)'; $end = "s0 $ph STOP input-empty(root-token)"; return }
    if ($tok -cnotmatch '\Ahvs\.[\x21-\x7E]+\z') { $tok = $null; Write-Host 'STOP 입력이 Vault 토큰 꼴(hvs. 로 시작하는 공백 없는 ASCII)이 아니다 — 다른 항목을 붙여 넣었다. Vault 로 보내지 않았다'; $end = "s0 $ph STOP token-form"; return }
    $tokenOwned = $true
    $env:VAULT_TOKEN = $tok
    $tok = $null
    $tl = @(vault token lookup "-format=json" 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $pol = @()
    if ($rc -eq 0) { $pol = @(& $prop (& $prop (& $parseJson $tl) 'data') 'policies') }
    $tl = $null
    if ($rc -ne 0) { Write-Host "STOP root 토큰 확인 실패(token lookup exit=$rc) — 비밀번호 관리자 항목 · 창 C 확인"; $end = "s0 $ph STOP token-lookup"; return }
    if (-not (& $has $pol 'root')) { Write-Host 'STOP 토큰 정책에 root 가 없다 — 이 블록은 root 토큰 전용이다'; $end = "s0 $ph STOP token-not-root"; return }
    $stage = 'kv-read'
    $o = @(vault kv get "-field=bootstrap_token" $kvPath 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue
    $tokenOwned = $false
    if ($rc -ne 0) { $o = $null; Write-Host "FAIL kv 에서 bootstrap_token 을 읽지 못했다(kv get -field exit=$rc — 경로 · 키 · 권한) — 아무것도 보내지 않았다"; $end = "s0 $ph FAIL kv-read(exit=$rc)"; return }
    if ($o.Count -ne 1 -or ([string]$o[0]) -cnotmatch '\A[A-Za-z0-9_-]{64}\z') { $o = $null; Write-Host 'FAIL bootstrap_token 꼴이 64자 base64url 이 아니다(블록 W 가 만든 꼴이 아니다) — 보내지 않았다(값 미출력)'; $end = "s0 $ph FAIL bootstrap-token-form"; return }
    $bt = [string]$o[0]
    $o = $null
    Write-Host "OK   bootstrap_token 을 메모리로 읽었다(값 미출력) · VAULT_TOKEN 제거 · 단계 $ph$(if ($ui) { ' · UI 로그인 표식 1' })"
    # ---------- 6) 판정(GET 만) ----------
    $stage = 'judge'
    $tmp = [string](New-TemporaryFile).FullName
    $tmpOwned = $true
    $base = "http://127.0.0.1:$port"
    # 1 health(자격 0)
    $h = $null
    foreach ($try in 1, 2) {
      $h = & $http 'GET' '/-/health/ready/' $false $null
      if (-not ((& $eq $h.code '503') -or $h.rc -eq 7)) { break }
      if ($try -eq 1) { Write-Host "WAIT $(if ($h.rc -eq 7) { 'port-forward 에 닿지 않는다(curl exit 7)' } else { 'health 503(준비 전)' }) — 10 초 뒤 한 번 더 본다"; Start-Sleep -Seconds 10 } }
    if ($h.rc -eq 7) { Write-Host $pfMsg; $end = "s0 $ph WAIT port-forward-not-running"; return }
    if ($h.rc -ne 0) { Write-Host "FAIL health 요청 실패(curl exit=$($h.rc))"; $end = "s0 $ph FAIL health(curl-exit=$($h.rc))"; return }
    if (& $eq $h.code '503') { Write-Host 'WAIT health 503 — 아직 준비 전이다(첫 migrate 중일 수 있다) · 잠시 뒤 다시 돌린다'; $end = "s0 $ph WAIT health(503)"; return }
    if (-not (& $eq $h.code '200')) { Write-Host "FAIL health 기대 200 실제 $($h.code)"; $end = "s0 $ph FAIL health 기대 200 실제 $($h.code)"; return }
    # 2 version(토큰 인식 관문 — 첫 호출의 상태 코드는 VD-T080-oobe 기록)
    $v = & $verCheck
    if ($v.code) { Write-Host "INFO version GET status=$($v.code)(VD-T080-oobe 기록)" }
    if (& $eq $v.what 'token-unrecognized') { Write-Host $tokMsg; $end = "s0 $ph STOP token-unrecognized"; return }
    if (& $eq $v.what 'port-forward-not-running') { Write-Host $pfMsg; $end = "s0 $ph WAIT port-forward-not-running"; return }
    if (-not (& $eq $v.kind 'PASS')) { Write-Host "$($v.kind) $($v.what)"; $end = "s0 $ph $($v.kind) $($v.what)"; return }
    Write-Host "INFO version_current=$($v.what)"
    # 3 설정 넷(정보 — post 는 아래에서 판정)
    $set = & $settingsGet
    if (& $isAbort $set) { if (& $eq $set.kind 'STOP') { Write-Host $tokMsg } else { Write-Host $pfMsg }; $end = "s0 $ph $($set.kind) $($set.what)"; return }
    & $take $set
    if (& $eq $set.kind 'PASS') { Write-Host "INFO settings event_retention=$(& $show $set.er) · avatars=$(& $show $set.av) · impersonation=$(& $show $set.im) · base_url=$(& $show $set.bu)" }
    # 4 토큰(키는 응답에 없다 — identifier · intent · expiring · managed 만)
    $r = & $apiGet '/api/v3/core/tokens/?page_size=100'
    if (& $isAbort $r) { if (& $eq $r.kind 'STOP') { Write-Host $tokMsg } else { Write-Host $pfMsg }; $end = "s0 $ph $($r.kind) $($r.what)"; return }
    & $take $r
    if (& $eq $r.kind 'PASS') {
      $res = @(& $prop $r.json 'results')
      $cnt = & $num (& $prop (& $prop $r.json 'pagination') 'count')
      $boot = @($res | Where-Object { & $eq (& $prop $_ 'identifier') 'authentik-bootstrap-token' })
      $oth = @($res | Where-Object { -not (& $eq (& $prop $_ 'identifier') 'authentik-bootstrap-token') })
      $pre2 = [ordered]@{}
      foreach ($t in $oth) { $parts = ([string](& $prop $t 'identifier')).Split('-'); $px = $parts[0]; if ($parts.Count -ge 2) { $px = $parts[0] + '-' + $parts[1] }; $px = & $clean $px; if ($pre2.Contains($px)) { $pre2[$px] = [int]$pre2[$px] + 1 } else { $pre2[$px] = 1 } }
      $mg = @($oth | Where-Object { -not [string]::IsNullOrEmpty([string](& $prop $_ 'managed')) }).Count
      $bt1 = 'count=' + $boot.Count
      if ($boot.Count -eq 1) { $bt1 = "intent=$(& $clean (& $prop $boot[0] 'intent')), expiring=$(& $show (& $prop $boot[0] 'expiring'))" }
      Write-Host "INFO tokens=$($res.Count) bootstrap($bt1) others=$(if ($pre2.Count) { @($pre2.Keys | ForEach-Object { "${_}:$($pre2[$_])" }) -join ',' } else { '(없음)' }) managed=$mg"
      if ($cnt -lt 0 -or $cnt -gt $res.Count) { & $take ([pscustomobject]@{ kind = 'STOP'; what = 'tokens(paged)' }) }
      elseif ($boot.Count -ne 1) { & $take ([pscustomobject]@{ kind = 'STOP'; what = "bootstrap-token(count=$($boot.Count))" }) }
      elseif (-not (& $eq (& $prop $boot[0] 'intent') 'api')) { & $take ([pscustomobject]@{ kind = 'STOP'; what = 'bootstrap-token(intent)' }) }
      elseif (-not ((& $prop $boot[0] 'expiring') -is [bool] -and -not (& $prop $boot[0] 'expiring'))) { & $take ([pscustomobject]@{ kind = 'STOP'; what = 'bootstrap-token(expiring)' }) } }
    # 5 서비스 연결(0 기대 — VD-T080-k8s)
    $r = & $apiGet '/api/v3/outposts/service_connections/all/'
    if (& $isAbort $r) { if (& $eq $r.kind 'STOP') { Write-Host $tokMsg } else { Write-Host $pfMsg }; $end = "s0 $ph $($r.kind) $($r.what)"; return }
    & $take $r
    if (& $eq $r.kind 'PASS') {
      $n5 = @(& $prop $r.json 'results').Count
      $c5 = & $num (& $prop (& $prop $r.json 'pagination') 'count')
      if ($c5 -gt $n5) { $n5 = $c5 }
      Write-Host "INFO service_connections=$n5"
      if ($n5 -ne 0) { & $take ([pscustomobject]@{ kind = 'FAIL'; what = "service_connections 기대 0 실제 $n5" }) } }
    # 6 OOBE 선점(이름 · 메일 값 출력 0 — 수와 어긋난 항목 이름만) · oobe=clear 정보 줄은 세 GET(akadmin · internal · login)이 모두 PASS 일 때만 낸다(확인하지 않은 항목을 clear 로 적지 않는다)
    $bad6 = @()
    $akOk = $false
    $intOk = $false
    $loginOk = $false
    $r = & $apiGet '/api/v3/core/users/?username=akadmin'
    if (& $isAbort $r) { if (& $eq $r.kind 'STOP') { Write-Host $tokMsg } else { Write-Host $pfMsg }; $end = "s0 $ph $($r.kind) $($r.what)"; return }
    & $take $r
    if (& $eq $r.kind 'PASS') {
      $akOk = $true
      $u = @(& $prop $r.json 'results')
      if ($u.Count -ne 1) { $bad6 += "akadmin($($u.Count)명)" }
      else {
        if (-not (& $eq (& $prop $u[0] 'username') 'akadmin')) { $bad6 += 'username' }
        if (-not (& $eq (& $prop $u[0] 'email') $akEmail)) { $bad6 += 'email' }
        $ia = & $prop $u[0] 'is_active'
        if (-not ($ia -is [bool] -and $ia)) { $bad6 += 'is_active' } }
      $u = $null }
    $r = & $apiGet '/api/v3/core/users/?type=internal&page_size=20'
    if (& $isAbort $r) { if (& $eq $r.kind 'STOP') { Write-Host $tokMsg } else { Write-Host $pfMsg }; $end = "s0 $ph $($r.kind) $($r.what)"; return }
    & $take $r
    $nInt = -1
    if (& $eq $r.kind 'PASS') {
      $intOk = $true
      $names = @(@(& $prop $r.json 'results') | ForEach-Object { [string](& $prop $_ 'username') })
      $nInt = & $num (& $prop (& $prop $r.json 'pagination') 'count')
      if ($nInt -lt $names.Count) { $nInt = $names.Count }
      if ($nInt -ne 1 -or $names.Count -ne 1 -or -not (& $eq $names[0] 'akadmin')) { $bad6 += "internal=$nInt" }
      $names = $null }
    $r = & $apiGet '/api/v3/events/events/?username=akadmin&actions=login&page_size=1'
    if (& $isAbort $r) { if (& $eq $r.kind 'STOP') { Write-Host $tokMsg } else { Write-Host $pfMsg }; $end = "s0 $ph $($r.kind) $($r.what)"; return }
    & $take $r
    $loginTxt = '?'
    if (& $eq $r.kind 'PASS') {
      $loginOk = $true
      $lc = & $num (& $prop (& $prop $r.json 'pagination') 'count')
      if ($ui) { Write-Host "INFO login=$lc(UI 로그인 표식 1 — 판정하지 않는다 · 판정은 그 전 pre 의 login=0 기록에 기댄다)"; $loginTxt = 'ui-logged-in' }
      else { $loginTxt = [string]$lc; if ($lc -ne 0) { $bad6 += "login=$lc" } } }
    if ($bad6.Count -gt 0) {
      Write-Host "STOP OOBE 선점 의심 — 어긋난 항목: $($bad6 -join ' · ')(이름 · 메일 값 출력 0) — G2 금지 · 보안 사건 후보 · 사용자 판단"
      [void]$finds.Add([pscustomobject]@{ kind = 'STOP'; what = 'oobe-preempted?' }) }
    elseif ($akOk -and $intOk -and $loginOk) { Write-Host "INFO oobe=clear(akadmin email=match active=true internal=$nInt login=$loginTxt)" }
    # 7 이벤트 출력 둘(값 0)
    $r = & $apiGet '/api/v3/events/events/?ordering=-created&page_size=20'
    if (& $isAbort $r) { if (& $eq $r.kind 'STOP') { Write-Host $tokMsg } else { Write-Host $pfMsg }; $end = "s0 $ph $($r.kind) $($r.what)"; return }
    & $take $r
    $newest = 'other(unread)'
    if (& $eq $r.kind 'PASS') { $newest = [string](& $classify $r.json) }
    if ((& $eq $ph 'post') -and (& $eq $r.kind 'PASS') -and -not (& $eq $newest 'd90')) {
      Write-Host "WAIT newest=$newest — 이벤트 지연일 수 있어 30 초 뒤 한 번 더 본다"
      Start-Sleep -Seconds 30
      $r = & $apiGet '/api/v3/events/events/?ordering=-created&page_size=20'
      if (& $isAbort $r) { if (& $eq $r.kind 'STOP') { Write-Host $tokMsg } else { Write-Host $pfMsg }; $end = "s0 $ph $($r.kind) $($r.what)"; return }
      & $take $r
      if (& $eq $r.kind 'PASS') { $newest = [string](& $classify $r.json) }
      if (-not (& $eq $newest 'd90')) { Write-Host "INFO newest=$newest — VD-T080-retention 의 이 출력만 보류한다(PATCH 가 이벤트를 만들지 않았을 수 있다 · FAIL 아님)" } }
    $nowT = [DateTimeOffset]::new([datetime](Get-Date))
    $lim = $nowT.AddDays(300)
    $tot = -1
    $n365 = 0
    $done = $false
    $over = $true
    for ($pg = 1; $pg -le 50 -and -not $done; $pg++) {
      $r = & $apiGet "/api/v3/events/events/?ordering=-expires&page_size=100&page=$pg"
      if (& $isAbort $r) { if (& $eq $r.kind 'STOP') { Write-Host $tokMsg } else { Write-Host $pfMsg }; $end = "s0 $ph $($r.kind) $($r.what)"; return }
      if (-not (& $eq $r.kind 'PASS')) { & $take $r; $over = $false; $n365 = -1; break }
      if ($tot -lt 0) { $tot = & $num (& $prop (& $prop $r.json 'pagination') 'count') }
      foreach ($e in @(& $prop $r.json 'results')) {
        $x = $null
        try { $x = [DateTimeOffset]::Parse([string](& $prop $e 'expires'), [Globalization.CultureInfo]::InvariantCulture) } catch { $x = $null }
        if ($null -eq $x -or $x -le $lim) { $done = $true; $over = $false; break }
        $n365++ }
      if (-not $done -and (& $num (& $prop (& $prop $r.json 'pagination') 'next')) -le 0) { $done = $true; $over = $false } }
    $e365 = [string]$n365
    if ($n365 -lt 0) { $e365 = 'unknown' } elseif ($over) { $e365 = '≥5000' }
    Write-Host "INFO events total=$tot newest=$newest events_365d=$e365"
    # post: 설정 넷 정확
    if ((& $eq $ph 'post') -and (& $eq $set.kind 'PASS')) {
      if (-not (& $eq $set.er 'days=90')) { & $take ([pscustomobject]@{ kind = 'FAIL'; what = "event_retention 기대 days=90 실제 $(& $show $set.er)" }) }
      if (-not (& $eq $set.av 'initials')) { & $take ([pscustomobject]@{ kind = 'FAIL'; what = "avatars 기대 initials 실제 $(& $show $set.av)" }) }
      if (-not ($set.im -is [bool] -and -not $set.im)) { & $take ([pscustomobject]@{ kind = 'FAIL'; what = "impersonation 기대 false 실제 $(& $show $set.im)" }) }
      if (-not (& $eq $set.bu $akBase)) { & $take ([pscustomobject]@{ kind = 'FAIL'; what = "base_url 기대 $akBase 실제 $(& $show $set.bu)" }) } }
    # 끝 줄: 찾은 것 가운데 STOP → FAIL → WAIT 순(STOP 이 가려지지 않게)
    $pick = $null
    foreach ($kd in 'STOP', 'FAIL', 'WAIT') { if ($null -eq $pick) { foreach ($f in $finds) { if ($null -eq $pick -and (& $eq $f.kind $kd)) { $pick = $f } } } }
    if ($null -ne $pick) { $end = "s0 $ph $($pick.kind) $($pick.what)"; return }
    $end = "s0 $ph PASS" }
  finally {
    if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }
    if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }
    if ($tmpOwned) { Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue }
    Remove-Variable bt, tok, tl, pol, st, so, o, r, h, v, set, res, boot, oth, pre, bad, ver, verLine -ErrorAction SilentlyContinue
    try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (Test-Path "$HOME/.vault-token") { Write-Warning '~/.vault-token 이 생겼다 — 즉시 지우고 원인 확인' }
    Write-Host '창 종료 체크리스트(런북 bootstrap.md §3 T080 · 창 D): 창 C · C'' port-forward 는 S1 · S0 post 까지 두고 마지막에 종료(Ctrl+C) · 이 창을 닫는다 · 끝 줄과 INFO 줄을 컨트롤러에게 붙인다'
    if (-not $end) { $end = "s0 $ph STOP error($stage)" }
    Write-Host $end
  }
}
