# T098 블록 — kv/platform/grafana-cloud 시드 한 쌍(R · W) · 모의 하네스 · 끝 줄 정본 · 쓰임 · 라이브에서만 확인되는 것

빌드 2026-12-16(T098 — Grafana Cloud k8s-monitoring 수집기의 전송 자격). gitops G-PR1(ExternalSecret `monitoring/grafana-cloud-credentials` — store `vault-platform` · `data` 7항목)이 처음부터 `SecretSynced`가 되도록, **G-PR1 머지 전에** 운영자가 Vault KV v2 `kv/platform/grafana-cloud`(마운트 `kv`)에 키 일곱을 한 번 넣는다. 키 계약은 `../../data-model.md` §8 `kv/platform/grafana-cloud` 행(T098 보정 2026-12-14 — `metrics_url` · `metrics_username` · `logs_url` · `logs_username` · `traces_url` · `traces_username` · `token`)이다. 이 문서는 **블록 글자 · 끝 줄 · 쓰임 · 하네스 결과의 정본**이다 — 런북 `docs/runbooks/bootstrap.md` §4 T098이 「정확한 글자는 블록 README」로 미룬 줄은 §4에 있다. **빌드 동안 라이브 실행 0** — Vault · 클러스터 · 네트워크 호출 0이고, 블록은 모의 하네스의 격리된 자식 프로세스에서만 돌았다(실물 클립보드 · 콘솔 입력 · 레지스트리 쓰기 0). 라이브 결과의 자리는 런북 §4 T098 기록 칸이다. 선례 = `../t080-blocks/`(R · W 꼴 · 하네스 꼴) · `../t076-blocks/w7-seed-tester-m2m.ps1`(받은 값의 꼴을 root 토큰 전에 · `cluster_name` 신원 · 남는 인자 · `vault` 첫 해석) · `../t045-blocks/op1-seed.ps1`(비밀번호 관리자 보안 입력 · 붙여 넣기 사고 방지).

**리뷰 보정(2026-12-16 같은 날 · 시험 먼저)**: ① 하네스 자식 env를 허용 목록으로 새로 만들고 env 값을 결과 파일로 내보내지 않는다(그전에는 하네스를 부른 셸의 env가 사례마다 `ctl\result.json`에 평문으로 남았다 — 실행자 세션 자격 포함) · 끝에 SELF-canary ② W의 `put` 한 요청만 `VAULT_MAX_RETRIES=0`(vault CLI 재전송 0) · CAS 거부여도 먼저 값 없이 재판정 → 되읽기 — v1이 이 실행의 값이면 `STOP cas-rejected(own-values)`(「다른 기록자」로 잘못 말하지 않는다) ③ `traces_username` 꼴 위반 사례 셋 · 정적 관문 「`$shape` 정규식 일곱 = 하네스 계약표 `$RE`」 ④ 런북 §4 T098 머지 조건(W PASS · SKIP + R 같은 판) · 값 대조 = W 재실행(R은 값을 보지 않는다).

**T099 보정(2026-12-16 · 시험 먼저 — T099 쌍 빌드 때)**: R 하위 정보 줄의 빈 LIST. 라이브 ① · ③에서 정보 줄이 `판독 불가(exit=2 — 판정은 그대로)`였던 것을 vault v2.1.0 `command/kv_list.go`로 확인했다(`-format=json`이면 하위가 없을 때 비-table 갈래가 빈 맵을 `OutputData`로 내고 exit 2 · stderr 0) — 하네스 모의를 그 꼴(stdout `{}` · exit 2)로 바꾸고 사례 `R-18` · `R-18b` · `R-18c` · `R-18d`를 먼저 넣어 빨강을 본 뒤(R-01 · R-18 · R-18b), 블록 R이 그 꼴을 「없음」으로 읽게 고쳤다(stderr가 함께 있으면 그대로 판독 불가). 그 밖 T098 동작은 바꾸지 않았다(§6 「결과」 · §7).

## 1. 파일

| 파일 | 블록 | 종류 | 줄 | 역할 |
|---|---|---|---|---|
| `r1-gc-kv-judge.ps1` | R | 판정(운영자 · 창 D · 쓰기 0) | 286 | `kv/platform/grafana-cloud` 판정 — absent · present(키 일곱 정확) · dead · 키 어긋남 · 읽기 오류 + 하위 `iac` · `alerting`(T099 몫) 있음 · 없음 INFO 한 줄 |
| `w1-gc-kv-seed.ps1` | W | 쓰기(운영자 · 창 D) | 365 | 값 일곱(보안 입력) → 꼴 · 서로 다름(Vault 0) → 도달 · 신원 → root 토큰 → 판정(같으면 SKIP · 다르면 STOP) → `seed` → `kv put -cas=0`(JSON stdin · 그 요청만 `VAULT_MAX_RETRIES=0`) → 되읽기 SHA-256 · v1(비 0이면 CAS여도 재판정) |
| `harness.ps1` | — | 모의 하네스 | 1333 | 블록 둘을 **사례마다 격리된 자식 pwsh**(env 허용 목록)에서 모의로만 돌린다 · 정적 관문 · SELF-home · SELF-canary · 변이 시험(`-Mutate`)(§6) |
| `README.md` | — | — | — | 이 문서 |

줄 수 · sha256(앞 8자)은 마지막 전체 하네스 실행 때의 값이다(T099 보정 2026-12-17 뒤 — 노출 바늘 · 하네스만 · 실행 ID 5ad85ee3c8d4 — 168/168 · 변이 a78e360a8319(46/46)): R `2f098ebb` · W `96f8d1e4` · 하네스 `581ed2c5`. 그 전(T099 보정 2026-12-16 · 빈 LIST · 실행 36144fadf9f8 — 168/168 · 변이 45/45): R · W 같음 · 하네스 `52c817ec`. 그 전(리뷰 보정 뒤 · 컨트롤러 재실행 — W finally 「다음」 안내를 끝 줄에 따라 가르도록 고친 뒤 164/164 · 변이 44/44 · 라이브 세션이 돈 판): R `0ae1666e` · W `96f8d1e4` · 하네스 `e2d1bb4e`. 하네스는 블록 규약 대상이 아니다(빈 줄 · 함수 정의가 있다).

### 블록 공통 규약(블록 글자에서 확인한 것 — 하네스 정적 관문 `ST-static-<블록>`과 같은 판정)

- **둘 모두**: BOM · CR · TAB 0 · 빈 줄 0 · 첫 줄 `& {` · 최상위 문장 1개 · 끝 `}` + LF 1 · UTF-8 유효 · 파서 오류 0 · 본문 첫 문장 `Set-PSDebug -Off`(1곳) · 세션 고정(`$ErrorActionPreference = 'Stop'` · `$WarningPreference = 'Continue'` · `$PSNativeCommandUseErrorActionPreference = $false` · `$WhatIfPreference = $false` · `$ConfirmPreference = 'High'` · `$PSDefaultParameterValues = @{}` · `Set-StrictMode -Version 3.0`) · `try` / `finally` 하나(catch 0 — 예상 밖 예외는 `finally`가 `<접두> STOP error(<단계>)`를 낸 뒤 밖으로 나간다) · `function` · `trap` · `throw` · `exit` 0 · 출력은 `Write-Host` / `Write-Warning`뿐 · `finally` 첫 문장들 = 블록이 만든 `VAULT_TOKEN` · `VAULT_ADDR` 제거(W는 셋째로 `VAULT_MAX_RETRIES` — `put` 바로 뒤에 이미 지우고 예외 때만 여기서) · 마지막 문장 = `Write-Host $end`(끝 줄이 늘 마지막 줄) · 응답 · 로그에서 온 글자는 `\p{Cc}` → `?`(80자 — `$clean`) · `$Error`는 이 실행분만 `finally`가 지운다.
- **계약 상수 한 곳씩**: `$kvPath = 'kv/platform/grafana-cloud'` · `$clusterName = 'vault-cluster-d3b29227'` · `$keys = @('metrics_url', 'metrics_username', 'logs_url', 'logs_username', 'traces_url', 'traces_username', 'token')`(W의 입력 순서) · `$vaultAddr = 'http://127.0.0.1:18200'`.
- **T080 바이트 사본**(하네스가 AST로 뽑은 스크립트블록 글자의 sha256을 `../t080-blocks/` 원본과 대조 — 하나만 바뀌어도 빨강): R · W 공통 = T080 R의 `$eq` · `$has` · `$prop` · `$parseJson` · `$clean` · `$firstErr` · `$tilde` · `$readSecret` · `$clipCheck` · `$state` · `$sameSet` / R만 = T080 R `$readKeys` / W만 = T080 W `$sha` · `$stopWord`. 모듈 로깅 가드 · 실효 확인 문장 뭉치(`$mlKeys = @(` … `STOP module-logging'; return }`)도 T080 R과 끝 줄 접두만 다른 같은 글자다. 블록 파일은 이 줄들을 T080 파일에서 줄 번호로 잘라 붙여 만들었다(손으로 옮겨 적지 않았다).
- **pwsh 7.5 관문**: 첫 판정 = `$PSVersionTable.PSVersion` 7.5 미만이면 `STOP pwsh-version`(아무것도 묻지 않는다 — 런타임으로 재현할 수 없어 하네스가 문장 꼴을 AST로 고정한다).
- **모듈 로깅 4키 가드 + 실효 확인**(T080 그대로): 정책 키(`PowerShellCore\ModuleLogging` HKLM · HKCU + `UseWindowsPowerShellPolicySetting` = 1이면 `Windows\PowerShell\ModuleLogging` 둘) · `Import-Module` 셋 · `Get-Module` Utility · Security · Management의 `LogPipelineExecutionDetails` · Core 스냅인 · `powershell.config.json` 두 곳(값과 무관하게 낱말 `ModuleLogging` · 역슬래시-u가 보이면) — 켜졌거나 확인하지 못하면 `STOP module-logging`. 값이 오가는 어떤 동작보다 먼저다.
- **남는 인자**(T076 W-7 꼴 — 이 쌍에서 더함): 파일 실행의 인자는 `$script:args`로 들어와 조용히 버려진다 — 하나라도 있으면 `STOP args(<n>)`(값 미출력 · 아무것도 묻지 않는다). 붙여 넣은 값이 인자로 들어간 사고를 그 자리에서 멈춘다.
- **판정과 쓰기를 나눈다**: R = 판정(쓰기 0 — `kv put` 코드 경로 0 · 값 입력 0 · 정지점은 root 토큰 하나) · W = 쓰기. W의 앞뒤에는 따로 부르는 R이 선다(R → W → R).
- **Vault에 로그인하는 둘 모두**: `~/.vault-token` 있으면 멈춤 · 창의 `VAULT_*`는 `VAULT_ADDR=http://127.0.0.1:18200`만 허용(그 밖 = 건드리지 않고 이름만 내고 멈춤) · `vault` 첫 해석이 `Application`이 아니면 멈춤(T076 W-7 꼴 — 같은 이름의 함수 · 별칭이 토큰 · 값을 가로채는 길) · `vault status`(닿지 않으면 5 s 뒤 1회 · 미초기화 · sealed · unsealed인데 비 0 exit → 멈춤) → **`cluster_name` = `vault-cluster-d3b29227`(신원 — T076 W-7 리뷰 S-09 · 라이브 확인 2026-11-23)** → root 토큰(보안 입력 · 붙인 직후 클립보드 비움 · `hvs.` 꼴 아니면 Vault로 보내지 않는다) → `token lookup`(정책에 `root`) → 블록이 만든 `VAULT_ADDR` · `VAULT_TOKEN`만 `finally`가 지운다(창에 미리 있던 허용 `VAULT_ADDR`은 남긴다).
- **W의 차례**(컨트롤러 결정 — 바꾸지 않는다): 가드(pwsh · 모듈 로깅 · 남는 인자 · 클립보드 · `~/.vault-token` · `VAULT_*` · `vault` 첫 해석 — vault 호출 0) → **값 일곱**(보안 입력 · 붙일 때마다 클립보드를 비운다) → **꼴 · 서로 다름 판정(Vault 호출 0)** → Vault 도달 · 신원 → root 토큰 → 상태 판정 → 정지점 `seed` → `$env:VAULT_MAX_RETRIES = '0'` → `$json | vault kv put "-cas=0" $kvPath -`(값은 stdin JSON — argv 0) → `VAULT_MAX_RETRIES` 제거 → 되읽기. vault CLI stderr는 화면에 내지 않는다(쓰기 응답은 변수로만 받아 CAS 문구만 본다). `VAULT_MAX_RETRIES=0`은 그 한 요청만이다(리뷰 2026-12-16 — vault CLI는 실패한 요청을 기본 2회 다시 보낸다: 5xx · 연결 끊김 · 타임아웃. 첫 요청이 기록된 뒤 응답만 잃으면 다시 보낸 요청이 CAS에 걸린다 · 읽기는 CLI 기본 재시도 그대로).

