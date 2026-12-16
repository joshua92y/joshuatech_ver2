> 번역본(편의용). 정본은 영어 원본 `CLAUDE.md`이며 충돌 시 영어가 우선한다. 동기화: /finish. (2026-08-27 재동기화)

> (정본은 `AGENTS.md`를 import한다)

# CLAUDE.md — how Claude works in this repository

## Prerequisites
- superpowers 플러그인은 사용자 레벨에서 정확히 하나만 활성화한다: `superpowers@superpowers-dev` (5.1.0). `superpowers@claude-plugins-official`은 비활성 상태로 유지한다(SessionStart 훅을 이중으로 주입하기 때문).
- Spec Kit CLI(`specify`, `uv`로 설치, `~/.local/bin`)는 초기화, 업그레이드, 확장 관리에만 필요하다; 일상적인 명령에는 `.specify/scripts/powershell/*.ps1`을 사용한다.
- 훅은 `pwsh -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PROJECT_DIR}/.claude/hooks/<name>.ps1"`로 실행된다(Windows에서 훅 셸은 Git Bash); PowerShell 7이 PATH에 있어야 한다.

## Tool boundaries
- **Spec Kit owns WHAT**: constitution, `specs/NNN-slug/{spec,plan,tasks,research,…}`, analyze, converge, archive. `speckit-*` 스킬은 이름만 노출된다(설정 `skillOverrides`: 설명을 숨겨 자동으로 발동하지 않게 함); 사용자가 요청하거나 아래 lifecycle 단계가 요구할 때만 호출하고 — 추측으로 사용하지 않는다.
- **superpowers owns HOW**: brainstorming(아키텍처 수준 인테이크에만), test-driven-development, subagent-driven-development, requesting-code-review, receiving-code-review, finishing-a-development-branch, using-git-worktrees, systematic-debugging, verification-before-completion.
- **This repository owns the gates**: `tester` 에이전트, `/approval-review`, `/finish`, 그리고 `.claude/hooks/`의 훅들.
- `speckit-implement`는 사용하지 않는다; superpowers subagent-driven-development가 `tasks.md`를 실행한다.
- superpowers `writing-plans`는 사용하지 않는다; `tasks.md`가 유일한 구현 계획이다(유일한 예외는 `specs/001-claude-setup/plan.md`였다).
- brainstorming을 사용하는 경우, 설계 결과는 Spec Kit spec-template 형식으로 `specs/NNN-slug/spec.md`에 저장한다: `.specify/scripts/powershell/create-new-feature.ps1 -ShortName <slug> -Json`을 실행해 디렉터리를 할당하고, 그 `spec.md`를 채운 다음 `/speckit-plan`으로 이어간다.
- 서브에이전트에는 태스크 단위와 관련 섹션만 전달한다 — spec이나 plan 파일 전체를 전달하지 않는다.
- `/speckit-tasks`: 해석된 템플릿(`.specify/templates/overrides/tasks-template.md`)은 테스트가 MANDATORY라고 명시하며, 이것이 생성된 스킬 프롬프트의 "tests optional" 문구보다 우선한다. 모든 user story phase는 테스트 우선 task와 `tester`용 E2E task 하나를 갖는다.
- 훅은 `${CLAUDE_PROJECT_DIR}`로 스크립트를 찾으므로 `cd`에도 살아남는다; 그래도 명령의 상대 경로가 유효하도록 `cd`보다 `git -C`와 절대 경로를 선호한다.
- 계획 전에는 `.specify/memory/constitution.md`를, 아키텍처 변경 전에는 `docs/decisions/`를 읽는다.

