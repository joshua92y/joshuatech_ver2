# Contract: 호스트명 · Cloudflare Access · 오리진 보호

모든 호스트는 Cloudflare proxied(orange), SSL Full(strict), 오리진 인증서 = cert-manager 와일드카드 `*.joshuatech.dev` **1장**(`kube-system` Secret, Traefik `TLSStore default`; 네임스페이스마다 발급하지 않음, 1단계 서브도메인만). 오리진(노드 A Traefik)은 Authenticated Origin Pulls(mTLS)로 Cloudflare 이외 접속을 거부하고, OCI NSG는 443만 Cloudflare **IPv4** 대역에 연다. Cloudflare Zero Trust 팀: `joshua-tech`(팀 도메인 `joshua-tech.cloudflareaccess.com`, Free) — Access JWT의 `iss`·JWKS(`/cdn-cgi/access/certs`)가 이 도메인이다.

## 호스트 규약 (2026-09-01 사용자 결정)

- pod API(M2M, Service Auth 전용): `<alias>-m2m-<env>.joshuatech.dev` — env ∈ `prod`·`dev`. alias는 pod 이름의 짧은 형태로 아래 표에 고정한다. m2m Ingress는 경로 허용 목록 `/api`·`/health`·`/session`·`/sessions`·`/tenants`만 노출한다. **`/webhooks`·`/healthz`·`/ready`·`/admin/`은 공개 호스트에 없다**(웹훅은 svc DNS 전용, 프로브는 kubelet 전용) → 404. (T075 보정 2026-11-20) 이 404는 Access를 지난 요청(유효한 서비스 토큰 헤더)의 응답이다 — 서비스 토큰 헤더가 없는 요청은 경로와 무관하게 Access가 먼저 **401**(`text/html` · redirect 없음)로 끊는다(m2m Access 앱 범위 = 호스트 전체 · `infra/cloudflare/access.tf` `service_auth_401_redirect = true` · T075 실측 2026-11-19 15:44 KST(06:44Z) dev · prod `GET /health` — 아래 호스트 표 m2m 행 · tasks T076 · spec:109 문면 「헤더 없이 403」과 다르다 — report 편차(T075 후보 6 — t075-design.md §1)).
- 관리자 UI: 단일 호스트 `admin.joshuatech.dev` + pod별 경로 접두 `/<pod>/…`(env `FORCE_SCRIPT_NAME=/<pod>` — `ADMIN_HOST` 요청에만 script prefix로 적용하고 Django 전역 설정으로 두지 않는다(contracts/pod-template.md `has_admin` 행 · T066 r1 보정 2026-11-03), `ADMIN_HOST=admin.joshuatech.dev`일 때만 admin urlconf 장착, Traefik Ingress `PathPrefix` + `stripPrefix`). 예: `admin.joshuatech.dev/identity-admin/admin/`.
  - (T075 보정 2026-11-17) admin Ingress = prod overlay의 Ingress `<pod>-admin`이다. host `admin.joshuatech.dev` · 경로는 Prefix `/<pod>/admin` · `/<pod>/static` 둘만이다(`/<pod>` 하나면 admin 호스트로 `/webhooks/authentik` · `/healthz` · `/ready` · `/api`가 열린다). `ingressClassName: traefik` · 어노테이션 `traefik.ingress.kubernetes.io/router.entrypoints: websecure` · `router.tls: "true"` · `router.middlewares: jt-prod-<pod>-strip@kubernetescrd`. `spec.tls` · `router.tls.options` · `router.priority`는 두지 않는다. stripPrefix Middleware = 같은 ns(jt-prod)의 traefik.io/v1alpha1 `<pod>-strip`(`spec.stripPrefix.prefixes: [/<pod>]`) — 다른 ns면 Traefik CRD provider의 `allowCrossNamespace`(기본 false)가 필요하다. forward-auth는 T084가 더한다. validate 14.3이 이 모양을 본다(contracts/gitops-repo.md §validate.yml 3).

| pod | alias | prod 호스트 | dev 호스트 |
|---|---|---|---|
| identity-admin | `identity` | `identity-m2m-prod` | `identity-m2m-dev` |
| portfolio-core | `core` | `core-m2m-prod` | `core-m2m-dev` |
| media | `media` | `media-m2m-prod` | `media-m2m-dev` |
| engagement | `engagement` | `engagement-m2m-prod` | `engagement-m2m-dev` |
| notification · insights · search · assistant | 같은 이름 | `<alias>-m2m-prod` | `<alias>-m2m-dev` |

## 호스트 표

