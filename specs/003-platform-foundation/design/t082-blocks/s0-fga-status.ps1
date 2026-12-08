& {
  # OpenFGA 계획 판정 · 입력 순서와 재실행 조건은 같은 디렉터리 README에 있다.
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
    # ① 자격을 읽기 전에 실행 파일 세 개를 확인한다. jq · bash 판 조회도 빈 환경에서 한다.
    $fgaExeSha = '3b1afae6e16fe3cb4e1ea4f818adce0d63e44bdbe13bf315c02e74e64102349c'
    function Test-FgaExecutables {
      $paths = @($env:JT_FGA_BIN, $env:JT_JQ_BIN, $env:JT_BASH)
      try {
        foreach ($path in $paths) {
          if ($path -cnotmatch '\A[A-Za-z]:[\\/]') { return 'exe-path' }
          $normalized = [IO.Path]::GetFullPath($path)
          if (-not [string]::Equals($normalized, $path.Replace('/','\'), [StringComparison]::OrdinalIgnoreCase) -or
              -not (Test-Path -LiteralPath $path -PathType Leaf)) { return 'exe-path' }
        }
      } catch { return 'exe-path' }
      try {
        $fgaHash = (Get-FileHash -LiteralPath $env:JT_FGA_BIN -Algorithm SHA256).Hash
        if (-not [string]::Equals($fgaHash, $fgaExeSha, [StringComparison]::OrdinalIgnoreCase)) { return 'fga-hash' }
        foreach ($name in @('jq','bash')) {
          $path = if ($name -eq 'jq') { $env:JT_JQ_BIN } else { $env:JT_BASH }
          $digest = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
          if ($digest -cnotmatch '\A[0-9A-Fa-f]{64}\z') { return 'exe-hash' }
          $probe = Invoke-FgaScript "$name-version" ''
          if ($probe.Stop) { return $probe.Stop }
          $pattern = if ($name -eq 'jq') { '\Ajq-([0-9]+(?:\.[0-9]+){1,3})(?:[-+][0-9a-zA-Z.-]+)?\z' } else { '\AGNU bash, version ([0-9]+(?:\.[0-9]+){1,3})(?:\(|\s|\z)' }
          if ($probe.ExitCode -ne 0 -or $probe.Lines.Count -eq 0 -or $probe.Lines[0] -cnotmatch $pattern) { return 'exe-version' }
          Write-Host "INFO $name version=$($Matches[1]) sha256=$($digest.ToLowerInvariant())"
        }
        return ''
      } catch { return 'exe-binding' }
    }
    # ② 같은 서비스 이름의 접두사나 다른 포트 매핑이 통과하지 않도록 실제 인자 단위로 본다.
    function Test-FgaPort {
      $port = [string]$env:JT_FGA_PF_PORT
      if ($port -cnotmatch '\A[1-9][0-9]{0,4}\z' -or [int]$port -gt 65535) { return 'port-number' }
      try {
        $listeners = @(Get-NetTCPConnection -LocalAddress 127.0.0.1 -LocalPort ([int]$port) -State Listen -ErrorAction Stop)
        if ($listeners.Count -ne 1) { return 'port-owner' }
        $owner = [int]$listeners[0].OwningProcess
        if ($owner -lt 1) { return 'port-owner' }
        $processes = @(Get-CimInstance Win32_Process -Filter "ProcessId = $owner" -ErrorAction Stop)
        if ($processes.Count -ne 1 -or [int]$processes[0].ProcessId -ne $owner -or
            -not [string]::Equals($processes[0].Name, 'kubectl.exe', [StringComparison]::OrdinalIgnoreCase)) { return 'port-owner' }
        # 맨 앞의 실행 파일 경로만 따옴표와 공백을 허용한다. 나머지는 창 C의 고정 명령이다.
        $cmd = [string]$processes[0].CommandLine
        if ($cmd -cnotmatch '\A\s*(?:"[^"]+"|[^\s"]+)\s+(?<flags>[^"\r\n]+?)\s*\z') { return 'port-command' }
        $words = @($Matches.flags -split '\s+')
        $operands = @()
        $namespaces = 0
        $addresses = 0
        for ($i=0; $i -lt $words.Count; $i++) {
          if ($words[$i] -cin @('-n','--namespace')) {
            if (++$i -ge $words.Count -or $words[$i] -cne 'identity') { return 'port-command' }
            $namespaces++
          } elseif ($words[$i] -ceq '--address') {
            if (++$i -ge $words.Count -or $words[$i] -cne '127.0.0.1') { return 'port-command' }
            $addresses++
          } else { $operands += $words[$i] }
        }
        if ($namespaces -ne 1 -or $addresses -ne 1 -or
            ($operands -join ' ') -cne "port-forward svc/openfga $($port):8080") { return 'port-command' }
        return ''
      } catch { return 'port-owner' }
    }
    # Git Bash의 exec로 부모 PID 사슬이 끊긴 경우에도 결속한 실행 파일과 시작 시각을 함께 확인한다.
    function Stop-FgaOrphans($usrBin, $startedAt) {
      $paths = @($env:JT_FGA_BIN.Replace('/','\'), (Join-Path $usrBin 'timeout.exe').Replace('/','\'))
      $found = $false
      foreach ($candidate in (Get-CimInstance Win32_Process -Property ProcessId,ExecutablePath,CreationDate -ErrorAction Stop)) {
        if (-not $candidate.ExecutablePath -or -not $candidate.CreationDate -or
            $candidate.ExecutablePath.Replace('/','\') -inotin $paths -or
            $candidate.CreationDate.ToUniversalTime() -lt $startedAt) { continue }
        $found = $true
        # 스냅숏 뒤 PID가 재사용될 수 있다. 열린 핸들을 유지한 채 경로와 시각을 확인하고 같은 객체를 종료한다.
        $p = $null
        try {
          $p = Get-Process -Id $candidate.ProcessId -ErrorAction Stop
          $handle = $p.SafeHandle
          if ($null -eq $handle -or $handle.IsInvalid -or $handle.IsClosed) { continue }
          $path = $p.Path
          $start = $p.StartTime
          if ($path -cnotmatch '\A[A-Za-z]:[\\/]' -or -not $start -or $start.ToUniversalTime() -lt $startedAt) { continue }
          $fullPath = [IO.Path]::GetFullPath($path)
          if ([string]::Equals($fullPath,$paths[0],[StringComparison]::OrdinalIgnoreCase) -or
              [string]::Equals($fullPath,$paths[1],[StringComparison]::OrdinalIgnoreCase)) {
            Stop-Process -InputObject $p -Force -ErrorAction Stop
          }
        } catch { continue }
        finally { if ($null -ne $p) { $p.Dispose() } }
      }
      return $found
    }
    # ③ 함수 바깥에는 자식 실행 자리가 없다. 매 호출마다 새 폴더를 만들어 홈과 작업 위치를 격리한다.
    function Invoke-FgaScript([string]$mode, [string]$preshared) {
      $result = [pscustomobject]@{ ExitCode=-1; Lines=@(); Stop='child-start' }
      $reservation = $null
      $work = $null
      $child = $null
      $info = $null
      $outReader = $errReader = $null
      $started = $false
      $orphanFound = $false
      try {
        if ($null -ne $env:VAULT_TOKEN) { $result.Stop='child-vault-token'; return $result }
        $probe = $mode -cin @('bash-version','jq-version')
        if (-not $probe -and ($preshared -cnotmatch '\A[A-Za-z0-9_-]{43}\z' -or $preshared.StartsWith('PLACEHOLDER-',[StringComparison]::Ordinal))) {
          $result.Stop='preshared-form'; return $result
        }
        $bashBin = Split-Path -Parent $env:JT_BASH
        $parent = Split-Path -Parent $bashBin
        $usrBin = if ((Split-Path -Leaf $parent) -ieq 'usr') { $bashBin } else { Join-Path $parent 'usr/bin' }
        $reservation = New-TemporaryFile
        $homeName = $reservation.Name + '.home'
        if (Test-Path -LiteralPath (Join-Path $reservation.DirectoryName $homeName)) { $result.Stop='child-directory'; return $result }
        $work = $reservation.Directory.CreateSubdirectory($homeName)
        if ($work.Attributes.ToString().Contains('ReparsePoint') -or $work.GetFileSystemInfos().Length -ne 0) {
          $result.Stop='child-directory'; return $result
        }
        $info = [System.Diagnostics.ProcessStartInfo]::new()
        $info.UseShellExecute = $false
        $info.CreateNoWindow = $true
        $info.RedirectStandardOutput = $true
        $info.RedirectStandardError = $true
        $info.FileName = if ($mode -ceq 'jq-version') { $env:JT_JQ_BIN } else { $env:JT_BASH }
        $info.WorkingDirectory = $work.FullName
        $info.Environment.Clear()
        $info.Environment['PATH'] = $usrBin
        $info.Environment['SYSTEMROOT'] = $env:SystemRoot
        $info.Environment['WINDIR'] = $env:WINDIR
        foreach ($key in @('HOME','TEMP','TMP','APPDATA','USERPROFILE')) { $info.Environment[$key] = $work.FullName }
        $info.Environment['MSYSTEM'] = 'MINGW64'
        if ($mode -cne 'jq-version') {
          $info.ArgumentList.Add('--noprofile')
          $info.ArgumentList.Add('--norc')
        }
        if ($probe) { $info.ArgumentList.Add('--version') }
        else {
          $root = $PSScriptRoot
          for ($i=0; $i -lt 4; $i++) { $root = Split-Path -Parent $root }
          $scriptFile = Join-Path $root 'infra/bootstrap/openfga-stores.sh'
          if (-not (Test-Path -LiteralPath $scriptFile -PathType Leaf)) { $result.Stop='child-script'; return $result }
          $info.ArgumentList.Add($scriptFile.Replace('\','/'))
          $info.ArgumentList.Add($mode)
          $info.Environment['JT_FGA_BIN'] = $env:JT_FGA_BIN.Replace('\','/')
          $info.Environment['JT_JQ_BIN'] = $env:JT_JQ_BIN.Replace('\','/')
          $info.Environment['JT_FGA_CALL_TIMEOUT_S'] = '60'
          $info.Environment['FGA_API_URL'] = "http://127.0.0.1:$($env:JT_FGA_PF_PORT)"
          $info.Environment['FGA_API_TOKEN'] = $preshared
        }
        $child = [System.Diagnostics.Process]::new()
        $child.StartInfo = $info
        if ($null -ne $env:VAULT_TOKEN) { $result.Stop='child-vault-token'; return $result }
        $startedAt = [DateTimeOffset]::UtcNow.UtcDateTime
        if (-not $child.Start()) { return $result }
        $started = $true
        # stdout/stderr를 함께 비워 어느 한 파이프의 버퍼로 인한 교착을 피한다.
        $outReader = $child.StandardOutput
        $errReader = $child.StandardError
        $outTask = $outReader.ReadToEndAsync()
        $errTask = $errReader.ReadToEndAsync()
        # openfga-stores.sh: version과 기준 모델 변환 2회 = 3. 두 기존 모델이 모두 다를 때
        # 이름마다 store list, model list/get/transform, write/get/transform = 7. 최대 3 + 2×7 = 17회.
        # 호출마다 60초 + 강제 종료 5초, 준비·정리 30초를 합한 1,135초보다 길게 기다린다.
        $childWaitMs = if ($probe) { 300000 } else { 1140000 }
        if (-not $child.WaitForExit($childWaitMs)) { $result.Stop='child-timeout'; return $result }
        # 부모가 끝나도 자손에게 쓰기 핸들이 남을 수 있다. EOF에도 유한한 기한을 둔다.
        if (-not $outTask.Wait(5000) -or -not $errTask.Wait(5000)) { $result.Stop='child-pipe-timeout'; return $result }
        $stdout = $outTask.GetAwaiter().GetResult()
        $stderr = $errTask.GetAwaiter().GetResult()
        if (-not $probe -and ($stdout.Contains($preshared,[StringComparison]::Ordinal) -or $stderr.Contains($preshared,[StringComparison]::Ordinal))) {
          $result.Stop='child-output-secret'; return $result
        }
        # stderr 원문이나 자식이 고른 오류 문구를 화면에 내지 않는다.
        $result.ExitCode = $child.ExitCode
        $result.Lines = @($stdout.TrimEnd([char]13,[char]10) -split '\r?\n')
        $result.Stop = ''
        return $result
      } catch { return $result }
      finally {
        if ($info) { $info.Environment.Clear() }
        $preshared = $stdout = $stderr = $outTask = $errTask = $null
        if ($child) {
          $sweep = $result.Stop -cin @('child-timeout','child-pipe-timeout')
          try {
            if ($started -and -not $child.HasExited) {
              $sweep = $true
              $child.Kill($true)
              if (-not $child.WaitForExit(5000)) { $result.Stop='child-cleanup' }
            }
          }
          catch { $result.Stop='child-cleanup' }
          finally {
            if ($sweep) {
              try { $orphanFound = Stop-FgaOrphans $usrBin $startedAt }
              catch { $result.Stop='child-cleanup' }
            }
            try { if ($outReader) { $outReader.Dispose() } }
            catch { $result.Stop='child-cleanup' }
            try { if ($errReader) { $errReader.Dispose() } }
            catch { $result.Stop='child-cleanup' }
            $child.Dispose()
          }
        }
        try { if ($work) { $work.Delete($false) } }
        catch { $result.Stop='child-directory-cleanup' }
        try { if ($reservation) { $reservation.Delete() } }
        catch { $result.Stop='child-directory-cleanup' }
        if ($orphanFound) { $result.Stop='child-orphan' }
      }
    }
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
    $mode = [string]$env:JT_S0FGA_MODE
    if ($mode -cnotmatch '\A(?:pre|post)\z') { $end = 's0fga=FAIL arg(JT_S0FGA_MODE)'; return }
    $prefix = "s0fga $mode"
    $stage = 'executables'
    $reason = Test-FgaExecutables
    if ($reason) { $end = "$prefix=STOP $reason"; return }
    $stage = 'port'
    $reason = Test-FgaPort
    if ($reason) { $end = "$prefix=STOP $reason"; return }
    $stage = 'health'
    $netBad = @(Get-ChildItem Env: | Where-Object { $_.Name.EndsWith('_PROXY', [StringComparison]::OrdinalIgnoreCase) -or @('SSLKEYLOGFILE', 'CURL_CA_BUNDLE', 'SSL_CERT_FILE', 'SSL_CERT_DIR') -contains $_.Name })
    if ($netBad.Count -gt 0) { $end = "$prefix=STOP curl-env"; return }
    $curl = @(Get-Command curl.exe -ErrorAction SilentlyContinue)
    if ($curl.Count -eq 0 -or [string]$curl[0].CommandType -cne 'Application') { $end = "$prefix=STOP curl-not-application"; return }
    $url = "http://127.0.0.1:$($env:JT_FGA_PF_PORT)/healthz"
    # 상태 코드는 curl이 본문 뒤에 붙인다. 리디렉션은 따라가지 않는다.
    $healthLines = @(curl.exe -q --noproxy '*' --proto '=http' --max-time 10 --silent --write-out '\nJT_HEALTH_HTTP=%{http_code}\n' $url 2>$null)
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    if ($rc -ne 0) { $end = "$prefix=FAIL health-request"; return }
    if ($healthLines.Count -eq 0 -or $healthLines[-1] -cnotmatch '\AJT_HEALTH_HTTP=([1-5][0-9]{2})\z') {
      $end = "$prefix=FAIL health-response"; return
    }
    $code = $Matches[1]
    if ($code -cnotin '200','500') { $end = "$prefix=FAIL health-http($code)"; return }
    # 배열을 한 원소로 풀거나 필드 이름의 대소문자를 바꾸지 않고 실측 응답과 대조한다.
    $body = ($healthLines | Select-Object -SkipLast 1) -join "`n"
    try { $health = ConvertFrom-Json -InputObject $body -AsHashtable -NoEnumerate -ErrorAction Stop }
    catch { $health = $null }
    if ($code -ceq '500') {
      $end = "$prefix=FAIL health-http(500)"
      if ($health -is [hashtable] -and $health['code'] -is [string] -and
          ((& $eq $health['code'] 'unavailable') -or (& $eq $health['code'] 'deadline_exceeded'))) {
        $end = "$prefix=WAIT health-not-serving"
      }
      return
    }
    if ($health -isnot [hashtable] -or $health['status'] -isnot [string] -or -not (& $eq $health['status'] 'SERVING')) {
      $end = "$prefix=FAIL health-response"; return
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
    # 스크립트가 직접 만드는 진단과 기계 줄만 운영자에게 전달한다.
    $inspectReply = { param($result, [string]$command)
      if ($result.Lines.Count -eq 0) { return $null }
      $last = $result.Lines.Count - 1
      $diagnostics = @()
      if ($result.ExitCode -ne 0) {
        if ($result.Lines[$last] -cne "RESULT: FAIL $command -- see diagnostics") { return $null }
        # CLI stderr에서 온 INFO나 임의 본문을 옮기지 않도록 D7의 고정 문구까지 대조한다.
        $messages = @{
          'config' = 'fga configuration file present'
          'fga-timeout' = 'call timed out'
          'environment' = 'xtrace enabled','ambiguous FGA setting','unexpected environment setting','cannot inspect environment'
          'tools' = 'absolute executable path required','timeout unavailable','invalid jq version','expected fga v0.9.0'
          'input' = 'invalid loopback URL','invalid credential','invalid call timeout'
          'model' = 'cannot locate script','cannot locate repository','cannot locate model','invalid model path','empty canonical DSL','canonical comparison failed'
          'usage' = 'expected status or apply'
        }
        $failure = '-response'
        foreach ($line in $result.Lines) {
          if ($line.Contains($preshared) -or $line -cmatch '[^\x20-\x7e]') { return $null }
          if ($command -cne 'status' -and $line -cmatch '\AINFO changed: (create|write) jt-(dev|prod)\z') {
            $diagnostics += $line
          } elseif ($line -cmatch '\AFAIL (store jt-(?:dev|prod)): (?:[2-9]|[1-9][0-9]{1,9}) stores with the same name -- resolve by hand\z' -or
                    ($line -cmatch '\AFAIL ([a-z-]+): ([ -~]{1,200})\z' -and $messages[$Matches[1]] -ccontains $Matches[2])) {
            $diagnostics += $line
            if ($failure -ceq '-response') { $failure = "($($Matches[1]))" }
          }
        }
        return [pscustomobject]@{Failure=$failure; Diagnostics=$diagnostics}
      }
      if ($result.Lines[$last] -cnotmatch ("\ARESULT: OK " + $command + ' -- [ -~]+\z')) { return $null }
      $stores = @{}
      $models = @{}
      $ids = @()
      $safeLines = @()
      $plan = ''
      $creates = -1
      $writes = -1
      $changes = -1
      for ($i = 0; $i -le $last; $i++) {
        $line = [string]$result.Lines[$i]
        if ($line.Contains($preshared) -or $line -cmatch '[^\x20-\x7e]') { return $null }
        if ($i -eq $last) { break }
        if ($line -cmatch '\ASTORE (jt-dev|jt-prod) ([0-9A-HJKMNP-TV-Z]{26})\z') {
          $name = $Matches[1]
          $id = $Matches[2]
          if ($stores.ContainsKey($name) -or $ids -ccontains $id) { return $null }
          $stores[$name] = $id
          $ids += $id
          $safeLines += $line
        } elseif ($line -cmatch '\AMODEL (jt-dev|jt-prod) (same|written) ([0-9A-HJKMNP-TV-Z]{26})\z') {
          $name = $Matches[1]
          if ($models.ContainsKey($name)) { return $null }
          $models[$name] = $Matches[2]
          $safeLines += $line
        } elseif ($line -cmatch '\APLAN create:([0-2]) write:([0-2])\z') {
          if ($plan) { return $null }
          $creates = [int]$Matches[1]
          $writes = [int]$Matches[2]
          $plan = "create:$creates,write:$writes"
          $safeLines += $line
        } elseif ($line -cmatch '\Achanges this run: ([0-4])\z') {
          if ($changes -ne -1) { return $null }
          $changes = [int]$Matches[1]
        } elseif ($command -cne 'status' -and $line -cmatch '\AINFO changed: (create|write) jt-(dev|prod)\z') {
          $diagnostics += $line
        } elseif ($line -cnotmatch '\A(?:INFO|OK) [ -~]+\z') { return $null }
      }
      if ($changes -lt 0) { return $null }
      if ($command -ceq 'status') {
        if (-not $plan -or $changes -ne 0 -or $creates -gt $writes -or $stores.Count -ne (2 - $creates)) { return $null }
        if ($models.Values -ccontains 'written' -or $models.Count -ne (2 - $writes)) { return $null }
      } elseif ($stores.Count -ne 2 -or $models.Count -ne 2) { return $null }
      foreach ($name in $models.Keys) { if (-not $stores.ContainsKey($name)) { return $null } }
      [pscustomobject]@{ Plan=$plan; Stores=$stores; Changes=$changes; SafeLines=$safeLines; Failure=''; Diagnostics=$diagnostics }
    }
    $stage = 'preshared'
    try {
      $fieldLines = @(vault kv get -field=key kv/platform/openfga/preshared 2>$null)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
    } finally {
      Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue
    }
    if ($rc -ne 0 -or $fieldLines.Count -ne 1) { $end = "$prefix=STOP preshared-read"; return }
    $preshared = [string]$fieldLines[0]
    $fieldLines = $null
    if ($preshared -cnotmatch '\A[A-Za-z0-9_-]{43}\z' -or $preshared.StartsWith('PLACEHOLDER-', [StringComparison]::Ordinal)) {
      $end = "$prefix=STOP preshared-form"; return
    }
    $stage = 'status'
    $reply = Invoke-FgaScript 'status' $preshared
    if ($reply.Stop -ceq 'child-output-secret') { $end = "$prefix=FAIL status-output"; return }
    if ($reply.Stop) { $end = "$prefix=STOP $($reply.Stop)"; return }
    $state = & $inspectReply $reply 'status'
    $reply = $null
    if ($null -eq $state) { $end = "$prefix=FAIL status-response"; return }
    foreach ($line in $state.Diagnostics) { Write-Host $line }
    if ($state.Failure) { $end = "$prefix=FAIL status$($state.Failure)"; return }
    foreach ($line in $state.SafeLines) { Write-Host $line }
    if ($mode -ceq 'post' -and $state.Plan -cne 'create:0,write:0') { $end = "$prefix=FAIL post-plan"; return }
    $end = "$prefix=PASS plan=$($state.Plan)"
    if ($mode -ceq 'post') { $end += ' stores=jt-dev,jt-prod' }
  }
  catch {
    # 외부 예외에는 원문이나 자격 값이 들어갈 수 있다. 단계와 판정만 남긴다.
    $end = "r1=STOP error($stage)"
  }
  finally {
    if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN -ErrorAction SilentlyContinue }
    if ($addrOwned) { Remove-Item Env:VAULT_ADDR -ErrorAction SilentlyContinue }
    Remove-Variable tok, tl, pol, so, st, pre, bad, preshared, fieldLines, reply, state -ErrorAction SilentlyContinue
    try { Set-Clipboard -Value $null } catch { Write-Warning $clipWarn }
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (Test-Path "$HOME/.vault-token") { Write-Warning '~/.vault-token 이 생겼다 — 즉시 지우고 원인 확인' }
    if (-not $end) { $end = "r1=STOP error($stage)" }
    if ($end.StartsWith('r1=', [StringComparison]::Ordinal)) { $end = 's0fga=' + $end.Substring(3) }
    Write-Host $end
  }
}