## Lifecycle
1. 인테이크: `/speckit-specify "<description>"`(git 확장이 브랜치 `NNN-slug`를 생성) → 모호한 경우 `/speckit-clarify`. 아키텍처 수준 작업: superpowers brainstorming → 위와 같이 spec.md.
2. 계획: `/speckit-plan` → `/speckit-checklist` → `/speckit-tasks`.
3. 승인: 사용자가 승인하면 먼저 `/approval-review`를 실행한다; 사용자가 확인한 뒤에만 `**Status**: Approved`로 설정한다.
4. 빌드: `tasks.md`에 대해 superpowers subagent-driven-development를 수행한다(TDD, 태스크별 리뷰, 태스크당 커밋 하나, `[X]` 체크).
5. 수렴: `/speckit-converge`가 Converged를 보고할 때까지 반복한다.
6. 검증: 기능 디렉터리, spec의 User Scenarios 섹션, 테스트 명령을 전달해 `tester` 에이전트를 파견한다.
7. 마무리: `/finish`를 실행한 뒤, 기능 브랜치에서 `superpowers:finishing-a-development-branch`를 실행한다(finish-gate 훅이 finish 산출물이 존재할 때까지 이를 거부한다).
8. 병합 후: `/speckit-archive-run specs/<NNN-slug>`를 실행해 `.specify/memory/`가 병합된 기능을 반영하게 한다; spec의 Status를 Done으로 설정하고 `specs/README.md`를 재생성한다.

## Active feature resolution
`SPECIFY_FEATURE_DIRECTORY` → 현재 브랜치 `NNN-slug` ↔ `specs/<branch>/` → `.specify/feature.json`(일관성 검사 용도일 뿐, 그 자체로 기능을 확정하지 않는다). 출처들은 서로 일치해야 하며, 어느 것도 확정되지 않으면 질문한다. `feature.json`은 체크아웃별 편의 도구일 뿐 기록이 아니다; 기록은 git 브랜치와 `specs/<feature>/`이다.

## Project-owned hooks, skills, agents
| Item | Location | Role |
|---|---|---|
| approval-review hook | `.claude/hooks/approval-review.ps1` (UserPromptSubmit) | 승인 키워드가 감지되면 먼저 `/approval-review`를 실행하라고 안내한다 |
| finish-gate hook | `.claude/hooks/finish-gate.ps1` (PreToolUse, Skill) | 최신 finish 리뷰가 Approved이고 `report.md` + study note가 존재할 때까지 마무리를 거부한다 |
| tester-write-guard | `.claude/hooks/tester-write-guard.ps1` (tester PreToolUse) | tester는 저장소 내부의 테스트 경로에만 쓸 수 있다 |
| `/approval-review` | `.claude/skills/approval-review/` | 다섯 개의 경계 서브에이전트 → `reviews/*-approval.md` |
| `/finish` | `.claude/skills/finish/` | report, study note, CHANGELOG, 미러, 네 개의 경계 서브에이전트 → `reviews/*-finish.md` |
| `tester` | `.claude/agents/tester.md` | 사용자 스토리별 E2E, PASS/FAIL/SKIP 보고 |
| rules | `.claude/rules/{specs,docs,content}.md` | 경로 기반 형식과 계약 |

게이트는 산출물의 존재 여부와 경로 형태만 검사하며 출처(provenance)는 검사하지 않는다; 수동으로 하는 `git merge`/`gh pr merge`는 이를 우회한다 — `finishing-a-development-branch` 외의 방식으로는 병합하지 않는다. 훅 테스트: `pwsh -NoProfile -File tests/hooks/run-hook-tests.ps1`. 전체 점검: `pwsh -NoProfile -File tests/run-all.ps1`.

## Language
에이전트 파일(이 파일, `AGENTS.md`, constitution, rules, agents, 프로젝트 스킬)은 영어로 작성하며 `docs/kr/`에 미러를 둔다. 대화, spec, plan, 보고서, 학습 노트, 코멘트는 한국어로 작성한다. 식별자, 슬러그, 파일명은 영어/ASCII를 사용한다.

## Documentation index
`docs/README.md`.

