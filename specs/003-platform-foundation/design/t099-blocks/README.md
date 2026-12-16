# T099 블록 — kv/platform/grafana-cloud/iac · alerting 시드 한 쌍(R · W) · 모의 하네스 · 끝 줄 정본 · 쓰임 · 라이브에서만 확인되는 것

빌드 2026-12-16(T099 — Grafana Cloud IaC `infra/grafana`의 자격 두 개). `infra/grafana` 첫 apply 전에 운영자가 Vault KV v2 `kv`(마운트 `kv`)에 Grafana 스택 서비스 계정 토큰(역할 Admin — `kv/platform/grafana-cloud/iac` 키 `token` · `infra/grafana` provider가 ephemeral로 읽는다)과 contact point의 Discord webhook(`kv/platform/grafana-cloud/alerting` 키 `discord_webhook_url` · data 소스로 읽는다)을 한 번 넣는다. 키 계약은 `../../data-model.md` §8 `kv/platform/grafana-cloud/iac` · `alerting` 행(T099 보정 2026-12-11 — 「ESO 밖」 = `infra/vault/policies.tf` `eso-platform`의 `kv/{data,metadata}/platform/grafana-cloud/*` deny 두 줄 · 시드는 deny apply와 정책 되읽기 **뒤에**)이다. 이 문서는 **블록 글자 · 끝 줄 · 쓰임 · 하네스 결과의 정본**이다 — 런북 `docs/runbooks/bootstrap.md` §4 T099가 「정확한 글자는 블록 README」로 미룬 줄은 §4에 있다. **빌드 동안 라이브 실행 0** — Vault · 클러스터 · 네트워크 호출 0이고, 블록은 모의 하네스의 격리된 자식 프로세스에서만 돌았다(실물 클립보드 · 콘솔 입력 · 레지스트리 쓰기 0). 라이브 결과의 자리는 런북 §4 T099 기록 칸이다. 선례 = `../t098-blocks/`(같은 날 라이브로 돈 쌍 — R · W 꼴 · 하네스 꼴) · `../t080-blocks/`(공통 함수 원본) · `../t076-blocks/w7-seed-tester-m2m.ps1` · `../t045-blocks/op1-seed.ps1`. 옆 경로 `kv/platform/grafana-cloud`(T098 · ESO · Alloy)는 이 쌍이 읽지도 쓰지도 않는다(하네스가 vault argv의 경로를 사례마다 본다).

**T098 쌍과 다른 점**(컨트롤러 결정 — 바꾸지 않는다): ① 경로 둘(경로마다 키 하나) — 끝 줄 하나가 두 경로를 함께 말한다(§3). ② **deny 확인**: R · W 모두 root 토큰 확인 뒤 · 경로 판정 전에 `eso-platform` 정책을 되읽어 grafana-cloud deny 두 줄을 본다 — 없거나 바뀌었으면 `STOP deny-missing`이고 W는 **값을 묻지 않는다**(Admin 토큰은 ESO가 그 경로를 읽을 수 있는 동안 입력하지 않는다). ③ W의 차례: 가드 → 도달 · 신원 → root 토큰 → deny 확인 → 경로별 판정 → 값 둘 → 대조 → `seed` → 경로마다 put · 되읽기(T098 W는 값을 Vault보다 먼저 받았다 — T099는 deny 확인이 값보다 먼저라 값이 뒤로 가고, 대신 「값 입력과 판정 사이 Vault 호출 0」을 하네스가 사건 차례로 본다). ④ `finally`의 「다음」 안내가 끝 줄 갈래로 갈린다(W: `PASS` · `SKIP` → 블록 R / 그 밖 → STOP 안내 · 런북 실패 표 · R: 정상 → 끝 줄에 따라 W 또는 컨트롤러 / 그 밖 → 실패 표).

**리뷰 보정(2026-12-16 — deny 확인의 줄 꼴)**: 처음 판의 deny 확인은 정규화한 줄에서 두 가지만 봤다. deny 두 줄이 각각 정확히 한 번인지, `grafana-cloud`가 든 그 밖 줄이 0인지다. 그래서 Vault 정책 파서(HCL1)에서 효력이 없는 정책도 `ok`로 받았다. 예는 deny 두 줄을 블록 주석(`/*` · `*/` 줄)으로 감싼 정책, 정확 경로 read 줄의 `-`를 역슬래시-u002d 이스케이프로 숨긴 정책이다. 하네스에서 보정 전 W는 이 정책들에서 값을 묻고 썼다(빨강 실행 a417cf32d5d8 — 끝 줄 `w1gx=PASS iac=seeded(v1) alerting=seeded(v1) readback=match`). 보정 뒤 `$denyState`는 **모든 줄이 한 줄 규칙 꼴인지**도 본다(§1 「deny 확인」 · 하네스 `$RULE_FORM`). 하나라도 어긋나면 `STOP deny-missing`이고, 이유에는 「한 줄 규칙 꼴이 아닌 줄 n개」만 적는다(글자는 내지 않는다). 리뷰가 제안한 최소 보정은 `Get-EsoPlatformAcl` 줄 문법 + 경로 역슬래시 0이었다. 그것만으로는 HCL1 `${…}` 보간(따옴표 · 줄바꿈을 삼켜 deny 두 줄을 경로 글자로 만든다)과 `{{…}}` 정책 템플릿이 남는다. 그래서 경로 글자를 허용 목록으로 좁혔다(변이 `mW-deny-path-bs` — 최소 보정 꼴 — 를 `DN-W-interp` · `DN-W-template`이 잡는다 · §6).

## 1. 파일

| 파일 | 블록 | 종류 | 줄 | 역할 |
|---|---|---|---|---|
| `r1-gx-kv-judge.ps1` | R | 판정(운영자 · 창 D · 쓰기 0) | 311 | deny 확인 → 두 경로 판정(absent · present(키 하나 정확) · dead · 키 어긋남 · 읽기 오류 — 경로마다 따로 · 한 경로가 멈춰도 다른 경로를 판정) |
| `w1-gx-kv-seed.ps1` | W | 쓰기(운영자 · 창 D) | 429 | 가드 → 도달 · 신원 → root → deny 확인 → 경로별 판정(STOP이면 값 0) → 값 둘(보안 입력 · 꼴 — 입력과 판정 사이 Vault 0) → 대조(같으면 그 경로 쓰기 0 · 다르면 STOP) → `seed` → 경로마다 `kv put -cas=0`(JSON stdin · 그 요청만 `VAULT_MAX_RETRIES=0`) → 비 0이면 CAS여도 재판정 → 되읽기 |
| `harness.ps1` | — | 모의 하네스 | 1585 | 블록 둘을 **사례마다 격리된 자식 pwsh**(env 허용 목록)에서 모의로만 돌린다 · 정적 관문 · SELF-home · SELF-canary · 변이 시험(`-Mutate`)(§6) |
| `README.md` | — | — | — | 이 문서 |

줄 수 · sha256(앞 8자)은 마지막 전체 하네스 실행 때의 값이다(2026-12-16 리뷰 보정 뒤 · 실행 ID 602632c58b79 · 244/244 — 돌기 전 · 뒤 같음 · 변이 실행 f53a706ab9fc도 같은 글자): R `45e92a21` · W `657737f5` · 하네스 `29e46c2b`. 리뷰 보정 전 판(실행 b0ed391abc51 · 228/228 · 변이 fb265aedebc4): R `5b65b6c5`(305줄) · W `33567ae6`(424줄) · 하네스 `d37e9ae5`(1533줄). 하네스는 블록 규약 대상이 아니다(빈 줄 · 함수 정의가 있다).

### 블록 공통 규약(블록 글자에서 확인한 것 — 하네스 정적 관문 `ST-static-<블록>`과 같은 판정)

