# T082 설계: platform-gitops `platform/openfga/` — OpenFGA v1.23.0(차트 0.4.3) · 마이그레이션 = openfga-operator 0.1.0 · gitops 검사 16 FGA · `openfga-stores.sh`(OpenFGA 쪽만) · Vault 블록 · CI `authz-model`

- **상태**
  - **확정 2026-12-08 — 사용자 확인 U-1 (가) 받아들임 + 보완 통제(권고) · 마지막 확인 막음 0 · 남은 중 N-1은 r0 고침 2에서 닫음.** 커밋 ①이 이 판과 계약 선적용 A–F(`<날짜①>` = 2026-12-08 · §4-2 블록 · 대조기 `RESULT PASS` — gr +2 −0 · np +2 −2 · dm +2 −2)를 함께 싣는다. G · H는 커밋 ②-P2. 아래 「r0 …」 줄은 경과 기록이다.
  - **r0 초안 2026-12-08** — 설계 워크플로 `wf_5d18615b-205`의 작성 단계. 다음 = 검증 A ∥ B → 고침 → 마지막 확인(`.superpowers/t082/reviews/design-r0-{A,B,check}.md`).
  - **r0 고침 2026-12-08**(검증 A 〔VA-1〕–〔VA-15〕 · 검증 B 〔VB-1〕–〔VB-14〕 반영 — 고친 자리마다 「(r0 고침 — 〔…〕)」 표지 · 계약 블록 안에는 표지를 넣지 않고 블록 바로 앞 줄에 적는다). 구조 변경: 계약 A ② Role 규칙 아홉(이름 넷 — C-27) · ③ 키 집합 · ⑤ 라벨 꼴 · ⑬ `apps/*/base` · ⑭ 정책 spec 정확 + 노드:6443 배타 + 부분 트리 · 새 ⑮ 저장소 전체 배타(C-28) · 계약 E 회전 구절 · 블록 S → S0 · S1 · 블록 V = 지속 증거 · 리허설-b = b1(실물 캡처 — M2 전) · b2 · M0 · M0′ = 컨트롤러 몫. 다시 잰 것: 렌더 sha(Role 패치 반영) · r1 평가기 · 정적 훑기 · 계약 대조기 — 부록 A · B.
  - **gitops 빌드 리뷰 보정 2026-12-10**(G1+G2 — Codex 빌드 뒤 독립 리뷰 `wf_9921dd1c-eaf` 렌즈 5 + 반박 5 · 지적 28 · 확인 26 · 막음 1 → Claude 빌더 고침 G-R1 · 표지 「(gitops 리뷰 — G-R1)」 · 기록 `.superpowers/t082/reviews/gitops-review-r1.json`): **계약 A 줄을 먼저 고쳤다**(gitops-repo.md 「(T082 보정 2026-12-10)」 다섯 자리 — ⓪ `charts/` 아래 Git 추적 파일 · 인덱스 못 읽음 = 실패 · ⑬ · ⑮ ClusterExternalSecret(`spec.externalSecretSpec` · 실효 이름 `externalSecretName` → `metadata.name`) · ⑭ 명시적 null = 키 없음 · 판독 불가 꼴 = 그 축에서 덮음(fail-closed) · ⑮ 파드 템플릿 kind에 ReplicationController) — §4-2 블록 A는 커밋 ① 때 원문 그대로 둔다(역사). 코드 상수 사본(D5-2 펜스)은 고친 계약을 따른다(`YQ_FGA_CROSS` CES 갈래 · P행 RC · `fga_np_reaches_api` · `fga_np_port_covers` · 16.0 추적 캐시) — 펜스 글자는 다시 쓰지 않고 이 줄이 차이를 적는다. D5-4 사례 ≈ 175 → 238(G-R1) → **251**(G-R2 — 고침 확인 `wf_fb5357ce-e17` 뒤: 읽을 수 없는 cidr = 닿음(IPv6만 노드 아님 · IPv4 대응 IPv6는 닿음) · `spec.egress: null` = 규칙 0 · 빈 이름 사례 셋 · 계약 ⓪ · ⑭ 문면을 코드에 맞춰 한 번 더 보탬 — 기록 `.superpowers/t082/reviews/gitops-fix-check-r1.json`)(`fga-tgz-*` 8 → 20 · chart-label 행을 mismatch(기록값 행 없음) · helmver(helmCharts 판 다름) 둘로 · np-null-* · np-bad-* · np-second-* · xr-rc · xr-ces-* · kv-ces-* · kv-find-prefix · chart-cache-* 등) · 넓힘 다섯은 사례 표에 이유 주석과 함께. C-19 편차: 사례별 영구 디렉터리 대신 기준 트리 둘(`fga-render/base` · `helm`)을 실행 때 복사해 JSON6902 `test` + 변이(F5). D4-7 Application 머리 주석은 리더 Lease ownerReference 문장을 고쳤다(spec 변경 0 · 파일 sha `992ecc66` → `51f93cd6`). D4-8 목록 밖으로 문서 · 주석 다섯 파일(`bootstrap/argocd/kustomization.yaml` · `clusters/oci-k3s/apps/platform-policies.yaml` · `platform-tests.yaml` · `platform/policies/kustomization.yaml` · `policies-external.yaml` — 수치 · 행 키 · 주석만). C-12 추정 다시: 22분 24초 + 251 × 1.63초 + Helm 약 9 × 10초 + 20초 ≈ 31분 · 25% 여유 ≈ 38분 50초 ≤ 40분(validate.yml 주석 같은 값). **받아들인 잔여(계약 ⑮ 문면 밖 — T116 강화 후보)**: operator SA 차용 · SA 토큰 Secret · `openfga` 이름 예약 · 런타임 이름 선점(N-11). 범위 밖 발견: T080 검사 15.0에도 같은 커밋 캐시 구멍(PR-A — T080 후속).
  - **빌드 리뷰 보정 2026-12-08**(Codex 빌드 M1–M4 뒤 독립 리뷰 `wf_44e5486e-abd` — 지적 20 · 확인 18 · 반박 2 · 막음 0 — 표지 「(빌드 리뷰 — R1-…)」 · 기록 `.superpowers/t082/reviews/build-review-r1.json`): R1-M3-01 정적 관문 = 주석 밖 모든 문자열 · 명령 토큰 · R1-M3-02 자식 시간 한도(스크립트 최악 시간보다 길게 · `JT_FGA_CALL_TIMEOUT_S=60` 명시) + 고아 정리 `Stop-FgaOrphans`(`STOP child-orphan`) · 허용 목록 넷째 자리. 나머지 확인 지적은 구현 · 시험 고침(런북 F2는 설계 D8 글자 그대로로 맞춤). 고침 확인 `wf_f0789b7d-4a2`(닫힘 16 · 일부 2 · 고침이 만든 새 결함 low 6 · nit 2 · 반박 1 — 기록 `.superpowers/t082/reviews/fix-check-r1.json`) 뒤 설계 글자: D7 사례 s35–s38 · env 위생 ① `BASH_FUNC_*`(R1-M2) · M2 끝 조건 38 · 고아 정리 재확인(R2-N5) · 정규화 경로 결속(R2-N2 — 결속 ①).
  - **b1 보정 2026-12-08**(커밋 ① 뒤 · 리허설-a · b1 실측 반영 — 표지 「(b1 — B1-n)」 · 보고 `.superpowers/t082/evidence/rehearsal/REPORT-a-b1.md`): B1-1 s32 전제(없는 store id의 `model list` = exit 0 null) · B1-2 s17 `null` · B1-3 모델 비교 = DSL 왕복 바이트 비교 · B1-4 fga 호출 바깥 시간 한도(`timeout` · s33) · B1-5 자식 env에 `APPDATA` · `USERPROFILE`(빈 임시 디렉터리) · B1-6 `fga version` 판 글자 백틱(s34) · B1-8 `deleted_at` 키 없음 · B1-12 `/healthz` NOT_SERVING = 500 · 위험 R-14(요청 본문 로그) · R-15(`/tmp` 경고). 계약 블록 글자 변경 0.
  - **r0 고침 2 2026-12-08**(컨트롤러 — 마지막 확인 `design-r0-check.md` 〔N-1〕–〔N-12〕 반영 · 표지 「(r0 고침 2 — 〔N-n〕)」): 〔N-1〕(중 — W′2 순서 · 결속 ③ 판정 시점 · S1 토큰 제거 · 하네스 순서 사례) · 〔N-2〕(리허설-b1 = 커밋 ① 전후 무관 · 세 자리 한 문장) · 〔N-3〕(격리 표 `(+16.3)` · `(+16.6)`) · 〔N-4〕(`FGA_` 접두 env 거부 = 허용 둘 밖 전부 · Windows 설정 자리 이유 글) · 〔N-5〕(낡은 글자) · 〔N-7〕(정적 관문 AST 토큰 · T082 하네스 허용 목록 확장 셋) · 〔N-8〕(값 비교 = 글자 · 사례 `env-cors-literal`) · 〔N-9〕(손 파서 구분자 · 사례 `parse-colon`) · 〔N-10〕(`kv-glob-cwd` 빈 임시 cwd). **받아들임(고치지 않음)**: 〔N-6〕(⑭ 배타 범위 = `platform/policies` 렌더 — 다른 렌더의 NetworkPolicy는 vsh 5.0(원본 파일 위치)과 AppProject `tests`(destination jt-dev만)가 이미 막는다 · 계약 블록을 다시 열지 않는다) · 〔N-11〕(다른 디렉터리의 CM `openfga-migration-status` · Job `openfga-migrate` 선점 = 가용성만 — V 시간 한도가 잡는다 · SA `openfga-operator`를 쓰는 다른 파드 템플릿은 ⑭ 배타 · ⑮ ④로 kube API egress 0이라 실효 0) · 〔N-12〕(좁힌 Role의 첫 실증은 L3 그대로 — Forbidden이면 영향 = OpenFGA 첫 배포 지연뿐(사용자 0) · 계약 ② → 값 PR 길이 정해져 있다 · 「빠른 완성」 원칙). 계약 블록 A–H 글자 변경 0(cf 요약 C 행 이유 글만).
  - 결정됨 = §0-1(사용자 결정 Q1–Q4 · 빌드 위임 · 원칙). 이 문서가 정하는 것 = §0-3 컨트롤러 결정 C-1–C-26(사용자 원칙 「설계 세부는 프로덕션 기준 조사 → 권고대로」).
  - **operator 미확인 넷은 원문으로 닫았다(§0-5) — 막힌 것 0.** 그래서 우회 설계를 정하지 않았다. 사용자에게 올리는 것은 받아들인 위험 범위의 **명시 확인 하나**(U-1 — `r0-questions.md`)뿐이다(Q2 재질문이 아니다).
  - 계약 선적용 초안 = `.superpowers/t082/design/r0-contract-first.md`(블록 여덟 A–H · 대조기 `RESULT PASS` — §4-2 · 부록 B). §4-2의 기계 대조 블록과 글자까지 같다.
  - 과제가 닫힌 뒤에는 고치지 않는다(`.claude/rules/specs.md` design 규칙). 달라진 점은 끝 「정정 노트」에 덧붙인다.
- **입력**
  - 과제 `specs/003-platform-foundation/tasks.md`:218(T082 — 승인 문면 · 고치지 않는다).
  - 조사 `.superpowers/t082/research/brief.md`(인용 〔브리프 S12〕 · 〔브리프 C5〕 꼴) · `brief-verify.md`(정정 열 — 〔W1〕–〔W10〕 · 추가 〔B1〕–〔B5〕 · **모두 반영**: 0.4.3 숙성 12-08 14:58 KST · 0.4.2 숙성 12-05 05:51 KST · schema `additionalProperties`는 0.3.13도 같음 · `uriSecret` 외에 `existingSecret`+`uriKey`도 가능 · HELM_PORT_KEYS는 글자 비교 · C4 limits 인용 512Mi · CI = `ubuntu-24.04-arm` · 런북 자리 vault-unseal.md:308–318 · bootstrap.md:2106 · initContainer imagePullPolicy · metrics 어노테이션 · CI 자산 arm64) · `r1-upstream.md` · `r2-monorepo.md` · `r3-gitops.md`.
  - 결정 `.superpowers/t082/decisions-controller.md` 「사용자 결정」(Q1–Q4 · 빌드 위임).
  - 선례 `specs/003-platform-foundation/design/t080-design.md`(커밋 ② `3d6cb35` 판 — 구성 · 함정 교훈) · `design/t080-blocks/`(README · R · W) · `.superpowers/t080/design/r5-contract-first.md` · 대조기 `.superpowers/t080/evidence/r5/scripts/cf-verify.mjs`.
  - **새 원문(이 r0가 익명 GET으로 받음 — 스크래치 `t082/design/dl-op/` · `dl-reg/` · `dl-srv2/` · 실행 0)**
    - operator 소스: `https://raw.githubusercontent.com/openfga/helm-charts/openfga-operator-0.1.0/operator/{README.md, cmd/main.go, internal/controller/helpers.go, internal/controller/migration_controller.go, Dockerfile, go.mod}`(인용 「op `<파일>`:줄」) — 같은 파일을 태그 `openfga-0.4.3`로도 받아 대조: `helpers.go` · `migration_controller.go` · `main.go` · `README.md` 바이트 같음 · `Dockerfile`(golang 1.26.8 → 1.27.3 · distroless digest) · `go.mod`(k8s 0.35.3 → 0.37.2)만 다르다(의존 올림 커밋 — `https://api.github.com/repos/openfga/helm-charts/commits?path=operator`).
    - operator 이미지: `https://ghcr.io/v2/openfga/openfga-operator/manifests/0.1.0`(익명 pull 토큰 — 값 출력 · 저장 0) · `…/tags/list` · arm64 매니페스트 · config blob.
    - 서버 소스 v1.23.0: `pkg/storage/sqlcommon/sqlcommon.go` · `pkg/server/server.go` · `internal/build/build.go`(인용 「srv `<파일>`:줄」) + 조사가 받은 `pkg/server/health/health.go` · `cmd/run/run.go`.
    - GHSA 재조회(12-08): `https://api.github.com/repos/openfga/helm-charts/security-advisories`(0) · `https://api.github.com/advisories?ecosystem=go&affects=github.com/openfga/helm-charts/operator`(0) · `…/repos/openfga/openfga/security-advisories`(가장 늦은 공개 11-23 — v1.23.0 범위 0) · `https://api.github.com/advisories?ecosystem=go&affects=github.com/openfga/openfga@1.23.0`(0) · attestation `https://api.github.com/repos/openfga/helm-charts/attestations/sha256:bb0c…fd78`(404 — 서명은 cosign keyless `.sig` 태그 — op README:169–175).
    - 차트 index 재조회(12-08): `https://openfga.github.io/helm-charts/index.yaml`(`generated` 2026-11-24T05:58:33Z 그대로 — 0.4.x 새 패치 0) · 서버 릴리스 최신 v1.23.0(11-20) · CLI 최신 v0.9.0(11-12).
  - 차트 사본: 조사가 받아 index digest와 대조한 `openfga-0.4.3.tgz`(sha256 `8399df1a6d1b2df3f41bfc9d6938b50a39a3798fec892a8bb93278f05dd1906b` — 이 r0가 다시 대조 · tar 항목 185)를 새 디렉터리에 풀어 렌더에 썼다(네트워크 0 — 닫힌 포트 프록시).