## Active Technologies
- PowerShell 7.6.5(`pwsh`) — 훅·테스트·저장소 스크립트(`.claude/hooks/*.ps1`, `tests/**/*.ps1`, `scripts/*.ps1`)
- Spec Kit `specify` 1.0.2.dev0(통합 `claude`, 스크립트 `ps`) + 확장 git·agent-context·archive
- superpowers 5.1.0(`superpowers@superpowers-dev`, 유일하게 활성화된 superpowers 플러그인)
- SP-1 스택(결정 기록 = ADR 0002–0010): Node 24 + pnpm 10 workspace(apps/web·packages) · Python 3.13 + uv(Django 6.1/Ninja 1.7 pod)
- OpenTofu(oci·cloudflare·vault·grafana) · K3s v1.36.4 + Argo CD 3.5.2 GitOps(platform-gitops 저장소)

## Project Structure
레이아웃 표는 `AGENTS.md`(위에서 import). 그 이후 추가된 것: `scripts/`(`update-specs-index.ps1`), `tests/scripts/`(그 테스트와 픽스처), `specs/002-smoke/`; SP-1(003): `apps/ packages/ templates/ infra/ e2e/`(AGENTS.md Layout 행 참고), 경로 기반 규칙 `.claude/rules/{web,django-pod,fastapi-pod,infra,events}.md`, 빌더 에이전트 `.claude/agents/{web,api,infra}-builder.md`.

## Commands
명령 표는 `AGENTS.md`. 머지된 feature 아카이브: `/speckit-archive-run specs/<NNN-slug>`.
specs 인덱스 재생성: `pwsh -NoProfile -File scripts/update-specs-index.ps1`(fail-closed, 멱등; `tests/run-all.ps1`의 `specs-index-fresh` 검사가 실제로 실행하므로 낡은 `specs/README.md`는 FAIL이 나면서 부작용으로 재생성된다 — 결과를 커밋한다).
플랫폼 테스트(agent-view 게이트; `KUBECONFIG` 없으면 SKIP 요약): `pwsh -NoProfile -File tests/platform/run-platform-tests.ps1`.
SP-1 툴체인 진입점: pnpm(`pnpm install`, `pnpm -r test`), uv(`uv sync`), OpenTofu(`tofu -chdir=infra/<stack> plan`); 정본 명령 표는 `AGENTS.md`다.

## Recent Changes
- specs/002-smoke: specs 인덱스 재생성 스크립트(`scripts/update-specs-index.ps1`, fail-closed·원자적·멱등) + 40 단언 하네스 + run-all 검사 `scripts`/`specs-index-fresh`; 첫 전체 lifecycle 실주행(approval-review → SDD → converge → tester → finish)
- specs/001-claude-setup: SP-0 도구화 — Spec Kit + superpowers + 저장소 게이트(훅/스킬/tester/규칙/테스트), 문서 정책, 스모크 feature 002 머지

## Known Issues & Gotchas
### ⚠️ Two superpowers plugins enabled at once
**Issue:** SessionStart에 `using-superpowers`가 두 번 주입되고, 두 플러그인 버전이 하나의 네임스페이스를 두고 충돌했다.
**Root Cause:** `superpowers@superpowers-dev`(5.1.0)와 `superpowers@claude-plugins-official`(6.x)이 같은 플러그인 이름으로 각각 SessionStart 훅을 등록한다.
**Prevention Rule:** superpowers 플러그인은 정확히 하나(`superpowers@superpowers-dev`)만 활성화한다; 플러그인을 바꾼 뒤에는 `~/.claude/settings.json`의 `enabledPlugins`를 확인한다.

### ⚠️ `skillOverrides: user-invocable-only` breaks skill chaining
**Issue:** `/speckit-specify`가 `speckit-git-feature`를 호출하지 못했고, 컨트롤러도 override된 스킬을 하나도 호출할 수 없었다.
**Root Cause:** `user-invocable-only`는 자동 발동만이 아니라 모델 측 `Skill` 호출 전부를 막는다; `name-only`만이 설명을 숨기면서 호출은 가능하게 둔다.
**Prevention Rule:** 명시적으로만 써야 하는 스킬에는 `name-only`를 쓴다; 다른 스킬이나 컨트롤러가 호출하는 스킬에 `user-invocable-only`를 쓰지 않는다.

