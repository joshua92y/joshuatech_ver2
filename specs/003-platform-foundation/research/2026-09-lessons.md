# 003-platform-foundation — 학습 노트 소재(단계별 실측 · 기각 대안 · 검증 방법)

> T119 산출물 — `/finish`가 `content/study/003-platform-foundation.mdx`로 증류할 입력. 파일 이름의 `2026-09`는 tasks.md T119가 고정했고 실제 범위는 2026-09-02 ~ 2026-12-16(정리 시점 tick 96/119)이다.
> 출처: 저장소 루트 기준 경로(`#L` = 줄 앵커) · 모노레포 커밋 해시 · `gitops PR #n` / `gitops <해시>`(별도 저장소 platform-gitops). 경로 없이 `#L…`만 적은 앵커는 모두 `specs/003-platform-foundation/design/build-notes.md`의 줄이다. `content/tmp/003-t<NNN>/` 로그는 `/finish`가 노트 커밋에서 지우므로 그 뒤에는 git 이력에서 찾는다.
> 앵커 기준: 모든 `#L` 앵커는 커밋 `c0a3810` 기준이다. build-notes는 덧붙이기만 하는 파일이 아니다 — 진행 중인 절 안에 줄을 끼우거나 바꾼다(줄을 바꾸거나 지운 커밋 21개. 예: `06145d4`가 「병렬 저장소 과제」 절의 1줄을 5줄로 바꿔 그 아래 줄이 4줄씩 밀렸다). 그래서 L78 뒤의 build-notes 앵커에는 절 제목(「…」)을 함께 적었고, 머리 절 「SP-1 build 컨트롤러 노트 (이월 항목·리뷰 Minor)」(L1–L77)의 줄은 줄 첫머리 꼬리표(`[T003 관찰]` 등)로 찾는다. 줄이 어긋나면 `git show c0a3810:specs/003-platform-foundation/design/build-notes.md`로 열거나 절 제목으로 다시 찾는다.
> 공개 기준: 비밀 · 토큰 · 내부 호스트 · IP · 리소스 식별자 · 개인 정보는 옮기지 않았다(원문에 있으면 일반 명사로). 끝나지 않은 일은 결과를 쓰지 않고 「진행 중」으로만 적었다.

## 0. 관통 주제(노트 「배운 개념」 뼈대 후보)

1. **초록불이 거짓말하는 조건 — 관측 도구가 대상과 다른 경로를 볼 때**(build-notes가 지정한 노트 1순위 주제, 「★ 학습 노트 핵심 주제」 `specs/003-platform-foundation/design/build-notes.md#L143-L153`): CNAME을 따라가지 않는 조회 도구(T042) · kubelet 프로브 LOCAL 예외 아래 침묵한 webhook 실패(T042 VD-W) · 302 ≠ Ingress(T032) · 예외로 한 번도 돌지 않은 보호 검사(T049) · PR 첫 30커밋만 보던 gitleaks 액션(T049) · 틀린 명령 꼴을 받아 준 가짜 CLI(T097) · 「없음」과 「0」(T096) · 다른 cgroup의 페이지 캐시 덕에 건강해 보인 파드(T048).
2. **빈 목록은 증거가 아니다**: 양성 하한(T031) · 거부 종료 코드 화이트리스트(T032) · 빈 집합 = 미충족(T034) · 던지는/관대한 스텁(T088 · T089) · 「부재 = 영원한 SKIP」 대신 소유 과제 게이트(T049).
3. **시험 먼저 = 계약 일관성 검사**: 계약 모순(T031) · DLQ 이름(T061) · 계약 빈칸(T066 · T073) · 「올바른 이유의 빨강」 — 실패 사유가 소유 과제를 가리키는지까지(T050 · T051 · T078 · T087 · T096).
4. **판별력은 변이로 증명**: 검사별 부정 픽스처(T033) · `kubectl` shim 변이(T031–T034) · 저장소 밖 일회용 참조 구현 + 변이(T062–T066) · 「탐침은 생성기가 만드는 꼴만 증명한다」(T071) · 「반복은 증명이 아니다」(CI E12).
5. **fail-closed · stuck-closed · fail-open**: 아직 없는 의존을 요구하는 게이트(T036) · 검증 실패에도 실행된 소거(T044) · 인증까지 막은 `-@all`(T057) · 위험 env 기동 거부(T071) · null fail-open(T082).
6. **운영자 블록 = 사람이 붙여 넣는 코드**: 판정과 변경 분리 · 사람 행동마다 정지 · 되읽기 해시 · 조건부 소거(T040 · T044 · T056 · T098) · 절대 경로 · kubeconfig 명시(T048 · T056) · 모의 하네스로 시나리오 · 변이 계수(T056 · T057 · T075 · T080).
7. **문서보다 소스**: SUC `status.applying`(T037) · Traefik 인증서 선택(T038) · Strimzi 문서 vs 코드(T055) · Argo 재시도 창(T056) · Dragonfly 인증 ACL(T057) · Yarn `yarnPath`(T067) · OpenTelemetry propagator(T071) · zod union(T090).
8. **외부 서비스는 첫 라이브 실행으로 판정(VD)**: §12 표 + GitHub App vs OAuth App(T039) · 서비스 토큰 형식(T075) · OCI CLI 명령 꼴(T097) · 사용량 데이터 소스(T096).
9. **GitOps에서는 머지가 곧 적용**: 정책 PR은 머지 전 실측(T045) · 4단계 PR(T041) · hook은 전체 sync에서만(T054) · 도구와 다르게 읽는 검사기(T047 · T075) · 관문은 등록해야 관문(T047 · T049) · 게이트 job에서 도는 PR 코드(T067).
10. **에이전트와 일하는 규율**: 끊긴 작업은 해시 · diff로 재개(T048 · T086) · 빌더는 커밋하지 않음(T043) · 빌더별 worktree(T040) · 하네스 자식의 홈 · env 격리(T103 · T098) · 리뷰 실패를 「반박」이 아닌 「미검증」으로(T040).

## 0-1. 숫자로 보는 SP-1(「결과와 검증」 후보)