- **둘 모두**(T098 그대로): BOM · CR · TAB 0 · 빈 줄 0 · 첫 줄 `& {` · 최상위 문장 1개 · 끝 `}` + LF 1 · UTF-8 유효 · 파서 오류 0 · 본문 첫 문장 `Set-PSDebug -Off`(1곳) · 세션 고정(`$ErrorActionPreference = 'Stop'` · `$WarningPreference = 'Continue'` · `$PSNativeCommandUseErrorActionPreference = $false` · `$WhatIfPreference = $false` · `$ConfirmPreference = 'High'` · `$PSDefaultParameterValues = @{}` · `Set-StrictMode -Version 3.0`) · `try` / `finally` 하나(catch 0 — 예상 밖 예외는 `finally`가 `<접두> STOP error(<단계>)`를 낸 뒤 밖으로 나간다) · `function` · `trap` · `throw` · `exit` 0 · 출력은 `Write-Host` / `Write-Warning`뿐 · `finally` 첫 문장들 = 블록이 만든 `VAULT_TOKEN` · `VAULT_ADDR` 제거(W는 셋째로 `VAULT_MAX_RETRIES` — `put`마다 바로 뒤에 이미 지우고 예외 때만 여기서) · **`finally` 끝 세 문장 = `if (-not $end) { $end = "<접두>STOP error($stage)" }` → 끝 줄 갈래로 가른 창 종료 체크리스트(다음 안내) → `Write-Host $end`**(끝 줄이 늘 마지막 줄) · 응답 · 로그에서 온 글자는 `\p{Cc}` → `?`(80자 — `$clean`) · `$Error`는 이 실행분만 `finally`가 지운다.
- **계약 상수 한 곳씩**: `$vaultAddr = 'http://127.0.0.1:18200'` · `$clusterName = 'vault-cluster-d3b29227'` · `$policyPath = 'sys/policies/acl/eso-platform'` · `$paths = [ordered]@{ iac = 'kv/platform/grafana-cloud/iac'; alerting = 'kv/platform/grafana-cloud/alerting' }`(판정 · 입력 · 쓰기 차례 = iac → alerting) · `$keyOf = [ordered]@{ iac = 'token'; alerting = 'discord_webhook_url' }` · `$denyLines = @('path "kv/data/platform/grafana-cloud/*" { capabilities = ["deny"] }', 'path "kv/metadata/platform/grafana-cloud/*" { capabilities = ["deny"] }')` — 하네스는 이 상수를 **`infra/vault/policies.tf` `eso-platform` heredoc에서 뽑은 grafana-cloud 줄 둘**(아래 정규화 뒤 · 이 차례)과 글자 그대로 대조한다(정책이 바뀌면 `ST-static`이 먼저 빨개진다).
- **바이트 사본 · 잘라 붙이기**: 블록 파일은 T098 블록 파일에서 줄 번호로 잘라 붙여 만들었다(손으로 옮겨 적지 않았다 — 끝 줄 접두 `r1gc=` → `r1gx=` · `w1gc=` → `w1gx=`만 바꿨다): R = T098 R 41–151(헬퍼 — T080 R 사본) · 152–236(모듈 로깅 · 남는 인자 · 클립보드 · Vault 전제 · 도달 · 신원 · root 토큰) / W = T098 W 48–161(헬퍼 — T080 R · W 사본 + `$readData`) · 162–192 · 194–203 · 238–241 · 243–263 · 265–280. 그 밖(머리 주석 · 상수 · `$denyState` · deny 확인 · 판정 · 값 · 대조 · 쓰기 · 끝 줄 · `finally`)은 새로 썼다. 하네스가 AST로 뽑은 스크립트블록 글자의 sha256을 원본과 대조한다: R · W 공통 = T080 R의 `$eq` · `$has` · `$prop` · `$parseJson` · `$clean` · `$firstErr` · `$tilde` · `$readSecret` · `$clipCheck` · `$state` · `$sameSet` / R만 = T080 R `$readKeys` / W만 = T080 W `$sha` · `$stopWord` · T098 W `$readData`. 모듈 로깅 가드 · 실효 확인 문장 뭉치는 T080 R과 끝 줄 접두만 다른 같은 글자다. **`$denyState`는 R과 W가 같은 글자다**(하네스가 두 파일의 sha256을 대조).
- **pwsh 7.5 관문 · 모듈 로깅 4키 가드 + 실효 확인 · 남는 인자 · 클립보드 점검 · Vault 로그인 규약**: T098 README §1과 같다(같은 줄을 잘라 붙였다) — `~/.vault-token` 있으면 멈춤 · 창의 `VAULT_*`는 `VAULT_ADDR=http://127.0.0.1:18200`만 허용 · `vault` 첫 해석이 `Application`이 아니면 멈춤 · `vault status`(닿지 않으면 5 s 뒤 1회) → `cluster_name` = `vault-cluster-d3b29227` → root 토큰(보안 입력 · `hvs.` 꼴 아니면 Vault로 보내지 않는다) → `token lookup`(정책에 `root`) → 블록이 만든 `VAULT_ADDR` · `VAULT_TOKEN`만 `finally`가 지운다.
- **deny 확인(`$denyState` — R · W 같은 글자)**: `vault read -format=json sys/policies/acl/eso-platform`(인증된 읽기 — root) → `data.policy`(문자열이 아니면 `read-error(policy)`) → **줄 정규화 = `\r?\n`으로 나눔 → 줄마다 앞뒤 공백 제거(`.Trim()`) → 공백 · TAB 연속을 한 칸으로(`-creplace '[ \t]+', ' '`) → 빈 줄 제거**(정규화만 `tests/scripts/grafana-config.tests.ps1` `Get-EsoPlatformAcl`과 같다 — 줄 끝 CRLF · 들여쓰기 · 겹친 공백 · TAB · 앞뒤 빈 줄은 같은 정책으로 읽는다) → 판정(줄 전체 Ordinal · 셋 다 맞아야 `ok`):
  1. **모든 줄이 한 줄 규칙 꼴**(리뷰 보정 2026-12-16): `-cnotmatch '\Apath "[A-Za-z0-9_./-]+\*?" \{ capabilities = \["[a-z]+"(?:, "[a-z]+")*\] \}\z'`(하네스 계약 `$RULE_FORM`과 글자 그대로 — 정적 단언). `Get-EsoPlatformAcl`의 줄 문법(403줄 — 경로 `[^"]+`)에 경로 글자 허용 목록(영숫자 · `_` · `.` · `/` · `-`와 끝 `*` 하나)을 더한 꼴이다. 꼴 밖은 다음과 같다.
     - 주석(`#` · `//` · `/* */`): `Get-EsoPlatformAcl`은 policies.tf 원문의 전체 행 주석을 먼저 지운다. 블록은 Vault가 돌려준 글자를 보므로 지우지 않고, 뜻이 같은 주석 줄에서도 멈춘다(fail-closed).
     - 역슬래시: HCL 이스케이프가 `grafana-cloud` 글자를 숨긴다.
     - `$` · `{` · `}`: HCL1 `${…}` 보간은 따옴표 · 줄바꿈을 삼켜 뒤 줄을 경로 글자로 만든다. `{{…}}`는 요청 때 펼쳐지는 정책 템플릿이다. 이 두 동작은 hashicorp/hcl v1 스캐너 · Vault 템플릿 정책에 대한 지식이다(이 빌드에서 소스를 다시 읽지 않았다). 그 동작이 없더라도 꼴 밖은 fail-closed일 뿐이고, 라이브 정책 여섯 줄에는 `$` · `{` · `}`가 든 경로가 0이라 영향이 없다.
     - `+` 세그먼트 · 가운데 `*` · `**`(`Get-EsoPlatformAcl`도 해석 불가로 막는 꼴) · 여러 줄 HCL · JSON 꼴.
  2. **deny 두 줄이 각각 정확히 한 번**(`$denyLines`).
  3. **`grafana-cloud`가 든 그 밖 줄 0**: 1이 맞으면 HCL1은 줄마다 규칙 하나로 읽는다. 그러면 같은 정책 안에서 deny glob보다 우선하는 규칙(정확 경로 · 접두가 더 긴 glob)은 반드시 `kv/{data,metadata}/platform/grafana-cloud/` 접두를 글자로 품는다. 이 조건이 그 덮개를 잡는다.

  하나라도 어긋나면 `deny-missing`이다(이유 = 꼴 밖 줄 수 · 어느 deny 줄 · 덮는 줄 수 · 정책 줄 수). 정책 없음(`No value found at …`) = `deny-missing` · 그 밖 조회 오류 · 해석 불가 = `read-error(policy)`. 정책 글자는 화면에 내지 않는다. 범위: 이 확인은 `eso-platform` 정책 하나만 본다 — ESO 토큰에 함께 붙는 내장 `default` 정책은 보지 않는다(§7).
- **판정과 쓰기를 나눈다**: R = 판정(쓰기 0 — `kv put` 코드 경로 0 · 값 입력 0 · 정지점은 root 토큰 하나) · W = 쓰기. W의 앞뒤에는 따로 부르는 R이 선다(R → W → R).
- **W의 차례**(컨트롤러 결정 — 바꾸지 않는다): 가드(vault 호출 0) → 도달 · 신원 → root 토큰 → root 확인 → deny 확인(없으면 값 프롬프트 0으로 STOP) → 경로별 판정(absent = 쓰기 예정 · present = 키 하나 · 문자열이면 현재 값의 SHA-256만 메모리에 · 그 밖 = STOP — 하나라도 STOP이면 값을 묻지 않는다) → 값 둘(보안 입력 · `token` → `discord_webhook_url` · 붙일 때마다 클립보드를 비운다) → 꼴 판정(입력과 판정 사이 Vault 호출 0) → present 대조(같으면 그 경로 쓰기 0 · 다르면 `present-different` STOP — 다른 경로도 쓰지 않는다 · 덮어쓰지 않는다) → absent가 하나라도 있으면 정지점 `seed` → absent 경로마다(iac → alerting) `$json | vault kv put "-cas=0" $p -`(값은 stdin JSON — argv 0 · 그 한 요청만 `$env:VAULT_MAX_RETRIES = '0'` · 바로 뒤에 지운다) → 비 0이면 CAS 문구가 있든 없든 값 없이 재판정 → 되읽기(v1 · 키 하나 · SHA-256) — 한 경로가 어긋나면 다음 경로는 쓰지 않는다. vault CLI stderr는 화면에 내지 않는다(응답은 변수로만 받아 CAS 문구만 본다).

## 2. 블록 표

| 파일(블록) | 누가 | 단계 | 창 | 전제 env(비밀 아님) | 하는 일 | 정지점(입력 차례) | 끝 줄(정상 · §4가 전체) |
|---|---|---|---|---|---|---|---|
| `r1-gx-kv-judge.ps1`(R) | 운영자 | ① W 전 · ③ W 뒤 | 창 C(Vault 18200) · 창 D | 없음(`VAULT_ADDR=http://127.0.0.1:18200`만 허용) | 가드 → 도달 · 신원 → root → deny 확인 → 경로마다 metadata → (살아 있으면) 키 이름만 | root 토큰(보안 입력) | `r1gx=iac=absent alerting=absent` · `r1gx=iac=present(keys=token, version=<n>) alerting=present(keys=discord_webhook_url, version=<m>)`(칸마다 absent · present 섞일 수 있다) |
| `w1-gx-kv-seed.ps1`(W) | 운영자 | ② | 창 C · 창 D | 없음 | §1 「W의 차례」 | ① root 토큰 ② 값 둘(`token` → `discord_webhook_url` — deny 확인 · 경로 판정 뒤) ③ `seed`(absent 경로가 있을 때만 · 가려진다 · 대소문자 구분) | `w1gx=PASS iac=seeded(v1) alerting=seeded(v1) readback=match`(칸 = `seeded(v1)` · `seeded(v1, response-lost)` · `present-same(version=<n>)`) · `w1gx=SKIP iac=present-same(version=<n>) alerting=present-same(version=<m>)` |

