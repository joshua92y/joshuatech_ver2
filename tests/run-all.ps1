# Repository checks. Run: pwsh -NoProfile -File tests/run-all.ps1
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false   # 자식 pwsh의 0이 아닌 종료 코드를 예외로 바꾸지 않는다(프로파일이 $true로 켜도 무관) — Check가 $LASTEXITCODE로 판정한다
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Set-Location $repo
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail) {
    if ($ok) { Write-Host "PASS $name" } else { $script:fail++; Write-Host "FAIL $name -- $detail" }
}

# 1. hook unit tests
pwsh -NoProfile -ExecutionPolicy Bypass -File tests/hooks/run-hook-tests.ps1 | Out-Host
Check 'hooks' ($LASTEXITCODE -eq 0) 'see hook test output'

# 1a2. Codex-native hook contract (separate from the preserved Claude harness).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/hooks/run-codex-hook-tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'codex-hooks' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see Codex hook test output above"

# 1a3. Codex destructive-command handler contract, including wrapper and option-placement cases.
#       This direct harness does not prove that a given OS/runtime dispatches PreToolUse.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/hooks/run-codex-command-policy-tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'codex-command-policy-handler' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see Codex command-policy handler test output above"

# 1b. scripts tests
pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/update-specs-index.tests.ps1 | Out-Host
Check 'scripts' ($LASTEXITCODE -eq 0) 'see scripts test output'

# 1b1. Codex Spec Kit policy-sidecar synchronizer harness.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/sync-codex-skill-policies.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'codex-skill-policy-sync' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see Codex skill policy test output above"

# 1b2. platform runner harness tests (tests/platform/run-platform-tests.ps1 단위 테스트)
pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/run-platform-tests.tests.ps1 | Out-Host
Check 'platform-harness' ($LASTEXITCODE -eq 0) 'see platform runner harness output'

# 1b2a. reboot-harness (T048 선행) — tests/scripts/reboot-tests.tests.ps1: tests/platform/reboot.tests.ps1 단위 테스트
#       (가짜 kubectl 심 · 시나리오로 과도 상태 재현 · 실제 클러스터 접근 없음 · 약 12분 — 가짜 kubectl 프로세스를 호출마다 띄우고, 기본 폴링 간격을 그대로 쓰는 경계 케이스가 있다). 1b3과 같은 양성 증거 규율:
#       exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 · 크래시 = FAIL). 선택 실행(REBOOT_HARNESS_TESTS_ONLY)이면
#       요약 줄 끝에 ' (filtered: …)'가 붙어 이 판정을 통과하지 못한다(부분 실행이 전체 통과로 보이지 않게).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/reboot-tests.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'reboot-harness' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see reboot harness test output above"

# 1b2a1. cluster-harness (T049) — tests/scripts/cluster-tests.tests.ps1: tests/platform/cluster.tests.ps1 단위 테스트(argo-4 범위 분리 · T049 허용 미배포
#        목록 게이트 · 조회 오류 사유 · np-2 문구; 가짜 kubectl 심 · 픽스처 tasks.md · 실제 클러스터 · oci · curl · 실제 tasks.md 접근 없음 · 약 9분 — T059가 argo-5 케이스 C16–C21을 더했다).
#        1b2a와 같은 양성 증거 규율: exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 · 크래시 = FAIL). 선택 실행
#        (CLUSTER_HARNESS_TESTS_ONLY) · 사본 시험(CLUSTER_HARNESS_SCRIPT)이면 요약 줄 끝에 접미가 붙어 이 판정을 통과하지 못한다.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/cluster-tests.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'cluster-harness' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see cluster harness test output above"

# 1b2a2. ingress-harness (T049) — tests/scripts/ingress-tests.tests.ps1: tests/platform/ingress.tests.ps1 단위 테스트(cert-2 notAfter UTC 처리 · 30일 경계;
#        가짜 kubectl 심 · curl 없음 · 실제 클러스터 · 네트워크 접근 없음 · 약 1–2분). 1b2a1과 같은 규율(INGRESS_HARNESS_TESTS_ONLY · INGRESS_HARNESS_SCRIPT 접미).
#        시간대가 UTC인 머신에서는 이 하네스가 예전 9시간 오차 회귀를 잡지 못한다(테스트 머리 주석) — 판정은 같다.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/ingress-tests.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'ingress-harness' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see ingress harness test output above"

# 1b2a3. data-harness (T050) — tests/scripts/data-tests.tests.ps1: tests/platform/data.tests.ps1 단위 테스트(US3 CNPG · 백업 · 버킷 · 검사 Job 로그 단언;
#        가짜 kubectl · 가짜 oci 심 · 픽스처 tasks.md · 실제 클러스터 · OCI 접근 없음 · 무부하 약 2.5분, 혼잡 시 5분 이상). 1b2a1과 같은 규율(DATA_HARNESS_TESTS_ONLY · DATA_HARNESS_SCRIPT 접미).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/data-tests.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'data-harness' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see data harness test output above"

