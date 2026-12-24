# tests/scripts/runbooks.tests.ps1 — docs/runbooks/ 런북 8종 정적 계약 검사 (T114 · T106 문서 부분, test-first)
# 실행: pwsh -NoProfile -File tests/scripts/runbooks.tests.ps1
#
# 목적: FR-041의 런북 8종(bootstrap · restore-drill · vault-unseal · rollback · ram-budget · incident-response · break-glass ·
#   secret-rotation)이 과제 T114 · T106 문면의 모양을 잃지 않게 고정한다 — 존재 · 머리 줄 · 다섯 절(목적 · 전제 · 절차 · 검증 · 되돌리기) ·
#   docs/README.md 색인 · 죽은 상대 링크 0 · incident-response의 알림 13개 → 앵커 표(T099 runbook_url 짝) · rollback의 K3s 순서와
#   --cluster-reset 금지 · 비가역 변경 표 · break-glass 세 경로 · secret-rotation 매트릭스 · 캘린더 · ram-budget 예산과 완화 순서.
#   원문만 읽는다(kubectl · oci · 네트워크 없음). 외부 프레임워크 없음 — tests/docs/restore-drill.tests.ps1과 같은 구조
#   (Assert · Test-Group · 요약 줄 · exit 규율).
#
# SKIP 없음 · fail closed: 파일이 없으면 그 파일을 읽는 단언이 전부 FAIL이다(사유 = 선행 조건).
# run-all 슬롯과의 계약: 마지막 줄 '<N> passed, <M> failed' · exit 0 = FAIL 0, exit 1 = FAIL 1개 이상.
#
# 정본과 규칙:
#   - 알림 13개의 이름은 plan.md 「## Observability & Rollback」 표가 정본이다. 이 테스트는 그 표에서 이름을 읽고(rb-0-plan), 같은 표의
#     조건 열(식 · 임계 · 지속시간)이 새 런북 5종에 그대로 복제되지 않았는지 본다(rb-5-nodup — 런북은 표에 링크한다).
#   - 앵커 슬러그 = 알림 이름 PascalCase → kebab-case — 아래 ConvertTo-Kebab이 정본이다(약어 인식 · 대소문자 구분 정규식 둘을 차례로 적용한
#     뒤 소문자화: ① '(?<=[a-z0-9])(?=[A-Z])' ② '(?<=[A-Z])(?=[A-Z][a-z])' 자리에 '-' — NodeMemoryHigh → node-memory-high ·
#     PVCUsageHigh → pvc-usage-high). T099 infra/grafana/alert-rules.json의 runbook_url은 손으로 쓴 저장소 상대 경로 리터럴
#     (docs/runbooks/incident-response.md#<slug> — 알림 annotation = var.runbook_base_url + 이 경로)이고, 그 #<slug>가 이 함수의 결과와
#     같아야 한다 — ir-10이 대조하고, grafana-config 시험(rules-runbook)도 같은 대조를 하며 그 시험의 변환기 사본은 kebab-parity가 이 함수와
#     바이트 단위로 묶는다(2026-12-11 리뷰 F6 결정 · fix-r2 N5). incident-response.md 「슬러그 규칙」 줄의 예시 짝은 이 함수와 같아야 한다(ir-11).
#   - 앵커 계산 = GitHub 제목 id 규칙(github-slugger): 소문자화 → 글자 · 결합 기호 · 10진 숫자 · 글자 숫자 · 연결 문장부호 · '-' · ' '
#     밖의 문자 제거 → 공백을 '-'로 · 같은 슬러그가 다시 나오면 '-1' · '-2' 접미. 명시 앵커 <a id="…"> · <a name="…">도 센다.
#   - 다섯 절: 새 런북 5종은 '## 목적' · '## 전제' · '## 절차' · '## 검증' · '## 되돌리기' H2가 각 정확히 1개 · 이 순서.
#     기존 3종(bootstrap · restore-drill · vault-unseal)은 절 번호(§n)를 gitops · 다른 런북이 참조해 바꾸지 않으므로 재정렬하지 않고,
#     첫 H2보다 앞에 「다섯 절 색인」 블록을 둔다(2026-12-11 리뷰 F4 결정): 코드 밖 줄 '**다섯 절 색인**…' 정확히 1개 → 그 뒤 3줄 안에서
#     시작하는 표(머리 첫 칸 '절') · 행 5개 · 첫 칸 = 목적 · 전제 · 절차 · 검증 · 되돌리기(이 순서 · 글자 그대로) · 행마다 나머지 칸에
#     인라인 링크 1개 이상 · 링크마다 대상 실재(같은 문서 앵커 · 상대 파일 · 그 파일의 앵커). 더해 각 낱말이 코드 펜스 밖의 제목이나
#     절 안 표지 줄('- **목적**:' · '- 목적:' 꼴)로 1회 이상 드러난다.
#
# 단언(id):
#   rb-0-kebab · rb-0-slug     슬러그 함수 자기 시험(알려진 짝)
#   rb-0-plan                  plan 표의 알림 이름 = 기대 13개(순서 포함)
#   rb-1-exists-<rb>           런북 8개 파일 존재
#   rb-1-head-<rb>             첫 줄 '# Runbook: <rb>'
#   rb-1-encoding-<file>       런북 8 · docs/README.md · 이 파일: UTF-8 BOM 0 · CR 0(새 런북 5 · 이 파일은 TAB 0도)
#   rb-2-sections-<rb>         다섯 절(위 규칙)
#   rb-3-index-<rb>            docs/README.md에 '](runbooks/<rb>.md)' 정확히 1회
#   rb-4-links-<file>          런북 8 · docs/README.md: 코드 밖 인라인 링크 중 상대 링크의 파일 실재(저장소 안) · '#앵커'면 대상 .md의 앵커 실재
#   rb-5-nodup-<rb>            새 런북 5: plan 표 조건 열의 코드 조각 · 비교식 조각이 런북에 그대로 없다
#   rb-6-stale-<rb>            기존 3종: T106 · T114가 끝난 뒤 낡은 「작성 예정 · 아직 없다 · 미정 · 재정렬 예정」 문구 0(리뷰 F4 · F9)
#   rb-7-bootstrap-monthly     bootstrap §6이 incident-response 「월간 점검」을 링크한다(리뷰 F9 — plan의 「bootstrap.md §월간」 자리)
#   ir-1-map-table ~ ir-9      incident-response: 맨 앞 매핑 표(13행 · 이름 순서 = plan · 링크 = #kebab) · '### 알림별 대응' 아래 H4
#                              13개(슬러그 = kebab · plan 순서 · 문서 전체에서 유일) · 알림별 본문 · plan 표 링크 · 시나리오 6(필수 어구 +
#                              금지 어구 — Dragonfly 창 상한 · Workers 한도의 두 축) · 월간 점검(M1–M6 — M6 = 정기 tofu plan의 break_glass_ssh
#                              delete 0 · length(data) 1 · 있으면 break-glass C1 · C2 — T114 보정 2026-12-14)
#   ir-10-runbook-url-xref     infra/grafana/alert-rules.json(T099)의 runbook_url 13개: 접두 = 'docs/runbooks/incident-response.md#' ·
#                              조각 = ConvertTo-Kebab(규칙 이름) · 조각이 incident-response 앵커 집합 안 · 이름 집합 = 기대 13개(파일 없으면 FAIL)
#   ir-11-slug-rule            incident-response 「슬러그 규칙:」 줄의 예시 짝(`이름` → `슬러그`) 2개 이상 · 약어 예시 1개 이상 · 전부 ConvertTo-Kebab과 같다
#   ir-12-runbook-url-wording  머리 인용문 = runbook_url은 저장소 상대 경로 · annotation은 `runbook_base_url` + 그 경로 / 「슬러그 규칙:」 줄 = T099
#                              리터럴이 함수 결과와 같아야 한다(ir-10 · kebab-parity) — 「T099가 같은 함수로 runbook_url을 만든다」 0(fix-r2 N5)
#   rl-1 ~ rl-9                rollback: K3s 롤백 순서(번호 목록 1–6) · --cluster-reset 금지 문장 · 계획 다운타임 · 비가역 변경 표 ·
#                              롤백 경로 표(시간 한계) · 운영자 몫 삭제 표시 · Kafka 행 RPO(토픽에만 있던 이벤트 · 오프셋 유실 — 「재발행」 0) ·
#                              전제(K3s)의 번들 · 토큰 짝(token-file · 토큰 회전 · 7일 · 노드 B token-file — 6단계는 「토큰 회전이 끼지 않은 경우」만
#                              손대지 않는다 · fix-r2 N1) · 평문 소거 전제 = K1–K4(K5 = 소거 자신)
#   bg-1 ~ bg-6                break-glass: 22 임시 개방(OpenTofu 변수 break_glass_ssh_cidr · 저장 plan -out → tofu show -json 판정 · sha256 해시 재대조 ·
#                              finally 자동 닫기 · 수동 C1 · C2 · nsg-cluster · /32 · 닫힘 증거 · 월간 점검 M6 링크 — T114 보정 2026-12-14) · Argo admin 재활성
#                              (bcrypt argv 예외의 명시와 전제 확인 · stdin 도구는 해시만 — 인자 빠진 예시 `htpasswd -niB` 0 · fix-r2 N4) · Vault generate-root ·
#                              bg-4 = 문서 전체에 옛 OCI CLI 임시 규칙 경로(nsg rules add/remove 등) 0 · bg-5 = 22 절 코드의 tofu apply는
#                              저장 plan 변수 하나만(-var · -target · -auto-approve 0) · -target은 C1t 닫기 plan에서만(fix-r1 F8) · bg-6 = docs/README.md
#                              색인 줄(OpenTofu 변수 · 저장 plan 판정 · finally 자동 닫기 · 「OCI CLI」 0 — fix-r1 F3)
#   sr-1 ~ sr-6                secret-rotation: 매트릭스 머리 · 필수 행 · 재적재 단계 · 캘린더 · 경로 → 키 행(data-model §8의 Authentik ·
#                              Grafana 스택 비밀 — 리뷰 F2 · Grafana Cloud Alloy 쓰기 토큰 = 맨 경로 `kv/platform/grafana-cloud` 키 `token` +
#                              Access Policy scope 셋 · 캘린더 「Alloy」 행 — T098 보정 2026-12-14) · K3s 토큰 행의 옛 토큰 7일 보관(리뷰 F8)
#   vu-1-eso-deny              vault-unseal 토큰 표 eso-platform 행이 infra/vault/policies.tf의 deny 경로(`capabilities = ["deny"]`)를 전부
#                              적는다(T099 보정 2026-12-11 grafana-cloud deny 쌍 — T099 리뷰 N3). 한 방향(정책 ⊆ 행)만 본다
#   rm-1 · rm-2                ram-budget: 예산 · 환산 · 알림 · 하네스 / 완화 순서(Argo core → Alloy → dev quota)
#   hy-1-ip-<rb> · hy-2-id-<rb> 새 런북 5: IPv4 리터럴은 허용 목록(RFC 5737 · 루프백 · IMDS · 사설 대역 표기 · 0.0.0.0)만 · OCID · 로컬 절대 경로 0
#   rb-8-missing-ids-<group>   이 파일 자기 검사: '$ids = @(…)'로 파일 없음 선행 조건 FAIL을 찍는 그룹(ir · ir-xref · rl · bg · sr · vu)마다
#                              그 목록 = 그룹 본문의 따옴표 안 단언 id 집합(빠지면 파일이 없을 때 PASS + FAIL 총수가 달라진다 — fix-r2 N3)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$rbDir = Join-Path $repo 'docs/runbooks'
$readmePath = Join-Path $repo 'docs/README.md'
$planPath = Join-Path $repo 'specs/003-platform-foundation/plan.md'
$selfPath = $PSCommandPath
$utf8 = New-Object System.Text.UTF8Encoding($false)

$runbooks = @('bootstrap', 'restore-drill', 'vault-unseal', 'rollback', 'ram-budget', 'incident-response', 'break-glass', 'secret-rotation')
$newRunbooks = @('rollback', 'ram-budget', 'incident-response', 'break-glass', 'secret-rotation')
$sectionWords = @('목적', '전제', '절차', '검증', '되돌리기')
$expectedAlerts = @('NodeMemoryHigh', 'ArgoAppOutOfSync', 'ArgoAppUnhealthy', 'CnpgBackupStale', 'PlatformBackupStale', 'PvcUsageHigh',
    'VaultSealed', 'CertExpiringSoon', 'QuotaNearLimit', 'NodeDiskLow', 'OutboxOldestPending', 'MetricsAbsent', 'UpgradeJobFailed')

