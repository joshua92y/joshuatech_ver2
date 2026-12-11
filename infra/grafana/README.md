# infra/grafana — Grafana Cloud 관측 자원(T099)

Grafana Cloud 스택(`https://joshuatech.grafana.net/`)의 대시보드 3 · 알림 규칙 13 · mute timing · contact point · 알림 정책을 OpenTofu로 선언한다. 지표 수집(Alloy · k8s-monitoring)은 platform-gitops `platform/monitoring/`(T098)이 맡는다.

## 파일

| 파일 | 내용 |
|---|---|
| `versions.tf` | provider 핀 — `grafana/grafana ~> 4.45.0` · `hashicorp/vault ~> 5.11.0`(infra/vault와 같은 핀) |
| `backend.tf` | 원격 상태 `joshuatech-tfstate` 버킷 · 키 `grafana/terraform.tfstate` |
| `providers.tf` | Vault 경로 locals · vault provider · 서비스 계정 토큰 ephemeral 읽기 · grafana provider |
| `data.tf` | Prometheus 데이터 소스 조회 · Discord webhook(Vault) |
| `variables.tf` | `grafana_url` · `prometheus_datasource_name` · `alert_email`(기본값 없음) · `runbook_base_url` |
| `alerting.tf` | 규칙 그룹 `jt-platform`(규칙 13 — `alert-rules.json`을 펼친다) · contact point `jt-platform` · mute timing `k3s-upgrade-window` · 알림 정책 |
| `alert-rules.json` | 규칙 13개의 이름 · 식 · 지속시간 · 요약 · `runbook_url`(저장소 상대 경로 `docs/runbooks/incident-response.md#<slug>` — annotation 값은 `runbook_base_url`을 앞에 붙인 절대 URL) |
| `dashboards.tf` · `dashboards/*.json` | 폴더 `jt-platform` · 대시보드 `jt-node-ram-budget` · `jt-pod-error-rate`(+ ESO ExternalSecret Ready 아님) · `jt-outbox-kafka` |
| `outputs.tf` | 폴더 uid · 대시보드 URL · 규칙 이름(비밀 없음) |
| `.terraform.lock.hcl` | provider 잠금(커밋 대상) |

## 알림 규칙

- 이름 · 식 · 임계 · 지속시간의 **정본은 plan §Observability & Rollback 알림 표 한 곳**이다. 이 디렉터리에는 표를 옮겨 적지 않는다 — `alert-rules.json`이 표를 PromQL로 옮긴 유일한 사본이고, `tests/scripts/grafana-config.tests.ps1`이 규칙마다 표의 행(조건 칸 원문 · 백틱 조각 · 지속시간)에 고정한다. 표에 지속시간이 없는 행은 `for = 0s`다.
- 평가: 질의 A = 조건이 들어 있는 PromQL(instant) → 식 B = `is_number($A) || is_nan($A) || is_inf($A)`(조건). A에 시리즈가 있으면 발화하고(값이 0이어도), A가 비면 정상(`no_data_state = OK`)이다. 지표가 끊겨 비는 경우는 `MetricsAbsent`(absent() 6개 — `label_replace`로 지표마다 따로 발화 · 각 30m)가 잡는다.
- `runbook_url` = `var.runbook_base_url`(기본값 `https://github.com/joshua92y/joshuatech_ver2/blob/main/`) + `docs/runbooks/incident-response.md#<slug>`(slug = 규칙 이름의 kebab-case — 약어 경계 포함, 예: `NodeMemoryHigh` → `node-memory-high`. 변환기는 `tests/scripts/runbooks.tests.ps1`과 같은 정의다). 앵커는 T114가 `incident-response.md`에 만든다.
  - 절대 URL은 승인 문면(저장소 상대 경로)과의 편차이고, 사용자가 2026-12-11에 유지를 결정했다(build-notes 기록 — 알림 메일 · Discord · Grafana UI에서 링크가 열려야 한다). 그래서 링크는 main에 그 문서가 있어야 산다 — 아래 「운영자 절차」 선행 조건.
- 노드 구분: `NodeMemoryHigh`는 `node_uname_info{nodename=…}`와 `instance`로 맞춰 노드 A = `joshtech-api`(9.5 GiB) · 노드 B = `joshtech-cache`(8.5 GiB)를 고른다. 이 조인이 비면 경보가 조용히 정상으로 남으므로 첫 apply 뒤 실측한다 — 아래 「라이브 실측(T096 인계)」.
- 업그레이드 창: 모든 규칙에 라벨 `team = platform`이 붙고, 그 라벨을 고르는 하위 정책에 mute timing `k3s-upgrade-window`(일요일 03:00–05:00 `Asia/Seoul`)가 걸린다. 창 안에서는 전송만 멈춘다.
- `grafana_notification_policy`는 조직의 알림 정책 트리 **전체**를 대체한다(루트 → `jt-platform`).

