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
  - 승인 문면 편차 (T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9): plan 표의 `CnpgBackupStale` 칸과 `MetricsAbsent` 입력 4/6은 in-core 지표 `cnpg_collector_last_available_backup_timestamp`를 적었지만, `pg-main` 백업은 barman-cloud 플러그인이 만들어 그 값은 0에 머문다(라이브 회차 2 `prom-11` — 플러그인 지표는 신선했다). 그래서 두 식은 플러그인 지표 `barman_cloud_cloudnative_pg_io_last_available_backup_timestamp`를 쓴다 — 임계 `> 26*3600` · `for 0s`는 그대로이고, 두 지표 모두 gitops 스크레이프 keep 목록에 있으며(job `platform/postgresql` · CNPG 인스턴스 pod에서 수집) 요약의 `namespace` · `pod`는 그 대상 라벨이다. plan(불변)은 고치지 않는다(spec FR-040 · tasks T099 · T096 문면도 같은 옛 이름을 적는다 — 정본 plan 표를 따르는 사본이라 같은 편차다) — 시험은 plan 칸을 원문으로 고정한 채 백틱 조각을 식과 대조할 때만 이 치환을 거친다(`dev-cnpg-1`).
  - 요약 라벨(같은 보정): `PlatformBackupStale` 요약은 `{{ $labels.exported_component }}`를 쓴다. `platform-backup.sh`는 `component="k3s"` · `component="vault"`를 쓰지만, Alloy가 대상 라벨 `component`(pod 라벨 `app.kubernetes.io/component` = `metrics`)를 붙이고 `honor_labels`가 기본값 false라 수집 뒤 지표 자신의 라벨 이름은 `exported_component`다. 식은 그대로다(`summary-1`).
- 평가: 질의 A = 조건이 들어 있는 PromQL(instant) → 식 B = `is_number($A) || is_nan($A) || is_inf($A)`(조건). A에 시리즈가 있으면 발화하고(값이 0이어도), A가 비면 정상(`no_data_state = OK`)이다. 지표가 끊겨 비는 경우는 `MetricsAbsent`(absent() 6개 — `label_replace`로 지표마다 따로 발화 · 각 30m)가 잡는다.
- `runbook_url` = `var.runbook_base_url`(기본값 `https://github.com/joshua92y/joshuatech_ver2/blob/main/`) + `docs/runbooks/incident-response.md#<slug>`(slug = 규칙 이름의 kebab-case — 약어 경계 포함, 예: `NodeMemoryHigh` → `node-memory-high`. 변환기는 `tests/scripts/runbooks.tests.ps1`과 같은 정의다). 앵커는 T114가 `incident-response.md`에 만든다.
  - 절대 URL은 승인 문면(저장소 상대 경로)과의 편차이고, 사용자가 2026-12-11에 유지를 결정했다(build-notes 기록 — 알림 메일 · Discord · Grafana UI에서 링크가 열려야 한다). 그래서 링크는 main에 그 문서가 있어야 산다. 첫 apply는 그 병합을 기다리지 않는다(T099 보정 2026-12-24 — 사용자 결정 UD-1 = A · 이전: 「운영자 절차」의 첫 apply 선행 조건): 모노레포 PR #2가 main에 병합될 때까지 링크 13개는 404이고, 이것은 받아들인 위험이다. 그동안 운영자는 알림 링크의 `/blob/main/`을 `/blob/003-platform-foundation/`으로 바꿔 저장소 작업 브랜치의 런북을 연다. 병합 뒤 확인은 아래 「운영자 절차」의 런북 링크 판정 블록(읽기 전용 · 정보용)이다.
- 노드 구분: `NodeMemoryHigh`는 `node_uname_info{nodename=…}`와 `instance`로 맞춰 노드 A = `joshtech-api`(9.5 GiB) · 노드 B = `joshtech-cache`(8.5 GiB)를 고른다. 이 조인이 비면 경보가 조용히 정상으로 남으므로 첫 apply 뒤 실측한다 — 아래 「라이브 실측(T096 인계)」.
- 업그레이드 창: 모든 규칙에 라벨 `team = platform`이 붙고, 그 라벨을 고르는 하위 정책에 mute timing `k3s-upgrade-window`(일요일 03:00–05:00 `Asia/Seoul`)가 걸린다. 창 안에서는 전송만 멈춘다.
- `grafana_notification_policy`는 조직의 알림 정책 트리 **전체**를 대체한다(루트 → `jt-platform`).

## 운영자 준비물(apply 전)