| 호스트 | 대상 | Access 정책 | 비고 |
|---|---|---|---|
| `joshuatech.dev`, `www.` | prod Worker(웹 + BFF) | 없음(공개) | Workers 커스텀 도메인은 **apex만**(`www`는 존 redirect rule **301 → apex** — Workers 도메인 아님). main `deploy`만 배포(GitHub Environment `production`) |
| `preview.joshuatech.dev` | Worker `joshuatech-web-preview`(wrangler env `preview`) | **GitHub IdP**(Access 앱 `preview`) | PR마다 `wrangler deploy --env preview`(같은 repo PR만, fork PR 미생성). dev 시크릿만: Access 서비스 토큰 `web-bff-dev` → `identity-m2m-dev`, 자체 `SESSION_ENCRYPTION_KEY`, Authentik provider `web-bff-dev` |
| `auth.joshuatech.dev` — 공개 경로 `/application/o/*` · `/if/flow/*` · `/if/user/*` · `/.well-known/*` · **`/api/v3/*`** | Authentik(identity ns, Ingress) | 없음(공개 로그인·OIDC issuer/JWKS) | Authentik 자체 보호(Reputation 정책·MFA). FR-046 예외 2(클러스터 안에서 이 공개 호스트 사용)는 **Argo CD·Vault의 OIDC discovery로 한정** — pod의 JWKS는 svc DNS를 쓴다(contracts/network-policy.md). (T080 보정 2026-12-03) 이 행의 공개 경로는 대표 경로다 — Ingress가 `/` 전체(`platform/authentik/ingress.yaml`)라 `/if/admin/*`(Access) 밖의 모든 경로가 공개다: `/source/oauth/callback/*`(소셜 콜백 — T081) · `/static/*` · `/ws/*` · `/-/health/*` · `/setup`(설정이 끝나면 HEAD 503) · 그 밖의 경로(예: `/outpost.goauthentik.io/*` — `/` 전체라서 열려 있다). 대상 = Ingress `authentik` → Service `authentik-server` 9000. 「Authentik 자체 보호(Reputation 정책·MFA)」는 T081 블루프린트 뒤에 선다 — G2부터 T081까지의 보상 통제는 아래 「보상 통제:」 줄의 T080 보정 문장대로다(사용자 결정 2026-12-03(`design/t080-design.md` §0-1 Q7) — 받아들인 위험). |
| `auth.joshuatech.dev/if/admin/*` | Authentik 관리 UI(SPA) | **GitHub IdP**(Access 앱 `auth-admin`, 경로 스코프 `/if/admin/*`만) | 관리자 그룹 `platform-admin`은 WebAuthn 필수. identity-admin의 Authentik API 호출은 svc DNS(`identity` ns 9000)로만 — 이 Access 앱을 지나지 않는다 |
| `identity-m2m-prod.joshuatech.dev` | identity-admin prod | **Service Auth**: BFF 서비스 토큰 `web-bff-prod`만 | 브라우저 직접 접근 불가(Access 401 — T075 보정 2026-11-20 · 이전 문구 「Access 403」: 서비스 토큰 헤더 없는 요청은 Access가 401 · `text/html` · redirect 없음으로 끊는다 — T075 실측 2026-11-19 15:44 KST(06:44Z) dev · prod `GET /health` · `infra/cloudflare/access.tf` `service_auth_401_redirect = true`와 맞다 · tasks T076 · spec:109 문면 「헤더 없이 403」과 다르다 — report 편차(T075 후보 6 — t075-design.md §1)). AUD → pod ConfigMap `ACCESS_AUD_M2M` |
| `identity-m2m-dev.joshuatech.dev` | identity-admin dev | Service Auth(`web-bff-dev`) | preview Worker·로컬 `next dev`의 상류 |
| `<alias>-m2m-prod.` / `<alias>-m2m-dev.` | SP-2+ pod | Service Auth | pod마다 Access 앱 1개(AUD 분리) |
| `admin.joshuatech.dev` | Django admin — 경로별 pod(`/identity-admin/` 등) | **GitHub IdP** 로그인(운영자 이메일 allow) + Authentik forward-auth | 이중. Access 앱 1개(AUD → pod ConfigMap `ACCESS_AUD_ADMIN`), Ingress는 pod마다 PathPrefix. (T075 보정 2026-11-20) 무자격 요청(Access 쿠키 · 헤더 없음)은 403이 아니라 **302** Access 로그인 리다이렉트다(GitHub IdP 앱 · `Location` 호스트 = 팀 도메인 `joshua-tech.cloudflareaccess.com` · 경로 `/cdn-cgi/access/login/…` · T075 실측 L15 2026-11-20 12:42:02 KST(03:42:02Z) — 무자격 `curl -q` `GET …/identity-admin/static/admin/css/base.css` · spec:109 문면 「헤더 없이 403」과 다르다 — report 편차(T075 후보 6 — t075-design.md §1 · admin 몫은 build-notes 「T075 결과」)) |
| `argo.joshuatech.dev` | Argo CD UI | GitHub IdP | 뒤에서 Authentik OIDC SSO |
| `vault.joshuatech.dev` | Vault UI(Ingress는 T044) | GitHub IdP | 뒤에서 Authentik OIDC |
| `traefik.joshuatech.dev` | Traefik 대시보드 | GitHub IdP | api@internal |
| `kibana.joshuatech.dev` | — | — | **이름만 예약. DNS 레코드도 Access 앱도 SP-3에서 만든다**(SP-1은 아무것도 생성하지 않는다) |
| `cdn.joshuatech.dev` | R2 공개 버킷(커스텀 도메인) | 없음 | Image Transformations 원본 존 |
| `ssh-a.joshuatech.dev` | cloudflared 터널 → **노드 A** 22 | GitHub IdP + `cloudflared access tcp`, Access 앱 `ssh`의 `session_duration` 1h | 공개 DNS에는 CNAME만, 포트 개방 없음 |
| `ssh-b.joshuatech.dev` | cloudflared 터널 → **노드 B** 22 | 같은 Access 앱 `ssh`(호스트 2개) | NetworkPolicy에 `cloudflared → 노드 B private IP:22` 행이 있어야 도달한다(contracts/network-policy.md) |
| `k8s.joshuatech.dev` | cloudflared 터널 → K3s 6443 | GitHub IdP + `cloudflared access tcp`, Access 앱 `k8s` | 에이전트·tester·CI는 아래 `agent-view` 자격만 |