$script:pass = 0
$script:fail = 0

function Assert([string]$name, [bool]$cond, [string]$detail) {
    if ($cond) { $script:pass++; Write-Host "PASS $name" }
    else { $script:fail++; Write-Host "FAIL $name -- $detail" }
}

# 단언 그룹 격리 — 한 그룹의 예외가 나머지를 막지 않는다(restore-drill.tests.ps1과 같다).
function Test-Group([string]$name, [scriptblock]$body) {
    try { . $body }
    catch { $script:fail++; Write-Host "FAIL $name -- unhandled $($_.Exception.GetType().Name): $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }
}

function Test-Has([string]$text, [string]$needle) { return $text.IndexOf($needle, [StringComparison]::Ordinal) -ge 0 }
function Get-Count([string]$text, [string]$needle) {
    $n = 0; $i = 0
    while (($i = $text.IndexOf($needle, $i, [StringComparison]::Ordinal)) -ge 0) { $n++; $i += $needle.Length }
    return $n
}

# 파일 → 바이트 + 텍스트(UTF-8, BOM 제거 — BOM은 rb-1-encoding이 따로 본다) + 줄 분류. 없으면 $null.
function Read-Doc([string]$path) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return $null }
    $bytes = [IO.File]::ReadAllBytes($path)
    $text = $utf8.GetString($bytes)
    if ($text.Length -gt 0 -and $text[0] -eq [char]0xFEFF) { $text = $text.Substring(1) }
    $lines = @($text -split "\r?\n")
    $doc = [pscustomobject]@{ Path = $path; Bytes = $bytes; Text = $text; Lines = $lines; Info = $null; Headings = $null; Anchors = $null }
    $doc.Info = Get-LineInfo $lines
    $doc.Headings = Get-Headings $doc.Info
    $doc.Anchors = Get-Anchors $doc
    return $doc
}

# 줄 분류: 코드 펜스(앞 공백 허용 · ``` 또는 ~~~ 3개 이상)를 열고 닫으며 prose / code / fence로 나눈다(CommonMark 닫는 펜스 규칙).
function Get-LineInfo([string[]]$lines) {
    $out = New-Object System.Collections.Generic.List[object]
    $inFence = $false; $fenceChar = [char]0; $fenceLen = 0
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $l = $lines[$i]
        $m = [regex]::Match($l, '^(\s*)(`{3,}|~{3,})(.*)$')
        if (-not $inFence -and $m.Success) {
            $inFence = $true; $fenceChar = $m.Groups[2].Value[0]; $fenceLen = $m.Groups[2].Value.Length
            $out.Add([pscustomobject]@{ Index = $i; Text = $l; Kind = 'fence' }); continue
        }
        if ($inFence -and $m.Success -and $m.Groups[2].Value[0] -eq $fenceChar -and $m.Groups[2].Value.Length -ge $fenceLen -and $m.Groups[3].Value.Trim().Length -eq 0) {
            $inFence = $false
            $out.Add([pscustomobject]@{ Index = $i; Text = $l; Kind = 'fence' }); continue
        }
        $out.Add([pscustomobject]@{ Index = $i; Text = $l; Kind = $(if ($inFence) { 'code' } else { 'prose' }) })
    }
    return , $out.ToArray()
}

# GitHub 제목 id(github-slugger): 링크 · 이미지는 글자만, HTML 태그 제거 → 소문자 → 허용 문자 밖 제거 → 공백을 '-'로.
function Get-Slug([string]$text) {
    $t = [regex]::Replace($text, '!\[([^\]]*)\]\([^)]*\)', '$1')
    $t = [regex]::Replace($t, '\[([^\]]*)\]\([^)]*\)', '$1')
    $t = [regex]::Replace($t, '<[^>]+>', '')
    $t = $t.ToLowerInvariant()
    $t = [regex]::Replace($t, '[^\p{L}\p{M}\p{Nd}\p{Nl}\p{Pc}\- ]', '')
    return $t.Replace(' ', '-')
}

# 알림 이름 → 앵커 슬러그(T099 runbook_url과 같은 규칙). 대소문자 구분 정규식(.NET 기본)이다.
function ConvertTo-Kebab([string]$name) {
    $s = [regex]::Replace($name, '(?<=[a-z0-9])(?=[A-Z])', '-')
    $s = [regex]::Replace($s, '(?<=[A-Z])(?=[A-Z][a-z])', '-')
    return $s.ToLowerInvariant()
}

# ATX 제목(코드 펜스 밖) → 목록 {Index, Level, Text, Slug}. 슬러그 중복은 github-slugger처럼 '-n' 접미.
function Get-Headings($info) {
    $list = New-Object System.Collections.Generic.List[object]
    $seen = @{}
    foreach ($e in $info) {
        if ($e.Kind -ne 'prose') { continue }
        $m = [regex]::Match($e.Text, '^ {0,3}(#{1,6})[ \t]+(.+?)(?:[ \t]+#+)?[ \t]*$')
        if (-not $m.Success) { continue }
        $text = $m.Groups[2].Value.Trim()
        $base = Get-Slug $text
        $slug = $base
        if ($seen.ContainsKey($base)) {
            do { $seen[$base]++; $slug = "$base-$($seen[$base])" } while ($seen.ContainsKey($slug))
        }
        $seen[$slug] = 0
        $list.Add([pscustomobject]@{ Index = $e.Index; Level = $m.Groups[1].Value.Length; Text = $text; Base = $base; Slug = $slug })
    }
    return , $list.ToArray()
}

function Get-Anchors($doc) {
    $set = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
    foreach ($h in $doc.Headings) { [void]$set.Add($h.Slug) }
    foreach ($e in $doc.Info) {
        if ($e.Kind -ne 'prose') { continue }
        foreach ($m in [regex]::Matches($e.Text, '<a\s+(?:id|name)\s*=\s*"([^"]+)"')) { [void]$set.Add($m.Groups[1].Value) }
    }
    return , $set
}

# 제목 하나의 절(그 제목 다음 줄부터 같거나 높은 수준의 다음 제목 전까지) → info 원소 배열
function Get-SectionInfo($doc, $heading) {
    $end = $doc.Lines.Count
    foreach ($h in $doc.Headings) { if ($h.Index -gt $heading.Index -and $h.Level -le $heading.Level) { $end = $h.Index; break } }
    return , @($doc.Info | Where-Object { $_.Index -gt $heading.Index -and $_.Index -lt $end })
}

function Find-Heading($doc, [string]$pattern, [int]$level = 0) {
    foreach ($h in $doc.Headings) {
        if (($level -eq 0 -or $h.Level -eq $level) -and $h.Text -match $pattern) { return $h }
    }
    return $null
}

# 표 셀 나누기: '\|'는 셀 경계가 아니다(GFM). 앞뒤 빈 셀은 버린다.
function Split-Cells([string]$line) {
    $t = $line.Trim().Replace('\|', [string][char]0x1F)
    if ($t.StartsWith('|')) { $t = $t.Substring(1) }
    if ($t.EndsWith('|')) { $t = $t.Substring(0, $t.Length - 1) }
    return , @($t.Split('|') | ForEach-Object { $_.Replace([string][char]0x1F, '\|').Trim() })
}

# info 배열 안의 GFM 표 목록 — {HeaderIndex, Header(셀), Rows({Index, Cells, Text})}
function Get-Tables($infoArr) {
    $tables = New-Object System.Collections.Generic.List[object]
    for ($i = 0; $i -lt $infoArr.Count - 1; $i++) {
        $a = $infoArr[$i]; $b = $infoArr[$i + 1]
        if ($a.Kind -ne 'prose' -or $b.Kind -ne 'prose') { continue }
        if ($a.Text -notmatch '^\s*\|' -or $b.Text -notmatch '^\s*\|?\s*:?-{3,}:?\s*(\|\s*:?-{3,}:?\s*)*\|?\s*$') { continue }
        $rows = New-Object System.Collections.Generic.List[object]
        $j = $i + 2
        while ($j -lt $infoArr.Count -and $infoArr[$j].Kind -eq 'prose' -and $infoArr[$j].Text -match '^\s*\|') {
            $rows.Add([pscustomobject]@{ Index = $infoArr[$j].Index; Cells = (Split-Cells $infoArr[$j].Text); Text = $infoArr[$j].Text })
            $j++
        }
        $tables.Add([pscustomobject]@{ HeaderIndex = $a.Index; Header = (Split-Cells $a.Text); Rows = $rows.ToArray() })
        $i = $j - 1
    }
    return , $tables.ToArray()
}

# 텍스트 한 조각의 인라인 링크 대상 — 인라인 코드를 먼저 지운 뒤 [..](target) · ![..](target)를 찾는다.
function Get-LinkTargets([string]$text) {
    $l = [regex]::Replace($text, '(`+)(?:(?!\1).)+?\1', '')
    return , @([regex]::Matches($l, '!?\[[^\]]*\]\(\s*<?([^)\s>]+)>?(?:\s+"[^"]*")?\s*\)') | ForEach-Object { $_.Groups[1].Value })
}

# 코드 펜스 밖 인라인 링크 목록
function Get-Links($doc) {
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($e in $doc.Info) {
        if ($e.Kind -ne 'prose') { continue }
        foreach ($t in (Get-LinkTargets $e.Text)) { $out.Add([pscustomobject]@{ Line = $e.Index + 1; Target = $t }) }
    }
    return , $out.ToArray()
}

$script:docCache = @{}
function Get-DocCached([string]$full) {
    if (-not $script:docCache.ContainsKey($full)) { $script:docCache[$full] = Read-Doc $full }
    return $script:docCache[$full]
}

# 상대 링크 하나 판정 → '' = 산다 · 아니면 사유. 외부(scheme:)는 판정하지 않는다('').
function Test-LinkTarget($doc, [string]$t) {
    if ($t -match '^[A-Za-z][A-Za-z0-9+.-]*:') { return '' }            # http: · https: · mailto: — 외부
    if ($t.StartsWith('/')) { return 'root-relative' }
    $dir = Split-Path -Parent $doc.Path
    $root = $repo.TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
    $hash = $t.IndexOf('#')
    $p = if ($hash -ge 0) { $t.Substring(0, $hash) } else { $t }
    $a = if ($hash -ge 0) { [Uri]::UnescapeDataString($t.Substring($hash + 1)) } else { '' }
    $p = [Uri]::UnescapeDataString($p)
    $target = $doc
    if ($p.Length -gt 0) {
        $full = [IO.Path]::GetFullPath((Join-Path $dir $p))
        if (-not ($full + [IO.Path]::DirectorySeparatorChar).StartsWith($root, [StringComparison]::OrdinalIgnoreCase) -and -not $full.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) {
            return 'outside repository'
        }
        if (-not (Test-Path -LiteralPath $full)) { return 'missing' }
        if ($a.Length -eq 0) { return '' }
        if ($full -notmatch '\.md$' -or -not (Test-Path -LiteralPath $full -PathType Leaf)) { return 'anchor on non-markdown target' }
        $target = Get-DocCached $full
    }
    if ($a.Length -gt 0 -and -not $target.Anchors.Contains($a)) { return 'anchor not found' }
    return ''
}

# 상대 링크 판정 → 죽은 링크 설명 목록(빈 배열 = 모두 산다)
function Test-DeadLinks($doc) {
    $dead = New-Object System.Collections.Generic.List[string]
    foreach ($lk in (Get-Links $doc)) {
        $why = Test-LinkTarget $doc $lk.Target
        if ($why.Length -gt 0) { $dead.Add("L$($lk.Line) $($lk.Target) ($why)") }
    }
    return , $dead.ToArray()
}

