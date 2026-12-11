# Runbook: break-glass

> 평소의 관리 경로(cloudflared 터널 + Access · Argo CD SSO · Vault OIDC/root)가 막혔을 때 쓰는 **비상 경로 세 가지**의 런북이다 — ① 노드 22 임시 개방 ② Argo CD `admin` 재활성 ③ Vault `generate-root`(FR-015 · FR-041). 전부 **운영자 전용**이고, 연 것은 같은 세션 안에서 닫고 기록한다. 에이전트는 이 문서의 어떤 명령도 실행하지 않는다(`.claude/rules/infra.md`).

## 목적

- 터널 · SSO · 토큰이 모두 막힌 사고에서도 운영자가 클러스터와 Vault에 다시 닿을 수 있는 경로를, **열린 채로 남지 않는 모양**으로 고정한다.
- 각 경로의 전제(무엇이 살아 있어야 하나)와 닫는 증거를 미리 적어, 사고 때 판단을 줄인다.

## 전제

- **언제 break-glass인가**(하나라도 아니면 평소 경로로 돌아간다):
  - 22: `ssh-a` · `ssh-b` 터널 호스트와 `k8s` 터널이 **모두** 안 되고(Cloudflare 상태 페이지 · `cloudflared access tcp` 오류), 노드 안에서만 고칠 수 있다(cloudflared 파드 · k3s 서비스 · 디스크). [incident-response.md](incident-response.md#노드-a-장애) 「노드 A 장애」 순서를 먼저 거쳤다.
  - Argo admin: T084 뒤(`admin.enabled: "false"`) Authentik SSO가 죽어 Argo UI · CLI 로그인이 안 되고, git → Argo 반영으로는 고칠 수 없다. T084 전에는 admin이 아직 켜져 있으므로 이 절이 필요 없다.
  - Vault generate-root: 관리 토큰(root · T084 뒤 OIDC admin)을 전부 잃었다. Vault 자체가 sealed면 먼저 [vault-unseal.md](vault-unseal.md) §1–§3이다(recovery key는 unseal 수단이 아니다).
- **자격**(운영자 워크스테이션 · PowerShell 7): 운영자 OCI 프로파일(NSG 규칙 쓰기 — 읽기 전용 `svc-verify`로는 안 된다) · SSH 키 `joshuatech-ops`(`ssh-add -c` — 사용마다 확인) · admin kubeconfig · 비밀번호 관리자의 recovery key 조각 · root 토큰(revoke 전).
- **창 · 비밀 위생**: [vault-unseal.md](vault-unseal.md) §0의 창 시작 체크리스트(PSReadLine 히스토리 끄기 · 전사 · 모듈 로깅 · 클립보드 기록 0)를 비밀을 다루는 창마다 먼저 돈다. 값(IP · 토큰 · 비밀번호 · 조각)은 저장소 · 채팅 · 파일에 적지 않는다.
- **기록**: 경로를 연 시각 · 닫은 시각 · 닫은 증거를 「검증」 기록 표에 남긴다.

## 절차

### 22 임시 개방 — OCI CLI · nsg-cluster · 운영자 /32 · 자동 제거

- **계약**: [contracts/hostnames-and-access.md](../../specs/003-platform-foundation/contracts/hostnames-and-access.md)의 OCI NSG 항목이 정본이다 — 22는 평시 닫힘, break-glass는 **OCI CLI로 `nsg-cluster`에 운영자 `<ip>/32` 22/tcp 임시 규칙을 추가 · 제거**하는 절차이고 OpenTofu 코드에는 두지 않는다(하네스 `tests/infra/tofu.tests.ps1` nsg-3 · nsg-4가 22 규칙을 fail-closed로 막는다). FR-015 · T114 문면의 「OpenTofu 변수로 개방」은 이 계약 절차로 읽는다.
- `nsg-cluster`는 두 노드가 함께 쓰므로 창 동안 노드 B의 22도 열린다 — 창은 짧게.
- **자동 제거**: 아래 블록은 규칙을 넣은 직후부터 `try { … } finally { … }`로 감싼다 — 블록이 어떻게 끝나든(Enter · 오류 · Ctrl+C) `finally`가 같은 설명(description)의 규칙을 전부 지우고 규칙 수를 보인다. 창을 강제로 닫아 `finally`가 못 돌았으면 아래 「수동 제거」 블록을 곧바로 돈다. 그것까지 잊혔을 때(워크스테이션이 꺼짐 등)의 정기 안전망은 [incident-response.md 「월간 점검」](incident-response.md#월간-점검) M6(`nsg-cluster` 규칙 수 · 이 설명의 규칙 0)이다 — `tofu plan`은 CLI 규칙을 보지 못한다(아래).

```powershell
# 창 B — 운영자 OCI 프로파일(기본 프로파일 · svc-verify 아님). 저장소 루트에서(tofu output을 읽는다)
$cidr = Read-Host '운영자 공인 IP/32'
if ($cidr -notmatch '^\d{1,3}(\.\d{1,3}){3}/32$') { throw '/32 주소 하나만 받는다(0.0.0.0/0 · 대역 금지)' }
$NSG = tofu -chdir=infra/oci output -raw nsg_cluster_id
$q = 'data[?description==`break-glass temp ssh (remove me)`].id'
$have = @(oci network nsg rules list --nsg-id $NSG --query $q --output json | ConvertFrom-Json)
if ($have.Count -gt 0) { throw "같은 설명의 임시 규칙이 이미 $($have.Count)개 있다 — 「수동 제거」 블록부터" }
oci network nsg rules list --nsg-id $NSG --query 'length(data)'     # 1 (자기참조 all 하나) — 시작 상태
$tmp = Join-Path $env:TEMP ('bg-' + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $tmp | Out-Null
@(@{ direction = 'INGRESS'; protocol = '6'; source = $cidr; sourceType = 'CIDR_BLOCK'; isStateless = $false; description = 'break-glass temp ssh (remove me)';
     tcpOptions = @{ destinationPortRange = @{ min = 22; max = 22 } } }) | ConvertTo-Json -AsArray -Compress -Depth 5 | Set-Content -NoNewline -Encoding ascii "$tmp\bg-ssh.json"
if ((Read-Host "nsg-cluster 에 $cidr → 22/tcp 임시 규칙 추가(두 노드 모두 열린다) yes") -ne 'yes') { Remove-Item -LiteralPath $tmp -Recurse -Force; throw '중단 — 아무것도 바꾸지 않았다' }
try {
  oci network nsg rules add --nsg-id $NSG --security-rules "file://$tmp\bg-ssh.json" | Out-Null
  Read-Host '규칙이 열렸다. 다른 창에서 노드 작업을 마친 뒤 이 창에서 Enter — 이 창을 닫지 않는다'
} finally {
  foreach ($id in @(oci network nsg rules list --nsg-id $NSG --query $q --output json | ConvertFrom-Json)) {
    oci network nsg rules remove --nsg-id $NSG --security-rule-ids "[`"$id`"]"
  }
  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
  oci network nsg rules list --nsg-id $NSG --query 'length(data)'   # 1 — 임시 규칙 제거의 유일한 증거
}
```

- 노드 작업(다른 창): `ssh -o IdentitiesOnly=yes -i "$HOME\.ssh\joshuatech-ops" ubuntu@<노드 공개 IP>` — 노드 안에서 `sudo k3s kubectl -n cloudflared get pods` · `sudo systemctl status k3s` 등으로 터널 · 서비스를 고친다. 노드 공개 IP는 OCI 콘솔에서 읽고 적지 않는다.
- `--security-rule-ids`는 인라인 JSON이어야 한다(`file://` 형식은 실패한다 — T013 실측, `infra/oci/instances.tf` 머리 주석 8단계). JMESPath 백틱 리터럴은 T013에서 실측한 꼴 그대로다.
- **수동 제거**(`finally`가 못 돌았을 때 — 같은 창 또는 새 창):