| 측정 | 값(날짜) | 근거 |
|---|---|---|
| DNS-01 staging 정체(죽은 CNAME) | 107분(2026-09-09) | 「T042 staging/prod 발급」 › 「사건」 `specs/003-platform-foundation/design/build-notes.md#L131` |
| Vault auto-unseal 드릴 | pod 삭제 → 8초에 Ready(2026-09-17) | `content/tmp/003-t044/2026-09-17.md` |
| Reloader scoped 모드 | Secret 1회 변경 → 6초 안에 롤아웃 정확히 1회(2026-09-28) | `content/tmp/003-t046/2026-09-28.md` |
| control plane 측정 재부팅 | 전 Application Healthy 75–78초 · 전부 재조정 6분 9초(2026-10-02) | `content/tmp/003-t048/2026-10-02.md` |
| 전체 이력 gitleaks | 기대 375 = 검사 375커밋 · 누출 0 · 8초(2026-10-07) | `specs/003-platform-foundation/research/2026-10-06-e2e-us2-t049.md#L40` |
| 첫 상태 있는 DB | operation 69초 · 첫 백업 3초(2026-10-13) | `content/tmp/003-t053/2026-10-13.md` |
| Kafka 왕복 | 벽시계 3초 · 메시지 지연 304 ms(2026-11-02) | `content/tmp/003-t059/2026-11-02.md` |
| dev bump 봇 PR | 생성 93초 뒤 사람 행동 0으로 자동 머지(2026-11-17) | `content/tmp/003-t074/2026-11-17.md` |
| identity-admin 첫 배포 | dev 약 78초 · prod 약 43초에 Synced/Healthy(2026-11-19 ~ 20) | `content/tmp/003-t075/2026-11-20.md` |
| 웹 서버 번들(gzip) | 1,031,825 B(예산 2.5 MiB의 39 %) → 1,088,132 B(41.5 %)(12-01 → 12-03) | `content/tmp/003-t091/2026-12-01.md`, `content/tmp/003-t092/2026-12-03.md` |
| 노드 메모리 · 비용 | A 5.51 GiB(≤ 9) · B 2.96 GiB(≤ 8) · 당월 Compute 0 SGD(≤ 3)(2026-12-14) | `content/tmp/003-t097/2026-12-14.md` |
| 와일드카드 인증서 | 첫 prod 발급 → 자동 갱신 revision 3 확인(2026-12-03) | 「T042 staging/prod 발급」 › 「최종 결과」 `specs/003-platform-foundation/design/build-notes.md#L200`, 「T078 라이브 관찰 · tick」 `#L6114` |

## 1. Phase 1–2 — Setup · Foundational (T001–T015, 2026-09-02 ~ 09-04)

학습 로그 이전 구간이라 근거는 build-notes 머리의 이월 항목과 커밋이다.

- **실측**
  - 기존 인스턴스 · 네트워크를 `import {}`로 가져와 apply `12/0/0/0` · plan 차이 0(09-03, `7ddb768`).
  - 존 SSL `Flexible` 522 → `Full (strict)` 200(09-03, `2f78976`). Cloudflare 스택 첫 apply import 1 · add 38 · change 1, VD-3 옵션 A(`5650450`, `1fd9a75`).
  - GitHub ruleset을 API로 만들면 서버가 `require_extra_approval_for_unattributed_changes: true`를 넣는다(09-02, `specs/003-platform-foundation/design/build-notes.md#L15`).
  - 인스턴스 SSH 키 메타데이터와 `user_data`는 launch 뒤 불변 → 재이미지마다 옛 키가 첫 부팅에 재주입된다(`#L27`, `#L46`). 종량제 계정이라 블록 스토리지 무료 한도 미적용(사용 94 GB, `#L45`).
- **기각**: 「v1 GitHub Secrets 지금 삭제」 → T105로 이월(위험은 원천 토큰 revoke로 해소 · 삭제는 되돌릴 수 없음, 사용자 결정 09-04, `#L28`) · `assign_public_ip` `ignore_changes`를 컷오버 임시 방어로 보는 해석 → 영구 가드(provider 8.29.0은 이 필드 변경 시 reserved IP까지 지운다, `#L22`).
- **검증**: `tofu plan -detailed-exitcode` + `tofu show -json` 단언 32개를 RED로 먼저(`071ae43`). 정책 문장 단언이 문자열 존재만 봐서 `!=` 문장도 PASS → `=` 꼴 요구(`#L33`, `b020add`).
- **사고 → 규칙**: authorized_keys는 「추가 → 새 키 검증 → 옛 키 제거」, `cloud-init clean` 금지(`#L46`, `6899fee`) · 하네스가 운영자 자격으로 plan을 도는 회색 지대(`#L20`, `#L59`) — 자격 경계는 시험 하네스에도 적용된다.

## 2. US1 — 아키텍처 결정 문서화 (T016–T030, 2026-09-02)

- MADR · memory 검사를 RED로 먼저 세운 뒤 ADR 9편 · memory 2편 작성. E2E: `adr-madr` 64/0 · `memory-docs` 12/0 · 모든 ADR Considered Options ≥ 3 · Decision Outcome ↔ 설계 결정 모순 0(`specs/003-platform-foundation/research/2026-09-02-e2e-us1-t030.md#L5-L10`, `e7f5efa`). 새 시험 없이 기존 하네스 + 표본 3건 대조로 갈음.
- 기각 대안의 정본은 `docs/decisions/0002`–`0010`의 Considered Options(예: SSH push · `:latest` / Cloudflare-native · 전부 K3s / Astro · SvelteKit / Better Auth · Clerk / Neon · Supabase / Redpanda · Debezium / OpenSearch / Sealed Secrets · SOPS · OpenBao).
- 관찰: spec §8이 D15를 ADR 0002에 귀속하지만 본문에 문구 없음 — accepted ADR은 고치지 않으므로 report Next(`specs/003-platform-foundation/design/build-notes.md#L43`).

## 3. US9 — 에이전트 계층 (T108–T113, 2026-09-02)

- 정적 하네스 72 단언을 먼저 세우고 규칙 5 · 빌더 3 · `k8s-security` 경계 작성(`8277b1f`). tester 1차 PARTIAL: `apps/web/**`이 web · django-pod 규칙에 동시 매칭. 런타임 프로브로 **부정 glob(`!…`) 미지원** 확정 → django-pod glob을 Django 파일 형상 4개로 한정(`f8fe804`) → 19경로 PASS(`specs/003-platform-foundation/research/2026-09-02-e2e-us9-t113.md#L7-L24`).
- 규칙: 경로 규칙의 제외는 산문이 아니라 포함 glob으로만 · 회귀 트리거(웹 트리에 `.py` · `Dockerfile`) 기록(`specs/003-platform-foundation/design/build-notes.md#L42`).

## 4. US2 — 클러스터 · GitOps · 인그레스 · 시크릿 (T031–T049, 2026-09-04 ~ 10-07)