# 기존 3종의 「다섯 절 색인」 블록 판정 → 문제 목록(빈 배열 = 통과). 규칙은 머리 주석 「다섯 절」.
function Get-IndexProblems($doc) {
    $p = New-Object System.Collections.Generic.List[string]
    $labels = @($doc.Info | Where-Object { $_.Kind -eq 'prose' -and $_.Text -match '^\*\*다섯 절 색인\*\*' })
    if ($labels.Count -ne 1) { $p.Add("'**다섯 절 색인**' label lines = $($labels.Count)"); return , $p.ToArray() }
    $li = $labels[0].Index
    $firstH2 = @($doc.Headings | Where-Object { $_.Level -eq 2 } | Select-Object -First 1)
    if ($firstH2.Count -eq 1 -and $firstH2[0].Index -lt $li) { $p.Add("index block (line $($li + 1)) is after the first H2 (line $($firstH2[0].Index + 1))") }
    $tb = @((Get-Tables $doc.Info) | Where-Object { $_.HeaderIndex -gt $li -and $_.HeaderIndex -le $li + 3 } | Select-Object -First 1)
    if ($tb.Count -ne 1) { $p.Add('no table within 3 lines after the index label'); return , $p.ToArray() }
    $t = $tb[0]
    if ($t.Header.Count -lt 2 -or -not [string]::Equals($t.Header[0], '절', [StringComparison]::Ordinal)) { $p.Add("header = '$($t.Header -join '|')' (first cell must be '절', >= 2 columns)") }
    if ($t.Rows.Count -ne 5) { $p.Add("rows = $($t.Rows.Count) (want 5)") }
    for ($i = 0; $i -lt [Math]::Min(5, $t.Rows.Count); $i++) {
        $r = $t.Rows[$i]; $w = $sectionWords[$i]
        if (-not [string]::Equals($r.Cells[0], $w, [StringComparison]::Ordinal)) { $p.Add("row $($i + 1) = '$($r.Cells[0])' (want '$w')") }
        $targets = Get-LinkTargets (($r.Cells | Select-Object -Skip 1) -join ' | ')
        if ($targets.Count -eq 0) { $p.Add("row '$w': no inline link") }
        foreach ($tg in $targets) { $why = Test-LinkTarget $doc $tg; if ($why.Length -gt 0) { $p.Add("row '$w': $tg ($why)") } }
    }
    return , $p.ToArray()
}

# ---------- 읽기 ----------
$docs = @{}
foreach ($rb in $runbooks) { $docs[$rb] = Read-Doc (Join-Path $rbDir "$rb.md") }
$readme = Read-Doc $readmePath
$plan = Read-Doc $planPath
$self = Read-Doc $selfPath
function Missing([string]$rb) { return "precondition failed: docs/runbooks/$rb.md missing" }

# plan 표에서 알림 이름 · 조건 열
$planAlerts = @()
$planConditionCells = @()
if ($null -ne $plan) {
    $obs = Find-Heading $plan '^Observability & Rollback$' 2
    if ($null -ne $obs) {
        foreach ($tb in (Get-Tables (Get-SectionInfo $plan $obs))) {
            if (-not ($tb.Header -join '|').Contains('알림 규칙')) { continue }
            foreach ($r in $tb.Rows) {
                if ($r.Cells.Count -lt 3) { continue }
                $m = [regex]::Match($r.Cells[1], '^`([A-Z][A-Za-z0-9]+)`$')
                if ($m.Success) { $planAlerts += $m.Groups[1].Value; $planConditionCells += $r.Cells[2] }
            }
        }
    }
}
# 조건 열 → 복제 금지 조각: 식인 코드 조각(8자 이상 · 비교 · 정규식 매치 · 함수 호출이 든 것 — 지표 이름만인 조각은 진단 문장에 쓸 수
# 있으므로 뺀다 · '\|'와 '|' 두 꼴) + 코드 밖 비교식 조각(부등호와 숫자가 함께 있는 것)
$forbidden = New-Object System.Collections.Generic.List[string]
foreach ($c in $planConditionCells) {
    foreach ($m in [regex]::Matches($c, '`([^`]+)`')) {
        $v = $m.Groups[1].Value
        if ($v.Length -ge 8 -and $v -match '[<>=]|\(') { $forbidden.Add($v); if ($v.Contains('\|')) { $forbidden.Add($v.Replace('\|', '|')) } }
    }
    foreach ($seg in ([regex]::Replace($c, '`[^`]+`', "`n") -split "`n")) {
        $s = $seg.Trim(' ', ',', '(', ')', '/')
        if ($s -match '[<>]' -and $s -match '\d' -and $s.Length -ge 4) { $forbidden.Add($s) }
    }
}

# ---------- rb-0: 자기 시험 · plan 표 ----------
Test-Group 'rb-0' {
    $pairs = @(@('NodeMemoryHigh', 'node-memory-high'), @('ArgoAppOutOfSync', 'argo-app-out-of-sync'), @('PVCUsageHigh', 'pvc-usage-high'), @('MetricsAbsent', 'metrics-absent'))
    $bad = @($pairs | Where-Object { -not [string]::Equals((ConvertTo-Kebab $_[0]), $_[1], [StringComparison]::Ordinal) } | ForEach-Object { "$($_[0]) -> $(ConvertTo-Kebab $_[0])" })
    Assert 'rb-0-kebab: alert name -> kebab-case slug (known pairs)' ($bad.Count -eq 0) "mismatch: $($bad -join ' | ')"
    $spairs = @(@('Observability & Rollback', 'observability--rollback'), @('node-memory-high', 'node-memory-high'), @('§7 K3s 번들 복원', '7-k3s-번들-복원'), @('A · B (c)', 'a--b-c'), @('`code` [링크](x.md) 끝', 'code-링크-끝'))
    $sbad = @($spairs | Where-Object { -not [string]::Equals((Get-Slug $_[0]), $_[1], [StringComparison]::Ordinal) } | ForEach-Object { "'$($_[0])' -> '$(Get-Slug $_[0])'" })
    Assert 'rb-0-slug: GitHub heading id (known pairs)' ($sbad.Count -eq 0) "mismatch: $($sbad -join ' | ')"
    $same = ($planAlerts.Count -eq $expectedAlerts.Count) -and (@(for ($i = 0; $i -lt $planAlerts.Count; $i++) { if (-not [string]::Equals($planAlerts[$i], $expectedAlerts[$i], [StringComparison]::Ordinal)) { $i } }).Count -eq 0)
    Assert 'rb-0-plan: plan.md Observability table lists exactly the 13 expected alert rules in order' $same "plan alerts ($($planAlerts.Count)) = $($planAlerts -join ',')"
}

# ---------- rb-1: 존재 · 머리 줄 · 인코딩 ----------
Test-Group 'rb-1' {
    foreach ($rb in $runbooks) {
        Assert "rb-1-exists-${rb}: docs/runbooks/$rb.md exists" ($null -ne $docs[$rb]) 'file missing'
        if ($null -eq $docs[$rb]) { Assert "rb-1-head-${rb}: first line '# Runbook: $rb'" $false (Missing $rb); continue }
        Assert "rb-1-head-${rb}: first line '# Runbook: $rb'" ([string]::Equals($docs[$rb].Lines[0], "# Runbook: $rb", [StringComparison]::Ordinal)) "first line = '$($docs[$rb].Lines[0])'"
    }
    $files = [ordered]@{}
    foreach ($rb in $runbooks) { $files[$rb] = @($docs[$rb], ($newRunbooks -contains $rb)) }
    $files['docs-README'] = @($readme, $false)
    $files['self'] = @($self, $true)
    foreach ($k in $files.Keys) {
        $d = $files[$k][0]; $tabRule = $files[$k][1]
        if ($null -eq $d) { Assert "rb-1-encoding-${k}: no BOM, no CR$(if ($tabRule) { ', no TAB' })" $false 'precondition failed: file missing'; continue }
        $b = $d.Bytes
        $bom = ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF)
        $cr = [Array]::IndexOf($b, [byte]13) -ge 0
        $tab = $tabRule -and ([Array]::IndexOf($b, [byte]9) -ge 0)
        Assert "rb-1-encoding-${k}: no BOM, no CR$(if ($tabRule) { ', no TAB' })" (-not ($bom -or $cr -or $tab)) "bom=$bom cr=$cr tab=$tab"
    }
}

# ---------- rb-2: 다섯 절 ----------
Test-Group 'rb-2' {
    foreach ($rb in $runbooks) {
        $d = $docs[$rb]
        if ($null -eq $d) { Assert "rb-2-sections-${rb}: five sections (purpose, prerequisites, procedure, verification, rollback)" $false (Missing $rb); continue }
        $problems = @()
        if ($newRunbooks -contains $rb) {
            $idx = @()
            foreach ($w in $sectionWords) {
                $hs = @($d.Headings | Where-Object { $_.Level -eq 2 -and $_.Text -match ('^' + $w + '(?![가-힣A-Za-z])') })
                if ($hs.Count -ne 1) { $problems += "H2 '$w' count=$($hs.Count)"; $idx += -1 } else { $idx += $hs[0].Index }
            }
            if ($problems.Count -eq 0) {
                for ($i = 1; $i -lt $idx.Count; $i++) { if ($idx[$i] -le $idx[$i - 1]) { $problems += "order: '$($sectionWords[$i])' before '$($sectionWords[$i - 1])'" } }
            }
        } else {
            $ip = Get-IndexProblems $d
            foreach ($x in $ip) { $problems += "index: $x" }
            foreach ($w in $sectionWords) {
                $hit = @($d.Headings | Where-Object { $_.Text -match ($w + '(?![가-힣])') }).Count -gt 0
                if (-not $hit) {
                    $hit = @($d.Info | Where-Object { $_.Kind -eq 'prose' -and $_.Text -match ('^\s*(?:[-*]\s+)?(?:\*\*)?' + $w + '(?:\*\*)?\s*:') }).Count -gt 0
                }
                if (-not $hit) { $problems += "'$w' (no heading or label line)" }
            }
        }
        Assert "rb-2-sections-${rb}: five sections (purpose, prerequisites, procedure, verification, rollback)" ($problems.Count -eq 0) ($problems -join ' | ')
    }
}

# ---------- rb-3: docs/README.md 색인 ----------
Test-Group 'rb-3' {
    foreach ($rb in $runbooks) {
        if ($null -eq $readme) { Assert "rb-3-index-${rb}: docs/README.md links runbooks/$rb.md exactly once" $false "missing: $readmePath"; continue }
        $n = Get-Count $readme.Text "](runbooks/$rb.md)"
        Assert "rb-3-index-${rb}: docs/README.md links runbooks/$rb.md exactly once" ($n -eq 1) "occurrences = $n"
    }
}

# ---------- rb-4: 죽은 상대 링크 0 ----------
Test-Group 'rb-4' {
    $targets = [ordered]@{}
    foreach ($rb in $runbooks) { $targets[$rb] = $docs[$rb] }
    $targets['docs-README'] = $readme
    foreach ($k in $targets.Keys) {
        $d = $targets[$k]
        if ($null -eq $d) { Assert "rb-4-links-${k}: no dead relative links" $false 'precondition failed: file missing'; continue }
        $dead = Test-DeadLinks $d
        Assert "rb-4-links-${k}: no dead relative links" ($dead.Count -eq 0) ("dead: " + ($dead -join ' | '))
    }
}

# ---------- rb-5: plan 표 조건 열을 복제하지 않는다 ----------
Test-Group 'rb-5' {
    foreach ($rb in $newRunbooks) {
        $d = $docs[$rb]
        if ($null -eq $d) { Assert "rb-5-nodup-${rb}: plan alert conditions are linked, not copied" $false (Missing $rb); continue }
        if ($forbidden.Count -eq 0) { Assert "rb-5-nodup-${rb}: plan alert conditions are linked, not copied" $false 'precondition failed: no condition fragments read from plan.md'; continue }
        $hits = @($forbidden | Where-Object { Test-Has $d.Text $_ } | Select-Object -Unique)
        Assert "rb-5-nodup-${rb}: plan alert conditions are linked, not copied" ($hits.Count -eq 0) "copied: $($hits -join ' | ')"
    }
}

# ---------- rb-6 · rb-7: 기존 3종의 낡은 약속 문구 · bootstrap 월간 포인터 (리뷰 F4 · F9) ----------
Test-Group 'rb-6' {
    # T106 · T114가 문서를 만든 뒤에도 남은 「작성 예정 · 아직 없다 · 미정 · 재정렬 예정 · 인계」 문구(2026-12-11 리뷰가 짚은 줄의 원문 조각)
    $stale = @('T114가 통일 형식으로 재정렬 예정', 'T114가 정한다', 'T114가 작성 — 지금은 자리표시자', 'T106이 작성 — 아직 없다', '(T106)가 정한다(미정)',
        'T114 작성 예정', 'T106 작성 예정', 'T106 예정', 'T114 예정', 'T084 예정', '(T114에서 작성', '`secret-rotation.md`, T084', 'T114(bootstrap §7) 인계')
    foreach ($rb in @('bootstrap', 'restore-drill', 'vault-unseal')) {
        $d = $docs[$rb]
        if ($null -eq $d) { Assert "rb-6-stale-${rb}: no stale T106/T114 promise phrases" $false (Missing $rb); continue }
        $hits = @($stale | Where-Object { Test-Has $d.Text $_ } | ForEach-Object { $n = $_; "'$n' x$(Get-Count $d.Text $n)" })
        Assert "rb-6-stale-${rb}: no stale T106/T114 promise phrases" ($hits.Count -eq 0) "found: $($hits -join ' | ')"
    }
    $b = $docs['bootstrap']
    if ($null -eq $b) { Assert 'rb-7-bootstrap-monthly: bootstrap §6 links incident-response.md#월간-점검' $false (Missing 'bootstrap'); return }
    $h6 = Find-Heading $b '^§6(?!\d)' 2
    $ok = $false
    if ($null -ne $h6) { $ok = @((Get-SectionInfo $b $h6) | Where-Object { $_.Kind -eq 'prose' -and (Test-Has $_.Text '](incident-response.md#월간-점검)') }).Count -ge 1 }
    Assert 'rb-7-bootstrap-monthly: bootstrap §6 links incident-response.md#월간-점검' $ok $(if ($null -eq $h6) { "no '## §6' heading" } else { 'no prose line in §6 with ](incident-response.md#월간-점검)' })
}

