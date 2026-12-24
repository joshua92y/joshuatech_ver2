# T100 블록 — kv/&lt;env&gt;/sentry/identity-admin 판정(R) · 모의 하네스 · 끝 줄 정본 · 라이브에서만 확인되는 것

빌드 2026-12-17(T100 — `tasks.md:274` · 브리프 §10 (A) 4 「시드 블록 R + 하네스 공통 관문 + README 골격」). identity-admin의 Sentry DSN은 Vault KV v2(마운트 `kv`) `kv/<env>/sentry/identity-admin` 키 `dsn`에 있다. 키 계약은 `../../data-model.md` §8 `kv/{env}/sentry/<pod>` 행이다(store `vault-{env}` · `<pod>-env` · 빈 값 = Sentry 끔 · 경로가 없으면 `<pod>-env`가 `SecretSyncedError` · 실값은 T100). T075 W-2가 dev(2026-11-19) · prod(2026-11-20)에 v1 `{"dsn": ""}`를 넣었다(`docs/runbooks/vault-unseal.md` T075 덮어쓰기 기록). 이 디렉터리는 그 경로의 **판정 블록 R**과 모의 하네스다. 이 문서는 **블록 글자 · 끝 줄 · 쓰임 · 하네스 결과의 정본**이다. **빌드 동안 라이브 실행 0** — Vault · 클러스터 · 네트워크 호출 0이고, 블록은 모의 하네스의 격리된 자식 프로세스에서만 돌았다(실물 클립보드 · 콘솔 입력 · 레지스트리 쓰기 0). 선례 = `../t099-blocks/`(꼴 · 하네스 — 블록 R의 가드 줄을 여기서 잘라 붙였다) · `../t098-blocks/` · `../t080-blocks/`(공통 함수 원본) · `../t075-blocks/w2-kv-seed.ps1`(대상 env 정지점).

> **결정 대기(U-2 — 브리프 §7.1)**: 쓰기 블록 W(`w1-sentry-kv-seed.ps1`)와 런북 `docs/runbooks/bootstrap.md` §4 T100 절은 **이 빌드에 없다**. W의 교차 env 판정(다른 env 경로 `dsn`과의 해시 대조)과 dev 시드 여부가 U-2 답 — (a) 같은 프로젝트 · env별 키 2개 / (b) 키 1개 공유 / (c) prod만 — 에 매이기 때문이다. R은 세 답 모두에서 같은 판정을 하므로 먼저 만들었다. 결정 뒤에 할 일은 §7이다.

## 1. 파일

| 파일 | 블록 | 종류 | 줄 | 역할 |
|---|---|---|---|---|
| `r1-sentry-kv-judge.ps1` | R | 판정(운영자 · 창 D · 쓰기 0) | 296 | 가드 → 도달 · 신원 → root 토큰 → 대상 env 정지점(`dev` · `prod`) → 그 env 경로 하나의 metadata → (살아 있으면) 키 이름 · `dsn` 분류(`empty` · `set` — 값 · 해시 · 길이 0) |
| `w1-sentry-kv-seed.ps1` | W | 쓰기 | — | **결정 U-2 뒤**(§7) — 이 빌드에 없다 |
| `harness.ps1` | — | 모의 하네스 | 1242 | 블록을 **사례마다 격리된 자식 pwsh**(env 허용 목록)에서 모의로만 돌린다 · 정적 관문 · SELF-home · SELF-canary · 변이 시험(`-Mutate`)(§5) |
| `README.md` | — | — | — | 이 문서 |

줄 수 · sha256(앞 8자)은 마지막 전체 하네스 실행 때의 값이다(리뷰 반영 뒤 실행 ID de88b5b1227b · 97/97 — 돌기 전 · 뒤 같음 · 마감 변이 실행 d5603be7aca4도 같은 글자): R `5035df40`(리뷰 반영 전과 같다 — 블록 글자 수정 0) · 하네스 `ecefdfa5`(반영 전 `a9999d78`). 잘라 온 원본: T099 R `94fe9a25`(T099 README의 마감 값과 같다) · 헬퍼 원본 T080 R `7860008f`. 하네스는 블록 규약 대상이 아니다(빈 줄 · 함수 정의가 있다).

## 2. 블록 공통 규약(블록 글자에서 확인한 것 — 하네스 정적 관문 `ST-static-R`과 같은 판정)

- **T099 R 그대로**: BOM · CR · TAB 0 · 빈 줄 0 · 첫 줄 `& {` · 최상위 문장 1개 · 끝 `}` + LF 1 · UTF-8 유효 · 파서 오류 0 · 본문 첫 문장 `Set-PSDebug -Off`(1곳) · 세션 고정(`$ErrorActionPreference = 'Stop'` · `$WarningPreference = 'Continue'` · `$PSNativeCommandUseErrorActionPreference = $false` · `$WhatIfPreference = $false` · `$ConfirmPreference = 'High'` · `$PSDefaultParameterValues = @{}` · `Set-StrictMode -Version 3.0`) · `try` / `finally` 하나(catch 0 — 예상 밖 예외는 `finally`가 `r1s=STOP error(<단계>)`를 낸 뒤 밖으로 나간다) · `function` · `trap` · `throw` · `exit` 0 · 출력은 `Write-Host` / `Write-Warning`뿐 · `finally` 첫 두 문장 = 블록이 만든 `VAULT_TOKEN` · `VAULT_ADDR` 제거 · **`finally` 끝 세 문장 = `if (-not $end) { $end = "r1s=STOP error($stage)" }` → 끝 줄 갈래(`r1s=present(` / 그 밖)로 가른 창 종료 체크리스트 → `Write-Host $end`**(끝 줄이 늘 마지막 줄) · 응답에서 온 글자는 `\p{Cc}` → `?`(80자 — `$clean`) · `$Error`는 이 실행분만 `finally`가 지운다.
- **계약 상수 한 곳씩**: `$vaultAddr = 'http://127.0.0.1:18200'` · `$clusterName = 'vault-cluster-d3b29227'` · `$paths = [ordered]@{ dev = 'kv/dev/sentry/identity-admin'; prod = 'kv/prod/sentry/identity-admin' }` · `$keys = @('dsn')`. 하네스는 이 넷을 data-model §8 행에서 옮긴 기대값과 글자 그대로 대조한다.
- **잘라 붙이기 · 바이트 사본**: 블록은 T099 R(`94fe9a25`)에서 줄 번호로 잘라 붙여 만들었다(손으로 옮겨 적지 않았다 — 조립 스크립트가 경계 줄 글자를 먼저 확인했고, 끝 줄 접두 `r1gx=` → `r1s=`는 217–303에서만 바꿨다): 30–39(세션 고정 · `$vaultAddr` · `$clusterName`) · 45–145(`$clipWarn` · 상태 변수 · `try {` · 헬퍼) · 160–163(`$sameSet`) · 217–303(모듈 로깅 · 남는 인자 · 클립보드 · Vault 전제 · `vault.exe` 확인 · 도달 · 신원 · root 토큰). 그 밖(머리 주석 · `$paths` · `$keys` · `$pickEnv` · `$readDsn` · 대상 env 정지점 · 판정 · `finally`)은 새로 썼다. 하네스의 대조 셋:
  1. AST로 뽑은 스크립트블록 글자의 sha256 = T080 R의 `$eq` · `$has` · `$prop` · `$parseJson` · `$clean` · `$firstErr` · `$tilde` · `$readSecret` · `$clipCheck` · `$state` · `$sameSet`(T098 · T099 R도 같은 사본이라 T098과도 같은 글자다).
  2. 모듈 로깅 가드 · 실효 확인 문장 뭉치 = T080 R(끝 줄 접두만 다름).
  3. **창 전제 ~ root 토큰 문장 뭉치**(`$stage = 'module-logging'` 줄부터 `OK   토큰 정책에 root 포함` 줄까지 · 주석 줄은 뺀다) = T099 R(끝 줄 접두만 다름 — T098 R 153–236에 T099가 더한 `vault.exe` 확인 한 줄).
