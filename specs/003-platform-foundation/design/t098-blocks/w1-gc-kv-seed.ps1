& {
  # ===== T098 블록 W — kv/platform/grafana-cloud 시드(Grafana Cloud 전송 자격 키 7 · 운영자가 붙여 넣는 값) · 창 D · 운영자 =====
  # 선례: t080-blocks/w1-kv-seed.ps1(쓰기 · 되읽기 · 응답 유실 재판정 — 공통 함수의 바이트 사본 · 하네스가 sha256 으로 대조) · t076-blocks/w7-seed-tester-m2m.ps1(받은 값의 꼴을 root 토큰 전에 ·
  #   cluster_name 신원 · 같으면 건너뜀 · 다르면 멈춤) · t045-blocks/op1-seed.ps1(비밀번호 관리자 보안 입력 · 붙여 넣기 사고 방지 — Vault 토큰 · 같은 값 두 번)
  # 계약: data-model.md §8 kv/platform/grafana-cloud = metrics_url · metrics_username · logs_url · logs_username · traces_url · traces_username · token(키 7 — T098 보정 2026-12-14) ·
  #   소비 = gitops ExternalSecret monitoring/grafana-cloud-credentials(store vault-platform) — 그 PR(G-PR1) 머지 전에 이 블록 → 블록 R(present v1) 을 끝낸다. 회전은 secret-rotation.md.
  # 차례(바꾸지 않는다): 가드(pwsh · 모듈 로깅 · 남는 인자 · 클립보드 · ~/.vault-token · VAULT_* · vault 첫 해석 — vault 호출 0) → 값 일곱(보안 입력 · 붙일 때마다 클립보드를 비운다) →
  #   꼴 · 서로 다름 판정(Vault 호출 0) → Vault 도달 · 신원(cluster_name = vault-cluster-d3b29227) → root 토큰(보안 입력) → 상태 판정 → 정지점 seed → kv put -cas=0(JSON stdin) → 되읽기
  # 값 꼴(2026-12-16 실측 꼴 — 값은 저장소에 0 · 비밀번호 관리자에만): token = glc_ 접두 Access Policy 토큰(glsa_ = 서비스 계정 토큰 · hvs. = Vault 토큰이면 멈춘다) ·
  #   metrics_url = https://prometheus-prod-<숫자>-prod-<지역>.grafana.net/api/prom/push · logs_url = https://logs-prod-<숫자>.grafana.net/loki/api/v1/push(포털은 호스트만 — 경로를 붙인다) ·
  #   traces_url = https://otlp-gateway-prod-<지역>.grafana.net/otlp(/v1/traces 는 붙이지 않는다 — exporter 가 붙인다) · *_username = 10진 숫자 · 일곱 모두 서로 다르고 공백 없는 인쇄 가능 ASCII
  # 판정(쓰기 0 으로 끝날 수 있다): absent → 쓰기 예정 · present(키 일곱 · 모두 문자열) → 값마다 SHA-256 Ordinal 대조 — 모두 같으면 SKIP · 하나라도 다르면 STOP(덮어쓰지 않는다 — 회전은
  #   secret-rotation.md) · 그 밖 present · dead(삭제 · 파기 · v0) · 조회 오류 = STOP
  # 쓰기: vault kv put -cas=0 kv/platform/grafana-cloud -(JSON stdin — argv 에 값 0 · 그 한 요청만 VAULT_MAX_RETRIES=0 = CLI 재전송 0) 한 번뿐 → 되읽기: 키 일곱 정확 · 값마다 SHA-256 Ordinal · metadata.version = 1.
  #   비 0 이면 CAS 문구가 있어도 먼저 값 없이 재판정 — CAS 거부: v1 + 되읽기 일치 = STOP cas-rejected(own-values)(이 실행의 값 — W 다시 = SKIP present-same) · 그 밖 = STOP cas-rejected(다른 기록자 · 확인 불가) /
  #   CAS 아님: 없음 = 쓰지 않음(FAIL — 다시 돌려도 된다) · v1 + 되읽기 일치 = 기록됨(응답 유실 — 이 실행의 값) · v1 인데 다름 = STOP race · 그 밖 = STOP unconfirmed. 되읽기 실패 · 어긋남 = STOP(지우지 않는다 · 다시 쓰지 않는다 — 값 대조는 W 재실행)
  # 정지점(입력 순서): ① 값 일곱(metrics_url → metrics_username → logs_url → logs_username → traces_url → traces_username → token — 보안 입력 · 빈 입력 = 중단)
  #   ② root 토큰(보안 입력 — 값 판정 · Vault 신원 확인 뒤) ③ seed(쓰기 확인 — absent 일 때만 · 가려진다 · 대소문자 구분)
  # 끝 줄: w1gc=PASS kv/platform/grafana-cloud v1 keys=7 readback=match[ (response-lost — readback)] | w1gc=SKIP present-same(version=<n>) | w1gc=STOP <분류> | w1gc=FAIL <분류> | w1gc=WAIT <분류>
  # 다음: PASS · SKIP → 블록 R(새 창 — r1gc=present(…, version=<같은 n>)) → 컨트롤러가 이 끝 줄 + R 끝 줄로 gitops G-PR1 머지 판단 / STOP · FAIL · WAIT → 런북 §4 T098 실패 표
  #   (STOP cas-rejected(own-values) = 이 W 를 새 창에서 다시 → SKIP present-same · 그 밖 STOP 의 값 대조도 W 재실행 — present 면 쓰기 0)
  # 사전 · 창 · 실행 · 원칙: 블록 R 머리 주석과 같다(창 C port-forward 18200 · 블록마다 새 창 D · pwsh -NoProfile -File '<이 파일의 절대 경로>' · 인자 0 · 붙여 넣지 않는다).
  #   값 · 해시 · 토큰은 화면 · argv · 파일 · 클립보드 · 전사 · 예외 글자에 0 — 값은 이 프로세스 메모리에만 있고 VAULT_TOKEN 은 이 프로세스 env 에만(finally 가 지운다)
  # 모의 하네스: pwsh -NoProfile -File <저장소>\specs\003-platform-foundation\design\t098-blocks\harness.ps1 -Work <스크래치> -Only 'W-*,CB-W-*,ML-W-*,PV-W-*,ST-static-W,ERR-W-*'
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
  $kvPath = 'kv/platform/grafana-cloud'
  $keys = @('metrics_url', 'metrics_username', 'logs_url', 'logs_username', 'traces_url', 'traces_username', 'token')
  $clipWarn = '클립보드를 비우지 못했다 — 붙여 넣은 값(Grafana Cloud 값 · root 토큰)이 클립보드에 남아 있을 수 있다. 비밀번호 관리자의 클립보드 지우기 또는 Set-Clipboard -Value $null 로 직접 비운다'
  $end = ''
  $stage = 'start'
  $tokenOwned = $false
  $addrOwned = $false
  $retryOwned = $false
  $vals = $null
  $errTop = $null
  if ($Error.Count -gt 0) { $errTop = $Error[0] }
  try {
    # ---------- 헬퍼(값을 출력하지 않는다 — t080-blocks/r1-kv-judge.ps1 · w1-kv-seed.ps1 의 바이트 사본 · 하네스 ST-static-W 가 sha256 으로 대조한다) ----------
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
    # 현재 판의 값(이 프로세스 메모리에만 — SHA-256 대조용 · 출력 0): 돌려주는 것 = dd(data.data 객체) · ver(metadata.version) · rc(kv get 종료 코드) · why(값 없는 사유)
    $readData = { param($path)
      $o = @(vault kv get "-format=json" $path 2>$null)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      if ($rc -ne 0 -or $o.Count -eq 0) { return [pscustomobject]@{ dd = $null; ver = $null; rc = $rc; why = "kv get exit=$rc" } }
      $jr = & $parseJson $o
      $o = $null
      $dd = & $prop (& $prop $jr 'data') 'data'
      $ver = & $prop (& $prop (& $prop $jr 'data') 'metadata') 'version'
      $jr = $null
      if ($null -eq $dd -or $dd -isnot [System.Management.Automation.PSCustomObject]) { return [pscustomobject]@{ dd = $null; ver = $null; rc = 0; why = 'data.data 가 없거나 객체가 아니다' } }
      [pscustomobject]@{ dd = $dd; ver = $ver; rc = 0; why = '' } }
    # ---------- 0) 창 전제 — 모듈 로깅 4키 가드 + 실효 확인이 첫 단계(ConvertFrom-Json 보다 먼저 · t075 KB-2 · KB2-1 그대로) ----------
    $stage = 'module-logging'
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다(아무것도 묻지 않았다)'
      $end = 'w1gc=STOP pwsh-version'; return }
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
      $end = 'w1gc=STOP module-logging'; return }
    # ---------- 0′) 남는 인자(T076 W-7 꼴 — 파일 실행의 인자는 $script:args 로 들어와 조용히 버려진다 · 붙여 넣은 값이 인자로 들어갔을 수 있다 — 값 미출력 · 아무것도 묻기 전) ----------
    $stage = 'args'
    $nArg = @($script:args | Where-Object { $null -ne $_ }).Count
    if ($nArg -gt 0) { Write-Host "STOP 파일 실행에 남는 인자 ${nArg}개 — 이 블록은 인자를 받지 않는다(값은 정지점에서만 · 값 미출력 · 아무것도 묻지 · 읽지 않았다). 인자에 값을 넣었다면 그 창을 닫고 사용자에게 보고한다 · 인자 없이 새 창에서 다시"; $end = "w1gc=STOP args($nArg)"; return }
    # ---------- 1) 클립보드 점검(값 · root 토큰 정지점 · Vault 호출보다 먼저) ----------
    $stage = 'clipboard'
    $cs = [string](& $clipCheck)
    if ($cs.Length -gt 0) { if ($cs.EndsWith('-on', [StringComparison]::Ordinal)) { Write-Host '이미 Grafana Cloud 값(특히 token)을 비밀번호 관리자에서 복사했다면 Win+V 기록 「모두 지우기」 · 동기화가 켜져 있었다면 그 값도 노출 가능 — 사용자에게 보고한다(token 회전 = secret-rotation.md)' }; $end = "w1gc=STOP $cs"; return }
    # ---------- 2) Vault 전제(로컬 — vault 호출 0): ~/.vault-token · VAULT_* · vault 첫 해석 ----------
    $stage = 'vault'
    if (Test-Path "$HOME/.vault-token") { Write-Host 'STOP ~/.vault-token 이 있다 — vault login 흔적. 원인을 확인하고 지운 뒤 다시(아무것도 묻지 않았다)'; $end = 'w1gc=STOP vault-token-file'; return }
    $pre = @(Get-ChildItem Env: | Where-Object { $_.Name.StartsWith('VAULT_', [StringComparison]::OrdinalIgnoreCase) })
    $bad = @($pre | Where-Object { -not ([string]::Equals($_.Name, 'VAULT_ADDR', [StringComparison]::OrdinalIgnoreCase) -and (& $eq $_.Value $vaultAddr)) } | ForEach-Object { $_.Name })
    $pre = $null
    if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_* 환경 변수가 이미 있다: $($bad -join ', ') — 블록은 건드리지 않았다(이름만 · 값 미출력). 확인 뒤 새 창에서 다시(VAULT_ADDR=$vaultAddr 만 허용 · 아무것도 묻지 않았다)"; $end = 'w1gc=STOP vault-env'; return }
    $vcs = @(Get-Command vault -ErrorAction SilentlyContinue)
    if ($vcs.Count -eq 0) { Write-Host 'STOP vault CLI 를 찾을 수 없다(PATH) — 설치 · PATH 확인(아무것도 묻지 않았다)'; $end = 'w1gc=STOP vault-cli-missing'; return }
    if (-not (& $eq ([string]$vcs[0].CommandType) 'Application')) { Write-Host "STOP vault 의 첫 해석이 실행 파일(Application)이 아니다($(& $clean ([string]$vcs[0].CommandType))) — 같은 이름의 함수 · 별칭이 가리면 값 · root 토큰이 그쪽으로 간다. 그 정의를 걷어낸 새 창에서 다시(아무것도 묻지 않았다)"; $end = 'w1gc=STOP vault-cli-not-application'; return }
    # ---------- 3) 값 일곱(보안 입력 · 붙여 넣을 때마다 클립보드를 비운다) → 꼴 · 서로 다름 판정 — 여기까지 Vault 호출 0 ----------
    $stage = 'values'
    $shape = [ordered]@{
      metrics_url = '\Ahttps://prometheus-prod-[0-9]{1,4}-prod-[a-z0-9]+(?:-[a-z0-9]+)*\.grafana\.net/api/prom/push\z'
      metrics_username = '\A[0-9]{1,16}\z'
      logs_url = '\Ahttps://logs-prod-[0-9]{1,4}\.grafana\.net/loki/api/v1/push\z'
      logs_username = '\A[0-9]{1,16}\z'
      traces_url = '\Ahttps://otlp-gateway-prod-[a-z0-9]+(?:-[a-z0-9]+)*\.grafana\.net/otlp\z'
      traces_username = '\A[0-9]{1,16}\z'
      token = '\Aglc_[A-Za-z0-9+/=_-]{32,}\z' }
    $hint = [ordered]@{
      metrics_url = 'https://prometheus-prod-<숫자>-prod-<지역>.grafana.net/api/prom/push'
      metrics_username = '10진 숫자'
      logs_url = 'https://logs-prod-<숫자>.grafana.net/loki/api/v1/push(포털 호스트 + 경로)'
      logs_username = '10진 숫자'
      traces_url = 'https://otlp-gateway-prod-<지역>.grafana.net/otlp(/v1/traces 없이)'
      traces_username = '10진 숫자'
      token = 'glc_ 로 시작하는 Access Policy 토큰(base64 글자 · 32자 넘게)' }
    $vals = [ordered]@{}
    foreach ($k in $keys) {
      $v = ([string](& $readSecret "$k — Grafana Cloud 값(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)")).Trim()
      if ($v.Length -eq 0) { $v = $null; Write-Host "STOP $k 빈 입력 — 중단(Vault 호출 0 · 쓰기 0)"; $end = "w1gc=STOP input-empty($k)"; return }
      if ($v.StartsWith('hvs.', [StringComparison]::Ordinal)) { $v = $null; Write-Host "STOP $k 자리에 Vault 토큰(hvs.)을 붙여 넣었다 — 비밀번호 관리자 항목을 잘못 골랐다(값 미출력 · Vault 호출 0 · 쓰기 0). 클립보드 기록이 꺼져 있는지 다시 보고 처음부터"; $end = "w1gc=STOP vault-token-pasted($k)"; return }
      if ($v.StartsWith('glsa_', [StringComparison]::Ordinal)) { $v = $null; Write-Host "STOP $k 자리에 Grafana 서비스 계정 토큰(glsa_ — T099 Admin 토큰 등)을 붙여 넣었다 — 이 경로는 ESO 가 읽는다(glsa_ 는 kv/platform/grafana-cloud/iac 몫 · 값 미출력 · Vault 호출 0 · 쓰기 0)"; $end = "w1gc=STOP sa-token($k)"; return }
      if ($v -cnotmatch '\A[\x21-\x7E]{1,1024}\z') { $v = $null; Write-Host "STOP $k 값에 공백 · 제어 문자 · ASCII 밖 글자(BOM · 전각 · 보이지 않는 글자)가 있거나 1024자를 넘는다(값 미출력 · Vault 호출 0 · 쓰기 0)"; $end = "w1gc=STOP charset($k)"; return }
      if ($v -cnotmatch $shape[$k]) { $v = $null; Write-Host "STOP $k 값이 꼴 「$($hint[$k])」 이 아니다 — 다른 칸의 값을 붙였거나 포털 값에 경로를 맞추지 않았다(값 미출력 · Vault 호출 0 · 쓰기 0)"; $end = "w1gc=STOP shape($k)"; return }
      foreach ($pk in @($vals.Keys)) {
        if (& $eq $vals[$pk] $v) { $v = $null; Write-Host "STOP $k 값이 $pk 와 같다 — 같은 클립보드를 두 번 붙여 넣었다(값 미출력 · Vault 호출 0 · 쓰기 0)"; $end = "w1gc=STOP duplicate($pk,$k)"; return } }
      $vals[$k] = $v
      $v = $null
      Write-Host "OK   $k — 꼴 확인(값 미출력)" }
    Write-Host 'OK   값 7 — 꼴 · 서로 다름 확인(값 미출력 · 여기까지 Vault 호출 0)'
    # ---------- 4) Vault 도달 · 신원(토큰 없이 — 값 단계 뒤) ----------
    $stage = 'vault'
    $ver = @(vault version 2>$null)
    $global:LASTEXITCODE = 0
    $verLine = '(버전 출력 없음)'
    if ($ver.Count -gt 0) { $verLine = & $clean ([string]$ver[0]).Trim() }
    Write-Host "INFO vault CLI: $verLine · $([string]$vcs[0].CommandType) $(& $tilde $vcs[0].Source) — 쓰기 = kv put -cas=0 한 번뿐(absent 일 때)"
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
    if ($ini -isnot [bool] -or $sea -isnot [bool]) { Write-Host "WAIT Vault 에 닿지 않았거나 status 응답을 해석하지 못했다(exit=$rc) — 창 C port-forward 를 확인하고 다시 돌린다(root 토큰은 아직 묻지 않았다 · 쓰기 0)"; $end = 'w1gc=WAIT vault-unreachable'; return }
    if (-not $ini) { Write-Host 'STOP Vault 미초기화 — vault-unseal.md 확인(root 토큰은 아직 묻지 않았다 · 쓰기 0)'; $end = 'w1gc=STOP vault-uninitialized'; return }
    if ($sea) { Write-Host 'STOP Vault sealed — vault-unseal.md §1 · §2 확인(root 토큰은 아직 묻지 않았다 · 쓰기 0)'; $end = 'w1gc=STOP vault-sealed'; return }
    if ($rc -ne 0) { Write-Host "STOP vault status 가 unsealed 인데 exit=$rc — 판단 불가(root 토큰은 아직 묻지 않았다 · 쓰기 0)"; $end = 'w1gc=STOP vault-status'; return }
    $cn = [string](& $prop $st 'cluster_name')
    if (-not (& $eq $cn $clusterName)) { Write-Host "STOP Vault cluster_name = $(if ($cn.Length -gt 0) { & $clean $cn } else { '(없음)' }) — 기대 $clusterName(이 클러스터의 Vault 가 아니다 — 창 C 의 kubeconfig · 컨텍스트를 확인하고 사용자에게 보고 · root 토큰은 아직 묻지 않았다 · 쓰기 0)"; $end = 'w1gc=STOP vault-identity'; return }
    Write-Host "OK   Vault 도달 · 초기화됨 · unsealed · cluster_name = $clusterName(seal type=$(& $clean (& $prop $st 'type')) · server $(& $clean (& $prop $st 'version')))"
    # ---------- 5) root 토큰(정지점 — 보안 입력) ----------
    $stage = 'root-token'
    $tok = ([string](& $readSecret 'root 토큰(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)')).Trim()
    if ($tok.Length -eq 0) { $tok = $null; Write-Host 'STOP 빈 입력 — 중단(아무것도 쓰지 않았다)'; $end = 'w1gc=STOP input-empty(root-token)'; return }
    if ($tok -cnotmatch '\Ahvs\.[\x21-\x7E]+\z') { $tok = $null; Write-Host 'STOP 입력이 Vault 토큰 꼴(hvs. 로 시작하는 공백 없는 ASCII)이 아니다 — 다른 항목(Grafana 값일 수 있다)을 붙여 넣었다. Vault 로 보내지 않았다 · 아무것도 쓰지 않았다'; $end = 'w1gc=STOP token-form'; return }
    $tokenOwned = $true
    $env:VAULT_TOKEN = $tok
    $tok = $null
    $tl = @(vault token lookup "-format=json" 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $pol = @()
    if ($rc -eq 0) { $pol = @(& $prop (& $prop (& $parseJson $tl) 'data') 'policies') }
    $tl = $null
    if ($rc -ne 0) { Write-Host "STOP root 토큰 확인 실패(token lookup exit=$rc) — 비밀번호 관리자 항목 · 창 C 확인. 아무것도 쓰지 않았다"; $end = 'w1gc=STOP token-lookup'; return }
    if (-not (& $has $pol 'root')) { Write-Host 'STOP 토큰 정책에 root 가 없다 — 이 블록은 root 토큰 전용이다. 아무것도 쓰지 않았다'; $end = 'w1gc=STOP token-not-root'; return }
    Write-Host 'OK   토큰 정책에 root 포함 — 쓰기 보호 판정(읽기 전용)을 시작한다'
    # ---------- 6) 판정(absent 가 아니면 쓰기 0 — present 는 값마다 SHA-256 Ordinal 대조) ----------
    $stage = 'judge'
    $s = & $state $kvPath
    if (& $eq $s.kind 'error') { Write-Host "STOP $kvPath — $($s.why) · 쓰기 0(재시도하지 않는다 · 사람 판정)"; $end = 'w1gc=STOP read-error(metadata)'; return }
    if (& $eq $s.kind 'dead') { Write-Host "STOP $kvPath — $($s.why) · metadata 가 있어 -cas=0 으로 쓸 수 없다 · 쓰기 0(사람 판정 · 되살리거나 지우지 않는다)"; $end = "w1gc=STOP dead(version=$($s.cv))"; return }
    if (& $eq $s.kind 'live') {
      $cur = & $readData $kvPath
      if ($null -eq $cur.dd) { Write-Host "STOP $kvPath — live v$($s.cv) 인데 값을 읽지 못했다($($cur.why)) · 쓰기 0"; $end = 'w1gc=STOP read-error(kv-get)'; return }
      $names = @($cur.dd.PSObject.Properties | ForEach-Object { $_.Name })
      $kc = & $sameSet $names $keys
      $nonStr = @($keys | Where-Object { (& $has $names $_) -and ((& $prop $cur.dd $_) -isnot [string]) })
      if (-not $kc.ok -or $nonStr.Count -gt 0) { $cur = $null; Write-Host "STOP $kvPath — live v$($s.cv) 의 키 셋 · 값 꼴이 기대(일곱 · 모두 문자열)가 아니다(모자람: $(if ($kc.miss.Count) { $kc.miss -join ' · ' } else { '없음' }) · 여분 $($kc.extra)개 · 문자열이 아닌 키 $($nonStr.Count)개 — 여분 이름 · 값 미출력) · 쓰기 0(사람 판정 · 덮어쓰지 않는다)"; $end = 'w1gc=STOP present-unexpected'; return }
      $diff = @($keys | Where-Object { -not (& $eq (& $sha (& $prop $cur.dd $_)) (& $sha $vals[$_])) })
      $cur = $null
      if ($diff.Count -gt 0) { Write-Host "STOP $kvPath — 이미 v$($s.cv) 이 있고 입력한 값과 다르다(다른 키: $($diff -join ' · ') — 값 · 해시 미출력) · 덮어쓰지 않는다(값 교체 = secret-rotation.md 회전 · 사람 판정)"; $end = 'w1gc=STOP present-different'; return }
      Write-Host "SKIP $kvPath — 이미 v$($s.cv) · 키 일곱 · 값마다 SHA-256 이 입력과 같다(값 · 해시 미출력) — 쓰기 0"
      $end = "w1gc=SKIP present-same(version=$($s.cv))"; return }
    Write-Host "PLAN $kvPath — absent → 생성 예정(-cas=0 · JSON stdin · 키 일곱 — 값은 화면에 나오지 않는다)"
    # ---------- 7) 쓰기 확인(정지점 — 경로 · 키 이름만) ----------
    $stage = 'seed'
    if (-not (& $stopWord "쓰기 확인: $kvPath 를 -cas=0 으로 한 번 쓴다(키 일곱 · 그 사이 누가 만들었으면 거부 — 덮어쓰기 없음)" 'seed')) { Write-Host 'STOP 정지점에서 중단 — kv 쓰기 0건'; $end = 'w1gc=STOP aborted(seed)'; return }
    # ---------- 8) 쓰기(-cas=0 · JSON stdin — argv 에 값 0 · 이 요청만 vault CLI 재전송 0) → 비 0 이면 CAS 문구가 있어도 먼저 값 없이 재판정(stderr 는 화면에 내지 않고 CAS 문구만 본다) ----------
    #   vault CLI 는 실패한 요청을 기본으로 다시 보낸다(VAULT_MAX_RETRIES 기본 2 — 5xx · 연결 끊김 · 타임아웃): 첫 요청이 기록된 뒤 응답만 잃으면 다시 보낸 요청이 CAS 에 걸린다 —
    #   그래서 put 한 번만 VAULT_MAX_RETRIES=0 으로 끄고(읽기는 CLI 기본 그대로) · CAS 거부여도 되읽기로 이 실행의 값인지 가른다(리뷰 2026-12-16 · t080 W 의 재판정 꼴)
    $stage = 'put'
    $want = [ordered]@{}
    foreach ($k in $keys) { $want[$k] = & $sha $vals[$k] }
    $json = $vals | ConvertTo-Json -Compress
    $retryOwned = $true
    $env:VAULT_MAX_RETRIES = '0'
    $po = @($json | vault kv put "-cas=0" $kvPath - 2>&1)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    Remove-Item Env:VAULT_MAX_RETRIES -ErrorAction SilentlyContinue
    $retryOwned = $false
    $json = $null
    $casHit = @($po | Where-Object { ($_ -is [System.Management.Automation.ErrorRecord]) -and ([string]$_).Contains('check-and-set parameter did not match') }).Count -gt 0
    $po = $null
    $lost = $false
    if ($rc -ne 0) {
      $m = & $state $kvPath
      $isV1 = (& $eq $m.kind 'live') -and $m.cv -eq 1
      if ($casHit -and -not $isV1) { Write-Host "STOP put 이 CAS 로 거부됐고(exit=$rc) 재판정이 $($m.kind)(current_version=$($m.cv)) 이다 — 이 실행의 값인지 확인할 수 없다 · 덮어쓰지 않았다 · 다시 쓰지 않는다(지우지 말고 사람 판정 — 런북 §4 T098 실패 표)"; $end = 'w1gc=STOP cas-rejected'; return }
      if (& $eq $m.kind 'absent') { Write-Host "FAIL put 이 거부됐다(exit=$rc) · 재판정 metadata 없음 = 쓰지 않았다 — 원인(권한 · 연결)을 확인한 뒤 다시 돌려도 된다"; $end = 'w1gc=FAIL put-rejected(not-written)'; return }
      if (-not $isV1) { Write-Host "STOP put exit=$rc · 재판정 $($m.kind)(current_version=$($m.cv)) — 결과 미확인(지우지 말고 블록 R 로 본다 · 다시 쓰지 않는다 · 사람 판정)"; $end = 'w1gc=STOP unconfirmed'; return }
      $lost = $true
      Write-Host "INFO put exit=$rc$(if ($casHit) { ' · CAS 거부' }) · 재판정 live v1 — 되읽기로 이 실행의 값인지 가른다" }
    # ---------- 9) 되읽기(키 일곱 정확 · 값마다 SHA-256 Ordinal · metadata.version = 1) ----------
    $stage = 'readback'
    $rb = & $readData $kvPath
    if ($null -eq $rb.dd) {
      if ($rb.rc -ne 0) { Write-Host "STOP 되읽기 실패(exit=$($rb.rc)) — 기록 여부 미확인(지우지 말고 블록 R 로 본다 · 다시 쓰지 않는다)" }
      else { Write-Host 'STOP 되읽기 응답을 해석하지 못했다(원문 미출력) — 블록 R 로 본다(지우지 않는다 · 다시 쓰지 않는다)' }
      $rb = $null; $end = 'w1gc=STOP readback-unread'; return }
    $rk = & $sameSet @($rb.dd.PSObject.Properties | ForEach-Object { $_.Name }) $keys
    $badHash = @()
    if ($rk.ok) { foreach ($k in $keys) { $bv = & $prop $rb.dd $k; if ($bv -isnot [string] -or -not (& $eq (& $sha $bv) $want[$k])) { $badHash += $k } } }
    $vno = $rb.ver
    $rb = $null
    $bv = $null
    $want = $null
    $mismatch = (-not $rk.ok) -or $badHash.Count -gt 0 -or [string]$vno -cne '1'
    if ($casHit -and $mismatch) { Write-Host 'STOP put 이 CAS 로 거부됐고 재판정 v1 의 값이 이 실행의 값과 다르다 = 판정과 쓰기 사이에 다른 기록자(값 · 해시 미출력) — 덮어쓰지 않았다 · 다시 쓰지 않는다(지우지 말고 사용자에게 보고 · 사람 판정)'; $end = 'w1gc=STOP cas-rejected'; return }
    if ($casHit) { Write-Host 'STOP put 이 CAS 로 거부됐지만 v1 은 이 실행의 값이다(키 일곱 · 값마다 SHA-256 일치 · v1 — 값 · 해시 미출력): 기록된 첫 요청의 응답이 끊긴 뒤 같은 요청이 다시 가서 CAS 에 걸린 것으로 보인다 · 덮어쓰기 0. 다음 = 이 W 를 새 창 D 에서 다시 돌려 w1gc=SKIP present-same(version=1) 을 받은 뒤 블록 R'; $end = 'w1gc=STOP cas-rejected(own-values)'; return }
    if ($lost -and $mismatch) { Write-Host 'STOP put 응답 유실 뒤 재판정 v1 의 값이 이 실행의 값과 다르다 = 다른 기록자(경합 · 값 · 해시 미출력) — 덮어쓰지 않았다'; $end = 'w1gc=STOP race'; return }
    if (-not $rk.ok) { Write-Host "STOP 되읽기 키 셋이 일곱이 아니다(모자람 $($rk.miss.Count) · 여분 $($rk.extra) — 이름 · 값 미출력 · 지우지 않는다 · 다시 쓰지 않는다)"; $end = 'w1gc=STOP readback(keys)'; return }
    if ($badHash.Count -gt 0) { Write-Host "STOP 되읽기 해시 불일치($($badHash -join ' · ') — 값 · 해시 미출력 · 지우지 않는다 · 다시 쓰지 않는다)"; $end = 'w1gc=STOP readback(hash)'; return }
    if ([string]$vno -cne '1') { Write-Host "STOP 되읽기 metadata.version 이 1 이 아니다($(& $clean $vno) — 지우지 않는다 · 다시 쓰지 않는다)"; $end = 'w1gc=STOP readback(version)'; return }
    Write-Host "OK   $kvPath v1 — 키 일곱 정확 · 값마다 SHA-256 일치(값 · 해시 미출력)$(if ($lost) { ' · put 응답 유실 뒤 되읽기로 이 실행의 값임을 확인' })"
    $end = 'w1gc=PASS kv/platform/grafana-cloud v1 keys=7 readback=match'
    if ($lost) { $end += ' (response-lost — readback)' } }
  finally {
    if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }
    if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }
    if ($retryOwned) { Remove-Item Env:VAULT_MAX_RETRIES -ErrorAction SilentlyContinue }
    $vals = $null
    Remove-Variable v, vals, json, want, rb, bv, cur, po, tok, tl, pol, st, so, s, kc, rk, m, names, nonStr, diff, pre, bad, ver, verLine, cn -ErrorAction SilentlyContinue
    try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (Test-Path "$HOME/.vault-token") { Write-Warning '~/.vault-token 이 생겼다 — 즉시 지우고 원인 확인' }
    Write-Host '창 종료 체크리스트(런북 bootstrap.md §4 T098 · 창 D): 이 창을 닫는다 · 다음 = 끝 줄에 따라(PASS · SKIP 이면 블록 R 을 새 창 D 에서 · 그 밖이면 바로 위 STOP 안내와 런북 §4 T098 실패 표 — 창 C port-forward 는 그대로) · 끝 줄을 컨트롤러에게 붙인다'
    if (-not $end) { $end = "w1gc=STOP error($stage)" }
    Write-Host $end
  }
}