1. 스택 Grafana 서비스 계정(역할 Admin — research OBSERVABILITY-D10)과 토큰을 만든다. Viewer 계정(`joshuatech-grafana-viewer` — T096 검사용)과는 다른 계정이다. 토큰은 **만료일을 지정해** 발급한다(1년 — `docs/runbooks/secret-rotation.md` 정책 · 만료 Never 금지) — 그 날짜(값 아님)는 시드 세션 뒤 런북 §4 T099 기록 칸과 회전 캘린더에 적는다(컨트롤러 보정 2026-12-16 · 리뷰 low).
2. Discord 채널 webhook을 만든다.
3. 선행 조건 — Vault deny 먼저(T099 보정 2026-12-11 · 리뷰 F1): `infra/vault/policies.tf`의 `eso-platform`에 `kv/data/platform/grafana-cloud/*` · `kv/metadata/platform/grafana-cloud/*` `["deny"]` 두 줄이 있다. `infra/vault`를 plan(기대: `vault_policy.this["eso-platform"]` 1건 update in-place · 0 to add · 0 to destroy — 그 밖이면 멈추고 보고) → 검토 → apply하고, `vault policy read eso-platform`으로 정책을 되읽어 그 deny 두 줄이 보인 **뒤에만** 4로 간다. 붙여 넣는 운영자 블록(V1 창 시작 · Vault 신원 확인 → V2 토큰 · init · plan → 정지점 → V3 apply → V4 정책 되읽기 → V5 확인 plan → V6 창 종료)은 아래 [「Vault deny 선행 블록」](#vault-deny-선행-블록운영자-준비물-3--infravault-plan--apply--에이전트는-실행하지-않는다) 절이다(T099 보정 2026-12-24).
   - 이유: store `vault-platform`은 플랫폼 ns 12곳에 열려 있어, deny 없이 값을 쓰면 ExternalSecret 하나로 Admin 토큰 · webhook이 K8s Secret이 된다(data-model §8 「ESO 밖」).
   - glob `grafana-cloud/*`는 하위 경로만 덮는다 — Alloy가 ESO로 읽는 `kv/platform/grafana-cloud` 자체는 그대로 읽힌다(시험 `vault-deny-1`).
   - 4의 블록 R · W도 값을 묻기 전에 같은 정책(`sys/policies/acl/eso-platform`)을 다시 읽어 deny 두 줄을 확인한다 — 줄마다 앞뒤 공백을 지우고 공백 연속을 한 칸으로 정규화한 뒤 세 가지를 본다. ① 모든 줄이 한 줄 규칙 꼴(`path "<경로>" { capabilities = [...] }` · 경로 = 영숫자 · `_` · `.` · `/` · `-`와 끝 `*` 하나)이다 — 주석 · 이스케이프 · 보간 · 템플릿 · 여러 줄 꼴이 든 줄은 꼴 밖이다. ② deny 두 줄이 각각 정확히 한 번 있다. ③ `grafana-cloud`가 든 다른 줄이 0이다. 하나라도 어긋나면 `STOP deny-missing`이다(값을 묻지 않는다 · T099 보정 2026-12-16 · 줄 꼴 = 리뷰 보정 2026-12-16 — 근거는 블록 README §1).
4. 두 값을 Vault kv v2(마운트 `kv`)에 쓴다 — 운영자 블록 쌍 `specs/003-platform-foundation/design/t099-blocks/`(`r1-gx-kv-judge.ps1` 판정 → `w1-gx-kv-seed.ps1` 시드 → `r1-gx-kv-judge.ps1` 판정)으로만 한다. 창 · 차례 · 끝 줄 · 실패 표 · 기록 칸은 [bootstrap.md §4 T099](../../docs/runbooks/bootstrap.md#t099--grafana-iac-자격-kv-시드kvplatformgrafana-cloudiac--alerting)다(T099 보정 2026-12-16). 값은 보안 입력으로만 받고 화면 · argv · 파일 · 클립보드에 내지 않는다(JSON stdin · `-cas=0`):
   - `kv/platform/grafana-cloud/iac` — 키 `token`
   - `kv/platform/grafana-cloud/alerting` — 키 `discord_webhook_url`
   - 첫 apply는 그 절의 「apply 조건」(W 끝 줄 `w1gx=PASS …` 또는 `w1gx=SKIP …` + 같은 판의 R 끝 줄 `r1gx=iac=present(…) alerting=present(…)`)을 채운 뒤에만 한다.
5. plan을 돌리는 Vault 토큰에는 위 두 경로의 `read`와 child 토큰용 `auth/token/create`가 필요하다.
6. (T099 보정 2026-12-24 — 첫 apply 실측) `alert_email` 주소는 **Grafana Cloud 조직의 구성원**이어야 한다 — Free/Trial 등급은 이메일 알림을 그 Grafana 인스턴스의 사용자에게만 보내고, 구성원 밖 주소면 contact point 생성이 `400 … email addresses specified in the integration are not members of this organization`으로 거부된다(Grafana 공지 「Restrictions on Alerts & Reports for Grafana Cloud Free/Trial Users」). 대표 메일 `contact@joshuatech.dev`는 2026-12-24 조직에 **Viewer**로 초대 · 수락했다(사용자 결정). 재구축 · 스택 교체 때는 apply 전에 이 초대부터 한다.

## 운영자 절차(plan · apply — 에이전트는 실행하지 않는다)

에이전트의 이 스택 검증은 `tests/scripts/grafana-config.tests.ps1`(정적 계약 · `fmt -check` · backend.tf를 뺀 임시 사본의 `init -backend=false` · `validate`)까지다.

흐름(T099 보정 2026-12-16 · 2026-12-24 — 사용자 결정 UD-1 = A): 첫 apply 전 확인 하나(알림 정책 사전 확인 — 읽기 전용 · 이전 「확인 둘」의 런북 앵커 판정은 PR #2 병합 뒤 정보용으로 옮겼다 — 아래 「런북 링크 확인」) → 1) 창 시작 · Vault 신원 확인 → 2) 토큰 · init · plan → 정지점(요약을 컨트롤러에 붙이고 「plan 확인됨」을 기다린다) → 3) apply → 4) 확인 plan → 5) 창 종료. 변경은 plan → 검토 → apply 순서다(`.claude/rules/infra.md`) — 검토받지 않은 plan은 apply하지 않는다. 블록은 저장소 루트에서 번호 순서대로 하나씩 붙여 넣고, 출력이 기대값인지 본 뒤에 다음 블록으로 간다.

kv 시드 선행(T099 보정 2026-12-16 · 첫 apply 전 — 그보다 먼저 「운영자 준비물」 3의 Vault deny = 아래 「Vault deny 선행 블록」 V1–V6 · T099 보정 2026-12-24): 「운영자 준비물」 4의 블록 쌍으로 두 경로를 시드하고 [bootstrap.md §4 T099](../../docs/runbooks/bootstrap.md#t099--grafana-iac-자격-kv-시드kvplatformgrafana-cloudiac--alerting)의 「apply 조건」을 채운 뒤에만 1)로 간다 — 두 경로가 없으면 2)의 plan이 Vault 읽기에서 멈춘다(provider의 ephemeral 읽기와 data 소스가 두 경로를 읽는다).

알림 정책 사전 확인(읽기 전용 · 첫 apply 전 — T099 보정 2026-12-16): `grafana_notification_policy`는 조직의 알림 정책 트리 **전체**를 대체한다(위 「알림 규칙」). 그래서 첫 apply 전에 스택 UI(`https://joshuatech.grafana.net/`)에서 아래 세 화면을 보고, 스택 기본값 말고 다른 것이 하나라도 있으면 멈추고 컨트롤러에 알린다 — 그대로 apply하면 그 정책 트리가 사라진다. 화면 경로와 기본값은 공식 문서 기준 — 실제 화면 확인(VD).

- 알림 정책: Alerts & IRM → Alerting → Notification policies(`/alerting/routes` — Alertmanager 선택 칸이 있으면 `Grafana`) — 기본 정책(Default policy) 하나뿐이고 그 아래 중첩 정책이 0개다.
- contact point: Alerts & IRM → Alerting → Contact points(`/alerting/notifications`) — 스택 기본 contact point(공식 문서상 `grafana-default-email`) 하나뿐이고 `jt-platform`이 없다. (T099 보정 2026-12-24 — 실측) 이 스택의 기본 수신처 이름은 `empty`(통합 0 · 기본 정책이 사용)였고, 손으로 만든 미사용 contact point 둘(`joshua-email` · `joshuatech-discord`)이 더 있었다 — apply는 관리하지 않는 contact point를 지우지 않으므로 정책 트리가 기본 정책 하나 · 중첩 0이면 진행했다(아래 「첫 apply 기록」).
- mute timing: Notification policies 화면의 Mute Timings 탭(판에 따라 Time intervals) — 0개다(`k3s-upgrade-window`도 없다 · T096 `mute-1`은 apply 뒤 스택 전체에서 정확히 1개를 기대한다).
- 컨트롤러에 알리는 꼴(예): `정책 사전 확인: 기본 정책만 · 중첩 0 · contact point 기본 1 · mute timing 0`

런북 링크 확인(T099 보정 2026-12-24 — 사용자 결정 UD-1 = A): 알림의 `runbook_url`은 GitHub main의 절대 URL이다(위 「알림 규칙」 — 2026-12-11 사용자 결정 그대로). 첫 apply는 `docs/runbooks/incident-response.md`와 앵커 13개가 main에 들어가기를 기다리지 않는다 — 모노레포 PR #2가 main에 병합될 때까지 13개 링크는 모두 404이고, 이것은 받아들인 위험이다(그동안 운영자는 알림 링크의 `/blob/main/`을 `/blob/003-platform-foundation/`으로 바꿔 런북을 연다). 이전에는 이 판정이 첫 apply의 관문이었다(「선행 조건」 — T099 보정 2026-12-11 · 리뷰 F2). 아래 판정 블록(읽기 전용 · 정보용)은 첫 apply 흐름에서 건너뛰고, PR #2가 main에 병합된 뒤 한 번 돌려 링크가 살았는지 본다 — 출력 두 줄 중 하나라도 기대와 다르면 그 두 줄만 컨트롤러에 알린다(apply를 되돌리거나 다시 하지 않는다). 판정 블록은 apply 블록과 따로 돈다(읽기 전용과 변경을 한 블록에 섞지 않는다). 판정은 제목 개수가 아니라 슬러그 집합을 본다(2026-12-11 보정): 이 checkout의 `alert-rules.json`에서 `runbook_url`의 `#` 뒤 슬러그 13개를 읽고, origin/main 판 문서에 슬러그마다 `#### <slug>` 줄이 정확히 하나인지 본다. 시험 `runbook-anchors`와 같은 규칙이다.

```powershell
# 링크 확인(읽기 전용 · 정보용 — PR #2 병합 뒤 · 저장소 루트에서 · T099 보정 2026-12-24 — 사용자 결정 UD-1 = A): 첫 apply 흐름은 이 블록을 건너뛴다.
# 출력 두 줄(exit · slugs)이 모두 기대값이면 알림 링크 13개가 산다. 하나라도 다르면 두 줄만 컨트롤러에 알린다(apply를 되돌리거나 다시 하지 않는다).
git fetch origin main
git cat-file -e origin/main:docs/runbooks/incident-response.md; "incident-response.md on origin/main: exit=$LASTEXITCODE (기대 0)"
$slugs = @((Get-Content -Raw -Encoding utf8 infra/grafana/alert-rules.json | ConvertFrom-Json).rules | ForEach-Object { ($_.runbook_url -split '#', 2)[1] })
$doc = @(git show origin/main:docs/runbooks/incident-response.md | ForEach-Object { $_.TrimEnd() })
$bad = @($slugs | Where-Object { $h = "#### $_"; @($doc | Where-Object { [string]::Equals($_, $h, [StringComparison]::Ordinal) }).Count -ne 1 })
"slugs=$($slugs.Count) (기대 13) · 정확히 하나가 아닌 슬러그=[$($bad -join ', ')] (기대 빈 목록)"
```

```powershell
# 1) 창 시작 · Vault 신원 확인(읽기 전용 — root 토큰을 넣기 전 · T099 보정 2026-12-16)
#    창 C · 창 D(새 창) 각각의 첫 줄: docs/runbooks/vault-unseal.md §0 「창 시작 체크리스트(창 B·C·D 첫 줄)」를 그대로 먼저 돈다 — 기대와 하나라도 다르면 멈춘다(창 C는 그 체크리스트 마지막 줄의 admin KUBECONFIG로 port-forward를 띄운다).
#    창 C(별도 창 · admin kubeconfig): kubectl -n vault port-forward svc/vault 18200:8200
#    아래 출력 세 줄이 모두 기대값일 때만 2)로 간다. 하나라도 다르면 토큰을 넣지 않고 멈춘다(창 C가 다른 Vault를 가리키거나 Vault가 정상이 아니다).
"저장소 루트=$(Test-Path infra/grafana/alert-rules.json) (기대 True)"
$env:VAULT_ADDR = 'http://127.0.0.1:18200'
curl.exe -s -o NUL -w "%{http_code}`n" http://127.0.0.1:18200/v1/sys/seal-status   # 기대 200
$ss = curl.exe -s http://127.0.0.1:18200/v1/sys/seal-status | ConvertFrom-Json; "initialized=$($ss.initialized) (기대 True) · sealed=$($ss.sealed) (기대 False) · cluster_name=$($ss.cluster_name) (기대 vault-cluster-d3b29227)"
```

신원 확인의 근거(T099 보정 2026-12-16): seal-status 명령 두 줄은 vault-unseal.md §0 「도달 경로(유일)」 그대로다(인증 없는 읽기 — 토큰을 보내지 않는다). 기대 `cluster_name`은 bootstrap.md §3 T044 「git 밖 라이브 상태」의 값이고, O-10 · O-8 · W-7 블록도 같은 값으로 판정한다.

plan 파일(T099 보정 2026-12-16): `t099.tfplan`에는 Vault data 소스(`data.vault_kv_secret_v2.alerting`)가 읽은 Discord webhook URL이 암호화되지 않은 채(평문) 들어간다 — plan 파일은 갱신된 상태 사본을 함께 담고, 이 스택은 OpenTofu 상태 · plan 암호화를 쓰지 않는다. 그래서 `tofu show`(사람이 읽는 꼴이든 `-json`이든)나 JSON 변환 · 압축 풀기로 열지 않고, 어느 갈래든(성공 · plan 오류 · apply 오류 · 중단) 지운다: 2)는 plan 전에 남은 파일과 plan 오류일 때, 3)은 apply 성공 · 오류 · 정지점 중단일 때 지우고, 5)는 언제나 다시 지운 뒤 `Test-Path`가 `False`인지 본다.

```powershell
# 2) 토큰 · init · plan(창 D — 1)의 출력이 모두 기대값일 때만 · T099 보정 2026-12-16). 토큰 입력 꼴 = vault-unseal.md §0 절대 규칙 1
$env:VAULT_TOKEN = (Read-Host -AsSecureString 'VAULT_TOKEN' | ConvertFrom-SecureString -AsPlainText).TrimEnd("`r", "`n")   # PM에서 붙여넣기
Set-Clipboard -Value ' '   # 붙여넣은 토큰을 클립보드에서 지운다(클립보드 기록 0 전제 — 1)의 창 시작 체크리스트)
$env:TF_VAR_alert_email = Read-Host 'alert e-mail'
Remove-Item infra/grafana/t099.tfplan -ErrorAction SilentlyContinue   # 이전 창에서 남은 plan 파일을 지운다(검토받지 않은 파일을 apply하지 않게)
$env:AWS_REQUEST_CHECKSUM_CALCULATION = 'when_required'; tofu "-chdir=infra/grafana" init
tofu "-chdir=infra/grafana" plan "-out=t099.tfplan"; $planRc = $LASTEXITCODE
if ($planRc -ne 0) { Remove-Item infra/grafana/t099.tfplan -ErrorAction SilentlyContinue }
"plan exit=$planRc (기대 0) · t099.tfplan 있음=$(Test-Path infra/grafana/t099.tfplan)(exit 0이면 True · 아니면 False — 멈추고 5)로)"
"alert_email=$env:TF_VAR_alert_email (contact point 이메일 주소 — plan에는 가려져 나오지 않는다 · 정지점에 이 줄을 붙인다)"
```

정지점(plan 검토 — T099 보정 2026-12-16): 2)의 출력에서 아래 네 가지만 복사해 컨트롤러에 붙이고, 컨트롤러가 「plan 확인됨」 줄을 보낼 때까지 3)을 붙이지 않는다. 그 밖의 출력은 붙이지 않는다. 기대와 다르거나 중단하면 3) · 4) 없이 5)로 간다. 첫 apply 뒤의 plan은 그 변경의 기대값과 비교하고, destroy가 하나라도 있으면 멈춘다(`.claude/rules/infra.md`).

- 개수 줄 — 첫 apply 기대: `Plan: 8 to add, 0 to change, 0 to destroy.`
- 주소 줄(`# <주소> will be created`) — 첫 apply 기대 8개: `grafana_contact_point.platform` · `grafana_dashboard.platform["node-ram-budget"]` · `grafana_dashboard.platform["outbox-kafka"]` · `grafana_dashboard.platform["pod-error-rate"]` · `grafana_folder.platform` · `grafana_mute_timing.upgrade_window` · `grafana_notification_policy.platform` · `grafana_rule_group.platform`
- contact point 가림 줄(T099 보정 2026-12-16 · 리뷰 r2) — `grafana_contact_point.platform` 안의 `+ discord {` 줄과 `+ email {` 줄, 그리고 각 줄 바로 밑의 주석 두 줄 `# At least one attribute in this block is (or was) sensitive,` · `# so its contents will not be displayed.`(블록마다 세 줄). 두 블록은 provider 스키마에서 set 중첩 블록이고 sensitive 속성(`discord.url` · `discord.settings` · `email.settings`)을 품어, OpenTofu가 블록 내용 전체를 가린다 — 그래서 이메일 주소(`addresses`) 줄도 webhook(`url`) 줄도 plan에 나오지 않는다. 출력 꼴은 스크래치 실측(tofu 1.12.6 · grafana 4.45.2) — 실제 plan 확인(VD). 블록 안에 값 줄이 보이면 그 줄들은 붙이지 않고 「contact point 가림 아님」만 알린 뒤 5)로 간다(`url` 줄에 `(sensitive value)`가 아닌 값이 보였으면 그것도 알린다 — webhook 회전 여부는 사용자가 정한다).
- `alert_email=` 줄 — 2)의 마지막 줄이다. contact point 이메일 주소는 plan에서 가려지므로 이 줄로 검토한다(비밀 아님 · 기대: 주소 하나 — `variables.tf` `alert_email` 주석의 대표 메일 정책). 주소를 보려고 plan 파일을 `tofu show`로 열지 않는다(위 「plan 파일」 고지).

```powershell
# 3) apply(창 D — 컨트롤러의 「plan 확인됨」 줄을 받은 뒤에만 · 정지점에 apply를 쳐야 돈다 · 어느 갈래든 plan 파일을 지운다 · T099 보정 2026-12-16)
if ((Read-Host '컨트롤러의 「plan 확인됨」을 받았으면 apply 입력(그 밖 = 중단)') -ceq 'apply') {
  try { tofu "-chdir=infra/grafana" apply t099.tfplan; "apply exit=$LASTEXITCODE (기대 0)" }
  finally { Remove-Item infra/grafana/t099.tfplan -ErrorAction SilentlyContinue; "t099.tfplan 남음=$(Test-Path infra/grafana/t099.tfplan) (기대 False)" }
} else { Remove-Item infra/grafana/t099.tfplan -ErrorAction SilentlyContinue; "중단 — apply하지 않았다 · t099.tfplan 남음=$(Test-Path infra/grafana/t099.tfplan) (기대 False) · 4) 없이 5)로" }
```

```powershell
# 4) 확인 plan(창 D — 3)에서 apply했을 때만 · -out 없이 plan 파일을 남기지 않는다 · T099 보정 2026-12-16)
tofu "-chdir=infra/grafana" plan "-detailed-exitcode"; "확인 plan exit=$LASTEXITCODE (기대 0 · 2 = 차이 · 1 = 오류)"
```

확인 plan 판정(T099 보정 2026-12-16): 출력에 `No changes.`가 있고 exit 0이어야 한다. 차이(exit 2)나 오류(exit 1)면 다시 apply하지 않는다 — 개수 줄과 주소 줄만 컨트롤러에 보고하고 5)로 간다(원인 조사와 다음 조치는 컨트롤러 · 사용자가 정한다).

```powershell
# 5) 창 종료(어느 갈래든 마지막에 — 성공 · plan 오류 · apply 오류 · 중단 · T099 보정 2026-12-16)
"저장소 루트=$(Test-Path infra/grafana/alert-rules.json) (기대 True — False면 아래 삭제 · 확인이 엉뚱한 곳을 본다: 저장소 루트로 옮긴 뒤 이 블록을 다시)"
Remove-Item infra/grafana/t099.tfplan -ErrorAction SilentlyContinue
Remove-Item Env:VAULT_TOKEN, Env:VAULT_ADDR, Env:TF_VAR_alert_email, Env:AWS_REQUEST_CHECKSUM_CALCULATION -ErrorAction SilentlyContinue
Test-Path infra/grafana/t099.tfplan   # False
Test-Path "$env:USERPROFILE\.vault-token"   # False
# 이어서 docs/runbooks/vault-unseal.md §0 「창 종료 체크리스트(창 D)」의 나머지(창 C port-forward 종료 · 창 A 터널 리스너 종료와 ~/.cloudflared 캐시 토큰 삭제)
```

- 상태 파일에는 Discord webhook URL이 남는다(contact point 속성 · Vault data 소스 — provider에 write-only 속성이 없다). 서비스 계정 토큰은 ephemeral이라 남지 않는다.
- 정례 plan은 0 destroy여야 한다(.claude/rules/infra.md).

## 첫 apply 뒤 시험 알림(운영자 · UI — 에이전트는 실행하지 않는다)

T099 보정 2026-12-16. 운영자 절차의 첫 apply(블록 3) 뒤 확인 plan(블록 4)이 `No changes.`이면, contact point `jt-platform`의 두 통합(이메일 · Discord)이 실제로 전달되는지 시험 알림을 이메일 1번 · Discord 1번 보내 본다. 시험 알림 화면 경로는 공식 문서 기준 — 실제 화면 확인(VD).

1. 스택 UI(`https://joshuatech.grafana.net/`) → Alerts & IRM → Alerting → Contact points(`/alerting/notifications`)에서 `jt-platform`을 연다. OpenTofu가 만든(provisioned) contact point라 편집 화면이 잠겨 있을 수 있다 — UI에서 고치지 않는다(고치면 다음 plan에 차이가 난다).
2. 통합마다 시험 전송(판에 따라 「Test」 단추 또는 더보기 메뉴)으로 기본 시험 알림을 보낸다 — 이메일 통합 한 번, Discord 통합 한 번.
3. 확인: `alert_email` 주소에 시험 메일이, Discord 채널에 시험 메시지가 몇 분 안에 온다. 도착하지 않으면 다시 apply하지 않는다 — 어느 통합이 안 왔는지만 컨트롤러에 알린다(메일 주소 · webhook 값은 붙이지 않는다).
4. 시험 전송 단추가 없거나 provisioned라 막혀 있으면 멈추고 그 화면 이름만 컨트롤러에 알린다 — 다른 경로(API · 임시 contact point)는 컨트롤러가 정한다.
5. 컨트롤러에 알리는 꼴(예): `시험 알림: 이메일 도착 · Discord 도착(KST 시각)`

## Vault deny 선행 블록(운영자 준비물 3 · infra/vault plan · apply — 에이전트는 실행하지 않는다)

T099 보정 2026-12-24 — 새 절. 「운영자 준비물」 3(Vault deny 먼저)을 붙여 넣는 블록 V1–V6이다. kv 시드(「운영자 준비물」 4 — [bootstrap.md §4 T099](../../docs/runbooks/bootstrap.md#t099--grafana-iac-자격-kv-시드kvplatformgrafana-cloudiac--alerting))와 첫 apply(위 「운영자 절차」)보다 **먼저** 한 번 돈다 — 실행 순서는 이 절 → 「운영자 준비물」 4 → 「운영자 절차」다. 이 절이 「운영자 절차」 뒤에 놓인 것은 그 절을 고정하는 시험(`tests/scripts/grafana-config.tests.ps1` readme-op-* · 회귀 reg-readme-op-*)이 README에서 처음 일치하는 줄을 바꿔 보기 때문이다 — 같은 꼴의 줄(토큰 · 신원 확인 · apply 정지점)이 그 절보다 앞에 오면 회귀가 이 절을 바꿔 공허해진다. 이 절을 앞으로 옮기지 않는다.

- **바뀌는 것**: `infra/vault/policies.tf` `eso-platform`의 deny 두 줄 `kv/data/platform/grafana-cloud/*` · `kv/metadata/platform/grafana-cloud/*`(커밋됨 — T099 보정 2026-12-11)을 라이브 Vault 정책에 반영한다. 기대 plan = `vault_policy.this["eso-platform"]` 1건 update in-place · 0 to add · 0 to destroy — 그 밖의 것이 하나라도 있으면 apply하지 않고 멈춘 뒤 보고한다.
- **토큰**: 비밀번호 관리자의 Vault root 토큰 항목(T044 D4). `infra/vault`의 정례 plan은 sudo가 필요 없지만(bootstrap.md §3 T044 「절차 메모」 8 · vault-unseal.md 「정례 드리프트 확인」) 그 read 전용 정책 · OIDC `admin`은 T084 전이라 아직 없다 — 그래서 root다. 보안 입력으로만 받아 환경 변수로만 쓴다(`vault login` 금지 — `~/.vault-token`이 남는다 · vault-unseal.md §0 절대 규칙 1). provider는 그 토큰으로 child 토큰(TTL 20분)을 만든다(`infra/vault/providers.tf`). 이 스택에는 변수(`TF_VAR_*`)가 없다.
- **원격 상태**: `infra/vault/backend.tf` — 버킷 `joshuatech-tfstate` · 키 `vault/terraform.tfstate`(OCI S3 호환 API · 로컬 `~/.aws/credentials` 프로파일 `joshuatech-tfstate`). init · plan · apply 셸에는 `AWS_REQUEST_CHECKSUM_CALCULATION=when_required`를 둔다(OCI S3 호환 API의 체크섬 opt-out — 저장소 `CLAUDE.md` 「Known Issues」). 상태 잠금이 없으므로(`use_lockfile = false`) 같은 상태에 다른 plan · apply(예: vault-unseal.md 「정례 드리프트 확인」)를 동시에 돌리지 않는다.
- **plan 파일** `infra/vault/t099-vault.tfplan`: 비밀 값은 없지만(이 스택은 kv 값을 관리하지 않는다 — `infra/vault/backend.tf` 머리) 정책 · role 전체가 든 「누가 무엇을 읽는가」의 인가 지도다. vault-unseal.md §0 절대 규칙 5에 따라 어느 갈래든(성공 · plan 오류 · apply 오류 · 중단) 지우고, plan JSON을 파일로 쓰지 않는다(`*.tfplan`은 `.gitignore` 대상).
- **창**(vault-unseal.md §0 창 표기): 창 A = cloudflared 터널(관리자 경로 — `cloudflared access tcp --hostname k8s.joshuatech.dev --url 127.0.0.1:6443`) · 창 C = Vault port-forward(admin kubeconfig) · 창 D = 이 절의 블록(토큰이 들어가는 창).

흐름: V1) 창 시작 · Vault 신원 확인(읽기 전용) → V2) 토큰 · init · plan → 정지점(개수 줄 · 주소 줄을 컨트롤러에 붙이고 「plan 확인됨」을 기다린다) → V3) apply → V4) 정책 되읽기(읽기 전용) → V5) 확인 plan(읽기 전용) → V6) 창 종료. 변경은 plan → 검토 → apply 순서다(`.claude/rules/infra.md`). 블록은 저장소 루트에서 번호 순서대로 하나씩 붙여 넣고, 출력이 기대값인지 본 뒤에 다음 블록으로 간다. 읽기 전용 판정 블록(V1 · V4 · V5)과 변경 블록(V3)은 섞지 않는다.

