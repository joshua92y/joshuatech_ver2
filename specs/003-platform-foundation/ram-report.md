# RAM 실측 보고 — 003-platform-foundation (T097 · SC-005)

> 자동 생성 — `pwsh -NoProfile -File tests/platform/ram-budget.tests.ps1 -Measure`가 실행마다 이 파일 전체를 다시 쓴다. 손으로 고치지 않는다(T101은 이 표를 근거로 완화 여부를 정하고 결론은 `report.md`에 적는다).

- 측정 시작(UTC): 2026-12-24T05:39:12.172Z
- 표본: 3회 · 간격 600 s(`kubectl top nodes` · `kubectl top pods -A --sort-by=memory`)
- 단위: GiB = `kubectl top`의 Mi ÷ 1024 — 표는 소수 둘째 자리(반올림), 판정은 반올림 전 값
- 예산(SC-005): 노드 A(`role=platform`) ≤ 9 GiB · 노드 B(`role=data`) ≤ 8 GiB — 표본마다 판정(한 표본이라도 넘으면 FAIL)

## 노드 사용 RAM

| 노드 | 역할 | 표본 1 | 표본 2 | 표본 3 | 평균 | 최대 | 예산 | 판정 | requests 합계 | 사이드카 requests | plan A14 requests |
|---|---|---:|---:|---:|---:|---:|---:|---|---:|---:|---:|
| A `joshtech-api` | platform | 6.99 | 6.89 | 6.85 | 6.91 | 6.99 | ≤ 9 | PASS | 5.74 | 0.00 | ≈ 8.6 |
| B `joshtech-cache` | data | 3.18 | 3.17 | 3.25 | 3.20 | 3.25 | ≤ 8 | PASS | 3.95 | 0.13 | ≈ 3.6 |

표본 시각(UTC): 1 = 2026-12-24T05:39:12.172Z · 2 = 2026-12-24T05:49:12.258Z · 3 = 2026-12-24T05:59:12.330Z

- requests 합계: 그 노드에 배치된 종료되지 않은 pod(phase ≠ Succeeded · Failed)의 `spec.containers[].resources.requests.memory` 합. kube-state-metrics `kube_pod_container_resource_requests{resource="memory"}`를 노드별로 더한 값과 정의가 같고, Prometheus 대신 API(`kubectl get pods -A`)에서 계산했다. 센 pod 44개 · memory request가 없는 컨테이너 4개(0으로 셈) · 스케줄되지 않은 pod 0개(어느 노드에도 넣지 않음).
- 사이드카 requests: `spec.initContainers` 가운데 `restartPolicy: Always`(네이티브 사이드카 — 예: CNPG 인스턴스의 `plugin-barman-cloud`)의 합. KSM은 이 값을 `kube_pod_init_container_resource_requests`로 따로 낸다.

## 상위 pod 5개(표본 최대값 순)

| 순위 | pod | 노드 | 표본 1 | 표본 2 | 표본 3 | 최대 | requests |
|---:|---|---|---:|---:|---:|---:|---:|
| 1 | `data/jt-kafka-combined-0` | A | 1.16 | 1.16 | 1.16 | 1.16 | 1.50 |
| 2 | `data/jt-kafka-entity-operator-7d657ddf89-lf4hr` | A | 0.46 | 0.46 | 0.46 | 0.46 | 0.50 |
| 3 | `argocd/argocd-application-controller-0` | B | 0.35 | 0.33 | 0.42 | 0.42 | 0.25 |
| 4 | `vault/vault-0` | A | 0.40 | 0.40 | 0.40 | 0.40 | 0.25 |
| 5 | `identity/authentik-server-97cb68c79-2ms2p` | A | 0.38 | 0.38 | 0.25 | 0.38 | 0.50 |

## 판정

| 항목 | 결과 | 내용 |
|---|---|---|
| gate-1 | PASS | kubectl found |
| gate-2 | PASS | KUBECONFIG set (single existing file) |
| gate-3 | PASS | context user is system:serviceaccount:kube-system:agent-view |
| ram-0 | PASS | 3 samples at 2026-12-24T05:39:12.172Z, 2026-12-24T05:49:12.258Z, 2026-12-24T05:59:12.330Z UTC (interval 600 s) |
| ram-1 | PASS | node A joshtech-api (role=platform) <= 9 GiB in all 3 sample(s): 6.99 / 6.89 / 6.85 GiB (7160Mi / 7053Mi / 7012Mi); max 6.99, mean 6.91 GiB |
| ram-2 | PASS | node B joshtech-cache (role=data) <= 8 GiB in all 3 sample(s): 3.18 / 3.17 / 3.25 GiB (3260Mi / 3246Mi / 3324Mi); max 3.25, mean 3.20 GiB |
| ram-3 | PASS | memory requests of non-terminal pods (spec.containers, kube_pod_container_resource_requests equivalent): node A joshtech-api 5.74 GiB (plan A14 ~8.6), node B joshtech-cache 3.95 GiB (plan A14 ~3.6); native sidecars: A 0.00, B 0.13 GiB; 44 pod(s) counted, 0 unscheduled, 4 container(s) without a memory request |
| ram-4 | PASS | top 5 pods by max memory over 3 sample(s): data/jt-kafka-combined-0 1.16 GiB (A); data/jt-kafka-entity-operator-7d657ddf89-lf4hr 0.46 GiB (A); argocd/argocd-application-controller-0 0.42 GiB (B); vault/vault-0 0.40 GiB (A); identity/authentik-server-97cb68c79-2ms2p 0.38 GiB (A) |
| place-1 | PASS | on node B joshtech-cache (role=data): cert-manager/cert-manager 1 pod(s), cert-manager/cert-manager-cainjector 1 pod(s), cert-manager/cert-manager-webhook 1 pod(s); pod template nodeSelector role=data |
| place-2 | PASS | on node B joshtech-cache (role=data): cnpg-system/cnpg-cloudnative-pg 1 pod(s); pod template nodeSelector role=data |
| place-3 | PASS | on node B joshtech-cache (role=data): cnpg-system/plugin-barman-cloud 1 pod(s); pod template nodeSelector role=data |
| oci-1 | SKIP | operator-only: JT_OCI_TENANCY_OCID is not set (svc-verify usage/budget reads need the tenancy OCID and a live svc-verify session) -- SKIP, not PASS |
| oci-2 | SKIP | operator-only: JT_OCI_TENANCY_OCID is not set (svc-verify usage/budget reads need the tenancy OCID and a live svc-verify session) -- SKIP, not PASS |
| oci-3 | SKIP | operator-only: JT_OCI_TENANCY_OCID is not set (svc-verify usage/budget reads need the tenancy OCID and a live svc-verify session) -- SKIP, not PASS |