## Access 정책 규칙

- 앱마다 별도 Access Application(AUD 태그). pod는 `Cf-Access-Jwt-Assertion`을 두 AUD(`ACCESS_AUD_M2M` = m2m 앱, `ACCESS_AUD_ADMIN` = admin 앱)로 검증한다(팀 도메인 `joshua-tech.cloudflareaccess.com`의 `/cdn-cgi/access/certs`). AUD는 비밀이 아니며 ConfigMap으로 준다.
- Service Auth 앱: 정책 action `Service Auth`, include = 서비스 토큰 `web-bff-<env>`(m2m 앱에는 tester의 `tester-m2m`도 include — §에이전트 자격). 토큰 secret은 Vault `kv/{env}/access/web-bff` → **Workers Secrets에만**(prod Worker = `web-bff-prod`, preview Worker·로컬 = `web-bff-dev`); pod에는 배포하지 않는다. 1년 만료, 만료 60일 전 회전(런북 `secret-rotation.md`). 예외: tester 토큰 `tester-m2m`·`tester-k8s`의 secret은 Workers Secrets가 아니라 **`kv/platform/access/*`** 에 보관한다(§에이전트 자격). `tester-m2m`은 tester가 검토된 O-8 블록(`design/t076-blocks/o8-probe-identity-m2m.ps1`)의 **프로세스 메모리에만** 받는다 — 출력 · 파일 · argv · 보고 0(T076 보정 2026-11-20 · UD-15 · 이전 문구 「tester가 실행 시 env로만 받는다」 — `tester-k8s`는 그 문구 그대로 · T077).
- GitHub IdP 앱(`admin`·`argo`·`vault`·`traefik`·`auth-admin`·`preview`·`ssh`(`ssh-a`·`ssh-b`)·`k8s`): include = 이메일 `egenauto.dev@gmail.com`(운영자), `session_duration` 명시(cloudflare provider 5.24.0에서 필수) — 기본 24h, **`ssh` 앱만 1h**. MFA는 GitHub 측. `kibana` 앱은 SP-3에서 만든다.
- `auth-admin` 앱은 `/if/admin/*`만 감싼다. **`/api/v3`는 공개**로 둔다 — Authentik 로그인 SPA(`/if/flow/*`)와 사용자 UI(`/if/user/*`)가 브라우저에서 `/api/v3/flows/executor/…`·`/api/v3/root/config/`를 직접 호출하므로 Access를 걸면 로그인 자체가 깨진다. 보상 통제: 관리자 그룹 `platform-admin` WebAuthn 필수 · Authentik 서비스 계정 권한을 최소로 한정 · Reputation 정책 · Cloudflare Rate Limiting(`/if/flow/*`). (T080 보정 2026-12-03) 이 Rate Limiting 표현식(`infra/cloudflare/security.tf`)은 경로 `/if/flow/*`(SPA)만 덮고 자격 제출 `POST /api/v3/flows/executor/*`는 덮지 않는다 — 확장 여부는 G2 직후 client IP 측정(T080 VD-T080-ip) 뒤 사용자가 정한다(사용자 결정 2026-12-03(`design/t080-design.md` §0-1 Q6)). 그때까지 자격 POST에 엣지 제한이 없다. 위 보상 통제 넷 가운데 G2부터 T081까지 서 있는 것은 Rate Limiting(`/if/flow/*` — SPA 경로만)뿐이다. `platform-admin` WebAuthn · Reputation 바인딩 · 서비스 계정 권한 한정은 T081 · T083 몫이다. 그 사이 관리 UI는 Access(`/if/admin/*`)에, 로그인은 강한 akadmin 비밀번호에 기댄다(같은 날 §0-1 Q7 — 받아들인 위험). 또 bootstrap API 토큰(만료 없음 · superuser 소유 · `kv/platform/authentik` `bootstrap_token`)과 akadmin 첫 비밀번호는 G1(공개 경로 0)에서만 쓰고 G2 전에 지운다 — 공개 `/api/v3` 앞에 서는 기간은 0이다(T080 보정 2026-12-07 — 사용자 결정 2026-12-07(`design/t080-design.md` §0-1 Q4′) · 이전 문구 「개발 마무리(T116)까지 공개 `/api/v3` 앞에 살아 있다」). 정리 이전 사본은 Vault 판 이력 · K8s Secret(클러스터 전 Secret 권한 컨트롤러와 인터넷에 닿는 argocd-server · Traefik(추론 — T080 VD-T080-rbac)도 읽는다) · worker env · DB `authentik`(토큰 평문 · 비밀번호 해시)과 그 CNPG 백업 · WAL(≈ 90일) · 플랫폼 백업(K3s 번들 ≈ 67일 · Vault 스냅샷 ≈ 90일)이고, 정리 이전 시점으로 복원하면 되살아난다(2026-12-03 §0-1 Q4 · 설계 §5-2). 셋 다 받아들인 위험이다(report). 관리 API 접두(`/api/v3/core/*` 등)만 골라 보호하는 방안은 **SP-2에서 검토**한다.
- Zero Trust Free: 50석. 서비스 토큰은 석을 소비하지 않는다.

