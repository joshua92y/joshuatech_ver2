# Runbook: secret-rotation

> access-token-rotation을 대체하는 **시크릿 회전 런북**이다 — 회전 매트릭스(시크릿 → Vault 경로 → 소비자 → 재적재 단계 → 주기)와 캘린더(FR-041 · T084 목록 · T114 완성). Vault 경로 · 키 · store의 정본은 [data-model §8 SecretPath](../../specs/003-platform-foundation/data-model.md)이고, 이 문서는 **회전 순서 · 반영 경로 · 주기**만 정한다. 월간 점검(캘린더 대조 포함)은 [incident-response.md](incident-response.md#월간-점검)에 있다.

## 목적

- 모든 운영 비밀에 대해 「어디에 있고 · 누가 읽고 · 바꾸면 무엇이 다시 읽어야 하고 · 언제 바꾸나」를 한 표로 고정해, 회전이 반쪽(Vault만 바뀌고 소비자는 옛 값)으로 끝나지 않게 한다.
- 만료일이 있는 자격(서비스 토큰 · CA · 키)을 캘린더로 모아 만료 사고를 막는다.
- 유출 의심 · Vault 복원 뒤의 재투입 순서를 정한다.

## 전제

- **사람 · 자격**: 운영자만 — Vault root(T084 뒤 OIDC admin) · Cloudflare 대시보드 · GitHub 저장소/Environment 설정 · OCI 콘솔 · Authentik 관리 UI · Sentry · Grafana Cloud · admin kubeconfig. 에이전트는 값을 받지 않고 이 문서의 명령을 실행하지 않는다(`.claude/rules/infra.md` · UD-15).
- **비밀 위생**: [vault-unseal.md](vault-unseal.md) §0 그대로 — 창 시작 체크리스트 · 비밀이 새는 6곳 · 토큰은 환경 변수로만. 값은 화면 · 파일 · argv · 클립보드 기록에 내지 않는다. Vault 쓰기는 `vault kv put "-cas=<현재 판>" <경로> -`(JSON을 stdin으로) 또는 `vault kv patch "-cas=<n>"` — T075 · T082 운영자 블록 선례. 기록에는 판 번호 · 시각만 남기고 값 · 해시를 적지 않는다.
- **반영 경로 다섯 가지**(매트릭스의 「재적재 단계」 열이 이 이름을 쓴다):
  - **ESO → Reloader**: Vault 값 → ExternalSecret `refreshInterval` 5분 안에 Secret 갱신 → `reloader.stakater.com/auto` 붙은 Deployment 롤아웃.
  - **ESO → CNPG**: `data` ns Secret(`cnpg.io/reload` 라벨) → CNPG가 managed role 비밀번호를 다시 적용(재적용 조건은 restore-drill §10 VD-6 — 저절로 안 되면 DatabaseRole 쪽 갱신이 필요하다).
  - **Workers Secrets**: ESO 밖 — 운영자가 Worker마다 `wrangler secret put <이름>`(prod Worker · preview Worker 따로 — contracts/bff-api.md).
  - **GitHub secret**: Environment `production` · 저장소 secret — 운영자가 GitHub 설정에서 교체.
  - **노드 파일 · 비밀번호 관리자**: Vault 밖(K3s 토큰 · OpenTofu 자격 · 읽기 토큰).
- **순서 원칙**: 새 자격 발급 → 소비자 반영 확인 → **옛 자격 폐기는 맨 마지막**(폐기 전까지는 Vault kv 이전 판으로 되돌릴 수 있다 — 「되돌리기」).

## 절차

### 회전 매트릭스

| 시크릿 | Vault 경로 | 소비자 | 재적재 단계 | 주기 |
|---|---|---|---|---|
| Access 서비스 토큰 `web-bff-{dev,prod}` | `kv/{env}/access/web-bff` | BFF Worker(prod = `web-bff-prod` · preview = `web-bff-dev`) | Cloudflare에서 새 토큰 발급(`infra/cloudflare` 선언) → Vault `-cas` → Workers Secrets: `wrangler secret put CF_ACCESS_CLIENT_ID` · `CF_ACCESS_CLIENT_SECRET`(Worker마다) → BFF 호출 200 확인 → 옛 토큰 폐기 | 1년(만료 전 — 캘린더) |
| Access 서비스 토큰 tester `tester-m2m` · `tester-k8s` | `kv/platform/access/tester-m2m` · `kv/platform/access/tester-k8s`(ESO 밖 — `eso-platform` deny) | tester(`tester-m2m` = T076 O-8 블록 · `tester-k8s` = `k8s` Access 앱) | 새 발급 → Vault `-cas`(JSON stdin) → 다음 tester 실행에서 확인 → 옛 토큰 폐기 | 1년 |
| Access 앱 AUD 태그 | — (비밀 아님 · overlay ConfigMap `ACCESS_AUD_M2M` · `ACCESS_AUD_ADMIN`) | pod JWT 검증(django-common) | Access 앱을 다시 만들 때만 바뀐다 → overlay ConfigMap PR → Reloader | 이벤트(앱 재생성) |
| Authentik client secret(OIDC provider — `web-bff` · `web-bff-dev` · pod provider) | `kv/{env}/authentik/web-bff` · `kv/{env}/authentik/<pod>` | BFF Worker(`WEB_BFF_CLIENT_SECRET`) · pod `-env` | Authentik에서 재생성(blueprint · 관리 UI) → Vault → BFF는 `wrangler secret put WEB_BFF_CLIENT_SECRET` · pod는 ESO → Reloader | 1년(T084 뒤 확정) |
| Authentik 서비스 계정 토큰(prod `identity-admin` · dev `identity-admin-ro` — dev는 read만) | `kv/{env}/authentik/identity-admin` 키 `api_token` | identity-admin `-env` | 새 토큰 발급(만료일 지정) → `vault kv patch "-cas=<n>"` → ESO → Reloader → 옛 토큰 삭제 | 토큰 만료 전(캘린더) |
| Authentik `AUTHENTIK_SECRET_KEY`(쿠키 서명 키 · embedded outpost의 API 자격이기도 하다) | `kv/platform/authentik` 키 `secret_key`(G2 전 정리 뒤 남는 유일한 키 — data-model §8) | Authentik server · worker(ExternalSecret `authentik-secret-key`) | 새 값(CSPRNG — T080 블록 W 꼴) → `vault kv put "-cas=<n>"`(JSON stdin) → ESO → Authentik server · worker 롤아웃(Reloader 대상이 아니면 운영자 `rollout restart`) → 로그인 · forwardAuth 확인. 회전 = **모든 Authentik 세션 무효**(사용자 · 관리자 재로그인) | 정기 회전 없음 — 유출 의심 때만(T080 설계: 첫 설치 뒤 바꾸지 않는다) |
| Authentik 소셜 로그인 OAuth 앱 비밀(GitHub · Google) | `kv/platform/authentik/sources/github` · `kv/platform/authentik/sources/google` 키 `client_secret`(+ `client_id`) | Authentik 소셜 로그인 소스 blueprint(env 무관 · 앱 1개씩) | 발급처(GitHub OAuth App · Google Cloud 콘솔)에서 새 secret 추가 → Vault `-cas`(JSON stdin) → ESO → Authentik worker 롤아웃(blueprint 재적용 — 반영 경로는 그 blueprint 과제가 정한다) → 소셜 로그인 1회 확인 → 발급처에서 옛 secret 삭제 | 1년 · 유출 의심 즉시(T084 뒤 확정) |
| E2E 로컬 사용자 자격(`e2e@joshuatech.dev`) | `kv/platform/authentik/e2e` 키 `password` · `totp_seed` — **둘 함께** | Authentik blueprint(사용자 생성) · tester(Vault role `e2e-reader`) | 새 비밀번호 + 새 TOTP seed → Vault `-cas`(JSON stdin) → ESO → Authentik worker 롤아웃(blueprint 재적용 — 비밀번호 · TOTP 장치 갱신 동작은 그 blueprint 과제가 정한다) → 다음 tester 실행에서 로그인 확인 | 1년 · 유출 의심 즉시(T084 뒤 확정) |
| `SESSION_ENCRYPTION_KEY`(BFF 세션 쿠키 키 · 버전 접두 이중 키 창) | `kv/{env}/web/session` 키 `encryption_key` | BFF Worker(prod = prod 값 · preview = dev 값) | 새 키 = 16진 64자(`openssl rand -hex 32` 꼴 — contracts/bff-api.md) → Vault → `wrangler secret put SESSION_ENCRYPTION_KEY`. 쿠키는 `v1.` 버전 접두 — 옛 키로 열고 새 키로 봉인하는 이중 키 창은 BFF에 구현된 뒤에만 쓴다. 그 전의 회전 = 모든 세션 재로그인 | 1년 · 유출 의심 즉시 |
| Cloudflare DNS 토큰(cert-manager DNS-01 · 존 DNS:Edit) | `kv/platform/cloudflare/dns-token` | cert-manager | 대시보드에서 같은 스코프로 새 토큰 → Vault → ESO 5분 → 다음 갱신 주문에서 확인(staging으로 시험 가능) → 옛 토큰 폐기. 존 전체 DNS를 쓸 수 있어 폭발 반경이 크다 | 1년 · 유출 의심 즉시 |
| Cloudflare 배포 토큰(OpenTofu `infra/cloudflare` · 계정/존 편집) | — (비밀번호 관리자) | 운영자 `tofu -chdir=infra/cloudflare` | 같은 스코프로 새 토큰(TTL 지정) → 비밀번호 관리자 → `tofu plan` 확인 → 옛 토큰 폐기 | 1년(TTL) |
| Cloudflare prod 배포 토큰(`CLOUDFLARE_API_TOKEN` · Workers Scripts:Edit · TTL · IP 제한) | — (GitHub Environment `production` secret) | `deploy-web.yml` deploy job | 새 토큰(TTL · IP 제한 유지) → Environment secret 교체 → 다음 main 배포 성공 확인 → 옛 토큰 폐기 | TTL 만료 전 |
| Cloudflare 프리뷰 배포 토큰(계정 단위 `Workers Scripts:Edit` — 프리뷰 Worker에만 한정할 수 없다) | — (GitHub 저장소 secret) | `deploy-web.yml` preview job(운영자 PR만) | 같은 꼴 — IP 제한 · 짧은 TTL · PR 트리거 제한이 실질 통제라 셋 다 유지된 채로 교체 | 짧은 TTL(기본 90일 — 사용자 결정으로 바꿀 수 있다) |
| K3s 토큰(서버 토큰 · agent 조인 토큰) | — (노드 A `/etc/rancher/k3s/token` · 비밀번호 관리자) | 노드 B agent · 데이터스토어 기밀 데이터 암호화 | 정기 회전 없음. 유출 의심 때만: `k3s token rotate`(K3s 문서) → 노드 B `token-file` 갱신 → `systemctl restart k3s-agent` → 곧바로 `platform-backup.sh --components k3s`(번들과 토큰의 짝이 바뀐다 — [rollback.md](rollback.md#k3s-롤백) 「전제(K3s)」 번들 · 토큰 짝). **옛 서버 토큰은 비밀번호 관리자에 7일(K3s 번들 보존과 같다) 남긴다** — 회전 전 번들을 복원할 때 config `token-file`에 둘 값이다(restore-drill §10 VD-15). 7일 뒤 지운다. 라이브 미실측(VD-S1) | 유출 의심 때만 |
| Dragonfly ACL 비밀번호 | `kv/{env}/dragonfly/acl`(파일 전문) + `kv/{env}/dragonfly/<user>` — **함께** | Dragonfly(`--aclfile`) · pod `-env`(`DRAGONFLY_URL`) | 두 경로를 같은 창에서 교체 → ESO → Dragonfly는 admin `ACL LOAD`(재시작 아님 — bootstrap.md §4 T075 선례) · pod는 Reloader. 한쪽만 바꾸면 인증이 끊긴다 | 1년 · 유출 의심 즉시 |
| DB 비밀번호(CNPG managed role — `<pod>` owner · app · 공유 `authentik` · `openfga` owner) | `kv/{env}/db/<role 접두>/{owner,app}` · `kv/platform/db/{authentik,openfga}/owner` | CNPG DatabaseRole(`passwordSecret` — `data` ns) · pod `-env` · `-migrate` · Authentik · OpenFGA | Vault → ESO → CNPG(`cnpg.io/reload` — 위 「ESO → CNPG」) → 소비자 Reloader → 로그인 확인(PostSync 검사 Job · `/ready`) | 1년 |
| Kafka SCRAM(KafkaUser 비밀번호) | `kv/{env}/kafka/<pod>` | Strimzi KafkaUser(`data` ns · `vault-data`) · pod `-env` | Vault → ESO → User Operator가 SCRAM 자격 갱신 → pod Reloader → relay 로그에 인증 오류 0 | 1년 |
| OpenFGA preshared 키 | `kv/platform/openfga/preshared` + `kv/{dev,prod}/openfga/preshared` — **셋 함께**(같은 값) | OpenFGA 서버(`authn.preshared`) · identity-admin `-env` | T082 블록 W′1 · W′2 꼴(CSPRNG 43자 · 세 값 SHA-256 같음 판정) → ESO → Reloader. 지금 꼴은 겹침 없는 교체(서버 · 호출자 같은 창 · 짧은 끊김). 겹침 회전 꼴은 T084가 data-model §8 줄을 먼저 고쳐 정한다 | 1년 |
| GitHub App 개인키(`JOSHUATECH_CI_APP_PRIVATE_KEY` — tasks 표기 `JT_CI_APP_PRIVATE_KEY`) | — (GitHub Environment `production` secret) | publish-pod 워크플로 · gitops bump PR | App 설정에서 새 키 생성 → Environment secret 교체(같은 창) → 워크플로 1회 성공 확인 → App에서 옛 키 삭제 | 1년(GitHub App 키는 만료가 없어 캘린더로 강제) |
| `SENTRY_AUTH_TOKEN` | — (GitHub Environment `production` secret) | web 빌드(소스맵 업로드) | Sentry에서 새 토큰 → secret 교체 → 다음 배포 확인 → 옛 토큰 폐기 | 1년 |
| Grafana Viewer 서비스 계정 토큰(`joshuatech-grafana-viewer`) | — (비밀번호 관리자) | tester · `tests/platform/observability.tests.ps1`(T096) | 새 토큰 → 비밀번호 관리자 갱신 → 검사 1회 → 옛 토큰 삭제 | 1년(만료 Never로 발급됐다 — 캘린더로 강제) |
| Grafana 스택 서비스 계정 토큰(Admin — T099 `infra/grafana` 전용) | `kv/platform/grafana-cloud/iac` 키 `token` — **ESO 밖 · infra/grafana 전용**(`eso-platform` 정책의 `kv/{data,metadata}/platform/grafana-cloud/*` deny — data-model §8) | 운영자 `tofu -chdir=infra/grafana`(ephemeral 읽기 — plan · 상태 파일에 값 0) | 같은 서비스 계정에 새 토큰(만료일 지정) → `vault kv put "-cas=<n>"`(JSON stdin) → `tofu -chdir=infra/grafana plan`이 인증돼 `No changes` → Grafana에서 옛 토큰 삭제 | 1년(만료일 지정 — 캘린더) · 유출 의심 즉시 |
| Grafana 알림 Discord webhook URL | `kv/platform/grafana-cloud/alerting` 키 `discord_webhook_url` — **ESO 밖 · infra/grafana 전용**(같은 deny) | `infra/grafana` contact point `jt-platform`(data 소스로 읽어 상태 파일에 남는다 — `infra/grafana/data.tf`) | Discord에서 새 webhook → Vault `-cas`(JSON stdin) → `tofu plan`(contact point만 바뀐다) → apply(운영자) → 시험 알림 1회 → Discord에서 옛 webhook 삭제(상태 파일 이전 판에 남은 옛 URL을 무력화한다) | 1년 · 유출 의심 즉시 |
| Grafana Cloud Alloy 쓰기 토큰(스택 Access Policy — scope `metrics:write` · `logs:write` · `traces:write` · 토큰 하나를 세 신호가 함께 쓴다)(T098 보정 2026-12-14) | `kv/platform/grafana-cloud` 키 `token`(맨 경로 — `eso-platform`이 읽는다 · 하위 `iac` · `alerting` deny와 무관. 같은 경로의 URL · username 6키는 비밀이 아니고 스택을 옮길 때만 바뀐다 — data-model §8) | Alloy(`monitoring` — ExternalSecret `grafana-cloud-credentials` → Secret → Alloy `remote.kubernetes.secret`) | 같은 Access Policy에 새 토큰(만료일 지정) → `vault kv patch "-cas=<n>" kv/platform/grafana-cloud -`(JSON stdin · `token` 키만 — 나머지 6키는 그대로) → ESO `refreshInterval` 5분 안에 Secret 갱신 → Alloy가 다음 폴링(`remote.kubernetes.secret` 기본 1분)에 새 값을 읽는다(재시작 없음 — `monitoring`은 Reloader 감시 ns 밖) → Grafana Cloud에 지표 · 로그 · 트레이스가 계속 들어오고 Alloy 로그에 401 0 → 옛 토큰 삭제 | 1년(만료일 지정 — 캘린더) · 유출 의심 즉시 · (T098 보정 2026-12-16) 첫 토큰은 만료 Never로 발급됐다(2026-09-02 · 포털 확인) — Viewer 토큰(위 행)과 같게 캘린더로 강제하고, 회전 때 새 토큰부터 만료일을 지정한다 |
| Authentik 웹훅 HMAC 비밀 | `kv/{env}/authentik/webhooks/<pod>` | Authentik NotificationTransport(`vault-data`) · pod `-env` | 새 값(CSPRNG 43자 · dev ≠ prod) → ESO → 양쪽 Reloader. 서명이 어긋난 사이의 웹훅은 401 → 일 1회 reconcile이 보정 | 1년 · 유출 의심 즉시 |
| Django `SECRET_KEY` | `kv/{env}/django/<pod>` | pod `-env` | 새 값(50자 이상 · dev ≠ prod) → ESO → Reloader. 회전하면 `sub_hash`가 바뀌고 admin 세션이 무효가 된다 | 유출 의심 때만 |
| cloudflared 터널 토큰 · OCI `svc-s3-backup` Customer Secret Key(T098 보정 2026-12-14 — Grafana Cloud Alloy 토큰은 위 자기 행으로 옮겼다) | `kv/platform/cloudflare/tunnel` · `kv/platform/oci/s3` | cloudflared · CNPG barman-cloud | 새 자격 → Vault → ESO → Reloader(cloudflared) · 다음 Backup 성공(barman) → 옛 자격 폐기. 터널 토큰 회전 중 끊기면 [break-glass.md](break-glass.md) | 1년 |

### 회전 공통 순서(한 행을 돌 때)

1. **판정 블록(읽기)**: 그 경로의 현재 판(`vault kv metadata get <경로>`의 `current_version`) · 소비자 상태(ExternalSecret Ready · 파드 Ready) · 옛 자격의 만료일. 값은 읽지 않는다.
2. **정지점 → 쓰기 블록**(판정과 다른 블록): 새 자격 발급 또는 CSPRNG 생성 → `vault kv put "-cas=<판>" <경로> -`(JSON stdin) → 되읽기는 해시 비교만(화면에 값 0).
3. **반영 확인**: 매트릭스의 재적재 단계 — ESO `SecretSynced` · 롤아웃 완료 · 소비자 정상 호출.
4. **옛 자격 폐기**: 발급처에서 폐기 · 삭제. 폐기 뒤 옛 자격으로 한 번 시도해 거절(401/403)을 본다.
5. **기록**: 아래 「검증」 기록 표 한 행(경로 · 새 판 번호 · 시각) · 캘린더의 다음 기한 갱신.

### 유출 의심 · Vault 복원 뒤

- **유출 의심**: 해당 행을 주기와 무관하게 즉시 돈다. 범위가 불분명하면 같은 보관처(Vault 경로 접두 · 같은 창에서 다룬 값)의 행을 함께 돈다. break-glass를 쓴 뒤에도 같다.
- **Vault 복원 뒤**(restore-drill §5 · vault-unseal §7): 복원은 kv와 토큰 저장소를 스냅샷 시점으로 되감는다 — ① 스냅샷 시점 이후에 회전한 행을 이 매트릭스에서 골라 새 값으로 다시 넣는다(옛 값이 되살아난 상태이므로) ② `vault list auth/token/accessors`를 복원 전 목록 · 폐기 기록과 대조해 되살아난 토큰을 revoke한다 ③ ESO `SecretSynced`를 확인한다.

### 캘린더

만료일은 발급처에서 읽어 「다음 기한」 열을 채운다(값 · 토큰은 적지 않는다). 월간 점검 M3([incident-response.md](incident-response.md#월간-점검))가 다음 60일 안의 행을 고른다.

| 항목 | 만료 · 주기 | 다음 기한 | 확인 위치 |
|---|---|---|---|
| Access 서비스 토큰(`web-bff-dev` · `web-bff-prod` · `tester-m2m` · `tester-k8s`) | 1년(발급일 + 1년) | 발급일 기준 — 대시보드에서 읽어 채운다(기록 대기) | Cloudflare Zero Trust → Access → Service Auth |
| AOP CA(Cloudflare Origin Pull 루트) | 2029-11-01(notAfter) | 2029-11 이전 — Cloudflare 공지에 따라 `infra/bootstrap/cloudflare-origin-pull-ca.yaml` 교체 | `tests/infra/cloudflare-origin-pull-ca.tests.ps1`(잔여일 WARN) |
| GitHub App 개인키 | 1년(정책 — 키 자체는 만료 없음) | 마지막 생성일 + 1년(기록 대기) | GitHub App 설정 → Private keys |
| Cloudflare 프리뷰 배포 토큰 | 토큰 TTL(기본 90일) | 토큰 만료일(기록 대기) | Cloudflare API Tokens |
| Cloudflare prod 배포 토큰 · OpenTofu 배포 토큰 · DNS 토큰 | 토큰 TTL · 1년 | 토큰 만료일(기록 대기) | Cloudflare API Tokens |
| Authentik 서비스 계정 토큰(`identity-admin` · `identity-admin-ro`) | 토큰 만료일(발급 때 지정) | T084 뒤 채운다 | Authentik 관리 UI → Tokens |
| Grafana Viewer · Sentry 읽기 · Cloudflare Analytics 읽기 토큰 | 1년(정책) | 발급일 + 1년(bootstrap.md §0 토큰 표 발급일) | 각 서비스 |
| Grafana 스택 서비스 계정 토큰(`kv/platform/grafana-cloud/iac`) | 토큰 만료일(발급 때 지정) | 발급 뒤 채운다(T099 운영자 준비물 — 기록 대기) | Grafana Cloud → Administration → Service accounts |
| Grafana Cloud Alloy 쓰기 토큰(`kv/platform/grafana-cloud` 키 `token` · scope `metrics:write` · `logs:write` · `traces:write`)(T098 보정 2026-12-14) | 토큰 만료일(발급 때 지정) — (T098 보정 2026-12-16) 첫 토큰은 만료 Never: 1년(정책 · 캘린더로 강제) | **2027-09-02**(포털 생성일 2026-09-02 + 1년 · 2026-12-16 확인 — 정책 realm 스택 하나 · scope 셋 정확 · Last used Never) | Grafana Cloud 포털 → Security → Access Policies(그 정책의 토큰 목록) |
| LE 와일드카드 인증서 | 자동 갱신(cert-manager) | — | `CertExpiringSoon` 알림([incident-response.md](incident-response.md#cert-expiring-soon)) |
| Vault root 토큰 | revoke 예정(T084 OIDC admin 실증 + quorum 드릴 뒤) | T084 | [vault-unseal.md](vault-unseal.md) §4 · §5 |

## 검증

- **행마다**: ESO `kubectl get externalsecret -A`에서 그 Secret `SecretSynced`(agent-view 가능) · 소비자 롤아웃 완료 · 정상 호출(BFF 200 · 로그인 · Backup · relay 인증 오류 0) · 옛 자격의 거절.
- **전체**: 캘린더의 「다음 기한」이 비어 있는 행이 「기록 대기」 표시 말고는 없다 · T116이 캘린더와 이 매트릭스를 대조한다.
- 기록 표(회전마다 한 행 — 값 · 해시 0):

| 날짜 | 행(시크릿) | 수행자 | 새 판 · 새 만료일 | 옛 자격 폐기 확인 | 비고 |
|---|---|---|---|---|---|
| — | (첫 기록 대기) | — | — | — | — |

## 되돌리기

- **옛 자격 폐기 전**: 새 값이 깨졌으면 Vault kv 이전 판으로 돌린다 — `vault kv rollback "-version=<이전 판>" <경로>`(새 판이 하나 더 생긴다) → 같은 반영 경로(ESO · Workers Secrets · GitHub secret)를 다시 돈다.
- **옛 자격 폐기 뒤**: 되돌릴 수 없다 — 새 자격을 다시 발급해 앞으로 간다. 그래서 폐기는 반영 확인 뒤 맨 마지막이다.
- `SESSION_ENCRYPTION_KEY` · Django `SECRET_KEY`는 되돌려도 그 사이 무효가 된 세션이 돌아오지 않는다(사용자는 다시 로그인한다).
- K3s 토큰을 돌린 뒤 문제가 생기면 [rollback.md](rollback.md#k3s-롤백) 「전제(K3s)」의 번들 · 토큰 짝을 먼저 확인한다(회전 직후 번들을 새로 만든 이유 · 회전 전 번들에는 7일 보관한 옛 서버 토큰).

## 관련 문서

| 문서 | 내용 |
|---|---|
| [data-model §8](../../specs/003-platform-foundation/data-model.md) | Vault 경로 · 키 · store · 소비자의 정본 |
| [contracts/bff-api.md](../../specs/003-platform-foundation/contracts/bff-api.md) | Workers Secrets 이름 · `SESSION_ENCRYPTION_KEY` 꼴 · Worker별 값 |
| [vault-unseal.md](vault-unseal.md) | §0 비밀 위생 · §4 root 토큰 · §7 복원(되감김) |
| [bootstrap.md](bootstrap.md) | §0 토큰 표(발급 기록 · 회전 열의 정본은 이 문서) · §4 시드 블록 선례 |
| [incident-response.md](incident-response.md) | 월간 점검(M3 캘린더 대조) · `ArgoAppUnhealthy`(ESO 실패) |
| [break-glass.md](break-glass.md) | 비상 경로 사용 뒤의 회전 |
