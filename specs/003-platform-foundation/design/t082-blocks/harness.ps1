[CmdletBinding()]
param([string]$Only = '*')
# T082 운영자 블록 계약을 같은 프로세스의 모의 명령으로 확인한다.
$ErrorActionPreference = 'Stop'
$blockDir = $PSScriptRoot
$files = [ordered]@{
  R = 'r1-fga-kv-judge.ps1'
  W1 = 'w1-fga-preshared-seed.ps1'
  S0 = 's0-fga-status.ps1'
  S1 = 's1-fga-apply.ps1'
  W2 = 'w2-fga-env-copies.ps1'
  V = 'v1-fga-observe.ps1'
}
$cases = [Collections.Generic.List[object]]::new()
function Add-Case ($id, $name, [scriptblock]$body, [switch]$Static) {
  $cases.Add(@{ Id = $id; Name = $name; Body = $body; Static = $Static.IsPresent })
}
function Add-BindingCase ($name, [scriptblock]$body) {
  foreach ($bindingId in 'S0','S1','W2') { Add-Case $bindingId "$name-$bindingId" $body }
}
function Assert-That ($value, $label) {
  if (-not $value) { throw "단언 실패 ($label)" }
}
# 공통 명령 모의는 블록 호출자의 스코프에서만 적용한다.
function Invoke-Block {
  function Get-Command ($Name, $CommandType) {
    if ($Name -eq 'ForEach-Object') {
      return [pscustomobject]@{ PSSnapIn = [pscustomobject]@{ LogPipelineExecutionDetails = $false } }
    }
    if ($Name -in @('vault','kubectl','curl.exe')) {
      return [pscustomobject]@{ Name = $Name; CommandType = 'Application'; Source = $Name }
    }
    throw '허용하지 않은 명령 해석'
  }
  function Import-Module ($Name) {}
  function Get-Module ([string[]]$Name) {
    foreach ($module in $Name) {
      [pscustomobject]@{ Name = $module; LogPipelineExecutionDetails = $false }
    }
  }
  function Get-ItemProperty ($Path) { return @{} }
  function Get-ItemPropertyValue ($LiteralPath, $Name) {
    if ($Name -eq 'AllowClipboardHistory') { return 1 }
    if ($Name -eq 'EnableClipboardHistory') { return $script:ClipboardHistory }
    return 0
  }
  function Read-Host ($Prompt, [switch]$AsSecureString, [switch]$MaskInput) {
    if ($AsSecureString) {
      $script:PromptTrace.Add('secure')
      return ConvertTo-SecureString $script:RootFixture -AsPlainText -Force
    }
    $script:PromptTrace.Add('confirm')
    return $script:Confirmation
  }
  function Set-Clipboard ($Value) {
    if ($null -ne $Value) { $script:Violations.Add('클립보드에 값 쓰기') }
  }
  function Test-Path ($LiteralPath, $PathType) {
    if ($LiteralPath -in @($env:JT_FGA_BIN,$env:JT_JQ_BIN,$env:JT_BASH,$env:KUBECONFIG) -or
        $LiteralPath -match '[/\\]infra[/\\]bootstrap[/\\]openfga-stores\.sh$') { return $true }
    if ($LiteralPath -match '[/\\]\.vault-token$') { return $script:VaultTokenFile }
    if ($LiteralPath -match '[/\\]powershell\.config\.json$') { return $false }
    return Microsoft.PowerShell.Management\Test-Path -LiteralPath $LiteralPath
  }
  function Start-Sleep ($Seconds) {}
  function Remove-Item ($Path, $LiteralPath) {
    $target = if ($LiteralPath) { $LiteralPath } else { $Path }
    if ($target -notin @('Env:VAULT_ADDR','Env:VAULT_TOKEN')) {
      $script:Violations.Add('허용 범위 밖 정리')
      throw '허용 범위 밖 정리'
    }
    [Environment]::SetEnvironmentVariable($target.Substring(4), [NullString]::Value)
  }
  foreach ($shim in 'vault','kubectl','curl.exe','Get-NetTCPConnection','Get-CimInstance','Get-Process','Stop-Process','Get-FileHash','Read-Host','Set-Clipboard') {
    $command = Microsoft.PowerShell.Core\Get-Command -Name $shim -ErrorAction Stop
    Assert-That ($command.CommandType -eq 'Function') "모의 명령 해석 $shim"
  }
  $script:BlockRuns++
  $lines = @(& $block *>&1 | ForEach-Object { $_.ToString() })
  foreach ($needle in @($script:RootFixture,$script:FgaFixtureKey) + @($script:PrivateNeedles)) {
    if ($needle -and ($lines -join [char]10).Contains($needle,[StringComparison]::Ordinal)) {
      throw '모의 비밀이 출력에 나타남'
    }
  }
  Assert-That ($script:Violations.Count -eq 0) '허용 범위 밖 동작'
  if ($case.Id -in @('R','S0','V')) {
    Assert-That (@($script:VaultTrace | Where-Object { $_.verb -eq 'put' }).Count -eq 0) '판정 중 Vault 쓰기'
  }
  $lines
}
# 메모리 KV v2. 경로·판·토큰 유무만 호출 기록에 남긴다.
function New-FgaVaultEntry($data, $version = 1) {
  @{version=$version; data=$data; destroyed=$false; deleted=''}
}
function New-SyntheticValue([string]$Role) {
  "t082-synthetic-$Role"
}
function Reset-FgaVault {
  $script:FgaKV = @{}
  $script:VaultFault = @{}
  $script:VaultTrace = [Collections.Generic.List[object]]::new()
  $script:VaultCalls = [Collections.Generic.List[string]]::new()
  $script:FgaFixtureKey = 't082-synthetic-preshared'.PadRight(43, 'x')
  $script:platformPath = 'kv/platform/openfga/preshared'
  $script:ownerPath = 'kv/platform/db/openfga/owner'
  $script:sentinel = 'PLACEHOLDER-T044-SENTINEL'
  $ownerHost = 'pg-main-rw', 'data', 'svc' -join '.'
  $script:FgaKV[$script:ownerPath] = New-FgaVaultEntry @{
    username='openfga_owner'; password=(New-SyntheticValue 'db')
    url="postgresql://openfga_owner:t082-synthetic-db@${ownerHost}:5432/openfga?sslmode=verify-full&sslrootcert=/etc/pg/ca.crt"
  }
  foreach ($realm in 'dev','prod') {
    $script:FgaKV["kv/$realm/openfga/store_id"] = New-FgaVaultEntry @{store_id=$script:sentinel}
    $script:FgaKV["kv/$realm/openfga/preshared"] = New-FgaVaultEntry @{key=$script:sentinel}
  }
}
function Set-FgaVaultPresent {
  $FgaKV[$platformPath] = New-FgaVaultEntry @{key=$FgaFixtureKey}
}
function Set-FgaVaultPost {
  Set-FgaVaultPresent
  foreach ($realm in 'dev','prod') {
    $digit = if ($realm -eq 'dev') { '1' } else { '2' }
    $FgaKV["kv/$realm/openfga/store_id"] = New-FgaVaultEntry @{store_id=('0' * 25 + $digit)} 2
    $FgaKV["kv/$realm/openfga/preshared"] = New-FgaVaultEntry @{key=$FgaFixtureKey} 2
  }
}
function vault {
  $global:LASTEXITCODE = 0
  $argv = @($args)
  $VaultCalls.Add([string]$argv[0])
  $cmd = $argv -join ' '
  if ($cmd -ceq 'version') { return 'Vault t082-synthetic-version' }
  if ($cmd -ceq 'status -format=json') {
    if ($VaultFault['status'] -eq 'exception') { throw 't082-synthetic-native-error' }
    if ($VaultFault['status'] -eq 'unreachable') { $global:LASTEXITCODE = 1; return }
    return '{"initialized":true,"sealed":false,"version":"t082-synthetic-version"}'
  }
  if ($cmd -ceq 'token lookup -format=json' -and $env:VAULT_TOKEN) { return '{"data":{"policies":["root"]}}' }
  if ($argv.Count -lt 4 -or $argv[0] -cne 'kv' -or -not $env:VAULT_TOKEN) {
    $global:LASTEXITCODE = 97; throw '모의 Vault가 예상하지 않은 호출을 거부했다'
  }
  $verb = [string]$argv[1]
  $path = [string]$argv[-1]
  $cas = -1
  if ($verb -ceq 'put') {
    if ($argv.Count -ne 5 -or $path -cne '-' -or $argv[2] -cnotmatch '\A-cas=([0-9]+)\z') {
      $global:LASTEXITCODE = 97; throw '모의 KV는 CAS + JSON stdin 쓰기만 받는다'
    }
    $cas = [int]$Matches[1]
    $path = [string]$argv[3]
  } elseif ($verb -ceq 'metadata') {
    if ($cmd -cne "kv metadata get -format=json $path") { throw '모의 metadata 인자 오류' }
  } elseif ($verb -ceq 'get') {
    if ($cmd -ceq "kv get -field=key $path") { $verb = 'field' }
    elseif ($cmd -cne "kv get -format=json $path") { throw '모의 get 인자 오류' }
  } else { throw '모의 KV에서 허용하지 않은 동사' }
  $entry = $FgaKV[$path]
  $version = if ($verb -ceq 'put') { $cas } elseif ($entry) { $entry.version } else { 0 }
  $VaultTrace.Add(@{verb=$verb;path=$path;version=$version;token=[bool]$env:VAULT_TOKEN})
  if ($verb -ceq 'put') {
    $data = (@($input) -join '') | ConvertFrom-Json -AsHashtable
    $actual = if ($entry) { $entry.version } else { 0 }
    $fault = if (-not $VaultFault['path'] -or $VaultFault['path'] -ceq $path) { $VaultFault['put'] }
    if ($cas -ne $actual) { $global:LASTEXITCODE=2; return }
    if ($fault -cin 'conflict','mismatch') {
      foreach ($k in @($data.Keys)) {
        $data[$k] = if ($k -ceq 'key') { 't082-synthetic-other'.PadRight(43,'y') } else { '0' * 25 + '9' }
      }
    }
    $newVersion = $cas + 1
    if ($fault -ceq 'wrong-version') { $newVersion++ }
    $FgaKV[$path] = New-FgaVaultEntry $data $newVersion
    if ($entry -and $entry.ContainsKey('created')) { $FgaKV[$path]['created'] = $entry.created }
    if ($fault -cin 'lost','conflict') { $global:LASTEXITCODE=2 }
    return
  }
  if ($VaultFault['read'] -ceq $path) { $global:LASTEXITCODE=2; Write-Error 'permission denied' -ErrorAction Continue; return }
  if (-not $entry) {
    $global:LASTEXITCODE=2
    Write-Error ('No value found at kv/metadata/' + $path.Substring(3)) -ErrorAction Continue
    return
  }
  $created = if ($entry.ContainsKey('created')) { $entry.created } else { '2026-12-08T12:00:00Z' }
  $md = @{version=$entry.version;destroyed=$entry.destroyed;deletion_time=$entry.deleted;created_time=$created}
  if ($verb -ceq 'metadata') {
    return (@{data=@{current_version=$entry.version;versions=@{([string]$entry.version)=$md}}} | ConvertTo-Json -Depth 8 -Compress)
  }
  if ($entry.destroyed -or $entry.deleted) { $global:LASTEXITCODE=2; return }
  if ($verb -ceq 'field') { return $entry.data['key'] }
  @{data=@{data=$entry.data;metadata=$md}} | ConvertTo-Json -Depth 8 -Compress
}
function Reset-FgaBinding {
  $fixture = Join-Path $PSScriptRoot 't082-synthetic tools'
  $env:JT_FGA_BIN = Join-Path $fixture 'fga.exe'
  $env:JT_JQ_BIN = Join-Path $fixture 'jq.exe'
  $env:JT_BASH = Join-Path $fixture 'usr/bin/bash.exe'
  $env:JT_FGA_PF_PORT = '18080'
  $script:FgaHash = '3b1afae6e16fe3cb4e1ea4f818adce0d63e44bdbe13bf315c02e74e64102349c'
  $script:FgaListenerPids = @(82)
  $script:FgaListenerName = 'kubectl.exe'
  $script:FgaCommand = 'kubectl.exe -n identity port-forward --address 127.0.0.1 svc/openfga 18080:8080'
  $script:FgaChildren = [Collections.Generic.Queue[object]]::new()
  $script:FgaStarts = [Collections.Generic.List[object]]::new()
  $script:FgaAfterStart = $null
  $script:FgaLaunchFault = ''
  $script:FgaFaultMode = 'apply'
  $script:FgaOrphanRows = @()
  $script:FgaLiveProcesses = @{}
  $script:FgaReopens = [Collections.Generic.List[int]]::new()
  $script:FgaSweepFault = $false
  $script:FgaSweepKills = [Collections.Generic.List[int]]::new()
  $script:FgaSweeps = 0
  $script:FgaMainWait = 0
  $script:FgaKills = 0
  $script:FgaDrainWaits = 0
  $script:FgaDrainCloses = 0
}
function Get-FileHash {
  [CmdletBinding()] param([string]$LiteralPath, [string]$Algorithm)
  if ($Algorithm -cne 'SHA256') { throw '다른 해시 알고리즘' }
  if ($LiteralPath -ceq $env:JT_FGA_BIN) { return @{Hash=$script:FgaHash} }
  if ($LiteralPath -cin @($env:JT_JQ_BIN, $env:JT_BASH)) { return @{Hash=('0' * 64)} }
  throw '예상 밖 해시 대상'
}
function Get-NetTCPConnection {
  [CmdletBinding()] param($LocalAddress, $LocalPort, $State)
  if ($LocalAddress -cne '127.0.0.1' -or $LocalPort -ne 18080 -or $State -cne 'Listen') { throw '다른 리스너 조회' }
  foreach ($owner in $script:FgaListenerPids) { [pscustomobject]@{ OwningProcess=$owner } }
}
function Get-CimInstance {
  [CmdletBinding()] param([Parameter(Position=0)] $ClassName, $Filter, [string[]]$Property)
  if ($ClassName -ceq 'Win32_Process' -and -not $Filter -and ($Property -join ',') -ceq 'ProcessId,ExecutablePath,CreationDate') {
    $script:FgaSweeps++
    if ($script:FgaSweepFault) { throw 't082-synthetic-cleanup-query-failure' }
    return $script:FgaOrphanRows
  }
  if ($ClassName -cne 'Win32_Process' -or $Filter -cne 'ProcessId = 82') { throw '다른 프로세스 조회' }
  [pscustomobject]@{ Name=$script:FgaListenerName; ProcessId=82; CommandLine=$script:FgaCommand }
}
function New-FgaSweepProcess($id, $path, $startTime) {
  $p = [pscustomobject]@{ Id=$id; FixturePath=$path; StartTime=$startTime; Pinned=$false; Released=$false }
  $p | Add-Member ScriptProperty SafeHandle {
    $this.Pinned = $true
    [pscustomobject]@{ IsInvalid=$false; IsClosed=$false }
  }
  $p | Add-Member ScriptProperty Path {
    if (-not $this.Pinned) { throw '프로세스 핸들 고정 전 경로 확인' }
    $this.FixturePath
  }
  $p | Add-Member ScriptMethod Dispose { $this.Released = $true }
  return $p
}
function Get-Process {
  [CmdletBinding()] param([int]$Id)
  $script:FgaReopens.Add($Id)
  if (-not $script:FgaLiveProcesses.ContainsKey($Id)) { throw '모의 프로세스가 이미 끝남' }
  return $script:FgaLiveProcesses[$Id]
}
function Stop-Process {
  [CmdletBinding()] param([Parameter(Mandatory)]$InputObject, [switch]$Force)
  $Id = $InputObject.Id
  if (-not $Force -or -not [object]::ReferenceEquals($script:FgaLiveProcesses[$Id], $InputObject) -or
      -not $InputObject.Pinned -or $InputObject.Released) {
    $script:Violations.Add('결속 경로·시각 밖 프로세스 정리')
    throw '모의 고아 종료 범위'
  }
  $script:FgaSweepKills.Add($Id)
}
# 프로세스 생성자만 바꾼다. 시작 정보, argv, 환경과 작업 폴더는 실제 블록이 만든 값이다.
function ConvertTo-FgaShimText([string]$source) {
  $ast = [Management.Automation.Language.Parser]::ParseInput($source, [ref]$null, [ref]$null)
  $types = @($ast.FindAll({param($n) $n -is [Management.Automation.Language.TypeExpressionAst] -and
    $n.TypeName.FullName -ieq 'System.Diagnostics.Process'}, $true))
  if ($types.Count -ne 1) { throw '모의 프로세스 생성자 개수' }
  $ctor = $types[0].Parent
  $owner = $ctor
  while ($null -ne $owner -and $owner -isnot [Management.Automation.Language.FunctionDefinitionAst]) { $owner = $owner.Parent }
  if ($null -eq $owner -or $owner.Name -cne 'Invoke-FgaScript' -or
    $ctor.Extent.Text -cne '[System.Diagnostics.Process]::new()') { throw '모의 프로세스 생성 경계' }
  $source.Remove($ctor.Extent.StartOffset, $ctor.Extent.Text.Length).Insert($ctor.Extent.StartOffset, '(New-MockFgaProcess)')
}
# 부모 프로세스가 끝난 뒤 자손이 파이프를 열어 둔 상태. 모의는 실제 시간을 기다리지 않는다.
function New-PendingFgaReader {
  $reader = [pscustomobject]@{}
  $reader | Add-Member ScriptMethod ReadToEndAsync {
    $task = [pscustomobject]@{}
    $task | Add-Member ScriptMethod Wait {
      param([int]$millis)
      if ($millis -le 0 -or $millis -gt 10000) { throw '파이프 대기 시간' }
      $script:FgaDrainWaits++
      return $false
    }
    $task | Add-Member ScriptMethod GetAwaiter { return $this }
    $task | Add-Member ScriptMethod GetResult { throw '완료되지 않은 스트림 동기 읽기' }
    return $task
  }
  $reader | Add-Member ScriptMethod Dispose { $script:FgaDrainCloses++ }
  return $reader
}
function New-MockFgaProcess {
  $mock = [pscustomobject]@{ StartInfo=$null; ExitCode=0; HasExited=$true; StandardOutput=$null; StandardError=$null }
  $mock | Add-Member ScriptMethod Start {
    $info = $this.StartInfo
    $argv = @($info.ArgumentList)
    $mode = $argv[-1]
    $parentVault = Test-Path Env:VAULT_TOKEN
    if ($parentVault) {
      $script:Violations.Add('창 Vault 토큰이 자식 시작 때 남음')
      throw '창 Vault 토큰이 자식 시작 때 남음'
    }
    if ($mode -ceq '--version') {
      if ($info.Environment.ContainsKey('FGA_API_TOKEN')) {
        $script:Violations.Add('판 조회에 preshared 전달')
        throw '판 조회에 preshared 전달'
      }
      $reply = if ($info.FileName -ceq $env:JT_JQ_BIN) { 'jq-1.8.1' } else { 'GNU bash, version 5.2.37(1)-release' }
      $this.StandardOutput = [IO.StringReader]::new($reply)
    } else {
      $homePath = $info.WorkingDirectory
      $token = $info.Environment['FGA_API_TOKEN']
      $record = [pscustomobject]@{
        Mode=$mode; ParentVault=$parentVault; ParentFga=(Test-Path Env:FGA_API_TOKEN); Argv=$argv
        EnvKeys=@($info.Environment.Keys); Exe=$info.FileName; Work=$homePath
        CleanHome=([IO.Directory]::Exists($homePath) -and -not [IO.Directory]::GetFileSystemEntries($homePath).Length)
        TempMatches=($info.Environment['HOME'] -ceq $homePath -and $info.Environment['TEMP'] -ceq $homePath -and
          $info.Environment['TMP'] -ceq $homePath -and $info.Environment['APPDATA'] -ceq $homePath -and
          $info.Environment['USERPROFILE'] -ceq $homePath)
        CallTimeout=$info.Environment['JT_FGA_CALL_TIMEOUT_S']
        TokenInArgv=($null -eq $token -or ($argv -join ' ').Contains([string]$token))
        ChildHasKey=([string]::Equals($token,$script:FgaFixtureKey,[StringComparison]::Ordinal))
        Path=$info.Environment['PATH']; ApiUrl=$info.Environment['FGA_API_URL']
        Fga=$info.Environment['JT_FGA_BIN']; Jq=$info.Environment['JT_JQ_BIN']
      }
      $script:FgaStarts.Add($record)
      if ($mode -ceq $script:FgaFaultMode -and $script:FgaLaunchFault -ceq 'start') { throw 't082-synthetic-start-failure' }
      if ($mode -ceq $script:FgaFaultMode -and $script:FgaLaunchFault -ceq 'timeout') { $this.HasExited=$false }
      if ($record.TokenInArgv -or $record.ParentFga -or -not $record.ChildHasKey) {
        $script:Violations.Add('자식 자격 범위 또는 키가 다름')
      }
      [void]$script:VaultTrace.Add(@{verb=$mode;token=$parentVault})
      if ($script:FgaChildren.Count -eq 0) { throw '자식 모의 응답 없음' }
      $reply = $script:FgaChildren.Dequeue()
      $this.ExitCode = $reply.ExitCode
      $this.StandardOutput = [IO.StringReader]::new(($reply.Lines -join [Environment]::NewLine))
      if ($null -ne $script:FgaAfterStart) { & $script:FgaAfterStart $script:FgaStarts.Count }
    }
    $this.StandardError = [IO.StringReader]::new('')
    if ($mode -ceq $script:FgaFaultMode -and $script:FgaLaunchFault -ceq 'stdout-pending') { $this.StandardOutput = New-PendingFgaReader }
    if ($mode -ceq $script:FgaFaultMode -and $script:FgaLaunchFault -ceq 'stderr-pending') { $this.StandardError = New-PendingFgaReader }
    return $true
  }
  $mock | Add-Member ScriptMethod WaitForExit {
    param([int]$timeout)
    if ($this.StartInfo.ArgumentList[-1] -ceq $script:FgaFaultMode -and $timeout -gt 5000) { $script:FgaMainWait = $timeout }
    return $this.HasExited
  }
  $mock | Add-Member ScriptMethod Kill {
    param([bool]$tree)
    if (-not $tree) { throw '자식 트리 정리 빠짐' }
    $script:FgaKills++
    $this.HasExited=$true
  }
  $mock | Add-Member ScriptMethod Dispose { }
  $mock
}
# V의 API 객체는 이 프로세스의 자료구조뿐이다. 오류·로그의 내용은 결과 화면에 싣지 않는다.
function kubectl {
  $script:Violations.Add('V 사례 밖 kubectl 호출')
  throw 'V 사례 밖 kubectl 호출'
}
function New-VCondition($type, $status) { @{ type = $type; status = $status } }
function New-VOwner($kind, $name) { @{ kind = $kind; name = $name; uid = "uid-$name"; controller = $true } }
function New-VList($items) { @{ items = @($items) } }
function Get-VFixture($ns, $kind, $name) {
  $server = 'sha256:2a1b4ef95f2f27e6d420f11cf14390b4f537e699de8d18b6a07d8b355e11cf02'
  $operator = 'sha256:bb0c5c12c9c70e1c030d7830a492f5dc13d44f6042340b397c7ea589c5b4fd78'
  $fresh = '2030-01-01T11:57:01Z'
  $ready = @(New-VCondition 'Ready' 'True')
  if ($ns -eq 'argocd' -and $kind -eq 'application' -and $name -eq 'platform-openfga') {
    $phase = if ($vCase -eq 'running') { 'Running' } else { 'Succeeded' }
    return @{ status = @{ sync = @{ status = 'Synced' }; health = @{ status = 'Healthy' }; operationState = @{ phase = $phase } } }
  }
  if ($kind -eq 'externalsecret' -and $name -in 'identity-admin-env','openfga-datastore','openfga-preshared') {
    $stamp = if ($vCase -eq 'old-refresh' -and $ns -eq 'jt-prod') { '2030-01-01T11:30:00Z' } else { $fresh }
    return @{ status = @{ conditions = $ready; refreshTime = $stamp } }
  }
  if ($kind -eq 'deployment' -and $name -in 'openfga','openfga-operator','identity-admin','identity-admin-celery') {
    $conditions = @(New-VCondition 'Available' 'True')
    if ($name -eq 'openfga' -and $vCase -eq 'migration-failed') { $conditions += New-VCondition 'MigrationFailed' 'True' }
    return @{ metadata = @{ name = $name; uid = "uid-$name"; generation = 2; annotations = @{ 'openfga.dev/migration-trigger' = '0000000000000001' } }; spec = @{ replicas = 1 }; status = @{ conditions = $conditions; observedGeneration = 2; updatedReplicas = 1; availableReplicas = 1 } }
  }
  if ($kind -eq 'networkpolicy' -and $name -eq 'allow-kube-api') {
    if ($vCase -eq 'no-np') { return $null }; return @{ metadata = @{ name = $name } }
  }
  if ($kind -eq 'configmap' -and $name -eq 'openfga-migration-status') {
    if ($vCase -in 'job9','job11','job11-th','no-objects','not-yet') { return $null }
    $owner = New-VOwner 'Deployment' 'openfga'
    if ($vCase -eq 'foreign-cm') { $owner.uid = 'unrelated-owner' }
    $version = if ($vCase -eq 'version-prefix') { $server.Substring(7) } else { $server }
    $managed = if ($vCase -eq 'label') { 'another-manager' } else { 'openfga-operator' }
    $trigger = if ($vCase -eq 'trigger') { 'outdated' } else { '0000000000000001' }
    return @{ metadata = @{ ownerReferences = @($owner); labels = @{ 'app.kubernetes.io/part-of' = 'openfga'; 'app.kubernetes.io/component' = 'migration'; 'app.kubernetes.io/managed-by' = $managed } }; data = @{ version = $version; trigger = $trigger; migratedAt = $fresh; jobName = 'openfga-migrate' } }
  }
  if ($kind -eq 'job' -and $name -eq 'openfga-migrate') {
    if ($vCase -notin 'job9','job11','job11-th') { return $null }
    $created = if ($vCase -eq 'job9') { '2030-01-01T11:51:00Z' } else { '2030-01-01T11:49:00Z' }
    return @{ metadata = @{ uid = 'uid-openfga-migrate'; creationTimestamp = $created }; status = @{ active = 1; conditions = @() } }
  }
  if ($kind -eq 'event') {
    if ($vCase -in 'job11','job11-th') {
      return New-VList @(@{ involvedObject = @{ kind = 'Job'; uid = 'uid-openfga-migrate' }; reason = 'FailedCreate'; message = 't082-synthetic-hidden-log' })
    }; return New-VList @()
  }
  if ($kind -eq 'configmap' -and $name -eq 'identity-admin-config') {
    $val = if ($vCase -eq 'bad-exempt' -and $ns -eq 'jt-prod') { 'AUTHENTIK_API_TOKEN,OPENFGA_STORE_ID' } else { 'AUTHENTIK_API_TOKEN' }
    return @{ data = @{ JT_PLACEHOLDER_EXEMPT = $val } }
  }
  if ($kind -in 'replicaset','pod') {
    $items = @()
    $deps = if ($ns -eq 'identity') { 'openfga','openfga-operator' } else { 'identity-admin','identity-admin-celery' }
    foreach ($dep in $deps) {
      $rs = "$dep-current"
      $uid = "uid-$rs"
      $devWeb = $dep -eq 'identity-admin' -and $ns -eq 'jt-dev'
      if ($devWeb) {
        $uid = if ($vCase -eq 'baseline-unchanged') { '00000000-0000-4000-8000-000000000001' } else { '00000000-0000-4000-8000-000000000002' }
      }
      if ($kind -eq 'replicaset') {
        $stamp = if ($dep -eq 'identity-admin-celery' -and $vCase -eq 'old-rs') { '2030-01-01T10:10:00Z' } else { $fresh }
        if ($devWeb) {
          if ($vCase -in 'baseline-early','baseline-no-evidence') { $stamp = '2030-01-01T11:43:59Z' }
          if ($vCase -eq 'baseline-same-second') { $stamp = '2030-01-01T11:44:00Z' }
          if ($vCase -eq 'baseline-predates') { $stamp = '2030-01-01T11:40:00Z' }
        }
        $items += @{ metadata = @{ name = $rs; uid = $uid; creationTimestamp = $stamp; ownerReferences = @(New-VOwner 'Deployment' $dep) }; spec = @{ replicas = 1 } }
      } else {
        $pin = if ($dep -eq 'openfga-operator') { $operator } else { $server }
        $imageID = if ($dep -eq 'openfga-operator' -and $vCase -eq 'wrong-image-id') { $server } else { $pin }
        $image = if ($dep -eq 'openfga' -and $vCase -eq 'wrong-spec') { $operator } else { $pin }
        $container = if ($dep -eq 'openfga-operator') { 'operator' } else { $dep }
        $restarts = if ($vCase -eq 'restarts') { 3 } else { 0 }
        $podReady = if ($vCase -eq 'not-ready' -and $dep -eq 'identity-admin' -and $ns -eq 'jt-prod') { 'False' } else { 'True' }
        $rsOwner = New-VOwner 'ReplicaSet' $rs
        $rsOwner.uid = $uid
        $initStatus = @()
        if ($dep -eq 'identity-admin' -and $vCase -ne 'missing-web-init') {
          $initStatus += @{ name = 'startup-check'; restartCount = 0; state = @{ terminated = @{ exitCode = 0 } } }
        }
        $items += @{ metadata = @{ name = "$rs-pod"; uid = "uid-$rs-pod"; creationTimestamp = $fresh; ownerReferences = @($rsOwner) }; spec = @{ containers = @(@{ name = $container; image = "t082-synthetic/workload@$image" }) }; status = @{ conditions = @(New-VCondition 'Ready' $podReady); containerStatuses = @(@{ name = $container; imageID = "t082-synthetic/workload@$imageID"; restartCount = $restarts }); initContainerStatuses = $initStatus } }
      }
    }
    return New-VList $items
  }
  throw "모의에 없는 조회 $kind/$name"
}
function Test-VObservation($caseName, $modeName, $want) {
  $vCase = $caseName
  $env:JT_V1FGA_MODE = $modeName
  $env:JT_V1FGA_SINCE = if ($caseName -in 'not-yet','job9','job11','job11-th') { '2030-01-01T11:50:00Z' } else { '2030-01-01T11:44:00Z' }
  $env:KUBECONFIG = $PSCommandPath
  function Get-Date { [datetime]::Parse('2030-01-01T12:00:00Z', [cultureinfo]::InvariantCulture, 'RoundtripKind') }
  function kubectl {
    $a = @($args); $global:LASTEXITCODE = 0
    if ($a[-1] -ne '--request-timeout=30s') { throw '모의 허용 목록: timeout' }
    if ($a[0] -eq 'auth' -and $a[1] -eq 'whoami') {
      $who = if ($vCase -eq 'wrong-view') { 't082-synthetic-user' } else { 'system:serviceaccount:kube-system:agent-view' }
      return (@{ status = @{ userInfo = @{ username = $who } } } | ConvertTo-Json -Compress -Depth 4)
    }
    if ($a[0] -ne '-n' -or $a[1] -notin 'identity','jt-dev','jt-prod','argocd') { throw '모의 허용 목록: ns' }
    if ($a[2] -eq 'logs' -and $a[4] -eq '-c' -and $a[5] -eq 'startup-check' -and $a[3] -match '^identity-admin-[a-z-]+$') {
      if ($vCase -eq 'bad-log') { 'startup_check: FAIL t082-synthetic-hidden-log' }
      else { 'startup_check: OK' }; return
    }
    if ($a[2] -ne 'get' -or $a -notcontains '-o' -or $a -notcontains 'json') { throw '모의 허용 목록: get' }
    $kind = $a[3]; $name = if ($a[4].StartsWith('-')) { '' } else { $a[4] }
    if ($vCase -eq 'cm-denied' -and $kind -eq 'configmap') { $global:LASTEXITCODE = 1; return }
    if ($vCase -eq 'event-denied' -and $kind -eq 'event') { $global:LASTEXITCODE = 1; return }
    $obj = Get-VFixture $a[1] $kind $name
    if ($null -eq $obj) { if ($a -notcontains '--ignore-not-found') { $global:LASTEXITCODE = 1 }; return }
    $obj | ConvertTo-Json -Depth 14 -Compress
  }
  $savedCulture = [Globalization.CultureInfo]::CurrentCulture
  $savedBaseline = [Environment]::GetEnvironmentVariable('JT_V1FGA_PRE_W2_RS')
  try {
    [Environment]::SetEnvironmentVariable('JT_V1FGA_PRE_W2_RS', [NullString]::Value)
    $row = 'jt-dev/identity-admin=00000000-0000-4000-8000-000000000001'
    if ($caseName.StartsWith('baseline-') -and $caseName -ne 'baseline-no-evidence') {
      $env:JT_V1FGA_PRE_W2_RS = "2030-01-01T11:43:00Z|$row"
      if ($caseName -eq 'baseline-malformed') { $env:JT_V1FGA_PRE_W2_RS += '|unexpected-workload' }
      if ($caseName -eq 'baseline-duplicate') { $env:JT_V1FGA_PRE_W2_RS += "|$row" }
      if ($caseName -eq 'baseline-late') { $env:JT_V1FGA_PRE_W2_RS = "2030-01-01T11:45:00Z|$row" }
    }
    if ($caseName -eq 'job11-th') { [Globalization.CultureInfo]::CurrentCulture = [Globalization.CultureInfo]::GetCultureInfo('th-TH') }
    $lines = @(Invoke-Block)
    Assert-That ($lines.Count -gt 0 -and $lines[-1] -clike "v1fga $modeName $want") 'V 끝 줄'
    if ($caseName -in 'job11','job11-th') { Assert-That (($lines -join ' ') -cmatch 'FailedCreate') 'V 구조화된 원인' }
    if ($caseName -eq 'restarts') { Assert-That (($lines -join ' ') -cmatch 'restarts=3') 'V 재시작 INFO' }
    Assert-That (-not ($lines -cmatch 't082-synthetic-hidden-log')) 'V 원문 비노출'
  } finally {
    [Globalization.CultureInfo]::CurrentCulture = $savedCulture
    [Environment]::SetEnvironmentVariable('JT_V1FGA_PRE_W2_RS', $savedBaseline ?? [NullString]::Value)
  }
}
# T080 하니스의 정적 명령·형 경계와 T082 D8의 결속·고아 정리 예외.
$staticBaseCommands = @(
  'Read-Host', 'Write-Host', 'Write-Warning', 'Set-Clipboard', 'Get-ItemProperty',
  'Get-ItemPropertyValue', 'Test-Path', 'Get-ChildItem', 'Remove-Item', 'Remove-Variable',
  'Get-Command', 'ConvertFrom-Json', 'ConvertFrom-SecureString', 'Where-Object',
  'ForEach-Object', 'Select-Object', 'Sort-Object', 'Set-StrictMode', 'Set-PSDebug',
  'Import-Module', 'Get-Module', 'Get-Content', 'Split-Path', 'Join-Path', 'Start-Sleep', 'vault'
)
$staticTypes = @(
  'string','System.String','Convert','System.Convert','StringComparison','System.StringComparison',
  'object','System.Object','System.Security.Cryptography.SHA256','System.Text.Encoding','Array',
  'System.Array','regex','DateTimeOffset','System.DateTimeOffset','Globalization.CultureInfo',
  'System.Globalization.CultureInfo','Math','System.Math','int','System.Int32','double','long',
  'System.Collections.ArrayList'
)
function Get-BlockInner($tree) {
  if ($null -eq $tree -or $null -eq $tree.EndBlock -or $tree.EndBlock.Statements.Count -ne 1) { return }
  $pipeline = $tree.EndBlock.Statements[0]
  if ($pipeline -isnot [System.Management.Automation.Language.PipelineAst] -or $pipeline.PipelineElements.Count -ne 1) { return }
  $entry = $pipeline.PipelineElements[0]
  if ($entry -is [System.Management.Automation.Language.CommandAst] -and $entry.InvocationOperator -eq 'Ampersand' -and
      $entry.CommandElements.Count -eq 1 -and $entry.CommandElements[0] -is [System.Management.Automation.Language.ScriptBlockExpressionAst]) {
    return $entry.CommandElements[0].ScriptBlock
  }
}
function Get-EnclosingFunction($node) {
  for ($p = $node.Parent; $null -ne $p; $p = $p.Parent) {
    if ($p -is [System.Management.Automation.Language.FunctionDefinitionAst]) { return $p.Name }
  }
  return ''
}
function Get-GuardDigest($statements, [string]$start, [string]$finish) {
  # 양 끝을 문장으로 찾아 그 사이의 원문(공백·주석 포함)을 UTF-8로 해시한다.
  $heads = @($statements | Where-Object { $_.Extent.Text.StartsWith($start, [StringComparison]::Ordinal) })
  if ($heads.Count -ne 1) { return $null }
  $first = $heads[0].Extent
  $tails = @($statements | Where-Object {
    $_.Extent.StartOffset -ge $first.StartOffset -and $_.Extent.Text.StartsWith($finish, [StringComparison]::Ordinal)
  })
  if ($tails.Count -ne 1) { return $null }
  $source = $first.StartScriptPosition.GetFullScript()
  $raw = $source.Substring($first.StartOffset, $tails[0].Extent.EndOffset - $first.StartOffset)
  return [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($raw)))
}
function Get-FgaBindingDigests($statements) {
  $digests = @{}
  foreach ($part in 'fgaExeSha','Test-FgaExecutables','Test-FgaPort','Stop-FgaOrphans','Invoke-FgaScript') {
    $definitions = @($statements | Where-Object {
      if ($part -ceq 'fgaExeSha') {
        $_ -is [Management.Automation.Language.AssignmentStatementAst] -and $_.Left.Extent.Text -ceq '$fgaExeSha'
      } else {
        $_ -is [Management.Automation.Language.FunctionDefinitionAst] -and $_.Name -ceq $part
      }
    })
    if ($definitions.Count -eq 1) {
      $bytes = [Text.Encoding]::UTF8.GetBytes($definitions[0].Extent.Text)
      $digests[$part] = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
    } else {
      $digests[$part] = ''
    }
  }
  $digests
}
function Get-GuardErrors($id, $inner) {
  $reference = if ($id -eq 'V') { 'v1-observe.ps1' } else { 'r1-kv-judge.ps1' }
  $tokens = $null
  $errors = $null
  $canonical = [System.Management.Automation.Language.Parser]::ParseFile(
    (Join-Path $PSScriptRoot "../t080-blocks/$reference"), [ref]$tokens, [ref]$errors)
  if ($errors.Count) { 'copy: T080 원본 파서'; return }
  $original = Get-BlockInner $canonical
  $targetTry = @($inner.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.TryStatementAst] })
  $canonicalTry = @($original.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.TryStatementAst] })
  if ($targetTry.Count -ne 1 -or $canonicalTry.Count -ne 1) { 'copy: 본문 try'; return }
  if ($id -cin 'S0','S1','W2') {
    $targetDigests = Get-FgaBindingDigests $targetTry[0].Body.Statements
    foreach ($peer in 'S0','S1','W2') {
      if ($peer -ceq $id) { continue }
      $peerTree = [Management.Automation.Language.Parser]::ParseFile(
        (Join-Path $blockDir $files[$peer]),[ref]$tokens,[ref]$errors)
      $peerTry = @((Get-BlockInner $peerTree).EndBlock.Statements | Where-Object { $_ -is [Management.Automation.Language.TryStatementAst] })
      if ($errors.Count -or $peerTry.Count -ne 1) { "copy: $peer 결속 원본 구조"; continue }
      $peerDigests = Get-FgaBindingDigests $peerTry[0].Body.Statements
      foreach ($part in $targetDigests.Keys) {
        if (-not $targetDigests[$part] -or $targetDigests[$part] -cne $peerDigests[$part]) { "copy: $part SHA-256" }
      }
    }
  }
  $pairs = @(
    @{ name='session'; head='Set-PSDebug -Off'; tail='Set-StrictMode -Version 3.0'; outer=$true }
    @{ name='pwsh'; head='if ($PSVersionTable.PSVersion.Major'; tail='if ($PSVersionTable.PSVersion.Major' }
    @{ name='module'; head='$mlKeys = @('; tail='if ($mlOn.Count -gt' }
  )
  $helpers = if ($id -eq 'V') { 'eq','has','prop' } else { 'eq','has','prop','parseJson','clean' }
  foreach ($helper in $helpers) {
    $prefix = '$' + $helper + ' = {'
    $pairs += @{ name=$helper; head=$prefix; tail=$prefix }
  }
  if ($id -ne 'V') {
    $pairs += @(
      @{ name='clipCheck'; head='$clipCheck = {'; tail='$clipCheck = {' }
      @{ name='readSecret'; head='$readSecret = {'; tail='$readSecret = {' }
      @{ name='token-file'; head='if (Test-Path "$HOME/.vault-token")'; tail='if (Test-Path "$HOME/.vault-token")' }
      @{ name='vault-env'; head='$pre = @(Get-ChildItem Env:'; tail='if ($bad.Count -gt 0)' }
    )
  }
  foreach ($pair in $pairs) {
    $target = $targetTry[0].Body.Statements
    $ref = $canonicalTry[0].Body.Statements
    if ($pair['outer']) { $target = $inner.EndBlock.Statements; $ref = $original.EndBlock.Statements }
    $digest = Get-GuardDigest $target $pair.head $pair.tail
    if (-not $digest -or $digest -cne (Get-GuardDigest $ref $pair.head $pair.tail)) { "copy: $($pair.name) SHA-256" }
  }
  if ($id -in 'W1','S1','W2') {
    $wordTree = [System.Management.Automation.Language.Parser]::ParseFile(
      (Join-Path $PSScriptRoot '../t080-blocks/w1-kv-seed.ps1'), [ref]$tokens, [ref]$errors)
    $wordTry = @((Get-BlockInner $wordTree).EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.TryStatementAst] })
    $wordDigest = Get-GuardDigest $targetTry[0].Body.Statements '$stopWord = {' '$stopWord = {'
    if ($errors.Count -or $wordTry.Count -ne 1 -or -not $wordDigest -or
        $wordDigest -cne (Get-GuardDigest $wordTry[0].Body.Statements '$stopWord = {' '$stopWord = {')) { 'copy: stopWord SHA-256' }
  }
}
function Test-VReadVector($expression) {
  if ($expression -isnot [System.Management.Automation.Language.ArrayExpressionAst] -or
      $expression.SubExpression.Statements.Count -ne 1) { return $false }
  $statement = $expression.SubExpression.Statements[0]
  if ($statement -isnot [System.Management.Automation.Language.PipelineAst]) { return $false }
  $vector = $statement.GetPureExpression()
  if ($vector -isnot [System.Management.Automation.Language.ArrayLiteralAst]) { return $false }
  $words = $vector.Elements
  $i = 0
  if ($words[0] -is [System.Management.Automation.Language.StringConstantExpressionAst] -and $words[0].Value -ceq '-n') { $i = 2 }
  if ($words.Count -le $i -or $words[$i] -isnot [System.Management.Automation.Language.StringConstantExpressionAst]) { return $false }
  if ($words[$i].Value -cin 'get','logs') { return $true }
  return $words[$i].Value -ceq 'auth' -and $words.Count -gt ($i+1) -and
    $words[$i+1] -is [System.Management.Automation.Language.StringConstantExpressionAst] -and $words[$i+1].Value -ceq 'whoami'
}
function Test-VRequestInput($expression) {
  if ($expression -is [System.Management.Automation.Language.ArrayExpressionAst]) { return Test-VReadVector $expression }
  # $argv의 대입을 따로 검사한다. 이 호출 자리에서는 그 배열 뒤에만 옵션을 붙인다.
  if ($expression -is [System.Management.Automation.Language.ParenExpressionAst]) {
    if ($expression.Pipeline -isnot [System.Management.Automation.Language.PipelineAst]) { return $false }
    $sum = $expression.Pipeline.GetPureExpression()
    if ($sum -isnot [System.Management.Automation.Language.BinaryExpressionAst] -or $sum.Operator -ne 'Plus') { return $false }
    $expression = $sum.Left
  }
  return $expression -is [System.Management.Automation.Language.VariableExpressionAst] -and $expression.VariablePath.UserPath -ceq 'argv'
}
function Get-VAssignmentRoot($target) {
  while ($target -isnot [System.Management.Automation.Language.VariableExpressionAst]) {
    if ($target -is [System.Management.Automation.Language.IndexExpressionAst]) { $target = $target.Target }
    elseif ($target -is [System.Management.Automation.Language.MemberExpressionAst]) { $target = $target.Expression }
    elseif ($target -is [System.Management.Automation.Language.ParenExpressionAst] -and
            $target.Pipeline -is [System.Management.Automation.Language.PipelineAst]) { $target = $target.Pipeline.GetPureExpression() }
    else { return }
  }
  return $target
}
function Get-StaticErrors($id, $ast) {
  if ($null -eq $ast) { 'structure: 파일 없음'; return }
  $inner = Get-BlockInner $ast
  if ($null -eq $inner) { 'structure: 최상위 & { ... }'; return }
  $sourceFile = $ast.Extent.File
  if ($sourceFile) {
    $bytes = [IO.File]::ReadAllBytes($sourceFile)
    try { $raw = [Text.UTF8Encoding]::new($false,$true).GetString($bytes) } catch { 'structure: UTF-8'; return }
    if ($raw.StartsWith([string][char]0xfeff,[StringComparison]::Ordinal) -or $raw.Contains("`r") -or $raw.Contains("`t") -or
        -not $raw.StartsWith("& {`n",[StringComparison]::Ordinal) -or -not $raw.EndsWith("}`n",[StringComparison]::Ordinal)) { 'structure: 파일 바이트·경계' }
  }
  $body = $inner.EndBlock.Statements
  $tries = @($body | Where-Object { $_ -is [System.Management.Automation.Language.TryStatementAst] })
  if ($body.Count -lt 2 -or $body[0].Extent.Text -cne 'Set-PSDebug -Off' -or $tries.Count -ne 1 -or
      -not [object]::ReferenceEquals($tries[0],$body[-1]) -or $null -eq $tries[0].Finally -or
      $tries[0].Finally.Statements.Count -lt 1 -or $tries[0].Finally.Statements[-1].Extent.Text -cne 'Write-Host $end') {
    'structure: 세션 시작·finally 끝 줄'
  }
  Get-GuardErrors $id $inner
  $readOnly = $id -in 'R','S0','V'
  $bind = $id -in 'S0','S1','W2'
  $commands = @($staticBaseCommands)
  if ($id -in 'W1','W2') { $commands += 'ConvertTo-Json' }
  if ($bind) { $commands += 'New-TemporaryFile' }
  if ($id -eq 'S0') { $commands += 'curl.exe' }
  if ($id -eq 'V') {
    $commands = @($commands | Where-Object { $_ -notin 'vault','Set-Clipboard','Read-Host','ConvertFrom-SecureString','Get-ItemPropertyValue' })
    $commands += 'Get-Date','kubectl'
  }
  $localFunctions = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true) | ForEach-Object { $_.Name })
  $assignments = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] }, $true)
  $sbNames = @($assignments | Where-Object {
    $_.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and
      $_.Right -is [System.Management.Automation.Language.CommandExpressionAst] -and
      $_.Right.Expression -is [System.Management.Automation.Language.ScriptBlockExpressionAst]
  } | ForEach-Object { $_.Left.VariablePath.UserPath })
  $sites = @{
    'Get-FileHash'='Test-FgaExecutables'; 'Get-NetTCPConnection'='Test-FgaPort'
    'Get-CimInstance'=@('Test-FgaPort','Stop-FgaOrphans')
    'Get-Process'='Stop-FgaOrphans'; 'Stop-Process'='Stop-FgaOrphans'
  }
  $nodes = $ast.FindAll({ param($n) $true }, $true)
  if ($id -eq 'V') {
    $argvPath = '\A(?:(?:local|script|global|private|variable):)?argv\z'
    $requestDefs = @($assignments | Where-Object {
      $_.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and $_.Left.VariablePath.UserPath -ieq 'request' -and
        $_.Operator -eq 'Equals' -and $_.Right -is [System.Management.Automation.Language.CommandExpressionAst] -and
        $_.Right.Expression -is [System.Management.Automation.Language.ScriptBlockExpressionAst]
    })
    if ($requestDefs.Count -ne 1) { 'judge: kubectl 요청 함수 정의' }
    foreach ($a in $assignments) {
      $root = Get-VAssignmentRoot $a.Left
      if ($null -eq $root -or $root.VariablePath.UserPath -inotmatch $argvPath) { continue }
      if (-not [object]::ReferenceEquals($root,$a.Left)) {
        "judge: L$($a.Extent.StartLineNumber) kubectl 인자 배열 변경"
      } elseif ($a.Operator -ne 'PlusEquals' -and ($a.Operator -ne 'Equals' -or
                $a.Right -isnot [System.Management.Automation.Language.CommandExpressionAst] -or
                -not (Test-VReadVector $a.Right.Expression))) { "judge: L$($a.Extent.StartLineNumber) kubectl 인자 배열" }
    }
  }
  $starts = 0
  $reads = 0
  $debugCommands = 0
  foreach ($n in $nodes) {
    $ln = $n.Extent.StartLineNumber
    if ($id -eq 'V' -and $n -is [System.Management.Automation.Language.VariableExpressionAst]) {
      if ($n.VariablePath.UserPath -imatch '\A(?:(?:local|script|global|private|variable):)?request\z') {
        $definition = $requestDefs.Count -eq 1 -and [object]::ReferenceEquals($n,$requestDefs[0].Left)
        $call = $n.VariablePath.IsUnqualified -and $n.Parent -is [System.Management.Automation.Language.CommandAst] -and
          $n.Parent.InvocationOperator -eq 'Ampersand' -and [object]::ReferenceEquals($n,$n.Parent.CommandElements[0])
        if (-not ($definition -or $call)) { "judge: L$ln kubectl 요청 함수 참조" }
      } elseif ($n.VariablePath.UserPath -imatch $argvPath -and $n.Parent -is [System.Management.Automation.Language.ParameterAst] -and
                [object]::ReferenceEquals($n,$n.Parent.Name)) { "judge: L$ln kubectl 인자 배열 매개변수" }
    }
    if ($n -is [System.Management.Automation.Language.CommandAst]) {
      $name = $n.GetCommandName()
      if ($n.InvocationOperator -eq 'Dot') { "command: L$ln dot-source"; continue }
      if ($null -eq $name) {
        $first = $n.CommandElements[0]
        if ($id -eq 'V' -and $first -is [System.Management.Automation.Language.VariableExpressionAst] -and $first.VariablePath.UserPath -ieq 'request') {
          $a = $n.CommandElements
          if ($a.Count -notin 2,3 -or ($a.Count -eq 3 -and $a[2].Extent.Text -cne '-Text') -or
              -not (Test-VRequestInput $a[1])) { "judge: L$ln kubectl 요청 인자" }
        }
        if ($first -is [System.Management.Automation.Language.ScriptBlockExpressionAst] -and
            [object]::ReferenceEquals($first.ScriptBlock,$inner)) { continue }
        if ($first -is [System.Management.Automation.Language.VariableExpressionAst] -and $first.VariablePath.UserPath -cin $sbNames) { continue }
        "command: L$ln 동적 호출"
      } elseif ($sites.ContainsKey($name)) {
        $site = Get-EnclosingFunction $n
        if (-not $bind -or $site -cnotin @($sites[$name])) { "command: L$ln $name 결속 위치" }
        if ($site -ceq 'Stop-FgaOrphans' -and
            (($name -ieq 'Get-CimInstance' -and $n.Extent.Text -cne 'Get-CimInstance Win32_Process -Property ProcessId,ExecutablePath,CreationDate -ErrorAction Stop') -or
             ($name -ieq 'Get-Process' -and $n.Extent.Text -cne 'Get-Process -Id $candidate.ProcessId -ErrorAction Stop') -or
             ($name -ieq 'Stop-Process' -and $n.Extent.Text -cne 'Stop-Process -InputObject $p -Force -ErrorAction Stop'))) {
          "command: L$ln $name 고아 정리 범위"
        }
      } elseif ($name -notin $commands -and $name -cnotin $localFunctions) {
        "command: L$ln $name"
      }
      if ($name -ieq 'Set-Clipboard' -and $n.Extent.Text -cne 'Set-Clipboard -Value $null') { "command: L$ln 클립보드 값" }
      if ($name -ieq 'Set-PSDebug') { $debugCommands++ }
      if ($name -ieq 'Read-Host') {
        $reads++
        $owner = $null
        for ($p = $n.Parent; $null -ne $p; $p = $p.Parent) {
          if ($p -is [System.Management.Automation.Language.AssignmentStatementAst] -and
              $p.Left.Extent.Text -cin '$readSecret','$stopWord') { $owner = $p.Left.Extent.Text; break }
        }
        if ($null -eq $owner -or ($owner -ceq '$stopWord' -and $id -notin 'W1','W2','S1')) { "io: L$ln 입력 위치" }
      }
      if ($name -ieq 'curl.exe' -and ($n.CommandElements.Count -lt 2 -or $n.CommandElements[1].Extent.Text -cne '-q')) { "command: L$ln curl 설정" }
      if ($id -eq 'V' -and $name -ieq 'kubectl') {
        $a = $n.CommandElements
        if ($requestDefs.Count -ne 1 -or $n.Extent.StartOffset -lt $requestDefs[0].Right.Extent.StartOffset -or
            $n.Extent.EndOffset -gt $requestDefs[0].Right.Extent.EndOffset -or $a.Count -ne 3 -or
            $a[1].Extent.Text -cne '@arguments' -or $a[2] -isnot [System.Management.Automation.Language.StringConstantExpressionAst] -or
            $a[2].Value -cne '--request-timeout=30s') { "judge: L$ln kubectl 직접 호출" }
      }
      if ($name -ieq 'vault') {
        $a = $n.CommandElements
        $verb = if ($a.Count -ge 2) { $a[1].Extent.Text.Trim('"',"'") } else { '' }
        $sub = if ($a.Count -ge 3) { $a[2].Extent.Text.Trim('"',"'") } else { '' }
        $ok = $verb -cin 'status','version' -or ($verb -ceq 'token' -and $sub -ceq 'lookup')
        if ($verb -ceq 'kv') {
          $ok = $sub -ceq 'get' -or ($sub -ceq 'metadata' -and $a.Count -ge 4 -and $a[3].Extent.Text -ceq 'get')
          if ($sub -ceq 'put' -and $id -in 'W1','W2' -and $a.Count -ge 6 -and $a[-1].Extent.Text.Trim('"',"'") -ceq '-' -and
              $a[3].Extent.Text.Trim('"',"'").StartsWith('-cas=',[StringComparison]::Ordinal)) { $ok = $true }
        }
        if (-not $ok) { "command: L$ln Vault 호출 꼴" }
      }
    } elseif ($n -is [System.Management.Automation.Language.TypeExpressionAst] -or
              $n -is [System.Management.Automation.Language.TypeConstraintAst]) {
      $name = $n.TypeName.FullName
      if ($name -in 'System.Diagnostics.Process','System.Diagnostics.ProcessStartInfo' -and
          (-not $bind -or (Get-EnclosingFunction $n) -cne 'Invoke-FgaScript')) { "type: L$ln $name 위치" }
      if ($name -in 'System.Console','System.Windows.Forms.Clipboard','System.Security.Cryptography.RandomNumberGenerator','System.Threading.Thread') {
        "type: L$ln $name 실물 형"
      }
    } elseif ($n -is [System.Management.Automation.Language.FileRedirectionAst]) {
      if ($n.Location.Extent.Text -cne '$null') { "io: L$ln 파일 리다이렉트" }
    } elseif ($n -is [System.Management.Automation.Language.AssignmentStatementAst] -and
              $n.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and
              $n.Left.VariablePath.UserPath -imatch '^env:' -and
              ($id -eq 'V' -or $n.Left.VariablePath.UserPath -inotmatch '^env:VAULT_(ADDR|TOKEN)$')) {
      "io: L$ln 창 환경 대입"
    } elseif ($n -is [System.Management.Automation.Language.VariableExpressionAst] -and
              $n.VariablePath.UserPath -ieq 'env:KUBECONFIG' -and $id -ne 'V') {
      "io: L$ln kubeconfig 참조"
    } elseif ($n -is [System.Management.Automation.Language.VariableExpressionAst] -and
        $n.VariablePath.UserPath.Split(':')[-1] -in 'Host','ExecutionContext') {
      $parent = $n
      for ($i=0; $i -lt 3 -and $null -ne $parent; $i++) { $parent = $parent.Parent }
      if ($null -eq $parent -or $parent.Extent.Text -cne '$Host.UI.RawUI.FlushInputBuffer()') { "io: L$ln 호스트 접근" }
    } elseif ($n -is [System.Management.Automation.Language.MemberExpressionAst] -and $n.Static) {
      if ($n.Expression -isnot [System.Management.Automation.Language.TypeExpressionAst]) { "type: L$ln 동적 정적 형"; continue }
      $type = $n.Expression.TypeName.FullName
      $member = $n.Member.Extent.Text
      if ($type -in 'System.Diagnostics.Process','System.Diagnostics.ProcessStartInfo') {
        if (-not $bind -or (Get-EnclosingFunction $n) -cne 'Invoke-FgaScript' -or $member -cne 'new') { "type: L$ln $type 위치·멤버" }
      } elseif ($type -eq 'Security.Cryptography.RandomNumberGenerator') {
        if ($id -ne 'W1' -or $member -cne 'GetBytes') { "type: L$ln RNG 위치·멤버" }
      } elseif ($type -eq 'IO.Path') {
        if ($id -ne 'V' -and (-not $bind -or $member -cne 'GetFullPath' -or
            (Get-EnclosingFunction $n) -cnotin 'Test-FgaExecutables','Stop-FgaOrphans')) { "type: L$ln $type 위치·멤버" }
      } elseif ($type -notin $staticTypes) {
        "type: L$ln $type"
      }
    } elseif ($n -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and $n.Member.Extent.Text -ieq 'Start') {
      $starts++
      if (-not $bind -or (Get-EnclosingFunction $n) -cne 'Invoke-FgaScript') { "type: L$ln 자식 시작 위치" }
    } elseif ($readOnly -and ($n -is [System.Management.Automation.Language.StringConstantExpressionAst] -or
                               $n -is [System.Management.Automation.Language.ExpandableStringExpressionAst])) {
      # 대입·배열·메서드 인자도 같은 토큰으로 본다. 주석은 이 AST에 없다.
      # 파서는 .NET 메서드 이름도 StringConstantExpressionAst로 표현한다.
      # 빈 임시 디렉터리 .Delete($false)는 외부 도구에 보내는 delete 동사가 아니다.
      if ($n.Parent -is [System.Management.Automation.Language.MemberExpressionAst] -and
          [object]::ReferenceEquals($n.Parent.Member,$n)) { continue }
      if ($n.Value -match '\A(apply|put|patch|delete)\z' -or
          $n.Value -match '(?i)(?:^|[\\/\s])(?:s1-fga-apply\.ps1|w[12]-[a-z0-9-]+\.ps1)(?:$|\s)') { "judge: L$ln 쓰기·다음 블록 토큰" }
    }
  }
  $expectedReads = if ($id -eq 'V') { 0 } elseif ($id -in 'W1','S1','W2') { 2 } else { 1 }
  if ($reads -ne $expectedReads) { "io: 입력 지점 $reads / $expectedReads" }
  if ($debugCommands -ne 1) { 'structure: 디버그 고정 횟수' }
  if ($bind) {
    if ($starts -ne 1) { 'type: 자식 시작은 한 곳' }
    $pins = @($assignments | Where-Object { $_.Left.Extent.Text -ieq '$fgaExeSha' })
    if ($pins.Count -ne 1 -or $pins[0].Right.Extent.Text -cnotmatch '^[''"]([0-9a-f]{64})[''"]$' -or
        $Matches[1] -cne '3b1afae6e16fe3cb4e1ea4f818adce0d63e44bdbe13bf315c02e74e64102349c') { 'pin: fga v0.9.0 SHA-256 상수' }
  }
}
# R′ 판정 자체와 판정 블록에서 쓰기·값 노출이 없음을 함께 본다.
function Test-RJudgement([string]$mode, [string]$expected, [scriptblock]$change) {
  if ($mode -eq 'post') { Set-FgaVaultPost }
  if ($change) { & $change }
  $env:JT_R1FGA_MODE = $mode
  $lines = @(Invoke-Block)
  Assert-That ($lines.Count -gt 0 -and [string]$lines[-1] -ceq $expected) '끝 줄 판정'
  Assert-That (@($VaultTrace | Where-Object { $_.verb -eq 'put' }).Count -eq 0) '쓰기 0'
  $all = $lines -join [Environment]::NewLine
  Assert-That (-not $all.Contains($FgaFixtureKey) -and -not $all.Contains('t082-synthetic-db')) '가짜 자격 출력 0'
}
Add-Case R pre-absent { Test-RJudgement pre 'r1fga pre=PASS preshared=absent owner=ok env=sentinel4' {} }
Add-Case R pre-present { Test-RJudgement pre 'r1fga pre=PASS preshared=present(43) owner=ok env=sentinel4' { Set-FgaVaultPresent } }
Add-Case R destroyed { Test-RJudgement pre 'r1fga=STOP platform-dead' { Set-FgaVaultPresent; $FgaKV[$platformPath].destroyed=$true } }
Add-Case R soft-deleted { Test-RJudgement pre 'r1fga=STOP platform-dead' { Set-FgaVaultPresent; $FgaKV[$platformPath].deleted='2026-12-07T00:00:00Z' } }
Add-Case R wrong-keys { Test-RJudgement pre 'r1fga=STOP platform-key' { Set-FgaVaultPresent; $FgaKV[$platformPath].data['extra']='other' } }
Add-Case R key-case { Test-RJudgement pre 'r1fga=STOP platform-key' { Set-FgaVaultPresent; $FgaKV[$platformPath].data=@{KEY=$FgaFixtureKey} } }
Add-Case R short-key { Test-RJudgement pre 'r1fga=STOP platform-key' { Set-FgaVaultPresent; $FgaKV[$platformPath].data.key='s' * 41 } }
Add-Case R long-key { Test-RJudgement pre 'r1fga=STOP platform-key' { Set-FgaVaultPresent; $FgaKV[$platformPath].data.key='s' * 44 } }
Add-Case R sentinel-prefix { Test-RJudgement pre 'r1fga=STOP platform-key' { Set-FgaVaultPresent; $FgaKV[$platformPath].data.key='PLACEHOLDER-'.PadRight(43,'s') } }
Add-Case R owner-keys { Test-RJudgement pre 'r1fga=STOP owner' { $FgaKV[$ownerPath].data.Remove('password') } }
Add-Case R owner-user { Test-RJudgement pre 'r1fga=STOP owner' { $FgaKV[$ownerPath].data.username='wrong' } }
Add-Case R owner-url-user { Test-RJudgement pre 'r1fga=STOP owner' { $FgaKV[$ownerPath].data.url=$FgaKV[$ownerPath].data.url.Replace('openfga_owner:', 'other:') } }
Add-Case R missing-query { Test-RJudgement pre 'r1fga=STOP owner' { $FgaKV[$ownerPath].data.url=$FgaKV[$ownerPath].data.url.Split('&')[0] } }
Add-Case R extra-query { Test-RJudgement pre 'r1fga=STOP owner' { $FgaKV[$ownerPath].data.url+='&other=1' } }
Add-Case R reordered-query { Test-RJudgement pre 'r1fga pre=PASS preshared=absent owner=ok env=sentinel4' { $parts=$FgaKV[$ownerPath].data.url.Split('?'); $FgaKV[$ownerPath].data.url=$parts[0]+'?sslrootcert=/etc/pg/ca.crt&sslmode=verify-full' } }
Add-Case R duplicate-query { Test-RJudgement pre 'r1fga=STOP owner' { $FgaKV[$ownerPath].data.url=$FgaKV[$ownerPath].data.url.Replace('sslrootcert=/etc/pg/ca.crt','sslmode=verify-full') } }
Add-Case R pre-sentinel { Test-RJudgement pre 'r1fga=STOP env-sentinel' { $FgaKV['kv/prod/openfga/preshared'].data.key=$FgaFixtureKey } }
Add-Case R pre-version { Test-RJudgement pre 'r1fga=STOP env-sentinel' { $FgaKV['kv/dev/openfga/store_id'].version=2 } }
Add-Case R post-ok { Test-RJudgement post 'r1fga post gate=PASS 7/7' {} }
Add-Case R post-absent { Test-RJudgement post 'r1fga=STOP platform-absent' { $FgaKV.Remove($platformPath) } }
Add-Case R post-store-form { Test-RJudgement post 'r1fga=STOP env-store' { $FgaKV['kv/prod/openfga/store_id'].data.store_id='I' * 26 } }
Add-Case R post-store-same { Test-RJudgement post 'r1fga=STOP store-equal' { $FgaKV['kv/prod/openfga/store_id'].data.store_id=$FgaKV['kv/dev/openfga/store_id'].data.store_id } }
Add-Case R post-hash { Test-RJudgement post 'r1fga=STOP env-key' { $FgaKV['kv/prod/openfga/preshared'].data.key=(New-SyntheticValue 'other').PadRight(43,'y') } }
Add-Case R post-sentinel { Test-RJudgement post 'r1fga=STOP env-key' { $FgaKV['kv/dev/openfga/preshared'].data.key=$sentinel } }
Add-Case R denied { Test-RJudgement pre 'r1fga=STOP platform-error' { $VaultFault['read']=$platformPath } }
Add-Case R unreachable { Test-RJudgement pre 'r1fga=WAIT vault-unreachable' { $VaultFault['status']='unreachable' } }
# W′1은 충돌·응답 유실 때도 최초 CAS 한 번만 허용한다.
function Test-SeedResult($pattern, [int]$writes, [int]$confirmations) {
  $lines = @(Invoke-Block)
  Assert-That ($lines.Count -gt 0 -and [string]$lines[-1] -cmatch $pattern) 'W1 끝 줄'
  $puts = @($script:VaultTrace | Where-Object { $_.verb -eq 'put' })
  Assert-That ($puts.Count -eq $writes) 'W1 put 수'
  Assert-That (@($script:PromptTrace | Where-Object { $_ -eq 'confirm' }).Count -eq $confirmations) 'W1 확인 입력 수'
  if ($writes) {
    Assert-That ($puts[0].path -ceq 'kv/platform/openfga/preshared' -and $puts[0].version -eq 0 -and $puts[0].token) 'W1 CAS 대상'
    $position = $script:VaultTrace.IndexOf($puts[0])
    $reads = @($script:VaultTrace | Select-Object -Skip ($position + 1) | Where-Object { $_.verb -eq 'get' -and $_.path -ceq $puts[0].path })
    Assert-That ($reads.Count -ge 1) 'W1 CAS 이후 되읽기'
  }
  Assert-That ($null -eq $env:VAULT_TOKEN) 'W1 Vault 토큰 정리'
  $entry = $script:FgaKV['kv/platform/openfga/preshared']
  if ($entry -and $entry.data.key) {
    Assert-That (-not (($lines -join "`n").Contains([string]$entry.data.key))) 'W1 값 미출력'
  }
}
Add-Case W1 'absent-seed-once' {
  Test-SeedResult '\Aw1fga=PASS kv/platform/openfga/preshared v1 readback=match\z' 1 1
  $entry = $script:FgaKV['kv/platform/openfga/preshared']
  Assert-That ($entry.version -eq 1 -and $entry.data.Count -eq 1 -and $entry.data.key -cmatch '\A[A-Za-z0-9_-]{43}\z') 'W1 v1 + 단일 키 꼴'
}
Add-Case W1 'present-skip' {
  Set-FgaVaultPresent
  Test-SeedResult '\Aw1fga=SKIP present\z' 0 0
}
Add-Case W1 'dead-stop' {
  Set-FgaVaultPresent
  $script:FgaKV['kv/platform/openfga/preshared'].destroyed = $true
  Test-SeedResult '\Aw1fga=STOP ' 0 0
}
Add-Case W1 'wrong-shape-stop' {
  Set-FgaVaultPresent
  $script:FgaKV['kv/platform/openfga/preshared'].data.key = New-SyntheticValue 'short'
  Test-SeedResult '\Aw1fga=STOP ' 0 0
}
Add-Case W1 'sentinel-precondition' {
  $script:FgaKV['kv/dev/openfga/store_id'].version = 2
  Test-SeedResult '\Aw1fga=STOP ' 0 0
}
Add-Case W1 'confirmation-denied' {
  $script:Confirmation = 'decline'
  Test-SeedResult '\Aw1fga=STOP ' 0 1
}
Add-Case W1 'clipboard-stop-before-root' {
  $script:ClipboardHistory = 1
  Test-SeedResult '\Aw1fga=STOP clipboard-history-on\z' 0 0
  Assert-That ($script:PromptTrace.Count -eq 0 -and $script:VaultCalls.Count -eq 0) '클립보드 STOP은 root 입력과 Vault 호출보다 앞'
}
Add-Case W1 'cas-racing-writer' {
  $script:VaultFault.put = 'conflict'
  Test-SeedResult '\Aw1fga=STOP race\z' 1 1
}
Add-Case W1 'lost-response-confirmed' {
  $script:VaultFault.put = 'lost'
  Test-SeedResult '\Aw1fga=PASS kv/platform/openfga/preshared v1 readback=match \(response-lost — readback\)\z' 1 1
}
Add-Case W1 'readback-hash' {
  $script:VaultFault.put = 'mismatch'
  Test-SeedResult '\Aw1fga=FAIL readback\(hash\)\z' 1 1
}
Add-Case W1 'readback-version' {
  $script:VaultFault.put = 'wrong-version'
  Test-SeedResult '\Aw1fga=FAIL readback\(version\)\z' 1 1
}
function Reset-SHealth {
  $script:SHealthBody = '{"status":"SERVING"}'
  $script:SHealthExit = 0
  $script:SHealthHttp = '200'
  $script:SHealthCalls = 0
}
# 모의 health GET. 자격이나 프록시를 쓸 수 있는 요청은 잡아서 실패시킨다.
function curl.exe {
  if ($args.Count -eq 2 -and $args[0] -ceq '-q' -and $args[1] -ceq '--version') {
    $global:LASTEXITCODE = 0
    return 'curl 8.0.0 synthetic'
  }
  $expectedUrl = 'http://127.0.0.1:' + $env:JT_FGA_PF_PORT + '/healthz'
  Assert-That ($args[0] -ceq '-q' -and $args[-1] -ceq $expectedUrl -and $args -ccontains '--noproxy' -and $args -ccontains '*' -and $args -cnotcontains '-H') 'health GET 호출 꼴'
  Assert-That ($null -eq $env:VAULT_TOKEN) 'health GET 때 창에 Vault 토큰이 있다'
  $script:SHealthCalls++
  Assert-That ($args -cnotcontains '--location' -and $args -cnotcontains '-L') 'health 리디렉션 추적'
  $global:LASTEXITCODE = $script:SHealthExit
  if ($script:SHealthExit -eq 0) {
    if ($args -ccontains '--fail' -and [int]$script:SHealthHttp -ge 400) { $global:LASTEXITCODE = 22 }
    else { $script:SHealthBody }
  }
  $w = [array]::IndexOf($args, '--write-out')
  if ($w -ge 0) {
    Assert-That ($args[$w+1] -ceq '\nJT_HEALTH_HTTP=%{http_code}\n') 'curl 상태 줄 형식'
    'JT_HEALTH_HTTP=' + $script:SHealthHttp
  }
}
function New-SResponse {
  param([string]$Mode, [string]$Variant)
  $dev = '0' * 25 + '1'
  $prod = '0' * 25 + '2'
  $devModel = '0' * 25 + '3'
  $prodModel = '0' * 25 + '4'
  $lines = @("STORE jt-dev $dev", "STORE jt-prod $prod", "MODEL jt-dev same $devModel", "MODEL jt-prod same $prodModel")
  if ($Variant -ceq 'empty') { $lines = @() }
  if ($Variant -ceq 'different') { $lines = @($lines[0..2]) }
  if ($Variant -ceq 'third') { $lines += "STORE jt-prod $prod" }
  if ($Variant -ceq 'same-store') { $lines[1] = "STORE jt-prod $dev" }
  if ($Variant -ceq 'bad-model') { $lines[2] = "MODEL jt-dev unknown $devModel" }
  if ($Variant -ceq 'repeat-model') { $lines[3] = $lines[2] }
  if ($Variant -ceq 'leak') { $lines += 'INFO cli: ' + $script:FgaFixtureKey }
  if ($Mode -ceq 'status' -and $Variant -cne 'no-plan') {
    $lines += $(if ($Variant -ceq 'empty') { 'PLAN create:2 write:2' } elseif ($Variant -ceq 'different') { 'PLAN create:0 write:1' } else { 'PLAN create:0 write:0' })
  }
  if ($Variant -ceq 'two-plans') { $lines += 'PLAN create:0 write:0' }
  $changes = if ($Variant -ceq 'changes4') { 4 } elseif ($Variant -ceq 'changes1') { 1 } else { 0 }
  $lines += "changes this run: $changes"
  $rc = 0
  $result = 'OK'
  if ($Variant -ceq 'failed') { $rc = 1; $result = 'FAIL' }
  if ($Variant -ceq 'result-fail') { $result = 'FAIL' }
  if ($Variant -ceq 'two-results') { $lines += "RESULT: OK $Mode -- early" }
  $lines += "RESULT: $result $Mode -- synthetic"
  if ($Variant -ceq 'extra-output') { $lines += 'INFO tail: synthetic' }
  @{ExitCode=$rc; Lines=$lines}
}
function Test-SFlow {
  param([string]$Family, [string]$Scenario, [string]$Expected, [string]$Starts)
  Reset-FgaVault
  Set-FgaVaultPresent
  $env:JT_S0FGA_MODE = 'pre'
  $env:JT_S1FGA_PLAN = 'create:2,write:2'
  if ($Scenario -cin @('post','post-nonzero','same-store','bad-model','repeat-model')) { $env:JT_S0FGA_MODE = 'post' }
  if ($Scenario -ceq 'offline') { $script:SHealthExit = 7 }
  if ($Scenario -cmatch '\Ahttp-([0-9]{3})(?:-|\z)') { $script:SHealthHttp = $Matches[1] }
  # 첫 두 본문은 리허설-a에서 캡처한 migrate 전 · DB 중지 응답이다.
  switch -CaseSensitive ($Scenario) {
    'http-500-unavailable' { $script:SHealthBody = '{"code":"unavailable","message":"status:NOT_SERVING"}' }
    'http-500-deadline'    { $script:SHealthBody = '{"code":"deadline_exceeded","message":"context deadline exceeded"}' }
    'http-500-unknown'     { $script:SHealthBody = '{"code":"internal","message":"status:NOT_SERVING"}' }
    'http-500-malformed'   { $script:SHealthBody = '{"code":"unavailable"' }
    'http-500-upper'       { $script:SHealthBody = '{"code":"Unavailable"}' }
    'http-500-array'       { $script:SHealthBody = '[{"code":"unavailable"}]' }
    'http-500-array-code'  { $script:SHealthBody = '{"code":["unavailable"]}' }
    'http-200-not-serving' { $script:SHealthBody = '{"status":"NOT_SERVING"}' }
    'http-200-array'       { $script:SHealthBody = '[{"status":"SERVING"}]' }
    'http-200-array-status' { $script:SHealthBody = '{"status":["SERVING"]}' }
  }
  if ($Scenario -ceq 'timeout') { $script:SHealthExit = 28 }
  if ($Scenario -ceq 'health-env') { $env:CURL_CA_BUNDLE = 't082-synthetic-ca' }
  if ($Scenario -ceq 'bad-key') { $script:FgaKV['kv/platform/openfga/preshared'].data.key = New-SyntheticValue 'short' }
  $status = switch -CaseSensitive ($Scenario) {
    { $_ -cin @('post','confirm','plan-changed') } { 'ok'; break }
    { $_ -cin @('different','no-plan','two-plans','two-results','extra-output','failed','result-fail','same-store','bad-model','repeat-model','leak') } { $Scenario; break }
    default { 'empty' }
  }
  $script:FgaChildren.Enqueue((New-SResponse status $status))
  if ($Family -ceq 'S1') {
    if ($Scenario -ceq 'confirm') {
      $env:JT_S1FGA_PLAN = 'create:0,write:0'
      $script:Confirmation = 'no'
    }
    $first = switch -CaseSensitive ($Scenario) {
      'first-fail' { 'failed' }
      'third' { 'third' }
      default { 'changes4' }
    }
    $second = if ($Scenario -ceq 'nonzero') { 'changes1' } elseif ($Scenario -ceq 'second-fail') { 'failed' } else { 'ok' }
    $script:FgaChildren.Enqueue((New-SResponse apply $first))
    $script:FgaChildren.Enqueue((New-SResponse apply $second))
    if ($Scenario -cin @('before-first','before-second')) {
      $script:FgaAfterStart = {
        param($count)
        if (($Scenario -ceq 'before-first' -and $count -eq 1) -or ($Scenario -ceq 'before-second' -and $count -eq 2)) {
          $env:VAULT_TOKEN = 't082-synthetic-window-residue'
        }
      }
    }
  }
  $lines = @(Invoke-Block)
  Assert-That ($lines[-1] -clike $Expected) ("끝 줄: " + $lines[-1])
  Assert-That ((@($script:FgaStarts | ForEach-Object { $_.Mode }) -join ',') -ceq $Starts) '자식 실행 순서'
  Assert-That (@($script:FgaStarts | Where-Object { $_.ParentVault }).Count -eq 0) '자식 실행 때 창 Vault 토큰 잔류'
  Assert-That ($null -eq $env:VAULT_TOKEN) '끝난 뒤 창 Vault 토큰 잔류'
  Assert-That (-not (($lines -join ' ').Contains($script:FgaFixtureKey))) 'preshared 노출'
  Assert-That (@($script:VaultTrace | Where-Object { $_.verb -ceq 'put' }).Count -eq 0) 'Vault 쓰기 호출'
  if ($Family -ceq 'S0') {
    $expectedCalls = if ($Scenario -ceq 'health-env') { 0 } else { 1 }
    Assert-That ($script:SHealthCalls -eq $expectedCalls) 'health GET 횟수'
    if ($Scenario -cin @('offline','timeout','health-env') -or $Scenario.StartsWith('http-',[StringComparison]::Ordinal)) {
      Assert-That ($script:VaultTrace.Count -eq 0) 'health 통과 전 Vault 호출'
    }
    if ($Scenario -ceq 'post') {
      Assert-That (@($lines | Where-Object { $_ -clike 'STORE *' }).Count -eq 2) 'STORE 두 줄 표시'
      Assert-That (@($lines | Where-Object { $_ -clike 'MODEL *' }).Count -eq 2) 'MODEL 두 줄 표시'
      Assert-That (@($lines | Where-Object { $_ -ceq 'PLAN create:0 write:0' }).Count -eq 1) 'PLAN 표시'
    }
  }
}
Add-Case S0 S0-pre-empty    { Test-SFlow S0 pre 's0fga pre=PASS plan=create:2,write:2' 'status' }
Add-Case S0 S0-pre-different { Test-SFlow S0 different 's0fga pre=PASS plan=create:0,write:1' 'status' }
Add-Case S0 S0-post-healthy { Test-SFlow S0 post 's0fga post=PASS plan=create:0,write:0 stores=jt-dev,jt-prod' 'status' }
Add-Case S0 S0-not-serving  { Test-SFlow S0 http-500-unavailable 's0fga pre=WAIT health-not-serving' '' }
Add-Case S0 S0-db-deadline  { Test-SFlow S0 http-500-deadline 's0fga pre=WAIT health-not-serving' '' }
foreach ($shape in 'unknown','malformed','upper','array','array-code') {
  Add-Case S0 "S0-http-500-$shape" { Test-SFlow S0 "http-500-$shape" 's0fga pre=FAIL health-http(500)' '' }.GetNewClosure()
}
foreach ($shape in 'not-serving','array','array-status') {
  Add-Case S0 "S0-http-200-$shape" { Test-SFlow S0 "http-200-$shape" 's0fga pre=FAIL health-response' '' }.GetNewClosure()
}
Add-Case S0 S0-offline      { Test-SFlow S0 offline 's0fga pre=FAIL health-request' '' }
Add-Case S0 S0-http-401     { Test-SFlow S0 http-401 's0fga pre=FAIL health-http(401)' '' }
Add-Case S0 S0-http-404     { Test-SFlow S0 http-404 's0fga pre=FAIL health-http(404)' '' }
Add-Case S0 S0-http-302     { Test-SFlow S0 http-302 's0fga pre=FAIL health-http(302)' '' }
Add-Case S0 S0-http-503     { Test-SFlow S0 http-503 's0fga pre=FAIL health-http(503)' '' }
Add-Case S0 S0-timeout      { Test-SFlow S0 timeout 's0fga pre=FAIL health-request' '' }
Add-Case S0 S0-health-env   { Test-SFlow S0 health-env 's0fga pre=STOP curl-env' '' }
Add-Case S0 S0-no-plan      { Test-SFlow S0 no-plan 's0fga pre=FAIL *' 'status' }
Add-Case S0 S0-two-plans    { Test-SFlow S0 two-plans 's0fga pre=FAIL *' 'status' }
Add-Case S0 S0-child-fail   { Test-SFlow S0 failed 's0fga pre=FAIL *' 'status' }
Add-Case S0 S0-result-fail  { Test-SFlow S0 result-fail 's0fga pre=FAIL *' 'status' }
Add-Case S0 S0-result-last  { Test-SFlow S0 extra-output 's0fga pre=FAIL *' 'status' }
Add-Case S0 S0-result-count { Test-SFlow S0 two-results 's0fga pre=FAIL *' 'status' }
Add-Case S0 S0-post-nonzero { Test-SFlow S0 post-nonzero 's0fga post=FAIL *' 'status' }
Add-Case S0 S0-same-store   { Test-SFlow S0 same-store 's0fga post=FAIL *' 'status' }
Add-Case S0 S0-bad-model    { Test-SFlow S0 bad-model 's0fga post=FAIL *' 'status' }
Add-Case S0 S0-repeat-model { Test-SFlow S0 repeat-model 's0fga post=FAIL *' 'status' }
Add-Case S0 S0-bad-key      { Test-SFlow S0 bad-key 's0fga pre=STOP *' '' }
Add-Case S0 S0-redaction    { Test-SFlow S0 leak 's0fga pre=FAIL *' 'status' }
Add-Case S1 S1-success      { Test-SFlow S1 pre 's1fga=PASS apply1 changes=4 apply2 changes=0 stores=jt-dev,jt-prod' 'status,apply,apply' }
Add-Case S1 S1-plan-changed { Test-SFlow S1 plan-changed 's1fga=STOP plan-changed' 'status' }
Add-Case S1 S1-prompt       { Test-SFlow S1 confirm 's1fga=STOP *' 'status' }
Add-Case S1 S1-first-fail   { Test-SFlow S1 first-fail 's1fga=FAIL *' 'status,apply' }
Add-Case S1 S1-second-fail  { Test-SFlow S1 second-fail 's1fga=FAIL *' 'status,apply,apply' }
Add-Case S1 S1-nonzero      { Test-SFlow S1 nonzero 's1fga=FAIL *' 'status,apply,apply' }
Add-Case S1 S1-third-store  { Test-SFlow S1 third 's1fga=FAIL *' 'status,apply' }
Add-Case S1 S1-guard-first  { Test-SFlow S1 before-first 's1fga=STOP *' 'status' }
Add-Case S1 S1-guard-second { Test-SFlow S1 before-second 's1fga=STOP *' 'status,apply' }
Add-Case S1 S1-no-plan      { Test-SFlow S1 no-plan 's1fga=FAIL *' 'status' }
Add-Case S1 S1-bad-key      { Test-SFlow S1 bad-key 's1fga=STOP *' '' }