## 에이전트 · tester · CI 자격

### 클러스터(K8s)

- ServiceAccount **`agent-view`**(ns `kube-system`) = ClusterRole `view` 집계 + ClusterRole **`agent-view-extra`** + Role `pods/portforward`(ns **`vault`·`data`·`identity`**). **Secret get·exec은 없다.**
- ClusterRole `agent-view-extra`(전부 `get`·`list`·`watch`, Secret 제외):
  - core `nodes` (`kubectl top nodes`가 실패하던 원인 — `nodes.metrics.k8s.io`는 이미 `view`에 집계되지만 core `nodes`는 아니다)
  - `apiextensions.k8s.io` `customresourcedefinitions`
  - `argoproj.io` `appprojects` (기존 `applications`에 더해)
  - `postgresql.cnpg.io` `clusters`·`backups`·`scheduledbackups`·`databases`·`databaseroles`
  - `kafka.strimzi.io` 전체 · `external-secrets.io` 전체
- 배포하는 kubeconfig는 `kubectl create token agent-view -n kube-system --duration=8h`로 만든 것만(T004: 컨텍스트 사용자 = `agent-view` 단언). admin kubeconfig(`k3s.yaml`)는 운영자 비밀번호 관리자에만.
- Vault seal 상태 확인: `kubectl port-forward svc/vault 8200` + `GET /v1/sys/seal-status`(exec 불필요).

### 자격이 필요한 검사는 Job으로 옮긴다

`psql`·`kcat`·`redis-cli`·`fga` 같은 **자격증명이 필요한 검사는 tester가 직접 실행하지 않는다**. gitops `platform/policies/tests/`의 Job이 실행하고 tester는 `kubectl logs job/…`만 읽는다.

| Job | ns | 검사 | 자격 |
|---|---|---|---|
| `data-assert` | `jt-dev` | pg-main role·권한·`pg_stat_ssl`·교차 DB 거부, Dragonfly ACL | **dev scope ExternalSecret만** `envFrom` |
| `kafka-assert` | `jt-dev` | 토픽·KafkaUser·produce/consume 왕복·교차 env 거부 | 같음 |
| `authz-assert` | `jt-dev` | OpenFGA `check` 결과(다른 테넌트 false) | 같음 |