### ⚠️ adrkit does not install on Spec Kit 1.0.x
**Issue:** `specify extension add adrkit`이 실패한다; SP-0의 ADR은 MADR 형식으로 수작성했다.
**Root Cause:** adrkit 0.1.2는 `spec-kit >=0.13,<0.16`을 선언하고, 별도의 npm `@adrkit/cli`가 필요하며, ADR 경로를 `ADRKIT_DIR`에서만 읽는다.
**Prevention Rule:** 확장을 계획에 넣기 전에 `specify extension info <name>`으로 `spec-kit` 범위를 확인한다; adrkit은 게이트가 풀릴 때까지 Tier 2에 둔다.

### ⚠️ `.specify/feature.json` disagreeing with the branch
**Issue:** `feature.json`이 현재 `NNN-slug` 브랜치와 다른 feature를 가리키면(머지 직후가 전형적) finish-gate가 `finishing-a-development-branch`를 거부한다.
**Root Cause:** `feature.json`은 `create-new-feature.ps1`이 쓰는 gitignore된 체크아웃별 파일이라, 브랜치는 바뀌어도 이 파일은 바뀌지 않는다.
**Prevention Rule:** feature는 `SPECIFY_FEATURE_DIRECTORY` 또는 브랜치에서 해석하고 `feature.json`은 일관성 검사로만 취급한다; 머지 뒤에는 삭제한다.

### ⚠️ Hook tests that treat "no output" as allow
**Issue:** 훅이 크래시해도 하네스 단언 6개가 통과했다 — 크래시한 PreToolUse 훅도 아무것도 출력하지 않기 때문이다.
**Root Cause:** 단언이 종료 코드가 아니라 stdout만 검사했다; 경로 가드도 정규화 전에는 `tests/../src`와 저장소 접두 충돌을 허용했다.
**Prevention Rule:** 모든 "allow" 단언은 종료 코드 0과 빈 출력을 함께 요구한다; 가드는 `GetFullPath`로 정규화하고 `<root>/` 접두를 요구한다; 게이트 로직은 fail-closed, 입력 파싱만 fail-open.

### ⚠️ PowerShell `-ceq` is a culture-sensitive comparison
**Issue:** UTF-8 BOM만 있는 `specs/README.md`가 재생성된 텍스트와 같다고 비교되어 `update-specs-index.ps1`이 영원히 `(unchanged)`를 보고하고 다시 쓰지 않았다.
**Root Cause:** `-eq`/`-ceq`는 언어학적(불변 문화권) 비교라 U+FEFF 같은 "무시 가능" 코드 포인트를 건너뛴다; `c` 접두는 대소문자 구분만 바꿀 뿐 ordinal 비교로 만들지 않는다.
**Prevention Rule:** 파일 내용·경로·식별자는 `[string]::Equals($a, $b, [StringComparison]::Ordinal)`로 비교한다; 멱등성·"unchanged" 검사가 문자열 동등성에 기대면 BOM-only 픽스처를 하네스에 추가한다.

### ⚠️ `[IO.Path]::GetFullPath` resolves against the .NET cwd, not `$PWD`
**Issue:** `update-specs-index.ps1`에 넘긴 상대 `-Root`가 `Set-Location`을 따라가지 않는 프로세스의 .NET 작업 디렉터리 기준으로 해석되어 엉뚱한 트리를 훑었다.
**Root Cause:** PowerShell은 자기 위치(`$PWD`)를 `[Environment]::CurrentDirectory`와 별도로 유지하고, `GetFullPath`·`File.*` 등 모든 .NET 경로 API는 후자를 쓴다.
**Prevention Rule:** 사용자가 준 상대 경로는 .NET I/O 전에 `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($p)`로 해석한다; `GetFullPath`는 이미 절대인 경로에만 쓰고(위 훅 가드처럼), 스크립트 루트 기본값은 cwd가 아니라 `$PSScriptRoot`에서 잡는다.