- **실행 꼴(창 D — 블록마다 새 창)**: `pwsh -NoProfile -File '<모노레포 절대 경로>\specs\003-platform-foundation\design\t099-blocks\<파일>'` — 절대 경로로만 · 인자 0 · 붙여 넣지 않는다. env로 넘기는 것은 없다 — 비밀은 정지점에서만 받는다. 블록은 새 프로세스로 돌고 끝 줄 바로 위에 창 종료 체크리스트(다음 안내) 한 줄을 낸다.
- **값 꼴**(기본 꼴 — 아래 「꼴의 근거」 · 값은 저장소에 0 · 비밀번호 관리자에만): 블록 W의 `$shape` 표(정규식 · `-cnotmatch` — 대소문자 구분 · `\A…\z`)와 `$hint` 표(STOP 안내 글자). 하네스 계약표 `$RE`와 글자 그대로 같다(정적 단언).

  | 키 | 꼴(정규식) | 흔한 사고 |
  |---|---|---|
  | `token`(iac) | `\Aglsa_[A-Za-z0-9]{32}_[0-9a-f]{8}\z` | `GLSA_` · 대문자 16진(대소문자 구분) · 본문 31 · 33자 · 검사 합 없음 · 앞 · 뒤 군글자 = `shape(token)` · `glc_`(Access Policy — T098 몫) = `access-policy-token(token)` · `hvs.` = `vault-token-pasted(token)` · webhook URL을 이 칸에 = `shape(token)` |
  | `discord_webhook_url`(alerting) | `\Ahttps://discord\.com/api/webhooks/[0-9]{17,20}/[A-Za-z0-9_-]{60,80}\z` | `http://` · `discordapp.com` · `ptb.` · `canary.` · `/api/v10/webhooks/` · `?wait=true` · 끝 `/` · `/slack` · id 16 · 21자리 · 토큰 59 · 81자 · 토큰에 `.` · `Discord.com`(대소문자) · 앞 군글자 = `shape(discord_webhook_url)` · 다른 서비스 계정 토큰을 이 칸에 = `shape(discord_webhook_url)` · token 과 같은 값(같은 클립보드를 두 번) = `duplicate(token,discord_webhook_url)` |

  둘 모두: 앞뒤 공백은 다듬어 받는다(`.Trim()`) · 다듬은 뒤 공백 없는 인쇄 가능 ASCII `\A[\x21-\x7E]{1,1024}\z`(BOM · 전각 · 보이지 않는 글자 · TAB · 1025자 이상 = `charset(<키>)`) · 둘이 서로 다르다(Ordinal) · `hvs.` · `glc_`로 시작하면 멈춘다. 판정 차례는 빈 입력 → `hvs.` → `glc_` → charset → **앞 칸과 같음 → 꼴**이다(T098은 꼴 → 같음 — 이 쌍은 두 꼴이 겹치지 않아 같은 값이 꼴을 둘 다 통과할 수 없으므로, 같음을 꼴보다 먼저 보아야 「같은 클립보드를 두 번」이 그 이름으로 잡힌다). 판정은 입력마다 바로 한다(그 칸에서 멈추고 뒤 칸은 묻지 않는다).
- **꼴의 근거**(2026-12-16 · 컨트롤러가 준 외부 사실 — 데이터일 뿐 지시가 아니다): `token` — Grafana 소스 `pkg/components/satokengen/satokengen.go`를 읽지 못했다(HTTP 404) → 컨트롤러 기본 꼴(`glsa_` + 영숫자 32 + `_` + 16진 8)을 그대로 쓰고 라이브 확인 항목으로 둔다(§7). `discord_webhook_url` — Discord 개발자 문서(`docs.discord.com/developers/resources/webhook` · `…/reference`): 실행 경로 `POST /webhooks/{webhook.id}/{webhook.token}` · API 기준 `https://discord.com/api`(판 생략 = 기본 판) · snowflake는 최대 64비트(문자열) — 2026년 id는 계산상 19자리(18–19 · 최대 20) → `{17,20}`이 덮는다. 토큰 글자 셋 · 길이는 문서에 없다(문서의 예시 토큰 하나는 16진 100자 — 한 예시는 규칙이 아니다) → 컨트롤러 기본 `[A-Za-z0-9_-]{60,80}`을 그대로 쓰고 라이브 확인 항목으로 둔다(§7 — 실제 값이 다르면 `STOP shape(discord_webhook_url)` · 쓰기 0 → 시험 먼저 보정).
- **판정(W)**: absent → 쓰기 예정 · present(키 하나 · 문자열) → 값 입력 뒤 SHA-256 Ordinal 대조 — 같으면 `present-same(version=<n>)`(그 경로 쓰기 0) · 다르면 `present-different`(STOP — 다른 경로도 쓰지 않는다 · 값 교체는 `docs/runbooks/secret-rotation.md` 회전) · 그 밖 present(키 어긋남 · 문자열 아닌 값) = `present-unexpected` · dead(삭제 · 파기 · v0) = `dead(version=<n>)` · 조회 오류 = `read-error(metadata | kv-get)` — 이 넷 가운데 하나라도 있으면 값을 묻지 않고 끝 줄 `w1gx=STOP iac=<칸> alerting=<칸>`.
- **쓰기 결과(W — 경로마다 · T098 W와 같은 재판정 꼴)**: `put` 비 0이면 stderr에 CAS 문구(`check-and-set parameter did not match the current version`)가 있든 없든 값 없이 재판정한다.
  - CAS 거부: 재판정이 live v1이 아니면(없음 · dead · v2 이상 · 조회 오류) `cas-rejected`(이 실행의 값인지 확인 불가 — `FAIL`로 단정하지 않는다) · live v1이면 되읽기 → 키 하나 · 해시 · v1 일치 = `cas-rejected(own-values)`(이 실행의 값 — W 다시 = 그 경로 `present-same(version=1)`) · 어긋남 = `cas-rejected`(다른 기록자).
  - CAS 아님: 없음 = `put-rejected(not-written)`(FAIL — 쓰지 않음 · 다시 돌려도 된다) · v1 + 되읽기 일치 = `seeded(v1, response-lost)`(PASS 칸) · v1 + 다름 = `race` · 그 밖 = `unconfirmed`.
  - 되읽기 실패 · 어긋남 = `readback-unread` · `readback(keys)` · `readback(hash)` · `readback(version)`(지우지 않는다 · 다시 쓰지 않는다). 쓰기 뒤 STOP의 값 대조는 W를 새 창에서 다시 돌려서 한다(present면 쓰기 0) — R은 값을 보지 않는다.
  - 어느 경로든 성공(`seeded(…)`)이 아니면 다음 경로는 쓰지 않는다 — 그 경로 칸은 `absent`로 남는다. W를 다시 돌리면 쓰인 경로는 `present-same(version=1)`로 건너뛰고 남은 경로만 쓴다(부분 재실행 — 사례 `W-02` · `SC-04` · `SC-05`).

## 3. 판정 셋 · 끝 줄 문법

- **판정 셋**(T080 · T098 그대로): `WAIT` = 과도 상태(Vault 닿지 않음 — 5 s 뒤 블록 안에서 1회 다시 보고, 그래도면 끝 줄) / `FAIL` = 확정 실패이며 쓰지 않았음이 확인됨(`put-rejected(not-written)` — 원인을 고친 뒤 다시 돌려도 된다) / `STOP` = 사람 판단(보안 사건 후보 · 모호 · 다음 단계 금지).
- **끝 줄 꼴 셋**: ① 정상 꼴(R `r1gx=iac=<칸> alerting=<칸>` · W `w1gx=PASS iac=<칸> alerting=<칸> readback=match` · `w1gx=SKIP iac=<칸> alerting=<칸>`) ② **두 경로 꼴**(경로 판정 · 대조 · 쓰기 단계에 이른 비정상 — `r1gx=STOP iac=<칸> alerting=<칸>` · `w1gx=STOP iac=<칸> alerting=<칸>` · `w1gx=FAIL iac=<칸> alerting=<칸>` — 두 경로의 결과를 함께 낸다) ③ 한 낱말 꼴(그 전 단계 — `<접두>STOP <분류>` · `<접두>WAIT <분류>` · 분류에 공백 없음).
- **칸 낱말**(iac 칸의 `keys=`는 `token` · alerting 칸은 `discord_webhook_url`):

  | 칸 | 블록 | 뜻 | 분류 |
  |---|---|---|---|
  | `absent` | R · W | 경로 없음(W 쓰기 칸에서는 「이 실행이 쓰지 않았다」 — 앞 경로가 어긋나 멈춘 것) | 정상 · 남은 칸 |
  | `present(keys=<키>, version=<n>)` | R · W | 살아 있고 키 하나 정확(W에서는 다른 경로가 판정에서 멈춰 대조 전) | 정상 |
  | `dead(version=<n>)` · `present-unexpected` · `read-error(metadata)` · `read-error(kv-get)` | R · W | 판정 STOP | STOP |
  | `present-same(version=<n>)` | W | 입력 값과 같다(쓰기 0) | 정상 |
  | `present-different` | W | 입력 값과 다르다(쓰기 0) | STOP |
  | `seeded(v1)` · `seeded(v1, response-lost)` | W | 썼고 되읽기 일치(응답 유실 뒤 되읽기로 확인 포함) | 정상 |
  | `put-rejected(not-written)` | W | 거부 · 쓰지 않음 확인 | FAIL |
  | `cas-rejected` · `cas-rejected(own-values)` · `unconfirmed` · `race` · `readback-unread` · `readback(keys)` · `readback(hash)` · `readback(version)` | W | 쓰기 결과 STOP | STOP |

- **판정 낱말과 칸의 짝**(하네스 `Grammar-Ok`가 모든 사례의 끝 줄에 본다): R 두 경로 꼴의 `STOP` ⇔ STOP 칸 ≥ 1(정상 꼴 = STOP 칸 0) · W `PASS` = 칸이 모두 `seeded(…)` · `present-same(…)`이고 `seeded` ≥ 1 · `SKIP` = 두 칸 모두 `present-same(…)` · `FAIL` = `put-rejected(not-written)` ≥ 1 · STOP 칸 0 · 나머지 칸은 `absent` · `seeded(…)` · `present-same(…)`뿐 · `STOP`(두 경로 꼴) = STOP 칸 ≥ 1.
- **정규식**(하네스 `$GRAMMAR` — 글자 그대로):
  - 칸 R: `(absent|present\(keys=(token|discord_webhook_url), version=[0-9]+\)|dead\(version=[0-9]+\)|present-unexpected|read-error\((metadata|kv-get)\))`
  - 칸 W: `(absent|present\(keys=(token|discord_webhook_url), version=[0-9]+\)|present-same\(version=[0-9]+\)|present-different|present-unexpected|dead\(version=[0-9]+\)|read-error\((metadata|kv-get)\)|seeded\(v1(, response-lost)?\)|put-rejected\(not-written\)|cas-rejected(\(own-values\))?|unconfirmed|race|readback-unread|readback\((keys|hash|version)\))`
  - R: `\Ar1gx=(iac=(absent|present\(keys=token, version=[0-9]+\)) alerting=(absent|present\(keys=discord_webhook_url, version=[0-9]+\))|STOP iac=<칸 R> alerting=<칸 R>|(WAIT|FAIL|STOP) \S+)\z`
  - W: `\Aw1gx=(PASS iac=(seeded\(v1(, response-lost)?\)|present-same\(version=[0-9]+\)) alerting=(seeded\(v1(, response-lost)?\)|present-same\(version=[0-9]+\)) readback=match|SKIP iac=present-same\(version=[0-9]+\) alerting=present-same\(version=[0-9]+\)|(STOP|FAIL) iac=<칸 W> alerting=<칸 W>|(WAIT|FAIL|STOP) \S+)\z`