세 Job 모두 ns는 **`jt-dev`**다 — dev scope 자격은 `ClusterSecretStore vault-dev`에서만 나오고 그 store의 `conditions.namespaces`가 `jt-dev` 하나이므로, `data`·`identity`에 두면 dev 전용 자격을 받을 수 없다(그 ns의 `vault-data`는 prod 경로까지 읽을 수 있어 최소 권한에 어긋난다). 도달 경로는 매트릭스의 `jt-dev → data(5432·9093·6379)`·`jt-dev → identity(9000·8080)` 행으로 이미 열려 있다. 매니페스트는 `platform/policies/tests/`가 소유하며 **전용 AppProject `tests`**(source = gitops 저장소만, destination = `jt-dev`만, cluster 리소스 금지)로 배포한다(T041) — Argo CD의 AppProject destination은 Application 한정으로 좁힐 수 없으므로 `platform` 프로젝트에 `jt-dev`를 추가하면 프로젝트 전체가 그 권한을 얻는다(contracts/gitops-repo.md §Application 규약).

Job은 prod 자격을 절대 받지 않는다. tester가 얻는 것은 로그 텍스트뿐이다.

### 클라우드·SaaS 읽기 자격

- **OCI**: 사용자 `svc-verify`(그룹 `jt-verify`) — `inspect`/`read objects` on `jt-backup`·`jt-backup-platform`, `read usage-reports`·`budgets`·`instance-family`. **`manage` 권한 0.** 접속은 `oci session authenticate`(세션 토큰 1 h).
- **Grafana Cloud**: Viewer 서비스 계정 토큰. **Sentry**: 읽기 전용 토큰. **Cloudflare**: `Analytics:Read` 토큰. 셋 다 quickstart 사전 조건으로 운영자가 준비한다.
- **Vault**: role `e2e-reader`(bound `kube-system/agent-view`, audience `vault`, 정책 = `kv/data/platform/authentik/e2e` · `kv/data/platform/access/tester-m2m` 두 경로 read — 정확한 경로 · 와일드카드 0 · metadata 경로 0, `token_ttl` 1h) — Playwright가 E2E 사용자 비밀번호·TOTP 시드를, tester가 O-8 블록 안에서 `tester-m2m`을 읽는 유일한 경로(T076 보정 2026-11-20 · UD-15 · 이전 문구 「정책 = `kv/data/platform/authentik/e2e` read」 · 「Playwright가 E2E 사용자 비밀번호·TOTP 시드를 읽는 유일한 경로」 — 두 경로는 T076 설계 §1 report 편차 후보 11). 로그인용 토큰 = 운영자가 라이브 창마다 1번 O-9 블록(`design/t076-blocks/o9-issue-vault-jwt.ps1` — 관리자 kubeconfig로 `kubectl create token agent-view -n kube-system --audience vault --duration=1h`)으로 발급하는 **vault 전용 1시간 JWT**다. 저장소 밖 DPAPI 파일(CurrentUser — 경로는 블록 리터럴)에 두고 그 1시간 안에서 O-8이 다시 쓰며, 세션 끝에 운영자가 O-9를 다시 돌려 정지점에 `clear`를 입력해 지운다(끝 줄 `o9 cleared` · 파일이 이미 없으면 `o9 nothing-to-clear` — O-9는 인자를 받지 않고 모드를 가려진 정지점 단어 `issue` · `clear`로 고른다)(T076 보정 2026-11-20 · UD-16 · 이전 문구 「운영자가 E2E 세션 직전 … 발급해 tester에 env로만 전달한다」). 1회용으로 조일지는 `/finish` 전에 사용자가 정한다(UD-16). 여기서 「1회용」은 짧은 `--duration`(예: 10–15분 · tester 2차 직전 발급) + 사용 뒤 운영자 clear다 — JWT 사본은 exp까지 유효하므로 파일 삭제만으로는 1회용이 아니다(T076 보정 2026-11-20 · 리뷰 S-03). 8h kubeconfig 토큰(§클러스터 — audience 없음)으로는 e2e-reader에 로그인할 수 없어야 한다(음성 대조 = T076 O-10 · VD-T076-1). tester는 토큰을 자급할 수 없다(`agent-view` ClusterRole에는 `serviceaccounts/token` create가 없다 — 쓰기 동사는 `pods/portforward` create뿐, T044). 읽기: `authentik/e2e`는 `vault read kv/data/platform/authentik/e2e`다(T044 실측 2026-09-17: `vault kv get kv/platform/authentik/e2e`도 통과 — preflight는 마운트 하위 접근 유무만 본다; 문서화된 읽기 명령은 `vault read`로 고정) · `tester-m2m`은 O-8이 HTTP API(`GET /v1/kv/data/platform/access/tester-m2m` — vault CLI 0)로만 읽고, 읽기 전에 `sys/capabilities-self`로 정책이 설계대로인지 판정한다(T076 설계 D4). `kv/platform/access/*`는 ESO 밖이다 — `eso-platform` 정책의 deny 두 줄이 강제한다(T076 · contracts/gitops-repo.md 정책 규약).
- `argocd --sso` 로그인 확인과 Authentik 관리 API 확인은 **운영자 수동 + 스크린샷**이다(비대화형 자동화 없음).
- **tester Access 서비스 토큰 2개**(둘 다 T011 `access.tf`가 생성, 회전 매트릭스 T084 등재; secret은 `kv/platform/access/*` 보관 — 받는 꼴은 토큰마다 아래 · T076 보정 2026-11-20 · 이전 문구 「tester는 실행 시 env로만 받고 파일에 저장하지 않는다」):
  - `tester-m2m` — **dev·prod m2m 앱** include(Service Auth): tester의 m2m E2E 호출이 Service Auth를 지나는 경로. 보관 `kv/platform/access/tester-m2m` — 시드 = **T076 W-7**(운영자 1회 · tofu `infra/cloudflare` 출력 `service_tokens`의 `client_id` · `client_secret` 둘 → `-cas=0` · 되읽기 해시 대조 · UD-15로 T077에서 앞당김). tester는 검토된 O-8 블록 안에서만 role `e2e-reader`로 읽고, 값은 그 블록 프로세스의 메모리에만 둔다 — 손 `vault` · 자격 헤더를 든 손 `curl` 0(T076 설계 D2).
  - `tester-k8s` — **`k8s` 앱** include: `cloudflared access tcp`로 6443 접속. 보관 `kv/platform/access/tester-k8s`(시드 T077 — tester는 실행 시 env로만 받고 파일에 저장하지 않는다). cloudflared 클라이언트는 **2026.5.1로 핀**한다(plan A12: 이후 버전에서 서비스 토큰 회귀).