### ⚠️ Bash tool mangles large Korean heredocs and collapses backslash pairs
**Issue:** 한국어 spec/report 산문이나 정규식이 든 스크립트 텍스트를 Bash heredoc으로 쓰면 텍스트가 깨지고 백슬래시 두 개가 하나로 접혀 패턴이 조용히 망가졌다.
**Root Cause:** Bash 도구의 따옴표 처리 계층이 백슬래시를 재해석하고 긴 멀티바이트 heredoc을 안정적으로 왕복시키지 못한다(002-smoke 중 Windows / Git Bash에서 관찰).
**Prevention Rule:** 한국어 문서와 정규식·백슬래시 경로가 든 파일은 Write/Edit 도구로 쓴다; Bash는 명령 실행에만 쓴다. 정규식 편집은 diff를 눈으로 보지 말고 하네스를 돌려 검증한다.

### ⚠️ Test harnesses reach the real operator home and environment
**Issue:** 하네스 실행이 운영자의 실제 홈이나 환경에 세 번 닿았다: 실제 환경으로 돌린 리뷰 탐침이 pytest `-vv` 실패 출력에 세션 토큰을 남겼고(T072), 변이 실행이 실제 `~/.cloudflared` Access 토큰 캐시를 지웠을 가능성이 크며(T103, 2026-12-11), 하네스가 자식 환경 변수 전체를 `name=value`로 결과 파일 수백 개에 썼다(T098, 2026-12-16).
**Root Cause:** 자식 프로세스는 부모의 홈 변수와 환경 전체를 물려받는다; 시험 대상 코드의 가드를 지운 변이는 실제 홈 아래 기본 경로로 떨어지고, 진단 출력은 환경에 든 것을 그대로 되풀이한다.
**Prevention Rule:** 저장소 스크립트나 그 변이를 돌리는 하네스는 자식의 `HOME`, `USERPROFILE`, `APPDATA`, `LOCALAPPDATA`, `OneDrive*`를 픽스처 디렉터리로 돌리고, 자식 환경을 허용 목록으로 만들며, 값 대조는 자식 안에서 하고 환경 값을 결과 파일에 쓰지 않는다; 그리고 실제 홈 목록(이름·시각)이 전후로 같은지, 부모에만 심은 표지 값이 작업 폴더 어디에도 없는지를 자기검사한다.

### ⚠️ PowerShell splits unquoted `-flag=value.ext` native arguments
**Issue:** `tofu plan -out=t099.tfplan`이 tofu에 `-out=t099`와 `.tfplan` 두 인자로 전달됐다(T099 실측; 같은 `-out=` 분리는 T044에서 이미 기록됐다).
**Root Cause:** PowerShell은 하나의 `-`로 시작하는 따옴표 없는 네이티브 명령 인자를 첫 `.`에서 끊고 나머지를 따로 넘긴다(`-chdir=../infra`는 `-chdir=` + `../infra`가 된다); `.`이 없는 인자, `--name=x.y`, `-name:x.y`는 통째로 전달된다.
**Prevention Rule:** 스크립트와 운영자 블록에서 값을 싣는 대시 접두 네이티브 인자는 전부 따옴표로 감싼다(`"-out=t099.tfplan"`, `"-chdir=$dir"`); 확실하지 않으면 먼저 `cmd /c echo`로 실제 인자 목록을 탐침한다.

### ⚠️ `ConvertFrom-Json` turns ISO timestamps into `DateTime`
**Issue:** JSON 시각이 PowerShell을 거친 뒤 인증서 만료 단언이 9시간 어긋났고(T049) 라이브 기록 시각도 그럴 뻔했다(T098); 시드 되읽기 블록은 날짜꼴 비밀 값이 변환되지 않은 채 비교되도록 `-DateKind String`이 필요하다(T045).
**Root Cause:** `ConvertFrom-Json`은 기본으로 ISO-8601 문자열을 `DateTime`(Kind `Utc`)으로 파싱한다; 그 텍스트 형태는 `Z`를 잃고(`12/16/2026 00:00:00`), 그것을 다시 파싱하면 Kind `Unspecified`가 되어 로컬 시각(+09:00)으로 읽힌다.
**Prevention Rule:** 값을 비교하거나 다시 내보내는 곳에서는 `ConvertFrom-Json -DateKind String`(pwsh ≥ 7.5)으로 파싱하고, 시각은 원문 문자열로 두었다가 `[DateTimeOffset]::Parse($s, [Globalization.CultureInfo]::InvariantCulture)`로 명시적으로 변환한다.