## 2. 블록 표

| 파일(블록) | 누가 | 단계 | 창 | 전제 env(비밀 아님) | 하는 일 | 정지점(입력 순서) | 끝 줄(정상 · §4가 전체) |
|---|---|---|---|---|---|---|---|
| `r1-gc-kv-judge.ps1`(R) | 운영자 | ① W 전 · ③ W 뒤 | 창 C(Vault 18200) · 창 D | 없음(`VAULT_ADDR=http://127.0.0.1:18200`만 허용) | 가드 → 도달 · 신원 → root → metadata → (살아 있으면) 키 이름만 → LIST 하위(정보) | root 토큰(보안 입력) | `r1gc=absent` · `r1gc=present(keys=logs_url,logs_username,metrics_url,metrics_username,token,traces_url,traces_username, version=<n>)` |
| `w1-gc-kv-seed.ps1`(W) | 운영자 | ② | 창 C · 창 D | 없음 | §1 「W의 차례」 | ① 값 일곱(`metrics_url` → `metrics_username` → `logs_url` → `logs_username` → `traces_url` → `traces_username` → `token`) ② root 토큰 ③ `seed`(absent일 때만 · 가려진다 · 대소문자 구분) | `w1gc=PASS kv/platform/grafana-cloud v1 keys=7 readback=match`[` (response-lost — readback)`] · `w1gc=SKIP present-same(version=<n>)` |

- **실행 꼴(창 D — 블록마다 새 창)**: `pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t098-blocks\<파일>'` — 절대 경로로만 · 인자 0 · 붙여 넣지 않는다(`<모노레포 절대 경로>` = 이 블록이 커밋된 모노레포 체크아웃 — 상대 꼴은 창이 선 checkout · worktree의 블록을 돌린다). env로 넘기는 것은 없다 — 비밀은 정지점에서만 받는다. 블록은 새 프로세스로 돌고(변수 · env가 프로세스와 함께 사라진다) 끝 줄 바로 위에 창 종료 체크리스트 한 줄을 낸다.
- **값 꼴**(2026-12-16 실측 꼴 — 값은 저장소에 0 · 비밀번호 관리자에만): 블록 W의 `$shape` 표(정규식 · `-cnotmatch` · `\A…\z`)와 `$hint` 표(STOP 안내 글자).

  | 키 | 꼴(정규식) | 흔한 사고 |
  |---|---|---|
  | `metrics_url` | `\Ahttps://prometheus-prod-[0-9]{1,4}-prod-[a-z0-9]+(?:-[a-z0-9]+)*\.grafana\.net/api/prom/push\z` | `http://` · 경로 없음 · 다른 칸의 URL |
  | `logs_url` | `\Ahttps://logs-prod-[0-9]{1,4}\.grafana\.net/loki/api/v1/push\z` | 포털은 호스트만 보여 준다 — 운영자가 `/loki/api/v1/push`를 붙인다(안 붙이면 `shape(logs_url)`) |
  | `traces_url` | `\Ahttps://otlp-gateway-prod-[a-z0-9]+(?:-[a-z0-9]+)*\.grafana\.net/otlp\z` | `/v1/traces`를 붙이면 `shape(traces_url)`(exporter가 붙인다) |
  | `metrics_username` · `logs_username` · `traces_username` | `\A[0-9]{1,16}\z` · 셋이 서로 다르다 | 같은 클립보드를 두 번 = `duplicate(…)` |
  | `token` | `\Aglc_[A-Za-z0-9+/=_-]{32,}\z` | `glsa_`(서비스 계정 — T099 Admin 등) = `sa-token(<키>)` · `hvs.`(Vault) = `vault-token-pasted(<키>)` |

  일곱 모두: 앞뒤 공백은 다듬어 받는다(`.Trim()` — 비밀번호 관리자 · 포털 복사의 끝 공백) · 다듬은 뒤 공백 없는 인쇄 가능 ASCII `\A[\x21-\x7E]{1,1024}\z`(BOM · 전각 · 보이지 않는 글자 · TAB = `charset(<키>)`) · 일곱이 서로 다르다(Ordinal) · `hvs.` · `glsa_`로 시작하는 값은 어느 칸이든 멈춘다. 판정은 입력마다 바로 한다(그 칸에서 멈추고 뒤 칸은 묻지 않는다 — 비밀인 `token`은 마지막에 묻는다).
- **판정(W)**: absent → 쓰기 예정 · present(키 일곱 · 모두 문자열) → 값마다 SHA-256 Ordinal 대조 — 모두 같으면 `SKIP present-same(version=<n>)`(쓰기 0) · 하나라도 다르면 `STOP present-different`(다른 키 이름만 · 덮어쓰지 않는다 — 값 교체는 `docs/runbooks/secret-rotation.md` 회전) · 그 밖 present(키 어긋남 · 문자열 아닌 값) = `STOP present-unexpected` · dead(삭제 · 파기 · v0) · 조회 오류 = STOP.
- **쓰기 결과(W)**(리뷰 보정 2026-12-16 — t080 W처럼 CAS 거부여도 먼저 재판정): `put` 비 0이면 stderr에 CAS 문구(`check-and-set parameter did not match the current version`)가 있든 없든 값 없이 재판정한다.
  - CAS 거부: 재판정이 live v1이 아니면(없음 · dead · v2 이상 · 조회 오류) `STOP cas-rejected`(이 실행의 값인지 확인 불가 — `FAIL`로 단정하지 않는다) · live v1이면 되읽기 → 키 일곱 · 값마다 해시 · v1 일치 = `STOP cas-rejected(own-values)`(이 실행의 값 — 기록된 첫 요청 뒤 다시 간 요청이 CAS에 걸린 꼴 · 다음 = W를 새 창에서 다시 → `SKIP present-same(version=1)`) · 어긋남 = `STOP cas-rejected`(다른 기록자).
  - CAS 아님: 없음 = `FAIL put-rejected(not-written)`(쓰지 않음 — 다시 돌려도 된다) · v1 + 되읽기 일치 = PASS(` (response-lost — readback)`) · v1 + 다름 = `STOP race` · 그 밖 = `STOP unconfirmed`.
  - 되읽기 실패 · 어긋남 = STOP(지우지 않는다 · 다시 쓰지 않는다). 쓰기 뒤 STOP의 값 대조는 W를 새 창에서 다시 돌려서 한다(present면 쓰기 0 — `SKIP present-same` = 같은 값 · `STOP present-different` = 다른 값) — R은 값을 보지 않는다.
  - 컨트롤러 결정(CAS 거부 = STOP)을 지켜 own-values도 PASS가 아니라 STOP으로 둔다 — 끝 상태는 PASS와 같으므로 W 재실행의 `SKIP present-same`이 머지 조건을 채운다(런북 §4 T098).
- **R의 하위 정보 줄**: `vault kv list -format=json kv/platform/grafana-cloud/`의 이름에서 `iac` · `alerting`(T099 — `eso-platform` deny · `infra/grafana` 전용)이 있는지만 내고 그 밖 이름은 수만 낸다 — 판정에 쓰지 않는다(LIST 403이면 「판독 불가」 · 판정 그대로). 하위가 없으면 vault CLI가 `-format=json`에서 stdout `{}` · exit 2(stderr 0)로 끝나므로 그 꼴을 「없음」으로 읽는다(T099 보정 2026-12-16 — table 꼴의 stderr `No value found at …` · exit 2도 그대로 「없음」 · `{}`와 stderr 오류 줄이 함께면 「판독 불가」).

