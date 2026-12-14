# tests/infra/tofu.tests.ps1 — OpenTofu 인프라 단언 스위트 (T006, test-first)
# Run: pwsh -NoProfile -File tests/infra/tofu.tests.ps1
# Exit 0 = all pass, 1 = failures. 외부 프레임워크 없음(tests/hooks·tests/scripts 하네스와 같은 구조).
#
# 게이트/전제(전부 fail-closed — SKIP 없음):
#   - `tofu`가 PATH에 있어야 한다(없으면 FAIL).
#   - infra/oci·infra/cloudflare 디렉터리에 *.tf가 있어야 한다(T007–T011에서 작성; 그 전에는 이 파일이 빨갛다).
#   - validate 단언은 자격 증명이 필요 없다 — *.tf(backend.tf 제외)·.terraform.lock.hcl(provider 고정)·.terraform/providers(있으면;
#     없으면 네트워크로 받는다)만 담은 임시 사본(temp 디렉터리, 끝나면 삭제)에서 `tofu init -backend=false` + `validate -json`을 돌린다.
#     실제 디렉터리에서는 init을 하지 않는다: S3 백엔드가 초기화된 디렉터리(.terraform/terraform.tfstate)는 `-backend=false`여도
#     백엔드 프로파일(~/.aws)이 없으면 "failed to get shared config profile"로 실패하므로 사본이 "무자격" 계약을 지키는 유일한 길이다.
#   - [plan] 표시 단언은 실제 infra/oci에서 `tofu plan -lock=false`(읽기 전용)가 성공해야 한다 — 유효한 OCI 자격 증명·변수(TF_VAR_*)에
#     더해 운영자의 완전한 `tofu init`(백엔드 초기화 + provider 설치)이 선행돼 있어야 한다(이 스위트는 그것을 대신하지 않는다).
#     plan이 실패하면 해당 단언은 전부 "plan JSON unavailable"로 FAIL한다(fail closed).
#     `tofu show -json` stdout은 콘솔 코드 페이지와 무관하게 UTF-8로 디코드한다(Invoke-NativeUtf8) — tofu는 항상
#     UTF-8을 내보내는데 CP949 콘솔에서 "Ampere® Altra™" 같은 비ASCII가 깨져 JSON 닫는 따옴표를 삼키던 결함의
#     수정이며, enc-1이 픽스처 왕복으로 회귀를 막는다(호출 전후로 콘솔을 Latin1로 강제·복원하므로 UTF-8 콘솔에서도
#     공허하지 않다).
#     T010부터 plan은 변수 budget_alert_email(기본값 없음)을 요구한다 — 운영자 tfvars(.gitignore) 또는 TF_VAR_budget_alert_email
#     (자리표시자 값이면 alert rule 4건이 update로 뜬다 — destroy가 아니므로 plan-2에는 무해).
#   - [tf-text] 표시 단언은 .tf 원문만 읽는다(plan JSON이 lifecycle prevent_destroy 등 일부 선언을 노출하지
#     않으므로 중괄호 균형 최소 파서로 리소스 블록을 추출해 검사한다). 자격 증명 불필요.
#     주석은 전체 행 `#`/`//`만 지원한다 — 검사 대상 리소스 블록 안에 heredoc·블록 주석(/* */)·행 끝 주석을 두지 않는다.
#     heredoc(`<<EOT`/`<<-EOT`)과 블록 주석(`/*`)은 infra/oci 디렉터리 전체에서 금지다(주석 안이라도): 하나라도 있으면 local.* 전부
#     해석 불가(마커)가 되어 plan 시점 unknown 문장의 tf-text 검사가 FAIL한다 — 이 파서는 둘을 모르므로 그 본문의 `}`·`"`가 locals
#     블록을 조기 종료해 뒤 항목을 숨기거나 그 안의 가짜 `locals { … }`가 진짜로 수집될 수 있어 fail closed로 막는다.
#   - infra/vault는 [tf-text] + 무자격 validate만 — plan 단언 없음(.claude/rules/infra.md의 하네스 예외는 infra/oci 읽기 전용 plan 하나뿐이며 넓히지 않는다)
#   - infra/vault 단언은 정규식 텍스트 검사만 쓴다 — 중괄호 파서 기반 단언을 추가하지 않으므로 그 디렉터리의 heredoc은 허용
#
# 구성 계약(T007+ 구현자가 따라야 하는 형태 — 이 스위트가 곧 계약이다):
#   - 리소스는 루트 모듈에 평면 선언(모듈 호출 없음; 이 스위트는 root_module만 순회한다 — iam-7이 planned child_modules·configuration
#     module_calls 부재를 강제해 자식 모듈 속 리소스가 검사를 비껴가지 못하게 한다).
#   - 인스턴스 리소스 이름 라벨은 (?i)node[-_]?a / (?i)node[-_]?b 패턴을 포함한다.
#   - NSG는 정확히 2개(T009 문면): platform NSG(라벨에 (?i)node[-_]?a 포함; nsg-node-a-platform) + cluster NSG(라벨에
#     (?i)cluster 포함; nsg-cluster, 두 노드 공유). 인스턴스 create_vnic_details.nsg_ids는 NSG 리소스를 직접 참조한다 —
#     노드 A = {platform, cluster}, 노드 B = {cluster}만(노드 B 전용 NSG 없음).
#   - NSG ingress 규칙은 두 부류뿐이다: platform NSG의 443/tcp ← Cloudflare IPv4 CIDR(source_type CIDR_BLOCK) / cluster NSG의
#     자기참조(source_type NETWORK_SECURITY_GROUP, source = 그 NSG 자신). 그 외 ingress(0.0.0.0/0·다른 포트·local/var 간접
#     배선)는 미분류 = FAIL. EGRESS 규칙은 분류 대상이 아니다(ingress 구멍을 만들 수 없음; 개수만 보고).
#   - break-glass 22(T114 보정 2026-12-14 — 계약 hostnames-and-access.md §오리진 보호 3중): 규칙 config의 planned 인스턴스 0은 fail closed지만
#     예외가 정확히 하나다 — 주소 oci_core_network_security_group_security_rule.break_glass_ssh · count가 var.break_glass_ssh_cidr를 참조 ·
#     for_each 없음 · 인스턴스 0(기본값 plan). 인스턴스가 있으면 22/tcp ← CIDR이라 미분류 FAIL(nsg-3 · nsg-4), 창이 열린 채 남은 상태의 기본값
#     plan은 그 규칙의 delete로 plan-2 FAIL이다. 모양은 [tf-text] nsg-bg-1 · nsg-bg-2, 예외 논리는 합성 plan 자기 시험 nsg-bg-3..6(자격 불필요),
#     변수 validation은 nsg-bg-7(그 변수 블록만 담은 임시 디렉터리 — 프로바이더 · 백엔드 · 자격 없음)이 고정한다.
#   - platform 규칙의 source는 값과 출처를 둘 다 검사한다: planned 값이 알려져 있으면 0.0.0.0/0은 무조건 거부하고 Cloudflare
#     공표 CIDR 집합($cloudflareCidrs)에 있어야 한다; 표현식은 리터럴 CF CIDR / each.value·each.key(for_each가
#     data.cloudflare_ip_ranges 참조) / data.cloudflare_ip_ranges 직접 참조만 허용한다(var·local 출처는 값이 맞아도 거부).
#     Cloudflare 목록이 바뀌면 $cloudflareCidrs를 갱신해야 한다(그 전까지 새 CIDR 규칙은 FAIL — 의도된 fail closed).
#   - 보안 리스트(oci_core_security_list·oci_core_default_security_list)는 전부 ingress 0이다(egress-only; OCI는 SL ∪ NSG로
#     평가하므로 SL에 ingress가 남으면 NSG 경계가 무의미하다). 리소스 0개면 FAIL.
#   - 인스턴스 planned create_vnic_details[0].nsg_ids가 알려져 있으면(apply 후) 원소 수 = NSG 참조 라벨 수여야 한다
#     (리터럴 OCID 등 참조 없는 NSG가 섞이면 FAIL).
#   - 이름 예외(사용자 결정 2026-09-03, docs/runbooks/bootstrap.md §0 — 구속력): 설계 문서의 jt-* 표기는 실명 joshuatech-* 로 읽는다.
#     버킷은 정확히 joshuatech-tfstate·joshuatech-backup·joshuatech-backup-platform(3개 전부, 그 외 없음; provider 속성은
#     access_type = NoPublicAccess — public_access_type이 아니다), 그룹 joshuatech-tfstate·joshuatech-s3-backup·joshuatech-verify,
#     동적 그룹 joshuatech-node-a, KMS 볼트 joshuatech-vault·키 joshuatech-key.
#   - IAM(T010): OCI 정책은 사용자(svc-*)가 아니라 그룹·동적 그룹·서비스 주체에 권한을 준다(사용자→그룹 가입은 tofu 밖 콘솔 단계).
#     문장은 `allow <kind> <name> to <verb> <resource> in <scope> [where …]`로 파싱하고 주체별로 분류한다. 버킷 접근 행렬은 소진적이다:
#       joshuatech-tfstate         ← group joshuatech-tfstate 만
#       joshuatech-backup          ← group joshuatech-s3-backup · group joshuatech-verify · service objectstorage[-region]
#       joshuatech-backup-platform ← dynamic-group joshuatech-node-a · group joshuatech-verify · service objectstorage[-region]
#     그 외 주체·버킷·any-user, 그리고 target.* '=' 조건 없는 manage/use 문장은 iam-6 위반이다. where 절은 리프(`key = 'v'`|`key != 'v'`)·
#     `all {…}`·`any {…}`(all 안의 any 한 단계까지)만 받고, any 안에 target.bucket.name '=' 이외의 리프(any {bucket, permission}은 OR라
#     권한이 넓어진다)·bucket '!='·더 깊은 중첩·파싱 불가는 전부 FAIL이다. 모순 all{}: all 바로 아래 '=' 리프가 고정한 키가 같은 all 안에
#     다시 나오면(`perm = 'A', perm = 'B'` / `perm = 'A', perm != 'A'` / all {perm = 'A', any {perm = …}}) 어떤 요청도 만족 못 하는 빈 문장이
#     검사 문장 행세를 하는 것이므로 unsound = 소비 단언(iam-3/iam-5/iam-6) FAIL. 동적 그룹은 `use keys … where target.key.id`(이 스택의
#     KMS 키; T010 문면) + joshuatech-backup-platform `manage objects` where all {bucket, request.permission = OBJECT_CREATE|OBJECT_INSPECT}만이다.
#     plan 시점 unknown 문장(키 OCID가 (known after apply)면 provider가 statements 전체를 unknown으로 낸다)은 같은 정책 블록의 .tf 원문
#     `statements = [ … ]` 문자열 리터럴(같은 인덱스; 순수 리터럴 목록일 때만 — concat/for 식·비문자열 원소가 섞이면 해석 불가 = FAIL)로
#     대체해 검사한다. `${…}` 치환 규칙(이 둘뿐, 그 밖은 전부 해석 불가):
#       (1) `<resource_type>.<label>.<attr>` → 그 리소스의 planned 스칼라 값(local/var/data/each/count/path/terraform/module/self 접두 제외);
#       (2) `local.<name>` | `local.<name>.<key>` | `local.<name>["<key>"]` → 같은 디렉터리 .tf 원문 `locals { … }`의 평문 문자열 리터럴
#           (${…}/%{…}·백슬래시 없는 큰따옴표 문자열 하나가 값의 전부인 것; 맵이면 평문 리터럴만의 한 단계 맵의 그 키 — 예
#           local.bucket_names.backup_platform). 식·참조·함수·목록·중첩 맵·미선언·중복 선언·값 뒤 행 끝 주석·locals 블록 파싱 실패는
#           해석 불가이고, infra/oci 원문 어디든(주석 안이라도) heredoc 표식(`<<EOT`)이나 블록 주석(`/*`)이 하나라도 있으면 local.* 전부
#           해석 불가다(디렉터리 전체 금지 — 위 게이트 항목). plan 값을 역추적하는 휴리스틱(같은 참조를 쓰는 다른 리소스 속성)은 쓰지
#           않는다 — "${local.x}-platform" 같은 소비자가 plan-config 괴리를 가리던 결함의 수정.
#       `each.*`·`count.*`·`var.*`·`data.*`는 언제나 해석 불가. 해석 실패는 <expr> 마커(unknown 키 OCID는 <oci_kms_key.<label>.id> 마커로
#       이 스택의 키 라벨과 대조; 그 밖의 마커는 검사에서 걸린다 — fail closed). apply 뒤 재실행하면 planned 문장이 알려져 tf-text 대체 없이
#       검사된다(두 상태 모두 통과해야 한다).
#   - 사용자→그룹 가입(oci_identity_user_group_membership)은 콘솔 단계라 이 스택에 리소스가 0이어야 하고(iam-7), 같은 단언이 평면 루트 모듈
#     (planned child_modules·configuration module_calls 부재)을 강제한다.
#   - 예산(T010): oci_budget_budget 정확히 1(amount 35, reset_period MONTHLY) + oci_budget_alert_rule 정확히 4 — budget_id가 그 예산 리소스를
#     직접 참조하고 (type, threshold) 다중집합이 정확히 {ACTUAL 10, ACTUAL 50, ACTUAL 100, FORECAST 100}, threshold_type 전부 PERCENTAGE
#     (ordinal 비교; 값·키가 plan에 없으면 FAIL) — budget-1.
#   - OBJECT_VERSION_DELETE(VD-6): Object Storage 서비스 주체 문장이 두 백업 버킷 각각에 `request.permission = 'OBJECT_VERSION_DELETE'`
#     (= 형, != 아님; 버킷은 그 문장의 bucket 리프 또는 all 안의 any {bucket…})을 담아야 한다 — T010은 정책을 `!=` 반쪽과 `=` 반쪽으로
#     나누므로 `=` 반쪽(VD-6 관찰 단계에서 떼는 쪽)을 빼면 FAIL. 단언은 선언 존재까지만이다 — 규칙이 실제로 이전 버전을 삭제하는지는
#     VD-6(T010 apply 후 첫 만료 관찰)에서 확인한다.
#   - lifecycle: 두 백업 버킷에 enabled previous-object-versions DELETE 60 DAYS 규칙이 있어야 하고, 현재 버전(target = objects) 규칙은
#     전부 inclusion prefix ≥ 1을 가져야 한다(접두사 없는 objects DELETE = 버킷 전체 만료). joshuatech-tfstate에는 규칙이 없다.
#   - KMS: 키는 protection_mode SOFTWARE + key_shape AES/32 + is_auto_rotation_enabled = false 명시 + display_name joshuatech-key(정확히 1);
#     볼트는 정확히 1, vault_type DEFAULT, display_name joshuatech-vault; 키·볼트 블록 모두 prevent_destroy [tf-text].
#   - Cloudflare Access(T008/T011): cloudflare_zero_trust_access_application 블록이 1개 이상 있어야 하고,
#     application·policy 두 타입의 모든 블록이 각각 session_duration을 명시해야 한다(양측 무조건 검사).
#   - cloudflared 터널(T011/T039): 터널 리소스·config 블록 각각 정확히 1개, 둘 다 remote-managed(config_src·source = "cloudflare")이고
#     ingress는 선언 순서대로 정확히 4개다 — ssh-a → 노드 A ssh:22, ssh-b → 노드 B ssh:22, k8s → tcp://kubernetes.default.svc.cluster.local:443,
#     hostname 없는 http_status:404이 마지막. k8s origin이 :6443이면 FAIL이다(Service `kubernetes`는 port 443 → targetPort 6443이고
#     cloudflared tcp origin은 주어진 포트로 그대로 dial하므로 6443은 연결 실패 — T039 리뷰 J2).
#   - Cloudflare 신원·자격 변수(2026-09-07 사고): infra/cloudflare 의 variable 블록 operator_email·github_oauth_client_id·
#     github_oauth_client_secret 은 각각 정확히 1개 있고 `default` 를 선언하지 않는다(값은 TF_VAR_* 로만). operator_email 에 기본값이
#     있던 동안 TF_VAR_operator_email 없는 셸의 apply 가 admin-github·admin-github-ssh 의 include 이메일을 T011 값(GitHub 기본 이메일)
#     에서 기본값으로 조용히 바꿨다(운영자 잠금 위험) — validate 는 이를 잡지 못하므로 원문으로 고정한다(cf-vars-1, 블록 부재도 FAIL).
#
# 단언 수: 70 (tool 1, enc 1, env 1, dir 3, validate 6, plan 2, nsg 4, nsg-bg 7, sl 1, inst 3, bucket 4, iam 7, dg 2, kms 3, lc 2, budget 1, access 1, cf-vars 1, tunnel 2, vt 18 — T076에서 vt-14b, T114 보정 2026-12-14에서 nsg-bg-1..7 · fix-r1에서 env-1 추가)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$ociDir = Join-Path $repo 'infra/oci'
$cfDir = Join-Path $repo 'infra/cloudflare'
$vaultDir = Join-Path $repo 'infra/vault'
$script:pass = 0
$script:fail = 0
$script:planJson = $null
$script:planReason = 'plan not attempted'

function Assert([string]$name, [bool]$cond, [string]$detail) {
    if ($cond) { $script:pass++; Write-Host "PASS $name" }
    else { $script:fail++; Write-Host "FAIL $name -- $detail" }
}

