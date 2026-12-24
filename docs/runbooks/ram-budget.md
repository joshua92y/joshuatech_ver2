# Runbook: ram-budget

> 노드 RAM 예산(SC-005)을 재고, 넘으면 **어떤 순서로 줄이는지**의 런북이다. `NodeMemoryHigh` 알림의 이어지는 문서다([incident-response.md](incident-response.md#node-memory-high)). 구성 요소별 requests 계상의 정본은 plan [Research-Driven Adjustments A14](../../specs/003-platform-foundation/plan.md#research-driven-adjustments-phase-0-반영)이고 여기 다시 적지 않는다. 알림의 임계 · 지속시간 정본은 plan [§Observability & Rollback 표](../../specs/003-platform-foundation/plan.md#observability--rollback)다.

## 목적

- 노드 A(`role=platform`) ≤ **9 GiB** · 노드 B(`role=data`) ≤ **8 GiB**(SC-005 — 부하 없는 정상 상태 10분 평균 · 3회)를 같은 방법으로 반복해 잰다.
- 예산을 넘었을 때 무엇부터 줄일지(US7 AC2의 순서)를 고정해, 사고 때 즉흥 판단을 없앤다.
- 실측 표(`specs/003-platform-foundation/ram-report.md` · `report.md`)가 plan A14 계상과 어떻게 비교되는지 읽는 법을 둔다.

## 전제

- **측정 조건**(SC-005): 플랫폼 전부(ES 제외) + identity-admin dev · prod 기동 · 배포 · 백업 잡 없음 — CNPG 백업(02:00 KST) · `platform-backup.timer`(02:30 KST) · 업그레이드 창(일요일 03:00–05:00 KST) · PreSync migrate Job을 피한다.
- **단위**: `kubectl top`의 메모리는 Mi다 — **GiB = Mi ÷ 1024**. GB와 섞지 않는다(plan A14 — 단위는 전부 GiB).
- **자격**: agent-view(`kubectl top` 가능 · metrics-server) · Grafana Viewer(노드 RAM 예산 대시보드 · Explore) · `svc-verify`(하네스의 비용 조회 부분). 줄이는 조치(gitops PR 머지)는 운영자다.
- **requests 합계**: 노드별 `kube_pod_container_resource_requests{resource="memory"}` 합계를 GiB로 환산해 실측과 나란히 둔다(SC-005 · T097) — requests는 스케줄링 예약이고 실측은 사용량이라 둘 다 본다.
- **배치**: cert-manager · CNPG operator · barman-cloud plugin은 노드 B(`role=data` nodeSelector — T042 · T052)이고, 앱 Deployment는 노드 A 선호 affinity라 압박 시 노드 B로 흘러간다(FR-008). SP-3 Elasticsearch · Kibana 자리(≈ 3 GiB)는 노드 B에만 잡는다.

## 절차

### 측정

1. 하네스(T097): `pwsh -NoProfile -File tests/platform/ram-budget.tests.ps1 -Measure` — `kubectl top nodes` 10분 간격 3회(약 20분) · GiB 환산 · 상위 pod 5개 · 노드별 requests 합계 · 배치 단언 → `specs/003-platform-foundation/ram-report.md` 표를 통째로 다시 쓴다. (T101 보정 2026-12-24) `-Measure` 없이 돌리면 표본 1회 판정만 하고 보고를 쓰지 않는다(러너 모드). 비용 · 예산 단언(oci-1..3)은 운영자가 `svc-verify` 세션을 로그인하고 테넌시 OCID를 `JT_OCI_TENANCY_OCID`에 넣은 셸에서만 돈다 — 없으면 SKIP이다. 하네스가 아직 없으면 2–4로 손으로 잰다.
2. `kubectl top nodes`를 10분 간격으로 3회 기록한다(각 회의 MEMORY 열 Mi ÷ 1024 = GiB).
3. `kubectl top pods -A --sort-by=memory | Select-Object -First 15` — 상위 pod(같은 시각).
4. Grafana Explore에서 노드별 requests 합계(위 지표 · `node` 레이블별 합)와 노드 RAM 예산 대시보드를 같은 시각으로 맞춰 본다.
5. 표에 노드 · 회차 · 실측 GiB · requests 합계 GiB · 예산 · 여유를 적는다. 3회 모두 예산 이하면 끝이다.

- 기준선(T101 · 2026-12-24 — 플랫폼 전부 + identity-admin dev · prod · T080 Authentik G1까지): 노드 A 최대 6.99 GiB(requests 5.74) · 노드 B 최대 3.25 GiB(requests 3.95) — 여유 A 2.0 GiB · B 4.7 GiB · 완화 0. 상위 pod = Kafka combined 1.16 · Kafka entity-operator 0.46 · Argo CD application-controller 0.42(노드 B · requests 0.25보다 많이 씀) · Vault 0.40 · Authentik server 0.38 GiB. 다음 재측정 시점 = 남은 Authentik 단계(PR-D · C · B) 뒤 · SP-2 pod 추가 뒤.

### 초과 시 완화 순서

예산을 넘으면(3회 중 1회라도 · 또는 `NodeMemoryHigh`가 상시로 뜨면) 아래 순서로 **하나씩** 적용하고, 하나 적용할 때마다 「측정」을 다시 돈다. 순서는 US7 AC2다 — 앞의 것이 되돌리기 쉽고 영향이 작다. 각 단계는 gitops PR(운영자 머지)이며, 적용한 완화안은 `report.md`에 적는다.

1. **Argo core 전환** — Argo CD를 core 모드(UI · API 서버 없이 컨트롤러 · repo-server만)로 바꾼다(`bootstrap/argocd/`). 대가: `argo.joshuatech.dev` UI와 SSO 로그인이 사라지고, 확인은 `kubectl` · `argocd --core`로만 한다. 사용자 결정 뒤에만.
2. **Alloy 축소** — k8s-monitoring values에서 수집기 · 스크레이프 대상 · 로그 필터를 줄이고 Alloy 메모리 requests를 낮춘다. 대가: 지표 · 로그 해상도. `MetricsAbsent`의 6개 지표 원천은 줄이지 않는다(끊기면 알림이 침묵한다).
3. **dev quota 축소** — `jt-dev` ResourceQuota의 메모리 hard를 낮추거나, 쓰지 않는 dev Deployment의 replicas를 0으로 두는 PR. 대가: dev 체인 E2E가 막힌다(`QuotaNearLimit` — [incident-response.md](incident-response.md#quota-near-limit)).
4. **Redpanda 검토** — Kafka 스택(브로커 + operator)을 더 가벼운 대안으로 바꾸는 검토. ADR 0008 재결정(사용자 결정)이 필요한 구조 변경이라 SP-1 안에서 실행하지 않는다 — 검토 결과만 `report.md`에 적는다.

- 노드 B가 예산을 넘으면 1–3이 효과가 작다(Argo · Alloy 대부분이 노드 A다). 노드 B는 CNPG `pg-main`(requests = limits) · Dragonfly 메모리 · 노드 B로 흘러간 앱 pod를 먼저 본다 — 앱 pod가 원인이면 노드 A 여유부터 만든다.
- 하지 않는 것: 노드 drain · pod 강제 삭제 · requests를 실측보다 낮추기(스케줄러가 과다 배치한다) · memory limit 일괄 삭제.

## 검증

- 「측정」 3회 모두 노드 A ≤ 9 GiB · 노드 B ≤ 8 GiB, 표가 `ram-report.md`(T097)와 `report.md`에 있다.
- `NodeMemoryHigh`가 Normal이고, 완화안을 적용했다면 그 PR 뒤 한 주 동안 다시 뜨지 않았다.
- 하네스: `tests/platform/ram-budget.tests.ps1` PASS(배치 단언 포함 — cert-manager · CNPG operator · barman-cloud plugin의 노드 = B).
- 완화안의 대가가 실제로 생겼는지(예: Argo core 뒤 `argocd --core` 확인이 되는가 · Alloy 축소 뒤 `MetricsAbsent`가 뜨지 않는가)를 함께 본다.

## 되돌리기

- 측정은 읽기뿐이다 — 되돌릴 것이 없다.
- 완화안은 전부 gitops PR이므로 그 PR의 revert가 되돌리기다([rollback.md](rollback.md) 「롤백 경로 표」의 플랫폼 컴포넌트 행). Argo core → 전체 설치로 되돌릴 때는 SSO 설정(T084)과 `argo.joshuatech.dev` 접근을 다시 확인한다.
- dev replicas 0은 replicas를 되돌리는 PR이다 — dev DB · Secret은 남아 있으므로 재기동만 한다.

## 관련 문서

| 문서 | 내용 |
|---|---|
| plan A14(`specs/003-platform-foundation/plan.md` 「Research-Driven Adjustments」 A14) | 구성 요소별 requests 계상 · 노드 배치 · SP-3 자리 |
| [incident-response.md](incident-response.md#node-memory-high) | `NodeMemoryHigh` · `QuotaNearLimit` 첫 대응 |
| [rollback.md](rollback.md) | 완화 PR의 되돌리기 |
| spec SC-005 · US7 AC2 | 예산 · 측정 조건 · 완화안 목록 |
