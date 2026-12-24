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
| Access GitHub IdP client secret(GitHub App `joshuatech-cf-access` — 운영자가 Access 뒤 앱에 로그인할 때)(T116 보정 2026-12-16) | — (비밀번호 관리자 → 셸 `TF_VAR_github_oauth_client_secret` — `infra/cloudflare` 상태 파일에 남는다) | Cloudflare Access GitHub IdP(`infra/cloudflare/access.tf`) | GitHub App 설정에서 새 client secret 생성 → 비밀번호 관리자 → 새 셸에 `TF_VAR_*`를 전부 보안 입력(bootstrap.md §3 T039 — 변수 하나가 빠져 Access 정책이 바뀐 사고) → `tofu -chdir=infra/cloudflare plan`의 변경이 IdP 한 건(제자리 갱신 기대)뿐인지 확인 → apply(운영자) → GitHub로 Access 로그인 확인 → GitHub App에서 옛 secret 삭제(상태 파일 이전 판에 남은 옛 값을 무력화한다) | 1년 · 유출 의심 즉시(발급 2026-09-03 — bootstrap.md §1 T011 · 캘린더) |
| Authentik client secret(OIDC provider — `web-bff` · `web-bff-dev` · pod provider) | `kv/{env}/authentik/web-bff` · `kv/{env}/authentik/<pod>` | BFF Worker(`WEB_BFF_CLIENT_SECRET`) · pod `-env` | Authentik에서 재생성(blueprint · 관리 UI) → Vault → BFF는 `wrangler secret put WEB_BFF_CLIENT_SECRET` · pod는 ESO → Reloader | 1년(T084 뒤 확정) · (T116 보정 2026-12-16) 발급 전(T081) — 다음 기한 = 발급일 + 1년 · 캘린더 행은 발급할 때 더한다 |
| Authentik 서비스 계정 토큰(prod `identity-admin` · dev `identity-admin-ro` — dev는 read만) | `kv/{env}/authentik/identity-admin` 키 `api_token` | identity-admin `-env` | 새 토큰 발급(만료일 지정) → `vault kv patch "-cas=<n>"` → ESO → Reloader → 옛 토큰 삭제 | 토큰 만료 전(캘린더) |
| Authentik `AUTHENTIK_SECRET_KEY`(쿠키 서명 키 · embedded outpost의 API 자격이기도 하다) | `kv/platform/authentik` 키 `secret_key`(G2 전 정리 뒤 남는 유일한 키 — data-model §8) | Authentik server · worker(ExternalSecret `authentik-secret-key`) | 새 값(CSPRNG — T080 블록 W 꼴) → `vault kv put "-cas=<n>"`(JSON stdin) → ESO → Authentik server · worker 롤아웃(Reloader 대상이 아니면 운영자 `rollout restart`) → 로그인 · forwardAuth 확인. 회전 = **모든 Authentik 세션 무효**(사용자 · 관리자 재로그인) | 정기 회전 없음 — 유출 의심 때만(T080 설계: 첫 설치 뒤 바꾸지 않는다) |
| Authentik 소셜 로그인 OAuth 앱 비밀(GitHub · Google) | `kv/platform/authentik/sources/github` · `kv/platform/authentik/sources/google` 키 `client_secret`(+ `client_id`) | Authentik 소셜 로그인 소스 blueprint(env 무관 · 앱 1개씩) | 발급처(GitHub OAuth App · Google Cloud 콘솔)에서 새 secret 추가 → Vault `-cas`(JSON stdin) → ESO → Authentik worker 롤아웃(blueprint 재적용 — 반영 경로는 그 blueprint 과제가 정한다) → 소셜 로그인 1회 확인 → 발급처에서 옛 secret 삭제 | 1년 · 유출 의심 즉시(T084 뒤 확정) · (T116 보정 2026-12-16) 발급 전 — 다음 기한 = 발급일 + 1년 · 캘린더 행은 발급할 때 더한다 |
| E2E 로컬 사용자 자격(`e2e@joshuatech.dev`) | `kv/platform/authentik/e2e` 키 `password` · `totp_seed` — **둘 함께** | Authentik blueprint(사용자 생성) · tester(Vault role `e2e-reader`) | 새 비밀번호 + 새 TOTP seed → Vault `-cas`(JSON stdin) → ESO → Authentik worker 롤아웃(blueprint 재적용 — 비밀번호 · TOTP 장치 갱신 동작은 그 blueprint 과제가 정한다) → 다음 tester 실행에서 로그인 확인 | 1년 · 유출 의심 즉시(T084 뒤 확정) · (T116 보정 2026-12-16) 발급 전 — 다음 기한 = 발급일 + 1년 · 캘린더 행은 발급할 때 더한다 |
| `SESSION_ENCRYPTION_KEY`(BFF 세션 쿠키 키 · 버전 접두 이중 키 창) | `kv/{env}/web/session` 키 `encryption_key` | BFF Worker(prod = prod 값 · preview = dev 값) | 새 키 = 16진 64자(`openssl rand -hex 32` 꼴 — contracts/bff-api.md) → Vault → `wrangler secret put SESSION_ENCRYPTION_KEY`. 쿠키는 `v1.` 버전 접두 — 옛 키로 열고 새 키로 봉인하는 이중 키 창은 BFF에 구현된 뒤에만 쓴다. 그 전의 회전 = 모든 세션 재로그인 | 1년 · 유출 의심 즉시 · (T116 보정 2026-12-16) 발급 전(`kv/{env}/web/session` 시드 기록 없음) — 다음 기한 = 발급일 + 1년 · 캘린더 행은 발급할 때 더한다 |
| Cloudflare DNS 토큰(cert-manager DNS-01 · 존 DNS:Edit) | `kv/platform/cloudflare/dns-token` | cert-manager | 대시보드에서 같은 스코프로 새 토큰 → Vault → ESO 5분 → 다음 갱신 주문에서 확인(staging으로 시험 가능) → 옛 토큰 폐기. 존 전체 DNS를 쓸 수 있어 폭발 반경이 크다 | 1년 · 유출 의심 즉시 |
| Cloudflare DDNS 토큰(`joshuatech-ddns-dns-edit` · 존 DNS:Edit + Zone:Read — 존 전체 레코드를 쓸 수 있다)(T116 보정 2026-12-16) | — (비밀번호 관리자) | 기록 없음 — 2026-09-03 발급 기록만 있고, 용도는 「ddns 토큰 용도·회전은 secret-rotation(T084)에서 기록」으로 미뤄진 채 기록되지 않았다(bootstrap.md §0 「토큰 ①」 줄). v2 노드의 공인 주소는 reserved IP다(§1 T009) | 용도를 확인하기 전에는 정하지 않는다 — 쓰지 않으면 대시보드에서 폐기 · 쓰면 위 DNS 토큰 행과 같은 꼴(같은 스코프로 새 토큰 → 소비자 반영 → 옛 토큰 폐기)로 돌리고 캘린더 행(발급 2026-09-03 + 1년 · TTL 기록 없음)을 더한다 | **용도 확인 필요 — 쓰지 않으면 폐기(사람 결정)** |
| Cloudflare 배포 토큰(OpenTofu `infra/cloudflare` · 계정/존 편집) | — (비밀번호 관리자) | 운영자 `tofu -chdir=infra/cloudflare` | 같은 스코프로 새 토큰(TTL 지정) → 비밀번호 관리자 → `tofu plan` 확인 → 옛 토큰 폐기 | 1년(TTL) · (T116 보정 2026-12-16) 지금 토큰(`joshuatech-tofu-deploy` — 2026-09-03 발급 · bootstrap.md §0 「토큰 ①」 줄)은 TTL 기록이 없다 — 캘린더 기한은 정책 1년으로 잡고, 대시보드의 TTL은 사람이 확인하며, 회전 때 새 토큰부터 TTL을 지정한다 |
| Cloudflare prod 배포 토큰(`CLOUDFLARE_API_TOKEN` · Workers Scripts:Edit · TTL · IP 제한) | — (GitHub Environment `production` secret) | `deploy-web.yml` deploy job | 새 토큰(TTL · IP 제한 유지) → Environment secret 교체 → 다음 main 배포 성공 확인 → 옛 토큰 폐기 | TTL 만료 전 |
| Cloudflare 프리뷰 배포 토큰(계정 단위 `Workers Scripts:Edit` — 프리뷰 Worker에만 한정할 수 없다) | — (GitHub 저장소 secret) | `deploy-web.yml` preview job(운영자 PR만) | 같은 꼴 — IP 제한 · 짧은 TTL · PR 트리거 제한이 실질 통제라 셋 다 유지된 채로 교체 | 짧은 TTL(기본 90일 — 사용자 결정으로 바꿀 수 있다) |
| K3s 토큰(서버 토큰 · agent 조인 토큰) | — (노드 A `/etc/rancher/k3s/token` · 비밀번호 관리자) | 노드 B agent · 데이터스토어 기밀 데이터 암호화 | 정기 회전 없음. 유출 의심 때만: `k3s token rotate`(K3s 문서) → 노드 B `token-file` 갱신 → `systemctl restart k3s-agent` → 곧바로 `platform-backup.sh --components k3s`(번들과 토큰의 짝이 바뀐다 — [rollback.md](rollback.md#k3s-롤백) 「전제(K3s)」 번들 · 토큰 짝). **옛 서버 토큰은 비밀번호 관리자에 7일(K3s 번들 보존과 같다) 남긴다** — 회전 전 번들을 복원할 때 config `token-file`에 둘 값이다(restore-drill §10 VD-15). 7일 뒤 지운다. 라이브 미실측(VD-S1) | 유출 의심 때만 |
| Dragonfly ACL 비밀번호 | `kv/{env}/dragonfly/acl`(파일 전문) + `kv/{env}/dragonfly/<user>` — **함께** | Dragonfly(`--aclfile`) · pod `-env`(`DRAGONFLY_URL`) | 두 경로를 같은 창에서 교체 → ESO → Dragonfly는 admin `ACL LOAD`(재시작 아님 — bootstrap.md §4 T075 선례) · pod는 Reloader. 한쪽만 바꾸면 인증이 끊긴다 | 1년 · 유출 의심 즉시 |
| DB 비밀번호(CNPG managed role — `<pod>` owner · app · 공유 `authentik` · `openfga` owner) | `kv/{env}/db/<role 접두>/{owner,app}` · `kv/platform/db/{authentik,openfga}/owner` | CNPG DatabaseRole(`passwordSecret` — `data` ns) · pod `-env` · `-migrate` · Authentik · OpenFGA | Vault → ESO → CNPG(`cnpg.io/reload` — 위 「ESO → CNPG」) → 소비자 Reloader → 로그인 확인(PostSync 검사 Job · `/ready`) | 1년 |
| Kafka SCRAM(KafkaUser 비밀번호) | `kv/{env}/kafka/<pod>` | Strimzi KafkaUser(`data` ns · `vault-data`) · pod `-env` | Vault → ESO → User Operator가 SCRAM 자격 갱신 → pod Reloader → relay 로그에 인증 오류 0 | 1년 |
| OpenFGA preshared 키 | `kv/platform/openfga/preshared` + `kv/{dev,prod}/openfga/preshared` — **셋 함께**(같은 값) | OpenFGA 서버(`authn.preshared`) · identity-admin `-env` | T082 블록 W′1 · W′2 꼴(CSPRNG 43자 · 세 값 SHA-256 같음 판정) → ESO → Reloader. 지금 꼴은 겹침 없는 교체(서버 · 호출자 같은 창 · 짧은 끊김). 겹침 회전 꼴은 T084가 data-model §8 줄을 먼저 고쳐 정한다 | 1년 · (T116 보정 2026-12-16) 발급 전(T082 L1 · L5 실행 기록 없음 — env 사본 둘은 T044 sentinel · platform 경로는 시드 기록 없음) — 다음 기한 = 발급일 + 1년 · 캘린더 행은 발급할 때 더한다 |
| GitHub App 개인키(`JOSHUATECH_CI_APP_PRIVATE_KEY` — tasks 표기 `JT_CI_APP_PRIVATE_KEY`) | — (GitHub Environment `production` secret) | publish-pod 워크플로 · gitops bump PR | App 설정에서 새 키 생성 → Environment secret 교체(같은 창) → 워크플로 1회 성공 확인 → App에서 옛 키 삭제 | 1년(GitHub App 키는 만료가 없어 캘린더로 강제) |
| `SENTRY_AUTH_TOKEN` | — (GitHub Environment `production` secret) | web 빌드(소스맵 업로드) | Sentry에서 새 토큰 → secret 교체 → 다음 배포 확인 → 옛 토큰 폐기 | 1년 · (T116 보정 2026-12-16) 발급 전 — 다음 기한 = 발급일 + 1년 · 캘린더 행은 발급할 때 더한다 |
| Grafana Viewer 서비스 계정 토큰(`joshuatech-grafana-viewer`) | — (비밀번호 관리자) | tester · `tests/platform/observability.tests.ps1`(T096) | 새 토큰 → 비밀번호 관리자 갱신 → 검사 1회 → 옛 토큰 삭제 | 1년(만료 Never로 발급됐다 — 캘린더로 강제) |
| Sentry 읽기 전용 auth token(`joshuatech-sentry-read` — scope 전부 read)(T116 보정 2026-12-16) | — (비밀번호 관리자) | tester · `tests/platform/observability.tests.ps1`(env `SENTRY_READ_TOKEN` — 단언 sentry-1) | Sentry에서 같은 read scope로 새 토큰 → 비밀번호 관리자 갱신 → 검사 1회(sentry-1이 인증 오류 없이 돈다 — T100 전 `[gate]` · 최근 이벤트 0으로 인한 FAIL은 자격과 무관 · 컨트롤러 보정 2026-12-17) → 옛 토큰 삭제 | 1년(정책 — 캘린더. 발급 2026-09-03 — bootstrap.md §0 「토큰 ⑤」 줄) |
| Cloudflare `Account Analytics:Read` 토큰(`joshuatech-analytics-read` — 쓰기 0)(T116 보정 2026-12-16) | — (비밀번호 관리자) | 운영자 주간 `tests/platform/workers-usage.tests.ps1`(env `CF_ANALYTICS_TOKEN` — T097) | 대시보드에서 같은 스코프로 새 토큰 → 비밀번호 관리자 갱신 → 주간 검사 1회 → 옛 토큰 폐기 | 1년(정책 — 캘린더 · TTL 기록 없음. 발급 2026-09-03 — bootstrap.md §0 「토큰 ②」 줄) |
| Grafana 스택 서비스 계정 토큰(Admin — T099 `infra/grafana` 전용) | `kv/platform/grafana-cloud/iac` 키 `token` — **ESO 밖 · infra/grafana 전용**(`eso-platform` 정책의 `kv/{data,metadata}/platform/grafana-cloud/*` deny — data-model §8) | 운영자 `tofu -chdir=infra/grafana`(ephemeral 읽기 — plan · 상태 파일에 값 0) | 같은 서비스 계정에 새 토큰(만료일 지정) → `vault kv put "-cas=<n>"`(JSON stdin) → `tofu -chdir=infra/grafana plan`이 인증돼 `No changes` → Grafana에서 옛 토큰 삭제 | 1년(만료일 지정 — 캘린더) · 유출 의심 즉시 |
| Grafana 알림 Discord webhook URL | `kv/platform/grafana-cloud/alerting` 키 `discord_webhook_url` — **ESO 밖 · infra/grafana 전용**(같은 deny) | `infra/grafana` contact point `jt-platform`(data 소스로 읽어 상태 파일에 남는다 — `infra/grafana/data.tf`) | Discord에서 새 webhook → Vault `-cas`(JSON stdin) → `tofu plan`(contact point만 바뀐다) → apply(운영자) → 시험 알림 1회 → Discord에서 옛 webhook 삭제(상태 파일 이전 판에 남은 옛 URL을 무력화한다) | 1년 · 유출 의심 즉시 · (T116 보정 2026-12-16) 다음 기한 = 발급일 + 1년 · (T099 보정 2026-12-24) 시드 2026-12-24 — 캘린더 행 더함 |
| Grafana Cloud Alloy 쓰기 토큰(스택 Access Policy — scope `metrics:write` · `logs:write` · `traces:write` · 토큰 하나를 세 신호가 함께 쓴다)(T098 보정 2026-12-14) | `kv/platform/grafana-cloud` 키 `token`(맨 경로 — `eso-platform`이 읽는다 · 하위 `iac` · `alerting` deny와 무관. 같은 경로의 URL · username 6키는 비밀이 아니고 스택을 옮길 때만 바뀐다 — data-model §8) | Alloy(`monitoring` — ExternalSecret `grafana-cloud-credentials` → Secret → Alloy `remote.kubernetes.secret`) | 같은 Access Policy에 새 토큰(만료일 지정) → `vault kv patch "-cas=<n>" kv/platform/grafana-cloud -`(JSON stdin · `token` 키만 — 나머지 6키는 그대로) → ESO `refreshInterval` 5분 안에 Secret 갱신 → Alloy가 다음 폴링(`remote.kubernetes.secret` 기본 1분)에 새 값을 읽는다(재시작 없음 — `monitoring`은 Reloader 감시 ns 밖) → Grafana Cloud에 지표 · 로그 · 트레이스가 계속 들어오고 Alloy 로그에 401 0 → 옛 토큰 삭제 | 1년(만료일 지정 — 캘린더) · 유출 의심 즉시 · (T098 보정 2026-12-16) 첫 토큰은 만료 Never로 발급됐다(2026-09-02 · 포털 확인) — Viewer 토큰(위 행)과 같게 캘린더로 강제하고, 회전 때 새 토큰부터 만료일을 지정한다 |
| Authentik 웹훅 HMAC 비밀 | `kv/{env}/authentik/webhooks/<pod>` | Authentik NotificationTransport(`vault-data`) · pod `-env` | 새 값(CSPRNG 43자 · dev ≠ prod) → ESO → 양쪽 Reloader. 서명이 어긋난 사이의 웹훅은 401 → 일 1회 reconcile이 보정 | 1년 · 유출 의심 즉시 |
| Django `SECRET_KEY` | `kv/{env}/django/<pod>` | pod `-env` | 새 값(50자 이상 · dev ≠ prod) → ESO → Reloader. 회전하면 `sub_hash`가 바뀌고 admin 세션이 무효가 된다 | 유출 의심 때만 |
| cloudflared 터널 토큰 · OCI `svc-s3-backup` Customer Secret Key(T098 보정 2026-12-14 — Grafana Cloud Alloy 토큰은 위 자기 행으로 옮겼다) | `kv/platform/cloudflare/tunnel` · `kv/platform/oci/s3` | cloudflared · CNPG barman-cloud | 새 자격 → Vault → ESO → Reloader(cloudflared) · 다음 Backup 성공(barman) → 옛 자격 폐기. 터널 토큰 회전 중 끊기면 [break-glass.md](break-glass.md) | 1년 |
| OCI `svc-tfstate` Customer Secret Key(OpenTofu 상태 백엔드 — 버킷 `joshuatech-tfstate`)(T116 보정 2026-12-16) | — (운영자 워크스테이션의 S3 호환 자격 프로필 `joshuatech-tfstate` · 비밀번호 관리자) | 운영자 `tofu` — 상태 백엔드가 이 프로필인 스택 넷(`infra/{oci,cloudflare,vault,grafana}/backend.tf`) · 하네스 `tests/infra/tofu.tests.ps1`(읽기 plan — `.claude/rules/infra.md` 결정 C) | OCI 콘솔 → Identity & Security → Domains → (기본 도메인) → Users → `svc-tfstate` → Customer secret keys에서 새 키 → 비밀번호 관리자 → 프로필 교체 → 상태를 읽는 plan 한 번이 인증 오류 없이 상태를 읽는다(`tofu -chdir=infra/oci plan` 또는 하네스 `tests/infra/tofu.tests.ps1` 1회 — 다른 스택은 그 스택의 provider 자격이 따로 필요하고 `infra/grafana`는 첫 apply 전이라 `No changes`가 기준이 아니다 · bootstrap.md §1 T010 임시 키 교체 꼴 · 컨트롤러 보정 2026-12-17) → 옛 키 삭제 | 1년 · 유출 의심 즉시(생성 2026-09-03 — bootstrap.md §0 「OCI 서비스 사용자」 줄 · 캘린더) |
| 운영자 OCI API 서명 키(`infra/oci` provider 기본 인증 — `auth = var.oci_auth` 기본 `APIKey` · 운영자 DEFAULT 프로필)(T116 보정 2026-12-16) | — (운영자 워크스테이션 — 저장소 · 에이전트 밖) | 운영자 `tofu -chdir=infra/oci`(IAM · 네트워크 · KMS · 버킷을 만드는 권한) · 하네스 `tests/infra/tofu.tests.ps1`(읽기 plan — 결정 C) · 월간 점검 M1 · M6(incident-response.md) | 워크스테이션에서 새 키쌍 → OCI 콘솔 → My profile → API keys에 새 공개키 추가 → DEFAULT 프로필의 키 · fingerprint 교체 → `tofu -chdir=infra/oci plan` `No changes` · 하네스 1회 → 옛 API 키 삭제 | 1년 · 유출 의심 즉시(생성일 기록 없음 — bootstrap.md §1 T008 · T010은 인증 방식만 적었다 · 생성일은 사람이 콘솔에서 확인 · 캘린더) |
| OCI `svc-verify` 사용자 로그인 자격(세션 인증용 — 상주 API 키 · Customer Secret Key 없음)(T116 보정 2026-12-16) | — (비밀번호 관리자 — bootstrap.md §0 토큰 표 ③ 「계정 자격은 secret-rotation 대조」) | 운영자의 브라우저 로그인(`oci session authenticate --profile-name svc-verify`) → 1시간 세션 토큰을 에이전트 · tester가 쓴다 | OCI 콘솔에서 비밀번호 변경 → 비밀번호 관리자 갱신 → 세션 인증 1회 + 스모크 `oci iam region list --profile svc-verify --auth security_token`(bootstrap.md §0 ③) — 옛 세션 토큰은 1시간 뒤 저절로 만료된다 | 기록 대기 — 도메인 비밀번호 정책(만료 여부 · 주기)을 사람이 확인한 뒤 정한다(만료가 있으면 캘린더 행을 더한다 — **2027-01-03 M3 전에 확인**: 만료가 있다면 2026-09-03부터 흐르고 있다 · 컨트롤러 보정 2026-12-17) · 유출 의심 즉시(생성 2026-09-03) |
| 관리자 kubeconfig의 K3s 클라이언트 인증서 · 키(운영자 워크스테이션 사본 — T035 반출)(T116 보정 2026-12-16) | — (운영자 워크스테이션 · 비밀번호 관리자) | 운영자 `kubectl`(관리 창 · Vault port-forward · 시드 블록 · break-glass) | 노드 A 쪽 인증서가 새로 발급된 뒤(만료가 가까울 때 K3s가 재시작되면 저절로 갱신된다 — 업그레이드 창 · 재부팅 · 미실측) 노드에서 새 사본을 받는다 — bootstrap.md §3 T035 반출 꼴(노드 사본 → 워크스테이션 소유자 전용 + 비밀번호 관리자 → 노드 임시 사본 `shred -u`) → `kubectl get nodes` 확인 → 옛 사본 · 옛 비밀번호 관리자 항목 삭제. 노드 쪽이 아직 갱신 전이면 새 사본도 만료일이 같다 — 받은 뒤 notAfter를 본다. 노드 쪽 서버 · agent 인증서도 같은 무렵(T035 · T036 — 2026-09-04) 만료하므로, 갱신 창 안에 재시작이 없었으면 운영자가 노드 A에서 K3s 재시작 또는 `k3s certificate rotate`(미실측)로 먼저 갱신한 뒤 사본을 받는다(컨트롤러 보정 2026-12-17 · 리뷰 low) | 인증서 notAfter 전(K3s 기본 365일 — 워크스테이션 사본은 저절로 갱신되지 않는다 · 캘린더) · 유출 의심 즉시 — 클라이언트 인증서는 하나만 폐기할 수 없어(Kubernetes API 서버는 클라이언트 인증서 폐기 목록을 보지 않는다) 클라이언트 CA 회전이 필요하다(미실측 · 사람 결정) |
| Argo CD 로컬 `admin` 비밀번호(SSO 전 운영자 로그인 · break-glass)(T116 보정 2026-12-16) | — (비밀번호 관리자 · 해시는 ns `argocd` Secret `argocd-secret` 키 `admin.password`) | 운영자(Argo UI · CLI — port-forward) | 비밀번호 관리자 생성기로 새 값 → bcrypt 해시를 `argocd-secret`의 `admin.password` · `admin.passwordMtime`에 넣는다(bootstrap.md §3 T040의 2026-09-08 재설정 꼴 · [break-glass.md](break-glass.md) 「Argo CD admin 재활성」) → 로그인 확인 → 비밀번호 관리자의 옛 항목 삭제 | 정기 회전 없음 — 유출 의심 때만. T084가 SSO 확인 뒤 `admin.enabled: "false"`로 끈다. break-glass로 다시 켰다면 닫을 때(admin 키 제거) 쓴 값도 폐기한다 — 다음 재활성은 새 값 |
| Vault recovery key(조각 3 · 임계 2 — `generate-root` · rekey 전용, unseal 수단 아님)(T116 보정 2026-12-16) | — (비밀번호 관리자 항목 셋 — 오프라인 · [vault-unseal.md](vault-unseal.md) §4) | 운영자(`generate-root` · rekey · break-glass — vault-unseal.md §5) | rekey(`vault operator rekey -target=recovery` — 조각은 프롬프트로만 · Vault 2.0은 조각과 함께 유효한 토큰을 요구한다 · 미실측) → 새 조각 셋을 T044 init 안전 블록 꼴(사람 동작마다 정지점 · 되읽기 해시 대조)로 비밀번호 관리자에 → **옛 조각은 Vault 스냅샷 보존 30일 동안 남긴다**(회전 전 스냅샷을 복원하면 그 시점 조각이 필요할 수 있다 — vault-unseal.md §7 VD-24 미검증) → 30일 뒤 삭제 | 정기 회전 없음 — 유출 의심 때만(init 2026-09-17 — vault-unseal.md §4) |
| 운영자 `age` 개인키(백업 암호화 — K3s 번들 · Vault 스냅샷)(T116 보정 2026-12-16) | — (운영자 오프라인 보관 + 비밀번호 관리자 사본 — 노드 · 저장소 · 클라우드 0) | 노드 A `platform-backup.sh`는 recipient 파일의 공개키로 암호화만 한다(bootstrap.md §3 T036) · 복호화 = 운영자(`scripts/backup-verify.ps1` · 복원) | 새 키쌍(`age-keygen`) → 노드 A recipient 파일을 새 공개키로 교체 → 수동 백업 1회 → `scripts/backup-verify.ps1`이 새 키로 `N passed, 0 failed` → **옛 개인키는 그 키로 암호화된 마지막 번들 · 스냅샷이 보존(K3s 7일 · Vault 30일 — [rollback.md](rollback.md) 「보존」)을 넘길 때까지 오프라인 보관** 뒤 폐기 | 정기 회전 없음 — 유출 의심 때만(생성 2026-09-04 — bootstrap.md §0) |
| 운영자 SSH 키 `joshuatech-ops`(설계 표기 `jt-ops` — 노드 접속)(T116 보정 2026-12-16) | — (운영자 워크스테이션 — passphrase 보호 · `ssh-add -c`) | 두 노드 `authorized_keys` · cloudflared `ssh-a` · `ssh-b` 경유 접속 | 새 키(FIDO2 또는 passphrase + `ssh-add -c` — `.claude/rules/infra.md`) → 두 노드 `authorized_keys`에 새 공개키 추가 → 터널 경유 `ssh ssh-a` · `ssh ssh-b` 로그인 확인 → 옛 공개키 제거 → 옛 키 거절 확인 → 워크스테이션의 옛 개인키 삭제 | 정기 회전 없음 — 유출 의심 때만(생성 2026-09-04 — bootstrap.md §0) |
| Authentik `akadmin` 비밀번호 + TOTP(T116 보정 2026-12-16) | — (비밀번호 관리자 — Vault 밖 · bootstrap 비밀번호 키는 T080 정리에서 지운다) | 운영자(Authentik 관리 UI) | 관리 인터페이스 → 디렉터리 → 사용자 → akadmin에서 비밀번호 변경(비밀번호 관리자 생성기 · 저장 먼저 — bootstrap.md §3 T080 LX7 꼴) → 사생활 창 로그인 확인 → 남은 세션 정리(LX8 꼴). TOTP를 바꿀 때는 새 장치 등록 → 로그인 확인 → 옛 장치 삭제 | 정기 회전 없음 — 유출 의심 때만. 발급 전 — T080 정리 LX7이 bootstrap 비밀번호를 바꾼 값이 첫 값이다(data-model §8 `kv/platform/authentik` 행) |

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

만료일은 발급처에서 읽어 「다음 기한」 열을 채운다(값 · 토큰은 적지 않는다). 월간 점검 M3([incident-response.md](incident-response.md#월간-점검))가 다음 60일 안의 행을 고른다. (T116 보정 2026-12-16) 발급처에 만료가 없는 자격(정책 1년)은 기록에 남은 발급 · 시드일 + 1년을 적고 그 기록 위치를 같은 칸에 밝힌다. 아직 발급하지 않은 자격은 캘린더에 새로 넣지 않는다 — 매트릭스 주기 「발급일 + 1년」에 따라 발급할 때 행을 더한다. 이미 있던 발급 전 행(프리뷰 배포 토큰 · prod 배포 토큰 · Authentik 서비스 계정 토큰 · Grafana 스택 서비스 계정 토큰)은 그대로 두고 발급 뒤 채운다(컨트롤러 보정 2026-12-17).

| 항목 | 만료 · 주기 | 다음 기한 | 확인 위치 |
|---|---|---|---|
| Access 서비스 토큰(`web-bff-dev` · `web-bff-prod` · `tester-m2m` · `tester-k8s`) | 1년(발급일 + 1년) | **2027-09-03**(T116 보정 2026-12-16 — 계산값: 네 토큰 모두 T011 apply(2026-09-03)에서 생성(bootstrap.md §1 T011) + 선언 `duration = "8760h"`(`infra/cloudflare/access.tf`). Vault · Workers에 아직 넣지 않은 `web-bff` 둘도 만료는 그날부터 흐른다. 정확한 `expires_at`은 사람이 대시보드에서 확인 — 기록 대기. 이전 문구 「발급일 기준 — 대시보드에서 읽어 채운다(기록 대기)」) | Cloudflare Zero Trust → Access → Service Auth |
| AOP CA(Cloudflare Origin Pull 루트) | 2029-11-01(notAfter) | 2029-11 이전 — Cloudflare 공지에 따라 `infra/bootstrap/cloudflare-origin-pull-ca.yaml` 교체 | `tests/infra/cloudflare-origin-pull-ca.tests.ps1`(잔여일 WARN) |
| GitHub App 개인키 | 1년(정책 — 키 자체는 만료 없음) | **2027-09-02**(T116 보정 2026-12-16 — 지금 키 = 2026-09-02 재발급(build-notes 「T003 완료 2026-09-02」 · bootstrap.md §0 GitHub App 줄 — 옛 키 삭제 확인 2026-09-03) + 1년. 이전 문구 「마지막 생성일 + 1년(기록 대기)」) | GitHub App 설정 → Private keys |
| Cloudflare 프리뷰 배포 토큰 | 토큰 TTL(기본 90일) | 토큰 만료일(기록 대기) | Cloudflare API Tokens |
| Cloudflare prod 배포 토큰 · OpenTofu 배포 토큰 · DNS 토큰 | 토큰 TTL · 1년 | OpenTofu 배포 토큰(`joshuatech-tofu-deploy`) · DNS 토큰(`joshuatech-cert-manager-dns01`): **2027-09-03**(T116 보정 2026-12-16 — 둘 다 2026-09-03 발급(bootstrap.md §0 「토큰 ①」 줄) · TTL 기록 없음 → 정책 1년. 대시보드에 TTL이 있으면 그 만료일로 바꾼다 — 사람 확인 · 기록 대기) · prod 배포 토큰: 발급 전(`deploy-web.yml` — T093/T094 · 기록 대기)(이전 문구 「토큰 만료일(기록 대기)」) | Cloudflare API Tokens |
| Authentik 서비스 계정 토큰(`identity-admin` · `identity-admin-ro`) | 토큰 만료일(발급 때 지정) | T084 뒤 채운다 | Authentik 관리 UI → Tokens |
| Grafana Viewer · Sentry 읽기 · Cloudflare Analytics 읽기 토큰 | 1년(정책) | Sentry 읽기(`joshuatech-sentry-read`) · Cloudflare Analytics 읽기(`joshuatech-analytics-read`): **2027-09-03** · Grafana Viewer(`joshuatech-grafana-viewer`): **2027-09-04**(T116 보정 2026-12-16 — 발급일 + 1년. 발급일은 bootstrap.md §0 체크리스트 「토큰 ⑤」 · 「토큰 ②」 2026-09-03 · 「토큰 ④」 2026-09-04. 이전 문구 「발급일 + 1년(bootstrap.md §0 토큰 표 발급일)」 — 토큰 표에는 날짜 열이 없다). Analytics 읽기 토큰은 TTL 기록이 없다 — 대시보드에 TTL이 있으면 그 만료일로 바꾼다(사람 확인 · 기록 대기 · 컨트롤러 보정 2026-12-17 · 리뷰 low) | 각 서비스 |
| Grafana 스택 서비스 계정 토큰(`kv/platform/grafana-cloud/iac`) | 토큰 만료일(발급 때 지정) | **2027-12-25**(T099 보정 2026-12-24 — 2026-12-24 발급 때 만료일 지정 · 시드 = bootstrap.md §4 T099 기록 칸 · 만료 전에 매트릭스 행의 회전 절차) | Grafana Cloud → Administration → Service accounts |
| Grafana 알림 Discord webhook(`kv/platform/grafana-cloud/alerting`)(T099 보정 2026-12-24) | 1년(정책 — webhook 자체 만료 없음) | **2027-12-24**(시드 2026-12-24 — bootstrap.md §4 T099 기록 칸 · 그날 URL이 작업 대화에 노출됐고 사용자가 회전하지 않기로 했다 — 유출 의심 시 즉시 회전) | Discord 채널 설정 → 연동 → 웹후크 |
| Grafana Cloud Alloy 쓰기 토큰(`kv/platform/grafana-cloud` 키 `token` · scope `metrics:write` · `logs:write` · `traces:write`)(T098 보정 2026-12-14) | 토큰 만료일(발급 때 지정) — (T098 보정 2026-12-16) 첫 토큰은 만료 Never: 1년(정책 · 캘린더로 강제) | **2027-09-02**(포털 생성일 2026-09-02 + 1년 · 2026-12-16 확인 — 정책 realm 스택 하나 · scope 셋 정확 · Last used Never) | Grafana Cloud 포털 → Security → Access Policies(그 정책의 토큰 목록) |
| cloudflared 터널 토큰(`kv/platform/cloudflare/tunnel`)(T116 보정 2026-12-16) | 1년(정책 — 매트릭스) | **2027-09-03**(터널 생성 2026-09-03 — bootstrap.md §1 T011 · kv 시드 2026-09-21 — §4 T045 실값 시드) | Cloudflare Zero Trust → Networks → Tunnels |
| OCI `svc-s3-backup` Customer Secret Key(`kv/platform/oci/s3`)(T116 보정 2026-12-16) | 1년(정책 — 키 자체 만료 기록 없음) | **2027-09-03**(생성 2026-09-03 — bootstrap.md §0 「OCI 서비스 사용자」 줄 · kv 시드 2026-09-21 — §4 T045 실값 시드) | OCI 콘솔 → Identity & Security → Domains → (기본 도메인) → Users → `svc-s3-backup` → Customer secret keys |
| OCI `svc-tfstate` Customer Secret Key(상태 백엔드 프로필 `joshuatech-tfstate`)(T116 보정 2026-12-16) | 1년(정책 — 키 자체 만료 기록 없음) | **2027-09-03**(생성 2026-09-03 — bootstrap.md §0 「OCI 서비스 사용자」 줄 · 프로필 교체 §1 T010) | OCI 콘솔 → Identity & Security → Domains → (기본 도메인) → Users → `svc-tfstate` → Customer secret keys |
| Access GitHub IdP client secret(GitHub App `joshuatech-cf-access`)(T116 보정 2026-12-16) | 1년(정책 — secret 자체 만료 없음) | **2027-09-03**(T011 apply 2026-09-03의 운영자 입력 — bootstrap.md §1 T011 · `infra/cloudflare/access.tf`) | GitHub App 설정(`joshuatech-cf-access`) → Client secrets |
| 관리자 kubeconfig의 K3s 클라이언트 인증서(운영자 워크스테이션 사본)(T116 보정 2026-12-16) | 인증서 notAfter(K3s 기본 365일 — 워크스테이션 사본은 저절로 갱신되지 않는다) | ≈ **2027-09-04**(추정 — T035 반출 2026-09-04(bootstrap.md §3 T035) + 365일. 실제 notAfter는 사람이 확인 — 기록 대기. 노드 쪽 서버 · agent 인증서도 같은 무렵 만료 — 매트릭스 행의 재적재 단계 · 컨트롤러 보정 2026-12-17) | 워크스테이션 kubeconfig의 클라이언트 인증서 notAfter(인증서만 — 키는 읽지 않는다) |
| 운영자 OCI API 서명 키(`infra/oci` provider 기본 인증)(T116 보정 2026-12-16) | 1년(정책 — 키 자체 만료 기록 없음) | 생성일 + 1년 — 생성일 기록 없음(bootstrap.md §1 T008 · T010은 인증 방식만 적었다) · 사람이 OCI 콘솔에서 확인(기록 대기) — **2027-01-03 M3 전에 확인**(v2 이전에 만든 키면 이미 지났을 수 있다 · 컨트롤러 보정 2026-12-17 · 리뷰 low) | OCI 콘솔 → My profile → API keys(지문 · 생성 시각) |
| DB 비밀번호(CNPG managed role 6경로 — 매트릭스 「DB 비밀번호」 행)(T116 보정 2026-12-16) | 1년(정책) | **2027-10-15**(kv 6경로 시드 2026-10-15 — bootstrap.md §4 T054 실행 기록) | `vault kv metadata get <경로>`의 현재 판 `created_time`(값은 읽지 않는다) |
| Kafka SCRAM(`kv/{env}/kafka/<pod>` 2경로)(T116 보정 2026-12-16) | 1년(정책) | **2027-10-19**(시드 2026-10-19 — bootstrap.md §4 T056 실행 기록) | `vault kv metadata get <경로>`의 현재 판 `created_time`(값은 읽지 않는다) |
| Dragonfly ACL 비밀번호(사용자 5경로 + `acl` 2경로 — 함께 회전)(T116 보정 2026-12-16) | 1년(정책) | **2027-10-22**(사용자 비밀번호 시드 2026-10-22 — bootstrap.md §4 T057 실행 기록. 같은 날 「ACL 파일 갱신」은 `acl`만 다시 쓰고 사용자 경로는 건너뛰었다(SKIP live-ok — §4 T057 실행 기록) · T075 W-6 재렌더(2026-11-19)도 사용자 경로 SKIP 5(§4 T075 기록 칸 B) · 출처 표기 컨트롤러 보정 2026-12-17) | `vault kv metadata get <경로>`의 현재 판 `created_time`(사용자 경로 — 값은 읽지 않는다) |
| Authentik 웹훅 HMAC(`kv/{env}/authentik/webhooks/identity-admin`)(T116 보정 2026-12-16) | 1년(정책) | dev **2027-11-19** · prod **2027-11-20**(T075 W-2 — dev 2026-11-19 · prod 2026-11-20 · bootstrap.md §4 T075 기록 칸 A · data-model §8) | `vault kv metadata get <경로>`의 현재 판 `created_time`(값은 읽지 않는다) |
| LE 와일드카드 인증서 | 자동 갱신(cert-manager) | — | `CertExpiringSoon` 알림([incident-response.md](incident-response.md#cert-expiring-soon)) |
| Vault root 토큰 | revoke 예정(T084 OIDC admin 실증 + quorum 드릴 뒤) | T084 | [vault-unseal.md](vault-unseal.md) §4 · §5 |

**기한 몰림 — 사람 결정 대기(T116 보정 2026-12-16)**: 위 기한 가운데 16개가 2027-09-02 ~ 09-04 사흘에 몰린다 — 09-02 둘(Alloy 토큰 · GitHub App 키) · 09-03 열둘(Access 서비스 토큰 4 · OpenTofu 배포 토큰 · DNS 토큰 · Sentry 읽기 · Analytics 읽기 · 터널 토큰 · `svc-s3-backup` 키 · `svc-tfstate` 키 · Access GitHub IdP client secret) · 09-04 둘(Grafana Viewer · 관리자 kubeconfig 인증서 — 추정). DDNS 토큰을 남기면 09-03이 하나 늘어난다. M3는 그달 첫 일요일에 다음 60일을 보므로 2027-07-04 점검의 창은 09-02에서 끝나고, 09-03 · 09-04 항목은 2027-08-01 점검에서야 잡힌다 — 그때 남은 기간은 33–34일로 `infra/cloudflare/access.tf` 주석의 「만료 60일 전 회전」보다 짧다. 결정(사람): ① 캘린더에 「회전 시작일」 열을 더한다 ② 2027-06 · 07 점검에서 일부를 미리 돌려 부담을 나눈다. 결정 전까지 이 표의 구조는 그대로 둔다.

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