```powershell
# V1) 창 시작 · Vault 신원 확인(읽기 전용 — root 토큰을 넣기 전)
#     창 C · 창 D(새 창) 각각의 첫 줄: vault-unseal.md §0 「창 시작 체크리스트」를 그대로 먼저 돈다 — 기대와 하나라도 다르면 멈춘다
#     (창 C는 그 체크리스트 마지막 줄의 admin KUBECONFIG로 port-forward를 띄운다 · 창 D는 마지막 줄을 건너뛴다 — 창 D는 kubectl을 쓰지 않는다).
#     창 C(별도 창 · admin kubeconfig): kubectl -n vault port-forward svc/vault 18200:8200
#     아래 출력 네 줄이 모두 기대값일 때만 V2)로 간다. 하나라도 다르면 토큰을 넣지 않고 멈춘다(창 C가 다른 Vault를 가리키거나 Vault가 정상이 아니거나 창 D가 깨끗하지 않다).
"저장소 루트=$(Test-Path infra/vault/policies.tf) (기대 True) · VAULT_* env=[$(@(Get-ChildItem Env: | Where-Object { $_.Name -like 'VAULT_*' } | ForEach-Object { $_.Name }) -join ', ')] (기대 []) · ~/.vault-token 있음=$(Test-Path "$env:USERPROFILE\.vault-token") (기대 False)"
"첫 해석: tofu=$((Get-Command tofu -ErrorAction SilentlyContinue | Select-Object -First 1).CommandType) · vault=$((Get-Command vault -ErrorAction SilentlyContinue | Select-Object -First 1).CommandType) (기대 둘 다 Application)"
$env:VAULT_ADDR = 'http://127.0.0.1:18200'
curl.exe -s -o NUL -w "%{http_code}`n" http://127.0.0.1:18200/v1/sys/seal-status   # 기대 200
$ss = curl.exe -s http://127.0.0.1:18200/v1/sys/seal-status | ConvertFrom-Json; "initialized=$($ss.initialized) (기대 True) · sealed=$($ss.sealed) (기대 False) · cluster_name=$($ss.cluster_name) (기대 vault-cluster-d3b29227)"
```

신원 확인의 근거: seal-status 두 줄은 vault-unseal.md §0 「도달 경로(유일)」 그대로다(인증 없는 읽기 — 토큰을 보내지 않는다). 기대 `cluster_name`은 bootstrap.md §3 T044 「git 밖 라이브 상태」의 값이다(위 「운영자 절차」 1) · T099 시드 블록 R · W와 같은 판정). 「첫 해석」 줄은 `tofu` · `vault`가 같은 이름의 함수 · 별칭이 아니라 실행 파일인지 본다(토큰이 든 창에서 돈다 — V4가 `vault` CLI를 쓴다).

```powershell
# V2) 토큰 · init · plan(창 D — V1)의 출력이 모두 기대값일 때만). 토큰 = 비밀번호 관리자의 Vault root 토큰 항목 · 입력 꼴 = vault-unseal.md §0 절대 규칙 1
$env:VAULT_TOKEN = (Read-Host -AsSecureString 'VAULT_TOKEN' | ConvertFrom-SecureString -AsPlainText).TrimEnd("`r", "`n")   # root 토큰 — 비밀번호 관리자에서 붙여넣기
Set-Clipboard -Value ' '   # 붙여넣은 토큰을 클립보드에서 지운다(클립보드 기록 0 전제 — V1)의 창 시작 체크리스트)
Remove-Item infra/vault/t099-vault.tfplan -ErrorAction SilentlyContinue   # 이전 창에서 남은 plan 파일을 지운다(검토받지 않은 파일을 apply하지 않게)
$env:AWS_REQUEST_CHECKSUM_CALCULATION = 'when_required'; tofu "-chdir=infra/vault" init
tofu "-chdir=infra/vault" plan "-out=t099-vault.tfplan"; $planRc = $LASTEXITCODE
if ($planRc -ne 0) { Remove-Item infra/vault/t099-vault.tfplan -ErrorAction SilentlyContinue }
"plan exit=$planRc (기대 0) · t099-vault.tfplan 있음=$(Test-Path infra/vault/t099-vault.tfplan)(exit 0이면 True · 아니면 False — 멈추고 V6)으로)"
```

정지점(plan 검토): V2의 출력에서 아래 두 줄만 복사해 컨트롤러에 붙이고, 컨트롤러가 「plan 확인됨」 줄을 보낼 때까지 V3을 붙이지 않는다. 그 밖의 출력은 붙이지 않는다.

- 개수 줄 — 기대: `Plan: 0 to add, 1 to change, 0 to destroy.`
- 주소 줄(`# <주소> will be updated in-place`) — 기대 정확히 하나: `# vault_policy.this["eso-platform"] will be updated in-place`
- 붙이지 않고 눈으로만: 그 주소 블록 안의 정책 차이가 grafana-cloud deny 두 줄을 더하는 것뿐이고 기존 줄(read 두 줄 · access deny 두 줄)은 그대로인지 본다(정책 글자는 비밀이 아니다 — §4 T076 기록 칸 「`policies.tf`와 줄 단위 일치」와 같은 확인). 다르면 그 사실만 알린다(「정책 차이 다름」).

갈래: ① 기대 그대로 → 두 줄을 붙이고 「plan 확인됨」을 기다린다 → V3에 `apply` → V4 → V5 → V6. ② plan exit 0인데 개수 줄 대신 `No changes.`(deny가 이미 라이브) → 그 줄만 붙인다 → 컨트롤러 답 뒤 V3에서 `apply` 말고 다른 글자(plan 파일 삭제) → V4 → V6. ③ 그 밖(add · change 2건 이상 · destroy · 다른 주소 · 정책 차이 다름 · plan 오류) → 개수 줄과 주소 줄(plan 오류면 오류 첫 줄 — 토큰 · 값이 없는지 붙이기 전에 본다)만 붙이고 멈춘다 → V3에서 `apply` 말고 다른 글자 → V6(원인 조사와 다음 조치는 컨트롤러 · 사용자 — destroy는 `.claude/rules/infra.md` 「OpenTofu」).

```powershell
# V3) apply(창 D — 컨트롤러의 「plan 확인됨」 줄을 받은 뒤에만 · 정지점에 apply를 쳐야 돈다 · 어느 갈래든 plan 파일을 지운다)
if ((Read-Host '컨트롤러의 「plan 확인됨」을 받았으면 apply 입력(그 밖 = 중단)') -ceq 'apply') {
  try { tofu "-chdir=infra/vault" apply t099-vault.tfplan; "apply exit=$LASTEXITCODE (기대 0 — 끝 줄 Apply complete! Resources: 0 added, 1 changed, 0 destroyed.)" }
  finally { Remove-Item infra/vault/t099-vault.tfplan -ErrorAction SilentlyContinue; "t099-vault.tfplan 남음=$(Test-Path infra/vault/t099-vault.tfplan) (기대 False)" }
} else { Remove-Item infra/vault/t099-vault.tfplan -ErrorAction SilentlyContinue; "중단 — apply하지 않았다 · t099-vault.tfplan 남음=$(Test-Path infra/vault/t099-vault.tfplan) (기대 False) · 갈래 ②(No changes.)면 V4 → V6 · 그 밖은 V6" }
```

apply 오류(exit ≠ 0)면 다시 apply하지 않는다 — V4(지금 정책 상태 — 읽기 전용)의 판정 줄과 오류 첫 줄(토큰 · 값이 없는지 붙이기 전에 본다)을 컨트롤러에 알리고 V6으로 간다. 다시 하려면 새 창 D에서 V1부터다(창 시작 체크리스트 → 신원 확인 → 새 plan → 검토 → apply — V6이 `VAULT_*`를 지웠고 V2는 V1의 출력이 기대값일 때만 돈다).

```powershell
# V4) 정책 되읽기(창 D — 읽기 전용 · V3에서 apply했을 때 또는 갈래 ② · 정책 글자는 비밀이 아니지만 화면에는 판정 줄만 낸다)
#     아래 세 줄이 모두 기대값일 때만 다음으로 간다(apply했으면 V5) · 갈래 ②면 V6)). 하나라도 다르면 kv 시드로 가지 않는다 — 세 줄을 컨트롤러에 알리고 V6)으로.
$pol = @(vault policy read eso-platform); $polRc = $LASTEXITCODE
$norm = @($pol | ForEach-Object { $_.Trim() -replace '\s+', ' ' } | Where-Object { $_.Length -gt 0 })
foreach ($w in 'path "kv/data/platform/grafana-cloud/*" { capabilities = ["deny"] }', 'path "kv/metadata/platform/grafana-cloud/*" { capabilities = ["deny"] }') { "$w → $(@($norm | Where-Object { [string]::Equals($_, $w, [StringComparison]::Ordinal) }).Count)번 (기대 1)" }
"read exit=$polRc (기대 0) · grafana-cloud가 든 줄=$(@($norm | Where-Object { $_.Contains('grafana-cloud') }).Count)개 (기대 2) · 정책 줄 수=$($norm.Count) (기대 6 — infra/vault/policies.tf eso-platform: read 2 · access deny 2 · grafana-cloud deny 2)"
```

되읽기 판정: deny 두 줄이 각각 정확히 한 번 · `grafana-cloud`가 든 줄이 그 둘뿐 · 정책 줄 수가 `policies.tf`와 같은 6이어야 한다(줄마다 앞뒤 공백을 지우고 공백 연속을 한 칸으로 정규화한 뒤 글자 그대로 비교). T099 시드 블록 R · W는 값을 묻기 전에 같은 정책을 더 엄격하게(한 줄 규칙 꼴 · 내장 `default` 정책까지) 다시 읽는다 — 여기서 어긋나면 그 블록도 `STOP deny-missing`으로 멈춘다. 정책 줄 수만 다르면 tofu 밖 변경일 수 있다 — `vault policy read eso-platform` 출력(정책 글자 — 비밀 아님)을 사람 눈으로 보고 컨트롤러에게 알린다.

```powershell
# V5) 확인 plan(창 D — V3에서 apply했을 때만 · -out 없이 plan 파일을 남기지 않는다)
tofu "-chdir=infra/vault" plan "-detailed-exitcode"; "확인 plan exit=$LASTEXITCODE (기대 0 · 2 = 차이 · 1 = 오류)"
```

확인 plan 판정: 출력에 `No changes.`가 있고 exit 0이어야 한다. 차이(exit 2)나 오류(exit 1)면 다시 apply하지 않는다 — 개수 줄과 주소 줄만 컨트롤러에 보고하고 V6으로 간다.

```powershell
# V6) 창 종료(어느 갈래든 마지막에 — 성공 · plan 오류 · apply 오류 · 중단)
"저장소 루트=$(Test-Path infra/vault/policies.tf) (기대 True — False면 아래 삭제 · 확인이 엉뚱한 곳을 본다: 저장소 루트로 옮긴 뒤 이 블록을 다시)"
Remove-Item infra/vault/t099-vault.tfplan -ErrorAction SilentlyContinue
Remove-Item Env:VAULT_TOKEN, Env:VAULT_ADDR, Env:AWS_REQUEST_CHECKSUM_CALCULATION -ErrorAction SilentlyContinue
Test-Path infra/vault/t099-vault.tfplan   # False
Test-Path "$env:USERPROFILE\.vault-token"   # False
@(Get-ChildItem Env: | Where-Object { $_.Name -like 'VAULT_*' }).Count   # 0
# 이어서 kv 시드(「운영자 준비물」 4 — bootstrap.md §4 T099)로 가면 이 창 D를 닫는다(그 절은 블록마다 새 창 D · VAULT_* 없는 창) — 창 A · 창 C는 그 절의 ③ R이 끝날 때까지 연다.
# 여기서 끝내면 docs/runbooks/vault-unseal.md §0 「창 종료 체크리스트(창 D)」의 나머지(창 C port-forward 종료 · 창 A 터널 리스너 종료와 ~/.cloudflared 캐시 토큰 삭제)
```