### 4.1 시험 먼저(T031–T034)
- **자격이 단언의 모양을 정한다**: `agent-view`에는 Secret get · exec가 없다 → Vault seal은 `exec` 대신 `port-forward` + `/v1/sys/seal-status`, CA 미러의 개인키 부재는 Secret 대신 ExternalSecret spec으로 단언, ns 안 출발 프로브는 상주 Job 로그 · 정책 정적 단언 · 운영자 수동 1회로 분할(자격 확대 기각). 단언 48(`content/tmp/003-t031/2026-09-04.md`, `496b1ca`).
- **SKIP 게이트 ≠ 공허 PASS**: `SKIP <id>: until T0xx`로 명시 · 「규칙 0개라 만족」 · 「목록이 비어 평문 0」 두 공허 PASS를 양성 하한으로 차단(`a89e3e4`). 테스트를 먼저 쓰자 계약 모순(공개 리졸버 443은 매트릭스상 성공해야 함)이 드러나 사용자 결정으로 프로브 교체(`specs/003-platform-foundation/design/build-notes.md#L49-L50`).
- 302는 Access 엣지가 먼저 주므로 Ingress 존재를 따로 단언 · 직접 접속 「거부」는 curl 종료 코드 7 · 28 · 35 · 52 · 55 · 56만 인정(`content/tmp/003-t032/2026-09-04.md`). 재부팅 복구는 refresh 시각의 **전이**로, ES 창은 「store Ready + 5분」(`content/tmp/003-t034/2026-09-04.md`).
- 검증: 가짜 `kubectl` shim에 합성 JSON을 물려 단언을 하나씩 뒤집는 변이 리뷰 · gitops 검사는 검사마다 그 검사만 실패시키는 최소 부정 픽스처(30 케이스, gitops `77b7236`) — 「긍정 픽스처만으로는 잡는지 알 수 없다」.

### 4.2 노드 · 업그레이드 · 인그레스(T035–T040)
- 멱등 실측: K3s 스크립트 1회차 `changes this run: 2` → 2회차 `0` · 서비스 env 파일 0바이트(토큰 미잔존) · WireGuard 인터페이스는 1회차 직후 없고 2회차에 있음 — 한 번 보고 결론 내지 않기(`content/tmp/003-t035/2026-09-04.md`).
- 기각: `stable` 채널(재현성 없음) · 기본 `aescbc`(padding oracle) → `secretbox` · `curl | sh`(설치 스크립트 체크섬 미공개) · 노드 외부 IP 선언(NAT 공인 IP라 `externalTrafficPolicy=Local` 오동작) · `systemctl stop` 후 tar 백업(제어 평면 중단) · Litestream(kine DSN 옵션 경로 미확인)(`content/tmp/003-t035/2026-09-04.md`, `content/tmp/003-t036/2026-09-04.md`).
- **stuck-closed**: 업그레이드 전 백업 게이트가 아직 없는 Vault까지 요구하면 업그레이드가 영원히 막힌다 → 「미배포면 건너뜀 · 배포됐는데 실패면 exit 1」. bash: `f || true` · `if f`로 부른 함수는 본문 전체에서 `set -e`가 꺼진다(`specs/003-platform-foundation/design/build-notes.md#L61`).
- **SUC 소스 판독**: 실패 Job 뒤 `status.applying`이 남아 창 검사를 건너뛰므로 어떤 Plan 변경에도 창 밖에서 즉시 재실행 · 비상 정지는 「로그 확인 → disabled 라벨」 순서 · 다운그레이드가 없으니 백업 게이트는 되돌릴 수 없는 작업의 전제(`content/tmp/003-t037/2026-09-07.md`, `#L52-L53`).
- Traefik: 번들 유지(upstream 차트는 이중 관리 · CRD 소유 충돌) · `trustedIPs`에 파드 CIDR 기각(파드가 `X-Forwarded-*` 위조 가능) · 승인 문면의 차트 키가 41.x 철자였다(번들 40.1.x와 다름) · `GetBestCertificate`는 동적 인증서만 보므로 `sniStrict`와 기본 인증서 폴백은 양립 불가(`content/tmp/003-t038/2026-09-04.md`, `#L60`).
- 관리 접근을 터널 하나로(T039, 09-07): 커넥터 2/2 · 임시 22 규칙 제거 뒤 NSG 규칙 1 — 부트스트랩 SSH 창 닫힘. 계획의 클라이언트 2026.5.1 핀은 뒤집음(회귀는 비대화형 서비스 토큰 경로뿐 · 그 판 자산에 체크섬 없음). Access GitHub IdP는 토큰 교환 성공 · 이메일 API만 403 → OAuth App이 아니라 GitHub App이라 이메일 권한 추가(`content/tmp/003-t039/2026-09-07.md`).
- Argo CD(T040): `install.yaml` + 삭제 패치(기각: core-install · argo-helm · dex `replicas: 0` · upstream NetworkPolicy 덮기 — 정책은 합집합). 단일 파일 `?ref=` 불가 → raw URL 경로 SHA. root Application 20초 뒤 Synced/Healthy(`content/tmp/003-t040/2026-09-07.md`).

### 4.3 정책 · 인증서 · mTLS · Vault · ESO · Reloader(T041–T046)
- **T041 정책 93장**: root가 AppProject를 동기화 못 하는 순환 → bootstrap이 projects를 포함 · 4단계 PR · 정책 직전 자동 sync 회수. 실측 게이트 VD-P(default-deny 아래 kubelet 프로브 통과 · 허용 규칙을 지우면 exit 7, 되살리면 재통과) · VD-DNS(CoreDNS 업스트림이 IMDS와 같은 링크로컬 리졸버 → 계약 대신 노드 resolv.conf만 교체). annotation 추적에서는 `-l argocd.argoproj.io/instance` 선택자가 아무것도 못 잡는다 · root hard refresh는 자식에 전파되지 않는다(`content/tmp/003-t041/2026-09-08.md`, `#L68-L71`, 「계약 정정 큐 — T042 VD-W 실측」 `#L123`).
- **T042 ★ 노트 1순위 이야기**(「계약 정정 큐 — T042 VD-W 실측」 `#L78-L123`, 「T042 staging/prod 발급 — 근본 원인과 교훈」 `#L127-L203`, `content/tmp/003-t042/2026-09-10.md`):
  - DNS-01 staging **107분 정체**: v1 시절 `_acme-challenge` CNAME(목적지 NXDOMAIN)을 cert-manager가 TXT 조회 전에 따라갔다 — `nslookup -type=TXT` · DoH는 따라가지 않아 값이 보였다. 90일마다 모든 갱신을 조용히 막았을 결함 → 규칙: DNS-01 pending이면 CNAME부터 조회.
  - VD-W: API 서버 → webhook 도달 실패인데 파드 Ready · Argo Healthy(kube-router LOCAL 예외로 kubelet 프로브는 항상 통과). wireguard-native에서는 출발 주소가 노드 사설 IP가 아니라 터널 장치 주소 → 정책 add-only.
  - 진단 오류 4건을 정직하게: 「재시작하면 풀린다」 · 「egress가 안 걸린다」 · 「Secret 없으면 Issuer Ready=False」 · 결정적 단서를 「재현 안 됨」으로 넘김(CNAME 직접 조회는 사용자가 했다). 정지와 정상 재시도는 외부 신호상 같았고 메트릭만 갈랐다.
  - 결과: prod 중복 한도 1슬롯만 소비 · 적재 직후 526 → 404 · 머지 전 게이트를 공개 CT 로그로 독립 확인. 10렌즈 검수가 주장 7건을 뒤집음(「53 누수」는 응답 없는 UDP 프로브의 위양성 가능).