# D7 스크립트 stdout을 모의한다. 종료 단계, 사람이 읽을 줄과 비공개 줄을 함께 판정한다.
function Test-SDiagnostics($stage, $diagnostics, $expectedEnd, $visible, [switch]$Success) {
  Reset-FgaVault
  Set-FgaVaultPresent
  $env:JT_S0FGA_MODE = 'pre'
  $env:JT_S1FGA_PLAN = 'create:2,write:2'
  $script:PrivateNeedles = @('t082-synthetic-private-detail')
  $expectedModes = @('status')
  if ($stage -cne 'status') {
    $script:FgaChildren.Enqueue((New-SResponse status empty))
    $expectedModes += 'apply'
    if ($stage -ceq 'apply2') {
      $script:FgaChildren.Enqueue((New-SResponse apply changes4))
      $expectedModes += 'apply'
    }
  }
  $mode = $expectedModes[-1]
  if ($Success) {
    $reply = New-SResponse apply changes4
    $reply.Lines = @($diagnostics) + $reply.Lines
    $script:FgaChildren.Enqueue($reply)
    $script:FgaChildren.Enqueue((New-SResponse apply ok))
    $expectedModes += 'apply'
  } else {
    $count = if ($diagnostics -ccontains 'INFO changed: create jt-dev') { 1 } else { 0 }
    $script:FgaChildren.Enqueue(@{ExitCode=1; Lines=@($diagnostics) + @("changes this run: $count","RESULT: FAIL $mode -- see diagnostics")})
  }
  $lines = @(Invoke-Block)
  Assert-That ($lines[-1] -ceq $expectedEnd) ("끝 줄: " + $lines[-1])
  Assert-That ((@($script:FgaStarts.Mode) -join ',') -ceq ($expectedModes -join ',')) '진단 뒤 자식 실행 순서'
  $shown = @($lines | Where-Object { $_ -cmatch '\A(?:FAIL |INFO changed:)' })
  Assert-That (($shown -join [char]10) -ceq ($visible -join [char]10)) '운영자 진단 줄의 내용과 순서'
}
Add-Case S0 M3-08-S0-duplicate {
  $duplicate = 'FAIL store jt-dev: 2 stores with the same name -- resolve by hand'
  Test-SDiagnostics status @('INFO fga: t082-synthetic-private-detail',$duplicate) 's0fga pre=FAIL status(store jt-dev)' @($duplicate)
}
Add-Case S1 M3-08-S1-config {
  $config = 'FAIL config: fga configuration file present'
  Test-SDiagnostics status @($config) 's1fga=FAIL status(config)' @($config)
}
Add-Case S1 M3-08-S1-partial {
  $changed = 'INFO changed: create jt-dev'
  $timeout = 'FAIL fga-timeout: call timed out'
  Test-SDiagnostics apply1 @($changed,'INFO fga: t082-synthetic-private-detail',$timeout) 's1fga=FAIL apply1(fga-timeout)' @($changed,$timeout)
}
Add-Case S1 M3-08-S1-second {
  $duplicate = 'FAIL store jt-prod: 3 stores with the same name -- resolve by hand'
  Test-SDiagnostics apply2 @($duplicate) 's1fga=FAIL apply2(store jt-prod)' @($duplicate)
}
Add-Case S1 M3-08-S1-changed {
  $changed = @('INFO changed: create jt-dev','INFO changed: write jt-dev','INFO changed: create jt-prod','INFO changed: write jt-prod')
  Test-SDiagnostics apply1 ($changed + @('INFO fga: t082-synthetic-private-detail')) 's1fga=PASS apply1 changes=4 apply2 changes=0 stores=jt-dev,jt-prod' $changed -Success
}
Add-Case S1 M3-08-S1-unknown {
  $private = @('FAIL unknown: t082-synthetic-private-detail','INFO changed: t082-synthetic-private-detail','FAIL config: t082-synthetic-private-detail')
  Test-SDiagnostics apply1 $private 's1fga=FAIL apply1-response' @()
}
Add-Case S1 M3-08-S1-secret {
  $unsafe = @('INFO changed: create jt-dev','FAIL config: fga configuration file present',('INFO fga: ' + $script:FgaFixtureKey))
  Test-SDiagnostics apply1 $unsafe 's1fga=FAIL apply1-output' @()
}
# 각 거부 사례는 preshared 조회 · status 시작 0을 함께 요구한다.
function Assert-BindingStop([string]$reason) {
  Set-FgaVaultPresent
  $env:JT_S0FGA_MODE = 'pre'
  $env:JT_S1FGA_PLAN = 'create:0,write:0'
  $outputLines = @(Invoke-Block)
  Assert-That ($outputLines[-1] -cmatch ('STOP ' + [regex]::Escape($reason) + '$')) "결속 거부 $reason"
  Assert-That ($script:FgaStarts.Count -eq 0) '스크립트 실행 전 정지'
  Assert-That (@($script:VaultTrace | Where-Object { $_.verb -cin @('get','field','put') }).Count -eq 0) '비밀 읽기 전 정지'
}
Add-BindingCase 'bind-hash' {
  $script:FgaHash = '0' * 64
  Assert-BindingStop 'fga-hash'
}
Add-BindingCase 'bind-relative-fga' {
  $env:JT_FGA_BIN = 'fga.exe'
  Assert-BindingStop 'exe-path'
}
Add-BindingCase 'bind-relative-jq' {
  $env:JT_JQ_BIN = 'bin/jq.exe'
  Assert-BindingStop 'exe-path'
}
Add-BindingCase 'bind-relative-bash' {
  $env:JT_BASH = './bash.exe'
  Assert-BindingStop 'exe-path'
}
# 실제로 존재하는 같은 파일을 가리킨다. 해시·판 조회와 자식 실행은 기존 모의를 사용한다.
foreach ($tool in 'JT_FGA_BIN','JT_JQ_BIN','JT_BASH') {
  foreach ($form in 'dot','double','parent','slash') {
    Add-BindingCase "bind-exe-path-$tool-$form" {
      $parts = $case.Name.Split('-')
      $canonical = [IO.Path]::GetFullPath([Environment]::ProcessPath)
      $dir = [IO.Path]::GetDirectoryName($canonical)
      $leaf = [IO.Path]::GetFileName($canonical)
      $spelling = switch ($parts[-2]) {
        'dot'    { "$dir\.\$leaf" }
        'double' { "$dir\\$leaf" }
        'parent' { "$dir\..\$([IO.Path]::GetFileName($dir))\$leaf" }
        'slash'  { $canonical.Replace('\','/') }
      }
      Assert-That ([IO.File]::Exists($spelling) -and [IO.Path]::GetFullPath($spelling) -ceq $canonical) '같은 실행 파일을 가리키는 입력'
      [Environment]::SetEnvironmentVariable($parts[-3], $spelling)
      if ($parts[-2] -ceq 'slash') {
        # 정규 경로의 슬래시는 허용한다. 결속 ①을 지나 다음 리스너 검사에서 멈춘다.
        $script:FgaListenerPids = @()
        Assert-BindingStop 'port-owner'
      } else {
        Assert-BindingStop 'exe-path'
      }
    }
  }
}
Add-BindingCase 'bind-no-listener' {
  $script:FgaListenerPids = @()
  Assert-BindingStop 'port-owner'
}
Add-BindingCase 'bind-two-listeners' {
  $script:FgaListenerPids = @(82,83)
  Assert-BindingStop 'port-owner'
}
Add-BindingCase 'bind-wrong-process' {
  $script:FgaListenerName = 't082-synthetic.exe'
  Assert-BindingStop 'port-owner'
}
Add-BindingCase 'bind-wrong-service' {
  $script:FgaCommand = $script:FgaCommand.Replace('svc/openfga','svc/openfga-other')
  Assert-BindingStop 'port-command'
}
Add-BindingCase 'bind-wrong-namespace' {
  $script:FgaCommand = $script:FgaCommand.Replace('-n identity','-n identity-other')
  Assert-BindingStop 'port-command'
}
Add-BindingCase 'bind-invalid-port' {
  $env:JT_FGA_PF_PORT = '65536'
  Assert-BindingStop 'port-number'
}
Add-BindingCase 'bind-child-envelope' {
  Set-FgaVaultPresent
  $env:JT_S0FGA_MODE = 'post'
  $env:JT_S1FGA_PLAN = 'create:0,write:0'
  # 첫 status가 만든 환경을 세 블록 모두에서 확인한다. S1은 쓰기 확인에서 멈춘다.
  if ($case.Id -ceq 'S1') { $script:Confirmation = 'no' }
  $script:FgaCommand = $script:FgaCommand.Replace('-n identity','--namespace identity')
  $script:FgaChildren.Enqueue((New-SResponse status ok))
  $outputLines = @(Invoke-Block)
  $expected = @{ S0='s0fga post=PASS *'; S1='s1fga=STOP confirmation'; W2='w2fga=PASS *' }[$case.Id]
  Assert-That ($outputLines[-1] -clike $expected) '결속 완료'
  Assert-That ($script:FgaStarts.Count -eq 1) '자식 한 번'
  $s = $script:FgaStarts[0]
  $wanted = 'APPDATA','FGA_API_TOKEN','FGA_API_URL','HOME','JT_FGA_BIN','JT_FGA_CALL_TIMEOUT_S','JT_JQ_BIN','MSYSTEM','PATH','SYSTEMROOT','TEMP','TMP','USERPROFILE','WINDIR'
  Assert-That $s.TempMatches 'HOME · TEMP · TMP · APPDATA · USERPROFILE는 모두 자식 작업 디렉터리'
  Assert-That ((@($s.EnvKeys | Sort-Object) -join ',') -ceq (@($wanted | Sort-Object) -join ',')) 'env 키 집합 정확'
  Assert-That ($s.CallTimeout -ceq '60') 'fga 호출 한도 60초'
  Assert-That (-not $s.ParentFga -and -not $s.ParentVault -and -not $s.TokenInArgv -and $s.ChildHasKey) '토큰 전달 범위'
  Assert-That ($s.Exe -ceq $env:JT_BASH -and $s.Argv.Count -eq 4 -and $s.Argv[0] -ceq '--noprofile' -and $s.Argv[1] -ceq '--norc' -and $s.Argv[2] -cmatch '[/\\]infra[/\\]bootstrap[/\\]openfga-stores\.sh$' -and $s.Argv[3] -ceq 'status') 'bash 고정 경로와 배열 인자'
  Assert-That ($s.CleanHome -and $s.TempMatches -and -not [IO.Directory]::Exists($s.Work)) '격리 폴더 생성 · 정리'
  Assert-That ($s.ApiUrl -ceq 'http://127.0.0.1:18080' -and $s.Path -ceq (Split-Path -Parent $env:JT_BASH)) '루프백 URL · PATH 하나'
  Assert-That ($s.Fga -ceq $env:JT_FGA_BIN.Replace('\','/') -and $s.Jq -ceq $env:JT_JQ_BIN.Replace('\','/')) 'D7은 슬래시 형태의 절대 경로를 받음'
}
function Test-BindingLaunchFault ($fault, $stop, $kills) {
  Set-FgaVaultPresent
  $env:JT_S1FGA_PLAN = 'create:0,write:0'
  $script:FgaChildren.Enqueue((New-SResponse status ok))
  $script:FgaFaultMode = 'status'
  $expectedModes = 'status'
  if ($case.Id -ceq 'S1') {
    $script:FgaFaultMode = 'apply'
    $expectedModes = 'status,apply'
    $script:FgaChildren.Enqueue((New-SResponse apply ok))
  }
  $script:FgaLaunchFault = $fault
  $lines = @(Invoke-Block)
  $resultPrefix = @{ S0='s0fga pre'; S1='s1fga'; W2='w2fga' }[$case.Id]
  Assert-That ($lines[-1] -ceq "$resultPrefix=STOP $stop") '자식 오류는 원문 없이 정지'
  Assert-That (-not (($lines -join ' ').Contains('t082-synthetic-start-failure'))) '예외 원문 비노출'
  Assert-That (($script:FgaStarts.Mode -join ',') -ceq $expectedModes) '실패한 호출 뒤 재시도 0'
  Assert-That ($script:FgaKills -eq $kills) '시간 초과 때만 자식 트리 정리'
  Assert-That (@($script:FgaStarts | Where-Object { [IO.Directory]::Exists($_.Work) }).Count -eq 0) '예외 후 소유 폴더 정리'
}
Add-BindingCase 'bind-start-fails' { Test-BindingLaunchFault start 'child-start' 0 }
Add-BindingCase 'bind-times-out' { Test-BindingLaunchFault timeout 'child-timeout' 1 }
Add-BindingCase 'bind-cleanup-query-fails' {
  $script:FgaSweepFault = $true
  $script:PrivateNeedles = @('t082-synthetic-cleanup-query-failure')
  Test-BindingLaunchFault timeout 'child-cleanup' 1
  Assert-That ($script:FgaSweeps -eq 1 -and $script:FgaSweepKills.Count -eq 0) '정리 조회 한 번 · 종료 시도 없음'
}
Add-BindingCase 'bind-stdout-open' {
  Test-BindingLaunchFault 'stdout-pending' 'child-pipe-timeout' 0
  Assert-That ($script:FgaDrainWaits -eq 1 -and $script:FgaDrainCloses -eq 1) 'stdout 유한 대기와 판독기 정리'
}
Add-BindingCase 'bind-stderr-open' {
  Test-BindingLaunchFault 'stderr-pending' 'child-pipe-timeout' 0
  Assert-That ($script:FgaDrainWaits -eq 1 -and $script:FgaDrainCloses -eq 1) 'stderr 유한 대기와 판독기 정리'
}
Add-BindingCase 'bind-script-budget' {
  Test-BindingLaunchFault timeout 'child-timeout' 1
  Assert-That ($script:FgaMainWait -gt ((17 * (60 + 5) + 30) * 1000)) '자식 대기가 스크립트 호출 17회와 여유 30초보다 길어야 함'
}
function Test-BindingOrphans($fault, $kills) {
  $after = [DateTimeOffset]::UtcNow.AddMinutes(1).UtcDateTime
  $before = $after.AddHours(-1)
  $timeoutPath = Join-Path (Split-Path -Parent $env:JT_BASH) 'timeout.exe'
  $script:FgaOrphanRows = @(
    @{ProcessId=101; ExecutablePath=$env:JT_FGA_BIN.ToUpperInvariant(); CreationDate=$after},
    @{ProcessId=102; ExecutablePath=$timeoutPath; CreationDate=$after},
    @{ProcessId=103; ExecutablePath=$timeoutPath; CreationDate=$before},
    @{ProcessId=104; ExecutablePath=(Join-Path $PSScriptRoot 'fga.exe'); CreationDate=$after},
    @{ProcessId=105; ExecutablePath=$null; CreationDate=$after},
    @{ProcessId=106; ExecutablePath=$env:JT_FGA_BIN; CreationDate=$null}
  )
  $script:FgaLiveProcesses[101] = New-FgaSweepProcess 101 $env:JT_FGA_BIN $after
  $script:FgaLiveProcesses[102] = New-FgaSweepProcess 102 $timeoutPath $after
  Test-BindingLaunchFault $fault 'child-orphan' $kills
  Assert-That ($script:FgaSweeps -eq 1 -and ($script:FgaSweepKills -join ',') -ceq '101,102') '결속 경로와 시작 시각이 일치하는 고아 둘만 정리'
}
Add-BindingCase 'bind-orphan-after-kill' { Test-BindingOrphans timeout 1 }
Add-BindingCase 'bind-orphan-after-stdout' { Test-BindingOrphans 'stdout-pending' 0 }
Add-BindingCase 'bind-orphan-after-stderr' { Test-BindingOrphans 'stderr-pending' 0 }
Add-BindingCase 'bind-orphan-recheck' {
  $after = [DateTimeOffset]::UtcNow.AddMinutes(1).UtcDateTime
  $timer = Join-Path (Split-Path -Parent $env:JT_BASH) 'timeout.exe'
  # CIM에서는 셋 다 소유 범위다. 다시 연 뒤 101은 경로, 102는 시작 시각이 범위 밖이다.
  $script:FgaOrphanRows = @(
    @{ProcessId=101; ExecutablePath=$env:JT_FGA_BIN; CreationDate=$after},
    @{ProcessId=102; ExecutablePath=$timer; CreationDate=$after},
    @{ProcessId=107; ExecutablePath=$timer; CreationDate=$after}
  )
  $script:FgaLiveProcesses[101] = New-FgaSweepProcess 101 (Join-Path $PSScriptRoot 'fga.exe') $after
  $script:FgaLiveProcesses[102] = New-FgaSweepProcess 102 $timer ($after.AddHours(-1).ToLocalTime())
  $normalizedTimer = $timer.Replace('\','/').Replace('/timeout.exe','/./TIMEOUT.EXE')
  $script:FgaLiveProcesses[107] = New-FgaSweepProcess 107 $normalizedTimer $after
  Test-BindingLaunchFault timeout 'child-orphan' 1
  Assert-That (($script:FgaReopens -join ',') -ceq '101,102,107') '스냅숏의 각 PID를 종료 직전 다시 열기'
  Assert-That (($script:FgaSweepKills -join ',') -ceq '107') '재확인한 경로·시각이 일치한 프로세스 하나만 종료'
  Assert-That (@($script:FgaLiveProcesses.Values | Where-Object { -not $_.Released }).Count -eq 0) '다시 연 핸들 모두 해제'
}
# W′2에서는 자식·Vault shim이 같은 시간순 기록에 쓴다. 실패 사례마다 쓰기 횟수와 root 토큰 정리를 함께 본다.
function Initialize-W2Fixture {
  param([string[]]$StoreLines = @('STORE jt-dev 00000000000000000000000001', 'STORE jt-prod 00000000000000000000000002'),
        [string]$Result = 'RESULT: OK status -- stores checked', [int]$ExitCode = 0)
  Reset-FgaVault
  Set-FgaVaultPresent
  $script:FgaChildren.Enqueue(@{ExitCode=$ExitCode; Lines=@($StoreLines) + @('PLAN create:0 write:0', $Result)})
}
function Assert-W2Rejected {
  param([int]$Starts, [int]$Puts, [string]$Reason)
  $lines = @(Invoke-Block)
  Assert-That ($lines[-1] -cmatch $Reason) "끝 줄의 판정: $($lines[-1])"
  Assert-That ($script:FgaStarts.Count -eq $Starts) 'status 자식 실행 수'
  Assert-That (@($script:VaultTrace | Where-Object verb -eq 'put').Count -eq $Puts) 'CAS 요청 수'
  Assert-That ($null -eq $env:VAULT_TOKEN) '끝난 뒤 창 root 토큰 없음'
  Assert-That (-not ($lines -join "`n").Contains($script:FgaFixtureKey)) 'preshared 출력 없음'
}
Add-Case W2 W2-success {
  Initialize-W2Fixture
  $lines = @(Invoke-Block)
  Assert-That ($lines[-1] -ceq 'w2fga=PASS 4/4 readback=match store_id=2 preshared=2') '정상 끝 줄'
  Assert-That (@($lines -cmatch '^INFO w2-written-at=2026-12-08T12:00:00(?:\.0+)?Z$').Count -eq 1) 'V post 기준 UTC'
  Assert-That ($script:FgaKV['kv/dev/openfga/store_id'].data.store_id -ceq '00000000000000000000000001') 'dev id'
  Assert-That ($script:FgaKV['kv/prod/openfga/store_id'].data.store_id -ceq '00000000000000000000000002') 'prod id'
  foreach ($scope in 'dev','prod') {
    Assert-That ($script:FgaKV["kv/$scope/openfga/preshared"].data.key -ceq $script:FgaFixtureKey) 'platform 사본 일치'
  }
  Assert-That (-not ($lines -join "`n").Contains($script:FgaFixtureKey)) '비밀 출력 없음'
}
Add-Case W2 W2-order {
  Initialize-W2Fixture
  $lines = @(Invoke-Block)
  Assert-That ($lines[-1] -clike 'w2fga=PASS *') '순서 검사 정상 경로'
  $timeline = @($script:VaultTrace | Where-Object { $_.verb -in @('field','get','status','put') })
  Assert-That ($timeline.Count -eq 14) '필드 한 번, 예비 읽기 넷, status, 쓰기 넷, 되읽기 넷'
  Assert-That ($timeline[0].verb -eq 'field' -and $timeline[0].path -ceq 'kv/platform/openfga/preshared') 'platform 필드 먼저'
  Assert-That ($timeline[5].verb -eq 'status' -and -not $timeline[5].token) '판정 뒤 자식 시작 시 창 토큰 없음'
  $expect = @('kv/dev/openfga/store_id','kv/dev/openfga/preshared','kv/prod/openfga/store_id','kv/prod/openfga/preshared')
  foreach ($part in @(@{start=1;verb='get';version=1},@{start=6;verb='put';version=1},@{start=10;verb='get';version=2})) {
    $rows = @($timeline[$part.start..($part.start+3)])
    foreach ($target in $expect) {
      $hits = @($rows | Where-Object { $_.path -ceq $target -and $_.verb -eq $part.verb -and $_.version -eq $part.version -and $_.token })
      Assert-That ($hits.Count -eq 1) '올바른 판과 root 토큰으로 네 경로를 한 번씩 확인'
    }
  }
  Assert-That ($null -eq $env:VAULT_TOKEN) '성공 뒤 토큰 제거'
}
Add-Case W2 W2-one-not-sentinel {
  Initialize-W2Fixture
  $script:FgaKV['kv/prod/openfga/preshared'].data.key = New-SyntheticValue 'existing'
  Assert-W2Rejected 0 0 '^w2fga=STOP .*'
}
Add-Case W2 W2-prior-version {
  Initialize-W2Fixture
  $script:FgaKV['kv/prod/openfga/store_id'].version = 2
  Assert-W2Rejected 0 0 '^w2fga=STOP .*'
}
Add-Case W2 W2-extra-key {
  Initialize-W2Fixture
  $script:FgaKV['kv/dev/openfga/store_id'].data.extra = 't082-synthetic-existing'
  Assert-W2Rejected 0 0 '^w2fga=STOP .*'
}
Add-Case W2 W2-platform-form {
  Initialize-W2Fixture
  $script:FgaKV['kv/platform/openfga/preshared'].data.key = New-SyntheticValue 'short'
  Assert-W2Rejected 0 0 '^w2fga=STOP .*'
}
Add-Case W2 W2-store-form {
  Initialize-W2Fixture @('STORE jt-dev I0000000000000000000000001', 'STORE jt-prod 00000000000000000000000002')
  Assert-W2Rejected 1 0 '^w2fga=(?:STOP|FAIL) .*'
}
Add-Case W2 W2-store-same {
  Initialize-W2Fixture @('STORE jt-dev 00000000000000000000000001', 'STORE jt-prod 00000000000000000000000001')
  Assert-W2Rejected 1 0 '^w2fga=(?:STOP|FAIL) .*'
}
Add-Case W2 W2-store-three {
  Initialize-W2Fixture @('STORE jt-dev 00000000000000000000000001','STORE jt-prod 00000000000000000000000002','STORE jt-dev 00000000000000000000000003')
  Assert-W2Rejected 1 0 '^w2fga=(?:STOP|FAIL) .*'
}
Add-Case W2 W2-store-wrong-name {
  Initialize-W2Fixture @('STORE jt-dev 00000000000000000000000001','STORE jt-other 00000000000000000000000002')
  Assert-W2Rejected 1 0 '^w2fga=(?:STOP|FAIL) .*'
}
Add-Case W2 W2-child-exit {
  Initialize-W2Fixture -ExitCode 1
  Assert-W2Rejected 1 0 '^w2fga=(?:STOP|FAIL) .*'
}
Add-Case W2 W2-child-result {
  Initialize-W2Fixture -Result 'RESULT: FAIL status -- t082-synthetic-error'
  Assert-W2Rejected 1 0 '^w2fga=(?:STOP|FAIL) .*'
}
Add-Case W2 W2-cancel {
  Initialize-W2Fixture
  $script:Confirmation = 'Write'
  Assert-W2Rejected 1 0 '^w2fga=STOP .*'
}
Add-Case W2 W2-cas-conflict {
  Initialize-W2Fixture
  $script:VaultFault.put = 'conflict'
  Assert-W2Rejected 1 1 '^w2fga=STOP .*'
}
Add-Case W2 W2-cas-partial {
  Initialize-W2Fixture
  $script:VaultFault.put = 'conflict'
  $script:VaultFault.path = 'kv/prod/openfga/store_id'
  Assert-W2Rejected 1 3 '^w2fga=STOP .*'
  Assert-That ($script:FgaKV['kv/prod/openfga/preshared'].version -eq 1) '실패 뒤 쓰기 중단'
}
Add-Case W2 W2-readback-value {
  Initialize-W2Fixture
  $script:VaultFault.put = 'mismatch'
  $script:VaultFault.path = 'kv/dev/openfga/preshared'
  Assert-W2Rejected 1 4 '^w2fga=STOP .*'
}
Add-Case W2 W2-readback-version {
  Initialize-W2Fixture
  $script:VaultFault.put = 'wrong-version'
  Assert-W2Rejected 1 4 '^w2fga=STOP .*'
}
Add-Case W2 W2-latest-write-time {
  Initialize-W2Fixture
  $script:FgaKV['kv/dev/openfga/preshared']['created'] = '2026-12-08T12:04:00.123456789Z'
  $script:FgaKV['kv/prod/openfga/store_id']['created'] = '2026-12-08T12:04:00.123456788Z'
  $lines = @(Invoke-Block)
  Assert-That ($lines[-1] -clike 'w2fga=PASS *') '네 경로 되읽기 완료'
  Assert-That ($lines -ccontains 'INFO w2-written-at=2026-12-08T12:04:00.123456789Z') 'Vault 나노초 보존, 네 경로 중 최신 시각'
}
# 시각은 모두 API 객체 UTC와 주입 시계에서 온다. 실패·대기의 원인은 끝 줄의 분류로 본다.
foreach ($row in @(
  'healthy deploy PASS','event-denied deploy PASS','running deploy WAIT*','migration-failed deploy FAIL*',
  'job9 deploy WAIT*','job11 deploy FAIL*','job11-th deploy FAIL*','no-objects deploy FAIL*',
  'not-yet deploy WAIT*','foreign-cm deploy FAIL*','version-prefix deploy FAIL*','label deploy FAIL*',
  'trigger deploy FAIL*','wrong-image-id deploy FAIL*','wrong-spec deploy FAIL*','restarts deploy PASS',
  'no-np deploy WAIT*','cm-denied deploy STOP*','wrong-view deploy STOP*',
  'post-ready post PASS','old-refresh post WAIT*','old-rs post WAIT*','not-ready post WAIT*',
  'baseline-early post PASS','baseline-same-second post PASS','baseline-unchanged post WAIT*',
  'baseline-predates post WAIT*','baseline-no-evidence post WAIT*','baseline-malformed post FAIL*',
  'baseline-duplicate post FAIL*','baseline-late post FAIL*','missing-web-init exempt WAIT*',
  'exempt-ready exempt PASS','bad-exempt exempt FAIL*','bad-log exempt FAIL*')) {
  $fields = $row.Split(' ')
  Add-Case V "V-$($fields[0])" ([scriptblock]::Create("Test-VObservation '$($fields[0])' '$($fields[1])' '$($fields[2])'"))
}
# 변이 사본은 파싱만 한다. 쓰기 토큰과 V 요청의 동사 허용 목록을 각각 검증한다.
$judgeMutations = @(
  @{ id='S0'; name='named'; code="Invoke-FgaScript -mode:'apply'"; expect='쓰기·다음 블록 토큰' }
  @{ id='S0'; name='assignment'; code='$mode = ''apply'''; expect='쓰기·다음 블록 토큰' }
  @{ id='R'; name='hash-value'; code='$values = @{ mode = ''PATCH'' }'; expect='쓰기·다음 블록 토큰' }
  @{ id='R'; name='method-argument'; code='$result.Contains("put")'; expect='쓰기·다음 블록 토큰' }
  @{ id='V'; name='array'; code="& `$request @('-n','identity','delete')"; expect='쓰기·다음 블록 토큰' }
  @{ id='V'; name='request-verb'; code="& `$request @('-n','identity','version')"; expect='kubectl' }
  @{ id='V'; name='request-auth'; code="& `$request @('auth','can-i')"; expect='kubectl' }
  @{ id='V'; name='argv-verb'; code="`$argv = @('-n','identity','version')"; expect='kubectl' }
  @{ id='V'; name='request-variable'; code='& $request $other'; expect='kubectl' }
  @{ id='V'; name='request-invoke'; code='$null = $request.Invoke(@(''-n'',''identity'',''get''))'; expect='kubectl 요청 함수 참조' }
  @{ id='V'; name='request-member'; code='$null = $request.Ast'; expect='kubectl 요청 함수 참조' }
  @{ id='V'; name='request-alias'; code='$reader = $request'; expect='kubectl 요청 함수 참조' }
  @{ id='V'; name='request-argument'; code='Write-Host $request'; expect='kubectl 요청 함수 참조' }
  @{ id='V'; name='argv-index'; code='$argv[2] = ''get'''; expect='kubectl 인자 배열 변경' }
  @{ id='V'; name='argv-member'; code='$argv[0].Value = ''get'''; expect='kubectl 인자 배열 변경' }
  @{ id='V'; name='argv-param'; code='$reader = { param($argv) & $request $argv }'; expect='kubectl 인자 배열 매개변수' }
  @{ id='V'; name='direct-kubectl'; code='kubectl version'; expect='kubectl' }
)
foreach ($mutation in $judgeMutations) {
  Add-Case $mutation.id "ST-judge-mut-$($mutation.name)" {
    $m = $judgeMutations | Where-Object { "ST-judge-mut-$($_.name)" -ceq $case.Name }
    $source = $ast.Extent.Text.Replace('Set-PSDebug -Off', ('Set-PSDebug -Off' + [char]10 + $m.code))
    $tokens = $null
    $errors = $null
    $changed = [System.Management.Automation.Language.Parser]::ParseInput($source, [ref]$tokens, [ref]$errors)
    Assert-That ($errors.Count -eq 0) '변이 사본 구문'
    $hits = @(Get-StaticErrors $id $changed | Where-Object { $_ -like "judge: *$($m.expect)*" })
    Assert-That ($hits.Count -gt 0) '판정 관문이 변이를 거부해야 함'
  } -Static
}
# 정적 실패는 해당 블록의 런타임을 막는다. 관문별 원인도 별도로 집계한다.
foreach ($staticId in 'R','W1','S0','S1','W2','V') {
  $groups = @('structure','command','type','io','copy')
  if ($staticId -in 'R','S0','V') { $groups += 'judge' }
  if ($staticId -in 'S0','S1','W2') { $groups += 'pin' }
  foreach ($staticGroup in $groups) {
    Add-Case $staticId "ST-$staticId-$staticGroup" {
      $prefix = $case.Name.Split('-')[-1] + ':'
      $reasons = @($gateErrors | Where-Object { $_.StartsWith($prefix,[StringComparison]::Ordinal) })
      Assert-That ($reasons.Count -eq 0) ($reasons -join ', ')
    } -Static
  }
}
# 한 사본의 실행 의미가 같은 공백 한 바이트만 바꿔도 바이트 일치 관문이 거부해야 한다.
foreach ($bindingId in 'S0','S1','W2') {
  foreach ($part in 'fgaExeSha','Test-FgaExecutables','Test-FgaPort','Invoke-FgaScript') {
    Add-Case $bindingId "copy-mutation-$bindingId-$part" {
      $part = $case.Name.Substring("copy-mutation-$id-".Length)
      $marker = if ($part -ceq 'fgaExeSha') { '$fgaExeSha =' } else { "function $part" }
      $source = $ast.Extent.Text
      $offset = $source.IndexOf($marker,[StringComparison]::Ordinal)
      Assert-That ($offset -ge 0) '변이할 결속 부분 찾기'
      $changed = $source.Insert($offset + $marker.IndexOf(' '), ' ')
      $parseErrors = $null
      $changedTree = [Management.Automation.Language.Parser]::ParseInput($changed,[ref]$null,[ref]$parseErrors)
      Assert-That (-not $parseErrors) '결속 사본 변이 구문 유효'
      $reasons = @(Get-GuardErrors $id (Get-BlockInner $changedTree))
      Assert-That ($reasons -ccontains "copy: $part SHA-256") "공통 결속 사본 차이 검출 $part"
    } -Static
  }
}
Add-Case S0 'binding-case-matrix' {
  $bindingCases = @($cases | Where-Object { $_.Name -clike 'bind-*' })
  foreach ($group in @($bindingCases | Group-Object { $_.Name -creplace '-(S0|S1|W2)$','' })) {
    $ids = @($group.Group | ForEach-Object { $_.Id } | Sort-Object)
    Assert-That (($ids -join ',') -ceq 'S0,S1,W2') "세 블록 결속 사례 $($group.Name)"
  }
} -Static
Add-Case S0 'readme-child-stop-recovery' {
  $readme = [IO.File]::ReadAllText((Join-Path $blockDir 'README.md'))
  $waitRules = @(($readme -split '\r?\n\s*\r?\n') | Where-Object { $_ -cmatch '65초[^.]*S0 `pre`' })
  foreach ($reason in 'child-orphan','child-cleanup','child-timeout','child-pipe-timeout') {
    Assert-That (@($waitRules -cmatch "\b$reason\b").Count -gt 0) "65초 뒤 S0 pre를 요구하는 종료 사유 $reason"
  }
} -Static
Add-Case S0 'rehearsal-stop-input-object' {
  $rehearsal = Join-Path $blockDir 'rehearse-child-orphan.ps1'
  $errors = $null
  $tree = [Management.Automation.Language.Parser]::ParseFile($rehearsal,[ref]$null,[ref]$errors)
  $guard = @($tree.FindAll({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -ceq 'Stop-Process' },$true))
  Assert-That (-not $errors -and $guard.Count -eq 1) '리허설 종료 가드 구문'
  Assert-That ('InputObject' -cin $guard[0].Body.ParamBlock.Parameters.Name.VariablePath.UserPath) '리허설 가드가 확인된 Process 객체를 받음'
} -Static
foreach ($guarded in 'R','W1','S0','S1','W2') {
  Add-Case $guarded "guard-$guarded-token-file" {
    $script:VaultTokenFile = $true
    $lines = @(Invoke-Block)
    Assert-That ($lines[-1] -cmatch 'STOP vault-token-file$' -and $script:PromptTrace.Count -eq 0) '토큰 캐시 중단'
  }
  Add-Case $guarded "guard-$guarded-env" {
    $env:VAULT_NAMESPACE = 't082-synthetic-namespace'
    $lines = @(Invoke-Block)
    Assert-That ($lines[-1] -cmatch 'STOP vault-env$' -and $script:PromptTrace.Count -eq 0) '창 env 중단'
  }
}
Add-Case R 'vault-status-exception' {
  $script:VaultFault.status = 'exception'
  $script:PrivateNeedles = @('t082-synthetic-native-error')
  $lines = @(Invoke-Block)
  Assert-That ($lines[-1] -ceq 'r1fga=STOP error(vault)') '예외 원문 없이 마지막 줄'
  Assert-That (-not $env:VAULT_TOKEN -and -not $env:VAULT_ADDR) '예외 뒤 정리'
}
$selected = @($cases | Where-Object { $_.Id -like $Only -or $_.Name -like $Only })
if ($selected.Count -eq 0) { throw '선택한 사례가 없다' }
if (@($cases | Group-Object { $_.Id + '/' + $_.Name } | Where-Object Count -gt 1).Count) { throw '사례 이름 중복' }
$script:RootFixture = 'hvs.' + 't082-synthetic-root'
$compiled = @{}
$parses = @{}
$gates = @{}
$gateDetails = @{}
$envNames = @(Get-ChildItem Env: | Where-Object Name -match '^(JT_|VAULT_|FGA_|KUBECONFIG$|BASH_ENV$|ENV$|SHELLOPTS$|.*_PROXY$|SSLKEYLOGFILE$|CURL_CA_BUNDLE$|SSL_CERT_(FILE|DIR)$)')
$passed = 0
$failed = 0
try {
  foreach ($id in $files.Keys) {
    if ($id -notin $selected.Id) { continue }
    $path = Join-Path $blockDir $files[$id]
    if (-not [IO.File]::Exists($path)) { $gates[$id] = '블록 파일 없음'; continue }
    $tokens = $null
    $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($path,[ref]$tokens,[ref]$errors)
    if ($errors.Count -gt 0) { $gates[$id] = 'PowerShell 구문 오류'; continue }
    $parses[$id] = $ast
    $issues = @(Get-StaticErrors $id $ast)
    $gateDetails[$id] = $issues
    if ($issues.Count) { $gates[$id] = $issues -join ', '; continue }
    if (@($selected | Where-Object { $_.Id -eq $id -and -not $_.Static }).Count -eq 0) { continue }
    $source = $ast.Extent.Text
    if ($id -in @('S0','S1','W2')) { $source = ConvertTo-FgaShimText $source }
    # 테스트 프로세스의 콘솔 버퍼와 CSPRNG를 쓰지 않는다. 원래 AST는 위에서 먼저 검증했다.
    $source = $source.Replace('$Host.UI.RawUI.FlushInputBuffer()', '[void]0')
    if ($id -eq 'W1') {
      $rngCall = '[Security.Cryptography.RandomNumberGenerator]::GetBytes(32)'
      if (-not $source.Contains($rngCall,[StringComparison]::Ordinal)) { throw 'W1 RNG 모의 지점 불일치' }
      $source = $source.Replace($rngCall, "([Text.Encoding]::ASCII.GetBytes('t082-synthetic-'.PadRight(32,'x')))")
    }
    $testAst = [System.Management.Automation.Language.Parser]::ParseInput($source,$path,[ref]$tokens,[ref]$errors)
    if ($errors.Count) { throw '모의 지점 변환 뒤 구문 오류' }
    $compiled[$id] = $testAst.GetScriptBlock()
  }
  foreach ($case in $selected) {
    $id = $case.Id
    $path = Join-Path $blockDir $files[$id]
    $ast = $parses[$id]
    $gateErrors = @($gateDetails[$id] | Where-Object { $_ })
    try {
      if ($null -eq $ast) { throw $gates[$id] }
      if (-not $case.Static) {
        if ($gates.ContainsKey($id)) { throw "정적 관문 $($gates[$id])" }
        foreach ($item in @(Get-ChildItem Env: | Where-Object Name -match '^(JT_|VAULT_|FGA_|KUBECONFIG$|BASH_ENV$|ENV$|SHELLOPTS$|.*_PROXY$|SSLKEYLOGFILE$|CURL_CA_BUNDLE$|SSL_CERT_(FILE|DIR)$)')) {
          [Environment]::SetEnvironmentVariable($item.Name,[NullString]::Value)
        }
        $script:BlockRuns = 0
        $script:PrivateNeedles = @()
        $script:Confirmation = @{ W1='seed'; S1='apply'; W2='write' }[$id]
        $script:PromptTrace = [Collections.Generic.List[string]]::new()
        $script:Violations = [Collections.Generic.List[string]]::new()
        $script:ClipboardHistory = 0
        $script:VaultTokenFile = $false
        Reset-FgaVault
        Reset-FgaBinding
        Reset-SHealth
        $env:JT_R1FGA_MODE = 'pre'
        $env:JT_S0FGA_MODE = 'pre'
        $block = $compiled[$id]
      }
      & $case.Body
      if (-not $case.Static) { Assert-That ($script:BlockRuns -gt 0) '블록 실행 횟수' }
      $passed++
      Write-Verbose "PASS $($case.Name)"
    } catch {
      $failed++
      Write-Host "FAIL $($case.Name) — $($_.Exception.Message)"
    }
  }
} finally {
  foreach ($item in @(Get-ChildItem Env: | Where-Object Name -match '^(JT_|VAULT_|FGA_|KUBECONFIG$|BASH_ENV$|ENV$|SHELLOPTS$|.*_PROXY$|SSLKEYLOGFILE$|CURL_CA_BUNDLE$|SSL_CERT_(FILE|DIR)$)')) {
    [Environment]::SetEnvironmentVariable($item.Name,[NullString]::Value)
  }
  foreach ($item in $envNames) { [Environment]::SetEnvironmentVariable($item.Name,$item.Value) }
}
Write-Host "T082 사례 $passed/$($selected.Count) · $passed passed · $failed failed"
if ($failed) { exit 1 }
exit 0