# ---------- ir: incident-response ----------
Test-Group 'ir' {
    $d = $docs['incident-response']
    $ids = @('ir-1-map-table', 'ir-2-map-names', 'ir-3-map-links', 'ir-4-anchor-headings', 'ir-5-anchor-unique', 'ir-6-alert-bodies', 'ir-7-plan-link',
        'ir-8-node-a', 'ir-8-node-b', 'ir-8-le-rate-limit', 'ir-8-kafka-disk', 'ir-8-dragonfly', 'ir-8-workers', 'ir-9-monthly')
    if ($null -eq $d) { foreach ($id in $ids) { Assert $id $false (Missing 'incident-response') }; return }
    $kebab = @($expectedAlerts | ForEach-Object { ConvertTo-Kebab $_ })

    # ir-1 ~ ir-3: 맨 앞 매핑 표(머리에 '알림'과 '앵커') — '## 목적'보다 앞
    $purpose = Find-Heading $d '^목적(?![가-힣])' 2
    $mapTable = $null
    foreach ($tb in (Get-Tables $d.Info)) {
        $h = $tb.Header -join '|'
        if ($h.Contains('알림') -and $h.Contains('앵커')) { $mapTable = $tb; break }
    }
    $before = ($null -ne $mapTable) -and ($null -ne $purpose) -and ($mapTable.HeaderIndex -lt $purpose.Index)
    Assert 'ir-1-map-table: alert -> anchor table before the purpose section, exactly 13 rows' ($before -and $mapTable.Rows.Count -eq 13) $(if ($null -eq $mapTable) { 'no table with 알림 + 앵커 header' } elseif (-not $before) { 'table is not before ## 목적' } else { "rows = $($mapTable.Rows.Count)" })
    $names = @(); $links = @()
    if ($null -ne $mapTable) {
        foreach ($r in $mapTable.Rows) {
            $m = [regex]::Match($r.Cells[0], '`([A-Za-z0-9]+)`')
            $names += $(if ($m.Success) { $m.Groups[1].Value } else { '<none>' })
            $lm = [regex]::Match(($r.Cells | Select-Object -Skip 1) -join ' | ', '\]\((#[^)\s]+)\)')
            $links += $(if ($lm.Success) { $lm.Groups[1].Value } else { '<none>' })
        }
    }
    $namesOk = ($names.Count -eq 13) -and (@(for ($i = 0; $i -lt 13; $i++) { if (-not [string]::Equals($names[$i], $expectedAlerts[$i], [StringComparison]::Ordinal)) { $i } }).Count -eq 0)
    Assert 'ir-2-map-names: table rows name the 13 plan alerts in plan order' $namesOk "names = $($names -join ',')"
    $linkBad = @(for ($i = 0; $i -lt [Math]::Min($links.Count, 13); $i++) { if (-not [string]::Equals($links[$i], '#' + $kebab[$i], [StringComparison]::Ordinal)) { "$($expectedAlerts[$i]) -> $($links[$i])" } })
    Assert 'ir-3-map-links: each row links #<kebab-case(alert)>' ($links.Count -eq 13 -and $linkBad.Count -eq 0) "links = $($links.Count); bad: $($linkBad -join ' | ')"

    # ir-4 ~ ir-6: '### 알림별 대응' 아래 H4 13개
    $alertSec = Find-Heading $d '^알림별 대응' 3
    $h4 = @()
    if ($null -ne $alertSec) {
        $secInfo = Get-SectionInfo $d $alertSec
        $secIdx = @($secInfo | ForEach-Object { $_.Index })
        $h4 = @($d.Headings | Where-Object { $_.Level -eq 4 -and $secIdx -contains $_.Index })
    }
    $slugs = @($h4 | ForEach-Object { $_.Slug })
    $orderOk = ($slugs.Count -eq 13) -and (@(for ($i = 0; $i -lt 13; $i++) { if (-not [string]::Equals($slugs[$i], $kebab[$i], [StringComparison]::Ordinal)) { $i } }).Count -eq 0)
    Assert "ir-4-anchor-headings: the alert-response H3 holds exactly 13 H4 anchors = kebab(alert), plan order" $orderOk $(if ($null -eq $alertSec) { "no '### 알림별 대응' heading" } else { "H4 slugs ($($slugs.Count)) = $($slugs -join ',')" })
    $dupe = @($kebab | Where-Object { $k = $_; @($d.Headings | Where-Object { [string]::Equals($_.Base, $k, [StringComparison]::Ordinal) }).Count -ne 1 })
    Assert 'ir-5-anchor-unique: each alert slug is produced by exactly one heading in the document' ($dupe.Count -eq 0) "not exactly once: $($dupe -join ',')"
    $thin = @()
    for ($i = 0; $i -lt $h4.Count -and $i -lt 13; $i++) {
        # '$body'는 Test-Group의 [scriptblock] 매개변수 이름이라 쓰지 않는다(점 소싱 범위). @()로 감싸지 않는다 — 쉼표로 돌려준 배열이 한 겹 더 싸인다
        $secLines = Get-SectionInfo $d $h4[$i]
        $prose = @($secLines | Where-Object { $_.Kind -eq 'prose' -and $_.Text.Trim().Length -gt 0 })
        $joined = ($secLines | ForEach-Object { $_.Text }) -join "`n"
        if (-not (Test-Has $joined ('`' + $expectedAlerts[$i] + '`')) -or $prose.Count -lt 3) { $thin += "$($slugs[$i]) (name=$((Test-Has $joined ('`' + $expectedAlerts[$i] + '`'))) lines=$($prose.Count))" }
    }
    Assert 'ir-6-alert-bodies: every alert section names its rule and has >= 3 prose lines' ($h4.Count -eq 13 -and $thin.Count -eq 0) "h4=$($h4.Count); thin: $($thin -join ' | ')"

    Assert 'ir-7-plan-link: links plan.md#observability--rollback (the single source of conditions)' (Test-Has $d.Text '](../../specs/003-platform-foundation/plan.md#observability--rollback)') 'link missing'

    # ir-8: 시나리오 6 — 제목(어느 수준이든) + 절 안 필수 어구 + 금지 어구(정본보다 좁게 쓴 옛 문면 — 2026-12-11 리뷰 F7 · F12)
    #   Dragonfly: 창 상한 = 다음 tick(30 s) + 앞선 작업 마감(대조 120 s · 위임 한 시도 20 s) + 워커 재접속(data-model §3 · contracts/denylist.md)
    #   Workers: Free 한도는 두 축 — 일 요청 수(초과 429/1027) · 호출당 CPU 10 ms(초과 1102). CPU는 일 한도가 아니다
    $scen = @(
        @('ir-8-node-a', '노드 A 장애', @('break-glass', 'Vault', 'Argo'), @()),
        @('ir-8-node-b', '노드 B 장애', @('PVC', 'restore-drill', '재부팅'), @()),
        @('ir-8-le-rate-limit', 'LE 레이트 리밋', @('staging', 'Certificate'), @()),
        @('ir-8-kafka-disk', 'Kafka 디스크 포화', @('PvcUsageHigh', 'OutboxOldestPending'), @()),
        @('ir-8-dragonfly', 'Dragonfly 유실', @('SessionRevocationLog', '센티널', '30 s', '120 s', '20 s', '재접속', 'data-model.md#3-', 'contracts/denylist.md'), @('실제 창은 최대 30 s다')),
        @('ir-8-workers', 'Workers 한도', @('VD-2', 'Cache Rule', '프리렌더', '429/1027', '10 ms', '1102'), @('일 한도(요청 · CPU)'))
    )
    foreach ($s in $scen) {
        $h = Find-Heading $d ([regex]::Escape($s[1]))
        if ($null -eq $h) { Assert "$($s[0]): scenario section with its required terms" $false 'heading missing'; continue }
        $joined = ((Get-SectionInfo $d $h) | ForEach-Object { $_.Text }) -join "`n"
        $miss = @($s[2] | Where-Object { -not (Test-Has $joined $_) })
        $bad = @($s[3] | Where-Object { Test-Has $joined $_ })
        Assert "$($s[0]): scenario section with its required terms" ($miss.Count -eq 0 -and $bad.Count -eq 0) "missing in section: $($miss -join ', '); forbidden present: $($bad -join ', ')"
    }

    # ir-9: 월간 점검 절 — incident-response 또는 secret-rotation, 담당 · 주기 + 네 항목
    $mh = $null; $md = $null
    foreach ($k in 'incident-response', 'secret-rotation') {
        if ($null -eq $docs[$k]) { continue }
        $x = Find-Heading $docs[$k] '월간 점검'
        if ($null -ne $x) { $mh = $x; $md = $docs[$k]; break }
    }
    # M6(2026-12-11 리뷰 F3 · T114 보정 2026-12-14): break-glass O2의 finally가 못 돈 경우의 열린 채 남은 창을 정기적으로 잡는다 — 신호는
    #   변수 없는 정기 `tofu -chdir=infra/oci plan`의 break_glass_ssh delete(있으면 C1 · C2로 닫는다)이고 `length(data)` = 1이 읽기 교차 확인이다.
    #   표의 M6 행이 정확히 1개 · 필수 어구 전부 · 옛 OCI CLI 문면(「수동 제거」 · 「CLI 규칙」) 0
    if ($null -eq $mh) { Assert 'ir-9-monthly: monthly-check section with owner, cadence and the checks M1-M6' $false 'no monthly-check heading' }
    else {
        $sec = Get-SectionInfo $md $mh
        $joined = ($sec | ForEach-Object { $_.Text }) -join "`n"
        $miss = @(@('담당', '주기', 'tofu plan', 'workers-usage', '회전 캘린더', '복호화 리허설') | Where-Object { -not (Test-Has $joined $_) })
        $m6Rows = @($sec | Where-Object { $_.Kind -eq 'prose' -and $_.Text -match '^\s*\|\s*M6\s*\|' })
        if ($m6Rows.Count -ne 1) { $miss += "M6 rows=$($m6Rows.Count) (want 1)" }
        else {
            $r6 = $m6Rows[0].Text
            # fix-r1 F1(d): 규칙 수 ≠ 1 또는 description 규칙 ≠ 0 = 상태 밖 규칙 → break-glass 「실패 시」 같은 항목
            #   fix-r2 N3: description 규칙 0인데 규칙 수 ≠ 1(부트스트랩 잔여 · 콘솔 규칙) = 멈추고 사용자에게(되풀이 금지)
            $miss += @(@('nsg-cluster', 'tofu -chdir=infra/oci plan', 'break_glass_ssh', 'delete', 'length(data)', 'C1', 'C2', 'break-glass temp ssh (remove me)', '상태 밖 규칙', '멈추고 사용자에게') | Where-Object { -not (Test-Has $r6 $_) } | ForEach-Object { "M6 row lacks '$_'" })
            $miss += @(@('수동 제거', 'CLI 규칙') | Where-Object { Test-Has $r6 $_ } | ForEach-Object { "M6 row still says '$_'" })
        }
        Assert 'ir-9-monthly: monthly-check section with owner, cadence and the checks M1-M6' ($miss.Count -eq 0) "missing: $($miss -join ', ')"
    }
}