- **T043 AOP**: Verify 관찰 → Require 승격, PASS/FAIL/INCONCLUSIVE 3상태(직행 기각 — 「미제시」와 「CA 불일치」가 같은 증상). 진단용 자체 CA 추가 기각. 8개 호스트 액세스 로그 전부에 엣지 인증서 주체 확인 뒤 승격 · 「로그 error 0줄」은 게이트로 쓰지 않음(`content/tmp/003-t043/2026-09-14.md`).
- **T044 Vault**: auto-unseal 8초 · 차트 Ingress 기각(unseal 전 엔드포인트 0 → 장애 시 관측 상실) · kustomize 이미지 치환은 태그를 지워 `<버전>@sha256` 병기를 깬다(`content/tmp/003-t044/2026-09-17.md`).
- **T045 ESO**: store와 오퍼레이터를 다른 배포 단위로 · ExternalSecret 단일 소유 · 인수 의미론은 시험 리소스로 먼저 재고 UID · 값 해시 불변으로 판정 · 권한 축소 뒤엔 「5분 관찰」 대신 store 전이 시각 불변. 리뷰 지적 16건이 전부 주석 · README — 「장애 중 운영자가 읽는 것은 주석과 README」. 대화형 bash의 `!!` 히스토리 확장이 정상 토큰을 손상으로 판정. 변이 223/223(`content/tmp/003-t045/2026-09-17.md` ~ `2026-09-22.md`).
- **T046 VD-9 PASS**: 클러스터 권한 0 · 6초 안에 롤아웃 1회 · 5분 넘게 추가 0 · Argo 계속 Synced. 정적 검사는 「무엇을 세는가」가 아니라 「무엇과 똑같은가」(`content/tmp/003-t046/2026-09-28.md`, `7fa802f`).

### 4.4 CI 관문 · 재부팅 · E2E(T047–T049)
- **T047 관문은 등록해야 관문**: 봇 bump 제한 검사의 우회(교차 이력 · 머리줄 모양 줄 · 서브모듈 · 변환 필터 · 별칭 · 링크)를 리뷰가 임시 저장소로 찾아 닫음 · 자기검사 69 → 164 · 승인 전 머지 거부 → 승인 → 머지 가능 실측 · 워크플로 전용 브랜치 규칙은 플랫폼이 거부해 설계 단계에서 전환(`content/tmp/003-t047/2026-09-29.md` ~ `2026-10-01.md`).
- **T048 측정 재부팅(10-02 합격)**: API 불통 약 30초 → Vault unseal 54–72초 → store 72–75초 → 22개 Healthy 75–78초 → 전부 재조정 6분 9초. 재부팅에 숨은 커널 전환을 부트로더 고정 · 대조 재부팅 · 1회 부팅으로 분리. 64Mi 시험 파드가 485 MB 바이너리로 통과한 건 다른 cgroup의 페이지 캐시 덕이었다. 백업 검증 13항목은 무결성이지 복원 리허설이 아니다(`content/tmp/003-t048/2026-10-02.md`, `#L61`).
- **T049 US2 E2E PASS(10-07)**: infra 61/0 · cluster 38/0/16 · ingress 12/0/0 · reboot 3/0/4 · plan 차이 0. 1일차 FAIL을 「통과를 막는 것 / 가리는 것」으로 가름: 모노레포에 ruleset 자체가 없었다 · 고정한 gitleaks-action은 PR 커밋 30개만 검사(이 PR 295커밋) → 고정 바이너리 · 전체 이력 · 커밋 수 대조 · Cloudflare plan 차이는 해시 비교로 입력값 문제 확인 · 헬퍼 예외로 Vault PVC · CRD 보호 검사가 T045 이후 한 번도 안 돌았다. SC-001(≤ 30분)은 한 번에 잰 적 없어 T048 기록으로 대체(`specs/003-platform-foundation/research/2026-10-06-e2e-us2-t049.md#L18-L44`, `db240d1`, `e670053`).

### 4.5 US2 사고 → 규칙
| 사고 | 규칙 | 근거 |
|---|---|---|
| Argo 초기 비밀번호 분실 — 로그인 확인 전 Secret 삭제(09-07) | 비밀 삭제는 보관 확인 + 실제 로그인 뒤 · 확인과 삭제를 한 블록에 두지 않음 | `content/tmp/003-t040/2026-09-07.md` |
| 변수 기본값으로 Access include 이메일이 바뀐 apply(09-07) | 신원 · 자격 변수에 기본값 금지 · change 수가 기대와 다르면 apply 전 정지 | `specs/003-platform-foundation/design/build-notes.md#L58` |
| Vault init 3단 블록 통째 실행 — 해시 검증 False인데 소거 실행, recovery key · root 토큰 유실(09-17, 재init으로 복구, 같은 유형 두 번째) | 「주석의 '멈춰라'는 멈추지 않는다」 — 정지 · 되읽기 SHA-256 일치 · 전부 일치일 때만 소거를 제어 흐름으로 | `content/tmp/003-t044/2026-09-17.md` |
| 공유 클론 checkout 경합 · 빌더의 파일째 스테이징 | 빌더별 worktree · 빌더 커밋 금지, 컨트롤러가 파일 이름으로 스테이징 | `#L54`, `content/tmp/003-t043/2026-09-14.md` |
| PowerShell `"$pod:8080"` 스코프 변수 파싱 | 원격 명령은 리터럴 here-string · `${var}` | `content/tmp/003-t043/2026-09-14.md` |
| 긴 검증을 멈춰 50분 결과 상실 · 임시 폴더 도구 소실 | 멈추기 전 진행 확인 · 통과는 종료 코드로만 · 도구는 저장소 안 비추적 폴더에 체크섬 대조 뒤 | `content/tmp/003-t046/2026-09-28.md` |

## 5. US3 — 데이터 · 이벤트 플랫폼 (T050–T059, 2026-10-08 ~ 11-02)

