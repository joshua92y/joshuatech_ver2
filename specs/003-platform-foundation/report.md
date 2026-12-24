# Report 003-platform-foundation

> 초안(T117 — 2026-12-16 · /finish가 완성) — 실측 칸은 비어 있다

## Summary

SP-1 — JoshuaTech v2의 플랫폼 기반이다. 웹은 Cloudflare Workers(Next.js + OpenNext lean · BFF)에서 돌도록 만든다(배포 T093 · apex 전환 T094 — 초안 시점에는 로컬 완결). API는 OCI A1 2노드 K3s(노드 A `role=platform` · 노드 B `role=data`)와 Argo CD GitOps(별도 공개 저장소 `platform-gitops`)에서 돈다. 이 feature는 OpenTofu 스택 넷(`infra/oci` · `infra/cloudflare` · `infra/vault` · `infra/grafana`)과 노드 부트스트랩 스크립트, Cloudflare 엣지(Access · AOP · Tunnel · WAF · Rate Limiting · R2 선언), HashiCorp Vault(OCI KMS auto-unseal) + External Secrets Operator + Reloader, CNPG(Postgres 18) · Strimzi Kafka(KRaft 1노드) · Dragonfly, Django pod 템플릿(`templates/django-pod`)과 공통 라이브러리(`packages/django-common` · `packages/events`), 첫 pod `identity-admin`(dev · prod 라이브), 콘텐츠 로더(`packages/content`) · 웹 스캐폴드 · BFF(`apps/web` — 로컬 완결), 에이전트 계층(경로 규칙 · 빌더 에이전트 · k8s-security 경계), 런북 8종을 만든다. 내구적 결정은 ADR 0002–0010(US1)과 ADR 0011(웹 프레임워크 판 고정 — 2026-11-30)에 있다.

초안 시점(2026-12-16)에 `tasks.md` 119개 중 96개가 체크됐다. 끝난 스토리는 US1(결정 문서) · US9(에이전트 계층) · US2(클러스터 · GitOps · 인그레스 · 시크릿) · US3(데이터 · 이벤트) · US6(pod 템플릿 · 공통 라이브러리 · identity-admin)이고, 다섯 모두 tester E2E PASS다. 진행 중인 것은 US4(시험 먼저 T077–T079 끝 · Authentik T080과 OpenFGA T082는 설계 · 빌드를 마치고 gitops 머지를 기다림 · T081 · T083–T085 미착수) · US5(시험 먼저 · 로더 · 스캐폴드 · BFF 끝 — 배포 · 도메인 전환 · E2E 남음) · US7(시험 먼저 T096 · T097 끝 · 수집기 T098과 대시보드 · 알림 T099 진행) · US8(시험 먼저 T103 끝) · Polish(런북 T114 끝)다.

검증 후 결정(VD) 9건 중 다섯이 확정됐다 — VD-3 · VD-4 · VD-5 · VD-7(뒷부분)은 옵션 A, VD-9는 기본 가정(Reloader scoped 모드)이다. VD-1(T081) · VD-2(T093) · VD-6(관찰 중) · VD-7(앞부분 — 착수 판단 옵션 A, T098 tick 때 확정) · VD-8(관찰 전용)이 남았다.