## 운영자 준비물(apply 전)

1. 스택 Grafana 서비스 계정(역할 Admin — research OBSERVABILITY-D10)과 토큰을 만든다. Viewer 계정(`joshuatech-grafana-viewer` — T096 검사용)과는 다른 계정이다.
2. Discord 채널 webhook을 만든다.
3. 선행 조건 — Vault deny 먼저(T099 보정 2026-12-11 · 리뷰 F1): `infra/vault/policies.tf`의 `eso-platform`에 `kv/data/platform/grafana-cloud/*` · `kv/metadata/platform/grafana-cloud/*` `["deny"]` 두 줄이 있다. `infra/vault`를 plan(기대: `vault_policy.this["eso-platform"]` 1건 update in-place · 0 to destroy) → 검토 → apply하고, `vault policy read eso-platform`으로 정책을 되읽어 그 deny 두 줄이 보인 **뒤에만** 4로 간다.
   - 이유: store `vault-platform`은 플랫폼 ns 12곳에 열려 있어, deny 없이 값을 쓰면 ExternalSecret 하나로 Admin 토큰 · webhook이 K8s Secret이 된다(data-model §8 「ESO 밖」).
   - glob `grafana-cloud/*`는 하위 경로만 덮는다 — Alloy가 ESO로 읽는 `kv/platform/grafana-cloud` 자체는 그대로 읽힌다(시험 `vault-deny-1`).
4. 두 값을 Vault kv v2(마운트 `kv`)에 쓴다 — 값은 화면 · argv · 파일 · 클립보드에 내지 않는다(JSON stdin · `-cas=0`, 저장소의 다른 운영자 블록과 같은 꼴):
   - `kv/platform/grafana-cloud/iac` — 키 `token`
   - `kv/platform/grafana-cloud/alerting` — 키 `discord_webhook_url`
5. plan을 돌리는 Vault 토큰에는 위 두 경로의 `read`와 child 토큰용 `auth/token/create`가 필요하다.

## 운영자 절차(plan · apply — 에이전트는 실행하지 않는다)

에이전트의 이 스택 검증은 `tests/scripts/grafana-config.tests.ps1`(정적 계약 · `fmt -check` · backend.tf를 뺀 임시 사본의 `init -backend=false` · `validate`)까지다.

선행 조건(T099 보정 2026-12-11 · 리뷰 F2): 알림의 `runbook_url`은 GitHub main의 절대 URL이다(위 「알림 규칙」). 그래서 **첫 apply는 `docs/runbooks/incident-response.md`와 앵커 13개가 main에 들어간 뒤에만 한다** — 그 전에 apply하면 13개 링크가 모두 404다. main 병합은 UD-1에 따라 따로 결정한다. 아래 판정 블록(읽기 전용)을 apply 블록과 따로, 먼저 돌린다. 판정은 제목 개수가 아니라 슬러그 집합을 본다(2026-12-11 보정): 이 checkout의 `alert-rules.json`에서 `runbook_url`의 `#` 뒤 슬러그 13개를 읽고, origin/main 판 문서에 슬러그마다 `#### <slug>` 줄이 정확히 하나인지 본다. 시험 `runbook-anchors`와 같은 규칙이다.

```powershell
# 판정(읽기 전용 — 첫 apply 전, 저장소 루트에서): 출력 두 줄(exit · slugs)이 모두 기대값일 때만 아래 apply 블록으로 간다.
git fetch origin main
git cat-file -e origin/main:docs/runbooks/incident-response.md; "incident-response.md on origin/main: exit=$LASTEXITCODE (기대 0)"
$slugs = @((Get-Content -Raw -Encoding utf8 infra/grafana/alert-rules.json | ConvertFrom-Json).rules | ForEach-Object { ($_.runbook_url -split '#', 2)[1] })
$doc = @(git show origin/main:docs/runbooks/incident-response.md | ForEach-Object { $_.TrimEnd() })
$bad = @($slugs | Where-Object { $h = "#### $_"; @($doc | Where-Object { [string]::Equals($_, $h, [StringComparison]::Ordinal) }).Count -ne 1 })
"slugs=$($slugs.Count) (기대 13) · 정확히 하나가 아닌 슬러그=[$($bad -join ', ')] (기대 빈 목록)"
```

```powershell
# 0. 새 창 시작 체크리스트(전사 끄기 — infra/vault/backend.tf 머리 절차 0과 같다)
# 1. 별도 창: kubectl -n vault port-forward svc/vault 18200:8200   (admin kubeconfig)
$env:VAULT_ADDR = 'http://127.0.0.1:18200'
$env:VAULT_TOKEN = (Read-Host -AsSecureString 'VAULT_TOKEN' | ConvertFrom-SecureString -AsPlainText)
$env:TF_VAR_alert_email = Read-Host 'alert e-mail'
$env:AWS_REQUEST_CHECKSUM_CALCULATION = 'when_required'; tofu -chdir=infra/grafana init
tofu -chdir=infra/grafana plan -out=t099.tfplan   # 첫 적용 기대: 8 to add / 0 to change / 0 to destroy
tofu -chdir=infra/grafana apply t099.tfplan
Remove-Item Env:VAULT_TOKEN ; Remove-Item infra/grafana/t099.tfplan
```

