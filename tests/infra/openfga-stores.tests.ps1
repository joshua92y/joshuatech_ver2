# T082 D7. 실제 bash · jq와 리허설 응답을 재생하는 fga로 운영 스크립트를 실행한다.
# pwsh -NoProfile -File tests/infra/openfga-stores.tests.ps1
# jq는 JT_JQ_BIN 또는 PATH에서 찾는다. 로컬 검증에는 기존 리허설 도구도 쓸 수 있다.
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$subject = Join-Path $repo 'infra/bootstrap/openfga-stores.sh'
$fixtures = Join-Path $PSScriptRoot 'fixtures/openfga-stores'
$captured = Join-Path $fixtures 'captured'
$token = 't082-synthetic-'.PadRight(43, 'x')
$pass = 0
$fail = 0

function Check([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

function Bash-Path([string]$Path) { $Path.Replace('\', '/') }

function Write-TestFile([string]$Path, [string]$Value) {
    [IO.File]::WriteAllText($Path, $Value, [Text.UTF8Encoding]::new($false))
}

function Set-Executable([string]$Path) {
    if (-not $IsWindows) {
        [IO.File]::SetUnixFileMode($Path, [IO.UnixFileMode]'UserRead, UserWrite, UserExecute')
    }
}

function Seed([string]$Name, [ValidateSet('empty','same','different')] [string]$Model) {
    [IO.File]::Copy((Join-Path $captured "store-list-${Name}-1.stdout"), (Join-Path $state "$Name.store.json"))
    if ($Model -ne 'empty') {
        $json = [IO.File]::ReadAllText((Join-Path $captured 'model-get-json.stdout'))
        if ($Model -eq 'different') { $json = $json.Replace('"tenant"', '"different"') }
        Write-TestFile (Join-Path $state "$Name.model.json") $json
    }
}

function Run {
    param(
        [string[]]$Argv = @('apply'), [hashtable]$Extra = @{}, [string]$Scenario = $caseId,
        [int]$Code = 0, [int]$Creates = 0, [int]$Writes = 0, [int]$Changes = 0,
        [string[]]$Patterns = @(), [string]$LastCommand = [regex]::Escape($Argv[0])
    )
    $start = [Diagnostics.ProcessStartInfo]::new($bash)
    $start.UseShellExecute = $false
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.StandardOutputEncoding = [Text.Encoding]::UTF8
    $start.StandardErrorEncoding = [Text.Encoding]::UTF8
    $start.WorkingDirectory = $state
    $start.Environment.Clear()
    $envMap = @{
        HOME = Bash-Path $state
        TMP = Bash-Path $state
        TEMP = Bash-Path $state
        TMPDIR = Bash-Path $state
        PATH = $(if ($IsWindows) { Split-Path -Parent $bash } else { '/usr/bin:/bin' })
        LC_ALL = 'C'
        JT_FGA_BIN = Bash-Path $fake
        JT_JQ_BIN = Bash-Path $jq
        JT_FAKE_STATE = Bash-Path $state
        JT_FAKE_CASE = $Scenario
        FGA_API_URL = 'http://127.0.0.1:18080'
        FGA_API_TOKEN = $token
    }
    if ($IsWindows) {
        # B1-5: Windows CLI가 찾는 홈 · 설정 위치를 상태/로그와 분리한다.
        $profileDir = [IO.Directory]::CreateDirectory((Join-Path $state 'empty-profile')).FullName
        Check ([IO.Directory]::GetFileSystemEntries($profileDir).Length -eq 0) '격리한 CLI 설정 디렉터리가 비어 있어야 함'
        $envMap.HOME = Bash-Path $profileDir
        $envMap.APPDATA = $envMap.HOME
        $envMap.USERPROFILE = $envMap.HOME
        $envMap.SYSTEMROOT = $env:SYSTEMROOT
        $envMap.WINDIR = $env:WINDIR
    }
    foreach ($key in $Extra.Keys) { $envMap[$key] = $Extra[$key] }
    foreach ($key in $envMap.Keys) {
        if ($null -ne $envMap[$key]) { $start.Environment[$key] = $envMap[$key] }
    }
    foreach ($arg in (@('--noprofile','--norc',(Bash-Path $subject)) + $Argv)) {
        $start.ArgumentList.Add($arg)
    }
    $log = Join-Path $state 'argv.log'
    $envLog = Join-Path $state 'env.log'
    Write-TestFile $log ''
    Write-TestFile $envLog ''
    $process = [Diagnostics.Process]::Start($start)
    try {
        $outTask = $process.StandardOutput.ReadToEndAsync()
        $errTask = $process.StandardError.ReadToEndAsync()
        if (-not $process.WaitForExit(120000)) {
            $process.Kill($true)
            $process.WaitForExit()
            throw '하네스 제한 시간(120초) 초과'
        }
        $stdout = $outTask.GetAwaiter().GetResult()
        $stderr = $errTask.GetAwaiter().GetResult()
        $actual = $process.ExitCode
    } finally { $process.Dispose() }
    $script:calls = @([IO.File]::ReadAllLines($log))
    $envLines = @([IO.File]::ReadAllLines($envLog))
    $secrets = @($token)
    # 한 자리 잘못된 입력은 변경 수(0) 등 계약 문자와 겹친다. 값 자체를 되돌리는 진단을 따로 본다.
    if ($envMap.FGA_API_TOKEN -and $envMap.FGA_API_TOKEN.Length -gt 1) {
        $secrets += $envMap.FGA_API_TOKEN
    }
    foreach ($value in $secrets) {
        if (-not $value) { continue }
        Check (-not ($stdout + $stderr).Contains($value)) '출력에 입력 토큰이 있음'
        Check (-not (($calls + $envLines) -join "`n").Contains($value)) '가짜 fga 호출 기록에 토큰이 있음'
    }
    Check (-not ($calls -match '(?:^|\t)--api-token(?:=|\t|$)')) '토큰 인자가 기록됨'
    Check ($stdout -cnotmatch '[^\x20-\x7E\n]' -and $stderr.Length -eq 0) 'stdout에 제어/비ASCII 문자가 있거나 stderr가 비어 있지 않음'
    Check ($stdout.EndsWith("`n")) '마지막 줄이 끝나지 않음'
    $script:rows = @($stdout.Substring(0, $stdout.Length - 1) -csplit "`n")
    $label = if ($Code -eq 0) { 'OK' } else { 'FAIL' }
    Check ($actual -eq $Code) "exit $actual (기대 $Code), 끝 줄 $($rows[-1])"
    Check ($rows[-1] -cmatch "^RESULT: $label (?:$LastCommand) -- [!-~][ -~]*$") "끝 줄 불일치: $($rows[-1])"
    Check (@($rows -cmatch '^RESULT:').Count -eq 1) 'RESULT 줄 수'
    Check (@($calls -cmatch '^store\tcreate(?:\t|$)').Count -eq $Creates) "store create 호출 수 (기대 $Creates)"
    Check (@($calls -cmatch '^model\twrite(?:\t|$)').Count -eq $Writes) "model write 호출 수 (기대 $Writes)"
    Check (@($envLines).Count -eq $calls.Count) 'fga 환경 키 기록 수'
    foreach ($line in $envLines) {
        Check ($line -cmatch '(^| )FGA_API_TOKEN( |$)') 'fga에 토큰 미전달'
        Check ($line -cnotmatch '=') 'fga 환경 기록에 값 포함'
    }
    if ($Code -eq 0) { Check (@($rows -cmatch '^FAIL ').Count -eq 0) '성공 중 FAIL 줄' }
    else { Check (@($rows -cmatch '^FAIL .+: .+').Count -gt 0) '실패 진단 줄 누락' }
    if ($Changes -ge 0) {
        Check (@($rows -ceq "changes this run: $Changes").Count -eq 1) "변경 수 줄 누락 (기대 $Changes)"
        Check (@($rows -cmatch '^INFO changed:').Count -eq $Changes) "완료한 변경 기록 수 (기대 $Changes)"
    }
    foreach ($pattern in $Patterns) { Require-Line $pattern }
}

function Require-Line([string]$Pattern) {
    Check (@($rows -cmatch $Pattern).Count -eq 1) "기대 출력 한 줄: $Pattern"
}

function Require-LastCall([string]$Pattern) {
    Check ($calls.Count -gt 0 -and $calls[-1] -cmatch $Pattern) "마지막 fga 호출: $Pattern"
}

function No-Calls { Check ($calls.Count -eq 0) 'fga 호출이 발생함' }

function Check-Stores([string]$Dev, [string]$Prod) {
    foreach ($pair in @(@('jt-dev',$Dev), @('jt-prod',$Prod))) {
        $name, $verdict = $pair
        if ($verdict -eq 'absent') {
            Check (@($rows -cmatch "^STORE $name ").Count -eq 0) "없는 store의 STORE 줄: $name"
        } else {
            $store = Get-Content -Raw -LiteralPath (Join-Path $captured "store-list-${name}-1.stdout") | ConvertFrom-Json
            Require-Line "^STORE $name $($store.stores[0].id)$"
        }
        if ($verdict -in @('same','written')) {
            $expected = Get-Content -Raw -LiteralPath (Join-Path $captured 'model-write.stdout') | ConvertFrom-Json
            Require-Line "^MODEL $name $verdict $($expected.authorization_model_id)$"
        } else {
            Check (@($rows -cmatch "^MODEL $name ").Count -eq 0) "확인되지 않은 MODEL 줄: $name"
        }
    }
}

function Case([string]$Id, [scriptblock]$Body) {
    try {
        Check ([IO.File]::Exists($subject)) 'script missing'
        Check ([IO.File]::Exists($bash)) 'bash missing'
        Check ([IO.File]::Exists($jq)) 'jq missing (JT_JQ_BIN 또는 PATH 확인)'
        $state = [IO.Directory]::CreateDirectory((Join-Path $scratch $Id)).FullName
        $caseId = $Id
        & $Body
        $script:pass++
        Write-Host "PASS $Id"
    } catch {
        $script:fail++
        Write-Host "FAIL $Id -- $($_.Exception.Message)"
    }
}

$bash = (Get-Command bash -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if ($IsWindows) {
    $git = (Get-Command git -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    if ($git) {
        $gitParent = Split-Path -Parent (Split-Path -Parent $git)
        foreach ($root in @($gitParent,(Split-Path -Parent $gitParent))) {
            $gitBash = Join-Path $root 'usr/bin/bash.exe'
            if ([IO.File]::Exists($gitBash)) { $bash = $gitBash; break }
        }
    }
}
$jq = $env:JT_JQ_BIN
if (-not $jq) { $jq = (Get-Command jq -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source }
if (-not $jq -and $IsWindows) { $jq = Join-Path $repo '.superpowers/t047/g3/bin/jq.exe' }

$tempParent = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\','/')
$scratch = [IO.Directory]::CreateTempSubdirectory('jt-t082-stores-').FullName
try {
    $fake = Join-Path $scratch 'fake-fga.sh'
    # 가짜의 형제 디렉터리 captured/를 유지하고 POSIX 실행 권한은 임시 사본에만 준다.
    if ([IO.File]::Exists($subject)) {
        [IO.File]::Copy((Join-Path $fixtures 'fake-fga.sh'), $fake)
        Set-Executable $fake
        $copy = [IO.Directory]::CreateDirectory((Join-Path $scratch 'captured')).FullName
        foreach ($file in [IO.Directory]::EnumerateFiles($captured)) {
            [IO.File]::Copy($file, (Join-Path $copy ([IO.Path]::GetFileName($file))))
        }
    }
    Case s01 {
        Run -Argv status -Patterns '^INFO .*jt-dev.*absent','^INFO .*jt-prod.*absent','^PLAN create:2 write:2$'
        Check-Stores absent absent
    }
    Case s02 {
        Run -Creates 2 -Writes 2 -Changes 4
        Check-Stores written written
    }
    Case s03 {
        Run -Creates 2 -Writes 2 -Changes 4
        Run
        Check-Stores same same
        foreach ($call in @('model\tget','model\ttransform\t--input-format\tjson')) {
            Check (@($calls -cmatch $call).Count -ge 2) "서버 모델 왕복 호출: $call"
        }
    }
    Case s04 {
        Seed jt-dev same
        Run -Creates 1 -Writes 1 -Changes 2
        Check-Stores same written
    }
    Case s05 {
        Seed jt-dev same
        Seed jt-prod different
        Run -Writes 1 -Changes 1
        Check-Stores same written
    }
    Case s06 {
        Run -Code 1 -Patterns '^FAIL store jt-dev: 2 stores with the same name.+resolve by hand'
        Require-LastCall '^store\tlist\t'
        Run -Code 1 -Scenario s06-late
        Require-LastCall '^store\tlist\t--name\tjt-prod\t'
    }
    Case s07 {
        Run -Code 1
        Check ($calls.Count -eq 1 -and $calls[0] -ceq 'version') '판 오류 뒤 추가 호출'
    }
    Case s08 {
        Run -Code 1 -Extra @{ FGA_API_URL = 'http://198.51.100.7:8080' }
        No-Calls
    }
    Case s09 {
        foreach ($value in @($null, $token.Substring(0,42), 'PLACEHOLDER-T044-SENTINEL', 'PLACEHOLDER-'.PadRight(43,'x'))) {
            Run -Code 1 -Extra @{ FGA_API_TOKEN = $value }
            No-Calls
        }
        Run -Code 1 -Extra @{ FGA_API_TOKEN = '0' }
        Check (-not ($rows -cmatch '^FAIL .+: 0$')) '부적합한 짧은 입력을 진단에 그대로 출력'
        No-Calls
    }
    Case s10 {
        foreach ($name in @('FGA_STORE_ID','fGa_Future_Setting')) {
            Run -Code 1 -Extra @{ $name = 't082-synthetic-injection' }
            No-Calls
        }
    }
    Case s11 {
        $osConfig = [IO.Directory]::CreateDirectory((Join-Path $state 'config')).FullName
        $profileRoot = [IO.Directory]::CreateDirectory((Join-Path $state 'profile')).FullName
        $configEnv = @{ APPDATA = Bash-Path $osConfig; USERPROFILE = Bash-Path $profileRoot; HOME = Bash-Path $profileRoot; XDG_CONFIG_HOME = Bash-Path $osConfig }
        $fgaConfig = [IO.Directory]::CreateDirectory((Join-Path $osConfig 'fga')).FullName
        foreach ($dir in @($osConfig,$fgaConfig,$profileRoot)) {
            foreach ($file in @('.fga.yaml','.fga.yml')) {
                $path = Join-Path $dir $file
                Write-TestFile $path ''
                Run -Code 1 -Extra $configEnv
                No-Calls
                [IO.File]::Delete($path)
            }
        }
    }
    Case s12 {
        Run -Code 1 -Patterns '^INFO .*unauthenticated'
        Require-LastCall '^store\tlist\t'
    }
    Case s13 {
        foreach ($scenario in @('s13','s13-schema','s13-nul')) {
            Run -Code 1 -Scenario $scenario
            Require-LastCall '^store\tlist\t'
        }
    }
    Case s14 {
        Run -Code 1 -Creates 1 -Changes 1 -Patterns '^INFO changed: create jt-dev$'
        Require-LastCall '^store\tcreate\t'
    }
    Case s15 {
        Run -Code 1 -Creates 1 -Writes 1 -Changes 1 -Patterns '^INFO changed: create jt-dev$'
        Require-LastCall '^model\twrite\t'
    }
    Case s16 {
        Run -Code 1 -Creates 1 -Writes 1 -Changes 2
        Require-LastCall '^model\ttransform\t'
    }
    Case s17 {
        Seed jt-dev empty
        Run -Argv status -Patterns '^PLAN create:1 write:2$'
        Check-Stores pending absent
        foreach ($scenario in @('s17-missing','s17-wrong-type')) {
            Run -Code 1 -Scenario $scenario
            Require-LastCall '^model\tlist\t'
        }
    }
    Case s18 {
        Run -Code 1
        Require-LastCall '^model\ttransform\t'
    }
    Case s19 {
        $badJq = Join-Path $state 'bad-jq.sh'
        Write-TestFile $badJq "#!/usr/bin/env bash`nprintf 't082-synthetic-wrong-tool\n'`n"
        Set-Executable $badJq
        Run -Code 1 -Extra @{ JT_JQ_BIN = Bash-Path $badJq }
        No-Calls
    }
    Case s20 {
        Seed jt-dev different
        Run -Argv status -Patterns '^PLAN create:1 write:2$'
        Check-Stores pending absent
    }
    Case s21 {
        Run -Code 2 -Argv unknown -LastCommand '(?:unknown|usage)' -Changes -1
        No-Calls
        Run -Code 2 -Argv @('status','extra') -LastCommand '(?:status|usage)' -Changes -1
        No-Calls
    }
    Case s22 {
        Seed jt-dev same
        Seed jt-prod same
        Run -Argv status -Patterns '^PLAN create:0 write:0$'
        Check-Stores same same
    }
    Case s23 {
        Run -Code 1 -Patterns '^INFO .*\[redacted\]'
        Require-LastCall '^store\tlist\t'
        Check (@($rows -cmatch '^FAIL ').Count -ge 2) '명령 실패와 자격 노출 진단'
        Run -Code 1 -Scenario s23-success -Patterns '^INFO .*\[redacted\]'
        Require-LastCall '^store\tlist\t'
        $diagnostic = @($rows -cmatch '^INFO .*\[redacted\]')[0]
        Check ($diagnostic -cmatch '\?' -and $diagnostic -cnotmatch 'x{201}') 'stderr 정제 · 200자 제한'
        Run -Code 1 -Scenario s23-late -Patterns '^FAIL .*\[redacted\]'
        Require-LastCall '^store\tlist\t'
    }
    Case s24 {
        Run -Code 1
        Require-LastCall '^store\tlist\t'
    }
    Case s37 {
        foreach ($name in @('get', 'tr')) {
            Check ([IO.File]::Exists((Join-Path $captured "$name.dsl"))) "캡처 누락: $name.dsl"
            $source = Join-Path $captured "$name.argv"
            Check ([IO.File]::Exists($source)) "캡처 출처 명령 누락: $name.argv"
            $expected = @('model', 'transform', '--input-format', 'json', '--file', "$name.json", '') -join "`n"
            Check ([IO.File]::ReadAllText($source) -ceq $expected) "캡처 출처 명령 불일치: $name.argv"
        }
    }
    Case s25 {
        $hashes = @{}
        foreach ($entry in [IO.File]::ReadAllLines((Join-Path $captured 'MANIFEST.sha256'))) {
            Check ($entry -cmatch '^([0-9a-f]{64})  ([a-z0-9.-]+)$') 'MANIFEST 행 꼴'
            $digest, $name = $Matches[1], $Matches[2]
            Check (-not $hashes.ContainsKey($name)) 'MANIFEST 중복'
            $hashes[$name] = $digest
            Check ((Get-FileHash -LiteralPath (Join-Path $captured $name)).Hash -eq $digest) "캡처 해시: $name"
        }
        Check ($hashes.Count -eq ([IO.Directory]::GetFiles($captured).Length - 1)) 'MANIFEST 캡처 누락'
        $scriptText = [IO.File]::ReadAllText($subject)
        Check ($scriptText.StartsWith("#!/usr/bin/env bash`n")) 'bash shebang'
        Check ($scriptText -cmatch '(?m)^set -euo pipefail$') '엄격한 bash 옵션'
        $source = ($scriptText -csplit "`n" | Where-Object { $_ -cnotmatch '^\s*#' }) -join "`n"
        Check ($source -cnotmatch '--api-token|\b(?:vault|kubectl)\b|\bexport\s+FGA_API_TOKEN') '스크립트의 금지 명령 또는 토큰 export'
        $invoke = @($source -csplit "`n" | Where-Object { $_ -cmatch '/usr/bin/timeout\s+-k\s+5\s+' })
        Check ($invoke.Count -ge 1) 'fga 호출 제한 시간 누락'
        foreach ($line in $invoke) {
            Check ($line -cmatch 'FGA_API_TOKEN="\$[^"]+"\s+/usr/bin/timeout\s+-k\s+5\s+\S+\s+"\$(?:fga|JT_FGA_BIN)"') 'fga 호출별 토큰 대입'
        }
        Check ($source -cnotmatch '(?m)(?:^\s*|[;|&({]\s*|\b(?:then|do|if|exec|command)\s+)"?\$(?:fga|JT_FGA_BIN)\b') '시간 제한을 거치지 않는 직접 fga 호출'
        $head = ($scriptText -split '(?m)^(?!#|\s*$)', 2)[0]
        foreach ($item in @('T082','Git Bash','FGA_API_URL','FGA_API_TOKEN','JT_FGA_BIN','JT_JQ_BIN','status','apply','RESULT:','Vault|vault|볼트')) {
            Check ($head -imatch $item) "머리 주석 누락: $item"
        }
        Run -Argv status -Patterns '^PLAN create:2 write:2$'
    }
    Case s38 {
        $scriptText = [IO.File]::ReadAllText($subject)
        $head = ($scriptText -split '(?m)^(?!#|\s*$)', 2)[0]
        $excluded = ($head -split "`n" | Where-Object { $_ -match '하지 않는|하지 않는다|제외' }) -join ' '
        $items = @('Vault', 'kubectl', 'port-forward', 'store 삭제', '튜플 쓰기', '모델 여러 판 정리', '--api-token 인자')
        $missing = @($items | Where-Object { -not $excluded.Contains($_) })
        Check ($missing.Count -eq 0) "머리 주석의 제외 항목 누락: $($missing -join ', ')"
        Check ($head -cmatch '\.claude/rules/infra\.md:31[-–]33' -and $head -match '예외') '머리 주석의 노드 실행 예외 근거 누락'
        Check ($head -match '루프백 port-forward') '머리 주석의 워크스테이션 실행 이유 누락'
    }
    Case s26 {
        foreach ($name in @('VAULT_TOKEN','VAULT_ADDR','vAuLt_future','KUBECONFIG','ENV')) {
            Run -Code 1 -Extra @{ $name = 't082-synthetic-env' }
            No-Calls
        }
    }
    Case s27 {
        foreach ($extra in @(@{ SHELLOPTS = 'xtrace' }, @{ BASH_ENV = '/dev/null' })) {
            Run -Code 1 -Extra $extra
            No-Calls
        }
    }
    Case s36 {
        Run -Argv @('status') -Extra @{ 'BASH_FUNC_t082_synthetic_noop%%' = '() { :; }' } -Code 1 -Patterns '^FAIL environment: unexpected environment setting$'
        No-Calls
    }
    Case s28 {
        $jqShim = Join-Path $state 'observe-jq.sh'
        $shim = @'
#!/usr/bin/env bash
printf 'called\n' >> "$JT_FAKE_STATE/jq.log"
if [[ -v FGA_API_TOKEN ]]; then printf 'leak\n' >> "$JT_FAKE_STATE/jq.log"; fi
exec "$JT_REAL_JQ" "$@"
'@
        Write-TestFile $jqShim ($shim.Replace("`r","") + "`n")
        Set-Executable $jqShim
        Run -Argv status -Extra @{ JT_JQ_BIN = Bash-Path $jqShim; JT_REAL_JQ = Bash-Path $jq } -Patterns '^PLAN create:2 write:2$'
        $observed = [IO.File]::ReadAllLines((Join-Path $state 'jq.log'))
        Check ($observed.Count -gt 1 -and -not ($observed -cne 'called')) '버전 확인 · JSON 판정의 jq 환경 격리'
        Check ($calls.Count -gt 0) '토큰 전달을 관찰할 fga 호출 없음'
        if ($IsWindows) {
            foreach ($callEnv in [IO.File]::ReadAllLines((Join-Path $state 'env.log'))) {
                $keys = $callEnv -csplit ' '
                Check ($keys -ccontains 'APPDATA' -and $keys -ccontains 'USERPROFILE') 'fga의 Windows 설정 경로 환경 키'
            }
        }
    }
    Case s29 {
        Run -Code 1
        Require-LastCall '^store\tlist\t--name\tjt-dev\t--max-pages\t20$'
    }
    Case s30 {
        Run -Code 1
        Require-LastCall '^store\tlist\t--name\tjt-dev\t--max-pages\t20$'
    }
    Case s31 {
        # 작업 디렉터리의 상위에 이미 실행 가능한 가짜 fga가 있다.
        foreach ($extra in @(@{JT_FGA_BIN='../fake-fga.sh'}, @{JT_FGA_BIN=$null}, @{JT_JQ_BIN=$null})) {
            Run -Code 1 -Extra $extra -Patterns '^FAIL tools: absolute executable path required$'
            No-Calls
        }
    }
    Case s35 {
        $localFake = Join-Path $state 'fake-fga.sh'
        Write-TestFile $localFake ('#!/usr/bin/env bash' + "`n" + 'exec "${BASH_SOURCE[0]%/*}/../fake-fga.sh" "$@"' + "`n")
        Set-Executable $localFake
        Check ([IO.File]::Exists($localFake)) '상대 경로 검사에 쓸 fake-fga.sh가 작업 디렉터리에 없음'
        # 같은 파일을 절대 경로로 실행해 파일 존재 · 실행 권한 · 응답을 먼저 확인한다.
        Run -Argv status -Extra @{ JT_FGA_BIN = Bash-Path $localFake } -Patterns '^PLAN create:2 write:2$'
        $systemPath = if ($IsWindows) { Split-Path -Parent $bash } else { '/usr/bin:/bin' }
        $testPath = $state + [IO.Path]::PathSeparator + $systemPath
        $rejected = @('fake-fga.sh', './fake-fga.sh')
        if ($IsWindows) { $rejected += $localFake.Replace('/', '\') }
        foreach ($path in $rejected) {
            Run -Argv status -Code 1 -Extra @{ JT_FGA_BIN = $path; PATH = $testPath } -Patterns '^FAIL tools: absolute executable path required$'
            No-Calls
        }
    }
    Case s32 {
        Run -Argv status -Patterns '^PLAN create:1 write:2$'
        Check-Stores pending absent
        Run -Code 1 -Writes 1
        Require-LastCall '^model\twrite\t'
        Run -Argv status -Patterns '^PLAN create:2 write:2$'
        Check-Stores absent absent
    }
    Case s33 {
        foreach ($value in @('0','301','01','bad')) {
            Run -Code 1 -Extra @{ JT_FGA_CALL_TIMEOUT_S = $value }
            No-Calls
        }
        $watch = [Diagnostics.Stopwatch]::StartNew()
        Run -Code 1 -Extra @{ JT_FGA_CALL_TIMEOUT_S = '2' } -Patterns '^FAIL .*fga-timeout'
        Check ($watch.Elapsed.TotalSeconds -lt 20) '2초 제한 시간이 작동하지 않음'
        Check ($calls.Count -eq 1 -and $calls[0] -ceq 'version') 'timeout 뒤 후속 fga 호출'
        $sleepPid = [IO.File]::ReadAllText((Join-Path $state 'sleep.pid')).Trim()
        Check ($sleepPid -match '^[1-9][0-9]*$') '가짜 fga PID 측정'
        & $bash --noprofile --norc -c 'test ! -d "/proc/$1"' _ $sleepPid
        Check ($LASTEXITCODE -eq 0) 'timeout 뒤 남은 가짜 fga 프로세스'
        Run -Code 1 -Scenario s33-killed -Patterns '^FAIL .*fga-timeout'
        Check ($calls.Count -eq 1 -and $calls[0] -ceq 'version') 'SIGKILL 뒤 후속 fga 호출'
    }
    Case s34 {
        foreach ($scenario in @('s34-plain','s34-patch')) {
            Run -Code 1 -Scenario $scenario
            Check ($calls.Count -eq 1 -and $calls[0] -ceq 'version') '잘못된 판 꼴 뒤 후속 호출'
        }
    }
} finally {
    # CreateTempSubdirectory가 이번 실행에 발급한 경로만 정리한다.
    $scratchInfo = [IO.DirectoryInfo]::new($scratch)
    if ($scratchInfo.Parent.FullName -eq $tempParent -and $scratchInfo.Name.StartsWith('jt-t082-stores-')) {
        $scratchInfo.Delete($true)
    }
}
Write-Host "$pass passed, $fail failed"
if ($fail -gt 0 -or $pass -ne 38) { exit 1 }
exit 0
