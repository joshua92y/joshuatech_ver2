# T082 CI와 인가 모델 시험의 정적 계약. 외부 도구 없이 모든 사례를 판정한다.
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
# YAML 원문에서는 유니코드 C·Z 범주 중 ASCII 공백(U+0020)만 허용한다.
$forbiddenYamlCharacters = '[\p{C}\p{Z}-[ ]]'

function Assert-Case([string]$id, [bool]$ok, [string]$detail) {
    [pscustomobject]@{ Id = $id; Ok = $ok; Detail = $detail }
}

function Test-Same([string]$actual, [string]$expected) {
    [string]::Equals($actual, $expected, [StringComparison]::Ordinal)
}

function Test-HasLine([string[]]$lines, [string]$expected) {
    [Array]::IndexOf($lines, $expected) -ge 0
}

function Test-SameLines([string[]]$actual, [string[]]$expected) {
    [Linq.Enumerable]::SequenceEqual[string]($actual, $expected, [StringComparer]::Ordinal)
}

# 같은 머리 줄이 둘이면 어느 쪽도 증거로 쓰지 않는다.
function Get-BlockLines([string[]]$lines, [string]$header) {
    $start = [Array]::IndexOf($lines, $header)
    if ($start -lt 0 -or $start -ne [Array]::LastIndexOf($lines, $header)) { return }
    $indent = $header.Length - $header.TrimStart([char]' ').Length
    for ($i = $start + 1; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -cnotmatch '^[ \t]*(?:#|$)' -and
            $line.Length - $line.TrimStart([char]' ').Length -le $indent) { break }
        $lines[$i]
    }
}

function Get-WorkflowLines([string[]]$source, [switch]$KeepRunComments) {
    # YAML 키의 줄 끝 주석과 run 블록의 명령은 문법이 다르다. 명령 뒤 문자는 그대로 대조한다.
    $runIndent = -1
    foreach ($line in $source) {
        $indent = $line.Length - $line.TrimStart([char]' ').Length
        if ($line -cmatch '^[ \t]*(?:#|$)') {
            if ($KeepRunComments -and $runIndent -ge 0 -and $indent -gt $runIndent) { $line }
            continue
        }
        if ($runIndent -ge 0 -and $indent -gt $runIndent) {
            $line
            continue
        }
        $yaml = ($line -creplace '[ \t]+#.*$', '').TrimEnd([char[]]" `t")
        $runIndent = if ($yaml -cmatch '^ +run: \|$') { $indent } else { -1 }
        $yaml
    }
}