- 접두 `r1gx=` · `w1gx=`는 T080(`r1=` · `w1=`) · T098(`r1gc=` · `w1gc=`) 블록과 헷갈리지 않게 따로 잡았다. `INFO` · `OK` · `JUDGE` · `SAME` · `DIFF` · `PLAN` 줄은 끝 줄이 아니다. 끝 줄은 늘 마지막 출력 줄이다(`finally`의 마지막 문장) — 그 바로 위 줄은 창 종료 체크리스트(다음 안내)다. Ctrl+C로 끊으면 `finally`의 출력이 보이지 않을 수 있다(정리는 그래도 돈다).

## 4. 블록마다 끝 줄 전부(코드 글자 그대로 — `<…>` = 블록이 채우는 값)

### 4.1 R(`r1-gx-kv-judge.ps1`)

- 정상(두 경로 꼴 — 칸마다 `absent` 또는 `present(…)`): `r1gx=iac=absent alerting=absent` · `r1gx=iac=present(keys=token, version=<n>) alerting=absent` · `r1gx=iac=absent alerting=present(keys=discord_webhook_url, version=<n>)` · `r1gx=iac=present(keys=token, version=<n>) alerting=present(keys=discord_webhook_url, version=<m>)`
- 판정 STOP(두 경로 꼴 — 한 칸 이상이 STOP 칸 · 다른 칸은 그 경로의 판정): `r1gx=STOP iac=<칸 R> alerting=<칸 R>` — STOP 칸 = `dead(version=<n>)`(현재 판 삭제 예약 · 파기 · `current_version` 0 · 현재 판 항목 없음) · `present-unexpected`(키 모자람 이름 · 여분 수만) · `read-error(metadata)` · `read-error(kv-get)`(재시도 없음)
- 창 · 전제(아무것도 묻지 않았다): `r1gx=STOP pwsh-version` · `r1gx=STOP module-logging` · `r1gx=STOP args(<n>)` · `r1gx=STOP clipboard-history-on` · `r1gx=STOP clipboard-sync-on` · `r1gx=STOP clipboard-unreadable`
- Vault: `r1gx=STOP vault-token-file` · `r1gx=STOP vault-env` · `r1gx=STOP vault-cli-missing` · `r1gx=STOP vault-cli-not-application` · `r1gx=WAIT vault-unreachable` · `r1gx=STOP vault-uninitialized` · `r1gx=STOP vault-sealed` · `r1gx=STOP vault-status` · `r1gx=STOP vault-identity` · `r1gx=STOP input-empty(root-token)` · `r1gx=STOP token-form` · `r1gx=STOP token-lookup` · `r1gx=STOP token-not-root`
- deny 확인(경로를 읽지 않았다): `r1gx=STOP deny-missing` · `r1gx=STOP read-error(policy)`
- 예상 밖: `r1gx=STOP error(<단계>)` — 단계 = `start` · `module-logging` · `args` · `clipboard` · `vault` · `root-token` · `deny` · `judge`
- 다음(끝 줄 바로 위 창 종료 체크리스트가 끝 줄 갈래로 낸다): 정상 → 「다음 = 끝 줄에 따라(① W 전이면 블록 W를 새 창 D에서 · ③ W 뒤면 W · R 끝 줄을 컨트롤러에게 — 런북 「apply 조건」)」 / 그 밖 → 「다음 = 바로 위 STOP · WAIT 안내와 런북 §4 T099 실패 표(블록 W로 가지 않는다)」. R은 값 · 해시를 보지 않는다 — present 칸이 비밀번호 관리자 값과 같은지는 W(대조 — 쓰기 0)가 본다.
- apply 조건(런북 §4 T099): W 끝 줄 `PASS …` 또는 `SKIP …` + R 끝 줄 `r1gx=iac=present(keys=token, version=<n>) alerting=present(keys=discord_webhook_url, version=<m>)`(같은 판).

### 4.2 W(`w1-gx-kv-seed.ps1`)

- 정상: `w1gx=PASS iac=<칸> alerting=<칸> readback=match` — 칸 = `seeded(v1)` · `seeded(v1, response-lost)`(응답 유실 뒤 되읽기로 이 실행의 값임을 확인) · `present-same(version=<n>)`(이미 같은 값 — 그 경로 쓰기 0)이고 `seeded` 칸이 하나 이상. 예: `w1gx=PASS iac=seeded(v1) alerting=seeded(v1) readback=match` · `w1gx=PASS iac=present-same(version=1) alerting=seeded(v1) readback=match`(부분 재실행) / `w1gx=SKIP iac=present-same(version=<n>) alerting=present-same(version=<m>)`(쓰기 0 · `seed` 정지점 없음)
- 창 · 전제(vault 호출 0 · 아무것도 묻지 않았다): `w1gx=STOP pwsh-version` · `w1gx=STOP module-logging` · `w1gx=STOP args(<n>)` · `w1gx=STOP clipboard-history-on` · `w1gx=STOP clipboard-sync-on` · `w1gx=STOP clipboard-unreadable` · `w1gx=STOP vault-token-file` · `w1gx=STOP vault-env` · `w1gx=STOP vault-cli-missing` · `w1gx=STOP vault-cli-not-application`
- Vault 도달 · 신원 · root 토큰(값은 묻지 않았다 · 쓰기 0): `w1gx=WAIT vault-unreachable` · `w1gx=STOP vault-uninitialized` · `w1gx=STOP vault-sealed` · `w1gx=STOP vault-status` · `w1gx=STOP vault-identity` · `w1gx=STOP input-empty(root-token)` · `w1gx=STOP token-form` · `w1gx=STOP token-lookup` · `w1gx=STOP token-not-root`
- deny 확인(값 프롬프트 0 · 경로를 읽지 않았다 · 쓰기 0): `w1gx=STOP deny-missing` · `w1gx=STOP read-error(policy)`
- 경로 판정(값 프롬프트 0 · 쓰기 0 — 두 경로 꼴): `w1gx=STOP iac=<칸> alerting=<칸>` — STOP 칸 = `dead(version=<n>)` · `present-unexpected` · `read-error(metadata)` · `read-error(kv-get)` · 다른 칸 = `absent` · `present(keys=<키>, version=<n>)`(대조 전) 또는 다른 STOP 칸
- 값(그 칸에서 멈춤 · 쓰기 0 — `<키>` ∈ `token` · `discord_webhook_url`): `w1gx=STOP input-empty(<키>)` · `w1gx=STOP vault-token-pasted(<키>)` · `w1gx=STOP access-policy-token(<키>)` · `w1gx=STOP charset(<키>)` · `w1gx=STOP duplicate(token,discord_webhook_url)` · `w1gx=STOP shape(<키>)`
- 대조(쓰기 0 · 두 경로 꼴): `w1gx=STOP iac=<칸> alerting=<칸>` — 한 칸 이상이 `present-different` · 다른 칸 = `absent` · `present-same(version=<n>)` · `present-different`
- 쓰기: `w1gx=STOP aborted(seed)`(쓰기 0) · 두 경로 꼴 `w1gx=STOP iac=<칸> alerting=<칸>`(쓰기 칸 = `cas-rejected` · `cas-rejected(own-values)` · `unconfirmed` · `race` · `readback-unread` · `readback(keys)` · `readback(hash)` · `readback(version)` — 다른 칸 = `seeded(…)` · `present-same(…)` · `absent`(쓰지 않음)) · `w1gx=FAIL iac=<칸> alerting=<칸>`(칸 하나가 `put-rejected(not-written)` · 다른 칸 = `absent` · `seeded(…)` · `present-same(…)`)
- 예상 밖: `w1gx=STOP error(<단계>)` — 단계 = `start` · `module-logging` · `args` · `clipboard` · `vault`(로컬 전제 · 도달 · 신원) · `root-token` · `deny` · `judge` · `values` · `compare` · `seed` · `put` · `readback`
- 다음(끝 줄 바로 위 창 종료 체크리스트): `PASS` · `SKIP` → 「다음 = 블록 R 을 새 창 D 에서(③ — W · R 끝 줄을 함께 컨트롤러에게 · 런북 「apply 조건」)」 / 그 밖 → 「다음 = 바로 위 STOP · FAIL · WAIT 안내와 런북 §4 T099 실패 표(그 표가 R · W 재실행을 정한다)」. `cas-rejected(own-values)`의 STOP 안내는 「이 W 를 새 창 D 에서 다시 돌린다(이 경로 = present-same(version=1) · 남은 absent 경로 = 시드)」다.
- 쓰지 않는 것: `kv patch` · `kv delete` · `kv metadata delete` · `kv destroy` · `kv rollback` · `kv list`(하네스 모의가 보면 위반) · 정책 쓰기 · 다시 쓰기(블록 재시도 0 · `put` 한 요청은 `VAULT_MAX_RETRIES=0`이라 vault CLI 재전송도 0 — 하네스가 호출마다 본다) · 옆 경로 `kv/platform/grafana-cloud`(argv 경로 단언).

## 5. 클립보드 규칙