# ---------- ir-10 · ir-11: T099 runbook_url ↔ 앵커 교차 · 슬러그 규칙 문면 (리뷰 F6) ----------
Test-Group 'ir-xref' {
    $d = $docs['incident-response']
    $ids = @('ir-10-runbook-url-xref', 'ir-11-slug-rule', 'ir-12-runbook-url-wording')
    if ($null -eq $d) { foreach ($id in $ids) { Assert $id $false (Missing 'incident-response') }; return }
    $arPath = Join-Path $repo 'infra/grafana/alert-rules.json'
    if (-not (Test-Path -LiteralPath $arPath -PathType Leaf)) { Assert 'ir-10-runbook-url-xref: every T099 runbook_url fragment = kebab(rule name) and is an incident-response anchor' $false 'precondition failed: infra/grafana/alert-rules.json missing (T099)' }
    else {
        $prefix = 'docs/runbooks/incident-response.md#'
        $probs = @()
        $rules = $null
        try { $rules = @(($utf8.GetString([IO.File]::ReadAllBytes($arPath)) | ConvertFrom-Json -NoEnumerate).rules) } catch { $probs += "parse error: $($_.Exception.Message)" }
        if ($null -ne $rules) {
            $names = @()
            foreach ($r in $rules) {
                $n = [string]$r.name; $u = [string]$r.runbook_url; $names += $n
                if (-not $u.StartsWith($prefix, [StringComparison]::Ordinal)) { $probs += "$n -> '$u' (prefix)"; continue }
                $frag = $u.Substring($prefix.Length)
                if (-not [string]::Equals($frag, (ConvertTo-Kebab $n), [StringComparison]::Ordinal)) { $probs += "$n -> #$frag (want #$(ConvertTo-Kebab $n))" }
                if (-not $d.Anchors.Contains($frag)) { $probs += "$n -> #$frag (no such anchor in incident-response.md)" }
            }
            $extra = @($names | Where-Object { $expectedAlerts -cnotcontains $_ })
            $absent = @($expectedAlerts | Where-Object { $names -cnotcontains $_ })
            if ($rules.Count -ne 13 -or $extra.Count -gt 0 -or $absent.Count -gt 0) { $probs += "rules=$($rules.Count) extra=[$($extra -join ',')] absent=[$($absent -join ',')]" }
        }
        Assert 'ir-10-runbook-url-xref: every T099 runbook_url fragment = kebab(rule name) and is an incident-response anchor' ($probs.Count -eq 0) ($probs -join ' | ')
    }
    # ir-11: 「슬러그 규칙:」 줄의 예시 짝이 ConvertTo-Kebab과 같고, 약어 예시가 있다(문면만 읽고 다른 규칙을 짜는 일이 없게)
    $rl = @($d.Info | Where-Object { $_.Kind -eq 'prose' -and $_.Text -match '^슬러그 규칙:' })
    if ($rl.Count -ne 1) { Assert 'ir-11-slug-rule: slug-rule line gives >= 2 examples incl. an acronym, all = ConvertTo-Kebab' $false "'슬러그 규칙:' lines = $($rl.Count)" }
    else {
        $pairs = @([regex]::Matches($rl[0].Text, '`([A-Za-z0-9]+)`\s*→\s*`([a-z0-9-]+)`') | ForEach-Object { , @($_.Groups[1].Value, $_.Groups[2].Value) })
        $bad = @($pairs | Where-Object { -not [string]::Equals((ConvertTo-Kebab $_[0]), $_[1], [StringComparison]::Ordinal) } | ForEach-Object { "$($_[0]) -> $($_[1]) (function: $(ConvertTo-Kebab $_[0]))" })
        $acr = @($pairs | Where-Object { $_[0] -cmatch '[A-Z]{2}' }).Count
        Assert 'ir-11-slug-rule: slug-rule line gives >= 2 examples incl. an acronym, all = ConvertTo-Kebab' ($pairs.Count -ge 2 -and $acr -ge 1 -and $bad.Count -eq 0) "pairs=$($pairs.Count) acronym=$acr bad: $($bad -join ' | ')"
    }
    # ir-12(fix-r2 N5): alert-rules.json의 runbook_url은 저장소 상대 경로 리터럴이고 annotation은 infra/grafana/alerting.tf가 var.runbook_base_url을
    #   앞에 붙인 절대 URL이다 — 머리 인용문은 그 둘을 구분해 적는다. T099는 함수로 runbook_url을 만들지 않는다(리터럴이 함수 결과와 같아야 할 뿐이다)
    $firstH2 = @($d.Headings | Where-Object { $_.Level -eq 2 } | Select-Object -First 1)
    $headEnd = if ($firstH2.Count -eq 1) { $firstH2[0].Index } else { $d.Lines.Count }
    $quote = (@($d.Info | Where-Object { $_.Kind -eq 'prose' -and $_.Index -lt $headEnd -and $_.Text -match '^>\s' }) | ForEach-Object { $_.Text }) -join "`n"
    $p12 = @()
    if ($quote.Length -eq 0) { $p12 += 'no head blockquote before the first H2' }
    else { $p12 += @(@('저장소 상대 경로', '`runbook_base_url`') | Where-Object { -not (Test-Has $quote $_) } | ForEach-Object { "head note missing '$_'" }) }
    if ($rl.Count -eq 1) {
        $p12 += @(@('ir-10', 'kebab-parity') | Where-Object { -not (Test-Has $rl[0].Text $_) } | ForEach-Object { "slug-rule line missing '$_'" })
        if (Test-Has $rl[0].Text '같은 함수로 `runbook_url`을 만든다') { $p12 += "slug-rule line still says T099 builds runbook_url with the function" }
    }
    else { $p12 += "'슬러그 규칙:' lines = $($rl.Count)" }
    Assert 'ir-12-runbook-url-wording: runbook_url = repo-relative literal (annotation = runbook_base_url + path) that must equal the function output' ($p12.Count -eq 0) ($p12 -join ' | ')
}

# ---------- rl: rollback (T106) ----------
Test-Group 'rl' {
    $d = $docs['rollback']
    $ids = @('rl-1-k3s-order', 'rl-2-cluster-reset', 'rl-3-downtime', 'rl-4-irreversible', 'rl-5-paths', 'rl-6-operator-deletions',
        'rl-7-event-loss', 'rl-8-token-pair', 'rl-9-k-checks')
    if ($null -eq $d) { foreach ($id in $ids) { Assert $id $false (Missing 'rollback') }; return }

    # rl-1: 'K3s 롤백' 제목 절의 번호 목록 1–6 — 단계 순서 = 과제 문면 그대로
    $kh = Find-Heading $d 'K3s 롤백'
    $items = @()
    if ($null -ne $kh) {
        foreach ($e in (Get-SectionInfo $d $kh)) {
            if ($e.Kind -ne 'prose') { continue }
            $m = [regex]::Match($e.Text, '^(\d+)\.\s+(.*)$')
            if ($m.Success) { $items += [pscustomobject]@{ N = [int]$m.Groups[1].Value; Text = $m.Groups[2].Value } }
        }
    }
    $steps = @(
        @('INSTALL_K3S_VERSION'),
        @('systemctl stop k3s'),
        @('.age', '복호화'),
        @('server/db/state.db', '-wal', '-shm', 'server/token', 'server/cred/', 'server/tls/'),
        @('systemctl start k3s'),
        @('노드 B', '재조인')
    )
    $probs = @()
    if ($items.Count -lt 6) { $probs += "numbered items = $($items.Count)" }
    else {
        for ($i = 0; $i -lt 6; $i++) {
            if ($items[$i].N -ne $i + 1) { $probs += "item $i numbered $($items[$i].N)" }
            $miss = @($steps[$i] | Where-Object { -not (Test-Has $items[$i].Text $_) })
            if ($miss.Count -gt 0) { $probs += "step $($i + 1) missing: $($miss -join ', ')" }
        }
    }
    Assert 'rl-1-k3s-order: K3s rollback steps 1-6 in the task order (pin reinstall -> stop -> decrypt -> restore 4 paths -> start -> node B rejoin)' ($null -ne $kh -and $probs.Count -eq 0) $(if ($null -eq $kh) { "no heading containing 'K3s 롤백'" } else { $probs -join ' | ' })

    $cr = @($d.Info | Where-Object { $_.Kind -eq 'prose' -and (Test-Has $_.Text 'k3s server --cluster-reset') -and (Test-Has $_.Text '금지') -and (Test-Has $_.Text 'etcd') -and (Test-Has $_.Text '비가역') })
    Assert "rl-2-cluster-reset: prose line forbids 'k3s server --cluster-reset' (etcd, irreversible)" ($cr.Count -ge 1) 'no prose line with k3s server --cluster-reset + 금지 + etcd + 비가역'
    Assert 'rl-3-downtime: planned downtime stated' (Test-Has $d.Text '계획 다운타임') "phrase '계획 다운타임' missing"

    # rl-4: 비가역 변경 표 — 머리 '복구 경로' · 'RPO' · 'RTO', 필수 행 6, RPO · RTO 칸이 비지 않음
    $irr = $null
    foreach ($tb in (Get-Tables $d.Info)) { $h = $tb.Header -join '|'; if ($h.Contains('복구 경로') -and $h.Contains('RPO') -and $h.Contains('RTO')) { $irr = $tb; break } }
    if ($null -eq $irr) { Assert 'rl-4-irreversible: irreversible-change table (recovery path, RPO, RTO) covers the six changes' $false 'no table with 복구 경로 + RPO + RTO header' }
    else {
        $rpoCol = [Array]::FindIndex([string[]]$irr.Header, [Predicate[string]] { param($x) $x.Contains('RPO') })
        $rtoCol = [Array]::FindIndex([string[]]$irr.Header, [Predicate[string]] { param($x) $x.Contains('RTO') })
        $need = @('CNPG', 'Strimzi', 'metadataVersion', 'PG major', 'Authentik', 'contract')
        $miss = @($need | Where-Object { $n = $_; @($irr.Rows | Where-Object { Test-Has $_.Cells[0] $n }).Count -eq 0 })
        $empty = @($irr.Rows | Where-Object { $_.Cells.Count -le [Math]::Max($rpoCol, $rtoCol) -or $_.Cells[$rpoCol].Length -eq 0 -or $_.Cells[$rtoCol].Length -eq 0 } | ForEach-Object { $_.Cells[0] })
        Assert 'rl-4-irreversible: irreversible-change table (recovery path, RPO, RTO) covers the six changes' ($miss.Count -eq 0 -and $empty.Count -eq 0) "missing rows: $($miss -join ', '); empty RPO/RTO: $($empty -join ', ')"
    }

    # rl-5: 롤백 경로 표 — 머리 '시간 한계', 필수 경로 8, 시간 한계 칸이 비지 않음
    $pt = $null
    foreach ($tb in (Get-Tables $d.Info)) { if (($tb.Header -join '|').Contains('시간 한계')) { $pt = $tb; break } }
    if ($null -eq $pt) { Assert 'rl-5-paths: rollback path table with a time limit per path' $false 'no table with 시간 한계 header' }
    else {
        $tl = [Array]::FindIndex([string[]]$pt.Header, [Predicate[string]] { param($x) $x.Contains('시간 한계') })
        $all = ($pt.Rows | ForEach-Object { $_.Text }) -join "`n"
        $miss = @(@('git revert', 'wrangler rollback', 'Delete=confirm', 'PITR', '가역 마이그레이션', 'restore-drill', 'prevent_destroy', 'DNS') | Where-Object { -not (Test-Has $all $_) })
        $empty = @($pt.Rows | Where-Object { $_.Cells.Count -le $tl -or $_.Cells[$tl].Length -eq 0 } | ForEach-Object { $_.Cells[0] })
        Assert 'rl-5-paths: rollback path table with a time limit per path' ($miss.Count -eq 0 -and $empty.Count -eq 0 -and $pt.Rows.Count -ge 8) "rows=$($pt.Rows.Count); missing: $($miss -join ', '); empty time limit: $($empty -join ', ')"
    }

    $bv = @($d.Info | Where-Object { $_.Kind -eq 'prose' -and (Test-Has $_.Text '부트 볼륨') -and (Test-Has $_.Text '운영자') })
    $os = @($d.Info | Where-Object { $_.Kind -eq 'prose' -and (Test-Has $_.Text 'Object Storage') -and (Test-Has $_.Text '운영자') })
    Assert 'rl-6-operator-deletions: old boot volume and Object Storage cleanup are marked operator actions' ($bv.Count -ge 1 -and $os.Count -ge 1) "boot-volume lines=$($bv.Count) object-storage lines=$($os.Count)"

    # rl-7(리뷰 F1): outbox는 발행 성공 행을 DELETE한다(data-model §4 · contracts/events.md) — Kafka 클러스터를 다시 만들면 토픽에만 있던 이벤트
    #   (보존 7일 분)와 소비 오프셋을 잃는다. Strimzi · metadataVersion 행의 RPO 칸은 그 손실을 말하고, 표 어디에도 「재발행」 · RPO 「이벤트 0」이 없다
    if ($null -eq $irr) { Assert 'rl-7-event-loss: Kafka rows state the lost topic-only events and offsets (no outbox re-publish claim)' $false 'precondition failed: no irreversible-change table' }
    else {
        $probs = @()
        $kRows = @($irr.Rows | Where-Object { (Test-Has $_.Cells[0] 'Strimzi') -or (Test-Has $_.Cells[0] 'metadataVersion') })
        if ($kRows.Count -ne 2) { $probs += "Kafka rows = $($kRows.Count) (want 2)" }
        foreach ($r in $kRows) {
            $rpo = if ($r.Cells.Count -gt $rpoCol) { $r.Cells[$rpoCol] } else { '' }
            $miss = @(@('토픽', '7일', '오프셋', 'pending') | Where-Object { -not (Test-Has $rpo $_) })
            if ($miss.Count -gt 0) { $probs += "$($r.Cells[0].Substring(0, [Math]::Min(20, $r.Cells[0].Length)))…: RPO missing $($miss -join ', ')" }
            if (Test-Has $rpo '이벤트 0') { $probs += "$($r.Cells[0].Substring(0, [Math]::Min(20, $r.Cells[0].Length)))…: RPO says '이벤트 0'" }
        }
        $all = ($irr.Rows | ForEach-Object { $_.Text }) -join "`n"
        if (Test-Has $all '재발행') { $probs += "table says '재발행' x$(Get-Count $all '재발행')" }
        Assert 'rl-7-event-loss: Kafka rows state the lost topic-only events and offsets (no outbox re-publish claim)' ($probs.Count -eq 0) ($probs -join ' | ')
    }

    # rl-8(리뷰 F8): 「전제(K3s)」 — 번들 ts가 마지막 K3s 토큰 회전보다 앞서면 그 시점의 서버 토큰(회전 뒤 7일 보관)을 token-file에 둔다(VD-15)
    $pre = @()
    if ($null -ne $kh) {
        $in = $false
        foreach ($e in (Get-SectionInfo $d $kh)) {
            if ($e.Kind -ne 'prose') { continue }
            if ($e.Text -match '^\*\*전제\(K3s\)\*\*') { $in = $true; continue }
            if ($in -and $e.Text -match '^\*\*') { break }
            if ($in) { $pre += $e.Text }
        }
    }
    #   fix-r2 N1: 회전 절차(secret-rotation 「K3s 토큰」 행)는 노드 B token-file도 새 토큰으로 바꾼다 — 짝은 노드 B까지 덮고, 6단계의
    #   「손대지 않아도 다시 붙는다」는 토큰 회전이 끼지 않은 경우에만 성립한다고 적는다
    $pj = $pre -join "`n"
    $miss8 = @(@('토큰 회전', 'token-file', '7일', 'VD-15', 'secret-rotation.md', '노드 B') | Where-Object { -not (Test-Has $pj $_) })
    if ($items.Count -lt 6) { $miss8 += "numbered step 6 absent" }
    elseif ((Test-Has $items[5].Text '손대지 않아도') -and -not (Test-Has $items[5].Text '토큰 회전이 끼지 않은 경우')) { $miss8 += "step 6 says '손대지 않아도' without '토큰 회전이 끼지 않은 경우'" }
    Assert "rl-8-token-pair: '전제(K3s)' pairs an old bundle with the server token of its time (token-file · rotation · 7 days · node B), step 6 conditional" ($pre.Count -gt 0 -and $miss8.Count -eq 0) $(if ($pre.Count -eq 0) { "no '**전제(K3s)**' block in the K3s rollback section" } else { "missing: $($miss8 -join ', ')" })

    # rl-9(리뷰 F10): restore-drill §7의 K5 = 평문 소거 자신 — 소거의 전제는 K1–K4, 검증 표의 K3s 행은 K5를 소거로 따로 적는다
    $wipe = @($d.Info | Where-Object { $_.Kind -eq 'prose' -and (Test-Has $_.Text '**평문 소거**') })
    $vrow = @($d.Info | Where-Object { $_.Kind -eq 'prose' -and $_.Text -match '^\|\s*K3s\s*\|' })
    $p9 = @()
    if ($wipe.Count -ne 1) { $p9 += "'**평문 소거**' lines = $($wipe.Count)" } elseif (-not (Test-Has $wipe[0].Text 'K1–K4') -or (Test-Has $wipe[0].Text 'K1–K5')) { $p9 += 'wipe precondition must be K1–K4 (not K1–K5)' }
    if ($vrow.Count -ne 1) { $p9 += "verification K3s rows = $($vrow.Count)" } elseif (-not (Test-Has $vrow[0].Text 'K1–K4') -or -not (Test-Has $vrow[0].Text 'K5 = 평문 소거')) { $p9 += "verification K3s row must read 'K1–K4(…) + K5 = 평문 소거'" }
    Assert 'rl-9-k-checks: plaintext wipe waits for K1–K4 (K5 is the wipe itself)' ($p9.Count -eq 0) ($p9 -join ' | ')
}