function Invoke-WorkflowCases([string[]]$source) {
    $lines = @(Get-WorkflowLines $source)
    $rootKeys = [string[]]@($lines -cmatch '^[^ \t]' -creplace ':.*$', '')
    $rootSet = [Collections.Generic.HashSet[string]]::new($rootKeys, [StringComparer]::Ordinal)
    Assert-Case 'workflow-keys' ($rootKeys.Count -eq 5 -and $rootSet.SetEquals([string[]]@(
        'name', 'on', 'permissions', 'concurrency', 'jobs'))) '워크플로 최상위 키 다섯 개만 허용한다'
    $jobs = @(Get-BlockLines $lines 'jobs:')
    $jobIds = @($jobs -cmatch '^  \S')
    $job = @(Get-BlockLines $jobs '  authz-model:')
    $hasJob = $job.Count -gt 0
    Assert-Case 'job-1' $hasJob 'jobs 아래 authz-model이 정확히 하나여야 한다'
    Assert-Case 'job-2' ($hasJob -and $jobIds.Count -ge 2 -and
        (Test-Same $jobIds[-2] '  events-test:') -and (Test-Same $jobIds[-1] '  authz-model:')) '마지막 두 잡의 순서'

    $rawHeader = @($source -cmatch '^  authz-model:[ \t]*(?:#.*)?$')
    $rawJob = @(if ($rawHeader.Count -eq 1) {
        $rawHeader[0]
        # 들여쓰기 없는 금지 문자 줄도 검사한다. 다음 잡이나 최상위 키에서만 원문 범위를 끝낸다.
        for ($i = [Array]::IndexOf($source, $rawHeader[0]) + 1; $i -lt $source.Count; $i++) {
            if ($source[$i] -cmatch '^(?:  )?[A-Za-z0-9_-]+:(?:[ \t]|$)') { break }
            $source[$i]
        }
    })
    # Actions가 run 문자열을 셸보다 먼저 해석하므로 셸 주석도 표현식 검사에 포함한다.
    $jobText = @(Get-WorkflowLines $rawJob -KeepRunComments)
    Assert-Case 'job-expressions' ($jobText.Count -gt 0 -and @($jobText -imatch 'secrets\.|\$\{\{').Count -eq 0) '잡에 시크릿 참조나 Actions 표현식이 없어야 한다'
    Assert-Case 'job-characters' ($rawJob.Count -gt 0 -and @($rawJob -cmatch $forbiddenYamlCharacters).Count -eq 0) '잡 원문에서 유니코드 C·Z 범주에 속한 문자는 ASCII 공백만 허용한다'
    Assert-Case 'job-keys' (Test-SameLines @($job -cmatch '^ {4}[^ ]') @(
        '    runs-on: ubuntu-24.04-arm', '    timeout-minutes: 10', '    env:', '    steps:')) '잡 설정 네 줄의 값과 순서'

    $permissions = @(Get-BlockLines $lines 'permissions:')
    Assert-Case 'permissions' ($hasJob -and @($lines -cmatch '^permissions:').Count -eq 1 -and
        (Test-SameLines $permissions @('  contents: read')) -and
        @($job -cmatch '^    permissions:').Count -eq 0) '워크플로 contents: read만 상속해야 한다'
    Assert-Case 'runner' ((Test-HasLine $job '    runs-on: ubuntu-24.04-arm') -and
        (Test-HasLine $job '    timeout-minutes: 10')) 'ARM64 러너와 10분 제한'
    Assert-Case 'required-steps' ($hasJob -and @($job -cmatch '^ +(if|continue-on-error|shell):|^ {6,}env:').Count -eq 0) '단계의 생략, 실패 무시, 환경 변수 덮어쓰기를 막는다'

    $envLines = @(Get-BlockLines $job '    env:')
    $sha = '3f46537538e708ed416e797ec8fe902f3fc940b5279eb1b94dbb0200dca967e5'
    $versionPinned = Test-HasLine $envLines '      FGA_VERSION: 0.9.0'
    $shaPinned = Test-HasLine $envLines "      FGA_SHA256: $sha"
    Assert-Case 'env-keys' ($envLines.Count -eq 2 -and $versionPinned -and $shaPinned) '잡 환경에는 버전과 자산 해시 두 줄만 허용한다'
    Assert-Case 'version-pin' (@($envLines -cmatch '^      FGA_VERSION:').Count -eq 1 -and
        $versionPinned) '잡 환경에서 fga 0.9.0을 한 번 고정해야 한다'
    Assert-Case 'sha-pin' (@($envLines -cmatch '^      FGA_SHA256:').Count -eq 1 -and
        $shaPinned -and $sha -cmatch '^[0-9a-f]{64}$') 'linux_arm64 릴리스 자산의 고정 SHA-256'

    $designPath = Join-Path $repo 'specs/003-platform-foundation/design/t082-design.md'
    $d9 = if (Test-Path -LiteralPath $designPath -PathType Leaf) {
        [regex]::Match([IO.File]::ReadAllText($designPath), '(?ms)^### D9 .*?(?=^### D10 )').Value
    }
    $designPins = [regex]::Matches([string]$d9, '(?m)^ +FGA_SHA256: (\S+)|windows_amd64\.tar\.gz` sha256 = `([^`\s]+)`')
    Assert-Case 'design-sha' ($hasJob -and $designPins.Count -eq 2 -and
        (Test-Same $designPins[0].Groups[1].Value $sha) -and
        $designPins[1].Groups[2].Value -cmatch '^[0-9a-f]{64}$') 'D9의 Linux · Windows 자산 해시는 각각 소문자 hex 64자리여야 한다'

    $steps = @(Get-BlockLines $job '    steps:')
    $stepHeaders = @($steps -cmatch '^      - ')
    $checkout = '      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1'
    $installHeader = '      - name: fga 설치(버전 고정 + sha256 대조)'
    $validateHeader = '      - name: 모델 validate'
    $testHeader = '      - name: 모델 test'
    Assert-Case 'steps' (Test-SameLines $stepHeaders @($checkout, $installHeader, $validateHeader, $testHeader)) 'SHA 고정 checkout → 설치 → validate → test'
    $checkoutConfig = @(Get-BlockLines $steps $checkout)
    $checkoutWith = @(Get-BlockLines $checkoutConfig '        with:')
    Assert-Case 'checkout' (Test-SameLines $checkoutWith @('          persist-credentials: false')) 'checkout 자격 증명을 남기면 안 된다'
    $badRunKeys = @(foreach ($header in @($installHeader, $validateHeader, $testHeader)) {
        $config = @(Get-BlockLines $steps $header)
        if (-not (Test-SameLines @($config -cmatch '^ {8}[^ ]') @('        run: |'))) { $header }
    })
    Assert-Case 'step-keys' ((Test-SameLines $checkoutConfig @('        with:', '          persist-credentials: false')) -and
        $badRunKeys.Count -eq 0) 'checkout에는 uses와 with, 실행 단계에는 name과 run만 허용한다'

    $install = @(Get-BlockLines @(Get-BlockLines $steps $installHeader) '        run: |')
    $validate = @(Get-BlockLines @(Get-BlockLines $steps $validateHeader) '        run: |')
    $test = @(Get-BlockLines @(Get-BlockLines $steps $testHeader) '        run: |')
    $installBody = $install.ForEach({ $_.TrimStart([char]' ') }) -join "`n"
    $validateBody = $validate.ForEach({ $_.TrimStart([char]' ') }) -join "`n"
    $testBody = $test.ForEach({ $_.TrimStart([char]' ') }) -join "`n"

    $assetCall = 'fetch "https://github.com/openfga/cli/releases/download/v${FGA_VERSION}/fga_${FGA_VERSION}_linux_arm64.tar.gz" fga.tar.gz "$FGA_SHA256"'
    $curl = 'curl -fsSL --proto ''=https'' --proto-redir ''=https'' --retry 3 --connect-timeout 10 --max-time 120 -o "$dl/$2" "$1"'
    $verify = 'printf ''%s  %s\n'' "$3" "$dl/$2" | sha256sum -c -'
    $extract = 'tar -xzf "$dl/fga.tar.gz" -C "$bin" fga'
    $installCommands = $installBody -split "`n"
    Assert-Case 'install-bin' ((Test-Same $installCommands[0] 'set -euo pipefail') -and
        (Test-HasLine $installCommands 'bin="$RUNNER_TEMP/bin"') -and (Test-HasLine $installCommands 'dl="$RUNNER_TEMP/dl"') -and
        (Test-HasLine $installCommands 'mkdir -p "$bin" "$dl"') -and (Test-HasLine $installCommands 'chmod 0755 "$bin/fga"')) '러너의 임시 디렉터리에 설치해야 한다'
    Assert-Case 'asset' (Test-HasLine $installCommands $assetCall) '지정된 OpenFGA 릴리스의 ARM64 자산과 체크섬으로 fetch를 호출해야 한다'
    Assert-Case 'https' (Test-HasLine $installCommands $curl) 'curl 최초 연결과 리다이렉트 모두 HTTPS로 제한해야 한다'
    $referenceJob = @(Get-BlockLines $jobs '  gitleaks:')
    $referenceFetch = @(Get-BlockLines $referenceJob '          fetch() {').ForEach({ $_.TrimStart([char]' ') })
    $installPrefix = @('set -euo pipefail', 'bin="$RUNNER_TEMP/bin"', 'dl="$RUNNER_TEMP/dl"',
        'mkdir -p "$bin" "$dl"', 'fetch() {') + $referenceFetch + @('}', $assetCall, $extract, 'chmod 0755 "$bin/fga"')
    Assert-Case 'checksum-before-extract' ((Test-HasLine $referenceFetch $verify) -and
        $installBody.StartsWith(($installPrefix -join "`n") + "`n", [StringComparison]::Ordinal)) 'gitleaks와 같은 fetch로 자산을 검증한 뒤에만 압축을 푼다'
    $versionCheck = @(
        'got=$("$bin/fga" version)'
        'expected=$(printf ''fga version v`%s` (commit: `4b10e119c40a02dac0a665c9f8516b2ea3a36291`, date: `2026-11-12T14:47:14Z`)'' "$FGA_VERSION")'
        'if [[ $got != "$expected" ]]; then'
        'printf ''::error::fga 버전 불일치: 실제 %q · 기대 %s\n'' "$got" "$expected"'
        'exit 1'
        'fi'
        'printf ''  %-12s %s\n'' fga "$got"'
    )
    Assert-Case 'installed-version' (Test-Same $installBody (($installPrefix + $versionCheck) -join "`n")) '설치한 바이너리의 판 출력이 실측값과 다르면 종료해야 한다'

    $binary = 'fga="$RUNNER_TEMP/bin/fga"'
    Assert-Case 'absolute-bin' ((Test-HasLine $validate "          $binary") -and (Test-HasLine $test "          $binary") -and
        @($job -cmatch 'GITHUB_PATH|^\s*fga\s').Count -eq 0) 'validate와 test는 각각 절대 경로의 fga를 실행해야 한다'
    $validateCommands = @('set -euo pipefail', $binary, 'out=$("$fga" model validate --file packages/authz/model.fga)',
        'printf ''%s\n'' "$out"', 'jq -e ''.is_valid == true'' <<<"$out" >/dev/null')
    Assert-Case 'validate' (Test-Same $validateBody ($validateCommands -join "`n")) 'validate의 종료 코드와 JSON의 is_valid를 모두 확인해야 한다'
    $testCommands = @('set -euo pipefail', $binary, '"$fga" model test --tests packages/authz/model.fga.yaml')
    Assert-Case 'test' (Test-Same $testBody ($testCommands -join "`n")) '같은 디렉터리의 모델 시험의 종료 코드를 그대로 써야 한다'
    Assert-Case 'external-files' ($hasJob -and @($job -cmatch '--allow-external-files').Count -eq 0) '모델 시험의 경로 제한을 유지해야 한다'
}

