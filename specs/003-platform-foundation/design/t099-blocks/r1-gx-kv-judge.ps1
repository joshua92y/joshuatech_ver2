& {
  # ===== T099 블록 R — kv/platform/grafana-cloud/iac · kv/platform/grafana-cloud/alerting 판정(Grafana IaC 자격 · 경로마다 키 하나 · 쓰기 0) · 창 D · 운영자 =====
  # 선례: t098-blocks/r1-gc-kv-judge.ps1(꼴 · 가드 · 끝 줄 규약 — 가드 · 도달 · 신원 · root 토큰 줄은 그 파일에서 줄 번호로 잘라 붙였다) · t080-blocks/r1-kv-judge.ps1(공통 함수의 바이트 사본 — 하네스가 sha256 으로 대조한다) ·
  #   t076-blocks/w7-seed-tester-m2m.ps1(cluster_name 신원 · 남는 인자 · vault 첫 해석)
  # 목적: 블록 W(시드) 앞 · 뒤의 관찰. 쓰기 0 — vault kv put · patch · delete 0 · 값 입력 0(정지점은 root 토큰 하나) · 클립보드에 값을 올리는 길 0(빈 값 비움만).
  # 계약: data-model.md §8 kv/platform/grafana-cloud/iac · alerting 행(T099 보정 2026-12-11) — iac = {token}(Grafana 스택 서비스 계정 토큰 · 역할 Admin · infra/grafana 가 ephemeral 로 읽는다) ·
  #   alerting = {discord_webhook_url}(contact point webhook · infra/grafana 가 data 소스로 읽는다) · 둘 다 「ESO 밖」 = infra/vault/policies.tf eso-platform 의 grafana-cloud/* deny 두 줄(data · metadata).
  #   옆 경로 kv/platform/grafana-cloud(T098 · 키 일곱 · ESO 가 읽는다)는 읽지도 판정하지도 않는다.
  # 판정: ① deny 확인(경로를 읽기 전) — vault read -format=json sys/policies/acl/eso-platform 의 data.policy 를 줄마다 정규화(앞뒤 공백 제거 · 공백 · TAB 연속을 한 칸 · 빈 줄 제거 —
  #   정규화만 tests/scripts/grafana-config.tests.ps1 Get-EsoPlatformAcl 과 같다)하고 줄 전체를 Ordinal 로 본다: 모든 줄이 한 줄 규칙 꼴(path "<경로>" { capabilities = [...] } ·
  #   경로 = 영숫자 · _ · . · / · - 와 끝 * 하나 — 주석 · 이스케이프 · ${ 보간 · {{ 템플릿 · 여러 줄 꼴 · JSON 꼴은 꼴 밖 · 리뷰 보정 2026-12-16) · deny 두 줄이 각각 정확히 한 번 ·
  #   grafana-cloud 가 든 그 밖 줄 0(정확 경로 · 더 긴 glob 은 deny 를 덮는다) — 아니면 STOP deny-missing(정책 없음 포함) · 조회 · 해석 실패 = STOP read-error(policy)
  #   ①′ 내장 default 정책(보정 2026-12-17 — ESO 토큰에도 붙는다 · ① 이 ok 일 때만 · 경로를 읽기 전): vault read -format=json sys/policies/acl/default 의 줄에 grafana-cloud(대소문자 무시) ·
  #   역슬래시 · kv 로 시작하는 경로의 {{ 가 하나라도 있으면 STOP default-policy · 조회 · 해석 실패(없음 포함 — 지울 수 없는 내장 정책) = STOP read-error(default-policy)
  #   ② 경로마다 따로: kv metadata get → 없음 = absent · 현재 판이 지워졌거나 파기됐거나 v0 = dead(version=n) · 살아 있으면 kv get → 키 이름만(값은 바로 버린다 · 해시도 만들지 않는다) —
  #   키 셋이 정확히 그 하나(iac = token · alerting = discord_webhook_url)면 present · 다르면 present-unexpected · 조회 오류 = read-error(metadata | kv-get) — 한 경로가 멈춰도 다른 경로를 판정한다
  # 끝 줄(마지막 출력): r1gx=iac=<absent | present(keys=token, version=<n>)> alerting=<absent | present(keys=discord_webhook_url, version=<n>)> |
  #   r1gx=STOP iac=<칸> alerting=<칸>(칸 하나 이상이 dead(version=<n>) · present-unexpected · read-error(metadata) · read-error(kv-get)) | r1gx=STOP <분류> | r1gx=WAIT <분류>
  # 다음: ① W 전이면 블록 W(absent 는 쓰고 present 는 값을 대조한다 — R 은 값을 보지 않는다) · ③ W 뒤면 끝 줄을 컨트롤러에게(infra/grafana 첫 apply — 런북 §4 T099 「apply 조건」) /
  #   STOP · WAIT → 런북 §4 T099 실패 표(덮어쓰지 않는다 · vault kv get 으로 값을 화면에 내지 않는다)
  # 사전(블록 밖 — 런북 docs/runbooks/bootstrap.md §4 T099): infra/vault eso-platform deny apply · 되읽기(infra/grafana/README.md 「운영자 준비물」 3) · 창 A 터널 ·
  #   창 C = 관리자 kubeconfig 로 kubectl -n vault port-forward svc/vault 18200:8200 · 창 D = 블록마다 새 창(VAULT_* 없음 — VAULT_ADDR=http://127.0.0.1:18200 만 허용 · ~/.vault-token 없음 ·
  #   모듈 로깅 0 · 클립보드 기록 · 동기화 0 · 전사 0)
  # 실행: pwsh -NoProfile -File '<이 파일의 절대 경로>'(파일로만 · 인자 0 · 붙여 넣지 않는다) — 정지점 = root 토큰(보안 입력 · 빈 입력 = 중단 · 붙인 직후 클립보드를 비운다) 하나뿐.
  #   root 토큰은 Vault 도달 · 초기화 · unsealed · cluster_name = vault-cluster-d3b29227(신원 — vault-unseal.md §0 · T076 W-7 리뷰 S-09)을 본 뒤에만 묻는다
  # 원칙: 값 · 해시 · 토큰은 화면 · argv · 파일 · 클립보드 · 전사에 0 · 정책 글자도 내지 않는다(줄 수 · 판정만) · 출력은 Write-Host/Write-Warning 뿐 · 응답 문자열은 제어 문자를 ? 로 바꿔 낸다 ·
  #   fail-closed · 모듈 로깅 4키 가드 + 실효 확인이 첫 단계 · 클립보드 점검이 root 토큰 정지점 · Vault 호출보다 먼저 · finally 가 env(VAULT_TOKEN 부터) · 변수 · 클립보드 · $Error(이 실행분)를
  #   정리한 뒤 끝 줄 갈래로 가른 창 종료 체크리스트(다음 안내)와 끝 줄을 낸다
  # 모의 하네스: pwsh -NoProfile -File <저장소>\specs\003-platform-foundation\design\t099-blocks\harness.ps1 -Work <스크래치> -Only 'ST-static-R,R-*,DN-R-*,DF-R-*,CB-R-*,ML-R-*,PV-R-*,ERR-R*'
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
  $policyPath = 'sys/policies/acl/eso-platform'
  $defaultPath = 'sys/policies/acl/default'
  $paths = [ordered]@{ iac = 'kv/platform/grafana-cloud/iac'; alerting = 'kv/platform/grafana-cloud/alerting' }
  $keyOf = [ordered]@{ iac = 'token'; alerting = 'discord_webhook_url' }
  $denyLines = @('path "kv/data/platform/grafana-cloud/*" { capabilities = ["deny"] }', 'path "kv/metadata/platform/grafana-cloud/*" { capabilities = ["deny"] }')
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
    # eso-platform deny 판정(정책 글자만 — 값 아님 · 글자는 내지 않는다): ok | missing(한 줄 규칙 꼴이 아닌 줄 · deny 두 줄 중 정확히 한 번이 아닌 줄 · grafana-cloud 를 덮을 수 있는 그 밖 줄 · 정책 없음) |
    #   error(조회 · 해석 실패). 줄 정규화 = 앞뒤 공백 제거 · 공백 · TAB 연속을 한 칸으로 · 빈 줄 제거(정규화만 tests/scripts/grafana-config.tests.ps1 Get-EsoPlatformAcl 과 같다) ·
    #   비교 = 줄 전체 Ordinal · 기대 두 줄 = $denyLines(= infra/vault/policies.tf eso-platform heredoc — 하네스 ST-static 이 대조한다) · 블록 R · W 가 같은 글자다(하네스가 sha256 으로 대조한다)
    #   줄 꼴(리뷰 보정 2026-12-16): 모든 줄이 path "<경로>" { capabilities = [...] } 한 줄이어야 한다 — Get-EsoPlatformAcl 의 줄 문법(403줄)에 경로 글자 허용 목록(영숫자 · _ · . · / · - 와 끝 * 하나)을 더한 꼴.
    #   꼴 밖 = 주석(# · // · /* */ — Get-EsoPlatformAcl 과 달리 지우지 않는다: Vault 가 돌려준 글자를 본다) · 역슬래시(HCL 이스케이프가 grafana-cloud 글자를 숨긴다) · $ { }(HCL1 ${…} 보간은
    #   따옴표 · 줄바꿈을 삼켜 뒤 줄을 경로 글자로 만들고 {{…}} 는 요청 때 펼쳐지는 정책 템플릿) · + · 가운데 * · ** · 공백. 꼴 안의 줄만 HCL1 이 줄마다 규칙 하나로 읽으므로, 그때 deny glob 을
    #   이기는 규칙(정확 경로 · 접두가 더 긴 glob)은 grafana-cloud 를 글자로 품는다 — 그래서 「그 밖 줄 0」이 덮개를 잡는다
    $denyState = {
      $o = @(vault read "-format=json" $policyPath 2>&1)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      $errs = @($o | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] })
      $outs = @($o | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
      $o = $null
      if ($rc -ne 0) {
        if ($outs.Count -eq 0 -and @($errs | Where-Object { ([string]$_).StartsWith('No value found at ', [StringComparison]::Ordinal) }).Count -gt 0) { return [pscustomobject]@{ kind = 'missing'; why = '정책 eso-platform 이 없다' } }
        return [pscustomobject]@{ kind = 'error'; why = "정책 조회 exit=$rc · $(& $firstErr $errs)" } }
      $pt = & $prop (& $prop (& $parseJson $outs) 'data') 'policy'
      $outs = $null
      if ($pt -isnot [string]) { return [pscustomobject]@{ kind = 'error'; why = '정책 응답의 data.policy 가 문자열이 아니다(해석 불가)' } }
      $ls = @(($pt -split "`r?`n") | ForEach-Object { $_.Trim() -creplace '[ \t]+', ' ' } | Where-Object { $_.Length -gt 0 })
      $pt = $null
      $nForm = @($ls | Where-Object { $_ -cnotmatch '\Apath "[A-Za-z0-9_./-]+\*?" \{ capabilities = \["[a-z]+"(?:, "[a-z]+")*\] \}\z' }).Count
      $miss = @()
      if (@($ls | Where-Object { & $eq $_ $denyLines[0] }).Count -ne 1) { $miss += 'data' }
      if (@($ls | Where-Object { & $eq $_ $denyLines[1] }).Count -ne 1) { $miss += 'metadata' }
      $other = @($ls | Where-Object { $_.Contains('grafana-cloud') -and -not (& $has $denyLines $_) }).Count
      if ($nForm -gt 0 -or $miss.Count -gt 0 -or $other -gt 0) { return [pscustomobject]@{ kind = 'missing'; why = "한 줄 규칙 꼴이 아닌 줄 ${nForm}개 · deny 두 줄 중 정확히 한 번이 아닌 줄: $(if ($miss.Count) { $miss -join ' · ' } else { '없음' }) · grafana-cloud 를 덮을 수 있는 그 밖 줄 ${other}개(정책 줄 $($ls.Count)개 — 정책 글자 미출력)" } }
      [pscustomobject]@{ kind = 'ok'; why = "정책 줄 $($ls.Count)개 · 모두 한 줄 규칙 꼴 · deny 두 줄(data · metadata) 각 한 번 · grafana-cloud 를 덮을 수 있는 그 밖 줄 0" } }
    # 내장 default 정책 판정(보정 2026-12-17 — 블록 README §7 열린 질문 해소 · 정책 글자만 — 값 아님 · 글자는 내지 않는다): ok | bad | error(조회 · 해석 실패).
    #   ESO 토큰(역할 eso-platform · infra/vault/roles.tf token_no_default_policy 없음)에는 default 정책도 붙는다. Vault 는 토큰의 정책을 ACL 하나로 합치고 다른 패턴끼리는 우선순위가 가장 높은 것
    #   하나만 쓴다 — default 의 정확 경로 · 접두가 더 긴 glob 이 eso-platform 의 grafana-cloud/* deny 를 이긴다. 그래서 default 글자의 줄마다 ① grafana-cloud(대소문자 무시) ② 역슬래시(HCL 이스케이프가
    #   글자를 숨긴다) ③ kv 로 시작하는 경로 문자열 안의 {{(요청 때 펼쳐지는 템플릿)를 세어 하나라도 있으면 bad. 기본 default 글자(주석 · identity/entity/id/{{identity.entity.id}} 같은 identity
    #   템플릿 · cubbyhole · sys/… 규칙)는 ok. default 는 지울 수 없는 내장 정책이라 없음(No value found)도 조회 오류다 · 블록 R · W 가 같은 글자다(하네스가 sha256 으로 대조한다)
    $defaultState = {
      $o = @(vault read "-format=json" $defaultPath 2>&1)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      $errs = @($o | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] })
      $outs = @($o | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
      $o = $null
      if ($rc -ne 0) { return [pscustomobject]@{ kind = 'error'; why = "default 정책 조회 exit=$rc · $(& $firstErr $errs)" } }
      $pt = & $prop (& $prop (& $parseJson $outs) 'data') 'policy'
      $outs = $null
      if ($pt -isnot [string]) { return [pscustomobject]@{ kind = 'error'; why = 'default 정책 응답의 data.policy 가 문자열이 아니다(해석 불가)' } }
      $ls = @($pt -split "`r?`n")
      $pt = $null
      $nAll = @($ls | Where-Object { $_.Trim().Length -gt 0 }).Count
      $nGc = @($ls | Where-Object { $_.IndexOf('grafana-cloud', [StringComparison]::OrdinalIgnoreCase) -ge 0 }).Count
      $nBs = @($ls | Where-Object { $_.Contains('\') }).Count
      $nTpl = @($ls | Where-Object { $_ -cmatch '(?i)"/?kv[^"]*\{\{' }).Count
      if ($nGc -gt 0 -or $nBs -gt 0 -or $nTpl -gt 0) { return [pscustomobject]@{ kind = 'bad'; why = "grafana-cloud 가 든 줄 ${nGc}개 · 역슬래시가 든 줄 ${nBs}개 · kv 경로 템플릿({{)이 든 줄 ${nTpl}개(정책 줄 ${nAll}개 — 정책 글자 미출력)" } }
      [pscustomobject]@{ kind = 'ok'; why = "정책 줄 ${nAll}개 · grafana-cloud 0 · 역슬래시 0 · kv 경로 템플릿 0" } }
    # ---------- 0) 창 전제 — 모듈 로깅 4키 가드 + 실효 확인이 첫 단계(ConvertFrom-Json 보다 먼저 · t075 KB-2 · KB2-1 그대로) ----------
    $stage = 'module-logging'
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다(아무것도 묻지 않았다)'
      $end = 'r1gx=STOP pwsh-version'; return }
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
      $end = 'r1gx=STOP module-logging'; return }
    # ---------- 0′) 남는 인자(T076 W-7 꼴 — 파일 실행의 인자는 $script:args 로 들어와 조용히 버려진다 · 붙여 넣은 값이 인자로 들어갔을 수 있다 — 값 미출력 · 아무것도 묻기 전) ----------
    $stage = 'args'
    $nArg = @($script:args | Where-Object { $null -ne $_ }).Count
    if ($nArg -gt 0) { Write-Host "STOP 파일 실행에 남는 인자 ${nArg}개 — 이 블록은 인자를 받지 않는다(값 미출력 · 아무것도 묻지 · 읽지 않았다). 인자에 비밀을 넣었다면 그 창을 닫고 사용자에게 보고한다 · 인자 없이 새 창에서 다시"; $end = "r1gx=STOP args($nArg)"; return }
    # ---------- 1) 클립보드 점검(root 토큰 정지점 · Vault 호출보다 먼저) ----------
    $stage = 'clipboard'
    $cs = [string](& $clipCheck)
    if ($cs.Length -gt 0) { $end = "r1gx=STOP $cs"; return }
    # ---------- 2) Vault 전제 · 도달 · 신원(토큰 없이) ----------
    $stage = 'vault'
    if (Test-Path "$HOME/.vault-token") { Write-Host 'STOP ~/.vault-token 이 있다 — vault login 흔적. 원인을 확인하고 지운 뒤 다시(아무것도 묻지 않았다)'; $end = 'r1gx=STOP vault-token-file'; return }
    $pre = @(Get-ChildItem Env: | Where-Object { $_.Name.StartsWith('VAULT_', [StringComparison]::OrdinalIgnoreCase) })
    $bad = @($pre | Where-Object { -not ([string]::Equals($_.Name, 'VAULT_ADDR', [StringComparison]::OrdinalIgnoreCase) -and (& $eq $_.Value $vaultAddr)) } | ForEach-Object { $_.Name })
    $pre = $null
    if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_* 환경 변수가 이미 있다: $($bad -join ', ') — 블록은 건드리지 않았다(이름만 · 값 미출력). 확인 뒤 새 창에서 다시(VAULT_ADDR=$vaultAddr 만 허용 · 아무것도 묻지 않았다)"; $end = 'r1gx=STOP vault-env'; return }
    $vcs = @(Get-Command vault -ErrorAction SilentlyContinue)
    if ($vcs.Count -eq 0) { Write-Host 'STOP vault CLI 를 찾을 수 없다(PATH) — 설치 · PATH 확인(아무것도 묻지 않았다)'; $end = 'r1gx=STOP vault-cli-missing'; return }
    if (-not (& $eq ([string]$vcs[0].CommandType) 'Application')) { Write-Host "STOP vault 의 첫 해석이 실행 파일(Application)이 아니다($(& $clean ([string]$vcs[0].CommandType))) — 같은 이름의 함수 · 별칭이 가리면 root 토큰이 그쪽으로 간다. 그 정의를 걷어낸 새 창에서 다시(아무것도 묻지 않았다)"; $end = 'r1gx=STOP vault-cli-not-application'; return }
    # 보정 2026-12-17(위 두 줄은 T098 사본 그대로 · 이 한 줄만 더했다): PATH 앞쪽의 vault.cmd · vault.bat 도 Application 으로 풀린다 — 첫 해석의 파일이 vault.exe 여야 한다
    if (-not ([string]$vcs[0].Source).EndsWith('\vault.exe', [StringComparison]::OrdinalIgnoreCase)) { Write-Host "STOP vault 의 첫 해석이 vault.exe 가 아니다($(& $clean (& $tilde $vcs[0].Source))) — PATH 앞쪽의 같은 이름 스크립트(vault.cmd · vault.bat 등)가 먼저 풀리면 root 토큰이 그 스크립트로 간다. 그 파일을 걷어내거나 PATH 를 고친 새 창에서 다시(아무것도 묻지 않았다)"; $end = 'r1gx=STOP vault-cli-not-application'; return }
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
    if ($ini -isnot [bool] -or $sea -isnot [bool]) { Write-Host "WAIT Vault 에 닿지 않았거나 status 응답을 해석하지 못했다(exit=$rc) — 창 C port-forward 를 확인하고 다시 돌린다(root 토큰은 아직 묻지 않았다)"; $end = 'r1gx=WAIT vault-unreachable'; return }
    if (-not $ini) { Write-Host 'STOP Vault 미초기화 — vault-unseal.md 확인(root 토큰은 아직 묻지 않았다)'; $end = 'r1gx=STOP vault-uninitialized'; return }
    if ($sea) { Write-Host 'STOP Vault sealed — vault-unseal.md §1 · §2 확인(root 토큰은 아직 묻지 않았다)'; $end = 'r1gx=STOP vault-sealed'; return }
    if ($rc -ne 0) { Write-Host "STOP vault status 가 unsealed 인데 exit=$rc — 판단 불가(root 토큰은 아직 묻지 않았다)"; $end = 'r1gx=STOP vault-status'; return }
    $cn = [string](& $prop $st 'cluster_name')
    if (-not (& $eq $cn $clusterName)) { Write-Host "STOP Vault cluster_name = $(if ($cn.Length -gt 0) { & $clean $cn } else { '(없음)' }) — 기대 $clusterName(이 클러스터의 Vault 가 아니다 — 창 C 의 kubeconfig · 컨텍스트를 확인하고 사용자에게 보고 · root 토큰은 아직 묻지 않았다)"; $end = 'r1gx=STOP vault-identity'; return }
    Write-Host "OK   Vault 도달 · 초기화됨 · unsealed · cluster_name = $clusterName(seal type=$(& $clean (& $prop $st 'type')) · server $(& $clean (& $prop $st 'version')))"
    # ---------- 3) root 토큰(정지점 — 보안 입력) ----------
    $stage = 'root-token'
    $tok = ([string](& $readSecret 'root 토큰(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)')).Trim()
    if ($tok.Length -eq 0) { $tok = $null; Write-Host 'STOP 빈 입력 — 중단(아무것도 읽지 않았다)'; $end = 'r1gx=STOP input-empty(root-token)'; return }
    if ($tok -cnotmatch '\Ahvs\.[\x21-\x7E]+\z') { $tok = $null; Write-Host 'STOP 입력이 Vault 토큰 꼴(hvs. 로 시작하는 공백 없는 ASCII)이 아니다 — 다른 항목을 붙여 넣었다. Vault 로 보내지 않았다'; $end = 'r1gx=STOP token-form'; return }
    $tokenOwned = $true
    $env:VAULT_TOKEN = $tok
    $tok = $null
    $tl = @(vault token lookup "-format=json" 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $pol = @()
    if ($rc -eq 0) { $pol = @(& $prop (& $prop (& $parseJson $tl) 'data') 'policies') }
    $tl = $null
    if ($rc -ne 0) { Write-Host "STOP root 토큰 확인 실패(token lookup exit=$rc) — 비밀번호 관리자 항목 · 창 C 확인"; $end = 'r1gx=STOP token-lookup'; return }
    if (-not (& $has $pol 'root')) { Write-Host 'STOP 토큰 정책에 root 가 없다 — 이 블록은 root 토큰 전용이다'; $end = 'r1gx=STOP token-not-root'; return }
    Write-Host 'OK   토큰 정책에 root 포함 — 판정(읽기 전용)을 시작한다'
    # ---------- 4) deny 확인(경로를 읽기 전 — eso-platform 이 grafana-cloud 하위를 읽을 수 없어야 한다 · 정책 글자 미출력) ----------
    $stage = 'deny'
    $dz = & $denyState
    if (& $eq $dz.kind 'error') { Write-Host "STOP $policyPath — $($dz.why) · 재시도하지 않는다(경로를 읽지 않았다 · 사람이 보고 다시 돌린다)"; $end = 'r1gx=STOP read-error(policy)'; return }
    if (-not (& $eq $dz.kind 'ok')) { Write-Host "STOP eso-platform 의 grafana-cloud deny 가 없거나 바뀌었다 — $($dz.why). infra/vault 를 plan → 검토 → apply 하고 정책을 되읽은 뒤 다시(infra/grafana/README.md 「운영자 준비물」 3 · 경로를 읽지 않았다)"; $end = 'r1gx=STOP deny-missing'; return }
    Write-Host "OK   deny 확인 — eso-platform: $($dz.why)"
    # 내장 default 정책(보정 2026-12-17 — eso-platform 확인 뒤 · 경로를 읽기 전): ESO 토큰에도 붙는 정책이 grafana-cloud deny 를 덮을 수 없어야 한다(정책 글자 미출력)
    $df = & $defaultState
    if (& $eq $df.kind 'error') { Write-Host "STOP $defaultPath — $($df.why) · 재시도하지 않는다(경로를 읽지 않았다 · 사람이 보고 다시 돌린다)"; $end = 'r1gx=STOP read-error(default-policy)'; return }
    if (-not (& $eq $df.kind 'ok')) { Write-Host "STOP 내장 default 정책에 eso-platform 의 grafana-cloud deny 를 덮을 수 있는 줄이 있다 — $($df.why). default 는 ESO 토큰에도 붙는다 — vault policy read default 출력(정책 글자 · 비밀 아님)을 사람 눈으로 보고 컨트롤러에게(경로를 읽지 않았다 · 저장소는 default 를 관리하지 않는다)"; $end = 'r1gx=STOP default-policy'; return }
    Write-Host "OK   default 정책 확인 — $($df.why)"
    # ---------- 5) 판정(경로마다 따로 · 읽기 전용 — 키 이름만 · 한 경로가 멈춰도 다른 경로를 판정한다) ----------
    $stage = 'judge'
    $res = [ordered]@{}
    $nStop = 0
    foreach ($pk in @($paths.Keys)) {
      $p = $paths[$pk]
      $s = & $state $p
      if (& $eq $s.kind 'error') { Write-Host "STOP $p — $($s.why) · 재시도하지 않는다(일시 오류여도 사람이 보고 다시 돌린다)"; $res[$pk] = 'read-error(metadata)'; $nStop++; continue }
      if (& $eq $s.kind 'dead') { Write-Host "STOP $p — $($s.why) · metadata 가 있어 -cas=0 으로 쓸 수 없다(사람 판정 · 되살리거나 지우지 않는다)"; $res[$pk] = "dead(version=$($s.cv))"; $nStop++; continue }
      if (& $eq $s.kind 'absent') { Write-Host "JUDGE $p — absent(경로 없음)"; $res[$pk] = 'absent'; continue }
      $r = & $readKeys $p
      if ($null -eq $r.names) { Write-Host "STOP $p — live v$($s.cv) 인데 키를 읽지 못했다($($r.why))"; $res[$pk] = 'read-error(kv-get)'; $nStop++; continue }
      $k = & $sameSet $r.names @($keyOf[$pk])
      $r = $null
      if (-not $k.ok) { Write-Host "STOP $p — live v$($s.cv) 의 키 셋이 $($keyOf[$pk]) 하나가 아니다(모자람: $(if ($k.miss.Count) { $k.miss -join ' · ' } else { '없음' }) · 여분 $($k.extra)개 — 여분 이름 · 값 미출력 · 사람 판정)"; $res[$pk] = 'present-unexpected'; $nStop++; continue }
      Write-Host "JUDGE $p — live v$($s.cv) · 키 $($keyOf[$pk]) 하나 정확(값 · 해시 미출력)"
      $res[$pk] = "present(keys=$($keyOf[$pk]), version=$($s.cv))" }
    $end = "r1gx=$(if ($nStop -gt 0) { 'STOP ' })iac=$($res['iac']) alerting=$($res['alerting'])" }
  finally {
    if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }
    if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }
    Remove-Variable tok, tl, pol, st, so, s, r, k, res, dz, df, pre, bad, ver, verLine, cn -ErrorAction SilentlyContinue
    try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (Test-Path "$HOME/.vault-token") { Write-Warning '~/.vault-token 이 생겼다 — 즉시 지우고 원인 확인' }
    if (-not $end) { $end = "r1gx=STOP error($stage)" }
    if ($end.StartsWith('r1gx=iac=', [StringComparison]::Ordinal)) { Write-Host '창 종료 체크리스트(런북 bootstrap.md §4 T099 · 창 D): 이 창을 닫는다 · 다음 = 끝 줄에 따라(① W 전이면 블록 W 를 새 창 D 에서 · ③ W 뒤면 W · R 끝 줄을 컨트롤러에게 — 런북 「apply 조건」) · 창 C port-forward 는 다음 블록이 남았으면 그대로 · 마지막 블록 뒤면 종료(Ctrl+C)' }
    else { Write-Host '창 종료 체크리스트(런북 bootstrap.md §4 T099 · 창 D): 이 창을 닫는다 · 다음 = 바로 위 STOP · WAIT 안내와 런북 §4 T099 실패 표(블록 W 로 가지 않는다) · 끝 줄을 컨트롤러에게 붙인다' }
    Write-Host $end
  }
}