# 단언 그룹 격리 — 한 그룹의 예외가 나머지를 막지 않는다.
function Test-Group([string]$name, [scriptblock]$body) {
    try { . $body }
    catch { $script:fail++; Write-Host "FAIL $name -- unhandled $($_.Exception.GetType().Name): $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }
}

function Clip([string]$s, [int]$max = 400) {
    if ($null -eq $s) { return '' }
    $s = ($s -replace "`r`n", ' ') -replace "`n", ' '
    if ($s.Length -gt $max) { return $s.Substring(0, $max) + '...' } else { return $s }
}

# [plan] 단언: plan JSON이 없으면 사유와 함께 FAIL(fail closed). $body는 @($cond, $detail) 2요소 배열을 돌려준다.
function PlanAssert([string]$name, [scriptblock]$body) {
    if ($null -eq $script:planJson) {
        $script:fail++; Write-Host "FAIL $name -- plan JSON unavailable ($script:planReason)"; return
    }
    $ok = $false; $detail = ''
    try { $r = & $body; $ok = [bool]$r[0]; $detail = [string]$r[1] }
    catch { $ok = $false; $detail = "unhandled $($_.Exception.GetType().Name): $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }
    if ($ok) { $script:pass++; Write-Host "PASS $name" }
    else { $script:fail++; Write-Host "FAIL $name -- $(Clip $detail)" }
}

# 네이티브 실행 — stdout을 콘솔 코드 페이지와 무관하게 UTF-8로 디코드한다. PowerShell은 네이티브 stdout을
# [Console]::OutputEncoding으로 디코드하므로 호출 동안만 UTF-8(BOM 없음)로 바꾸고 finally에서 복원한다
# (CP949 콘솔에서 tofu의 UTF-8 출력 "Ampere® Altra™"가 깨져 JSON 파싱이 실패하던 결함의 수정; enc-1이 회귀 가드).
# stderr는 임시 파일로 받아 UTF-8로 읽어 문자열로 돌려준다.
function Invoke-NativeUtf8([string]$exe, [string[]]$nativeArgs) {
    $errFile = Join-Path ([IO.Path]::GetTempPath()) ('native-stderr-' + [guid]::NewGuid().ToString('N') + '.txt')
    $out = @(); $code = -1; $err = ''
    $prevEncoding = [Console]::OutputEncoding
    try {
        try {
            [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
            $out = & $exe @nativeArgs 2> $errFile
            $code = $LASTEXITCODE
        } finally { [Console]::OutputEncoding = $prevEncoding }
        $err = if (Test-Path -LiteralPath $errFile) { [IO.File]::ReadAllText($errFile, [Text.Encoding]::UTF8) } else { '' }
    } finally { Remove-Item -LiteralPath $errFile -Force -ErrorAction SilentlyContinue }
    return @{ out = (@($out | ForEach-Object { "$_" }) -join "`n"); err = $err.Trim(); code = $code }
}

# tofu 실행(-chdir 방식) — Invoke-NativeUtf8 경유.
function Invoke-Tofu([string]$dir, [string[]]$tofuArgs) {
    return Invoke-NativeUtf8 'tofu' (@("-chdir=$dir") + @($tofuArgs))
}

# 프로세스 env에서 이름들을 지운다(자식 프로세스에 「없음」으로 보이게) — 지운 이름 → 원래 값 표를 돌려준다(값은 어디에도 출력하지 않는다).
# Restore-ProcessEnv가 그 표로 되돌린다. env-1이 자식 프로세스에서 「없음(빈 값 아님)」과 복원을 확인한다.
# Remove-Item Env:로 지운다 — [Environment]::SetEnvironmentVariable(n, $null)은 PowerShell이 $null을 ""로 넘겨 변수가 빈 문자열로 남고 자식이
# 그 빈 값을 상속한다(2026-12-14 실측: env-1 빨강 'VAULT_ADDR=empty,VAULT_TOKEN=empty' · nsg-bg-7 null 사례 'var.break_glass_ssh_cidr is ""').
function Clear-ProcessEnv([string[]]$names) {
    $saved = [ordered]@{}
    foreach ($n in $names) {
        $cur = [Environment]::GetEnvironmentVariable($n, 'Process')
        if ($null -ne $cur) { $saved[$n] = $cur; Remove-Item -LiteralPath "Env:$n" -ErrorAction SilentlyContinue }
    }
    return $saved
}
function Restore-ProcessEnv($saved) {
    if ($null -eq $saved) { return }
    foreach ($k in @($saved.Keys)) { [Environment]::SetEnvironmentVariable($k, [string]$saved[$k], 'Process') }
}

# ---------- plan JSON 순회 헬퍼(전부 방어적 — 키가 없으면 빈 배열/$null) ----------
# 반환은 `, $rs`(comma 래퍼)라 호출 결과를 변수에 받으면 원소 수와 무관하게 평면 배열이다. 단, `@(Get-X ...)`처럼
# 호출을 직접 @()로 감싸면 중첩 배열(Count 1, 원소 = 배열)이 되니 금지 — 변수에 받은 뒤 @($var)로 쓴다.
# `(Get-X ...) | Where-Object`·`foreach ($x in (Get-X ...))`는 괄호가 배열 객체를 평가하므로 안전하다.
function Get-Planned([string]$type) {
    $rs = @()
    $j = $script:planJson
    if ($j -and $j.planned_values -and $j.planned_values.root_module -and $j.planned_values.root_module.resources) {
        $rs = @($j.planned_values.root_module.resources | Where-Object { "$($_.type)" -eq $type })
    }
    return , $rs
}
function Get-Config([string]$type) {
    $rs = @()
    $j = $script:planJson
    if ($j -and $j.configuration -and $j.configuration.root_module -and $j.configuration.root_module.resources) {
        $rs = @($j.configuration.root_module.resources | Where-Object { "$($_.type)" -eq $type })
    }
    return , $rs
}
# configuration 표현식의 references 배열(없으면 빈 배열)
function Get-Refs($expr) {
    if ($null -eq $expr -or $null -eq $expr.references) { return , @() }
    return , @($expr.references | ForEach-Object { "$_" })
}
# 한 configuration 리소스 주소에 대응하는 planned 인스턴스들(count/for_each면 address[key] 꼴)
function Get-PlannedFor([string]$address) {
    $rs = @()
    $j = $script:planJson
    if ($j -and $j.planned_values -and $j.planned_values.root_module -and $j.planned_values.root_module.resources) {
        $rs = @($j.planned_values.root_module.resources | Where-Object {
                "$($_.address)" -eq $address -or "$($_.address)".StartsWith($address + '[', [StringComparison]::Ordinal)
            })
    }
    return , $rs
}

# ---------- [tf-text] 최소 파서: resource "<type>" "<name>" { ... } 블록을 중괄호 균형으로 추출 ----------
# 선언 존재 단언 전용(문자열 내부 중괄호는 따옴표 상태로 무시, 행 주석 제거). heredoc은 지원하지 않는다.
# 전체 행 주석(`#`/`//`)을 지운 .tf 원문 — resource·locals 블록 추출이 공유한다.
function Get-TfText([string]$path) {
    $raw = [IO.File]::ReadAllText($path)
    return ((($raw -split "`n") | ForEach-Object { $_ -replace '^\s*(#|//).*$', '' }) -join "`n")
}
# 여는 중괄호 바로 다음 인덱스 $i부터 균형이 맞는 닫는 중괄호를 찾아 그 다음 인덱스를 돌려준다(문자열 안 중괄호는 무시).
function Find-TfBlockEnd([string]$text, [int]$i) {
    $depth = 1; $inStr = $false; $j = $i
    while ($j -lt $text.Length -and $depth -gt 0) {
        $ch = $text[$j]
        if ($inStr) {
            if ($ch -eq '"') {
                # 닫는 따옴표는 바로 앞 백슬래시 런이 짝수일 때만 유효하다("...\\" 같은 이스케이프 짝 처리)
                $bs = 0; $k = $j - 1
                while ($k -ge $i -and $text[$k] -eq '\') { $bs++; $k-- }
                if ($bs % 2 -eq 0) { $inStr = $false }
            }
        }
        elseif ($ch -eq '"') { $inStr = $true }
        elseif ($ch -eq '{') { $depth++ }
        elseif ($ch -eq '}') { $depth-- }
        $j++
    }
    return $j
}
function Get-TfResourceBlocks([string]$dir, [string]$type) {
    $blocks = @()
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) { return , $blocks }
    foreach ($f in @(Get-ChildItem -LiteralPath $dir -File -Filter '*.tf')) {
        $text = Get-TfText $f.FullName
        $rx = [regex]('resource\s+"' + [regex]::Escape($type) + '"\s+"([A-Za-z0-9_-]+)"\s*\{')
        foreach ($m in $rx.Matches($text)) {
            $i = $m.Index + $m.Length
            $j = Find-TfBlockEnd $text $i
            $blocks += @{ name = $m.Groups[1].Value; body = $text.Substring($i, [Math]::Max(0, $j - $i - 1)); file = $f.Name }
        }
    }
    return , $blocks
}
# variable "<name>" { ... } 블록 — 같은 파서(전체 행 주석 제거 + 중괄호 균형). 각 블록은 자기 여는 중괄호에서 독립 추출되므로
# 다른 변수의 heredoc description 이 파서를 흔들어도 그 블록에만 국한된다(검사 대상 블록은 본문에 heredoc 을 두지 않는 것이 안전하다).
function Get-TfVariableBlocks([string]$dir) {
    $blocks = @()
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) { return , $blocks }
    foreach ($f in @(Get-ChildItem -LiteralPath $dir -File -Filter '*.tf')) {
        $text = Get-TfText $f.FullName
        $rx = [regex]'(?m)^\s*variable\s+"([A-Za-z0-9_-]+)"\s*\{'
        foreach ($m in $rx.Matches($text)) {
            $i = $m.Index + $m.Length
            $j = Find-TfBlockEnd $text $i
            $blocks += @{ name = $m.Groups[1].Value; body = $text.Substring($i, [Math]::Max(0, $j - $i - 1)); file = $f.Name }
        }
    }
    return , $blocks
}

# ---------- [tf-text] locals { … } 리터럴 수집 — `${local.*}` 해석의 유일한 출처 ----------
# 반환: 이름 → [string](평문 문자열 리터럴) | [hashtable](평문 문자열 리터럴만의 한 단계 맵; 키 ordinal) | $null(선언됐지만 리터럴 아님).
# 평문 리터럴 = 큰따옴표 문자열 하나가 값의 전부이고 ${…}/%{…} 템플릿·백슬래시 이스케이프가 없는 것. 그 밖의 값(식·참조·함수·목록·
# 중첩 맵·숫자·불리언)은 $null이다. 같은 이름이 두 번 선언되면 $null(fail closed). 키 '*'는 오염 = 그 디렉터리의 local.*는 전부
# 해석 불가(마커; 값은 사유 문자열): (a) 어느 *.tf 원문이든(주석 안이라도) heredoc 여는 표식(`<<EOT`/`<<-EOT`) 또는 블록 주석 시작(`/*`)이
# 있을 때 — 이 파서는 둘을 모르므로 그 본문의 `}`·`"`가 블록을 조기 종료해 뒤 항목을 숨기거나 그 안의 가짜 `locals { … }`가 진짜로
# 수집될 수 있다(리뷰 H1–H5); (b) 어느 locals 블록이든 본문을 파싱할 수 없을 때. 값 뒤에 행 끝 주석이 붙으면 문자열이 값의 전부가
# 아니므로 그 항목(맵이면 그 맵 전체)은 $null이다 — 어느 쪽이든 fail closed.
function Get-TfLocals([string]$dir) {
    $acc = [hashtable]::new([StringComparer]::Ordinal)
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) { return $acc }
    $files = @(Get-ChildItem -LiteralPath $dir -File -Filter '*.tf')
    $poisonRx = [regex]'<<-?[A-Za-z_]|/\*'
    foreach ($f in $files) {
        $pm = $poisonRx.Match([IO.File]::ReadAllText($f.FullName))
        if ($pm.Success) { $acc['*'] = "$($f.Name) contains '$($pm.Value)' (heredoc opener or block comment) -- forbidden anywhere in this directory; every local.* is unresolvable"; return $acc }
    }
    $rx = [regex]'(?m)^\s*locals\s*\{'
    foreach ($f in $files) {
        $text = Get-TfText $f.FullName
        foreach ($m in $rx.Matches($text)) {
            $i = $m.Index + $m.Length
            $j = Find-TfBlockEnd $text $i
            $body = $text.Substring($i, [Math]::Max(0, $j - $i - 1))
            $entries = [hashtable]::new([StringComparer]::Ordinal)
            if (-not (Parse-TfAttrBody $body $entries $true)) { $acc['*'] = "$($f.Name): a locals block body did not parse (name = value form expected); every local.* is unresolvable"; continue }
            foreach ($k in @($entries.Keys)) { if ($acc.ContainsKey($k)) { $acc[$k] = $null } else { $acc[$k] = $entries[$k] } }
        }
    }
    return $acc
}
# 문자열 스팬을 건너뛰며 (·[·{ 균형이 0인 줄 끝(또는 EOF)까지 식 하나를 건너뛴 인덱스를 돌려준다(값 분류 불가 항목 건너뛰기용).
function Skip-TfExpr([string]$body, [int]$i, [hashtable]$byStart) {
    $n = $body.Length; $depth = 0
    while ($i -lt $n) {
        if ($byStart.ContainsKey($i)) { $i = [int]$byStart[$i].end; continue }
        $ch = $body[$i]
        if ($ch -eq '(' -or $ch -eq '[' -or $ch -eq '{') { $depth++ }
        elseif ($ch -eq ')' -or $ch -eq ']' -or $ch -eq '}') { $depth-- }
        elseif ($ch -eq "`n" -and $depth -le 0) { return $i }
        $i++
    }
    return $n
}
# `name = value` 나열 본문을 파싱해 $out(name → 값 분류)에 넣는다. $allowMap가 참이면 `{ k = "lit", … }`를 한 단계 맵으로 받는다.
# 파싱 불가(식별자·'=' 형태 이탈)는 $false — 호출자가 fail closed 처리한다.
function Parse-TfAttrBody([string]$body, [hashtable]$out, [bool]$allowMap) {
    $byStart = @{}
    foreach ($sp in (Get-HclStringSpans $body)) { $byStart[[int]$sp.start] = $sp }
    $n = $body.Length; $i = 0
    $identRx = [regex]'\G[A-Za-z_][A-Za-z0-9_-]*'
    while ($true) {
        while ($i -lt $n -and ($body[$i] -eq ' ' -or $body[$i] -eq "`t" -or $body[$i] -eq "`r" -or $body[$i] -eq "`n" -or $body[$i] -eq ',')) { $i++ }
        if ($i -ge $n) { return $true }
        $m = $identRx.Match($body, $i)
        if (-not $m.Success) { return $false }
        $name = $m.Value; $i = $m.Index + $m.Length
        while ($i -lt $n -and ($body[$i] -eq ' ' -or $body[$i] -eq "`t")) { $i++ }
        if ($i -ge $n -or $body[$i] -ne '=') { return $false }
        $i++
        while ($i -lt $n -and ($body[$i] -eq ' ' -or $body[$i] -eq "`t")) { $i++ }
        $value = $null
        if ($byStart.ContainsKey($i)) {
            $sp = $byStart[$i]; $raw = "$($sp.value)"; $k = [int]$sp.end
            while ($k -lt $n -and ($body[$k] -eq ' ' -or $body[$k] -eq "`t" -or $body[$k] -eq "`r")) { $k++ }
            $alone = ($k -ge $n -or $body[$k] -eq "`n" -or $body[$k] -eq ',')
            if ($alone -and -not ($raw.Contains('${') -or $raw.Contains('%{') -or $raw.Contains('\'))) { $value = $raw; $i = $k }
            else { $i = Skip-TfExpr $body $i $byStart }
        }
        elseif ($i -lt $n -and $body[$i] -eq '{' -and $allowMap) {
            $close = Find-TfBlockEnd $body ($i + 1)
            $inner = $body.Substring($i + 1, [Math]::Max(0, $close - $i - 2))
            $map = [hashtable]::new([StringComparer]::Ordinal)
            if ((Parse-TfAttrBody $inner $map $false) -and $map.Count -gt 0 -and @($map.Values | Where-Object { -not ($_ -is [string]) }).Count -eq 0) { $value = $map }
            $i = $close
        }
        else { $i = Skip-TfExpr $body $i $byStart }
        if ($out.ContainsKey($name)) { $out[$name] = $null } else { $out[$name] = $value }
    }
}

# Cloudflare 공표 IPv4 CIDR(리터럴 source 대조용 — data.cloudflare_ip_ranges 참조가 우선이며 항상 허용된다)
# 출처: https://www.cloudflare.com/ips-v4 (2026-09-02 기준 — 목록이 바뀌면 이 배열을 갱신한다)
$cloudflareCidrs = @(
    '173.245.48.0/20', '103.21.244.0/22', '103.22.200.0/22', '103.31.4.0/22', '141.101.64.0/18',
    '108.162.192.0/18', '190.93.240.0/20', '188.114.96.0/20', '197.234.240.0/22', '198.41.128.0/17',
    '162.158.0.0/15', '104.16.0.0/13', '104.24.0.0/14', '172.64.0.0/13', '131.0.72.0/22'
)

$planFile = Join-Path ([IO.Path]::GetTempPath()) ('tofu-plan-' + [guid]::NewGuid().ToString('N') + '.tfplan')
$script:validateCopies = @()   # validate용 임시 사본 디렉터리(finally에서 삭제)
try {
    # ---------- 0. 도구·디렉터리 게이트 ----------
    $tofuOk = $null -ne (Get-Command tofu -ErrorAction SilentlyContinue)
    Assert 'tool-1: tofu on PATH' $tofuOk 'tofu not found on PATH -- install OpenTofu (fail closed; this suite never SKIPs)'

    # ---------- 0b. stdout 디코드 회귀 가드(자격 증명·tofu 불필요) ----------
    # 자식 pwsh가 UTF-8 픽스처의 바이트를 인코딩 변환 없이 stdout에 그대로 쓴다(tofu가 UTF-8 JSON을 내보내는 상황의 재현).
    # 그 출력이 [plan] JSON과 같은 디코드 경로(Invoke-NativeUtf8)를 거쳐 파싱되고 "Ampere® Altra™"가 원문 그대로여야 한다.
    # 픽스처에 비ASCII 바이트가 없거나 BOM이 있으면 가드가 공허해지므로 FAIL(fail closed).
    # 호출 전후로 콘솔 OutputEncoding을 Latin1(비UTF-8)로 강제·복원한다 — UTF-8(65001) 콘솔에서는 스왑이 빠져도 통과하는
    # 공허함을 막는다. 호출 뒤 인코딩이 강제값 그대로인지도 검사한다(Invoke-NativeUtf8의 finally 복원 검증).
    Test-Group 'enc-1' {
        $encName = 'enc-1: native stdout decodes as UTF-8 regardless of console code page (fixture JSON round-trip via Invoke-NativeUtf8)'
        $fixture = Join-Path $PSScriptRoot 'fixtures/show-json-utf8.json'
        $expected = "3.0 GHz Ampere`u{00AE} Altra`u{2122} processor"
        if (-not (Test-Path -LiteralPath $fixture -PathType Leaf)) { Assert $encName $false "fixture missing: $fixture"; return }
        $bytes = [IO.File]::ReadAllBytes($fixture)
        $nonAscii = 0; foreach ($b in $bytes) { if ($b -ge 0x80) { $nonAscii++ } }
        if ($nonAscii -eq 0) { Assert $encName $false "fixture $fixture has no non-ASCII bytes -- the guard would be vacuous (fail closed)"; return }
        if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) { Assert $encName $false "fixture $fixture must be UTF-8 without BOM"; return }
        $fixtureLit = "'" + $fixture.Replace("'", "''") + "'"
        $child = "`$s = [Console]::OpenStandardOutput(); `$b = [IO.File]::ReadAllBytes($fixtureLit); `$s.Write(`$b, 0, `$b.Length); `$s.Flush()"
        $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($child))
        $forced = [Text.Encoding]::Latin1
        $before = [Console]::OutputEncoding
        $r = $null; $afterCall = $null
        try {
            [Console]::OutputEncoding = $forced
            $r = Invoke-NativeUtf8 'pwsh' @('-NoProfile', '-NonInteractive', '-EncodedCommand', $encoded)
            $afterCall = [Console]::OutputEncoding
        } finally { [Console]::OutputEncoding = $before }
        $got = $null; $parseErr = ''
        try { $fj = $r.out | ConvertFrom-Json; $got = "$($fj.planned_values.root_module.resources[0].values.shape_config[0].processor_description)" } catch { $parseErr = $_.Exception.Message }
        $restoreOk = ($null -ne $afterCall -and $afterCall.CodePage -eq $forced.CodePage)
        $ok = ($r.code -eq 0 -and $parseErr -eq '' -and [string]::Equals($got, $expected, [StringComparison]::Ordinal) -and $restoreOk)
        $afterTxt = if ($null -eq $afterCall) { 'n/a' } else { "$($afterCall.CodePage)" }
        Assert $encName $ok (Clip "console before=$($before.CodePage) forced=$($forced.CodePage) after-call=$afterTxt (restore ok=$restoreOk); exit=$($r.code) non-ascii bytes=$nonAscii parse=[$parseErr] got=[$got] expected=[$expected] err=$($r.err)")
    }

    # ---------- 0c. 프로세스 env 지우기 · 복원 가드(자격 증명 · tofu 불필요) ----------
    # validate-vault(VAULT_ADDR · VAULT_TOKEN)와 nsg-bg-7(TF_VAR_break_glass_ssh_cidr)이 쓰는 Clear-ProcessEnv가 자식 프로세스에 그 이름을
    # 「없음」으로 보이게 하는지(빈 문자열로 남기지 않는지), Restore-ProcessEnv가 부모 값을 되돌리는지 합성 값으로 본다. 셸에 실제 값이
    # 있으면 메모리에만 잡아 두었다가 끝에 되돌린다 — 자식은 absent/empty/set만 말하고 값은 어디에도 출력하지 않는다.
    Test-Group 'env-1' {
        $envName = 'env-1: Clear-ProcessEnv removes VAULT_ADDR and VAULT_TOKEN from the process env so a child process sees them absent (not empty), and Restore-ProcessEnv puts the parent values back (synthetic values, never printed)'
        $names = @('VAULT_ADDR', 'VAULT_TOKEN')
        $synthetic = @{ VAULT_ADDR = 'http://synthetic-addr.invalid:8200'; VAULT_TOKEN = 'synthetic-not-a-token' }
        $outer = Clear-ProcessEnv $names
        $r = $null; $inner = $null; $after = @{}
        try {
            foreach ($n in $names) { [Environment]::SetEnvironmentVariable($n, $synthetic[$n], 'Process') }
            $inner = Clear-ProcessEnv $names
            try {
                $child = "foreach (`$n in 'VAULT_ADDR', 'VAULT_TOKEN') { `$v = [Environment]::GetEnvironmentVariable(`$n); if (`$null -eq `$v) { `"`$n=absent`" } elseif (`$v -eq '') { `"`$n=empty`" } else { `"`$n=set`" } }"
                $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($child))
                $r = Invoke-NativeUtf8 'pwsh' @('-NoProfile', '-NonInteractive', '-EncodedCommand', $enc)
            } finally { Restore-ProcessEnv $inner }
            foreach ($n in $names) { $after[$n] = [string]::Equals([Environment]::GetEnvironmentVariable($n, 'Process'), $synthetic[$n], [StringComparison]::Ordinal) }
        } finally {
            foreach ($n in $names) { Remove-Item -LiteralPath "Env:$n" -ErrorAction SilentlyContinue }
            Restore-ProcessEnv $outer
        }
        $seen = (@("$($r.out)" -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ }) -join ',')
        $nCleared = if ($null -eq $inner) { 0 } else { $inner.Count }
        $ok = ($null -ne $r -and $r.code -eq 0 -and [string]::Equals($seen, 'VAULT_ADDR=absent,VAULT_TOKEN=absent', [StringComparison]::Ordinal) -and $nCleared -eq 2 -and $after['VAULT_ADDR'] -and $after['VAULT_TOKEN'])
        Assert $envName $ok "child saw [$seen] (want VAULT_ADDR=absent,VAULT_TOKEN=absent); cleared=$nCleared (want 2); restored equal: VAULT_ADDR=$($after['VAULT_ADDR']) VAULT_TOKEN=$($after['VAULT_TOKEN']); exit=$($r.code)"
    }

    $ociTf = if (Test-Path -LiteralPath $ociDir -PathType Container) { @(Get-ChildItem -LiteralPath $ociDir -File -Filter '*.tf').Count } else { 0 }
    $cfTf = if (Test-Path -LiteralPath $cfDir -PathType Container) { @(Get-ChildItem -LiteralPath $cfDir -File -Filter '*.tf').Count } else { 0 }
    Assert 'dir-1: infra/oci contains *.tf' ($ociTf -gt 0) "missing or empty: $ociDir (written in T007+)"
    Assert 'dir-2: infra/cloudflare contains *.tf' ($cfTf -gt 0) "missing or empty: $cfDir (written in T008+)"
    $vaultTf = if (Test-Path -LiteralPath $vaultDir -PathType Container) { @(Get-ChildItem -LiteralPath $vaultDir -File -Filter '*.tf').Count } else { 0 }
    Assert 'dir-3: infra/vault contains *.tf' ($vaultTf -gt 0) "missing or empty: $vaultDir (written in T044)"

    # ---------- 1. validate (자격 증명 불필요 — 임시 사본에서 init -backend=false + validate) ----------
    # 실제 디렉터리는 S3 백엔드가 초기화된 뒤(.terraform/terraform.tfstate)라 `init -backend=false`조차 백엔드 프로파일(~/.aws)을 읽고
    # 없으면 실패한다("failed to get shared config profile"). 그래서 *.tf(backend.tf 제외)·.terraform.lock.hcl(provider 고정)·
    # .terraform/providers(있으면 — 네트워크 재다운로드 회피; 없으면 init이 받는다)만 임시 사본에 복사해 거기서 돌린다. 백엔드 상태·
    # tfvars·tfplan·상태 파일은 복사하지 않는다. 사본은 스크립트 끝 finally에서 지운다.
    function New-TfValidateCopy([string]$srcDir) {
        $dst = Join-Path ([IO.Path]::GetTempPath()) ('tofu-validate-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $dst | Out-Null
        $script:validateCopies += $dst   # 생성 즉시 등록 — 아래 복사가 예외로 끊겨도 finally가 지운다
        foreach ($f in @(Get-ChildItem -LiteralPath $srcDir -File -Filter '*.tf')) {
            if ([string]::Equals($f.Name, 'backend.tf', [StringComparison]::OrdinalIgnoreCase)) { continue }
            Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $dst $f.Name)
        }
        $lock = Join-Path $srcDir '.terraform.lock.hcl'
        if (Test-Path -LiteralPath $lock -PathType Leaf) { Copy-Item -LiteralPath $lock -Destination (Join-Path $dst '.terraform.lock.hcl') }
        $prov = Join-Path $srcDir '.terraform/providers'
        if (Test-Path -LiteralPath $prov -PathType Container) {
            New-Item -ItemType Directory -Path (Join-Path $dst '.terraform') | Out-Null
            Copy-Item -LiteralPath $prov -Destination (Join-Path $dst '.terraform/providers') -Recurse
        }
        return $dst
    }
    foreach ($t in @(@{ n = 'oci'; path = $ociDir; ok = ($ociTf -gt 0) }, @{ n = 'cloudflare'; path = $cfDir; ok = ($cfTf -gt 0) })) {
        $initName = "validate-$($t.n)-1: tofu init -backend=false succeeds in a credential-free temp copy (no backend.tf, no backend state)"
        $valName = "validate-$($t.n)-2: tofu validate -json reports valid (same temp copy)"
        if (-not $tofuOk -or -not $t.ok) {
            Assert $initName $false 'precondition failed (needs tofu on PATH + *.tf present)'
            Assert $valName $false 'precondition failed (needs tofu on PATH + *.tf present)'
            continue
        }
        Test-Group $initName {
            $copy = New-TfValidateCopy $t.path
            $r = Invoke-Tofu $copy @('init', '-backend=false', '-input=false', '-no-color')
            Assert $initName ($r.code -eq 0) (Clip "copy=$copy exit=$($r.code) err=$($r.err)")
            $v = Invoke-Tofu $copy @('validate', '-json', '-no-color')
            $valid = $false
            try { $vj = $v.out | ConvertFrom-Json; $valid = ($v.code -eq 0 -and $vj.valid -eq $true) } catch { $valid = $false }
            Assert $valName $valid (Clip "copy=$copy exit=$($v.code) out=$($v.out) err=$($v.err)")
        }
    }

    # ---------- 1b. validate infra/vault (T044) — 같은 New-TfValidateCopy 사본에서, VAULT_ADDR·VAULT_TOKEN 없이 ----------
    # provider "vault"의 address는 문서상 Required지만 5.11.0 스키마는 address·token 모두 Optional이고 validate는 Configure를 건너뛰므로 무자격으로 통과해야 한다.
    # 셸에 VAULT_ADDR·VAULT_TOKEN이 있으면 사본 실행 동안만 프로세스 env에서 지우고 finally에서 복원한다(값은 어디에도 출력하지 않는다).
    # plan 단언은 없다 — .claude/rules/infra.md의 하네스 예외(infra/oci 읽기 전용 plan)를 넓히지 않는다.
    $vaultInitName = 'validate-vault-1: tofu init -backend=false succeeds in a credential-free temp copy of infra/vault (no backend.tf, no backend state)'
    $vaultValName = 'validate-vault-2: tofu validate -json reports valid for infra/vault (same temp copy; VAULT_ADDR/VAULT_TOKEN absent from the process env)'
    if (-not $tofuOk -or $vaultTf -eq 0) {
        Assert $vaultInitName $false 'precondition failed (needs tofu on PATH + infra/vault/*.tf present)'
        Assert $vaultValName $false 'precondition failed (needs tofu on PATH + infra/vault/*.tf present)'
    } else {
        Test-Group $vaultInitName {
            # Clear-ProcessEnv(env-1이 자식 프로세스에서 「없음」을 확인한다) — 이름만 남기고 값은 절대 출력하지 않는다
            $savedVaultEnv = Clear-ProcessEnv @('VAULT_ADDR', 'VAULT_TOKEN')
            $cleared = @($savedVaultEnv.Keys) -join ','
            try {
                $copy = New-TfValidateCopy $vaultDir
                $r = Invoke-Tofu $copy @('init', '-backend=false', '-input=false', '-no-color')
                Assert $vaultInitName ($r.code -eq 0) (Clip "copy=$copy exit=$($r.code) cleared-env=[$cleared] err=$($r.err)")
                $v = Invoke-Tofu $copy @('validate', '-json', '-no-color')
                $valid = $false
                try { $vj = $v.out | ConvertFrom-Json; $valid = ($v.code -eq 0 -and $vj.valid -eq $true) } catch { $valid = $false }
                Assert $vaultValName $valid (Clip "copy=$copy exit=$($v.code) cleared-env=[$cleared] out=$($v.out) err=$($v.err)")
            } finally { Restore-ProcessEnv $savedVaultEnv }
        }
    }

    # ---------- 2. plan [plan 게이트: 여기 실패하면 아래 [plan] 단언은 전부 fail-closed FAIL] ----------
    if (-not $tofuOk -or $ociTf -eq 0) {
        $script:planReason = 'preconditions unmet: tofu on PATH + infra/oci/*.tf required'
        Assert 'plan-1: tofu plan -detailed-exitcode succeeds (needs OCI credentials/TF_VAR_*)' $false $script:planReason
    } else {
        Test-Group 'plan-1' {
            $r = Invoke-Tofu $ociDir @('plan', '-detailed-exitcode', '-input=false', '-lock=false', '-no-color', "-out=$planFile")
            if ($r.code -eq 0 -or $r.code -eq 2) {
                Assert 'plan-1: tofu plan -detailed-exitcode succeeds (needs OCI credentials/TF_VAR_*)' $true ''
                $s = Invoke-Tofu $ociDir @('show', '-json', $planFile)
                if ($s.code -eq 0) {
                    try { $script:planJson = $s.out | ConvertFrom-Json } catch { $script:planReason = "tofu show -json output did not parse: $($_.Exception.Message)" }
                } else { $script:planReason = (Clip "tofu show -json failed: exit=$($s.code) err=$($s.err)") }
            } else {
                Assert 'plan-1: tofu plan -detailed-exitcode succeeds (needs OCI credentials/TF_VAR_*)' $false (Clip "exit=$($r.code) err=$($r.err) -- run with valid OCI credentials and TF_VAR_*; all [plan] assertions below fail closed")
                $script:planReason = "tofu plan failed (exit=$($r.code))"
            }
        }
    }

    # plan-2 [plan]: destroy/replace 0 — resource_changes에 delete 액션이 하나도 없어야 한다
    PlanAssert 'plan-2: no destroy/replace actions in resource_changes' {
        # 키 자체가 없으면 공허한 통과가 아니라 FAIL이다(fail closed)
        if (-not (@($script:planJson.PSObject.Properties.Name) -contains 'resource_changes')) {
            return , @($false, "plan JSON has no 'resource_changes' key (fail closed -- unexpected show -json shape)")
        }
        $rc = @(); if ($script:planJson.resource_changes) { $rc = @($script:planJson.resource_changes) }
        $bad = @($rc | Where-Object { $_.change -and $_.change.actions -and (@($_.change.actions) -contains 'delete') } |
                ForEach-Object { "$($_.address) [$(@($_.change.actions) -join ',')]" })
        , @(($bad.Count -eq 0), ($bad -join '; '))
    }

    # ---------- 3. NSG [plan] — T009 문면: nsg-node-a-platform(443/tcp ← Cloudflare IPv4, for_each) + nsg-cluster(자기참조 all, 두 노드 공유) ----------
    # plan 시점엔 NSG id가 unknown이라 planned 값의 nsg_ids·(자기참조) source가 비어 있다 — NSG 소속·자기참조·VNIC 배선은
    # configuration의 참조(references)로 판정하고, direction·protocol·port·source_type·CIDR source는 planned 값으로 판정한다.
    # NSG 집합(현재 $script:planJson 기준) — 실제 plan과 3a 자기 시험(합성 plan)이 같은 함수를 쓴다.
    function Get-NsgSets {
        $all = @(); $pl = @(); $cl = @()
        if ($script:planJson) {
            $all = Get-Config 'oci_core_network_security_group'; $all = @($all)
            $pl = @($all | Where-Object { "$($_.name)" -match '(?i)node[-_]?a' })
            $cl = @($all | Where-Object { "$($_.name)" -match '(?i)cluster' -and "$($_.name)" -notmatch '(?i)node[-_]?[ab]' })
        }
        $ok = ($all.Count -eq 2 -and $pl.Count -eq 1 -and $cl.Count -eq 1)
        $detail = "NSG resources=$($all.Count) [$(@($all | ForEach-Object { "$($_.name)" }) -join ', ')] (want exactly 2: platform label ~ node[-_]a, cluster label ~ cluster); platform=$($pl.Count), cluster=$($cl.Count)"
        return @{ all = $all; platform = $pl; cluster = $cl; ok = $ok; detail = $detail }
    }
    $nsgSets = Get-NsgSets
    $nsgAll = @($nsgSets.all); $nsgPlatform = @($nsgSets.platform); $nsgCluster = @($nsgSets.cluster)
    # NSG 집합 게이트: 정확히 2개(platform 1 + cluster 1). nsg-1..4 전부 이 게이트를 먼저 통과해야 한다 — NSG가 0개일 때
    # "위반 규칙 0개"로 공허하게 PASS하는 일을 막는다(fail closed).
    $nsgSetOk = $nsgSets.ok
    $nsgSetDetail = $nsgSets.detail

    # 참조 문자열이 NSG 리소스 <label>을 가리키는가 — 정확히 그 주소이거나 그 속성('cluster'가 'cluster_x'에 걸리지 않게 ordinal)
    function Test-NsgRef([string]$ref, [string]$label) {
        $addr = "oci_core_network_security_group.$label"
        return ([string]::Equals($ref, $addr, [StringComparison]::Ordinal) -or $ref.StartsWith($addr + '.', [StringComparison]::Ordinal))
    }
    # Cloudflare 공표 IPv4 CIDR 집합 포함 여부(ordinal)
    function Test-CfCidr([string]$s) {
        foreach ($c in $cloudflareCidrs) { if ([string]::Equals($s, $c, [StringComparison]::Ordinal)) { return $true } }
        return $false
    }
    # 인스턴스 planned create_vnic_details[0].nsg_ids의 원소 수 — 키가 없으면(plan 시점 unknown) $null, null이면 0
    function Get-PlannedVnicNsgCount([string]$address) {
        $pl = Get-PlannedFor $address; $pl = @($pl)
        if ($pl.Count -ne 1) { return $null }
        $v = $null; try { $v = $pl[0].values.create_vnic_details[0] } catch { $v = $null }
        if ($null -eq $v -or -not (@($v.PSObject.Properties.Name) -contains 'nsg_ids')) { return $null }
        if ($null -eq $v.nsg_ids) { return 0 }
        return @($v.nsg_ids).Count
    }
    # 인스턴스 구성의 create_vnic_details[*].nsg_ids가 직접 참조하는 NSG 라벨 집합(정렬; 간접 배선은 빈 집합 = 뒤에서 FAIL)
    function Get-VnicNsgLabels($instCfg) {
        $labels = @{}
        $vnics = $null; try { $vnics = $instCfg.expressions.create_vnic_details } catch { $vnics = $null }
        foreach ($v in @($vnics)) {
            if ($null -eq $v) { continue }
            foreach ($r in (Get-Refs $v.nsg_ids)) {
                $m = [regex]::Match($r, '^oci_core_network_security_group\.([A-Za-z0-9_-]+)')
                if ($m.Success) { $labels[$m.Groups[1].Value] = $true }
            }
        }
        return , @($labels.Keys | Sort-Object)
    }
    # 규칙 리소스가 속한 NSG(구성의 network_security_group_id 직접 참조) → 'platform' | 'cluster' | $null
    function Get-RuleNsg($cfg) {
        $refs = Get-Refs $cfg.expressions.network_security_group_id
        foreach ($n in $nsgPlatform) { foreach ($r in $refs) { if (Test-NsgRef $r "$($n.name)") { return 'platform' } } }
        foreach ($n in $nsgCluster) { foreach ($r in $refs) { if (Test-NsgRef $r "$($n.name)") { return 'cluster' } } }
        return $null
    }
    # ingress 규칙 planned 인스턴스 1개를 분류: 'platform-443-cf' | 'cluster-self' | $null(사유는 $why.Value에 나열)
    function Get-RuleClass($cfg, $pi, [ref]$why) {
        $why.Value = @()
        $nsg = Get-RuleNsg $cfg
        $w = @()
        if ($nsg -eq 'platform') {
            if ("$($pi.values.direction)" -ne 'INGRESS') { $w += "direction='$($pi.values.direction)' (want INGRESS)" }
            if ("$($pi.values.protocol)" -ne '6') { $w += "protocol=$($pi.values.protocol) (want '6'/tcp)" }
            $port = $null
            try { $port = $pi.values.tcp_options[0].destination_port_range[0] } catch { $port = $null }
            if ($null -eq $port -or "$($port.min)" -ne '443' -or "$($port.max)" -ne '443') { $w += 'destination port range != 443..443' }
            if ("$($pi.values.source_type)" -ne 'CIDR_BLOCK') { $w += "source_type=$($pi.values.source_type) (want CIDR_BLOCK)" }
            # source — 값과 출처를 둘 다 검사한다(한쪽이 다른 쪽을 구제하지 않는다).
            # (값) planned 값이 알려져 있으면 0.0.0.0/0은 무조건 거부, 그 외는 Cloudflare 공표 CIDR 집합 포함이어야 한다 —
            #      for_each가 CF data를 참조해도 each.value 누락·concat 등으로 다른 값이 섞이면 여기서 잡힌다.
            # (출처) 표현식은 리터럴 CF CIDR / 참조 없음(정적; 값 검사가 덮는다, 단 값 unknown이면 FAIL) /
            #      data.cloudflare_ip_ranges 직접 참조 / each.value·each.key + for_each가 data.cloudflare_ip_ranges 참조 — 이 넷뿐이다.
            $src = "$($pi.values.source)"
            $known = ($src -ne '')
            if ($known) {
                if ([string]::Equals($src, '0.0.0.0/0', [StringComparison]::Ordinal)) { $w += 'source=0.0.0.0/0 is never allowed' }
                elseif (-not (Test-CfCidr $src)) { $w += "source='$src' (planned value) is not a published Cloudflare IPv4 CIDR" }
            }
            $srcExpr = $null; try { $srcExpr = $cfg.expressions.source } catch { $srcExpr = $null }
            $srcRefs = Get-Refs $srcExpr; $srcRefs = @($srcRefs)
            $feRefs = Get-Refs $cfg.for_each_expression; $feRefs = @($feRefs)
            $srcConst = $null
            if ($null -ne $srcExpr -and (@($srcExpr.PSObject.Properties.Name) -contains 'constant_value')) { $srcConst = "$($srcExpr.constant_value)" }
            $dataDirect = (@($srcRefs | Where-Object { $_ -match '^data\.cloudflare_ip_ranges\.' }).Count -gt 0)
            $viaEach = ((@($srcRefs | Where-Object { $_ -match '^each\.(value|key)$' }).Count -gt 0) -and (@($feRefs | Where-Object { $_ -match '^data\.cloudflare_ip_ranges\.' }).Count -gt 0))
            if ($null -ne $srcConst) {
                if (-not (Test-CfCidr $srcConst)) { $w += "source literal '$srcConst' is not a published Cloudflare IPv4 CIDR" }
            }
            elseif ($srcRefs.Count -eq 0) {
                if (-not $known) { $w += 'source has no references and no known planned value -- fail closed' }
            }
            elseif (-not ($dataDirect -or $viaEach)) {
                $w += "source expression refs [$($srcRefs -join ',')] (for_each refs [$($feRefs -join ',')]) are not an allowed form: literal Cloudflare CIDR | each.value/each.key over a data.cloudflare_ip_ranges for_each | direct data.cloudflare_ip_ranges reference"
            }
            if ($w.Count -eq 0) { return 'platform-443-cf' }
        }
        elseif ($nsg -eq 'cluster') {
            if ("$($pi.values.direction)" -ne 'INGRESS') { $w += "direction='$($pi.values.direction)' (want INGRESS)" }
            if ("$($pi.values.source_type)" -ne 'NETWORK_SECURITY_GROUP') { $w += "source_type=$($pi.values.source_type) (want NETWORK_SECURITY_GROUP self-reference)" }
            $selfRef = $false
            foreach ($r in (Get-Refs $cfg.expressions.source)) { foreach ($n in $nsgCluster) { if (Test-NsgRef $r "$($n.name)") { $selfRef = $true } } }
            if (-not $selfRef) { $w += 'source does not reference the cluster NSG itself (not a self-reference)' }
            if ($w.Count -eq 0) { return 'cluster-self' }
        }
        else { $w += 'network_security_group_id does not reference the platform or cluster NSG directly (locals/vars indirection or an unexpected NSG)' }
        $why.Value = $w
        return $null
    }

    PlanAssert 'nsg-1: exactly 2 NSGs (platform + cluster); node A VNIC nsg_ids = {platform, cluster}; node B VNIC nsg_ids = {cluster} only (no platform NSG, no node-B-only NSG)' {
        if (-not $nsgSetOk) { return , @($false, $nsgSetDetail) }
        $ic = Get-Config 'oci_core_instance'
        $ia = @($ic | Where-Object { "$($_.name)" -match '(?i)node[-_]?a' })
        $ib = @($ic | Where-Object { "$($_.name)" -match '(?i)node[-_]?b' })
        if ($ia.Count -ne 1 -or $ib.Count -ne 1) { return , @($false, "instance configs: nodeA=$($ia.Count), nodeB=$($ib.Count) (want exactly 1 each)") }
        $pl = "$($nsgPlatform[0].name)"; $cl = "$($nsgCluster[0].name)"
        $wantA = @(@($pl, $cl) | Sort-Object)
        $la = Get-VnicNsgLabels $ia[0]; $lb = Get-VnicNsgLabels $ib[0]
        $aOk = [string]::Equals(($la -join ','), ($wantA -join ','), [StringComparison]::Ordinal)
        $bOk = [string]::Equals(($lb -join ','), $cl, [StringComparison]::Ordinal)
        # planned nsg_ids가 알려져 있으면(apply 후) 원소 수 = 참조 라벨 수 — 리터럴 OCID 등 참조 없는 NSG가 섞이면 여기서 잡힌다.
        # unknown(plan 시점, 키 없음)이면 구성 참조만으로 판정한다.
        $xa = Get-PlannedVnicNsgCount "$($ia[0].address)"; $xb = Get-PlannedVnicNsgCount "$($ib[0].address)"
        $xaOk = ($null -eq $xa -or $xa -eq $la.Count); $xbOk = ($null -eq $xb -or $xb -eq $lb.Count)
        $xaTxt = if ($null -eq $xa) { 'unknown' } else { "$xa" }; $xbTxt = if ($null -eq $xb) { 'unknown' } else { "$xb" }
        , @(($aOk -and $bOk -and $xaOk -and $xbOk), "nodeA nsg_ids -> [$($la -join ', ')] (want [$($wantA -join ', ')]), planned elements=$xaTxt (want $($la.Count) or unknown); nodeB nsg_ids -> [$($lb -join ', ')] (want [$cl]), planned elements=$xbTxt (want $($lb.Count) or unknown)")
    }

    PlanAssert 'nsg-2: platform NSG ingress rules are only 443/tcp from Cloudflare IPv4 CIDRs (CIDR_BLOCK; literal set or data.cloudflare_ip_ranges ref), >= 1 rule' {
        if (-not $nsgSetOk) { return , @($false, $nsgSetDetail) }
        $ruleCfg = Get-Config 'oci_core_network_security_group_security_rule'
        $n = 0; $egress = 0; $bad = @()
        foreach ($rc in @($ruleCfg | Where-Object { (Get-RuleNsg $_) -eq 'platform' })) {
            $insts = Get-PlannedFor $rc.address
            if ($insts.Count -eq 0) { $bad += "$($rc.address): no planned instance (unknown count/for_each?) -- fail closed"; continue }
            foreach ($pi in $insts) {
                if ("$($pi.values.direction)" -eq 'EGRESS') { $egress++; continue }
                $n++
                $why = @()
                if ((Get-RuleClass $rc $pi ([ref]$why)) -ne 'platform-443-cf') { $bad += "$($pi.address): $($why -join '; ')" }
            }
        }
        , @(($n -ge 1 -and $bad.Count -eq 0), "platform ingress rules=$n (egress skipped=$egress); $($bad -join ' | ')")
    }

    # break-glass 예외(FR-015 · T114 보정 2026-12-14 — 계약 hostnames-and-access.md §오리진 보호 3중 1항): nsg-3 · nsg-4의 fail-closed
    # 「no planned instance」에서 빠지는 config는 이것 하나다. 조건 넷 전부: (1) 주소가 정확히(ordinal) $bgExemptAddress — break_glass_ssh2 ·
    # module.<x>.… 같은 닮은 주소는 아니다 (2) planned 인스턴스 0 (3) for_each 없음 (4) count_expression이 var.break_glass_ssh_cidr를 참조한다
    # — 인스턴스 0의 이유가 「그 변수 = null(기본값)」일 때만 예외이고, unknown for_each나 다른 count로 0이 된 경우는 덮지 않는다.
    # 인스턴스가 있으면(변수를 준 plan · 열린 창) 예외가 아니다 — 22/tcp ← CIDR이라 Get-RuleClass가 미분류로 FAIL한다(nsg-bg-4).
    $bgExemptAddress = 'oci_core_network_security_group_security_rule.break_glass_ssh'
    function Test-BreakGlassClosed($rc, $insts) {
        if (-not [string]::Equals("$($rc.address)", $bgExemptAddress, [StringComparison]::Ordinal)) { return $false }
        if (@($insts).Count -ne 0) { return $false }
        if ($null -ne $rc.for_each_expression) { return $false }
        $cr = Get-Refs $rc.count_expression
        return (@(@($cr) | Where-Object { [string]::Equals("$_", 'var.break_glass_ssh_cidr', [StringComparison]::Ordinal) }).Count -ge 1)
    }

    # nsg-3 · nsg-4 본문은 함수다 — 실제 plan(PlanAssert)과 3a 자기 시험(합성 plan, 자격 불필요)이 같은 코드를 돈다.
    # 둘 다 호출자 범위의 $nsgSetOk · $nsgSetDetail · $nsgPlatform · $nsgCluster(동적 범위)와 $script:planJson을 읽는다.
    # 노드 B에 붙은 NSG(nsg-1이 {cluster}만이라고 단언)의 모든 ingress 규칙이 cluster 자기참조여야 한다 — CIDR 출처 ingress 0.
    function Measure-Nsg3 {
        if (-not $nsgSetOk) { return , @($false, $nsgSetDetail) }
        $ib = @((Get-Config 'oci_core_instance') | Where-Object { "$($_.name)" -match '(?i)node[-_]?b' })
        if ($ib.Count -ne 1) { return , @($false, "node B instance configs=$($ib.Count) (want exactly 1)") }
        $lb = Get-VnicNsgLabels $ib[0]
        if ($lb.Count -eq 0) { return , @($false, 'node B VNIC references no NSG resource directly (nsg_ids empty or indirect) -- fail closed') }
        $ruleCfg = Get-Config 'oci_core_network_security_group_security_rule'
        $n = 0; $egress = 0; $bgClosed = 0; $bad = @()
        foreach ($rc in $ruleCfg) {
            $attached = $false
            foreach ($r in (Get-Refs $rc.expressions.network_security_group_id)) { foreach ($l in $lb) { if (Test-NsgRef $r $l) { $attached = $true } } }
            if (-not $attached) { continue }
            $insts = Get-PlannedFor $rc.address
            if ($insts.Count -eq 0) {
                if (Test-BreakGlassClosed $rc $insts) { $bgClosed++; continue }
                $bad += "$($rc.address): no planned instance (unknown count/for_each?) -- fail closed"; continue
            }
            foreach ($pi in $insts) {
                if ("$($pi.values.direction)" -eq 'EGRESS') { $egress++; continue }
                $n++
                $why = @()
                if ((Get-RuleClass $rc $pi ([ref]$why)) -ne 'cluster-self') { $bad += "$($pi.address): source_type=$($pi.values.source_type) source='$($pi.values.source)' -- $($why -join '; ')" }
            }
        }
        return , @(($bad.Count -eq 0), "node B NSGs=[$($lb -join ', ')]; ingress rules on them=$n (egress skipped=$egress; break-glass-closed=$bgClosed); $($bad -join ' | ')")
    }

    # 분류 사각지대 차단: 모든 NSG ingress 규칙은 두 부류 중 하나여야 하고(0.0.0.0/0·다른 포트·local/var 간접 배선 = 미분류)
    # 두 부류 모두 1개 이상이어야 한다(규칙 0개로 공허하게 PASS 금지).
    function Measure-Nsg4 {
        if (-not $nsgSetOk) { return , @($false, $nsgSetDetail) }
        $ruleCfg = Get-Config 'oci_core_network_security_group_security_rule'
        $nPlatform = 0; $nCluster = 0; $egress = 0; $bgClosed = 0; $bad = @()
        foreach ($rc in $ruleCfg) {
            $insts = Get-PlannedFor $rc.address
            if ($insts.Count -eq 0) {
                if (Test-BreakGlassClosed $rc $insts) { $bgClosed++; continue }
                $bad += "$($rc.address): no planned instance (unknown count/for_each?) -- fail closed"; continue
            }
            foreach ($pi in $insts) {
                if ("$($pi.values.direction)" -eq 'EGRESS') { $egress++; continue }
                $why = @()
                $cls = Get-RuleClass $rc $pi ([ref]$why)
                if ($cls -eq 'platform-443-cf') { $nPlatform++ }
                elseif ($cls -eq 'cluster-self') { $nCluster++ }
                else { $bad += "$($pi.address): $($why -join '; ')" }
            }
        }
        $ok = ($bad.Count -eq 0 -and $nPlatform -ge 1 -and $nCluster -ge 1)
        return , @($ok, "platform-443-cf=$nPlatform, cluster-self=$nCluster, egress(skipped)=$egress, break-glass-closed=$bgClosed; unclassified: $($bad -join ' | ')")
    }

    PlanAssert 'nsg-3: node B has no CIDR-sourced ingress -- every ingress rule on every NSG attached to node B is the cluster NSG self-reference' { Measure-Nsg3 }
    PlanAssert 'nsg-4: every NSG ingress rule classifies as platform-443-from-Cloudflare-CIDR or cluster-self-reference (>= 1 each; unclassified = 0: no 0.0.0.0/0, no other ports, no indirect NSG refs)' { Measure-Nsg4 }

    # ---------- 3a. break-glass 22 (FR-015 · T114 보정 2026-12-14) — [tf-text] 2 + 자기 시험 4(합성 plan) + 무자격 validation 1 ----------
    # 계약 hostnames-and-access.md §오리진 보호 3중 1항: 22는 평시 닫힘 · break-glass는 OpenTofu 변수 break_glass_ssh_cidr(기본 null)로
    # nsg-cluster에 운영자 <ip>/32 22/tcp 규칙 하나(oci_core_network_security_group_security_rule.break_glass_ssh · count 0/1)를 열고 닫는다.
    # 하네스 쪽 계약: 기본값 plan에서 이 주소 하나만 계획 인스턴스 0을 허용하고(nsg-3 · nsg-4의 fail-closed 예외 — Test-BreakGlassClosed),
    # 인스턴스가 있으면(변수를 준 plan · 셸에 TF_VAR_break_glass_ssh_cidr) 22/tcp ← CIDR이라 미분류 FAIL이다. 창이 열린 채 남은 상태의
    # 기본값 plan은 그 규칙의 delete를 보이므로 plan-2가 FAIL한다(예외 없음 — .claude/rules/infra.md: 정기 plan의 그 delete = 창을 닫고 기록).
    # [plan] 단언은 운영자 자격이 있어야 돌므로(하네스 예외) 예외 논리는 합성 plan 객체로 자격 없이 따로 시험한다(nsg-bg-3..6).
    $bgRuleType = 'oci_core_network_security_group_security_rule'
    $bgAddr = "$bgRuleType.break_glass_ssh"
    $bgDesc = 'break-glass temp ssh (remove me)'

    # nsg-bg-1 [tf-text]: 규칙 블록 정확히 1 + 계약 꼴 그대로(각 인수 정확히 1번 · 값은 계약 리터럴/참조) + 변수 블록(기본 null · validation).
    Test-Group 'nsg-bg-1' {
        $bad = @()
        $rules = Get-TfResourceBlocks $ociDir $bgRuleType
        $bg = @(@($rules) | Where-Object { [string]::Equals("$($_.name)", 'break_glass_ssh', [StringComparison]::Ordinal) })
        if ($bg.Count -ne 1) { $bad += "resource $bgAddr blocks=$($bg.Count) (want exactly 1)" }
        else {
            $b = $bg[0].body
            $want = [ordered]@{
                'count'                     = '^\s*count\s*=\s*var\.break_glass_ssh_cidr\s*==\s*null\s*\?\s*0\s*:\s*1\s*$'
                'network_security_group_id' = '^\s*network_security_group_id\s*=\s*oci_core_network_security_group\.cluster\.id\s*$'
                'direction'                 = '^\s*direction\s*=\s*"INGRESS"\s*$'
                'protocol'                  = '^\s*protocol\s*=\s*"6"\s*$'
                'source'                    = '^\s*source\s*=\s*var\.break_glass_ssh_cidr\s*$'
                'source_type'               = '^\s*source_type\s*=\s*"CIDR_BLOCK"\s*$'
                'stateless'                 = '^\s*stateless\s*=\s*false\s*$'
                'description'               = '^\s*description\s*=\s*"' + [regex]::Escape($bgDesc) + '"\s*$'
                'min'                       = '^\s*min\s*=\s*22\s*$'
                'max'                       = '^\s*max\s*=\s*22\s*$'
            }
            foreach ($k in $want.Keys) {
                $keyN = ([regex]('(?m)^\s*' + [regex]::Escape($k) + '\s*=')).Matches($b).Count
                $valN = ([regex]('(?m)' + $want[$k])).Matches($b).Count
                if ($keyN -ne 1 -or $valN -ne 1) { $bad += "${k}: assignments=$keyN, contract form=$valN (want 1/1)" }
            }
            # 중첩 블록 · 메타 인수: tcp_options 1 · destination_port_range 1 — 그 밖(source_port_range · udp/icmp · for_each · lifecycle · provider) 0
            foreach ($p in @(@('tcp_options\s*\{', 1), @('destination_port_range\s*\{', 1), @('source_port_range', 0), @('udp_options', 0), @('icmp_options', 0), @('for_each', 0), @('lifecycle', 0), @('(?m)^\s*provider\s*=', 0))) {
                $n = ([regex]$p[0]).Matches($b).Count
                if ($n -ne $p[1]) { $bad += "'$($p[0])' occurrences=$n (want $($p[1]))" }
            }
        }
        $vars = Get-TfVariableBlocks $ociDir
        $v = @(@($vars) | Where-Object { [string]::Equals("$($_.name)", 'break_glass_ssh_cidr', [StringComparison]::Ordinal) })
        if ($v.Count -ne 1) { $bad += "variable break_glass_ssh_cidr blocks=$($v.Count) (want exactly 1)" }
        else {
            $vb = $v[0].body
            if ($vb -notmatch '(?m)^\s*type\s*=\s*string\s*$') { $bad += 'variable: type = string missing' }
            if (([regex]'(?m)^\s*default\s*=\s*null\s*$').Matches($vb).Count -ne 1 -or ([regex]'(?m)^\s*default\s*=').Matches($vb).Count -ne 1) { $bad += 'variable: exactly one default = null required (default = no rule)' }
            if ($vb -match '(?m)^\s*nullable\s*=\s*false') { $bad += 'variable: nullable = false (null is the closed state)' }
            $val = @(([regex]'validation\s*\{').Matches($vb))
            if ($val.Count -lt 1 -or $vb -notmatch '(?m)^\s*condition\s*=' -or $vb -notmatch '(?m)^\s*error_message\s*=') { $bad += "variable: validation block with condition + error_message missing (validation blocks=$($val.Count))" }
            # 둘째 validation(fix-r1 F4): 비공인 /32 거부 — cidrcontains + try(HCL은 || 양쪽을 평가한다) · 범위 리터럴은 정확히 이 9개(그 밖 따옴표 CIDR 0)
            $wantRanges = @('0.0.0.0/8', '10.0.0.0/8', '100.64.0.0/10', '127.0.0.0/8', '169.254.0.0/16', '172.16.0.0/12', '192.168.0.0/16', '224.0.0.0/4', '240.0.0.0/4')
            $gotRanges = @(([regex]'"(\d{1,3}(?:\.\d{1,3}){3}/\d{1,2})"').Matches($vb) | ForEach-Object { $_.Groups[1].Value })
            $missR = @($wantRanges | Where-Object { $gotRanges -cnotcontains $_ }); $extraR = @($gotRanges | Where-Object { $wantRanges -cnotcontains $_ })
            $dupR = $gotRanges.Count - @($gotRanges | Sort-Object -Unique).Count
            $hasCidrContains = $vb.Contains('cidrcontains('); $hasTry = $vb.Contains('try(')
            if ($val.Count -ne 2 -or -not $hasCidrContains -or -not $hasTry -or $missR.Count -gt 0 -or $extraR.Count -gt 0 -or $dupR -ne 0) {
                $bad += "variable: want exactly 2 validation blocks (IPv4 /32 form + non-public rejection via try/cidrcontains over exactly the 9 ranges); blocks=$($val.Count) cidrcontains=$hasCidrContains try=$hasTry missing=[$($missR -join ',')] extra=[$($extraR -join ',')] duplicates=$dupR"
            }
        }
        Assert "nsg-bg-1: exactly one $bgAddr block in the contract form (count = var.break_glass_ssh_cidr == null ? 0 : 1; nsg = oci_core_network_security_group.cluster.id; INGRESS; protocol `"6`"; CIDR_BLOCK; source = var.break_glass_ssh_cidr; stateless false; description `"$bgDesc`"; tcp destination port 22..22 only) and variable break_glass_ssh_cidr (type string, default null, validation) [tf-text]" ($bad.Count -eq 0) ($bad -join ' | ')
    }

    # nsg-bg-2 [tf-text]: break_glass_ssh 밖의 NSG 규칙 블록은 22를 언급하지 않는다 — 숫자 토큰 22(앞이 . / 글자가 아닌 것 — CIDR 접미 /22 제외)
    # 0 · destination_port_range의 리터럴 min..max가 22를 덮지 않는다 · min/max가 리터럴 정수가 아니면 fail closed. 다른 규칙 블록 >= 1(공허 금지).
    Test-Group 'nsg-bg-2' {
        $rules = Get-TfResourceBlocks $ociDir $bgRuleType
        $others = @(@($rules) | Where-Object { -not [string]::Equals("$($_.name)", 'break_glass_ssh', [StringComparison]::Ordinal) })
        $bad = @()
        foreach ($r in $others) {
            if ($r.body -match '(?<![\w./])22(?![\w.])') { $bad += "$($r.file):$($r.name) has a numeric token 22" }
            foreach ($m in ([regex]'destination_port_range\s*\{([^{}]*)\}').Matches($r.body)) {
                $mn = [regex]::Match($m.Groups[1].Value, '(?m)^\s*min\s*=\s*(\d+)\s*$'); $mx = [regex]::Match($m.Groups[1].Value, '(?m)^\s*max\s*=\s*(\d+)\s*$')
                if (-not ($mn.Success -and $mx.Success)) { $bad += "$($r.file):$($r.name) destination_port_range min/max are not literal integers -- fail closed" }
                elseif ([int]$mn.Groups[1].Value -le 22 -and [int]$mx.Groups[1].Value -ge 22) { $bad += "$($r.file):$($r.name) destination_port_range $($mn.Groups[1].Value)..$($mx.Groups[1].Value) covers 22" }
            }
        }
        Assert "nsg-bg-2: no NSG security rule block other than break_glass_ssh mentions port 22 (no numeric token 22, no literal destination_port_range covering 22; >= 1 other rule block) [tf-text]" ($others.Count -ge 1 -and $bad.Count -eq 0) "other rule blocks=$($others.Count) [$(@($others | ForEach-Object { $_.name }) -join ', ')]; bad: $($bad -join ' | ')"
    }

    # ---- 자기 시험(nsg-bg-3..6): 합성 plan으로 nsg-3 · nsg-4 함수를 그대로 돈다(자격 · tofu 불필요) ----
    # 합성 plan은 tofu show -json의 configuration · planned_values를 helper가 읽는 키만큼 재현한다. count_expression 꼴
    # ({"references":["var.break_glass_ssh_cidr"]})과 count 0이면 planned 인스턴스가 없다는 것은 오프라인 terraform_data 프로브로 실측한
    # 모양이다(2026-12-14). JSON 왕복(ConvertTo-Json → ConvertFrom-Json)으로 실제 plan 파싱과 같은 객체 형식을 만든다.
    # break_glass_ssh 꼴 규칙 config — 주소 · 이름 · count 참조를 바꿔 닮은 주소를 만든다. $forEachRefs가 있으면 count 대신 for_each.
    function New-BgRuleCfg([string]$address, [string]$name, [string[]]$countRefs = @('var.break_glass_ssh_cidr'), [string[]]$forEachRefs = $null) {
        $c = @{ address = $address; mode = 'managed'; type = $bgRuleType; name = $name
            expressions = @{ network_security_group_id = @{ references = @('oci_core_network_security_group.cluster.id', 'oci_core_network_security_group.cluster') }; source = @{ references = @('var.break_glass_ssh_cidr') } }
        }
        if ($null -ne $forEachRefs) { $c.for_each_expression = @{ references = $forEachRefs } } else { $c.count_expression = @{ references = $countRefs } }
        return $c
    }
    # 열린 창의 planned 인스턴스: 22/tcp ← 203.0.113.7/32(RFC 5737 문서용 주소)
    function New-BgOpenInstance([string]$address = "$bgAddr[0]") {
        return @{ address = $address; mode = 'managed'; type = $bgRuleType; name = 'break_glass_ssh'; index = 0
            values = @{ direction = 'INGRESS'; protocol = '6'; source = '203.0.113.7/32'; source_type = 'CIDR_BLOCK'; stateless = $false; description = $bgDesc
                tcp_options = @(@{ destination_port_range = @(@{ min = 22; max = 22 }); source_port_range = @() })
            }
        }
    }
    # 기준 합성 plan: NSG 2(node_a_platform · cluster) · 인스턴스 2(VNIC nsg_ids 참조 = nsg-1 문면) · 규칙 2(443 ← CF for_each 1 인스턴스 ·
    # cluster 자기참조) + 기본값의 break_glass_ssh config(-NoBreakGlass면 뺀다) + 추가 config/인스턴스.
    function New-BgSynthPlan([object[]]$extraCfg = @(), [object[]]$extraPlanned = @(), [switch]$NoBreakGlass) {
        $ref = { param([string]$l) @{ references = @("oci_core_network_security_group.$l.id", "oci_core_network_security_group.$l") } }
        $cfg = [Collections.Generic.List[object]]::new()
        $cfg.Add(@{ address = 'oci_core_network_security_group.node_a_platform'; mode = 'managed'; type = 'oci_core_network_security_group'; name = 'node_a_platform'; expressions = @{} })
        $cfg.Add(@{ address = 'oci_core_network_security_group.cluster'; mode = 'managed'; type = 'oci_core_network_security_group'; name = 'cluster'; expressions = @{} })
        $cfg.Add(@{ address = 'oci_core_instance.node_a'; mode = 'managed'; type = 'oci_core_instance'; name = 'node_a'; expressions = @{ create_vnic_details = @(@{ nsg_ids = @{ references = @('oci_core_network_security_group.node_a_platform.id', 'oci_core_network_security_group.node_a_platform', 'oci_core_network_security_group.cluster.id', 'oci_core_network_security_group.cluster') } }) } })
        $cfg.Add(@{ address = 'oci_core_instance.node_b'; mode = 'managed'; type = 'oci_core_instance'; name = 'node_b'; expressions = @{ create_vnic_details = @(@{ nsg_ids = @{ references = @('oci_core_network_security_group.cluster.id', 'oci_core_network_security_group.cluster') } }) } })
        $cfg.Add(@{ address = "$bgRuleType.node_a_platform_443"; mode = 'managed'; type = $bgRuleType; name = 'node_a_platform_443'; expressions = @{ network_security_group_id = (& $ref 'node_a_platform'); source = @{ references = @('each.value') } }; for_each_expression = @{ references = @('data.cloudflare_ip_ranges.cloudflare.ipv4_cidrs', 'data.cloudflare_ip_ranges.cloudflare') } })
        $cfg.Add(@{ address = "$bgRuleType.cluster_self_all"; mode = 'managed'; type = $bgRuleType; name = 'cluster_self_all'; expressions = @{ network_security_group_id = (& $ref 'cluster'); source = (& $ref 'cluster') } })
        if (-not $NoBreakGlass) { $cfg.Add((New-BgRuleCfg $bgAddr 'break_glass_ssh')) }
        foreach ($c in @($extraCfg)) { if ($null -ne $c) { $cfg.Add($c) } }
        $pl = [Collections.Generic.List[object]]::new()
        $pl.Add(@{ address = "$bgRuleType.node_a_platform_443[`"173.245.48.0/20`"]"; mode = 'managed'; type = $bgRuleType; name = 'node_a_platform_443'; index = '173.245.48.0/20'
                values = @{ direction = 'INGRESS'; protocol = '6'; source = '173.245.48.0/20'; source_type = 'CIDR_BLOCK'; stateless = $false; description = 'Cloudflare IPv4 -> 443/tcp'; tcp_options = @(@{ destination_port_range = @(@{ min = 443; max = 443 }); source_port_range = @() }) }
            })
        $pl.Add(@{ address = "$bgRuleType.cluster_self_all"; mode = 'managed'; type = $bgRuleType; name = 'cluster_self_all'; values = @{ direction = 'INGRESS'; protocol = 'all'; source_type = 'NETWORK_SECURITY_GROUP'; stateless = $false } })
        foreach ($p in @($extraPlanned)) { if ($null -ne $p) { $pl.Add($p) } }
        $obj = @{ format_version = '1.2'; planned_values = @{ root_module = @{ resources = $pl.ToArray() } }; configuration = @{ root_module = @{ resources = $cfg.ToArray() } } }
        return ($obj | ConvertTo-Json -Depth 32 | ConvertFrom-Json)
    }
    # 합성 plan 하나로 nsg-3 · nsg-4를 실제 함수 그대로 평가한다. $script:planJson은 호출자가 저장 · 복원한다. NSG 집합 변수는 이 함수
    # 범위에서 가린다(동적 범위 — 스크립트 범위의 실제 값은 건드리지 않는다).
    function Invoke-BgCase($plan) {
        $script:planJson = $plan
        $nsgSets = Get-NsgSets
        $nsgAll = @($nsgSets.all); $nsgPlatform = @($nsgSets.platform); $nsgCluster = @($nsgSets.cluster); $nsgSetOk = $nsgSets.ok; $nsgSetDetail = $nsgSets.detail
        $r3 = Measure-Nsg3; $r4 = Measure-Nsg4
        return @{ ok3 = [bool]$r3[0]; d3 = [string]$r3[1]; ok4 = [bool]$r4[0]; d4 = [string]$r4[1] }
    }
    function Format-BgCase([string]$label, $c) { return "$label nsg-3=$($c.ok3) [$($c.d3)] nsg-4=$($c.ok4) [$($c.d4)]" }

    Test-Group 'nsg-bg-3' {
        $saved = $script:planJson
        try { $ctl = Invoke-BgCase (New-BgSynthPlan -NoBreakGlass); $def = Invoke-BgCase (New-BgSynthPlan) }
        finally { $script:planJson = $saved }
        $ok = ($ctl.ok3 -and $ctl.ok4 -and $def.ok3 -and $def.ok4 -and $def.d3.Contains('break-glass-closed=1') -and $def.d4.Contains('break-glass-closed=1'))
        Assert "nsg-bg-3: [self-test, no credentials] default-variable plan ($bgAddr config with count over var.break_glass_ssh_cidr, 0 planned instances) passes nsg-3 and nsg-4 through the single zero-instance exception (break-glass-closed=1); the control plan without that config passes too" $ok (Clip ((Format-BgCase 'control:' $ctl) + '; ' + (Format-BgCase 'default:' $def)) 900)
    }
    Test-Group 'nsg-bg-4' {
        $saved = $script:planJson
        try { $open = Invoke-BgCase (New-BgSynthPlan -extraPlanned @((New-BgOpenInstance))) }
        finally { $script:planJson = $saved }
        $tok = "$bgAddr[0]:"
        $ok = (-not $open.ok3 -and -not $open.ok4 -and $open.d3.Contains($tok) -and $open.d4.Contains($tok))
        Assert "nsg-bg-4: [self-test] open-window plan (break_glass_ssh[0] = 22/tcp from 203.0.113.7/32) fails nsg-3 and nsg-4 with that instance reported unclassified (no exception once an instance exists)" $ok (Clip (Format-BgCase 'open:' $open) 900)
    }
    Test-Group 'nsg-bg-5' {
        $saved = $script:planJson
        try { $oth = Invoke-BgCase (New-BgSynthPlan -extraCfg @((New-BgRuleCfg "$bgRuleType.other" 'other' @('var.other_count')))) }
        finally { $script:planJson = $saved }
        $tok = "$bgRuleType.other: no planned instance"
        $ok = (-not $oth.ok3 -and -not $oth.ok4 -and $oth.d3.Contains($tok) -and $oth.d4.Contains($tok))
        Assert "nsg-bg-5: [self-test] another zero-instance rule config ($bgRuleType.other on nsg-cluster) next to the closed break_glass_ssh still fails closed in nsg-3 and nsg-4 (no planned instance)" $ok (Clip (Format-BgCase 'other:' $oth) 900)
    }
    Test-Group 'nsg-bg-6' {
        $saved = $script:planJson
        $res = @()
        try {
            $variants = @(
                @('look-alike name break_glass_ssh2 (count over the same variable, beside the real one)', (New-BgSynthPlan -extraCfg @((New-BgRuleCfg "${bgAddr}2" 'break_glass_ssh2'))), "${bgAddr}2: no planned instance"),
                @('module-prefixed address module.bg.<...>.break_glass_ssh', (New-BgSynthPlan -NoBreakGlass -extraCfg @((New-BgRuleCfg "module.bg.$bgAddr" 'break_glass_ssh'))), "module.bg.${bgAddr}: no planned instance"),
                @('real address but for_each instead of count', (New-BgSynthPlan -NoBreakGlass -extraCfg @((New-BgRuleCfg $bgAddr 'break_glass_ssh' -forEachRefs @('data.oci_core_vcn.unknown')))), "${bgAddr}: no planned instance"),
                @('real address but count over another variable', (New-BgSynthPlan -NoBreakGlass -extraCfg @((New-BgRuleCfg $bgAddr 'break_glass_ssh' @('var.other_count')))), "${bgAddr}: no planned instance")
            )
            foreach ($v in $variants) {
                $c = Invoke-BgCase $v[1]
                $res += @{ label = $v[0]; ok = (-not $c.ok3 -and -not $c.ok4 -and $c.d3.Contains($v[2]) -and $c.d4.Contains($v[2])); text = (Format-BgCase "$($v[0]):" $c) }
            }
        } finally { $script:planJson = $saved }
        $bad = @($res | Where-Object { -not $_.ok } | ForEach-Object { $_.text })
        Assert "nsg-bg-6: [self-test] no exception for look-alikes -- break_glass_ssh2, a module-prefixed address, the real address with for_each, the real address with count over another variable: each still fails closed in nsg-3 and nsg-4" ($res.Count -eq 4 -and $bad.Count -eq 0) (Clip "variants=$($res.Count); not failing closed: $($bad -join ' | ')" 900)
    }

    # nsg-bg-7: validation 행동 — infra/oci의 변수 블록만 담은 임시 디렉터리(프로바이더 · 백엔드 · 자격 없음, 끝나면 삭제)에서 tofu plan.
    # 받음 = exit 0, 거부 = exit != 0 이고 stderr에 'Invalid value for variable' + 'break_glass_ssh_cidr'(그 변수의 validation 때문). 셸의
    # TF_VAR_break_glass_ssh_cidr는 실행 동안만 프로세스 env에서 지운다(null 사례가 공허해지지 않게 · 값은 출력하지 않는다).
    Test-Group 'nsg-bg-7' {
        $name = 'nsg-bg-7: break_glass_ssh_cidr validation offline (temp dir holding only that variable block; no providers, no backend, no credentials): null and the RFC 5737 /32s 203.0.113.7, 192.0.2.10, 198.51.100.9 accepted; 0.0.0.0/0, 203.0.113.0/24, 203.0.113.7, 999.1.1.1/32, 2001:db8::1/128, 203.0.113.07/32, the empty string and the non-public /32s 0.0.0.0, 10.0.7.9, 127.0.0.1, 169.254.169.254, 192.168.1.2, 100.64.0.1, 224.0.0.1, 255.255.255.255, 172.31.255.254 rejected by that variable''s validation'
        if (-not $tofuOk) { Assert $name $false 'precondition failed: tofu not on PATH'; return }
        $allVars = Get-TfVariableBlocks $ociDir   # 변수에 먼저 받는다 — @(Get-X …)는 중첩 배열(위 헬퍼 주석)
        $vb = @(@($allVars) | Where-Object { [string]::Equals("$($_.name)", 'break_glass_ssh_cidr', [StringComparison]::Ordinal) })
        if ($vb.Count -ne 1) { Assert $name $false "variable break_glass_ssh_cidr blocks=$($vb.Count) in infra/oci (want exactly 1)"; return }
        $dir = Join-Path ([IO.Path]::GetTempPath()) ('tofu-bgvar-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $dir | Out-Null
        $script:validateCopies += $dir   # 생성 즉시 등록 — 스크립트 끝 finally가 지운다
        [IO.File]::WriteAllText((Join-Path $dir 'variables.tf'), ('variable "break_glass_ssh_cidr" {' + $vb[0].body + "}`n"), [Text.UTF8Encoding]::new($false))
        # Clear-ProcessEnv로 지운다(env-1이 자식에서 「없음」을 확인 — 빈 문자열로 남으면 null 사례가 var.break_glass_ssh_cidr is "" 로
        # 거부된다: 2026-12-14 실측). 끝나면 Restore-ProcessEnv가 원래 값(있었을 때만)을 되돌린다.
        $savedTfVar = Clear-ProcessEnv @('TF_VAR_break_glass_ssh_cidr')
        $seen = @(); $bad = @()
        try {
            if ($null -ne [Environment]::GetEnvironmentVariable('TF_VAR_break_glass_ssh_cidr', 'Process')) { $bad += 'TF_VAR_break_glass_ssh_cidr is still present in the process env (fail closed)' }
            # 꼴 거부 7 + 비공인 /32 거부 9(fix-r1 F4 — 0/8 · 10/8 · 127/8 · 169.254/16 · 192.168/16 · 100.64/10 · 224/4 · 240/4(255.255.255.255) ·
            # 172.16/12) + 받음 4(null · RFC 5737 세 대역 — 픽스처 · 런북 예시가 쓴다)
            $cases = @(@($null, $true), @('203.0.113.7/32', $true), @('192.0.2.10/32', $true), @('198.51.100.9/32', $true),
                @('0.0.0.0/0', $false), @('203.0.113.0/24', $false), @('203.0.113.7', $false),
                @('999.1.1.1/32', $false), @('2001:db8::1/128', $false), @('203.0.113.07/32', $false), @('', $false),
                @('0.0.0.0/32', $false), @('10.0.7.9/32', $false), @('127.0.0.1/32', $false), @('169.254.169.254/32', $false), @('192.168.1.2/32', $false),
                @('100.64.0.1/32', $false), @('224.0.0.1/32', $false), @('255.255.255.255/32', $false), @('172.31.255.254/32', $false))
            foreach ($c in $cases) {
                $targs = @('plan', '-input=false', '-no-color', '-lock=false')
                if ($null -ne $c[0]) { $targs += "-var=break_glass_ssh_cidr=$($c[0])" }
                $r = Invoke-Tofu $dir $targs
                $label = if ($null -eq $c[0]) { '<null>' } elseif ($c[0] -eq '') { '<empty>' } else { $c[0] }
                if ($c[1]) {
                    if ($r.code -eq 0) { $seen += "$label=accepted" } else { $bad += "$label rejected (want accepted): exit=$($r.code) err=$(Clip $r.err 200)" }
                } else {
                    $why = ($r.code -ne 0 -and $r.err.Contains('Invalid value for variable') -and $r.err.Contains('break_glass_ssh_cidr'))
                    if ($why) { $seen += "$label=rejected" } else { $bad += "$label not rejected by the variable validation (exit=$($r.code) err=$(Clip $r.err 160))" }
                }
            }
        } finally { Restore-ProcessEnv $savedTfVar }
        Assert $name ($bad.Count -eq 0) (Clip "seen: $($seen -join ', '); bad: $($bad -join ' | ')" 900)
    }

    # ---------- 3b. 보안 리스트 [plan] — OCI는 SL ∪ NSG로 평가하므로 SL에 ingress가 남으면 NSG 경계가 무의미하다(T009 "SL egress-only") ----------
    PlanAssert 'sl-1: every security list (oci_core_security_list + oci_core_default_security_list) has zero ingress rules (>= 1 list required; ingress belongs to NSGs only)' {
        $slA = Get-Planned 'oci_core_security_list'; $slB = Get-Planned 'oci_core_default_security_list'
        $sls = @($slA) + @($slB)
        if ($sls.Count -eq 0) { return , @($false, 'no security list resources in planned_values (fail closed -- T008 imported 3: default + api + cache)') }
        $bad = @(); $seen = @()
        foreach ($sl in $sls) {
            $keys = @(); if ($sl.values) { $keys = @($sl.values.PSObject.Properties.Name) }
            if (-not ($keys -contains 'ingress_security_rules')) { $bad += "$($sl.address): ingress_security_rules unknown at plan time -- fail closed"; continue }
            $ing = $sl.values.ingress_security_rules
            $n = if ($null -eq $ing) { 0 } else { @($ing).Count }
            $seen += "$($sl.address)=$n"
            if ($n -gt 0) { $bad += "$($sl.address): $n ingress rule(s): " + (Clip (@($ing) | ConvertTo-Json -Compress -Depth 4) 200) }
        }
        , @(($bad.Count -eq 0), "security lists=$($sls.Count) [$($seen -join ', ')]; $($bad -join ' | ')")
    }

    # ---------- 4. 인스턴스 [plan + tf-text] ----------
    PlanAssert 'inst-1: exactly two oci_core_instance resources, one node A and one node B' {
        $c = Get-Config 'oci_core_instance'
        $a = @($c | Where-Object { "$($_.name)" -match '(?i)node[-_]?a' })
        $b = @($c | Where-Object { "$($_.name)" -match '(?i)node[-_]?b' })
        , @(($c.Count -eq 2 -and $a.Count -eq 1 -and $b.Count -eq 1), "total=$($c.Count), nodeA=$($a.Count), nodeB=$($b.Count)")
    }
    PlanAssert 'inst-2: every instance disables IMDSv1 (instance_options.are_legacy_imds_endpoints_disabled = true)' {
        $ps = Get-Planned 'oci_core_instance'
        $bad = @()
        foreach ($p in $ps) {
            $flag = $null
            try { $flag = $p.values.instance_options[0].are_legacy_imds_endpoints_disabled } catch { $flag = $null }
            if ($flag -ne $true) { $bad += "$($p.address): are_legacy_imds_endpoints_disabled=$flag" }
        }
        , @(($ps.Count -ge 1 -and $bad.Count -eq 0), "instances=$($ps.Count); $($bad -join '; ')")
    }
    Test-Group 'inst-3' {
        # [tf-text] prevent_destroy는 plan JSON에 노출되지 않으므로 원문에서 검사한다
        $blocks = Get-TfResourceBlocks $ociDir 'oci_core_instance'
        $bad = @($blocks | Where-Object { $_.body -notmatch 'prevent_destroy\s*=\s*true' } | ForEach-Object { "$($_.file):$($_.name)" })
        Assert 'inst-3: every oci_core_instance block declares lifecycle prevent_destroy = true [tf-text]' ($blocks.Count -ge 1 -and $bad.Count -eq 0) "blocks=$($blocks.Count); missing: $($bad -join ', ')"
    }

    # ---------- 5. 버킷 [plan] — 이름 예외(joshuatech-*), versioning Enabled, access_type NoPublicAccess ----------
    $bucketTfstate = 'joshuatech-tfstate'; $bucketBackup = 'joshuatech-backup'; $bucketBackupPlatform = 'joshuatech-backup-platform'
    $bucketNames = @($bucketTfstate, $bucketBackup, $bucketBackupPlatform)
    $lcBuckets = @($bucketBackup, $bucketBackupPlatform)   # lifecycle 규칙·서비스 주체 정책·svc-verify 읽기의 대상(두 백업 버킷)
    # ordinal 집합 포함 여부(-contains는 대소문자 무시)
    function Test-InSet($set, [string]$v) { foreach ($x in @($set)) { if ([string]::Equals("$x", $v, [StringComparison]::Ordinal)) { return $true } }; return $false }
    for ($bi = 0; $bi -lt $bucketNames.Count; $bi++) {
        $bn = $bucketNames[$bi]
        PlanAssert "bucket-$($bi + 1): bucket '$bn' exists with versioning Enabled + access_type NoPublicAccess" {
            $bs = Get-Planned 'oci_objectstorage_bucket'
            $hit = @($bs | Where-Object { [string]::Equals("$($_.values.name)", $bn, [StringComparison]::Ordinal) })
            $ok = ($hit.Count -eq 1 -and [string]::Equals("$($hit[0].values.versioning)", 'Enabled', [StringComparison]::Ordinal) -and [string]::Equals("$($hit[0].values.access_type)", 'NoPublicAccess', [StringComparison]::Ordinal))
            $d = if ($hit.Count -ne 1) { "matching buckets=$($hit.Count)" } else { "versioning=$($hit[0].values.versioning), access_type=$($hit[0].values.access_type)" }
            , @($ok, $d)
        }
    }
    PlanAssert 'bucket-4: exactly 3 bucket resources (no extras)' {
        $bs = Get-Planned 'oci_objectstorage_bucket'
        , @(($bs.Count -eq 3), "bucket count=$($bs.Count): $((@($bs | ForEach-Object { $_.values.name })) -join ', ')")
    }

    # ---------- 6. IAM 정책 [plan + tf-text 대체] — 그룹·동적 그룹·서비스 주체 문장, 교차 버킷 접근 0 ----------
    # 문장 파싱·where 절 사실 추출·unknown 문장의 tf-text 대체 규칙은 머리 주석 "IAM(T010)" 항목이 계약이다. 주체 키는 "<kind> <name>"
    # (서비스 주체는 리전 접미를 뗀 'service objectstorage').
    $iamSubjectTfstate = 'group joshuatech-tfstate'; $iamSubjectS3Backup = 'group joshuatech-s3-backup'; $iamSubjectVerify = 'group joshuatech-verify'
    $iamSubjectNodeA = 'dynamic-group joshuatech-node-a'; $iamSubjectObjectStorage = 'service objectstorage'
    $knownSubjects = @($iamSubjectTfstate, $iamSubjectS3Backup, $iamSubjectVerify, $iamSubjectNodeA, $iamSubjectObjectStorage)
    # 버킷 접근 행렬(소진적) — 여기 없는 (버킷, 주체) 쌍은 iam-6 위반이다
    $bucketSubjects = @{
        $bucketTfstate        = @($iamSubjectTfstate)
        $bucketBackup         = @($iamSubjectS3Backup, $iamSubjectVerify, $iamSubjectObjectStorage)
        $bucketBackupPlatform = @($iamSubjectNodeA, $iamSubjectVerify, $iamSubjectObjectStorage)
    }

    # HCL 문자열 리터럴 스팬(선언 순서; start = 여는 따옴표 인덱스, end = 닫는 따옴표 다음 인덱스, value = 원문 그대로, 이스케이프 미해석) —
    # "${…}"/"%{…}" 템플릿 안의 따옴표·중괄호를 스택으로 추적한다(`${local.x["k"]}` 안전). Get-TfResourceBlocks가 전체 행 주석을 이미
    # 지운 블록 본문에 쓴다.
    function Get-HclStringSpans([string]$text) {
        $out = @(); $i = 0; $n = $text.Length
        while ($i -lt $n) {
            if ($text[$i] -ne '"') { $i++; continue }
            $start = $i + 1; $j = $start
            $stack = [System.Collections.Generic.List[string]]::new(); $stack.Add('str')
            while ($j -lt $n -and $stack.Count -gt 0) {
                $ch = $text[$j]; $top = $stack[$stack.Count - 1]
                if ($top -eq 'str') {
                    if ($ch -eq '\') { $j += 2; continue }
                    if (($ch -eq '$' -or $ch -eq '%') -and ($j + 1) -lt $n -and $text[$j + 1] -eq '{') { $stack.Add('tpl'); $j += 2; continue }
                    if ($ch -eq '"') { $stack.RemoveAt($stack.Count - 1); $j++; continue }
                }
                elseif ($ch -eq '"') { $stack.Add('str') }
                elseif ($ch -eq '{') { $stack.Add('tpl') }
                elseif ($ch -eq '}') { $stack.RemoveAt($stack.Count - 1) }
                $j++
            }
            $out += , @{ start = $i; end = [Math]::Min($j, $n); value = $text.Substring($start, [Math]::Max(0, $j - 1 - $start)) }
            $i = [Math]::Max($j, $i + 1)
        }
        return , $out
    }
    # 정책 블록의 `statements = [ … ]`가 순수 문자열 리터럴 목록일 때만 그 리터럴들(선언 순서)을 돌려준다 — 목록이 없거나(concat/for 식)
    # 문자열 외 원소·중첩 목록이 섞이면 $null(unknown 문장을 원문으로 해석할 수 없다 → 위반; 숨은 비리터럴 문장이 검사를 비껴가지 못한다).
    function Get-PolicyStatementLiterals([string]$body) {
        $m = [regex]::Match($body, 'statements\s*=\s*\[')
        if (-not $m.Success) { return $null }
        $byStart = @{}
        foreach ($sp in (Get-HclStringSpans $body)) { $byStart[[int]$sp.start] = $sp }
        $i = $m.Index + $m.Length; $depth = 1; $j = $i; $n = $body.Length; $inRegion = @()
        while ($j -lt $n -and $depth -gt 0) {
            if ($byStart.ContainsKey($j)) { $sp = $byStart[$j]; $inRegion += , $sp; $j = [int]$sp.end; continue }
            $ch = $body[$j]
            if ($ch -eq '[') { $depth++ } elseif ($ch -eq ']') { $depth-- }
            $j++
        }
        if ($depth -ne 0) { return $null }
        $residue = $body.Substring($i, $j - 1 - $i)
        foreach ($sp in @($inRegion | Sort-Object { [int]$_.start } -Descending)) { $residue = $residue.Remove([int]$sp.start - $i, [int]$sp.end - [int]$sp.start) }
        if ($residue -notmatch '^[\s,]*$') { return $null }
        return , @($inRegion | ForEach-Object { "$($_.value)" })
    }
    # `${expr}` 해석(unknown 문장의 tf-text 템플릿 전용) — 아래 두 경로뿐이고 그 밖은 전부 <expr> 마커다(fail closed):
    #   (1) <resource_type>.<label>.<attr> (local/var/data/each/count/path/terraform/module/self 접두 제외) → 그 리소스의 planned 스칼라 값
    #       (알려진 경우; 예 oci_identity_dynamic_group.node_a.name). unknown이면 마커 — iam-3의 target.key.id는 <oci_kms_key.<label>.id>
    #       마커를 이 스택의 키 라벨로 대조한다.
    #   (2) local.<name> | local.<name>.<key> | local.<name>["<key>"] → 이 디렉터리 .tf 원문 locals { … }의 평문 문자열 리터럴(맵이면 평문
    #       리터럴만의 한 단계 맵의 그 키; $tfLocals = Get-TfLocals). 리터럴이 아닌 local(식·참조·함수·목록·중첩 맵)·미선언·중복 선언·
    #       locals 블록 파싱 실패는 마커. plan 값을 역추적하는 휴리스틱("같은 참조를 단독으로 쓰는 다른 리소스 속성")은 쓰지 않는다 —
    #       전용 local + 템플릿 소비자(예 "${local.x}-platform")가 plan-config 괴리를 가리던 결함의 수정.
    #   (3) each.*·count.* 는 항상 마커(for_each/count 정책의 문장은 planned 값이 알려진 상태에서만 검사할 수 있다).
    function Resolve-Expr([string]$e) {
        $lm = [regex]::Match($e, '^local\.([A-Za-z_][A-Za-z0-9_-]*)(?:\.([A-Za-z_][A-Za-z0-9_-]*)|\["([^"\\]*)"\])?$')
        if ($lm.Success) {
            if ($null -ne $tfLocals -and -not $tfLocals.ContainsKey('*') -and $tfLocals.ContainsKey($lm.Groups[1].Value)) {
                $v = $tfLocals[$lm.Groups[1].Value]
                $key = if ($lm.Groups[2].Success) { $lm.Groups[2].Value } elseif ($lm.Groups[3].Success) { $lm.Groups[3].Value } else { $null }
                if ($null -eq $key) { if ($v -is [string]) { return $v } }
                elseif ($v -is [hashtable] -and $v.ContainsKey($key) -and $v[$key] -is [string]) { return $v[$key] }
            }
            return "<$e>"
        }
        $m = [regex]::Match($e, '^([a-z][a-z0-9_]*)\.([A-Za-z0-9_-]+)\.([a-z_]+)$')
        if ($m.Success -and -not (Test-InSet @('local', 'var', 'data', 'each', 'count', 'path', 'terraform', 'module', 'self') $m.Groups[1].Value)) {
            $pl = Get-PlannedFor ($m.Groups[1].Value + '.' + $m.Groups[2].Value); $pl = @($pl)
            if ($pl.Count -eq 1 -and $null -ne $pl[0].values) {
                $v = $pl[0].values.($m.Groups[3].Value)
                if ($v -is [string] -and $v -ne '') { return $v }
            }
        }
        return "<$e>"
    }
    function Resolve-StatementTemplate([string]$tpl) {
        return [regex]::Replace($tpl, '\$\{([^{}]*)\}', { param($m) Resolve-Expr $m.Groups[1].Value.Trim() })
    }
    # where 절 노드 파서: depth 0 = all|any {…} 또는 리프, depth 1(all 안) = any {…} 또는 리프, 그 밖의 중첩·형태는 err(fail closed).
    # 리프는 `key = 'v'` | `key != 'v'`(값은 작은따옴표)만.
    function Parse-WhereNode([string]$w, [int]$depth) {
        $w = $w.Trim()
        $g = [regex]::Match($w, '(?is)^(all|any)\s*\{(.*)\}$')
        if ($g.Success) {
            $op = $g.Groups[1].Value.ToLowerInvariant()
            if ($depth -ge 2 -or ($depth -eq 1 -and $op -ne 'any')) { return @{ op = 'err'; err = "'$op {...}' nested at depth $depth (only all {..., any {...}} is accepted)" } }
            $parts = @(); $cur = ''; $d = 0; $q = $false
            foreach ($ch in $g.Groups[2].Value.ToCharArray()) {
                if ($ch -eq "'") { $q = -not $q }
                elseif (-not $q -and $ch -eq '{') { $d++ }
                elseif (-not $q -and $ch -eq '}') { $d-- }
                if ($ch -eq ',' -and $d -eq 0 -and -not $q) { $parts += $cur; $cur = '' } else { $cur += $ch }
            }
            $parts += $cur
            $kids = @()
            foreach ($p in $parts) {
                if ($p.Trim() -eq '') { return @{ op = 'err'; err = "empty condition inside $op {}" } }
                $k = Parse-WhereNode $p ($depth + 1)
                if ($k.op -eq 'err') { return $k }
                $kids += , $k
            }
            return @{ op = $op; kids = $kids }
        }
        $l = [regex]::Match($w, "^([A-Za-z][A-Za-z0-9_.]*)\s*(=|!=)\s*'([^']*)'$")
        if ($l.Success) { return @{ op = 'leaf'; key = $l.Groups[1].Value.ToLowerInvariant(); cmp = $l.Groups[2].Value; val = $l.Groups[3].Value } }
        return @{ op = 'err'; err = "unparseable condition '$w'" }
    }
    # 리프 평면화 — 각 리프에 직접 감싼 결합자(under: all|any|single)를 붙인다
    function Get-WhereLeaves($node, [string]$under) {
        $out = @()
        if ($node.op -eq 'leaf') { $out += , @{ key = $node.key; cmp = $node.cmp; val = $node.val; under = $under } }
        else { foreach ($k in $node.kids) { $sub = Get-WhereLeaves $k $node.op; $out += @($sub) } }
        return , $out
    }
    # 문장 파서 → 해시(kind, name, verb, resource, scope, buckets/permEq/permNe/keyIds/targetEq, unsound, err). 파싱 불가면 err(fail closed).
    function Parse-Statement([string]$s) {
        $r = @{ text = $s; kind = ''; name = ''; verb = ''; resource = ''; scope = ''; buckets = @(); permEq = @(); permNe = @(); keyIds = @(); targetEq = 0; unsound = @(); err = '' }
        if ($s -match '(?i)^\s*allow\s+any-(user|group)\b') { $r.kind = 'any-' + $Matches[1].ToLowerInvariant(); $r.err = "subject $($r.kind) is forbidden"; return $r }
        $m = [regex]::Match($s, "(?i)^\s*allow\s+(group|dynamic-group|service)\s+(\S+)\s+to\s+(inspect|read|use|manage)\s+(\S+)\s+in\s+(tenancy|compartment\s+(?:id\s+)?\S+)(?:\s+where\s+(.+?))?\s*$")
        if (-not $m.Success) { $r.err = 'does not parse as allow <group|dynamic-group|service> <name> to <inspect|read|use|manage> <resource> in <tenancy|compartment ...> [where ...]'; return $r }
        $r.kind = $m.Groups[1].Value.ToLowerInvariant(); $r.name = $m.Groups[2].Value; $r.verb = $m.Groups[3].Value.ToLowerInvariant()
        $r.resource = $m.Groups[4].Value.ToLowerInvariant(); $r.scope = $m.Groups[5].Value
        if ($m.Groups[6].Success) {
            $node = Parse-WhereNode $m.Groups[6].Value 0
            if ($node.op -eq 'err') { $r.err = "where clause: $($node.err)"; return $r }
            $leaves = Get-WhereLeaves $node 'single'; $leaves = @($leaves)   # comma 래퍼 반환 — @(호출) 직접 감싸기 금지(헬퍼 주석)
            # 모순 all{}: all 바로 아래 '=' 리프가 고정한 키(perm = A)가 같은 all 안(직속 리프든 안쪽 any{} 리프든)에 다시 나오면
            # (perm = B / perm != A / any {perm = …}) 문장은 아무 요청도 만족시키지 못하거나 뜻이 흐려진다 — 겉으로는 검사 문장이
            # 갖춰진 듯 보이므로 unsound(소비 단언 iam-3/iam-5/iam-6 FAIL). 중첩 깊이가 1이라 all{}은 루트 하나뿐이다.
            $fixedKeys = @{}
            foreach ($leaf in $leaves) { if ($leaf.under -eq 'all' -and $leaf.cmp -eq '=') { $fixedKeys[$leaf.key] = $true } }
            foreach ($k in @($fixedKeys.Keys)) {
                $hits = @($leaves | Where-Object { $_.key -eq $k })
                if ($hits.Count -gt 1) { $r.unsound += "all {} fixes '$k' with '=' and tests it again ($(@($hits | ForEach-Object { "$($_.under):$($_.cmp) '$($_.val)'" }) -join ', ')) -- contradictory or redundant, grants nothing reliable" }
            }
            foreach ($leaf in $leaves) {
                if ($leaf.under -eq 'any' -and -not ($leaf.key -eq 'target.bucket.name' -and $leaf.cmp -eq '=')) { $r.unsound += "any {} contains '$($leaf.key) $($leaf.cmp)' (OR widens the grant)" }
                switch ($leaf.key) {
                    'target.bucket.name' { if ($leaf.cmp -eq '=') { $r.buckets += $leaf.val } else { $r.unsound += "target.bucket.name != '$($leaf.val)' (negated bucket = every other bucket)" } }
                    'request.permission' { if ($leaf.cmp -eq '=') { $r.permEq += $leaf.val } else { $r.permNe += $leaf.val } }
                    'target.key.id' { if ($leaf.cmp -eq '=') { $r.keyIds += $leaf.val } else { $r.unsound += 'target.key.id != (negated key = every other key)' } }
                }
                if ($leaf.key -like 'target.*' -and $leaf.cmp -eq '=') { $r.targetEq++ }
            }
        }
        return $r
    }
    function Get-SubjectKey($st) {
        if ($st.kind -eq 'service' -and $st.name -match '^objectstorage(-[a-z0-9-]+)?$') { return $iamSubjectObjectStorage }
        return "$($st.kind) $($st.name)"
    }

    # 모든 정책의 문장 해석 — planned 값이 알려진 문장은 그대로, unknown(null/키 없음)이면 같은 정책 블록의 tf-text statements 리터럴 목록
    # (같은 인덱스; 순수 문자열 리터럴 목록일 때만)을 Resolve-StatementTemplate로 해석한다. 해석 불가는 $stmtErrors(iam-6 위반).
    $stmts = @(); $stmtErrors = @()
    $tfLocals = Get-TfLocals $ociDir   # Resolve-Expr 경로 (2)의 유일한 출처
    $usedTfText = $false
    if ($script:planJson) {
        $policyBlocks = Get-TfResourceBlocks $ociDir 'oci_identity_policy'
        foreach ($p in (Get-Planned 'oci_identity_policy')) {
            $label = "$($p.name)"
            $known = @()
            if ($p.values -and (@($p.values.PSObject.Properties.Name) -contains 'statements') -and $null -ne $p.values.statements) { $known = @($p.values.statements) }
            $tpls = $null   # $null = 원문에 순수 리터럴 목록이 없다(블록 없음·중복·concat/for 식·비문자열 원소)
            $blocksFor = @($policyBlocks | Where-Object { [string]::Equals("$($_.name)", $label, [StringComparison]::Ordinal) })
            if ($blocksFor.Count -eq 1) { $tpls = Get-PolicyStatementLiterals "$($blocksFor[0].body)"; if ($null -ne $tpls) { $tpls = @($tpls) } }
            $count = $known.Count
            if ($count -eq 0) {
                if ($null -eq $tpls -or $tpls.Count -eq 0) { $stmtErrors += "$($p.address): statements unknown at plan time and its .tf block has no pure string-literal statements list (blocks=$($blocksFor.Count); concat/for or non-literal element?) -- cannot verify"; continue }
                $count = $tpls.Count
            }
            for ($si = 0; $si -lt $count; $si++) {
                $text = $null; $src = 'plan'
                if ($si -lt $known.Count -and $null -ne $known[$si] -and "$($known[$si])" -ne '') { $text = "$($known[$si])" }
                elseif ($null -ne $tpls -and $si -lt $tpls.Count) { $text = Resolve-StatementTemplate $tpls[$si]; $src = 'tf-text'; $usedTfText = $true }
                if ($null -eq $text) { $stmtErrors += "$($p.address)[$si]: statement unknown at plan time and no literal at that index in its .tf block (pure literal list required)"; continue }
                $st = Parse-Statement $text
                $st.policy = "$($p.address)"; $st.index = $si; $st.src = $src
                $stmts += , $st
            }
        }
        # tf-text 대체를 썼는데 local.*가 오염(heredoc/블록 주석/파싱 실패)돼 있으면 사유를 iam-6에 드러낸다(마커 FAIL의 원인 설명).
        if ($usedTfText -and $tfLocals.ContainsKey('*')) { $stmtErrors += "tf-text statements cannot resolve local.*: $($tfLocals['*'])" }
    }

    # 서비스 사용자 그룹 문장 공통 검사 — 자원은 objects(manage|use|read|inspect)·buckets(read|inspect)만, 버킷 집합 == {$bucket} 정확히
    function Test-SvcGroupStatements([string]$subject, [string]$bucket) {
        $st = @($stmts | Where-Object { [string]::Equals((Get-SubjectKey $_), $subject, [StringComparison]::Ordinal) })
        $bad = @()
        foreach ($s in $st) {
            if ($s.err) { $bad += "$($s.err): $($s.text)"; continue }
            $vr = "$($s.verb) $($s.resource)"
            if ($vr -notmatch '^(manage|use|read|inspect) objects$' -and $vr -notmatch '^(read|inspect) buckets$') { $bad += "'$vr' outside {manage|use|read|inspect objects, read|inspect buckets}: $($s.text)" }
            if ($s.unsound.Count -gt 0) { $bad += "unsound where ($($s.unsound -join '; ')): $($s.text)" }
            $bs = @($s.buckets | Sort-Object -Unique)
            if ($bs.Count -ne 1 -or -not [string]::Equals("$($bs[0])", $bucket, [StringComparison]::Ordinal)) { $bad += "target.bucket.name set [$($bs -join ', ')] != {$bucket}: $($s.text)" }
        }
        return @{ n = $st.Count; bad = $bad }
    }
    PlanAssert 'iam-1: group joshuatech-tfstate (svc-tfstate) statements: >= 1, objects/buckets verbs only, target.bucket.name = joshuatech-tfstate exactly (no backup bucket, no unconditioned grant)' {
        $r = Test-SvcGroupStatements $iamSubjectTfstate $bucketTfstate
        , @(($r.n -ge 1 -and $r.bad.Count -eq 0), "statements=$($r.n); bad: $($r.bad -join ' | ')")
    }
    PlanAssert 'iam-2: group joshuatech-s3-backup (svc-s3-backup) statements: >= 1, objects/buckets verbs only, target.bucket.name = joshuatech-backup exactly (not -platform, not tfstate, no unconditioned grant)' {
        $r = Test-SvcGroupStatements $iamSubjectS3Backup $bucketBackup
        , @(($r.n -ge 1 -and $r.bad.Count -eq 0), "statements=$($r.n); bad: $($r.bad -join ' | ')")
    }
    PlanAssert 'iam-3: dynamic-group statements: subject joshuatech-node-a only; forms = use keys where target.key.id = <this stack KMS key> (>= 1) + manage objects where all {target.bucket.name = joshuatech-backup-platform, request.permission = OBJECT_CREATE|OBJECT_INSPECT} (both perms present, nothing else, no !=)' {
        $st = @($stmts | Where-Object { $_.kind -eq 'dynamic-group' })
        $kmsIds = @((Get-Planned 'oci_kms_key') | ForEach-Object { "$($_.values.id)" } | Where-Object { $_ -ne '' })
        $kmsLabels = @((Get-Config 'oci_kms_key') | ForEach-Object { "$($_.name)" })
        $bad = @(); $perms = @(); $keyStmts = 0
        foreach ($s in $st) {
            if ($s.err) { $bad += "$($s.err): $($s.text)"; continue }
            if (-not [string]::Equals("$($s.name)", 'joshuatech-node-a', [StringComparison]::Ordinal)) { $bad += "dynamic-group '$($s.name)' is not joshuatech-node-a: $($s.text)"; continue }
            if ($s.unsound.Count -gt 0) { $bad += "unsound where ($($s.unsound -join '; ')): $($s.text)" }
            if ($s.permNe.Count -gt 0) { $bad += "request.permission != (negation widens the grant): $($s.text)" }
            $vr = "$($s.verb) $($s.resource)"
            if ($vr -eq 'use keys') {
                $keyStmts++
                if ($s.buckets.Count -gt 0 -or $s.keyIds.Count -ne 1) { $bad += "use keys must carry exactly one target.key.id = condition and no bucket condition: $($s.text)"; continue }
                $kid = "$($s.keyIds[0])"
                $mk = [regex]::Match($kid, '^<oci_kms_key\.([A-Za-z0-9_-]+)\.id>$')
                $okKey = if ($mk.Success) { Test-InSet $kmsLabels $mk.Groups[1].Value } else { Test-InSet $kmsIds $kid }
                if (-not $okKey) { $bad += "target.key.id '$kid' is not a KMS key of this stack (planned ids [$($kmsIds -join ',')], config labels [$($kmsLabels -join ',')]): $($s.text)" }
            }
            elseif ($vr -eq 'manage objects') {
                $bs = @($s.buckets | Sort-Object -Unique)
                if ($bs.Count -ne 1 -or -not [string]::Equals("$($bs[0])", $bucketBackupPlatform, [StringComparison]::Ordinal)) { $bad += "target.bucket.name set [$($bs -join ', ')] != {$bucketBackupPlatform}: $($s.text)" }
                if ($s.permEq.Count -eq 0) { $bad += "no request.permission = restriction (unrestricted manage objects): $($s.text)" }
                foreach ($pm in $s.permEq) { $perms += $pm; if (-not (Test-InSet @('OBJECT_CREATE', 'OBJECT_INSPECT') $pm)) { $bad += "permission '$pm' not allowed (only OBJECT_CREATE, OBJECT_INSPECT): $($s.text)" } }
            }
            else { $bad += "'$vr' is not an allowed dynamic-group form (use keys | manage objects): $($s.text)" }
        }
        $ok = ($st.Count -ge 1 -and $bad.Count -eq 0 -and $keyStmts -ge 1 -and (Test-InSet $perms 'OBJECT_CREATE') -and (Test-InSet $perms 'OBJECT_INSPECT'))
        , @($ok, "statements=$($st.Count) (use keys=$keyStmts; sources=[$(@($st | ForEach-Object { "$($_.src)" } | Sort-Object -Unique) -join ',')]); perms=[$($perms -join ',')]; bad: $($bad -join ' | ')")
    }
    PlanAssert 'iam-4: group joshuatech-verify (svc-verify) statements: verbs inspect|read only (manage/use = 0), resources objects|usage-reports|usage-budgets|instance-family only, objects scoped to exactly the two backup buckets (no tfstate)' {
        $st = @($stmts | Where-Object { [string]::Equals((Get-SubjectKey $_), $iamSubjectVerify, [StringComparison]::Ordinal) })
        $bad = @(); $seenBuckets = @()
        foreach ($s in $st) {
            if ($s.err) { $bad += "$($s.err): $($s.text)"; continue }
            if ($s.verb -ne 'inspect' -and $s.verb -ne 'read') { $bad += "verb '$($s.verb)' (want inspect|read; manage/use = 0): $($s.text)"; continue }
            if (-not (Test-InSet @('objects', 'usage-reports', 'usage-budgets', 'instance-family') $s.resource)) { $bad += "resource '$($s.resource)' outside {objects, usage-reports, usage-budgets, instance-family}: $($s.text)" }
            if ($s.unsound.Count -gt 0) { $bad += "unsound where ($($s.unsound -join '; ')): $($s.text)" }
            if ($s.resource -eq 'objects') {
                if ($s.buckets.Count -eq 0) { $bad += "objects grant without target.bucket.name (every bucket): $($s.text)" }
                foreach ($b in $s.buckets) { $seenBuckets += $b; if (-not (Test-InSet $lcBuckets $b)) { $bad += "bucket '$b' outside {$($lcBuckets -join ', ')}: $($s.text)" } }
            }
        }
        $cover = @($lcBuckets | Where-Object { Test-InSet $seenBuckets $_ })
        , @(($st.Count -ge 1 -and $bad.Count -eq 0 -and $cover.Count -eq $lcBuckets.Count), "statements=$($st.Count); objects buckets=[$(@($seenBuckets | Sort-Object -Unique) -join ', ')] (want both $($lcBuckets -join ' + ')); bad: $($bad -join ' | ')")
    }
    PlanAssert "iam-5: Object Storage service principal statements (service objectstorage[-region]): objects|object-family on the two backup buckets only, and each of joshuatech-backup + joshuatech-backup-platform has a statement carrying request.permission = 'OBJECT_VERSION_DELETE' (= form, not !=; the VD-6 half) -- declaration only, actual expiry = VD-6 after apply" {
        $st = @($stmts | Where-Object { $_.kind -eq 'service' })
        $bad = @(); $ovd = @{}
        foreach ($s in $st) {
            if ($s.err) { $bad += "$($s.err): $($s.text)"; continue }
            if ($s.name -notmatch '^objectstorage(-[a-z0-9-]+)?$') { $bad += "service subject '$($s.name)' is not objectstorage[-region]: $($s.text)"; continue }
            if ($s.resource -ne 'objects' -and $s.resource -ne 'object-family') { $bad += "resource '$($s.resource)' (want objects|object-family): $($s.text)" }
            if ($s.unsound.Count -gt 0) { $bad += "unsound where ($($s.unsound -join '; ')): $($s.text)" }
            if ($s.buckets.Count -eq 0) { $bad += "no target.bucket.name condition (every bucket incl. tfstate): $($s.text)" }
            foreach ($b in $s.buckets) {
                if (-not (Test-InSet $lcBuckets $b)) { $bad += "bucket '$b' outside {$($lcBuckets -join ', ')}: $($s.text)" }
                elseif (Test-InSet $s.permEq 'OBJECT_VERSION_DELETE') { $ovd[$b] = $true }
            }
        }
        $missing = @($lcBuckets | Where-Object { -not $ovd.ContainsKey($_) })
        , @(($st.Count -ge 1 -and $bad.Count -eq 0 -and $missing.Count -eq 0), "statements=$($st.Count); request.permission = 'OBJECT_VERSION_DELETE' statement missing for: [$($missing -join ', ')]; bad: $($bad -join ' | ')")
    }
    PlanAssert 'iam-6: bucket access matrix is exhaustive -- every statement parses (no any-user), subject in the 5 known subjects, every manage/use carries a target.* = condition, every bucket named is one of the 3 buckets and its subject is on that bucket allowlist' {
        $bad = @($stmtErrors)
        foreach ($s in $stmts) {
            if ($s.err) { $bad += "$($s.err): $($s.text)"; continue }
            $subj = Get-SubjectKey $s
            if (-not (Test-InSet $knownSubjects $subj)) { $bad += "subject '$subj' is not a known subject [$($knownSubjects -join ', ')]: $($s.text)"; continue }
            if (($s.verb -eq 'manage' -or $s.verb -eq 'use') -and $s.targetEq -eq 0) { $bad += "unconditioned $($s.verb) in $($s.scope) (no target.* = condition): $($s.text)" }
            if ($s.unsound.Count -gt 0) { $bad += "unsound where ($($s.unsound -join '; ')): $($s.text)" }
            foreach ($b in $s.buckets) {
                if (-not (Test-InSet $bucketNames $b)) { $bad += "unknown bucket '$b': $($s.text)" }
                elseif (-not (Test-InSet $bucketSubjects[$b] $subj)) { $bad += "cross-bucket: '$subj' is not on the allowlist of '$b' [$($bucketSubjects[$b] -join ', ')]: $($s.text)" }
            }
        }
        $pols = Get-Planned 'oci_identity_policy'; $pols = @($pols)
        , @(($stmts.Count -ge 1 -and $bad.Count -eq 0), "statements=$($stmts.Count) across $($pols.Count) policies; bad: $($bad -join ' | ')")
    }
    # 사용자→그룹 가입은 설계상 콘솔 단계다(iam.tf 머리 주석) — tofu가 membership을 선언하면 위반. 평면 루트 모듈 계약도 여기서 잠근다:
    # 이 스위트는 root_module만 순회하므로 자식 모듈(planned child_modules)이나 모듈 호출(configuration module_calls)이 생기면 그 안의
    # 리소스가 검사를 비껴간다 → 존재 자체를 FAIL로 본다.
    PlanAssert 'iam-7: no oci_identity_user_group_membership resource (user -> group membership is a console step) and the plan is a flat root module (planned_values.root_module.child_modules and configuration.root_module.module_calls absent/empty)' {
        $j = $script:planJson
        if (-not ($j.planned_values -and $j.planned_values.root_module)) { return , @($false, 'planned_values.root_module missing (fail closed)') }
        $mem = Get-Planned 'oci_identity_user_group_membership'; $mem = @($mem)
        $rm = $j.planned_values.root_module
        $cm = 0; if ((@($rm.PSObject.Properties.Name) -contains 'child_modules') -and $null -ne $rm.child_modules) { $cm = @($rm.child_modules).Count }
        $mc = 0
        if ($j.configuration -and $j.configuration.root_module) {
            $cr = $j.configuration.root_module
            if ((@($cr.PSObject.Properties.Name) -contains 'module_calls') -and $null -ne $cr.module_calls) { $mc = @($cr.module_calls.PSObject.Properties).Count }
        }
        , @(($mem.Count -eq 0 -and $cm -eq 0 -and $mc -eq 0), "membership resources=$($mem.Count) [$(@($mem | ForEach-Object { "$($_.address)" }) -join ', ')] (want 0); planned child_modules=$cm (want 0); configuration module_calls=$mc (want 0)")
    }

    # ---------- 7. 동적 그룹 [plan] — 이름 예외: joshuatech-node-a ----------
    PlanAssert 'dg-1: dynamic group joshuatech-node-a exists (exactly 1)' {
        $dg = @((Get-Planned 'oci_identity_dynamic_group') | Where-Object { [string]::Equals("$($_.values.name)", 'joshuatech-node-a', [StringComparison]::Ordinal) })
        , @(($dg.Count -eq 1), "matching dynamic groups=$($dg.Count)")
    }
    PlanAssert 'dg-2: joshuatech-node-a matching rule contains only the node A instance (no node B)' {
        $dg = @((Get-Planned 'oci_identity_dynamic_group') | Where-Object { [string]::Equals("$($_.values.name)", 'joshuatech-node-a', [StringComparison]::Ordinal) })
        if ($dg.Count -ne 1) { return , @($false, "matching dynamic groups=$($dg.Count)") }
        $rule = "$($dg[0].values.matching_rule)"
        if ($rule -match 'ocid1\.instance\.') {
            # 리터럴 OCID 경로: 인스턴스 OCID가 정확히 1개
            $n = [regex]::Matches($rule, 'ocid1\.instance\.').Count
            return , @(($n -eq 1), "literal rule has $n instance OCIDs: $rule")
        }
        # 참조 경로: configuration의 matching_rule 참조가 노드 A 인스턴스 1개뿐이어야 한다
        $cfg = @((Get-Config 'oci_identity_dynamic_group') | Where-Object { "$($_.address)" -eq "$($dg[0].address)" })
        if ($cfg.Count -ne 1) { return , @($false, "config resource for $($dg[0].address) not found") }
        $labels = @{}
        foreach ($r in (Get-Refs $cfg[0].expressions.matching_rule)) {
            $m = [regex]::Match($r, '^oci_core_instance\.([A-Za-z0-9_-]+)')
            if ($m.Success) { $labels[$m.Groups[1].Value] = $true }
        }
        $ls = @($labels.Keys)
        $ok = ($ls.Count -eq 1 -and $ls[0] -match '(?i)node[-_]?a' -and -not ($ls[0] -match '(?i)node[-_]?b'))
        , @($ok, "instance references in matching_rule: [$($ls -join ', ')]")
    }

    # ---------- 8. KMS [plan + tf-text] — SOFTWARE + AES-256, 회전 off, DEFAULT 볼트, 이름 예외 joshuatech-key·joshuatech-vault ----------
    PlanAssert 'kms-1: every oci_kms_key is protection_mode SOFTWARE + key_shape AES/32 (AES-256) + is_auto_rotation_enabled = false (explicit); exactly one key is display_name joshuatech-key' {
        $ks = Get-Planned 'oci_kms_key'
        $bad = @(); $named = 0
        foreach ($k in $ks) {
            $v = $k.values
            if ([string]::Equals("$($v.display_name)", 'joshuatech-key', [StringComparison]::Ordinal)) { $named++ }
            if (-not [string]::Equals("$($v.protection_mode)", 'SOFTWARE', [StringComparison]::Ordinal)) { $bad += "$($k.address): protection_mode=$($v.protection_mode) (want SOFTWARE)" }
            $shape = $null; try { $shape = $v.key_shape[0] } catch { $shape = $null }
            $shapeTxt = if ($null -eq $shape) { 'n/a' } else { "$($shape.algorithm)/$($shape.length)" }
            if ($null -eq $shape -or -not [string]::Equals("$($shape.algorithm)", 'AES', [StringComparison]::Ordinal) -or "$($shape.length)" -ne '32') { $bad += "$($k.address): key_shape=$shapeTxt (want AES/32)" }
            if ($v.is_auto_rotation_enabled -ne $false) { $bad += "$($k.address): is_auto_rotation_enabled=$($v.is_auto_rotation_enabled) (want explicit false)" }
        }
        , @(($ks.Count -ge 1 -and $bad.Count -eq 0 -and $named -eq 1), "keys=$($ks.Count); display_name joshuatech-key=$named (want 1); bad: $($bad -join ' | ')")
    }
    Test-Group 'kms-2' {
        $blocks = @()
        foreach ($t in @('oci_kms_key', 'oci_kms_vault')) { $bl = Get-TfResourceBlocks $ociDir $t; $blocks += @($bl | ForEach-Object { $_.type = $t; $_ }) }
        $bad = @($blocks | Where-Object { $_.body -notmatch 'prevent_destroy\s*=\s*true' } | ForEach-Object { "$($_.file):$($_.type).$($_.name)" })
        $nKey = @($blocks | Where-Object { $_.type -eq 'oci_kms_key' }).Count
        Assert 'kms-2: every oci_kms_key AND oci_kms_vault block declares lifecycle prevent_destroy = true [tf-text] (>= 1 key block)' ($nKey -ge 1 -and $bad.Count -eq 0) "key blocks=$nKey, all blocks=$($blocks.Count); missing: $($bad -join ', ')"
    }
    PlanAssert 'kms-3: exactly one oci_kms_vault, vault_type DEFAULT, display_name joshuatech-vault' {
        $vs = Get-Planned 'oci_kms_vault'
        $ok = ($vs.Count -eq 1 -and [string]::Equals("$($vs[0].values.vault_type)", 'DEFAULT', [StringComparison]::Ordinal) -and [string]::Equals("$($vs[0].values.display_name)", 'joshuatech-vault', [StringComparison]::Ordinal))
        , @($ok, "vaults=$($vs.Count): $(@($vs | ForEach-Object { "$($_.address) type=$($_.values.vault_type) name=$($_.values.display_name)" }) -join ', ')")
    }

    # ---------- 9. Object Storage lifecycle [plan] — previous-object-versions DELETE 60일 + 현재 버전 규칙은 접두사 필수 ----------
    function Resolve-LcBucket($p) {
        $b = $null; try { $b = $p.values.bucket } catch { $b = $null }
        if ($b) { return "$b" }
        $cfg = @((Get-Config 'oci_objectstorage_object_lifecycle_policy') | Where-Object { "$($_.address)" -eq "$($p.address)" })
        if ($cfg.Count -eq 1) {
            foreach ($r in (Get-Refs $cfg[0].expressions.bucket)) {
                $m = [regex]::Match($r, '^(oci_objectstorage_bucket\.[A-Za-z0-9_-]+)')
                if ($m.Success) {
                    $bp = @((Get-Planned 'oci_objectstorage_bucket') | Where-Object { "$($_.address)" -eq $m.Groups[1].Value })
                    if ($bp.Count -eq 1) { return "$($bp[0].values.name)" }
                }
            }
        }
        return $null
    }
    for ($li = 0; $li -lt $lcBuckets.Count; $li++) {
        $lb = $lcBuckets[$li]
        PlanAssert "lc-$($li + 1): bucket '$lb' has an enabled previous-object-versions DELETE 60 DAYS rule, and every current-version rule (target = objects) on it carries >= 1 inclusion prefix (declaration only; actual deletion = VD-6)" {
            $found = $false; $seen = @(); $bad = @()
            foreach ($p in (Get-Planned 'oci_objectstorage_object_lifecycle_policy')) {
                if (-not [string]::Equals("$(Resolve-LcBucket $p)", $lb, [StringComparison]::Ordinal)) { continue }
                $rules = @(); if ($p.values -and $p.values.rules) { $rules = @($p.values.rules) }
                foreach ($r in $rules) {
                    $seen += "target=$($r.target) action=$($r.action) $($r.time_amount) $($r.time_unit) enabled=$($r.is_enabled)"
                    if ("$($r.target)" -eq 'previous-object-versions' -and "$($r.action)" -match '(?i)^DELETE$' -and "$($r.time_amount)" -eq '60' -and "$($r.time_unit)" -match '(?i)^DAYS$' -and $r.is_enabled -ne $false) { $found = $true }
                    if ("$($r.target)" -eq 'objects') {
                        # 현재 버전 규칙은 접두사 필수 — 접두사 없는 objects DELETE는 버킷의 모든 현재 객체를 만료시킨다(백업 전멸 경로)
                        $prefixes = @(); try { $prefixes = @($r.object_name_filter[0].inclusion_prefixes | Where-Object { "$_" -ne '' }) } catch { $prefixes = @() }
                        if ($prefixes.Count -eq 0) { $bad += "rule '$($r.name)' targets current objects ($($r.action) $($r.time_amount) $($r.time_unit)) with no inclusion prefix" }
                    }
                }
            }
            , @(($found -and $bad.Count -eq 0), "previous-object-versions DELETE 60 DAYS enabled found=$found; rules seen: $($seen -join ' | '); bad: $($bad -join ' | ')")
        }
    }

    # ---------- 9b. 예산 [plan] — T010 문면: 월 35 MONTHLY 예산 1 + 알림 규칙 4(ACTUAL 10/50/100 % · FORECAST 100 %, PERCENTAGE) ----------
    PlanAssert 'budget-1: exactly one oci_budget_budget (amount 35, reset_period MONTHLY) and exactly 4 oci_budget_alert_rule referencing it whose (type, threshold) multiset is {ACTUAL 10, ACTUAL 50, ACTUAL 100, FORECAST 100}, every threshold_type PERCENTAGE' {
        $bad = @()
        $bs = Get-Planned 'oci_budget_budget'; $bs = @($bs)
        if ($bs.Count -ne 1) { $bad += "budget resources=$($bs.Count) (want exactly 1)" }
        else {
            $v = $bs[0].values; $keys = @(); if ($v) { $keys = @($v.PSObject.Properties.Name) }
            foreach ($k in @('amount', 'reset_period')) { if (-not ($keys -contains $k) -or $null -eq $v.$k) { $bad += "$($bs[0].address): '$k' missing/unknown at plan time (fail closed)" } }
            if (-not [string]::Equals("$($v.amount)", '35', [StringComparison]::Ordinal)) { $bad += "$($bs[0].address): amount=$($v.amount) (want 35)" }
            if (-not [string]::Equals("$($v.reset_period)", 'MONTHLY', [StringComparison]::Ordinal)) { $bad += "$($bs[0].address): reset_period=$($v.reset_period) (want MONTHLY)" }
        }
        $rules = Get-Planned 'oci_budget_alert_rule'; $rules = @($rules)
        $seen = @()
        foreach ($r in $rules) {
            $v = $r.values; $keys = @(); if ($v) { $keys = @($v.PSObject.Properties.Name) }
            $missing = @(@('type', 'threshold', 'threshold_type') | Where-Object { -not ($keys -contains $_) -or $null -eq $v.$_ })
            if ($missing.Count -gt 0) { $bad += "$($r.address): [$($missing -join ', ')] missing/unknown at plan time (fail closed)"; continue }
            if (-not [string]::Equals("$($v.threshold_type)", 'PERCENTAGE', [StringComparison]::Ordinal)) { $bad += "$($r.address): threshold_type=$($v.threshold_type) (want PERCENTAGE)" }
            $seen += "$($v.type) $($v.threshold)"
        }
        $want = @('ACTUAL 10', 'ACTUAL 50', 'ACTUAL 100', 'FORECAST 100')
        $seenSorted = @($seen | Sort-Object); $wantSorted = @($want | Sort-Object)
        if ($rules.Count -ne 4 -or -not [string]::Equals(($seenSorted -join '|'), ($wantSorted -join '|'), [StringComparison]::Ordinal)) { $bad += "alert rules=$($rules.Count) with (type threshold) [$($seenSorted -join ', ')] != exactly [$($wantSorted -join ', ')]" }
        # 규칙의 budget_id는 이 스택의 예산 리소스를 직접 참조해야 한다(리터럴 OCID로 다른 예산에 매달린 규칙은 위 개수를 채워도 무의미)
        foreach ($c in (Get-Config 'oci_budget_alert_rule')) {
            $refs = Get-Refs $c.expressions.budget_id; $refs = @($refs)
            if (@($refs | Where-Object { $_ -match '^oci_budget_budget\.' }).Count -eq 0) { $bad += "$($c.address): budget_id does not reference oci_budget_budget.* (refs [$($refs -join ', ')])" }
        }
        , @(($bad.Count -eq 0), "budgets=$($bs.Count); alert rules=$($rules.Count) [$($seen -join ', ')]; bad: $($bad -join ' | ')")
    }

    # ---------- 10. Cloudflare Access [tf-text] — 정책 전부 session_duration 명시 ----------
    Test-Group 'access-1' {
        # 양측 무조건 검사: application 블록 1개 이상 필수(fail closed), application·policy 모든 블록이 session_duration 명시
        $apps = Get-TfResourceBlocks $cfDir 'cloudflare_zero_trust_access_application'
        $pols = Get-TfResourceBlocks $cfDir 'cloudflare_zero_trust_access_policy'
        $bad = @(@($apps) + @($pols) | Where-Object { $_.body -notmatch 'session_duration\s*=' } | ForEach-Object { "$($_.file):$($_.name)" })
        Assert 'access-1: >=1 Access application block; every application AND policy block sets session_duration [tf-text]' ($apps.Count -ge 1 -and $bad.Count -eq 0) "app blocks=$($apps.Count), policy blocks=$($pols.Count); missing session_duration: $($bad -join ', ')"
    }

    # ---------- 10b. Cloudflare 신원·자격 변수 [tf-text] — default 없음(값은 TF_VAR_* 로만) ----------
    # 2026-09-07 사고: operator_email 에 기본값이 있어 TF_VAR_operator_email 없는 셸의 apply 가 admin-github·admin-github-ssh 의
    # include 이메일을 T011 값(GitHub 기본 이메일)에서 기본값으로 조용히 바꿨다(운영자 잠금 위험). validate 는 기본값 유무를 보지
    # 않으므로 원문에서 세 변수 블록의 `default` 부재를 고정한다. 블록이 없거나 중복이어도 FAIL(fail closed).
    Test-Group 'cf-vars-1' {
        $want = @('operator_email', 'github_oauth_client_id', 'github_oauth_client_secret')
        $vars = Get-TfVariableBlocks $cfDir
        $bad = @()
        foreach ($n in $want) {
            $hits = @(@($vars) | Where-Object { [string]::Equals("$($_.name)", $n, [StringComparison]::Ordinal) })
            if ($hits.Count -ne 1) { $bad += "variable '$n': blocks=$($hits.Count) (want exactly 1)"; continue }
            if ($hits[0].body -match '(?m)^\s*default\s*=') { $bad += "variable '$n' ($($hits[0].file)) declares a default" }
        }
        Assert 'cf-vars-1: infra/cloudflare variable blocks operator_email, github_oauth_client_id, github_oauth_client_secret each exist exactly once and declare no default (identity/credential values come only from TF_VAR_*) [tf-text]' ($bad.Count -eq 0) "variable blocks=$(@($vars).Count); bad: $($bad -join ' | ')"
    }

    # ---------- 11. cloudflared 터널 ingress [tf-text] — 계약 hostnames-and-access.md §호스트 표(ssh-a·ssh-b·k8s) ----------
    # k8s origin 포트가 443인 것이 핵심이다(T039 리뷰 J2): `default` ns의 Service `kubernetes`는 port 443 → targetPort 6443이고,
    # cloudflared의 tcp origin은 주어진 host:port로 그대로 dial하므로 6443을 적으면 서비스 포트가 없어 연결이 실패한다.
    # NetworkPolicy `allow-kube-api`(노드 A/32:6443)와도 정합이다 — ClusterIP DNAT가 filter 평가보다 먼저라 목적지는 이미 노드 A:6443이다.
    Test-Group 'tunnel-1' {
        $cfgs = @(Get-TfResourceBlocks $cfDir 'cloudflare_zero_trust_tunnel_cloudflared_config')
        $bad = @()
        if ($cfgs.Count -ne 1) { $bad += "tunnel config blocks=$($cfgs.Count) (want exactly 1)" }
        # ingress 항목을 선언 순서대로 모은다: hostname 다음의 service가 그 항목의 origin, hostname 없는 service는 catch-all.
        $entries = @()
        foreach ($c in $cfgs) {
            $cur = $null
            foreach ($m in ([regex]'(?m)^\s*(hostname|service)\s*=\s*"([^"]*)"').Matches($c.body)) {
                $k = $m.Groups[1].Value; $v = $m.Groups[2].Value
                if ($k -eq 'hostname') {
                    if ($null -ne $cur) { $bad += "ingress entry '$($cur.hostname)' has no service" }
                    $cur = @{ hostname = $v; service = '' }
                }
                else {
                    if ($null -eq $cur) { $cur = @{ hostname = ''; service = $v } } else { $cur.service = $v }
                    $entries += $cur; $cur = $null
                }
            }
            if ($null -ne $cur) { $bad += "ingress entry '$($cur.hostname)' has no service" }
        }
        if ($entries.Count -ne 4) { $bad += "ingress entries=$($entries.Count) (want exactly 4: ssh-a, ssh-b, k8s, catch-all)" }
        else {
            if ($entries[0].hostname -notmatch '^ssh-a\.') { $bad += "ingress[0] hostname='$($entries[0].hostname)' (want ssh-a.<zone>)" }
            if ($entries[0].service -notmatch '^ssh://.+:22$' -or $entries[0].service -notmatch '(?i)node[-_]?a') { $bad += "ingress[0] service='$($entries[0].service)' (want ssh://<node A private ip>:22)" }
            if ($entries[1].hostname -notmatch '^ssh-b\.') { $bad += "ingress[1] hostname='$($entries[1].hostname)' (want ssh-b.<zone>)" }
            if ($entries[1].service -notmatch '^ssh://.+:22$' -or $entries[1].service -notmatch '(?i)node[-_]?b') { $bad += "ingress[1] service='$($entries[1].service)' (want ssh://<node B private ip>:22)" }
            if ($entries[2].hostname -notmatch '^k8s\.') { $bad += "ingress[2] hostname='$($entries[2].hostname)' (want k8s.<zone>)" }
            if (-not [string]::Equals($entries[2].service, 'tcp://kubernetes.default.svc.cluster.local:443', [StringComparison]::Ordinal)) {
                $bad += "ingress[2] service='$($entries[2].service)' (want tcp://kubernetes.default.svc.cluster.local:443 -- Service port 443 -> targetPort 6443)"
            }
            if ($entries[3].hostname -ne '') { $bad += "ingress[3] must be the hostname-less catch-all (got hostname='$($entries[3].hostname)')" }
            if (-not [string]::Equals($entries[3].service, 'http_status:404', [StringComparison]::Ordinal)) { $bad += "ingress[3] service='$($entries[3].service)' (want http_status:404)" }
            foreach ($i in 0..2) { if ($entries[$i].hostname -notmatch 'zone_name') { $bad += "ingress[$i] hostname='$($entries[$i].hostname)' does not reference var.zone_name" } }
        }
        # 어떤 origin도 6443을 향하지 않는다(J2 회귀 가드 — 항목 수가 달라져도 남는 검사)
        foreach ($e in $entries) { if ($e.service -match ':6443(\D|$)') { $bad += "ingress service '$($e.service)' targets :6443 (the K8s API Service port is 443)" } }
        $seen = @($entries | ForEach-Object { "$($_.hostname)->$($_.service)" })
        Assert 'tunnel-1: exactly one tunnel config with 4 ingress entries in order (ssh-a -> node A 22, ssh-b -> node B 22, k8s -> tcp://kubernetes.default.svc.cluster.local:443, hostname-less http_status:404 last); no origin targets :6443 [tf-text]' ($bad.Count -eq 0) "config blocks=$($cfgs.Count); entries: $($seen -join ' | '); bad: $($bad -join ' | ')"
    }

    # 터널은 remote-managed다(설정 정본 = Cloudflare 쪽). cloudflared pod에는 토큰만 주고 config 파일을 두지 않는 근거이므로 고정한다.
    Test-Group 'tunnel-2' {
        $tuns = @(Get-TfResourceBlocks $cfDir 'cloudflare_zero_trust_tunnel_cloudflared')
        $cfgs = @(Get-TfResourceBlocks $cfDir 'cloudflare_zero_trust_tunnel_cloudflared_config')
        $bad = @()
        if ($tuns.Count -ne 1) { $bad += "tunnel resources=$($tuns.Count) (want exactly 1)" }
        if ($cfgs.Count -ne 1) { $bad += "tunnel config blocks=$($cfgs.Count) (want exactly 1)" }
        foreach ($t in $tuns) { if ($t.body -notmatch 'config_src\s*=\s*"cloudflare"') { $bad += "$($t.file):$($t.name) config_src != cloudflare (remote-managed)" } }
        foreach ($c in $cfgs) { if ($c.body -notmatch '(?m)^\s*source\s*=\s*"cloudflare"') { $bad += "$($c.file):$($c.name) source != cloudflare (remote-managed)" } }
        Assert 'tunnel-2: exactly one tunnel resource with config_src = "cloudflare" and its config block with source = "cloudflare" (remote-managed; cloudflared pod carries only the token) [tf-text]' ($bad.Count -eq 0) "tunnels=$($tuns.Count) configs=$($cfgs.Count); bad: $($bad -join ' | ')"
    }

    # ---------- 12. infra/vault [tf-text] (T044) — 정규식 텍스트 검사만(중괄호 파서 미사용; policies.tf의 heredoc 허용) ----------
    # 원문은 -Raw로 읽고 전체 행 주석(`#`/`//`)만 지운 "코드 텍스트"에 정규식을 건다 — 헤더 주석이 금지어(token_reviewer_jwt 등)를 설명
    # 목적으로 언급하므로 주석을 지우지 않으면 0회 단언이 성립할 수 없다. 리소스 "영역"은 `resource "<type>" "<label>" {` 행부터 다음 열 0
    # 최상위 블록 키워드 행 직전까지다(tofu fmt 정렬 전제 — fmt -check와 validate-vault-1이 그 전제를 지킨다). 중괄호 균형은 세지 않는다.
    # 0회 단언은 파일이 비어 있으면 공허해지므로 양성 앵커(해당 리소스 블록이 정확히 1개)를 함께 요구한다(fail closed).
    # 계약: contracts/gitops-repo.md §ClusterSecretStore(마운트 kv · role 이름 = SA 이름 · audience vault · TTL 1h/4h) + 설계 D4(role 6)·
    #       D5(vault_audit 0)·D8(kv 값 리소스 0) + T076 설계 D2-2(e2e-reader 두 경로 · eso-platform deny 두 줄 — UD-15) + T099 보정 2026-12-11(eso-platform grafana-cloud deny
    #       둘째 쌍 — vt-14 · vt-14b). 비교는 전부 ordinal.
    $vaultExpectedRoles = @('eso-platform', 'eso-dev', 'eso-prod', 'eso-data', 'vault-backup', 'e2e-reader')
    $vaultEsoDataPaths = @(
        'kv/data/dev/db/*', 'kv/data/dev/kafka/*', 'kv/data/dev/dragonfly/*', 'kv/data/dev/openfga/*', 'kv/data/dev/authentik/webhooks/*',
        'kv/data/prod/db/*', 'kv/data/prod/kafka/*', 'kv/data/prod/dragonfly/*', 'kv/data/prod/openfga/*', 'kv/data/prod/authentik/webhooks/*',
        'kv/metadata/dev/db/*', 'kv/metadata/dev/kafka/*', 'kv/metadata/dev/dragonfly/*', 'kv/metadata/dev/openfga/*', 'kv/metadata/dev/authentik/webhooks/*',
        'kv/metadata/prod/db/*', 'kv/metadata/prod/kafka/*', 'kv/metadata/prod/dragonfly/*', 'kv/metadata/prod/openfga/*', 'kv/metadata/prod/authentik/webhooks/*'
    )
    function Get-VaultRaw([string]$name) {
        $p = Join-Path $vaultDir $name
        if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { return '' }
        return ([string](Get-Content -LiteralPath $p -Raw -Encoding utf8)) -replace "`r`n", "`n"
    }
    function Get-VaultCode([string]$name) { return ((Get-VaultRaw $name) -replace '(?m)^[ \t]*(#|//).*$', '') }
    function Get-RxCount([string]$text, [string]$pattern) { return ([regex]::Matches([string]$text, $pattern)).Count }
    # 집합 비교(ordinal): expected/actual 양쪽의 누락·잉여를 돌려준다.
    function Get-SetDiff([string[]]$expected, [string[]]$actual) {
        $he = [Collections.Generic.HashSet[string]]::new([string[]]@($expected), [StringComparer]::Ordinal)
        $ha = [Collections.Generic.HashSet[string]]::new([string[]]@($actual), [StringComparer]::Ordinal)
        $missing = @(@($expected) | Where-Object { -not $ha.Contains($_) })
        $extra = @(@($actual) | Where-Object { -not $he.Contains($_) })
        return @{ equal = ($missing.Count -eq 0 -and $extra.Count -eq 0); missing = $missing; extra = $extra }
    }
    # resource "<type>" 영역 — 열 0 `resource` 행부터 다음 열 0 최상위 블록 키워드 직전까지(중괄호를 세지 않는다).
    # 이 절의 두 헬퍼(Get-VaultBlockRegions·Get-VaultPolicyPaths)는 comma 래퍼 **없이** 돌려주고 호출부가 `@(호출)`로 감싼다 —
    # 163행 규칙의 반대 형태다(comma 래퍼 반환을 `@(호출)`로 감싸면 원소 수와 무관하게 Count 1 중첩 배열이 되어 "정확히 1개" 검사가 공허해진다).
    function Get-VaultBlockRegions([string]$code, [string]$type) {
        $regions = @()
        $tops = @(([regex]'(?m)^(resource|data|ephemeral|locals|output|variable|provider|terraform|module|moved|import|removed|check)\b').Matches([string]$code) | ForEach-Object { $_.Index })
        $rx = [regex]('(?m)^resource[ \t]+"' + [regex]::Escape($type) + '"[ \t]+"([A-Za-z0-9_-]+)"[ \t]*\{')
        foreach ($m in $rx.Matches([string]$code)) {
            $end = $code.Length
            foreach ($t in $tops) { if ($t -gt $m.Index -and $t -lt $end) { $end = $t } }
            $regions += @{ name = $m.Groups[1].Value; body = $code.Substring($m.Index, $end - $m.Index) }
        }
        return $regions
    }
    # locals 의 `<map> = { … }` 영역(정확히 1개일 때만; 아니면 $null). 첫 `^\s*}` 단독 행이 맵 닫기다 — 엔트리는 한 줄 `{ … }` 또는
    # heredoc(`path "…" { … }` 행은 단독 `}`가 아니다)이라 그 꼴이 먼저 나오지 않는다.
    function Get-VaultLocalMap([string]$code, [string]$mapName) {
        $ms = [regex]::Matches([string]$code, '(?ms)^[ \t]*' + [regex]::Escape($mapName) + '[ \t]*=[ \t]*\{[ \t]*$(.*?)^[ \t]*\}[ \t]*$')
        if ($ms.Count -ne 1) { return $null }
        return $ms[0].Groups[1].Value
    }
    function Get-VaultPolicyPaths([string]$pbody) {
        return @(([regex]'(?m)^[ \t]*path[ \t]+"([^"]*)"').Matches([string]$pbody) | ForEach-Object { $_.Groups[1].Value })
    }

    $vaultTfFiles = if (Test-Path -LiteralPath $vaultDir -PathType Container) { @(Get-ChildItem -LiteralPath $vaultDir -File -Filter '*.tf' | Sort-Object Name) } else { @() }
    $vaultAllCode = (@($vaultTfFiles | ForEach-Object { Get-VaultCode $_.Name }) -join "`n")
    $vaultRolesCode = Get-VaultCode 'roles.tf'
    $vaultPoliciesCode = Get-VaultCode 'policies.tf'

    # local.roles 엔트리 파싱: `"name" = { k = "v", … }` 한 줄 꼴만. 속성은 큰따옴표 문자열 리터럴만 받고, 남는 텍스트는 leftover(= 해석 불가).
    $vaultRolesMap = Get-VaultLocalMap $vaultRolesCode 'roles'
    $vaultRoleEntries = @()
    $vaultRolesDeclared = 0
    if ($null -ne $vaultRolesMap) {
        $vaultRolesDeclared = Get-RxCount $vaultRolesMap '(?m)^[ \t]*"[^"]+"[ \t]*='
        $attrRx = [regex]'([A-Za-z_][A-Za-z0-9_]*)[ \t]*=[ \t]*"([^"]*)"'
        foreach ($m in ([regex]'(?m)^[ \t]*"([^"]+)"[ \t]*=[ \t]*\{([^{}\n]*)\}[ \t]*$').Matches($vaultRolesMap)) {
            $attrs = [hashtable]::new([StringComparer]::Ordinal)
            $inner = $m.Groups[2].Value
            foreach ($a in $attrRx.Matches($inner)) { $attrs[$a.Groups[1].Value] = $a.Groups[2].Value }
            $leftover = ($attrRx.Replace($inner, '') -replace '[,\s]', '')
            $vaultRoleEntries += @{ name = $m.Groups[1].Value; attrs = $attrs; leftover = $leftover }
        }
    }
    $vaultRoleNames = @($vaultRoleEntries | ForEach-Object { $_.name })

    # local.policies 엔트리 파싱: `"name" = <<-EOT … EOT` heredoc 꼴만(키 ordinal). 다른 꼴(file()·리터럴)은 declared 수와 어긋나 FAIL.
    $vaultPoliciesMap = Get-VaultLocalMap $vaultPoliciesCode 'policies'
    $vaultPolicyBodies = [Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
    $vaultPolicyDups = @()
    $vaultPoliciesDeclared = 0
    if ($null -ne $vaultPoliciesMap) {
        $vaultPoliciesDeclared = Get-RxCount $vaultPoliciesMap '(?m)^[ \t]*"[^"]+"[ \t]*='
        foreach ($m in ([regex]'(?ms)^[ \t]*"([^"]+)"[ \t]*=[ \t]*<<-?EOT[ \t]*$(.*?)^[ \t]*EOT[ \t]*$').Matches($vaultPoliciesMap)) {
            $k = $m.Groups[1].Value
            if ($vaultPolicyBodies.ContainsKey($k)) { $vaultPolicyDups += $k } else { $vaultPolicyBodies[$k] = $m.Groups[2].Value }
        }
    }
    $vaultPolicyNames = @($vaultPolicyBodies.Keys)

    Test-Group 'vt-1' {
        $code = Get-VaultCode 'versions.tf'
        $lock = Get-VaultRaw '.terraform.lock.hcl'
        $bad = @()
        if ((Get-RxCount $code '(?m)^[ \t]*source[ \t]*=[ \t]*"hashicorp/vault"[ \t]*$') -ne 1) { $bad += 'versions.tf: source = "hashicorp/vault" lines != 1' }
        if ((Get-RxCount $code '(?m)^[ \t]*version[ \t]*=[ \t]*"~> 5\.11\.0"[ \t]*$') -ne 1) { $bad += 'versions.tf: version = "~> 5.11.0" lines != 1' }
        if ($lock -eq '') { $bad += '.terraform.lock.hcl missing (commit it -- provider pin)' }
        else {
            $provBlocks = Get-RxCount $lock '(?m)^provider "'
            if ($provBlocks -ne 1) { $bad += "lock: provider blocks=$provBlocks (want exactly 1 -- vault only)" }
            if ((Get-RxCount $lock '(?m)^provider "registry\.opentofu\.org/hashicorp/vault" \{') -ne 1) { $bad += 'lock: provider "registry.opentofu.org/hashicorp/vault" block != 1' }
            if ((Get-RxCount $lock '(?m)^[ \t]*version[ \t]*=[ \t]*"5\.11\.0"[ \t]*$') -ne 1) { $bad += 'lock: version = "5.11.0" lines != 1' }
            if ((Get-RxCount $lock '(?m)^[ \t]*constraints[ \t]*=[ \t]*"~> 5\.11\.0"[ \t]*$') -ne 1) { $bad += 'lock: constraints = "~> 5.11.0" lines != 1' }
        }
        Assert 'vt-1: infra/vault/versions.tf pins source "hashicorp/vault" with version "~> 5.11.0", and .terraform.lock.hcl holds exactly one provider (registry.opentofu.org/hashicorp/vault) at version = "5.11.0" with constraints = "~> 5.11.0" [tf-text]' ($bad.Count -eq 0) "bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-2' {
        $code = Get-VaultCode 'backend.tf'
        $bad = @()
        if ((Get-RxCount $code '(?m)^[ \t]*backend[ \t]+"s3"[ \t]*\{') -ne 1) { $bad += 'backend "s3" blocks != 1' }
        if ((Get-RxCount $code '(?m)^[ \t]*key[ \t]*=[ \t]*"vault/terraform\.tfstate"[ \t]*$') -ne 1) { $bad += 'key = "vault/terraform.tfstate" lines != 1' }
        if ((Get-RxCount $code '(?m)^[ \t]*use_lockfile[ \t]*=[ \t]*false[ \t]*$') -ne 1) { $bad += 'use_lockfile = false lines != 1' }
        if ((Get-RxCount $code '(?m)^[ \t]*profile[ \t]*=[ \t]*"joshuatech-tfstate"[ \t]*$') -ne 1) { $bad += 'profile = "joshuatech-tfstate" lines != 1' }
        Assert 'vt-2: infra/vault/backend.tf declares one backend "s3" with key = "vault/terraform.tfstate", use_lockfile = false, profile = "joshuatech-tfstate" [tf-text]' ($bad.Count -eq 0) "bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-3' {
        $mounts = @(Get-VaultBlockRegions $vaultAllCode 'vault_mount')
        $bad = @()
        if ($mounts.Count -ne 1) { $bad += "vault_mount blocks=$($mounts.Count) (want exactly 1)" }
        else {
            if ((Get-RxCount $mounts[0].body '(?m)^[ \t]*path[ \t]*=[ \t]*"kv"[ \t]*$') -ne 1) { $bad += 'vault_mount: path = "kv" lines != 1' }
            if ((Get-RxCount $mounts[0].body '(?m)^[ \t]*type[ \t]*=[ \t]*"kv-v2"[ \t]*$') -ne 1) { $bad += 'vault_mount: type = "kv-v2" lines != 1' }
        }
        Assert 'vt-3: exactly one vault_mount, with path = "kv" and type = "kv-v2" [tf-text]' ($bad.Count -eq 0) "mounts=$($mounts.Count); bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-4' {
        $cfgs = @(Get-VaultBlockRegions $vaultAllCode 'vault_kubernetes_auth_backend_config')
        $total = Get-RxCount $vaultAllCode '(?m)^[ \t]*disable_iss_validation[ \t]*=[ \t]*true[ \t]*$'
        $inCfg = if ($cfgs.Count -eq 1) { Get-RxCount $cfgs[0].body '(?m)^[ \t]*disable_iss_validation[ \t]*=[ \t]*true[ \t]*$' } else { 0 }
        $bad = @()
        if ($cfgs.Count -ne 1) { $bad += "vault_kubernetes_auth_backend_config blocks=$($cfgs.Count) (want exactly 1)" }
        if ($total -ne 1 -or $inCfg -ne 1) { $bad += "disable_iss_validation = true lines: total=$total in-config=$inCfg (want exactly 1 -- the provider always sends this field; omitting it records false and every role login fails)" }
        Assert 'vt-4: exactly one vault_kubernetes_auth_backend_config and disable_iss_validation = true exactly once, inside it [tf-text]' ($bad.Count -eq 0) "bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-5' {
        $cfgs = @(Get-VaultBlockRegions $vaultAllCode 'vault_kubernetes_auth_backend_config')
        $jwt = Get-RxCount $vaultAllCode '\btoken_reviewer_jwt\b'
        $jwtWo = Get-RxCount $vaultAllCode '\btoken_reviewer_jwt_wo\b'
        $ca = Get-RxCount $vaultAllCode '\bkubernetes_ca_cert\b'
        $bad = @()
        if ($cfgs.Count -ne 1) { $bad += "vault_kubernetes_auth_backend_config blocks=$($cfgs.Count) (want exactly 1 -- anchor)" }
        if ($jwt -ne 0 -or $jwtWo -ne 0 -or $ca -ne 0) { $bad += "token_reviewer_jwt=$jwt token_reviewer_jwt_wo=$jwtWo kubernetes_ca_cert=$ca (want 0 -- Vault reuses its pod SA token/CA; a long-lived JWT would land in state)" }
        Assert 'vt-5: token_reviewer_jwt / token_reviewer_jwt_wo / kubernetes_ca_cert appear 0 times in code (comments stripped) [tf-text]' ($bad.Count -eq 0) "bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-6' {
        $cfgs = @(Get-VaultBlockRegions $vaultAllCode 'vault_kubernetes_auth_backend_config')
        $hostLines = Get-RxCount $vaultAllCode '(?m)^[ \t]*kubernetes_host[ \t]*='
        $exact = Get-RxCount $vaultAllCode '(?m)^[ \t]*kubernetes_host[ \t]*=[ \t]*"https://kubernetes\.default\.svc:443"[ \t]*$'
        $inCfg = if ($cfgs.Count -eq 1) { Get-RxCount $cfgs[0].body '(?m)^[ \t]*kubernetes_host[ \t]*=[ \t]*"https://kubernetes\.default\.svc:443"[ \t]*$' } else { 0 }
        $bad = @()
        if ($cfgs.Count -ne 1) { $bad += "vault_kubernetes_auth_backend_config blocks=$($cfgs.Count) (want exactly 1)" }
        if ($hostLines -ne 1 -or $exact -ne 1 -or $inCfg -ne 1) { $bad += "kubernetes_host lines=$hostLines exact-match=$exact in-config=$inCfg (want 1/1/1: `"https://kubernetes.default.svc:443`")" }
        Assert 'vt-6: kubernetes_host = "https://kubernetes.default.svc:443" exactly once, inside the auth backend config [tf-text]' ($bad.Count -eq 0) "bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-7' {
        $bad = @()
        if ($null -eq $vaultRolesMap) { $bad += 'local.roles map not found exactly once in roles.tf' }
        if ($vaultRolesDeclared -ne $vaultRoleNames.Count) { $bad += "local.roles entries declared=$vaultRolesDeclared parsed=$($vaultRoleNames.Count) (an entry is not the one-line { … } form)" }
        $dups = @($vaultRoleNames | Group-Object -CaseSensitive | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Name })
        if ($dups.Count -gt 0) { $bad += "duplicate role keys: $($dups -join ', ')" }
        $d = Get-SetDiff $vaultExpectedRoles $vaultRoleNames
        if (-not $d.equal) { $bad += "key set mismatch: missing=[$($d.missing -join ', ')] extra=[$($d.extra -join ', ')]" }
        if ($vaultRoleNames.Count -ne 6) { $bad += "role keys=$($vaultRoleNames.Count) (want exactly 6 -- design D4)" }
        Assert 'vt-7: local.roles key set is exactly {eso-platform, eso-dev, eso-prod, eso-data, vault-backup, e2e-reader} (6, no extras, ordinal) [tf-text]' ($bad.Count -eq 0) "keys=[$($vaultRoleNames -join ', ')]; bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-8' {
        $roles = @(Get-VaultBlockRegions $vaultRolesCode 'vault_kubernetes_auth_backend_role')
        $bad = @()
        if ($roles.Count -ne 1) { $bad += "vault_kubernetes_auth_backend_role blocks=$($roles.Count) (want exactly 1)" }
        else {
            $b = $roles[0].body
            $want = @(
                @{ k = 'audience'; rx = '(?m)^[ \t]*audience[ \t]*=[ \t]*"vault"[ \t]*$'; d = 'audience = "vault"' },
                @{ k = 'token_ttl'; rx = '(?m)^[ \t]*token_ttl[ \t]*=[ \t]*3600[ \t]*$'; d = 'token_ttl = 3600' },
                @{ k = 'token_max_ttl'; rx = '(?m)^[ \t]*token_max_ttl[ \t]*=[ \t]*14400[ \t]*$'; d = 'token_max_ttl = 14400' },
                @{ k = 'token_type'; rx = '(?m)^[ \t]*token_type[ \t]*=[ \t]*"service"[ \t]*$'; d = 'token_type = "service"' },
                @{ k = 'token_policies'; rx = '(?m)^[ \t]*token_policies[ \t]*=[ \t]*\[each\.key\][ \t]*$'; d = 'token_policies = [each.key]' }
            )
            foreach ($w in $want) {
                $lines = Get-RxCount $b ('(?m)^[ \t]*' + $w.k + '[ \t]*=')
                $exact = Get-RxCount $b $w.rx
                if ($lines -ne 1 -or $exact -ne 1) { $bad += "$($w.k): lines=$lines exact=$exact (want exactly one line `"$($w.d)`")" }
            }
        }
        Assert 'vt-8: the single role block sets audience = "vault", token_ttl = 3600, token_max_ttl = 14400, token_type = "service", token_policies = [each.key] (each exactly once) [tf-text]' ($bad.Count -eq 0) "bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-9' {
        $bad = @()
        if ($vaultRoleEntries.Count -eq 0) { $bad += 'no local.roles entries parsed (fail closed)' }
        $saCount = 0
        foreach ($e in $vaultRoleEntries) {
            $n = $e.name; $a = $e.attrs
            if ($e.leftover -ne '') { $bad += "${n}: unparsed attribute text '$($e.leftover)' (only k = `"v`" literals are accepted)"; continue }
            foreach ($k in @($a.Keys)) { if (-not ([string]::Equals($k, 'ns', [StringComparison]::Ordinal) -or [string]::Equals($k, 'sa', [StringComparison]::Ordinal))) { $bad += "${n}: unexpected attribute '$k'" } }
            $ns = if ($a.ContainsKey('ns')) { [string]$a['ns'] } else { '' }
            $hasSa = $a.ContainsKey('sa')
            if ($hasSa) { $saCount++ }
            if ($n -cmatch '^eso-') {
                if (-not [string]::Equals($ns, 'external-secrets', [StringComparison]::Ordinal)) { $bad += "${n}: ns='$ns' (want external-secrets)" }
                if ($hasSa) { $bad += "${n}: declares sa (role name must equal the SA name)" }
            }
            elseif ([string]::Equals($n, 'vault-backup', [StringComparison]::Ordinal)) {
                if (-not [string]::Equals($ns, 'vault', [StringComparison]::Ordinal)) { $bad += "${n}: ns='$ns' (want vault)" }
                if ($hasSa) { $bad += "${n}: declares sa (role name must equal the SA name)" }
            }
            elseif ([string]::Equals($n, 'e2e-reader', [StringComparison]::Ordinal)) {
                if (-not [string]::Equals($ns, 'kube-system', [StringComparison]::Ordinal)) { $bad += "${n}: ns='$ns' (want kube-system)" }
                if (-not $hasSa -or -not [string]::Equals([string]$a['sa'], 'agent-view', [StringComparison]::Ordinal)) { $bad += "${n}: sa='$(if ($hasSa) { $a['sa'] } else { '<none>' })' (want agent-view)" }
            }
            else { $bad += "${n}: unexpected role entry (not eso-*, vault-backup, e2e-reader)" }
        }
        if ($saCount -ne 1) { $bad += "entries with an sa key=$saCount (want exactly 1: e2e-reader)" }
        # 배선: bound_* 가 그 맵을 그대로 쓴다(맵이 맞아도 배선이 다르면 무의미)
        $roles = @(Get-VaultBlockRegions $vaultRolesCode 'vault_kubernetes_auth_backend_role')
        if ($roles.Count -ne 1) { $bad += "vault_kubernetes_auth_backend_role blocks=$($roles.Count) (want exactly 1)" }
        else {
            $b = $roles[0].body
            if ((Get-RxCount $b '(?m)^[ \t]*for_each[ \t]*=[ \t]*local\.roles[ \t]*$') -ne 1) { $bad += 'role block: for_each = local.roles missing' }
            if ((Get-RxCount $b '(?m)^[ \t]*role_name[ \t]*=[ \t]*each\.key[ \t]*$') -ne 1) { $bad += 'role block: role_name = each.key missing' }
            if ((Get-RxCount $b '(?m)^[ \t]*bound_service_account_names[ \t]*=[ \t]*\[try\(each\.value\.sa,[ \t]*each\.key\)\][ \t]*$') -ne 1) { $bad += 'role block: bound_service_account_names = [try(each.value.sa, each.key)] missing' }
            if ((Get-RxCount $b '(?m)^[ \t]*bound_service_account_namespaces[ \t]*=[ \t]*\[each\.value\.ns\][ \t]*$') -ne 1) { $bad += 'role block: bound_service_account_namespaces = [each.value.ns] missing' }
        }
        $seen = @($vaultRoleEntries | ForEach-Object { "$($_.name)->$(if ($_.attrs.ContainsKey('sa')) { $_.attrs['sa'] } else { $_.name })@$($_.attrs['ns'])" })
        Assert 'vt-9: bound SA/namespace map is exhaustive -- eso-* x4 ns external-secrets without sa, vault-backup ns vault without sa, e2e-reader sa agent-view ns kube-system; no other sa key; role block wires bound_* from local.roles (role_name = each.key, names = [try(each.value.sa, each.key)], namespaces = [each.value.ns]) [tf-text]' ($bad.Count -eq 0) "map: $($seen -join ' | '); bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-10' {
        $roles = @(Get-VaultBlockRegions $vaultRolesCode 'vault_kubernetes_auth_backend_role')
        $noDefault = Get-RxCount $vaultAllCode '\btoken_no_default_policy\b'
        $starBound = if ($roles.Count -eq 1) { Get-RxCount $roles[0].body '(?m)^[ \t]*bound_service_account_(names|namespaces)[ \t]*=.*"\*"' } else { 0 }
        $starMap = @($vaultRoleEntries | Where-Object { @($_.attrs.Values | Where-Object { "$_" -match '\*' }).Count -gt 0 } | ForEach-Object { $_.name })
        $bad = @()
        if ($roles.Count -ne 1) { $bad += "vault_kubernetes_auth_backend_role blocks=$($roles.Count) (want exactly 1 -- anchor)" }
        if ($noDefault -ne 0) { $bad += "token_no_default_policy occurrences=$noDefault (want 0 -- ESO/backup need default's lookup-self/revoke-self)" }
        if ($starBound -ne 0) { $bad += "bound_* lines containing `"*`"=$starBound (want 0)" }
        if ($starMap.Count -gt 0) { $bad += "local.roles entries with a '*' value: $($starMap -join ', ') (want none)" }
        Assert 'vt-10: token_no_default_policy appears 0 times; no "*" in bound_service_account_names/namespaces or in local.roles values [tf-text]' ($bad.Count -eq 0) "bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-11' {
        $roles = @(Get-VaultBlockRegions $vaultRolesCode 'vault_kubernetes_auth_backend_role')
        $pols = @(Get-VaultBlockRegions $vaultPoliciesCode 'vault_policy')
        $bad = @()
        if ($roles.Count -ne 1) { $bad += "vault_kubernetes_auth_backend_role blocks=$($roles.Count) (want exactly 1 -- anchor)" }
        if ($pols.Count -ne 1) { $bad += "vault_policy blocks=$($pols.Count) (want exactly 1 -- anchor)" }
        else {
            $b = $pols[0].body
            if ((Get-RxCount $b '(?m)^[ \t]*for_each[ \t]*=[ \t]*local\.policies[ \t]*$') -ne 1) { $bad += 'vault_policy: for_each = local.policies missing' }
            if ((Get-RxCount $b '(?m)^[ \t]*name[ \t]*=[ \t]*each\.key[ \t]*$') -ne 1) { $bad += 'vault_policy: name = each.key missing' }
        }
        $hitKeys = @(@($vaultRoleNames) + @($vaultPolicyNames) | Where-Object { $_ -cmatch 'identity-admin' })
        if ($hitKeys.Count -gt 0) { $bad += "local.roles/local.policies keys containing identity-admin: $($hitKeys -join ', ')" }
        $roleLit = Get-RxCount $vaultAllCode '(?m)^[ \t]*role_name[ \t]*=[ \t]*"[^"]*identity-admin'
        $nameLit = Get-RxCount $vaultAllCode '(?m)^[ \t]*name[ \t]*=[ \t]*"[^"]*identity-admin'
        $podIa = Get-RxCount $vaultAllCode 'pod-identity-admin'
        if ($roleLit -ne 0 -or $nameLit -ne 0) { $bad += "literal role_name/name containing identity-admin: role_name=$roleLit name=$nameLit (want 0)" }
        if ($podIa -ne 0) { $bad += "pod-identity-admin occurrences in code=$podIa (want 0 -- US4 owns it)" }
        Assert 'vt-11: no identity-admin role/policy (keys, role_name, vault_policy name) and no pod-identity-admin in code (comments stripped; US4 scope) [tf-text]' ($bad.Count -eq 0) "bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-12' {
        $bad = @()
        if ($null -eq $vaultPoliciesMap) { $bad += 'local.policies map not found exactly once in policies.tf' }
        if ($vaultPoliciesDeclared -ne $vaultPolicyNames.Count + $vaultPolicyDups.Count) { $bad += "local.policies entries declared=$vaultPoliciesDeclared parsed(heredoc)=$($vaultPolicyNames.Count + $vaultPolicyDups.Count) (an entry is not a <<-EOT heredoc)" }
        if ($vaultPolicyDups.Count -gt 0) { $bad += "duplicate policy keys: $($vaultPolicyDups -join ', ')" }
        if ($vaultPolicyNames.Count -eq 0 -or $vaultRoleNames.Count -eq 0) { $bad += "empty key set: policies=$($vaultPolicyNames.Count) roles=$($vaultRoleNames.Count) (fail closed)" }
        $d = Get-SetDiff $vaultRoleNames $vaultPolicyNames
        if (-not $d.equal) { $bad += "policies vs roles: missing-in-policies=[$($d.missing -join ', ')] extra-in-policies=[$($d.extra -join ', ')]" }
        Assert 'vt-12: local.policies key set == local.roles key set (ordinal, both non-empty, no duplicates) [tf-text]' ($bad.Count -eq 0) "policies=[$($vaultPolicyNames -join ', ')] roles=[$($vaultRoleNames -join ', ')]; bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-13' {
        $bad = @()
        if (-not $vaultPolicyBodies.ContainsKey('eso-data')) { $bad += 'policy eso-data heredoc not found' }
        else {
            $pbody = $vaultPolicyBodies['eso-data']   # `$body`는 Test-Group의 [scriptblock] 매개변수라 dot-source 안에서 쓰면 형 변환 예외
            $pathLines = Get-RxCount $pbody '(?m)^[ \t]*path[ \t]+"'
            $paths = @(Get-VaultPolicyPaths $pbody)
            if ($pathLines -ne 20) { $bad += "path lines=$pathLines (want exactly 20 = data 10 + metadata 10)" }
            $distinct = [Collections.Generic.HashSet[string]]::new([string[]]@($paths), [StringComparer]::Ordinal)
            if ($distinct.Count -ne $paths.Count) { $bad += "duplicate paths: $($paths.Count - $distinct.Count)" }
            $d = Get-SetDiff $vaultEsoDataPaths $paths
            if (-not $d.equal) { $bad += "path set mismatch: missing=[$($d.missing -join ', ')] extra=[$($d.extra -join ', ')]" }
            foreach ($f in @('kv/data/dev/\*', 'kv/data/prod/\*', 'kv/metadata/dev/\*', 'kv/metadata/prod/\*', 'kv/(data|metadata)/\+/')) {
                $c = Get-RxCount $pbody $f
                if ($c -ne 0) { $bad += "forbidden wildcard '$f' occurrences=$c (env/segment wildcards would open future envs/components)" }
            }
            $plus = @($paths | Where-Object { $_ -match '(^|/)\+(/|$)' })
            if ($plus.Count -gt 0) { $bad += "paths with a '+' segment: $($plus -join ', ')" }
        }
        Assert 'vt-13: eso-data heredoc lists exactly 20 path lines whose set equals the 10 kv/data + 10 kv/metadata enumerated paths (dev|prod x db, kafka, dragonfly, openfga, authentik/webhooks); no kv/data/dev/*, kv/data/prod/*, or kv/(data|metadata)/+/ wildcard [tf-text]' ($bad.Count -eq 0) "bad: $($bad -join ' | ')"
    }

    # vt-14 · vt-14b (T076 설계 D2-2 · UD-15 · T099 보정 2026-12-11): 「capabilities 정확히 ["read"]」 규칙의 예외는 eso-platform의 deny
    # 두 쌍(네 줄)뿐이다(계약 contracts/gitops-repo.md §ClusterSecretStore vault-platform 행):
    #   (1) `kv/data/platform/access/*` · `kv/metadata/platform/access/*` — tester Access 서비스 토큰 `kv/platform/access/*`(UD-15 · T076)
    #   (2) `kv/data/platform/grafana-cloud/*` · `kv/metadata/platform/grafana-cloud/*` — Grafana 스택 Admin 서비스 계정 토큰 · Discord
    #       webhook(T099 — infra/grafana 전용). glob은 하위 경로만 덮으므로 Alloy가 읽는 `kv/platform/grafana-cloud` 자체는 read 그대로다.
    # 둘 다 「ESO 밖」(data-model §8)을 관례가 아니라 Vault ACL로 강제한다 — 첫 glob이 더 뒤에 있는(= 더 긴) 경로 규칙이 이기므로 나머지
    # `platform/*` 읽기는 그대로다. 경로와 capabilities는 줄 단위로 짝지어 본다: 정책 줄은 한 줄 꼴 `path "<p>" { capabilities = [<c>] }`만
    # 받는다(다른 꼴 = FAIL).
    $vaultDenyPolicy = 'eso-platform'
    $vaultDenyPaths = @('kv/data/platform/access/*', 'kv/metadata/platform/access/*', 'kv/data/platform/grafana-cloud/*', 'kv/metadata/platform/grafana-cloud/*')
    Test-Group 'vt-14' {
        $bad = @()
        $capRx = [regex]'capabilities[ \t]*=[ \t]*\[([^\]]*)\]'
        $lineRx = [regex]'(?m)^[ \t]*path[ \t]+"([^"]*)"[ \t]*\{[ \t]*capabilities[ \t]*=[ \t]*\[([^\]]*)\][ \t]*\}[ \t]*$'
        $seen = @()
        $denySeen = @()
        foreach ($n in $vaultExpectedRoles) {
            if (-not $vaultPolicyBodies.ContainsKey($n)) { $bad += "policy '$n' heredoc not found"; continue }
            $pbody = $vaultPolicyBodies[$n]
            $pathLines = Get-RxCount $pbody '(?m)^[ \t]*path[ \t]+"'
            $caps = @($capRx.Matches($pbody) | ForEach-Object { $_.Groups[1].Value.Trim() })
            $blocks = @($lineRx.Matches($pbody))
            if ($caps.Count -eq 0) { $bad += "policy '$n': no capabilities = [...] (fail closed)" }
            if ($caps.Count -ne $pathLines) { $bad += "policy '$n': capabilities=$($caps.Count) path lines=$pathLines (every path block must carry exactly one capabilities list)" }
            if ($blocks.Count -ne $pathLines) { $bad += "policy '$n': one-line path blocks=$($blocks.Count) path lines=$pathLines (each path block must be the one-line form path `"<p>`" { capabilities = [...] })" }
            foreach ($m in $blocks) {
                $p = $m.Groups[1].Value
                $c = $m.Groups[2].Value.Trim()
                if ([string]::Equals($c, '"read"', [StringComparison]::Ordinal)) { continue }
                $excPolicy = [string]::Equals($n, $vaultDenyPolicy, [StringComparison]::Ordinal)
                $excCap = [string]::Equals($c, '"deny"', [StringComparison]::Ordinal)
                $excPath = (@($vaultDenyPaths | Where-Object { [string]::Equals($_, $p, [StringComparison]::Ordinal) }).Count -eq 1)
                if ($excPolicy -and $excCap -and $excPath) { $denySeen += $p }
                else { $bad += "policy '$n': path `"$p`" capabilities [$c] (want exactly [`"read`"]; the only exceptions are $vaultDenyPolicy [`"deny`"] on $($vaultDenyPaths -join ', '))" }
            }
            $seen += "$n=$($caps.Count)"
        }
        if ($denySeen.Count -ne $vaultDenyPaths.Count) { $bad += "$vaultDenyPolicy deny lines=$($denySeen.Count) (want exactly $($vaultDenyPaths.Count))" }
        $d = Get-SetDiff $vaultDenyPaths $denySeen
        if (-not $d.equal) { $bad += "$vaultDenyPolicy deny path set mismatch: missing=[$($d.missing -join ', ')] extra=[$($d.extra -join ', ')]" }
        Assert 'vt-14: every capabilities list in eso-platform, eso-dev, eso-prod, eso-data, e2e-reader, vault-backup is exactly ["read"] (ordinal on the bracket content -- not a subset check), one per one-line path block -- the only exceptions are two deny pairs (four lines), all eso-platform ["deny"]: kv/data/platform/access/* and kv/metadata/platform/access/* (UD-15), kv/data/platform/grafana-cloud/* and kv/metadata/platform/grafana-cloud/* (T099) (a deny in another policy, on another path, or a different deny line count = FAIL) [tf-text]' ($bad.Count -eq 0) "lists: $($seen -join ', '); deny: [$($denySeen -join ', ')]; bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-14b' {
        $bad = @()
        $want = @(
            'path "kv/data/platform/*" { capabilities = ["read"] }',
            'path "kv/metadata/platform/*" { capabilities = ["read"] }',
            'path "kv/data/platform/access/*" { capabilities = ["deny"] }',
            'path "kv/metadata/platform/access/*" { capabilities = ["deny"] }',
            'path "kv/data/platform/grafana-cloud/*" { capabilities = ["deny"] }',
            'path "kv/metadata/platform/grafana-cloud/*" { capabilities = ["deny"] }'
        )
        $lines = @()
        if (-not $vaultPolicyBodies.ContainsKey($vaultDenyPolicy)) { $bad += "policy '$vaultDenyPolicy' heredoc not found" }
        else {
            $lines = @(($vaultPolicyBodies[$vaultDenyPolicy] -split "`n") | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
            if ($lines.Count -ne $want.Count) { $bad += "non-empty lines=$($lines.Count) (want exactly $($want.Count))" }
            $distinct = [Collections.Generic.HashSet[string]]::new([string[]]@($lines), [StringComparer]::Ordinal)
            if ($distinct.Count -ne $lines.Count) { $bad += "duplicate lines: $($lines.Count - $distinct.Count)" }
            $d = Get-SetDiff $want $lines
            if (-not $d.equal) { $bad += "line set mismatch: missing=[$($d.missing -join ' ; ')] extra=[$($d.extra -join ' ; ')]" }
        }
        Assert 'vt-14b: eso-platform heredoc is exactly these 6 lines (trimmed, ordinal set): read kv/data/platform/*, read kv/metadata/platform/*, deny kv/data/platform/access/*, deny kv/metadata/platform/access/*, deny kv/data/platform/grafana-cloud/*, deny kv/metadata/platform/grafana-cloud/* -- the two deny pairs keep kv/platform/access/* (tester Access service tokens, UD-15) and kv/platform/grafana-cloud/* (Grafana Admin service account token and Discord webhook, T099) outside ESO by Vault ACL, the longer path rule winning over platform/* [tf-text]' ($bad.Count -eq 0) "bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-15' {
        $anchor = Get-RxCount $vaultAllCode '(?m)^resource[ \t]+"vault_'
        $forbidden = @(([regex]'(?m)^[ \t]*(resource|data|ephemeral)[ \t]+"(vault_generic_secret|vault_kv_secret[A-Za-z0-9_]*|vault_audit[A-Za-z0-9_]*)"[ \t]+"([A-Za-z0-9_-]+)"').Matches($vaultAllCode) | ForEach-Object { "$($_.Groups[1].Value) $($_.Groups[2].Value).$($_.Groups[3].Value)" })
        $types = @(([regex]'(?m)^resource[ \t]+"([A-Za-z0-9_]+)"').Matches($vaultAllCode) | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
        $bad = @()
        if ($anchor -lt 1) { $bad += 'no resource "vault_*" block found (fail closed)' }
        if ($forbidden.Count -gt 0) { $bad += "forbidden blocks: $($forbidden -join ', ') (kv values stay outside tofu -- D8; audit is CLI -- D5)" }
        Assert 'vt-15: no vault_generic_secret / vault_kv_secret* / vault_audit* resource / data / ephemeral block (any nesting) -- kv values and the audit device are not managed here [tf-text]' ($bad.Count -eq 0) "resource types=[$($types -join ', ')]; bad: $($bad -join ' | ')"
    }

    # vt-16 (T076 설계 D2-2 · UD-15): e2e-reader = 정확히 두 경로 — authentik/e2e(T077 Playwright) + access/tester-m2m(T076 O-8 블록).
    Test-Group 'vt-16' {
        $bad = @()
        $want = @('kv/data/platform/authentik/e2e', 'kv/data/platform/access/tester-m2m')
        $paths = @()
        if (-not $vaultPolicyBodies.ContainsKey('e2e-reader')) { $bad += 'policy e2e-reader heredoc not found' }
        else {
            $pbody = $vaultPolicyBodies['e2e-reader']
            $pathLines = Get-RxCount $pbody '(?m)^[ \t]*path[ \t]+"'
            $paths = @(Get-VaultPolicyPaths $pbody)
            if ($pathLines -ne $want.Count -or $paths.Count -ne $want.Count) { $bad += "path lines=$pathLines parsed=$($paths.Count) (want exactly $($want.Count))" }
            $distinct = [Collections.Generic.HashSet[string]]::new([string[]]@($paths), [StringComparer]::Ordinal)
            if ($distinct.Count -ne $paths.Count) { $bad += "duplicate paths: $($paths.Count - $distinct.Count)" }
            $d = Get-SetDiff $want $paths
            if (-not $d.equal) { $bad += "path set mismatch: missing=[$($d.missing -join ', ')] extra=[$($d.extra -join ', ')]" }
            $wild = @($paths | Where-Object { $_ -match '[*+]' })
            if ($wild.Count -gt 0) { $bad += "wildcard (* or +) in e2e-reader paths: $($wild -join ', ')" }
            $meta = @($paths | Where-Object { $_ -cmatch '^kv/metadata/' })
            if ($meta.Count -gt 0) { $bad += "kv/metadata path in e2e-reader: $($meta -join ', ') (the tester reads values only)" }
        }
        Assert 'vt-16: e2e-reader policy has exactly two paths whose set equals (ordinal) {kv/data/platform/authentik/e2e, kv/data/platform/access/tester-m2m} -- no wildcard (* or +), no kv/metadata path, no duplicate (UD-15) [tf-text]' ($bad.Count -eq 0) "paths: [$($paths -join ', ')]; bad: $($bad -join ' | ')"
    }

    Test-Group 'vt-17' {
        $bad = @()
        if (-not $vaultPolicyBodies.ContainsKey('vault-backup')) { $bad += 'policy vault-backup heredoc not found' }
        else {
            $pbody = $vaultPolicyBodies['vault-backup']
            $pathLines = Get-RxCount $pbody '(?m)^[ \t]*path[ \t]+"'
            $paths = @(Get-VaultPolicyPaths $pbody)
            if ($pathLines -ne 1 -or $paths.Count -ne 1) { $bad += "path lines=$pathLines (want exactly 1)" }
            elseif (-not [string]::Equals($paths[0], 'sys/storage/raft/snapshot', [StringComparison]::Ordinal)) { $bad += "path='$($paths[0])' (want sys/storage/raft/snapshot)" }
        }
        $force = Get-RxCount $vaultPoliciesCode 'snapshot-force'
        if ($force -ne 0) { $bad += "snapshot-force occurrences in policies.tf code=$force (want 0 -- the backup identity must not be able to restore)" }
        Assert 'vt-17: vault-backup policy has exactly one path, literally sys/storage/raft/snapshot; snapshot-force appears 0 times in policies.tf code [tf-text]' ($bad.Count -eq 0) "bad: $($bad -join ' | ')"
    }
} finally {
    Remove-Item -LiteralPath $planFile -Force -ErrorAction SilentlyContinue
    foreach ($c in $script:validateCopies) { if ($c) { Remove-Item -LiteralPath $c -Recurse -Force -ErrorAction SilentlyContinue } }
}

Write-Host "`n$($script:pass) passed, $($script:fail) failed"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }
