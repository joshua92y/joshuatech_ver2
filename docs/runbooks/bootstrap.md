# Runbook: bootstrap

**다섯 절 색인**(T114 — §번호는 다른 문서가 참조하므로 재정렬하지 않고, 다섯 절을 지금 위치로 잇는다):

| 절 | 이 문서의 위치 |
|---|---|
| 목적 | [문서 목적·전제](#문서-목적전제) · [§0](#0-사용자-수동-준비-t005) · [§4](#4-vault-init시크릿-시드) 시드 절의 `**목적**:` 줄 |
| 전제 | [문서 목적·전제](#문서-목적전제) · [§0 사용자 수동 준비](#0-사용자-수동-준비-t005)(계정 · 키 · 토큰 — [토큰 표](#토큰-표)) |
| 절차 | [§1 OpenTofu](#1-opentofu-부트스트랩) → [§2 재이미지·host-prep](#2-재이미지host-prep) → [§3 K3s·Argo](#3-k3sargo) → [§4 Vault init·시크릿 시드](#4-vault-init시크릿-시드) · 운영 = [§6 업그레이드 창](#6-업그레이드-창) — 과제 절마다 순서 · 명령 · 실행 기록 |
| 검증 | [§0 완료 확인 체크리스트](#완료-확인-체크리스트) · [§3 요약](#3-k3sargo)과 과제 절마다의 확인 기록 · [§6](#6-업그레이드-창) 「사후 확인」 |
| 되돌리기 | [rollback.md](rollback.md)(롤백 경로 표 · [K3s 롤백](rollback.md#k3s-롤백)) · [§6](#6-업그레이드-창) 「롤백 불가」 · 「실패 시」 · [§7 K3s 번들 복원](#7-k3s-번들-복원)(포인터) |

## 문서 목적·전제

이 문서는 003-platform-foundation의 플랫폼 부트스트랩 전 과정을 기록하는 **살아 있는 런북**이다. §0(사용자 수동 준비)만 T005에서 완성되고, §1–§7은 각 절에 표기된 후속 task가 실제 실행 결과(순서·시각·기록값)를 채운다. §번호는 다른 task들이 참조하므로 바꾸지 않는다.

- 전제: OCI 인스턴스 2대(노드 A `joshtech_api_1st`, 노드 B `joshtech_cache`)가 존재하고, 도메인 `joshuatech.dev`가 Cloudflare 존으로 관리된다.
- 런북 규약: 런북 8종의 목록은 FR-041이 정하고, 각 절의 구성(목적·전제·절차·검증·되돌리기)은 T114가 정했다 — 이 문서는 §번호를 보존하므로 재정렬하지 않고 절 안 표지 줄과 맨 위 「다섯 절 색인」으로 잇는다(새 런북 5종은 `## 목적` … `## 되돌리기` H2).

## §0 사용자 수동 준비 (T005)

**목적**: 에이전트가 대신할 수 없는 계정 온보딩·키 생성·토큰 발급을 부트스트랩 시작 전에 운영자가 마치고, 완료를 체크리스트로 확인한다.

- 전제: 운영자 본인의 브라우저·CLI 세션에서 수행한다(에이전트·CI에 위임 금지).
- 절차: 아래 체크리스트 각 항목의 콘솔 경로/명령.
- 검증: 이 체크리스트 자체가 검증이다(전 항목 체크 = §0 완료).
- 되돌리기: N/A — 계정·키 생성은 되돌릴 대상이 없고, 폐기·회전은 토큰 표 ⑥·⑦과 `docs/runbooks/secret-rotation.md`의 절차를 따른다.

### 완료 확인 체크리스트

> **이름 예외 — OCI(사용자 결정 2026-09-03)**: 그룹 `jt-verify` → 실명 **`joshuatech-verify`**, 버킷 `jt-tfstate`·`jt-backup`·`jt-backup-platform` → 실명 **`joshuatech-tfstate`**(콘솔 생성 2026-09-03, versioning·NoPublicAccess·루트 컴파트먼트)·**`joshuatech-backup`**·**`joshuatech-backup-platform`**(뒤 2개는 T010 OpenTofu가 이 실명으로 생성). tasks·contracts·연구 문서의 `jt-*` 표기는 전부 이 실명으로 읽는다 — backend.tf·T010 IAM 정책·svc 사용자 스코프·백업 스크립트 포함.

> **이름 예외(사용자 결정 2026-09-02)**: GitHub App은 `jt-ci`가 아니라 **`joshuatech-gitapp-1`**(App ID 4800793)이고, 변수·시크릿 이름은 **`JOSHUATECH_CI_APP_CLIENT_ID`**(repo 변수)·**`JOSHUATECH_CI_APP_PRIVATE_KEY`**(Environment `production` 시크릿)다. tasks.md·contracts의 `jt-ci`·`jt-ci[bot]`·`JT_CI_APP_*` 표기는 전부 이 실제 이름으로 읽는다 — 봇 로그인은 `joshuatech-gitapp-1[bot]`(T033 validate lint·T074 워크플로·T115 증거가 이 로그인을 사용). App 권한: Contents RW · Pull requests RW · Metadata R(확인 2026-09-02). Environment `production` 배포 브랜치 = `main`(확인).

- [x] **GitHub App `joshuatech-gitapp-1`** — 생성·권한 3종·`JOSHUATECH_CI_APP_CLIENT_ID` repo 변수·`JOSHUATECH_CI_APP_PRIVATE_KEY` production 환경 시크릿 등록(2026-09-02). 모노레포·platform-gitops **두 저장소 설치 완료**(사용자 확인 2026-09-02). **T074 보정 2026-11-16**: 설치 범위는 T074 통합 전 운영자 단계 U0에서 `platform-gitops` 하나로 줄인다 — 모노레포에는 App을 쓰는 곳이 없다(`publish-pod.yml`은 gitops 설치에서 토큰을 받는다 · 설계 `specs/003-platform-foundation/design/t074-design.md` D19). 이 문장은 완료 기록이 아니다(줄인 결과는 §3 T074에 적는다). 모노레포 설치가 필요해지면 계약(`contracts/gitops-repo.md` §변경 권한) 변경으로 시작한다. 2026-09-01 노출 키는 **재발급·재등록 완료**, App의 구 키 삭제·바탕화면 구 `.pem` 삭제까지 **운영자 확인 완료**(2026-09-03) — 항목 마감.
- [x] **Cloudflare Zero Trust 온보딩** — 팀 이름 `joshua-tech`, 팀 도메인 `joshua-tech.cloudflareaccess.com`(이 도메인이 Access JWT의 `iss`이자 JWKS 원천이다), Free 플랜 — 결제수단 등록·청구 없음.
- [x] **Grafana Cloud Free 스택(ap 리전)** — org `joshuatech`, 스택 `https://joshuatech.grafana.net/`.
- [x] **Grafana Cloud Alloy 전송용 Access policy 토큰** — Grafana Cloud 포털(grafana.com) → Security → Access Policies → Create access policy(realm: 스택 `joshuatech`, scopes: `metrics:write`·`logs:write`·`traces:write`) → Add token. 값은 비밀번호 관리자에만 기록(토큰 표 참고). 완료(2026-09-03): 정책 `joshuatech-grafana-alloy`(scopes 3종 write) + 동명 토큰 발급·비밀번호 관리자 보관 확인.
- [x] **Sentry Developer org** — org `joshtech`, 팀 `joshtech`.
- [x] **Sentry 프로젝트 2** — sentry.io org `joshtech` → Projects → Create Project로 생성: `identity-admin`(플랫폼 django) · `web`(플랫폼 javascript-nextjs). **이름 예외(사용자 결정 2026-09-02)**: 실제 프로젝트명은 **`joshtech-admin`**(django) · **`joshuatech-web`**(javascript-nextjs) — 이후 task의 `identity-admin`·`web` Sentry 프로젝트 표기는 이 실제 이름으로 읽는다(DSN 등록·알림 설정 포함). 생성 확인 2026-09-02.
- [x] **OCI 서비스 사용자 `svc-tfstate`·`svc-s3-backup` + Customer Secret Key 각 1** — OCI 콘솔 → Identity & Security → Domains → (기본 도메인) → Users에서 두 사용자 생성 → 각 사용자 상세 → Customer secret keys → Generate secret key 1개(Secret은 생성 시 1회만 표시 — 즉시 비밀번호 관리자에 기록). 접근은 버킷 1개씩만: `svc-tfstate` → `jt-tfstate`, `svc-s3-backup` → `jt-backup`(IAM 정책 선언·적용은 T010, 교차 버킷 정책 0). 완료(2026-09-03): 두 사용자 + Secret Key 각 1(`svc-tfstate-screat-key`·`svc-s3-backup-screat-key`) 생성·보관 확인.
- [x] **OCI 읽기 사용자 `svc-verify` 생성 + 그룹 `jt-verify` 가입** — 위 서비스 사용자 항목과 같은 콘솔(Identity & Security → Domains → (기본 도메인) → Users)에서 사용자 생성, Groups에서 `jt-verify` 생성 후 가입. 그룹에 붙는 정책 선언은 T010 OpenTofu 몫(스코프는 표 ③). 완료(2026-09-03): 사용자 생성·그룹 가입 — **이름 예외(사용자 결정 2026-09-03): 그룹 실명은 `joshuatech-verify`**(T010 정책·문서의 `jt-verify` 표기는 이 이름으로 읽는다). 실수로 생성됐던 Customer Secret Key `svc-verify-screat-key`는 표 ③ "상주 자격 없음" 원칙에 따라 **삭제 확인**(2026-09-03) — svc-verify는 세션 인증 전용.
- [x] **운영자 `age` 키쌍** — §0에서는 키쌍 생성만: `age-keygen -o <오프라인 보관 파일>`. 공개키의 노드 배치는 T036 시점에 한다(노드 A는 T014 재이미지로 초기화되므로 §0에서 미리 두지 않는다). 개인키는 Vault recovery key와 같은 오프라인 보관 — 노드·저장소·클라우드에 두지 않는다. 완료(2026-09-04): 파일 `joshuatech-age.key`(운영자 워크스테이션 `.vault` 디렉터리 + 비밀번호 관리자 사본), 공개키 `age1…`는 T036에서 노드 배치.
- [x] **SSH 키 `jt-ops`** — FIDO2 `ssh-keygen -t ed25519-sk -f ~/.ssh/jt-ops` 또는 passphrase 키 + `ssh-add -c`(사용마다 확인). T014에서 두 노드 `~ubuntu/.ssh/authorized_keys`를 이 키로 교체한다(구 v1 키 제거 — 개인키 파기 순서는 토큰 표 ⑦). 완료(2026-09-04): **이름 예외 — 실명 `joshuatech-ops`**(`~/.ssh/joshuatech-ops`, ed25519, passphrase 방식 — 사용 시 `ssh-add -c`), 지문 `SHA256:v/7xRAduTWKs1v+v08YIM0n1UncIVeuL5ypdEzl6Tkw`. tasks·contracts의 `jt-ops` 표기는 이 실명으로 읽는다.
- [x] **GitHub secret scanning + push protection 활성** — `joshua92y/joshuatech_ver2`(모노레포)와 `joshua92y/platform-gitops` 각각 Settings → Advanced Security → Secret Protection에서 Secret scanning **Enable** + Push protection **Enable**(T116이 재확인). 완료(API 확인 2026-09-03): **두 저장소 모두 secret_scanning·push_protection enabled** ✅.
- [x] **토큰 ① Cloudflare 배포 토큰(OpenTofu용) 발급** — Cloudflare 대시보드 → My Profile → API Tokens → Create Token(스코프는 표 ① 그대로). 완료(2026-09-03): 토큰명 **`joshuatech-tofu-deploy`** — Account: Workers Scripts:Edit / Zone `joshuatech.dev` 한정: Zone:Read·DNS:Edit·Zone Settings:Edit·Access Apps and Policies:Edit·Workers Routes:Edit(표 ① 스코프와 일치), 비밀번호 관리자 보관. 참고: 별도 목적의 DNS 토큰 2종 추가 발급됨 — `joshuatech-cert-manager-dns01`·`joshuatech-ddns-dns-edit`(각 DNS:Edit + Zone:Read, 존 한정); ddns 토큰 용도·회전은 secret-rotation(T084)에서 기록.
  **정정(2026-09-10)**: 이 줄은 "cert-manager 토큰은 Vault kv 시드(**T043**)에서 소비 예정"이라고 적고 있었으나 두 곳이 틀렸다 —
  ⓐ kv 시드·ExternalSecret 전환은 **T045**다(T043은 AOP 강제). ⓑ "예정"도 낡았다: **T042에서 이미 소비했다** —
  운영자가 `cloudflare-dns-token`(ns `cert-manager`, key `api-token`)을 **수동 Secret**으로 만들어 넣었고(§3 T042), T045가 그것을 ExternalSecret으로 교체한다.
  ⚠ 이 토큰은 존 `joshuatech.dev`의 **모든** DNS 레코드를 쓰기·삭제할 수 있다(v1 매출 레코드·MX/SPF·터널 CNAME 포함) — 폭발 반경을 T084 회전 항목에 반영한다.
- [x] **토큰 ② Cloudflare `Account Analytics:Read` 발급** — 같은 경로(My Profile → API Tokens → Create Token, 스코프는 표 ②). 완료(2026-09-03): 토큰명 **`joshuatech-analytics-read`**(Account Analytics:Read, 쓰기 0), 비밀번호 관리자 보관.
- [x] **③ `svc-verify` 세션 인증 확인** — 상주 토큰 없음: `oci session authenticate --profile-name svc-verify`(1 h) 동작 확인(사용자·그룹 생성은 위 항목, 스코프는 표 ③). 완료(2026-09-03): 브라우저 인증 성공, `C:\Users\2401\.oci\config`에 프로파일 `svc-verify` 기록(스모크: `oci iam region list --profile svc-verify --auth security_token`).
- [x] **토큰 ④ Grafana Cloud Viewer 서비스 계정 토큰 발급** — Grafana Cloud → Administration → Service accounts → Viewer 계정 → Add service account token. 완료(2026-09-04): 서비스 계정 **`joshuatech-grafana-viewer`**(`sa-1-joshuatech-grafana-viewer`, 역할 Viewer), 토큰 만료 Never(회전은 secret-rotation 매트릭스), 값은 비밀번호 관리자. **§0 체크리스트 전 항목 완료 → T005 마감.**
- [x] **토큰 ⑤ Sentry 읽기 전용 auth token 발급** — Sentry → Settings → Auth Tokens(read-only 스코프만). 완료(2026-09-03): 토큰명 `joshuatech-sentry-read`, 스코프 `alerts:read`·`event:read`·`org:read`·`project:read`·`team:read`(전부 read — 표 ⑤ 준수), 비밀번호 관리자 보관.

⑥·⑦은 발급 항목이 아니라 운영 규칙이다(아래 표).

> ⚠️ v1 SSH 개인키는 T105 잔여 확인 전 삭제 금지 — 앞당기면 두 노드에서 잠긴다.

### 토큰 표

| 토큰 | 스코프 | 보관처 | 회전 |
|---|---|---|---|
| ① Cloudflare **배포 토큰**(OpenTofu용) | 존 `joshuatech.dev` 한정 — Zone:Read · DNS:Edit · Zone Settings:Edit · Access: Apps and Policies:Edit · Workers Scripts:Edit · Workers Routes:Edit. 계정 단위 권한은 필요한 것만. **T011 실측 추가(2026-09-03)**: 룰셋 조회가 인증 오류 → Zone **Zone WAF:Edit**(Rate Limiting·Managed WAF 룰셋) + Account **Cloudflare Tunnel:Edit**·**Access: Organizations, Identity Providers, and Groups:Edit**(GitHub IdP)·**Access: Service Tokens:Edit**·**Workers R2 Storage:Edit**·**Access: Apps and Policies:Edit(Account 단위 — 재사용 정책은 계정 리소스라 존 권한만으로는 403 auth.forbidden)** — 기존 토큰 편집으로 추가(값 유지) | 비밀번호 관리자(Vault 투입 전) | secret-rotation 매트릭스·캘린더 대조* |
| ② Cloudflare **`Account Analytics:Read`** | Workers 사용량 검증 전용, 쓰기 0 | 비밀번호 관리자 | secret-rotation 매트릭스·캘린더 대조* |
| ③ OCI 읽기 사용자 **`svc-verify`** | 그룹 `jt-verify`(실명 `joshuatech-verify` — 이름 예외 2026-09-03): `jt-backup`·`jt-backup-platform` inspect/read objects + read usage-reports·budgets·instance-family, **manage 0**. API 키를 상주시키지 않고 `oci session authenticate --profile-name svc-verify`(1 h) 세션 토큰으로만 사용 | 상주 자격 없음(세션 토큰 1 h 자동 만료). 사용자 로그인 자격은 비밀번호 관리자 | 세션 토큰은 1 h 만료로 회전 불요; 계정 자격은 secret-rotation 대조* |
| ④ Grafana Cloud **Viewer 서비스 계정 토큰** | Viewer(읽기 전용) | 비밀번호 관리자 | secret-rotation 매트릭스·캘린더 대조* |
| ⑤ Sentry **읽기 전용 auth token** | 읽기 전용 | 비밀번호 관리자 | secret-rotation 매트릭스·캘린더 대조* |
| ⑥ Vault 토큰 | 상시 토큰을 만들지 않는다 — 사람은 Authentik OIDC 로그인으로 받는 **단기 토큰**(기본 TTL 1 h)만 쓴다. `vault operator init`의 root 토큰은 ~~부트스트랩 직후 `vault token revoke`~~ → **정정(T044 결정 D4, 2026-09-17)**: revoke를 **미룬다** — T045 시드도 root로 했다. revoke 시점은 T084 Vault OIDC `admin` 실증 + `vault-break-glass` quorum 드릴 **뒤**(ADR 0011 예정) | root 토큰은 비밀번호 관리자에 **오프라인 보관**(revoke 전까지). recovery key도 오프라인(`generate-root`·rekey 전용, unseal 수단 아님) | 단기 토큰 자동 만료; root 토큰은 T084 뒤 폐기 |
| ⑦ **v1 SSH 개인키 파기 순서** | T014에서 `authorized_keys`를 `jt-ops`로 교체 → T103에서 두 노드 `authorized_keys`에 구 키 0 확인 → T105 잔여 확인 후에야 워크스테이션·비밀번호 관리자에서 v1 개인키 삭제(경고는 표 위 blockquote) | 파기 전까지 현 위치 유지(워크스테이션·비밀번호 관리자) | N/A(회전이 아니라 파기 절차) |

\* 회전 열의 정본은 `docs/runbooks/secret-rotation.md`(T084 작성, T114 완성)의 매트릭스·캘린더이며, 이 표의 회전 주기는 그 문서와 대조한다.

### 보관 원칙

모든 값(토큰·Secret Key·시드)은 Vault 투입 전까지 **비밀번호 관리자에만** 둔다. 저장소·채팅에 붙여 넣는 것을 금지하며, CI의 gitleaks job이 저장소 유입을 막는다(push protection이 push 단계에서 한 번 더 막는다).

## §1 OpenTofu 부트스트랩

### T007 — 상태 백엔드 (2026-09-03)

- **버킷**: `joshuatech-tfstate`(이름 예외 — §0 blockquote), 콘솔 생성 2026-09-03 04:59 UTC, versioning Enabled·NoPublicAccess·루트 컴파트먼트, 네임스페이스 `axvjykgvo2m1`.
- **코드**: `infra/oci/{versions.tf,backend.tf,providers.tf}` + `.terraform.lock.hcl`(oracle/oci 8.29.0·cloudflare 5.24.0 서명 검증) — 커밋 `fd7b60d` + 이름 예외 `5b21df5`.
- **init**: `AWS_REQUEST_CHECKSUM_CALCULATION=when_required tofu -chdir=infra/oci init -migrate-state` → "Successfully configured the backend \"s3\"" / "successfully initialized" (운영자 실행, 2026-09-03).
- **부트스트랩 공백과 임시 키**: `svc-tfstate`의 IAM 정책은 T010에서 선언되므로 init 시점에는 권한이 없다(첫 시도 404). 해법: 운영자 본인 계정의 임시 Customer Secret Key **`joshuatech-tfstate-bootstrap-temp`**를 `~/.aws/credentials` `[joshuatech-tfstate]` 프로파일에 사용. 직후 403 SignatureDoesNotMatch는 키 전파 지연 — 수 분 뒤 재시도로 해소.
- **⚠️ T010 마감 시 교체 절차(예정)**: T010 apply로 svc-tfstate 정책이 생기면 ① 프로파일 값을 svc-tfstate Customer Secret Key로 교체 → ② init 재검(plan 동작 확인) → ③ 운영자 계정의 `joshuatech-tfstate-bootstrap-temp` 키 삭제. 이 3단계 완료를 T010 체크 조건에 포함한다.

### T008 — 기존 리소스 import (2026-09-03)

- **코드**: `import.tf`(12블록 유지)·`instances.tf`·`network.tf`·`providers.tf` — 커밋 `caeaea3`. 인스턴스 2에 `prevent_destroy` + `ignore_changes [metadata, defined_tags, create_vnic_details[0].hostname_label]`, VCN·서브넷 2에 `prevent_destroy`.
- **실행**(운영자): `plan -generate-config-out` → 정리 → `plan` **12 to import / 0 / 0 / 0** → `apply` → **"Apply complete! Resources: 12 imported, 0 added, 0 changed, 0 destroyed."** → `state list` 12개 → 재plan **"No changes."**
- **provider 인증 전환 기록**: `auth = var.oci_auth`(기본 `APIKey`, 운영자 DEFAULT 프로파일)로 전환 — 세션 1 h 만료 없이 부트스트랩 진행 목적. 부작용: 이 워크스테이션에서 하네스가 운영자 API 키로 읽기 plan을 수행할 수 있음(리뷰 지적) — **T010 키 교체 시점에 기본값 재결정**(SecurityToken 복귀 / 기본 제거 / 하네스 게이트).
- **v1 유산 확인**(후속 task 몫): IMDS v1 활성→T010, ephemeral 공개 IP(A 152.69.233.183·B 158.180.87.55)·SL 0.0.0.0/0(22·80·443·8080·6379)·VCN IPv6→T009, boot 47GB·v1 SSH 키→T013/T014.

### T009 — NSG·보안 리스트·reserved IP 컷오버 (2026-09-03)

- **코드**: `network.tf`·`instances.tf` 커밋 `a5a97a0`(리뷰 Approved) — NSG `nsg-node-a-platform`(443/tcp ← Cloudflare IPv4 CIDR 15개, for_each) + `nsg-cluster`(자기참조 all, 두 노드 가입), 보안 리스트 3개(api·cache·default) **ingress 0**(egress 유지), reserved IP 2개(`joshuatech-node-a`·`joshuatech-node-b`, prevent_destroy), IPv6는 `is_ipv6enabled` 무변경·주석으로 미사용 명시.
- **사용자 결정(2026-09-03)**: v1 DNS 레코드 `api`·`mcp`·`traefik`(노드 A)·`cache`(노드 B)가 **DNS 전용(비프록시)** 직접 접속이라 NSG 적용 시 v1 API가 끊김 → **옵션 2 "v1 API 중단 수용"** 선택(US8 전환까지 불통; Pages 프론트·Render `mainapi`·R2 `cdn`은 OCI 밖이라 유지). 프록시 전환·Redis 임시 규칙 대안은 채택하지 않음.
- **실행 순서(운영자)**: ① `apply -target`(NSG 2 + 규칙 16 + 인스턴스 nsg_ids + SL 3) → **18 added / 5 changed / 0 destroyed** → 외부 프로브로 노드 A 22·80·443·8080, 노드 B 22·6379 **전부 차단 확인**(이전엔 6개 모두 개방, Redis 6379 전세계 노출 상태였음) → ② ephemeral 공개 IP 2개 삭제(`oci network public-ip delete`, 노드 A 152.69.233.183·노드 B 158.180.87.55) → ③ `apply` → **2 added** → Outputs.
- **주소 변경(기록 의무)**: 노드 A **152.69.233.183 → 144.24.85.118**, 노드 B **158.180.87.55 → 129.154.62.250** (둘 다 RESERVED). ②~③ 사이 창에서는 해당 노드의 **인터넷 egress 전체가 단절**(NAT GW 없음 — 공개 inbound만이 아님, 리뷰 지적) — 수 분.
- **DNS 후속(운영자, Cloudflare) — 완료 2026-09-03**: 옛 ephemeral IP는 다른 테넌트에 재할당될 수 있으므로 A 레코드를 옛 IP에 남겨두지 않는다 — `api`·`mcp`·`traefik` → 144.24.85.118, `cache` → 129.154.62.250로 재지정 완료. 운영자가 4건을 **프록싱됨(주황)** 으로도 전환함(노드 A는 유효 LE 인증서로 443 서빙 + NSG가 CF 대역→443 허용이므로 HTTP 호스트는 CF 경유로 응답 가능; `cache`는 6379가 프록시 대상이 아니라 무의미하나 무해). 최종 `tofu plan` = "No changes". T011 `dns.tf`가 `admin`·`traefik`을 import하며 정리.
- **CF→443 경로 실증(2026-09-03)**: 프록시 전환 직후 `api.joshuatech.dev`가 **522**(CF가 origin 접속 실패) — reserved IP ASSIGNED·VNIC NSG 2개 부착은 정상이었고, 원인은 존 SSL 모드 **자동→Flexible**(CF가 origin에 80으로 접속, NSG는 443만 허용). 운영자가 **Full (Strict)** 로 전환(세 origin 모두 유효 LE 인증서) → `api.joshuatech.dev` **HTTP 200 via Cloudflare(0.87 s)**. 즉 NSG `nsg-node-a-platform`(CF IPv4→443)이 v2 Traefik이 쓸 경로 그대로 동작 확인. T011 `zone_settings.tf`가 `ssl = strict`를 코드로 고정.
- **운영 규칙(신규)**: Cloudflare 공표 IPv4 대역이 바뀌면 정기 plan에 NSG 규칙 destroy가 나타난다 — "CF CIDR 제거로 인한 NSG rule destroy는 사용자 확인 후 apply". 하네스 `tests/infra/tofu.tests.ps1`의 `$cloudflareCidrs` 스냅샷도 함께 갱신(갱신 전까지 nsg-2/4 RED — 의도된 fail-closed).
- **하네스 결함 수정(동반)**: `58f39da`(tofu JSON stdout UTF-8 디코드 — CP949에서 "Ampere® Altra™"로 JSON 파싱 실패; NSG 단언을 T009 문면으로 정합) + `b0b4cb2`(NSG source 분류 구멍 봉인, 보안 리스트 ingress 0 단언 `sl-1` 추가, enc-1 콘솔 무관화) — 34단언, 14 PASS / 20 FAIL(잔여 전부 T010·T011 몫).

### T010 — 버킷·KMS·IAM·예산·IMDS (2026-09-03)

- **코드**: `storage.tf`·`kms.tf`·`iam.tf`·`budget.tf` + `instances.tf`(IMDS v1 비활성 2노드, `assign_public_ip` 영구 가드 주석)·`import.tf`(tfstate 버킷 import) — 커밋 `dbe428f`, 리뷰 Approved(IAM 15문장 최소권한·교차 버킷 0·문법 확인). 이름(사용자 확인 2026-09-03): 버킷 `joshuatech-backup`·`joshuatech-backup-platform`(+`joshuatech-tfstate` import), 그룹 `joshuatech-tfstate`·`joshuatech-s3-backup`, 정책 `joshuatech-{tfstate,s3-backup,verify,objectstorage-lifecycle,node-a}-policy`, 동적 그룹 `joshuatech-node-a`, KMS `joshuatech-vault`/`joshuatech-key`, 예산 `joshuatech-budget` + 알림 4.
- **설계 편차(수용)**: 그룹 가입은 legacy IAM API가 Default 도메인 사용자를 못 봐서(precondition 빈 목록) tofu 선언에서 제외 → 콘솔 가입; VD-6 서비스 주체 정책은 `request.permission != / = 'OBJECT_VERSION_DELETE'` 4문장으로 분리(합집합 = 문면 단일 문장, 관찰 시 `=` 반쪽만 제거 가능); svc-verify는 `read objects`(표 ③ "inspect/read").
- **실행**(운영자): plan `1 import / 19 add / 2 change / 0 destroy` → `apply t010.tfplan` → 20개 완료 + **KMS 키만 실패**(볼트 관리 엔드포인트 `gjvjsruaaadoq-management.kms…` NXDOMAIN — 생성 직후 조회 실패가 로컬·1.1.1.1에 **부정 캐시**됨; 8.8.8.8은 해석) → `ipconfig /flushdns` → 재apply **2 added**(키 + `joshuatech-node-a-policy`) → 재plan **"No changes"**.
- **Outputs**: `kms_key_id = ocid1.key.oc1.ap-chuncheon-1.gjvjsruaaadoq.ab4w4ljrjk4tfx75c47dgyeibp4pxgh3pn3pttsudq2p2hcbsjifvacwspda`, `kms_management_endpoint = https://gjvjsruaaadoq-management.kms.ap-chuncheon-1.oci.oraclecloud.com`, `kms_crypto_endpoint = https://gjvjsruaaadoq-crypto.kms.ap-chuncheon-1.oci.oraclecloud.com`, `object_storage_namespace = axvjykgvo2m1`.
- **후속(운영자, 완료 2026-09-03)**: ① 콘솔 그룹 가입 `svc-tfstate → joshuatech-tfstate`, `svc-s3-backup → joshuatech-s3-backup` ② **임시 키 교체**: `[joshuatech-tfstate]` 프로파일을 svc-tfstate Customer Secret Key로 교체 → `plan` "No changes"(svc-tfstate 정책으로 상태 버킷 R/W 확인) → 운영자 계정 임시 키 `joshuatech-tfstate-bootstrap-temp` 삭제(운영자 확인) ③ `oci --profile svc-verify --auth security_token os object list --bucket-name joshuatech-backup-platform --all` → `{"prefixes": []}` (읽기 정책 동작, VD-6 기준선).
- **VD-6 관찰 계획**: 첫 60일 만료 시점(≈ 2026-11-02 이후) 두 백업 버킷의 이전 버전 수 감소 확인 → `= 'OBJECT_VERSION_DELETE'` 문장 2개 제거 후 다음 만료 재관찰 → 옵션 A/B 확정, `report.md` 기록. `previous-object-versions` 60일 규칙은 두 버킷 동일.
- **IMDS v1 비활성**: 노드 스크립트는 IMDS v2(`Authorization: Bearer Oracle`, `/opc/v2/`)만 사용해야 함 — host-prep(T014)·platform-backup 스크립트 작성 시 준수.
- **provider 인증 기본값 결정(T008 이월)**: `auth = var.oci_auth` 기본 `APIKey` **유지** — 운영자 워크스테이션 한정이며 에이전트는 하네스의 읽기 전용 plan 외 접근 없음(하네스 헤더에 전제 명시). 세션 방식은 `-var oci_auth=SecurityToken`.
- **하네스**: `b020add` — T010 단언을 실명·`access_type`·그룹 기반 IAM·`use keys` 허용·`usage-budgets`·iam-5 `= OBJECT_VERSION_DELETE` 형식으로 정합 + iam-6 접근 행렬·kms-3·lc 접두사 강화 → **36/0**(변이 49건), 리뷰 Approved(Minor 4 이월).

### T011 — Cloudflare 스택 `infra/cloudflare` (2026-09-03)

- **코드**: 15파일(`versions·backend(키 cloudflare/terraform.tfstate)·providers·variables·data·zone_settings·access·security·workers·r2·tunnel·dns·import·outputs.tf` + lock) — 커밋 `7f0f560`, 사전 리뷰 Approved(계약 `hostnames-and-access.md` 앱 10·정책 5·토큰 4 매핑 일치, 공개 경로 누출 0). 이름(사용자 확인): R2 `joshuatech-public`, 터널 `joshuatech-tunnel`, 룰셋 `joshuatech-ratelimit`·`joshuatech-waf-managed`, 추가 정책 `admin-github-ssh`(1h)·`svc-auth-k8s`. 게이트(기본 false): Workers 도메인 2(T093/T094), R2 커스텀 도메인(US8 — `cdn`은 v1 버킷 `joshtech` 소유).
- **편차(수용)**: task가 가정한 `admin` 레코드 부재 → 신규 생성; `traefik`만 import(id `246302c21bbe46054243aeaf06b2dabd`); WAF entrypoint 없음 → 신규 생성(Free Managed Ruleset `77454fe2…` execute).
- **운영자 입력**: GitHub OAuth App(실제로는 GitHub App — 2026-09-07 확인, Email addresses: Read-only 권한 필요) `joshuatech-cf-access`(Client ID `Iv23liWmKm2wgQxshEQo`, 콜백 `https://joshua-tech.cloudflareaccess.com/cdn-cgi/access/callback`), `operator_email = joshua92y@gmail.com`(GitHub 기본 이메일), `CLOUDFLARE_API_TOKEN`(`joshuatech-tofu-deploy`).
> **이메일 예외(2026-09-07, 결정 B)**: Access GitHub IdP include 는 GitHub 기본 이메일 joshua92y@gmail.com — 대표 메일 contact@joshuatech.dev(2026-09-07 통일 결정)와 다르며 GitHub 기본 이메일을 바꾸기 전까지 유지한다. 2026-09-07 T039 apply 때 TF_VAR_operator_email 누락으로 기본값 egenauto.dev@gmail.com 으로 회전했다가 원복(변수 기본값 제거 d8f4055).
- **토큰 스코프 실측(표 ① 갱신)**: 룰셋 조회 인증 오류 → Zone WAF:Edit + Tunnel:Edit + Access IdP/Groups:Edit + Access Service Tokens:Edit + R2:Edit 추가; 1차 apply에서 재사용 정책 5개 **403 auth.forbidden** → **Account 단위** Access: Apps and Policies:Edit 추가 후 재apply.
- **실행**: plan `1 import / 38 add / 1 change / 0 destroy` → apply(1차: 정책 403으로 23 add) → 토큰 편집 → 재apply **15 added**(정책 5 + 앱 10) → 총 import 1·add 38·change 1(traefik in-place)·destroy 0.
- **VD-3 실측 → 옵션 A 확정**: `-var=ratelimit_use_host_condition=true` plan(1 change in-place) → apply 성공 — Free 플랜 Rate Limiting 표현식에 `http.host eq "joshuatech.dev" and starts_with(http.request.uri.path, "/api/")` 수락. 코드 기본값을 true로 고정(후속 커밋). 호스트 조건 없는 부분(`/api/auth/*`·`/if/flow/*`)은 US8 전까지 v1 `api.`·`mainapi.`에도 적용됨을 report.md에 기록.
- **Outputs(비밀 아님)**: zone `69559544da12932b3c73e745f3946d0e`, account `91738ffff95834c5972f1a92aac416a6`, tunnel `d0cf3291-f55a-415d-b305-5548c0ebd5bf`, ratelimit 룰셋 `5026b8498eca4013a8b9a93c2b1533a5`, WAF entrypoint `ccbe2a0b69a84ba99c7e3c1b307448af`, IdP `097c94b9-1236-415f-9875-db9618c852d7`, Access AUD: admin `bb921cd6…`, argo `b3ba3e78…`, auth-admin `6f28a967…`, identity-m2m-dev `e808dc6e…`, identity-m2m-prod `4b80c1ea…`, k8s `89363369…`, preview `3e2dcf18…`, ssh `5e939d3c…`, traefik `9bdcf6b1…`, vault `5a667983…`(전체 값은 `tofu -chdir=infra/cloudflare output access_app_aud`).
- **sensitive 출력 보관(운영자 확인 2026-09-03)**: `service_tokens`(web-bff-dev·web-bff-prod·tester-m2m·tester-k8s client_id/secret) + `tunnel_token` → 비밀번호 관리자. ~~Vault 투입은 T043(`kv/platform/access/*`)~~ → **정정(2026-09-22)**: Vault 투입은 **T045**다 — 터널 토큰은 `kv/platform/cloudflare/tunnel`(필드 `token`)에 시드됐고(2026-09-21) G4에서 ExternalSecret이 라이브 Secret을 인수했다(2026-09-22 — §3 T045). **`service_tokens`의 Vault 투입은 이연**: `kv/{env}/access/web-bff`는 Workers Secrets 전용 경로라 T092가 복사하고, tester용 2종 중 `tester-m2m`은 **T076 W-7**이 `kv/platform/access/tester-m2m`에 시드하며(UD-15 — §4 T076 · T076 보정 2026-11-20 · 이전 문구 「tester용 2종은 T077에서 다룬다」) `tester-k8s`는 T077에서 다룬다(T045 이연 범위 D10). 비밀번호 관리자 사본은 백업으로 유지한다. 터널 토큰은 T039 cloudflared 설치 때 처음 사용했다.
- **효과**: `argo`·`vault`·`traefik`·`admin`·`preview`·`k8s`·`ssh-a/b`·`auth./if/admin`은 Access(GitHub `joshua92y@gmail.com`) 뒤. SSL strict·HTTPS 강제·TLS 1.2·AOP 존 설정 코드 고정. 터널 CNAME `ssh-a`·`ssh-b`·`k8s` 준비(cloudflared는 T014에서 기동).

### T012 — v1 배포 차단 (2026-09-04)

- **사용자 결정(옵션 B 최소안, 2026-09-04)**: 승인 문면의 "v1 GitHub Secrets 전부 삭제"는 **US8(T105) v1 삭제 시 일괄**로 이월. 근거: v1 CI가 v2 인프라에 쓰기 못 하게 하는 것이 목적이며, 토큰을 원천에서 revoke하면 시크릿은 껍데기가 되고 시크릿 삭제는 복구 불가라 부담. 현재 `joshua92y/joshtech` 시크릿 20개(CF_API_TOKEN·DJANGO_API_URL·FLY_API_TOKEN·GHCR_TOKEN·INTERNAL_API_KEY·NEON_API_KEY·OCI_HOST_CACHE_VM·OCI_HOST_FASTAPI_VM·OCI_SSH_PRIVATE_KEY·PAGE_ACCESS_PASSWORD·POSTMARK_API_KEY·R2_ACCESS_KEY·R2_ACCOUNT_ID·R2_BUCKET·R2_ENDPOINT·R2_SECRET_KEY·RAILWAY_TOKEN·RENDER_DEPLOY_HOOK·RENDER_DEPLOY_HOOK_DJANGO·SECRET_KEY)는 **T105에서 삭제**(T105 문면 "잔여 확인만"은 실제 삭제로 읽는다).
- **PR**: `joshua92y/joshtech` PR #1 — 워크플로 4개(`deploy-fastapi-ghcr`·`deploy-django-ghcr`·`deploy-dragonfly-worker`·`deploy-nextjs-ghcr`)에서 `push(paths)` 트리거 제거, `workflow_dispatch`만 유지(23줄 삭제, YAML 4/4 검증). squash 머지 `5b60554`(2026-09-04 01:47 UTC), 브랜치 삭제. 머지 후 main 검증: 4개 모두 `on: workflow_dispatch:`만, 머지로 트리거된 실행 0. main에 branch protection/ruleset 없음.
- **Render**: 웹서비스 `portfolio-django-admin` Auto-Deploy **Off**(운영자 2026-09-04).
- **Cloudflare**: v1 사용자 API 토큰 **`joshtech_cf_api`** 폐기 + 계정 R2 API 토큰 **`joshtech_gh`**(v1 `R2_ACCESS_KEY`) 삭제(운영자 2026-09-04). 유효 토큰은 `joshuatech-tofu-deploy`·`joshuatech-analytics-read`·`joshuatech-cert-manager-dns01`·`joshuatech-ddns-dns-edit`.
- **잔여 자격(의도)**: `OCI_SSH_PRIVATE_KEY`(v1 SSH 키)는 T014에서 두 노드 `authorized_keys`를 `jt-ops`로 교체하며 무효화(파기 순서는 §0 토큰 표 ⑦).

(T013–T014 기록은 §2 절에 추가)

## §2 재이미지·host-prep

> ⚠ **선행 조건(2026-10-13 T053부터)** — PostgreSQL `pg-main`의 데이터는 노드 B의 local-path PVC(`data/pg-main-1`), 즉 **노드 B 디스크**에만 있다. 노드 B 재이미지 · 부트 볼륨 교체 · 인스턴스 재생성은 그 데이터를 지우며 Argo `Delete=false`도 CNPG도 막지 못한다(T015·T048에서 일상 절차였던 재이미지가 이 시점부터 데이터 소실 경로다). 복원 런북(T058)이 생기기 전에는 **노드 B 재이미지를 하지 않는다**. 그 뒤에도 재이미지 전에 ① `kubectl -n data get backup` 최신 Backup `completed`와 `backupId` 확인 ② 운영자 `oci os object list`로 버킷 `joshuatech-backup`의 `pg-main/pg-main/base/<backupId>/`와 최신 `wals/` 확인 ③ 가능하면 수동 Backup 1회 → `completed` 뒤 진행. 근거: gitops `platform/cnpg-cluster/README.md` §5 · 리뷰 r2 K7. **복원 런북은 2026-10-29 T058에서 작성됐다**(`docs/runbooks/restore-drill.md` — 전체 PITR은 §3-1 · 재이미지 뒤 판정은 §2 표). 재이미지한 노드 B를 **같은 이름**으로 재조인하려면 운영자가 `k3s-agent.sh` 전에 `kube-system/<노드 B 이름>.node-password.k3s` Secret을 지운다(**1순위** — 거부가 계속될 때만 **2순위**로 Node 객체 삭제 · 둘 다 정지점이 있는 블록은 `restore-drill.md` §3-1 전제) — K3s는 같은 호스트 이름이 다른 node-password로 등록하는 것을 거부한다(K3s 문서 「Architecture」 Node-password secrets — 같은 비밀번호 요구 · Node 삭제 권고; 거부 문구 `Node password rejected, duplicate hostname`은 k3s 서버 로그 · 라이브 미실측 — restore-drill.md VD-14 · 절차 정본은 T114 §2 보강 때).

### T013 — 노드 B `joshtech_cache` 재이미지 리허설 (2026-09-04)

- **코드**: `instances.tf`(노드 B `source_details` = `var.ubuntu_2404_image_ocid`·`var.node_boot_volume_size_gb`(100)·`is_preserve_boot_volume_enabled = true`, `update_operation_constraint = "ALLOW_DOWNTIME"`), `variables.tf`(이미지 OCID·크기), outputs `node_b_boot_volume_id`(참고값)·`nsg_cluster_id` — 커밋 `4a57d3c` + 절차 개정 `6899fee`(리뷰 2회: Major 3·Minor 8 반영). provider 8.29 근거: `source_details.*`는 in-place UPDATE(`UpdateInstanceSourceViaImageDetails`), `boot_volume_vpus_per_gb`·`metadata`는 ForceNew.
- **실측 사실(설계 영향)**: OCI 인스턴스 metadata의 `ssh_authorized_keys`·`user_data`는 **launch 후 갱신·추가 불가**(400 "cannot be updated and must be provided with the already existing value"; SDK 문서 동일). 따라서 재이미지된 볼륨의 첫 부팅은 항상 v1 키를 심고, 새 키는 **v1 키로 접속해 `~/.ssh/authorized_keys`를 교체**해야 한다(순서: 추가 → 새 키로 검증 → v1 제거). `cloud-init clean`/`/var/lib/cloud` 삭제 금지(PER_INSTANCE 세마포어 소실 시 v1 키 재주입). 임시 SSH 22 규칙은 하네스 계약상 tofu 밖 CLI로 열고 닫는다(infra.md 부트스트랩 예외 절 `1a112b1`).
- **사전 확인**: 현재 이미지 os Canonical Ubuntu 24.04(커스텀 "캐시서"), 목표 `Canonical-Ubuntu-24.04-aarch64-2026.07.17-0` AVAILABLE, block-storage AD-1 used 94 / available 61,346 GB, OLD_BV `…ab4w4ljrsndyg7ok…ttwpkhigq`(47 GB).
- **실행(운영자, 사용자 재확인 2026-09-04)**: plan `0 add / 1 change(node_b in-place) / 0 destroy` → apply **3m40s** → NEW_BV `…ab4w4ljrkbjz4iuv…rownkpojq`(≠ OLD_BV) → nsg-cluster에 22/tcp ← 220.120.14.112/32 임시 규칙(id 30060C) → v1 키로 `cloud-init status` done, **`Ubuntu 24.04.4 LTS`** → `authorized_keys`를 `joshuatech-ops` 한 줄로 교체 → 새 키 로그인 성공(`grep -c wlsgh@Home-2024` = 0) → **v1 키 Permission denied** → 구 볼륨 AVAILABLE/47 확인 후 삭제 → 임시 규칙 제거(`nsg rules list length` = **1**) → 재plan: 리소스 변경 0(output `node_b_boot_volume_id`만 새 값으로 갱신 → outputs-only apply로 수렴).
- **절차 메모**: `oci network nsg rules remove --security-rule-ids "file://…json"`은 "Unable to process JSON input"으로 실패, 인라인 `'["<id>"]'`는 성공 — T014 절차는 인라인 형식 사용. 재이미지 뒤 노드 B의 VNIC·사설 IP 10.0.10.193·reserved IP 129.154.62.250·nsg-cluster 소속 불변. 노드 B의 v1 데이터(Redis)는 소멸(사용자 결정, 백업 없음).

### T014 — 노드 A `joshtech_api_1st` 재이미지 + `host-prep.sh` 두 노드 실행 (2026-09-04)

- **코드**: `instances.tf`(노드 A `source_details` = `var.ubuntu_2404_image_ocid`·`var.node_boot_volume_size_gb`(100)·`is_preserve_boot_volume_enabled = true`, `update_operation_constraint = "ALLOW_DOWNTIME"`, output `node_a_boot_volume_id`(참고값), 머리 주석 T014 절 신설 + T013 8단계를 인라인 JSON으로 정정 + 모든 ssh/scp에 `-o IdentitiesOnly=yes`), `infra/bootstrap/host-prep.sh`(두 노드 공용·멱등, root; 입력 `NEW_PUBKEY`(ssh-ed25519 | sk-ssh-ed25519@openssh.com 한 줄)·`NODE_ROLE`(platform | data)·`DROP_V1_KEY=1`(선택); 단계 cgroup v2 → `authorized_keys`(새 키 추가 → 새 키 세션에서만 DROP: 이 부팅 sshd `Accepted publickey` 지문 = NEW_PUBKEY 지문일 때만 다른 줄 제거, 같은 디렉터리 mktemp + mv 원자 교체) → wireguard 모듈 + `/etc/modules-load.d/wireguard.conf` → iptables(`rules.v4`의 `-A INPUT/FORWARD -j REJECT` 앞 삽입·원자 교체·`netfilter-persistent reload`·`iptables -C` 검증; K3s 실행 중이면 reload 대신 라이브 삽입) → 패키지(공통 sqlite3·age·wireguard-tools; platform만 vault CLI(HashiCorp apt, pin `2.*`, 키 지문 검증) + OCI CLI(pipx `/opt/pipx` → `/usr/local/bin/oci`, 인증은 실행 시 `--auth instance_principal`만)) → unattended-upgrades security-only(`Automatic-Reboot "false"`) → Asia/Seoul → summary `changes this run: N`), `tests/infra/host-prep.tests.ps1`(정적 50 단언, fail closed), `tests/run-all.ps1` 슬롯 `host-prep` — 커밋 `d37e22e`(리뷰 Approved, Minor 5 반영). 파드/서비스 CIDR는 K3s 기본값 10.42.0.0/16·10.43.0.0/16(plan·contracts·T035 문면이 지정하지 않음), K3s 포트 출발지는 VCN 10.0.0.0/16(T098 보정 2026-12-23 — VD-T098-d: 같은 출발지로 9100/tcp(node-exporter)를 두 노드 공통으로 더했다 — 아래 「T098 보정」 항목), 443/tcp INPUT은 platform만.
- **사전 확인**: 현재 이미지 `Canonical-Ubuntu-24.04-aarch64-2025.03.28-0`(v1도 Ubuntu 24.04였으나 구 빌드), 목표 `Canonical-Ubuntu-24.04-aarch64-2026.07.17-0`, OLD_BV `…ab4w4ljrmfxyj2ra…lnhuo6a`(47 GB). 스토리지 창 100(B) + 47(A 구) + 100(A 신) = 247 GB → 창 종료 후 200 GB.
- **실행(운영자, 사용자 재확인 2026-09-04 KST)**: plan `0 add / 1 change(node_a in-place: source_id …yjkoaca → …ifmauw5a, boot_volume_size_in_gbs 47 → 100, is_preserve_boot_volume_enabled false → true) / 0 destroy` → apply **3m37s**(0/1/0) → NEW_BV `…ab4w4ljrthykqotl…jkmknxaq`(≠ OLD_BV) → nsg-cluster에 22/tcp ← 운영자 /32 임시 규칙(id `AB73D7`, 'T014 temp ssh (remove me)'; 같은 NSG라 창 동안 노드 B의 22도 열림 — 그 창 안에서 노드 B host-prep 수행) → **노드 B**(joshtech-cache, role=data, 새 키 세션; 절차 6-④): 1회차 12:41:57 `changes this run: 11`(modules-load wireguard 등재; rules.v4 7줄 inserted — INPUT 10.0.0.0/16 → 6443/tcp·51820/udp·10250/tcp, INPUT 10.42.0.0/16, INPUT 10.43.0.0/16, FORWARD -s/-d 10.42.0.0/16; apt sqlite3 3.45.1·age 1.1.1·wireguard-tools 1.0.20210914; 50unattended-upgrades 작성; timezone Etc/UTC → Asia/Seoul; authorized_keys 1줄·other keys=0 — 이미 새 키뿐), 2회차 12:42:04 `DROP_V1_KEY=1` → **`changes this run: 0`**("제거할 다른 키 없음", 전 항목 present/unchanged = 멱등 실측); OS **Ubuntu 24.04.4 LTS**, kernel 6.17.0-1018-oracle, cgroup2fs → **노드 A**(joshtech-api, role=platform): 첫 ssh(`cloud-init status --wait`)는 sshd 기동 직후라 "Connection closed by 144.24.85.118 port 22"(cloud-init 상태 미확인; 직후 scp 성공, preflight가 ubuntu=24.04 확인) → ① v1 키 세션 12:51:59 `changes this run: 19`(authorized_keys 새 키 추가 → 2줄·other keys=1; modules-load; rules.v4 8줄 inserted = 위 7 + INPUT 443/tcp; apt sqlite3·age·wireguard-tools; hashicorp keyring·sources list·preferences pin; vault CLI **v2.1.0**(deb 2.1.0-1 arm64, built 2026-08-31); apt pipx 1.4.3·python3-venv; oci-cli **3.92.0**(pipx); 50unattended-upgrades; timezone) → ② 새 키 세션 12:52:30 `DROP_V1_KEY=1` → `changes this run: 1`(다른 키 1줄 제거)뿐, authorized_keys 1줄·other keys=0, 나머지 present/unchanged → ③ v1 키 `ssh … true` → **Permission denied (publickey)** → OLD_BV `AVAILABLE`/47 GB·attachment 없음 확인 후 삭제 → 임시 규칙 제거(인라인 JSON `--security-rule-ids "[\"AB73D7\"]"`) → `nsg rules list length` = **1**(선언 규칙 cluster_self_all만) → 8b 재plan `Changes to Outputs: ~ node_a_boot_volume_id …lnhuo6a → …jkmknxaq`만(리소스 0/0/0) → outputs-only apply `0 added, 0 changed, 0 destroyed` → `plan -detailed-exitcode` exit 0 "No changes". 9단계 정적 테스트 host-prep.tests 50/0.
- **절차 메모**: 2026.07 이미지의 `rules.v4`에 `-A FORWARD -j REJECT`가 있어 두 노드 모두 FORWARD 규칙이 "inserted"(스크립트의 FORWARD 폴백 분기 미발동; research.md의 "실측 필요"는 이 기록으로 해소 — research.md는 수정하지 않음). 노드 A 1회차에서 needrestart가 `unattended-upgrades.service` 재시작을 보류(무해). `cloudflared access logout`은 해당 없음(터널 미가동, `.claude/rules/infra.md` 부트스트랩 예외 경로). 이 시점부터 두 노드의 로그인 키는 `joshuatech-ops` 한 줄뿐(구 키 0; T103 단언 대상) — v1 개인키 파기는 §0 토큰 표 ⑦ 순서(T103 → T105 뒤). 노드 A의 v1 API(컨테이너·볼륨)는 소멸(사용자 수용 T009 옵션 2, 백업 없음). 두 노드의 VNIC·사설 IP(10.0.7.78 / 10.0.10.193)·reserved IP(144.24.85.118 / 129.154.62.250)·NSG 소속은 불변.
- **T098 보정 2026-12-23 — VD-T098-d(node-exporter 9100/tcp)**: 위 실행 기록은 그때의 규칙(INPUT 5 + 443 · FORWARD 2) 그대로 두고, 바뀐 것만 적는다. **원인**: T098 G-PR2로 노드 A의 alloy-metrics가 두 노드 IP:9100(node-exporter, hostNetwork)을 긁게 됐는데, 노드 B로 가는 파드 트래픽은 flannel이 노드 A private IP로 masquerade해 노드 B INPUT의 VCN 출발 규칙에 걸리고 거기에 9100이 없어 이미지의 `-j REJECT`(icmp-host-prohibited)에 막혔다(2026-12-23 실측: 노드 A 호스트 → 노드 B :9100 즉시 연결 거부(HTTP 000) · 노드 B :10250은 401 · 노드 B `iptables -S INPUT`의 `--dport 9100` 0줄 · T096 prom-10 `nodename="joshtech-cache"` 0 시리즈). 노드 A 자기 노드의 9100은 로컬 전달(출발 = 파드 IP — 파드 CIDR 규칙)이라 닿았다. NSG `cluster_self_all`은 이미 두 노드 사이 전 프로토콜을 연다 — 막은 것은 호스트 방화벽이다. **코드**: `infra/bootstrap/host-prep.sh` `input_rules`에 `-A INPUT -s $VCN_CIDR -p tcp -m tcp --dport 9100 -j ACCEPT`(두 역할 공통 · `input_rules` 목록에서는 10250 바로 뒤 · `rules.v4`에서는 첫 `-A INPUT -j REJECT` 바로 앞에 삽입(이미 T014를 돈 노드에서는 svc · 443 규칙 뒤) · K3s 실행 중이면 reload 없이 커널 INPUT의 REJECT 바로 앞에 라이브 삽입 · 적용 뒤 `iptables -C` 검증과 summary 커널 목록에 자동 포함) + 로그 줄 `iptables OK (6443/tcp, 51820/udp, 10250/tcp, 9100/tcp, …)`. `tests/infra/host-prep.tests.ps1`에 정적 단언 4개(ipt-11–14)와 iptables 절 실행 시험(run-0–7 — 원문 절을 그대로 떼어 가짜 iptables · 픽스처 rules.v4로: 새 노드 data · platform, 같은 노드 재실행 변경 0, T014 상태의 실행 중 노드 data · platform = 9100 한 줄만 파일 · 커널 REJECT 앞 + 재실행 변경 0, 라이브 삽입이 안 먹으면 적용 뒤 검증이 9100에서 die) + 자식 격리 자기검사(SELF-canary · SELF-home)를 더했다. 정본 = `contracts/network-policy.md` 외부 매트릭스 node-exporter 행. `k3s-server.sh` · `k3s-agent.sh`의 host-prep 전제 검증은 바꾸지 않는다(9100은 K3s 설치 전제가 아니다). **적용(운영자 · 노드 B → 노드 A)**: 실행 중인 노드에서 `host-prep.sh`를 다시 돌린다 — 머리 주석 「실행 중인 K3s 노드에 규칙만 더할 때」(K3s 활성 확인 · `NEW_PUBKEY` = 노드 `authorized_keys`의 그 한 줄 · `DROP_V1_KEY` 없음). 기대 = `changes this run: 2`(`rules.v4: inserted` + `iptables(live)` — 9100 한 규칙) · 재실행 0 · 그 밖의 `CHANGED` 줄이 보이면 멈추고 보고한다. 확인 = 노드 A 호스트 → 노드 B IP:9100 `/metrics` 200 · 노드 B `iptables -S INPUT`의 `--dport 9100` 1줄(REJECT보다 앞) · `rules.v4`에 그 줄 · T096 prom-10 재판정. 적용 기록(시각 · summary · 확인 결과)은 운영자 창 뒤 이 항목에 덧붙인다. **적용 기록(2026-12-23 · 운영자)**: 판정(커밋된 판 · 해시 일치 · 두 노드 K3s active · 9100 규칙 0 · REJECT 1 · `authorized_keys` 1줄 · 나머지 INPUT 규칙 있음 · 패키지 전부 설치 — ufw는 미설치라 「비활성」과 같다) → 노드 B 15:11 `changes this run: 2`(9100 한 규칙 — `rules.v4` 삽입 + 라이브 삽입 · reload 건너뜀) · 재실행 0 → 확인 노드 A 호스트 → 노드 B :9100 `200`(적용 전 `000`) · 커널 · `rules.v4` 9100 1줄(REJECT 바로 앞) → 노드 A 15:28 `changes this run: 2` · 재실행 0 → 노드 B 호스트 → 노드 A :9100 `200` · 노드 A 커널 · `rules.v4` 9100 1줄(REJECT 바로 앞) → T096 재실행 prom-10 PASS(`nodename` 둘 · 각 1 시리즈). 주의: 판정 블록의 `pipx list`는 오래된 pipx 공용 라이브러리를 스스로 올린다(`upgrading shared libraries...`) — 완전한 읽기 전용 확인이 필요하면 `oci --version`을 쓴다.

## §3 K3s·Argo

### §3 요약 — 전체 순서 · 시간 · 시크릿 취급(T048에서 확정, 2026-10-06)

빈 노드 두 대(§2 — Ubuntu 24.04 · host-prep 끝)에서 플랫폼이 서기까지 실제로 거친 순서다. 아래 각 과제 절이 상세 기록이고, 이 표는 다시 세울 사람을 위한 지도다(복원 런북은 T114). 시간은 기록에 남은 실측값만 적었다 — 사람이 판단하고 기다린 시간은 넣지 않았다.

| 순서 | 과제(날짜 KST) | 운영자가 한 일 | 실측 시간 | 시크릿 — 보관 위치 |
|---|---|---|---|---|
| 1 | T035 노드 A K3s server(09-04) | 서버 토큰 생성 · 배치 → 검토한 설치 스크립트로 `k3s-server.sh` 2회(멱등) → admin kubeconfig 반출 | 1회차 15:54:17 → 2회차 15:54:52(`changes 0`) · Ready 대기 ≈5초 | K3s 서버 토큰 → 비밀번호 관리자 + 노드 `/etc/rancher/k3s/token`(0600) · admin kubeconfig → 워크스테이션(소유자 전용) + 비밀번호 관리자 · 임시 사본 `shred -u` |
| 2 | T036 노드 B 조인 + 백업(09-04) | 조인 토큰 복사 → `k3s-agent.sh` 2회 → `platform-backup` 서비스 · 타이머 · 수동 백업 2회 | 조인 18:48:47 → 재실행 18:51:15(`changes 0`) | 조인 토큰 → 노드 A 원본과 백업 번들에만(비밀번호 관리자에도 두지 않는다) · age 개인키 → 운영자 오프라인, 공개키만 노드 A |
| 3 | T038 Traefik 설정(09-04) | `traefik-config.yaml`을 K3s manifests에 설치 | 헬름 Job 재실행 → 새 파드 | 없음 |
| 4 | T039 cloudflared 터널 · 접속 전환(09-07) | Cloudflare 스택 apply → ns · 터널 토큰 Secret → 커넥터 배포 → SSH · kubectl을 Access 경유로 → 임시 22 규칙 제거 | QUIC 연결 4개 등록 03:24:42–45Z | `TUNNEL_TOKEN` → K8s Secret(임시 파일 없음 · T045부터 Vault kv가 원천) · SSH 키 `joshuatech-ops` · Access 토큰 캐시는 세션마다 삭제 |
| 5 | T040 Argo CD + root(09-07) | `kubectl apply --server-side -k bootstrap/argocd` → root Application | 롤아웃 5/5 ≈70초 · root Synced 20초 뒤 | Argo admin 비밀번호 — 초기 Secret을 로그인 확인 전에 지워 잃었고 09-08 bcrypt로 재설정 |
| 6 | T037 system-upgrade-controller(09-07) | 코드만(적용은 T041 첫 sync) | — | 없음 |
| 7 | 파드 DNS 업스트림 전환(09-08) | `resolv-conf` → 공개 리졸버(T041 정책 전 게이트) | 기록 없음 | 없음 |
| 8 | T041 AppProject · 정책 · 조회 권한(09-08) | 게이트 셋(VD-EP · VD-DNS · VD-P) → PR 4단계 적용 | 기록 없음(파드 불변으로 판정) | 조회 토큰 `agent-view`(8시간 · 조회 전용 kubeconfig에만) |
| 9 | T042 cert-manager · 와일드카드 · TLSStore · sniStrict(09-09 – 09-10) | PR #11–#16 · 옛 `_acme-challenge` CNAME 삭제 · 판별 실험 뒤 sniStrict | DNS-01 정체 107분(원인 CNAME) · sniStrict 반영 ≈14초 · 443 순단 0초 | DNS 토큰 → 수동 K8s Secret(T045부터 Vault kv) · ACME 계정 키 → cert-manager 자동(운영자는 값을 모른다) |
| 10 | T043 Origin Pull 강제 · Argo Ingress(09-11) | CA Secret을 manifests로 → Verify 관찰 → Require 승격 | Secret 반영 +7초 · Verify → Require 약 1시간 관찰 | Origin Pull CA는 공개 인증서(비밀 아님) |
| 11 | T044 Vault(09-17) | 배포 → init(사고 뒤 재초기화) → 감사 장치 → kv · auth · 정책 → 백업 연결 | 재기동 드릴: unseal 8초 · 전체 20초 · 재init 약 2분 | recovery 키 3 + root 토큰 → 비밀번호 관리자 항목 4개에만(root는 revoke 보류 — T084 · ADR 0011) |
| 12 | T045 ESO · store · kv 시드 · 수동 Secret 인수(09-17 – 09-22) | kv 시드 블록 → 드릴 → DNS · 터널 Secret을 ExternalSecret이 삭제 없이 인수 | 인수 198초 · Secret 재생성 302초(5분 주기) | `kv/platform/cloudflare/{dns-token,tunnel}` · `kv/platform/oci/s3` — 라이브 Secret · 비밀번호 관리자에서 파이프 · 보안 입력, 되읽기는 SHA-256만 |
| 13 | T046 Reloader(09-22 – 09-29) | 시험 Secret 값 변경 → 관찰 → 시험 대상 삭제 | 머지 → 자동 동기화 ≈8분 · 롤아웃 1회 | 없음(시험 값) |
| 14 | T047 gitops CI · 승인 관문(09-29 – 10-01) | ruleset · 저장소 · Environment 원격 설정 · 관문 실측 | validate job ≈5분 30초 | 새 시크릿 없음(승격 PR은 워크플로 토큰) |
| 15 | T048 재부팅 리허설 · 백업 검증 · 커널 전환(10-01 – 10-06) | 백업 검증 스크립트 · 커널 고정 → 시험 부팅 → 측정 재부팅 → 고정 해제 | 백업 검증 16초 · 재부팅 → 전부 Healthy 78초 · 전부 재조정 6분 9초 · API 불통 ≈30초 | age 개인키는 운영자만 · 평문은 `state.db` · Vault 스냅샷만 작업 디렉터리에 두고 지운다 |

**시크릿 취급 규칙(§3 전체에서 모음)**:
- 값은 화면 · 로그 · 명령줄 인자 · 클립보드 기록에 남기지 않는다. 노드로는 파일로만 옮기고(root · 0600) 임시 사본은 `shred -u`. K8s Secret은 SecureString → base64 → `kubectl apply --server-side -f -`(임시 파일 없음), 확인은 키 이름과 SHA-256만.
- 토큰을 서비스 환경 변수로 넘기지 않는다(`env -i` — `k3s*.service.env` 0바이트).
- 보관처: 비밀번호 관리자 = K3s 서버 토큰 · admin kubeconfig · Vault recovery 키와 root 토큰 · OCI S3 키 쌍 / 노드에만 = 조인 토큰 / 운영자 오프라인 = 백업 복호화 age 개인키 / Vault kv = 플랫폼 런타임 시크릿(ESO가 Secret으로 동기화 — 인수 뒤 회전은 kv 먼저).
- 일회성 원본(Argo 초기 비밀번호 등)은 비밀번호 관리자 저장 확인과 실제 로그인 성공 **뒤에** 지운다 — 삭제를 같은 블록에 넣지 않는다.
- 시크릿 블록: 사람 동작마다 `Read-Host` 정지점, 되읽기 해시가 맞을 때만 소거, 읽기 전용 판정과 쓰기를 한 블록에 섞지 않는다(T044 사고 · T045 분리).
- 에이전트는 운영자 자격을 쓰지 않는다 — `agent-view` 조회 토큰(8시간)과 OCI `svc-verify` 세션(60분)만. 읽기 전용 `tofu plan` 하네스가 유일한 예외(결정 C). 머지 · 승인처럼 GitHub에서 결정하는 동작은 운영자 전용.
- 셸 자격 변수(`TF_VAR_*` · `CLOUDFLARE_API_TOKEN`)는 셸마다 보안 입력으로 넣고 코드에 기본값을 두지 않는다.
- 세션을 닫을 때 `cloudflared access tcp`를 멈추고 `%USERPROFILE%\.cloudflared\*-token*`을 지운다(`cloudflared access logout`은 없다).
- 공개 저장소에는 식별자(KMS OCID 등)만 올린다 — PR마다 gitleaks 0, 렌더링 diff 코멘트에 Secret 값을 싣지 않는다.

### T035 — 노드 A `joshtech-api` K3s server 설치 (2026-09-04)

- **코드**: `infra/bootstrap/k3s-server.sh`(노드 A 전용·멱등, root; 입력 `K3S_TOKEN_FILE`(기본 `/etc/rancher/k3s/token`)·`NODE_PRIVATE_IP`(기본 10.0.7.78, IMDS 조회 없음)·`K3S_VERSION`(기본 `v1.36.4+k3s1`)·`TLS_SAN_HOST`(기본 `k8s.joshuatech.dev`)·`INSTALL_SCRIPT`(기본 `/tmp/install-k3s.sh`)·`INSTALL_SCRIPT_SHA256`(선택); 단계 전제 검증(host-prep 결과를 **검증만** — cgroup2fs·wireguard 모듈/modules-load·`rules.v4`의 6443/51820/10250·Asia/Seoul·ufw 비활성, 없으면 die "host-prep.sh 먼저") → 토큰 파일 검증(존재·root:root 0600·1줄·공백 없는 32자 이상·`K10` 보안 형식 거부; 내용은 읽지도 출력하지도 않는다) → `/etc/rancher/k3s/config.yaml` 렌더(`write_if_changed`, 0600, 같은 디렉터리 mktemp+mv 원자 교체; 키 7개 = `write-kubeconfig-mode "0600"`·`token-file`·`tls-san`(10.0.7.78, k8s.joshuatech.dev)·`node-label`(role=platform, svccontroller.k3s.cattle.io/enablelb=true)·`secrets-encryption: true`·`secrets-encryption-provider: secretbox`·`flannel-backend: wireguard-native`; `node-external-ip`·`disable` 없음 — K3S-D3) → 설치(운영자 검토 사본을 `env -i`로 격리 실행, `INSTALL_K3S_VERSION` + `INSTALL_K3S_EXEC=server`만, CLI 인자 0 — K3S-D1; 같은 버전+unit 있으면 skip, 다른 버전이면 die) → `systemctl enable --now k3s` 가드 → 노드 Ready 대기(최대 180 s, cordon 표기 `Ready,SchedulingDisabled` 허용) → 라벨·`secrets-encrypt status` 확인 → summary `changes this run: N`), `tests/infra/k3s-server.tests.ps1`(정적 69 단언, fail closed; 변이 19종 검출 확인), `tests/run-all.ps1` 슬롯 `k3s-server` — 커밋 `e227aa6` + 리뷰 반영 `b7d543f`(Approved, Minor 8 반영: Ready 판정 cordon 허용, install.sh 실패 die, `XSalsa20|secretbox` 매칭, 운영자 절차 3건, 토큰 유출·`set -x` 정적 단언 신설). 파드/서비스 CIDR는 K3s 기본값(10.42.0.0/16 / 10.43.0.0/16) — config.yaml에 지정하지 않으며 host-prep의 iptables 규칙과 같은 값이다.
- **사전 준비(운영자, 2026-09-04 KST)**: nsg-cluster에 운영자 /32 22/tcp 임시 규칙 1건 추가(description `T035-T039 temp ssh (remove at T039)`) → `nsg rules list length` = **2**(선언 1 + 임시 1). 사용자 결정 옵션 A에 따라 이 규칙은 **T039까지 유지**하며, 제거와 `length` = 1 증명은 T039 기록에 남긴다(`.claude/rules/infra.md` 부트스트랩 예외). **토큰**: 워크스테이션에서 .NET RNG로 64 hex 생성 → 비밀번호 관리자 보관 → 파일로만 업로드 → 노드 `/etc/rancher/k3s/token`(root:root 0600, 1줄) → 워크스테이션·노드 임시 파일 `shred -u`; 화면 출력 없음. **설치 스크립트**: get.k3s.io 사본(38 KB) sha256 `e5cc3b3d9dfc1662c2d9be6da5abc9a4cd317d6abc3a5ffc02e3dd3248207fee`, 눈 검토에서 `INSTALL_K3S_VERSION`·`HASH_URL … sha256sum-${ARCH}.txt`·`verify_binary` 확인 후 업로드 → 스크립트가 `INSTALL_SCRIPT_SHA256`과 대조해 통과.
- **실행(운영자, 사용자 재확인 2026-09-04 KST)**: **1회차 15:54:17** `changes this run: 2` — `config.yaml` 작성(0600) + k3s **v1.36.4+k3s1** 설치(server). install.sh 로그: 릴리스 해시 다운로드 → 바이너리 검증 → `/usr/local/bin/k3s` + kubectl·crictl·ctr 심볼릭 + killall/uninstall 스크립트 + `k3s.service.env` + `k3s.service` 생성·enable·start, SELinux RPM skip. 이어 `node Ready: 1 (waited ~5s)`, `labels OK: role=platform + enablelb on 1 node(s)`, `secrets-encrypt: Encryption Status: Enabled; Current Rotation Stage: start; Server Encryption Hashes: All hashes match`, `flannel-wg iface: absent`(기동 직후) → **2회차 15:54:52** **`changes this run: 0`**(config unchanged, `installer skipped`, service already enabled+active, Ready 대기 ~0s, `flannel-wg iface: present` = wireguard-native 동작 증거) = 멱등 실측 → **확인** `kubectl get nodes -L role,svccontroller.k3s.cattle.io/enablelb` → `joshtech-api Ready control-plane 3m26s v1.36.4+k3s1 platform true`; `wc -c /etc/systemd/system/k3s.service.env` → **0**(= `env -i` 격리로 `K3S_*`가 서비스 env 파일에 기록되지 않는다 — 토큰이 평문으로 남는 경로 없음) → **admin kubeconfig**: 노드에서 사본 생성 → scp → 노드 사본 `shred -u` → 워크스테이션 `$HOME\.kube\joshuatech-admin.yaml`(icacls 소유자 전용 R,W) + 비밀번호 관리자 보관; `server:`는 `https://127.0.0.1:6443` 유지(부트스트랩 창에는 SSH 로컬 포워딩 `-L 6443:127.0.0.1:6443`, T039 뒤 cloudflared가 같은 주소를 제공하므로 편집 불필요). 터미널 출력 없음, 저장소·에이전트 환경에 두지 않음(에이전트·tester는 T041의 `agent-view` 토큰 kubeconfig).
- **절차 메모**: 워크스테이션 ssh-agent 서비스가 꺼져 있어 `ssh-add -c`가 실패했고 매 ssh/scp마다 passphrase를 입력했다 — `.claude/rules/infra.md`의 "사용마다 확인" 요건을 더 강하게 충족하므로 그대로 진행했다. 노드 A의 `/usr/local/bin/kubectl`은 k3s 심볼릭이라 `kubectl`과 `sudo k3s kubectl`이 동등하다. `k3s-uninstall.sh`는 `/etc/rancher/k3s`를 통째로 지우므로(토큰·config.yaml 포함) 재부트스트랩은 토큰 배치(절차 1단계)부터 다시 한다. `node-label`은 kubelet 등록 시 1회만 적용되므로 첫 기동 전에 config.yaml이 확정돼 있어야 하고, 스크립트는 config가 바뀌어도 실행 중인 k3s를 재시작하지 않고 warn만 남긴다. `secrets-encrypt status`의 키 타입 표기는 v1.36에서 `XSalsa20-POLY1305`(= secretbox 알고리즘)다.

### T036 — 노드 B `joshtech-cache` 조인 + platform-backup 설치 (2026-09-04)

- **코드**: `infra/bootstrap/k3s-agent.sh`(노드 B 전용·멱등, root; 입력 `K3S_TOKEN_FILE`(기본 `/etc/rancher/k3s/token`)·`K3S_URL`(기본 `https://10.0.7.78:6443`)·`NODE_PRIVATE_IP`(기본 10.0.10.193)·`K3S_VERSION`(기본 `v1.36.4+k3s1`)·`INSTALL_SCRIPT`/`INSTALL_SCRIPT_SHA256`; 단계 전제 검증(host-prep 결과를 **검증만** — cgroup2fs·wireguard·`rules.v4`의 51820/udp·10250/tcp·Asia/Seoul·ufw 비활성) → 노드 A 오실행 가드(로컬 IP·`server/` 디렉터리 부재·자기 자신 URL 거부) → 서버 도달 확인(`/ping`) → 토큰 파일 검증(root:root 0600·1줄·**보안 형식 `K10<hex64>::server:` 요구**, 짧은 형식 거부; 내용 미출력) → CA 해시 대조(`/cacerts` sha256 ↔ 토큰 앞부분, 진단용 warn) → `config.yaml` 렌더(0600, 키 3개 = `server`·`token-file`·`node-label [role=data]`; 서버 전용 키 없음) → 설치(`env -i` 격리, `INSTALL_K3S_VERSION` + `INSTALL_K3S_EXEC=agent`만 — `K3S_URL`·`K3S_TOKEN`은 env로 넘기지 않는다: install.sh가 `k3s-agent.service.env`에 평문으로 기록하므로) → `systemctl enable --now k3s-agent` 가드 → 등록 로그 확인 → summary), `infra/bootstrap/platform-backup.sh` + `platform-backup.{service,timer}`(노드 A `/usr/local/bin/`, FR-047; K3s 번들 = `sqlite3 .backup` + `server/token`·`server/cred/`·`server/tls/`를 **`server/` 접두 그대로** tar(복원은 `tar -C /var/lib/rancher/k3s -xf` 한 번) → `age -r` → `k3s/k3s-<UTC ts>.tar.age`, Vault = `create token vault-backup --audience vault --duration=10m` → **`kubectl port-forward svc/vault`** 경유 로그인 → `raft snapshot save` → age → `vault/<ts>.snap.age`, 업로드는 `--auth instance_principal`만, 성공 시 컴포넌트별 textfile 지표 원자 기록, `--pre-upgrade`는 k3s 필수 + vault는 배포 탐지), `tests/infra/k3s-agent.tests.ps1`(정적 **67 단언**)·`tests/infra/platform-backup.tests.ps1`(정적 **74 단언**)·`tests/run-all.ps1` 슬롯 `k3s-agent`·`platform-backup` — 커밋 `a0f3f08` + 리뷰 반영 `2949782`(변이 24종 검출 확인; 리뷰가 찾은 핵심 결함 = `backup_* || true`가 **함수의 동적 범위 전체에서 `set -e`를 끈다**는 사실을 놓쳐 `cp`·textfile 실패가 `RESULT=OK`·exit 0으로 보고되던 경로, 그리고 `--pre-upgrade`가 vault를 무조건 강제해 **T044 이전에는 K3s 자동 업그레이드가 구조적으로 막히던** 설계 오류).
- **사전 준비(운영자, 2026-09-04 KST)**: 임시 22/tcp 규칙은 **T035에서 연 것을 그대로 사용**(새로 열지 않음; 제거와 `nsg rules list length` = 1 증명은 T039 기록). **조인 토큰**: 노드 A `/var/lib/rancher/k3s/server/token`(보안 형식)을 화면에 출력하지 않고 `install -m 600 -o ubuntu`로 사본 → scp로 워크스테이션 경유 → 노드 B `/etc/rancher/k3s/token`(root:root 0600) → 노드 A·노드 B·워크스테이션의 임시 사본 전부 `shred -u`/삭제(비밀번호 관리자에도 두지 않음 — 원본은 노드 A가 계속 보유하고 백업 번들에 포함된다). **설치 스크립트**: T035와 같은 get.k3s.io 사본(sha256 `e5cc3b3d…07fee`)을 노드 B에 업로드, 스크립트가 `INSTALL_SCRIPT_SHA256`과 대조해 통과. **age 공개키**: 워크스테이션 오프라인 보관 키쌍(`joshuatech-age.key`)의 **공개키만** `age1rphura…` → 노드 A `/etc/platform-backup/age-recipient`(root:root 0644); 개인키는 오프라인 보관 위치를 벗어나지 않았다.
- **실행(운영자, 사용자 재확인 2026-09-04 KST)**: **① 노드 B 조인 1회차 18:48:47** `changes this run: 2` — `config.yaml` 작성(0600) + k3s **v1.36.4+k3s1** agent 설치. 전제 확인 전부 통과: `host-prep state OK(cgroup2fs, wireguard, rules.v4 51820/udp·10250/tcp, Asia/Seoul, ufw inactive)`, `server reachable https://10.0.7.78:6443 (ping=pong)`, `token file OK(secure format)`, **`CA hash OK: 토큰의 CA 해시가 /cacerts 와 일치(67859a9a1a6a…)`**(= 리뷰 Minor 7로 넣은 대조가 실제로 동작), install script sha256 대조 통과. install.sh가 `k3s-agent.service.env`·`k3s-agent.service` 생성·enable·start → `registration: confirmed in journal (waited ~0s)`, `flannel-wg iface: present` → **2회차 18:51:15** **`changes this run: 0`**(config unchanged, `installer skipped`, service enabled+active) = 멱등 실측. 단 이 2회차는 `WARN: 90s 안에 등록 로그를 찾지 못했다` + summary `registration=unconfirmed`를 냈다 — 리뷰 Minor 8로 넣은 `--since <실행 시작>` 필터 때문이며(이미 조인된 노드는 재실행에서 새 등록 로그를 남기지 않는다) **재실행의 `unconfirmed`는 정상이다. 조인 판정의 권위는 운영자의 `kubectl get nodes`다.** **② 확인**: `kubectl get nodes -o wide -L role` → `joshtech-api Ready control-plane 177m v1.36.4+k3s1 10.0.7.78 role=platform` + `joshtech-cache Ready <none> 3m25s v1.36.4+k3s1 10.0.10.193 role=data` = **2 Ready**, containerd `2.3.4-k3s1.36`. 이때 노드 A 커널이 **6.17.0-1020-oracle**로 표시(T035 기록은 1018, 노드 B는 1018) — 그 사이 재부팅이 있었던 것으로 보이나 **원인 미확인**(사실만 기록). **③ platform-backup 설치**: `/usr/local/bin/platform-backup.sh`(0755) + `/etc/systemd/system/platform-backup.{service,timer}`(0644) → `daemon-reload` → `enable --now platform-backup.timer`(symlink 생성). T044 이전이므로 `/etc/platform-backup/env`에 `BACKUP_COMPONENTS=k3s`. **④ 수동 2회 09:53:38Z·09:54:06Z** 둘 다 **exit 0**, 오브젝트 `k3s/k3s-<ts>.tar.age` **각 12,219,496 bytes**(두 번 모두 같은 크기), textfile `/var/lib/node_exporter/textfile_collector/platform_backup_k3s.prom`에 `platform_backup_last_success_timestamp{component="k3s"} 1788515651`; 로그에는 `recipient=age1rphura…`(절단)·`workdir=/var/tmp/platform-backup.XXXX`·`secrets: none printed`만 남고 비밀 출력 없음 = 멱등(재실행이 오브젝트를 하나 더 만들 뿐) 실측. **⑤ 타이머·버킷 확인**: `systemctl list-timers` → 다음 실행 **`Sat 2026-09-05 02:30:00 KST`**(7h left); `systemd-analyze calendar '*-*-* 02:30:00 Asia/Seoul'` → 정규화 성공(UTC 17:30) = OnCalendar의 시간대 접미사가 실제로 해석된다; svc-verify 세션 재발급 후 `oci --profile svc-verify --auth security_token os object list --bucket-name joshuatech-backup-platform --prefix k3s/` → **오브젝트 2개**(이름·크기 위와 동일).
- **절차 메모**: **재실행 시 `registration=unconfirmed`는 오해를 부르므로** 별도 커밋에서 판정을 "이번 실행 / 이번 부팅 / 없음" 3단계로 구분하도록 고쳤다(아래 T036 후속 커밋). Vault 백업은 T044(Vault 배포) 뒤 `/etc/platform-backup/env`를 삭제하면 기본값 `k3s,vault`로 활성화된다 — 그 전까지 `--pre-upgrade`는 vault Service를 탐지하지 못해 WARN 후 k3s만 백업한다(게이트는 유지: vault가 있는데 실패하면 exit 1). **`--pre-upgrade` 리허설은 아직 하지 않았다**(T037 SUC 도입 전). 노드 B에는 kubectl이 없으므로 조인 확인은 항상 워크스테이션 admin kubeconfig로 한다. 복원 가능성 검증(`.age` 내려받아 `age -d` → `sqlite3 'PRAGMA integrity_check'`)은 T048 몫이며 이 시점에는 수행하지 않았다.

### T038 — Traefik `HelmChartConfig` 적용 (2026-09-04)

- **코드**: `infra/bootstrap/traefik-config.yaml`(노드 A `/var/lib/rancher/k3s/server/manifests/traefik-config.yaml` — `HelmChartConfig{name: traefik, ns: kube-system}` 하나가 번들 Traefik 설정의 정본; chart **40.1.x 키**로 `nodeSelector role=platform`, `logs.general.format json` + `logs.access.enabled/format json`·`filters.statuscodes "400-599"`·`fields.headers.defaultmode drop` + `names`에 `CF-Connecting-IP`·`CF-Ray`·`User-Agent` `keep`, `tracing.otlp.grpc`(`k8s-monitoring-alloy-metrics.monitoring.svc:4317`, insecure)·`sampleRate 0.1`, `ports.web.http.redirections.entryPoint`(websecure·https·permanent), `ports.websecure.forwardedHeaders.trustedIPs` = Cloudflare IPv4 15개(`data.cloudflare_ip_ranges`의 리터럴 사본 — NSG 443 규칙과 같은 목록, 파드 CIDR은 넣지 않는다), `tlsOptions.default.minVersion VersionTLS12`, `ingressRoute.dashboard`(``Host(`traefik.joshuatech.dev`)``, entryPoint websecure)), `tests/infra/traefik-config.tests.ps1`(정적 **68 단언**, fail closed; 변이 20종 검출 확인), `tests/run-all.ps1` 슬롯 `traefik-config` — 커밋 `9669cce` + 리뷰 반영 `31e3f94`. 리뷰가 막은 핵심 결함: `clientAuth`(T043 Secret 선행)·`sniStrict`(T042 동적 인증서 선행)를 지금 넣으면 CA 없는 TLSOption 이 등록되어 **websecure 핸드셰이크가 전면 실패**하고, K3s 는 manifests 파일을 지워도 이미 적용한 객체를 지우지 않으므로 **롤백이 롤백되지 않는다**(두 값의 목표 상태와 순서 `T042 → T043 → TLSOption 완성`은 파일 헤더에 조각으로 보존).
- **실행(운영자, 2026-09-04 KST)**: scp → `sudo install -m 644 -o root -g root /home/ubuntu/traefik-config.yaml /var/lib/rancher/k3s/server/manifests/traefik-config.yaml` → K3s deploy 컨트롤러가 helm-install-traefik Job 재실행(`Already installed traefik` → mapkubeapis 통과 → `helm upgrade … --values values-0-000-HelmChart-ValuesContent.yaml --values values-1-000-HelmChartConfig-ValuesContent.yaml`, chart `traefik-40.1.4+up40.1.0`, `--server-side=auto --force-conflicts=true`) → `kubectl -n kube-system rollout status deploy/traefik` → **`successfully rolled out`**.
- **확인**: ① **파드** — 첫 조회는 확인 시점이 helm upgrade 보다 빨라 옛 파드(AGE 3h3m)가 보였고, 재확인에서 **`traefik-84ff6ff49d-tk8c2` Running · RESTARTS 0 · AGE 5m46s · 노드 `joshtech-api`(role=platform) · IP 10.42.0.14**. ② **값 반영**(deploy args grep) — `--tracing.sampleRate=0.1`, `--tracing.otlp=true`, `--tracing.otlp.grpc=true`, `--tracing.otlp.grpc.endpoint=k8s-monitoring-alloy-metrics.monitoring.svc:4317`, `--tracing.otlp.grpc.insecure=true`, `--entryPoints.web.http.redirections.entryPoint.to=:443`·`.scheme=https`·`.permanent=true`, `--entryPoints.websecure.forwardedHeaders.trustedIPs=173.245.48.0/20…`, `--accesslog=true`·`.format=json`·`.filters.statuscodes=400-599`·`.fields.defaultmode=keep`·`.fields.headers.defaultmode=drop`·`.fields.headers.names.CF-Connecting-IP=keep`·`.CF-Ray=keep`·`.User-Agent=keep` — **40.1.x 철자가 그대로 인자로 나왔다** = upstream 41.x 키 함정도, HelmChart `spec.set` 우선으로 인한 무시도 없었다는 실증. ③ **IngressRoute** `traefik-dashboard`(kube-system) 생성 `2026-09-04T09:58:33Z`, `entryPoints [websecure]`, ``match Host(`traefik.joshuatech.dev`)``, service `api@internal`(TraefikService). ④ **443** — 워크스테이션에서 공인 IP(144.24.85.118)로 건 `curl --resolve …`는 **`000`**: NSG 가 443 을 Cloudflare IPv4 대역에만 열어 둔 결과이며 **오리진 직접 접근이 차단된다는 증거**(정상). 노드 안에서 사설 IP 로 건 `curl -sk --resolve traefik.joshuatech.dev:443:10.0.7.78 https://traefik.joshuatech.dev`는 **`http=302`** = 핸드셰이크 성공 + 대시보드 라우터 응답. ⑤ 최근 10분 Traefik 로그에 `error|invalid|fail` **0줄** — `clientAuth`·`sniStrict`를 뺀 결정이 유효함을 실증.
- **절차 메모**: 파일 헤더의 확인 명령 3건을 이번 실측으로 정정했다(커밋 `81acfb2`): 워크스테이션 `--resolve <공인 IP>`는 구조적으로 항상 `000`이므로 **노드 안 사설 IP(10.0.7.78)** 요청으로 바꿨고(워크스테이션의 `000`은 NSG 정상 동작의 증거라는 문장을 함께 남겼다), `logs --tail=200`은 옛 로그를 보여 무의미했으므로 `--since=10m`으로, `rollout status`가 helm upgrade 보다 먼저 지날 수 있으므로 **파드 AGE·RESTARTS 로 새 파드인지 재확인**하라는 주의를 넣었다. 이 창에서 운영자가 **16:24 에 노드 A 를 직접 재부팅**했고(커널 6.17.0-1018 → 1020 — T036 기록의 "원인 미확인" 커널 표시 변화는 이 재부팅으로 설명된다), 재부팅 뒤 K3s·Traefik 이 사람 개입 없이 복구됐다 = **T048 재부팅 리허설의 사전 증거**(단 Vault 자동 봉인 해제는 T044 뒤 별도 확인). klipper-lb 소스 IP 실측(`research.md:1192`)은 액세스 로그가 4xx/5xx 만 남기므로 302 로는 관측되지 않아 **미해소로 남는다** — 4xx 를 유발해(`curl … https://traefik.joshuatech.dev/__probe-404`) 액세스 로그 한 줄의 `ClientHost` 와 `request_CF-Connecting-IP` 를 비교해야 한다.

### T039 — cloudflared 터널 커넥터 + 접속 전환 + 임시 22 규칙 제거 (2026-09-07)

- **코드**: platform-gitops PR #3 → `571aecb`(`platform/cloudflared/` — Deployment 2 replica·required anti-affinity·restricted securityContext·`cloudflare/cloudflared:2026.8.3@sha256:51c9cefc…`·`TUNNEL_TOKEN` secretKeyRef + 운영자 절차 README ①~⑨; ns·Application·Secret은 이 디렉터리가 만들지 않는다). 모노레포 `23f307c`(`infra/cloudflare/tunnel.tf` — `k8s` ingress origin을 `tcp://kubernetes.default.svc.cluster.local:443`으로 정정: Service `kubernetes`는 port 443 → targetPort 6443이고 cloudflared tcp origin은 주어진 포트로 그대로 dial한다; 하네스 `tunnel-1`·`tunnel-2` 신설, 변이 3종 검출), `d8f4055`(`operator_email` 변수 기본값 제거), `629783e`(Access 이메일 예외 결정 B 문서화), `a17f4d6`(하네스 자격 예외 결정 C, `.claude/rules/infra.md`).
- **Cloudflare 스택 apply 경위(사고 포함, 운영자, 2026-09-07 KST)**: 새 셸에 `TF_VAR_*`가 없어 첫 plan이 변수 프롬프트에서 멈춘 것을 "행(hang)"으로 오인. 변수 설정 후 apply가 **3 changed** — 기대한 터널 config `ingress[2].service` 6443→443 **1건 외에** Access 정책 `admin_github`·`admin_github_ssh`의 include 이메일이 `joshua92y@gmail.com` → 코드 기본값 `egenauto.dev@gmail.com`으로 **회전**(`TF_VAR_operator_email` 누락) = plan 게이트(1 change 기대)를 넘긴 운영 실수. 이어 `contact@joshuatech.dev`로 재적용(2 changed, 오조작) → 0/0/0 → **`joshua92y@gmail.com`(GitHub 기본 이메일)으로 원복 2 changed**(02:58Z 이후). **최종 라이브 = joshua92y@gmail.com**. 사용자 결정: 대표 메일은 `contact@joshuatech.dev`로 통일(수신 확인 — Email Routing 활성, `contact@`·`admin@` → joshua92y@gmail.com 규칙)하되 **Access include만 GitHub 기본 이메일로 예외(결정 B)**; 변수 기본값 제거(`d8f4055`)로 같은 회전의 재발을 차단했다.
- **실행(운영자, 2026-09-07 KST)**: **①** ns `cloudflared` 생성 + PSA `enforce/warn/audit=restricted`(라벨 확인 출력이 계약 값과 일치). **②** Secret `cloudflared-tunnel`/키 `TUNNEL_TOKEN` — SecureString → base64 → `kubectl apply --server-side --field-manager=operator-bootstrap -f -`(임시 파일 없음), 확인은 키 이름만 출력. 첫 시도는 SSH `-L 6443` 포워딩 창이 없어 전부 connection refused(적용 0) → 포워딩을 새 창에서 띄우고 `Test-NetConnection` True 확인 후 재실행(새 창이라 kubeconfig 변수 `$KC` 재정의 필요). **③** `kubectl apply -k platform/cloudflared` → rollout 성공 — 파드 `cloudflared-5665b8ccd5-rs8j5`(joshtech-api, 10.42.0.15)·`cloudflared-5665b8ccd5-vffcp`(joshtech-cache, 10.42.1.3) = 노드당 1개, 각각 QUIC 연결 **4개 등록**(엣지 icn01/05/06, 03:24:42–45Z), 오류 0. **⑥(결정 변경)**: 워크스테이션 cloudflared는 **설치된 2026.8.3(MSI, `C:\Program Files (x86)\cloudflared`) 유지** — 2026.5.1 핀은 서비스 토큰(비대화형, tester) 회귀 대응이라 운영자 대화형 로그인에는 불필요; 서비스 토큰이 2026.8.3에서 동작하는지 **T041/T049에서 실측(VD)** 뒤 핀 유지/폐기를 결정한다(2026.5.1 릴리스 자산에는 체크섬 파일이 없음 — exe 54,110,064 B). **⑤a** `~/.ssh/config`에 `Host ssh-a ssh-b`(`ProxyCommand cloudflared access ssh --hostname %h`, 키 `joshuatech-ops`, `IdentitiesOnly yes`). 첫 로그인은 Access "Authentication error — Failed to fetch user/group information", Zero Trust IdP 테스트 → `GET https://api.github.com/user/emails returned 403`. 진단: Client ID `Iv23li…`는 **GitHub App** 형식 → 계정 권한(Email addresses: Read)이 없으면 `/user/emails`가 403. 조치: **GitHub App `joshuatech-cf-access`의 Account permissions에 "Email addresses: Read-only" 추가**(= 앱은 OAuth App이 아니라 GitHub App으로 확정; §1 T011 기록 정정) → `ssh ssh-b hostname` → `joshtech-cache`(호스트 키 지문이 known_hosts의 129.154.62.250 항목과 일치), `ssh ssh-a hostname` → `joshtech-api`. **⑤b** SSH 포워딩 창 종료 → `cloudflared access tcp --hostname k8s.joshuatech.dev --url 127.0.0.1:6443` → 6443 리스너 소유 프로세스 = `cloudflared`(PID 34836) 확인 → `kubectl get nodes` **2 Ready**(터널 `k8s` 오리진 :443 정정의 첫 end-to-end 실증). **⑧** 임시 규칙 id `DE6EE3`(description `T035-T039 temp ssh (remove at T039)`)를 인라인 JSON(`--security-rule-ids "[\"DE6EE3…\"]"`)으로 제거 → `nsg rules list length` = **1**(선언된 자기참조 규칙만) → 제거 뒤 `ssh ssh-a uptime`(up 2 days 20:45)·`kubectl get nodes` 정상. **부트스트랩 SSH 예외 창 종료**(`.claude/rules/infra.md`: 이후 SSH는 터널로만).
- **확인**: 커넥터 2/2(노드 A·B 각 1, QUIC 4연결씩) · 터널 경유 SSH `ssh-a`/`ssh-b` 로그인 · 터널 경유 K8s API(`k8s`, origin 443) `kubectl get nodes` 2 Ready · `nsg rules list length` = 1 · Access GitHub IdP 첫 검증 통과. ns 라벨·Deployment는 T041에서 Argo CD가 SSA로 인수한다(README ④의 managedFields 판정).
- **절차 메모**: ⑦ 세션 종료 시 `cloudflared access tcp` 프로세스 종료 + `%USERPROFILE%\.cloudflared\`의 `*-token`·`*-org-token` 캐시 삭제(`cloudflared access logout` 하위 명령은 존재하지 않음 — 2026-09-07 T040 리뷰에서 발견, 규칙 infra.md 정정). OCI CLI가 파일 권한 경고를 매번 찍는다(Windows ACL·내장 PowerShell의 Get-Acl 모듈 로드 실패) — `oci setup repair-file-permissions` 또는 `OCI_CLI_SUPPRESS_FILE_PERMISSIONS_WARNING=True`(무해). 이번 apply 사고의 교훈: plan 출력의 change 수가 기대와 다르면(1 기대 → 3) apply 전에 멈춘다 — `TF_VAR_*`는 새 셸마다 다시 설정하고, 자격이 필요한 변수에 코드 기본값을 두지 않는다.

### T040 — Argo CD v3.5.2 bootstrap + root Application (2026-09-07)

- **코드**: platform-gitops PR #5 → `9727269`(`bootstrap/argocd/` — 업스트림 `install.yaml`을 커밋 SHA `e258ee23c3e52266d407572f4bcdfe7d9ed36cb5`(v3.5.2)로 핀한 kustomize 베이스 + 패치: dex 6·applicationset 8·**업스트림 NetworkPolicy 5장** `$patch: delete`(계약 `network-policy.md` 정책과의 합집합 방지 — argocd ns가 필요로 하는 행은 계약에 전부 있음), 이미지 digest 2개, requests ≈608Mi + `GOMEMLIMIT`, `argocd-cmd-params-cm`(`server.insecure`·`controller.diff.server.side`·processors 10/5·parallelism 5/2), `argocd-cm`(`timeout.reconciliation 180s`·annotation 추적·Application 헬스 Lua); `bootstrap/root-app.yaml` — Application `root` → `clusters/oci-k3s/apps`, project `default`는 T041 AppProject 이관 전 임시값, `Prune=confirm`·`Delete=confirm`; 운영자 절차 README ①–⑦). 리뷰: Workflow 다차원 리뷰 2회, critic Approved(`915373e`) + 마이너 3건(`e316b37`).
- **실행(운영자, 2026-09-07 KST, admin kubeconfig · `cloudflared access tcp` 6443 리스너 경유)**: **①** ns `argocd` 생성 + PSA `enforce/warn/audit=restricted`(라벨 확인 출력이 계약 값과 일치). **②** 렌더 사전 확인 `kind:` **40** · dex/applicationset 객체 이름 **0** · `kind: NetworkPolicy` **0** → `kubectl apply --server-side --force-conflicts -k` **40 serverside-applied**(CRD 3·SA 5·Role/ClusterRole 6·Binding 6·ConfigMap 7·Secret 2·Service 6·Deployment 4·StatefulSet 1). **③** 롤아웃 5/5 성공(≈70 s) · `get deploy,statefulset` 정확히 5개 · 파드 5개 Running · `FailedCreate` 이벤트 0(PSA restricted 통과) · 컨테이너·initContainer 이미지 참조 중 `@sha256` 아닌 것 **0** · controller `256Mi/1Gi` + `GOMEMLIMIT=900MiB` · cmd-params 6키 반영. **④** `argocd-initial-admin-secret`의 password를 PowerShell에서 base64 → `Set-Clipboard`로만 꺼내 비밀번호 관리자에 저장(화면·로그 출력 없음). **⑤** `root-app.yaml` 적용 → 20 s 뒤 `root Synced Healthy`, conditions 비어 있음(`clusters/oci-k3s/apps/`에 매니페스트 0 = 저장소 도달 + 조정 루프 증명). **⑥(사고 포함)** `argocd-initial-admin-secret`을 **로그인 확인 전에** 삭제했고(NotFound 확인) 클립보드 값이 비밀번호 관리자에 저장되지 않아 admin 비밀번호를 잃음 → 2026-09-08 운영자가 **bcrypt 해시를 재생성해 `argocd-secret`의 `admin.password`를 교체**하는 방식으로 재설정(`argocd-initial-admin-secret`은 평문 사본일 뿐이고 실제 검증 값은 `argocd-secret`에 있으므로 삭제해도 복구 가능 — 정확한 명령·`admin.passwordMtime` 처리는 T114 break-glass 런북에 고정한다) → `port-forward svc/argocd-server 8080:80` → http://localhost:8080 admin 로그인 **확인**. 교훈: initial-admin-secret 삭제는 (a) 비밀번호 관리자 항목 확인 + (b) 실제 로그인 성공 **둘 다** 뒤에만 — 절차 상대가 "삭제"를 같은 블록에 넣지 않는다(README ④ 문면은 이미 그 순서).
- **확인·기록**: 노드 배치 — **파드 5개 전부 노드 B(`joshtech-cache`, 10.42.1.4–8)**. plan A14는 Argo CD 0.6 GiB를 노드 A(`role=platform`) 예산에 두지만 T040 task 문면에 nodeSelector가 없어 두지 않았다 → **T041/T046에서 `nodeSelector: {role: platform}` 패치 결정**(README 인계 항목). `kubectl apply -f root-app.yaml`의 K8s 1.36 경고 "metadata.finalizers … prefer a domain-qualified finalizer name including a path (/)"는 Argo 표준 finalizer `resources-finalizer.argocd.argoproj.io`에 대한 업스트림 경고라 무해. T041 `default-deny` 적용 전까지 argocd ns는 NetworkPolicy 0(다른 ns와 같은 과도기). 접근은 T043(Ingress `argo.joshuatech.dev` + Access) 전까지 port-forward만.
- **절차 메모**: `--server-side`는 필수(ApplicationSet CRD가 client-side `last-applied` 어노테이션 한계 262144 B 초과)이고 재실행은 SSA라 멱등. 되돌리기는 README ⑦ 순서(root delete → 승인 어노테이션 → `delete -k` → ns) — `kubectl delete -k`는 CRD까지 지우므로 T041 뒤에는 절대 쓰지 않는다. converge 인계: notifications-controller metrics **9001**이 계약 매트릭스에 없음(스크레이프 대상이면 T098에서 행 추가).

### T037 — system-upgrade-controller v0.20.1 + Plan k3s-server·k3s-agent (2026-09-07, 적용은 T041 첫 sync)

- **코드**: platform-gitops PR #6 → `594bbbd`(`platform/system-upgrade/` — SUC v0.20.1 CRD + 컨트롤러 업스트림 매니페스트 + `controller-patch.yaml`(restricted securityContext·requests 30Mi·`node.kubernetes.io/unschedulable` toleration을 포함한 6종 **전체 재기재** — PodSpec `tolerations`는 atomic 리스트라 strategic merge가 통째로 대체한다, kustomize v5.8.1 실측); Plan `k3s-server`(노드 A, `prepare` = `chroot /host /usr/local/bin/platform-backup.sh --pre-upgrade`가 성공해야 upgrade 컨테이너가 돈다, cordon, `jobActiveDeadlineSecs` 1800) · `k3s-agent`(노드 B, server 완료 대기 3600); 채널 `https://update.k3s.io/v1-release/channels/v1.36`, window 일요일 03:00–05:00 `Asia/Seoul`(T098 Grafana mute와 같은 창), concurrency 1; 이미지는 태그·digest 없는 `rancher/k3s-upgrade`(SUC가 채널 버전을 태그로 붙이므로 digest를 두면 채널이 무력화 — validate 4b WARN 4줄 허용, `renovate.json` packageRule `pinDigests: false`로 digest 핀 PR 차단). ns `system-upgrade`(PSA `privileged`)와 정책은 **T041 `platform/policies/`가 선언**한다. 모노레포: 런북 §6 업그레이드 창(c6ed225·1dabb52·724f36c).
- **리뷰**: Workflow 다차원 리뷰 26 에이전트(4 차원 → 적대적 검증 → critic) — 17건 중 확정 7(major 2)·반박 10, critic **Approved**. 확정 major는 **JobFailed 뒤 `status.applying`이 비워지지 않아 window 검사가 건너뛰어진다**는 소스 사실(SUC `handle_upgrade.go:158-167`은 `len(Applying)==0 && !window.Contains(now)`일 때만 대기; `handle_batch.go:86-101`의 실패 경로는 Applying을 건드리지 않는다) — 문서가 말하던 "재트리거 → 다음 창"은 **Complete(applying 빈) Plan에만** 맞고, 실패 Plan은 어떤 갱신(재트리거 PR 머지·채널 새 패치 해석·spec 수정)에도 창 밖에서 즉시 실행된다. 반영: 실패 시 첫 조치 = 노드 라벨 `plan.upgrade.cattle.io/<plan>=disabled`(선택 노드 0 → applying 비움 → Complete → 창 게이트 복원), 원인 수정 뒤 창 안/직전에 라벨 제거. 마이너 8건 반영(`59b66ff` + 모노레포 `724f36c`): 채널 Plan에서 `-o wide`의 VERSION 열은 `.spec.version`이라 **항상 비어 있고** 해석 버전은 `.status.latestVersion`에만 있다(확인 명령 교체), `latestVersion`은 munge 결과 `v1.36.N-k3s1`이고 노드는 `+k3s1`(같은 버전), 창 안에 채널이 새 패치를 해석하면 **진행 중 Job도 삭제**된다(`handle_batch.go:62-66`, 바이너리 복사 중이면 손상 가능 — 수용 위험), 비상 정지는 **라벨보다 `-c upgrade` 로그 확인이 먼저**(disabled로 applying이 비면 SUC가 진행 중 Job을 스스로 삭제 — `handle_batch.go:145-149`)이고 사후 `k3s -v`·릴리스 `sha256sum-arm64.txt` 대조.
- **검증(라이브 없음)**: `kustomize build platform/system-upgrade` exit 0(12문서)·`kubeconform` 통과·`bash tests/validate.sh` 신규 FAIL 0(베이스라인 83 = `platform/policies` 미존재분, T041이 채운다)·WARN 4(4b Plan 이미지 예외). **적용은 T041 첫 sync에서 Argo CD가** 한다(ns·PSA·정책이 같은 sync에 있거나 먼저 적용돼야 한다).
- **첫 창 예상·VD**: 채널 `v1.36`의 현재 해석값 v1.36.4+k3s1 = 클러스터 버전이라 **첫 일요일 창은 리허설**(백업 → cordon → `Binary already been replaced` exit 0 → uncordon → 해시 라벨). VD 실측 항목: (a) 실패 뒤 재트리거가 창 밖 즉시 실행되는지, (b) prepare `privileged: true` 없이(chroot만) 성공하면 제거, (c) 비상 정지 순서, (d) Renovate 제외 규칙 dry-run(T116). converge 인계: `contracts/network-policy.md:139` 보완 통제 "이미지 digest 핀"은 채널 Plan과 양립 불가(task 문면 우선) → 문구 정정, `gitops-repo.md` 삭제 보호 목록에 SUC CRD 추가.

### T035/T036 후속 — 파드 DNS 업스트림 전환(`resolv-conf` → 공개 리졸버) (2026-09-08, T041 PR-B2 **선행 게이트**)

- **왜(실측, 운영자 2026-09-08 · 노드 A)**: `/etc/resolv.conf`는 systemd-resolved 스텁(`nameserver 127.0.0.53`)이고, `/run/systemd/resolve/resolv.conf`와 `resolvectl status`의 **유일한 업스트림은 OCI VCN 리졸버 = IMDS와 같은 링크로컬 주소**다. CoreDNS 컨테이너가 실제로 마운트하는 파일(`crictl inspect`로 특정한 `/var/lib/rancher/k3s/agent/containerd/io.containerd.grpc.v1.cri/sandboxes/<id>/resolv.conf`)도 `search joshtech.oraclevcn.com` + 같은 링크로컬 주소였고, `/var/lib/rancher/k3s/agent/etc/resolv.conf`는 **없었다**. K3s 소스가 그대로 설명한다 — `pkg/agent/config/config.go`의 `locateOrGenerateResolvConf`는 `/etc/resolv.conf` → `/run/systemd/resolve/resolv.conf` 순서로 첫 "유효" 파일을 kubelet에 넘기고(둘 다 무효일 때만 `<data-dir>/agent/etc/resolv.conf`를 생성한다), `isValidNameserver`는 전역 유니캐스트가 아니어도 **IMDS 주소만은 예외로 통과**시킨다(주석: 일부 클라우드가 사설 DNS를 위해 그 주소로 포워딩하도록 요구한다). 그래서 스텁은 걸러지고 VCN 리졸버가 파드 업스트림이 되며 대체 파일도 만들어지지 않는다. CoreDNS Corefile은 `forward . /etc/resolv.conf`이므로 그 주소가 곧 클러스터의 외부 해석 경로다.
- **문제**: T041이 배포할 계약 정책 `kube-system/deny-imds`(`contracts/network-policy.md`)는 egress `ipBlock 0.0.0.0/0 except [IMDS/32]`를 **`ports` 없이** 허용하는 규칙이고, `kube-system`에는 default-deny가 없다. 이 정책이 CoreDNS를 선택하는 순간 egress가 그 규칙으로 제한되어 **클러스터 전체의 외부 이름 해석이 끊긴다**(Argo repo-server의 github.com, cert-manager ACME, vault OCI KMS, cloudflared 엣지 재해석 = 유일한 접근 경로).
- **결정 B(사용자, 2026-09-08)**: 계약·정책을 고치지 않고 **노드가 파드에 물려주는 resolv.conf만 공개 리졸버로 바꾼다**. 업스트림이 더는 IMDS 주소가 아니므로 `deny-imds`가 **이미 허용하는** `0.0.0.0/0 except IMDS` 안에 들어간다 = **계약 매트릭스 변경 0**. 보강 근거 둘: 매트릭스에 `cert-manager → 1.1.1.1:53` 행이 이미 있어 공개 리졸버가 새 의존이 아니고, `ports` + `except` 4개를 요구하는 "외부 egress 규칙 형식"은 default-deny가 있는 13 ns에만 적용된다(`kube-system`은 그 밖). 노드 자신의 DNS(systemd-resolved → VCN)는 **그대로 둔다** — apt·oci-cli·ssh 영향 없음.
- **코드**: `infra/bootstrap/k3s-server.sh`·`k3s-agent.sh` — (a) `/etc/rancher/k3s/resolv.conf` 렌더(`write_if_changed`, **0644 root:root**, 주석 + `nameserver` 줄만; `search`·`options`는 두지 않는다 — 파드는 클러스터 안에서 서비스 DNS, 밖에서 공개 FQDN만 쓰고 노드 사이 통신은 사설 IP로 지정하므로 `oraclevcn.com` 이름이 필요 없다), (b) `config.yaml`에 `resolv-conf: /etc/rancher/k3s/resolv.conf` 키 추가, (c) 입력 `K3S_RESOLV_NAMESERVERS`(기본 `1.1.1.1 8.8.8.8`) — preflight가 목록을 검사해 루프백·링크로컬(169.254/16)·사설(10/8·172.16/12·192.168/16)·멀티캐스트면 die. `resolv-conf`는 **server·agent 양쪽**의 유효한 `config.yaml` 키다(k3s v1.36.4+k3s1 `pkg/cli/cmds/agent.go` 197–202 `ResolvConfFlag` 정의 + 322행 agent 명령, `pkg/cli/cmds/server.go` 606행 `ServerFlags`; `docs.k3s.io/cli/server`·`docs.k3s.io/cli/agent`의 CLI help `--resolv-conf value (agent/networking) Kubelet resolv.conf file [$K3S_RESOLV_CONF]`; 키 ↔ 플래그 매핑은 `docs.k3s.io/installation/configuration`의 "In general, CLI arguments map to their respective YAML key" + `pkg/configfilearg/parser.go`의 `readConfigFile`(키를 `--키=값`으로) · `stripInvalidFlags`(그 명령의 유효 플래그만 통과)). 플래그가 지정되면 위 탐색·검증을 건너뛰고 이 파일이 그대로 kubelet `resolvConf`가 된다(`pkg/daemons/agent/agent.go` 243–244). 테스트: `tests/infra/k3s-server.tests.ps1` **69 → 78 단언**, `tests/infra/k3s-agent.tests.ps1` **67 → 76 단언**(신규 `dns-1`~`dns-8` + 키 집합·main 순서 갱신; 변이 12종 × 2 스크립트 전부 검출). 코드·테스트·이 절은 한 커밋이며 라이브 실행은 **없었다**(아래는 운영자 절차).
- **사전 확인(두 노드 각각 — 통과해야 적용한다)**: `ssh ssh-a "dig +short @1.1.1.1 github.com"`(노드 B는 `ssh-b`). `dig`이 없으면 도달성만: `ssh ssh-a "timeout 3 bash -c '</dev/tcp/1.1.1.1/53' && echo reachable"`. 실패하면 NSG·라우팅부터 본다 — `host-prep.sh`는 INPUT·FORWARD만 다루고 OUTPUT은 손대지 않으므로 노드 egress는 호스트 방화벽 문제가 아니다.
- **적용(노드 A → 노드 B 순서, 각 노드에서)**: 스크립트가 정본이므로 **갱신된 스크립트를 다시 돌린다**(멱등):
  1. 업로드 — `scp infra/bootstrap/k3s-server.sh ssh-a:/tmp/k3s-server.sh`(노드 B는 `k3s-agent.sh` → `ssh-b`). 사용자·키·`ProxyCommand`는 T039 ⑤a에서 만든 `~/.ssh/config`의 `Host ssh-a ssh-b` 항목이 준다 — T039 이후 접속 경로는 터널뿐이다.
  2. 실행 — `ssh ssh-a "sudo bash /tmp/k3s-server.sh"` → 기대 `changes this run: 2`(`wrote /etc/rancher/k3s/resolv.conf`, `wrote /etc/rancher/k3s/config.yaml`) + `WARN … 실행 중인 k3s 는 건드리지 않는다`. 같은 명령을 한 번 더 돌려 **`changes this run: 0`**(멱등)을 확인한다. 노드 B는 `sudo bash /tmp/k3s-agent.sh`(같은 기대값).
     - 스크립트 preflight가 막히면(예: 토큰 파일이 그 사이 사라졌다) 같은 결과를 손으로 만들 수 있다: `printf 'nameserver 1.1.1.1\nnameserver 8.8.8.8\n' | sudo tee /etc/rancher/k3s/resolv.conf >/dev/null && sudo chmod 644 /etc/rancher/k3s/resolv.conf && sudo chown root:root /etc/rancher/k3s/resolv.conf` + `printf 'resolv-conf: /etc/rancher/k3s/resolv.conf\n' | sudo tee -a /etc/rancher/k3s/config.yaml >/dev/null`. 다음 스크립트 실행이 두 파일을 정본 내용으로 되돌린다(주석 줄까지).
  3. 재시작 — 노드 A `ssh ssh-a "sudo systemctl restart k3s"`, 노드 B `ssh ssh-b "sudo systemctl restart k3s-agent"`. **파드는 죽지 않는다**: unit이 `KillMode=process`(+`Delegate=yes`, `Restart=always`, `RestartSec=5s` — install.sh의 unit 템플릿)라 systemd가 주 프로세스만 죽이고, K3s 문서도 "To allow high availability during upgrades, the K3s containers continue running when the K3s service is stopped"라고 못박는다(`docs.k3s.io/upgrades/killall`; 컨테이너까지 세우는 것은 `k3s-killall.sh`의 몫이다). 다만 **노드 A 재시작 동안 API 서버가 수십 초 끊긴다** — 그 사이 `kubectl`이 실패하고 `cloudflared access tcp` 리스너를 다시 띄워야 할 수 있다. 복귀 확인: `kubectl get nodes` → **2 Ready**.
  4. 노드별 반영 확인 — `ssh ssh-a "sudo grep -i resolvconf /var/lib/rancher/k3s/agent/etc/kubelet.conf.d/00-k3s-defaults.conf"`(k3s가 kubelet 기본 설정을 쓰는 파일; 새 경로가 보여야 한다 — 라이브 미검증 VD).
- **CoreDNS 반영(두 노드 모두 적용·재시작한 뒤 한 번)**: `kubectl -n kube-system rollout restart deploy/coredns` → `kubectl -n kube-system rollout status deploy/coredns`. **파드를 재생성해야만** 새 업스트림을 받는다 — sandbox resolv.conf는 생성 시점에 정해지고 CoreDNS는 `dnsPolicy: Default`이기 때문이다(k3s `manifests/coredns.yaml` 182행). replicas는 1이고 `maxSurge`가 있어 보통 새 파드가 먼저 뜨지만, topologySpread(`maxSkew 1`, `DoNotSchedule`) 때문에 **다른 노드에 뜬다** — 두 노드를 모두 먼저 적용해야 하는 이유다.
  - sandbox 확인: `kubectl -n kube-system get pod -l k8s-app=kube-dns -o wide`로 새 파드의 노드를 확인한 뒤 그 노드에서 `sudo crictl pods --name coredns -q` → `sudo crictl inspectp <id> | grep -i resolv` → 나온 경로(`/var/lib/rancher/k3s/agent/containerd/io.containerd.grpc.v1.cri/sandboxes/<id>/resolv.conf`)를 `sudo cat` → **`nameserver 1.1.1.1`·`nameserver 8.8.8.8`만**이고 링크로컬 주소·`search joshtech.oraclevcn.com`이 없어야 한다.
- **확인(전부 운영자가 실행 — 라이브 변경이다)**:
  1. 클러스터 DNS가 외부 이름을 푸는가 — 파드를 새로 만들지 않고 노드에서 서비스 IP로 질의한다: `kubectl -n kube-system get svc kube-dns -o jsonpath='{.spec.clusterIP}'`(기본 `10.43.0.10`) → `ssh ssh-a "dig +short @<clusterIP> github.com"`. 파드 관점이 꼭 필요하면 일회성 프로브 파드를 쓰되 이미지는 digest 고정 + restricted 호환 securityContext여야 한다(대개 위 질의로 충분하므로 만들지 않는다).
  2. `kubectl -n kube-system logs deploy/coredns --since=5m | grep -Ei 'i/o timeout|SERVFAIL'` → **0줄**.
  3. 이름 해석에 의존하는 기존 경로: `kubectl -n argocd get app root`(Synced/Healthy = repo-server가 github.com을 계속 푼다) · `kubectl -n cloudflared logs deploy/cloudflared --since=5m | grep -Ei 'error|unable to reach'` 0줄(커넥터는 2 파드이므로 필요하면 `kubectl -n cloudflared get pods`로 이름을 확인해 파드별로 본다) + 터널 접속(`ssh ssh-a hostname`) 유지.
- **되돌리기**: `config.yaml`에서 `resolv-conf` 키만 제거(파일은 남겨도 무해) → 노드 A `sudo systemctl restart k3s` / 노드 B `sudo systemctl restart k3s-agent` → `kubectl -n kube-system rollout restart deploy/coredns`. kubelet이 다시 `/run/systemd/resolve/resolv.conf`(VCN 리졸버)를 고른다. **되돌린 상태에서는 `deny-imds`를 적용하면 안 된다** — 이 절의 문제 상황으로 돌아간다.
- **게이트**: 두 노드 적용 + CoreDNS 재생성 + 위 확인이 전부 통과하기 전에는 **T041 PR-B2(`platform/policies/`, `deny-imds` 포함)를 sync하지 않는다**.
- **위험·인계**: (a) 노드 A 재시작 중 API 끊김(수십 초) — cloudflared 리스너 재기동이 필요할 수 있다. (b) 기존 파드는 재생성 전까지 `search joshtech.oraclevcn.com`을 유지하지만 무해하다 — `ClusterFirst` 파드의 네임서버는 CoreDNS 하나뿐이고 호스트 search 접미사만 물려받는다(k8s `pkg/kubelet/network/dns/dns.go` `GetPodDNS`). (c) CoreDNS 말고도 `dnsPolicy: Default`인 파드가 있으면 그것도 재생성해야 새 업스트림을 받는다: `kubectl get pods -A -o custom-columns=NS:.metadata.namespace,NAME:.metadata.name,DNS:.spec.dnsPolicy,NODE:.spec.nodeName | grep -v ClusterFirst`. (d) SUC Plan Job은 hostNetwork라 생성 시점의 파일을 받는다(§6 첫 창에서 확인). (e) 공개 리졸버 의존이 새로 생긴다 — `1.1.1.1`·`8.8.8.8` 동시 장애면 클러스터의 외부 해석이 멈춘다(노드 자신의 해석은 VCN이라 무관). 바꾸려면 `K3S_RESOLV_NAMESERVERS="<주소들>"`로 스크립트를 다시 돌린다.

### T041 — AppProject · app-of-apps · platform/policies · agent-view RBAC (2026-09-08)

- **설계**: 워크플로 14 에이전트(사실 수집 6 → 설계 3 → 심사 3 → 종합 → 완전성 비평), 심사 만장일치 1위 "안전 우선 롤아웃"을 기반으로 4단계 PR로 분할. 사용자 결정 D1=A(`bootstrap/argocd`가 `clusters/oci-k3s/projects`를 base로 포함 — root는 `apps/`만 읽는 비재귀 소스라 `projects/`를 스스로 동기화하지 못하는 구조적 순환의 해소), D2=A(AppProject `platform` destinations에 14 ns 전부 — `platform-policies`가 `jt-dev`·`jt-prod`에 정책·쿼터를 배포해야 하므로 불가피; 계약 문장 정정은 인계), D3=A(tests Job은 매니페스트 + AppProject `tests`만, Application은 계약 §sync-wave 표·validate 7.1 개정 뒤 후속 태스크). 컨트롤러 확정: 4단계 PR · 삭제 보호를 Namespace 14 + AppProject 5 + Argo CRD 3종으로 확장(CRD는 **strategic merge** — install.yaml CRD에 `annotations` 맵이 없어 JSON6902 `add`는 빌드가 깨진다) · `identity-admin-*`는 T075 몫 · Argo `nodeSelector`는 T046 이월 · `default`/`kube-public`/`kube-node-lease` PSA는 범위 밖.
- **코드**: platform-gitops PR **#7**(`7efb1da` AppProject 5 + root 이관 + bootstrap base) · **#8**(`3dc2a4c` `platform-argocd` 자기 관리) · **#9**(`f1631d9` `platform/policies` 123객체 + `platform-policies`) · **#10**(`e9b5116` 나머지 Application 17). 정책 93장 = 공통 49(`default-deny` 13·`allow-dns` 13·`allow-same-namespace` 7·`allow-kube-api` 10·`allow-apiserver-webhook` 4·`deny-imds` 1·`allow-imds` 1) + 내부 매트릭스 31(도착 ingress 21 + 출발 egress 10) + 외부·노드 13. 되돌리기 라벨 `app.kubernetes.io/part-of=platform-policies`는 정책·쿼터 97개에만 부여하고 Namespace·RBAC에는 붙이지 않는다(라벨 일괄 삭제가 tester 경로를 지우지 않도록) — Argo는 `resourceTrackingMethod: annotation`이라 `argocd.argoproj.io/instance` 라벨은 **존재하지 않는다**. `platform-argocd`·`platform-policies`만 finalizer 없음(cascade가 Argo CD 자신·Namespace 14개를 지우는 경로 차단). `allow-egress-tunnel`은 `UDP 7844 + TCP 7844 + TCP 443` — 계약 :117 용도 열 "QUIC/HTTP2"의 구현이며 이 매트릭스에는 프로토콜 열이 없고 프로토콜은 용도 열에 적는 관례(:109 "…, UDP·TCP")를 따랐다(사용자 결정 2026-09-08 A).
- **적용 전 게이트 3건(실측)**: **VD-EP** — `kubernetes` 엔드포인트 `10.0.7.78:6443`·svc `443→6443`·Traefik 라벨 `app.kubernetes.io/name=traefik`(정책 selector와 일치). **VD-DNS(중대)** — CoreDNS 업스트림이 `169.254.169.254`(OCI VCN 리졸버 = IMDS 주소)임을 sandbox resolv.conf로 확인. `deny-imds`는 `ports` 없이 IMDS만 제외해 허용하는 규칙이라 **포트 53까지 막혀 클러스터 전체의 외부 이름 해석이 끊길 상태**였다(원인: K3s `isValidNameserver`가 그 주소를 클라우드 예외로 허용 — `pkg/agent/config/config.go:405-436`). 해결은 §3 아래 "파드 DNS 업스트림 전환"(k3s `resolv-conf` 도입, 계약·정책 무변경). **VD-P** — 일회성 ns `np-probe`(정책 4장 + 파드 2개)로: 두 노드 파드 `2/2 READY` = `default-deny` 아래 kubelet 프로브 통과 · kube-api **401** = `allow-kube-api`가 **DNAT 뒤** 노드 IP:6443으로 매칭 · `1.1.1.1:443` 301 성공 · `1.1.1.1:53`·`10.0.7.78:443`·IMDS:80 전부 차단(계약 ⑤ 프로브 조합 = 사용자 결정 2026-09-04 A 그대로) · **역검증** `allow-kube-api` 삭제 시 즉시 000(exit 7), 복원 시 재통과. ns 삭제 확인.
- **실행(운영자, 2026-09-08 KST)**: **PR-A** `kubectl apply -k clusters/oci-k3s/projects`(AppProject 5, `default`는 봉인 patch) → `apply -f bootstrap/root-app.yaml` → root `project=platform` Synced/Healthy. **PR-B1** root가 child를 생성 → `platform-argocd` Synced/Healthy, **파드 5개 AGE 20h/19h·RESTARTS 0 불변**(SSA 항상 force라 conflict 없이 소유권만 이동), CRD 어노테이션 `Delete=false,Prune=false` 확인. **PR-B2(유일한 위험 구간)** 머지 전에 `patch app root … automated:null`로 트리거 회수 → 머지 → `apply -f root-app.yaml`로 적용. 적용 후 판정 전건 통과: **NetworkPolicy 93** · **Namespace 14 + PSA 라벨**(restricted 8 · baseline 3 · privileged 3, `kube-system`은 라벨만 SSA 인수) · cloudflared 27h·RESTARTS 0 불변 · **새 터널 세션 연결 성공**(`kubectl get nodes` 2 Ready · `ssh ssh-a`·`ssh ssh-b`) · CoreDNS `i/o timeout`/`SERVFAIL` 0 · `FailedCreate` 0 · `agent-view` 토큰 발급 성공. **PR-C** 같은 방식 → **root + 19 Application 전부 Synced/Healthy**(뼈대 15개도 리소스 0으로 Healthy = VD-E), cloudflared 파드 **이름·AGE 28h·RESTARTS 0 완전 불변**(순수 인수), SUC 컨트롤러 1/1 Running·`read-only file system` 0, **Plan 2개 `LATEST=v1.36.4-k3s1` · 조건 `LatestResolved=True`·`Validated=True`**(= 정책 아래서 `update.k3s.io` 443 도달 증명) · `Complete=False` 메시지 `current time is not within configured window`(화요일, 창은 일 03:00–05:00) · `APPLYING` 비어 있음.
- **절차 메모**: **머지 직후에는 Argo가 `main`의 새 SHA를 아직 못 볼 수 있다** — PR-B2에서 `apply -f root-app.yaml` 뒤에도 `platform-policies`가 생기지 않았고 repo-server 로그의 캐시 키가 옛 SHA였다. `kubectl -n argocd annotate app root argocd.argoproj.io/refresh=hard --overwrite`로 당기면 즉시 반영된다(이후 절차에 포함).
  ⚠ **정정(2026-09-09 실측)**: `root`가 정답인 것은 **root 자신의 source(`clusters/oci-k3s/apps/`)가 바뀔 때**뿐이다 — 이 PR-B2 사례가 그랬다(새 child 생성).
  이미 있는 child의 `platform/<comp>/` 내용만 바뀐 PR에서는 **root에 걸어도 자식에 전파되지 않는다**(root만 갱신했을 때 `platform-cert-manager`가 옛 리비전에서 Synced/Healthy로 보였다).
  그때는 `annotate app platform-<comp> …`로 자식에 직접 건다. 다만 평소에는 reconciliation 주기(`argocd-cm` `timeout.reconciliation: 180s`) 안에 저절로 반영되므로
  **먼저 기다려 보고 안 될 때만** 당긴다(T042 PR-4 머지 때는 명령 없이 수 초 만에 sync됐다). 채널 기반 Plan은 `get plans -o wide`의 VERSION 열(=`spec.version`)이 **항상 비어 있고** 해석 버전은 `.status.latestVersion`에만 있으며 `-k3s1`↔노드의 `+k3s1`은 같은 버전이다. PowerShell에서는 `-o custom-columns=…'.status.conditions[?(@.type=="LatestResolved")].status'`의 큰따옴표가 먹지 않아 `<none>`이 나온다 — 조건은 `-o jsonpath='{range .status.conditions[*]}{.type}={.status} {end}'`로 확인한다(실측: `Complete=False Validated=True LatestResolved=True`). 정지 스위치는 `kubectl -n argocd scale sts argocd-application-controller --replicas=0` 하나뿐(child만 `automated: null`로 패치하면 root의 selfHeal이 되돌린다). 1차 break-glass는 노드 A 대화형 SSH + `sudo k3s kubectl`(kubectl은 호출마다 새 dial이라 "열어 둔 터널 세션"은 안전망이 아니다), 2차는 NSG 22 임시 규칙.

### T042 PR-2 (staging) 머지 — 기대 실패 **사전** 고지 (2026-09-09)

`platform/cert-manager-issuers/`가 staging 발급자로 먼저 들어간다(설계 D4 = 각색 D). 이 구간(PR-2 머지 ~ PR-3 prod 승격)에는
Certificate의 `spec.secretName`이 전이 전용 이름 `wildcard-joshuatech-dev-tls-staging`이므로 **아래 실패가 기대 상태**다.
운영자·tester(T049)는 이것을 "알려진 기대 실패"로 보고하고, 근거로 staging Certificate가 `Ready=True`라는 확인 출력을 함께 남긴다.

- `tests/platform/ingress.tests.ps1`
  - `FAIL cert-1: Secret kube-system/wildcard-joshuatech-dev-tls exists (cert-manager Certificate spec.secretName match, Ready=True) -- expected exactly 1 cert-manager Certificate in kube-system with spec.secretName=wildcard-joshuatech-dev-tls, found 0`
  - `FAIL cert-2: wildcard certificate status.notAfter is more than 30 days away (TotalDays > 30) -- no certificate source`
- `tests/platform/cluster.tests.ps1`
  - `FAIL argo-1: not Synced/Healthy: platform-cert-manager-issuers=Synced/Progressing, root=Synced/Progressing`
    — Certificate가 `Ready=True`가 되기 전까지 Argo CD 내장 Certificate health가 Progressing이고 `argocd-cm`의 Application health Lua가 `root`까지 전파한다(설계 R13). `$argoExcludedApps`는 빈 배열이다.
  - 러너에 기대 실패 allowlist가 없어 `run-platform-tests.ps1`은 이 구간에 **통째로 exit 1**이다(원인은 cert-1·cert-2·argo-1 셋).
- `tests/platform/reboot.tests.ps1`의 `reboot-3`(argocd ns Application 전부 Healthy)은 같은 조건을 보지만 **`-AfterReboot`로 돌릴 때만** 평가된다 —
  평상시 러너 실행에서는 `SKIP reboot-3: manual trigger only (-AfterReboot) -- argocd applications all Healthy`다. 이 구간에 재부팅 검증을 겹쳐 돌리지 않는다.

**해소 조건**: `argo-1`(그리고 `-AfterReboot` 실행 시의 `reboot-3`)은 발급이 끝나면(§2 `kubectl -n kube-system wait --for=condition=Ready certificate/wildcard-joshuatech-dev`, 기대 2–5분) 자동 회복된다 —
**회복되지 않으면 진짜 실패다.** `cert-1`·`cert-2`는 PR-3 승격 뒤 `Ready=True`까지 통과해야 PASS로 돌아온다(승격 직후 과도 상태는 `Ready != True (reason=[...])` / `certificate not Ready`라는 **세 번째 문면**으로 나온다).
**정본 절차·문면 전문은 platform-gitops `platform/cert-manager-issuers/README.md` §6**(기대 실패)·**§1**(운영자 수동 Secret과 그 실패 증상)·**§4**(승격 게이트 4층).

> **해소(2026-09-09 18:54 KST)**: PR-3(#15 `32a1022`)이 prod로 승격하고 Certificate가 `Ready=True`가 되면서 위 기대 실패는 전부 끝났다.
> 현재 기대값은 `cert-1`·`cert-2`·`argo-1` **PASS**다. 이 절은 그 구간의 기록으로만 남긴다 —
> **지금 이 문면을 읽고 FAIL을 기대 상태로 보고하면 오독이다.** 남은 FAIL 1건은 미래 태스크 몫이다(`vault-2` = T044; `argo-2`는 T043 PR #18 머지로 2026-09-11 PASS 전환).

### T042 — cert-manager · ClusterIssuer · 와일드카드 인증서 · TLSStore · sniStrict (2026-09-09 ~ 09-10)

- **설계**: scratchpad `t042-design.md`(13-에이전트 워크플로). T042 = gitops PR 6개 + 모노레포 2건 + 라이브 게이트 3개.
  Application 3개(wave 0/20/60)는 T041이 이미 배포했으므로 **건드리지 않는다**.
- **코드(gitops, 전부 squash 머지)**: **#11** `8f2b943`(03:50Z, `argocd-cm` `kustomize.buildOptions: --enable-helm` + `.gitignore charts/`) ·
  **#12** `8cb1149`(03:59Z, cert-manager v1.21.1 kustomize `helmCharts` OCI 인플레이트) · **#13** `cad608a`(06:21Z, `allow-apiserver-webhook` add-only) ·
  **#14** `c9be2f8`(07:52Z, ClusterIssuer 2종 + Certificate staging) · **#15** `32a1022`(09:54Z, prod 승격 2줄) ·
  **#16** `4f23abd`(**2026-09-10** 07:44Z, Traefik TLSStore `default`).
  **코드(모노레포)**: `d5f8a82`(계약 정정) · `0bdc621`+`829226d`(sniStrict).
- **사용자 결정**: **D1**=A(kustomize `helmCharts` 인플레이트) · **D2**=A(`dns01RecursiveNameservers` **1.1.1.1 단독**) ·
  **D3**=A(`renewBeforePercentage: 33` 문면 유지) · **D4**=각색 D(`issuerRef`+`secretName`을 **한 커밋**으로 승격, 전이 구간 전용 Secret 이름) ·
  **D5**=A(sniStrict를 T042 끝에서 단독 투입) · **D6**=A1(webhook 출발지 add-only). 그 밖에:
  ACME 계정 키는 cert-manager 자동 생성 그대로 두고(운영자가 값을 모르는 것을 수용), 계약(`contracts/`)은 동결 대상이 아니므로 **모노레포 단독 커밋으로 먼저 고친 뒤** gitops를 머지한다.
- **문면 편차 7건**(전부 `/speckit-converge` 인계): ① 설치 방식 helm OCI → kustomize `helmCharts` ② 리졸버에서 8.8.8.8 삭제
  ③ "wave +1" → 단일 표의 wave 20 ④ `global.nodeSelector` ⑤ 토큰이 ExternalSecret이 아니라 **운영자 수동 Secret**(T045에서 교체)
  ⑥ TLSStore가 `defaultCertificate`가 아니라 `certificates:` 목록 ⑦ staging 구간 전용 Secret 이름.
- **게이트·사건(실측)**:
  - **VD-W(중대)** — 노드 A apiserver가 노드 B cert-manager webhook에 **502**. 원인은 K3s 기본 `--egress-selector-mode: agent`가
    pod IP를 **apiserver 노드의 호스트 netns에서 직접 dial**하는데, `flannel-backend: wireguard-native`라 그 출발 IP가 노드 private IP가 아니라
    `flannel-wg` 장치 주소 **`10.42.0.0`**(노드 A podCIDR의 네트워크 주소)라는 것. `host-gw`였다면 `10.0.7.78/32`가 맞았다.
    **kube-router가 각 파드 방화벽 체인 머리에 `--src-type LOCAL -j ACCEPT`를 넣어 kubelet 프로브는 구조적으로 항상 통과**하므로
    이 실패는 Argo Healthy·Pod Ready 아래에서 **100% 무증상**이다. 조치: 계약을 먼저 고치고(`d5f8a82`, 15:17:57 — PR #13 머지 4분 전)
    `10.42.0.0/32`를 **add-only**로 추가(cert-manager 10250 · cnpg-system 9443). `10.0.7.78/32`는 지웠다가 되돌릴 일이 없도록 남겼다.
  - **DNS-01 107분 정체** — staging 발급이 `pending`에서 멈췄다. 원인은 **v1 잔재 `_acme-challenge.joshuatech.dev` CNAME → fly.dev**이고,
    cert-manager가 TXT 조회 **전에** `followCNAMEs`로 그 CNAME을 따라가 남의 존에서 TXT를 찾고 있었다. 사용자가 CNAME을 직접 조회해 발견,
    Cloudflare 대시보드에서 삭제하자 즉시 풀렸다. `infra/cloudflare/dns.tf:4`가 `_acme-challenge`를 **관리 대상에서 영구 제외**하므로
    `tofu plan`은 이 잔재를 영원히 보지 못한다 — **런북이 유일한 기록 매체다.**
    → **규칙: DNS-01이 pending이면 TXT보다 CNAME을 먼저 조회한다.** 이 결함은 방치했으면 **모든 미래 갱신을 조용히 막았을 것**이다.
  - 오진 기록(내 것): 정체 원인을 컨트롤러 정지로 읽었으나 둘 다 정상 동작이었다 — 고정된 `resourceVersion`은 `Semantic.DeepEqual` 조기 반환이고,
    로그 침묵은 자기검사 재시도 로그가 `V(4)`인데 차트 기본이 `--v=2`이기 때문이다. `certmanager_controller_sync_call_count{controller="challenges"}`가
    90초에 273→282로 증가하는 것이 컨트롤러 생존의 증거였다.
- **git 밖 라이브 상태(재부트스트랩 시 재현 필요)**: 운영자 수동 Secret `cloudflare-dns-token`(ns `cert-manager`, key `api-token`) ·
  cert-manager 자동 생성 `letsencrypt-staging-account-key`·`letsencrypt-prod-account-key`·`cert-manager-webhook-ca` ·
  Cloudflare 존에서 **수동 삭제한 `_acme-challenge` CNAME**(IaC 밖) · 승격 뒤 고아가 된 `wildcard-joshuatech-dev-tls-staging`은 운영자가 수동 삭제(PR-4 머지 전).
- **발급 결과**: prod 와일드카드 `rev 2` · issuer `C=US, O=Let's Encrypt, CN=YE2` · SAN `*.joshuatech.dev` + `joshuatech.dev` ·
  `notAfter 2026-12-08` · **첫 갱신 ≈2026-11-08**(`renewBeforePercentage: 33` → 잔여 29.7일). prod 중복 한도는 **1슬롯만** 소비했다.
  `cert-2`(잔여 30일)와 60일마다 **7.2시간** 겹친다. ⚠ **2027-02-10 LE classic이 64일로 바뀌면** 33%는 잔여 21.1일이 되어 43일 중 9일(≈21%) 상시 FAIL하므로
  그 전에 값을 올린다 — **대응값은 40이 아니라 ≥47%(실용 50)**다(64×0.40 = 25.6일 < 30).
- **머지 전 기준선(2026-09-10, 재측정 불가)**: `auth` **526** · `traefik` 302 · `argo` 302 · `www` 522(v1) · 오리진 직결 000(NSG 차단).
  `auth`가 이미 526이었으므로 PR-4 머지에는 **회귀 경로가 없었다** — 개선 아니면 현상 유지.
- **PR-4 머지 게이트를 공개 CT로 독립 확인**: certspotter에 `2026-09-09 → 2026-12-08 · Let's Encrypt CN=YE2 · SAN 2`.
  **staging 인증서는 공개 CT에 오르지 않으므로 이 한 줄이 체인 진위를 확정한다** — kubectl 없이 쓸 수 있는 게이트다.
  (crt.sh는 같은 인증서를 하루 넘게 보여주지 않았다. 집계기 한 곳만 믿지 않는다.)
- **PR-4 적용 결과(07:45Z)**: `platform-traefik` Synced/Healthy · TLSStore `kube-system/default` 1개 · `spec.certificates[0].secretName` 일치(CRD 프루닝 없음) ·
  Traefik 오류 로그 0건 · **`auth` 526 → 404** · 전 v2 호스트 526 0건 · v1 무영향.
- **단계 9 sniStrict(2026-09-10 17:24 KST)**: 판별 실험 ①② 통과 뒤 투입.
  ① SNI 일치 → `issuer C=US; O=Let's Encrypt; CN=YE2` · `expire date Dec  8 08:59:09 2026 GMT`
  ② SNI 불일치 → `subject`·`issuer` 모두 `CN=TRAEFIK DEFAULT CERT` = **`defaultCertificate` 미설정의 증거**(sniStrict가 가릴 폴백이 없다).
  적용 뒤 SNI 불일치가 **`000`**(핸드셰이크 거절)으로 바뀌었고 SNI 일치는 302 그대로, 엣지 무영향.
- **절차 메모(다음 사람이 반드시 읽을 것)**:
  1. **`tlsOptions` 변경은 파드 롤아웃을 일으키지 않는다.** 차트가 그 값을 `templates/tlsoption.yaml` 하나에서 `TLSOption` CR로만 렌더하고
     Deployment의 `checksum/traefik-dynamic-conf`는 `providers.file.enabled`(기본 false) 가드 안이기 때문이다.
     실측: 파드 `traefik-84ff6ff49d-tk8c2` creationTimestamp `2026-09-04T09:58:33Z`·RESTARTS 0 **불변**, **443 순단 0초**.
     → **파드 AGE가 그대로인 것이 정상**이고, T038 절이 말하는 "새 파드 확인"은 파드 템플릿을 바꾸는 값일 때만 판정 기준이다.
     T043 `clientAuth`도 같은 CR이라 롤아웃은 없다(다만 CA Secret이 없으면 TLSOption 등록이 깨져 443이 전면 중단되므로 위험의 성격이 다르다).
  2. **manifests 설치 → 반영까지 약 15초 걸린다.** 실측: 파일 mtime `17:24:20.878` → journal `Applied manifest` `17:24:34` → helm Job 5초.
     그 창에서 조회하면 갱신 전 spec·`generation: 1`·옛 helm Job 로그가 보여 **"적용 실패"로 읽기 딱 좋다**(실제로 그렇게 오독하고 진단을 한 바퀴 돌았다).
     **판정은 설치 30초 뒤 한 번에** 하고, 그래도 옛 값이면 `sudo journalctl -u k3s --since '5 min ago' | grep 'Applied manifest'`부터 본다.
     Job 교체 중 한 번 나오는 `error syncing … DesiredSet - Replace Wait … requeuing`은 정상이다.
  3. **머지 직후 hard refresh는 자식 앱에 건다.** root의 source는 `clusters/oci-k3s/apps`라 `platform/<comp>/`만 바뀐 PR에는 **구조적으로 no-op**다.
     root가 정답인 경우는 `apps/`가 바뀌어 **새 child가 생길 때**뿐이다(T041 PR-B2). 다만 평소에는 reconciliation 주기(180s) 안에 저절로 반영된다 —
     PR-4 머지 때는 명령 없이 수 초 만에 sync됐다. 먼저 기다려 보고, 안 되면 자식에 건다.
  4. 차트 함정: `{{- with $config.sniStrict }}`라 **`false`는 키 자체가 렌더되지 않는다** — `sniStrict: false`는 "끔"이 아니라 "미지정"이고 결과가 같아 조용하다.
     helm 스키마도 못 잡는다(`tlsOptions`는 free-form object). 그래서 `tests/infra/traefik-config.tests.ps1`의 `v-24`가 리터럴 `true`를 따로 본다.
- **미확인·인계**: VD-H3(`argocd-repo-server` 재시작이 필요했는지)는 기록이 없다 — `kubectl -n argocd rollout history deploy/argocd-repo-server`로 확인.
  포트 53 egress가 목적지 무관하게 통과하는 것처럼 보인 관측은 kube-router 코드·정책 YAML로는 성립하지 않는다(연결 없는 UDP 프로브의 위양성일 가능성) —
  응답을 요구하는 프로브(`dig @8.8.8.8 +time=2 +tries=1`)로 재측정하고, 판별자는 `cluster.tests.ps1`의 `np-5-live`(T031 → T102)다.
  53 누수 실측에 쓴 프로브 파드(`10.42.1.23`)의 정의·이미지·삭제 확인이 기록되지 않았다.

### T043 — AOP 강제 · CA Secret · clientAuth 관찰 → 승격 · Argo CD Ingress (2026-09-11)

- **설계**: scratchpad `t043-design.md`(13단계 운영자 절차 · VD 24항목). T043 = 모노레포 커밋 5(+리뷰 반영 4) + gitops PR 2 + 라이브 창 4(Ingress · Secret · Verify · Require). 매 커밋을 3렌즈 검토 워크플로(사실·정합·정책/테스트) + 반박 검증에 올렸다.
- **코드(gitops, squash)**: **#18** `54fdb59`(Ingress `argocd/argocd-server` — `argo.joshuatech.dev`, websecure, `router.tls`, `spec.tls` 없음, 백엔드 포트 `http`, grpc-web) · **#19** `fa6d838`(문서 정합 — traefik README §5/§6/§9/§10 · kustomization·tlsstore 주석 · apps/README·platform-argocd 열거).
  **코드(모노레포)**: `d9b5662`(계약 §오리진 보호 3중 2. 하위 5항목 + gitops-repo.md 트리) · `8613630`+`35664fb`+`c5a098c`(CA Secret 매니페스트 `infra/bootstrap/cloudflare-origin-pull-ca.yaml` + 17단언 스위트 + run-all 1l) · `6141baa`(Verify 관찰 단계 값 + 스위트 72/0) · `a6f2cae`+`7e48409`(Require 승격 + doc-19 등 73/0 + `zone_settings.tf` 주석).
- **사용자 결정**: **D1**=C(CA Secret 정본 = 모노레포 `infra/bootstrap/` K3s manifests — gitops 아님, kubectl 선생성 아님) · **D2**=(b′)(`VerifyClientCertIfGiven` 관찰 게이트: hostname 매트릭스 9 + 자체 서명 음성, PASS/FAIL/INCONCLUSIVE 3상태 → `RequireAndVerifyClientCert`) · **D3**=`bootstrap/argocd/ingress.yaml`(platform-argocd selfHeal이 생성) · **D4**=`argocd-cm url` T084(IngressRoute HTTP+h2c 2-route는 기각 — Access가 gRPC 미지원, CLI는 `--grpc-web`, argo-2가 kind Ingress 요구) · **D5**=(ii)+(iii)(인증서 없는 판별로 교체, 판별 실험 ①②는 "승격 전 마지막 점검·재투입 전용") · **D6**=7건 분리, 계약 먼저.
- **문면 편차·정정 후보(`/speckit-converge` 인계)**: ① tasks T043 "RequireAndVerifyClientCert 전환" = 관찰 → 승격으로 실행(편차 없음, 기록) ② research ARGOCD-D11 IngressRoute 2-rule+h2c vs spec FR-011 표준 Ingress ③ research :534 `argocd.joshuatech.dev` → `argo.` ④ hostnames-and-access.md:43 include 이메일 vs access.tf 주석(결정 B) ⑤ bootstrap.md:118 'Vault 투입은 T043' → T045(정정 완료, :37-38) ⑥ gitops README '526' 문맥 — AOP 실패는 525/520 계열 ⑦ ADR 0010:33 'T043–T045' 순서 표기(본문 편집 금지 → 기록만) ⑧ 설계 단계 7 "`grep -c clientAuth` = 0" 기대값 오기(헤더 주석 8줄 — valuesContent 기준 0이 맞음).
- **게이트·실측**:
  - **단계 0**: `tls_client_auth` value=on · editable=True · **modified_on 2026-09-03 10:42:46 KST** · Zone-level/Per-hostname AOP 없음(`origin_tls_client_auth/settings` API는 `joshuatech-tofu-deploy` 토큰 권한 부족(10000) → 대시보드 SSL/TLS → Origin Server 카드로 확인) · cloudflare plan No changes · `auth can-i list ingresses --as=system:serviceaccount:kube-system:agent-view` yes(VD-15) · TLSOption default 1개 · Secret NotFound · idleTimeout 인자 없음(기본 180s, VD-5).
  - **단계 3(Ingress, PR #18 머지)**: `status.loadBalancer.ingress=[{"ip":"10.0.7.78"}]`(VD-13) · Synced/Healthy · 노드 A 내부 `--resolve argo.` → `HTTP/2 200`, issuer LE YE2 · 8080 Host 프로브 **404**(VD-12) · edge 302 · 브라우저(기존 Access 세션 SSO) Applications 목록 ✔ · 러너(agent-view) **argo-2 PASS** `ingress=[argocd/argocd-server]`, aop-1 PASS(28), 남은 FAIL = vault-2(T044). **VD-11**(2026-09-14 대시보드 스크린샷): 라우터 `argocd-argocd-server-argo-joshuatech-dev@kubernetes` = 엔트리포인트 **websecure(:8443)만** · Rule `Host("argo.joshuatech.dev") && PathPrefix("/")` · 서비스 `argocd-argocd-server-http` · **TLS Options `default`** · Passthrough False ✔. **VD-14**(SSE 3분): 별도 관찰 안 함 — Applications 목록 정상 로딩만 확인(기능 저하 보고 없음, T084 UI 작업 때 재관찰).
  - **단계 4(M2)**: 다운로드 PEM 2154B · ETag `b0b28c5a814263fa93aebdb1a3803323` · 지문 `9A:1A:C2:B4:BE:15:F9:F2:7E:EE:20:A7:34:CB:A4:E9:89:8F:61:00:1B:3B:D7:C8:4B:69:B5:6A:3E:25:A2:B9` · notAfter 2029-11-01T17:00Z — 원본과 바이트 동일. **VD-16**: 로컬 gitleaks 8.30.1 no leaks · push protection 차단 없음 · 모노레포 이 브랜치에 CI 워크플로 없음.
  - **단계 5(Secret 설치 06:39:01Z)**: AddOn `cloudflare-origin-pull-ca`(checksum 24d0e174…) · Opaque · 라벨 `objectset.rio.cattle.io/hash`만(`owner` 없음) · 키 `ca.crt` · subject/notAfter/지문 일치(VD-3) · journal `Applied manifest` 15:39:08 KST(+7초) · **rv 477630 5분 불변(VD-18 — `stringData` 유지)** · 로그 0줄 · auth 404.
  - **단계 7(Verify 설치 06:49:41Z)**: 30초 게이트 전부 기대값(spec Verify+minVersion+sniStrict · default 1 · Job 1 · 패턴 0줄 · 파드 `2026-09-04T09:58:33Z`/0 불변 · 내부 traefik 302·argo 200 · edge 404/302). **VD-6(핵심)**: 매트릭스 9 중 액세스 로그가 남는 **8 호스트**(auth·api·mcp 공개 404 · argo·vault·admin `cloudflared access curl` · identity-m2m-prod/dev tester-m2m 서비스 토큰) 전부 `"TLSClientSubject":"CN=origin-pull.cloudflare.net,O=Cloudflare Inc.,L=San Francisco,ST=CA,C=US"` · `TLSVersion 1.3` · cf-ray 콜로 LAX(기록만). **`traefik` 호스트는 로그 0줄(20분, 오리진 404 2회)** — 대시보드 IngressRoute → `api@internal`, Traefik v3는 내부 리소스 액세스 로그 기본 제외(`accesslog.addInternals` false) → 구조적 제외(TLSOption default는 라우터 무관 전역). D2 규칙 실적용: INCONCLUSIVE → 재프로브 1회 + 구조 진단 → 종결. **자체 서명 음성**(노드 A /tmp EC, CN=origin-pull.cloudflare.net): exit 56/000 + `TLSv1.3 (IN), TLS alert, unknown CA (560)` → 거절 · **무인증서 양성**: 404 → Verify가 제시된 인증서를 검증함.
  - **단계 11(Require 설치 07:48:23Z)**: clientAuthType `RequireAndVerifyClientCert` · default 1 · Job 1 · 패턴 0줄 · 파드 불변 · **무인증서 TLS1.3: exit 56 + `tlsv13 alert certificate required`(curl 표기 `TLS alert, unknown (628)`)** · **TLS1.2: exit 35 + `handshake failure (552)`** · **SNI 불일치: `unrecognized name (624)`** · s_client issuer LE YE2 / Dec 8 2026(VD-10) · handshake 로그 0건(VD-9: INFO 레벨엔 안 남음) · edge auth **404**(VD-7: 525/520 미발생) · argo 302. **양성 재확인(2026-09-14 04:47~48Z, 승격 +3일)**: `auth`·`api`·`mcp`(공개)·`argo`(Access) 전부 edge 404 + 액세스 로그 `TLSClientSubject=CN=origin-pull.cloudflare.net,O=Cloudflare Inc.,L=San Francisco,ST=CA,C=US` · TLS 1.3 · cf-ray 콜로 **SJC**(09-11은 LAX — 콜로가 바뀌어도 통과). **브라우저(2026-09-14)**: Argo UI Applications 20 Synced/Healthy 로딩 ✔ · Traefik 대시보드(엔트리포인트 4 · 라우터 5 · 서비스 6 · 미들웨어 1 · 인증서 1) ✔ · argocd 라우터 TLS Options `default` ✔. **러너(2026-09-14, 승격 뒤 agent-view)**: 첫 시도는 새 셸의 `TF_VAR_budget_alert_email` 부재·k8s 터널 리스너 미기동(토큰 0)으로 중단 → 리스너 기동·변수·토큰 재발급 뒤 **`PASS aop-1`(28) · `PASS argo-2` `ingress=[argocd/argocd-server]` · `PASS argo-1`(20 Synced/Healthy) · `FAIL vault-2`(T044)** · `test files: 1 passed, 2 failed`(cluster/ingress의 나머지 FAIL은 T044~T046 전 상태).
- **판별표(승격 뒤 노드 내부 `curl -v` stderr)**: `certificate required` = 인증서 부재 · `unknown CA`/`bad certificate` = 인증서 불일치(우리 CA 체인 실패) · `unrecognized name` = SNI 불일치 · `handshake failure` = TLS1.2 무인증서. exit 56/35/35는 참고값. 서버 인증서는 `openssl s_client -servername`으로(승격 뒤에도 읽힘) · 443 생존 = edge `auth` 404 · AOP 양성 = `/__probe-404` 액세스 로그 `TLSClientSubject`(반영 +180초 뒤, `traefik.` 호스트 제외).
- **git 밖 라이브 상태(재부트스트랩 시 재현 필요)**: 노드 A `/var/lib/rancher/k3s/server/manifests/cloudflare-origin-pull-ca.yaml`(= 모노레포 정본) + `traefik-config.yaml`(= `7e48409`) · 운영자 사본 `/home/ubuntu/traefik-config.pre-t043.yaml`(clientAuth 없음, 장애 되돌리기 목표)·`traefik-config.t043-verify.yaml`(Verify본) · Argo UI 고아 경고 `kube-system/Secret cloudflare-origin-pull-ca`(정상, 지우지 않는다).
- **절차 메모(다음 사람이 반드시 읽을 것)**:
  1. **투입 = Secret → 지문 게이트 → clientAuth. 되돌리기 = clientAuth 제거(사본 재설치) → spec에서 빈 값 확인 → 그다음에야 Secret 삭제.** 역순은 443 전면 중단. `kubectl delete helmchartconfig traefik`은 T038 전량 소실 경로라 되돌리기에 쓰지 않는다.
  2. **관찰 판정은 TLSOption 반영 + idleTimeout 180초 이후 프로브만**(옛 keep-alive 연결은 옛 TLS 설정으로 산다). edge `auth` 404는 "장애 없음" 판정에만 쓴다.
  3. **`traefik.` 호스트는 액세스 로그에 안 남는다**(api@internal). AOP 양성 증거는 다른 호스트로.
  4. **노드 내부 kubectl은 항상 `sudo`**(k3s.yaml 권한). 검증 블록은 터널(`cloudflared access tcp` k8s 리스너, ssh-a와 별개 Access 앱)에 의존하지 않게 노드 안에서 완결시킨다. agent-view kubeconfig 조립 전 `$env:KUBECONFIG`를 admin 파일로 명시하고 `kubectl config current-context`를 확인한다(빈 컨텍스트면 `create token`이 localhost:8080 404, `config view --minify`가 "current-context must exist").
  5. **PowerShell 함정**: `"$pod:8080"`은 스코프 변수로 읽힘 → `${pod}`; 큰따옴표 안 `\"\n\"`·`\$p`는 원격 jsonpath/sed를 깨뜨림 → 원격 명령은 리터럴 here-string(`@'…'@`)으로. 첫 실행은 셸에 `CLOUDFLARE_API_TOKEN`·`TF_VAR_*`·터널이 없어 전부 실패했다 — `Read-Host -AsSecureString | ConvertFrom-SecureString -AsPlainText`로 채운다. `TF_VAR_budget_alert_email`은 run-platform-tests 0b infra 그룹에도 필요하다.
  6. **builder는 커밋하지 않는다** — 파일째 `git add`가 미커밋 Codex hunk를 T043 커밋에 섞었다(재커밋 `8613630`). 컨트롤러가 파일 이름으로 스테이징하고, 부분 hunk는 `git apply --cached`.
  7. `origin_tls_client_auth/settings` API는 tofu 토큰 범위 밖(SSL and Certificates:Read 필요) — Zone-level AOP 확인은 대시보드 카드로.
- **미확인·인계**: VD-19(Secret 값 교체 무중단 반영)·VD-20(분기 지문 대조)·VD-21(Worker fetch에 AOP 제시 여부 — BFF 착수 전)·VD-22(CLI Access 통과 헤더 — T084)·VD-24(argocd-cm url 재시작 — T084) · Argo 세션 쿠키 `Secure`/HSTS(T084) · validate.sh Ingress 전용 검사·helm 설치(T047) · 테넌트 AppProject `cert-manager.io` blacklist(별도 PR) · OCI CLI `svc-verify` 세션 만료로 backup-1~3 미측정(재인증 뒤 재실행).

### T044 — Vault 2.0.4 · OCI KMS auto-unseal · init(재초기화 포함) · kv/auth/정책 · 백업 연결 (2026-09-17)

- **설계**: scratchpad `t044-design.md`(설계안 2(최소 단계) 기반 + 설계안 1에서 접목 4건 — 계약 한 줄 M0 선행 커밋 · role 6의 SA/ns 전수 매핑 단언 vt-9 · seal 3값 커밋 단계 `user+operator` · DNS 공인 IP·스왑·렌더 전수 VD · 결정 D1–D9 · 운영자 절차 단계 0–19 · VD 24항목). 워크플로 6회 — 설계(11 에이전트) · G1 리뷰(70) · M1 리뷰(46) · 재init 검증(4) · G2 검증(23) · M2 문서 검증(54). D1–D9 요약: **D1** Ingress 순수 매니페스트(Service `vault` 포트 이름 `http`, 차트 Ingress off) · **D2** PVC 어노테이션은 `server.dataStorage.annotations`만(`auditStorage` off) · **D3** 워크스테이션 CLI + admin port-forward 18200 + 3단 전사, CLI 버전 미고정 · **D4** root 오프라인 보관(revoke 없음) — 매핑: T045 root 시드 → T084 OIDC `admin` 실증 → converge 추가 task `vault-break-glass` 7번째 role + quorum 드릴 → 초기 root revoke → ADR 0011 · **D5 A′** 감사 = 런북 CLI 1회(tofu·gitops 미소유, T098 audit-health 인계) · **D6** `server.image.tag` = `2.0.4@sha256:…`(실패 시 `"2.0.4"` 폴백) · **D7 B** PR 3분할 G0→G1→G2 + KMS key OCID·엔드포인트의 public 게재 **승인**(2026-09-14; 식별자이지 자격증명 아님, PR마다 gitleaks 0 + `ocid1.` 히트 kustomization 1건) · **D8′** US6 8경로 선점, 값은 단일 sentinel `PLACEHOLDER-T044-SENTINEL` · **D9** 편차 전부 채택(XFF 미도입 · PDB/active/standby/ui/networkPolicy false 명시 · includeConfigAnnotation · disable_hostname). 절차 정본은 `docs/runbooks/vault-unseal.md`(§0–§13, 이 커밋 신규).
- **코드(gitops, squash)**: **#20** `b490f18`(G0 — AppProject `platform` `sourceRepos`에서 hashicorp helm repo 줄 삭제; 머지 2026-09-14 08:36:51Z = 17:36:51 KST) · **#21** `0f384be`(G1 — `platform/vault/` kustomization `helmCharts` 인플레이트 + valuesInline + raft/seal HCL(seal 3값) · SA `vault-backup` · README; 브랜치 커밋 `8316e0b` 자리표시자 → `a429a3f` seal 3값 → `5ebdc1d` 리뷰 18치환(렌더 checksum 불변); 머지 2026-09-17 10:18:34 KST) · **#22** `5376bd4`(G2 — `ingress.yaml` + kustomization `resources` 1줄 + README §; 브랜치 커밋 `5376bd4` + 리뷰 반영 `b88f3b5`; 머지 **`7a83884`** 2026-09-17 약 11:41 KST — 200초 뒤에도 Application 리비전이 `0f384be`에 머물러 `argocd.argoproj.io/refresh=normal` 어노테이션으로 반영).
  **코드(모노레포)**: `e94e613`(M0 — 계약 hostnames-and-access.md :79 e2e-reader 토큰 발급 절차 1줄) · `4a33ede`(M1 — `infra/vault/` .tf 7개 + lock(hashicorp/vault 5.11.0): kv v2 `kv` · auth `kubernetes` · 정책 6 · role 6 + `tests/infra/tofu.tests.ps1` 단언 20 → 61/0) · **M2 = 이 커밋**(런북 `vault-unseal.md` 신규 · 이 절 + §4 · `docs/README.md` 2행 · `platform-backup.sh` 헤더 완료형 · 계약 :79 괄호절 정정).
- **사용자 결정**: D1–D9(위) + 라이브 결정 2건(2026-09-16): **init 입회 = M1 커밋 직후 같은 날**(실제 실행은 09-17) · **VD-02 = 클립보드 기록을 OFF로 바꾼 뒤 `Set-Clipboard` 경로**(단계 0 실측 ON=1 → 단계 9 직전 `EnableClipboardHistory`=0 확인). D3 실측: CLI `Vault v2.1.0`(서버 2.0.4). 사고 뒤 재초기화(§11-b 경로)와 안전 블록 실행은 검증 워크플로(3 에이전트) 결과를 사용자가 확인한 뒤 진행.
- **게이트·실측**(KST, Z 병기):
  - **단계 0(2026-09-14)**: VD-01 CLI `Vault v2.1.0` · VD-02 클립보드 기록 ON(=1) → 결정 OFF · VD-04 SC `local-path` reclaim `Delete`·WaitForFirstConsumer·setup `mkdir -m 0777` · VD-05 KMS crypto 140.204.52.131 / management 140.204.52.195(CNAME dp-prod-shard2/cp-prod-shard2 → splat-api) · auth 140.204.52.181/.165 — **사설 대역 0** · VD-06 노드 A 스왑 0 · RAM 12Gi · VD-07 `/etc/platform-backup/env`=`BACKUP_COMPONENTS=k3s` 잔존 · 타이머 02:30 KST · Access 앱 `vault` 존재 · helm 4.3.0(winget) + kustomize 5.8.1 `--enable-helm` 호환(cert-manager 렌더 OK · validate.sh main 기준선 PASS 18/FAIL 0/WARN 4).
  - **G0(2026-09-14 08:36:51Z)**: 3분 시점 `sourceRepos` 미반영(폴링 180s 안) → refresh 어노테이션 → revision `b490f18` · hashicorp 제거 확인 · **20/20 Synced/Healthy**(G1 진입 조건).
  - **G1 파일·리뷰**: helm test hook Pod `vault-server-test`가 렌더 10번째로 나옴(끄는 value 없음·securityContext 없음) → `helmCharts[].skipTests: true` → 렌더 **9장** · kubeconform 9/9 · seal 3값 투입(운영자 `tofu output`) → `ocid1.` 히트 kustomization 1건(tenancy/user/compartment 0) · `OPERATOR-FILL` 0 · gitleaks 0 · validate PASS 18 · G1 리뷰 findings 8(major 1 = README §2 bump에 OnDelete 파드 교체 단계 누락, 전부 문서·주석) → 18치환 뒤 렌더 checksum 불변. helm 4에서 `.Capabilities.KubeVersion` 기본은 v1.37(설계 "v1.20"은 helm 3 기준 — 정정).
  - **M1 리뷰**: 동작·리소스·계약 결함 0 · 생존 지적 9(주석 7 + 하네스 가드 1 + 설계 문서 1) → 12치환 — 핵심 정정: **auth backend refresh는 `sys/mounts/auth/<path>` 읽기라 sudo 불요**(enable/disable만 sudo, audit은 read도 sudo) · tofu.tests vt-15 정규식 강화 · 61/0 재확인 · OpenTofu 1.12.6 `validate`는 locals 맵 중복 키를 거부하지 않음(vt-7이 유일 방어).
  - **단계 7(G1 머지 10:18:34 KST = 01:18:34Z, revision `0f384be`)**: vault-0 `Running 0/1` · STS image ↔ pod imageID **digest 일치**(VD-12 PASS — `tag@digest` 수용) · PVC `data-vault-0` Bound · MutatingWebhookConfiguration 0 · PDB 0(VD-13; NetworkPolicy 소유는 단계 15 np-4 PASS로 확인).
  - **단계 8**: seal-status HTTP **200**(VD-11) · `type:"ocikms"` · `initialized:false` · `sealed:true` · `recovery_seal:true` · `storage_type:"raft"` · `vault operator init "-status"` exit **2**(VD-03) · 클립보드 기록 0 · **2.0.4 기동 배너에 `Seal Type` 줄 없음**(VD-10 — 미초기화 동안 5초마다 `stored unseal keys are supported, but none were found` WARN, error 0행; README §6·런북 §1 정정).
  - **단계 9 — ⚠ 사고(10:27–10:31 KST = 01:27–01:31Z)**: 10:27:42 init **성공**(t:2 n:3 · `recovery_seal_type:"shamir"` · cluster `vault-cluster-832ae26d`)했으나 운영자가 초안 블록을 **통째로 실행** → PM 붙여넣기 지점(주석)에서 멈추지 않음 → 해시 검증 3건 False · `Read-Host` 빈 입력 → (3) 소거가 **무조건** 실행되어 `$init` 삭제·클립보드 덮어씀 → 재실행 "already initialized" → `$init` null. **recovery key 3·root 토큰 영구 유실**(클립보드 기록 OFF·전사 없음·SaveNothing — 사본 0). 마운트·정책·시드 0이므로 복구 = Raft 스토리지 초기화(PVC 삭제 + pod 재생성) → 재init. 근본 원인 3: (a) 사람 동작이 주석으로만 표시 (b) 소거가 검증 결과에 조건부가 아님 (c) 한 블록에 담겨 통째 실행 가능. 개선 = `Read-Host` 강제 정지 + 항목별 되가져오기 해시 반복 + 조건부 소거(런북 §4 안전 블록 = `t044-step9-safe.ps1` 전문).
  - **R0–R2(재초기화, 런북 §11-b)**: R0 게이트 = Ingress 0 · 버킷 `vault/` 0 · PM 항목 0 · local-path provisioner 1 · SUC Plan `applying` 비어 있음 · PVC uid `65c4d83d` 기록 → R1 `delete pvc data-vault-0 --wait=false` → `delete pod vault-0`(기본 grace) → **1분 44초** 뒤 새 PVC uid `671c6607`(어노테이션 유지) Bound · 옛 PV 소멸 · helper 파드 종료 · vault-0 `Running 0/1` · `Synced Progressing` → R2 seal-status `initialized:false` · `init "-status"` exit 2(확인 시각은 출력에 타임스탬프가 없어 미기록 — 직전 파드 로그 02:06:31Z 기준 약 11:07 KST → 9′ init 11:09:13까지 **약 2분**).
  - **단계 9′(안전 블록, init 11:09:13 KST = 02:09:13Z)**: cluster `vault-cluster-d3b29227` · t:2 n:3 · `recovery_seal_type:"shamir"` · PM 4항목 되가져오기 해시 **4/4** · PM 사본 root `token lookup` policies=root · **WIPED**(`.vault-token` False). 1차 init 경과: 단계 8 `initialized:false` 확인 10:26:07 → 1차 init 10:27:42(**1분 35초**; G1 머지 10:18:34 기준 9분 8초).
  - **단계 10(11:11 KST = 02:11Z)**: `vault audit enable file file_path=stdout` OK(장치 `file/`) · 파드 로그에서 감사 JSON 확인(VD-15).
  - **단계 11(재기동 드릴)**: `delete pod vault-0` → **8초** 만에 `1/1`(auto-unseal, 드릴 총 **20초**; VD-17 PASS) · 같은 PVC `data-vault-0` · `FailedPreStopHook` 없음(`Killing`·readiness 취소 이벤트만).
  - **단계 12(`infra/vault`)**: `tofu plan "-out=t044.tfplan"`(따옴표 필수 — `-out=` 분리 함정) **15 add / 0 change / 0 destroy** → apply **15 added**(accessor `kv_49afbd61` · `auth_kubernetes_1812c21e`) · `state pull` 비밀 패턴 **0행**(VD-23) · `vault list auth/kubernetes/role` 6 · `policy list` 정책 6 + 내장 `default`·`default-ceiling`·`root` · 2.0.4 기본 secrets에 `agent-registry/` 존재(우리 것 아님) · **VD-18** vault-backup 로그인 → `sys/storage/raft/snapshot` read / `snapshot-force` deny · **VD-19 e2e-reader로 `vault read`·`vault kv get` 둘 다 정책 통과**(경로 미존재 `No value found` exit 2 — 403 아님) → 계약 :79 괄호절 정정(이 커밋) · **VD-20** agent-view `auth can-i create serviceaccounts/token -n kube-system` = **no**.
  - **단계 13(11:19:26 KST = 02:19:26Z)**: sentinel 8경로 투입 — `kv/{dev,prod}/authentik/identity-admin`(client_id·client_secret·jwks_url·issuer·api_token) · `kv/{dev,prod}/authentik/webhooks/identity-admin`(secret) · `kv/{dev,prod}/openfga/store_id`(store_id) · `kv/{dev,prod}/openfga/preshared`(key) — 경로·불변식은 §4.
  - **단계 14(백업 연결)**: `/etc/platform-backup/env` 삭제 · `platform-backup.sh --components vault` **OK** → 오브젝트 `vault/vault-20260917T022021Z.snap.age` **36,642B** · textfile `platform_backup_last_success_timestamp{component="vault"} 1789611628`(02:20:28Z) · `--pre-upgrade` gate **PASS**(k3s 16.8MB + vault) exit 0 · 타이머 다음 실행 2026-09-18 02:30 KST · VD-22 버킷 확인 = 첫 시도는 OCI CLI `svc-verify` 세션 키 passphrase 오류 → 세션 재인증 뒤 cluster.tests **`backup-1` PASS**(k3s/ 24h 내 2건, 총 9) · **`backup-2` PASS**(vault/ **2건**: `…022021Z` 수동 · `…022039Z` pre-upgrade) · **`backup-3` PASS**(비-`.age` 0, 11 객체) → cluster **31/6/11**(남은 FAIL = argo-4·eso-1~3·ca-1·reloader-1, T045/T046+).
  - **단계 15(하네스, agent-view kubeconfig)**: infra **61/0** · cluster **28/9/11**(**vault-1/2·argo-1·np-4 PASS**; FAIL argo-4·eso-1~3·ca-1·reloader-1 = T045/T046+ 전 상태, backup-1~3 = OCI 세션 — 단계 14 VD-22에서 재측정 PASS) · ingress **11/1**(FAIL vault-2 = G2 대기) · reboot 3/0/4.
  - **단계 16(G2 · VD-21)**: #22 머지 `7a83884` → refresh 뒤 `Synced Healthy` · Ingress `vault/vault` HOSTS `vault.joshuatech.dev` ADDRESS `10.0.7.78` · edge **302**(Access) · **러너 ingress.tests 12/0 — `vault-2` PASS `ingress=[vault/vault]`**(vault-1 302 · aop-1 PASS) · **브라우저**: Access 통과 → `/ui/vault/auth` "Sign in to Vault"(Method Token) 렌더 ✔(합격선; 로그인 안 함). **노드 A 내부 `--resolve` 무인증서 프로브는 `000`** — T043 AOP `RequireAndVerifyClientCert` 하의 정상 거절이며 설계 VD-21의 "노드 내부 200/307" 기대값은 T043 이전 기준이라 폐기. AOP 양성: 액세스 로그는 4xx/5xx만 남으므로 `cloudflared access curl …/__probe-404` = 307(Vault가 `/ui/`로 리다이렉트, 미기록) → `…/v1/__probe-404` = **403** → 로그 1줄(02:54:07Z): router `vault-vault-vault-joshuatech-dev@kubernetes` · svc `vault-vault-http@kubernetes` · TLS 1.3 · `TLSClientSubject=CN=origin-pull.cloudflare.net,O=Cloudflare Inc.,L=San Francisco,ST=CA,C=US`.
- **git 밖 라이브 상태(재부트스트랩 시 재현 필요)**: Vault **초기화됨**(2026-09-17 11:09:13 KST, cluster `vault-cluster-d3b29227`; 1차 init `vault-cluster-832ae26d`의 산출물은 존재하지 않는다) · recovery 3/2 + root 토큰 = 운영자 PM 항목 4개(`T044 vault recovery 1/3…3/3 (threshold 2)` · `T044 vault root token (revoke: T084 OIDC admin + break-glass 드릴 뒤, D4)`) — 값은 어디에도 없음 · 감사 장치 `file/`(stdout, tofu 밖) · `/etc/platform-backup/env` 삭제(기본 `k3s,vault`) · kv sentinel 8경로(`PLACEHOLDER-T044-SENTINEL`) · **불변식** "sentinel 잔존 0 = consumer 활성화 전제" + `kv/{env}/openfga/preshared` = `kv/platform/openfga/preshared`(US6)(**T075 보정 2026-11-17** — 지금 불변식은 vault-unseal §US6(면제 셋 밖 sentinel 0) · `preshared` 교체는 T082 · 게이트 1은 키 단위 — §4 T075 O-3) · 옛 PV(PVC uid `65c4d83d`) 소멸, 현재 PVC uid `671c6607` · Argo 고아 경고 `vault/PersistentVolumeClaim data-vault-0` 1건 정상 · agent-view kubeconfig `$HOME\.kube\agent-view.yaml`(8h 토큰 — 컨트롤러·하네스용, 만료 시 재조립).
- **절차 메모(다음 사람이 반드시 읽을 것)**:
  1. **블록 통째 실행 사고** — 사람 동작(PM 저장)이 있는 블록은 `Read-Host`로 강제 정지하고, 소거는 검증(되가져오기 해시 4/4 + PM 사본 lookup)에 **조건부**로만 건다(런북 §4 안전 블록). "주석으로 멈추라"는 지시는 멈추지 않는다.
  2. **PowerShell `-flag=value`는 따옴표** — `vault operator init "-status"` · `tofu plan "-out=t044.tfplan"`(`-out=`가 분리되면 다른 동작).
  3. 원격 `echo exit=\$?`는 PowerShell이 `$?`를 먼저 치환한다 → 원격 명령은 리터럴 here-string(`@'…'@`)으로(T043 메모 5 재확인).
  4. port-forward(창 C)는 pod 교체(드릴·재init)마다 끊긴다 — 재수립 뒤에 seal-status를 본다.
  5. `kubectl get pvc,pod -w`는 불가(watch는 종류 하나) — 종류별로 나눈다.
  6. 2.0.4 기동 배너에 `Seal Type` 줄이 없다 — seal 종류는 seal-status `type`으로.
  7. OCI CLI `svc-verify` 재인증(`oci session authenticate`) 때 세션 키 passphrase는 **N/A**(저장하지 않음) — passphrase 오류가 나면 재인증부터.
  8. 정례 `tofu -chdir=infra/vault plan`은 **sudo 불요**(auth backend refresh = `sys/mounts/auth/<path>` 읽기) — read 전용 정책 토큰으로 가능(경로 목록은 `infra/vault/main.tf` 주석). 설계 문서의 "sys/auth sudo 필요" 문구는 정정 대상.
  9. 재init 순서는 **PVC → pod**(`delete pvc --wait=false`가 Terminating으로 대기 → `delete pod`가 해제 → STS가 새 PVC로 재생성; 강제 종료 금지) — R0 게이트 전 항목이 성립할 때만(런북 §11-b).
- **미확인·인계**: VD-24(복원 뒤 recovery key·root 토큰 유효성, T048 이후) · VD-16(`vault_core_unsealed` 60s×5, T098) · VD-08 라이브 파드 config-checksum 어노테이션 대조(다음 설정 변경 때) · **converge**: ADR 0010 §4/§6 정정(sealed 대기 → 재시작 시 CrashLoop · 삭제 유예 30일 → Pending Deletion 즉시 불능 · break-glass는 2.0에서 유효 토큰 요구 · ⑥ revoke 시점) → **ADR 0011** · T045 root 시드 + **revoke 보류**(D4) · T084 OIDC `admin` + 관리 경로 승격 · T098 audit-health/`VaultAuditFailure`(FR-040 13개 동결) · T072/T075/T077 sentinel 게이트 2 · T047 validate.sh helm 설치 + `helmCharts[].repo` 허용 목록 · tofu.tests tunnel-1/2 공허 단언(comma 중첩 배열) · discovery Role 동사 축소 후보(차트 하드코딩 5개, 사용 GET+PATCH) · 계약 :79 정정(이 커밋) · 설계 문서 sudo 문구 정정(:132·:263·:980·:1377) · hostnames :59 `8200` 로컬 포트 표기(런북은 18200) · 설계 VD-21의 "노드 A 내부 200/307" 기대값 폐기(AOP Require 하 무인증서 프로브는 000이 정상) · 런북 본문의 실측 대기 표식 1건(VD-24).

### T045 — External Secrets Operator 2.0 · ClusterSecretStore · kv 시드 · 수동 Secret 인수 (2026-09-17 ~ 09-22 완료)

> **완료(2026-09-22).** G1 → G1p → G2 → G2r → OP1(시드) → DR1(드릴) → G3(DNS 토큰 인수) → G4(터널 토큰 인수 판정 + 파드 1개 드릴) → G5(문서·하네스·체크). **이연 범위(설계 D10-④)**: Access 서비스 토큰 4경로(`web-bff` dev·prod · tester 2종 — T077 · T092) · `kv/platform/grafana-cloud`(T098) · `kv/platform/oci/s3`는 시드했으나 **키 쌍 정합 미증명**(T053 백업 복원이 첫 증명). 설계 대비 편차: 하네스 게이트 `argo-4`는 US3의 데이터 자원(CNPG `pg-main` · Strimzi `Kafka`/`KafkaNodePool` · Dragonfly PVC · 운영자 CRD — T052 · T053 · T055 · T057)이 없어 T045에서 PASS할 수 없다(설계 단계 11 정정 · 막는 과제를 T056으로 적었던 것은 2026-10-06 T049에서 정정).

- **설계**: `specs/003-platform-foundation/design/t045-design.md`(§2.14 = 사용자 확정 정본 — D2 store 분리 · D3 `platform/secrets` 단일 소유(DNS·터널 2장) · D4 두 ES 모두 `Orphan`+`Retain` · D6 flannel `/32` add-only(머지 전 실측) · D10 시드 범위 축소). PR 분할 `M0 → G0 → G1 → G1p → G2 → G2r → DR1 → OP1(시드) → G3 → G4 → G5`.
- **코드(gitops, squash)**: **#23** `d562bd9`(G0 — AppProject `sourceRepos`에서 external-secrets helm repo 줄 삭제 + cloudflared README ⑨의 옛 "Secret 삭제 → rollout restart" 절차 폐기; 2026-09-17) · **#24** `c227d3a`(G1 — ESO 2.10.0 kustomize `helmCharts` 인플레이트 · 3트리 replicas 1 · `nodeSelector role: platform` · 이미지 인덱스 digest 병기 · CRD 25장 `Delete=false,Prune=false` · SA 5 `eso-*` · `eso-ca-reader` Role/RoleBinding(ns `data`) · README; 머지 2026-09-17 20:08 KST = 11:08Z) · **#25** `16ab0c6`(G1p — `external-secrets` `allow-apiserver-webhook`에 `10.42.0.0/32` add-only · validate `5.6 POL-webhook-src`(원본+렌더) · 정책 README 정정; 머지 2026-09-18 10:3x KST) · **#26** `6122be6`(G2 — `platform/secret-stores/` ClusterSecretStore 5장 + Application `platform-secret-stores`(wave 15) + validate 검사 `9 CSS`; 머지 2026-09-18) · **#27** `e42329c`(G2r — 차트 values `rbac.serviceAccountTokenCreate: false` + ns `external-secrets` Role `eso-token-create`(`serviceaccounts/token` create, `resourceNames` = SA 5); 머지 2026-09-18 18:34 KST) · **#28** `22f96c3`(G3 — `platform/secrets/` 배달자 + Application `platform-secrets`(wave 18) + `secrets/cert-manager/` DNS 토큰 인수 ES + validate 검사 `7.3 WAVE-secrets-base`(단일 소유); 머지 2026-09-21) · **#29** `06eb8584e2b9618ddd17175c91ebdafb057776ba`(G4 — 터널 토큰 인수 ES 및 운영자 블록 인계 문서; head `6882d47`을 운영자 승인 뒤 squash 머지, 2026-09-22 04:59:02Z = 13:59:02 KST) · **#30** `4b7003a`(G5 문서 — `platform/cert-manager-issuers/README.md` §11을 인수 완료 사실로 정정 · "G3 뒤 staging 재발급·다음 갱신 성공은 미확인"을 명시; README만 변경 · 렌더 바이트 동일; 머지 2026-09-22 06:24:19Z = 15:24 KST, 반영 뒤 root·관련 Application 5개 `4b7003a` Synced/Healthy).
  **코드(모노레포)**: `c876d0d`(M0 — 계약 gitops-repo.md: 컴포넌트 21 · `secret-stores` 15 · `secrets` 18 · 인수형 ES 규약 `Orphan`+`Retain`+`refreshPolicy: Periodic`+`template.metadata: {}` · 인수 해제 절차; hostnames-and-access.md break-glass = OCI CLI 임시 22 규칙) · `2f5aacf`(M1 — 하네스 `np-set-5`를 값 검사로 강화: 주소는 노드 객체에서 유도(role=platform+control-plane · InternalIP · podCIDR 네트워크 주소), webhook 3 ns = {private, flannel} 정확 일치 · vault = {private} · ports 집합 · endPort 금지) · `23b680b`·`b1e9017`·`fed6f54`·`355f938`(설계·빌드 노트) · `a7ed42b`(학습 로그 1일차) · `e9b41e2`·`850f43d`·`92843f1`(계약·설계 정정 — 아래 「뒤집힌 전제」) · `f86ad88`(G2r 판정) · `88d9289`+`38ddba3`(운영자 블록 v2 정본을 `specs/003-platform-foundation/design/t045-blocks/`에 보존 — `op1-seed.ps1` · `kv-correct.ps1` · `dr1-drill.ps1` · `dr1-kv-cleanup.ps1` + 엄격 하네스 `harness.ps1` 58/58 + `CHANGES.md` + 대조군 `original/`) · `996d4ab`(OP1·DR1 기록) · `1b17bfe`(`g3-capture.ps1` · `g3-gate.ps1` — gitops README §2에서 그대로 추출, dot-source 실행) · `96a4aba`(G3 기록) · `6432364`(학습 로그 2일차) · `27f90dd`(하네스 `eso-1` 강화 + `eso-4` 신설) · `2752afd`(계약 — 배달자 kustomization 변환 키 금지) · `822de62`(설계 정정 — env는 컨테이너 시작 시마다 재판독) · `bc229cc`(학습 로그 3일차) · `2cb0a9d`·`9192bb3`(G4 블록 5라운드 검증판·검증 보고·인계 문서 보존) · `0a2251a`(G4 블록 분리 — `g4-adopt.ps1` 읽기 전용(쓰기 0건) · `g4-drill.ps1` 신설 · 하네스 122 · 변이 223).
- **게이트·실측**(KST, Z 병기):
  - **G0(2026-09-17)**: 머지 뒤 refresh → `platform-argocd` `d562bd9` Synced/Healthy · sourceRepos에 ESO repo 0 · 20/20.
  - **G1 빌드·리뷰**: 렌더 **50장**(차트 43 + SA 5 + Role/RB 2) · 이미지 digest 3 · `role: platform` 3 · CRD 25 · sync-options 25 · kubeconform Invalid 0(Skipped 25 = CRD) · validate 18/0 · gitleaks 0. 4렌즈 리뷰 + 반증 검증 → 지적 16 전부 주석·README(매니페스트 값 0): `charts/` 캐시 키 = `<name>-<version>`(bump = 즉시 pull, 같은 버전 재푸시만 가려짐 — cert-manager README §3의 같은 서술은 미정정 인계) · RBAC는 Secret 객체 단위(`eso-ca-reader`는 `ca.key`까지 get — 통제는 validate 3.4·T031) · 전역 `serviceaccounts/token create` = **클러스터 admin 등가**(`argocd-application-controller` `*/*/*`) · G2r이 닫는 것은 TokenRequest 경로뿐(전역 secrets create+get의 레거시 SA 토큰 경로는 남음) · PowerShell은 쉼표 토큰 중간 작은따옴표를 안 벗김(`-o` 값 전체 인용) · 차트 tgz sha256 `b96e948f…7d1418` 대조 기록.
  - **G1 머지(20:08 KST = 11:08Z)**: 머지 직후 `Synced Healthy`는 **옛 리비전** 기준(리비전을 함께 볼 것) → refresh → repo-server 동시 렌더 `helm pull --untar … already exists` ComparisonError **2회 재시도 후 성공**(자동 수렴) → `c227d3a` Synced/Healthy · 리소스 50 전부 Synced · deploy 3 Ready 1 · 파드 3 노드 A · restart 0 · imageID digest 3개 일치 · CRD 25 `Delete=false,Prune=false` · `eso-ca-reader` SA=external-secrets, Role/RB=data · 20/20. **VD-9 PASS**(8081 프로브가 정책에 없어도 Ready). **VD-5 PASS**(11:11Z·11:17Z·11:27Z Synced, history 1건, restart 0 → cert-controller의 caBundle·Secret 채움과 selfHeal이 싸우지 않음 — `ignoreDifferences` 불요, D8 확인).
  - **G1 운영자 게이트**: `caBundle` 길이 **1596**(webhook 설정 2장) · **VD-1 양성** `ClusterSecretStore` dry-run `exit=0` + `created (server dry run)` · **VD-1 음성 대조** `data` 없는 ES → `exit=1` + `admission webhook "validate.externalsecret.external-secrets.io" denied the request: either data or dataFrom should be specified`(= webhook 도달 증명) · **VD-7** `selfsubjectrulesreviews create` yes(`system:basic-user`) · `get secret/pg-main-ca -n data` yes · `list secrets -n data` **no**(resourceNames + list 무효) · dry-run 잔존 0.
  - **실측 사실**: admission이 **G1p 이전에 이미 PASS** — API 서버와 ESO webhook이 같은 노드 A라 flannel 출발 주소 없이 도달(kube-router LOCAL 예외). G1p는 기능 복구가 아니라 계약 준수 + 파드 이동 대비 선제 적용. **노드 간 webhook 경로는 미실측**(D6-④).
  - **G1p 머지 전 실측(2026-09-18 10:2x KST, 노드 A)**: `ip -4 -o addr show flannel-wg` → `inet 10.42.0.0/32` · `.spec.podCIDR` `10.42.0.0/24` · `ip route get 10.42.1.14`(cert-manager webhook, 노드 B) → `dev flannel-wg src 10.42.0.0` → **세 값 일치, `/32` 확정**. 참고: `ip route get 10.42.0.31`(ESO webhook, 같은 노드) → `dev cni0 src 10.42.0.1`(설계 원문대로 webhook 파드 IP로 확정했다면 **가짜 중단** — 정정됨) · ESO webhook 파드 대상 `KUBE-POD-FW-*` 체인에 `-m addrtype --src-type LOCAL -j ACCEPT` **1행**(코드 근거 → 실물) · conntrack 미설치. `kustomize build platform/policies | kubectl diff -f -` = 객체 1 · ipBlock 1개 추가(+generation).
  - **G1p 머지(10:3x KST)**: `platform-policies` `16ab0c6` Synced/Healthy · 라이브 from = `10.0.7.78/32 10.42.0.0/32` port 10250 · 20/20 · **`np-set-5` FAIL → PASS 전환**(판정) · cluster **28/8/12**(남은 FAIL = argo-4 · eso-1~3 · reloader-1 · backup-1~3(OCI 세션 만료; 유효 시 PASS 확인)).
  - **G2 머지(2026-09-18)**: store 5장 `Ready=True` reason **`Valid`** · Vault 감사 로그에 role별 로그인 기록(= 진짜 로그인 증명) · ESO 로그의 오류 문자열 0행(운영자 전용 확인) · Application `platform-secret-stores` Synced/Healthy.
  - **G2r 머지(2026-09-18 18:34 KST)**: 렌더 diff = ClusterRole `external-secrets-controller`에서 토큰 규칙 6줄 제거 + Role·RoleBinding 추가뿐 · 렌더 전체에서 `serviceaccounts/token` **1건**(Role만, ClusterRole 4개에는 없음) · ESO Deployment spec 불변(재시작 0). **노출 창 = G1 머지(2026-09-17 20:08 KST) → 이 머지(18:34 KST) ≈ 22.5시간.** 판정은 5분 관찰이 아니라 **3일 뒤 store 5장의 `lastTransitionTime`이 최초 Ready 시각 그대로**임을 본 것 = 한 번도 뒤집히지 않았다(더 강한 증거). 잘못 좁혔다면 나왔을 문면 2갈래: vault store 4장 `cannot find secrets bound to service account`(TokenRequest 실패 → 레거시 폴백) · `k8s-data-ca` `cannot create service account token … serviceaccounts/token`.
  - **OP1 시드(2026-09-21, 운영자 실행 · 블록 `op1-seed.ps1`)**: `kv/platform/cloudflare/dns-token`{`token`} v1 03:20:12Z · `kv/platform/cloudflare/tunnel`{`token`} v1 03:20:19Z · `kv/platform/oci/s3`{`access_key`,`secret_key`} v1 03:25:45Z — 되읽기 SHA-256 전부 일치(값은 화면·파일·argv에 나오지 않는다). 출처: dns-token·tunnel은 **라이브 Secret에서 파이프 복사**, oci/s3는 **비밀번호 관리자의 키 쌍을 보안 입력으로** 받았다(K8s Secret이 없다). 형식 판정 `tunnel=True`(base64-JSON{a,t,s}) · `dns-token=False`(형식 제약 없음). 첫 실행은 **클립보드 기록이 켜져 있어 의도대로 fail-closed 중단** — 끈 뒤 재실행. oci/s3 **쌍 정합은 T053(백업 복원)까지 증명 불가**. 미룬 범위: Access 4경로(T077/T092) · grafana-cloud(T098).
  - **DR1 드릴(2026-09-21, 블록 `dr1-drill.ps1` → `dr1-kv-cleanup.ps1`)** — 운영 Secret이 아니라 **테스트 ES/Secret**으로 인수 의미론을 실측했다: ①`Orphan` 인수 = **UID 불변 · 값 불변 · `ownerReferences` 없음** ②ESO가 붙이는 것은 `reconcile.external-secrets.io/managed` 라벨과 `…/data-hash` 어노테이션 **둘뿐**(`created-by`는 `Owner` 신호) ③**ES에 열거되지 않은 키는 인수 순간 삭제된다**(여분 키를 심어 확인) ④**ES를 지워도 Secret은 남는다**(`Retain`) ⑤**Secret을 지우면 재생성은 302초 뒤**(직전 `refreshTime` 03:28:25Z → 새 `creationTimestamp` 03:33:25Z = **다음 5분 주기**이지 즉시가 아니다). 드릴 경로 `kv/platform/test/t045-probe`는 정리 완료.
  - **G3 머지(2026-09-21)**: 머지 **전** 기준값 캡처(`g3-capture.ps1` — 가드 = 아직 인수 전인지(managed 라벨 부재) · 키 집합이 `api-token` 하나인지 → 값 해시·UID 보관) → 머지(= 자동 sync) → 판정(`g3-gate.ps1`): **`OK 값 불변 · UID 불변 · ownerRef 없음`** · 라벨 = `{"reconcile.external-secrets.io/managed":"true"}` 하나 · 어노테이션 = `{"reconcile.external-secrets.io/data-hash":"…"}` 하나(**Argo tracking 미복사**) · ClusterIssuer 2종 `True/True` 유지 · ES `Ready=True` reason `SecretSynced`. 하네스 `eso-1`·`eso-2`·`eso-3` PASS. 새 Application이라 root가 먼저 읽어야 하므로 반영까지 약 2분(3분 넘으면 `annotate app root argocd.argoproj.io/refresh=normal --overwrite`).
  - **G4 인수 판정(2026-09-22, 운영자 입회)**: 머지 전 캡처·PM 해시 일치, 열린 SSH 창 A 대조 OK, OCI DEFAULT 자격 프로브 True를 확인했다. OCI 프로브는 자격 확인이며 실제 변경 권한 증명과는 별개다. 머지 뒤 운영자 `g4-adopt.ps1`은 **198초에 SecretSynced**를 확인하고 **값·UID 불변 · ownerRef 없음 · managed 라벨 · data-hash 있음 · Argo tracking 미복사 · ES 단일 소유 · 파드 불변 PASS**, **클러스터 변경 0건**으로 끝났다.
  - **G4 인수 뒤 독립 조회(agent-view)**: root/platform-secrets/platform-cloudflared 모두 `06eb858`에서 **Synced/Healthy**. 터널 ES는 **Ready=True / SecretSynced · Orphan / Retain · Periodic 5m**, DNS ES도 **Ready=True / SecretSynced**이며 터널 파드 **2개 Ready · 재시작 0**이다.
  - **G4 드릴(2026-09-22 05:25Z = 14:25 KST, 운영자 입회 · 블록 `g4-drill.ps1` 1회)**: 실행 전 컨트롤러가 블록 전문·하네스(122/122)·라이브 상태를 독립 확인하고 진행을 판단했다. 게이트: 창 A boot_id 대조 OK · OCI DEFAULT True · 단어 `go` · 입력 preHash·preUid 대조 PASS · ES `Ready/SecretSynced` · data-hash 있음 · 파드 2개 Ready → **지울 파드 이름을 운영자가 타자**(두 파드의 `startTime`이 같아 이름 Ordinal로 `…-vffcp`(노드 B)가 대상, `…-rs8j5`(노드 A) 잔존) → 단어 `drill` → 삭제 직전 값·UID·파드 재확인. **결과: 삭제 1건(`…-vffcp`) → 새 파드 `…-8dfhh`(노드 B) Ready · 로그에 `Registered tunnel connection` · 남은 파드 서명 불변(재시작 0) · `kubectl get nodes` Ready 2 · `ssh ssh-a` 새 연결 성공.** 이벤트: 05:25:32Z 옛 파드 Killing → 05:25:33Z 새 파드 생성 → `FailedScheduling`(옛 파드가 종료되는 동안 required anti-affinity로 대기) → 05:26:03Z Started. 드릴 뒤 agent-view 재조회: 파드 2개 Ready · Deployment 2/2/2 · 터널 ES 05:26:12Z SecretSynced · Application Synced/Healthy. 하네스 cluster **32 PASS / 5 FAIL / 12 SKIP — `eso-1`~`eso-4` 전부 PASS**(`eso-4`가 머지 전 기대 FAIL에서 PASS로 전환 · 남은 FAIL = argo-4(US3 데이터 자원 — T052 · T053 · T055 · T057) · reloader-1(T046) · backup-1~3(OCI 조회 세션 만료)). **두 번째 파드는 교체하지 않았다**(남은 커넥터는 T039 시작분 그대로 — 다음 교체는 T046/T084).
  - **드릴 중 블록 결함 1건(안전 영향 없음 · T084 재사용 전 수정)**: 새 파드가 스케줄 대기(Pending)인 동안 파드 행이 `이름|||`(재시작 수·시작 시각·Ready 조건이 비어 있음)로 나오는데, 블록의 행 형식 검사가 이것을 "조회 실패 — **터널 순단일 수 있다**"는 경고로 두 번 분류했다. 처리 자체는 안전 쪽(남은 파드 미접촉 · 기한까지 계속 대기)이었지만 문면이 운영자를 오도한다. 모의 하네스는 항상 완전한 행만 돌려줘서 재현하지 못했다 → Pending 행을 "아직 Ready 아님"으로 분류하고 시나리오를 추가한다.
- **뒤집힌 설계 전제 2건(소스 판독 → 계약·설계 정정)**: ①**root sync는 store wave에서 기다리지 않는다** — Argo v3.5.2는 첫 operation만 실패하고 retry부터는 `ApplyOutOfSyncOnly`로 이미 만들어진 CR을 건너뛴다. 남는 것은 root **health**가 Degraded라는 표시뿐이고, 진짜 대기점은 health가 Progressing으로 남는 Vault(wave 10)다. ②**`serviceAccountRef.namespace`를 생략한 vault store는 `ValidationUnknown`이 아니라 로그인 한 번 없이 `Ready=True`/`Valid`가 된다**(referent 인증). 그래서 판정은 상태만이 아니라 **spec의 namespace·audiences**와 **Vault 감사 로그**로 한다(하네스 `eso-1`이 이것을 본다). `ValidationUnknown`은 kubernetes provider의 권한 조회 실패에서만 나온다.
- **그 밖의 확정 사실**: `Delete=false` 어노테이션이 붙은 ES는 **Application cascade에서 빠진다**(Argo `shouldBeDeleted`가 리소스 어노테이션을 먼저 읽는다) → 인수 해제 = revert → **Argo 반영 확인**(`requiresPruning`) → `kubectl delete externalsecret`(ESO 컨트롤러 Running · webhook Ready · finalizer 필요) → Secret 잔존 확인. 인수 뒤 **회전은 kv를 먼저** 바꾼다(Secret만 바꾸면 ≤5분에 kv 값으로 되돌아간다). gitops CI `validate` 워크플로는 **T003 골격이라 `tests/validate.sh`를 부르지 않는다**(오늘은 gitleaks만) → T047까지 강제 수단은 PR 전 로컬 실행과 리뷰다.
- **git 밖 라이브 상태**: ESO 2.10.0 파드 3개(노드 A) · CRD 25 · webhook `failurePolicy: Fail`(ESO CR만 가로챔) · ClusterSecretStore **5장 `True/Valid`** · ExternalSecret **2장**(DNS·터널 모두 `Ready=True / SecretSynced`, G4 드릴 뒤 조회) · cloudflared 파드 2개 Ready(노드 A 1개는 T039 시작분 그대로, 노드 B 1개는 G4 드릴이 교체 — 인수된 Secret으로 시작해 터널 등록 확인) · 토큰 발급은 ns `external-secrets` Role `eso-token-create`로 한정(전역 규칙 없음). **남는 잔여 위험**: 컨트롤러가 전역 `secrets` create+get을 갖는 한 "SA 토큰 타입 Secret을 만들어 레거시 토큰을 얻는" 경로는 남는다(audience가 없어 Vault 우회에는 못 쓰지만 K8s API 쪽 위험 — 이 종류 오퍼레이터의 고유 위험).
- **절차 메모(다음 사람이 반드시 읽을 것)**:
  1. 머지 직후 `get app … sync.status`만 보면 옛 리비전의 Synced가 나온다 — **`.status.sync.revision`을 함께** 본다.
  2. `kubectl diff`(Windows): `kustomize`는 스크래치패드 `bin` 경로로, `diff`는 `C:\Program Files\Git\usr\bin`을 **PATH 끝에** 붙인다(`KUBECTL_EXTERNAL_DIFF`는 공백 경로에서 잘린다). 차이가 있으면 exit 1이 정상.
  3. 값 확정용 `ip route get`의 대상은 **다른 노드의 파드**다 — 같은 노드 파드는 `cni0`를 타고 `src`가 브리지 주소라 flannel 주소와 다르다.
  4. agent-view 토큰은 8h · OCI `svc-verify` 세션 토큰은 60분 — 긴 세션에서는 만료를 예상하고 재발급/`oci session refresh`.
  5. 운영 명령을 README에 옮길 때 bash → PowerShell 인용 규칙이 다르다(`-o custom-columns=…` 값 전체를 작은따옴표 한 쌍으로).
  6. **시크릿을 다루는 운영자 블록은 통째로 실행돼도 안전해야 한다**(T044 init 산출물 유실 사고 — §3 T044 절). v2 규약: 최상위 `& { … }` 한 문 · 빈 줄 0 · **파일에서 실행**(`& <경로>`) · 사람 동작마다 정지점(`FlushInputBuffer()` + 타자 단어, 빈 Enter 불통과) · 되읽기는 JSON(`vault kv get "-format=json"`) + SHA-256 Ordinal 비교 · 정규식은 `\A…\z`(`^…$`는 줄 단위) · `finally`는 자격 정리 먼저, 그다음 `Write-Host`/`Write-Warning`만 · 첫 쓰기는 `"-cas=0"` · 실패는 fail-closed(변수 보존). 정본은 `specs/003-platform-foundation/design/t045-blocks/`이고, 모의 하네스로 변이 시험을 통과시킨 뒤에만 운영자에게 준다.
  7. PowerShell에서 `"$k:"`는 **파스 오류**다(드라이브 한정자로 읽는다) — `${k}:`로 쓴다.
  8. 한 단계의 판정은 그 단계가 실제로 한 일을 증명하는 것으로 고른다 — "오류 로그 0행"(무엇도 증명하지 않는다)이 아니라 **server-side dry-run 종료 코드 + 생성 메시지 + 음성 대조**, "Ready=True"가 아니라 **reason + spec + 원천 쪽 감사 로그**.
- **미확인·인계**: 노드 간 webhook 경로(다음 컴포넌트 T056 CNPG webhook에서 실측) · T048 webhook 교란 드릴(선택) · cert-manager README §3 `charts/` 캐시 서술 정정(다음 bump) · `platform/README.md` 머리 "빈 뼈대" 현재형(G2에서 정정) · 하네스 np-5-live 안내문의 노드 A 사설 IP 리터럴(정리 여부 판단) · `serviceaccounts/token` 렌더 grep = 1 고정과 CSS·`validate.sh` CI 배선(T047) · oci/s3 키 쌍 정합(T053) · Access 4경로(T077/T092) · grafana-cloud(T098) · Vault root 토큰 revoke와 ADR 0011(T084 뒤) · 레거시 SA 토큰 잔여 위험(완료 보고서).
- **T084(토큰 회전·break-glass 런북)로 넘기는 것**: ①`g4-drill.ps1`의 스케줄 대기 파드 행 오분류 수정 + 과도 상태 모의 시나리오(회전의 파드 교체가 이 블록을 다시 쓴다) ②`kv-correct.ps1` 저위험 항목 — 출처 b(`$pre` 세션 변수)는 G4 v2 블록이 만들지 않아 죽은 경로이므로 문면에서 걷어낸다 · `No value found`(경로 없음)와 조회 실패의 문면 구분 · `vault` CLI PATH 확인 · 머리글에 창 D `KUBECONFIG` 전제 ③Cloudflare 터널 토큰 Refresh의 비가역성(옛 토큰으로 새 연결 불가 — 문서 기준)과 'compromised token' 순서의 실측 ④남은 커넥터(노드 A · T039 시작분)의 교체는 회전 절차의 일부로만 한다(`platform/cloudflared/README.md` ⑨ — 1개씩 · `rollout restart` 금지).

### T046 — Stakater Reloader scoped 모드 · VD-9 실측 (2026-09-22 ~ 09-28)

> **VD-9 판정 PASS(2026-09-28, 사용자 확정) — scoped 모드 확정, 옵션 B(전역 감시 + 네임스페이스 선택자)는 쓰지 않는다.** Secret·ConfigMap이 바뀌면 `reloader.stakater.com/auto` 어노테이션을 단 워크로드만 롤링 재시작한다. 감시 ns = `identity`·`jt-dev`·`jt-prod`(+ 릴리스 ns `reloader`). **`cloudflared`는 감시하지 않는다**(터널 커넥터는 수동으로 1개씩 교체한다 — T045 G4). 어노테이션을 다는 것은 소비자 태스크(T072 · T080 · T082)다.
>
> **완료(2026-09-29).** G1(#31) → VD-9 실측 → G2(#32) → 시험 대상 삭제 → 마무리 검사. 마무리 검사는 병합된 gitops main `82dd85e`에서 **한 번** 돌렸다: 자기검사 전체(필터 없음) **69 케이스 · 실패 0** · 실제 트리 validate **PASS 26 · FAIL 0**(WARN 4는 `platform/system-upgrade`의 기존 digest 경고) · 하네스 `reloader-1`·`reloader-2` PASS · 모노레포 run-all ALL PASS.

- **설계**: `specs/003-platform-foundation/design/t046-design.md`(D1–D10 · §8 VD-9 결과) · 출력 원문 `t046-vd9-evidence.md`. 계약 `contracts/gitops-repo.md`의 `platform/reloader/` 항목과 §validate.yml 4 「(T046)」 두 줄.
- **코드(gitops, squash)**: **#31** `f5a2d86`(G1 — 차트 2.2.16(appVersion v1.4.21) kustomize `helmCharts` 인플레이트 · `watchGlobally: false` + `namespaces` 3 · `reloadStrategy: annotations` · 이미지 인덱스 digest 고정 · 일시 시험 대상 `jt-dev/vd9-probe` · AppProject `sourceRepos`의 stakater 줄 삭제 · validate 검사 `10 REL`과 `7.4 APP-source` · 자기검사 부분 실행 필터; 머지 2026-09-28 08:34:44Z = 17:34 KST) · **#32** `82dd85e`(G2 — 시험 대상 제거 · `REL_KINDS` Deployment 1(합계 12) · README §3을 판정 기록으로 바꿈; head `f109ee1`을 squash 머지, 2026-09-28 10:22:11Z = 19:22 KST).
  **코드(모노레포)**: `378f7f6`(M0 계약·설계) · `42f3cd5`(하네스 `reloader-2`) · `73e47a8`(설계 F5 정정) · `c944557`·`16344df`·`8702b8b`(계약 — 인자 목록 정확 일치 · Application source 덮어쓰기 금지 · 한계 명시) · `9de512b`(`reloader-2` 정확 일치) · `39bd4f3`(2일차 기록).
- **게이트·실측**(UTC, KST 병기):
  - **G1 빌드·검증**: 렌더 13장(ServiceAccount 1 · Deployment 2 · Role 5 · RoleBinding 5) · ClusterRole·ClusterRoleBinding 0 · validate PASS 26 · FAIL 0. 독립 리뷰(low 5) → 적대적 검증(지적 21) → 범위를 좁힌 재검증(6)까지 반영. 매니페스트 렌더는 첫 리뷰 시점과 바이트 동일했다(바뀐 것은 검사·픽스처·문서).
  - **G1 머지 → 반영**: 머지 08:34:44Z → Argo 자동 동기화 **08:42:58Z**(약 8분 — 폴링 주기를 기다렸다). `platform-reloader` `f5a2d86` Synced/Healthy · Reloader 파드 Running · 시험 대상 Available. 머지 전 확인: 클러스터 워크로드 19개 중 Reloader 어노테이션 보유 0 → 머지로 재시작되는 기존 워크로드 없음.
  - **판정 ①(08:43:44Z, agent-view)**: `app=Synced/Healthy/f5a2d86…` · `rev=1` · `available=True` · `last-reloaded-from=[]`. 기준값 `baseHistMax=0` · `baseOpStart=2026-09-28T08:42:59Z` · `baseAuto=true` · `baseHeal=1`.
  - **판정 ⑥(08:44:01Z, agent-view)**: Role 5 · RoleBinding 5 · Deployment 2 · ServiceAccount 1 · **ClusterRole 0 · ClusterRoleBinding 0** · 합계 13 · 시작 로그 `Watching scoped namespaces: identity, jt-dev, jt-prod, reloader` 1줄 · 전역 모드 경고 0줄 · 감시 컨트롤러 8개 = configmaps·secrets × ns 4 정확히. 컨테이너 인자 `["--log-level=info","--namespaces=identity,jt-dev,jt-prod,reloader","--reload-strategy=annotations"]` · 이미지 digest 일치.
  - **단계 2(운영자, 09:11:41Z = 18:11:41 KST)**: Secret `jt-dev/vd9-probe` 값 1회 변경 → `probe=djI=`(더미 값).
  - **단계 3(운영자, 5분 관찰)**: 표본 6개 — 18:13:29 · 18:14:07 · 18:14:45 · 18:15:22 · 18:16:00 · 18:16:37 KST, 전부 `rev=2 app=Synced/Healthy opStart=2026-09-28T08:42:59Z`. ReplicaSet 2개(옛 것 `replicas=0`) · `last-reloaded-from` 있음 · `opStart` = 기준(새 operation 0건) · `autoHealAttemptsCount` 1 = 기준 1 · `histMax` 0 = 기준 · 재적재 로그 1줄 → ③④⑤ 항목 전부 OK. **`표본` 줄은 FAIL**(첫 표본 t0 + 108초 — 기준 60초 이내. 단계 3을 늦게 시작했다). 표본 간격은 약 37초였다(30초 대기 + 터널 너머 조회 3회).
  - **보조 관찰(agent-view, 읽기 전용 · 10초 간격)**: 머지 직후부터 계속 돌렸다. t0 − 34초 ~ t0 + 341초 구간 38표본 · 조회 실패 0. `rev=1`(t0 − 4초) → `rev=2`(t0 + 6초) → 이후 전부 `2` · 전 표본 `Synced/Healthy` · `opStart`·`heal` 불변. 구간 밖도 같다 — 변경 전 25분(204표본)은 전부 `rev=1`, **변경 뒤 39분(232표본)은 전부 `rev=2`** 이고 새 operation이 없었다(그 뒤는 조회 토큰 만료로 관찰 종료). 원문은 `specs/003-platform-foundation/design/t046-vd9-evidence.md`.
  - **판정의 유효성을 받치는 조회**: `status.reconciledAt` = 09:18:18Z(> t0)에서 `Synced` — Argo가 변경 **뒤에** 다시 비교한 결과다. Deployment의 필드 관리자 기록 = `argocd-controller`(Apply 08:42:59Z) → `Reloader`(Update 09:11:41Z) → kube-controller-manager(09:11:42Z): Reloader 뒤에 Argo의 적용이 없다. ns 이벤트 = `Reloaded` 1 · scale up 1 · scale down 1. Application health 전환 시각 09:11:42Z(롤아웃이 1초 안에 끝나 `Progressing`은 어느 표본에도 잡히지 않았다).
  - **판정 확정**: 절차의 문면("전부 OK여야 PASS")으로는 운영자 실행 단독은 PASS가 아니다. 빈 구간(t0 ~ t0 + 108초)을 보조 관찰이 덮었고 결과가 같아 **합산 증거로 PASS**(사용자 결정 2026-09-28).
  - **G2 머지 → 시험 대상 삭제(운영자, 2026-09-28 19:22 KST 이후 — 출력에 시각이 없어 분 단위는 기록하지 못했다)**: 머지 뒤 `platform-reloader` = `OutOfSync/Healthy/82dd85e…`(Git에서 사라진 시험 대상이 "지워야 할 객체"로 남는다 — `prune: false`라 Argo는 지우지 않는다. 예상한 상태다) → `kubectl -n jt-dev delete deployment vd9-probe` → `deployment.apps "vd9-probe" deleted` → `kubectl -n jt-dev delete secret vd9-probe` → `secret "vd9-probe" deleted` → `platform-reloader` = **`Synced/Healthy`**. 쓰기는 이 두 줄뿐이다. 되돌릴 일이 생기면 Secret을 먼저 만든 뒤 revert한다(Secret 없이 시험 대상이 돌아오면 파드가 `CreateContainerConfigError`로 멈춘다).
  - **삭제 뒤 최종 상태(2026-09-29 01:15Z = 10:15 KST, agent-view)**: Application 22개 전부 `Synced/Healthy` · 리비전 `82dd85e` · ns `jt-dev` 워크로드 0 · Reloader 파드 1개 Running(노드 A · 재시작 0 · 머지 때 뜬 그 파드). 상시 점검 명령(아래) 실행 결과 = Role 5 · RoleBinding 5 · **Deployment 1** · ServiceAccount 1 · ClusterRole 0 · ClusterRoleBinding 0 · **합계 12** · scoped 1 · 전역 모드 경고 0 · 컨트롤러 8 — 전 항목 OK.
  - **과제 문구 그대로의 확인(운영자, admin)**: `kubectl get clusterrole,clusterrolebinding -o name` 중 `reloader`가 든 이름 **0개**. (agent-view는 클러스터 범위 RBAC 객체를 조회할 수 없어 하네스는 Application `status.resources`로 본다 — 이름이 달라도 잡는 쪽이다.)
  - **하네스(2026-09-29, agent-view)**: cluster **34 PASS / 4 FAIL / 12 SKIP** — **`reloader-1`(Deployment Available) · `reloader-2`(ClusterRole·ClusterRoleBinding 0 / `status.resources` 12 · Role `reloader-role` ns 집합 정확 일치 · 컨테이너 1개 · `command` 없음 · 인자 목록 정확 일치) 둘 다 PASS**(배포 전 기대 FAIL에서 전환). 남은 FAIL = `argo-4`(US3 데이터 자원 전 PASS 불가 — T052 · T053 · T055 · T057) · `backup-1`~`3`(OCI 조회 세션 만료 — 세션이 유효하면 PASS였던 항목). ingress 12/0/0 · infra 61/0. 모노레포 `tests/run-all.ps1` exit 0 · ALL PASS.
- **실측으로 확정한 사실**:
  1. **Server-Side Diff 아래에서 Argo는 Reloader가 넣은 파드 템플릿 어노테이션을 드리프트로 보지 않는다**(설계의 가설 → 실측). `ignoreDifferences`와 `reloadStrategy: env-vars`는 필요 없다.
  2. **머지 직후 selfHeal이 1회 돌았다 — Reloader와 무관하다.** 첫 전체 동기화 1초 뒤 Deployment 두 장만 대상으로 한 부분 동기화(`operation.sync.resources` 2항목 · `autoHealAttemptsCount=1`). 생성 직후의 일이고 그 뒤 28분간 새 operation이 없었다. 그래서 selfHeal 판정은 count의 절대값이 아니라 **기준과의 비교**로 한다.
  3. selfHeal은 부분 동기화라 `status.history`에 남지 않는다 → `status.operationState.startedAt`으로 본다. JSON 키는 `autoHealAttemptsCount`다(Go 필드 이름과 다르다 — 없는 키를 조회하면 빈 출력 + exit 0).
  4. Reloader는 기동할 때 자기 ns에 ConfigMap `reloader-meta-info`를 만든다 → `platform-reloader`에 `OrphanedResourceWarning`(1건)이 붙는다. sync·health에는 영향이 없다. 지우지 않는다.
  5. 재적재 로그 형식: `msg="Changes detected in '<이름>' of type 'SECRET' in namespace '<ns>'; updated '<이름>' of type 'Deployment' in namespace '<ns>'"`. 같은 문구가 Deployment 이벤트(reason `Reloaded`)로도 남는다.
  6. 권한: ServiceAccount 하나가 감시 ns 3곳(개발·운영·신원)의 Secret을 전부 읽는다 — 환경 경계를 가로지르는 것이 이 컴포넌트의 실제 비용이다(설계 D3).
- **상시 점검 명령(읽기만 · agent-view 가능)** — kind별 개수와 시작 로그(실제로 감시하는 ns)를 본다. 하네스 `reloader-2`는 권한·인자는 보지만 개수와 로그는 보지 않는다. gitops README의 판정 ⑥ 명령에서 기대 개수만 시험 대상 제거 뒤 값으로 바꿨다.

  ```powershell
  $ErrorActionPreference = 'Stop'
  function kq { $o = kubectl @args; if ($LASTEXITCODE -ne 0) { throw "kubectl $args → exit $LASTEXITCODE — 판정 불가" }; (@($o) -join "`n").TrimEnd() }
  function okf([bool]$c) { if ($c) { 'OK' } else { 'FAIL' } }
  $kinds = @((kq -n argocd get application platform-reloader -o 'jsonpath={range .status.resources[*]}{.kind}{"\n"}{end}') -split "`r?`n" | Where-Object { $_ -ne '' })
  $want = [ordered]@{ Role = 5; RoleBinding = 5; Deployment = 1; ServiceAccount = 1; ClusterRole = 0; ClusterRoleBinding = 0 }
  foreach ($k in $want.Keys) {
    $n = @($kinds | Where-Object { [string]::Equals($_, $k, [StringComparison]::Ordinal) }).Count
    '{0} = {1} (기대 {2}) {3}' -f $k, $n, $want[$k], (okf ($n -eq $want[$k]))
  }
  '합계 = {0} (기대 12 — 표 밖의 kind가 있거나 빠지면 FAIL) {1}' -f $kinds.Count, (okf ($kinds.Count -eq 12))
  $log = @((kq -n reloader logs deploy/reloader) -split "`r?`n")
  $scoped = @($log | Select-String -CaseSensitive -Pattern 'msg="Watching scoped namespaces: identity, jt-dev, jt-prod, reloader"$').Count
  $allNs = @($log | Select-String -CaseSensitive -SimpleMatch 'will detect changes in all namespaces').Count
  $ctrl = [string[]]@($log | Select-String -CaseSensitive -Pattern 'msg="Starting Controller to watch resource type: (configmaps|secrets) in namespace: ([a-z0-9-]+)"$' | ForEach-Object { $_.Matches[0].Groups[1].Value + '/' + $_.Matches[0].Groups[2].Value })
  $wantCtrl = [string[]]@(foreach ($t in 'configmaps', 'secrets') { foreach ($n in 'identity', 'jt-dev', 'jt-prod', 'reloader') { "$t/$n" } })
  [Array]::Sort($ctrl, [StringComparer]::Ordinal); [Array]::Sort($wantCtrl, [StringComparer]::Ordinal)
  'scoped = {0} (기대 1) {1}' -f $scoped, (okf ($scoped -eq 1))
  'all-ns = {0} (기대 0) {1}' -f $allNs, (okf ($allNs -eq 0))
  'controller = {0}개 [{1}] (기대 8 = configmaps·secrets × identity·jt-dev·jt-prod·reloader) {2}' -f $ctrl.Count, ($ctrl -join ' '), (okf ([string]::Equals(($ctrl -join ' '), ($wantCtrl -join ' '), [StringComparison]::Ordinal)))
  ```

  시작 로그는 파드가 오래 돌아 로그가 회전하면 사라진다 — 그때 `scoped = 0`은 감시 범위가 바뀐 것이 아니라 **판정 불가**다(파드를 다시 띄운 직후에 본다).
- **감시 ns를 늘릴 때**(소비자가 새 ns에 생기면): 계약(감시 목록) → gitops `platform/reloader/kustomization.yaml`의 `namespaces` + validate `REL_WATCH_NS` + 픽스처 → 하네스 `reloader-2`의 기대 목록 순서로 함께 고친다. 목록 밖 ns의 워크로드에 어노테이션을 달면 **아무 일도 일어나지 않는다**(오류도 없다).
- **절차 메모**:
  1. **머지 뒤 반영까지 최대 약 8분이 걸렸다**(폴링). 그 사이 `Synced/Healthy`는 옛 리비전 기준이다 — `.status.sync.revision`이 머지 커밋인지 함께 본다.
  2. **"변경 뒤 60초 안에 관찰 시작"은 사람 손으로는 빠듯하다.** 변경 명령과 관찰 명령 사이에 출력을 읽는 시간만으로 108초가 지났다. 다음에 같은 형태의 실측을 할 때는 **관찰을 먼저 시작해 두고**(변경 전 표본이 대조군이 된다) 그 위에서 변경한다 — 이번의 보조 관찰이 그 방식이었다.
  3. **도구를 임시 폴더에 두지 않는다.** 실측 도중 임시 폴더의 도구 디렉터리(kustomize · yq · gitleaks · kubeconform)가 외부 정리로 지워졌다(증거 파일은 남았다). 공식 릴리스에서 다시 받아 SHA-256을 대조한 뒤 저장소의 gitignore된 `.superpowers/bin/`에 두었다(kustomize 5.8.1 · yq 4.53.6 · gitleaks 8.30.1은 같은 버전, kubeconform은 최신 0.8.0 — 지워진 것의 버전은 기록이 없었다).
  4. 검사 실행 방식: 반복 중에는 `VALIDATE_TESTS_ONLY`로 영향 받는 케이스만, 필터 없는 전체 자기검사는 태스크 마무리에 한 번(CI에서는 부분 실행이 거부된다). 전체 실행은 **약 1시간**이 걸린다(2026-09-29 실측 09:44 → 10:43, 이어서 validate 10분 — 하네스를 같이 돌리면 더 느려진다). 세션이 끝나 가는 시점에 시작하지 않는다 — 09-28 저녁의 첫 실행은 59/69에서 세션과 함께 끊겨 다음 날 처음부터 다시 돌렸다.
  5. `prune: false`인 Application에서 객체를 없애는 일은 두 단계다(Git에서 제거 → 머지 → **`OutOfSync`가 정상** → 운영자 삭제 → `Synced`). 머지 직후의 `OutOfSync`를 고장으로 읽지 않는다.
- **인계**: **T047** — `tests/validate.sh` CI 배선 · Application source 우회 경로 전수 열거(`kind: List` · `.json`/`.jsonnet` · ApplicationSet) · 전 렌더 교차 검사(Reloader SA를 주체로 하는 RoleBinding) · `/charts/` 제외 범위 좁히기. **T072 · T080 · T082** — 소비자 Deployment에 `reloader.stakater.com/auto: "true"`. **T098** — Reloader metrics 수집(네트워크 정책 매트릭스에 행을 먼저 더한다).

### T047 — gitops CI 배선 · 봇 경로 lint · 렌더링 diff 코멘트 · 검사 확장 · 승인 관문 · 승격 워크플로 (2026-09-29 ~ 10-01)

> **완료(2026-10-01).** gitops PR 다섯(#33 · #34 · #38 · #41 · #42)이 main `e041f41`에 들어갔고, 마무리 검사는 그 커밋의 main push 실행 한 번이다: 전체 검사 **PASS 38 · FAIL 0 · WARN 4**(WARN은 `platform/system-upgrade`의 기존 digest 경고) · 자기검사 **164 케이스 · 실패 0** · job 5분 28초. 모노레포는 `tests/run-all.ps1` ALL PASS(클러스터 · ingress 하네스는 `KUBECONFIG` 없이 SKIP — 이 태스크의 gitops 변경은 `.github/` · `tests/` · 문서뿐이라 렌더가 바뀌지 않았다).
>
> **VD-5 판정: 승인 관문은 동작한다.** 운영 overlay(`apps/*/overlays/prod/**`)를 건드린 PR은 운영자가 Environment `production`의 배포를 승인하기 전에는 required check `prod-approval`이 보고되지 않아 **머지가 거부된다**(운영자 자격의 머지 명령도 — ruleset bypass 0). 승인하면 머지 가능 상태가 된다. 봇(App) 토큰이 이 승인을 줄 수 없다는 것은 문서 근거뿐이다 — 실증은 T115.
>
> **운영자 조치 1건 — 닫힘(2026-10-01 14:57 KST)**: Environment `production`의 관리자 우회를 껐다(`can_admins_bypass: false` — 조회로 대조 · 아래 「상시 점검 명령」 13항목 전부 OK). 과제를 닫을 때는 `true`였다. REST로는 바뀌지 않는 설정이다 — Settings → Environments → production → "Allow administrators to bypass configured protection rules" 해제 뒤 **"Save protection rules"** 까지 눌러야 저장된다. 같은 이름의 Environment가 모노레포에도 있어 저장소를 확인한다(이날 모노레포 쪽이 먼저 꺼졌다 — 그쪽은 필수 검토자 없이 브랜치 정책만 있는 Environment라 관리자도 브랜치 정책을 우회하지 못하게 될 뿐이다 · 더 닫는 쪽).
>
> **과제 문구와 다른 점 1건(결정 D8)**: 승격 PR은 App 토큰이 아니라 **워크플로 토큰**(`GITHUB_TOKEN`)이 연다. App 토큰으로 열면 봇에게 운영 경로를 열어 줘야 하고, 그 토큰이 새면 운영이 사람 없이 바뀔 길이 생긴다. gitops 저장소에는 App 자격을 두지 않는다. `report.md`에 편차로 적는다.

- **설계**: `specs/003-platform-foundation/design/t047-design.md`(사실 F1–F28 · 결정 D1–D8 · §6 converge 인계 표 · §8 승인 관문과 승격 · §9 종료 상태). 계약 `contracts/gitops-repo.md` §validate.yml · §이미지·승격 · §변경 권한.
- **결정(사용자)**: D2 범위 = 넘겨받은 후보 H1–H9 · H13(H10은 문서 · H11 · H12는 converge) · D3 ruleset에 선형 이력 + squash 전용 · D4 브랜치 쓰기 제한 + 이벤트 발신자 판정 · D5 자기검사는 main push에서 항상, PR은 `tests/` · `.github/` 변경 시 · D6 PR 생성은 협력자만 + 외부 기여자 실행은 항상 승인 · D7 승인 관문의 범위 = 운영 overlay · D8 승격 PR은 워크플로 토큰(D1 "운영자가 연다"를 대체).
- **코드(gitops, squash)**:
  - **#33** `fda5a72`(G1 · 09-29 17:07 KST) — 검사 6(봇 경로 lint) 단독 실행 `--only-author` · 우회 차단(merge-base 정확히 하나 · hunk 구간 판정 · digest 줄의 제자리 교체 쌍만 · 봇은 로그인과 계정 ID 둘 다로 · PR 작성자와 이벤트 발신자 둘 다로 판정) · ruleset 선언 둘.
  - **#34** `9181e4e`(G2 · 09-29 18:59 KST) — `validate.yml` 배선: 경로 lint는 **`origin/main` 끝의 스크립트**로 PR 코드 실행 전에 · 도구 다섯은 버전 고정 + sha256 대조(워크플로 인라인) · 전체 검사 · 자기검사(D5) · gitleaks 히스토리. 트리거는 main 대상 PR과 main push.
  - **#38** `7675f5f`(G3 · 09-30 11:50 KST) — 렌더링 diff 코멘트: job `render-diff`(권한 없음 · PR 코드를 렌더) → 아티팩트 → job `render-comment`(`pull-requests: write` · PR 코드를 실행하지 않음). Secret의 `data` · `stringData` · 어노테이션 값은 싣지 않는다. 자기검사 flaky 1건 수정 포함.
  - **#41** `ddb70c5`(G5 · 10-01 10:04 KST) — 승인 관문 job 셋(`classify` → `gate` → `prod-approval`) · `promote.yml` · `pull_request_template.md`(렌더 diff 확인 · 관문 승인 · **비가역 파일 변경 시 스냅샷 3종** · k8s-security 리뷰 대상) · ruleset 선언 갱신.
  - **#42** `e041f41`(G4 · 10-01 10:39 KST) — 검사 11 `FMT`(목록 객체 · 별칭 · ApplicationSet · directory source · **심볼릭 링크는 트리 어디든 금지**) · 12 `HELM`(차트 저장소 허용 목록 · 버전 필수 · 레거시 생성기 · `--enable-helm` · `charts/` 위치) · 13 `RBAC`(토큰 발급 역할 2 · 렌더 밖 역할을 가리키는 바인딩 2 · 내장 역할 이름 금지 · 주체는 ns 적힌 ServiceAccount뿐 · Reloader 주체 5 · 집계 라벨 ClusterRole 5) · 4a 보강(`images` 항목의 name · digest 필수 · 키 제한). 자기검사 69 → 164 케이스.
  **코드(모노레포)**: `332b9cc`(M1 — `scripts/ci/kubeconform-deploy.sh` + ci.yml job `kubeconform` + 하네스 58 단언 + run-all 항목 `ci-kubeconform`) · `73dca81`(규칙 — 머지를 결정하는 GitHub 동작은 운영자 전용) · 계약 `1892135` … `60dee38`(18커밋).
- **원격 설정(운영자 적용 · 컨트롤러가 조회로 대조)**:

  | 대상 | 값 |
  |---|---|
  | ruleset `main` | required check `validate` · `prod-approval`(출처 GitHub Actions 고정) · strict · PR 필수(승인 수 0) · squash 전용 · 선형 이력 · 삭제 · 강제 push 금지 · **bypass 0** |
  | ruleset `branches` | `main` · `bump/**` · `promote/**` 밖의 브랜치 생성 · 갱신 · 삭제는 저장소 관리자 역할만 |
  | 저장소 | PR 생성은 협력자만 · 외부 기여자의 워크플로 실행은 항상 승인 · 워크플로 토큰 기본 권한 read · Actions의 PR 생성 허용 |
  | Environment `production` | 필수 검토자 = 운영자 1명 · `prevent_self_review: false` · `can_admins_bypass: false`(2026-10-01 14:57 KST 적용) |

  선언 파일(`.github/ruleset-*.json`)을 고치는 것만으로는 적용되지 않는다 — 머지 뒤 운영자가 `gh api -X PUT …/rulesets/<id> --input <파일>`로 적용하고 조회로 대조한다.
- **게이트·실측**:
  - **러너(ubuntu-24.04-arm · 캐시 없음)**: 전체 검사 37–39초 · 자기검사 164 케이스 약 280–290초 · validate job 약 5분 30초. 자기검사를 건너뛰는 PR은 validate job 41초. `classify` 3–7초 · `render-diff` 14초 · `render-comment` 5초. 같은 자기검사가 작업용 PC(Git Bash)에서는 한 시간을 넘는다 — **전체 판정은 CI, 로컬은 영향 받는 케이스만**(`VALIDATE_TESTS_ONLY`).
  - **관문 V1(09-29 · 시험 PR #35–#37)**: 승인 전 `gate` 대기 · `prod-approval` check 없음 / 거절 → 실패 / 승인 → 성공 / 운영 overlay를 건드리지 않으면 `gate` 건너뜀 · `prod-approval` 성공.
  - **워크플로 토큰 PR V3 · V4(09-30 · #39 · #40)**: 워크플로 토큰이 `promote/**` 브랜치와 PR을 만든다(작성자 `github-actions[bot]`) · 그 PR의 검사 실행은 **승인 대기**(`action_required`)로 만들어지고 운영자가 승인하면 돈다 · ruleset bypass 주체로 GitHub Actions를 넣는 것은 개인 계정 저장소에서 **거부**(422) → `promote/**`만 쓰게 하는 전용 ruleset은 만들 수 없다.
  - **관문 실측(10-01 · #43 — required check 등록 뒤)**: 승인 전 `gh pr merge` → `the base branch policy prohibits the merge`(`validate` 성공 · `gate` 대기 · PR BLOCKED) → 운영자 승인 → `gate` 2초 · `prod-approval` 성공 → `mergeStateStatus: CLEAN`. 머지하지 않고 닫았다.
  - **독립 리뷰와 빌더가 찾은 우회**(전부 닫음): 실행으로 재현한 것 — 교차 이력의 merge-base 선택 · 봇이 PR의 base를 고르는 경로(무력화한 스크립트를 "base의 스크립트"로 실행) · YAML 별칭 `items: *a`(yq는 별칭으로, Argo는 목록으로 읽는다) · directory source 경로의 링크 파일 · 링크된 컴포넌트 디렉터리(열거는 건너뛰고 kustomize는 따라간다). 검토로 성립을 확인한 것 — 봇이 사람 PR에 커밋을 올리고 머지하는 경로(App 키가 없어 실행하지 못했다).
- **실측으로 확정한 사실**:
  1. `pull_request` 실행은 **PR 쪽의 워크플로와 스크립트**로 돈다. App에 `workflows` 권한이 없어도 보호되는 것은 `.github/workflows/`뿐이다 — 봇을 제한하는 검사는 main의 스크립트로, PR 코드를 실행하기 전에 돌린다.
  2. **PR의 base는 PR을 여는 쪽이 고른다.** "base의 스크립트"는 main의 스크립트가 아닐 수 있다 → 트리거를 main 대상으로 한정하고 기준을 `origin/main`의 끝으로 잡는다.
  3. 앞 job을 기다리는 job은 만들어지지 않으므로 **check도 보고되지 않는다** — Environment 필수 검토자가 required check 안에서 관문이 되는 이유다. 대기 시간은 러너 시간을 쓰지 않는다.
  4. `github-actions[bot]`이 만든 PR의 실행은 승인 대기로 만들어진다(GitHub 2026-06-11 변경 — 그 전에는 실행이 만들어지지 않았다).
  5. 개인 계정 저장소: 관리자 역할(`RepositoryRole`)은 ruleset bypass 주체가 되지만 GitHub Actions(`Integration` 15368)는 안 된다.
  6. ruleset의 삭제 제한 아래에서도 머지한 사람이 관리자면 머지된 브랜치의 자동 삭제가 된다.
  7. GitHub 식에서 없는 출력(null)은 숫자 비교에서 0이 된다 — job 출력은 `run`/`skip` 같은 문자열로 주고 **기대 값과의 일치**로 판정한다(모르는 값은 닫는 쪽).
  8. 에이전트의 `gh` 자격은 운영자 계정의 것이라 승인 API도 통과한다 — 관문은 봇 토큰을 막는 장치이고 에이전트는 규칙(`.claude/rules/infra.md` 「Credentials」)으로 막는다.
- **운영 절차 — prod 승격**(끝까지 돌려 보는 것은 T115다. 오늘 pod overlay는 빈 뼈대라 실행하면 dev digest 읽기에서 실패한다. 아래에서 **운영자** 표시가 있는 명령은 에이전트가 실행하지 않는다):
  1. **운영자** — 승격 실행: `gh workflow run promote.yml -R joshua92y/platform-gitops -f pod=<pod>`. 워크플로가 attestation을 **먼저** 검증하고(실패하면 브랜치도 PR도 없다) 브랜치 `promote/prod-<pod>-<digest 앞 7자>`와 PR `promote(<pod>): <digest 앞 12자>`를 만든다.
  2. 조회(읽기) — 승인 대기 실행: `gh api "repos/joshua92y/platform-gitops/actions/runs?status=action_required" --jq '.workflow_runs[] | [.id, .head_branch, .head_sha] | @tsv'`. 브랜치 이름과 커밋이 승격 PR의 것인지 본다.
  3. **운영자** — 검사 실행 승인: `gh api -X POST repos/joshua92y/platform-gitops/actions/runs/<run id>/approve`(응답 `{}` → 같은 실행의 attempt 2가 돈다).
  4. 조회(읽기) — `validate` 성공과 렌더링 diff 코멘트(머리의 PR head가 최신 커밋인지)를 확인한다. 이때 `gate`는 대기 · PR은 BLOCKED다.
  5. **운영자** — 관문 승인(화면의 "Review deployments"와 같다):

     ```powershell
     $envId = gh api repos/joshua92y/platform-gitops/environments/production --jq '.id'
     gh api -X POST repos/joshua92y/platform-gitops/actions/runs/<run id>/pending_deployments -F "environment_ids[]=$envId" -f state=approved -f comment='<사유>'
     ```
  6. **운영자** — 머지: `gh pr merge <번호> -R joshua92y/platform-gitops --squash --match-head-commit <확인한 head 커밋>`. auto-merge는 걸지 않는다(FR-038).
  - **롤백** = 머지 커밋의 `git revert` PR. 운영 overlay를 건드리므로 같은 관문을 지난다.
  - **승격 PR에 다른 커밋이 들어왔으면**(브랜치 끝 확인이 잡으면 워크플로가 PR을 닫고 브랜치를 지운다 · 그 뒤에 들어오면 발신자가 App이라 `validate`가 실패한다) — PR을 **다시 열지 않는다**. 닫고 브랜치를 지운 뒤 승격을 새로 실행한다. 다시 열면 발신자가 사람이 되어 App의 커밋이 사람 규칙으로 검사된다.
  - **사람이 여는 운영 overlay PR**(pod overlay의 첫 `images` 항목 등)도 같은 관문을 지난다 — 5 · 6만 하면 된다(사람이 연 PR의 실행은 승인 대기가 아니다).
- **상시 점검 명령(읽기만 · 에이전트 가능)** — 원격 설정을 기대 값과 대조한다. 설정을 바꾼 뒤와 보안 점검(T116) 때 돌린다. 2026-10-01 실행: 과제를 닫을 때 12항목 OK · `can_admins_bypass` 1항목 FAIL → 운영자가 끈 뒤(14:57 KST) 13항목 전부 OK.

  ```powershell
  $ErrorActionPreference = 'Stop'
  $R = 'repos/joshua92y/platform-gitops'
  function gq { $o = gh api @args; if ($LASTEXITCODE -ne 0) { throw "gh api $args → exit $LASTEXITCODE — 판정 불가" }; (@($o) -join "`n") | ConvertFrom-Json }
  function okf([bool]$c) { if ($c) { 'OK' } else { 'FAIL' } }
  function pick($list, [string]$prop, [string]$val) { @($list | Where-Object { [string]::Equals([string]$_.$prop, $val, [StringComparison]::Ordinal) }) }
  function same([string[]]$a, [string[]]$b) { [string]::Equals(($a -join ' '), ($b -join ' '), [StringComparison]::Ordinal) }

  $sets = @(gq "$R/rulesets")
  $names = [string[]]@($sets | ForEach-Object { '{0}/{1}' -f $_.name, $_.enforcement }); [Array]::Sort($names, [StringComparer]::Ordinal)
  'rulesets = [{0}] (기대 branches/active main/active — 둘뿐) {1}' -f ($names -join ' '), (okf (same $names @('branches/active', 'main/active')))

  $m = gq "$R/rulesets/$((pick $sets name main).id)"
  $types = [string[]]@($m.rules.type); [Array]::Sort($types, [StringComparer]::Ordinal)
  $wantTypes = [string[]]@('deletion', 'non_fast_forward', 'pull_request', 'required_linear_history', 'required_status_checks')
  $sc = (pick $m.rules type required_status_checks).parameters
  $checks = [string[]]@($sc.required_status_checks | ForEach-Object { '{0}/{1}' -f $_.context, $_.integration_id }); [Array]::Sort($checks, [StringComparer]::Ordinal)
  $pr = (pick $m.rules type pull_request).parameters
  'main 규칙 = [{0}] {1}' -f ($types -join ' '), (okf (same $types $wantTypes))
  'main required check = [{0}] strict={1} (기대 prod-approval/15368 validate/15368 · True) {2}' -f ($checks -join ' '), $sc.strict_required_status_checks_policy, (okf ((same $checks @('prod-approval/15368', 'validate/15368')) -and $sc.strict_required_status_checks_policy -eq $true))
  'main 머지 방식 = [{0}] 승인 수 = {1} (기대 squash · 0) {2}' -f (@($pr.allowed_merge_methods) -join ' '), $pr.required_approving_review_count, (okf ((same ([string[]]@($pr.allowed_merge_methods)) @('squash')) -and $pr.required_approving_review_count -eq 0))
  'main bypass = {0}개 (기대 0) {1}' -f @($m.bypass_actors).Count, (okf (@($m.bypass_actors).Count -eq 0))

  $b = gq "$R/rulesets/$((pick $sets name branches).id)"
  $bt = [string[]]@($b.rules.type); [Array]::Sort($bt, [StringComparer]::Ordinal)
  $ex = [string[]]@($b.conditions.ref_name.exclude); [Array]::Sort($ex, [StringComparer]::Ordinal)
  $wantEx = [string[]]@('refs/heads/bump/*', 'refs/heads/bump/**/*', 'refs/heads/promote/*', 'refs/heads/promote/**/*', '~DEFAULT_BRANCH'); [Array]::Sort($wantEx, [StringComparer]::Ordinal)
  $by = [string[]]@($b.bypass_actors | ForEach-Object { '{0}/{1}/{2}' -f $_.actor_type, $_.actor_id, $_.bypass_mode })
  'branches 규칙 = [{0}] {1}' -f ($bt -join ' '), (okf (same $bt @('creation', 'deletion', 'update')))
  'branches 제외 = [{0}] {1}' -f ($ex -join ' '), (okf (same $ex $wantEx))
  'branches bypass = [{0}] (기대 RepositoryRole/5/always 하나) {1}' -f ($by -join ' '), (okf (same $by @('RepositoryRole/5/always')))

  $e = gq "$R/environments/production"
  $rv = pick $e.protection_rules type required_reviewers
  $who = [string[]]@($rv.reviewers | ForEach-Object { '{0}/{1}' -f $_.type, $_.reviewer.login })
  'production 필수 검토자 = [{0}] (기대 User/joshua92y 하나) {1}' -f ($who -join ' '), (okf (same $who @('User/joshua92y')))
  'production can_admins_bypass = {0} (기대 False) {1}' -f $e.can_admins_bypass, (okf ($e.can_admins_bypass -eq $false))

  $repo = gq $R
  $wf = gq "$R/actions/permissions/workflow"
  $fk = gq "$R/actions/permissions/fork-pr-contributor-approval"
  'PR 생성 정책 = {0} (기대 collaborators_only) {1}' -f $repo.pull_request_creation_policy, (okf ([string]::Equals([string]$repo.pull_request_creation_policy, 'collaborators_only', [StringComparison]::Ordinal)))
  '워크플로 토큰 기본 권한 = {0} · PR 생성 허용 = {1} (기대 read · True) {2}' -f $wf.default_workflow_permissions, $wf.can_approve_pull_request_reviews, (okf ([string]::Equals([string]$wf.default_workflow_permissions, 'read', [StringComparison]::Ordinal) -and $wf.can_approve_pull_request_reviews -eq $true))
  '외부 기여자 실행 승인 = {0} (기대 all_external_contributors) {1}' -f $fk.approval_policy, (okf ([string]::Equals([string]$fk.approval_policy, 'all_external_contributors', [StringComparison]::Ordinal)))
  ```
- **검사를 고칠 때**(gitops `tests/`): 계약을 먼저 고치고(모노레포 커밋) → 부정 픽스처와 고유 단언을 먼저 쓴다(RED) → 구현 → 영향 받는 케이스만 로컬 실행 → PR(자기검사 전체는 러너가 돈다 — `tests/` · `.github/` 변경이면 자동). 기준선 숫자(권한 경계의 2 · 2 · 5 · 5)를 바꾸는 차트 올림은 계약의 숫자와 검사의 상수를 같은 PR 묶음으로 고친다.
- **절차 메모**:
  1. **기준선 숫자는 무엇을 센 것인지와 함께 적는다.** 계약에 적은 "12"는 ClusterRole이 아니라 라벨의 수였다(ClusterRole은 5). 빌더에게 넘기기 전에 같은 렌더에서 다시 세어 찾았다.
  2. **외부 서비스의 동작을 근거로 쓸 때는 확인한 날을 적는다.** "워크플로 토큰 PR은 검사가 돌지 않는다"는 석 달 전에 바뀐 옛 동작이었다.
  3. **판정은 해소 뒤의 값으로 한다.** YAML 별칭 · 심볼릭 링크처럼 같은 입력이 도구마다 다른 모양으로 읽히는 것은 검사 사이의 틈이 된다 — 리뷰 지시서에 "검사를 고치지 않고 통과하는 입력을 만들어 실행하라"를 고정했고, 별칭과 링크의 우회는 그 지시에서 나왔다.
  4. **세션이 끊겨도 이어 갈 수 있게 한다.** 재부팅 1회 · 세션 종료 1회 · API 사용량 한도 1회로 빌더가 끊겼다. 단계마다 남긴 진행 로그와 작업 트리로 위치를 확인하고 새 빌더가 이어 갔다. gitops 작업 트리는 저장소 **밖**에 둔다(안에 두면 검사의 파일 열거가 작업 트리까지 훑는다).
  5. **테스트 준비가 저장 방식에 기대면 먼저 고정한다.** 자기검사 한 케이스가 러너에서 한 번 실패했다 — 임시 저장소의 객체가 pack 안에 있으면 느슨한 객체 파일을 지워도 남는다. `gc.auto=0` · `maintenance.auto=false`와 pack 풀기로 고쳤다.
  6. **결정을 권할 때 그것이 최종 형태인지 거쳐 가는 형태인지 함께 말한다.** D1(운영자가 승격 PR을 연다)은 관문이 생기기 전의 임시 형태였는데 처음에 그렇게 말하지 않았다.
  7. 도구 함정: Git Bash는 `<ref>:<경로>` 인자를 파일 경로로 바꾼다(체크아웃된 파일을 읽는다) · yq 4.53.6은 별칭 노드의 kind를 `alias`로 보고하고(`explode(.)` 뒤에 판정) `-`를 오른쪽부터 묶는다 · 셸에서 `TMP`를 덮어쓰면 kustomize의 helm 인플레이트가 깨진다(`export -n TMP`) · 동시에 무거운 프로세스가 많으면 Git Bash의 fork가 고갈돼 긴 스크립트가 끊긴다.
- **인계**: **운영자** — Environment 관리자 우회 끄기(2026-10-01 닫힘). **converge** — 설계 §6 표(H11-1–4 · H12-1–3 · H8-1 `secrets` 생성 권한 경로를 기준선으로 고정할지 결정). **T072** — copier 생성물을 `kubeconform-deploy.sh --generated`에 연결 · pod overlay의 첫 `images` 항목은 사람 PR. **T074** — Application `source.path`는 소문자 `apps/<pod>/overlays/prod` · App의 PR 생성(협력자 전용 정책 아래) · App push 거부와 실제 `sender` 값 · `gh attestation verify`의 러너 권한. **T115** — `promote.yml` 끝까지 · App의 승인 API 거부 · 관문 대기 중 App 머지 거부 · App이 워크플로를 옛 버전으로 되돌리는 push. **T116** — 모노레포 ruleset · `allowed_actions` · SHA 고정 · 에이전트 전용 토큰. **`report.md`** — VD-5 결과 · D8 편차 · 받아들인 위험 둘(관문 범위 밖 PR은 봇 토큰으로 머지될 수 있다 / `promote/**`의 짧은 경쟁).

### T048 — 노드 A 재부팅 리허설 · 백업 복원 가능성 검증 · SC-001 시각 · 커널 전환 6.17 → 7.0 (2026-10-01 ~ 10-06)

> **완료(2026-10-06).** 노드 A(control plane)를 재부팅해 **사람 손 없이 복구됨**을 측정했다 — 재부팅 하네스 8 passed · 0 failed, 운영자의 명령 시각 기준 재판정 PASS, 사후 스냅샷 관문 12개 통과(두 번). 최신 백업 둘(K3s 번들 · Vault 스냅샷)을 복호화해 무결성을 확인했다(13항목 통과). 이 재부팅은 대기 중이던 **메이저 커널 전환(6.17.0-1020 → 7.0.0-1012)** 을 품고 있어서, 먼저 "기본값을 검증된 커널로 고정하고 새 커널은 한 번만 부팅"하는 복구 경로를 만들고(`infra/bootstrap/kernel-trial.sh`) 노드 B → 노드 A 순으로 옮겼다. 끝 상태(10-06): 두 노드 모두 7.0.0-1012로 실행 · 기본 부팅 = 그 커널(고정 없음) · 6.17은 설치된 채 남아 있다(새 커널이 들어오면 apt가 지운다) · 커널 메타패키지 hold는 사용자 결정으로 풀었다(우분투 기본 — 새 보안 커널은 자동 설치되고 다음 재부팅에 적용된다; 계획된 재부팅은 §6 「커널(OS 패치) 재부팅」).
>
> **SC-001 근거(사용자 결정 안 A)와 한계**: 재부팅 명령 → 전 Application Healthy 관측 **78초**, 22개 전부가 재부팅 **뒤에** 재조정까지 마친 것을 확인한 시각 **6분 9초**(4분 15초에는 19/22). 문면 그대로의 구간("빈 클러스터에 root app을 적용한 뒤 30분 안에 전부 Healthy")은 재지 않았다 — root app은 2026-09-07에 빈 디렉터리로 적용됐고 Application은 3주에 걸쳐 PR 단위로 들어왔다. 재구축 리허설은 복원 런북(T058 · T114) 뒤의 후속이며 `report.md`에 한계로 적는다.

- **설계**: `specs/003-platform-foundation/design/t048-design.md`(§2 사실 · §3 하네스의 틈과 결정 · §6 백업 검증 · §8 커널 전환과 복구 경로 · §10 2–3일차 실행과 검토 결과 · §10.14 후속 표).
- **결정(사용자)**: SC-001 근거 = 안 A(10-01) · 커널 처리 = "노드 B 먼저 새 커널, B의 실제 exec 프로브 검증과 완전 복구를 A의 진행 조건으로, A에서 T048 전체 검증, 복구 경로가 없으면 먼저 준비"(10-01 원문은 설계 §8.2) · Vault 메모리 측정과 노드 A 진행 병행(10-02) · 끝 상태 = 고정 해제(10-02 결정 · 10-06 실행) · **커널 정책 = hold 해제, 우분투 기본**(10-06 — 컨트롤러 권장은 "hold 유지 + 창을 잡아 올림"이었다; 받아들인 위험은 §6) · KHO = 켜 둔 채 관찰(10-06) · 컨테이너 메모리 한도 = T048 뒤 별도 gitops PR(10-06 — ESO cert-controller 128 → 256Mi · cert-manager-webhook 80 → 128Mi · Vault 512Mi 유지, T098 경보 뒤 재검토) → **gitops #44 → main `1d1ddf8`**(10-06 13:37 KST 머지 · 13:42 두 Application Synced/Healthy · 새 파드 둘 Ready · 재시작 0 · 경고 이벤트 0 · ESO 웹훅 "certs are valid" · 와일드카드 인증서 Ready · ExternalSecret 머지 뒤 갱신 · 스냅샷 10/10 · 렌더 차이는 두 Deployment의 한도 한 줄씩).
- **코드(모노레포)**: `56301c3`(재부팅 하네스 — 부팅 식별자 기준값 · 재부팅 뒤 기준 시각 · 마감 판정) · `2df4a3b`(`scripts/backup-verify.ps1` + 하네스) · `540998d`(`infra/bootstrap/kernel-trial.sh` + 모의 하네스 160 단언 · run-all 항목 `kernel-trial`) · `1cb32f3`(하네스 수정 3–6 — 실제 경로의 지연에 맞춘 상한 · 0초 기준점 = 옛 부팅의 마지막 관측 · 일시 실패 1회 재시도 · 절대 시각 · 단위 테스트 325 단언) · 설계 · 학습 로그 커밋들.
- **백업 검증(단계 6 — 운영자 · 2026-10-01 15:35:44–15:36:00 KST · 16초)**: `pwsh -NoProfile -File "<모노레포>\scripts\backup-verify.ps1" -AgeKeyFile "<운영자 개인키 경로>"` — 버킷 `joshuatech-backup-platform`의 최신 객체를 `svc-verify` 세션으로 내려받아 13항목 통과. 과제가 요구한 두 출력:
  - `PASS bv-k3s-4: state.db extracted alone and passes SQLite integrity_check with a non-empty table kine -- sqlite 3.50.4, kine rows 1867, max(id) 2537454, state.db 21880832 bytes`(객체 `k3s/k3s-20260930T173010Z.tar.age` · 번들 항목 67 = `state.db` 1 · `token` 1 · `cred` 10 · `tls` 47 · 복호화 인증 통과). 과제 문구의 `sqlite3 state.db 'PRAGMA integrity_check'`와 같은 엔진의 같은 검사를 파이썬 표준 모듈로 했다(워크스테이션에 `sqlite3` CLI가 없다 — 표기만 다르다).
  - `PASS bv-vault-3: Vault snapshot passes raft snapshot inspect (offline) -- ID bolt-snapshot, Size 46469, Index 187495, Term 4, Version 1, keys 28, Total Size 45.2KB`(객체 `vault/vault-20260930T173010Z.snap.age`). 무결성 검증이지 복원 리허설이 아니다 — 스냅샷은 seal 래핑이라 복원에는 같은 KMS 키가 필요하다(T114 · `vault-unseal.md` §7).
- **커널 전환의 순서(전부 운영자 실행 · 단계마다 사용자 재확인)** — 도구는 커밋된 blob을 바이트 그대로 넘긴다: `git -C D:\code\joshuatech_ver2 cat-file blob 42b7e49ab5c17deb2d02a1dd131a23a8aff8f7d2 | ssh <ssh-a|ssh-b> "sudo bash -s -- <하위 명령>"`(blob = 커밋 `540998d`의 리뷰한 판 · 노드에 파일을 남기지 않는다):

  | 단계 | 시각(KST) | 무엇 | 결과 |
  |---|---|---|---|
  | K0 | 10-02 14:48 | 두 노드 읽기 전용 확인(설계 §8.8 블록) + `status` | 부트 구성 두 노드 동일 · `set partuuid=` 0 · 지금 커널의 initrd = 마지막 부팅에 쓰인 파일 · 7.0의 "없는 모듈 넷" = 상류의 이름 변경(설계 §10.6) |
  | 고정 | 10-02 15:02 | 두 노드 `pin`(B → A) | 기본값 = 6.17 항목의 ID 경로 |
  | B2 | 10-02 15:22:19 | 노드 B **그냥 재부팅**(고정의 실증) | 약 70초 뒤 **6.17로** 복귀 — 실제 arm64 장비에서 고정이 먹는다 |
  | B3 | 10-02 16:21:30 | 노드 B `trial 7.0.0-1012-oracle --ignore-missing-modules` → 재부팅 | 16:21:47 7.0 부팅 · 관문 11/11 · 1회용 선택 소비 · exec 프로브 시험 파드 시작 26초 뒤 Ready |
  | A1 | 10-02 17:06:18 | 노드 A `trial` → **측정 재부팅**(아래) | 하네스 PASS · 스냅샷 12/12 |
  | hold | 10-02 19:08 | 두 노드 `apt-mark hold linux-oracle linux-image-oracle linux-headers-oracle` | 새 커널이 들어와 6.17을 지우지 못하게(아래 사실 3) |
  | F | 10-06 10:51 · 11:22 | 노드 B · 노드 A `unpin` → 읽기 확인 → 시험 파드 삭제 | 기본 부팅 = 0번 항목 = 7.0.0-1012 · GRUB 설정 지문은 기본값 한 줄 말고 그대로 |
  | unhold | 10-06 11:53 | 두 노드 `apt-mark unhold` 같은 세 이름(사용자 결정) | 메타 셋 `ii` · 보안 포켓 후보 = 1012라 그날 밤 커널 설치 없음 · 커널 autoremove 없음 |
- **측정 재부팅(A1 · 2026-10-02 · 명령 17:06:18 KST)** — 하네스를 먼저 켜고(`armed:`) 운영자가 재부팅했다. 0초 기준점은 명령 10.8초 **전**이라 하네스가 그만큼 엄격하게 셌다. 아래 초는 운영자의 명령 시각 기준(관측의 시작–끝):

  | 명령 뒤 | 일어난 것 |
  |---|---|
  | +9 – +39초 | 조회 불통(약 30초) |
  | +16초 | 노드 A 부팅(7.0.0-1012) |
  | +46.3 – 54.0초 | reboot-0 새 bootID + Ready |
  | +53초 → +69초 | Vault 컨테이너 시작 → 파드 Ready(시작 직후 프로브 시간 초과 1회) |
  | +54.0 – 71.6초 | reboot-1 Vault `sealed=false type=ocikms`(port-forward 수립 15.7초 포함) |
  | +71.6 – 74.7초 | reboot-2 ClusterSecretStore 5개 Ready |
  | +74.7 – 78.4초 | reboot-3 Application 22개 Healthy |
  | +187.8 – 192.3초 | reboot-4 ExternalSecret 2개가 부팅 뒤에 갱신(갱신 주기 5분의 다음 차례) |
  | +6분 9초 | 사후 스냅샷 — 22개 전부 재부팅 뒤 재조정 · 관문 12개 통과 · bootID = 하네스가 본 새 bootID |

  수용 판정 = 하네스 exit 0 + 명령 시각 기준 재판정 PASS(`rejudge.ps1`) + 사후 스냅샷 관문 전부 OK(노드 A 커널 7.0 포함) + 스냅샷의 bootID = 하네스 PASS 줄의 새 bootID. 하네스는 "새 부팅"만 증명하고 "새 커널"은 증명하지 않는다 — 스냅샷이 그 몫이다.
- **끝 상태 확인(2026-10-06 · 운영자 읽기)**: 두 노드 `RESULT: OK status -- pin absent; next boot 7.0.0-1012-oracle (default); later boots 7.0.0-1012-oracle` · hold 셋(`hi`) · 모의 업그레이드에서 메타 셋 kept back(`7.0.0-1013`은 noble-updates에만 있다) · 커널 autoremove 없음 · 다음 부팅의 커널 · initrd = 금요일에 부팅한 그 파일(시각 비교) · `/boot` 22% · 10-02 뒤 apt 이력 없음 · 커널 OOM 0 · GRUB 대기 0초(메뉴 없음). 무인 구간(10-02 저녁 – 10-06 아침) 동안 재부팅 없음 · unattended-upgrades 4회 모두 "설치할 것 없음" · 시험 파드는 7.0에서 3일 19시간 계속 Ready(11:53 삭제 확인). 마지막 스냅샷(11:54) 관문 9/9 · 플랫폼 하네스 cluster 39 통과 · 1 실패(`argo-4` — US3 데이터 자원 전 통과 불가: T052 · T053 · T055 · T057) · ingress 12/0 · 백업 단언 셋 통과.
- **실측으로 확정한 사실**:
  1. **고정과 1회용 선택이 실제 장비(arm64 UEFI · GRUB 2.12-1ubuntu7.3)에서 동작한다** — 드롭인 `/etc/default/grub.d/99-kernel-trial-pin.cfg`의 `GRUB_DEFAULT="<하위 메뉴 ID>><항목 ID>"`가 이기고, grubenv의 `next_entry`는 한 번 쓰인 뒤 빈 값(`next_entry=`)으로 남는다. 숨김 메뉴 · 대기 0초라 콘솔에서 커널을 고를 방법은 없다 — 이 도구가 유일한 경로다.
  2. **재부팅 뒤 컨테이너 메모리 사용량이 2–7배가 된다** — cgroup v2는 파일 페이지를 처음 건드린 cgroup에 잡는다. 설치 직후에는 이미지를 푼 쪽에 잡혀 있던 실행 파일 페이지가, 재부팅 뒤에는 각 컨테이너의 한도 안에 잡힌다(Vault 146 → 359–379Mi/512Mi · ESO cert-controller 53 → 107–123Mi/128Mi). **한도는 재부팅 뒤 수치로 정한다.** 10-06에 ESO cert-controller는 한도에 붙어 회수 · 다시 읽기가 일어나고 있었다(OOM 0 — 후속).
  3. **apt는 "부팅된 커널 + 그 밖의 가장 새 커널" 둘만 남긴다**(`APT::NeverAutoRemove::KernelCount` 2). 새 커널로 시험 부팅해 도는 동안 더 새 커널이 들어오면 고정해 둔 옛 커널이 지워진다 → 시험 중에는 커널 메타패키지를 hold한다.
  4. **7.0의 성질**: 아키텍처별 암호화 모듈이 `lib/crypto`로 합쳐져 이름이 바뀌었다(`libcurve25519_generic` → `libcurve25519` 등 넷 — WireGuard는 그대로 동작) · `linux-modules-extra` 패키지가 없다 · **KHO가 기본으로 켜져 약 1.15 GiB를 옮길 수 있는 페이지 전용으로 예약**한다(`CmaFree` ≈ 1.23 GB · 끄려면 `kho=off`).
  5. 노드 A 재부팅 동안 API 불통은 약 30초. 노드 B 재부팅 동안에는 조회 경로가 약 60초 끊겼다(CoreDNS가 노드 B에 하나뿐). 노드 A가 내려간 사이 노드 B의 cert-manager 컨트롤러가 한 번 재시작했다(종료 코드 1 — 리더 선출 갱신 기한으로 추정).
  6. 부팅 초기의 패닉은 저절로 재부팅되지 않는다 — `kernel.panic=10`은 kubelet이 시작하면서 쓰는 값이고 두 커널 모두 `CONFIG_PANIC_TIMEOUT=0`이다. 그 구간의 유일한 수단은 OCI 콘솔의 강제 재시작이다.
  7. 조회 경로의 일시 실패는 관찰기 둘을 동시에 돌린 구간에서 2%, 관찰기 하나로 다시 잰 15분(10-06)에는 0/180이었다(중앙값 2.2초) — 커널과 무관하다.
- **시크릿 취급**:
  - 백업 복호화 개인키(age)는 운영자만 쓴다 — 에이전트는 그 파일을 읽지 않고, 경로는 저장소 · 런북 · 커밋 · 학습 로그에 적지 않는다. 스크립트는 키 경로 · 내용 · 번들 항목 내용을 출력하지 않는다.
  - 디스크에 닿는 평문은 `state.db`(번들에서 파이프로 그 항목만 꺼낸다 — 서버 토큰 · 인증서 개인키는 디스크에 풀지 않는다)와 Vault 스냅샷 파일 둘뿐이고, 작업 디렉터리는 성공 · 실패와 무관하게 지운다(`bv-clean`).
  - 조회 토큰(`agent-view`, 8시간)은 발급 값을 화면에 내지 않는 블록으로 조회용 kubeconfig에만 넣는다. OCI `svc-verify` 세션은 60분이다. Cloudflare Access 로그인 URL(`token=`이 든 줄)은 붙여 넣지 않는다.
  - 세션을 닫을 때 `cloudflared access tcp` 리스너를 멈추고 `%USERPROFILE%\.cloudflared\*-token*`을 지운다.
- **절차 메모**:
  1. **변수는 한 번에 하나씩 바꾼다.** 노드 B를 같은 커널로 먼저 재부팅(B2)한 덕에, 시험 파드의 재부팅 뒤 실패(한도 64Mi < 실행 파일 485 MB의 페이지 캐시 — 같은 6.17에서 재현)를 새 커널 탓으로 읽지 않았다.
  2. 재부팅 신호는 하네스의 마지막 기준점 줄이 `armed:`일 때만 준다 — 운영자가 하네스 로그를 실시간으로 보다가 미리 입력해 둔 재부팅 블록을 실행한다. 재부팅 블록은 이 PC의 시계로 명령 시각(UTC)을 파일에 먼저 쓴다.
  3. 재부팅 명령 뒤에는 "중립적인 재부팅"이 없다 — 어떤 재부팅이든 고정된 커널로의 되돌리기다. 하네스 FAIL만으로는 재부팅하지 않고 증거(커널 로그 · 컨테이너 상태)부터 본다.
  4. 증거에는 수명이 있다 — 이벤트는 1시간, `reconciledAt`은 몇 분이면 덮인다. 한 번뿐인 사건 뒤에는 원본 조회 결과를 그 자리에서 파일로 저장한다.
  5. 라이브 쓰기 블록은 독립 검토 결과를 받은 뒤에 준다(시험 파드 대조에서 한 번 어겼다 — 검토가 권한 대조 방법을 쓰지 못했다).
  6. 도구의 쓰기 단계(`pin` · `trial` · `unpin`)는 apt 자동 실행 시각(06:00–07:10 KST · `apt-daily`)을 피한다. FAIL · INCONSISTENT · `RESULT:` 줄 없음이면 재부팅하지 않는다.
- **무인 구간에 일어난 것 — K3s 자동 업그레이드의 첫 실행(2026-10-04 일 03:00–03:02 KST)**: 기록과 사후 확인은 §6 「실행 기록」.
- **인계**: 설계 §10.14 표 — `kernel-trial.sh` 낮은 등급 넷 + 모듈 검사를 이름 대조에서 의존성 풀이(`modprobe -S <새 커널> --show-depends`)로 · 하네스 테스트 보강(못 잡는 변이 여섯) · 메모리 한도 PR(완료 — gitops #44) · KHO 관찰(§6 주간 확인) · CoreDNS 단일 replica · `kernel.panic` 조기 적용(sysctl.d) · 부팅 실패 복구 경로(직렬 콘솔 · 부트 볼륨 구조) → T106 · T114. **`report.md`** — SC-001 한계 · 커널 전환과 그 발견 · K3s 자동 업그레이드(부트스트랩 스크립트의 설치 핀 1.36.4 ↔ 라이브 1.36.5).

### T052 — CNPG operator 1.30.0 · plugin-barman-cloud v0.14.0 · ClusterImageCatalog standard-trixie (2026-10-08)

> **완료(2026-10-08).** gitops PR #45(squash → main `5bd6faf`) 머지 뒤 Argo가 한 번의 operation으로 `platform-cnpg`를 Synced/Healthy로 올렸다(리소스 35장 · 재시도 0). operator·플러그인 파드는 노드 B(`role=data`)에서 재시작 0, 플러그인 mTLS 인증서 2장은 cert-manager가 머지 5분 뒤 같은 초에 발급했다. 하네스 `argo-4-cnpg-crd`가 처음으로 PASS(그룹 `*.cnpg.io` CRD 12장 전부 `Delete=false,Prune=false`). **T053 선행 조건 하나가 리뷰에서 드러났다**(아래 인계 — operator → 인스턴스 파드 8000 경로가 계약·정책에 없다).

- **설계·결정**: `specs/003-platform-foundation/design/build-notes.md` 「T052」(D1–D10 · 리뷰 r1 · 수정 r1) · 계약 `contracts/gitops-repo.md` §validate.yml 4 차트 허용 목록(두 행 추가 — 모노레포 `0b8917c`가 gitops PR보다 **먼저**) · gitops `platform/cnpg/README.md`(운영자 절차 정본 — 소유/비소유 · bump·카탈로그 갱신 · values 근거 · 플러그인 인증서/발견 · RBAC 폭발 반경 · 되돌리기 · 배포 뒤 확인 · 인계).
- **코드(gitops, squash)**: **#45** `5bd6faf`(`platform/cnpg/` — kustomize `helmCharts` 2항목 cloudnative-pg 0.29.0(releaseName `cnpg`) + plugin-barman-cloud 0.7.1, 둘 다 ns `cnpg-system` · ClusterImageCatalog `postgresql-standard-trixie` upstream vendoring(`cloudnative-pg/artifacts` `fd9187c5`, 2026-10-05 · major 18 = `18.6-202610050823-standard-trixie@sha256:79be0d10…`) + 리소스 수준 `sync-wave: "1"` · CRD 12장 SMP 패치 `Delete=false,Prune=false` · 이미지 3개 태그+인덱스 digest(operator `a2701eb9…` · plugin `823a8893…` · sidecar `9880817c…`) · `ENABLE_INSTANCE_MANAGER_INPLACE_UPDATES "true"` · `webhook.port 9443` · `rbac.aggregateClusterRoles false` · `nodeSelector role=data` 둘 다 · requests 200Mi/100Mi · AppProject `platform` sourceRepos 차트 줄 삭제(D7 다섯 번째) + `clusterResourceWhitelist`에 `ClusterImageCatalog`(빌더 발견) · `tests/validate.sh` `HELM_CHART_TABLE` +2 · README 3곳). **코드(모노레포)**: `0b8917c`(계약 차트 표) · `100f9ed`(build-notes) · 이 절과 학습 로그·체크 커밋.
- **게이트·실측**(UTC, KST 병기):
  - **빌드·검증**: 렌더 35장(CRD 12 · ClusterRole 4 · ConfigMap 3 · Deployment/Service/SA/CRB/Certificate 2씩 · MWC/VWC/Issuer/Role/RoleBinding/ClusterImageCatalog 1씩) · kubeconform Valid 23 · Skipped = CRD 12만(ClusterImageCatalog·Issuer·Certificate는 datreeio 스키마로 실제 검증) · `validate.sh` PASS 38 · FAIL 0 · WARN 4(기존 SUC 플랜 이미지) · 자기검사 필터 25 케이스 0 실패. 독립 리뷰 두 렌즈(지시 준수 · k8s 보안/거짓 통과)는 둘 다 approve_with_fixes — 빌더의 PASS 전부 재현(렌더 sha256 `a02a1f9c…` 동일 · digest 4종 · 카탈로그 바이트 동일 · values 키 의심 0) · 지적 10건은 전부 문구(렌더 불변) → 수정 라운드 1 반영. CI: `validate` pass(5m 29s) · `render-diff`/`render-comment` pass(바뀐 디렉터리 3 — `platform/cnpg` +35장 · `clusters/oci-k3s/projects` · `bootstrap/argocd` 각 +2/−1) · `prod-approval` pass(gate skip).
  - **머지 → 반영**: 머지 08:57:05Z(17:57 KST) → Argo 폴링으로 리비전 인지 · operation 시작 **09:01:57Z**(머지 +4분 52초) → 종료 **09:02:23Z**(26초 · `successfully synced (all tasks run)` · 재시도 없음 · history id 0). 09:02:08Z `OrphanedResourceWarning` 2건(operator가 런타임에 만드는 Secret `cnpg-webhook-cert` · `cnpg-ca-secret`으로 본다 — agent-view는 Secret 목록을 읽지 못해 **운영자 확인**; Reloader의 `reloader-meta-info`와 같은 성격, 지우지 않는다).
  - **첫 sync 안의 순서(VD-C1 PASS)**: cert-manager 09:02:01Z 같은 초에 Issuer → CertificateRequest 승인 → `barman-cloud-server`·`barman-cloud-client` 발급 · operator 09:02:08–09Z 기동(webhook 9종 등록) · 플러그인 09:02:09Z 리스너 `:9090` · TLS 설정 · `Starting plugin barman-cloud.cloudnative-pg.io 0.14.0` · 리더 lease 획득. 카탈로그(리소스 wave 1)는 wave 0 Healthy 뒤 적용 — 한 operation 안에서 끝났다.
  - **판정(18:09:19 KST, agent-view · `.superpowers/t052/t052-verify.ps1 -Revision 5bd6faf…`) — ALL PASS**: Application Synced/Healthy · `sync.revision` = 머지 커밋 · `status.resources` 35 kind별 일치 · 전부 Synced/Healthy · ClusterImageCatalog Synced(Application 상태로 — agent-view는 직접 못 읽는다) · Deployment 2 = 1/1 Available · `nodeSelector role=data` · 이미지 digest 3/3 · 두 파드 `joshtech-cache` Running 재시작 0 · ConfigMap `ENABLE_INSTANCE_MANAGER_INPLACE_UPDATES="true"` · `SIDECAR_IMAGE` digest · CRD 12장 어노테이션 · Certificate 2 Ready · operator 로그 error 0. 로그 `.superpowers/t052/evidence/verify-2026-10-08.log`.
  - **VD-C2 webhook `caBundle` 드리프트(ESO VD-5 방식) — PASS**: sync 종료 +7분(09:09Z) · +10분(09:12Z, `reconciledAt` 09:08:23Z) · +13분(09:15Z, `reconciledAt` 09:14:32Z) · **+20분(09:23Z, `reconciledAt` 09:23:00Z)** 전부 Synced/Healthy — operator가 런타임에 채우는 `caBundle`은 희망 상태에 없어 Server-Side Diff가 드리프트로 보지 않는다(ESO·Reloader와 같은 결과). `ignoreDifferences` 불필요.
  - **VD-C5 자원(09:12Z `kubectl top`)**: operator 2m/27Mi(requests 50m/200Mi) · 플러그인 1m/11Mi(20m/100Mi) — Cluster가 없는 유휴 상태. T097이 pg-main 가동 뒤 다시 잰다.
  - **하네스(18:1x KST, agent-view)**: `cluster.tests.ps1` 36 PASS / 5 FAIL / 13 SKIP — **`argo-4-cnpg-crd` PASS(12 objects)** · `argo-4` PASS 32 유지 · SKIP은 argo-4-pg-main/strimzi/dragonfly(T053/T055/T057) 등 13. FAIL 5는 T052와 무관: `backup-1/2/3` = OCI `svc-verify` 세션 만료(60분) · `np-2-data-assert`/`np-2-kafka-assert` = T049가 정한 검사 Job 소유 과제(T050/T051 = 하네스 **작성** 과제)가 틀렸음이 T050·T051 체크로 드러난 것(아래 인계 ②). `data.tests.ps1` 3/12/1 — 실패 사유가 "CRD not installed (T052)"에서 **"Cluster data/pg-main not found (T053 deploys it)"**로 바뀜(기대대로) · `bucket-1/2`는 같은 OCI 세션 만료.
  - **마무리 검사(09:24–09:27Z = 18:24–18:27 KST, OCI 재인증 + np-2 매핑 정정 뒤, agent-view)**: `cluster.tests.ps1` **39 PASS / 0 FAIL / 15 SKIP** — `argo-4-cnpg-crd` PASS 12 · `backup-1/2/3` PASS(k3s 9 · vault 25 `.age`, 24h 내 각 1) · SKIP 15 = argo-4-pg-main/strimzi/dragonfly(T053/T055/T057) · **np-2-data-assert/kafka-assert `until T059` · np-2-authz-assert `until T085`**(정정된 소유 과제) · np-2-manual · np-3/4/5/6-live · ca-1 · mon-1 · limits-1/2. `data.tests.ps1` 3/12/1 — 전부 T053/T054 사유(`bucket-1` "0 objects under joshuatech-backup/pg-main/ … T053" · `bucket-2` WAL 0) · env-1 SKIP(T075). 로그 `.superpowers/t052/evidence/{cluster,data}-tests-final-2026-10-08.log`. T049 기준선(38/0/16)과의 차이 = `argo-4-cnpg-crd` SKIP → PASS 1건뿐.
- **실측으로 확정한 사실**:
  1. **첫 sync가 한 번에 끝났다** — `SkipDryRunOnMissingResource=true` + 리소스 수준 wave "1"(카탈로그) 조합에서 CRD established · Deployment Healthy · Certificate Ready를 기다린 뒤 CR이 적용됐고 재시도가 없었다. Argo의 같은-wave CRD 선적용(`ensureCRDReady`)만으로도 됐을 가능성이 크지만 측정하지 않았다 — wave "1"은 보수적 보강으로 유지.
  2. **CNPG webhook은 DELETE를 가로채지 않는다**(9개 webhook 전부 operations CREATE·UPDATE — ESO와 다르다). CR 삭제가 막히는 것은 finalizer(operator가 정리)뿐이다.
  3. **카탈로그·ImageCatalog·ObjectStore·DatabaseRole·Publication·Subscription·FailoverQuorum은 webhook 대상이 아니다**(대상 = backups · clusters · databases · scheduledbackups(+ validating poolers)).
  4. cnpg 차트는 `config.clusterWide: true`에서 Role/RoleBinding을 렌더하지 않는다(렌더의 Role 1쌍은 플러그인 leader-election). `-view`·`-edit` ClusterRole은 항상 렌더되고 `rbac.aggregateClusterRoles`는 라벨만 켠다 — false로 두어 검사 13.6 기준선(aggregate 5)을 지켰다.
  5. CRD 2장(`clusters` 464 KB · `poolers` 654 KB)은 256 KiB를 넘는다 — Argo는 SSA라 무관하지만 **수동 적용은 `kubectl apply --server-side`/`create`/`replace`만** 된다(클라이언트 사이드 apply는 `last-applied-configuration` 한도로 실패).
  6. 플러그인 mTLS 인증서(2160h/360h · `rotationPolicy: Always`)는 양쪽이 핫 리로드한다(cnpg-i-machinery v0.4.2 연결마다 재읽기 · CNPG 재등록) — 첫 갱신(≈ 2026-12-22, `status.renewalTime`으로 확정)은 VD-C9.
  7. 로컬 Git Bash에서 `validate.sh`·자기검사를 **동시에 둘 이상** 돌리면 MSYS fork 오류(`fork: retry` · `child_info::sync`)로 `yq 추출 실패` 거짓 FAIL이 난다 — 하네스는 한 번에 하나만, 판정은 CI.
- **상시 점검 명령(읽기만 · agent-view 가능)**: `pwsh -NoProfile -File D:\code\joshuatech_ver2\.superpowers\t052\t052-verify.ps1`(위 판정 전부 · 선택 `-Revision <main 커밋>`) · gitops `platform/cnpg/README.md` §7의 명령 묶음(`kubectl -n argocd get app platform-cnpg` · `-n cnpg-system get deploy,pod -o wide` · CRD 어노테이션 jsonpath — `-o` 값 전체를 작은따옴표 한 쌍으로 · `get certificate,issuer`). ClusterImageCatalog와 webhook `caBundle`은 운영자(admin)만 직접 읽는다 — agent는 Application `status.resources`로 본다.
- **절차 메모**:
  1. 세션이 두 번 끊기고(에이전트 한도 · PC 재부팅) 리뷰어가 두 번 재개됐다 — 하위 에이전트의 보고는 **받는 즉시 파일로 저장**한다(`.superpowers/t052/reviews/`). 워크플로 journal은 완료된 에이전트의 결과만 보존한다.
  2. `helm pull --repo`가 이 워크스테이션에서 깨져 있다(`no cached repo found … traefik-index.yaml`) — index.yaml의 tgz URL·`digest`로 직접 받아 sha256 대조했다(도구 함정 메모리).
  3. PR 머지는 운영자 명령 `gh pr merge 45 --squash --delete-branch --match-head-commit <40자>`로 — 원격 브랜치는 머지 때 지워지고 로컬은 컨트롤러가 `git branch -D`.
  4. 조회용 토큰(8h)과 OCI `svc-verify` 세션(60분)의 만료 시각이 다르다 — 하네스를 돌리기 전에 둘 다 확인한다(이번에 backup-*/bucket-*가 세션 만료로 FAIL했다).
- **인계**:
  1. **T053 선행 조건(리뷰 K1 · high)**: operator(ns `cnpg-system`) → 인스턴스 파드(ns `data`) **TCP 8000**(`/pg/status` · `/pg/backup` · `/update` — CNPG 1.30 security.md/networking.md "operator needs to communicate to each instance on TCP port 8000 … in case you add any network policy")이 계약 `contracts/network-policy.md` 매트릭스에 없고, :47이 "CNPG operator ↔ instance"를 `allow-same-namespace`로 오분류했다(operator와 인스턴스는 다른 ns). 순서: 계약 PR(행 추가 + :47 정정 · 5432는 문서 문면 — 열지 않고 시작해 로그로 VD) → gitops `platform/policies` PR(data ingress from cnpg-system `podSelector app.kubernetes.io/name=cloudnative-pg` 8000 · cnpg-system egress to data 8000) → `cluster.tests.ps1` np 단언 갱신 → T053. T052 sync는 영향 없음(Cluster 없음).
  2. **하네스 np-2 소유 과제 정정**: 검사 Job(`data-assert`·`kafka-assert`·`authz-assert`)의 소유 과제를 "Job이 존재·성공해야 하는 E2E 과제"(T059 · T059 · T085)로 바꾼다(2026-10-08 정정 커밋 — 아래 「마무리 검사」). 검사 Job Application(`platform/policies/tests`, AppProject `tests`)의 **생성**은 T057(data-assert 완성 시점, T054·T056 뒤)에 두고, kafka-assert는 T056, authz-assert는 T082 산출물 뒤에 성공한다.
  3. VD-C4(operator 로그의 플러그인 발견 줄 정확한 문구)는 Cluster가 생겨야 찍힌다 — T053에서. VD-C7(노드 간 webhook 경로)은 T053의 첫 Cluster apply가 곧 실측이다(운영자 `--dry-run=server`는 선택). VD-C9(인증서 첫 갱신 ≈ 2026-12-22) · VD-C10(8000 도달) · T097(배치 단언 · 자원 교정) · T098(metrics 8080 · `--log-level=debug` 로그 필터) · T116(Renovate — 차트 최신 0.29.1/0.8.1 · 카탈로그 13–17 항목 PR 소음).
  4. `OrphanedResourceWarning` 2건의 실체 확인(운영자 admin: `kubectl -n cnpg-system get secret` — `cnpg-webhook-cert` · `cnpg-ca-secret`이면 예상대로).

### T053 — Cluster `pg-main` · ObjectStore `oci-backups` · ScheduledBackup `pg-main-daily` (2026-10-13)

> **완료(2026-10-13).** 선행 PR #46(정책 한 쌍 + 백업 자격 ES) → 본 PR #47(squash → main `a769359`) 머지 뒤 Argo가 **한 번의 operation(69초 · 재시도 0)**으로 ObjectStore → Cluster(Healthy 대기) → ScheduledBackup을 올렸고, `immediate` 첫 Backup이 **3초**에 completed — kv에 시드된 S3 키 쌍과 OCI S3 호환 경로(체크섬 env)가 처음으로 실증됐다. 첫 상태 있는 데이터베이스가 라이브다: **이 시점부터 노드 B 재이미지는 데이터 소실 경로**(§2 머리 경고 · 복원 런북 T058 전까지 금지).

- **설계·결정**: `specs/003-platform-foundation/design/build-notes.md` 「T053」(D1–D10 · 리뷰 3라운드 · 사고 2건) · 계약 개정 4건 — `network-policy.md` operator → data 8000 행(모노레포 `0045754`) · `gitops-repo.md` secrets 행 3장(`6728960`) · **§validate.yml 1 CRD 스키마 출처 = 저장소 렌더 CRD 파생 1순위 · §Application 규약 예외(`ApplyOutOfSyncOnly` + `retry`) · §삭제 보호에 ObjectStore**(`a1bf712`) · Argo 기본 retry · 8000 역할 정정(`eb1deb1`). 운영자 절차 정본은 gitops `platform/cnpg-cluster/README.md`(§0 소유/비소유·선행 조건 P1–P9 · §1 첫 배포 순서·증상표 · §2 확인 명령 · §3 VD-1~14 · §4 값 근거 · §5 위험·되돌리기 · §6 인계).
- **코드(gitops, squash)**: **#46** `c53ba2d`(`platform/policies` `data/allow-from-cnpg-operator` · `cnpg-system/allow-egress-to-data` TCP 8000 · validate `PORT_TABLE` + 케이스 `pol-port-cnpg-8000` · ES `secrets/data/oci-s3-backup`(store `vault-platform` · `platform/oci/s3` → 키 `ACCESS_KEY_ID`·`ACCESS_SECRET_KEY`·`REGION` · Owner) · 배달자 3장) · **#47** `a769359`(두 커밋 squash — `63ee725` **관문**: `tests/validate.sh` 검사 1 두 패스(렌더 수집 → 렌더 CRD에서 `<group>/<kind>_<version>.json` 파생 → kubeconform `default → 파생 → datreeio`) + 자기검사 `crd-schema-repo-first/reject` · `6a0005f` **매니페스트 3장**(ObjectStore wave 0 · Cluster wave 1 · ScheduledBackup wave 2 — 값은 과제 문면 + research CNPG-D4 파라미터 · `serverName`·`suspend` 미기재) + Application `platform-cnpg-cluster`에 `ApplyOutOfSyncOnly=true` + `retry`(limit 5 · 30s ×2 · 5m) + README 3곳). **코드(모노레포)**: 계약 4커밋 · build-notes `f9cbc7a` 외 · 이 절 · 학습 로그 · 체크 커밋.
- **게이트·실측**(UTC, KST 병기):
  - **관문의 거짓 음성(사고 → 설계)**: 빌드 r1에서 `validate.sh` 검사 1이 `ObjectStore` `data.compression: lz4`를 거부(PASS 37 · FAIL 1) — kubeconform이 쓰는 datreeio 카탈로그의 `objectstore_v1.json`이 **2025-06-17 사본**(enum bzip2·gzip·snappy)이고 라이브 차트(plugin-barman-cloud 0.7.1 = v0.14.0) CRD는 lz4를 받는다. 문면 변경 대신 **관문을 고쳤다**(위 `63ee725`). 효과: 실제 트리 `CRD 47개 → 스키마 파일 51개(그룹 8개)`가 datreeio 대신 저장소 CRD로 검증된다(드리프트 0 · 파생 오버헤드 ≤ 13초).
  - **빌드·검증**: 렌더 3장(sha256 `0a17e362…` — 리뷰 3라운드 내내 불변) · CRD 전수 대조(leaf 21/29/6 — 업스트림 release-1.30 / v0.14.0 = 라이브 차트 CRD) · kubeconform 파생 1순위 Valid 3(datreeio 단독 Valid 2) · 컨트롤러 단독 `validate.sh` **PASS 38 · FAIL 0 · WARN 4**(378초) · 독립 리뷰 두 렌즈 × **3라운드** = 지적 25건(high 0 · medium 5: 관문 거짓 음성 · Argo Degraded 전이 · 하네스 동시 실행 · Argo 기본 retry 누락 · 파드 QoS Burstable) 전부 반영/결정. CI(`validate` 6m7s): 검사 PASS 38 · FAIL 0(37초) + **자기검사 167 케이스 실패 0**(Linux 러너 ≈ 5분 — Windows 로컬 46분) · `render-diff` head 일치 · `prod-approval` pass(해당 없음).
  - **머지 → 반영**: 머지 09:37:01Z(18:37 KST) → operation 시작 **09:41:48Z**(+4분 47초, root 폴링) → `Setting up primary`(initdb Job) → `Waiting for the instances to become active` → **09:42:57Z Succeeded**(69초 · `retryCount` 0 · **Degraded 전이 없음** — 첫 배포 경로는 health 대기만 거쳤다) → 09:43:01Z Application `Synced/Healthy` · Cluster `Cluster in healthy state`(ready 1) · Pod `pg-main-1` 노드 B(`joshtech-cache`) Running 재시작 0 · **qosClass Burstable**(VD-14 — 사이드카 requests ≠ limits, 설계 예측 일치) · ScheduledBackup 09:42:57Z 생성 → Backup `pg-main-daily-20261013094257` **09:42:58 → 09:43:01Z completed**(backupId `20261013T094258` · endWal `000000010000000000000003` · method plugin). 머지 → Synced ≈ **6분**. ContinuousArchiving=True(`ContinuousArchivingSuccess` · 09:42:53Z — 플러그인 경로에서 조건이 갱신된다 = VD-2 PASS) · LastBackupSucceeded=True.
  - **판정(18:44:37 KST, agent-view · `.superpowers/t053/t053-verify.ps1 -Stage post -Revision a769359…`) — ALL PASS**: 선행 정책 2장 모양 · ES SecretSynced(refresh 09:40:30Z) · `platform-secrets` 3장 · Application Synced/Healthy · `sync.revision` = 머지 커밋 · `status.resources` 3 Synced · Cluster phase/인스턴스 1/1 · 이미지 = 카탈로그 major 18 digest(`18.6-202610050823-standard-trixie@sha256:79be0d10…`) · 어노테이션 `Delete=false,Prune=false` · 조건 5종 True · PVC `pg-main-1` 40Gi local-path Bound · ScheduledBackup(next 17:00Z) · Backup completed 1/1. 로그 `.superpowers/t053/evidence/live/{sync-watch,verify-post}-2026-10-13.log`.
  - **라이브 VD(18:44–19:06 KST, 읽기 전용 관찰자 · agent-view · 보고 `.superpowers/t053/reviews/live-vd-observer-2026-10-13.md`)**: **PASS 9** — VD-1(첫 Backup completed 3초 · backupId `20261013T094258` · beginWal = endWal `0…03`) · VD-2(ContinuousArchiving True "Continuous archiving is working") · VD-4(사이드카 env 13 — 체크섬 2 포함 · 로그에 Signature/checksum 오류 0) · VD-5(operator 로그 128행 — error/timeout/refused/8000/5432 매칭 0 · 기동 때 인스턴스 매니저의 `TLS handshake error` 1회 09:42:51Z = 인증서 적재 0.15초 전 첫 `/pg/status` 연결 → **8000 도달의 직접 증거** · 재발 0) · VD-6(09:48Z `kubectl top`: postgres 6m/71Mi vs 1 CPU/2Gi · 사이드카 0m/25Mi vs 50m/128Mi — T097 입력) · VD-7(operation 1회 · 69초 · ScheduledBackup은 Cluster Healthy 뒤 생성) · VD-8(노드 B · PVC 40Gi local-path Bound) · VD-11(Succeeded · retryCount 0 · Failed 0 · 수동 Sync 0 · **리소스 3 Synced 유지 ≈ 17분**) · VD-14(qosClass **Burstable** — 사이드카 requests ≠ limits). **OPERATOR 4** — VD-3(OCI 세션 만료 · 재인증 뒤 버킷 확인) · VD-9(Secret 키 — 간접: Cluster status `certificates.*` = `pg-main-ca`/`-server`/`-replication` · `-app`) · VD-10(Role/RoleBinding — 플러그인 로그 `Creating role name=pg-main…` 09:41:51Z) · VD-12(`SHOW wal_compression` exec — 대리: 재시작 0 · `invalid value` 로그 0). **NA 1** — VD-13(≈ 2026-11-13 뒤). 반증 검증자 2명은 세션 종료로 미완 → 2026-10-14 재실행(아래 하네스와 함께).
  - **관찰자가 찾은 사실(판정 밖 · 인계)**: ① 라이브 `spec.postgresql.parameters` **29개 vs 선언 8개** — mutating webhook `Default()`가 CNPG 기본값 21개를 spec에 합쳤는데 Argo는 Synced를 유지했다(SSA managed fields) → `ApplyOutOfSyncOnly` 단일 step 전제 유지 · 기본값과 **다른** 값으로 바꾸는 PR에서 diff 동작 재확인(VD-11 후속). ② `status.firstRecoverabilityPoint` · `lastSuccessfulBackup(ByMethod)`가 completed +18분에도 **비어 있다** — 플러그인 경로에서 미갱신(원인 미확인) → T059·T098 검사·알림은 Backup 객체 · `LastBackupSucceeded` 조건 · 사이드카 지표를 쓴다. ③ **WAL 아카이브 주기(10-14 버킷 실측으로 정정)**: initdb·백업 같은 활동 뒤에는 `archive_timeout` 300초마다 세그먼트가 스위치돼 `0…04` 09:48Z · `0…05` 09:53Z 두 개가 올라갔지만, **진짜 유휴 구간 09:53Z → 17:00Z(7시간)에는 WAL 0개** — 다음 세그먼트 `0…06`·`0…07`은 예약 백업(17:00Z)이 만들었다. 즉 하네스 `bucket-2`의 "유휴면 늘지 않는다" 전제는 **유지**되고, "활동 직후 ≈ 5분"만 예외다(T059: 관찰 창을 활동 뒤 ≥ 10분으로). 관찰자의 첫 보고("유휴에도 300초마다")는 첫 15분만 본 해석이었다. ④ Argo `status.resources[].health`가 3개 전부 **비어 있다**(앱 health는 Healthy) — Argo CD 3.x 리소스 health 비영속 기본값으로 추정 → gitops README §2의 기대('Cluster pg-main Synced Healthy') 정정 · 판정은 앱 health · Cluster phase · Events로(docs 후속 PR). ⑤ `OrphanedResourceWarning` 1(ConfigMap `cnpg-default-monitoring` — operator 산출물 · 조치 불필요 · README §0 런타임 객체 후보). ⑥ 머지 → Argo 감지 4분 47초가 전체 6분의 대부분(실제 적용·기동·백업 73초) — README §1 "전체 ≈ 5분"은 감지 지연 포함으로 읽는다. ⑦ operator·플러그인·pg-main-1이 모두 노드 B라 8000 정책은 같은 노드 트래픽으로만 실측됐다(정책은 노드 무관).
  - **2026-10-14 마무리(토큰 재발급 · OCI 재인증 뒤, agent-view · svc-verify)**: ① **예약 백업이 돌았다** — `pg-main-daily-20261013170000`(17:00:00Z = 02:00 KST · 1초 · backupId `20261013T170000` · WAL `0…06`) completed → ScheduledBackup `lastScheduleTime` 17:00Z · next 10-14 17:00Z. ② **VD-3 PASS** — 버킷 `pg-main/pg-main/` 아래 13 오브젝트만: `base/<backupId>/{backup.info, data.tar.lz4}` 2세트(≈ 6.3 MB — 빈 DB) · `wals/0000000100000000/0000000100000000000000{01…07}.zst` 7 + `.backup.zst` 2 · 다른 접두 0 · 전부 zstd. ③ `firstRecoverabilityPoint` · `lastSuccessfulBackup(ByMethod)`는 예약 백업 뒤에도 **빈 값**(플러그인 경로 미갱신 — 확정 · T059/T098 신호 선택에 반영). ④ **하네스**: `data.tests.ps1` **9 PASS / 6 FAIL / 1 SKIP** = 기대값(FAIL 6 = db-1/2 · role-1/2 · job-1/2 전부 "T054 deploys them" 사유 · `bucket-1` 베이스 4 오브젝트 · `bucket-2` WAL 7 최신 3 연속 · env-1 SKIP T075) · `cluster.tests.ps1` 1차 40/1/13(`mon-1`이 터널 연결 리셋 `wsarecv: forcibly closed`로 조회 실패 — 일시 오류) → 재실행 **40 PASS / 0 FAIL / 14 SKIP** = T052 기준선(39/0/15)에서 **`argo-4-pg-main` SKIP → PASS** 1건만 바뀜 · `mon-1` SKIP until T098 · backup-1/2/3 PASS. 로그 `.superpowers/t053/evidence/live/{data-tests,cluster-tests,cluster-tests-…-rerun}-2026-10-14.log` · `bucket-objects-2026-10-14.txt`. 하네스 강화 후보: 터널 조회 일시 오류(0.7–2%)를 단언 안에서 2–3회 재시도(mon-1처럼 한 번뿐인 조회) — T098/T097 때. ⑤ **반증 검증자 2명(10-14 10:59–11:19 KST · 읽기 전용 · `reviews/live-vd-verifier-{backup,argo-net}-2026-10-14.md`)**: 관찰자 PASS 9건 **전부 confirmed · 반증 0**(16시간 뒤 재조회라 안정성 주장은 강화 — Argo Synced/Healthy ≈ 16.3h · 재시작 0 · 사이드카 로그 오류 0) · VD-3는 검증자도 버킷 13 오브젝트로 직접 닫음 · VD-10은 이름까지(Role/RoleBinding `pg-main-barman-cloud` · SA `pg-main`) · unverifiable = VD-9/12(권한 경계 — 간접 증거 전부 양성) · VD-13(미도래) · Events 기반 세부(**이벤트 TTL 1시간으로 소멸** · Argo 컨트롤러 로그 보존도 22:02Z부터) · refuted 1 = 관찰자의 "유휴에도 300초마다 WAL"(위 ③으로 정정됨). **검증자 추가 발견**: (a) operator 로그 `level=error` 2행(15:33Z · 00:35Z `Error while connecting to plugin (logical) … context canceled` — 플러그인 재등록 경합 · 무해) + 백업 컨트롤러 requeue 노이즈(`Backup is already running … startedAt <nil>` ×2 · `retrying in 60 seconds`) = 백업 1건당 정상 로그 → T098 로그 grep 거짓 양성 목록 (b) **사이드카 지표(:8080 `Serving metrics server`)는 containerPort 미선언 + 정책 9187/9404만이라 스크레이프 불가** → T098 입력(monitoring → data 8080 정책 또는 다른 경로) (c) `status.resources[].health` 빈 값은 **22개 Application 전부**(`argocd-cmd-params-cm`에 `controller.resource.health.persist` 미설정 = Argo 3.x 기본 비영속) → README §2 정정 · 하네스는 앱 health · CR phase로 (d) ScheduledBackup webhook 검증이 약 1시간마다 기록돼도 Argo Synced 16h 유지 = VD-11 안정 (e) PITR 체인: WAL 01–07 연속 · 공백 0 · 버킷 15.3 MB (f) Argo 컨트롤러 `DiffFromCache … cache: key is missing` ×4 — 무해. **절차 교정**: 머지 뒤 Events 기반 판정(Backup Starting/Completed · health 전이 · PSA FailedCreate)은 **+60분 안에 `get events -o json`을 저장**해야 뒤에 재검증할 수 있다(이번엔 관찰자 사본만 남음).
- **실측으로 확정한 사실**:
  1. **검사 관문도 오래될 수 있다** — 공개 CRD 카탈로그 사본은 라이브 CRD보다 늦다. 저장소가 인플레이트하는 차트의 CRD에서 스키마를 파생하면 출처가 라이브와 항상 같다(이제 ESO·cert-manager·Traefik·Argo·CNPG CR 전부 그 스키마로 판정된다). 범위 밖 발견: kubeconform `default` 카탈로그(`master`)에는 `CustomResourceDefinition` 스키마가 없어 CRD 문서 자체는 Skipped다(기존 동작).
  2. **Argo 내장 CNPG Cluster health는 정상 운영 phase를 Degraded로 매핑한다**(`Applying configuration` · in-place 재시작 · switchover · failover · 사용자 조치 대기 · major 업그레이드). 다단계 wave sync는 Degraded 전이에서 Failed로 닫히고, 자동 sync는 **기본 retry 5회(5s ×2 · 3m — 대기 10·20·40·80·160 s ≈ 5분 · 2026-10-16 정정: 이전 표기 ≈ 2.6분은 증가 전 지수로 셈한 값)**를 소진하면 같은 리비전으로 다시 시작하지 않는다 — 소스 판독(gitops-engine `sync_context.go` · `appcontroller.go`). 첫 배포에서는 전이가 없었다(VD-11 첫 항목) — 파라미터 변경 PR이 첫 실측(계약 예외 `ApplyOutOfSyncOnly`가 한 장 변경을 단일 step으로 만든다).
  3. **파드 QoS는 파드 단위다** — Cluster 컨테이너 requests = limits여도 플러그인 사이드카(requests ≠ limits · CPU limit 없음)가 들어오면 Burstable. CNPG의 `PG_OOM_ADJUST_VALUE=0`(Guaranteed 조건)은 기대하지 않는다. 사이드카 CPU 상한은 백업 압축을 늦추고 requests 상향은 노드 B 예산(T055·T057 동거)이라 **T097에서 VD-6 실측 뒤 결정**.
  4. **플러그인 사이드카는 `spec.initContainers`의 native sidecar**(restartPolicy Always · 고정 이름 `plugin-barman-cloud`) — `spec.containers`만 보는 명령은 빈 값을 낸다. 사이드카 ↔ 인스턴스 매니저는 파드 안 unix 소켓(`/plugins`), 밖으로는 kube-api 6443 · OCI 443만 — data → cnpg-system 9090은 필요 없다.
  5. **8000은 상태 수집(`/pg/status`) · in-place update 경로다. 백업 시작은 `pods/exec`** — `method: plugin`도 같다(`IsManagedByInstance` → `ExecCommand`). 5432는 operator가 쓰지 않는다(열지 않은 채 첫 백업·상태 수집이 됐다 — 로그 판정은 VD-5).
  6. **Backup 객체 수명**: 보존 만료 뒤 사이드카가 카탈로그에 없는 Backup 객체를 지워 ≈ 30개로 수렴(VD-13 · 31일 뒤). 반대 방향(Backup CR·ScheduledBackup 삭제 → 버킷 오브젝트 삭제)은 없다. 버킷 versioning + lifecycle 60일은 **실수 삭제용** — `svc-s3-backup`의 `manage objects`는 버전 삭제까지 허용하므로 키 유출 방어가 아니다(권한 분리 = infra 후속 T097/T116).
  7. **하네스는 한 번에 하나만** — 두 에이전트의 `validate.sh`·자기검사가 겹치자 `tests/.tmp` 공유(고정 경로 · 시작/종료 때 삭제)로 양쪽 결과가 무효가 됐다. 하네스 지시에 "실행 전 `ps`로 `bash tests/validate` 프로세스 0 · `tests/.tmp` 부재 확인"을 넣는다. 전체 자기검사는 Linux(CI ≈ 5분 · WSL2)가 Windows(46분)보다 빠르다.
- **상시 점검 명령(읽기만 · agent-view 가능)**: `pwsh -NoProfile -File D:\code\joshuatech_ver2\.superpowers\t053\t053-verify.ps1 -Stage post`(선택 `-Revision <main 커밋>`) · gitops `platform/cnpg-cluster/README.md` §2 명령 묶음(`kubectl -n argocd get app platform-cnpg-cluster -o jsonpath='{.status.operationState.phase} {.status.operationState.retryCount}'` · `-n data get cluster pg-main` · `get backup,scheduledbackup` · `get pod pg-main-1 -o jsonpath='{.status.qosClass}'` · 사이드카 로그 `-c plugin-barman-cloud`). ObjectStore(`barmancloud.cnpg.io`)는 agent-view가 읽지 못한다 — Application `status.resources`로 본다. 버킷 오브젝트는 운영자 `svc-verify` 세션(60분)으로 `oci os object list --bucket-name joshuatech-backup --prefix pg-main/`.
- **절차 메모**:
  1. 세션 압축(/compact)은 백그라운드 워크플로를 죽이지 않는다 — 에이전트 생존은 transcript mtime으로 판정한다. "죽었다"고 오판해 같은 슬라이스의 빌더를 또 띄웠고, 뒤 빌더가 동시 편집을 감지해 BLOCKED로 멈춘 것이 충돌을 막았다. 워크플로 프롬프트를 파일 경로로 넘긴 덕에 파일 편집으로 다음 라운드를 조종했다.
  2. 하위 에이전트(infra-builder) 출력 파일이 0바이트인 경우가 있다 — 보고 글은 도착 즉시 `.superpowers/t053/reviews/`에 저장한다.
  3. PR 머지는 운영자 명령 `gh pr merge 47 --squash --delete-branch --match-head-commit <40자>` · 로컬 브랜치는 컨트롤러가 `git branch -D`.
- **인계**:
  1. **T054**(`platform/cnpg-databases/`): `Database` 4 · `DatabaseRole` 6(app 2 `login: true` 명시 · pod owner 2 `bypassrls` · 공유 owner 2) · 전부 `cluster.name: pg-main` · 하네스 db-/role-/job- 6건이 PASS로 바뀐다. 검사 1은 이제 저장소 CRD로 Database/DatabaseRole을 판정한다.
  2. **T056**: CA 미러 ES — Secret `pg-main-ca`의 `ca.crt`만(VD-9에서 존재 확인). **T058**: 복원 런북(PITR = 클러스터 전체 · `serverName` 다른 이름 · 노드 B 재이미지 선행 조건은 §2 머리). **T059**: VD-2 결과(ContinuousArchiving 플러그인 경로 갱신 = True)로 하네스 bucket-2 유휴 가지 규칙 유지 · VD-13(Backup 객체 수렴). **T097**: 파드 QoS 결정(VD-14 · VD-6 `kubectl top`) · 배치 단언 · 버킷 비용 · S3 키 권한 분리(T116과 공유). **T098**: 9187 스크레이프 · `CnpgBackupStale` · ContinuousArchiving False 알림 · PVC 사용량.
  3. **VD-11 후속**: 첫 **파라미터 변경 PR**에서 `operationState` 전이(Degraded 전이 · `retryCount` · 단일 step 여부)를 실측하고, Cluster가 `Synced`로 안정되지 않으면(webhook 기본값 주입) 1차 `ServerSideDiff=true`(계약 예외 개정 뒤). **VD-12**(`SHOW wal_compression` = zstd)는 운영자 exec — 기동 정상(재시작 0 · `invalid value` 로그 없음)으로 간접 확인.
  4. 자기검사를 WSL2에서 돌릴 도구 설치(일회 20–30분) — 다음 과제 시작 때.

### T054 — DatabaseRole 6 · Database 4 · 자격 ExternalSecret 6 · PostSync Job `cnpg-databases-access` (2026-10-15)

> **완료(2026-10-15).** 운영자 kv 시드(§4 T054 실행 기록 · 16:3x KST) → gitops PR #48(squash → main `4bb185d572b9c4da785e65e1b03d655f67cc1968`) 머지 16:35:46 KST → Argo가 2분 39초 뒤 리비전을 잡아 **한 번의 operation(43초 · `retryCount` 0 · Degraded 전이 없음 · Warning 이벤트 0)**으로 ExternalSecret 6 → DatabaseRole 6 → Database 4 → PostSync Job을 올렸다. Job은 36초에 `RESULT: PASS` **정확히 6 id** · `SUMMARY: pass=6 fail=0`. 확인 스크립트 ALL PASS(25) · 하네스 `data.tests.ps1` **13 / 2 / 1** · `cluster.tests.ps1` 40 / 0 / 14 = 기대값. 이 시점부터 pod DB 2개는 PUBLIC CONNECT가 회수되고 app/owner role만 붙을 수 있다(교차 거부 증거의 첫 반 — T059가 Job으로 증명한다).

- **설계·결정**: `specs/003-platform-foundation/design/build-notes.md` 「T054」(결정 C1–C13 · 리뷰 3렌즈 × 6라운드 · 사고 2건) · 계약 개정 2건(모노레포 `8ab7ce3` Application 규약 예외 두 번째 사례 + data-model §7 세션 기본값 주체 · `edc532d` validate 3 「CNPG 데이터 보존」 + §7 접근 경계) · 운영자 블록 `specs/003-platform-foundation/design/t054-blocks/`(시드 · 정리 ①② · 하네스 92 시나리오 · 2771 단언) · 모노레포 `c61173b`.
- **코드(gitops, squash #48 → `4bb185d`)**: 관문 `4cfebb2`(검사 `3.8 CNPG-retain` — Database `ensure ≠ absent` · `databaseReclaimPolicy: retain` 명시 · DatabaseRole `databaseRoleReclaimPolicy: retain` 명시 · 원본 + 렌더 · 별칭 해제 · 픽스처 6종) · 매니페스트 `8ee2db6`(`platform/cnpg-databases/` 17장 — ES 6 wave 0 · DatabaseRole 6 wave 1 · Database 4 wave 2 · PostSync Job · Application 예외 `ApplyOutOfSyncOnly` + retry · 검사 Job id `role-attrs` · `app-session-timeouts`). CI validate 6분 8초 · 자기검사 173/0 · 렌더 diff 3디렉터리(apps 변경 1 · cnpg-databases 추가 17 · policies/tests 변경 2).
- **게이트·실측**(UTC, KST 병기):
  - **시드 → 머지**: §4 T054 「실행 기록」(16:3x KST · 6경로 생성 v1 · 되읽기 해시 일치 · STOP 0) → 머지 07:35:46Z(16:35:46).
  - **머지 → 반영**: operation 시작 **07:38:25Z**(+2분 39초 · root 폴링) → ES 6장 `refreshTime` **07:38:25–26Z**(Ready=True · SecretSynced — 시드 선행의 효과: Degraded 전이 없음) → DatabaseRole/Database 적용 → Job 파드 생성 **07:38:32Z** → init ⓪ `pod-db-connect` 접속 대기(시도 1 `Connection refused` · 시도 2 `password authentication failed`(role 비밀번호 적용 전) · **시도 4 성공** — 결정 C1의 "app role이 보일 때까지 대기"가 실제로 필요했다) → ① `shared-db-connect` → ② `app-session-defaults` → Job 완료 **07:39:08Z**(36초) → operation **Succeeded 07:39:08Z**(`successfully synced (all tasks run)`).
  - **같은 초의 두 번째 operation**(07:39:08Z): DatabaseRole 6장만 재적용(`operationState.syncResult.resources` = DatabaseRole 6 · `startedAt = finishedAt`) → DatabaseRole `metadata.generation` **3**(webhook 기본값 `inherit: true` · `connectionLimit: -1` 주입 · finalizer `cnpg.io/deleteRole`) · Database generation 1 · 이후 07:44Z까지 operation 없음 · Synced/Healthy 유지(VD-7 통과 — 재적용 원인은 아래 관찰자 보고). 부작용: 이 operation이 `syncResult`를 덮어 PostSync hook의 `hookPhase`를 더 읽을 수 없다(gitops README VD-4 ②의 한계 실측) → hook 판정은 Job 자체 상태(`succeeded=1` · RESULT/SUMMARY)로 한다.
  - **판정(agent-view · `.superpowers/t054/t054-verify.ps1 -Stage post -Revision 4bb185d…`)**: 07:39:30Z 1차 **27 PASS · 1 FAIL(app-3)** → FAIL은 스크립트 기대 오류(Argo 3.x는 hook Job을 `status.resources`에 `hook: true` · status 없음으로 넣어 17 = 리소스 16 + hook 1) → 비-hook 16만 세도록 교정 → 07:44:22Z 재실행 **ALL PASS 25**: who · pg(Cluster healthy · ready 1) · store 2 · app-1(Synced/Healthy · op Succeeded · retry 0) · app-2(revision = 머지) · app-3(비-hook 16 Synced · hook 1) · es-* 6(SecretSynced · store · 경로 · basic-auth · `cnpg.io/reload` · refresh 07:38:25–26Z) · role-* 6(applied · gen 3 · login · bypassrls owner만 true · passwordSecret · retain) · db-* 4(applied · owner · retain · pod DB 2 `vector` applied) · job-1(succeeded 1 · 07:38:32→07:39:08) · job-2(RESULT PASS 6 = 정확 집합 · SUMMARY pass=6 fail=0).
  - **Job 로그 사실**(`evidence/live/job-logs.txt` · 값 바늘 0): pod DB 2 `datacl`에서 PUBLIC CONNECT 회수 · `<db>_app` · `<db>_owner` CONNECT · 공유 DB 2 `{=T/<owner>,<owner>=CTc/<owner>}` · app role 2 `rolconfig` `statement_timeout=15s` · `idle_in_transaction_session_timeout=30s` · `EVIDENCE: pg_extension vector=0.8.6 schema=public`(두 pod DB · research 미확인 항목 → **pgvector 0.8.6 확정**).
  - **하네스**(agent-view · 07:40–07:45Z): `data.tests.ps1` **13 PASS / 2 FAIL(job-1/2 = tests Application 미배포 · T059) / 1 SKIP(env-1 · T075)** · `cluster.tests.ps1` 40 / 0 / 14(SKIP = T055 · T056 · T057 · T059 · T075 · T085 · T098 · 운영자 수동 프로브) — T053 §6 인계의 기대값과 일치. 머지 뒤 `tests/platform/data.tests.ps1` 머리 주석·pending 상수를 현재 상태로 갱신(결정 C12 — `$jobPendingIds = @()`).
- **확인 스크립트 교정 2건**: job-2 `RESULT ≥ 4` → id 6개 정확 집합(정렬 · Ordinal) · app-3 hook 항목 제외. **블록 교정 0**(운영자 시드 블록 · 정리 블록은 머지 전 하네스 92/2771 그대로).
- **실측으로 확정한 사실**: ① Argo CD 3.5.2는 hook 리소스를 `status.resources`에 `hook: true` · sync status 없음으로 올린다 ② 뒤따른 operation(selfHeal 재적용)이 `operationState.syncResult`를 덮으면 이전 hook의 `hookPhase`는 사라진다 — hook 판정의 정본은 Job 객체 ③ CNPG DatabaseRole webhook이 `inherit` · `connectionLimit` 기본값을 주입하고 Argo가 즉시 1회 재적용했지만 루프는 아니다(generation 3에서 멈춤 · Synced 유지) ④ PostSync Job의 첫 접속은 role 비밀번호 적용보다 빠를 수 있다(시도 2 `password authentication failed`) — 대기 루프 없이는 Job이 실패했을 것 ⑤ 머지 전 시드면 ES는 operation 시작 1초 안에 SecretSynced(늦은 시드 절차는 이번에 쓰지 않았다 — 미실측).
- **인계**: **T056**(CA 미러 ES `pg-main-ca` — 이 Job은 ns `data`의 operator 산출 Secret을 직접 마운트했다) · **T059**(tests Application 배포 → job-1/2 PASS 후보 · 교차 거부 증거 = Job ⓪ 결과 + data-assert `pg-cross-db-denied`) · **T072**(migrate Job 첫 단계에 같은 REVOKE/GRANT — 이중 멱등 · 이미 적용된 상태를 다시 만나도 성공해야 한다) · **T097/T116**(VD-9 — 새 LOGIN role 6개의 `postgres` · `platform` · `template1` PUBLIC CONNECT 공백 · 운영자 psql 실측) · **T084**(회전 절차 · VD-8 `cnpg.io/reload` 반영 실측) · 다음 DatabaseRole 변경 PR에서 generation이 더 오르지 않는지(VD-7 후속).
- **관찰자 VD(읽기 전용 · agent-view · 07:48Z · 보고 `.superpowers/t054/reviews/live-vd-observer-2026-10-15.md`)**: **PASS 5**(VD-1 · VD-2 CR · VD-3 CR+Job 증거 · VD-4 ①②③④ · VD-6 · VD-7) · **운영자 몫 4**(VD-2 `pg_roles` · VD-3 `pg_extension` · VD-5 · VD-8 · VD-9 — Secret 키·라벨은 agent-view가 Secret을 못 읽어 Job의 username=role 검사 PASS로 간접 증명). 발견:
  - **첫 operation은 옛 syncPolicy로 돌았다**(컨트롤러 로그 07:38:25Z "Initialized new operation" SyncOptions에 `ApplyOutOfSyncOnly` 없음 · retry 기본) — root가 새 Application CR을 적용한 시각은 **07:38:35Z**(child 첫 operation보다 10초 뒤). gitops README VD-6이 예고한 경합이 실제로 일어났고 영향은 없었다(첫 시도 성공). `operationState.operation`은 뒤따른 selfHeal op의 기록이라 README VD-6의 jsonpath로는 첫 op 정책을 알 수 없다 → 정본은 `kubectl -n argocd get events --field-selector involvedObject.name=<app>`(OperationStarted/Completed · "Partial sync"로 selfHeal 구분) + 컨트롤러 로그 — **Events TTL 1h**라 08:05Z에 `evidence/live/events-*.json` · 컨트롤러 로그 발췌 · 인스턴스 매니저 로그 발췌로 저장했다.
  - **DatabaseRole generation 3의 원인은 webhook 기본값이 아니다**(소스+라이브 정합 추론 · 직접 관측은 아님): CNPG 1.30 인스턴스 매니저가 finalizer를 전체 객체 `Update`로 넣는데 `RoleConfiguration`의 bool 6종(superuser · createdb · createrole · replication · bypassrls · login)이 `omitempty`이고 CRD `default`가 없어 선언한 `false`가 본문에서 떨어진다(gen 2) → Argo diff "선언 필드 누락" → selfHeal 부분 sync(`skipHooks: true` · DatabaseRole 6만 · `autoHealAttemptsCount 1`)가 되살린다(gen 3) → finalizer 추가/제거 때만 Update하므로 재발 없음(07:48Z까지 operation 0). 대조군: Database 4장은 같은 finalizer Update를 겪고도 gen 1 · Synced(선언한 false bool 없음). `inherit: true` · `connectionLimit: -1`은 CRD 스키마 기본값(어느 매니저 소유도 아님 · diff 무시). **selfHeal이 꺼져 있었다면 영구 OutOfSync** — 새 DatabaseRole마다 부분 sync 1회가 정상이다. 직접 검증 = 다음 DatabaseRole 생성 직후 1초 안 `-o yaml`로 `superuser` 등 부재 확인(인계).
  - **PG 준비는 wave보다 늦다**: DatabaseRole·Database CR은 내장 health가 없어 즉시 Healthy → PostSync Job이 07:38:32Z에 떴지만 PG의 role은 ≈07:38:53–07:39:00(인스턴스 매니저 30초 requeue — 비밀번호 Secret Get 오류를 조용히 재시도 · error 로그 없음), DB는 07:39:00에 생겼다(`CREATE DATABASE` 11회 `role "<owner>" does not exist` 뒤 성공 · `created extension` ×2). Job ⓪의 시도 1 `Connection refused`는 PG 로그에 없다(TCP 수준 — K3s 내장 netpol이 새 파드 IP를 `allow-same-namespace`에 넣기 전의 첫 패킷 REJECT 경합으로 추정 · 노드 접근 없이 미검증) · 시도 2·3 `password authentication failed`(role 미생성) · 시도 4 성공 07:39:03Z. **즉시 접속하는 Job(T059 data-assert · T072 migrate)은 재시도 루프가 필수.**
  - 그 밖: 17장 전부 `requiresDeletionConfirmation`(Delete=confirm) · hook Job `requiresPruning: true`(prune false라 실효 없음) · `OrphanedResourceWarning 1`은 2026-10-13(T053 부트스트랩)부터 — T054 밖 · operator 로그 매치 0 · 인스턴스 매니저 `level=error` 12 = Update 충돌 1 + `does not exist` 11(정상 경로 — T098 grep 거짓 양성 목록) · Warning Events 0 · 재시작 0.
  - **인계 보강**: gitops README §1 ② · §3 VD-6(첫 op 정책 확인 방법) · VD-7(메커니즘 서술) 정정 — **후속 문서 PR #49 → main `f03df46857d87413abb164cdfe302d94b28c023e`(2026-10-16 10:59 KST squash · 렌더 불변)** · T059 하네스에 `autoHealAttemptsCount`/Events "Partial sync" 단언 검토 · T072 migrate Job 대기 루프 · T098 거짓 양성 목록.

### T055 — Strimzi Cluster Operator 1.2.0 · `Kafka jt-kafka` · `KafkaNodePool combined` (2026-10-16)

> **완료(2026-10-16).** gitops PR #50(squash → main `1b2beda6006a04dd08395fb1b001d7ff9f5225b0`) 머지 16:24:13 KST → Argo가 5분 23초 뒤 리비전을 잡아 **한 번의 operation(47초 · `retryCount` 1 — 아래) · Degraded 전이 없음 · Warning 이벤트 0**으로 차트 리소스 27장(wave 0) → `Kafka`·`KafkaNodePool`(wave 1)을 올렸다. operator 이미지 pull 9초 · 브로커 이미지 pull 9.9초 · Kafka CR 적용 68초 뒤 **`Ready=True`(07:31:31Z = 16:31:31 KST)** · Application Healthy. 확인 스크립트 ALL PASS(29) · 하네스 `kafka.tests.ps1` **7 / 10 / 0**(FAIL 10 = T056 · T057 · T059 몫) · `cluster.tests.ps1` argo-4-strimzi PASS. 이 시점부터 ns `data`에 KRaft combined 단일 노드 Kafka(4.3.1 · 리스너 `tls` 9093 SCRAM-SHA-512 · 인가 simple · 토픽 자동 생성 끔)가 산다 — 토픽·사용자·CA 미러는 T056.

- **설계·결정**: `specs/003-platform-foundation/design/build-notes.md` 「T055」(결정 D1–D12 · C1–C6 · 리뷰 3렌즈 × r1–r3 · 교훈 "업스트림 adoc가 아니라 코드가 정본") · 계약 개정 2건(모노레포 `0615463` 차트 허용 목록 `strimzi-kafka-operator` · `oci://quay.io/strimzi-helm` / `35b35e2` network-policy 9404 = Strimzi Metrics Reporter) · 학습 로그 `content/tmp/003-t055/`.
- **코드(gitops, squash #50 → `1b2beda`)**: 관문 `c83eed3`(validate 12.1 HELM_CHART_TABLE 행) · 매니페스트 `61aca85`(`platform/kafka/` — helmCharts 인플레이트 `strimzi-kafka-operator` 1.2.0 · ns data · `includeCRDs: true` · `generateNetworkPolicy: false` · `createAggregateRoles: false` · CPU limit JSON6902 remove · operator/TO/UO/kafkaInit 이미지 digest 태그 · CRD 10 삭제 보호 · `Kafka jt-kafka`(wave 1 · 4.3.1/4.3-IV0 · listener tls 9093 scram-sha-512 하나 · simple · RF/ISR 1 · `auto.create.topics.enable "false"` · strimziMetricsReporter allowList 5 · EO 각 256Mi/384Mi · affinity role=platform) · `KafkaNodePool combined`(controller+broker · 1 · jbod local-path 20Gi deleteClaim false kraftMetadata shared · 1536Mi/2Gi · -Xms/-Xmx 1g · nodeAffinity role=platform · fsGroup 0) · Application spec 불변(예외 없음) · AppProject sourceRepos strimzi 2줄 삭제 · README §0–§6). CI validate 6m14s · 자기검사 173/0 · 렌더 diff 4디렉터리.
- **게이트·실측**(UTC, KST 병기):
  - **머지 전**: 최종 트리 validate PASS 39 · FAIL 0 · 운영자 agent-view 토큰 재발급(16:02) 뒤 `t055-verify.ps1 -Stage pre` **ALL PASS 13**(노드 A allocatable 12931 MiB · requests 합 662 MiB · 여유 12269 MiB ≥ 2432 · ns data 정책 9 · Strimzi 생성 정책 0 · argocd-cm `--enable-helm` · 뼈대 Synced · strimzi CRD 0). 이번 과제는 시드 없음 → 운영자 단계 = PR 머지만.
  - **머지 → 반영**: 머지 07:24:13Z → `OperationStarted` **07:29:36Z**(+5분 23초) · health Healthy → Missing(07:29:36) → Healthy(07:29:40) → Progressing(07:29:43 · wave 0 operator Deployment 대기) → operator 파드 Scheduled 07:29:39 · `Pulling` 07:29:40 → `Pulled` 07:29:49(9초 · `quay.io/strimzi/operator:1.2.0@sha256:77f8fa81…`) · Started 07:29:50 → health Healthy 07:30:22 → **`OperationCompleted` 07:30:23Z(47초)** · sync Synced · `syncResult.resources` 29 전부 Synced(CRD 10 "CRD is healthy") · **`retryCount` 1**(첫 시도의 실패 사유는 관찰자 보고 — 아래) → Kafka CR 적용과 함께 health Progressing(`NotReady/Creating` 07:30:23Z — Argo lua 매핑 그대로) → 브로커 파드 `jt-kafka-combined-0` Scheduled 07:30:34(노드 A) · `Pulling` 07:30:35 → `Pulled` 07:30:45(**9.9초** · `quay.io/strimzi/kafka:1.2.0-kafka-4.3.1`) · Started 07:30:45 → EO 파드 `jt-kafka-entity-operator-…` 07:31:10 → **Kafka `Ready=True` 07:31:31Z**(CR 뒤 68초 · `operationTimeoutMs` 300초 안) → Application **Healthy 07:31:31Z**. 두 번째 operation 없음(history 1) · Degraded 전이 0 · ns data Warning 이벤트 0.
  - **판정(agent-view · `.superpowers/t055/t055-verify.ps1 -Stage post -Revision 1b2beda…`)**: 1차(07:32–07:33Z) 29 PASS · 1 FAIL(`kafka-2 superUsers=` — 스크립트의 `@($null)` 개수 버그 · 실제 superUsers 없음) → 교정 뒤 07:38:49Z 재실행 **ALL PASS 29**: who · ns-psa baseline · node-a · 정책 4 + Strimzi 생성 0(전체 9) · helm-opt · app-1(Synced/Healthy · op Succeeded · retryCount 1) · app-2(revision = 머지) · app-3(29 전부 Synced · hook 0) · app-4(Degraded 0) · crd-1(10/10 어노테이션) · op-1(digest 일치 · limits.cpu 없음 · nodeSelector role=platform · requests 200m/384Mi) · op-2/op-3(파드 노드 A · imageID = 인덱스 digest) · kafka-1(Ready · clusterId) · kafka-2(선언값 전부) · kafka-3(bootstrap `jt-kafka-kafka-bootstrap.data.svc:9093`) · kafka-4(`kafkaVersion 4.3.1` · `kafkaMetadataVersion 4.3-IV0` · `operatorLastSuccessfulVersion 1.2.0`) · pool-1(replicas 1 · roles · jbod · nodeIds 0) · pods-1(브로커 1 + EO 1 · Running/Ready · 재시작 0 · 노드 A) · pods-2(fsGroup 0 · runAsNonRoot · **qosClass Burstable**) · metrics-1(컨테이너 포트 `tcp-prometheus=9404`) · pvc-1(Bound · local-path · 20Gi · selected-node 노드 A) · svc-1/2(bootstrap `tcp-replication=9091,tcp-clientstls=9093` · 9092 없음) · events-1(Warning 0). INFO: StorageClass는 agent-view 권한 밖 · PDB `jt-kafka-kafka minAvailable 0` + **`jt-kafka-entity-operator maxUnavailable 1`**(EO Deployment PDB — README 미기재 · 문서 정정 후보).
  - **Kafka status 실측**: 최상위 키 9(`clusterId` · `clusterSecurity` · `conditions` · `kafkaMetadataVersion` · `kafkaNodePools` · `kafkaVersion` · `listeners` · `observedGeneration` · `operatorLastSuccessfulVersion` — `autoRebalance` 없음 · **`kafkaMetadataState` 없음**(0.49.0 폐기 확정)). **clusterId `ru5xl4_jR7-3Kv8zkFRMgw`**(§5 「보존 PVC로 재생성」에서 `.status.clusterId`로 복원할 값 — 비밀 아님).
  - **operator 로그(2h)**: WARN = OpenShift API 그룹 미지원 3 · MeterRegistry 중복 등록 1 · **`KafkaQuorumCheck` "Performing rolling update on a controller quorum with a single node. This may result in data loss …" ×2**(단일 노드 KRaft의 정상 경고 — T098 grep 거짓 양성 목록) · ERROR 0.
  - **하네스**(agent-view · 07:38–07:45Z): `kafka.tests.ps1` **7 PASS(gate 3 · kafka-1/2 · pool-1/2) / 10 FAIL(topic-1 · user-1/2 = T056 · df-1/2 = T057 · job-k-1..3 · job-d-1/2 = T059) / 0 SKIP** = 기대값 · `cluster.tests.ps1` 1차 38 PASS / 3 FAIL(backup-1..3 — OCI CLI `svc-verify` 세션 만료 · 하네스 자격 문제) / 13 SKIP → 운영자 `oci session authenticate` 뒤 재실행(07:48Z) **41 PASS / 0 FAIL / 13 SKIP**(argo-4-strimzi PASS — strimzi.io CRD 10 + Kafka + KafkaNodePool 12객체 어노테이션 정확 · backup-1..3 PASS · 24h 안 `.age` 백업 각 1).
- **실측으로 확정한 사실**: ① 첫 배포는 Argo Kafka health.lua 매핑대로 `NotReady/Creating` → Progressing → `Ready` → Healthy — Degraded 없음 · 마지막 wave라 operation 무영향(D5 유지) ② 이미지 pull은 operator 9초 · 브로커 9.9초(arm64 · OCI 네트워크) — `operationTimeoutMs` 300초의 ⅓도 쓰지 않았다(C3 유지) ③ `retryCount` 1 — 한 번의 내부 재시도(원인 = 관찰자 보고) ④ `status.kafkaMetadataState`는 존재하지 않는다(코드가 정본) ⑤ PDB는 `minAvailable 0`(custom controller) + EO Deployment PDB 1장 ⑥ 브로커 파드 qosClass Burstable(requests ≠ limits · CPU limit 없음 — 설계대로) ⑦ 정책 9장 그대로 · Strimzi 생성 정책 0 · 내부 통신(9090/9091/8443)은 `allow-same-namespace`로 충분(Kafka Ready가 증거).
- **인계**: **T056**(`platform/kafka-topics/` — KafkaTopic 4 · KafkaUser 2 · CA 미러 ES `jt-kafka-cluster-ca-cert` → T056 선행 = kv `kafka` 경로 시드(SCRAM 비밀번호) · CA Secret은 CR 삭제 시 GC로 사라져 재생성 시 새 CA) · **T059**(kafka-assert · `platform/policies/tests` Application) · **T097**(RAM 실측 · requests 2.4 GiB · qosClass) · **T098**(브로커 `tcp-prometheus` 9404 파드 스크레이프 · operator 메트릭 8080은 매트릭스 밖 · 거짓 양성 로그 목록) · **문서 정정 후속**(README §0 런타임 객체 표에 EO PDB · 관찰자 지적) · Renovate 순서(차트 → `spec.kafka.version` → `metadataVersion`).
- **관찰자 VD(읽기 전용 · agent-view · 07:36–07:47Z · 보고 `.superpowers/t055/reviews/live-vd-observer-2026-10-16.md`)**: **VD-1~10 전부 PASS**(운영자 몫 = 9404 지표 이름 · PV 객체 · RBAC 직접 열람) · status 키 라이브 9 기록 · 하네스 기대 일치. 발견:
  - **`retryCount` 1의 원인 = repo-server의 kustomize helmCharts 동시 빌드 경합**(컨트롤러·repo-server 로그 같은 초 대조): wave 0에서 CRD 10장이 확립(≤2초)되자 클러스터 API 목록이 바뀌어 `--helm-api-versions` 인자 = manifest **캐시 키가 바뀌었고**, 앱 refresh와 operation 재진입이 동시에 캐시 미스 → 같은 체크아웃에서 `kustomize build` 2개 동시 → 하나가 `helm pull --untar … already exists`로 실패(07:29:42Z) → `CompareAppState` 오류(ComparisonError) → 자동 sync 기본 재시도(limit 5 · 10초 뒤) → **Attempt #1(07:29:56Z)에서 wave 0 재적용(SSA 멱등) → CRD healthy → operator Ready → wave 1 → Succeeded**. Kafka CR 적용은 한 번(gen 1) · Degraded 0 · apply 실패 0 · 두 번째 operation 없음 → D5(예외 없음) 유효. **CRD를 포함한 helmCharts 디렉터리의 첫 배포에 구조적으로 잠복**(이전 차트는 타이밍이 안 겹쳤을 뿐) · 재시도 한도 5라 실패로 끝날 가능성 낮음 · 완화 후보 = 수용(README에 "첫 배포 retry 1 = 정상 경로") · 차트 vendoring. **재시도는 Argo Events에 남지 않는다** — 정본 = `operationState.retryCount` + 컨트롤러 로그 `Skipping retrying`/`Retrying operation. Attempt #n` + repo-server 로그(파드 재시작 시 소실 → `evidence/live/observer-*.log`로 복사).
  - 머지 → 인지 **5분 23초**(`timeout.reconciliation 180s` + revision 캐시 정렬 · 최대 ≈ 6분 — 실측 목록 T052 4:52 · T053 4:47 · T054 2:39 · T055 5:23) · operator 이미지 202.8 MiB 9.7초 · Kafka 이미지 376.7 MiB 9.9초 · CR → Ready 68초(브로커 Started 07:30:45 → `Kafka Server started` 07:30:55 → 파드 Ready 07:31:05 → EO 07:31:10 → EO Ready 07:31:30 → Ready=True 07:31:31) · operator readiness `periodSeconds 30`이 wave 1 지연에 28초 더함.
  - **RAM(T097 입력)**: 노드 A requests 합 662 → **3,094 MiB**(+2,432 정확) · `kubectl top`(agent-view 가능) 유휴 — 브로커 439Mi(`-Xms1g` 미커밋 유휴값 · requests를 힙 아래로 내리지 말 것) · EO 299Mi · CO 243Mi.
  - **T098 노이즈(무해 · 업스트림 확인 후보)**: operator `KafkaRoller "Dynamic update of cluster-wide configuration(s)"` + 브로커 `ConfigurationControlManager … prometheus.metrics.reporter.allowlist to [hidden]` · `DynamicConfigPublisher … allowlist -> [hidden], min.insync.replicas -> 1`이 **매 조정(2분)마다**(≈13–14k줄/일 · 롤링·재시작 0) — 가설: 브로커가 플러그인 allowlist를 sensitive로 보고해 Strimzi diff가 매번 "다름" → `incrementalAlterConfigs` 반복. CO WARN = `KafkaQuorumCheck` 조정마다(단일 노드 정상) · 기동 1회 `PlatformFeaturesAvailability` ×4 · `MeterRegistry` ×1 · ERROR 0.
  - `OrphanedResourceWarning 1 → 2`(07:30:29Z = PVC 생성 시각 · ownerReference 없음 — 설계) → AppProject `orphanedResources.ignore` PVC 행 또는 "정상 2건" 기록(후속) · `syncResult.resources[]` Kafka·NodePool `hookPhase: Running` 영구(마지막 wave — 판정에 쓰지 않는다) · AppProject platform sourceRepos 라이브 5 · strimzi 0(C2 확정).
  - **문서 정정 후보 11건**(gitops README — 후속 문서 PR): VD-1 `retry=0` → 첫 배포 retry 1 정상 · 실측 시간 병기 · PDB 2장(EO) · status 키 라이브 9 · VD-9 agent-view RBAC list 불가 · `kubectl top` 가능 · hookPhase · "라이브 미실측" 해소 · grep 목록 · Orphaned 2 · build-notes "KafkaQuorumCheck ×2" → 조정마다.

### T056 — `KafkaTopic` 4 · `KafkaUser` 2 · 비밀번호 ExternalSecret 2 · CA 미러 ExternalSecret 5 (2026-10-16 ~ 10-19)

> **완료(2026-10-19).** gitops PR #52(squash → main `b232956ccf7b419344ad1ddae4e005930da4e5e1`) 머지 10:30:13 KST — **선행 조건 P1(kv 시드)이 빠진 채 머지됐다** → wave 0 비밀번호 ES 2장 `SecretSyncedError` → 자동 operation 재시도 5회 소진 → Failed(10:38:06 KST) → 운영자 **늦은 시드**(§4 T056 실행 기록) → ES 2장 `force-sync` → `SecretSynced`(10:44:26) → 운영자 수동 전체 Sync(10:45:12–16 · Succeeded) → KafkaUser 2 · KafkaTopic 4 `Ready`(10:45:16–17) · CA 미러 5장 `SecretSynced` · Application `Synced/Healthy`. 다른 컴포넌트 영향 0 · 데이터 소비자 0(앱 · 검사 Job 미배포)이라 사건의 실해는 없었다.

- **설계·결정**: `specs/003-platform-foundation/design/build-notes.md` 「T056」(결정 D1–D14 · 빌드 중단(Fable 한도)과 이어받기 · 리뷰 4렌즈 × 3라운드 · F1–F6 · r2/r3 수정 결정 · converge · 후속 인계) · 계약 정정 `4dd4ba0`(CA 미러 범위) · `9442b14`(data-model §6 ACL) · `d91de0c`(events.md DLQ·그룹 env · pod 이름 규칙) · `0254cc9`(Argo 재시도 창 ≈ 5분 · ≈ 17분 정정 · DLQ env data-model §4).
- **코드(gitops, squash #52 → `b232956`)**: `platform/kafka-topics/` 13장(ES 2 `kafka-user-<name>` wave "0" → KafkaUser 2 · KafkaTopic 4 · CA 미러 ES 5 wave "1") + README §0–§6 · `platform/policies/tests/job-kafka-assert.yaml`(컨슈머 선기동 · 고유 client.id 할당 판정 · `latency=<n>ms` · KAFKA_PASSWORD base64url 형식 검사 · `safe_tail` 진단 필터 — 라이브 효과 0 · tests Application은 T059) · Application 머리 주석만(spec 불변) · `platform/kafka/README.md` §5 CA 갱신 서술 한 줄 정정. 렌더 kafka-topics sha256 `1ef88036…de62` · policies/tests `276ddd09…8e93`. 모노레포: 시드 블록 · 하네스 · 런북 §4 T056 `a2a7829`.
- **게이트·실측**(UTC, KST 병기):
  - **머지 전**(2026-10-16): CI 전부 pass(validate 1분 7초 · prod-approval · render-diff · GitGuardian) · `t056-verify.ps1 -Stage pre` **ALL PASS 16**(22:26 KST — Kafka Ready · generation 1 · store `k8s-data-ca`/`vault-data` Valid · T056 객체 0 · agent-view RBAC).
  - **머지 → 첫 operation**: 머지 01:30:13Z → `OperationStarted` "Initiated automated sync" **01:32:43Z**(+2분 30초) · health Healthy → Missing → Progressing → **Degraded**(01:32:44 · wave 0 ES `SecretSyncedError`) · wave 1 미적용.
  - **재시도 실측(리뷰 r3 B1 정정의 라이브 근거)**: 시도 종료 시각 01:32:58 · 01:33:20 · 01:34:02 · 01:35:24 · 01:38:06Z → 간격 22 · 42 · 82 · 162 s(= 대기 20 · 40 · 80 · 160 s + 시도 ≈ 2초 — 첫 대기 10 s는 컨트롤러 로그로 확인: 첫 시도 실패 01:32:46 → 다음 시도 예약 01:32:56 · 관찰자) · 메시지의 `at <시각>`은 증가 전 값으로 계산돼 실제 재시도보다 이르다(관찰자 — `#5 at 1:36AM.` → 실제 1:38) · 메시지 `… Retrying attempt #n at <시각>.`(phase Running) → **01:38:06Z `OperationCompleted` "failed: … (retried 5 times)"**(phase Failed) + 조건 `SyncError` — 첫 실패에서 최종 Failed까지 ≈ 5분 20초(README §1 ⓐ/ⓑ · 계약 :48 「≈ 5분」과 일치).
  - **늦은 시드 → 회복**: 운영자 시드 10:40–10:41 KST(2경로 생성 v1 · 되읽기 해시 일치 — §4 T056 실행 기록) → 첫 `force-sync` annotate는 그 창에 관리자 kubeconfig가 없어 실패(`the server could not find the requested resource` — 다른 기본 kubeconfig) → `--kubeconfig <관리자>`로 재실행 → ES 2장 `refreshTime` **01:44:25–26Z** `SecretSynced`(health Degraded → Healthy 01:44:26 — **sync는 OutOfSync 그대로**: 라이브가 없는 wave 1 리소스(Missing)는 앱 health 집계에서 빠지므로 Argo CD v3.5.2 `controller/health.go` :75–78 · Healthy만 보고 끝내지 않는다 · 관찰자 A) → 운영자 `kubectl patch application platform-kafka-topics --type merge`(`.operation` — initiatedBy.username `operator-t056-late-seed` · revision · prune false · 표준 syncOptions 5) → operation **01:45:12 → 01:45:16Z Succeeded**("successfully synced (all tasks run)") · history id 0 · health Progressing → Healthy 01:45:17.
  - **수동 Sync 뒤 `operationState` 오염(관찰자 판정)**: 그 operation 기록의 `initiatedBy` = `{automated: true, username: operator-t056-late-seed}` · `operation.retry` = `{limit: 5}` · `retryCount` = **5** · history id 0도 같은 initiatedBy. **원인 = 옛 `status.operationState` 잔존**(「남은 `.operation`에 병합」 가설은 기각 — `.operation`은 Failed 때 이미 비워졌다: `appcontroller.go` :1683–1687 · 그 뒤 autoSync가 `.operation != nil` 관문을 통과한 로그 3회). UI · CLI · 자동 sync는 `SetAppOperation`(`util/argo/argo.go` :939–963)을 거쳐 진행 중이면 거부하고 **`status.operationState`를 비운 뒤** operation을 넣는데, kubectl로 `.operation`을 직접 넣으면 그 비우기가 빠진다 → 컨트롤러는 새 operationState를 **JSON merge patch**로 쓰므로(:1678–1706) 새 값이 0/false/nil이라 생략된 omitempty 필드(`automated` · `retry.limit` · `retryCount` · `sync.source`)에 옛 Failed op 값이 남았다 → 둘째 패스부터 메모리 state가 오염된 복사본(`Resuming in-progress operation`) → history · 최종 patch에 그대로 기록. 운영자 patch 본문 자체는 그대로 실행됐다(로그 `Initialized new operation` — InitiatedBy `{operator-t056-late-seed false}` · Retry `{0 …}`). 성공한 시도는 재시도 0 → `t056-verify.ps1 -Stage post`의 `app-retry`(≥ 2 FAIL) 1건은 **이 잔재의 설명된 FAIL**이다. 잠재 위험(원문 판독): 수동 op가 둘째 패스 뒤 실패했다면 첫 실패인데도 "(retried 5 times)"로 닫혔을 것 · sync window 판정이 자동으로 봄(이 저장소는 window 없음) · OperationStarted 이벤트 없음 · RBAC/window 검사 우회 — 그래서 아래 §4 T056 「늦은 시드」 4단계에서 이 방식을 **금지**하고 UI · CLI · JSON patch(operationState 제거 포함)로 바꿨다. 정상 경로에서는 `{automated: true, username: …}` 조합이 나올 수 없으므로 그 조합 자체가 잔재 표지다.
  - **판정(agent-view · `t056-verify.ps1 -Stage post -Revision b232956… -KafkaGeneration 1` · 10:47 KST)**: **PASS 40 · FAIL 1(app-retry — 위 설명)** — app-1~7(13장 = ES 7 · KafkaUser 2 · KafkaTopic 4 전부 Synced · *Error 조건 0) · es-all 16 SecretSynced · user-* 2(Ready · scram-sha-512 · secretKeyRef `kafka-user-<name>`/`password` · `status.secret` = KafkaUser 이름) · ACL 판정 · topic-* 4(Ready · partitions 3 · replicas 1 · retention 7d · cleanup delete · min.insync 1 · topicId) · kafka-roll 0(브로커 재시작 0 · Kafka generation 1 불변).
  - **하네스**(agent-view · 10:48–10:55 KST): `kafka.tests.ps1` **10 PASS / 7 FAIL / 0 SKIP**(topic-1 · user-1 · user-2 PASS로 · FAIL = df-1/2(T057) · job-k-1..3 · job-d-1/2(T059)) · `cluster.tests.ps1` **42 / 0 / 12**(ca-1 SKIP → PASS — `pg-main-ca` 미러 키 = `[ca.crt]` · argo-1 22 Applications Synced/Healthy · eso-2 16 · OCI svc-verify 재인증 뒤).
  - **증거**: `.superpowers/t056/evidence/{verify-pre-2026-10-16.log, verify-post-2026-10-19.log, ci-pr52-2026-10-16.log}` · `evidence/live/`(폴러 17틱 01:33:10–01:46:06Z · Events · ES/KafkaUser/KafkaTopic JSON · UO/TO · Argo 로그 발췌 · 하네스 2).
- **사고 · 교훈**: ① **선행 조건 증거 전 머지 명령 금지** — 컨트롤러가 시드 지시와 같은 메시지에 "판정 줄이 나오면 머지"라는 조건부 머지 명령을 줬고, 세션이 3일 뒤 이어지면서 운영자가 머지 명령만 실행했다. 앞으로 머지 명령은 선행 조건 출력을 받아 확인한 뒤에만 준다(컨트롤러 메모리 규칙). ② 늦은 시드 절차(§4 T056)는 그대로 통했다 — 단 annotate 창의 kubeconfig를 명령에 직접 적는다(`--kubeconfig`). ③ 수동 Sync를 kubectl `.operation` merge patch로 걸면 정상 경로가 하는 `status.operationState` 비우기가 빠져 옛 실패 기록(automated · retry 5)이 새 기록에 섞인다(관찰자 판정) — 수동 Sync 방법을 §4 T056 「늦은 시드」 4단계(UI → CLI → JSON patch 순 · merge patch 금지)로 고쳤고, gitops README §1은 후속 문서 PR.
- **인계**: **T059**(tests Application 배포 · kafka-assert 첫 실행 = VD-7 IdempotentWrite 불필요 확정 · `latency=` 첫 실측 · JVM 2개 메모리 · Job nodiag 문구) · **T072**(`identity-admin-env` `KAFKA_PASSWORD` ← `kv/{env}/kafka/identity-admin` · bootstrap · 그룹 `<pod>-`/`dev-<pod>-` · DLQ env 접두) · **T084**(회전 — 값 형식 base64url 43자 · prod/dev 다른 값 · VD-9) · **T097** · **T098**(KafkaTopic 실패는 `Ready=False` → Argo Progressing — 알림 필요) · gitops 문서 후속 PR(cnpg 디렉터리의 재시도 창 수치 ≈ 2.6분/≈ 12.5분 → ≈ 5분/≈ 17분).
- **관찰자 VD(읽기 전용 · agent-view · 01:55–02:22Z · 보고 `.superpowers/t056/reviews/live-vd-observer-2026-10-19.md` · 로그 사본 `evidence/live/observer-*`)**: VD-1 **FAIL(문면 기준 — 선행 조건 P1 위반의 귀결 · 설계 결함 아님 · D6 유지 권고)** · VD-2 PASS(CR 생성 01:45:15 → KafkaUser Ready ≤ 2.0초 · `status.secret` = `status.username` = CR 이름) · VD-3 PASS(KafkaTopic Ready ≤ 2.1초 · topicId 4/4 · finalizer `strimzi.io/topic-operator` 4/4 · health Progressing → Healthy · Degraded 0) · VD-4/5/6 운영자 몫(대체 근거 충족 — ES spec · ca-1 · KafkaUser spec ACL 2 × 2 · UO ERROR 0) · VD-7 NA(T059) · VD-8 PASS(Synced/Healthy 3회 01:46 · 02:05 · 02:20Z · rv 불변 · generation 1 · `SyncError` 조건 사라짐(`appcontroller.go` :1949–1959) · OrphanedResourceWarning 1건 = 머지 전과 같은 "2 orphaned" — PVC `data-0-jt-kafka-combined-0` + ConfigMap `cnpg-default-monitoring` 추정 · T056 기여 0) · CA 미러 PASS · Kafka CR 불변 PASS · 다른 Application 영향 0(22개 전부 Synced/Healthy). 타임라인: 머지 → 자동 op 2분 30초(refresh 위상) · 첫 op 창 5분 23초 · annotate → SecretSynced 3–4초 · 수동 op 4초 · wave 1 → CR Ready ≤ 2.1초 · 머지 → Synced/Healthy 15분 · Failed → Synced 7분 10초. 판정 밖: force-sync 어노테이션은 ES 2장에 남는다(Git 밖 · SSA diff 대상 아님 · 무해) · UO 노이즈(5분마다 `KafkaUser/Secret … MODIFIED` watch 조정 · 2분 timer 조정 · 생성 직후 `Failed to acquire lock` WARN 1 → 재큐로 해소) · TO `Triggering periodic reconciliation`이 2–2.5분마다 **토픽 수만큼** — T098 grep 제외 후보 · `syncResult` wave 1 11장 hookPhase Running 영구(판정 금지) · SyncError 문면은 `Failed last sync attempt to [<rev>]: …`(대괄호) · 폴러 발췌 필터가 결정 증거 줄(`Initialized new operation` 등)과 비밀 아닌 `could not get secret data from provider`를 지웠다(T057 폴러 보강) · D6/D7 재검토 자료: 13장을 한 wave에 두면 미시드 머지가 Synced/Degraded로 끝나고 시드 뒤 자동 회복 — 대가는 실패가 Failed로 보이지 않는 것 → **D6 유지 + 머지 관문(P1 출력 확인)** 권고 채택. 문서 정정 후보 16건 → 런북은 이 커밋 · gitops README는 후속 문서 PR.
- **후속 문서 PR #53 머지 → gitops main `3fa4440`(2026-10-22 10:49 KST · 문서만 · 렌더 불변 — kafka-topics README 수동 Sync 안내·실측 · cnpg 디렉터리 재시도 창 수치 ≈ 5분/≈ 17분) — T056 닫힘.**

### T057 — Dragonfly `dragonfly-dev`·`dragonfly-prod` Deployment 2 · ACL ExternalSecret 2 · PVC 2 · Service 2 + data-assert Job Dragonfly 검사 id 7 (2026-10-22)

> **완료(2026-10-22).** gitops PR #54(squash → main `e2f0d2b2cd617ca1b177455d0b3220c82fb69f2f`) 머지 15:25:41 KST(06:25:41Z) → 자동 sync 15:27:38–41(**3초** · retryCount 0 · 리소스 8) → post ALL PASS 34. **VD-4 1차 실측(15:39 KST)에서 결함 2건** — aclfile default 줄 `USER default OFF -@all`이 **모든 사용자의 AUTH를 막음**(Dragonfly는 NOAUTH 관문을 지난 `AUTH`·`HELLO`를 연결의 현재 사용자(default)의 ACL로 검사) · 검사 Job 첫 1–2초 `Connection refused`(새 pod NetworkPolicy 반영 전 경합) → 같은 이미지 로컬 Docker 실측으로 `USER default OFF +auth +hello` 확정 → §4 T057 「ACL 파일 갱신」(acl 2경로 재렌더 → ESO 주기 갱신 → pod 삭제 17:47) + PR #55(squash → main `5399d872fba4780aa69659ce96e4e28902db6f61` · Job 기동 유예 `wait_ready` · NOPERM 판정 접두 · README) → **VD-4 2차 실측 17:50:59–17:51:04 KST `SUMMARY: pass=13 fail=0` — 옵션 A 확정**(`ACL LIST`에 `%R~revoked:*` 적재 · 비인증 PING `NOAUTH` · 읽기 계정 GET 허용 · SET/DEL/교차 SET `NOPERM sample-pod has no ACL permissions` · `wait=1s`).

- **설계·결정**: `specs/003-platform-foundation/design/build-notes.md` 「T057」(결정 D1–D14 · 1차 자료(소스 판독) · 리뷰 r1 4렌즈 · 수정 r1 · r2 · r3 · F1–F17 · VD-4 1차 실측 · 로컬 Docker 변형 A/B/C). 계약 변경 0 — denylist.md §VD-4 기본 가정("aclfile이 키 패턴을 적재한다")은 실측으로 성립했고, 파일 형식의 default 줄은 `OFF +auth +hello`여야 한다(gitops `platform/dragonfly/README.md` §0 · §4 · build-notes F12).
- **코드(gitops)**: PR #54 `e2f0d2b`(`platform/dragonfly/` 8장 = ES 2 · Service 2 · PVC 2 · Deployment 2 + README · `platform/policies/tests` data-assert Job Dragonfly id 7 + ConfigMap `DRAGONFLY_HOST`/`PORT` + README) · PR #55 `5399d87`(Job `wait_ready` 15초 · NOPERM 판정 `NOPERM <검사 계정> ` 접두 + `AUTH failed` FAIL · README default 줄/증상표/운영자 함정(이미지 안 redis-cli 6.0.16 `-u` URL은 사용자 이름을 보내지 않음) · ES 주석). 모노레포: `6049fb5`(설계) · `3be8e6f`(시드 블록 7경로 · 하네스 · 런북 §4) · `d38ab8d`(블록 F12 정정 · 하네스 152/4923 · 런북 「ACL 파일 갱신」) · 기록 커밋들 · (마감 커밋).
- **게이트·실측**(KST · Z 병기):
  - **머지 전**: CI 전부 pass(validate 1m2s · render-diff · render-comment · prod-approval · GitGuardian · gate skipping) · 시드 7경로(§4 T057 실행 기록 1차 — 1·2회차는 운영자 PC의 다른 앱이 `127.0.0.1:18200`을 점유해 port-forward가 `[::1]`만 열고 vault CLI가 시간 초과 · 쓰기 0) · `t057-verify.ps1 -Stage pre` **ALL PASS 11**(13:56).
  - **머지 → operation**: 06:25:41Z 머지 → `Initiated automated sync` 06:27:38Z(+1분 57초) → Succeeded 06:27:41Z · ES 2 SecretSynced · PVC 2 Bound(local-path · WaitForFirstConsumer 뒤 pod와 함께) · pod 2 Running 06:27:53Z · 폴러 4틱(`.superpowers/t057/evidence/live-20261022T062612Z/`).
  - **post**(15:30:51): **ALL PASS 34 · Info 23** — args 9토큰 일치 · aclfile 오류 문구 0 · `Load snapshot: No snapshot found`(첫 기동) · 5분 cron `Saving "/data/dump-summary.dfs"`(0 us~1 s) · 경고 이벤트 0 · 하네스 `kafka.tests.ps1` 12/5/0 · `cluster.tests.ps1` 40/3/11(backup-1..3 = OCI CLI 세션 `svc-verify` 만료 · T057 무관).
  - **VD-4 1차**(06:39:50Z · Job failed · `pass=9 fail=4`): pg 6 PASS · 첫 세 호출 `Connection refused` · 이후 `AUTH failed: NOPERM default has no ACL permissions`(세 NOPERM 검사는 이 문구를 NOPERM으로 읽어 거짓 PASS). 원인·결정 = build-notes 「VD-4 1차 실측」(F12 · F13 · F15).
  - **ACL 갱신**(§4 T057 「ACL 파일 갱신」 · 실행 기록 2차): acl 2경로 metadata delete → 재시드 SKIP 5 · 생성 2 → ESO 주기 갱신 refreshTime prod 08:32:38Z · dev 08:34:45Z(annotate 미사용) → pod 삭제 08:47Z(관리자 · `rollout restart` 미사용) → 새 pod Ready 08:47:53/54Z · 재시작 0 · `Loading /data/dump-summary.dfs` · `Load finished, num keys read: 0` · aclfile 오류 문구 0 · `io_uring` 비활성 → epoll 경고 1줄(정보).
  - **VD-4 2차**(08:50:59–08:51:04Z · Job succeeded · 21줄 ≤ 22): pg 6 PASS · `noauth … NOAUTH … wait=1s`(기동 유예가 거부 1회를 흡수 — 경합 실재) · `acl-list` PASS(`EVIDENCE:   user sample-pod on #<redacted> %R~revoked:* ~sample-pod:* resetchannels +@all $all` · default 행 `user default off resetchannels -@all +auth +hello $all`) · `writer-set` OK · `reader-get` probe · `reader-set-denied` · `reader-cross-denied` · `noperm` `NOPERM sample-pod has no ACL permissions` · `NOTE: cleanup DEL … -> 1` · `SUMMARY: pass=13 fail=0`. **옵션 A 확정**(`report.md`에 한 줄).
  - **하네스(Job 존재 중 · 17:5x KST)**: `kafka.tests.ps1` **14/3/0**(job-d-1/2 PASS · job-k-1..3 = T059) · `cluster.tests.ps1` **41/3/10**(argo-4-dragonfly · np-2-data-assert PASS · backup 3 = OCI 세션) · `data.tests.ps1` **13/2/1**(job-1/2 PASS · bucket 2 = OCI 세션 · env-1 SKIP) · post r2(rev `5399d87`) PASS 33 · FAIL 1(app-3 — PR #55는 렌더 불변이라 operation이 없어 `syncResult.revision`이 `e2f0d2b`에 머문다 · 설명됨). 임시 3객체 삭제(18:1x KST · `deleted` 3 · agent-view 부재 확인) 뒤 실측 = kafka **12/5/0**(기대 그대로) · cluster **40/3/11**(np-2-data-assert SKIP 복귀 · backup-1..3 = OCI CLI 세션 만료 — 재인증 뒤 43/0/11 재확인 예정 · T057 무관).
  - **증거**: `.superpowers/t057/evidence/`(verify-pre · verify-post · verify-post-r2 · ci-pr54 · ci-pr55 · live-20261022T062612Z/ · vd4-data-assert-log · vd4-data-assert-log-r2 · kafka/cluster/data-tests · render-vd4 · render-vd4-r2).
- **사고·교훈**: ① **default 줄 `-@all` = AUTH 불능** — 소스를 읽을 때 "파싱 오류 = 무인증 기동"에 집중해 "인증 명령은 누구의 ACL로 검사되는가"를 묻지 않았고, 리뷰 4렌즈 × 2라운드가 모두 로더 문법만 봤다. 방향은 fail-closed(아무도 못 들어감 · 소비자 없음 · 실해 0). 같은 이미지의 로컬 Docker 실측(세 변형)이 몇 분 안에 원인·수정·VD-4 답을 함께 줬다 — **외부 서비스는 실측으로 확정**(메모리 규칙). ② 로컬 포트 점유: `kubectl port-forward`는 바인드에 성공한 주소만 `Forwarding from` 줄로 내므로 **`127.0.0.1`과 `[::1]` 두 줄**을 확인한다 · `Get-NetTCPConnection -LocalPort <p> -State Listen`으로 점유 프로세스 확인. ③ 새 pod 첫 1–2초 netpol 경합 → 검사 Job에 기동 유예(T059의 다른 Job도). ④ 컨트롤러 대기 루프의 epoch 상수 오기로 거짓 통과 1회(ISO 문자열 비교로 교정 · 영향 0). ⑤ 머지 명령은 시드 출력을 받은 뒤에만 — 이번엔 지켰다.
- **인계**: T059(tests Application · kafka-assert/authz-assert `wait_ready` · `ttlSecondsAfterFinished` 7d · 병합 절 fallback 7 id는 완료) · T062/T066/T072(채널 ACL `&<pod>:*` 실측 · `DRAGONFLY_URL` ← `kv/{env}/dragonfly/<pod>` url) · T084(회전 — kv `<user>`+`acl` 함께 · `ACL LOAD` 성공 = 기존 연결 전부 끊김 · pod 삭제 vs `rollout restart` 확정 · 운영자 redis-cli 6.0 `--user … --askpass`) · T085(SIGKILL 뒤 ≤ 30 s · 스냅샷 없음 경로) · T097(QoS Burstable · vCPU ≥ 4면 `--maxmemory=768mb` 부족) · T098(`/metrics` — admin_port + netpol · 알림 후보 = 로그 문구 4 + 주기 비인증 PING + `ACL LIST` 행 수/default off + AUTH 전부 NOPERM 증상) · 후속 문서: gitops ES 주석 오기는 #55에서 정정.

### T058 — 복구 런북 `restore-drill.md` · 정적 계약 검사 · `barman-cloud-backup-list` 실측 · T050·T051 기준선 (2026-10-29)

> **완료(2026-10-29).** 복구 런북 `docs/runbooks/restore-drill.md`(절 11 · 매니페스트 4 · 절차 블록 50여 개 · 파괴 단계마다 `Read-Host` 정지점)를 **정적 계약 검사 `tests/docs/restore-drill.tests.ps1`을 먼저 쓰고(red 9/19) → 런북 → green 28/0**으로 만들었다. 결정의 축은 셋 — ① **전체 PITR = 같은 이름 `pg-main` 재생성**(recovery spec을 gitops에 먼저 머지 → 운영자가 Cluster 삭제 → selfHeal이 **복구**로 재생성 · 아카이브 `serverName` 세대 `pg-main-r<N>` · 옛 클러스터가 돌고 있으면 머지 전 `cnpg.io/hibernation=on`) ② **단일 DB = side Cluster(축소 자원 · 아카이브 없음) PITR → 파드 안 peer `pg_dump | pg_restore --single-transaction`**(비밀 0) ③ **`barman-cloud-backup-list`는 운영자 적용 Job**(사이드카 이미지는 셸 없는 distroless · 자격은 컨테이너 env에 없다). 라이브: Job **3초 · 17행**(Begin Wal = Backup CR endWal · End Time UTC) · 하네스 **cluster 43/0/11 · data 13/2/1 · kafka 12/5/0**(FAIL 7 = T059 검사 Job 미배포 — 기대값). 실제 복원 실연은 하지 않았다(SC-011 — SP-3 드릴 · report 수용 위험 · 런북 §10 VD 15개).

- **설계·결정**: `specs/003-platform-foundation/design/build-notes.md` 「T058」 — 소스 확인 사실 8(CRD · webhook `validateClusterChanges` · plugin `config.go` · distroless 사이드카 · pg_hba peer · `allowConnections` · 정책 `podSelector: {}` · 노드 B 여유 ≈ 165m CPU · pwsh 7.6.9 바이트 파이프) · 결정 D1–D14 · 리뷰 r1 뒤 결정 K1–K9 · **반증된 설계 전제 2건**(옛 세대 Backup CR은 사이드카가 지우지 않는다 — `retention.go` `useSameBackupLocation` clusterUID · DatabaseRole은 generation·Secret rv가 그대로면 비밀번호를 다시 적용하지 않는다 — `isAlreadyReconciled`) · `plugins[].serverName`의 라이브 효과(→ hibernation 선행). 계약 변경 0(복구 객체는 임시 · gitops 디렉터리 없음 — 계약 §sync-wave 표 불변).
- **코드(모노레포)**: `docs/runbooks/restore-drill.md`(신규) · `tests/docs/restore-drill.tests.ps1`(신규 — rd-1~rd-8 · 단언 28 + kubeconform INFO/FAIL · 로컬 스키마 1순위 `.superpowers/t058/schemas/`(CNPG v1.30.0 CRD 5종 + ObjectStore + `batch/job_v1.json` 사본) → `default` 폴백 → `.superpowers/kc-cache` 캐시 · 오프라인에서도 Valid 4 실측) · `tests/run-all.ps1` 슬롯 1n `restore-drill` · `docs/README.md` 색인 1행 · 이 절 · §2 머리(복원 런북 포인터 · node-password 한 줄) · build-notes · 학습 로그 `content/tmp/003-t058/2026-10-29.md`. **gitops**: 문서 PR **#56**(`a483602a2ba57c7baeabb58367e3ac9bb8b91d81` · `platform/cnpg-cluster/README.md` §0·§3 VD-13·§5·§6 · kustomization 머리 · ObjectStore 주석 — 렌더 sha `0a17e362…` 불변 · CI 전부 pass · 머지 운영자).
- **게이트·실측**(KST · Z 병기):
  - **라이브 전제(12:25–13:46)**: 운영자 터널 · agent-view 토큰(만료 20:26 KST) · OCI `svc-verify` 세션. 1차 하네스(13:38) cluster 40/3/11 · data 11/4/1 · kafka 12/5/0 — FAIL 5 = OCI 세션 만료(12:25 발급 · **60분 수명** · `oci session refresh` 불가 "no longer valid") → 운영자 재인증 → 재실행(13:42–13:46) **cluster 43 PASS / 0 FAIL / 11 SKIP · data 13 / 2 / 1**(job-1/2 = T059) → 「T050·T051 PASS」 기준선. 버킷(`svc-verify` 읽기): 오브젝트 106 · 베이스 백업 17 · WAL 55 · 다른 접두 0 · ≈ 201 MB · 최신 Backup CR `pg-main-daily-20261028170000` endWal `0…36`.
  - **빌드·리뷰**: 워크플로 `wf_2c82865c-332`(빌더 opus → 리뷰 3렌즈 A 정본·사실 / B 보안·데이터 안전 / C 운영 실행 가능성) → r1 **28건**(high 1 · medium 8 · low 19 — 전부 approve_with_fixes) → 수정 r1 + 리뷰 r2 `wf_f19461ca-9b6`: 28건 전부 반영 확인 · **A approve · B approve · C approve_with_fixes(medium 2 = 5-b 실패 분기 · 2-c WaitingForHealthy 출구)** → 수정 r2(소형 빌더 · medium 2 + low 선별 14 + VD-12·§9 기록). 테스트 변이 39/39 포착 · 오프라인(프록시 거부) rd-8 Valid 4 · PowerShell 블록 56개 파서 오류 0 · 비밀 패턴 22+15종 × 4파일 0.
  - **backup-list Job(14:36 KST = 05:36Z)**: 운영자 `kubectl apply`(`.superpowers/t058/pg-main-backup-list.yaml` = 런북 §1-1 블록 추출본 · sha256 `e6a0a7d2…`) → 파드 노드 B · **05:36:11 → 05:36:14Z Succeeded(3초 · exit 0)** · console 표 **17행**(`20261013T094258` … `20261028T170000`) · Begin Wal = Backup CR endWal(예 `20261028T170000` ↔ `0…36`) · Archival Status 전부 빈 칸(DONE) · **End Time = 시간대 표기 없는 UTC**(VD-12 닫힘) · 자격 문자열 0 · 파드 실효 필드 uid 26 · RuntimeDefault · readOnlyRootFilesystem · automount false · Argo `platform-cnpg-cluster` Synced/Healthy 유지 + `OrphanedResourceWarning … 4 orphaned`(VD-8 문구) → 운영자 delete 뒤 `2 orphaned`(기존 ConfigMap 류). 증거 `.superpowers/t058/evidence/`(`backup-list-job-*-2026-10-29.*` · `bucket-objects-2026-10-29.json` · 하네스 로그 5).
- **사고·교훈**: ① **설계 전제 2건이 소스로 반증**됐다 — "컨트롤러가 알아서 맞춘다"는 문장은 그 컨트롤러의 조건문(`useSameBackupLocation` · `isAlreadyReconciled`)을 읽기 전까지 가설이다 → 런북은 수동 삭제 절차와 재적용 필수 단계로 바뀌었다. ② `plugins[].parameters.serverName`은 생성 때만 읽히는 bootstrap과 달리 **라이브 효과**가 있다(플러그인이 요청마다 spec을 읽는다) → 옛 클러스터가 돌 때는 hibernation으로 파드를 0으로 만든 뒤 머지(VD-13). ③ OCI `svc-verify` 세션은 발급 **60분**이고 갱신이 안 된다 — OCI 의존 하네스는 재인증 직후에 돌린다(이번엔 5건 거짓 FAIL 뒤 재실행). ④ pwsh 네이티브→네이티브 파이프는 바이트를 보존하지만 파일 리다이렉트는 아니다 — 덤프 파일은 파드 안에서 만들고 해시로 대조한다.
- **인계**: **T059**(하네스 backup-2가 세대 변경 뒤 옛 CR로 거짓 PASS할 수 있다 → 세대 구분 · 검사 Job `wait_ready`) · **T084**(회전 뒤 복구하면 옛 비밀번호 부활 — 5-b 재적용 · Vault 복원은 폐기 토큰·리스 부활 → accessors 대조) · **T097**(side Cluster 자원 = 노드 B CPU 여유 165m 전제 · QoS) · **T098**(`CnpgBackupStale`는 Backup CR `completed` + `pluginMetadata.clusterUID` 세대로 · `firstRecoverabilityPoint` 빈 값) · **T106 rollback.md**(K3s 순서 · `--cluster-reset` 금지 · 원래 서버 토큰 유지 VD-15) · **T114 bootstrap §7**(번들 복원 정본 · fresh install `agent/` 인증서 ↔ 복원 `server/tls` CA 불일치 여부 · `k3s-server.sh` 머리 절차 1 「새 토큰 생성」과 복원 경로의 분기 · §2 node-password 절차) · **SP-3 복구 드릴**(런북 §10 VD-1~15: webhook bootstrap 변경 수용 · selfHeal 복구 재생성 · 복구 Job 자원·소요(RTO) · peer `pg_dump` · 파이프 sha256 · CR 생존·재적용 · CA 전파 · hibernation 뒤 새 접두 WAL 0 · node-password · 새 디스크 토큰) · gitops PR #56 머지(운영자). 공개 저장소 위생 후속: `tests/platform/cluster.tests.ps1` :85 · :1235 · `bootstrap.md` §2·§3 · `platform-backup.sh` 머리의 노드 IP(T114/T116에서 판단).
- **상시 점검 명령(읽기만 · agent-view 가능)**: `pwsh -NoProfile -File tests/docs/restore-drill.tests.ps1`(정적 · 1초) · 런북 §1-2 블록(`get backup` custom-columns · `ContinuousArchiving` 조건) · §1-1 Job은 운영자 apply/delete(분기 표 §1-1).

### T059 — US3 E2E · 검사 Job Application `platform-tests`(AppProject `tests` · `platform/policies/tests`) 첫 배포 · 하네스 `argo-5` (2026-10-29 ~ 11-02)

> **완료(2026-11-02).** US3(데이터·이벤트 플랫폼) E2E의 선행 산출물로 검사 Job Application **`platform-tests`**를 올렸다(gitops PR **#57** → main `edf285596c7bf456400ccdcf2b00f5e20463105d` · 12:17:55 KST · 사용자 확인 1회 뒤 컨트롤러 머지). 첫 배포는 머지 +3분에 root가 Application을 만들고(operation **3초**) ES 2 SecretSynced → **2초** 뒤 Job 2 → `data-assert` 6초 · `kafka-assert` 37초 뒤 Complete → Synced/Healthy(리소스 5 전부 Synced = 완료 Job도 Synced · VD-1). 로그 data-assert `SUMMARY: pass=13 fail=0` · kafka-assert `SUMMARY: pass=2 fail=0`(roundtrip 3s · latency 304ms · cross-env `TopicAuthorizationException`). 하네스 **cluster 46/0/9 · data 15/0/1 · kafka 17/0/0**(설계 기대값 그대로). tester 보고 `specs/003-platform-foundation/research/2026-10-29-e2e-us3-t059.md`.

- **설계·결정**: `specs/003-platform-foundation/design/build-notes.md` 「T059」 — 소스 확인 사실 11 · 결정 D1–D14 · r1 K1–K6 · r2 K7–K9 · VD 11. 축: ① Application 이름 ↔ 경로 **예외 1**(`platform-tests` ↔ `platform/policies/tests` — 계약 §Application 규약 이름 행 + §sync-wave 표 새 행(마지막 **플랫폼** 행) → validate 7.1 `tests` 분기 + 7.2 `platform/tests/` 금지 분기 · 자기검사 픽스처 3) ② **ES Job별 분할**(`assert-data-env` · `assert-kafka-env` · `assert-authz-env`는 파일만 — authz-assert는 kv `dev/openfga/*` 미시드 · OpenFGA 뼈대라 T085까지 kustomization 밖) ③ **재실행 모델 B**(hook 아님 · 리소스 wave ConfigMap·ES `"0"` → Job `"1"` · `ttlSecondsAfterFinished` 7일 = 주간 재검사 · 수동 재실행 = 운영자 Job 삭제 → selfHeal · **스펙 변경 PR은 머지 → `field is immutable` 확인 → 재시도 창(≈ 5분) 안에 운영자 Job 삭제 → 다음 재시도가 새 스펙으로 생성 · 머지 전 삭제 금지**(selfHeal이 옛 스펙을 수 초 안에 재생성) · 창을 넘기면 전체 수동 Sync — §4 T056 4단계) ④ 하네스 **`argo-5`**(제외 목록 밖 Application의 마지막 operation phase가 Failed/Error → FAIL · Succeeded·Running·Terminating만 통과 · 미지 phase fail closed — hook 실패는 Synced/Healthy 뒤에 숨어 argo-1이 못 본다) ⑤ 뒤 행(앱) 게이트는 Job 결과를 **보장하지 않는다**(Argo CD v3.5.2 `controller/health.go`가 live 없는 리소스를 health 집계에서 뺀다 → ES 준비 뒤 Job 생성 전 창에서 Healthy로 읽힘 — 경합 · 리허설 실측 VD-6 · 검사 결과로 앱을 막으려면 별도 설계 K9).
- **코드**: **gitops** PR #57(22항목 — Application `clusters/oci-k3s/apps/platform-tests.yaml` · ES 3(+옛 공유 ES 삭제) · Job envFrom/wave 어노테이션 · kustomization · `tests/validate.sh` 7.1/7.2 + `validate.tests.sh` + 픽스처 3 · README 4(policies/tests 전면 — Application 절 · 체크리스트 6 해소 · 첫 배포 단계표 0–6 · 증상표 (a)–(h) · 재실행 절차 ①–⑥ + 수동 Sync · apps/README 합계 22 · projects/tests.yaml 머리 · tests/README) · 낡은 참조 4) · 렌더 `platform/policies/tests` 5장 sha `f3f0cca433f9…` · CI validate 6m28s pass · render-diff 바뀐 디렉터리 2(Application 추가 1 · tests 추가 2 삭제 2 변경 3). **모노레포** `756e02a`(계약 `contracts/gitops-repo.md` 이름 행 예외 + §sync-wave `70` 행 · `tests/platform/cluster.tests.ps1` argo-5(단언 55 · PASS 후보 50) · 단위 `tests/scripts/cluster-tests.tests.ps1` C16–C21 **203/0** · `tests/run-all.ps1` 시간 주석) · 이 절 + §4 옛 ES 이름 3곳 정정 · 학습 로그 `content/tmp/003-t059/{2026-10-29,2026-11-02}.md`.
- **게이트·실측(KST)**:
  - **머지 선행 조건 D10 ①–⑥**(10-29 19:50 · 11-02 12:1x 두 번 — agent-view 읽기만): 새 kv 시드 0 · jt-dev CA 미러 ES 2 SecretSynced · ClusterSecretStore 5 Valid(`vault-dev` 포함) · ns data 대상 파드 6 Running · CI pass + render-diff 코멘트 head 일치 · 운영자 kubectl 사전 동작 0 → **사용자 확인 1회**(라이브 Job 실행이 생기는 변경) → 컨트롤러 `gh pr merge 57 --squash --delete-branch --match-head-commit 54ca0dc5…`(12:17:55).
  - **첫 배포(폴링 15초 · 증거 `.superpowers/t059/evidence/live/` — 저장소 밖 작업 폴더)**: root operation 12:20:55–58(3초 · 즉시 Succeeded — 지금은 마지막 wave라 health 대기 없음) · ES 2 `Ready=True` 12:20:56 · Job 2 생성 12:20:58 · `data-assert` Complete 12:21:04(이미지 캐시) · `kafka-assert` Complete 12:21:35(이미지 pull 9초 · JVM 2) · Application · root Synced/Healthy(Progressing 창 ≈ 37초 — 이 창에 하네스를 돌리면 argo-1 일시 FAIL) · retryCount 없음 · Degraded 0 · 파드 2개 같은 노드. VD: **VD-1 PASS**(완료 Job Synced — `ignoreDifferences` 불필요 · `Replace/Force` 미채택 유지) · **VD-4 PASS**(기동 경합 흔적 0 → kafka-assert `wait_ready` 불필요 · 스크립트 불변) · **VD-5** latency 304ms(벽시계 3초 · 상한 30초) · **VD-7 · VD-8 PASS**(ES → Job 2초) · **VD-9 PASS** · VD-10 해당 없음 · VD-11 운영자 확인 대기(Argo `status.resources`에 Secret 없음은 확인) · VD-2(주간 재실행 · 11-09 무렵) · VD-3 · VD-6 미실측.
  - **하네스(12:23–12:28 · 한 번에 하나 · OCI `svc-verify` 운영자 재인증 ~12:25 직후)**: cluster **46 PASS / 0 FAIL / 9 SKIP**(argo-1 23 Synced/Healthy · **argo-5 PASS**(3 without operationState) · np-2-data-assert · np-2-kafka-assert PASS · backup-1..3 PASS · SKIP = 운영자 수동 5 · np-2-authz-assert T085 · mon-1 T098 · limits-1/2 T075) · data **15 / 0 / 1**(SKIP env-1 T075 · bucket-1 베이스 42 · bucket-2 WAL 67 최신 3 연속) · kafka **17 / 0 / 0**(job-k-3 304ms ≤ 5000ms).
  - **E2E tester(12:29–12:39 · 읽기 전용 · 쓰기 0 · opus)**: **US3 AC1–AC5 전부 PASS** · 예외 경로 4 PASS(Job 실패·기한 안 · Application·ES Synced/Healthy · 로그 tail ≤ 50 · 측정 조건) · FAIL 0 · 하네스 재측정 46/0/9 · 15/0/1 · 17/0/0(agent-view `auth can-i` 쓰기 전부 `no` 확인 · 버킷 행은 세션 만료 전 먼저 · 베이스 42 = 21세트 · WAL 67 빈틈 없음). 공백 → 소유: authz-assert = T085 · env-1 · limits-* · AC1 migrate Job 경로 = T075 · AC3 prod 사용자 왕복 · 타 pod 사용자 거부 = SP-2(dev 자격 · dev→prod 교차로 대체) · AC4 prod Dragonfly 실접속 · aclfile `sample-pod` 미포함 = 운영자 수동 · 문면 편차 2(버킷 이름 `jt-backup` ↔ 실제 · 「kcat」 ↔ apache/kafka 콘솔 클라이언트 `latency=` 토큰) = report.md. 보고 전문 = `specs/003-platform-foundation/research/2026-10-29-e2e-us3-t059.md`.
  - **리뷰**: r1 3렌즈 medium 3 · low 20(전부 approve_with_fixes) → 수정 F1–F9 + 하네스 B5(닫힌 집합) → r2 **A approve_with_fixes(medium 1 = 뒤 행 게이트 경합) · B approve · C approve** → 컨트롤러 문장 수정(Application 머리 · README 4곳 · build-notes D6/D9/D11/VD-6) → r3 없이 PR(렌더 sha · validate · gitleaks 재실행이 대신).
- **사고·교훈**: ① 설계 문장 둘이 Argo 소스로 반증됐다(머지 직전 Job 삭제 → selfHeal이 옛 스펙 재생성 · 뒤 행 게이트 보장 → Missing 제외 경합) — 정정은 지우지 않고 덧붙였다("컨트롤러가 알아서"는 조건문을 읽기 전까지 가설 — T058 교훈 재확인). ② 지시문 두 개에 같은 문자열을 손으로 적어 미묘하게 달랐고 README 인용이 절단됐다 → 한 곳에서 복사 · 바이트 대조. ③ 머지 질문(AskUserQuestion)에서 세션이 끊겨(10-29 20:00) 머지가 11-02로 미뤄졌다 → 재개 때 선행 조건을 다시 읽고 머지(상태 전환 직전의 라이브 확인은 재개 때 반복). ④ OCI CLI가 에이전트 셸에서 실행되지 않아 세션 확인·재인증을 운영자에게 맡겼다 — OCI 의존 하네스·tester 버킷 행은 재인증 직후 한 묶음(T058 교훈 ③ 준수). ⑤ `git add`에 이미 `D` 스테이징된 삭제 파일 경로를 넣으면 pathspec 오류로 전체 add가 실패한다 — 삭제는 목록에서 뺀다.
- **인계**: **T085**(authz-assert 재포함 2줄 · kv `dev/openfga/*` 시드 선행 · AppProject `tests` `namespaceResourceBlacklist` 6종 + validate "tests 렌더 kind ⊆ {ConfigMap, ExternalSecret, Job}" 검사 — r1 B1) · **T075**(limits-* · data env-1 SKIP 해소) · **T098**(mon-1 · bucket-2 세대 구분 · `platform-tests` Degraded 알림 후보) · **SP-2/SP-3**(뒤 행 게이트 경합 실측 VD-6 · 검사 결과로 앱 배포를 막는 설계 K9 · 주간 재실행 VD-2 · 스펙 변경 PR immutable 경로 VD-3 · 재구축 리허설의 역방향 게이트) · 하네스 `argo-5` FAIL/PASS 접두 문구 정정(다음 하네스 변경 때 — `$argo5FailPrefix` 1곳 + C16-1 · C19-1 · 머리 주석) · 스크립트 `job-data-assert.yaml` :105 옛 ES 이름 문구(다음 Job 스크립트 변경 PR · 완료 Job 삭제 절차 동반) · VD-11 운영자 Secret 어노테이션 확인 · 후속 gitops 문서 PR(README §6 T059 인계 줄 닫기 · policies/tests 라이브 검증 기록 — 이 세션 병행). §4 T057 시드 블록 출력 인용 2줄(`jt-dev/assert-env`)은 블록 원문이라 그대로 둔다.
- **상시 점검 명령(읽기만 · agent-view 가능)**: `kubectl -n argocd get app platform-tests`(SYNC/HEALTH) · `kubectl -n jt-dev get job`(COMPLETIONS) · `kubectl -n jt-dev logs job/data-assert` · `kubectl -n jt-dev logs job/kafka-assert`(RESULT · SUMMARY) · 하네스 3종(한 번에 하나 · Job Complete 뒤). **운영자 전용**(`--kubeconfig <관리자 경로>`를 명령에 직접): 재실행 = `kubectl -n jt-dev delete job <이름>` → selfHeal(≤ 3분) · 스펙 변경 PR 절차 ①–⑥ · 수동 전체 Sync — 정본은 gitops `platform/policies/tests/README.md` §첫 배포 순서 · §증상표 · §재실행 모델.

(T059 이후 기록은 이하에 추가)

### T074 — publish-pod · VD-5 · GHCR 공개 (2026-11-16 ~ 11-17)

> **완료(2026-11-17).** 통합(PR #1 merge commit `9fd9f2c`) → 첫 main 실행 → **VD-5 옵션 A 확정**(사람 행동 0) — 값은 아래 「기록 칸」. 사용자 결정 **UD-1 = 단계 통합(T074 한정 · 2026-11-16)**: 이후 main 발행이 필요한 지점(US5 Worker 배포 · T115 dev bump 실연 · identity-admin 변경의 dev 반영)은 그때마다 사용자에게 다시 묻는다. 아래 블록은 같은 절차를 다시 돌 때(재통합 · 다른 pod)의 정본으로 남긴다.

- **설계 · 계약**: `specs/003-platform-foundation/design/t074-design.md`(결정 D1–D19 · §5 조각 ⑦ 블록 표 · §6 VD) · `design/build-notes.md` 「T074」. 계약 `contracts/gitops-repo.md` §이미지·승격 「dev bump」 · `contracts/pod-template.md` 이미지 행(표식 「T074 보정 2026-11-16」).
- **코드(모노레포)**: `.github/workflows/publish-pod.yml`(job 셋 — `build-check`(PR · 빌드와 단언만) · `publish`(main · 단언 → push → registry 단언 → attest → 자기 검증) · `bump`(Environment `production` · App 토큰)) · `scripts/ci/publish-pod-assert-image.sh`(이미지 단언) · `scripts/ci/publish-pod-bump.sh`(낡은 실행 가드 → 제자리 hex 교체 → PR → auto-merge → 15분 기다림 · 머지 결과 대조 → 실패 · 취소 때 자기 PR · 브랜치 정리) · 하네스 `tests/scripts/publish-pod.tests.ps1`(정적 pp-* · 실행 px-* — `tests/run-all.ps1` 1b6 `ci-publish-pod`). 단계 · 까닭 코드의 정본은 두 스크립트의 머리 주석이다.
- **지금까지의 실측**:
  - **VD-T074-6(Environment `production` 보호 규칙의 거부 쪽 · 음성 탐침)**: 2026-11-16 **PASS** — 실행 `43837898464`(main이 아닌 ref의 `environment: production` job이 거부됨).
  - **seed PR(gitops #59 — dev overlay의 첫 `images` 항목 · 사람 PR)**: 검사 초록 → 운영자 squash 머지 2026-11-17 12:09:49 KST(gitops main `2f6f396` · main push validate 성공).
  - **VD-T074-1(PR build-check — arm64 · 캐시 없는 적재 빌드 + 이미지 단언)**: 2026-11-17 **PASS** — job 46초(빌드 21초 · 단언 5초).
  - **통합 · VD-5**: 2026-11-17 **옵션 A** — 아래 「기록 칸」.
- **누가 무엇을**: O 블록 = 관찰(컨트롤러 · 에이전트가 GET · 읽기 query · 익명 요청만). J 블록 = 판단(사용자와 함께). U 블록 = 변경(사용자 UI 또는 **운영자** 명령 — 에이전트는 실행하지 않는다). 머지를 결정하는 GitHub 동작(머지 · auto-merge 걸기 · 실행 승인 · 배포 승인)은 운영자 전용이다(`.claude/rules/infra.md` 「Credentials」). 한 블록에 관찰과 변경을 섞지 않는다. **세션 약속**: 측정하는 동안 gitops에 다른 머지를 하지 않는다(strict 정책 — main이 움직이면 bump PR이 BEHIND가 되어 시간 초과로 정리된다).

#### 전제(통합 전 — 모두 끝나야 O1로 간다)

1. **U0(사용자 · UI)** — App 설치 범위를 gitops 하나로(D19): GitHub Settings → Applications → Installed GitHub Apps → `joshuatech-gitapp-1` → Configure → Repository access → Only select repositories: `platform-gitops` → Save.
2. **U1a(운영자 · UI)** — 모노레포 ruleset `main`에 required check `identity-admin`(GitHub Actions)을 더한다: 모노레포 Settings → Rules → Rulesets → `main` → Require status checks to pass → Add checks → `identity-admin` → Save changes. 되읽기(읽기 — 에이전트 가능):

   ```powershell
   $R = 'repos/joshua92y/joshuatech_ver2'
   gh api "$R/rulesets" --jq '.[] | [.id, .name, .enforcement] | @tsv'
   gh api "$R/rulesets/<main의 id>" --jq '.rules[] | select(.type == "required_status_checks") | .parameters.required_status_checks[] | [.context, .integration_id] | @tsv'
   ```
   기대: `identity-admin` 줄이 있고 integration id가 15368이다.
3. **seed PR #59 머지(운영자)** — validate 초록과 렌더 코멘트 「렌더 변경 없음」을 확인한 뒤 `gh pr merge 59 -R joshua92y/platform-gitops --squash --match-head-commit <확인한 head 커밋>`.
4. **PR #1(모노레포) CI 전부 초록 · build-check 초록** — VD-T074-1(arm64 러너 적재 빌드 + 이미지 단언 `local` · 캐시 없음 소요 시간 기록).

#### 통합 · 실측 세션 블록

- **O1 — 시작 전 점검(읽기 · go/no-go)**:

  ```powershell
  $M = 'joshua92y/joshuatech_ver2'; $G = 'joshua92y/platform-gitops'
  gh pr checks 1 -R $M                                    # 전부 pass(build-check 포함)
  gh api -H 'Accept: application/vnd.github.raw' "repos/$G/contents/apps/identity-admin/overlays/dev/kustomization.yaml?ref=main"
                                                          # images에 newName ghcr.io/joshua92y/identity-admin + digest 줄 하나(seed)
  gh pr list -R $G --state open                           # 비어 있다(열린 gitops PR 0)
  gh api "repos/$M/environments/production/deployment-branch-policies" --jq '.branch_policies[] | [.name, .type] | @tsv'   # main 하나
  gh api "repos/$M/environments/production/secrets" --jq '.secrets[].name'   # JOSHUATECH_CI_APP_PRIVATE_KEY(이름만 — 값은 API에 없다)
  gh api "repos/$M/actions/variables" --jq '.variables[].name'                # JOSHUATECH_CI_APP_CLIENT_ID(이름만 본다)
  ```
  사용자 UI 확인 둘: GHCR에 `identity-admin` 패키지가 없다(github.com/joshua92y?tab=packages — 연결 없이 먼저 생긴 같은 이름이 있으면 워크플로 토큰이 push하지 못한다) · App 설치 = `platform-gitops` 하나(U0 화면). 하나라도 어긋나면 no-go.
- **U1b(사용자 · UI)** — PR #1 Ready for review → **Create a merge commit**(메시지에 「T074 단계 통합(UD-1)」) · 「Delete branch」를 누르지 않는다. 운영자 명령으로 할 때: `gh pr ready 1 -R joshua92y/joshuatech_ver2` → `gh pr merge 1 -R joshua92y/joshuatech_ver2 --merge --match-head-commit <O1에서 본 head 커밋> --body 'T074 단계 통합(UD-1)'`. squash · rebase는 쓰지 않는다(기능 브랜치의 연속성이 깨진다 — D17).
- **O2 — 실행 관찰(읽기 · 기다림이 끝날 때까지 아무것도 바꾸지 않는다)**:

  ```powershell
  $M = 'joshua92y/joshuatech_ver2'; $G = 'joshua92y/platform-gitops'
  $sha = gh api "repos/$M/commits/main" --jq '.sha'
  gh run list -R $M --workflow publish-pod.yml --commit $sha --json databaseId,event,status,conclusion,createdAt
                                                          # 없으면 VD-T074-3 「부르지 않음」 기록 → U-d
  $run = '<실행 ID>'                                      # 위 목록의 databaseId
  gh run view $run -R $M --json jobs --jq '.jobs[] | [.databaseId, .name, .status, .conclusion] | @tsv'
  $job = '<job ID>'                                       # 위 목록의 publish · bump job
  gh run view $run -R $M --log --job $job                 # 판정 줄: '결과:' · '::error::publish-pod-… [<까닭 코드>]'
  ```
  - publish(VD-T074-2): 적재 빌드 · 단언 `local` · push 빌드 · 단언 `registry`(단일 매니페스트 · digest pull) · attest · 자기 검증이 모두 초록인지. 패키지 첫 가시성과 연결 저장소는 사용자가 패키지 화면(github.com/users/joshua92y/packages/container/package/identity-admin)에서 본다(에이전트 토큰에는 `read:packages`가 없다). 요약 줄(`- **이미지 단언(registry)** · 시작 … · exit 0` 등)은 실행 화면의 Summary 탭에서 읽는다.
  - bump(VD-5 — 설계 D11 a–g의 증거를 표로 모은다):

    ```powershell
    # 앞 블록의 $M · $G · $sha를 이어 쓴다. 자리 값은 앞 줄의 출력에서 차례로 채운다
    $n = '<bump PR 번호>'; $prHead = '<PR head 커밋>'; $vrun = '<validate 실행 ID>'; $gm = '<gitops 머지 커밋>'; $rs = '<gitops ruleset main의 id>'
    gh api "repos/$M/deployments?environment=production&per_page=3" --jq '.[] | [.id, .ref, .sha, .created_at] | @tsv'      # a
    gh api "repos/$G/pulls?state=all&head=joshua92y:bump/dev-identity-admin-$($sha.Substring(0, 7))" --jq '.[] | [.number, .state, .user.login, .user.id] | @tsv'   # b
    gh api "repos/$G/pulls/$n" --jq '[.user.login, .state, .merged, .merged_at, .merged_by.login, .merge_commit_sha, .head.sha] | @tsv'   # b · e
    gh api "repos/$G/actions/runs?head_sha=$prHead" --jq '.workflow_runs[] | [.id, .name, .event, .status, .conclusion, .run_attempt, .actor.login, .triggering_actor.login] | @tsv'   # c · f
    gh api "repos/$G/actions/runs/$vrun/jobs" --jq '.jobs[] | [.name, .status, .conclusion] | @tsv'   # c(validate · classify · gate · prod-approval)
    $q = 'query($o:String!,$r:String!,$n:Int!){repository(owner:$o,name:$r){pullRequest(number:$n){timelineItems(itemTypes:[AUTO_SQUASH_ENABLED_EVENT,AUTO_MERGE_ENABLED_EVENT],first:5){nodes{__typename ... on AutoSquashEnabledEvent{actor{login} createdAt} ... on AutoMergeEnabledEvent{actor{login} createdAt}}}}}}'
    gh api graphql -f query=$q -f o=joshua92y -f r=platform-gitops -F n=$n   # d(읽기 query)
    gh api "repos/$G/actions/runs?head_sha=$gm&event=push" --jq '.workflow_runs[] | [.id, .name, .status, .conclusion] | @tsv'   # e(main push validate)
    git ls-remote https://github.com/joshua92y/platform-gitops 'refs/heads/bump/*'   # e(브랜치 자동 삭제 — 빈 출력)
    gh api "repos/$G/rulesets/$rs" --jq '.rules[] | select(.type == "pull_request") | .parameters'   # g
    ```
    bump 요약(Summary 탭)의 줄: `auto-merge(첫 조회) — enabled_by … · merge_method …`(d 보조) · `**머지 확인** — PR #n · merged_at … · merged_by … · 머지 때 head: … · 경과 N초 · 머지 커밋 …(gitops main에 있다 — compare …) · 대조 통과`(e). f의 「봇 판정」은 validate job 로그의 검사 6 줄에서 본다.
- **J1 — 판정(사용자와)**: 설계 D11 표로 **A**(a–g 전부 사람 행동 없이) / **B-merge** / **B-run**을 정한다. a가 실패하면 판정하지 않고 설치 결함(시크릿 이름 · 형식 · 브랜치 정책 · 설치 범위)을 고친 뒤 다시 잰다. 막힌 갈래가 있으면 아래 U로 간다.
- **U-a(b가 막혔을 때만 · 운영자)** — gitops PR 생성 정책을 `all`로(gr:259): `gh api -X PATCH repos/joshua92y/platform-gitops -f pull_request_creation_policy=all`(또는 UI). 되읽기(읽기): `gh api repos/joshua92y/platform-gitops --jq '.pull_request_creation_policy'` → `all`. 그다음 운영자가 **가장 새** publish-pod 실행에서 「Re-run failed jobs」(`gh run rerun <실행 ID> --failed -R joshua92y/joshuatech_ver2`) → O2. bump가 실패할 때 브랜치를 지웠으므로 겹치지 않는다. 그래도 막히면 B다. 바꾼 사실은 기록 칸과 C11에 남긴다.
- **U-b(c가 `action_required`일 때 · 운영자)** — 기다림 창(15분) 안에서 대기 실행을 승인하면 d–e를 마저 잴 수 있다(판정은 B-run 그대로). 먼저 읽기로 찾는다: `gh api "repos/joshua92y/platform-gitops/actions/runs?status=action_required" --jq '.workflow_runs[] | [.id, .head_branch, .head_sha] | @tsv'`(브랜치 · 커밋이 bump PR의 것인지 본다). 승인(운영자): `gh api -X POST repos/joshua92y/platform-gitops/actions/runs/<실행 ID>/approve`. 승인하지 않으면 시간 초과 → bump가 정리한다.
- **U-c(두 check 성공 뒤 5분이 지나도 머지되지 않을 때 · 운영자)** — 창 안에서 머지: `gh pr merge <번호> -R joshua92y/platform-gitops --squash --match-head-commit <bump 요약의 커밋>` → B-merge. bump의 기다림이 머지를 보고 대조한다.
- **U-d(그 커밋에 publish-pod 실행이 없을 때만 · 운영자)** — `gh workflow run publish-pod.yml --ref main -R joshua92y/joshuatech_ver2` → O2. 실행이 있는 커밋에는 쓰지 않는다(같은 커밋 재발행 — 태그 `sha-<sha>`가 새 digest로 옮겨 갈 뿐 이득이 없다).
- **U3(VD-T074-2가 private일 때만 · 사용자 · UI)** — 패키지 화면 → Package settings → Change visibility → Public · 「Inherit access from source repository」 · 연결 저장소가 `joshua92y/joshuatech_ver2`인지 본다. 생성 즉시 public이면 이 블록은 「확인」으로 기록한다.
- **O3 — 익명 pull(읽기 · VD-T074-4)**:

  ```powershell
  $img = 'joshua92y/identity-admin'
  $t = Invoke-RestMethod -SkipHttpErrorCheck -StatusCodeVariable sc "https://ghcr.io/token?scope=repository:${img}:pull"
  "token: $sc"                                            # 200(토큰 값은 찍지 않는다)
  $r = Invoke-WebRequest -Method Head -SkipHttpErrorCheck -Uri "https://ghcr.io/v2/$img/manifests/sha256:<64자리 hex>" -Headers @{ Authorization = "Bearer $($t.token)"; Accept = 'application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json' }
  "manifest: $($r.StatusCode)"                            # 200
  ```
- **U4 → O4(선택 · VD-T074-5)** — 운영자: `gh workflow run promote.yml -R joshua92y/platform-gitops -f pod=identity-admin`. 읽기: `gh run list -R joshua92y/platform-gitops --workflow promote.yml --limit 1 --json databaseId,status,conclusion` → `gh run view <실행 ID> -R joshua92y/platform-gitops --log-failed`로 ③ attestation 검증 결과(러너 권한 V6)와 ④ 「prod 항목 없음」 실패를 읽고, `git ls-remote https://github.com/joshua92y/platform-gitops 'refs/heads/promote/*'`(빈 출력) · `gh pr list -R joshua92y/platform-gitops --state open`(승격 PR 없음)으로 브랜치 · PR 0을 본다. 검증이 실패하면 원인을 적고 T115로 넘긴다.

#### 실패 갈래 · 재시도

- **Re-run은 가장 새 실행에 — 가드가 낡은 실행을 건너뛴다.** 다시 돌리기 전에 그 실행이 main의 가장 새 publish-pod 실행인지 본다(읽기): `gh run list -R joshua92y/joshuatech_ver2 --workflow publish-pod.yml --branch main --limit 3 --json databaseId,headSha,conclusion,createdAt`. 옛 실행을 다시 돌려도 bump 스크립트가 원천 커밋 뒤의 main 커밋이 발행 경로(`paths` 네 줄)를 바꾼 것을 보면 notice와 요약 `[stale]` 줄을 남기고 bump 없이 exit 0으로 끝난다(dev를 옛 digest로 되돌리지 않는다). **`[stale]`인데 요약의 마지막 main 커밋에 publish-pod 실행이 없으면 U-d(dispatch)** — 그 커밋에 실행이 있다고 가정하지 않는다(`[skip ci]` · 3,000파일 넘는 push · 워크플로 비활성이면 없다). 확인(읽기): `gh run list -R joshua92y/joshuatech_ver2 --workflow publish-pod.yml --commit <그 커밋 전체 sha>`. 받아들인 대가: 가드는 원천 커밋과 main 사이의 순 변경만 보므로 「바꿨다가 되돌린」 쌍(순 diff 0)은 낡음으로 세지 않는다. 「Re-run failed jobs」는 실패한 bump만 다시 돌고 publish의 출력(digest)을 재사용한다.
- **dispatch는 놓쳤을 때만**: U-d의 조건(그 main 커밋에 publish-pod 실행이 하나도 없다)일 때만 쓴다.
- **정리 결과 읽기(요약 줄)**: `**실패** [<코드>] — …` 다음의 `**정리** — PR #n 닫기: … · auto-merge 해제: … · 브랜치 … 삭제: … · 확인: 원격에 없음`이 정상 정리다. 확인이 「남아 있음」 · 「확인하지 못했다」면 운영자가 그 PR을 닫고 브랜치를 지운다(`gh pr close <번호> -R joshua92y/platform-gitops --delete-branch` — PR이 없으면 gitops 저장소 Branches 화면에서 삭제). `**정리 중단**` = 닫으려던 사이에 머지됐다 — 뒤따르는 `**머지 확인** — [<코드>] 판정 뒤 …` 줄이 대조 결과다(통과면 job은 성공 · 앞의 `::error::` 주석은 남는다). `**취소 중 머지 확인**` = 취소 중 머지된 것을 보았다(정리 중 다시 읽어 머지를 봤거나 머지를 본 뒤 대조 도중 취소됐다 — 대조를 마치지 못했다) — 아래 「머지 결과 불일치」의 읽기 단계로 머지 커밋을 확인한다. **실행을 취소했으면**(운영자 취소 · job 시간 초과): bump 스텝의 run 줄이 `exec`라 bump 스크립트가 러너의 취소 신호를 직접 받는다(SIGINT → 7.5초 → SIGTERM → 2.5초 → SIGKILL — 러너는 스텝 셸의 PID에만 신호를 보낸다 · actions/runner `src/Runner.Sdk/ProcessInvoker.cs` 2026-11-16 확인). 받으면 그 뒤의 신호는 무시하고 정리한다(정리 창 = SIGINT 뒤 10초) — 요약에 `**실패** [cancel]`과 `**정리**` 줄이 남는다. 올리기 창(브랜치 push 중)에 받았으면 원격 끝이 이 실행의 커밋일 때만 지운다. **요약에 정리 줄이 없으면**(SIGKILL — 창 안에 끝내지 못했다) 남은 bump PR · 브랜치를 운영자가 GET으로 본다(아래 「상시 점검 명령」의 열린 bump PR 목록 · `git ls-remote https://github.com/joshua92y/platform-gitops 'refs/heads/bump/*'`). 남은 PR은 auto-merge로 머지될 수 있고(그 digest는 단언 · attest를 마친 값) 더 새 bump가 먼저 머지되면 같은 줄 충돌로 남는다 — 운영자가 닫는다.
- **첫 실행이 워크플로 · 스크립트 결함으로 실패하면**: 기능 브랜치에서 고친 뒤 UD-1 범위 안에서 재통합한다(새 PR · merge commit — D17). `paths`에 워크플로와 스크립트가 들어 있으므로 그 머지 push가 publish-pod를 다시 부른다.
- **까닭 코드(bump — `::error::publish-pod-bump [<코드>]`)**:

  | 코드 | 뜻 | 정리 | 다음 |
  |---|---|---|---|
  | `ref` · `input` · `tool` | main 실행이 아니다 · 입력 꼴(POD · IMAGE · DIGEST · 토큰 · 러너 값) · yq · gh · git | 없음(브랜치 전) | 워크플로 배선 · yq 설치 스텝을 고쳐 재통합 |
  | `tree` · `entry` | gitops 체크아웃 상태(최상위 · origin/main 끝 · 깨끗함 · dev 파일이 일반 파일) · dev overlay의 `images` 항목 0 · 둘 이상 · 형식 밖 | 없음 | 항목 0이면 seed PR이 들어갔는지(첫 항목은 사람 PR) |
  | `stale-check` | 낡은 실행인지 판정할 수 없다(compare behind · diverged · 바뀐 파일 300개 · 응답의 files가 목록이 아님 · 조회 오류) | 없음 | 가장 새 실행인지 · 모노레포 main 이력이 다시 쓰였는지 본다 |
  | `line` · `replace` · `commit` | digest 줄이 봇 lint 꼴이 아니다(줄 끝 주석 등) · 한 줄 교체 확인 실패 · 커밋 확인 실패 | 없음(push 전) | dev 파일의 digest 줄을 사람 PR로 고친 뒤 Re-run |
  | `identity` | 토큰의 App이 봇 목록의 App이 아니다 · 봇 계정 login · id · type 불일치 | 없음(커밋 전) | Environment 시크릿 · 변수가 다른 App의 것인지 · `BOT_SLUG` · `BOT_ID` |
  | `branch-exists` | 같은 원천 커밋의 bump 브랜치가 원격에 이미 있다 | **하지 않는다**(남의 것일 수 있다) | 운영자가 그 브랜치 · PR을 확인하고 지운 뒤 Re-run |
  | `branch` · `push` | 원격 확인 · 브랜치 올리기 실패 | 원격이 받았으면 정리 | 요약의 「정리」 줄 · 일시 오류면 Re-run |
  | `pr-create` · `pr-url` | PR 생성 실패 · 출력이 PR 주소가 아니다 | 정리(브랜치) | VD-5 b 갈래 — U-a 검토 · `pr-url`이면 PR이 생겼는지 운영자가 확인 |
  | `pr-tip` · `head-moved` | PR 브랜치에 다른 커밋이 올라왔다 | 정리 | PR을 다시 열지 않는다 · 대기 실행을 승인하지 않는다 · 누가 올렸는지 본다 |
  | `auto-merge` · `auto-off` | auto-merge를 걸지 못했다 · 열린 PR에서 꺼졌다 | 정리 | 저장소 auto-merge 허용 설정 · 누가 껐는지 → B-merge 판단 |
  | `api` | PR 조회 실패 · 응답 꼴 | 정리 | 일시 오류면 Re-run |
  | `base` · `closed` | PR base가 main이 아니다 · 머지 없이 닫혔다 | 정리 | 누가 바꿨는지 · 닫았는지 |
  | `timeout` | 15분 안에 머지되지 않았다(요약에 마지막 `mergeable_state`) | 정리 | O2 c로 check 상태를 보고 B-run(U-b) · B-merge(U-c) 판단 → Re-run |
  | `merge-check` | 머지 결과 불일치(부모 둘 · 다른 파일 · 다른 digest · 머지 커밋이 gitops main에 없다) | **하지 않는다**(이미 머지) | 아래 「머지 결과 불일치」 |
  | `cancel` | 실행이 취소됐다(exit 130 — run 줄 `exec`라 러너의 신호를 직접 받는다) | 머지 전이면 정리 · 올리기 창이면 원격 끝이 자기 커밋일 때만(정리 중 신호 무시 · 창 10초) | 「취소 중 머지 확인」이면 머지 커밋 확인 · 정리 줄이 없으면(SIGKILL) 남은 bump PR · 브랜치를 GET으로 본다(위 「정리 결과 읽기」) |
  | `[stale]`(오류 아님) | 낡은 실행 — 요약에 마지막 main 커밋 sha7 | 없음 · exit 0 | 가장 새 실행을 본다 · 그 마지막 main 커밋에 publish-pod 실행이 없으면 U-d(dispatch) |

- **까닭 코드(이미지 단언 — `::error::publish-pod-assert-image [<코드>]`)**: `usage` · `tool`(입력 · 도구) · `mediatype`(index · list 또는 읽기 실패 — provenance · sbom이 꺼져 있는지) · `pull` · `inspect` · `export` · `platform` · `user` · `label`(build-arg `APP_GIT_SHA` 누락 — 기본값 0000000 — 또는 다른 라벨이 덮음) · `env` · `tree`(최상위 허용 목록). `local`에서 실패하면 push가 없고, `registry`에서 실패하면 이미 push됐지만 attest · bump가 없다(그 digest는 쓰이지 않고 다음 발행에서 태그가 옮겨 간다) — 기능 브랜치에서 고쳐 재통합한다.
- **B-merge 운영(D12)**: bump PR마다 사람이 머지한다. 워크플로는 다음 통합에서 「⑥ · ⑦을 빼고 PR을 열고 링크를 요약하면 성공」으로 바꾼다(설계 ⑦b · 하네스 갱신). 그 전까지는 운영자가 기다림 창(15분) 안에서 U-c로 머지한다 — 놓치면 bump가 정리하고 가장 새 실행을 Re-run한다.
- **B-run 운영(D12)**: bump PR마다 운영자가 validate 실행을 승인한다(U-b — 운영자 전용). auto-merge는 그대로 둘 수 있다 — 창 안에서 승인하면 자동 머지된다(놓치면 정리 → Re-run). T115 문면 「VD-5가 B면 같은 PR을 사람이 머지」는 B-merge에 맞고, B-run이면 「실행 승인 뒤 자동 머지」로 적는다(C11).
- **머지 결과 불일치(`merge-check`) — revert**: 이미 머지된 뒤라 bump는 정리하지 않는다.
  1. 읽기: `gh api repos/joshua92y/platform-gitops/commits/<머지 커밋> --jq '[.parents[].sha, (.files[] | [.filename, .status, .additions, .deletions] | @tsv)]'`로 부모 수와 바뀐 파일을 보고, `gh api -H 'Accept: application/vnd.github.raw' "repos/joshua92y/platform-gitops/contents/apps/identity-admin/overlays/dev/kustomization.yaml?ref=main"`로 main의 dev digest를 발행 digest(요약 · bump PR 본문)와 대조한다. 머지 커밋이 gitops main에 없다는 판정이면 main의 dev는 바뀌지 않았다 — 그 머지가 들어간 브랜치만 운영자가 정리한다.
  2. 변경(운영자): 머지된 PR 화면의 **Revert** → 생긴 revert PR의 validate · `prod-approval` 초록 확인 → 운영자가 squash로 머지한다.
  3. 원인(누가 bump 브랜치나 PR을 건드렸는지)을 기록한 뒤 가장 새 publish-pod 실행을 Re-run한다(새 bump PR).

#### 기록 칸(세션 뒤 채운다 — C12)

| 항목 | 값 |
|---|---|
| 통합 머지 커밋(UD-1 · U1b 시각 KST) | `9fd9f2c`(PR #1 merge commit · 부모 `93c7469` · `85b3c81` · 본문 「T074 단계 통합(UD-1)」) · 2026-11-17 12:30:17 KST. 사용자의 1회 예외 결정으로 컨트롤러가 실행했다(`gh pr merge --merge --match-head-commit` — infra.md 「Credentials」의 운영자 전용 규칙은 그대로다) |
| publish-pod 실행 ID · 시작/끝 · 결론(VD-T074-3 — paths 필터가 불렀는가) | `44010688210` · push · 12:30:26–12:33:41 KST(195초) · success — paths 필터가 불렀다(U-d 안 씀). publish 67초 · bump 116초 |
| 발행 digest · 패키지 첫 가시성 · 연결 저장소(VD-T074-2) | `sha256:faf55a5752533dffb3b5e93e3b8d8857890d4a0690945de70c526de50be057dd`(태그 `sha-9fd9f2c…` · 단일 OCI 매니페스트 · linux/arm64 · 적재 빌드와 push 빌드의 digest 같음) · 생성 즉시 **Public**(사용자 UI) · 연결 저장소 `joshua92y/joshuatech_ver2` |
| bump PR 번호 · 생성 · 머지 시각 · 경과 초(요약) | gitops #60 · 생성 12:31:57 · 머지 12:33:30 KST · 생성 → 머지 93초(auto-merge를 건 뒤 90초 · 마지막 required check 성공 뒤 10초) |
| validate 실행 ID · `run_attempt` · `action_required` 여부(c) | `44010878946` · attempt 1 · action_required 없음(생성 = 시작 12:32:01) · `validate` · `prod-approval` success(classify 판정 skip · gate skipped) |
| auto-merge actor(d) · merged_by(e) · 브랜치 자동 삭제(e) | `joshuatech-gitapp-1`(AutoSquashEnabledEvent 12:32:00) · `joshuatech-gitapp-1[bot]` · 자동 삭제됨(12:33:31 · `ls-remote` 빈 출력) |
| 발신자 `actor` · `triggering_actor` · 검사 6 판정(f) · 규칙 g 관찰 | 봇 · 봇(이벤트 `sender`도 봇) · 검사 6 PASS(봇 PR — dev digest 한 줄 제자리 교체) · ruleset main: squash만 · `require_extra_approval_for_unattributed_changes: true` · 승인 0 · strict · bypass 없음 — auto-merge를 막지 않았다 |
| gitops 머지 커밋 · main push validate 결론 | `f920df6`(squash · 부모 `2f6f396` · dev kustomization +1/−1) · `44011058907` success(398초 · PASS 39 · FAIL 0 · WARN 4 — 이번 변경과 무관한 기존 경고) |
| **VD-5 판정**(A / B-merge / B-run) · 원인 · 쓴 U 블록 | **A**(2026-11-17 사용자 확정 · 증거 수집 · 사람 행동 반증 · 무결성 반증 세 렌즈 일치) · 사람 행동 0 · U 블록 안 씀(U-a · U-b · U-c · U-d · U3) |
| GHCR 공개(확인 · 전환 시각 — U3) · 익명 pull(VD-T074-4) | 확인(생성 즉시 Public) · 익명 토큰 200 · 매니페스트 HEAD 200(12:41:36 KST) |
| (선택) promote ③ 검증(VD-T074-5) | 하지 않음 → T115 |

- **관찰(판정과 무관 — 인계는 build-notes 「T074 결과」)**:
  - 패키지 화면의 「Latest」는 attestation 태그 `sha256-<digest>`(attest `push-to-registry`)이고, 화면의 `docker pull` 예시가 그 태그를 쓴다 — 이미지가 아니다. 배포는 digest 고정이라 무해하다.
  - bump 요약(Summary 탭)의 두 줄(「auto-merge(첫 조회)」 · 「**머지 확인**」)은 API로 읽을 수 없다 — 같은 사실은 REST · GraphQL과 로그의 「결과: 통과」로 확인했다.
  - 자기 검증 스텝(`gh attestation verify`)은 로그에 출력 줄을 남기지 않는다(exit 0만).
  - build-push의 「Metadata」 로그 그룹에 GitHub 이벤트 본문이 찍힌다(이미 공개된 값).
  - 배포 · 배포 상태 · 실행의 actor가 운영자 계정으로 보이는 것은 U1b(통합 머지)의 귀속이다 — 승인 기록은 0이다.

- **상시 점검 명령(읽기만 · 에이전트 가능)**: `pwsh -NoProfile -File tests/scripts/publish-pod.tests.ps1`(정적 + 실행 — 로컬은 Git Bash · yq v4.53.6 필요 · 없으면 그 사례만 SKIP) · `gh run list -R joshua92y/joshuatech_ver2 --workflow publish-pod.yml --limit 5` · `gh pr list -R joshua92y/platform-gitops --state open --json number,headRefName,author --jq '.[] | select(.headRefName | startswith("bump/")) | [.number, .headRefName, .author.login] | @tsv'`(pod마다 열린 봇 PR은 많아야 하나).

### T075 — identity-admin dev · prod 첫 배포(gitops PR 넷 · UD-9 = B2 · 게이트) (2026-11-17 ~ 11-20)

> **완료(2026-11-20).** 라이브 L0–L16(2026-11-19..20) — 값은 아래 「기록 칸」 · build-notes 「T075 라이브 결과」 · 「T075 결과」. 설계 = `specs/003-platform-foundation/design/t075-design.md`(D1–D24 · §5 라이브 절차 L0–L16) · 블록과 모의 하네스 = `specs/003-platform-foundation/design/t075-blocks/`. kv 시드 · 게이트 · Dragonfly ACL 재렌더 블록의 절차는 §4 T075.

- **누가 무엇을**: O 블록 = 관찰(쓰기 0) · W 블록 = 변경 · 그 밖은 런북 명령 줄. gitops PR은 사람 PR이다 — 관문 승인과 머지는 운영자가 한다(`.claude/rules/infra.md` 「Credentials」). 컨트롤러(에이전트)는 agent-view kubeconfig · GitHub GET으로만 관찰하고, **머지 명령은 선행 조건 출력을 받은 뒤에만 낸다**(2026-10-19 T056 교훈). 한 블록에 관찰과 변경을 섞지 않고 변경 단계마다 다시 본다. 관리자 kubeconfig는 명령에 직접 적는다(`$kc = "$HOME\.kube\joshuatech-admin.yaml"` · `kubectl --kubeconfig $kc …` — `apps/identity-admin/README.md` :101–102).
- **PR 넷 · 순서 · 관문 · 머지 선행**(설계 D1 · UD-14 — 관문 need = `prod-approval` 운영자 승인):

  | PR | 내용 | 관문 | 머지 선행 |
  |---|---|---|---|
  | GP-1 검사 · 경계 | validate.sh 검사(3.9 · 7.1 · 7.5 · 13.7 · 14.0–14.9 · 11.6 · 11.7 — 14.9 · 11.6 · 11.7과 네트워크 없는 렌더는 GP-1 리뷰에서 더함 · 2026-11-18 · gitops PR #62) · AppProject dev/prod 허용 목록 · classify 넓힘(+ `clusters/oci-k3s/apps`의 yaml/README 밖 경로) · 렌더와 무관한 문서 | need(`clusters/oci-k3s/projects/**`) | 없음 — dev/prod 프로젝트 소비자 0 · CI 자기검사 전체 초록 |
  | GP-A UD-9 | data-assert `acl-list` 새 뜻(identity-admin `ACL LIST` → NOPERM) · 문서 | skip | **L6 끝** — dev · prod W-6 + `ACL LOAD` + O-6 사후 PASS(§4 T075 B) |
  | GP-2 dev | base 사본 · overlays/dev · Application 둘(`identity-admin-dev` · `identity-admin-prod` — prod는 빈 overlay) · README 행 | need(`apps/*/base/**` · `*-prod.yaml`) | GP-1 · GP-A 머지 · **L6 완료 · data-assert 7 id PASS(`acl-list` = NOPERM)** · W-2 dev · **O-3 dev `gate=PASS`**(§4 T075 A) |
  | GP-3 prod | overlays/prod(kustomization · `ingress-admin.yaml` · `middleware-admin.yaml`) | need | dev 확인(아래 L10 · L11) 통과 · W-2 prod · **O-3 prod `gate=PASS`** · attestation 확인(L13) |

  - 순서의 까닭: ① GP-1이 먼저여야 GP-2 · GP-3의 렌더가 새 검사를 받고 AppProject 허용 목록이 첫 앱 Application보다 먼저 선다. ② GP-A는 L6 뒤에만 — 새 `acl-list`는 NOPERM을 기대하므로 먼저 머지하면 다음 data-assert가 FAIL한다. ③ prod Application을 GP-2에서 빈 overlay로 만든다 — GP-3의 관문 diff가 prod 객체뿐이 되고 빈 Application의 Synced/Healthy를 먼저 본다. ④ prod seed digest는 dev 확인 뒤에 고른다.
  - **GP-2 머지 명령의 첫 줄**: 「선행 조건 충족 확인됨(O-3 dev PASS · L6 · data-assert 7 PASS)」 — 세 출력을 컨트롤러에게 붙인 뒤에만 나온다(설계 D10 순서 2).
  - 작업 자리: 공유 클론의 브랜치를 바꾸지 않는다 — 모노레포 무시 폴더의 worktree(`.superpowers/t075/gitops-<PR>`)에서 `origin/main`으로부터 브랜치를 만든다. push와 PR 생성은 사용자 확인 뒤에 한다.
- **라이브 단계**(설계 §5 — 「변경」 단계 말고는 쓰지 않는다):

  | 단계 | 종류 | 주체(자격) | 내용 | 다음 조건 |
  |---|---|---|---|---|
  | L0 | 준비 | 운영자 | 터널 · agent-view 토큰 · 창 규약(`vault-unseal.md` §0 — 모듈 로깅 · 클립보드 · 전사) | — |
  | L1 | 관찰 O-0 | 컨트롤러(agent-view · GitHub GET) | Applications 22 Synced/Healthy · AppProject dev/prod · CSS 5 · jt-dev/jt-prod의 ES · NP · RQ · LR · data의 DatabaseRole · Database · KafkaUser · 라이브 판(K3s · Argo CD · Traefik 인자 · Reloader 인자) · data-assert 최근 로그(7 PASS — 옛 꼴) · 열린 gitops 봇 PR 0 | 기대값 |
  | L2 | 관찰 O-1 | 운영자(tofu 상태 자격) | CF 값 5(아래 「확인」) | `o1=PASS 5/5` |
  | L3 | 관찰 O-2 · O-4 | 운영자(Vault root · port-forward) | §4 T075 A 1 · 2 | 기록과 일치 · `o4=PASS 14/14` |
  | L4 | 관찰 O-5a | 운영자(tester-m2m) · 컨트롤러(무헤더) | 배포 전 404 · 무헤더 응답 코드 | 기록 |
  | L5 | 변경 → 관찰 | 운영자 → 컨트롤러 | GP-1 관문 승인 · 머지 → AppProject 허용 목록 라이브 · platform-argocd · root · argo-3(VD-T075-16) | PASS |
  | L6 | 관찰 → 변경 → 관찰(dev → prod) | 운영자 · 컨트롤러 | 시작 전 SUC 다음 창 · 노드 작업 일정 확인(§4 T075 B 「규칙」 — 2단계부터 prod O-6 사후 PASS까지 두 env 재시작 요인 보류) → §4 T075 B 1–8(UD-9) → GP-A 머지 · Job 삭제(명령 = §4 T075 B 8단계) → data-assert | 7 id PASS(VD-T075-13) |
  | L7 | 변경 W-2 dev | 운영자 | §4 T075 A 3 | 되읽기 일치 |
  | L8 | 관찰 O-3 dev | 운영자 | §4 T075 A 4 | `gate=PASS 21/21`을 붙인다 |
  | L9 | 변경 | 운영자 | GP-2 관문 승인 · 머지(L6 · L8 출력 확인 뒤에 명령) | — |
  | L10 | 관찰 | 컨트롤러(agent-view) · 운영자(traefik.io) | 아래 「확인」 L10 | VD 표 |
  | L11 | 관찰 O-5b · O-5c · O-7 | 운영자 · 컨트롤러 | `/health` 게이트 · 양성 탐침 · UD-10 표본 · exec 탐침 · Secret 키 이름(값 0) — 설계의 선택 항목 둘은 이 과제에서 하지 않는다(블록 · 명령이 없다): m2m 호스트 404 넷은 **T076**이 정식으로 단언하고(설계 D18 「관측 측정 셋」 — T076 보정 2026-11-20 · 이전 「설계 :585」 · 줄 번호 대신 절 이름), 신선도 키 35 s 간격 관찰은 신선도 경보와 함께 **T098**로 넘긴다(설계 D13 「celery 생존 프로브」의 인계 — T075 보정 2026-11-17 · 리뷰 KA-10 · 소유는 컨트롤러 결정 · T076 보정 2026-11-20 · 이전 「설계 :536」 · 줄 번호 대신 절 이름) | 게이트 |
  | L12 | 변경 → 관찰 | 운영자 | §4 T075 A 5(W-2 prod → O-3 prod) | `gate=PASS 23/23` |
  | L13 | 관찰 | 컨트롤러 | attestation verify(GET — 설계 D4 플래그 그대로 · 결과는 GP-3 PR 본문에 · 아래 「확인」 L13) · GP-3 렌더 코멘트 | 통과 |
  | L14 | 변경 | 운영자 | GP-3 관문 승인 → 머지 | — |
  | L15 | 관찰 | 컨트롤러 · 운영자 | prod VD · O-5b · O-5c prod · admin 정적 파일 200(운영자 브라우저 — URL · 로그 문구는 아래 「확인」 L15) · 익명 → Access 리다이렉트 · `tlsoption` · `tlsstore` · Traefik 로그 | 게이트 |
  | L16 | 관찰 | 컨트롤러 | 하네스(env-1 · limits · argo-1/3 · job-d-2) · 동기화 하네스(fetch 뒤) | PASS |

- **기동 사슬**(GP-2 머지 뒤 — L10에서 본다): root 폴링(≤ 180 s) → Application 둘 생성 → PreSync ES `identity-admin-migrate`(wave −1) `SecretSynced` → migrate Job(wave 0) 성공 → Sync ConfigMap `identity-admin-config` · ES `identity-admin-env`(wave −1) → Deployment `identity-admin`(init `startup-check` → `web` · `relay`) · `identity-admin-celery`. prod는 리소스 0개로 Synced/Healthy.
- **hook ES 운영 성질 넷**(`apps/identity-admin/README.md` :455–461 요약 — Argo CD v3.5.2):
  1. hook 리소스(PreSync ES · Job `identity-admin-migrate`)는 Argo 추적 밖이다 — hook만 바뀐 변경은 **전체 수동 Sync**(리소스 선택 없음)로만 다시 돈다.
  2. `identity-admin-migrate` ES 상태는 Application health 밖이다 — `kubectl -n jt-<env> get externalsecret identity-admin-migrate`로 직접 본다.
  3. 전체 sync마다 owner Secret이 지워졌다 다시 생긴다(BeforeHookCreation + Owner) — 모든 배포가 Vault · ESO 가용성에 걸린다.
  4. hook ES가 Healthy가 되지 않을 때 두 갈래(ExternalSecret health: Ready=False = Degraded · 상태 없음 = Progressing): ⓐ **ES Degraded**(kv 누락 · Vault · store 오류 — Ready=False 메시지로 판정) → operation Failed → 자동 재시도(기본 창 ≈ 5분)가 다하면 같은 리비전은 다시 자동 sync되지 않는다 → 원인을 고친 뒤 전체 수동 Sync. ⓑ **ES 상태 없음**(ESO 컨트롤러 중단) → operation이 무기한 Running → operation terminate → ESO 복구 → 전체 수동 Sync.
- **복구**(실패 갈래에서만 · **사용자 확인 뒤에** 쓴다 — `force-sync` · 수동 Sync · terminate · `rollout restart`):
  - **늦은 시드**(GP-2 · GP-3가 W-2 · O-3보다 먼저 머지돼 hook ES가 Degraded): §4 T056 「늦은 시드」 · §4 T054 「늦은 시드」와 같은 꼴이다.
    1. §4 T075 A의 W-2 → O-3 `gate=PASS`(출력을 컨트롤러에게).
    2. 창 B에서 ES 둘에 `force-sync`(관리자 kubeconfig — `--kubeconfig` 직접):

       ```powershell
       $kc = "$HOME\.kube\joshuatech-admin.yaml"
       $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
       kubectl --kubeconfig $kc -n jt-dev annotate externalsecret identity-admin-migrate identity-admin-env "force-sync=$ts" --overwrite
       ```

    3. agent-view로 `kubectl -n jt-dev get externalsecret identity-admin-migrate identity-admin-env` → 2행 `SecretSynced` · `True`(값은 보지 않는다).
    4. operation 상태(`kubectl -n argocd get app identity-admin-dev -o jsonpath='{.status.operationState.phase} retry={.status.operationState.retryCount} {.status.operationState.message}'`): 재시도 대기(Running · `Retrying attempt #n`)면 기다린다(`.operation`에 손대지 않는다) · 재시도 소진(Failed)이면 **전체 수동 Sync** — Argo CD UI(리소스 전부 · PRUNE 끔 · Apply Out of Sync Only 끔 · Retry 끔 · Sync options는 미리 채워진 값 그대로) → 안 되면 `argocd app sync identity-admin-dev`(옵션 플래그 없이) → 관리자 kubeconfig만 있으면 §4 T056 「늦은 시드」 4 ⓑ 3의 JSON patch 블록(Application 이름 · `initiatedBy.username` `operator-t075-late-seed` · revision = 머지 sha 40자 · 옛 `status.operationState` 제거 포함 · `--dry-run=server` 먼저). **금지**: `.operation`만 넣는 `--type merge` patch. prod는 `jt-prod` · `identity-admin-prod`로 같다.
  - **operation 무기한 Running**(성질 4 ⓑ): Argo CD UI의 Terminate(또는 `argocd app terminate-op identity-admin-<env>`) → ESO 복구(`kubectl -n external-secrets get pods` — agent-view로 상태 확인) → 전체 수동 Sync.
  - **hook만 바뀐 변경**(성질 1): 전체 수동 Sync(리소스 선택 없음).
- **prod 노출 축소 규칙**(설계 D24): prod Application은 `prune: false`다 — Git에서 지운 객체(admin Ingress · Middleware 등)는 OutOfSync(requires pruning)로 남고 **계속 서비스된다**. 그래서 prod의 노출 축소는 **객체 수정**으로 한다(경로 줄 삭제 등 — SSA로 반영된다). 객체 삭제가 꼭 필요하면 PR 머지 뒤 운영자가 그 객체만 수동 prune하고(Argo CD UI에서 그 리소스 하나만 골라 Sync · PRUNE 켬) `kubectl --kubeconfig $kc -n jt-prod get ingress,middlewares.traefik.io`로 사라졌는지 본다. prune 정책은 바꾸지 않는다.
- **확인**(설계 D16 · D18 — 블록 디렉터리 `D:\code\joshuatech_ver2\specs\003-platform-foundation\design\t075-blocks\` · 실행은 `pwsh -NoProfile -File <절대 경로>` · 두 블록 모두 첫 단계가 모듈 로깅 4키 가드와 실효 상태 확인이다 — 블록의 값이 지나가는 cmdlet이 사는 넷(Core 스냅인 · Utility · Security · Management)의 `LogPipelineExecutionDetails`(이 프로세스의 실효 값 — `pwsh -SettingsFile`로 준 파일은 블록이 읽을 수 없어도 이 값이 잡는다) · `powershell.config.json` 두 곳(`$PSHOME` · 사용자 문서 폴더)은 값과 무관하게 텍스트에 낱말 `ModuleLogging`(대소문자 무관)이나 역슬래시-u 이스케이프가 보이면 멈춘다. 정책 키가 비어도 켜질 수 있다 — T075 보정 2026-11-17 · 리뷰 KB-2 · 라운드 2 KB2-1 · `vault-unseal.md` §0 체크리스트 같은 줄):
  - **O-1(L2 · 운영자 — tofu 상태 자격)**: `…\o1-cf-values.ps1`(정지점 없음 · `tofu -chdir=<저장소>\infra\cloudflare output -json access_app_aud` · `… service_tokens` 두 번만 · 쓰기 0). tofu 동작을 바꾸는 환경 변수(`TF_LOG*` · `TF_CLI_ARGS*` · `TF_WORKSPACE` · `TF_DATA_DIR`)가 창에 있으면 tofu를 부르기 전에 그 이름만 내고 멈춘다(값은 내지 않는다 — `Remove-Item Env:<이름>` 뒤 새 창 · T075 보정 2026-11-17 · 리뷰 KB-8). 기대:

    ```text
    INFO tofu CLI: OpenTofu v… · Application ~\…\tofu.exe — infra/cloudflare 출력 읽기 전용(쓰기 0)

    --- T075 O-1 Cloudflare 값(비밀 아님 — PASS 줄만 값이 있다 · 컨트롤러에게 붙이고 build-notes 에 적는다) ---
    aud identity-m2m-dev PASS <64자 소문자 hex>
    aud identity-m2m-prod PASS <64자 소문자 hex>
    aud admin PASS <64자 소문자 hex>
    cn web-bff-dev PASS <32자 소문자 hex>.access
    cn web-bff-prod PASS <32자 소문자 hex>.access
    o1=PASS 5/5
    ```

    AUD 셋은 비민감 출력에서만, Client ID 둘은 `service_tokens`의 `.client_id`만 꺼낸다(속성 이름 단언 · 키별 정규식 — `client_secret`은 변수 밖으로 내지 않는다). 값은 비밀이 아니다(공개 저장소의 overlay에 들어간다). FAIL 줄은 값 없이 사유만 낸다(`꼴이 … 가 아니다(값 미출력)` · `키 없음` · `tofu output exit=…`). 첫 `INFO` 줄의 tofu 종류 · 경로(사용자 홈은 `~`)가 예상한 `tofu.exe`인지 본다(T075 보정 2026-11-17 · 라운드 2 KB2-2).
  - **O-5(L4 · L11 · L15 · 운영자)**: `…\o5-probe-identity-m2m.ps1` → ① env(`dev`/`prod`) ② 모드(`a` · `b` · `c`) ③(b만) 기대 git_sha — 그 env에 배포된 이미지 digest를 만든 모노레포 main 커밋 40자 소문자 hex. 출처: 컨트롤러가 build-notes 「T074 결과」 · publish-pod 요약(dev bump PR 본문)에서 찾아 운영자에게 준다(지금 dev = `9fd9f2c7…` — prod는 GP-3의 prod seed digest를 만든 커밋 · T075 보정 2026-11-17 · 리뷰 KA-12). 자격(tester-m2m · web-bff-<env>)은 tofu `service_tokens`에서 변수로만 받아 stdin 헤더(`curl.exe -H @-`)로 보낸다(argv · 화면 0). 응답 헤더는 `-w`의 `x-request-id` · `Cache-Control`만 읽는다 — `Set-Cookie: CF_Authorization`(앱 범위 JWT = 자격)은 읽지도 내지도 않는다(VR-12). curl 7.84 이상(`%header{}`)이 필요하다(없으면 아무것도 보내기 전에 멈춘다). curl은 첫 인자 `-q`로 `.curlrc`를 읽지 않는다(사용자 curlrc의 `--trace-ascii` · `--cookie-jar`가 자격 · 쿠키를 파일에 남기는 길을 막는다). 창에 `SSL_CERT_FILE` · `SSL_CERT_DIR`(라운드 2 KB2-2 — curl 신뢰 앵커를 바꾼다) · `CURL_CA_BUNDLE` · `SSLKEYLOGFILE` · `HTTP_PROXY` · `HTTPS_PROXY` · `ALL_PROXY`(소문자 이름 포함) · `TF_LOG*` · `TF_CLI_ARGS*` · `TF_WORKSPACE` · `TF_DATA_DIR`가 있으면 아무것도 읽거나 보내기 전에 그 이름만 내고 멈춘다(T075 보정 2026-11-17 · 리뷰 KB-1 · KB-8). `INFO curl …` 줄은 curl · tofu의 종류와 경로(사용자 홈은 `~`)를 함께 낸다 — 자격을 보내기 전에 예상한 실행 파일인지 본다(라운드 2 KB2-2). 응답에서 온 문자열(`x-request-id` · 오류 문구 등)은 제어 문자를 `?`로 바꾼 뒤 낸다(터미널 제어열 · OSC 52 클립보드 쓰기 차단 · 리뷰 KB-7 — 모든 블록 공통).
    - **a(배포 전 · L4)**: `PASS o5a <env> tester-m2m GET /health → 404(Traefik — 라우터 없음 · 토큰 · DNS · AOP 정상)` · `INFO o5a <env> 헤더 없음 GET /health → <코드>(기록 — 합격선 없음 · C11)` · `o5a <env>=PASS 1/1`.
    - **b(배포 뒤 게이트 · dev L11 · prod L15)**: 합격 = 200 · `status` = ok · `checks` = 정확히 {db, dragonfly, kafka_producer} · 셋 모두 ok · `git_sha` = 입력 · 응답 헤더 `x-request-id` 있음 → `o5b <env>=PASS 8/8` + `INFO o5b <env> 기록: version = … · Cache-Control = … · x-request-id = …`. `/health` 200은 ACCESS_AUD_M2M · ACCESS_EXPECTED_CN · ACCESS_TEAM_DOMAIN을 증명하지 않는다(pod에서 Access 단계 면제) — c가 증명한다.
    - **c(양성 탐침 + UD-10 표본 · dev L11 · prod L15)**: 자격 web-bff-<env>로 `GET /session/check?sub=<고정 가짜 uuid>&iat=<지금 epoch 초>&sid=<고정 가짜 64 hex>` → 200 · 본문 정확히 `{"active": true}`(`nbf` 없음) · `Cache-Control`에 `no-store`. 같은 자격 · 같은 가짜 값으로 `iat=x` 하나를 더 보내 400 · `type` = `https://joshuatech.dev/problems/validation-error` → `o5c <env>=PASS 5/5` + `INFO o5c <env> UD-10 표본: 보낸 시각(UTC) … · x-request-id = … · 경로 /session/check · 가짜 sub = … · 가짜 sid = 7075c0de×8 — …`. 컨트롤러가 그 시각 근처 Traefik 액세스 로그의 400 줄에 쿼리(가짜 sub · sid)가 실리는지 기록한다(액세스 로그는 400–599만 남긴다 — 200 양성 요청은 남지 않는다):

      ```powershell
      kubectl -n kube-system logs deploy/traefik --since=15m | Select-String -SimpleMatch '/session/check'
      ```

  - **exec 탐침(L11 · C16)**: 운영자 `kubectl --kubeconfig $kc -n jt-dev exec deploy/identity-admin -c web -- python -c "print('t075-exec-probe')"` → 컨트롤러가 `kubectl -n jt-dev logs deploy/identity-admin -c web --since=10m | Select-String -SimpleMatch 't075-exec-probe'` 0줄인지 본다.
  - **O-7(L11 · 운영자 — 키 이름만 · 값 0)**:

    ```powershell
    kubectl --kubeconfig $kc -n jt-dev get secret identity-admin-env identity-admin-migrate -o go-template='{{range .items}}{{.metadata.name}}:{{range $k,$v := .data}} {{$k}}{{end}}{{"\n"}}{{end}}'
    kubectl --kubeconfig $kc get middlewares.traefik.io,tlsoptions.traefik.io,tlsstores.traefik.io -A
    ```

  - **L10(컨트롤러 — agent-view)**: root 폴링(≤ 180 s) 뒤 Application 둘 · dev operation · hook 결과 · ES 2개 Ready · Job 성공 · pods Ready · 로그 · Synced/Healthy · prod 리소스 0개로 Synced/Healthy:

    ```powershell
    kubectl -n argocd get applications.argoproj.io identity-admin-dev identity-admin-prod -o custom-columns='NAME:.metadata.name,SYNC:.status.sync.status,HEALTH:.status.health.status,OP:.status.operationState.phase'
    kubectl -n jt-dev get externalsecret identity-admin-migrate identity-admin-env
    kubectl -n jt-dev get job identity-admin-migrate
    kubectl -n jt-dev get deploy identity-admin identity-admin-celery
    kubectl -n jt-dev get pods
    ```

  - **L13(컨트롤러 — GET)**: 사람 seed(GP-3 images 첫 항목)는 promote ③(attestation 검증)을 거치지 않는다 — 그래서 컨트롤러가 T115 목표 플래그(설계 D4 · gr:89)로 다음을 **글자 그대로** 돌리고(`<digest>` = `sha256:<prod seed digest>`), 결과(exit · 출력 요약)를 **GP-3 PR 본문에 남긴다**(T075 보정 2026-11-17 · 리뷰 KA-4 — 아래 기록 칸 L13):

    ```powershell
    gh attestation verify oci://ghcr.io/joshua92y/identity-admin@<digest> --repo joshua92y/joshuatech_ver2 --signer-workflow joshua92y/joshuatech_ver2/.github/workflows/publish-pod.yml --source-ref refs/heads/main --deny-self-hosted-runners
    ```

  - **L15(prod — 운영자 브라우저 · 컨트롤러 agent-view)**: admin 라우터 양성 = 운영자가 GitHub IdP로 로그인한 브라우저에서 `https://admin.joshuatech.dev/identity-admin/static/admin/css/base.css` → 200(설계 VD-T075-12 · CD-13) · 익명(시크릿 창)으로 같은 URL → Access 로그인 리다이렉트. `tlsoption` · `tlsstore`의 `default`가 각각 정확히 1개(운영자 — `kubectl --kubeconfig $kc get tlsoptions.traefik.io,tlsstores.traefik.io -A`). 컨트롤러는 Traefik 로그에서 `Default TLS Options defined in multiple` 0줄 · middleware 오류 0줄을 본다(CD-16 — T075 보정 2026-11-17 · 리뷰 KA-10):

    ```powershell
    kubectl -n kube-system logs deploy/traefik --since=30m | Select-String -SimpleMatch 'Default TLS Options defined in multiple'
    kubectl -n kube-system logs deploy/traefik --since=30m | Select-String -SimpleMatch 'middleware' | Select-String -SimpleMatch 'error'
    ```

    - (T075 보정 2026-11-20 — 근거 GP-3 리뷰 G3B-1 · G3B-2 · 실측 L15) **정적 GET 판정**: 응답 헤더 `cf-cache-status`가 `HIT`면 그 응답은 판정에 쓰지 않는다(edge 저장본이다 — `.css`는 Cloudflare 기본 캐시 대상이고 Traefik 액세스 로그는 400–599만 남겨 200의 원점 증거가 없다). 요청마다 새 쿼리 nonce(`?t=<임의 값>`)를 붙이고(같은 URL을 다시 읽으면 `HIT`다 — L15 실측) 첫 응답의 `cf-cache-status`를 기록한다. 원점 도달은 컨트롤러가 jt-prod web 로그의 `request_finished` code 200(`GET /static/admin/css/base.css` — stripPrefix 뒤 경로)으로 본다 — 실측: 운영자 보고 `HIT`(nonce를 붙인 URL을 다시 읽은 응답) · web 로그 12:38:18 KST(03:38:18.96Z) 200. **익명 확인**은 시크릿 창 대신 무자격 `curl -q`(302 · `Location` 호스트 = Access 팀 도메인 `joshua-tech.cloudflareaccess.com`)로 할 수 있다 — 실측 12:42:02 KST(03:42:02Z). **Traefik 로그 판정**은 그 sync operation이 끝난 뒤의 창(`kubectl logs --since-time=<operation 끝 시각>`)으로 보고, 그 전의 일시 줄(같은 wave에서 Ingress가 Middleware보다 먼저 적용될 때의 `middleware … does not exist`)은 시각과 함께 INFO로 남긴다(Traefik 재시작 직후의 일시 줄도 같다 — G3B-1). GP-3은 Middleware에 `argocd.argoproj.io/sync-wave: "-1"`을 달았고 일시 줄은 0이었다(그 효과와 맞다).
- **기록 칸**(실행 뒤 컨트롤러가 채운다 — 날짜 · 시각(KST, Z 병기) · 값 · 토큰 · 쿠키는 적지 않는다):

  | 항목 | 값 |
  |---|---|
  | L1 O-0 관찰(요약) | 2026-11-19 13:44–13:50 KST(04:44–04:50Z) · 모든 행 기대값 PASS — Applications root + 자식 22 Synced/Healthy · AppProject dev/prod 허용 목록 없음 · 금지 6 · CSS 5 Ready · jt-dev ES 4 · jt-prod ES 2 · NP 9 · RQ · LR · data DatabaseRole 6 · Database 4 · KafkaUser 2 · data-assert 옛 꼴 `SUMMARY: pass=13 fail=0` · 열린 봇 PR 0. 판 기록 = K3s v1.36.6+k3s1(SUC가 이미 올렸다) · Argo CD v3.5.2 · Traefik 3.7.15(`allowCrossNamespace` 없음 — T084 전제 ≥ 3.7.18 미충족은 UD-13) · Reloader v1.4.21(build-notes 「T075 라이브 결과」) |
  | L2 O-1 — 5행 · `o1=` 줄(값은 비밀이 아니다) | 2026-11-19 13:55 KST 무렵(04:55Z 무렵) · OpenTofu v1.12.6 · `aud identity-m2m-dev PASS e808dc6ec9f65fb3929240d3f1bd4b29792706ff2d8adecb54eada4e848cedbc` · `aud identity-m2m-prod PASS 4b80c1ea43d4c160e16ec99b7bc4ae62830929785fb5dab5cd3d6d475cf4ba46` · `aud admin PASS bb921cd68bb6ba9dbf024d0ecf4fb190d560ae6fe6a3a5ed6000ec253bab0e0c` · `cn web-bff-dev PASS abc5c48a948bc0dc5d790bfa76780a73.access` · `cn web-bff-prod PASS 97be0d37995c77f88c01340994d56f33.access` · `o1=PASS 5/5` |
  | L3 — §4 T075 기록 칸 A(O-2 · O-4) | 2026-11-19 15:44 KST(06:44Z) 이전 · `o2 W-2 전제: dev 10/10 · prod 10/10` · `o4=PASS 14/14` — 자세한 것은 §4 T075 기록 칸 A |
  | L4 O-5a dev · prod — `o5a` 줄 · 무헤더 응답 코드 | 무헤더(컨트롤러 · 2026-11-19 15:44 KST(06:44Z) · 자격 0 · `curl -q`): dev · prod `GET /health` → **401**(`text/html` · redirect 없음 — C11). O-5a 1차(dev)는 판정 불가(자격 꼴 판정에서 중단 · 보낸 것 0 — 아래 「복구」 행) → 블록 수정 뒤 2차(2026-11-19 · 시각 기록 없음): `o5a dev=PASS 1/1` · `o5a prod=PASS 1/1`(tester-m2m `GET /health` → 404 Traefik · 헤더 없음 → 401 INFO) |
  | GP-1 — PR 번호 · 관문 승인 · 머지 커밋 · 시각 · L5 결과(AppProject 허용 목록 · argo-3) | gitops PR #62(head b7fd0c8) · 관문 승인 deployment 7882205870(environment production) · `validate/validate` 18m3s ✓ · squash 머지 → main `14efe667b64cbe6f7f97e5f4a5c53e924ec9d2f7` · 2026-11-19 16:57:38 KST(07:57:38Z). L5: root · platform-argocd = 14efe66 Synced/Healthy 17:03:01 KST(08:03:01Z — 머지 뒤 ≈ 5분 23초) · AppProject dev/prod 허용 목록 8 · 금지 6 · argo-1 · 2 · 3 · 4 · 5 PASS(43 passed · 3 failed = backup-1..3 OCI `svc-verify` 세션 만료 · 9 skipped) → VD-T075-16 PASS |
  | L6 — §4 T075 기록 칸 B · GP-A 머지 커밋 · data-assert 7 id(`acl-list` = NOPERM) | §4 T075 기록 칸 B · GP-A = gitops PR #61 → main `6729cf04f4b05017bdfc6278eeeb307b71c591e7` · 2026-11-19 18:43:44 KST(09:43:44Z) · 새 data-assert Job 18:45:33–18:45:38 KST(09:45:33–09:45:38Z) `SUMMARY: pass=13 fail=0`(Dragonfly 7 id — `acl-list` = identity-admin `ACL LIST` → NOPERM) → L6 완료 · VD-T075-13 PASS |
  | L7 · L8 — §4 T075 기록 칸 A(W-2 dev · `gate=` dev) | §4 T075 기록 칸 A · W-2 dev `판정: dev 4경로 준비 완료`(authentik `patch v2` — VD-T075-11 PASS) · O-3 dev **`gate=PASS 21/21`**(2026-11-19 · GP-2 머지 전) |
  | GP-2 — PR 번호 · 관문 승인 · 머지 커밋 · 시각 · 메시지 첫 줄 | gitops PR #63(head a42aceb — GP-A 머지 6729cf0 위로 rebase) · 관문 승인 deployment 7909824540(sha a42aceb) · checks gate 4s · prod-approval 3s · validate 1m12s · squash 머지 → main `ada06004d5893aebf70ead1453ceff07dbc29208` · 2026-11-19 19:10:47 KST(10:10:47Z) · 머지 명령 첫 줄 「선행 조건 충족 확인됨(O-3 dev PASS · L6 · data-assert 7 PASS)」 |
  | L10 — Application 둘 생성 시각 · hook · ES · Job · pods · Synced/Healthy · prod 0 리소스 · `tlsoption` · `tlsstore` · Traefik 로그 | Application 둘 = 19:11:42 KST(10:11:42Z) 첫 조회에 있음 · dev Application은 operation 시작 19:11:19 KST(10:11:19Z) 전에 생성 — 생성 시각 기록 없음 · dev operation 19:11:19–19:11:45 KST(10:11:19Z → 10:11:45Z · 26초 — PreSync ES `identity-admin-migrate` Succeeded → PreSync Job Succeeded → Sync) → 19:12:05 KST(10:12:05Z) Synced/Healthy(머지 뒤 ≈ 78초) · ES 2 SecretSynced · Job Complete 1/1 · Deployment 2개 1/1 · 재시작 0 · web · relay · celery 오류 0 · prod 리소스 0 Synced/Healthy · Applications 25 · `tlsoption` · `tlsstore` default 각 1 · Middleware 0(L11 O-7 — 운영자) · Traefik 10분 identity 관련 오류 0(build-notes 「T075 라이브 결과」) |
  | L11 dev — `o5b dev=` · `o5c dev=` 줄 · UD-10 표본(보낸 시각 · x-request-id · 액세스 로그 400 줄에 쿼리가 실렸는가) · exec 탐침 0줄 · O-7 키 이름 | 2026-11-20 · `o5b dev=PASS 8/8`(git_sha 9fd9f2c…) · `o5c dev=PASS 5/5` · UD-10 표본 10:21:32 KST(01:21:32Z) · x-request-id 665e1fb9-1e3e-4252-8fb8-21702b40af0f → Traefik 액세스 로그 400 줄 1개의 RequestPath에 쿼리(가짜 sub · sid 원문)가 **실렸다**(앱 로그는 쿼리 없음 — UD-10 결정은 T098 전) · exec 탐침 = web 로그 `--since=10m` 307줄 중 0줄 · O-7 `identity-admin-env` 11키(AUTHENTIK_API_TOKEN · AUTHENTIK_ISSUER · AUTHENTIK_JWKS_URL · AUTHENTIK_WEBHOOK_SECRET · DATABASE_URL · DRAGONFLY_URL · KAFKA_PASSWORD · OPENFGA_PRESHARED_KEY · OPENFGA_STORE_ID · SECRET_KEY · SENTRY_DSN) · `identity-admin-migrate` 1키(DATABASE_OWNER_URL) — 이름만 · 값 0(build-notes 「T075 라이브 결과」) |
  | L12 — §4 T075 기록 칸 A(W-2 prod · `gate=` prod) | §4 T075 기록 칸 A · W-2 prod `판정: prod 4경로 준비 완료`(VD-T075-11 prod 몫 PASS) · O-3 prod **`gate=PASS 23/23`**(2026-11-20 · L13 뒤) |
  | L13 — attestation verify(D4 플래그 그대로) exit · 출력 요약 · GP-3 PR 본문에 남긴 자리 · prod seed digest · GP-3 렌더 코멘트 | 2026-11-20 10:26:45–10:26:52 KST(01:26:45–01:26:52Z) · gh 2.93.0 · 런북 글자 그대로 → **exit 0**(비 TTY라 출력 0줄) · `--format json` 요약 = attestation 1 · SLSA provenance v1 · signer `…/publish-pod.yml@refs/heads/main` · source `9fd9f2c766059f1f4f0ab87718156ff3a6c0964d` · github-hosted · run 44010688210 → GP-3 PR #64 본문 「attestation 확인(L13 — 사람 seed는 promote ③을 거치지 않는다)」 절에 남겼다(명령 글자 · exit 0 · json 요약 — 2026-11-20 `gh pr view 64 --json body`로 확인) · prod seed digest `sha256:faf55a5752533dffb3b5e93e3b8d8857890d4a0690945de70c526de50be057dd`(dev 확인을 통과한 digest) · 렌더 코멘트 12:26:32 KST(03:26:32Z) main ada0600 ↔ head 741e405 · 바뀐 디렉터리 2 · 렌더 실패 0 · prod overlay 추가 10 |
  | GP-3 — PR 번호 · 관문 승인 · 머지 커밋 · 시각 | gitops PR #64(head 741e405 · base ada0600 · CI run 44667517651) · 관문 승인 deployment 7932433255(sha 741e405) · squash 머지 → main `9a234b89f45ce6aa4c1302d8030509bbc9119f00` · 2026-11-20 12:33:46 KST(03:33:46Z) · 머지 명령 첫 줄 「선행 조건 충족 확인됨(dev L10·L11 PASS · W-2 prod · O-3 prod gate=PASS 23/23 · attestation exit 0)」 |
  | L15 prod — `o5b prod=` · `o5c prod=` 줄 · admin 정적 200(`…/identity-admin/static/admin/css/base.css`) · 익명 리다이렉트 · `tlsoption` · `tlsstore` default 각 1 · Traefik 로그(`Default TLS Options defined in multiple` · middleware 오류 줄 수) | identity-admin-prod operation 12:33:55–12:34:07 KST(03:33:55Z → 03:34:07Z · 12초) → 12:34:29 KST(03:34:29Z) Synced/Healthy(머지 뒤 ≈ 43초 · ES 2 SecretSynced = vault-prod 첫 사용) · `o5b prod=PASS 8/8` · `o5c prod=PASS 5/5`(UD-10 표본 12:38:02 KST(03:38:02Z) · x-request-id ab5d5515-f989-4def-afe0-61cdaaa218ca · 액세스 로그 400 줄에 쿼리 원문 — dev와 같다) · admin 정적 = 운영자 보고 `cf-cache-status: HIT`(판정 밖) → web 로그 `GET /static/admin/css/base.css` code 200 12:38:18 KST(03:38:18.96Z · request_id c19d3c47-782f-4df7-92b2-3abc06c06630) PASS · 익명 = 컨트롤러 무자격 curl 12:42:02 KST(03:42:02Z) 302 → `joshua-tech.cloudflareaccess.com` 로그인(시크릿 창 대신 — 편차) · Middleware · `tlsoption` · `tlsstore` default 각 1 · Traefik(12:33:00 KST · 03:33:00Z 뒤) TLS multiple 0줄 · middleware 오류 0줄 → VD-T075-12 PASS |
  | L16 — 하네스 결과 | 2026-11-20 12:43–12:47 KST(03:43–03:47Z · 한 번에 하나) · cluster 45 / 3 / 7(argo-1 25 Synced/Healthy · argo-3 · argo-5 · limits-1 · limits-2 PASS) · data 14 / 2 / 0(env-1 SKIP → PASS) · kafka 17 / 0 / 0(job-d-2 PASS) · FAIL 5 = backup-1..3 · bucket-1/2(OCI `svc-verify` 세션 만료 — 환경) · 동기화 하네스 `sync-identity-admin` PASS(모노레포 origin/main 9fd9f2c ↔ gitops origin/main 9a234b8 · 9항목) → 대상 단언 전부 PASS |
  | 복구 · 실패 갈래를 썼다면(무엇 · 왜 · 사용자 확인 시각) | 복구 갈래(늦은 시드 · force-sync · 수동 Sync · terminate · `rollout restart`) 0. 예정 밖 사건 둘: ① GP-A 머지 뒤 platform-tests sync Unknown — ComparisonError(서버 측 diff — 예정된 8단계 Job 삭제로 풀림). Argo CD v3.5.2 서버 측 diff가 Job 템플릿 불변을 비교 오류로 낸다(새 operation 0 · gitops `platform/policies/tests/README.md` §재실행 모델의 「재시도 창」 글과 다르다) → §4 T075 B 8단계에 예정된 명령 그대로(운영자 · 18:45 KST 무렵(09:45Z 무렵)) `delete job data-assert` → 자동 sync가 새 Job 생성(18:45:33 KST(09:45:33Z)). ② O-5a 1차(dev) 판정 불가(자격 꼴 가정 · 보낸 것 0) — 블록의 `client_secret` 꼴 가정(64 hex)이 실물(54자 `[A-Za-z0-9_-]`)과 달랐다 → 읽기 전용 진단(d5 · 값 0) → 블록 수정(TDD · 하네스 B부 PASS 5522/5522 · 독립 리뷰 승인) → 2차 PASS |

### T076 — US6 E2E(템플릿 로컬 경로 + identity-admin 라이브) · tester-m2m 자격 경로(UD-15 · UD-16) (2026-11-20 ~ )

> **라이브 전(T076 보정 2026-11-20 — 새 절).** 설계 = `specs/003-platform-foundation/design/t076-design.md`(D1–D16 · VD-T076-1–9 + 정정 노트 13의 VD-T076-10 · 실행 순서 D14 · 끝 「정정 노트」) · 블록과 모의 하네스 = `specs/003-platform-foundation/design/t076-blocks/`(README — 파일 표 · 실행 꼴 · 하네스 사례 · 남은 위험). Vault 쪽 세 단계(O-10 · 정책 plan/apply · W-7)의 실행 꼴 · 실패 표 · 기록 칸은 §4 T076이다. 이 절은 창 순서 · 관찰 준비 · tester 디스패치 두 번 · O-9 · 세션 끝 정리 · 기록 칸이다.

- **누가 무엇을**: 운영자 블록(O-10 · W-7 · O-9)은 **사람 행동이 관문**이다 — 가려진 `Read-Host` 정지점(타자 단어)에서 멈춘다. 읽기 판정과 변경을 한 블록에 섞지 않는다(O-10은 판정만 · W-7은 상태 판정 뒤 정지점을 거쳐 쓴다 · O-9는 발급 · 파일 쓰기만). 블록은 **붙여 넣지 않고 파일로만**, 인자 없이 실행한다 — `pwsh -NoProfile -File <절대 경로>`(새 프로세스 — 변수 · env가 프로세스와 함께 사라진다 · 남는 인자가 있으면 블록이 외부 호출 0으로 멈춘다 · 모드는 정지점에서 고른다). tester 블록(L-8 · O-8 · C-8)은 tester가 컨트롤러 지시문대로만 돌린다(`Read-Host` 0 · 입력은 `param()`뿐). 실행 꼴(Git Bash · T076 보정 2026-11-20 · 리뷰 RO-04 · RO-08 · RO2-01): `chcp.com 65001 >/dev/null; pwsh -NoProfile -File '<절대 경로>' <파라미터>; echo "exit=$?"` — Bash 도구 timeout 600000(블록 최악 ≈ 565 s — O-8 · Forwarding 줄 기다림 ≤ 45 s 포함(터널 경유 port-forward 수립 10–23 s 실측 — T048 F19 · reboot-1 15.7 s) · 추론 · 기본 120 s에서 끊기면 `finally`의 revoke · port-forward 정리가 돌지 않는다) · 판정은 끝 줄과 종료 코드, 한글 줄은 증거(코드 페이지 65001이 아니면 cp949 콘솔에서 한글이 깨진다). **컨트롤러는 Vault에 로그인하지 않는다** — 정책이 설계대로인지는 O-8이 읽기 전에 `sys/capabilities-self`로 판정한다(설계 D2-6). tofu apply는 운영자만, 컨트롤러가 plan 요약을 확인한 뒤에만 한다(`.claude/rules/infra.md` 「OpenTofu」 — never apply an unreviewed plan). 에이전트 쪽 경계는 `.claude/rules/infra.md` 「Credentials」 · `.claude/agents/tester.md` 「Credentials」(UD-15).
- **블록**(디렉터리 `D:\code\joshuatech_ver2\specs\003-platform-foundation\design\t076-blocks\` — 끝 줄 · 정지점 글자의 정본은 블록과 README다. 아래는 설계 D3 · D4 · D6 · D7 요약과 블록의 끝 줄 전체 — `…`는 블록이 채운다 · T076 보정 2026-11-20 · 리뷰 C-07 · RO-06 · S-07):

  | 파일(이름) | 누가 · 단계 | 자격 | 하는 일 | 정지점(입력 순서) | 끝 줄(전체) |
  |---|---|---|---|---|---|
  | `o10-vault-audience-negative.ps1`(O-10) | 운영자 · ①-2 | 관리자 kubeconfig · 창 C port-forward | audience 없는 agent-view 토큰(`--duration=10m`)으로 e2e-reader 로그인 → **거부돼야 PASS**(VD-T076-1) | `probe`(토큰 발급 · 로그인 시도 확인 — 가려진 입력) | `o10=PASS 로그인 거부(코드 · errors 첫 줄) …` · `o10=FAIL 로그인 통과(코드 · 정책 · lease) … revoke-self <결과> …`(받은 토큰을 그 자리에서 revoke) · `o10=FAIL 판정 불가(…)` · 남는 인자 → `o10=FAIL 판정 불가(인자 <n>개 — …)`(외부 호출 0 — 정확한 글자는 블록 README · T076 보정 2026-11-20 · 리뷰 RO2-03) |
  | `w7-seed-tester-m2m.ps1`(W-7) | 운영자 · ①-5 | tofu 상태 자격(`infra/cloudflare` 출력) → Vault root 토큰 | `kv/platform/access/tester-m2m` 시드(absent → `-cas=0` · live 같음 → 건너뜀 · live 다름 · dead → 멈춤) | root 토큰(가려진 입력) → `seed`(absent일 때만) | `w7=OK absent→v1` · `w7=OK absent→v1 · 응답 유실 뒤 재판정(…)` · `w7=SKIP live-same`(재실행 기대) · `w7=STOP <요약 행>` · 남는 인자 → STOP(외부 호출 0 — 정확한 글자는 블록 README) · `cluster_name` 다름 → STOP(root 토큰을 묻기 전 · 쓰기 0 — 정확한 글자는 블록 README). 끝 줄 다음에 창 정리 안내 한 줄 — `w7=OK …` · `w7=SKIP live-same`이면 창 C 종료 · 그 밖(`w7=STOP …` · 중단)이면 창 C 유지(①-5 · T076 보정 2026-11-20 · 리뷰 RO2-02) |
  | `o9-issue-vault-jwt.ps1`(O-9) | 운영자 · ④-1(`issue`) · ④-3(`clear`) | 관리자 kubeconfig | `issue` = vault 전용 1시간 JWT 발급 · 클레임 판정 → DPAPI 파일(UD-16) · `clear` = 그 파일 삭제 | `issue` 또는 `clear`(모드 — 가려진 입력 · 인자로 고르지 않는다) | `o9 issued exp=<UTC> file=~\AppData\Local\jt-e2e\vault-e2e-reader.jwt` · `o9 cleared` · `o9 nothing-to-clear`(파일이 이미 없다 — 정상) · `o9=STOP <사유>` · 남는 인자 → STOP(외부 호출 0 — 정확한 글자는 블록 README) |
  | `l8-live-identity-admin.ps1`(L-8) | tester 1차 · ③-2 | agent-view · 무자격 curl | 증거 사다리 ⓪–⑤ dev · prod(Application revision · ES Ready · ES 스펙 · 워크로드 · `startup_check: OK` · 무헤더 401 · admin 302) | 없음(`param` — `-ExpectedRevision`) | `l8=PASS 24/24`(아니면 `l8=FAIL <k>/24` · exit 1) |
  | `o8-probe-identity-m2m.ps1`(O-8) | tester 2차 · ④-2 | agent-view(port-forward) · O-9 JWT → role `e2e-reader` | dev → prod `/health` 200 · 404 넷(`/admin/` · `/webhooks/authentik` · `/healthz` · `/ready`) | 없음(`param` — `-ExpectedSha`) | `o8=PASS 10/10`(아니면 `o8=FAIL <k>/10` · exit 1) — 앞쪽 `INFO o8 start=<UTC> nonce=<nonce>` 줄이 C-8 입력 |
  | `c8-correlate-logs.ps1`(C-8) | tester 2차 · ④-2 | agent-view(로그 읽기) | O-8 요청의 Traefik 줄 · pod 로그 대조 | 없음(`param` — `-Since` · `-Nonce`) | `c8=PASS 10/10`(아니면 `c8=FAIL <k>/10` · exit 1) |

  모의 하네스: `harness-op.ps1`(W-7 · O-9 · O-10) · `harness-tester.ps1`(L-8 · O-8 · C-8) → 전부 PASS(블록을 고치면 다시 돈다 — 실물 Vault · 클러스터 · Cloudflare에 닿지 않는다).
- **라이브 단계**(설계 D14 — 창은 UD-13 정비(Traefik 재시작 = 액세스 로그 소실)와 SUC 창(일요일 03:00–05:00 KST) 전에 연다 · C-8은 agent-view 토큰이 8h 안이고 운영자 터널이 붙어 있을 때만 돈다 · 창 A–D는 `vault-unseal.md` §0 표기).
  **기한(T076 보정 2026-11-20 · 리뷰 C-08 · RO-05)**: L-8 ③(Job · 프로브 · `-migrate` 분리 — env마다 3줄)이 읽는 migrate Job `identity-admin-migrate`는 끝난 뒤 `ttlSecondsAfterFinished` 604800 s(7일 — gitops `apps/identity-admin/base/migrate-job.yaml`)가 지나면 지워진다 — **dev ≈ 2026-11-26 19:1x KST(10:1xZ) · prod ≈ 2026-11-27 12:3x KST(03:3xZ)**(추론 — 마지막 PreSync = GP-2 · GP-3 머지 뒤 sync. 그 사이 sync가 hook을 다시 만들면 늦춰진다 · 정본은 ③-1 사전 확인). 그 뒤에 돌면 L-8이 env마다 3줄 FAIL(둘 다 지나면 `l8=FAIL 18/24` — tick 금지 · 설계 D15)이므로 라이브 창은 그 전에 연다:

  | 단계 | 창 · 주체(자격) | 실행 꼴 | 판정 · 다음 조건 |
  |---|---|---|---|
  | ①-1 준비 | 라이브 창 ① · 운영자 | 창 A 터널(`cloudflared access tcp --hostname k8s.joshuatech.dev --url 127.0.0.1:6443`) · 창 B · C · D 창 시작 체크리스트 · 창 C = 관리자 kubeconfig로 `kubectl -n vault port-forward svc/vault 18200:8200` | 창 C에 `127.0.0.1` · `[::1]` 두 줄 |
  | ①-2 O-10(관찰 — 음성 대조) | 라이브 창 ① · 운영자(창 D) | §4 T076 1 — 정지점 `probe` | 끝 줄(`o10=` 줄)을 컨트롤러에게 붙인다 — 컨트롤러는 그 줄을 본 뒤에만 plan(①-3 · ①-4)을 확인한다(T076 보정 2026-11-20 · 리뷰 RO-07). `o10=PASS 로그인 거부(…) …` → ①-3. 단 O-10 PASS는 4xx · auth 없음만 본다 — 컨트롤러는 끝 줄의 errors 첫 줄이 audience 거부인지 본다(다른 4xx 사유면 VD-T076-1 미판정 · 멈춤 — T076 보정 2026-11-20 · 블록 README §8). 그 밖이면 **여기서 멈춘다** — 정책 · 시드로 가지 않는다(§4 T076 실패 표) |
  | ①-3 정책 plan | 라이브 창 ① · 운영자(창 D) | §4 T076 2 — `tofu -chdir=D:/code/joshuatech_ver2/infra/vault plan "-out=t076.tfplan"` | 요약(리소스 주소 · 개수)을 컨트롤러에게 붙인다 |
  | ①-4 확인 → apply → plan 파일 삭제 | 컨트롤러 → 운영자(창 D) | §4 T076 2 — `tofu -chdir=D:/code/joshuatech_ver2/infra/vault apply t076.tfplan` → plan 파일 삭제 → `Env:VAULT_*` 제거 | 컨트롤러의 「plan 확인됨(in-place update 2 · 그 밖 0)」 줄 **뒤에만** apply · 기대 `0 added, 2 changed, 0 destroyed` |
  | ①-5 W-7 | 라이브 창 ① · 운영자(창 D) | §4 T076 3 — 정지점 root 토큰 → `seed` | `w7=OK absent→v1`(재실행이면 `w7=SKIP live-same` — 그 밖은 §4 T076 실패 표). 그다음 창 정리는 끝 줄로 가른다(T076 보정 2026-11-20 · 리뷰 C-07 · RO-03 · RO2-02): `w7=OK …` · `w7=SKIP live-same`이면 끝 줄의 창 정리 안내(`창 정리(T076 — 런북 bootstrap.md §3 T076 ①-5): …` — 창 C만 닫는다)를 따른다 — 창 A 터널 · 창 D는 유지(②-3 · ④-1 · ④-3 · ⑤에 쓴다) · `w7=STOP …`이면 창 C를 닫지 않는다(블록도 그 안내 `창 정리(T076 — 런북 bootstrap.md §4 T076 실패 표): …`를 낸다 — 실패 표 조치(재실행 · 버전 이력 · `cluster_name` 조사)에 18200이 필요하다) |
  | ②-1 agent-view 재발급 | 라이브 창 ② · 운영자 → 컨트롤러 | 평소 꼴 그대로 — `kubectl create token agent-view -n kube-system --duration=8h` → `$HOME\.kube\agent-view.yaml`. **`--audience`를 붙이지 않는다**(UD-16 · 비판 B-01 — 8h 토큰은 Vault 자격이 아니다) | 컨트롤러 `kubectl auth whoami` = `system:serviceaccount:kube-system:agent-view` · 만료(UTC) 기록 |
  | ②-2 svc-verify 세션 | 라이브 창 ② · 운영자 | `oci session authenticate --profile-name svc-verify --region ap-chuncheon-1`(1 h — 플랫폼 하네스의 OCI 행) | 세션 유효(만료 시각 기록) |
  | ②-3 O-7(키 이름 — 값 0) | 라이브 창 ② · 운영자(창 B · 관리자 kubeconfig) | 아래 「O-7」 — dev · prod 둘 다 | env마다 2줄(`identity-admin-env` 11키 · `identity-admin-migrate` 1키) → 출력을 컨트롤러에게(컨트롤러가 tester 1차에 넘긴다 — 설계 D12 ⑥) |
  | ③-1 디스패치 준비 | 컨트롤러 | arm64 binfmt 등록(설계 D9 선행 — 근거 줄 「installing: arm64 OK」 + emulators의 `qemu-aarch64`) · `git -C D:/code/platform-gitops fetch` → `rev-parse origin/main` = `-ExpectedRevision` · 배포 이미지를 만든 모노레포 main 커밋 = `-ExpectedSha` · **사전 확인 둘**(T076 보정 2026-11-20): ⓐ migrate Job(리뷰 C-08 · RO-05) — agent-view로 `kubectl --kubeconfig ~/.kube/agent-view.yaml -n jt-dev get job identity-admin-migrate -o jsonpath='{.status.completionTime}'` · 같은 명령 `-n jt-prod` → 완료 시각 둘 기록 ⓑ 같은 이미지(리뷰 RO-07) — `git -C D:/code/platform-gitops show origin/main:apps/identity-admin/overlays/dev/kustomization.yaml` · `…/overlays/prod/kustomization.yaml`의 `images:` digest 대조(`-ExpectedSha` 하나로 dev · prod 둘을 판정한다) | 값 둘 확정 · ⓐ 둘 다 있음 · ⓑ 같음. ⓐ Job이 없으면(NotFound — TTL이 지났다) **디스패치 전에 사용자 결정**: 운영자 수동 Sync로 PreSync 재실행(= migrate 재실행 · 라이브 변경) 또는 L-8 ③ Job 줄을 편차로 적고 gitops 렌더로 대신. ⓑ digest가 다르면 사용자 결정. 라이브 창 동안 gitops main 머지 0(머지가 끼면 ③-1을 다시 — `-ExpectedRevision` · 이미지가 바뀐다 · T076 보정 2026-11-20 · 리뷰 RO2-04) |
  | ③-2 tester 1차(Vault 능력 0) | 컨트롤러 → tester | 설계 §7 지시문 골격. 순서(T076 보정 2026-11-20 · 리뷰 RO-09 — ②-2 svc-verify 세션 1 h 안에 OCI 행이 돌게): ⓐ `tests/platform/run-platform-tests.ps1`(cluster · ingress · data · kafka — 맨 먼저 · 러너가 infra 단계의 [plan] 기준선 FAIL(운영자 OCI 자격 · `TF_VAR_budget_alert_email`)로 KUBECONFIG 게이트 앞에서 멈추면 라이브 파일 다섯(cluster · data · ingress · kafka · reboot)을 러너와 같은 꼴(`KUBECONFIG` = agent-view · `pwsh -NoProfile -ExecutionPolicy Bypass -File <파일>`)로 직접 — T075 · T076 실측 · T076 보정 2026-11-23) → ⓑ L-8(`-ExpectedRevision` · ⑤ 무헤더 포함 — 실행 꼴은 위 「누가 무엇을」: `chcp.com 65001` 접두 · `echo "exit=$?"` · 판정은 끝 줄과 종료 코드 · 리뷰 RO-04) → ⓒ D9 ①–④(템플릿 하네스 `-v` — 10분을 넘을 수 있어 배경 실행(설계 D9 ①) · 보존 트리 pytest · arm64 이미지 · identity-admin 스위트) · O-7 출력 확인. Bash 도구 timeout 600000(블록 최악 ≈ 565 s — O-8 · Forwarding 줄 기다림 ≤ 45 s 포함 · 리뷰 RO-08 · RO2-01) | 보고(글)를 컨트롤러가 `specs/003-platform-foundation/research/<라이브 날짜>-e2e-us6-t076.md`에 저장. FAIL이 있으면 아래 「실패 갈래」 ③-2로 먼저 가른다(환경 원인 / 제품 · 구성) |
  | ④-1 O-9 `issue` | 운영자(창 D) | `pwsh -NoProfile -File D:\code\joshuatech_ver2\specs\003-platform-foundation\design\t076-blocks\o9-issue-vault-jwt.ps1`(인자 없이) → 정지점에 `issue` | `o9 issued exp=<UTC> file=~\AppData\Local\jt-e2e\vault-e2e-reader.jwt` — `exp`를 컨트롤러에게(1시간 창이 열린다). `o9=STOP …`이면 아래 「실패 갈래」 |
  | ④-2 tester 2차(`exp` 전) | 컨트롤러 → tester(Claude Code tester만 — Codex tester는 O-8을 SKIP으로 보고한다 · `.claude/agents/tester.md` 「Credentials」) | O-8(`-ExpectedSha`) → C-8(`-Since` · `-Nonce` = O-8 출력 `INFO o8 start=<UTC> nonce=<nonce>`) — 실행 꼴은 위 「누가 무엇을」(`chcp.com 65001` 접두 · `echo "exit=$?"`) · Bash 도구 timeout 600000(O-8 최악 ≈ 565 s — Forwarding 줄 기다림 ≤ 45 s 포함 · T076 보정 2026-11-20 · 리뷰 RO-04 · RO-08 · RO2-01 · rv2C-05) | `o8=PASS 10/10` · `c8=PASS 10/10` · 둘 다 exit 0. 실패면 블록 출력 그대로 FAIL — 컨트롤러가 원인을 본 뒤 같은 1시간 안에서 다시 디스패치(설계 D13 · 재시도 방식은 바꾸지 않는다 · C-8 원인 후보는 아래 「실패 갈래」) |
  | ④-3 O-9 `clear` | 운영자(창 D) | ④-1과 같은 명령(인자 없이) → 정지점에 `clear` | `o9 cleared`(파일이 이미 없으면 `o9 nothing-to-clear` — 정상). `o9=STOP …`이면 아래 「실패 갈래」 ④-3(T076 보정 2026-11-20 · 리뷰 RO2-03) |
  | ⑤ 기록 · 세션 끝 정리 | 컨트롤러 · 운영자 | 아래 「세션 끝 정리」 · 「기록 칸」 · build-notes 「## T076」 · 학습 로그 `content/tmp/003-t076/` | 정리 확인 줄 · tick 조건(설계 D15 — §1 합격선 전부 PASS · SKIP · 편차가 §1 표 그대로) |

- **O-7(②-3 · 운영자 — 키 이름만 · 값 0 · §3 T075 O-7과 같은 명령을 dev · prod 둘 다 — T075에서는 prod가 기록되지 않았다)**:

  ```powershell
  $kc = "$HOME\.kube\joshuatech-admin.yaml"
  kubectl --kubeconfig $kc -n jt-dev get secret identity-admin-env identity-admin-migrate -o go-template='{{range .items}}{{.metadata.name}}:{{range $k,$v := .data}} {{$k}}{{end}}{{"\n"}}{{end}}'
  kubectl --kubeconfig $kc -n jt-prod get secret identity-admin-env identity-admin-migrate -o go-template='{{range .items}}{{.metadata.name}}:{{range $k,$v := .data}} {{$k}}{{end}}{{"\n"}}{{end}}'
  ```

  기대(env마다 — T075 L11 dev 기록과 같은 이름): `identity-admin-env:` 11키(`AUTHENTIK_API_TOKEN` · `AUTHENTIK_ISSUER` · `AUTHENTIK_JWKS_URL` · `AUTHENTIK_WEBHOOK_SECRET` · `DATABASE_URL` · `DRAGONFLY_URL` · `KAFKA_PASSWORD` · `OPENFGA_PRESHARED_KEY` · `OPENFGA_STORE_ID` · `SECRET_KEY` · `SENTRY_DSN`) · `identity-admin-migrate:` 1키(`DATABASE_OWNER_URL`).
- **세션 끝 정리**(⑤ · 운영자 — `.claude/rules/infra.md` 「`jt-ops` key rules」 · `vault-unseal.md` §0 창 종료 체크리스트). 창 C(18200)가 아직 열려 있으면(①-5 전에 멈춤 — ①-2 `o10=PASS` 아님 · ①-3 plan 다름 / `w7=STOP …` 실패 표 조치 — §4 T076 실패 표 / ④-2 capabilities-self 뒤 plan) 지금 닫는다(Ctrl+C) — 정상 흐름에서는 ①-5 W-7(`w7=OK …` · `w7=SKIP live-same`) 뒤 창 정리 안내로 이미 닫혔다(T076 보정 2026-11-20 · 리뷰 RO2-02 · 2026-11-21 · 리뷰 r2 V2-02). JWT 파일을 지워도(④-3 clear) 이미 복사된 JWT 사본은 exp까지 유효하다 — 실제 노출 창은 발급 `--duration`(지금 1시간 · UD-16)이다(「1회용」 정의는 아래 기록 칸 UD-16 행 · T076 보정 2026-11-20 · 리뷰 S-03):

  ```powershell
  Test-Path "$env:LOCALAPPDATA\jt-e2e\vault-e2e-reader.jwt"     # False — ④-3 뒤(True면 O-9를 인자 없이 다시 돌려 정지점에 clear · 그래도 True면 아래 실패 갈래 ④-3의 직접 삭제(-Force) · 그래도 True면 멈추고 보고)
  Test-Path D:\code\joshuatech_ver2\infra\vault\t076.tfplan      # False
  Test-Path "$env:USERPROFILE\.vault-token"                       # False
  Remove-Item Env:VAULT_TOKEN, Env:VAULT_ADDR -ErrorAction SilentlyContinue
  Get-Process kubectl -ErrorAction SilentlyContinue | Select-Object Id, StartTime, CommandLine   # 0줄 — 남았으면 시작 시각 · 명령 줄로 무엇인지 본 뒤 Stop-Process -Id <Id>(끊긴 tester 블록의 port-forward 등 · 리뷰 RO-08)
  # 창 A 터널 리스너 종료 뒤 캐시 토큰 삭제
  Get-Process cloudflared -ErrorAction SilentlyContinue | Select-Object Id, StartTime   # 0줄 — 남았으면 시작 시각을 본다(이전 세션에서 남은 터널도 여기서 보인다 · T076 실측 2026-11-23 — T075 세션 터널이 3일 남아 있었다) → 그 창에서 Ctrl+C 또는 Stop-Process -Id <Id>
  Remove-Item "$env:USERPROFILE\.cloudflared\*-token*" -ErrorAction SilentlyContinue
  ```

- **실패 갈래**(값 · 쿠키 · JWT · 토큰은 어디에도 붙이지 않는다 — Vault 쪽 세 단계의 실패 표는 §4 T076):
  - **①-2 O-10이 PASS가 아니다**: 정책 · 시드로 가지 않는다(§4 T076 실패 표). 로그인 통과(FAIL)면 사용자에게 보고한다 — 8h kubeconfig 토큰이 이미 Vault 자격이라는 뜻이다(VD-T076-1). `o10=PASS`여도 errors 첫 줄이 audience 거부가 아니면(다른 4xx 사유) 같다 — VD-T076-1 미판정 · 멈추고 사용자 판정(①-2 판정 칸 · T076 보정 2026-11-20).
  - **①-3 plan 요약이 기대와 다르다**: apply하지 않고 plan 파일을 지운 뒤 컨트롤러 · 사용자 판정(§4 T076 실패 표).
  - **①-5 W-7이 멈췄다(`w7=STOP …` — live 다름 · dead · 판정 불가 · 꼴 판정 FAIL · `cluster_name` 다름 · 남는 인자 — 행마다 조치는 §4 T076 실패 표)**: 덮어쓰지 않는다 — 사용자 판정(회전 = T084). 창 C는 닫지 않는다 — 실패 표 조치(재실행 · 버전 이력 · `cluster_name` 조사)가 18200을 쓴다(블록의 창 정리 안내도 같다 · T076 보정 2026-11-20 · 리뷰 RO2-02). tester 2차는 W-7이 끝날 때까지 디스패치하지 않는다(1차는 Vault와 무관하므로 돌 수 있다).
  - **③-2 tester 1차 FAIL — FAIL 사유로 먼저 가른다(블록 이름으로 가르지 않는다 · T076 보정 2026-11-20 · 리뷰 RO-07 · RO2-04)**: ⓐ 환경 원인 — svc-verify 세션 만료 · agent-view 만료 · Bash 도구 시간 초과 · 터널 · API 일시 오류(FAIL 사유가 `kubectl get … 실패(exit=… · <오류 첫 줄>)`이고 오류 첫 줄이 `TLS handshake timeout` · `i/o timeout` · `Unable to connect to the server` 꼴 — T048 예행: 이 경로의 kubectl 호출은 6–8번에 한 번꼴로 10 s 근처 TLS 핸드셰이크 시간 초과) · ③-1 뒤 gitops main 이동(L-8 ⓪ 줄이 revision만 다르고 나머지 PASS — 컨트롤러가 ③-1을 다시(`fetch` · `rev-parse origin/main` · overlays digest 대조) 한 뒤 L-8만 다시) — 이면 원인을 걷어낸 뒤(운영자가 세션 · 토큰 갱신 · 창 A 터널 확인) 그 줄만 다시 돌리고 2차(④)로 간다 ⓑ 제품 · 구성 FAIL — L-8 · D9 ①–④가 응답을 받았는데 값이 기대와 다르다 — 이면 보고 그대로 두고 O-9(④-1 — 자격 발급)로 가지 않는다 — 컨트롤러가 원인을 본 뒤 사용자 결정(설계 D15 — tick 금지). 템플릿 하네스는 고치지 않는다(T072 닫힘) — 저장소 안 루트에서 돌지 않으면 루트를 저장소 밖으로 옮겨 다시 돌고 편차로 적는다(VD-T076-7). uv 숙성 창 표류로 빨강이면 FAIL로 보고하고 판 차이(uv.lock)를 기록한다(설계 D9).
  - **④-1 O-9가 `o9=STOP …`으로 끝났다**: 대개 파일 쓰기 0(기존 파일 그대로 — 되읽기 불일치면 블록이 지웠다). 단 `o9=STOP 파일 쓰기 도중 중단(파일이 바뀌었을 수 있다 — 다시 issue 또는 clear)`이면 파일이 바뀌었을 수 있다 → 인자 없이 다시 돌려 정지점에 `issue`(또는 `clear`)(T076 보정 2026-11-20 · 리뷰 RO2-03 · rv2C-01). 출력을 컨트롤러에게 붙이고 사람이 판정한다(클레임 · kubectl 발급 오류 — 정확한 글자는 블록 README). 남는 인자 → STOP(외부 호출 0)이면 인자 없이 다시 돌린다(T076 보정 2026-11-20 · 리뷰 S-07).
  - **④-2 O-8이 「운영자 O-9 필요」 · JWT 만료로 멈췄다**: 운영자가 ④-1을 다시 돌린 뒤 같은 지시문으로 다시 디스패치한다.
  - **④-2 O-8이 `STOP Vault port-forward 의 Forwarding 줄(정확히 한 줄 127.0.0.1:<포트> -> 8200)을 45 s 안에 얻지 못했다(작업 Running · 출력 없음) — JWT 를 보내지 않았다`로 멈췄다**(다음 줄 `o8=FAIL 0/10` · exit=1): 터널 경유 port-forward 수립 지연(환경 — T048 F19 10–23 s) · JWT 전송 0 · Vault 토큰 0 → 운영자가 창 A 터널을 확인한 뒤 같은 1시간 안에서 다시 디스패치한다. 괄호가 `작업 Running · 출력 없음`이 아니면(작업이 끝났다 · 마지막 줄이 오류 · Forwarding 줄 꼴 아님) 지연이 아니다 — 출력 그대로 컨트롤러가 원인을 본다(T076 보정 2026-11-20 · 리뷰 RO2-01).
  - **④-2 O-8이 권한 판정(`sys/capabilities-self`)에서 멈췄다**: 블록은 자격을 읽지 않았다 — 정책이 설계와 다르다(VD-T076-9). ①-3과 같은 plan으로 drift를 본 뒤 사용자 판정(창 C가 이미 닫혔으면 ①-1의 창 C 명령으로 다시 열어 `127.0.0.1` · `[::1]` 두 줄을 본 뒤 창 D에서 plan — T076 보정 2026-11-20 · 리뷰 RO2-02).
  - **④-2 O-8 판정 FAIL(404 꼴 · `/health` 판정)**: 블록 출력 그대로 FAIL — tick 금지. 컨트롤러가 원인(VD-T076-2 · 6 — Ingress · 라우터 · 기준값)을 본 뒤 같은 1시간 안에서 다시 디스패치하거나 사용자 결정.
  - **④-2 C-8 FAIL(대조)**: 블록 출력 그대로 FAIL — tick 금지. 원인 후보(T076 보정 2026-11-20 · 리뷰 C-03 · RO-07): ⓐ VD-T076-4 어긋남 — 상류 `X-Request-ID`가 pod 로그 `request_id`로 전달되지 않으면 health 대조 키 줄(`<nonce>-<env>-health`)이 없어 c8 FAIL이다(C-8 pod 판정은 request_id 대조 · 대조 키 필수 — 설계 VD 표의 「기록만」보다 강하다) → 다시 돌려도 같다 · 사용자 결정 ⓑ O-8과 C-8 사이 identity-admin pod 교체(그 요청을 받은 pod의 로그가 사라진다) ⓒ Traefik 재시작(액세스 로그 소실 — UD-13 정비 · 창 조건) ⓓ VD-T076-2(404 넷이 「라우터 없음」이 아니다 — Ingress · 라우터 조사). ⓑ · ⓒ면 같은 1시간 안에서 O-8부터 다시 디스패치한다.
  - **④-3 O-9가 `o9=STOP clear 도중 중단(파일이 남았을 수 있다 — 직접 확인)` · `o9=STOP clear 실패(파일이 남아 있다 — 직접 지운다)`로 끝났다**: 창 D에서 `Test-Path "$env:LOCALAPPDATA\jt-e2e\vault-e2e-reader.jwt"` → True면 O-9를 인자 없이 다시 돌려 정지점에 `clear`를 한 번 더 → 그래도 True면 `Remove-Item -LiteralPath "$env:LOCALAPPDATA\jt-e2e\vault-e2e-reader.jwt" -Force`(읽기 전용 · 숨김 속성도 지운다 — 내용은 열지 않는다 — 읽기 · 복사 · 복호 0) → `Test-Path`가 False인지 확인한다 → 그래도 True면 멈추고 컨트롤러 · 사용자에게 보고한다(사본은 exp까지 유효 — 아래 노출 의심 갈래와 같은 판단). 끝 줄 · 직접 삭제 여부 · False 확인은 기록 칸 ⑤에 적는다(T076 보정 2026-11-20 · 리뷰 RO2-03 · rv2C-01 · 2026-11-21 · 리뷰 r2 V2-03).
  - **노출 의심**(자격 · JWT · Vault 토큰이 출력 · 파일 · 보고에 보인다): 즉시 멈추고 O-9를 인자 없이 돌려 정지점에 `clear`(④-3)를 입력한 뒤 사용자에게 보고한다. 회전은 운영자다(`tester-m2m` = T084 회전 매트릭스). JWT는 vault audience 전용(K8s API 불가)이지만 파일을 지워도 이미 복사된 사본은 exp(발급 뒤 1시간)까지 유효하다 — 더 빨리 무효로 하는 수단(Vault 쪽 — role `e2e-reader` 일시 제거 또는 bound SA 변경 → 사본 JWT 로그인 차단(agent-view에 묶인 Vault role은 `e2e-reader` 하나 — `infra/vault/roles.tf`) · 이미 나간 Vault 토큰은 운영자 revoke(`token_ttl` 3600 s지만 갱신하면 `token_max_ttl` 14400 s(4h)까지 산다 — `infra/vault/roles.tf`) / K8s 쪽 — agent-view SA 재생성(컨트롤러 · tester가 쓰는 agent-view 토큰도 모두 죽는다) · 둘 다 추론 · 운영자 변경)은 사용자 판정(T076 보정 2026-11-20 · 리뷰 S-03 · S2-03).
- **기록 칸**(실행 뒤 컨트롤러가 채운다 — 날짜 · 시각(KST, Z 병기) · 값 · 토큰 · JWT · 쿠키 · IP · client_id는 적지 않는다):

  | 항목 | 값 |
  |---|---|
  | ①-1 — 터널 · 창 C 수립 시각 | 2026-11-23 — 터널(6443) = 2026-11-20 13:54:53 KST에 띄운 cloudflared가 그대로 떠 있었다(T075 세션 끝 정리에서 빠진 것 — ⑤에서 발견 · 오늘 창들이 그 리스너를 썼다) · 창 C 10:28:05 KST(01:28:05Z — §4 T076 기록 칸 「사전」) |
  | ①-2 – ①-5 — §4 T076 기록 칸(O-10 · plan/apply · W-7) | §4 T076 기록 칸(2026-11-23 — O-10 `o10=PASS`(403 audience 거부) · plan/apply in-place 2 · W-7 `w7=OK absent→v1`) |
  | ②-1 — agent-view 재발급 시각 · 만료(UTC) · `auth whoami` | 2026-11-23 02:04:27Z(11:04:27 KST — 토큰 iat) · 만료 **2026-11-23T10:04:27Z**(19:04:27 KST · 수명 28800 s) · `auth whoami` = `system:serviceaccount:kube-system:agent-view` · aud = K3s 기본 둘(vault 없음 — UD-16) · 운영자 로컬 갱신(`--duration=8h` · `--audience` 없음 · `RESULT=RENEWED; EXIT=0`) |
  | ②-2 — svc-verify 세션 시각 · 만료 | 11:0x KST(`Completed browser authentication process!`) · 만료 `Session is valid until 2026-11-23 12:05:10`(KST — 컨트롤러 `oci session validate` exit 0) · 순서는 ②-3 뒤(세션 1 h를 tester 1차 OCI 행에 — OCI 행 11:14–11:17 KST) |
  | ②-3 O-7 dev · prod — 키 이름(값 0) | dev · prod 같음 — `identity-admin-env: AUTHENTIK_API_TOKEN AUTHENTIK_ISSUER AUTHENTIK_JWKS_URL AUTHENTIK_WEBHOOK_SECRET DATABASE_URL DRAGONFLY_URL KAFKA_PASSWORD OPENFGA_PRESHARED_KEY OPENFGA_STORE_ID SECRET_KEY SENTRY_DSN`(11) · `identity-admin-migrate: DATABASE_OWNER_URL`(1) |
  | ③-1 — binfmt 근거 줄 · `-ExpectedRevision` · `-ExpectedSha` · migrate Job 완료 시각(dev · prod) · overlays digest 같음 | `installing: arm64 OK` · emulators `qemu-aarch64` · `-ExpectedRevision` = `cb3ba13615913da1a47f6ff2f2d11a38350eeded` · `-ExpectedSha` = `9fd9f2c766059f1f4f0ab87718156ff3a6c0964d`(그 digest를 낸 봇 PR #60의 원천 커밋) · migrate Job 완료 dev 2026-11-19T10:11:43Z · prod 2026-11-20T03:34:04Z(ttl 604800 — 기한 dev 11-26 19:11 · prod 11-27 12:34 KST) · overlays `images:` digest dev = prod(`sha256:faf55a57…57dd`) |
  | ③-2 tester 1차 — 시각 · 결과 요약 · 보고 파일 | 11:11:34–11:37:44 KST · AC1–AC4 · AC5(로그) PASS — 템플릿 하네스 949 passed · skipped 0 · 생성물 165 · arm64 `linux/arm64 10001:10001` · identity-admin 521 · AC3 대리 측정 relay call 2.26 s · AC5 OTLP SKIP · AC6 1차 몫 `l8=PASS 24/24` · O-7 일치 · data env-1 PASS · 무헤더 401(편차 6) · 러너 = infra [plan] 기준선 FAIL → 라이브 파일 직접 96 PASS · 0 FAIL · 11 SKIP · 제품 · 구성 FAIL 0 · 보고 `specs/003-platform-foundation/research/2026-11-23-e2e-us6-t076.md` |
  | ④-1 O-9 `issue` — `o9 issued exp=` 줄 · `INFO aud 꼴=` 줄(VD-T076-10 — K3s TokenRequest 단일 audience 직렬화: 문자열 · 배열) | `INFO aud 꼴=배열(VD-T076-10 관찰 — …)` · `o9 issued exp=2026-11-23T03:50:33Z file=~\AppData\Local\jt-e2e\vault-e2e-reader.jwt`(발급 ≈ 11:50:33 KST) |
  | ④-2 tester 2차 — `INFO o8 start=` 줄 · `o8=` 줄 · `c8=` 줄 · exit 코드 · 재디스패치 횟수 | `INFO o8 start=2026-11-23T02:51:51Z nonce=t076-20261123T025251Z-3c97b0 — C-8 입력(-Since · -Nonce) …` · `o8=PASS 10/10` exit 0(11:52:36–11:53:11 KST) · `c8=PASS 10/10` exit 0(11:54:19–11:54:33 KST) · 재디스패치 0 · `INFO vault token revoked(204)` · 권한 관문 줄 = 설계(VD-T076-9) |
  | ④-3 O-9 `clear` — `o9 cleared` 또는 `o9 nothing-to-clear` 줄 | `o9 cleared`(12:0x KST) |
  | ⑤ 세션 끝 정리 — JWT 파일(④-3이 `o9=STOP clear …`였으면 그 끝 줄 · 직접 삭제 여부) · plan 파일 · `.vault-token` 없음 · 창 C(①-5에서 닫지 않았으면 닫은 시각) · 남은 `kubectl` 0 · 터널 · 캐시 토큰(T076 보정 2026-11-20 · 리뷰 RO2-02 · RO2-03) | 2026-11-23 — JWT 파일 False(④-3 `o9 cleared`) · plan 파일 False · `.vault-token` False · `Env:VAULT_*` 제거 · 창 C = ①-5 뒤 닫힘(10:49–11:07 KST) · `kubectl` 0줄 · 캐시 토큰 `*-token*` 삭제 → 0 · **터널 = T075 세션(2026-11-20 13:54:53 KST)부터 떠 있던 cloudflared(6443)** — 운영자 정리 확인 뒤 컨트롤러가 리스너 조회 · 프로세스 시작 시각으로 발견 → 운영자 정지 · 컨트롤러 확인 12:32:58 KST(03:32:58Z — cloudflared 0 · 6443 리스너 0 · 토큰 파일 0) · 세션 끝 블록에 `Get-Process cloudflared` 줄을 더했다(T076 보정 2026-11-23) |
  | UD-16 마무리 결정(1회용 전환 여부 — `/finish` 전 · 사용자): 「1회용」 = 짧은 `--duration`(예: 10–15분 · tester 2차 직전 발급) + 사용 뒤 운영자 clear — JWT 사본은 exp까지 유효하므로 파일 삭제만으로는 1회용이 아니다(리뷰 S-03). 바꾸면 ④-2 재디스패치 갈래(같은 1시간 안 재시도)와 O-9 발급 횟수도 바뀐다(T076 보정 2026-11-20 · 리뷰 RO-11) | 미정 — `/finish` 전 사용자 결정(이번 창: 1시간 JWT 발급 1회 · tester 2차 1회 · 끝나고 clear) |
  | 실패 갈래 · 재시도를 썼다면(무엇 · 왜 · 사용자 확인 시각) | 실패 갈래 0 · 재디스패치 0. 실행 꼴 보완 둘 — ③-2 ⓐ 러너 대신 라이브 파일 직접(러너가 infra [plan] 기준선에서 멈춤 — T075 선례 · 위 ③-2 행 보정) · 창 ② 순서 ②-1 → ②-3 → ②-2(svc-verify 1 h) |

### T080 — Authentik 2026.11.0(G1 내부 배포 → G2 전 bootstrap 정리 → G2 `auth.joshuatech.dev` 공개) · kv 시드 · 관리 설정 · 정리 · VD-T080-ip (2026-12-04 ~ )

> **라이브 전(커밋 ② — 블록 · 모의 하네스 · 이 절).** 설계 = `specs/003-platform-foundation/design/t080-design.md`(커밋 ①′ — D7 블록 · D9 라이브 절차 L0–L19 · 정리 LX0–LX11 · §5-2 정리 순서 · D10 G2 관문 · D11 G2 뒤 점검) · 블록과 모의 하네스 = `specs/003-platform-foundation/design/t080-blocks/`(README — 블록 표 · 끝 줄 정본 · 쓰임 · 판정 셋 · 클립보드 규칙 · 하네스 · 라이브에서만 확인되는 것 · Authentik 2026.11.0 원문 근거). 판 = **Authentik 2026.11.0**(사용자 결정 Q2′ — 2026.8.7 명령 · 값은 이 절에 싣지 않는다). 시드 · 정리 기록 칸(경로 · 판 · 시각 — 값 0)은 §4 T080(커밋 ③)이다. 이 절은 창 · L-단계 · LX-단계별 블록 · 창 D 체크리스트 · 실패 표 · 세션 끝 정리다. gitops PR 넷(PR-A G1 · PR-C sourceRepos · PR-D bootstrap 정리 · PR-B G2)의 순서 · 관문 · 머지 선행은 설계 D8 · D10이다.

- **누가 무엇을**: 운영자 블록(R · W · RV · S0 · S1 · P · X · X2)은 **사람 행동이 관문**이다 — 가려진 `Read-Host` 정지점(root 토큰 · `seed` · `apply` · `reveal` · `probe` · `revoke` · `purge` · `rollback` · `destroy`)에서 멈춘다. 읽기 판정과 변경을 한 블록에 섞지 않는다(판정 = R · S0 · V `g1` · `g2` · `ip` · `x` · `ak-ip` / 쓰기 · 측정 = W · S1 · X · X2 · P `probe` · V `ip-probe` / 꺼내기 = RV). 블록은 붙여 넣지 않고 **파일로만 · 블록마다 새 창 D(새 프로세스)**로 돌린다 — env로 주는 것은 비밀 아닌 인자뿐이고 비밀은 정지점에서만 받는다. 블록 V는 컨트롤러(에이전트 — agent-view)만 돌린다(에이전트는 Vault에 로그인하지 않는다 — `.claude/rules/infra.md` 「Credentials」). LX7(비밀번호 교체)과 LX8(psql)은 블록이 아니라 운영자 손이다. 판정은 **끝 줄**(늘 마지막 줄 — 그 바로 위 줄은 블록의 창 종료 체크리스트 · X `INFO revoked-at`(PASS) · `INFO now`(첫 관문 `STOP token-unrecognized`) · X2 `INFO put-at` · V `INFO revision` · `INFO other-marker-lines`(`ak-ip` 분류 끝 줄)는 끝 줄 바로 앞 줄)이고 판정 셋은 `WAIT`(과도 — 정해진 간격 뒤 다시) · `FAIL`(확정 실패 — 멈추고 보고) · `STOP`(사람 판단 — 다음 단계 금지)이다. 예외 하나 — 블록 V `g1`의 `[env] <분류> → S0`(README §3). 끝 줄 · 정지점 글자의 정본은 블록과 README §4다.
- **쓰임(설계 D7-1 · C-14)**: S0 = L9 · LX5 · S1 = L9 · RV = L11 · LX7 · P = `probe`만(L16). **LX6 뒤에는 S0 · S1을 쓰지 않는다**(bootstrap 토큰이 Authentik에서 지워져 `STOP token-unrecognized`가 기대 — 보안 사건 아님 · LX9 뒤면 `FAIL kv-read(exit=<rc>)`) · **LX9 뒤에는 RV를 쓰지 않는다**(`rv=FAIL read(exit=<rc>)` — 키가 없다). 정리 뒤(LX8 뒤) 관리 UI가 필요하면 akadmin 새 비밀번호(운영자 비밀번호 관리자 — U-5)로 port-forward UI에 들어가고(G2 뒤에는 Access 뒤 `/if/admin/`) **끝에 로그아웃한다** — L11 · LX7 · 정리 뒤 UI 로그인 공통(2026.11.0은 비밀번호를 바꿔도 세션을 끊지 않는다).
- **실행 꼴(창 D — 설계 D7-1)**: `$env:<이름>='<값>'; pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\<파일>'` — `<모노레포 절대 경로>` = 커밋 ②가 든 모노레포 체크아웃의 절대 경로다(상대 경로로 치지 않는다 — 상대 꼴은 창이 선 checkout · worktree의 블록을 돌린다 · 검토된 블록 = 커밋된 파일). 아래 표의 명령도 모두 이 꼴이다. 블록 V는 컨트롤러가 agent-view kubeconfig로 같은 꼴을 돌린다(`$env:KUBECONFIG="$env:USERPROFILE\.kube\agent-view.yaml"` — 단일 파일 · 에이전트 셸이 Git Bash면 `chcp.com 65001 >/dev/null`을 앞에 두고 같은 env를 셸 문법으로). 끝 줄을 컨트롤러에게 붙이고(값 · 토큰은 출력에 없다) 그 창을 닫는다.
- **창**(`vault-unseal.md` §0 창 표기 · 설계 D7-1):

  | 창 | 무엇 | 언제 | 명령 · 확인 |
  |---|---|---|---|
  | A | cloudflared 터널(관리자 경로) | 세션 처음 → 끝 | `cloudflared access tcp --hostname k8s.joshuatech.dev --url 127.0.0.1:6443` |
  | B | 관리자 kubectl(운영 — 관찰 · psql · ES 삭제) | L0(VD-T080-rbac — 읽기만) · L10 · LX4 · LX8 | `$kc = "$env:USERPROFILE\.kube\joshuatech-admin.yaml"` · `kubectl --kubeconfig $kc …`(내장 명령 — psql은 아래 「L10 · LX8 psql」 꼴 · 플러그인 이름 앞에는 플래그를 두지 않는다) |
  | C · C′ | port-forward(관리자 kubeconfig) — 블록 R · W · RV는 Vault 하나(블록 글자의 「창 C」) · 블록 S0 · S1 · X · X2는 둘(블록 글자의 「창 C」 = Authentik · 「창 C′」 = Vault) · LX7 브라우저는 Authentik 하나 · 블록 P · V는 0 | 블록을 돌리는 동안 — 블록의 창 종료 줄이 닫을 때를 말한다 | Vault: `kubectl --kubeconfig $kc -n vault port-forward svc/vault 18200:8200`(`127.0.0.1` · IPv6 루프백 두 줄) · Authentik: `kubectl --kubeconfig $kc -n identity port-forward --address 127.0.0.1 svc/authentik-server <포트>:9000`(`Forwarding from 127.0.0.1:<포트> -> 9000` — `<포트>` = 1000–65535의 빈 포트 · 블록의 `JT_AK_PF_PORT` · LX7 브라우저 URL `http://127.0.0.1:<포트>/`) |
  | D | 블록 실행(비밀 취급) | 블록마다 새 창 | 아래 「창 D 체크리스트」 |

  - **블록 끝의 창 종료 줄은 그 블록만 보고 말한다 — LX 연속 단계에서는 다음 단계가 쓰는 port-forward를 닫지 않는다**: LX5 ② S0 → LX6 X(창 C · C′) · LX6 X → LX7 ① RV(창 C′ — X 끝 줄은 C′를 닫으라고 한다) · LX7 ② – ⑦ UI(창 C) · LX9 ① R → ② X2(창 C · C′ — R 끝 줄의 「창 C」 종료는 건너뛴다) · X2 → LX10 R(창 C′)에서는 닫지 말고 이어 쓴다(닫았으면 `WAIT vault-unreachable` · `WAIT port-forward-not-running` · UI 끊김 — 다시 띄운 뒤 그 블록부터 다시). **블록 R · W · RV 끝 줄의 「창 C」는 Vault — 이 표의 C′다**(LX7 ①의 RV가 「창 C 종료」를 내도 Authentik 창 C는 ② – ⑦이 쓴다).

- **라이브 단계**(설계 D9 — 「변경」 단계 말고는 쓰지 않는다 · 블록이 없는 단계는 설계 D9 그 행 그대로 · 정리 LX0–LX11은 L11과 L12 사이 — G1 점검 뒤 · G2 전):

  | L | 종류 · 누가 | 블록 · 명령(창 D — 블록은 `'<모노레포 절대 경로>\…'` 절대 경로로) | 기대 끝 줄 | 다음 |
  |---|---|---|---|---|
  | L0 | 준비 · 운영자 | 창 A · 창 시작 체크리스트(`vault-unseal.md` §0) · agent-view 8h 토큰(만료 시각 기록 — L7 머지 뒤 1시간 안에 L8을 돌릴 수 있게) · VD-T080-rbac(창 B — Traefik ClusterRole의 `secrets` verbs만 기록) | — | L1 |
  | L1 | 관찰 · 측정 · 컨트롤러 | V `ip-probe`: `$env:KUBECONFIG="$env:USERPROFILE\.kube\agent-view.yaml"; $env:JT_V1_MODE='ip-probe'; pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\v1-observe.ps1'` → V `ip`: 같은 줄에 `$env:JT_V1_MODE='ip'; $env:JT_V1_MARKER='<ip-probe 끝 줄의 marker>'` — `ip`는 `ip-probe` 뒤 15분 안에(`--since=15m` — 넘으면 `marker-lines=0 … unknown` · 다시 재려면 `ip-probe`부터 새 표식으로) · 그 밖 관찰(설계 D9 L1) | `v1 ip-probe DONE marker=/__t080-ip-<영숫자 12>`(G1 전 = Traefik 404) → `v1 ip marker-lines=1 clienthost=<private\|public\|unknown> cf-connecting-ip=<present\|absent\|unknown>` | 분류 기록 → L2 |
  | L2 | 관찰 · 운영자 | 창 C(Vault) → R: `pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\r1-kv-judge.ps1'`(정지점 root 토큰) | `r1=absent` | absent → L3 · `r1=present(…)` → W 없이 L5 · STOP → 아래 실패 표 |
  | L3 | 변경 · 운영자 | 창 C(Vault) → W: `pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\w1-kv-seed.ps1'`(root 토큰 → `seed`) | `w1=PASS kv/platform/authentik v1 keys=3 readback=match password=rng48` | L4(블록 R 다시 — 새 창) |
  | L4 | 관찰 · 운영자 | 창 C(Vault) → R(L2와 같은 명령) | `r1=present(keys=bootstrap_password,bootstrap_token,secret_key, version=1)` | L5 |
  | L5 | 변경 · 운영자(노드 A · ssh-a) | 블록 없음 — `sudo /usr/local/bin/platform-backup.sh --pre-upgrade`(K3s SQLite + Vault raft) + CNPG 최근 백업 ≤ 24h 확인 — **L7 머지 전 24시간 안**(넘으면 다시) | exit 0 · 시각 | L6 |
  | L6 | 관찰 · 컨트롤러 | 블록 없음 — PR-A CI 초록 · 렌더 코멘트 head = 최신 · 이미지 digest 재조회(`2621c13c…5398` — `AK_IMAGE_PINS` 2026.11.0 값) · 차트 index 2026.11.0 digest 재대조(`7717d892…f360`) · 시각 = **2026-12-18 10:00 KST 뒤** · 재질문 조건(2026.11.x 새 패치 · 2026.11.0에 해당하는 GHSA — 있으면 머지 전에 사용자에게 여쭌다) · 12-06 창 사후 확인(노드 K3s 판 · Traefik 판 · Argo CD 판) · L5 시각 | 설계 C-13 ①–⑨ 전부 → 머지 명령 문구 | L7 |
  | L7 | 변경 · 운영자 | 블록 없음 — **명령은 이것 하나**: `gh attestation verify oci://ghcr.io/goauthentik/server@sha256:2621c13c611ef730d1c8bbc807bd4d7e2e786738347352f1c9cc05dcbd005398 --repo goauthentik/authentik --signer-workflow goauthentik/authentik/.github/workflows/release-publish.yml --source-ref refs/tags/version/2026.11.0 --deny-self-hosted-runners`(필수 · digest = 렌더 · 검사 15.5와 같은 기록값) → 통과하면 PR-A 머지. **distroless 주의**: 같은 subject 이름에 distroless 변형 digest가 하나 더 있다 — 다른 digest의 통과를 우리 판의 통과로 읽지 않는다. 실패 = 머지 금지. `gh --version`만 보고, 판이 gh 2.93.0과 다르면 그 판의 `gh attestation verify --help`로 플래그를 확인 | attestation 통과 · 머지 | L8 |
  | L8 | 관찰 · 컨트롤러 | V `g1`: `$env:KUBECONFIG="$env:USERPROFILE\.kube\agent-view.yaml"; $env:JT_V1_MODE='g1'; pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\v1-observe.ps1'` + `cluster.tests.ps1` · `identity.tests.ps1`(설계 D9 L8 — 머지 뒤 ≤ 15분 배포 · ≤ 1시간 np-7). **먼저(T080 보정 2026-12-21 — PR-A 창 실측)**: Argo CD가 머지 커밋을 적용하고 파드가 뜬 뒤에 돌린다 — `kubectl -n argocd get application platform-authentik -o jsonpath='{.status.operationState.syncResult.revision} {.status.operationState.phase}'`가 머지 커밋 · `Succeeded`이고 `kubectl -n identity get pods`에서 server · worker가 `Running`일 때다(머지 → 적용 실측 3분 15초 — 폴링 주기). 그 전에 돌리면 블록이 옛 리비전(Synced · Healthy)을 읽어 `FAIL es-missing(…)`을, 컨테이너 생성 중이면 빈 `imageID`를 읽어 `FAIL image-digest(…)`를 낸다 — 둘 다 배포 전 상태를 읽은 것이므로 위 둘을 확인한 뒤 다시 돌린다(블록이 스스로 `WAIT`로 내게 하는 경화는 T116 후보). 건너뜀 문구 = 2026.11.0 `Instance is already setup, skipping` · `HEAD /setup` 200은 블록이 **20 s 뒤 한 번 더** 본다(Setup 캐시 — 프로세스별 · 관찰만 늦다) · 로그 패턴 `base-url`(`No base URL is configured`) 0 · 끝 줄 바로 앞 `INFO jit-disable-failed server=<n> worker=<n>`은 기록만 | `v1 g1 PASS 9/9`(WAIT = 다시 · `[env] … → S0` = bootstrap 판정을 L9 S0에 넘긴다 · STOP = G2 금지) | L9 |
  | L9 | 관찰 → 변경 → 관찰 · 운영자 | 창 C(Authentik) · 창 C′(Vault)을 띄운 채 블록마다 새 창 D: ① S0 `pre`: `$env:JT_AK_PF_PORT='<포트>'; $env:JT_S0_PHASE='pre'; pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\s0-settings-judge.ps1'` — **첫 `pre`는 표식 없이** ② S1: `$env:JT_AK_PF_PORT='<포트>'; pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\s1-settings-apply.ps1'`(root 토큰 → `apply`) ③ S0 `post`: ①의 줄에서 `$env:JT_S0_PHASE='post'`(UI 로그인을 이미 했으면 + `$env:JT_S0_UI_LOGGED_IN='1'`). S1 뒤 설정 캐시(2026.11.0 — 프로세스별)로 `newest`가 늦을 수 있다 — 블록의 WAIT 1회 → INFO 보류 꼴 그대로(따로 기다리지 않는다) | `s0 pre PASS`(정보 줄 `oobe=clear(… login=0)`) → `s1=PASS 3/3` → `s0 post PASS`(`newest=d90` — 아니면 `INFO newest=…` 보류 · FAIL 아님) | L10 · 그 뒤 창 C · C′ 닫기 |
  | L10 | 관찰 · 운영자(창 B) | 블록 없음 — psql 셋: 아래 「L10 · LX8 psql」의 L10 세 줄(primary 파드 안 `psql` — 결정 C13 · 질의마다 `-c` 하나 · 질의 글자 = 설계 D9 L10 그대로 · 둘째 · 셋째 = JIT 기록 — 판정 바꿈 0) | `authentik_owner` 전부 `ssl = t` · JIT 기대 = 첫째 `jit` · `on` · `default` / 둘째 `authentik_owner` · `authentik` · `{jit=off}` 한 행(첫째가 `default`가 아니면 둘째는 행 0) — 어긋나면 멈추지 않고 기록 → T084 인계 | L11 |
  | L11 | (선택 — 단 **LX6 전에 VD-T080-pf 기록이 있어야 한다**) 관찰 · 운영자 | 창 C′(Vault — RV 블록 글자의 「창 C」가 이 창이다) → RV: `pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\rv1-pw-reveal.ps1'`(`reveal` → root 토큰 → 브라우저에 붙인 뒤 `done` 입력 · Enter — 120 s가 지나면 저절로 비운다) → 창 C(Authentik) port-forward UI(`http://127.0.0.1:<포트>/`)로 akadmin 로그인 · TOTP 등록(VD-T080-pf) — **UI 로그인은 S0 `pre`가 `login=0`으로 PASS한 뒤에만 · 그 뒤의 S0는 `$env:JT_S0_UI_LOGGED_IN='1'`** · 브라우저의 비밀번호 저장 제안은 거절한다 · 끝나면 **UI에서 로그아웃**(이 첫 비밀번호 세션은 LX6이 지운다) | `rv=DONE cleared=<done\|timeout>` · VD-T080-pf 기록 | 기록만 |
  | LX0 | 변경 · 운영자(노드 A · ssh-a) | 블록 없음 — 스냅샷 3종(`sudo /usr/local/bin/platform-backup.sh --pre-upgrade` + CNPG 최근 백업 ≤ 24h) — **PR-D 머지 전 24시간 안**(이 스냅샷에는 bootstrap 둘이 아직 있다 — 복원 주의 기한은 늘지 않는다) | exit 0 · 시각 | LX1 |
  | LX1 | 관찰 · 컨트롤러 | 블록 없음 — PR-D 선행 조건: 합격선 6–10 · 커밋 ②-D push · PR-D CI 초록 · 렌더 코멘트 = ExternalSecret `authentik-bootstrap` 삭제 1 + Deployment `authentik-worker` 바뀜 1뿐 · LX0 ≤ 24h · 시각(일요일 03:00–05:00 · 02:00–02:45 KST 밖) · 머지 뒤 1시간 agent-view 창 | 머지 명령 문구 | LX2 |
  | LX2 | 변경 · 운영자 | 블록 없음 — PR-D 머지(`gh pr merge <n> -R joshua92y/platform-gitops --squash --match-head-commit <sha>`) | — | LX3 |
  | LX3 | 관찰 · 컨트롤러 | V `x`: L8의 줄에서 `$env:JT_V1_MODE='x'; $env:JT_V1_XPHASE='prune-pending'`(머지 뒤 ≤ 15분) | `v1 x PASS prune-pending`(WAIT = 다시 — Argo 적용 중이면 ②–⑤를 보지 않는다 · FAIL · STOP = 멈춤 · G2 금지 · 사용자) | LX4 |
  | LX4 | 변경 → 관찰 · 운영자(창 B) | 블록 없음 — `kubectl --kubeconfig $kc -n identity delete externalsecret authentik-bootstrap` → 30초 안에 `kubectl --kubeconfig $kc -n identity get secret authentik-bootstrap -o name`(**이름 조회만** — `-n identity` · `-o name`을 빼지 않는다 · Secret에 `-o yaml` · `-o json` · `describe` 금지 — 값이나 키가 화면에 나온다) | `NotFound`(ownerReference GC) — 30초 뒤에도 있으면 한 번 더 보고, 그래도 있으면 멈춘다(Secret을 손으로 지우지 않는다 — 사람 판단) | LX5 |
  | LX5 | 관찰 · 컨트롤러 → 운영자 | ① V `x`: LX3의 줄에서 `$env:JT_V1_XPHASE='pruned'` — 끝 줄 바로 앞 `INFO revision server=<n> worker=<n>` 줄을 기록한다(LX11의 `JT_V1_XREV`) ② 운영자 S0 `post`(L9 ③과 같은 명령 — **토큰이 사라지기 전 마지막 S0** · VD-T080-reapply · **L11 UI 로그인을 했으면(대개 했다) `$env:JT_S0_UI_LOGGED_IN='1'`을 꼭 함께** — 빠뜨리면 `login=<n>` 하나로 `s0 post STOP oobe-preempted?`가 난다 · 실패 표 그 행) | `v1 x PASS pruned` → `s0 post PASS` | LX6 |
  | LX6 | 변경 → 관찰 · 운영자 | 전제: LX5 두 끝 줄 · VD-T080-pf 기록(L11 — 없으면 이 앞에서 L11 한 번: RV → 로그인 → 로그아웃 · 그 세션은 아래가 지운다) · 비밀번호 관리자의 생성기 · 저장 · 동기화 준비(곧바로 LX7). 창 C · C′ + 새 창 D → X: `$env:JT_AK_PF_PORT='<포트>'; $env:JT_X1_MODE='revoke'; pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\x1-ak-cleanup.ps1'`(root 토큰 → 정지점 `revoke` — 되돌릴 수 없다: akadmin 세션 전부 · bootstrap 토큰을 지운다 · 그 뒤 관리 길은 port-forward UI뿐) | 바로 앞 줄 `INFO revoked-at=<yyyy-MM-ddTHH:mm:ssZ>`[` (client-clock)`] → `x1 revoke PASS identifier=authentik-bootstrap-token sessions-deleted=<n> after=403(Token invalid/expired) others=<접두:수>` — **`revoked-at` 값을 글자 그대로 LX8로 옮긴다**(` (client-clock)` 표지는 빼고) | LX7 |
  | LX7 | 변경(필수 · 사람 손) · 운영자 | ① 창 C′ + 새 창 D → RV(L11과 같은 명령) — 옛 bootstrap 비밀번호를 클립보드에 잠시 올린다 ② 창 C의 port-forward UI(`http://127.0.0.1:<포트>/`)에 **보통 창**으로 akadmin 로그인(L11에서 TOTP를 등록했으면 TOTP) → `done`(RV가 비운다) ③ 관리 인터페이스 → 디렉터리 → 사용자 → akadmin → 「Recovery」 칸 「Set password」(모달 · 칸 「New Password」) ④ 운영자 비밀번호 관리자의 **생성기**로 새 값(무작위 · 48자 이상 — 사람이 짓지 않는다)을 만들어 **저장 · 동기화**한 뒤 그 항목을 **다시 열어** 복사(편집 창 · 저장 전 값이 아니라) → 붙여 넣고 「Set Password」 ⑤ **그 창은 열어 둔 채** 같은 port-forward URL에 **사생활(시크릿) 창**을 열어, 같은 항목에서 다시 복사해 새 비밀번호로 로그인(TOTP) — **사생활 창에 로그인 화면이 떠야 증명이다**(곧바로 관리 화면이 열리면 그 창에서 로그아웃하지 말고 창을 닫은 뒤 다른 브라우저로 ⑤를 한다) ⑥ 사생활 창에서 로그아웃 ⑦ 원래 창에서 로그아웃 ⑧ `Set-Clipboard -Value $null`. **⑤가 안 되면** 원래 창은 로그아웃하지 않는다 — 그 창에서 같은 항목의 새 복사로 「Set password」를 다시 하고 ⑤를 다시 한다 · **그래도 안 되면 STOP**(⑧은 하고 원래 창은 연 채 사용자에게 여쭌다 — 복구 링크는 마지막 길). 새 값의 클립보드 두 번(④ 복사 · ⑤ 다시 복사 — 블록 밖)도 ①에서 RV가 본 클립보드 설정(기록 · 동기화 꺼짐) 아래이고 ⑧이 비운다 · **브라우저의 비밀번호 저장 제안은 거절한다** | 운영자 기록(`rv=DONE …` · 바꿈 · 사생활 창 새 비밀번호 로그인 · 사생활 창 로그아웃 · 원래 창 로그아웃 — 값 · 항목 내용 0 · 항목 이름은 §4 기록 칸) | LX8 |
  | LX8 | 관찰 · 운영자(창 B — 토큰 0) | 블록 없음 — 아래 「L10 · LX8 psql」의 LX8 줄(primary 파드 안 `psql` — 결정 C13 · 질의 글자 = 설계 D9 LX8 그대로 · `<revoked-at>` = LX6 `INFO revoked-at` 값 — **앞 실행이 `INFO revoked-at` 없이 `FAIL recheck(…)` · `FAIL delete(curl-exit=<rc>)` · `FAIL delete(<code>)`로 끝났고 다시 돌린 X가 `STOP token-unrecognized`를 내면 그 `INFO now` 값을 `<revoked-at>`으로**(` (client-clock)` 표지는 빼고 넣는다 — 실제 삭제보다 늦어 판정이 더 엄하다 · BJ-17)) — 날짜 비교 하나와 수 둘(akadmin 세션 · bootstrap 토큰 행 — 이름 · 수만 · 토큰 값 0 · BJ-16)만 읽는다 | `changed_after_revoke` = `t` · `akadmin_sessions` = `0` · `bootstrap_tokens` = `0` — 아니면 STOP(Vault 정리 · G2 금지 — 실패 표) · **그 전에는 X2 `purge`를 치지 않는다** | LX9 |
  | LX9 | 관찰 → 변경 · 운영자 | LX8 `t` · `0` · `0`일 때만 — ① 창 C′ + 새 창 D → R 기본(L2와 같은 명령 — `JT_R1_EXPECT` 없이) ② 창 C · C′ + 새 창 D → X2: `$env:JT_AK_PF_PORT='<포트>'; pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\x2-kv-purge.ps1'`(root 토큰 → 정지점 `purge`(LX8을 본 뒤에만) → (되읽기 해시가 다를 때만) `rollback` → `destroy`(옛 판을 영구히 지운다)) · **resume**(앞 X2가 put 뒤 `destroy`를 마치지 못했다 — `x2=STOP aborted(destroy)` · 창 닫힘 · `x2=FAIL readback(destroy)`(실패 표대로 R로 본 뒤) — kv 지금 판 = {secret_key}): ① R 기본 대신 R `purged`(LX10과 같은 명령 — R 기본은 이 상태를 `r1=STOP present-unexpected`로 낸다) → ② X2 다시(root 토큰 → 정지점 `destroy`만 — 옛 판 `secret_key` 해시를 먼저 대조한다) → LX10 | ① `r1=present(keys=bootstrap_password,bootstrap_token,secret_key, version=<n>)` ② 바로 앞 줄 `INFO put-at=<created_time>` → `x2=PASS kv/platform/authentik v<n+1> keys=secret_key readback=match destroyed=1-<n>` — **`put-at` 값을 글자 그대로 LX11로 옮긴다** · resume면 ① `r1=STOP purged-incomplete(version=<k>)`(destroy 전에 멈춘 판 — 기대) ② 같은 꼴의 PASS(`v<n+1>` = 지금 판) | LX10 |
  | LX10 | 관찰 · 운영자 | 창 C′ + 새 창 D → R: `$env:JT_R1_EXPECT='purged'; pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\r1-kv-judge.ps1'` | `r1=purged(keys=secret_key, version=<n+1>, destroyed=1-<n>)` | LX11 |
  | LX11 | 관찰 · 컨트롤러 | **LX9 끝 ≥ 6분 뒤**(ES `refreshInterval: 5m`) V `x`: LX3의 줄에서 `$env:JT_V1_XPHASE='purged'; $env:JT_V1_SINCE='<LX9 의 put-at 글자 그대로>'; $env:JT_V1_XREV='<LX5 INFO revision 줄에서 「INFO revision 」 뒤 글자 그대로>'`(꼴 `server=<n> worker=<n>` — 공백 하나 · 쉼표 꼴은 `FAIL arg(JT_V1_XREV)`) | `v1 x PASS purged`(`WAIT x-es-refresh(…)` = ES가 아직 다시 읽지 않았다 — 몇 분 뒤 다시) → 합격선 10a · 설계 D10 8 | L12 |
  | L12 | 변경 · 운영자 | 블록 없음 — PR-C 관문 승인 · 머지(G2와 독립 — tick 전까지) | — | — |
  | L13 | 관찰 · 컨트롤러 | V `g2`(G2 전 — 관문 부분): L8의 줄에서 `$env:JT_V1_MODE='g2'` · 정리 끝(합격선 10a — LX 끝 줄 차례) · 차트 index 2026.11.0 digest `7717d892…f360` · PR-B 렌더 코멘트 = Ingress 1 추가뿐 | **관문 줄과 끝 줄을 함께 본다** — 관문 줄 `INFO gate traefik=PASS version=<3.7.18 이상> pods=<n>` + 끝 줄 `v1 g2 WAIT ingress-absent`(G2 전 정상 · 공개 요청 0) | 설계 D10 전부 → 머지 명령 문구 |
  | L14 | 변경 · 운영자 | 블록 없음 — PR-B 머지 | — | L15 |
  | L15 | 관찰 · 컨트롤러 | V `g2`(L13과 같은 명령) + `identity.tests.ps1` · 짝 하네스 · `launch.mjs live-red`(설계 D11) | `v1 g2 PASS 5/5` | L16 |
  | L16 | 관찰 · 측정 · 운영자(P — 정리 뒤라 Vault · 토큰 0) → 컨트롤러(V `ip` → V `ak-ip`) | ① P `probe`(새 창 D만 — port-forward 0): `$env:JT_P1_MODE='probe'; pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\p1-ip-probe.ps1'`(정지점 `probe`) ② 컨트롤러 V `ip`: L1의 `ip` 줄에 ①의 marker ③ 컨트롤러 V `ak-ip`: 같은 줄에서 `$env:JT_V1_MODE='ak-ip'`(같은 marker) — **② · ③은 ① 끝 줄 `since`부터 15분 안에**(블록 V `ip` · `ak-ip`는 로그를 `--since=15m`만 읽는다 — 넘으면 표식 줄 0 → 60 s 뒤 다시 → `marker-lines=0 … unknown` · `lines=0/0 … unknown`으로 끝나 측정 0이고 끝 줄에 「늦었다」가 보이지 않는다 · 다시 재려면 ① P `probe`부터 새 표식으로 — akadmin · 그 IP reputation −2 더) | ① `p1 probe DONE marker=/__t080-ip-<영숫자 12> since=<yyyy-MM-ddTHH:mm:ssZ>` ② `v1 ip marker-lines=1 …` ③ 바로 앞 줄 `INFO other-marker-lines=<n>`(요청 줄 밖 같은 표식 줄의 수 — 2026.11.0은 실패 로그인의 `Created Event` 줄이 여기 든다 · 판정 0) → `v1 ak-ip lines=<n1>/<n2> try1=<분류> try2-xff=<분류>`(실행기 요청 줄만 분류 — 아래 「L16의 V `ak-ip`」 줄) | 분류 기록 → L17 Q6(설계 D7-6 갈래) |
  | L17 – L19 | 질문 · 변경 · 마감 | 블록 없음 — 설계 D9 그 행 그대로 | — | — |

  - **L10 · LX8 psql**(창 B — 관리자 kubeconfig `$kc` · 결정 C13(2026-10-14 — 「수동 대체 ①」 · `restore-drill.md` 원칙 9): `kubectl cnpg` 플러그인을 가정하지 않고 primary 파드 안 `psql`로 친다 — 파드 안 로컬 소켓 peer 인증이라 비밀 0. 질의 글자는 설계 D9 L10 · LX8 그대로이고, LX8은 `<revoked-at>`만 LX6 값(앞 실행이 `INFO revoked-at` 없이 `FAIL recheck` · `FAIL delete`로 끝났고 다시 돌린 X가 `STOP token-unrecognized`면 그 `INFO now` 값 — 위 LX8 행)으로 바꾼다):

    ```powershell
    $pgPrimary = kubectl --kubeconfig $kc -n data get cluster pg-main -o jsonpath='{.status.currentPrimary}'; $pgPrimary   # 지금 primary 파드 이름(pg-main-<n>) — 비었거나 그 꼴이 아니면 멈춘다
    # L10 — DB 지정 없음 · 질의마다 -c 하나(둘째 · 셋째 = JIT 기록 — 판정 바꿈 0)
    kubectl --kubeconfig $kc -n data exec $pgPrimary -c postgres -- psql -X -c "select a.usename, s.ssl, s.version, count(*) from pg_stat_activity a join pg_stat_ssl s using (pid) where a.datname = 'authentik' group by 1, 2, 3;"
    kubectl --kubeconfig $kc -n data exec $pgPrimary -c postgres -- psql -X -c "select name, setting, source from pg_settings where name = 'jit';"
    kubectl --kubeconfig $kc -n data exec $pgPrimary -c postgres -- psql -X -c "select r.rolname, d.datname, s.setconfig from pg_db_role_setting s join pg_roles r on r.oid = s.setrole join pg_database d on d.oid = s.setdatabase where d.datname = 'authentik';"
    # LX8 — -d authentik · <revoked-at> 만 바꾼다
    kubectl --kubeconfig $kc -n data exec $pgPrimary -c postgres -- psql -X -d authentik -c "select coalesce((select d.password_change_date > timestamptz '<revoked-at>' from authentik_stages_password_passworddevice d join authentik_core_user u on u.id = d.user_id where u.username = 'akadmin'), false) as changed_after_revoke, (select count(*) from authentik_core_authenticatedsession s join authentik_core_user u on u.id = s.user_id where u.username = 'akadmin') as akadmin_sessions, (select count(*) from authentik_core_token where identifier = 'authentik-bootstrap-token') as bootstrap_tokens;"
    ```

  - `kubectl cnpg` 플러그인이 있으면 설계 D9의 플러그인 꼴(`kubectl cnpg psql pg-main -n data -- -c "<같은 질의>"` · LX8은 `-- -d authentik -c "…"`)도 된다 — 창 B의 `$env:KUBECONFIG`(관리자 — `vault-unseal.md` §0 창 시작 체크리스트 마지막 줄)로 그대로 치고 **플러그인 이름 앞에 `--kubeconfig`를 두지 않는다**(kubectl이 `flags cannot be placed before plugin name: --kubeconfig`로 거부한다 — psql 0 · 2026-12-07 리뷰 실측). 내장 명령(`get` · `exec` · `delete`)은 `--kubeconfig $kc`를 앞에 두어도 된다.
  - **차례를 바꾸지 않는다**(설계 D9 · §5-2): env · ES 먼저(LX2–LX5) → 토큰(LX6) → 비밀번호(LX7) → 확인(LX8) → Vault(LX9). 토큰 → 비밀번호는 LX8 psql이 `revoked-at`과 비교해 보고(LX7을 LX6보다 먼저 했으면 `f`), 비밀번호 → Vault는 운영자가 LX8 `t` · `0` · `0`을 본 뒤에만 `purge`를 치고, 토큰 → Vault는 X2의 `STOP revoke-first`가 본다. 정리 단계 사이의 상태는 모두 G1(공개 경로 0)이다 — 어느 단계에서 멈춰도 공개 노출은 늘지 않으며, 멈춘 단계부터 다시 관찰하고 이어 간다(X · X2 · R `purged`는 다시 돌려도 된다 — `SKIP purged` · resume 갈래). 정리는 하루 안에 끝내는 것을 기본으로 한다(LX0 스냅샷 24시간 · agent-view 8시간 — 넘으면 그 단계부터 다시 관찰). 정리가 끝나지 않으면 G2를 하지 않는다(D10 8).
  - **L16의 V `ak-ip` — 실행기 요청 줄만 분류한다**(BJ-15 · 설계 D7-7 「(② 전 — BJ-15)」): 2026.11.0은 login_failed 이벤트를 요청 안에서 저장하며 `Created Event` 줄을 남기고 그 안에 실행기 질의 표식을 풀어 둔다(풀린 꼴 `{"t080ip":"<표식><시도>"}` · `remote` 없음 · `client_ip`만 — ak11 `events/models.py`:217–236 · :301–309). 블록은 JSON `event`가 `/api/v3/flows/executor/`로 시작하고 인코딩 표식 `t080ip%3D<표식 12자><시도>`가 든 줄(실행기 요청 줄 — ak11 `root/middleware.py`:386–395)만 그 줄의 최상위 `remote`로 분류하고, 같은 표식이 든 그 밖 줄(`Created Event` · JSON 아닌 줄 등)은 분류하지 않고 끝 줄 바로 앞 `INFO other-marker-lines=<n>`으로 수만 낸다. 요청 줄의 `remote` 없음은 `unknown` 그대로이고, 요청 줄이 0인 시도는 60 s 뒤 한 번 더 읽어 그래도 0이면 `unknown`이다 — 시도가 `unknown`인데 `INFO other-marker-lines`가 0보다 크면 표식은 로그에 있는데 요청 줄 꼴이 모형과 다르다는 신호다(측정 0 — 블록 README §7 · 사용자). 분류 기록 = ③ 끝 줄의 `try1` · `try2-xff`(Q6 자료 — 설계 D7-6 갈래).
  - P `probe`의 실패 로그인 둘은 akadmin 사용자명 · 그 IP의 reputation을 −2 낮춘다(만료 86400 s · 2026.11.0은 그 뒤 같은 (IP, 사용자명)의 성공 로그인이 음수 점수를 0으로 되돌린다) — 다시 측정하면 그만큼 더 낮아진다(기록).
  - L9의 S1은 S0 `pre`가 `PASS`인 것을 운영자가 끝 줄로 본 뒤에만 돈다. S0 · S1 · X · X2의 `JT_AK_PF_PORT`는 창 C(Authentik) port-forward의 로컬 포트다.

- **창 D 체크리스트**(블록마다 새 창의 첫 줄 — `vault-unseal.md` §0 「창 시작 체크리스트」 + T080 · 블록은 위 「실행 꼴」대로 절대 경로로 부르므로 현재 위치는 보지 않는다):

  ```powershell
  Get-ChildItem Env: | Where-Object { $_.Name -like 'VAULT_*' } | Select-Object Name   # 0줄(VAULT_ADDR=http://127.0.0.1:18200 하나만 허용 — 블록이 그 밖은 멈춘다 · 값은 보지 않는다)
  Test-Path "$env:USERPROFILE\.vault-token"      # False
  (Get-ItemProperty HKCU:\Software\Microsoft\Clipboard -ErrorAction SilentlyContinue).EnableClipboardHistory   # 0(블록도 스스로 본다)
  ```

  - **기기 간 동기화는 사람 눈으로 본다**(BJ-2): Windows 설정 → 시스템 → 클립보드의 「여러 기기 간 동기화」가 꺼져 있는지 확인한다. 블록의 클립보드 점검은 동기화 사용자 값 이름을 확인하지 못해(문서 없음 · 이 PC에 값 없음) `INFO clipboard-sync=unverified(…)`를 내고 진행한다 — 꺼짐 확정이 아니다.
  - **토큰을 붙여 넣는 블록(R · W · RV · S0 · S1 · X · X2)은 모두 같은 클립보드 점검으로 시작한다**(P · V는 토큰을 받지 않는다) — 클립보드 기록 · 동기화가 켜져 있거나 판독할 수 없으면 root 토큰을 묻기 전에 `STOP clipboard-…`로 멈춘다. 그때 **이미 root 토큰을 복사했다면 Win+V 기록 모두 지우기 · 동기화가 켜져 있었다면 root 토큰 노출 가능 — 사용자에게 보고(회전은 사용자 판단 — root revoke는 T084 뒤 계획)**.
  - **akadmin 로그인 · TOTP 등록(L11) · 교체 전 로그인(LX7 ①–②) 때 bootstrap 비밀번호는 블록 RV가 클립보드에 잠시 올린다**(화면 · 기록 0 · 클립보드 기록 · 동기화가 켜져 있으면 멈춘다 · 제외 형식 셋과 함께 · `done` 또는 120 s 뒤 비움). **값을 올리는 블록은 RV 하나다** — X는 값을 만들거나 넘기거나 올리지 않는다 · 다른 블록은 붙여 넣은 토큰을 지우는 빈 값 비움만. bootstrap 비밀번호는 비밀번호 관리자에 사본을 두지 않는다. LX7의 **새** 비밀번호는 운영자 비밀번호 관리자의 생성기 값이고 그 항목이 유일 사본이다(U-5 — Vault · 클러스터 · 파일 · 저장소 0) — 새 값의 클립보드 두 번(LX7 ④ · ⑤)도 RV가 본 클립보드 설정 아래이고 LX7 ⑧이 비운다.
  - **브라우저의 비밀번호 저장 제안은 거절한다**(L11 · LX7 · 정리 뒤 로그인 공통 — 받으면 브라우저가 둘째 사본이 된다). **L11 · LX7 · 정리 뒤 UI 로그인은 끝에 로그아웃한다**(2026.11.0은 비밀번호를 바꿔도 세션을 끊지 않는다 — L11 세션은 LX6이 지우고 LX7 세션 둘은 로그아웃이 지운다 · LX8이 0을 본다).
  - **RV를 창 닫기로 끝냈으면 `Set-Clipboard -Value $null`**(새 창에서 — 창 닫기 · 프로세스 종료에는 `finally`가 돌지 않아 값이 클립보드에 남는다 · Ctrl+C는 `finally`가 비운다). 끝난 뒤 Win+V로 기록이 비었는지 본다.
  - **LX6 전에 VD-T080-pf 기록이 있어야 한다**(L11 — 토큰을 지운 뒤 Authentik 관리 길은 port-forward UI뿐이다 · 없으면 LX6 앞에서 L11 꼴로 한 번: RV → 로그인 → 로그아웃). **LX6 뒤에는 S0 · S1을, LX9 뒤에는 RV를 쓰지 않는다**(실패 표 「정리 뒤 기대」 줄).
  - **첫 `pre`는 표식 없이**(`JT_S0_UI_LOGGED_IN`을 두지 않는다 — 표식이 켜져 있으면 끝 줄 정보가 `login=ui-logged-in`이라 「`pre` `login=0`」 기록이 남지 않는다). **UI 로그인은 S0 `pre`가 `login=0`으로 PASS한 뒤에만 · 그 뒤의 S0는 `$env:JT_S0_UI_LOGGED_IN='1'`**(값은 `1`만 — 그 밖은 `FAIL arg`).
  - **L13은 관문 줄과 끝 줄을 함께 본다**(G2 전이라 끝 줄은 `v1 g2 WAIT ingress-absent` — 관문 판정은 그 위의 `INFO gate traefik=…` 줄이다).
  - **블록 V를 강제 종료했으면(Bash 도구 시간 초과 등) 남은 port-forward를 확인한다** — V `g1` · `x`는 `Start-Process`로 띄운 `kubectl port-forward --address 127.0.0.1 -n identity svc/authentik-server :9000`을 `finally`에서 멈추는데, 프로세스가 밖에서 죽으면 `finally`가 돌지 않는다: `Get-Process kubectl -ErrorAction SilentlyContinue | Select-Object Id, StartTime, CommandLine` → 그 줄이 남았으면 `Stop-Process -Id <Id>`.

- **실패 표**(값 · 토큰 · 해시 · 내부 주소는 어디에도 붙이지 않는다 · **STOP은 멈추고 사용자에게 보고 — 정리(LX) 도중이면 G2 금지** · `<…>` = 블록의 끝 줄 접두 — `r1=STOP …` · `w1=STOP …` · `rv=STOP …` · `s0 pre STOP …` · `s1=STOP …` · `p1 probe STOP …` · `v1 g1 STOP …` · `x1 revoke STOP …` · `x2=STOP …` 꼴로 접두 뒤 낱말이 같다 · 정확한 글자는 README §4):

  | 끝 줄 | 뜻 | 조치 |
  |---|---|---|
  | `<…>STOP clipboard-history-on` · `clipboard-sync-on` | 클립보드 기록 · 기기 간 동기화 켜짐(root 토큰은 묻지 않았다 · Vault 호출 0) | 설정 → 시스템 → 클립보드에서 끈 뒤 새 창에서 다시. **이미 root 토큰을 복사했다면 Win+V 기록 모두 지우기 · 동기화가 켜져 있었다면 root 토큰 노출 가능 — 사용자에게 보고(회전은 사용자 판단 — root revoke는 T084 뒤 계획)** |
  | `<…>STOP clipboard-unreadable` | 클립보드 설정 판독 불가(권한 · 형식 · 0 · 1 밖) | 창 D 체크리스트로 기록 · 동기화가 꺼져 있는지 사람이 보고 원인을 고친 뒤 다시 |
  | `<…>STOP pwsh-version` · `module-logging` · `vault-token-file` · `vault-env` · `vault-cli-missing` · `curl-env` · `curl-missing` · `curl-not-application` · `curl-version` · V `kubectl-*` · `kubeconfig-*` · `whoami-failed` · `not-agent-view` | 창 · 도구 전제가 어긋남(값을 묻거나 보내기 전에 멈췄다) | 그 전제를 고친 새 창에서 다시(이름만 출력 — 값은 보지 않는다) |
  | `<…>WAIT vault-unreachable` | Vault에 닿지 않음(5 s 뒤 1회 뒤) | 창 C(Vault) port-forward 확인 → 다시 |
  | `<…>STOP vault-uninitialized` · `vault-sealed` · `vault-status` | Vault 상태 이상 | `vault-unseal.md` §1 · §2 — 멈추고 보고 |
  | `<…>STOP input-empty(root-token)` · `token-form` · `token-lookup` · `token-not-root` | root 토큰 입력이 비었거나 다른 항목 · root 아님 | 비밀번호 관리자의 root 토큰 항목을 확인하고 다시 · 거듭되면 보고 |
  | `r1=STOP read-error(…)` · `w1=STOP read-error(…)` | 일시 오류여도 재시도하지 않는다 | 사람이 보고 다시 돌린다 |
  | `r1=STOP dead(version=<n>)` · `present-unexpected` · `owner-keys` · W의 같은 셋 | kv 상태가 기대 밖(지워진 판 · 키 셋 · owner 경로) | **덮어쓰지 않는다** — 사용자 판정 |
  | `w1=STOP aborted(seed)` · `s1=STOP aborted(apply)` · `rv=STOP aborted(reveal)` · `p1 probe STOP aborted(probe)` | 정지점 거부(쓰기 · 요청 0) | 다시 돌리면 된다 |
  | `w1=STOP rng` · `rng-form` | 생성기 이상 신호(쓰기 0) | 사용자 보고 |
  | `w1=FAIL put-rejected(not-written)` | put 거부 · 재판정 metadata 없음 = 쓰지 않았다 | 원인(권한 · 연결) 확인 뒤 다시 돌려도 된다 |
  | `w1=STOP unconfirmed` · `race` · `readback-unread` · `w1=FAIL readback(<keys\|hash\|version>)` | 기록 여부 · 값이 확인되지 않음 | **지우지 말고** 블록 R로 본 뒤 사용자 판정 |
  | `rv=FAIL apartment(<MTA\|…>)` | 이 창이 STA가 아니다 | pwsh를 `-MTA` 없이 새로 열고 다시 |
  | `rv=FAIL read(exit=<rc>)` · `form` | kv 읽기 실패 · 값 꼴이 블록 W의 꼴 아님(클립보드 쓰기 0) | 블록 R로 kv 상태 확인 · 사용자 |
  | `rv=FAIL clipboard-write` | 다른 프로세스가 클립보드를 잡고 있다(`finally`가 비웠다) | 그 프로그램을 닫고 다시 |
  | `s0 <단계> STOP token-unrecognized` · `s1=STOP token-unrecognized` · `x1 revoke STOP token-unrecognized`(정리 전) | Authentik이 bootstrap 토큰을 알아보지 못한다 | **G2 금지** — 블록 V `g1` bootstrap 판정과 함께 사용자 판단(원인 후보: bootstrap 미적용 · 토큰 불일치 · akadmin 비활성) |
  | **정리 뒤 기대**: LX6 뒤 `s0 <단계> STOP token-unrecognized` · `s1=STOP token-unrecognized` · X를 다시 돌린 `x1 revoke STOP token-unrecognized` / LX9 뒤 `s0 <단계> FAIL kv-read(exit=<rc>)` · `s1=FAIL kv-read(…)` · `x1 revoke FAIL kv-read(…)` · `rv=FAIL read(exit=<rc>)` | 토큰이 이미 지워졌다 · kv에 bootstrap 키가 없다(보안 사건 아님 · 쓰기 · 클립보드 쓰기 0) | 정상 — 그 블록을 그 단계 뒤에 쓰지 않는다(쓰임 줄). 정리 뒤 관리는 새 비밀번호 UI |
  | `<…>WAIT port-forward-not-running` · `s0 <단계> WAIT health(503)` | 창 C(Authentik) port-forward에 닿지 않음 · 준비 전(첫 migrate 중일 수 있다) | port-forward 확인(`pod is not running`이면 기다렸다가) → 다시 |
  | `s0 <단계> STOP oobe-preempted?` · `v1 g1 STOP oobe-preempted` · `oobe-open` · `setup-open` | OOBE 선점 · Setup이 열려 있음(보안 사건 후보) | **G2 금지** — 사용자 판단(재설치 여부 포함). 단 `s0 <단계> STOP oobe-preempted?`의 안내 줄 「어긋난 항목」이 `login=<n>` **하나뿐**이고 L11 UI 로그인 뒤 표식 없이 돌린 것이면(LX5 ② 등) `$env:JT_S0_UI_LOGGED_IN='1'`을 켜고 새 창에서 다시 — 다른 항목이 함께 어긋나거나 UI 로그인을 하지 않았으면 그대로 STOP |
  | `s0 <단계> STOP bootstrap-token(…)` · `tokens(paged)` · `FAIL service_connections 기대 0 실제 <n>` | 토큰 상태 · K8s 통합 기대 밖(VD-T080-k8s) | 사용자 판단 · 서비스 연결이면 discover env · SA 확인 |
  | `s0 post FAIL <설정> 기대 <값> 실제 <값>` · `s1=FAIL <설정> 기대 …` · `s1=FAIL rejected(<code>)` · `patch(curl-exit=<rc>)` | 설정이 기대와 다름 · PATCH 거부 · 응답 유실 밖 실패 | PATCH를 다시 보내지 않는다 — S0 `post`로 상태 확인 뒤 사용자(U-3) |
  | `v1 g1 WAIT …` · `v1 g2 WAIT traefik-rollout` · `traefik-terminating` · `traefik-version(pending)` | 과도 상태(Argo · 롤아웃 · migrate · health · Setup 캐시) | 정해진 간격 뒤 다시(진행 기한 넘김 = `FAIL deployment-progress-deadline(…)` — 설계 C-27) |
  | `v1 g1 FAIL replicasets-get` | ReplicaSet 목록을 읽지 못했다(bootstrap 판정 전 — B2R2-2) | agent-view의 `replicasets` 권한 · 도달 확인(`kubectl -n identity get replicasets.apps`) 뒤 다시 — 판정하지 않은 채로는 G2 금지 |
  | `v1 g1 FAIL worker-revision(unknown)` | worker 파드의 ReplicaSet 리비전을 읽지 못했다(INFO 이유 하나 — owner ReplicaSet n · 목록에서 찾음 n · 어노테이션 없음 · 꼴 아님) | ReplicaSet 이력(`kubectl -n identity get replicasets.apps -l app.kubernetes.io/component=worker`) 확인 뒤 다시 — 판정하지 않은 채로는 G2 금지 |
  | `v1 g1 FAIL port-forward(exit)` · `port-forward(no-forwarding-line)` | port-forward가 오류로 끝났거나 10 s 안에 Forwarding 줄이 없다 | agent-view `pods/portforward` 권한 · 파드 상태 · 창 A 터널 확인 뒤 다시 |
  | `[env] first-container-log-unavailable → S0` · `[env] first-pod-replaced → S0` | 첫 worker 컨테이너 로그를 못 읽는다(restartCount ≥ 2 · restartCount 1인데 `--previous`를 못 읽음) · 첫 파드가 교체됐다(리비전 ≠ 1) | bootstrap 판정을 L9 블록 S0의 OOBE 선점 탐지가 대신한다 — S0 `pre`가 `login=0` · email · internal로 PASS해야 G2 |
  | `v1 g2 WAIT ingress-absent` | Ingress `authentik` 없음 | **L13(G2 전) 정상** — 관문 줄 `traefik=PASS`를 함께 본다 · L15면 Argo 동기화를 기다린다 |
  | `v1 g2 FAIL traefik-version(<v>)` · `traefik-version(unparsed)` · `traefik-selector(…)` | 라이브 Traefik 관문 미충족(설계 D10 1) | G2 금지 — UD-13 · 설계 §5-3 ① |
  | `<…>STOP edge-blocked` · `<…>WAIT rate-limited` · `FAIL origin-52x(<code>)` | 엣지 챌린지 · 429 · 오리진 52x(남은 공개 요청 0) | 엣지 상태 확인 뒤 다시(P `probe` · V `ip-probe`는 표식부터 새로) · 52x면 G2 되돌리기 판단(설계 VD-T080-edge) |
  | `p1 probe STOP executor(…)` · `FAIL executor(…)` · `FAIL marker(<code>)` | 실행기 꼴이 모형과 다르다 · 표식 GET이 404 아님 | 측정 0으로 본다 — README §7 · 사용자 |
  | `v1 ip STOP marker-mixed(<n>)` · `v1 ak-ip STOP ak-ip-mixed(try<k>)` | 표식 줄이 둘 이상 · 한 시도의 Authentik 실행기 요청 줄 분류가 하나로 모이지 않는다(`ak-ip`는 요청 줄끼리만 견준다 — `Created Event` 줄은 분류하지 않고 `INFO other-marker-lines`로 수만 낸다 · 위 「L16의 V `ak-ip`」 줄 · BJ-15) | 분류하지 않는다 — 사용자 판단 · 다시 측정하려면 P `probe`부터 새 표식으로(reputation −2 더) |
  | `v1 x WAIT argo-operation-running` · `argo-sync(Synced)`(LX3) · `argo-sync(OutOfSync)` · `x-rollout(<이름>)` · `x-es-refresh(authentik-secret-key)`(LX11) | Argo 적용 중 · PR-D 리비전 미반영 · 롤아웃 · 종료 중인 옛 파드 · ES가 LX9 뒤에 아직 다시 읽지 않았다 | 몇 분 뒤 다시(LX11은 LX9 끝 ≥ 6분 뒤) |
  | `v1 x FAIL argo-outofsync(<kind>/<이름>)` · `es-present(authentik-bootstrap)` · `es-unexpected(<이름>)` · `es-not-ready(<이름>)` · `x-env(<이름>)` · `x-ref(<이름>)` · `x-log(<패턴>)` · `argo-health(…)` · `argo-operation(…)` | PR-D 밖 변경 · ES · env · 참조 · 새 worker 로그가 정리 뒤 꼴이 아니다 | 멈춘다 — 다시 돌려도 풀리지 않으면 사용자(G2 금지) |
  | `v1 x FAIL x-revision(<server\|worker>)`(LX11) | LX5 뒤 롤아웃이 있었다(`secret_key` Secret 값이 바뀌었을 수 있다 — R-24) | 멈추고 사용자 |
  | `v1 x FAIL arg(JT_V1_XPHASE\|JT_V1_SINCE\|JT_V1_XREV)` | 인자 꼴 어긋남(아무것도 부르지 않았다) | LX9 `INFO put-at` · LX5 `INFO revision` 줄 값을 글자 그대로 다시 넣는다(쉼표 꼴 아님) |
  | LX4 `get secret … -o name`이 30초 뒤 두 번 봐도 이름을 낸다 | `creationPolicy`가 `Owner`가 아니었다 | 멈춘다 — Secret을 손으로 지우지 않는다(사람 판단) |
  | `x1 revoke STOP tokens-unexpected(<접두:수>)` · `bootstrap-token(…)` · `tokens(paged)` · `akadmin-unexpected` | 정리 전 토큰 · akadmin이 기대 밖(누가 토큰을 만들었다 · 사용자 상태) | 쓰기 0 — 사용자 판단(보안 사건 여부) · G2 금지 |
  | `x1 revoke STOP aborted(revoke)` · `x2=STOP aborted(purge)` · `x2=STOP aborted(destroy)` | 정지점 거부(쓰기 0 · `destroy` 거부면 새 판은 남는다 — 다시 돌리면 resume) | 준비(LX6 = 비밀번호 관리자 · LX9 = LX8 `t` · `0` · `0`)를 본 뒤 다시 · `aborted(destroy)` 뒤에는 LX9 ① R 기본 대신 R `purged`(기대 `r1=STOP purged-incomplete(version=<k>)`) → X2 다시(`destroy`만 묻는다 — LX9 행 「resume」) |
  | `x1 revoke FAIL sessions-remain(<m>)` · `sessions-delete(<…>)` · `sessions-count(unparsed)` | akadmin 세션 정리가 끝나지 않았다(토큰 삭제 0) | 다시 돌려도 된다 — 거듭되면 사용자 |
  | `x1 revoke FAIL delete-not-done` · `FAIL delete(<…>)` · `FAIL recheck(<…>)` · `WAIT port-forward-not-running`(DELETE 앞) | 토큰 DELETE가 닿지 않았다 · 거부 확인이 기대 밖 | 다시 돌린다(지워졌으면 version 관문이 `STOP token-unrecognized`로 가른다 — 끝 줄을 컨트롤러에게). **앞 실행이 `FAIL recheck(…)`(DELETE 204 뒤 거부 확인만 실패) · `FAIL delete(curl-exit=<rc>)` · `FAIL delete(<code>)`(DELETE가 닿았을 수 있다)로 끝났고 다시 돌린 X가 `STOP token-unrecognized`를 내면, 그 끝 줄 바로 앞 `INFO now=<UTC> (client-clock)` 값을 LX8 `<revoked-at>`으로**(` (client-clock)` 표지는 빼고 넣는다 — 두 실행 모두 `INFO revoked-at`이 없다 · 실제 삭제보다 늦은 시각이라 판정이 더 엄하다 · 블록 X 창 종료 줄 「INFO revoked-at(또는 INFO now) 줄과 끝 줄을 컨트롤러에게 붙인다」 · BJ-17) |
  | `x1 revoke STOP held-token-still-valid` · `STOP token-absent` | DELETE 204 뒤에도 같은 토큰이 통한다 · 든 토큰의 이름이 없다 | **사람 판단 · G2 금지** |
  | `x2=STOP revoke-first` | Vault의 `bootstrap_token`이 Authentik에서 아직 통한다(LX6 전 · 쓰기 0) | LX6(X `revoke`)을 먼저 — X2가 먼저 돌면 그 토큰을 블록으로 지울 수 없게 된다 |
  | `x2=STOP secret-key-changed(rolled-back=v<n+2>)` · `(not-rolled-back)` · `(rollback-failed)` | 되읽기 `secret_key` 해시가 보낸 값과 다르다(세션 서명 · embedded outpost 자격이 바뀐다 — R-24) | **즉시 사용자**(destroy 0) — ESO가 5분 안에 읽으면 server · worker가 다시 뜬다 |
  | `x2=STOP secret-key-diverged(version=<k>)` · `changed-before-destroy` · `unconfirmed` · `readback-unread` · `x2=FAIL readback(keys\|destroy)` | 옛 판 값이 다르거나 읽을 수 없다 · 정지점을 기다리는 사이 바뀜 · 기록 여부 미확인 | **지우지 말고** 블록 R로 본 뒤 사용자 판정 — 지금 판이 {secret_key}일 수 있는 갈래(`changed-before-destroy` · `FAIL readback(destroy)` · `secret-key-diverged` · `unconfirmed` · `readback-unread` — 뒤 둘은 put 뒤에 난다)는 R을 `JT_R1_EXPECT='purged'`(LX10 꼴)로 본다(R 기본은 그 상태를 `STOP present-unexpected`로 낸다 · `FAIL readback(destroy)` 뒤 기대 = `r1=STOP purged-incomplete(version=<k>)` 또는 `r1=purged(…)`) · 사용자 판정 뒤 X2 다시 = resume(`destroy`만) 또는 `SKIP purged` |
  | `x2=FAIL put-rejected(not-written)` · `FAIL self-check` · `FAIL revoke-check(<…>)` · `FAIL bootstrap-token-form` | 쓰지 않았다(put 거부 · 보낼 값 자기 대조 어긋남 · 거부 확인 실패 · 토큰 꼴) | 원인 확인 뒤 다시 돌려도 된다(`self-check`는 블록 결함 후보 — 사용자) |
  | `x2=SKIP purged` · `r1=STOP not-purged(keys=3)` · `purged-incomplete(version=<k>)` · `absent-unexpected`(LX10) | 이미 정리됨(정상 · 쓰기 0) · 정리 전이거나 되살아남 · 옛 판이 destroyed가 아니다(undelete로 되살아날 수 있다) · 경로가 없다 | SKIP = 다음 단계 · 그 밖 = X2를 다시 보거나 사용자(W로 다시 시드하지 않는다) |
  | LX7 ⑤ 사생활 창 로그인이 원래 창에서 다시 바꿔도 안 된다 | 저장 사본과 넣은 값이 어긋났을 수 있다 | **STOP** — 클립보드는 비우고(⑧) 원래 창은 연 채 사용자에게 여쭌다(복구 링크 = 관리자 kubeconfig로 `kubectl -n identity exec deploy/authentik-worker -- ak create_recovery_key 10 akadmin` — 마지막 길 · 링크 값은 비밀이라 화면 기록 주의 · 실행 꼴은 추론) |
  | LX8 `changed_after_revoke` = `f` | LX7이 끝나지 않았거나 LX6보다 먼저 했다 | **STOP**(Vault 정리 · G2 금지) — LX7부터(`revoked-at`이 `(client-clock)`이면 PC 시계도 본다 · 사람 판단) |
  | LX8 `bootstrap_tokens` ≥ `1` | bootstrap 토큰 행이 남았다(X의 `after=403`이 비활성 사용자 꼴 403이었거나 — ak11 `api/authentication.py`:109 — bootstrap 재적용으로 다시 생겼다) | **STOP**(Vault 정리 · G2 금지) — 토큰 행이 남았다 · 멈추고 사용자(보안 사건 여부는 사용자 판단) · 그 전에는 X2 `purge`를 치지 않는다 |
  | LX8 `akadmin_sessions` > `0` | UI 세션이 남았다 | **STOP** — UI에서 로그아웃하거나(LX7의 사생활 창 · 원래 창 둘 다) 관리 인터페이스 akadmin → 「Credentials / Tokens」 → 「Sessions」(또는 사용자 목록에서 akadmin을 골라 「Revoke Sessions」)에서 그 세션을 지운다 — **그 화면에 들어간 로그인도 세션 하나를 만드니 끝에 로그아웃**한 뒤 LX8 다시 · 그 전에는 X2 `purge`를 치지 않는다 |
  | **공개 OOBE 증상**(G2 뒤 공개 `HEAD https://auth.joshuatech.dev/setup`이 503이 아니다 · `v1 g2 STOP oobe-open` · `setup-open`) · **빈 DB 갈래**(DB `authentik`를 비우거나 새로 만들거나 bootstrap 이전 시점으로 되돌리는 모든 갈래 — 정리 뒤에는 bootstrap env가 없어 Authentik이 빈 DB로 뜨면 Setup이 거짓이고 OOBE(`/if/flow/initial-setup/`)가 열린다 · 먼저 마친 쪽이 akadmin을 가진다) | 공개 경로로 akadmin 선점이 가능하다(보안 사건 후보) | **공개 경로를 먼저 닫는다**(DB 일보다 먼저 — gitops `platform/authentik/README.md` §5 「공개 경로 닫기」 ①–④): ① 운영자가 Cloudflare 대시보드에서 WAF 사용자 정의 규칙 `(http.host eq "auth.joshuatech.dev")` · 동작 Block ② 닫힘 확인 — 익명 `HEAD https://auth.joshuatech.dev/setup` = 403(`cf-mitigated: challenge` 아님) ③ `kubectl delete ingress`부터 하지 않는다 — `ingress.yaml`이 git에 있는 동안 Application의 selfHeal이 곧바로 되살린다 · Ingress는 계약 줄 `g1` → 제거 PR 머지 **뒤에만** 지운다(이 닫힘은 우리 존을 지나는 길만 막는다 — 계정 교차 우회는 ③만 닫는다 · 작업이 길면 ③은 사용자 판단) ④ 새 bootstrap 절차(사람 판단 · 계약 줄 `worker-only` 먼저) 또는 port-forward로 운영자가 OOBE를 마친 뒤 블록 V `g1`의 Setup 판정(`HEAD /setup` 503)을 보고 규칙을 지워 연다(그 뒤 공개 `HEAD /setup` 503 · 기한 없음). **규칙을 만든 · 지운 시각과 이름 · 닫힘 확인 응답은 §4 T080 기록 칸** · 사용자 보고 |
  | `<…>STOP error(<단계>)` | 예상 밖 예외(오류 글자는 끝 줄 아래 — 블록은 catch 없이 `finally`가 끝 줄을 먼저 낸다) | 멈추고 오류 첫 줄과 함께 보고 |

- **세션 끝 정리**(운영자 — `.claude/rules/infra.md` 「`jt-ops` key rules」 · `vault-unseal.md` §0 창 종료 체크리스트). port-forward UI에 들어간 브라우저 창(보통 창 · 사생활 창)은 **로그아웃한 뒤** 닫는다(LX8이 세션 0을 본 뒤에도 정리 뒤 로그인을 했다면 같다). 창 C · C′(port-forward)를 닫는다(Ctrl+C):

  ```powershell
  Set-Clipboard -Value $null                       # RV · LX7(새 값 복사 둘)을 했다면(창 닫기로 끝냈을 수 있다) — 비운 뒤 Win+V 로 기록이 비었는지 본다
  Test-Path "$env:USERPROFILE\.vault-token"         # False
  Remove-Item Env:VAULT_TOKEN, Env:VAULT_ADDR -ErrorAction SilentlyContinue
  Get-Process kubectl -ErrorAction SilentlyContinue | Select-Object Id, StartTime, CommandLine   # 0줄 — 남았으면(닫지 않은 창 C · C′ · 강제 종료된 블록 V 의 port-forward) 무엇인지 본 뒤 Stop-Process -Id <Id>
  # 창 A 터널 리스너 종료 뒤 캐시 토큰 삭제
  Get-Process cloudflared -ErrorAction SilentlyContinue | Select-Object Id, StartTime   # 0줄 — 남았으면 그 창에서 Ctrl+C 또는 Stop-Process -Id <Id>
  Remove-Item "$env:USERPROFILE\.cloudflared\*-token*" -ErrorAction SilentlyContinue
  ```

### T082 — OpenFGA 배포 · 환경별 store와 모델 적용 · Vault 사본 교체 (T082 보정 2026-12-08)

이 절은 커밋 ②의 운영 절차다. 표의 출력은 각 단계에서 **기대하는 결과**다. 라이브를 마친 뒤 **커밋 ③에서 실행 기록을 채운다**. 블록 원본은 `specs/003-platform-foundation/design/t082-blocks/`, 단계와 합격선은 [T082 설계 D12 · §1-4](../../specs/003-platform-foundation/design/t082-design.md)에 있다.

#### 운영자 워크스테이션 준비물

창 D를 열기 전에 저장소 체크아웃 밖의 운영자 관리 디렉터리에 도구를 준비한다. 아래 각 파일에 PowerShell의 `Get-FileHash -Algorithm SHA256 -LiteralPath '<파일의 절대 경로>'`를 실행한다. `Hash`가 해당 행의 값과 일치할 때만 다음 단계로 진행한다(대소문자 무관).

| 파일 | 입수 및 확인 순서 | SHA-256 |
|---|---|---|
| `fga_0.9.0_windows_amd64.tar.gz` | [openfga/cli 릴리스 `v0.9.0`](https://github.com/openfga/cli/releases/tag/v0.9.0)에서 받아 `checksums.txt`의 해당 값과 대조한 뒤 압축을 푼다. Git Bash의 `tar`에 드라이브 문자가 있는 압축 파일 경로를 줄 때는 `--force-local`을 붙인다. | `730a6e3aa1999fbd1d58aa5a59bfa9332285c6c597231c6cd8963c4c45f9be2c` |
| `fga.exe` | 위 압축에서 꺼낸 실행 파일을 블록 상수 `$fgaExeSha`와 대조한다. | `3b1afae6e16fe3cb4e1ea4f818adce0d63e44bdbe13bf315c02e74e64102349c` |
| `jq-windows-amd64.exe`(T082 보정 2026-12-21 — 1.8.1에서 바꿈) | [jqlang/jq 릴리스 `jq-1.8.2`](https://github.com/jqlang/jq/releases/tag/jq-1.8.2)(2026-06-20)에서 받아 `sha256sum.txt`의 해당 값과 대조한다. 대조한 뒤 `& '<도구 디렉터리>\jq-windows-amd64.exe' --version`이 `jq-1.8.2`인지 본다. 1.8.1 이하는 저장소 공개 보안 권고 20건(high 3 — GHSA-cfh2-vwfq-qfmm · GHSA-q3h9-m34w-h76f · GHSA-wwj8-gxm6-jc29 · medium 12 · low 5 — 2026-12-21에 권고 목록 전체를 읽은 수 · 모두 1.8.2에서 수정)의 수정 전 판이므로 쓰지 않는다(1.7.x도 같다). 블록은 jq 판을 고정하지 않고 판과 SHA-256을 기록만 하므로, 이 행의 해시 대조가 판을 지키는 관문이다. | `a6fc67fedaf9128a3309a1e2ebb8b986aeccf70122ee46d2cb4849e423f0c627` |
| `cosign-windows-amd64.exe`(L2 서명 확인 · T082 보정 2026-12-16) | [sigstore/cosign 릴리스 `v3.1.6`](https://github.com/sigstore/cosign/releases/tag/v3.1.6)(게시 2026-11-25T22:06Z = KST 11-26 07:06 · 사용일 2026-12-18 기준 14일 숙성 충족)에서 받아 같은 릴리스의 `cosign_checksums.txt` 해당 행과 대조한다. 대조한 뒤 `& '<도구 디렉터리>\cosign-windows-amd64.exe' version`의 `GitVersion`이 `v3.1.6`인지 보고, 판과 이 SHA-256을 L2 기록에 남긴다. v3.1.5 이하는 2026-12-03 공개 보안 권고 4건(GHSA-2x42-5f92-cm4x · GHSA-vv3j-mww7-7h5p · GHSA-m887-h3mp-ww97 · GHSA-8984-84r5-8mvx)의 수정 전 판이므로 쓰지 않는다. | `0a5abb35f16b18266d6f3991cb69f8933c4449c1eafb475ae57bde554b273ddf` |

Git Bash는 Git for Windows의 `usr/bin/bash.exe`를 사용한다. `bin/bash.exe`와 WSL bash는 제외한다. S0 · S1 · W′2를 실행할 때마다 새 창 D에서 아래 자리표시자를 실제 디렉터리의 정규화된 절대 경로로 바꿔 설정한다. 블록은 jq와 bash의 버전과 SHA-256을 기록한다.

```powershell
$env:JT_FGA_BIN = '<도구 디렉터리>\fga.exe'
$env:JT_JQ_BIN = '<도구 디렉터리>\jq-windows-amd64.exe'
$env:JT_BASH = '<Git for Windows 설치 디렉터리>\usr\bin\bash.exe'
```

cosign(L2 — T082 보정 2026-12-16): PATH의 `cosign`이 아니라 해시를 대조한 그 파일을 절대 경로로 부른다(다른 cosign이 PATH에 생겨도 기록한 판 · SHA-256과 실제로 돈 실행 파일이 같게). 설계 C-16의 두 `cosign verify` 명령(gitops `platform/openfga/README.md` P4의 sh 줄 잇기 꼴)은 PowerShell에서 한 줄로, 실행 파일 자리만 `& $env:JT_COSIGN_BIN`으로 바꿔 친다. 첫 실행 때 sigstore 신뢰 루트를 `%USERPROFILE%\.sigstore\root`에 받아 캐시한다(env `TUF_ROOT`로 옮길 수 있다).

```powershell
$env:JT_COSIGN_BIN = '<도구 디렉터리>\cosign-windows-amd64.exe'
```

#### 창 구성과 실행 순서

| 창 | 누가 · 용도 | 열어 두는 동안 |
|---|---|---|
| C | 운영자는 새 창 C에서 `$kc = "$env:USERPROFILE\.kube\joshuatech-admin.yaml"`로 관리자 경로를 지정하고 `$env:KUBECONFIG = $kc`를 설정한다. `kubectl config current-context`의 출력이 `default`일 때만 `kubectl -n identity port-forward --address 127.0.0.1 svc/openfga <port>:8080`을 실행한다. | L4부터 W′2가 끝날 때까지. `<port>`는 빈 로컬 포트 번호로 바꾼다. 창 D의 `JT_FGA_PF_PORT`에도 같은 번호를 준다. |
| C′ | 운영자가 관리자 kubeconfig로 Vault 연결. 새 창 C′에서도 창 C와 같이 `$kc = "$env:USERPROFILE\.kube\joshuatech-admin.yaml"` · `$env:KUBECONFIG = $kc` · `kubectl config current-context` = `default` 확인 뒤 `kubectl -n vault port-forward --address 127.0.0.1 svc/vault 18200:8200` | L1과 L4–L5의 운영자 블록. 창 D에서 쓰는 `VAULT_ADDR`는 `http://127.0.0.1:18200`이다. |
| D | 운영자가 블록마다 새 PowerShell 창을 열고 [Vault 창 시작 체크리스트](vault-unseal.md)를 확인한다. `pwsh -NoProfile -File '<검토한 체크아웃의 블록 디렉터리>/<파일명>'`으로 실행한다. | R′ · W′1 · S0 · S1 · W′2는 각각 가려진 입력에서 root 토큰을 받는다. S0 · S1 · W′2에는 운영자 워크스테이션의 실행 파일 절대 경로를 `JT_FGA_BIN` · `JT_JQ_BIN` · `JT_BASH`로 준다. |

V(`v1-fga-observe.ps1`)는 컨트롤러가 agent-view kubeconfig로 실행한다. R′ · S0 · V의 모드는 각각 `JT_R1FGA_MODE` · `JT_S0FGA_MODE` · `JT_V1FGA_MODE`로 정한다. 다음 단계로 넘어가기 전에 끝 줄을 확인한다. `WAIT`면 같은 관찰을 다시 하고, `FAIL` · `STOP`이면 해당 단계에서 멈춘다.

| 단계 | 블록과 사람의 정지점 | 다음 단계에 필요한 결과 |
|---|---|---|
| L1 · PR-1 머지 전 | R′(`r1-fga-kv-judge.ps1`) `pre`로 DB owner와 env 네 경로의 v1 sentinel을 확인한다. platform 키가 없을 때만 W′1(`w1-fga-preshared-seed.ps1`)의 `seed`에서 승인한다. 다시 R′ `pre`를 실행한다. | 처음 `preshared=absent`면 W′1의 v1 되읽기 일치, 이미 유효한 키가 있으면 `w1fga=SKIP present`. 마지막에 `preshared=present(43) owner=ok env=sentinel4`. |
| L2 · 머지 승인 | PR-A 머지 · PR-1 CI 통과 뒤 컨트롤러가 차트 인덱스 · 릴리스 · GHSA를 재확인한다. Q1 재결정 조건에 해당하면 멈춘다. 운영자는 설계 C-16대로 고정 digest의 서버와 operator 서명을 각각 검증한다(정확한 인증서 주체 · 발급자, operator 워크플로 SHA). | 서명 둘 통과, render-diff가 `platform/openfga` 9개와 `platform/policies` 1개 추가 및 관련 주석뿐이고, L1 끝 줄이 있을 때 사용자에게 PR-1 머지 승인을 받는다. |
| L3 · 배포 관찰 | PR-1 머지 시각(UTC RFC 3339)을 `JT_V1FGA_SINCE`로 주고 V `deploy`를 실행한다. ES 둘 · Deployment 둘 · 마이그레이션 상태와 `identity`에 `allow-kube-api`가 생겼는지 확인한다. 이 정책의 허용 대상은 `openfga-operator` 파드뿐이다(정확한 정책 판정은 `np-set-4b`). | `v1fga deploy PASS`. Argo Synced/Healthy, 서버 Ready, Deployment 조건 `MigrationFailed`가 없거나 False. `openfga-migration-status`의 controller 소유자 UID · 라벨 · 서버 버전 · trigger가 일치해야 한다. |
| L4 · store와 모델 | 창 C를 열고 S0(`s0-fga-status.ps1`) `pre`로 계획을 읽는다. 운영자가 끝 줄의 `plan=` 값을 확인해 `JT_S1FGA_PLAN`에 옮긴다. S1(`s1-fga-apply.ps1`)이 계획을 다시 읽어 같을 때만 `apply`를 승인한다. 마지막에 S0 `post`를 실행한다. | S1 두 번째 적용 `changes this run: 0`, S0 `post`에서 `plan=create:0,write:0 stores=jt-dev,jt-prod`. 계획이 달라졌으면 S0 `pre`부터 다시 확인한다. |
| L5 · env 네 경로 교체 | W′2(`w2-fga-env-copies.ps1`)가 v1 sentinel과 두 store ID를 확인하면 `write`에서 승인한다. R′ `post`로 Vault를 판정하고, V `post`로 ESO 갱신(주기 5분)과 Reloader 롤아웃을 관찰한다. | `w2fga=PASS 4/4 readback=match store_id=2 preshared=2` → `r1fga post gate=PASS n/n` → `v1fga post PASS`. dev · prod identity-admin이 모두 Ready여야 한다. |
| L6 · 면제 축소 | 커밋 ②-P2와 PR-2 CI 통과 뒤 운영자가 `production` Environment 관문과 머지를 승인한다. 머지 뒤 V `exempt`를 실행한다. | `v1fga exempt PASS`. dev · prod 모두 `JT_PLACEHOLDER_EXEMPT`에는 `AUTHENTIK_API_TOKEN`만 남고 재기동한 파드가 Ready여야 한다. |
| L7 · T078 확인 | 컨트롤러가 agent-view로 `tests/platform/identity.tests.ps1`를 실행한다. | FGA 네 항목은 검사 Job 렌더를 기다리는 `[gate] T085`, 나머지 판정은 종전과 같다. |

**중단과 되돌리기**

- L3에서 ES가 `SecretSyncedError`이면 R′로 시드 상태부터 확인한다. 누락분을 시드해 R′ `pre`를 통과한 뒤 운영자가 수동 Sync한다. Job · 상태 ConfigMap이 모두 없으면 머지 시각부터 15분까지 V로 관찰하고, 기한이 지나면 operator 로그와 NetworkPolicy · RBAC를 확인한다. Job이 미완료이고 생성 뒤 10분이 지나도 Ready 파드가 0개이면 `FailedCreate` · 이미지 · 스케줄 상태를 확인한다. `MigrationFailed=True`이면 Job 로그 · DB · CA를 점검한다. 원인을 고친 뒤 operator의 재시도(60초)와 V `deploy` 결과를 확인한다.
- L5에서 쓰기가 일부만 확인되거나 되읽기가 다르면 경로별 판과 상태를 확인하고 멈춘다. 운영자가 확인된 경로의 이전 판으로 되돌릴지 결정한다. R′ `post`와 V `post`가 모두 통과할 때까지 두 overlay의 기존 OpenFGA 면제를 유지한다.
- 서버를 긴급 정지해야 하면 운영자가 Argo 자동 동기화를 먼저 멈춘 뒤 `kubectl --kubeconfig $kc -n identity scale deploy openfga --replicas=0`을 실행한다(selfHeal이 켜져 있으면 1로 복원된다). 배포를 철회할 때는 GitOps 되돌리기 뒤 `prune: false`로 남은 리소스를 gitops `platform/openfga/README.md` §5 순서로 정리한다. DB `openfga`는 보존한다.
- 운영자 블록이 끝나면 창 D를 닫는다. L5에서 마지막 쓰임이 끝난 창 C · C′는 Ctrl+C로 종료하고 [Vault 창 종료 체크리스트](vault-unseal.md)를 따른다.

**T082 실행 기록(커밋 ③ · 값과 해시는 적지 않는다 · 상세 = build-notes 「## T082」 라이브 L1–L5 · L6 · L7)**

| 단계 | 시각(KST) | 끝 줄 · 판정 |
|---|---|---|
| L1 | 12-11(W′1 · 시드) · 12-22 10:5x 재확인 | `r1fga pre=PASS preshared=present(43) owner=ok env=sentinel4`(12-22는 W′1 안 함) |
| L2 | 2026-12-22 10:59 · 11:46 | 관문 ①–⑨ 충족 — 공개 권고 재읽기 새 것 0 · cosign v3.1.6 두 이미지 정확한 신원 PASS(서버 `release.yaml@refs/tags/v1.23.0` · operator `operator.yml@refs/heads/main` + 워크플로 SHA) · render-diff = `platform/openfga` +9 · `platform/policies` +1 · 스냅샷 11:44 · CNPG 수동 Backup 11:46 · 사용자 「머지」 → PR-1 #67 머지 11:47:29 |
| L3 | 2026-12-22 11:56–11:57 | Argo 적용 머지 뒤 약 8분 · `v1fga deploy PASS` · `cluster.tests.ps1` 46/3/7(`np-set-4` · `4b` PASS · FAIL 셋 = OCI 세션 만료 — 환경) |
| L4 | 2026-12-22 14:3x–15:1x | `s0fga pre=PASS plan=create:2,write:2` → `s1fga=PASS apply1 changes=4 apply2 changes=0 stores=jt-dev,jt-prod` → `s0fga post=PASS plan=create:0,write:0 stores=jt-dev,jt-prod` |
| L5 | 2026-12-22 15:16–15:23 | `w2fga=PASS 4/4 readback=match store_id=2 preshared=2` → `r1fga post gate=PASS 7/7` → `v1fga post PASS`(W′2 뒤 3분 56초 · Reloader 롤아웃 넷) |
| L6 | 2026-12-24 11:00–11:13 | PR-2 #70 CI 통과 · `production` 관문 승인 · 사용자 「머지」 → 머지 11:02:41 → Argo 적용 11:04–11:05 · 롤아웃 dev · prod · `v1fga exempt PASS` |
| L7 | 2026-12-24 11:14 | `identity.tests.ps1` `6 passed, 12 failed, 4 skipped` — 머지 전 기준선과 같음 · fga-1–4 `[gate] … (T085)` |

## §4 Vault init·시크릿 시드

**T044 실행 요약(2026-09-17 — 상세·시각·사고 기록은 §3 T044 절, 절차 정본은 `docs/runbooks/vault-unseal.md`)**: Vault 초기화 11:09:13 KST(재초기화 1회 포함 — 1차 init 산출물 유실 사고는 §3) · 감사 장치 `file/`(stdout) 11:11 KST · `infra/vault` apply 15(kv v2 `kv` · auth `kubernetes` · 정책 6 · role 6) · **US6 플레이스홀더 8경로** 투입 **11:19:26 KST**: `kv/dev/authentik/identity-admin` · `kv/prod/authentik/identity-admin`(client_id·client_secret·jwks_url·issuer·api_token) · `kv/dev/authentik/webhooks/identity-admin` · `kv/prod/authentik/webhooks/identity-admin`(secret) · `kv/dev/openfga/store_id` · `kv/prod/openfga/store_id`(store_id) · `kv/dev/openfga/preshared` · `kv/prod/openfga/preshared`(key) — 값은 전부 단일 sentinel **`PLACEHOLDER-T044-SENTINEL`**(credential 아님, 설계 D8′; `kv/{env}/authentik/web-bff`·`kv/{env}/access/web-bff`는 Workers 전용이라 제외). **불변식**: sentinel 잔존 0 = consumer 활성화 전제(게이트 1 = 런북 §4 블록 `vault kv get` × 8 → `PLACEHOLDER-` 0행, 실행은 T075·T081; 게이트 2 = django-pod 설정 검증기 fail-closed + T077 단언) · `kv/{env}/openfga/preshared`는 US6에서 `kv/platform/openfga/preshared`와 같은 값으로 교체하고 회전은 둘을 함께. (**T075 보정 2026-11-17** — 지금 불변식은 vault-unseal §US6(면제 셋 · 판정 밖 키 말고는 sentinel 0). 두 묶음은 다르다(리뷰 KA-13): **면제 셋**(`JT_PLACEHOLDER_EXEMPT` — sentinel 그대로가 기대값) = `authentik/identity-admin`의 `api_token` · `openfga/store_id`의 `store_id` · `openfga/preshared`의 `key` · **판정 밖**(소비 매핑 없음 — 면제 셋에 넣지 않는다 · T075 시점은 sentinel 그대로) = `authentik/identity-admin`의 `client_id` · `client_secret`. 게이트 1은 키 단위(§4 T075 O-3 — `gate=PASS n/n`) · `preshared` 교체는 US6이 아니라 T082.) **root 토큰 revoke 보류**(D4): T045 시드도 root로 하되 revoke하지 않는다 — revoke = T084 OIDC `admin` 실증 + `vault-break-glass` quorum 드릴 **뒤**(§0 토큰 표 ⑥ "부트스트랩 직후 revoke"는 이 결정으로 정정 대상, ADR 0011 예정). 실값 시드(T045)는 이하에 추가.

**T045 실값 시드(2026-09-21 — 상세·판정은 §3 T045 절, 블록 정본은 `specs/003-platform-foundation/design/t045-blocks/op1-seed.ps1`)**: `kv/platform/cloudflare/dns-token`{`token`} · `kv/platform/cloudflare/tunnel`{`token`} · `kv/platform/oci/s3`{`access_key`,`secret_key`} 세 경로 version 1(03:20:12Z · 03:20:19Z · 03:25:45Z). **dns-token·tunnel 값은 라이브 K8s Secret에서 파이프로 복사하고, oci/s3는 비밀번호 관리자의 키 쌍을 보안 입력으로 받았다. 셋 다 되읽기 SHA-256으로만 대조했다** — 화면·파일·argv·클립보드에 평문이 남지 않는다. 시드 주체는 root 토큰(§3 T044의 D4 — revoke는 T084 뒤). 미룬 범위: `kv/{env}/access/*` 4경로(T077/T092) · grafana-cloud(T098). oci/s3는 **키 쌍이 맞는지 아직 증명되지 않았다**(첫 증명은 T053 백업 복원). 회전 규칙은 §3 T045 절과 gitops `platform/secrets/README.md` §5 — **인수된 Secret은 kv를 먼저 바꾼다**.

- **T043 절차 한 줄(US6 준비, tasks T043 문면)**: T044 Vault 가동 뒤 US6 배포 전에 운영자가 `kv/{env}/authentik/*`·`kv/{env}/openfga/*`에 플레이스홀더 값을 `vault kv put`으로 투입해 둔다(실값 교체는 US4 T081·T082 — T075 참조). 투입 시각·경로 목록은 T044 절에 기록한다.

### T054 — DB 자격 시드(kv 6경로 · 랜덤)

**목적**: gitops T054 PR(`platform/cnpg-databases/` — ExternalSecret 6 → `DatabaseRole` 6의 `passwordSecret`)이 처음부터 `SecretSynced`가 되도록, **머지 전에** Vault kv 6경로에 DB role 자격(`username`·`password`·`url`)을 경로마다 따로 랜덤 생성해 넣는다. 블록 정본은 `specs/003-platform-foundation/design/t054-blocks/op1-seed-db.ps1`이고, 결정 대응·모의 하네스(`harness.ps1` — 시나리오 92 · 단언 2771 전부 PASS, 2026-10-15 수정 라운드 6: 시드 블록 68 + 아래 「정리 판단」 두 블록 24)·남은 위험은 같은 디렉터리 `README.md`에 있다.

- **언제**: gitops T054 PR **머지 전**(gitops `platform/cnpg-databases/README.md` §0 선행 조건 P3). 머지가 먼저 되면 ExternalSecret 6장이 kv 없음으로 `SecretSyncedError`(Degraded)가 되고 Argo operation이 Failed로 닫힌다. 이때 **"retry가 도는 동안 시드하면 다음 재시도에서 저절로 회복한다"고 기대하지 않는다**: Application `retry`(5회 · 30s ×2 · 최대 5m — 대기 60·120·240·300·300 s, 창 ≈ 17분 · gitops T054 결정 D8 · 2026-10-16 정정: 이전 표기 ≈ 12.5분은 증가 전 지수로 셈한 값)는 ES가 회복했는지 다시 기다리지 않아 그사이 PostSync Job이 Secret 없음으로 실패하며 재시도를 소모하고, ESO의 ES 재조정은 실패가 이어질수록 지수 백오프로 벌어져(controller-runtime 기본값 — 수 분 실패한 뒤에는 다음 시도가 5–16분 뒤일 수 있다 · 2026-10-14 리뷰 K5의 ESO v2.10.0 코드 근거) retry 창을 넘길 수 있다. 머지가 먼저 됐다면 아래 「늦은 시드」 절차를 따른다.
- **경로·값**:

  | kv 경로 | `username`(PG role) | DB | 읽는 store |
  |---|---|---|---|
  | `kv/prod/db/identity_admin/owner` | `identity_admin_owner` | `identity_admin` | `vault-data` |
  | `kv/prod/db/identity_admin/app` | `identity_admin_app` | `identity_admin` | `vault-data` |
  | `kv/dev/db/dev_identity_admin/owner` | `dev_identity_admin_owner` | `dev_identity_admin` | `vault-data` |
  | `kv/dev/db/dev_identity_admin/app` | `dev_identity_admin_app` | `dev_identity_admin` | `vault-data` |
  | `kv/platform/db/authentik/owner` | `authentik_owner` | `authentik` | `vault-platform` |
  | `kv/platform/db/openfga/owner` | `openfga_owner` | `openfga` | `vault-platform` |

  `password` = `RandomNumberGenerator` 32바이트 → base64url(패딩 없음 · 43자 · `A–Z a–z 0–9 - _` — URL·libpq·셸에서 인코딩이 필요 없다). `url` = `postgresql://<username>:<password>@pg-main-rw.data.svc:5432/<db>?sslmode=verify-full&sslrootcert=/etc/pg/ca.crt`(data-model §8 · contracts/pod-template.md 런타임 계약 DB 연결 행).
- **사전**(블록 밖 — 창 표기는 `docs/runbooks/vault-unseal.md` §0: 창 A = cloudflared 터널 · 창 B = admin kubectl · 창 C = port-forward · 창 D = vault CLI, 이 블록은 창 D):
  1. 창 C·D에서 `vault-unseal.md` §0 **창 시작 체크리스트**(`SaveNothing` · 전사 없음 — 전사 정책은 그 체크리스트가 PowerShellCore 키(+ `UseWindowsPowerShellPolicySetting` 분기)로 본다(2026-10-15 개정 · 블록은 전사 정책을 보지 않는다) · **클립보드 기록 0** — 켜져 있으면 블록이 첫 검사에서 멈춘다). PowerShell **모듈 로깅 정책**(`HKLM`/`HKCU:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging`의 `EnableModuleLogging` — 그 키의 `UseWindowsPowerShellPolicySetting`이 1이면 Windows PowerShell 쪽 키도)이 켜져 있어도 블록이 첫 검사에서 멈춘다: 켜진 채로는 `ConvertFrom-Json`에 넘기는 kv · 토큰 조회 응답 원문이 이벤트 4103에 남는다(이 PC 2026-10-14 읽기 전용 확인: PowerShellCore · Windows PowerShell의 ModuleLogging · ScriptBlockLogging · Transcription 정책 키 12개 모두 없음 · `$PSHOME\powershell.config.json`에 `PowerShellPolicies` 없음 · 사용자 `powershell.config.json` 없음). 창 D에서는 체크리스트의 마지막 줄(`$env:KUBECONFIG` 설정 · `kubectl config current-context`)을 건너뛴다 — 이 블록과 아래 「정리 판단」 두 블록은 kubectl을 쓰지 않는다(사전 2 — 창 D에는 관리자 kubeconfig가 필요 없다).
  2. 창 C: 관리자 kubeconfig로 `kubectl -n vault port-forward svc/vault 18200:8200`. 블록 자신은 kubectl을 쓰지 않는다(창 D에는 관리자 kubeconfig가 필요 없다).
  3. 창 D: `Get-ChildItem Env:VAULT_*` 결과 없음(`VAULT_ADDR=http://127.0.0.1:18200`만 허용 — 다른 `VAULT_*`가 있으면 블록은 그 변수를 건드리지 않고 멈춘다) · `~/.vault-token` 없음.
  4. 비밀번호 관리자(PM)의 root 토큰 항목(§0 토큰 표 ⑥ — T044 D4: 시드는 root로, revoke 보류).
  5. 붙여넣기로 실행할 때만: 창 D를 `pwsh -NoProfile`로 **새로 연 창**으로 쓴다(프로필이 `vault`·`Read-Host`·`ConvertFrom-Json`을 함수·별칭으로 가리거나 `Set-PSDebug -Trace`·중단점을 켜 두는 경로가 없는 창) + PSReadLine 로드 확인 1줄(블록 머리 주석 ⑤).
- **실행**(창 D, 저장소 루트에서 — 둘 중 하나):

  ```powershell
  pwsh -NoProfile -File .\specs\003-platform-foundation\design\t054-blocks\op1-seed-db.ps1   # 권장: 새 프로세스 — env·변수가 프로세스와 함께 사라진다
  ```

  또는 파일 전문 붙여넣기(전체가 `& { … }` 한 문 · 빈 줄 0 — §3 T045 절차 메모 6의 v2 규약과 같다). **붙여넣기는 위 사전 5의 새 창(`pwsh -NoProfile`)에서만 한다**: 블록은 첫 문장에서 `Set-PSDebug -Off`를 한다(창에 `Set-PSDebug -Trace 2`가 켜져 있으면 뒤의 모든 대입 — root 토큰 · 비밀번호 · url — 이 값과 함께 화면에 찍힌다, 2026-10-14 리뷰 O6 실측). 그러나 프로필이 정의한 함수 · 별칭 · 중단점은 블록이 막지 못한다. `Set-PSDebug -Off`는 그 창의 전역 strict 모드도 끈다(부수 효과 — 창은 끝나면 닫는다). **root 토큰을 붙이기 전에** 화면의 `INFO vault CLI` 줄에서 명령 종류가 `Application`인지 본다. 그리고 경로가 `vault.exe`로 끝나는지 본다(`.cmd`/`.bat` 래퍼도 `Application`으로 보인다). 아니면(함수 · 별칭 · 래퍼가 `vault`를 가리고 있다) 토큰을 붙이지 말고 Ctrl+C로 끝낸 뒤 원인을 확인한다(`-File` 실행에서도 같다). **소요** ≈ 1분 미만(Vault 호출 ≈ 27회 — `version` 1 · `status` 1 · `token lookup` 1 · 판정 `metadata get` 6 · 경로마다 put · 되읽기 `kv get` · `metadata get` 3×6; 재실행(전부 live-ok)은 15회). 한 줄에서 1분 넘게 멈추면 창 C port-forward를 본다 — 끊겼으면 연결 거부 또는 CLI 타임아웃 뒤 STOP으로 끝난다(재실행은 안전 — 아래 실패 표). **정지점(입력 순서)**: ① **root 토큰** — 보안 입력(빈 입력 = 중단 · 붙여넣은 직후 클립보드를 비운다 · `hvs.`로 시작하지 않으면 Vault로 보내지 않고 중단) ② **`seed`** — 쓸 경로 목록(값 없음)을 보여 준 뒤의 쓰기 확인(쓸 경로가 0이면 나오지 않는다). 입력은 가려진다(`-MaskInput` — `*`로 보인다: 토큰이 들어갔는지 불안해 PM의 값을 이 프롬프트에 다시 붙여도 화면 · 스크롤백에 남지 않고 중단으로 끝난다). 그 밖의 입력 · 빈 Enter · 앞뒤 공백 · 대문자(`SEED`)는 쓰기 0으로 중단한다.
- **기대 출력**(첫 실행 — 값·해시·토큰은 어디에도 나오지 않는다):

  ```text
  INFO vault CLI: Vault v… · Application ~\…\vault.exe — JSON stdin 형식 실측(VD-6)은 T045 블록이 2026-09-21 에 CLI v2.1.0 으로 했다(…)
  OK   Vault 도달 · 초기화됨 · unsealed(seal type=ocikms · server 2.0.4)
  OK   토큰 정책에 root 포함 — 판정(읽기 전용)을 시작한다
  PLAN kv/prod/db/identity_admin/owner — absent → 생성 예정            ← 6경로
  판정 결과: 생성 예정 6 · 건너뜀(live-ok) 0 · 중단 0
  쓸 경로 6개 — 값은 이 블록이 경로마다 따로 랜덤 생성한다(화면에 나오지 않는다):
    - kv/prod/db/identity_admin/owner  (username=identity_admin_owner · db=identity_admin)   ← 6경로
  (정지점 ② seed)
  OK   kv/prod/db/identity_admin/owner v1 — 생성 · 되읽기 해시 일치(username·password·url)   ← 6경로
  --- T054 DB 자격 시드 결과 요약(값 없음 — 런북 bootstrap.md §4 T054 소절에 그대로 기록) ---
  (경로 6행)
  이 실행이 kv 에 새로 쓴 경로: 6건(생성·검증 완료 6 · 응답 유실 뒤 재판정으로 검증 완료 0 · 기록 후 검증 실패 0) · 결과 미확인 0 · 건너뜀 0 · 중단 0 · 미실행 0
  판정: kv 6경로 준비 완료(생성 또는 live-ok) — gitops T054 PR 머지 전제 충족 · …
  창 종료 체크리스트(docs/runbooks/vault-unseal.md §0 · 창 D): …
  ```

  재실행이면 같은 경로가 `SKIP … — live-ok(…)`로 나오고 쓰기 확인 정지점이 없다(값을 다시 만들지 않는다 — 회전이 아니다).
- **판정**: 요약 6행이 전부 `생성 v1 · 되읽기 해시 일치(…)` · `기록됨(응답 유실 — 이 실행의 값 …) · 되읽기 해시 일치(…)`(put 응답 유실 뒤 재판정으로 검증된 경로 — 정상 완료와 같다, 아래 실패 시 표) 또는 `건너뜀(live-ok …)`이고 `판정: kv 6경로 준비 완료` 줄이 나오면 머지로 진행한다. 이 소절 끝 「실행 기록」에 날짜 · 요약 6행 · `INFO vault CLI` 줄(실행 파일 종류 · 경로 포함 — 사용자 프로필 경로는 블록이 `~`로 줄여 낸다)을 옮겨 적고(값 없음), `vault-unseal.md` §0 창 종료 체크리스트를 한다(`INFO` 줄의 종류 확인은 위 「실행」에서 토큰을 붙이기 전에 끝났다).
- **실패 시**(`STOP` 사유별 조치 — 수동 확인은 `vault-unseal.md` §0 절대 규칙 1로 `VAULT_ADDR`·`VAULT_TOKEN`을 다시 넣고 하며, **값을 출력하는 명령은 쓰지 않는다**):

  | 출력 | 뜻 | 조치 |
  |---|---|---|
  | `클립보드 기록 …` · `~/.vault-token 존재` · `VAULT_* 환경 변수가 이미 있다: <이름>` · `PowerShell 7.5 이상` · `vault CLI 를 찾을 수 없다` | 창 전제 미충족 — 아무것도 묻지 않았다 | 창 시작 체크리스트 · 이름이 나온 변수를 확인한 뒤 `Remove-Item Env:<이름>` · 재실행 |
  | `PowerShell 모듈 로깅 정책이 켜져 있다(<키>)` | 그룹 정책(GPO)의 모듈 로깅 — 켜진 채로 실행하면 응답 원문(비밀번호 · url · root 토큰)이 이벤트 로그 4103에 남는다 · 아무것도 묻지 않았다 | 정책을 끌 수 있으면 끄고 새 창에서, 끌 수 없으면 정책이 없는 PC에서 실행한다(정책을 우회하지 않는다) |
  | `Vault 도달 실패 또는 status 응답 해석 실패` · `Vault sealed` · `Vault 미초기화` · `vault status 가 unsealed 인데 exit=…` | 창 C port-forward 끊김(파드 교체 뒤 끊긴다 — §3 T044 절차 메모 4) 또는 Vault 상태 — 토큰을 묻기 전이다 | 창 C 재수립 · `vault-unseal.md` §1 · 재실행 |
  | 경고 `클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다 …`(STOP 아님 — 시드는 계속된다) | 다른 프로그램(원격 데스크톱 `rdpclip` · 클립보드 관리자)이 클립보드를 잡고 있어 블록이 비우지 못했다. 토큰 입력 직후에 나왔으면 root 토큰이 클립보드에 남아 있을 수 있다 | 보는 즉시 PM의 클립보드 지우기 또는 아무 텍스트 복사로 직접 덮어쓴다(다른 창에 붙여 넣지 않는다) · 원인 프로그램을 닫는다 · 실행 기록에 경고가 나왔다고 적는다 |
  | `입력이 Vault 토큰 형식…` · `root 토큰 확인 실패` · `토큰 정책에 root 가 없다` | 다른 PM 항목을 붙였거나 토큰이 무효 — 쓰기 0. `입력이 Vault 토큰 형식…`은 root 토큰이 `hvs.` 접두가 아닐 때도 나온다(블록의 가정 — `t054-blocks/README.md` §5 VD) | PM 항목 확인 · 재실행. 맞는 항목인데도 같은 줄이 나오면 더 시도하지 않고 멈춘다(블록의 토큰 형식 가정을 고쳐야 한다) |
  | `STOP <경로> — 판정 불가: …` | 일시 오류 · 권한 · 응답 해석 실패(`kv get 응답을 해석하지 못했다(원문 미출력)` — 잘린 JSON 등) — 판정 단계라 쓰기 0 | 재실행. 반복되면 값 없는 진단만 한다: metadata 쪽(`metadata 조회 exit=…` 등)은 `vault kv metadata get "-format=json" <경로>`의 종료 코드와 오류 첫 줄, kv get 쪽(`kv get exit=…` · `kv get 응답을 해석하지 못했다`)은 `vault kv get "-format=json" <경로> > $null; "exit=$LASTEXITCODE"`(stdout은 버린다 — 성공하면 값이 stdout으로 나온다 · 오류 줄은 stderr로 화면에 남는다). 표 형식 `vault kv get <경로>`는 쓰지 않는다(성공하면 password · url이 화면에 나온다) |
  | `STOP <경로> — dead: …` | 현재 버전이 soft-delete · destroy이거나 메타데이터만 있다 — 쓰기 0 | 버전 상태만 본다: `(vault kv metadata get "-format=json" <경로> \| ConvertFrom-Json).data.versions`(값 없음) → 아래 「정리 판단」 |
  | `STOP <경로> — live-mismatch: …` | 이미 값이 있는데 모양(키 · username · url 구성 · 비밀번호 형식)이 다르다 — 쓰기 0 · 덮어쓰지 않는다 | 키 이름만 본다: `(vault kv get "-format=json" <경로> \| ConvertFrom-Json).data.data.PSObject.Properties.Name` + 위 버전 명령 → 아래 「정리 판단」(정정 블록은 이 과제 범위 밖) |
  | `STOP <경로> — put 거부(exit=…) · 재판정 absent` · 요약 `중단(put 거부 … — 재판정 absent · 쓰지 않았다)` | `-cas=0` put이 비 0으로 끝났고 **값 없이 다시 판정해도 경로가 없다 = 쓰지 않았다**(권한 · 연결 · CLI 오류 — CAS 거부가 아니다 · 2026-10-15 리뷰 O6: put 비 0은 응답 유실 뒤 CLI 자동 재시도의 자기 CAS 충돌일 수도 있어 재판정 전에는 "쓰지 않았다"고 말하지 않는다) · 뒤 경로 미실행 | 토큰 정책(`root`) · 창 C port-forward · `INFO vault CLI` 줄을 확인한 뒤 재실행. 같은 STOP이 반복되면 더 시도하지 않고 멈춘다 |
  | `STOP <경로> — put 거부(exit=…) · CAS 충돌(다른 값)` · 요약 `중단(put 거부 … 재판정 live v1 · 되읽기 값이 이 실행의 것과 다르다 = CAS 충돌 · 덮어쓰지 않았다)` | put 비 0 뒤 재판정이 live v1인데 되읽기 값(해시)이 이 실행의 값과 다르다 — 판정 뒤 다른 기록자가 그 경로를 썼다(판정 단계의 일시 `No value found` 오판 포함) · 덮어쓰지 않았다 | 재실행 — 이번엔 판정이 그 경로를 live로 본다(모양이 맞으면 SKIP · 아니면 live-mismatch) + 같은 시각에 이 경로를 쓴 다른 창 · 작업자를 확인한다 |
  | `OK   <경로> v1 — 기록됨(응답 유실 — 이 실행의 값 · put exit=… 뒤 재판정) · 되읽기 해시 일치(…)` · 집계 `응답 유실 뒤 재판정으로 검증 완료 1`(STOP 아님 — 뒤 경로 계속) | put 응답이 유실돼 CLI 자동 재시도(`VAULT_MAX_RETRIES` 기본 2)가 자기 기록과 CAS 충돌했지만, kv의 v1이 이 실행의 값임을 되읽기 해시로 확인했다 — 정상 완료와 같다 | 조치 없음. 실행 기록에 그 줄을 그대로 옮긴다(창 C 순단 신호 — 반복되면 port-forward를 다시 세운다) |
  | `STOP <경로> — 되읽기 실패(exit=…)` · `되읽기 응답을 해석하지 못했다` | put은 됐다(v1) — 되읽기만 실패(put 비 0 뒤 재판정 live v1에서 났다면 요약은 `결과 미확인(…)`) | **재실행이 복구다**(그 경로를 live로 판정 → 모양이 맞으면 SKIP) |
  | 요약 행 `결과 미확인(put 진행 중 중단 …)` · `결과 미확인(put exit=… — 재판정 <종류> …)` · 집계 `결과 미확인 1` | put이 도는 동안 중지됐다(Ctrl+C 등 — STOP 줄 없음) 또는 put 비 0 뒤 재판정 자체가 일시 오류 · dead · `current_version≠1`이어서 이 실행의 값이 기록됐는지 모른다(`STOP … put 거부(exit=…) · 재판정 error(…)`) | 지우지 않고 **재실행한다**(있으면 live로 판정 → 모양이 맞으면 SKIP · 없으면 생성). 재판정이 dead였다면 재실행도 dead로 멈춘다 → dead 행 |
  | 요약 행 `생성 예정(판정 absent — 쓰기 확인 전)` · STOP 줄 없음 | 정지점 ②(`seed`)에서 중지했다(Ctrl+C · 창 닫기) — 쓰기 확인 전이라 쓰기 0 · 값을 만들지도 않았다 | 재실행(판정부터 다시 — 되돌릴 것이 없다) |
  | `STOP <경로> — 되읽기 해시 불일치(…)` · `되읽기 키 집합 불일치(…)` | 기록된 값(v1)이 블록이 만든 값과 다르다(CLI 동작 변화 의심 — `INFO vault CLI` 줄을 T045 VD-6 기록과 대조) | 재실행하면 대개 live-mismatch로 멈춘다 → 아래 「정리 판단」 |
  | `STOP <경로> — 쓰기 뒤 메타데이터가 current_version=1 · 삭제 없음이 아니다(<종류> · current_version=<n> …)` · 요약 `기록됨 — 메타데이터 확인 실패(…)` | 값은 되읽기 해시 대조까지 일치했다(v1 기록 · 대조 끝) — 그 뒤 metadata 판정만 어긋났다. 괄호 안 종류별로 조치가 다르다 | `error`(일시 오류) → 재실행(판정이 live로 보고 SKIP). `live · current_version=2`(다른 기록자가 v2를 썼다) → 재실행(판정이 v2를 본다 — 모양이 맞으면 SKIP, 다르면 live-mismatch) + 같은 시각에 이 경로를 쓴 다른 창 · 작업자를 확인한다. `dead`(현재 버전에 `deletion_time` — 키나 마운트의 `delete_version_after` 삭제 예약) → 값 없는 두 명령으로 설정을 본다: `(vault kv metadata get "-format=json" <경로> \| ConvertFrom-Json).data.delete_version_after` · `(vault read "-format=json" kv/config \| ConvertFrom-Json).data.delete_version_after`. `infra/vault`는 이 설정을 선언하지 않는다(기본 `0s` — OpenTofu plan에도 보이지 않는다). `0s`가 아니면 키 수준 설정이나 외부 변경 신호다. **`0s`로 고치기 전에는 정리하지 않는다**(정리 뒤 재시드해도 같은 STOP이 반복되고, 그대로 두면 예약 시각에 그 버전이 지워진다): 원인을 확인한 뒤 운영자가 키 수준이면 `vault kv metadata put "-delete-version-after=0s" <경로>`, 마운트 수준이면 `vault write kv/config delete_version_after=0s` → 아래 「정리 판단」 → 재실행 |

  **정리 판단(운영자 · 머지 전에만)**: gitops T054 PR이 **머지되기 전**(ExternalSecret이 아직 그 경로를 읽지 않는다)이고 그 경로가 이 블록의 실패한 실행이 만든 것(요약 표 · 버전 이력으로 확인)일 때만, 운영자 판단으로 그 경로의 모든 버전과 메타데이터를 지운 뒤(**되돌릴 수 없다**) 블록을 재실행한다. 경로를 손으로 넣는 한 줄 `vault kv metadata delete <경로>`는 쓰지 않는다 — 오타 · 복사 실수로 6경로 밖(예: 이미 소비 중인 `kv/platform/cloudflare/tunnel`)을 넣으면 그 경로의 모든 버전이 영구 삭제된다. 판정(읽기)과 변경(삭제)은 **한 블록에 섞지 않는다**(2026-09-22 메모리 규칙 · 결정 C6 2026-10-14): 아래 **① 점검 블록**(읽기 전용 — vault 쓰기 명령 0 · 상태 · 버전 이력 · 키 이름만, 값 출력 0)으로 먼저 보고 운영자가 판단한 뒤, **② 삭제 블록**(6경로 허용 목록 Ordinal · 지울 경로를 다시 그대로 타자 · 삭제 뒤 `No value found` 확인 · 조회/삭제 실패 · 잔존 · 삭제 뒤 조회 오류 = 중단)만 쓴다. 둘 다 창 D(`VAULT_ADDR`·`VAULT_TOKEN`은 `vault-unseal.md` §0 절대 규칙 1로 넣은 상태 — 블록은 둘을 만들지도 지우지도 않는다) · 통째로 붙여 넣어도 안전(`& { … }` 한 문 · 빈 줄 0 · TAB 0) · 한 번에 한 경로다. 두 블록은 저장소 하네스가 **이 코드 펜스에서 그대로 추출해** 모의로 시험한다(`t054-blocks/harness.ps1` R1 · R2 정적 → GA · GB 런타임 — 펜스 안을 고치면 하네스를 다시 돌린다). **머지 뒤에는 지우지 않는다** — 그때의 값 교체는 회전 절차다(아래).

  ① 점검 블록(읽기 전용 — 지우지 않는다):

  ```powershell
  & {
    # [t054-cleanup-inspect] 읽기 전용 — vault 쓰기 명령 0 · 값 출력 0(상태 · 버전 이력 · 키 이름만) · 한 번에 한 경로 · 첫 Read-Host 전 클립보드 비움(§0 규칙 1로 붙인 토큰 잔류 방어)
    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $false
    try { Set-Clipboard -Value ' ' } catch { Write-Warning '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 직접 비운 뒤 계속한다' }
    $six = @('kv/prod/db/identity_admin/owner', 'kv/prod/db/identity_admin/app', 'kv/dev/db/dev_identity_admin/owner', 'kv/dev/db/dev_identity_admin/app', 'kv/platform/db/authentik/owner', 'kv/platform/db/openfga/owner')
    try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
    $p = Read-Host '점검할 kv 경로(STOP 줄의 경로 그대로 — T054 6경로 중 하나)'
    if (-not @($six | Where-Object { [string]::Equals($_, $p, [StringComparison]::Ordinal) }).Count) { throw '6경로 밖이다 — 중단(아무것도 조회하지 않았다)' }
    $raw = @(vault kv metadata get "-format=json" $p 2>&1)
    $rc = $LASTEXITCODE
    if ($rc -ne 0) {
      if (@($raw | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and ([string]$_).StartsWith('No value found at ', [StringComparison]::Ordinal) }).Count) { Write-Host "$p — absent(메타데이터 없음 — 지울 것이 없다 · 시드 블록이 absent 로 판정해 생성한다)"; return }
      throw "metadata 조회 실패(exit=$rc) — 판정 불가(창 C port-forward · 토큰 확인 뒤 재실행)" }
    $d = ((@($raw | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] }) -join "`n") | ConvertFrom-Json -DateKind String).data
    Write-Host "$p — current_version=$($d.current_version) · delete_version_after=$($d.delete_version_after) · 버전 이력(값 없음):"
    foreach ($v in $d.versions.PSObject.Properties) { Write-Host ('  v{0}  created={1}  deletion_time={2}  destroyed={3}' -f $v.Name, $v.Value.created_time, $v.Value.deletion_time, $v.Value.destroyed) }
    $o = @(vault kv get "-format=json" $p 2>$null)
    if ($LASTEXITCODE -ne 0) { Write-Host '  현재 버전 데이터: 읽지 못했다(exit≠0 — soft-delete · destroy · 버전 없음이면 정상)'; Write-Host '점검 끝 — 이 블록은 아무것도 쓰지 않았다. 지우려면 아래 ② 삭제 블록(머지 전에만)'; return }
    $dd = (($o -join "`n") | ConvertFrom-Json -DateKind String).data.data
    $o = $null
    if ($null -eq $dd) { Write-Host '  현재 버전 데이터: 없음(soft-delete · destroy)' }
    else { Write-Host ('  현재 버전 키 이름(값 미출력): ' + (@($dd.PSObject.Properties | ForEach-Object { $_.Name } | Sort-Object) -join ' · ')) }
    $dd = $null
    Write-Host '점검 끝 — 이 블록은 아무것도 쓰지 않았다. 지우려면 아래 ② 삭제 블록(머지 전에만)'
  }
  ```

  ② 삭제 블록(되돌릴 수 없다 — ①로 확인한 경로만 · 머지 전에만):

  ```powershell
  & {
    # [t054-cleanup-delete] 되돌릴 수 없다 — ① 점검 블록으로 확인한 경로만 · 6경로 허용 목록(Ordinal) · 경로 재입력 · 삭제 뒤 No value found 확인 · 한 번에 한 경로 · 첫 Read-Host 전 클립보드 비움(§0 규칙 1로 붙인 토큰 잔류 방어)
    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $false
    try { Set-Clipboard -Value ' ' } catch { Write-Warning '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 직접 비운 뒤 계속한다' }
    $six = @('kv/prod/db/identity_admin/owner', 'kv/prod/db/identity_admin/app', 'kv/dev/db/dev_identity_admin/owner', 'kv/dev/db/dev_identity_admin/app', 'kv/platform/db/authentik/owner', 'kv/platform/db/openfga/owner')
    try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
    $p = Read-Host '지울 kv 경로(① 점검 블록으로 확인한 경로 그대로 — T054 6경로 중 하나)'
    if (-not @($six | Where-Object { [string]::Equals($_, $p, [StringComparison]::Ordinal) }).Count) { throw '6경로 밖이다 — 중단(아무것도 지우지 않았다)' }
    $raw = @(vault kv metadata get "-format=json" $p 2>&1)
    $rc = $LASTEXITCODE
    if ($rc -ne 0) {
      if (@($raw | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and ([string]$_).StartsWith('No value found at ', [StringComparison]::Ordinal) }).Count) { throw "$p 는 이미 없다(absent) — 지울 것이 없다 · 중단(아무것도 지우지 않았다)" }
      throw "metadata 조회 실패(exit=$rc) — 중단(아무것도 지우지 않았다)" }
    $cv = ((@($raw | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] }) -join "`n") | ConvertFrom-Json -DateKind String).data.current_version
    $raw = $null
    try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
    $again = Read-Host "되돌릴 수 없다 — $p (current_version=$cv) 의 모든 버전과 메타데이터를 지운다. 진행하려면 이 경로를 다시 그대로 타자로 입력(그 외 = 중단)"
    if (-not [string]::Equals($again, $p, [StringComparison]::Ordinal)) { throw '입력이 경로와 다르다 — 중단(아무것도 지우지 않았다)' }
    $null = @(vault kv metadata delete $p 2>&1)
    $rc = $LASTEXITCODE
    if ($rc -ne 0) { throw "삭제 실패(exit=$rc) — 수동 확인: $p" }
    $chk = @(vault kv metadata get "-format=json" $p 2>&1)
    if ($LASTEXITCODE -eq 0 -or -not @($chk | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and ([string]$_).StartsWith('No value found at ', [StringComparison]::Ordinal) }).Count) { throw "삭제 확인 실패(경로가 남았거나 조회 오류) — 수동 확인: $p" }
    Write-Host "OK   $p — 모든 버전 · 메타데이터 삭제(No value found 확인). op1-seed-db.ps1 을 새 프로세스로 재실행한다(이 경로는 absent 로 판정돼 새로 생성된다)"
  }
  ```

  끝나면 `Remove-Item Env:VAULT_TOKEN, Env:VAULT_ADDR`만 하고(창 C port-forward · 창 A 터널은 그대로 둔다 — 재실행이 쓴다) 블록을 새 프로세스(`-File`)로 재실행한다(블록은 시작 전 `VAULT_TOKEN`이 있으면 멈춘다). 전체 창 종료 체크리스트(`vault-unseal.md` §0 — 창 C · 창 A 종료 포함)는 재실행이 끝난 뒤에 한다.
- **머지 뒤 확인**(agent-view kubeconfig — 값은 보지 않는다. Secret은 agent-view가 읽지 못한다):

  ```powershell
  kubectl -n data get externalsecret pg-main-identity-admin-owner pg-main-identity-admin-app pg-main-dev-identity-admin-owner pg-main-dev-identity-admin-app pg-main-authentik-owner pg-main-openfga-owner
  ```

  6행 전부 STATUS `SecretSynced` · READY `True`이면 kv 6경로의 실재와 키 이름(`username`·`password`)이 증명된 것이다(ns `data`에는 T053의 `oci-s3-backup`도 있으므로 이름을 지정한다 · ES 이름 = gitops T054 결정 D2). 이어지는 `DatabaseRole`·`Database`·PostSync Job 확인은 gitops `platform/cnpg-databases/README.md` §2.
- **늦은 시드(머지가 먼저 된 경우만 — 원칙은 위 「언제」의 머지 전 시드)**:
  1. 창 D에서 이 블록을 평소대로 실행한다(판정 · 생성 · 되읽기는 같다 — 요약 6행과 `판정: kv 6경로 준비 완료`까지 확인).
  2. 창 B(관리자 kubeconfig)에서 ES 6장에 `force-sync` 어노테이션을 건다. ESO는 ES 어노테이션이 바뀌면 백오프를 기다리지 않고 곧바로 다시 읽는다(`force-sync` 값 = 실행 시각 epoch — kv 값과 무관한 깨우기 표식이다):

     ```powershell
     $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
     kubectl -n data annotate externalsecret pg-main-identity-admin-owner pg-main-identity-admin-app pg-main-dev-identity-admin-owner pg-main-dev-identity-admin-app pg-main-authentik-owner pg-main-openfga-owner "force-sync=$ts" --overwrite
     ```

  3. agent-view로 위 「머지 뒤 확인」 명령을 돌려 6행 전부 `SecretSynced` · `True`를 본다(값은 보지 않는다).
  4. Application `platform-cnpg-databases`의 retry를 다 썼으면(operation Failed · 더 이상 재시도 없음) 운영자가 Argo CD에서 수동 Sync한다(gitops `platform/cnpg-databases/README.md` §1 증상표의 Argo operation Failed 행). retry가 아직 남아 있으면 다음 재시도가 Secret이 생긴 뒤에 돈다 — 그 재시도도 Failed로 끝나면 수동 Sync한다. **수동 Sync 방법은 §4 T056 「늦은 시드」 4단계와 같다**(UI → CLI `argocd app sync platform-cnpg-databases` 플래그 없이 → JSON patch(옛 `status.operationState` 제거 포함) · `.operation`만 넣는 merge patch 금지 — 2026-10-19 T056 관찰자 판정). 이 Application은 PostSync hook이 있어 전체 Sync(리소스 선택 없음 · Apply only 끔)여야 hook이 돈다.
- **수동 대체 ① — app role 세션 기본값**(평소에는 gitops PostSync Job이 **전체 sync마다**(selfHeal 부분 sync · 리소스 선택 Sync · Apply only는 hook을 건너뛴다 — gitops `platform/cnpg-databases/README.md` §1) app role 자신의 자격으로 `ALTER ROLE CURRENT_USER SET …`을 한다 — data-model §7 app role 행. **그 Job이 실패하거나 쓸 수 없을 때만**): 운영자가 창 B(관리자 kubeconfig)에서 **primary 파드 안의 `psql`**로 실행한다 — 파드 안 로컬 소켓은 OS 사용자 `postgres`의 peer 인증이라 superuser 비밀번호가 필요 없다(CNPG 문서 · 결정 C13 2026-10-14: `kubectl cnpg` 플러그인이 운영자 PC에 있다고 가정하지 않는다). primary는 지금 `pg-main-1`(인스턴스 1)이고, 바뀌었으면 `kubectl -n data get cluster pg-main -o jsonpath='{.status.currentPrimary}'`로 찾는다. 확인은 비밀이 아닌 `rolconfig`.

  ```powershell
  kubectl -n data exec pg-main-1 -c postgres -- psql -X -c "ALTER ROLE identity_admin_app SET statement_timeout = '15s'; ALTER ROLE identity_admin_app SET idle_in_transaction_session_timeout = '30s'; ALTER ROLE dev_identity_admin_app SET statement_timeout = '15s'; ALTER ROLE dev_identity_admin_app SET idle_in_transaction_session_timeout = '30s';"
  kubectl -n data exec pg-main-1 -c postgres -- psql -X -tAc "SELECT rolname, rolconfig FROM pg_roles WHERE rolname IN ('identity_admin_app', 'dev_identity_admin_app') ORDER BY 1"
  ```

  기대: 두 행 모두 `rolconfig`에 `statement_timeout=15s`와 `idle_in_transaction_session_timeout=30s`가 있다(순서 무관). 세션 기본값은 **새 연결**부터 적용된다. 대안(플러그인이 설치된 PC에서만): `kubectl cnpg psql pg-main -n data -- -c "…"`(같은 SQL — 플러그인이 primary를 찾아 같은 로컬 접속을 연다).
- **수동 대체 ② — pod DB CONNECT 제한**(평소에는 같은 PostSync Job의 init 컨테이너 ⓪이 pod DB 두 개에 각 pod owner 자격으로 멱등 실행한다 — 결정 C1 2026-10-14 · T072 migrate Job 첫 단계와 이중 멱등. **그 Job이 실패하거나 쓸 수 없을 때만** — 그동안 pod DB의 PUBLIC CONNECT는 열려 있다): 같은 방법(primary 파드 안 `psql` · superuser)으로 실행한다. 한 `-c` 문자열의 네 문장은 한 트랜잭션이다 — GRANT 대상 role이 아직 없으면(`DatabaseRole`이 `applied`가 아니다) REVOKE까지 함께 취소되므로 PUBLIC을 닫은 채 app을 잠그지 않는다(role부터 확인한다 — gitops README §1 증상표).

  ```powershell
  kubectl -n data exec pg-main-1 -c postgres -- psql -X -c "REVOKE CONNECT ON DATABASE identity_admin FROM PUBLIC; GRANT CONNECT ON DATABASE identity_admin TO identity_admin_app, identity_admin_owner; REVOKE CONNECT ON DATABASE dev_identity_admin FROM PUBLIC; GRANT CONNECT ON DATABASE dev_identity_admin TO dev_identity_admin_app, dev_identity_admin_owner;"
  kubectl -n data exec pg-main-1 -c postgres -- psql -X -tAc "SELECT datname, datacl FROM pg_database WHERE datname IN ('identity_admin', 'dev_identity_admin') ORDER BY 1"
  kubectl -n data exec pg-main-1 -c postgres -- psql -X -tAc "SELECT d, r, has_database_privilege(r, d, 'CONNECT') FROM (VALUES ('identity_admin', 'identity_admin_app'), ('identity_admin', 'dev_identity_admin_app'), ('dev_identity_admin', 'dev_identity_admin_app'), ('dev_identity_admin', 'identity_admin_app')) AS t(d, r) ORDER BY 1, 2"
  ```

  기대(gitops `platform/cnpg-databases/README.md` §2 운영자 블록과 같은 모양): `datacl` = `{=T/<db>_owner,<db>_owner=CTc/<db>_owner,<db>_app=c/<db>_owner}` — PUBLIC 항목(`=T/…`)에 `c`가 없고 `<db>_app`에 `c`가 있다(superuser가 낸 GRANT도 소유자 `<db>_owner`가 grantor로 기록된다) · `has_database_privilege`는 자기 DB의 app role만 `t`, 교차(`identity_admin` ↔ `dev_identity_admin_app`)는 `f`. 대안은 ①과 같다(`kubectl cnpg psql pg-main -n data -- -c "…"`).

  공유 DB(`authentik` · `openfga` — 같은 Job의 init 컨테이너 ①의 몫 · GRANT 대상은 owner만 — app role이 없다)도 같은 방법:

  ```powershell
  kubectl -n data exec pg-main-1 -c postgres -- psql -X -c "REVOKE CONNECT ON DATABASE authentik FROM PUBLIC; GRANT CONNECT ON DATABASE authentik TO authentik_owner; REVOKE CONNECT ON DATABASE openfga FROM PUBLIC; GRANT CONNECT ON DATABASE openfga TO openfga_owner;"
  kubectl -n data exec pg-main-1 -c postgres -- psql -X -tAc "SELECT datname, datacl FROM pg_database WHERE datname IN ('authentik', 'openfga') ORDER BY 1"
  ```

  기대 `datacl` = `{=T/<db>_owner,<db>_owner=CTc/<db>_owner}` — PUBLIC 항목(`=T/…`)에 `c`가 없고 `<db>_app` 항목이 없다(gitops `platform/cnpg-databases/README.md` §2의 공유 DB 기대 모양 · 같은 Job의 init 컨테이너 ① SQL과 같은 문장). 네 문장은 한 트랜잭션 — `<db>_owner`가 아직 없으면(`DatabaseRole`이 `applied`가 아니다) 통째로 취소된다.
- **회전은 이 소절 범위 밖**: kv 값 교체 → ESO `refreshInterval` 5m 안에 Secret 갱신 → `cnpg.io/reload` 라벨로 인스턴스 매니저가 role 비밀번호를 다시 적용 → pod `-env` 갱신(Reloader). 절차 정본은 `docs/runbooks/secret-rotation.md`(T084에서 작성 — 아직 없다). 이 블록의 재실행은 회전이 아니다(live-ok는 건너뛴다).
- **실행 기록**: (운영자 실행 뒤 이 줄 아래에 추가 — 날짜·시각(KST, Z 병기) · 요약 6행 · `INFO vault CLI` 줄 · 머지 뒤 ExternalSecret 6장 `SecretSynced` 확인 시각. 값·해시·토큰은 적지 않는다)
  - **2026-10-15 16:3x KST(07:3xZ) · 첫 실행 · `pwsh -NoProfile -File` 모드 · 창 D 체크리스트 전부 정상(정책 키 출력 없음 · 클립보드 기록 0 · `VAULT_*` 없음 · `~/.vault-token` False) · 정지점 ① root 토큰 → ② `seed` · STOP 0 · 경고 0**:
    - `INFO vault CLI: Vault v2.1.0 (cb6a54face072e372480d7cc2e64a3110b84756f), built 2026-08-31T13:29:27Z · Application ~\AppData\Local\Microsoft\WinGet\Links\vault.exe` — 종류 Application · 경로 `vault.exe` 확인(토큰 붙이기 전) · `OK Vault 도달 · 초기화됨 · unsealed(seal type=ocikms · server 2.0.4)` · `OK 토큰 정책에 root 포함`
    - 판정: `PLAN … absent → 생성 예정` 6경로 · `판정 결과: 생성 예정 6 · 건너뜀(live-ok) 0 · 중단 0`
    - 요약 6행(전부 `생성 v1 · 되읽기 해시 일치(username·password·url)`): `kv/prod/db/identity_admin/owner` · `kv/prod/db/identity_admin/app` · `kv/dev/db/dev_identity_admin/owner` · `kv/dev/db/dev_identity_admin/app` · `kv/platform/db/authentik/owner` · `kv/platform/db/openfga/owner`
    - 집계: `이 실행이 kv 에 새로 쓴 경로: 6건(생성·검증 완료 6 · 응답 유실 뒤 재판정으로 검증 완료 0 · 기록 후 검증 실패 0) · 결과 미확인 0 · 건너뜀 0 · 중단 0 · 미실행 0` · `판정: kv 6경로 준비 완료(생성 또는 live-ok) — gitops T054 PR 머지 전제 충족`
    - 머지 뒤 ExternalSecret 6장 `SecretSynced` 확인 시각: PR #48 머지 07:35:46Z(16:35:46 KST) → Argo operation 시작 **07:38:25Z** → ES 6장 `refreshTime` **07:38:25–26Z**(Ready=True · SecretSynced — operation 시작 1초 안 · kv 6경로 실재 증명) → 컨트롤러 폴러 07:38:58Z 관측 · `t054-verify.ps1 -Stage post` 07:39:30Z es-* 6 PASS(§3 T054)

### T056 — Kafka SCRAM 비밀번호 시드(kv 2경로 · 랜덤)

**목적**: gitops T056 PR(`platform/kafka-topics/` — wave 0 ExternalSecret 2 → wave 1 `KafkaUser` 2의 `spec.authentication.password.valueFrom.secretKeyRef`)이 처음부터 `SecretSynced`가 되도록, **머지 전에** Vault kv 2경로에 Kafka SCRAM-SHA-512 비밀번호(키 `password` 하나)를 경로마다 따로 랜덤 생성해 넣는다 — 그래야 User Operator(UO)가 첫 조정에서 그 Secret으로 SCRAM 자격을 만들고 KafkaUser가 `Ready`가 된다. 블록 정본은 `specs/003-platform-foundation/design/t056-blocks/op1-seed-kafka.ps1`(T054 `op1-seed-db.ps1`의 파생 — 원칙 (a)–(h) · 정지점 · 판정/쓰기 단계 분리 · `-cas=0` JSON stdin · 되읽기 SHA-256 대조 · 조건부 정리 · 요약 표는 같고, 경로 · 키 · live 판정 규칙만 다르다)이고, 결정 대응 · 모의 하네스(`harness.ps1` — 시나리오 100 · 단언 2608 전부 PASS, 2026-10-16 수정 라운드 r1: 시드 블록 72 + 아래 「정리 판단」 두 블록 28) · 남은 위험은 같은 디렉터리 `README.md`에 있다.

- **언제**: gitops T056 PR **머지 전**(gitops `platform/kafka-topics/README.md` §0 선행 조건 P1). 머지가 먼저 되면 wave 0의 ExternalSecret 2장이 kv 없음으로 `SecretSyncedError`(Degraded)가 되고, operation은 wave 1(KafkaUser 2 · KafkaTopic 4 · CA 미러 ExternalSecret 5)을 적용하지 못한 채 Failed로 닫힌다. Application `platform-kafka-topics`는 예외 없는 표준 syncPolicy라 기본 재시도(대기 10·20·40·80·160 s ≈ 5분 — gitops T056 결정 D6 · 리뷰 r3 B1 정정)가 끝나면 더 시도하지 않는다. 재시도가 도는 동안 시드해도 저절로 회복한다고 기대하지 않는다 — ESO의 ES 재조정은 실패가 이어질수록 지수 백오프로 벌어진다(§4 T054 「언제」와 같은 이유). 머지가 먼저 됐다면 아래 「늦은 시드」 절차를 따른다.
- **경로·값**:

  | kv 경로 | 키 | KafkaUser(= SCRAM 사용자 이름 · 비밀 아님) | 읽는 ExternalSecret(ns `data` · store `vault-data`) | 같은 값을 읽는 그 밖의 소비자 |
  |---|---|---|---|---|
  | `kv/prod/kafka/identity-admin` | `password` | `identity-admin` | `kafka-user-identity-admin` | 뒤에 `jt-prod`의 `identity-admin-env`(store `vault-prod` · T072 — 아직 없다) |
  | `kv/dev/kafka/identity-admin` | `password` | `dev-identity-admin` | `kafka-user-dev-identity-admin` | 검사 Job용 `jt-dev`의 `assert-kafka-env`(store `vault-dev` · `property: password` → `KAFKA_PASSWORD` · T059가 옛 공유 ES `assert-env`를 Job별로 나눴고 Application `platform-tests`는 2026-11-02 배포) · 뒤에 `jt-dev`의 `identity-admin-env`(T072) |

  `password` = `RandomNumberGenerator` 32바이트 → base64url(패딩 없음 · 43자 · `A–Z a–z 0–9 - _` — SASL/JAAS 문자열 · URL · 셸에서 인코딩이 필요 없다 · T054와 같은 생성기). `username`은 kv에 두지 않는다 — SCRAM 사용자 이름은 KafkaUser 이름이고 비밀이 아니다(data-model §8 `kv/{env}/kafka/<pod>` 키 `password`). ExternalSecret 이름이 `kafka-user-<KafkaUser>`인 것은 UO가 만드는 자격 Secret(이름 = KafkaUser 이름)과 겹치지 않게 하려는 것이다(gitops T056 결정 D2).
- **사전**(블록 밖 — 창 표기는 `docs/runbooks/vault-unseal.md` §0, 이 블록은 창 D · §4 T054 「사전」 1–5와 같다):
  1. 창 C·D에서 `vault-unseal.md` §0 **창 시작 체크리스트**(`SaveNothing` · 전사 없음 — 전사 정책은 그 체크리스트가 PowerShellCore 키(+ `UseWindowsPowerShellPolicySetting` 분기)로 본다 · **클립보드 기록 0** — 켜져 있으면 블록이 첫 검사에서 멈춘다). PowerShell **모듈 로깅 정책**(`HKLM`/`HKCU:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging`의 `EnableModuleLogging` — 그 키의 `UseWindowsPowerShellPolicySetting`이 1이면 Windows PowerShell 쪽 키도)이 켜져 있어도 블록이 첫 검사에서 멈춘다(켜진 채로는 kv · 토큰 조회 응답 원문이 이벤트 4103에 남는다). 창 D에서는 체크리스트의 마지막 줄(`$env:KUBECONFIG` 설정 · `kubectl config current-context`)을 건너뛴다 — 이 블록과 아래 「정리 판단」 두 블록은 kubectl을 쓰지 않는다.
  2. 창 C: 관리자 kubeconfig로 `kubectl -n vault port-forward svc/vault 18200:8200`. 블록 자신은 kubectl을 쓰지 않는다(창 D에는 관리자 kubeconfig가 필요 없다).
  3. 창 D: `Get-ChildItem Env:VAULT_*` 결과 없음(`VAULT_ADDR=http://127.0.0.1:18200`만 허용 — 다른 `VAULT_*`가 있으면 블록은 그 변수를 건드리지 않고 멈춘다) · `~/.vault-token` 없음.
  4. 비밀번호 관리자(PM)의 root 토큰 항목(§0 토큰 표 ⑥ — T044 D4: 시드는 root로, revoke 보류).
  5. 붙여넣기로 실행할 때만: 창 D를 `pwsh -NoProfile`로 **새로 연 창**으로 쓴다(프로필이 `vault`·`Read-Host`·`ConvertFrom-Json`을 함수·별칭으로 가리거나 `Set-PSDebug -Trace`·중단점을 켜 두는 경로가 없는 창) + PSReadLine 로드 확인 1줄(블록 머리 주석 ⑤).
- **실행**(창 D — 둘 중 하나):

  ```powershell
  pwsh -NoProfile -File D:\code\joshuatech_ver2\specs\003-platform-foundation\design\t056-blocks\op1-seed-kafka.ps1   # 권장: 새 프로세스 — env·변수가 프로세스와 함께 사라진다
  ```

  또는 파일 전문 붙여넣기(전체가 `& { … }` 한 문 · 빈 줄 0). **붙여넣기는 위 사전 5의 새 창(`pwsh -NoProfile`)에서만 한다** — 블록 첫 문장 `Set-PSDebug -Off`(창에 켜져 있던 `-Trace`가 root 토큰 · 비밀번호 대입을 찍지 않게)와 그 부수 효과(그 창의 전역 strict 모드도 꺼진다 — 창은 끝나면 닫는다)는 §4 T054 「실행」과 같다. **root 토큰을 붙이기 전에** 화면의 `INFO vault CLI` 줄에서 명령 종류가 `Application`이고 경로가 `vault.exe`로 끝나는지 본다(`.cmd`/`.bat` 래퍼도 `Application`으로 보인다). 아니면(함수 · 별칭 · 래퍼가 `vault`를 가리고 있다) 토큰을 붙이지 말고 Ctrl+C로 끝낸 뒤 원인을 확인한다(`-File` 실행에서도 같다). **소요** ≈ 1분 미만(Vault 호출 11회 — `version` 1 · `status` 1 · `token lookup` 1 · 판정 `metadata get` 2 · 경로마다 put · 되읽기 `kv get` · `metadata get` 3×2; 재실행(전부 live-ok)은 7회 — 하네스 S01 · S17이 센다). 한 줄에서 1분 넘게 멈추면 창 C port-forward를 본다 — 끊겼으면 연결 거부 또는 CLI 타임아웃 뒤 STOP으로 끝난다(재실행은 안전 — 아래 실패 표). **정지점(입력 순서)**: ① **root 토큰** — 보안 입력(빈 입력 = 중단 · 붙여넣은 직후 클립보드를 비운다 · `hvs.`로 시작하지 않으면 Vault로 보내지 않고 중단) ② **`seed`** — 쓸 경로 목록(값 없음 · 경로마다 KafkaUser · ExternalSecret 이름)을 보여 준 뒤의 쓰기 확인(쓸 경로가 0이면 나오지 않는다). 입력은 가려진다(`-MaskInput` — `*`로 보인다). 그 밖의 입력 · 빈 Enter · 앞뒤 공백 · 대문자(`SEED`)는 쓰기 0으로 중단한다.
- **기대 출력**(첫 실행 — 값·해시·토큰은 어디에도 나오지 않는다 · 하네스 S01의 화면 출력에서 `INFO` · `OK Vault` 줄만 실물 모양으로 바꿨다 · 블록은 `쓸 경로` 줄과 요약 머리 앞에 빈 줄을 하나씩 낸다):

  ```text
  INFO vault CLI: Vault v… · Application ~\…\vault.exe — JSON stdin 형식은 T045 블록(2026-09-21 · VD-6 실측)과 T054 블록(2026-10-15 · 6경로 되읽기 해시 일치)이 CLI v2.1.0 으로 확인했다(…)
  OK   Vault 도달 · 초기화됨 · unsealed(seal type=ocikms · server 2.0.4)
  OK   토큰 정책에 root 포함 — 판정(읽기 전용)을 시작한다
  PLAN kv/prod/kafka/identity-admin — absent → 생성 예정
  PLAN kv/dev/kafka/identity-admin — absent → 생성 예정
  판정 결과: 생성 예정 2 · 건너뜀(live-ok) 0 · 중단 0
  쓸 경로 2개 — 값(password)은 이 블록이 경로마다 따로 랜덤 생성한다(화면에 나오지 않는다):
    - kv/prod/kafka/identity-admin  (KafkaUser=identity-admin · ExternalSecret=kafka-user-identity-admin)
    - kv/dev/kafka/identity-admin  (KafkaUser=dev-identity-admin · ExternalSecret=kafka-user-dev-identity-admin)
  (정지점 ② seed)
  OK   kv/prod/kafka/identity-admin v1 — 생성 · 되읽기 해시 일치(password)
  OK   kv/dev/kafka/identity-admin v1 — 생성 · 되읽기 해시 일치(password)
  --- T056 Kafka SCRAM 비밀번호 시드 결과 요약(값 없음 — 런북 bootstrap.md §4 T056 소절에 그대로 기록) ---
  kv/prod/kafka/identity-admin   생성 v1 · 되읽기 해시 일치(password)
  kv/dev/kafka/identity-admin    생성 v1 · 되읽기 해시 일치(password)
  이 실행이 kv 에 새로 쓴 경로: 2건(생성·검증 완료 2 · 응답 유실 뒤 재판정으로 검증 완료 0 · 기록 후 검증 실패 0) · 결과 미확인 0 · 건너뜀 0 · 중단 0 · 미실행 0
  판정: kv 2경로 준비 완료(생성 또는 live-ok) — gitops T056 PR 머지 전제 충족 · …
  창 종료 체크리스트(docs/runbooks/vault-unseal.md §0 · 창 D): …
  ```

  재실행이면 두 경로가 `SKIP … — live-ok(키 1 = password · base64url 43자 형식 확인 — 값 미출력 · 덮어쓰지 않는다)`로 나오고 `INFO 쓸 경로 없음 — 2경로 모두 live-ok(…)` 뒤 쓰기 확인 정지점이 없다(값을 다시 만들지 않는다 — 회전이 아니다).
- **판정**: 요약 2행이 전부 `생성 v1 · 되읽기 해시 일치(password)` · `기록됨(응답 유실 — 이 실행의 값 …) · 되읽기 해시 일치(password)`(put 응답 유실 뒤 재판정으로 검증된 경로 — 정상 완료와 같다, 아래 실패 시 표) 또는 `건너뜀(live-ok — 덮어쓰지 않았다)`이고 `판정: kv 2경로 준비 완료` 줄이 나오면 머지로 진행한다. 이 소절 끝 「실행 기록」에 날짜 · 요약 2행 · `INFO vault CLI` 줄(실행 파일 종류 · 경로 포함 — 사용자 프로필 경로는 블록이 `~`로 줄여 낸다)을 옮겨 적고(값 없음), `vault-unseal.md` §0 창 종료 체크리스트를 한다.
- **실패 시**(`STOP` 사유별 조치 — 수동 확인은 `vault-unseal.md` §0 절대 규칙 1로 `VAULT_ADDR`·`VAULT_TOKEN`을 다시 넣고 하며, **값을 출력하는 명령은 쓰지 않는다**. 문구와 뜻은 §4 T054 실패 표와 같고, 이 표는 Kafka 2경로 · 키 `password` 하나에 맞춘 판이다 — 「prod 와 dev 의 password 가 같다」 행만 T056에 새로 있다(리뷰 r1 C1)):

  | 출력 | 뜻 | 조치 |
  |---|---|---|
  | `클립보드 기록 …` · `~/.vault-token 존재` · `VAULT_* 환경 변수가 이미 있다: <이름>` · `PowerShell 7.5 이상` · `vault CLI 를 찾을 수 없다` | 창 전제 미충족 — 아무것도 묻지 않았다 | 창 시작 체크리스트 · 이름이 나온 변수를 확인한 뒤 `Remove-Item Env:<이름>` · 재실행 |
  | `PowerShell 모듈 로깅 정책이 켜져 있다(<키>)` | 그룹 정책(GPO)의 모듈 로깅 — 켜진 채로 실행하면 응답 원문(비밀번호 · root 토큰)이 이벤트 로그 4103에 남는다 · 아무것도 묻지 않았다 | 정책을 끌 수 있으면 끄고 새 창에서, 끌 수 없으면 정책이 없는 PC에서 실행한다(정책을 우회하지 않는다) |
  | `Vault 도달 실패 또는 status 응답 해석 실패` · `Vault sealed` · `Vault 미초기화` · `vault status 가 unsealed 인데 exit=…` | 창 C port-forward 끊김(파드 교체 뒤 끊긴다) 또는 Vault 상태 — 토큰을 묻기 전이다 | 창 C 재수립 · `vault-unseal.md` §1 · 재실행 |
  | 경고 `클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다 …`(STOP 아님 — 시드는 계속된다) | 다른 프로그램(원격 데스크톱 `rdpclip` · 클립보드 관리자)이 클립보드를 잡고 있어 블록이 비우지 못했다. 토큰 입력 직후에 나왔으면 root 토큰이 클립보드에 남아 있을 수 있다 | 보는 즉시 PM의 클립보드 지우기 또는 아무 텍스트 복사로 직접 덮어쓴다(다른 창에 붙여 넣지 않는다) · 원인 프로그램을 닫는다 · 실행 기록에 경고가 나왔다고 적는다 |
  | `입력이 Vault 토큰 형식…` · `root 토큰 확인 실패` · `토큰 정책에 root 가 없다` | 다른 PM 항목을 붙였거나 토큰이 무효 — 쓰기 0. `입력이 Vault 토큰 형식…`은 root 토큰이 `hvs.` 접두가 아닐 때도 나온다(블록의 가정 — `t056-blocks/README.md` §5 · T054 첫 실행 2026-10-15에서는 통과했다) | PM 항목 확인 · 재실행. 맞는 항목인데도 같은 줄이 나오면 더 시도하지 않고 멈춘다(블록의 토큰 형식 가정을 고쳐야 한다) |
  | `STOP <경로> — 판정 불가: …` | 일시 오류 · 권한 · 응답 해석 실패(`kv get 응답을 해석하지 못했다(원문 미출력)` — 잘린 JSON 등. 재실행해도 반복되면 `password`와 대소문자만 다른 키(`Password` 등)가 함께 있는 값일 수 있다 — PowerShell JSON 해석이 그런 응답을 거부한다 · 하네스 S04i) — 판정 단계라 쓰기 0 | 재실행. 반복되면 값 없는 진단만 한다: 아래 ① 점검 블록(상태 · 버전 이력 · 키 이름 — 대소문자만 다른 키가 함께 있으면 키 이름만 담은 JSON 변환 오류로 끝난다 · 하네스 GA09) 또는 kv get 쪽 종료 코드만 `vault kv get "-format=json" <경로> > $null; "exit=$LASTEXITCODE"`(stdout은 버린다 — 성공하면 값이 stdout으로 나온다). 표 형식 `vault kv get <경로>`는 쓰지 않는다(성공하면 password가 화면에 나온다) |
  | `STOP <경로> — dead: …` | 현재 버전이 soft-delete · destroy이거나 메타데이터만 있다 — 쓰기 0 | 아래 ① 점검 블록으로 버전 상태만 본다(값 없음) → 「정리 판단」 |
  | `STOP <경로> — live-mismatch: …` | 이미 값이 있는데 키 집합이 정확히 `password` 하나가 아니거나(여분 키 `username` · T054 모양 `username`·`password`·`url` · 대소문자만 다른 `Password` 포함) `password`가 base64url 43자 문자열이 아니다(길이 · 문자 · 끝 개행 · 숫자형) — 쓰기 0 · 덮어쓰지 않는다 · 자동으로 고치지 않는다 | 아래 ① 점검 블록으로 키 이름만 본다 → 「정리 판단」(정정 블록은 이 과제 범위 밖). 이 블록은 `password` 하나만 쓰므로 다른 키가 있으면 그 값은 이 블록이 만든 것이 아니다 — 넣은 사람 · 작업을 먼저 확인한다(「정리 판단」은 이 블록의 실패한 실행이 만든 경로에만 쓴다) |
  | `STOP <경로> — prod 와 dev 의 password 가 같다 — dev 값은 jt-dev assert-env 로도 복사되므로 dev 노출이 prod SCRAM 노출이 된다 · 값 미출력 · 쓰기 0`(두 경로 모두 — 경로별 `SKIP … live-ok` 2줄 뒤) · `판정 결과: 생성 예정 0 · 건너뜀(live-ok) 0 · 중단 2` · 요약 2행 `중단(prod 와 dev 의 password 가 같다 — 값 미출력 · 쓰기 0)` | 두 경로 모두 live-ok 모양인데 `password`가 서로 같다(블록이 두 값의 SHA-256을 Ordinal로 비교 — 값 · 해시 미출력 · 리뷰 r1 C1). 앞의 SKIP 2줄은 경로별 모양 판정이고 이 STOP이 두 경로 쌍 판정이다. 이 블록은 경로마다 독립 RNG로 만들므로 같은 값은 블록 밖에서 들어간 것이다. dev 값은 `jt-dev`의 `assert-kafka-env`(2026-11-02 T059 분할 전의 옛 공유 ES 이름이 `assert-env` — STOP 문구는 블록 원문 그대로)로도 복사되므로 dev 노출이 곧 prod SCRAM 자격 노출이 된다 — 판정 단계라 쓰기 0 | 어느 쪽이 블록 밖에서 들어갔는지 확인해 실행 기록에 남긴다(아래 ① 점검 블록 — 버전 이력 · 키 이름만 + 그 시각에 넣은 사람 · 작업) → **두 경로 모두** ② 삭제 블록으로 지운다(한 번에 한 경로) → 이 블록을 재실행한다(두 경로가 absent로 판정되어 독립 RNG 새 값 2개). 근거: 같은 값은 블록 밖(화면 · argv · 클립보드)을 거쳤다는 뜻이라 **남기는 쪽도 노출로 본다** — 블록이 만든 prod 값을 dev로 옮긴 경우 dev만 지우면 옮기려고 읽어 낸 그 prod 값이 SCRAM 자격으로 남는다(리뷰 r2 R3 · K7). 머지 전에는 소비자가 없어(ES는 머지 때 · `assert-kafka-env`(옛 `assert-env`)는 T059 — 2026-11-02 배포 · `identity-admin-env`는 T072) 둘 다 지워도 비용이 없다. 이 행은 「정리 판단」의 "이 블록의 실패한 실행이 만든 경로" 조건의 예외다. **머지 뒤에는 ② 삭제를 쓰지 않는다** — 값 교체는 회전(정식 절차 `secret-rotation.md` 후속 — T084)이므로 컨트롤러 · 사용자가 판단한다(소비자 반영은 ES 5분 · UO ≤ 120초) |
  | `STOP <경로> — put 거부(exit=…) · 재판정 absent` · 요약 `중단(put 거부 … — 재판정 absent · 쓰지 않았다)` | `-cas=0` put이 비 0으로 끝났고 **값 없이 다시 판정해도 경로가 없다 = 쓰지 않았다**(권한 · 연결 · CLI 오류 — CAS 거부가 아니다) · 뒤 경로 미실행 | 토큰 정책(`root`) · 창 C port-forward · `INFO vault CLI` 줄을 확인한 뒤 재실행. 같은 STOP이 반복되면 더 시도하지 않고 멈춘다 |
  | `STOP <경로> — put 거부(exit=…) · CAS 충돌(다른 값)` · 요약 `중단(put 거부 … 재판정 live v1 · 되읽기 값이 이 실행의 것과 다르다 = CAS 충돌 · 덮어쓰지 않았다)` | put 비 0 뒤 재판정이 live v1인데 되읽기 값(해시)이 이 실행의 값과 다르다 — 판정 뒤 다른 기록자가 그 경로를 썼다(판정 단계의 일시 `No value found` 오판 포함) · 덮어쓰지 않았다 | 재실행 — 이번엔 판정이 그 경로를 live로 본다(모양이 맞으면 SKIP · 아니면 live-mismatch) + 같은 시각에 이 경로를 쓴 다른 창 · 작업자를 확인한다 |
  | `OK   <경로> v1 — 기록됨(응답 유실 — 이 실행의 값 · put exit=… 뒤 재판정) · 되읽기 해시 일치(password)` · 집계 `응답 유실 뒤 재판정으로 검증 완료 1`(STOP 아님 — 뒤 경로 계속) | put 응답이 유실돼 CLI 자동 재시도(`VAULT_MAX_RETRIES` 기본 2)가 자기 기록과 CAS 충돌했지만, kv의 v1이 이 실행의 값임을 되읽기 해시로 확인했다 — 정상 완료와 같다 | 조치 없음. 실행 기록에 그 줄을 그대로 옮긴다(창 C 순단 신호 — 반복되면 port-forward를 다시 세운다) |
  | `STOP <경로> — 되읽기 실패(exit=…)` · `되읽기 응답을 해석하지 못했다` | put은 됐다(v1) — 되읽기만 실패(put 비 0 뒤 재판정 live v1에서 났다면 요약은 `결과 미확인(…)`) | **재실행이 복구다**(그 경로를 live로 판정 → 모양이 맞으면 SKIP) |
  | 요약 행 `결과 미확인(put 진행 중 중단 …)` · `결과 미확인(put exit=… — 재판정 <종류> …)` · 집계 `결과 미확인 1` | put이 도는 동안 중지됐다(Ctrl+C 등 — STOP 줄 없음) 또는 put 비 0 뒤 재판정 자체가 일시 오류 · dead · `current_version≠1`이어서 이 실행의 값이 기록됐는지 모른다 | 지우지 않고 **재실행한다**(있으면 live로 판정 → 모양이 맞으면 SKIP · 없으면 생성). 재판정이 dead였다면 재실행도 dead로 멈춘다 → dead 행 |
  | 요약 행 `생성 예정(판정 absent — 쓰기 확인 전)` · STOP 줄 없음 | 정지점 ②(`seed`)에서 중지했다(Ctrl+C · 창 닫기) — 쓰기 확인 전이라 쓰기 0 · 값을 만들지도 않았다 | 재실행(판정부터 다시 — 되돌릴 것이 없다) |
  | `STOP <경로> — 되읽기 해시 불일치(password)` · `되읽기 키 집합 불일치(…)` | 기록된 값(v1)이 블록이 만든 값과 다르다(CLI 동작 변화 의심 — `INFO vault CLI` 줄을 T045 VD-6 기록 · §4 T054 실행 기록(CLI v2.1.0)과 대조) | 재실행하면 대개 live-mismatch로 멈춘다 → 아래 「정리 판단」 |
  | `STOP <경로> — 쓰기 뒤 메타데이터가 current_version=1 · 삭제 없음이 아니다(<종류> · current_version=<n> …)` · 요약 `기록됨 — 메타데이터 확인 실패(…)` | 값은 되읽기 해시 대조까지 일치했다(v1 기록 · 대조 끝) — 그 뒤 metadata 판정만 어긋났다. 괄호 안 종류별로 조치가 다르다 | §4 T054 실패 표의 같은 행과 같다: `error` → 재실행(판정이 live로 보고 SKIP) · `live · current_version=2` → 재실행 + 같은 시각에 이 경로를 쓴 다른 창 · 작업자 확인 · `dead`(`delete_version_after` 삭제 예약) → 그 행의 값 없는 두 명령으로 키 · 마운트 설정을 보고, **`0s`로 고치기 전에는 정리하지 않는다** |

  **정리 판단(운영자 · 머지 전에만)**: gitops T056 PR이 **머지되기 전**(ExternalSecret이 아직 그 경로를 읽지 않는다)이고 그 경로가 이 블록의 실패한 실행이 만든 것(요약 표 · 버전 이력으로 확인 — 예외: 위 실패 표 「prod 와 dev 의 password 가 같다」 행의 두 경로)일 때만, 운영자 판단으로 그 경로의 모든 버전과 메타데이터를 지운 뒤(**되돌릴 수 없다**) 블록을 재실행한다. 경로를 손으로 넣는 한 줄 `vault kv metadata delete <경로>`는 쓰지 않는다 — 오타 · 복사 실수로 2경로 밖(예: 이미 소비 중인 `kv/platform/cloudflare/tunnel` · T054의 `kv/prod/db/identity_admin/owner`)을 넣으면 그 경로의 모든 버전이 영구 삭제된다. 판정(읽기)과 변경(삭제)은 **한 블록에 섞지 않는다**(2026-09-22 메모리 규칙 · T054 결정 C6): 아래 **① 점검 블록**(읽기 전용 — vault 쓰기 명령 0 · 상태 · 버전 이력 · 키 이름만, 값 출력 0)으로 먼저 보고 운영자가 판단한 뒤, **② 삭제 블록**(2경로 허용 목록 Ordinal · 지울 경로를 다시 그대로 타자 · 삭제 뒤 `No value found` 확인 · 조회/삭제 실패 · 잔존 · 삭제 뒤 조회 오류 = 중단)만 쓴다. 둘 다 창 D(`VAULT_ADDR`·`VAULT_TOKEN`은 `vault-unseal.md` §0 절대 규칙 1로 넣은 상태 — 블록은 둘을 만들지도 지우지도 않는다) · 통째로 붙여 넣어도 안전(`& { … }` 한 문 · 빈 줄 0 · TAB 0) · 한 번에 한 경로 · 첫 `Read-Host` 전에 클립보드를 비운다. 두 블록은 저장소 하네스가 **이 코드 펜스에서 그대로 추출해** 모의로 시험한다(`t056-blocks/harness.ps1` R1 · R2 정적 → GA · GB 런타임 — 펜스 안을 고치면 하네스를 다시 돌린다). **머지 뒤에는 지우지 않는다** — 그때의 값 교체는 회전 절차다(아래).

  ① 점검 블록(읽기 전용 — 지우지 않는다):

  ```powershell
  & {
    # [t056-cleanup-inspect] 읽기 전용 — vault 쓰기 명령 0 · 값 출력 0(상태 · 버전 이력 · 키 이름만) · 한 번에 한 경로 · 첫 Read-Host 전 클립보드 비움(§0 규칙 1로 붙인 토큰 잔류 방어)
    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $false
    try { Set-Clipboard -Value ' ' } catch { Write-Warning '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 직접 비운 뒤 계속한다' }
    $two = @('kv/prod/kafka/identity-admin', 'kv/dev/kafka/identity-admin')
    try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
    $p = Read-Host '점검할 kv 경로(STOP 줄의 경로 그대로 — T056 2경로 중 하나)'
    if (-not @($two | Where-Object { [string]::Equals($_, $p, [StringComparison]::Ordinal) }).Count) { throw '2경로 밖이다 — 중단(아무것도 조회하지 않았다)' }
    $raw = @(vault kv metadata get "-format=json" $p 2>&1)
    $rc = $LASTEXITCODE
    if ($rc -ne 0) {
      if (@($raw | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and ([string]$_).StartsWith('No value found at ', [StringComparison]::Ordinal) }).Count) { Write-Host "$p — absent(메타데이터 없음 — 지울 것이 없다 · 시드 블록이 absent 로 판정해 생성한다)"; return }
      throw "metadata 조회 실패(exit=$rc) — 판정 불가(창 C port-forward · 토큰 확인 뒤 재실행)" }
    $d = ((@($raw | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] }) -join "`n") | ConvertFrom-Json -DateKind String).data
    Write-Host "$p — current_version=$($d.current_version) · delete_version_after=$($d.delete_version_after) · 버전 이력(값 없음):"
    foreach ($v in $d.versions.PSObject.Properties) { Write-Host ('  v{0}  created={1}  deletion_time={2}  destroyed={3}' -f $v.Name, $v.Value.created_time, $v.Value.deletion_time, $v.Value.destroyed) }
    $o = @(vault kv get "-format=json" $p 2>$null)
    if ($LASTEXITCODE -ne 0) { Write-Host '  현재 버전 데이터: 읽지 못했다(exit≠0 — soft-delete · destroy · 버전 없음이면 정상)'; Write-Host '점검 끝 — 이 블록은 아무것도 쓰지 않았다. 지우려면 아래 ② 삭제 블록(머지 전에만)'; return }
    $dd = (($o -join "`n") | ConvertFrom-Json -DateKind String).data.data
    $o = $null
    if ($null -eq $dd) { Write-Host '  현재 버전 데이터: 없음(soft-delete · destroy)' }
    else { Write-Host ('  현재 버전 키 이름(값 미출력): ' + (@($dd.PSObject.Properties | ForEach-Object { $_.Name } | Sort-Object) -join ' · ')) }
    $dd = $null
    Write-Host '점검 끝 — 이 블록은 아무것도 쓰지 않았다. 지우려면 아래 ② 삭제 블록(머지 전에만)'
  }
  ```

  ② 삭제 블록(되돌릴 수 없다 — ①로 확인한 경로만 · 머지 전에만):

  ```powershell
  & {
    # [t056-cleanup-delete] 되돌릴 수 없다 — ① 점검 블록으로 확인한 경로만 · 2경로 허용 목록(Ordinal) · 경로 재입력 · 삭제 뒤 No value found 확인 · 한 번에 한 경로 · 첫 Read-Host 전 클립보드 비움(§0 규칙 1로 붙인 토큰 잔류 방어)
    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $false
    try { Set-Clipboard -Value ' ' } catch { Write-Warning '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 직접 비운 뒤 계속한다' }
    $two = @('kv/prod/kafka/identity-admin', 'kv/dev/kafka/identity-admin')
    try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
    $p = Read-Host '지울 kv 경로(① 점검 블록으로 확인한 경로 그대로 — T056 2경로 중 하나)'
    if (-not @($two | Where-Object { [string]::Equals($_, $p, [StringComparison]::Ordinal) }).Count) { throw '2경로 밖이다 — 중단(아무것도 지우지 않았다)' }
    $raw = @(vault kv metadata get "-format=json" $p 2>&1)
    $rc = $LASTEXITCODE
    if ($rc -ne 0) {
      if (@($raw | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and ([string]$_).StartsWith('No value found at ', [StringComparison]::Ordinal) }).Count) { throw "$p 는 이미 없다(absent) — 지울 것이 없다 · 중단(아무것도 지우지 않았다)" }
      throw "metadata 조회 실패(exit=$rc) — 중단(아무것도 지우지 않았다)" }
    $cv = ((@($raw | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] }) -join "`n") | ConvertFrom-Json -DateKind String).data.current_version
    $raw = $null
    try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
    $again = Read-Host "되돌릴 수 없다 — $p (current_version=$cv) 의 모든 버전과 메타데이터를 지운다. 진행하려면 이 경로를 다시 그대로 타자로 입력(그 외 = 중단)"
    if (-not [string]::Equals($again, $p, [StringComparison]::Ordinal)) { throw '입력이 경로와 다르다 — 중단(아무것도 지우지 않았다)' }
    $null = @(vault kv metadata delete $p 2>&1)
    $rc = $LASTEXITCODE
    if ($rc -ne 0) { throw "삭제 실패(exit=$rc) — 수동 확인: $p" }
    $chk = @(vault kv metadata get "-format=json" $p 2>&1)
    if ($LASTEXITCODE -eq 0 -or -not @($chk | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and ([string]$_).StartsWith('No value found at ', [StringComparison]::Ordinal) }).Count) { throw "삭제 확인 실패(경로가 남았거나 조회 오류) — 수동 확인: $p" }
    Write-Host "OK   $p — 모든 버전 · 메타데이터 삭제(No value found 확인). op1-seed-kafka.ps1 을 새 프로세스로 재실행한다(이 경로는 absent 로 판정돼 새로 생성된다)"
  }
  ```

  끝나면 `Remove-Item Env:VAULT_TOKEN, Env:VAULT_ADDR`만 하고(창 C port-forward · 창 A 터널은 그대로 둔다 — 재실행이 쓴다) 블록을 새 프로세스(`-File`)로 재실행한다(블록은 시작 전 `VAULT_TOKEN`이 있으면 멈춘다). 전체 창 종료 체크리스트(`vault-unseal.md` §0 — 창 C · 창 A 종료 포함)는 재실행이 끝난 뒤에 한다.
- **머지 뒤 확인**(agent-view kubeconfig — 값은 보지 않는다. Secret은 agent-view가 읽지 못한다 · ExternalSecret · KafkaUser는 읽는다 — gitops `platform/policies` ClusterRole `agent-view-extra`의 `external-secrets.io` · `kafka.strimzi.io`):

  ```powershell
  kubectl -n data get externalsecret kafka-user-identity-admin kafka-user-dev-identity-admin
  kubectl -n data get kafkauser identity-admin dev-identity-admin
  ```

  ES 2행 전부 STATUS `SecretSynced` · READY `True`이면 kv 2경로의 실재와 키 이름(`password`)이 증명된 것이다(ns `data`에는 T053 · T054의 ExternalSecret도 있으므로 이름을 지정한다 · ES 이름 = gitops T056 결정 D2). KafkaUser 2행은 CLUSTER `jt-kafka` · AUTHENTICATION `scram-sha-512` · AUTHORIZATION `simple` · READY `True` — UO가 그 Secret의 `password`로 SCRAM 자격을 만들었다는 뜻이다(UO가 만드는 자격 Secret · ACL · 토픽 확인은 gitops `platform/kafka-topics/README.md` §2).
- **늦은 시드(머지가 먼저 된 경우만 — 원칙은 위 「언제」의 머지 전 시드)**:
  1. 창 D에서 이 블록을 평소대로 실행한다(판정 · 생성 · 되읽기는 같다 — 요약 2행과 `판정: kv 2경로 준비 완료`까지 확인).
  2. 창 B(관리자 kubeconfig)에서 ES 2장에 `force-sync` 어노테이션을 건다. ESO는 ES 어노테이션이 바뀌면 백오프를 기다리지 않고 곧바로 다시 읽는다(`force-sync` 값 = 실행 시각 epoch — kv 값과 무관한 깨우기 표식이다 · 2026-10-19 실측 3–4초). **kubeconfig를 명령에 직접 적는다** — 시드 창(D)처럼 관리자 kubeconfig가 없는 창에서 치면 다른 기본 kubeconfig로 가서 `couldn't get current server API group list` · `NotFound`로 실패한다(2026-10-19 실측). 어노테이션은 ES에 남는다(Git 밖 · SSA diff 대상 아님 · 무해):

     ```powershell
     $kc = '<관리자 kubeconfig 경로>'
     $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
     kubectl --kubeconfig $kc -n data annotate externalsecret kafka-user-identity-admin kafka-user-dev-identity-admin "force-sync=$ts" --overwrite
     ```

  3. agent-view로 위 「머지 뒤 확인」의 첫 명령을 돌려 ES 2행 전부 `SecretSynced` · `True`를 본다(값은 보지 않는다). 이 시점에 Application health가 Healthy로 바뀌어도 **sync는 OutOfSync 그대로**다 — wave 1 리소스는 아직 없고, 없는(Missing) 리소스는 앱 health 집계에서 빠진다(Argo CD v3.5.2 `controller/health.go` :75–78). Healthy만 보고 끝내지 않는다.
  4. operation 상태를 본다(`kubectl -n argocd get app platform-kafka-topics -o jsonpath='{.status.operationState.phase} retry={.status.operationState.retryCount} {.status.operationState.message}'`):
     - **ⓐ 재시도 대기**(phase `Running` · message `… Retrying attempt #n at …`): 기다린다 — 다음 재시도가 Secret을 보고 wave 1까지 간다(재시도 대기 10·20·40·80·160 s). 이때 `.operation`에 손대지 않는다.
     - **ⓑ 재시도 소진**(phase `Failed` · message `… (retried 5 times).` · 조건 `SyncError`): 자동 sync가 같은 리비전을 다시 시도하지 않으므로 **수동 전체 Sync**한다. 방법(우선순위 순 — 2026-10-19 관찰자 판정):
       1. **Argo CD UI** — `platform-kafka-topics` → SYNC → 리소스 전부 선택 · PRUNE 끔 · Apply Out of Sync Only 끔 · Retry 끔 · Sync options는 미리 채워진 값 그대로(UI가 spec의 syncOptions 5개를 채운다) → SYNCHRONIZE.
       2. **CLI** — `argocd app sync platform-kafka-topics`를 **옵션 플래그 없이** 실행한다(syncOptions를 하나라도 주면 spec 목록 대신 그 목록으로 **대체**된다 · `--resource` · `--prune`도 주지 않는다).
       3. **관리자 kubeconfig만 있을 때** — JSON patch로 정상 경로(`SetAppOperation`)를 흉내 낸다: 옛 `status.operationState`를 지우고(그래야 옛 실패 기록이 새 기록에 섞이지 않는다) `.operation`을 넣는다 · `test`가 실패하면(진행 중 · 다른 op) 아무것도 바뀌지 않는다:

          ```powershell
          $kc = '<관리자 kubeconfig 경로>'
          $p = Join-Path $env:TEMP 'sync-op.json'
          @'
          [
            {"op":"test","path":"/status/operationState/phase","value":"Failed"},
            {"op":"remove","path":"/status/operationState"},
            {"op":"add","path":"/operation","value":{"initiatedBy":{"username":"operator-t056-late-seed"},"sync":{"revision":"<머지 sha 40자>","prune":false,"syncOptions":["ServerSideApply=true","CreateNamespace=true","Prune=confirm","Delete=confirm","SkipDryRunOnMissingResource=true"]}}}
          ]
          '@ | Set-Content -Path $p -Encoding utf8NoBOM
          kubectl --kubeconfig $kc -n argocd patch application platform-kafka-topics --type json --patch-file $p --dry-run=server
          kubectl --kubeconfig $kc -n argocd patch application platform-kafka-topics --type json --patch-file $p
          Remove-Item $p
          ```

       - **금지**: `.operation`만 넣는 `--type merge` patch — 2026-10-19 첫 실행이 이 방식이었다. Sync는 성공했지만 `status.operationState`를 비우지 않아 옛 실패 기록(`automated: true` · `retry.limit 5` · `retryCount 5`)이 새 기록에 남았고(컨트롤러가 operationState를 JSON merge patch로 쓴다), OperationStarted 이벤트 · RBAC · 진행 중 거부도 빠진다(§3 T056 관찰자 판정). 수동 Sync 뒤 기대값 = `retry=`(빈 값) · `initiatedBy`에 username만.
  5. agent-view로 「머지 뒤 확인」의 둘째 명령을 돌려 KafkaUser 2행 READY `True`를 본다 — wave 1이 적용되면 UO가 조정한다. 이미 있던 KafkaUser가 Secret 없음으로 NotReady였다면 UO의 다음 주기 조정(기본 120초 — Strimzi 1.2.0 `UserOperatorConfig` 기본 120000 ms · gitops `platform/kafka-topics/README.md` §1 · 이 클러스터 미실측)에서 Ready가 된다. 걸린 시간을 실행 기록에 남긴다.
- **회전은 이 소절 범위 밖**: kv 값 교체 → ESO `refreshInterval` 5m 안에 Secret 갱신 → UO가 다음 조정에서 Kafka의 SCRAM 자격을 새 비밀번호로 바꾼다 → 소비자(`assert-env` · `identity-admin-env`)도 같은 kv 경로를 5m 안에 다시 읽는다(Deployment는 Reloader 롤아웃 — data-model §8) — 그 사이 옛 값으로 새로 접속하는 소비자는 인증에 실패할 수 있다(새 값으로 재접속하면 회복). 절차 정본은 `docs/runbooks/secret-rotation.md`(T084에서 작성 — 아직 없다). **회전 값도 이 블록과 같은 형식이어야 한다**(경로마다 따로 만든 base64url 43자 · 앞뒤 공백·개행 없음 · prod/dev 서로 다른 값) — 다른 형식이면 검사 Job `kafka-assert`가 JVM을 띄우기 전에 두 검사를 FAIL로 닫고(gitops `platform/policies/tests/README.md` 형식 검사 · 리뷰 r2 K5) 이 블록의 재실행이 live-mismatch로 멈춘다(리뷰 r3 A2 · B4). 이 블록의 재실행은 회전이 아니다(live-ok는 건너뛴다).
- **실행 기록**: (운영자 실행 뒤 이 줄 아래에 추가 — 날짜·시각(KST, Z 병기) · 요약 2행 · `INFO vault CLI` 줄 · 머지 뒤 ExternalSecret 2장 `SecretSynced` · KafkaUser 2 `Ready` 확인 시각. 값·해시·토큰은 적지 않는다)
  - **2026-10-19 10:40–10:41 KST(01:40–01:41Z) · 첫 실행 · ⚠ 늦은 시드(gitops PR #52가 10:30:13 KST에 먼저 머지됐다 — §3 T056 사고) · `pwsh -NoProfile -File` 모드 · 정지점 ① root 토큰 → ② `seed` · STOP 0 · 경고 0**:
    - `INFO vault CLI: Vault v2.1.0 (cb6a54face072e372480d7cc2e64a3110b84756f), built 2026-08-31T13:29:27Z · Application ~\AppData\Local\Microsoft\WinGet\Links\vault.exe` — 종류 Application · 경로 `vault.exe` · `OK Vault 도달 · 초기화됨 · unsealed(seal type=ocikms · server 2.0.4)` · `OK 토큰 정책에 root 포함`
    - 판정: `PLAN … absent → 생성 예정` 2경로 · `판정 결과: 생성 예정 2 · 건너뜀(live-ok) 0 · 중단 0`
    - 요약 2행(전부 `생성 v1 · 되읽기 해시 일치(password)`): `kv/prod/kafka/identity-admin` · `kv/dev/kafka/identity-admin`
    - 집계: `이 실행이 kv 에 새로 쓴 경로: 2건(생성·검증 완료 2 · 응답 유실 뒤 재판정으로 검증 완료 0 · 기록 후 검증 실패 0) · 결과 미확인 0 · 건너뜀 0 · 중단 0 · 미실행 0` · `판정: kv 2경로 준비 완료(생성 또는 live-ok)`
    - 창 C port-forward 로그에 `error copying from local connection to remote stream … forcibly closed by the remote host` 줄이 연결마다 찍혔다 — vault CLI가 요청마다 연결을 닫을 때의 무해한 로그다(블록의 모든 호출 성공 · 되읽기 해시 일치).
    - 늦은 시드 2–4단계: ① 첫 `force-sync` annotate(10:41:54 KST)는 **시드 창(D)에서 실행해 관리자 kubeconfig가 없어** 다른 기본 kubeconfig로 가서 실패(`couldn't get current server API group list` · `NotFound`) → ② 창 B에서 `kubectl --kubeconfig <관리자> -n data annotate externalsecret kafka-user-identity-admin kafka-user-dev-identity-admin "force-sync=<epoch>" --overwrite` → 2장 `SecretSynced` · `True`(LAST SYNC 17–18s · `refreshTime` 01:44:25–26Z) → ③ Application operation이 이미 Failed(01:38:06Z · retried 5 times)라 수동 전체 Sync(`kubectl --kubeconfig <관리자> -n argocd patch application platform-kafka-topics --type merge --patch-file <operation JSON>` — initiatedBy.username `operator-t056-late-seed` · revision `b232956…` · prune false · 표준 syncOptions 5) → 01:45:12–16Z Succeeded → ④ KafkaUser 2 `Ready=True` 01:45:16–17Z(wave 1 적용 직후 — UO 첫 조정에서) · KafkaTopic 4 `Ready=True` · CA 미러 5장 `SecretSynced`. 머지 → 전부 Ready = 15분(시드 대기 포함) · 시드 → Ready = 약 5분.
    - **교훈(이 소절에 반영)**: 「늦은 시드」 2단계의 annotate는 `--kubeconfig`를 명령에 직접 적는다 · 4단계 수동 Sync는 UI → CLI(플래그 없이) → JSON patch(옛 `status.operationState` 제거 포함) 순 · `.operation`만 넣는 merge patch는 금지(옛 실패 기록이 섞인다 — §3 T056 관찰자 판정).

### T057 — Dragonfly ACL · 비밀번호 시드(kv 7경로 · 랜덤)

**목적**: gitops T057 PR(`platform/dragonfly/` — wave 0 ExternalSecret 2(`dragonfly-dev-acl` · `dragonfly-prod-acl`) → Secret의 키 `users.acl` → wave 1 Deployment 2의 `--aclfile /etc/dragonfly/users.acl`)이 처음부터 `SecretSynced`가 되도록, **머지 전에** Vault kv 7경로에 Dragonfly 사용자 비밀번호 5개를 경로마다 따로 랜덤 생성해 넣고, env마다 그 SHA-256으로 aclfile 전문을 렌더해 넣는다 — 그래야 Dragonfly가 첫 기동에서 그 aclfile로 사용자를 싣는다. aclfile이 없거나 한 줄이라도 파싱 오류가 있으면 Dragonfly v1.40.1은 파일 전체를 버리고 **default nopass(무인증)**로 기동한다(build-notes 「T057」 1차 자료 · gitops `platform/dragonfly/README.md` §1). 블록 정본은 `specs/003-platform-foundation/design/t057-blocks/op1-seed-dragonfly.ps1`(T056 `op1-seed-kafka.ps1`의 파생 — 원칙 (a)–(h) · 정지점 · 판정/쓰기 단계 분리 · `-cas=0` JSON stdin · 되읽기 SHA-256 대조 · 응답 유실 재판정 · 조건부 정리 · 요약 표는 같고, 경로 · 키 집합 · url 조립 · acl 렌더 · live 판정 규칙 · 의존 · 쌍 판정만 다르다)이고, 결정 대응 · 모의 하네스(`harness.ps1` — 2026-10-22 결과는 같은 디렉터리 `README.md` §4) · 남은 위험은 같은 디렉터리 `README.md`에 있다.

- **언제**: gitops T057 PR **머지 전**(gitops `platform/dragonfly/README.md` §0 선행 조건 **P1**). 머지가 먼저 되면 wave 0의 ExternalSecret 2장이 kv 없음으로 `SecretSyncedError`(Degraded)가 되고, operation은 wave 1(PVC 2 · Deployment 2)을 적용하지 못한 채 Failed로 닫힌다. Application `platform-dragonfly`는 예외 없는 표준 syncPolicy라 기본 재시도(대기 10·20·40·80·160 s ≈ 5분 — §4 T056 「언제」와 같다)가 끝나면 더 시도하지 않는다. 재시도가 도는 동안 시드해도 저절로 회복한다고 기대하지 않는다(ESO의 ES 재조정은 실패가 이어질수록 지수 백오프로 벌어진다). **머지 명령은 아래 「판정」의 출력을 컨트롤러에게 붙인 뒤에만 나온다**(2026-10-19 T056 사고 — kv 시드 전 머지 · 교훈 「머지 명령은 선행 조건 출력 확인 뒤에만」). 머지가 먼저 됐다면 아래 「늦은 시드」를 따른다.
- **경로·값**(값은 이 블록이 만든다 — 이 표에는 값이 없다):

  | kv 경로 | 키 | 사용자 · env | 소비자 |
  |---|---|---|---|
  | `kv/dev/dragonfly/admin` | `password` | `admin` · dev | 운영자(런북 · `ACL LOAD` · VD-4 대체 조회) — ESO 소비자 없음 |
  | `kv/dev/dragonfly/identity-admin` | `password` · `url` | `identity-admin` · dev | 뒤에 `jt-dev`의 `identity-admin-env`(store `vault-dev` · T072) · 검사 Job ES `jt-dev/assert-data-env`가 `url`을 읽는다(옛 공유 ES `assert-env` — T059가 분할 · 2026-11-02 배포) |
  | `kv/dev/dragonfly/sample-pod` | `password` · `url` | `sample-pod` · dev(검사 전용) | 검사 Job ES `jt-dev/assert-data-env`가 `url`을 읽는다(옛 `assert-env`) |
  | `kv/dev/dragonfly/acl` | `users.acl` | — · dev | gitops ExternalSecret `data/dragonfly-dev-acl`(store `vault-data`) → Deployment `dragonfly-dev`의 aclfile 마운트 |
  | `kv/prod/dragonfly/admin` | `password` | `admin` · prod | 운영자 — ESO 소비자 없음 |
  | `kv/prod/dragonfly/identity-admin` | `password` · `url` | `identity-admin` · prod | 뒤에 `jt-prod`의 `identity-admin-env`(store `vault-prod` · T072) |
  | `kv/prod/dragonfly/acl` | `users.acl` | — · prod | gitops ExternalSecret `data/dragonfly-prod-acl` → Deployment `dragonfly-prod`의 aclfile 마운트 |

  prod에 `sample-pod` 경로는 **없다**(계약 — dev 전용 검사 계정 · prod aclfile에도 그 줄이 없다). `password` = `RandomNumberGenerator` 32바이트 → base64url(패딩 없음 · 43자 · `A–Z a–z 0–9 - _` — URL · 셸에서 인코딩이 필요 없다 · T054 · T056과 같은 생성기). `url` = `redis://` + 사용자 이름 + `:` + 같은 경로의 `password` + `@dragonfly-<env>.data.svc:6379/0`(계약 `DRAGONFLY_URL` — 사용자 이름 = kv 경로의 마지막 토큰 · env = 경로의 env). `users.acl` = 아래 줄을 **LF로만** 잇고 끝에 LF 1개(CR · 탭 · 빈 줄 · 앞뒤 공백 0 · 줄마다 토큰 ≥ 4 — build-notes 「T057」 D6 · default 줄은 F12 정정):

  ```text
  USER default OFF +auth +hello
  USER admin ON #<H(admin)> ~* &* +@all
  USER identity-admin ON #<H(identity-admin)> ~revoked:* ~identity-admin:* +@all
  USER sample-pod ON #<H(sample-pod)> %R~revoked:* ~sample-pod:* +@all
  ```

  > **T075 보정 2026-11-17 — 지금 규칙(UD-9 = B2)**: 위 코드 펜스는 T057 시드 당시(옛 규칙)의 꼴이다. 지금은 pod 사용자 줄(`identity-admin` · `sample-pod`) 끝에 B2 꼬리 `-@admin -@dangerous -client`가 붙는다 — `USER identity-admin ON #<H(identity-admin)> ~revoked:* ~identity-admin:* +@all -@admin -@dangerous -client` · `USER sample-pod ON #<H(sample-pod)> %R~revoked:* ~sample-pod:* +@all -@admin -@dangerous -client`(default · admin 줄은 그대로). 렌더 정본은 T075 W-6 블록(`specs/003-platform-foundation/design/t075-blocks/w6-render-dragonfly-acl.ps1`)이고 절차는 §4 T075다.

  첫 줄(default)은 `OFF`(비인증 명령은 `-NOAUTH`) + `+auth +hello`뿐이다 — Dragonfly v1.40.1은 NOAUTH 관문을 지난 `AUTH` · `HELLO`를 **연결의 현재 사용자(default)의 ACL**로 검사하므로(`main_service.cc` :1403–1407 → `IsUserAllowedToInvokeCommand` · `kAuth`/`kHello` = FAST|CONNECTION) default가 `-@all`이면 파일은 적재돼도 **아무도 인증하지 못한다**(2026-10-22 VD-4 1차 실측 `AUTH failed: NOPERM default has no ACL permissions` · 로컬 v1.40.1 재현 · build-notes 「T057」 F12 — 그 전에 렌더한 acl은 아래 「ACL 파일 갱신」으로 다시 렌더한다). `+auth +hello`가 최소 권한이다(비인증 연결의 다른 명령은 NOAUTH 관문이 먼저 막는다 · `ACL LIST`의 default 행 = `user default off resetchannels -@all +auth +hello $all`). 마지막 `sample-pod` 줄은 dev에만 있다(prod는 앞 3줄). `<H(u)>` = 그 env 사용자 `u`의 `password`(UTF-8) SHA-256 **소문자 hex 64자** — ns `data`의 Secret에는 평문 비밀번호가 실리지 않고 `ACL LIST`에는 15자 축약만 보인다. 블록은 env마다 사용자 경로를 먼저 쓰고 그 비밀번호(이미 있던 사용자 경로는 판정 단계에서 읽은 live 값)로 acl을 렌더해 쓴다(순서 = 위 표 순서 · dev → prod). 사용자 비밀번호 5개는 서로 달라야 한다(블록이 SHA-256으로 비교한다 — dev 값은 `jt-dev`의 `assert-env`로도 복사되고 `admin`은 전권이다). 또 jt-dev pod는 `dragonfly-prod.data.svc:6379`에도 L4로 닿는다(NetworkPolicy 매트릭스의 jt-dev → data 규칙이 podSelector `{}`라 두 인스턴스를 모두 연다 — pg-main과 같은 기존 설계 · 정책 변경 0) — env 격리는 **ACL만**이다: 비밀번호 5개 상이 · prod aclfile에 `sample-pod` 없음 · 공유 이름 `identity-admin`은 env마다 다른 비밀번호(리뷰 r1 K2).
- **사전**(블록 밖 — 창 표기는 `docs/runbooks/vault-unseal.md` §0, 이 블록은 창 D · §4 T054 · T056 「사전」 1–5와 같다):
  1. 창 C·D에서 `vault-unseal.md` §0 **창 시작 체크리스트**(`SaveNothing` · 전사 없음 — 전사 정책은 그 체크리스트가 PowerShellCore 키(+ `UseWindowsPowerShellPolicySetting` 분기)로 본다 · **클립보드 기록 0** — 켜져 있으면 블록이 첫 검사에서 멈춘다). PowerShell **모듈 로깅 정책**(`HKLM`/`HKCU:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging`의 `EnableModuleLogging` — 그 키의 `UseWindowsPowerShellPolicySetting`이 1이면 Windows PowerShell 쪽 키도)이 켜져 있어도 블록이 첫 검사에서 멈춘다(켜진 채로는 kv · 토큰 조회 응답 원문 — 비밀번호 · url · acl · root 토큰 — 이 이벤트 4103에 남는다). 창 D에서는 체크리스트의 마지막 줄(`$env:KUBECONFIG` 설정 · `kubectl config current-context`)을 건너뛴다 — 이 블록과 아래 「정리 판단」 두 블록은 kubectl을 쓰지 않는다.
  2. 창 C: 관리자 kubeconfig로 `kubectl -n vault port-forward svc/vault 18200:8200`. 블록 자신은 kubectl을 쓰지 않는다(창 D에는 관리자 kubeconfig가 필요 없다).
  3. 창 D: `Get-ChildItem Env:VAULT_*` 결과 없음(`VAULT_ADDR=http://127.0.0.1:18200`만 허용 — 다른 `VAULT_*`가 있으면 블록은 그 변수를 건드리지 않고 멈춘다) · `~/.vault-token` 없음.
  4. 비밀번호 관리자(PM)의 root 토큰 항목(§0 토큰 표 ⑥ — T044 D4: 시드는 root로, revoke 보류).
  5. 붙여넣기로 실행할 때만: 창 D를 `pwsh -NoProfile`로 **새로 연 창**으로 쓴다(프로필이 `vault`·`Read-Host`·`ConvertFrom-Json`을 함수·별칭으로 가리거나 `Set-PSDebug -Trace`·중단점을 켜 두는 경로가 없는 창) + PSReadLine 로드 확인 1줄(블록 머리 주석 ⑤).
- **실행**(창 D — 둘 중 하나):

  > **T075 보정 2026-11-17 — op1 = 옛 판(`+@all`) — 실행하지 않는다(되돌림 갈래 제외 · 사용자 확인 뒤).** 이 블록은 옛 규칙(pod 사용자 줄 꼬리 `+@all`)을 렌더한다. UD-9 뒤의 시드 · 재렌더 · 회전은 T075 W-6 블록이 한다(§4 T075). 평시에는 실행하지 않는다 — UD-9 되돌림 갈래(§4 T075 「실패 갈래」 ②)에서만, 사용자 확인 뒤에 쓴다.

  ```powershell
  pwsh -NoProfile -File D:\code\joshuatech_ver2\specs\003-platform-foundation\design\t057-blocks\op1-seed-dragonfly.ps1   # 권장: 새 프로세스 — env·변수가 프로세스와 함께 사라진다
  ```

  또는 파일 전문 붙여넣기(전체가 `& { … }` 한 문 · 빈 줄 0). **붙여넣기는 위 사전 5의 새 창(`pwsh -NoProfile`)에서만 한다** — 블록 첫 문장 `Set-PSDebug -Off`(창에 켜져 있던 `-Trace`가 root 토큰 · 비밀번호 · url · acl 대입을 찍지 않게)와 그 부수 효과(그 창의 전역 strict 모드도 꺼진다 — 창은 끝나면 닫는다)는 §4 T054 「실행」과 같다. **root 토큰을 붙이기 전에** 화면의 `INFO vault CLI` 줄에서 명령 종류가 `Application`이고 경로가 `vault.exe`로 끝나는지 본다(`.cmd`/`.bat` 래퍼도 `Application`으로 보인다). 아니면(함수 · 별칭 · 래퍼가 `vault`를 가리고 있다) 토큰을 붙이지 말고 Ctrl+C로 끝낸 뒤 원인을 확인한다(`-File` 실행에서도 같다). **소요** ≈ 1분 미만(Vault 호출 31회 — `version` 1 · `status` 1 · `token lookup` 1 · 판정 `metadata get` 7 · 경로마다 put · 되읽기 `kv get` · `metadata get` 3×7; 재실행(전부 live-ok)은 17회 — 하네스 S01 · S17이 센다). 한 줄에서 1분 넘게 멈추면 창 C port-forward를 본다 — 끊겼으면 연결 거부 또는 CLI 타임아웃 뒤 STOP으로 끝난다(재실행은 안전 — 아래 실패 표). **정지점(입력 순서)**: ① **root 토큰** — 보안 입력(빈 입력 = 중단 · 붙여넣은 직후 클립보드를 비운다 · `hvs.`로 시작하지 않으면 Vault로 보내지 않고 중단) ② **`seed`** — 쓸 경로 목록(값 없음 · 경로마다 키 · 사용자 · 소비자 · 쓰는 순서 그대로)을 보여 준 뒤의 쓰기 확인(쓸 경로가 0이면 나오지 않는다). 입력은 가려진다(`-MaskInput` — `*`로 보인다). 그 밖의 입력 · 빈 Enter · 앞뒤 공백 · 대문자(`SEED`)는 쓰기 0으로 중단한다.
- **기대 출력**(첫 실행 — 값 · 해시 · acl 내용 · 토큰은 어디에도 나오지 않는다 · 하네스 S01의 화면 출력에서 `INFO` · `OK Vault` 줄만 실물 모양으로 바꿨다 · 블록은 `쓸 경로` 줄과 요약 머리 앞에 빈 줄을 하나씩 낸다):

  ```text
  INFO vault CLI: Vault v… · Application ~\…\vault.exe — JSON stdin 형식은 T045 블록(2026-09-21 · VD-6 실측) · T054 블록(2026-10-15) · T056 블록(2026-10-19)의 되읽기 해시 일치로 CLI v2.1.0 에서 확인했다 — 줄바꿈(LF)이 든 값(users.acl)은 이 블록이 처음이다(…)
  OK   Vault 도달 · 초기화됨 · unsealed(seal type=ocikms · server 2.0.4)
  OK   토큰 정책에 root 포함 — 판정(읽기 전용)을 시작한다
  PLAN kv/dev/dragonfly/admin — absent → 생성 예정
  PLAN kv/dev/dragonfly/identity-admin — absent → 생성 예정
  PLAN kv/dev/dragonfly/sample-pod — absent → 생성 예정
  PLAN kv/dev/dragonfly/acl — absent → 생성 예정
  PLAN kv/prod/dragonfly/admin — absent → 생성 예정
  PLAN kv/prod/dragonfly/identity-admin — absent → 생성 예정
  PLAN kv/prod/dragonfly/acl — absent → 생성 예정
  판정 결과: 생성 예정 7 · 건너뜀(live-ok) 0 · 중단 0
  쓸 경로 7개(이 순서로 쓴다) — 값(password · url · users.acl)은 이 블록이 만든다(password 는 경로마다 따로 랜덤 · acl 은 그 env 사용자 비밀번호로 렌더 — 화면에 나오지 않는다):
    - kv/dev/dragonfly/admin  (키 password · 사용자 admin — 운영자 전용 · ESO 소비자 없음)
    - kv/dev/dragonfly/identity-admin  (키 password · url · 사용자 identity-admin — 뒤에 vault-dev <pod>-env(T072) · 검사 Job jt-dev/assert-env)
    - kv/dev/dragonfly/sample-pod  (키 password · url · 사용자 sample-pod(검사 전용) — 검사 Job jt-dev/assert-env)
    - kv/dev/dragonfly/acl  (키 users.acl · dev 사용자 비밀번호의 SHA-256 으로 렌더 — ExternalSecret data/dragonfly-dev-acl → Deployment dragonfly-dev)
    - kv/prod/dragonfly/admin  (키 password · 사용자 admin — 운영자 전용 · ESO 소비자 없음)
    - kv/prod/dragonfly/identity-admin  (키 password · url · 사용자 identity-admin — 뒤에 vault-prod <pod>-env(T072))
    - kv/prod/dragonfly/acl  (키 users.acl · prod 사용자 비밀번호의 SHA-256 으로 렌더(sample-pod 없음) — ExternalSecret data/dragonfly-prod-acl → Deployment dragonfly-prod)
  (정지점 ② seed)
  OK   kv/dev/dragonfly/admin v1 — 생성 · 되읽기 해시 일치(password)
  OK   kv/dev/dragonfly/identity-admin v1 — 생성 · 되읽기 해시 일치(password·url)
  OK   kv/dev/dragonfly/sample-pod v1 — 생성 · 되읽기 해시 일치(password·url)
  OK   kv/dev/dragonfly/acl v1 — 생성 · 되읽기 해시 일치(users.acl)
  OK   kv/prod/dragonfly/admin v1 — 생성 · 되읽기 해시 일치(password)
  OK   kv/prod/dragonfly/identity-admin v1 — 생성 · 되읽기 해시 일치(password·url)
  OK   kv/prod/dragonfly/acl v1 — 생성 · 되읽기 해시 일치(users.acl)
  --- T057 Dragonfly ACL · 비밀번호 시드 결과 요약(값 없음 — 런북 bootstrap.md §4 T057 소절에 그대로 기록) ---
  kv/dev/dragonfly/admin             생성 v1 · 되읽기 해시 일치(password)
  kv/dev/dragonfly/identity-admin    생성 v1 · 되읽기 해시 일치(password·url)
  kv/dev/dragonfly/sample-pod        생성 v1 · 되읽기 해시 일치(password·url)
  kv/dev/dragonfly/acl               생성 v1 · 되읽기 해시 일치(users.acl)
  kv/prod/dragonfly/admin            생성 v1 · 되읽기 해시 일치(password)
  kv/prod/dragonfly/identity-admin   생성 v1 · 되읽기 해시 일치(password·url)
  kv/prod/dragonfly/acl              생성 v1 · 되읽기 해시 일치(users.acl)
  이 실행이 kv 에 새로 쓴 경로: 7건(생성·검증 완료 7 · 응답 유실 뒤 재판정으로 검증 완료 0 · 기록 후 검증 실패 0) · 결과 미확인 0 · 건너뜀 0 · 중단 0 · 미실행 0
  판정: kv 7경로 준비 완료(생성 또는 live-ok) — gitops T057 PR 머지 전제 충족 · 이 출력을 컨트롤러에게 붙인 뒤에만 머지한다 · …
  창 종료 체크리스트(docs/runbooks/vault-unseal.md §0 · 창 D): …
  ```

  재실행이면 7경로가 `SKIP … — live-ok(…)`로 나오고(acl 경로는 `키 1 = users.acl · 그 env 의 live 사용자 비밀번호로 렌더한 결과와 Ordinal 일치`) `INFO 쓸 경로 없음 — 7경로 모두 live-ok(…)` 뒤 쓰기 확인 정지점이 없다(값을 다시 만들지 않는다 — 회전이 아니다).
- **판정**: 요약 7행이 전부 `생성 v1 · 되읽기 해시 일치(…)` · `기록됨(응답 유실 — 이 실행의 값 …) · 되읽기 해시 일치(…)`(put 응답 유실 뒤 재판정으로 검증된 경로 — 정상 완료와 같다, 아래 실패 시 표) 또는 `건너뜀(live-ok — 덮어쓰지 않았다)`이고 `판정: kv 7경로 준비 완료` 줄이 나오면 머지 전제가 충족된 것이다. **이 출력(요약 7행 · 집계 줄 · 판정 줄 · `INFO vault CLI` 줄 — 값 없음)을 컨트롤러에게 붙인 뒤에만 컨트롤러가 머지 명령을 낸다** — 운영자는 이 출력 없이 gitops T057 PR을 머지하지 않는다. 이 소절 끝 「실행 기록」에 날짜 · 요약 7행 · `INFO vault CLI` 줄(실행 파일 종류 · 경로 포함 — 사용자 프로필 경로는 블록이 `~`로 줄여 낸다)을 옮겨 적고(값 없음), `vault-unseal.md` §0 창 종료 체크리스트를 한다.
- **실패 시**(`STOP` 사유별 조치 — 수동 확인은 `vault-unseal.md` §0 절대 규칙 1로 `VAULT_ADDR`·`VAULT_TOKEN`을 다시 넣고 하며, **값을 출력하는 명령은 쓰지 않는다**. 문구와 뜻은 §4 T054 · T056 실패 표와 같고, 이 표는 Dragonfly 7경로 · 키 집합 1/2/1에 맞춘 판이다 — url · acl · 의존 · 쌍 판정 행이 T057에 새로 있다):

  | 출력 | 뜻 | 조치 |
  |---|---|---|
  | `클립보드 기록 …` · `~/.vault-token 존재` · `VAULT_* 환경 변수가 이미 있다: <이름>` · `PowerShell 7.5 이상` · `vault CLI 를 찾을 수 없다` | 창 전제 미충족 — 아무것도 묻지 않았다 | 창 시작 체크리스트 · 이름이 나온 변수를 확인한 뒤 `Remove-Item Env:<이름>` · 재실행 |
  | `PowerShell 모듈 로깅 정책이 켜져 있다(<키>)` | 그룹 정책(GPO)의 모듈 로깅 — 켜진 채로 실행하면 응답 원문(비밀번호 · url · acl · root 토큰)이 이벤트 로그 4103에 남는다 · 아무것도 묻지 않았다 | 정책을 끌 수 있으면 끄고 새 창에서, 끌 수 없으면 정책이 없는 PC에서 실행한다(정책을 우회하지 않는다) |
  | `Vault 도달 실패 또는 status 응답 해석 실패` · `Vault sealed` · `Vault 미초기화` · `vault status 가 unsealed 인데 exit=…` | 창 C port-forward 끊김(파드 교체 뒤 끊긴다) 또는 Vault 상태 — 토큰을 묻기 전이다 | 창 C 재수립 · `vault-unseal.md` §1 · 재실행 |
  | 경고 `클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다 …`(STOP 아님 — 시드는 계속된다) | 다른 프로그램(원격 데스크톱 `rdpclip` · 클립보드 관리자)이 클립보드를 잡고 있어 블록이 비우지 못했다 | 보는 즉시 PM의 클립보드 지우기 또는 아무 텍스트 복사로 직접 덮어쓴다(다른 창에 붙여 넣지 않는다) · 원인 프로그램을 닫는다 · 실행 기록에 경고가 나왔다고 적는다 |
  | `입력이 Vault 토큰 형식…` · `root 토큰 확인 실패` · `토큰 정책에 root 가 없다` | 다른 PM 항목을 붙였거나 토큰이 무효 — 쓰기 0. `입력이 Vault 토큰 형식…`은 root 토큰이 `hvs.` 접두가 아닐 때도 나온다(블록의 가정 — T054 · T056 첫 실행에서는 통과했다) | PM 항목 확인 · 재실행. 맞는 항목인데도 같은 줄이 나오면 더 시도하지 않고 멈춘다(블록의 토큰 형식 가정을 고쳐야 한다) |
  | `STOP <경로> — 판정 불가: …`(`metadata 조회 exit=…` · `kv get exit=…` · `kv get 응답을 해석하지 못했다(원문 미출력)`) | 일시 오류 · 권한 · 응답 해석 실패(잘린 JSON 등. 재실행해도 반복되면 `password`와 대소문자만 다른 키가 함께 있는 값일 수 있다 — 하네스 S04i) — 판정 단계라 쓰기 0 | 재실행. 반복되면 값 없는 진단만 한다: 아래 ① 점검 블록(상태 · 버전 이력 · 키 이름) 또는 kv get 쪽 종료 코드만 `vault kv get "-format=json" <경로> > $null; "exit=$LASTEXITCODE"`(stdout은 버린다). 표 형식 `vault kv get <경로>`는 쓰지 않는다(성공하면 password · url · acl이 화면에 나온다) |
  | `STOP <acl 경로> — 판정 불가: 같은 env 의 사용자 경로 <경로> 가 live-ok 가 아니라 acl 을 대조하지 않았다(…)` | 같은 env의 사용자 경로가 STOP(live-mismatch · dead · 판정 불가)이라 acl을 렌더할 비밀번호가 확정되지 않았다(결정 B4) — acl 값은 읽지도 않았다 · 쓰기 0 | 그 사용자 경로의 STOP 행을 먼저 처리하고 재실행한다 |
  | `STOP <경로> — dead: …` | 현재 버전이 soft-delete · destroy이거나 메타데이터만 있다 — 쓰기 0 | 아래 ① 점검 블록으로 버전 상태만 본다(값 없음) → 「정리 판단」 |
  | `STOP <사용자 경로> — live-mismatch: 키 집합 불일치(…)` · `password 길이가 43이 아니다(…)` · `password 에 base64url 밖의 문자가 있다(…)` · `<키> 값이 문자열이 아니다` | 이미 값이 있는데 키 집합이 정확히 `password`(admin) · `password`·`url`(identity-admin · sample-pod)이 아니거나 `password`가 base64url 43자 문자열이 아니다 — 쓰기 0 · 덮어쓰지 않는다 · 자동으로 고치지 않는다 | 아래 ① 점검 블록으로 키 이름만 본다 → 「정리 판단」(정정 블록은 이 과제 범위 밖). 다른 키가 있으면 그 값은 이 블록이 만든 것이 아니다 — 넣은 사람 · 작업을 먼저 확인한다 |
  | `STOP <사용자 경로> — live-mismatch: url 스킴 · 사용자 불일치(…)` · `url 호스트 · 포트 · db 불일치(…)` · `url 비밀번호 불일치(…)` | `url`이 정확히 `redis://` + 사용자 + `:` + 같은 경로 `password` + `@dragonfly-<env>.data.svc:6379/0`이 아니다(사용자 이름 · 스킴 · env 호스트 · 포트 · db · 끝 개행 · 다른 비밀번호 — 분류만 보이고 값은 출력하지 않는다) — 쓰기 0 | ① 점검 블록으로 키 이름 · 버전 이력만 본다 → 「정리 판단」으로 **그 사용자 경로와 같은 env의 acl 경로**를 지운 뒤 재실행(acl이 남아 있으면 재실행이 아래 「absent 인데 acl 이 이미 있다」로 멈춘다) |
  | `STOP <acl 경로> — live-mismatch: acl 내용 불일치(…)` · acl 경로의 `키 집합 불일치(…)` · `users.acl 값이 문자열이 아니다` | acl이 그 env의 live 사용자 비밀번호로 렌더한 결과와 1바이트라도 다르다(CR · 대문자 hex · 끝 줄바꿈 · BOM · 낡은 비밀번호 — 회전 반쪽 · 줄 누락 · prod에 `sample-pod` 줄 — 내용 · 모양은 출력하지 않는다) — 쓰기 0 · 덮어쓰지 않는다 | 사용자 경로들은 live-ok다(위 SKIP 줄). 머지 전이면 ① 점검 블록으로 acl 경로의 버전 이력을 보고(그 acl이 이 블록의 실패한 실행이나 블록 밖에서 들어간 것인지) → ② 삭제 블록으로 **acl 경로만** 지운다 → 재실행하면 live 사용자 비밀번호로 다시 렌더해 acl만 쓴다(사용자 경로 put 0) |
  | `STOP <acl 경로> — live-mismatch: 같은 env 의 사용자 경로 <경로> 가 absent 인데 acl 이 이미 있다 — 이 acl 은 이 실행이 모르는 비밀번호를 가리킨다(…)` | 그 env의 사용자 경로가 하나라도 없는데 acl이 남아 있다(결정 B4 — 예: 사용자 경로만 정리하고 acl을 남겼다) · 그 acl은 이 실행이 만들 새 비밀번호와 맞지 않는다 — acl 값은 읽지도 않았다 · 쓰기 0 | 머지 전이면 ② 삭제 블록으로 그 acl 경로를 지운다(남은 사용자 경로는 그대로 두면 재실행이 live-ok로 건너뛰고 그 값으로 다시 렌더한다) → 재실행 |
  | 사용자 경로 전부 `SKIP <경로> — live-ok(…)` + acl 경로만 `PLAN <acl 경로> — absent → 생성 예정` · `판정 결과: 생성 예정 <acl 수> · 건너뜀(live-ok) <나머지> · 중단 0`(STOP 아님) | **정상이다** — 사용자 경로는 live-ok로 건너뛰고(값 불변) acl만 그 live 비밀번호로 다시 렌더해 쓴다(결정 B4ⓑ · 하네스 S35a · S35b). 아래 「ACL 파일 갱신」(acl 2경로 삭제 뒤 — 생성 예정 2 · 건너뜀 5)이나 acl만 지운 「정리 판단」 뒤의 재실행에서 나온다. (T075 보정 2026-11-17) UD-9 재렌더(§4 T075 적용 순서 3단계)에서 같은 꼴은 T075 W-6 블록에서 나온다 — 이 블록(op1)으로 재렌더하지 않는다 | 조치 없음 — 쓸 경로 목록이 acl 경로뿐인지 보고 `seed`. 「ACL 파일 갱신」 중인데 사용자 경로가 `PLAN`(생성 예정)으로 나오면 `seed`를 입력하지 않는다(Ctrl+C = 쓰기 0 — 사용자 경로가 없어졌다 = 새 비밀번호 = 회전이 된다 · 컨트롤러에게 보고) |
  | `STOP <경로> — password 가 <다른 경로> 의 것과 같다 — 사용자 비밀번호 5개는 전부 달라야 한다(…) · 값 미출력 · 쓰기 0`(같은 값 경로 전부 — 경로별 `SKIP … live-ok` 줄 뒤) · 요약 `중단(다른 사용자 경로와 password 가 같다 — 값 미출력 · 쓰기 0)` | live-ok 모양인 사용자 경로끼리 `password`가 같다(블록이 SHA-256을 Ordinal로 비교 — 값 · 해시 미출력 · 결정 B5). 이 블록은 경로마다 독립 RNG로 만들므로 같은 값은 블록 밖에서 들어간 것이다. dev 값은 `assert-env`로도 복사되고 `admin`은 전권이라 한쪽 노출이 다른 쪽 노출이 된다 — 판정 단계라 쓰기 0 | 어느 쪽이 블록 밖에서 들어갔는지 확인해 실행 기록에 남긴다(① 점검 블록 — 버전 이력 · 키 이름만) → **같은 값을 가진 경로 모두 + 그 env의 acl 경로**를 ② 삭제 블록으로 지운다(한 번에 한 경로 · 남기는 쪽도 블록 밖을 거친 값이라 노출로 본다 — T056 리뷰 r2 R3) → 재실행(새 독립 값 + acl 다시 렌더). 머지 뒤에는 ② 삭제를 쓰지 않는다 — 회전(T084) |
  | `STOP <경로> — 생성한 password 가 다른 사용자 경로의 password 와 같다(값 · 해시 미출력) — 쓰지 않았다` · 요약 `중단(생성한 password 가 다른 사용자 경로의 것과 같다 — put 전 · …)` | 쓰기 단계에서 새로 만든 값이 이미 아는 사용자 비밀번호와 같았다(B5의 생성 몫 — 32바이트 RNG에서는 일어나지 않는다 · 생성기 이상 신호) — 그 경로는 put 전이라 쓰지 않았다 · 앞 경로는 쓴 상태 | 더 시도하지 않고 멈춘 뒤 컨트롤러에게 보고한다(생성기 · 블록 변경 확인) |
  | `STOP <경로> — put 거부(exit=…) · 재판정 absent` · 요약 `중단(put 거부 … — 재판정 absent · 쓰지 않았다)` | `-cas=0` put이 비 0으로 끝났고 **값 없이 다시 판정해도 경로가 없다 = 쓰지 않았다**(권한 · 연결 · CLI 오류) · 뒤 경로 미실행. acl 경로에서 났다면 그 env의 사용자 경로는 이미 v1이다(하네스 S08f) | 토큰 정책(`root`) · 창 C port-forward · `INFO vault CLI` 줄을 확인한 뒤 재실행 — 재실행은 쓴 사용자 경로를 live-ok로 건너뛰고 그 값으로 acl을 렌더해 쓴다(S08g). 같은 STOP이 반복되면 더 시도하지 않고 멈춘다 |
  | `STOP <경로> — put 거부(exit=…) · CAS 충돌(다른 값)` · 요약 `중단(put 거부 … 재판정 live v1 · 되읽기 값이 이 실행의 것과 다르다 = CAS 충돌 · 덮어쓰지 않았다)` | put 비 0 뒤 재판정이 live v1인데 되읽기 값(해시)이 이 실행의 값과 다르다 — 판정 뒤 다른 기록자가 그 경로를 썼다(판정 단계의 일시 `No value found` 오판 포함) · 덮어쓰지 않았다 | 재실행 — 이번엔 판정이 그 경로를 live로 본다(모양이 맞으면 SKIP · 아니면 live-mismatch) + 같은 시각에 이 경로를 쓴 다른 창 · 작업자를 확인한다 |
  | `OK   <경로> v1 — 기록됨(응답 유실 — 이 실행의 값 · put exit=… 뒤 재판정) · 되읽기 해시 일치(…)` · 집계 `응답 유실 뒤 재판정으로 검증 완료 1`(STOP 아님 — 뒤 경로 계속) | put 응답이 유실돼 CLI 자동 재시도(`VAULT_MAX_RETRIES` 기본 2)가 자기 기록과 CAS 충돌했지만, kv의 v1이 이 실행의 값임을 되읽기 해시로 확인했다 — 정상 완료와 같다 | 조치 없음. 실행 기록에 그 줄을 그대로 옮긴다(창 C 순단 신호 — 반복되면 port-forward를 다시 세운다) |
  | `STOP <경로> — 되읽기 실패(exit=…)` · `되읽기 응답을 해석하지 못했다` | put은 됐다(v1) — 되읽기만 실패(put 비 0 뒤 재판정 live v1에서 났다면 요약은 `결과 미확인(…)`) | **재실행이 복구다**(그 경로를 live로 판정 → 모양이 맞으면 SKIP · acl은 live 사용자 비밀번호로 렌더한 결과와 맞으면 SKIP) |
  | 요약 행 `결과 미확인(put 진행 중 중단 …)` · `결과 미확인(put exit=… — 재판정 <종류> …)` · 집계 `결과 미확인 1` | put이 도는 동안 중지됐다(Ctrl+C 등 — STOP 줄 없음) 또는 put 비 0 뒤 재판정 자체가 일시 오류 · dead · `current_version≠1`이어서 이 실행의 값이 기록됐는지 모른다 | 지우지 않고 **재실행한다**(있으면 live로 판정 → 모양이 맞으면 SKIP · 없으면 생성). 재판정이 dead였다면 재실행도 dead로 멈춘다 → dead 행 |
  | 요약 행 `생성 예정(판정 absent — 쓰기 확인 전)` · STOP 줄 없음 | 정지점 ②(`seed`)에서 중지했다(Ctrl+C · 창 닫기) — 쓰기 확인 전이라 쓰기 0 · 값을 만들지도 않았다 | 재실행(판정부터 다시 — 되돌릴 것이 없다) |
  | `STOP <경로> — 되읽기 해시 불일치(…)` · `되읽기 키 집합 불일치(…)` | 기록된 값(v1)이 블록이 만든 값과 다르다(CLI 동작 변화 의심 — acl 경로에서 났다면 줄바꿈이 든 값의 JSON stdin 왕복을 먼저 의심한다: 이 블록이 LF 값을 처음 쓴다 · `INFO vault CLI` 줄을 §4 T054 · T056 실행 기록(CLI v2.1.0)과 대조) | 재실행하면 대개 live-mismatch로 멈춘다 → 아래 「정리 판단」 · acl 경로였다면 컨트롤러에게 보고(블록 결함 후보) |
  | `STOP <경로> — 쓰기 뒤 메타데이터가 current_version=1 · 삭제 없음이 아니다(<종류> · current_version=<n> …)` · 요약 `기록됨 — 메타데이터 확인 실패(…)` | 값은 되읽기 해시 대조까지 일치했다(v1 기록 · 대조 끝) — 그 뒤 metadata 판정만 어긋났다. 괄호 안 종류별로 조치가 다르다 | §4 T054 실패 표의 같은 행과 같다: `error` → 재실행(판정이 live로 보고 SKIP) · `live · current_version=2` → 재실행 + 같은 시각에 이 경로를 쓴 다른 창 · 작업자 확인 · `dead`(`delete_version_after` 삭제 예약) → 그 행의 값 없는 두 명령으로 키 · 마운트 설정을 보고, **`0s`로 고치기 전에는 정리하지 않는다** |

  **정리 판단(운영자 · 머지 전에만)**: gitops T057 PR이 **머지되기 전**(ExternalSecret이 아직 acl 경로를 읽지 않는다 · 사용자 경로의 소비자는 아직 없다)이고 그 경로가 이 블록의 실패한 실행이 만든 것(요약 표 · 버전 이력으로 확인 — 예외: 위 실패 표의 url · acl · 쌍 판정 행이 가리키는 경로)일 때만, 운영자 판단으로 그 경로의 모든 버전과 메타데이터를 지운 뒤(**되돌릴 수 없다**) 블록을 재실행한다. **사용자 경로를 지우면 같은 env의 acl 경로도 지운다** — acl은 그 사용자 비밀번호의 해시를 담고 있어 남겨 두면 재실행이 「absent 인데 acl 이 이미 있다」로 멈춘다(결정 B4). acl 경로만 지우는 것은 언제나 안전하다(재실행이 live 사용자 비밀번호로 다시 렌더한다). 경로를 손으로 넣는 한 줄 `vault kv metadata delete <경로>`는 쓰지 않는다 — 오타 · 복사 실수로 7경로 밖(예: 이미 소비 중인 `kv/platform/cloudflare/tunnel` · T056의 `kv/prod/kafka/identity-admin` · T054의 `kv/prod/db/identity_admin/owner`)을 넣으면 그 경로의 모든 버전이 영구 삭제된다. 판정(읽기)과 변경(삭제)은 **한 블록에 섞지 않는다**(2026-09-22 메모리 규칙 · T054 결정 C6): 아래 **① 점검 블록**(읽기 전용 — vault 쓰기 명령 0 · 상태 · 버전 이력 · 키 이름만, 값 출력 0)으로 먼저 보고 운영자가 판단한 뒤, **② 삭제 블록**(7경로 허용 목록 Ordinal · 지울 경로를 다시 그대로 타자 · 삭제 뒤 `No value found` 확인 · 조회/삭제 실패 · 잔존 · 삭제 뒤 조회 오류 = 중단)만 쓴다. 둘 다 창 D(`VAULT_ADDR`·`VAULT_TOKEN`은 `vault-unseal.md` §0 절대 규칙 1로 넣은 상태 — 블록은 둘을 만들지도 지우지도 않는다) · 통째로 붙여 넣어도 안전(`& { … }` 한 문 · 빈 줄 0 · TAB 0) · 한 번에 한 경로 · 첫 `Read-Host` 전에 클립보드를 비운다. 두 블록은 저장소 하네스가 **이 코드 펜스에서 그대로 추출해** 모의로 시험한다(`t057-blocks/harness.ps1` R1 · R2 정적 → GA · GB 런타임 — 펜스 안을 고치면 하네스를 다시 돌린다). **머지 뒤에는 지우지 않는다** — 그때의 값 교체는 회전 절차다(아래).

  ① 점검 블록(읽기 전용 — 지우지 않는다):

  ```powershell
  & {
    # [t057-cleanup-inspect] 읽기 전용 — vault 쓰기 명령 0 · 값 출력 0(상태 · 버전 이력 · 키 이름만) · 한 번에 한 경로 · 첫 Read-Host 전 클립보드 비움(§0 규칙 1로 붙인 토큰 잔류 방어)
    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $false
    try { Set-Clipboard -Value ' ' } catch { Write-Warning '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 직접 비운 뒤 계속한다' }
    $seven = @('kv/dev/dragonfly/admin', 'kv/dev/dragonfly/identity-admin', 'kv/dev/dragonfly/sample-pod', 'kv/dev/dragonfly/acl', 'kv/prod/dragonfly/admin', 'kv/prod/dragonfly/identity-admin', 'kv/prod/dragonfly/acl')
    try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
    $p = Read-Host '점검할 kv 경로(STOP 줄의 경로 그대로 — T057 7경로 중 하나)'
    if (-not @($seven | Where-Object { [string]::Equals($_, $p, [StringComparison]::Ordinal) }).Count) { throw '7경로 밖이다 — 중단(아무것도 조회하지 않았다)' }
    $raw = @(vault kv metadata get "-format=json" $p 2>&1)
    $rc = $LASTEXITCODE
    if ($rc -ne 0) {
      if (@($raw | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and ([string]$_).StartsWith('No value found at ', [StringComparison]::Ordinal) }).Count) { Write-Host "$p — absent(메타데이터 없음 — 지울 것이 없다 · 시드 블록이 absent 로 판정해 생성한다)"; return }
      throw "metadata 조회 실패(exit=$rc) — 판정 불가(창 C port-forward · 토큰 확인 뒤 재실행)" }
    $d = ((@($raw | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] }) -join "`n") | ConvertFrom-Json -DateKind String).data
    Write-Host "$p — current_version=$($d.current_version) · delete_version_after=$($d.delete_version_after) · 버전 이력(값 없음):"
    foreach ($v in $d.versions.PSObject.Properties) { Write-Host ('  v{0}  created={1}  deletion_time={2}  destroyed={3}' -f $v.Name, $v.Value.created_time, $v.Value.deletion_time, $v.Value.destroyed) }
    $o = @(vault kv get "-format=json" $p 2>$null)
    if ($LASTEXITCODE -ne 0) { Write-Host '  현재 버전 데이터: 읽지 못했다(exit≠0 — soft-delete · destroy · 버전 없음이면 정상)'; Write-Host '점검 끝 — 이 블록은 아무것도 쓰지 않았다. 지우려면 아래 ② 삭제 블록(머지 전에만)'; return }
    $dd = (($o -join "`n") | ConvertFrom-Json -DateKind String).data.data
    $o = $null
    if ($null -eq $dd) { Write-Host '  현재 버전 데이터: 없음(soft-delete · destroy)' }
    else { Write-Host ('  현재 버전 키 이름(값 미출력): ' + (@($dd.PSObject.Properties | ForEach-Object { $_.Name } | Sort-Object) -join ' · ')) }
    $dd = $null
    Write-Host '점검 끝 — 이 블록은 아무것도 쓰지 않았다. 지우려면 아래 ② 삭제 블록(머지 전에만)'
  }
  ```

  ② 삭제 블록(되돌릴 수 없다 — ①로 확인한 경로만 · 머지 전에만):

  ```powershell
  & {
    # [t057-cleanup-delete] 되돌릴 수 없다 — ① 점검 블록으로 확인한 경로만 · 7경로 허용 목록(Ordinal) · 경로 재입력 · 삭제 뒤 No value found 확인 · 한 번에 한 경로 · 첫 Read-Host 전 클립보드 비움(§0 규칙 1로 붙인 토큰 잔류 방어)
    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $false
    try { Set-Clipboard -Value ' ' } catch { Write-Warning '클립보드를 비우지 못했다 — root 토큰이 클립보드에 남아 있을 수 있다. 직접 비운 뒤 계속한다' }
    $seven = @('kv/dev/dragonfly/admin', 'kv/dev/dragonfly/identity-admin', 'kv/dev/dragonfly/sample-pod', 'kv/dev/dragonfly/acl', 'kv/prod/dragonfly/admin', 'kv/prod/dragonfly/identity-admin', 'kv/prod/dragonfly/acl')
    try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
    $p = Read-Host '지울 kv 경로(① 점검 블록으로 확인한 경로 그대로 — T057 7경로 중 하나)'
    if (-not @($seven | Where-Object { [string]::Equals($_, $p, [StringComparison]::Ordinal) }).Count) { throw '7경로 밖이다 — 중단(아무것도 지우지 않았다)' }
    $raw = @(vault kv metadata get "-format=json" $p 2>&1)
    $rc = $LASTEXITCODE
    if ($rc -ne 0) {
      if (@($raw | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and ([string]$_).StartsWith('No value found at ', [StringComparison]::Ordinal) }).Count) { throw "$p 는 이미 없다(absent) — 지울 것이 없다 · 중단(아무것도 지우지 않았다)" }
      throw "metadata 조회 실패(exit=$rc) — 중단(아무것도 지우지 않았다)" }
    $cv = ((@($raw | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] }) -join "`n") | ConvertFrom-Json -DateKind String).data.current_version
    $raw = $null
    try { $Host.UI.RawUI.FlushInputBuffer() } catch { }
    $again = Read-Host "되돌릴 수 없다 — $p (current_version=$cv) 의 모든 버전과 메타데이터를 지운다. 진행하려면 이 경로를 다시 그대로 타자로 입력(그 외 = 중단)"
    if (-not [string]::Equals($again, $p, [StringComparison]::Ordinal)) { throw '입력이 경로와 다르다 — 중단(아무것도 지우지 않았다)' }
    $null = @(vault kv metadata delete $p 2>&1)
    $rc = $LASTEXITCODE
    if ($rc -ne 0) { throw "삭제 실패(exit=$rc) — 수동 확인: $p" }
    $chk = @(vault kv metadata get "-format=json" $p 2>&1)
    if ($LASTEXITCODE -eq 0 -or -not @($chk | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and ([string]$_).StartsWith('No value found at ', [StringComparison]::Ordinal) }).Count) { throw "삭제 확인 실패(경로가 남았거나 조회 오류) — 수동 확인: $p" }
    Write-Host "OK   $p — 모든 버전 · 메타데이터 삭제(No value found 확인). 사용자 경로를 지웠다면 같은 env 의 acl 경로도 지운다(남기면 재실행이 acl live-mismatch 로 멈춘다 — 결정 B4) · 그다음 op1-seed-dragonfly.ps1 을 새 프로세스로 재실행한다(지운 경로는 absent 로 판정돼 새로 생성된다)"
  }
  ```

  끝나면 `Remove-Item Env:VAULT_TOKEN, Env:VAULT_ADDR`만 하고(창 C port-forward · 창 A 터널은 그대로 둔다 — 재실행이 쓴다) 블록을 새 프로세스(`-File`)로 재실행한다(블록은 시작 전 `VAULT_TOKEN`이 있으면 멈춘다). 전체 창 종료 체크리스트(`vault-unseal.md` §0 — 창 C · 창 A 종료 포함)는 재실행이 끝난 뒤에 한다.
- **머지 뒤 확인**(agent-view kubeconfig — 값은 보지 않는다. Secret은 agent-view가 읽지 못한다 · ExternalSecret · Deployment는 읽는다):

  ```powershell
  kubectl -n data get externalsecret dragonfly-dev-acl dragonfly-prod-acl
  kubectl -n data get deployment dragonfly-dev dragonfly-prod
  ```

  ES 2행 전부 STATUS `SecretSynced` · READY `True`이면 kv acl 2경로의 실재와 키 이름(`users.acl`)이 증명된 것이다(ns `data`에는 다른 과제의 ExternalSecret도 있으므로 이름을 지정한다 · ES 이름 = gitops T057 결정 D7). Deployment 2행 READY `1/1` · AVAILABLE `1`은 그 aclfile을 마운트하고 기동했다는 뜻이지 **aclfile이 실렸다는 증명은 아니다** — 파싱 오류면 무인증으로도 기동한다. 실림 판정은 확인 스크립트 post의 pod 로그 grep(`could not load ACL file` · `Error while parsing aclfile` · `Error materializing acl file` · `Invalid password hash` 0줄)과 VD-4 Job의 `noauth` 검사(`-NOAUTH` = 실렸다 · `PONG` = 무인증)다(gitops `platform/dragonfly/README.md` §2 · §3 · build-notes 「T057」 D12 · D13). 실림과 별개로 **인증 경로**는 VD-4 `writer-set` · `reader-get` PASS로만 판정한다 — default 줄이 AUTH를 막으면(옛 `-@all`) 비인증 PING은 그대로 `-NOAUTH`라 `noauth`는 PASS일 수 있는데 아무도 인증하지 못하고, NOPERM을 기대하는 검사(`reader-set-denied` · `reader-cross-denied` · `noperm`)는 AUTH 실패 문구(`NOPERM default …`)로 거짓 PASS가 된다(2026-10-22 VD-4 1차 실측 · F12 · 아래 「ACL 파일 갱신」). 사용자 5경로는 아직 ESO 소비자가 없다(VD-4 Job · T059 · T072가 처음 읽는다).
- **늦은 시드(머지가 먼저 된 경우만 — 원칙은 위 「언제」의 머지 전 시드)**: 절차는 §4 T056 「늦은 시드」 1–5와 같고 이름만 바꾼다 — ExternalSecret `dragonfly-dev-acl` · `dragonfly-prod-acl` · Application `platform-dragonfly` · wave 1 = PVC 2 · Deployment 2.
  1. 창 D에서 이 블록을 평소대로 실행한다(판정 · 생성 · 되읽기는 같다 — 요약 7행과 `판정: kv 7경로 준비 완료`까지 확인하고 그 출력을 컨트롤러에게 붙인다).
  2. 창 B(관리자 kubeconfig)에서 ES 2장에 `force-sync` 어노테이션을 건다. **kubeconfig를 명령에 직접 적는다** — 시드 창(D)처럼 관리자 kubeconfig가 없는 창에서 치면 다른 기본 kubeconfig로 가서 실패한다(§4 T056 실행 기록 2026-10-19):

     ```powershell
     $kc = '<관리자 kubeconfig 경로>'
     $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
     kubectl --kubeconfig $kc -n data annotate externalsecret dragonfly-dev-acl dragonfly-prod-acl "force-sync=$ts" --overwrite
     ```

  3. agent-view로 위 「머지 뒤 확인」의 첫 명령을 돌려 ES 2행 전부 `SecretSynced` · `True`를 본다(값은 보지 않는다). 이 시점에 Application health가 Healthy로 바뀌어도 **sync는 OutOfSync 그대로**다 — wave 1(PVC · Deployment)은 아직 없다(§4 T056 「늦은 시드」 3). Healthy만 보고 끝내지 않는다.
  4. operation 상태를 본다(`kubectl -n argocd get app platform-dragonfly -o jsonpath='{.status.operationState.phase} retry={.status.operationState.retryCount} {.status.operationState.message}'`): **ⓐ 재시도 대기**(phase `Running` · message `… Retrying attempt #n at …`) → 기다린다(대기 10·20·40·80·160 s · `.operation`에 손대지 않는다) · **ⓑ 재시도 소진**(phase `Failed` · `(retried 5 times).`) → **수동 전체 Sync**: Argo CD UI(리소스 전부 · PRUNE 끔 · Apply Out of Sync Only 끔 · Retry 끔 · Sync options는 미리 채워진 값 그대로) → 안 되면 CLI `argocd app sync platform-dragonfly`(**옵션 플래그 없이**) → 관리자 kubeconfig만 있을 때는 §4 T056 「늦은 시드」 4 ⓑ 3의 JSON patch 블록을 Application 이름 `platform-dragonfly` · `initiatedBy.username` `operator-t057-late-seed` · revision = 머지 sha 40자로 바꿔 쓴다(옛 `status.operationState` 제거 포함 · `--dry-run=server` 먼저 · `--kubeconfig` 직접). **금지**: `.operation`만 넣는 `--type merge` patch(옛 실패 기록이 새 기록에 섞인다 — §3 T056 관찰자 판정).
  5. agent-view로 「머지 뒤 확인」의 둘째 명령을 돌려 Deployment 2행 READY `1/1`을 보고, 위 「머지 뒤 확인」의 실림 판정(로그 grep · `noauth`)까지 한다. 걸린 시간을 실행 기록에 남긴다.
- **ACL 파일 갱신(acl 2경로 재렌더 — 2026-10-22 사고 복구 · 회전과 다르다)**: kv의 사용자 비밀번호 5경로는 **그대로** 두고 acl 2경로(`kv/dev/dragonfly/acl` · `kv/prod/dragonfly/acl`)만 고친 블록으로 다시 렌더해 쓴 뒤 Dragonfly pod를 다시 띄운다. **언제**: aclfile의 줄 형식(블록의 렌더 규칙)이 바뀌었을 때만 — 이번에는 default 줄 `USER default OFF -@all` → `USER default OFF +auth +hello`(F12: 옛 줄로 렌더한 acl은 파일은 적재됐지만 AUTH · HELLO까지 NOPERM이라 아무도 인증하지 못했다 — VD-4 1차 실측 2026-10-22 06:39:50Z · build-notes 「T057」 「VD-4 1차 실측」). 비밀번호는 바뀌지 않는다(회전이 아니다 — 회전은 아래 문단 · T084). 위 「정리 판단」의 "머지 뒤에는 지우지 않는다"에 대한 **이 절만의 예외**다 — acl은 블록이 사용자 비밀번호에서 다시 만드는 파생값이고(결정 B4ⓑ), 옛 aclfile 아래에서는 어차피 아무도 인증하지 못해 잃을 것이 없다. **사용자 5경로는 지우지 않는다**(지우면 재실행이 새 비밀번호를 만든다 = 회전 — `assert-env` · `<pod>-env` 소비자와 어긋난다).

  > **T075 보정 2026-11-17**: 이 절의 블록은 이제 T075 W-6(`specs/003-platform-foundation/design/t075-blocks/w6-render-dragonfly-acl.ps1`)이다 — op1은 옛 규칙(`+@all`)을 렌더한다. 아래 1–7은 2026-10-22 F12 복구의 기록으로 남긴다. 다음 줄 형식 변경(UD-9 B2 꼬리 — 지금 할 일)은 §4 T075 「적용 순서」로 한다: 3단계 블록 = W-6 · 5단계 pod 삭제 대신 admin `ACL LOAD`(재시작 금지). **5단계 pod 삭제는 F12처럼 옛 aclfile 아래에서 아무도 AUTH하지 못할 때만 쓴다** — admin이 AUTH할 수 있는 규칙 변경은 admin `ACL LOAD`가 먼저이고 재시작하지 않는다(§4 T075).

  1. **블록 확인**(창 D): 판별 줄 — **op1 = 옛 판(`+@all`) — 실행하지 않는다(되돌림 갈래 제외 · 사용자 확인 뒤)**(T075 보정 2026-11-17 — 재렌더 블록은 T075 W-6 · §4 T075). 되돌림 갈래에서 op1을 쓸 때만, 그 op1이 F12 정정판(default 줄 `USER default OFF +auth +hello` · 하네스 PASS 판)인지 본다 — 옛 default 줄이 0줄이어야 한다:

     ```powershell
     @(Select-String -LiteralPath 'D:\code\joshuatech_ver2\specs\003-platform-foundation\design\t057-blocks\op1-seed-dragonfly.ps1' -SimpleMatch 'USER default OFF -@all').Count   # 0 = F12 정정판 · 1 이상 = F12 전 판(실행하지 않는다) — 어느 쪽이든 op1 은 옛 규칙 판이다(위 판별 줄)
     ```

  2. **acl 2경로 삭제**(창 D — 위 「사전」 1–4 · `vault-unseal.md` §0 절대 규칙 1로 `VAULT_ADDR` · `VAULT_TOKEN`을 넣은 상태): 위 ① 점검 블록으로 두 경로가 `current_version=1`(아래 실행 기록 2026-10-22 14:15–14:40 KST의 시드)이고 키 이름이 `users.acl`뿐인지 본 뒤, ② 삭제 블록(표식 `[t057-cleanup-delete]`)으로 `kv/dev/dragonfly/acl` → `kv/prod/dragonfly/acl`을 **한 번에 한 경로씩** 지운다(경로를 다시 그대로 타자 · 블록이 삭제 뒤 `No value found`를 확인하고 `OK   <경로> — 모든 버전 · 메타데이터 삭제(No value found 확인)…`을 낸다 · 그 OK 줄의 "사용자 경로를 지웠다면 …" 안내는 이 절에 해당하지 않는다). 사용자 경로는 입력하지 않는다. 끝나면 `Remove-Item Env:VAULT_TOKEN, Env:VAULT_ADDR`(시드 블록은 시작 전 `VAULT_TOKEN`이 있으면 멈춘다). 지우지 않고 3단계로 가면 블록은 acl 2경로를 `live-mismatch: acl 내용 불일치(…)`로 멈춘다(쓰기 0 · 옛 acl을 덮어쓰지 않는다 — 하네스 S37a).
  3. **시드 블록 재실행**(창 D — 위 「실행」과 같다 · `-File` 권장): 기대 = 사용자 5경로 `SKIP <경로> — live-ok(…)` · `PLAN kv/dev/dragonfly/acl — absent → 생성 예정` · `PLAN kv/prod/dragonfly/acl — absent → 생성 예정` · `판정 결과: 생성 예정 2 · 건너뜀(live-ok) 5 · 중단 0` → 쓸 경로 목록이 acl 2경로뿐인지 보고 `seed` → `OK   kv/dev/dragonfly/acl v1 — 생성 · 되읽기 해시 일치(users.acl)` · `OK   kv/prod/dragonfly/acl v1 — 생성 · 되읽기 해시 일치(users.acl)` · 집계 `이 실행이 kv 에 새로 쓴 경로: 2건(생성·검증 완료 2 · …) · 결과 미확인 0 · 건너뜀 5 · 중단 0 · 미실행 0` · `판정: kv 7경로 준비 완료`(판정 줄의 "머지" 문구는 이 절에서는 해당 없다 — 이미 머지됐다). acl은 판정 단계에서 읽은 live 사용자 비밀번호로 새 규칙대로 렌더된다(결정 B4ⓑ · 하네스 S35a · S35b — 2단계 ② 삭제 블록(추출 그대로) → 3단계 연쇄는 하네스 S37b). 사용자 경로가 `PLAN`으로 나오면 `seed`를 입력하지 않는다(위 실패 표의 「정상이다」 행). 요약 7행 · 집계 줄 · `INFO vault CLI` 줄을 컨트롤러에게 붙인다.
  4. **ES 갱신 확인**(pod는 아직 옛 aclfile로 돈다 — ESO가 새 kv 값을 Secret에 옮긴 **뒤에** pod를 다시 띄운다). 빠른 길 = 창 B(관리자 kubeconfig)에서 ES 2장에 `force-sync` 어노테이션(위 「늦은 시드」 2와 같은 명령 · `--kubeconfig` 직접 — 2026-10-19 실측 3–4초). 기다리는 길 = 어노테이션 없이 ESO 주기(`refreshInterval` 5m):

     ```powershell
     $kc = '<관리자 kubeconfig 경로>'
     $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
     kubectl --kubeconfig $kc -n data annotate externalsecret dragonfly-dev-acl dragonfly-prod-acl "force-sync=$ts" --overwrite
     ```

     판정(agent-view — 값은 보지 않는다):

     ```powershell
     kubectl -n data get externalsecret dragonfly-dev-acl dragonfly-prod-acl
     kubectl -n data get externalsecret dragonfly-dev-acl dragonfly-prod-acl -o custom-columns='NAME:.metadata.name,REFRESH:.status.refreshTime,SYNCED_RV:.status.syncedResourceVersion'
     ```

     2행 전부 STATUS `SecretSynced` · READY `True` · `REFRESH`(`status.refreshTime`)가 3단계 시드 끝 시각보다 뒤면 Secret에 새 acl이 실린 것이다. `SYNCED_RV`(`status.syncedResourceVersion` = `<generation>-<라벨·어노테이션 해시>`)는 force-sync 어노테이션을 걸었을 때만 바뀐다 — 기다리는 길에서는 그대로이고 `refreshTime`만 바뀐다(ESO v2.10.0 `pkg/controllers/externalsecret/externalsecret_controller.go` :787–788 · `pkg/controllers/util/util.go` :30–31). 2단계와 3단계 사이에 ESO 주기가 끼었다면 ES는 잠시 `SecretSyncedError`(kv 경로 없음)였을 수 있다 — Secret은 옛 내용 그대로 남고(ES `deletionPolicy` 기본 `Retain` — 같은 소스 `externalsecret_controller_secret.go` :111–118 · `externalsecret_controller.go` :417–420) 돌고 있는 pod에는 영향이 없다 · 재시드 뒤의 어노테이션이 되돌린다.
  5. **pod 삭제**(창 B · 관리자 kubeconfig — `--kubeconfig` 직접 · T075 보정 2026-11-17 — F12처럼 옛 aclfile 아래에서 아무도 AUTH하지 못할 때만 쓴다. admin이 AUTH할 수 있는 규칙 변경(UD-9 등)은 admin `ACL LOAD`가 먼저이고 재시작하지 않는다 — §4 T075 적용 순서 6단계 · 「실패 갈래」):

     ```powershell
     $kc = '<관리자 kubeconfig 경로>'
     kubectl --kubeconfig $kc -n data delete pod -l app.kubernetes.io/name=dragonfly
     ```

     두 pod(dev · prod)가 지워지고 ReplicaSet이 같은 spec으로 다시 만든다 — 새 pod는 기동할 때 갱신된 Secret을 마운트해 새 aclfile을 싣는다(kubelet의 마운트 파일 갱신을 기다릴 필요 없다). Deployment의 spec · 어노테이션은 그대로라 Application `platform-dragonfly`는 `Synced`를 유지한다(health는 잠시 `Progressing`일 수 있다). **`ACL LOAD`는 쓸 수 없다** — 옛 aclfile 아래에서는 `admin`을 포함해 아무도 AUTH하지 못해 그 명령을 보낼 연결이 없다. **`kubectl rollout restart`는 쓰지 않는다** — 라이브 Deployment에 Git 밖의 파드 템플릿 어노테이션(`kubectl.kubernetes.io/restartedAt`)을 쓰고 새 ReplicaSet 리비전을 만든다(Server-Side Diff 아래 Argo는 Reloader가 넣은 파드 템플릿 어노테이션을 드리프트로 보지 않았다 — §3 T046 「실측으로 확정한 사실」 1 · `restartedAt`도 같은 경로다 — 그래도 Git과 라이브가 달라진다). pod 삭제는 Deployment 쓰기 0이다. 옛 pod의 종료(유예 ≤ 60초 · 종료 스냅샷)와 새 pod의 기동이 같은 노드 · 같은 PVC에서 잠시 겹칠 수 있다(pod 직접 삭제는 Recreate 순서를 타지 않는다 — RS가 즉시 재생성 · RWO local-path는 같은 노드 다중 마운트 허용). **데이터가 있는 상태에서 이 절을 다시 쓰면** 새 pod는 마지막 cron 스냅샷(≤ 5분 전)을 싣고 옛 pod의 종료 스냅샷은 그 뒤에 쓰여 새 pod에 반영되지 않는다 — 파생 캐시라 계약 §쓰기 규약 30 s 무조건 재적용이 복구하는 범위(data-model §3)이고, 그 이상이 필요하면 T084 secret-rotation.md의 절차(Recreate 순서를 타는 방법)를 따른다(리뷰 r3 B-r3-3). 지금은 아무도 AUTH하지 못해 캐시 쓰기가 0이라 스냅샷이 비어 있고, Dragonfly는 스냅샷을 `.tmp` 파일에 쓴 뒤 이름을 바꾼다(`save_stages_controller.cc` :272–273 · :373–390).
  6. **새 pod 확인**(agent-view — 옛 pod가 사라져 2행만 남은 뒤):

     ```powershell
     kubectl -n data get pod -l app.kubernetes.io/name=dragonfly
     kubectl -n data logs deployment/dragonfly-dev --tail=100 | Select-String -SimpleMatch 'Load snapshot', 'Loading ', 'Load finished', 'Error while parsing aclfile', 'Error materializing acl file', 'could not load ACL file', 'Invalid password hash'
     kubectl -n data logs deployment/dragonfly-prod --tail=100 | Select-String -SimpleMatch 'Load snapshot', 'Loading ', 'Load finished', 'Error while parsing aclfile', 'Error materializing acl file', 'could not load ACL file', 'Invalid password hash'
     ```

     2 pod 전부 READY `1/1` · RESTARTS `0` · AGE가 5단계 뒤 · 로그에 `Load snapshot: Searching for snapshot in directory: "/data"` 다음 `Loading /data/dump-summary.dfs` · `Load finished, num keys read: …`(옛 pod가 5분마다 저장한 스냅샷 — 쓴 사람이 없어 키 0 기대) 또는 `Load snapshot: No snapshot found` · aclfile 오류 문구 4개 0줄(로그 문구 0은 적재 증거가 아니다 — 판정은 7단계 VD-4). RESTARTS가 1 이상이면 gitops `platform/dragonfly/README.md` §1 증상표(스냅샷 손상 CrashLoop 행)를 본다.
  7. **VD-4 재실측**: 컨트롤러가 VD-4 Job을 다시 돌린다(gitops F13 `wait_ready` PR 머지 뒤 `render-vd4.sh` 재생성 → 옛 Job 삭제 → `apply -f` — build-notes 「T057」 「VD-4 1차 실측」의 라이브 적용 절차 ③). 인증 경로는 `writer-set` · `reader-get` PASS가 증명한다(위 「머지 뒤 확인」 — 1차 실측의 `reader-set-denied` · `reader-cross-denied` · `noperm` PASS는 AUTH 실패 문구로 생긴 거짓 PASS였다). 시각 · 결과를 아래 실행 기록 2차에 남긴다.
- **회전은 이 소절 범위 밖**(build-notes 「T057」 D9 · T075 보정 2026-11-17 — acl 재렌더는 T075 W-6 블록으로 한다 · 반영은 admin `ACL LOAD`가 먼저(§4 T075 적용 순서 6단계) · 절차 정본은 T084 secret-rotation.md): kv `<user>`(`password` · `url`)와 **같은 env의 `acl`을 함께** 갱신한다(acl은 새 password의 SHA-256으로 다시 렌더 — 한쪽만 바꾸면 Dragonfly는 옛 비밀번호를 계속 받고, 이 블록의 재실행은 acl live-mismatch로 멈춘다 · 사용자 비밀번호 5개는 서로 다른 값 · 같은 형식(base64url 43자 · 앞뒤 공백 · 개행 없음)) → ESO `refreshInterval` 5m 안에 Secret 갱신 → kubelet이 마운트 파일을 갱신(≤ 약 2분) → 운영자가 `admin`으로 `ACL LOAD`(무중단 — aclfile을 다시 읽는다) 또는 `kubectl rollout restart deployment/dragonfly-<env>`(Recreate — 그동안 소비자는 fail-closed 503 · Git 밖 템플릿 어노테이션 `restartedAt`이 남는다 — pod 삭제와의 선택은 T084 secret-rotation.md에서 확정 · 위 「ACL 파일 갱신」 5단계는 pod 삭제를 쓴다). ns `data`는 Reloader 감시 밖이다(D9 — 어노테이션 0 · 자동 재기동 없음). 소비자(`assert-env` · `<pod>-env`)는 같은 kv 경로의 `url`을 5m 안에 다시 읽는다. 절차 정본은 `docs/runbooks/secret-rotation.md`(T084에서 작성 — 아직 없다). 이 블록의 재실행은 회전이 아니다(live-ok는 건너뛴다).
- **실행 기록**: (운영자 실행 뒤 이 줄 아래에 추가 — 컨트롤러가 채운다: 날짜·시각(KST, Z 병기) · 요약 7행 · `INFO vault CLI` 줄 · 머지 뒤 ExternalSecret 2장 `SecretSynced` · Deployment 2 Available · aclfile 실림 판정 시각. 값·해시·acl 내용·토큰은 적지 않는다)
  - **2026-10-22 14:15–14:40 KST(05:15–05:40Z) — 시드 완료(3회차 실행 · 머지 전 · 값 없음).** 1·2회차는 `OK Vault 도달` 전 `Vault 도달 실패 또는 status 응답 해석 실패(status exit=1 · Error checking seal status: context deadline exceeded)`로 중단(root 토큰 미입력 · kv 쓰기 0 · 요약 7행 전부 `미실행`). 원인 = 로컬 `127.0.0.1:18200`을 다른 앱(IDE 프로세스)이 점유 → 창 C의 `kubectl port-forward`가 `Forwarding from [::1]:18200 -> 8200` **한 줄만** 내고(IPv4 bind 실패는 조용히 지나간다) 블록·`vault status`는 IPv4로 그 앱에 붙어 응답 없이 시간 초과. 조치 = `Get-NetTCPConnection -LocalPort 18200 -State Listen`으로 점유 프로세스 확인 → 종료 → port-forward 재기동 시 **`127.0.0.1`과 `[::1]` 두 줄**을 확인 → `vault status -address=http://127.0.0.1:18200`(`Sealed false`) 뒤 재실행. 3회차: `INFO vault CLI: Vault v2.1.0 (cb6a54face072e372480d7cc2e64a3110b84756f), built 2026-08-31T13:29:27Z · Application ~\AppData\Local\Microsoft\WinGet\Links\vault.exe` · `OK Vault 도달 · 초기화됨 · unsealed(seal type=ocikms · server 2.0.4)` · 토큰 정책 root · PLAN 7 = absent → 생성 예정(건너뜀 0 · 중단 0) · `seed` → 요약 7행 전부 `생성 v1 · 되읽기 해시 일치` — `kv/dev/dragonfly/admin`(password) · `kv/dev/dragonfly/identity-admin`(password·url) · `kv/dev/dragonfly/sample-pod`(password·url) · `kv/dev/dragonfly/acl`(users.acl) · `kv/prod/dragonfly/admin`(password) · `kv/prod/dragonfly/identity-admin`(password·url) · `kv/prod/dragonfly/acl`(users.acl) · 집계 `새로 쓴 경로 7건(생성·검증 완료 7 · 응답 유실 뒤 재판정 0 · 기록 후 검증 실패 0) · 결과 미확인 0 · 건너뜀 0 · 중단 0 · 미실행 0` · `판정: kv 7경로 준비 완료` — **LF가 든 값(users.acl)의 JSON stdin 왕복이 되읽기 해시 일치로 처음 확인됐다**(CLI v2.1.0). 경고(클립보드) 0. 머지 뒤 확인(ES 2 SecretSynced · Deployment 2 Available · 실림 판정)은 §3 T057 절에 이어 적는다.
  - **2026-10-22 17:1x–17:5x KST(08:1x–08:5xZ) — 「ACL 파일 갱신」 실행(F12 · VD-4 1차 실측 사고 복구 · 값 없음).** 그 전 재실행 1회는 2단계를 건너뛰어 acl 2경로가 `live-mismatch: acl 내용 불일치` STOP(쓰기 0 — 설계대로 · 하네스 S37a) · 점검 블록 1회는 `VAULT_ADDR`·`VAULT_TOKEN` 없이 돌려 `metadata 조회 실패(exit=2)`(블록은 창의 환경 변수를 쓴다 — §0 절대 규칙 1). 본 실행: 1단계 정정판 확인(옛 줄 0) → ① 점검 `kv/dev/dragonfly/acl` · `kv/prod/dragonfly/acl` 각 `current_version=1 · 키 users.acl`(v1 05:48:50Z · 05:49:01Z) → ② 삭제 두 경로 각 `OK … 모든 버전 · 메타데이터 삭제(No value found 확인)` → `Remove-Item Env:VAULT_TOKEN, Env:VAULT_ADDR` → 3단계 재시드(`INFO vault CLI` 줄 1차와 동일 · Vault 도달 OK · 토큰 root): 사용자 5경로 `SKIP … live-ok(… url 구성(사용자 · 같은 password · 호스트 · 포트 · db) 확인 …)` · `PLAN kv/dev/dragonfly/acl — absent → 생성 예정` · `PLAN kv/prod/dragonfly/acl — absent → 생성 예정` · `판정 결과: 생성 예정 2 · 건너뜀(live-ok) 5 · 중단 0` → `seed` → `OK kv/dev/dragonfly/acl v1 — 생성 · 되읽기 해시 일치(users.acl)` · `OK kv/prod/dragonfly/acl v1 — …` · 집계 `새로 쓴 경로 2건(생성·검증 완료 2) · 건너뜀 5 · 중단 0 · 미실행 0` · `판정: kv 7경로 준비 완료` → 4단계 ESO 주기 갱신 대기(annotate 미사용) refreshTime prod 08:32:38Z · dev 08:34:45Z → 5단계 pod 삭제 08:47Z(`pod "dragonfly-dev-88dbfdb6d-rtr5n" deleted` · `pod "dragonfly-prod-5c9f9f8588-w5qgk" deleted`) → 6단계 새 pod `dragonfly-dev-88dbfdb6d-qgjsl` · `dragonfly-prod-5c9f9f8588-fkwlj` Ready 08:47:53/54Z · 재시작 0 · `Loading /data/dump-summary.dfs` · `Load finished, num keys read: 0` · aclfile 오류 문구 0 → 7단계 VD-4 재실측(PR #55 머지 뒤 `render-vd4.sh` 재생성 → 옛 Job 삭제 → apply) `SUMMARY: pass=13 fail=0` 08:51:04Z(§3 T057 — 옵션 A).
  - **(2차 자리 — 위 「ACL 파일 갱신」 · F12 · 컨트롤러가 채운다)**: 날짜·시각(KST, Z 병기) · 1단계 옛 줄 0줄 · 2단계 ① 점검(acl 2경로 `current_version` · 키 이름) · ② 삭제 `OK … No value found 확인` 2회 · 3단계 요약 7행(`건너뜀(live-ok …)` 5 · `생성 v1 · 되읽기 해시 일치(users.acl)` 2) · 집계 줄 · `INFO vault CLI` 줄 · 4단계 ES 2장 STATUS · `refreshTime` · `syncedResourceVersion` · 5단계 pod 삭제 시각 → 6단계 새 pod READY · RESTARTS · `Load snapshot` 줄 · aclfile 오류 문구 0 · 7단계 VD-4 재실측 판정. 바로 위 시드(2026-10-22 14:15–14:40 KST)의 acl 2경로는 옛 default 줄(`-@all`)로 렌더됐다 — VD-4 1차 실측에서 AUTH 전부 NOPERM. 값·해시·acl 내용·토큰은 적지 않는다.

### T075 — identity-admin kv 시드(O-2 · W-2 · 게이트 1 O-3 · O-4) · Dragonfly ACL 재렌더(UD-9 = B2 — O-6 · W-6 · `ACL LOAD`)

> **완료(2026-11-20).** 라이브 L0–L16(2026-11-19..20) — 값은 아래 기록 칸 A · B · build-notes 「T075 라이브 결과」 · 「T075 결과」. 블록 · 모의 하네스 · 이 절은 T075 조각 ③ · ④에서 썼다. 실행 순서 · PR 관계 · 복구는 §3 T075, 결정 정본은 `specs/003-platform-foundation/design/t075-design.md`(D10 · D20), 블록 정본 · 결정 대응 · 하네스 결과 · 남은 위험은 `specs/003-platform-foundation/design/t075-blocks/README.md`다. 이 절의 블록은 전부 창 D(`vault-unseal.md` §0)에서 돈다 — O-1(Cloudflare 값) · O-5(HTTP 탐침)는 §3 T075.

- **블록**(디렉터리 `D:\code\joshuatech_ver2\specs\003-platform-foundation\design\t075-blocks\` — 실행은 전부 `pwsh -NoProfile -File <절대 경로>`(권장 — 새 프로세스: env · 변수가 프로세스와 함께 사라진다) 또는 `pwsh -NoProfile`로 새로 연 창에 파일 전문 붙여넣기(`& { … }` 한 문 · 빈 줄 0) · O = 관찰(쓰기 0) · W = 변경 · 입력은 전부 가려진다):

  | 파일(이름) | 종류 · 단계 | 하는 일 | 정지점(입력 순서) | 바꾸는 것 |
  |---|---|---|---|---|
  | `o2-kv-judge.ps1`(O-2) | O · L3 | identity-admin 10경로 × dev · prod — 존재 · 버전 · 키 집합 · 키별 sentinel 여부 · W-2 전제 | root 토큰 | 없음 |
  | `o4-eso-prod-role.ps1`(O-4) | O · L3 | `auth/kubernetes/role/eso-prod` 투영 · `vault policy read eso-prod`(vault-prod 첫 로그인 전 점검) | root 토큰 | 없음 |
  | `w2-kv-seed.ps1`(W-2) | W · L7(dev) · L12(prod) | env 하나의 4경로(아래 A 표) | env · root 토큰 · `seed` | kv 4경로 |
  | `o3-kv-gate.ps1`(O-3) | O · L8(dev) · L12(prod) | 게이트 1(키 단위 — `vault-unseal.md` §US6) | env · root 토큰 | 없음 |
  | `o6-pre-dragonfly-acl.ps1`(O-6 사전) | O · L6 | kv acl 2경로의 줄 꼴 · pod 사용자 줄 꼬리 분류(해시 · 내용 0) | root 토큰 | 없음 |
  | `w6-acl-delete.ps1`(W-6 acl 삭제) | W · L6 | kv acl 한 경로의 모든 버전 · 메타데이터 삭제 — 허용 목록 = `kv/dev/dragonfly/acl` · `kv/prod/dragonfly/acl` 둘뿐 · 삭제 전 live · 키 집합 = {`users.acl`}(값 0) · 삭제 뒤 `No value found` 확인(T075 보정 2026-11-17 · 리뷰 KB-3 · KA-5) | 경로(가려진다) · root 토큰 · 같은 경로 재타자(Ordinal) | kv acl 1경로(삭제) |
  | `w6-render-dragonfly-acl.ps1`(W-6) | W · L6 | Dragonfly 7경로 — 사용자 경로는 live-ok면 건너뛰고 acl을 live 비밀번호로 B2 렌더(T057 op1 파생 · 시드 · 재렌더 · 회전의 정본) | root 토큰 · `seed` | kv acl(없는 경로만) |
  | `w6-acl-load.ps1`(W-6 LOAD) | W · L6 | admin `ACL LOAD` 1회(재시작 0) | env · root 토큰 · `load-<env>` | Dragonfly 메모리의 규칙 |
  | `o6-post-dragonfly-dryrun.ps1`(O-6 사후) | O · L6 | admin `ACL DRYRUN` 표(dev 7행 · prod 5행 — 명령 실행 0) | env · root 토큰 | 없음 |

  모의 하네스: `pwsh -NoProfile -File D:\code\joshuatech_ver2\specs\003-platform-foundation\design\t075-blocks\harness.ps1` → `PASS n / n`(블록을 고치면 다시 돌린다 — 실물 Vault · 클러스터 · Cloudflare에 닿지 않는다).
- **사전**(모든 블록 공통 — §4 T057 「사전」 1–5와 같다):
  1. 창 D: `vault-unseal.md` §0 창 시작 체크리스트(`SaveNothing` · 전사 없음 · **클립보드 기록 0** · **모듈 로깅 정책 0 · 실효 상태 0**(Utility · Security · Management · Core 스냅인 `LogPipelineExecutionDetails` = False 4줄 · `powershell.config.json` 「정책 있음」 줄 0 — 설정 파일은 값과 무관 · T075 보정 2026-11-17 · 리뷰 KB-2 · 라운드 2 KB2-1) — 켜져 있거나 확인하지 못하면 블록이 아무것도 묻기 전에 멈춘다). 체크리스트의 마지막 줄(`$env:KUBECONFIG` 설정 · `kubectl config current-context`)은 건너뛴다 — O-6 사후 · LOAD 블록은 관리자 kubeconfig를 `--kubeconfig "$HOME\.kube\joshuatech-admin.yaml"`로 명령에 직접 적고 `$env:KUBECONFIG`를 쓰지 않는다.
  2. 창 C: 관리자 kubeconfig로 `kubectl -n vault port-forward svc/vault 18200:8200`(`127.0.0.1`과 `[::1]` 두 줄을 본다 — §4 T057 실행 기록 2026-10-22).
  3. 창 D: `Get-ChildItem Env:VAULT_*` 결과 없음 · `~/.vault-token` 없음(블록이 만들고 지운다 — 미리 있으면 건드리지 않고 멈춘다).
  4. PM의 root 토큰 항목(§0 토큰 표 ⑥ — T044 D4). **root 토큰을 붙이기 전에** 첫 줄 `INFO vault CLI`에서 명령 종류가 `Application`이고 경로가 `vault.exe`로 끝나는지 본다(§4 T057 「실행」과 같다).
  5. O-6 사후 · LOAD만: `$HOME\.kube\joshuatech-admin.yaml`이 있다(블록은 있는지만 본다 — 내용은 읽지 않는다).
  6. 블록이 끝에 내는 「창 종료 체크리스트」를 한다. 다음 블록도 새 프로세스로 돌린다.

#### A. kv 시드 — O-2 → W-2 dev → O-3 dev → (GP-2) → W-2 prod → O-3 prod

- **언제**(설계 D10 순서): ① L3 — O-2(두 env 한 번)와 O-4. ② L7 — W-2 dev → L8 O-3 dev. ③ GP-2 머지 명령은 **O-3 dev `gate=PASS` 줄 · L6(아래 B) 완료 · data-assert 7 id PASS를 컨트롤러에게 붙인 뒤에만** 나온다(§3 T075). ④ L12 — W-2 prod → O-3 prod → GP-3. 머지가 먼저 되면 §3 T075 「복구」.
- **경로 · 값**(env마다 — 값은 W-2가 만든다 · 이 표에는 값이 없다):

  | kv 경로(`<role>` = dev `dev_identity_admin` · prod `identity_admin`) | 지금(기록) | T075가 할 일 | 쓰기 꼴 |
  |---|---|---|---|
  | `kv/<env>/db/<role>/app` · `…/owner` · `kv/<env>/kafka/identity-admin` · `kv/<env>/dragonfly/identity-admin` | 있음(T054 · T056 · T057) | 없음 — O-2 · O-3가 키 집합만 본다 | — |
  | `kv/<env>/authentik/identity-admin` | sentinel 5키 | `jwks_url` · `issuer`만 계약 값으로(`http://authentik-server.identity.svc:9000/application/o/identity-admin/jwks/` · `https://auth.joshuatech.dev/application/o/identity-admin/`). `client_id` · `client_secret` · `api_token`은 sentinel 그대로 | `vault kv patch "-cas=<n>" <경로> issuer=<값> jwks_url=<값>`(비밀 아님 — argv 허용 · 나머지 3키 보존 · VD-T075-11) |
  | `kv/<env>/authentik/webhooks/identity-admin` | sentinel | `secret` = CSPRNG 32바이트 → base64url 43자로 덮어쓴다 · HMAC 키 = 그 43자 문자열의 ASCII 바이트(디코드하지 않는다 · 끝 줄바꿈 없음) · dev ≠ prod · US4(T081)에서도 바꾸지 않는다 | `vault kv put "-cas=<n>" <경로> -`(JSON stdin) |
  | `kv/<env>/django/identity-admin` | 없음 | `secret_key` = CSPRNG 48바이트 → base64url 64자(W009) · dev ≠ prod | `-cas=0` JSON stdin |
  | `kv/<env>/sentry/identity-admin` | 없음 | `{"dsn": ""}` — Sentry 끔(경로가 없으면 `identity-admin-env`가 `SecretSyncedError`) · 실값은 T100 | `-cas=0` JSON stdin |
  | `kv/<env>/openfga/store_id` · `…/preshared` | T075에서 v1 sentinel | T075에서는 보존한다. §3 T082 L5에서 W′2로 네 경로를 교체하고 R′ `post`로 판정한다(T082 보정 2026-12-08 — 이전 문구 「그대로(면제 셋 · 교체는 T082)」). 교체 완료 표기는 라이브 뒤 커밋 ③에서 채운다. | T082 W′2의 현재 판 CAS · JSON stdin |

- **실행 · 기대 출력**(값 · 해시 · 토큰은 어디에도 나오지 않는다 — 하네스 화면 출력에서 `INFO` · `OK Vault` 줄만 실물 모양으로 바꿨다):
  1. **O-2**(L3): `pwsh -NoProfile -File D:\code\joshuatech_ver2\specs\003-platform-foundation\design\t075-blocks\o2-kv-judge.ps1` → 정지점 root 토큰. 기대(W-2 전):

     ```text
     INFO vault CLI: Vault v… · Application ~\…\vault.exe — 판정 전용(쓰기 0)
     OK   Vault 도달 · 초기화됨 · unsealed(seal type=ocikms · server 2.0.4)
     OK   토큰 정책에 root 포함 — 판정(읽기 전용)을 시작한다
     JUDGE kv/dev/db/dev_identity_admin/app — live v1 · 키 집합 일치 · username=값 있음 · password=값 있음 · url=값 있음 → W-2 전제 OK(기존 경로 — 그대로 둔다)
     …
     JUDGE kv/dev/authentik/identity-admin — live v1 · 키 집합 일치 · client_id=sentinel · client_secret=sentinel · jwks_url=sentinel · issuer=sentinel · api_token=sentinel → W-2 전제 OK(jwks_url · issuer = sentinel → W-2 가 계약 값으로 patch)
     JUDGE kv/dev/authentik/webhooks/identity-admin — live v1 · 키 집합 일치 · secret=sentinel → W-2 전제 OK(sentinel → W-2 가 CSPRNG 43자로 덮어쓴다)
     JUDGE kv/dev/django/identity-admin — absent(경로 없음) → W-2 전제 OK(absent — W-2 가 만든다)
     JUDGE kv/dev/sentry/identity-admin — absent(경로 없음) → W-2 전제 OK(absent — W-2 가 만든다)
     JUDGE kv/dev/openfga/store_id — live v1 · 키 집합 일치 · store_id=sentinel → W-2 전제 OK(sentinel 그대로 — 면제 · T082)
     …(JUDGE 20줄 — dev 10 · prod 10)

     --- T075 O-2 kv 판정 요약(값 없음 · 쓰기 0 — 런북 bootstrap.md §4 T075 기록 칸에 그대로 기록) ---
     …(20행)
     o2 W-2 전제: dev 10/10 · prod 10/10
     판정: W-2 전제 충족(dev · prod) — 이 출력을 컨트롤러에게 붙인 뒤 W-2 dev 를 실행한다
     ```

  2. **O-4**(L3): `…\o4-eso-prod-role.ps1` → root 토큰. 기대: `PASS bound_service_account_names = [eso-prod]` · `PASS bound_service_account_namespaces = [external-secrets]` · `PASS token_policies = [eso-prod]` · `PASS audience = vault` · `PASS token_ttl = 3600` · `PASS token_max_ttl = 14400` · `PASS policy eso-prod = path "kv/data/prod/*" { capabilities = ["read"] } / path "kv/metadata/prod/*" { capabilities = ["read"] }` · 그 밖의 토큰 필드 7(T075 보정 2026-11-17 · 리뷰 KB-6 — `roles.tf`는 `token_type`만 정하고 나머지는 기본값이다) `PASS token_type = service` · `PASS token_period = 0` · `PASS token_explicit_max_ttl = 0` · `PASS token_num_uses = 0` · `PASS token_bound_cidrs = []` · `PASS token_no_default_policy = False` · `PASS bound_service_account_namespace_selector = ""` · `o4=PASS 14/14`(값은 비밀이 아니다).
  3. **W-2 dev**(L7): `…\w2-kv-seed.ps1` → ① `dev` ② root 토큰 ③ 쓸 경로 목록을 본 뒤 `seed`(그 밖의 입력 · 대문자 = 쓰기 0으로 중단). 기대(첫 실행):

     ```text
     INFO vault CLI: Vault v… · Application ~\…\vault.exe — JSON stdin 형식은 T045 · T054 · T056 · T057 블록의 되읽기 해시 일치로 CLI v2.1.0 에서 확인했다 · kv patch 꼴은 이 블록이 처음이다(VD-T075-11 — 되읽기가 잡는다)
     OK   Vault 도달 · 초기화됨 · unsealed(seal type=ocikms · server 2.0.4)
     OK   대상 env = dev — 쓸 수 있는 경로 4(아래 판정이 정한다)
     OK   토큰 정책에 root 포함 — 쓰기 보호 판정(읽기 전용)을 시작한다
     PLAN kv/dev/authentik/identity-admin — jwks_url · issuer = sentinel → 계약 값 patch 예정(나머지 3키 보존) · 지금 v1
     PLAN kv/dev/authentik/webhooks/identity-admin — secret = sentinel → CSPRNG 43자로 덮어쓰기 예정 · 지금 v1
     PLAN kv/dev/django/identity-admin — absent → 생성 예정 · 지금 v0
     PLAN kv/dev/sentry/identity-admin — absent → 생성 예정 · 지금 v0
     판정 결과: 쓰기 예정 4 · 건너뜀 0 · 중단 0

     쓸 경로 4개(이 순서로 쓴다 — 값은 이 블록이 만든다 · 화면에 나오지 않는다):
       - kv/dev/authentik/identity-admin  (patch · -cas=1 · …)
       - kv/dev/authentik/webhooks/identity-admin  (덮어씀 · -cas=1 · …)
       - kv/dev/django/identity-admin  (생성 · -cas=0 · …)
       - kv/dev/sentry/identity-admin  (생성 · -cas=0 · …)
     OK   kv/dev/authentik/identity-admin v2 — patch · 되읽기 일치(jwks_url·issuer = 계약 값 · 보존 client_id·client_secret·api_token)
     OK   kv/dev/authentik/webhooks/identity-admin v2 — 덮어씀 · 되읽기 해시 일치(secret)
     OK   kv/dev/django/identity-admin v1 — 생성 · 되읽기 해시 일치(secret_key)
     OK   kv/dev/sentry/identity-admin v1 — 생성 · 되읽기 해시 일치(dsn)

     --- T075 W-2 kv 쓰기 결과 요약(env=dev · 값 없음 — 런북 bootstrap.md §4 T075 기록 칸에 그대로 기록) ---
     …(4행)
     이 실행이 kv 에 쓴 경로: 4건(검증 완료 4 · 응답 유실 뒤 재판정으로 검증 완료 0 · 기록 후 검증 실패 0) · 결과 미확인 0 · 건너뜀 0 · 중단 0 · 미실행 0
     판정: dev 4경로 준비 완료(쓰기 또는 이미 씀) — 다음 = O-3 dev(게이트 · gate=PASS n/n 한 줄을 컨트롤러에게)
     ```

     재실행이면 4경로가 `SKIP …`(이미 썼다 — 회전이 아니다)로 나오고 `INFO 쓸 경로 없음 — dev 4경로 모두 이미 쓴 상태` 뒤 쓰기 확인 정지점이 없다.
  4. **O-3 dev**(L8): `…\o3-kv-gate.ps1` → ① `dev` ② root 토큰. 기대: `PASS <검사>` 21줄(authentik 키 집합 · `jwks_url` · `issuer` = 계약 값 · `api_token` · `client_id` · `client_secret` = sentinel · webhooks 키 집합 · `secret` 43자 · 서로 다른 글자 16 이상(T075 보정 2026-11-17 · 리뷰 KB-9 — 32바이트 CSPRNG 값이 16 미만일 확률 2.2×10⁻¹³ 이하 · 근거 = `t075-blocks/README.md`) · django 키 집합 · `secret_key` W009 · sentry 키 집합 · `dsn` 빈 값 · openfga 둘의 키 집합 · sentinel · db app · owner · kafka · dragonfly 키 집합 · 면제 밖 `PLACEHOLDER-` 0) · **`gate=PASS 21/21`** — 이 줄을 컨트롤러에게 붙인다. O-3은 **US6(T075) 시점의 게이트**다 — 면제 셋 · 판정 밖 키가 sentinel이어야 PASS라 T081(Authentik 실값) · T082(OpenFGA 실값) 뒤에는 구조적으로 FAIL한다. 그때는 기대를 바꾼 판(T081 · T082가 만든다)을 쓰고 이 블록을 고쳐 돌리지 않는다(리뷰 KA-8).
  5. **W-2 prod → O-3 prod**(L12): 3 · 4를 `prod`로. W-2 prod는 dev의 웹훅 `secret` · `secret_key`가 W-2 꼴로 있어야 진행한다(dev 먼저 — 쌍 판정 dev ≠ prod). O-3 prod 기대 = 위 21줄 + `PASS webhooks secret: dev 해시 ≠ prod 해시` · `PASS django secret_key: dev 해시 ≠ prod 해시` · **`gate=PASS 23/23`**.
- **판정**: W-2 요약 4행이 `patch v2 · 되읽기 일치(…)` · `덮어씀 v2 · 되읽기 해시 일치(secret)` · `생성 v1 · 되읽기 해시 일치(…)` · `기록됨(응답 유실 — 이 실행의 값 …) · …`(응답 유실 뒤 재판정으로 검증 — 정상 완료와 같다) 또는 `건너뜀(…)`이고 `판정: <env> 4경로 준비 완료` 줄이 나오면 그 env의 쓰기가 끝났다. 게이트는 O-3의 `gate=PASS n/n` 한 줄이다(dev 21 · prod 23) — **`gate=PASS`가 아니면 GP-2 · GP-3 머지 명령은 나오지 않는다.**
- **실패 시**(값 · 해시는 어디에도 나오지 않는다 · 수동 확인은 값을 출력하지 않는 명령만 — §4 T057 실패 표의 창 전제 · 모듈 로깅 · Vault 도달 · 토큰 행은 그대로 적용된다):

  | 출력 | 뜻 | 조치 |
  |---|---|---|
  | `JUDGE <경로> — … → W-2 전제 어긋남(…)` · `판정: W-2 전제 미충족`(O-2) | 기록과 다른 상태(키 집합 · sentinel이어야 할 값 · 비지 않은 `dsn` · 실값 `store_id` · 판정 불가) — 쓰기 0 | `error — …` · `kv get 응답을 해석하지 못했다`(일시 오류)면 재실행. 그 밖은 W-2를 돌리지 않고 출력을 컨트롤러에게 붙인다(사람 판정) |
  | `STOP <경로> — live-mismatch: jwks_url · issuer 가 둘 다 sentinel 도 둘 다 계약 값도 아니다(…)` | authentik 경로가 반쯤 바뀌었거나 다른 값이다 — 쓰기 0 · 덮어쓰지 않는다 | §4 T057 ① 점검 블록의 방법(버전 이력 · 키 이름 — 값 없음)으로 누가 바꿨는지 본 뒤 사람 판정 |
  | `STOP <경로> — absent — T044 sentinel 경로가 없다(…)` | 웹훅 · authentik 경로가 없다(T044 투입 기록과 다르다) — 쓰기 0 | 컨트롤러에게 보고(§3 T044 단계 13 기록과 대조) |
  | `STOP <경로> — live-mismatch: secret 이 sentinel 도 43자 base64url 도 아니다(…)` · `secret 의 서로 다른 글자가 16 미만이다(CSPRNG 값이 아니다 …)` · `secret_key 가 이 블록의 꼴(64자 base64url · W009)이 아니다(…)` · `dsn 이 빈 값이 아니다(…)` | 이미 값이 있는데 W-2 꼴이 아니다(줄바꿈 · 길이 · 문자 · 글자 종류가 너무 적다(KB-9 — 손으로 만든 값 신호) · `django-insecure-` 등 — 분류만) — 쓰기 0 · 덮어쓰지 않는다 | 누가 넣었는지 확인한 뒤 사람 판정(이 블록은 정정하지 않는다) |
  | `STOP <경로> — secret 이 prod 의 것과 같다 — dev ≠ prod 이어야 한다(…)`(또는 `secret_key` · dev의 것) | 다른 env와 같은 값 — 블록 밖에서 들어간 값이다(블록은 경로마다 독립 RNG) — 쓰기 0 | 사람 판정 — 어느 쪽이 블록 밖 값인지 버전 이력으로 본다(머지 뒤면 회전 — T084) |
  | `STOP kv/dev/… — prod 차례인데 dev 의 <키> 값이 W-2 꼴로 있지 않다(…) — dev 먼저(…)` | prod를 dev보다 먼저 돌렸다 — 쓰기 0 | W-2 dev → O-3 dev를 끝낸 뒤 prod |
  | `STOP <경로> — error — metadata 조회 exit=…` | 일시 오류(권한 403 · 500 · 연결) — 판정 단계라 쓰기 0 | 창 C · 토큰 확인 뒤 재실행 |
  | `STOP <경로> — 쓰기 거부(exit=…) · 재판정 current_version 그대로 = 쓰지 않았다(…)` · 요약 `중단(쓰기 거부 … 쓰지 않았다)` | 쓰기가 거부됐고 다시 판정해도 버전이 그대로다 — 그 경로는 쓰지 않았다 · 뒤 경로 미실행 | 토큰 정책 · 창 C를 확인한 뒤 재실행(쓴 경로는 건너뛴다). 반복되면 멈춘다 |
  | `OK   <경로> v… — 기록됨(응답 유실 — 이 실행의 값 · 쓰기 exit=… 뒤 재판정) · …` · 집계 `응답 유실 뒤 재판정으로 검증 완료 1`(STOP 아님) | 응답이 유실됐지만 kv의 새 버전이 이 실행의 값임을 되읽기로 확인했다 — 정상 완료와 같다 | 조치 없음 · 실행 기록에 그 줄을 옮긴다(창 C 순단 신호) |
  | `STOP <경로> — 쓰기 거부(exit=…) · CAS 충돌(다른 값 — … · 값 · 해시는 출력하지 않는다): kv 의 v<n> 은 다른 기록자의 값이다` | 판정 뒤 다른 기록자가 그 경로를 썼다(응답 유실과 같은 CLI 문구 — 되읽기 값으로 가른다) — 덮어쓰지 않았다 | 같은 시각에 그 경로를 쓴 창 · 작업자를 확인한다 → 재실행(그 값을 판정한다 — 꼴이 맞으면 건너뜀 · 아니면 STOP) |
  | `STOP <경로> — 쓰기 거부(exit=…) · 재판정 <종류>(…): 이 실행의 값이 기록됐는지 확인하지 못했다(…)` · 요약 `결과 미확인(…)` | 재판정 자체가 일시 오류 · 다른 버전 | 지우지 말고 O-2로 본 뒤 재실행 |
  | `STOP <경로> — 되읽기 실패(exit=…)` · `되읽기 응답을 해석하지 못했다(…)` | 쓰기는 됐다 — 되읽기만 실패 | 재실행이 복구다(O-2로 먼저 본다 — 꼴이 맞으면 건너뛴다) |
  | `STOP <경로> — 되읽기 불일치(키 집합 불일치(…) · 해시 불일치(<키>) …)` | 저장 값이 블록이 보낸 값과 다르다 — patch면 보존 키(`client_id` 등)가 바뀌었을 수 있다(CLI 동작 변화 — patch 꼴은 이 블록이 처음이다 · VD-T075-11) | 더 시도하지 않고 컨트롤러에게 보고(블록 결함 후보) |
  | `STOP <경로> — 쓰기 뒤 메타데이터가 current_version=<n> · 삭제 없음이 아니다(…)` | 값 대조는 끝났고 metadata만 어긋났다 | §4 T057 실패 표의 같은 행과 같다 |
  | 요약 `결과 미확인(쓰기 진행 중 중단 …)` | 쓰기 도중 중지(Ctrl+C) | 지우지 말고 O-2로 본 뒤 재실행(그 실행의 값이 있으면 건너뛴다) |
  | `FAIL <검사> — FAIL(<사유>)` · `gate=FAIL k/n`(O-3) | 게이트 미충족 — 사유는 키 이름 · 분류뿐(값 0) | `sentinel 그대로(W-2 미실행)` → 그 env의 W-2 · `dev 와 prod 가 같다` · `서로 다른 글자 16 미만(CSPRNG 값이 아니다 …)` → 사람 판정(이 블록으로 다시 쓰지 않는다) · `읽지 못했다 — error …` · `판정 불가` → 재실행 · 그 밖 → 컨트롤러에게 보고 |
  | `FAIL <필드> = <값>(기대 …)` · `o4=FAIL k/14`(O-4) | `eso-prod` role · 정책이 선언(`infra/vault`)과 다르다(TTL · 바인딩 · 줄 추가) | 값은 비밀이 아니다 — 출력을 컨트롤러에게 붙인다 · 정례 `tofu -chdir=infra/vault plan`으로 drift를 보고 고치는 apply는 운영자가 한다 |
- **기록 칸 A**(실행 뒤 컨트롤러가 채운다 — 날짜 · 시각(KST, Z 병기) · 값 · 해시 · 토큰은 적지 않는다):

  | 항목 | 값 |
  |---|---|
  | O-2 — `INFO vault CLI` 줄 · `o2 W-2 전제:` 줄 · 판정 줄 | 2026-11-19 15:44 KST(06:44Z) 이전(L3) · `INFO vault CLI: Vault v2.1.0 (cb6a54f…), built 2026-08-31 · Application ~\AppData\Local\Microsoft\WinGet\Links\vault.exe` · `OK Vault 도달 · 초기화됨 · unsealed(seal type=ocikms · server 2.0.4)` · JUDGE 20줄 = 위 「경로 · 값」 표 「지금(기록)」 열과 행마다 일치 · `o2 W-2 전제: dev 10/10 · prod 10/10` · `판정: W-2 전제 충족(dev · prod)` |
  | O-4 — 14행 · `o4=` 줄 | O-2와 같은 창(L3) · PASS 14줄(bound_service_account_names [eso-prod] · namespaces [external-secrets] · token_policies [eso-prod] · audience vault · ttl 3600 · max_ttl 14400 · type service · period 0 · explicit_max_ttl 0 · num_uses 0 · bound_cidrs [] · no_default_policy False · namespace_selector "" · policy eso-prod = `kv/data/prod/*` · `kv/metadata/prod/*` read) · `o4=PASS 14/14` |
  | W-2 dev — 요약 4행 · 집계 줄 · 판정 줄 · 경고(클립보드) 유무 | 2026-11-19 · L6 끝(18:45:38 KST · 09:45:38Z) 뒤 · GP-2 머지(19:10:47 KST · 10:10:47Z) 전(블록이 시각을 찍지 않아 정확한 시각은 기록 없음) · 사용자 「진행」 뒤 PLAN 4 → `seed` · authentik `patch v2 · 되읽기 일치(jwks_url·issuer = 계약 값 · 보존 client_id·client_secret·api_token)`(VD-T075-11 PASS — kv patch 꼴 첫 실측) · webhooks `덮어씀 v2 · 되읽기 해시 일치(secret)` · django `생성 v1 · 되읽기 해시 일치(secret_key)` · sentry `생성 v1 · 되읽기 해시 일치(dsn)` · `이 실행이 kv 에 쓴 경로: 4건(검증 완료 4 · …) · 결과 미확인 0 · 건너뜀 0 · 중단 0 · 미실행 0` · `판정: dev 4경로 준비 완료` · 클립보드 경고 유무는 기록 없음 |
  | O-3 dev — `gate=` 줄 | **`gate=PASS 21/21`**(2026-11-19 · GP-2 머지 전 — PASS 21줄 = 「실행 · 기대 출력」 4의 목록 그대로 · 면제 밖 `PLACEHOLDER-` 0(10경로)) |
  | W-2 prod — 요약 4행 · 집계 줄 · 판정 줄 | 2026-11-20 · L13(10:26:52 KST · 01:26:52Z) 뒤 · GP-3 머지(12:33:46 KST · 03:33:46Z) 전(정확한 시각은 기록 없음) · 사용자 「진행」 뒤 `OK 대상 env = prod — 쓸 수 있는 경로 4` · PLAN 4 → `seed` · 요약 4행 = dev와 같은 꼴(authentik `patch v2` · webhooks `덮어씀 v2` · django `생성 v1` · sentry `생성 v1` — 모두 되읽기 일치) · `이 실행이 kv 에 쓴 경로: 4건(검증 완료 4 · …) · 결과 미확인 0 · 건너뜀 0 · 중단 0 · 미실행 0` · `판정: prod 4경로 준비 완료`(VD-T075-11 prod 몫 PASS) |
  | O-3 prod — `gate=` 줄 | **`gate=PASS 23/23`** — dev와 같은 21줄(경로만 prod) + `PASS webhooks secret: dev 해시 ≠ prod 해시` · `PASS django secret_key: dev 해시 ≠ prod 해시` |

#### B. Dragonfly ACL 재렌더 — UD-9 = B2(L6 · GP-2 전)

- **무엇**: pod 사용자 줄에 B2 꼬리를 붙인다(UD-9 · 설계 D20) — identity-admin `~revoked:* ~identity-admin:* +@all -@admin -@dangerous -client` · sample-pod `%R~revoked:* ~sample-pod:* +@all -@admin -@dangerous -client` · admin `~* &* +@all` · default `USER default OFF +auth +hello`는 그대로. 사용자 비밀번호 5경로는 그대로 두고 acl 2경로만 W-6으로 다시 렌더한다(회전이 아니다). W-6은 렌더한 pod 사용자 줄마다 B2 꼬리를 단언하고 허용 토큰과 글자 단위로 대조한다(`cmd|sub` · `reset` · 허용 밖 카테고리 = 기동 무인증 꼴 — 쓰기 전 STOP). 렌더 꼴은 운영 digest Dragonfly 로컬 컨테이너로 기동 · `ACL LOAD` · NOPERM · 앱 경로까지 확인했다(VD-T075-17 — `t075-blocks/README.md`).
- **언제**: L5(GP-1 머지) 뒤 · **GP-2 머지 전**. 지금 Dragonfly 소비자는 data-assert Job뿐이라 성공한 `ACL LOAD`가 모든 연결을 끊어도 영향이 0이다.
- **규칙**: **재시작하지 않는다** — 실행 중 `ACL LOAD`가 실패하면 옛 규칙이 메모리에 남지만(안전) 같은 파일로 기동하면 무인증이다(aclfile 토큰 오류 → default nopass — UD-9 실측). pod 삭제 · `kubectl rollout restart`는 이 절에서 쓰지 않는다(§4 T057 「ACL 파일 갱신」 5단계는 아무도 AUTH하지 못했던 F12 전용). 단계마다 다시 보고 다음으로 간다.
  - **재시작 요인 보류**(T075 보정 2026-11-17 · 리뷰 KA-7): **2단계부터 8단계의 prod O-6 사후 PASS까지 두 env 모두** Dragonfly 재시작 요인을 보류한다 — SUC 창(§6 — 일요일 03:00–05:00 KST) · 노드 B 작업 · pod 삭제 · rollout. 3단계가 두 env의 acl을 한 번에 B2로 쓰므로 그 뒤 마운트 파일은 그 env의 `ACL LOAD`(6단계 · prod는 8단계)로 아직 라이브 검증되지 않은 상태다 — 그 사이 재시작은 검증 전 파일로 기동한다. **L6 시작 전**에 SUC 다음 창과 노드 작업 일정을 보고(컨트롤러 agent-view `kubectl -n system-upgrade get plans` · 운영자 일정), 창과 겹치면 L6을 미룬다.
  - **기대된 일시 상태**: dev `ACL LOAD`(6단계) 뒤 GP-A 머지 전에 data-assert가 다시 돌면(Job 재실행 · selfHeal) `acl-list`는 FAIL이다 — 옛 `acl-list`(identity-admin `ACL LIST` 허용 기대)가 B2(NOPERM)를 만난 것이다. 회귀가 아니다 — GP-A 머지 뒤의 재실행(8단계)이 판정한다.
- **적용 순서**(설계 D20 · env마다 dev 먼저 — **2 · 3단계만 두 env를 한 번에 한다**: W-6은 T057 op1처럼 7경로를 함께 판정하므로 한 env의 acl만 지우면 다른 env의 옛 규칙 acl에서 STOP(쓰기 0)한다. prod의 메모리 규칙은 8단계의 prod `ACL LOAD` 전까지 바뀌지 않는다):
  1. **O-6 사전**(`o6-pre-dragonfly-acl.ps1` · 두 env): 기대 = 두 행이 `… 4줄 · default 줄 정확 · admin 줄 꼴 정확 · identity-admin 꼬리 = 옛 규칙(+@all) · sample-pod 꼬리 = 옛 규칙(+@all) → FAIL(옛 규칙 — UD-9 적용 전이면 기대한 FAIL · 적용 뒤면 회귀)`(prod는 `3줄 · … · sample-pod 줄 없음(prod — 계약)`) · 요약 `o6-pre dev=FAIL(옛 규칙 …) prod=FAIL(옛 규칙 …)`. 다른 FAIL(`바이트: …` · `금지 꼴: …` · `줄 수 …` · `판정 불가 …` · `옛 규칙 꼬리 밖의 결함 — …` — 옛 꼬리를 B2로 바꿔도 남는 결함이 있다 · T075 보정 2026-11-17 · 리뷰 KA-3)이면 멈추고 컨트롤러에게 보고한다.
  2. **acl 2경로 삭제**(`w6-acl-delete.ps1` — 새 프로세스로 두 번 · `kv/dev/dragonfly/acl` → `kv/prod/dragonfly/acl` · **한 번에 한 경로**): 정지점 ① 지울 경로(허용 목록 = 그 두 경로뿐 — 밖이면 root 토큰을 묻기 전에 멈춘다 · 사용자 · admin 경로는 이 블록으로 지울 수 없다) ② root 토큰 ③ 같은 경로 재타자(Ordinal — 다르면 지우지 않는다). 블록이 지우기 전에 live · 키 집합 = {`users.acl`}(값 미출력)을 보고, 지운 뒤 `No value found`로 확인한다. 기대(경로마다):

     ```text
     OK   kv/dev/dragonfly/acl — 모든 버전 · 메타데이터 삭제(No value found 확인 · 삭제) · 다음 = W-6(w6-render-dragonfly-acl.ps1 — 두 env 의 acl 을 지운 뒤 한 번 · 사용자 경로는 그대로)
     acl-delete kv/dev/dragonfly/acl = OK(모든 버전 · 메타데이터 삭제 — No value found 확인 · 삭제) · 다음 = W-6
     ```

     이미 없으면 `acl-delete <경로> = 이미 없음(absent — 지울 것이 없다) · 다음 = W-6(…)`(성공). **T057 ② 삭제 블록(`[t057-cleanup-delete]`)은 쓰지 않는다**(T075 보정 2026-11-17 · 리뷰 KB-3 · KA-5 — 그 허용 목록은 사용자 · admin 경로까지라 잘못 치면 영구 삭제되고, 그 OK 줄은 op1(옛 판) 재실행을 안내한다). 「머지 전에만 지운다」(§4 T057 「정리 판단」)의 예외인 까닭: acl은 그 env 사용자 비밀번호(kv 사용자 경로 — 그대로 둔다)의 SHA-256으로 만든 파생값이라 3단계 W-6이 같은 비밀번호로 다시 렌더한다 — 잃는 값이 없다. 삭제와 재렌더 사이에 ESO 주기가 끼면 ES가 잠시 `SecretSyncedError`다(Secret은 `Retain` — 돌고 있는 pod 영향 0).
  3. **W-6**(`w6-render-dragonfly-acl.ps1`): 정지점 ① root 토큰 ② 쓸 경로 목록이 acl 2경로뿐인지 본 뒤 `seed`. 기대(하네스 S37b · CH-02 — 2단계 삭제 블록 두 번 뒤):

     ```text
     INFO vault CLI: Vault v… · Application ~\…\vault.exe — JSON stdin 형식은 T045 · T054 · T056 블록, 줄바꿈(LF)이 든 값(users.acl)의 왕복은 T057 블록(2026-10-22 시드 · 「ACL 파일 갱신」)의 되읽기 해시 일치로 CLI v2.1.0 에서 확인했다(…)
     OK   Vault 도달 · 초기화됨 · unsealed(seal type=ocikms · server 2.0.4)
     OK   토큰 정책에 root 포함 — 판정(읽기 전용)을 시작한다
     SKIP kv/dev/dragonfly/admin — live-ok(…)
     SKIP kv/dev/dragonfly/identity-admin — live-ok(…)
     SKIP kv/dev/dragonfly/sample-pod — live-ok(…)
     PLAN kv/dev/dragonfly/acl — absent → 생성 예정
     SKIP kv/prod/dragonfly/admin — live-ok(…)
     SKIP kv/prod/dragonfly/identity-admin — live-ok(…)
     PLAN kv/prod/dragonfly/acl — absent → 생성 예정
     판정 결과: 생성 예정 2 · 건너뜀(live-ok) 5 · 중단 0

     쓸 경로 2개(이 순서로 쓴다) — …:
       - kv/dev/dragonfly/acl  (키 users.acl · dev 사용자 비밀번호의 SHA-256 으로 렌더(pod 사용자 줄 = B2 꼬리) — …)
       - kv/prod/dragonfly/acl  (키 users.acl · prod 사용자 비밀번호의 SHA-256 으로 렌더(pod 사용자 줄 = B2 꼬리 · sample-pod 없음) — …)
     OK   kv/dev/dragonfly/acl v1 — 생성 · 되읽기 해시 일치(users.acl)
     OK   kv/prod/dragonfly/acl v1 — 생성 · 되읽기 해시 일치(users.acl)

     --- T075 W-6 Dragonfly ACL 렌더(B2) 결과 요약(값 없음 — 런북 bootstrap.md §4 T075 기록 칸에 그대로 기록) ---
     …(7행 — 건너뜀(live-ok …) 5 · 생성 v1 · 되읽기 해시 일치(users.acl) 2)
     이 실행이 kv 에 새로 쓴 경로: 2건(생성·검증 완료 2 · …) · 결과 미확인 0 · 건너뜀 5 · 중단 0 · 미실행 0
     판정: kv 7경로 준비 완료(생성 또는 live-ok · acl = B2 렌더) — 이 출력을 컨트롤러에게 붙인다 · 다음 = 런북 bootstrap.md §4 T075 적용 순서 4단계(…)
     ```

     사용자 경로가 `PLAN`(생성 예정)으로 나오면 `seed`를 입력하지 않는다(Ctrl+C = 쓰기 0 — 사용자 경로가 없어졌다 = 새 비밀번호 = 회전이 된다 · 컨트롤러에게 보고). 직후 O-6 사전을 다시 돌리면 `o6-pre dev=PASS(B2) prod=PASS(B2)`다(선택 — kv만 본다). **3단계가 끝난 시각(UTC — 마지막 `OK … acl v1` 줄을 본 때 · `[DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ')`)을 기록 칸 B에 적는다** — W-6은 시각을 찍지 않는다 · 4단계 `REFRESH` 판정의 기준이다(T075 보정 2026-11-17 · 리뷰 KA-9).
  4. **ESO 갱신 확인**(dev): 빠른 길 = 창 B(관리자 kubeconfig — `--kubeconfig` 직접)의 `force-sync` 어노테이션 · 기다리는 길 = ESO 주기(`refreshInterval` 5m):

     ```powershell
     $kc = "$HOME\.kube\joshuatech-admin.yaml"
     $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
     kubectl --kubeconfig $kc -n data annotate externalsecret dragonfly-dev-acl "force-sync=$ts" --overwrite
     ```

     판정(agent-view — 값은 보지 않는다): `kubectl -n data get externalsecret dragonfly-dev-acl -o custom-columns='NAME:.metadata.name,REFRESH:.status.refreshTime,SYNCED_RV:.status.syncedResourceVersion'`와 `kubectl -n data get externalsecret dragonfly-dev-acl` → STATUS `SecretSynced` · READY `True` · `REFRESH`가 3단계 끝 시각(기록 칸 B — UTC)보다 뒤(§4 T057 「ACL 파일 갱신」 4와 같은 판정).
  5. **kubelet 반영**(dev — 창 B · 읽기 · 관리자 kubeconfig를 명령에 직접 — 새 창이면 `$kc`부터):

     ```powershell
     $kc = "$HOME\.kube\joshuatech-admin.yaml"
     kubectl --kubeconfig $kc -n data exec deploy/dragonfly-dev -c dragonfly -- ls -la /etc/dragonfly
     ```

     → `..data -> ..<YYYY_MM_DD_HH_MM_SS.…>` 링크 대상 이름의 시각(UTC)이 **데이터가 바뀐 동기화**(그 env의 acl을 W-6이 쓴 직후의 첫 `SecretSynced`)보다 뒤(T075 보정 2026-11-20 — 이전 문구 「4단계 `REFRESH`보다 뒤」). 기준은 가장 최근 `REFRESH`가 아니다 — 데이터가 바뀌지 않은 동기화는 새 `..data`를 만들지 않는다: 2026-11-19 prod에서 데이터가 바뀐 동기화 08:13:28Z(추론 — `..data` 08:13:47Z로 확인 · 17:13:28 KST · 근거 = 그 시각의 `SecretSynced` 성공 · W-6 prod 쓰기 직후 — 3단계 끝으로 적은 08:13:32Z(17:13:32 KST)보다 4초 앞) 뒤에 `..data` 08:13:47Z(17:13:47 KST)가 생겼고, 그 뒤 데이터 변화 없는 `REFRESH` 08:18:28Z(17:18:28 KST) 뒤에는 새 `..data`가 없었다(build-notes 「T075 라이브 결과」 발견 「ESO 데이터 변화 동기화 ≠ REFRESH」). 그래서 `..data`가 가장 최근 `REFRESH`보다 앞이어도 데이터가 바뀐 동기화보다 뒤면 반영된 것이다. 명령이 실패하면(이미지에 `ls`가 없다) `REFRESH` 뒤 2분 이상 기다린다. 볼륨은 `items`(subPath 아님)라 kubelet이 파일을 바꾼다 — 실행 중인 Dragonfly는 6단계 전까지 옛 규칙 그대로다.
  6. **admin `ACL LOAD`**(dev — **먼저 · 재시작 아님**): `…\w6-acl-load.ps1` → ① `dev` ② root 토큰 ③ 보낼 명령을 본 뒤 `load-dev`. admin 비밀번호는 블록이 kv에서 읽어 `kubectl exec -i`의 stdin으로만 `redis-cli --askpass`에 준다(argv · 화면 · 파일 · 클립보드 0 — 사람이 칠 수 없는 값이라 블록이다). 기대:

     ```text
     INFO vault CLI: Vault v… · Application ~\…\vault.exe · kubectl Application ~\…\kubectl.exe — 변경 = admin ACL LOAD 1회뿐(재시작 0)
     OK   Vault 도달 · 초기화됨 · unsealed(seal type=ocikms · server 2.0.4)
     OK   ACL LOAD env = dev(deploy/dragonfly-dev · ns data)
     OK   토큰 정책에 root 포함 · kv/dev/dragonfly/admin 읽음(값 미출력) · VAULT_TOKEN 지움

     보낼 명령 1개: kubectl --kubeconfig <관리자 kubeconfig> -n data exec -i deploy/dragonfly-dev -c dragonfly -- redis-cli --user admin --askpass ACL LOAD(비밀번호는 stdin 으로만)
       성공하면 Dragonfly 의 모든 연결이 끊긴다(소비자는 다시 붙는다) · 실패하면 옛 규칙이 메모리에 남는다(안전) — 어느 쪽이든 재시작하지 않는다
     OK   dragonfly-dev ACL LOAD — OK · 다음 = O-6 사후(o6-post-dragonfly-dryrun.ps1) dev

     --- T075 W-6 ACL LOAD 결과(env=dev · 비밀번호 · 해시 없음 — 런북 bootstrap.md §4 T075 기록 칸에 그대로 기록) ---
     acl-load dev = OK(admin ACL LOAD — 마운트 aclfile 을 다시 읽었다 · 모든 연결이 끊겼다)
     ```

     `INFO` 줄의 kubectl 경로(`Application` · `kubectl.exe`로 끝나는가)를 root 토큰을 붙이기 전에 본다. 블록은 kv에서 admin 비밀번호를 읽은 직후 `VAULT_TOKEN`을 env에서 지운다 — kubectl 자식 프로세스 env에 root 토큰이 가지 않는다(T075 보정 2026-11-17 · 리뷰 KB-4 · O-6 사후도 같다).

  7. **O-6 사후**(dev): `…\o6-post-dragonfly-dryrun.ps1` → ① `dev` ② root 토큰. 기대:

     ```text
     PASS ACL DRYRUN identity-admin ACL LIST → 거부(This user has no permissions to run the 'ACL LIST' command) · 기대 거부
     PASS ACL DRYRUN identity-admin REPLICAOF NO ONE → 거부(This user has no permissions to run the 'REPLICAOF' command) · 기대 거부
     PASS ACL DRYRUN identity-admin CLIENT LIST → 거부(This user has no permissions to run the 'CLIENT' command) · 기대 거부
     PASS ACL DRYRUN identity-admin GET revoked:sub:x → 허용(OK) · 기대 허용
     PASS ACL DRYRUN identity-admin SET identity-admin:x 1 → 허용(OK) · 기대 허용
     PASS ACL DRYRUN sample-pod SET revoked:sub:x 1 → 거부(This user has no permissions to run the 'SET' command) · 기대 거부
     PASS ACL DRYRUN sample-pod CLIENT KILL ID 1 → 거부(This user has no permissions to run the 'CLIENT' command) · 기대 거부
     o6-post dev=PASS 7/7
     ```

     DRYRUN은 명령을 실행하지 않는다(라이브에 `REPLICAOF`를 보내지 않는다) · `ACL GETUSER`(해시를 보인다) · `MONITOR`(AUTH 평문)는 쓰지 않는다.
  8. **prod**: 1(O-6 사전 — 기대 `prod=PASS(B2)` · kv는 3단계에서 이미 B2) → 4–7을 prod로(`dragonfly-prod-acl` · `deploy/dragonfly-prod` · `load-prod` · 기대 `o6-post prod=PASS 5/5` — prod에는 `sample-pod` 사용자가 없어 그 두 행이 없다). 그다음 GP-A 머지(운영자 · 관문 skip) → 완료된 data-assert Job 삭제(운영자 · 창 B · 관리자 kubeconfig를 명령에 직접 — gitops `platform/policies/tests/README.md` §재실행 모델 · T075 보정 2026-11-17 · 리뷰 KA-6):

     ```powershell
     $kc = "$HOME\.kube\joshuatech-admin.yaml"
     kubectl --kubeconfig $kc -n jt-dev delete job data-assert
     ```

     → selfHeal(≤ 3분)이 Job을 다시 만든다(삭제 시각을 기록 칸 B에) → 컨트롤러(agent-view): `kubectl -n jt-dev get job data-assert`(COMPLETIONS `1/1`) · `kubectl -n jt-dev logs job/data-assert` → 7 id PASS(`acl-list` = identity-admin의 `ACL LIST` → `NOPERM` — B2 꼬리가 빠지면 FAIL하는 회귀 탐지기). **L6 완료 = dev · prod O-6 사후 PASS + data-assert 7 id PASS** — 이 출력을 컨트롤러에게 붙인다(GP-2 머지 선행 조건).
- **실패 갈래**:
  - **W-6 `STOP <acl 경로> — live-mismatch: 옛 규칙 acl — pod 사용자 줄에 B2 꼬리(…)가 없다(…)`**: 2단계를 건너뛰었다 — 쓰기 0 · 옛 acl을 덮어쓰지 않았다(하네스 S37a). 2단계(그 acl 경로 삭제) 뒤 재실행.
  - **W-6 `STOP <acl 경로> — 렌더한 acl 이 허용 꼴이 아니다(…) · put 전 중단(쓰기 0)`**: 렌더 대조 실패 — 블록 결함이다(하네스 S38). 더 시도하지 않고 컨트롤러에게 보고한다(앞 env의 acl은 썼을 수 있다 — 요약 표).
  - **`acl-load <env> = 실패(ACL LOAD 응답 = …)`**: 옛 규칙이 메모리에 남는다(안전). **재시작하지 않는다.** 마운트 파일은 다음 기동에서 무인증이 될 수 있는 상태이므로 Dragonfly 재시작 요인을 멈춘다 — SUC 창 · 노드 작업 보류(**두 env 모두** — 3단계가 두 env의 acl을 같은 렌더로 썼다). 그다음 둘 중 하나:
    - ① W-6 정정 → 하네스 → 2 · 3단계(재렌더) → 4–7.
    - ② ①이 늦으면 **사용자 확인 뒤에만** acl을 T057 op1(옛 판 · 라이브에서 형식이 검증된 판)로 되돌린다: 2단계(acl 경로 삭제 — `w6-acl-delete.ps1` · kv에 W-6의 acl이 있으면 op1이 `acl 내용 불일치`로 멈춘다 · 그 성공 줄의 「다음 = W-6」은 이 갈래에서는 op1로 읽는다) → op1 실행(사용자 경로 `SKIP … live-ok` · acl `absent → 생성`) → 4 · 5단계 반영 확인 → admin `ACL LOAD` → O-6 사전(기대 = 「옛 규칙」 FAIL — 사후 DRYRUN은 B2 기대라 돌리지 않는다). `metadata delete` 뒤라 `kv rollback`은 쓸 수 없다.
  - **`acl-load <env> = 실패(admin AUTH 실패 …)`** · O-6 사후 `판정 불가(admin AUTH 실패 …)`: kv의 admin 비밀번호가 라이브 aclfile과 다르다(회전 반쪽 등) — LOAD는 가지 않았다. 컨트롤러에게 보고한다.
  - **`acl-load <env> = 결과 미확인(kubectl exec exit=… — ACL LOAD 가 Dragonfly 에 닿았는지 모른다 · O-6 사후로 라이브 규칙을 본다)`**(T075 보정 2026-11-17 · 리뷰 KB-10): kubectl이 실패했다 — LOAD가 닿기 전에 끊겼는지 뒤에 끊겼는지 모른다(성공한 LOAD도 모든 연결을 끊는다). **O-6 사후로 본다**: `o6-post <env>=PASS`면 LOAD가 닿았다(다음 단계로) · 옛 규칙 FAIL이면 관리자 kubeconfig · pod 상태(`kubectl -n data get pod -l app.kubernetes.io/name=dragonfly` — agent-view)를 본 뒤 6단계를 다시 한다. O-6 사후도 `kubectl exec 실패`면 같은 확인 뒤 다시 본다. 재시작하지 않는다.
  - **O-6 사후 FAIL인데 LOAD는 OK**(`o6-post <env>=FAIL k/n — ACL LOAD 가 OK 였다면 마운트 파일이 아직 옛 내용이었다(5단계 미반영)`): 5단계를 다시 보고 기다린 뒤 6–7을 다시 한다.
- **기록 칸 B**(실행 뒤 컨트롤러가 채운다 — 날짜 · 시각(KST, Z 병기) · 비밀번호 · 해시 · acl 내용 · 토큰은 적지 않는다):

  | 항목 | 값 |
  |---|---|
  | L6 전 — SUC 다음 창 · 노드 작업 일정(겹침 없음 확인 · 「규칙」 재시작 요인 보류) | 2026-11-19 17:07 KST(08:07Z) · SUC 다음 창 = 2026-11-22(일) 03:00 KST(11-21 18:00Z) — gitops main plan 창 일요일 03:00–05:00 KST(agent-view는 plans 조회 Forbidden) · 오늘 L6와 겹치지 않음 · 두 노드 v1.36.6 + plan 해시 라벨(대기 업그레이드 없음) · 노드 작업 일정은 운영자에게 물었다(회신 내용은 기록 없음) · Dragonfly 기준선 dev · prod pod Running · 재시작 0(노드 joshtech-cache) · 재시작 요인 보류 = 2단계 ~ prod O-6 사후 PASS(아래 8 행) |
  | 1 O-6 사전(전) — `o6-pre` 줄 | `o6-pre dev=FAIL(옛 규칙 — UD-9 적용 전이면 기대한 FAIL · 적용 뒤면 회귀) prod=FAIL(옛 규칙 — …)` — 기대한 FAIL(dev 4줄 · prod 3줄 · pod 사용자 꼬리 = `+@all`) · 다른 결함 0 · Vault v2.1.0 |
  | 2 acl 삭제(`w6-acl-delete.ps1`) — `acl-delete <경로> =` 줄 2개(dev · prod) | 사용자 「진행」 확인 뒤 · `acl-delete kv/dev/dragonfly/acl = OK(모든 버전 · 메타데이터 삭제 — No value found 확인 · 삭제) · 다음 = W-6` · `acl-delete kv/prod/dragonfly/acl = OK(…) · 다음 = W-6` |
  | 3 W-6 — 요약 7행 · 집계 줄 · 판정 줄 · `INFO vault CLI` 줄 · **끝 시각(UTC)** | SKIP 5(live-ok — dev admin · identity-admin · sample-pod · prod admin · identity-admin) · `OK kv/dev/dragonfly/acl v1 — 생성 · 되읽기 해시 일치(users.acl)` · `OK kv/prod/dragonfly/acl v1 — 생성 · 되읽기 해시 일치(users.acl)` · `이 실행이 kv 에 새로 쓴 경로: 2건(생성·검증 완료 2 · …) · 결과 미확인 0 · 건너뜀 5 · 중단 0 · 미실행 0` · `판정: kv 7경로 준비 완료(생성 또는 live-ok · acl = B2 렌더)` · `INFO vault CLI` 줄은 기록 없음 · **끝 시각 2026-11-19T08:13:32Z(17:13:32 KST)** |
  | 4–5 dev — ES STATUS · `refreshTime` · `syncedResourceVersion` · `..data` 시각 | 기다리는 길(force-sync 없음) · `dragonfly-dev-acl` SecretSynced True · REFRESH 2026-11-19T08:15:35Z(17:15:35 KST — 3단계 끝 뒤) · SYNCED_RV `1-c60f6262…`(ES 객체 기준 — 데이터와 무관하게 같다) · `..data -> ..2026_11_19_08_15_45.…`(17:15:45 KST · 08:15:45Z — REFRESH 10초 뒤) |
  | 6–7 dev — `acl-load dev =` 줄 · `o6-post dev=` 줄 | 사용자 「진행」 확인 뒤 · kubectl = Docker Desktop 동봉판(`Application` · `kubectl.exe`) · `acl-load dev = OK(admin ACL LOAD — 마운트 aclfile 을 다시 읽었다 · 모든 연결이 끊겼다)` · `o6-post dev=PASS 7/7` · 17:22:31 KST(08:22:31Z) Dragonfly 두 pod 재시작 0 · 두 ES `lastTransitionTime` 2026-10-22 그대로(삭제 · 재렌더 사이 SecretSyncedError 전이 0) |
  | 8 prod — `o6-pre` 줄 · ES · `..data` · `acl-load prod =` · `o6-post prod=` | `o6-pre dev=PASS(B2) prod=PASS(B2)` · `dragonfly-prod-acl` 데이터가 바뀐 동기화 = 08:13:28Z(17:13:28 KST — W-6 prod 쓰기 직후의 첫 SecretSynced · 3단계 끝 기록보다 4초 앞) · 그 뒤 REFRESH 17:18:28 KST(08:18:28Z)는 데이터 변화 없음 · `..data -> ..2026_11_19_08_13_47.…`(17:13:47 KST · 08:13:47Z — 데이터가 바뀐 동기화 19초 뒤 · 5단계 보정 참조) · 사용자 「진행」 확인 뒤 `acl-load prod = OK(…)` · `o6-post prod=PASS 5/5` → UD-9 B2 두 env 적용 끝 · 재시작 요인 보류 해제 |
  | GP-A 머지(커밋 · 시각) · Job 삭제 시각(8단계 명령) · 다시 만든 Job COMPLETIONS · data-assert 7 id 결과(`acl-list` = NOPERM) | gitops PR #61(head d76a5d980195bf5d0a61e71385de136e83e46d5d — `gh pr update-branch`로 갱신 · CI 17:50:15 KST(08:50:15Z) CLEAN) · 사용자 「머지」 뒤 squash → main `6729cf04f4b05017bdfc6278eeeb307b71c591e7` · 2026-11-19 18:43:44 KST(09:43:44Z) · platform-tests sync Unknown(ComparisonError — 서버 측 diff · 예정된 8단계 Job 삭제로 풀림 — §3 T075 기록 칸 「복구」 행) · Job 삭제 = §4 T075 B 8단계에 예정된 명령 그대로(운영자 · 18:45 KST 무렵(09:45Z 무렵)) → 새 Job 18:45:33 KST(09:45:33Z) 생성 · 18:45:38 KST(09:45:38Z) 끝 · succeeded 1 · `SUMMARY: pass=13 fail=0` — Dragonfly 7 id(`noauth` · **`acl-list` = NOPERM** · `writer-set` · `reader-get` · `reader-set-denied` · `reader-cross-denied` · `noperm`) PASS |

### T076 — tester-m2m 자격 경로(UD-15 · UD-16): 음성 대조 O-10 · Vault 정책 plan/apply · kv 시드 W-7

> **라이브 전(T076 보정 2026-11-20 — 새 절).** 실행 순서 · 창 · tester 디스패치 · 관찰은 §3 T076, 결정 정본은 `specs/003-platform-foundation/design/t076-design.md`(D2 · D3 · D7 · D14), 블록 정본 · 결정 대응 · 하네스 결과 · 남은 위험은 `specs/003-platform-foundation/design/t076-blocks/README.md`다. 이 절의 세 단계는 라이브 창 ①에서 이 순서로만 돈다(§3 T076 ①-2 → ①-5) — **O-10이 PASS가 아니면 2 · 3으로 가지 않는다.**

- **사전**(§4 T075 「사전」 1–4와 같다): 창 D 창 시작 체크리스트(`vault-unseal.md` §0 — `SaveNothing` · 전사 없음 · 클립보드 기록 0 · 모듈 로깅 정책 0 · 실효 상태 0 — 켜져 있으면 블록이 아무것도 묻기 전에 멈춘다)의 마지막 줄(`$env:KUBECONFIG`)은 건너뛴다(관리자 kubeconfig 경로는 블록 README 「실행 꼴」을 따른다 — T075 블록 관례는 `--kubeconfig "$HOME\.kube\joshuatech-admin.yaml"`을 명령에 직접) · 창 C port-forward `18200:8200` · 창 D `Get-ChildItem Env:VAULT_*` 없음 · `~/.vault-token` 없음. 블록은 **파일로만**, 인자 없이 실행한다(`pwsh -NoProfile -File <절대 경로>` · 붙여 넣기 금지 — 새 프로세스 · 남는 인자가 있으면 블록이 외부 호출 0으로 멈춘다). 정지점(가려진 입력 · 타자 단어 — O-10 `probe` · W-7 root 토큰 → `seed` · §3 T076 블록 표 「정지점(입력 순서)」 · T076 보정 2026-11-20 · 리뷰 RO-06)은 블록이 화면에 안내한다 — 출력을 읽은 사람이 입력해야 다음으로 간다.
- **바뀌는 것**(값은 W-7이 tofu 출력에서 옮긴다 · 이 표에 값은 없다):

  | 대상 | 지금(기록) | T076이 할 일 |
  |---|---|---|
  | 정책 `e2e-reader` | `kv/data/platform/authentik/e2e` read 1줄(T044) | + `kv/data/platform/access/tester-m2m` read 1줄(정확한 경로 · 와일드카드 0 · metadata 0) |
  | 정책 `eso-platform` | `kv/data/platform/*` · `kv/metadata/platform/*` read | + `kv/data/platform/access/*` · `kv/metadata/platform/access/*` deny 2줄(「ESO 밖」을 Vault ACL로 강제 — 더 긴 경로가 이긴다 · 나머지 `platform/*` 읽기 그대로) |
  | kv `kv/platform/access/tester-m2m` | 없음(T045 이연 — 비밀번호 관리자 사본만 · §1 T011) | W-7 — 키 정확히 둘 `client_id` · `client_secret`(`-cas=0` · JSON stdin) |

1. **O-10 — 음성 대조(관찰 · 쓰기 0 · §3 ①-2)**: `pwsh -NoProfile -File D:\code\joshuatech_ver2\specs\003-platform-foundation\design\t076-blocks\o10-vault-audience-negative.ps1`. 블록이 관리자 kubeconfig로 audience 없는 agent-view 토큰(`--duration=10m`)을 변수로만 받고, 보내기 전에 무자격 `sys/seal-status`로 `cluster_name` = `vault-cluster-d3b29227`(§3 T044 「git 밖 라이브 상태」)을 확인한 뒤 e2e-reader 로그인(`POST /v1/auth/kubernetes/login`)에 넣는다(정지점 `probe`를 지난 뒤에만). **거부돼야 PASS** — 끝 줄 `o10=PASS 로그인 거부(코드 · errors 첫 줄) …`(VD-T076-1). 로그인이 통과하면(= 에이전트의 8h kubeconfig 토큰이 이미 Vault 자격) 블록이 받은 Vault 토큰을 그 자리에서 revoke하고 `o10=FAIL 로그인 통과(…) … revoke-self <결과> …`를 낸다 → **멈춘다**(2 · 3 진행 안 함 · 사용자 보고). 끝 줄(`o10=` 줄)은 컨트롤러에게 붙인다 — 컨트롤러는 그 줄을 본 뒤에만 2의 plan을 확인한다(`o10=PASS`면 errors 첫 줄이 audience 거부인지도 본다 — §3 T076 ①-2 · T076 보정 2026-11-20 · 리뷰 RO-07).
2. **정책 plan → 컨트롤러 확인 → apply → plan 파일 삭제(§3 ①-3 · ①-4)** — `infra/vault/backend.tf` 머리 절차 · `vault-unseal.md` 「정례 드리프트 확인」과 같은 창 D(root 토큰은 환경 변수로만 — `vault-unseal.md` §0 절대 규칙 1):

   ```powershell
   $env:VAULT_ADDR = 'http://127.0.0.1:18200'
   $env:VAULT_TOKEN = (Read-Host -AsSecureString 'VAULT_TOKEN' | ConvertFrom-SecureString -AsPlainText).TrimEnd("`r", "`n")   # PM에서 붙여넣기
   Set-Clipboard -Value ' '
   $env:AWS_REQUEST_CHECKSUM_CALCULATION = 'when_required'
   tofu -chdir=D:/code/joshuatech_ver2/infra/vault init
   tofu -chdir=D:/code/joshuatech_ver2/infra/vault plan "-out=t076.tfplan"
   ```

   - 기대 요약: `vault_policy.this["e2e-reader"]` · `vault_policy.this["eso-platform"]` **in-place update 2** · `Plan: 0 to add, 2 to change, 0 to destroy.` 요약(리소스 주소 · 개수 — 정책 본문 diff는 비밀이 아니다)을 컨트롤러에게 붙인다. 그 밖의 변경 · add · destroy가 하나라도 있으면 apply하지 않는다(plan 파일 삭제 → 컨트롤러 · 사용자 판정 — destroy는 `.claude/rules/infra.md` 「OpenTofu」).
   - 컨트롤러의 「plan 확인됨(in-place update 2 · 그 밖 0)」 줄 **뒤에만**:

   ```powershell
   tofu -chdir=D:/code/joshuatech_ver2/infra/vault apply t076.tfplan     # 기대: Apply complete! Resources: 0 added, 2 changed, 0 destroyed.
   Remove-Item D:\code\joshuatech_ver2\infra\vault\t076.tfplan            # plan 파일은 인가 지도다 — 로컬에 남기지 않는다(vault-unseal.md §0 절대 규칙 5)
   Remove-Item Env:VAULT_TOKEN, Env:VAULT_ADDR                             # W-7은 VAULT_* 가 없는 창에서 돈다(토큰은 블록이 tofu 다음에 묻는다 — 설계 D2-1)
   ```

   - apply 뒤의 정책 판정은 컨트롤러가 Vault에 로그인해 보지 않는다 — tester 2차의 O-8이 읽기 전에 `sys/capabilities-self`로 본다(VD-T076-9 · 설계 D2-6).
3. **W-7 — kv 시드(변경 · §3 ①-5)**: `pwsh -NoProfile -File D:\code\joshuatech_ver2\specs\003-platform-foundation\design\t076-blocks\w7-seed-tester-m2m.ps1`. 순서(설계 D2-1 · T075 `w2-kv-seed.ps1` 원칙 (a)–(h) 그대로): ① tofu `infra/cloudflare` 출력 `service_tokens`의 `tester-m2m`에서 `client_id` · `client_secret` 둘만 변수로 받아 꼴을 판정한다(id `\A[0-9a-f]{32}\.access\z` · secret `\A[0-9A-Za-z_-]{54}\z` — T075 L4 실측 꼴 · tofu 실행 중 `VAULT_TOKEN` 0) ② Vault 도달(`vault status` — 초기화 · unsealed · `cluster_name` = `vault-cluster-d3b29227` — 리뷰 S-09)을 본 뒤에만 Vault root 토큰을 묻는다(정지점 — 가려진 입력) ③ `kv/platform/access/tester-m2m`의 상태(absent · live · dead)를 판정한다 ④ absent면 정지점 `seed`를 거쳐 `-cas=0`으로 쓴다(JSON stdin · 키 정확히 둘) — live면 저장값과 SHA-256 Ordinal 비교: 같으면 쓰지 않고 건너뛰고 다르면 멈춘다(회전 = T084) · dead(soft-delete · destroy · v0)도 멈춘다 ⑤ 되읽어 `current_version` +1 · 키 집합 · 해시 일치를 판정한다(값 · 해시 출력 0) · 응답 유실이면 재판정한다. 기대 끝 줄(T076 보정 2026-11-20 · 리뷰 C-07 · RO-06): `w7=OK absent→v1`(첫 실행 — 응답 유실 뒤 재판정으로 확인했으면 `w7=OK absent→v1 · 응답 유실 뒤 재판정(…)`) · 재실행이면 `w7=SKIP live-same` · 그 밖은 `w7=STOP <요약 행>`(아래 실패 표). 그다음 창 정리는 끝 줄로 가른다(리뷰 RO-03 · RO2-02): `w7=OK …` · `w7=SKIP live-same`이면 끝 줄의 창 정리 안내(`창 정리(T076 — 런북 bootstrap.md §3 T076 ①-5): …` — 창 C만 닫는다)를 따른다 — 창 A 터널 · 창 D는 유지(§3 T076 ②-3 · ④-1 · ④-3 · ⑤에 쓴다) · `w7=STOP …`이면 창 C를 닫지 않는다(블록도 그 안내 `창 정리(T076 — 런북 bootstrap.md §4 T076 실패 표): …`를 낸다 — 아래 실패 표 조치(재실행 · 버전 이력 · `cluster_name` 조사)에 18200이 필요하다).
- **실패 시**(값 · 해시 · 토큰은 어디에도 나오지 않는다 · 출력 열은 끝 줄 꼴 — `…`는 블록이 채운다 · 정확한 문구는 블록 README · T076 보정 2026-11-20 · 리뷰 C-07 · RO-06 · RO-07 · S-07 · S-09):

  | 출력(끝 줄) | 뜻 | 조치 |
  |---|---|---|
  | `o10=FAIL 로그인 통과(…) … revoke-self <결과> …` | audience 없는 agent-view 토큰이 e2e-reader에 로그인됐다 — 8h kubeconfig 토큰이 Vault 자격이라는 뜻(VD-T076-1 어긋남) | **멈춘다** — 2 · 3으로 가지 않는다. 끝 줄(revoke 결과 포함)을 컨트롤러에게 붙이고 사용자에게 보고(role `e2e-reader`의 audience · bound 설정 조사 — `infra/vault/roles.tf`) |
  | `o10=FAIL 판정 불가(…)` — 보내기 전(첫 해석 가림 · 토큰 발급 · 클레임 · seal-status: Vault 미도달 · sealed · `cluster_name` 다름) | JWT를 보내지 않았다 | 창 C · 관리자 kubeconfig · 터널을 확인한 뒤 재실행 · 첫 해석 가림(`kubectl` · `curl.exe`가 같은 이름의 함수 · 별칭 · 프로필 정의)이면 그 정의를 걷어낸 새 창에서 · `cluster_name`이 다르면 멈추고 보고(다른 Vault다) · 클레임 사유가 `aud 에 vault 가 있다(…) — 음성 대조가 성립하지 않는다`면 다시 돌리지 않고 멈추고 보고(음성 대조 불성립 — 사람 판정 · T076 보정 2026-11-20 · 리뷰 rv2C-01) |
  | `o10=FAIL 판정 불가(로그인 응답 — 코드 <c> · …)` — `<c>` = 5xx · 200(client_token 없음) · 4xx(auth 객체 있음) 등(T076 보정 2026-11-20 · 리뷰 RO2-03 · rv2C-01) | 로그인을 한 번 보냈고 받은 토큰은 0 — 거부(4xx · auth 없음)도 통과(client_token)도 아닌 응답 — VD-T076-1 미판정 | 한 번 다시 돌린다. 같으면 **멈추고** 끝 줄을 컨트롤러 · 사용자에게 넘긴다 — VD-T076-1 판정은 사람 몫이다(몇 번을 다시 돌려도 같다 · 2 · 3으로 가지 않는다) |
  | `o10=FAIL 판정 불가(로그인 응답 — curl exit=… …)`(응답 유실 · 시간 초과) | 로그인이 닿았는지 모른다 — 받은 토큰 0(보낸 것은 10분 토큰) | 다시 돌린다 |
  | `o10=FAIL 판정 불가(인자 <n>개 — …)` · `w7=STOP 인자 <n>개(…) — 미실행(…)`(남는 인자 · 외부 호출 0 — 정확한 글자는 블록 README) | 파일 실행에 인자가 붙었다 — 아무것도 하지 않았다 | 인자 없이 다시 돌린다(모드 · 확인은 정지점에서 고른다) |
  | plan 요약이 기대(in-place 2)와 다름 | drift 또는 다른 변경이 섞였다 | apply하지 않는다 · plan 파일 삭제 · 출력을 컨트롤러에게(`vault-unseal.md` 「정례 드리프트 확인」으로 원인 조사) |
  | apply 오류 | 정책 갱신이 일부만 됐을 수 있다 | 다시 plan(2) → 컨트롤러 확인 → apply. 같은 오류가 반복되면 멈춘다 |
  | `w7=STOP 미실행(자격 꼴 아님 — …)` | tofu 꼴 판정 FAIL — `service_tokens`의 `tester-m2m`이 기대 꼴이 아니다(값 미출력) · Vault 토큰을 묻지 않았다 · 쓰기 0 | 컨트롤러에게 보고(꼴 가정 오류인지 · 실물 회전인지 사람 판정 — T075 O-5a 1차 사고와 같은 갈래) |
  | `w7=STOP 미실행(Vault cluster_name = <값 또는 (없음)> — 기대 vault-cluster-d3b29227 · …)`(root 토큰을 묻기 전 · 쓰기 0 — 정확한 글자는 블록 README) | 창 C 너머가 이 클러스터의 Vault(`vault-cluster-d3b29227`)가 아니다 | **멈추고** 보고 — root 토큰을 넣지 않는다 · 창 C의 kubeconfig · 컨텍스트를 확인한다(리뷰 S-09) |
  | `w7=STOP 미실행(…)`(그 밖 — 판정 전 중단 · 첫 해석 가림 · 정지점에서 중단) · `w7=STOP 쓰기 예정(…)`(판정 뒤 정지점 `seed` 전에 끊김 · T076 보정 2026-11-20 · 리뷰 RO2-03 · rv2C-01) | 쓰기 0 — 원인은 pwsh 오류 글자다(블록이 던진 예외 — 끝 줄 · 창 정리 줄 **아래**에 나온다 · 블록 README §5.0) · `쓰기 예정`은 정지점 `seed` 앞에서 끊긴 것이라 오류 글자가 없을 수 있다(T076 보정 2026-11-21 · 리뷰 r2 V1-04 · V2-01) | 그 오류 글자를 보고 원인을 걷어낸 뒤 재실행(정지점에서 다른 단어를 넣었으면 그대로 다시) |
  | `w7=STOP 중단(live-different: …)` · `w7=STOP 중단(live-mismatch: …)` | kv에 다른 값(또는 다른 키 집합)이 있다 — 쓰기 0 | 덮어쓰지 않는다 · 버전 이력(값 없음)으로 누가 · 언제 썼는지 본 뒤 사용자 판정(회전 = T084) |
  | `w7=STOP 중단(dead — …)`(soft-delete · destroy · current_version=0) | 현재 버전이 지워졌거나 파기됐거나 메타데이터만 있다 — 쓰기 0 | 되살리거나 지우지 않는다 · 버전 이력(값 없음)으로 누가 · 언제 지웠는지 본 뒤 사용자 판정 |
  | `w7=STOP 중단(판정 불가 — …)`(조회 오류 · 응답 해석 실패) | 상태를 판정하지 못했다 — 쓰기 0 | 창 C · 터널을 확인한 뒤 재실행 · 반복되면 컨트롤러에게 보고 |
  | `w7=STOP 중단(쓰기 거부 …)`(CAS 충돌 포함) | 그 사이 다른 값이 쓰였거나 쓰기가 거부됐다 — 덮어쓰지 않았다 | live 다름과 같다 — 버전 이력을 본 뒤 사용자 판정 |
  | `w7=OK absent→v1 · 응답 유실 뒤 재판정(…)` | kv의 새 버전이 이 실행의 값임을 되읽기로 확인했다 — 정상 완료와 같다 | 조치 없음 · 기록 칸에 그 줄을 옮긴다 |
  | `w7=STOP 결과 미확인(…)` · `w7=STOP 기록됨 — …`(되읽기 불일치 · 실패) · `w7=STOP 기록됨 v1 — 되읽기 검증 전(…)`(쓰기 뒤 되읽기 전에 끊김 · T076 보정 2026-11-20 · 리뷰 RO2-03 · rv2C-01) | 쓰기 결과를 확인하지 못했다 | 지우지 말고 재실행(판정이 건너뜀 · 멈춤을 가른다) · 반복되면 컨트롤러에게 보고 |
- **기록 칸**(실행 뒤 컨트롤러가 채운다 — 날짜 · 시각(KST, Z 병기) · 값 · 해시 · 토큰은 적지 않는다):

  | 항목 | 값 |
  |---|---|
  | 사전 — 창 D 체크리스트 · 창 C 수립 시각 · `VAULT_*` 없음 | 2026-11-23 — 창 B · C · D 체크리스트 기대대로(운영자 「다르면 멈춤」 보고 없음) · 창 C port-forward 10:28:05 KST(01:28:05Z — kubectl 시작 시각 · 리스너 `127.0.0.1` · `[::1]` 둘 다 같은 프로세스 — 운영자 화면은 IPv4 한 줄이라 컨트롤러가 `Get-NetTCPConnection`으로 확인) · 창 D `Env:VAULT_*` 없음 · `~/.vault-token` 없음 |
  | 1 O-10 — `cluster_name` 확인 줄 · `o10=` 줄 · 시각 · 컨트롤러가 그 줄을 본 시각 | `OK   Vault seal-status 200 · sealed = false · cluster_name = vault-cluster-d3b29227(http://127.0.0.1:18200 — 창 C)` · `o10=PASS 로그인 거부(코드 403 · invalid audience (aud) claim: audience claim does not match any expected audience) — audience 없는 agent-view 토큰은 e2e-reader 자격이 아니다(VD-T076-1)` · 실행 10:28–10:31 KST(블록은 시각을 내지 않는다) · 컨트롤러 확인 10:31 KST(01:31Z) — errors 첫 줄 = audience 거부 → VD-T076-1 PASS · 그 토큰의 aud = `[https://kubernetes.default.svc.cluster.local, k3s]`(K3s 기본 둘 — vault 없음) |
  | 2 정책 plan — 요약 줄(리소스 주소 · 개수) · 컨트롤러 확인 시각 | `vault_policy.this["e2e-reader"]`(+ `kv/data/platform/access/tester-m2m` read 1줄) · `vault_policy.this["eso-platform"]`(+ `kv/data/platform/access/*` · `kv/metadata/platform/access/*` deny 2줄) in-place · 기존 줄 그대로 · `Plan: 0 to add, 2 to change, 0 to destroy.` · refresh 15 · 그 밖 drift 0 · `policies.tf`와 줄 단위 일치 → 컨트롤러 「plan 확인됨(in-place update 2 · 그 밖 0)」 10:35 KST(01:35Z) |
  | 2 apply — 결과 줄 · 시각 · plan 파일 삭제 · `Env:VAULT_*` 제거 | `Apply complete! Resources: 0 added, 2 changed, 0 destroyed.`(두 정책 각 2 s · 10:3x KST) · plan 파일 삭제(운영자 `Test-Path` False · 컨트롤러 10:42 KST 확인) · `Env:VAULT_TOKEN` · `VAULT_ADDR` 제거(출력 없음) |
  | 3 W-7 — tofu 꼴 판정 줄 · 상태 판정 줄 · 끝 줄(`w7=…`) · 되읽기 판정 · 시각 · 창 정리 안내 줄(닫기 · 유지 어느 꼴인지) · 창 C를 닫은 시각(`w7=STOP …`이면 실패 표 조치 뒤 — §3 T076 ⑤ · T076 보정 2026-11-20 · 리뷰 RO2-02) | `OK   tofu 출력 service_tokens → tester-m2m 의 client_id · client_secret 꼴 확인(값 미출력 · 나머지 토큰은 버렸다)` · `OK   Vault 도달 · 초기화됨 · unsealed · cluster_name = vault-cluster-d3b29227(seal type=ocikms · server 2.0.4)` · `PLAN kv/platform/access/tester-m2m — absent → 생성 예정(키 client_id · client_secret · -cas=0) · 지금 v0` · 정지점 root 토큰 → `seed` · `OK   kv/platform/access/tester-m2m v1 — 생성 · 되읽기 해시 일치(client_id·client_secret)` · 끝 줄 **`w7=OK absent→v1`**(10:4x KST · vault CLI 2.1.0 · tofu 1.12.6) · 창 정리 안내 = 닫기 꼴(`창 정리(T076 — 런북 bootstrap.md §3 T076 ①-5): 창 C port-forward(18200) 종료 …`) · 창 C 닫힘 10:49–11:07 KST 사이(컨트롤러 11:07 KST 확인 — 18200 리스너 0) |
  | 실패 갈래를 썼다면(무엇 · 왜 · 사용자 확인 시각) | 없음 |

### T098 — Grafana Cloud 전송 자격 kv 시드(kv/platform/grafana-cloud 키 7)

> **라이브 전(T098 보정 2026-12-16 — 새 절 · 같은 날 리뷰 보정: 「머지 조건」 · 값 대조 = W 재실행 · CAS 거부도 재판정 · `cas-rejected(own-values)`).** 블록 정본 · 끝 줄 글자 · 하네스 결과 · 라이브에서만 확인되는 것은 `specs/003-platform-foundation/design/t098-blocks/README.md`다. 키 계약은 [data-model §8](../../specs/003-platform-foundation/data-model.md) `kv/platform/grafana-cloud` 행(T098 보정 2026-12-14 — 키 일곱), 회전은 [secret-rotation.md](secret-rotation.md)다. 이 절은 창 · 차례 · 실패 표 · 기록 칸이다.

**목적**: gitops G-PR1(ExternalSecret `monitoring/grafana-cloud-credentials` — store `vault-platform` · `data` 7항목 · Alloy가 읽는다)이 처음부터 `SecretSynced`가 되도록, **G-PR1 머지 전에** 운영자가 Vault KV v2 `kv/platform/grafana-cloud`(마운트 `kv`)에 키 일곱(`metrics_url` · `metrics_username` · `logs_url` · `logs_username` · `traces_url` · `traces_username` · `token`)을 한 번 넣는다. 값은 운영자의 비밀번호 관리자에만 있고 저장소 · 이 문서 · 대화에는 없다. 하위 경로 `kv/platform/grafana-cloud/iac` · `alerting`은 T099 몫이다(이 절의 블록은 판정하지 않고 R이 있는지만 정보 줄로 낸다).

- **언제**: G-PR1 **머지 전**. 머지가 먼저 되면 ExternalSecret이 kv 없음으로 `SecretSyncedError`가 된다 — 그때도 이 절의 차례로 시드한 뒤 컨트롤러가 ES 재동기화를 본다.
- **머지 조건**(T098 보정 2026-12-16 · 리뷰 — R은 값 · 해시를 보지 않아 R 끝 줄 하나로는 저장 값이 비밀번호 관리자 값과 같은지 모른다 · 그 대조는 W만 한다): 컨트롤러는 ② W 끝 줄 `w1gc=PASS kv/platform/grafana-cloud v1 keys=7 readback=match`(끝에 ` (response-lost — readback)`가 붙어도 같다) 또는 `w1gc=SKIP present-same(version=<n>)` **와** ③ R 끝 줄 `r1gc=present(…, version=<같은 n>)`(PASS면 n = 1)을 함께 받기 전에는 G-PR1 머지 명령을 주지 않는다. 쓰기 뒤 STOP(`cas-rejected` · `race` · `unconfirmed` · `readback-*` — 실패 표)이 있었던 세션은 사용자 판정 뒤에만 머지한다(`cas-rejected(own-values)`는 실패 표의 W 재실행 → SKIP이 그 판정을 대신한다).
- **사전**(블록 밖):
  1. 창 D마다 `vault-unseal.md` §0 「창 시작 체크리스트」(`SaveNothing` · 전사 없음 · 정책 키 · 모듈 로깅 실효 상태 0 · 클립보드 기록 0)를 한다 — 마지막 줄(`$env:KUBECONFIG`)은 건너뛴다(창 D는 kubectl을 쓰지 않는다). 설정 → 시스템 → 클립보드의 「여러 기기 간 동기화」가 꺼져 있는지 사람 눈으로 본다(블록은 동기화 값 이름을 확인하지 못해 `INFO clipboard-sync=unverified(…)`로 진행한다 — 블록 README §5).
  2. 창 D: `Get-ChildItem Env: | Where-Object { $_.Name -like 'VAULT_*' } | Select-Object Name` 결과 없음(`VAULT_ADDR=http://127.0.0.1:18200` 하나만 허용 — 그 밖이면 블록이 멈춘다) · `Test-Path "$env:USERPROFILE\.vault-token"` = `False` · `(Get-Command vault).Source`가 `\vault.exe`로 끝나는지 사람 눈으로 본다(이 쌍의 가드는 종류 Application만 보아 PATH 앞쪽의 `vault.cmd` · `vault.bat`도 통과시킨다 — 블록 README §7 알려진 한계 · T099 쌍은 블록이 확인한다 · 컨트롤러 보정 2026-12-17 · 리뷰 low).
  3. 비밀번호 관리자: root 토큰 항목(시드는 root — T044 D4 · revoke는 T084 뒤) · Grafana Cloud 값 일곱(2026-12-16 확인 — Access Policy 토큰은 `glc_` 접두 · 정책 realm 스택 하나 · scope `metrics:write` · `logs:write` · `traces:write`). `logs_url`은 포털이 호스트만 보여 주므로 비밀번호 관리자 항목에 경로 `/loki/api/v1/push`를 붙여 둔다 · `traces_url`은 `…/otlp`로 끝난다(`/v1/traces`는 붙이지 않는다 — exporter가 붙인다). `glsa_` 토큰(서비스 계정 — T099 Admin)은 이 경로에 넣지 않는다 — 블록이 멈춘다.
- **창**(`vault-unseal.md` §0 창 표기):

  | 창 | 무엇 | 언제 | 명령 · 확인 |
  |---|---|---|---|
  | A | cloudflared 터널(관리자 경로) | 세션 처음 → 끝 | `cloudflared access tcp --hostname k8s.joshuatech.dev --url 127.0.0.1:6443` |
  | C | Vault port-forward(관리자 kubeconfig) | ① R → ② W → ③ R이 끝날 때까지 | `$kc = "$env:USERPROFILE\.kube\joshuatech-admin.yaml"` · `kubectl --kubeconfig $kc -n vault port-forward svc/vault 18200:8200`(`127.0.0.1` · IPv6 루프백 두 줄) |
  | D | 블록 실행(비밀 취급) | **블록마다 새 창**(블록이 끝나면 닫는다 — 변수 · env가 그 프로세스와 함께 사라진다) | 위 「사전」 1 · 2 → `pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t098-blocks\<파일>'` — **절대 경로 파일 실행만** · 인자 0 · **블록을 붙여 넣지 않는다**(`<모노레포 절대 경로>` = 블록이 커밋된 체크아웃 — 상대 꼴은 창이 선 checkout · worktree의 블록을 돌린다) |

- **차례**(정지점은 블록이 화면에 안내한다 — 가려진 입력 · 타자 단어 · 출력을 읽은 사람이 입력해야 다음으로 간다):

  | 단계 | 블록 · 정지점 | 기대 끝 줄 | 다음 |
  |---|---|---|---|
  | ① 시드 전 판정 | R `r1-gc-kv-judge.ps1` — root 토큰(보안 입력) | `r1gc=absent`(끝 줄 두 줄 위 정보 줄 `INFO kv/platform/grafana-cloud/ 아래(…): iac=<있음\|없음> · alerting=<있음\|없음> · 그 밖 <n>개`) | absent → ② · `r1gc=present(…, version=<n>)` → ②를 그대로 돌려 값을 대조한다(T098 보정 2026-12-16 · 리뷰 — present면 쓰기 0 · `seed` 정지점 없음: `w1gc=SKIP present-same(version=<n>)`이면 ③ · `STOP present-different`면 실패 표 · 다시 시드하지 않는다) · STOP · WAIT → 실패 표 |
  | ② 시드 | W `w1-gc-kv-seed.ps1` — 값 일곱(보안 입력 · `metrics_url` → `metrics_username` → `logs_url` → `logs_username` → `traces_url` → `traces_username` → `token` 차례로 — 프롬프트가 키 이름을 말한다) → root 토큰(보안 입력) → `seed`(absent일 때만 · 가려진다 · 대소문자 구분) | `w1gc=PASS kv/platform/grafana-cloud v1 keys=7 readback=match`(응답 유실 뒤 되읽기로 확인했으면 끝에 ` (response-lost — readback)` — 정상 완료와 같다) · ①이 present였으면 `w1gc=SKIP present-same(version=<n>)`(쓰기 0) | ③ |
  | ③ 시드 뒤 판정 | R(① 과 같은 명령 · 새 창 D) — root 토큰 | `r1gc=present(keys=logs_url,logs_username,metrics_url,metrics_username,token,traces_url,traces_username, version=<n>)`(② PASS면 n = 1 · SKIP이면 그 줄의 n) | 끝 줄 셋을 컨트롤러에게 붙인다 → 컨트롤러가 「머지 조건」으로 G-PR1 머지 판단 · 창 C 종료(Ctrl+C) · 세션 끝 정리 |

  - W는 값을 붙여 넣을 때마다 클립보드를 비운다 — 칸마다 비밀번호 관리자에서 새로 복사한다. 각 칸은 넣는 즉시 판정한다: 빈 입력 · Vault 토큰(`hvs.`) · 서비스 계정 토큰(`glsa_`) · 공백 · ASCII 밖 글자 · 꼴(URL 호스트 · 경로 · 숫자) · 앞 칸과 같은 값이면 **그 칸에서 멈추고 Vault에 아무것도 보내지 않는다**(Vault 호출 0 · 쓰기 0 — `OK   값 7 — …` 줄이 나와야 Vault로 간다). root 토큰은 Vault 도달 · `cluster_name` = `vault-cluster-d3b29227`(이 클러스터의 Vault)을 본 뒤에만 묻는다.
  - 값 · 해시 · 토큰은 어디에도 나오지 않는다(화면 · 파일 · argv · 클립보드). 끝 줄 · `OK` · `STOP` 줄에는 키 이름 · 판 · 분류만 있다 — 그 줄을 그대로 컨트롤러에게 붙인다.
- **실패 시**(값 · 해시 · 토큰은 어디에도 붙이지 않는다 · `<…>` = 끝 줄 접두 `r1gc=` 또는 `w1gc=` · 정확한 글자는 블록 README §4):

  | 끝 줄 | 뜻 | 조치 |
  |---|---|---|
  | `<…>STOP pwsh-version` · `module-logging` · `args(<n>)` · `vault-token-file` · `vault-env` · `vault-cli-missing` · `vault-cli-not-application` | 창 · 도구 전제가 어긋남(아무것도 묻지 않았다 · Vault 호출 0) | 그 전제를 고친 새 창 D에서 다시. `args(<n>)`이면 실행 줄에 붙은 인자를 뺀다 — 인자에 값을 넣었다면 그 창을 닫고 사용자에게 보고 |
  | `<…>STOP clipboard-history-on` · `clipboard-sync-on` | 클립보드 기록 · 기기 간 동기화 켜짐(값 · root 토큰은 묻지 않았다) | 설정 → 시스템 → 클립보드에서 끈 뒤 새 창에서 다시. **이미 root 토큰이나 Grafana 값(특히 `token`)을 복사했다면 Win+V 기록 모두 지우기 · 동기화가 켜져 있었다면 노출 가능 — 사용자에게 보고**(root 회전은 사용자 판단 · `token` 회전은 [secret-rotation.md](secret-rotation.md)) |
  | `<…>STOP clipboard-unreadable` | 클립보드 설정 판독 불가 | 창 D 체크리스트로 기록 · 동기화가 꺼져 있는지 사람이 보고 원인을 고친 뒤 다시 |
  | `w1gc=STOP input-empty(<키>)` · `charset(<키>)` · `shape(<키>)` · `duplicate(<앞 키>,<키>)` | 그 칸의 값이 비었거나 공백 · 보이지 않는 글자 · 꼴이 틀렸거나 앞 칸과 같다(칸을 밀려 붙였다 · 같은 클립보드를 두 번 · 포털 값에 경로를 맞추지 않았다) — Vault 호출 0 · 쓰기 0 | 비밀번호 관리자 항목을 고친 뒤 새 창에서 처음부터(값은 대화에 붙이지 않는다). 실제 값의 꼴이 블록 가정과 다른 것 같으면 **멈추고** 끝 줄만 컨트롤러에게(블록 꼴 보정 — 블록 README §7) |
  | `w1gc=STOP vault-token-pasted(<키>)` · `sa-token(<키>)` | 그 칸에 Vault 토큰(`hvs.`) · Grafana 서비스 계정 토큰(`glsa_` — T099 Admin 등)을 붙였다 — Vault 호출 0 · 쓰기 0 | 비밀번호 관리자 항목을 확인하고 새 창에서 처음부터. 클립보드 기록이 꺼져 있었는지 다시 본다(켜져 있었다면 위 클립보드 줄과 같이 보고) |
  | `<…>WAIT vault-unreachable` | Vault에 닿지 않음(5 s 뒤 1회 뒤 · W는 값 일곱 뒤 — 쓰기 0) | 창 C port-forward · 창 A 터널 확인 → 새 창에서 다시 |
  | `<…>STOP vault-uninitialized` · `vault-sealed` · `vault-status` | Vault 상태 이상(root 토큰은 묻지 않았다) | `vault-unseal.md` §1 · §2 — 멈추고 보고 |
  | `<…>STOP vault-identity` | 창 C 너머가 이 클러스터의 Vault(`cluster_name` = `vault-cluster-d3b29227`)가 아니다(root 토큰을 묻기 전 · 쓰기 0 — 블록이 받은 `cluster_name`을 STOP 줄에 낸다) | **멈추고** 보고 — root 토큰을 넣지 않는다 · 창 C의 kubeconfig · 컨텍스트를 확인한다 |
  | `<…>STOP input-empty(root-token)` · `token-form` · `token-lookup` · `token-not-root` | root 토큰 입력이 비었거나 다른 항목(Grafana 값 포함 — `token-form`이면 Vault로 보내지 않았다) · root 아님 | 비밀번호 관리자의 root 토큰 항목을 확인하고 다시 · 거듭되면 보고 |
  | `<…>STOP read-error(metadata)` · `read-error(kv-get)` | 상태를 읽지 못했다(재시도하지 않는다 · 쓰기 0) | 창 C · 터널 확인 뒤 R부터 다시 · 거듭되면 보고 |
  | `<…>STOP dead(version=<n>)` · `present-unexpected` | 경로가 지워졌거나 파기됐거나 키 셋 · 값 꼴이 일곱 문자열이 아니다(쓰기 0) | **덮어쓰지 않는다 · 되살리거나 지우지 않는다** — 버전 이력(값 없음)으로 누가 · 언제 썼는지 본 뒤 사용자 판정 |
  | `w1gc=SKIP present-same(version=<n>)` | 이미 같은 값 일곱이 있다(쓰기 0 — 다시 돌린 것 · ① present 뒤의 값 대조) | 정상 — ③ R로 같은 판을 확인한다(「머지 조건」) |
  | `w1gc=STOP present-different` | 이미 다른 값이 있다(다른 키 이름만 STOP 줄에 — 쓰기 0) | **G-PR1 머지 금지**(사용자 판정 전) · **덮어쓰지 않는다** — 바꾸려는 것이면 회전 절차([secret-rotation.md](secret-rotation.md) — `kv patch "-cas=<n>"`)로 · 아니면 비밀번호 관리자 항목 확인 · 사용자 판정 |
  | `w1gc=STOP aborted(seed)` | 정지점에서 `seed`가 아닌 입력(쓰기 0) | 다시 돌리면 된다 |
  | `w1gc=STOP cas-rejected(own-values)` | put이 CAS로 거부됐지만 재판정 · 되읽기로 v1 = 이 실행의 값이다(키 일곱 · 값마다 해시 일치 — 기록된 첫 요청의 응답이 끊긴 뒤 같은 요청이 다시 가서 CAS에 걸린 꼴 · 덮어쓰기 0 · T098 보정 2026-12-16 · 리뷰) | 새 창 D에서 ② W를 다시 돌린다 → `w1gc=SKIP present-same(version=1)`이면 ③ R → 「머지 조건」 · 다른 끝 줄이면 **멈추고** 보고 |
  | `w1gc=STOP cas-rejected` · `race` · `unconfirmed` | 판정과 쓰기 사이에 다른 기록자(CAS 거부 · 응답 유실 뒤 v1 값이 이 실행과 다름) 또는 기록 여부 · 주인 확인 불가(덮어쓰기 0 · 다시 쓰기 0) | **G-PR1 머지 금지** · **지우지 않는다** · 사용자에게 보고(다른 기록자 = 보안 사건 후보). 저장 값과 비밀번호 관리자 값의 대조는 새 창 D에서 ② W를 다시 돌려서 한다(present면 쓰기 0 — `SKIP present-same(version=<n>)`이면 같은 값 · `STOP present-different`면 다른 값 → 회전 절차 또는 사용자 판정 · T098 보정 2026-12-16 · 리뷰). ③ R은 판 · 키만 보고 같은 값인지 모른다 · `vault kv get`으로 값을 화면에 내지 않는다 |
  | `w1gc=FAIL put-rejected(not-written)` | put이 거부됐고(CAS 거부 아님) 재판정에서 경로가 없다 = 쓰지 않았다 | 원인(권한 · 연결)을 확인한 뒤 ② 다시 |
  | `w1gc=STOP readback-unread` · `readback(keys)` · `readback(hash)` · `readback(version)` | 쓴 뒤 되읽기가 실패했거나 어긋남(지우지 않았다 · 다시 쓰지 않았다) | **G-PR1 머지 금지** · **지우지 않는다** — 값 대조는 위 줄처럼 새 창 D의 ② W 재실행(present면 쓰기 0) · 판 · 키는 ③ R · `vault kv get`으로 값을 화면에 내지 않는다 · 사용자 판정(T098 보정 2026-12-16 · 리뷰) |
  | `<…>STOP error(<단계>)` | 예상 밖 예외(오류 글자는 끝 줄 **아래** — 블록은 catch 없이 `finally`가 끝 줄을 먼저 낸다) | 멈추고 끝 줄 · 오류 첫 줄과 함께 보고(오류 글자에 값이 없는지 붙이기 전에 본다) |

- **세션 끝 정리**(운영자 — `.claude/rules/infra.md` 「`jt-ops` key rules」 · `vault-unseal.md` §0 창 종료 체크리스트): 창 D는 블록마다 닫았다. 창 C를 Ctrl+C로 닫는다.

  ```powershell
  Set-Clipboard -Value $null                       # 블록을 창 닫기로 끝냈을 수 있다 — 비운 뒤 Win+V 로 기록이 비었는지 본다
  Test-Path "$env:USERPROFILE\.vault-token"         # False
  Remove-Item Env:VAULT_TOKEN, Env:VAULT_ADDR -ErrorAction SilentlyContinue
  # 창 A 터널 리스너 종료 뒤 캐시 토큰 삭제
  Get-Process cloudflared -ErrorAction SilentlyContinue | Select-Object Id, StartTime   # 0줄 — 남았으면 그 창에서 Ctrl+C 또는 Stop-Process -Id <Id>
  Remove-Item "$env:USERPROFILE\.cloudflared\*-token*" -ErrorAction SilentlyContinue
  ```

- **기록 칸**(실행 뒤 컨트롤러가 채운다 — 날짜 · 시각(KST, Z 병기) · 끝 줄만 · 값 · 해시 · 토큰은 적지 않는다):

  | 항목 | 값 |
  |---|---|
  | 사전 — 창 D 체크리스트 · 창 C 수립 시각 · `VAULT_*` 없음 · 클립보드 동기화 꺼짐(사람 눈) | 2026-12-16 · 창 D = 블록마다 새 창 · 사용자가 체크리스트 기대값을 본 뒤 진행(붙여 준 출력: ① · ③ 해시 줄 = 커밋 `ed95d0c` 판 · ②는 실행 줄부터 — 컨트롤러 사후 확인: 디스크 blob = HEAD blob · 실행 전 수정 시각 · 작업 트리 깨끗) · 창 C 수립 **19:41 KST(10:41Z)**(Forwarding 두 줄 `127.0.0.1:18200` · `[::1]:18200`) · `VAULT_*` 없음 · 클립보드: 블록 `INFO clipboard-history=off` · `INFO clipboard-sync=unverified(…)` → 사람 눈 = 같은 날 T096 회차 1의 사용자 확인(기기 간 동기화 꺼짐) |
  | ① R — `INFO vault CLI` 줄(종류 · 경로) · `OK   Vault 도달 …` 줄 · 하위 정보 줄 · 끝 줄 · 시각 | **19:57 KST(10:57Z)** · `INFO vault CLI: Vault v2.1.0 (cb6a54f…), built 2026-08-31 · Application ~\AppData\Local\Microsoft\WinGet\Links\vault.exe` · `OK   Vault 도달 · 초기화됨 · unsealed · cluster_name = vault-cluster-d3b29227(seal type=ocikms · server 2.0.4)` · `OK   토큰 정책에 root 포함` · `JUDGE kv/platform/grafana-cloud — absent(경로 없음)` · 하위 정보 줄 `판독 불가(exit=2 — 판정은 그대로)`(정보 줄만 — 블록 README §7 「라이브 결과」) · 끝 줄 `r1gc=absent` |
  | ② W — `OK   값 7 …` 줄 · `PLAN …` 줄(absent일 때) · 끝 줄(`w1gc=…` — PASS 또는 SKIP present-same) · 시각 | **20:10 KST(11:10Z)** · 칸마다 `OK   <키> — 꼴 확인(값 미출력)` 일곱 → `OK   값 7 — 꼴 · 서로 다름 확인(값 미출력 · 여기까지 Vault 호출 0)` · ①과 같은 vault CLI · 신원 · root 줄 · `PLAN kv/platform/grafana-cloud — absent → 생성 예정(-cas=0 · JSON stdin · 키 일곱 …)` → `seed` → `OK   kv/platform/grafana-cloud v1 — 키 일곱 정확 · 값마다 SHA-256 일치(값 · 해시 미출력)` · 끝 줄 `w1gc=PASS kv/platform/grafana-cloud v1 keys=7 readback=match` |
  | ③ R — 끝 줄(`r1gc=present(…, version=<n>)` — ②와 같은 n) · 시각 · 컨트롤러가 「머지 조건」 판단에 쓴 끝 줄 둘(② · ③)과 시각 | **20:14 KST(11:14Z)** · `JUDGE kv/platform/grafana-cloud — live v1 · 키 일곱 정확(값 · 해시 미출력)` · 하위 정보 줄 ①과 같음 · 끝 줄 `r1gc=present(keys=logs_url,logs_username,metrics_url,metrics_username,token,traces_url,traces_username, version=1)` · **「머지 조건」 충족**(컨트롤러 판단 20:14 KST): ② `w1gc=PASS kv/platform/grafana-cloud v1 keys=7 readback=match`(20:10) + ③ `version=1`(20:14) — 같은 판 v1 · 쓰기 뒤 STOP 0 |
  | 실패 갈래를 썼다면(끝 줄 · 무엇 · 왜 · 사용자 확인 시각) | 없음(STOP · WAIT · FAIL 0 — ① absent → ② PASS → ③ present v1) |
  | 세션 끝 정리(컨트롤러 추가 행 — 2026-12-16) | **20:16 KST(11:16Z)** · 창 D · C(port-forward) · A(터널)를 닫은 뒤 판정(읽기만): `.vault-token` False · `VAULT_*` 없음 · `cloudflared` · `kubectl` 프로세스 0 · 캐시 토큰 파일 5 → 지우기(따로 친 블록): 클립보드 비움 · `*-token*` 삭제 → 0 |

### T099 — Grafana IaC 자격 kv 시드(kv/platform/grafana-cloud/iac · alerting)

> **라이브 전(T099 보정 2026-12-16 — 새 절).** 블록 정본 · 끝 줄 글자 · 하네스 결과 · 라이브에서만 확인되는 것은 [`specs/003-platform-foundation/design/t099-blocks/README.md`](../../specs/003-platform-foundation/design/t099-blocks/README.md)다. 키 계약은 [data-model §8](../../specs/003-platform-foundation/data-model.md) `kv/platform/grafana-cloud/iac` · `alerting` 행(T099 보정 2026-12-11 — 경로마다 키 하나 · 「ESO 밖」), 회전은 [secret-rotation.md](secret-rotation.md)다. 이 절은 선행 조건 · 창 · 차례 · apply 조건 · 실패 표 · 기록 칸이다.

**목적**: `infra/grafana` 첫 apply 전에 운영자가 Vault KV v2(마운트 `kv`)에 Grafana 스택 서비스 계정 토큰(역할 Admin — `kv/platform/grafana-cloud/iac` 키 `token`)과 contact point의 Discord webhook(`kv/platform/grafana-cloud/alerting` 키 `discord_webhook_url`)을 한 번 넣는다. 두 경로는 「ESO 밖」이다 — `infra/grafana` OpenTofu만 읽는다(`token` = ephemeral 읽기 · `discord_webhook_url` = data 소스). 값은 운영자의 비밀번호 관리자에만 있고 저장소 · 이 문서 · 대화에는 없다. 옆 경로 `kv/platform/grafana-cloud`(T098 · ESO · Alloy)는 이 절의 블록이 읽지도 쓰지도 않는다.

- **언제**: `infra/grafana` 첫 apply([그 README 「운영자 절차」](../../infra/grafana/README.md#운영자-절차plan--apply--에이전트는-실행하지-않는다)) **전**. 두 경로가 없으면 plan이 Vault 읽기에서 멈춘다.
- **선행 조건 — deny 먼저**: `infra/vault` eso-platform의 `kv/data/platform/grafana-cloud/*` · `kv/metadata/platform/grafana-cloud/*` `["deny"]` 두 줄을 plan(기대 `vault_policy.this["eso-platform"]` 1건 update in-place · 0 to add · 0 to destroy — 그 밖이면 멈추고 보고) → 검토 → apply하고 정책을 되읽는다. 조건은 [infra/grafana/README.md 「운영자 준비물」 3](../../infra/grafana/README.md#운영자-준비물apply-전), 붙여 넣는 운영자 블록(V1 창 시작 · Vault 신원 확인 → V2 root 토큰 · init · plan → 정지점(개수 줄 · 주소 줄 → 컨트롤러 「plan 확인됨」) → V3 apply → V4 `vault policy read eso-platform` 되읽기 → V5 확인 plan → V6 창 종료)은 [그 README 「Vault deny 선행 블록」](../../infra/grafana/README.md#vault-deny-선행-블록운영자-준비물-3--infravault-plan--apply--에이전트는-실행하지-않는다)이다(여기에 옮겨 적지 않는다 · T099 보정 2026-12-24). 블록 R · W도 경로 · 값을 보기 전에 같은 정책(`sys/policies/acl/eso-platform`)을 다시 읽어 두 줄을 확인한다 — 없거나 바뀌었으면 `STOP deny-missing`(값을 묻지 않는다 · 쓰기 0). 이어서 ESO 토큰에도 붙는 내장 `default` 정책(`sys/policies/acl/default`)을 읽어 `grafana-cloud`(대소문자 무시) · 역슬래시 · `kv` 경로 템플릿(`{{`)이 든 줄이 없는지 본다 — 있으면 `STOP default-policy`(`default`의 정확 경로 규칙은 eso-platform의 glob deny를 이긴다 · T099 보정 2026-12-17). deny 없이 값을 쓰면 ExternalSecret 하나로 Admin 토큰 · webhook이 K8s Secret이 될 수 있다(store `vault-platform`은 플랫폼 ns 12곳에 열려 있다).
- **apply 조건**(T099 보정 2026-12-16 — R은 값 · 해시를 보지 않아 R 끝 줄 하나로는 저장 값이 비밀번호 관리자 값과 같은지 모른다 · 그 대조는 W만 한다): 컨트롤러는 ② W 끝 줄 `w1gx=PASS iac=<칸> alerting=<칸> readback=match`(칸 = `seeded(v1)` · `seeded(v1, response-lost)` · `present-same(version=<n>)`) 또는 `w1gx=SKIP iac=present-same(version=<n>) alerting=present-same(version=<m>)` **와** ③ R 끝 줄 `r1gx=iac=present(keys=token, version=<n>) alerting=present(keys=discord_webhook_url, version=<m>)`(② 칸이 `seeded(…)`이면 그 경로 판 = 1 · `present-same(version=<n>)`이면 그 n)을 함께 받기 전에는 `infra/grafana` 첫 apply를 진행시키지 않는다. 쓰기 뒤 STOP(`cas-rejected` · `race` · `unconfirmed` · `readback-*` 칸)이 있었던 세션은 사용자 판정 뒤에만 진행한다(`cas-rejected(own-values)`는 실패 표의 W 재실행 → 그 경로 `present-same(version=1)`이 그 판정을 대신한다). 첫 apply의 다른 선행(알림 정책 사전 확인)은 infra/grafana README 「운영자 절차」 그대로다. 런북 앵커의 main 병합은 첫 apply의 선행이 아니다(T099 보정 2026-12-24 — 사용자 결정 UD-1 = A · 이전 「다른 선행(런북 앵커 main · …)」): 모노레포 PR #2가 main에 병합될 때까지 알림 링크 13개 404를 받아들이고(그동안 런북은 저장소 작업 브랜치에서 연다), 병합 뒤 그 README의 런북 링크 판정 블록(읽기 전용 · 정보용)으로 확인한다.
- **사전**(블록 밖):
  1. 창 D마다 `vault-unseal.md` §0 「창 시작 체크리스트」(`SaveNothing` · 전사 없음 · 정책 키 · 모듈 로깅 실효 상태 0 · 클립보드 기록 0)를 한다 — 마지막 줄(`$env:KUBECONFIG`)은 건너뛴다(창 D는 kubectl을 쓰지 않는다). 설정 → 시스템 → 클립보드의 「여러 기기 간 동기화」가 꺼져 있는지 사람 눈으로 본다(블록은 동기화 값 이름을 확인하지 못해 `INFO clipboard-sync=unverified(…)`로 진행한다 — 블록 README §5).
  2. 창 D: `Get-ChildItem Env: | Where-Object { $_.Name -like 'VAULT_*' } | Select-Object Name` 결과 없음(`VAULT_ADDR=http://127.0.0.1:18200` 하나만 허용 — 그 밖이면 블록이 멈춘다) · `Test-Path "$env:USERPROFILE\.vault-token"` = `False`.
  3. 비밀번호 관리자: root 토큰 항목(시드는 root — T044 D4 · revoke는 T084 뒤) · Grafana 스택 서비스 계정(역할 Admin — infra/grafana README 「운영자 준비물」 1 · Viewer 계정 `joshuatech-grafana-viewer`와 다른 계정)의 토큰 — `glsa_` 접두 · Discord 채널 webhook URL(「운영자 준비물」 2 — `https://discord.com/api/webhooks/<id>/<token>` 꼴 · 쿼리 · 끝 `/` 없이 · `discordapp.com` · `ptb.` · `canary.` 호스트가 아닌 것). `glc_` 토큰(Access Policy — T098 Alloy)과 Vault 토큰(`hvs.`)은 이 두 경로에 넣지 않는다 — 블록이 멈춘다.
- **창**(`vault-unseal.md` §0 창 표기):

  | 창 | 무엇 | 언제 | 명령 · 확인 |
  |---|---|---|---|
  | A | cloudflared 터널(관리자 경로) | 세션 처음 → 끝 | `cloudflared access tcp --hostname k8s.joshuatech.dev --url 127.0.0.1:6443` |
  | C | Vault port-forward(관리자 kubeconfig) | ① R → ② W → ③ R이 끝날 때까지 | `$kc = "$env:USERPROFILE\.kube\joshuatech-admin.yaml"` · `kubectl --kubeconfig $kc -n vault port-forward svc/vault 18200:8200`(`127.0.0.1` · IPv6 루프백 두 줄) |
  | D | 블록 실행(비밀 취급) | **블록마다 새 창**(블록이 끝나면 닫는다 — 변수 · env가 그 프로세스와 함께 사라진다) | 위 「사전」 1 · 2 → `pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t099-blocks\<파일>'` — **절대 경로 파일 실행만** · 인자 0 · **블록을 붙여 넣지 않는다**(`<모노레포 절대 경로>` = 블록이 커밋된 체크아웃 — 상대 꼴은 창이 선 checkout · worktree의 블록을 돌린다) |

- **차례**(정지점은 블록이 화면에 안내한다 — 가려진 입력 · 타자 단어 · 출력을 읽은 사람이 입력해야 다음으로 간다):

  | 단계 | 블록 · 정지점 | 기대 끝 줄 | 다음 |
  |---|---|---|---|
  | ① 시드 전 판정 | R `r1-gx-kv-judge.ps1` — root 토큰(보안 입력) | `r1gx=iac=absent alerting=absent`(그 위에 `OK   deny 확인 — eso-platform: …` 줄 · `OK   default 정책 확인 — …` 줄 · `JUDGE …` 두 줄) | 두 칸이 `absent` · `present(…)`면 ②(present 칸은 W가 값을 대조한다 — 그 경로 쓰기 0) · `r1gx=STOP deny-missing`이면 선행 조건부터 · 그 밖 STOP · WAIT → 실패 표 |
  | ② 시드 | W `w1-gx-kv-seed.ps1` — root 토큰(보안 입력) → 값 둘(`token` → `discord_webhook_url` — 보안 입력 · deny 확인과 경로 판정 뒤에만 묻는다 · 프롬프트가 키 이름 · 무엇 · 경로를 말한다: `token` = **Grafana 스택 서비스 계정 토큰(역할 Admin · `glsa_`로 시작 — Viewer 계정 `joshuatech-grafana-viewer`의 토큰이 아니다 · Vault root 토큰이 아니다)** → `kv/platform/grafana-cloud/iac` · `discord_webhook_url` = **Discord 채널 webhook URL** → `kv/platform/grafana-cloud/alerting` — T099 보정 2026-12-17. **`token`을 복사하기 전에 비밀번호 관리자 항목 이름으로 Admin 서비스 계정의 토큰인지 확인한다**(Viewer 계정 토큰도 `glsa_`로 시작해 꼴 판정은 둘을 가르지 못한다)) → `seed`(absent 경로가 있을 때만 · 가려진다 · 대소문자 구분) | `w1gx=PASS iac=seeded(v1) alerting=seeded(v1) readback=match`(응답 유실 뒤 되읽기로 확인했으면 그 칸이 `seeded(v1, response-lost)` — 정상 완료와 같다) · ①에 present 칸이 있었으면 그 칸이 `present-same(version=<n>)` · 두 칸 모두 present면 `w1gx=SKIP iac=present-same(version=<n>) alerting=present-same(version=<m>)`(쓰기 0 · `seed` 정지점 없음) | ③ |
  | ③ 시드 뒤 판정 | R(①과 같은 명령 · 새 창 D) — root 토큰 | `r1gx=iac=present(keys=token, version=<n>) alerting=present(keys=discord_webhook_url, version=<m>)`(② 칸이 `seeded(…)`이면 1 · `present-same(version=<n>)`이면 그 n) | 끝 줄 셋을 컨트롤러에게 붙인다 → 컨트롤러가 「apply 조건」으로 `infra/grafana` 첫 apply 판단 · 창 C 종료(Ctrl+C) · 세션 끝 정리 |

  - W는 값을 붙여 넣을 때마다 클립보드를 비운다 — 칸마다 비밀번호 관리자에서 새로 복사한다. 각 칸은 넣는 즉시 판정한다: 빈 입력 · Vault 토큰(`hvs.`) · Access Policy 토큰(`glc_`) · 공백 · ASCII 밖 글자 · 앞 칸과 같은 값 · 꼴(`glsa_` 서비스 계정 토큰 · `https://discord.com/api/webhooks/…`)이 어긋나면 **그 칸에서 멈추고 아무것도 쓰지 않는다**(입력과 판정 사이 Vault 호출 0). root 토큰은 Vault 도달 · `cluster_name` = `vault-cluster-d3b29227`(이 클러스터의 Vault)을 본 뒤에만 묻고, 값 둘은 root 토큰 · deny 확인 · 경로 판정 뒤에만 묻는다.
  - 쓰기는 iac → alerting 차례로 경로마다 한 번이다 — 한 경로가 어긋나면 다음 경로는 쓰지 않는다. FAIL · STOP 뒤 W를 다시 돌리면 이미 쓰인 경로는 `present-same(version=1)`로 건너뛰고 남은 경로만 쓴다(부분 재실행 — 블록 README §6 SC-04 · SC-05).
  - 값 · 해시 · 토큰 · 정책 글자는 어디에도 나오지 않는다(화면 · 파일 · argv · 클립보드). 끝 줄 · `OK` · `JUDGE` · `SAME` · `DIFF` · `STOP` 줄에는 경로 · 키 이름 · 판 · 분류 · 줄 수만 있다 — 그 줄을 그대로 컨트롤러에게 붙인다.
- **실패 시**(값 · 해시 · 토큰은 어디에도 붙이지 않는다 · `<…>` = 끝 줄 접두 `r1gx=` 또는 `w1gx=` · 「칸」 = 두 경로 꼴 `<…>STOP iac=<칸> alerting=<칸>` · `w1gx=FAIL iac=<칸> alerting=<칸>`의 한 칸 · 정확한 글자는 블록 README §4):

  | 끝 줄 | 뜻 | 조치 |
  |---|---|---|
  | `<…>STOP pwsh-version` · `module-logging` · `args(<n>)` · `vault-token-file` · `vault-env` · `vault-cli-missing` · `vault-cli-not-application` | 창 · 도구 전제가 어긋남(아무것도 묻지 않았다 · Vault 호출 0). `vault-cli-not-application` = `vault`의 첫 해석이 함수 · 별칭이거나, 실행 파일이어도 `vault.exe`가 아닌 파일(PATH 앞쪽의 `vault.cmd` · `vault.bat` 등 — STOP 줄에 그 경로를 낸다 · T099 보정 2026-12-17) | 그 전제를 고친 새 창 D에서 다시(`vault.exe`가 아닌 파일이면 그 파일을 걷어내거나 PATH를 고친다 — 모르는 파일이면 지우지 말고 보고). `args(<n>)`이면 실행 줄에 붙은 인자를 뺀다 — 인자에 값을 넣었다면 그 창을 닫고 사용자에게 보고 |
  | `<…>STOP clipboard-history-on` · `clipboard-sync-on` | 클립보드 기록 · 기기 간 동기화 켜짐(값 · root 토큰은 묻지 않았다) | 설정 → 시스템 → 클립보드에서 끈 뒤 새 창에서 다시. **이미 root 토큰이나 Grafana 값(서비스 계정 토큰 · webhook URL)을 복사했다면 Win+V 기록 모두 지우기 · 동기화가 켜져 있었다면 노출 가능 — 사용자에게 보고**(root 회전은 사용자 판단 · 서비스 계정 토큰 · webhook 회전은 [secret-rotation.md](secret-rotation.md)) |
  | `<…>STOP clipboard-unreadable` | 클립보드 설정 판독 불가 | 창 D 체크리스트로 기록 · 동기화가 꺼져 있는지 사람이 보고 원인을 고친 뒤 다시 |
  | `<…>WAIT vault-unreachable` | Vault에 닿지 않음(5 s 뒤 1회 뒤 — root 토큰 · 값은 묻지 않았다 · 쓰기 0) | 창 C port-forward · 창 A 터널 확인 → 새 창에서 다시 |
  | `<…>STOP vault-uninitialized` · `vault-sealed` · `vault-status` | Vault 상태 이상(root 토큰은 묻지 않았다) | `vault-unseal.md` §1 · §2 — 멈추고 보고 |
  | `<…>STOP vault-identity` | 창 C 너머가 이 클러스터의 Vault(`cluster_name` = `vault-cluster-d3b29227`)가 아니다(root 토큰을 묻기 전 · 쓰기 0 — 블록이 받은 `cluster_name`을 STOP 줄에 낸다) | **멈추고** 보고 — root 토큰을 넣지 않는다 · 창 C의 kubeconfig · 컨텍스트를 확인한다 |
  | `<…>STOP input-empty(root-token)` · `token-form` · `token-lookup` · `token-not-root` | root 토큰 입력이 비었거나 다른 항목(Grafana 값 포함 — `token-form`이면 Vault로 보내지 않았다) · root 아님 | 비밀번호 관리자의 root 토큰 항목을 확인하고 다시 · 거듭되면 보고 |
  | `<…>STOP deny-missing` | eso-platform 정책에 grafana-cloud deny 두 줄이 없거나 바뀌었다(정책 없음 · 한 줄만 · capabilities 바뀜 · 두 번 · 그 하위를 덮는 다른 줄 · 한 줄 규칙 꼴이 아닌 줄 — 여러 줄 꼴 · 주석 · 이스케이프 · 보간 · 템플릿 — 포함 · 줄 꼴은 리뷰 보정 2026-12-16 — 경로를 읽지 않았다 · 값은 묻지 않았다 · 쓰기 0) | **멈춘다** — 선행 조건(infra/grafana README 「운영자 준비물」 3 — infra/vault plan → 검토 → apply · 되읽기 · 블록 V1–V6 = 그 README 「Vault deny 선행 블록」 · T099 보정 2026-12-24)을 끝낸 뒤 ① R부터 다시. STOP 줄에는 꼴 밖 줄 수 · 어느 deny 줄 · 덮는 줄 수 · 정책 줄 수만 있다(정책 글자는 블록이 내지 않는다). deny가 apply됐는데도 「한 줄 규칙 꼴이 아닌 줄」이 0이 아니면 tofu 밖 변경일 수 있다 — `vault policy read eso-platform` 출력(정책 글자 — 비밀 아님)을 사람 눈으로 보고 컨트롤러에게 |
  | `<…>STOP read-error(policy)` | 정책을 읽지 못했다(조회 오류 · 응답 해석 불가 — 재시도 0 · 쓰기 0) | 창 C · 터널 확인 뒤 ① R부터 다시 · 거듭되면 보고 |
  | `<…>STOP default-policy` | 내장 `default` 정책(ESO 토큰에도 붙는다)에 `grafana-cloud`(대소문자 무시) · 역슬래시 · `kv` 경로 템플릿(`{{`)이 든 줄이 있다 — `default`의 정확 경로 · 더 긴 glob 규칙은 eso-platform의 deny를 이긴다(eso-platform 확인은 통과 · 경로를 읽지 않았다 · 값은 묻지 않았다 · 쓰기 0 — T099 보정 2026-12-17) | **멈춘다** — STOP 줄에는 세 조건의 줄 수 · 정책 줄 수만 있다(정책 글자는 블록이 내지 않는다). `vault policy read default` 출력(정책 글자 — 비밀 아님)을 사람 눈으로 보고 컨트롤러에게 · `default`를 고치는 것은 사용자 판정(저장소는 `default`를 관리하지 않는다) · 고친 뒤 ① R부터 다시 |
  | `<…>STOP read-error(default-policy)` | 내장 `default` 정책을 읽지 못했다(조회 오류 · 없음 — 지울 수 없는 정책이라 예상 밖 · 응답 해석 불가 — 재시도 0 · 쓰기 0) | 창 C · 터널 확인 뒤 ① R부터 다시 · 거듭되면 보고 |
  | `<…>STOP iac=… alerting=…` — 판정 칸 `dead(version=<n>)` · `present-unexpected` · `read-error(metadata)` · `read-error(kv-get)` | 그 경로가 지워졌거나 파기됐거나 키 · 값 꼴이 다르거나 읽지 못했다(W는 값을 묻지 않았다 · 쓰기 0 · 다른 칸은 그 경로의 판정) | **덮어쓰지 않는다 · 되살리거나 지우지 않는다** — `read-error`면 창 C 확인 뒤 ① R부터 다시 · 그 밖은 버전 이력(값 없음)으로 누가 · 언제 썼는지 본 뒤 사용자 판정 |
  | `w1gx=STOP input-empty(<키>)` · `charset(<키>)` · `duplicate(token,discord_webhook_url)` · `shape(<키>)` | 그 칸의 값이 비었거나 공백 · 보이지 않는 글자 · 1024자 초과 · 두 칸이 같다(같은 클립보드를 두 번) · 꼴이 틀렸다(칸 바꿔 붙이기 · 다른 항목 · 호스트 · 판 경로 · 쿼리) — 쓰기 0 | 비밀번호 관리자 항목을 고친 뒤 새 창에서 처음부터(값은 대화에 붙이지 않는다). 실제 값의 꼴이 블록 가정과 다른 것 같으면 **멈추고** 끝 줄만 컨트롤러에게(블록 꼴 보정 — 블록 README §7) |
  | `w1gx=STOP vault-token-pasted(<키>)` · `access-policy-token(<키>)` | 그 칸에 Vault 토큰(`hvs.`) · Access Policy 토큰(`glc_` — T098 몫)을 붙였다 — 쓰기 0 | 비밀번호 관리자 항목을 확인하고 새 창에서 처음부터. 클립보드 기록이 꺼져 있었는지 다시 본다(켜져 있었다면 위 클립보드 줄과 같이 보고) |
  | `w1gx=SKIP iac=present-same(version=<n>) alerting=present-same(version=<m>)` | 이미 같은 값 둘이 있다(쓰기 0 — 다시 돌린 것 · ① present 뒤의 값 대조) | 정상 — ③ R로 같은 판을 확인한다(「apply 조건」) |
  | `w1gx=STOP iac=… alerting=…` — 칸 `present-different` | 이미 다른 값이 있다(그 경로 이름만 — 쓰기 0 · 다른 경로도 쓰지 않았다) | **첫 apply 금지**(사용자 판정 전) · **덮어쓰지 않는다** — 바꾸려는 것이면 회전 절차([secret-rotation.md](secret-rotation.md) 해당 행 — 경로마다 `vault kv put "-cas=<n>" <경로> -` · JSON stdin · 컨트롤러 보정 2026-12-16 · 리뷰 low)로 · 아니면 비밀번호 관리자 항목 확인 · 사용자 판정 |
  | `w1gx=STOP aborted(seed)` | 정지점에서 `seed`가 아닌 입력(쓰기 0) | 다시 돌리면 된다 |
  | `w1gx=STOP iac=… alerting=…` — 칸 `cas-rejected(own-values)` | put이 CAS로 거부됐지만 재판정 · 되읽기로 v1 = 이 실행의 값이다(기록된 첫 요청의 응답이 끊긴 뒤 같은 요청이 다시 가서 CAS에 걸린 꼴 · 덮어쓰기 0 · 다음 경로는 쓰지 않았다) | 새 창 D에서 ② W를 다시 돌린다 → 그 칸 `present-same(version=1)` · 남은 경로 시드 → `PASS …` · `SKIP …`이면 ③ R → 「apply 조건」 · 다른 끝 줄이면 **멈추고** 보고 |
  | `w1gx=STOP iac=… alerting=…` — 칸 `cas-rejected` · `race` · `unconfirmed` | 판정과 쓰기 사이에 다른 기록자(CAS 거부 · 응답 유실 뒤 v1 값이 이 실행과 다름) 또는 기록 여부 · 주인 확인 불가(덮어쓰기 0 · 다시 쓰기 0 · 다음 경로 쓰기 0) | **첫 apply 금지** · **지우지 않는다** · 사용자에게 보고(다른 기록자 = 보안 사건 후보). 저장 값과 비밀번호 관리자 값의 대조는 새 창 D에서 ② W를 다시 돌려서 한다(present면 쓰기 0 — `present-same`이면 같은 값 · `present-different`면 다른 값 → 회전 절차 또는 사용자 판정). **대조용 재실행에서 `seed` 정지점이 나오면(다른 경로가 absent) `seed` 말고 아무 글자나 쳐서 멈춘다**(`w1gx=STOP aborted(seed)` · 쓰기 0 — 남은 경로 쓰기는 사용자 판정 뒤 · 컨트롤러 보정 2026-12-16 · 리뷰 low). ③ R은 판 · 키만 보고 같은 값인지 모른다 · `vault kv get`으로 값을 화면에 내지 않는다 |
  | `w1gx=FAIL iac=… alerting=…` — 칸 `put-rejected(not-written)` | put이 거부됐고(CAS 거부 아님) 재판정에서 그 경로가 없다 = 쓰지 않았다(다음 경로도 쓰지 않았다 · 앞 칸이 `seeded(v1)`이면 그 경로는 쓰였다) | 원인(권한 · 연결)을 확인한 뒤 ② W 다시 — 쓰인 경로는 `present-same(version=1)`로 건너뛴다 |
  | `w1gx=STOP iac=… alerting=…` — 칸 `readback-unread` · `readback(keys)` · `readback(hash)` · `readback(version)` | 쓴 뒤 되읽기가 실패했거나 어긋남(지우지 않았다 · 다시 쓰지 않았다 · 다음 경로 쓰기 0) | **첫 apply 금지** · **지우지 않는다** — 값 대조는 위 줄처럼 새 창 D의 ② W 재실행(present면 쓰기 0 · `seed` 정지점이 나오면 `seed` 말고 다른 글자로 멈춘다) · 판 · 키는 ③ R · 사용자 판정 |
  | `<…>STOP error(<단계>)` | 예상 밖 예외(오류 글자는 끝 줄 **아래** — 블록은 catch 없이 `finally`가 끝 줄을 먼저 낸다) | 멈추고 끝 줄 · 오류 첫 줄과 함께 보고(오류 글자에 값이 없는지 붙이기 전에 본다) |

- **세션 끝 정리**(운영자 — `.claude/rules/infra.md` 「`jt-ops` key rules」 · `vault-unseal.md` §0 창 종료 체크리스트): 창 D는 블록마다 닫았다. 창 C를 Ctrl+C로 닫는다.

  ```powershell
  Set-Clipboard -Value $null                       # 블록을 창 닫기로 끝냈을 수 있다 — 비운 뒤 Win+V 로 기록이 비었는지 본다
  Test-Path "$env:USERPROFILE\.vault-token"         # False
  Remove-Item Env:VAULT_TOKEN, Env:VAULT_ADDR -ErrorAction SilentlyContinue
  # 창 A 터널 리스너 종료 뒤 캐시 토큰 삭제
  Get-Process cloudflared -ErrorAction SilentlyContinue | Select-Object Id, StartTime   # 0줄 — 남았으면 그 창에서 Ctrl+C 또는 Stop-Process -Id <Id>
  Remove-Item "$env:USERPROFILE\.cloudflared\*-token*" -ErrorAction SilentlyContinue
  ```

- **기록 칸**(실행 뒤 컨트롤러가 채운다 — 날짜 · 시각(KST, Z 병기) · 끝 줄만 · 값 · 해시 · 토큰 · 정책 글자는 적지 않는다):

  | 항목 | 값 |
  |---|---|
  | 선행 — infra/vault plan(기대 `vault_policy.this["eso-platform"]` 1건 update in-place · 0 to add · 0 to destroy) · 검토 · apply · `vault policy read eso-platform` 되읽기 · 시각(T099 보정 2026-12-24 — infra/grafana README 「Vault deny 선행 블록」: V1 `cluster_name` 줄 · V2 정지점 두 줄(기대 `Plan: 0 to add, 1 to change, 0 to destroy.` · `# vault_policy.this["eso-platform"] will be updated in-place`) · 컨트롤러 「plan 확인됨」 시각 · V3 `apply exit=` 줄 · V4 판정 줄 셋(deny 두 줄 각 1번 · grafana-cloud 줄 2개 · 정책 줄 6 · read exit 0) · V5 `확인 plan exit=` 줄 · V6 plan 파일 삭제 `False`) | 2026-12-24 13:0x–13:2x KST — V1 `initialized=True · sealed=False · cluster_name=vault-cluster-d3b29227` · V2 `Plan: 0 to add, 1 to change, 0 to destroy.` · `# vault_policy.this["eso-platform"] will be updated in-place`(차이 = grafana-cloud deny 두 줄 추가 · 기존 넷 그대로) → 컨트롤러 「plan 확인됨」 → V3 `apply exit=0`(`0 added, 1 changed, 0 destroyed`) · plan 파일 `False` → V4 deny 두 줄 각 1번 · grafana-cloud 줄 2개 · 정책 줄 6 · read exit 0 → V5 `No changes.` · exit 0 → V6 plan 파일 `False` · `.vault-token` `False` · `VAULT_*` 0 |
  | 사전 — 창 D 체크리스트 · 창 C 수립 시각 · `VAULT_*` 없음 · 클립보드 동기화 꺼짐(사람 눈) | 2026-12-24(KST) — 창 D마다 체크리스트(실효 4줄 `False` · 클립보드 기록 `0`) · `VAULT_*` 없음 · `.vault-token` False · 동기화 꺼짐은 사람 눈(블록 `INFO clipboard-sync=unverified(…)`) · 창 C 13:0x 수립(첫 V1의 seal-status `000` = 창 C를 아직 열지 않음 → 연 뒤 `200`) |
  | ① R — `INFO vault CLI` 줄 · `OK   Vault 도달 …` 줄 · `OK   deny 확인 …` 줄 · `OK   default 정책 확인 …` 줄(정책 줄 수 — 블록 README §7) · `JUDGE …` 두 줄 · 끝 줄 · 시각 | 13:2x KST — `INFO vault CLI: Vault v2.1.0 …`(Application · WinGet 설치 `vault.exe`) · `OK   Vault 도달 · 초기화됨 · unsealed · cluster_name = vault-cluster-d3b29227(seal type=ocikms · server 2.0.4)` · `OK   deny 확인 — eso-platform: 정책 줄 6개 · 모두 한 줄 규칙 꼴 · deny 두 줄(data · metadata) 각 한 번 · grafana-cloud 를 덮을 수 있는 그 밖 줄 0` · `OK   default 정책 확인 — 정책 줄 77개 · grafana-cloud 0 · 역슬래시 0 · kv 경로 템플릿 0`(하네스 가정 77과 같음) · `JUDGE` 둘 = absent · `r1gx=iac=absent alerting=absent` |
  | ② W — `OK   값 2 …` 줄 · `PLAN …` 줄(absent 경로가 있을 때) · 끝 줄(`w1gx=PASS …` 또는 `w1gx=SKIP …`) · 시각 | 13:3x KST — `OK   token — 꼴 확인` · `OK   discord_webhook_url — 꼴 확인` · `OK   값 2 — 꼴 · 서로 다름 확인(값 미출력 · 입력과 판정 사이 Vault 호출 0)` · `PLAN kv/platform/grafana-cloud/iac · kv/platform/grafana-cloud/alerting — absent → 생성 예정` · `seed` · 경로마다 `v1 — 키 … 하나 · SHA-256 일치` · `w1gx=PASS iac=seeded(v1) alerting=seeded(v1) readback=match` |
  | ③ R — 끝 줄(②와 같은 판) · 시각 · 컨트롤러가 「apply 조건」 판단에 쓴 끝 줄 둘(② · ③)과 시각 | 13:3x KST — `JUDGE` 둘 = live v1 · 키 하나 정확 · `r1gx=iac=present(keys=token, version=1) alerting=present(keys=discord_webhook_url, version=1)` → 컨트롤러 「apply 조건」 충족(② `w1gx=PASS … seeded(v1)` 둘 + ③ 같은 판 v1) |
  | 실패 갈래를 썼다면(끝 줄 · 무엇 · 왜 · 사용자 확인 시각) | 시드 블록 실패 0. 이어진 `infra/grafana` 첫 apply에서 contact point가 400(`… email addresses … are not members of this organization` — Grafana Cloud Free/Trial은 이메일 알림을 조직 구성원에게만 보낸다)으로 실패 → 사용자 결정(13:4x — `contact@joshuatech.dev`를 Viewer로 초대 · 수락) → 재적용 → Discord 통합 중복 정리. 경위 = [infra/grafana/README.md 「첫 apply 기록」](../../infra/grafana/README.md#첫-apply-기록2026-12-24) |
  | 만료 · 회전 캘린더(컨트롤러 보정 2026-12-16 · 리뷰 low) — 스택 서비스 계정 토큰 만료일(발급 때 1년으로 지정 · 날짜만) · Discord webhook 생성일 → [secret-rotation.md](secret-rotation.md) 캘린더 행 갱신(값 · 토큰 없음) | Admin 서비스 계정 토큰 만료 **2027-12-25**(2026-12-24 발급 때 지정) · Discord webhook 시드 **2026-12-24**(다음 기한 2027-12-24) → 캘린더 두 행 |
  | 세션 끝 정리 | — |

## §5 v1 삭제 기록

(T104–T105에서 작성)

## §6 업그레이드 창

정본 코드는 platform-gitops `platform/system-upgrade/`(system-upgrade-controller v0.20.1 + Plan `k3s-server`·`k3s-agent`, 채널 `v1.36` — 동작 순서·실패 시 상태·수동 트리거·T041 인수 절차는 그 README)이고, 이 절은 **운영자가 창 뒤에 확인할 것**을 고정한다(FR-048, T037). T037은 코드만 작성했고 라이브 실행은 없었다 — 클러스터 적용은 T041 Argo CD sync(Application `platform-system-upgrade`) 또는 그 전 운영자 수동 apply(README ①②)이며, 실행 기록은 그때 §3에 남긴다.

- **창**: 매주 **일요일 03:00–05:00 KST**(`Asia/Seoul`). Grafana mute timing(T098)과 같은 창이고, CNPG `ScheduledBackup`(02:00 KST)·`platform-backup.timer`(02:30 KST) 뒤다. 창은 Job **생성**만 제한한다 — 03:00 이후 시작한 Job은 05:00을 넘겨도 끝까지 간다.
- **사전(자동 — 운영자가 할 일 없음)**: `k3s-server` Plan의 `prepare` 컨테이너가 `chroot /host /usr/local/bin/platform-backup.sh --pre-upgrade`를 먼저 실행하고 **exit 0일 때만** cordon → 바이너리 교체 → k3s 재시작으로 넘어간다(k3s 번들 필수; Vault 스냅샷은 T044 뒤 필수, 그 전에는 `WARN … 건너뜀`이 정상). 노드 B(`k3s-agent`)는 노드 A 완료·버전 일치를 기다린 뒤 같은 순서(백업 없음)로 간다. 서버 재시작 동안 API 서버가 수십 초~수 분 끊기고 파드는 계속 돈다. 클러스터 버전이 채널과 같아도 첫 창에는 Job이 돌며(백업·cordon·바이너리 비교·uncordon, 재시작 없음) — 이것이 게이트의 첫 실증이다.
- **사후 확인(운영자, 일요일 오전 — 끝난 Job은 15분 뒤 삭제되므로 로그는 Loki(T098) 또는 그 안에)**:
  1. 노드: `kubectl get nodes -o wide` — 두 노드 Ready, VERSION이 같은 채널 버전, `SchedulingDisabled` 없음(cordon 자동 해제). 남아 있으면 실패다(아래 실패 시). 표기 대응: 노드 VERSION은 `v1.36.N+k3s1`, Plan의 `status.latestVersion`은 `v1.36.N-k3s1`(SUC가 `+`를 `-`로 바꿔 적는다) — 같은 버전이다. 채널 Plan은 `get plans -o wide`의 VERSION 열(= `.spec.version`)이 항상 비어 있으므로 해석된 버전은 `.status.latestVersion`으로 본다: `kubectl -n system-upgrade get plans -o custom-columns=NAME:.metadata.name,LATEST:.status.latestVersion,COMPLETE:'.status.conditions[?(@.type=="Complete")].status'`.
  2. Plan·Job: `kubectl -n system-upgrade get plans -o wide`(COMPLETE `True`, MESSAGE 비어 있음) · `kubectl -n system-upgrade get jobs,pods`(Failed 0) · `kubectl -n system-upgrade get events --sort-by=.lastTimestamp | tail -n 20`(`JobFailed` 없음).
  3. **Traefik HelmChartConfig 값 스키마(FR-048)** — K3s 패치가 번들 Traefik 차트를 바꿀 수 있고, `infra/bootstrap/traefik-config.yaml`은 chart **40.1.x 키**로 쓰였다(파일 머리의 40.1.x ↔ 41.x 대조표):
     - `kubectl -n kube-system get helmchart traefik -o jsonpath='{.spec.chart}{"\n"}'`와 `kubectl -n kube-system logs job/helm-install-traefik | tail -n 30` — chart 버전(T038 시점 `traefik-40.1.4+up40.1.0`)이 바뀌었는지, `helm upgrade … --values values-1-000-HelmChartConfig-ValuesContent.yaml`이 오류 없이 끝났는지.
     - `kubectl -n kube-system get deploy traefik -o jsonpath='{.spec.template.spec.containers[0].args}' | tr ',' '\n' | grep -Ei 'accesslog|redirections|tracing|forwardedheaders'`(머리 주석 절차 4와 같은 명령) — **인자 4종**(accesslog·redirections·tracing·forwardedheaders)이 T038 ② 출력과 같아야 한다. 이 중 40.1.x 고유 철자는 `logs.access.*`(accesslog) 2개 — `accesslog.fields.headers.defaultmode`·`accesslog.filters.statuscodes` — 뿐이고, `tracing.otlp.grpc.endpoint`·`forwardedHeaders.trustedIPs`는 41.x와 같은 키다. 하나라도 빠지면 새 차트가 값을 조용히 무시한 것이다.
     - 차트 버전이 바뀌었으면: K3s 릴리스 노트(번들 Traefik 차트 버전)와 traefik-helm-chart 릴리스 노트로 키 변경(예 `logs.*` → `log.*`/`accessLog.*`)을 확인하고 `traefik-config.yaml`을 새 스키마로 고쳐 그 파일 머리 주석의 **운영자 절차 1–2**(올리기·설치)로 재설치, **절차 4**(노드 내부 443 `302`·args grep·오류 로그 0)로 확인한다(§3 T038은 그 절차의 실행 기록이지 번호 절차가 아니다). `tests/infra/traefik-config.tests.ps1`도 같은 커밋에서 갱신한다.
  4. Vault(T044 뒤): `kubectl -n vault get pods` Running, `kubectl -n vault port-forward svc/vault 8200` 뒤 `GET /v1/sys/seal-status` → `sealed=false`·`type=ocikms`(안 풀렸으면 런북 `vault-unseal`).
  5. 백업 지표: `ssh ssh-a "cat /var/lib/node_exporter/textfile_collector/platform_backup_k3s.prom"`(T044 뒤 `_vault.prom`도) — `platform_backup_last_success_timestamp`가 **창 시각(03:00 KST 이후)**으로 갱신됐는지(= prepare 게이트가 실제로 돌았다는 증거) + `oci --profile svc-verify --auth security_token os object list --bucket-name joshuatech-backup-platform --prefix k3s/`에 그 시각의 `.tar.age`가 있는지.
  6. 나머지: `kubectl get pods -A | grep -Ev 'Running|Completed'`(빈 출력), Argo CD 앱 Synced/Healthy(T041 뒤), 터널 `ssh-a`/`ssh-b`/`k8s` 접속.
- **실패 시 — 먼저 읽을 것(SUC v0.20.1 소스로 확인, 라이브 미검증 → T041 첫 창 뒤 VD 실측)**: 실패한 Plan은 `status.applying`에 노드가 남아 **창 검사를 건너뛴다**(`handle_upgrade.go` 158–167행은 applying이 비어 있을 때만 창을 본다; 실패 처리 `handle_batch.go` 86–101행은 applying을 비우지 않는다). 그래서 실패 뒤에는 Plan을 바꾸는 순간(retrigger PR 머지·채널의 새 패치 해석·metadata 변경·컨트롤러 재시작) **창 밖(Grafana mute 밖)에서 즉시** 백업→cordon→k3s 재시작이 돈다. README의 "재트리거 PR 머지 → 다음 창에 실행"은 `Complete`(applying 빈) Plan에만 맞다 — 실패 Plan은 어떤 갱신이든 즉시 실행이므로 재트리거보다 ① 라벨이 먼저다. `JobFailed` 이벤트·Plan `Complete=False`를 보면 순서대로: ① `kubectl label node <node> plan.upgrade.cattle.io/<plan>=disabled --overwrite`(즉시 실행 경로를 닫는다 — `kubectl -n system-upgrade get plan <plan> -o jsonpath='{.status.applying}'`이 비고 Plan이 `Complete=True`로 돌아와 창 게이트가 복원된다) ② 노드가 `SchedulingDisabled`면 `kubectl uncordon <node>`(cordon 뒤 upgrade 실패 시 남는다; prepare(백업) 실패면 cordon 전이라 그대로) ③ 원인 확인·수정(`kubectl -n system-upgrade logs <apply-… pod> -c prepare` 또는 `-c upgrade`, `ssh ssh-a "sudo journalctl -u k3s --since '03:00'"`; 남은 실패 Job은 `kubectl -n system-upgrade delete job <apply-…>`) ④ 라벨 제거 `kubectl label node <node> plan.upgrade.cattle.io/<plan>-`(창 직전이나 창 안에서) → applying이 비어 있으므로 **다음 창에** 다시 돈다(같은 버전이면 retrigger PR 불필요). 절차 (a)를 택한 근거와 대안 (b)(Plan 삭제·재추가 PR)는 README §실패 시.
- **비상 정지(진행 중 Job을 세울 때)**: disabled 라벨로 applying이 비면 SUC가 applying에 없는 노드의 **진행 중 Job을 다음 Job 이벤트에 스스로 삭제한다**(`handle_batch.go` 145–149행) — 바이너리 교체 도중에 끊기지 않도록 **라벨을 붙이기 전에** 로그를 본다. 순서: ⓪ `kubectl -n system-upgrade logs <apply-… pod> -c upgrade` — `Deploying new k3s binary`가 보이면 `K3s binary has been replaced successfully`(수 초)까지 기다린다 → ① disabled 라벨(위 ①) → ② 남아 있으면 `kubectl -n system-upgrade delete job <apply-…>` → ③ `kubectl uncordon <node>` → ④ 원인 처리 뒤 라벨 제거(위 ④). Job만 먼저 지우면 Plan이 같은 Job을 다시 만든다. 사후 대조: 노드에서 `/usr/local/bin/k3s -v`가 기대 버전인지, `sha256sum /usr/local/bin/k3s`가 그 릴리스의 `sha256sum-arm64.txt`와 맞는지(라이브 미검증, VD). Plan 전체 정지 = 두 노드 모두 disabled 라벨; Plan 제거는 kustomization `resources`에서 빼는 PR(Argo `Prune=confirm`). 이 절차 역시 라이브 미검증(VD, T041 첫 창 뒤).
- **롤백 불가(명시)**: `rancher/k3s-upgrade`는 다운그레이드를 거부한다(현재 버전이 더 높으면 Job 실패, cordon 유지) — Plan `version`을 낮춰도 되돌아가지 않는다. K3s를 이전 버전으로 되돌리는 길은 FR-041 `rollback` 런북(T106)의 절차(핀 재설치 → `systemctl stop k3s` → §7의 번들 복원 → start → 노드 B 재조인, `--cluster-reset` 금지)뿐이며 계획 다운타임이 든다. 그래서 prepare 게이트의 백업이 창의 복원점이다.
- **마이너 승격(수동)**: 채널 `v1.36` → `v1.37`은 PR로 두 Plan의 `channel`을 바꾼다(마이너를 건너뛰지 않는다). Argo CD·플랫폼 차트 승격은 Renovate PR + 이 창에서만 머지(FR-048).
- **실행 기록**:
  - **2026-10-04(일) 03:00–03:02 KST — 첫 실제 실행: K3s v1.36.4+k3s1 → v1.36.5+k3s1(두 노드)**. T037의 예상("첫 창은 같은 버전의 리허설")과 달리 채널 `v1.36`이 그 사이 v1.36.5(2026-09-30 릴리스)를 가리켜 실제 교체가 일어났다. 무인 구간이었고 사후 확인은 10-06(T048 3일차)에 했다.
    - 순서(노드 저널 · 버킷 · Plan 상태로 재구성): 03:00:11 노드 B의 agent Job 파드 생성(서버 완료 대기) → 03:00:57 노드 A의 server Job 파드 → prepare 백업 `k3s/k3s-20261003T180102Z.tar.age`(21,499,192 B) · `vault/vault-20261003T180102Z.snap.age`(43,987 B) → 03:01 바이너리 교체(`/usr/local/bin/k3s` 71,434,402 B · `k3s version v1.36.5+k3s1 (3dd98cc5)`) → 03:01:28 `k3s.service` 정지 — containerd-shim은 살아남아 **파드는 재시작되지 않았다** → Job이 파드를 다시 만들어 prepare가 한 번 더 돌았다(`k3s/…180153Z` 20,095,976 B · `vault/…180153Z` 43,975 B — 백업은 멱등이라 무해) → `k3s-server` Complete 03:02:13 → 노드 B `k3s-agent.service` 정지 03:01:57 → `k3s-agent` Complete 03:02:44. Job은 TTL로 지워져 로그가 남지 않는다(Loki는 T098 뒤).
    - K3s 번들 구성요소가 함께 바뀌었다: Traefik 차트 `40.1.4` → `40.1.5+up40.1.0`(이미지 3.7.8 → 3.7.13) — `helm-install-traefik` Job 03:01:52–03:02:33(파드는 CRD Job을 기다리며 두 번 재시작한 뒤 성공 · revision 6 · 값 파일 둘 다 읽음) · CoreDNS 1.14.7 새 파드 03:01:50. 단일 replica라 Traefik 교체 순간 443이 잠깐 끊겼을 것이다(측정 없음).
    - 사후 확인(10-06): ① 두 노드 `v1.36.5+k3s1` · `SchedulingDisabled` 없음 ② Plan 둘 `Complete=True` · `latestVersion v1.36.5-k3s1` · `applying` 빈 값 ③ Traefik 인자 네 종(accesslog · redirections · tracing · forwardedHeaders)이 T038과 같다 — 40.1.x 고유 키 `accesslog.fields.headers.defaultmode` · `accesslog.filters.statuscodes` 포함 · 라이브 TLSOption `default`의 `sniStrict: true` · `clientAuthType: RequireAndVerifyClientCert` · `secretNames: [cloudflare-origin-pull-ca]` · `minVersion: VersionTLS12`, TLSStore `default` 그대로 · 엣지 `auth` 404 · `argo` 302 ④ Vault `sealed=false type=ocikms` ⑤ 창 시각의 백업 객체 둘씩(위) ⑥ 파드 전부 Running · Application 22 Synced/Healthy. 플랫폼 하네스 cluster 39 통과 · 1 실패(`argo-4` — US3 데이터 자원 전 통과 불가) · ingress 12/0.
    - 남은 VD: 실패 뒤 재트리거 · prepare의 `privileged` 필요 여부 · 비상 정지 순서는 이번에 일어나지 않아 여전히 미실측이다.
- **커널(OS 패치) 재부팅** — 도구 `infra/bootstrap/kernel-trial.sh`(`status` · `pin` · `trial <kver>` · `cancel-trial` · `unpin`), 첫 실행 기록은 §3 T048. 운영자는 저장소의 **커밋된 판**을 바이트 그대로 넘긴다: `$blob = git -C D:\code\joshuatech_ver2 rev-parse HEAD:infra/bootstrap/kernel-trial.sh; git -C D:\code\joshuatech_ver2 cat-file blob $blob | ssh <ssh-a|ssh-b> "sudo bash -s -- <하위 명령>"`(노드에 파일을 남기지 않는다 · 마지막 `RESULT:` 줄로 판정).
  - **정책(사용자 결정 2026-10-06)**: 커널 메타패키지를 보류하지 않는다(우분투 기본). unattended-upgrades가 보안 포켓의 새 커널을 06:00–07:10 KST에 설치하고(자동 재부팅은 꺼져 있어 **다음 재부팅에 적용**), apt는 "부팅된 커널 + 그 밖의 가장 새 커널" 둘만 남긴다(`APT::NeverAutoRemove::KernelCount` 2). 그래서 새 커널이 설치된 뒤의 첫 재부팅은 검증되지 않은 커널로의 전환이다. **받아들인 위험**: 계획 없는 재부팅(클라우드 유지보수 · 패닉 · 실수)이 그 전환을 일으킬 수 있다 — 아래의 주간 확인과 계획 재부팅으로 그 창을 줄인다. (컨트롤러가 권한 안은 "hold 유지 + 창을 잡아 올림"이었다.)
  - **주간 확인(일요일 사후 확인에 더한다)**: 두 노드 `status` — `INFO running:`과 `INFO next boot:`의 커널이 같은가, `INFO reboot-required:`에 `linux-image-…`가 있는가. 다르면 새 커널이 설치된 것이다 → 2주 안에 아래 계획 재부팅을 잡는다. 같은 자리에서 KHO 지표도 본다: `ssh <노드> "grep -E '^(CmaTotal|CmaFree):' /proc/meminfo; sudo journalctl -k -b -q --no-pager | grep -ciE 'oom-kill|out of memory'"`(7.0은 KHO를 기본으로 켜 약 1.15 GiB를 옮길 수 있는 페이지 전용으로 예약한다 — 사용자 결정 2026-10-06: 켜 둔 채 관찰. 커널 OOM이나 커널 할당 실패가 보이면 다음 계획 재부팅에 부팅 인자 `kho=off`를 넣는다).
  - **계획 재부팅 — 새 커널이 설치돼 있을 때**(T048 순서의 축약 · 단계마다 사용자 재확인): ① 두 노드 `status`가 `RESULT: OK` · `next boot: <새 kver> (default)` · `package activity: none`, 그리고 `ssh <노드> "systemctl is-enabled grub-initrd-fallback.service"`가 `enabled`(grubenv의 `initrdfail` · `prev_entry`를 부팅마다 지운다 — 값이 남아 있으면 status가 INCONSISTENT를 내고 그 줄이 할 일을 적는다) ② 시험 동안 보류 `sudo apt-mark hold linux-oracle linux-image-oracle linux-headers-oracle`(시험 부팅 중에 더 새 커널이 들어오면 고정해 둔 커널이 지워진다) ③ 두 노드 `pin`(실행 중 = 검증된 커널) ④ 노드 B `trial <새 kver>` → 재부팅 → 스냅샷 관문 + 노드 확인(커널 · WireGuard 핸드셰이크 · AppArmor 거부 · 커널 OOM · 컨테이너 메모리 cgroup · `next_entry=` 빈 값 · `next boot:` = 고정된 커널) ⑤ 노드 A `trial` → 재부팅 하네스를 먼저 켜고(`armed:`) 측정 재부팅 → 하네스 PASS + 명령 시각 기준 재판정 + 사후 스냅샷(커널 · bootID) ⑥ 두 노드 `unpin` → 읽기 확인(GRUB 설정 지문은 기본값 한 줄 말고 그대로) ⑦ `sudo apt-mark unhold` 같은 세 이름. 쓰기 단계는 06:00–07:10 KST와 각 노드의 `apt-daily` 시각을 피하고 시험부터 해제까지 같은 날 끝낸다. FAIL · INCONSISTENT · `RESULT:` 줄 없음이면 재부팅하지 않는다 — `status`부터 다시 본다. 상세 실행표와 실패 분기는 설계 `specs/003-platform-foundation/design/t048-design.md` §8.7 · §10.4와 F 절차.
  - **모듈 검사(trial의 가드 · status의 커널별 줄)**: 지금 적재된 모듈을 새 커널에서 이름으로 찾고, 못 찾은 모듈은 둘 중 하나로 판정한다. 대체됨은 `m->u1+u2`(사용자 경로 — 그 모듈을 쓰는 모듈이 새 커널에 있다) 또는 `m=<별칭>`(별칭 경로 — 사용자 없는 모듈의 기능을 새 커널에서 그 별칭을 스스로 선언하는 계승자가 낸다)이고, 그 밖은 없음이다. status 줄은 `missing-loaded-modules=N (…) accounted=N (…)`이다. 없음이 있으면 trial은 `FAIL modules: … (rerun with --accept-missing-modules <a,b> to accept exactly these)`로 멈추고 쓰지 않는다. 그때는 목록의 모듈마다 새 커널에서 기능이 어디로 갔는지(또는 이 노드에 필요 없는지) 확인해 §3에 적고, 그 목록 그대로 `trial <kver> --accept-missing-modules <a,b>`로 다시 실행한다(사전순으로 정확히 같아야 진행한다). 전부 받아들이는 `--ignore-missing-modules`는 쓰지 않는다. 판정 범위 밖은 실행 중에 이름으로 적재되는 모듈(k3s · containerd의 `modprobe <이름>`)이다 — 그래서 ④의 노드 확인이 따로 있다. 6.17 → 7.0 첫 전환에서 없음은 `polyval_ce` 하나였다(§3 T048).
  - **모듈 판정 재설계 뒤 첫 읽기(2026-10-07 16:20 KST · blob `1551f3dc…` = 커밋 `0ab47b1`)**: 두 노드 `RESULT: OK status` · 6.17 줄 `missing-loaded-modules=0 accounted=1 (libblake2b->btrfs)`(옛 판은 `missing-loaded-modules=1 (libblake2b)`) · 7.0 줄 `missing-loaded-modules=0 accounted=0 [running] [newest]` · `reboot-required: no` · 고정 파일 없음 · 쓰기 0.
  - **pin · unpin이 `FAIL package activity: … while update-grub ran`으로 끝나면**: update-grub과 겹친 패키지 작업이 grub.cfg를 부분 출력으로 바꿨을 수 있다. 재부팅하거나 pin · trial을 다시 돌리기 전에 ⓐ `status`에 패키지 프로세스가 없는 것을 확인하고 ⓑ `ssh <노드> "sudo update-grub"`를 한 번 돌린 뒤 ⓒ `status`를 다시 본다. pin을 다시 돌리는 것으로는 고쳐지지 않는다 — `already pinned`로 `RESULT: OK`를 내지만 grub.cfg를 다시 만들지 않는다.
  - **계획 재부팅 — 새 커널이 없을 때**(`next boot` = `running`): 그냥 재부팅해도 같은 커널이다. 노드 A면 재부팅 하네스로 잰다(§3 T048의 수용 판정).
  - **계획 없는 재부팅 뒤**: `kubectl get nodes -o wide`의 KERNEL-VERSION이 바뀌었으면 새 커널로 부팅된 것이다 — 위 ④의 노드 확인을 돌리고 결과를 §3에 남긴다.
  - **부팅 실패 복구 경로**(새 커널이 부팅되지 않을 때 — 라이브 미검증, T106 · T114에서 실증): 부팅 초기 패닉은 저절로 재부팅되지 않는다(두 커널 모두 `CONFIG_PANIC_TIMEOUT=0` · `kernel.panic=10`은 kubelet이 시작하면서 쓴다). GRUB 메뉴는 숨김 · 대기 0초(`GRUB_TIMEOUT=0` · `GRUB_RECORDFAIL_TIMEOUT=0`)라 콘솔에서 커널을 고를 수 없다. ① OCI 콘솔 → 인스턴스 → Console connection(직렬)으로 증상 확인 ② 인스턴스 Reset 1회(같은 커널로 다시 시도) ③ 계속 실패하면 부트 볼륨을 분리해 복구용 인스턴스에 붙이고 그 `/boot/grub/grubenv`에 `grub-editenv <grubenv> set next_entry="<하위 메뉴 ID>><직전 커널 항목 ID>"`(직전 커널은 부팅된 적이 있어 apt가 남겨 둔다 · ID는 `status`의 `grub.cfg default` 줄 모양) → 다시 붙여 부팅 ④ 올라오면 그 커널에 `pin`하고 원인을 본다. 업그레이드 뒤 nightly K3s 번들이 21.5 MB → 32.1 MB로 커졌다(기록). 부트스트랩 스크립트의 설치 핀은 `v1.36.4+k3s1` 그대로다(노드를 새로 만들면 1.36.4로 설치되고 다음 창에 올라간다 — 재구축 때는 라이브 버전을 `K3S_VERSION`으로 준다, T114).
- **월간 점검**(T114 — plan의 「bootstrap.md §월간」 자리): 매월 첫 일요일 창의 사후 확인에 이어 [incident-response.md 「월간 점검」](incident-response.md#월간-점검)(M1–M6 — 담당 · 주기 · 판정은 그 절)을 돈다.

## §7 K3s 번들 복원

(T114 — 이 절은 포인터만 둔다) 순서 · `--cluster-reset` 금지 · 계획 다운타임의 정본 = [rollback.md 「K3s 롤백」](rollback.md#k3s-롤백) · 복호화(FR-047) · 반입 · 확인 블록 = [restore-drill.md](restore-drill.md) §5-1 · §6 · §7 「K3s」.
