& {
  # ===== T080 블록 X2 — kv platform/authentik 의 bootstrap 두 키 정리(LX9 — secret_key 만 같은 값으로 새 판 · 옛 판 destroy) · 창 D · 운영자 · Vault 쓰기 =====
  # 설계: specs/003-platform-foundation/design/t080-design.md D7-1 · D7-7b(이 블록) · D9 LX9 · C-29 · §5-2 5 · r5(Q4′) · r5 고침(〔VB5-5〕 · 〔VB5-7〕 · 〔VA5-7〕) · r5c(UJ-1) · r5d(C5c-4).
  # 전제(운영자가 확인한 뒤): LX6 x1 revoke PASS · LX7 운영자 기록 · LX8 psql changed_after_revoke = t · akadmin_sessions = 0 · bootstrap_tokens = 0(고침 2 — BJ-16) · 바로 앞 블록 R 기본
  #   r1=present(keys=bootstrap_password,bootstrap_token,secret_key, version=<n>) — ES authentik-bootstrap 은 이미 없다(「property 없음」으로 멈출 ES 0).
  # 창: 창 C = 관리자 kubeconfig 로 kubectl -n identity port-forward --address 127.0.0.1 svc/authentik-server <port>:9000(토큰 거부 확인) · 창 C' = kubectl -n vault port-forward svc/vault 18200:8200 ·
  #   창 D = $env:JT_AK_PF_PORT='<port>'; pwsh -NoProfile -File '<이 파일의 절대 경로>'(블록 W 와 같은 Vault 규약)
  # 앞부분(블록 R · W 함수의 바이트 사본 — $eq · $has · $prop · $parseJson · $clean · $firstErr · $tilde · $readSecret · $state · $sameSet · $oldVers(R) · $sha · $stopWord(W) ·
  #   토큰 거부 확인의 $http · $det(블록 S0) · $clipCheck(클립보드 점검 블록 공통) — 하네스가 AST 로 뽑은 글자의 sha256 을 대조한다): 모듈 로깅 가드 → env 인자 → curl 환경 가드 ·
  #   curl.exe 첫 해석 = Application · 7.55 이상 → 클립보드 점검 → Vault → 정지점 ① root 토큰 → kv metadata get → 지금 판 n · 살아 있음 → kv get -format=json(한 번 — 값은 메모리에만) → 키 셋:
  #   · 정확히 {bootstrap_password, bootstrap_token, secret_key} → 토큰 거부 확인: 그 JSON 의 bootstrap_token 으로 GET http://127.0.0.1:<port>/api/v3/admin/version/ 1회(헤더 stdin · 본문 출력 0 ·
  #     그 요청 동안 VAULT_TOKEN 을 env 에서 뺀다 — curl 자식 env 에 root 토큰 0) → 403 + detail 대조 token($det — Ordinal)이어야 다음 · 200 → STOP revoke-first(LX6 먼저 —
  #     X2 가 먼저 돌면 Vault 의 토큰 값이 사라져 블록 X 로 그 토큰을 지울 수 없다 · 쓰기 0) · curl 7 → WAIT port-forward-not-running · 그 밖 → FAIL revoke-check(<code>) →
  #     bootstrap 두 값은 버린다(해시 0) · secret_key 는 값과 그 SHA-256 h0 를 메모리에(값은 put stdin 에만) → 쓰기로
  #   · 정확히 {secret_key} · 판 2 이상 · 옛 판 모두 destroyed → x2=SKIP purged(쓰기 0 — 다시 돌려도 된다)
  #   · 정확히 {secret_key} · 판 2 이상 · destroyed 가 아닌 옛 판이 있다 → resume(앞 실행이 destroy 전에 끊겼다): 옛 판마다 kv get -version=<k> 로 secret_key 의 SHA-256 만 재서(다른 키
  #     값은 읽자마자 버림) 지금 판 h0 와 같아야 destroy 단계로 — 다르거나 secret_key 가 없거나 읽지 못하면(soft delete 만 된 판) STOP secret-key-diverged(version=<k>)(destroy 0)
  #   · 그 밖 → STOP present-unexpected
  # 쓰기(정지점 purge 뒤 · 재시도 0 — 안내 「LX8 psql 이 t · 0 · 0 인 것을 본 뒤에만 purge」 · 블록은 DB 를 보지 않는다 — 이 차례는 운영자 확인이다):
  #   보낼 JSON 의 secret_key 글자의 SHA-256 = h0(자기 대조 · 아니면 FAIL self-check · 쓰기 0) → vault kv put -cas=<n> kv/platform/authentik -(JSON stdin {secret_key} · argv 에 값 0 —
  #   kv put 은 새 판을 만들고 그 판의 데이터를 준 것으로 바꾼다 · kv patch 의 null · kv metadata delete 는 쓰지 않는다) → 응답 유실(put 비 0) → metadata 재판정: 지금 판 n = 쓰지 않음
  #   (FAIL put-rejected(not-written)) / n+1 · 키 · 해시 일치 = 기록됨(response-lost — readback) / 그 밖 = STOP unconfirmed
  # 되읽기: kv get → 판 n+1 · 키 셋 {secret_key} · 해시 h0 — 판 다름 = STOP unconfirmed(다른 기록자) · 키 셋 다름 = FAIL readback(keys) · 해시 다름 = 정지점 rollback(안내: ESO 가 5분
  #   안에 읽으면 Reloader 재기동 · 세션 무효 · embedded outpost 자격 바뀜) → vault kv rollback -version=<n>(판 n 의 데이터가 새 판 n+2 · bootstrap 두 키도 돌아온다 — K8s 소비자 0) →
  #   되읽기 n+2 · 해시 h0 → STOP secret-key-changed(rolled-back=v<n+2>) / 다른 말 → STOP secret-key-changed(not-rolled-back) / rollback 실패 · 어긋남 → STOP secret-key-changed(rollback-failed)
  # 지우기(정지점 destroy 뒤 — 「옛 판 데이터를 영구히 지운다 · 되살릴 수 없다」): 직전 metadata 재판정(지금 판 = 이 실행이 쓴 판(resume 이면 그 판) · 살아 있음 · 지울 목록 = 앞에서 계산한
  #   목록 — 아니면 STOP changed-before-destroy · destroy 0) → vault kv destroy -versions=<목록> → metadata 되읽기(옛 판 1–<지금-1> destroyed · 지금 판 살아 있음 — 아니면 FAIL readback(destroy))
  # 끝 줄: PASS 바로 앞 줄 INFO put-at=<지금 판 metadata created_time>(LX11 블록 V x purged 의 JT_V1_SINCE) →
  #   x2=PASS kv/platform/authentik v<n+1> keys=secret_key readback=match destroyed=1-<n>[ (response-lost — readback)] | x2=SKIP purged | x2=STOP <분류> | x2=FAIL <분류> | x2=WAIT <분류>
  # 다음: 블록 R JT_R1_EXPECT=purged(LX10) → 컨트롤러 V x purged(LX11 — JT_V1_SINCE = 위 put-at · put-at ≥ 6분 뒤). Vault Raft 스냅샷에는 옛 판이 남는다(복원 주의 — 설계 §5-2 7).
  # 원칙: 블록 R 머리 주석과 같다(값 · 해시 · 토큰은 화면 · argv · 파일 · 클립보드 · 전사에 0 · fail-closed · 응답 문자열 제어 문자 → ? · 자격 헤더는 stdin 으로만 · 127.0.0.1 만).
  # 모의 하네스: pwsh -NoProfile -File <저장소>/specs/003-platform-foundation/design/t080-blocks/harness.ps1 -Only 'X2-*,CB-X2-*,ST-*-X2'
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
  $putInfo = ''
  $stage = 'start'
  $tokenOwned = $false
  $addrOwned = $false
  $tmpOwned = $false
  $tmp = ''
  $bt = $null
  $sk = $null
  $errTop = $null
  if ($Error.Count -gt 0) { $errTop = $Error[0] }
  try {
    # ---------- 헬퍼(블록 R · W 의 바이트 사본 — 값을 출력하지 않는다 · 돌려주는 것은 판정 · 불리언 · 해시뿐이고 해시도 출력하지 않는다) ----------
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
    # 경로 상태(블록 R · W 의 바이트 사본 — 값을 읽지 않는다): absent | live | dead | error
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
    # 옛 판 판정(블록 R 의 바이트 사본 — metadata 만): 지금 판 $cv 보다 작은 판 1 … $cv-1 이 모두 destroyed: true 인지 — bad = destroyed 가 아닌 가장 작은 판 · 0 = 모두 · -1 = 조회 실패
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
    # ---------- 토큰 거부 확인 HTTP(블록 S0 의 바이트 사본 — $http · $det · 그 헬퍼 $prop — 하네스가 대조한다) ----------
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
    # ---------- X2 전용 ----------
    # kv 한 판 읽기(-format=json — 키 이름 · 판 번호 · secret_key 값 · 원하면 bootstrap_token 값만 남긴다 · bootstrap_password 는 읽자마자 버린다 — 해시 0):
    #   $ver = 0 이면 지금 판 · 1 이상이면 그 판(-version — resume 의 옛 판 해시 대조) · 돌려주는 것 = names · ver · sk · tk(문자열이 아니면 $null) · why
    $readKv = { param($path, $ver, $wantTok)
      if ($ver -gt 0) { $o = @(vault kv get "-format=json" "-version=$ver" $path 2>$null) } else { $o = @(vault kv get "-format=json" $path 2>$null) }
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      if ($rc -ne 0 -or $o.Count -eq 0) { $o = $null; return [pscustomobject]@{ names = $null; ver = -1; sk = $null; tk = $null; why = "kv get exit=$rc" } }
      $jr = & $parseJson $o
      $o = $null
      $dd = & $prop (& $prop $jr 'data') 'data'
      $vn = & $prop (& $prop (& $prop $jr 'data') 'metadata') 'version'
      $jr = $null
      if ($null -eq $dd -or $dd -isnot [System.Management.Automation.PSCustomObject]) { $dd = $null; return [pscustomobject]@{ names = $null; ver = -1; sk = $null; tk = $null; why = 'data.data 가 없거나 객체가 아니다' } }
      $nm = @($dd.PSObject.Properties | ForEach-Object { $_.Name })
      $s1 = & $prop $dd 'secret_key'
      $t1 = $null
      if ($wantTok) { $t1 = & $prop $dd 'bootstrap_token' }
      $dd = $null
      $vno = -1
      if ($vn -is [long] -or $vn -is [int]) { $vno = [int]$vn }
      if ($s1 -isnot [string]) { $s1 = $null }
      if ($t1 -isnot [string]) { $t1 = $null }
      [pscustomobject]@{ names = $nm; ver = $vno; sk = $s1; tk = $t1; why = '' } }
    # metadata 한 번(값 0): 지금 판 · 살아 있음 · 지금 판보다 작은 판 가운데 destroyed 가 true 가 아닌 판 목록(항목 없음 포함 — fail-closed) · 지금 판 created_time
    $metaInfo = { param($path)
      $o = @(vault kv metadata get "-format=json" $path 2>&1)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      $outs = @($o | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
      $o = $null
      $no = [pscustomobject]@{ ok = $false; cv = -1; live = $false; undes = @(); ct = '' }
      if ($rc -ne 0) { return $no }
      $d = & $prop (& $parseJson $outs) 'data'
      $cvs = [string](& $prop $d 'current_version')
      if ($null -eq $d -or $cvs -cnotmatch '\A[0-9]{1,9}\z') { return $no }
      $cv = [int]$cvs
      $vs = & $prop $d 'versions'
      $cur = & $prop $vs ([string]$cv)
      $des = & $prop $cur 'destroyed'
      $live = ($null -ne $cur) -and ($des -is [bool]) -and -not $des -and [string]::IsNullOrEmpty([string](& $prop $cur 'deletion_time'))
      $un = [System.Collections.ArrayList]::new()
      for ($k = 1; $k -lt $cv; $k++) { $d0 = & $prop (& $prop $vs ([string]$k)) 'destroyed'; if (-not (($d0 -is [bool]) -and $d0)) { [void]$un.Add($k) } }
      [pscustomobject]@{ ok = $true; cv = $cv; live = $live; undes = @($un); ct = [string](& $prop $cur 'created_time') } }
    $cgMsg = '지우기 직전 metadata 가 앞에서 본 것과 다르다(지금 판 · 살아 있음 · 지울 목록 — 정지점을 기다리는 사이 누가 썼거나 지웠다) · destroy 0 — 블록 R 로 보고 사람 판단'
    # ---------- 0) 창 전제 — 모듈 로깅 4키 가드 + 실효 확인이 첫 단계 ----------
    $stage = 'module-logging'
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다(아무것도 묻지 않았다)'
      $end = 'x2=STOP pwsh-version'; return }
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
      $end = 'x2=STOP module-logging'; return }
    # ---------- 1) env 인자(클립보드 점검 · root 토큰 정지점 앞) ----------
    $stage = 'args'
    $port = [string]$env:JT_AK_PF_PORT
    if ($port -cnotmatch '\A[1-9][0-9]{3,4}\z' -or [int]$port -gt 65535) { Write-Host 'FAIL JT_AK_PF_PORT 가 1000–65535 의 포트 번호가 아니다 — 창 C(Authentik) port-forward 의 로컬 포트를 넣는다(토큰 거부 확인 · 아무것도 묻지 않았다)'; $end = 'x2=FAIL arg(JT_AK_PF_PORT)'; return }
    # ---------- 2) curl 환경 가드 · 실행 파일(값이 오가기 전 — 토큰 거부 확인 GET) ----------
    $stage = 'curl'
    $netBad = @(Get-ChildItem Env: | Where-Object { $_.Name.EndsWith('_PROXY', [StringComparison]::OrdinalIgnoreCase) -or @('SSLKEYLOGFILE', 'CURL_CA_BUNDLE', 'SSL_CERT_FILE', 'SSL_CERT_DIR') -contains $_.Name } | ForEach-Object { $_.Name })
    if ($netBad.Count -gt 0) { Write-Host "STOP 이 창에 curl 동작을 바꾸는 환경 변수가 있다: $($netBad -join ', ') — 값은 내지 않는다. 그 변수를 지운 새 창에서 다시(아무것도 묻지 않았다)"; $end = 'x2=STOP curl-env'; return }
    $ccs = @(Get-Command curl.exe -ErrorAction SilentlyContinue)
    if ($ccs.Count -eq 0) { Write-Host 'STOP curl.exe 를 찾을 수 없다(PATH)'; $end = 'x2=STOP curl-missing'; return }
    if (-not (& $eq ([string]$ccs[0].CommandType) 'Application')) { Write-Host "STOP curl.exe 의 첫 해석이 실행 파일이 아니다($([string]$ccs[0].CommandType)) — 별칭 · 함수가 가린다. 새 창에서 다시(아무것도 묻지 않았다)"; $end = 'x2=STOP curl-not-application'; return }
    $cv = @(curl.exe -q --version 2>$null)
    $global:LASTEXITCODE = 0
    $cm = $null
    if ($cv.Count -gt 0) { $cm = [regex]::Match([string]$cv[0], '\Acurl ([0-9]+)\.([0-9]+)') }
    if ($null -eq $cm -or -not $cm.Success -or [int]$cm.Groups[1].Value -lt 7 -or ([int]$cm.Groups[1].Value -eq 7 -and [int]$cm.Groups[2].Value -lt 55)) { Write-Host 'STOP curl 7.55 이상이 필요하다(-H @- 헤더 stdin) — 아무것도 보내지 않았다'; $end = 'x2=STOP curl-version'; return }
    Write-Host "INFO curl $($cm.Groups[1].Value).$($cm.Groups[2].Value) · $([string]$ccs[0].CommandType) $(& $tilde $ccs[0].Source) — 127.0.0.1:$port version GET 1회(토큰 거부 확인)뿐 · 자격은 stdin 헤더로만"
    # ---------- 3) 클립보드 점검(root 토큰 정지점 · Vault 호출보다 먼저) ----------
    $stage = 'clipboard'
    $cs = [string](& $clipCheck)
    if ($cs.Length -gt 0) { $end = "x2=STOP $cs"; return }
    # ---------- 4) Vault 전제 · 도달(토큰 없이) ----------
    $stage = 'vault'
    if (Test-Path "$HOME/.vault-token") { Write-Host 'STOP ~/.vault-token 이 있다 — vault login 흔적. 원인을 확인하고 지운 뒤 다시(아무것도 묻지 않았다)'; $end = 'x2=STOP vault-token-file'; return }
    $pre = @(Get-ChildItem Env: | Where-Object { $_.Name.StartsWith('VAULT_', [StringComparison]::OrdinalIgnoreCase) })
    $bad = @($pre | Where-Object { -not ([string]::Equals($_.Name, 'VAULT_ADDR', [StringComparison]::OrdinalIgnoreCase) -and (& $eq $_.Value $vaultAddr)) } | ForEach-Object { $_.Name })
    $pre = $null
    if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_* 환경 변수가 이미 있다: $($bad -join ', ') — 블록은 건드리지 않았다. 확인 뒤 새 창에서 다시(VAULT_ADDR=$vaultAddr 만 허용 · 아무것도 묻지 않았다)"; $end = 'x2=STOP vault-env'; return }
    $vcs = @(Get-Command vault -ErrorAction SilentlyContinue)
    if ($vcs.Count -eq 0) { Write-Host 'STOP vault CLI 를 찾을 수 없다(PATH) — 설치 · PATH 확인(아무것도 묻지 않았다)'; $end = 'x2=STOP vault-cli-missing'; return }
    $ver = @(vault version 2>$null)
    $global:LASTEXITCODE = 0
    $verLine = '(버전 출력 없음)'
    if ($ver.Count -gt 0) { $verLine = & $clean ([string]$ver[0]).Trim() }
    Write-Host "INFO vault CLI: $verLine · $([string]$vcs[0].CommandType) $(& $tilde $vcs[0].Source) — 쓰기 = kv put -cas=<n>(secret_key 하나) · kv destroy -versions= · (해시 어긋남 때만) kv rollback · kv patch · metadata delete 0"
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
    if ($ini -isnot [bool] -or $sea -isnot [bool]) { Write-Host "WAIT Vault 에 닿지 않았거나 status 응답을 해석하지 못했다(exit=$rc) — 창 C port-forward 를 확인하고 다시 돌린다(root 토큰은 아직 묻지 않았다)"; $end = 'x2=WAIT vault-unreachable'; return }
    if (-not $ini) { Write-Host 'STOP Vault 미초기화 — vault-unseal.md 확인(root 토큰은 아직 묻지 않았다)'; $end = 'x2=STOP vault-uninitialized'; return }
    if ($sea) { Write-Host 'STOP Vault sealed — vault-unseal.md §1 · §2 확인(root 토큰은 아직 묻지 않았다)'; $end = 'x2=STOP vault-sealed'; return }
    if ($rc -ne 0) { Write-Host "STOP vault status 가 unsealed 인데 exit=$rc — 판단 불가(root 토큰은 아직 묻지 않았다)"; $end = 'x2=STOP vault-status'; return }
    Write-Host "OK   Vault 도달 · 초기화됨 · unsealed(server $(& $clean (& $prop $st 'version')))"
    # ---------- 5) root 토큰(정지점 ① — 보안 입력) ----------
    $stage = 'root-token'
    $tok = ([string](& $readSecret 'root 토큰(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)')).Trim()
    if ($tok.Length -eq 0) { $tok = $null; Write-Host 'STOP 빈 입력 — 중단(아무것도 쓰지 않았다)'; $end = 'x2=STOP input-empty(root-token)'; return }
    if ($tok -cnotmatch '\Ahvs\.[\x21-\x7E]+\z') { $tok = $null; Write-Host 'STOP 입력이 Vault 토큰 꼴(hvs. 로 시작하는 공백 없는 ASCII)이 아니다 — 다른 항목을 붙여 넣었다. Vault 로 보내지 않았다 · 아무것도 쓰지 않았다'; $end = 'x2=STOP token-form'; return }
    $tokenOwned = $true
    $env:VAULT_TOKEN = $tok
    $tok = $null
    $tl = @(vault token lookup "-format=json" 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $pol = @()
    if ($rc -eq 0) { $pol = @(& $prop (& $prop (& $parseJson $tl) 'data') 'policies') }
    $tl = $null
    if ($rc -ne 0) { Write-Host "STOP root 토큰 확인 실패(token lookup exit=$rc) — 비밀번호 관리자 항목 · 창 C 확인. 아무것도 쓰지 않았다"; $end = 'x2=STOP token-lookup'; return }
    if (-not (& $has $pol 'root')) { Write-Host 'STOP 토큰 정책에 root 가 없다 — 이 블록은 root 토큰 전용이다. 아무것도 쓰지 않았다'; $end = 'x2=STOP token-not-root'; return }
    Write-Host 'OK   토큰 정책에 root 포함 — 판정(읽기)을 시작한다'
    # ---------- 6) 판정(블록 R · W 와 같은 상태 판정 → 한 번 읽기 → 키 셋) ----------
    $stage = 'judge'
    $s = & $state $kvPath
    if (& $eq $s.kind 'error') { Write-Host "STOP $kvPath — $($s.why) · 쓰기 0(사람 판정 · 재시도하지 않는다)"; $end = 'x2=STOP read-error(metadata)'; return }
    if (& $eq $s.kind 'absent') { Write-Host "STOP $kvPath — 경로가 없다(정리 뒤에도 secret_key 는 남아야 한다 — 블록 W 로 다시 시드하지 않는다 · 세션 서명 · embedded outpost 자격 · 사람 판정)"; $end = 'x2=STOP absent-unexpected'; return }
    if (& $eq $s.kind 'dead') { Write-Host "STOP $kvPath — $($s.why) · 쓰기 0(사람 판정)"; $end = "x2=STOP dead(version=$($s.cv))"; return }
    $n = [int]$s.cv
    $ra = & $readKv $kvPath 0 $true
    if ($null -eq $ra.names -or $ra.ver -ne $n) { $ra = $null; Write-Host "STOP $kvPath — live v$n 인데 키를 읽지 못했거나 그 사이 판이 바뀌었다(값 미출력) · 쓰기 0"; $end = 'x2=STOP read-error(kv-get)'; return }
    $k3 = & $sameSet $ra.names @('bootstrap_password', 'bootstrap_token', 'secret_key')
    $k1 = & $sameSet $ra.names @('secret_key')
    $sk = $ra.sk
    $bt = $ra.tk
    $ra = $null
    if ($null -eq $sk -or -not ($k3.ok -or ($k1.ok -and $n -ge 2))) { $sk = $null; $bt = $null; Write-Host "STOP $kvPath — live v$n 의 키 셋이 {bootstrap_password, bootstrap_token, secret_key}(정리 전) · {secret_key}(정리 뒤 · 판 2 이상) 가 아니다(모자람: $(if ($k3.miss.Count) { $k3.miss -join ' · ' } else { '없음' }) · 여분 $($k3.extra)개 — 여분 이름 · 값 미출력 · 사람 판정)"; $end = 'x2=STOP present-unexpected'; return }
    $h0 = & $sha $sk
    $lost = $false
    $resume = $false
    $cur = $n
    if ($k3.ok) {
      # ---------- 7) 토큰 거부 확인(LX6 먼저 — S0 함수 사본 $http · $det · version GET 1회) ----------
      $stage = 'revoke-check'
      if ($null -eq $bt -or $bt -cnotmatch '\A[A-Za-z0-9_-]{64}\z') { $bt = $null; $sk = $null; Write-Host 'FAIL bootstrap_token 꼴이 64자 base64url 이 아니다(블록 W 가 만든 꼴이 아니다) — 보내지 않았다 · 쓰기 0(값 미출력)'; $end = 'x2=FAIL bootstrap-token-form'; return }
      $tmp = [string](New-TemporaryFile).FullName
      $tmpOwned = $true
      $base = "http://127.0.0.1:$port"
      # 이 요청 동안 VAULT_TOKEN 을 env 에서 뺀다(curl 자식 프로세스 env 에 root 토큰 0) — 요청 뒤 되돌린다(이어지는 kv 쓰기)
      $rt = [string]$env:VAULT_TOKEN
      Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue
      $g = & $http 'GET' '/api/v3/admin/version/' $true $null
      $env:VAULT_TOKEN = $rt
      $rt = $null
      $bt = $null
      if ($g.rc -eq 7) { $sk = $null; Write-Host 'WAIT port-forward 에 닿지 않는다(curl exit 7) — 창 C(Authentik) port-forward 를 확인하고 다시 돌린다(쓰기 0)'; $end = 'x2=WAIT port-forward-not-running'; return }
      if ($g.rc -ne 0) { $sk = $null; Write-Host "FAIL 토큰 거부 확인 GET 실패(curl exit=$($g.rc)) — 쓰기 0"; $end = "x2=FAIL revoke-check(curl-exit=$($g.rc))"; return }
      if (& $eq $g.code '200') { $sk = $null; Write-Host 'STOP revoke-first — Vault 의 bootstrap_token 이 Authentik 에서 아직 통한다(version GET 200) · 쓰기 0 — 블록 X revoke(LX6)를 먼저 돌린다: X2 가 먼저 돌면 Vault 의 토큰 값이 사라져 블록 X 로 그 토큰을 지울 수 없다'; $end = 'x2=STOP revoke-first'; return }
      if (-not ((& $eq $g.code '403') -and (& $eq ([string](& $det $g)) 'token'))) { $sk = $null; Write-Host "FAIL 토큰 거부 확인 기대 403(detail 대조 — 본문 미출력) 실제 $($g.code) · 쓰기 0"; $end = "x2=FAIL revoke-check($($g.code))"; return }
      $g = $null
      Write-Host 'OK   Vault 의 bootstrap_token 은 Authentik 에서 이미 거부된다(version GET 403 · detail 대조 일치 — LX6 뒤) · bootstrap 두 값은 버렸다(해시 0)'
      # ---------- 8) 정지점 purge → 자기 대조 → put -cas=<n>(secret_key 하나 · 같은 값) ----------
      $stage = 'purge'
      Write-Host "PLAN $kvPath v$n(세 키) → v$($n + 1) = secret_key 하나(같은 값 · -cas=$n · JSON stdin · argv 에 값 0) → 되읽기(판 · 키 · 해시) → 정지점 destroy → 옛 판 데이터 영구 삭제(kv destroy) · kv patch · metadata delete 0"
      Write-Host '안내: 블록은 DB 를 보지 않는다 — 이 차례는 운영자 확인이다: LX8 psql 이 t · 0 · 0(changed_after_revoke · akadmin_sessions · bootstrap_tokens)인 것을 본 뒤에만 purge 를 친다(아니면 다른 말 — 쓰기 0) · f 면 LX7 부터 · 세션 > 0 이면 로그아웃 · 세션 삭제 뒤 LX8 다시 · bootstrap_tokens ≥ 1 이면 멈추고 사용자'
      if (-not (& $stopWord "쓰기 확인(LX9): LX8 psql 이 t · 0 · 0 인 것을 본 뒤에만 — $kvPath 에 secret_key 만 같은 값으로 새 판(-cas=$n)" 'purge')) { $sk = $null; Write-Host 'STOP 정지점에서 중단 — kv 쓰기 0'; $end = 'x2=STOP aborted(purge)'; return }
      $stage = 'put'
      $json = [ordered]@{ secret_key = $sk } | ConvertTo-Json -Compress
      $sk = $null
      $skSend = & $prop (& $parseJson @($json)) 'secret_key'
      if (-not (& $eq (& $sha $skSend) $h0)) { $skSend = $null; $json = $null; Write-Host 'FAIL 보낼 JSON 의 secret_key 해시가 읽은 값과 다르다(자기 대조 — 값 · 해시 미출력) · 쓰기 0'; $end = 'x2=FAIL self-check'; return }
      $skSend = $null
      $null = $json | vault kv put "-cas=$n" $kvPath - 2>$null
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      $json = $null
      if ($rc -ne 0) {
        $m = & $state $kvPath
        if ((& $eq $m.kind 'live') -and $m.cv -eq $n) { Write-Host "FAIL put 이 거부됐다(exit=$rc) · 재판정 지금 판 v$n 그대로 = 쓰지 않았다 — 원인(권한 · 연결 · CAS)을 확인한 뒤 다시 돌려도 된다"; $end = 'x2=FAIL put-rejected(not-written)'; return }
        if (-not ((& $eq $m.kind 'live') -and $m.cv -eq $n + 1)) { Write-Host "STOP put exit=$rc · 재판정 $($m.kind)(current_version=$($m.cv)) — 결과 미확인(지우지 말고 블록 R 로 본다 · 사람 판정)"; $end = 'x2=STOP unconfirmed'; return }
        $lost = $true
        Write-Host "INFO put exit=$rc · 재판정 v$($n + 1) — 되읽기로 이 실행의 값인지 가른다" }
      # ---------- 9) 되읽기(판 n+1 · 키 {secret_key} · 해시 h0) — 해시 다르면 정지점 rollback ----------
      $stage = 'readback'
      $rb = & $readKv $kvPath 0 $false
      $kb = $null
      if ($null -ne $rb.names) { $kb = & $sameSet $rb.names @('secret_key') }
      $skBack = $rb.sk
      $rbv = $rb.ver
      $rb = $null
      $hm = (& $eq (& $sha $skBack) $h0)
      $skBack = $null
      if ($null -eq $kb) { Write-Host '되읽기 실패 — 기록 여부 미확인(지우지 말고 블록 R 로 본다)'; $end = 'x2=STOP readback-unread'; return }
      if ($lost -and -not ($kb.ok -and $rbv -eq $n + 1 -and $hm)) { Write-Host "STOP put 응답 유실 뒤 v$($n + 1) 이 이 실행의 값과 다르다(판 · 키 · 해시 — 값 · 해시 미출력) = 다른 기록자 후보 · 지우지 않았다"; $end = 'x2=STOP unconfirmed'; return }
      if ($rbv -ne $n + 1) { Write-Host "STOP 되읽기 지금 판이 v$($n + 1) 이 아니다(v$rbv — 다른 기록자 후보) · destroy 0"; $end = 'x2=STOP unconfirmed'; return }
      if (-not $kb.ok) { Write-Host "FAIL 되읽기 키 셋이 {secret_key} 가 아니다(모자람 $($kb.miss.Count) · 여분 $($kb.extra) — 이름 · 값 미출력) · destroy 0"; $end = 'x2=FAIL readback(keys)'; return }
      if (-not $hm) {
        $stage = 'rollback'
        Write-Host '되읽기 secret_key 해시가 보낸 값과 다르다(값 · 해시 미출력) — 세션 서명 · embedded outpost 자격이 바뀐다(R-24 · 즉시 사람 판단)'
        Write-Host "안내: ESO 가 5분 안에(refreshInterval 5m) 이 값을 읽으면 Reloader 가 server · worker 를 다시 띄우고 세션이 모두 무효가 되며 embedded outpost 자격이 바뀐다 — 판 $n 으로 되돌린다(vault kv rollback — 판 $n 의 데이터가 새 판 $($n + 2) 가 된다 · bootstrap 두 키도 함께 돌아온다(ES authentik-bootstrap 은 이미 없어 K8s 소비자 0) · 값은 블록 변수 · argv · 출력에 0)"
        if (-not (& $stopWord "되돌리기 확인: vault kv rollback -version=$n $kvPath" 'rollback')) { Write-Host 'STOP 정지점에서 중단 — rollback 0 · destroy 0 — 즉시 사람 판단(ESO 가 5분 안에 읽는다)'; $end = 'x2=STOP secret-key-changed(not-rolled-back)'; return }
        $null = vault kv rollback "-version=$n" $kvPath 2>$null
        $rc = $LASTEXITCODE
        $global:LASTEXITCODE = 0
        if ($rc -ne 0) { Write-Host "STOP rollback 실패(exit=$rc) · destroy 0 — 즉시 사람 판단"; $end = 'x2=STOP secret-key-changed(rollback-failed)'; return }
        $rr = & $readKv $kvPath 0 $false
        $skRb = $rr.sk
        $rrv = $rr.ver
        $rr = $null
        $rok = ($rrv -eq $n + 2) -and (& $eq (& $sha $skRb) $h0)
        $skRb = $null
        if (-not $rok) { Write-Host "STOP rollback 뒤 되읽기가 기대(v$($n + 2) · secret_key 해시 = 읽은 값)와 다르다(값 · 해시 미출력) · destroy 0 — 즉시 사람 판단"; $end = 'x2=STOP secret-key-changed(rollback-failed)'; return }
        Write-Host "STOP 판 $n 의 데이터로 되돌렸다(v$($n + 2) · secret_key 해시 = 읽은 값 — 값 · 해시 미출력) · destroy 0 — 무엇이 값을 바꿨는지 본 뒤 사람 판단(bootstrap 두 키가 v$($n + 2) 에 돌아왔다)"
        $end = "x2=STOP secret-key-changed(rolled-back=v$($n + 2))"; return }
      $cur = $n + 1
      Write-Host "OK   되읽기 v$cur — 키 secret_key 하나 · SHA-256 일치(값 · 해시 미출력)$(if ($lost) { ' · put 응답 유실 뒤 되읽기로 이 실행의 값임을 확인' })" }
    else {
      # ---------- 7′) {secret_key} · 판 2 이상 — 이미 정리됨(SKIP) 또는 resume(destroy 전에 끊긴 앞 실행) ----------
      $stage = 'purged-check'
      $bt = $null
      $sk = $null
      $ov = & $oldVers $kvPath $n
      if ($ov.bad -lt 0) { Write-Host "STOP $kvPath — 옛 판을 읽지 못했다($($ov.why)) · 쓰기 0"; $end = 'x2=STOP read-error(metadata)'; return }
      if ($ov.bad -eq 0) { Write-Host "SKIP $kvPath — 이미 정리됨(v$n = secret_key 하나 · 옛 판 1–$($n - 1) 모두 destroyed — 값 · 해시 미출력) · 쓰기 0"; $end = 'x2=SKIP purged'; return }
      $resume = $true
      Write-Host "INFO resume — v$n = secret_key 하나인데 옛 판 v$($ov.bad) 이 destroyed 가 아니다(앞 실행이 destroy 전에 끊겼다) · 쓰기 단계를 건너뛰고 destroy 단계로(옛 판 secret_key 해시를 먼저 대조한다)" }
    # ---------- 10) 지울 목록 → (resume) 옛 판 해시 대조 → 정지점 destroy → 직전 재판정 → kv destroy → metadata 되읽기 ----------
    $stage = 'destroy-plan'
    $mi = & $metaInfo $kvPath
    if (-not $mi.ok) { Write-Host "STOP $kvPath — metadata 를 읽지 못했다 · destroy 0"; $end = 'x2=STOP read-error(metadata)'; return }
    if ($mi.cv -ne $cur -or -not $mi.live -or @($mi.undes).Count -eq 0) { Write-Host "STOP $cgMsg"; $end = 'x2=STOP changed-before-destroy'; return }
    $plan = @($mi.undes)
    if ($resume) {
      foreach ($k in $plan) {
        $ro = & $readKv $kvPath $k $false
        $skOld = $ro.sk
        $ro = $null
        $same = ($null -ne $skOld) -and (& $eq (& $sha $skOld) $h0)
        $skOld = $null
        if (-not $same) { Write-Host "STOP 옛 판 v$k 의 secret_key 가 지금 판과 다르거나 읽을 수 없다(soft delete 만 된 판 포함 — 값 · 해시 미출력) · destroy 0 — 어느 값이 맞는지는 사람 판단(옛 판을 지우면 원래 값을 영구히 잃을 수 있다)"; $end = "x2=STOP secret-key-diverged(version=$k)"; return } }
      Write-Host "OK   옛 판 $($plan -join ',') 의 secret_key 해시 = 지금 판 v$cur(값 · 해시 미출력)" }
    $vl = $plan -join ','
    Write-Host "PLAN kv destroy -versions=$vl $kvPath — 옛 판 데이터를 영구히 지운다(metadata 는 남고 destroyed=true · undelete 불가) · 지금 판 v$cur(secret_key)은 그대로"
    if (-not (& $stopWord "되돌릴 수 없다: 옛 판 $vl 의 데이터를 영구히 지운다 · 되살릴 수 없다" 'destroy')) { Write-Host "STOP 정지점에서 중단 — destroy 0 · v$cur(secret_key)은 남는다(다시 돌리면 resume)"; $end = 'x2=STOP aborted(destroy)'; return }
    $stage = 'destroy'
    $mi2 = & $metaInfo $kvPath
    if (-not $mi2.ok -or $mi2.cv -ne $cur -or -not $mi2.live -or -not (& $eq (@($mi2.undes) -join ',') $vl)) { Write-Host "STOP $cgMsg"; $end = 'x2=STOP changed-before-destroy'; return }
    $null = vault kv destroy "-versions=$vl" $kvPath 2>$null
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    if ($rc -ne 0) { Write-Host "INFO destroy exit=$rc — 되읽기로 판정한다(응답 유실이면 지워졌을 수 있다)" }
    $mi3 = & $metaInfo $kvPath
    if (-not $mi3.ok -or $mi3.cv -ne $cur -or -not $mi3.live -or @($mi3.undes).Count -ne 0) { Write-Host "FAIL destroy 뒤 metadata 가 기대(옛 판 1–$($cur - 1) destroyed · v$cur 살아 있음)와 다르다 — 다시 돌리면 resume 이 가른다"; $end = 'x2=FAIL readback(destroy)'; return }
    $pa = [string]$mi3.ct
    $putInfo = "INFO put-at=$(& $clean $pa)"
    if ($pa -cnotmatch '\A[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(\.[0-9]{1,9})?Z\z') { Write-Warning 'put-at 꼴이 블록 V x purged 의 JT_V1_SINCE 꼴(yyyy-MM-ddTHH:mm:ss[.소수]Z)이 아니다 — LX11 전에 컨트롤러에게 알린다' }
    Write-Host "OK   $kvPath v$cur — 키 secret_key 하나 · 옛 판 1–$($cur - 1) destroyed(값 · 해시 미출력)"
    $end = "x2=PASS kv/platform/authentik v$cur keys=secret_key readback=match destroyed=1-$($cur - 1)"
    if ($lost) { $end += ' (response-lost — readback)' } }
  finally {
    if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }
    if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }
    if ($tmpOwned) { Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue }
    Remove-Variable bt, sk, h0, rt, json, skSend, skBack, skRb, skOld, ra, rb, rr, ro, g, tok, tl, pol, st, so, s, m, mi, mi2, mi3, ov, pre, bad, ver, verLine -ErrorAction SilentlyContinue
    try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (Test-Path "$HOME/.vault-token") { Write-Warning '~/.vault-token 이 생겼다 — 즉시 지우고 원인 확인' }
    Write-Host '창 종료 체크리스트(런북 bootstrap.md §3 T080 · 창 D): 창 C · C'' port-forward 종료(Ctrl+C) · 이 창을 닫는다 · 다음 = 블록 R JT_R1_EXPECT=purged(LX10 · 새 프로세스) → 컨트롤러 V x purged(LX11 — INFO put-at 값 · put-at ≥ 6분 뒤) · 끝 줄과 INFO put-at 줄을 컨트롤러에게 붙인다'
    if (-not $end) { $end = "x2=STOP error($stage)" }
    if ($putInfo.Length -gt 0 -and $end.StartsWith('x2=PASS ', [StringComparison]::Ordinal)) { Write-Host $putInfo }
    Write-Host $end
  }
}