# 1b2a4. kafka-harness (T051) — tests/scripts/kafka-tests.tests.ps1: tests/platform/kafka.tests.ps1 단위 테스트(US3 Strimzi · Dragonfly · 검사 Job 로그 단언;
#        가짜 kubectl 심 · 실제 클러스터 접근 없음 · 87 케이스 — 무부하 약 10분, 혼잡 시 15분; 심을 컴파일하면 약 2–3분(후속, build-notes)).
#        1b2a1과 같은 규율(KAFKA_HARNESS_TESTS_ONLY · KAFKA_HARNESS_SCRIPT 접미).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/kafka-tests.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'kafka-harness' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see kafka harness test output above"

# 1b2a5. identity-harness (T078) — tests/scripts/identity-tests.tests.ps1: tests/platform/identity.tests.ps1 단위 테스트(US4 신원 · Access 경계 · 교환 · authz-assert 단언;
#        가짜 kubectl · curl 심 · 실제 클러스터 · 공개 호스트 접근 없음 · 약 1.5분). 1b2a1과 같은 규율(요약 줄 'N passed, 0 failed' · 빈 출력 · 크래시 = FAIL).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/identity-tests.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'identity-harness' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see identity harness test output above"

# 1b2a6. e2e-selftest (T077 · T079) — node e2e/lib/launch.mjs selftest: Playwright 브라우저 0 selftest(config-hygiene · static-gate · tracked-files ·
#        순수 함수 · scan-needle 양성 대조 — 공개 호스트 · 자격 0). @playwright/test가 없으면 런처가 첫 줄 'SKIP e2e-selftest tests -- ' + exit 0으로 끝난다 —
#        그때만 SKIP 허용(1b2b와 같은 규율). 그 밖에는 exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS.
$o = node e2e/lib/launch.mjs selftest 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
if ($c -eq 0 -and $o -match '\ASKIP e2e-selftest tests -- ') { Write-Host 'SKIP e2e-selftest -- allowed (@playwright/test not installed; see SKIP line above)' }
else { Check 'e2e-selftest' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see e2e selftest output above" }

# 1b2a7. content (T090) — pnpm --filter @jt/content --fail-if-no-match test: 콘텐츠 로더 vitest(T086 계약 48 + T090 자기 시험 · 픽스처 · 실제 노트 2편 · 네트워크 0).
#        packages/content/node_modules/vitest가 없으면 SKIP(설치 전 — 1b2a6과 같은 규율). pnpm이 PATH에 없으면 FAIL 줄(가드 없이 부르면
#        $ErrorActionPreference = 'Stop'이 run-all 전체를 멈춘다). 그 밖에는 exit 0 이면서 요약 줄 'Tests  N passed (N)'(실패 · 건너뜀 0)이 있어야 PASS.
#        판정 전에 ANSI 이스케이프(CSI)를 지운다 — 환경에 FORCE_COLOR가 있으면 vitest 요약 줄이 색 코드와 섞여 나와 거짓 FAIL이 된다(T090 리뷰 C RC-3).
if (-not (Test-Path 'packages/content/node_modules/vitest')) { Write-Host 'SKIP content -- allowed (packages/content dependencies not installed)' }
elseif (-not (Get-Command pnpm -ErrorAction SilentlyContinue)) { Check 'content' $false 'pnpm not found on PATH' }
else {
    $o = pnpm --filter @jt/content --fail-if-no-match test 2>&1 | Out-String
    $c = $LASTEXITCODE
    Write-Host ($o.TrimEnd())
    $plain = $o -replace '\x1b\[[0-?]*[ -/]*[@-~]', ''
    Check 'content' ($c -eq 0 -and $plain -match '(?m)^\s*Tests\s+(\d+) passed \(\1\)\s*$') "exit=$c; see content vitest output above"
}

# 1b2a8. web-scaffold (T091 · T092) — pnpm --filter @jt/web --fail-if-no-match exec vitest run --exclude "scripts/**": apps/web 시험 가운데 tests/(T091 자기 시험 +
#        T092 BFF 어댑터 · 라우트 · gateway 빈틈 · 원문 가드)와 src/(T089 gateway · 오라클 — T092에서 초록)를 돈다(네트워크 0). scripts/bundle-budget.test.mjs(T093까지
#        빨강)만 뺀다 — T093이 전체 test로 넓힌다. apps/web/node_modules/next가 없으면 SKIP(의존 설치 전). pnpm이 PATH에 없으면 FAIL 줄. 그 밖에는 exit 0 이면서
#        ANSI를 지운 요약 줄 'Tests  N passed (N)'(실패 · 건너뜀 0)이 있어야 PASS(1b2a7과 같은 규율).
if (-not (Test-Path 'apps/web/node_modules/next')) { Write-Host 'SKIP web-scaffold -- allowed (apps/web T091 dependencies not installed)' }
elseif (-not (Get-Command pnpm -ErrorAction SilentlyContinue)) { Check 'web-scaffold' $false 'pnpm not found on PATH' }
else {
    $o = pnpm --filter @jt/web --fail-if-no-match exec vitest run --exclude "scripts/**" 2>&1 | Out-String
    $c = $LASTEXITCODE
    Write-Host ($o.TrimEnd())
    $plain = $o -replace '\x1b\[[0-?]*[ -/]*[@-~]', ''
    Check 'web-scaffold' ($c -eq 0 -and $plain -match '(?m)^\s*Tests\s+(\d+) passed \(\1\)\s*$') "exit=$c; see web scaffold vitest output above"
}

# 1b2a9. ram-budget-harness (T097) — tests/scripts/ram-budget-tests.tests.ps1: tests/platform/ram-budget.tests.ps1 단위 테스트(SC-005 RAM 예산 표본 ·
#        T101 ram-report.md 결속 [gate] · 가짜 kubectl · oci 심 · 실제 클러스터 · OCI 접근 없음 · 약 2.5–4분). 1b2a1과 같은 규율: exit 0 이면서
#        요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 · 크래시 = FAIL). 선택 실행(RAM_BUDGET_HARNESS_TESTS_ONLY) · 사본 시험
#        (RAM_BUDGET_HARNESS_SCRIPT)이면 요약 줄 끝에 접미가 붙어 이 판정을 통과하지 못한다.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/ram-budget-tests.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'ram-budget-harness' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see ram-budget harness test output above"

# 1b2a10. workers-usage-harness (T097) — tests/scripts/workers-usage-tests.tests.ps1: tests/platform/workers-usage.tests.ps1 단위 테스트(Workers 사용량 ·
#         가짜 curl 심 · Cloudflare API 접근 없음 · 약 1분). 1b2a9와 같은 규율(WORKERS_USAGE_HARNESS_TESTS_ONLY · WORKERS_USAGE_HARNESS_SCRIPT 접미).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/workers-usage-tests.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'workers-usage-harness' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see workers-usage harness test output above"

# 1b2a10a. observability-harness (T096) — tests/scripts/observability-tests.tests.ps1: tests/platform/observability.tests.ps1 단위 테스트(Grafana Cloud
#          Prometheus · Loki · Tempo · 알림 규칙 · mute timing · 사용량 + Sentry · [gate] until T098 · T099 · T100 · 가짜 curl 심 · 합성 tasks.md · 실제 Grafana ·
#          Sentry 접근 없음 · 자식 HOME 계열 임시 · 정적 드리프트(규칙 13 = alert-rules.json = plan 표 · absent() 6 · runbook_url 절대 접두 · README 조인 질의 ·
#          quickstart US7 보정 문단) · 약 6–8분(r3 2026-12-16 — 무거운 실행 17개)). 1b2a9와 같은 규율(OBSERVABILITY_HARNESS_TESTS_ONLY · OBSERVABILITY_HARNESS_SCRIPT 접미).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/observability-tests.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'observability-harness' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see observability harness test output above"

# 1b2a11. cutover-harness (T103) — tests/scripts/cutover-tests.tests.ps1: tests/platform/cutover.tests.ps1 단위 테스트(가짜 gh · dig · curl · oci · ssh ·
#         cloudflared 심 · 합성 기록 · 실제 DNS · 공개 호스트 · OCI · GitHub 접근 없음 · 약 2–2.5분). 자식 프로세스의 HOME · USERPROFILE · APPDATA · LOCALAPPDATA · OneDrive*는 임시
#         디렉터리다(2026-12-11 사고 — 변이 실행이 실제 ~/.cloudflared 토큰 캐시를 지웠다). 자기검사 SELF-cloudflared는 실행 전후 실제
#         ~/.cloudflared 목록(이름 · 시각만)을 대조해 달라지면 FAIL — 운영자의 `cloudflared access tcp` 리스너가 실행 중 토큰을 새로 받아도
#         FAIL이 난다: 그때는 문구의 파일 이름을 보고 리스너 갱신인지 판단한 뒤 다시 돌린다. 1b2a9와 같은 규율(CUTOVER_HARNESS_TESTS_ONLY 접미).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/cutover-tests.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'cutover-harness' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see cutover harness test output above"

# 1b2b. backup-verify (T048) — tests/scripts/backup-verify.tests.ps1: scripts/backup-verify.ps1 하네스(진짜 age · age-keygen · tar · vault ·
#       파이썬 sqlite3 + 가짜 oci 심 · 실행마다 임시 픽스처 · 실제 OCI · 클러스터 · 개인키 접근 없음 · 약 3분). 하네스가 설정됐을 때 요약 줄에 접미를 붙이는 환경 변수가 하나 더 있다(BACKUP_VERIFY_SCRIPT).
#       도구가 없으면 하네스가 첫 줄 'SKIP backup-verify tests -- ' + exit 0으로 끝난다 — 그때만 SKIP 허용(1b3과 같은 규율).
#       그 밖에는 exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 · 크래시 = FAIL). 선택 실행(BACKUP_VERIFY_TESTS_ONLY)이면
#       요약 줄 끝에 ' (filtered: …)'가 붙어 이 판정을 통과하지 못한다(부분 실행이 전체 통과로 보이지 않게).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/backup-verify.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
if ($c -eq 0 -and $o -match '\ASKIP backup-verify tests -- ') { Write-Host 'SKIP backup-verify -- allowed (age, age-keygen, tar, vault or python with sqlite3 not found; see SKIP line above)' }
else { Check 'backup-verify' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see backup-verify harness output above" }

# 1b3. ci-kubeconform (T047 M1) — tests/scripts/kubeconform-deploy.tests.ps1: scripts/ci/kubeconform-deploy.sh 하네스
#       (임시 픽스처 실행 + .github/workflows/ci.yml job kubeconform 정적 검사 · 네트워크 필요 — 스키마 내려받기).
#       도구(bash · kustomize · kubeconform)가 없으면 하네스가 첫 줄 'SKIP kubeconform-deploy tests -- ' + exit 0으로 끝난다 — 그때만 SKIP 허용.
#       그 밖에는 1d · 1e와 같은 양성 증거 규율: exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 · 크래시 = FAIL).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/kubeconform-deploy.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
if ($c -eq 0 -and $o -match '\ASKIP kubeconform-deploy tests -- ') { Write-Host 'SKIP ci-kubeconform -- allowed (bash, kustomize or kubeconform not found; see SKIP line above)' }
else { Check 'ci-kubeconform' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see kubeconform-deploy harness output above" }

# 1b4. ci-gitleaks (T049 AC5) — tests/scripts/ci-gitleaks.tests.ps1: .github/workflows/ci.yml job gitleaks 정적 검사(도구 불필요 · SKIP 없음 · fail closed —
#       job id `gitleaks`가 ruleset(main)의 required check 이름 · 액션으로 되돌아가지 않음 · 버전+sha256 한 쌍 · 범위와 기대 수가 같은 옵션 · 탐지 설정 고정).
#       1b3과 같은 양성 증거 규율: exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 · 크래시 = FAIL).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/ci-gitleaks.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'ci-gitleaks' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see ci-gitleaks test output above"

# 1b5. ci-events-compat (T067) — tests/scripts/events-compat.tests.ps1: scripts/ci/events-compat.sh 하네스(임시 git 저장소 픽스처로 PR merge 커밋 ·
#       push 기준 · 기준 쪽 검사기 · 부트스트랩 · 종료 코드를 실행 단언 + .github/workflows/ci.yml job events-compat 정적 검사 · 네트워크 불필요).
#       도구(bash · git · node)가 없으면 하네스가 첫 줄 'SKIP events-compat tests -- ' + exit 0으로 끝난다 — 그때만 SKIP 허용.
#       그 밖에는 1b3과 같은 양성 증거 규율: exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 · 크래시 = FAIL). 사본 시험
#       (EVENTS_COMPAT_SCRIPT · EVENTS_COMPAT_CI)이면 요약 줄 끝에 접미가 붙어 이 판정을 통과하지 못한다. 심볼릭 링크를 만들 수 없는
#       머신에서는 그 단언만 'SKIP ec-26b …' 줄과 'N skipped' 줄로 드러나고 통과 수에 들지 않는다(요약 줄은 그대로 판정한다).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/events-compat.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
if ($c -eq 0 -and $o -match '\ASKIP events-compat tests -- ') { Write-Host 'SKIP ci-events-compat -- allowed (bash, git or node not found; see SKIP line above)' }
else { Check 'ci-events-compat' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see events-compat harness output above" }

# 1b6. ci-publish-pod (T074) — tests/scripts/publish-pod.tests.ps1: .github/workflows/publish-pod.yml 정적 검사(pp-1–pp-28) + scripts/ci/publish-pod-
#       assert-image.sh · publish-pod-bump.sh 실행 하네스(px-1–px-38 — 가짜 gh · docker · sleep · head · git 심 + bare git 원격 픽스처 · 네트워크 불필요).
#       정적 계층은 도구와 무관하게 늘 판정한다 — 파일 전체 SKIP 갈래가 없다(1b5와 다르다). 판정은 1b5와 같은 양성 증거 규율: exit 0 이면서 요약 줄
#       'N passed, 0 failed'가 있어야 PASS(빈 출력 · 크래시 = FAIL). 사본 시험(PUBLISH_POD_WORKFLOW · PUBLISH_POD_ASSERT_SCRIPT ·
#       PUBLISH_POD_BUMP_SCRIPT)과 선택 실행(PUBLISH_POD_TESTS_ONLY)이면 요약 줄 끝에 접미가 붙어 이 판정을 통과하지 못한다. 실행 사례가
#       도구(bash · git · yq v4.53.6) 부재로 'SKIP px-n'이 되면 하네스가 'N skipped' 줄을 찍는다 — 판정 줄과 별도로 NOTE 한 줄을 찍어 정적
#       계층만의 PASS가 실행 계층의 부재를 가리지 않게 한다
#       (설계 design/t074-design.md D14 · §10 ①).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/publish-pod.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'ci-publish-pod' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see publish-pod harness output above"
$m = [regex]::Match($o, '(?m)^(\d+) skipped\b')
if ($m.Success -and [int]$m.Groups[1].Value -gt 0) { Write-Host "NOTE ci-publish-pod -- $($m.Groups[1].Value) execution cases skipped (see SKIP lines above)" }

# 1b7. gitops-base-sync (T075) — tests/scripts/gitops-base-sync.tests.ps1: 모노레포 refs/remotes/origin/main의 apps/<pod>/deploy/base ↔ 형제 클론
#       ../platform-gitops(주 체크아웃의 형제 · remote.origin.url = github.com의 joshua92y/platform-gitops · 부분 클론 아님)
#       refs/remotes/origin/main의 apps/<pod>/base 대조(항목 1개 이상 + 이름 집합 · blob id · mode 정확 일치 · 동기화 표의 pod마다 · fetch
#       없음 · 대조한 두 커밋 출력) + 대조 함수의 자기 시험(gbs-* — 가짜 git 저장소 · 네트워크 불필요 · 약 2분). 모노레포 작업 트리 ≠
#       모노레포 origin/main은 INFO 「발행 대기」 줄뿐이다(FAIL 아님).
#       두 클론이 낡았으면 이 슬롯 전에 fetch한다(하네스는 fetch하지 않는다).
#       판정은 1b6과 같은 양성 증거 규율: exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 · 크래시 = FAIL). 선택 실행
#       (GITOPS_BASE_SYNC_TESTS_ONLY)이면 요약 줄 끝에 접미가 붙어 이 판정을 통과하지 못한다. 형제 클론이 없을 때만 그 pod 행이 SKIP이고
#       하네스가 'N skipped' 줄을 찍는다 — 판정 줄과 별도로 NOTE 한 줄을 찍는다(1b6과 같은 꼴). 모노레포 PR CI에는 두지 않는다 — 순서가
#       이미지 → 매니페스트라서 과제 마감의 이 슬롯이 강제한다(설계 design/t075-design.md D2).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/gitops-base-sync.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'gitops-base-sync' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see gitops-base-sync harness output above"
$m = [regex]::Match($o, '(?m)^(\d+) skipped\b')
if ($m.Success -and [int]$m.Groups[1].Value -gt 0) { Write-Host "NOTE gitops-base-sync -- $($m.Groups[1].Value) pod(s) skipped: sibling clone ../platform-gitops not found (see SKIP lines above)" }

# 1b8. ci-authz-model (T082) — OpenFGA CI 잡과 모델 시험의 정적 검사. 종료 코드와 성공 요약을 함께 확인한다.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/ci-authz-model.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'ci-authz-model' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see ci-authz-model test output above"

# 1c. specs index freshness — 이 검사는 낡은 인덱스를 발견하면 specs/README.md를 갱신하는 부작용이 있다(FAIL이면 diff를 검토하고 커밋한다)
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File scripts/update-specs-index.ps1 2>&1 | Out-String
Check 'specs-index-fresh' ($LASTEXITCODE -eq 0 -and $o -match '\(unchanged\)') ("exit=$LASTEXITCODE; $($o.Trim()) -- if stale: README was regenerated now, review and commit specs/README.md; if error: fix the spec header and rerun")

# 1d. platform tests (T004) — KUBECONFIG 없으면 러너가 SKIP 요약 후 0으로 끝난다(SKIP 허용).
#     러너는 agent-view 신원 게이트를 통과해야만 tests/platform/*.tests.ps1을 실행한다(검사 본체는 US 단계에서 작성).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/platform/run-platform-tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
if ($c -eq 0 -and $o -match '(?m)^(SKIP platform tests -- |0 test files \(SKIP\))') { Write-Host 'SKIP platform -- allowed (no KUBECONFIG or no platform test files)' }
else { Check 'platform' ($c -eq 0 -and $o -match '(?m)^test files: \d+ passed, 0 failed\r?$') "exit=$c; see platform test output above" }

# 1e. adr-madr (T004 자리, 본체 T016·T017) — tests/decisions/madr.tests.ps1 + tests/memory/memory-docs.tests.ps1.
#     각 테스트 파일은 자기 대상 문서가 "전부" 없을 때만 첫 줄 'SKIP <name> tests -- ' + exit 0으로 끝난다
#     (madr: docs/decisions/00{02..11}-*.md 0/10, T018–T026 전; memory-docs: memory 2 파일 모두 부재, T027–T028 전).
#     부분 존재 = 전체 단언(fail closed). 실행된 파일이 모두 그 SKIP이면 슬롯도 SKIP(FAIL 아님); 아니면 Check로 판정.
$adrTests = @(@('tests/decisions/madr.tests.ps1', 'tests/memory/memory-docs.tests.ps1') | Where-Object { Test-Path -LiteralPath (Join-Path $repo $_) })
if ($adrTests.Count -eq 0) {
    Write-Host 'SKIP adr-madr -- test files not written yet (US1: tests/decisions/madr.tests.ps1, tests/memory/memory-docs.tests.ps1)'
} else {
    $adrFail = 0; $adrSkip = 0; $adrNoEvidence = 0
    foreach ($t in $adrTests) {
        $o = pwsh -NoProfile -ExecutionPolicy Bypass -File $t 2>&1 | Out-String
        $c = $LASTEXITCODE
        Write-Host ($o.TrimEnd())
        if ($c -ne 0) { $adrFail++ }
        elseif ($o -match '(?m)^SKIP (madr|memory-docs) tests -- ') { $adrSkip++ }
        elseif ($o -notmatch '(?m)^\d+ passed, 0 failed\r?$') { $adrFail++; $adrNoEvidence++ }   # exit 0인데 요약도 SKIP 마커도 없음(크래시/마커 표류) — 양성 증거 요구, fail closed (1d와 같은 규율)
    }
    if ($adrFail -eq 0 -and $adrSkip -eq $adrTests.Count) { Write-Host 'SKIP adr-madr -- allowed (subject docs not written yet; see SKIP lines above)' }
    else {
        $adrName = if ($adrSkip -gt 0) { "adr-madr ($adrSkip skipped)" } else { 'adr-madr' }
        $adrDetail = "$adrFail of $($adrTests.Count) test file(s) failed"
        if ($adrNoEvidence -gt 0) { $adrDetail += " ($adrNoEvidence exited 0 with no summary/SKIP marker)" }
        Check $adrName ($adrFail -eq 0) $adrDetail
    }
}

# 1f. agent-layer (T108 자리, 본체 T109·T110·T112) — tests/agents/agent-layer.tests.ps1.
#     이 스위트는 SKIP 없이 fail closed(대상 rules 5·builder 3·kr 미러가 없으면 FAIL이 정상 — RED 창구간).
#     1d·1e와 같은 양성 증거 규율: exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 = FAIL).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/agents/agent-layer.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'agent-layer' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see agent-layer test output above"

# 1f2. Codex + Claude Spec Kit integration contract.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/agents/codex-integration.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'codex-integration' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see Codex integration test output above"

# 1f3. Codex project-layer parity: policies, argument shim, project skills, agents, and rules.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/agents/codex-parity.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'codex-parity' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see Codex parity test output above"

# 1g. host-prep (T014) — tests/infra/host-prep.tests.ps1: infra/bootstrap/host-prep.sh 정적 검사 + iptables 절 픽스처 실행
#     (T098 보정 2026-12-23 — run-0–7: 원문 절을 떼어 가짜 iptables · 픽스처 rules.v4 · 격리 자식으로 돈다 · 노드 실행 없음).
#     SKIP 없이 fail closed(스크립트 부재 = 전 단언 FAIL; SKIP 줄은 bash 부재 시 syntax-1 · run 뿐이며 합계에 들어가지 않는다).
#     1f와 같은 양성 증거 규율: exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 = FAIL).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/infra/host-prep.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'host-prep' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see host-prep test output above"

# 1h. k3s-server (T035) — tests/infra/k3s-server.tests.ps1: infra/bootstrap/k3s-server.sh 정적 검사(원문만; 노드 실행·K3s 설치 없음).
#     1g와 같은 규율: SKIP 없이 fail closed(스크립트 부재 = 전 단언 FAIL; 유일한 SKIP 줄은 bash 부재 시 syntax-1 뿐이며 합계에 들어가지 않는다),
#     exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 = FAIL).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/infra/k3s-server.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'k3s-server' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see k3s-server test output above"

# 1i. k3s-agent (T036) — tests/infra/k3s-agent.tests.ps1: infra/bootstrap/k3s-agent.sh 정적 검사(원문만; 노드 실행·조인 없음).
#     1h와 같은 규율: SKIP 없이 fail closed(스크립트 부재 = 전 단언 FAIL; 유일한 SKIP 줄은 bash 부재 시 syntax-1 뿐이며 합계에 들어가지 않는다),
#     exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 = FAIL).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/infra/k3s-agent.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'k3s-agent' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see k3s-agent test output above"

# 1j. platform-backup (T036, FR-047) — tests/infra/platform-backup.tests.ps1: infra/bootstrap/platform-backup.{sh,service,timer} 정적 검사
#     (원문만; 백업 실행·kubectl·oci·age 호출 없음). 세 파일 중 하나라도 없으면 전 단언 FAIL(fail closed), 1i와 같은 양성 증거 규율.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/infra/platform-backup.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'platform-backup' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see platform-backup test output above"

# 1k. traefik-config (T038) — tests/infra/traefik-config.tests.ps1: infra/bootstrap/traefik-config.yaml(HelmChartConfig) 정적 검사
#     (원문만; 노드·kubectl·helm 실행 없음 — 적용은 운영자 절차). 1j와 같은 규율: SKIP 없이 fail closed(파일 부재 = 전 단언 FAIL),
#     exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 = FAIL).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/infra/traefik-config.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'traefik-config' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see traefik-config test output above"

# 1l. cloudflare-origin-pull-ca (T043) — tests/infra/cloudflare-origin-pull-ca.tests.ps1: infra/bootstrap/cloudflare-origin-pull-ca.yaml(공개 AOP 루트 CA Secret)
#     정적 검사(ns·키·PEM 1블록·개인키 없음·sha256 지문·notAfter 2029-11-01). 1k와 같은 규율: SKIP 없이 fail closed,
#     exit 0 이면서 'N passed, 0 failed'가 있어야 PASS. 잔여일은 WARN 출력만(시한 FAIL 없음) — 교체 감시는 T114 월간 점검·분기 지문 대조.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/infra/cloudflare-origin-pull-ca.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'cloudflare-origin-pull-ca' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see cloudflare-origin-pull-ca test output above"

# 1m. kernel-trial (T048) — tests/infra/kernel-trial.tests.ps1: infra/bootstrap/kernel-trial.sh 하네스(가짜 루트 KT_ROOT + 상태를 가진 가짜 명령으로
#     Git/POSIX bash에서 실제 실행 · 실제 부트로더 · /boot · 노드 접근 없음 · 약 4.5–5분 — T048 후속의 모듈 판정 재설계로 235 단언 · 214 실행). bash가 없으면 하네스가 첫 줄 'SKIP kernel-trial tests -- ' + exit 0으로
#     끝난다 — 그때만 SKIP 허용(1b3과 같은 규율). 그 밖에는 exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 · 크래시 = FAIL).
#     선택 실행(KERNEL_TRIAL_TESTS_ONLY) · 사본 시험(KERNEL_TRIAL_SCRIPT)이면 요약 줄 끝에 접미가 붙어 이 판정을 통과하지 못한다.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/infra/kernel-trial.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
if ($c -eq 0 -and $o -match '\ASKIP kernel-trial tests -- ') { Write-Host 'SKIP kernel-trial -- allowed (no POSIX bash found; see SKIP line above)' }
else { Check 'kernel-trial' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see kernel-trial harness output above" }

# 1n. restore-drill (T058) — tests/docs/restore-drill.tests.ps1: docs/runbooks/restore-drill.md 정적 계약 검사(절 제목 · 필수 어구 · YAML 블록 모양 · 비밀 모양 0 ·
#     docs/README.md 색인 · 상호 참조; kubeconform은 .superpowers 도구가 있을 때만 INFO/FAIL). 1l과 같은 규율: SKIP 없이 fail closed(런북 부재 = FAIL),
#     exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 = FAIL).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/docs/restore-drill.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'restore-drill' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see restore-drill test output above"

# 1o. openfga-stores (T082) — 실물 캡처를 재생해 store 및 모델의 판정과 멱등 쓰기를 검사한다.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/infra/openfga-stores.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'openfga-stores' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see openfga-stores harness output above"

# 1p. runbooks (T114 · T106) — tests/scripts/runbooks.tests.ps1: docs/runbooks 런북 8종의 정적 계약(다섯 절 · 필수 어구 · 낡은 문장 0 · 색인 ·
#     상호 링크 · incident-response 앵커 ↔ infra/grafana/alert-rules.json runbook_url 교차 대조 ir-10 — 파일이 없으면 FAIL). 1n과 같은 규율:
#     SKIP 없이 fail closed, exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS(빈 출력 = FAIL).
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/runbooks.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'runbooks' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see runbooks test output above"

# 1q. grafana-config (T099) — tests/scripts/grafana-config.tests.ps1: infra/grafana 정적 계약(알림 13 · runbook_url 절대 접두 + #<slug> · kebab
#     변환기 바이트 일치 · Vault deny 경계 · 대시보드 · 비밀 0) + tofu fmt -check · backend.tf를 뺀 사본의 init -backend=false · validate(자격 0 ·
#     자식 HOME 계열 임시 · ^TF_ 변수 제거). tofu가 PATH에 없으면 fmt · validate 사례가 FAIL(SKIP 없음). 사본에 provider 캐시가 없으면 init이
#     registry에서 받는다(네트워크). 1p와 같은 규율: exit 0 이면서 요약 줄 'N passed, 0 failed'가 있어야 PASS.
$o = pwsh -NoProfile -ExecutionPolicy Bypass -File tests/scripts/grafana-config.tests.ps1 2>&1 | Out-String
$c = $LASTEXITCODE
Write-Host ($o.TrimEnd())
Check 'grafana-config' ($c -eq 0 -and $o -match '(?m)^\d+ passed, 0 failed\r?$') "exit=$c; see grafana-config test output above"

# 2. CLAUDE.md <= 200 lines
$n = if (Test-Path CLAUDE.md) { (Get-Content CLAUDE.md).Count } else { -1 }
Check "CLAUDE.md lines ($n) <= 200" ($n -ge 0 -and $n -le 200) 'missing or too long'

# 3. settings.json parses; skillOverrides covers every speckit-* skill; hooks registered
$s = $null
if (Test-Path .claude/settings.json) { $s = Get-Content .claude/settings.json -Raw | ConvertFrom-Json }
$skills = (Get-ChildItem .claude/skills -Directory | Where-Object Name -like 'speckit-*').Name
$missing = @($skills | Where-Object { -not ($s -and $s.skillOverrides -and $s.skillOverrides.$_ -eq 'name-only') })
Check 'skillOverrides name-only for every speckit-*' ($s -and $missing.Count -eq 0) ($missing -join ', ')
Check 'hooks registered (UserPromptSubmit + PreToolUse Skill)' ($s -and $s.hooks.UserPromptSubmit.Count -ge 1 -and $s.hooks.PreToolUse[0].matcher -eq 'Skill') 'settings.json missing or hooks not registered'

# 4. Korean mirror coverage (SC-005)
$pairs = @{
    'CLAUDE.md'                                = 'docs/kr/CLAUDE_kr.md'
    'AGENTS.md'                                = 'docs/kr/AGENTS_kr.md'
    '.specify/memory/constitution.md'          = 'docs/kr/constitution_kr.md'
    '.claude/agents/tester.md'                 = 'docs/kr/agents/tester_kr.md'
    '.claude/skills/approval-review/SKILL.md'  = 'docs/kr/skills/approval-review_kr.md'
    '.claude/skills/finish/SKILL.md'           = 'docs/kr/skills/finish_kr.md'
    '.claude/rules/specs.md'                   = 'docs/kr/rules/specs_kr.md'
    '.claude/rules/docs.md'                    = 'docs/kr/rules/docs_kr.md'
    '.claude/rules/content.md'                 = 'docs/kr/rules/content_kr.md'
}
$nomirror = @($pairs.Keys | Where-Object { -not (Test-Path $pairs[$_]) })
Check 'kr mirrors present (9)' ($nomirror.Count -eq 0) ($nomirror -join ', ')

# 5. constitution has no template placeholders
$ph = @(Select-String -Path .specify/memory/constitution.md -Pattern '\[[A-Z_0-9]+\]' -AllMatches)
Check 'constitution placeholders = 0' ($ph.Count -eq 0) (($ph | ForEach-Object { $_.Line }) -join ' | ')

# 6. canonical-language header on every agent file
$nohdr = @($pairs.Keys | Where-Object { -not (Test-Path $_) -or -not (Select-String -Path $_ -Pattern 'Canonical language: English' -Quiet) })
Check 'canonical-language headers (9)' ($nohdr.Count -eq 0) ($nohdr -join ', ')

# 7. tasks template override active
$resolved = pwsh -NoProfile -File .specify/scripts/powershell/resolve-template.ps1 tasks-template
Check 'tasks-template override (MANDATORY, no OPTIONAL)' ((($resolved | Select-String 'MANDATORY').Count -ge 7) -and (($resolved | Select-String 'OPTIONAL').Count -eq 0)) ''

# 8. every feature dir is indexed in specs/README.md
$dirs = (Get-ChildItem specs -Directory | Where-Object Name -match '^\d{3,}-').Name
$idx = if (Test-Path specs/README.md) { Get-Content specs/README.md -Raw } else { '' }
$unindexed = @($dirs | Where-Object { $idx -notmatch [regex]::Escape($_) })
Check 'specs/README.md indexes every feature' ($unindexed.Count -eq 0) ($unindexed -join ', ')

# 9. mirrors keep English headings (translate prose only)
$badHeadings = @()
foreach ($src in $pairs.Keys) {
    $mir = $pairs[$src]
    if (-not (Test-Path $src) -or -not (Test-Path $mir)) { continue }
    $srcH = @(Select-String -Path $src -Pattern '^#{1,6} ' | ForEach-Object { $_.Line.Trim() })
    $mirText = Get-Content $mir -Raw
    foreach ($h in $srcH) { if ($mirText -notmatch [regex]::Escape($h)) { $badHeadings += "$mir lacks '$h'" } }
}
Check 'mirrors keep English headings' ($badHeadings.Count -eq 0) ($badHeadings -join '; ')

Write-Host ''
if ($script:fail -eq 0) { Write-Host 'ALL PASS'; exit 0 } else { Write-Host "$($script:fail) FAILED"; exit 1 }