경과: 승인(2026-09-02 · approval-review 3라운드) → 노드 2대 재이미지 · K3s(09-04) → Argo CD · AppProject · NetworkPolicy(09-07 – 09-08) → 와일드카드 인증서 · AOP 강제(09-10 – 09-14) → Vault · ESO · Reloader(09-17 – 09-29) → US2 E2E(10-07) → CNPG · Kafka · Dragonfly(10-08 – 10-22) → US3 E2E(11-02) → django-common · 템플릿 · identity-admin(11-02 – 11-16) → 첫 main 통합(PR #1 · 11-17 — 사용자 결정 UD-1 「T074 한정 단계 통합」) → identity-admin dev · prod 첫 배포(11-19 – 11-20) → US6 E2E(11-23) → 웹 시험 먼저 · 로더 · 스캐폴드 · BFF(11-26 – 12-03) → 런북 8종(12-14) → 관측 검사(12-16). 과제마다 설계 문서(`design/`) → 하위 에이전트 빌드 → 독립 리뷰 · 변이 시험 → 운영자 창 라이브 → tick 순서로 진행했고, 과제별 학습 로그는 `content/tmp/003-*`(디렉터리 62 · 101편)에 있다.

## Changes Made

기준(초안 시점): `git diff --shortstat 93c7469 HEAD` — `93c7469` = 003 분기점(SP-0 마감 main), HEAD = `c0a3810`(2026-12-16). **1,066 files changed, +274,160 / −43**, 커밋 450개(docs 319 · feat 49 · test 34 · fix 32 · chore 13 · ci 3 · 머지 커밋 0). 중간 통합 PR #1이 `85b3c81`까지를 main에 머지했다(merge commit `9fd9f2c` · 2026-11-17). 기능 브랜치는 이어 쓰며 /finish가 마감 HEAD로 다시 잰다. 별도 저장소 `platform-gitops`의 변경은 PR 단위로 과제 기록(`design/build-notes.md` · 런북 bootstrap §3)에 있고, PR 목록은 /finish가 모은다. 승인 뒤 바뀐 feature 문서는 `tasks.md`(체크박스 · VD 결과 줄) · `contracts/` 8종 · `data-model.md` · `quickstart.md`뿐이다(과제마다 「계약 먼저」 보정 — 표식 「Tnnn 보정 YYYY-MM-DD」). `spec.md` · `plan.md` · `research.md`는 승인본 그대로다.

### 영역별 변경량(초안 시점 · `git diff --numstat` 집계)

| 영역 | 파일 | 줄 |
|---|---|---|
| `specs/003-platform-foundation/`(spec · plan · tasks · research · contracts 8 · checklists 2 · reviews 3 · design) | 150 | +88,777 |
| `tests/`(platform · infra · scripts · agents · hooks · docs · decisions · memory · run-all) | 123 | +42,099 |
| `packages/`(django-common · content · events · authz) | 173 | +29,795 |
| `apps/identity-admin/` | 96 | +27,867 |
| `templates/django-pod/` | 88 | +23,055 |
| `apps/web/` | 85 | +17,295 |
| `e2e/` + `playwright.config.ts` | 50 | +8,987 |
| `infra/`(oci · cloudflare · vault · bootstrap · grafana) | 60 | +7,558 |
| `docs/`(decisions 10 · runbooks 9 · kr 17 · README) | 37 | +6,590 / −23 |
| `content/`(tmp 학습 로그 101 · study 2) | 103 | +5,710 / −3 |
| `.agents/` · `.codex/`(Codex 어댑터) | 56 | +5,097 |
| `scripts/`(backup-verify · ci 4 · codex 동기화) | 6 | +3,043 |
| `.github/workflows/`(ci · publish-pod) | 2 | +1,007 |
| `.claude/`(agents · rules · settings · skills) | 17 | +495 / −10 |
| 루트 · 기타(lock 2 · 워크스페이스 · Renovate · AGENTS/CLAUDE · `.specify/memory` 등) | 20 | +6,785 / −7 |

### Setup · Foundational(T001–T015 — 15/15)

| 과제 | 결과 | 커밋 |
|---|---|---|
| T001 | pnpm 10 · uv 워크스페이스 뼈대 · Node 24 핀 | `c566412` · 체크 `5edb781` |
| T002 | Renovate(`automerge: false`) · CI 골격(arm64 러너 · SHA 핀 · `--ignore-scripts` · `--locked`) | `93deb61` · `02c29d3` · `30394a7` · 체크 `747e350` |
| T003 | `platform-gitops` 저장소 · ruleset(PR 필수 · required check `validate` · 우회 주체 없음) · GitHub App · Environment `production` · auto-merge 허용(사용자 수동) — VD-5 최종 판정은 T074 | 체크 `83c3a6c` |
| T004 | 플랫폼 검사 러너(`agent-view` 신원 단언 · KUBECONFIG 없으면 SKIP) · run-all 슬롯 | `e098b1e` · `b2dfc87` · 체크 `5f074a0` |
| T005 | 런북 bootstrap §0(사용자 수동 준비 · 토큰 표) | `bbf70ac` 외 · 체크 `fa6d991` |
| T006 | 인프라 test-first(`tests/infra/tofu.tests.ps1` — 빨강 확인) | `daf1a77` · `ccd1c6c` · 체크 `071ae43` |
| T007 | OpenTofu S3 호환 원격 상태 | `fd7b60d` · `5b21df5` · 체크 `3a9015d` |
| T008 | 기존 OCI 리소스 import(인스턴스 2 · VCN · 서브넷 · IGW · RT · SL) | `caeaea3` · 체크 `7ddb768` |
| T009 | NSG 2종(443 ← Cloudflare IPv4만 · 클러스터 자기참조) · SL egress-only · reserved IP 2 · IPv6 미사용 | `a5a97a0` · 체크 `1994822` |
| T010 | 백업 버킷 · KMS(SOFTWARE · prevent_destroy) · 버킷별 IAM · 동적 그룹 · 예산 35 SGD + 알림 4 · IMDS v1 비활성 | `dbe428f` · `b020add` · 체크 `20a8b78` |
| T011 | Cloudflare 스택(zone strict · Access 앱 10 · 정책 5 · 서비스 토큰 4 · Rate Limiting · Managed WAF · 터널 · R2 · DNS) — VD-3 | `7f0f560` · `5650450` · 체크 `1fd9a75` |
| T012 | v1 배포 차단(워크플로 push 트리거 제거 · Render Auto-Deploy off · Cloudflare v1 토큰 폐기) | `a1b5058` · 체크 `fe5cb60` |
| T013 | 노드 B 재이미지 리허설(Ubuntu 24.04 · 부트 100 GB · 구 볼륨 삭제) | `4a57d3c` · `6899fee` · 체크 `93671be` |
| T014 | 노드 A 재이미지 + `infra/bootstrap/host-prep.sh`(멱등 — 두 노드 × 2회) · v1 SSH 키 무효화 | `d37e22e` · 체크 `d2df71c` |
| T015 | 코드 뼈대(events · authz 모델 · django-common · copier 템플릿 · content) | `afa0aa1` · 체크 `be9f2c0` |

### US1 — 결정 문서화(T016–T030 — 15/15)

| 과제 | 결과 | 커밋 |
|---|---|---|
| T016 · T017 | MADR 검사 · memory 문서 검사(test-first) | `1c70fd4` · `03b5a46` · `de85c19` · 체크 `121f5a8` |
| T018–T026 | ADR 0002 배포 원칙 · 0003 런타임 트랙 · 0004 웹 프레임워크 · 0005 백엔드 정책 · 0006 신원 · 인가 · 0007 데이터 소유 · 테넌시 · 0008 이벤트 백본 · 0009 검색 · 0010 시크릿 | `db0b2d1` · `c9237ef` · `6c0ee61` · `1bca15c` · `daf349a` · `6e900b3` · `52b41fc` · `a6f2a32` · `7642123`(보정 `1b4d7f8` · `31a73fa` · `ed04ae4`) · 체크 `4b6a294` · `7538a89` · `ada82ed` |
| T027 · T028 | `.specify/memory/product.md` · `architecture.md` | `288f913` · `e7591be` · `e0308f7` · 체크 `9ff01c3` |
| T029 | docs 색인 · specs 인덱스 · CLAUDE.md Active Technologies | `25266aa` · 체크 `0fbf6d5` |
| T030 | US1 E2E PASS | 체크 `e7f5efa` |

### US9 — 에이전트 계층(T108–T113 — 6/6)

| 과제 | 결과 | 커밋 |
|---|---|---|
| T108 | 에이전트 계층 검사(rules · builder · k8s-security · kr 미러) | `8277b1f` · 체크 `e9f013e` |
| T109 | 경로 스코프 규칙 5(web · django-pod · fastapi-pod · infra · events) | `0846b3f` · 체크 `03ac7cb` |
| T110 | 빌더 에이전트 3(web · api · infra) | `2e9b913` · 체크 `6c63145` |
| T111 | approval-review k8s-security 경계 확장(최초 추가는 승인 전 `b62138b`) | `bce003a` · 체크 `0ad39a6` |
| T112 | kr 미러 · AGENTS/CLAUDE 갱신 | `b074c62` · 체크 `8cdb3d1` |
| T113 | US9 E2E PASS(django-pod glob을 Django 파일 형상으로 한정한 `f8fe804` 뒤 재판정) | 체크 `789f16c` |

### US2 — 클러스터 · GitOps · 인그레스 · 시크릿(T031–T049 — 19/19)

| 과제 | 결과 | 커밋 |
|---|---|---|
| T031 · T032 · T034 | `cluster.tests.ps1` · `ingress.tests.ps1` · `reboot.tests.ps1`(test-first) | `496b1ca` · `a89e3e4` · `85b8b01` · `22cafa2` · `3021204` · `eef70e7` · 체크 `f67cfd8` · `dc8d54c` · `454a7e3` |
| T033 | gitops `tests/validate.sh`(계약 검사 8군 · 자기검사 30) — gitops PR #2 | 체크 `8457b07` |
| T035 | `infra/bootstrap/k3s-server.sh`(K3s v1.36.4+k3s1 · secrets-encryption · wireguard-native — 멱등 2회차 changes 0) | `e227aa6` · `b7d543f` · 체크 `c68729c` |
| T036 | `k3s-agent.sh`(노드 B 조인) · `platform-backup.sh` + timer(K3s 번들 · Vault 스냅샷 → age → 버킷) | `a0f3f08` · `2949782` · `ac9db59` · 체크 `db0548f` |
| T037 | system-upgrade-controller v0.20.1 + Plan 2종(채널 · 일요일 창 · pre-upgrade 백업 게이트) · 런북 §6 — gitops PR #6 | `c6ed225` · `1dabb52` · `724f36c` · 체크 `4ecd5ad` |
| T038 | Traefik HelmChartConfig(JSON 로그 · OTLP · web→websecure · Cloudflare trustedIPs) | `9669cce` · `31e3f94` · `81acfb2` · 체크 `57a6a25` |
| T039 | cloudflared 커넥터 2/2 · 터널 경유 SSH · K8s API · 임시 22 규칙 제거 | `23f307c` · `d8f4055` · 체크 `e375289` |
| T040 | Argo CD v3.5.2 bootstrap(raw URL 경로 SHA 핀 · SSA) — gitops PR #5 | `d98cd55` · 체크 `83ceeb6` |
| T041 | AppProject 5 · app-of-apps 19 · `platform/policies` 123객체(NetworkPolicy 93 · ns 14) · agent-view RBAC · 파드 DNS 업스트림 정정 — gitops PR #7–#10 | `f07faae` · `dac08fb` · 체크 `61ab3d6` |
| T042 | cert-manager v1.21.1 · ClusterIssuer · 와일드카드 인증서(LE prod) · TLSStore · sniStrict | `0bdc621` · `829226d` · `ac18dc3` · 체크 `c2a058c` |
| T043 | AOP 강제(CA Secret · clientAuth 관찰 → RequireAndVerifyClientCert 승격) · Argo CD Ingress | `8613630` · `35664fb` · `6141baa` · `a6f2cae` · `7e48409` · 체크 `53f99f8` |
| T044 | Vault 2.0.4(Raft · OCI KMS auto-unseal) · `infra/vault`(kv v2 · kubernetes auth · 정책 6 · role 6) · 런북 vault-unseal | `e94e613` · `4a33ede` · `22d8757` · 체크 `64e8897` |
| T045 | ESO(ClusterSecretStore 5 · 수동 Secret 2장 무중단 인수 · DR 드릴) | `27f90dd` · `0a2251a` · 체크 `e2585f9` |
| T046 | Reloader(차트 2.2.16) scoped 모드 — VD-9 | `378f7f6` · `42f3cd5` · `9de512b` · `7fa802f` · 체크 `1ad553a` |
| T047 | gitops `validate.yml` 완성 · 승인 관문 `prod-approval` · `promote.yml` · 모노레포 kubeconform job | `1892135` · `332b9cc` · 체크 `50ebb37` |
| T048 | 측정 재부팅 리허설 · 백업 복원 가능성 검증 `scripts/backup-verify.ps1`(13항목) · 커널 시험 부팅 도구 `kernel-trial.sh` · 메모리 한도 gitops PR #44 | `56301c3` · `2df4a3b` · `540998d` · `1cb32f3` · 체크 `7e58a6f` · 후속 `0f939ac` · `0ab47b1` |
| T049 | US2 E2E PASS · CI gitleaks job을 고정 바이너리 · 전체 이력 · 검사 커밋 수 대조로 교체 · 하네스 argo-4 범위 분리 | `db240d1` · `e670053` · `6f047e1` · 체크 `da64922` |

### US3 — 데이터 · 이벤트(T050–T059 — 10/10)

| 과제 | 결과 | 커밋 |
|---|---|---|
| T050 · T051 | `data.tests.ps1` · `kafka.tests.ps1`(test-first — 라이브 FAIL 확인) | `e7ae654` · `bf53861` · 체크 `d757312` |
| T052 | CNPG operator(차트 0.29.0) · plugin-barman-cloud · ClusterImageCatalog | `0b8917c` · 체크 `697ba6e` |
| T053 | Cluster `pg-main`(1 인스턴스 · 노드 B) · ObjectStore · ScheduledBackup(매일 02:00 KST) | 체크 `14dec08` · 마무리 `89d3456` |
| T054 | DatabaseRole 6 · Database 4 · 자격 ExternalSecret 6 · PostSync SQL Job · 운영자 kv 시드 블록 — gitops PR #48 | `c61173b` · 체크 `849a79b` |
| T055 | Strimzi operator(차트 1.2.0) · Kafka `jt-kafka`(KRaft combined 1노드) — gitops PR #50 | 체크 `d120132` |
| T056 | KafkaTopic 4 · KafkaUser 2 · SCRAM 비밀번호 ES · CA 미러 ES — gitops PR #52 | `a2a7829` · 체크 `2d96636` |
| T057 | Dragonfly v1.40.1 dev · prod(ACL 파일 · PVC · Recreate) — VD-4 | `3be8e6f` · `d38ab8d` · 체크 `816baa7` |
| T058 | 복구 런북 `restore-drill.md` + 정적 계약 검사 | `4553d80` · 체크 `936248e` |
| T059 | US3 E2E PASS(검사 Job Application `platform-tests` 첫 배포 — gitops PR #57) | `756e02a` · 체크 `b9c03ae` |

### US6 — pod 템플릿 · 공통 라이브러리(T060–T076 — 17/17)

| 과제 | 결과 | 커밋 |
|---|---|---|
| T060–T063 | django-common test-first(tenancy 16 · outbox 16 · auth 31 · observability 21 사례 — 빨강 = 모듈 없음) | `6c11d96` · `981ec9b` · `d1fb407` · `7fd7d4f` |
| T064 · T065 · T066 | events 호환성 시험(38) · 템플릿 생성물 하네스 · identity-admin API 시험(api-1..56) test-first | `2be94c2` · `049c328` · `9baa8e2` |
| T067 | events 스키마 7 · `check-compat.mjs` · CI `events-compat` · `events-test` → T064 PASS | `ee40a57` |
| T068 | `tenancy.py`(TenantModel · GlobalModel · RLS · `check_rls`) → T060 PASS | `620113d` |
| T069 | outbox 패키지(publish 관문 · relay · DLQ · 관리 명령) → T061 PASS | `91158e5` |
| T070 | `auth.py`(Bearer JWT · Access JWT · 거부 목록 · 웹훅 도우미) → T062 PASS | `5d38a86` |
| T071 | `observability.py` · `health.py` → T063 PASS | `484f200` |
| T072 | `templates/django-pod` 완성(copier · Dockerfile · compose · deploy/base · CI 배선) → T065 PASS · CI uv 0.13.7 | `34db255` · `3626d16` |
| T073 | `apps/identity-admin`(세션 하한 · 폐기 기록 · 거부 목록 쓰기 · 웹훅 · 관리 명령 · Celery 30 s 재적용 · Authentik · OpenFGA 클라이언트) → T066 PASS | `06146b9` · `6bfdcd2` · `bb9faef` |
| T074 | `.github/workflows/publish-pod.yml`(PR build-check · main 발행 · attestation · dev bump) — VD-5 · PR #1 main 통합 | `308342e` · `85b3c81` · `4a712a5` · 체크 `4a40835` |
| T075 | gitops `apps/identity-admin`(base · overlays · Application 둘) · dev · prod 첫 배포(라이브 L0–L16 PASS · gitops 머지 넷) | `a8d2475` · `62f6d9e` · `dd3b3d1` · 체크 `929204d` |
| T076 | US6 E2E PASS(운영자 블록 6 · 하네스 2 · tester-m2m 자격 · Vault 전용 1시간 JWT) | `072bc8e` · 체크 `637a8fb` |

### US4 — 신원 · 인가(T077–T085 — 3/9 · 진행 중)

| 과제 | 결과 | 커밋 |
|---|---|---|
| T077 · T079 | Playwright `e2e/auth.spec.ts` · `e2e/revocation.spec.ts`(자격 없이 빨강) · 노출 0 기반(env 계약 · static-gate · needle 실행) · `@playwright/test` 1.65.1 | `8737671` · `88ba7bb`(체크 포함) |
| T078 | `tests/platform/identity.tests.ps1` + 짝 하네스 · 라이브 관찰(2026-12-03) | `90c6d05` · 체크 `e59e3f5` |
| T080(진행) | Authentik 2026.11.0 설계 확정 · 보정 r5 · 운영자 블록 아홉 · 모의 하네스 852 · 런북 §3 · 운영자 창 1(2026-12-08 — kv 시드 L2–L4 · 12-06 창 사후 확인) — gitops PR-A(G1 내부 배포 · #66) 머지 대기 | `fdec91f` · `8496b8e` · `3d6cb35` · `48ba011` |
| T082(진행) | OpenFGA v1.23.0(차트 0.4.3) · openfga-operator 마이그레이션 · CI `authz-model` · `infra/bootstrap/openfga-stores.sh` · 운영자 블록 · 리허설 a/b1/b2 통과 · gitops G1+G2(브랜치 `t082/openfga-g1` — PR-A 머리 위 · PR-A 머지 뒤 재기반) | `e6ed634` · `1b13602` · `ae780ef` · `90d43cc` · `a8b90db` · `a4c0ea8` |
| T081 · T083 · T084 · T085 | 미착수 | — |

### US5 — 웹 hello · BFF(T086–T095 — 7/10 · 진행 중)

| 과제 | 결과 | 커밋 |
|---|---|---|
| T086–T089 | 시험 먼저: 콘텐츠 로더(48) · `e2e/hello.spec.ts`(site) · 번들 예산(2,621,440 B gzip) · BFF gateway(329) | `55de003` · `51e9b74` · `7e42cdc` · `65c1d1e` · `ff26cea` · `ff6118c`(체크 포함) |
| T090 | `packages/content` 로더(zod 스키마 · MDX · Shiki · JSON Schema) → T086 48 PASS | `0a90109` · `4233ed1` · `63d9661` |
| T091 | `apps/web` 스캐폴드(Next.js 16.4.6 App Router · `[lang]` 프리렌더 · 콘텐츠 생성 단계 · OpenNext lean 설정) + ADR 0011 | `9bad9d1` · `f1e8f82` · `3b2da57` · `19b45ee` |
| T092 | BFF Route Handler 7 · gateway(PKCE · JWE 쿠키 · 폐기 확인 2 s · RFC 8693 교환 캐시 · 3 s 타임아웃 · RFC 9457) → T089 PASS(로컬 완결) | `77dadcf` · `262cebb` · `e623633` |
| T093 · T094 · T095 | 미착수 | — |

### US7 — 관측 · RAM(T096–T102 — 4/7 · 진행 중)

| 과제 | 결과 | 커밋 |
|---|---|---|
| T096 | `tests/platform/observability.tests.ps1`(시험 먼저) · VD-7 뒷부분 | `54b54f9` · `d789dd5` · 체크 `2072198` |
| T097 | `ram-budget.tests.ps1` · `workers-usage.tests.ps1`(시험 먼저) | `f2a2585` · `8addab6` · 체크 `afcb870` |
| T098(진행) | 계약 보정 r0–r3 · kv 시드 블록 + 라이브 시드(2026-12-16) · gitops G-PR1 · G-PR2(로컬 — PR-A 뒤 재기반) | `60c03f9` · `2e465e4` · `4b19ec7` · `b86fab0` · `ed95d0c` · `93631e5` |
| T099 | `infra/grafana`(provider ~> 4.45.0 · 대시보드 3 · 알림 13 · `runbook_url`) · 계약 보정 · README 절차 보정 · Vault deny 선행 · kv 시드 · 첫 apply(2026-12-24 — Free 등급 이메일 수신자 제한으로 contact@를 조직 Viewer로 초대 · Discord 통합 중복 정리) · 시험 알림 · T096 회차 3 `18/1/1` | `121a97c` · `3f64b77` · `56b0f8e` · `92c5faf` · `74e7822` · 체크 `a7746a2` |
| T101 | RAM 실측(`-Measure` 3표본 — A 최대 6.99 · B 3.25 GiB · 완화 0 · `ram-report.md`) · OCI 당월 Compute 0 SGD · 예산 · 규칙 4 · Workers 주간 검사 첫 운영자 실행 PASS(wu-2 쿼리를 `-Introspect` 실측 스키마로 두 번 고침 · 모르는 인자 fail closed) · Notifications Free 플랜 없음 · 런북 ram-budget · incident-response 보정 | T101 tick 커밋(build-notes 「T101 실측 · tick」) |
| T100 · T102 | 미착수(T100 진행 중 — (B)까지 커밋) | — |

### US8 — v1 정리 · 도메인 전환(T103–T107 — 1/5 · 진행 중)

| 과제 | 결과 | 커밋 |
|---|---|---|
| T103 | `tests/platform/cutover.tests.ps1`(시험 먼저) | `757e1e7` · 체크 `afcb870` |
| T106(일부) | `docs/runbooks/rollback.md` 작성(T114와 한 커밋) — 구 부트 볼륨 · 임시 자료 정리는 남음 | `e71f9f5` |
| T104 · T105 · T107 | 미착수 | — |

### Polish(T114–T119 — 1/6)

| 과제 | 결과 | 커밋 |
|---|---|---|
| T114 | 런북 8종(신규 5 — rollback · ram-budget · incident-response · break-glass · secret-rotation) · break-glass OpenTofu 변수 `break_glass_ssh_cidr` · `tests/scripts/runbooks.tests.ps1` | `e71f9f5` · `da619d3` · `f4945d7` · 체크 `06145d4` |
| T115–T119 | 미착수(T117 = 이 초안) | — |

### tasks.md 밖 변경

- 승인 전: approval-review k8s-security 경계 추가(`b62138b`).
- Codex 어댑터(Spec Kit 병행 통합 · 워크플로 어댑터 · 안전 관문 — `32b17f9` · `6bcf425`).
- 빌더 3종 · tester `model: opus` 고정(`4e3898d`) · 학습 로그 규칙(`content/tmp/`)과 설계 문서 보존 위치(`specs/<feature>/design/` — `b4931f1` · `6ec41c8` · 백필 `c920f22`) · 머지 결정 동작은 운영자 전용 규칙(`73dca81`) · `.claude/rules/e2e.md`(T087).
- UD-7a(ㄴ): `revoked:sid` 값 = 폐기 시각 · 세션 단위 하한(`7637ef4` — 라이브 미반영).
- CI 간헐 실패 고침 — 템플릿 하네스 E12 `pid_alive` 경합(`073a5ca`).
- pnpm 신뢰 설정 B-13(`packageManager` 10.34.9 · `blockExoticSubdeps` · `trustPolicy: no-downgrade` — `8abb03c` · `95b8e97` · `6e45e3e`).
- 학습 노트 001 · 002 공개(`draft: false` — T086-a `f988fa8`).
- UD-13 정비 결정 기록(`f7ea46d`) · run-all 칸 5 추가(`3dd5721`).

### 문면과 다르게 한 것(편차 — 초안)

/finish가 원천과 대조해 완성한다. 원천: build-notes 각 과제의 「report.md 후보」 줄 · `design/t047-design.md`(report 표) · `t048-design.md` §10.14 · `t072-design.md`(R1–R17) · `t073-design.md` §1(29행) · `t075-design.md` §1 끝(18) · `t076-design.md` §1(6–12) · `t082-design.md`(편차 1–5) · `t091-design.md` · `t092-design.md`.

| 과제 | 문면 | 실제 | 근거 |
|---|---|---|---|
| T012 | v1 GitHub Secrets 전부 삭제 | 원천 자격 폐기 · 트리거 제거만, 항목 삭제는 T105로 이월 | 사용자 결정 2026-09-04 · T103 라이브에 항목 20 남음 |
| T013 · T014 | metadata로 SSH 키 교체 | 인스턴스 metadata는 생성 뒤 바꿀 수 없음(400) → host-prep이 추가 → 검증 → 제거 순서로 교체 | build-notes 머리 |
| T031 | ⑤ 공개 리졸버 443 실패 단언 | ports 밖 · RFC1918 · IMDS 실패 + 공개 443 성공 대조로 교체(계약 매트릭스와의 모순 해소) | 사용자 결정 2026-09-04 옵션 A |
| T038 | chart 41.x 키 철자 · `clientAuth` · `sniStrict` 동시 적용 | 번들 chart 40.1.x 철자 · 두 항목은 T042 · T043로 지연(Secret 없이 켜면 443 전면 실패) | build-notes T038 · T039 리뷰 |
| T040 | `install.yaml?ref=<commit sha>` | raw 단일 파일 URL(경로 SHA) — kustomize 5.8은 단일 파일 `?ref=`를 받지 않음 | build-notes T040 |
| T047 | 승격 PR을 App(또는 운영자)이 연다 | `promote.yml`이 워크플로 토큰으로 연다(D8) · 승인 관문 범위 = 운영 overlay(D7) | 사용자 결정 2026-09-29 |
| T048 | SC-001 「root apply → 전부 Healthy」 구간 | 한 구간으로 잰 적 없음 — 측정 재부팅 근거로 대체 · 커널 6.17 → 7.0 전환 동반 | `t048-design.md` §10.14 |
| T057 | aclfile default 줄 | `USER default OFF +auth +hello`(`-@all`은 AUTH 자체를 막음) | VD-4 1차 실측 |
| T059 | 「kcat 왕복」 · AC3 prod 사용자 왕복 · 다른 pod write 거부 · AC1 migrate Job 경로 | `apache/kafka` 콘솔 클라이언트 + Job 계산 `latency=` · prod · 두 번째 pod 몫은 SP-2 · AC1은 효과(`revoke-public`)만 | US3 E2E 보고 |
| T066 · T075 | `FORCE_SCRIPT_NAME` | env `ADMIN_SCRIPT_NAME`(Django 전역 설정 아님) + Traefik `stripPrefix` | build-notes T066 결과 |
| T067 | CI job `events-compat` 하나 | 게이트 `events-compat` + `events-test` 둘 | build-notes T067 결과 |
| T071 | `/ready` = django-health-check DB · Sentry release = digest | `SELECT 1`(RLS 허용 목록 보호) · `<pod>@<git sha>`(digest는 빌드 뒤 정해짐) | build-notes T071 |
| T074 | GHCR 패키지 Public 전환(사용자 1회) | 생성 즉시 Public — 전환이 아니라 확인 | 편차 10 |
| T075 · T076 | 무헤더 403 | m2m 401 · admin 302(계약 C11) — 편차 6 · 편차 7–12는 US6 E2E 보고 | `t076-design.md` §1 |
| T080 | Authentik 2026.8.0 | 2026.11.0(사용자 결정 2026-12-04) · bootstrap 정리를 G2(공개) 전으로(2026-12-07) | build-notes T080 |
| T082 | 차트 0.3.13 · 마이그레이션 PreSync Job · 스크립트가 Vault까지 씀 · fga CLI v0.7.20 · limit 512Mi | 차트 0.4.3(서버 v1.23.0 — 공개 보안 권고 범위 밖으로) · openfga-operator · 스크립트는 OpenFGA 쪽만(Vault 쓰기는 운영자 블록) · v0.9.0 · 256Mi + `readOnlyRootFilesystem` | 사용자 결정 2026-12-08 |
| T091 | Next.js 16.3.4 · 0004 판 핀 규칙 | Next.js 16.4.6 · ADR 0011이 판 고정 · prefetch 핀 규칙을 대체 | 사용자 결정 2026-11-30 |
| T092 | Workers 배포 포함 완료 | tick = 로컬 완결(Workers Secrets 투입은 T093 · T081 뒤) | 사용자 결정 2026-12-01 Q1 |
| UD-7 | 로그아웃 = 세션 전체 | 기본 로그아웃 = 그 기기만 · 모든 기기 = `all_devices: true` · 「이 기기」 반영은 BFF 경유 2 s(편차 〔86-22〕 · 〔86-23〕) | 사용자 결정 2026-11-24 |
| T099 | `runbook_url` = 저장소 상대 경로 | GitHub main 절대 URL + 상대 경로(알림에서 눌러 열리도록) | 사용자 결정 2026-12-11 |

### 이름 예외

- 버킷 3개: 설계 `jt-*` → 실제 `joshuatech-*` 접두(사용자 결정 2026-09-03 · `5b21df5`).
- GitHub App: 계약 `jt-ci` → 실제 App · 봇 로그인 · vars/secret 이름은 런북 bootstrap §0 예외(`7fa6ab8` — gitops `validate.sh`가 두 이름을 모두 허용).
- 운영자 SSH 키: `jt-ops` → `joshuatech-ops`(`fe5cb60`) · Sentry 프로젝트 2 이름 예외(`cff3822`).

## Validation

### 승인

- approval-review 3라운드(2026-09-01 · 2026-09-01 r2 · 2026-09-02 r3) — 경계 6(security · tenant-data · operability · trends · spec-consistency · k8s-security) + `/speckit-analyze`. r3: 2차 지적 재확인 종결 74 · 부분 17 · 미반영 1, 신규 지적은 확정 결정의 전파 누락뿐(X1–X37로 즉시 시정) → 승인 권고 → 사용자 승인 → Status Approved (2026-09-02). 시정 결정표 R1–R38 · X1–X37은 `research/2026-09-0{1,2}-*`. 외부 서비스 동작 9건은 VD 항목으로 돌렸다(R26–R38).
- converge: 〔미실행 — 기말 lifecycle〕.

### 스토리별 E2E(tester)

| 스토리 | 과제 · 날짜 | 판정 | 핵심 근거 | 편차 · SKIP |
|---|---|---|---|---|
| US1 | T030 · 2026-09-02 | PASS | ADR 9 형식 · 대안 ≥ 2 · 링크 9/9 · `adr-madr` 64/0 · `memory-docs` 12/0 | SKIP 1(rules 5 — US9에서 해소) |
| US9 | T113 · 2026-09-02 | PASS(1차 PARTIAL → `f8fe804` 뒤 재판정) | agent-layer 72/0 · 경로 규칙 선택 로드(정적 행렬 19 + 실주입 확인) | 빌더 실디스패치 · `/approval-review` 실행은 정적 근거로 대체 |
| US2 | T049 · 2026-10-06 – 10-07 | PASS | 노드 2 Ready · NSG 경계 · Access 302 · 인증서 · 재부팅 하네스 8/0 · gitleaks 전체 이력 375 커밋 누출 0 · 하네스 infra 61/0 · cluster 38/0/16 · ingress 12/0/0 · reboot 3/0/4 | Application 자리표시 9(US3–US5 몫) · OIDC 로그인 US4 이월 · SC-001 문면 구간 미실측 · Vault UI root 로그인 생략 |
| US3 | T059 · 2026-11-02 | PASS(AC1–AC5 · 예외 경로 4) | 교차 DB 거부 · `verify-full` TLS · Backup 21/21 completed · WAL 67 세그먼트 연속 · Kafka 왕복 `latency=304ms` · 교차 env 거부 · Dragonfly NOAUTH · NOPERM · 하네스 cluster 46/0/9 · data 15/0/1 · kafka 17/0/0 | 버킷 이름 예외 · 측정 도구(kcat → 콘솔 클라이언트) · prod 사용자 왕복 · 다른 pod 거부 = SP-2 · prod Dragonfly 실접속 = 운영자 확인(소유 미정) |
| US6 | T076 · 2026-11-23 | PASS(AC1–AC6) | 템플릿 하네스 949 passed · 생성물 165 passed · identity-admin 521 passed · O-8 10/10(dev · prod `/health` 200 · checks db · dragonfly · kafka_producer ok) · C-8 10/10 · 라이브 파일 96/0/11 | AC5 OTLP → Alloy SKIP(T098) · 편차 6–12 |
| US4 · US5 · US7 · US8 | T085 · T095 · T102 · T107 | 〔미실행〕 | — | — |

보고 원문: `research/2026-09-02-e2e-us1-t030.md` · `research/2026-09-02-e2e-us9-t113.md` · `research/2026-10-06-e2e-us2-t049.md` · `research/2026-10-29-e2e-us3-t059.md` · `research/2026-11-23-e2e-us6-t076.md`.

### 하네스 · 저장소 검사(기록된 마지막 값)

- run-all: 마지막 전체 실행 기록 = 2026-12-02(T092 합격선 11) — 슬롯 35 중 34 PASS · FAIL 1 = `platform` ← `infra tests`의 `tofu plan` 27줄(운영자 OCI 자격 · `TF_VAR_budget_alert_email` 필요 — T053부터 같은 기준선). 2026-12-11 슬롯 5(ram-budget · workers-usage · cutover 하네스 · runbooks · grafana-config)가 늘었고 그 뒤 전체 실행 기록은 없다 → 〔미측정 — T117 quickstart 재실행 · /finish〕.
- 패키지 · 앱: `packages/django-common` 779 passed · `apps/identity-admin` 526 passed(2026-11-26) · `templates/django-pod` 하네스 949 passed(2026-11-23) · `packages/events` 267 · `packages/content` 398 passed(2026-12-02) · `apps/web` `vitest run --exclude "scripts/**"` 676 passed(src 353 + tests 323 — 2026-12-02; 전체 `test`는 bundle-budget 몫이 T093까지 빨강인 것이 정상).
- e2e(루프백만): selftest 213/0 · selftest-browser 30/0 · site 로컬 8 passed · 1 skipped(h-7 — 로컬 허용) · needle PASS(2026-12-02).
- 운영자 블록 모의 하네스: T080 852/852 · T082 블록 318 · T098 164 사례(변이 44/44) · `identity-tests` 475/0 × 2 · `runbooks.tests` 120/0 · `grafana-config` 138/0.
- CI: 초안 PR #2 — 2026-12-16 push 두 번 뒤 job 전부 pass(build-notes 「진행 중 과제 메모」).

### 라이브 기록(운영자 창 · agent-view 읽기)

- T048 측정 재부팅(2026-10-02): Vault unseal +54.0–71.6 s · ClusterSecretStore 5 Ready +71.6–74.7 s · ExternalSecret +187.8–192.3 s · 전부 Healthy 78 s · 전부 재조정 6분 9초. 백업 무결성 검증 13항목 통과(2026-10-01 — K3s 번들 `PRAGMA integrity_check` · Vault `raft snapshot inspect`).
- T075(2026-11-19 – 11-20): identity-admin dev · prod 첫 배포 · 라이브 L0–L16 PASS · Application 25 Synced/Healthy.
- T076(2026-11-23): dev · prod `/health` 200 · m2m `/admin/` · `/webhooks/authentik` · `/healthz` · `/ready` → Traefik 404(라우터 없음) · tester Vault 권한 = 설계(VD-T076-9).
- T077 · T079 live-red(2026-11-23): `[gate]` 3/3 · T078(2026-12-03): 6 passed · 12 failed(전부 `[gate]` — T080 · T082 · T085 몫) · 4 skipped = 설계 기대. 같은 창 관찰: Traefik 3.7.15 · K3s v1.36.6 · Application 25 Synced/Healthy.
- T080 운영자 창 1(2026-12-08 — 읽기 + 운영자 블록 R · W): 12-06 창 사후 확인(C-13 ②) = 두 노드 K3s v1.36.7+k3s1 · Traefik 3.7.19(롤아웃 셋 충족 · 실행 파드는 12-06 창 안에서 시작 → UD-13b 관문 라이브 충족 · G2 직전 L13에서 다시 판정) · Argo CD v3.5.2(UD-13a 미적용). VD-T080-rbac = Traefik 서비스 계정이 `identity` ns Secret을 get · list · watch(계약 hna:45의 추론을 실측으로 확인). kv 시드 L2–L4 = `kv/platform/authentik` v1 키 3 · 되읽기 일치. 이 창의 결과는 아직 gitignore 라이브 기록에만 있다(아래 「절차 편차」).
- T097(2026-12-14): ram-budget 13 passed · 1 failed(`report-0 [gate] until T101`) · 2 skipped · workers-usage 0/0/2(토큰 없음 — 운영자 주간 실행). T103: cutover 8 passed · 6 failed(전환 전 상태 — v1 시크릿 항목 20 · `api` · `mainapi` DNS · preview · apex Pages) · 9 skipped(운영자 몫).
- T096 라이브 회차 1(2026-12-16): 20/20 `[gate]`(T098 · T099 · T100 몫). T098 kv 시드(2026-12-16): `kv/platform/grafana-cloud` v1 키 7 · 되읽기 일치.

### 검증 후 결정(VD)

| VD | 결정 과제 | 결과 | 날짜 · 근거 |
|---|---|---|---|
| VD-1 Authentik OSS delegation | T081 | 〔미측정 — T081〕(기본 가정 = impersonation 교환 + Access `common_name`) | — |
| VD-2 Cache Rule × Worker 응답 | T093 | 〔미측정 — T093〕(기본 = 규칙 미생성) | — |
| VD-3 Rate Limiting host 조건 | T011 | **옵션 A** — Free 요금제가 host 조건을 받아 규칙에 기본 활성 | 2026-09-03 · `5650450` |
| VD-4 Dragonfly aclfile 키 패턴 | T057 | **옵션 A** — `%R~revoked:*` 적재 · 교차 쓰기 NOPERM · 비인증 NOAUTH(default 줄 꼴은 편차 표) | 2026-10-22 · `816baa7` |
| VD-5 auto-merge · Environment | T003 · T074 | **옵션 A** — dev bump PR 자동 머지(사람 행동 0) · Environment `production` 시크릿 동작 | 2026-11-17 · `4a40835` |
| VD-6 lifecycle 이전 버전 삭제 정책 | T010 | 〔미확정 — 관찰 중〕 ≈ 2026-11-02 이후 두 백업 버킷의 이전 버전 감소를 봤고, 정책 문장을 뗀 뒤 다시 관찰해야 A/B가 갈린다 | build-notes 머리 |
| VD-7 앞부분 차트 4.5.1 존재 | T098 | 착수 판단 옵션 A(4.5.1 존재 · 4.5.0 핀 유지 · 판 올림은 Renovate PR로만) — 〔결과 줄 = T098 tick 때〕 | 2026-12-14 학습 로그 |
| VD-7 뒷부분 Viewer 서비스 계정 석 | T096 | **옵션 A** — 사용자 석(0/3)을 쓰지 않음 | 2026-12-16 · `2072198` |
| VD-8 Workers 한도 초과 fail 모드 | T101(관찰만) | 미발생(관찰 계속) — 지난 7일 Workers 0건(전환 전) · 요청 수 Notifications는 Free 플랜에 없음 → 감시 = 주간 `workers-usage` 검사. 실제로 넘으면 그때 관측된 동작(429 · 1027)을 여기 적는다 | 2026-12-24 · T101 |
| VD-9 Reloader scoped 모드 | T046 | **기본 가정 확정** — ClusterRole 0 · 롤아웃 1회 · Argo Synced 유지 · 옵션 B(전역 감시) 쓰지 않음 | 2026-09-28 · `7fa802f` |

### Success Criteria

| SC | 기준(요지) | 상태(초안) | 근거 · 소유 |
|---|---|---|---|
| SC-001 | root apply 뒤 30분 안에 플랫폼 Application 전부 Synced/Healthy | 편차 — 문면 구간 미실측 | Application이 PR 단위로 들어와 한 구간으로 잰 적 없음 · 대체 근거 T048(78 s · 6분 9초) · 문면 구간 〔미측정 — 재구축 리허설(소유 미정)〕 |
| SC-002 | dev · prod 체인 브라우저 E2E · BFF → pod 왕복 p95 ≤ 300 ms | 〔미측정 — T085(dev) · T095(prod · p95)〕 | BFF는 로컬 완결(T092) |
| SC-003 | 로그아웃 · 세션 삭제 뒤 2 s 안에 401 | 〔미측정 — T085(prod 체인 3경로)〕 | 시험 T079 작성 · 빨강 확인 |
| SC-004 | 생성 pod 내장 시험 100% · RLS 0행 · outbox → Kafka 5 s | PASS(T076) — 「5 s」는 대리 측정 | 949 · 165 passed · RLS 15/15 · outbox 16/16 · relay 대리 측정 2.26 s(편차 9 — 「5 s」를 직접 재는 시험 없음) |
| SC-005 | 노드 A ≤ 9 GiB · B ≤ 8 GiB(10분 평균 × 3) | PASS(T101 · 2026-12-24) | 아래 RAM 표 — A 최대 6.99 · B 최대 3.25 GiB · 완화 0 |
| SC-006 | 두 저장소 gitleaks 0 · gitops 매니페스트 시크릿 값 0 | 부분 — 최종 확인 〔미측정 — T116〕 | 모노레포 CI 전체 이력 gitleaks 누출 0(T049) · gitops validate 안 gitleaks · 추적 YAML Secret 0(ExternalSecret만) |
| SC-007 | 번들 gzip ≤ 2.5 MiB · Worker CPU p95 ≤ 10 ms · Error 1102 0 · 일 요청 수 · 노트 2편 | 〔미측정 — T093 · T095〕 | 로컬 site에서 노트 목록 확인(T092) |
| SC-008 | ADR 9 MADR · 링크 · rules 5 경로 스코프 · 경계 6 | PASS(T030 · T113) | adr-madr 64/0 · agent-layer 72/0(지금 79/0 — e2e 규칙 추가) · ADR 0011 추가 |
| SC-009 | 첫 청구월 Compute ≤ 3 SGD · 예산 35 SGD · 알림 4 | PASS(T101 · 2026-12-24 당월 누계) — 첫 청구월 확정치는 월말 뒤 | T101 러너(2026-12-24 · `svc-verify`): 당월 Compute 0 SGD(서비스 5행 · 2026-12-01..2027-01-01) · 예산 35 MONTHLY ACTIVE · 규칙 4(ACTUAL 10/50/100 · FORECAST 100) · T097(2026-12-14)과 같음 |
| SC-010 | dev bump → sync · prod 승격 · revert 각 ≤ 5분 | 〔미측정 — T115〕 | 참고: dev bump PR 생성 → 자동 머지 93 s(T074 — sync 시간 아님) |
| SC-011 | CNPG 베이스 백업 + WAL · `.age` K3s · Vault 스냅샷 · restore-drill 런북 | PASS(존재 · 런북) — 복원 실연은 SP-3(수용 위험) | T059 백업 · WAL · T049 · T076 backup-1–3 PASS · T058 런북 · T048 무결성 13항목 |
| SC-012 | 워크플로 4개 dispatch 전용 · OCID 2 불변 · apex → Workers · Render · Fly 0 | 부분 — 앞 둘 PASS(T103 라이브) · 나머지 〔미측정 — T094 · T105 · T107〕 | cutover 8/6/9 |

### RAM 표(SC-005 · RamReport — `ram-report.md`의 노드 · pod 표를 여기 병합)

측정 조건: 플랫폼 전부(ES 제외) + identity-admin dev · prod 기동 · 배포 · 백업 잡 없음 · `kubectl top nodes` 10분 간격 3회(Mi ÷ 1024 = GiB) · 노드별 `kube_pod_container_resource_requests` 합계 병기.

| 노드 | 예산 | plan A14 추정 | 1회 | 2회 | 3회 | 평균 | requests 합계 | 판정 |
|---|---|---|---|---|---|---|---|---|
| A(`role=platform`) | ≤ 9 GiB | ≈ 8.6 GiB | 6.99 | 6.89 | 6.85 | 6.91(최대 6.99) | 5.74 | PASS |
| B(`role=data`) | ≤ 8 GiB | ≈ 3.6 GiB | 3.18 | 3.17 | 3.25 | 3.20(최대 3.25) | 3.95(사이드카 0.13 별도) | PASS |

T101 측정(2026-12-24 05:39:12Z · 05:49:12Z · 05:59:12Z — 간격 600 s · `ram-budget.tests.ps1 -Measure` `13 passed, 0 failed, 3 skipped` · 원표 `ram-report.md`). 조건: 플랫폼 전부(T098 수집기 · T082 OpenFGA · T080 Authentik G1 포함 · ES 제외) + identity-admin dev · prod · 배포 · 백업 잡 없음(14:39–14:59 KST). 센 pod 44 · memory request 없는 컨테이너 4(0으로 셈) · 스케줄되지 않은 pod 0. requests 합계는 노드 A가 plan 추정보다 2.9 GiB 적고(앱 pod 대부분이 아직 dev · prod 하나씩) 노드 B가 0.35 GiB 많다(실사용은 예산 안).

| 구성요소(상위 pod) | 노드 | requests | 실측(3회 최대) |
|---|---|---|---|
| `data/jt-kafka-combined-0` | A | 1.50 | 1.16 |
| `data/jt-kafka-entity-operator` | A | 0.50 | 0.46 |
| `argocd/argocd-application-controller-0` | B | 0.25 | 0.42 |
| `vault/vault-0` | A | 0.25 | 0.40 |
| `identity/authentik-server` | A | 0.50 | 0.38 |

- 배치 단언: cert-manager 3 · CNPG operator · barman-cloud plugin 모두 노드 B(`role=data` nodeSelector) — PASS.
- 초과 시 완화안(Argo core 전환 · Alloy 축소 · dev quota 축소 · Redpanda 검토): **해당 없음**(3회 모두 예산 이하 · 여유 A 2.0 GiB · B 4.7 GiB) — 적용 0 · 재측정 불필요. 남은 T080 PR-D · C · B와 SP-2 pod가 들어오면 다시 잰다(`docs/runbooks/ram-budget.md` 「측정」).
- 관찰: `argocd-application-controller`가 requests(0.25)보다 많이 쓴다(0.42) — limit 안이며 노드 B 여유가 크다. 후속 판단 자리는 T116이 아니라 다음 RAM 재측정이다.
- 참고(SC-005 판정 아님): 2026-12-14 T097 러너 실행 관찰 — 노드 A 5.51 GiB · B 2.96 GiB · requests A 4.08 GiB · B 3.67 GiB · 상위 pod = Kafka combined 1.17 GiB. 그때 Authentik · OpenFGA · 수집기는 배포 전이라 측정 조건을 채우지 않는다.

### 비용 · 웹 · 신원 실측 자리

| 항목 | 기준 | 값 | 소유 |
|---|---|---|---|
| 월 Compute 비용(SC-009) | ≤ 3 SGD | **0 SGD**(2026-12-24 당월 누계 · `oci-1` PASS — 2026-12-14도 0) | T101 |
| `grafanacloud_instance_active_series` | < 8000 | **3388**(2026-12-23 T096 재실행 usage-1 · 수집기 배포 다음 날) · 2026-12-24 T096 회차 3 usage-1 PASS(값은 옮기지 않음) — T102가 다시 잰다 | T101 · T102 |
| 웹 서버 번들 gzip(SC-007) | ≤ 2,621,440 B | 〔미측정 — T093 bundle-budget · T095〕(참고: 2026-12-02 T092 로컬 Linux 컨테이너 dry-run 1,088,132 B = 41.51 %) | T093 · T095 |
| Worker CPU p95 · Error 1102 · 일 요청 수(SC-007) | ≤ 10 ms · 0 · Free 100k/일 대비 | 〔미측정 — T095〕 | T095 |
| BFF → identity-admin 왕복 p95(SC-002) | ≤ 300 ms(`upstream_ms` 100회 · 간격 ≥ 200 ms) | 〔미측정 — T095〕 | T095 |
| 폐기 반영 시간(SC-003) | ≤ 2 s(로그아웃 · 관리자 · Authentik 세션 삭제) | 〔미측정 — T085〕 | T085 |
| Dragonfly 비정상 종료 뒤 폐기 재적용 | ≤ 30 s | 〔미측정 — T085〕 | T085 |
| 승격 · 롤백 시간(SC-010) | 각 ≤ 5분 · `wrangler rollback` 1회 | 〔미측정 — T115〕 | T115 |
| Workers usage 주간 검사 첫 실행 · Notifications | 운영자 실행 확인 | **첫 실행 2026-12-24 `2 passed, 0 failed, 0 skipped`** — `report: \| 2026-12-24 07:02 UTC \| Workers max/day 0 (-), today 0 \| Image Transformations MTD 0 \| wu-1 PASS, wu-2 PASS \|`(Worker는 T094 전환 전이라 0건). 같은 날 앞선 두 실행은 wu-2 쿼리 FAIL(`datetime_geq` 거부 → `units` 필드 없음) — `-Introspect` 모드를 더해 실제 스키마(필터 `date_*: Date` · 결과 `transformations`)로 고쳤다. Notifications 「Workers usage」(요청 수 임계) = **Free 플랜에 없음**(운영자 확인) → 감시 수단은 주간 검사뿐 | T101 |
| Image Transformations 월 | < 5,000 | **0**(2026-12-01..2026-12-24 · 일별 고유 수의 합 = 월 고유 수의 상한) | T101 |

### 사고와 교훈(초안 — 학습 노트 소재)

- 2026-09-07: Cloudflare apply에 신원 변수가 빠져 Access include 이메일이 기본값으로 조용히 바뀌었다 → 원복 · 신원 · 자격 변수의 기본값 제거(`d8f4055`). plan의 change 수가 기대와 다르면 apply 전에 멈춘다.
- 2026-09-08: Argo CD 초기 관리자 Secret을 로그인 확인 전에 지워 비밀번호를 재설정했다(런북 §3 T040).
- 2026-09-09: staging 인증서가 107분 멈췄다 — v1 시절 `_acme-challenge` CNAME 잔재(목적지 없음)를 cert-manager가 따라갔다. 레코드 삭제로 풀렸고, 그대로 두었다면 모든 갱신이 막혔다. 「관측 도구가 대상과 다른 경로를 보면 초록불이 거짓말을 한다」(학습 노트 1순위 소재).
- 2026-09-17: Vault init 산출물이 유실돼 같은 날 재초기화했다 → 운영자 블록은 사람 행동마다 멈추고, 해시로 되읽고, 판정과 쓰기를 나눈다.
- 2026-10(T056): kv 시드 전에 gitops PR이 머지돼 Argo 재시도 5회가 소진됐다 → 늦은 시드 · 수동 Sync. 시드는 머지 조건이다.
- 2026-12-11: 하네스 변이 실행이 운영자 Access 토큰 캐시를 지웠을 가능성이 크다(재로그인으로 복구) → 자식 프로세스 홈 격리 · 전후 대조 자기검사. 2026-12-16 T098 하네스가 자식 env 값을 결과 파일에 적던 결함 → env 허용 목록 · SELF-canary.

### 절차 편차 · 미실행 · 미검증

- 중간 main 통합(PR #1 · 2026-11-17): 사용자 결정 UD-1(「T074 한정 단계 통합」) — 머지 실행은 사용자의 1회 예외 결정으로 컨트롤러가 했다(규칙 「머지 결정 동작은 운영자 전용」은 그대로). 다음 main 발행 지점에서 UD-1을 다시 여쭌다.
- T082 빌드 일부는 Codex에 위임했다가 2026-12-10 사용자 결정으로 Claude 빌더로 돌아왔다.
- T080 운영자 창 1(2026-12-08)의 결과는 build-notes · 학습 로그에 아직 없다(build-notes T080 절은 C-13 ② 사후 확인을 「이어받는 것」으로 남겨 둠) — T080 다음 커밋이나 /finish가 옮긴다.
- quickstart 전체 재실행(T117) · 2026-12-11 이후 run-all 전체 실행 · `/speckit-converge`: 〔미실행〕.
- OpenNext Worker 빌드 · preview는 Linux 컨테이너에서만 쟀다(Windows 미지원 — ADR 0004 · 0011) · CI 배포 경로는 T093.
- AOP 거절은 노드 내부 측정(T043)을 인용한다 — 인터넷 쪽에서는 NSG 계층 거부만 보인다.
- PITR · K3s 번들의 실제 복원 실연 없음(무결성 검증까지) → SP-3. prod Dragonfly 실접속 · prod aclfile 내용 확인은 운영자 몫(소유 미정).

## Next

### 남은 과제(23)

- **US4**
  - T080 Authentik — 설계 · 블록 · 하네스 끝 · 운영자 창 1(2026-12-08 — kv 시드 L2–L4 · 12-06 창 사후 확인 C-13 ②) 끝. 남은 순서 = L5 스냅샷(머지 전 24시간 안) → L6 · L7 attestation → gitops PR-A(G1 내부 배포 · #66) 머지(운영자 · 2026-12-18 10:00 KST 뒤) → 점검(L8–L11) → bootstrap 정리(LX0–LX11 · PR-D) → G2 공개(`auth.joshuatech.dev` — 라이브 Traefik ≥ 3.7.18 관문 · L13에서 다시 판정).
  - T081 VD-1 실측 · web 설정 묶음 · 웹훅 매핑(UD-11 · UD-2 · UD-4 먼저).
  - T082 OpenFGA — 운영자 L1(preshared 시드 — PR-1 머지 전 아무 때나) · PR-A 머지 뒤 gitops G1+G2 재기반 → PR-1(L2 관문 — cosign 두 이미지 · render-diff) → 라이브 L3–L5 → PR-2(`bootstrap/argocd` 주석 — 승인 관문) → L7 T078 러너.
  - T083 identity-admin 신원 연결(실값 투입 = prod Authentik 쓰기 활성 — UD-3).
  - T084 SSO 전환(Argo CD · Vault OIDC · admin 비활성 · Traefik 대시보드 forward-auth — Traefik ≥ 3.7.18 관문 · tester-m2m 회전 · Vault root 토큰 revoke).
  - T085 US4 E2E(SC-002 dev 체인 · SC-003 · Dragonfly ≤ 30 s · OpenFGA check · `authz-assert` Job).
- **US5**: T093 preview 배포 · VD-2 · bundle-budget 초록 · Workers Secrets 투입 · Workers Logs 질의 가림 효과(VD-T091-16) · T094 도메인 전환(사용자 재확인 · 저트래픽 시간) · T095 US5 E2E(SC-002 prod 체인 p95 · SC-007).
- **US7**: T098 수집기(k8s-monitoring 4.5.0 — G-PR1 자격 · 정책 → G-PR2 수집기 · VD-7 결과 줄) · T099 apply(시드 블록 `iac` · `alerting` 빌드 중 · 회차 2 · 3) · T100 Sentry · T101 RAM · 비용 실측 → `ram-report.md` · Workers Notifications(사용자 1회) · T102 US7 E2E.
- **US8**: T104 v1 DNS 레코드 · Pages 프로젝트 삭제 · T105 Render · Fly 삭제 + v1 GitHub Secrets 항목 20 삭제(둘 다 사용자 재확인) · T106 구 부트 볼륨 · 임시 자료 정리 · T107 US8 E2E(운영자 `-Operator`).
- **Polish**: T115 승격 · 롤백 실연(SC-010 · 봇 경로 출처 검증) · T116 보안 마무리(+ 강화 후보 모음) · T117 quickstart 재실행 + 이 초안의 실측 칸 · T118 memory 실측치 · CLAUDE.md(패치 핀 트림 — T029 Minor) · T119 학습 노트 소재(`content/tmp/003-*` 증류).
- 그 뒤: `/speckit-converge`(쌓인 계약 정정 큐 — converge는 `tasks.md` append만 하므로 처리 경로는 그때 정한다) → `/finish` → `finishing-a-development-branch` → `/speckit-archive-run specs/003-platform-foundation`.

### 대기 사용자 결정 · 운영자 몫

- gitops PR-A(#66) 머지(운영자 · 2026-12-18 10:00 KST 뒤 · 그 전 24시간 안 L5 스냅샷) — T080 · T082 · T098이 함께 기다린다. 12-06 창 사후 확인(C-13 ②)은 2026-12-08에 끝났다.
- UD-1 다음 main 통합(identity-admin · django-common 재배포 — UD-7a(ㄴ) 라이브 반영 · US5 · T115).
- UD-11 · UD-2 · UD-4(T081 전) · UD-3(T083 전) · S-01 문장 개정(첫 자격 실행 전 — approval-review) · UD-16(Vault 1시간 JWT의 1회용 전환 — `/finish` 전).
- 노드 B CoreDNS 단일 replica(노드 B가 내려간 동안 이름 조회 ≈ 60초 끊김 — T048 실측)를 받아들일지.
- T010 리뷰 Minor: 백업 서비스 사용자의 `OBJECT_VERSION_DELETE` 제외 · `svc-verify`의 평문 DB 백업 읽기 축소(사용자 확인 뒤).
- T106 · T107 미룬 결정: cloudflared 클라이언트 핀(승인 문면 2026.5.1 ↔ 운용 2026.8.3) · old-bv 검사의 OCI 프로필.
- 모노레포 main ruleset의 나머지 규칙(PR 필수 · squash만 · 선형 이력) — `finishing-a-development-branch` 전(T049).
- VD-6 재관찰 · 회전 캘린더(tester-m2m 서비스 토큰 만료 2027-09-03 · Alloy 토큰 다음 회전 2027-09-02).
- /finish 반영: T030 Low(ADR 0002 본문에 D15 문구 없음 — accepted ADR이라 기록만) · T014 실측(두 노드 FORWARD REJECT 앵커 — research 「실측 필요」 해소는 archive 때) · 계약 문구(「Access 403」 → 401 · Argo metrics 포트 순서 · network-policy 프로토콜 표기 · `?ref=` 문구).

### 알려진 위험(build-notes · 학습 로그 기록 — /finish가 위험 표로)

- **판 올림을 완료 뒤로 미룬 것**(원칙 2026-12-08 — 판 올림 · 정비는 위험을 적고 완료 뒤로, 보안 관문은 생략하지 않는다): Argo CD v3.5.2 → v3.5.8(UD-13a — 12-06 창에 적용하지 못했고 2026-12-08 라이브도 v3.5.2 · v3.5.2에 해당하는 공개 권고 10건(critical 4)이 열려 있음 · 완화 = gitops 검사의 원격 ref · jsonnet · helmGlobals 금지 · hook 허용 목록 — 추론) · Alloy 판의 알려진 취약점(현재 구성 비해당 판정) · SUC 채널 Plan에 14일 원칙 미구현(T116 — 12-06 창이 2026-12-02 릴리스 K3s v1.36.7을 14일 숙성 전에 적용했다).
- **Traefik 관문(UD-13b)**: 판 올림 대기가 아니다. 마지막 라이브 관찰(2026-12-08 — T080 운영자 창 1의 12-06 창 사후 확인 C-13 ②) = 두 노드 K3s v1.36.7+k3s1 · Traefik 3.7.19 → 관문(≥ 3.7.18 — ForwardAuth 권고와 경로 인가 우회 권고를 모두 고친 첫 판) 라이브 충족. K3s v1.36.7(번들 Traefik 3.7.19)은 2026-12-02 릴리스이고 채널 `v1.36`에 반영됐다(12-07 조회). 관문은 T080 G2 머지 직전(L13)과 T084 시작 전에 다시 판정한다. 직전 관찰(2026-12-03)은 Traefik 3.7.15 · K3s v1.36.6이었다.
- **GitOps · CI**: 승인 관문 범위 밖(플랫폼 · 검사 · 문서) PR은 봇 토큰으로 머지될 수 있다(T047 D7) · `promote/**`를 App도 쓸 수 있어 짧은 경쟁이 남는다 · 봇 경로 출처 검증 미구현(경로 lint는 hex 꼴만 — T115) · 모노레포 CI 일일 schedule 없음 · gitops `validate.yml` gitleaks 액션의 PR 30 커밋 한계(지금까지 빠진 검사 0) · 하네스 「부재 = 영원한 SKIP」 구조(ca-1 · limits-* · mon-1) · run-all `platform` 슬롯이 운영자 자격 없이 늘 FAIL(소유 미정) · pnpm 신뢰 설정의 회귀 가드 없음.
- **신원 · 테넌트**: OpenFGA env 격리 없음(단일 인스턴스 · 전역 preshared — ADR 0006 수용 · `openfga-dev` 분리는 SP-2) · Bearer 계층에 환경 경계 없음(T070 → T081) · T080 bootstrap 정리 이전 백업을 복원하면 bootstrap 토큰 · 옛 관리자 비밀번호 해시가 되살아난다(정리일 + ≈ 90일 — 복원 주의) · Authentik GeoIP(lite DB) 수용 — SP-2 외부 사용자 전 재검토 · 렌더 검사가 묶지 않는 값(T080 검사 15 일부 값 · T082 계약 문면 밖 배타 — PR 리뷰가 막음 · T116 강화 후보) · UD-7a(ㄴ) 변경이 라이브 미반영.
- **관측**: relay 빈 outbox 루프 정지 미감지(하트비트 지표 없음 — DJ-T096-11) · local-path PVC 사용량 감시 공백(NodeDiskLow가 대신) · 사용량 지표 이름 줄 4000자 상한 · UD-10 — 수집기(T098) 배포 뒤 Traefik 오류 로그의 쿼리(사용자 · 세션 식별자)와 접속 IP를 지우지 않고 Grafana Cloud로 보내게 된다(외부 SaaS 보존 30일 · 권고는 지움 · 사용자 결정 2026-12-14).
- **가용성 · 복구**: 노드 A 장애 = 컨트롤 플레인 · Kafka · Authentik · Vault 동시 정지 — 단일 서버 K3s의 수용된 장애 도메인(spec Edge Cases) · 노드 B CoreDNS 단일 replica · 백업 복원 실연 없음(SC-011 — SP-3) · Kafka 단일 노드(outbox가 원천 · 보존 7일 · 멱등 소비) · VD-6 미확정 동안 백업 버킷 이전 버전이 쌓일 수 있음.