# D9의 블록 YAML만 읽는다. 목록 인덱스를 경로에 남겨 서로 다른 check 항목의 user와 assertions가 섞이지 않게 한다.
function Get-ModelTestDocument([string[]]$lines) {
    $values = [hashtable]::new([StringComparer]::Ordinal)
    $sizes = [hashtable]::new([StringComparer]::Ordinal)
    $kinds = [hashtable]::new([StringComparer]::Ordinal)
    $parents = [Collections.Generic.List[string]]::new()
    $parents.Add('model')
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -cmatch $forbiddenYamlCharacters) { throw "$($i + 1)행에 허용하지 않는 유니코드 문자가 있습니다." }
        $line = $lines[$i].TrimEnd([char]' ')
        $body = $line.TrimStart([char]' ')
        $indent = $line.Length - $body.Length
        if ($indent % 2) { throw "$($i + 1)행의 들여쓰기가 홀수입니다." }
        if ($body.Length -eq 0 -or $body.StartsWith('#', [StringComparison]::Ordinal)) { continue }
        $depth = [int]($indent / 2)
        if ($depth -ge $parents.Count) { throw "$($i + 1)행의 들여쓰기가 잘못되었습니다." }
        $parents.RemoveRange($depth + 1, $parents.Count - $depth - 1)
        $parent = $parents[$depth]
        $item = $body.StartsWith('- ', [StringComparison]::Ordinal)
        $kind = if ($item) { 'list' } else { 'map' }
        if ($kinds.ContainsKey($parent) -and $kinds[$parent] -ne $kind) { throw "$($i + 1)행에 목록과 매핑이 섞였습니다." }
        $kinds[$parent] = $kind
        if ($item) {
            $body = $body.Substring(2)
            $index = [int]$sizes[$parent]
            $sizes[$parent] = $index + 1
            $parent = "$parent[$index]"
        }
        # 최초의 ': ' 또는 줄 끝 ':'만 구분자다. 목록의 tenant:UUID는 스칼라로 남는다.
        $separator = [regex]::Match($body, ':(?: |$)')
        if ($separator.Success) {
            $key = $body.Substring(0, $separator.Index)
            if ($key -cnotmatch '^[a-zA-Z0-9_-]+$') { throw "$($i + 1)행의 키를 해석할 수 없습니다." }
            if ($item) {
                $kinds[$parent] = 'map'
                $parents.Add($parent)
            }
            $path = "$parent.$key"
            if ($values.ContainsKey($path)) { throw "$($i + 1)행의 키가 중복되었습니다." }
            $value = $body.Substring($separator.Index + 1).TrimStart([char]' ')
            if ($value.Length -eq 0) {
                if ($item) { throw "$($i + 1)행의 목록 매핑에는 첫 값이 필요합니다." }
                $values[$path] = $null
                $parents.Add($path)
                continue
            }
        } elseif ($item) {
            $path = $parent
            $value = $body
        } else {
            throw "$($i + 1)행에 매핑 키가 없습니다."
        }
        # 시험 자료의 일반 스칼라만 받는다. YAML 지시자·앵커·별칭·인용·흐름 표기를 해석하지 않는다.
        if ($value -cnotmatch '^[\p{L}\p{N}./_][\p{L}\p{N}.:/_ -]*$' -or $value -cmatch ':( |$)') {
            throw "$($i + 1)행의 스칼라 표기를 지원하지 않습니다."
        }
        $values[$path] = $value
    }
    if ($values.Count -eq 0 -or $kinds['model'] -ne 'map') { throw '모델 시험 최상위 매핑이 없습니다.' }
    return @{ Values = $values; Sizes = $sizes }
}