# ---------- bg: break-glass ----------
Test-Group 'bg' {
    $d = $docs['break-glass']
    $ids = @('bg-1-ssh22', 'bg-2-argo-admin', 'bg-3-generate-root', 'bg-4-no-oci-cli-rule', 'bg-5-apply-lines', 'bg-6-readme-index')
    if ($null -eq $d) { foreach ($id in $ids) { Assert $id $false (Missing 'break-glass') }; return }
    $checks = @(
        # bg-1(T114 보정 2026-12-14 — 계약 hostnames-and-access.md §오리진 보호 3중): 22는 OpenTofu 변수 break_glass_ssh_cidr로만 연다 —
        #   저장한 plan(-out) → tofu show -json 기계 판정(break_glass_ssh[0] create 1 · 닫기는 delete 1) → sha256 기록 · apply 직전 해시 재대조 →
        #   Read-Host yes → apply, O2의 finally가 닫기 plan을 같은 판정으로 통과시킨 뒤에만 자동 apply, 못 하면 수동 C1(판정) · C2(apply).
        #   finally가 못 돈 경우(창 강제 종료 · 전원)의 정기 안전망 = 월간 점검 M6(리뷰 F3). 옛 OCI CLI 규칙 add/remove는 0.
        #   fix-r1: 「닫을 것 없음」은 description 규칙 수 0으로 확인(F1 — 상태 밖 규칙 · errored.tfstate state push · import VD-BG-1) · 닫기 전용
        #   -target 대안 C1t(F2) · 지연된 data 읽기 STOP 문구(리뷰 답 6) · 입력 검사 Test-BgCidr = 비공인 /32 거부(F4) · 같은 /32 창(F9) · -auto-approve 0
        @('bg-1-ssh22', '22', @('nsg-cluster', '/32', '자동 제거', 'break_glass_ssh_cidr', 'break_glass_ssh[0]', '-out=', 'tofu show -json', 'delete', 'finally',
                'Get-FileHash -Algorithm SHA256', '해시 재대조', 'Read-Host', 'C1', 'C2', 'oci network nsg rules list', 'hostnames-and-access.md', '](incident-response.md#월간-점검)', 'M6',
                'length(data[?description==', '상태 밖 규칙', 'errored.tfstate', 'state push', 'tofu -chdir=infra/oci import', 'networkSecurityGroups/', 'VD-BG-1',
                'C1t', '-target=oci_core_network_security_group_security_rule.break_glass_ssh[0]', 'deferred data read', 'Test-BgCidr', '같은 /32',
                # fix-r2: N1 push 거부 → 저장소 밖 운영자 전용 위치로 옮김 · N3 선언 밖 규칙(부트스트랩 잔여 · 콘솔) = 멈추고 사용자에게 + 규칙 링크 ·
                #   N4 O1 사전 확인 · N5 E1(판정 — lineage · serial · 주소) / E2(해시 재대조 → push) · N6 \z · N7 VD-BG-1 평시 사전 확인(P)
                'Move-Item', 'LOCALAPPDATA', 'T014 temp ssh (remove me)', '](../../.claude/rules/infra.md#opentofu)', 'showing only the declared rules', '멈추고 사용자에게',
                'description 규칙이 이미', 'E1', 'E2', 'state pull', 'lineage', '/32\z', '평시 사전 확인', '-generate-config-out', 'cluster_self_all'),
            @('nsg rules add', 'nsg rules remove', '-lock=false', '-auto-approve')),
        # bg-2: `argocd account bcrypt --password`는 평문을 argv로 넘긴다 — 위생 규칙(argv 0)의 예외를 문면에 밝히고, 명령줄 감사가 켜져 있으면
        #   블록이 비밀번호를 묻기 전에 멈춘다(리뷰 F11). stdin 대안은 출력에서 해시만 남긴다 — 사용자 이름 인자가 빠진 옛 예시
        #   `htpasswd -niB`(사용법 오류 · 출력 'admin:' 접두)는 0(fix-r2 N4)
        @('bg-2-argo-admin', 'Argo', @('admin.enabled', 'argocd-secret', 'bootstrap/argocd', 'argv 예외', 'ProcessCreationIncludeCmdLine_Enabled', 'stdin', '해시만'), @('`htpasswd -niB`')),
        @('bg-3-generate-root', 'generate-root', @('recovery key', '2/3', 'vault-unseal.md', '-decode'), @())
    )
    foreach ($c in $checks) {
        $h = Find-Heading $d ([regex]::Escape($c[1])) 3
        if ($null -eq $h) { Assert "$($c[0]): section (H3 containing '$($c[1])')" $false 'heading missing'; continue }
        $joined = ((Get-SectionInfo $d $h) | ForEach-Object { $_.Text }) -join "`n"
        $miss = @($c[2] | Where-Object { -not (Test-Has $joined $_) })
        $bad = @($c[3] | Where-Object { Test-Has $joined $_ })
        Assert "$($c[0]): section (H3 containing '$($c[1])')" ($miss.Count -eq 0 -and $bad.Count -eq 0) "missing in section: $($miss -join ', '); forbidden present: $($bad -join ', ')"
    }
    # bg-4(T114 보정 2026-12-14): 문서 전체(검증 · 되돌리기 · 관련 문서 표 포함)에 옛 OCI CLI 임시 규칙 경로가 남지 않는다 — 규칙 add/remove 명령 0 ·
    #   「OCI CLI 임시 규칙」 · 「수동 제거」 문구 0
    $old = @('nsg rules add', 'nsg rules remove', 'OCI CLI 임시 규칙', '수동 제거')
    $hits = @($old | Where-Object { Test-Has $d.Text $_ } | ForEach-Object { "'$_' x$(Get-Count $d.Text $_)" })
    Assert 'bg-4-no-oci-cli-rule: break-glass.md as a whole has no OCI CLI temporary-rule path left (no nsg rules add/remove, no OCI CLI 임시 규칙 / 수동 제거 wording)' ($hits.Count -eq 0) "found: $($hits -join ' | ')"

    # bg-5(fix-r1 F8 · fix-r2 범위 확장): break-glass 22 경로의 tofu 명령 허용 목록. 대상 = 22 절(H3) · 「검증」 H2 · 「되돌리기」 H2의 모든 코드 펜스 +
    #   문서 전체 산문의 인라인 코드.
    #   - 펜스: 정보 문자열이 정확히 'powershell'이 아닌데 tofu를 담으면 FAIL(pwsh · 정보 문자열 없음 등). powershell 펜스는 PowerShell 파서로 읽는다
    #     (구문 오류 FAIL).
    #   - 명령: 이름이 tofu · tofu.exe(경로 포함 · 대소문자 무시)인 CommandAst. & · . 호출의 명령 이름이 리터럴이 아니면 FAIL(간접 호출 — 무엇을
    #     부르는지 정적으로 볼 수 없다). Invoke-Expression · iex · Start-Process 계열 0.
    #   - 하위 명령 허용: plan · show · output · apply · import · state list · state push(블록 첫 줄 '# P '인 평시 사전 확인 블록만 init 추가 ·
    #     '# E1 '인 errored.tfstate 판정 블록만 읽기 전용 state pull 추가 — 원격 lineage · serial은 show -json에 없다). 그 밖(destroy · force-unlock …) FAIL.
    #   - 플래그 허용(하위 명령별 · 그 밖은 FAIL — -force · -auto-approve · -replace · -lock=false · -refresh=false …): 모든 명령에 -chdir 정확히 1개 =
    #     -chdir=infra/oci(P 블록의 init · plan만 -chdir=$vd) · plan: -input=false · -out=$…Plan · -var · -detailed-exitcode · -target(C1t 블록만 · 정확한 주소) ·
    #     P 블록만 -generate-config-out= · show: -json · output: -raw · apply: -input=false · import: -input=false · -var · init(P): -input=false ·
    #     state list/push: 없음. -var 값은 break_glass_ssh_cidr=$… 만.
    #   - 위치 인자: apply = 저장한 plan 변수($…Plan) 정확히 1 · plan · init = 0 · import = 2 · state push = 1 · apply >= 3 · -target >= 1.
    #   - 인라인 코드(산문): tofu를 담은 스팬에 destroy가 있으면 FAIL · apply가 있으면 $…Plan 변수를 이름으로 담아야 한다.
    $bgTarget = '-target=oci_core_network_security_group_security_rule.break_glass_ssh[0]'
    $bh = Find-Heading $d '22' 3
    $p5 = @(); $nApply = 0; $nTarget = 0; $nBlocks = 0; $nTofu = 0
    if ($null -eq $bh) { $p5 += "no H3 containing '22'" }
    else {
        # Get-SectionInfo는 쉼표로 배열을 돌려준다 — 변수에 받은 뒤 더한다(@(Get-…)는 한 겹 더 싸인다)
        $scopeInfo = Get-SectionInfo $d $bh; $scopeInfo = @($scopeInfo)
        foreach ($h2 in @('^검증(?![가-힣])', '^되돌리기(?![가-힣])')) { $hx = Find-Heading $d $h2 2; if ($null -ne $hx) { $si = Get-SectionInfo $d $hx; $scopeInfo += $si } else { $p5 += "no H2 matching $h2" } }
        $fences = New-Object System.Collections.Generic.List[object]; $cur = $null; $curInfo = ''
        foreach ($e in $scopeInfo) {
            if ($e.Kind -eq 'fence') {
                if ($null -eq $cur) { $cur = New-Object System.Collections.Generic.List[string]; $curInfo = ([regex]::Match($e.Text, '^\s*(?:`{3,}|~{3,})(.*)$').Groups[1].Value).Trim() }
                else { $fences.Add([pscustomobject]@{ Info = $curInfo; Text = ($cur -join "`n") }); $cur = $null }
                continue
            }
            if ($e.Kind -eq 'code' -and $null -ne $cur) { $cur.Add($e.Text) }
        }
        $nBlocks = $fences.Count
        $allow = @{
            'plan' = '^-(input=false|out=\$\w*Plan|var|detailed-exitcode|target=.+)$'; 'show' = '^-json$'; 'output' = '^-raw$'; 'apply' = '^-input=false$'
            'import' = '^-(input=false|var)$'; 'state list' = '^$'; 'state push' = '^$'; 'state pull' = '^$'; 'init' = '^-input=false$'
        }
        $posCount = @{ 'plan' = 0; 'apply' = 1; 'import' = 2; 'state list' = 0; 'state push' = 1; 'state pull' = 0; 'init' = 0 }
        foreach ($fb in $fences) {
            $first = ($fb.Text -split "`n")[0]
            if (-not [string]::Equals($fb.Info, 'powershell', [StringComparison]::Ordinal)) {
                if ($fb.Text -match '(?i)\btofu(\.exe)?\b') { $p5 += "fence with info string '$($fb.Info)' (not 'powershell') contains tofu (first line '$first')" }
                continue
            }
            $isP = $first.StartsWith('# P '); $isC1t = $first.StartsWith('# C1t '); $isE1 = $first.StartsWith('# E1 ')
            $tk = $null; $er = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseInput($fb.Text, [ref]$tk, [ref]$er)
            if ($er.Count -gt 0) { $p5 += "block '$first': $($er.Count) parse error(s), first at line $($er[0].Extent.StartLineNumber): $($er[0].Message)"; continue }
            foreach ($c in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true)) {
                $el = @($c.CommandElements); $line = $c.Extent.Text
                if ($el.Count -eq 0) { continue }
                $literal = $el[0] -is [System.Management.Automation.Language.StringConstantExpressionAst]
                if ($c.InvocationOperator -ne 'Unknown' -and -not $literal) { $p5 += "indirect call ($($c.InvocationOperator)) with a non-literal command name (block '$first'): $line"; continue }
                $name = if ($literal) { $el[0].Value } else { '' }
                if ($name -match '(?i)^(invoke-expression|iex|start-process|saps|start)$') { $p5 += "dynamic execution '$name' (block '$first'): $line"; continue }
                if ($name -notmatch '(?i)(^|[\\/])tofu(\.exe)?$') { continue }
                $nTofu++
                $flags = @(); $pos = @(); $vals = @()
                for ($k = 1; $k -lt $el.Count; $k++) {
                    $t = $el[$k].Extent.Text
                    if ($el[$k] -is [System.Management.Automation.Language.CommandParameterAst] -or $t -match '^["'']?-') {
                        $f = $t.Trim('"', "'"); $flags += $f
                        if (($f -ceq '-var' -or $f -ceq '-target') -and $k + 1 -lt $el.Count) { $k++; $vals += , @($f, $el[$k].Extent.Text.Trim('"', "'")) }
                    } else { $pos += $el[$k] }
                }
                $sub = if ($pos.Count -gt 0) { "$($pos[0].Extent.Text)".Trim('"', "'") } else { '' }
                $restStart = 1
                if ($sub -ceq 'state' -and $pos.Count -gt 1) { $sub = 'state ' + "$($pos[1].Extent.Text)".Trim('"', "'"); $restStart = 2 }
                $rest = @($pos | Select-Object -Skip $restStart)
                $okSubs = @('plan', 'show', 'output', 'apply', 'import', 'state list', 'state push') + $(if ($isP) { @('init') } else { @() }) + $(if ($isE1) { @('state pull') } else { @() })
                if ($okSubs -cnotcontains $sub) { $p5 += "tofu subcommand '$sub' not allowed (block '$first'): $line"; continue }
                $chdirs = @($flags | Where-Object { $_ -like '-chdir=*' })
                $wantChdir = if ($isP -and @('init', 'plan') -ccontains $sub) { '-chdir=$vd' } else { '-chdir=infra/oci' }
                if ($chdirs.Count -ne 1 -or -not [string]::Equals($chdirs[0], $wantChdir, [StringComparison]::Ordinal)) { $p5 += "tofu without exactly one $wantChdir (block '$first'): $line" }
                foreach ($f in @($flags | Where-Object { $_ -notlike '-chdir=*' })) {
                    $okF = $f -cmatch $allow[$sub]
                    if ($f -like '-generate-config-out=*') { $okF = ($isP -and $sub -ceq 'plan') }
                    if (-not $okF) { $p5 += "tofu $sub flag '$f' not allowed (block '$first'): $line" }
                }
                foreach ($v in $vals) {
                    if ($v[0] -ceq '-var' -and $v[1] -notmatch '^break_glass_ssh_cidr=\$\w+$') { $p5 += "-var value '$($v[1])' is not break_glass_ssh_cidr=`$… (block '$first'): $line" }
                }
                foreach ($f in @($flags | Where-Object { $_ -like '-target*' })) {
                    $nTarget++
                    if ($sub -cne 'plan' -or -not $isC1t -or -not [string]::Equals($f, $bgTarget, [StringComparison]::Ordinal)) { $p5 += "-target outside the C1t close plan or not exactly '$bgTarget' (block '$first'): $line" }
                }
                if ($posCount.ContainsKey($sub) -and $rest.Count -ne $posCount[$sub]) { $p5 += "tofu $sub takes $($posCount[$sub]) positional argument(s), got $($rest.Count) (block '$first'): $line" }
                if ($sub -ceq 'apply') {
                    $nApply++
                    if ($rest.Count -ne 1 -or -not ($rest[0] -is [System.Management.Automation.Language.VariableExpressionAst]) -or $rest[0].VariablePath.UserPath -notmatch 'Plan$') { $p5 += "apply without exactly one saved-plan variable argument (block '$first'): $line" }
                }
            }
        }
    }
    # 인라인 코드 — 문서 전체 산문
    foreach ($e in @($d.Info | Where-Object { $_.Kind -eq 'prose' })) {
        foreach ($m in [regex]::Matches($e.Text, '(`+)(.+?)\1')) {
            $span = $m.Groups[2].Value
            if ($span -notmatch '(?i)\btofu(\.exe)?\b') { continue }
            if ($span -match '(?i)\bdestroy\b') { $p5 += "inline code L$($e.Index + 1) names destroy: ``$span``" }
            if ($span -match '(?i)\bapply\b' -and $span -notmatch '\$\w*Plan\b') { $p5 += "inline code L$($e.Index + 1) has apply without a saved-plan variable: ``$span``" }
        }
    }
    Assert 'bg-5-apply-lines: break-glass 22 tofu allow-list -- every fence in the 22 H3 + verification/rollback H2s is powershell when it holds tofu and parses; tofu/tofu.exe commands use only plan/show/output/apply/import/state list/state push (init only in P, state pull only in E1), -chdir=infra/oci, per-subcommand flags (no -force/-auto-approve/-replace/-lock=false), apply = one saved-plan variable (>= 3), -target only in the C1t close plan (>= 1); no indirect & call; inline code: no tofu destroy, tofu apply names a saved plan' ($null -ne $bh -and $p5.Count -eq 0 -and $nApply -ge 3 -and $nTarget -ge 1) "fences=$nBlocks tofu-commands=$nTofu applies=$nApply targets=$nTarget; $($p5 -join ' | ')"

    # bg-6(fix-r1 F3): docs/README.md 색인의 break-glass 줄이 OpenTofu 변수 절차를 말한다(옛 「OCI CLI」 0)
    $bg6 = 'bg-6-readme-index: docs/README.md break-glass index line describes the OpenTofu variable procedure (break_glass_ssh_cidr, saved-plan judgment, finally auto-close), no OCI CLI'
    if ($null -eq $readme) { Assert $bg6 $false "missing: $readmePath" }
    else {
        $rl = @($readme.Lines | Where-Object { $_.Contains('](runbooks/break-glass.md)') })
        $p6 = @()
        if ($rl.Count -ne 1) { $p6 += "README lines linking runbooks/break-glass.md = $($rl.Count) (want 1)" }
        else {
            $p6 += @(@('break_glass_ssh_cidr', '저장 plan 판정', 'finally', '자동 닫기') | Where-Object { -not (Test-Has $rl[0] $_) } | ForEach-Object { "lacks '$_'" })
            if (Test-Has $rl[0] 'OCI CLI') { $p6 += "still says 'OCI CLI'" }
        }
        Assert $bg6 ($p6.Count -eq 0) ($p6 -join ' | ')
    }
}