- **시험 먼저**: 구현 전 라이브가 「기대한 모양의 빨강」인지 — T050 3/12/1 · T051 3/14, 실패 사유가 전부 소유 과제(CRD 미설치 · Job 미배포)를 가리킴. 단위 278 · 745개, 변이 35 · 70여 종 전부 죽음(`content/tmp/003-t050/2026-10-08.md`, `content/tmp/003-t051/2026-10-08.md`). 「벽시계는 메시지 경로가 아니다」 → 컨슈머 할당 확인 뒤 produce, 수신 − 생성 시각으로 지연 측정.
- **실측**
  - CNPG 오퍼레이터: 머지 약 5분 뒤 operation 1회 26초 · 35장(10-08, gitops PR #45).
  - 첫 DB(10-13): operation 69초 · 첫 백업 3초 — S3 호환 경로(체크섬 env)의 첫 실증. QoS는 사이드카 때문에 Burstable(연구 문서의 Guaranteed 전제 반증)(`content/tmp/003-t053/2026-10-13.md`).
  - Argo 재시도 창(10-19): 문서의 「≈ 2.6분」이 아니라 10 · 20 · 40 · 80 · 160초 ≈ 5분 — 시도 종료 간격 22 · 42 · 82 · 162초로 라이브 확인. 재시도를 다 쓴 뒤에는 시드해도 저절로 회복하지 않는다(`content/tmp/003-t056/2026-10-19.md`).
  - **VD-4 옵션 A**(10-22): 검사 Job pass=13, `ACL LIST`에 `%R~revoked:*` 적재. 자격을 터미널에 붙이지 않게 임시 Job + 임시 ExternalSecret으로 재고 삭제(`816baa7`).
  - 검사 Job GitOps 편입(11-02): 머지 → 루트 폴링 약 3분 → 루트 operation 3초 → ExternalSecret 2 준비 → 2초 뒤 Job 2 생성 → 6초/37초 뒤 완료. **루트 Application의 폴링 주기가 곧 배포 지연이다**(급하면 refresh 어노테이션으로 당길 수 있다). DB·캐시 검사 13/13(교차 DB 거부 · TLS verify-full · NOPERM 등) · 메시징 검사 2/2(다른 환경 토픽 쓰기 거부)(`content/tmp/003-t059/2026-11-02.md`, 「T059」 `#L621`, gitops PR #57).
- **기각**
  - kubeconform 스키마 1순위를 공개 카탈로그로 → 카탈로그 단독은 Valid 2(거짓 음성) — 저장소가 렌더한 CRD에서 파생한 스키마가 1순위(`content/tmp/003-t053/2026-10-13.md`).
  - 쓰기 정지에 DB 접속 차단 스위치 → 슈퍼유저까지 막아 복원을 막는다 → 앱 역할 CONNECT 회수. 복구에 새 이름 클러스터 → 이름이 불변 필드로 여러 곳에 묶여 같은 이름 재생성(`content/tmp/003-t058/2026-10-29.md`).
  - ACL 파일 평문 비밀번호 → 해시 · `data` ns를 자동 재시작 도구에 추가 → 그 도구가 DB 관리자 자격까지 읽게 된다(`content/tmp/003-t057/2026-10-22.md`). 검사 Job에 `Replace/Force` → 완료 Job 차이로 무한 재실행(`content/tmp/003-t059/2026-10-29.md`).
- **검증**: 리뷰 라운드 내내 렌더 sha256 고정 — 「문장만 바뀌었다」를 해시로 증명 · CRD 스키마 잎 필드 전수 대조 · 시드 블록 모의 하네스(T057 시나리오 150 · 단언 4,798 · 변이 20 중 19, 생존은 등가). E2E(11-02) AC1–AC5 PASS, tester는 `auth can-i`로 읽기 전용을 먼저 확인(`specs/003-platform-foundation/research/2026-10-29-e2e-us3-t059.md#L5-L9`, `b9c03ae`).
- **사고 → 규칙**
  - 기본 사용자 `-@all`이 AUTH/HELLO까지 막았다 — Dragonfly는 인증 명령을 default 사용자 ACL로 검사한다. 리뷰 4렌즈 × 2라운드가 문법 · 로더에만 집중해 놓침 → `USER default OFF +auth +hello`(`d38ab8d`).
  - 다른 앱이 로컬 포트의 IPv4를 점유해 포워딩이 IPv6 한 줄만 열림 → 「두 줄 다 보여야 성공 · 거부가 아닌 시간 초과는 다른 상대가 듣는 신호」(`content/tmp/003-t057/2026-10-22.md`).
  - 「컨트롤러가 알아서 맞춘다」는 그 조건문을 읽기 전까지 가설 — 복구 런북 전제 2건이 소스로 반증(`content/tmp/003-t058/2026-10-29.md`). Strimzi는 문서 대신 코드가 정본(`content/tmp/003-t055/2026-10-16.md`). PostSync hook은 전체 sync에서만 돈다(`content/tmp/003-t054/2026-10-14.md`).
  - 선행 조건 문장과 머지 명령을 같은 안내에 줬다가 선행 조건 전에 머지됨 → 머지 명령은 선행 출력 확인 뒤에만 · kubectl 명령엔 kubeconfig 명시(`content/tmp/003-t056/2026-10-19.md`).

## 6. US6 — Django pod 템플릿 · 공통 라이브러리 · identity-admin (T060–T076, 2026-11-02 ~ 11-23)

### 6.1 시험 먼저(T060–T066) — 「빨간 시험을 어떻게 믿나」
- **판별력 검증**: 계약대로 만든 일회용 참조 구현을 **저장소 밖**에 두고 전부 통과를 본 뒤 변이로 떨어지는지 확인하고 지운다 — T062 31/31 · 변이 19, T063 21/21 · 23, T064 38/38 · 13, T066 102 통과 · 변이 127 중 120(남은 7은 시험의 「한계」 절로 명시)(`content/tmp/003-t066/2026-11-03.md`, `165a234`). 빨강의 사유가 구현 진행에 따라 바뀌는 것까지 실측.
- 가짜 대신 실제: TLS 전용 Postgres · 앱/소유자 역할 두 별칭 · 실제 캐시 ACL(NOPERM · 타임아웃은 가짜로 재현 불가) · 실제 Kafka. 기각: 닫힌 포트로 병렬성 판별(Linux는 즉시 RST → 블랙홀 소켓) · 정적 공유 비밀 헤더(본문을 묶지 못함 → 정규형 JSON HMAC) · 면제 경로 접두 일치 · pod를 워크스페이스 멤버로(독립 프로젝트)(`content/tmp/003-t062/2026-11-02.md`, `content/tmp/003-t065/2026-11-02.md`).

### 6.2 구현(T067–T073) — 리뷰 라운드가 길어진 이유
- **T067 「검사기는 누가 지키나」**: 기준 커밋의 검사기 사용 · 게이트 job 분리. 그런데 「PR 코드를 돌리지 않는다」는 스텝 목록이 아니라 실행되는 모든 것에 대한 주장 — Node 설치 액션이 `yarn --version`을 돌리면 Yarn 1이 작업 디렉터리 `.yarnrc.yml`의 `yarnPath`를 먼저 실행한다 → Node 설치를 체크아웃 앞으로(두 원문 소스 확인). 실측: `export-ignore` 한 줄로 기준이 빈다 · Python/JS 정규식 `$` · `.` 차이(`content/tmp/003-t067/2026-11-04.md`, `38c465b`).
- **T068 RLS 검사기를 속이는 길**: 앞 판이 통과시킨 누설 4건(사용자 연산자 정책 · 전역 표 상속 · RESTRICTIVE 형변환 오류 메시지 · 전역 이름 파티션)을 막음 · 범위는 카탈로그 전체 · SECURITY DEFINER = 위반(`content/tmp/003-t068/2026-11-04.md`, `285af5b`).
- **T069 outbox**: 「jsonb는 숫자를 다시 쓰고 `json.dumps`는 조용히 바꾼다」 → 릴레이는 Python으로 재직렬화하지 않고 `payload::text` 바이트를 그대로 송신(5000자리 정수 같은 꼴 나쁜 손 행에도 멈추지 않게) · jsonb 텍스트 길이는 13꼴 중 `-0.0`만 1바이트 차이 · 깊은 중첩 거부를 `RecursionError`에 맡기면 플랫폼마다 결과가 다르다 · 치명 오류 주입 → 그 패스 커밋 → 프로듀서 재생성(`content/tmp/003-t069/2026-11-04.md`, `content/tmp/003-t069/2026-11-05.md`).
- **T070 인증 미들웨어**: 계약 시험 104 → 447(6라운드) · JWKS 「계단 대기」 실측 · 해소(동시 5건 0.40초 · fetch 1) · 응답 출처는 상태 코드가 아니라 응답 꼴로 판별 · 로그아웃 실패는 쿠키 삭제 + 503(공용 기기)(`content/tmp/003-t070/2026-11-06.md`, `1b54563`).
- **T071 관측(리뷰 10라운드)**: 위험 env는 지우지 않고 기동 거부(9 → 17개) · 마스킹은 닫힌 목록 · 컨트롤러 결정 오류를 기록 — 소스를 읽지 않은 「너그러우면 안전」 짐작, 「탐침은 생성기가 만드는 꼴만 증명한다」(`content/tmp/003-t071/2026-11-07.md`, `c396c12`).
- **T072 템플릿**: gthread 1 × 4(워커를 늘리면 multiprocess env가 relay로 새어 기동 실패) · 사용자 결정 uv 0.13.7(계획 판에 High 권고) · 잠금 숙성 3일 · 「dockerignore 삭제 → 기동 실패」 전제는 Windows 실측으로 거짓 → 이미지 내용 판정 · 루트 `.dockerignore` = `*`. 하네스 918(`content/tmp/003-t072/2026-11-09.md`, `content/tmp/003-t072/2026-11-10.md`).
- **T073 identity-admin**: 폐기 로그에서 사용자별 not-before 키 파생(30초 무조건 재적용이 캐시 유실 복구) · 「활성 세션 목록 대조」는 성립 불가 → 로그아웃 이벤트 대조 · 인수 시험 76개 초록 13 → 76 · 작업 발행 재시도 0(3초 상한)(`content/tmp/003-t073/2026-11-12.md`, `content/tmp/003-t073/2026-11-16.md`).

### 6.3 발행 · 배포 · E2E(T074–T076)
- **VD-5 옵션 A**(11-17): Environment 음성 탐침(main 밖 production job은 러너 배정 전 거부) · 발행 67초 · bump 116초 · 봇 PR 93초 뒤 자동 머지 · 사람 행동 0. 기각: 빌드 캐시(서명 없음) · 14일 미만 BuildKit 판. 리뷰어 우회 사본 40건 중 처음 8건 통과 → 전부 빨강으로(`content/tmp/003-t074/2026-11-16.md`, `content/tmp/003-t074/2026-11-17.md`, `9fd9f2c`).
- **T075**: 캐시 ACL 4안을 같은 이미지로 실측해 표로 비교 → 사용자 B2 · 중계기는 로컬 실 브로커로 재생성 간격 2 · 3 · 6 · 12초 · 회복 약 5 · 10분이 이론값과 일치 · kustomize 키 접기 · 디렉터리 자동 판별 · 원격 패치로 관문을 우회하는 HIGH 3건 → 「키 철자 규칙」 대신 「정확한 키 집합」 · 라이브에서 서비스 토큰 형식 · 불변 Job · ACL 반영 지연이 문서 가정을 깼다 · dev 약 78초 · prod 약 43초에 Healthy(`content/tmp/003-t075/2026-11-17.md` ~ `2026-11-20.md`, 「T075 라이브 결과」 `specs/003-platform-foundation/design/build-notes.md#L5313-L5365`).
- **US6 E2E(T076, 11-23) PASS**: 템플릿 949 · 앱 521 · 배포 증거 24/24 · 플랫폼 96/0/11 → 자격 디스패치 2차 탐침 10/10 · Vault 토큰 revoke 204. 음성 대조 먼저(audience 없는 토큰 거부 · 라우터 없는 경로는 프록시 404 꼴)(`specs/003-platform-foundation/research/2026-11-23-e2e-us6-t076.md#L52-L86`, `072bc8e`).

### 6.4 사고 → 규칙
- 리뷰 탐침이 실제 env 전체로 시험을 돌려 `-vv` 출력에 세션 토큰 평문(저장소 밖) → 가짜 토큰을 심어 출력 0회 확인하는 누출 시험(`content/tmp/003-t072/2026-11-09.md`) · 시간 상한은 같은 경로의 이전 실측부터 찾는다 · port-forward 터널을 사흘 남김 → 종료 확인을 절차에(`content/tmp/003-t076/2026-11-20.md`, `content/tmp/003-t076/2026-11-23.md`) · 뒤집힌 결정 문장은 지우지 않고 「뒤 절이 대신한다」 표식(부분만 받는 하위 에이전트 보호, `content/tmp/003-t069/2026-11-05.md`).

## 7. US5 — 웹 hello와 BFF 왕복 (T086–T092 완료 · T093–T095 진행 전)

- **시험 먼저(11-24 ~ 26, 라이브 0 · 자격 0)**
  - 콘텐츠 로더: 사용자 결정 (A) 자체 구현 + 순수 마크다운(기각: 콘텐츠 레이어 채택 · 혼합). 위반을 조용히 벗기지 않고 값 없이 실패하는 계약을 48 사례로 빨강 고정(`content/tmp/003-t086/2026-11-26.md`, `51e9b74`).
  - hello E2E: 「도달 확인 → 단언」 순서로 `[gate] site-absent until T091` 8/8, `[env]` · `[guard]` 0(`content/tmp/003-t087/2026-11-26.md`). 번들 예산: 파일별 gzip 합산 · 경계 2,621,440 B를 변이 7종으로 고정(`content/tmp/003-t088/2026-11-26.md`).
  - BFF gateway: 329 사례 빨강. 관대한 스텁이 1건 통과하던 구멍을 양성 짝 단언으로 0. UD-7 기기 단위 로그아웃(사용자 「관례대로」) · 기억으로 적은 RFC 7636 벡터가 틀려 계산으로 대조(`content/tmp/003-t089/2026-11-26.md`).
- **구현**
  - 로더(11-27): 시험을 고치지 않고 48/48. 라이브러리 기본값과 싸움 — `glob` 대신 `readdir`(링크 미추적) · YAML 1.1 태그 차단 목록 대신 `resolveKnownTags: false` · 「union이면 오류가 위로 올라간다」는 zod 4.6.7에서 거짓. 변이 99 중 생존 1을 고쳐 최종 398 사례(`content/tmp/003-t090/2026-11-27.md`, `0a90109`).
  - 웹 스캐폴드(12-01, ADR 0011): Next 16.4.6 · OpenNext 1.20.19 — 16.3 라인의 보안 수정 종료 · OpenNext peer · Workers 압축 크기 한도 폐지로 ADR 0004의 근거가 사라졌다(기각: 16.3.4 유지 · 16.3.8 막다른 라인 · 15.5 LTS 지원 종료 임박). 기본 `Link` 프리페치 7–9건 → `prefetch={false}` 0건. Windows OpenNext 빌드는 `Access is denied` → Linux 컨테이너가 권위(`docs/decisions/0011-web-framework-version-pin.md#L12-L31`, `content/tmp/003-t091/2026-12-01.md`).
  - BFF 7 + gateway(12-03): 승인된 시험 무변경으로 676 passed. 컨테이너 실측 — 적대 헤더 15개가 상류 기록 143건에 0 · 정지 호출은 3초 근처에서 절단 · 번들 예산의 41.5 %(`content/tmp/003-t092/2026-12-03.md`, `77dadcf`).
- **진행 전**: T093(preview · VD-2) · T094(apex 전환) · T095(E2E · Workers CPU p95). US5의 마지막 기록은 「T092」 절(`specs/003-platform-foundation/design/build-notes.md#L5996-L6106`)이고, T093 이후 결과는 그 뒤에 붙을 절에서 찾는다.
- **규칙**: 사용 한도로 끊긴 수정은 「흔적은 출발점 — before 사본과 diff부터, 반쪽인지는 변이로」 · 하위 에이전트 실행 위치는 `cd`가 아니라 절대 경로 · `cwd`로(`content/tmp/003-t087/2026-11-26.md`).

## 8. US7 — 관측과 RAM (T096 · T097 완료 · T098–T102 진행 중)

- **실측**
  - RAM · 비용 첫 라이브(12-14): 노드 A 5.51 GiB(≤ 9) · B 2.96 GiB(≤ 8) · 당월 Compute 0 SGD(≤ 3) · 남은 FAIL은 `[gate] until T101` 하나(`content/tmp/003-t097/2026-12-14.md`).
  - **VD-7 옵션 A**: 차트 4.5.0 고정(12-14) · Viewer 서비스 계정은 좌석을 쓰지 않음(12-16).
  - 관측 검사 라이브 회차 1(12-16): 첫 실행은 19/20만 기대대로(소유 과제를 가리키는 빨강)였고, usage-1(활성 시리즈 < 8000)은 진짜 FAIL이었다. 수집 전 사용량 데이터 소스는 활성 시리즈 지표를 0으로 내지 않고 **아예 내지 않는다** — 「수집 전에도 0으로 나온다」는 가정을 실측 없이 빨강 서명에 적은 탓이다. 「없음」과 「0」은 다르다 → 검사 고침(`d789dd5` — 빈 결과를 소유 과제 T098 게이트로 보냄. 「빈 결과 = PASS」는 지표 이름이 바뀌어도 영원히 통과하는 fail-open이라 기각) → 재실행 20/20 `[gate]`(`content/tmp/003-t096/2026-12-16.md`, 「T096 관측 검사」 `#L6333`).
  - 수집기 자격 kv 시드(12-16): 「없음 → 쓰기 PASS(키 7 · 되읽기 일치) → 있음 v1」(`content/tmp/003-t098/2026-12-16.md`, `93631e5`).
- **기각 · 검증**
  - 반출 방지 검사를 금지 목록에서 시작했다가 재리뷰마다 새 우회 → 허용 기록 + 판독 실패로 재설계, 우회 넷 · 변종 15를 고치기 전 빨강으로 확인(`content/tmp/003-t098/2026-12-15.md`, `4b19ec7`).
  - 사용자 UD-10: 프록시 오류 로그의 식별자 · IP를 지우지 않고 전송(권고는 「지운다」 · 외부 30일 보관 위험 기록). 토큰은 stdin 헤더로만(argv · 임시 파일 · 자식 env 0).
  - plan과 apply 분리 — plan 출력이 contact point를 가리고 plan 파일에는 webhook이 평문으로 남는다(`content/tmp/003-t099/2026-12-16.md`).
  - 가짜 `oci`가 옛 명령 꼴을 받아 줘 빌드 · 리뷰 두 번을 통과했고 첫 라이브에서 `No such command` → 외부 CLI 명령 꼴은 VD로 따로 적는다(`content/tmp/003-t097/2026-12-14.md`).
- **규칙**: 하네스 자식에 env 허용 목록 · 결과 파일에 env 값 금지 · 표지 값 확인(env 덤프 사고, `content/tmp/003-t098/2026-12-16.md`) · 이미 기록된 사실을 다시 묻지 않는다.
- **진행 중**: T098 수집기 머지 · T099 apply · T100 Sentry · T101 RAM 3표본 · T102 E2E(「진행 중 과제 메모 — 2026-12-16」 `specs/003-platform-foundation/design/build-notes.md#L6340-L6346`).

## 9. US8 — v1 정리와 도메인 전환 (T103 완료 · T104–T107 진행 전)

- 전환 검사 326 passed → 라이브 빨강(12-14) 8/6/9, FAIL 여섯은 모두 전환 전 상태 · v1 GitHub Secrets 항목 20개가 이름으로 남음 → T105 몫(`content/tmp/003-t103/2026-12-14.md`).
- 사고 → 규칙: 변이 사본 실행 중 토큰 디렉터리 기본값이 실제 홈이라 운영자 Access 토큰 캐시가 지워진 듯(12-11, 재로그인 · 유출 0) → 자식의 홈 계열 변수는 늘 임시 디렉터리 · 실제 홈 전후 대조를 자기검사에(`content/tmp/003-t103/2026-12-11.md`, 「병렬 저장소 과제」 절의 「사고(12-11 …)」 줄 `specs/003-platform-foundation/design/build-notes.md#L6307`).

## 10. US4 — 신원 · 인가 (T077–T079 완료 · T080 · T082 진행 중 · T081 · T083–T085 진행 전)

- **시험 먼저**: Playwright 로그인 · 폐기 시험 3개 빨강 `[gate] authentik-absent until T080`, 자식 env 허용 목록 그대로(`content/tmp/003-t077/2026-11-23.md`) · T078 라이브(12-03) `6/12/4`가 설계 기대와 줄마다 일치, 같은 창에서 와일드카드 인증서 자동 갱신 확인(「T078 라이브 관찰 · tick」 `specs/003-platform-foundation/design/build-notes.md#L6107-L6114`).
- **T080 Authentik(진행 중)**: G1 내부 → G2 공개 두 단계(Traefik 패치 관문은 공개 쪽만, 「T080」 `#L6158`) · bootstrap 토큰(만료 없는 superuser 토큰) 위험은 12-03에 사용자가 수용하되 사본 · 읽는 주체 · 복원 조건을 셈(정리는 개발 마무리, `content/tmp/003-t080/2026-12-03.md`, `#L6161`) → 12-07 사용자가 정리를 G1 점검 뒤 · G2(공개) 전으로 당김 — 공개 뒤 토큰 노출 기간 0(`content/tmp/003-t080/2026-12-07.md`, `#L6178`) · 비상 닫기는 WAF 규칙(DNS · Access 앱은 OpenTofu 소유라 다음 apply가 되돌리고, `selfHeal` 앱의 Ingress는 손으로 지워도 되살아난다, `content/tmp/003-t080/2026-12-07.md`) · 판 2026.8.7 → 2026.11.0 · 블록 하네스 852/852 · 단언 25,931 · 「모의가 가린 실물 의미」(로그 줄 판 의존 · 모의 시계 시간대)(`content/tmp/003-t080/2026-12-08.md`, `3d6cb35`; 상태 = 「T080」 절 `#L6119-L6241`).
- **T082 OpenFGA(진행 중)**: 차트 0.4.3 · 마이그레이션은 권고(initContainer) 대신 operator + 보완 통제 · 실물 CLI 출력 23사례를 픽스처로 · 세 렌즈가 독립 발견한 null fail-open · 자기검사 726/0 · cosign은 PATH 대신 체크섬 대조한 절대 경로 · Codex 한도로 빌드 담당 전환(`content/tmp/003-t082/2026-12-10.md`, `a4c0ea8`; 상태 = 「T082」 절 `#L6242-L6294`).

## 11. Polish · tasks.md 밖

- **T114 런북 8종**(12-11 ~ 14): 하네스 120 · 변이 18 · 기존 절 번호는 인용 때문에 유지하고 색인 블록 추가 · 비상 SSH는 CLI 임시 규칙(상태 밖 잔존 위험) → 사용자 결정으로 OpenTofu 변수(`da619d3`, `f4945d7`).
- **UD-13 정비**(「UD-13 정비 단계」 절 `specs/003-platform-foundation/design/build-notes.md#L5525-L5571`): 조사 — 라이브 Argo CD v3.5.2는 공개 권고 10건(critical 4)에 해당 · 라이브 Traefik 3.7.15는 무인증 DoS 권고에도 걸림 · **SUC 채널 Plan은 14일 숙성을 구현하지 않는다**(공개 약 3.1일 뒤 적용)(`#L5539`, `#L5546-L5548`).
  - 11-23 결정: UD-13a 「12-06 창에 Argo CD v3.5.8 한 번」 · UD-13b 「SUC 자동 + T080 · T084 시작 전 관문(라이브 Traefik ≥ 3.7.18)」(`#L5550-L5551`, `#L5561`).
  - 뒤 결정 둘이 이를 바꿨다. 12-03: 라이브가 3.7.15라 관문 미충족(「T078 라이브 관찰 · tick」 `#L6115`) → T080 관문을 G2(공개) 직전으로 좁힘(「T080」 `#L6158`). 12-08: 「빠른 완성」 원칙(판 올림 · 정비는 위험을 적고 완료 뒤로 · 보안 관문은 생략하지 않음)으로 Argo 판 올림을 완료 뒤로 미룸(「T082」 `#L6247`).
- **CI E12 경합**(11-27): 좀비를 새 부모가 거두는 확인-사용 경합 → 결정적 시험으로(「CI 간헐 실패 고침 — E12」 `#L5853-L5862`) · **pnpm 신뢰 설정**(11-30): 핀 → exotic 차단 → no-downgrade 순서, 검사는 새 해석에만 돈다(「B-13 pnpm 신뢰 설정」 `#L5864-L5878`).

## 12. 검증 후 결정(VD-1–VD-9)

| VD | 질문 | 결과 | 근거 |
|---|---|---|---|
| VD-1 | Authentik OSS delegation | 미측정(T081) | `specs/003-platform-foundation/spec.md#L356` |
| VD-2 | Cache Rule이 Worker 응답 서빙 | 미측정(T093) | `specs/003-platform-foundation/spec.md#L357` |
| VD-3 | Rate Limiting host 조건 | 옵션 A(09-03) | `5650450` |
| VD-4 | aclfile `%R~revoked:*` 적재 | 옵션 A(10-22) | `specs/003-platform-foundation/tasks.md#L155` |
| VD-5 | auto-merge · Environment 보호 | 옵션 A(11-17) | `specs/003-platform-foundation/tasks.md#L191` |
| VD-6 | lifecycle 이전 버전 삭제 정책 | 관찰 계획만 기록 · 결과 없음 | `specs/003-platform-foundation/design/build-notes.md#L29` |
| VD-7 | 차트 판 · Viewer 좌석 | 옵션 A(12-14 · 12-16) | `specs/003-platform-foundation/tasks.md#L267` |
| VD-8 | Workers 한도 초과 fail 모드 | 관찰 항목 · 기록 없음 | `specs/003-platform-foundation/spec.md#L363` |
| VD-9 | Reloader scoped 모드 | PASS(09-28) | `7fa802f` |

## 13. `/finish` 인계

- 1순위 이야기 = T042(§4.3). E2E 원문: `specs/003-platform-foundation/research/` 아래 `2026-09-02-e2e-us1-t030.md` · `2026-09-02-e2e-us9-t113.md` · `2026-10-06-e2e-us2-t049.md` · `2026-10-29-e2e-us3-t059.md` · `2026-11-23-e2e-us6-t076.md`.
- 결과가 없는 것(결론처럼 쓰지 말 것): VD-1 · 2 · 6 · 8, T080–T085, T093–T095, T098–T102, T104–T107, T115–T118 — 정리 시점 이후 결과는 build-notes의 해당 절과 그 날짜 로그로 채운다.
- 승인 문면과 달라진 것(차트 키 철자 · `?ref=` · Sentry release 꼴 · uv 판 · Next 판 등)은 노트에선 「선택과 대안」 사례로만, 목록 정본은 report.md.
- `build-notes.md` 일부 줄에는 사설 주소 · 노드 이름 · 로컬 경로 · 계정 이름이 원문 그대로 있다 — 원문 줄을 붙이지 말 것.
