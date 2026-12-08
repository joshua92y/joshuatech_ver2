# 리허설-b2의 M3-02 사례. Windows에서 Git Bash와 Win32_Process 조회 권한이 필요하다.
[CmdletBinding()]
param([string]$GitBash)

$ErrorActionPreference = 'Stop'
$caseName = 'B2-M3-02-child-orphan'
$work = $bashProcess = $null
$ownedFiles = @()
$oldFga = $env:JT_FGA_BIN
$failed = $false
try {
  $block = Join-Path $PSScriptRoot 's1-fga-apply.ps1'
  $errors = $null
  $ast = [Management.Automation.Language.Parser]::ParseFile($block, [ref]$null, [ref]$errors)
  $cleanup = @($ast.FindAll({ param($node) $node -is [Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -ceq 'Stop-FgaOrphans' }, $true))
  if ($errors.Count -or $cleanup.Count -ne 1) { throw 'Stop-FgaOrphans 함수가 하나여야 한다' }
  # CIM 접근이 막힌 창에서는 자식을 만들지 않는다.
  $self = CimCmdlets\Get-CimInstance Win32_Process -Filter "ProcessId = $PID"
  if ($self.ProcessId -ne $PID) { throw 'Win32_Process 조회 실패' }
  if (-not $GitBash) {
    $GitBash = (Get-Command bash.exe -All -CommandType Application | Where-Object {
      [IO.File]::Exists((Join-Path (Split-Path $_.Source) 'msys-2.0.dll'))
    } | Select-Object -First 1).Source
  }
  if (-not $GitBash) { throw 'Git Bash usr/bin/bash.exe가 필요하다' }
  $gitBin = Split-Path -Parent $GitBash
  $work = [IO.Directory]::CreateTempSubdirectory('t082-synthetic-orphan-')
  $timer = Join-Path $work.FullName 'timeout.exe'
  $env:JT_FGA_BIN = Join-Path $work.FullName 'fga.exe'
  # 열린 표준 입력에서 대기하는 Windows 네이티브 sort.exe가 잠든 손자 역할을 맡는다.
  [IO.File]::Copy((Join-Path $gitBin 'timeout.exe'), $timer)
  $ownedFiles += $timer
  [IO.File]::Copy((Join-Path $env:SystemRoot 'System32/sort.exe'), $env:JT_FGA_BIN)
  $ownedFiles += $env:JT_FGA_BIN

  function Get-RehearsalProcesses {
    CimCmdlets\Get-CimInstance Win32_Process -Filter "Name='timeout.exe' OR Name='fga.exe'" |
      Where-Object { $_.ExecutablePath -in $ownedFiles }
  }
  function Stop-Process {
    [CmdletBinding()] param([Parameter(Mandatory)][Diagnostics.Process]$InputObject, [switch]$Force)
    # 블록이 이미 확인한 프로세스 객체를 사용한다. 핸들은 호출자가 해제한다.
    if ($InputObject.HasExited) { return }
    if ($InputObject.Path -notin $ownedFiles) { throw '리허설 소유 범위 밖 종료 시도' }
    Microsoft.PowerShell.Management\Stop-Process -InputObject $InputObject -Force:$Force
  }
  $startInfo = [Diagnostics.ProcessStartInfo]::new($GitBash)
  $startInfo.UseShellExecute = $false
  $startInfo.CreateNoWindow = $true
  $startInfo.RedirectStandardInput = $true
  $startInfo.RedirectStandardOutput = $true
  $startInfo.RedirectStandardError = $true
  $startInfo.WorkingDirectory = $work.FullName
  $startInfo.Environment.Clear()
  $startInfo.Environment['PATH'] = $gitBin
  $startInfo.Environment['SYSTEMROOT'] = $env:SystemRoot
  $startInfo.Environment['WINDIR'] = $env:WINDIR
  $startInfo.Environment['MSYSTEM'] = 'MINGW64'
  foreach ($key in 'TEMP','TMP','HOME','APPDATA','USERPROFILE') { $startInfo.Environment[$key] = $work.FullName }
  foreach ($arg in @('--noprofile','--norc','-c','reply=$("$1" -k 2 30 "$2" | /usr/bin/cat)','t082-synthetic', $timer.Replace('\','/'), $env:JT_FGA_BIN.Replace('\','/'))) {
    $startInfo.ArgumentList.Add($arg)
  }
  $since = [DateTime]::UtcNow
  $bashProcess = [Diagnostics.Process]::Start($startInfo)
  $deadline = [DateTime]::UtcNow.AddSeconds(8)
  do {
    $started = @(Get-RehearsalProcesses)
    if ($started.ExecutablePath -contains $timer -and $started.ExecutablePath -contains $env:JT_FGA_BIN) { break }
    Start-Sleep -Milliseconds 100
  } while (-not $bashProcess.HasExited -and [DateTime]::UtcNow -lt $deadline)
  if ($started.ExecutablePath -notcontains $timer -or $started.ExecutablePath -notcontains $env:JT_FGA_BIN) { throw 'timeout과 네이티브 손자 기동 실패' }
  $bashProcess.Kill($true)
  if (-not $bashProcess.WaitForExit(5000)) { throw 'bash 종료 기한 초과' }
  if (@(Get-RehearsalProcesses).Count -eq 0) { throw '트리 종료 뒤 고아 재현 실패' }

  $run = [scriptblock]::Create($cleanup[0].Extent.Text + [char]10 + 'Stop-FgaOrphans $work.FullName $since')
  if (-not (& $run)) { throw '실물 고아 감지 실패' }
  $deadline = [DateTime]::UtcNow.AddSeconds(5)
  do {
    $left = @(Get-RehearsalProcesses)
    if (-not $left.Count) { break }
    Start-Sleep -Milliseconds 100
  } while ([DateTime]::UtcNow -lt $deadline)
  if ($left.Count) { throw '정리 후 자손이 남음' }
} catch {
  $failed = $true
  Write-Host "FAIL $caseName — $($_.Exception.Message)"
} finally {
  if ($bashProcess) {
    if (-not $bashProcess.HasExited) { $bashProcess.Kill($true); [void]$bashProcess.WaitForExit(5000) }
    $bashProcess.Dispose()
    # CIM 쿼리 자체가 실패했더라도 이번에 복제한 파일로 기동된 프로세스는 회수한다.
    foreach ($p in @(Microsoft.PowerShell.Management\Get-Process -Name timeout,fga -ErrorAction SilentlyContinue)) {
      try {
        if (-not $p.HasExited -and $p.Path -in $ownedFiles) {
          Microsoft.PowerShell.Management\Stop-Process -InputObject $p -Force
          if (-not $p.WaitForExit(5000)) { throw '복제 프로세스 종료 기한 초과' }
        }
      } finally { $p.Dispose() }
    }
  }
  [Environment]::SetEnvironmentVariable('JT_FGA_BIN', $oldFga ?? [NullString]::Value)
  foreach ($owned in $ownedFiles) { [IO.File]::Delete($owned) }
  if ($work) { $work.Delete($false) }
}
if ($failed) { exit 1 }
Write-Host "PASS $caseName — 남은 자손 0"