- **R은 해시를 만들지 않는다**: 정적 .NET 호출 = `string` · `StringComparison` · `object`만(T099의 `Convert` · `SHA256` · `Encoding` 허용을 뺐다) · 금지 형에 `Cryptography` · `Encoding`을 더했다 · 블록 글자에 `SHA256` · `HashData` · `ToHexString` · `ToBase64String` · `GetBytes` 0.
- **vault 호출 다섯 · 각 정확히 1곳**: `version` · `status -format=json` · `token lookup -format=json` · `kv metadata get -format=json $path`(`$state`) · `kv get -format=json $path`(`$readDsn`) — 쓰기 · LIST · 정책 되읽기 0. deny 확인은 없다 — 이 경로는 ESO가 읽는 경로다(T099의 「ESO 밖」 경로와 다르다).
- **판정과 쓰기를 나눈다**: R = 판정(쓰기 0 — `kv put` · `patch` · `delete` 코드 경로 0 · 값 입력 0 · 정지점 = root 토큰 · 대상 env). W(결정 뒤)의 앞뒤에 R이 선다(env마다 R → W → R).

## 3. 블록 R — 차례 · 정지점 · 판정

- **차례**: 모듈 로깅(pwsh 7.5 관문 포함) → 남는 인자 → 클립보드 점검 → Vault 전제(`~/.vault-token` · 창의 `VAULT_*` · `vault` 첫 해석 = `…\vault.exe`) → `vault status`(닿지 않으면 5 s 뒤 1회) · `cluster_name` 신원 → **root 토큰**(보안 입력 · `hvs.` 꼴 · `token lookup` · 정책 `root`) → **대상 env**(가려진 입력) → 그 env 경로의 `kv metadata get` → (살아 있으면) `kv get` → 끝 줄. 하네스는 이 차례를 사건 골격 정규식 하나로 본다(§5).
- **실행 꼴(창 D — 블록마다 새 창)**: `pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t100-blocks\r1-sentry-kv-judge.ps1'` — 절대 경로 파일 실행만 · 인자 0 · 붙여 넣지 않는다 · env로 넘기는 것 0.
- **사전(블록 밖 — 런북 §4 T100 절이 생기기 전까지 이 문단이 대신한다)**: T098 · T099와 같은 창 셋 — 창 A = cloudflared 터널(관리자 경로) · 창 C = 관리자 kubeconfig로 `kubectl -n vault port-forward svc/vault 18200:8200` · 창 D = 블록마다 새 창(`vault-unseal.md` §0 「창 시작 체크리스트」 — `VAULT_*` 없음(`VAULT_ADDR=http://127.0.0.1:18200` 하나만 허용) · `~/.vault-token` 없음 · 모듈 로깅 0 · 클립보드 기록 · 동기화 0 · 전사 0). 비밀번호 관리자: root 토큰 항목(T084 전이라 root — 브리프 §6 5).
- **정지점(입력 차례)**:
  1. **root 토큰** — `-AsSecureString` · 붙인 직후 클립보드를 비운다 · 빈 입력 = `STOP input-empty(root-token)` · `hvs.` 꼴이 아니면 Vault로 보내지 않는다(`STOP token-form`). Vault 도달 · 초기화 · unsealed · `cluster_name` = `vault-cluster-d3b29227`을 본 뒤에만 묻는다.
  2. **대상 env** — `-MaskInput`(가려진 단어 — 보안 입력이 아니다: 단어를 비교해야 한다) · `dev` 또는 `prod`를 **그대로**(Ordinal · 대소문자 구분 · 앞뒤 공백을 다듬지 않는다) · 그 밖 = `STOP aborted(env)`(입력은 내지 않는다 · 경로를 읽지 않았다). 프롬프트: `대상 env — dev 또는 prod 를 그대로 입력 후 Enter(입력은 가려진다 · 대소문자 구분 · 그 외 입력 = 중단 · dev 먼저 — 이 실행은 그 env 의 경로 하나만 읽는다)`. root 토큰 확인 **뒤**에 묻는다(컨트롤러 과제 글의 차례 — §7 열린 질문 1). 꼴은 T075 W-2 `$pickEnv`(throw 대신 빈 문자열)다.
- **판정**(고른 env의 경로 하나 — 다른 env 경로 호출 0 · 재시도 0):
  - `kv metadata get` → 없음 = `STOP env=<env> absent` — data-model §8은 「경로가 없으면 `<pod>-env`가 `SecretSyncedError`」이고 T075가 두 env 모두 넣었으므로 정상 갈래가 아니다(R은 만들지 않는다). 현재 판이 삭제 예약 · 파기 · `current_version` 0 · 항목 없음 = `STOP env=<env> dead(version=<n>)`. 조회 오류 · 응답 꼴 이상 = `STOP env=<env> read-error(metadata)`.
  - 살아 있으면 `kv get` → 키 이름과 `dsn`의 분류만 남기고 값은 그 자리에서 버린다(해시 · 길이도 만들지 않는다 — `$readDsn`). 읽기 오류 · `data.data`가 객체가 아님 = `STOP env=<env> read-error(kv-get)`.
  - 키 셋이 정확히 `dsn` 하나(Ordinal)가 아니면 `STOP env=<env> present-unexpected`(모자란 이름 · 여분 수만 — 여분 이름 · 값 미출력).
  - **`dsn` 분류**(`$readDsn` — 값은 속성 객체 `.Value`로만 본다):

    | 분류 | 뜻 | 끝 줄 |
    |---|---|---|
    | `empty` | 빈 문자열(T075 시드 — Sentry 끔) | `r1s=present(env=<env>, keys=dsn, dsn=empty, version=<n>)` |
    | `set` | 공백 없는 인쇄 가능 ASCII 한 글자 이상(`\A[\x21-\x7E]+\z`) — **꼴은 보지 않는다** | `r1s=present(env=<env>, keys=dsn, dsn=set, version=<n>)` |
    | `bad-string` | 그 밖 문자열(공백 하나 · 앞뒤 · 가운데 공백 · 줄바꿈 · TAB · BOM · 전각 글자 · NUL 등) | `r1s=STOP env=<env> present-unexpected`(STOP 줄: 「빈 문자열도 · 공백 없는 인쇄 가능 ASCII 도 아니다」) |
    | `not-string` | 문자열 아님(수 · null · 배열 · 객체 · 참거짓) | `r1s=STOP env=<env> present-unexpected`(STOP 줄: 「문자열이 아니다」) |

  - **왜 `.Value`로만 보나**: 스크립트블록의 출력 파이프라인을 거치면 배열이 펼쳐진다 — `dsn = [""]`이 빈 문자열 하나로, `["<DSN>"]`이 DSN 하나로 읽혀 `empty` · `set`이 된다. 사례 `R-16` · `R-17`이 그 꼴을 고정하고, 형 검사를 지우는 변이 `mR-dsn-type`을 `R-14` · `R-16`이 잡는다.
  - **왜 `set`이 꼴을 보지 않나**: DSN 꼴(`https://<32 hex>@o<숫자>.ingest…/<숫자>` — 브리프 §3.6)은 W가 넣을 때 본다(「구현 때 실제 DSN 꼴로 다시 확인」 — W 몫). 기동의 `configure_sentry()`도 `Dsn()`으로 다시 본다(꼴이 틀리면 이름만 실은 기동 실패). R이 꼴까지 보면 실물로 확인하기 전의 꼴 가정이 R에 먼저 굳는다. 그래서 R의 `set`은 「빈 값이 아니고 글자 셋이 DSN에 들 수 있는 것」까지만 말한다(사례 `R-36` 약 1,500자 · `R-37` `hvs.` 꼴도 `set`). 공백 · 제어 문자 · 비 ASCII를 STOP으로 가르는 것은 빌더 판단이다(fail-closed — `configure_sentry()`는 다듬지 않고 그 글자 그대로 `Dsn()`에 넘긴다 · §7 열린 질문 2).

