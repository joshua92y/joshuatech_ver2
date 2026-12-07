# T080 블록 — 블록 아홉(R · W · RV · S0 · S1 · P · V · X · X2) · 모의 하네스 · 끝 줄 정본 · 쓰임 · 라이브에서만 확인되는 것

빌드 1(2026-12-04 — 조각 ⓐ 하네스 골격 · ⓑ 클립보드 점검 공통 함수 + R · W · RV · ⓒ S0 · S1) → 리뷰 → 고침 r1 → 빌드 2(조각 ⓓ P · V) → 리뷰 → 고침 r2 → 빌드 3(조각 ⓔ — 중단) → **빌드 4**(2026-12-07 — 설계 커밋 ①′ `8496b8e` §5-5 #13–#25: B2-1 = 판 2026.11.0(Q2′) · V 문구 · Setup 다시 보기 · 새 모드 V `x` · `ak-ip` · R `purged` · P = `probe`만(U-6 (가)) / B2-2 = 새 블록 X · X2(Q4′ · U-7 (나) · UJ-1) / B2-3 = 변이 · 정적 검사 · 이 문서 · 런북 §3 T080) → **마지막 리뷰 고침**(2026-12-07 — FB-8 V 문화권 `[char]` · FA-4 실행 꼴 절대 경로 · FA-5 W 머리 주석 · 런북 FB-1/FK-1 psql · FB-3 resume · FB-5 표식 · FB-6 15분 · FB-7 창 닫기) → **고침 2**(2026-12-07 — 컨트롤러 판단 BJ-15 V `ak-ip` 실행기 요청 줄만 분류 · 그 밖 표식 줄은 `INFO other-marker-lines`(FA-2) · BJ-16 LX8 `bootstrap_tokens` · BJ-17 X 첫 관문 `INFO now` · BJ-20 런북 실패 표 — 설계 「(② 전 — BJ-n)」 자리). 결정 정본은 설계 `../t080-design.md`(D7-1 – D7-9 · D9 L0–L19 · LX0–LX11 · §5-2 · §5-5)다. 이 문서는 **블록 글자 · 끝 줄 · 쓰임 · 하네스 결과의 정본**이다 — 런북 `docs/runbooks/bootstrap.md` §3 T080이 「정확한 글자는 블록 README」로 미룬 줄은 §4에 있다. **빌드 동안 라이브 실행 0** — Vault · 클러스터 · Cloudflare · GitHub 호출 0이고, 블록은 모의 하네스에서만 돌았다(실물 클립보드 · 콘솔 입력 · 레지스트리 쓰기 0). 라이브 결과의 자리는 build-notes 「## T080」 · 런북 §4 T080 기록 칸(커밋 ③)이다.

## 1. 파일

| 파일 | 블록 | 종류 | 줄 | 역할 |
|---|---|---|---|---|
| `r1-kv-judge.ps1` | R | 판정(운영자 · 창 D · 쓰기 0) | 316 | `kv/platform/authentik` 판정 — absent · present(키 셋 정확) · dead · 키 어긋남 · owner 경로 키 셋 · 모드 `JT_R1_EXPECT=purged`(정리 확인 — 키 {secret_key} · 옛 판 모두 destroyed — D7-2) |
| `w1-kv-seed.ps1` | W | 쓰기(운영자 · 창 D) | 332 | 세 값을 블록 RNG로 만들어 `kv put -cas=0`(JSON stdin) → 되읽기 SHA-256 · v1 · 응답 유실 재판정(D7-3) — bootstrap 두 값은 G1 전용(X2가 지운다 · LX9) |
| `rv1-pw-reveal.ps1` | RV | 꺼내기(운영자 · 창 D) | 257 | `bootstrap_password` 하나를 클립보드에 제외 형식 셋과 함께 잠시 올린다 — `done` 또는 120 s 뒤 비움(D7-3a) · 쓰임 L11(선택) · LX7(필수) |
| `s0-settings-judge.ps1` | S0 | 판정(운영자 · 창 D · GET만) | 469 | Authentik 버전 · 설정 · 토큰 · 서비스 연결 · OOBE 선점 · 이벤트 판정(`pre` · `post` — D7-4) · 쓰임 L9 · LX5 |
| `s1-settings-apply.ps1` | S1 | 쓰기(운영자 · 창 D) | 352 | 설정 PATCH 1회(보존 90일 · avatars · impersonation · 빈 `base_url`) → 되읽기(D7-5) · 쓰임 L9 |
| `p1-ip-probe.ps1` | P | 측정 `probe`만(운영자 · 창 D · Vault 0) | 233 | VD-T080-ip · akip — 표식 GET 1 + akadmin 실패 로그인 2(둘째 XFF) · 실행기 요청마다 질의 표식 `query=t080ip%3D<표식 12자><시도>`(D7-6 · C-30) |
| `v1-observe.ps1` | V | 관찰(에이전트 · agent-view · 비밀 0) | 1019 | `g1` · `g2` · `ip-probe` · `ip` · `x`(정리 관찰 — `prune-pending` · `pruned` · `purged`) · `ak-ip`(Authentik server 실행기 요청 줄 분류 · 그 밖 표식 줄 수 — D7-7 · BJ-15) |
| `x1-ak-cleanup.ps1` | X | 쓰기(운영자 · 창 D · Authentik API) | 492 | LX6 `revoke` 하나 — 토큰 목록 판정 → 정지점 → akadmin 세션 일괄 삭제 · 다시 본 수 0 → bootstrap 토큰 자기 삭제 → 같은 토큰 403 → `INFO revoked-at`(D7-7a) · 첫 관문 `STOP token-unrecognized`면 `INFO now`(BJ-17) |
| `x2-kv-purge.ps1` | X2 | 쓰기(운영자 · 창 D · Vault) | 494 | LX9 — 토큰 거부 확인 → `secret_key`만 같은 값으로 `kv put -cas=<n>` → 되읽기(해시 · `rollback` 정지점) → 옛 판 `kv destroy` · resume · `SKIP purged`(D7-7b) |
| `harness.ps1` | — | 모의 하네스 | 3021 | 블록 아홉을 이 프로세스 안에서 모의로만 돌린다(§6) |
| `README.md` | — | — | — | 이 문서 |

줄 수는 `wc -l` 실측(2026-12-07 · 빌드 4 고침 2 끝 — 고침 2에서 V +13 · X +7 · 하네스 +22 · X2 줄 수 그대로(글자만) · 그 밖 블록은 B2-3 끝과 같다). 블록 아홉의 sha256(앞 8자)과 줄 수는 커밋 ② 대상 목록과 같다. 하네스는 블록 규약 대상이 아니다(빈 줄 · 함수 정의가 있다).

### 블록 공통 규약(블록 글자에서 확인한 것 — 하네스 정적 관문 `ST-static-<블록>`과 같은 판정)

- **아홉 모두**: BOM · CR · TAB 0 · 빈 줄 0 · 첫 줄 `& {` · 최상위 문장 1개 · 끝 `}` + LF 1 · UTF-8 유효 · 파서 오류 0 · 본문 첫 문장 `Set-PSDebug -Off`(1곳) · 세션 고정(`$ErrorActionPreference = 'Stop'` · `$WarningPreference = 'Continue'` · `$PSNativeCommandUseErrorActionPreference = $false` · `$WhatIfPreference = $false` · `$ConfirmPreference = 'High'` · `$PSDefaultParameterValues = @{}` · `Set-StrictMode -Version 3.0`) · `try` / `finally` 하나(catch 0 — 예상 밖 예외는 `finally`가 `<접두> STOP error(<단계>)`를 낸 뒤 밖으로 나간다) · 출력은 `Write-Host` / `Write-Warning`뿐 · `finally` 마지막 문장 = `Write-Host $end`(끝 줄이 늘 마지막 줄) · 응답 · 로그에서 온 글자는 `\p{Cc}` → `?`(80자 — `$clean`) · `$Error`는 이 실행분만 `finally`가 지운다.
- **pwsh 7.5 관문**: 첫 판정 = `$PSVersionTable.PSVersion` 7.5 미만이면 `STOP pwsh-version`(아무것도 묻지 않는다 — 런타임으로 재현할 수 없어 하네스가 문장 꼴을 AST로 고정한다 · B2-3).
- **모듈 로깅 4키 가드 + 실효 확인**(t075 KB-2 · KB2-1 글자 그대로): 정책 키(`PowerShellCore\ModuleLogging` HKLM · HKCU + `UseWindowsPowerShellPolicySetting` = 1이면 `Windows\PowerShell\ModuleLogging` 둘) · `Import-Module` 셋 · `Get-Module` Utility · Security · Management의 `LogPipelineExecutionDetails` · Core 스냅인 · `powershell.config.json` 두 곳(값과 무관하게 낱말 `ModuleLogging` · 역슬래시-u가 보이면) — 켜졌거나 확인하지 못하면 `STOP module-logging`. `ConvertFrom-Json`보다, 값이 오가는 어떤 동작보다 먼저다.
- **판정과 쓰기를 나눈다**: 판정 = R(기본 · `purged`) · S0 · V `g1` · `g2` · `ip` · `x` · `ak-ip`(쓰기 0) / 쓰기 · 측정 = W · S1 · X · X2 · P `probe` · V `ip-probe` / 꺼내기 = RV. 판정 블록 · 모드는 `vault kv put` · PATCH · POST · DELETE · 표식 GET · 클립보드 값 올리기 코드 경로에 닿지 않는다(하네스 shim이 보면 FAIL). 운영자 쓰기의 앞뒤에는 따로 부르는 읽기 판정이 선다 — W는 R이, S1은 S0이, X `revoke` 앞은 S0 `post`(LX5)가, X2 앞뒤는 R 기본(LX9) · R `purged`(LX10)가 본다(설계 D9 규칙).
- **Vault에 로그인하는 블록(R · W · RV · S0 · S1 · X · X2 — P는 Vault 0)**: `~/.vault-token` 있으면 멈춤 · 창의 `VAULT_*`는 `VAULT_ADDR=http://127.0.0.1:18200`만 허용(그 밖 = 건드리지 않고 멈춤) · vault CLI 첫 해석 확인 · `vault status`(닿지 않으면 5 s 뒤 1회 · 미초기화 · sealed · unsealed인데 비 0 exit → 멈춤) → root 토큰(보안 입력 · 붙인 직후 클립보드 비움 · `hvs.` 꼴 아니면 Vault로 보내지 않는다) → `token lookup`(정책에 `root`) → 블록이 만든 `VAULT_ADDR` · `VAULT_TOKEN`만 `finally`가 지운다. S0 · S1 · RV · X는 kv 한 필드를 읽은 **바로 다음 동작**으로 `VAULT_TOKEN`을 지운다(t075 KB-4). X2는 토큰 거부 확인 GET 동안 `VAULT_TOKEN`을 env에서 빼고 되돌린다(root 토큰이 curl 자식 env에 0).
- **curl을 쓰는 블록(S0 · S1 · P · V · X · X2)**: env 가드(이름 끝 `_PROXY` · `SSLKEYLOGFILE` · `CURL_CA_BUNDLE` · `SSL_CERT_FILE` · `SSL_CERT_DIR` — 이름만 내고 멈춤) · `curl.exe` 첫 해석 = `Application` · 판 하한(S0 · S1 · X2 = 7.55 — `-H @-` · P · V · X = 7.84 — `%header{}`) · 첫 인자 `-q` · `--max-time 20` · 127.0.0.1 요청은 `--proto =http` · 공개 요청은 `--proto =https` · 자격 헤더는 `-H @-`(stdin)로만 · 127.0.0.1 요청에만(공개 URL에 `Authorization` = shim FAIL) · 본문은 임시 파일 → 판정 키만 → `finally` 삭제 · 공개 응답은 `cf-mitigated` · 429 · 52x를 판정 셋으로 먼저 가른다. X2의 Authentik 호출은 `http://127.0.0.1:<port>` version GET 1회뿐이다.
- **바이트 사본**(하네스가 AST로 뽑은 글자의 sha256을 대조 — 하나만 바뀌어도 빨강): `$clipCheck` = R · W · RV · S0 · S1 · X · X2 일곱 · S1 쓰기 전 확인 = S0 함수(`$http` · `$det` · `$verCheck` · `$apiGet` · `$settingsGet` · `$clean` · `$eq` · `$prop`) · X 앞부분 = S0 함수(`$eq` · `$has` · `$prop` · `$parseJson` · `$clean` · `$tilde` · `$readSecret` · `$http` · `$det` · `$verCheck` · `$apiGet` · `$num`) + `$stopWord` · X2 앞부분 = R · W 함수(위 일곱 + `$firstErr` · `$state` · `$sameSet` · R `$oldVers` · W `$sha`) + 토큰 거부 확인의 S0 `$http` · `$det` · P ↔ V 공용 일곱(`$pubReq` · `$edge` · `$mkMarker` · `$locPath` · `$eq` · `$prop` · `$clean`).

## 2. 블록 표

| 파일(블록) | 누가 | L-단계 | 창 | 전제 env(비밀 아님) | 하는 일 | 정지점(입력 순서) | 끝 줄(정상 · §4가 전체) |
|---|---|---|---|---|---|---|---|
| `r1-kv-judge.ps1`(R) | 운영자 | L2 · L4 · LX9(기본 — X2 바로 앞) · LX10(`purged`) | 창 C′(Vault 18200) · 창 D | 기본 = 없음 · LX10 = `JT_R1_EXPECT` = `purged` | kv 판정 — metadata → (살아 있으면) 키 이름만 → LIST 자식(정보) → owner 경로 키 셋 · `purged`면 키 {secret_key} · 판 ≥ 2 · 옛 판 모두 `destroyed` | root 토큰(보안 입력) | `r1=absent` · `r1=present(keys=bootstrap_password,bootstrap_token,secret_key, version=<n>)` · `r1=purged(keys=secret_key, version=<n>, destroyed=1-<n-1>)` |
| `w1-kv-seed.ps1`(W) | 운영자 | L3 | 창 C′ · 창 D | 없음 | R과 같은 판정 → absent일 때만 `seed` 뒤 RNG 60 · 48 · 36바이트 → `put -cas=0` → 되읽기 | ① root 토큰 ② `seed`(absent일 때만) | `w1=PASS kv/platform/authentik v1 keys=3 readback=match password=rng48`[` (response-lost — readback)`] · `w1=SKIP present` |
| `rv1-pw-reveal.ps1`(RV) | 운영자 | L11(선택) · LX7(필수) — 둘 다 LX9 전 | 창 C′ · 창 D | 없음 | `-field=bootstrap_password` 하나 → 꼴 48 → 클립보드(값 + 제외 형식 셋) → `done` 또는 120 s → 비움 → `Get-Clipboard` 빈 값 확인 | ① `reveal` ② root 토큰(클립보드 점검 뒤) · 끝 신호 `done`(정지점 아님 · 화면에 안 보임) | `rv=DONE cleared=<done\|timeout>` |
| `s0-settings-judge.ps1`(S0) | 운영자 | L9 `pre` · `post` · LX5 `post`(X 앞 마지막) | 창 C(Authentik `127.0.0.1:<port>`) · 창 C′ · 창 D | `JT_AK_PF_PORT` · `JT_S0_PHASE` = `pre` \| `post` · (첫 UI 로그인 뒤) `JT_S0_UI_LOGGED_IN` = `1` | GET만 — health · 버전 · 설정 · 토큰 · 서비스 연결 · OOBE 선점(akadmin · internal · `login` 이벤트) · 이벤트 분류 둘 | root 토큰 | `s0 <pre\|post> PASS`(정보 줄은 그 앞) |
| `s1-settings-apply.ps1`(S1) | 운영자 | L9(S0 `pre` PASS 뒤) | S0과 같다 | `JT_AK_PF_PORT` | 쓰기 전 확인(S0 함수 바이트 사본) → PATCH 1회(재시도 0) → 되읽기 | ① root 토큰 ② `apply` | `s1=PASS 3/3`[` (response-lost — readback)`](앞에 `INFO base_url=…`) |
| `p1-ip-probe.ps1`(P) | 운영자 | L16(정리 뒤 — Vault · 토큰 0) | 창 D만 | `JT_P1_MODE` = `probe` | 표식 GET 1 + akadmin 실패 로그인 2(둘째 `X-Forwarded-For: 198.51.100.23` — RFC 5737) · 실행기 URL마다 `?query=t080ip%3D<표식 12자><시도>` | `probe` | `p1 probe DONE marker=/__t080-ip-<영숫자 12> since=<yyyy-MM-ddTHH:mm:ssZ>` |
| `v1-observe.ps1`(V) | 에이전트(컨트롤러 — agent-view) | L1(`ip-probe` → `ip`) · L8(`g1`) · LX3 · LX5 · LX11(`x`) · L13 · L15(`g2`) · L16(`ip` → `ak-ip`) | 에이전트 셸(Vault · 클립보드 · 관리자 kubeconfig 0) | `KUBECONFIG` = agent-view 단일 파일 · `JT_V1_MODE` = `g1` \| `g2` \| `ip-probe` \| `ip` \| `x` \| `ak-ip` · `ip` · `ak-ip`는 + `JT_V1_MARKER` · `x`는 + `JT_V1_XPHASE` = `prune-pending` \| `pruned` \| `purged`(`purged`는 + `JT_V1_SINCE` · `JT_V1_XREV`) | §2 아래 줄 | 없음 | `v1 g1 PASS 9/9` · `v1 g2 PASS 5/5` · `v1 ip-probe DONE marker=/__t080-ip-<영숫자 12>` · `v1 ip marker-lines=<n> clienthost=<…> cf-connecting-ip=<…>` · `v1 x PASS <prune-pending\|pruned\|purged>` · 바로 앞 줄 `INFO other-marker-lines=<n>` → `v1 ak-ip lines=<n1>/<n2> try1=<…> try2-xff=<…>` |
| `x1-ak-cleanup.ps1`(X) | 운영자 | LX6(전제 LX5 `v1 x PASS pruned` · `s0 post PASS` · VD-T080-pf) | 창 C · 창 C′ · 창 D | `JT_AK_PF_PORT` · `JT_X1_MODE` = `revoke` | 앞부분(S0 사본) → 토큰 목록 판정 → 정지점 → akadmin 세션 `bulk_delete` → 다시 본 수 0 → 토큰 `DELETE` → 같은 토큰 version GET 403 → `revoked-at`(그 403의 `Date`) | ① root 토큰 ② `revoke` | 바로 앞 줄 `INFO revoked-at=<yyyy-MM-ddTHH:mm:ssZ>`[` (client-clock)`] → `x1 revoke PASS identifier=authentik-bootstrap-token sessions-deleted=<n> after=403(Token invalid/expired) others=<접두:수>`[` (response-lost — recheck)`] |
| `x2-kv-purge.ps1`(X2) | 운영자 | LX9(R 기본 바로 뒤 · LX8 psql `t` · `0` · `0`을 본 뒤에만 `purge`) | 창 C · 창 C′ · 창 D | `JT_AK_PF_PORT` | 키 셋 판정 → 토큰 거부 확인(version GET 403) → 자기 대조 → `put -cas=<n>` → 되읽기(판 · 키 · 해시 — 다르면 `rollback` 정지점) → 지우기 직전 재판정 → `kv destroy` → metadata 되읽기 | ① root 토큰 ② `purge` ③ (해시 다를 때만) `rollback` ④ `destroy` | 바로 앞 줄 `INFO put-at=<created_time>` → `x2=PASS kv/platform/authentik v<n+1> keys=secret_key readback=match destroyed=1-<n>`[` (response-lost — readback)`] · `x2=SKIP purged` |

- 실행 꼴(창 D — 설계 D7-1): `$env:<이름>='<값>'; pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t080-blocks\<파일>'` — 블록은 절대 경로로만 부른다(`<모노레포 절대 경로>` = 커밋 ②가 든 모노레포 체크아웃 · 상대 꼴은 창이 선 checkout · worktree의 블록을 돌린다 — 검토된 블록 = 커밋된 파일 · 블록 머리 주석의 「'<이 파일의 절대 경로>'」와 같은 뜻). env로 넘기는 것은 비밀 아닌 인자뿐이고, 비밀은 정지점에서만 받는다. 블록은 **새 프로세스로** 돌고(변수 · env가 프로세스와 함께 사라진다) 끝 줄 바로 위에 창 종료 체크리스트 한 줄을 낸다.
- 창 이름: 블록 R · W · RV 머리 주석의 「창 C」는 Vault port-forward(`18200:8200`)다. 블록 S0 · S1 · X · X2 머리 주석은 Authentik port-forward를 「창 C」(`--address 127.0.0.1 svc/authentik-server <port>:9000`), Vault port-forward를 「창 C′」로 적는다 — 런북 §3 T080 「창」 표가 둘을 한 표로 맞춘다.
- **쓰임(설계 D7-1 · C-14 · (r5c — UJ-1))**: S0 = L9 · LX5 · S1 = L9 · RV = L11 · LX7 · P = `probe`만(L16). **LX6 뒤에는 S0 · S1을 쓰지 않는다**(bootstrap 토큰이 Authentik에서 지워져 `STOP token-unrecognized`가 기대 — 보안 사건 아님 · LX9 뒤면 `FAIL kv-read(exit=<rc>)`) · **LX9 뒤에는 RV를 쓰지 않는다**(`rv=FAIL read(exit=<rc>)` — 클립보드 쓰기 0). 정리 뒤 관리 UI는 akadmin 새 비밀번호(운영자 비밀번호 관리자 — U-5)로 port-forward UI에 들어가고 끝에 로그아웃한다.
- **LX 차례(설계 D9 · §5-2 — 순서를 바꾸지 않는다)**: LX0 스냅샷 → LX1 관찰 → LX2 PR-D 머지 → LX3 V `x` `prune-pending` → LX4 운영자 ES 삭제 · Secret `NotFound` → LX5 V `x` `pruned` · S0 `post` → **LX6 X `revoke`** → **LX7 운영자 UI 비밀번호 교체**(RV → 보통 창 로그인 → 관리 인터페이스 akadmin 「Set password」 ← 비밀번호 관리자 생성기 값 → 그 창을 연 채 사생활 창 로그인 확인 → 두 창 로그아웃 → 클립보드 비움 — 블록 밖) → **LX8 운영자 psql**(`changed_after_revoke` = `t` · `akadmin_sessions` = `0` · `bootstrap_tokens` = `0` — BJ-16) → **LX9 R 기본 · X2** → LX10 R `purged` → LX11 V `x` `purged`. 차례를 지키는 것: env · ES → 토큰은 운영자(LX5 끝 줄을 본 뒤 LX6) · 토큰 → 비밀번호는 LX8 psql(교체 시각 > `revoked-at`) · 비밀번호 → Vault는 운영자(LX8 `t` · `0` · `0`을 본 뒤에만 `purge`) · 토큰 → Vault는 X2의 `STOP revoke-first`(블록).
- V 모드별: `g1` = ① Application `platform-authentik`(operation Running = WAIT · Failed/Error = FAIL · OutOfSync · Progressing = WAIT · 그 밖 health = FAIL) ② ExternalSecret 넷 Ready ③ Deployment 둘 Available(진행 기한 넘김 = FAIL — C-27) ④ 파드 구성 요소마다 1 · 재시작 수 · 이미지 digest(spec · imageID 둘 다 = `AK_IMAGE_PINS` 2026.11.0 값 `sha256:2621c13c…5398`) ⑤ 이벤트 수(PodSecurity > 0 = FAIL) ⑥ bootstrap 판정(건너뜀 문구 = 2026.11.0 `Instance is already setup, skipping` — 음성 판정이라 판 올림마다 새 판 원문으로 다시 대조 · R-26) ⑦ 로그 패턴 수(오류 여섯 — `base-url` 포함 · JIT 경고 수는 끝 줄 바로 앞 `INFO jit-disable-failed server=<n> worker=<n>`만 — 판정 0) ⑧ port-forward(`Start-Process kubectl port-forward --address 127.0.0.1` · 로컬 포트 동적 · `finally`가 Kill) → Setup 판정(`GET /` Location `/setup` = 30 s 뒤 1회 · `HEAD /setup` 200 = **20 s 뒤 1회 다시** · 그래도 200 = STOP setup-open — QJ-3) ⑨ health live · ready · 정보 `kubectl top` / `g2` = ① Traefik 관문(observedGeneration · updated = replicas = available · selector `matchLabels`로 고른 실행 파드 판 ≥ 3.7.18 · 종료 중 파드 = WAIT) → 관문 줄 `INFO gate traefik=<PASS|WAIT|FAIL> version=<v> pods=<n>` ② Ingress `authentik` host(없음 = `WAIT ingress-absent`) ③ – ⑤ 공개 `GET /`(302 · `/if/` · `/flows/`) · `HEAD /setup`(503) · `GET /-/health/live/`(200) · `cf-cache-status` 기록 / `ip-probe` = 표식 `GET https://auth.joshuatech.dev/__t080-ip-<12>` 정확히 1회(자격 0) / `ip` = `kubectl -n kube-system logs deploy/traefik --since=15m`을 메모리로만 → 표식 줄 1 = 분류 둘 · 0 = 60 s 뒤 1회 · 2 이상 = STOP / `x` = ① Application(operation Running 또는 `prune-pending`인데 Synced = WAIT이고 ②–⑤를 보지 않는다) ② ES 이름 집합 · Ready(②′ `purged` = `authentik-secret-key`의 `refreshTime` > `JT_V1_SINCE`(초 올림) — 아니면 60 s 뒤 1회 → `WAIT x-es-refresh(…)`) ③ Deployment 둘(롤아웃 끝 · 종료 중 파드 0 · `pod-template-hash` = 지금 ReplicaSet · env 이름 = `AK_ENV_NAMES` 일곱 · Secret `authentik-bootstrap` 참조 0 · `INFO revision server=<n> worker=<n>`) ③′ `purged` = 리비전 = `JT_V1_XREV`(Ordinal) ④ 새 worker 지금 컨테이너 로그(bootstrap 문구 · 블루프린트 오류 = 0) ⑤ Setup 판정(`g1` ⑧ 같은 함수) / `ak-ip` = `kubectl -n identity logs deploy/authentik-server --since=15m`을 메모리로만 → (BJ-15) 실행기 요청 줄(JSON `event`가 `/api/v3/flows/executor/`로 시작 + 인코딩 표식 `t080ip%3D<표식 12자><시도>`)만 그 줄의 최상위 `remote`로 분류(시도마다 하나 · 섞이면 STOP · 요청 줄 0 = 60 s 뒤 1회 → `unknown`) · 같은 표식의 그 밖 줄(2026.11.0 실패 로그인의 `Created Event` 줄 · JSON 아닌 줄 등)은 분류하지 않고 `INFO other-marker-lines=<n>`(수만). 모든 모드가 게이트(kubectl 첫 해석 · KUBECONFIG 단일 · 있는 파일 · `auth whoami` = agent-view)를 먼저 지난다.

## 3. 판정 셋 · 끝 줄 문법

- **판정 셋**(설계 D7-1 · P-9): `WAIT` = 과도 상태(Argo operation Running · Deployment Available=False · port-forward 「pod is not running」 · health 503 · Setup 캐시 · 이벤트 지연 · ES 다시 읽기 전 · 429 · Traefik 롤아웃 중 · Vault 닿지 않음) — 쓰기 0 · 정해진 간격 뒤 블록 안에서 최대 1회 다시 보고, 그래도면 끝 줄 WAIT(그 뒤는 사람이 다시 돌린다) / `FAIL` = 확정 실패(값이 계약과 다름 · 거부 · 52x · 읽기 실패) — 멈추고 보고 / `STOP` = 사람 판단(보안 사건 후보 · 모호 · 다음 단계 금지 — 토큰 미인식 · OOBE 선점 · 엣지 챌린지 `cf-mitigated` · 표식 섞임 · 경합 · 클립보드 켜짐 · 정지점 거부 · 예상 밖 예외 · `secret_key` 바뀜).
- **정상 끝 줄**은 블록마다 정한 꼴이다(`absent` · `present(…)` · `purged(…)` · `PASS` · `SKIP` · `DONE` · `marker-lines=…` · `lines=…`). 비정상 갈래의 끝 줄은 판정 셋만 쓴다 — 하네스가 모든 사례의 끝 줄을 블록별 문법(`$GRAMMAR`)으로 대조한다. `INFO` 줄은 끝 줄이 아니다(X `INFO revoked-at` · (고침 2 — BJ-17) X `INFO now`(첫 관문 `STOP token-unrecognized` 갈래) · X2 `INFO put-at` · V `INFO revision` · `INFO jit-disable-failed` · (BJ-15) V `INFO other-marker-lines`(`ak-ip` 분류 끝 줄)는 끝 줄 **바로 앞** 줄 — 운영자 · 컨트롤러가 다음 L-단계 인자로 글자 그대로 옮기거나 기록한다).
- **예외 하나**(설계 P-43 e): 블록 V `g1`의 두 `[env]` 갈래 — `[env] first-container-log-unavailable → S0` · `[env] first-pod-replaced → S0`. 첫 worker 컨테이너 로그를 못 읽거나 첫 파드가 교체됐을 때 bootstrap 판정을 블록 S0의 OOBE 선점 탐지로 넘긴다는 뜻이다(판정 셋도 PASS도 아니다). 같은 실행에 다른 찾음이 있으면 그 찾음의 끝 줄이 먼저다.
- **찾은 것이 여럿이면**(S0 · V): `STOP` → `FAIL` → `WAIT` 순으로 고른다(STOP이 FAIL · WAIT에 가려지지 않게). V `g2`의 관문 줄도 같은 규칙 — **L13은 관문 줄과 끝 줄을 함께 본다**(G2 전이라 끝 줄 `v1 g2 WAIT ingress-absent` + 관문 줄 `traefik=PASS`가 기대).
- 끝 줄은 늘 마지막 출력 줄이다(`finally`의 마지막 문장). Ctrl+C로 끊으면 `finally`의 출력이 보이지 않을 수 있다(about_Try_Catch_Finally — 정리는 그래도 돈다 · §5-4 #8).

## 4. 블록마다 끝 줄 전부(코드 글자 그대로 — `<…>` = 블록이 채우는 값)

### 4.1 R(`r1-kv-judge.ps1`)

- 정상: `r1=absent` · `r1=present(keys=bootstrap_password,bootstrap_token,secret_key, version=<n>)` · (LX10 — `JT_R1_EXPECT=purged`) `r1=purged(keys=secret_key, version=<n>, destroyed=1-<n-1>)`(n = 2면 `1-1`)
- 인자: `r1=FAIL arg(JT_R1_EXPECT)`(값은 `purged` 하나 · Ordinal · 클립보드 점검 · 정지점 앞)
- 창 · 전제: `r1=STOP pwsh-version` · `r1=STOP module-logging` · `r1=STOP clipboard-history-on` · `r1=STOP clipboard-sync-on` · `r1=STOP clipboard-unreadable`
- Vault: `r1=STOP vault-token-file` · `r1=STOP vault-env` · `r1=STOP vault-cli-missing` · `r1=WAIT vault-unreachable` · `r1=STOP vault-uninitialized` · `r1=STOP vault-sealed` · `r1=STOP vault-status` · `r1=STOP input-empty(root-token)` · `r1=STOP token-form` · `r1=STOP token-lookup` · `r1=STOP token-not-root`
- 판정(기본): `r1=STOP read-error(metadata)`(재시도 없음) · `r1=STOP dead(version=<n>)` · `r1=STOP read-error(kv-get)` · `r1=STOP present-unexpected`(키 {secret_key}도 — W 공유) · `r1=STOP owner-keys`
- 판정(`purged`): `r1=STOP not-purged(keys=3)`(정리 전 · 되살아남) · `r1=STOP present-unexpected`(키 셋 {secret_key} 아님 · 판 1) · `r1=STOP read-error(metadata)`(옛 판 metadata) · `r1=STOP purged-incomplete(version=<k>)`(옛 판 soft delete만 · 살아 있음 · 항목 없음 — undelete로 bootstrap 값이 되살아날 수 있다) · `r1=STOP absent-unexpected`(경로 없음 — W로 다시 시드하지 않는다)
- 예상 밖: `r1=STOP error(<단계>)` — 단계 = `start` · `module-logging` · `args` · `clipboard` · `vault` · `root-token` · `judge`
- 다음: `absent` → 블록 W / `present` → W 없이 L5(LX9면 → X2) / `purged` → LX11 / `STOP` → 멈추고 사람 판정(덮어쓰지 않는다)

### 4.2 W(`w1-kv-seed.ps1`)

- 정상: `w1=PASS kv/platform/authentik v1 keys=3 readback=match password=rng48` · 응답 유실 뒤 되읽기로 이 실행의 값임을 확인하면 끝에 ` (response-lost — readback)` · `w1=SKIP present`(이미 v<n> · 키 셋 정확 — 쓰기 0)
- 창 · 전제 · Vault: R과 같은 열넷 — `w1=STOP pwsh-version` · `w1=STOP module-logging` · `w1=STOP clipboard-<history-on|sync-on|unreadable>` · `w1=STOP vault-token-file` · `w1=STOP vault-env` · `w1=STOP vault-cli-missing` · `w1=WAIT vault-unreachable` · `w1=STOP vault-uninitialized` · `w1=STOP vault-sealed` · `w1=STOP vault-status` · `w1=STOP input-empty(root-token)` · `w1=STOP token-form` · `w1=STOP token-lookup` · `w1=STOP token-not-root`
- 판정(쓰기 0): `w1=STOP read-error(metadata)` · `w1=STOP dead(version=<n>)` · `w1=STOP read-error(kv-get)` · `w1=STOP present-unexpected`
- 쓰기: `w1=STOP aborted(seed)` · `w1=STOP rng` · `w1=STOP rng-form` · `w1=FAIL put-rejected(not-written)` · `w1=STOP unconfirmed` · `w1=STOP race` · `w1=STOP readback-unread` · `w1=FAIL readback(keys)` · `w1=FAIL readback(hash)` · `w1=FAIL readback(version)`
- 예상 밖: `w1=STOP error(<단계>)` — 단계 = `start` · `module-logging` · `clipboard` · `vault` · `root-token` · `judge` · `seed` · `rng` · `put` · `readback`

### 4.3 RV(`rv1-pw-reveal.ps1`)

- 정상: `rv=DONE cleared=done` · `rv=DONE cleared=timeout`(120 s)
- 창 · 전제: `rv=STOP pwsh-version` · `rv=STOP module-logging` · `rv=STOP aborted(reveal)`(Vault 호출 0 · 클립보드 쓰기 0) · `rv=STOP clipboard-<history-on|sync-on|unreadable>` · `rv=FAIL apartment(<MTA|Unknown>)`(STA 아님 — Vault 호출 0)
- Vault: R과 같은 열하나(`rv=` 접두 — `vault-token-file` … `token-not-root`)
- 꺼내기: `rv=FAIL read(exit=<rc>)`(LX9 뒤 기대 — 키가 없다 · 클립보드 쓰기 0) · `rv=FAIL form`(한 줄 아님 · 48자 base64url 아님 — 클립보드 쓰기 0) · `rv=FAIL clipboard-write`(쓰기 예외 — `finally`가 비운다)
- 예상 밖: `rv=STOP error(<단계>)` — 단계 = `start` · `module-logging` · `reveal` · `clipboard` · `vault` · `root-token` · `read` · `clipboard-write` · `wait` · `clear`
- 화면 줄: 비운 뒤 `Get-Clipboard`가 빈 값이 아니면 한 번 더 비우고 `WARN`

### 4.4 S0(`s0-settings-judge.ps1`)

접두 `s0 <단계> ` — 단계 = `pre` · `post`(`JT_S0_PHASE`가 둘 다 아니면 `-`).

- 정상: `s0 pre PASS` · `s0 post PASS` — 정보 줄(그 앞): `INFO version GET status=<code>(VD-T080-oobe 기록)` · `INFO version_current=<v>` · `INFO settings event_retention=<v> · avatars=<v> · impersonation=<v> · base_url=<v>` · `INFO tokens=<n> bootstrap(intent=<v>, expiring=<v>) others=<접두:수,…> managed=<n>` · `INFO service_connections=<n>` · `INFO oobe=clear(akadmin email=match active=true internal=<n> login=<0|ui-logged-in>)`(세 GET이 모두 PASS일 때만) · 표식이 켜져 있으면 `INFO login=<n>(…)` · `INFO events total=<n> newest=<d90|d365|other(<n>d)|other(none)|other(unparsed)|other(unread)> events_365d=<n|≥5000|unknown>` · `post`에서 `newest`가 30 s 뒤에도 `d90`이 아니면 `INFO newest=<분류> — VD-T080-retention 의 이 출력만 보류한다(…· FAIL 아님)`(2026.11.0 설정 캐시 — 프로세스별 · 따로 기다리지 않는다)
- 인자 · 전제: `s0 - FAIL arg(JT_S0_PHASE)` · `s0 <단계> STOP pwsh-version` · `STOP module-logging` · `FAIL arg(JT_AK_PF_PORT)` · `FAIL arg(JT_S0_UI_LOGGED_IN)`(값은 `1`만 · Ordinal) · `STOP curl-env` · `STOP curl-missing` · `STOP curl-not-application` · `STOP curl-version`(7.55) · `STOP clipboard-<history-on|sync-on|unreadable>`
- Vault: R과 같은 열하나 · `s0 <단계> FAIL kv-read(exit=<rc>)`(LX9 뒤 기대 — 키 없음) · `s0 <단계> FAIL bootstrap-token-form`(64자 base64url 아님 — 보내지 않음)
- 판정 1(health): `WAIT port-forward-not-running`(curl 7 — 10 s 뒤 1회) · `FAIL health(curl-exit=<rc>)` · `WAIT health(503)` · `FAIL health 기대 200 실제 <code>`
- 판정 2(version — 토큰 인식 관문): `STOP token-unrecognized`(401 · 403 — 본문을 보지 않는다 · G2 금지 · **LX6 뒤 기대**) · `WAIT port-forward-not-running` · `FAIL version(curl-exit=<rc>)` · `FAIL path`(404) · `FAIL version 기대 200 실제 <code>` · `FAIL version(unparsed)` · `FAIL version_current 기대 2026.11.0 실제 <v>`
- 판정 3–7의 GET(`$apiGet`): `STOP token-unrecognized`(403 + detail = `Token invalid/expired` Ordinal) · `WAIT port-forward-not-running` · `FAIL get(curl-exit=<rc>)` · `FAIL permission`(403 다른 detail — 본문 출력 0) · `FAIL permission(unparsed)` · `FAIL path` · `FAIL get 기대 200 실제 <code>` · `FAIL get(unparsed)`
- 판정 4 · 5: `STOP tokens(paged)`(100개 넘음) · `STOP bootstrap-token(count=<n>)` · `STOP bootstrap-token(intent)` · `STOP bootstrap-token(expiring)` · `FAIL service_connections 기대 0 실제 <n>`
- 판정 6(OOBE 선점): `STOP oobe-preempted?`(akadmin 정확히 1 · email = `contact@joshuatech.dev` · is_active · internal = {akadmin} · 표식 없으면 `login` = 0 — 어긋난 항목 이름만 · 값 0)
- `post` 설정: `FAIL event_retention 기대 days=90 실제 <v>` · `FAIL avatars 기대 initials 실제 <v>` · `FAIL impersonation 기대 false 실제 <v>` · `FAIL base_url 기대 https://auth.joshuatech.dev 실제 <v>`
- 예상 밖: `s0 <단계> STOP error(<단계>)` — 단계 = `start` · `module-logging` · `args` · `curl` · `clipboard` · `vault` · `root-token` · `kv-read` · `judge`
- 시스템 정보 GET은 없다(그 응답이 요청 헤더 — `Authorization: Bearer` 포함 — 를 되돌린다 · R-28 · QJ-7′). 블록 아홉의 소스 어디에도 그 경로 문자열이 없다(하네스 `ST-adminsys`).

### 4.5 S1(`s1-settings-apply.ps1`)

- 정상: `s1=PASS 3/3`(앞에 `INFO base_url=<v>`) · 응답 유실(curl 52 · 56 · 28) 뒤 GET 되읽기 일치면 `s1=PASS 3/3 (response-lost — readback)`
- 인자 · 전제: `s1=STOP pwsh-version` · `s1=STOP module-logging` · `s1=FAIL arg(JT_AK_PF_PORT)` · `s1=STOP curl-env` · `s1=STOP curl-missing` · `s1=STOP curl-not-application` · `s1=STOP curl-version` · `s1=STOP clipboard-<history-on|sync-on|unreadable>`
- Vault: R과 같은 열하나 · `s1=FAIL kv-read(exit=<rc>)`(LX9 뒤 기대) · `s1=FAIL bootstrap-token-form`
- 쓰기 전 확인(쓰기 0): `s1=STOP token-unrecognized`(LX6 뒤 기대) · `s1=WAIT port-forward-not-running` · 버전 GET의 그 밖 = `s1=FAIL <S0 판정 2의 FAIL 분류>`(`version_current 기대 2026.11.0 실제 <v>` 포함) · 설정 GET의 그 밖 = `s1=FAIL <S0 판정 3–7의 FAIL 분류>`
- 정지점: `s1=STOP aborted(apply)`(PATCH 0)
- PATCH(1회 · 재시도 0): `s1=WAIT port-forward-not-running` · `s1=FAIL patch(curl-exit=<rc>)` · `s1=FAIL rejected(400)` · `s1=STOP token-unrecognized` · `s1=FAIL rejected(403-unparsed)` · `s1=FAIL rejected(403)` · `s1=FAIL rejected(<code>)`
- 되읽기: `s1=STOP token-unrecognized` · `s1=WAIT port-forward-not-running` · `s1=FAIL readback(<분류>)` · `s1=FAIL event_retention 기대 days=90 실제 <v>` · `s1=FAIL avatars 기대 initials 실제 <v>` · `s1=FAIL impersonation 기대 false 실제 <v>` · `s1=FAIL base_url 기대 https://auth.joshuatech.dev 실제 <v>`(빈 `base_url`을 PATCH에 넣었을 때만 — 2026.11.0은 빈 값을 400으로 거부해 사실상 닿지 않는다)
- 예상 밖: `s1=STOP error(<단계>)` — 단계 = S0의 여덟 + `pre-check` · `apply` · `patch` · `readback`

### 4.6 P(`p1-ip-probe.ps1`)

접두 = `p1 probe` · 모드 인자 오류는 `p1 -`.

- 정상: `p1 probe DONE marker=/__t080-ip-<영숫자 12> since=<yyyy-MM-ddTHH:mm:ssZ>`(since = 첫 요청 30 초 전 · 표식 12자는 실행기 질의 표식과 같은 값 — V `ip` · `ak-ip`의 `JT_V1_MARKER`로 그대로)
- 인자 · 전제: `p1 - FAIL arg(JT_P1_MODE)`(값은 `probe` 하나 — 옛 `judge`도 FAIL) · `p1 probe STOP pwsh-version` · `STOP module-logging` · `STOP curl-env` · `STOP curl-missing` · `STOP curl-not-application` · `STOP curl-version`(7.84)
- `probe`: `p1 probe STOP aborted(probe)`(공개 요청 0) · 표식 GET = `p1 probe FAIL marker(curl-exit=<rc>)` · `STOP edge-blocked` · `WAIT rate-limited` · `FAIL origin-52x(<code>)` · `FAIL marker(<code>)`(404 아님) · 실패 로그인(실행기) = `p1 probe FAIL executor(curl-exit=<rc>)` · `STOP edge-blocked` · `WAIT rate-limited` · `FAIL origin-52x(<code>)` · `STOP executor(redirect)` · `FAIL executor(<code>)` · `FAIL executor(unparsed)` · `FAIL executor(access-denied)` · `STOP executor(not-rejected)` · `FAIL executor(uid-rejected)` · `FAIL executor(component)` · `FAIL executor(loop)` — 어느 것이든 남은 요청 0(다시 돌리면 표식부터 새로)
- 예상 밖: `p1 probe STOP error(<단계>)` — 단계 = `start` · `module-logging` · `args` · `curl` · `probe-stop` · `probe`
- 없는 것: `judge` 모드 · Vault · 클립보드 점검 · 비밀 입력(U-6 (가) — 정적 관문이 강제한다).

### 4.7 V(`v1-observe.ps1`)

접두 = `v1 g1` · `v1 g2` · `v1 ip-probe` · `v1 ip` · `v1 x` · `v1 ak-ip` · 모드 인자 오류는 `v1 -`.

- 정상: `v1 g1 PASS 9/9` · `v1 g2 PASS 5/5` · `v1 ip-probe DONE marker=/__t080-ip-<영숫자 12>` · `v1 ip marker-lines=<0|1> clienthost=<private|public|unknown> cf-connecting-ip=<present|absent|unknown>` · `v1 x PASS <prune-pending|pruned|purged>`(바로 앞 줄 `INFO revision server=<n> worker=<n>` — LX5의 이 줄 값이 LX11 `JT_V1_XREV`) · `v1 ak-ip lines=<n1>/<n2> try1=<forged|private|public|unknown> try2-xff=<forged|private|public|unknown>`(바로 앞 줄 `INFO other-marker-lines=<n>` — (고침 2 — BJ-15) `<n1>` · `<n2>` = 시도마다 실행기 요청 줄 수 · `<n>` = 같은 표식이 든 그 밖 줄의 수(2026.11.0 실패 로그인 `Created Event` 줄 등 — 분류 0 · 마지막 읽기))
- 예외(g1만 — §3): `[env] first-container-log-unavailable → S0` · `[env] first-pod-replaced → S0`
- 인자 · 게이트: `v1 - FAIL arg(JT_V1_MODE)` · `v1 <ip|ak-ip> FAIL arg(JT_V1_MARKER)` · `v1 x FAIL arg(JT_V1_XPHASE)` · `v1 x FAIL arg(JT_V1_SINCE)`(꼴 = `yyyy-MM-ddTHH:mm:ss[.소수 1–9]Z` · 0 아닌 소수가 있으면 초 올림) · `v1 x FAIL arg(JT_V1_XREV)`(꼴 = `server=<n> worker=<n>` — 공백 하나 · 쉼표 꼴 FAIL) · `<접두> STOP pwsh-version` · `STOP module-logging` · (`ip` · `ak-ip` 밖) `STOP curl-env` · `STOP curl-missing` · `STOP curl-not-application` · `STOP curl-version`(7.84) · `STOP kubectl-missing` · `STOP kubectl-not-application` · `STOP kubeconfig-unset` · `STOP kubeconfig-not-single` · `STOP kubeconfig-missing` · `STOP whoami-failed` · `STOP not-agent-view`(이름 · 경로 값 출력 0)
- `ip-probe`: `v1 ip-probe FAIL marker(curl-exit=<rc>)` · `STOP edge-blocked` · `WAIT rate-limited` · `FAIL origin-52x(<code>)` · `FAIL marker(<code>)`
- `ip`: `v1 ip FAIL logs(traefik)` · `v1 ip STOP marker-mixed(<n>)`
- `ak-ip`: `v1 ak-ip FAIL logs(authentik-server)`(첫 읽기 · 60 s 뒤 두 번째) · `v1 ak-ip STOP ak-ip-mixed(try<1|2>)`(한 시도의 실행기 요청 줄 분류가 하나로 모이지 않는다 — 분류 · 수만 출력 · `INFO other-marker-lines`는 그 STOP 안내 줄 앞 · `Created Event` 등 그 밖 표식 줄은 섞임 판정에 들지 않는다 — BJ-15)
- `g2` 찾음: `FAIL traefik-get` · `FAIL traefik-selector(matchExpressions)` · `FAIL traefik-selector(none)` · `WAIT traefik-rollout` · `FAIL traefik-pods-get` · `FAIL traefik-pods(0)` · `WAIT traefik-terminating` · `FAIL traefik-version(unparsed)` · `WAIT traefik-version(pending)` · `FAIL traefik-version(<v>)` · `FAIL ingress-get` · `WAIT ingress-absent` · `FAIL ingress-host` · `FAIL public-<root|setup|live>(curl-exit=<rc>)` · `STOP edge-blocked` · `WAIT rate-limited` · `FAIL origin-52x(<code>)` · `FAIL public-root(<code>)` · `STOP oobe-open` · `FAIL public-root-location` · `STOP setup-open` · `FAIL public-setup(<code>)` · `WAIT public-live(503)` · `FAIL public-live(<code>)` — 방어 `v1 g2 FAIL internal(<n>/5)`
- `g1` 찾음: ① `FAIL argo-get` · `WAIT argo-operation-running` · `FAIL argo-operation(<phase>)` · `WAIT argo-sync(<status>)` · `WAIT argo-health(Progressing)` · `FAIL argo-health(<status>)` ② `FAIL es-get` · `FAIL es-missing(<이름>)` · `FAIL es-not-ready(<이름>)` ③ `FAIL deployments-get` · `FAIL deployment-missing(<이름>)` · `FAIL deployment-progress-deadline(<이름>)` · `WAIT deployment-unavailable(<이름>)` ④ `FAIL pods-get` · `WAIT pods(<server|worker>=<n>)` · `FAIL image-digest(<server|worker>)` ⑤ `FAIL events-get` · `FAIL pod-security(<n>)` ⑥ `FAIL replicasets-get` · `FAIL worker-revision(unknown)` · `FAIL logs(worker)` · `STOP oobe-preempted` · `FAIL bootstrap-blueprint-invalid` · `FAIL bootstrap-apply-failed` · `FAIL bootstrap-not-started` · `WAIT bootstrap-pending` ⑦ `FAIL logs(<server|worker>)` · `FAIL log-pattern(<db-permission|db-extension|blueprint-error|tls|kube-api|base-url>)` ⑧ `WAIT port-forward-pod-not-running` · `FAIL port-forward(exit)` · `FAIL port-forward(no-forwarding-line)` · `WAIT port-forward-not-running` · `FAIL root(curl-exit=<rc>)` · `FAIL root(<code>)` · `STOP oobe-open` · `FAIL root-location` · `FAIL setup(curl-exit=<rc>)` · `STOP setup-open`(다시 본 HEAD도 200일 때만) · `FAIL setup(<code>)`(다시 본 응답으로) ⑨ `WAIT health-<live|ready>(503)` · `FAIL health-<live|ready>(<code>)` · `FAIL health-<live|ready>(curl-exit=<rc>)` — 방어 `v1 g1 FAIL internal(<n>/9)`
- `x` 찾음: ① `FAIL argo-get` · `WAIT argo-operation-running` · `FAIL argo-operation(<Failed|Error>)` · `WAIT argo-health(Progressing)` · `FAIL argo-health(<status>)` · `WAIT argo-sync(Synced)`(`prune-pending` — PR-D 미반영) · `FAIL argo-outofsync(<kind>/<이름>)` · `WAIT argo-sync(OutOfSync)`(OutOfSync인데 대상 0) · `WAIT argo-sync(<status>)` ② `WAIT x-es-refresh(authentik-secret-key)` · `FAIL es-get` · `FAIL es-present(authentik-bootstrap)` · `FAIL es-unexpected(<이름>)` · `FAIL es-missing(<이름>)` · `FAIL es-not-ready(<이름>)` ③ `FAIL deployments-get` · `FAIL replicasets-get` · `FAIL pods-get` · `FAIL deployment-missing(<이름>)` · `WAIT x-rollout(<이름>)`(롤아웃 · 종료 중 파드 · 옛 `pod-template-hash` · 지금 ReplicaSet 못 찾음) · `FAIL x-env(<이름>)` · `FAIL x-ref(<이름>)` ③′ `FAIL x-revision(<server|worker>)` ④ `FAIL logs(worker)` · `FAIL x-log(<bootstrap-start|instance-already-setup|blueprint-invalid|bootstrap-apply-failed|blueprint-error>)` ⑤ port-forward · Setup 판정의 `g1` ⑧ 분류 — 방어 `v1 x FAIL internal(<n>/5)`
- 예상 밖: `<접두> STOP error(<단계>)` — 단계 = `start` · `module-logging` · `args` · `curl` · `gate` · `ip-probe` · `ip` · `ak-ip` · `x` · `g2` · `g1`
- 관문 줄(g2): `INFO gate traefik=<PASS|WAIT|FAIL> version=<v|?> pods=<n>` — 끝 줄과 함께 본다(§3).

### 4.8 X(`x1-ak-cleanup.ps1`)

접두 = `x1 revoke` · 모드 인자 오류는 `x1 -`(`x1 <모드> …`의 모드는 `revoke` 하나).

- 정상: 바로 앞 줄 `INFO revoked-at=<yyyy-MM-ddTHH:mm:ssZ>`(그 403 응답의 `Date` 헤더 — 서버 시계 · `InvariantCulture`) 또는 `INFO revoked-at=<yyyy-MM-ddTHH:mm:ssZ> (client-clock)`(헤더 없음 · IMF-fixdate 아님 — 블록 시계 · PASS 그대로) → `x1 revoke PASS identifier=authentik-bootstrap-token sessions-deleted=<n> after=403(Token invalid/expired) others=<접두:수>` · 응답 유실 뒤 다시 본 GET 403이면 끝에 ` (response-lost — recheck)`. 그 앞 정보 줄 = `INFO tokens before=<n> others=<접두:수>` · `INFO sessions akadmin=<n>(수만 …)` · (n ≥ 1이면) `INFO sessions bulk_delete deleted=<n|unknown>(정보)`
- 인자 · 전제: `x1 - FAIL arg(JT_X1_MODE)`(없앤 옛 값 `rotate` 포함 · Ordinal) · `x1 revoke STOP pwsh-version` · `STOP module-logging` · `FAIL arg(JT_AK_PF_PORT)` · `STOP curl-env` · `STOP curl-missing` · `STOP curl-not-application` · `STOP curl-version`(7.84) · `STOP clipboard-<history-on|sync-on|unreadable>`
- Vault: R과 같은 열하나(`x1 revoke` 접두) · `x1 revoke FAIL kv-read(exit=<rc>)`(LX9 뒤 — 키 없음) · `x1 revoke FAIL bootstrap-token-form`
- 앞부분(S0 사본 — 쓰기 0): ① `WAIT port-forward-not-running` · `FAIL health(curl-exit=<rc>)` · `WAIT health(503)` · `FAIL health 기대 200 실제 <code>` ② `STOP token-unrecognized`(정리 전이면 보안 사건 후보 · 다시 돌린 것이면 기대 — 앞 실행이 토큰을 지웠다 · (고침 2 — BJ-17) 이 갈래만 끝 줄 바로 앞 `INFO now=<yyyy-MM-ddTHH:mm:ssZ> (client-clock)`(블록 시계 · `InvariantCulture` — `revoked-at` 대체 꼴과 같다) — 앞 실행이 DELETE 204 뒤 거부 확인만 실패했으면(`FAIL recheck(…)`) LX8 `<revoked-at>` = 이 값(표지는 빼고) · ③ · 1 · 2a · 3의 `STOP token-unrecognized`에는 없다) · `WAIT port-forward-not-running` · `FAIL <S0 판정 2의 FAIL 분류>`(`version_current 기대 2026.11.0 실제 <v>` 포함) ③ `STOP token-unrecognized` · `WAIT port-forward-not-running` · `FAIL <S0 판정 3–7의 FAIL 분류>` · `STOP akadmin-unexpected`(정확히 1 · username · email · is_active · type internal · pk — 어긋난 항목 이름만)
- 1 토큰 목록: `STOP token-unrecognized` · `WAIT port-forward-not-running` · `FAIL <판정 GET 분류>` · `STOP tokens(paged)` · `STOP bootstrap-token(count=<n>)` · `STOP bootstrap-token(intent)` · `STOP bootstrap-token(expiring)` · `STOP tokens-unexpected(<접두:수>)`(`ak-outpost` managed 밖 — 정리 전에 누가 만들었다)
- 2 정지점: `x1 revoke STOP aborted(revoke)`(세션 · 토큰 삭제 0)
- 2a 세션: `STOP token-unrecognized` · `WAIT port-forward-not-running` · `FAIL <판정 GET 분류>` · `FAIL sessions-count(unparsed)` · `FAIL sessions-delete(curl-exit=<rc>)` · `FAIL sessions-delete(<code>)` · `FAIL sessions-remain(<m>)` — 어느 것이든 토큰 삭제 0 · 다시 돌려도 된다
- 3 토큰 DELETE: `WAIT port-forward-not-running`(curl 7 — 보내지 못했다) · `FAIL delete(curl-exit=<rc>)`(52 · 56 · 28 밖) · `STOP token-absent`(404) · `STOP token-unrecognized`(401 · 403) · `FAIL delete(<code>)`
- 4 거부 확인: `FAIL recheck(curl-exit=<rc>)` · `FAIL delete-not-done`(응답 유실 뒤 200 — 다시 돌려도 된다) · `STOP held-token-still-valid`(204 뒤 200 — 사람 판단 · G2 금지) · `FAIL recheck(<code>)`(403 detail 대조 어긋남 · 401 · 그 밖)
- 예상 밖: `x1 <revoke|-> STOP error(<단계>)` — 단계 = `start` · `module-logging` · `args` · `curl` · `clipboard` · `vault` · `root-token` · `kv-read` · `pre-check` · `tokens` · `revoke` · `sessions` · `delete` · `recheck`
- 없는 것(UJ-1): 모드 `rotate` · 비밀번호 바꾸기 API · 클립보드 값 올리기 · 교체 시각 인자 · `STOP rotate-first` · `rotated-at`(하네스 `ST-x1-norotate`가 소스 글자로 지킨다).

### 4.9 X2(`x2-kv-purge.ps1`)

접두 = `x2=`.

- 정상: 바로 앞 줄 `INFO put-at=<새 판의 metadata created_time>`(resume이면 지금 판의 created_time — LX11 `JT_V1_SINCE`로 글자 그대로 · 꼴이 V 꼴이 아니면 PASS 그대로 + 경고 줄) → `x2=PASS kv/platform/authentik v<n+1> keys=secret_key readback=match destroyed=1-<n>` · 응답 유실 뒤 되읽기로 이 실행의 값이면 끝에 ` (response-lost — readback)` · `x2=SKIP purged`(이미 정리됨 — 쓰기 0 · HTTP 0)
- 인자 · 전제: `x2=STOP pwsh-version` · `x2=STOP module-logging` · `x2=FAIL arg(JT_AK_PF_PORT)` · `x2=STOP curl-env` · `x2=STOP curl-missing` · `x2=STOP curl-not-application` · `x2=STOP curl-version`(7.55) · `x2=STOP clipboard-<history-on|sync-on|unreadable>`
- Vault: R과 같은 열하나(`x2=` 접두)
- 경로 판정: `x2=STOP read-error(metadata)` · `x2=STOP absent-unexpected` · `x2=STOP dead(version=<n>)` · `x2=STOP read-error(kv-get)`(읽기 실패 · metadata 판과 다름) · `x2=STOP present-unexpected`(키 셋 · {secret_key} 판 1)
- 토큰 거부 확인(세 키일 때): `x2=FAIL bootstrap-token-form` · `x2=WAIT port-forward-not-running` · `x2=FAIL revoke-check(curl-exit=<rc>)` · `x2=STOP revoke-first`(version GET 200 — 토큰이 아직 산다 · LX6을 먼저 · 쓰기 0) · `x2=FAIL revoke-check(<code>)`
- 쓰기 · 되읽기: `x2=STOP aborted(purge)`(정지점 안내 「LX8 psql 이 t · 0 · 0 인 것을 본 뒤에만」 — (고침 2 — BJ-16) 그 앞 안내 줄 = `t · 0 · 0(changed_after_revoke · akadmin_sessions · bootstrap_tokens)` · `bootstrap_tokens ≥ 1 이면 멈추고 사용자`) · `x2=FAIL self-check`(보낼 JSON의 해시 ≠ 읽은 값 — 쓰기 0) · `x2=FAIL put-rejected(not-written)` · `x2=STOP unconfirmed` · `x2=STOP readback-unread` · `x2=FAIL readback(keys)`
- `rollback`(되읽기 해시 다름 — R-24): `x2=STOP secret-key-changed(not-rolled-back)` · `x2=STOP secret-key-changed(rollback-failed)` · `x2=STOP secret-key-changed(rolled-back=v<n+2>)` — 어느 것이든 destroy 0 · 즉시 사람 판단
- 정리 · resume: `x2=SKIP purged` · `x2=STOP secret-key-diverged(version=<k>)`(옛 판 `secret_key` 해시가 지금 판과 다르거나 읽을 수 없다 — destroy 0) · `x2=STOP changed-before-destroy`(정지점을 기다리는 사이 바뀜) · `x2=STOP aborted(destroy)` · `x2=FAIL readback(destroy)`
- 예상 밖: `x2=STOP error(<단계>)` — 단계 = `start` · `module-logging` · `args` · `curl` · `clipboard` · `vault` · `root-token` · `judge` · `revoke-check` · `purge` · `put` · `readback` · `rollback` · `purged-check` · `destroy-plan` · `destroy`
- 쓰지 않는 것: `kv metadata delete` · `kv patch`(하네스 shim이 보면 FAIL) · bootstrap 값의 해시 계산(`secret_key`만 — 정적 관문).

## 5. 클립보드 규칙

- **점검 공통 함수 `$clipCheck`**(설계 D7-1 · P-46 · §5-4 #5 · #6): 블록 R · W · RV · S0 · S1 · X · X2 일곱이 **같은 바이트**로 갖고(하네스 sha256 대조 — 하나만 바뀌어도 일곱 모두 빨강) root 토큰 정지점 · Vault 호출보다 **먼저** 부른다(RV는 `reveal` 뒤 · root 토큰 앞). P · V는 토큰을 받지 않아 부르지 않는다. 읽기만 한다(정확한 값 이름 · DWORD만 · 레지스트리 쓰기 0):
  - 기록 · 동기화 각각 정책 값(`HKLM\SOFTWARE\Policies\Microsoft\Windows\System`의 `AllowClipboardHistory` · `AllowCrossDeviceClipboard`)이 있으면 정책이 이긴다 — 0 = 꺼짐 확정(`INFO clipboard-<history|sync>=policy-off`) · 1 = 사용자 값으로.
  - 사용자 값(`HKCU\Software\Microsoft\Clipboard`): 기록 = `EnableClipboardHistory` · 기기 간 동기화 = `EnableCloudClipboard` · `CloudClipboardAutomaticUpload`(**문서가 없는 추론 후보** — 운영자 PC에서 두 이름 모두 값이 없어 이름을 확인하지 못했다).
  - 1 = 켜짐 → `STOP clipboard-<history|sync>-on` · 0 = 꺼짐 · 키 없음 · 값 없음 = 기록은 `INFO clipboard-history=default-off`, **동기화는 `INFO clipboard-sync=unverified(…)`**(꺼짐 확정이 아니다 — 창 D 체크리스트가 사람 눈으로 본다 · BJ-2) · 0 · 1 밖 DWORD · DWORD 아님 · 그 밖 읽기 예외 = `STOP clipboard-unreadable`(fail-closed).
  - STOP 안내(값 0): `설정 → 시스템 → 클립보드에서 끄고 다시 돌린다(root 토큰은 아직 묻지 않았다 · Vault 호출 0)` + 켜짐이면 `이미 root 토큰을 복사했다면 Win+V 기록 「모두 지우기」 · 동기화가 켜져 있었다면 root 토큰 노출 가능 — 사용자에게 보고한다(회전은 사용자 판단 — root revoke 는 T084 뒤 계획)`(§5-4 #5).
- **값을 올리는 블록은 RV 하나다**(설계 D7-1 (r5c — UJ-1) · D7-3a): RV가 `System.Windows.Forms.DataObject`(UnicodeText + 문서화된 제외 형식 셋 `ExcludeClipboardContentFromMonitorProcessing` · `CanIncludeInClipboardHistory` = 0 · `CanUploadToCloudClipboard` = 0)와 `[Windows.Forms.Clipboard]::SetDataObject($do, $true)`로 올린다(STA — 아니면 `rv=FAIL apartment(…)`). X는 값을 만들거나 넘기거나 올리지 않는다(r5의 교체 모드 사본은 없앴다). R · W · S0 · S1 · X · X2 · P · V에는 값을 올리는 코드 경로가 없다.
- **비움**: 보안 입력(root 토큰)을 받는 블록 일곱이 그 입력 **바로 다음 동작**으로 `Set-Clipboard -Value $null`(붙여 넣은 토큰을 지운다 — t075 KB-5)을 하고 `finally`에서 한 번 더 비운다. shim 규칙 = **비지 않은 값 쓰기는 RV에만 · 빈 값 비움은 보안 입력 직후 모든 블록**. RV는 `done` 또는 120 s 뒤 비우고 `Get-Clipboard`가 빈 값인지 본다(아니면 한 번 더 · WARN) · `finally` 첫 문장이 비움이라 Ctrl+C에도 비운다.
- **창 닫기 · 프로세스 종료에는 `finally`가 돌지 않는다** — RV를 창 닫기로 끝냈으면 새 창에서 `Set-Clipboard -Value $null`.
- **LX7의 새 비밀번호 복사 둘**(④ 넣기 · ⑤ 사생활 창 확인 — 비밀번호 관리자 → 브라우저)은 블록 밖이다. ①에서 RV가 본 클립보드 설정(기록 · 동기화 꺼짐 — 켜져 있으면 RV가 STOP) 아래이고 끝에 `Set-Clipboard -Value $null`로 비운다(제외 형식 · 시한 없음 — R-30 · 받아들인 대가). 브라우저의 비밀번호 저장 제안은 거절한다(L11 · LX7 · 정리 뒤 로그인 공통).

## 6. 하네스(`harness.ps1`)

### 사용

- `chcp.com 65001 >/dev/null; pwsh -NoProfile -File ./specs/003-platform-foundation/design/t080-blocks/harness.ps1 -Work <스크래치 디렉터리> [-Only '<사례 패턴,…>'] [-Show '<사례 패턴>'] [-Dir <블록 변이 사본 디렉터리>] [-List]` — Git Bash에서는 `chcp.com 65001`이 없으면 한글 요약이 깨진다. PowerShell 창에서는 `pwsh -NoProfile -File .\specs\003-platform-foundation\design\t080-blocks\harness.ps1 -Work <스크래치>`.
- **늘 `-Work <스크래치>`를 준다** — 기본값은 OS 임시 폴더 아래 `t080-blocks-harness`다(함정 파일 · 가짜 kubeconfig · 자식 사례 기록을 그 아래에 만들고 지우지 않는다). 같은 시각에 여럿을 돌리면 `-Work`를 따로 준다. `TMP` · `TEMP` · `TMPDIR`도 스크래치로 두면 블록 · 하네스의 임시 파일이 OS 임시 폴더에 생기지 않는다.
- `-Only` = 쉼표로 나눈 와일드카드(사례 id · `-like`). 블록 묶음: R `R-*,CB-R-*,ST-*-R,PV-R-*,ERR-R` · W `W-*,CB-W-*,ST-*-W,PV-W-*,ERR-W` · RV `RV-*,CB-RV-*,ST-*-RV,PV-RV-*,ERR-RV` · S0 `S0-*,CB-S0-*,ST-*-S0*,PV-S0-*,PC-S0-*,ERR-S0` · S1 `S1-*,CB-S1-*,ST-*-S1*,PV-S1-*,PC-S1-*,ERR-S1` · P `PP-*,CB-PP-*,ST-*-PP,ST-*-P,PC-PP-*,ERR-PP` · V `VG1-*,VG2-*,VIP-*,VX-*,VAK-*,CB-V-*,ST-*-V,PC-V-*,ERR-V` · X `X-*,CB-X-*,ST-*-X,ST-x1-*,PV-X-*,PC-X-*,ERR-X` · X2 `X2-*,CB-X2-*,ST-*-X2,PV-X2-*,PC-X2-*,ERR-X2` — 바이트 사본을 고쳤으면 `ST-static-*`를 함께(정적 관문은 `-Only`와 무관하게 늘 계산한다). 반복 중에는 영향 받는 묶음만, 마감에 `-Only` 없이 한 번(종료 코드 0 = 전부 PASS).
- 판정 = 끝 요약(`사례 PASS n / n` · `단언 PASS n / n`) + 종료 코드. `FAIL <id>` 줄 아래 `↳`가 첫 실패 단언 셋이다.

### 모의 · 가드

- **함수 가림**: `vault`(메모리 kv v2 — metadata · get · `-field` · `-version` · list · put `-cas` · destroy · rollback · 결함 손잡이) · `curl.exe`(127.0.0.1 = Authentik API 모형 — 토큰 · 세션 · `bulk_delete` · 토큰 DELETE · 응답 `Date` · 공개 호스트 = 엣지 · G1 Traefik 404 · G2 Authentik 실행기 모형 — 질의 표식) · `kubectl`(자원 모형 · logs 차례 목록 · `--request-timeout=30s` 필수 · Application resources · ES refreshTime · RS 해시) · `Start-Process`(V의 `kubectl port-forward` 정확한 꼴만 — 가짜 프로세스) · `Read-Host` · `Set-Clipboard` · `Get-Clipboard` · `Add-Type` · 레지스트리 읽기(`Get-ItemProperty` · `Get-ItemPropertyValue` — 클립보드 자리 모형 · 쓰기 cmdlet은 전부 위반) · `Get-Date`(모의 시계) · `Start-Sleep`(시계만 민다) · `New-TemporaryFile` · `Clear-Content` · `Get-Content`(빈 파일 = 출력 0) · `Remove-Item`(기록만) · `Test-Path` · `Get-Command`(첫 해석 모형) · `Import-Module` · `Get-Module`. 사례마다 이 이름들이 함수로 풀리는지 확인한다(가드). 비밀번호 설정 API · `kv metadata delete` · `kv patch` = 위반.
- **실물 차단**: 실물 `vault` · `kubectl` · `tofu` · `oci` · `gh`가 있는 디렉터리를 PATH에서 빼고 맨 앞에 함정 디렉터리(`.cmd` — 불리면 표식 파일)를 둔다 · `KUBECONFIG` = 없는 경로(V 사례만 `-Work` 아래 자격 없는 가짜 단일 kubeconfig) · `curl.exe`는 System32에 있어 PATH로 못 막는다 — 함수 가림 + 정적 관문(절대 경로 실행 0 · `Start-Process`는 V의 `-FilePath 'kubectl'` 1곳만)이 막는다.
- **형 가속기(짧은 이름 → 가짜 형)**: `[Console]`(RV 끝 신호 폴링) · `[Security.Cryptography.RandomNumberGenerator]`(W · P) · `[Windows.Forms.Clipboard]`(RV) · `[Threading.Thread]`(RV 아파트먼트 확인 — 하네스 프로세스는 STA라 MTA 갈래를 가짜 형으로만 재현한다 · B2-3 `RV-M01`). 블록은 이 넷을 짧은 이름으로만 쓴다(전체 이름은 정적 관문이 금지) · 블록을 돌리기 직전마다 넷이 가짜로 풀리는지 다시 확인한다(실물 클립보드에 쓸 길 0).
- **결함 손잡이(B2-3 더함 — 모두 기본 꺼짐 · 옛 사례 동작 바뀜 0)**: vault `status` 예외 · `rc1` · metadata `metaErrAfter` · `raceAtMeta`(n번째 조회 직전 다른 기록자) · kv get `getVerBump` · 되읽기 `rbfail` · `rbnodata` · `rbver` · RNG `collide-pw` · `short-key` · `curl.exe --version` 예외 · Authentik health `rc<n>` · PATCH `500` · `tamper-imp` · `tamper-base` · 되읽기만 거부 `denyAfterPatch` · akadmin 질의 거름 끔 · 세션 둘째 목록 거부 · 꼴 아님 · 요청별 curl 종료 코드(`tokens` · `svc` · `recent` · `recent2` · `paged` · `settings` · `settings2`).
- **정지 신호(Ctrl+C)**: 자식 pwsh(`-Child rv-stop`)에서 돈다 — 판정은 출력이 아니라 사건 파일의 클립보드 비움으로(§5-4 #8).
- **문화권**: `-Culture`(사례 손잡이 — `CaseX` · (고침) `CaseV`)로 블록을 도는 동안만 현재 문화권을 바꾼다(th-TH 불기 — X `revoked-at`의 `InvariantCulture` 사례 · (고침 2) X `INFO now`의 `InvariantCulture` — `X-19c`). (고침 — 리뷰 FB-8) th-TH(ICU 정렬)는 공백 · `@` · `/` · `:`를 무시 가능 문자로 보아 문자열 꼴 `IndexOf` = 0 · `LastIndexOf` = 길이를 낸다(pwsh 7.6.10 탐침) — 블록 V는 `[char]` 꼴(Ordinal)로 가르고 `VG1-C01`(bootstrap 판정 줄 가르기 — 문자열 꼴이면 `STOP oobe-preempted`가 `FAIL internal(8/9)`로 가려진다) · `VG2-C01` · `VG2-C02`(관문 판 읽기 — 문자열 꼴이면 `STOP error(g2)` · `traefik-version(unparsed)`)가 지킨다.
- **비밀 · 바늘**: 가짜 비밀은 실행 중에 만든다(SHA-512 파생 · `MOCK` 접두) — 파일에 토큰 꼴 리터럴 0. 노출 검사 면 = 화면(모든 스트림) · 프롬프트 · argv · `Set-Clipboard` 값 · `$Error` · 환경 변수 · 바뀐 전역 변수 · 모의 호출 시점 env. IP 바늘(RFC 1918 · 100.64/10 · 169.254/16 · IPv6 · RFC 5737 값)은 실행 중에 정수 · 바이트로 조립한다.

### 공통 사후 조건(모든 런타임 사례 — `Run-Case`)

끝 줄 정확 · 끝 줄 문법(블록별 `$GRAMMAR`) · 예외 0(ERR 사례는 모의가 던진 예외 1 — `-Throws`) · Want · NotWant · 노출 0 · 화면 제어 문자 0 · `$Error`에 블록이 남긴 기록 0 · 첫 동작 = `Set-PSDebug -Off` 1회 · 모듈 로깅 확인이 값이 오가는 첫 동작보다 먼저 · 보안 입력 바로 다음 동작 = 클립보드 비움 · 위반 0 · 함정 표식 0 · 성공 스트림 0 · `Set-Clipboard`는 빈 값만 · RV 밖 DataObject 쓰기 0 · 입력은 전부 가려진다 · 남은 입력 수 정확 · 블록이 만든 `VAULT_*` 없음 · (판정 블록) 쓰기 호출 0 · (지정 시) Vault 호출 0 · root 토큰 입력 0 · 클립보드 점검 0 · 클립보드 점검이 root 토큰 · Vault보다 먼저 · `INFO vault CLI` 줄이 root 토큰 프롬프트보다 먼저.

### 정적 관문 · 구조(`ST-static-<블록>` — 블록마다 런타임 사례보다 먼저 · 관문이 FAIL이면 그 블록의 런타임 사례를 돌리지 않는다)

파일 바이트(BOM · CR · TAB 0 · UTF-8 · 끝 `}` + LF) · 첫 줄 · 빈 줄 0 · 파서 오류 0(관문) · 최상위 한 문 · 명령 허용 목록(관문) · 정적 .NET 형 허용 목록 · 가짜 형은 짧은 이름 · 허용 멤버만(관문) · `$Host`는 `$Host.UI.RawUI.FlushInputBuffer()` 한 꼴만(관문) · 파일 리다이렉트 `$null`만(관문) · 첫 문장 · 세션 고정 · try 1 + finally · finally 출력 규칙 · finally 첫 문장 · finally 마지막 = `Write-Host $end` · `Read-Host` 수 · 정지점 헬퍼 안 · 바로 앞 입력 버퍼 비움 · vault 호출 꼴 · curl 첫 인자 `-q` · 모듈 로깅 4키 · 실효 확인 문장 · **pwsh 7.5 관문 문장 정확(B2-3)** · `MOCK` · 비밀처럼 보이는 상수 · `hvs.` · `Start-Transcript` · `$env:KUBECONFIG` 참조 0(V 밖) · `$env:` 대입 = `VAULT_ADDR` · `VAULT_TOKEN`만 · 바이트 사본 sha256 대조(§1 공통 규약) · 403 detail 대조 AST(S0 · S1 · X · X2 — `'Token invalid/expired'`는 `$det` 안 Ordinal 비교 한 곳 · X는 끝 줄 `$end =` 대입 글자만 더 허용) · curl env 가드 이름(S0 · S1 · P · V · X · X2) · P = `probe`만(Vault · 클립보드 · 비밀 입력 0 · AST에 'judge' 상수 0) · P · V IP 리터럴 = 127.0.0.1 · RFC 5737뿐 · IPv6 사설 꼴 0 · V port-forward = `Start-Process -FilePath 'kubectl'` 1곳 · `finally`가 `$pf.Kill()` · X2 `& $sha` 인자 = `secret_key` 값 변수만. 그 밖 정적 사례: `ST-adminsys`(블록 아홉 소스에 시스템 정보 경로 문자열 0 — 검출기 자기 확인 포함) · `ST-x1-norotate`(X 소스에 비밀번호 설정 경로 · 클립보드 값 쓰기 · 교체 시각 글자 0).

### 사례 묶음

`-List` = **852**(빌드 4 B2-2 끝 638 + B2-3 199 + 마지막 리뷰 고침 3 + 고침 2 8 + 고침 3 4 · 지운 사례 0 · 중복 ID 0). 「묶음」은 하네스 끝 요약의 「묶음별」 이름이다(`[ST]` = 정적 · 공통 함수 · 전제 사례).

| 묶음 | 사례 id | 수 | 무엇 |
|---|---|---|---|
| ST | `ST-static-<블록>` | 9 | 정적 관문 · 구조(위 문단 — B2-3: pwsh 7.5 관문 문장 AST 고정) |
| ST | `ST-ml-<블록>` · `ST-mleff-<블록>` · `ST-mlcfg-<블록>` | 27 | 모듈 로깅 4키 가드 · 실효 확인 · `powershell.config.json` → `STOP module-logging`(B2-3: `mleff` · `mlcfg`를 블록 아홉 모두로 — 16 더함) |
| ST | `ST-curlenv-*` · `ST-curlapp-S0` | 12 | curl env 가드(이름만 · 값 0) · `curl.exe` 첫 해석 |
| ST | `ST-adminsys` · `ST-x1-norotate` | 2 | 시스템 정보 경로 글자 0 · X 교체 흔적 0(검출기 자기 확인 포함) |
| ST | `CB-<블록>-*` | 107 | 클립보드 점검 공통 함수 — R · W · RV · S0 · S1 · X · X2 각 15(정책 · 사용자 값 · DWORD 꼴 · 읽기 예외 · 동기화 후보 이름 둘) + P · V 점검 0(각 1) |
| ST | `PV-<블록>-<갈래>` | 70 | (B2-3) Vault 전제 열 갈래(`tokfile` · `env` · `cli` · `unreach` · `uninit` · `sealed` · `status` · `form` · `lookup` · `notroot`) × Vault 블록 일곱 — 끝 줄 · Vault 호출 수 · root 토큰 입력 수 |
| ST | `PC-<블록>-<갈래>` | 18 | (B2-3) curl 전제 셋(`missing` · `notapp` · `version`) × curl 블록 여섯(S0 · S1 · P · V · X · X2) |
| ST | `ERR-<블록>` | 9 | (B2-3) 모의가 던진 예상 밖 예외 → catch 없이 `finally`가 `<접두> STOP error(<단계>)`를 끝 줄로 낸 뒤 예외 1(`-Throws`) |
| R | `R-*` | 39 | 기본 판정 · `purged`(`R-P*`) · (B2-3) `R-M01` – `M03`(purged kv get 403 · 옛 판 metadata 재조회 실패 · owner 경로 없음의 안내 줄 · 데이터 읽기 0) |
| W | `W-*` | 27 | 시드 · 응답 유실 · 되읽기 · (B2-3) `W-M01` – `M06`(kv get 403 · RNG 충돌 · RNG 꼴 · 되읽기 판 · 되읽기 실패 둘 — 빌드 3 초안 W-19 – W-24) |
| RV | `RV-*` | 21 | 꺼내기 · 비움 · 정지 신호 · (B2-3) `RV-M01`(MTA — 가짜 `[Threading.Thread]`) · `RV-M02`(값 두 줄) |
| S0 | `S0-*` | 83 | `pre` · `post` · OOBE · 이벤트 · (B2-3) `S0-M01` – `M19`(health · version · 설정 GET 갈래 · post 설정 · 3–7 GET 중단 전파의 안내 줄 · 뒤 GET 0) |
| S1 | `S1-*` | 39 | PATCH · 되읽기 · 응답 유실 · (B2-3) `S1-M01` – `M13`(토큰 꼴 · 쓰기 전 확인 · PATCH 그 밖 코드 · 되읽기 갈래 · 안내 줄) |
| PP | `PP-*` | 24 | P `probe`(실행기 모형 · 엣지 · 표식) |
| VG1 · VG2 | `VG1-*` · `VG2-*` | 81 · 36 | V `g1`(bootstrap 판정 · Setup 다시 보기 · JIT 정보) · `g2`(관문 · Ingress · OOBE) · (B2-3) `VG1-M01`(restartCount 2) · (고침 — FB-8) `VG1-C01` · `VG2-C01` · `VG2-C02`(th-TH — `[char]` 가르기) |
| VIP | `VIP-*` | 37 | V `ip-probe` · `ip` · `VIP-C-*` IP 분류 표 · (B2-3) `VIP-C-num10`(점 없는 수) · `VIP-M01`(두 번째 로그 읽기 실패) |
| VX | `VX-*` | 56 | V `x`(`prune-pending` · `pruned` · `purged`) · (B2-3) `VX-M01` – `M16` |
| VAK | `VAK-*` | 26 | V `ak-ip` · (B2-3) `VAK-M01`(두 번째 로그 읽기 실패) · `VAK-M02`(60 초 다시 읽기 WAIT 안내 줄) · (고침 2 — BJ-15) `VAK-R1`(현실 꼴 — 요청 줄로만 분류 = PASS 꼴 · `INFO other-marker-lines=2`) · `VAK-06`(JSON 아닌 표식 줄 = 그 밖 줄 → 0줄 갈래) · `VAK-B1` · `B1b`(Created Event 줄뿐 → 0줄 갈래 → `unknown`) · `VAK-B2`(요청 줄 `remote` 없음 = `unknown` 그대로) · `VAK-B3`(실행기 밖 경로) · `VAK-B4`(풀린 질의) · `VAK-B5`(다른 표식 · 시도 번호 없음 = 어느 쪽으로도 세지 않음) · `VAK-B6`(요청 줄끼리 섞임 = STOP) · (고침 3) `VAK-B7`(그 밖 줄 수 = 마지막 읽기 수 — 첫 읽기 1 → 둘째 읽기 2면 `INFO other-marker-lines=2`) · `VAK-B8`(실행기 경로가 `event` 가운데 — 요청 줄 아님) |
| X | `X-*` | 81 | X `revoke` · (B2-3) `X-M01` – `M16`(health · version · akadmin · 토큰 목록 · 세션 목록의 갈래와 안내 줄) · (고침 2) `X-19` · `19b` · `19c`(첫 관문 `INFO now` · th-TH — BJ-17) · `X-01` 안내 「t · 0 · 0」(BJ-16) · 모든 X 사례 공통 사후 조건 「`INFO now`는 첫 관문 `token-unrecognized` 갈래에만 · 끝 줄 바로 앞」 · (고침 3) `X-19d` · `X-07d`(모의 시계 Kind=Local — `INFO now` · `revoked-at` 대체 식이 `ToUniversalTime()`과 같다 · UTC 시간대 PC에서는 `.DateTime` 변이와 갈리지 않는다) |
| X2 | `X2-*` | 48 | X2 purge · rollback · destroy · resume · (B2-3) `X2-M01` – `M06`(판 어긋남 · put 재판정 · rollback 실패 · 옛 판 · 지울 목록 metadata · 직전 기록자) · (고침 2 — BJ-16) `X2-01` 정지점 · 안내 줄 「t · 0 · 0」 · `bootstrap_tokens` |

### 결과

- 전체 1회(2026-12-08 · 빌드 4 고침 3 끝 · 이 디렉터리의 하네스 · `-Work` 스크래치 · `-Only` 없음 · 실행 ID 2c4ecf4da813): **사례 852/852 · 단언 25,931/25,931 · 151.7 s · exit 0**(돌기 전 · 뒤 블록 아홉 sha256 같음 · 중복 ID 0).
- 블록별(사례 · 단언 — 정적 · 클립보드 · 전제 사례 포함): R 69 · 1,955 / W 57 · 1,607 / RV 51 · 1,376 / S0 123 · 3,526 / S1 73 · 2,075 / P 34 · 1,004 / V 246 · 7,961 / X 116 · 3,841 / X2 82 · 2,575 / `ST-adminsys` 1 · 11.
- 묶음별: ST 254 · R 39 · W 27 · RV 21 · S0 83 · S1 39 · X 81 · X2 48 · PP 24 · VG1 81 · VG2 36 · VIP 37 · VX 56 · VAK 26 — 모두 초록.
- B2-2 끝(638 · 19,510)과 견줘 사례 +210 · 단언 +6,283 · 지운 사례 0(B2-3 끝 837 · 25,344(실행 ID e878e0bec2c8 · 246.6 s) → 마지막 리뷰 고침 840 · 25,442(실행 ID 1df583e3d6c1) → 고침 2 +8 사례 · +351 단언 — V +7 · +233 · X +1 · +117 · X2 +1 단언).

### 변이 시험(스크래치 사본에 한 줄씩 — 하네스가 실제로 잡는지 · 빌드 4 B2-3 #23)

- **방법**: 블록 아홉을 스크래치에 복사해 **한 곳 한 줄만** 바꾼 사본을 `-Dir`로 주고, 그 블록의 사례 묶음 전부(§6 사용의 `-Only` 블록 묶음 — V는 바꾼 모드 묶음으로 좁힘) + 정적 관문을 돌린다. 사본마다 원본과 정확히 한 줄 다름을 스크립트로 확인했다(돌린 사본 704/704가 블록 하나 · 한 줄만 다름 — 찾는 글자가 두 곳 이상이라 바꾸지 못한 사본 15는 돌리지 않고 묶음 F로 줄 번호를 대 다시 만들었고, B2-2 사본 가운데 한 줄 바꿈이 아닌 셋도 돌리지 않고 묶음 B에서 한 줄 넷으로 다시 만들었다). **KILLED** = 사례 하나 이상 빨강(기대한 사례가 아닌 사례가 잡으면 「다른 사례」로 따로 센다) · **EQUIVALENT** = 탐침으로 증명한 것만 · 1차에서 살아남은 변이마다 사례를 더하고(원본 초록 확인 뒤) 사례를 더한 하네스로 2차를 다시 돌렸다.
- **묶음**(합 704 — 1차 KILLED 괄호 = 그 가운데 기대한 사례가 아닌 사례가 잡은 수):

  | 묶음 | 대상 | 변이 | 1차 KILLED | 1차 생존 → 2차 KILLED | EQUIVALENT |
  |---|---|---|---|---|---|
  | O | 앞 빌드 변이(빌드 1 · 2 · 고침 r2 · 빌드 3)를 지금 끝 파일에 다시 — 판정 줄이 남은 것(B2-1이 지운 P `judge` 줄의 변이는 대상 없음) | 119 | 116(1) | 2 → 2 | 1 |
  | D | D7-8 판정 줄(빌드 3에서 멈춘 「블록 전체 변이」 — 변이가 없던 줄: Vault 전제 · 모듈 로깅 실효 · pwsh 7.5 · 예상 밖 예외 · curl 전제 · 판정 갈래) | 313 | 179(2) | 134 → 134(1은 3차) | 0 |
  | N | B2-1 바뀐 판정 줄 · 새 모드 V `x` · `ak-ip` · R `purged` | 94 | 80(0) | 14 → 14 | 0 |
  | X | 새 블록 X · X2 판정 줄 | 93 | 74(5) | 19 → 18 | 1 |
  | F | D · N에서 건너뛴 15 + R 문법 하나를 줄 번호로 | 16 | 12(1) | 4 → 4 | 0 |
  | B | B2-2 변이 17 — 한 줄 바꿈 14 그대로 + 두 줄 · 줄 넣기 셋을 한 줄 넷으로 | 18 | 18(0) | — | 0 |
  | G | 덮음 확인 — 끝 줄 대입이 있는데 그 줄을 바꾼 변이가 없던 판정 줄 | 46 | 29(1) | 17 → 17 | 0 |
  | H | B2-1 바뀐 판정 줄 가운데 그 줄 자체의 변이가 없던 다섯 | 5 | 4(0) | 1 → 1 | 0 |
  | 합 | | **704** | **512(10)** | **191 → 190** | **2** |

  최종 = KILLED 702 · EQUIVALENT 2 · **SURVIVED 0**.
- **블록별**(변이 = 1차 KILLED + 2차 KILLED + EQUIVALENT): R 51 = 41 + 10 · W 46 = 26 + 20 · RV 33 = 17 + 16 · S0 104 = 76 + 28 · S1 62 = 33 + 29 · P 32 = 25 + 7 · V 210 = 184 + 25 + 1 · X 97 = 65 + 32 · X2 69 = 45 + 23 + 1.
- **덮음**: 끝 줄 대입(`$end =`)이 있는 줄 341 = 그 줄을 바꾼 변이 331 + 여러 줄 `if`의 조건 줄을 바꾼 변이 10(pwsh 7.5 관문 아홉 · S0 `JT_S0_UI_LOGGED_IN` 그 밖 갈래). B2-1 바뀐 판정 줄 72(지운 줄 뺌) = 그 줄 변이 71 + 머리 주석 1(W — 판정 0).
- **EQUIVALENT 둘**: O `C-mB1a`(고침 r2 탐침 H — 빌드 2 기록) · X `xY-self`(X2 자기 대조 줄을 끔 — 탐침: X2의 `$parseJson` · `$prop` · `$sha` 글자를 AST로 꺼내 Vault 응답 꼴 조각 255개(문자열 · 서러게이트 · 제어 문자 · 날짜 꼴 · 수 · 1e400 · 배열 · 깊은 객체)를 블록과 같은 길로 왕복 — 닿는 253개의 해시가 모두 같다 · pwsh 7.6.10. 그 줄은 블록 결함일 때만 닿는다 — JSON 만드는 줄을 바꾼 B2-2 `mY08`(묶음 B)이 그 줄을 발화시켜 `x2=FAIL self-check`로 잡힌다).
- **기대한 사례가 아닌 사례가 잡은 열**(기대 목록은 변이를 만들 때 고른 짐작이다 — 다른 사례가 잡아도 KILLED): O `B-mV25-v`(VIP-05 · 05b 대신 VIP 21 사례) · D `dV-curlapp`(ST-curlapp-S0 대신 VG2-X10) · `dS0-lim`(S0-31 · S0-01 초록) · X `xX-dlost`(X-09b · X-10) · `xX-c403`(X-12 · 12c · 12b · 12d) · `xX-radate`(X-01 · 01b · 08 · 09) · `xX-pass`(X-01 외 12) · `xY-g403`(X2-11 · 11b · 11c) · F `nV-setupinfo`(VG1-X14) · G `gS0-vtok`(S0-05).
- **더한 사례 199**(§6 사례 묶음 표의 「(B2-3)」): 1차 생존 191 가운데 190이 사례를 더한 하네스에서 잡혔다(189는 2차 · `dW-rbunread1` 하나는 2차에서 다시 살아남아 — 읽기 실패 줄을 끄면 해석 실패 줄이 같은 끝 줄을 낸다 — `W-M05`에 읽기 실패 안내 줄 Want를 더한 3차에서 · 남은 하나 = `xY-self` EQUIVALENT) — Vault 전제 계열(`PV-*`) · 모듈 로깅 실효 · 설정(`ST-mleff-*` · `ST-mlcfg-*`) · pwsh 7.5 관문(`ST-static-*` AST) · 예상 밖 예외(`ERR-*`) · curl 전제(`PC-*`) · 블록별 `<블록>-M<nn>`. 같은 끝 줄로 떨어지는 갈래(중단 전파 · 안내 줄 다름)는 사례가 안내 줄(Want)과 뒤 요청 수로 가른다.
- **마지막 리뷰 고침(FB-8 — 시험 먼저)**: 새 사례 셋이 고치기 전 블록에서 빨강(`VG1-C01` = `v1 g1 FAIL internal(8/9)` · `VG2-C01` · `C02` = `v1 g2 STOP error(g2)` + Substring 예외) → `[char]` 꼴로 고친 뒤 초록. 고친 네 줄(`v1-observe.ps1`:215 · :217 · :219 · :932)을 하나씩 문자열 꼴로 되돌린 한 줄 사본 넷(한 줄 다름 스크립트 확인 4/4) — 모두 KILLED(:215 = `VG2-C01` · `C02`(`traefik-version(unparsed)`) · :217 · :219 = `VG2-C01` · `C02`(`STOP error(g2)`) · :932 = `VG1-C01`) · 다른 사례 빨강 0. 탐색(스크래치 하네스 사본 — V 런타임 사례 227을 모두 th-TH로): 고친 블록 227/227 · 고치기 전 블록 190/227(37 빨강 — g1 bootstrap 판정 비 PASS 갈래 · g2 관문 판 읽기 전부).
- **고침 2(BJ-15 · BJ-16 · BJ-17 — 시험 먼저)**: 바꾼 · 더한 사례가 고치기 전 블록에서 빨강 — V `ak-ip` 9(`VAK-R1` = `STOP ak-ip-mixed(try1)` · `VAK-06` = `lines=1/1` · `VAK-B1` – `B6` = 그 밖 표식 줄을 분류해 섞임 · INFO 줄 없음) · X 4(`X-19` · `19b` · `19c` = 끝 줄 앞이 창 종료 줄(INFO now 없음) · `X-01` = 안내 「t · 0 · 0」 없음) · X2 1(`X2-01` = 정지점 · 안내 줄 「t · 0」) → 고친 뒤 초록. 새 판정 줄 한 줄 사본 13(한 줄 다름 스크립트 확인 13/13) — 모두 KILLED: V 5(실행기 경로 조건 끔 = `VAK-B3` · 인코딩 조건 끔 = `VAK-B4` · 그 밖 줄 셈 뒤집음 = 7 사례 · INFO 수 0 고정 = 8 사례 · 표식 앞 거름 끔 = 9 사례) · X 6(INFO now 대입 끔 · 출력 끔 · 날짜 꼴 `Z` 뺌 = `X-19` · `19b` · `19c` · `CurrentCulture` = `X-19c`(불기 2569) · 다른 갈래(akadmin GET)에 INFO now = `X-M04` — 공통 사후 조건 · X 안내 「t · 0」 = `X-01`) · X2 2(정지점 · 안내 줄 「t · 0」 = `X2-01`).

## 7. 라이브에서만 확인되는 것(하네스가 증명하지 못한다)

| 무엇 | 블록 · 갈래 | 하네스 모형 · 기본 가정 | 라이브에서 어긋나면 |
|---|---|---|---|
| **V `ak-ip`의 줄 고르기(고침 2 — BJ-15)** — 실행기 요청 줄(JSON `event`가 `/api/v3/flows/executor/`로 시작 + 인코딩 표식 `t080ip%3D<표식><시도>` — LoggingMiddleware `get_full_path()`)만 그 줄의 최상위 `remote`로 분류한다. 2026.11.0은 login_failed 이벤트를 요청 안에서 저장하며 `Created Event` 줄을 남기고 그 `context.http_request.args`에 실행기 질의를 풀어 `{"t080ip": "<표식><시도>"}`로 둔다(`remote` 없음 · `client_ip`만) — 이 줄은 분류하지 않고 수만 낸다 | V `ak-ip`(L16 — VD-T080-akip) | 요청 줄과 `Created Event` 줄을 함께 모형화 — `VAK-R1`(현실 꼴 → PASS 꼴 · `INFO other-marker-lines=2`) · `VAK-B1` – `B6` · 요청 줄의 질의는 받은 인코딩 꼴 그대로라고 본다(원문 — `root/middleware.py`:386–395 · P의 URL = `?query=t080ip%3D…`) | 요청 줄 꼴이 다르면(질의가 풀려 찍힌다 · 경로 접두가 다르다 · 요청 줄이 찍히지 않는다) 시도가 `unknown`이고 `INFO other-marker-lines` > 0이다 — 측정 0 · 원문 재대조 · 블록 보정(시험 먼저 · 사용자) |
| flow executor 응답 꼴 — 식별 뒤 302(같은 실행기 URL) 대 200 `xak-flow-redirect` · `password_fields` · component 이름 · 틀린 비밀번호의 `response_errors` · 리다이렉트가 질의(`query=t080ip…`)를 잇는다 | P `probe` · V `g2` | 원문 꼴(§8) — 두 길 모두 모형화 · 실행기 shim은 질의 표식이 없으면 위반 | 모르는 component = `FAIL executor(component)` · 그 밖 = `STOP executor(…)` → 원문 재대조 · 블록 보정(시험 먼저) |
| 익명 POST에 CSRF 토큰이 필요 없다 | P `probe` | DRF `APIView` · SessionAuthentication은 로그인한 세션에만 강제(추론) | 403이면 `p1 probe FAIL executor(403)` — 측정 0 |
| X-Forwarded-For 첫 항목 수용(= 측정 자체) | V `ak-ip`(`try2-xff`) | `ClientIPMiddleware` — XFF 첫 항목 → `REMOTE_ADDR` · 꼴 아님 = 네 바이트 255(unknown) | 결과가 곧 Q6 자료(설계 D7-6 갈래) |
| Traefik 액세스 로그 헤더 키 대소문자 | V `ip` | 대소문자 무관 속성 조회로 둘 다 받는다 | 둘 다 아니면 `cf-connecting-ip=absent` — 액세스 로그 설정 확인 |
| `containerStatuses[].imageID`가 인덱스 digest인가(`AK_IMAGE_PINS` 2026.11.0 값) | V `g1` ④ | 둘 다 기록값과 같다고 모형화 | 플랫폼 digest로 나오면 `FAIL image-digest(<구성 요소>)` → 판정 근거 재검토(멈추고 사용자) |
| agent-view 권한 — `argocd` applications · `identity` externalsecrets · deployments · replicasets · pods · pods/log · events · pods/portforward · `kube-system` deployments · pods · pods/log · `top` | V 전 모드 | 권한표 기준 모형 | `FAIL <자원>-get` · `FAIL logs(…)` · port-forward 거부 = `FAIL port-forward(exit)` → RBAC 확인 |
| Setup 캐시 시간 — `GET /` → `/setup`이 30 s 안에 풀린다 · `HEAD /setup` 첫 200이 20 s 뒤 503이 된다(2026.11.0 프로세스 메모리 캐시 — 추론) | V `g1` ⑧ · `x` ⑤ | 30 s · 20 s 뒤 1회 | 두 번째도 `/setup` · 200이면 STOP — 사람 판단(거짓 STOP 가능성 포함) |
| ES `refreshTime`이 동기화를 마친 때인가 · `refreshInterval: 5m` | V `x` `purged`(②′) | refreshTime > SINCE(초 올림)면 새 판을 읽었다고 본다(추론) | 6분 뒤에도 WAIT면 ESO 상태 확인 · 사람 |
| 토큰 DELETE 뒤 같은 토큰의 version GET이 403 `Token invalid/expired` · 응답 `Date` 헤더 꼴(IMF-fixdate) | X 4 | ak11 `api/authentication.py`:113–148 원문 꼴 · `Date` = 모의 시계 + 7 s | 다른 detail = `FAIL recheck(403)` · `Date` 없음 = `(client-clock)` — LX8에서 PC 시계도 본다 |
| `authenticated_sessions` 질의 · `bulk_delete` 응답(`deleted`) | X 2a | ak11 schema `/core/authenticated_sessions/`:3340 · `bulk_delete`:3451 · `core/api/authenticated_sessions.py`:125–169 | `FAIL sessions-count(unparsed)` · `FAIL sessions-delete(<code>)` → 원문 재대조 |
| `vault kv rollback` · `kv destroy` 실제 동작(판 n+2 · `destroyed: true`) · `created_time` 꼴 | X2 | Vault 문서(`kv rollback` · `kv destroy` · cookbook) 꼴 | `FAIL readback(destroy)` · `STOP secret-key-changed(rollback-failed)` → 사람 |
| `login` 이벤트 신호의 전제 · 이벤트 응답 꼴 · 보존 설정 효과 · 서비스 연결 0 | S0 · S1(VD-T080-oobe · retention · baseurl · k8s) | 원문 꼴 · 쪽 넘김 | `INFO newest=…` 보류 · FAIL 갈래 |
| 실물 `SetDataObject` 배치 · `Set-Clipboard -Value $null`이 OLE로 올린 형식까지 비우는지 · 기기 간 동기화 사용자 값 이름 | RV · 클립보드 점검 공통 | 가짜 형 · 추론 후보 둘(`unverified`) | 블록이 `Get-Clipboard`로 확인 · 남으면 WARN · 동기화는 창 D 체크리스트가 사람 눈으로 |
| 터널 경유 port-forward 수립 시간 · 실물 `kubectl port-forward` 출력 꼴 | V `g1` ⑧ · `x` ⑤ | 폴링 200 ms × 50 | `FAIL port-forward(no-forwarding-line)` → 창 A 터널 확인 뒤 다시 |
| pwsh 7.5 관문 · STA 아파트먼트 · 모듈 로깅 실효 — 실제 판 · 아파트먼트 · 정책 값 | 아홉(관문) · RV(아파트먼트) | 관문은 문장 꼴(AST)만 고정(하네스 프로세스의 판을 바꿀 수 없다) · MTA는 가짜 `[Threading.Thread]`로만 · 정책 · 설정은 모의 레지스트리 · 파일 | 운영자 창이 7.5 미만 · `-MTA` · 로깅 켜짐이면 끝 줄이 `STOP pwsh-version` · `rv=FAIL apartment(MTA)` · `STOP module-logging` — 창을 고쳐 다시 |
| LX7 · LX8은 블록이 아니다(사람 손 UI · psql) — 사생활 창이 원래 창 세션을 이어받지 않는다 · 세션 삭제가 Session을 지운다 · (고침 2 — BJ-16) X의 403이 토큰 행 부재인지(비활성 사용자 토큰도 같은 403 — ak11 `api/authentication.py`:109) | 런북 LX7 · LX8 | 하네스 밖 | LX8 `f` · 세션 > 0 · `bootstrap_tokens` ≥ 1 = STOP(런북 실패 표) |

## 8. Authentik 2026.11.0 원문 근거(로컬 사본 `.superpowers/t080/evidence/q2p/r2/dl/v11.0` · `r5/r5c/dl/` · `r5/r5c/chk/dl2/` — 읽기만 · 실행 0)

| 무엇 | 파일:줄(ak11) | 블록 · 하네스에 쓴 꼴 |
|---|---|---|
| bootstrap 로그 · 건너뜀 문구 | `core/setup/signals.py`:33(`Configuring authentik through bootstrap environment variables`) · :39(`Instance is already setup, skipping`) · :53(`Blueprint invalid`) · :58(`Failed to apply bootstrap blueprint`) · :27–32(env 없으면 첫 조건에서 돌아간다) | V `g1` ⑥ `$pBoot` · `$pPre` · `$pInv` · `$pApf` · `x` ④(8.7 문구 `Tenant is already setup`이면 fail-open — R-26 · 하네스 VG1-10 · 16b · 23) |
| base_url 기동 거부 | `core/setup/signals.py`:16–20(`No base URL is configured. …`) · :63–67 | V `g1` ⑦ `base-url` = FAIL |
| JIT 경고 | `lifecycle/system_migrations/disable_jit.py`:7–30(`Failed to disable PostgreSQL JIT, run this statement or set jit explicitly`) | V `g1` `$pJit` 수만 · `INFO jit-disable-failed` · 기록 = 런북 L10 psql |
| Setup 캐시 · HEAD | `admin/flags.py` · `admin/utils.py`:8 · `root/cache.py`:25–30 · `core/setup/views.py`:42–52 | V `g1` ⑧ · `x` ⑤ — HEAD 200이면 20 s 뒤 1회 |
| 요청 로그 `remote` · 이벤트 `client_ip` | `root/middleware.py`:386–395(LoggingMiddleware — 이벤트 이름 = `request.get_full_path()`(경로 + 받은 질의) · `remote=ClientIPMiddleware.get_client_ip(request)`) · `events/models.py`:268(`client_ip`) | V `ak-ip` — (BJ-15) 실행기 요청 줄(`event` 접두 `/api/v3/flows/executor/` + 인코딩 표식)만 · 최상위 `remote`만 분류 |
| 이벤트 저장 줄 · 실행기 질의 풀기 | `events/models.py`:217–236(`from_http` — `http_request.args` · `query` 안 질의를 풀어 둔다) · :301–309(`Created Event` — `context` · `client_ip` · `remote` 없음) | (BJ-15) 그 밖 표식 줄 — `INFO other-marker-lines`(수만 · 분류 0) · `VAK-R1` · `B1` · `B1b` · `B2` · `B6` |
| 실행기 질의 | `flows/views/executor.py`:76(`QS_QUERY = "query"`) · :176(`QueryDict(request.GET.get(QS_QUERY, ""))`) | P `probe` 실행기 URL `?query=t080ip%3D<표식 12자><시도>` |
| 세션 목록 · 일괄 삭제 | schema `/core/authenticated_sessions/`:3340(`user__username`) · `bulk_delete`:3451(200 `deleted`) · `core/api/authenticated_sessions.py`:125–169(superuser · `user_id__in`) · `core/signals.py`:111–114(Session도 지운다) · :93–97(세션은 로그인 수신기에서만) · :99–107 · `core/middleware.py`:30–36(비밀번호를 바꿔도 세션을 끊지 않는다) | X 2a · 런북 LX7 · LX8 |
| 토큰 목록 · 자기 삭제 · 거부 | `core/api/tokens.py`:39–42(응답에 key 없음) · :123–146(`TokenViewSet` lookup `identifier`) · schema `core_tokens_destroy` 204(:4342 아래) · `api/authentication.py`:113–148(`Token invalid/expired`) · :109(사용자가 비활성이면 남아 있는 토큰도 같은 `Token invalid/expired` 403) · `lib/models.py`:139–143 | S0 판정 4 · X 1 · 3 · 4 · X2 토큰 거부 확인 · (BJ-16) 403만으로는 토큰 행 부재를 가를 수 없다 → LX8 `bootstrap_tokens` |
| 비밀번호 장치 · 교체 시각 | `stages/password/models.py`:134–149 · :196–206(`_store` → `password_change_date = now()`) · :125–126(TOTP 장치는 따로) · `core/api/users.py`:916–939(`set_password`) · :911–914(자기 비밀번호면 세션 유지) · `core/sessions.py`:199–209 | 런북 LX7 · LX8(블록 밖) |
| LX8 표 이름 | `stages/password/migrations/0011_password_devices.py`:83–128 · `core/migrations/0046_session_and_more.py`:91–115 · `core/migrations/0067_password_devices.py`:18–41(옛 `password_change_date` 열은 쓰지 않는다) · (BJ-16) `core/models.py`:1211(`Token` — Meta에 `db_table` 없음 → `authentik_core_token`) | 런북 LX8 psql(`changed_after_revoke` · `akadmin_sessions` · `bootstrap_tokens`) |
| 시스템 정보 GET(부르지 않는다) | `admin/api/system.py`:77–90(`get_http_headers` — 요청 헤더를 되돌린다) | `ST-adminsys` — 블록 소스에 경로 문자열 0(R-28) |
| 판 · 경로 | `admin/api/version.py`:20 · :30–32 · schema `/admin/settings/`:160 · `/admin/version/`:263 · `/core/tokens/`:4265 · `/core/users/`:4664 · `/events/events/`:8238 · `/outposts/service_connections/all/`:11859 · `PatchedSettingsRequest`:54919(`base_url` minLength 1) | S0 · S1 · X `$akVer = '2026.11.0'` · 경로 diff 0(8.7 대비) |
| bootstrap 재적용 · 복원 주의 | `blueprints/system/bootstrap.yaml`:13 · :15 · :34 · :36–46 · `blueprints/v1/hash.py`:43–79 · `blueprints/v1/tasks.py`:159–183 · `core/setup/signals.py`:27–32 | 정리 차례(env 먼저) · 런북 빈 DB · K3s 번들 갈래 |
