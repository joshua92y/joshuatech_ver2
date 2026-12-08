& {
  # 플랫폼 preshared 시드 · 입력 순서와 재실행 조건은 같은 디렉터리 README에 있다.
  Set-PSDebug -Off
  $ErrorActionPreference = 'Stop'
  $WarningPreference = 'Continue'
  $PSNativeCommandUseErrorActionPreference = $false
  $WhatIfPreference = $false
  $ConfirmPreference = 'High'
  $PSDefaultParameterValues = @{}
  Set-StrictMode -Version 3.0
  $vaultAddr = 'http://127.0.0.1:18200'
  $clipWarn = '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 비밀번호 관리자의 클립보드 지우기 또는 Set-Clipboard -Value $null 로 직접 비운다'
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
    $stage = 'module-logging'
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다(아무것도 묻지 않았다)'
      $end = 'r1=STOP pwsh-version'; return }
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
      $end = 'r1=STOP module-logging'; return }
    $stage = 'clipboard'
    $cs = [string](& $clipCheck)
    if ($cs.Length -gt 0) { $end = "r1=STOP $cs"; return }
    # ---------- 2) Vault 전제 · 도달(토큰 없이) ----------
    $stage = 'vault'
    if (Test-Path "$HOME/.vault-token") { Write-Host 'STOP ~/.vault-token 이 있다 — vault login 흔적. 원인을 확인하고 지운 뒤 다시(아무것도 묻지 않았다)'; $end = 'r1=STOP vault-token-file'; return }
    $pre = @(Get-ChildItem Env: | Where-Object { $_.Name.StartsWith('VAULT_', [StringComparison]::OrdinalIgnoreCase) })
    $bad = @($pre | Where-Object { -not ([string]::Equals($_.Name, 'VAULT_ADDR', [StringComparison]::OrdinalIgnoreCase) -and (& $eq $_.Value $vaultAddr)) } | ForEach-Object { $_.Name })
    $pre = $null
    if ($bad.Count -gt 0) { Write-Host "STOP 이 창에 VAULT_* 환경 변수가 이미 있다: $($bad -join ', ') — 블록은 건드리지 않았다. 확인 뒤 새 창에서 다시(VAULT_ADDR=$vaultAddr 만 허용 · 아무것도 묻지 않았다)"; $end = 'r1=STOP vault-env'; return }
    # metadata와 data의 현재 판이 같을 때만 값을 판정한다.
    function Read-FgaEntry([string]$path) {
      $result = @{kind='error'; version=0; data=$null}
      $raw = @(vault kv metadata get -format=json $path 2>&1)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      if ($rc -ne 0) {
        $absent = 'No value found at kv/metadata/' + $path.Substring(3)
        if ($rc -eq 2 -and $raw.Count -eq 1 -and $raw[0] -is [System.Management.Automation.ErrorRecord] -and
            [string]::Equals([string]$raw[0], $absent, [StringComparison]::Ordinal)) { $result.kind='absent' }
        return $result
      }
      $meta = & $prop (& $parseJson $raw) 'data'
      $current = & $prop $meta 'current_version'
      if (($current -isnot [long] -and $current -isnot [int]) -or $current -lt 0) { return $result }
      $result.version = $current
      $versionInfo = & $prop (& $prop $meta 'versions') ([string]$current)
      if ($current -eq 0 -or $null -eq $versionInfo) { $result.kind='dead'; return $result }
      $destroyed = & $prop $versionInfo 'destroyed'
      $deleted = & $prop $versionInfo 'deletion_time'
      if ($destroyed -isnot [bool] -or $deleted -isnot [string]) { return $result }
      if ($destroyed -or $deleted.Length -gt 0) { $result.kind='dead'; return $result }
      $raw = @(vault kv get -format=json $path 2>$null)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      if ($rc -ne 0) { return $result }
      $payload = & $prop (& $parseJson $raw) 'data'
      $readVersion = & $prop (& $prop $payload 'metadata') 'version'
      $data = & $prop $payload 'data'
      if (($readVersion -isnot [long] -and $readVersion -isnot [int]) -or $readVersion -ne $current -or
          $data -isnot [System.Management.Automation.PSCustomObject]) { return $result }
      $result.kind = 'live'
      $result.data = $data
      return $result
    }
    function Test-FgaKeys($data, [string[]]$expected) {
      $names = @($data.PSObject.Properties | ForEach-Object { $_.Name })
      if ($names.Count -ne $expected.Count) { return $false }
      foreach ($name in $expected) { if (-not (& $has $names $name)) { return $false } }
      return $true
    }
    function Test-FgaOwner($data) {
      if (-not (Test-FgaKeys $data @('username','password','url')) -or
          $data.username -isnot [string] -or $data.password -isnot [string] -or $data.password.Length -eq 0 -or
          $data.url -isnot [string] -or -not (& $eq $data.username 'openfga_owner')) { return $false }
      $parts = $data.url.Split([char]'?')
      if ($parts.Length -ne 2) { return $false }
      $hostPattern = 'pg-main-rw', 'data', 'svc' -join '\.'
      if (-not [regex]::IsMatch($parts[0], ('\Apostgresql://openfga_owner:[^\s@/?#]+@' + $hostPattern + ':5432/openfga\z'))) { return $false }
      $query = $parts[1].Split([char]'&')
      return ($query.Length -eq 2 -and (& $has $query 'sslmode=verify-full') -and (& $has $query 'sslrootcert=/etc/pg/ca.crt'))
    }
    function Test-FgaKey($value) {
      return ($value -is [string] -and [regex]::IsMatch($value,'\A[A-Za-z0-9_-]{43}\z') -and
        -not $value.StartsWith('PLACEHOLDER-', [StringComparison]::Ordinal))
    }
    function Get-FgaKeyHash([string]$value) {
      $bytes = [System.Text.Encoding]::UTF8.GetBytes($value)
      try { return [Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($bytes)) }
      finally { [Array]::Clear($bytes, 0, $bytes.Length) }
    }
    function Read-FgaSnapshot([string]$mode) {
      $result = @{reason=''; present=$false}
      $platform = Read-FgaEntry 'kv/platform/openfga/preshared'
      if ($platform.kind -notin 'absent','live') { $result.reason="platform-$($platform.kind)"; return $result }
      if ($platform.kind -eq 'live') {
        if (-not (Test-FgaKeys $platform.data @('key')) -or -not (Test-FgaKey $platform.data.key)) {
          $result.reason='platform-key'; return $result
        }
        $result.present=$true
      } elseif ($mode -eq 'post') { $result.reason='platform-absent'; return $result }
      $owner = Read-FgaEntry 'kv/platform/db/openfga/owner'
      if ($owner.kind -ne 'live' -or -not (Test-FgaOwner $owner.data)) { $result.reason='owner'; return $result }
      $owner = $null
      $stores = @()
      foreach ($realm in 'dev','prod') {
        foreach ($leaf in 'store_id','preshared') {
          $name = if ($leaf -eq 'store_id') { 'store_id' } else { 'key' }
          $entry = Read-FgaEntry "kv/$realm/openfga/$leaf"
          if ($entry.kind -ne 'live' -or -not (Test-FgaKeys $entry.data @($name))) { $result.reason='env-path'; return $result }
          $value = & $prop $entry.data $name
          if ($mode -eq 'pre') {
            if ($entry.version -ne 1 -or $value -isnot [string] -or -not (& $eq $value 'PLACEHOLDER-T044-SENTINEL')) {
              $result.reason='env-sentinel'; return $result
            }
          } elseif ($leaf -eq 'store_id') {
            if ($value -isnot [string] -or -not [regex]::IsMatch($value,'\A[0-9A-HJKMNP-TV-Z]{26}\z')) { $result.reason='env-store'; return $result }
            $stores += $value
          } elseif (-not (Test-FgaKey $value) -or -not (& $eq (Get-FgaKeyHash $value) (Get-FgaKeyHash $platform.data.key))) {
            $result.reason='env-key'; return $result
          }
        }
      }
      if ($mode -eq 'post' -and (& $eq $stores[0] $stores[1])) { $result.reason='store-equal' }
      return $result
    }
    $vcs = @(Get-Command vault -ErrorAction SilentlyContinue)
    if ($vcs.Count -lt 1 -or [string]$vcs[0].CommandType -cne 'Application') { $end = 'r1=STOP vault-cli'; return }
    Write-Host 'INFO Vault CLI 확인 · 루프백 준비 상태 확인'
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
    if ($ini -isnot [bool] -or $sea -isnot [bool]) { Write-Host "WAIT Vault 에 닿지 않았거나 status 응답을 해석하지 못했다(exit=$rc) — 창 C port-forward 를 확인하고 다시 돌린다(root 토큰은 아직 묻지 않았다)"; $end = 'r1=WAIT vault-unreachable'; return }
    if (-not $ini) { Write-Host 'STOP Vault 미초기화 — vault-unseal.md 확인(root 토큰은 아직 묻지 않았다)'; $end = 'r1=STOP vault-uninitialized'; return }
    if ($sea) { Write-Host 'STOP Vault sealed — vault-unseal.md §1 · §2 확인(root 토큰은 아직 묻지 않았다)'; $end = 'r1=STOP vault-sealed'; return }
    if ($rc -ne 0) { Write-Host "STOP vault status 가 unsealed 인데 exit=$rc — 판단 불가(root 토큰은 아직 묻지 않았다)"; $end = 'r1=STOP vault-status'; return }
    Write-Host 'OK   Vault 초기화됨 · unsealed'
    $stage = 'root-token'
    $tok = ([string](& $readSecret 'root 토큰(비밀번호 관리자에서 복사 · 화면에 남지 않음 · 붙여 넣은 직후 클립보드를 비운다 · 빈 입력 = 중단)')).Trim()
    if ($tok.Length -eq 0) { $tok = $null; Write-Host 'STOP 빈 입력 — 중단(아무것도 읽지 않았다)'; $end = 'r1=STOP input-empty(root-token)'; return }
    if ($tok -cnotmatch '\Ahvs\.[\x21-\x7E]+\z') { $tok = $null; Write-Host 'STOP 입력이 Vault 토큰 꼴(hvs. 로 시작하는 공백 없는 ASCII)이 아니다 — 다른 항목을 붙여 넣었다. Vault 로 보내지 않았다'; $end = 'r1=STOP token-form'; return }
    $tokenOwned = $true
    $env:VAULT_TOKEN = $tok
    $tok = $null
    $tl = @(vault token lookup "-format=json" 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    $pol = @()
    if ($rc -eq 0) { $pol = @(& $prop (& $prop (& $parseJson $tl) 'data') 'policies') }
    $tl = $null
    if ($rc -ne 0) { Write-Host "STOP root 토큰 확인 실패(token lookup exit=$rc) — 비밀번호 관리자 항목 · 창 C 확인"; $end = 'r1=STOP token-lookup'; return }
    if (-not (& $has $pol 'root')) { Write-Host 'STOP 토큰 정책에 root 가 없다 — 이 블록은 root 토큰 전용이다'; $end = 'r1=STOP token-not-root'; return }
    $stage = 'pre'
    $snapshot = Read-FgaSnapshot 'pre'
    if ($snapshot.reason) { $end = "w1fga=STOP $($snapshot.reason)"; return }
    if ($snapshot.present) { $end = 'w1fga=SKIP present'; return }
    $path = 'kv/platform/openfga/preshared'
    $stage = 'seed'
    if (-not (& $stopWord "$path v1을 CAS=0으로 한 번 생성한다" 'seed')) {
      $end = 'w1fga=STOP aborted(seed)'; return
    }
    $stage = 'rng'
    $bytes = [Security.Cryptography.RandomNumberGenerator]::GetBytes(32)
    try {
      if ($bytes.Length -ne 32) { $end = 'w1fga=STOP rng'; return }
      $key = [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+','-').Replace('/','_')
    } finally { [Array]::Clear($bytes, 0, $bytes.Length) }
    if (-not (Test-FgaKey $key)) {
      $end = 'w1fga=STOP rng-form'; return
    }
    $expected = Get-FgaKeyHash $key
    $payload = @{key=$key} | ConvertTo-Json -Compress
    $key = $null
    $stage = 'put'
    $null = $payload | vault kv put -cas=0 $path - 2>$null
    $lost = $LASTEXITCODE -ne 0
    $global:LASTEXITCODE = 0
    $payload = $null
    # 응답 유실과 다른 기록자 경합은 같은 조회로 가른다. 쓰기는 재시도하지 않는다.
    $stage = 'readback'
    $observed = Read-FgaEntry $path
    if ($lost -and $observed.kind -ceq 'absent') { $end = 'w1fga=FAIL put-rejected(not-written)'; return }
    if ($observed.kind -cne 'live') { $end = 'w1fga=STOP readback-unconfirmed'; return }
    if ($observed.version -ne 1) {
      $end = if ($lost) { 'w1fga=STOP race' } else { 'w1fga=FAIL readback(version)' }
      return
    }
    if (-not (Test-FgaKeys $observed.data @('key')) -or $observed.data.key -isnot [string]) {
      $end = if ($lost) { 'w1fga=STOP race' } else { 'w1fga=FAIL readback(keys)' }
      return
    }
    if (-not (& $eq (Get-FgaKeyHash $observed.data.key) $expected)) {
      $end = if ($lost) { 'w1fga=STOP race' } else { 'w1fga=FAIL readback(hash)' }
      return
    }
    $end = 'w1fga=PASS kv/platform/openfga/preshared v1 readback=match'
    if ($lost) { $end += ' (response-lost — readback)' }
  }
  catch {
    # 외부 예외에는 원문이나 자격 값이 들어갈 수 있다. 단계와 판정만 남긴다.
    $end = "r1=STOP error($stage)"
  }
  finally {
    if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }
    if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }
    Remove-Variable tok, tl, pol, so, st, pre, bad, snapshot, key, bytes, payload, expected, observed -ErrorAction SilentlyContinue
    try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (Test-Path "$HOME/.vault-token") { Write-Warning '~/.vault-token 이 생겼다 — 즉시 지우고 원인 확인' }
    if (-not $end) { $end = "r1=STOP error($stage)" }
    if ($end.StartsWith('r1=', [StringComparison]::Ordinal)) { $end = 'w1fga=' + $end.Substring(3) }
    Write-Host $end
  }
}