## 3. 판정 셋 · 끝 줄 문법

- **판정 셋**(T080 그대로): `WAIT` = 과도 상태(Vault 닿지 않음) — 쓰기 0 · 5 s 뒤 블록 안에서 1회 다시 보고, 그래도면 끝 줄 WAIT(그 뒤는 사람이 다시 돌린다) / `FAIL` = 확정 실패이며 쓰지 않았음이 확인됨(`put-rejected(not-written)` — 원인을 고친 뒤 다시 돌려도 된다) / `STOP` = 사람 판단(보안 사건 후보 · 모호 · 다음 단계 금지 — 값 꼴 · 붙여 넣기 사고 · 신원 다름 · kv 상태 기대 밖 · 기록 여부 미확인 · 예상 밖 예외).
- **정상 끝 줄**은 블록마다 정한 꼴이다(R `absent` · `present(…)` / W `PASS …` · `SKIP present-same(…)`). 비정상 갈래의 끝 줄은 판정 셋만 쓴다 — 하네스가 모든 사례의 끝 줄을 블록별 문법으로 대조한다:
  - R: `\Ar1gc=(absent|present\(keys=logs_url,logs_username,metrics_url,metrics_username,token,traces_url,traces_username, version=[0-9]+\)|(WAIT|FAIL|STOP) \S.*)\z`
  - W: `\Aw1gc=(PASS kv/platform/grafana-cloud v1 keys=7 readback=match( \(response-lost — readback\))?|SKIP present-same\(version=[0-9]+\)|(WAIT|FAIL|STOP) \S.*)\z`
- 접두 `r1gc=` · `w1gc=`는 T080 블록(`r1=` · `w1=`)과 헷갈리지 않게 따로 잡았다. `INFO` 줄은 끝 줄이 아니다. 끝 줄은 늘 마지막 출력 줄이다(`finally`의 마지막 문장) — 그 바로 위 줄은 창 종료 체크리스트다. Ctrl+C로 끊으면 `finally`의 출력이 보이지 않을 수 있다(정리는 그래도 돈다).

## 4. 블록마다 끝 줄 전부(코드 글자 그대로 — `<…>` = 블록이 채우는 값)

### 4.1 R(`r1-gc-kv-judge.ps1`)

- 정상: `r1gc=absent` · `r1gc=present(keys=logs_url,logs_username,metrics_url,metrics_username,token,traces_url,traces_username, version=<n>)`(키 이름 = 읽은 이름의 Ordinal 정렬 — present는 일곱이 정확할 때만이라 늘 이 글자)
- 창 · 전제(아무것도 묻지 않았다): `r1gc=STOP pwsh-version` · `r1gc=STOP module-logging` · `r1gc=STOP args(<n>)` · `r1gc=STOP clipboard-history-on` · `r1gc=STOP clipboard-sync-on` · `r1gc=STOP clipboard-unreadable`
- Vault: `r1gc=STOP vault-token-file` · `r1gc=STOP vault-env` · `r1gc=STOP vault-cli-missing` · `r1gc=STOP vault-cli-not-application` · `r1gc=WAIT vault-unreachable` · `r1gc=STOP vault-uninitialized` · `r1gc=STOP vault-sealed` · `r1gc=STOP vault-status` · `r1gc=STOP vault-identity` · `r1gc=STOP input-empty(root-token)` · `r1gc=STOP token-form` · `r1gc=STOP token-lookup` · `r1gc=STOP token-not-root`
- 판정(재시도 없음): `r1gc=STOP read-error(metadata)` · `r1gc=STOP dead(version=<n>)`(현재 판 삭제 예약 · 파기 · `current_version` 0 · 현재 판 항목 없음) · `r1gc=STOP read-error(kv-get)` · `r1gc=STOP present-unexpected`(키 모자람 이름 · 여분 수만)
- 예상 밖: `r1gc=STOP error(<단계>)` — 단계 = `start` · `module-logging` · `args` · `clipboard` · `vault` · `root-token` · `judge`
- 정보 줄(끝 줄 아님 · absent · present 갈래에서 끝 줄 두 줄 위): `INFO kv/platform/grafana-cloud/ 아래(T099 몫 — eso-platform deny · 판정 밖 · LIST 이름만): iac=<있음|없음> · alerting=<있음|없음> · 그 밖 <n>개` · 빈 LIST(`-format=json` — stdout `{}` · exit 2 · stderr 0 — T099 보정 2026-12-16)와 stderr `No value found at …` · exit 2는 `… iac=없음 · alerting=없음 · 그 밖 0개` · 그 밖 LIST 실패면 `… 판독 불가(exit=<rc> — 판정은 그대로)`
- 다음: `absent` → 블록 W / `present(…)` → 블록 W를 돌려 값을 대조한다(리뷰 보정 2026-12-16 — R은 값 · 해시를 보지 않아 같은 값인지 모른다 · present면 W는 쓰기 0: `SKIP present-same(version=<n>)` = 비밀번호 관리자 값과 같다 → 다시 R → 컨트롤러가 G-PR1 판단 · `STOP present-different` = 다르다 → 사람 판정 · 다시 시드하지 않는다) / STOP · WAIT → 멈추고 사람 판정(덮어쓰지 않는다 · `vault kv get`으로 값을 화면에 내지 않는다)
- 머지 조건(런북 §4 T098): W 끝 줄 `PASS …` 또는 `SKIP present-same(version=<n>)` + R 끝 줄 `present(…, version=<같은 n>)`.

### 4.2 W(`w1-gc-kv-seed.ps1`)

- 정상: `w1gc=PASS kv/platform/grafana-cloud v1 keys=7 readback=match` · 응답 유실 뒤 되읽기로 이 실행의 값임을 확인하면 끝에 ` (response-lost — readback)` · `w1gc=SKIP present-same(version=<n>)`(이미 v<n> · 키 일곱 · 값마다 해시 같음 — 쓰기 0 · `seed` 정지점 없음)
- 창 · 전제(값을 묻기 전 · vault 호출 0): `w1gc=STOP pwsh-version` · `w1gc=STOP module-logging` · `w1gc=STOP args(<n>)` · `w1gc=STOP clipboard-history-on` · `w1gc=STOP clipboard-sync-on` · `w1gc=STOP clipboard-unreadable` · `w1gc=STOP vault-token-file` · `w1gc=STOP vault-env` · `w1gc=STOP vault-cli-missing` · `w1gc=STOP vault-cli-not-application`
- 값(그 칸에서 멈춤 · Vault 호출 0 · 쓰기 0 — `<키>` ∈ 일곱): `w1gc=STOP input-empty(<키>)` · `w1gc=STOP vault-token-pasted(<키>)` · `w1gc=STOP sa-token(<키>)` · `w1gc=STOP charset(<키>)` · `w1gc=STOP shape(<키>)` · `w1gc=STOP duplicate(<앞 키>,<키>)`
- Vault 도달 · 신원 · root 토큰(값 단계 뒤 · 쓰기 0): `w1gc=WAIT vault-unreachable` · `w1gc=STOP vault-uninitialized` · `w1gc=STOP vault-sealed` · `w1gc=STOP vault-status` · `w1gc=STOP vault-identity` · `w1gc=STOP input-empty(root-token)` · `w1gc=STOP token-form` · `w1gc=STOP token-lookup` · `w1gc=STOP token-not-root`
- 판정(쓰기 0): `w1gc=STOP read-error(metadata)` · `w1gc=STOP dead(version=<n>)` · `w1gc=STOP read-error(kv-get)` · `w1gc=STOP present-unexpected` · `w1gc=STOP present-different`
- 쓰기: `w1gc=STOP aborted(seed)` · `w1gc=STOP cas-rejected(own-values)` · `w1gc=STOP cas-rejected` · `w1gc=FAIL put-rejected(not-written)` · `w1gc=STOP unconfirmed` · `w1gc=STOP race` · `w1gc=STOP readback-unread` · `w1gc=STOP readback(keys)` · `w1gc=STOP readback(hash)` · `w1gc=STOP readback(version)`
- 예상 밖: `w1gc=STOP error(<단계>)` — 단계 = `start` · `module-logging` · `args` · `clipboard` · `vault`(로컬 전제 · 도달 · 신원) · `values` · `root-token` · `judge` · `seed` · `put` · `readback`
- 쓰지 않는 것: `kv patch` · `kv delete` · `kv metadata delete` · `kv destroy` · `kv rollback` · `kv list`(하네스 모의가 보면 위반) · 다시 쓰기(블록 재시도 0 · `put` 한 요청은 `VAULT_MAX_RETRIES=0`이라 vault CLI 재전송도 0 — 하네스가 호출마다 본다).

## 5. 클립보드 규칙