- **기준**
  - 모노레포 HEAD `3d6cb35`(브랜치 `003-platform-foundation`) — 줄 번호는 HEAD 실물. gitops `origin/main` `cb3ba13`(fetch 0 — 기준은 늘 `origin/main`) · T080 PR-A worktree `e1002c7`(PR #66 · 머지 12-18 10:00 KST 뒤 예정 — T082 PR-1의 기반이 될 `tests/validate.sh` · `validate.yml` · `tests/README.md`는 이 판을 본다).
  - 도구: kustomize v5.8.1 `--enable-helm` · helm v4.3.0(gitops CI 핀과 같은 판) · yq v4.53.6 · node 24.11.
- **표기**
  - 「실측」 = 이 r0 · 조사 · 반박 검증이 원문을 읽거나 렌더 · GET으로 확인한 것. 「추론」 = 실측 전 판단(→ §3 VD).
  - Q-n = 사용자 결정 · C-n = 이 설계의 컨트롤러 결정 · U-n = 사용자 질문(명시 확인) · W-n = 문면과의 차이 · 〔82-n〕 = report 편차 후보 · L-n = 라이브 단계 · 16.n = gitops 새 검사 16 FGA의 하위 번호 · 블록 R′ · W′1 · S · W′2 · V = 운영자 · 에이전트 블록(D8).
  - 약어: gr(contracts/gitops-repo.md) · np(contracts/network-policy.md) · iaa(contracts/identity-admin-api.md) · hna(contracts/hostnames-and-access.md) · dm(data-model.md) · bn(design/build-notes.md) · vsh(gitops `tests/validate.sh`) · vts(gitops `tests/validate.tests.sh`) · vyml(gitops `.github/workflows/validate.yml`) · chart(차트 0.4.3 `charts/openfga/`) · opchart(그 안 `charts/openfga-operator/`) · op(operator 소스 `openfga-operator-0.1.0` 태그) · srv(서버 v1.23.0 소스).
- **과제 문면**(tasks.md:218 그대로 — 요지): 「`platform/openfga/`: Application(helm `openfga/openfga` 0.3.13, replicaCount 1, `datastore.engine postgres` URI ExternalSecret ← `kv/platform/db/openfga/owner`(store `vault-platform`), `authn.preshared` keys ExternalSecret ← `kv/platform/openfga/preshared`(같은 store, `identity` ns), playground off, checkQueryCache on, log json, helm values에 securityContext 4항목 명시, `reloader.stakater.com/auto`, 마이그레이션 Job — Argo 훅 교착 시 PreSync Job으로 분리) + `infra/bootstrap/openfga-stores.sh`(멱등 — 같은 이름 store 재사용 · 모델 동일하면 다시 쓰지 않음: `fga store create jt-dev`·`jt-prod` + `fga model write packages/authz/model.fga`(`owner` ⊂ `member`), store id → Vault `kv/{env}/openfga/store_id`; 호출자 사본 `kv/{env}/openfga/preshared`는 `kv/platform/openfga/preshared`와 같은 값 · 회전 시 함께(런북 `secret-rotation.md`)) + `ci.yml` `fga model validate/test`」
- **규약**
  - 시험 먼저(헌법 II): gitops 검사 16은 자기검사 빨강 → 구현 → 초록. 스크립트 · 블록은 하네스 사례 → 빨강 → 구현. CI job은 정적 시험 빨강 → job → 초록 + 모델 시험의 빨강 관찰(변이 모델).
  - 승인 문면(spec · plan · tasks)은 고치지 않는다 — T082는 spec VD 항목(VD-1–VD-9)을 맡지 않으므로 tasks.md 편집은 체크박스 tick 하나뿐이다(VD 한 줄 없음 — `.claude/rules/specs.md` 「Allowed edits」 · VD-T082-* 결과는 bn · report.md에만). 차이는 W-n · 〔82-n〕 · bn 편차 줄로 적는다. (r0 고침 — 〔VA-4〕)
  - 계약이 정본이다(`.claude/rules/infra.md` 「amend them first」). 계약 문장은 그것에 기대는 gitops PR보다 먼저 모노레포에 커밋한다(D3).
  - 비밀 값 · 실제 자격은 이 설계 · 블록 · 하네스 · 기록 어디에도 싣지 않는다. 사설 IP는 쓰지 않는다(노드 주소는 `<노드 A private IP>`). 예시 IP는 RFC 5737.

---

## 0. 이어받은 결정 · 열린 결정

### 0-1. 사용자 결정(2026-12-08 — 한 번에 하나씩 · 바꾸지 않는다)

| # | 결정 | 내용 · 근거 | 이 설계의 자리 |
|---|---|---|---|
| Q1 | 차트 **0.4.3**(서버 v1.23.0) — 권고 (다) | 문면 0.3.13(v1.19.0)은 GHSA-637h(high — 전제 checkQueryCache on + 모델 `or` · `packages/authz/model.fga`:18 `member: [user] or owner`)와 medium 4 · low 1 범위 안. 0.4.3 = 공개 권고 0 · 숙성 12-08 14:58 KST(index `created` 11-24T05:58:33Z + 14일 — 〔W1〕). 재질문 조건 = PR-1 머지 전 v1.23.x · 0.4.x 새 패치 또는 v1.23.0에 걸리는 GHSA | D4 · 편차 1 · L2 관문 |
| Q2 | 마이그레이션 = **C. 0.4.x operator**(권고는 A initContainer) | operator 하위 차트 0.1.0 on → SA · Role · RoleBinding · operator Deployment가 렌더에 더해지고 Job은 operator가 런타임에 만든다 · identity → kube API egress(계약 먼저) · operator 이미지 digest 고정. 미확인 넷은 원문으로 확인(막히면 다시 여쭘) | §0-5(닫힘 — 막힘 0) · D4 · D5 · 편차 2 · U-1 |
| Q3 | 검사 16 = **프로덕션 규모**(T080 검사 15 수준) | 객체 · env · 비밀 짝 · ES · 컨테이너 · 프로브 · 볼륨 · 마운트 · 자원 · nodeSelector · 이미지 · tgz 기록값 + operator RBAC 규칙 정확 집합 | D5(16.0–16.15 · 사례 ≈ 175 — r0 고침 2 〔N-5〕) |
| Q4 | 스크립트 · Vault **분할**(스크립트 = OpenFGA 쪽만 멱등 · Vault 쓰기 = 운영자 블록) — 「프로덕션 기준으로 조사해서 추천대로」 | 일반 원칙으로도 받음: 설계 세부는 조사 → 권고대로 · 질문 축소 | C-11(관행 확인) · D7 · D8 · 편차 3 |
| 빌드 | **Codex `gpt-6.2-astra` · `model_reasoning_effort = "ultra"`**(CLI 0.174.0) — 설계 · 리뷰 · 결정 · 커밋은 컨트롤러 | 빌드 지시는 T080 빌더 규칙 그대로(커밋 0 · 라이브 0 · 비밀 0 · cd 0) | D13 |
| 원칙 | 빠른 완성 · 판 올림은 완료 뒤 · 보안 관문(14일 숙성 · digest · 계약 먼저 · 비밀 위생)은 생략 0 | 메모리 `feedback-finish-first-updates-later` · `feedback-production-standard-recommend` | C-1(operator 이미지 = 릴리스 짝 0.1.0) · §5 위험 |

### 0-2. 사용자 질문(`r0-questions.md` — 명시 확인 하나 · 막음 아님)

- **답(2026-12-08)**: U-1 = **(가) 받아들임 + Role 패치 + 보완 통제**(권고). (가′) ValidatingAdmissionPolicy는 T111(k8s-security) 후보로 남긴다(§5-2 인계).

- **U-1(명시 확인 — 받아들인 위험의 범위)**: operator Role의 `batch/jobs create`는 identity ns 안에서 「아무 파드나 만들 수 있다」와 같고, Kubernetes 문서대로 그것은 그 ns의 **모든 Secret과 ServiceAccount를 쓸 수 있다**와 같다(Authentik `secret_key` · DB owner 자격 · preshared 포함). 차트 Role 그대로면 이름 없는 쓰기(`configmaps update` — Authentik 블루프린트 ConfigMap `ak-bp-*` 변조 = IdP 설정 변경 · `jobs delete/patch` · `deployments/status patch` · `leases update`)도 더해진다 — 설계는 이것을 Role 패치로 이름 넷에 좁힌다(C-27 — 프로덕션 최소 권한 · 사용자 결정 아님). 남는 범위 = `jobs create` · `configmaps create`(새 이름만) · `leases create` · events · 읽기(cache — Deployment · Job · ConfigMap 전체). 권고 = (가) 받아들임 + Role 패치 + 보완 통제(두 이미지 digest 고정 · L2 cosign 서명 확인(두 이미지 · 정확 identity) · kube API는 operator 파드만(정책 spec 정확 · 배타) · 저장소 전체 배타 조항 ⑮ · metrics off · Vault 감사). 대안 (가′) (가) + ValidatingAdmissionPolicy(operator SA가 만드는 Job의 파드 템플릿 고정 — 클러스터 객체 둘 · 계약 · AppProject · 검사 추가 · 반나절~하루(추론)) · (나) Q2를 A(initContainer)로 되돌림 · (다) operator를 다른 ns에 두고 `watchNamespace: identity`(범위가 줄지 않음 — 권고 안 함 · r0 고침 2 〔N-5〕). 답을 받기 전에도 계약과 무관한 조각(리허설-a · 리허설-b1 · M0–M2 · M4)은 진행할 수 있고, 계약 커밋 ① · M3 · G1 · G2는 답 뒤다(r0 고침 2 — 〔N-2〕: 세 자리를 한 문장으로) — (가′)면 계약 · 정책 · 검사가 늘고, (나)면 D4 · D5 · 계약 C · D가 바뀐다(설계 §5-3). (r0 고침 — 〔VB-3〕)

### 0-3. 컨트롤러 결정(T082 번호 — 프로덕션 기준 조사 → 권고대로)

| # | 결정 | 근거(실측 · 원문) |
|---|---|---|
| C-1 | **이미지 둘(digest 고정)**: 서버 `openfga/openfga:v1.23.0@sha256:2a1b4ef95f2f27e6d420f11cf14390b4f537e699de8d18b6a07d8b355e11cf02`(Docker Hub 멀티아치 인덱스 · arm64 config `User=65532` · 2026-11-20 — 〔브리프 S6〕 · 〔검증 S6〕) · operator `ghcr.io/openfga/openfga-operator:0.1.0@sha256:bb0c5c12c9c70e1c030d7830a492f5dc13d44f6042340b397c7ea589c5b4fd78`(OCI index — linux/amd64 `ebd797cc…` · linux/arm64 `8c81ec3d…` · attestation 매니페스트 2 · 태그 `0.1.0` = `0.1.0-26010b5` 같은 digest · arm64 config `User=65532:65532` · `Entrypoint=["/operator"]` · 라벨 `org.opencontainers.image.revision=26010b54…` = 태그 `openfga-operator-0.1.0` 커밋 · created 2026-11-03T15:47:42Z → 숙성 11-17). `latest`(`25bd5361…` = `0.1.0-edeb412` · 12-03 빌드)와 그 뒤 main 빌드(`0.1.0-<sha>` — 의존 올림만)는 쓰지 않는다 — 차트 0.4.3의 기본 태그(appVersion 0.1.0)와 같은 릴리스 짝이고 판 올림은 완료 뒤다(§5 R-7) | 실측 GHCR 익명 GET(12-08) · op README:57 「publishes `<appVersion>` … never overwrites」 · opchart values.yaml:10–14 |
| C-2 | **SA**: 순수 매니페스트 SA `openfga`(`automountServiceAccountToken: false`) + 차트 `serviceAccount.create: false` · `name: openfga` + kustomize 패치로 서버 파드 `automountServiceAccountToken: false`. operator SA는 차트가 만든다(토큰 필요). **Job은 파드 수준 automount를 복사하지 않으므로 SA 수준 false가 Job의 유일한 토큰 통제다** | op helpers.go:169–301(buildMigrationJob — PodSpec 필드에 automount 없음) · chart `_helpers.tpl`:69–75 · 이슈 #117(차트에 automount 값 없음) |
| C-3 | **값**: `replicaCount: 1` · `playground.enabled: false` · `checkQueryCache.enabled: true` · `log.format: json` · `log.level: info` · `telemetry.metrics.enabled: false` · `datastore.maxOpenConns: 10` · `maxIdleConns: 5` · `image.pullPolicy: IfNotPresent` · `skipTests: true` · `http.addr` · `grpc.addr` 미설정(차트 기본 8080 · 8081 — 〔W6〕: HELM_PORT_KEYS 행을 두지 않고 검사 16.1이 렌더 포트로 본다) | 〔브리프 C3〕 · chart values.yaml:1 · :8 · :127–139 · :286–299 · srv config.go:886–888(MaxOpenConns 30) |
| C-4 | **자원**: 서버 requests cpu 50m · memory 128Mi · limits memory 256Mi(CPU limit 0) · operator = 차트 기본 그대로 명시(10m · 64Mi · 128Mi) · 마이그레이션 Job = 서버 값 상속(`datastore.migrations.resources` 비움 → 어노테이션 0 → op helpers.go:201 `resources := container.Resources`) | plan A14(0.2 GiB) · 〔W7〕(research 스니펫 512Mi → 256Mi = 편차 5) · opchart values.yaml:82–87 |
| C-5 | **securityContext**: 4항목 + `readOnlyRootFilesystem: true`(서버 · operator 둘 다) · 서버 파드 `runAsUser`/`runAsGroup` 65532. operator가 Job에 그대로 복사한다(op helpers.go:258 · :280). `readOnlyRootFilesystem`은 로컬 리허설 VD-T082-ro로 확인(막히면 빼고 편차 5 · 계약 A ③을 먼저 고친다) | np:27 · gr:56 · opchart values.yaml:38–50(operator 기본이 이미 ro) |
| C-6 | **operator 설정**: `fullnameOverride: openfga-operator` · `watchNamespace: identity`(명시 — 비우면 파드 ns) · `leaderElection.enabled: true`(롤아웃 겹침 방지 — Lease `openfga-operator-leader` · op main.go:84–92) · `metrics.enabled: false` · `migrationJob` = 차트 기본 명시(`backoffLimit 3` · `activeDeadlineSeconds 0` — 006 `CREATE INDEX CONCURRENTLY`를 끊지 않는다 · `ttlSecondsAfterFinished 300`) · `nodeSelector role: platform` | op README:121–129 · :17 · opchart values.yaml:52–80 |
| C-7 | **`helmCharts[].namespace: identity` 필수** — operator 하위 차트만 `metadata.namespace` · RoleBinding 주체 ns를 `.Release.Namespace`로 쓴다. 빼면 operator SA · Deployment · RB 주체가 `default`가 된다(변이 `v-nons` 렌더 실측). 본 차트 객체는 ns를 쓰지 않는다(〔B5〕) | opchart `_helpers.tpl`:30–39 · templates/*.yaml:5–6 · 부록 A 변이 |
| C-8 | **NetworkPolicy**: identity `allow-kube-api` = **operator 파드만**(`podSelector.matchLabels` {`app.kubernetes.io/name: openfga-operator`, `app.kubernetes.io/instance: openfga`}) · egress `<노드 A private IP>/32` 6443. 최소 권한 — np:91 cnpg-system 행 「operator pod만」 선례. 마이그레이션 Job 파드는 기존 `allow-egress-to-data`(podSelector `{}`) · `allow-dns`로 덮인다(정책 변경 0). (r0 고침 — 〔VB-1〕) 검사 16.14가 이 정책의 spec을 정확히 묶고(`policyTypes` [Egress] · ingress 0 · 규칙 하나 · ipBlock /32 except 0 · TCP 6443 · endPort 0 — vsh 5.6 `allow-apiserver-webhook` 정확 판정 꼴) identity의 다른 정책이 노드:6443에 닿지 않음을 본다(배타) — origin/main identity 정책 여덟은 닿지 않는다(r1 평가기 실측 — 부록 A) | §0-5 ④ · gitops `platform/policies/policies-matrix.yaml`(origin/main — identity `allow-egress-to-data` podSelector `{}`) |
| C-9 | **ExternalSecret 둘**: `openfga-datastore`(`uri` ← `platform/db/openfga/owner` · `url`) · `openfga-preshared`(`keys` ← `platform/openfga/preshared` · `key`) · store `vault-platform` · 리소스 wave "0". URI 주입은 `datastore.uriSecret`(키 `uri` 고정)으로 — `existingSecret`+`secretKeys.uriKey`도 가능하지만(〔W5〕) kv `url` 하나에 자격 · verify-full 파라미터가 다 있어 username/password 분리는 쓰지 않고, 마이그레이션 트리거가 Secret 이름으로 고정된다(chart `_helpers.tpl`:96–100 — 비밀번호 회전은 마이그레이션을 다시 돌리지 않는다) | chart `_helpers.tpl`:201–219 · deployment.yaml:279–284 · dm:162–163 · gitops `platform/cnpg-databases/README.md`:78(url 꼴) |
| C-10 | **preshared**: CSPRNG 32바이트 → base64url(패딩 없음) 43자 · 키 하나(쉼표 없음) · platform 값이 먼저 · env 사본은 블록 메모리 복사 · 회전은 셋 함께 — **지금 꼴은 겹침 없는 교체**(서버 · 호출자 동시 교체 · 짧은 끊김). 겹침 회전(서버 `keys` 쉼표 목록에 옛 · 새 키를 잠시 함께)은 계약 E의 「43자 · 쉼표 없음 · 세 값 같음」과 어긋나므로 T084가 계약 E를 먼저 고쳐 꼴을 정한다(원소마다 43자 · 빈 원소 0 · 회전 중 세 값 판정 예외). T084 전 유출 대응 = README §4 한 단락(서버 · 호출자 동시 교체 · 끊김 감수). (r0 고침 — 〔VB-10〕) 빈 원소: 서버는 쉼표로 나눈 원소를 그대로 키로 담는다(srv presharedkey.go:25–58 — 빈 문자열이 유효 키가 될 수 있다(추론 — env 쉼표 분리 · 미들웨어 판정 미확인)) → 지금 값(쉼표 0)에서는 해당 없음 | 〔브리프 C5 · S27 · S28〕 · iaa:113–117 · bn:3246–3251 |
| C-11 | **Q4 분할의 관행 확인(프로덕션)** — ① 비밀 쓰기 경로: 사람 운영자 블록(보안 입력 root 토큰 · JSON stdin · `-cas`)이 쓰고 Vault 감사 장치 `file/`(stdout → Loki — vault-unseal.md:470–479)가 HMAC으로 남긴다. 스크립트에 Vault 토큰을 주려면 범위가 좁은 정책 토큰이 필요한데 지금은 root뿐이다(vault-unseal.md:263 — T084 전) → 스크립트에 Vault 자격 0 ② 멱등: OpenFGA 쪽은 `store list --name`(정확 일치 · 서버 필터 — 〔브리프 S29〕) 판정 0/1/≥2와 모델 정규화 비교 · Vault 쪽은 `-cas=<판>`(Vault KV v2 check-and-set — 잃어버린 갱신 방지)과 되읽기 해시 ③ preshared를 스크립트에 넘기는 길: **자식 프로세스 env `FGA_API_TOKEN`만**(fga CLI 설정 표 — README-v0.9.0.md:154–161). 고른 까닭(r0 고침 — 〔VA-14〕): CWE-214(https://cwe.mitre.org/data/definitions/214.html)는 argv와 env 둘 다를 노출 경로로 든다 — env가 안전해서가 아니라 남은 길 가운데 노출이 가장 좁아서다. argv(`--api-token`)는 같은 호스트의 다른 사용자도 프로세스 명령줄로 읽을 수 있고, env는 같은 사용자 · 관리자만 읽는다 · 파일(`~/.fga.yaml`)은 디스크에 남는다 · stdin은 fga가 받지 않는다. 그래서 env의 범위를 좁힌다(r0 고침 — 〔VB-5〕): 블록은 `ProcessStartInfo.Environment`를 **비운 뒤** 허용 목록만 넣고(창 env(`$env:`) · `VAULT_TOKEN` · `BASH_ENV` · `SHELLOPTS`가 넘어가지 않는다) bash는 `--noprofile --norc`로 띄운다 · 스크립트는 토큰을 비공개 변수로 옮겨 env에서 지우고 fga 호출에만 접두 대입으로 준다(jq · tr 등 다른 자식 0) | Q4 · `.claude/rules/infra.md` 「credentials from env at run time」 · bootstrap.md:1432–1460(판정/쓰기 분리) |
| C-12 | **validate job 한도 30 → 40분**(PR-1 · vyml:139 주석 다시 계산) — 추정 ≈ 28분 30초(PR #66 실측 22분 24초 + 사례 ≈ 175 × 1.63 s(PR #66 실측 사례당 — (22:24 − 18:03) / 160) + helm 사례 ≈ 6 × 10 s + 렌더 · 16.0 받기 ≈ 20 s) · BJ-8 재계산선 26분을 추정만으로 넘으므로 같은 PR에서 미리 올린다(여유 ≥ 25 % — 28:30 × 1.25 ≈ 35:40 → 40분) · 계약에 숫자 없음(gr grep 0). (r0 고침 — 사례 ≈ 137 → ≈ 175: 〔VA-1〕 · 〔VA-3〕 · 〔VA-12〕 · 〔VA-15〕 · 〔VB-1〕 · 〔VB-2〕 · 〔VB-3〕 · 〔VB-12〕) | bn:6233 · `.superpowers/t080/decisions-controller.md`:495(22분 24초) |
| C-13 | **render-diff 25분 그대로**(vyml:478) — 주석만 「T082 뒤 8 + 8 = 18분 40초(여유 3분 빼고)」로 다시 계산 | 〔검증 S37〕 · vyml:475–478 |
| C-14 | **gitops PR 둘**: PR-1(classify `skip` — `platform/openfga` · `platform/policies`(NP 한 장 · 머리 주석) · `tests/**` · 문서 · `platform/policies/tests/job-authz-assert.yaml`(id 넷 — 렌더 밖) · `vyml` 한도 · `clusters/oci-k3s/apps/platform-openfga.yaml` 머리 주석) · PR-2(classify `need` — 두 overlay `JT_PLACEHOLDER_EXEMPT` · vsh 14.4 값 사본 · AppProject `platform` sourceRepos openfga 두 줄 삭제 · 〔2026-12-16 사용자 결정〕 `bootstrap/argocd/kustomization.yaml` 25행 주석 allow-kube-api 10 → 11 ns — G1+G2 빌드가 PR-1 브랜치에 넣어 PR-1이 `need`가 됐던 것을 gitops `3e1235f`로 되돌려 PR-2로 옮김 · PR-1 머지부터 PR-2 머지까지 주석이 계약 network-policy.md:36과 잠시 어긋남(읽는 검사 0)) → 관문 승인 1회(〔브리프 C6〕). T080 PR-C(같은 `platform.yaml`)와 겹치면 늦게 여는 쪽이 rebase | vyml:1392–1406(is_gated) · gitops `clusters/oci-k3s/projects/platform.yaml`:79–80 · t080:1475 |
| C-15 | **VD-T082-1(`on_duplicate` 등)은 로컬 리허설에서만 잰다**(같은 서버 digest) — 라이브 store에 합성 튜플을 쓰지 않는다(라이브 쓰기 = T083 seed · T085 authz-assert) | 브리프 5-3 S의 「라이브 확인」을 바꿈(〔82-6〕) |
| C-16 | **두 이미지 서명 확인**(L2 — 운영자 · PR-1 머지 전 · 둘 다 digest 참조 · 정확 identity — regexp 금지)(r0 고침 — 〔VB-9〕): ① 서버 `cosign verify openfga/openfga@sha256:2a1b4ef95f2f27e6d420f11cf14390b4f537e699de8d18b6a07d8b355e11cf02 --certificate-identity https://github.com/openfga/openfga/.github/workflows/release.yaml@refs/tags/v1.23.0 --certificate-oidc-issuer https://token.actions.githubusercontent.com` ② operator `cosign verify ghcr.io/openfga/openfga-operator@sha256:bb0c5c12c9c70e1c030d7830a492f5dc13d44f6042340b397c7ea589c5b4fd78 --certificate-identity https://github.com/openfga/helm-charts/.github/workflows/operator.yml@refs/heads/main --certificate-oidc-issuer https://token.actions.githubusercontent.com --certificate-github-workflow-sha 26010b54fbcb614ed1ce37978871ffff0ca7a4e4`. cosign = 14일 숙성 릴리스 · 릴리스 checksums 대조 · 판과 실행 파일 sha256 · 출력(인증서 주체 · Rekor 색인)을 bn에. 실패 = STOP(사용자). r0의 `--certificate-identity-regexp '…operator\.yml@refs/heads/'`는 그 저장소의 아무 브랜치나 받아서 버렸다. GitHub attestation API는 404(두 저장소 모두 cosign `.sig` 꼴) | op README:169–175 · 실측 attestation 404 · GHCR 태그 `sha256-bb0c….sig` · 검증 B 실측(Docker Hub `sha256-2a1b….sig` · `.att` — 인증서 SAN `…/openfga/openfga/.github/workflows/release.yaml@refs/tags/v1.23.0` · Rekor 2026-11-20T20:11Z / operator SAN `…operator.yml@refs/heads/main` · 워크플로 커밋 `26010b54…` = 이미지 라벨 revision — 인증서 내용만 읽음 · 서명 검증은 L2) |
| C-17 | Reloader 어노테이션은 서버 Deployment에만(operator는 Secret을 읽지 않는다 — op README:154) | gr:42–43 |
| C-18 | **검사 번호 16 · 이름 `16.n FGA-<이름>`** — 그룹 PASS 줄 `16 FGA`. vsh의 AK 트리 도우미(`ak_load` · `ak_get` · `ak_keys` · `ak_cmp` · `ak_row` 등 — 검사 15에 묶이지 않은 일반 함수)는 이름을 바꾸지 않고 다시 쓴다(PR-A diff 안정). 15.0의 tgz 받기는 함수로 일반화하지 않고 `fga_chart_tgz`로 새로 둔다(AK 자기검사를 건드리지 않는다) | vsh(gitops-a):5204–5306 · :5387 |
| C-19 | **픽스처** `tests/fixtures/fga-render/<사례>/platform/openfga/` = `chart-render.yaml`(실제 차트 렌더의 helm 부분 — 패치 반영 · 순수 매니페스트) · `serviceaccount.yaml` · `externalsecrets.yaml` · `kustomization.yaml`(resources만) + 16.14 · 16.13 사례는 `platform/policies/` · `platform/<디렉터리>/` 최소 트리. helm 사례(`kh`)는 실제 차트(16.0 tgz 대조 포함) | vts(gitops-a):2158–2178(AK 픽스처 꼴) |
| C-20 | **CI**: job `authz-model`(D9 — `events-test` 뒤 · 파일 끝 · job 수준 `permissions` 없음(워크플로 수준 `contents: read`를 이어받는다 — events job 관례 st-2)) · 모델 시험 `packages/authz/model.fga.yaml`(같은 디렉터리 — `--allow-external-files` 불필요 · 〔B4〕) · 정적 시험 `tests/scripts/ci-authz-model.tests.ps1` · run-all 슬롯 **1b8**(1b5 = ci-events-compat T067 · 1b7 = gitops-base-sync T075가 이미 쓴다) | ci.yml:2(arm64) · :78–79(워크플로 permissions) · :105–131(fetch 관례) · :548 · :595(events job 둘 — 파일 끝) · events-compat.tests.ps1:637–646(st-1 · st-2) · run-all.ps1:148 · :156 · :183(1b4 · 1b5 · 1b7) — (r0 고침 — 〔VA-7〕 · 〔VA-9〕) |
| C-21 | **스크립트 자리** `infra/bootstrap/openfga-stores.sh` — 노드 root가 아니라 **운영자 워크스테이션 Git Bash**에서 블록 S0 · S1 · W′2가 부른다(머리 주석에 적는다 — 노드 실행 관례의 예외 · 근거 = port-forward로만 닿는다). 하네스 `tests/infra/openfga-stores.tests.ps1`(가짜 `fga`) · run-all 슬롯 **1o**(1n = restore-drill T058이 이미 쓴다) | `.claude/rules/infra.md`:31–33 · kernel-trial.tests.ps1(가짜 명령 선례) · run-all.ps1:305 · :315(1m · 1n) — (r0 고침 — 〔VA-7〕) |
| C-22 | **블록 자리** `specs/003-platform-foundation/design/t082-blocks/`(R′ · W′1 · S0 · S1 · W′2 · V + `harness.ps1` + `README.md`) — T080 블록 공통 규약 · 공통 함수 바이트 사본 · 판정 블록과 쓰기 블록은 파일로 나눈다(T080 `s0-settings-judge.ps1` / `s1-settings-apply.ps1` 선례 · 메모리 operator-blocks 규칙 2026-09-22)(r0 고침 — 〔VB-4〕) | t080-blocks/README.md §1 「블록 공통 규약」 |
| C-23 | **T078 러너**: `$FgaPendingIds = @()`(identity.tests.ps1:132) + 짝 하네스 C02 · C03 · C13 · S02 보정 — gitops `job-authz-assert.yaml`에 새 id 넷이 들어가는 것과 같은 빌드 | t077-design.md:49 · :364 · identity.tests.ps1:77–78 |
| C-24 | **라이브 하네스 np-set-4**: `$kubeApi10` → 11 ns(identity 더함) + identity 정책의 podSelector · spec 정확 판정(새 id `np-set-4b` — 계약 ⑭와 같은 꼴: policyTypes · 규칙 하나 · /32 · TCP 6443 · ingress 0 · 노드 주소는 노드 객체 InternalIP에서 유도 — np-set-5 꼴)(r0 고침 — 〔VB-1〕) — cluster.tests.ps1:154 · :1174–1189 | 계약 C · D |
| C-25 | **런북**: bootstrap.md §3 T082 절(새로 — 창 · 블록 차례 · 되돌리기) · vault-unseal.md:308–318(sentinel → 실값 · 게이트 = R′ `post`) · bootstrap.md:2106(교체 완료 표기) — 절차는 빌드, 실행 기록은 라이브 뒤 | 〔W9〕 |
| C-26 | **마이그레이션 상태의 증거 = 지속 상태**(r0 고침 — 〔VB-8〕): ConfigMap `openfga-migration-status`(controller ownerReference UID = Deployment `openfga` UID · 라벨 {`app.kubernetes.io/part-of: openfga`, `app.kubernetes.io/component: migration`, `app.kubernetes.io/managed-by: openfga-operator`} · `version` = 글자 `sha256:` + 서버 기록값 hex(operator `extractImageTag`는 `@` 뒤를 통째로 돌려준다 — 접두 포함) · `trigger` = Deployment 어노테이션 `openfga.dev/migration-trigger` 값 · `migratedAt` · `jobName`) ∧ Deployment 조건 `MigrationFailed`가 없거나 False ∧ 서버 Ready. 이벤트(`MigrationSucceeded` · `MigrationFailed` — 보존 ≈ 1시간)는 INFO로만 쓴다. Job은 성공 300 s 뒤 GC되므로 로그를 증거로 쓰지 않는다. 파드를 못 만드는 Job(PSA 거부 `FailedCreate` · 이미지 · 스케줄)은 스스로 실패하지 않으므로(migration_controller.go:127–132) 시간 한도로 FAIL한다(D8 V) | op helpers.go:66–71 · :80–96 · :106–108 · :399–424 · migration_controller.go:127–132 · :149–185 · op tests/README.md:56 · :131(upstream 시험도 ConfigMap을 본다) |
| C-27 | **operator Role을 이름으로 좁힌다**(r0 고침 — 〔VB-3〕 · 프로덕션 최소 권한 — 사용자 원칙 「조사 → 권고대로」): `platform/openfga/kustomization.yaml` patches 둘째 = JSON6902 `test /rules`(차트 규칙 여섯 그대로 — 판 올림으로 upstream이 바뀌면 렌더 실패 → 16.0 · 다시 검토) + `replace /rules` → 규칙 아홉: deployments {get, list, watch} · deployments/status {patch} [`openfga`] · jobs {get, list, watch, create} · jobs {delete, patch} [`openfga-migrate`] · configmaps {get, list, watch, create} · configmaps {update} [`openfga-migration-status`] · leases {create} · leases {get, update} [`openfga-operator-leader`] · events {create, patch}. 이름은 원문에서 결정적이다: `<Deployment>-migration-status` · `<Deployment>-migrate`(helpers.go:106–114) · status patch = 조정 중인 Deployment(migration_controller.go:239–247) · `LeaderElectionID: "openfga-operator-leader"`(cmd/main.go:89). cache 읽기(list · watch)와 `create`는 이름으로 좁힐 수 없어 남는다(R-1). leases list · watch를 뺀 근거 = 리더 선출 LeaseLock은 이름으로 Get · Create · Update만 한다(추론 — client-go leaderelection · VD-T082-op로 잰다) · 렌더 실측: `test` 값을 하나 바꾼 변이 → `Error: testing value /rules failed: test failed` · exit 1(부록 A `v-rtest`) | 렌더 r0 Role(규칙 여섯 · 이름 0) · op helpers.go:106–114 · :400–424 · migration_controller.go:94 · :198 · :224 · :244 · cmd/main.go:84–92 · gitops-a `platform/authentik/kustomization.yaml`:45 · :110–111(블루프린트 CM) |
| C-28 | **저장소 전체 배타 조항 ⑮**(r0 고침 — 〔VB-2〕): operator 계약의 뜻이 다른 디렉터리에서 깨지지 않게 ① 주체 SA `identity/openfga-operator` 바인딩 · 그 이름의 Role · RB · SA는 이 렌더에만 ② 실효 target 이름(`spec.target.name` · 없으면 `metadata.name`)이 `openfga-datastore` · `openfga-preshared`인 ES는 이 렌더의 둘뿐 · 그 이름의 Secret 0 ③ operator 선택 라벨 둘을 함께 가진 Deployment · `openfga.dev/` 어노테이션 키를 가진 객체는 Deployment `openfga` 하나 ④ 파드 템플릿 라벨이 NP 선택자 라벨 둘을 함께 가진 워크로드는 Deployment `openfga-operator` 하나 — 대상 없음에서도 돈다(13.5 「주체 reloader/reloader 바인딩은 platform/reloader에만」 꼴) · origin/main(`cb3ba13`) · PR-A(`e1002c7`) 정적 훑기에서 이 이름 · 키의 다른 쓰임 0(부록 A) | 검증 B 탐침 rb1(`zz-probe.yaml` — 기존 3 · 3.5 · 5 · 13 모두 PASS) · migration_controller.go:323–341(선택 = 라벨 + 어노테이션) · helpers.go:171–174 · :216–224 · vsh(gitops-a) 13.4 · 13.5 머리 주석 :197–198 |

### 0-4. 문면 · plan · 앞 설계와의 차이(W-n — 승인 문면은 고치지 않는다)와 bn 편차 줄 원문

| # | 문면 · 앞 글 | 이 설계 | 근거 |
|---|---|---|---|
| W-1 | 차트 0.3.13(서버 v1.19.0) — tasks:218 · plan:17 · research:2264–2267 | 0.4.3(v1.23.0) | Q1 · 편차 1 |
| W-2 | 「마이그레이션 Job — Argo 훅 교착 시 PreSync Job」 | operator 런타임 Job(렌더 0) | Q2 · 편차 2 · §0-5 |
| W-3 | 스크립트가 store id를 Vault에 쓴다 | 스크립트 = OpenFGA 쪽만 · Vault = 블록 W′2 | Q4 · 편차 3 |
| W-4 | CLI v0.7.20(research:2265) | v0.9.0 | GHSA-6mmf · 편차 4 |
| W-5 | research 스니펫 limits 512Mi · `sslmode=require` · 사용자 `openfga` · store `joshuatech-*` · `FGA_API_URL` ns `platform` · `authz/` 경로(〔브리프 X14〕) · AUTHENTIK-D9 `existingSecret(uri)` · `migrationType job` · 「캐시·메트릭 활성」(research.md:2327–2330) | 256Mi · verify-full(kv url) · `openfga_owner` · `jt-dev` · `jt-prod` · `openfga.identity.svc` · `packages/authz/` · `datastore.uriSecret`(C-9) · operator(W-2) · checkQueryCache on · metrics off(C-3 — 수집 행 T098) | 편차 5 · research는 기록만 · (r0 고침 — 〔VA-15〕) |
| W-6 | 브리프 5-3 S 「VD-T082-1 라이브 확인(합성 튜플)」 | 로컬 리허설에서만(C-15) | 라이브 쓰기 최소화 |
| W-7 | 브리프 5-2 검사 16 「최소형 ⓪–⑧」 | 프로덕션 규모 ⓪–⑮(Q3 · r0 고침 2 〔N-5〕) | Q3 |
| W-8 | 브리프 C2 「SA create false + 패치」 | + 순수 SA `openfga`(automount false) — Job 토큰 통제(C-2) | §0-5 ② |
| W-9 | spec FR-045(spec.md:297) — `allow-kube-api` 적용 ns를 글자로 열거한다(`argocd` · … · `cloudflared` 10개) | 11개(`identity` — openfga-operator 파드만 · 계약 C · D) | Q2 · 편차 2 · 〔82-2〕 · 승인 문면이라 고치지 않는다(T080 W-5 선례 — t080-design.md:251) · (r0 고침 — 〔VA-2〕) |

**bn 편차 줄 원문**(컨트롤러가 커밋 ①에서 bn 「## T082」 새 절에 넣는다 — `r0-contract-first.md` 부록과 같은 글자 · 편차 2에 FR-045 · Role 아홉 — r0 고침 〔VA-2〕 · 〔VB-3〕):

```text
- 편차 1(판): 문면 차트 `openfga/openfga` 0.3.13(서버 v1.19.0) → **0.4.3(서버 v1.23.0)** — 0.3.13은 공개 GHSA-637h-v79h-mvqf(high · 전제 = checkQueryCache on + 모델 `or` — 둘 다 문면 값)와 medium 4 · low 1 범위 안이다 · 사용자 결정 2026-12-08 Q1(권고 (다)) · tasks · plan · research는 고치지 않는다(T080 Q2′ 선례) · 재질문 조건 = gitops PR-1 머지 전 v1.23.x · 0.4.x 새 패치 또는 v1.23.0에 걸리는 GHSA.
- 편차 2(마이그레이션): 문면 「마이그레이션 Job — Argo 훅 교착 시 PreSync Job으로 분리」 → **openfga-operator 0.1.0(차트 하위 차트)이 런타임 Job을 만든다** — 차트 훅 Job은 Argo PostSync 교착 · identity에 kube API egress 없음 · wait-for 이미지 root 거부의 세 겹으로 막힌다 · 사용자 결정 2026-12-08 Q2(C — 권고는 A initContainer) · 계약 network-policy `allow-kube-api`에 identity(operator 파드만 — 승인 spec FR-045가 글자로 열거한 10 ns와 다르다 · spec은 고치지 않는다) · Role 1(차트 규칙 여섯을 JSON6902 `test` 뒤 이름 넷으로 좁힌 규칙 아홉) · SA 둘.
- 편차 3(스크립트 · Vault 분할): 문면 「`openfga-stores.sh` … store id → Vault `kv/{env}/openfga/store_id`」 → **스크립트 = OpenFGA 쪽만(멱등 · `status` / `apply`) · Vault 쓰기 = 운영자 블록 W′2**(보안 입력 · `-cas` · 해시 되읽기 · 감사 장치 `file/`) · 사용자 결정 2026-12-08 Q4.
- 편차 4(CLI): research.md:2265 fga CLI v0.7.20 → **v0.9.0**(GHSA-6mmf ≥ v0.7.0 < v0.9.0 · CI 자산 `fga_0.9.0_linux_arm64.tar.gz`).
- 편차 5(자원 · 강화): research.md:2633 스니펫 limits memory 512Mi → **256Mi**(plan A14 0.2 GiB 안) · 문면 securityContext 4항목에 `readOnlyRootFilesystem: true`를 더함(로컬 리허설 VD-T082-ro로 확인 — 막히면 빼고 이 줄에 적는다).
```

### 0-5. operator 미확인 넷 — 원문으로 닫음(막힘 0)

operator의 Job 빌더는 하나뿐이다: op `internal/controller/helpers.go`:169–301 `buildMigrationJob`. 0.1.0 태그와 0.4.3 태그에서 이 파일 · `migration_controller.go` · `cmd/main.go` · `README.md`는 바이트가 같다(실측).

| # | 미확인(결정 정본 Q2) | 원문이 말하는 것 | 판정 · 이 설계의 처리 |
|---|---|---|---|
| ① | Job 파드 spec · PSA restricted 통과 | 컨테이너 = 이름 `migrate-database` · `Image: container.Image` · `ImagePullPolicy` · `Args: ["migrate"]` · `Env`(서버 컨테이너 env 복사 + `migrate.timeout` 있으면 `OPENFGA_TIMEOUT`) · `EnvFrom` · `Resources`(어노테이션 없으면 서버 값) · `VolumeMounts`(서버 마운트 + 마이그레이션 마운트) · **`SecurityContext: container.SecurityContext`**(helpers.go:249–259) / 파드 = `ServiceAccountName`(어노테이션 없으면 Deployment SA) · `RestartPolicy: Never` · `ImagePullSecrets` · **`SecurityContext: podSpec.SecurityContext`** · InitContainers(다른 컨테이너 → 네이티브 sidecar + 서버 initContainers + 마이그레이션 initContainers) · `Volumes`(서버 볼륨 + 마이그레이션 볼륨) · `NodeSelector` · `Tolerations` · `Affinity`(:261–290) — `automountServiceAccountToken` · host* · `hostPort`는 복사하지 않는다 | **통과**(추론 — 렌더 서버 파드가 restricted 조건을 모두 갖고 Job은 그 값을 그대로 쓴다 · 다른 컨테이너 · initContainers 0이라 sidecar 0). Job 이미지 = 서버 digest(같은 이미지 · `migrate` 하위 명령). 토큰은 SA `openfga` automount false로 막는다(C-2). **라이브 확인 = L3**(양성 증거 — ConfigMap `openfga-migration-status` 기록 = Job이 파드를 만들어 끝까지 돌았다 · VD-T082-op. 「PSA 위반 이벤트 0」 같은 음성 문구로 판정하지 않는다 — r0 고침 〔VB-8〕) |
| ② | DB CA(`/etc/pg/ca.crt` · verify-full) | 서버 Deployment의 `volumes` · `volumeMounts`를 그대로 복사(helpers.go:257 · :283) + `openfga.dev/migration-volumes` · `-volume-mounts`로 더할 수 있다(chart deployment.yaml:23–28 · op README:145–146). env `OPENFGA_DATASTORE_URI`(secretKeyRef)도 복사(op README:154 「the migration Job gets the OpenFGA container's environment, including `secretKeyRef` entries」) | **가능** — 서버에 `extraVolumes` `pg-ca`(Secret `pg-main-ca`) · `extraVolumeMounts` `/etc/pg`(ro)를 두면 Job이 같은 마운트를 갖는다. `migrate.extraVolume*`는 쓰지 않는다(검사 16.8이 `openfga.dev/migration-volume*` 0을 본다 — 렌더 밖 변경 차단). kv `url`의 `sslrootcert=/etc/pg/ca.crt` · `sslmode=verify-full` 그대로(〔검증 S26〕). 로컬 리허설 VD-T082-tls(자체 CA · verify-full)로 실물 확인 |
| ③ | 마이그레이션 전 서버 파드 게이팅 · 실패 때 상태 | operator는 레플리카 · 파드 템플릿을 바꾸지 않는다. **새 DB에서는 서버 readiness가 마이그레이션 끝까지 NotReady**(op README:19 「OpenFGA's readiness check (`MinimumSupportedDatastoreSchemaRevision`) keeps pods `NotReady` until the first migration has run」). 서버 쪽 원문: gRPC health `Check` → `Server.IsReady` → `datastore.IsReady` → `IsVersionReady`가 goose 리비전 < 4면 `IsReady: false`(메시지 「datastore requires migrations … Run 'openfga migrate'」) → `NOT_SERVING`(srv health.go:31–47 · server.go:1065–1081 · sqlcommon.go:1244–1269 · build.go:18 `MinimumSupportedDatastoreSchemaRevision int64 = 4` · run.go:1144–1145). 차트 readiness · liveness = gRPC 8081(chart deployment.yaml:452–488) — 판 올림 때는 옛 스키마가 이미 ≥ 4라 새 파드가 서고 Job이 나란히 돈다(op README:19) | **게이팅 = readiness**(initContainer 아님). 실패 갈래: Job 파드 실패 → `backoffLimit 3` → Job Failed → Deployment 조건 `MigrationFailed=True`(reason `MigrationJobFailed`) · 이벤트 `MigrationFailed` → 실패 Job을 60 s 남겼다가 지우고 다시 만든다(무한 재시도 · 운영자 재시작에도 유지 — migration_controller.go:24 · :164–185). 그동안 서버 파드는 NotReady · liveness(gRPC · initialDelay 60 s · period 10 s · threshold 12 — chart values.yaml:72–78)가 약 3분마다 컨테이너를 재시작 · Deployment `progressDeadlineSeconds`(기본 600 s) 뒤 `Progressing=False` → Argo **Degraded**. 파드가 아예 못 뜨는 Job(Secret 참조 오류 · 이미지 · 스케줄)은 스스로 실패하지 않아 템플릿이 바뀔 때 다시 만든다(:127–132). 실행 중 Job은 끊지 않는다(:133–141 · op README:17). 로컬 리허설 VD-T082-gate가 「migrate 전 NOT_SERVING → 뒤 SERVING」을 잰다 |
| ④ | Job 파드 · operator 파드의 NetworkPolicy | Job 파드 라벨 = `app.kubernetes.io/part-of: openfga` · `app.kubernetes.io/component: migration`(+ `migrate.labels`) — 서버 Service 선택자 라벨이 아니다(helpers.go:216–224 · op README:185 「A NetworkPolicy that allows database egress only for the OpenFGA pods' labels needs a rule for the migration pod too」). operator = in-cluster API(Deployment · Job · ConfigMap · Lease · Event — 차트 Role 규칙 여섯 → 패치 뒤 아홉(C-27 · r0 고침 2 〔N-5〕) · cache는 watch ns 하나 — main.go:76–92) · 8081 healthz(kubelet) · metrics 0 | **Job 파드**: identity의 `allow-egress-to-data`(5432 → data) · `allow-dns`가 podSelector `{}`라 이미 덮인다 — 정책 변경 0(gitops `platform/policies/policies-matrix.yaml` · `policies-common.yaml` origin/main). **operator 파드**: kube API egress가 없다(gitops `platform/policies/README.md`:93 · np:36) → 계약 C · D(**identity `allow-kube-api` — operator 파드만**) · 정책 한 장(D4-5). kubelet 프로브 ← 노드는 정책이 막지 않는다(T041 VD-P 실측 — content/tmp/003-t041/2026-09-08.md:33). 라이브 확인 = L3(VD-T082-op · VD-T082-probe) |

부가로 닫은 것(Q2 결정 정본의 「operator 이미지 digest · 공개 GHSA · RBAC 규칙 정확 집합 · operator 리소스 · 프로브 · metrics」):

| 항목 | 실측 |
|---|---|
| 이미지 digest | C-1 — 인덱스 `bb0c5c12…fd78`(멀티아치 · attestation 매니페스트 둘 · cosign `.sig` 태그) · 빌드 Dockerfile = golang 1.26.8 + `gcr.io/distroless/static:nonroot`(digest 고정 · `USER 65532:65532`) — op Dockerfile:1–25 |
| 공개 GHSA | helm-charts 저장소 권고 0 · Go 모듈 `github.com/openfga/helm-charts/operator` 권고 0(12-08 익명 GET). 의존: k8s client 0.35.3 · controller-runtime 0.23.3(go.mod) — Go 1.26.8 툴체인(서버 이미지의 Go 툴체인도 같은 급)의 표준 라이브러리 취약점 여부는 판정하지 않고 받아들인다 → §5 R-7(r0 고침 — 〔VB-13〕) |
| RBAC 규칙 | opchart templates/role.yaml:9–28 = r0 렌더 — `apps/deployments` {get, list, watch} · `apps/deployments/status` {patch} · `batch/jobs` {get, list, watch, create, delete, patch} · `""/configmaps` {get, list, watch, create, update} · `coordination.k8s.io/leases` {get, list, watch, create, update} · `""/events` {create, patch} · ClusterRole 0 · Secret 권한 0(op README:154 「never reads Secrets itself」). 쓰기 동사에 이름 제한이 없어 C-27로 이름 넷에 좁힌다 → 렌더 규칙 아홉(부록 A)(r0 고침 — 〔VB-3〕) |
| 리소스 · 프로브 · metrics | requests 10m · 64Mi · limits 128Mi · liveness `/healthz` · readiness `/readyz`(포트 `healthz` 8081 · `healthz.Ping` — main.go:111–118) · `--metrics-bind-address=0`(metrics off · 인증 없는 HTTP라 켜지 않는다 — op README:167) |
| 조정 범위 | Deployment 선택 = 라벨 `part-of: openfga` + `component: authorization-controller` + 어노테이션 `openfga.dev/migration-enabled: "true"`(migration_controller.go:48 · :323–341) — Authentik Deployment는 라벨이 달라 건드리지 않는다. 다른 디렉터리의 Deployment가 이 라벨 · 어노테이션을 달면 operator가 그 이미지로 Job을 만든다 → 계약 ⑮ ③ · ④가 막는다(C-28 — r0 고침 〔VB-2〕). cache = watch ns(identity)의 Deployment · Job · ConfigMap 전체(main.go:76–82 — 읽기 범위 · §5 R-2) |

---

## 1. AC 대응과 합격선

### 1-1. 과제 ↔ AC ↔ 합격선

| 과제 마디 | AC · 근거 | 합격선(증거) |
|---|---|---|
| `platform/openfga/` Application(차트 · replicas 1 · ES 둘 · playground off · checkQueryCache on · log json · securityContext 4 · reloader) | US4 AC5(spec:108) · FR-025 · FR-045 · FR-049 | gitops PR-1 validate `[PASS] 16 FGA` · Argo `platform-openfga` Synced/Healthy · Deployment `openfga` 1/1 · 블록 V `deploy` PASS |
| 마이그레이션(문면 Job) | 편차 2 | V `deploy`(C-26 — 지속 증거): ConfigMap `openfga-migration-status`(controller ownerReference UID = Deployment `openfga` · 라벨 managed-by `openfga-operator` · `version` = `sha256:` + 서버 기록값 hex · `trigger` = 어노테이션) · Deployment 조건 `MigrationFailed` 없음/False · 서버 Ready(이벤트는 INFO)(r0 고침 — 〔VB-8〕) |
| `openfga-stores.sh` 멱등(store 둘 · 모델) | FR-025(store env별 선언) · tasks.md:218 문면 「멱등 — 같은 이름 store 재사용 · 모델 동일하면 다시 쓰지 않음」(r0 고침 — 〔VA-14〕: r0의 「spec:308」은 TenantMembership 줄이었다) | 블록 S1: 1회차 `changes this run: 4`(또는 기존 상태에 맞는 수) · 2회차 `changes this run: 0` · `STORE jt-dev <ULID>` · `STORE jt-prod <ULID>` · 뒤이은 S0 `post` 계획 0 |
| store id → `kv/{env}/openfga/store_id` · 호출자 사본 preshared 같은 값 | FR-017 · FR-025 · dm:180 | 블록 W′2 `w2fga=PASS 4/4 readback=match` · R′ `post` `gate=PASS n/n`(세 preshared 해시 같음 · store id 꼴 · sentinel 0) |
| `ci.yml` `fga model validate/test` | FR-025 · tasks.md:218 문면 · 헌법 II(시험 먼저)(r0 고침 — 〔VA-14〕: r0의 「plan A12」는 cloudflared · tester 항목(plan.md:195)이었다) | job `authz-model` 초록(PR · main) · 빨강 관찰 증거(변이 모델 — validate `is_valid:false` · test 실패) |
| (이어받음) T078 러너 · 짝 하네스 | t077:49 · :364 | 짝 하네스 C02 · C03 · C13 · S02 PASS · run-all 초록 |
| (이어받음) 면제 해제 | t075:887 | PR-2 머지 → identity-admin dev · prod 재기동 · 기동 검사(게이트 2) PASS(V `exempt`) |

### 1-2. 착수 전 기대(올바른 이유의 빨강)

- vts `fga-*` 사례: 검사 16이 없으니 `+[FAIL] 16.n` 단언 전부 빨강 · `+[PASS] 16 FGA` 빨강.
- `tests/infra/openfga-stores.tests.ps1`: 스크립트가 없으니 전 사례 빨강(「script missing」 한 줄 FAIL이 아니라 사례마다 — 하네스가 스크립트 부재를 사례별 FAIL로 센다).
- `tests/scripts/ci-authz-model.tests.ps1`: ci.yml에 job이 없으니 단언 전부 빨강.
- 블록 하네스: 블록 파일이 없으니 정적 관문 `ST-static-<블록>` 빨강(S0 · S1 따로 — r0 고침 〔VB-4〕).
- 짝 하네스 C02(새 id 넷 Job · `18 passed`): T082 전 러너는 pending이라 빨강 → `$FgaPendingIds = @()` 뒤 초록.

### 1-3. 초록이 되는 순서

로컬 리허설-a(VD-T082-ro · pg18 · tls · gate · log — 컨트롤러) → 리허설-b1(fga 실물 출력 캡처 — 컨트롤러 · M2 전 · 계약 글자를 쓰지 않으므로 커밋 ① 전후 무관 — r0 고침 2 〔N-2〕) ∥ 계약 커밋 ①(U-1 답 뒤) → 모노레포 조각 M1–M4(시험 먼저 · M3만 커밋 ① 뒤) → 리허설-b2(스크립트 2회 · VD-T082-1 · VD-T082-2 — 컨트롤러) → 커밋 ② · push → L1(R′ `pre` · W′1) → PR-A 머지 → gitops 조각 G1 · G2 → PR-1 CI 초록 → L2 관문(cosign 두 이미지 · 재질문 조건) → L3 머지 · 관찰 → L4 S0 → S1 → S0 `post` → L5 W′2 · R′ `post` · V `post` → 커밋 ②-P2(G · H) → PR-2 → L6 관문 · 머지 · V `exempt` → L7 T078 · tick. (r0 고침 — 〔VA-11〕 · 〔VB-4〕 · 〔VB-7〕 · 〔VB-9〕 · 〔VB-11〕)

### 1-4. tick 조건

모두 충족: ① PR-1 · PR-2 머지 · Argo Synced/Healthy ② V `deploy` PASS(마이그레이션 증거 C-26) ③ S1 2회차 `changes this run: 0` · S0 `post` 계획 0 ④ W′2 · R′ `post` PASS ⑤ V `exempt` PASS(identity-admin dev · prod Ready · 면제 = `AUTHENTIK_API_TOKEN`뿐) ⑥ CI `authz-model` 초록 ⑦ run-all · vts 초록 ⑧ VD-T082-* 결과는 bn 「## T082」 · report.md에만 적는다 — tasks.md 편집은 T082 체크박스 tick 하나다(T082는 spec VD 항목 VD-1–VD-9를 맡지 않아 `.claude/rules/specs.md` 「Allowed edits」의 VD 한 줄 대상이 아니다 · spec.md:355–364).(r0 고침 — 〔VA-4〕)

### 1-5. report 편차 후보(`/finish`가 report.md 「편차」 · 「위험」으로 옮긴다)

- 〔82-1〕 판 0.3.13 → 0.4.3(편차 1) · 〔82-2〕 Job → operator(편차 2 · 계약 C · D · RBAC — `allow-kube-api` 적용 ns가 승인 spec FR-045의 열거 10과 달라 11(W-9 · spec은 고치지 않는다) · Role은 이름 넷으로 좁힘(C-27)) · 〔82-3〕 스크립트 · Vault 분할(편차 3) · 〔82-4〕 CLI v0.9.0 · 〔82-5〕 256Mi · readOnlyRootFilesystem · 〔82-6〕 VD-T082-1 로컬만(C-15) · 〔82-7〕 validate 한도 40분(C-12) · 〔82-8〕 받아들인 위험 U-1(답에 따라). (r0 고침 — 〔VA-2〕 · 〔VB-3〕)

### 1-6. 다른 과제와의 경계(끌어오지 않는다)

| 과제 | 경계 |
|---|---|
| T078 [X] | 러너 `$FgaPendingIds`를 비우고(C-23) gitops `job-authz-assert.yaml`에 새 id 넷을 더하는 것까지가 T082다(합성 주체 · 옛 id 둘 유지 · `--tail=50` 안 — VD-T082-a). 렌더 포함 · 라이브 판정 = T085 |
| T080 | 같은 ns · PR-A #66이 vsh · vts · tests/README · vyml을 고친다 → PR-1은 PR-A 머지 뒤 main 위에서 연다. 검사 번호 16 · 허용 목록 행은 authentik 다음. T080 PR-C(authentik sourceRepos)와 PR-2가 같은 파일(C-14) |
| T081 | `AUTHENTIK_API_TOKEN` 면제는 남는다(PR-2 뒤 면제 = 그것 하나) · seed 게이트 2는 T081 뒤 |
| T083 | `seed_tenant`가 owner 튜플을 쓴다(수동 쓰기 금지). 전제 = S가 쓴 모델 · W′2의 store id · preshared(bn:5068) |
| T084 | `secret-rotation.md` 행: platform preshared + env 사본 둘 — 지금 꼴은 겹침 없는 교체(C-10). 겹침 회전을 쓰려면 T084가 **계약 E를 먼저 고친다**(platform 값의 꼴 · 쉼표 목록이면 원소마다 43자 · 빈 원소 0을 R′가 본다 · 회전 중 세 값 판정 예외) · owner `password`+`url` 동반 회전 · OIDC admin 뒤 블록의 root 토큰 대체(r0 고침 — 〔VB-10〕) |
| T085 | authz-assert 렌더(wave 70) · check E2E · checkQueryCache TTL(10 s — srv config.go:44) 고려 |
| T097 · T098 | pg 연결 상한 / identity 2112 · operator metrics 수집(지금 off) · `prometheus.io/*` 파드 어노테이션(〔B1〕) |
| T106 · T114 | DB 복원 뒤 store id 재정렬 + **`migration.trigger` 새 값**(복원한 스키마와 ConfigMap 기록이 어긋날 수 있다 — §5 R-5) |
| T111 | k8s-security: 「OpenFGA 단일 인스턴스 · 전역 preshared」 + operator 권한(U-1 · 남는 `jobs create` — ValidatingAdmissionPolicy(U-1 (가′))를 고르지 않으면 그 후보) |
| T116 | 판 올림(operator main 빌드 · Go 툴체인 — §5 R-7 · Role 패치의 `test` 값은 판 올림 PR이 차트 규칙과 함께 다시 본다(C-27)) |
| UD-1 | identity-admin 코드 변경 0 → 이미지 재발행 · main 발행 0(VD-T082-1이 어긋나 `openfga.py`를 고치게 되면 그때 UD-1을 다시 여쭌다) |

---

## 2. 결정

### D1 범위 · 산출물

- 모노레포(브랜치 `003-platform-foundation`): 계약 A–F(커밋 ①) · G–H(커밋 ②-P2) · bn 「## T082」 · `packages/authz/model.fga.yaml` · `.github/workflows/ci.yml`(job `authz-model`) · `tests/scripts/ci-authz-model.tests.ps1` · `infra/bootstrap/openfga-stores.sh` · `tests/infra/openfga-stores.tests.ps1`(+ 가짜 `fga` 픽스처 · 리허설-b1 실물 캡처) · `tests/run-all.ps1`(슬롯 1b8 · 1o — r0 고침 〔VA-7〕) · `specs/003-platform-foundation/design/t082-design.md`(이 설계 확정본) · `design/t082-blocks/` · `tests/platform/identity.tests.ps1` · `tests/scripts/identity-tests.tests.ps1` · `tests/platform/cluster.tests.ps1` · `docs/runbooks/{bootstrap.md, vault-unseal.md}` · `specs/003-platform-foundation/quickstart.md`:36 · `content/tmp/003-t082/`.
- gitops PR-1: `platform/openfga/{kustomization.yaml, externalsecrets.yaml, serviceaccount.yaml, README.md}` · `platform/policies/policies-common.yaml`(identity `allow-kube-api` 한 장 · 머리 「allow-kube-api 10 · 49장」 → 11 · 50장) · `platform/policies/README.md`(:62 · :93 · :169 · :185 · :306 · :317 줄) · `platform/policies/tests/{job-authz-assert.yaml, configmap-assert-config.yaml:16, README.md:282}` · `tests/validate.sh`(검사 16 · 허용 목록 행 · `POLICY_SETS` identity · 기록값) · `tests/validate.tests.sh` · `tests/fixtures/fga-render/**` · `tests/fixtures/positive/platform/policies/policies-common.yaml`(identity `allow-kube-api` 한 장 — D4-5와 같은 꼴 · r0 고침 〔VA-3〕) · `POLICY_SETS` identity로 5.2가 FAIL하게 되는 `tests/fixtures/pol-*/**`(빌더가 실행으로 전수 — G1) · `tests/README.md` · `.github/workflows/validate.yml`(한도 40 · render-diff 주석) · `platform/README.md`:28 · `clusters/oci-k3s/apps/README.md`:30 · `clusters/oci-k3s/apps/platform-openfga.yaml`(머리 주석만 — 「T041 시점」 · 「T082가 채운다」 문구).
- gitops PR-2: `apps/identity-admin/overlays/{dev,prod}/kustomization.yaml`(`JT_PLACEHOLDER_EXEMPT` 값) · vsh 14.4 값 사본 · 픽스처 · `clusters/oci-k3s/projects/platform.yaml`:79–80 삭제(+ 주석 :78).
- 하지 않는 것: identity-admin 코드 · 이미지 · `conf.py` 면제 상한 · Authentik · CNPG DB/role(T054 기존) · authz-assert 렌더(T085) · `secret-rotation.md`(T084).

### D2 디렉터리 트리(T082 뒤 — 새 것 · 바뀌는 것만)

```text
joshuatech_ver2/
├── .github/workflows/ci.yml                          (job authz-model 더함)
├── infra/bootstrap/openfga-stores.sh                  (새로)
├── packages/authz/{model.fga, model.fga.yaml}         (.yaml 새로)
├── specs/003-platform-foundation/
│   ├── contracts/{gitops-repo.md, network-policy.md}  (A · B · C · D / G · H)
│   ├── data-model.md                                  (E · F)
│   ├── quickstart.md                                  (:36 allow-kube-api 11)
│   └── design/{t082-design.md, t082-blocks/, build-notes.md}
├── tests/
│   ├── infra/openfga-stores.tests.ps1 · infra/fixtures/openfga-stores/{fake-fga.sh, captured/}   (r0 고침 — 〔VB-7〕)
│   ├── scripts/ci-authz-model.tests.ps1 · scripts/identity-tests.tests.ps1
│   ├── platform/{identity.tests.ps1, cluster.tests.ps1}
│   └── run-all.ps1                                    (1b8 · 1o — r0 고침 〔VA-7〕)
└── docs/runbooks/{bootstrap.md, vault-unseal.md}

platform-gitops/
├── platform/openfga/{kustomization.yaml, externalsecrets.yaml, serviceaccount.yaml, README.md}
├── platform/policies/{policies-common.yaml, README.md, tests/{job-authz-assert.yaml, configmap-assert-config.yaml, README.md}}
├── tests/{validate.sh, validate.tests.sh, README.md, fixtures/fga-render/<사례>/…, fixtures/positive/platform/policies/policies-common.yaml, fixtures/pol-*/…}
├── .github/workflows/validate.yml
├── platform/README.md · clusters/oci-k3s/apps/{README.md, platform-openfga.yaml}
└── (PR-2) apps/identity-admin/overlays/{dev,prod}/kustomization.yaml · clusters/oci-k3s/projects/platform.yaml
```

### D3 계약 먼저(순서 · 원문은 §4-2)

1. 커밋 ①(리허설-a 뒤 · 빌드 조각 전): A(gr 「(T082)」 줄) · B(허용 목록 행) · C · D(np `allow-kube-api`) · E · F(dm) + quickstart:36 + bn 「## T082」 머리 · 편차 다섯 + 이 설계 확정본.
2. 커밋 ②-P2(L5 R′ `post` PASS 뒤 · PR-2 전): G · H(gr 면제 값 두 자리).
3. 대조기(스크래치 `t082/design/scripts/cf-verify-t082.mjs`)는 커밋 전 컨트롤러가 다시 돌린다 — HEAD가 `3d6cb35`에서 움직였으면 줄 번호를 다시 잡는다.

### D4 gitops `platform/openfga/` 파일 전문 · 렌더 실측

#### D4-1 `platform/openfga/kustomization.yaml`

(sha256 `cb5d62f79045a83a8d0ecfbf8ddee6b150ba1980a78617bb3f0a8e0e652deeb1` — 렌더한 그 파일 · r0 고침 〔VB-3〕: 머리 주석 다섯 줄 · patches 둘째(Role `test` + `replace`)를 더했다 — r0 판 `5674987d…901a`)

```yaml
# platform/openfga/ — OpenFGA v1.23.0(차트 openfga 0.4.3) · 외부 PG(CNPG `openfga` · verify-full) · preshared 인증 · 마이그레이션 = openfga-operator 0.1.0(하위 차트) (T082)
#
# 정본 계약(모노레포 specs/003-platform-foundation/):
#   - contracts/gitops-repo.md §sync-wave 단일 표(wave 번호는 그 표에만) · §Application 규약(플랫폼 표준 syncPolicy · 워크로드 강화: helm 컴포넌트는
#     values에 securityContext 4항목 명시) · §이미지(태그에 @sha256 병기) · §ExternalSecret 규약(store vault-platform · platform/ 접두 — validate 3.3) ·
#     §validate.yml 4 「(T047) 차트 저장소 허용 목록」 openfga 행 · 「(T082) platform/openfga 렌더」(검사 16 FGA)
#   - network-policy.md(ns identity = PSA restricted · ingress 8080 ← jt-dev · jt-prod / egress data 5432 /
#     kube API 6443 = operator 파드만(allow-kube-api — T082 보정))
#   - identity-admin-api.md(OPENFGA_API_URL 기본 http://openfga.identity.svc:8080 = Service `openfga` 포트 이름 http)
#   - data-model.md §8(kv platform/db/openfga/owner `url` · kv platform/openfga/preshared `key`)
#   설계: 모노레포 specs/003-platform-foundation/design/t082-design.md(D2 · D4 · D5).
#
# ⚠ 머지 = 배포다(automated). 머지 전에 운영자가 kv platform/openfga/preshared를 시드한다(README §0 — 모노레포 블록 R′ · W′1).
#   시드 전에 머지하면 wave "0" ES가 SecretSyncedError → 그 sync가 Failed → 같은 리비전으로는 다시 시작하지 않는다.
# ⚠ 마이그레이션(설계 D4 · 사용자 결정 Q2 = operator): 차트 기본(post-* 훅 Job + k8s-wait-for)은 Argo CD에서 교착한다. operator 모드에서는
#   차트가 훅 Job · wait-for initContainer · 옛 RBAC를 렌더하지 않고(templates/job.yaml:1 · deployment.yaml:87–131 · rbac.yaml:1),
#   operator가 Deployment `openfga`를 보고 Job `openfga-migrate`를 만든다(이미지 · env · securityContext · 볼륨 · 마운트 · nodeSelector를
#   Deployment에서 그대로 복사 — operator internal/controller/helpers.go buildMigrationJob). 새 DB에서는 서버 readiness(grpc health —
#   스키마 리비전 < 4면 NOT_SERVING)가 마이그레이션 끝까지 파드를 NotReady로 둔다(operator README 「How It Works」).
#   Job은 Argo가 추적하지 않는 런타임 객체다(ownerReference = Deployment) — 렌더에는 없다.
# ⚠ 차트 함정(렌더 실측 — 설계 D4-6):
#   - helmCharts[].namespace는 operator 하위 차트에 필수다 — 그 템플릿만 metadata.namespace · RoleBinding 주체 ns를 .Release.Namespace로 쓴다
#     (빠지면 `default`). 본 차트 객체는 ns를 쓰지 않는다(Argo destination이 채운다).
#   - 차트에 automountServiceAccountToken 값이 없다(이슈 #117) — 아래 serviceaccount.yaml(SA `openfga` automount false) + patches로 막는다.
#     Job은 파드 수준 automount를 복사하지 않으므로 SA 수준 false가 Job의 유일한 통제다.
#   - playground 기본 true(preshared와 같이 켜면 서버가 기동 거부) · replicaCount 3 · pullPolicy Always · metrics on — 모두 아래에서 명시해 끈다/고친다.
#   - prometheus.io/* 파드 어노테이션은 metrics off여도 렌더된다(templates/deployment.yaml:67–69 — 수집 행은 T098).
#   - 컨테이너 포트 playground 3000 · profiler 3001은 꺼도 선언된다(리슨 0 · Service 포트 0 — 검사 16이 정확 집합으로 본다).
#   - 최상위 values.schema.json이 additionalProperties: false라 최상위 키 오타는 렌더가 막는다. 하위 키 일부는 열려 있다 — 방어는 검사 16.
#   - operator Role(opchart templates/role.yaml)의 쓰기 동사는 이름 제한이 없다(configmaps update · jobs delete/patch · deployments/status patch ·
#     leases update — 같은 ns의 Authentik 블루프린트 ConfigMap도 고칠 수 있다). 아래 patches 둘째가 upstream 규칙 여섯을 `test`로 확인한 뒤
#     operator가 쓰는 이름 넷(openfga-migration-status · openfga-migrate · openfga · openfga-operator-leader — operator helpers.go ·
#     cmd/main.go)으로 좁힌다. 차트 판 올림으로 upstream 규칙이 바뀌면 `test`가 렌더를 실패시킨다(검사 16.0 — 다시 검토). create · list · watch는
#     이름으로 좁힐 수 없어 남는다(설계 R-1 · U-1).
#
# 이 디렉터리가 만들지 "않는" 것: Namespace · PSA 라벨 · NetworkPolicy(→ platform/policies/) · CNPG Database · DatabaseRole · 그 비밀번호 ES
#   (→ platform/cnpg-databases/) · CA 미러 pg-main-ca(→ platform/kafka-topics/) · store · model(→ 모노레포 infra/bootstrap/openfga-stores.sh) · Vault 값(운영자).
#
# 되돌리기(README §5): Application prune:false — revert 머지는 객체를 지우지 않는다. Deployment `openfga` → operator Deployment → ES 둘(Secret GC) →
#   Role · RoleBinding · SA 둘 · Service 순으로 운영자가 지운다. DB `openfga`는 retain(platform/cnpg-databases) — store · 튜플이 남는다.
#
# ⚠ 전역 `namespace:` 변환기 · `commonLabels`를 두지 않는다(authentik · vault · reloader 선례) — 순수 매니페스트는 각자 metadata.namespace를 적는다.
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - serviceaccount.yaml           # SA `openfga`(automount false) — 서버 Deployment와 operator가 만드는 마이그레이션 Job이 쓴다
  - externalsecrets.yaml          # 리소스 wave "0" — ExternalSecret 2(openfga-datastore · openfga-preshared) — 시드 전 머지 금지(README §0)

helmCharts:
  - name: openfga
    repo: https://openfga.github.io/helm-charts   # HTTPS helm repo — `oci://` 접두 금지(허용 목록 행)
    version: 0.4.3                                # appVersion v1.23.0. 대조용 실측(값 고정 아님 — 기록값은 tests/validate.sh): tgz sha256
    releaseName: openfga                          # 필수 — fullname `openfga` → Service/Deployment `openfga`(identity-admin 기본 URL)
    namespace: identity                           # 필수 — operator 하위 차트 객체 ns · RoleBinding 주체 ns(위 ⚠)
    includeCRDs: false                            # 이 차트에는 CRD가 없다(명시만)
    skipTests: true                               # helm test Pod(securityContext 없음 — PSA restricted 거부) 0
    valuesInline:
      replicaCount: 1                             # 차트 기본 3 — 과제 문면 1
      image:
        repository: openfga/openfga
        tag: "v1.23.0@sha256:2a1b4ef95f2f27e6d420f11cf14390b4f537e699de8d18b6a07d8b355e11cf02"   # 멀티아치 인덱스 digest — 렌더 = repo:tag@digest
        pullPolicy: IfNotPresent                  # 차트 기본 Always
      serviceAccount:
        create: false                             # 차트 SA 0 — 이름만 쓴다(아래 serviceaccount.yaml)
        name: openfga
      annotations:                                # Deployment `openfga` metadata.annotations(operator 어노테이션과 합쳐진다)
        argocd.argoproj.io/sync-wave: "1"         # 리소스 수준 wave — ES(wave "0")가 SecretSynced여야 Deployment를 적용한다
        reloader.stakater.com/auto: "true"        # T046 — ES Secret · pg-main-ca 변경 → 롤아웃(preshared 키는 기동 때 한 번 읽는다)
      podSecurityContext:
        runAsNonRoot: true
        runAsUser: 65532                          # 이미지 USER 65532(config 실측)
        runAsGroup: 65532
        seccompProfile:
          type: RuntimeDefault
      securityContext:                            # 서버 컨테이너 — operator가 마이그레이션 Job 컨테이너에 그대로 복사한다
        allowPrivilegeEscalation: false
        capabilities:
          drop: [ALL]
        runAsNonRoot: true
        readOnlyRootFilesystem: true
        seccompProfile:
          type: RuntimeDefault
      resources:
        requests:
          cpu: 50m
          memory: 128Mi
        limits:
          memory: 256Mi                           # CPU limit 없음(저장소 관례) — Job도 이 값을 쓴다(datastore.migrations.resources 비움)
      nodeSelector:
        role: platform
      extraVolumes:
        - name: pg-ca
          secret:
            secretName: pg-main-ca                # T056 미러(ca.crt만 — 소유 platform/kafka-topics)
      extraVolumeMounts:
        - name: pg-ca
          mountPath: /etc/pg                      # kv url의 sslrootcert=/etc/pg/ca.crt(verify-full) — Job도 이 마운트를 복사한다
          readOnly: true
      datastore:
        engine: postgres
        uriSecret: openfga-datastore              # 차트가 키 `uri`로 읽는다(ES가 kv `url`을 `uri`로 옮긴다)
        applyMigrations: true                     # operator 모드의 조건(false면 operator 어노테이션이 빠지고 마이그레이션 0)
        maxOpenConns: 10                          # 서버 기본 30 — pg-main max_connections 100 공유(T097)
        maxIdleConns: 5
      authn:
        method: preshared
        preshared:
          keysSecret: openfga-preshared           # 차트가 키 `keys`로 읽는다(쉼표 목록 — 지금 키 하나)
      playground:
        enabled: false                            # 차트 기본 true — preshared와 같이 켜면 서버가 기동을 거부한다
      checkQueryCache:
        enabled: true                             # 과제 문면 — GHSA-637h는 v1.23.0에서 고쳐졌다
      log:
        format: json
        level: info
      telemetry:
        metrics:
          enabled: false                          # 2112 수집 행 없음(T098)
      openfga-operator:
        enabled: true                             # 사용자 결정 Q2 — 마이그레이션을 operator가 맡는다
        fullnameOverride: openfga-operator        # SA · Role · RoleBinding · Deployment 이름(기본 openfga-openfga-operator)
        watchNamespace: identity                  # Role · RoleBinding · --watch-namespace(비우면 파드 ns — 명시)
        image:
          repository: ghcr.io/openfga/openfga-operator
          tag: "0.1.0@sha256:bb0c5c12c9c70e1c030d7830a492f5dc13d44f6042340b397c7ea589c5b4fd78"   # 차트 appVersion 0.1.0 태그의 멀티아치 인덱스 digest
          pullPolicy: IfNotPresent
        podSecurityContext:                       # 차트 기본과 같다 — 명시(검사 16이 렌더 값을 본다)
          runAsNonRoot: true
          seccompProfile:
            type: RuntimeDefault
        securityContext:
          allowPrivilegeEscalation: false
          capabilities:
            drop: [ALL]
          readOnlyRootFilesystem: true
          runAsNonRoot: true
          runAsUser: 65532
          seccompProfile:
            type: RuntimeDefault
        leaderElection:
          enabled: true                           # 차트 기본 — 롤아웃 중 두 파드가 겹쳐도 하나만 조정한다(Lease openfga-operator-leader)
        metrics:
          enabled: false                          # 차트 기본 — 인증 없는 HTTP(수집 행 없음)
        migrationJob:
          backoffLimit: 3                         # 차트 기본
          activeDeadlineSeconds: 0                # 차트 기본 — 006 CONCURRENTLY 색인을 끊지 않는다(멈추면 운영자가 Job을 지운다 — README §3)
          ttlSecondsAfterFinished: 300            # 차트 기본 — 성공 기록은 ConfigMap openfga-migration-status · Deployment 이벤트
        resources:
          requests:
            cpu: 10m
            memory: 64Mi
          limits:
            memory: 128Mi
        nodeSelector:
          role: platform

patches:
  - target:
      group: apps
      version: v1
      kind: Deployment
      name: openfga
    patch: |-
      - op: add
        path: /spec/template/spec/automountServiceAccountToken
        value: false
  - target:
      group: rbac.authorization.k8s.io
      version: v1
      kind: Role
      name: openfga-operator
    patch: |-
      - op: test
        path: /rules
        value:
          - { apiGroups: [apps], resources: [deployments], verbs: [get, list, watch] }
          - { apiGroups: [apps], resources: [deployments/status], verbs: [patch] }
          - { apiGroups: [batch], resources: [jobs], verbs: [get, list, watch, create, delete, patch] }
          - { apiGroups: [""], resources: [configmaps], verbs: [get, list, watch, create, update] }
          - { apiGroups: [coordination.k8s.io], resources: [leases], verbs: [get, list, watch, create, update] }
          - { apiGroups: [""], resources: [events], verbs: [create, patch] }
      - op: replace
        path: /rules
        value:
          - { apiGroups: [apps], resources: [deployments], verbs: [get, list, watch] }
          - { apiGroups: [apps], resources: [deployments/status], verbs: [patch], resourceNames: [openfga] }
          - { apiGroups: [batch], resources: [jobs], verbs: [get, list, watch, create] }
          - { apiGroups: [batch], resources: [jobs], verbs: [delete, patch], resourceNames: [openfga-migrate] }
          - { apiGroups: [""], resources: [configmaps], verbs: [get, list, watch, create] }
          - { apiGroups: [""], resources: [configmaps], verbs: [update], resourceNames: [openfga-migration-status] }
          - { apiGroups: [coordination.k8s.io], resources: [leases], verbs: [create] }
          - { apiGroups: [coordination.k8s.io], resources: [leases], verbs: [get, update], resourceNames: [openfga-operator-leader] }
          - { apiGroups: [""], resources: [events], verbs: [create, patch] }
```

#### D4-2 `platform/openfga/externalsecrets.yaml`

(sha256 `6f244988af5c751ea235c783ea1ec1d5047e5350d8f2a456d93dd1603153f897`)

```yaml
# platform/openfga/externalsecrets.yaml — ExternalSecret 2(ns identity · store vault-platform · 리소스 wave "0") (T082)
#
# 계약: gitops-repo.md §ExternalSecret 규약(v1 · refreshInterval 5m · refreshPolicy Periodic · creationPolicy Owner · validate 3.0 · 3.1 · 3.3) · data-model.md §8.
# 이름 = target.name — 차트가 만드는 이름(`openfga-datastore-secret` — datastore.uri를 쓸 때만)과 겹치지 않는다.
# 키 이름은 차트가 정한다: datastore.uriSecret → 키 `uri` · authn.preshared.keysSecret → 키 `keys`(templates/_helpers.tpl:201–206 · deployment.yaml:279–284).
#   kv property는 `url` · `key`라서 secretKey로 이름을 바꿔 옮긴다.
# 내용은 계약 「(T082)」 줄의 ES 표 그대로다(검사 16 — dataFrom · target.template 금지 · property 필수: property가 없으면 ESO가 kv 비밀 전체를 JSON으로 넣는다).
# 자리: kv platform/openfga/preshared(· 그 아래)를 읽는 ES는 이 디렉터리에만, kv platform/db/openfga/owner를 읽는 ES는 이 디렉터리와 platform/cnpg-databases에만(검사 16.13).
# ⚠ 두 kv가 머지 전에 있어야 한다(README §0). platform/db/openfga/owner는 T054가 이미 시드했다(url 꼴은 블록 R′가 본다).
# ⚠ preshared 값은 호출자 사본 kv/{dev,prod}/openfga/preshared와 같아야 한다(회전 시 함께 — 런북 secret-rotation.md · T084).
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: openfga-datastore
  namespace: identity
  annotations:
    argocd.argoproj.io/sync-wave: "0"
spec:
  refreshPolicy: Periodic
  refreshInterval: 5m
  secretStoreRef: { kind: ClusterSecretStore, name: vault-platform }
  target:
    name: openfga-datastore
    creationPolicy: Owner
  data:
    - { secretKey: uri, remoteRef: { key: platform/db/openfga/owner, property: url } }
---
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: openfga-preshared
  namespace: identity
  annotations:
    argocd.argoproj.io/sync-wave: "0"
spec:
  refreshPolicy: Periodic
  refreshInterval: 5m
  secretStoreRef: { kind: ClusterSecretStore, name: vault-platform }
  target:
    name: openfga-preshared
    creationPolicy: Owner
  data:
    - { secretKey: keys, remoteRef: { key: platform/openfga/preshared, property: key } }
```

- 이 파일의 머리 주석은 렌더 뒤 한 번 고쳤다(「검사 16.12」 → 「16.13」 — D5 번호) · 다시 렌더한 결과는 D4-6 sha와 바이트 같다(주석은 렌더에 나오지 않는다).

#### D4-3 `platform/openfga/serviceaccount.yaml`

(sha256 `f9f1c0f24aa763a3036ace744bdc16ba346d79739587e58830de0e54dfdcae68`)

```yaml
# platform/openfga/serviceaccount.yaml — SA `openfga`(ns identity · automount false) (T082)
#
# 쓰는 곳: 서버 Deployment `openfga`(values serviceAccount.name) · operator가 만드는 마이그레이션 Job(어노테이션
#   openfga.dev/migration-service-account가 없으면 Deployment의 SA를 쓴다 — operator helpers.go buildMigrationJob).
# automountServiceAccountToken: false가 Job 파드의 유일한 토큰 통제다 — operator는 파드 수준 automount를 Job에 복사하지 않는다.
#   서버 Deployment는 kustomization.yaml patches로 파드 수준 false를 한 겹 더 둔다. 어떤 Role에도 바인딩하지 않는다(검사 16.2).
apiVersion: v1
kind: ServiceAccount
metadata:
  name: openfga
  namespace: identity
automountServiceAccountToken: false
```

#### D4-4 `platform/openfga/README.md` 요지(빌더가 쓴다 — authentik README 꼴)

| 절 | 내용 |
|---|---|
| §0 머지 전 조건 | P1 블록 R′ `pre` → W′1(kv `platform/openfga/preshared` v1) → R′ `pre` 다시(`present(43)`) · P2 `platform/db/openfga/owner` `url` 꼴 = R′ `owner=ok` · P3 계약 · 정책(이 PR의 `allow-kube-api` identity) · P4 두 이미지 cosign 확인(C-16 — 서버 · operator · 정확 identity) · P5 재질문 조건(Q1) |
| §1 객체 · wave | 렌더 9객체 표(부록 A — Role 규칙 아홉 · 이름 넷) · wave 0 = SA 둘 · Role · RB · Service · operator Deployment · ES 둘 / wave 1 = Deployment `openfga` · 런타임 객체(Job `openfga-migrate` · ConfigMap `openfga-migration-status` · Lease `openfga-operator-leader` — Argo 비추적 · ownerReference) · Role 패치(C-27 — `test` 실패 = 차트가 바뀌었다 → 판 올림 PR이 규칙을 다시 본다) |
| §2 마이그레이션 | operator 동작 · 게이팅(readiness) · 실패 갈래(§0-5 ③) · 증거(C-26 — ConfigMap · 조건 · 이벤트는 INFO) · 재실행 = `migration.trigger` 값 바꿈(값 PR) 또는 ConfigMap 삭제(운영자 — 재조정) · 멈춘 Job = `kubectl -n identity delete job openfga-migrate`(운영자 — 006 CONCURRENTLY 중단 시 무효 색인은 다음 실행이 건너뛴다 — op README:17) · 파드를 못 만드는 Job은 스스로 실패하지 않는다(V가 시간 한도로 FAIL — 원인 필드 덤프) |
| §3 차트 함정 · 판 올림 | D4-6 표 · 판 올림 PR이 할 일(기록값 셋 · 계약 줄 ② · ⑤ · ⑥(env가 바뀌면) · Role 패치 `test` 값 · 렌더 다시) · 캐시(`charts/openfga-<판>/`) |
| §4 받아들인 위험 | §5 R-1–R-12 요지(operator `jobs create` = identity Secret 동등 · Reloader · 전역 preshared · CORS `*` · Go 툴체인) + **T084 전 preshared 유출 대응**(r0 고침 — 〔VB-10〕): 새 43자 값을 W′1 꼴로 만들어 platform · env 사본 둘을 같은 창에서 교체(`-cas=<현재 판>`) → ES refresh(≤ 5분) · Reloader 롤아웃 동안 OpenFGA 호출이 끊긴다(감수) → R′ `post` 세 값 같음 확인 — 겹침 회전은 T084가 계약 E를 고친 뒤 |
| §5 되돌리기 | prune:false → 운영자 삭제 차례(kustomization 머리) · NP 되돌리기는 policies PR |
| §6 상태 확인 | `kubectl -n identity get deploy,job,cm -l app.kubernetes.io/part-of=openfga` · `get cm openfga-migration-status -o yaml`(ownerReference · `version` · `trigger`) · `get deploy openfga -o jsonpath='{.status.conditions}'`(`MigrationFailed`) · `get events --field-selector involvedObject.name=openfga`(참고 — ≈ 1시간 보존)(agent-view) |

#### D4-5 `platform/policies/policies-common.yaml` 변경(allow-kube-api 절 끝에 한 장)

```yaml
---
# (T082) identity — openfga-operator 파드만(계약 §정책 세트 allow-kube-api 행 · podSelector 한정 — cnpg-system → data 8000 행과 같은 꼴).
#   operator가 Deployment 조회 · 마이그레이션 Job 생성 · ConfigMap · Lease · Event를 쓴다(Role openfga-operator — platform/openfga 렌더).
#   Authentik · OpenFGA 서버 · 마이그레이션 Job 파드는 이 정책에 들지 않는다(라벨 불일치 — 검사 16.14가 두 렌더의 라벨을 맞추고,
#   이 정책의 spec을 정확히(Egress 규칙 하나 · /32 · TCP 6443) · identity에서 노드:6443에 닿는 정책은 이것 하나로 묶는다 — r0 고침 〔VB-1〕).
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-kube-api
  namespace: identity
  labels: { app.kubernetes.io/part-of: platform-policies }
spec:
  podSelector:
    matchLabels:
      app.kubernetes.io/name: openfga-operator
      app.kubernetes.io/instance: openfga
  policyTypes: [Egress]
  egress:
    - to: [{ ipBlock: { cidr: <노드 A private IP>/32 } }]   # 실물 = 같은 파일 머리 「상수 ①」 그대로(설계 글에는 값을 적지 않는다)
      ports: [{ protocol: TCP, port: 6443 }]
```

- 같은 파일 머리(:4 · :447–450): 「allow-kube-api 10 · … = 49장」 → 「allow-kube-api 11 · … = 50장」 · 「`identity`는 이 목록에 없다 … T080에서 관찰한다」 → 「`identity`는 openfga-operator 파드만(T082 — 계약 §정책 세트) · Authentik outpost의 in-cluster API 시도는 여전히 막힌다(T080 관찰 그대로)」.
- vsh `POLICY_SETS`의 `allow-kube-api` 행에 `identity`를 더한다(계약 사본 — 5.2). podSelector · spec 정확 · 노드:6443 배타 판정은 5.x가 아니라 16.14가 한다(r0 고침 — 〔VB-1〕). 5.2는 `platform/policies`가 있는 모든 트리에 identity 정책을 요구하게 되므로 PR-A positive 픽스처(`tests/fixtures/positive/platform/policies/policies-common.yaml` — `allow-kube-api` 10장 · identity 0)에 위 한 장을 더하고, 5.2가 새로 FAIL하는 `pol-*` 픽스처를 G1에서 실행으로 전수해 고친다(r0 고침 — 〔VA-3〕).
- 실측(r0 탐침 p1 — 스크래치 `t082/design/gitops-probe/`): PR-A `tests/validate.sh` 사본에 허용 목록 행 + `POLICY_SETS` identity만 더하고 `platform/openfga`(D4-1–D4-3) + `platform/policies`(PR-A 사본 + 위 한 장)로 돌리면 5.0–5.6 · 12.1–12.5 · 13 RBAC(Role 4 · 바인딩 7 · 주체 모두 이름을 다 적은 SA) · 3 · 3.5 · 4a · 4b(digest 없는 image 0) · 15 AK(대상 없음) 모두 PASS · FAIL은 kubeconform 스키마 받기 둘뿐(탐침 네트워크 차단 — 환경) · 147 s.

#### D4-6 차트 함정 · 렌더 실측(차트 0.4.3 tgz `8399df1a…1906b`)

- 렌더 = **9객체** · sha256 `343bd2b14d85054c7998a81b418fd2ae0e3efd05087c61eb62c0d29b50c92d04`(10,762 B — r0 고침 〔VB-3〕: D4-1 Role 패치 반영 · D4-1–D4-3 그 파일 · kustomize 5.8.1 `--enable-helm` · helm 4.3.0 · 차트는 대조한 tgz를 `charts/openfga-0.4.3/`에 미리 풀어 둠 · 닫힌 포트 프록시 — 네트워크 0 · 두 번 렌더해 같은 sha). r0 렌더(패치 전) `86d8131e…5309`(10,443 B)는 이번에 다시 렌더해 같음을 확인했다 — 차이는 Role `rules`뿐(부록 A). 객체 표는 부록 A.
- 설계 시점 평가기 r1(스크래치 `t082/design/r1fix/scripts/fga-eval-r1.mjs` — r0 평가기에 ② 규칙 아홉 · ③ 키 집합 · ⑤ 라벨 꼴 · ⑭ 정책 spec 정확 · 노드:6443 배타를 더한 것 · vsh 구현 아님)로 Role 패치 렌더 + identity 정책(origin/main 여덟 + D4-5) `EVAL PASS` · 변이가 기대대로 FAIL(부록 A 표). ⑬ · ⑮(저장소 전체)는 렌더 하나로 볼 수 없어 gitops 두 트리의 정적 훑기로 대신 확인했다(부록 A — vsh 실물 판정은 G1).

| 함정 | 실측 · 처리 |
|---|---|
| operator 하위 차트만 `.Release.Namespace`를 쓴다 | `helmCharts[].namespace` 빼면 SA · Deployment · RB 주체 = `default`(변이 v-nons) → C-7 · 16.10 |
| operator Role 쓰기 동사에 이름 제한 없음(templates/role.yaml) | patches 둘째 — `test`(upstream 여섯) + `replace`(아홉 · 이름 넷) · `test` 값이 다르면 렌더 실패(변이 `v-rtest` 실측) → 16.0 · 16.2(r0 고침 — 〔VB-3〕) |
| `openfga-operator.enabled: false`면 훅 Job + wait-for initContainer + `job-status-reader` RBAC가 돌아온다 | 변이 vA → 16.3 · 16.9 · 16.10 · 16.2(22 FAIL) |
| `migrate.extraVolumes` · `.extraVolumeMounts` · `.extraInitContainers` · `.sidecars` · `.timeout` · `.labels` · `.annotations`(helm 키 밖) · `migration.serviceAccount.*` · `datastore.migrations.resources`는 **Deployment 어노테이션**으로만 Job에 간다(chart deployment.yaml:10–41) | 변이 vB(`migrate.extraVolumes`) → 16.8(`openfga.dev/migration-volumes`) — 렌더 밖 Job 변경 차단 |
| `serviceAccount.create: true`(기본)면 차트 SA `openfga`(ns 없음)가 순수 SA와 이름이 겹친다 | 변이 vC → 16.10(같은 이름 둘 · ns 다름) |
| `datastore.applyMigrations: false`면 operator 어노테이션이 빠지고 마이그레이션 0(chart `_helpers.tpl`:117–121) | 16.8(`openfga.dev/migration-enabled` 필수) |
| `playground.enabled` 기본 true(preshared와 함께면 기동 거부 — srv run.go:849–852) | 변이 vB → 16.1(Service playground 포트) · 16.6 |
| `prometheus.io/*` 파드 어노테이션은 metrics off여도 렌더(chart deployment.yaml:67–69) | 16.8이 정확 집합으로 기록(T098 인계) |
| 컨테이너 포트 profiler · playground는 꺼도 선언 | 16.3이 정확 집합으로 기록 |
| CORS `*`(차트 values.yaml:277–278 · 서버 기본) | 16.6 기록 — 좁히지 않는다(클러스터 내부 호출뿐 · 〔N3〕) |
| 판 라벨: 서버 = `app.kubernetes.io/version: v1.23.0` · `helm.sh/chart: openfga-0.4.3` / operator = `0.1.0` · `openfga-operator-0.1.0` | 16.5가 라벨을 `openfga-<판>` · `openfga-operator-<판>` 꼴로 읽어 판 = `helmCharts[].version`과 기록값 행을 본다(r0 고침 — 〔VA-8〕) |
| 마이그레이션 트리거 = `sha256(json{engine, uri(자격 뺌), username, uriSecret, existingSecret, secretKeys, trigger})[:16]`(chart `_helpers.tpl`:96–100) — 이 값 `3cfea86ea75a00cb` | 16.8 꼴만 본다(값은 datastore 설정이 바뀌면 바뀐다) |

#### D4-7 Application 머리 주석(`clusters/oci-k3s/apps/platform-openfga.yaml` — spec 변경 0)

- 「현재 상태(T041 시점): … `resources: []` 뼈대다 … 실제 매니페스트(…)는 T082가 채운다」 → 「(T082) helm openfga 0.4.3 + operator 하위 차트 · ES 둘 · SA — 렌더 9객체(설계 t082 D4) · 마이그레이션은 operator가 런타임 Job으로(Argo 비추적)」. wave · syncPolicy · finalizer 문단 그대로. 이 파일은 classify `skip`(`-prod` 아님 — vyml:1403). 새 파일 전문(머리 주석 넷째 문단만 바뀜 — spec 바이트 같음 · 검사 7.1 · 7.4 · 14.0 영향 0):

```yaml
# clusters/oci-k3s/apps/platform-openfga.yaml — OpenFGA(권한 판정) Application (T041 PR-C · T082)
#
# 역할: root(app-of-apps)가 이 파일을 읽어 child Application `platform-openfga`를 만들고,
#   그 Application이 `platform/openfga`를 서버 사이드 적용한다.
#
# 현재 상태(T082): `platform/openfga`는 helm `openfga/openfga` 0.4.3(서버 v1.23.0) + 하위 차트 openfga-operator 0.1.0 · ExternalSecret 2 ·
#   ServiceAccount `openfga` — 렌더 9객체(모노레포 설계 specs/003-platform-foundation/design/t082-design.md D4). DB 마이그레이션은 operator가
#   Deployment `openfga`를 보고 런타임 Job `openfga-migrate`로 돌린다 — Job · ConfigMap `openfga-migration-status` · Lease는 Argo가 추적하지 않는
#   자식 객체다(ownerReference = Deployment · 렌더 0). 렌더 계약 = 계약 contracts/gitops-repo.md §validate.yml 4 「(T082)」 줄(검사 16 FGA).
#
# sync-wave·destination.namespace: 값의 정본은 계약 contracts/gitops-repo.md §sync-wave 단일 표이고,
#   코드 사본은 tests/validate.sh의 WAVE_TABLE 하나뿐이다. 아래 두 값은 그 표에서 기계적으로 읽어 넣었고
#   저장소의 어떤 README·주석·PR 본문에도 숫자를 다시 적지 않는다. 대조는 사람이 아니라 검사 7.1이 한다.
#
# finalizer 있음(`resources-finalizer.argocd.argoproj.io`): 이 Application을 지우면 컴포넌트 리소스도 함께 정리된다.
#   `Delete=confirm`이 있어 삭제에는 승인 어노테이션(`argocd.argoproj.io/deletion-approved`)이 한 겹 더 필요하다.
#   finalizer를 빼는 것은 `platform-argocd`·`platform-policies` 둘뿐이다 — 그 둘의 cascade는 Argo CD 자신과
#   Namespace 14개를 지울 수 있어 되돌릴 컨트롤러조차 남지 않는다.
#
# syncPolicy: 계약 §Application 규약의 플랫폼 표준 그대로. `CreateNamespace=true`는 PR-B2의 platform/policies가
#   Namespace 14개의 선언 정본이라 실질 no-op이다.
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: platform-openfga
  namespace: argocd
  annotations:
    argocd.argoproj.io/sync-wave: "50"
  finalizers:
    - resources-finalizer.argocd.argoproj.io
spec:
  project: platform
  source:
    repoURL: https://github.com/joshua92y/platform-gitops.git
    targetRevision: main
    path: platform/openfga
  destination:
    server: https://kubernetes.default.svc
    namespace: identity
  syncPolicy:
    automated:
      prune: false
      selfHeal: true
    syncOptions:
      - ServerSideApply=true
      - CreateNamespace=true
      - Prune=confirm
      - Delete=confirm
      - SkipDryRunOnMissingResource=true
```

- 주의: 위 머리 주석의 sync-wave 문단은 원문 그대로다(「숫자를 다시 적지 않는다」 — wave 값은 `annotations` 한 자리뿐).

#### D4-8 그 밖 gitops 문서 줄(PR-1)

| 파일:줄(origin/main) | 지금 | 새것(요지) |
|---|---|---|
| `platform/README.md`:28 | 「아직 뼈대 — authentik/(T080) · openfga/(T082) · monitoring/(T098)」 | openfga 행을 표로 옮김(「T082 — helm 0.4.3 + operator · 9객체」) |
| `clusters/oci-k3s/apps/README.md`:30 | 「뼈대 — T082」 | 「**T082로 채워졌다** — 9객체 · operator 런타임 Job」 |
| `platform/policies/README.md`:62 · :93 · :169 · :185 · :306 · :317 | 10 ns · 49장 · 「identity에 allow-kube-api 없음」 · 상수 ① 쓰는 곳 | 11 ns(identity operator 파드만) · 50장 · 위험표 행 갱신 · 상수 ① 쓰는 곳 그대로 |
| `platform/policies/tests/configmap-assert-config.yaml`:16 | 「Service 이름은 T082 helm 릴리스 이름 — T082에서 확인」 | 「확인(T082) — 릴리스 `openfga` → Service `openfga` · http 8080」 |
| `platform/policies/tests/README.md`:282 | 「OpenFGA Service DNS … T082」 | 「`openfga.identity.svc:8080` 확정(T082)」 |
| `tests/README.md` | 검사 15 다음 | 검사 16 FGA 절 · 사례 표 · 기록값 셋 · 판 올림 절차 |
| `.github/workflows/validate.yml`:136–139 · :475–478 | 30분 · 「T080 뒤 7 + 7」 | 40분(C-12 — 주석에 계산 · r0 고침 사례 ≈ 175) · 「T082 뒤 8 + 8 = 18분 40초」(C-13) |

#### D4-9 `platform/policies/tests/job-authz-assert.yaml`(렌더 밖 그대로 — 글자만)

- 새 id 넷을 더한다: `check-member-allowed` · `check-owner-allowed` · `cross-tenant-member-false` · `cross-tenant-owner-false`(identity.tests.ps1:131 순서 · 합성 주체 — `ASSERT_*` · 옛 id `check-allowed` · `cross-tenant-false`는 유지 · Job이 쓴 튜플은 끝에 지운다). 로그 줄 수 ≤ 50(`--tail=50` — VD-T082-a: 필수값 줄 0 · `RESULT:` 6 · `SUMMARY:` 1 · 오류 갈래 최대 줄을 빌더가 세어 README §로그 계약에 적는다).
- owner 튜플을 쓰고 member를 묻는 사례(`check-owner-allowed` = owner 튜플 → `member` 허용 · `owner` 허용) — 모델 `member: [user] or owner`의 실물 확인이다. 다른 테넌트 둘은 false.
- ES `assert-authz-env` · kustomization은 그대로(렌더 밖 — T085).

#### D4-10 PR-2 꼴(관문 `need`)

- `apps/identity-admin/overlays/{dev,prod}/kustomization.yaml`: JSON6902 `op: add` `/data/JT_PLACEHOLDER_EXEMPT` 값 `AUTHENTIK_API_TOKEN`(지금 `AUTHENTIK_API_TOKEN,OPENFGA_STORE_ID,OPENFGA_PRESHARED_KEY` — gitops overlays dev :36–38 · prod :61–63).
- vsh 14.4 값 사본(ConfigMap 표 사본) 같은 값 · 상한 상수 그대로 · 픽스처 갱신.
- `clusters/oci-k3s/projects/platform.yaml`:79–80 두 줄 삭제(인플레이트 컴포넌트는 sourceRepos 밖 — D7 규칙 · :78 주석 정리).
- 머지 뒤: ConfigMap 변경 → Reloader(identity-admin `auto`)가 롤아웃 · 게이트 2가 OpenFGA 둘을 실값으로 본다(V `exempt`).

### D5 gitops 검사 16 FGA(Q3 — 프로덕션 규모 · 시험 먼저)

#### D5-1 하위 검사(계약 A ⓪–⑮ 그대로 · FAIL 줄 꼴 `[FAIL] 16.n FGA-<이름> — platform/openfga (rendered) <kind>/<ns|->/<name>: <무엇이 다른가>` · r0 고침 — 16.15 더함 〔VB-2〕)

| 번호 · 이름 | 계약 | 판정(요지 — 정본은 계약 A) |
|---|---|---|
| 16.0 FGA-render | ⓪ | 렌더(Role 패치 `test` 실패도 렌더 실패 — C-27) · Deployment 둘 · yq · 저장소 루트 · 차트 tgz 기록값(`fga_chart_tgz` — index `urls` https만 · 상대 URL 풀기 · 크기 상한 · `--proto =https --proto-redir =https --max-time`) · 기록값 꼴 64 hex(r0 고침 — 〔VA-5〕) |
| 16.1 FGA-svc | ① | Service 정확 하나 · 포트 · selector · 노출 필드 0 |
| 16.2 FGA-rbac | ② | SA 둘 · Role 규칙 아홉 정확(resourceNames 넷 — C-27) · RB · 클러스터 RBAC 0 · Deployment SA · automount · SA `openfga` 바인딩 0(저장소 전체) |
| 16.3 FGA-psa | ③ | 파드 · 컨테이너 SC(4 + ro) · host* · 컨테이너 하나씩 · init 0 · command 0 · args 정확 · lifecycle 0 · 포트 정확 · 프로브 처리기 · Deployment spec · 파드 spec · 컨테이너 키 집합 정확(r0 고침 — 〔VB-12〕) |
| 16.4 FGA-secret | ④ | Secret · ConfigMap 0 · envFrom 0 · secretKeyRef 짝 둘 · ES 표 정확 · ES 키 규칙 · store · wave |
| 16.5 FGA-image | ⑤ | 두 이미지 = 기록값(판은 라벨에서) · IfNotPresent · 차트 라벨 `openfga-<판>` · 판 = `helmCharts[].version` · 그 판의 기록값 행 있음 · operator 라벨 `openfga-operator-<판>` 꼴(r0 고침 — 〔VA-8〕) |
| 16.6 FGA-env | ⑥ | 서버 env 스물하나 정확(리터럴 값까지) · operator env 하나 |
| 16.7 FGA-nodesel | ⑦ | nodeSelector 정확 · affinity · tolerations · spread 0 |
| 16.8 FGA-annot | ⑧ | Deployment 어노테이션 정확 · `openfga.dev/*` 밖 0 · 파드 어노테이션 정확 · operator 0 |
| 16.9 FGA-hook | ⑨ | 훅 키 0 · Job · CronJob · Pod 0 |
| 16.10 FGA-objects | ⑩ | 객체 정확 아홉 · ns 규칙 · 중복 0 |
| 16.11 FGA-resources | ⑪ | replicas · requests · limits 정확 · CPU limit 0 |
| 16.12 FGA-volumes | ⑫ | 볼륨 · 마운트 정확 |
| 16.13 FGA-kv | ⑬ | (저장소 전체) kv 경로 소비자 제한(`dev/openfga` · `prod/openfga` 소비자 = `apps/*/base` · `apps/*/overlays/*` · `platform/policies/tests` — r0 고침 〔VA-1〕) · 마디 · dataFrom |
| 16.14 FGA-np | ⑭ | identity `allow-kube-api` 정확 하나 · spec 정확(podSelector · `policyTypes` [Egress] · ingress 0 · 규칙 하나 · ipBlock /32 = vsh `NODE_A_PRIVATE_CIDR` · except 0 · TCP 6443 · endPort 0) · identity의 다른 정책이 노드:6443에 닿지 않음 · operator Deployment가 있으면 podSelector = operator 파드 라벨 · 서버 파드 밖(없으면 라벨 대조만 대상 없음)(r0 고침 — 〔VA-3〕 · 〔VB-1〕) |
| 16.15 FGA-xref | ⑮ | (저장소 전체) operator SA 바인딩 · `openfga-operator` 이름의 Role · RB · SA · ES 실효 target `openfga-datastore` · `openfga-preshared` · 그 이름 Secret · operator 선택 라벨 Deployment · `openfga.dev/` 어노테이션 · NP 선택자 라벨 파드 템플릿 = 이 렌더에만(r0 고침 — 〔VB-2〕) |

- 그룹 PASS 줄 `[PASS] 16 FGA — platform/openfga (rendered): …` · 대상 없음 갈래 둘(`none-dir` · `none-deploy` — AK 꼴) · 16.13 · 16.14 · 16.15는 대상 없음에서도 돈다(16.14는 `platform/policies` 렌더가 있을 때 정책 spec · 배타를 보고, 라벨 대조만 operator Deployment가 있을 때 — r0 고침 〔VA-3〕).
- fail-closed 규칙(AK 교훈): ① 판에 묶인 음성 문구(「… 없음」을 판 글자로 판정)는 쓰지 않는다 — 기록값 행이 없으면 FAIL(fail-open 금지) ② 줄 고르기는 이름 · 키 정확 일치(접두 · 부분 문자열 금지 — `openfga` vs `openfga-operator`) ③ 이스케이프 · 비ASCII 키는 판독하지 않고 어긋남으로 드러낸다(`ak_kplain` 꼴) ④ 시간대 · 날짜 의존 0 ⑤ glob 글자(`*` · `?` · `[`)가 든 상수(`FGA_ENV`의 `…ORIGINS=*` · `FGA_KV_ENV_DIRS`의 `apps/*/base` 등)는 `read -r -a arr <<< "$CONST"`로 펼치거나 함수 안 `local -; set -f` 뒤에만 펼친다 — 따옴표 없는 `for x in $CONST` 금지(vsh에 `set -f` · `noglob` 0 — cwd에 같은 이름 경로가 있으면 조용히 바뀐다) · 디렉터리 glob 대조는 경로 확장이 아니라 마디 비교로 한다 — `/`로 나눈 마디 수가 같고 마디마다 bash 패턴 비교(`[[ $seg == $pseg ]]` — `[[ == ]]`의 `*`는 `/`도 넘으므로 통째 비교 금지 · `apps/*/base`는 `apps/a/b/base`와 다르다) · 사례 `kv-glob-cwd` · `kv-glob-deep`(r0 고침 — 〔VA-12〕). **패턴 비교는 디렉터리 마디에만** — env 값 · 이미지 · 라벨 같은 값 비교는 글자 비교(`[[ $a == "$b" ]]` — 오른쪽 따옴표)로 한다(`FGA_ENV`의 값 `*`를 패턴으로 비교하면 무엇이든 맞는다) · 사례 `env-cors-literal`(16.6 — `OPENFGA_HTTP_CORS_ALLOWED_ORIGINS=https://x.example` → FAIL)(r0 고침 2 — 〔N-8〕).

#### D5-2 코드 상수(계약 A의 사본 — vsh 「검사 16 FGA」 블록 · 계약을 먼저 고친다)

```text
FGA_DIR='platform/openfga'
FGA_RELEASE_NS='identity'
FGA_DEPLOYS='openfga openfga-operator'
FGA_CONTAINERS='openfga=openfga openfga-operator=operator'
FGA_ARGS='openfga=run openfga-operator=--leader-elect,--watch-namespace=identity,--metrics-bind-address=0,--backoff-limit=3,--active-deadline-seconds=0,--ttl-seconds-after-finished=300'
FGA_CPORTS='openfga|grpc|8081 openfga|http|8080 openfga|profiler|3001 openfga|playground|3000 openfga-operator|healthz|8081'
FGA_PROBES='openfga|readinessProbe|grpc|8081 openfga|livenessProbe|grpc|8081 openfga-operator|livenessProbe|httpGet|/healthz|healthz openfga-operator|readinessProbe|httpGet|/readyz|healthz'
FGA_SERVICE='openfga'
FGA_SVC_PORTS='grpc:8081:grpc http:8080:http'
FGA_SVC_SELECTOR='app.kubernetes.io/name=openfga app.kubernetes.io/instance=openfga'
FGA_SA='openfga=false openfga-operator=-'                      # <이름>=<automountServiceAccountToken: false | - = 키 없음>
FGA_ROLE='openfga-operator'
FGA_ROLE_RULES='apps|deployments|get,list,watch|- apps|deployments/status|patch|openfga batch|jobs|create,get,list,watch|- batch|jobs|delete,patch|openfga-migrate |configmaps|create,get,list,watch|- |configmaps|update|openfga-migration-status coordination.k8s.io|leases|create|- coordination.k8s.io|leases|get,update|openfga-operator-leader |events|create,patch|-'   # <group>|<resource>|<verbs 정렬>|<resourceNames 정렬 · - = 키 없음> — r0 고침 〔VB-3〕(C-27)
FGA_RB_SUBJECT='ServiceAccount|openfga-operator|identity'
FGA_ENV='OPENFGA_DATASTORE_ENGINE=postgres OPENFGA_DATASTORE_URI=@ OPENFGA_DATASTORE_MAX_OPEN_CONNS=10 OPENFGA_DATASTORE_MAX_IDLE_CONNS=5 OPENFGA_DATASTORE_METRICS_ENABLED=false OPENFGA_GRPC_ADDR=0.0.0.0:8081 OPENFGA_HTTP_ENABLED=true OPENFGA_HTTP_ADDR=0.0.0.0:8080 OPENFGA_HTTP_CORS_ALLOWED_ORIGINS=* OPENFGA_HTTP_CORS_ALLOWED_HEADERS=* OPENFGA_AUTHN_METHOD=preshared OPENFGA_AUTHN_PRESHARED_KEYS=@ OPENFGA_PLAYGROUND_ENABLED=false OPENFGA_PLAYGROUND_PORT=3000 OPENFGA_LOG_FORMAT=json OPENFGA_LOG_LEVEL=info OPENFGA_LOG_TIMESTAMP_FORMAT=Unix OPENFGA_CHECK_QUERY_CACHE_ENABLED=true OPENFGA_REQUEST_DURATION_DATASTORE_QUERY_COUNT_BUCKETS=50,200 OPENFGA_METRICS_ENABLED=false OPENFGA_METRICS_ADDR=0.0.0.0:2112'   # @ = valueFrom(아래 짝)
FGA_ENV_REFS='OPENFGA_DATASTORE_URI=openfga-datastore/uri OPENFGA_AUTHN_PRESHARED_KEYS=openfga-preshared/keys'
FGA_OP_ENV='POD_NAMESPACE=fieldRef:metadata.namespace'
FGA_ES_DATA='openfga-datastore|openfga-datastore|uri|platform/db/openfga/owner|url openfga-preshared|openfga-preshared|keys|platform/openfga/preshared|key'
FGA_NODE_SELECTOR='role=platform'
FGA_DEPLOY_ANNOT='argocd.argoproj.io/sync-wave=1 reloader.stakater.com/auto=true openfga.dev/migration-enabled=true openfga.dev/container-name=openfga openfga.dev/migration-trigger=~^[0-9a-f]{16}$'
FGA_POD_ANNOT='prometheus.io/scrape prometheus.io/path prometheus.io/port'
FGA_OBJECTS='/ServiceAccount/identity/openfga /ServiceAccount/identity/openfga-operator rbac.authorization.k8s.io/Role/identity/openfga-operator rbac.authorization.k8s.io/RoleBinding/identity/openfga-operator /Service/-|identity/openfga apps/Deployment/-|identity/openfga apps/Deployment/identity/openfga-operator external-secrets.io/ExternalSecret/identity/openfga-datastore external-secrets.io/ExternalSecret/identity/openfga-preshared'
FGA_REPLICAS=1
FGA_RESOURCES='openfga|requests|cpu=50m,memory=128Mi openfga|limits|memory=256Mi openfga-operator|requests|cpu=10m,memory=64Mi openfga-operator|limits|memory=128Mi'
FGA_MOUNTS='openfga|vol|pg-ca|secret|pg-main-ca openfga|mnt|pg-ca|/etc/pg|ro'
FGA_IMAGE_REPO='openfga/openfga'
FGA_OP_IMAGE_REPO='ghcr.io/openfga/openfga-operator'
export FGA_CHART_NAME='openfga'
FGA_KV_PATH='platform/openfga'
FGA_KV_OWNER='platform/db/openfga/owner'
FGA_KV_OWNER_DIRS='platform/cnpg-databases platform/openfga'
FGA_KV_ENV_PREFIXES='dev/openfga prod/openfga'
FGA_KV_ENV_DIRS='apps/*/base apps/*/overlays/* platform/policies/tests'   # r0 고침 〔VA-1〕 — apps/identity-admin/base ES가 dev/openfga/* 를 읽는다 · 펼침은 read -r -a(〔VA-12〕)
FGA_NP_NAME='allow-kube-api'
FGA_NP_SELECTOR='app.kubernetes.io/name=openfga-operator app.kubernetes.io/instance=openfga'
FGA_NP_SPEC_KEYS='egress podSelector policyTypes'                 # r0 고침 〔VB-1〕 — ingress 키 0
FGA_NP_POLICYTYPES='Egress'
FGA_NP_RULE_KEYS='ports to'
FGA_NP_PORTS='TCP/6443'                                           # endPort 0 · cidr = 기존 상수 NODE_A_PRIVATE_CIDR(새 값 0)
FGA_SPEC_KEYS='replicas selector template'                        # r0 고침 〔VB-12〕 — Deployment spec
FGA_POD_KEYS='openfga=automountServiceAccountToken,containers,nodeSelector,securityContext,serviceAccountName,volumes openfga-operator=containers,nodeSelector,securityContext,serviceAccountName'
FGA_CONTAINER_KEYS='openfga=args,env,image,imagePullPolicy,livenessProbe,name,ports,readinessProbe,resources,securityContext,volumeMounts operator=args,env,image,imagePullPolicy,livenessProbe,name,ports,readinessProbe,resources,securityContext'
FGA_XR_OP_SA='identity/openfga-operator'                          # r0 고침 〔VB-2〕 — ⑮
FGA_XR_ES_TARGETS='openfga-datastore openfga-preshared'
FGA_XR_SELECT_LABELS='app.kubernetes.io/part-of=openfga app.kubernetes.io/component=authorization-controller'
FGA_XR_ANNOT_PREFIX='openfga.dev/'
FGA_CURL_MAX_TIME=60
FGA_INDEX_MAX_BYTES=1048576
FGA_TGZ_MAX_BYTES=1048576
```

#### D5-3 기록값(계약 밖 — 「차트 올림은 계약 변경이 아니다」 · 판 올림 PR이 행을 더하고 옛 행은 픽스처 전용으로 남긴다)

```text
FGA_CHART_PINS='0.4.3=8399df1a6d1b2df3f41bfc9d6938b50a39a3798fec892a8bb93278f05dd1906b'
FGA_IMAGE_PINS='v1.23.0=sha256:2a1b4ef95f2f27e6d420f11cf14390b4f537e699de8d18b6a07d8b355e11cf02'
FGA_OP_IMAGE_PINS='0.1.0=sha256:bb0c5c12c9c70e1c030d7830a492f5dc13d44f6042340b397c7ea589c5b4fd78'
```

- 자기검사 단언(r0 고침 — 〔VA-5〕): 세 기록값 표의 값은 정확히 64자리 소문자 hex(`sha256:` 접두는 이미지 표만)여야 한다 — 꼴이 틀리면 기록값 대조 전에 16.0 · 16.5 FAIL(받기 · 대조 0). 함수 하네스 사례 `fga-pin-form`(63자 · 대문자 · 접두 누락).

#### D5-4 자기검사 사례(시험 먼저 · 부정 픽스처 · 변이 근거) — 사례 ≈ 175

- 꼴: `fga_case <사례> <트리> <도구 k|kh> [단언…]` · 매크로 `FGA_OK='+[PASS] 16 FGA — $FGA_L:'` · `FGA_NO='-[PASS] 16 FGA'` · `FGA_NOF='-[FAIL] 16.'` · `FGA_NONE`(대상 없음). 부정 사례마다 **바뀐 마디는 하나**(양성 픽스처의 한 필드 변이 — 「변이 근거」 칸)다. 픽스처 `chart-render.yaml`은 D4-6 렌더(Role 패치 반영)에서 helm 부분(SA operator · Role · RB · Service · Deployment 둘)을 그대로 떼어 쓴다(패치 반영 · 순수 매니페스트 — 사례마다 kustomize만).
- **격리 규칙 = 기대 집합**(r0 고침 — 〔VA-6〕: r0의 「그 사례에서만 그 하위 검사가 FAIL」은 ⑩ 객체 정확 집합 · ③ 컨테이너 이름처럼 한 변이를 여러 조항이 함께 보는 자리에서 성립하지 않았다). 사례마다 **기대 FAIL 집합** = 그 행의 하위 검사 + 표에 `(+16.n …)`로 적은 것. 단언 = 기대 집합의 하위 검사마다 FAIL 줄 앞부분이 있다 ∧ **기대 집합 밖 하위 검사의 FAIL 줄 0**(`-[FAIL] 16.<n>`을 기대 집합 밖 번호마다). 빌더가 실행해서 표에 없는 하위 검사가 함께 FAIL하면: 그 FAIL이 같은 변이를 보는 계약 조항의 직접 결과일 때만 기대 집합에 더하고 보고서 「기대 집합 넓힘」 표(사례 · 더한 번호 · 계약 조항 번호 · FAIL 줄)에 적는다 — 그 밖(다른 조항의 우연한 FAIL · 픽스처 결함)은 변이를 그 변이 근거 안에서 좁히거나 컨트롤러에게 묻는다. 변이 근거 자체는 바꾸지 않는다.

| 하위 | 사례(id — 변이 근거) | 수 |
|---|---|---|
| 양성 | `fga-ok`(k — D4-6 렌더 그대로) · `fga-ok-helm`(kh — D4-1 실제 차트 · 16.0 tgz 대조 포함) · `fga-no-deploy`(Deployment 둘 삭제 — 대상 없음) · `fga-no-dir`(디렉터리 없음 — 부분 트리) | 4 |
| 16.0 | `deploy-dup`(서버 Deployment 둘 — ns 다름) · `operator-missing` · `server-missing` · `chart-pin`(kh — 기록값 행 다른 값) · `chart-pin-nover`(기록값 행 없음 — 받기 전 FAIL · fail-open 금지) · `helm-schema-typo`(kh — 최상위 키 오타 → schema 거부 → 렌더 실패 → 16.0) · `yq-bad`(판독 불가 kind) · `role-test-upstream`(kh — patches 둘째의 `test` 값 하나 다름 → 렌더 실패 → 16.0 · r0 고침 〔VB-3〕) · 함수 하네스 `fga-tgz-*` 여덟(https 아님 · 상대 URL 풀기 · 리다이렉트 http · 크기 넘침 · index에 판 없음 · urls 둘 · 해시 어긋남 · 받기 실패) · `fga-pin-form`(기록값 63자 · 대문자 · 접두 누락 — r0 고침 〔VA-5〕) | 17 |
| 16.1 | `svc-lb`(type LoadBalancer) · `svc-externalips` · `svc-lbfields`(loadBalancerIP · SourceRanges · externalTrafficPolicy) · `svc-nodeport` · `svc-port-playground`(셋째 포트) · `svc-port-num`(http 8082) · `svc-target`(targetPort 숫자) · `svc-selector-extra` · `svc-extra`(둘째 Service — +16.10) · `svc-missing`(+16.10) | 10 |
| 16.2 | `sa-automount-true`(SA openfga) · `sa-automount-missing` · `opsa-automount-false`(operator 토큰 막힘 — 동작 불가를 잡는다) · `role-extra-rule`(secrets get) · `role-verb-star`(jobs `*`) · `role-rn-missing`(configmaps update의 이름 뺌 — 이름 없는 쓰기로 돌아감 · r0의 `role-resourcenames`를 바꿈) · `role-rn-extra`(jobs delete/patch 이름에 하나 더) · `role-rule-merged`(jobs 두 규칙을 이름 없는 하나로) · `role-rule-missing`(leases create 뺌) · `rb-subject-ns-empty` · `rb-subject-user`(User 주체 더함) · `rb-roleref-clusterrole` · `clusterrole-present`(+16.10) · `crb-present`(ClusterRoleBinding — 다른 SA 주체 · +16.10 · r0 고침 〔VA-15〕) · `dep-sa-default` · `dep-automount-missing`(패치 빠짐 · +16.3 — r0 고침 2 〔N-3〕) · `opdep-automount-false`(+16.3 · 〔N-3〕) · `sa-openfga-bound`(다른 디렉터리 RoleBinding이 SA openfga를 주체로) | 18 |
| 16.3 | `pod-runasnonroot-missing` · `pod-seccomp-missing` · `c-ape-true` · `c-drop-missing` · `c-ro-false` · `c-privileged` · `c-cap-add` · `host-network` · `hostport` · `container-extra`(sidecar) · `container-rename`(`openfga` → `server` — +16.4 · 16.5 · 16.6 · 16.11 · 16.12: 이름으로 컨테이너를 찾는 조항이 「컨테이너 없음」 FAIL · r0 고침 〔VA-15〕) · `initc-present`(wait-for) · `command-present` · `args-extra`(`run --playground-enabled`) · `opargs-watchns-missing` · `opargs-metrics-on`(`:8080`) · `lifecycle-present` · `cports-extra`(metrics 2112) · `probe-startup-present` · `probe-readiness-http` · `opprobe-path`(`/metrics`) · `pod-hostaliases` · `pod-dnsconfig`(dnsPolicy None + dnsConfig) · `pod-priorityclass` · `pod-pullsecrets`(imagePullSecrets) · `c-tty`(stdin · tty) · `dep-spec-paused`(Deployment spec `paused`)(뒤 여섯 — r0 고침 〔VB-12〕 · 검증 B 탐침 vpod) | 27 |
| 16.4 | `secret-present`(차트 datastore Secret — `datastore.uri` 변이 렌더 · +16.10) · `configmap-present`(+16.10) · `envfrom-present`(+16.3 — 컨테이너 키 `envFrom` · r0 고침 2 〔N-3〕) · `ref-uri-wrongkey`(`url`) · `ref-optional` · `ref-extra`(셋째 secretKeyRef) · `uri-literal`(value · +16.6 — `OPENFGA_DATASTORE_URI=@` · 〔N-3〕) · `es-property-missing` · `es-datafrom` · `es-template` · `es-target-extra-key` · `es-creationpolicy-merge` · `es-store-other`(vault-data) · `es-wave-missing` · `es-data-two-items` | 15 |
| 16.5 | `image-tag-only` · `image-digest-wrong` · `image-repo-other` · `opimage-digest-wrong` · `opimage-latest` · `pullpolicy-always` · `chart-label-mismatch`(라벨 `openfga-0.4.2` — 판 ≠ `helmCharts[].version` · 기록값 행 없음) · `chart-label-form`(라벨 `0.4.3` — `openfga-` 접두 없음 · r0 고침 〔VA-8〕) | 8 |
| 16.6 | `env-extra`(`OPENFGA_PROFILER_ENABLED`) · `env-missing`(`OPENFGA_LOG_FORMAT`) · `env-value`(CHECK_QUERY_CACHE false) · `env-dup` · `env-playground-true` · `openv-extra` · `env-cors-literal`(r0 고침 2 〔N-8〕) | 7 |
| 16.7 | `nodesel-missing`(+16.3) · `nodesel-extra` · `affinity-present`(+16.3) · `tolerations-present`(+16.3) · `opnodesel-missing`(+16.3)(파드 spec 키 집합 — r0 고침 2 〔N-3〕) | 5 |
| 16.8 | `annot-reloader-missing` · `annot-wave-missing` · `annot-migration-volumes`(vB 렌더) · `annot-migration-sa` · `annot-trigger-form` · `annot-migration-enabled-missing`(applyMigrations false 렌더) · `podannot-extra` · `opannot-present` · `annot-container-name`(`openfga.dev/container-name` 값 `server` — r0 고침 〔VA-15〕) | 9 |
| 16.9 | `hook-helm`(어느 객체든 `helm.sh/hook`) · `hook-argocd` · `job-present`(vA 렌더의 Job · +16.10) · `pod-present`(+16.10) | 4 |
| 16.10 | `obj-extra`(Ingress) · `obj-ns-default`(kh — v-nons 실제 렌더 · +16.2: RB 주체 ns `default`) · `obj-ns-other` · `obj-dup-sa`(kh — vC 실제 렌더 · +16.2: 차트 SA는 automount 키 없음) · `obj-missing-es`(+16.4) | 5 |
| 16.11 | `replicas-2` · `req-cpu` · `lim-cpu-present` · `oplim-mem` | 4 |
| 16.12 | `vol-extra`(emptyDir) · `vol-optional` · `mount-subpath` · `mount-rw` · `opvol-present`(+16.3 — operator 파드 `volumes` · 컨테이너 `volumeMounts` · r0 고침 2 〔N-3〕) | 5 |
| 16.13 | `kv-badseg` · `kv-preshared-elsewhere` · `kv-owner-elsewhere` · `kv-env-elsewhere`(`platform/x`가 `dev/openfga/store_id`) · `kv-find-root`(dataFrom find 경로 없음) · `kv-extract` · `kv-ok-cnpg`(양성 — cnpg-databases 소비자) · `kv-ok-apps`(양성 — overlay 소비자) · `kv-ok-base`(양성 — `apps/identity-admin/base`가 `dev/openfga/*` · r0 고침 〔VA-1〕) · `kv-glob-cwd`(vts가 만든 빈 임시 디렉터리를 cwd로 하고 그 안에 `apps/x/overlays/y` 같은 이름 디렉터리를 둔다 — 판정 불변 · 저장소 작업 트리를 cwd로 쓰지 않는다 — r0 고침 2 〔N-10〕) · `kv-glob-deep`(`apps/a/b/base`가 `dev/openfga` — 마디 수 다름 → FAIL)(뒤 둘 — r0 고침 〔VA-12〕) | 11 |
| 16.14 | `np-missing` · `np-selector-extra-label` · `np-selector-expressions` · `np-selector-other-value` · `np-dup` · `op-label-drift`(operator 파드 라벨 바뀜 → 정책과 어긋남) · `np-egress-port-extra`(6443 + 10250) · `np-egress-cidr-other`(/32 → 다른 주소) · `np-ingress-added`(policyTypes Ingress · `ingress: [{}]`) · `np-second-kubeapi`(이름 다른 둘째 정책 · `podSelector: {}` → 노드 /32:6443) · `np-policytypes`(policyTypes 빠짐) · `np-except-present`(ipBlock except 하나) · `np-endport`(endPort 6450) · `np-partial-ok`(양성 — `platform/policies`만 있는 트리 · 정책 spec PASS · 라벨 대조 대상 없음) · `np-partial-bad`(같은 부분 트리 · 정책 포트 넓힘 → FAIL)(뒤 아홉 — r0 고침 〔VA-3〕 · 〔VB-1〕 · 검증 B 탐침 rb1 · np-wide · np-ingress-all) | 15 |
| 16.15 | `xr-rb-opsa`(다른 디렉터리 RoleBinding → SA `identity/openfga-operator`에 secrets Role) · `xr-crb-opsa`(ClusterRoleBinding 같은 주체) · `xr-role-elsewhere`(다른 디렉터리에 Role `openfga-operator`) · `xr-es-target-preshared`(다른 ES `target.name: openfga-preshared` · Merge) · `xr-es-name-default`(target.name 없음 · metadata.name `openfga-preshared`) · `xr-secret-preshared`(kind Secret `openfga-preshared`) · `xr-deploy-optin`(다른 Deployment에 선택 라벨 둘 + `openfga.dev/migration-enabled` · `migration-service-account`) · `xr-annot-elsewhere`(다른 객체에 `openfga.dev/` 어노테이션) · `xr-podlabels-npsel`(다른 Deployment 파드 라벨 = NP 선택자 둘) · `xr-cronjob-npsel`(CronJob `jobTemplate` 파드 라벨 = NP 선택자) · `xr-none-ok`(양성 — openfga 디렉터리 없는 트리 · 대상 없음에서 PASS)(전부 r0 고침 〔VB-2〕 · 검증 B 탐침 rb1 `zz-probe.yaml`) | 11 |
| 합 | | ≈ 175 |

- 시간(추론): 사례 ≈ 175 × 1.63 s ≈ 4분 44초 + kh ≈ 6 × 10 s + 저장소 렌더 · 16.0 받기 ≈ 20 s → validate job ≈ 28분 30초(PR #66 22분 24초 기준) → C-12(40분). 첫 CI 실측을 bn에 적고, 40분의 80 %(32분)를 넘으면 같은 PR에서 다시 계산한다(BJ-8 꼴). (r0 고침 — 사례 수 · 한도)
- 빌더 해석 금지 칸: 사례 이름 · 단언 글자는 빌더가 정하되 **위 변이 근거를 바꾸지 않는다**(기대 집합 넓힘은 위 격리 규칙 안에서만 · 보고서 표). 사례를 줄이려면 설계 정정(컨트롤러)이다.
- (r0 고침 — 〔VA-3〕) G1은 위 사례와 함께 **기존 픽스처 보정**을 한다: PR-A positive 픽스처에 identity `allow-kube-api` 한 장(D4-5 꼴 · 상수 ①) · `POLICY_SETS` identity로 5.2(또는 16.14 · 16.15)가 새로 FAIL하는 기존 사례 전수 — 빌더가 `bash tests/validate.tests.sh` 전체를 G1 시작 때 한 번(빨강 목록) · 끝에 한 번 돌려 고친 픽스처 목록 · 바뀐 단언을 보고서에 적는다(사례 의도를 바꾸는 단언 수정은 컨트롤러에게 묻는다).

### D6 Secret 흐름

| 값 | 원천 | 사본 · 읽는 주체 | 쓰는 주체 · 시점 |
|---|---|---|---|
| preshared(43자) | `kv/platform/openfga/preshared` `key` | ES `openfga-preshared` → Secret `keys` → 서버 env(+ 마이그레이션 Job env 복사 — 마이그레이션은 쓰지 않는다) · `kv/{dev,prod}/openfga/preshared` → identity-admin `-env` · authz-assert(T085) | W′1(L1) / W′2(L5 — 복사) |
| DB URI(자격 포함) | `kv/platform/db/openfga/owner` `url`(T054) | ES `openfga-datastore` → Secret `uri` → 서버 env · 마이그레이션 Job env | 변경 0(R′가 꼴만 본다) |
| store id × 2(ULID — 비밀 아님) | OpenFGA(S의 `apply`) | `kv/{dev,prod}/openfga/store_id` → identity-admin · authz-assert | W′2(L5) |
| 모델 | `packages/authz/model.fga` | OpenFGA store 둘의 최신 모델 | S(L4) |

- Secret 읽는 주체(받아들인 위험 — §5 R-1 · R-3): ESO(클러스터) · Reloader(identity 전체 — gitops `platform/reloader` scoped) · Argo 컨트롤러 · operator가 만든 Job 파드(env 복사 — 같은 SA · 같은 이미지) · 관리자.

### D7 스크립트 `infra/bootstrap/openfga-stores.sh` 명세(Q4 — OpenFGA 쪽만)

- **실행 자리**: 운영자 워크스테이션 Git Bash(블록 S0 · S1 · W′2가 부른다). 노드에서 돌리지 않는다(OpenFGA는 port-forward로만 닿는다 — 머리 주석에 이유 · `.claude/rules/infra.md`:31–33의 예외 표기).
- **하위 명령**: `status`(읽기만 — 판정 · `STORE` 줄 · 모델 같음/다름 · 끝에 계획 줄 `PLAN <create:n> <write:n>`) · `apply`(판정 → 계획 → 쓰기 → 되읽기). 그 밖 · 인자 남음 = exit 2.
- **입력(env만 · argv에 비밀 0)**: `FGA_API_URL`(정확히 `^http://127\.0\.0\.1:[0-9]{1,5}$` — 루프백 port-forward만) · `FGA_API_TOKEN`(`^[A-Za-z0-9_-]{43}$` · `PLACEHOLDER-` 거부 · 값 출력 0) · **`JT_FGA_BIN` · `JT_JQ_BIN` 필수 · 절대 경로**(`^/` 또는 `^[A-Za-z]:/` · 있음 · 실행 가능 — PATH 첫 해석 금지 · 무결성 대조는 블록이 토큰을 넘기기 전에 한다(D8))(r0 고침 — 〔VA-13〕). 다음이 있으면 FAIL(설정 주입 차단): **이름이 `FGA_`로 시작하는 env 가운데 `FGA_API_URL` · `FGA_API_TOKEN` 밖 전부**(대소문자 무시 — `FGA_STORE_ID` · `FGA_MODEL_ID` · `FGA_API_TOKEN_ISSUER` · `FGA_API_AUDIENCE` · `FGA_API_SCOPES` · `FGA_CLIENT_ID` · `FGA_CLIENT_SECRET` · `FGA_CUSTOM_HEADERS` 등 — 열거 대신 거부 목록 밖 전부 · r0 고침 2 〔N-4〕) · fga 설정 파일(README-v0.9.0.md:177–196 「Config File Locations」의 자리 — 빌더가 원문 목록 그대로 상수로).
- **env 위생(r0 고침 — 〔VB-5〕 · 탐지 겹 — 막는 겹은 블록의 env 비우기)**: 시작하자마자 ① `VAULT_*`(이름 접두 — 대소문자 무시) · `KUBECONFIG` · `BASH_ENV` · `ENV` · `BASH_FUNC_*`(내보낸 bash 함수 — 빌드 리뷰 R1-M2-2 · 탐지만 된다: bash가 시작 때 이미 들여왔으므로 막는 겹은 D8 블록의 env 비우기다 · 사례 s36)가 있거나 ② `SHELLOPTS`에 `xtrace` · `$-`에 `x`가 있으면 FAIL(「스크립트에 Vault 자격 0」을 기계로 지킨다 — `BASH_ENV`는 이미 실행된 뒤라 탐지만 된다) ③ `FGA_API_TOKEN`을 비공개 변수로 옮기고 `unset FGA_API_TOKEN`(export 0) — 토큰은 fga 호출에만 접두 대입 `FGA_API_TOKEN="$tok" "$fga" …`로 준다(jq · tr · 그 밖 자식은 받지 않는다) ④ 끝에서 비공개 변수를 지운다.
- **가드(fail-closed · 첫 FAIL에서 멈춤 · 쓰기 전 전부 판정)**: `bash` ≥ 4 · `"$JT_JQ_BIN" --version` 꼴 · `fga version`에서 판 = 정확히 `v0.9.0`(b1 — B1-6: 실물 꼴은 ``fga version v`0.9.0` (commit: `…`, date: `…`)`` — 판 글자가 백틱 안에 있다 · 판 토큰 ``v`0.9.0` ``만 정확 대조 · 사례 s34) · **바깥 시간 한도**(b1 — B1-4: 서버가 꺼져 있으면 fga v0.9.0은 백오프 재시도로 ≈ 17분(1001 s · 1019 s) 뒤에야 exit 1): fga 호출마다 `/usr/bin/timeout -k 5 <n>`(Git Bash coreutils — 실측: 서버 꺼짐에서 rc 124 · 남은 fga.exe 0) · `<n>` = `JT_FGA_CALL_TIMEOUT_S`(선택 · `^[1-9][0-9]{0,2}$` · ≤ 300 · 기본 60) · rc 124 · 137 = FAIL `fga-timeout`(사례 s33) · `timeout` 실행 파일이 없으면 FAIL · 모델 파일 = 스크립트 기준 `../../packages/authz/model.fga`(정규화 경로 · 저장소 안) · Windows fga 출력의 `\r` 제거.
- **판정(store마다 — 이름 상수 `jt-dev` · `jt-prod`)**: `fga store list --name <이름> --max-pages 20` → jq로 `.stores` 목록 · **모든 원소의 `.name`이 정확히 `<이름>`인지**(하나라도 다르면 FAIL — CLI는 `options.Name`을 보내기만 하고 응답을 거르지 않는다(cli `cmd/store/list.go`:31–68) · 서버 필터에만 기대면 남의 store를 고를 수 있다 — r0 고침 〔VB-7〕) · 개수 · `.id` 꼴(ULID `^[0-9A-HJKMNP-TV-Z]{26}$`) · `deleted_at` 빈 값(b1 — B1-8: 실물 원소에는 키가 아예 없다 — `(.deleted_at // "") == ""`로 판정). 0 = `create` 계획 · 1 = 재사용 · ≥ 2 = **FAIL**(`FAIL store <이름>: <n> stores with the same name — resolve by hand`) · 응답 꼴 이상 = FAIL. 모델 유무는 **구조 응답으로** 본다(r0 고침 — 〔VB-7〕: r0의 「오류 글자 상수」는 판에 묶인 음성 문구라 버렸다): `fga model list --store-id <id>` → jq `.authorization_models | length`(0 = 모델 없음 = `write` 계획 · ≥ 1 = 최신 모델 비교 · 출력 꼴 이상 · exit ≠ 0 = FAIL — 꼴은 리허설-b1 캡처). 비교(b1 — B1-3: r0의 jq 정규화는 실물에서 늘 「다름」이었다 — `model get --format json`은 기본값 필드 일곱(`relations:{}` · `metadata.module:""` · `…condition:""` · `computedUserset.object:""` 등)을 더하고, `{"this":{}}`처럼 뜻 있는 빈 객체가 있어 빈 값 일괄 삭제도 틀린다 · 증거 `.superpowers/t082/evidence/rehearsal/b1/normalization-preview.txt`): **도구 자체의 정규 꼴인 DSL로 왕복해 바이트 비교**한다 — 기준 = `fga model transform --file <model.fga>`(DSL → JSON) 결과를 임시 파일에 두고 `fga model transform --input-format json --file <그 파일>`(JSON → DSL) · 서버 = `fga model get --store-id <id> --format json` 결과를 임시 파일에 두고 같은 JSON → DSL · 둘의 DSL(`\r` 제거)이 바이트 같음 = 쓰기 0 · 다름 = `write` 계획(컨트롤러 실측 12-08: 서버 JSON → DSL = transform JSON → DSL 바이트 같음 — `b1/rt/`). 임시 파일은 스크립트의 `mktemp -d` 디렉터리(끝에 지움 — 스크립트가 만든 것만).
- **쓰기(`apply` — 계획이 다 PASS일 때만)**: `fga store create --name <이름>` → `.store.id` 꼴 검사 → `fga model write --store-id <id> --file <model.fga>` → `.authorization_model_id` 꼴 → 되읽기(`model get` 정규화 = transform 정규화). 하나라도 실패하면 즉시 FAIL(그때까지 바뀐 것은 `INFO changed: …` 줄로 남긴다 — 다음 `status`가 상태를 다시 판정한다).
- **출력 계약**(kernel-trial.sh 머리 꼴): `OK|FAIL|INFO <주제>: <내용>` · 기계 줄 `STORE <이름> <id>`(store마다 정확히 한 줄 — 둘 다 판정됐을 때) · `MODEL <이름> <same|written> <model id>` · `changes this run: <n>` · 마지막 줄 `RESULT: OK|FAIL <하위 명령> -- <한 줄 요약>`. 모두 stdout · ASCII만(비ASCII · 제어 바이트 → `?`) · 외부 명령 stderr는 변수로 받아 INFO로 옮김(길이 200 자름) · 방어선: 출력 직전 토큰 값이 들어 있으면 `[redacted]`로 바꾸고 FAIL 하나를 더한다(나오면 안 된다). exit 0 = OK · 1 = FAIL · 2 = 사용법.
- **하지 않는 것**: Vault · kubectl · port-forward · store 삭제 · 튜플 쓰기 · 모델 여러 판 정리 · `--api-token` 인자.
- **하네스 `tests/infra/openfga-stores.tests.ps1`**(가짜 `fga` — `tests/infra/fixtures/openfga-stores/fake-fga.sh`: 상태 디렉터리(store JSON · 모델 JSON) · 호출마다 argv와 **env 키 이름**(값 0)을 기록 · 오류 주입 env) — 사례(시험 먼저 · 각 사례 = exit · 끝 줄 · 정해진 줄 · 쓰기 호출 수 · argv 기록에 토큰 0 · 출력에 토큰 0 · ASCII).
- **가짜 fga의 응답 = 실물 캡처**(r0 고침 — 〔VB-7〕): 가짜 `fga`가 돌려주는 JSON · 오류 글자 · 종료 코드는 리허설-b1(D10 — 실제 fga v0.9.0 + 서버 v1.23.0 · 합성 값)에서 받은 출력을 **바이트 그대로** `tests/infra/fixtures/openfga-stores/captured/`에 두고 쓴다(파일마다 출처 명령 · sha256을 `captured/MANIFEST`에 · 증거는 `.superpowers/t082/evidence/rehearsal/`). 합성(지어낸) 응답은 캡처에 없는 오류 주입 갈래(JSON 깨짐 · 꼴 틀린 id · 다른 이름)에만 쓰고 사례 표에 「합성」으로 적는다. M2 끝 조건 = 캡처 픽스처로 하네스 초록(조각 순서상 b1이 M2보다 먼저다 — D11).

| 사례 | 입력 | 기대 |
|---|---|---|
| s01 | `status` · 빈 서버 | INFO absent × 2 · 쓰기 호출 0 · `changes this run: 0` · `RESULT: OK status` |
| s02 | `apply` · 빈 서버 | create 2 · write 2 · `STORE` 2 · `changes this run: 4` |
| s03 | s02 뒤 `apply` | 쓰기 0 · `changes this run: 0`(멱등) |
| s04 | store 하나 있음(같은 모델) | create 1 · write 1 · changes 2 |
| s05 | store 둘 · 하나의 모델 다름 | write 1 · changes 1 |
| s06 | 같은 이름 둘 | FAIL · 쓰기 0(다른 store 포함 — 계획 단계 실패) |
| s07 | fga 판 v0.8.2 | FAIL · 그 뒤 호출 0 |
| s08 | URL `http://198.51.100.7:8080`(RFC 5737) | FAIL(루프백 아님) |
| s09 | 토큰 없음 · 42자 · `PLACEHOLDER-T044-SENTINEL` | FAIL × 3 |
| s10 | `FGA_STORE_ID` 설정 | FAIL |
| s11 | 설정 파일 있음 | FAIL |
| s12 | store list exit ≠ 0 | FAIL · 쓰기 0 |
| s13 | store list JSON 깨짐 | FAIL |
| s14 | create가 꼴 틀린 id | FAIL · `INFO changed: create jt-dev`(무엇이 바뀌었는지) |
| s15 | model write 실패 | FAIL · changes에 store 생성 반영 |
| s16 | 쓰기 뒤 되읽기 다름 | FAIL |
| s17 | 모델 0인 store(`model list` → 실물은 `{"authorization_models":null}` — 캡처 `model-list-0`(b1 — B1-2: r0의 `[]` 기대는 틀렸다)) | write 계획(r0 고침 — 〔VB-7〕: 오류 글자 판정 금지) · 꼴 판정 = `.authorization_models`의 jq `type`이 `null` 또는 `array`(그 밖 = FAIL) · 개수 = `length` |
| s18 | transform 실패(모델 파일 깨짐) | FAIL · 쓰기 0 |
| s19 | `JT_JQ_BIN`이 jq가 아님(`--version` 꼴 틀림) | FAIL |
| s20 | `status`가 create · write 경로에 닿음(shim 감시) | 닿으면 하네스 FAIL |
| s21 | 모르는 하위 명령 · 인자 남음 | exit 2 |
| s22 | fga 출력 CRLF | 정상 판정 |
| s23 | 토큰이 fga 오류 글자에 섞여 나옴(가짜 fga가 되돌림) | 출력 `[redacted]` · FAIL |
| s24 | `deleted_at` 있는 store | FAIL(서버가 지운 store를 돌려주면 판정 불가) |
| s25 | 정적: `#!/usr/bin/env bash` · `set -euo pipefail` · `--api-token` 0 · `vault` · `kubectl` 0 · `export FGA_API_TOKEN` 0 · fga 호출 줄마다 접두 대입 꼴 · 머리 주석(과제 · 실행 · 입력 env · 하지 않는 것) | PASS |
| s26 | `VAULT_TOKEN`(합성) 있음 · 또는 `VAULT_ADDR`만 있음 | FAIL × 2 · fga 호출 0(r0 고침 — 〔VB-5〕) |
| s27 | `SHELLOPTS=xtrace`로 띄움 · `BASH_ENV` 있음 | FAIL × 2 · 출력에 토큰 0 |
| s28 | jq shim이 자기 env에서 `FGA_API_TOKEN`을 보면 기록 | 기록 0(보이면 하네스 FAIL) · 가짜 fga는 받음 |
| s29 | `store list --name jt-dev`가 다른 이름 1개(합성) | FAIL · 쓰기 0(r0 고침 — 〔VB-7〕) |
| s30 | 서버가 이름 필터를 무시 — `jt-dev` · `jt-prod` 둘 다 옴(합성) | FAIL · 쓰기 0 |
| s31 | `JT_FGA_BIN` 상대 경로 · 없음 · `JT_JQ_BIN` 없음 | FAIL × 3 · fga 호출 0(r0 고침 — 〔VA-13〕) |
| s32 | (b1 — B1-1: r0의 「없는 store id → `model list` exit ≠ 0」 전제가 틀렸다 — 실물은 exit 0 · `{"authorization_models":null}`로 모델 0 store와 바이트 같고(캡처 `model-list-nostore` = `model-list-0`) 서버부터 200 `[]`다. store id는 같은 실행의 정확 이름 `store list`에서만 오므로, 없는 id는 「list 뒤 지워짐」 경합뿐이다) `store list`에서 고른 store가 `model list` 전에 지워짐(가짜 fga: list = 캡처 `store-list-jt-dev-1` · model list = `model-list-nostore` · model write = `model-get-nostore` 꼴 stderr + exit 1) | `status` = write 계획(구분 불가 — 오류 글자 판정 금지 규칙 그대로) · `apply` = model write exit 1 → FAIL · `INFO changed:` 0 · 다음 `status`가 다시 판정 |
| s33 | (b1 — B1-4) fga 호출이 끝나지 않음(가짜 fga가 잠듦 · `JT_FGA_CALL_TIMEOUT_S=2`) | FAIL `fga-timeout`(exit 124 · 137을 같은 판정으로) · 그 뒤 호출 0 · 남은 자식 0 |
| s34 | (b1 — B1-6) `fga version` 출력이 백틱 없는 `fga version v0.9.0 …` · 또는 판 `v`0.9.1`` | FAIL × 2(판 글자는 실물 캡처 `version` 꼴 그대로 — 커밋 · 날짜 글자는 대조하지 않는다) |
| s35 | (빌드 리뷰 — R1-M2-1) 같은 가짜를 절대 경로로는 실행해 응답을 증명한 뒤, PATH 첫 해석 이름(`fake-fga.sh`) · `./fake-fga.sh` · Windows 역슬래시 절대 경로를 `JT_FGA_BIN`으로 | FAIL × 3(`FAIL tools: absolute executable path required`) · fga 호출 0 — s31은 존재하고 실행 가능한 상대 경로(`../fake-fga.sh`)로 바꿔 정규식이 빠지면 빨강이 되게 한다 |
| s36 | (빌드 리뷰 — R1-M2-2) 내보낸 bash 함수 `BASH_FUNC_<이름>%%` 하나(무해 본문) | FAIL `environment: unexpected environment setting` · fga 호출 0 |
| s37 | (빌드 리뷰 — R1-M2-3) `captured/`의 DSL 둘(`get.dsl` · `tr.dsl`)에 출처 명령 `.argv`가 있고 MANIFEST가 모든 파일을 덮음 | PASS(출처 명령 누락 · MANIFEST 어긋남 = FAIL) |
| s38 | (빌드 리뷰 — R1-M2-4) 머리 주석의 「하지 않는 것」이 이 절 「하지 않는 것」 목록과 같고 노드 실행 예외 근거(`.claude/rules/infra.md`)를 적음 | PASS |

### D8 운영자 · 에이전트 블록(`design/t082-blocks/` — C-22 · T080 블록 공통 규약 · 공통 함수 바이트 사본)

| 파일(블록) | 누가 · 창 | L | 전제 env(비밀 아님) | 하는 일 | 정지점(입력 순서) | 끝 줄(정상) |
|---|---|---|---|---|---|---|
| `r1-fga-kv-judge.ps1`(R′) | 운영자 · 창 C′(Vault 18200) · D | L1(`pre` 두 번) · L5(`post`) | `JT_R1FGA_MODE` = `pre` \| `post` | 읽기만: `kv/platform/openfga/preshared`(absent · present(키 {key} · 43자 꼴 · sentinel 아님) · dead · 키 어긋남) · `kv/platform/db/openfga/owner`(키 {username, password, url} · `url` 꼴 = `postgresql://openfga_owner:<비밀>@pg-main-rw.data.svc:5432/openfga?` + 질의 키 정확히 {`sslmode=verify-full`, `sslrootcert=/etc/pg/ca.crt`} — 비밀번호 칸은 길이만) · env 사본 넷(`pre` = v1 sentinel 기대 · `post` = `store_id` ULID 꼴 · dev ≠ prod · `key` 해시 = platform 해시 · sentinel 0) | root 토큰(보안 입력) | `r1fga pre=PASS preshared=absent owner=ok env=sentinel4` · `…preshared=present(43)…` · `r1fga post gate=PASS n/n` |
| `w1-fga-preshared-seed.ps1`(W′1) | 운영자 · C′ · D | L1 | 없음 | R′ 판정 사본 → absent일 때만 `seed` → `RandomNumberGenerator` 32바이트 → base64url 43(꼴 재확인) → `vault kv put -cas=0 kv/platform/openfga/preshared -`(JSON stdin) → 되읽기 SHA-256 = 쓴 값 · v1 · 응답 유실이면 되읽기로 재판정 | ① root 토큰 ② `seed` | `w1fga=PASS kv/platform/openfga/preshared v1 readback=match`[` (response-lost — readback)`] · `w1fga=SKIP present` |
| `s0-fga-status.ps1`(S0 — 판정 · r0 고침 〔VB-4〕) | 운영자 · 창 C(`kubectl -n identity port-forward --address 127.0.0.1 svc/openfga <port>:8080` — 관리자 kubeconfig) · C′ · D | L4(`pre` · `post`) | `JT_FGA_PF_PORT` · `JT_FGA_BIN` · `JT_JQ_BIN` · `JT_BASH`(셋 다 절대 경로) · `JT_S0FGA_MODE` = `pre` \| `post` | 공통 결속(아래 「S0 · S1 · W′2 공통」) → health GET(`/healthz` — 인증 없음 · b1 — B1-12 리허설-a 실측: SERVING = `200 {"status":"SERVING"}` · migrate 전 = **HTTP 500** `{"code":"unavailable","message":"status:NOT_SERVING"}`(503 아님) · DB 꺼짐 = 500 `{"code":"deadline_exceeded",…}` → 판정: 200 + `SERVING` = 진행 · 500 + 본문 `code` ∈ {`unavailable`, `deadline_exceeded`} = WAIT · 그 밖 = FAIL) → Vault에서 preshared를 메모리로 읽음(`-field=key` · 꼴 43 · `VAULT_TOKEN` 즉시 제거) → 스크립트 `status`만 → `STORE` · `MODEL` · `PLAN` 줄을 다시 보인다(ID — 비밀 아님) · 쓰기 코드 경로 0(shim · 정적 관문 「`apply` 글자 0」) | ① root 토큰 | `s0fga pre=PASS plan=create:<n>,write:<n>` · `s0fga post=PASS plan=create:0,write:0 stores=jt-dev,jt-prod` |
| `s1-fga-apply.ps1`(S1 — 쓰기 · r0 고침 〔VB-4〕) | 운영자 · C · C′ · D | L4(S0 `pre` 뒤) | S0과 같음 + `JT_S1FGA_PLAN`(S0 `pre` 끝 줄의 `plan=` 값 — 운영자가 옮긴다 · 비밀 아님) | 공통 결속 ① · ② → preshared 메모리 읽기(`VAULT_TOKEN` 즉시 제거) → 결속 ③ → 스크립트 `status`를 다시 돌려 계획 = `JT_S1FGA_PLAN`일 때만(다르면 STOP plan-changed — 쓰기 0) → 정지점 → `apply` → `apply`(2회차 `changes this run: 0` 필수) → 끝 줄 · 다음 = S0 `post` | ① root 토큰 ② `apply` | `s1fga=PASS apply1 changes=<n> apply2 changes=0 stores=jt-dev,jt-prod` |
| `w2-fga-env-copies.ps1`(W′2) | 운영자 · C · C′ · D | L5 | `JT_FGA_PF_PORT` · `JT_FGA_BIN` · `JT_JQ_BIN` · `JT_BASH` | (r0 고침 2 — 〔N-1〕: r0 고침의 「`status` → 판정 → preshared 읽기」는 `status`가 preshared를 요구하고(D7 입력) 결속 ③이 창 `VAULT_TOKEN`을 막아 어느 순서로도 끝까지 갈 수 없었다) 결속 ① · ② → **Vault 읽기 먼저**(root 토큰): preshared 메모리 읽기(`-field=key` · 꼴 43) · 넷 경로 판정(v1 sentinel이어야 — 아니면 STOP · 판 번호를 기억) → 창 `VAULT_TOKEN`을 블록 지역 변수로 옮기고 env에서 제거(T080 X2 선례 — t080-blocks README:29) → 결속 ③ → 스크립트 `status`로 store id 둘을 새로 읽음(운영자 타자 0 · `STORE` 줄 정확히 둘 · ULID 꼴 · 서로 다름) → `VAULT_TOKEN`을 이 블록 프로세스 env에 되돌림 → `vault kv put -cas=<판정에서 읽은 현재 판 — 기대 1(T044 v1)> kv/{env}/openfga/store_id -`(`{"store_id": …}`) · `… preshared -`(`{"key": …}`) × 2 env → 되읽기(판 2 · 해시 · 꼴) → 다르면 STOP(`kv rollback` 안내 — 자동 0) → `finally`에서 `VAULT_TOKEN` · 지역 변수 · 메모리 값 제거 | ① root 토큰 ② `write` | `w2fga=PASS 4/4 readback=match store_id=2 preshared=2` |
| `v1-fga-observe.ps1`(V) | 에이전트(컨트롤러 — agent-view · 비밀 0) | L3(`deploy`) · L5(`post`) · L6(`exempt`) | `KUBECONFIG`(agent-view) · `JT_V1FGA_MODE` · `JT_V1FGA_SINCE`(`deploy` — L3 머지 시각 UTC RFC 3339 · 시간 한도의 기준) | `deploy`(r0 고침 — 〔VB-8〕: 지속 증거 · C-26): Application `platform-openfga` Synced/Healthy(operation Running = WAIT) · ES 둘 Ready · Deployment 둘 Available · 파드 이미지 digest(spec · imageID) = 기록값 · 재시작 수(INFO) · **PASS 조건** = ConfigMap `openfga-migration-status`(controller ownerReference UID = Deployment `openfga` UID · 라벨 part-of `openfga` · component `migration` · managed-by `openfga-operator` · `version` = 글자 `sha256:` + 서버 기록값 hex · `trigger` = 어노테이션 값) ∧ Deployment 조건 `MigrationFailed` 없음 또는 False ∧ 서버 Ready · **FAIL** = ① 조건 `MigrationFailed=True` ② Job `openfga-migrate`가 있고 미완료인데 Ready 파드 0 상태가 Job 생성 뒤 10분을 넘음(원인을 구조 필드로 덤프 — Job 조건 · 이벤트 reason `FailedCreate` · 파드 `waiting.reason`) ③ `JT_V1FGA_SINCE` 뒤 15분 동안 Job · CM 둘 다 없음 ④ CM ownerRef UID · 라벨 · `version` 꼴 · `trigger` 다름 · 그 밖 = WAIT · 이벤트(`MigrationSucceeded` · `MigrationFailed`)는 INFO로만 · NP identity `allow-kube-api` 있음 · 시간 비교는 API 객체의 UTC 시각(`DateTimeStyles.RoundtripKind` · InvariantCulture)과 주입한 지금 시각으로(하네스가 시계를 넣는다) / `post`: identity-admin dev · prod ES `identity-admin-env` 갱신 시각 > W′2 · Reloader 롤아웃(새 ReplicaSet · VD-L10) · 파드 Ready / `exempt`: ConfigMap `JT_PLACEHOLDER_EXEMPT` = `AUTHENTIK_API_TOKEN` · 파드 재기동 · Ready · 기동 검사 실패 로그 0 | — | `v1fga deploy PASS` · `v1fga post PASS` · `v1fga exempt PASS` |

- 판정 셋 = `WAIT` · `FAIL` · `STOP`(t080-blocks README §3 그대로) · 끝 줄은 늘 마지막 출력 줄(`finally`).
- 공통 규약(바이트 사본 — 하네스가 AST sha256 대조): `$clipCheck`(R′ · W′1 · S0 · S1 · W′2) · 모듈 로깅 가드 · Vault env 가드(`VAULT_ADDR=http://127.0.0.1:18200`만) · `~/.vault-token` 멈춤 · pwsh 7.5 관문 · 세션 고정 · 판정 블록은 쓰기 코드 경로 0(shim).
- **판정과 쓰기를 파일로 나눈다**(r0 고침 — 〔VB-4〕): 판정 = R′ · V · S0 / 쓰기 = W′1 · S1 · W′2. L4 = S0 `pre` → 사람이 끝 줄의 계획 확인 → S1(같은 계획일 때만 쓴다) → S0 `post`(계획 0). 정적 관문: S0 · R′ · V 파일의 **AST 명령 · 인자 토큰**(PowerShell 파서 `[System.Management.Automation.Language.Parser]::ParseFile` — 주석 · 문서 문자열 제외)에 `apply` · `put` · `patch` · `delete` 토큰 0 · 다음 단계 파일 이름(`s1-fga-apply.ps1` · `w1-*` · `w2-*`) 문자열 토큰 0(r0 고침 2 — 〔N-7〕 ①: 글자 grep은 주석까지 센다 — T080 R 머리 주석 선례). **T082 하네스 정적 관문의 허용 목록 확장**(T080 README:199 · :212 정본에서 이 셋만 더한다 — 〔N-7〕 ②): 형 `System.Diagnostics.ProcessStartInfo` · `System.Diagnostics.Process`(S0 · S1 · W′2의 `JT_BASH` 실행 자리 하나 — 함수 `Invoke-FgaScript` 안) · 명령 `Get-NetTCPConnection` · `Get-CimInstance`(결속 ② 함수 안) · `Get-FileHash`(결속 ① 함수 안) — 「절대 경로 실행」은 그 함수 하나에서만 허용 · 그 밖 자리는 T080 관문 그대로. (빌드 리뷰 — R1-M3-02) 넷째 자리: 고아 정리 함수 `Stop-FgaOrphans` 안의 `Get-CimInstance Win32_Process` · `Get-Process` · `Stop-Process`(아래 결속 ③ 끝 — R2-N5: 멈추기 직전 `Get-Process -Id`로 다시 열어 `.Path`(정규화 경로) · `.StartTime`(UTC ≥ 자식 시작)이 그대로일 때만 `Stop-Process -InputObject` — PID 재사용 경합 차단). (빌드 리뷰 — R1-M3-01) 「AST 토큰」은 주석을 뺀 **모든** 문자열 상수 · 확장 문자열 · 명령 이름 · 인자 토큰을 센다(부모가 `CommandAst`일 때만 세지 않는다 — 변수에 담은 동사 · `&` 호출 · 메서드 인자도 잡는다).
- **S0 · S1 · W′2 공통 — 토큰을 넘기기 전 결속**(r0 고침 — 〔VA-13〕 · 〔VB-5〕 · 〔VB-6〕):
  1. **실행 파일 결속**: `JT_FGA_BIN` · `JT_JQ_BIN` · `JT_BASH`는 절대 경로만(상대 · PATH 해석 = STOP) · **정규화된 경로만**(빌드 리뷰 — R2-N2: `[IO.Path]::GetFullPath($p)`가 `$p`(구분자 `\`로 맞춘 값)와 OrdinalIgnoreCase로 같아야 한다 — `.` · `..` · 겹친 구분자가 있으면 `exe-path` STOP · 고아 정리가 Win32 `ExecutablePath`(정규화 경로)와 글자로 대조하므로 비정규 경로면 fga.exe 고아를 놓친다). `JT_FGA_BIN`의 SHA-256 = 블록 상수 `$fgaExeSha`(64자리 소문자 hex 단언 — 하네스 정적 관문) — 값은 리허설-b1에서 컨트롤러가 v0.9.0 `fga_0.9.0_windows_amd64.tar.gz`(checksums.txt 값 `730a6e3aa1999fbd1d58aa5a59bfa9332285c6c597231c6cd8963c4c45f9be2c` 대조 — r0의 63자 표기를 고침 〔VA-5〕)에서 푼 `fga.exe`를 재서 넣는다 · 다르면 STOP(토큰을 넘기지 않았다). `JT_JQ_BIN` · `JT_BASH`는 판 · SHA-256을 INFO로 기록한다(값 고정은 하지 않는다 — 비밀을 받지 않는다).
  2. **포트 결속**: 토큰을 넣기 전 `Get-NetTCPConnection -LocalAddress 127.0.0.1 -LocalPort <port> -State Listen`의 소유 프로세스가 정확히 하나이고 `Get-CimInstance Win32_Process`로 본 이름 = `kubectl.exe` · 명령줄에 `port-forward` · `svc/openfga` · ns `identity`(`-n identity` 또는 `--namespace identity`)가 있다 — 아니면 STOP(`/healthz`가 `SERVING`이어도 — 아무 로컬 프로세스나 흉내 낼 수 있다).
  3. **자식 env 허용 목록**(①–②는 Vault 읽기 전, ③은 bash 자식을 띄우는 순간마다 판정한다 — r0 고침 2 〔N-1〕): 창 env에 `VAULT_TOKEN`이 남아 있으면 STOP(kv 읽기 직후 지웠어야 한다 — W′2는 지역 변수로 옮겨 두었다가 `status` 뒤 되돌린다) → `ProcessStartInfo.Environment.Clear()` 뒤 허용 목록만 넣는다 — `PATH`(`JT_BASH` 옆 `usr/bin` 하나 — 고정) · `SYSTEMROOT` · `WINDIR` · `TEMP` · `TMP` · `HOME` · **`APPDATA` · `USERPROFILE`**(다섯 다 블록이 만든 같은 빈 임시 디렉터리 — Git Bash · jq · fga.exe의 홈 · 설정 자리가 모두 비어 있다 · b1 — B1-5: r0 고침 2 〔N-4〕의 「두 env 없이 돈다」는 틀렸다 — fga.exe v0.9.0은 둘 중 하나라도 없으면 `version`까지 요청 전에 exit 1(`Error: %AppData% is not defined` · `%userprofile% is not defined`)이고, 둘 다 빈 디렉터리를 가리키면 돌며 그 디렉터리에 쓰지 않는다 · stderr 설정 파일 언급 0 — 증거 `.superpowers/t082/evidence/rehearsal/b1/n4/`) · `MSYSTEM` · `JT_FGA_BIN` · `JT_JQ_BIN` · `FGA_API_URL` · `FGA_API_TOKEN` · `JT_FGA_CALL_TIMEOUT_S=60`(빌드 리뷰 — R1-M3-02: 블록이 명시해 넘긴다)(실측 최소 — 리허설-b2에서 더 줄 수 있으면 줄인다 · 늘리려면 설계 정정) · 작업 디렉터리 = 같은 빈 임시 디렉터리 · bash는 `--noprofile --norc`로 띄운다. **자식 시간 한도와 고아 정리**(빌드 리뷰 — R1-M3-02 · 검증 실측: Git Bash가 `/usr/bin/timeout`을 exec하면 부모 PID 사슬이 끊겨 .NET `Kill($true)`가 timeout.exe · fga.exe 손자에 닿지 않는다 — 토큰을 env에 가진 고아가 남고 S1의 쓰기가 STOP 뒤에 끝날 수 있다): ① 블록 대기 한도 = 스크립트 최악 시간(스크립트의 fga 호출 상한 × (60 + 5) s + 30 s — 빌더가 스크립트에서 호출 상한을 세어 상수와 근거 주석으로 둔다)보다 길게 — 그래서 스크립트 자체 한도가 먼저 온다 ② 블록 시간 초과 · 파이프 시간 초과 갈래 모두 Kill 뒤 `Stop-FgaOrphans`: `Win32_Process` 가운데 `ExecutablePath`가 `JT_FGA_BIN` 또는 `JT_BASH` 옆 `usr/bin/timeout.exe`와 같고 `CreationDate` ≥ 자식 시작 시각인 것을 멈추고, 하나라도 있었으면 `STOP child-orphan`(README: 「한도 + 5 s 뒤 S0 `pre`로 다시 판정」) ③ 리허설-b2에 실물 사례(Git Bash + timeout + 잠드는 네이티브 손자 → 남은 자손 0)를 더한다. 하네스: shim이 자식 env 키 집합 = 허용 목록인지 · argv · 창 env에 토큰 0인지 본다.
- **하네스 `harness.ps1` 사례(≈ 90 · 모의 — 이 프로세스 안)**: R′ pre/post 각 갈래(absent · present · dead · 키 어긋남 · 꼴 41/44자 · sentinel · owner url 질의 키 하나 빠짐/더함 · 사용자 다름 · env 하나 sentinel 아님(pre) · env 해시 다름(post) · dev = prod store id · Vault 닿지 않음 WAIT) ≈ 20 · W′1(absent→PASS · present→SKIP · cas 충돌 → 재판정 · 응답 유실 → 되읽기 · 되읽기 다름 → FAIL · 클립보드 점검) ≈ 10 · S0(health NOT_SERVING → WAIT · 스크립트 FAIL → 멈춤 · `PLAN` 줄 없음 · 둘 → FAIL · 쓰기 경로 0) ≈ 8 · S1(계획 ≠ `JT_S1FGA_PLAN` → STOP · 1회차 FAIL → 멈춤 · 2회차 changes ≠ 0 → FAIL · `STORE` 줄 셋 → FAIL) ≈ 8 · 공통 결속(fga.exe 해시 다름 → STOP · 상대 경로 → STOP · 포트 소유 = 다른 프로세스 → STOP · 명령줄에 `svc/openfga` 없음 → STOP · 창 `VAULT_TOKEN` 남음 → STOP · 자식 env 키 집합 = 허용 목록 · 토큰이 argv/창 env에 없음) ≈ 10 · W′2(store id 꼴 · 둘 같음 · 넷 중 하나가 sentinel 아님 → STOP(`status` 호출 0) · cas 충돌 · 되읽기 해시 다름 → STOP · 정상 · **순서**(r0 고침 2 — 〔N-1〕: shim 기록으로 「preshared 읽기 · 넷 판정 < `status` 자식 실행 < kv put」 · `status` 자식을 띄울 때 창 env `VAULT_TOKEN` 0 · kv put 때 있음 · `finally` 뒤 0 · 판정이 STOP이면 `status`도 put도 0)) ≈ 14 · V(operation Running WAIT · 이벤트 0 + CM 맞음 → PASS · `MigrationFailed=True` → FAIL · Job 멈춤 9분 → WAIT · 11분 → FAIL(시계 주입) · Job · CM 없음 16분 → FAIL · CM ownerRef UID 다름 → FAIL · `version` 접두 없음 → FAIL · digest 다름 FAIL · 재시작 > 0 INFO · exempt 값 다름 FAIL · 시간대 다른 문화권(th-TH) 실행 같은 판정) ≈ 16 · 정적 관문 블록마다 5(+ `$fgaExeSha` 64 hex · S0에 `apply` 0).

### D9 CI job `authz-model`(ci.yml — 시험 먼저)

```yaml
  authz-model:
    # T082 — OpenFGA 인가 모델 검사(packages/authz): fga CLI v0.9.0(linux_arm64 · sha256 대조) → model validate(종료 코드 + .is_valid) →
    # model test(packages/authz/model.fga.yaml — 같은 디렉터리의 model_file). 저장소 코드를 실행하지 않고 토큰을 쓰지 않는다.
    runs-on: ubuntu-24.04-arm
    timeout-minutes: 10
    env:
      # fga 0.9.0 linux_arm64 릴리스 자산의 sha256 — 릴리스 checksums.txt 값. 버전과 sha256은 함께 바꾼다(GHSA-6mmf: < 0.9.0 금지)
      FGA_VERSION: 0.9.0
      FGA_SHA256: 3f46537538e708ed416e797ec8fe902f3fc940b5279eb1b94dbb0200dca967e5
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - name: fga 설치(버전 고정 + sha256 대조)
        run: |
          set -euo pipefail
          bin="$RUNNER_TEMP/bin"
          dl="$RUNNER_TEMP/dl"
          mkdir -p "$bin" "$dl"
          # fetch() — gitleaks job(ci.yml:112–121)과 같은 글자(--proto · --proto-redir =https · --retry 3 · --connect-timeout 10 · --max-time 120 · sha256sum -c)
          fetch "https://github.com/openfga/cli/releases/download/v${FGA_VERSION}/fga_${FGA_VERSION}_linux_arm64.tar.gz" fga.tar.gz "$FGA_SHA256"
          tar -xzf "$dl/fga.tar.gz" -C "$bin" fga
          chmod 0755 "$bin/fga"
          # 판 대조 — 출력 꼴은 리허설-b1 실측(VD-T082-3) 그대로 정확 비교
      - name: 모델 validate
        run: |
          set -euo pipefail
          fga="$RUNNER_TEMP/bin/fga"      # 절대 경로 — PATH · $GITHUB_PATH에 기대지 않는다(gitleaks job ci.yml:165 꼴)
          out=$("$fga" model validate --file packages/authz/model.fga)     # 종료 코드 0이 아니면 여기서 실패
          printf '%s\n' "$out"
          jq -e '.is_valid == true' <<<"$out" >/dev/null                  # README v0.9.0:593–602 — 실패 종료 코드는 --weighted-graph만 명시
      - name: 모델 test
        run: |
          set -euo pipefail
          fga="$RUNNER_TEMP/bin/fga"
          "$fga" model test --tests packages/authz/model.fga.yaml
```

- (r0 고침 — 〔VA-9〕) 넣을 자리 = `events-test` 뒤(파일 끝 — events-compat.tests.ps1 st-1 「`events-compat` 바로 뒤 `events-test`」를 깨지 않는다) · **job 수준 `permissions` 없음**(워크플로 수준 `contents: read`(ci.yml:78–79)를 이어받는다 — events job 관례 st-2 · r0 펜스의 job 수준 블록을 뺐다) · 뒤 스텝은 `"$RUNNER_TEMP/bin/fga"` 절대 경로로 부른다(gitleaks 꼴 — `$GITHUB_PATH` 0 · 맨 이름 `fga ` 호출 0). 위 펜스는 요지 — 빌더는 gitleaks job의 `fetch()` 함수 본문 · 판 확인 글자를 바이트 그대로 가져온다(ci.yml:105–131).
- (r0 고침 — 〔VB-14〕) `model test`의 실패 종료 코드는 원문에 없다(brief-verify U9). VD-T082-3에서 변이 모델(① 아래)이 **종료 코드 0**을 내면, test 스텝에 둘째 판정 — 출력의 요약 줄(꼴은 리허설-b1 캡처 — 예: 통과 수 · 실패 수)을 정확 비교해 실패 0이 아니면 `exit 1` — 을 더하고 정적 시험에 그 단언을 넣는다. 종료 코드가 0이 아니면 둘째 판정은 두지 않는다(결과를 bn에).
- `packages/authz/model.fga.yaml`(시험 먼저 — 합성 UUID · **블록 꼴만** — 흐름 꼴 `{…}` · `[…]` 0: 정적 시험의 손 파서가 읽는 꼴로 쓴다(r0 고침 — 〔VA-10〕)):

```yaml
name: joshuatech-authz-sp1
model_file: ./model.fga
tuples:
  - user: user:alice
    relation: owner
    object: tenant:00000000-0000-4000-8000-00000000000a
  - user: user:bob
    relation: member
    object: tenant:00000000-0000-4000-8000-00000000000a
tests:
  - name: owner-implies-member-and-tenant-isolation
    check:
      - user: user:alice
        object: tenant:00000000-0000-4000-8000-00000000000a
        assertions:
          owner: true
          member: true
      - user: user:bob
        object: tenant:00000000-0000-4000-8000-00000000000a
        assertions:
          owner: false
          member: true
      - user: user:carol
        object: tenant:00000000-0000-4000-8000-00000000000a
        assertions:
          owner: false
          member: false
      - user: user:alice
        object: tenant:00000000-0000-4000-8000-00000000000b
        assertions:
          owner: false
          member: false
      - user: user:bob
        object: tenant:00000000-0000-4000-8000-00000000000b
        assertions:
          owner: false
          member: false
    list_objects:
      - user: user:alice
        type: tenant
        assertions:
          owner:
            - tenant:00000000-0000-4000-8000-00000000000a
          member:
            - tenant:00000000-0000-4000-8000-00000000000a
```

- 정적 시험 `tests/scripts/ci-authz-model.tests.ps1`(ci-gitleaks.tests.ps1 꼴 · 도구 불필요 · SKIP 없음): job 있음 · 자리 = `events-test` 뒤 · `runs-on: ubuntu-24.04-arm` · **job 수준 `permissions` 0 · 워크플로 수준 = `contents: read`만** · `FGA_VERSION` = `0.9.0` · `FGA_SHA256` 64 hex = 위 값 · 자산 이름 `linux_arm64` · `--proto '=https'` · `--proto-redir '=https'` · `sha256sum -c` · 뒤 스텝 `"$RUNNER_TEMP/bin/fga"` 절대 경로 · `GITHUB_PATH` 0 · validate 스텝에 `jq -e '.is_valid == true'` · test 스텝 `--tests packages/authz/model.fga.yaml` · `--allow-external-files` 0 · 액션 SHA 고정 · `persist-credentials: false` · 모델 시험 파일에 owner→member 참 · 비소속 거짓 · 다른 테넌트 거짓(owner · member) 단언이 있음. **모델 시험 파일 판독 규칙**(r0 고침 — 〔VA-10〕): pwsh에는 YAML 파서가 없으므로 들여쓰기 기반 손 파서(`tests/infra/traefik-config.tests.ps1`:8–9 꼴)로 키 경로를 뽑는다 — 허용 줄 꼴 = 빈 줄 · `#` 주석 · `<들여쓰기><키>: <스칼라>` · `<들여쓰기><키>:` · `<들여쓰기>- <키>: <스칼라>` · `<들여쓰기>- <스칼라>` · 들여쓰기 2칸 배수 · 탭 0 · **키 구분자 = 줄에서 처음 나오는 「콜론 + 공백」 또는 「줄 끝 콜론」**(`- tenant:0000…`처럼 콜론 뒤 공백이 없으면 스칼라 · `user: user:alice`는 첫 `: `에서 키 `user` · 값 `user:alice`로 나뉜다 — 사례 `parse-colon` · r0 고침 2 〔N-9〕). 그 밖 줄(흐름 꼴 `{` · `[` · 여러 줄 스칼라 `|` · `>` · 앵커 · 별칭 · 따옴표 안 콜론 등)이 하나라도 있으면 `parse-1` FAIL(조용한 통과 금지) — 문자열 grep으로 단언하지 않는다.
- 빨강 관찰(VD-T082-3 — 빌더 로컬 · 스크래치 사본 · fga는 리허설-b1에서 컨트롤러가 대조해 둔 Windows 자산을 쓴다 — D13): ① `member: [user]`(or owner 뺌) 변이 → `model test` 실패 · 종료 코드 ② 문법 오류 변이 → validate 종료 코드 · JSON 없음 ③ 타입 오류 변이 → `is_valid:false` · 종료 코드(0이면 jq가 막는다 — 그래서 둘 다). 결과를 bn에 적는다. Windows 자산 `fga_0.9.0_windows_amd64.tar.gz` sha256 = `730a6e3aa1999fbd1d58aa5a59bfa9332285c6c597231c6cd8963c4c45f9be2c`(64자 — r0 고침 〔VA-5〕: r0는 `3a` 뒤 `a` 하나가 빠진 63자였다 · research r1-upstream.md:182 · 조사 사본 checksums.txt:32). 정적 시험 · 블록 하네스는 설계 · 코드의 고정 sha256이 모두 64자리 소문자 hex인지 단언한다.
- required check 지정은 운영자 몫(ci.yml:68–70 그대로).

### D10 로컬 리허설(Docker — 라이브 전에 위험을 줄인다 · 합성 값만)

- **누가**(r0 고침 — 〔VA-11〕): 리허설 전부(a · b1 · b2)는 **컨트롤러(Claude — Bash · Docker · 네트워크)** 몫이다. Codex 빌더는 `-s workspace-write`로 돌고, 그 샌드박스는 기본으로 네트워크를 끈다(추론 — 재지 않음) · Docker 데몬 접근도 보장되지 않는다. 그래서 이미지 pull · 자산 받기 · 컨테이너 실행을 빌더 조각에서 뺀다(D13 표 「네트워크 · Docker」 칸).
- 이미지(digest 고정 · 14일 숙성): 서버 = C-1 digest · `postgres:18`(컨트롤러가 그날 인덱스 digest를 재고 생성 ≥ 14일 전인 판을 고른다 — 기록) · 자체 CA · 서버 인증서는 Git Bash `openssl`로 스크래치에 만든다(SAN `pg-rh`).
- 발행 포트는 `-p 127.0.0.1:<port>:<port>` 꼴만 명령 상수로 둔다(모든 인터페이스 발행 0)(r0 고침 — 〔VB-11〕).
- 리허설-a(계약 커밋 ① 전):
  1. 네트워크 `t082-rh` · postgres(`ssl=on` · 인증서 마운트 · DB `openfga` · 사용자 `openfga_owner`(합성 비밀번호) · PG 15+ public 스키마 권한은 DB 소유자 = 사용자로 맞춤 — 라이브 CNPG `Database` owner와 같은 꼴).
  2. **VD-T082-gate**: 서버 `run`(`--read-only` · `--user 65532:65532` · `--cap-drop ALL` · `--security-opt no-new-privileges` · CA `/etc/pg/ca.crt` ro 마운트 · `OPENFGA_DATASTORE_URI=…sslmode=verify-full&sslrootcert=/etc/pg/ca.crt` · preshared = 합성 43자) 먼저 → gRPC health(또는 HTTP `/healthz`) = NOT_SERVING · 로그 「datastore requires migrations」 확인.
  3. **VD-T082-pg18 · VD-T082-tls · VD-T082-ro**: 같은 옵션으로 `migrate` 1회 → exit 0 · goose 리비전 6 · 006 `CREATE INDEX CONCURRENTLY` 통과 · 같은 명령 2회 → 변경 0 · 그 뒤 실행 중 서버가 10 s 안에 SERVING · 인증서 SAN 틀린 변이 → migrate 실패(verify-full이 실제로 검증한다는 음성 확인).
  3a. **VD-T082-log**(r0 고침 — 〔VB-11〕): 위 1–3과 실패 갈래 — 비밀번호 틀림 · DB 꺼짐(postgres `docker stop` 뒤 run · migrate) · SAN 틀림 · 2회차 migrate · 틀린 preshared로 보낸 요청(401) — 의 **모든 컨테이너 stdout/stderr**(`docker logs` 전문 · 서버 `log.level info` · json)에서 합성 비밀번호 · 합성 URI 전체 · 합성 preshared가 **0회**인지 바이트 검색으로 본다(마이그레이션 Job은 서버 env 전체를 받고(op helpers.go:208) 실패 Job은 로그와 함께 60 s 남는다(migration_controller.go:175–178) · T098 뒤 파드 로그는 외부 Loki로 간다). 하나라도 나오면 STOP(로그 수준 · 오류 처리를 정한다 — 계약 먼저).
- 리허설-b1(r0 고침 — 〔VB-7〕 · 조각 M2 **전** · 리허설-a 뒤 아무 때나 — 계약 글자를 쓰지 않으므로 커밋 ① 전후 무관 · r0 고침 2 〔N-2〕): 리허설-a의 서버(합성 preshared) 위에서 **fga v0.9.0 Windows 실물**(컨트롤러가 `fga_0.9.0_windows_amd64.tar.gz`를 받아 sha256 `730a6e3aa1999fbd1d58aa5a59bfa9332285c6c597231c6cd8963c4c45f9be2c` 대조 → 증거 디렉터리에 풂 · 푼 `fga.exe`의 SHA-256을 재서 블록 상수 `$fgaExeSha`와 bn에 적는다)으로 스크립트가 부를 명령을 하나씩 돌려 출력을 바이트 그대로 캡처한다: `fga version` · `store list --name`(0개 · 1개 · 같은 이름 2개) · `store create` · `model transform` · `model write` · `model list`(0개 · 1개) · `model get --format json` · 없는 store id의 `model list` · `model get` · 틀린 토큰(401) · 서버 꺼짐(연결 실패) — 각 exit · stdout · stderr. 캡처 = M2 픽스처(`captured/` · MANIFEST sha256)이자 VD-T082-3(판 출력 꼴 · `model test` · `validate` 종료 코드 — 변이 모델 셋)의 1차 측정.
- 리허설-b2(조각 M2 뒤):
  4. **VD-T082-2**: `openfga-stores.sh status` → `apply` → `apply`(2회차 `changes this run: 0`) · `status`의 `MODEL … same` · `PLAN create:0,write:0` · 블록 S0 · S1과 같은 허용 목록 env로 띄운다(env 키 실측 최소 — D8).
  5. **VD-T082-1**(= VD-T066-2 · dm:22–27): `POST /stores/<id>/write`(Bearer 합성 키) 같은 튜플 두 번 `on_duplicate: ignore` → 둘 다 200 · `authorization_model_id` 생략 → 최신 모델 사용 · 없는 store write → 400(코드 · 본문 기록) · 없는 store read → 200 여부. identity-admin `openfga.py`의 기대(t073:2312)와 다르면 STOP(컨트롤러 — UD-1 경로).
- 정리: 증거(로그 전문 · 캡처 · digest)를 남긴 **뒤** 컨테이너를 `docker stop`으로 멈춘다(멈춤은 삭제가 아니다 — r0 고침 〔VB-11〕) · 컨테이너 · 네트워크 · 볼륨 · 이미지는 지우지 않고 목록만 보고한다 — 지우기는 사용자 확인 뒤(T092 선례).
- 증거: 명령(합성 값 가림) · exit · 요약 줄 · 이미지 digest · 캡처 MANIFEST → `.superpowers/t082/evidence/rehearsal/`(gitignore) · 요지는 bn.

### D11 작업 흐름(모노레포 커밋 · gitops PR)

| 순 | 일 | 누가 | 산출 |
|---|---|---|---|
| 1 | 리허설-a(D10 1–3a) | 컨트롤러 M0(Docker · 네트워크 — r0 고침 〔VA-11〕) | VD-T082-gate · pg18 · tls · ro · log 결과 |
| 2 | 커밋 ① — 계약 A–F · quickstart:36 · bn 「## T082」(편차 다섯) · 설계 확정본 | 컨트롤러 | 대조기 PASS 뒤 |
| 2b | 리허설-b1(D10 — fga 실물 출력 캡처 · `$fgaExeSha` 측정) | 컨트롤러 M0′a(r0 고침 — 〔VB-7〕) | `captured/` · MANIFEST · VD-T082-3 1차 |
| 3 | 조각 M1–M4(시험 먼저 · D13) ∥ — M2는 2b 뒤 | 빌더 | 바뀐 파일 · 시험 증거 |
| 4 | 리허설-b2(D10 4–5) | 컨트롤러 M0′b | VD-T082-1 · 2 |
| 5 | 리뷰 → 고침 → 커밋 ② · push(`003-platform-foundation` — main 발행 아님) | 컨트롤러 | — |
| 6 | L1 R′ · W′1(아무 때나 — PR-1 머지 전) | 운영자 | — |
| 7 | PR-A #66 머지(12-18 10:00 KST 뒤 — T080 몫) | 운영자 | — |
| 8 | gitops 조각 G1 · G2(main 위 새 브랜치 — 컨트롤러가 worktree 준비) | 빌더 | PR-1 초안 |
| 9 | PR-1 열기 · CI · render-diff 코멘트 확인 | 컨트롤러 | — |
| 10 | L2 관문 → L3 머지 · V `deploy` | 운영자 · 컨트롤러 | — |
| 11 | L4 S0 → S1 → S0 `post` · L5 W′2 · R′ `post` · V `post` | 운영자 · 컨트롤러 | — |
| 12 | 커밋 ②-P2(G · H) · push → 조각 G3 → PR-2 | 컨트롤러 · 빌더 | — |
| 13 | L6 관문 승인 · 머지 · V `exempt` → L7 T078 · tick · 커밋 ③(bn 결과(VD-T082-* 포함) · 런북 기록 · tasks 체크박스 tick 하나 — VD 한 줄 없음 · r0 고침 〔VA-4〕) | 운영자 · 컨트롤러 | — |

### D12 라이브 절차(관찰과 변경을 섞지 않는다 · 변경마다 다시 관찰)

| L | 시점 | 하는 일 | 정지점(사람) | 합격 표지 |
|---|---|---|---|---|
| L1 | 커밋 ② 뒤 · PR-1 머지 전 | R′ `pre` → W′1 → R′ `pre` | root 토큰 · `seed` | `r1fga pre=PASS preshared=absent owner=ok env=sentinel4` → `w1fga=PASS …` → `…preshared=present(43)…` |
| L2 | PR-A 머지 뒤 · PR-1 CI 초록 | 관문: ① Q1 재질문 조건(index · 릴리스 · GHSA 다시 GET — 컨트롤러) ② cosign **두 이미지**(C-16 — 서버 `release.yaml@refs/tags/v1.23.0` · operator `operator.yml@refs/heads/main` + 워크플로 sha — 정확 identity · 운영자 · r0 고침 〔VB-9〕) ③ render-diff 코멘트 = `platform/openfga` 추가 9 · `platform/policies` 추가 1(+ 주석) · 그 밖 0 ④ L1 끝 줄 있음 | 머지 명령(사용자 「머지」) | 넷 모두 |
| L3 | L2 뒤 | PR-1 머지 → Argo wave 0(SA 둘 · Role · RB · operator Deployment · ES 둘 · NP는 platform-policies) → wave 1(`openfga`) → operator가 Job → migrate → Ready · V `deploy`(`JT_V1FGA_SINCE` = 머지 시각 — 지속 증거라 1시간 제약 없음 · C-26) | — | `v1fga deploy PASS` · VD-T082-op · VD-T082-argo · VD-T082-probe 결과 |
| L4 | L3 뒤 | 창 C port-forward → S0 `pre` → (사람이 계획 확인) → S1 → S0 `post`(r0 고침 — 〔VB-4〕) | root 토큰(S0 · S1 · S0 각각) · `apply`(S1) | `s0fga pre=PASS plan=…` → `s1fga=PASS apply1 changes=<n> apply2 changes=0 …` → `s0fga post=PASS plan=create:0,write:0 …` |
| L5 | L4 뒤 | W′2 → R′ `post` → V `post`(ESO ≤ 5분 · Reloader 롤아웃 — VD-L10) | root 토큰 · `write` | `w2fga=PASS 4/4 …` · `r1fga post gate=PASS n/n` · `v1fga post PASS` |
| L6 | 커밋 ②-P2 · PR-2 CI 초록 | 관문 승인(운영자 — Environment `production`) → 머지 → V `exempt` | 관문 승인 · 머지 | `v1fga exempt PASS` |
| L7 | L6 뒤 | T078 라이브 러너(identity.tests.ps1 — 에이전트) | — | fga 넷 = `[gate] T085`(렌더 대기) · 그 밖 줄 변화 0(추론 — 짝 하네스가 확정) |

- L3 순서 메모: PR-1은 `platform/policies`(NP) · `platform/openfga`를 함께 바꾸고, 두 Application은 같은 리비전을 각자 auto-sync한다(root의 wave는 Application CR 차례일 뿐 — 추론). NP가 operator보다 늦게 서면 operator의 Lease · API 호출이 재시도되다 붙는다(controller-runtime 재시도 — 추론) → V `deploy`는 Job · ConfigMap이 둘 다 없으면 WAIT(`JT_V1FGA_SINCE` 뒤 15분 넘으면 FAIL)로 본다(r0 고침 — 〔VB-8〕).
- 되돌리기: L3 실패 → 원인별(README §2 · §5) — ES SecretSyncedError(시드 누락) = 시드 → 수동 Sync · operator가 Job을 못 만듦(NP · RBAC — 좁힌 Role의 Forbidden 포함) = V가 Job · CM 없음으로 WAIT → 15분 넘으면 FAIL → operator 로그(agent-view `pods/log` 가능 여부는 L3에서 확인 · Forbidden이면 그 동사 · 이름을 계약 ② · C-27에 먼저 더한다) · Job이 파드를 못 만듦(PSA · 이미지 · 스케줄) = Job 생성 뒤 10분 FAIL(구조 필드 덤프) · 마이그레이션 실패 = 조건 `MigrationFailed=True` → Job 로그 · DB · CA 판정 → 고친 뒤 operator가 60 s마다 다시 돈다.
- 서버를 끄는 비상 수단: `kubectl -n identity scale deploy openfga --replicas=0`(운영자 — selfHeal이 1로 되돌리므로 Argo auto-sync 정지와 함께 · README §5).

### D13 Codex 빌더 인계(빌더 = Codex `gpt-6.2-astra` · reasoning `ultra` — AGENTS.md 규칙을 읽는 에이전트)

- **읽을 것(조각마다 그 조각에 필요한 절만 — 전체 spec · plan 금지)**: `AGENTS.md` · `.claude/rules/{infra,specs,docs}.md`(경로 라우팅 표 그대로 — gitops 조각은 `.claude/rules/infra.md`) · 이 설계의 해당 절 · 계약 A–H 블록(`r0-contract-first.md` §2 — 커밋 ① 뒤에는 계약 파일 실물) · 선례 파일(조각 표).
- **조각**

| 조각 | 저장소 | 파일(만든다 · 고친다) | 시험 먼저 순서 | 끝 조건 | 실행 명령 | 네트워크 · Docker · 플래그(r0 고침 — 〔VA-11〕) |
|---|---|---|---|---|---|---|
| M0 · M0′a · M0′b | 모노레포(스크래치만) | 증거 `.superpowers/t082/evidence/rehearsal/` · `captured/`(b1 → M2에 넘김) | — | D10 단계별 결과 · 이미지 digest · `$fgaExeSha` | `docker …`(D10 — 합성 값 · `-p 127.0.0.1:` 발행만) | **컨트롤러 몫**(Claude Bash — Docker · 이미지 pull · 자산 받기) · 빌더 0 |
| M1 | 모노레포 | `packages/authz/model.fga.yaml` · `.github/workflows/ci.yml`(job — `events-test` 뒤) · `tests/scripts/ci-authz-model.tests.ps1` · `tests/run-all.ps1`(**1b8**) | 정적 시험 → 빨강 → 모델 시험 · job → 초록 · 변이 모델 빨강 관찰(D9) | `pwsh -NoProfile -File tests/scripts/ci-authz-model.tests.ps1` = `N passed, 0 failed` · actionlint 0 · `events-compat.tests.ps1` 그대로 초록(st-1 · st-2) | 위 + `.superpowers/bin/actionlint.exe .github/workflows/ci.yml` | 네트워크 0 · Docker 0 — 빨강 관찰의 fga는 컨트롤러가 b1에서 대조해 둔 Windows 자산을 `--add-dir`로 준다(빌더는 받지 않는다) · `-s workspace-write` 그대로 |
| M2 | 모노레포 | `infra/bootstrap/openfga-stores.sh` · `tests/infra/openfga-stores.tests.ps1` · `tests/infra/fixtures/openfga-stores/{fake-fga.sh, captured/**}` · `tests/run-all.ps1`(**1o**) | 하네스 38 사례(b1 — s33 · s34 · 빌드 리뷰 R1 — s35–s38 더함) → 빨강(스크립트 없음) → 스크립트 → 초록(가짜 fga 응답 = b1 캡처 바이트 — 합성은 표에 적은 갈래만) | `… openfga-stores.tests.ps1` = `38 passed, 0 failed`(사례 수는 D7 표 s01–s38) | `pwsh -NoProfile -File tests/infra/openfga-stores.tests.ps1` | 네트워크 0 · Docker 0 · b1 뒤에 시작 |
| M3 | 모노레포 | `specs/003-platform-foundation/design/t082-blocks/{r1-fga-kv-judge.ps1, w1-fga-preshared-seed.ps1, s0-fga-status.ps1, s1-fga-apply.ps1, w2-fga-env-copies.ps1, v1-fga-observe.ps1, harness.ps1, README.md}`(r0 고침 — 〔VB-4〕) | 하네스 사례(D8) → 빨강 → 블록 → 초록 · 바이트 사본은 t080-blocks에서 | `harness.ps1` = `n/n` · 블록 공통 규약 정적 관문 PASS(S0 `apply` 0 · `$fgaExeSha` 64 hex) | `pwsh -NoProfile -File specs/003-platform-foundation/design/t082-blocks/harness.ps1` | 네트워크 0 · Docker 0(모의) |
| M4 | 모노레포 | `tests/platform/identity.tests.ps1`(:132) · `tests/scripts/identity-tests.tests.ps1`(C02 · C03 · C13 · S02) · `tests/platform/cluster.tests.ps1`(np-set-4 · 4b) · `docs/runbooks/bootstrap.md`(§3 T082) · `docs/runbooks/vault-unseal.md`(§US6 T082 절차 — 실행 기록 칸은 빈 자리) | 짝 하네스 사례 고침 → 빨강 → 러너 → 초록 | `pwsh -NoProfile -File tests/run-all.ps1` 초록 | run-all | 네트워크 0 · Docker 0 |
| G1 | gitops(컨트롤러가 준비한 worktree · PR-A 머지 뒤 main) | `tests/validate.sh`(검사 16(16.0–16.15) · 상수 · 기록값 · 허용 목록 행 · `POLICY_SETS` identity · 호출 줄 `check_16_openfga`) · `tests/validate.tests.sh`(`fga_case` · 함수 하네스) · `tests/fixtures/fga-render/**` · `tests/fixtures/positive/platform/policies/policies-common.yaml`(identity NP 한 장) · 5.2 · 16.14 · 16.15로 새로 FAIL하는 기존 픽스처 전수(`pol-*` 등 — 실행으로 · r0 고침 〔VA-3〕) · `tests/README.md` · `.github/workflows/validate.yml`(한도 40 · 주석) | G1 시작 때 전체 자기검사 한 번(기존 빨강 목록) → 사례(D5-4) → 빨강(검사 없음) → 구현 → 초록 · 전체 자기검사 초록 | `bash tests/validate.tests.sh` 전체 PASS(positive `+결과: PASS` · `-[FAIL]` 포함) · `bash tests/validate.sh` 저장소 루트 `결과: PASS` | `VALIDATE_TESTS_ONLY=fga- bash tests/validate.tests.sh`(반복 중) → 끝에 전체 한 번 | **네트워크 필요**(kubeconform 스키마 · 16.0 index · tgz · kh 렌더) — `codex exec … -c sandbox_workspace_write.network_access=true`(설정 키 이름은 추론 — 디스패치 전 Codex CLI 0.174.0 문서 · `--help`로 확인) · 지시문에 허용 호스트(openfga.github.io · github.com · objects.githubusercontent.com · raw.githubusercontent.com · 기존 vsh가 받는 스키마 호스트)와 「받은 URL · sha256 보고」를 적는다 |
| G2 | gitops | `platform/openfga/*`(D4-1–D4-4) · `platform/policies/{policies-common.yaml, README.md}`(D4-5) · `platform/policies/tests/*`(D4-8 · D4-9) · `platform/README.md` · `clusters/oci-k3s/apps/{README.md, platform-openfga.yaml}` | G1 초록 위에서 저장소 루트 validate | 저장소 루트 `bash tests/validate.sh` = `결과: PASS` · 렌더 sha = D4-6(`343bd2b1…2d04` — README 등 렌더 밖 파일만 더하면 같아야 한다 · 다르면 원인 보고) | 같음 | G1과 같음 |
| G3 | gitops(PR-2 — L5 뒤) | overlays 둘 · vsh 14.4 사본 · 픽스처 · `clusters/oci-k3s/projects/platform.yaml` | 14.4 사례 값 고침 → 빨강 → overlay → 초록 | 저장소 루트 PASS | 같음 | G1과 같음 |

- **금지(어기면 보고에 적는다)**: 커밋 · push · PR · `gh` · 머지 · 라이브(kubectl · vault · Argo · 클러스터 API) · 실제 비밀 · 토큰 만들기(합성 값은 형식만) · `cd`(절대 경로 · `git -C`) · 계약 · spec · plan · tasks · 이 설계 · T080 worktree · gitops 공유 클론 수정 · 삭제 명령 · Docker · 이미지 pull(리허설은 컨트롤러 몫 — r0 고침 〔VA-11〕) · 외부 네트워크(G 조각만 허용 = 위 칸의 호스트 · 고정 판 자산의 익명 GET — URL과 sha256을 보고에 적는다) · 한국어 · 역슬래시 파일을 셸 리다이렉트 · sed로 쓰기(Codex `apply_patch`만).
- **보고 꼴(반환 글 — 파일을 쓰지 않는다)**: 첫 줄 `조각 <id> — <시험> <n> passed · <m> failed` · 바뀐 파일 표(경로 · 줄 수 · sha256 앞 8) · 빨강 → 초록 증거(명령 · exit · 요약 줄 그대로) · VD 결과(해당 조각) · 설계와 다르게 한 것(이유 · 원문 근거) · 막힌 것 · 질문 · 규칙 위반(없으면 「0」).

---

## 3. VD(검증 후 결정 — 기본값 + 잴 방법)

| VD | 기본 가정 | 잴 곳 | 어긋나면 |
|---|---|---|---|
| VD-T082-ro | 서버 `run` · `migrate`가 읽기 전용 루트에서 돈다 | 리허설-a 3 | `readOnlyRootFilesystem`을 빼고 계약 A ③ · 편차 5를 먼저 고친다(커밋 ① 전) |
| VD-T082-pg18 | PG 18에서 migrate 001–006 통과(006 CONCURRENTLY 포함) | 리허설-a · L3 | 컨트롤러 판단(판 올림 · 업스트림 이슈) |
| VD-T082-tls | verify-full + `/etc/pg/ca.crt`가 migrate · run 둘 다에서 맞다 · SAN 틀리면 실패 | 리허설-a · L3 | url 꼴 · 마운트 재확인(R′ `owner=ok`) |
| VD-T082-gate | migrate 전 NOT_SERVING → 뒤 SERVING(재시작 없이) | 리허설-a · L3 | 게이팅 문장(§0-5 ③) 고침 |
| VD-T082-log | run · migrate(성공 · 실패 갈래 모두)의 컨테이너 출력에 합성 비밀번호 · URI · preshared 0회 | 리허설-a 3a | STOP → 로그 수준 · 오류 처리 결정(계약 먼저)(r0 고침 — 〔VB-11〕) |
| VD-T082-1 | `on_duplicate: ignore` 200 · 모델 id 생략 = 최신 · 없는 store write 400(= t073:2312) | 리허설-b2 | STOP → UD-1 경로(identity-admin 코드) |
| VD-T082-2 | 모델 정규화 비교가 같은 모델을 「같음」으로 본다 | 리허설-b2 · L4 | 정규화 필드를 원문으로 고침(D7) |
| VD-T082-3 | `fga version` 꼴 · `model list` 꼴 · validate/test 실패 종료 코드 | 리허설-b1(캡처 — 1차) · 빌더 로컬 빨강 관찰 · CI 빨강 | CI 판정 글자 고침(jq 이중 판정은 그대로) · `model test` 종료 코드 0이면 요약 줄 둘째 판정(D9 — 〔VB-14〕) |
| VD-T082-op | operator가 NP(operator 파드만) · **좁힌 Role(이름 넷 — C-27)**으로 Job · CM · Lease · Event를 만든다 — operator 로그 Forbidden 0 · Lease `openfga-operator-leader` 갱신 · CM 기록(r0 고침 — 〔VB-3〕) | L3 | Forbidden이면 그 동사 · 이름을 계약 ② · C-27에 먼저 더하고 값 PR · 그 밖 원인 갈래 = V(계약 · 정책 재검토 — 컨트롤러) |
| VD-T082-argo | operator가 만든 Job · CM은 Argo 비추적 자식(OutOfSync · prune 0) | L3 | 컨트롤러 판단(어노테이션 · 무시 규칙은 계약 먼저) |
| VD-T082-probe | kubelet gRPC 프로브 8081 · operator HTTP 8081이 default-deny 아래 통과(〔N4〕 — 선례는 jt-* HTTP) | L3 | 정책 행(계약 먼저) |
| VD-T082-sig | **두 이미지**(서버 · operator) cosign 서명 확인 PASS — 정확 identity(C-16)(r0 고침 — 〔VB-9〕) | L2 | STOP → 사용자 |
| VD-L10 | Reloader 첫 실소비자 롤아웃(identity-admin · openfga) | L5 | T046 기록과 대조 |
| VD-T082-a | authz-assert 새 id 넷 · 로그 ≤ 50줄 | G2(글자 셈) · T085(실행) | Job 로그 계약 고침 |

---

## 4. 문서 · 계약 · 규칙 보정 목록

### 4-1. 지금(T082 — 표식 「T082 보정 <날짜>」)

| 파일 | 커밋 | 무엇 |
|---|---|---|
| gr(A · B) · np(C · D) · dm(E · F) | ① | §4-2 블록 |
| `specs/003-platform-foundation/quickstart.md`:36 | ① | 「allow-kube-api 10」 → 「11(identity는 openfga-operator 파드만)」 |
| bn 「## T082」 | ① | 머리(사용자 결정 · 조사 · 설계) · 편차 다섯(§0-4 — 편차 2에 FR-045 · Role 아홉) |
| gr(G · H) | ②-P2 | §4-2 블록 |
| docs/runbooks/bootstrap.md · vault-unseal.md | ② · ③ | 절차(②) · 실행 기록(③) |

### 4-2. 계약 선적용 원문(기계 대조 블록 — `r0-contract-first.md` §2와 글자 같음)

- (r0 고침 — 블록 안에는 표지를 넣지 않는다 · 계약 글자가 된다) A: ⓪ 「⑬ · ⑭ · ⑮는 따로」 · ② Role 규칙 아홉 · 이름 넷(〔VB-3〕) · ③ Deployment spec · 파드 spec · 컨테이너 키 집합(〔VB-12〕) · ⑤ 라벨 꼴 `openfga-<판>` · 기록값 행(〔VA-8〕) · ⑬ `apps/*/base`(〔VA-1〕) · ⑭ 정책 spec 정확 · 노드:6443 배타 · 부분 트리(〔VB-1〕 · 〔VA-3〕) · 새 ⑮ 저장소 전체 배타(〔VB-2〕) / C: 「정책 spec · 노드:6443 배타 · 라벨 대조」(〔VB-1〕 ③) / E: 회전 구절 — 겹침 없는 교체 · 겹침 꼴은 T084가 이 줄을 먼저 고친다(〔VB-10〕). B · D · F · G · H 그대로.

```text
id: A
kind: contract
op: insert
file: specs/003-platform-foundation/contracts/gitops-repo.md
line: 284
base: HEAD
앞줄: "   - (T080 보정 2026-12-03) **`platform/authentik` 렌더(검사 15 AK)**:"
새줄:    - (T082 보정 <날짜①>) **`platform/openfga` 렌더(검사 16 FGA)**: OpenFGA 차트는 기본값이 PSA restricted · 최소 권한 · 비밀 분리와 어긋나고(replicaCount 3 · playground on · pullPolicy Always · securityContext `{}` · SA/Role/RoleBinding · helm test Pod · post 훅 Job + root 이미지 wait-for initContainer · `automountServiceAccountToken` 값 없음), 마이그레이션은 하위 차트 operator(`openfga-operator`)가 런타임 Job으로 돌린다 — 그 Job은 렌더에 없고 Deployment `openfga`의 파드 spec(이미지 · env · securityContext · 볼륨 · 마운트 · nodeSelector · SA)과 `openfga.dev/*` 어노테이션에서 만들어지므로 렌더의 Deployment가 Job의 계약이다(설계 `design/t082-design.md` §0-5 · D4-6 — 사용자 결정 2026-12-08 Q2 · Q3). 그래서 렌더 결과를 본다: ⓪ **fail-closed** — 렌더 실패(차트 가드 · schema 포함) · Deployment `openfga` · `openfga-operator`가 없거나 둘 이상 · yq 추출 실패 · 저장소 루트에서 이 렌더에 Deployment가 없음 · kustomization에 openfga 차트 항목이 있으면 그 판의 차트 tgz(그 repo `index.yaml`의 `urls`에서 `https://`로만 받는다 — 상대 URL은 repo URL 기준으로 푼다 · `https://`가 아니거나 받지 못하면 실패) sha256이 `tests/validate.sh`의 기록값(판 = sha256 — 판 올림 PR이 한 줄 더한다 · 값은 이 줄에 적지 않는다)과 같다. 부분 트리(픽스처)에서 Deployment가 없으면 대상 없음(⑬ · ⑭ · ⑮는 따로 본다) ① 렌더의 모든 Service는 `spec.type` = `ClusterIP`(또는 빈 값) · `externalIPs` · `loadBalancerIP` · `loadBalancerSourceRanges` · `externalTrafficPolicy` · `nodePort` 없음 · Service는 정확히 `openfga` 하나이고 포트 = 정확히 `grpc` 8081 → targetPort `grpc`와 `http` 8080 → targetPort `http` · selector = 정확히 {`app.kubernetes.io/name: openfga`, `app.kubernetes.io/instance: openfga`} — 포트 lint(이 절 「helm values의 포트 ↔ 정책 포트」)는 values에 addr 키를 두지 않아 대상이 없고(차트 기본 8080 · 8081) 이 ①이 렌더 포트로 대신 본다(8081은 kubelet gRPC 프로브 전용 — 매트릭스 행 없음) ② 권한: ServiceAccount = 정확히 `openfga`(`automountServiceAccountToken: false`)와 `openfga-operator`(automount 키 없음) · Role = 정확히 `openfga-operator` 하나이고 규칙은 정확히 아홉이다(apiGroups · resources · verbs 집합 그대로 · `resourceNames`는 아래 `[…]`로 적은 규칙에만 정확히 그 이름 · `nonResourceURLs` 없음 — 차트 규칙 여섯은 쓰기 동사에 이름 제한이 없어 kustomization `patches`가 JSON6902 `test`로 차트 규칙을 확인한 뒤 바꾼 결과다 · 이름은 operator가 Deployment 이름에서 정한다 · `create` · `list` · `watch`는 이름으로 좁힐 수 없다): `apps` `deployments` {get, list, watch} · `apps` `deployments/status` {patch} [`openfga`] · `batch` `jobs` {get, list, watch, create} · `batch` `jobs` {delete, patch} [`openfga-migrate`] · `""` `configmaps` {get, list, watch, create} · `""` `configmaps` {update} [`openfga-migration-status`] · `coordination.k8s.io` `leases` {create} · `coordination.k8s.io` `leases` {get, update} [`openfga-operator-leader`] · `""` `events` {create, patch} · RoleBinding = 정확히 `openfga-operator` 하나(roleRef Role `openfga-operator` · 주체 = 정확히 ServiceAccount `openfga-operator` ns `identity`) · ClusterRole · ClusterRoleBinding 0 · Deployment `openfga` = `serviceAccountName: openfga` · 파드 `automountServiceAccountToken: false` / Deployment `openfga-operator` = `serviceAccountName: openfga-operator` · automount 키 없음 · (저장소 전체 렌더) ns `identity`의 SA `openfga`는 어느 바인딩의 주체도 아니다 ③ 두 Deployment 파드 securityContext `runAsNonRoot: true` · `seccompProfile.type: RuntimeDefault`, 모든 컨테이너 `allowPrivilegeEscalation: false` · `capabilities.drop` = 정확히 [`ALL`] · `runAsNonRoot: true` · `readOnlyRootFilesystem: true` · `seccompProfile.type: RuntimeDefault` · `privileged` 아님 · `capabilities.add` 없음 · 파드 `hostNetwork` · `hostPID` · `hostIPC` 아님 · 컨테이너 `hostPort` 없음 · Deployment마다 컨테이너는 정확히 하나(`openfga` = `openfga` · `openfga-operator` = `operator`)이고 initContainers 없음(operator 모드 — 마이그레이션 initContainer · wait-for가 다시 생기면 실패) · `command` 없음 · `args` = 정확히 [`run`] / [`--leader-elect`, `--watch-namespace=identity`, `--metrics-bind-address=0`, `--backoff-limit=3`, `--active-deadline-seconds=0`, `--ttl-seconds-after-finished=300`] · `lifecycle` 없음 · 컨테이너 포트(이름 → containerPort)는 정확히 `openfga` = `grpc` 8081 · `http` 8080 · `profiler` 3001 · `playground` 3000(뒤 둘은 차트가 끈 채로도 선언한다 — 리슨 0) / `operator` = `healthz` 8081 · 프로브 처리기는 렌더 실측 꼴 그대로다(`openfga` = readiness · liveness `grpc` 포트 8081 · startup 없음 / `operator` = liveness `httpGet` `/healthz` · readiness `httpGet` `/readyz` — 키는 `path` · `port`뿐 · 포트 이름 `healthz` · startup 없음) — 지연 · 주기 · 임계 같은 시간 값은 묶지 않는다 · 키 집합은 렌더 실측 그대로다(그 밖 키가 생기면 실패 — operator는 파드 spec의 `imagePullSecrets` · `nodeSelector` · `tolerations` · `affinity`를 Job에 복사한다): Deployment `spec` = {`replicas`, `selector`, `template`} · 파드 spec = `openfga` {`automountServiceAccountToken`, `containers`, `nodeSelector`, `securityContext`, `serviceAccountName`, `volumes`} / `openfga-operator` {`containers`, `nodeSelector`, `securityContext`, `serviceAccountName`} · 컨테이너 = `openfga` {`args`, `env`, `image`, `imagePullPolicy`, `livenessProbe`, `name`, `ports`, `readinessProbe`, `resources`, `securityContext`, `volumeMounts`} / `operator` {`args`, `env`, `image`, `imagePullPolicy`, `livenessProbe`, `name`, `ports`, `readinessProbe`, `resources`, `securityContext`} ④ 비밀: 렌더의 kind Secret · ConfigMap 0(차트 datastore Secret — `datastore.uri` · `username` · `password` 값을 쓰면 생긴다) · 모든 컨테이너 `envFrom` 없음 · 컨테이너 env의 `valueFrom.secretKeyRef`는 정확히 둘이고 짝이 정해져 있다 — `OPENFGA_DATASTORE_URI` ← `openfga-datastore`/`uri` · `OPENFGA_AUTHN_PRESHARED_KEYS` ← `openfga-preshared`/`keys`(컨테이너 `openfga`에 한 번씩 · `optional` 키 없음 · 그 두 이름은 리터럴 `value`가 아니다) · ExternalSecret 내용은 정확히 다음 표다(비밀 아님 — 이름 → `target.name`: secretKey ← remoteRef.key · property): `openfga-datastore` → `openfga-datastore`: `uri` ← `platform/db/openfga/owner` · `url` / `openfga-preshared` → `openfga-preshared`: `keys` ← `platform/openfga/preshared` · `key` — 각 `data`는 정확히 한 항목 · 항목 키는 `secretKey` · `remoteRef`뿐 · `remoteRef` 키는 `key` · `property`뿐(property를 빼면 ESO가 kv 비밀 전체를 JSON으로 넣는다) · `dataFrom` · `target.template` 없음 · `target` 키는 `name` · `creationPolicy`(`Owner`)뿐 · store = `ClusterSecretStore` `vault-platform` · 리소스 wave `"0"` ⑤ image: 컨테이너 `openfga` = `openfga/openfga:<서버 판>@sha256:<64자리 소문자 hex>`(서버 판 = Deployment `openfga` 라벨 `app.kubernetes.io/version` · 그 Deployment 라벨 `helm.sh/chart` = `openfga-<차트 판>`이고 차트 판 = kustomization `helmCharts[].version`(openfga 항목이 있을 때)이며 그 차트 판의 tgz 기록값 행이 있다) · 컨테이너 `operator` = `ghcr.io/openfga/openfga-operator:<operator 판>@sha256:<64자리 소문자 hex>`(operator 판 = Deployment `openfga-operator` 라벨 `app.kubernetes.io/version` · 그 Deployment 라벨 `helm.sh/chart` = `openfga-operator-<하위 차트 판>` 꼴) · 두 digest는 `tests/validate.sh`의 기록값(판 = digest — 판 올림 PR이 한 줄 더한다 · 값은 이 줄에 적지 않는다)과 같다 · 두 컨테이너 `imagePullPolicy: IfNotPresent` ⑥ env: 컨테이너 `openfga`의 env 이름은 정확히 다음 스물하나이고 이름마다 한 번이다 — 리터럴은 값까지 그대로: `OPENFGA_DATASTORE_ENGINE=postgres` · `OPENFGA_DATASTORE_URI`(④) · `OPENFGA_DATASTORE_MAX_OPEN_CONNS=10` · `OPENFGA_DATASTORE_MAX_IDLE_CONNS=5` · `OPENFGA_DATASTORE_METRICS_ENABLED=false` · `OPENFGA_GRPC_ADDR=0.0.0.0:8081` · `OPENFGA_HTTP_ENABLED=true` · `OPENFGA_HTTP_ADDR=0.0.0.0:8080` · `OPENFGA_HTTP_CORS_ALLOWED_ORIGINS=*` · `OPENFGA_HTTP_CORS_ALLOWED_HEADERS=*` · `OPENFGA_AUTHN_METHOD=preshared` · `OPENFGA_AUTHN_PRESHARED_KEYS`(④) · `OPENFGA_PLAYGROUND_ENABLED=false` · `OPENFGA_PLAYGROUND_PORT=3000` · `OPENFGA_LOG_FORMAT=json` · `OPENFGA_LOG_LEVEL=info` · `OPENFGA_LOG_TIMESTAMP_FORMAT=Unix` · `OPENFGA_CHECK_QUERY_CACHE_ENABLED=true` · `OPENFGA_REQUEST_DURATION_DATASTORE_QUERY_COUNT_BUCKETS=50,200` · `OPENFGA_METRICS_ENABLED=false` · `OPENFGA_METRICS_ADDR=0.0.0.0:2112` — 그 밖 env 0(operator가 이 env를 마이그레이션 Job에 그대로 복사한다) · 컨테이너 `operator`의 env는 정확히 `POD_NAMESPACE`(`valueFrom.fieldRef.fieldPath: metadata.namespace`) 하나 ⑦ 두 Deployment `nodeSelector` = 정확히 {`role: platform`} · `affinity` · `tolerations` · `topologySpreadConstraints` 없음 ⑧ 어노테이션: Deployment `openfga` metadata.annotations 키는 정확히 `argocd.argoproj.io/sync-wave`(`"1"`) · `reloader.stakater.com/auto`(`"true"`) · `openfga.dev/migration-enabled`(`"true"`) · `openfga.dev/container-name`(`openfga`) · `openfga.dev/migration-trigger`(16자리 소문자 hex)이다 — 그 밖의 `openfga.dev/*`(마이그레이션 SA · 볼륨 · 마운트 · initContainer · sidecar · resources · timeout · labels · annotations — Job 파드 spec을 렌더 밖에서 바꾼다) 0 · 파드 템플릿 어노테이션은 정확히 `prometheus.io/scrape` · `prometheus.io/path` · `prometheus.io/port`(차트 고정 — 수집 행은 T098) · Deployment `openfga-operator`의 metadata · 파드 템플릿 어노테이션 없음 ⑨ 훅 0: 렌더 객체와 파드 템플릿의 어노테이션 키에 `helm.sh/hook` 접두 · `argocd.argoproj.io/hook` 0 · kind Job · CronJob · Pod 0 ⑩ 렌더 객체(group, kind, 네임스페이스, 이름)는 정확히 ServiceAccount `openfga` · `openfga-operator` · Role(`rbac.authorization.k8s.io`) `openfga-operator` · RoleBinding(`rbac.authorization.k8s.io`) `openfga-operator` · Service `openfga` · Deployment(`apps`) `openfga` · `openfga-operator` · ExternalSecret(`external-secrets.io`) `openfga-datastore` · `openfga-preshared`이다 — 네임스페이스는 Service `openfga` · Deployment `openfga`만 없거나 `identity`(차트가 쓰지 않는다 — Argo destination이 채운다)이고 나머지는 정확히 `identity`다(helmCharts `namespace`가 빠지면 operator 객체가 `default`가 된다) · 같은 객체는 한 번 · 그 밖 객체 0(차트 부가물 · `extraObjects` · 패치로 생긴 것 포함) ⑪ 두 Deployment `replicas` 1 · 컨테이너 `openfga` requests = cpu `50m` · memory `128Mi` · limits = memory `256Mi` · 컨테이너 `operator` requests = cpu `10m` · memory `64Mi` · limits = memory `128Mi` · CPU limit 없음(마이그레이션 Job은 `openfga` 값을 쓴다 — 바꾸면 이 줄을 먼저 고친다) ⑫ 파드 볼륨과 마운트는 정확히 다음뿐이다: Deployment `openfga` = 볼륨 `pg-ca`(Secret `pg-main-ca` — 키 `secretName`뿐) · 컨테이너 마운트 `pg-ca` → `/etc/pg`(읽기 전용 · `subPath` 없음) / Deployment `openfga-operator` = 볼륨 · 마운트 0 ⑬ (저장소 전체 렌더 · store 무관) ExternalSecret 키(`data[].remoteRef.key` · `dataFrom[].extract.key` · `dataFrom[].find.path`)에 빈 마디 · `.` · `..` 마디가 있으면 위치와 무관하게 실패하고, 키는 정규화한 뒤 비교한다 — `platform/openfga`(· 그 아래 경로)를 읽는 것은 `platform/openfga` 렌더에만, `platform/db/openfga/owner`를 읽는 것은 `platform/cnpg-databases` · `platform/openfga` 렌더에만, `dev/openfga` · `prod/openfga`(· 그 아래 경로)를 읽는 것은 `apps/*/base` · `apps/*/overlays/*` · `platform/policies/tests` 렌더에만 있다(data-model.md §8 소비자 열 · `apps/<pod>/base`도 따로 렌더된다 · `*`는 한 마디) · 이 경로들을 `dataFrom`(`extract`, 또는 경로가 없거나 이 경로의 접두인 `find`)으로 잡는 ExternalSecret 0 ⑭ (`platform/policies` 렌더 대조 — 그 렌더가 있으면 이 렌더가 없어도 돈다) ns `identity`의 NetworkPolicy `allow-kube-api`는 정확히 하나이고 spec은 정확히 다음이다: `podSelector`는 키 `matchLabels`뿐이며 그 값은 정확히 {`app.kubernetes.io/name: openfga-operator`, `app.kubernetes.io/instance: openfga`} · `policyTypes` = 정확히 [`Egress`] · `ingress` 없음 · `egress`는 규칙 하나이고 그 키는 `to` · `ports`뿐 · `to` = 정확히 ipBlock 하나(키 `cidr`뿐 · `except` 없음 · 값 = contracts/network-policy.md §정책 세트 `allow-kube-api` 행의 노드 A private IP/32 — 코드 사본은 `tests/validate.sh` 상수 하나) · `ports` = 정확히 [TCP 6443](`endPort` 없음) — 그리고 ns `identity`의 다른 NetworkPolicy에는 노드 A private IP의 6443에 닿는 egress 규칙(`ports`가 없거나 6443을 덮고(`endPort` 범위 포함), `to`가 없거나 그 주소를 담고 `except`로 빼지 않은 ipBlock을 가진 규칙)이 없다 · 이 렌더에 Deployment `openfga-operator`가 있으면 위 라벨 집합은 그 파드 템플릿 라벨과 정확히 같고 Deployment `openfga` 파드 라벨에는 들지 않는다(`app.kubernetes.io/name`이 다르다) — 없으면(부분 트리) 라벨 대조만 대상 없음이다 ⑮ (저장소 전체 렌더 · 대상 없음에서도 돈다) operator 계약의 뜻이 다른 디렉터리에서 깨지지 않는다: 주체에 ServiceAccount `openfga-operator`(ns `identity`)를 가진 RoleBinding · ClusterRoleBinding은 이 렌더의 RoleBinding `openfga-operator` 하나뿐이고 이름이 `openfga-operator`인 Role · RoleBinding · ServiceAccount는 이 렌더에만 있다 · 실효 target 이름(`spec.target.name`, 없으면 `metadata.name`)이 `openfga-datastore` · `openfga-preshared`인 ExternalSecret은 이 렌더의 둘뿐이고 그 이름의 kind Secret은 0이다(ns 무관) · `metadata.labels`에 `app.kubernetes.io/part-of: openfga`와 `app.kubernetes.io/component: authorization-controller`를 함께 가진 Deployment, 그리고 `metadata.annotations`에 `openfga.dev/` 접두 키를 가진 객체는 이 렌더의 Deployment `openfga` 하나뿐이다(operator는 그 라벨 · 어노테이션을 단 Deployment의 이미지 · env · SA로 Job을 만든다) · 파드 템플릿 라벨(Deployment · StatefulSet · DaemonSet · ReplicaSet · Job의 `spec.template` · CronJob의 `spec.jobTemplate.spec.template` · Pod의 `metadata`)에 ⑭의 선택자 라벨 둘을 함께 가진 워크로드는 이 렌더의 Deployment `openfga-operator` 하나뿐이다. 이 줄이 정본이고 `tests/validate.sh`의 `FGA_*` 상수가 사본이다(차트 tgz · 서버 이미지 · operator 이미지 digest의 기록값만 계약 밖 코드 기록이다 — 아래 허용 목록 문장 「차트 올림은 계약 변경이 아니다」).
```

```text
id: B
kind: contract
op: insert
file: specs/003-platform-foundation/contracts/gitops-repo.md
line: 310
base: A
앞줄: "     | `authentik` | `https://charts.goauthentik.io` |"
새줄:      | `openfga` | `https://openfga.github.io/helm-charts` | `platform/openfga`(T082 <날짜①> — HTTPS helm repo라 `oci://`를 붙이지 않는다 · 하위 차트 `openfga-operator`는 같은 tgz 안(`charts/openfga-operator/`)이라 따로 받지 않는다 — 행 없음 · 차트 불변식은 위 「(T082)」 줄) |
```

```text
id: C
kind: contract
op: replace
file: specs/003-platform-foundation/contracts/network-policy.md
line: 36
base: HEAD
지금: `reloader` · `cloudflared` (10) |
새것: `reloader` · `cloudflared` · `identity`(**`openfga-operator` 파드만** — `podSelector` = `app.kubernetes.io/name=openfga-operator` · `app.kubernetes.io/instance=openfga` · T082 보정 <날짜①>: OpenFGA 마이그레이션 operator(사용자 결정 2026-12-08 — `design/t082-design.md` §0-1 Q2)가 Deployment · Job · ConfigMap · Lease · Event API를 쓴다 · Authentik · OpenFGA 서버 · 마이그레이션 Job 파드는 이 정책에 들지 않는다 · 정책 spec · 노드:6443 배타 · 라벨 대조 = contracts/gitops-repo.md §validate.yml 4 「(T082)」 줄 ⑭) (11) |
```

```text
id: D
kind: contract
op: replace
file: specs/003-platform-foundation/contracts/network-policy.md
line: 128
base: C
지금: | 위 10 ns |
새것: | 위 11 ns(`identity`는 `openfga-operator` 파드만 — T082 보정 <날짜①>) |
```

```text
id: E
kind: contract
op: replace
file: specs/003-platform-foundation/data-model.md
line: 163
base: HEAD
지금: 생성 규칙 · 서버 기동 앞 게이트 · env 사본과의 방향(platform 값이 먼저)은 T082가 정한다(build-notes 「T070 결과」 인계 · T070 r6 마감)
새것: (T082 보정 <날짜①> — 이전 문구 「생성 규칙 · 서버 기동 앞 게이트 · env 사본과의 방향(platform 값이 먼저)은 T082가 정한다」) 생성 = 운영자 블록 W′1(`design/t082-blocks/`)이 CSPRNG 32바이트를 base64url(패딩 없음) 43자로 만들어 JSON stdin `vault kv put -cas=0`으로 한 번 쓴다 — 글자 `[A-Za-z0-9_-]` · 끝 줄바꿈 · 쉼표 없음(차트 Secret `keys`는 쉼표 목록이다 · contracts/identity-admin-api.md의 호출자 꼴도 함께 맞는다) · 값은 화면 · 파일 · argv · 클립보드에 내지 않는다 / 서버 기동 앞 게이트 = 블록 R′(`pre`)가 이 경로의 키 집합 {`key`} · 43자 꼴 · sentinel 아님을 본 뒤에만 gitops `platform/openfga` 배포 PR을 머지한다 / 방향 = platform 값이 먼저이고 env 사본 둘(`kv/{dev,prod}/openfga/preshared`)은 블록 W′2가 이 값을 블록 메모리에서 복사해 쓴다(쓴 뒤 판정 = 세 값의 SHA-256이 같다 — 블록 R′ `post`) · 회전은 셋을 함께 바꾼다 — 지금 꼴은 겹침 없는 교체(서버 · 호출자를 같은 창에서 바꾸고 짧은 끊김을 감수한다)이고, 서버 `keys` 쉼표 목록에 옛 · 새 키를 잠시 함께 두는 겹침 회전은 이 줄의 꼴(43자 · 쉼표 없음 · 세 값 같음)과 어긋나므로 그 꼴(원소마다 43자 · 빈 원소 0 · 회전 중 세 값 판정 예외)은 T084가 이 줄을 먼저 고쳐 정한다(절차는 런북 `secret-rotation.md`)
```

```text
id: F
kind: contract
op: replace
file: specs/003-platform-foundation/data-model.md
line: 180
base: E
지금: 회전 시 둘을 함께 바꾼다 |
새것: 회전 시 둘을 함께 바꾼다. (T082 보정 <날짜①>) US6 동안의 T044 sentinel(면제)은 T082 운영자 블록 W′2가 실값으로 바꾼다 — `store_id` = `infra/bootstrap/openfga-stores.sh`가 출력한 그 env store(`jt-dev` · `jt-prod`)의 id(ULID 26자 · 비밀 아님) · `key` = `kv/platform/openfga/preshared` 값 복사(블록 메모리) · `-cas=<현재 판>` · 되읽기 판정(store id 꼴 · 세 preshared 해시 같음 · sentinel 0) · 교체 뒤 두 overlay의 `JT_PLACEHOLDER_EXEMPT`에서 OpenFGA 둘을 거둔다(gitops 관문 PR — contracts/gitops-repo.md §validate.yml 3 ConfigMap 표를 먼저 고친다) · 검사 Job `authz-assert`(T085)는 `vault-dev`로 dev 두 경로를 읽는다 |
```

```text
id: G
kind: contract
op: replace
file: specs/003-platform-foundation/contracts/gitops-repo.md
line: 227
base: B
지금: | `JT_PLACEHOLDER_EXEMPT` | `AUTHENTIK_API_TOKEN,OPENFGA_STORE_ID,OPENFGA_PRESHARED_KEY` | 같음 |
새것: | `JT_PLACEHOLDER_EXEMPT` | `AUTHENTIK_API_TOKEN`(T082 보정 <날짜②> — OpenFGA 둘은 T082 블록 W′2의 실값 뒤 거둔다 · 이전 값 `AUTHENTIK_API_TOKEN,OPENFGA_STORE_ID,OPENFGA_PRESHARED_KEY`) | 같음 |
```

```text
id: H
kind: contract
op: replace
file: specs/003-platform-foundation/contracts/gitops-repo.md
line: 184
base: G
지금: (identity-admin = `AUTHENTIK_API_TOKEN,OPENFGA_STORE_ID,OPENFGA_PRESHARED_KEY`)
새것: (identity-admin = `AUTHENTIK_API_TOKEN` — T082 보정 <날짜②>: OpenFGA 둘은 블록 W′2의 실값 뒤 거둔다 · 이전 값 `AUTHENTIK_API_TOKEN,OPENFGA_STORE_ID,OPENFGA_PRESHARED_KEY`)
```

### 4-3. 나중(그 과제와 함께)

- T084 `secret-rotation.md`: preshared 셋 회전(지금 꼴 = 겹침 없는 교체 · 겹침 회전은 **계약 E를 먼저 고친 뒤** — 원소마다 43자 · 빈 원소 0 · 회전 중 세 값 판정 예외를 R′가 본다 · r0 고침 〔VB-10〕) · owner `password`+`url` · 블록의 root 토큰 → OIDC admin.
- T085: authz-assert 렌더 · ES `assert-authz-env` · checkQueryCache TTL 대기.
- T098: identity 2112 · operator metrics(켜면 정책 행 먼저) · `prometheus.io/*`.
- T106 · T114: 복원 뒤 `migration.trigger` 새 값 · store id 재정렬(R-5).
- T116: operator main 빌드 · Go 툴체인 판 올림(R-7) · Role 패치 `test` 값 재검토(C-27). (r0 고침 — 〔VB-9〕: 서버 이미지 서명 확인은 T116이 아니라 L2에서 한다 — C-16)
- T111: operator `jobs create`(R-1) — U-1 (가′) ValidatingAdmissionPolicy를 고르지 않으면 그 후보(r0 고침 — 〔VB-3〕).

---

## 5. 위험 · 인계

### 5-1. 위험(받아들인 위험 · 남는 위험)

| # | 위험 | 정도 | 통제 · 처리 |
|---|---|---|---|
| R-1 | **operator `jobs create` = identity의 모든 Secret · SA를 쓰는 파드를 만들 수 있다**(Kubernetes RBAC good practices 「Workload creation」 — https://kubernetes.io/docs/concepts/security/rbac-good-practices/) — 이미지 · 바이너리가 오염되면 Authentik `secret_key` · DB 자격 · preshared가 새어 나갈 수 있다(identity 외부 443 정책이 podSelector `{}`) · `configmaps create`(새 이름) · `leases create` · events도 이름으로 좁힐 수 없어 남는다 | 중 | U-1 명시 확인 · 두 이미지 digest 고정 · cosign 확인(C-16 — 두 이미지 · 정확 identity) · kube API는 operator 파드만(C-8 — 정책 spec 정확 · 배타) · Secret 직접 권한 0 · 쓰기 동사 이름 넷(C-27) · 저장소 전체 배타 ⑮(C-28) · metrics off · PSA restricted(만든 파드도 restricted) · Vault 감사 · (가′) VAP는 U-1 선택지 |
| R-2 | (r0 고침 — 〔VB-3〕) **차트 Role 그대로면** operator의 이름 없는 쓰기(`configmaps update` — Authentik 블루프린트 ConfigMap `ak-bp-core` · `ak-bp-providers` · `ak-bp-events` 변조 = IdP 설정 변경(worker가 `.yaml` 키를 적용 — Argo selfHeal보다 먼저 적용될 수 있다 · 추론) · `jobs delete/patch`(identity의 다른 Job) · `deployments/status patch`(Argo health 속임) · `leases update`)가 가능하다 → Role 패치로 이름 넷에 좁혔다(C-27). 남는 것 = cache 읽기(Deployment · ConfigMap · Job 전체 — 블루프린트 포함 · 비밀 아님) | 낮(패치 뒤) | C-27 · 계약 ② · 16.2 · VD-T082-op(Forbidden 0) · 받아들임(읽기) |
| R-3 | Reloader · ESO · Argo · operator Job이 Secret 값을 본다(D6) | 낮 | 기존 받아들인 위험(T080 R-1 꼴) |
| R-4 | 전역 preshared 하나가 dev · prod store를 모두 연다 — authz-assert(dev ES)가 쥔 키로 prod store도 쓸 수 있다(FR-044 「prod 자격 0」과 겹침) | 중 | ADR 0006:44 수용 위험 1 · T111 경계 · SP-2 `openfga-dev` 분리 |
| R-5 | DB 복원 · 재생성 때 ConfigMap `openfga-migration-status`의 기록과 실제 스키마가 어긋나면 operator가 마이그레이션을 다시 돌리지 않는다(op helpers.go:82–87 — ConfigMap만 본다) · store id도 어긋난다 | 중 | T106 · T114 런북: 복원 뒤 `migration.trigger` 새 값(값 PR) · store id 다시 · seed 다시 |
| R-6 | checkQueryCache = Check 최종 일관(TTL 10 s) | 낮 | T085 간격 · `HIGHER_CONSISTENCY` |
| R-7 | (r0 고침 — 〔VB-13〕: 판정 대기가 아니라 **받아들임**으로 정한다) operator 0.1.0 이미지는 golang 1.26.8 · k8s client 0.35.3로 빌드(11-03 — 그 뒤 main 빌드가 1.27.x로 올렸다) · 서버 v1.23.0 이미지의 Go 툴체인도 같은 급이다 — 두 바이너리의 Go 표준 라이브러리 취약점은 판정하지 않고 받아들인다. 노출면: operator = 8081 healthz(kubelet — 같은 노드) + API 서버로 나가는 TLS(operator 파드만) · metrics 0 / 서버 = 8080 · 8081(클러스터 안 — jt-dev · jt-prod · 프로브) · 공개 호스트 0(np:105) | 낮–중 | 판 올림은 완료 뒤(T116 — `govulncheck -mode=binary`는 그때 후보) · 재질문 조건: PR-1 머지 전 operator · 서버 · Go에 걸리는 공개 권고 |
| R-8 | CORS `*`(좁히지 않는다) | 낮 | 클러스터 내부 호출뿐 · 공개 호스트 없음(np:105) |
| R-9 | identity의 `allow-same-namespace` · `allow-egress-external-443`(podSelector `{}`)이 OpenFGA · operator · Job에도 적용 | 낮 | T080과 같은 ns 공유 nit · T111 |
| R-10 | 마이그레이션 실패가 계속되면 서버가 약 3분마다 재시작 · Argo Degraded(§0-5 ③) | 낮 | V가 원인 갈래 · README §2 |
| R-11 | validate job 시간(≈ 28분 30초 추정 — 사례 ≈ 175) | 낮 | C-12 40분 · 첫 CI 실측 |
| R-12 | (r0 고침 — 〔VB-9〕: r0의 「서버 이미지 서명 확인 수단 미정」은 틀렸다) 서버 이미지도 cosign keyless 서명이 있다(Docker Hub `sha256-2a1b….sig` · `.att` — 검증 B 실측). 남는 위험 = L2 확인 전까지는 서명을 검증하지 않은 digest다 | 낮 | L2에서 두 이미지를 정확 identity로 확인(C-16 · VD-T082-sig) — 실패 = STOP |
| R-13 | (r0 고침 — 〔VB-5〕 · 〔VB-6〕) 운영자 창에서 preshared(dev · prod store를 모두 여는 전역 키)를 받는 것은 `fga.exe` · bash · jq · 127.0.0.1 포트의 듣는 프로세스다 | 중 | 블록 결속(D8): fga.exe SHA-256 = 리허설-b1 기록값 · 절대 경로 · 포트 소유 = kubectl port-forward `svc/openfga` · 자식 env 허용 목록 · bash `--noprofile --norc` · 스크립트 env 위생(D7) |
| R-14 | (b1 — B1-9 · 리허설-a 실측) 서버 v1.23.0은 `log.level info`에서 모든 API 호출을 `grpc_req_complete` 줄로 남기며 `raw_request` · `raw_response` 본문을 싣는다 — 토큰은 0회(VD-T082-log 통과)지만 튜플을 쓰기 시작하면(T085 · identity-admin) `user:<sub>` · `tenant:<uuid>`가 파드 로그 → T098 뒤 Loki로 간다 | 중 | UD-10(Traefik 액세스 로그의 sub · sid)과 같은 부류 — T098 로그 정책 결정 때 함께 판단(레벨 · 필터 · 보존) · 계약 ⑥ `OPENFGA_LOG_LEVEL=info`는 지금 그대로(빠른 완성 — 받아들임 · 기록) |
| R-15 | (b1 — VD-T082-ro 경고) `readOnlyRootFilesystem: true`에서 서버가 `/tmp`에 소켓 디렉터리를 못 만들어 `mkdir /tmp/openfga-1-…: read-only file system` 경고를 내고 TCP로 우회한다(run · migrate 동작 · VD 통과) | 낮 | 받아들임 — 볼륨을 더하지 않는다(계약 ⑫ 볼륨 정확 집합 그대로) · L3에서 같은 경고 1줄이면 정상 · 다른 오류면 V가 잡는다 |

### 5-2. 인계

- T083: 모델이 store 둘에 있음(S) · `STORE` id = kv(W′2) · preshared 같음(R′ `post`) — seed 전제 충족 표지를 bn에 적는다.
- T085: Job 새 id 넷 글자(G2) · 렌더 포함 · VD-T082-a.
- T084: R-4 · preshared 회전(겹침 꼴이면 계약 E를 먼저 고친다 — 쉼표 목록이면 원소마다 43자 · 빈 원소 0을 R′가 본다 · r0 고침 〔VB-10〕) · 블록 root 토큰.
- T106 · T114: R-5.
- T111: R-1 · R-4 · R-9 · (U-1이 (가)면) VAP 후보.
- T116: R-7 · 기록값 판 올림 · Role 패치 `test` 값(C-27).

### 5-3. 시점별 사용자 질문(한 번에 하나)

| 시점 | 질문 | 조건 |
|---|---|---|
| 지금(r0 검증 · 고침 뒤) | U-1 명시 확인 — 실제 범위(jobs create · 패치 뒤 남는 create · 패치 전이면 블루프린트 CM 쓰기)와 선택지 (가) · (가′) VAP · (나) · (다)(r0 고침 — 〔VB-3〕) | 늘 |
| L2 전 | Q1 재질문 | 0.4.x · v1.23.x 새 패치 · GHSA(R-7 조건 포함) |
| L2 | VD-T082-sig 실패 | 두 이미지 중 하나라도 서명 확인 실패 때만 |
| 리허설-a | VD-T082-log 실패 | 로그에 합성 비밀이 나올 때만(로그 수준 · 오류 처리 — 계약 먼저) |
| 리허설-b | VD-T082-1 어긋남 → UD-1 | identity-admin 코드가 바뀌어야 할 때만 |
| U-1 = (나)일 때 | Q2 되돌림의 범위 확인 | D4 · D5 · 계약 C · D 다시 — 설계 r1 |
| U-1 = (가′)일 때 | VAP 범위 확인(클러스터 객체 둘 · AppProject · 계약 · 검사) | 설계 r1 |

---

## 정정 노트

(없음 — r0 · r0 고침은 제자리 고침 + 「(r0 고침 — 〔…〕)」 표지로 했다 — 과제가 닫힌 뒤의 정정만 이 절에 덧붙인다)

## 부록 A. 렌더 실측(차트 0.4.3 · D4-1–D4-3 · 2026-12-08 · r0 고침 — Role 패치 반영)

| # | group/kind | ns | 이름 | 비고 |
|---|---|---|---|---|
| 1 | ServiceAccount | identity | `openfga` | 순수 매니페스트 · automount false |
| 2 | ServiceAccount | identity | `openfga-operator` | 하위 차트 · automount 키 없음 |
| 3 | rbac/Role | identity | `openfga-operator` | 규칙 아홉(이름 넷 — patches 둘째 · C-27 · r0 렌더는 규칙 여섯 · 이름 0) |
| 4 | rbac/RoleBinding | identity | `openfga-operator` | 주체 SA `openfga-operator` ns identity |
| 5 | Service | — | `openfga` | ClusterIP · grpc 8081 · http 8080 |
| 6 | apps/Deployment | identity | `openfga-operator` | 이미지 `…openfga-operator:0.1.0@sha256:bb0c…fd78` · args 여섯 |
| 7 | apps/Deployment | — | `openfga` | 이미지 `openfga/openfga:v1.23.0@sha256:2a1b…cf02` · env 21 · 어노테이션 다섯 · trigger `3cfea86ea75a00cb` |
| 8 | external-secrets.io/ExternalSecret | identity | `openfga-datastore` | `uri` ← `platform/db/openfga/owner` · `url` |
| 9 | external-secrets.io/ExternalSecret | identity | `openfga-preshared` | `keys` ← `platform/openfga/preshared` · `key` |

렌더 sha256 `343bd2b14d85054c7998a81b418fd2ae0e3efd05087c61eb62c0d29b50c92d04`(10,762 B — r0 고침 · 두 번 렌더해 같음 · 스크래치 `t082/design/r1fix/out/r1-render.yaml` · `r1-render-2.yaml`). r0 렌더 `86d8131ed7754d475b133f7011099e9a394f8176275a528a47934cf4bdb35309`(10,443 B)는 r0 탐침 트리를 다시 렌더해 같음을 확인했다(`r1fix/out/base-rerender.yaml`) — 두 렌더의 차이는 Role `rules`뿐(`diff`: resourceNames 넷 · jobs · configmaps · leases 규칙 나뉨 · leases list/watch 빠짐). r0 평가기 `EVAL PASS`(r0 렌더). r1 평가기(`r1fix/scripts/fga-eval-r1.mjs`) — Role 패치 렌더 + identity 정책(PR-A `e1002c7` `platform/policies` 여덟 + D4-5 한 장 · 노드 주소는 PR-A vsh 상수에서 읽고 출력하지 않음) → `EVAL PASS`(16.1–16.12 · 16.14 정책 spec · 배타 · 라벨).

| r1 평가기 변이(r0 고침) | 바꾼 것 | 평가 |
|---|---|---|
| r0 렌더(패치 없음) | Role 규칙 여섯 · 이름 0 | 16.2 FAIL(규칙 집합) |
| `np-wide`(검증 B) | identity `allow-kube-api` 포트 6443 · 10250 · 22 + 0.0.0.0/0 규칙 | 16.14 FAIL(spec 정확 아님) |
| `np-ingress-all`(검증 B) | policyTypes Ingress + `ingress: [{}]` | 16.14 FAIL(spec 정확 아님) |
| `np-second` | 이름 다른 둘째 정책 · `podSelector: {}` → 노드 /32:6443 | 16.14 FAIL(배타 — 다른 정책이 노드:6443에 닿음) |
| `vpod`(검증 B 렌더) | 서버 파드 hostAliases · dnsPolicy None + dnsConfig · priorityClassName · imagePullSecrets · 컨테이너 stdin/tty | 16.3 FAIL × 2(파드 spec 키 · 컨테이너 키) + 16.2(그 렌더는 패치 전) |
| `v-rtest`(렌더) | patches 둘째 `test` 값에서 jobs verbs 하나 뺌 | 렌더 exit 1 · `Error: testing value /rules failed: test failed` → 16.0 |

- 정적 훑기(r0 고침 — 〔VA-1〕 · 〔VB-2〕 · ⑬ · ⑮는 저장소 전체라 렌더 하나로 못 본다 · vsh 실물 판정은 G1): gitops `origin/main`(`cb3ba13`)과 PR-A(`e1002c7`)를 `git grep`으로 — ⑬ kv 키(`key:` · `value:` · `path:` 줄의 `platform/openfga` · `platform/db/openfga` · `dev/openfga` · `prod/openfga`)를 가진 ES 자리 = `apps/identity-admin/base`(dev 둘) · `apps/identity-admin/overlays/prod`(prod 둘 — JSON6902 `value:`) · `platform/cnpg-databases`(owner 둘) · `platform/policies/tests`(dev 둘 — 지금 렌더 밖 · T085) · `tests/fixtures/positive/apps/identity-admin/{base,overlays/prod}` — 모두 고친 소비자 목록 안이다(`clusters/oci-k3s/apps/platform-openfga.yaml`의 `path: platform/openfga`는 Application 경로라 ES가 아니다) · `dataFrom` + openfga 0 / ⑮ 이름 · 키(`openfga-operator` · `openfga-preshared` · `openfga-datastore` · `openfga.dev/` · `authorization-controller`)의 쓰임 0(vsh · vts · 문서 제외) — 두 트리 모두 같음. r0 판 ⑬(`apps/*/overlays/*`만)은 `apps/identity-admin/base`를 FAIL로 만들었다(검증 A VA-1 — 저장소 루트 · PR-A positive 픽스처).

| 변이(스크래치 `t082/design/variants/`) | 바꾼 것 | 렌더 | 평가 |
|---|---|---|---|
| v-nons | `helmCharts[].namespace` 뺌 | exit 0 | 16.10 × 2(operator SA · Deployment ns `default`) · 16.2(RB 주체 ns `default`) |
| vA | `openfga-operator.enabled: false` | exit 0 · sha `04726b84…` | 22 FAIL(훅 Job · wait-for initContainer · 옛 RBAC 없음 → operator 객체 0 · 16.3 · 16.9 · 16.10 …) |
| vB | `playground.enabled: true` + `migrate.extraVolumes` | exit 0 · sha `277f3f8e…` | 16.1(playground 포트) · 16.6 · 16.8(`openfga.dev/migration-volumes`) |
| vC | `serviceAccount.create: true` | exit 0 · sha `9477ad55…` | 16.10 × 2(SA `openfga` 둘 — 하나는 ns 없음) |

## 부록 B. 계약 대조 결과(스크래치 대조기 `t082/design/scripts/cf-verify-t082.mjs` — `r0-contract-first.md` §4와 같은 결과)

- 2026-12-08 · 두 꼴(자리표시 그대로 · 시험 날짜 2026-12-09 / 2026-12-20) 모두 `RESULT PASS`(FAIL 0) — 블록 여덟 · 사슬 셋(gr A>B>G>H · np C>D · dm E>F) 모두 되돌림 = HEAD · 블록 원문 줄 모두 이 문서 §4-2에 글자 그대로 있음 · HEAD sha256 gr `56536e16…6b04d` · np `eacebbfd…37394` · dm `c6f3469b…47352`(작업 트리 = HEAD). 줄별 표 = `r0-contract-first.md` §4-1.
- **r0 고침 뒤(2026-12-08)**: 블록 A · C · E를 고친 뒤 같은 대조기 × 두 꼴 → `RESULT PASS`(A 새 줄 11,740 / 11,745 · C 줄 649 / 654 · E 줄 1,050 / 1,055 · 사슬 셋 되돌림 = HEAD · 출력 스크래치 `t082/design/r1fix/cf-{literal,dated}.log`) + 검증 A의 독립 대조기 `cf-check-A.mjs` × 두 꼴 → `RESULT PASS fails=0`(`r1fix/cf-checkA-*.log`). HEAD `3d6cb35` 그대로 · 세 파일 작업 트리 = HEAD. bn 편차 블록은 이 문서 §0-4와 `r0-contract-first.md` 부록이 글자 같다(node 대조).

## 부록 C. 규칙 기록

- 쓴 것: `.superpowers/t082/design/{design-r0.md, r0-contract-first.md, r0-questions.md}` · 스크래치 `t082/design/` 아래(내려받기 `dl-op/` · `dl-reg/` · `dl-srv2/` · 탐침 `probe/` · `variants/` · `gitops-probe/` · `out/` · 평가기 · 대조기 `scripts/`).
- 저장소 · 계약 · spec · plan · tasks · gitops 공유 클론 · T080 worktree 수정 0(gitops는 `git -C … show origin/main` · `ls-tree` · `log`만 — checkout · fetch 0). 라이브 · gh · Vault · kubectl 0. 삭제 명령 0. `cd` 0.
- 실행: 렌더 탐침(kustomize · helm)과 평가기 · 대조기(node — 스크래치 스크립트) · gitops PR-A `tests/validate.sh` **사본**(스크래치 · 허용 목록 행과 `POLICY_SETS` identity만 Edit으로 더함)을 스크래치 부분 트리에 돌림(R3 선례와 같은 해석 — 내려받은 것이 아니다).
- **위반 2건(경미 · 둘 다 스크래치 · 저장소 0)**: ① 변이 `v-nons`를 만들 때 스크래치 사본 kustomization(한국어 주석 포함)에 `sed -i`를 한 번 썼다(규칙: 한국어 파일은 Write/Edit로만) — 렌더 결과는 의도대로(namespace 줄만 빠짐 — 렌더로 확인) · 그 뒤 변이는 yq 출력으로 새 파일을 만들었다. ② 위생 검사 스크립트 `t082/design/scripts/hygiene.mjs`(역슬래시 든 정규식)를 Bash 따옴표 heredoc으로 썼다(규칙: 역슬래시 파일은 Write/Edit로만) — 따옴표 heredoc이라 해석은 없었고 결과는 Write로 쓴 대조기의 같은 판정과 맞았다.
- 도구: helm은 `.superpowers/bin`에 없어 조사 단계의 스크래치 사본(helm v4.3.0 — `t082/research/bin/`)을 썼다(반박 검증 선례와 같음). kustomize · yq는 `.superpowers/bin`.
- 네트워크(익명 GET만 · 토큰 · 이름 전송 0 · GHCR 익명 pull 토큰은 그 요청에만 썼다 — 값 출력 · 저장 0): `https://api.github.com/repos/openfga/helm-charts/{tags,releases,git/trees/openfga-operator-0.1.0,git/trees/openfga-0.4.3,commits?path=operator,security-advisories,attestations/sha256:bb0c5c12c9c70e1c030d7830a492f5dc13d44f6042340b397c7ea589c5b4fd78}` · `https://raw.githubusercontent.com/openfga/helm-charts/{openfga-operator-0.1.0,openfga-0.4.3}/operator/{Dockerfile,README.md,cmd/main.go,internal/controller/helpers.go,internal/controller/migration_controller.go,go.mod,Makefile,tests/README.md,tests/values-happy-path.yaml}` · `https://ghcr.io/token?scope=repository:openfga/openfga-operator:pull` · `https://ghcr.io/v2/openfga/openfga-operator/{manifests/0.1.0,manifests/0.1.0-26010b5,manifests/latest,tags/list,manifests/sha256:8c81ec3d…,blobs/sha256:8c346349…}` · `https://raw.githubusercontent.com/openfga/openfga/v1.23.0/{pkg/storage/sqlcommon/sqlcommon.go,pkg/server/server.go,internal/build/build.go}` · `https://api.github.com/advisories?ecosystem=go&affects=github.com/openfga/helm-charts/operator` · `…&affects=github.com/openfga/openfga@1.23.0` · `https://api.github.com/repos/openfga/openfga/security-advisories` · `https://api.github.com/repos/openfga/{openfga,cli}/releases` · `https://openfga.github.io/helm-charts/index.yaml`.
- 이 문서에는 비밀 · 토큰 꼴 · 로컬 절대 경로 · 사설 IP를 넣지 않았다(노드 주소 = `<노드 A private IP>` · 예시 IP = RFC 5737).
- **r0 고침 기록(2026-12-08 · 고침 작성자)**: 쓴 것 = 이 문서 · `r0-contract-first.md` · `r0-questions.md`(Edit만) · 스크래치 `t082/design/r1fix/`(탐침 사본 `probe-r1/` · 변이 `v-rtest/` · 렌더 `out/` · identity 정책 사본 `np/` · r1 평가기 `scripts/fga-eval-r1.mjs`(Write) · 대조기 출력 · 헬름 홈). 저장소 추적 파일 · 계약 · spec · plan · tasks · gitops 공유 클론(`git -C … show/grep/ls-tree/rev-parse origin/main`만) · T080 worktree(`git -C … show/grep/ls-tree HEAD`만) 수정 0. 라이브 · gh · Vault · kubectl 0. 네트워크 0(렌더는 닫힌 포트 프록시 · 새 내려받기 0). 삭제 명령 0 · `cd` 0. 실행 = kustomize(`.superpowers/bin`) · helm(조사 스크래치 사본 v4.3.0) · yq · node(대조기 둘 · 평가기 · 펜스 대조 — 모두 설계 · 검증 단계가 쓴 스크래치 스크립트) · 노드 주소 상수는 PR-A vsh에서 env로만 읽고 출력 · 저장하지 않았다.