- **SP-1의 CI(GitHub Actions)에는 클러스터·OCI 자격이 없다.** 클러스터 검사는 운영자·tester 세션에서만 돈다.

### 운영자 자격 취급

- 운영자 개인 계정(GitHub·Google) 자격은 어떤 환경변수·파일에도 넣지 않는다. E2E 신원은 Authentik 로컬 사용자 `e2e@joshuatech.dev`(Vault `kv/platform/authentik/e2e`); 소셜 로그인은 운영자가 브라우저로 1회 수동 검증.
- SSH 키 `jt-ops`는 **FIDO2(`ed25519-sk`) 또는 passphrase + `ssh-add -c`**(사용마다 확인)로만 쓴다. 세션이 끝나면 `cloudflared access logout`을 실행한다.

## 오리진 보호 3중

1. OCI NSG: 노드 A ingress **443만** ← Cloudflare IPv4 대역(`data.cloudflare_ip_ranges`, OpenTofu 주기 실행으로 갱신). 80은 열지 않는다(Always Use HTTPS는 edge, LE는 DNS-01). 노드 B ingress 없음. 클러스터 내부는 NSG 자기참조. 22는 평시 닫힘 — break-glass는 **OpenTofu 변수 `break_glass_ssh_cidr`**(기본 `null` = 규칙 0 · IPv4 `/32` 하나만 받는 validation — `0.0.0.0/0` · 대역 · IPv6 거부)로 `nsg-cluster`에 운영자 `<ip>/32` 22/tcp 규칙 **하나**(`oci_core_network_security_group_security_rule.break_glass_ssh` · `count` = 변수가 null이면 0, 아니면 1 · TCP · 목적지 포트 22만 · description `break-glass temp ssh (remove me)`)를 열고 닫는 절차다: 열기 = `tofu -chdir=infra/oci plan -var break_glass_ssh_cidr=<ip>/32 -out=<파일>`(기대 = 그 규칙 create 1 · 그 밖 변경 0) → apply, 닫기 = 변수 없이 plan(기대 = 그 규칙 delete 1 · 그 밖 변경 0) → apply — 무관한 drift로 판정이 막히면 그 주소 하나만 `-target`한 닫기 plan으로 같은 판정(열기에는 `-target` 금지 · 남은 drift는 다음 정기 plan에 그대로 보인다). apply 중 상태 업로드가 실패해 `infra/oci/errored.tfstate`가 남으면 먼저 `tofu state push`(`-force` 없음)로 올리고, 그 파일이 없거나 push가 거부된 채 plan은 깨끗한데 description 규칙이 있으면(상태 밖 규칙) `tofu import`로 상태에 넣은 뒤 닫는다(break-glass.md 「실패 시」). 닫힌 증거 = 변수 없는 plan 변경 0 + `oci network nsg rules list` 규칙 수 1(선언 규칙 `cluster_self_all`만). 잊고 닫지 않으면 다음 정기 `tofu plan`이 그 규칙의 delete 1로 드러낸다 — 이것이 **유일하게 예상된 destroy**다(.claude/rules/infra.md). 하네스: 기본값(변수 없음) plan에서 이 주소 하나만 계획 인스턴스 0을 허용하고(nsg-3 · nsg-4의 「no planned instance」 fail-closed 예외), 인스턴스가 있으면 22 규칙이라 미분류로 FAIL한다; 정적 검사가 변수(기본 null · validation) · `count` 식 · NSG = `cluster` · 포트 22 · TCP · description을 고정한다. 읽기 전용 `svc-verify` 프로파일로는 할 수 없다(운영자 프로파일 · 상태 쓰기). (T114 보정 2026-12-14 — 사용자 결정: OCI CLI 임시 규칙에서 OpenTofu 변수 방식으로 · plan.md · tasks.md T114 문면과 맞춘다)
2. Authenticated Origin Pulls(global, zone setting `tls_client_auth=on`) + Traefik `TLSOption default`(`clientAuthType: RequireAndVerifyClientCert`, CA = `authenticated_origin_pull_ca.pem`, 만료 2029-11-01 → 운영 캘린더). default 옵션이므로 모든 websecure 호스트에 적용. 전환 순서: AOP on → `VerifyClientCertIfGiven` 관찰 → `RequireAndVerifyClientCert`. Traefik `forwardedHeaders.trustedIPs` = Cloudflare CIDR(클라이언트 IP 복원). **클러스터 내부에서 공개 호스트명으로 자기 호출 금지**(Service DNS 사용) — 예외 1: BFF → pod(Cloudflare 경유), 예외 2: OIDC issuer/JWKS(`auth.joshuatech.dev`).
   - **CA Secret**: `kube-system/cloudflare-origin-pull-ca`, 키 `ca.crt`(Traefik `clientAuth.secretNames`는 Secret만 읽는다 — ConfigMap 불가). 정본은 모노레포 `infra/bootstrap/cloudflare-origin-pull-ca.yaml`이며 노드 A `server/manifests/`에 `traefik-config.yaml`과 같은 절차로 설치한다(K3s AddOn) — gitops `platform/traefik/`에 두지 않고, 운영자가 kubectl로 먼저 만들지도 않는다. 값은 Cloudflare가 공개 배포하는 **루트 CA 인증서**(개인키 없음)이므로 "시크릿은 저장소에 넣지 않는다" 규칙의 예외가 아니라 대상이 아니다.
   - **CA 식별값**(정적 테스트와 설치 게이트가 같은 리터럴을 고정한다): subject = issuer `C=US, O=CloudFlare, Inc., OU=Origin Pull, L=San Francisco, ST=California, CN=origin-pull.cloudflare.net` · sha256 지문 `9A:1A:C2:B4:BE:15:F9:F2:7E:EE:20:A7:34:CB:A4:E9:89:8F:61:00:1B:3B:D7:C8:4B:69:B5:6A:3E:25:A2:B9` · notAfter **2029-11-01 17:00 GMT**. 원본 `https://developers.cloudflare.com/ssl/static/authenticated_origin_pull_ca.pem`에는 교체 공지 채널이 없으므로 **분기 1회 원본 지문 대조**를 운영 캘린더에 둔다(`docs/runbooks/secret-rotation.md`, T084 작성). 지문이 달라지면 정본 파일의 `ca.crt`에 옛+새 PEM을 병기해 교체한다 — Traefik은 Secret 변경을 informer로 반영하므로 롤아웃·TLSOption 변경이 없다.
   - **투입·되돌리기 순서**(둘 다 어기면 websecure 443 전면 중단): 투입 = Secret 설치 → 지문·notAfter 대조 → `clientAuth` 투입. 되돌리기 = `clientAuth` 제거·재설치 → `tlsoption default` spec의 `clientAuth`가 빈 값임을 확인 → 그다음에야 Secret 삭제. `clientAuth`가 실린 채 Secret이 없거나 키가 `ca.crt`/`tls.ca`가 아니면 TLSOption 등록이 실패해 websecure 전 호스트가 죽는다(파드는 Ready 유지 — 능동 확인 필수). `VerifyClientCertIfGiven`도 **제시된 인증서는 검증**하므로 CA 불일치에는 Require와 똑같이 실패한다 — 관찰 단계가 관대한 것은 "인증서 부재"뿐이다.
   - **판정**: 관찰(Verify) 단계의 강제 실효 판정은 Traefik 액세스 로그의 `TLSClientSubject` 필드로만 한다(TLSOption 반영 시각 + Traefik idleTimeout(기본 180초) **이후**의 프로브만 유효 — 옛 keep-alive 연결은 옛 TLS 설정으로 산다; edge 경유 `auth` 404는 "장애 없음" 판정에만 쓴다). 승격(Require) 뒤 직접 접속 판정 = 클라이언트 인증서 없는 오리진 직접 TLS가 **거절**되는 것 — TLS 1.2는 핸드셰이크 중 `handshake failure`, TLS 1.3은 post-handshake `certificate required` alert(TLS 1.3에서는 `openssl s_client`가 핸드셰이크 성공처럼 보이므로 alert·전송 실패까지 확인한다; curl exit 56/35는 참고값) · edge 경유는 `auth` 404 유지(526은 오리진 **서버** 인증서 별건; AOP 불일치는 525 또는 520으로 나타난다고 보되 어느 쪽인지는 미실측 — 런북 VD-7에서 확정). 서버 인증서 확인은 `openssl s_client -servername`으로 한다(서버 인증서는 클라이언트 인증서 제시 여부와 무관하게 서버 플라이트에서 전송되므로 승격 뒤에도 읽힌다). Secret 값 대조는 운영자 admin kubectl 전용이다(agent-view는 Secret get이 없다 — §에이전트 자격).
   - **보증 범위**: 이 CA는 모든 Cloudflare 계정이 공유한다 — "Cloudflare 망에서 왔다"만 보증하고 "우리 존에서 왔다"는 보증하지 않는다. 계정 교차 우회의 오리진 측 통제는 Access 앱 + 대시보드 forward-auth(T084) + 3.의 앱 계층 JWT 검증이다.