## 4. 끝 줄 — 판정 셋 · 문법 · 전부 · 다음 · 실패 표

- **판정 셋**(T080 · T098 · T099 그대로): `WAIT` = 과도 상태(Vault 닿지 않음 — 5 s 뒤 블록 안에서 1회 다시 보고, 그래도면 끝 줄) / `STOP` = 사람 판단(보안 사건 후보 · 모호 · 다음 단계 금지). **R은 `FAIL`을 내지 않는다** — `FAIL`은 「쓰지 않았음이 확인된 확정 실패」라 쓰기 블록 W의 몫이다.
- **끝 줄 꼴 셋**: ① 정상 `r1s=present(env=<dev|prod>, keys=dsn, dsn=<empty|set>, version=<n>)` ② **판정 STOP**(env를 고른 뒤): `r1s=STOP env=<dev|prod> <칸>` — 칸 = `absent` · `dead(version=<n>)` · `present-unexpected` · `read-error(metadata)` · `read-error(kv-get)`(T098 · T099 R의 칸 낱말에 `absent`를 더했다) ③ 그 전 단계 한 낱말(닫힌 목록 — 아래).
- **정규식**(하네스 `$GRAMMAR` — 글자 그대로 · 닫힌 목록 · 하네스는 이와 함께 「끝 줄의 env = 정지점에서 고른 env」를 모든 사례에서 본다):

  ```text
  \Ar1s=(present\(env=(dev|prod), keys=dsn, dsn=(empty|set), version=[1-9][0-9]*\)|STOP env=(dev|prod) (absent|dead\(version=[0-9]+\)|present-unexpected|read-error\((metadata|kv-get)\))|WAIT vault-unreachable|STOP (pwsh-version|module-logging|args\([1-9][0-9]*\)|clipboard-history-on|clipboard-sync-on|clipboard-unreadable|vault-token-file|vault-env|vault-cli-missing|vault-cli-not-application|vault-uninitialized|vault-sealed|vault-status|vault-identity|input-empty\(root-token\)|token-form|token-lookup|token-not-root|aborted\(env\)|error\((start|module-logging|args|clipboard|vault|root-token|env|judge)\)))\z
  ```

- **끝 줄 전부**(코드 글자 그대로 — `<…>` = 블록이 채우는 값):
  - 정상: `r1s=present(env=<dev|prod>, keys=dsn, dsn=empty, version=<n>)` · `r1s=present(env=<dev|prod>, keys=dsn, dsn=set, version=<n>)` — 그 위에 `OK   대상 env = <env> — 경로 <경로> 하나만 읽는다(쓰기 0)` · `JUDGE <경로> — live v<n> · 키 dsn 하나 정확 · dsn=<분류>(값 · 해시 · 길이 미출력)` 줄이 하나씩 있다(하네스가 글자 그대로 본다).
  - 판정 STOP: `r1s=STOP env=<env> absent` · `r1s=STOP env=<env> dead(version=<n>)` · `r1s=STOP env=<env> present-unexpected` · `r1s=STOP env=<env> read-error(metadata)` · `r1s=STOP env=<env> read-error(kv-get)`
  - 창 · 전제(아무것도 묻지 않았다 · Vault 호출 0): `r1s=STOP pwsh-version` · `r1s=STOP module-logging` · `r1s=STOP args(<n>)` · `r1s=STOP clipboard-history-on` · `r1s=STOP clipboard-sync-on` · `r1s=STOP clipboard-unreadable` · `r1s=STOP vault-token-file` · `r1s=STOP vault-env` · `r1s=STOP vault-cli-missing` · `r1s=STOP vault-cli-not-application`
  - Vault · root 토큰(대상 env는 묻지 않았다): `r1s=WAIT vault-unreachable` · `r1s=STOP vault-uninitialized` · `r1s=STOP vault-sealed` · `r1s=STOP vault-status` · `r1s=STOP vault-identity` · `r1s=STOP input-empty(root-token)` · `r1s=STOP token-form` · `r1s=STOP token-lookup` · `r1s=STOP token-not-root`
  - 대상 env(kv 호출 0): `r1s=STOP aborted(env)`
  - 예상 밖: `r1s=STOP error(<단계>)` — 단계 = `start` · `module-logging` · `args` · `clipboard` · `vault` · `root-token` · `env` · `judge`
- **다음**(끝 줄 바로 위 창 종료 체크리스트가 끝 줄 갈래로 낸다): 정상 → 「다음 = 끝 줄에 따라(`dsn=empty` = W 전 — 블록 W는 결정 U-2 뒤에 만든다 · `dsn=set` = W 뒤 — 어느 쪽이든 끝 줄을 컨트롤러에게 붙인다)」 / 그 밖 → 「다음 = 바로 위 STOP · WAIT 안내와 블록 README §4 실패 표」. R은 값 · 해시를 보지 않는다 — `set`이 비밀번호 관리자의 DSN과 같은지는 W(대조)가 본다. `INFO` · `OK` · `JUDGE` 줄은 끝 줄이 아니다. Ctrl+C로 끊으면 `finally`의 출력이 보이지 않을 수 있다(정리는 그래도 돈다).
- **실패 표**(R — 값 · 해시 · 토큰은 어디에도 붙이지 않는다 · 런북 §4 T100 절이 생기면 그리로 옮긴다):

  | 끝 줄 | 뜻 | 조치 |
  |---|---|---|
  | `r1s=STOP pwsh-version` · `module-logging` · `args(<n>)` · `vault-token-file` · `vault-env` · `vault-cli-missing` · `vault-cli-not-application` | 창 · 도구 전제가 어긋남(아무것도 묻지 않았다 · Vault 호출 0). `vault-cli-not-application` = `vault`의 첫 해석이 함수 · 별칭이거나 `vault.exe`가 아닌 파일(STOP 줄에 그 경로) | 그 전제를 고친 새 창 D에서 다시(모르는 파일이면 지우지 말고 보고). `args(<n>)`에 값을 넣었다면 그 창을 닫고 사용자에게 보고 |
  | `r1s=STOP clipboard-history-on` · `clipboard-sync-on` · `clipboard-unreadable` | 클립보드 기록 · 동기화 켜짐 · 판독 불가(root 토큰은 묻지 않았다) | 끈 뒤(판독 불가면 창 D 체크리스트로 사람이 확인한 뒤) 새 창에서 다시. 이미 root 토큰을 복사했다면 Win+V 기록 모두 지우기 · 동기화가 켜져 있었다면 사용자에게 보고 |
  | `r1s=WAIT vault-unreachable` | Vault에 닿지 않음(5 s 뒤 1회 뒤 — root 토큰은 묻지 않았다) | 창 C port-forward · 창 A 터널 확인 → 새 창에서 다시 |
  | `r1s=STOP vault-uninitialized` · `vault-sealed` · `vault-status` | Vault 상태 이상(root 토큰은 묻지 않았다) | `vault-unseal.md` §1 · §2 — 멈추고 보고 |
  | `r1s=STOP vault-identity` | 창 C 너머가 이 클러스터의 Vault가 아니다(root 토큰을 묻기 전 — 받은 `cluster_name`을 STOP 줄에 낸다) | **멈추고** 보고 — root 토큰을 넣지 않는다 · 창 C의 kubeconfig · 컨텍스트 확인 |
  | `r1s=STOP input-empty(root-token)` · `token-form` · `token-lookup` · `token-not-root` | root 토큰 입력이 비었거나 다른 항목(DSN · 대상 env 낱말 포함 — `token-form`이면 Vault로 보내지 않았다) · root 아님 | 비밀번호 관리자의 root 토큰 항목을 확인하고 다시 · 거듭되면 보고 |
  | `r1s=STOP aborted(env)` | 대상 env 정지점에서 `dev` · `prod`가 아닌 입력(대소문자 · 앞뒤 공백 포함 — 입력은 내지 않았다 · kv 호출 0) | 새 창 D에서 다시. 그 칸에 비밀(root 토큰 · DSN)을 붙였어도 화면 · 파일에는 남지 않는다 — 클립보드 기록이 꺼져 있었는지만 다시 본다 |
  | `r1s=STOP env=<env> absent` | 그 env 경로가 없다(T075 시드 뒤라 예상 밖 · `identity-admin-env`가 `SecretSyncedError`일 수 있다) | **만들지 않는다** — 다른 Vault · 지워짐을 사람이 본다(창 C 컨텍스트 · 감사 로그) · 사용자 판정 |
  | `r1s=STOP env=<env> dead(version=<n>)` | 현재 판이 지워졌거나 파기됐거나 v0 | **되살리거나 지우지 않는다** — 버전 이력(값 없음)으로 누가 · 언제 썼는지 본 뒤 사용자 판정 |
  | `r1s=STOP env=<env> present-unexpected` | 키 셋이 `dsn` 하나가 아니다 · `dsn`이 문자열이 아니다 · 공백 · 제어 문자 · 비 ASCII가 든 문자열이다(STOP 줄이 셋 중 무엇인지 말한다 — 값 · 길이 · 여분 이름 미출력) | **덮어쓰지 않는다** · `vault kv get`으로 값을 화면에 내지 않는다 — 버전 이력으로 누가 썼는지 본 뒤 사용자 판정(고치는 쓰기는 W · 회전 절차 몫) |
  | `r1s=STOP env=<env> read-error(metadata)` · `read-error(kv-get)` | 읽지 못했다(조회 오류 · 응답 꼴 이상 — 재시도 0) | 창 C · 터널 확인 뒤 새 창에서 다시 · 거듭되면 보고 |
  | `r1s=STOP error(<단계>)` | 예상 밖 예외(오류 글자는 끝 줄 **아래** — `finally`가 끝 줄을 먼저 낸다) | 멈추고 끝 줄 · 오류 첫 줄과 함께 보고(오류 글자에 값이 없는지 붙이기 전에 본다) |

