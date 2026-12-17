& {
  # ===== T080 블록 X — bootstrap 토큰 · akadmin 세션 정리(LX6 revoke — Authentik API 쓰기 둘 · 마지막 superuser 자격 삭제) · 창 D · 운영자 · G1 점검 뒤 · G2 전 =====
  # 설계: specs/003-platform-foundation/design/t080-design.md D7-1 · D7-7a(이 블록) · D9 LX6 · C-29 · C-30 · C-31 · §5-2 3 · r5(Q4′) · r5 고침(〔VA5-6〕 · 〔VB5-2〕) · r5c(U-7 · UJ-1) ·
  #   (② 전 — BJ-16 · BJ-17 · 빌드 4 고침 2).
  # 모드: $env:JT_X1_MODE='revoke' 하나(Ordinal — 그 밖 값 = x1 - FAIL arg(JT_X1_MODE)). 비밀번호 교체 모드는 없다(UJ-1) — 교체는 LX7 운영자 UI(관리 인터페이스 akadmin) ·
  #   이 블록은 값을 만들거나 넘기거나 클립보드에 올리지 않는다(클립보드는 root 토큰을 붙여 넣은 뒤 비우기만 한다).
  # 전제(운영자가 확인한 뒤): LX5 v1 x PASS pruned · s0 post PASS(토큰이 사라지기 전 마지막 읽기 판정 — PR-D 머지 · ES · Secret 정리 끝 = env 먼저 · R-16) ·
  #   VD-T080-pf 확인(L11 기록 — L11 을 건너뛰었으면 이 블록 전에 L11 꼴로 한 번: RV → port-forward UI 로그인 → 로그아웃 · 그 세션은 아래 2a 가 지운다)
  #   — 이 블록 뒤 Authentik 관리 길은 port-forward UI(옛 bootstrap 비밀번호 — 블록 RV)뿐이다.
  # 창: 창 C = 관리자 kubeconfig 로 kubectl -n identity port-forward --address 127.0.0.1 svc/authentik-server <port>:9000 · 창 C' = kubectl -n vault port-forward svc/vault 18200:8200 ·
  #   창 D = $env:JT_AK_PF_PORT='<port>'; $env:JT_X1_MODE='revoke'; pwsh -NoProfile -File '<이 파일의 절대 경로>'
  # 앞부분(블록 S0 함수의 바이트 사본 — $eq · $has · $prop · $parseJson · $clean · $tilde · $readSecret · $http · $det · $verCheck · $apiGet · $num · 정지점 $stopWord = 블록 S1 · W 사본 ·
  #   $clipCheck = 클립보드 점검 블록 공통 — 하네스가 AST 로 뽑은 글자의 sha256 을 대조한다): 모듈 로깅 가드 → env 인자 → curl 환경 가드 · curl.exe 첫 해석 = Application · 7.84 이상
  #   (응답 헤더 Date 를 -w %header{date} 로 읽는다 — 이 PC 의 System32 curl 8.23.0 · Git curl 8.4.0 확인 2026-12-07) → 클립보드 점검 → Vault → 정지점 ① root 토큰 →
  #   kv/platform/authentik 의 bootstrap_token 만 메모리로(-field 하나) → VAULT_TOKEN 바로 제거(KB-4) → 꼴 64자 base64url →
  #   ① GET /-/health/ready/ 200(503 · curl 7 → 10 s 뒤 1회 → WAIT) ② GET /api/v3/admin/version/ = 2026.11.0(401 · 403 → STOP token-unrecognized — 정리 전이면 보안 사건 후보 · G2 금지 ·
  #     (고침 2 — BJ-17) 이 갈래만 끝 줄 바로 앞 INFO now=<UTC ISO-8601> (client-clock) — 앞 실행이 DELETE 204 뒤 거부 확인만 실패했으면 LX8 <revoked-at> = 이 값(표지는 빼고)) ·
  #   ③ GET /api/v3/core/users/?username=akadmin → 정확히 1 · is_active · email = contact@joshuatech.dev · type = internal → pk 만 메모리(어긋나면 STOP akadmin-unexpected — 항목 이름만)
  # revoke(LX6 — 쓰기 둘):
  #   1 GET /api/v3/core/tokens/?page_size=100 → identifier authentik-bootstrap-token 정확히 1(intent api · expiring false — S0 판정 4 와 같은 규칙) · 그 밖 토큰 = identifier 접두(앞 두 마디)
  #     ak-outpost 이고 managed 가 있는 것만(embedded outpost — 그 밖 = STOP tokens-unexpected(<접두:수>) · 이름 접두 · 수만 · 100개 넘음 = STOP tokens(paged)) → INFO tokens before=<n> others=<접두:수>
  #     (토큰 목록 응답에 key 가 없다 — ak11 core/api/tokens.py:34–108 · 임시 파일에 토큰 값이 생기지 않는다)
  #   2 정지점 revoke(되돌릴 수 없다 — 안내: 토큰 · akadmin 세션이 사라진다 · 그 뒤 관리 길 = port-forward UI · 곧바로 LX7 · Vault 정리(LX9)는 LX8 psql 이 t · 0 · 0 일 때만)
  #   2a akadmin 세션 정리(재시도 0): GET /api/v3/core/authenticated_sessions/?user__username=akadmin&page_size=100 → pagination.count = n(수만 — uuid · IP · UA · geo · asn 값 출력 0) →
  #     n ≥ 1 이면 DELETE /api/v3/core/authenticated_sessions/bulk_delete/?user_pks=<akadmin pk>(그 pk 하나뿐 — 다른 사용자의 세션 0) → 200 · 본문 deleted(정보) /
  #     403 + detail 대조 token → STOP token-unrecognized / 그 밖 · curl 실패 → FAIL sessions-delete(<code>) → 같은 GET 다시 = 0(아니면 FAIL sessions-remain(<m>)) — 셋 모두 토큰 삭제 0 ·
  #     다시 돌려도 된다(ak11 core/api/authenticated_sessions.py:125–169 · schema.yml /core/authenticated_sessions/:3340 · bulk_delete:3451 — 2026.11.0 은 비밀번호를 바꿔도 세션을 끊지 않는다)
  #   3 DELETE /api/v3/core/tokens/authentik-bootstrap-token/(같은 토큰으로 자기 삭제 · 재시도 0 · ak11 core/api/tokens.py:123–146 · schema core_tokens_destroy 204 — :4342) → 204 /
  #     404 → STOP token-absent / 401 · 403 → STOP token-unrecognized / curl 52 · 56 · 28(응답 유실) → 4 로 판정 / curl 7 → WAIT(보내지 않았다) / 그 밖 → FAIL delete(<code>)
  #   4 거부 확인: 같은 토큰 GET /api/v3/admin/version/ → 403 + detail 대조 token($det — Ordinal)이어야 PASS(ak11 api/authentication.py:113–148) /
  #     3 이 204 였는데 200 → STOP held-token-still-valid / 응답 유실 뒤 200 → FAIL delete-not-done(DELETE 가 닿지 않았다 — 다시 돌려도 된다) / 그 밖 → FAIL recheck(<code>) ·
  #     PASS 면 그 403 의 Date 헤더(서버 시계 · RFC 9110 IMF-fixdate · ParseExact 'r' · InvariantCulture)를 UTC yyyy-MM-ddTHH:mm:ssZ 로 → revoked-at(없거나 읽지 못하면 블록 시계
  #     Get-Date(UTC 로) + (client-clock)) — 서버 시계를 먼저 쓰는 까닭: LX8 이 비교하는 password_change_date 도 서버의 now() 다
  # 끝 줄: 바로 앞 줄 INFO revoked-at=<UTC ISO-8601>[ (client-clock)](운영자가 LX8 psql 의 <revoked-at> 에 글자 그대로 — (client-clock) 표지는 빼고) →
  #   x1 revoke PASS identifier=authentik-bootstrap-token sessions-deleted=<n> after=403(Token invalid/expired) others=<접두:수>[ (response-lost — recheck)] |
  #   x1 revoke WAIT <분류> | x1 revoke FAIL <분류> | x1 revoke STOP <분류>(② 첫 관문 token-unrecognized 갈래만 바로 앞 줄 INFO now=<UTC ISO-8601> (client-clock) — 고침 2 · BJ-17) |
  #   x1 - FAIL arg(JT_X1_MODE)
  # 다음: LX7 운영자 UI 비밀번호 교체(블록 RV → port-forward UI) → LX8 psql(changed_after_revoke = t · akadmin_sessions = 0 · bootstrap_tokens = 0 — 고침 2 · BJ-16) → LX9 블록 R 기본 → 블록 X2
  # 쓰지 않는 것: 새 토큰 · 다른 사용자 · 그룹 · 설정 바꾸기 · 비밀번호 바꾸기(교체는 LX7 운영자 UI — 하네스 shim 이 그 API 호출을 보면 FAIL) · 비밀번호를 Vault 에 쓰기(U-5 (가)) ·
  #   akadmin 밖 사용자의 세션 지우기 · 클립보드에 값 올리기 · Date 밖의 응답 헤더 읽기
  # 원칙: 블록 R 머리 주석과 같다(값 · 토큰 · 해시 출력 0 · 응답 문자열 제어 문자 → ? · fail-closed · 자격 헤더는 stdin 으로만 · 127.0.0.1 만).
  # 모의 하네스: pwsh -NoProfile -File <저장소>/specs/003-platform-foundation/design/t080-blocks/harness.ps1 -Only 'X-*,CB-X-*,ST-*-X,ST-x1-*'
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
  $clipWarn = '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 비밀번호 관리자의 클립보드 지우기 또는 Set-Clipboard -Value $null 로 직접 비운다'
  $md = '-'
  $end = ''
  $revInfo = ''
  $nowInfo = ''
  $stage = 'start'
  $tokenOwned = $false
  $addrOwned = $false
  $tmpOwned = $false
  $tmp = ''
  $bt = $null
  $errTop = $null
  if ($Error.Count -gt 0) { $errTop = $Error[0] }
  try {
    # ---------- 헬퍼(블록 S0 의 바이트 사본 — 값을 출력하지 않는다) ----------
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
    # 정지점(블록 S1 · W · RV 의 바이트 사본 — 입력 버퍼를 비운 직후 가린 타자 단어 · 대소문자 구분)
    $stopWord = { param($msg, $word)
      try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
      $ans = Read-Host "$msg — 진행하려면 $word 입력 후 Enter(입력은 가려진다 · 대소문자 구분 · 그 외 입력 = 중단)" -MaskInput
      [string]::Equals([string]$ans, [string]$word, [StringComparison]::Ordinal) }
    # 클립보드 점검(설계 D7-1 · P-46 · §5-4 #5 · #6 — 블록 R · W · RV · S0 · S1 · X · X2 에 같은 바이트로 들어 있다 · 하네스가 대조한다). 읽기만 한다(정확한 값 이름 · DWORD 만):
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
    # ---------- HTTP 함수(블록 S0 의 바이트 사본 — $http · $det · $verCheck · $apiGet · 그 헬퍼 $eq · $prop · $clean — 하네스가 대조한다) ----------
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
    # 정수 읽기(블록 S0 의 바이트 사본 — 정수가 아니면 -1)
    $num = { param($v) if ($v -is [long] -or $v -is [int]) { return [long]$v }; -1 }
    # ---------- X 전용 ----------
    # X 의 쓰기 · 거부 확인 HTTP($http 와 같은 규약 — curl.exe 첫 인자 -q · --max-time 20 · --proto =http · 127.0.0.1 만 · 본문은 임시 파일 → 판정 키만 · 자격은 stdin 헤더로만 ·
    #   본문 보내기 0): 본문 없는 DELETE 둘(세션 일괄 · 토큰) · 거부 확인 GET(응답 헤더 Date 하나만 — -w %header{date} · curl 7.84 이상)
    #   돌려주는 것 = rc · code · json · date(Date 헤더 값 · 없으면 빈 값 — 받은 글자는 출력하지 않는다)
    $httpX = { param($method, $path, $wantDate)
      Clear-Content -LiteralPath $tmp
      $wf = '%{http_code}'
      if ($wantDate) { $wf = '%{http_code}\n%header{date}' }
      $ca = @('-q', '-sS', '--max-time', '20', '--proto', '=http', '-o', $tmp, '-w', $wf)
      if (-not (& $eq $method 'GET')) { $ca += @('-X', $method) }
      $ca += @('-H', '@-', ($base + $path))
      $hdr = @('Authorization: Bearer ' + $bt)
      $out = @($hdr | curl.exe @ca 2>$null)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      $hdr = $null
      $ls = @(@($out) | ForEach-Object { [string]$_ })
      $out = $null
      $code = ''
      $dt = ''
      if ($rc -eq 0 -and $ls.Count -ge 1) { $code = $ls[0].Trim() }
      if ($rc -eq 0 -and $wantDate -and $ls.Count -ge 2) { $dt = (@($ls | Select-Object -Skip 1) -join '').Trim() }
      $ls = $null
      if ($code -cnotmatch '\A[0-9]{3}\z') { return [pscustomobject]@{ rc = $rc; code = ''; json = $null; date = '' } }
      $txt = Get-Content -Raw -LiteralPath $tmp
      $j = $null
      if (-not [string]::IsNullOrWhiteSpace([string]$txt)) { try { $j = ([string]$txt) | ConvertFrom-Json -DateKind String } catch { $j = $null } }
      $txt = $null
      [pscustomobject]@{ rc = $rc; code = $code; json = $j; date = $dt } }
    # revoke 1 목록 판정(key 0 — identifier · intent · expiring · managed 만 읽는다): bootstrap 정확히 1(S0 판정 4 와 같은 규칙) · 그 밖 = 접두(앞 두 마디) ak-outpost + managed 만
    #   돌려주는 것 = kind(PASS · STOP) · what(STOP 분류) · n(토큰 수) · oth(ak-outpost 접두:수 · 없으면 (없음))
    $tokJudge = { param($j)
      $res = @(& $prop $j 'results')
      $cnt = & $num (& $prop (& $prop $j 'pagination') 'count')
      $boot = @($res | Where-Object { & $eq (& $prop $_ 'identifier') 'authentik-bootstrap-token' })
      $okp = [ordered]@{}
      $badp = [ordered]@{}
      foreach ($t in @($res | Where-Object { -not (& $eq (& $prop $_ 'identifier') 'authentik-bootstrap-token') })) {
        $parts = ([string](& $prop $t 'identifier')).Split('-')
        $px = $parts[0]
        if ($parts.Count -ge 2) { $px = $parts[0] + '-' + $parts[1] }
        $px = & $clean $px
        $hp = $badp
        if ((& $eq $px 'ak-outpost') -and -not [string]::IsNullOrEmpty([string](& $prop $t 'managed'))) { $hp = $okp }
        if ($hp.Contains($px)) { $hp[$px] = [int]$hp[$px] + 1 } else { $hp[$px] = 1 } }
      $oth = '(없음)'
      if ($okp.Count -gt 0) { $oth = @($okp.Keys | ForEach-Object { "${_}:$($okp[$_])" }) -join ',' }
      $kd = 'PASS'
      $wt = ''
      if ($cnt -lt 0 -or $cnt -gt $res.Count) { $kd = 'STOP'; $wt = 'tokens(paged)' }
      elseif ($boot.Count -ne 1) { $kd = 'STOP'; $wt = "bootstrap-token(count=$($boot.Count))" }
      elseif (-not (& $eq (& $prop $boot[0] 'intent') 'api')) { $kd = 'STOP'; $wt = 'bootstrap-token(intent)' }
      elseif (-not ((& $prop $boot[0] 'expiring') -is [bool] -and -not (& $prop $boot[0] 'expiring'))) { $kd = 'STOP'; $wt = 'bootstrap-token(expiring)' }
      elseif ($badp.Count -gt 0) { $kd = 'STOP'; $wt = 'tokens-unexpected(' + (@($badp.Keys | ForEach-Object { "${_}:$($badp[$_])" }) -join ',') + ')' }
      [pscustomobject]@{ kind = $kd; what = $wt; n = $res.Count; oth = $oth } }
    $tokMsg = 'STOP token-unrecognized — Authentik 이 Vault 의 bootstrap 토큰을 알아보지 못한다(401 · 403 — 본문 미출력) · 이 요청에서 쓰기 0 — 이 블록이 앞서 토큰 DELETE 까지 간 뒤(x1 revoke PASS · FAIL recheck · FAIL delete …) 다시 돌린 것이면 기대(토큰이 이미 지워졌다 — 끝 줄을 컨트롤러에게 붙이고 LX7 로) · 처음 돌린 것이면(LX5 s0 post PASS 뒤) 보안 사건 후보 · G2 금지 · 사용자 판단'
    $pfMsg = 'WAIT port-forward 에 닿지 않는다(curl exit 7 — 이 요청은 보내지 못했다) — 창 C 의 port-forward 를 확인하고 다시 돌린다'
    # ---------- 0) 창 전제 — 모듈 로깅 4키 가드 + 실효 확인이 첫 단계 ----------
    $stage = 'module-logging'
    if (& $eq $env:JT_X1_MODE 'revoke') { $md = 'revoke' }
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다(아무것도 묻지 않았다)'
      $end = "x1 $md STOP pwsh-version"; return }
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
      $end = "x1 $md STOP module-logging"; return }
    # ---------- 1) env 인자(클립보드 점검 · root 토큰 정지점 앞) ----------
    $stage = 'args'
    if (& $eq $md '-') { Write-Host 'FAIL JT_X1_MODE 는 revoke 하나만 받는다(대소문자 구분 · 비밀번호 교체 모드는 없다 — 교체는 LX7 운영자 UI · UJ-1) — $env:JT_X1_MODE 를 revoke 로 정한 뒤 다시(아무것도 묻지 않았다)'; $end = 'x1 - FAIL arg(JT_X1_MODE)'; return }
    $port = [string]$env:JT_AK_PF_PORT
    if ($port -cnotmatch '\A[1-9][0-9]{3,4}\z' -or [int]$port -gt 65535) { Write-Host 'FAIL JT_AK_PF_PORT 가 1000–65535 의 포트 번호가 아니다 — 창 C port-forward 의 로컬 포트를 넣는다(아무것도 묻지 않았다)'; $end = 'x1 revoke FAIL arg(JT_AK_PF_PORT)'; return }
    # ---------- 2) curl 환경 가드 · 실행 파일(값이 오가기 전) ----------
    $stage = 'curl'
    $netBad = @(Get-ChildItem Env: | Where-Object { $_.Name.EndsWith('_PROXY', [StringComparison]::OrdinalIgnoreCase) -or @('SSLKEYLOGFILE', 'CURL_CA_BUNDLE', 'SSL_CERT_FILE', 'SSL_CERT_DIR') -contains $_.Name } | ForEach-Object { $_.Name })
    if ($netBad.Count -gt 0) { Write-Host "STOP 이 창에 curl 동작을 바꾸는 환경 변수가 있다: $($netBad -join ', ') — 값은 내지 않는다. 그 변수를 지운 새 창에서 다시(아무것도 묻지 않았다)"; $end = 'x1 revoke STOP curl-env'; return }
    $ccs = @(Get-Command curl.exe -ErrorAction SilentlyContinue)
    if ($ccs.Count -eq 0) { Write-Host 'STOP curl.exe 를 찾을 수 없다(PATH)'; $end = 'x1 revoke STOP curl-missing'; return }
    if (-not (& $eq ([string]$ccs[0].CommandType) 'Application')) { Write-Host "STOP curl.exe 의 첫 해석이 실행 파일이 아니다($([string]$ccs[0].CommandType)) — 별칭 · 함수가 가린다. 새 창에서 다시(아무것도 묻지 않았다)"; $end = 'x1 revoke STOP curl-not-application'; return }
    $cv = @(curl.exe -q --version 2>$null)
    $global:LASTEXITCODE = 0
    $cm = $null
    if ($cv.Count -gt 0) { $cm = [regex]::Match([string]$cv[0], '\Acurl ([0-9]+)\.([0-9]+)') }
    if ($null -eq $cm -or -not $cm.Success -or [int]$cm.Groups[1].Value -lt 7 -or ([int]$cm.Groups[1].Value -eq 7 -and [int]$cm.Groups[2].Value -lt 84)) { Write-Host 'STOP curl 7.84 이상이 필요하다(-H @- 헤더 stdin · -w %header{date} 응답 헤더 Date) — 아무것도 보내지 않았다'; $end = 'x1 revoke STOP curl-version'; return }
    Write-Host "INFO curl $($cm.Groups[1].Value).$($cm.Groups[2].Value) · $([string]$ccs[0].CommandType) $(& $tilde $ccs[0].Source) — 127.0.0.1:$port 만 · GET · DELETE 둘(세션 일괄 · 토큰) · 자격은 stdin 헤더로만 · 응답 헤더는 Date 하나(거부 확인)"
    # ---------- 3) 클립보드 점검(root 토큰 정지점 · Vault 호출보다 먼저) ----------
    $stage = 'clipboard'
    $cs = [string](& $clipCheck)
    if ($cs.Length -gt 0) { $end = "x1 revoke STOP $cs"; return }
    # ---------- 4) Vault 전제 · 도달(토큰 없이) ----------
    $stage = 'vault'
    if (Test-Path "$HOME/.vault-token") { Write-Host 'STOP ~/.vault-token 이 있다 — vault login 흔적. 원인을 확인하고 지운 뒤 다시(아무것도 묻지 않았다)'; $end = 'x1 revoke STOP vault-token-file'; return }
    $pre = @(Get-ChildItem Env: | Where-Object { $_.Name.StartsWith('VAULT_', [StringComparison]::OrdinalIgnoreCase) })
    $bad = @($pre | Where-Object { -not ([string]::Equals($_.Name, 'VAULT_ADDR', [StringComparison]::OrdinalIgnoreCase) -and (& $eq $_.Value $vaultAddr)) } | ForEach-Object { $_.Name })
    $pre = $null
    if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_* 환경 변수가 이미 있다: $($bad -join ', ') — 블록은 건드리지 않았다. 확인 뒤 새 창에서 다시(VAULT_ADDR=$vaultAddr 만 허용 · 아무것도 묻지 않았다)"; $end = 'x1 revoke STOP vault-env'; return }
    $vcs = @(Get-Command vault -ErrorAction SilentlyContinue)
    if ($vcs.Count -eq 0) { Write-Host 'STOP vault CLI 를 찾을 수 없다(PATH) — 설치 · PATH 확인(아무것도 묻지 않았다)'; $end = 'x1 revoke STOP vault-cli-missing'; return }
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
    if ($ini -isnot [bool] -or $sea -isnot [bool]) { Write-Host "WAIT Vault 에 닿지 않았거나 status 응답을 해석하지 못했다(exit=$rc) — 창 C port-forward 를 확인하고 다시 돌린다(root 토큰은 아직 묻지 않았다)"; $end = 'x1 revoke WAIT vault-unreachable'; return }
    if (-not $ini) { Write-Host 'STOP Vault 미초기화 — vault-unseal.md 확인(root 토큰은 아직 묻지 않았다)'; $end = 'x1 revoke STOP vault-uninitialized'; return }
    if ($sea) { Write-Host 'STOP Vault sealed — vault-unseal.md §1 · §2 확인(root 토큰은 아직 묻지 않았다)'; $end = 'x1 revoke STOP vault-sealed'; return }
    if ($rc -ne 0) { Write-Host "STOP vault status 가 unsealed 인데 exit=$rc — 판단 불가(root 토큰은 아직 묻지 않았다)"; $end = 'x1 revoke STOP vault-status'; return }
    Write-Host "OK   Vault 도달 · 초기화됨 · unsealed(server $(& $clean (& $prop $st 'version')))"
    # ---------- 5) root 토큰(정지점 ①) → bootstrap_token 만 메모리 → VAULT_TOKEN 즉시 제거 ----------
    $stage = 'root-token'
    $tok = ([string](& $readSecret 'root 토큰(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)')).Trim()
    if ($tok.Length -eq 0) { $tok = $null; Write-Host 'STOP 빈 입력 — 중단(아무것도 읽지 않았다)'; $end = 'x1 revoke STOP input-empty(root-token)'; return }
    if ($tok -cnotmatch '\Ahvs\.[\x21-\x7E]+\z') { $tok = $null; Write-Host 'STOP 입력이 Vault 토큰 꼴(hvs. 로 시작하는 공백 없는 ASCII)이 아니다 — 다른 항목을 붙여 넣었다. Vault 로 보내지 않았다'; $end = 'x1 revoke STOP token-form'; return }
    $tokenOwned = $true
    $env:VAULT_TOKEN = $tok
    $tok = $null
    $tl = @(vault token lookup "-format=json" 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $pol = @()
    if ($rc -eq 0) { $pol = @(& $prop (& $prop (& $parseJson $tl) 'data') 'policies') }
    $tl = $null
    if ($rc -ne 0) { Write-Host "STOP root 토큰 확인 실패(token lookup exit=$rc) — 비밀번호 관리자 항목 · 창 C 확인"; $end = 'x1 revoke STOP token-lookup'; return }
    if (-not (& $has $pol 'root')) { Write-Host 'STOP 토큰 정책에 root 가 없다 — 이 블록은 root 토큰 전용이다'; $end = 'x1 revoke STOP token-not-root'; return }
    $stage = 'kv-read'
    $o = @(vault kv get "-field=bootstrap_token" $kvPath 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue
    $tokenOwned = $false
    if ($rc -ne 0) { $o = $null; Write-Host "FAIL kv 에서 bootstrap_token 을 읽지 못했다(kv get -field exit=$rc — 경로 · 키 · 권한 · LX9 뒤면 키가 없다) — 아무것도 보내지 않았다"; $end = "x1 revoke FAIL kv-read(exit=$rc)"; return }
    if ($o.Count -ne 1 -or ([string]$o[0]) -cnotmatch '\A[A-Za-z0-9_-]{64}\z') { $o = $null; Write-Host 'FAIL bootstrap_token 꼴이 64자 base64url 이 아니다(블록 W 가 만든 꼴이 아니다) — 보내지 않았다(값 미출력)'; $end = 'x1 revoke FAIL bootstrap-token-form'; return }
    $bt = [string]$o[0]
    $o = $null
    Write-Host 'OK   bootstrap_token 을 메모리로 읽었다(값 미출력) · VAULT_TOKEN 제거'
    # ---------- 6) 앞부분 판정(GET 만 — ① health ② version ③ akadmin) ----------
    $stage = 'pre-check'
    $tmp = [string](New-TemporaryFile).FullName
    $tmpOwned = $true
    $base = "http://127.0.0.1:$port"
    $h = $null
    foreach ($try in 1, 2) {
      $h = & $http 'GET' '/-/health/ready/' $false $null
      if (-not ((& $eq $h.code '503') -or $h.rc -eq 7)) { break }
      if ($try -eq 1) { Write-Host "WAIT $(if ($h.rc -eq 7) { 'port-forward 에 닿지 않는다(curl exit 7)' } else { 'health 503(준비 전)' }) — 10 초 뒤 한 번 더 본다"; Start-Sleep -Seconds 10 } }
    if ($h.rc -eq 7) { Write-Host $pfMsg; $end = 'x1 revoke WAIT port-forward-not-running'; return }
    if ($h.rc -ne 0) { Write-Host "FAIL health 요청 실패(curl exit=$($h.rc))"; $end = "x1 revoke FAIL health(curl-exit=$($h.rc))"; return }
    if (& $eq $h.code '503') { Write-Host 'WAIT health 503 — 아직 준비 전이다 · 잠시 뒤 다시 돌린다(쓰기 0)'; $end = 'x1 revoke WAIT health(503)'; return }
    if (-not (& $eq $h.code '200')) { Write-Host "FAIL health 기대 200 실제 $($h.code)"; $end = "x1 revoke FAIL health 기대 200 실제 $($h.code)"; return }
    $v = & $verCheck
    # (고침 2 — BJ-17) 첫 관문 token-unrecognized 갈래만: 블록 시계(UTC · client-clock 꼴 — 아래 revoked-at 대체 꼴과 같다)를 끝 줄 바로 앞 INFO now 로 — 앞 실행이 DELETE 204 뒤 거부 확인만
    #   실패했으면(FAIL recheck(…)) LX8 의 <revoked-at> 은 이 값이다(실제 삭제보다 늦어 판정이 더 엄하다 · (client-clock) 표지는 빼고 넣는다 · 런북 실패 표)
    if (& $eq $v.what 'token-unrecognized') { Write-Host $tokMsg; $nowInfo = 'INFO now=' + ([DateTimeOffset]::new([datetime](Get-Date))).UtcDateTime.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [Globalization.CultureInfo]::InvariantCulture) + ' (client-clock)'; $end = 'x1 revoke STOP token-unrecognized'; return }
    if (& $eq $v.what 'port-forward-not-running') { Write-Host $pfMsg; $end = 'x1 revoke WAIT port-forward-not-running'; return }
    if (-not (& $eq $v.kind 'PASS')) { Write-Host "$($v.kind) $($v.what) — 쓰기 0"; $end = "x1 revoke $($v.kind) $($v.what)"; return }
    Write-Host "INFO version_current=$($v.what)"
    $r = & $apiGet '/api/v3/core/users/?username=akadmin'
    if (& $eq $r.what 'token-unrecognized') { Write-Host $tokMsg; $end = 'x1 revoke STOP token-unrecognized'; return }
    if (& $eq $r.what 'port-forward-not-running') { Write-Host $pfMsg; $end = 'x1 revoke WAIT port-forward-not-running'; return }
    if (-not (& $eq $r.kind 'PASS')) { Write-Host "$($r.kind) akadmin 조회 $($r.what) — 쓰기 0(본문 미출력)"; $end = "x1 revoke $($r.kind) $($r.what)"; return }
    $u = @(& $prop $r.json 'results')
    $r = $null
    $bad3 = @()
    $pk = [long]-1
    if ($u.Count -ne 1) { $bad3 += "akadmin($($u.Count)명)" }
    else {
      if (-not (& $eq (& $prop $u[0] 'username') 'akadmin')) { $bad3 += 'username' }
      if (-not (& $eq (& $prop $u[0] 'email') $akEmail)) { $bad3 += 'email' }
      $ia = & $prop $u[0] 'is_active'
      if (-not ($ia -is [bool] -and $ia)) { $bad3 += 'is_active' }
      if (-not (& $eq (& $prop $u[0] 'type') 'internal')) { $bad3 += 'type' }
      $pk = & $num (& $prop $u[0] 'pk')
      if ($pk -lt 1) { $bad3 += 'pk' } }
    $u = $null
    if ($bad3.Count -gt 0) { Write-Host "STOP akadmin 이 기대(정확히 1 · email · is_active · type=internal)와 다르다 — 어긋난 항목: $($bad3 -join ' · ')(이름 · 메일 값 출력 0) · 쓰기 0 — 사람 판단(블록 S0 · V 와 함께 본다)"; $end = 'x1 revoke STOP akadmin-unexpected'; return }
    Write-Host 'OK   akadmin 정확히 1 · email · is_active · type=internal(값 미출력 · pk 는 메모리에만)'
    # ---------- 7) revoke 1 — 토큰 목록 판정 ----------
    $stage = 'tokens'
    $r = & $apiGet '/api/v3/core/tokens/?page_size=100'
    if (& $eq $r.what 'token-unrecognized') { Write-Host $tokMsg; $end = 'x1 revoke STOP token-unrecognized'; return }
    if (& $eq $r.what 'port-forward-not-running') { Write-Host $pfMsg; $end = 'x1 revoke WAIT port-forward-not-running'; return }
    if (-not (& $eq $r.kind 'PASS')) { Write-Host "$($r.kind) 토큰 목록 $($r.what) — 쓰기 0(본문 미출력)"; $end = "x1 revoke $($r.kind) $($r.what)"; return }
    $tj = & $tokJudge $r.json
    $r = $null
    Write-Host "INFO tokens before=$($tj.n) others=$($tj.oth)"
    if (-not (& $eq $tj.kind 'PASS')) { Write-Host "STOP 토큰 목록이 정리 전 기대(bootstrap 정확히 1 · intent api · 만료 없음 · 그 밖 ak-outpost managed 만)와 다르다 — $($tj.what)(이름 접두 · 수만) · 쓰기 0 — 정리 전에 누가 토큰을 만들었거나 bootstrap 이 달라졌다(사람 판단)"; $end = "x1 revoke STOP $($tj.what)"; return }
    # ---------- 8) 정지점 revoke(되돌릴 수 없다) ----------
    $stage = 'revoke'
    Write-Host 'PLAN revoke — ① akadmin 로그인 세션 전부 일괄 삭제(user_pks = akadmin pk 하나 · 다시 본 수 0 이어야 다음) → ② bootstrap 토큰 자기 삭제(DELETE 1회 · 재시도 0) → ③ 같은 토큰 version GET 403 확인 · revoked-at(서버 Date)'
    Write-Host '안내: 이 토큰을 지우면 Authentik 관리 API 의 bootstrap 자격이 사라진다 · akadmin 로그인 세션도 모두 지운다(UI 에 들어가 있으면 끊긴다) · 그 뒤 관리 길은 port-forward UI(옛 bootstrap 비밀번호 — 블록 RV)뿐이고 곧바로 LX7 에서 akadmin 비밀번호를 바꾼다 — 비밀번호 관리자의 생성기 · 저장 · 동기화를 준비한 뒤에만 revoke 를 친다(아니면 다른 말 — 쓰기 0) · Vault 정리(LX9)는 LX8 psql 이 t · 0 · 0 일 때만'
    if (-not (& $stopWord '되돌릴 수 없다: akadmin 세션 · bootstrap 토큰을 지운다(LX6)' 'revoke')) { Write-Host 'STOP 정지점에서 중단 — 세션 · 토큰 삭제 0'; $end = 'x1 revoke STOP aborted(revoke)'; return }
    # ---------- 9) 2a — akadmin 세션 정리(수만 · 재시도 0 · 실패면 토큰 삭제 0) ----------
    $stage = 'sessions'
    $sq = '/api/v3/core/authenticated_sessions/?user__username=akadmin&page_size=100'
    $r = & $apiGet $sq
    if (& $eq $r.what 'token-unrecognized') { Write-Host $tokMsg; $end = 'x1 revoke STOP token-unrecognized'; return }
    if (& $eq $r.what 'port-forward-not-running') { Write-Host $pfMsg; $end = 'x1 revoke WAIT port-forward-not-running'; return }
    if (-not (& $eq $r.kind 'PASS')) { Write-Host "$($r.kind) 세션 목록 $($r.what) — 토큰 삭제 0(본문 미출력)"; $end = "x1 revoke $($r.kind) $($r.what)"; return }
    $n = & $num (& $prop (& $prop $r.json 'pagination') 'count')
    $r = $null
    if ($n -lt 0) { Write-Host 'FAIL 세션 목록의 pagination.count 를 읽지 못했다 — 토큰 삭제 0'; $end = 'x1 revoke FAIL sessions-count(unparsed)'; return }
    Write-Host "INFO sessions akadmin=$n(수만 — uuid · IP · UA · geo · asn 값 출력 0)"
    if ($n -ge 1) {
      $b = & $httpX 'DELETE' "/api/v3/core/authenticated_sessions/bulk_delete/?user_pks=$pk" $false
      if ($b.rc -ne 0) { Write-Host "FAIL 세션 일괄 삭제 요청 실패(curl exit=$($b.rc)) — 다시 보내지 않는다 · 토큰 삭제 0 · 다시 돌려도 된다"; $end = "x1 revoke FAIL sessions-delete(curl-exit=$($b.rc))"; return }
      if ((& $eq $b.code '403') -and (& $eq ([string](& $det $b)) 'token')) { Write-Host $tokMsg; $end = 'x1 revoke STOP token-unrecognized'; return }
      if (-not (& $eq $b.code '200')) { Write-Host "FAIL 세션 일괄 삭제 기대 200 실제 $($b.code)(본문 미출력) — 토큰 삭제 0 · 다시 돌려도 된다"; $end = "x1 revoke FAIL sessions-delete($($b.code))"; return }
      $dn = & $num (& $prop $b.json 'deleted')
      $b = $null
      Write-Host "INFO sessions bulk_delete deleted=$(if ($dn -ge 0) { $dn } else { 'unknown' })(정보)"
      $r = & $apiGet $sq
      if (& $eq $r.what 'token-unrecognized') { Write-Host $tokMsg; $end = 'x1 revoke STOP token-unrecognized'; return }
      if (& $eq $r.what 'port-forward-not-running') { Write-Host $pfMsg; $end = 'x1 revoke WAIT port-forward-not-running'; return }
      if (-not (& $eq $r.kind 'PASS')) { Write-Host "$($r.kind) 세션 목록(다시 봄) $($r.what) — 토큰 삭제 0(본문 미출력)"; $end = "x1 revoke $($r.kind) $($r.what)"; return }
      $m = & $num (& $prop (& $prop $r.json 'pagination') 'count')
      $r = $null
      if ($m -lt 0) { Write-Host 'FAIL 세션 목록(다시 봄)의 pagination.count 를 읽지 못했다 — 토큰 삭제 0'; $end = 'x1 revoke FAIL sessions-count(unparsed)'; return }
      if ($m -ne 0) { Write-Host "FAIL 일괄 삭제 뒤에도 akadmin 세션이 $m 개 남았다 — 토큰 삭제 0 · 다시 돌려도 된다(수만)"; $end = "x1 revoke FAIL sessions-remain($m)"; return }
      Write-Host 'OK   akadmin 세션 0(다시 본 수)' }
    # ---------- 10) 3 — bootstrap 토큰 자기 삭제(DELETE 1회 · 재시도 0) ----------
    $stage = 'delete'
    $d3 = & $httpX 'DELETE' '/api/v3/core/tokens/authentik-bootstrap-token/' $false
    $lost = $false
    if ($d3.rc -ne 0) {
      if (@(52, 56, 28) -contains $d3.rc) { $lost = $true; Write-Host "INFO 토큰 DELETE 응답 유실(curl exit=$($d3.rc)) — 다시 보내지 않고 같은 토큰의 version GET 으로 판정한다" }
      elseif ($d3.rc -eq 7) { Write-Host 'WAIT port-forward 에 닿지 않아 토큰 DELETE 를 보내지 못했다(curl exit 7) — 세션은 이미 지웠다 · 창 C 를 확인하고 다시 돌린다(목록 판정부터 다시)'; $end = 'x1 revoke WAIT port-forward-not-running'; return }
      else { Write-Host "FAIL 토큰 DELETE 요청 실패(curl exit=$($d3.rc)) — 다시 보내지 않는다 · 다시 돌리면 version 관문이 지워졌는지 가른다(403 이면 이미 지워짐 — 끝 줄을 컨트롤러에게)"; $end = "x1 revoke FAIL delete(curl-exit=$($d3.rc))"; return } }
    elseif (& $eq $d3.code '404') { Write-Host 'STOP 토큰 DELETE 404 — 지금 든 토큰은 인증됐는데 authentik-bootstrap-token 이름이 없다(든 토큰이 다른 토큰 — 사람 판단)'; $end = 'x1 revoke STOP token-absent'; return }
    elseif ((& $eq $d3.code '401') -or (& $eq $d3.code '403')) { Write-Host $tokMsg; $end = 'x1 revoke STOP token-unrecognized'; return }
    elseif (-not (& $eq $d3.code '204')) { Write-Host "FAIL 토큰 DELETE 기대 204 실제 $($d3.code)(본문 미출력) — 다시 보내지 않는다"; $end = "x1 revoke FAIL delete($($d3.code))"; return }
    $d3 = $null
    # ---------- 11) 4 — 거부 확인(같은 토큰 version GET = 403 · detail 대조 token) · revoked-at(그 403 의 Date) ----------
    $stage = 'recheck'
    $c4 = & $httpX 'GET' '/api/v3/admin/version/' $true
    if ($c4.rc -ne 0) { Write-Host "FAIL 거부 확인 GET 실패(curl exit=$($c4.rc)) — 토큰이 지워졌는지 모른다 · 다시 돌리면 version 관문이 가른다"; $end = "x1 revoke FAIL recheck(curl-exit=$($c4.rc))"; return }
    if (& $eq $c4.code '200') {
      if ($lost) { Write-Host 'FAIL 토큰 DELETE 응답 유실 뒤 같은 토큰이 아직 통한다(200) — DELETE 가 닿지 않았다 · 다시 돌려도 된다'; $end = 'x1 revoke FAIL delete-not-done'; return }
      Write-Host 'STOP 토큰 DELETE 가 204 였는데 같은 토큰이 아직 통한다(200) — 사람 판단(G2 금지)'; $end = 'x1 revoke STOP held-token-still-valid'; return }
    if (-not ((& $eq $c4.code '403') -and (& $eq ([string](& $det $c4)) 'token'))) { Write-Host "FAIL 거부 확인 기대 403(detail 대조 — 본문 미출력) 실제 $($c4.code)"; $end = "x1 revoke FAIL recheck($($c4.code))"; return }
    $ra = ''
    $dv = ([string]$c4.date).Trim()
    $c4 = $null
    if ($dv.Length -gt 0) { try { $ra = [DateTimeOffset]::ParseExact($dv, 'r', [Globalization.CultureInfo]::InvariantCulture).UtcDateTime.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [Globalization.CultureInfo]::InvariantCulture) } catch { $ra = '' } }
    $dv = $null
    if ($ra.Length -eq 0) {
      $ra = ([DateTimeOffset]::new([datetime](Get-Date))).UtcDateTime.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [Globalization.CultureInfo]::InvariantCulture) + ' (client-clock)'
      Write-Host 'INFO 403 응답의 Date 헤더가 없거나 IMF-fixdate 가 아니다(받은 글자 미출력) — revoked-at 은 이 PC 시계(UTC) · LX8 에서 PC 시계 어긋남도 본다' }
    Write-Host 'OK   bootstrap 토큰 삭제 확인 — 같은 토큰 version GET = 403(detail 대조 일치 · 본문 미출력)'
    $revInfo = "INFO revoked-at=$ra"
    $end = "x1 revoke PASS identifier=authentik-bootstrap-token sessions-deleted=$n after=403(Token invalid/expired) others=$($tj.oth)"
    if ($lost) { $end += ' (response-lost — recheck)' } }
  finally {
    if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }
    if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }
    if ($tmpOwned) { Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue }
    Remove-Variable bt, tok, tl, pol, st, so, o, r, h, v, u, tj, b, d3, c4, dv, pk, pre, bad, ver, verLine -ErrorAction SilentlyContinue
    try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (Test-Path "$HOME/.vault-token") { Write-Warning '~/.vault-token 이 생겼다 — 즉시 지우고 원인 확인' }
    Write-Host '창 종료 체크리스트(런북 bootstrap.md §3 T080 · 창 D): 창 C(Authentik port-forward)는 LX7(port-forward UI 비밀번호 교체)까지 둔다 · 창 C'' 는 종료(Ctrl+C) · 이 창을 닫는다 · INFO revoked-at(또는 INFO now) 줄과 끝 줄을 컨트롤러에게 붙인다(LX8 psql 의 <revoked-at>)'
    if (-not $end) { $end = "x1 $md STOP error($stage)" }
    if ($revInfo.Length -gt 0 -and $end.StartsWith('x1 revoke PASS ', [StringComparison]::Ordinal)) { Write-Host $revInfo }
    if ($nowInfo.Length -gt 0) { Write-Host $nowInfo }
    Write-Host $end
  }
}