- 상태 파일에는 Discord webhook URL이 남는다(contact point 속성 · Vault data 소스 — provider에 write-only 속성이 없다). 서비스 계정 토큰은 ephemeral이라 남지 않는다.
- 정례 plan은 0 destroy여야 한다(.claude/rules/infra.md).

## 라이브 실측(T096 인계)

`NodeMemoryHigh`는 노드 A · B를 `* on(instance) group_left(nodename) node_uname_info{nodename=…}` 조인으로 가른다. 이 조인은 plan 표에 없는 새 의존이다. 규칙은 `no_data_state = OK`이고 `node_uname_info`는 `MetricsAbsent`의 6개 대상이 아니다. 그래서 조인이 비면 RAM 경보가 아무 알림 없이 영구히 정상으로 남는다(fail-open). 조인이 비는 경우는 `node_uname_info`가 T098 허용 목록에서 빠질 때, `uname -n`이 OCI hostname_label과 다를 때(FQDN 등), `instance` 라벨이 어긋날 때다.

첫 apply 뒤 T096에서 Grafana Explore(데이터 소스 `grafanacloud-joshuatech-prom` · instant 질의)로 아래를 단언하고 결과를 증거로 남긴다.

1. `count by (nodename) (node_uname_info{nodename=~"joshtech-api|joshtech-cache"})` → 정확히 2 시리즈(nodename 둘 · 값 각 1)
2. `(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) * on(instance) group_left(nodename) node_uname_info{nodename="joshtech-api"}` → 정확히 1 시리즈
3. `(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) * on(instance) group_left(nodename) node_uname_info{nodename="joshtech-cache"}` → 정확히 1 시리즈
4. 대시보드 `jt-node-ram-budget`의 stat 패널 2개(노드 A · 노드 B — 식은 2 · 3과 같다)가 값을 보인다. 1–3과 같은 증거에 함께 기록한다.

하나라도 어긋나면 규칙 · 대시보드를 고치기 전까지 `NodeMemoryHigh`는 감시 공백이다. 노드 재이미징 · 호스트 이름 변경 · T098 허용 목록 변경 뒤에도 다시 돈다. 시험 `readme-live-1`이 2 · 3의 질의를 규칙 식(임계를 뺀 조인)과 대시보드 stat 패널 식에 고정한다.

## 전제(T098 수집 범위)

규칙과 대시보드는 아래 지표가 Grafana Cloud에 도착한다고 전제한다. 이 가운데 `MetricsAbsent`가 지키는 것은 6개뿐이므로, 나머지는 T098의 허용 목록(allowlist) · 스크레이프 선언과 T096 검사로 확인한다.

- node-exporter: `node_memory_MemTotal_bytes` · `node_memory_MemAvailable_bytes` · `node_uname_info` · `node_filesystem_avail_bytes` · `node_filesystem_size_bytes` · textfile `platform_backup_last_success_timestamp`
- kubelet · cAdvisor: `kubelet_volume_stats_used_bytes` · `kubelet_volume_stats_capacity_bytes` · `container_memory_working_set_bytes`
- kube-state-metrics: `kube_resourcequota` · `kube_job_status_failed` · `kube_node_status_allocatable` · `kube_pod_container_resource_requests` · `kube_pod_container_status_restarts_total` · `kube_pod_status_ready` · `kube_pod_container_status_last_terminated_reason`
- 애플리케이션 · 플랫폼: `argocd_app_info` · `vault_core_unsealed` · `cnpg_collector_last_available_backup_timestamp` · `certmanager_certificate_expiration_timestamp_seconds` · `externalsecret_status_condition` · `outbox_pending` · `outbox_oldest_pending_seconds` · `outbox_dead_total` · `kafka_server_replicamanager_underreplicatedpartitions` · `traefik_service_request_duration_seconds_count`

## 검증

```powershell
pwsh -NoProfile -File tests/scripts/grafana-config.tests.ps1
```

하네스가 정적 계약과 tofu 셋(`fmt -check` · 임시 사본의 `init -backend=false` · `validate -json`)을 함께 돈다. 실제 디렉터리에서 `init`하지 않는 이유는 운영자가 S3 백엔드로 init한 뒤면 `-backend=false`도 백엔드 프로파일을 읽기 때문이다(tests/infra/tofu.tests.ps1 1b와 같은 방식).