# 조건을 모두 만족하는 목록 원소 하나의 경로. 중복되거나 없으면 빈 문자열이므로 단언이 실패한다.
function Find-ModelItem($document, [string]$listPath, [hashtable]$fields) {
    $found = ''
    for ($index = 0; $index -lt $document.Sizes[$listPath]; $index++) {
        $path = "$listPath[$index]"
        $matchesAll = $true
        foreach ($key in $fields.Keys) {
            if (-not [string]::Equals($document.Values["$path.$key"], $fields[$key], [StringComparison]::Ordinal)) {
                $matchesAll = $false
                break
            }
        }
        if ($matchesAll) {
            if ($found) { return '' }
            $found = $path
        }
    }
    return $found
}

function Invoke-ModelTestCases([string[]]$source) {
    $document = @{ Values = @{}; Sizes = @{} }
    $problem = ''
    try {
        $document = Get-ModelTestDocument $source
    } catch {
        $problem = $_.Exception.Message
    }
    $invalidLines = @('map: {a: b}', 'list: [a]', 'block: |', 'block: >-', 'key: &name value', 'key: *name',
        'key: "a: b"', ' key: value', ' # comment', "`t# comment", 'no-key', '  orphan: value')
    foreach ($invalid in $invalidLines) {
        try {
            $null = Get-ModelTestDocument @('name: sample', $invalid)
            $problem += " 허용 밖의 줄을 받아들였습니다($invalid)."
        } catch {
            # 지원하지 않는 줄 하나라도 문서 전체를 실패시켜야 한다.
        }
    }
    Assert-Case 'parse-1' ($problem.Length -eq 0) $problem

    $tenantA = 'tenant:00000000-0000-4000-8000-00000000000a'
    $tenantB = 'tenant:00000000-0000-4000-8000-00000000000b'
    $values = $document.Values
    # 목록 번호만 접는다. 파서는 매핑·목록의 부모 키와 스칼라 목록 항목도 Values에 기록한다.
    $keyPaths = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($key in $values.Keys) { [void]$keyPaths.Add(($key -creplace '\[[0-9]+\]', '[]')) }
    $allowedPaths = [string[]]@(
        'model.name', 'model.model_file', 'model.tuples', 'model.tests',
        'model.tuples[].user', 'model.tuples[].relation', 'model.tuples[].object',
        'model.tests[].name', 'model.tests[].check', 'model.tests[].list_objects',
        'model.tests[].check[].user', 'model.tests[].check[].object', 'model.tests[].check[].assertions',
        'model.tests[].check[].assertions.owner', 'model.tests[].check[].assertions.member',
        'model.tests[].list_objects[].user', 'model.tests[].list_objects[].type', 'model.tests[].list_objects[].assertions',
        'model.tests[].list_objects[].assertions.owner', 'model.tests[].list_objects[].assertions.member',
        'model.tests[].list_objects[].assertions.owner[]', 'model.tests[].list_objects[].assertions.member[]'
    )
    Assert-Case 'model-keys' ($document.Sizes['model.tests'] -eq 1 -and $keyPaths.SetEquals($allowedPaths)) 'D9 시험 하나와 정해진 키 경로만 허용해야 합니다.'
    Assert-Case 'model-file' (Test-Same $values['model.model_file'] './model.fga') '같은 디렉터리의 model.fga를 지정해야 합니다.'
    $owner = Find-ModelItem $document 'model.tuples' @{ user = 'user:alice'; relation = 'owner'; object = $tenantA }
    $member = Find-ModelItem $document 'model.tuples' @{ user = 'user:bob'; relation = 'member'; object = $tenantA }
    Assert-Case 'model-tuples' ($owner -and $member -and $document.Sizes['model.tuples'] -eq 2) '테넌트 A에 alice의 owner와 bob의 member만 직접 부여해야 합니다.'

    $suite = Find-ModelItem $document 'model.tests' @{ name = 'owner-implies-member-and-tenant-isolation' }
    $cases = @(
        @{ id = 'owner-inherits-member'; user = 'user:alice'; object = $tenantA; owner = 'true'; member = 'true' }
        @{ id = 'direct-member'; user = 'user:bob'; object = $tenantA; owner = 'false'; member = 'true' }
        @{ id = 'non-member'; user = 'user:carol'; object = $tenantA; owner = 'false'; member = 'false' }
        @{ id = 'owner-other-tenant'; user = 'user:alice'; object = $tenantB; owner = 'false'; member = 'false' }
        @{ id = 'member-other-tenant'; user = 'user:bob'; object = $tenantB; owner = 'false'; member = 'false' }
    )
    foreach ($case in $cases) {
        $check = Find-ModelItem $document "$suite.check" @{ user = $case.user; object = $case.object }
        Assert-Case $case.id ($check -and (Test-Same $values["$check.assertions.owner"] $case.owner) -and
            (Test-Same $values["$check.assertions.member"] $case.member)) "[$($case.user), $($case.object)] owner=$($case.owner), member=$($case.member)"
    }
    $list = Find-ModelItem $document "$suite.list_objects" @{ user = 'user:alice'; type = 'tenant' }
    $ownerList = "$list.assertions.owner"
    Assert-Case 'parse-colon' ($owner -and $list -and (Test-Same $values["$owner.user"] 'user:alice') -and
        (Test-Same $values["${ownerList}[0]"] $tenantA)) 'user: user:alice와 목록의 - tenant:UUID에서 값의 콜론을 보존해야 합니다.'
    foreach ($relation in @('owner', 'member')) {
        $result = "$list.assertions.$relation"
        Assert-Case "list-objects-$relation" ($list -and $document.Sizes[$result] -eq 1 -and
            (Test-Same $values["${result}[0]"] $tenantA)) "alice의 $relation 목록은 테넌트 A 하나여야 합니다."
    }
}