3. 앱 계층: pod가 Access JWT를 검증(Cloudflare를 통과했어도 Access 정책을 지난 요청만) + Access 서비스 토큰의 `common_name`으로 호출자 식별(기본 impersonation 모드; `AUTH_ACTOR_SUB`가 설정된 경우에만 Bearer `act.sub` 추가 검증 — contracts/identity-admin-api.md §호출자 식별·VD-1).

## BFF → pod 헤더

```
Authorization: Bearer <exchanged access token, aud=<pod>>   # 기본 impersonation — act 클레임 없음
CF-Access-Client-Id: <service token id>                     # Access JWT common_name = 서비스 토큰 web-bff-<env>의 Client ID(<32 hex>.access — 토큰 이름이 아니다 · 호출자 식별 · T070 정정)
CF-Access-Client-Secret: <service token secret>
x-request-id: <uuid>                                        # BFF가 만든 값 — `crypto.randomUUID()` · contracts/bff-api.md · T092 보정 2026-12-03
traceparent: 00-<trace>-<span>-01
```

## DNS 레코드(OpenTofu `infra/cloudflare`)

| 이름 | 타입 | 값 | proxied |
|---|---|---|---|
| `@` | Workers 커스텀 도메인(리소스가 레코드 생성) | prod Worker | ✓ |
| `www` | A(더미) + 존 redirect rule — **Workers 커스텀 도메인 아님** | **301 → apex**(`https://joshuatech.dev`) | ✓ |
| `preview` | Workers 커스텀 도메인 | Worker `joshuatech-web-preview` | ✓ |
| `auth`, `*-m2m-prod`, `*-m2m-dev`, `admin`, `argo`, `vault`, `traefik` | A (IPv6 미사용) | 노드 A reserved 공인 IP | ✓ |
| `cdn` | R2 커스텀 도메인 | — | ✓ |
| `ssh-a`, `ssh-b`, `k8s` | CNAME | `<tunnel-id>.cfargotunnel.com` | ✓ |

`kibana`는 SP-3에서 만든다(SP-1 레코드 없음). v1 전용 레코드 `api`·`mainapi`는 US8에서 제거. `admin`·`traefik`은 v2가 재사용하므로 OpenTofu `import` 블록으로 가져온 뒤 값을 노드 A reserved IP로 교체한다(T011) — Cloudflare에 같은 이름을 새로 만들면 충돌. `preview` 커스텀 도메인은 Worker가 존재한 뒤에만 만들 수 있으므로 T093/T094에서 apply한다. provider 핀 `cloudflare ~> 5.24.0` + `.terraform.lock.hcl` 커밋.