- **점검 공통 함수 `$clipCheck`**: T080 R의 바이트 사본(하네스 sha256 대조). R · W 둘 다 첫 보안 입력 · Vault 호출보다 **먼저** 부른다(W는 값 일곱보다도 먼저). 읽기만 한다(정확한 값 이름 · DWORD만 · 레지스트리 쓰기 0): 정책 `HKLM\SOFTWARE\Policies\Microsoft\Windows\System`의 `AllowClipboardHistory` · `AllowCrossDeviceClipboard`가 있으면 정책이 이긴다(0 = 꺼짐 확정) · 사용자 `HKCU\Software\Microsoft\Clipboard`의 `EnableClipboardHistory`(기록) · `EnableCloudClipboard` · `CloudClipboardAutomaticUpload`(동기화 — **문서가 없는 추론 후보**) · 1 = 켜짐 → `STOP clipboard-<history|sync>-on` · 0 = 꺼짐 · 키 · 값 없음 = 기록은 `INFO clipboard-history=default-off`, **동기화는 `INFO clipboard-sync=unverified(…)`**(꺼짐 확정이 아니다 — 창 D 체크리스트가 사람 눈으로 본다) · 0 · 1 밖 DWORD · DWORD 아님 · 그 밖 읽기 예외 = `STOP clipboard-unreadable`(fail-closed).
- **STOP 안내**: T080 글자 그대로(root 토큰 안내) + W는 한 줄 더 — 「이미 Grafana Cloud 값(특히 token)을 비밀번호 관리자에서 복사했다면 Win+V 기록 「모두 지우기」 · 동기화가 켜져 있었다면 그 값도 노출 가능 — 사용자에게 보고(token 회전 = secret-rotation.md)」.
- **비움**: 보안 입력(R = root 토큰 · W = 값 일곱 + root 토큰)마다 그 입력 **바로 다음 동작**으로 `Set-Clipboard -Value $null`(T080 `$readSecret` — 붙여 넣은 값을 지운다)을 하고 `finally`에서 한 번 더 비운다. 블록에는 비지 않은 값을 클립보드에 올리는 코드 경로가 없다(하네스가 보면 위반). 하네스는 모든 사례에서 「보안 입력 → 바로 다음 = 비움」을 사건 순서로 본다.
- 한 칸을 붙여 넣으면 클립보드가 비므로 같은 값을 두 칸에 잘못 붙여 넣으면 두 번째는 빈 입력(`input-empty(<키>)`)이 되거나 — 사람이 같은 값을 다시 복사했다면 — `duplicate(…)`로 멈춘다.
- **창 닫기 · 프로세스 종료에는 `finally`가 돌지 않는다** — 블록을 창 닫기로 끝냈으면 새 창에서 `Set-Clipboard -Value $null`.

## 6. 하네스(`harness.ps1`)

### 사용

