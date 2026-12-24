# Runbook: incident-response

> 알림 13개(FR-040)와 장애 시나리오(spec Edge Cases — 노드 A · 노드 B · LE 레이트 리밋 · Kafka 디스크 · Dragonfly · Workers 한도)의 **첫 대응** 런북이다. 알림의 식 · 임계 · 지속시간은 여기 적지 않는다 — 정의 정본은 [plan §Observability & Rollback 표](../../specs/003-platform-foundation/plan.md#observability--rollback) 한 곳이다. 아래 13개 앵커는 T099 알림 규칙 데이터(`infra/grafana/alert-rules.json`)의 `runbook_url`이 가리킨다 — 그 값은 저장소 상대 경로 `docs/runbooks/incident-response.md#<slug>`이고, 알림 annotation은 `runbook_base_url`(공개 저장소 main의 blob 루트 URL — `infra/grafana/variables.tf` · `alerting.tf`) + 이 경로다. **앵커 제목을 바꾸거나 옮기면 알림의 런북 링크가 죽는다**(`tests/scripts/runbooks.tests.ps1` ir-1–ir-6 · ir-10이 막는다).

## 알림 → 앵커 표

슬러그 규칙: 알림 이름(PascalCase) → kebab-case — 소문자 · 숫자 뒤의 대문자 앞, 그리고 대문자 연속(약어) 뒤 「대문자 + 소문자」 앞에 하이픈을 넣고 전부 소문자로 한다(`NodeMemoryHigh` → `node-memory-high` · `PVCUsageHigh` → `pvc-usage-high`). 정본 = `tests/scripts/runbooks.tests.ps1`의 `ConvertTo-Kebab`(정규식 둘 — 그 파일 머리 주석)이다. T099 `infra/grafana/alert-rules.json`의 `runbook_url`은 손으로 쓴 리터럴이고, 그 `#<slug>`가 이 함수의 결과와 같아야 한다 — ir-10이 대조하고, `tests/scripts/grafana-config.tests.ps1`도 rules-runbook으로 같은 대조를 하며 그 시험의 변환기 사본은 kebab-parity가 이 함수와 바이트 단위로 묶는다. 순서는 plan 표와 같다.

| 알림 규칙 | 앵커(`runbook_url`의 `#<slug>`) | 첫 확인 | 이어지는 문서 |
|---|---|---|---|
| `NodeMemoryHigh` | [#node-memory-high](#node-memory-high) | 노드별 상위 pod · 축출 이벤트 | [ram-budget.md](ram-budget.md) |
| `ArgoAppOutOfSync` | [#argo-app-out-of-sync](#argo-app-out-of-sync) | 어느 Application · 마지막 sync 메시지 | [rollback.md](rollback.md) |
| `ArgoAppUnhealthy` | [#argo-app-unhealthy](#argo-app-unhealthy) | 비정상 리소스 · 이벤트 · ExternalSecret | [secret-rotation.md](secret-rotation.md) |
| `CnpgBackupStale` | [#cnpg-backup-stale](#cnpg-backup-stale) | Backup CR · WAL 아카이브 · 자격 Secret | [restore-drill.md](restore-drill.md) §1 |
| `PlatformBackupStale` | [#platform-backup-stale](#platform-backup-stale) | 노드 A 타이머 · 저널 · textfile · 버킷 | [rollback.md](rollback.md) · [vault-unseal.md](vault-unseal.md) §7 |
| `PvcUsageHigh` | [#pvc-usage-high](#pvc-usage-high) | 어느 PVC인가 · 노드 디스크 | [Kafka 디스크 포화](#kafka-디스크-포화) |
| `VaultSealed` | [#vault-sealed](#vault-sealed) | **재시작 금지** · seal-status | [vault-unseal.md](vault-unseal.md) §1–§3 |
| `CertExpiringSoon` | [#cert-expiring-soon](#cert-expiring-soon) | Certificate · Order · Challenge 상태 | [LE 레이트 리밋](#le-레이트-리밋) |
| `QuotaNearLimit` | [#quota-near-limit](#quota-near-limit) | ResourceQuota · Pending pod | [ram-budget.md](ram-budget.md) |
| `NodeDiskLow` | [#node-disk-low](#node-disk-low) | `df` · 이미지 · 저널 · local-path | [rollback.md](rollback.md) |
| `OutboxOldestPending` | [#outbox-oldest-pending](#outbox-oldest-pending) | relay 컨테이너 로그 · Kafka 상태 | [Kafka 디스크 포화](#kafka-디스크-포화) |
| `MetricsAbsent` | [#metrics-absent](#metrics-absent) | 어느 지표가 끊겼나 · 스크레이프 경로 | [break-glass.md](break-glass.md) |
| `UpgradeJobFailed` | [#upgrade-job-failed](#upgrade-job-failed) | disabled 라벨 먼저 · cordon 해제 | [bootstrap.md](bootstrap.md) §6 · [rollback.md](rollback.md#k3s-롤백) |

## 목적

- 알림을 받은 운영자가 **알림 하나 → 이 문서의 앵커 하나**로 바로 와서, 판정(무엇이 깨졌나) → 첫 조치(더 나빠지지 않게) → 넘김(정본 런북)을 한 화면에서 끝내게 한다.
- spec Edge Cases의 장애 시나리오 6개(노드 A · 노드 B · LE 레이트 리밋 · Kafka 디스크 포화 · Dragonfly 유실 · Workers 한도)의 복구 순서를 고정한다.
- 월간 점검(담당 · 주기 · T114의 네 항목 + M5 · M6)을 한 곳에 둔다(T114 — `secret-rotation.md`가 아니라 이 문서에 둔다).

## 전제

- **사람 · 자격**(운영자 워크스테이션 · PowerShell 7):
  - agent-view kubeconfig(조회 전용 · 8시간 — `view` + `agent-view-extra` · `pods/portforward`는 ns `vault` · `data` · `identity`만) · admin kubeconfig(운영자만 — 변경 · `exec` · Secret) · `oci` CLI `svc-verify` 세션(60분 · 읽기만) · cloudflared Access 경유 `ssh-a` · `ssh-b` · Grafana Cloud(알림 상세 · Explore).
  - `(agent-view 가능)` 표시는 조회 전용 확인이다. `--kubeconfig <admin kubeconfig>`가 붙거나 `ssh`로 노드에 들어가는 명령은 **운영자 전용**이다 — 에이전트는 실행하지 않는다(`.claude/rules/infra.md`).
  - 창 표기 · 비밀 위생은 [vault-unseal.md](vault-unseal.md) §0과 같다(창 A 터널 · 창 B admin kubectl · 창 C port-forward · 창 D vault CLI).
- **알림 경로**: 알림 규칙 13개 · mute timing · contact point(이메일 + Discord)는 T099(`infra/grafana/`)가 선언한다. 업그레이드 창(일요일 03:00–05:00 KST)에는 mute timing이 통지를 미룬다 — 창 안에서 생긴 알림은 창이 끝난 뒤 온다.
- **기록**: 사고마다 아래 「검증」의 기록 표에 한 행을 남긴다. 값(토큰 · 비밀번호)은 어디에도 적지 않는다.
- **자리표시자**: `<app>` = Argo Application 이름 · `<ns>` = 네임스페이스 · `<pod>` = 파드 이름 · `<node>` = Node 이름 · `<admin kubeconfig>` = 운영자 admin kubeconfig 경로(문서에 적지 않는다).

## 절차

### 알림별 대응

공통 첫 단계: 알림 상세(Grafana)에서 **레이블**(노드 · 네임스페이스 · PVC · 컴포넌트)과 **조건 쿼리**를 본다. 조건 쿼리를 Explore로 열면 어느 시리즈가 걸렸는지 보인다 — 식을 이 문서에 다시 적지 않는 이유다(정본은 plan 표).

#### node-memory-high

- **알림** `NodeMemoryHigh` — 노드 RAM 사용이 예산선을 넘었다(조건 = plan 표). 예산 자체는 SC-005(노드 A ≤ 9 GiB · 노드 B ≤ 8 GiB)이고 계상과 완화 순서는 [ram-budget.md](ram-budget.md)다.
- **영향**: 노드 A면 kubelet 축출 → Kafka · Authentik · Vault 재시작 위험(Vault 재시작은 KMS 장애 창이면 CrashLoop — [vault-unseal.md](vault-unseal.md) §2). 노드 B면 CNPG `pg-main` OOM 위험(전 pod NotReady — [노드 B 장애](#노드-b-장애)).
- **확인(agent-view 가능)**: `kubectl top nodes` · `kubectl top pods -A --sort-by=memory | Select-Object -First 15` · `kubectl get events -A --field-selector reason=Evicted` · `kubectl get pods -A -o wide | Select-String 'OOMKilled|Evicted'`.
- **조치**: 일시 급증(배포 · PreSync migrate Job · 백업 창 02:00–02:40 KST)이면 끝난 뒤 다시 본다. 상시 초과면 [ram-budget.md](ram-budget.md) 「절차」의 완화 순서다. 노드 drain · pod 강제 삭제는 하지 않는다(단일 서버라 drain = 플랫폼 정지).

#### argo-app-out-of-sync

- **알림** `ArgoAppOutOfSync` — Application이 git(platform-gitops)과 다르게 남아 있다(조건 = plan 표).
- **원인 후보**: ① 수동 `kubectl` 변경이 selfHeal 없는 앱에 남음 ② 머지된 PR의 sync 실패(재시도 소진) ③ operator · ESO가 쓰는 필드의 diff(서버 측 diff · `ServerSideApply` 누락 — plan A11).
- **확인(agent-view 가능)**: `kubectl -n argocd get applications -o custom-columns='N:.metadata.name,S:.status.sync.status,H:.status.health.status'` · `kubectl -n argocd get application <app> -o jsonpath='{.status.operationState.phase} {.status.operationState.message}'`. 재시도 횟수는 Events에 없다 — `.status.operationState.retryCount`와 `argocd-application-controller` 로그로 본다. 렌더 diff는 운영자 `argocd app diff <app>`(SSO 로그인) 또는 gitops PR의 렌더링 diff 코멘트.
- **조치**: ① → git이 정본이다. 수동 변경이 필요한 것이었으면 PR로 올리고, 아니면 앱을 Sync해 git 값으로 되돌린다. ② → 실패 메시지의 원인을 고친 새 PR 또는 그 PR의 revert([rollback.md](rollback.md)). ③ → 해당 Application의 `ServerSideApply=true` · `ignoreDifferences` 점검 PR.

#### argo-app-unhealthy

- **알림** `ArgoAppUnhealthy` — Application health가 정상 밖이다(상태 목록 · 지속시간 = plan 표).
- **확인(agent-view 가능)**: `kubectl -n argocd get application <app> -o yaml`의 `status.resources`(health가 Healthy가 아닌 리소스) → `kubectl -n <ns> get events --sort-by=.lastTimestamp | Select-Object -Last 20` · `kubectl -n <ns> describe pod <pod>` · `kubectl -n <ns> get externalsecret`(Ready가 아니면 `SecretSyncedError`).
- **조치**: ExternalSecret 실패면 Vault 경로 · 키 · store ↔ 위치(`.claude/rules/infra.md` ExternalSecret 규칙)와 [secret-rotation.md](secret-rotation.md) 매트릭스의 경로를 대조한다. 이미지 pull 실패면 overlay의 digest. CRD가 늦게 생긴 순서 문제(Unknown)면 root app만 다시 동기화한다(spec Edge Cases 「Argo sync-wave 교착」).
- Vault가 sealed라 ESO가 못 읽는 것이면 [vault-sealed](#vault-sealed)가 먼저다.

#### cnpg-backup-stale

- **알림** `CnpgBackupStale` — `pg-main`의 마지막 사용 가능한 베이스 백업이 오래됐다(조건 = plan 표). 예약은 `ScheduledBackup` 매일 02:00 KST다.
- **지표**(T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9): (근거 = prom-11 · prom-5) 조건의 지표는 plan 표에 적힌 in-core `cnpg_collector_last_available_backup_timestamp`가 아니라 barman-cloud 플러그인이 기록하는 `barman_cloud_cloudnative_pg_io_last_available_backup_timestamp`다 — 백업을 플러그인이 만들어 in-core 값은 0에 머문다(편차 기록 = `infra/grafana/README.md` 「알림 규칙」). 알림 레이블 `namespace` · `pod`는 그 지표를 내는 CNPG 인스턴스 pod다. Explore에서 볼 때도 플러그인 지표를 본다 — in-core 지표가 0인 것은 고장이 아니다.
- **영향**: RPO는 WAL 아카이브(`archive_timeout 300` — ≤ 5분)가 지키지만, 복구 시간(베이스 + WAL 재생)이 늘고 보존 30일 끝의 복구 지점이 사라질 수 있다.
- **확인(agent-view 가능)**: `kubectl -n data get scheduledbackup` · `kubectl -n data get backup --sort-by=.metadata.creationTimestamp` · `kubectl -n data get cluster pg-main -o jsonpath='{.status.conditions[?(@.type=="ContinuousArchiving")].status}'` · `kubectl -n data get externalsecret`(자격 Secret `oci-s3-backup`). 실패 Backup이면 `kubectl -n data get backup <name> -o jsonpath='{.status.error}'`.
- **조치**: 원인(자격 · 버킷 · 외부 443 정책 · 노드 B CPU)을 고친 뒤 수동 Backup으로 복구 지점을 새로 만든다 — [restore-drill.md](restore-drill.md) §1-4. 데이터를 되살려야 하면 restore-drill §2 시나리오 선택표.

#### platform-backup-stale

- **알림** `PlatformBackupStale` — 노드 A `platform-backup.sh`의 성분별(K3s · Vault) 성공 시각(textfile 지표 `platform_backup_last_success_timestamp`)이 오래됐다(조건 = plan 표).
- **레이블**(T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9): (근거 = prom-9) textfile 파일은 `component="k3s"` · `component="vault"`를 쓰지만 Grafana에서는 그 라벨이 `exported_component`로 보인다 — Alloy가 대상 라벨 `component`(= `metrics`)를 붙이고 `honor_labels`가 기본값 false라 수집 때 이름이 바뀐다. 알림 레이블과 Explore 선택자는 `exported_component`로 본다(예: `platform_backup_last_success_timestamp{exported_component="vault"}`) — 그 지표의 `component`는 늘 `metrics`다.
- **영향**: K3s 롤백 · Vault 복원의 복원점이 낡는다([rollback.md](rollback.md) · [vault-unseal.md](vault-unseal.md) §7). SUC `prepare` 게이트가 같은 스크립트이므로 다음 업그레이드 창도 멈춘다(그것이 의도다).
- **확인(운영자)**: `ssh ssh-a "systemctl list-timers platform-backup.timer --no-pager; sudo journalctl -u platform-backup.service --since -2d --no-pager | tail -n 40"` · `ssh ssh-a "cat /var/lib/node_exporter/textfile_collector/platform_backup_k3s.prom /var/lib/node_exporter/textfile_collector/platform_backup_vault.prom"` · 버킷(`svc-verify`): `oci --profile svc-verify --auth security_token os object list --bucket-name joshuatech-backup-platform --prefix k3s/ --query 'data[].name' --output table`(`vault/`도 같은 꼴).
- **조치**: 저널의 실패 줄로 원인(인스턴스 프린시펄 · age 공개키 · Vault 성분의 port-forward · 디스크)을 고친 뒤 수동 실행 `ssh ssh-a "sudo /usr/local/bin/platform-backup.sh"`(멱등 — 새 ts 객체가 하나 더 생길 뿐). 한 성분만이면 `--components k3s`(또는 `vault`). 지표 자체가 없으면 [metrics-absent](#metrics-absent).

#### pvc-usage-high

- **알림** `PvcUsageHigh` — PVC 사용률이 임계를 넘었다(조건 = plan 표). 알림 레이블의 `namespace` · `persistentvolumeclaim`이 대상이다.
- **확인**: `kubectl get pvc -A`(agent-view 가능) · 저장소는 local-path라 노드 디스크와 같이 본다: 운영자 `ssh ssh-b "df -h /var/lib/rancher/k3s/storage"`(노드 A면 `ssh-a`).
- **조치**: Kafka 브로커 PVC면 [Kafka 디스크 포화](#kafka-디스크-포화). CNPG `pg-main`이면 WAL 적체(아카이브 실패 — [cnpg-backup-stale](#cnpg-backup-stale)과 함께 본다)가 먼저다. local-path 프로비저너는 볼륨 확장을 지원하지 않는다 — 용량 증설은 새 PVC + 데이터 이전의 계획 작업이다(사용자 결정).

#### vault-sealed

- **알림** `VaultSealed` — Vault가 sealed다(조건 = plan 표).
- **첫 규칙 — pod를 재시작하지 않는다**: KMS 장애 창에서 Vault를 재시작하면 CrashLoop로 바뀐다([vault-unseal.md](vault-unseal.md) §2). ESO는 마지막 Secret을 유지하므로 이미 도는 pod는 계속 돈다 — 이 창에서는 롤아웃 · 재시작 · 노드 재부팅을 미룬다.
- **확인(agent-view 가능)**: 창 C `kubectl -n vault port-forward svc/vault 18200:8200` → `curl.exe -s http://127.0.0.1:18200/v1/sys/seal-status` → [vault-unseal.md](vault-unseal.md) §1 해석표.
- **조치**: 해석표의 갈래 그대로 — KMS 일시 장애면 §2(대기) · 진단은 §3 순서 · KMS 키가 Pending Deletion이면 즉시 삭제 취소(§6). Vault 지표 자체가 사라졌으면 [metrics-absent](#metrics-absent)가 함께 뜬다.

#### cert-expiring-soon

- **알림** `CertExpiringSoon` — 인증서 만료가 가깝다(조건 = plan 표). cert-manager의 정상 갱신(`renewBeforePercentage: 33`)이 이미 실패하고 있다는 뜻이다.
- **확인(agent-view 가능)**: `kubectl get certificate -A` · `kubectl -n kube-system describe certificate <name>` · `kubectl get certificaterequest,order,challenge -A` · `kubectl -n cert-manager logs deploy/cert-manager --since=24h | Select-String -Pattern 'error|rateLimited|too many'`.
- **조치**: DNS-01 자격(Cloudflare DNS 토큰 — [secret-rotation.md](secret-rotation.md) 매트릭스) · Cloudflare 존 레코드 · 레이트 리밋을 가른다. 레이트 리밋이면 [LE 레이트 리밋](#le-레이트-리밋). **Certificate를 지우고 다시 만들지 않는다**(새 주문 = 한도 소비).

#### quota-near-limit

- **알림** `QuotaNearLimit` — 네임스페이스 ResourceQuota 사용이 hard에 가깝다(조건 = plan 표).
- **영향**: 새 pod(롤아웃 maxSurge 1 · PreSync migrate Job)가 Pending이 되어 배포가 멈춘다(spec Edge Cases 「dev 네임스페이스 quota 소진」).
- **확인(agent-view 가능)**: `kubectl get resourcequota -A` · `kubectl -n <ns> describe resourcequota` · `kubectl -n <ns> get pods --field-selector=status.phase=Pending`.
- **조치**: 끝난 Job · 실패 pod가 자리를 잡고 있으면 운영자가 정리한다(admin). 템플릿 requests가 과하면 그 pod의 deploy/base 수정 PR. quota 상향은 노드 예산([ram-budget.md](ram-budget.md)) 대조 뒤 gitops PR이다.

#### node-disk-low

- **알림** `NodeDiskLow` — 노드 루트 파일 시스템 여유가 적다(조건 = plan 표).
- **확인(운영자)**: `ssh ssh-a "df -h /; sudo du -xsh /var/lib/rancher/k3s/agent/containerd /var/lib/rancher/k3s/storage /var/log 2>/dev/null; sudo journalctl --disk-usage"`(노드 B면 `ssh-b`).
- **조치**: kubelet 이미지 GC가 먼저 돈다. 그래도 모자라면 운영자가 `ssh ssh-a "sudo k3s crictl rmi --prune"`(쓰지 않는 이미지만) · `ssh ssh-a "sudo journalctl --vacuum-time=7d"`. local-path PVC가 원인이면 [pvc-usage-high](#pvc-usage-high). 부트 볼륨 확장은 OpenTofu 계획 작업이다(`tofu plan` destroy 0 — [rollback.md](rollback.md)).
- `platform-backup.sh`는 번들을 노드 A 임시 디렉터리에서 만들므로 디스크가 모자라면 [platform-backup-stale](#platform-backup-stale)이 뒤따를 수 있다.

#### outbox-oldest-pending

- **알림** `OutboxOldestPending` — outbox에 오래 남은 이벤트가 있다 — relay가 Kafka로 못 보내고 있다(조건 = plan 표).
- **영향**: 이벤트 소비가 늦어진다. outbox가 원천이므로 유실은 아니다(contracts/events.md).
- **확인(agent-view 가능)**: `kubectl -n jt-prod logs deploy/identity-admin -c relay --since=30m | Select-Object -Last 40` · `kubectl -n data get kafka,kafkatopic,kafkauser` · `kubectl -n data get pods`(브로커 Ready).
- **조치**: 브로커 · 디스크 문제면 [Kafka 디스크 포화](#kafka-디스크-포화). SCRAM 자격 실패면 [secret-rotation.md](secret-rotation.md) 매트릭스의 Kafka SCRAM 행. relay가 회복하면 적체는 저절로 빠진다 — 수동으로 outbox 행을 지우지 않는다.

#### metrics-absent

- **알림** `MetricsAbsent` — 핵심 지표 6개(조건 6개 = plan 표) 가운데 하나 이상이 끊겼다. 지표가 끊기면 그 지표의 알림은 조용히 통과하므로 이 알림이 다른 알림보다 먼저다.
- **확인**: 알림 상세에서 참인 조건을 찾는다 → 그 지표의 원천으로 간다: outbox = relay 컨테이너(9464) · 플랫폼 백업 = 노드 A textfile · Vault = Vault telemetry · CNPG = barman-cloud 플러그인 지표 `barman_cloud_cloudnative_pg_io_last_available_backup_timestamp`(CNPG 인스턴스 pod — in-core `cnpg_collector_last_available_backup_timestamp`가 아니다 · T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9) · 인증서 = cert-manager · Argo = argocd 지표. 공통 경로는 Alloy다: `kubectl -n monitoring get pods`(agent-view 가능) · 지표 수집 = `kubectl -n monitoring logs statefulset/k8s-monitoring-alloy-metrics -c alloy --since=30m`(노드 A 싱글턴 — 스크레이프 · remote_write 오류) · 로그 수집 = `kubectl -n monitoring logs ds/k8s-monitoring-alloy-logs -c alloy --since=30m`.
- **조치**: 원천이 죽었으면 그 컴포넌트의 알림 절 · 런북으로, 원천이 살아 있으면 스크레이프 경로(`monitoring` → 대상 ns NetworkPolicy 행 — contracts/network-policy.md 매트릭스)를 본다. 노드 A 전체가 조용하면 [노드 A 장애](#노드-a-장애). 경로를 고친 뒤 조건 지속시간이 지나야 해제된다.

#### upgrade-job-failed

- **알림** `UpgradeJobFailed` — system-upgrade-controller(ns `system-upgrade`)의 업그레이드 Job이 실패했다(조건 = plan 표).
- **먼저 할 일**: [bootstrap.md](bootstrap.md) §6 「실패 시」 순서 그대로 — ① 실패한 노드에 `plan.upgrade.cattle.io/<plan>=disabled` 라벨(실패 Plan은 Plan이 바뀌는 순간 창 밖에서 즉시 다시 돈다 — 라벨이 재트리거보다 먼저다) ② `SchedulingDisabled`면 `kubectl uncordon <node>` ③ 원인(prepare = 백업 실패 · upgrade = 바이너리 교체 실패) ④ 라벨 제거는 창 직전이나 창 안에서. 전부 운영자(admin)다.
- **확인(agent-view 가능)**: `kubectl -n system-upgrade get plans -o custom-columns='N:.metadata.name,LATEST:.status.latestVersion,APPLYING:.status.applying'` · `kubectl -n system-upgrade get jobs,pods` · `kubectl get nodes -o wide`.
- **조치**: 업그레이드된 판에서 회귀가 있어 되돌려야 하면 [rollback.md](rollback.md#k3s-롤백) — `rancher/k3s-upgrade`는 다운그레이드를 거부하므로 Plan `version`을 낮추는 것으로는 되돌아가지 않는다.

### 시나리오별 대응

#### 노드 A 장애

- **증상**: 컨트롤 플레인 · Kafka · Authentik · Vault가 함께 내려간다. 정적 사이트는 Workers에서 계속 서빙되고 BFF는 503, 노드 B의 Postgres는 살아 있다(spec Edge Cases — 단일 서버 K3s의 수용된 장애 도메인).
- **순서**(운영자):
  1. 인스턴스 상태: `oci --profile svc-verify --auth security_token compute instance list --compartment-id <tenancy> --query 'data[].{n:"display-name",s:"lifecycle-state"}' --output table`.
  2. 재부팅(OCI 콘솔 Reboot — 운영자). 부팅이 안 되면 [bootstrap.md](bootstrap.md) §6 「부팅 실패 복구 경로」(직렬 콘솔 · Reset · 직전 커널).
  3. 올라오면 T048 재부팅 순서로 확인한다: Vault 자동 unseal(seal-status · [vault-unseal.md](vault-unseal.md) §1) → `kubectl get clustersecretstore`(5개 READY) → Argo Application 재동기화(`kubectl -n argocd get applications` — 전부 Synced Healthy) → ExternalSecret 갱신.
  4. 하네스: `pwsh -NoProfile -File tests/platform/cluster.tests.ps1`(agent-view · svc-verify 세션).
- cloudflared 터널까지 죽어 kubectl · SSH 경로가 없으면 [break-glass.md](break-glass.md)(22 임시 개방). 데이터스토어가 상했으면 [rollback.md](rollback.md#k3s-롤백).

#### 노드 B 장애

- **증상**: CNPG 단일 인스턴스라 모든 pod가 NotReady(`/ready`는 DB만 본다)가 되고, Authentik · OpenFGA도 DB를 잃어 로그인 · 교환이 안 된다. 정적 사이트는 계속 서빙된다.
- **재부팅으로 끝나는 경우**: 재부팅(운영자) → 노드 Ready → local-path PVC `pg-main-1`에서 CNPG가 그대로 재기동한다. 확인은 [restore-drill.md](restore-drill.md) §7의 P1(상태) · P3(WAL 아카이브) · `kubectl -n argocd get applications`.
- **PVC 손실(디스크 · 재이미지 · 부트 볼륨 교체)**: [restore-drill.md](restore-drill.md) §3 전체 PITR(재해 복구 전용 — RPO ≤ 5분, `archive_timeout 300`). 재이미지한 노드 B의 같은 이름 재조인은 restore-drill §10 VD-14.
- Dragonfly(노드 B)도 함께 내려간다 — 재기동 뒤 [Dragonfly 유실](#dragonfly-유실)을 확인한다.

#### LE 레이트 리밋

- **배경**: 와일드카드 인증서는 kube-system에 1장(Traefik `TLSStore default`)뿐이라 같은 SAN 조합의 주간 발급 한도는 그 1장에만 걸린다(plan A3).
- **절차**:
  1. **Certificate를 지우거나 다시 만들지 않는다** — 새 주문마다 한도를 쓴다.
  2. 원인 진단은 staging 발급자로 한다(staging 한도는 넉넉하다 — `bootstrap.md` §3의 staging → prod 승격 선례).
  3. Order · Challenge의 문구가 레이트 리밋이면(`rateLimited` · `too many certificates`) 한도 창이 풀릴 때까지 기다린다. 지금 인증서가 유효한 동안은 서비스 영향이 없다.
  4. 만료가 한도 해제보다 먼저 올 것 같으면 사용자에게 보고한다(대안 = 다른 SAN 조합의 Certificate — 계약 · gitops 변경이 필요하다).
- 감시는 [cert-expiring-soon](#cert-expiring-soon) 알림이다.

#### Kafka 디스크 포화

- **배경**: 보존 7일 · 파티션 3으로 상한을 둔다. `PvcUsageHigh`가 먼저 알리고, outbox가 원천이므로 포화는 유실이 아니라 지연으로만 나타난다 — `OutboxOldestPending`이 지연을 알린다(spec Edge Cases).
- **절차**:
  1. 브로커 PVC 사용과 토픽별 크기를 본다: `kubectl -n data get kafkatopic -o custom-columns='N:.metadata.name,R:.spec.config.retention\.ms,P:.spec.partitions'` · 운영자 `ssh ssh-b "df -h /var/lib/rancher/k3s/storage"`(브로커가 노드 A면 `ssh-a`).
  2. 보존이 과한 토픽이 원인이면 gitops KafkaTopic의 보존을 줄이는 PR(운영자 머지) — 브로커가 세그먼트를 지워 공간이 돌아온다.
  3. 브로커가 디스크 가득으로 멈췄으면 relay는 재시도하고 outbox가 쌓인다. 공간이 돌아오면 저절로 재개된다 — outbox 행을 손으로 지우지 않는다.
  4. local-path는 볼륨 확장이 없다 — 증설은 계획 작업(사용자 결정).

#### Dragonfly 유실

- **배경**: 정상 종료 · 재시작은 종료 시 스냅샷과 5분 주기 스냅샷으로 거부 목록이 복원되므로 창이 없다. 유실 창은 **비정상 종료**(OOM · SIGKILL · 스냅샷 저장 실패)에만 생기고, 그때 최대 access TTL(5분) 동안 폐기 전 토큰이 통과할 수 있다.
- **보정 장치(정본 spec Edge Cases · FR-024)**: identity-admin의 **30 s** Celery beat가 **센티널 키에 의존하지 않고 무조건** `SessionRevocationLog(expires_at > now())`를 `SET … EX <remaining>`으로 재적용한다(멱등). 기동 시에도 같은 재적용을 한다(DB 재생 — Kafka 재생이 아니다). 그래서 창의 상한은 **다음 tick(최대 30 s) + 워커가 먼저 받은 작업들의 마감(대조 120 s · 위임 한 시도 20 s씩 — 평시 0–1건) + 워커 재접속**이다 — 상한의 정의는 [data-model §3](../../specs/003-platform-foundation/data-model.md#3-sessionrevocationlog정본-db--sessionrevocationdragonfly-파생-캐시--소유-identity-admin) 「유실 창」 · [contracts/denylist.md](../../specs/003-platform-foundation/contracts/denylist.md#쓰기-규약-identity-admin만) 「유실 창」. 보통은 30 s 안에 돌아오지만, 30 s를 넘겼다는 것만으로 이상 신호는 아니다(워커가 앞선 작업을 마치는 중일 수 있다). `denylist:epoch` 센티널 키는 쓰지 않으므로 찾지 않는다.
- **절차**:
  1. 재시작 원인: `kubectl -n data get pods` · `kubectl -n data describe pod <dragonfly pod>`(OOMKilled · 종료 사유) — agent-view 가능.
  2. beat가 도는지: `kubectl -n jt-prod get deploy identity-admin-celery` · `kubectl -n jt-prod logs deploy/identity-admin-celery --since=10m | Select-Object -Last 40`(재적용 작업이 30 s마다 실행된다).
  3. beat가 멈춰 있으면 그것이 사고다 — 거부 목록이 비어 있는 동안 폐기된 세션이 통과한다. celery Deployment를 복구할 때까지 사용자에게 보고한다.
  4. OOM이 반복되면 [ram-budget.md](ram-budget.md)(노드 B 예산)와 Dragonfly 메모리 한도 PR.

#### Workers 한도

- **배경**: Workers Free 한도는 두 축이다 — ① **일 요청 수**: 넘으면 그날 Worker를 거치는 요청이 429/1027로 실패한다(정적 자산은 한도 밖) ② **호출당 CPU 10 ms**: 일 한도가 아니라 요청 하나의 한도이고, 넘으면 **그 요청만** 1102로 실패한다. 커스텀 도메인의 실제 초과 동작은 VD-8로 관찰만 하고 의도적으로 넘기지 않는다(spec Edge Cases).
- **완화책은 VD-2 실측 결과에 따른다**(T093 — 결과는 tasks T093 줄과 `report.md`):
  - 옵션 A(임시 Cache Rule에서 `cf-cache-status: HIT` + Workers 요청 수 불변이 확인된 경우): Cache Rule을 유지한다 — 초과 시 그 규칙이 켜져 있는지 · 쿠키 조건이 맞는지부터 본다.
  - 옵션 B(효과 없음): 프리렌더 HTML 자산화(`/ko` · `/en` · `/ja`를 `.open-next/assets`로) — 자산 요청은 한도 밖이다.
  - T093 결과가 정해지기 전에는 기본 가정(Cache Rule 미생성)이다.
- **절차**: ① 주간 `tests/platform/workers-usage.tests.ps1`(T097 — 운영자 주 1회 · 첫 실행 2026-12-24 `2 passed`) 결과로 추세를 본다 — (T101 보정 2026-12-24) Cloudflare Notifications의 요청 수 기준 "Workers usage" 알림은 Free 플랜에 없어서(운영자 확인) 이 주간 검사가 유일한 감시 수단이다. 검사가 GraphQL 오류로 FAIL하면 같은 스크립트의 `-Introspect`(스키마 이름만 · 데이터 0)로 데이터셋 · 필드 이름이 바뀌었는지 먼저 본다 ② `Next-Router-Prefetch` 폭주(RSC prefetch 루프 — `e2e/hello.spec.ts` 가드)가 원인인지 가른다 ③ `/api/auth/*` · `/if/flow/*` 남용은 Rate Limiting rule이 막는다 ④ 초과가 반복되면 Workers Paid 검토를 사용자에게 올린다(ADR 0004 탈출구).

### 월간 점검

- **담당**: 운영자(1인). **주기**: 매월 1회 — 그달 첫 일요일 업그레이드 창 사후 확인([bootstrap.md](bootstrap.md) §6)에 이어서 한다. 결과는 아래 「검증」 기록 표에 한 행(항목별 OK · 조치)으로 남긴다.

| # | 항목 | 방법 | 판정 |
|---|---|---|---|
| M1 | `tofu plan` drift 확인 | `tofu -chdir=infra/oci plan` · `tofu -chdir=infra/cloudflare plan` · `tofu -chdir=infra/vault plan`(T099 뒤 `infra/grafana`도) — 운영자 자격 | 전부 `No changes` · destroy 0. drift가 있으면 원인을 찾고 PR로 맞춘다(`infra/oci`의 `break_glass_ssh[0]` delete는 PR이 아니라 M6) |
| M2 | `workers-usage` 주간 검사 결과 종합 | 지난 4주의 `tests/platform/workers-usage.tests.ps1` 실행 기록(`report.md`) | 주 1회 빠짐없음 · 일 요청 수 · 변환 수가 한도 대비 여유 — 추세가 오르면 [Workers 한도](#workers-한도) |
| M3 | 시크릿 회전 캘린더 대조 | [secret-rotation.md](secret-rotation.md) 「캘린더」의 다음 60일 기한 | 기한이 든 항목의 회전 일정을 잡았다 |
| M4 | 백업 복호화 리허설 여부 | 이번 달 `scripts/backup-verify.ps1` 실행 기록이 있는가 — 없으면 실행(최신 `.age` 2개 · `PRAGMA integrity_check` · `raft snapshot inspect` — 무결성 검증이지 복원 실연이 아니다) | `N passed, 0 failed` |
| M5 | 백업 오브젝트 나이 · lifecycle 만료 | `svc-verify`로 `joshuatech-backup-platform`의 `k3s/` · `vault/` 가장 오래된 객체 나이(보존 7일 · 30일)와 이전 버전 정리(VD-6) | 보존을 넘긴 객체가 남아 있지 않다 |
| M6 | break-glass 22 창이 열린 채 남지 않았다([break-glass.md](break-glass.md) — O2 `finally`와 C1 · C2가 둘 다 못 돈 경우의 안전망 · T114 보정 2026-12-14) | M1의 정기 `tofu -chdir=infra/oci plan`(변수 `break_glass_ssh_cidr` 없이 — 셸 `TF_VAR_` · tfvars에도 없이)에서 `oci_core_network_security_group_security_rule.break_glass_ssh[0]`의 delete를 찾는다 + 교차 확인 — 운영자 프로파일 **읽기**(`svc-verify` 정책에는 network 읽기가 없다 — [bootstrap.md](bootstrap.md) §0 표 ③): `$NSG = tofu -chdir=infra/oci output -raw nsg_cluster_id` → `oci network nsg rules list --nsg-id $NSG --query 'length(data)'` · ``oci network nsg rules list --nsg-id $NSG --query 'length(data[?description==`break-glass temp ssh (remove me)`])'`` | delete 0 · `nsg-cluster` 규칙 수 = 1(선언 규칙 `cluster_self_all` 하나) · description 규칙 0. delete가 보이면 창이 열린 채 남은 것이다 — break-glass C1 → C2(다른 drift가 판정을 막으면 C1t → C2)로 닫고(승인 없이 닫는 유일한 destroy — `.claude/rules/infra.md`) V로 확인한 뒤 사유 · 닫은 시각을 기록한다. plan이 깨끗한데 description 규칙 ≠ 0이면 상태 밖 규칙이다 — break-glass 「실패 시」 「상태 밖 규칙」(E1 → E2 또는 R1 → R2 → C1 → C2). description 규칙은 0인데 규칙 수 ≠ 1이면 선언 밖 규칙(부트스트랩 잔여 · 콘솔 규칙)이다 — 되풀이하지 말고 멈추고 사용자에게(break-glass 「실패 시」 「선언 밖 규칙」) |

## 검증

- **알림**: Grafana에서 그 알림이 Normal로 돌아왔다(조건 지속시간이 지난 뒤). 알림 규칙 13개 전체의 등록 · `runbook_url` 형식은 T096 `tests/platform/observability.tests.ps1`이 본다.
- **플랫폼**: `pwsh -NoProfile -File tests/platform/cluster.tests.ps1` — 사고 전 기준선과 같은 PASS 집합(한 번에 하나만 — 동시 실행은 거짓 FAIL).
- **시나리오별**: 노드 A = Vault unseal · ClusterSecretStore 5 · Application 전부 Synced Healthy / 노드 B = restore-drill §7 P1 · P3 / Dragonfly = beat 로그의 재적용 실행 / Workers = 다음 날 요청 수가 한도 아래.
- **기록 표**(사고 · 월간 점검마다 한 행 — 값 · 토큰 0):

| 날짜 | 알림 · 시나리오 | 수행자 | 원인 | 조치 | 해제 시각 |
|---|---|---|---|---|---|
| — | (첫 기록 대기) | — | — | — | — |

## 되돌리기

- 이 런북의 조치는 대부분 **읽기**이거나 **gitops PR**이다 — PR 조치의 되돌리기는 그 PR의 revert([rollback.md](rollback.md) 「롤백 경로 표」).
- 운영자 직접 변경의 되돌리기: disabled 라벨 → 라벨 제거(`kubectl label node <node> plan.upgrade.cattle.io/<plan>-`) · uncordon → 다시 cordon은 하지 않는다(필요하면 SUC가 한다) · 이미지 정리(`crictl rmi --prune`) → 되돌리지 않는다(다음 pull이 다시 받는다) · 저널 정리 → 되돌릴 수 없다(그래서 7일 이상만 지운다).
- 앵커 제목을 바꿔야 하면 T099 `runbook_url`과 같은 커밋에서 바꾸고 `tests/scripts/runbooks.tests.ps1`을 먼저 고친다 — 아니면 알림의 링크가 죽는다.

## 관련 문서

| 문서 | 내용 |
|---|---|
| [plan §Observability & Rollback](../../specs/003-platform-foundation/plan.md#observability--rollback) | 알림 13개의 식 · 임계 · 지속시간 정본 · mute timing · 백업 · 롤백 요약 |
| [ram-budget.md](ram-budget.md) | 노드 RAM 예산 · 측정 · 완화 순서 |
| [rollback.md](rollback.md) | 롤백 경로 표 · K3s 롤백 · 비가역 변경 표 |
| [break-glass.md](break-glass.md) | 22 임시 개방 · Argo admin 재활성 · Vault generate-root |
| [secret-rotation.md](secret-rotation.md) | 회전 매트릭스 · 캘린더 |
| [restore-drill.md](restore-drill.md) | CNPG 전체 PITR · 단일 DB 복구 · Vault · K3s 복호화 입구 |
| [vault-unseal.md](vault-unseal.md) | seal 판정 · KMS 장애 · 스냅샷 복원 |
| [bootstrap.md](bootstrap.md) | §3 실행 기록 · §6 업그레이드 창 · 실패 시 · 부팅 실패 복구 |