- **클립보드**(T098 README §5 · T099 README §5와 같다): `$clipCheck` = T080 R 바이트 사본 · 첫 입력 · Vault 호출보다 먼저 · 정책 키가 이긴다 · 동기화 값 없음 = `INFO clipboard-sync=unverified(…)`(창 D 체크리스트가 사람 눈으로 끔을 본다) · 판독 불가 = `STOP clipboard-unreadable` · 보안 입력(root 토큰) 바로 다음 동작 = `Set-Clipboard -Value $null` · `finally`에서 한 번 더(하네스가 모든 런타임 사례에서 본다 — 마지막 비움이 마지막 입력 · vault 사건보다 뒤 · §5). 대상 env(가려진 입력) 바로 뒤에는 비우지 않는다 — 그 칸에 비밀을 붙이면 `dev` · `prod`가 아니라서 곧바로 `STOP aborted(env)` → `finally`가 비운다(그 사이 Vault 호출 · 입력 0 · T075 W-2 `$pickEnv`와 같은 꼴 · §7 열린 질문 4). 창 닫기 · 프로세스 종료에는 `finally`가 돌지 않는다 — 블록을 창 닫기로 끝냈으면 새 창에서 `Set-Clipboard -Value $null`.

## 5. 하네스(`harness.ps1`)

### 사용