# ---------- sr: secret-rotation ----------
Test-Group 'sr' {
    $d = $docs['secret-rotation']
    $ids = @('sr-1-matrix-header', 'sr-2-matrix-rows', 'sr-3-reload-steps', 'sr-4-calendar', 'sr-5-path-key-rows', 'sr-6-k3s-old-token')
    if ($null -eq $d) { foreach ($id in $ids) { Assert $id $false (Missing 'secret-rotation') }; return }
    $mx = $null
    foreach ($tb in (Get-Tables $d.Info)) {
        $h = $tb.Header -join '|'
        if ($h.Contains('시크릿') -and $h.Contains('Vault 경로') -and $h.Contains('소비자') -and $h.Contains('재적재') -and $h.Contains('주기')) { $mx = $tb; break }
    }
    Assert 'sr-1-matrix-header: matrix columns (secret, Vault path, consumer, reload step, cadence)' ($null -ne $mx) 'no matching table'
    if ($null -eq $mx) {
        foreach ($id in 'sr-2-matrix-rows', 'sr-3-reload-steps', 'sr-5-path-key-rows', 'sr-6-k3s-old-token') { Assert $id $false 'precondition failed: no matrix' }
    }
    else {
        $all = ($mx.Rows | ForEach-Object { $_.Text }) -join "`n"
        $need = @('web-bff', 'tester-m2m', 'tester-k8s', 'AUD', 'client secret', 'identity-admin-ro', 'SESSION_ENCRYPTION_KEY', 'DNS 토큰', '배포 토큰', '프리뷰', 'K3s 토큰',
            'dragonfly/acl', 'DB 비밀번호', 'SCRAM', 'GitHub App', 'SENTRY_AUTH_TOKEN', 'Grafana Viewer',
            'authentik/sources', 'authentik/e2e', 'grafana-cloud/iac', 'grafana-cloud/alerting')
        $miss = @($need | Where-Object { -not (Test-Has $all $_) })
        Assert 'sr-2-matrix-rows: matrix covers the T084 secret list and the data-model §8 rows' ($miss.Count -eq 0) "missing: $($miss -join ', ')"
        $miss3 = @(@('Reloader', 'wrangler secret put', 'cnpg.io/reload') | Where-Object { -not (Test-Has $all $_) })
        Assert 'sr-3-reload-steps: reload steps Reloader · wrangler secret put · cnpg.io/reload appear in the matrix' ($miss3.Count -eq 0) "missing: $($miss3 -join ', ')"

        # sr-5(리뷰 F2): data-model §8의 경로 → 키가 행 단위로 매트릭스에 있다(경로 칸 = 2열에 경로 코드 조각 · 같은 행에 키 이름) ·
        #   Grafana 스택 두 경로는 「ESO 밖」(eso-platform deny — infra/grafana 전용) · 스택 토큰 경로를 미정으로 두지 않는다
        $pathCol = [Array]::FindIndex([string[]]$mx.Header, [Predicate[string]] { param($x) $x.Contains('Vault 경로') })
        $pk = @(
            @('`kv/platform/authentik`', @('secret_key')),
            @('kv/platform/authentik/sources/github', @('client_secret')),
            @('kv/platform/authentik/sources/google', @('client_secret')),
            @('kv/platform/authentik/e2e', @('password', 'totp_seed')),
            @('kv/platform/grafana-cloud/iac', @('token', 'ESO 밖')),
            @('kv/platform/grafana-cloud/alerting', @('discord_webhook_url', 'ESO 밖')),
            # T098 보정 2026-12-14: Alloy 쓰기 토큰 = 맨 경로(닫는 백틱까지 — `/iac` · `/alerting` 행과 겹치지 않는다) · 키 token · scope 셋
            @('`kv/platform/grafana-cloud`', @('token', 'metrics:write', 'logs:write', 'traces:write'))
        )
        $p5 = @()
        foreach ($x in $pk) {
            $rows = @($mx.Rows | Where-Object { $_.Cells.Count -gt $pathCol -and (Test-Has $_.Cells[$pathCol] $x[0]) })
            if ($rows.Count -eq 0) { $p5 += "no row with $($x[0]) in the Vault path column"; continue }
            $ok = @($rows | Where-Object { $rt = $_.Text; @($x[1] | Where-Object { -not (Test-Has $rt $_) }).Count -eq 0 }).Count -ge 1
            if (-not $ok) { $p5 += "$($x[0]) row lacks: $($x[1] -join ', ')" }
        }
        if (Test-Has $all 'T099가 Vault 경로를 정한다') { $p5 += "stack token path still 'T099가 Vault 경로를 정한다'" }
        Assert 'sr-5-path-key-rows: data-model §8 Authentik and Grafana stack paths each have a row with their keys' ($p5.Count -eq 0) ($p5 -join ' | ')

        # sr-6(리뷰 F8): K3s 토큰 행 — 회전 뒤 옛 서버 토큰을 7일(번들 보존) 남겨 그 전 번들의 복원에 쓴다
        $k3 = @($mx.Rows | Where-Object { Test-Has $_.Cells[0] 'K3s 토큰' })
        Assert 'sr-6-k3s-old-token: K3s token row keeps the previous server token for 7 days (bundle retention)' ($k3.Count -eq 1 -and (Test-Has $k3[0].Text '7일') -and (Test-Has $k3[0].Text '옛 서버 토큰')) "K3s token rows=$($k3.Count)$(if ($k3.Count -eq 1) { "; 7일=$(Test-Has $k3[0].Text '7일') 옛 서버 토큰=$(Test-Has $k3[0].Text '옛 서버 토큰')" })"
    }
    $ch = Find-Heading $d '캘린더'
    if ($null -eq $ch) { Assert 'sr-4-calendar: calendar section with the T084 dated items' $false 'no heading containing 캘린더' }
    else {
        $joined = ((Get-SectionInfo $d $ch) | ForEach-Object { $_.Text }) -join "`n"
        # 'Grafana Cloud Alloy' = T098 보정 2026-12-14(Alloy 쓰기 토큰의 만료일 행)
        $miss = @(@('1년', '2029-11', 'GitHub App', '프리뷰', '배포 토큰', 'Authentik 서비스 계정', 'Grafana Cloud Alloy') | Where-Object { -not (Test-Has $joined $_) })
        Assert 'sr-4-calendar: calendar section with the T084 dated items' ($miss.Count -eq 0) "missing: $($miss -join ', ')"
    }
}