- `chcp.com 65001 >/dev/null; pwsh -NoProfile -File ./specs/003-platform-foundation/design/t098-blocks/harness.ps1 -Work <스크래치 디렉터리> [-Only '<사례 패턴,…>'] [-Show '<사례 패턴>'] [-Dir <블록 사본 디렉터리>] [-List]` — Git Bash에서는 `chcp.com 65001`이 없으면 한글 요약이 깨진다. PowerShell 창에서는 `pwsh -NoProfile -File .\specs\003-platform-foundation\design\t098-blocks\harness.ps1 -Work <스크래치>`.
- **늘 `-Work <스크래치>`를 준다** — 하네스는 파일을 지우지 않는다(사례 픽스처 · 함정 · 결과 파일이 `<Work>\run-<실행 ID>\` 아래에 남는다 — 전체 1회 ≈ 20 MB · 사용자 기록 2026-12-11 「하네스 홈 격리」 사고 뒤 하네스는 삭제 경로를 두지 않는다). 결과 파일에는 실행자 env 값이 없다(자식 env 허용 목록 · env 대조는 자식 메모리 · SELF-canary가 매 실행 확인) — 다 본 뒤 `-Work`를 지워도 된다. 같은 시각에 여럿을 돌리지 않는다(자식 프로세스가 많다).
- **리뷰 보정 전(2026-12-16 오전까지)의 실행 결과**: 자식이 하네스를 부른 셸의 env를 물려받아 사례마다 `ctl\result.json`(`envText` · `envAt`)에 `이름=값`으로 남겼다 — 그때의 `-Work`(이 세션 스크래치 `hw-*` · 리뷰어 스크래치)는 실행자 세션 자격을 담고 있으니 지운다(리뷰어 스크래치는 리뷰가 지웠다).
- `-Only` = 쉼표로 나눈 와일드카드(사례 id · `-like`). 블록 묶음: R `ST-static-R,R-*,CB-R-*,ML-R-*,PV-R-*,ERR-R` · W `ST-static-W,W-*,CB-W-*,ML-W-*,PV-W-*,ERR-W-*`(`W-*`는 값 단계 `W-V-*`를 포함한다) · 차례 `SC-*`. 정적 관문은 `-Only`와 무관하게 늘 계산한다(관문이 FAIL이면 그 블록의 런타임 사례를 돌리지 않는다). 반복 중에는 영향 받는 묶음만, 마감에 `-Only` 없이 한 번(종료 코드 0 = 전부 PASS · SELF-home 같음).
- **변이 시험**: 같은 꼴에 `-Mutate`(`-Only`는 변이 id 패턴) — §6 「변이 시험」.
- 판정 = 끝 요약(`사례 PASS n / n` · `단언 PASS n / n`) + `SELF-home` 줄 + 종료 코드. `FAIL <id>` 줄 아래 `↳`가 첫 실패 단언 셋이다.

### 격리 · 모의 · 가드

- **사례마다 자식 pwsh 프로세스**(사용자 기록 2026-12-11 「하네스 홈 격리」): **자식 env는 허용 목록으로 새로 만든다**(리뷰 보정 2026-12-16 — 그전 거부 목록 방식은 실행자 셸의 다른 자격을 물려받아 결과 파일에 남겼다): 부모 값을 옮기는 시스템 이름(`SystemRoot` · `windir` · `SystemDrive` · `ComSpec` · `PATHEXT` · `OS` · `NUMBER_OF_PROCESSORS` · `PROCESSOR_*` — 비밀 아님) + `HOME` · `USERPROFILE` · `HOMEDRIVE` · `HOMEPATH` · `APPDATA` · `LOCALAPPDATA` · `TEMP` · `TMP` · `OneDrive` · `OneDriveConsumer` · `OneDriveCommercial` = 사례 픽스처 `…\<사례>\home` 아래 · `PATH` = 함정 + 실물 도구 디렉터리를 뺀 PATH · `PSModulePath` = `$PSHOME\Modules` · `KUBECONFIG` = 없는 경로 · `POWERSHELL_TELEMETRY_OPTOUT=1` · `POWERSHELL_UPDATECHECK=Off` + 사례가 준 env만(모든 런타임 사례가 블록 전 · 뒤 env **이름**이 이 목록 ∪ 사례 env 안인지 본다) · 표준 입력 = 닫힌 파이프(실물 콘솔 입력 0). 자식은 시작하자마자 `$HOME` · `$env:USERPROFILE` · `[IO.Path]::GetTempPath()` · `$PROFILE.CurrentUserAllHosts` · `APPDATA` · `LOCALAPPDATA` · `TEMP` · `TMP` · `OneDrive*`를 보고하고 부모가 모두 픽스처 홈 아래인지 본다(모든 런타임 사례의 단언). `~/.vault-token` 사례는 픽스처 홈에 실제 파일을 심고, 블록의 `Test-Path "$HOME/.vault-token"` 경로가 픽스처 홈인지도 본다.
- **SELF-home**: 하네스 시작 · 끝(변이 모드도)에 실제 프로필(`[Environment]::GetFolderPath('UserProfile')`)의 `.kube`(맨 위 항목) · `.cloudflared`(전부) 목록 — **이름 · 수정 시각만**(파일 내용을 읽지 않는다) — 을 대조한다. 다르면 exit 1(같은 시각에 사람이 kubectl · cloudflared로 그 디렉터리를 바꾸면 거짓 빨강이 날 수 있다 — 다시 돌려 본다).
- **SELF-canary**(리뷰 보정 2026-12-16): 하네스 시작 때 하네스 프로세스 env에만 무작위 표지 `HX_T098_CANARY`(`hx-canary-<32 hex>`)를 둔다(변이 모드의 중첩 하네스는 같은 값을 물려받는다). 끝에 이 실행 디렉터리(`run-<ID>` — 변이 모드는 `mut-<ID>`까지) 아래 **모든 파일**(결과 · 사례 설정 · 픽스처 홈 · 함정)에서 그 값을 UTF-8 · UTF-16LE 바이트로 찾는다 — 1개라도 있거나 판독 불가 파일이 있으면 exit 1(값은 출력하지 않는다 · 사례별 노출 검사는 픽스처 홈만 보므로 `ctl\`의 누출은 이 검사가 잡는다).
- **함수 가림(자식 안)**: `vault`(메모리 kv v2 — metadata · get · list · put `-cas` · 결함 손잡이 · 실물처럼 `token lookup` 응답 `data.id`에 토큰 평문) · `Read-Host`(대본 입력 — 값은 기록하지 않고 프롬프트 · 가림 여부만) · `Set-Clipboard`(빈 값만 · 값이 오면 위반) · `Set-PSDebug` · `Start-Sleep`(자지 않는다) · `Get-ItemProperty` · `Get-ItemPropertyValue`(레지스트리 읽기 모형 — DWORD · QWORD · 문자열 꼴) · `Import-Module` · `Get-Module` · `Get-Command`(`ForEach-Object` Core 스냅인 · `vault` 첫 해석 모형 — app · missing · function) · `Test-Path` · `Get-Content`(설정 파일 모형 · `~/.vault-token`은 실물 픽스처) · `Remove-Item`(Env:만). 쓰기 · 프로세스 · 네트워크 · 전사 명령(`Set-ItemProperty` · `New-Item` · `Set-Content` · `Out-File` · `Tee-Object` · `Start-Transcript` · `Invoke-Expression` · `Start-Process` · `Invoke-WebRequest` · `Get-Clipboard` · `Add-Type` · `curl.exe` · `kubectl` · `tofu` · `vault.exe` …)은 부르면 위반이다. 블록을 돌리기 전에 모의 이름이 모두 함수로 풀리는지 · 실물 `vault` · `kubectl` · `tofu` · `oci` · `gh`가 함정 디렉터리 밖 PATH에 없는지 확인한다(가드).
- **실물 차단**: 실물 실행 파일 디렉터리를 자식 PATH에서 빼고 맨 앞에 함정 디렉터리(`.cmd` — 불리면 표식 파일 · exit 97)를 둔다 — 사례마다 표식 수 0을 본다.
- **비밀 · 바늘**: 가짜 값은 실행 중에 만든다(SHA-512 파생 · `MOCK` 표지 · 실측 꼴 그대로 — 파일에 토큰 꼴 리터럴 0). 바늘 = 사례가 심은 값 전부(입력 · kv 모든 판 · 경합 · 변조 값 · root · 틀린 토큰 · 남는 인자 값 등) — 전체 · base64 · SHA-256 hex(대 · 소문자 · 전체 · 앞 8–16자) · SHA-256 digest base64 · URL은 호스트 · 토큰 꼴 값은 8자 조각(**T099 보정 2026-12-17 — 하네스만**: 해시 바늘이 전체 · 앞 16자뿐이던 때는 「해시 앞 8자」 출력이 바늘 밖이었다 — 변이 `mW-print-hash8` · `ST-detector` 양성 셋이 그 구멍을 보인 뒤 T099 하네스와 같은 바늘로 고쳤다 · 블록 R · W는 바이트 그대로). 노출 검사 면 = 화면(모든 스트림) · 자식 stdout · stderr · 프롬프트 · vault argv · `Set-Clipboard` 값 · `$Error` · 예외 글자 · 사건 · 위반 기록 · 모의 호출 시점 env(`VAULT_TOKEN` · 사례 env 밖) · 블록 뒤 env · 바뀐 전역 · **픽스처 홈 아래 모든 파일**. env 두 면은 부모가 자식을 띄우기 전에 만든 바늘(가짜 값과 그 파생 — `case.json`)로 **자식이 자기 메모리에서** 대조하고 첫 바늘의 길이만 결과에 쓴다(env 값은 파일로 나가지 않는다 · 변이 `mW-envleak`이 이 대조가 살아 있음을 보인다). `ST-detector`가 검출기를 양성(전체 · 조각 · base64 · 해시 · URL · 호스트 · username · root · 해시 앞 8자 · 앞 12자 · digest base64 — 뒤 셋은 T099 보정 2026-12-17) · 음성(블록 정상 문구 · 꼴 설명) 표본으로 먼저 확인한다.

### 공통 사후 조건(모든 런타임 사례)

자식 정상 종료(90 s · exit 0 · 결과 파일) · 자식 가드 · 홈 격리 · 자식 env 이름 ⊆ 허용 목록 ∪ 사례 env(블록 전 · 뒤) · 끝 줄 정확 · 끝 줄 문법 · 예외 0(ERR 사례는 모의가 던진 예외 1) · Want · NotWant · 노출 0(면 열하나) · 화면 제어 문자 0 · 화면 오류 레코드 0(vault stderr 원문을 내지 않는다) · `$Error`에 블록이 남긴 기록 0 · 첫 동작 = `Set-PSDebug -Off` 1회 · 모듈 로깅 확인이 값이 오가는 첫 동작보다 먼저 · 보안 입력 바로 다음 동작 = 클립보드 비움 · (지정 시) 클립보드 점검이 첫 보안 입력 · Vault보다 먼저 · 위반 0 · 함정 표식 0 · 성공 스트림 0 · `Set-Clipboard`는 빈 값만 · 입력마다 대본 값이 있었다 · 값 · 토큰 = `-AsSecureString` · 정지점 단어 = `-MaskInput` · 남은 입력 수 정확 · 블록이 만든 `VAULT_TOKEN` · `VAULT_ADDR` · `VAULT_MAX_RETRIES` 없음(미리 있던 허용 `VAULT_ADDR`은 그대로) · vault 호출마다 `VAULT_MAX_RETRIES` = `kv put`이면 `0` · 그 밖이면 없음 · (판정 블록) `kv put` 0 · (지정 시) Vault 호출 0 · 보안 입력 0 · `INFO vault CLI` 줄 · `vault status`가 root 토큰 프롬프트보다 먼저.

### 정적 관문 · 구조(`ST-static-<블록>` — 블록마다 런타임 사례보다 먼저 · 관문이 FAIL이면 그 블록의 런타임 사례를 돌리지 않는다)

파일 바이트(BOM · CR · TAB 0 · UTF-8 · 끝 `}` + LF) · 첫 줄 · 빈 줄 0 · 파서 오류 0(관문) · 최상위 한 문 · 명령 허용 목록(관문) · 정적 .NET 호출 허용 목록 · 금지 형(IO · Environment · Process · Net · Console · 레지스트리 · ScriptBlock …)(관문) · `$Host`는 `$Host.UI.RawUI.FlushInputBuffer()` 한 꼴만(관문) · 파일 리다이렉트 `$null`만(관문) · `function` · `trap` · `throw` · `exit` 0(관문) · 첫 문장 · 세션 고정 · try 1 + finally · catch 0 · finally 출력 규칙 · finally 첫 문장들(R 둘 · W 셋 — `VAULT_MAX_RETRIES` 포함) · 마지막 = `Write-Host $end` · `Read-Host` 수(R 1 · W 2) · 정지점 헬퍼 안 · 바로 앞 입력 버퍼 비움 · 보안 입력 = `-AsSecureString` · 단어 = `-MaskInput` · vault 호출 꼴(R = `version` · `status` · `token lookup` · `kv metadata get` · `kv get -format=json` · `kv list -format=json` · W = 그 넷 + `$json | vault kv put "-cas=0" $kvPath -` 정확히 1곳 · R에 `kv put` 0) · 모듈 로깅 4키 가드 문장 · `MOCK` · 비밀처럼 보이는 상수 · `hvs.` · `glc_` · `glsa_` 뒤 영숫자 · `Start-Transcript` · `$env:KUBECONFIG` 0 · `$env:` 대입 = `VAULT_ADDR` · `VAULT_TOKEN`만(W는 + `VAULT_MAX_RETRIES`) · `$global:` 대입 = `LASTEXITCODE`만 · pwsh 7.5 관문 문장 정확 · 계약 상수 한 곳씩 · T080 바이트 사본 sha256 · 모듈 로깅 문장 뭉치 · (W) `$shape` = `[ordered]` · 키 = 일곱(입력 순서) · **정규식 일곱 = 하네스 계약표 `$RE`**(작은따옴표 상수 글자 Ordinal — 리뷰 보정 2026-12-16: 키 · 순서만 보던 관문은 정규식을 느슨하게 바꿔도 초록이었다 · 관문 아닌 단언이라 런타임 사례를 막지 않는다 — §2 꼴 표와 같은 글자) · (R) 값 입력 0 · JSON 쓰기 0.

### 사례 묶음

`-List` = **168**(정적 3 · 런타임 165 — 모두 자식 프로세스 · 리뷰 보정 전 149 · T099 보정 전 164). 「묶음」은 하네스 끝 요약의 「묶음별」 이름이다.

| 묶음 | 사례 id | 수 | 무엇 |
|---|---|---|---|
| ST | `ST-static-R` · `ST-static-W` · `ST-detector` | 3 | 정적 관문 · 구조 · T080 바이트 사본 · 노출 검출기 자기 확인(양성 11 · 음성 1 — T099 보정 2026-12-17로 양성 셋 더함) |
| CB | `CB-<R\|W>-<갈래>` | 14 | 클립보드 점검 일곱 갈래(`default` · `absent` · `policy-off` · `hist1` · `sync1` · `unreadable` · `qword`) × 둘 — STOP 갈래는 입력 · Vault 0 · W는 Grafana 값 안내 줄 |
| ML | `ML-<R\|W>-<갈래>` | 12 | 모듈 로깅(`policy` · `winpol` · `eff` · `core` · `cfg` · `escape`) × 둘 — 클립보드 · vault 해석 · 입력 0 |
| PV | `PV-<R\|W>-<갈래>` | 40 | 창 전제 일곱(`tokfile` · `env` · `env-addr` · `env-other` · `cli` · `cliapp` · `args`) · Vault 도달 · 신원 여덟(`unreach` · `garbage` · `uninit` · `sealed` · `status` · `identity` · `identity-absent` · `identity-ctrl`) · root 토큰 다섯(`empty` · `form` · `glc-at-root` · `lookup` · `notroot`) × 둘 — W의 도달 · 신원 갈래는 값 일곱 뒤 · root 토큰 입력 0 |
| R | `R-01` – `R-18d` | 22 | absent · present v1 · v3 · dead 셋 · 키 여섯 · 여덟 · metadata · kv get 403 · 하위 정보 셋 · data 꼴 · metadata 꼴 · 재시도 · 제어열 · 미리 있는 `VAULT_ADDR` · **빈 LIST 넷**(T099 보정 — `R-18` absent + `{}` · exit 2 → 없음 · `R-18b` present + `{}` → 없음 · `R-18c` 옛 모형 stderr → 없음 · `R-18d` `{}` + stderr 오류 → 판독 불가) |
| W | `W-01` – `W-25` | 29 | PASS(stdin JSON · `-cas=0` · put 시점 `VAULT_MAX_RETRIES=0` · 키 일곱 · kv v1 = 입력 그대로) · SKIP 둘 · present-different 둘 · present-unexpected 둘 · dead 둘 · `aborted(seed)` · CAS 넷(`W-07` 다른 기록자 → `cas-rejected` · `W-23` 이 실행의 값 → `cas-rejected(own-values)` · `W-24` 재판정 실패 · `W-25` 재판정 absent → 둘 다 `cas-rejected` — 모두 재판정 metadata 2회) · `put-rejected` · 응답 유실 PASS 둘(`W-09` · `W-22` 실물 CLI 모형 — `VAULT_MAX_RETRIES=0`이면 다시 보내지 않는다) · race · unconfirmed 둘 · 되읽기 다섯 · 판정 읽기 오류 둘 · 앞뒤 공백 다듬기 · finally 정리 순서 + `VAULT_MAX_RETRIES` 는 put 바로 뒤 제거 |
| WV | `W-V-*` | 26 | 값 단계 — 빈 입력 둘 · `hvs.` 둘 · `glsa_` 둘 · charset 넷(공백 · TAB · 전각 · BOM) · shape 열하나(http · 호스트 · 경로 · 로그 호스트만 · `/v1/traces` · `metrics_username` 영문 · **`traces_username` 영문 · URL · 17자리**(리뷰 보정) · 토큰 접두 · 짧은 토큰) · 칸 바꿔 붙이기 셋 · duplicate 둘 — 모두 Vault 호출 0 · 보안 입력 = 그 칸까지 |
| SC | `SC-01-1` – `SC-05-4` | 19 | 실행 차례(같은 모의 kv를 이어 쓴다) — R absent → W PASS → R present v1 → W 다시 SKIP / R → W `shape` STOP → R absent / R → W PASS → W 다른 token STOP → R present v1 / **R → W `cas-rejected(own-values)` → W 다시 SKIP present-same(version=1) → R present v1 / R → W `cas-rejected`(다른 기록자) → W 다시 = `present-different`(값 대조 · 쓰기 0) → R present v1(R만으로는 구별 안 됨)**(리뷰 보정 — 런북 「값 대조 = W 재실행」) |
| ERR | `ERR-R` · `ERR-W-status` · `ERR-W-put` | 3 | 모의가 던진 예상 밖 예외 → catch 없이 `finally`가 `STOP error(<단계>)`를 끝 줄로 낸 뒤 예외 1 · 예외 글자에 값 0 |

### 결과

- 시험 먼저(빨강 — 첫 빌드): 블록 파일이 없을 때 전체 1회 = **사례 0/149**(정적 관문 「블록 파일 존재」 FAIL — 런타임 사례 0 실행 · 실행 ID eff5f7039ffa) → 스크래치 사본의 빈 블록(`& { Write-Host '<접두>STOP stub' }`)으로 = **사례 1/149**(`ST-detector`만 — 블록과 무관 · 런타임 146이 자식에서 돌아 끝 줄 · 순서로 빨강 · 179.6 s · 실행 ID 08cabcaef152).
- 첫 빌드의 전체 1회(2026-12-16 · 실행 ID d686cb49e148): 사례 149/149 · 단언 5,361/5,361 · 236.1 s · exit 0 — 이 실행과 그 전 실행의 `-Work`에는 실행자 env가 남아 있다(§6 「사용」).
- **리뷰 보정의 빨강**(시험 먼저 · 2026-12-16):
  - env 누출(finding 1 · 4): 표지 · 자식 env 이름 단언 · SELF-canary를 먼저 넣고 **최소 env 실행기**(하네스 부모 env = 시스템 이름 · 프로필 경로 · 최소 PATH 21개 — 이 세션의 실제 자격을 디스크에 다시 남기지 않으려고)로 `-Only 'R-01,W-01,PV-W-env'` = **사례 0/3** · 세 사례 모두 「자식 env 이름 밖 = `HX_T098_CANARY`(블록 전 · 뒤)」 · **SELF-canary 발견 3/17 파일**(= 세 `result.json`) · exit 1(실행 ID cb48c62325ad) → 고친 뒤 같은 실행기 · 이 세션 env 그대로 둘 다 3/3 · SELF-canary 0. 이 세션 env 중 허용 목록 밖 이름 64개(값 8자 이상 · 자격꼴 이름 4개 포함)의 값을 전체 실행 · 변이 실행 디렉터리의 모든 파일과 대조 = 발견 0(이름 · 수만 출력).
  - `traces_username`(finding 5): 사례 · 관문을 넣기 전에 변이 `mW-shape-traces-user`(cases `W-V-*`) · `mW-shape-static`(cases `ST-static-W`)부터 넣고 돌림 = **둘 다 SURVIVED**(실행 ID 30bc1453565e) → 사례 셋 · `$shape` = `$RE` 단언을 넣은 뒤 = 둘 다 KILLED · 새 사례는 원본 블록에서 PASS.
  - CAS(finding 2): 모의 `retryLost`(첫 요청 기록 뒤 응답 유실 — `VAULT_MAX_RETRIES`가 `0`이 아니면 CLI가 다시 보내 CAS에 걸린다) · `commitCas` · `casPhantom` · 호출마다 `VAULT_MAX_RETRIES` 기록 · `W-22`–`W-25` · `SC-04` · `SC-05` · 정적 `finally` 셋째 문장을 먼저 넣고 원본 W로 돌림 = **사례 7/17**(실행 ID 65dc4923e342) — `W-22`는 실물 CLI 모형에서 이 실행의 값이 v1인데도 `w1gc=STOP cas-rejected`(리뷰가 말한 오분류 그대로) · `W-23` · `SC-04-2` 끝 줄 · `W-07` · `W-24` · `W-25` 재판정 0 · put 시점 `VAULT_MAX_RETRIES` 없음 · `ST-static-W` `finally` 셋째 문장 없음 → W를 고친 뒤 17/17.
- **전체 1회**(리뷰 보정 뒤 · 2026-12-16 · 이 디렉터리의 블록 · `-Work` 스크래치 · `-Only` 없음 · 실행 ID 21224fde9570): **사례 164/164 · 단언 6,394/6,394 · 225.9 s · exit 0** · SELF-home 전후 같음 · **SELF-canary 0(파일 651)**.
- 초록으로 가는 동안 고친 것은 하네스 결함뿐이다(블록 글자는 처음 조립한 그대로 초록): 반복 변수 `$v`가 가짜 값 `$V`를 덮었다(PowerShell 변수 이름은 대소문자 무관 → `$VAL`) · `Run-Scenario`의 `$kv`가 `$KV`를 동적 범위로 가렸다 · `@($null).Count` = 1이라 모의 `Get-Command`가 없는 `-CommandType`을 있다고 봤다(→ `$PSBoundParameters`) · `pwsh -File` 자식의 드라이버 변수가 전역이라 「바뀐 전역」 바늘에 섞였다(→ `Hx` 접두) · 입력 값의 낱말 조각이 사건 글자와 겹친 거짓 양성(`vault-to` ↔ `.vault-token` — 무작위 꼴 값으로) · 검출기 양성 표본이 호스트를 잘라 냈다 · `kv put` 요소 수(`2>&1`은 요소가 아니라 리다이렉트).
- 묶음별: ST 3 · CB 14 · ML 12 · PV 40 · R 18 · W 29 · WV 26 · SC 19 · ERR 3 — 모두 초록 · 돌기 전 · 뒤 블록 둘 · 하네스 sha256 같음.
- **T099 보정(2026-12-16 · 빈 LIST 정보 줄 — 시험 먼저)**:
  - 빨강: 하네스 모의의 빈 LIST를 실물 `-format=json` 꼴(stdout `{}` · exit 2 · stderr 0 — 손잡이 `listEmpty` = `json` 기본 · `stderr` 옛 모형 · `jsonErr`)로 바꾸고 `R-18` · `R-18b` · `R-18c` · `R-18d`를 넣은 뒤 고치기 전 블록 R로 `-Only 'ST-static-R,R-*'` = **사례 20/23**(실행 ID ca584e020309) — `R-01` · `R-18` · `R-18b`가 정보 줄 `판독 불가(exit=2 …)`(라이브 ① · ③과 같은 글자)로 빨강 · `R-18c` · `R-18d`는 고치기 전에도 초록(옛 갈래 · fail-closed 갈래).
  - 초록: 블록 R에 빈 LIST 판정(`$listEmpty` — exit 2 · stderr 0 · stdout이 빈 JSON 객체) 한 갈래를 더한 뒤 같은 묶음 23/23(실행 ID 26ece5e9dbe9).
  - **전체 1회**(실행 ID 36144fadf9f8 · `-Only` 없음): **사례 168/168 · 단언 6,560/6,560 · 267.8 s · exit 0** · SELF-home 전후 같음(항목 6) · SELF-canary 0(파일 667) · 묶음별 ST 3 · CB 14 · ML 12 · PV 40 · R 22 · W 29 · WV 26 · SC 19 · ERR 3 — 모두 초록(기존 164 사례 그대로 초록). 돌기 전 · 뒤 sha256 같음(R `2f098ebb` · W `96f8d1e4` · 하네스 `52c817ec`).
- **T099 보정 2026-12-17(노출 바늘 — 하네스만 · 블록 R · W 바이트 그대로 — 시험 먼저)**:
  - 빨강: `ST-detector`에 양성 셋(토큰 해시 앞 8자 소문자 · `metrics_url` 해시 앞 12자 대문자 · 토큰 digest base64)과 변이 `mW-print-hash8`(`OK   <키> — 꼴 확인(…)` 줄에 값 SHA-256 앞 8자)을 먼저 넣고 옛 바늘(전체 · 앞 16자)로 돌렸다 = `ST-detector` **0/1**(단언 9/12 — 새 양성 셋을 못 잡음 · 실행 6d5b6c01f72e) · 변이 **SURVIVED**(mut-54ceab0a3405).
  - 초록: `Build-Needles`의 해시 바늘을 hex 전체 · 앞 8–16자(대 · 소문자) · digest base64로 넓힌 뒤 `ST-detector` · `R-01` · `R-02` · `W-01` · `W-02` **5/5**(단언 180/180 · 57667464cd2e — 거짓 양성 0) · 변이 **KILLED**(mut-ec014e181385 — `W-01` 「노출 0: 화면 — 바늘(길이 8)」).
  - **전체 1회**(실행 ID 5ad85ee3c8d4 · `-Only` 없음): **사례 168/168 · 단언 6,563/6,563 · 265.3 s · exit 0**(단언 +3 = 검출기 양성 셋) · SELF-home 전후 같음(항목 6) · SELF-canary 0(파일 667) · 묶음별 ST 3 · CB 14 · ML 12 · PV 40 · R 22 · W 29 · WV 26 · SC 19 · ERR 3 — 모두 초록. 돌기 전 · 뒤 sha256 같음(R `2f098ebb` · W `96f8d1e4` · 하네스 `581ed2c5`).
  - vault 첫 해석 가드의 한계(`vault.cmd` · `vault.bat`)는 이 쌍에서 고치지 않고 §7에 적었다(T099 R · W만 `\vault.exe` 확인 한 줄을 더했다).

### 변이 시험(스크래치 사본에 한 줄씩 — 하네스가 실제로 잡는지)

- **방법**: `-Mutate`가 블록 둘을 `<Work>\mut-<실행 ID>\<변이 id>\`에 복사하고 대상 블록의 **한 줄만** 바꾼다(찾는 글자가 정확히 한 줄에만 있어야 하고 · 바꾼 뒤 원본과 다른 줄 수 = 1을 확인한다 — 아니면 INVALID). 그 사본으로 이 하네스를 다시 부른다(`-Dir <사본> -Only <그 변이를 잡아야 하는 사례>` · 같은 홈 격리 · 자식 SELF-home). KILLED = 하네스 exit ≠ 0 · 요약이 있고 FAIL 사례가 있다 · SURVIVED = exit 0 · 변이 모드 전후 SELF-home · 끝에 SELF-canary(`run-<ID>` · `mut-<ID>` 전부)도 본다. 사본 · 사례별 출력은 `<Work>\mut-<실행 ID>\<변이 id>\harness-output.txt`에 남는다.
- **결과**(리뷰 보정 뒤 · 2026-12-16 · 실행 ID d22844eca115): **변이 44 · KILLED 44 · SURVIVED 0 · INVALID 0** · 275.8 s · exit 0 · 변이 모드 전후 SELF-home 같음 · SELF-canary 0(파일 638) · 블록 · 하네스는 위 전체 1회와 같은 sha256(변이 뒤 고친 것 0). 사본마다 한 줄 다름을 하네스가 확인했다(44/44). 첫 빌드 37개 중 `mW-cas-stop`은 CAS 갈래가 바뀌어 새 정의로 바꿨고 7개를 더했다(굵게).

  | 변이 | 블록 | 바꾼 것(한 줄) | 잡은 사례(실패 단언) |
  |---|---|---|---|
  | `mW-shape-logs` | W | `$shape.logs_url` → `\Ahttps://\S+\z` | `W-V-shape-logs-host`(끝 줄) |
  | `mW-shape-traces` | W | `traces_url`이 `/v1/traces`를 받는다 | `W-V-shape-traces-v1` |
  | `mW-shape-user` | W | `metrics_username`이 영문을 받는다 | `W-V-shape-user-alpha` |
  | **`mW-shape-traces-user`** | W | `traces_username` → `\A\S+\z`(리뷰가 SURVIVED로 보인 변이) | `W-V-shape-traces-user-alpha` · `-url` · `-long`(cases `W-V-*` 전체로 돌림 — 사례를 넣기 전 SURVIVED) |
  | **`mW-shape-static`** | W | `metrics_username` → `{1,17}`(런타임 사례가 없는 꼴 차이) | `ST-static-W`(`$shape` = `$RE` 단언 — 넣기 전 SURVIVED) |
  | `mW-shape-token` | W | `token` 정규식에서 `glc_` 접두를 뺀다 | `W-V-shape-token-prefix` |
  | `mW-glsa` | W | `glsa_` 점검 끔 | `W-V-glsa-token`(끝 줄 `shape(token)`) |
  | `mW-hvs` | W | `hvs.` 점검 끔 | `W-V-hvs-user` |
  | `mW-charset` | W | 인쇄 가능 ASCII 점검 끔 | `W-V-charset-space` |
  | `mW-dup` | W | 서로 다름 점검 끔 | `W-V-dup-user` |
  | `mW-empty` | W | 빈 입력 점검 끔 | `W-V-empty-first` |
  | `mW-identity` | W | `cluster_name` 점검 끔 | `PV-W-identity`(root 토큰까지 가서 PASS) |
  | `mW-present-diff` | W | present 값 다름 STOP 끔 | `W-03` |
  | `mW-present-keys` | W | present 키 셋 · 문자열 점검 끔 | `W-04` |
  | `mW-dead` | W | dead STOP 끔 | `W-05` |
  | `mW-cas` | W | `"-cas=0"` → `"-cas=1"` | `W-01`(CAS 거부 · put 꼴) |
  | `mW-argv` | W | 값을 stdin 대신 argv(`token=…`)로 | `W-01`(노출 0: argv · 위반) |
  | `mW-print` | W | 칸 `OK` 줄에 값을 찍는다 | `W-01`(노출 0: 화면) |
  | **`mW-print-hash8`**(T099 보정 2026-12-17) | W | 칸 `OK` 줄에 값 SHA-256 앞 8자(대문자 16진)를 찍는다 | `W-01`(노출 0: 화면 — 바늘 길이 8 · 옛 바늘로는 SURVIVED) |
  | `mW-clip-after-paste` | W | `$readSecret`의 붙인 직후 클립보드 비움 제거 | `W-01`(보안 입력 → 비움 — 값 일곱 · root 여덟 자리) |
  | `mW-tokclean` | W | `finally`의 `VAULT_TOKEN` 제거 끔 | `W-01`(env 남음) |
  | `mW-tokfile` | W | `~/.vault-token` 가드 끔 | `PV-W-tokfile` |
  | `mW-venv` | W | `VAULT_*` 가드 끔 | `PV-W-env` |
  | `mW-clipcheck` | W | 클립보드 점검 STOP 끔 | `CB-W-hist1` |
  | `mW-notroot` | W | root 정책 점검 끔 | `PV-W-notroot` |
  | `mW-rbhash` | W | 되읽기 해시 STOP 끔 | `W-16` |
  | `mW-rbver` | W | 되읽기 판 STOP 끔 | `W-14` |
  | **`mW-cas-stop`**(새 정의) | W | CAS 거부 + 재판정 live v1 아님 → STOP 끔 | `W-24`(→ `unconfirmed`) · `W-25`(→ `FAIL put-rejected` — 쓰지 않음으로 잘못 단정) |
  | **`mW-cas-other`** | W | CAS 거부 + 되읽기 어긋남(다른 기록자) STOP 끔 | `W-07`(→ `cas-rejected(own-values)` — 다른 기록자 값을 이 실행의 값으로 말한다) |
  | **`mW-cas-own`** | W | CAS 거부 + 이 실행의 값 STOP 끔 | `W-23`(→ PASS) |
  | **`mW-retries`** | W | `$env:VAULT_MAX_RETRIES = '0'` 제거 | `W-01`(put 시점 없음) · `W-22`(모형 CLI가 다시 보내 CAS → `cas-rejected(own-values)`) |
  | **`mW-retries-clean`** | W | put 바로 뒤 `VAULT_MAX_RETRIES` 제거 줄 제거 | `W-01`(되읽기 kv get에 `0` · 블록 뒤 env 남음 · env 이름 밖) |
  | **`mW-envleak`** | W | 값 단계 뒤 `$env:VAULT_ADDR`에 token을 넣고 vault를 한 번 부른 뒤 지운다 | `W-01`(**자식 안 env 대조만** — 「노출 0: 모의 호출 시점 env」 바늘 길이 149) |
  | `mW-race` | W | 응답 유실 뒤 race STOP 끔 | `W-10` |
  | `mW-order` | W | 값 단계 앞에 `vault status` 호출을 넣는다 | `W-V-empty-first`(Vault 호출 0) |
  | `mW-args` | W | 남는 인자 가드 끔 | `PV-W-args` |
  | `mR-identity` | R | `cluster_name` 점검 끔 | `PV-R-identity` |
  | `mR-destroyed` | R | `$state`의 파기 판정 끔(T080 사본 줄) | `R-05` |
  | `mR-keys` | R | 키 셋 점검 끔 | `R-07` |
  | `mR-print` | R | `$readKeys`가 kv get 원문을 찍는다(T080 사본 줄) | `R-02`(노출 0: 화면) |
  | `mR-tokclean` | R | `finally`의 `VAULT_TOKEN` 제거 끔 | `R-01` |
  | `mR-venv` | R | `VAULT_*` 가드 끔 | `PV-R-env` |
  | `mR-clipcheck` | R | 클립보드 점검 STOP 끔 | `CB-R-hist1` |
  | `mR-args` | R | 남는 인자 가드 끔 | `PV-R-args` |
  | `mR-subinfo` | R | 하위 `iac` 정보 끔 | `R-11` |
  | **`mR-list-empty`**(T099 보정) | R | 빈 LIST 판정(`$listEmpty`) 끔 | `R-18`(→ `판독 불가`) |