- `chcp.com 65001 >/dev/null; pwsh -NoProfile -File ./specs/003-platform-foundation/design/t100-blocks/harness.ps1 -Work <스크래치 디렉터리> [-Only '<사례 패턴,…>'] [-Show '<사례 패턴>'] [-Dir <블록 사본 디렉터리>] [-List]` — Git Bash에서는 `chcp.com 65001`이 없으면 한글 요약이 깨진다. PowerShell 창에서는 `pwsh -NoProfile -File .\specs\003-platform-foundation\design\t100-blocks\harness.ps1 -Work <스크래치>`.
- **늘 `-Work <스크래치>`를 준다** — 하네스는 파일을 지우지 않는다(사례 픽스처 · 함정 · 결과 파일이 `<Work>\run-<실행 ID>\` 아래에 남는다 — 전체 1회 386 파일(리뷰 보정 뒤 97 사례 · 첫 마감 91 사례는 362)). 결과 파일에는 실행자 env 값이 없다(자식 env 허용 목록 · env 대조는 자식 메모리 · SELF-canary가 매 실행 확인). 같은 시각에 여럿을 돌리지 않는다(자식 프로세스가 많다).
- `-Only` = 쉼표로 나눈 와일드카드(사례 id · `-like`). 묶음: `ST-*` · `CB-R-*` · `ML-R-*` · `PV-R-*` · `EN-R-*` · `R-*` · `ERR-R-*`. 정적 관문은 `-Only`와 무관하게 늘 계산한다(관문이 FAIL이면 런타임 사례를 돌리지 않는다). 반복 중에는 영향 받는 묶음만, 마감에 `-Only` 없이 한 번.
- **변이 시험**: 같은 꼴에 `-Mutate`(`-Only`는 변이 id 패턴) — 아래 「변이 시험」.
- 판정 = 끝 요약(`사례 PASS n / n` · `단언 PASS n / n`) + `SELF-home` 줄 + `SELF-canary` 줄 + 종료 코드(0 = 전부 PASS · SELF-home 같음 · SELF-canary 0). `FAIL <id>` 줄 아래 `↳`가 첫 실패 단언 셋이다 — **단언 설명은 그 사례의 노출 바늘을 `<바늘>`로 가린다**(가짜 값이라도 하네스 출력 · 변이 사본 결과 파일에 값 0 · `-Show`만 화면 글자 그대로). 끝 요약은 픽스처 절대 경로 대신 실행 ID만 낸다.

### 격리 · 모의 · 가드

- **T099 하네스와 같은 꼴**(그 README §6 「격리 · 모의 · 가드」): 사례마다 자식 pwsh · 자식 env 허용 목록(시스템 이름 + 픽스처 홈 아래 `HOME` · `USERPROFILE` · `HOMEDRIVE` · `HOMEPATH` · `APPDATA` · `LOCALAPPDATA` · `TEMP` · `TMP` · `OneDrive*` + 함정 PATH · 없는 `KUBECONFIG` · `PSModulePath` · 텔레메트리 끔 + 사례 env만 — 모든 런타임 사례가 블록 전 · 뒤 env **이름**을 본다) · 표준 입력 = 닫힌 파이프 · 홈 격리 보고 · **SELF-home**(시작 · 끝 · 변이 모드에 실제 프로필 `.kube` 맨 위 항목 · `.cloudflared` 전부의 이름 · 수정 시각만) · **SELF-canary**(하네스 프로세스 env에만 `HX_T100_CANARY` 무작위 표지 → 끝에 이 실행 디렉터리(변이 모드는 `mut-<ID>`까지) 아래 모든 파일에서 UTF-8 · UTF-16LE 바이트로 찾는다) · 함수 가림(`vault` · `Read-Host` · `Set-Clipboard` · `Set-PSDebug` · `Start-Sleep` · 레지스트리 · 모듈 · `Get-Command` · `Test-Path` · `Get-Content` · `Remove-Item` · 쓰기 · 프로세스 · 네트워크 · 전사 명령 = 위반) · 실물 차단(함정 `.cmd`) · 노출 바늘(전체 · base64 · SHA-256 hex 전체 · 앞 8–16자(대 · 소문자) · SHA-256 digest base64 · 8자 조각 — 면 열하나 · env 두 면은 자식 메모리 대조).
- **T100에서 바꾼 것**:
  - 모의 kv 기본값 = T075 뒤 상태(dev · prod 모두 v1 `{"dsn": ""}`) · 결함 손잡이는 env별(`F['<손잡이>@dev']` · `F['<손잡이>@prod']` — 없으면 `F['<손잡이>']`: `metaErr` · `metaGarbage` · `getErr` · `getShape` · 예외 `throw` = `status` · `env`(대상 env 입력) · `meta` · `get`).
  - vault 모의는 판정 블록의 다섯 호출만 받는다 — 정책 되읽기 · LIST · `put` · `patch` · `delete` · 그 밖은 `vault:other` 사건 + 위반.
  - **DSN 바늘**: 문자열 안 어디에 있든 `https://<공개 키>@<호스트>/<프로젝트>`를 찾아 공개 키(32 hex) · 호스트 부분 · 조직 id · 프로젝트 id와 공개 키의 8자 조각을 바늘로 더한다 · kv 값은 배열 · 객체 안 문자열까지 모은다 · 앞뒤 공백을 걷은 글자도 바늘이다. 가짜 DSN은 실행 중에 만든다(`'.ingest.us.' + 'sentry' + '.io/'`를 붙여 — 파일에 DSN 꼴 리터럴 0).
  - **입력 종류는 프롬프트로 가른다**: `root 토큰(` 프롬프트 = `-AsSecureString` · `대상 env — dev 또는 prod` 프롬프트 = `-MaskInput`(보안 입력이면 빨강) + 프롬프트 글자 조각(가려짐 · 대소문자 구분 · 중단 · dev 먼저 · 경로 하나) · 그 밖 프롬프트 0.
  - 정지점 단어 `dev` · `prod`는 바늘에서 뺀다. **사례 id에는 입력 낱말을 넣지 않는다** — id가 픽스처 경로(HOME 등 env 값 · 사건)에 들어가 그 낱말 바늘이 거짓 양성이 된다(빌드 중 `EN-R-staging` → `EN-R-word`로 고쳤다).

### 공통 사후 조건(모든 런타임 사례)

T099와 같은 것(자식 정상 종료 · 가드 · 홈 격리 · env 이름 ⊆ 허용 목록 ∪ 사례 env · 끝 줄 정확 · 예외 0(ERR 사례는 모의가 던진 예외 1) · Want · NotWant · 노출 0(면 열하나) · 화면 제어 문자 0 · 화면 오류 레코드 0 · `$Error`에 블록이 남긴 기록 0 · 첫 동작 = `Set-PSDebug -Off` · 모듈 로깅 확인이 값이 오가는 첫 동작보다 먼저 · 보안 입력 바로 다음 동작 = 클립보드 비움 · 클립보드 점검이 첫 입력 · Vault보다 먼저 · 위반 0 · 함정 표식 0 · 성공 스트림 0 · `Set-Clipboard`는 빈 값만 · 입력마다 대본 값 · 남은 입력 수 정확 · 블록이 만든 `VAULT_*` 없음 · `INFO vault CLI` 줄 · Vault `OK` 줄이 root 토큰 프롬프트보다 먼저 · 끝 줄 바로 위 = 창 종료 체크리스트 · 끝 줄 갈래에 맞는 「다음」) **+ T100**:

- **사건 차례 골격**(vault · 입력 사건만 이어 붙인 글자에 정규식 하나): `version → status(1–2) → read:secure → token-lookup → read:plain → meta-get:<고른 env 경로> → kv-get:<같은 경로>` — 어느 단계에서나 끝날 수 있다 · 그 밖 vault 호출 · 입력 · 다른 env 경로 · 재시도 0 · env를 고르지 않은 사례는 kv 0.
- vault argv의 `kv/` · `sys/` 경로 = 고른 env 경로 하나(다른 env 경로 0).
- **`finally`의 클립보드 비움**(T099는 W-30 한 사례 — 여기는 모든 런타임 사례 · 리뷰 2026-12-17): 마지막 `clip:set:null`이 마지막 입력(`read:`) · vault 호출(`vault:`) 사건보다 뒤다. 비움이 하나도 없으면 빨강이다(입력 · Vault 전에 끝난 사례도 `finally`가 비운다). 대상 env 칸에 비밀을 다시 붙인 경우 · root 토큰을 미리 복사해 둔 채 root 토큰 전에 끝난 경우를 비우는 곳은 `finally` 하나다. 「보안 입력 바로 다음 = 비움」은 `$readSecret`의 비움만 본다.
- 끝 줄 문법(§4 — 닫힌 목록) + 끝 줄의 env = 고른 env.
- **화면 줄 머리 허용 목록**(`INFO clipboard-` · `INFO vault CLI: ` · `OK   Vault 도달 ` · `OK   토큰 정책에 root 포함` · `OK   대상 env = ` · `JUDGE kv/` · `WAIT Vault 에 닿지 ` · `STOP ` · 클립보드 안내 둘 · `창 종료 체크리스트(` · `r1s=` · 경고 둘) — 그 밖 머리의 줄(값 · 길이 · 응답 원문) 0.
- 정상 끝 줄이면 `OK   대상 env = …` · `JUDGE …` 줄이 글자 그대로 정확히 한 번씩(값 · 해시 · 길이를 덧붙이면 빨강).
- `VAULT_MAX_RETRIES`: 모든 vault 호출에서 없음(판정 블록은 재전송 설정을 건드리지 않는다).
- **쓰기 0**: 모의 kv 전후 정규 글자 같음(키 차례 무관 · JSON 왕복 뒤) · `vault:other` 0.

### 정적 관문 · 구조(`ST-static-R` — 런타임 사례보다 먼저)

T099와 같은 판정(파일 바이트 · 첫 줄 · 빈 줄 0 · 파서 오류 0(관문) · 최상위 한 문 · 명령 허용 목록(관문) · 정적 .NET 호출 허용 목록 · 금지 형(관문) · `$Host` 한 꼴(관문) · 파일 리다이렉트 `$null`만(관문) · `function` · `trap` · `throw` · `exit` 0(관문) · 첫 문장 · 세션 고정 · try 1 + finally · catch 0 · finally 출력 규칙 · finally 첫 두 문장 · 끝 세 문장 · 모듈 로깅 4키 가드 문장 · `MOCK` · 비밀처럼 보이는 상수 · `hvs.` 뒤 영숫자 · `Start-Transcript` · `$env:KUBECONFIG` 0 · `$env:` 대입 = `VAULT_ADDR` · `VAULT_TOKEN`만 · `$global:` 대입 = `LASTEXITCODE`만 · pwsh 7.5 관문 문장 정확) **+ T100**: `Read-Host` 2곳(`readSecret` = `-AsSecureString` · `pickEnv` = `-MaskInput` · 바로 앞 = 입력 버퍼 비움) · vault 호출 다섯 각 정확히 1곳(요소 글자 그대로) · DSN 꼴 조각(`<hex 32>@` · `@o<숫자>` · `ingest.` · `sentry.io`) 0 · 해시 · 인코딩 0(정적 호출 · 금지 형 · 글자) · 계약 상수 한 곳씩 · 바이트 사본 셋(§2) · 값 입력 0 · JSON 쓰기 0.

### 사례 묶음

`-List` = **97**(정적 2 · 런타임 95 — 모두 자식 프로세스 · 리뷰 반영 전 91). 「묶음」은 하네스 끝 요약의 「묶음별」 이름이다.

| 묶음 | 사례 id | 수 | 무엇 |
|---|---|---|---|
| ST | `ST-static-R` · `ST-detector` | 2 | 정적 관문 · 구조 · 바이트 사본 셋 · 노출 검출기 자기 확인(양성 13 — DSN 전체 · 공개 키 · 조각 · 호스트 · 조직 · 프로젝트 · base64 · 해시 넷 · root 토큰 · 조각 / 음성 1 — 프롬프트 · 경로 · 끝 줄 · 신원 / 단언 설명 가림 1) |
| CB | `CB-R-<갈래>` | 7 | 클립보드 점검 일곱 갈래 — STOP 갈래는 입력 · Vault 0 |
| ML | `ML-R-<갈래>` | 6 | 모듈 로깅 여섯 갈래 — 클립보드 · vault 해석 · 입력 0 |
| PV | `PV-R-<갈래>` | 22 | 창 전제 여덟(`tokfile` · `env` · `env-addr` · `env-other` · `cli` · `cliapp` · `clicmd` · `args`) · Vault 도달 · 신원 여덟(입력 · lookup · kv 0) · root 토큰 여섯(`empty` · `form` · `dsn-at-root` · `word-at-root` · `lookup` · `notroot` — 대상 env 입력 · kv 0) |
| EN | `EN-R-<갈래>` | 13 | 대상 env — 고른 env 경로만 읽는다 넷(`dev` · `prod` · `prod-set` · `other-broken` — prod 경로가 망가져도 dev만) · `STOP aborted(env)` 아홉(`upper` · `upper-prod` · `trail` · `lead` · `empty` · `word` · `both` · `root`(root 토큰을 그 칸에) · `dsn`(DSN을 그 칸에) — kv 0 · 입력 미출력) |
| R | `R-01` – `R-43` | 43 | `empty` · `set`(dev · prod · 판 1–3) · absent 둘 · dead 셋(삭제 예약 · 파기 · v0) · 키 어긋남 셋 · 문자열 아님 일곱(null · 수 · 참거짓 · `[""]` · `[DSN]` · `[]` · 객체) · 글자 셋 밖 아홉(공백 하나 · 뒤 · 앞 · 가운데 공백 · 줄바꿈 · TAB · BOM · 전각 · NUL) · 읽기 오류 넷 · 재시도 · 제어열 · 미리 있는 `VAULT_ADDR` · `set`의 범위 둘(약 1,500자 · `hvs.` 꼴 — 꼴은 보지 않는다) · **판정 STOP 끝 줄의 prod 짝 여섯**(`R-38` – `R-43` — dead · 키 어긋남 · 문자열 아님(`[""]`) · 글자 셋 밖 · metadata 403 · kv get 403 → `r1s=STOP env=prod …` — 리뷰 2026-12-17 · absent의 prod 짝은 `R-06`) |
| ERR | `ERR-R-<단계>` | 4 | 모의 예외(`vault status` · 대상 env 입력 · `kv metadata get` · `kv get`) → catch 없이 `finally`가 `STOP error(<단계>)`를 끝 줄로 낸 뒤 예외 1 · 예외 글자 · `$Error`에 값 0 |

### 결과

- **시험 먼저(빨강 — 2026-12-17)**: ① 블록 파일이 없을 때 전체 1회 = **사례 1/91**(`ST-detector`만 — 정적 관문 「블록 파일 존재」 FAIL → 런타임 사례 0 실행 · 단언 23/125 · 2.7 s · exit 1 · 실행 ID 1dad84f98cdb) ② 스크래치 사본의 빈 블록(`& { Write-Host 'r1s=STOP stub' }`)으로 전체 1회 = **사례 1/91**(런타임 89가 자식에서 돌아 끝 줄 · 문법 · 다음 안내 · 차례 단언으로 빨강 · 단언 3,139/3,718 · 107.4 s · exit 1 · 실행 ID 1e7fb4281024 · SELF-home 같음 · SELF-canary 0(파일 362)).
- **초록으로 가는 동안 고친 것**(블록 글자 수정 0 — 블록은 처음 조립한 글자 그대로다):
  - 조립 스크립트(스크래치 · 저장소 밖): `[ordered]` 정수 키가 위치 인덱서로 풀림 · 매개변수 `[string]$Src` · `[string]$Out`과 대소문자만 다른 변수가 형 제약으로 문자열이 됨 → 고친 뒤 조립했다(그 전에는 블록 파일이 쓰이지 않았다).
  - 하네스 사례: `EN-R-staging` 거짓 양성(위 「T100에서 바꾼 것」) → `EN-R-word` · `R-30`의 기대 글자(모의 `metaGarbage`는 `data`가 문자열 → `$state`의 이유는 「current_version 이 정수가 아니다」).
  - 처음 조립 뒤 전체 1회(실행 ID 194af137b061): 사례 91/91 · 단언 4,023/4,023 · 122.4 s · exit 0. 그 하네스로 돈 변이 실행(8982f2062853)도 35/35 KILLED · 182.7 s였다.
- **단언 설명 가림(시험 먼저 — 2026-12-17)**: 그 변이 실행에서 `mR-print-dsn`(블록이 `dsn` 값을 찍는 변이)은 「화면 줄 머리 허용 목록」 단언이 잡았지만, 그 단언의 실패 설명이 찍힌 줄 — 가짜 DSN — 을 하네스 출력 · 변이 사본 결과 파일에 그대로 냈다(결과 파일 1곳 1줄 · 가짜 값이라 비밀은 아니다). `Check`가 그 사례의 노출 바늘을 긴 것부터 `<바늘>`로 가리게 하고 `ST-detector`에 가림 자기 확인을 더한 뒤 같은 두 변이(`mR-print-dsn` · `mR-print-len`)를 다시 돌렸다: KILLED 2/2 · 결과 파일의 DSN 꼴 0 · 설명 = `[<바늘>]`(실행 ID d05c7b06afa2).
- **전체 1회**(첫 마감 · 이 디렉터리의 블록 · `-Work` 스크래치 · `-Only` 없음 · 실행 ID 9fc542a647a8): 사례 91/91 · 단언 4,025/4,025 · 128.8 s · exit 0 · SELF-home 전후 같음(항목 6) · SELF-canary 0(파일 362) · 묶음별 ST 2 · CB 7 · ML 6 · PV 22 · EN 13 · R 37 · ERR 4 — 모두 초록 · 돌기 전 · 뒤 블록 · 하네스 sha256 같음(R `5035df40` · 하네스 `a9999d78`).
- **리뷰 반영(2026-12-17 — 독립 리뷰 지적 둘 · 시험 먼저 · 블록 글자 수정 0)**:
  - 지적 1 — `finally`의 클립보드 비움(블록 288줄)을 보는 단언이 없었다. 변이 `mR-fin-clip`(288줄 → `$null = 0` · 같은 글자인 74줄과 가르려고 변이 표에 `last`를 더했다)을 먼저 표에 넣고 돌렸다 → **SURVIVED**(`R-01` · `EN-R-root` · `PV-R-identity` · `ML-R-policy` 모두 PASS · 실행 ID 29f7521c7b64). 공통 사후 조건 「`finally`의 클립보드 비움」(§5)을 더한 뒤 **KILLED** — 네 사례 모두 그 단언 하나로 빨강(실행 ID b91a8629c05f).
  - 지적 2 — 판정 STOP 끝 줄의 env 칸을 prod로 보는 사례가 absent(`R-06`) 하나뿐이었다. 각 줄의 `env=$envSel`을 `env=dev`로 고정하는 변이 여섯(`mR-meta-env` · `mR-dead-env` · `mR-kvget-env` · `mR-keys-env` · `mR-notstr-env` · `mR-badstr-env` · 변이 표에 `sub`를 더했다)을 dev 사례와 아직 없는 prod 짝 id로 돌렸다 → 여섯 모두 **SURVIVED**(29f7521c7b64 · 대조 `mR-stop-env`는 KILLED). prod 짝 `R-38` – `R-43`을 더한 뒤 여섯 모두 **KILLED** — 잡은 것은 prod 짝뿐이고 dev 사례는 그대로 PASS다(끝 줄 · 끝 줄 env 단언 · b91a8629c05f).
  - 선택 제안(`$pickEnv`도 가려진 입력 직후 비움)은 적용하지 않았다 — §4 클립보드 · §7 열린 질문 4.
- **전체 1회**(리뷰 반영 뒤 마감 · 이 디렉터리의 블록 · `-Work` 스크래치 · `-Only` 없음 · 실행 ID de88b5b1227b): **사례 97/97 · 단언 4,397/4,397 · 146.8 s · exit 0** · SELF-home 전후 같음(항목 6) · **SELF-canary 0(파일 386)** · 묶음별 ST 2 · CB 7 · ML 6 · PV 22 · EN 13 · R 43 · ERR 4 — 모두 초록 · 돌기 전 · 뒤 sha256 같음(R `5035df40` · 하네스 `ecefdfa5`). 단언 수 = 첫 마감 4,025 + 기존 런타임 사례 89 × 1(새 공통 사후 조건) + 새 사례 여섯 283.

### 변이 시험(스크래치 사본에 한 줄씩 — 하네스가 실제로 잡는지)

- **방법**(T099 그대로): `-Mutate`가 블록을 `<Work>\mut-<실행 ID>\<변이 id>\`에 복사하고 **한 줄만** 바꾼다(찾는 글자가 정확히 한 줄에만 있어야 하고 · 바꾼 뒤 원본과 다른 줄 수 = 1 — 아니면 INVALID). 그 사본으로 이 하네스를 다시 부른다(`-Dir <사본> -Only <그 변이를 잡아야 하는 사례>`). KILLED = 하네스 exit ≠ 0 · 요약이 있고 FAIL 사례가 있다. 변이 모드 전후 SELF-home · 끝에 SELF-canary(`run-<ID>` · `mut-<ID>` 전부)도 본다. T100에서 더한 표 칸(리뷰 2026-12-17): `last`(같은 글자가 여러 줄이면 마지막 줄 — `first`의 짝) · `sub`(찾은 줄 안에서 바꿀 글자 — 그 줄에 정확히 한 번이어야 한다 · 아니면 INVALID · 없으면 `find` 그대로).
- **결과(리뷰 반영 뒤 마감)**(실행 ID d5603be7aca4 · 이 디렉터리의 블록 · 하네스 — 위 마감 전체 1회 de88b5b1227b과 같은 sha256 · 끝난 뒤에도 같음): **변이 42 · KILLED 42 · SURVIVED 0 · INVALID 0** · 210.5 s · exit 0 · 변이 모드 전후 SELF-home 같음(항목 6) · SELF-canary 0(파일 508) · 결과 출력 44 파일(전체 1회 · 변이 요약 · 사본마다 하네스 출력)의 DSN · 토큰 꼴 0(단언 설명 가림) · 사본마다 한 줄 다름을 하네스가 확인했다(42/42). 첫 마감(d5892be73ec0)은 35/35 · 가림을 넣기 전 판(8982f2062853)도 35/35였다. 아래 표의 「잡은 사례」는 리뷰 반영 뒤 마감 실행 출력과 줄마다 같다.

  | 변이 | 바꾼 것(한 줄) | 잡은 사례 |
  |---|---|---|
  | `mR-identity` | `cluster_name` 점검 끔 | `PV-R-identity` |
  | `mR-venv` | 창의 `VAULT_*` 가드 끔 | `PV-R-env` |
  | `mR-tokfile` | `~/.vault-token` 가드 끔 | `PV-R-tokfile` |
  | `mR-clipcheck` | 클립보드 점검 STOP 끔 | `CB-R-hist1` |
  | `mR-args` | 남는 인자 가드 끔 | `PV-R-args` |
  | `mR-cli-exe` | `Source` 끝 `\vault.exe` 확인 끔 | `PV-R-clicmd` |
  | `mR-notroot` | root 정책 점검 끔 | `PV-R-notroot` |
  | `mR-tokform` | root 토큰 `hvs.` 꼴 점검 끔 | `PV-R-form`(꼴 아닌 토큰이 Vault로 가서 `token-lookup`) |
  | `mR-tokclean` | `finally`의 `VAULT_TOKEN` 제거 끔 | `R-01`(env 남음) |
  | `mR-addrclean` | `finally`의 `VAULT_ADDR` 제거 끔 | `R-01` |
  | `mR-clip-after-paste` | `$readSecret`의 붙인 직후 클립보드 비움 제거(T080 사본 줄) | `R-01`(보안 입력 → 비움) |
  | `mR-fin-clip` | `finally`의 클립보드 비움 제거(같은 글자의 마지막 줄 — `last`) | `ML-R-policy` · `PV-R-identity` · `EN-R-root` · `R-01`(`finally`의 클립보드 비움) |
  | `mR-destroyed` | `$state`의 파기 판정 끔(T080 사본 줄) | `R-08` |
  | `mR-env-dev` | 대상 env 비교를 늘 `dev`로 | `EN-R-prod` |
  | `mR-env-ci` | `prod` 비교를 대소문자 무시로 | `EN-R-upper-prod` |
  | `mR-env-trim` | 대상 env 입력을 다듬는다(`.Trim()`) | `EN-R-trail` |
  | `mR-env-abort` | 대상 env 중단(`aborted(env)`) 끔 | `EN-R-word`(빈 경로로 metadata 호출) |
  | `mR-env-path` | 경로를 늘 dev 경로로 | `EN-R-prod` |
  | `mR-env-order` | 대상 env 정지점 전에 dev 경로 metadata를 읽는다 | `EN-R-prod`(사건 차례 골격) |
  | `mR-absent` | absent STOP 끔 | `R-05`(→ `read-error(kv-get)`) |
  | `mR-dead` | dead STOP 끔 | `R-07` |
  | `mR-retry` | metadata 조회 오류 뒤 한 번 더 읽는다 | `R-29`(재시도 0 · 골격) |
  | `mR-keys` | 키 셋 점검 끔 | `R-10` |
  | `mR-not-string` | 「문자열이 아니다」 STOP 끔 | `R-13`(이유 글자) |
  | `mR-dsn-other` | `empty` · `set` 밖 STOP 끔 | `R-20`(끝 줄 · 문법) |
  | `mR-dsn-type` | `dsn` 형 검사(`-is [string]`) 지움 | `R-14`(수 → 예외) · `R-16`(`[""]` → 이유 글자) |
  | `mR-dsn-empty` | `empty` 분류 끔 | `R-01` |
  | `mR-dsn-set` | 글자 셋 검사를 늘 참으로 | `R-20` |
  | `mR-dsn-anchor-A` | 글자 셋 정규식 `\A` 뺌 | `R-22`(앞 공백) |
  | `mR-dsn-anchor-z` | 글자 셋 정규식 `\z` 뺌 | `R-21`(뒤 공백) |
  | `mR-print` | `$readDsn`이 kv get 원문을 찍는다 | `R-02`(노출 0: 화면) |
  | `mR-print-dsn` | `dsn` 값을 찍는다 | `R-02`(줄 머리 · 노출 0 — 설명은 `<바늘>`) |
  | `mR-print-len` | `dsn` 길이를 `INFO` 줄로 찍는다(바늘로는 못 잡는 꼴) | `R-02`(화면 줄 머리 허용 목록) |
  | `mR-version` | 정상 끝 줄의 판을 1로 고정 | `R-02` |
  | `mR-stop-env` | absent 끝 줄의 env를 dev로 고정 | `R-06`(끝 줄 · env 짝) |
  | `mR-meta-env` | `read-error(metadata)` 끝 줄의 env를 dev로 고정(`sub`) | `R-42`(dev 짝 `R-29`는 PASS) |
  | `mR-dead-env` | `dead(version=<n>)` 끝 줄의 env를 dev로 고정 | `R-38`(`R-07`은 PASS) |
  | `mR-kvget-env` | `read-error(kv-get)` 끝 줄의 env를 dev로 고정 | `R-43`(`R-31`은 PASS) |
  | `mR-keys-env` | 키 어긋남 `present-unexpected` 끝 줄의 env를 dev로 고정 | `R-39`(`R-10`은 PASS) |
  | `mR-notstr-env` | 문자열 아님 `present-unexpected` 끝 줄의 env를 dev로 고정 | `R-40`(`R-13`은 PASS) |
  | `mR-badstr-env` | 글자 셋 밖 `present-unexpected` 끝 줄의 env를 dev로 고정 | `R-41`(`R-20`은 PASS) |
  | `mR-next` | `finally` 다음 안내를 늘 정상 갈래로 | `R-05`(STOP 갈래 안내) |

## 6. 라이브에서만 확인되는 것(하네스가 증명하지 못한다)

| 무엇 | 하네스 모형 · 기본 가정 | 라이브에서 어긋나면 |
|---|---|---|
| 실물 vault CLI 판 · 출력 꼴(`status` · `token lookup` · `kv metadata get` · `kv get` — JSON 봉투) · `vault` 첫 해석 = `Application` · 그 파일 = `…\vault.exe` | T098 라이브(2026-12-16 · CLI 2.1.0 · 서버 2.0.4)가 확인한 꼴 그대로 — 그 줄들을 T099를 거쳐 잘라 붙였다 | T099 README §7과 같다(`Source`가 `\vault.exe`로 끝나지 않으면 `STOP vault-cli-not-application`) |
| T075 v1의 실물 `kv get -format=json` — `data.data.dsn`이 JSON 문자열 `""`로 오는지 | 모의 = `{"dsn": ""}` → `ConvertFrom-Json`이 빈 문자열 → `dsn=empty` | 다른 꼴(null · 키 없음 · 배열)이면 `STOP env=<env> present-unexpected`(값 0 · fail-closed) → 끝 줄 · STOP 줄만 보고 → 블록 보정(시험 먼저) |
| 운영자 콘솔의 `Read-Host -MaskInput`이 `dev` · `prod`를 그대로 돌려주는지(IME · 붙여 넣기 · 끝 공백) | 모의 Read-Host = 대본 글자 그대로 | 다르면 `STOP aborted(env)`(kv 0) — 키보드로 다시 친다 · 거듭되면 보고 |
| 실물 판 번호 — W 전 v1(T075) | 모의 기본 kv = 두 env v1 | 판이 다르면(그 사이 다른 기록자) 끝 줄을 그대로 보고 — R은 판만 말한다 |
| Windows 클립보드 · 보안 입력 · pwsh 7.5 · 모듈 로깅 · 남는 인자 | T098 · T099 README §7과 같다 | 같다 |
| 블록 밖 — W 뒤 ESO가 `SENTRY_DSN`을 바꾸고 Reloader가 롤아웃하는지 · `sentry_smoke` · `sentry-1` | — | 런북 §4 T100 절(결정 뒤) · 브리프 §5 라이브 L1(dev) · L2(prod) |

**라이브 결과**: 아직 없다(빌드만 — 라이브 실행 0). 라이브는 결정 · W 리뷰 뒤 운영자(사용자 동석)가 env마다 R → W → R 차례로 돈다(브리프 §3.6 「절차」).

## 7. 결정 대기 · 열린 질문

### 결정 U-2 뒤에 할 것(이 빌드에 없다)

- **블록 W `w1-sentry-kv-seed.ps1`**(브리프 §3.6 W): 대상 env 정지점 → DSN 보안 입력(붙인 직후 클립보드 비움 · 앞뒤 공백만 다듬는다) → 꼴 판정(Vault 0 — 정규식은 실물 DSN 꼴로 다시 확인) → 도달 · 신원 → root → 판정(present v1 빈 `dsn` = 쓰기 예정 · 같은 해시 = `SKIP present-same` · 다른 실값 = `STOP present-different` — 교체는 회전 절차) → `seed` → `kv put "-cas=<현재 판>"`(JSON stdin · 그 요청만 `VAULT_MAX_RETRIES=0`) → 되읽기 SHA-256 · 새 판 확인(CAS 거부 · 응답 유실 갈래는 T098 · T099 W와 같다). **U-2에 매이는 것**: 교차 env 판정 — (a) env별 키 = 다른 env 경로 `dsn`과 해시가 같으면 STOP · (b) 키 공유 = 같아야 정상 · (c) prod만 = dev 시드 갈래 없음. 하네스는 `$BLOCKS`에 W를 더하고 W · 값 단계 · 차례(SC — 같은 모의 kv로 R → W → R) 묶음과 W 변이를 그때 시험 먼저 쓴다(T099 하네스 W 묶음 꼴 · 정적 관문에 `$sha` · `$stopWord` 바이트 사본 · `kv put` 꼴).
- **런북 `docs/runbooks/bootstrap.md` §4 T100 절**(선행 조건 · 창 · 차례 · 실패 표 · 기록 칸): W와 함께 쓴다. bootstrap.md는 다른 작업이 편집 중이라 그때 재기반한다(브리프 §3.6 · §10). 그때까지 R의 사전 · 실패 표는 이 문서 §3 · §4다.
- **`docs/runbooks/secret-rotation.md` DSN 두 행**(identity-admin — U-2 · web — U-4): `tests/scripts/runbooks.tests.ps1`의 행 이름 단언을 먼저 고친다(브리프 §3.6).

### 열린 질문(리뷰 · 컨트롤러 판단)

1. **정지점 차례** — R은 root 토큰 → 대상 env다(컨트롤러 과제 글의 차례). 선례 T075 W-2는 env → root였고, 브리프의 W는 env · DSN을 Vault보다 먼저 받는다. R에서 root 뒤로 둔 효과: env 칸에 비밀을 잘못 붙이는 길이 좁다(root 토큰을 붙인 직후 클립보드가 비었다). W와 차례를 맞출지는 W 설계 때 정한다.
2. **`set`의 범위** — R은 공백 없는 인쇄 가능 ASCII면 꼴과 무관하게 `set`이고, 그 밖 문자열은 `STOP present-unexpected`다(빌더 판단 — 브리프 문면은 「빈 값 여부」). 꼴까지 볼지는 W의 DSN 정규식을 실물로 확인한 뒤 정한다.
3. **`absent` = STOP** — data-model §8(경로가 없으면 `SecretSyncedError`) · T075 기록 근거. U-2 (c)(prod만)에서도 dev 경로는 빈 `dsn`으로 남는다는 가정이다(dev 경로를 지우는 답이 나오면 R의 dev `absent` 갈래를 다시 본다).
4. **대상 env 입력 직후 클립보드 비움**(리뷰 2026-12-17 선택 제안 — 적용하지 않았다): 그 칸에 비밀(root 토큰 · DSN)을 붙이면 `dev` · `prod`가 아니라서 곧바로 `STOP aborted(env)` → `finally`가 비운다(그 사이 Vault 호출 · 입력 0 — `EN-R-root` · `EN-R-dsn`을 새 공통 사후 조건이 본다). `dev` · `prod`를 친 경로에는 붙인 비밀이 없다. 그래서 바로 비워도 `finally`보다 앞당겨지는 것이 거의 없고, 선례 T075 W-2 `$pickEnv`도 비우지 않는다. 블록 글자는 바꾸지 않았다(리뷰 표면 그대로). W 설계에서 정지점 차례(질문 1)를 정할 때 같이 본다.
