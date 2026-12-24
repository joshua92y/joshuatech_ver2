& {
  # T082 V — L3 배포, L5 사본 소비, L6 면제 축소를 agent-view로 관찰한다.
  Set-PSDebug -Off
  $ErrorActionPreference = 'Stop'
  $WarningPreference = 'Continue'
  $PSNativeCommandUseErrorActionPreference = $false
  $WhatIfPreference = $false
  $ConfirmPreference = 'High'
  $PSDefaultParameterValues = @{}
  Set-StrictMode -Version 3.0
  $mode = '-'
  $pfx = 'v1fga -'
  $stage = 'args'
  $end = ''
  $errTop = $null
  if ($Error.Count -gt 0) { $errTop = $Error[0] }
  try {
    $eq = { param($a, $b) [string]::Equals([string]$a, [string]$b, [StringComparison]::Ordinal) }
    $has = { param($list, $x) foreach ($i in @($list)) { if (& $eq $i $x) { return $true } }; $false }
    $prop = { param($o, $n)
      if ($null -eq $o) { return $null }
      $p = $o.PSObject.Properties[$n]
      if ($null -eq $p) { return $null }
      $p.Value }
    foreach ($candidate in 'deploy','post','exempt') {
      if (& $eq $env:JT_V1FGA_MODE $candidate) { $mode = $candidate; $pfx = "v1fga $mode" }
    }
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다'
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
      Write-Host "STOP PowerShell 모듈 로깅이 켜져 있거나 확인하지 못했다(정책 키 $($mlOn.Count) · 실효 켜짐: $($mlEff -join ', ') · 설정 파일(값 무관): $($mlCfgOn -join ', ') · 모듈 $($mlMods.Count)/2 · Management $($mlMgmt.Count)/1 · Core 스냅인 $(if ($null -ne $mlCore) { '확인' } else { '모름' }) · 사용자 설정 위치 $(if ($mlUser) { '확인' } else { '모름' })) — 켜진 채로는 kubectl · 로그 응답 원문이 이벤트 로그(4103)에 남는다. 끈 창에서 다시"
      $end = "$pfx STOP module-logging"; return }
    if ($mode -eq '-') { $end = "$pfx FAIL arg(mode)"; return }
    $utc = { param($s)
      if ([string]$s -cnotmatch '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(\.[0-9]{1,9})?(Z|\+00:00)\z') { return $null }
      $stamp = [DateTimeOffset]::MinValue
      if ([DateTimeOffset]::TryParse([string]$s, [Globalization.CultureInfo]::InvariantCulture, 'RoundtripKind', [ref]$stamp)) { return $stamp }
    }
    $since = & $utc $env:JT_V1FGA_SINCE
    $now = [DateTimeOffset](Get-Date)
    if ($null -eq $since -or $since -gt $now) { $end = "$pfx FAIL arg(since)"; return }
    # W′2가 둘째 환경을 쓰기 전에 첫째 환경의 롤아웃이 끝날 수 있다.
    # 쓰기 직전의 활성 RS를 기록한 환경은 UID 교체로 판단한다. ES는 여전히 W′2 뒤에 갱신되어야 한다.
    $baseline = @{}
    $captured = $null
    $uidPattern = '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'
    if ($mode -ceq 'post' -and $null -ne $env:JT_V1FGA_PRE_W2_RS) {
      $parts = $env:JT_V1FGA_PRE_W2_RS.Split([char]'|')
      $captured = & $utc $parts[0]
      if ($parts.Count -lt 2 -or $parts.Count -gt 5 -or $parts[0].Contains('.') -or $null -eq $captured -or $captured -gt $since) {
        $end = "$pfx FAIL arg(pre-w2-rs)"; return
      }
      foreach ($part in $parts[1..($parts.Count - 1)]) {
        $entry = [regex]::Match($part, "\A(jt-(?:dev|prod)/identity-admin(?:-celery)?)=($uidPattern)\z")
        if (-not $entry.Success -or $baseline.ContainsKey($entry.Groups[1].Value) -or $baseline.ContainsValue($entry.Groups[2].Value)) {
          $end = "$pfx FAIL arg(pre-w2-rs)"; return
        }
        $baseline[$entry.Groups[1].Value] = $entry.Groups[2].Value
      }
    }
    $cfg = [string]$env:KUBECONFIG
    if (-not $cfg -or $cfg.IndexOf([IO.Path]::PathSeparator) -ge 0 -or -not (Test-Path -LiteralPath $cfg -PathType Leaf)) {
      $end = "$pfx STOP kubeconfig"; return
    }
    $cli = @(Get-Command kubectl -ErrorAction SilentlyContinue)
    if ($cli.Count -eq 0 -or [string]$cli[0].CommandType -cne 'Application') { $end = "$pfx STOP kubectl"; return }
    $request = { param([string[]]$arguments, [switch]$Text)
      $raw = @(kubectl @arguments '--request-timeout=30s' 2>$null)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      if ($rc -ne 0) { throw 'api-read' }
      if ($Text) { return $raw }
      if ($raw.Count -eq 0) {
        if ($arguments -contains '--ignore-not-found') { return $null }
        throw 'api-empty'
      }
      ($raw -join [char]10) | ConvertFrom-Json -AsHashtable -DateKind String
    }
    $get = { param($ns, $kind, $name)
      $argv = @('-n', $ns, 'get', $kind)
      if ($name) { $argv += $name; $argv += '--ignore-not-found' }
      $obj = & $request ($argv + @('-o','json'))
      if (-not $name -and ($null -eq $obj -or $obj['items'] -isnot [array])) { throw 'api-list' }
      return $obj
    }
    $condition = { param($item, $name)
      if ($null -eq $item) { return '' }
      $matched = @($item['status']?['conditions'] | Where-Object { $_ -and $_['type'] -ceq $name })
      if ($matched.Count -gt 1) { throw 'duplicate-condition' }
      if ($matched.Count -eq 1) { return [string]$matched[0]['status'] }
      return ''
    }
    $owned = { param($child, $kind, $uid)
      if (-not $uid) { return $false }
      $controllers = @($child['metadata']?['ownerReferences'] | Where-Object { $_ -and $_['controller'] -is [bool] -and $_['controller'] })
      $controllers.Count -eq 1 -and $controllers[0]['kind'] -ceq $kind -and (& $eq $controllers[0]['uid'] $uid)
    }
    # API 목록의 현재 Deployment → 활성 ReplicaSet → 살아 있는 Pod 소유 관계를 확인한다.
    $rollout = { param($dep, $replicas, $pods, [switch]$Fresh, [string]$Previous)
      if ($null -eq $dep -or (& $condition $dep 'Available') -cne 'True') { return $null }
      $generation = $dep['metadata']?['generation']
      $count = $dep['spec']?['replicas']
      if (-not $generation -or $count -lt 1 -or $dep['status']['observedGeneration'] -ne $generation -or
          $dep['status']['updatedReplicas'] -ne $count -or $dep['status']['availableReplicas'] -ne $count) { return $null }
      $sets = @($replicas | Where-Object { (& $owned $_ 'Deployment' $dep['metadata']['uid']) -and -not $_['metadata']['deletionTimestamp'] -and $_['spec']?['replicas'] -gt 0 })
      if ($sets.Count -ne 1 -or $sets[0]['spec']['replicas'] -ne $count) { return $null }
      $rs = $sets[0]
      if ($Fresh) {
        $rtime = & $utc $rs['metadata']['creationTimestamp']
        if ($null -eq $rtime -or $rtime -gt $now) { return $null }
        if ($Previous) {
          $currentUid = [string]$rs['metadata']['uid']
          if ($currentUid -cnotmatch "\A$uidPattern\z" -or (& $eq $Previous $currentUid) -or $rtime -lt $captured) { return $null }
        } elseif ($rtime -le $since) { return $null }
      }
      $current = @($pods | Where-Object { (& $owned $_ 'ReplicaSet' $rs['metadata']['uid']) -and -not $_['metadata']['deletionTimestamp'] })
      if ($current.Count -ne $count) { return $null }
      foreach ($pod in $current) {
        if ((& $condition $pod 'Ready') -cne 'True') { return $null }
        if ($Fresh) {
          $born = & $utc $pod['metadata']['creationTimestamp']
          if ($null -eq $born -or $born -lt $rtime -or $born -gt $now) { return $null }
        }
      }
      return $current
    }
    $stage = 'agent-view'
    $readStage = @{ name = $stage }
    try {
      $who = & $request @('auth','whoami','-o','json')
      if (-not (& $eq $who['status']?['userInfo']?['username'] 'system:serviceaccount:kube-system:agent-view')) { $end = "$pfx STOP not-agent-view"; return }
      $readStage.name = $mode
      if ($mode -ceq 'deploy') {
        $pins = @{
          'openfga' = 'sha256:2a1b4ef95f2f27e6d420f11cf14390b4f537e699de8d18b6a07d8b355e11cf02'
          'openfga-operator' = 'sha256:bb0c5c12c9c70e1c030d7830a492f5dc13d44f6042340b397c7ea589c5b4fd78'
        }
        $app = & $get 'argocd' 'application' 'platform-openfga'
        $server = & $get 'identity' 'deployment' 'openfga'
        $cm = & $get 'identity' 'configmap' 'openfga-migration-status'
        $job = & $get 'identity' 'job' 'openfga-migrate'
        $migration = & $condition $server 'MigrationFailed'
        if ($migration -ceq 'True') { $end = "$pfx FAIL MigrationFailed"; return }
        if ($null -eq $cm -and $null -eq $job -and ($now - $since).TotalMinutes -gt 15) { $end = "$pfx FAIL migration-absent"; return }
        $pods = (& $get 'identity' 'pod' '')['items']
        try { $events = (& $get 'identity' 'event' '')['items'] }
        catch { $events = @(); Write-Host 'INFO events=unavailable' }
        foreach ($event in $events) {
          if ($event['reason'] -cin 'MigrationSucceeded','MigrationFailed') { Write-Host "INFO event=$($event['reason'])" }
        }
        $pendingJob = $false
        if ($null -ne $job -and (& $condition $job 'Complete') -cne 'True' -and -not $job['status']?['succeeded']) {
          $pendingJob = $true
          $ctime = & $utc $job['metadata']['creationTimestamp']
          if ($null -eq $ctime -or $ctime -gt $now) { $end = "$pfx STOP job-time"; return }
          $jpods = @($pods | Where-Object { & $owned $_ 'Job' $job['metadata']['uid'] })
          $jready = @($jpods | Where-Object { (& $condition $_ 'Ready') -ceq 'True' })
          if ($jready.Count -eq 0 -and ($now - $ctime).TotalMinutes -gt 10) {
            foreach ($jc in $job['status']?['conditions']) {
              if ($jc['type'] -cin 'Failed','Complete','FailureTarget','SuccessCriteriaMet','Suspended' -and $jc['status'] -cin 'True','False','Unknown') { Write-Host "INFO job-condition=$($jc['type'])/$($jc['status'])" }
            }
            foreach ($event in $events) {
              if ($event['reason'] -ceq 'FailedCreate' -and $event['involvedObject']?['uid'] -ceq $job['metadata']['uid']) { Write-Host 'INFO job-event=FailedCreate' }
            }
            foreach ($jp in $jpods) {
              foreach ($status in @($jp['status']?['containerStatuses']) + @($jp['status']?['initContainerStatuses'])) {
                if ($null -eq $status) { continue }
                $reason = $status['state']?['waiting']?['reason']
                if ($reason -cin 'ContainerCreating','PodInitializing','ImagePullBackOff','ErrImagePull','CrashLoopBackOff','CreateContainerConfigError','CreateContainerError','InvalidImageName','RunContainerError') { Write-Host "INFO pod-waiting=$reason" }
              }
            }
            $end = "$pfx FAIL job-stalled"; return
          }
        }
        if ($null -ne $cm -and $null -ne $server) {
          $meta = $cm['metadata']; $labels = $meta['labels']; $data = $cm['data']
          $trigger = $server['metadata']?['annotations']?['openfga.dev/migration-trigger']
          if (-not (& $owned $cm 'Deployment' $server['metadata']['uid']) -or
              $null -eq $labels -or $labels['app.kubernetes.io/part-of'] -cne 'openfga' -or
              $labels['app.kubernetes.io/component'] -cne 'migration' -or $labels['app.kubernetes.io/managed-by'] -cne 'openfga-operator' -or
              -not $trigger -or $null -eq $data -or -not (& $eq $data['trigger'] $trigger) -or
              -not (& $eq $data['version'] $pins['openfga']) -or $data['jobName'] -cne 'openfga-migrate' -or -not (& $utc $data['migratedAt'])) {
            $end = "$pfx FAIL migration-record"; return
          }
        }
        if ($null -eq $cm -or $null -eq $server -or $pendingJob -or $migration -notin '','False') { $end = "$pfx WAIT migration"; return }
        if ($null -eq $app -or $app['status']?['operationState']?['phase'] -ceq 'Running' -or
            $app['status']?['sync']?['status'] -cne 'Synced' -or $app['status']?['health']?['status'] -cne 'Healthy') { $end = "$pfx WAIT application"; return }
        foreach ($name in 'openfga-datastore','openfga-preshared') {
          $secret = & $get 'identity' 'externalsecret' $name
          if ((& $condition $secret 'Ready') -cne 'True') { $end = "$pfx WAIT externalsecret"; return }
        }
        if ($null -eq (& $get 'identity' 'networkpolicy' 'allow-kube-api')) { $end = "$pfx WAIT networkpolicy"; return }
        $sets = (& $get 'identity' 'replicaset' '')['items']
        foreach ($name in 'openfga','openfga-operator') {
          $deployment = if ($name -ceq 'openfga') { $server } else { & $get 'identity' 'deployment' $name }
          $workload = @(& $rollout $deployment $sets $pods)
          if ($workload.Count -ne 1 -or $null -eq $workload[0]) { $end = "$pfx WAIT rollout($name)"; return }
          $pod = $workload[0]
          $container = if ($name -ceq 'openfga') { 'openfga' } else { 'operator' }
          $spec = @($pod['spec']['containers'] | Where-Object { $_['name'] -ceq $container })
          $cs = @($pod['status']['containerStatuses'] | Where-Object { $_['name'] -ceq $container })
          if ($spec.Count -ne 1 -or $cs.Count -ne 1 -or
              -not ([string]$spec[0]['image']).EndsWith('@' + $pins[$name], [StringComparison]::Ordinal) -or
              (-not (& $eq $cs[0]['imageID'] $pins[$name]) -and -not ([string]$cs[0]['imageID']).EndsWith('@' + $pins[$name], [StringComparison]::Ordinal))) {
            $end = "$pfx FAIL image($name)"; return
          }
          Write-Host "INFO workload=$name restarts=$([int]$cs[0]['restartCount'])"
        }
      } else {
        foreach ($ns in 'jt-dev','jt-prod') {
          if ($mode -ceq 'post') {
            $secret = & $get $ns 'externalsecret' 'identity-admin-env'
            $refresh = if ($null -ne $secret) { & $utc $secret['status']?['refreshTime'] }
            if ((& $condition $secret 'Ready') -cne 'True' -or $null -eq $refresh -or $refresh -le $since -or $refresh -gt $now) { $end = "$pfx WAIT refresh($ns)"; return }
          } else {
            $cm = & $get $ns 'configmap' 'identity-admin-config'
            if ($null -eq $cm) { $end = "$pfx WAIT configmap($ns)"; return }
            if (-not (& $eq $cm['data']?['JT_PLACEHOLDER_EXEMPT'] 'AUTHENTIK_API_TOKEN')) { $end = "$pfx FAIL exempt($ns)"; return }
          }
          $sets = (& $get $ns 'replicaset' '')['items']
          $pods = (& $get $ns 'pod' '')['items']
          foreach ($name in 'identity-admin','identity-admin-celery') {
            $dep = & $get $ns 'deployment' $name
            $current = @(& $rollout $dep $sets $pods -Fresh -Previous $baseline["$ns/$name"])
            if ($current.Count -lt 1 -or $null -eq $current[0]) { $end = "$pfx WAIT rollout($ns/$name)"; return }
            if ($mode -ceq 'exempt') {
              foreach ($pod in $current) {
                $init = @($pod['status']?['initContainerStatuses'] | Where-Object { $_ -and $_['name'] -ceq 'startup-check' })
                if ($name -ceq 'identity-admin-celery' -and $init.Count -eq 0) { continue }
                if ($init.Count -ne 1 -or $null -eq $init[0]['state']?['terminated']?['exitCode'] -or $init[0]['state']['terminated']['exitCode'] -ne 0) { $end = "$pfx WAIT startup-check($ns/$name)"; return }
                $argv = @('-n',$ns,'logs',$pod['metadata']['name'],'-c','startup-check')
                $logs = @(& $request $argv -Text)
                if ($init[0]['restartCount'] -gt 0) {
                  $logs += @(& $request ($argv + '--previous') -Text)
                  if ($init[0]['restartCount'] -gt 1) { $end = "$pfx STOP startup-history($ns/$name)"; return }
                }
                if ($logs -cmatch 'startup_check: FAIL|ImproperlyConfigured') { $end = "$pfx FAIL startup-check($ns/$name)"; return }
                if (-not ($logs -ccontains 'startup_check: OK')) { $end = "$pfx STOP startup-evidence($ns/$name)"; return }
                $logs = $null
              }
            }
          }
        }
      }
      $end = "$pfx PASS"
    } catch { $end = "$pfx STOP api($($readStage.name))" }
  } finally {
    Remove-Variable logs, who, raw, cm, server, job, pods, events, sets, app, secret -ErrorAction SilentlyContinue
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (-not $end) { $end = "$pfx STOP error($stage)" }
    Write-Host $end
  }
}