# 각 변이는 실제 입력의 한 줄을 메모리에서 바꾼 뒤, 같은 계약 검사가 지정한 이유로 거부하는지 본다.
function Assert-RejectedChanges($id, [string[]]$source, $changes, [scriptblock]$inspect) {
    $missed = @(foreach ($change in $changes) {
        $copy = [Collections.Generic.List[string]]::new($source)
        # authz-model은 마지막 잡이다. 다른 잡에도 있는 단계나 설정 줄은 마지막 것을 고른다.
        $index = $copy.LastIndexOf($change.at)
        if ($index -lt 0) {
            "$($change.name)(기준 줄 없음)"
            continue
        }
        $copy.RemoveAt($index)
        $copy.InsertRange($index, [string[]]$change.lines)
        $failures = @(foreach ($result in (& $inspect $copy.ToArray())) {
            if (-not $result.Ok) { $result.Id }
        })
        if ([Array]::IndexOf($failures, $change.reject) -lt 0) { $change.name }
    })
    Assert-Case $id ($missed.Count -eq 0) ("거부를 확인하지 못한 변이: " + ($missed -join ', '))
}

function Invoke-RegressionCases([string[]]$model, [string[]]$workflow) {
    # 허용되는 주석·공백이나 최상위 시험 이름을 변이의 전제 조건으로 고정하지 않는다.
    $workflow = @(Get-WorkflowLines $workflow)
    $model = @($model.ForEach({ $_.TrimEnd([char]' ') }))
    $modelName = @($model -cmatch '^name:')[0]
    $suite = @($model -cmatch '^  - name: +owner-implies-member-and-tenant-isolation$')[0]
    $check = @('    check:', '      - user: user:t082-synthetic', '        object: tenant:t082-synthetic',
        '        assertions:', '          owner: false', '          member: false')
    $tuple = @('      - user: user:t082-synthetic', '        relation: member', '        object: tenant:t082-synthetic')
    $modelChanges = @(
        @{ name = 'suite-tuples'; at = $suite; lines = @($suite, '    tuples:') + $tuple; reject = 'model-keys' }
        @{ name = 'tuple_file'; at = 'tests:'; lines = @('tuple_file: t082-synthetic.yaml', 'tests:'); reject = 'model-keys' }
        @{ name = 'tuple_files'; at = 'tests:'; lines = @('tuple_files:', '  - t082-synthetic.yaml', 'tests:'); reject = 'model-keys' }
        @{ name = 'context'; at = '    check:'; lines = $check + @('        context:', '          example: t082-synthetic'); reject = 'model-keys' }
        @{ name = 'contextual_tuples'; at = '    check:'; lines = $check + '        contextual_tuples:' + $tuple.ForEach({ '    ' + $_ }); reject = 'model-keys' }
        @{ name = 'second-suite'; at = 'tests:'; lines = @('tests:', '  - name: t082-synthetic'); reject = 'model-keys' }
        @{ name = 'missing-name'; at = $modelName; lines = @(); reject = 'model-keys' }
    )
    Assert-RejectedChanges 'reject-model-shape' $model $modelChanges ${function:Invoke-ModelTestCases}
    $modelTextChanges = @(foreach ($separator in @(
        @{ name = 'ls'; char = [char]0x2028 }
        @{ name = 'nel'; char = [char]0x0085 }
        @{ name = 'ps'; char = [char]0x2029 }
    )) {
        $comment = '    # t082-synthetic' + $separator.char + '    tuples: []'
        @{ name = "$($separator.name)-comment-tuples"; at = $suite; lines = @($suite, $comment); reject = 'parse-1' }
    })
    Assert-RejectedChanges 'reject-model-text' $model $modelTextChanges ${function:Invoke-ModelTestCases}

    $job = '  authz-model:'
    $version = '      FGA_VERSION: 0.9.0'
    $checkoutSetting = '          persist-credentials: false'
    $testStep = '      - name: 모델 test'
    $testCommand = '          "$fga" model test --tests packages/authz/model.fga.yaml'
    $workflowChanges = @(
        @{ name = 'secret'; at = $version; lines = @($version, '      EXTRA: ${{ secrets.T082_SYNTHETIC }}'); reject = 'job-expressions' }
        @{ name = 'expression'; at = $testCommand; lines = @('          # t082-synthetic ${{ 1 }}', $testCommand); reject = 'job-expressions' }
        @{ name = 'BASH_ENV'; at = $version; lines = @($version, '      BASH_ENV: t082-synthetic'); reject = 'env-keys' }
        @{ name = 'defaults'; at = $job; lines = @($job, '    defaults:', '      run:', '        working-directory: t082-synthetic'); reject = 'job-keys' }
        @{ name = 'container'; at = $job; lines = @($job, '    container: t082-synthetic'); reject = 'job-keys' }
        @{ name = 'checkout-key'; at = $checkoutSetting; lines = @($checkoutSetting, '        id: example'); reject = 'step-keys' }
        @{ name = 'run-step-key'; at = $testStep; lines = @($testStep, '        id: example'); reject = 'step-keys' }
        @{ name = 'workflow-env'; at = 'jobs:'; lines = @('env:', '  EXAMPLE: t082-synthetic', 'jobs:'); reject = 'workflow-keys' }
        @{ name = 'workflow-defaults'; at = 'jobs:'; lines = @('defaults:', '  run:', '    shell: bash', 'jobs:'); reject = 'workflow-keys' }
    )
    Assert-RejectedChanges 'reject-workflow-keys' $workflow $workflowChanges ${function:Invoke-WorkflowCases}

    $permission = '  contents: read'
    $textChanges = @(
        @{ name = 'run-inline-comment'; at = $testCommand; lines = @($testCommand + ' # t082-synthetic'); reject = 'test' }
        @{ name = 'nbsp'; at = $testCommand; lines = @($testCommand + [char]0x00a0 + '# t082-synthetic'); reject = 'test' }
        @{ name = 'bom'; at = $permission; lines = @($permission + [char]0xfeff); reject = 'permissions' }
        @{ name = 'soft-hyphen'; at = $testCommand; lines = @($testCommand + [char]0x00ad); reject = 'test' }
        @{ name = 'zero-width-joiner'; at = $job; lines = @($job, ('    # t082-synthetic' + [char]0x200d)); reject = 'job-characters' }
        @{ name = 'nel-run-comment'; at = $testCommand; lines = @(('          # t082-synthetic' + [char]0x0085 + '          # NEL'), $testCommand); reject = 'job-characters' }
        @{ name = 'ls-job-comment'; at = $job; lines = @($job, ('    # t082-synthetic' + [char]0x2028 + '    # LS')); reject = 'job-characters' }
        @{ name = 'ps-job-end'; at = $testCommand; lines = @($testCommand, [string][char]0x2029); reject = 'job-characters' }
        @{ name = 'tab-inline-comment'; at = $version; lines = @($version + [char]0x0009 + '# t082-synthetic'); reject = 'job-characters' }
    )
    Assert-RejectedChanges 'reject-workflow-text' $workflow $textChanges ${function:Invoke-WorkflowCases}
}

$workflowPath = Join-Path $repo '.github/workflows/ci.yml'
$modelPath = Join-Path $repo 'packages/authz/model.fga.yaml'
$workflow = @(if (Test-Path -LiteralPath $workflowPath -PathType Leaf) { [IO.File]::ReadAllLines($workflowPath) })
$model = @(if (Test-Path -LiteralPath $modelPath -PathType Leaf) { [IO.File]::ReadAllLines($modelPath) })
$results = @(
    Invoke-WorkflowCases $workflow
    Invoke-ModelTestCases $model
    Invoke-RegressionCases $model $workflow
)
$failed = 0
foreach ($result in $results) {
    if ($result.Ok) {
        Write-Host "PASS $($result.Id)"
    } else {
        $failed++
        Write-Host "FAIL $($result.Id) -- $($result.Detail)"
    }
}
Write-Host "`n$($results.Count - $failed) passed, $failed failed"
if ($failed -gt 0) { exit 1 }
exit 0