- T098 README §5와 같다(`$clipCheck` = T080 R 바이트 사본 · 첫 보안 입력 · Vault 호출보다 먼저 · 정책 키가 이긴다 · 동기화 값 없음 = `INFO clipboard-sync=unverified(…)` · 판독 불가 = `STOP clipboard-unreadable` · 보안 입력마다 바로 다음 동작 = `Set-Clipboard -Value $null` · `finally`에서 한 번 더).
- W의 STOP 안내 한 줄 더(`clipboard-*-on`): 「이미 Grafana 값(서비스 계정 토큰 · Discord webhook URL)을 비밀번호 관리자에서 복사했다면 Win+V 기록 「모두 지우기」 · 동기화가 켜져 있었다면 그 값도 노출 가능 — 사용자에게 보고한다(회전 = secret-rotation.md)」.
- 보안 입력: R = root 토큰 · W = root 토큰 + 값 둘. 한 칸을 붙여 넣으면 클립보드가 비므로 같은 값을 두 칸에 잘못 붙여 넣으면 두 번째는 빈 입력(`input-empty(discord_webhook_url)`)이 되거나 — 사람이 같은 값을 다시 복사했다면 — `duplicate(token,discord_webhook_url)`로 멈춘다.
- **창 닫기 · 프로세스 종료에는 `finally`가 돌지 않는다** — 블록을 창 닫기로 끝냈으면 새 창에서 `Set-Clipboard -Value $null`.

## 6. 하네스(`harness.ps1`)

### 사용