### ⚠️ OpenTofu plans mask sensitive nested blocks, but saved plan files are unencrypted
**Issue:** T099 Grafana plan에서 email·Discord contact point 블록은 주소나 URL 없이 `At least one attribute in this block is (or was) sensitive`만 보여, 그 줄을 요구한 검토 단계는 충족될 수 없었다; 한편 그 스택의 저장된 plan 파일에는 data 소스가 읽는 Discord webhook URL이 암호화 없이 들어간다.
**Root Cause:** provider가 그 설정을 sensitive 속성을 품은 set 중첩 블록으로 모델링하고, OpenTofu는 읽기용 plan에서 그런 블록을 통째로 가린다; 저장된 plan 파일은 data 소스가 읽은 값까지 담은 갱신된 상태 사본도 함께 싣고, 이 저장소의 어느 스택도 OpenTofu 상태·plan 암호화를 설정하지 않는다.
**Prevention Rule:** 가려진 블록은 가림 줄 자체와 입력값에 대한 별도의 비밀 아닌 확인으로 검토하고, plan이 보여 줄 수 없는 줄을 요구하지 않는다. 저장된 plan 파일은 모두 민감 자료로 다룬다: 그 `tofu show -json` 출력은 기계 판정을 위해 메모리에서만 읽고(break-glass J, `tests/infra/tofu.tests.ps1`) 화면에 찍거나 파일·로그·보고서에 쓰지 않으며, data 소스로 비밀을 읽는 plan(`infra/grafana`)은 메모리에서도 들여다보지 않는다; 파일은 모든 갈래(성공·plan 오류·apply 오류·중단)에서 지운다.