- **T099 보정 뒤 변이 1회**(2026-12-16 · 실행 ID 3ecae021bcf7 · 위 전체 1회 36144fadf9f8과 같은 sha256): **변이 45 · KILLED 45 · SURVIVED 0 · INVALID 0** · 346.2 s · exit 0 · 변이 모드 전후 SELF-home 같음 · SELF-canary 0(파일 650) — 기존 44 + `mR-list-empty`.
- **T099 보정 2026-12-17 뒤 변이 1회**(노출 바늘 · 실행 ID a78e360a8319 · 위 전체 1회 5ad85ee3c8d4와 같은 sha256): **변이 46 · KILLED 46 · SURVIVED 0 · INVALID 0** · 347.9 s · exit 0 · 변이 모드 전후 SELF-home 같음(항목 6) · SELF-canary 0(파일 662) — 45 + `mW-print-hash8`.

## 7. 라이브에서만 확인되는 것(하네스가 증명하지 못한다)

| 무엇 | 블록 · 갈래 | 하네스 모형 · 기본 가정 | 라이브에서 어긋나면 |
|---|---|---|---|
| 실물 vault CLI 판 · 출력 꼴 — `vault status -format=json`의 `initialized` · `sealed` · `cluster_name` · `type` · `version` 필드 · `token lookup`의 `data.policies` · `kv metadata get` · `kv get -format=json`의 `data.data` · `data.metadata.version` · `kv list -format=json` 배열 · `No value found at …` stderr · `put` JSON stdin(`-` 한 인자) | R · W 전부 | 이 꼴은 T076 W-7 라이브(2026-11-23 · vault CLI 2.1.0 · 서버 2.0.4 — `cluster_name = vault-cluster-d3b29227(seal type=ocikms · server 2.0.4)`) · T045 이후 블록들의 JSON stdin 되읽기 해시 일치로 확인한 꼴이다. 모의는 그 꼴을 흉내 낸다 | 판독 실패 = `WAIT vault-unreachable` · `STOP read-error(…)` · `STOP readback-unread` 등 — 쓰기 0이거나 지우지 않고 멈춘다 → 출력 꼴 재확인 · 블록 보정(시험 먼저) |
| Vault 2.0.4 서버의 CAS 거부 문구 `check-and-set parameter did not match the current version` | W `cas-rejected` · `cas-rejected(own-values)` | 모의 stderr 글자(Vault KV v2 원문 문구) | 문구가 다르면 CAS 아님 갈래로 간다 — 재판정 · 되읽기는 어느 갈래든 한다(리뷰 보정 뒤): 이 실행의 값 = PASS(` (response-lost — readback)`) · 다른 값 = `STOP race` · 경로 없음 = `FAIL put-rejected(not-written)` · 그 밖 = `STOP unconfirmed` — 어느 쪽이든 덮어쓰기 0 · 재시도 0 |
| vault CLI 2.1.0이 `VAULT_MAX_RETRIES=0`을 따르는지(`put` 한 요청 재전송 0) | W `put` | 모의 `retryLost` — `0`이면 다시 보내지 않고 아니면 다시 보내 CAS에 걸린다(리뷰 분석: API 클라이언트 기본 2회 · go-retryablehttp가 5xx · 연결 끊김 · 클라이언트 타임아웃을 메서드와 무관하게 재전송) · 하네스는 호출마다 env 값만 본다 | 따르지 않으면 응답 유실 뒤 재전송이 CAS에 걸려 `STOP cas-rejected(own-values)`가 된다 — 런북대로 W 재실행 → `SKIP present-same(version=1)`(값은 맞다 · 덮어쓰기 0). 이 끝 줄이 라이브에서 나오면 그 사실을 기록한다 |
| 실제 값의 정확한 꼴 — **token의 정확한 글자 셋**(`glc_` 뒤 base64 꼴 `[A-Za-z0-9+/=_-]{32,}`로 가정) · 지역 꼴(`[a-z0-9]+(-[a-z0-9]+)*`) · 숫자 자리 수(URL 1–4 · username 1–16) | W 값 단계 | 2026-12-16 실측 「꼴」(값 아님)을 정규식으로 옮겼다 · 가짜 값은 그 꼴로 만든다 | 실제 값이 다르면 `STOP shape(<키>)`(Vault 호출 0 · 쓰기 0) — 값을 보이지 말고 끝 줄만 보고 → 사용자 · 블록 꼴 보정(시험 먼저) |
| Windows 클립보드 — `Set-Clipboard -Value $null`이 실물 클립보드를 비우는지 · 기기 간 동기화 사용자 값 이름(추론 후보 둘) | R · W 클립보드 점검 · 비움 | 함수 모의 · 레지스트리 모형(이 PC 실측 꼴 — `EnableClipboardHistory` 0 · 동기화 후보 값 없음) | 동기화는 `unverified`로 진행한다 — 창 D 체크리스트가 설정 화면에서 사람 눈으로 본다 · 끝난 뒤 Win+V로 기록이 비었는지 본다 |
| 운영자 콘솔의 보안 입력 — `Read-Host -AsSecureString`에 붙여 넣기(끝 줄바꿈이 있는 클립보드 · `FlushInputBuffer`) | W 값 일곱 · R · W root 토큰 | 대본 입력(자식은 표준 입력이 닫혀 `FlushInputBuffer`가 예외 — 블록의 `try`가 삼킨다) | 붙인 값 끝의 줄바꿈이 입력을 끝내고 다음 칸이 빈 입력이 되면 `STOP input-empty(<키>)` — 처음부터 다시 · 칸이 밀렸다면 꼴 · duplicate 판정이 멈춘다 |
| `vault` 첫 해석이 실물 `Application`(winget `vault.exe` — WinGet Links) | R · W 가드 | `Get-Command` 모형(app · missing · function) | T076 W-7 라이브에서 `Application`이었다 · 다르면 `STOP vault-cli-not-application` — 그 정의를 걷어낸 새 창 |
| **알려진 한계(T099 보정 2026-12-17에 기록 — 블록은 바꾸지 않는다)**: 이 쌍의 가드는 `vault` 첫 해석의 `CommandType` = `Application`만 본다 — PATH 앞쪽의 `vault.cmd` · `vault.bat`도 PATHEXT로 `Application`이 되어 통과하고, 그 스크립트가 root 토큰(`VAULT_TOKEN` env) · 값(W `kv put` stdin)을 받는다 | R · W 가드 | 하네스에 `vault.cmd` 모형 · 사례 없음(T099 하네스만 `cmd` 모형 · `PV-*-clicmd`) | T099 R · W는 같은 자리 바로 뒤에 `Source` 끝 `\vault.exe`(OrdinalIgnoreCase) 확인 한 줄을 더했다(`../t099-blocks/README.md` §1). 이 쌍은 2026-12-16 라이브 1회를 마친 판이라 블록을 그대로 둔다 — 다시 돌릴 때는 창 D에서 블록 전에 `(Get-Command vault).Source`가 `\vault.exe`로 끝나는지 사람이 보고, 블록의 `INFO vault CLI` 줄(`Application ~\…\vault.exe`)을 끝 줄과 함께 컨트롤러에게 붙인다 |
| pwsh 7.5 관문 · 모듈 로깅 실효 · 정책 — 운영자 창의 실제 판 · 값 | R · W | 관문은 문장 꼴(AST)만 고정 · 정책 · 설정은 모형 | 창이 7.5 미만 · 로깅 켜짐이면 `STOP pwsh-version` · `STOP module-logging` — 창을 고쳐 다시 |
| `$script:args` 남는 인자 — `pwsh -File <블록> <인자>` | R · W | 하네스는 `& <블록> @인자`로 같은 꼴을 만든다(T076 실측 2026-11-20 · pwsh 7.6.10) | 판이 바뀌어 인자가 다른 자리로 가면 `args` 가드가 비어 보인다 — 실행 꼴이 인자 0이라 영향은 사고 때뿐 |
| vault CLI 2.1.0이 실행마다 `TMP`에 `gosnowflake-cgo*` 디렉터리(DLL 하나)를 남긴다(T076 무렵 실측 — 비밀 아님) | R · W | 모의 vault는 파일을 만들지 않는다 | 창 D의 `%TEMP%`에 그 디렉터리가 생긴다 — 값과 무관(지워도 된다) |
| 하위 경로 LIST 꼴 — `iac` · `alerting` 이름(자식이 있으면 `iac/`) · 빈 LIST의 `-format=json` 꼴(stdout `{}` · exit 2 · stderr 0 — T099 보정 2026-12-16: vault v2.1.0 `command/kv_list.go`로 확인 · 글자 `{}`는 `OutputData`를 읽지 않은 추론) | R 정보 줄 | 둘 다 받는다 · 그 밖 이름은 수만 · 빈 LIST = stdout을 JSON으로 읽어 빈 객체 · exit 2 · stderr 0이면 「없음」(공백 · 줄바꿈 차이는 덮는다) | 판정과 무관 — 정보 줄만 다를 수 있다 |
| ESO 쪽 — G-PR1 ExternalSecret이 이 일곱 키를 읽어 `SecretSynced`가 되는지 · `eso-platform` 정책이 맨 경로를 읽고 하위는 deny하는지 | 블록 밖(G-PR1 머지 뒤 컨트롤러 관찰) | — | `SecretSyncedError`면 블록 R로 kv 상태부터 본다(런북 §4 T098 실패 표) |