- `chcp.com 65001 >/dev/null; pwsh -NoProfile -File ./specs/003-platform-foundation/design/t099-blocks/harness.ps1 -Work <스크래치 디렉터리> [-Only '<사례 패턴,…>'] [-Show '<사례 패턴>'] [-Dir <블록 사본 디렉터리>] [-List]` — Git Bash에서는 `chcp.com 65001`이 없으면 한글 요약이 깨진다. PowerShell 창에서는 `pwsh -NoProfile -File .\specs\003-platform-foundation\design\t099-blocks\harness.ps1 -Work <스크래치>`.
- **늘 `-Work <스크래치>`를 준다** — 하네스는 파일을 지우지 않는다(사례 픽스처 · 함정 · 결과 파일이 `<Work>\run-<실행 ID>\` 아래에 남는다 — 전체 1회 ≈ 900 파일). 결과 파일에는 실행자 env 값이 없다(자식 env 허용 목록 · env 대조는 자식 메모리 · SELF-canary가 매 실행 확인) — 다 본 뒤 `-Work`를 지워도 된다. 같은 시각에 여럿을 돌리지 않는다(자식 프로세스가 많다).
- `-Only` = 쉼표로 나눈 와일드카드(사례 id · `-like`). 블록 묶음: R `ST-static-R,R-*,DN-R-*,CB-R-*,ML-R-*,PV-R-*,ERR-R*` · W `ST-static-W,W-*,DN-W-*,CB-W-*,ML-W-*,PV-W-*,ERR-W-*`(`W-*`는 값 단계 `W-V-*`를 포함한다) · 차례 `SC-*`. 정적 관문은 `-Only`와 무관하게 늘 계산한다(관문이 FAIL이면 그 블록의 런타임 사례를 돌리지 않는다). 반복 중에는 영향 받는 묶음만, 마감에 `-Only` 없이 한 번(종료 코드 0 = 전부 PASS · SELF-home 같음 · SELF-canary 0).
- **변이 시험**: 같은 꼴에 `-Mutate`(`-Only`는 변이 id 패턴) — 아래 「변이 시험」.
- 판정 = 끝 요약(`사례 PASS n / n` · `단언 PASS n / n`) + `SELF-home` 줄 + `SELF-canary` 줄 + 종료 코드. `FAIL <id>` 줄 아래 `↳`가 첫 실패 단언 셋이다.

### 격리 · 모의 · 가드

- **T098 하네스와 같은 꼴**(그 README §6 「격리 · 모의 · 가드」): 사례마다 자식 pwsh · 자식 env 허용 목록(시스템 이름 + 픽스처 홈 아래 `HOME` · `USERPROFILE` · `HOMEDRIVE` · `HOMEPATH` · `APPDATA` · `LOCALAPPDATA` · `TEMP` · `TMP` · `OneDrive*` + 함정 PATH · 없는 `KUBECONFIG` · `PSModulePath` · 텔레메트리 끔 + 사례 env만 — 모든 런타임 사례가 블록 전 · 뒤 env **이름**을 본다) · 표준 입력 = 닫힌 파이프 · 홈 격리 보고 · **SELF-home**(시작 · 끝 · 변이 모드에 실제 프로필 `.kube` 맨 위 항목 · `.cloudflared` 전부의 이름 · 수정 시각만) · **SELF-canary**(하네스 프로세스 env에만 `HX_T099_CANARY` 무작위 표지 → 끝에 이 실행 디렉터리(변이 모드는 `mut-<ID>`까지) 아래 모든 파일에서 UTF-8 · UTF-16LE 바이트로 찾는다) · 함수 가림(`vault` · `Read-Host` · `Set-Clipboard` · `Set-PSDebug` · `Start-Sleep` · 레지스트리 · 모듈 · `Get-Command` · `Test-Path` · `Get-Content` · `Remove-Item` · 쓰기 · 프로세스 · 네트워크 · 전사 명령 = 위반) · 실물 차단(함정 `.cmd`) · 노출 바늘(전체 · base64 · SHA-256 hex · 8자 조각 — 면 열하나 · env 두 면은 자식 메모리 대조).
- **T099에서 더한 것**:
  - 모의 kv의 경로 둘 · **경로별 결함 손잡이**(`F['<손잡이>@iac']` · `F['<손잡이>@alerting']` — 없으면 `F['<손잡이>']`: `metaErr` · `metaErrAfter` · `metaGarbage` · `getErr` · `getShape` · `put`(`fail` · `cas` · `casPhantom` · `raceSilent` · `lost` · `commitCas` · `retryLost` · `weird`) · `tamper`(`rbfail` · `rbnodata` · `rbver` · `extraKey` · `value`)) · 경합 · 변조 값도 경로별 · 「put 뒤」는 경로마다 센다.
  - **정책 되읽기 모의**: `vault read -format=json sys/policies/acl/eso-platform`만 받는다(그 밖 인자 = 위반) → 응답 `data.name` · `data.policy`(실물 `sys/policies/acl/:name`의 꼴) · `policyMode` = `ok` · `absent`(`No value found at …` · exit 2) · `err`(403) · `garbage` · `notString`(`data.policy` = 객체). 기본 정책 글자 = `infra/vault/policies.tf` `eso-platform` heredoc **원문**을 `<<-EOT`처럼 공통 들여쓰기를 걷은 글자(+ 끝 줄바꿈 · 리뷰 보정: 주석 줄을 지우지 않는다 — tofu가 Vault로 보내는 글자다. 지우면 heredoc 안 주석 줄에서 나는 라이브 STOP을 하네스가 못 본다) — 변형은 `DN` 묶음(`$DN_TEXT` · 꼴 밖 여덟 = `$DN_FORM` — 하네스가 시작할 때 변형마다 꼴 밖 줄 수를 `$RULE_FORM`으로 다시 세고, `escape`가 실제 역슬래시 + `u002d`인지 본다).
  - **webhook 바늘**: URL은 id · 토큰 부분 · 토큰 8자 조각(호스트 `discord.com`은 공개 상수라 바늘이 아니다). 가짜 값은 실행 중에 만든다(`'gl' + 'sa_'` · `'https://discord' + '.com/api/webhooks/'`를 붙여 — 파일에 토큰 꼴 리터럴 0).
  - LIST 모의 = 위반(이 쌍은 경로마다 metadata get — LIST 0).

### 공통 사후 조건(모든 런타임 사례)

T098 README §6과 같은 것(자식 정상 종료 · 가드 · 홈 격리 · env 이름 ⊆ 허용 목록 ∪ 사례 env · 끝 줄 정확 · 예외 0(ERR 사례는 모의가 던진 예외 1) · Want · NotWant · 노출 0(면 열하나) · 화면 제어 문자 0 · 화면 오류 레코드 0 · `$Error`에 블록이 남긴 기록 0 · 첫 동작 = `Set-PSDebug -Off` · 모듈 로깅 확인이 값이 오가는 첫 동작보다 먼저 · 보안 입력 바로 다음 동작 = 클립보드 비움 · 클립보드 점검이 첫 보안 입력 · Vault보다 먼저 · 위반 0 · 함정 표식 0 · 성공 스트림 0 · `Set-Clipboard`는 빈 값만 · 입력마다 대본 값 · 값 · 토큰 = `-AsSecureString` · 단어 = `-MaskInput` · 남은 입력 수 정확 · 블록이 만든 `VAULT_*` 없음 · vault 호출마다 `VAULT_MAX_RETRIES` = `kv put`이면 `0` · 그 밖이면 없음 · `INFO vault CLI` 줄 · `vault status`가 root 토큰 프롬프트보다 먼저) **+ T099**: 끝 줄 문법 = §3 정규식 + 판정 낱말과 칸의 짝(`Grammar-Ok`) · **끝 줄 바로 위 줄 = 창 종료 체크리스트 · 끝 줄 갈래에 맞는 「다음」** · **deny 확인(정책 되읽기)이 첫 경로 판정(kv metadata get) · 첫 값 입력보다 먼저** · **첫 값 입력 → `seed` 정지점(없으면 끝) 사이 Vault 호출 0** · **vault argv의 `kv/` · `sys/` 경로 = 두 경로 · 정책 경로만**(옆 경로 `kv/platform/grafana-cloud` 0) · (지정 시 `-NoValues`) 값 프롬프트 0 · 보안 입력 ≤ 1.

### 정적 관문 · 구조(`ST-static-<블록>` — 블록마다 런타임 사례보다 먼저)

T098 README §6과 같은 판정(파일 바이트 · 첫 줄 · 빈 줄 0 · 파서 오류 0(관문) · 최상위 한 문 · 명령 허용 목록(관문) · 정적 .NET 호출 허용 목록 · 금지 형(관문) · `$Host` 한 꼴(관문) · 파일 리다이렉트 `$null`만(관문) · `function` · `trap` · `throw` · `exit` 0(관문) · 첫 문장 · 세션 고정 · try 1 + finally · catch 0 · finally 출력 규칙 · finally 첫 문장들 · 마지막 = `Write-Host $end` · `Read-Host` 수(R 1 · W 2) · 정지점 헬퍼 안 · 입력 버퍼 비움 · `-AsSecureString` · `-MaskInput` · 모듈 로깅 4키 가드 문장 · `MOCK` · 비밀처럼 보이는 상수 · `hvs.` · `glc_` · `glsa_` 뒤 영숫자 · `Start-Transcript` · `$env:KUBECONFIG` 0 · `$env:` 대입 = `VAULT_ADDR` · `VAULT_TOKEN`만(W는 + `VAULT_MAX_RETRIES`) · `$global:` 대입 = `LASTEXITCODE`만 · pwsh 7.5 관문 문장 정확 · 모듈 로깅 문장 뭉치) **+ T099**: vault 호출 꼴(R = `version` · `status -format=json` · `token lookup -format=json` · `kv metadata get` · `kv get -format=json` · `read -format=json $policyPath`(정확히 1곳 · 인자 셋) · W = 그 여섯 + `$json | vault kv put "-cas=0" $p -` 정확히 1곳 · LIST 0) · `discord.com/api/webhooks/<숫자>` 리터럴 0 · finally 끝 세 문장(오류 끝 줄 채우기 → 끝 줄 갈래 체크리스트 if/else → `Write-Host $end`) · 계약 상수 한 곳씩(`$denyLines` = policies.tf 두 줄) · 바이트 사본(T080 R · W · T098 W `$readData`) · `$denyState` 1곳 · R = W(sha256) · **리뷰 보정**: `$denyState`의 줄 꼴 정규식 = 하네스 계약 `$RULE_FORM`(`-cnotmatch` · 글자 그대로 — 관문 아닌 단언 · 뜻이 같은 글자 바꿈도 잡는다) · 정책 글자(policies.tf `eso-platform` heredoc 원문 — 주석 줄 포함) 모든 줄 = 한 줄 규칙 꼴(라이브 deny 확인이 통과할 꼴) · (W) `$shape` = `[ordered]` · 키 = `token` · `discord_webhook_url`(입력 차례) · 정규식 둘 = 하네스 계약표 `$RE`(관문 아닌 단언) · (R) 값 입력 0 · JSON 쓰기 0.

### 사례 묶음

`-List` = **244**(정적 3 · 런타임 241 — 모두 자식 프로세스 · 리뷰 보정으로 DN 16 더함). 「묶음」은 하네스 끝 요약의 「묶음별」 이름이다.

| 묶음 | 사례 id | 수 | 무엇 |
|---|---|---|---|
| ST | `ST-static-R` · `ST-static-W` · `ST-detector` | 3 | 정적 관문 · 구조 · 바이트 사본 · policies.tf deny 대조 · 줄 꼴 = `$RULE_FORM` · 정책 글자 꼴 · 노출 검출기 자기 확인(양성 10 · 음성 1) |
| CB | `CB-<R\|W>-<갈래>` | 14 | 클립보드 점검 일곱 갈래 × 둘 — STOP 갈래는 입력 · Vault 0 · W는 Grafana 값 안내 줄 |
| ML | `ML-<R\|W>-<갈래>` | 12 | 모듈 로깅 여섯 갈래 × 둘 — 클립보드 · vault 해석 · 입력 0 |
| PV | `PV-<R\|W>-<갈래>` | 42 | 창 전제 일곱 · Vault 도달 · 신원 여덟(root 토큰 · 정책 · kv 0) · root 토큰 여섯(`empty` · `form` · `sa-at-root` · `hook-at-root` · `lookup` · `notroot` — 정책 · kv 0 · 값 프롬프트 0) × 둘 |
| DN | `DN-<R\|W>-<갈래>` | 48 | deny 확인 스물넷 × 둘 — STOP 스물둘(`none` · `data-only` · `meta-only` · `cap-read` · `path-noslash` · `override-exact` · `override-glob` · `dup` · `multiline` · `json` · `absent` → `deny-missing` / `err` · `garbage` · `notstring` → `read-error(policy)` / **리뷰 보정 — 한 줄 규칙 꼴 밖 여덟** `blockcomment`(deny 두 줄을 `/*` · `*/` 줄로 감쌈) · `escape`(정확 경로 read 줄의 `-`를 역슬래시-u002d로) · `hash-lead`(맨 앞 `#` 주석 줄) · `hash-tail`(deny 줄 끝 `#` 주석) · `interp`(`${`를 여는 줄 · `}`로 닫는 줄이 deny 두 줄을 삼킴) · `template`(`{{identity.entity.metadata.zone}}` 경로) · `inline-head`(규칙 줄 머리 `/*` · `*/` — 꼴 앞 앵커) · `inline-tail`(규칙 줄 꼬리 `/*` · `*/` — 꼴 뒤 앵커) → `deny-missing`(이유 「한 줄 규칙 꼴이 아닌 줄 n개」 — n까지 단언) — 정책 되읽기 1 · 경로 판정 0 · **값 프롬프트 0**(프롬프트 = root 토큰 하나)) · 진행 둘(`ws` — CRLF · TAB · 겹친 공백 · 들여쓰기 · 앞뒤 빈 줄 / `order` — 줄 차례) |
| R | `R-01` – `R-18` | 18 | 두 경로 absent · iac present · 둘 present(v1 · v3) · dead 셋(삭제 예약 · 파기 · v0 — 다른 경로도 판정) · 키 여분 · 키 이름 다름 · metadata 403 · kv get 403 · data 꼴 · metadata 꼴 · 재시도 · 제어열 · 미리 있는 `VAULT_ADDR` · 둘 다 STOP · 옆 경로 present(호출 0 · 그대로) · 값이 문자열 아님(R은 키 이름만 — present) |
| W | `W-01` – `W-35` | 35 | PASS(둘 seeded · put 둘 · stdin · `-cas=0` · 보낸 키 하나 · kv = 입력) · 부분 재실행 둘(iac same + alerting seed · 그 반대) · SKIP · present-different 둘 · present-unexpected 둘(값 프롬프트 0) · dead 셋(값 프롬프트 0) · `aborted(seed)` · CAS 넷(`W-12` 다른 기록자 · `W-13` 이 실행의 값 · `W-14` 재판정 absent · `W-15` 재판정 실패) · `put-rejected` 둘(iac · iac 쓴 뒤 alerting) · 응답 유실 PASS 둘(`W-18` 실물 CLI 모형 — 재전송 0) · race · unconfirmed 둘 · 되읽기 다섯 · 판정 읽기 오류 둘 · 앞뒤 공백 · finally 차례 + put마다 `VAULT_MAX_RETRIES` 바로 제거 · 옆 경로 그대로 · 정책에 다른 줄이 더 있어도 진행 |
| WV | `W-V-*` | 39 | 값 단계 — 빈 입력 둘 · `hvs.` 둘 · `glc_` 둘 · charset 다섯(공백 · TAB · 전각 · BOM · 1025자) · token 꼴 열(접두 없음 · `GLSA_` · 대문자 16진 · 31 · 33자 · 검사 합 없음 · 앞 · 뒤 군글자 · 16진 밖 · 구분 `-`) · webhook 꼴 열다섯(http · discordapp · ptb · canary · v10 · 쿼리 · 끝 `/` · `/slack` · id 16 · 21자리 · 토큰 59 · 81자 · 토큰에 `.` · `Discord.com` · 앞 군글자) · 칸 바꿔 붙이기 둘 · 같은 값(duplicate) 하나 — 모두 그 칸에서 멈춤 · 첫 값 입력 뒤 Vault 0 · 쓰기 0 |
| SC | `SC-01-1` – `SC-07-4` | 28 | 실행 차례(같은 모의 kv를 이어 쓴다) — 정상(R → W PASS → R → W SKIP) · 꼴 STOP(쓰기 0) · 다른 값으로 다시(STOP present-different) · **부분 재실행**(W FAIL alerting → R iac만 → W PASS iac same + alerting seed → R) · CAS own-values → W 다시 PASS · **deny 먼저**(R deny-missing → R → W → R) · CAS 다른 기록자 → W 다시 = present-different |
| ERR | `ERR-R` · `ERR-R-deny` · `ERR-W-status` · `ERR-W-deny` · `ERR-W-put` | 5 | 모의가 던진 예상 밖 예외 → catch 없이 `finally`가 `STOP error(<단계>)`를 끝 줄로 낸 뒤 예외 1 · 예외 글자에 값 0 |

### 결과

- 시험 먼저(빨강 — 첫 빌드 2026-12-16): ① 블록 파일이 없을 때 전체 1회 = **사례 1/228**(`ST-detector`만 — 정적 관문 「블록 파일 존재」 FAIL → 런타임 사례 0 실행 · 2.9 s · 실행 ID c95ca48ead3a) ② 스크래치 사본의 빈 블록(`& { Write-Host '<접두>STOP stub' }`)으로 전체 1회 = **사례 1/228**(`ST-detector`만 — 런타임 225가 자식에서 돌아 끝 줄 · 다음 안내 · deny 확인 · 차례 단언으로 빨강) · 단언 7,602/8,900 · 317.1 s · 실행 ID 5fddcb8e18f2 · SELF-home 같음 · SELF-canary 0(파일 907).
- 초록으로 가는 동안 고친 것:
  - 조립: 잘라 붙이기 스크립트의 끝 줄 접두 치환 구분자(`=>`)가 `r1gc=`의 `=`과 겹쳐 `r1gx==STOP …`이 들어갔다 → `ST-static-R` · `ST-static-W`가 빨강(pwsh 7.5 관문 문장 · 모듈 로깅 문장 뭉치) → 구분자를 `->`로 고쳐 다시 조립(블록 손글자 수정 0).
  - 하네스: `notString` 모의가 한 원소 배열을 돌려 PowerShell 출력이 문자열로 펼쳤다(`DN-R-notstring`이 `deny-missing` — R 묶음 70/71) → 모의를 JSON 객체로(블록 수정 0).
  - 그 밖은 처음 조립한 블록 글자 그대로 초록 — W 묶음 128/128(258.6 s) · SC 28/28(63 s).
- 처음 판 전체 1회(2026-12-16 · 실행 ID b0ed391abc51): 사례 228/228 · 단언 9,801/9,801 · 401 s · exit 0 · SELF-home 같음 · SELF-canary 0(파일 907).
- **리뷰 보정(2026-12-16 · deny 확인 줄 꼴) — 시험 먼저**: 하네스에 꼴 밖 변형 여덟(`DN` × R · W = 16 사례)과 정적 단언 둘(`$RULE_FORM` 글자 · 정책 글자 꼴)을 먼저 더했다. 그 하네스로 보정 전 블록을 돌렸다(`-Only 'ST-static-R,ST-static-W,DN-*'`): **사례 32/50 · 단언 2,148/2,215 · 85.3 s · exit 1 · 실행 ID a417cf32d5d8**. 빨강 18 = DN 16 + ST 2(`$RULE_FORM` 단언 — 정책 글자 꼴 단언은 초록: policies.tf 원문 여섯 줄이 모두 꼴 안).
  - DN 빨강 16 가운데 14(일곱 갈래 × 둘): 보정 전 블록이 `ok`로 받았다. R은 `r1gx=iac=absent alerting=absent`, W는 값을 묻고 써서 `w1gx=PASS iac=seeded(v1) alerting=seeded(v1) readback=match`였다(리뷰 재현과 같다).
  - `hash-tail` 둘: 이미 `deny-missing`이었고, 이유 글자(「한 줄 규칙 꼴이 아닌 줄 1개」) 단언만 빨강이었다.
- 보정(블록 R · W `$denyState`에 `$nForm` 한 줄 + 판정 · 이유 글자 · 주석 — R = W 같은 글자) 뒤: 같은 묶음 + `W-35` · `ERR-R-deny` · `ERR-W-deny` · `R-01` · `W-01` = **55/55**(단언 2,414/2,414 · 92.4 s · 실행 ID 6c21e6e06855) · `SC-06` **4/4**(513e4bd3bf4a) · 새 변이 일곱만 = **KILLED 7/7**(52.8 s · 실행 ID 008f300a029b).
- **전체 1회**(마감 · 리뷰 보정 뒤 · 이 디렉터리의 블록 · `-Work` 스크래치 · `-Only` 없음 · 실행 ID 602632c58b79): **사례 244/244 · 단언 10,517/10,517 · 400.1 s · exit 0** · SELF-home 전후 같음(항목 6) · **SELF-canary 0(파일 971)** · 돌기 전 · 뒤 블록 둘 · 하네스 sha256 같음(R `45e92a21` · W `657737f5` · 하네스 `29e46c2b`).
- 묶음별: ST 3 · CB 14 · ML 12 · PV 42 · DN 48 · R 18 · W 35 · WV 39 · SC 28 · ERR 5 — 모두 초록.

### 변이 시험(스크래치 사본에 한 줄씩 — 하네스가 실제로 잡는지)

- **방법**(T098 그대로): `-Mutate`가 블록 둘을 `<Work>\mut-<실행 ID>\<변이 id>\`에 복사하고 대상 블록의 **한 줄만** 바꾼다(찾는 글자가 정확히 한 줄에만 있어야 하고 · 바꾼 뒤 원본과 다른 줄 수 = 1 — 아니면 INVALID). 그 사본으로 이 하네스를 다시 부른다(`-Dir <사본> -Only <그 변이를 잡아야 하는 사례>`). KILLED = 하네스 exit ≠ 0 · 요약이 있고 FAIL 사례가 있다. 변이 모드 전후 SELF-home · 끝에 SELF-canary(`run-<ID>` · `mut-<ID>` 전부)도 본다.
- **결과**(2026-12-16 리뷰 보정 뒤 · 실행 ID f53a706ab9fc · 이 디렉터리의 블록 · 하네스 — 위 전체 1회 602632c58b79와 같은 sha256): **변이 71 · KILLED 71 · SURVIVED 0 · INVALID 0** · 543.1 s · exit 0 · 변이 모드 전후 SELF-home 같음(항목 6) · SELF-canary 0(파일 870). 사본마다 한 줄 다름을 하네스가 확인했다(71/71). 리뷰 보정으로 일곱 행(`mW-deny-form` · `mW-deny-path-any` · `mW-deny-path-bs` · `mW-deny-form-A` · `mW-deny-form-z` · `mW-deny-form-static` · `mR-deny-form`)을 더했다. 처음 판 변이 실행(fb265aedebc4)은 64/64 · 532.7 s였다. 컨트롤러가 짚은 「가드마다」(deny 확인 · 꼴 정규식 — 대소문자 구분 `-cnotmatch` · 앵커 `\A` · `\z` · `glc_` · `hvs.` · CAS · 되읽기 · 신원 · `VAULT_MAX_RETRIES`)가 모두 표에 있다.

  | 변이 | 블록 | 바꾼 것(한 줄) | 잡은 사례 |
  |---|---|---|---|
  | `mW-deny-off` | W | deny 판정(`ok` 아니면 STOP) 끔 | `DN-W-none`(값 프롬프트가 나오고 쓴다) |
  | `mW-deny-err` | W | 정책 조회 오류 STOP 끔 | `DN-W-err`(→ `deny-missing`) |
  | `mW-deny-once` | W | data deny 줄 「정확히 한 번」 → 「한 번 이상」 | `DN-W-dup` |
  | `mW-deny-meta` | W | metadata deny 줄 확인 끔 | `DN-W-data-only` |
  | `mW-deny-other` | W | grafana-cloud를 덮는 그 밖 줄 수 = 0 고정 | `DN-W-override-exact` |
  | `mW-deny-norm` | W | 정규화에서 TAB 접기 뺌(`[ \t]+` → ` +`) | `DN-W-ws`(→ `deny-missing`) |
  | `mW-deny-form` | W | 줄 꼴 검사 끔(`$false -and` — 리뷰 보정 2026-12-16 · 리뷰가 짚은 변이) | `DN-W-blockcomment`(값 프롬프트가 나오고 쓴다) |
  | `mW-deny-path-any` | W | 경로 글자 허용 목록 → `[^"]+`(`Get-EsoPlatformAcl` 줄 문법 그대로) | `DN-W-escape` |
  | `mW-deny-path-bs` | W | 경로 글자 허용 목록 → `[^"\\]+`(리뷰가 제안한 최소 보정 — 역슬래시만 막는다) | `DN-W-interp` · `DN-W-template` |
  | `mW-deny-form-A` | W | 줄 꼴 정규식 `\A` 뺌 | `DN-W-inline-head` |
  | `mW-deny-form-z` | W | 줄 꼴 정규식 `\z` 뺌 | `DN-W-inline-tail` |
  | `mW-deny-form-static` | W | `\*?` → `\*{0,1}`(뜻은 같고 글자만 다름 — 런타임 사례로는 못 잡는 꼴) | `ST-static-W`(`$RULE_FORM` 단언) |
  | `mW-shape-ci` | W | 꼴 판정 `-cnotmatch` → `-notmatch`(대소문자 무시) | `W-V-tok-upper` |
  | `mW-shape-tok-A` | W | token 정규식 `\A` 뺌 | `W-V-tok-lead` |
  | `mW-shape-tok-z` | W | token 정규식 `\z` 뺌 | `W-V-tok-trail` |
  | `mW-shape-tok-len` | W | token 본문 `{32}` → `{31,33}` | `W-V-tok-short` · `W-V-tok-long` |
  | `mW-shape-hook-A` | W | webhook 정규식 `\A` 뺌 | `W-V-hook-lead` |
  | `mW-shape-hook-z` | W | webhook 정규식 `\z` 뺌 | `W-V-hook-slash` |
  | `mW-shape-hook-host` | W | 호스트에 `discordapp.com` 허용 | `W-V-hook-discordapp` |
  | `mW-shape-hook-ver` | W | `/api/v<n>/webhooks/` 허용 | `W-V-hook-v10` |
  | `mW-shape-hook-id` | W | id `{17,20}` → `{1,20}` | `W-V-hook-id16` |
  | `mW-shape-hook-len` | W | 토큰 `{60,80}` → `{60,}` | `W-V-hook-tok81` |
  | `mW-shape-static` | W | `[0-9a-f]{8}` → `[0-9a-f]{8,8}`(뜻은 같고 글자만 다름 — 런타임 사례로는 못 잡는 꼴) | `ST-static-W`(`$shape` = `$RE` 단언) |
  | `mW-glc` | W | `glc_` 점검 끔 | `W-V-glc-token`(→ `shape(token)`) |
  | `mW-hvs` | W | `hvs.` 점검 끔 | `W-V-hvs-token` |
  | `mW-charset` | W | 인쇄 가능 ASCII 점검 끔 | `W-V-charset-space` |
  | `mW-dup` | W | 두 값 같음 점검 끔 | `W-V-dup`(→ `shape(discord_webhook_url)`) |
  | `mW-empty` | W | 빈 입력 점검 끔 | `W-V-empty-token` |
  | `mW-identity` | W | `cluster_name` 점검 끔 | `PV-W-identity` |
  | `mW-judge-stop` | W | 경로 판정 STOP 뒤 멈춤 끔 | `W-09` |
  | `mW-present-keys` | W | present 키 셋 · 문자열 점검 끔 | `W-07` · `W-08` |
  | `mW-dead` | W | dead STOP 끔 | `W-09` |
  | `mW-compare` | W | 대조를 늘 「같음」으로 | `W-05` |
  | `mW-present-diff` | W | present-different STOP 끔 | `W-05` |
  | `mW-cas` | W | `"-cas=0"` → `"-cas=1"` | `W-01` |
  | `mW-argv` | W | 값을 stdin 대신 argv로 | `W-01`(노출 0: argv · 위반) |
  | `mW-print` | W | 칸 `OK` 줄에 값을 찍는다 | `W-01`(노출 0: 화면) |
  | `mW-clip-after-paste` | W | `$readSecret`의 붙인 직후 클립보드 비움 제거 | `W-01`(보안 입력 → 비움) |
  | `mW-tokclean` | W | `finally`의 `VAULT_TOKEN` 제거 끔 | `W-01`(env 남음) |
  | `mW-tokfile` | W | `~/.vault-token` 가드 끔 | `PV-W-tokfile` |
  | `mW-venv` | W | `VAULT_*` 가드 끔 | `PV-W-env` |
  | `mW-clipcheck` | W | 클립보드 점검 STOP 끔 | `CB-W-hist1` |
  | `mW-notroot` | W | root 정책 점검 끔 | `PV-W-notroot` |
  | `mW-rbkeys` | W | 되읽기 키 STOP 끔 | `W-24`(→ `readback(hash)`) |
  | `mW-rbhash` | W | 되읽기 해시 STOP 끔 | `W-25` |
  | `mW-rbver` | W | 되읽기 판 STOP 끔 | `W-23` |
  | `mW-cas-stop` | W | CAS 거부 + 재판정 live v1 아님 STOP 끔 | `W-14` · `W-15` |
  | `mW-cas-other` | W | CAS 거부 + 되읽기 어긋남(다른 기록자) STOP 끔 | `W-12` |
  | `mW-cas-own` | W | CAS 거부 + 이 실행의 값 STOP 끔 | `W-13` |
  | `mW-retries` | W | `$env:VAULT_MAX_RETRIES = '0'` 제거 | `W-01`(put 시점 없음) · `W-18`(모형 CLI가 다시 보내 CAS) |
  | `mW-retries-clean` | W | put 바로 뒤 `VAULT_MAX_RETRIES` 제거 줄 제거 | `W-01` |
  | `mW-envleak` | W | 값 단계 뒤 `$env:VAULT_ADDR`에 token을 넣고 vault를 한 번 부른 뒤 지운다 | `W-01`(자식 안 env 대조) |
  | `mW-race` | W | 응답 유실 뒤 race STOP 끔 | `W-19` |
  | `mW-order` | W | 값 입력과 꼴 판정 사이에 `vault status` 호출을 넣는다 | `W-01`(첫 값 입력 → seed 사이 Vault 0) |
  | `mW-args` | W | 남는 인자 가드 끔 | `PV-W-args` |
  | `mW-next` | W | `finally` 다음 안내를 늘 「블록 R」로 | `W-05`(STOP 갈래 안내) |
  | `mW-break` | W | `put-rejected` 뒤 멈추지 않고 되읽기 · 다음 경로로 | `W-16` |
  | `mW-verdict-fail` | W | FAIL 판정 낱말을 STOP으로 | `W-16` |
  | `mR-deny-off` | R | deny 판정 STOP 끔 | `DN-R-none` |
  | `mR-deny-norm` | R | 정규화에서 TAB 접기 뺌 | `DN-R-ws` |
  | `mR-deny-form` | R | 줄 꼴 검사 끔(리뷰 보정 2026-12-16) | `DN-R-blockcomment` |
  | `mR-identity` | R | `cluster_name` 점검 끔 | `PV-R-identity` |
  | `mR-destroyed` | R | `$state`의 파기 판정 끔(T080 사본 줄) | `R-05` |
  | `mR-keys` | R | 키 셋 점검 끔 | `R-07` |
  | `mR-print` | R | `$readKeys`가 kv get 원문을 찍는다(T080 사본 줄) | `R-02`(노출 0: 화면) |
  | `mR-tokclean` | R | `finally`의 `VAULT_TOKEN` 제거 끔 | `R-01` |
  | `mR-venv` | R | `VAULT_*` 가드 끔 | `PV-R-env` |
  | `mR-clipcheck` | R | 클립보드 점검 STOP 끔 | `CB-R-hist1` |
  | `mR-args` | R | 남는 인자 가드 끔 | `PV-R-args` |
  | `mR-continue` | R | 한 경로 dead 뒤 다른 경로 판정을 멈춘다(`continue` → `break`) | `R-04` |
  | `mR-stop-word` | R | 두 경로 꼴의 `STOP` 낱말 끔 | `R-04`(끝 줄 · 문법 짝) |

## 7. 라이브에서만 확인되는 것(하네스가 증명하지 못한다)

| 무엇 | 블록 · 갈래 | 하네스 모형 · 기본 가정 | 라이브에서 어긋나면 |
|---|---|---|---|
| **정책 되읽기 꼴** — `vault read -format=json sys/policies/acl/eso-platform`의 `data.policy`(문자열) · 정책이 없을 때 `No value found at sys/policies/acl/eso-platform` + exit 2 | R · W deny 확인 | Vault `sys/policies/acl/:name` 읽기 응답(`data.name` · `data.policy`)과 vault CLI `read -format=json`의 비밀 꼴(T098 라이브가 확인한 `token lookup` · `kv get` · `kv metadata get`과 같은 봉투)을 흉내 낸다 — 이 빌드에서 소스로 다시 읽지 않았다 | 판독 실패 = `STOP read-error(policy)`(경로 · 값 0) → 출력 꼴 재확인 · 블록 보정(시험 먼저) |
| **실물 Vault가 돌려주는 정책 글자** — `infra/vault` provider가 `vault_policy`로 보낸 heredoc(`<<-EOT` — 들여쓰기를 걷은 한 줄 꼴 여섯 줄)을 Vault가 그대로(`policy.Raw`) 돌려주는지 | R · W deny 확인 | 하네스 기본 정책 글자 = policies.tf heredoc **원문**(주석 줄 포함 — 지금 0)을 `<<-EOT`처럼 걷은 글자 · 정규화(§1)는 줄 끝 · 들여쓰기 · 공백 · TAB 차이를 덮는다 · 줄 꼴(§1 판정 1 — 리뷰 보정)은 모든 줄이 한 줄 규칙 꼴일 때만 통과한다(정적 단언이 policies.tf 원문 여섯 줄을 본다) | provider · Vault가 글자를 다른 꼴(여러 줄 HCL · JSON · 주석 줄 등)로 바꿔 돌려주면 `STOP deny-missing`(이유 「한 줄 규칙 꼴이 아닌 줄 n개」 · fail-closed · 값 0) — 운영자가 `vault policy read eso-platform` 출력(정책 글자 — 비밀 아님)을 사람 눈으로 보고 컨트롤러에게 → 정규화 · 판정 보정(시험 먼저) |
| **deny 확인의 범위** — ESO 토큰(역할 `eso-platform` — `infra/vault/roles.tf` `token_policies = [each.key]` · `token_no_default_policy` 없음)에는 `eso-platform`과 내장 `default` 정책이 함께 붙는다 | R · W deny 확인 | 블록 · 하네스는 `eso-platform` 정책 글자만 본다(컨트롤러 결정 범위) | Vault는 토큰의 정책들을 ACL 하나로 합치고, 다른 패턴끼리는 우선순위가 가장 높은 것 하나만 쓴다(정확 경로가 glob을 이긴다). 그래서 실물 `default`에 `kv/data/platform/grafana-cloud/…` 정확 경로 read 줄이 있으면 이 확인은 그것을 못 잡는다. 저장소는 `default`를 관리하지 않는다. 블록이 `default`도 같은 꼴로 볼지, 운영자 확인(`vault policy read default` — 정책 글자 · 비밀 아님)을 런북에 더할지는 열린 질문이다(컨트롤러 — 리뷰 보정 2026-12-16에 발견 · 이번 보정 범위 밖) |
| **서비스 계정 토큰의 실제 꼴** — `glsa_` + 영숫자 32 + `_` + 소문자 16진 8 | W `token` 칸 | Grafana 소스(`satokengen.go`)를 읽지 못했다(HTTP 404 — 2026-12-16) · 컨트롤러 기본 꼴 그대로 · 가짜 값은 그 꼴 | 실제 값이 다르면 `STOP shape(token)`(쓰기 0) — 값을 보이지 말고 끝 줄만 보고 → 사용자 · 블록 꼴 보정(시험 먼저) |
| **Discord webhook URL의 실제 꼴** — 호스트 `discord.com` · 경로 `/api/webhooks/<id>/<token>`(판 없음) · id 17–20자리 · 토큰 `[A-Za-z0-9_-]{60,80}` | W `discord_webhook_url` 칸 | 문서가 정한 것은 경로 꼴 · snowflake 64비트뿐 — 토큰 글자 셋 · 길이는 문서에 없다(문서 예시 하나는 16진 100자) · 컨트롤러 기본 꼴 그대로 | 비밀번호 관리자 값(디스코드 「웹후크 URL 복사」)이 다른 꼴이면 `STOP shape(discord_webhook_url)`(쓰기 0) — 호스트 · 판 · 쿼리 문제면 운영자가 항목을 고친다 · 토큰 길이 · 글자 문제면 끝 줄만 보고 → 블록 꼴 보정(시험 먼저) |
| 실물 vault CLI 판 · 출력 꼴(`status` · `token lookup` · `kv metadata get` · `kv get` · `put` JSON stdin) · `vault` 첫 해석 = `Application` | R · W 전부 | T098 라이브(2026-12-16 · CLI 2.1.0 · 서버 2.0.4)가 확인한 꼴 그대로 — 그 줄들을 잘라 붙였다 | T098 README §7과 같다 |
| Vault 2.0.4의 CAS 거부 문구 · vault CLI가 `VAULT_MAX_RETRIES=0`을 따르는지 | W `put` | 모의 문구 · `retryLost` 모형(T098과 같다 — T098 라이브는 put이 정상 완료돼 CAS 갈래를 타지 않았다) | 문구가 다르면 CAS 아님 갈래(재판정 · 되읽기는 늘 한다 — 덮어쓰기 0) · 재전송이 일어나면 `cas-rejected(own-values)` → W 재실행 → `present-same(version=1)` |
| Windows 클립보드 · 운영자 콘솔의 보안 입력 · pwsh 7.5 · 모듈 로깅 · 남는 인자 | R · W | T098 README §7과 같다 | 같다 |
| 첫 apply 뒤 provider의 실제 읽기 — ephemeral `vault_kv_secret_v2.grafana_iac` · data `vault_kv_secret_v2.alerting`이 이 키 이름으로 값을 받는지 · contact point 시험 알림 | 블록 밖(infra/grafana README 「첫 apply 뒤 시험 알림」) | — | plan 오류면 블록 R로 kv 상태부터 본다(런북 §4 T099 실패 표) · 시험 알림 미도착이면 다시 apply하지 않고 보고 |

**라이브 결과**: 아직 없다(이 쌍은 빌드만 — 라이브 실행 0). 실행 뒤 끝 줄 · 시각은 런북 bootstrap.md §4 T099 「기록 칸」에 적고, 이 표에서 확인된 항목을 여기에 적는다.