### ⚠️ OCI's S3-compatible API is documented to reject default AWS SDK checksums
**Issue:** Oracle의 백엔드 안내서와 barman-cloud 플러그인 문서가 OCI Object Storage S3 호환 엔드포인트에 체크섬 해제 설정을 요구하므로, 모든 `backend "s3"`와 CNPG barman 사이드카가 그 설정을 달고 있다; OpenTofu 상태는 잠금 없이 돌고, 실제로 돌려 본 것은 그 설정 경로뿐이다(T007 `init -migrate-state`, T053 첫 베이스 백업) — 기본값은 한 번도 재지 않았다.
**Root Cause:** 최신 AWS SDK는 기본으로 CRC 체크섬을 붙인다(barman과 AWS CLI 아래의 boto3/botocore ≥ 1.36; upstream 보고는 Terraform 1.11.2+에서 env 해제가 필요했다고 하지만 OpenTofu 1.12에서의 필요 여부는 재지 않았다). 그리고 `use_lockfile`은 조건부 쓰기(`If-None-Match`)가 필요한데, 호환 API는 그 지원을 문서화하지 않았다(oracle/terraform-provider-oci#2323, 여기서도 재지 않음).
**Prevention Rule:** 셸이나 컨테이너 env에 `AWS_REQUEST_CHECKSUM_CALCULATION=when_required`를 두고(barman이나 AWS CLI가 도는 곳에는 `AWS_RESPONSE_CHECKSUM_VALIDATION=when_required`도), 모든 `backend "s3"`에 `skip_s3_checksum = true`와 `use_lockfile = false`를 유지하며, 한 상태에 plan이나 apply를 동시에 둘 돌리지 않는다; 해제 설정을 빼거나 `use_lockfile`을 켜는 것은 운영자가 스크래치 키로 실측한 뒤에만 한다(env 없이 쓰기 한 번; `aws s3api put-object --if-none-match '*'` 두 번).

### ⚠️ Helm chart values are version-bound, and open schemas swallow typos
**Issue:** 승인된 T038 문면은 Traefik 액세스 로그 하위 키를 upstream 41.x 철자(`defaultMode`, `statusCodes: [...]`)로 적었지만, K3s 번들은 chart 40.1.x이고 이 판은 그 키를 소문자로 쓴다(`logs.access.filters.statuscodes: "400-599"`); 그 닫힌 `filters` 블록은 camelCase를 거부하는 반면, 열린 스키마(vault-helm, External Secrets, Reloader; Authentik은 스키마 없음) 아래의 오타 키는 exit 0으로 렌더되고 조용히 무시된다.
**Root Cause:** values 키는 실제로 배포되는 chart 버전에 속하고, `values.schema.json`은 `additionalProperties: false`를 둔 곳에서만 오타를 잡으며, K3s 번들 chart에서는 `HelmChart` `spec.set` 값이 `HelmChartConfig` `valuesContent`보다 우선한다.
**Prevention Rule:** 키 이름은 최신 문서가 아니라 핀한 chart 자신의 `values.yaml`/`values.schema.json`에서 가져오고, chart 기본값도 명시하며, 렌더된 매니페스트(번들 chart는 라이브 Deployment args)를 정적 검사로 단언한다 — 렌더 성공은 아무것도 증명하지 않는다.

### ⚠️ Origin mTLS (Cloudflare AOP) refuses every connection that bypasses Cloudflare
**Issue:** T043이 Traefik 기본 `TLSOption`을 `RequireAndVerifyClientCert`로 바꾼 뒤로 Cloudflare 엣지에서 오지 않은 TLS 연결은 전부 핸드셰이크에서 거절된다: T043 이전 기준으로 `200`을 기대하던 노드 내부 `curl` 프로브는 이제 설계대로 실패하고, 공개 호스트명으로 오리진에 직접 닿는 클러스터 내부 호출자나 업타임 체크도 마찬가지다.
**Root Cause:** origin-pull 클라이언트 인증서를 제시하는 것은 Cloudflare 엣지뿐이고, 기본 `TLSOption`은 모든 websecure 라우터에 걸린다; CA Secret이 없거나 이름이 틀리면 Traefik이 그 옵션을 만들지 못해(`CAFiles is required`) 모든 websecure 라우터가 깨지는데도 파드는 Ready(liveness는 평문 포트 `/ping`)이고 helm Job은 성공한다.
**Prevention Rule:** 클러스터 내부 호출은 공개 호스트명이 아니라 Service DNS(`<service>.<namespace>.svc`)를 쓴다; 클러스터 내부 호출의 예외는 Cloudflare를 거치는 Argo CD와 Vault의 `auth.` OIDC discovery 호출뿐이다(FR-046). `clientAuth`는 CA Secret → `VerifyClientCertIfGiven`(액세스 로그의 `TLSClientSubject` 확인) → `RequireAndVerifyClientCert` 순서로만 바꾸고, 443 상태는 파드 Ready가 아니라 엣지 응답으로 판정한다.

### ⚠️ OpenNext on Workers: page GETs are Worker calls, and the build is Linux-only
**Issue:** 모든 페이지 GET과 모든 기본 `next/link` 프리페치(링크당 2건 — 링크 4개짜리 페이지가 가드의 30초 10건 중 9건에 닿았다)가 과금되는 Worker 호출이고, 로컬 Windows `opennextjs-cloudflare build`는 "Bundling the OpenNext server" 단계에서 `Access is denied`로 실패했다.
**Root Cause:** OpenNext는 프리렌더 페이지를 정적 자산이 아니라 Worker에서 서빙하고, `assets.run_worker_first`에 넣은 경로는 무료 자산 경로를 건너뛰며, OpenNext는 Windows 빌드를 보장하지 않는다(ADR 0004, ADR 0011).
**Prevention Rule:** `run_worker_first`에는 `/api/*`만 넣고, `next/link`는 `prefetch={false}`를 유지하며(프리페치를 켜는 것은 사용자 결정), 아이콘은 `public/`에서 서빙한다; Worker 빌드와 측정은 Linux 컨테이너나 CI에서만 한다 — Windows 결과는 권위가 없다.

<!-- SPECKIT START -->
For additional context about technologies to be used, project structure,
shell commands, and other important information, read the current plan
at specs/003-platform-foundation/plan.md
<!-- SPECKIT END -->