- 컨트롤러에 알리는 꼴(예): `V2 정지점: Plan: 0 to add, 1 to change, 0 to destroy. · # vault_policy.this["eso-platform"] will be updated in-place · 정책 차이 = grafana-cloud deny 두 줄 추가(눈)` → (「plan 확인됨」 뒤) `V3 apply exit=0 · V4 deny 두 줄 각 1번 · grafana-cloud 줄 2개 · 정책 줄 6 · read exit 0 · V5 확인 plan exit=0 · V6 plan 파일 False · .vault-token False · VAULT_* 0`
- 기록: 실행 뒤 컨트롤러가 [bootstrap.md §4 T099](../../docs/runbooks/bootstrap.md#t099--grafana-iac-자격-kv-시드kvplatformgrafana-cloudiac--alerting) 기록 칸 「선행」 행에 위 줄과 시각(KST, Z 병기)을 적는다(토큰 · 값은 적지 않는다).
- V1이 기대와 다르면: Vault 상태 이상(`initialized` False · `sealed` True)은 vault-unseal.md §1 · §2 · `cluster_name`이 다르면 창 C의 kubeconfig · 컨텍스트 확인 · 「첫 해석」이 Application이 아니면 그 함수 · 별칭 정의를 걷어낸 새 창 D에서 V1부터 · `VAULT_*`가 있으면 그것이 없는 새 창 D에서 V1부터 · `~/.vault-token`이 있으면 멈추고 사용자에게 보고한다(`vault login`이 남긴 토큰 파일 — 지울지 · 회전할지는 사용자 판단).

## 첫 apply 기록(2026-12-24)

T099 보정 2026-12-24 — 운영자 창(13:0x–14:3x KST · 값 · 토큰 · webhook은 어디에도 적지 않는다). 시드 블록 기록은 [bootstrap.md §4 T099 기록 칸](../../docs/runbooks/bootstrap.md#t099--grafana-iac-자격-kv-시드kvplatformgrafana-cloudiac--alerting)이다.

- 차례와 결과: 「Vault deny 선행 블록」 V1–V6(update 1 · 되읽기 deny 둘 각 1번 · 확인 plan `No changes.`) → kv 시드 R → W → R(`w1gx=PASS iac=seeded(v1) alerting=seeded(v1) readback=match` · 같은 판 R) → 알림 정책 사전 확인(기본 정책 하나 · 중첩 0 · Time intervals 0 · contact point는 기본 `empty`와 손으로 만든 미사용 둘 — 위 「알림 정책 사전 확인」 보정) → plan `Plan: 8 to add, 0 to change, 0 to destroy.`(contact point 두 블록 가림 · `alert_email=contact@joshuatech.dev`) → apply.
- 첫 apply는 절반만 됐다: 폴더 · mute timing · 대시보드 셋 · 규칙 그룹(13)은 만들어졌고 contact point가 `400 … not members of this organization`으로 실패해 알림 정책(그 contact point에 기댄다)도 만들어지지 않았다. 원인 = Free/Trial 등급의 이메일 수신자 제한(위 「운영자 준비물」 6). 사용자 결정 = `contact@joshuatech.dev`를 조직에 Viewer로 초대 · 수락 → 다시 plan `2 to add` → apply `2 added`.
- 그 뒤 확인 plan이 `No changes.`가 아니었다: contact point `- discord` 둘 · `+ discord` 하나(가림). 스택 UI의 `jt-platform` 통합이 Discord 2 · Email 1이었다 — provisioning API는 통합마다 따로 만들므로, 첫 apply가 Discord 통합을 먼저 만든 뒤 이메일에서 실패해 그 Discord 하나가 상태 밖에 남았고 재적용이 또 하나를 만들었다. 검토한 plan `0 to add, 1 to change, 0 to destroy.` → apply → 확인 plan `No changes.` → UI 통합 Discord 1 · Email 1. **교훈**: 통합이 여럿인 contact point의 생성이 중간에서 실패하면 다시 apply한 뒤 확인 plan과 UI 통합 수를 반드시 본다(중복이면 같은 꼴의 차이로 드러나고 한 번 더 검토 · apply로 정리된다).
- 시험 알림(「첫 apply 뒤 시험 알림」): 이메일(`contact@` → 전달 메일함) · Discord 둘 다 도착.
- T096 회차 3(관측 검사 — Viewer 토큰 · 운영자): `18 passed, 1 failed, 1 skipped` — rules-1–3(규칙 13 · `runbook_url` 13 · 전부 정상 · 멈춤 없음) · mute-1(`k3s-upgrade-window`) PASS · 남은 FAIL = traces-1(앱 트레이스 — T098 G-PR3/4) · SKIP = sentry-1(T100).
- 남은 것: 관리하지 않는 contact point 셋(`empty` — apply 뒤 미사용 · `joshua-email` — 개인 주소 · `joshuatech-discord`)의 정리는 사용자 결정 · 런북 링크는 모노레포 PR #2가 main에 병합될 때까지 404(UD-1 = A — 위 「런북 링크 확인」) · `data.vault_kv_secret_v2` deprecated 경고(provider가 `discord.url`의 write-only 변형을 내면 ephemeral로 — `data.tf` 머리).

## 라이브 실측(T096 인계)

`NodeMemoryHigh`는 노드 A · B를 `* on(instance) group_left(nodename) node_uname_info{nodename=…}` 조인으로 가른다. 이 조인은 plan 표에 없는 새 의존이다. 규칙은 `no_data_state = OK`이고 `node_uname_info`는 `MetricsAbsent`의 6개 대상이 아니다. 그래서 조인이 비면 RAM 경보가 아무 알림 없이 영구히 정상으로 남는다(fail-open). 조인이 비는 경우는 `node_uname_info`가 T098 허용 목록에서 빠질 때, `uname -n`이 OCI hostname_label과 다를 때(FQDN 등), `instance` 라벨이 어긋날 때, 노드 호스트 방화벽(`infra/bootstrap/host-prep.sh`의 `rules.v4`)이 노드 IP:9100을 막을 때다(T096 회차 2 실측 2026-12-23 — 노드 B의 INPUT에 9100 허용이 없어 노드 B 시리즈가 비었다 · VD-T098-d).

첫 apply 뒤 T096에서 Grafana Explore(데이터 소스 `grafanacloud-joshuatech-prom` · instant 질의)로 아래를 단언하고 결과를 증거로 남긴다.

1. `count by (nodename) (node_uname_info{nodename=~"joshtech-api|joshtech-cache"})` → 정확히 2 시리즈(nodename 둘 · 값 각 1)
2. `(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) * on(instance) group_left(nodename) node_uname_info{nodename="joshtech-api"}` → 정확히 1 시리즈
3. `(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) * on(instance) group_left(nodename) node_uname_info{nodename="joshtech-cache"}` → 정확히 1 시리즈
4. 대시보드 `jt-node-ram-budget`의 stat 패널 2개(노드 A · 노드 B — 식은 2 · 3과 같다)가 값을 보인다. 1–3과 같은 증거에 함께 기록한다.

하나라도 어긋나면 규칙 · 대시보드를 고치기 전까지 `NodeMemoryHigh`는 감시 공백이다. 노드 재이미징 · 호스트 이름 변경 · T098 허용 목록 변경 · `host-prep.sh` 재실행(호스트 방화벽 변경) 뒤에도 다시 돈다. 시험 `readme-live-1`이 2 · 3의 질의를 규칙 식(임계를 뺀 조인)과 대시보드 stat 패널 식에 고정한다.

## 전제(T098 수집 범위)

규칙과 대시보드는 아래 지표가 Grafana Cloud에 도착한다고 전제한다. 이 가운데 `MetricsAbsent`가 지키는 것은 6개뿐이므로, 나머지는 T098의 허용 목록(allowlist) · 스크레이프 선언과 T096 검사로 확인한다.

- node-exporter: `node_memory_MemTotal_bytes` · `node_memory_MemAvailable_bytes` · `node_uname_info` · `node_filesystem_avail_bytes` · `node_filesystem_size_bytes` · textfile `platform_backup_last_success_timestamp`(수집 뒤 구성 요소 라벨 = `exported_component` — 위 「알림 규칙」 요약 라벨 · T096 회차 2 보정 2026-12-23 — DJ-T096-1 · prom-9)
- kubelet · cAdvisor: `kubelet_volume_stats_used_bytes` · `kubelet_volume_stats_capacity_bytes` · `container_memory_working_set_bytes`
- kube-state-metrics: `kube_resourcequota` · `kube_job_status_failed` · `kube_node_status_allocatable` · `kube_pod_container_resource_requests` · `kube_pod_container_status_restarts_total` · `kube_pod_status_ready` · `kube_pod_container_status_last_terminated_reason`
- 애플리케이션 · 플랫폼: `argocd_app_info` · `vault_core_unsealed` · `barman_cloud_cloudnative_pg_io_last_available_backup_timestamp`(barman-cloud 플러그인 — 위 「알림 규칙」 편차 · in-core `cnpg_collector_last_available_backup_timestamp`는 플러그인 백업에서 0이라 알림 · 부재 감시에 쓰지 않는다 · T096은 두 값을 함께 기록한다) · `certmanager_certificate_expiration_timestamp_seconds` · `externalsecret_status_condition` · `outbox_pending` · `outbox_oldest_pending_seconds` · `outbox_dead_total` · `kafka_server_replicamanager_underreplicatedpartitions` · `traefik_service_request_duration_seconds_count`

## 검증

```powershell
pwsh -NoProfile -File tests/scripts/grafana-config.tests.ps1
```

하네스가 정적 계약과 tofu 셋(`fmt -check` · 임시 사본의 `init -backend=false` · `validate -json`)을 함께 돈다. 실제 디렉터리에서 `init`하지 않는 이유는 운영자가 S3 백엔드로 init한 뒤면 `-backend=false`도 백엔드 프로파일을 읽기 때문이다(tests/infra/tofu.tests.ps1 1b와 같은 방식).