**라이브 결과(2026-12-16 시드 세션 — 끝 줄 · 시각은 런북 bootstrap.md §4 T098 「기록 칸」)**: ① `r1gc=absent` → ② `w1gc=PASS kv/platform/grafana-cloud v1 keys=7 readback=match` → ③ `r1gc=present(…, version=1)` — STOP · WAIT · FAIL 0.

- 위 표에서 이 세션이 확인한 것: 실물 vault CLI 출력 꼴(CLI 2.1.0 · 서버 2.0.4 — `status` · `token lookup` · `kv metadata get` · `kv get` 판정과 되읽기) · `vault` 첫 해석 = `Application`(winget Links) · 실제 값 일곱이 꼴 정규식을 통과(token 글자 셋 가정 포함 — `STOP shape` 0) · `put` JSON stdin + `-cas=0` · put 한 요청 `VAULT_MAX_RETRIES=0` 아래 정상 완료(CAS 갈래 0) · 보안 입력 열 번(값 일곱 + root 셋) `input-empty` 0. 클립보드 동기화는 블록이 `unverified`로 진행했고, 사람 눈 확인은 같은 날 T096 회차 1의 사용자 확인(꺼짐)이다.
- **어긋난 것 하나(정보 줄만 — 판정 · 쓰기와 무관)**: 하위 경로 LIST 정보 줄이 ①(경로 없음)과 ③(경로 v1 · 하위 없음) 모두 `판독 불가(exit=2 — 판정은 그대로)`였다. 블록은 exit 2를 stderr `No value found at …`일 때만 「없음」으로 읽는데, 이 갈래로 가지 않았다. **가설(미확인)**: `-format=json`이면 vault CLI의 빈 LIST가 stderr 문구 대신 stdout `{}` + exit 2로 끝난다(CLI `list` 계열 소스의 비-table 출력 갈래로 기억 — 소스로 확인 전). 모의는 이 꼴을 흉내 내지 않았다. T099 블록(이 경로의 하위 `iac` · `alerting`을 판정한다)을 만들 때 CLI 소스로 확인하고, 모의 · 판정을 시험 먼저 보정한다 — 이 블록의 정보 줄 보정은 같은 때(낮음).
  - **가설 확인(소스 — T099 보정 2026-12-16)**: vault v2.1.0 `command/kv_list.go`(태그 v2.1.0)의 비-table 갈래는 `secret == nil || secret.Data == nil || !ok`일 때 `OutputData(c.UI, map[string]interface{}{})` 뒤 `return 2`이고 그 갈래에 stderr 출력이 없다(table 꼴만 `No value found at …` · `No entries found at …`를 stderr로 낸다) — ①(경로 없음) · ③(v1 · 하위 없음)의 `판독 불가(exit=2)`와 맞는다. 하네스 모의 · 블록 판정 · 사례를 시험 먼저 고쳤다(§6 「결과」 T099 보정 — 고치기 전 블록이 모의에서 같은 `판독 불가(exit=2 …)`를 냈다). **남은 것**: 출력 글자가 정확히 `{}`인지는 `OutputData`를 읽지 않은 추론이다(블록은 stdout을 JSON으로 읽어 「빈 객체」로 판정하므로 공백 · 줄바꿈 차이는 덮는다) — 라이브 재확인은 이 R의 다음 실행(T099 시드 전이면 `iac=없음 · alerting=없음 · 그 밖 0개` · 시드 뒤면 `iac=있음 · alerting=있음 · 그 밖 0개`)이다. T099 블록은 LIST를 쓰지 않는다(경로마다 metadata get — `../t099-blocks/README.md`).