```powershell
$NSG = tofu -chdir=infra/oci output -raw nsg_cluster_id
$q = 'data[?description==`break-glass temp ssh (remove me)`].id'
foreach ($id in @(oci network nsg rules list --nsg-id $NSG --query $q --output json | ConvertFrom-Json)) { oci network nsg rules remove --nsg-id $NSG --security-rule-ids "[`"$id`"]" }
oci network nsg rules list --nsg-id $NSG --query 'length(data)'     # 1
```

- 터널이 돌아오면 그 뒤의 모든 작업은 평소 경로(`ssh-a` · `ssh-b`)로 한다. `tofu plan`이 깨끗해도 규칙 제거의 증거가 아니다(OpenTofu는 CLI 규칙을 추적하지 않는다).

### Argo CD admin 재활성

- **정본 위치**: `admin.enabled`는 platform-gitops `bootstrap/argocd/`의 `argocd-cm` 패치에 있다(Argo CD 자가 관리). T084가 SSO 검증 뒤 `"false"`로 바꾸고 초기 admin Secret을 지운다.
- **경로 A — git이 살아 있다(Argo가 자기 설정을 sync한다)**: `bootstrap/argocd/`의 `argocd-cm`에서 `admin.enabled: "true"`로 바꾸는 PR → 운영자 머지 → sync. 이것이 기본이다(selfHeal이 다른 경로의 변경을 되돌린다).
- **경로 B — Argo가 자기 설정을 sync하지 못한다**(창 B · admin kubeconfig): 같은 값을 직접 패치하고, 같은 내용의 PR을 바로 올린다(안 올리면 Argo가 돌아오는 순간 selfHeal이 되돌린다).

```powershell
# 창 B(admin kubeconfig)
$f = Join-Path $env:TEMP 'argocd-admin-on.yaml'
Set-Content -NoNewline -Encoding ascii $f "data:`n  admin.enabled: `"true`"`n"
if ((Read-Host 'argocd-cm admin.enabled=true 패치 yes') -ne 'yes') { throw '중단' }
kubectl -n argocd patch configmap argocd-cm --type merge --patch-file $f
kubectl -n argocd get configmap argocd-cm -o jsonpath='{.data.admin\.enabled}'   # true
Remove-Item -LiteralPath $f
```

- **비밀번호**(초기 admin Secret은 T084에서 지웠다): 비밀번호 관리자에서 새 비밀번호를 만들고 bcrypt 해시를 `argocd-secret`의 `admin.password` · `admin.passwordMtime`에 넣는다(Argo CD 문서 「admin 비밀번호 재설정」 꼴 — T040의 2026-09-08 bcrypt 재설정 선례). 해시도 화면 · 파일에 남기지 않는다.
- **argv 예외(명시)**: `argocd account bcrypt`는 비밀번호를 `--password` 인자로 받는다 — 평문이 그 프로세스가 도는 수 초 동안 명령줄(argv)에 놓인다. 위생 규칙(값은 argv에 내지 않는다 — [secret-rotation.md](secret-rotation.md) 「전제」 · data-model §8)의 예외는 **이 한 줄뿐**이고, 전제는 셋이다: ① 창 시작 체크리스트를 돌았다(PSReadLine 히스토리는 식 `(ConvertFrom-SecureString …)`만 남기고 값은 남기지 않는다) ② 프로세스 생성 명령줄 감사(`ProcessCreationIncludeCmdLine_Enabled`)가 꺼져 있다 — 아래 블록이 비밀번호를 묻기 **전에** 확인하고 켜져 있으면 멈춘다(Sysmon 등 명령줄을 기록하는 도구가 있어도 이 예외를 쓰지 않는다) ③ 같은 워크스테이션에 다른 사용자 세션이 없다. 비밀번호를 stdin으로 받는 bcrypt 도구를 쓸 수 있으면 그쪽이 먼저이고, 그때는 이 예외를 쓰지 않는다. 그 도구의 명령은 여기 예시로 두지 않는다(이 절차로 검증한 도구가 아직 없다) — 쓸 때는 출력에서 **해시만** 남긴다(도구가 붙이는 `admin:` 같은 사용자 이름 접두 · 공백 · 줄바꿈을 뗀다). 남긴 값은 아래 블록과 같은 bcrypt 꼴 판정(`$2a$` · `$2b$` · `$2y$`로 시작)을 거친 뒤에만 쓰고, cost는 10 이상으로 준다(기본 cost가 그보다 낮은 도구가 있다).

```powershell
# 창 B(창 시작 체크리스트 뒤) — 비밀번호는 마스킹 입력 → 변수, 해시는 변수 → 임시 패치 파일 → 즉시 삭제
if ((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit' -ErrorAction SilentlyContinue).ProcessCreationIncludeCmdLine_Enabled -eq 1) { throw '프로세스 명령줄 감사가 켜져 있다 — argv 예외를 쓰지 않는다(stdin bcrypt 도구로)' }
$pw = Read-Host -AsSecureString 'Argo admin 새 비밀번호(PM에서 붙여넣기)'
$hash = (argocd account bcrypt --password (ConvertFrom-SecureString $pw -AsPlainText)).Trim()   # argv 예외 — 위 전제 셋
Set-Clipboard -Value ' '
if ($hash -notmatch '^\$2[aby]\$') { throw 'bcrypt 꼴이 아니다 — 중단' }
$f = Join-Path $env:TEMP ('argocd-pw-' + [guid]::NewGuid().ToString('N') + '.yaml')
Set-Content -NoNewline -Encoding ascii $f ("stringData:`n  admin.password: '" + $hash + "'`n  admin.passwordMtime: '" + (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ') + "'`n")
try { kubectl -n argocd patch secret argocd-secret --type merge --patch-file $f } finally { Remove-Item -LiteralPath $f -Force; Remove-Variable pw, hash }
```

- **로그인**: Access 앞단을 거치지 않게 port-forward로 한다 — 창 C `kubectl -n argocd port-forward svc/argocd-server 18080:80` → `argocd login 127.0.0.1:18080 --plaintext --username admin`(서버는 `server.insecure` · TLS 종단은 Traefik). 로그인 뒤 할 일(SSO 설정 복구 · Authentik 연결)만 하고 끝낸다.
- **닫기**: SSO가 돌아오면 `admin.enabled: "false"` PR(경로 B를 썼다면 같은 PR이 패치도 덮는다) · `argocd-secret`의 `admin.password` · `admin.passwordMtime` 키 제거(운영자) · `argocd logout 127.0.0.1:18080` · port-forward 종료.

### Vault generate-root

- **정본**: [vault-unseal.md](vault-unseal.md) §5 「break-glass」(+ §4 root 토큰 · init 취급). 여기에는 순서와 전제만 둔다.
- **Vault 2.0 전제**: `sys/generate-root/*`는 recovery key 조각과 함께 **유효한 Vault 토큰**을 요구한다 — recovery key만으로는 성립하지 않는다(vault-unseal §5 정정 문면). 유효 토큰 후보: 비밀번호 관리자의 root 토큰(revoke 전) · OIDC admin(T084 뒤) · 예정 K8s auth role `vault-break-glass`(converge 추가 task — 아직 없다 · admin kubeconfig로 단기 토큰을 만든다). 셋 다 없으면 recovery key로는 아무 권한도 못 만든다 → 사용자에게 보고(재초기화 = 데이터 손실 경로 — vault-unseal §11).
- **quorum**: recovery key 조각 **2/3**(3조각 중 2개 — `t:2 · n:3`).
- **순서**(창 C port-forward · 창 D vault CLI · 토큰은 환경 변수로만 — vault-unseal §0 절대 규칙):
  1. `vault operator generate-root -status` — 진행 중인 시도가 없는지(`started: false`). 있으면 `-cancel` 뒤 다시.
  2. `vault operator generate-root -init` — 출력의 OTP를 비밀번호 관리자 임시 항목에만 옮긴다(파일 · 채팅 금지). nonce를 확인한다.
  3. `vault operator generate-root` 두 번 — 각각 조각 1개를 **프롬프트로** 입력한다(명령줄 인자 금지). 두 번째 응답이 `Complete: true`와 인코딩된 토큰을 보인다.
  4. 인코딩된 토큰을 OTP로 푼다: `vault operator generate-root -decode=<인코딩된 토큰> -otp=<OTP>` — 두 값은 변수로 넘기고(히스토리 저장 끔 전제) 결과 토큰은 `$env:VAULT_TOKEN`에만 둔다.
  5. `vault token lookup` — policies = `root`. 필요한 복구 작업(OIDC · 정책 · auth 설정 — 인증 방식 변경은 OpenTofu `infra/vault`로만)만 한다.
  6. 끝나면 `vault token revoke -self` → `Remove-Item Env:VAULT_TOKEN`.
- 이 절차의 quorum 드릴은 아직 없다(vault-unseal §5 — 초기 root revoke 전에 1회 · 미검증). 첫 실제 사용이 드릴을 겸하면 결과를 vault-unseal §5와 아래 기록 표에 남긴다.

## 검증

| 경로 | 닫힘의 증거 | 누가 |
|---|---|---|
| 22 임시 개방 | `oci network nsg rules list --nsg-id <nsg-cluster> --query 'length(data)'` = 1 · 같은 설명의 규칙 0 · 평소 `ssh-a` · `ssh-b` 접속 복귀 | 운영자 |
| Argo admin | `kubectl -n argocd get configmap argocd-cm -o jsonpath='{.data.admin\.enabled}'` = `false`(T084 뒤 정상 상태) · SSO 로그인 복귀 · gitops와 라이브 일치(Synced) | agent-view · 운영자 |
| Vault generate-root | 만든 root 토큰 revoke 뒤 그 토큰으로 `vault token lookup` = 403 · 평소 관리 경로(OIDC admin) 복귀 | 운영자 |

기록 표(사용마다 한 행 — 값 · IP · 토큰 0):

| 날짜 | 경로 | 연 시각 | 닫은 시각 | 사유 | 닫힘 증거 |
|---|---|---|---|---|---|
| — | (첫 기록 대기) | — | — | — | — |

## 되돌리기

- **22**: 되돌리기 = 규칙 제거(`finally` 또는 「수동 제거」 블록). 제거가 끝날 때까지 세션을 끝내지 않는다. 세션 끝에는 cloudflared 리스너 종료 · `~/.cloudflared/`의 캐시 토큰 삭제(`.claude/rules/infra.md` `jt-ops` 키 규칙).
- **Argo admin**: `admin.enabled: "false"` PR + `argocd-secret`의 admin 키 제거. 재활성 중에 바뀐 설정이 있으면 그 변경도 git에 올라갔는지 대조한다(selfHeal이 되돌리기 전에).
- **Vault generate-root**: generate-root는 새 토큰을 만들 뿐 기존 상태를 바꾸지 않는다 — 만든 토큰을 revoke하면 원상이다(vault-unseal §5). 시도를 중간에 멈췄으면 `vault operator generate-root -cancel`.
- 어느 경로든 쓴 뒤에는 노출됐을 수 있는 값(붙여 넣은 토큰 · 비밀번호)을 회전 대상으로 본다 — [secret-rotation.md](secret-rotation.md).

## 관련 문서

| 문서 | 내용 |
|---|---|
| [contracts/hostnames-and-access.md](../../specs/003-platform-foundation/contracts/hostnames-and-access.md) | 22 평시 닫힘 · break-glass = OCI CLI 임시 규칙(정본) · Access 앱 · 에이전트 자격 |
| `infra/oci/instances.tf` 머리 주석 5 · 8단계 | 임시 SSH 규칙 추가 · 제거 명령의 실측 꼴(T013) |
| [vault-unseal.md](vault-unseal.md) | §0 절대 규칙 · 창 체크리스트 · §4 root · init · §5 break-glass(정본) · §11 재초기화 |
| [incident-response.md](incident-response.md) | 노드 A 장애 · `MetricsAbsent` · `VaultSealed` |
| [secret-rotation.md](secret-rotation.md) | 노출 의심 값의 회전 |