# ---------- vu: vault-unseal 토큰 표 ↔ infra/vault/policies.tf deny (T099 리뷰 N3) ----------
#   토큰 표(현재 상태 참조용)의 eso-platform 칸이 정책의 deny 경로를 전부 적는다 — 정책에 deny 쌍이 늘었는데 표가 그대로인 일(2026-12-11
#   grafana-cloud 쌍)을 막는다. 정책 ⊆ 행 한 방향만 본다(표가 먼저 들어가는 커밋 순서에서도 빨강이 되지 않게)
Test-Group 'vu' {
    $d = $docs['vault-unseal']
    $ids = @('vu-1-eso-deny')
    if ($null -eq $d) { foreach ($id in $ids) { Assert $id $false (Missing 'vault-unseal') }; return }
    $vuName = 'vu-1-eso-deny: vault-unseal token table eso-platform row names every deny path of infra/vault/policies.tf'
    $polPath = Join-Path $repo 'infra/vault/policies.tf'
    if (-not (Test-Path -LiteralPath $polPath -PathType Leaf)) { Assert $vuName $false 'precondition failed: infra/vault/policies.tf missing'; return }
    $pol = $utf8.GetString([IO.File]::ReadAllBytes($polPath))
    $deny = @([regex]::Matches($pol, '(?m)^\s*path\s+"([^"]+)"\s*\{\s*capabilities\s*=\s*\[\s*"deny"\s*\]\s*\}') | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique)
    $esoRows = @($d.Info | Where-Object { $_.Kind -eq 'prose' -and $_.Text -match '^\|\s*`eso-platform`' })
    $p = @()
    if ($deny.Count -eq 0) { $p += 'no deny path read from policies.tf (parse)' }
    if ($esoRows.Count -ne 1) { $p += "eso-platform token-table rows = $($esoRows.Count)" }
    else { $p += @($deny | Where-Object { -not (Test-Has $esoRows[0].Text ('`' + $_ + '`')) } | ForEach-Object { "row lacks deny path $_" }) }
    Assert $vuName ($p.Count -eq 0) ($p -join ' | ')
}

# ---------- rm: ram-budget ----------
Test-Group 'rm' {
    $d = $docs['ram-budget']
    if ($null -eq $d) { Assert 'rm-1-budget' $false (Missing 'ram-budget'); Assert 'rm-2-mitigation-order' $false (Missing 'ram-budget'); return }
    $miss = @(@('9 GiB', '8 GiB', '1024', 'NodeMemoryHigh', 'tests/platform/ram-budget.tests.ps1', 'SC-005') | Where-Object { -not (Test-Has $d.Text $_) })
    Assert 'rm-1-budget: budget (A 9 GiB · B 8 GiB), Mi -> GiB conversion, alert and harness named' ($miss.Count -eq 0) "missing: $($miss -join ', ')"
    $ph = Find-Heading $d '^절차(?![가-힣])' 2
    if ($null -eq $ph) { Assert 'rm-2-mitigation-order: Argo core -> Alloy -> dev quota inside the procedure section' $false 'no procedure H2' }
    else {
        $sec = Get-SectionInfo $d $ph
        $first = @(foreach ($w in 'Argo core', 'Alloy', 'dev quota') { $hit = @($sec | Where-Object { $_.Kind -eq 'prose' -and $_.Text -match '^\s*\d+\.\s' -and (Test-Has $_.Text $w) } | Select-Object -First 1); if ($hit.Count -eq 1) { $hit[0].Index } else { -1 } })
        $ok = ($first -notcontains -1) -and ($first[0] -lt $first[1]) -and ($first[1] -lt $first[2])
        Assert 'rm-2-mitigation-order: Argo core -> Alloy -> dev quota inside the procedure section' $ok "numbered-line indices (Argo core, Alloy, dev quota) = $($first -join ',')"
    }
}

# ---------- hy: 새 런북 위생 ----------
Test-Group 'hy' {
    $allowIp = '^(127\.0\.0\.1|0\.0\.0\.0|169\.254\.169\.254|10\.0\.0\.0|172\.16\.0\.0|192\.168\.0\.0|192\.0\.2\.\d{1,3}|198\.51\.100\.\d{1,3}|203\.0\.113\.\d{1,3})$'
    foreach ($rb in $newRunbooks) {
        $d = $docs[$rb]
        if ($null -eq $d) { Assert "hy-1-ip-${rb}: IPv4 literals are documentation/loopback/IMDS only" $false (Missing $rb); Assert "hy-2-id-${rb}: no OCID, no local absolute path" $false (Missing $rb); continue }
        $ips = @([regex]::Matches($d.Text, '(?<![\d.])(\d{1,3}(?:\.\d{1,3}){3})(?![\d.]*\d)') | ForEach-Object { $_.Groups[1].Value } | Where-Object { $_ -notmatch $allowIp } | Select-Object -Unique)
        Assert "hy-1-ip-${rb}: IPv4 literals are documentation/loopback/IMDS only" ($ips.Count -eq 0) "found: $($ips -join ', ')"
        $ocid = Get-Count $d.Text 'ocid1.'
        $local = [regex]::Matches($d.Text, '(?i)\b[a-z]:[\\/](users|code)[\\/]').Count
        Assert "hy-2-id-${rb}: no OCID, no local absolute path" ($ocid -eq 0 -and $local -eq 0) "ocid1.=$ocid local paths=$local"
    }
}

# ---------- rb-8: 파일 없음 선행 조건 목록 = 그룹의 단언 id 전부 (fix-r2 N3) ----------
#   그룹은 런북 파일이 없으면 '$ids' 목록을 전부 FAIL로 찍고 끝난다 — 목록에 빠진 id는 그때 출력되지 않아 PASS + FAIL 총수가 달라진다.
#   이 파일 원문에서 그룹마다 본문(그 Test-Group 줄 뒤부터 다음 그룹 · 구획 줄 · 요약 줄 전까지)의 '$ids = @(…)' 안 id 집합과 나머지 본문의
#   따옴표 안 단언 id('<접두>-<n>-<이름>' 바로 뒤가 ':' 또는 따옴표) 집합이 같은지 본다. 접두 = 그룹 이름의 첫 토막(ir-xref → ir)
Test-Group 'rb-8' {
    $groups = @('ir', 'ir-xref', 'rl', 'bg', 'sr', 'vu')
    if ($null -eq $self) { foreach ($g in $groups) { Assert "rb-8-missing-ids-${g}" $false 'precondition failed: cannot read this file' }; return }
    foreach ($g in $groups) {
        $label = "rb-8-missing-ids-${g}: the missing-file id list of group '$g' = the assertion ids in its body"
        $start = [regex]::Match($self.Text, "(?m)^Test-Group '" + [regex]::Escape($g) + "' \{")
        if (-not $start.Success) { Assert $label $false 'group not found'; continue }
        $rest = $self.Text.Substring($start.Index + $start.Length)
        $end = [regex]::Match($rest, "(?m)^(?:Test-Group '|# ---------- |Write-Host )")
        $groupText = if ($end.Success) { $rest.Substring(0, $end.Index) } else { $rest }
        $im = [regex]::Match($groupText, '\$ids\s*=\s*@\(([^)]*)\)')
        if (-not $im.Success) { Assert $label $false "no '`$ids = @(...)' list"; continue }
        $pfx = $g.Split('-')[0]
        $idPat = "(?<=['""])(" + $pfx + "-\d+-[a-z0-9]+(?:-[a-z0-9]+)*)(?=[:'""])"
        $listed = @([regex]::Matches($im.Groups[1].Value, $idPat) | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
        $used = @([regex]::Matches($groupText.Remove($im.Index, $im.Length), $idPat) | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
        $absent = @($used | Where-Object { $listed -cnotcontains $_ })
        $stale = @($listed | Where-Object { $used -cnotcontains $_ })
        Assert $label ($used.Count -gt 0 -and $absent.Count -eq 0 -and $stale.Count -eq 0) "used=$($used.Count) listed=$($listed.Count); not in `$ids: $($absent -join ', '); in `$ids but never asserted: $($stale -join ', ')"
    }
}

Write-Host "$script:pass passed, $script:fail failed"
exit ($script:fail -gt 0 ? 1 : 0)
