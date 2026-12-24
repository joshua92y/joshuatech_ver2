# T092 설계: BFF Route Handler 7 · `src/lib/gateway.ts` · 어댑터 → T089 `gateway.test.ts` 331 passed(T092 몫 325 = 331 − T091 몫 6) · `vitest run src/` 353 · T087 로컬 h-8 PASS

- **상태**
  - **확정(2026-12-01) = r1 본문 + 확정 보정(사용자 결정 U-3 (A) · 컨트롤러 판정 F-1–F-20 · CP-S 결과 — 부록 B) + 확정 검증 처리(2026-12-02 — 판정 G-1–G-19 · H-1–H-12 — 부록 C).** r1은 r0에 비판 A · B의 지적 30건을 컨트롤러 판정 R-1–R-14대로 반영한 판이다(받지 않은 것은 A-11 ⑤ 하나 — C-24). 「결정됨」은 §0-1(사용자 결정 · 이어받은 것 — U-3 포함)이고, 이 설계가 정한 것은 §0-3 컨트롤러 결정 C-1–C-28이다. 새 사용자 결정이 **지금** 필요한 것은 0이다 — 조건부 질문 U-1 · U-2 · U-4 · U-5 · U-7(§0-2 — U-3은 결정됨)과, 설계 확정 때 사용자에게 **알리고 이견만 받는** 표(§0-5 — 계약 선적용 전 · 2026-12-02 보였다: 「그대로 진행」 · 이견 0)가 있다.
  - 경과
    1. 사전 조사 워크플로 `wf_45620be6-77c`(2026-12-01 — 조사 R1 계약 · 시험 정본 / R2 스택 통합 / R3 보안 · 운영 · 선행 의존 → 반박 검증 3 → 종합 1) → 브리프 `.superpowers/t092/research/brief.md`
    2. 사용자 결정 여덟(2026-12-01 — Q1 (가) · Q2 (A) · Q3 A · Q4 (나) · Q5 (가) · Q6 T081로 미룸 · Q7 (나) · Q8 지금 차단) → 정본 `.superpowers/t092/decisions-controller.md`
    3. 초안 r0(1,344줄 · sha256 `1045a7a2…f690a7d0`) → 비판 A(정합 · 계약 · 시험 — approve_with_fixes · MEDIUM 3 · LOW 7 · NIT 1) · 비판 B(보안 · 런타임 · 하네스 — 조건부 통과 · 높음 3 · 중간 9 · 낮음 7) — 워크플로 `wf_91345768-e75`
    4. 비판 A · B → 컨트롤러 판정 R-1–R-14(결정 문서 「설계 r0 비판 처리」 — 30건을 모두 받고 A-11 ⑤만 받지 않음) → r1 → 검증 A · B(r2 없음) → 확정(CP-S 결과를 「확정 보정」으로 — 아래 6) → (다음) 사용자에게 §0-5 표 한 번 → 커밋 ①
    5. r1 작성 워크플로 `wf_590e222e-e87`이 사용 한도로 끊겨(반환 0) 마무리 작성자가 같은 날 이어 썼다 — §4-2(계약 · 규칙 문장 초안) · §4-3 · §5(위험 R-27–R-31 · 인계) · §5-3 · 부록 A의 반영과 문서 전체의 최종 점검(교차 참조 · 수 표기 · 줄 번호 · 표 · 울타리)
    6. r1(1,745줄 · sha256 `3eb1e1a0…` · 두 작성자 — 첫 작성자 사용 한도로 끊김 · 마무리 작성자) → 검증 A(approve_with_fixes — HIGH 0 · MEDIUM 1 · LOW 4 · NIT 6) · 검증 B(조건부 — 중간 2 · 낮음 5 · 사소 8) · CP-S 스파이크(S1–S15 · 멈춤 해당 1 = Host → U-3) → 사용자 결정 U-3 (A) → 컨트롤러 판정 F-1–F-20 → **확정본(이 문서)**
    7. 확정본 v1(1,837줄 · sha256 `81abeb00d854…`) → 확정 검증 A(approve — LOW 1 · NIT 7) · 확정 검증 B(revise — MEDIUM 2 · LOW 6 · NIT 6) → 컨트롤러 판정 G-1–G-19(결정 문서 「확정본 검증 처리」) → **확정 검증 처리**(2026-12-02 — 이 판 · 부록 C)
    8. 고친 판 → 고침 검증 A(approve — LOW 4 · NIT 5) · 고침 검증 B(approve — LOW 3 · NIT 3) → 컨트롤러 판정 H-1–H-12(결정 문서 「고침 검증 처리」 — 문장 수준이라 r 판 없이 컨트롤러가 고쳤다 · 수 변화 0) → **이 판**(부록 C 끝 표)
    9. 설계 확정 보고(2026-12-02): §0-5 표 37항목을 사용자에게 그대로 보였다 — 「그대로 진행(권장)」 · 이견 0(§0-1 「§0-5 확인」 행) → `specs/003-platform-foundation/design/t092-design.md`로 옮겨 커밋 ①
  - 과제가 닫힌 뒤에는 고치지 않는다(`.claude/rules/specs.md` design 규칙). 달라진 점은 끝의 「정정 노트」 절에 덧붙인다.
- **입력**
  - 브리프 `.superpowers/t092/research/brief.md`. 인용은 〔브리프 §3-4 2〕(절 · 항목 번호) · 〔브리프 Q5 a〕 · 〔브리프 K-2〕(「컨트롤러 몫」 표) · 〔브리프 M9〕(실측 계획 표) · 〔브리프 W-4〕(위험 표) 꼴이다. 브리프의 K-n · W-n은 이 문서의 C-n · W-n과 번호가 다르다 — 브리프 것을 가리킬 때는 늘 「브리프」를 앞에 붙인다.
  - 조사 원문 `.superpowers/t092/research/research-R{1,2,3}.md` · 반박 검증 `verify-R{1,2,3}.md`. 인용은 〔R2 §4-2〕 · 〔VR1 M2〕(반박 검증의 「놓친 것」 번호) 꼴이다. 반박된 주장은 쓰지 않는다.
  - **컨트롤러 결정 `.superpowers/t092/decisions-controller.md`(정본 · gitignore)** — 「사용자 결정」 Q1–Q8 · 「알림 · 컨트롤러 몫」 · 「설계 r0 비판 처리」(판정 R-1–R-14) · 「r1 검증 · 스파이크 처리」(사용자 결정 U-3 · 판정 F-1–F-20) · 「확정본 검증 처리」(판정 G-1–G-19 — 부록 C). 이 문서와 다르면 결정 문서를 따른다.
  - 비판 원문 `.superpowers/t092/reviews/critique-A-r0.md`(A-1–A-11) · `critique-B-r0.md`(B-1–B-19). 인용은 〔A-4 c〕 · 〔B-11〕 꼴이고, 비판 B가 저장소 밖에서 돌린 탐침의 결과는 「실측(비판 B 탐침 P4 · P5 — 측정 전용)」으로만 인용한다(탐침 원천은 구현 참조가 아니다).
  - 검증(r1) 원문 `.superpowers/t092/reviews/verify-A-r1.md`(VA-1–VA-11) · `verify-B-r1.md`(VB-1–VB-15). 인용은 〔VA-1〕 · 〔VB-6〕 꼴이다.
  - 증거(저장소 안 · gitignore)
    - `.superpowers/t092/evidence/preresolve/` = 〔사전 해석〕(조사 R2 2026-12-01 05:33Z쯤 → 초안 r0이 09:36Z · 09:43Z에 두 번 더 재현 — 세 번 바이트 동일): `expected-pnpm-lock.yaml`(sha256 `6468f95be76a9c48…`) · `expected-web-package.json` · `lock.diff` · `web-package.diff` · `summary.txt` · `tools/rerun.sh` · `logs/`
    - `.superpowers/t092/evidence/r0/` = 착수 전 실측(초안 r0 · 2026-12-01 09:41Z–09:50Z): `web-test.log` · `web-src.log` · `web-tests-dir.log` · `web-imageloader.log` · `web-exclude-scripts.log` · `tsc-full.log` · `jose-interop.log`
    - `.superpowers/t092/evidence/r1/` = 이 판의 계산(2026-12-01 · HEAD `19b45ee` · 저장소 쓰기 0): `gateway-names-329.txt`(`vitest list --staticParse=false src/lib/gateway.test.ts`의 등록 이름 329 — 기본값인 정적 판독은 `it.each`를 펴지 않아 99줄만 낸다) · `slice-regex-counts.txt`(조각별 판정 정규식이 고르는 수 — 329 + G8-3b 두 이름) · `vitest-list-counts.txt`(같은 정규식을 실제 `vitest list … -t`에 넣은 줄 수)
    - `.superpowers/t092/evidence/spike/` = CP-S 스파이크(2026-12-01 — 측정 전용 · 대역 gateway · 저장소 쓰기 0): `report.md`(S1–S15 결과 · 멈춤 판정 · 설계에 반영할 사실) · `summary.txt`(이름 · 수 · 상태 · 불리언만) · `stage-exits.txt` · `bundle-inspect.txt` · `s2-wrangler-dev-vars-source.txt` · `mkcopy-p-vars.json` · `out/` · `up/`. 인용은 「CP-S Sn」(증거 번호 S1–S15)이고, 이 문서 절차 번호 S-1–S-11과 다르다(대응표 = §3 「CP-S 결과」)
    - 조사 · 반박 검증 · 초안 r0 · r1의 탐침 원천(`<scratch>/t092/**` — `verify/fetch-body-probe.mjs` · `verify/compress-probe.cjs` · `design-probe/jose-interop.mjs` 등)은 **측정 전용이다 — 구현 참조 금지 · 빌더 지시문에서 뺀다.** 결과 · 로그만 인용한다.
  - 선례: `design/t091-design.md`(인용 「t091:줄」) · `design/t086-design.md`(「t086:줄」) · `design/build-notes.md`
- **기준**
  - HEAD `19b45ee`(브랜치 `003-platform-foundation` — T091 마감 · push · PR #2 CI 통과). 작업 트리의 변경은 컨트롤러의 `.claude/settings.json` deny 두 줄(Q8) 하나다. 이 문서의 저장소 줄 번호는 모두 HEAD 실물이다. 패키지 근거는 「패키지@판 경로:줄」이다(설치된 `apps/web/node_modules` 원문 또는 레지스트리 tarball과 같은 파일).
  - Node v24.11.1 · pnpm 10.34.9(package.json:4) · `minimumReleaseAge: 4320`(pnpm-workspace.yaml:10) · `blockExoticSubdeps: true`(:15) · `trustPolicy: no-downgrade`(:21) · next 16.4.6 · @opennextjs/cloudflare 1.20.19 · wrangler 4.168.0 · typescript 5.9.3 · vitest 5.0.5(pnpm-lock.yaml)
- **표기**
  - 「실측」 = 이 설계(초안 r0 · r1) · 조사 · 반박 검증 · 검증(r1) · CP-S 스파이크가 직접 돌리거나 원문을 읽어 확인한 것. 「추론」 = 실측 전 판단이다 — §3 VD로 넘긴다. 「근거 부족」 = 반박 검증이 확인도 반박도 못 한 것.
  - Q-n = 사용자 결정(§0-1) · U-n = 조건부 사용자 질문(§0-2 — U-3은 2026-12-01 결정됨: §0-1) · F-n = 결정 문서 「r1 검증 · 스파이크 처리」의 컨트롤러 판정 F-1–F-20(부록 B) · G-n = 결정 문서 「확정본 검증 처리」의 컨트롤러 판정 G-1–G-19(부록 C — 〔92-12〕 · 위험 R-30의 「t077 G-6」은 결정 문서 Q8이 가리키는 앞 과제의 항목이라 이것과 다르다) · H-n = 결정 문서 「고침 검증 처리」의 컨트롤러 판정 H-1–H-12(부록 C 끝 표) · C-n = 컨트롤러 결정(§0-3) · W-n = 문면 · 앞 설계와의 차이 정정 기록(§0-4) · 「§0-5 #n」 = 설계 확정 때 사용자에게 알릴 것의 행 번호(§0-5) · 〔92-n〕 = report 편차 후보(§1-4) · CP-n = 컨트롤러 측정 절차(§3 — CP-S는 설계 확정 전 스파이크) · TE = 외부 전송 끔 env 다섯(t091 C-23)
  - 「판정 R-n」 = 결정 문서 「설계 r0 비판 처리」 표의 R-1–R-14다. §5-1의 위험 번호도 R-n이라 글자가 겹친다 — 이 문서는 판정을 늘 「판정 R-n」으로, 위험을 「위험 R-n」으로 적는다. 〔A-n〕 · 〔B-n〕 = 비판 A · B의 지적 번호다. 〔VA-n〕 · 〔VB-n〕 = 검증 A · B(r1)의 지적 번호다. 〔VFA-n〕 · 〔VFB-n〕 = 확정 검증 A · B의 지적 번호다(원문 = `.superpowers/t092/reviews/verify-final-A.md` · `verify-final-B.md` — 부록 C). 〔VXA-n〕 · 〔VXB-n〕 = 고침 검증 A · B의 지적 번호다(원문 = `.superpowers/t092/reviews/verify-fix-A.md` · `verify-fix-B.md` — 부록 C 끝 표).
  - 약어: 계약 = `specs/003-platform-foundation/contracts/bff-api.md` · 규칙 = `.claude/rules/web.md` · 시험 = `apps/web/src/lib/gateway.test.ts` · fu · hd · ck · iv = `apps/web/src/lib/__tests__/{fake-upstream,headers,cookies,invariants}.ts` · or = `__tests__/oracles.test.ts` · cfg = `apps/web/tests/config.test.ts` · B = 공통 응답 헤더 {`x-request-id`, `cache-control`, `x-content-type-options`}(hd:3 · :30)
  - NX = `apps/web/node_modules/next`(16.4.6) · OCF = `apps/web/node_modules/@opennextjs/cloudflare`(1.20.19) · OAWS = `@opennextjs/aws`(4.2.1) · WR = wrangler(4.168.0)
  - 시험 id
    - `G0-1` … `G17-1`(T089 시험) · `h-n`(T087 `e2e/hello.spec.ts`) · `wc` · `nc` · `pk` · `bd` · `pg` · `rt` …(T091 시험) = 기존 시험이다. **고치지 않는다** — 예외는 컨트롤러가 적용하는 사전 지정 diff 넷뿐이다(D8: fu:133 한 줄 · 시험에 `G8-3b` 블록 추가 · cfg pk-2 · pk-3 기대값). 빌더는 기존 시험 파일을 하나도 열어 고치지 않는다(새 사례는 모두 새 파일이다 — 〔A-11 ③〕).
    - T092 새 시험(D9 — id 69 · `it.each`를 편 계획 수 204): `gw`(gateway 수준 — 계약 빈틈 · 시험 공백 · 하네스 자기 시험) · `cc`(내부 캐시 모듈) · `ad`(어댑터) · `rf`(라우트 파일 · 서버 진입점) · `sg`(원문 가드)
    - 수의 표기(판정 R-11): T089 시험 파일은 「`gateway.test.ts` 331 passed(T092 몫 325 = 331 − T091 몫 6)」, `src/` 전체는 「`vitest run src/` 353」으로만 적는다. 새 사례는 id 수와 `it.each`를 편 등록 수를 나눠 적는다.
    - `bm-n` = T092 변이(D10)
  - `<repo>` = 저장소 루트 · `<scratch>` = 저장소 밖 임시 사본 · `<port>` = 루프백 포트 · `<날짜>` = 그 커밋 날짜(문서 안 표기)
- **과제 문면**(tasks.md:247 그대로)
  > 「BFF **라우트 7개가 전부**(contracts/bff-api.md 표와 글자 그대로 일치 — `/api/session/check` 같은 별도 라우트는 없다): `app/api/auth/login/route.ts`·`app/api/auth/callback/route.ts`·`app/api/auth/logout/route.ts`·**`app/api/auth/refresh/route.ts`**(회전 refresh로 재발급 후 isolate 교환 캐시 비움, 만료·폐기 시 쿠키 삭제 + 401 `session_revoked`)·**`app/api/session/route.ts`**(상류 `/session/check` 결과가 active면 `{ sub, tenant_id, email, name, exp }`)·`app/api/health/route.ts`·`app/api/proxy/[pod]/[...path]/route.ts`(`export const dynamic='force-dynamic'`; 정적 맵 SP-1: `identity-admin` → `IDENTITY_M2M_URL`, 허용 경로 `/tenants/me`·`/session/check`, 그 외 404) + `src/lib/gateway.ts`(contracts/bff-api: PKCE, `jose` JWE 쿠키 `jt_session`, CSRF 쿠키, `returnTo`는 `/`로 시작하고 `//`가 아닌 상대 경로만, isolate 캐시, **RFC 8693 교환은 기본 impersonation**(`subject_token` = 사용자 access, `audience=<pod>`, **`actor_token`은 보내지 않는다** — 호출자 식별은 Access 서비스 토큰 `common_name` = `web-bff-<env>`가 맡는다; VD-1이 옵션 A로 확정되면 `actor_token` 파라미터만 덧붙인다), Access 서비스 토큰 헤더(정적 맵 대상에만), `/session/check` 캐시 2 s, 상류 fetch AbortController 3 s → 초과 시 503 `upstream_unavailable`, RFC 9457 오류, request-id/traceparent, JSON 로그 `request_id`·`upstream_ms`·`exchange_result` + 마스킹(`Authorization`·`Cookie`·`CF-Access-*`·`code`·`state` 값 금지)) + Workers Secrets(prod Worker: `wrangler secret put SESSION_ENCRYPTION_KEY WEB_BFF_CLIENT_SECRET CF_ACCESS_CLIENT_ID CF_ACCESS_CLIENT_SECRET`, 값은 Vault `kv/prod/web/*`·`kv/prod/access/web-bff`에서 운영자가 복사; preview Worker: `--env preview`로 `web-bff-dev`·`kv/dev/access/web-bff`·자체 `SESSION_ENCRYPTION_KEY`) → T089 PASS」
- **규약**
  - 시험 먼저(헌법 II): 조각마다 올바른 이유의 빨강을 먼저 관찰해 기록한다. 사례는 값을 출력하지 않는다(실패 메시지는 id · 라우트 · 규칙만).
  - 승인된 spec · plan · tasks 문면은 고치지 않는다(tick만). T087 · T089 시험은 불변 입력이다 — D8의 사전 지정 diff 밖 변경은 0이고, 필요해지면 멈추고 여쭌다(U-4).
  - 계약이 정본이다(규칙:10 「amend it before changing behavior here」). 행동을 정하는 계약 · 규칙 문장은 빌더 조각 **전에** 작업 트리에 먼저 적는다(D13 「계약 선적용」).
  - T080 · T081(Authentik) · T093(CI · 배포 · 측정) · T095(E2E) · SP-2(UI)의 일은 끌어오지 않는다. 경계는 §1-5 표다.
  - 비밀 값 · 실제 자격은 이 설계 · 시험 · 실측 어디에도 싣지 않는다. 시험 · 실측의 값은 실행 중에 만든 가짜(형식만 맞는 것)다(D11). 라이브 시스템(클러스터 · Cloudflare API · Authentik · 공개 호스트의 BFF 상류) 호출은 0이다.

## 0. 이어받은 결정 · 열린 결정

### 0-1. 사용자 결정 · 이어받은 결정(바꾸지 않는다)

| 결정 | 내용 | 근거 | 이 설계에서 |
|---|---|---|---|
| **Q1** = (가) 로컬 완결 뒤 tick | 라우트 7 · gateway · 어댑터 · 계약 보정 · 로컬 실측까지 하고 「T089 PASS」 + T092 자기 시험 초록으로 tick한다. 과제 문면의 Workers Secrets 투입은 T093 첫 배포 · T081 뒤 운영자 블록으로 옮긴다(문면 편차 1) | 결정 문서 :11 · 〔브리프 Q1〕(Worker 0 · client secret 원천 0 · Vault 시드 0 · Worker가 없으면 `secret put`이 빈 draft Worker를 만든다) | §1-1 합격선 · W-1 · 〔92-1〕 · §4-1(vault-unseal.md:354 한 문장) · §5-2 T093 |
| **Q2** = (A) jose 6.2.18 정확 판 | `apps/web` `dependencies`에 `"jose": "6.2.18"`. 순서 = T091 ⓪ 선례(저장소 밖 사전 해석 → 시험 먼저 pk-3 → `--ignore-scripts` 설치 → lock을 기대 lock과 바이트 대조). ulid는 설치하지 않는다(쓸 곳 0 — `x-request-id` = `crypto.randomUUID()`) | 결정 문서 :12 · 〔브리프 Q2 · §3-1〕 | D3 · 합격선 1 · W-2 · 〔92-5〕 |
| **Q3** = A(U-6) | 승인된 T089 도우미 fu:133 한 줄을 `ReturnType<typeof vi.fn<(input: unknown) => Promise<Response>>>`로 고치고, `typecheck` 사슬 끝에 `tsc --noEmit -p tsconfig.json`(시험 포함)을 더한다. cfg pk-2(스크립트 문자열)를 시험 먼저 고친다. AGENTS.md:56(+ KR)의 「tests excluded until T092」를 정리한다 | 결정 문서 :13 · 〔브리프 Q3 · §2-7〕 | D8 · 합격선 5 · §4-1 · 〔92-6〕 |
| **Q4** = (나) UI는 뒤 과제 | 로그인 · 로그아웃 UI는 T092에 두지 않는다(SP-2 등). T092는 BFF 라우트만. 계약 :41 · :57의 클라이언트 규약 담당 문구 「(T091 · T092)」를 「UI가 생기는 과제」로 고친다. pg-7 CSRF 읽기 도우미 예외도 그때로 | 결정 문서 :14 · 〔브리프 Q4〕 | §1-5 · §4-2 · W-3 · 〔92-8〕 · §5-2 SP-2 |
| **Q5** = (가) 계약 빈틈 보정 묶음 a–j | a callback 코드 교환 4xx: `invalid_grant`면 400 `invalid_state`(pkce 삭제 · 세션 0) · 그 밖 4xx 503 / b callback `error=` · `code` 없음 · `code`/`state` 중복 = pkce · state 검증 뒤 400 `invalid_state` + pkce 삭제 + 토큰 호출 0 / c 프록시 내부 refresh 실패 전부 503 · Set-Cookie 0 · 교환 0 · pod 0 / d 7라우트가 표준 7메서드를 export하고 계약 행 밖 메서드는 404 `not_found`(HEAD · OPTIONS 포함 — HEAD 부수효과 0) + 「프레임워크가 핸들러 앞에서 답하는 것은 BFF 응답 밖」 한 문장 / e 계약 :74 cache-control = 「`no-store`를 포함하는 값」 + OpenNext 404 · 500 덮어쓰기 사실 / f 계약 :78 `cache: "no-store"` = OpenNext가 Worker에서 지움 · 방어선 = pod `no-store` + m2m 호스트 Cache Rule 0 / g 규칙 :28 시간 초과 문구 = 계약 :87 예외 반영(+ web_kr pending) / h 설정 무효 = 어댑터가 isolate에서 처음 볼 때 이름만 한 줄(값 0 · 요청 줄과 별개) · 계약 :128 맞춤 / i `sub` 해시 문구 정리 / j 「T092가 정한다」 문구 닫음 · VD 결과 자리 | 결정 문서 :15 · 〔브리프 Q5〕 | D6 · §4-2 · D9 `gw` 사례 · 〔92-9〕 |
| **Q6** = scope 계약 고정은 T081 | T092는 코드 상수 `openid email profile offline_access tenant`만 한 곳에 두고(시험이 「상수 = authorize URL의 scope」를 고정), 계약 :39는 「⊇ {openid, offline_access}」 그대로 + 「정확한 scope 문자열은 T081 실측(VD-T089-4) 뒤 확정 — 그때까지 정본 = gateway의 scope 상수」 한 문장만 더한다 | 결정 문서 :16 · 〔브리프 Q6〕 | D7 · gw-sc-1 · §4-2 · 〔92-10〕 |
| **Q7** = (나) `WEB_BFF_CLIENT_ID`는 T081 | 값 · wrangler vars · 시험(wc-7 · wc-8) · 계약 :15를 T081에서 한 번에 넣는다. T092는 `wrangler.jsonc` vars를 건드리지 않는다(t091:1248 「T092가 더한다」는 T081로 — 편차). 그때까지 배포 BFF는 설정 무효 503(h-8의 404 갈래는 동작) | 결정 문서 :17 · 〔브리프 Q7〕 | D1 「바꾸지 않는 것」 · W-4 · 〔92-11〕 · §5-2 T081 |
| **Q8** = 지금 차단 | `.claude/settings.json` `permissions.deny`에 `Read(**/.dev.vars*)` · `Read(**/.env*)` 두 줄(작업 트리 — T092 첫 커밋에 포함) | 결정 문서 :18 | D13 커밋 ① · 〔92-12〕 |
| **U-3**(2026-12-01) = (A) 기록으로 분류 | 로컬(preview · `next start`)에서 `Host` · 요청 줄 authority가 요청 origin을 바꾸는 것은 로컬 서버의 Host 라우팅이라 **기록**이다. `X-Forwarded-Host` · `Forwarded` · `X-Forwarded-Proto`(preview) 등 클라이언트 헤더가 origin을 바꾸면 **멈춤**이다(CP-S에서 그런 꼴 0건). 계약 :15 · :41에 「요청 URL의 origin은 런타임이 라우팅된 호스트로 만든다 — 운영은 이 Worker의 커스텀 도메인뿐(`workers_dev` · `preview_urls` false — T091 wc-6 · 커스텀 도메인 = OpenTofu `infra/cloudflare/workers.tf` · T093 M14에서 확인) · 마지막 방어선은 Authentik의 등록 주소(redirect · post-logout — T080)」 문장을 둔다. U-3 트리거는 「엣지 뒤 배포 꼴에서 클라이언트 헤더가 origin을 바꿈」(T093 M14)으로 좁힌다 | 결정 문서 「r1 검증 · 스파이크 처리」 U-3 · CP-S S3(preview에서 클라이언트 `Host`(호스트 · 포트)가 origin이 됐다 — 스파이크의 멈춤 해당 1) · 〔VB-2〕 | §0-2 U-3 · §0-5 「표 밖」 · §4-2 계약 :15 · :41 · 규칙 :31(G-2) · VD-T092-4 · 5 · 합격선 9 ④ ⑤ · CP-S S-5 · S-10 · 위험 R-22 · §5-2 T093 |
| **§0-5 확인**(2026-12-02) = 그대로 진행 | 설계 확정 보고에서 §0-5 표 37항목(과 「표 밖」 문장)을 그대로 보였다 — 사용자 답 「그대로 진행(권장)」 · 이견 0 · #11(남는 선택)은 권고 쪽(꼴 밖 `email` · `name`은 없는 것으로 보고 로그인 성공) | 결정 문서 「고침 검증 처리」 뒤 줄 · 판정 R-3 | §4-2 문장을 그대로 Ⓒ에 적는다 · gw-cb-7 기대 그대로 |
| ADR 0011 판 고정 | Next 16.4.6 · @opennextjs/cloudflare 1.20.19 · wrangler 4.168.0 · TypeScript 5.9.3 | ADR 0011 「Decision Outcome」 | 판을 올리지 않는다(jose만 더한다) |
| pnpm 정책(B-13) | pnpm 10.34.9 · 숙성 4320분 · `blockExoticSubdeps` · `trustPolicy: no-downgrade` — 강등 · exotic이 나오면 우회 없이 멈춘다 | pnpm-workspace.yaml:10 · :15 · :21 | D3 · U-1 |
| TE env(t091 C-23) | 모든 Next · OpenNext · wrangler 실행에 `NEXT_TELEMETRY_DISABLED=1` · `WRANGLER_SEND_METRICS=false` · `WRANGLER_SEND_ERROR_REPORTS=false` · `WRANGLER_HIDE_BANNER=true` · `CLOUDFLARE_CF_FETCH_ENABLED=false`(컨테이너는 + `CI=1`) | t091:113 | D11 · D13 빌더 규칙 · 합격선 11 |
| `.env*` 0 전제(t091 C-24) | OpenNext build · preview · dry-run 전에 저장소 루트 · `apps/web`의 `.env` · `.env.*`(`.env.example` 밖) 0(이름만 확인 · 있으면 멈춤) | t091:114 | CP-0 · 합격선 11 |
| OpenNext 권위 = Linux 컨테이너(t091 C-17) | 빌더(Windows)는 OpenNext · wrangler를 실행하지 않는다 — 컨트롤러가 컨테이너에서 측정한다 | t091:107 · AGENTS.md:57 | D11 · D13 |
| 빌드 규율(t091 D17) | 빌더 = web-builder(opus) 하나 · 조각마다 시험 먼저 · 변이는 사본에서만 · 컨트롤러가 파일 이름으로 스테이징 · 리뷰 3렌즈 · run-all은 마감에 1회 · 새 편차가 있으면 tick 전에 사용자 결정 | t091:935–:982 | D13 |
| N1 identity-admin chunked 방어 = BFF만 | 어댑터 fetch를 `(url, init)` + 문자열 본문 꼴로 · pod 변경 0 | 결정 문서 :22 · 〔브리프 N1 · §3-4 2–3〕 | C-4 · ad-3 · VD-T092-7 |
| N2 `next start` 압축 = 설정 그대로 | 로컬 헤더 판정에서 `vary` · `content-encoding` · `transfer-encoding` 제외(`compress: false`는 nc-1 키 수와 lean 설정을 바꾸므로 택하지 않음) | 결정 문서 :23 · 〔브리프 N2 · §3-2 6〕 | C-18 · VD-T092-3 |
| t086 T092 인계 | D6 · D7 전부 · D7 끝 목록(t086:485) · VD-T092-1 · 2 · 프록시 내부 refresh `invalid_grant` · logout 클라이언트 규약을 UI와 함께 · 계약 우선 | t086:1000 · :485 · :777–:778 · 정정 노트 14(:1206) · 17(:1211–:1213) · 18(:1214–:1218) | D4–D9 · §3 · W-3 · W-5 · W-6 |
| t091 T092 인계 | t091:1248–:1253 · :1288–:1295(vars · jose · C-16 · `.dev.vars` 문구 · U-6 · UI · run-all 슬롯 · 결정 1의 BFF 측정 넷 · TE) | t091 §4-3 · §5-2 | D3 · D8 · D11 · D12 · §4 · W-3 · W-4 · W-19(같은 인계 줄의 `initOpenNextCloudflareForDev`는 T081 「web 설정 묶음」으로 넘긴다 — 판정 R-4) |

**질문 기록**(고른 것과 대가 — 되돌릴 때 다시 볼 자료 · 선택지 전문은 〔브리프 §6〕)

| 질문 | 고른 것 | 고르지 않은 것과 그 대가 |
|---|---|---|
| Q1 tick 기준 | (가) 로컬 완결 뒤 tick | (나) T092 안에서 Worker를 먼저 만들고 Secrets 투입 — T093 배포 범위 침범 · 라이브 작업 · 4개 중 1개는 원천이 없어 어차피 못 넣는다. (다) T080 · T081 · T093까지 tick 보류 — US5가 US4에 묶여 멈춘다 |
| Q2 jose 판 | (A) 6.2.18 | (B) 6.2.19(2026-12-03T18:06Z 숙성 뒤) — 사전 해석을 다시 해야 한다 · 변경은 JWT audience 리팩터 1건. (C) jose 없이 Web Crypto 직접 구현 — 문면 「`jose` JWE」와 어긋나고 파서 · 오류 분류를 스스로 책임진다 |
| Q3 U-6 | A 한 줄 + 관문 편입 | B 별도 `typecheck:test` — 관문이 둘. C 고치고 관문 없음 — T093 전까지 회귀 방치. D 안 고침 — TS2348 23건이 남는다 |
| Q4 UI | (나) 뒤 과제 | (가) T092에 최소 UI — 클라이언트 컴포넌트 · pg-7 예외 · 검토 범위가 늘어난다 |
| Q5 계약 빈틈 | (가) 묶음 승인 | (나) a · c만 — 나머지는 구현이 암묵적으로 정한다. (다) 항목마다 따로 |
| Q6 scope | T081로 미룸(코드 상수) | 지금 계약 고정 — T081 실측 전에 이름이 굳는다 |
| Q7 client id | (나) T081에서 한 번에 | (가) 지금 두 값을 정함 — T081에서 Authentik 쪽 제약이 나오면 다시 고친다. (다) 자리 값 — `/api/health` 200이 설정 누락을 가린다(비권고) |
| Q8 읽기 차단 | 지금 | T085 전까지 미룸 — 그 사이 운영자가 `.dev.vars`를 만들면 에이전트가 읽을 수 있다 |

### 0-2. 조건부 사용자 질문(그 상황이 생길 때만 — 미리 답을 받지 않는다 · 순서 · 시점은 §5-3)

지금 답이 필요한 새 질문은 없다. 아래는 그 상황이 생기면 멈추고 한 번에 하나씩 여쭌다.

| id | 생기는 때 | 질문(선택지 · 권고) | 되돌림 비용 | 자료 |
|---|---|---|---|---|
| U-1 | ⓪ 설치 뒤 lock이 기대 lock과 다름 · `ERR_PNPM_TRUST_DOWNGRADE` · `ERR_PNPM_EXOTIC_SUBDEP` · 새 이름 · 새 설치 스크립트 이름 | (가) 되돌리고 원인 확인 뒤 다시(권고) / (나) `trustPolicyExclude` 정확 판 + 근거 / (다) jose 판 바꾸기 | 되돌림 = `git checkout -- apps/web/package.json pnpm-lock.yaml` + frozen 재설치(작업 트리 변경 0) | D3 ⓪-8 · pnpm-workspace.yaml:17–:21 · ADR 0011 판 규칙 3 |
| U-2 | VD-T092-7(M9)에서 어댑터가 문자열 본문으로 불러도 상류가 받은 요청에 `content-length`가 없거나 본문 길이가 0 | (가) 어댑터 꼴을 다시 고친다(예: `Uint8Array` 본문 · 헤더 명시) — 컨트롤러가 먼저 시도(권고) / (나) pod가 본문이 필요한 POST에서 길이 없는 요청을 411 또는 400 problem으로 거부(identity-admin 변경 · 배포 · UD-1 다시 여쭘) | (가) 어댑터 한 함수 · (나) pod 변경 = 다른 과제 범위 | 〔브리프 N1〕 · 〔VR2 U-A〕 |
| U-3 | **결정됨(2026-12-01 — (A) 기록으로 분류 · §0-1).** 남는 트리거 = **엣지 뒤 배포 꼴(T093 M14)**에서 `Host` 밖의 클라이언트 헤더(`X-Forwarded-Host` · `Forwarded` · `X-Forwarded-Proto` 등)가 `request.url` origin을 바꿈. 로컬(preview · `next start`)에서 `Host` · 요청 줄 authority가 origin을 바꾸는 것은 로컬 서버의 Host 라우팅이라 기록이다 | (가) Worker 진입 래퍼로 그 헤더를 지운다(코드 — 컨트롤러 결정으로 닫을 수 있으면 질문 없음) / (나) 계약 :15 「요청 URL의 origin」을 설정 origin(새 var)으로 바꾼다 — **env 7개 고정(시험 머리 :14 · 계약 :15–:16)을 바꾸는 계약 변경이라 사용자 결정**. `Host` 자체는 (가)로 닫을 수 없다(Worker가 받는 URL이 Host로 만들어진다 — CP-S S3 `pv-nowu`의 Worker 쪽 URL) — 운영의 닫음은 커스텀 도메인과 Authentik 등록 주소다(U-3 (A)) | (가) 래퍼 1파일 · (나) 계약 · 시험 · wrangler vars | 〔VR1 R1〕(소스상 막혀 있음 — 사전 확률 낮음) · t086:1211–:1213 · CP-S S3(preview의 클라이언트 헤더 13꼴은 origin을 바꾸지 않았다 · `Host` 두 꼴은 바꿨다) · 결정 문서 U-3 |
| U-4 | 빌드 · 변이 · 리뷰에서 승인된 T089 사례 자체를 고쳐야 한다는 결론(D8의 사전 지정 diff 밖) · 또는 검증 · 리뷰가 C-1(새 사례 자리 = 새 파일 — 비판 A · B 모두 동의)을 「시험 파일에 덧붙임」으로 뒤집자고 할 때 | (가) 승인 시험 파일은 그대로 · 새 파일에서 닫는다(권고) / (나) 승인 시험 파일 변경 범위를 넓힌다(변경 줄을 표로 제시) | (나)는 승인 입력의 변경 — 리뷰 범위가 329사례 전체로 넓어진다 | C-1 · C-2 · D8 |
| U-5 | VD-T092-10(M12)에서 dry-run gzip이 예산 2,621,440 B의 80%(2,097,152 B)를 넘음 | 의존 · 코드 줄이기 vs 그대로 진행(게이트는 T093) | — | 〔브리프 §3-5〕(예상 41–48% · 비판 B 추정 40–41%) · ADR 0011 「번들 예산」 |
| U-7(r1 후보) | VD-T092-13(판정 R-8)에서 런타임 층(Next의 fetch 감싸기 · OpenNext · workerd)이 클라이언트가 보낸 헤더 값이나 계약 :61이 「옮기지 않는다」고 적은 이름을 상류에 싣고, 어댑터 꼴을 고쳐도(헤더를 명시적으로 지움 · 덮어씀) 닫히지 않을 때 | (가) 컨트롤러가 어댑터 · 진입 꼴을 다시 고쳐 닫는다 — 닫히면 질문 없음(권고) / (나) 계약 :61의 「어느 상류에도 옮기지 않는다」를 「gateway가 만드는 요청 기준」으로 좁히고 남는 노출을 위험으로 받는다 — **계약의 보안 문장을 약하게 하는 변경이라 사용자 결정** | (가) 어댑터 한 함수 · (나) 계약 · 위험 수용 | 판정 R-8 · 실측(비판 B 탐침 P5 — `next start`에서는 표식 값 0) · CP-S S6(적대 헤더 7개 — workerd · Node 모두 표식 0 · 금지 이름 0 · 가짜 상류 기록 307요청 · 나머지 8개는 ⑨ CP-4가 처음 잰다 — G-8) |

- 번호 U-6은 비워 둔다 — 이 문서에서 「U-6」은 t091이 넘긴 형 검사 질문(Q3으로 닫힘)의 이름이다.
- **알림은 둘로 나눈다**(판정 R-3): ① **설계 확정 보고 — 계약 선적용(Ⓒ) 전**: §0-5 표를 사용자에게 그대로 보이고 이견이 있는 항목만 받는다(Q5 (가)와 같은 방식). 계약 · 규칙에 새로 들어가는 문장 가운데 사용자가 아직 보지 못한 것(Q5 a–j 밖)과 눈에 띄는 범위 결정이 여기에 다 있다. ② **마감 보고**(한 줄씩): 〔92-n〕 · VD 결과(§3) · §0-5에서 받은 이견의 처리 · 「나중에 여쭐 것」(§5-3 — 그 과제 시점에).

### 0-3. 컨트롤러 결정(r1 · 확정 F-n · 확정 검증 G-n 반영 — 사용자에게 알릴 것은 §0-5 표)

브리프 「컨트롤러 몫」 K-1–K-15를 출발점으로 받아 다시 번호를 붙였다. 브리프와 다르게 정한 곳은 「근거」 칸에 까닭을 적었다. r1에서 컨트롤러 판정으로 바뀐 칸에는 「판정 R-n」을 달았고, C-25–C-28은 r1이 더한 결정이다.

| # | 항목 | 정함 | 근거 | 자리 |
|---|---|---|---|---|
| C-1 | 새 gateway 수준 사례의 자리 | **새 파일** `apps/web/tests/bff-gateway.test.ts` + 하네스 `apps/web/tests/helpers/gateway-harness.ts`. 승인된 시험 파일에는 덧붙이지 않는다. 하네스는 승인 도우미 모듈(fu · hd · ck · iv · needles · oracle-jwe)을 **그대로 import**하고, 시험 파일 안에만 있는 것(`setup` · `run` · `mintSession` · `standard` 등 약 250줄)만 뜻이 같게 옮긴다 | 〔브리프 K-9〕는 「시험 끝에 G18– 덧붙임」을 권했다. 바꾼 까닭: ① T091 선례 — 로더의 계약 빈틈 사례(il-5–il-7)를 G14에 덧붙이지 않고 `tests/image-fallback.test.ts`에 뒀다(t091 정정 노트 1–3) ② 승인 시험 파일 변경이 사전 지정 diff(D8)로 닫힌다 — 빌더가 승인 파일을 열어 고칠 일이 0이다 ③ 새 파일은 gateway를 형이 있는 정적 import로 받는다(시험의 `GatewayModule = any` — 시험:111 — 공백을 Q3 관문이 덮는다). 대가: 하네스 사본 한 벌(원본은 불변 입력이라 사본이 원본과 어긋나 갈 일은 없다 — 사본의 `run` 세 불변식은 자기 시험 gw-hs-1–3이 고정하고(판정 R-11 · 〔A-10 ③〕 · 〔B-12〕) 렌즈 C가 사본 전체를 원본의 같은 이름과 한 번 대조한다 — F-7). 선택지 표는 D9 머리. 비판 A · B 모두 (B)에 동의했다 | D9 · U-4 · §0-5 #28 |
| C-2 | 「G8-3 두 행」의 꼴 · 적용자 | G8-3 블록(시험:1555–:1590) **바로 뒤**에 `it.each` 두 행 블록 `G8-3b`를 **추가**한다(기존 줄 변경 0 · 삭제 0). 기존 표에 열을 더하는 꼴은 택하지 않는다(세 행의 튜플 · 콜백 서명이 바뀌고 제목 `[%s]`가 겹친다). fu:133 한 줄과 함께 **컨트롤러가 적용**한다(전문 = D8) — 빌더 지시문은 「승인 시험 파일 수정 0」 | t086 정정 노트 14(:1206 — 「T092 착수 때 시험 먼저 G8-3에 두 행을 더한다」) · 〔브리프 §2-3 · K-9〕. 결정 문서가 승인 시험 변경으로 적은 것은 Q3의 fu:133 한 줄뿐이다 — 「두 행」을 54줄짜리 `G8-3b` 블록으로 싣는 것은 이 설계의 실행 꼴이다(〔A-6〕 정정 · 〔92-7〕 · §0-5 #29) | D8 · 합격선 12 |
| C-3 | 어댑터 env 원천 | 핸들러 안에서 동기 `getCloudflareContext().env`를 읽어 7개 이름의 **문자열만** 고른다. 던지면 **`{}`**(`process.env`는 읽지 않는다). 대체 원천(`{}`)으로 만든 인스턴스는 보관하지 않는다. async 모드(`{async: true}`)는 쓰지 않는다. **`next.config.ts`에 dev 초기화(`initOpenNextCloudflareForDev`) 블록은 넣지 않는다(판정 R-4)** — `next dev`도 `next start`처럼 맥락이 없어 `{}`다(BFF는 404 · 503만 답한다). dev 초기화는 T081 「web 설정 묶음」이 넣는다(W-19 · §5-2) | 〔브리프 §3-3 · K-1〕 · OCF `dist/api/cloudflare-context.js`:31–:48(동기 — 없으면 던진다) · :52–:68(async — Node에서 Miniflare를 띄운다) · :100–:105(init 관문 = `globalThis.AsyncLocalStorage`뿐) · 〔VR1 R4 · M3〕. `{}`를 고른 까닭: `.env*` 값이 Node 경로로 BFF에 닿을 길을 구조로 막는다(t091 C-24) · h-8은 어느 쪽이든 404. 대가: `next start` · `next dev`의 BFF는 404 · 503 · logout 앞 갈래만 답한다 → 기능 실측은 탐침 사본(D11). 실측(비판 B 탐침 P5 — 측정 전용): `next start`에서 맥락은 없고 `process.env`에는 서버 env의 이름이 보인다. dev 초기화를 뺀 까닭(판정 R-4 · 〔B-9〕): t086:778의 VD-T092-2 범위가 원래 `next start` · OpenNext preview뿐이다 · T092는 로그인 흐름을 못 재므로 지금 얻는 것이 env 원천 관찰 하나다 · 넣으면 그 뒤의 모든 `next dev`가 workerd를 띄우고 `.dev.vars`를 적재하는데 Windows에서의 그 동작을 볼 사람이 없다(빌더는 `next dev` 금지 · 측정은 Linux) | D5 · ad-1 · ad-2 · VD-T092-2 · W-5 · W-19 · §0-5 #27 · #30 |
| C-4 | 어댑터 fetch 꼴(**필수** — N1) | `deps.fetch(req)` = `fetch(req.url, init)`. `init`은 호출마다 새 객체 리터럴: `method` · `headers`(쌍 배열) · `redirect` · `signal` · (GET · HEAD가 아니면) `body: await req.text()`(문자열) · (`req.cache === 'no-store'`일 때만) `cache`. `fetch(req)` · `body: req.body`(스트림)는 금지 | Next가 route handler 안 `fetch(Request)`를 다시 조립해 POST 본문이 chunked로 나간다(NX `dist/server/lib/patch-fetch.js`:646–:673 · 〔브리프 §3-4 2〕 실행: Request 그대로 `content-length: 49` → 재조립 `transfer-encoding: chunked` → 문자열 본문 `content-length: 49`). identity-admin(gunicorn gthread + Django WSGI)은 길이 없는 본문을 0바이트로 읽는다(〔브리프 §3-4 3〕) → `/sessions/revoke`가 400 → logout 503 | D5 · ad-3 · ad-4 · VD-T092-7 · U-2 |
| C-5 | gateway 인스턴스 | 모듈 범위 지연 싱글턴(어댑터 모듈 안 `let`) — 7라우트가 같은 어댑터 모듈을 import한다. `globalThis[Symbol.for(…)]` 보관은 쓰지 않는다(dev HMR 뒤 옛 클로저가 남을 수 있다 — 추론). VD-T092-9가 「라우트마다 인스턴스가 따로」로 나오면 그때 `globalThis` 꼴로 바꾼다(컨트롤러) | 〔브리프 §3-2 11 · K-3〕 · T091 산출 `.next/server/chunks/[turbopack]_runtime.js`:752 `moduleCache`. `next start`(Windows · Turbopack)에서는 라우트 사이 모듈 인스턴스 공유를 확인했다 — 실측(비판 B 탐침 P5 — 측정 전용). OpenNext · workerd 몫은 CP-S S5가 구현 전에 쟀다 — preview에서 7라우트 × 2회 14요청에 생성 1(본 실행 149요청도 1) · `globalThis` 꼴 불필요(VD-T092-9) | D5 · ad-5 · ad-6 · VD-T092-9 |
| C-6 | 라우트 파일 꼴 | 파일마다 정확히: import 하나(어댑터) · `export const dynamic = 'force-dynamic'` · 같은 함수 하나를 표준 일곱 메서드(`GET` · `HEAD` · `OPTIONS` · `POST` · `PUT` · `PATCH` · `DELETE`) 이름으로 export. `runtime` · `revalidate` · `next/headers` · `next/server` · `cookies(` · `NextResponse` · Next `params` · `fetch(` · `process.env` · `console.` 0 | 〔브리프 K-4 · Q5 d〕 · ADR 0004:28 · OCF `dist/cli/build/bundle-server.js`:79–:80(edge runtime = 빈 shim) · NX `dist/server/route-modules/app-route/helpers/auto-implement-methods.js`:39–:45(HEAD를 export하지 않으면 GET 핸들러가 돈다 — 실측 판독) · rt-4 선례(`apps/web/tests/root-route.test.ts`) | D5 · rf-1–rf-6 · W-10 |
| C-7 | deps 구성(어댑터) | `now` = `Date.now` · `randomBytes(n)` = `crypto.getRandomValues(new Uint8Array(n))` · `sample` = 10%(계약 :71) · `log` = `console.log(line)` | 시험:17–:21 · 계약 :128(「gateway는 주입된 로그 함수 하나로만」 — `console`은 어댑터에만) | D5 · ad-8 |
| C-8 | gateway 내부 규율 | ① 상류 `Request`를 만들 때마다 새 init 리터럴(동결 · 공유 상수 0 — OpenNext `CustomRequest`가 호출자의 init을 고친다: OCF `dist/cli/templates/init.js`:55–:66) ② 상류 본문은 3 s 창 안에서 끝까지 읽고(**1 MiB 상한** — 넘으면 꼴 오류) 응답은 고정 본문으로 만든다 — `new Response(<상류>.body …)` 꼴의 스트림 중계 0(첫 청크 전 오류가 `x-request-id` · `x-content-type-options` 없음 · problem 아님 · 본문 0인 500이 된다(preview는 OpenNext `cache-control`만 붙는다) — OAWS `dist/http/openNextResponse.js`:291–:323 · CP-S S14 확인: preview 그 꼴의 500 · `next start` 응답 없음 · G-7) ③ 본문 읽기는 abort와 함께 끝난다(런타임이 abort로 본문 읽기를 끊지 않아도 3 s에 끝나게 — VD-T092-6) · 진 쪽 promise에 빈 catch(unhandled rejection 0) ④ 복호 전에 접두 · 조각 수 · 보호 헤더(키 집합 · 값)를 먼저 본다 + `maxDecompressedLength: 0` ⑤ isolate 캐시에는 문자열 · 수 · 불리언만(스트림 · Response · promise 0) · 두 캐시 모두 항목 수 상한을 둔다(내부 모듈 `bff/cache.ts` — C-27 · 판정 R-14) ⑥ 맥락의 `upstream`은 종류와 ms를 **함께** 한 번에 적는다(반쪽 상태 0 — 방어선의 로그 줄이 그 짝을 그대로 쓴다) ⑦ 응답을 돌려준 뒤로 남는 promise 0 — 상류 호출 · 본문 읽기는 모두 응답 전에 끝낸다(workerd에서는 응답 뒤 등록 없이 남긴 fetch가 상류에 닿지 않았다 — CP-S S12 · F-19) | 〔브리프 §3-1 · §3-2 7 · §3-4 6 · 11 · K-6〕 · jose@6.2.18 `dist/webapi/lib/jwe_decrypt.js`:72–:76 · :149–:156 · `.superpowers/t092/evidence/r0/jose-interop.log`(jose는 `kid` 추가 · 다른 `typ`을 스스로 거부하지 않는다 — `kidHeader: ok` · `typOther: ok`) | D4 · sg-2 · gw-rq-1 · gw-px-5 · cc-1–cc-4 · gw-rj-1–5 |
| C-9 | 키 16진 대소문자 | `SESSION_ENCRYPTION_KEY`는 대소문자 무관(같은 32바이트). 운영 생성은 소문자(`openssl rand -hex 32` — 계약 :16) | 계약 :16 「16진 64자」 문면 · pwsh `[Convert]::ToHexString`은 대문자를 낸다(〔브리프 §4-2〕 실행) — 대문자 거부는 운영 실수 하나로 전 라우트 503 | D4 · gw-env-1 · §4-2 |
| C-10 | `node:` 내장 | gateway 쪽(`src/lib/gateway.ts` · `src/lib/bff/**`)은 `node:*`를 import하지 않는다 — 전역 Web Crypto(`crypto.subtle` · `getRandomValues` · `randomUUID`)와 jose만. CSRF 비교는 길이 확인 뒤 고정 길이 XOR 누적(순수 JS) | 〔브리프 K-8〕(선택지: `node:crypto` `timingSafeEqual`). 택하지 않은 까닭: 이중 제출 CSRF 비교의 시간 부채널은 교차 출처에서 닿지 않는다(커스텀 헤더 → 프리플라이트 → 404 · ACAO 0) · Node 내장을 들이면 이식 표면이 는다 | D4 · sg-3 |
| C-11 | run-all 슬롯 · 문서 | `1b2a8. web-scaffold`의 명령을 `exec vitest run --exclude "scripts/**"`로 넓힌다(슬롯 이름은 그대로 — T093이 전체 `test`로 다시 넓힐 때 이름을 정한다). AGENTS.md:56 · :58 · :59(+ KR) 정리. e2e/README.md · e2e.md의 「until T091」 문구는 T093 몫 그대로 | 〔브리프 §2-8 · K-10〕 · 실측: `--exclude "scripts/**"` → `Test Files  1 failed \| 11 passed (12)`(bundle-budget만 빠진다 — `.superpowers/t092/evidence/r0/web-exclude-scripts.log`) · vitest@5.0.5 `dist/chunks/cac.CLrZKo1g.js`:1098–:1102(「Additional file globs to be excluded」) | D12 · §4-2 |
| C-12 | jose 근거 문구(t091 C-16) · `.dev.vars` 문구 | VD-T089-5(M1) 실측 뒤 계약 :136 · 규칙 :16 · `next.config.ts` 주석을 사실대로 고친다(`serverExternalPackages: ['jose']` 유지 · nc-2 바늘 `지우지 않는다` · 안내 URL · `OpenNext esbuild` 유지 · 규칙의 「NEVER remove」 유지). **CP-S S1로 확정한 사실**(F-19): jose 6.2.18 exports 조건 = `types` · `default`뿐 · Turbopack은 jose를 외부 이름 `jose-<hash>`로 남기고 `.next/node_modules/jose-<hash>` 링크로 푼다 → OpenNext esbuild가 그 링크를 따라 jose `dist/webapi`를 `handler.mjs`에 넣는다 · 업로드는 `worker.js` 하나(외부 jose import · require 0) · workerd 봉인 왕복 성공. 설정을 빼도 Turbopack이 jose를 묶어 동작은 한다(gzip −25,100 B · 오류 클래스 이름 축약 — 기록만 · 설정은 그대로). 「jose 5.x의 꼴」 설명은 추론이라 문장에 넣지 않는다(〔VR2 정정 6〕). 계약 로컬 행 · 규칙 「Logging and masking」에 「로컬 비밀 = `apps/web/.dev.vars`만 · `.env*` 금지」. **로컬 비밀 파일 이름의 정본은 `apps/web/.dev.vars` 하나다**(판정 R-14 · 〔A-9〕) — 「env를 고르면 wrangler가 `.dev.vars.<env>`를 앞세운다(4.168.0 소스 판독 — WR `wrangler-dist/cli.js`:72562 · CP-S S2 실측: 둘이 있으면 `.dev.vars.<env>` 하나만 읽고 합치지 않는다 · 둘 다 없으면 `.env*`를 읽는다 · 읽은 값은 같은 이름의 vars를 덮는다 — :72501–:72567)」를 한 구절로 적고, 측정(§3 CP)도 같은 이름을 쓴다(CP-S의 주 실행이 `.dev.vars.preview`를 쓴 까닭과 정본 꼴 `pv-dv`는 §3 「CP-S 결과」). 계약 로컬 행은 dev 초기화가 아직 없다는 사실에 맞춰 문구만 고친다(판정 R-4) | 〔브리프 §3-1 · K-11〕 · registry.npmjs.org/jose(6.2.18 exports 조건 = `types` · `default`뿐 — 2026-12-01 조회) · t091:106 · :1249–:1250 | §4-2 · VD-T089-5 · W-14 |
| C-13 | isolate 안 single-flight(VD-T092-1) | **T092는 두지 않는다 — 측정만 한다**(같은 isolate 동시 요청 둘 → refresh 호출 수 · 다른 요청 맥락의 진행 중 promise를 기다릴 수 있는지 — 뒤의 것은 CP-S S12가 앞당겨 닫았다). 완화는 클라이언트 규약 ①(SP-2 UI) + Authentik 쪽 설정(`refresh_token_threshold` 등 — 값 · 효과는 T080 블루프린트 · T081 VD-T089-12와 함께)으로 미룬다. 〔브리프 K-12〕는 「M8 · M13 뒤 정한다」였다 — 이 결정은 측정 전에 「T092에서는 구현하지 않는다」를 먼저 못박는다(측정 전 확정 — 〔92-14〕). t073:2315가 T092에 맡긴 몫(동시 refresh 둘째 `invalid_grant`의 Workers 캡처 · 완화 `refresh_token_threshold` 결정)은 라이브 Authentik이 있어야 하므로 T081로 간다(W-6) | workerd는 한 요청의 I/O 객체를 다른 요청이 쓰는 것을 막는다(〔브리프 §3-4 11〕 — 진행 중 promise 공유는 문서가 다루지 않는다). CP-S S12(2026-12-01 — 「가능성 판단 자료」를 앞당겨 닫음 · F-19): workerd에서 다른 요청이 기다릴 수 있는 것은 데이터 promise뿐이고(시작 요청이 살아 있을 때), Response 본문은 다른 요청에서 읽지 못하며(「Cannot perform I/O on behalf of a different request」), 끝난 요청의 promise는 대기 쪽에서 바로 거부된다 — single-flight를 둔다면 데이터만 나누고 시작 요청을 살려 둬야 한다(T081 뒤 재검토의 자료) · promise를 나누지 않는 직렬화는 회전된 refresh 토큰을 isolate 메모리에 두어야 한다(계약의 캐시 둘 밖 — 계약 변경) · isolate 사이 경합은 BFF single-flight로 못 막는다 · SP-1에는 UI가 없어(Q4) 브라우저의 동시 BFF 요청이 없다 | VD-T092-1 · W-6 · 〔92-14〕 · §5-1 위험 R-4 · §5-3 T081 · §0-5 #31 |
| C-14 | 요청 origin · `x-forwarded-host` | gateway는 `new URL(request.url).origin`만 쓴다(요청 헤더 0). 진입 래퍼는 두지 않는다 — 소스상 OpenNext 미들웨어 단계가 클라이언트 `x-forwarded-host`를 실제 Host로 덮는다. 런타임 확인은 VD-T092-5 — CP-S S3: preview는 클라이언트 `x-forwarded-host`를 Host 값으로 덮고 `X-Forwarded-*` · `Forwarded`로는 origin이 바뀌지 않았다. 다만 클라이언트 `Host`(포트 포함)가 origin이 된다 — 로컬 서버의 Host 라우팅이라 기록이고(사용자 결정 U-3 (A)), 운영 origin은 이 Worker의 커스텀 도메인뿐 · 마지막 방어선은 Authentik 등록 주소다(계약 :15 · :41). gateway 수준 적대 헤더 사례(login · callback `redirect_uri` · `return_to` 해석 origin)를 새로 둔다 | 〔VR1 R1〕(OAWS `dist/overrides/converters/edge.js`:41–:48 · NX `dist/server/next-server.js`:1304) · 〔브리프 §2-5 6 · K-13〕 · t086 정정 노트 17 · CP-S S3 | gw-or-1–3 · VD-T092-5 · U-3 |
| C-15 | `@opennextjs/cloudflare` 자리 | devDependencies 그대로(어댑터의 `getCloudflareContext` 값 import는 빌드 때 번들된다 — CP-S S1 · S2: 같은 import를 둔 대역 구성의 OpenNext 빌드가 성공했고 preview에서 맥락을 읽었다 · ⑨ VD-T092-10에서 다시 본다). 옮기면 pk-3 기대가 바뀐다 | cfg:88 · :91–:100 · 〔브리프 K-14〕 | D3 · pk-3 |
| C-16 | 원문 규율(gateway 쪽 · 어댑터 · 라우트) | ① 정규식 리터럴은 `const NAME = /…/` 꼴로만 둔다(`)` · `}` 바로 뒤에 두지 않는다 — bd-2 스캐너가 나눗셈으로 읽는다 · `/*`가 든 정규식 0) ② gateway 쪽 원문(주석 포함)에 금지 토큰 0: `console.` · `process.` · `Date.now` · `Math.random` · `AbortSignal.timeout` · `globalThis.fetch` · `next/` · `@opennextjs/` · `node:` + (판정 R-14 · 〔B-18 ①〕) 맨 `fetch(`(바로 앞 글자가 `.`도 식별자 글자도 아닌 것 — `deps.fetch(`는 허용) · 인자 없는 `new Date()` · `performance.now` · `setInterval` · 전역 `Buffer`(낱말 경계 — `ArrayBuffer`는 아니다) ③ import 허용 목록: gateway 쪽 = `jose` + 자기 상대 경로 / 어댑터 = `@opennextjs/cloudflare` + `./gateway` / 라우트 = 어댑터 하나. r1이 더한 어댑터 동작(C-26 — C-25는 확정에서 어댑터에 두지 않기로 했다: F-1)도 이 목록을 넓히지 않는다 | `apps/web/tests/boundary.test.ts`:19(남는 모호함) · :53–:56(범위) · 〔브리프 K-15〕 · rt-4 선례(원문 정적 판독). 다섯 토큰을 더한 까닭: 시계 · 통로 주입과 C-10(「Web API와 jose만」)을 비켜 가는 꼴이다 — `Buffer`는 `nodejs_compat` 덕에 Worker에서도 돌아 시험으로는 안 드러난다(추론 — 〔B-18〕) | sg-1–sg-5 · rf-3 |
| C-17 | 모듈 분할 | 공개 표면은 `src/lib/gateway.ts` 한 파일(T089 API 그대로 + `AUTHORIZE_SCOPE` + 형). 내부는 `src/lib/bff/*.ts`로 나눈다(D2 트리 — 설정 · 경로 판정 · 봉인 · 쿠키 · 응답 · 상류 · 세션 관문 · 라우트별 핸들러). 런타임 접점은 `src/lib/bff-adapter.ts` 하나. 파일 수 · 이름은 빌더가 보고하고 바꿀 수 있다 — `sg`는 글롭(`src/lib/gateway.ts` + `src/lib/bff/**/*.ts`)으로 본다. **이름과 export가 고정인 내부 파일은 둘이다**(시험이 직접 가리킨다): `bff/constants.ts`의 `AUTHORIZE_SCOPE` · `CACHE_MAX_ENTRIES`와 `bff/cache.ts`의 `createBoundedCache`(C-27) | plan.md:70 「src/lib/gateway.ts」 · 시험:113(`import("./gateway")`) · pg-7 범위 밖 자리(`src/lib/**` — `apps/web/tests/page.test.tsx`:97–:100) | D2 · D4 · W-18 · §0-5 #32 |
| C-18 | 로컬 헤더 판정 | `next start`에서 잰 응답 헤더 이름 집합은 `vary` · `content-encoding` · `transfer-encoding`을 빼고 hd 표와 대조한다(N2). `date` · `connection` · `keep-alive`는 Node 서버가 붙이는 전송 헤더로 따로 적는다. OpenNext preview도 같은 셋(+ `connection`)을 빼고 대조한다 — CP-S S8(F-19): 런타임 몫 이름 = preview `connection` · `transfer-encoding` · `vary` / `next start`는 + `date` · Next가 모든 BFF 응답에 `vary`(라우터 헤더 넷 — `rsc` · `next-router-state-tree` · `next-router-prefetch` · `next-router-segment-prefetch` · `next start`는 + `accept-encoding`)를 붙인다 · BFF 응답은 `content-length` 없이 chunked(204 · HEAD 밖) · `accept-encoding`이 있으면 gzip(preview의 BFF 404 problem 한 꼴만 압축 안 됨) · preview에서만 BFF 404 · 500의 `cache-control`이 바뀐다(계약 :74) | 〔브리프 §3-2 6 · N2〕(Route Handler 응답은 크기와 무관하게 gzip — 실행) · CP-S S8 | D11 · VD-T092-3 · §4-2 계약 :74 |
| C-19 | 계약 빈틈 추가 닫음(Q5 a–j 밖 — 항목마다 성격이 다르다: 근거 칸 · 사용자에게 알리는 표는 §0-5 · 문장은 §4-2 · 선적용) | **k** 메서드 404의 자리: 비프록시 여섯 핸들러도 계약 메서드 판정이 맨 앞(설정 무효 · 쿠키보다 먼저) · 메서드 404는 `Set-Cookie` 0 · `x-end-session-url` 0 · 상류 0(callback의 pkce 삭제도 0) / **l**(판정 R-1) logout 본문 = **원문 바이트**로 판정한다: 0바이트면 「없음」(공백만 있는 본문은 400) · 1,024바이트를 넘으면 400 · 그 밖에는 전체가 고정 문법 하나(D4-9 아래 정규식 — 토큰 `{` · `"all_devices"` · `:` · `true`/`false` · `}`와 토큰 **사이**와 본문 앞뒤의 JSON 공백 space · tab · LF · CR만 — F-4)에 맞아야 한다. 토큰 안의 공백 · 중복 키 · 이스케이프된 키 · BOM · 비ASCII 바이트 · 뒤 글자는 문법 밖이라 400이다(`.text()`의 BOM 제거에 기대지 않는다). 본문을 읽다 난 오류(스트림 오류 · 끊김)도 400 `invalid_request` · 상류 0 · `Set-Cookie` 0이다(F-15 — 계약 :41 「그 밖」의 읽기). 범위(이 기기 · 모든 기기)는 잡힌 낱말로만 정한다 / **m** CSRF 쿠키 = 소문자 16진 32자 하나(대문자 · 같은 이름 둘 이상 = 없는 것 → 403) · refresh는 세션 쿠키 판정이 CSRF보다 먼저(계약 :51) / **n** 회전 응답의 `__Host-jt_csrf` = 들어온 값이 유효 꼴이면 그 값, 아니면 새 값 / **o** 상류 본문 상한 1 MiB(C-8 ②) / **p** 프록시 미디어 타입 = 매개 변수를 뺀 값을 소문자로 바꿔 정확 일치 · `content-type`은 원문 그대로 옮긴다 · (판정 R-2) 본문을 실을 수 없는 상태 204 · 205는 미디어 타입과 무관하게 「그 밖」(503 + 회전 쿠키)이다 / **q** health: 상류 미디어 타입이 `application/json`이 아니면 503 · `checks` 항목은 `status` ∈ {`ok`, `fail`}이고 `latency_ms`가 0 이상 유한한 수일 때만 · `checks`가 객체가 아니면 `{}` / **r** callback: `refresh_token`이 비지 않은 문자열이 아니면 503 · `email` · `name`은 비지 않은 문자열일 때만 싣는다 · `aud`는 문자열 또는 문자열 배열 / **s** 폐기 확인 캐시 = active · inactive 판정 모두 2 s / **t**(판정 R-2) 최종 방어선: 핸들러의 예기치 못한 예외 → 503 `upstream_unavailable` · 로그 한 줄(error) · 쿠키는 **그 라우트의 닫는 꼴** — callback(계약 메서드 요청) = pkce 삭제 · logout(검사 ①–③ 통과 뒤) = 두 쿠키 삭제 + (종료 설정이 유효하면) `x-end-session-url` · 그 요청에서 refresh(refresh 라우트 · 프록시 안의 refresh)가 이미 회전했으면(logout 밖) 새 두 쿠키 · 그 밖 = 쿠키 없음(D4-6). 닫는 꼴은 정상 응답과 한 자리다 — callback · logout의 쿠키 삭제는 정상 응답 · 방어선 모두 맥락의 `closing` 한 값에서 나온다(`respond`가 싣는다 · G-3). 방어선은 전함수다 — 요청 맥락이 없어도 라우트 이름과 메서드로 같은 꼴을 정하고(callback `GET` = pkce 삭제), 로그는 어떤 경우에도 정확히 한 줄이다(F-6). gateway 밖(어댑터)의 예외는 C-26 / **u** 키 16진 대소문자 무관(C-9) / **v** 계약 :16의 「출력 가능 ASCII」를 `!`–`~`(공백 · 줄바꿈 없음)로 풀어 적는다 | 〔브리프 §2-5 B · C〕의 빈틈 5(p) · 9(r) · 11(m) · 12(l) · 13(q) · 17(k). **항목별 성격**(판정 R-3 · 〔A-2〕 — r0의 「모두 닫힌 쪽」은 사실이 아니었다): **닫힘**(그 밖은 거부) = k · m · o · p · q · r의 `refresh_token` 필수 · l(판정 R-1의 문법으로 고친 뒤) / **읽기**(계약 문면의 풀이) = s(계약 :78 「결과를 2 s 캐시」) · r의 `aud` 배열(OIDC Core의 `aud`는 문자열 또는 배열) · v(계약 :57이 스스로 쓴 괄호 정의 `!`–`~`) · l의 본문 읽기 오류(계약 :41 「그 밖」 — F-15) / **강제**(고를 여지가 없다) = n(hd `rotated` 꼴이 두 쿠키를 요구하는데 실을 「같은 값」이 없다) · t(슬러그 여덟 안에서 답해야 하고, 닫는 꼴은 계약 :25 · :40 · :41 · :45가 이미 정한 쿠키 규칙을 따른 것이다) / **위임된 선택** = u(〔브리프 K-7〕 — 결정 문서 :24가 컨트롤러 몫으로 줬다 · 여는 쪽이다) / **남는 선택** = r의 `email` · `name`(권고 = 비지 않은 문자열일 때만 싣고 그 밖은 없는 것으로 본다 — 계약 :23 「있을 때만 싣는다」 · :29 「선택」 · :40의 ID 토큰 검사 목록 밖 · 꼴 밖 값을 그대로 실으면 다음 요청에서 무효 쿠키가 된다. 대안 = 503). 사용자에게는 **설계 확정 보고(계약 선적용 Ⓒ 전)** 에 §0-5 표로 알리고 이견 항목만 받는다 — 마감 보고로 미루지 않는다. T089 사례와 충돌 0(D14). **닫지 않는 것**: 빈틈 14(교환 응답의 `issued_token_type` · `token_type`)는 보지 않는다(계약이 요구하지 않는다 — 기록) · 빈틈 15(세션 쿠키 4,096 상한)는 D-9로 미룬다(T081 실측 뒤 사용자 결정) · 빈틈 10(single-flight)은 C-13 | D6 · D9 · §4-2 · §0-5 #1–#13 · #15 · #16 · #34 · 〔92-9〕 |
| C-20 | 실측의 꼴 · 순서 · 망 | 제품 그대로(E2 `next start` · E4 OpenNext preview)와 **탐침 변형**(사본 한정 — 어댑터의 env 원천을 가짜 env로, 상류 origin을 루프백 http 가짜 상류로 사상) 둘로 잰다. 로그인 흐름(Authentik) · `/api/health` 200은 재지 않는다. **순서(판정 R-5)**: OpenNext · workerd의 멈춤 조건은 구현 뒤가 아니라 **설계 확정 전 컨트롤러 스파이크 CP-S**(대역 gateway + D5의 어댑터 · 라우트 꼴)가 먼저 재고, 구현 뒤의 ⑨는 「구현을 끼운 재확인」이다. **망(판정 R-6)**: 사본의 wrangler vars 두 URL을 RFC 2606 이름으로 바꾸는 치환을 CP-0으로 올리고 그 뒤의 모든 사본은 치환본에서만 만든다 · 설치(CP-1) 밖의 모든 컨테이너 단계는 `--network none`으로 돌리고 요청은 컨테이너 안 루프백으로 보낸다(예외 = Windows `site` 한 건 — 상류를 부르는 갈래 0). 안 되면 사유를 적고 bridge 꼴로 돌아간다(VD-T092-15) | 〔브리프 §3-6〕 · validateEnv가 두 URL에 https를 요구한다(시험:2732 · :2735) — 로컬 가짜 상류는 TLS 신뢰가 없으므로 사상으로 푼다. 〔B-10〕: r0의 멈춤 조건 다섯은 모두 gateway 논리와 무관한 런타임 사실인데 구현이 끝난 뒤에야 쟀다 — 어긋나면 어댑터 · 인스턴스 꼴 · 설치 구성까지 되돌아간다. 〔B-5〕: 「라이브 호출 0」이 이름 약속(RFC 2606)과 손 순서에 기댔다 — 망을 끊어 구조로 만든다. Node 쪽 전제는 비판 B 탐침 P5로 이미 닫혔고(문자열 본문 = `content-length` · 모듈 공유 · 맥락 없음 → 대체 원천 · jose 외부 패키지 해석 · 일곱 메서드 export 빌드), 남은 것은 OpenNext · workerd뿐이다 | D11 · D13 · §3 CP-S · CP |
| C-21 | ulid | 설치하지 않는다(Q2). 계약 :134 · 규칙 :15의 「허용 의존성 … `ulid`」 문구는 그대로 둔다(허용 ≠ 필수). pk-3의 ulid 금지는 유지 — 쓰게 되면 시험 먼저 | 결정 문서 :12 · cfg:222–:230 | D3 · W-2 |
| C-22 | 승인 시험 불변 확인 | 수와 바이트 둘 다 본다(판정 R-11 · R-14 · 〔A-5 ②〕 · 〔B-16〕). ① 커밋 전 `git diff --numstat HEAD -- apps/web/src/lib/gateway.test.ts` = 정확히 `54 0` · `apps/web/src/lib/__tests__/fake-upstream.ts` = 정확히 `1 1` ② Ⓟ에서 D8 ① ②를 적용한 직후의 `git diff HEAD -- <그 두 파일>`을 사전 지정 패치로 `.superpowers/t092/evidence/prespec/approved-tests.patch`에 두고 그 sha256을 build-notes에 적는다 — 커밋 ③ 전에 같은 명령의 출력 sha256이 그 값과 같아야 한다(블록 안을 고치면 수가 같아도 걸린다) ③ 그 밖 `apps/web/src/lib/__tests__/**` · `e2e/**` · `apps/web/scripts/bundle-budget.test.mjs` diff 0 | 헌법 II · 결정 문서 Q3(fu:133) · t086 정정 노트 14(G8-3 두 행) | 합격선 12 · D8 · D13 Ⓟ |
| C-23 | 코드 교환 `invalid_grant`의 가림(Q5 a 주의) | 로그 키는 늘리지 않는다(9개 고정). 대신 계약 문장에 서명을 적는다: 요청 줄에서 `route` = `/api/auth/callback` · `status` 400 · `upstream` = `authentik`이면 「토큰 엔드포인트가 `invalid_grant`로 답했다」다(그 밖의 callback 400은 상류 호출 전이라 `upstream: null`) — 되풀이되면 인가 요청과 토큰 요청의 `redirect_uri` 불일치 · PKCE 검증 실패 · code 재사용을 본다(RFC 6749 §5.2 · RFC 7636 §4.6대로라면 셋 다 `invalid_grant`다 — 추론 · Authentik 실측 = T081 · 〔A-8 ①〕) | 결정 문서 :15 「설계에서 로그 꼴로 보완 검토」 · 계약 :128(9키) | §4-2 · gw-cb-1 |
| C-24 | 커밋 수 | 셋 — ① 설계 확정(+ build-notes 「## T092」 머리 + settings.json deny) ② ⓪ 기반(jose + lock + pk-3) ③ feat T092(전부). 형 검사 관문(Q3)은 ③에 든다. **「계약 선적용」을 별도 커밋으로 떼지 않는다**(〔A-11 ⑤〕는 받지 않는다 — 판정 R-14: 과제당 커밋 하나 관례). 「계약 먼저」는 작업 순서(Ⓒ가 빌더 조각 앞) + build-notes 기록 + Ⓒ 직후 세 파일의 sha256(〔B-16〕 — D13)으로 남긴다 | t091 D17 · 결정 문서 「다음」 · 판정 R-14 | D13 |
| C-25 | 끊긴 요청의 처리(r1 — 판정 R-7 · **확정에서 바꿈 — F-1**) | **어댑터는 `ctx.waitUntil`을 등록하지 않는다(두지 않는다).** OpenNext의 필수 래퍼 `cloudflare-node`가 Next 핸들러 전체를 이미 `ctx.waitUntil`에 올린다(`apps/web/open-next.config.ts`에 `cloudflare.dangerousDisableConfigValidation`을 두지 않고 래퍼 키를 덮지 않는다 — 그 플래그가 래퍼 강제를 푼다 · 시험은 더하지 않는다: 렌즈 C가 원문을 보고 배포 꼴 `waitUntil`은 T093 M14가 잰다 · G-9) — 어댑터가 같은 등록을 또 두면 효과 없는 코드라 시험할 수 없다(시험 0 · 변이 0). 그래서 클라이언트가 응답 전에 끊겨도 logout은 끝까지 돈다(로컬 실측 · 배포 꼴 확인 = T093 M14 · `waitUntil` 상한 30 s ≥ logout 최대 15 s). gateway API · T089에는 영향이 없다 | OAWS 4.2.1 `dist/overrides/wrappers/cloudflare-node.js`:90–:93(`ctx.waitUntil(handler(internalEvent, …))`) · 기본 래퍼 = OCF `dist/api/config.js`:13(`wrapper: "cloudflare-node"` — `apps/web/open-next.config.ts`의 `defineCloudflareConfig`) · 다른 래퍼면 설정 오류로 멈춘다 = OCF `dist/cli/build/utils/ensure-cf-config.js`:12 · :32(래퍼 강제 — 단 `cloudflare.dangerousDisableConfigValidation`이 있으면 경고만 내고 돌아가 강제가 풀린다: 같은 파일 :58–:62 · 〔VFA-3〕). CP-S S10(0.2 s에 끊은 요청 · 상류 1 s × 4): r1 어댑터(등록 있음 · `pv`) · 등록 없음(`pv-nowu`) · 순수 workerd(`pure`) · `next start` 모두 상류 4/4 — 로컬에서 등록 여부로 갈리지 않는다. workerd는 끊겨도 `request.signal`을 abort하지 않고 Node는 한다(S10). r1의 판정 R-7은 「OpenNext는 본 처리를 waitUntil에 올리지 않는다(OCF `dist/cli/templates/worker.js`:16–:41)」는 전제였다 — `worker.js`가 부르는 핸들러를 그 래퍼가 만든다는 점을 놓쳤다(〔VA-1〕). Workers 문서(2026-12-01 조회 — 〔B-6〕: `ctx.waitUntil()`은 응답 뒤 또는 클라이언트가 끊긴 뒤 최대 30 s 실행을 늘린다)는 그대로다. 남는 것: 끊긴 요청의 응답 헤더(쿠키 삭제 · 회전 쿠키)는 브라우저에 닿지 않는다 — 위험 R-27 · R-29. OpenNext 판을 올리면 래퍼의 등록을 다시 확인한다 — 위험 R-32 | D5 · VD-T092-14 · §4-2 계약 :41 · 규칙 새 불릿 · §0-5 #18 · 위험 R-19 · R-32 |
| C-26 | 어댑터의 마지막 방어선(r1 — 판정 R-14 · 〔B-18 ②〕) | `bffRoute`가 돌려주는 함수 전체를 try/catch로 감싼다 — gateway 생성의 동기 예외 · 핸들러 promise의 거부(= gateway 자신의 방어선까지 실패한 이중 결함)를 프레임워크의 빈 500 대신 **계약 꼴 503**으로 답한다. **자기 완결 꼴**이다: ① 응답 = 503 `application/problem+json` · 본문 키 정확히 {`type`, `title`, `status`, `instance`, `request_id`}(`detail`은 계약 :123이 「선택」이라 싣지 않는다) · 공통 응답 헤더 셋(`cache-control: no-store` · `x-content-type-options: nosniff` · `x-request-id` = `crypto.randomUUID()`) · 쿠키 없음(어댑터는 닫는 꼴을 모른다) ② 로그 = 요청 줄 한 줄 · 키 9 정확 — `level` `error` · `status` 503 · `upstream` · `upstream_ms` · `exchange_result` `null` · `route` = 어댑터 안 고정 표(라우트 이름 → 템플릿 일곱) · `trace_id` = `crypto.randomUUID()`에서 `-`를 뺀 32자(0이 아니다) · `ts` = `new Date().toISOString()` ③ 오류 객체 · 요청 헤더 · env는 읽지 않는다(값 0) | **공개 표면과 import 허용 목록(C-16 ③)을 넓히지 않는 쪽**을 골랐다. 대안 (a) gateway가 방어선 응답 함수를 export — 응답 · 로그가 한 곳에서 나와 리터럴 중복이 없지만 공개 표면이 늘고, 무엇보다 **마지막 방어선이 방금 실패한 모듈을 다시 부르게 된다**. 대안 (b) 요청 줄 대신 별도 사건 줄(`event`) — 계약 :128 「요청마다 정확히 한 줄 · 9키」에 예외가 하나 더 는다. 고른 꼴의 대가 = 어댑터에 리터럴 중복(problem `type` · `title` · 라우트 템플릿 일곱) → ad-12가 실제 gateway의 같은 라우트 503(응답 · 로그)과 대조해 어긋나면 빨강이다. 실측(비판 B 탐침 P5 — 측정 전용): 던지는 라우트는 500 · 헤더 `connection` · `date` · `transfer-encoding` · `vary` · 본문 0 · 서버 로그에 오류 문구. CP-S S14(F-19): try/catch가 있으면 동기 throw · 비동기 거부 · POST 동기 throw 모두 두 런타임에서 503 problem(95 B · B 헤더 · `no-store`) · 없으면 preview · `next start` 모두 `x-request-id` · `x-content-type-options` 없음 · problem 아님 · 본문 0인 500(preview는 OpenNext `cache-control`만 붙는다 · G-7) | D5 · ad-12 · ad-13 · VD-T092-16 · §4-2 계약 :123 · §0-5 #14 |
| C-27 | 캐시 모듈 · 항목 상한의 주입 자리(r1 — 판정 R-14 · 〔A-10 ①〕 · 〔B-13 ②〕) | 두 isolate 캐시는 내부 모듈 `bff/cache.ts`의 `createBoundedCache<V>(limit)` 하나로만 만든다. 상한 값은 `bff/constants.ts`의 `CACHE_MAX_ENTRIES`(10,000)이고 **공장의 인자로만 흐른다** — `createGateway`의 서명(인자 둘)은 그대로다. 넣을 때 새 키이고 크기가 상한이면 만료 항목을 지우고, 그래도 상한이면 비운 뒤 넣는다(크기 ≤ 상한이 늘 성립 · 잃는 것은 재조회 한 번). 시험 없는 동작을 두지 않는다: 단위 사례 cc-1–cc-3은 작은 상한을 공장 인자로 주입하고, 배선 사례 cc-4는 상수 모듈을 대역으로 바꿔(`CACHE_MAX_ENTRIES` = 2) gateway를 다시 적재해 두 캐시가 모두 그 상한을 쓰는지 본다 | r0는 상한을 두되 사례 · 변이가 0이었다(시험 없는 동작). 뺄지 둘지는 판정 R-14가 「둔다」로 정했다 — isolate는 요청 수와 무관하게 오래 살 수 있고 키는 세션마다 늘어난다. 주입 자리를 `createGateway`의 셋째 인자로 두지 않은 까닭: 공개 표면(T089가 고정한 서명)을 넓히지 않는다 | D4-8 · cc-1–cc-4 · bm-47 · bm-48 |
| C-28 | 설정 무효 한 줄의 표식 꼴(r1 — 판정 R-14 · 〔A-10 ④〕 · 〔B-14〕) | Q5 h의 「isolate에서 처음 볼 때 이름만 한 줄」을 「**무효 이름 집합이 그 isolate에서 처음일 때** 한 줄」로 읽는다. 표식 = 모듈 범위 `Set<string>` · 키 = `validateEnv`가 낸 정렬된 이름 배열을 `,`로 이은 문자열(env 이름에는 `,`가 없다 · 서로 다른 집합은 많아야 127개라 상한이 필요 없다). 줄의 키 · 값은 Q5 h 그대로다(`ts` · `level` · `event` · `invalid` — 값 0) | 표식이 불리언 하나면 진단이 틀린다: 맥락 없이 `{}`로 이름 일곱을 한 번 찍은 뒤, 맥락이 생겨 실제로 하나만 빠져 있어도 다시 찍지 않는다. T092에는 dev 초기화가 없어 이 경합이 지금은 나지 않지만(판정 R-4), T081이 초기화를 넣는 순간 난다 | D5 · ad-7 · §4-2 계약 :16 · :128 · 규칙 :42 · §0-5 #21 |

### 0-4. 문면 · plan · 앞 설계와의 차이 정정 기록(승인 문면은 고치지 않는다)

| W | 파일:줄 | 지금 문면 | 정해진 값 · 사실 | 근거 |
|---|---|---|---|---|
| W-1 | tasks.md:247 · docs/runbooks/vault-unseal.md:354(+ 〔브리프 §2-6 14〕가 든 tasks.md:124) | 「+ Workers Secrets(prod Worker: `wrangler secret put …`; preview Worker: `--env preview` …)」 · 「T092가 복사」 | T092는 넣지 않는다. 투입 = 그 Worker의 첫 배포(T093) 뒤 · client secret은 T081 뒤 운영자 블록. vault-unseal.md:354는 Vault **시드 자체**도 「이연(T077 · T092 — … T092가 복사)」로 둔다 — 시드가 이미 있다고 전제하지 않는다(〔A-4 d〕): 경로별 시드 담당(인계 제안 — 그 과제 설계가 확정) = `kv/{env}/web/session`(키 생성 · 시드 = T084 런북) · `kv/{env}/authentik/web-bff`(T081 — provider 생성 때) · `kv/{env}/access/web-bff`(T093 투입 블록의 앞 단계 · 운영자 stdin — 〔브리프 §5-3 5〕) | Q1 · 〔92-1〕 · §5-2 T081 · T084 · T093 |
| W-2 | t091:239 | T092 몫 「jose · ulid 설치」 | jose 6.2.18만 설치 · ulid 미설치 | Q2 · C-21 |
| W-3 | 계약 :41 · :57 · t091:101(C-11) · :1252 · :1289 · :1294 · t086:1000 | 클라이언트 규약 · `return_to` 인코딩 · 로그인 링크 · 로그아웃 조작 · pg-7 CSRF 읽기 예외를 T092에 | UI가 생기는 과제(SP-2 등). T092에는 표시 코드 변경 0 | Q4 · 〔92-8〕 |
| W-4 | t091:98(C-8) · :1248 · :1290 | vars `WEB_BFF_CLIENT_ID`를 「T092가 더한다」 | T081(provider 생성)에서 값 · vars · wc-7 · wc-8 · 계약 :15를 한 번에. 그때까지 배포 · 로컬 BFF는 설정 무효 503 | Q7 · 〔92-11〕 |
| W-5 | t086:778(VD-T092-2) | 「`getCloudflareContext` 실패 → `process.env`」 | 실패 → `{}`(`process.env`는 읽지 않는다) | C-3 · 〔92-13〕 |
| W-6 | t086:777(VD-T092-1) · t073:2315(같은 이름의 다른 정의 — 〔A-4 b〕) | t086: 「어긋나면: single-flight 구현 · 직렬화」 · t073: 「RFC 7009 응답이 계약대로이고 같은 쿠키의 동시 refresh는 둘째가 `invalid_grant`다 — Workers 런타임에서 캡처 — 동시 refresh 완화(`refresh_token_threshold`)를 T092가 정한다」 | T092는 로컬 workerd에서 **측정만** 한다(t086 정의) — 구현 여부는 T081(VD-T089-12) 뒤. t073 정의의 캡처와 완화 결정은 라이브 Authentik이 있어야 해서 T081로 간다(설정이 놓일 곳은 T080 블루프린트) | C-13 · 〔92-14〕 · §5-2 T080 · T081 |
| W-7 | tasks.md:247 · spec.md:263(FR-023) | 쿠키 `jt_session` | `__Host-jt_session`(접두 없는 이름은 읽지 않는다) — t086 B-6에서 정한 것의 재확인 | 계약 :23 · :27 |
| W-8 | tasks.md:247 | Vault `kv/prod/web/*` · `kv/prod/access/web-bff` | 계약 :13의 세 경로 `kv/{env}/web/session` · `kv/{env}/authentik/web-bff` · `kv/{env}/access/web-bff`(T093 블록이 읽는다) | 계약 :13 |
| W-9 | tasks.md:247 | `wrangler secret put` 뒤에 이름 넷 | wrangler 4.168.0은 키를 하나씩 받는다 — 네 번 부르거나 `secret bulk`(T093 블록 꼴) | 〔브리프 §2-6 3 · §4-2〕 |
| W-10 | tasks.md:247 | `dynamic='force-dynamic'`을 프록시 라우트에만 적음 | 7라우트 전부에 둔다 | ADR 0004:28 · C-6 · 〔92-3〕 |
| W-11 | 계약 :3 · :74 · tasks.md:247 「RFC 9457 오류」 | 「모든 응답」 · 「모든 BFF 응답」 | 표준 일곱 밖 메서드와 프레임워크 · 런타임이 핸들러 앞에서 답하는 응답(맞는 라우트 없음 · 빈 캐치올 · 끝 슬래시 · 겹친 슬래시 308 · 캐치올 자리의 깨진 퍼센트 500)은 BFF 응답 밖이다 — 상류 0 · `Set-Cookie` 0 · 공통 헤더 없음 · 상태는 런타임마다 다르다(F-10). 실측: 표준 밖 메서드 = preview(workerd) PROPFIND · QUERY · TRACE 400 · 모르는 토큰 501 / `next start` PROPFIND · QUERY · 모르는 토큰 400 · TRACE 500(`text/plain` · 서버 로그 한 줄) · TRACK · 소문자 메서드 = Node 파서 400(CP-S S7 · 비판 B 탐침 P5 — 측정 전용). OpenNext는 Worker에서 404 · 500의 `cache-control` 값을 바꾼다(CP-S S8) | Q5 d · e · F-10(판정 R-10 ②를 바꿈) · CP-S S7 · S8 · NX `dist/server/route-modules/app-route/module.js`:208–:213 · `dist/server/web/http.js`:26–:34 · OAWS `dist/utils/cacheHeaders.js`:34 · :51–:58 |
| W-12 | t086:485 ↔ 계약 :128 | 「설정 오류 이름 isolate 1회 로그」 ↔ 「요청마다 정확히 한 줄」 | 어댑터가 요청 줄과 별개로 한 줄(이름만 — 무효 이름 집합마다 처음 한 번 · C-28) | Q5 h · 〔92-17〕 |
| W-13 | 계약 :78 | 「이 fetch는 `cache: "no-store"`」 | gateway가 만드는 Request의 값이다. 배포 Worker에서는 OpenNext가 `cache` 옵션을 지운다 | Q5 f · OCF `dist/cli/templates/init.js`:48–:66(실측 판독) |
| W-14 | 규칙 :16 · 계약 :136 · `apps/web/next.config.ts`:13–:17 · docs/kr/rules/web_kr.md(같은 문장) | 「workerd 조건부 export를 가진 패키지」 | jose 6.2.18 exports 조건은 `types` · `default`뿐이다 — 문구는 VD-T089-5 뒤 사실대로. spec.md:270(FR-027) 「OpenNext가 요구하므로 유지」는 불변 문면이라 「OpenNext 안내가 목록에 둔다」로 읽는다 | C-12 · 〔VR1 R2〕 |
| W-15 | spec.md:125(US5 AC3) | 「`/api/health` … 200을 중계」 | T092 로컬에서는 재지 않는다 — 200은 설정 7개가 모두 유효할 때뿐이다(계약 :53 · 시험:2813–:2841). `WEB_BFF_CLIENT_ID`(T081) · Secrets(T093) · apex(T094) 뒤 T095가 잰다(h-7) | Q1 · Q7 · 〔92-19〕 |
| W-16 | t091:1292 · t091 W-20 | 「결정 1 실측 중 라우트가 필요한 것」 넷(헤더 제거 · 압축 · 첫 청크 전 500 · 비정규 `/api/*` 308) | VD-T092-3(헤더 · 압축) · VD-T092-11(첫 청크 전 실패 — 기록만) · VD-T092-4(비정규 경로) | §3 |
| W-17 | contracts/hostnames-and-access.md:109 | `x-request-id: <ulid>` | UUID(`crypto.randomUUID()`) | 계약 :3 · :74 · G12-1 · §4-1 |
| W-18 | plan.md:70 | 「src/lib/gateway.ts」(한 파일) | 공개 표면은 그 파일 · 내부 모듈 `src/lib/bff/` · 어댑터 `src/lib/bff-adapter.ts` | C-17 |
| W-19 | t091:1290(§5-2 T092 인계 「`initOpenNextCloudflareForDev` / 어댑터 env 원천 VD-T092-2」) · 계약 :11 로컬 행 | dev 초기화를 T092가 넣는다 | T092는 넣지 않는다 — `next dev`도 `{}` 대체 원천이다. dev 초기화 · 그 가드 시험 · Windows `next dev` 스모크는 **T081 「web 설정 묶음」**(vars `WEB_BFF_CLIENT_ID` · scope 계약 고정 · dev 초기화 — web-builder 조각 · T085 dev 체인 착수 전)으로 간다. T085는 tester 과제라 `next.config.ts`를 고칠 수 없다 | 판정 R-4 · 〔B-9〕 · 〔92-20〕 · §5-2 T081 |
| W-20 | 계약 :45 「그 응답들의 실제 꼴은 VD T092」 · 「VD는 T076 · T092」 | 비중계 상류 응답(엣지 530 · Traefik · Access가 만든 응답)과 `CF_Authorization` 쿠키의 실제 꼴을 T092가 잰다 | T092는 로컬 가짜 상류로 갈래만 확인한다. 실제 꼴은 배포가 있어야 잰다 → T093 M14(§5-2) | Q5 j · 〔A-4 c〕 · 〔92-19〕 · §0-5 #33(범위 이동 — F-2) |
| W-21 | tasks.md:217(〔A-4 f〕) ↔ research.md:2387 · :2390–:2391 | 「ScopeMapping `tenant_id`(user.attributes, uuid)」 | `tenant_id`는 매핑이 ID 토큰에 넣는 **클레임 이름**이고, 인가 요청에 싣는 **scope 이름**(`scope_name`)은 `tenant`다. 문면을 scope 이름으로 읽어 `tenant_id`라는 scope를 만들면 상수(`… tenant`)와 어긋나 `tenant_id` 클레임이 빠지고 로그인이 전부 503이 된다(계약 :40) | Q6 · D7 · §5-2 T080 · T081 |
| W-22 | 〔브리프 §3-2 2 · §3-6 E2〕 | `next start -H 127.0.0.1`의 origin은 `http://127.0.0.1:<port>` | Route Handler의 `request.url` origin은 `http://localhost:<port>`다 — `-H 127.0.0.1`로 띄워도, `Host` · `X-Forwarded-Host` · `Forwarded` · `X-Forwarded-Port`를 바꿔도 같고, `X-Forwarded-Proto: https`만 프로토콜을 바꾼다(위험 R-22). 로컬 로그인 흐름은 `localhost` 주소로만 일관된다 | 실측(비판 B 탐침 P5 — 측정 전용) · 판정 R-10 ③ · VD-T092-5 · §5-2 T081 |
| W-23 | tasks.md:247 | 「VD-1이 옵션 A로 확정되면 `actor_token` 파라미터만 덧붙인다」 | T092는 impersonation만 만든다(`actor_token` 0 — G7-1이 고정한다). 옵션 A로 확정되면 T081에서 교환 조립 한 곳(`bff/upstream.ts`)에 파라미터를 더하고 T089 사례를 고친다(승인 시험 변경 — 그때 사용자 확인) | 계약 :76–:77 · 〔A-4 a〕 · §1-5 · §5-2 T081 |

### 0-5. 설계 확정 때 사용자에게 알릴 것(판정 R-3 — 계약 선적용 Ⓒ **전** · 이견이 있는 항목만 받는다)

- 사용자가 Q5에서 승인한 것은 계약 빈틈 보정 묶음 a–j다. 아래는 **그 밖에서** 계약 · 규칙에 새로 들어가는 문장 전부와, 눈에 띄는 범위 결정이다. 컨트롤러가 설계 확정 보고에서 이 표를 그대로 보이고 이견이 있는 항목만 받는다 — 이견이 없으면 이 표대로 계약 · 규칙에 먼저 적고(§4-2) 구현한다. 마감 보고로 미루지 않는다(그때는 계약 · 시험 · 구현이 이미 그 문장으로 굳어 있다 — 〔A-2〕).
- 성격의 뜻
  - **닫힘** = 계약이 말하지 않은 경우를 「거부」 쪽으로 정한다(더 엄격해진다).
  - **읽기** = 계약에 이미 있는 말을 풀어 적거나 실측한 사실에 맞춘다(동작을 새로 고르지 않는다).
  - **강제** = 다른 계약 문장 때문에 고를 여지가 없다.
  - **위임된 선택** = 여러 길이 있었고, 조사 브리프 · 앞 과제가 컨트롤러 몫으로 넘긴 것을 골랐다.
  - **남는 선택** = 어느 쪽도 계약에 어긋나지 않아 사용자 뜻을 들을 값이 있다(권고와 대안을 나란히 적었다) — **#11 하나다.**
  - **범위 이동** = 이 과제에서 하지 않고 다른 과제로 넘긴다.
- #1–#26 · #34–#37 = 계약 · 규칙에 들어가는 문장 · #27–#33 = 범위 결정(#33은 계약 문장도 바꾼다 · #33–#36은 확정에서, #37은 확정 검증에서 더했다 — F-2 · F-15 · F-12 · F-19 · G-1). 「근거」 칸의 「계약 :n」은 `contracts/bff-api.md`의 줄이다.

| # | 항목 | 성격 | 정하는 문장 요지 | 고르지 않은 대안과 그 대가 | 근거 |
|---|---|---|---|---|---|
| 1 | 메서드가 맞지 않는 요청은 **맨 먼저** 404 | 닫힘 | 일곱 라우트 모두, 계약에 적힌 메서드가 아니면 가장 먼저 404 `not_found`로 답한다 — 설정이 무효여도, 쿠키가 무엇이든. 이 404는 쿠키를 건드리지 않고(로그인 콜백의 임시 쿠키 삭제도 하지 않는다) 상류를 부르지 않는다. 그래서 계약의 「callback은 어느 결과든 임시 쿠키를 지운다」에 「GET 요청의」라는 한정이 붙는다 | 설정 무효 503을 먼저 내기 — 메서드가 틀린 요청에도 503이 나가 원인이 가려진다. 콜백의 메서드 404에서도 임시 쿠키 지우기 — HEAD · OPTIONS 같은 요청이 진행 중인 로그인을 끊는다(Q5 d 「HEAD 부수효과 0」과 어긋난다) | Q5 d · 계약 :25 · :40 · :47 · :49 · 규칙 :35 · C-19 k |
| 2 | 로그아웃 요청 본문을 판정하는 문법 | 닫힘 | 본문은 원문 바이트로 본다. 0바이트면 「없음」(이 기기). 그 밖에는 `{}` · `{"all_devices":false}` · `{"all_devices":true}` 꼴이어야 하고, 공백(space · tab · 줄바꿈)은 낱말과 기호 **사이**와 본문 앞뒤에만 올 수 있다. 낱말 안의 공백(`tr ue`) · 같은 키 두 번 · 이스케이프로 적은 키 · BOM · 뒤에 붙은 글자 · 1,024바이트 초과는 400이다. 「모든 기기」는 낱말 `true`가 그대로 있을 때만이다 | `JSON.parse`로 판정하기 — 같은 키가 두 번 오면 마지막 값을 써서 「이 기기 · 모든 기기」가 조용히 뒤집힌다. 공백을 모두 지운 뒤 비교하기(r0의 꼴) — 낱말 안의 공백까지 지워, JSON이 아닌 본문과 모르는 키가 「모든 기기」로 통과한다(비판 A · B가 잡았다) | 계약 :41 「범위가 모호한 요청을 어느 쪽으로도 접지 않는다」 · 판정 R-1 · C-19 l |
| 3 | CSRF 쿠키의 꼴 | 닫힘 | `__Host-jt_csrf`는 소문자 16진 32자 하나여야 한다. 대문자이거나 같은 이름이 둘 이상 오면 없는 것으로 보고 403이다 | 대문자도 받기 · 둘이면 첫 값 쓰기 — BFF가 만드는 값은 늘 소문자 하나라, 다른 꼴은 BFF가 심은 쿠키가 아니다 | 계약 :24 · :27 · :31 · 시험 머리 :40 · C-19 m |
| 4 | 세션이 회전한 응답에 싣는 CSRF 값 | 강제 | 프록시 요청 중에 세션이 회전하면 응답은 새 세션 쿠키와 CSRF 쿠키를 함께 싣는다. 들어온 CSRF 쿠키가 제 꼴이면 그 값을 다시 싣고, 없거나 꼴이 아니면 새 값을 만든다 | 꼴이 아닌 값을 그대로 다시 싣기 · CSRF 쿠키를 빼고 세션 쿠키만 싣기 — 계약은 두 쿠키를 「같은 자리에서 같은 수명으로」 싣게 하므로 둘 다 계약과 어긋난다 | 계약 :24 · :45 · hd `rotated` 꼴 · C-19 n |
| 5 | 상류 응답 본문의 크기 상한 | 닫힘 | 상류(pod · Authentik) 응답 본문은 1 MiB까지만 읽는다. 넘으면 그 호출은 「응답 꼴 오류」로 보고 시간 초과와 같은 갈래(503)로 간다 | 상한 없음 — 고장 난 상류가 큰 본문을 보내면 Worker 메모리를 채운다. 더 작은 상한 — 지금 다루는 응답은 수백 바이트라 어느 값이든 닿지 않는다 | 계약 :80 · :86–:87 · C-8 ② · C-19 o |
| 6 | 프록시가 중계할 응답의 미디어 타입 비교 | 닫힘 | `content-type`에서 매개 변수(`; charset=…`)를 떼고 대소문자 없이 **정확히** 비교한다 — `application/jsonx` · `text/json`은 중계하지 않는다(503). 중계할 때 `content-type`은 원문 그대로 옮긴다 | 앞부분만 비교하기 — `application/jsonx` 같은 다른 타입이 통과한다. 대소문자를 구분하기 — `Application/JSON`으로 온 정상 응답이 503이 된다 | 계약 :45 「미디어 타입이 `application/json`인 2xx와 `application/problem+json`인 4xx」 · G10-6 · C-19 p |
| 7 | 프록시: 상류가 204 · 205로 답할 때 | 닫힘 | 상류 응답이 204 · 205면 `content-type`이 무엇이든 중계하지 않고 503으로 답한다(그 요청에서 회전한 쿠키는 싣는다) | 본문 없이 204를 그대로 중계하기 — 지금 중계 대상인 pod 경로 둘은 204를 내지 않고, 「JSON인 2xx」라는 계약 문면과도 맞지 않는다. r0는 이 경우를 정하지 않아 구현이 예외를 던지는 길이 있었다(비판 B) | 계약 :45 · G10-7(`content-type` 없는 204 → 503) · 판정 R-2 · C-19 p |
| 8 | health 응답을 옮기는 세부 | 닫힘 | 상류 `/health` 응답의 `content-type`이 `application/json`이 아니면 503이다. `checks`의 항목은 `status`가 `ok` 또는 `fail`이고 `latency_ms`가 0 이상의 수일 때만 옮기고, `checks`가 객체가 아니면 빈 객체로 낸다 | 본문만 JSON이면 통과시키기 — 엣지 · 프록시가 만든 응답이 섞여 들어올 수 있다. 항목을 그대로 옮기기 — 상류가 실은 임의의 값(오류 문구 등)이 브라우저로 나간다 | 계약 :44 「200 JSON이 아니면 503」 · contracts/identity-admin-api.md:56(항목 = `{ status: ok·fail, latency_ms }`) · C-19 q |
| 9 | 로그인 콜백: 토큰 응답에 refresh 토큰이 없을 때 | 닫힘 | 코드 교환이 200이어도 `refresh_token`이 비지 않은 문자열이 아니면 세션을 만들지 않고 503으로 답한다 | refresh 토큰 없이 세션 만들기 — 세션 쿠키의 필수 키가 비어, 만든 쿠키가 다음 요청에서 곧바로 무효가 된다 | 계약 :23 · :29(세션 평문의 필수 `refresh_token`) · :39(`offline_access` = refresh 토큰 발급의 전제) · C-19 r |
| 10 | ID 토큰의 `aud`가 배열일 때 | 읽기 | ID 토큰 `aud`는 문자열 하나일 수도, 문자열 배열일 수도 있다. 배열이면 우리 client id가 그 안에 있어야 한다(없거나 · 빈 배열이거나 · 문자열이 아니면 503) | 문자열만 받기 — 표준(OIDC Core)이 배열을 허용하므로, Authentik이 배열로 내면 로그인이 전부 503이 된다(실제 꼴은 T081 실측) | 계약 :40 「`aud` ∋ `WEB_BFF_CLIENT_ID`」(∋ = 「담는다」) · C-19 r |
| 11 | **ID 토큰의 `email` · `name`이 문자열이 아닐 때** | **남는 선택** | **권고**: 비지 않은 문자열일 때만 세션에 싣고, 그 밖(숫자 · 객체 · `null` · 빈 문자열)은 「없는 것」으로 보고 로그인을 그대로 성공시킨다(`/api/session`에서는 `null`로 보인다) | **대안**: 꼴이 어긋나면 503으로 로그인을 막는다 — 설정 결함이 일찍 드러나지만, 화면 표시용 값 하나 때문에 로그인 전체가 막힌다. 권고의 대가: IdP가 이상한 값을 내도 조용히 지나간다(로그에 남지 않는다) | 계약 :23 「있을 때만 싣는다」 · :29 「선택」 · :40의 ID 토큰 검사 목록에 두 값이 없다 · 꼴 밖 값을 그대로 실으면 다음 요청에서 무효 쿠키가 된다 · C-19 r |
| 12 | 폐기 확인 결과를 2초 기억하는 범위 | 읽기 | 상류가 「살아 있음(active)」이라고 답한 것뿐 아니라 「폐기됨(inactive)」이라고 답한 것도 2초 동안 기억한다. 판정이 아닌 응답(오류 · 시간 초과)은 기억하지 않는다 | active만 기억하기 — 폐기된 세션의 쿠키로 요청이 몰리면 요청마다 상류를 다시 부른다. 계약 문면은 「결과를 2 s 캐시」라 두 판정을 가르지 않는다 | 계약 :78 · :88 · C-19 s |
| 13 | 구현 결함으로 예기치 못한 예외가 났을 때의 응답 | 강제 | 503 `upstream_unavailable`과 로그 한 줄(`error`)로 답하고, 쿠키는 그 라우트가 실패할 때 원래 하던 대로 한다 — 로그인 콜백은 임시 쿠키를 지우고, 로그아웃은 (쿠키 · CSRF · 본문 검사를 통과한 뒤였으면) 두 쿠키를 지우고 (종료 설정이 유효하면) Authentik 세션 종료 주소를 싣고, 그 요청에서 이미 세션이 회전했으면(refresh 라우트 · 프록시 안의 refresh — 로그아웃 밖) 새 두 쿠키를 싣는다. 그 밖에는 쿠키를 건드리지 않는다. 예외가 요청 맥락을 만들기 전에 나도 이 꼴과 로그 한 줄은 지킨다 — 라우트와 메서드로 정한다(로그인 콜백 `GET`이면 임시 쿠키를 지운다 · F-6) | 늘 쿠키 없이 503으로 답하기(r0의 꼴) — 계약의 세 문장과 부딪친다: 「callback은 어느 결과든 임시 쿠키를 지운다」 · 「로그아웃은 하류 결과와 무관하게 쿠키를 지운다(공용 기기)」 · 「회전했으면 새 쿠키를 싣는다」(버리면 그 세션은 다음부터 실패한다). 새 오류 슬러그 만들기 — 계약의 슬러그 여덟이 는다. 남는 것: 결함이 「상류 장애」와 같은 슬러그로 보인다(위험 R-28) | 계약 :25 · :40 · :41 · :45 · :123 · 판정 R-2 · C-19 t |
| 14 | gateway 밖(어댑터)에서 예외가 났을 때의 응답 | 강제 | 같은 503 problem과 공통 응답 헤더, 요청 로그 한 줄로 답한다. 쿠키는 싣지 않는다(이 자리는 어느 쿠키를 지워야 하는지 알 수 없다). #13의 방어선까지 실패한 이중 결함에서만 닿는다 | 프레임워크에 맡기기 — `x-request-id` · `x-content-type-options`(`nosniff`)가 없고 problem도 아닌 본문 0의 500이 나가고(Workers 런타임에서는 OpenNext의 `cache-control`만 붙는다 — G-7) 오류 문구가 서버 로그에 찍힌다(계약 「모든 BFF 응답에 …」와 어긋난다). gateway의 응답 함수를 내보내 다시 쓰기 — 마지막 방어선이 방금 실패한 모듈을 다시 부르게 된다 | 계약 :74 · :123 · :128 · 판정 R-14 · C-26 |
| 15 | 세션 암호 키의 16진 대소문자 | 위임된 선택 | `SESSION_ENCRYPTION_KEY`는 16진 64자이면 대문자 · 소문자 · 섞인 것 모두 받는다(같은 32바이트로 읽는다). 운영에서 만들 때는 소문자로 만든다 | 소문자만 받기 — 더 엄격하지만, 대문자를 내는 도구(PowerShell의 16진 변환 등)로 만든 키를 넣으면 전 라우트가 503이 되고 원인을 값에서 찾아야 한다(비밀은 다시 읽을 수 없다). 고른 쪽은 「여는 쪽」 선택이다 — 시험 오라클과 문서 예시는 소문자만 쓴다 | 계약 :16 「16진 64자」 · 〔브리프 K-7〕(결정 문서 :24가 컨트롤러 몫으로 넘겼다) · C-9 · C-19 u |
| 16 | 「출력 가능 ASCII」의 뜻 | 읽기 | 계약 :16의 「비지 않은 출력 가능 ASCII」(client secret · Access secret의 꼴)를 「`!`–`~` — 공백 · 줄바꿈 없음」으로 풀어 적는다 | 공백도 출력 가능 글자로 보기 — 계약이 `return_to` 규칙(:57)에서 스스로 쓴 정의가 `!`–`~`이고, 시험이 「끝에 줄바꿈이 붙은 값」을 무효로 고정한다 | 계약 :57 ③ · 시험:2728 · C-19 v |
| 17 | 다른 계약 문서의 낡은 표기 하나 | 읽기 | `contracts/hostnames-and-access.md`:109의 `x-request-id: <ulid>`를 `<uuid>`로 고친다 | 그대로 두기 — BFF 계약(:3 · :74)과 시험(G12-1)은 이미 UUID로 고정돼 있어 두 문서가 어긋난 채 남는다 | 계약 :3 · :74 · G12-1 · W-17 |
| 18 | 브라우저가 응답 전에 끊겨도 처리가 끝까지 돈다 | 읽기(사실) | 배포 Worker에서 BFF는 시작한 처리를 끝까지 마친다 — OpenNext의 필수 래퍼가 핸들러 전체를 런타임의 `waitUntil`에 이미 올리기 때문이다(BFF 코드는 따로 등록하지 않는다 · 래퍼 강제를 푸는 플래그(OpenNext 설정 검사를 끄는 `dangerousDisableConfigValidation`)와, 그 뒤 래퍼를 바꾸는 설정(래퍼 키 덮기)을 두지 않는다 · G-9 · H-2). 로그아웃을 누르고 바로 탭을 닫아도 폐기 기록(`/sessions/revoke`)과 refresh 토큰 폐기는 끝까지 돈다(최대 30초 — 로그아웃의 상류 호출은 최대 15초). 계약에는 이 사실을 한 문장으로 적는다 | (고를 것이 없다 — 래퍼는 OpenNext가 강제한다(검사를 끄는 플래그를 두지 않는 한).) r1은 어댑터가 따로 등록하는 꼴을 골랐으나, 래퍼가 이미 하므로 효과 없는 코드라 확정에서 거뒀다(F-1). 대가(래퍼 때문에 이미 그렇다): 끊겨도 refresh · 프록시의 회전이 끝나 새 쿠키가 브라우저에 닿지 않을 수 있다 — 그 세션은 위험 R-29와 같은 꼴로 굳는다. 끊긴 요청의 쿠키 삭제도 브라우저에 닿지 않는다(위험 R-27) · 배포에서의 실제 동작은 T093이 확인한다 | OpenNext 래퍼(OAWS 4.2.1 `cloudflare-node.js`:90–:93 · 래퍼 강제 — 풀리는 플래그 = OCF `ensure-cf-config.js`:58–:62) · CP-S S10 · 계약 :41 · F-1 · C-25 · G-9 |
| 19 | 상류로 나가는 헤더 집합이 가리키는 범위 | 읽기 | 계약 :61–:69의 「상류마다 싣는 헤더는 정확히 이 집합」은 **BFF 코드가 만드는 요청** 기준이다. 실행 환경(Next · OpenNext · Workers)이 스스로 붙이는 전송 헤더(`host` · `content-length` · `accept-encoding` 등)는 별개이고, 그 이름은 로컬 실측으로 적어 둔다(Workers 런타임 = `host` · `cf-worker`(+ 본문이 있으면 `content-length`) / `next start` = `host` · `connection` · `user-agent` · `accept-encoding` · `accept-language` · `sec-fetch-mode`(+ `content-length` · `cache: 'no-store'`면 `cache-control` · `pragma`)). 클라이언트가 보낸 값이 상류에 닿지 않는다는 점은 그대로다(실측에서 0 — 설계 확정 전 로컬 실측은 적대 헤더 15개 가운데 7개로 쟀고, 나머지 8개는 구현 뒤 측정이 처음 잰다 · G-8) | 전송 헤더까지 계약 표에 넣기 — 실행 환경의 판이 바뀔 때마다 계약이 바뀐다. 문장을 두지 않기 — 「정확히」라는 말이 실제 요청과 달라 보인다 | 계약 :61 · 판정 R-8 · 실측(비판 B 탐침 P5 — `next start`에서 표식 값 0) · CP-S S6 · VD-T092-13 |
| 20 | 프레임워크 · 실행 환경이 직접 답하는 응답 | 읽기 | Q5 d의 문장 「표준 일곱 밖 메서드는 프레임워크가 400으로 답한다」를 실행 환경에 매이지 않게 고친다 — 표준 일곱 밖 메서드와, 핸들러 앞에서 답하는 응답(맞는 라우트 없음 · 빈 캐치올 · 끝 슬래시 · 겹친 슬래시 308 · 캐치올 자리의 깨진 퍼센트 500)은 BFF 응답 밖이다: 상류 호출 0 · 쿠키 0 · 공통 헤더 없음이고, 상태는 실행 환경마다 다르다(로컬 실측: Workers 런타임 = PROPFIND · QUERY · TRACE 400 · 모르는 메서드 501 / `next start` = 400 · TRACE만 500) | 「400」으로만 적기 — 사실과 다르다. 「TRACE만 500」으로 적기(r1의 꼴) — `next start` 값이라 Workers 런타임(400)과 다르다(검증 B가 잡았다) | Q5 d · F-10(판정 R-10 ②를 바꿈) · CP-S S7 · 실측(비판 B 탐침 P5) · VD-T092-8 |
| 21 | 설정 무효를 알리는 로그 한 줄의 「한 번」 | 읽기 | Q5 h의 「그 isolate에서 처음 볼 때 한 줄」을 「**무효인 이름의 집합**이 그 isolate에서 처음일 때 한 줄」로 읽는다. 무효 이름이 달라지면 한 줄이 더 남는다(값은 여전히 싣지 않는다) | 문자 그대로 한 번만 남기기 — 처음에 일곱 이름이 모두 무효로 찍힌 뒤 설정이 일부 들어와도 「실제로 빠진 이름」이 다시 찍히지 않아 진단이 틀린다 | Q5 h · 계약 :16 · :128 · 규칙 :42 · 판정 R-14 · C-28 |
| 22 | 로그인 콜백 400의 원인을 로그에서 가리는 법 | 위임된 선택 | Q5 a(코드 교환이 `invalid_grant`면 400)에 계약 문장 하나를 더한다: 요청 로그에서 라우트가 callback이고 상태 400 · `upstream`이 `authentik`인 줄은 「토큰 엔드포인트가 `invalid_grant`로 답했다」는 뜻이다 — 되풀이되면 `redirect_uri` · PKCE 설정을 먼저 본다 | 로그 키를 하나 늘려 원인을 적기 — 계약의 9키 고정을 깬다. 문장을 두지 않기 — 설정 결함이 「다시 로그인하면 풀리는 400」에 가려진다(결정 문서 :15의 주의) | Q5 a · 결정 문서 :15 「설계에서 로그 꼴로 보완 검토」 · C-23 |
| 23 | Q5 a · b · i 문장의 작은 덧붙임 셋 | 읽기 | ① callback에서 `code`가 「빈 값」으로 온 것도 「없음」과 같이 400이다 ② 로그 문구 정리에 「해시한 `sub`도 싣지 않는다」를 함께 적는다(요청 로그 9키에는 `sub` 칸이 없다) ③ Q5 a의 「400이고 본문 `error`가 `invalid_grant`」는 글자 그대로의 비교다 — 대문자(`INVALID_GRANT`) · 배열(`["invalid_grant"]`)은 「그 밖의 4xx」(503)이고, 401 · 403에 실린 같은 문자열도 그렇다(승인 문면의 「400이고」를 시험 gw-cb-2로 고정한다) | ① 빈 `code`로 토큰 엔드포인트를 부르기 — 뻔히 실패할 호출을 한다 ② 적지 않기 — 뜻은 같다 ③ 대소문자 없이 · 배열의 첫 값까지 · 상태와 무관하게 보기 — 표준(RFC 6749 §5.2)의 오류 응답 꼴 밖의 응답까지 「다시 로그인하면 풀리는 400」으로 접혀 설정 결함이 더 가려진다 | Q5 a · b · i · 계약 :40 · :128 · :129 · D4-7 · gw-cb-2 |
| 24 | 로컬 비밀을 두는 파일 이름 | 위임된 선택 | 계약 · 규칙에 「로컬 비밀은 `apps/web/.dev.vars`에만 둔다 · `.env` · `.env.*`는 만들지 않는다」를 적는다. 환경을 고르면 wrangler가 `.dev.vars.<env>`가 있을 때 그것 하나만 읽고(두 파일을 합치지 않는다) 둘 다 없으면 `.env*`를 읽으므로 그 파일은 함께 두지 않는다 — 읽은 값은 wrangler 설정의 같은 이름을 덮는다(소스 판독 + 로컬 실측) | `.env.local` 허용하기 — Next가 그 값을 `process.env`에 싣고 OpenNext가 Worker 번들 · 소스맵에 컴파일한다. `.dev.vars.preview`를 정본으로 삼기 — 환경을 고르지 않는 실행에서는 읽히지 않는다 | 계약 :11 · :13 · 규칙 :44 · t091 인계(:1250 · :1293) · 〔브리프 K-11〕 · 판정 R-14 · C-12 · CP-S S2 |
| 25 | `serverExternalPackages: ['jose']`의 근거 문구 | 위임된 선택 | 설정은 그대로 두고, 계약 · 규칙 · `next.config.ts` 주석의 근거 문장을 사실대로 고친다 — 「jose 6.x에는 workerd 전용 빌드가 없다. 이 키는 Next 번들러가 jose를 바깥 import로 남기게 할 뿐이고 OpenNext가 번들에 넣는다」(실측 결과 한 줄과 함께 — 로컬 실측: Next 번들러가 jose를 바깥 이름으로 남기고 OpenNext가 그 링크를 따라 jose를 Worker 파일 하나에 넣는다 · Workers 런타임에서 봉인 왕복 성공) | 옛 문장 그대로 두기 — 「workerd 조건부 export를 가진 패키지」라는 근거가 설치하는 판(6.2.18)과 맞지 않는다. 설정을 지우기 — 지금도 Next 번들러가 jose를 묶어 동작은 하고 압축 크기가 25,100바이트 준다. 그러나 오류 클래스 이름이 축약되고, 이 설정은 OpenNext 안내와 규칙이 「지우지 않는다」로 고정한 것이다(기록만 한다) | t091 인계(C-16) · 〔브리프 K-11〕 · VD-T089-5 · C-12 · CP-S S1 · S13 |
| 26 | 라우트 파일 · 어댑터 · gateway의 경계 규칙 | 위임된 선택 | 규칙에 한 묶음을 더한다: 라우트 파일은 어댑터에 넘기기만 한다 · 실행 환경(Cloudflare 맥락 · 전역 `fetch` · `console` · 시계)에 닿는 파일은 어댑터 하나다 · 어댑터는 상류를 `fetch(주소, 옵션)` + 문자열 본문으로 부른다(`fetch(Request)` 금지 — Next가 본문을 chunked로 바꿔 pod가 빈 본문으로 읽는다) · gateway는 상류 본문을 스트림으로 중계하지 않는다 · 어댑터는 gateway 밖 예외를 계약 꼴 503으로 답한다 · 끊긴 요청에서도 처리가 끝나는 것은 OpenNext 필수 래퍼 몫이다(어댑터는 `waitUntil`을 따로 부르지 않는다 · OpenNext 설정에 검사를 끄는 플래그를 두지 않고 래퍼 설정을 덮지 않는다 — #14 · #18의 규칙 쪽 문장 · G-9) | 규칙 없이 구현만 두기 — 다음에 고치는 사람이 `fetch(request)`로 되돌리면 로그아웃이 조용히 503이 된다(시험은 어댑터 사례 하나가 지킨다) | 결정 문서 N1(알림) · 〔브리프 K-2 · K-4 · K-6〕 · C-4 · C-6 · C-8 |
| 27 | 로컬 `next dev`의 BFF 설정 연결을 뒤로 미룸 | 범위 이동 | `next dev`가 wrangler 설정과 `.dev.vars`를 읽게 하는 초기화(`initOpenNextCloudflareForDev`)를 T092에 넣지 않는다. 그때까지 `next dev`의 BFF는 `next start`처럼 「설정 무효」라 404 · 503만 답한다. T081의 「web 설정 묶음」(client id · scope 고정과 함께)에서 넣는다 | T092에 넣기 — 그 뒤의 모든 `next dev`가 workerd를 띄우고 실제 dev 상류 주소를 향하는데, T092는 로그인 흐름을 잴 수 없어 얻는 것이 적고 Windows에서의 동작을 확인할 사람이 없다 | 판정 R-4 · t091 인계(:1290)와 다름(W-19) · 〔92-20〕 |
| 28 | 새 시험을 둘 자리 | 위임된 선택 | gateway 수준의 새 사례는 승인된 T089 시험 파일에 덧붙이지 않고 새 파일(`apps/web/tests/bff-gateway.test.ts` + 하네스 사본)에 둔다 | 승인 시험 파일 끝에 덧붙이기(브리프 권고) — 하네스가 하나라 간단하지만, 승인된 파일의 변경이 #29 밖으로 넓어지고 빌더가 그 파일을 내내 연다. 고른 쪽의 대가: 하네스 약 250줄의 사본(자기 시험 셋이 지킨다) | 〔브리프 K-9〕 · t091 선례(il-5–il-7) · C-1 · 비판 A · B 동의 |
| 29 | 승인된 T089 시험 쪽의 변경 범위 | 위임된 선택 | 변경은 둘뿐이고 컨트롤러가 적용한다: ① 도우미 한 줄(Q3에서 승인) ② 시험 파일에 `G8-3b` 블록 **54줄 추가**(기존 줄 변경 · 삭제 0) — T086이 「T092 착수 때 두 행을 더한다」고 넘긴 것을, 기존 표를 고치지 않으려고 따로 블록으로 싣는다 | 기존 G8-3 표에 두 행을 끼워 넣기 — 줄 수는 적지만 기존 세 행의 꼴(열 수 · 제목)이 바뀐다. 고른 쪽은 「추가만」이라 `54 0` 한 줄과 해시로 기계 확인이 된다 | Q3 · t086 정정 노트 14(:1206) · C-2 · C-22 · 〔92-7〕 |
| 30 | 실행 환경에서 설정을 못 읽을 때의 대체 원천 | 위임된 선택 | Cloudflare 맥락이 없는 실행(`next start` · `next dev` · 시험)에서 BFF 설정은 「빈 것」으로 본다 — `process.env`에서 같은 이름을 읽지 않는다 | `process.env` 읽기(T086 설계의 기본 꼴) — 가짜 값으로 `next start`를 기능까지 잴 수 있지만 `.env*` 파일의 값이 BFF에 섞여 들 길이 열린다. 고른 쪽의 대가: 로컬 `next start`의 BFF는 404 · 503만 답한다(기능 실측은 측정용 사본에서 한다) | 〔브리프 K-1〕(갈림 — 종합 권고와 같다) · t086:778과 다름(W-5) · C-3 · 〔92-13〕 |
| 31 | 같은 isolate 안 동시 refresh의 직렬화 | 범위 이동 | T092는 「동시에 온 두 요청이 refresh를 몇 번 부르는가」를 **재기만** 하고 직렬화(single-flight)는 만들지 않는다. T081에서 Authentik의 재사용 감지 동작을 잰 뒤 다시 정한다 | 지금 만들기 — 다른 요청의 진행 중 작업을 기다리게 하는 것이 Workers에서 안전한지 문서가 말하지 않고, isolate가 다르면 어차피 못 막으며, SP-1에는 동시에 BFF를 부르는 화면이 없다(Q4) | 〔브리프 K-12〕 · t086:777 · t073:2315와 다름(W-6) · C-13 · 〔92-14〕 |
| 32 | 구현 파일의 나눔 | 위임된 선택 | 과제 문면 · plan은 `src/lib/gateway.ts` 한 파일을 적지만, 공개 표면만 그 파일에 두고 내부는 `src/lib/bff/` 아래로 나누며 실행 환경 접점은 `src/lib/bff-adapter.ts`에 둔다 | 한 파일로 두기 — 문면 그대로지만 천 줄을 넘는 파일 하나가 된다. 공개 표면(시험이 고정한 함수들)은 두 꼴에서 같다 | plan.md:70 · C-17 · W-18 · 〔92-4〕 |
| 33 | 비중계 상류 응답 · Access 쿠키의 실제 꼴을 재는 과제 | 범위 이동 | 계약 :45가 「그 응답들의 실제 꼴은 VD T092」 · 「VD는 T076 · T092」로 적은 것(엣지 530 · Traefik · Access가 만든 응답과 Access 쿠키 `CF_Authorization`의 실제 꼴)을 T093으로 옮긴다 — T092는 로컬 가짜 상류로 갈래만 확인한다. 계약 문장을 「배포 뒤 T093이 잰다」 · 「VD는 T076 · T093」으로 고친다 | T092에서 재기 — 배포된 엣지 · Access가 있어야 잴 수 있는데 T092는 로컬 완결(Q1)이라 잴 길이 없다. 대가: 브라우저로 새면 안 되는 Access 쿠키와 비중계 응답의 검증(보안 쪽)이 T093까지 미뤄진다(그때까지 배포 0이라 노출도 0) | Q1의 귀결 · 계약 :45 · W-20 · 〔92-19〕 · F-2 · 〔VA-2〕 |
| 34 | 로그아웃 본문을 읽다 오류가 날 때 | 읽기 | 로그아웃 본문을 읽는 중에 오류(스트림 오류 · 연결 끊김)가 나면 400 `invalid_request`로 답한다 — 상류 호출 0 · 쿠키 0(본문 판정을 통과하지 못한 「그 밖」과 같다) | 정하지 않기(r1) — 구현 결함과 같은 503으로 가서, 클라이언트 쪽 원인이 상류 장애 · 결함 신호로 보인다(위험 R-28) | 계약 :41 「그 밖(400)」 · F-15 · 〔VB-6〕 · C-19 l |
| 35 | 경로를 접는 꼴의 실측 사실 둘 | 읽기 | 계약의 「URL 파서나 엣지가 접는 꼴」 목록에 실측 사실 둘을 더한다 — 점 세그먼트(`..` · `%2e%2e` · `%2e`, 대소문자 무관)는 두 실행 환경 모두에서, 가운데 역슬래시 → `/`는 Workers 런타임에서 핸들러 전에 정규 경로로 접힌다(`next start`는 308). 접힌 요청의 응답이 정규 경로와 같고 클라이언트 질의가 상류에 닿지 않으면 계약대로다 | 목록을 그대로 두기 — 실측에서 접힌 꼴이 상류를 부른 것이 계약 위반처럼 읽힌다(r1의 멈춤 문구가 그렇게 적었다) | 계약 :45 · F-12 · CP-S S7 · VD-T092-4 |
| 36 | 모든 BFF 응답에 실행 환경이 붙이는 헤더 | 읽기 | 계약 :74(공통 응답 헤더)에 실측 사실을 적는다 — Next가 모든 BFF 응답에 `vary`(라우터 헤더 넷)를 붙이고, 응답은 길이 없이 청크로 나가며, 요청이 압축을 받으면 gzip이다(Workers 런타임의 BFF 404 한 꼴은 압축되지 않았다 — 기록 · G-14). BFF가 싣는 헤더 집합(공통 셋 + 그 응답의 헤더)은 그대로다 | 적지 않기 — 응답 헤더 이름을 계약 표와 대조할 때 이 셋이 계약 밖 헤더처럼 보인다 | 계약 :74 · F-19 · CP-S S8 · C-18 · N2 · G-14 |
| 37 | 프레임워크 리디렉션의 `Location`을 판정하는 법 | 읽기 | 프레임워크가 핸들러 앞에서 내는 리디렉션(끝 슬래시 · 겹친 슬래시 308)의 `Location`은 디코딩하지 않은 값을 요청 URL에 대해 WHATWG로 해석해 판정한다 — origin이 같고 경로가 `//`로 시작하지 않으면 계약대로다. 퍼센트 디코딩한 뒤 `\` · 공백 · 제어 문자를 보는 검사(표 아래 「같은 origin 경로」)는 `return_to`에만 쓴다 — 브라우저는 `Location`의 `%5C`를 풀지 않는다. 실측: 경로 `/%5Cevil.example.test/api/session/`에 두 실행 환경 모두 `Location: /%5Cevil.example.test/api/session`(퍼센트 인코딩 그대로)으로 답했다 — 디코딩하면 `\`가 들어 디코딩 뒤 글자 검사에 걸리지만, 브라우저는 디코딩하지 않고 해석하므로 같은 origin이다 | 정의를 그대로 두기(프레임워크 리디렉션도 디코딩 뒤 검사) — 이 308이 계약 문면과 어긋나는데 멈춤 조건은 다른 origin만 보아 걸리지도 기록되지도 않는다. 멈춤에 「디코딩 뒤 검사 위반」을 더하기 — BFF가 고칠 수 없는 프레임워크 동작이라 구현 뒤 측정에서 사용자 결정으로만 풀린다 | 계약 :45 · :55 · :100 · 규칙 :24 · :25 · G-1 · H-6 · 〔VFB-1〕 · CP-S S7 · VD-T092-4 |

- **표의 수**: 37항목 — 성격별로 닫힘 8(#1–#3 · #5–#9) · 읽기 13(#10 · #12 · #16–#21 · #23 · #34–#37) · 강제 3(#4 · #13 · #14) · 위임된 선택 9(#15 · #22 · #24–#26 · #28–#30 · #32) · 남는 선택 1(#11) · 범위 이동 3(#27 · #31 · #33). 대조: §4-2의 계약 · 규칙 문장 초안 가운데 Q5 a–j와 아래 「표 밖」이 아닌 것은 모두 이 표의 어느 행엔가 있다(r1 마무리 때 §4-2 행마다 맞춰 보았고, 확정 때 #33–#36과 「표 밖」의 U-3을, 확정 검증 때 #37(G-1 — 계약 :45 · :55 · 규칙 :24 · :25)과 「표 밖」 U-3 줄의 계약 :41 · 규칙 :31(G-2)을 더해 다시 맞췄다 · 고침 검증 때 #37 근거에 계약 :100(H-6)을 더했다).
- **표 밖 — 사용자 결정을 그대로 옮기는 문장**(새로 고르는 것이 없다 · 같은 보고에서 함께 보인다): Q1 → 계약 :13(Secrets 투입 시점) · `docs/runbooks/vault-unseal.md`:354(복사 시점 + 경로별 시드 담당 — W-1의 인계 제안) / Q4 → 계약 :41 · :57(클라이언트 규약을 맡는 과제) / Q6 → 계약 :39(scope 정본 = 코드 상수) / Q7 → 계약 :15(client id는 T081) / **U-3**(2026-12-01) → 계약 :15 · :41 · 규칙 :31(요청 URL의 origin은 런타임이 라우팅된 호스트로 만든다 — 운영은 이 Worker의 커스텀 도메인뿐 · 마지막 방어선은 Authentik 등록 주소. 계약 :41은 기존 문장 「요청 헤더(`host` … 포함)에서 오지 않는다」와 한 문장으로 합쳐 「이 주소(그 origin 포함)를 만들 때 BFF 코드는 요청 헤더 · 클라이언트 입력 · 상류 응답 헤더를 읽지 않는다 — 요청 URL의 origin은 런타임이 라우팅된 호스트로 만든다(로컬 preview는 클라이언트 `Host`를 그대로 쓴다 — 기록)」로 쓰고, 규칙 :31에는 같은 뜻의 영어 구절 「for this URL the BFF reads only `request.url`; the runtime builds its origin from the routed host」를 둔다 — G-2 · H-1 · 〔VFB-2〕 · 〔VFA-2〕 · 〔VXA-1〕). 이 가운데 결정 문구 밖의 사실은 둘이다 — 계약 :13의 「Worker가 없을 때 `wrangler secret put`은 빈 Worker를 만들고 `--env`를 빼면 prod Worker로 간다」(wrangler 4.168.0 소스 판독 · 〔브리프 §4-2〕)와 vault-unseal.md의 시드 담당(`kv/{env}/web/session` = T084 · `kv/{env}/authentik/web-bff` = T081 · `kv/{env}/access/web-bff` = T093 투입 블록의 앞 단계 — 〔A-4 d〕 · 그 과제 설계가 확정한다).

## 1. AC 대응과 합격선

### 1-1. 과제 ↔ AC ↔ 합격선

| 과제 | AC · FR · SC | 산출 | 초록 |
|---|---|---|---|
| T092 | US5 AC3(spec.md:125 — `/api/health` 중계의 **구현** · 200 판정은 W-15) · FR-023(:263 — 세션 쿠키 · isolate 캐시 · 폐기 확인 2 s) · FR-027(:270 — 라우트 7 · 정적 맵 · `returnTo` · 3 s · 503 · 로그 마스킹 · jose 허용) · US5 Independent Test의 BFF 몫(:119) | `apps/web/app/api/**/route.ts` 7 · `src/lib/gateway.ts` · `src/lib/bff/**` · `src/lib/bff-adapter.ts` · `next.config.ts`(주석 정정만 — dev 초기화는 넣지 않는다 · 판정 R-4) · 자기 시험(D9) · jose 의존(⓪) · 형 검사 관문(Q3) · 계약 · 규칙 보정(§4) · 로컬 실측 기록(§3) | T089 `gateway.test.ts` 331 passed(T092 몫 325 = 331 − T091 몫 6 — G8-3b 2 포함) · `vitest run src/` 353(합격선 2) · T087 로컬 h-8(합격선 7) · T092 자기 시험(합격선 3). 배포가 필요한 것(Workers Secrets · `/api/health` 200 · 엣지 측정 · 로그인 흐름)은 T081 · T093 · T094 · T095다(§1-5) |

**합격선**(1–13을 모두 채워야 tick — D13)

1. **설치 관문 ⓪**(D3 — 컨트롤러): pk-3 시험 먼저 빨강 → 설치 뒤 작업 트리 `pnpm-lock.yaml` = 기대 lock(바이트 동일 — sha256 `6468f95be76a9c48501be853e116c3b614bfd834a47055d36630dcb9c0985d7c` · 5,459줄) · `ERR_PNPM_*` 0 · 「Ignored build scripts」 줄 0 · frozen 두 번 · `@jt/events` `Tests  267 passed (267)` · content `Tests  398 passed (398)` · web 빨강 원인 그대로(⓪-7).
2. **T089**: `pnpm --filter @jt/web --fail-if-no-match exec vitest run src/` → `Test Files  2 passed (2)` · `Tests  353 passed (353)` · exit 0(t086 정정 노트 18의 꼴). 353 = `gateway.test.ts` 331(= 329 + G8-3b 2 — 그 가운데 T092 몫 325 · T091 몫 6) + or 22. 「T089 PASS」는 이 끝 줄로 판정한다.
3. **T091 · T092 자기 시험**: `pnpm --filter @jt/web --fail-if-no-match exec vitest run --dir tests` → `Tests  N passed (N)` · 건너뜀 0 · exit 0. **N은 수로 닫는다**(판정 R-11 · 〔A-5 ①〕 · 〔B-12 ⑤〕): ① 계획 값 = 71 + 204 = 275(D9 — 새 id 69 · `it.each`를 편 계획 수 204) ② 조각 ⑦ 뒤 컨트롤러가 `vitest list --staticParse=false --dir tests`의 등록 수로 N을 build-notes에 **고정**하고(계획 값과 다르면 차이를 id · 행 단위로 적는다) tick 때 그 수로 본다 ③ 기계 확인: D9의 새 id 69개가 모두 등록 이름(` > `로 이은 전체 이름의 마지막 ` > ` 뒤 사례 이름 — F-8)의 머리(「`<id>` + 공백」)에 있다 · T089 파일의 등록 이름은 331개이고 `G8-3b` 두 이름이 있다. 조각마다 올바른 이유의 빨강을 먼저 관찰해 기록했다(§1-2 · D9).
4. **넓힌 범위**(= run-all 슬롯 명령 · C-11): `pnpm --filter @jt/web --fail-if-no-match exec vitest run --exclude "scripts/**"` → `Tests  M passed (M)` · exit 0(M = 353 + N — 계획 값 628 · 고정은 3과 같은 때). 전체 `pnpm --filter @jt/web --fail-if-no-match test`는 exit 1이면서 실패가 `scripts/bundle-budget.test.mjs` 수집 실패 하나뿐이다(`Test Files  1 failed | <k> passed` — T093까지).
5. **형 검사**(Q3): TE env로 `pnpm --filter @jt/web --fail-if-no-match run typecheck` → exit 0. 사슬 = 생성 → `next typegen` → `tsc --noEmit -p tsconfig.build.json` → `tsc --noEmit -p tsconfig.json`(시험 포함 — 오류 0).
6. **빌드**: TE env로 `pnpm --filter @jt/web --fail-if-no-match run build` → exit 0 · 경로 표의 경로 집합이 **정확히** {`/` ƒ, `/_not-found` ○, `/[lang]` ●(`/ko` · `/en` · `/ja` 셋), `/api/auth/login` · `/api/auth/callback` · `/api/auth/logout` · `/api/auth/refresh` · `/api/session` · `/api/health` · `/api/proxy/[pod]/[...path]` 일곱 ƒ(동적)}이다 — 그 밖 경로 0(`/sitemap.xml` 같은 메타데이터 라우트 포함 · F-16 · CP-S S15의 대역 구성과 같은 집합) · Server Action 0 · 작업 트리에 `.open-next/` 0.
7. **e2e 로컬**(빌더 실행 · 컨트롤러 재관찰 — t091 합격선 6의 서버 수명 절차 그대로 · TE env): 합격선 6의 산출로 `next start -H 127.0.0.1 -p <port>` → `BASE_URL=http://127.0.0.1:<port>` · `JT_E2E_SITE_MODE=local`로 `node e2e/lib/launch.mjs site` → 끝 줄 `site passed=8 failed=0 skipped=1 allowed-skip=1 child-exit=0 root=removed`(추론 — 꼴은 e2e/lib/launch.mjs:458 · T091 기록 `passed=7 failed=1`에서 h-8이 넘어온다). 자식을 끝내고 포트가 다시 거부인지 확인한다.
8. **제품 그대로 손 요청**(빌더 · E2 — VD-T092-3 · 8의 `next start` 몫): 7라우트 × 대표 요청의 상태 · 응답 헤더 이름 집합 · `Set-Cookie` 수를 값 없이 기록한다(D11 E2 표). 기대와 다르면 멈춘다.
9. **컨테이너 실측**(컨트롤러 · Linux — 필수 · 판정 = 돌렸고 기록했다 + 멈춤 조건 0). 두 번 잰다(판정 R-5): **CP-S**(설계 확정 전 스파이크 — 대역 gateway · 결과 = §3 「CP-S 결과」 — 스파이크의 멈춤 해당 1(S3 `Host`)은 사용자 결정 U-3 (A)로 기록이 됐다)와 **⑨ = CP-0–CP-5 · CP-7**(구현을 끼운 재확인 — §3) → VD-T089-5 · VD-T092-1–16. **멈춤 조건의 정본은 §3 VD 표의 「판정」 칸이고, 아래는 그 「멈춤」 전부다**(판정 R-12 · 〔B-3〕 — 둘이 다르면 VD 표를 따르고 이 목록을 고친다 · 고치기 전 tick 0):
   - ① VD-T089-5 — OpenNext 빌드 실패 · 번들에 jose가 없음 · workerd에서 봉인 · 복호(로그인 302의 pkce 봉인 · 흐름의 세션 복호) 실패
   - ② VD-T092-2 — 맥락이 있는데(OpenNext preview) 어댑터가 env를 못 읽음 · 제품 그대로 실행에서 login `Location`의 origin이 CP-0이 치환한 RFC 2606 이름이 아님(뒤 단계가 상류를 부른다) · `next build` · `next start` · vitest에서 workerd 프로세스가 뜸(잰다: ⑨ CP-2 1 · 2 — build · vitest 수집 / CP-4 8 — `next start` / 컨트롤러 최종 관찰 — vitest 몸체 · G-5 · H-11)
   - ③ VD-T092-3 — BFF가 답한 응답에 B 헤더가 빠짐 · `Set-Cookie` 여러 줄이 합쳐짐(줄 수가 기대와 다름)
   - ④ VD-T092-4 — 비정규 경로에서 상류 호출 ≥ 1(URL 파서 · 런타임이 정규 경로로 접은 꼴은 제외 — 계약 :45: 응답이 정규 경로와 같고 클라이언트 질의 상류 0이면 만족 · F-12) · `Location`이 계약 :45 판정을 어김 — 디코딩하지 않은 값의 WHATWG 해석이 다른 origin이거나 pathname이 `//`로 시작(G-1 · H-4 · 요청 줄이 absolute-form인 한 건은 기록 — preview는 핸들러 도달 · `next start`는 다른 origin 308 · 판정 R-10 ① · F-11)
   - ⑤ VD-T092-5 — `Host` 밖의 클라이언트 헤더(`X-Forwarded-Host` · `Forwarded` · `X-Forwarded-Proto` 등)가 preview의 `request.url` origin을 바꿈 · `next start`에서 `X-Forwarded-Proto` 밖의 클라이언트 헤더가 origin을 바꿈. 로컬에서 `Host` · 요청 줄 authority가 바꾸는 것은 기록이다(로컬 서버의 Host 라우팅 — 사용자 결정 U-3 (A) · F-11)
   - ⑥ VD-T092-6 — `redirect: 'manual'`인데 런타임이 3xx를 따라감(자격이 `Location`으로 나간다) · 정지시킨 호출 하나가 정지 시작부터 3,500 ms(3 s + 여유 0.5 s) 안에 끊기지 않음(요청 전체가 아니라 호출 하나 기준 — F-14 · G-18)
   - ⑦ VD-T092-7 — 상류가 받은 POST에 `content-length`가 없거나 본문 길이 0(U-2)
   - ⑧ VD-T092-8 — 계약 행 밖의 표준 메서드가 BFF 404 problem으로 답하지 않음 · HEAD · OPTIONS에서 부수효과(`Set-Cookie` ≥ 1 또는 상류 호출 ≥ 1) · 프레임워크가 답한 응답에 `Set-Cookie` ≥ 1
   - ⑨ VD-T092-9 — 라우트마다 gateway 인스턴스가 따로
   - ⑩ VD-T092-12 — `next build` 경로 표가 정확 집합(합격선 6 — F-16)이 아님 · `typecheck` exit ≠ 0 · 빌드 뒤 시험 수집 수가 변함(잰다: ⑨ CP-2 1 · 2 — 거름 없는 `vitest list` 등록 수를 build 전과 OpenNext 빌드 뒤로 대조 · G-5 · H-3)
   - ⑪ VD-T092-13 — 클라이언트 표식 값이 상류가 받은 헤더 값 · URL · 본문 어디에든 보임 · 계약 :61이 「옮기지 않는다」고 적은 이름이 보임 · 계약 표의 이름이 빠짐 · (⑨에서) CP-S가 확정한 전송 헤더 허용 목록 밖의 이름이 보임(U-7)
   - ⑫ VD-T092-16 — BFF 라우트의 응답이 프레임워크의 빈 500(`x-request-id` · `x-content-type-options` 없음 · problem 아님 · 본문 0 — preview는 OpenNext `cache-control`만 붙는다 · G-7)으로 나감(어댑터의 마지막 방어선이 받지 못함 — C-26 · F-14)
   - 질문으로 멈추는 것: VD-T092-10 — dry-run gzip이 예산의 80%를 넘음(U-5).
   - VD 표가 「기록」이라고만 적은 것(VD-T092-1 · 11 · 14 · 15와 각 행의 기록 몫)은 수 · 이름 · 상태만 적고 넘어간다.
10. **그대로여야 하는 것**: `node e2e/lib/launch.mjs selftest` 213 · `selftest-browser` 30 · `list` `site=9` · content 398 · events 267.
11. **run-all**: `pwsh -NoProfile -File tests/run-all.ps1` → `PASS web-scaffold`(넓힌 명령 — C-11) · `PASS content` · `PASS e2e-selftest` · `PASS agent-layer` · `PASS codex-parity` · 실패는 T091 마감 때와 같은 알려진 기준선뿐(build-notes 「T091」 합격선 9 기록).
12. **승인 시험 불변**(C-22): `git diff --numstat HEAD -- apps/web/src/lib/gateway.test.ts` = 정확히 `54 0` · `apps/web/src/lib/__tests__/fake-upstream.ts` = 정확히 `1 1` · `git diff HEAD -- <그 두 파일>`의 sha256 = Ⓟ에서 build-notes에 적은 사전 지정 패치의 값 · 그 밖 `apps/web/src/lib/__tests__/**` · `e2e/**` · `apps/web/scripts/bundle-budget.test.mjs` diff 0.
13. **위생**: CI 꼴 gitleaks staged 0 · `git status` = 지정 파일 · 스테이징 diff에 로컬 절대 경로 · 사설 IP · 비밀 꼴 리터럴 0 · 저장소에 `.dev.vars*` · `.env*`(`.env.example` 밖) 0 · 부산물은 gitignore 자리뿐(`apps/web/.next/` · `apps/web/src/generated/` · `next-env.d.ts` · `*.tsbuildinfo` · `node_modules/.vite` · `.superpowers/t092/`) · Next · OpenNext · wrangler 실행 기록 머리에 TE 다섯 이름(컨테이너는 + `CI`)과 「`NODE_ENV` 없음」(판정 R-14 · 〔B-15〕 — Next CLI는 이미 있는 `NODE_ENV`를 그대로 쓴다: NX `dist/bin/next`:80) · 컨테이너 로그 · wrangler 출력 원문은 build-notes로 옮기지 않는다(수 · 이름만) · 「계약 먼저」의 기준선(〔B-16〕): Ⓒ 직후 세 파일(`contracts/bff-api.md` · `.claude/rules/web.md` · `contracts/hostnames-and-access.md`)의 사본과 sha256을 `.superpowers/t092/evidence/contract-first/`에 두고, 커밋 ③ 직전에 사본과 작업 트리를 대조해 차이가 ⑪이 채운 자리(`<결과 한 줄>` · `<날짜>`)뿐인지 본다.

### 1-2. 착수 전 기대(올바른 이유의 빨강 — 초안 r0 2026-12-01 09:41Z–09:50Z 실측 · 비판 B가 다시 재서 같은 수 · HEAD `19b45ee`)

| 명령 | 지금 출력 | 증거 |
|---|---|---|
| `pnpm --filter @jt/web --fail-if-no-match test` | `Test Files  2 failed \| 11 passed (13)` · `Tests  323 failed \| 99 passed (422)` · exit 1 · 원인 둘 = `Cannot find module '/src/lib/gateway'`(93블록 · 323사례) · `Cannot find module './bundle-budget.mjs'`(1) | `.superpowers/t092/evidence/r0/web-test.log` |
| `… exec vitest run src/` | `Test Files  1 failed \| 1 passed (2)` · `Tests  323 failed \| 28 passed (351)` · exit 1 | `r0/web-src.log` |
| `… exec vitest run --dir tests` | `Test Files  10 passed (10)` · `Tests  71 passed (71)` · exit 0 | `r0/web-tests-dir.log` |
| `… exec vitest run --exclude "scripts/**"` | `Test Files  1 failed \| 11 passed (12)` · `Tests  323 failed \| 99 passed (422)` · exit 1(bundle-budget만 빠진다) | `r0/web-exclude-scripts.log` |
| `… exec vitest run src/lib/gateway.test.ts -t "G0-2\|G14"` | `Tests  6 passed \| 323 skipped (329)` · exit 0(T091 몫 그대로) | `r0/web-imageloader.log` |
| `tsc --noEmit --incremental false -p apps/web/tsconfig.json`(시험 포함 전체) | exit 2 · 24줄 = TS2348 23(`__tests__/oracles.test.ts` — fu:133 형) + TS2307 1(`gateway.test.ts` — `./gateway` 부재) · 저장소 변화 0 | `r0/tsc-full.log` |

- ⓪ 설치 뒤에도 같은 꼴이어야 한다(⓪-7 — jose가 시험 해석을 바꾸지 않았는지). 달라지는 것은 pk-3뿐이다(시험 먼저 고친 기대가 초록이 된다).
- 사전 지정 diff(D8)를 적용한 직후의 기대: 시험 = 331사례 · `325 failed | 6 passed`(G8-3b 두 행도 모듈 부재로 빨강) · 전체 tsc = **1줄**(TS2307만 — TS2348 23 → 0). TS2307은 조각 ①에서 `src/lib/gateway.ts`가 생기면 사라진다.
- T092 새 시험의 조각별 첫 빨강(D9): 대상 모듈 부재(정적 import 실패 = 그 파일 수집 실패 — 조각의 첫 빨강으로만 인정한다). 대상이 생긴 뒤의 빨강은 사례마다 「기대 동작 없음」(단언 실패)이어야 한다 — 구문 · 적재 오류면 안 된다.
- pk-2 · pk-3은 기대값을 먼저 고쳐 빨강을 본다(pk-3: `dependencies 키 집합` 불일치 · pk-2: `scripts.typecheck` 불일치).

### 1-3. 초록이 되는 순서

| 대상 | 초록이 되는 때 |
|---|---|
| cfg pk-3(jose 포함 기대) | ⓪ 설치 직후 |
| 전체 tsc의 TS2348 23 | D8 사전 지정 diff(fu:133) 직후 |
| cfg pk-2 · 전체 tsc의 TS2307 · `typecheck` 사슬 | 단계 Ⓟ(pk-2 — D13) · 조각 ①(`gateway.ts`가 생겨 TS2307이 사라진다) — 사슬 exit 0은 조각 ⑧의 합격선 5 |
| T089 순수 함수 · 표면 — G0-1 · G1-3 · G2-4 · G10-9 · G16-1(24) | 조각 ① → `gateway.test.ts` 30 passed(T091 몫 6 포함) |
| T089 login — G1-1 · G1-2 · G2-1–G2-3 · G13-3(34) | 조각 ② → 64 |
| T089 callback — G2-5 · G3 전부 · G4-1 · G9 · G13-9의 `[callback]` 행 · G13-4 · G13-5 · G17-1 callback(37) | 조각 ③ → 101 |
| T089 session · health — G4-2 · G4-3 · G5-1–G5-4 · G6-3 · G6-4 · G15 전부와 `session` · `[session]` · `[health]` 행(G4-4 · G6-1 · G6-2 · G8-3 · G8-3b `[session inactive]` · G9 · G13-9)(51) | 조각 ④ → 152 |
| T089 refresh · proxy — G5-5 · G7 전부 · G8-1 · G10-1–G10-8 · G11-14–G11-17 · G12-1 · G12-2 · G13-6 · G13-8 · G16-2–G16-4와 `refresh` · `proxy` 행(G4-4 · G6-1 · G6-2 · G8-3 · G9 · G11-1 · G13-9 · G17-1)(111) | 조각 ⑤ → 263 |
| T089 logout — G8-2 · G11-2–G11-13 · G12-3 · G13-1 · G13-2 · G13-7 · G16-5와 `logout` 행(G4-4 · G8-3 · G8-3b `[logout all_devices:true]` · G9-1 · G11-1 · G13-9 · G17-1)(68) | 조각 ⑥ 끝 → **331 passed**(T092 몫 325) · `vitest run src/` 353 |
| T092 `gw` · `cc` · `sg-1`–`sg-4` | 조각 ①–⑥(조각마다 자기 몫 — D9 표의 계획 수 11 · 13 · 41 · 26 · 40 · 31) |
| T092 `ad` · `rf` · `sg-5` | 조각 ⑦(계획 수 42) |
| T087 h-8(로컬) | 조각 ⑧(통합)의 합격선 7 |
| T087 h-7 · prod 9건 · US5 AC3의 200 | T081 · T093 · T094 뒤 T095 |
| T088 bb-1–bb-9 · 전체 `test` exit 0 | T093 |
| VD-T092-a(`e2e/revocation.spec.ts` dev 체인) · 로그인 흐름 | T081 뒤(UD-1을 다시 여쭌 뒤 — t086:1017) |

### 1-4. report 편차 후보(`/finish`가 report.md 「편차」로 옮긴다)

| 번호 | 내용 | 근거 |
|---|---|---|
| 92-1 | Workers Secrets 투입(문면 T092)을 T093 첫 배포 · T081 뒤 운영자 블록으로 — Worker 0 · client secret 원천 0 · Vault 시드 0 · Worker가 없을 때 `secret put`은 빈 draft Worker를 만든다(사용자 결정 2026-12-01) | Q1 · W-1 |
| 92-2 | 문면의 쿠키 이름 `jt_session` · Vault 경로 `kv/prod/web/*` · `wrangler secret put` 네 이름 한 줄 꼴은 계약(`__Host-jt_session` · 세 경로)과 wrangler 4.168.0 CLI(키 하나씩)를 따른다 | W-7 · W-8 · W-9 |
| 92-3 | `force-dynamic`을 7라우트 전부에(문면은 프록시만 명시) | W-10 |
| 92-4 | 내부 모듈 분할(`src/lib/bff/**`)과 어댑터 파일(`src/lib/bff-adapter.ts`) — 문면 · plan은 `src/lib/gateway.ts` 하나 | W-18 · C-17 |
| 92-5 | jose 6.2.18 설치(lock +8 −0 · 새 이름 하나) · ulid 미설치(t091 인계와 다름) | Q2 · W-2 |
| 92-6 | U-6: 승인된 T089 도우미 fu:133 한 줄 고침 · `typecheck` 사슬에 시험 포함 tsc 추가 · T091 시험 pk-2 · pk-3 기대 변경 | Q3 |
| 92-7 | 승인된 T089 시험 파일에 `G8-3b` 두 행 추가(t086 정정 노트 14 인계 — 추가만 54줄 · 삭제 0). t086의 「G8-3에 두 행을 더한다」를 기존 표에 끼우지 않고 따로 블록으로 실은 것은 컨트롤러의 실행 꼴이다(〔A-6〕) | C-2 · C-22 |
| 92-8 | 로그인 · 로그아웃 UI · 클라이언트 규약 ①–④ · `return_to` 인코딩 · pg-7 CSRF 읽기 예외를 UI가 생기는 과제로(계약 담당 문구 보정) | Q4 · W-3 |
| 92-9 | 계약 · 규칙 「T092 보정」: 사용자 승인 묶음 a–j + 컨트롤러가 보탠 k–v(C-19 — 성격은 닫힘 · 읽기 · 강제 · 위임된 선택으로 항목마다 다르다) + r1 · 확정이 더한 문장(방어선의 닫는 꼴 · 어댑터의 마지막 방어선 · 끊긴 요청에서도 처리가 끝나는 까닭(OpenNext 래퍼 — 사실) · 상류 헤더 집합의 범위와 실측 목록 · 프레임워크 · 런타임 응답(상태는 런타임마다 다르다) · 설정 무효 한 줄의 집합별 표식 · logout 본문 읽기 오류 · 접는 꼴의 실측 사실 · 실행 환경이 붙이는 응답 헤더) + 확정 검증이 더한 프레임워크 리디렉션 `Location`의 판정(계약 :45 · :55 · 규칙 :24 · :25 — G-1) + 사용자 결정 U-3의 origin 문장(계약 :15 · :41 · 규칙 :31 — G-2). Q5 밖의 문장은 설계 확정 때 §0-5 표로 사용자에게 알리고 이견만 받았다(계약 선적용 전). 계약 · 규칙 문장은 빌더 조각 전에 작업 트리에 먼저 적었다(규칙:10) | Q5 · U-3 · C-19 · C-25 · C-26 · C-28 · F-1 · F-10 · F-12 · F-15 · F-19 · G-1 · G-2 · §0-5 · §4-2 |
| 92-10 | 인가 scope는 코드 상수(`AUTHORIZE_SCOPE`) — 계약 고정은 T081 | Q6 |
| 92-11 | vars `WEB_BFF_CLIENT_ID`를 T081로(t091 인계 「T092가 더한다」와 다름) — 그때까지 배포 · 로컬 BFF는 설정 무효 503 | Q7 · W-4 |
| 92-12 | `.claude/settings.json` deny 두 줄(`Read(**/.dev.vars*)` · `Read(**/.env*)`) — t077 G-6 일부를 앞당김(H-9). 한계(〔B-17 ③〕 — 결정은 그대로): 이 두 줄이 막는 것은 내장 파일 도구와, 분석되는 Bash 명령 가운데 인식되는 파일 명령까지다. 파일 이름을 대지 않는 읽기(`grep -r` 꼴)와 스스로 파일을 여는 하위 프로세스(Node 스크립트 · dev 초기화를 거친 `next dev`)는 남는다(위험 R-30) | Q8 |
| 92-13 | 어댑터 env 대체 원천 = `{}`(t086 VD-T092-2의 「→ `process.env`」와 다름) | C-3 · W-5 |
| 92-14 | isolate 안 single-flight 미구현 — 측정만(t086 VD-T092-1의 「어긋나면 구현」과 다름 · 측정 전에 미구현을 확정했다 — 〔브리프 K-12〕는 「측정 뒤 정한다」) · T081(VD-T089-12) 뒤 재검토. t073:2315의 같은 이름 VD(동시 refresh 둘째 `invalid_grant`의 Workers 캡처 · `refresh_token_threshold` 완화 결정)는 라이브 Authentik이 필요해 T081로 넘겼다 | C-13 · W-6 |
| 92-15 | 표준 일곱 밖 메서드와 프레임워크 · 런타임이 핸들러 앞에서 답하는 응답(맞는 라우트 없는 `/api/*` · 빈 캐치올 · 308 · 캐치올 자리의 깨진 퍼센트 500 — 상태는 런타임마다 다르다)은 BFF 응답 밖 · OpenNext가 404 · 500의 `cache-control` 값을 바꾼다 · Worker에서 `cache: "no-store"`가 지워진다 | Q5 d · e · f · W-11 · W-13 · F-10 |
| 92-16 | identity-admin의 chunked 본문 방어는 BFF 어댑터에서만 닫는다(pod 변경 0) · `next start` 압축 설정은 그대로(로컬 헤더 판정에서 셋 제외) | N1 · N2 · C-4 · C-18 |
| 92-17 | 「설정 오류 이름 isolate 1회 로그」는 gateway가 아니라 어댑터가 낸다(요청 줄 9키와 별개의 한 줄 — 계약 :128 보정). 「1회」는 무효 이름 집합마다 처음 한 번이다(C-28) | Q5 h · W-12 · C-28 |
| 92-18 | jose 근거 문구(규칙 :16 · 계약 :136 · `next.config.ts` 주석)를 VD-T089-5 실측대로 정정 — `serverExternalPackages: ['jose']`는 유지 | C-12 · W-14 |
| 92-19 | T092 로컬 실측에서 잴 수 없어 뒤로 간 것: 로그인 흐름(Authentik) · `/api/health` 200(AC3) · 엣지 동작(URL 정규화 · Cache Rule · Workers Logs의 헤더 캡처) · 비중계 상류 응답(엣지 530 · Traefik · Access가 만든 응답)과 `CF_Authorization`의 실제 꼴(계약 :45가 「VD T092」로 적었던 것 — T093 M14로) · 끊긴 요청에서 OpenNext 래퍼 `waitUntil`의 배포 동작 · 하위 요청 URL 질의(`/session/check?sub=…&sid=…`)의 Workers 관측 노출 · absolute-form 요청 줄과 TRACE의 엣지 동작 · 엣지 뒤 배포 꼴의 요청 origin(U-3의 남은 트리거) · dev 체인 revocation.spec | W-15 · W-20 · §0-5 #33 · §3 · §5-2 |
| 92-20 | `next dev`의 Cloudflare 맥락 초기화(`initOpenNextCloudflareForDev`)를 T092에 넣지 않고 T081 「web 설정 묶음」으로 넘겼다(t091 §5-2 인계와 다름) — 그때까지 `next dev`의 BFF는 설정 무효다(사용자에게 §0-5 #27로 알림) | 판정 R-4 · C-3 · W-19 |
| 92-21 | 문면에 없는 어댑터 동작 하나: gateway 밖의 예외를 계약 꼴 503으로 답한다(프레임워크의 빈 500 대신 — CP-S S14). 끊긴 요청의 처리는 어댑터에 두지 않았다 — OpenNext 필수 래퍼가 핸들러 전체를 `ctx.waitUntil`에 이미 올린다(r1의 어댑터 등록 결정을 확정에서 거뒀다 · 사실은 계약 :41 한 문장) | C-25 · C-26 · F-1 · §0-5 #14 · #18 |
| 92-22 | OpenNext · workerd의 멈춤 조건을 구현 전에 컨트롤러 스파이크(CP-S — 대역 gateway · 사본 한정 · 커밋 0)로 먼저 쟀다(S1–S15 · 멈춤 해당 1 = S3 `Host` → 사용자 결정 U-3 (A) 기록 · 문면과 어긋나지만 계약상 아님 1 = S7 접는 꼴 → F-12) — 결과는 §3 「CP-S 결과」 · 부록 B | 판정 R-5 · C-20 · §3 |

### 1-5. 다른 과제와의 경계(끌어오지 않는다)

| 과제 | 그 과제 몫 | T092가 하는 것 | T092가 하지 않는 것 |
|---|---|---|---|
| T080 | Authentik 배포 · provider 블루프린트(`web-bff` · `web-bff-dev` · redirect · post-logout · 전용 invalidation 흐름 · scope 매핑 · `sid`) — t086:994 | scope 상수를 한 곳에 둔다(블루프린트가 따른다 — Q6 · 다섯째 이름은 scope 이름 `tenant`이고 클레임 이름 `tenant_id`와 다르다 — W-21) · `refresh_token_threshold` 검토 필요를 인계한다(C-13) | Authentik 설정 · 블루프린트 · client id 값 |
| T081 | provider 생성 · VD-T089-4 · 7–12 실측 · 웹훅 매핑 — t086:995 | 계약 :39에 「T081 뒤 확정」 문장 · 계약 :15에 「값은 T081」 문장 | **「web 설정 묶음」**(web-builder 조각 — T085 dev 체인 착수 전): `WEB_BFF_CLIENT_ID` 값 · wrangler vars · wc-7 · wc-8(Q7) · scope 계약 고정(Q6) · `next dev`의 dev 초기화(`initOpenNextCloudflareForDev` — 판정 R-4 · W-19). 그 밖: 세션 쿠키 4,096 상한 규칙(D-9) · logout `invalid_grant` 갈래 재검토 · 로그인 흐름 실측 · t073:2315의 동시 refresh 캡처와 완화 결정(W-6) · VD-1이 옵션 A면 `actor_token`(W-23) · Vault `kv/{env}/authentik/web-bff` 시드(provider 생성 때 — W-1) |
| T084 | 키 생성 런북 · `v2.` 키 고리 — t086:996 | 키 꼴 검사(`validateEnv`) · 대소문자 무관(C-9) | 키 생성 · 회전 · Vault `kv/{env}/web/session` 시드(W-1) |
| T085 | dev 체인 E2E(`next dev` localhost:3000 · VD-T085-b · 이 기기 로그아웃 2 s) — t086:997. tester 과제다 — 제품 설정(`next.config.ts`)은 고치지 않는다 | 「로컬 비밀 = `apps/web/.dev.vars`」 문구(계약 · 규칙)뿐이다 — `next dev`가 env를 얻는 길(dev 초기화)은 T081 「web 설정 묶음」이 넣는다(판정 R-4) | `next.config.ts`의 dev 초기화 · `.dev.vars` 파일 작성(실제 dev 자격) · 라이브 dev 호출 |
| T093 | `scripts/bundle-budget.mjs` · ci.yml web job(typecheck · vitest · OpenNext build · bundle-budget · Playwright site) · `deploy-web.yml` · 첫 배포 · Workers Secrets 투입 블록(Q1) · VD-2 · 엣지 측정(M14) · VD-T091-16 | `typecheck` 스크립트가 시험까지 본다(CI가 그대로 부른다) · run-all 슬롯 명령 넓힘 · 로컬 dry-run 크기 기록(VD-T092-10) · T093 블록이 지킬 것 목록(§5-2) | CI 배선 · 배포 · Secrets 투입(+ `kv/{env}/access/web-bff` 시드 — W-1) · `secrets.required` 결정(D-5) · Workers Logs 결정(D-7) · 임시 Cache Rule · e2e/README.md · e2e.md 문구 · 엣지에서만 잴 수 있는 것(M14 — 비중계 상류 응답의 실제 꼴 · 끊긴 요청에서 OpenNext 래퍼 `waitUntil`의 동작 · 하위 요청 URL 질의의 관측 노출 · absolute-form 요청 줄 · TRACE · 엣지 뒤 요청 origin(U-3)) |
| T094 | 도메인 전환 | 없음 | 계약 :9의 `www.` 표기 정리(인계 — §4-3) |
| T095 | prod hello 9 · h-7(`/api/health` 200 · `upstream_ms`) · CPU p95 | `/api/health` 라우트 · `upstream_ms` 본문 · 로그 | prod 측정 · CPU(JWE · JSON 처리) 판정 |
| T098 | UD-10(Traefik 접근 로그의 `/session/check` 질의 원문 `sub` · `sid`) | 질의 꼴은 계약 그대로(코드 영향 0) | 로그 설정 |
| SP-2 | 로그인 · 로그아웃 UI · 클라이언트 규약 ①–④ · pg-7 예외 · CSP · 회복 규약(프록시 503이 되풀이되면 refresh 한 번 → 401이면 재로그인 — 위험 R-29) · callback `error=`의 「취소」 UX | BFF 응답(헤더 `x-end-session-url` 등)을 계약대로 낸다 | 표시 코드 · 클라이언트 컴포넌트 · `/api/session`을 부르는 페이지 코드 |

## 2. 결정

### D1 범위 · 산출물

- **바꾸는 것**
  - 컨트롤러
    - 커밋 ①: 이 설계(`specs/003-platform-foundation/design/t092-design.md`) · build-notes 「## T092」 머리 · `.claude/settings.json` deny 두 줄(Q8).
    - ⓪(D3): `apps/web/tests/config.test.ts` pk-3 기대(시험 먼저) → `apps/web/package.json`(`dependencies.jose`) · `pnpm-lock.yaml`.
    - 사전 지정 diff(D8): `apps/web/src/lib/__tests__/fake-upstream.ts`:133 한 줄 · `apps/web/src/lib/gateway.test.ts` `G8-3b` 블록 추가 · cfg pk-2 기대 + `package.json` `scripts.typecheck` 한 줄.
    - 계약 선적용 · 문서 · 슬롯: §4-1(계약 · 규칙 문장은 빌더 조각 전에 작업 트리에 먼저 — D13).
    - `apps/web/next.config.ts` 주석 둘(jose 근거 · 형 검사 — §4-2 · ⑪): 코드 줄은 그대로다. dev 초기화 블록은 넣지 않는다(판정 R-4).
    - 설계 확정 전 스파이크 CP-S(§3 — 저장소 밖 사본 · 커밋 0).
  - 빌더(web-builder opus)
    - `apps/web/app/api/**/route.ts` 일곱 · `apps/web/src/lib/gateway.ts` · `apps/web/src/lib/bff/**` · `apps/web/src/lib/bff-adapter.ts`
    - `apps/web/tests/bff-*.test.ts` 다섯(`gateway` · `cache` · `adapter` · `routes` · `source`) · `apps/web/tests/helpers/gateway-harness.ts`
    - 빌더는 `next.config.ts` · `apps/web/tests/config.test.ts`를 비롯한 기존 파일을 고치지 않는다(새 파일만 만든다).
- **바꾸지 않는 것**
  - 승인 시험: `apps/web/src/lib/gateway.test.ts` · `src/lib/__tests__/**`(D8의 두 자리 밖) · `apps/web/scripts/bundle-budget.test.mjs`(T088) · `e2e/**` · `playwright.config.ts` · 루트 `package.json`
  - `apps/web/wrangler.jsonc`(Q7 — vars 그대로 · wc-1–wc-8 그대로) · `apps/web/open-next.config.ts` · `tsconfig.json` · `tsconfig.build.json`(ts-1 · ts-2 그대로)
  - 표시 코드 전부(`app/[lang]/**` · `src/design/**` · `src/i18n/**` · `src/content/**` — Q4) · `apps/web/tests/page.test.tsx` pg-7
  - `apps/identity-admin/**`(N1 — pod 변경 0) · `infra/**` · `.github/workflows/**`(T093) · `pnpm-workspace.yaml` · 루트 `.gitignore`(`.dev.vars` 견본 파일은 두지 않는다 — 이름은 계약 로컬 행에 적는다)
  - spec · plan · tasks 문면(tick만) · ADR 본문 · t086 · t091 설계(닫힌 과제)
  - 라이브 · 배포 · 자격 0(`wrangler login` · `--remote` · `wrangler secret` · 인증이 필요한 명령 0 — 빌드 · dry-run · 로컬 미리보기만)
- **네트워크**: 외부 전송은 npm 레지스트리에서 의존을 받는 것뿐이다(⓪ 설치 · 컨테이너 사본의 frozen 설치 · corepack). Next · OpenNext · wrangler 실행은 TE env로 텔레메트리 · 지표 · 배너 경로 업데이트 확인 · `cf.json` 받기를 끈다(t091 C-23 그대로 — 조건부 업데이트 확인 세 경로는 `--network none` 단계가 막는다). 시험은 네트워크 0이다 — 전역 `fetch`가 불리면 그 사례가 실패한다(iv:70–:96 — 새 `gw` 시험도 같은 불변식을 설치한다). 컨테이너 실측은 설치(CP-1) 밖의 모든 단계를 `--network none`으로 돌리고(판정 R-6 — 예외는 Windows `site` 한 건), 상류는 컨테이너 안 루프백 가짜뿐이며, 사본의 두 URL은 CP-0에서 해석되지 않는 RFC 2606 이름으로 먼저 바꾼다(C-20).

### D2 디렉터리 트리(T092 뒤 — 새 것 · 바뀌는 것만 표시)

```
apps/web/
├── app/
│   ├── [lang]/…                              (T091 — 그대로)
│   ├── route.ts                              (T091 — 그대로)
│   └── api/                                  ← 새(Route Handler 일곱 — 그 밖 파일 0 · rf-1)
│       ├── auth/
│       │   ├── login/route.ts
│       │   ├── callback/route.ts
│       │   ├── logout/route.ts
│       │   └── refresh/route.ts
│       ├── session/route.ts
│       ├── health/route.ts
│       └── proxy/[pod]/[...path]/route.ts
├── src/lib/
│   ├── gateway.ts                            ← 새 — 공개 표면(T089 API + AUTHORIZE_SCOPE 다시 내보내기 + 형) · createGateway가 7 핸들러를 조립 · 최종 방어선
│   ├── bff-adapter.ts                        ← 새 — 런타임 접점(env 원천 · deps · 싱글턴 · 설정 무효 한 줄 · 마지막 방어선)
│   ├── bff/                                  ← 새 — 내부(gateway.ts와 서로만 import · 주입 의존으로만 밖에 닿는다)
│   │   ├── constants.ts                      쿠키 이름 · Max-Age · 라우트 템플릿 · 프록시 정적 맵 · AUTHORIZE_SCOPE · CACHE_MAX_ENTRIES · 상한 · logout 본문 문법(이름 고정 — C-17)
│   │   ├── cache.ts                          createBoundedCache(limit) — isolate 캐시 둘의 공장(이름 고정 — C-27)
│   │   ├── env.ts                            validateEnv · 설정 파생(키 바이트 · 엔드포인트 URL)
│   │   ├── paths.ts                          isSameOriginPath · return_to 판독 · matchProxyRoute
│   │   ├── seal.ts                           봉인 · 복호(jose) · 평문 꼴 판정 · s256 · base64url · hex
│   │   ├── cookies.ts                        Cookie 헤더 판독(중복 판정) · Set-Cookie 직렬화(설정 · 삭제)
│   │   ├── respond.ts                        요청 맥락(닫는 꼴 · 회전 쿠키) · 공통 헤더 · problem · JSON · 로그 한 줄
│   │   ├── upstream.ts                       3 s 호출기 · 하류 요청 조립 여덟(한 곳) · 응답 판독
│   │   ├── session.ts                        세션 관문(쿠키 → 복호 → 폐기 확인) · 캐시 둘 · 교환 토큰 확보
│   │   └── routes/{login,callback,logout,refresh,session,health,proxy}.ts
│   ├── gateway.test.ts                       (T089 — G8-3b 블록 추가만 · D8)
│   ├── __tests__/…                           (T089 — fake-upstream.ts:133 한 줄만 · D8)
│   └── image-loader.ts · image-fallback.ts   (T091 — 그대로)
├── tests/
│   ├── bff-gateway.test.ts                   ← 새(gw — 하네스 자기 시험 gw-hs 포함)
│   ├── bff-cache.test.ts                     ← 새(cc — 내부 캐시 모듈 단위 · 상한 배선)
│   ├── bff-adapter.test.ts                   ← 새(ad)
│   ├── bff-routes.test.ts                    ← 새(rf — 라우트 파일 · 서버 진입점 인벤토리)
│   ├── bff-source.test.ts                    ← 새(sg)
│   ├── helpers/gateway-harness.ts            ← 새(C-1 — 시험 파일 아님 · 수집 대상 밖)
│   ├── config.test.ts                        (pk-2 · pk-3 기대만 — 컨트롤러 · D8)
│   └── …                                     (T091 — 그대로)
├── next.config.ts                            (주석 둘만 — jose 근거 · 형 검사 · nc-2 바늘 유지 · dev 초기화 0)
├── package.json                              (dependencies.jose · scripts.typecheck)
└── wrangler.jsonc                            (그대로 — Q7)
```

- `src/lib/bff/` 아래 파일 수 · 이름은 기본 꼴이다 — 빌더가 합치거나 더 나누면 보고한다(C-17). 지켜야 하는 것은 넷이다: ① 공개 표면은 `gateway.ts` ② 런타임 접점은 `bff-adapter.ts` 하나 ③ 하류 요청(헤더 · 본문 · URL)은 `upstream.ts` 한 곳에서만 만든다(t086 정정 노트 14 「라우트 · 갈래와 무관한 한 곳」) ④ 시험이 직접 가리키는 내부 파일 둘은 이름과 export가 고정이다 — `bff/constants.ts`(`AUTHORIZE_SCOPE` · `CACHE_MAX_ENTRIES`) · `bff/cache.ts`(`createBoundedCache`).
- 서버 진입점은 여덟이 전부다 — `app/route.ts`(T091)와 BFF 라우트 일곱. `pages/` · `middleware.*` · `proxy.*` · `instrumentation*` · 다른 자리의 `route.*`는 0이다(rf-1 — 판정 R-9). `app/` 아래 Next 메타데이터 라우트 이름의 코드 파일(`sitemap` · `robots` · `manifest` · `opengraph-image` · `twitter-image` · `icon` · `apple-icon` — 뒤 넷은 숫자 한 자리 접미 `icon1` 꼴 포함 · Next 이름 규칙 그대로)도 0이다 — Route Handler로 빌드되는 서버 코드다(rf-1 ④ — F-16 · G-15).
- 새 표시 코드는 0이다. `src/lib/**`(표시 lib 둘 밖)와 `app/api/**`는 pg-7 범위 밖이고(`apps/web/tests/page.test.tsx`:97–:100), bd-2 원천 가드는 새 파일도 스캔한다(`apps/web/tests/boundary.test.ts`:53–:56 — `@jt/content` import · `'use server'` 0).

### D3 ⓪ jose 설치 절차(컨트롤러 · Q2)

**〔사전 해석〕**(`.superpowers/t092/evidence/preresolve/summary.txt` — 저장소 밖 사본 · 빈 store · `--lockfile-only --ignore-scripts` · pnpm 10.34.9 · 정책 원본)

| 항목 | 값 |
|---|---|
| 매니페스트 변경 | `apps/web/package.json` `dependencies`에 `"jose": "6.2.18"` 한 줄(키 정렬 — `web-package.diff` +1 −0 · `description` 그대로) · sha256 `3278b12c265ce2d3…` |
| 해석 | exit 0 · resolved 562(561 → 562) · downloaded 0 · `ERR_PNPM_*` 0 · 「Ignored build scripts」 줄 0 |
| 기대 lock | `expected-pnpm-lock.yaml` sha256 **`6468f95be76a9c48501be853e116c3b614bfd834a47055d36630dcb9c0985d7c`** · 5,459줄 · 180,941 B · CR 0 |
| HEAD 대비 | **+8 −0**(`lock.diff`): importer `apps/web` 3줄 · `packages:` 3줄 · `snapshots:` 2줄 — HEAD lock sha256 `60712f9bd038e38c…`(5,451줄 · 180,719 B) |
| 새 이름 | `jose@6.2.18` 하나 · 빠진 이름 0 · 판이 바뀐 기존 항목 0 |
| integrity | `sha512-doV4thUw…cDEg==` = 레지스트리 `dist.integrity`(2026-12-01 조회) = 조사 R2가 받은 tarball의 sha512(초안 r0 재계산) |
| 설치 스크립트 이름 집합 | HEAD와 같다 — {`esbuild@0.28.2 [postinstall]`, `workerd@1.20261123.1 [postinstall]`}. jose는 `scripts` · `dependencies` · `bin` 0 |
| 신뢰 · exotic · 숙성 | trustedPublisher(github) + SLSA v1 provenance · 6.1.1 이후 비TP 판 0(〔R2 §1-1〕) → 강등 0 · exotic 0(레지스트리 tarball · 전이 의존 0) · 게시 2026-11-18T21:41:11Z(숙성 충족) |
| 경고 | 「1 deprecated subdependencies found: node-domexception@1.0.0」 — HEAD lock에 이미 있던 것(새 경고 아님) |
| 재현 | 조사 R2(05:33Z쯤) = 초안 r0 재현(09:36Z — `logs/repro-r0.log`) = `tools/rerun.sh` 확인(09:43Z — `logs/rerun-check-1.log` `expected-lock=SAME`) — 세 번 바이트 동일 |

- **시각 안정**: 전이 의존이 0이고 정확 판이라, HEAD lock이 그대로인 동안 기대 lock은 시각에 따라 바뀌지 않는다(T091 ⓪의 숙성 창 규칙 · ±15분 규칙이 필요 없다). latest 6.2.19(게시 2026-11-30T18:06:07Z)는 2026-12-03T18:06Z부터 숙성을 채우지만 정확 판 고정이라 영향 0이다.
- **넣지 않는 것**: ulid(C-21) · `@cloudflare/workers-types`(env는 `Record<string, unknown>`으로 읽는다 — D5) · `server-only` · 쿠키 · OAuth 라이브러리(FR-027 「인증 라이브러리」 금지).

**⓪-0 시험 먼저**: cfg :88 `DEPENDENCIES`에 `'jose'`를 더하고(`['jose', 'next', 'react', 'react-dom']`) :225의 금지 이름 배열에서 `'jose'`를 뺀다(`'ulid'`는 그대로 · :222 주석 갱신) → `pnpm --filter @jt/web --fail-if-no-match exec vitest run --dir tests config.test.ts -t "pk-3"` → 빨강(`pk-3 dependencies 키 집합` — 매니페스트에 jose가 아직 없다). 그 밖 pk · wc · nc · oc · ts 사례는 초록 그대로.

**⓪-1 env 가드**(t091 D3 ⓪-1 꼴): `HTTP_PROXY` · `HTTPS_PROXY` · `ALL_PROXY` · `NODE_OPTIONS` · `NODE_TLS_REJECT_UNAUTHORIZED` · `NODE_EXTRA_CA_CERTS` · `NODE_ENV`(판정 R-14 · 〔B-15〕 — Next CLI는 이미 있는 값을 그대로 쓴다: NX `dist/bin/next`:80 · 이 가드는 ⓪뿐 아니라 빌더의 Next · vitest 실행과 CP에도 건다) · `npm_config_*` · `pnpm_config_*` 이름 0(대소문자 무관 · 있으면 이름만 내고 멈춘다) · `pnpm config get registry` = `https://registry.npmjs.org/` · `pnpm --version` = `10.34.9`(판 문자열 비교).

**⓪-2 매니페스트**: `apps/web/package.json` = `expected-web-package.json`(바이트 동일 — `git diff --no-index --exit-code`). 빌더는 의존을 건드리지 않는다.

**⓪-3 설치**: `pnpm --dir <repo> install --ignore-scripts`. 출력에서 `ERR_PNPM_*` 0 · 「Ignored build scripts」 줄 0 · 새로 더해진 패키지 1을 확인한다. `pnpm-workspace.yaml`은 고치지 않는다.

**⓪-4 lock 관문**
1. 작업 트리 `pnpm-lock.yaml` = `expected-pnpm-lock.yaml`(바이트 동일 — `git diff --no-index --exit-code` · sha256 대조).
2. 같은 때 `bash .superpowers/t092/evidence/preresolve/tools/rerun.sh <scratch>/t092/rerun-<n>` → 끝 줄 `expected-lock=SAME`(레지스트리 쪽이 그 사이 바뀌지 않았는지 — 바뀌었으면 1이 통과해도 멈춘다).
3. `git diff --numstat -- pnpm-lock.yaml` = `8 0` · 새 이름 = `jose@6.2.18` 하나 · integrity = 위 표.
4. `apps/web/node_modules/jose/package.json`의 `version` = `6.2.18` · `exports["."]` 조건 = `types` · `default`뿐(C-12 문구의 근거 — 이름만 기록).
5. 어느 하나라도 어긋나면 ⓪-8.

**⓪-5** `pnpm install --frozen-lockfile --ignore-scripts` 두 번 — 저장소 한 번 · 매니페스트와 lock만 복사한 빈 트리 한 번(ci.yml 꼴).

**⓪-6** `pnpm --filter @jt/events --fail-if-no-match test` → `Tests  267 passed (267)` · `pnpm --filter @jt/content --fail-if-no-match test` → `Tests  398 passed (398)`(lock이 바뀌어 CI의 events-test 방어 경로가 다시 돈다 — 로컬에서 먼저 본다).

**⓪-7** `pnpm --filter @jt/web --fail-if-no-match test` → §1-2와 같은 빨강(`Test Files  2 failed | 11 passed (13)` · `Tests  323 failed | 99 passed (422)` · 원인 둘 그대로) + `-t "pk-3"` 초록.

**⓪-8** 조건이 깨지면 되돌리고(`git checkout -- apps/web/package.json pnpm-lock.yaml` + frozen 재설치 — 시험 기대는 그대로 두어 빨강으로 남긴다) 멈춘 뒤 여쭌다(U-1). 강등 · exotic은 예외 없이 멈춘다.

**⓪-9 커밋 ②**: gitleaks staged 0 → 파일 이름으로 스테이징(`apps/web/package.json` · `pnpm-lock.yaml` · `apps/web/tests/config.test.ts`) → `chore(003-platform-foundation): T092 ⓪ 기반 — apps/web 의존 jose 6.2.18(정확 판 · lock +8 −0 · 새 이름 1) · pk-3 기대(tick 없음)`.

- push 뒤 확인(사용자 확인 — t091 D16 꼴): ci.yml 세 job의 frozen 설치 성공 · events-test `Tests  267 passed (267)` · GitGuardian.

### D4 gateway 설계(`src/lib/gateway.ts` + `src/lib/bff/**`)

행동의 정본은 계약과 T089 시험이다 — 이 절은 시험이 말하지 않는 **구조**와 **빈틈의 닫음**을 정한다. 시험과 이 절이 다르면 시험이 맞다(멈추고 보고한다).

#### D4-1 공개 표면(시험:11–:28 그대로 + 하나)

```ts
// apps/web/src/lib/gateway.ts — ESM named exports
export type GatewayEnv = Readonly<Record<string, string | undefined>>;        // 7개 이름만 읽는다
export interface GatewayDeps {
  fetch: (req: Request) => Promise<Response>;   // 유일한 상류 통로(인자는 Request 하나 · 속성 꼴로 선언한다 — sg-2 · F-13)
  now(): number;                            // epoch ms — 캐시 TTL · ID 토큰 exp · pkce created_at · upstream_ms · 로그 ts의 유일한 시계
  randomBytes(n: number): Uint8Array;       // PKCE verifier · state · CSRF 값만
  sample(): boolean;                        // traceparent sampled
  log(line: string): void;                  // 요청마다 정확히 한 줄
}
export type Handler = (req: Request) => Promise<Response>;
export interface Gateway { login: Handler; callback: Handler; logout: Handler; refresh: Handler; session: Handler; health: Handler; proxy: Handler }
export function createGateway(env: GatewayEnv, deps: GatewayDeps): Gateway;   // 던지지 않는다 · 반환 객체의 자기 키는 정확히 7개
export function validateEnv(env: GatewayEnv): readonly string[];             // 무효 · 없는 이름(정렬) — 값 0
export function isSameOriginPath(decoded: string, origin: string): boolean;
export function matchProxyRoute(rawUrl: string, method: string): { pod: string; path: string } | null;
export function s256(verifier: string): Promise<string>;
export { AUTHORIZE_SCOPE } from './bff/constants';                           // Q6 — 계약 :39가 이 파일의 이 이름을 가리킨다(값 = 'openid email profile offline_access tenant')
```

- 더하는 export는 `AUTHORIZE_SCOPE`와 형뿐이다(G0-1은 다섯 함수의 존재만 본다 — 시험:617–:619). 그 밖 내부 함수는 `gateway.ts`에서 다시 내보내지 않는다 — r1이 더한 동작(방어선의 닫는 꼴 · 캐시 상한 · 어댑터의 마지막 방어선)도 공개 표면을 늘리지 않는다(C-26 · C-27). `GatewayDeps.fetch`는 속성 꼴로 선언한다 — 메서드 꼴 선언은 원문 가드 sg-2의 「맨 `fetch(`」에 걸린다(F-13 · 〔VB-3〕 — sg-4가 속성 꼴을 허용 짝으로 고정한다).
- **`AUTHORIZE_SCOPE`의 글자열이 사는 곳은 한 곳이다**(〔A-11 ②〕): 리터럴은 `bff/constants.ts`에만 있고 `gateway.ts`는 다시 내보내기만 한다. 계약 :39가 가리키는 이름은 공개 표면의 것(`apps/web/src/lib/gateway.ts`의 `AUTHORIZE_SCOPE`)이다(D7).
- `x-request-id` = 전역 `crypto.randomUUID()` · trace-id(16 B) · span-id(8 B) = 전역 `crypto.getRandomValues`(0이면 다시 뽑는다) — `deps.randomBytes`는 시험 머리 :19대로 셋(verifier · state · CSRF)에만 쓴다. JWE IV는 jose가 봉인마다 만든다(주입 0).
- 시계는 `deps.now()` 하나다 — `upstream_ms`(호출 앞뒤의 차 · 0 이상 정수)와 로그 `ts`(`new Date(deps.now()).toISOString()`) · 요청 맥락의 진입 시각(방어선 로그 `ts`의 첫 원천 — D4-6 · F-6)도 같은 시계다. 3 s 타이머만 `setTimeout` · `clearTimeout`이다(시험:48 — `AbortSignal.timeout` 0).

#### D4-2 모듈과 의존 방향

| 모듈 | 맡는 것 | import해도 되는 것 |
|---|---|---|
| `bff/constants.ts` | 쿠키 이름 셋 · Max-Age(2592000 · 300) · 라우트 템플릿 일곱 · 프록시 정적 맵(`Map` — pod → {env 이름, 허용 경로 → 메서드}) · `AUTHORIZE_SCOPE`(글자열이 사는 한 곳) · 상한(쿠키 값 4,096 · logout 본문 1,024 B · 상류 본문 1,048,576 B · `return_to` 2,048자 · `CACHE_MAX_ENTRIES` 10,000) · logout 본문 문법 정규식(D4-9 — `const NAME = /…/` 꼴 · C-16 ①) · problem 슬러그 여덟의 title · detail 고정 문구 · 방어선 로그의 고정 표지 `ts`(`1970-01-01T00:00:00.000Z` — D4-6 · F-6) | 없음 |
| `bff/cache.ts` | `createBoundedCache<V>(limit)` → `{ get(key, now), set(key, value, expiresAt, now), delete(key), size() }` — 값은 문자열 · 수 · 불리언(과 그것들만 담은 평평한 객체)뿐 · 시계는 인자로 받는다(D4-8 · C-27) | 없음 |
| `bff/env.ts` | `validateEnv` · `resolveConfig(env)` → `{ invalid, key?, m2m?, issuer?, endpoints?, clientId?, clientSecret?, access? }`(createGateway가 한 번 계산 — 요청마다 다시 읽지 않는다) | constants |
| `bff/paths.ts` | `isSameOriginPath` · `readReturnTo(url, origin)` · `matchProxyRoute` | constants |
| `bff/seal.ts` | `seal(key, typ, payload)` · `unseal(key, typ, value)` · 평문 꼴 판정(`asSession` · `asPkce`) · `s256` · base64url · hex | `jose` · constants |
| `bff/cookies.ts` | `Cookie` 헤더 판독(이름 → 값 목록 — 중복 판정) · `Set-Cookie` 직렬화(설정 · 삭제 — 속성은 계약 :23–:27 표 그대로) | constants |
| `bff/respond.ts` | 요청 맥락(`RequestScope` — 진입 시각 `startedAt` · 닫는 꼴 `closing` · 회전 쿠키 `rotated` · 종료 주소 `endSessionUrl` 포함) · B 헤더 · problem · JSON · 302 · 204 · 로그 한 줄 · 방어선 응답(D4-6) · callback · logout의 쿠키 삭제(맥락의 `closing`을 읽어 정상 · 방어선 응답에 싣는 한 자리 — G-3) | constants · cookies |
| `bff/upstream.ts` | 3 s 호출기 `call` · 하류 요청 조립 여덟 · 토큰 응답 판독 | constants · respond(맥락 형) |
| `bff/session.ts` | 세션 관문(쿠키 → 복호 → 폐기 확인 2 s 캐시) · `VerifiedSession` 낙인 · 교환 토큰 확보(교환 캐시) · 캐시 비움 · 캐시 둘을 `createBoundedCache(CACHE_MAX_ENTRIES)`로 만든다 | constants · cache · seal · cookies · upstream · respond |
| `bff/routes/*.ts` | 라우트별 판정 순서(D4-9) | 위 전부 |
| `gateway.ts` | 공개 표면 · `createGateway`(설정 계산 · 캐시 둘 생성 · 7 핸들러 조립 · 최상위 try/catch = 최종 방어선) · `AUTHORIZE_SCOPE` 다시 내보내기 | 위 전부 |

- gateway 쪽 어느 파일도 전역 `fetch` · `console` · `process` · `Date.now` · 인자 없는 `new Date()` · `performance.now` · `Math.random` · `setInterval` · 전역 `Buffer` · `next/*` · `@opennextjs/*` · `node:*`를 쓰지 않는다(C-16 — `sg`가 원문으로 본다). 밖으로 나가는 길은 `deps` 다섯뿐이다.
- 비밀(키 바이트 · client secret · Access secret)은 `createGateway`의 클로저 안에만 둔다 — 오류 객체 · 로그 · problem `detail`에 싣지 않는다(오류는 종류만 남기고 원인 객체를 버린다).

#### D4-3 설정(`validateEnv` — 계약 :16 · 시험:2719–:2746 · C-9)

| 이름 | 유효 꼴 |
|---|---|
| `SESSION_ENCRYPTION_KEY` | 16진 정확히 64자(대소문자 무관 — C-9) → 32바이트 |
| `CF_ACCESS_CLIENT_ID` | 소문자 16진 32자 + `.access`(전체 일치) |
| `WEB_BFF_CLIENT_SECRET` · `CF_ACCESS_CLIENT_SECRET` | 한 글자 이상이고 모든 글자가 `!`–`~`(공백 · 제어 문자 · 줄바꿈 · 비ASCII면 무효 — 끝 줄바꿈 사례 시험:2728) |
| `IDENTITY_M2M_URL` | `new URL`이 받고 프로토콜 `https:` · 문자열이 그 URL의 origin과 글자 그대로 같다(경로 · 끝 `/` · 사용자 정보 · 질의 · 조각 0 — cfg:198–:207과 같은 판정) |
| `AUTHENTIK_ISSUER` | `https:` · 문자열이 `<origin>/`으로 시작하고 `/`로 끝나며 `?` · `#`가 없다(cfg:210–:220과 같은 판정) |
| `WEB_BFF_CLIENT_ID` | 한 글자 이상 |

- 값이 문자열이 아니면(없음 포함) 무효다. 반환은 무효 이름의 정렬된 배열이다(값 0).
- 파생 값: authorize · token · revoke = issuer의 origin + `/application/o/{authorize,token,revoke}/` · end-session = `new URL('end-session/', issuer)`(계약 :15 — 경로 추론은 VD-T089-4 · T081).
- 「종료 설정 유효」 = `AUTHENTIK_ISSUER` · `WEB_BFF_CLIENT_ID` 둘 다 유효(전체 설정과 따로 본다 — G16-5 (a)–(c)).

#### D4-4 봉인 · 평문 꼴(계약 :29 · C-8 ④)

- **봉인**: `'v1.' +` jose `CompactEncrypt`(평문 = `JSON.stringify(payload)`의 UTF-8) · 보호 헤더 정확히 `{alg: 'dir', enc: 'A256GCM', typ}` · 키 = 32바이트 `Uint8Array`. IV는 jose가 만든다.
- **복호**(무효면 사유 없이 `null` — 오류 객체 버림). 순서: ① 문자열이고 길이 ≤ 4,096 ② `v1.` 접두 ③ 나머지를 `.`으로 갈라 정확히 다섯 조각이고 둘째가 빈 문자열 ④ 나머지 네 조각이 base64url 글자만 ⑤ 보호 헤더를 엄격한 UTF-8 → JSON으로 풀어 **키 집합이 정확히 {`alg`, `enc`, `typ`}** 이고 `dir` · `A256GCM` · 기대 `typ` ⑥ jose `compactDecrypt(…, { keyManagementAlgorithms: ['dir'], contentEncryptionAlgorithms: ['A256GCM'], maxDecompressedLength: 0 })` ⑦ 평문을 엄격한 UTF-8 → JSON 객체로.
  - ⑤를 jose 앞에서 직접 보는 까닭: jose 6.2.18은 보호 헤더의 키 추가(`kid`)와 다른 `typ`을 스스로 거부하지 않는다(`.superpowers/t092/evidence/r0/jose-interop.log` `kidHeader: ok` · `typOther: ok` — 시험:1030–:1031이 요구).
  - 사전 확인(Node 24.11.1 · 레지스트리 tarball): jose 봉인 ↔ 시험 오라클 꼴 왕복 일치(조각 5 · 빈 키 칸 · IV 12 B · 태그 16 B · 헤더 키 순서 `alg,enc,typ`) · 변조 · 다른 키 = `ERR_JWE_DECRYPTION_FAILED` · `A256KW` · `A128GCM` = `ERR_JOSE_ALG_NOT_ALLOWED` · `zip: DEF` = `ERR_JOSE_NOT_SUPPORTED`(같은 로그 — workerd 몫은 VD-T089-5).
- **세션 평문**(`asSession`): 키 집합이 필수 다섯(`refresh_token` · `sub` · `sid` · `tenant_id` · `issued_at`) + 선택 둘(`email` · `name`)의 부분집합이고 필수가 다 있다 · `refresh_token` 비지 않은 문자열 · `sub` · `sid` = `!`–`~` 1–255자 · `tenant_id` = UUID 꼴(8-4-4-4-12 16진 · 대소문자 무관) · `issued_at` 정수 · `email` · `name`은 있으면 문자열. 어긋나면 무효 쿠키다.
- **pkce 평문**(`asPkce`): 키 집합 정확히 {`state`, `verifier`, `return_to`, `created_at`} · 앞 셋 문자열 · `created_at` 정수.
- **쿠키 크기**: pkce는 `__Host-jt_pkce=<값>`의 바이트가 4,096을 넘으면 400 `invalid_return_to`(계약 :57 ⑤). 세션 쿠키에는 상한 규칙을 두지 않는다 — 계약 공백이고 T081 실측 뒤 사용자 결정이다(D-9 · §5-1 위험 R-9).

#### D4-5 쿠키 판독 · 직렬화(계약 :21–:31 · C-19 m)

- 판독: `request.headers.get('cookie')`를 `;`로 갈라 앞뒤 공백을 떼고 첫 `=`로 이름 · 값을 가른다(값은 디코딩하지 않는다). 이름은 글자 그대로 비교한다 — 접두 없는 `jt_session` · `jt_csrf`는 보지 않는다.
- 같은 이름이 둘 이상: `__Host-jt_session` = 무효 쿠키 · `__Host-jt_pkce` = `invalid_state` · `__Host-jt_csrf` = 없는 것(403).
- CSRF 판정(상태 변경 라우트): 쿠키가 하나이고 소문자 16진 32자이며 `x-csrf-token` 헤더와 같다(길이 확인 뒤 고정 길이 XOR 누적 — C-10). 아니면 403 `csrf_mismatch`(상류 0 · Set-Cookie 0).
- 직렬화: 설정 = `이름=값; Path=/; Max-Age=<계약 값>; Secure; SameSite=Lax`(+ 세션 · pkce는 `HttpOnly`) · 삭제 = 같은 속성 · 빈 값 · `Max-Age=0`. `Domain` · `Expires` · `Partitioned` 0. 응답에는 `headers.append('set-cookie', …)`로 줄마다 싣는다.
- 회전 응답의 CSRF 값(C-19 n): 들어온 `__Host-jt_csrf`가 유효 꼴(하나 · 소문자 16진 32자)이면 그 값, 아니면 `randomBytes(16)`의 소문자 16진.

#### D4-6 요청 맥락 · 응답 · 로그(계약 :74 · :123 · :128)

- 핸들러는 들어오면서 **요청 맥락**을 하나 만든다: `requestId` · `traceId` · `spanId` · `sampled` · 라우트 템플릿 · `pathname` · `origin`(둘 다 `new URL(request.url)`에서 — 요청 헤더 0 · C-14) · `upstream`(마지막 상류 호출의 종류 · ms — 처음 `null` · 두 값을 **함께** 한 번에 적는다) · `exchange`(처음 `null`) · `rotated`(refresh가 회전시킨 새 두 쿠키 값 `{ session, csrf }` — 처음 `null` · 프록시 · logout의 내부 refresh와 refresh 라우트의 refresh가 성공한 자리에서 적는다) · **`closing`**(이 요청의 응답이 쿠키를 어떻게 닫는가 — callback · logout은 정상 응답과 방어선 모두 이 값으로 쿠키 삭제를 싣는다: 아래 「응답 한 자리」 · `'none'` · `'pkce'` · `'logout'` · 처음 `'none'`) · `endSessionUrl`(logout만 — 종료 설정이 유효하면 진입 때 한 번 만든 주소, 아니면 `null`) · **`startedAt`**(진입 시각 — 맥락을 만들 때 `deps.now()` 한 번 · 방어선 로그 `ts`의 첫 원천 · F-6. T089는 시계를 `clock.t`로만 읽어 호출 수를 보지 않는다 — 시험:202).
  - `closing`을 바꾸는 자리는 둘뿐이다(판정 R-2): **callback** = 메서드 판정(GET)을 통과한 **바로 다음**(설정 판정 ① 앞)에 `'pkce'` · **logout** = 본문 판정 ③을 통과한 **바로 다음**(설정 판정 ④ 앞)에 `'logout'`. 다른 라우트와 그 앞 단계는 `'none'`이다.
  - **응답 한 자리**(G-3 · 〔VFA-1〕 · 〔VFB-6〕): callback · logout의 쿠키 삭제(pkce 삭제 · 두 쿠키 삭제 + `x-end-session-url`)는 정상 응답 · 방어선 모두 맥락의 `closing` 한 값에서 나온다 — `respond`가 `closing`을 읽어 싣는다(그 두 라우트에 삭제를 따로 싣는 자리 0). 그래서 `closing`을 일찍 켜는 결함은 정상 403 · 400 응답의 `Set-Cookie`로 드러난다(bm-50). session · refresh · proxy의 「두 쿠키 삭제」 응답(무효 쿠키 · inactive · `invalid_grant`)은 그 응답이 직접 싣는다(그 라우트의 `closing`은 늘 `'none'`). `Set-Cookie` 줄의 집합 · 순서는 그대로다(바뀌는 것은 원천뿐 — callback 302는 세션 · CSRF 설정 뒤에 pkce 삭제) · logout ① 401의 `x-end-session-url`은 닫는 꼴과 무관하게 그 응답이 직접 싣는다(맥락의 `endSessionUrl`).
- 응답은 `respond.ts`의 한 함수가 만든다: B 헤더 셋(`cache-control: no-store` · `x-content-type-options: nosniff` · `x-request-id`) + 그 응답의 헤더(`content-type` · `location` · `set-cookie` · `x-end-session-url`) — 그 밖 헤더 0(hd 표의 이름 집합 정확). 상류 응답 헤더는 어디에도 옮기지 않는다(프록시의 `content-type` 하나만 예외).
- problem 본문: `{type, title, status, detail, instance, request_id}` — `type` = `https://joshuatech.dev/problems/<슬러그의 _를 -로>` · `instance` = 요청 pathname · `title` · `detail`은 슬러그마다 고정 문구(입력 · 상류 값 0).
- 「쿠키를 지우는 응답」은 삭제 둘만 싣고 회전 쿠키를 싣지 않는다. 그 밖 응답은 `rotated`가 있으면 새 세션 쿠키 + CSRF 쿠키를 싣는다(계약 :45 — 2xx · 4xx · 503).
- 로그: 응답을 돌려주기 직전에 `deps.log(JSON.stringify({ts, level, request_id, route, status, upstream, upstream_ms, exchange_result, trace_id}))`를 **정확히 한 번** 부른다(키 9개 정확 — 시험:150). `deps.log`가 던져도 응답은 나간다(try/catch는 `deps.log` 호출만 감싼다). 정상 갈래도 로그 줄(`ts`를 포함한 JSON)은 `deps.log`를 감싼 try **밖**에서 만든다 — 만들다 던지면(시계 등) 방어선이 한 줄을 낸다(G-17 · 〔VFB-13〕).
- **최종 방어선**(C-19 t · 판정 R-2): 핸들러 본문 전체(맥락 생성 포함)를 try/catch로 감싼다. 예기치 못한 예외는 503 `upstream_unavailable` problem과 로그 한 줄(`error`)로 끝나고, **쿠키는 그 라우트의 닫는 꼴**이다 — 정상 응답과 같은 `respond`가 맥락의 세 값만 읽어 정한다(응답 한 자리 — G-3 · 던질 수 있는 계산을 하지 않는다 · 상류를 부르지 않는다). 방어선은 **전함수**다 — 맥락이 없을 때도 아래 표대로 닫고 로그는 정확히 한 줄이다(F-6 · 〔VA-6〕 · 〔VB-15〕).

  | 맥락 | 방어선 응답의 쿠키 · 헤더 | hd 꼴 |
  |---|---|---|
  | `closing` = `'pkce'`(callback — 계약 메서드 요청) · 또는 **맥락 없음**이고 라우트 이름 = callback · 메서드 = `GET`(F-6) | `__Host-jt_pkce` 삭제 한 줄(세션 쿠키 0) | `callback-error` |
  | `closing` = `'logout'`(logout — 검사 ①–③ 통과 뒤) | 두 쿠키 삭제 + `endSessionUrl`이 있으면 `x-end-session-url`(회전 쿠키는 싣지 않는다) | `logout-deleted` |
  | `closing` = `'none'`이고 `rotated`가 있다(refresh 라우트 · 프록시 — logout 밖) | 새 세션 쿠키 + CSRF 쿠키(설정 꼴 둘) | `rotated` |
  | 그 밖(맥락 없음의 그 밖 — callback `GET` 밖의 라우트 · 메서드, 검사 통과를 알 수 없는 logout, 메서드를 읽다 던짐 — 포함) | 쿠키 없음 · `x-end-session-url` 없음 | `body` |

  - 근거: 「쿠키 없이 503」 하나로 못박으면(r0) 계약의 세 문장과 부딪친다 — :40 「어느 결과든 `__Host-jt_pkce`를 지운다」 · :41 「쿠키는 하류 결과와 무관하게 지운다(공용 기기)」 · :45 「회전했으면 그 요청의 응답에 새 쿠키를 싣는다」(맥락의 `rotated`가 새 refresh 토큰의 유일한 사본이다 — 버리면 그 세션은 다음부터 `invalid_grant`다). 삭제 쿠키는 고정 문자열이고 회전 쿠키는 이미 만들어 둔 값이라 방어선에서 내도 안전하다(〔A-3〕 · 〔B-1〕).
  - **로그 줄은 어떤 경우에도 정확히 한 줄이다**(F-6 — 계약 :128 「요청마다 정확히 한 줄」에 예외를 두지 않는다). `ts`의 원천 순서 = 맥락의 `startedAt` → (맥락이 없으면) `deps.now()` → (그것도 던지면) 고정 표지 값 `1970-01-01T00:00:00.000Z`(`bff/constants.ts` — epoch 0의 ISO 꼴이라 실제 시각과 헷갈리지 않고 로그 꼴 검사(ISO)를 통과한다). 맥락이 있으면 맥락의 `upstream` 짝 · `exchange`를 그대로 쓴다(반쪽 상태 0 — C-8 ⑥). 맥락이 없으면 `request_id`(= 응답 `x-request-id` · problem `request_id`)는 새 `crypto.randomUUID()` · `trace_id`는 새 32 hex(0이 아니다) · `upstream` · `upstream_ms` · `exchange_result`는 `null` · `route`는 라우트 이름의 템플릿이고, problem `instance`는 `new URL(request.url).pathname`을 try로 읽어 던지면 `/`다. `deps.log`가 던져도 응답은 나간다.
  - **맥락이 없을 때의 닫는 꼴**(F-6): 맥락을 만들다 던지면 방어선은 라우트 이름(`createGateway`가 핸들러를 조립할 때 클로저로 넘긴 이름)과 try로 읽은 `request.method`로 정한다 — callback이고 메서드가 `GET`이면 pkce 삭제(계약 :40 「계약 메서드 요청은 어느 결과든」에 예외를 두지 않는다), 그 밖은 쿠키 없음(logout은 검사 ①–③을 통과했는지 알 수 없으므로 지우지 않는다 · 메서드를 읽다 던지면 쿠키 없음). 실제 런타임에서 맥락 생성이 던질 길은 시계 · `crypto` · `new URL`뿐이라 닿기 어렵지만, 닿아도 계약 문장 그대로다(gw-rj-5).
  - 도달하면 결함이다(정상 갈래는 모두 호출기가 실패 값으로 돌려준다). r0에서 실제로 닿던 길(프록시가 상류 204 `application/json`을 본문과 함께 중계하려다 응답 생성이 던진다 — 실측(비판 B 탐침 P4 — 측정 전용): 204 · 205 · 304에 바이트 본문을 주면 `TypeError`)은 D4-9 proxy ⑦이 「그 밖」으로 닫았다. 결함이 상류 장애 슬러그로 보인다는 점은 위험 R-28.
  - gateway의 방어선까지 실패하면(이중 결함) 핸들러 promise가 거부되고, 어댑터의 마지막 방어선(C-26 · D5)이 받는다.

#### D4-7 상류 호출기와 하류 요청(계약 :61–:80 · :84–:87 · C-8)

- **호출기** `call(scope, 종류, 요청 조립)` — 상류 호출은 전부 이것 하나를 지난다.
  1. `AbortController`를 만들고 `setTimeout(() => abort, 3000)`.
  2. `new Request(url, { method, headers, body?, redirect: 'manual', signal, cache? })` — **호출마다 새 init 리터럴**(동결 · 공유 0). `cache: 'no-store'`는 폐기 확인에만 넣는다(iv ③ — 그 밖 호출은 키를 두지 않는다).
  3. `await deps.fetch(request)` → 응답의 `status`가 0이면 실패(`opaqueredirect`가 여기에 든다 — `Response.type`은 판정에 쓰지 않는다: 런타임마다 `default` · `basic`으로 다르다 · CP-S S11) → 본문을 **끝까지** 읽는다(1,048,576 B 상한 — 넘으면 읽기를 끊고 실패 · abort가 울리면 읽기를 끊고 실패).
  4. `finally`에서 `clearTimeout` · 맥락의 `upstream`에 종류와 ms를 적는다(성공 · 실패 모두 · 두 값을 한 객체로 한 번에 — 재는 도중에 던져도 앞의 짝이 그대로 남는다 · C-8 ⑥).
  5. 결과 = `{ ok: true, status, contentType(원문 또는 null), mediaType(매개 변수를 떼고 소문자), bytes }` 또는 `{ ok: false }`(시간 초과 · `deps.fetch` 예외 · 본문 오류 · 상한 초과 — 원인 객체는 버린다).
  - 재시도 0 · 리디렉션을 따르지 않는다. 3xx는 `ok: true, status: 3xx`로 돌아오고 호출한 쪽이 「기대한 상태가 아님」으로 실패 처리한다(계약 :80 — 시간 초과와 같은 갈래).
  - **예외는 종류로 가르지 않는다**(CP-S S11 · F-19): `deps.fetch` · 본문 읽기가 던지면 무엇이든 상류 실패다 — 이름 해석 실패가 workerd에서는 `TypeError`가 아닌 `Error`이고 Node에서는 `TypeError`다(`instanceof TypeError`로 가르면 workerd에서 새는 길이 생긴다). 시간 초과는 호출기 자신의 `AbortController`(`signal.aborted`)로 안다 — abort의 예외는 두 런타임 모두 `name === 'AbortError'`이고 문구만 다르다. 실측: 두 런타임에서 `redirect: 'manual'`은 3xx를 그대로 돌려줬고(따라가지 않음 · `Location` 읽힘), 3 s abort는 헤더 전 정지와 본문 중 정지를 모두 끊었다(3,002–3,095 ms · 상류 연결 닫힘). jose 오류를 가를 일이 생기면 클래스 이름이 아니라 `code`로 본다(Next 번들러가 jose를 묶으면 클래스 이름이 축약된다 — CP-S S1 `nojose`).
- **하류 요청 조립은 여덟 함수가 전부다**(헤더 이름 집합 = 계약 :63–:69 표 · iv C8 정확)

  | 함수 | 메서드 · URL | 헤더 | 본문 |
  |---|---|---|---|
  | 코드 교환 | POST token | {`accept`, `content-type`(form)} | form 키 6: `grant_type=authorization_code` · `code` · `redirect_uri` · `code_verifier` · `client_id` · `client_secret` |
  | refresh | POST token | 같음 | form 키 4: `grant_type=refresh_token` · `refresh_token` · `client_id` · `client_secret` |
  | 교환 | POST token | 같음 | form 키 6: `grant_type`(token-exchange URN) · `subject_token` · `subject_token_type`(access_token URN) · `audience` · `client_id` · `client_secret`(`actor_token` 0) |
  | RFC 7009 | POST revoke | 같음 | form 키 4: `token` · `token_type_hint=refresh_token` · `client_id` · `client_secret` |
  | 폐기 확인 | GET `<M2M>/session/check?sub&iat&sid` | {`accept`, `cf-access-client-id`, `cf-access-client-secret`, `x-request-id`, `traceparent`, `x-forwarded-user-sub`} | — (`cache: 'no-store'`) |
  | health | GET `<M2M>/health` | 위에서 `x-forwarded-user-sub`를 뺀 다섯 | — |
  | pod | GET `<M2M>` + 허용 경로 **상수**(`/session/check`면 세션 값으로 만든 질의) | 폐기 확인 여섯 + `authorization: Bearer <교환 토큰>` | — |
  | `/sessions/revoke` | POST `<M2M>/sessions/revoke` | pod 일곱 + `content-type: application/json` | 이 기기 `{all_devices: false, reason: 'logout', sid}` · 모든 기기 `{all_devices: true, reason: 'logout_all'}` |

  - `accept` = `application/json` · `traceparent` = `00-<trace-id>-<span-id>-<01 또는 00>`(한 요청의 모든 M2M 호출이 같은 값). URL은 `new URL(<상수 경로>, <설정 origin>)`으로만 만든다(클라이언트 경로 · 질의 문자열을 잇지 않는다).
  - 본문은 문자열이다(form = `URLSearchParams(…).toString()` · JSON = `JSON.stringify`). 어댑터가 그것을 문자열 본문으로 다시 보낸다(C-4).
- **토큰 응답 판독**: 200이고 본문이 JSON 객체 · `access_token` 비지 않은 문자열 · `expires_in`은 없거나 정수 · `refresh_token`은 없거나 비지 않은 문자열(callback은 필수 — C-19 r) · callback은 `id_token`이 base64url 세 조각. 어긋나면 「응답 꼴 오류」다. 교환 응답의 `expires_in` 꼴 오류는 꼴 오류가 아니라 「캐시하지 않음」이다(G7-10). `invalid_grant` 판정 = 상태가 정확히 400 **이고** 본문 JSON 객체의 `error`가 글자 그대로 그 문자열인 것뿐이다 — 다른 상태(401 · 403)에 실린 같은 문자열 · 대문자 · 배열은 「그 밖의 4xx」다(gw-cb-2 · 〔A-10 ②〕 · 〔B-13 ④〕). Authentik 응답의 미디어 타입은 보지 않는다(외부 동작 가정을 줄인다 — 실측 T081).

#### D4-8 세션 관문 · 캐시 둘(계약 :33 · :78 · :88–:89)

- **쿠키 판독** → `없음` · `무효` · `세션`(복호 + `asSession`).
- **폐기 확인** `verify(scope, 세션)` → `active` · `inactive` · `판정 아님`. 캐시 키 = `JSON.stringify([sub, issued_at, sid])`(구분자 충돌 0) · 적중 ⇔ `now − 저장 < 2000 ms` · 저장하는 것은 판정 둘(`{active: true|false}` — C-19 s) · 판정 아님은 저장 0. 판정 = 200이고 본문 JSON 객체의 `active`가 boolean인 것뿐.
- **낙인**: `active`일 때만 `VerifiedSession`(모듈 밖에서 만들 수 없는 낙인 형)이 나온다. refresh · 교환 함수는 `VerifiedSession`만 받는다 — 확인 없는 회전 경로가 형으로 막힌다(계약 :78 「gateway의 관문 하나를 거친 세션만」). RFC 7009는 refresh 토큰 문자열을 받는다(inactive · 판정 아님 갈래에서도 불러야 한다).
- **교환 토큰 확보** `ensureExchange(scope, vs, aud)`
  1. 교환 캐시 적중(키 `[sub, issued_at, aud]` · 적중 ⇔ `now − 저장 < (min(expires_in, 300) − 30) s`) → `exchange = 'cache_hit'`.
  2. 미스 → 내부 refresh. 실패(전부) → `refresh 실패`(+ `invalid_grant` 여부)를 돌려준다 — 교환 0 · `exchange`는 `null` 그대로.
  3. refresh 성공 → 새 세션 평문(새 `refresh_token` 또는 옛 값 · 나머지 그대로)을 봉인하고, 함께 실을 CSRF 값(D4-5 — C-19 n)을 정해 맥락 `rotated` = `{ session, csrf }`에 **한 번에** 둔다(이 뒤의 어떤 응답 — 방어선 포함 — 도 이 값으로 새 두 쿠키를 싣는다 · 쿠키를 지우는 응답만 예외).
  4. 교환 호출: 400 · 403 → `denied` / 그 밖 실패 → `error` / 성공 → `exchanged`(+ `expires_in`이 정수이고 TTL > 0이면 캐시 저장).
- **캐시 비움**(셋 — 항목이 있는지 묻지 않고 `delete`를 부른다: gw-rj-4 `[refresh]`가 기대한다 · G-16): refresh 라우트 성공 = 그 세션의 교환 항목(모든 aud — 계약 :42) / logout의 쿠키 삭제 응답(D4-9 logout ⑥ 뒤) = 확인 항목 + 교환 항목(로그아웃 뒤 같은 쿠키 사본이 캐시된 `active`를 타지 못하게 — G11-13) / session · refresh · proxy의 inactive = 교환 항목만(방금 저장한 inactive 판정은 2 s 동안 남는다 — C-19 s).
- **캐시 모듈**(`bff/cache.ts` — C-27 · 판정 R-14): 두 캐시는 `createBoundedCache<V>(CACHE_MAX_ENTRIES)`로만 만든다(맨 `Map`을 캐시로 쓰지 않는다). 값은 문자열 · 수 · 불리언(과 그것들만 담은 평평한 객체)뿐이다.
  - `get(key, now)`: 항목이 있고 `now < expiresAt`이면 값, 아니면 `undefined`(만료 항목은 읽을 때 지운다).
  - `set(key, value, expiresAt, now)`: 이미 있는 키면 덮어쓴다(크기 그대로). 새 키이고 크기가 상한이면 ① `expiresAt <= now`인 항목을 지우고 ② 그래도 상한이면 전부 비운 뒤 넣는다 — 크기 ≤ 상한이 늘 성립한다(잃는 것은 재조회 한 번).
  - `delete(key)` · `size()`. 시계는 인자로 받는다(`deps.now()`는 부르는 쪽이 넘긴다 — 모듈은 주입 의존을 모른다).
  - 키: 확인 캐시 = `JSON.stringify([sub, issued_at, sid])` · 교환 캐시 = `JSON.stringify([sub, issued_at, aud])`. 「그 세션의 모든 aud」 비움은 정적 맵의 pod 이름(= aud)을 돌며 있는지 묻지 않고 `delete(key)`를 부른다(접두 훑기 0 · G-16).
  - 상한의 주입 자리는 공장 인자 하나다. 단위 사례(cc-1–cc-3)는 작은 상한을 직접 주고, 배선 사례(cc-4)는 `bff/constants.ts`의 `CACHE_MAX_ENTRIES`를 대역으로 바꿔 gateway를 다시 적재한다 — `createGateway`의 서명은 그대로다.

#### D4-9 라우트별 판정 순서(계약 :39–:53 + Q5 · C-19)

모든 핸들러의 첫 판정은 **메서드**다(C-19 k): 계약 메서드가 아니면 404 `not_found`(Set-Cookie 0 · `x-end-session-url` 0 · 상류 0 · 로그 한 줄 — 설정이 무효여도 · 쿠키가 무엇이든 · callback의 pkce 삭제도 하지 않는다: 닫는 꼴 `closing`은 이 판정을 통과한 뒤에만 켜진다). 프록시는 `matchProxyRoute`가 메서드를 함께 본다.

| 라우트 | 순서 |
|---|---|
| **login** `GET` | ① 설정 무효 → 503(Set-Cookie 0) ② `return_to` 판독(D4-10) 실패 → 400 `invalid_return_to` ③ state · verifier = 각 `randomBytes(32)`의 base64url(43자) · challenge = `s256(verifier)` ④ pkce 봉인 `{state, verifier, return_to: <직렬화 값>, created_at: ⌊now/1000⌋}` ⑤ `__Host-jt_pkce=<값>`이 4,096바이트를 넘으면 400 ⑥ 302 `Location` = authorize URL + 질의 정확히 7(`response_type=code` · `client_id` · `redirect_uri` = origin + `/api/auth/callback` · `scope` = `AUTHORIZE_SCOPE` · `state` · `code_challenge` · `code_challenge_method=S256`) + pkce 설정 쿠키 |
| **callback** `GET` | (계약 메서드(GET) 요청의 **모든** 응답에 pkce 삭제 쿠키 — 최종 방어선 포함(맥락이 없을 때도 — F-6) · 예외는 메서드 404 하나) ⓪ 닫는 꼴 `closing` = `'pkce'`(이 뒤의 모든 응답 — 정상 · 방어선 — 의 pkce 삭제는 이 값 하나에서 `respond`가 싣는다 · ⑪을 비롯해 pkce 삭제를 따로 싣는 자리 0 — 응답 한 자리 · G-3) ① 설정 무효 → 503 ② pkce 쿠키 없음 · 둘 이상 · 복호 실패 · `typ` 다름 · 평문 꼴 오류 → 400 `invalid_state` ③ `now > (created_at + 300) × 1000` → 400 `invalid_state`(정확히 300 s는 유효 — G3-1b) ④ 질의 `state`가 정확히 하나가 아니거나 봉인 값과 다르면 400 `invalid_state` ⑤ **(Q5 b)** 질의에 `error`가 있거나 `code`가 정확히 하나가 아니거나 빈 값이면 400 `invalid_state`(토큰 호출 0) ⑥ 봉인 `return_to` 재검증(다시 디코딩하지 않는다 — 출력 가능 ASCII · 같은 origin 경로) 실패 → 400 `invalid_return_to` ⑦ 코드 교환 ⑧ **(Q5 a)** 시간 초과 · 3xx · 5xx · 꼴 오류 → 503 / 400 + `invalid_grant` → 400 `invalid_state` / 그 밖 4xx → 503 ⑨ ID 토큰 클레임(`iss` = issuer · `aud`(문자열 또는 문자열 배열) ∋ client id · `exp × 1000 > now` · `iat` 정수 · `sub` · `sid` = `!`–`~` 1–255자 · `tenant_id` UUID) 위반 → 503 ⑩ 세션 평문 `{refresh_token, sub, sid, tenant_id, issued_at: iat}` + (비지 않은 문자열일 때만) `email` · `name` → 봉인 · CSRF = `randomBytes(16)`의 소문자 16진 ⑪ 302 `Location` = 재검증 값의 WHATWG 직렬화 + 세션 · CSRF 설정 + pkce 삭제. ID 토큰은 서명을 검증하지 않는다(JWKS 호출 0 — 토큰 엔드포인트에서 TLS로 직접 받은 ID 토큰 · OIDC Core 3.1.3.7 · t086 C19 · 가짜 상류에 JWKS 경로가 없다 fu:113–:130) |
| **session** `GET` | ① 설정 → 503 ② 세션 쿠키 없음 → 401(Set-Cookie 0) · 무효 → 401 + 두 쿠키 삭제 ③ 폐기 확인: inactive(캐시 적중 포함) → RFC 7009(실패해도 진행) → 교환 캐시 비움 → 두 쿠키 삭제 → 401 · 판정 아님 → 503(Set-Cookie 0) ④ 200 `{sub, tenant_id, email ?? null, name ?? null, exp: issued_at + 2592000}` |
| **refresh** `POST` | ① 설정 → 503 ② 세션 쿠키(없음 401 · 무효 401 + 삭제) ③ CSRF → 403 ④ 폐기 확인(session ③과 같다) ⑤ refresh 호출: 성공 → 새 세션 봉인 + CSRF 같은 값을 맥락 `rotated`에 **먼저** 두고(이 뒤에 방어선으로 가도 새 두 쿠키가 나간다 — gw-rj-4 `[refresh]` · F-3) 교환 캐시(그 세션 · 모든 aud)를 비운다 → 204 / 400 `invalid_grant` → 두 쿠키 삭제 + 401 / 그 밖 실패 → 503(Set-Cookie 0) |
| **health** `GET` | ① 설정 → 503 ② `GET <M2M>/health`(쿠키는 보지 않는다) ③ 200 · 미디어 타입 `application/json` · 본문 JSON 객체 · `status` ∈ {`ok`, `degraded`} → 200 `{status, upstream: 'identity-admin', upstream_ms, checks}`(C-19 q 정화) / 그 밖 → 503 |
| **proxy** 전 메서드 | ① `matchProxyRoute(request.url, method)`가 `null` → 404(설정 · 쿠키보다 먼저) ② 설정 → 503 ③ 세션 쿠키(없음 401 · 무효 401 + 삭제) ④ 폐기 확인(session ③과 같다) ⑤ 교환 토큰 확보: **(Q5 c)** 내부 refresh 실패(전부) → 503 · Set-Cookie 0 · 교환 0 · pod 0 / 교환 400 · 403 → 401 `exchange_denied` + 회전 쿠키 / 교환 그 밖 실패 → 503 + 회전 쿠키 ⑥ pod 호출 ⑦ 중계(C-19 p): 2xx(**본문을 실을 수 없는 상태 204 · 205는 뺀다** — 판정 R-2)이고 미디어 타입 `application/json` · 또는 4xx이고 `application/problem+json` → 상태 · 본문(바이트 그대로) · `content-type`(원문 그대로) + 회전 쿠키 / 그 밖(실패 · 3xx · 5xx · 다른 타입 · 상한 초과 · **204 · 205는 미디어 타입이 무엇이든**) → 503 + 회전 쿠키 |
| **logout** `POST` | ① 세션 쿠키 없음 → 401(Set-Cookie 0 · 종료 설정이 유효하면 `x-end-session-url` — 닫는 꼴과 무관하게 이 응답이 맥락의 `endSessionUrl`을 직접 싣는다) ② CSRF → 403 ③ 본문(C-19 l — 원문 바이트 · 표 아래 문법): 0바이트 = 「없음」(이 기기) · 1,024바이트 초과 · 문법 밖 · **읽기 오류**(스트림 오류 · 끊김 — F-15) → 400 `invalid_request`(상류 0 · Set-Cookie 0) · 범위는 잡힌 낱말로 정한다(`true` = 모든 기기 · 그 밖 = 이 기기) ③′ 닫는 꼴 `closing` = `'logout'`(여기서부터의 모든 응답 — 정상 · 방어선 — 은 두 쿠키를 지운다: 삭제와 `x-end-session-url`은 이 값 하나에서 `respond`가 싣는다 · ④–⑩에 삭제를 따로 싣는 자리 0 — 응답 한 자리 · G-3) ④ 설정 무효 → 두 쿠키 삭제 + 503 ⑤ 쿠키 무효 → 두 쿠키 삭제 + 401 ⑥ 폐기 확인: inactive → RFC 7009(옛 refresh · 실패해도 진행) → 삭제 → 본문이 `all_devices: true`면 401 · 아니면 204 / 판정 아님 → RFC 7009 → 삭제 → 503 ⑦ active: 교환 토큰 확보 — 내부 refresh 실패(전부 · `invalid_grant` 포함) → `/sessions/revoke` 0 · 교환 0 · RFC 7009(옛 refresh) → 삭제 → 503 / 교환 실패 → RFC 7009(회전했으면 새 refresh) → 삭제 → 503 ⑧ `/sessions/revoke`(본문 정확 · 범위를 넓히지 않는다) ⑨ RFC 7009(회전했으면 새 refresh — ⑧이 실패해도 부른다) ⑩ 캐시 비움 → 두 쿠키 삭제 → ⑧ · ⑨가 모두 2xx면 204 · 아니면 503. ④부터의 모든 응답(= 두 쿠키를 지우는 응답 — 최종 방어선 포함)은 종료 설정이 유효하면 `x-end-session-url`을 싣는다(② 403 · ③ 400과 ③ 통과 전의 방어선에는 싣지 않는다) |

**logout 본문 문법**(C-19 l · 판정 R-1 — 결정 문서의 정규식 글자 그대로 · `bff/constants.ts`에 `const NAME = /…/` 꼴로 한 번만 둔다)

```
^[ \t\n\r]*\{[ \t\n\r]*(?:"all_devices"[ \t\n\r]*:[ \t\n\r]*(true|false)[ \t\n\r]*)?\}[ \t\n\r]*$
```

- **판정 입력은 원문 바이트다.** 본문은 스트림 판독기로 읽고 누적이 1,024바이트를 넘는 순간 읽기를 끊어 400으로 답한다(끝까지 읽지 않는다). `request.body`가 `null`이거나 읽은 바이트가 0이면 「없음」이다. 읽는 중 오류(스트림 오류 · 끊김)도 400 `invalid_request`다 — 상류 0 · `Set-Cookie` 0(계약 :41 「그 밖」의 읽기 · F-15 · 〔VB-6〕 — 방어선으로 보내지 않는다).
- 읽은 바이트는 **바이트 하나를 같은 값의 코드 단위 하나로** 옮긴 글자열로 만들어 정규식에 건다 — UTF-8 디코더와 `request.text()`를 쓰지 않는다(둘 다 머리의 BOM을 지운다). 0x80 이상의 바이트(BOM `EF BB BF` · 비ASCII 공백 포함)는 문법의 어느 자리에도 맞지 않아 400이다.
- JSON 공백 넷(space · tab · LF · CR)은 토큰 **사이**와 본문 앞뒤에만 온다(정규식이 정본이다 — F-4 · 〔VA-4〕). 토큰 안의 공백(`tr ue` · `fal<LF>se` · `"all_ devices"`) · 중복 키 · 이스케이프된 키 · 뒤 글자 · 다른 공백 글자(폼 피드 · 수직 탭) · 대문자 낱말은 문법 밖이다. 공백만 있는 본문(`"   "`)도 `{`가 없어 400이다(G11-4).
- 범위는 잡힌 묶음으로만 정한다: 묶음이 `true`면 모든 기기, 그 밖(`false` · 키 없음 · 본문 없음)은 이 기기다. `JSON.parse`는 판정에도 범위에도 쓰지 않는다.
- 이 판이 문법을 T089의 logout 본문 전부에 걸어 보았다(D14 l 행 — `.superpowers/t092/evidence/r1/slice-regex-counts.txt`): 받는 본문 넷(없음 · `{}` · `false` · `true`)은 같은 범위로 받고, `BAD_BODIES` 11과 G11-3의 `[]`는 모두 400이다.

- `x-end-session-url` = end-session URL + 질의 정확히 `client_id` · `post_logout_redirect_uri`(= origin + `/`). 원천은 설정과 요청 URL origin뿐이다. logout은 이 주소를 진입 때 한 번 만들어 맥락 `endSessionUrl`에 둔다(① 401 · ④ 뒤 응답 · 방어선이 같은 값을 쓴다).
- 로그 `exchange_result`: 교환 캐시를 쓰지도 교환을 시도하지도 않은 응답은 `null`(프록시 404 · 설정 503 · 쿠키 401 · 확인 실패 · **내부 refresh 실패**) · 교환이 성공했으면 뒤 호출이 실패해도 `exchanged`.

#### D4-10 경로 판정(계약 :45 · :55 · :57)

- **`readReturnTo(url, origin)`**: ① 질의에서 이름이 `return_to`인 쌍을 센다(이름은 `URLSearchParams` 의미로 디코딩해 비교) — 0이면 `/` · 둘 이상이면 실패 ② 그 쌍의 **원문 값**이 비었거나 `%` 뒤가 16진 두 글자가 아닌 곳이 있으면 실패 ③ 값을 `URLSearchParams` 의미로 한 번 디코딩(`+`는 공백) ④ 모든 글자가 `!`–`~`가 아니면 실패 ⑤ `isSameOriginPath(값, origin)`이 거짓이면 실패 ⑥ 결과 = `new URL(값, origin)`의 pathname + search + hash.
- **`isSameOriginPath(decoded, origin)`**: `/`로 시작 · `//`로 시작하지 않음 · `\` · 공백 · C0 제어 문자 · DEL 없음 · 길이 ≤ 2,048 · `new URL(decoded, origin)`의 origin이 `origin`과 같고 그 pathname이 `//`로 시작하지 않는다. (출력 가능 ASCII는 여기서 보지 않는다 — 시험:25–:26 · N-8.)
- **`matchProxyRoute(rawUrl, method)`**: `new URL(rawUrl).pathname`이 `/api/proxy/` + `<pod>` + `<경로>` 꼴이고 `<pod>`가 정적 `Map`의 자기 키(`identity-admin`)이며 `<경로>`가 허용 상수(`/tenants/me` · `/session/check`)와 글자 그대로 같고 메서드가 그 항목의 메서드(`GET`)일 때만 `{pod, path}`. 퍼센트 인코딩 · 끝 슬래시 · 대소문자 · `;` 매개 변수는 글자 비교에서 떨어진다(따로 디코딩하지 않는다). `Map`만 쓴다(`constructor` · `__proto__` → `null`).

### D5 어댑터 · 라우트 파일 · `next.config.ts`

**어댑터 `src/lib/bff-adapter.ts`**(C-3 · C-4 · C-5 · C-7 · C-26 · C-28 — C-25는 어댑터에 두지 않는다(F-1) · 구조 초안 · 구현은 `ad` 시험 먼저 · import는 r0와 같은 둘뿐이다)

```ts
// BFF의 유일한 런타임 접점: Cloudflare 맥락(env) · 전역 fetch · console · 시계는 이 파일에서만 닿는다.
import { getCloudflareContext } from '@opennextjs/cloudflare';
import { createGateway, validateEnv, type Gateway, type GatewayDeps, type GatewayEnv } from './gateway';

type RouteName = keyof Gateway;
interface Runtime {                           // getCloudflareContext()에서 쓰는 것은 env 하나뿐(OCF init.js:21–:24 = { env, ctx, cf } · ctx는 쓰지 않는다 — C-25)
  env: Record<string, unknown>;
}

const ENV_NAMES = validateEnv({});            // 7개 이름(정렬) — 목록을 따로 적지 않는다
let instance: Gateway | undefined;            // 맥락에서 읽은 env로 만든 것만 보관(C-5)
const reportedInvalid = new Set<string>();    // 설정 무효 한 줄의 표식 — 무효 이름 집합마다 한 번(C-28)

function runtime(): Runtime | undefined {     // 요청마다 부른다(맥락은 요청 범위다) · 던지면 undefined — Node 환경 변수는 읽지 않는다(C-3 · F-13)
  try {
    return getCloudflareContext() as unknown as Runtime;
  } catch {
    return undefined;
  }
}

function pickEnv(rt: Runtime | undefined): GatewayEnv {
  const env: Record<string, string> = {};
  if (rt === undefined) return env;           // 대체 원천 = {}
  for (const name of ENV_NAMES) {
    const value = rt.env[name];
    if (typeof value === 'string') env[name] = value;   // 문자열만(ASSETS 같은 바인딩 객체 · 그 밖 키는 넘기지 않는다)
  }
  return env;
}

async function upstreamFetch(req: Request): Promise<Response> {   // C-4 — (url, init) + 문자열 본문
  const init: RequestInit = { method: req.method, headers: [...req.headers], redirect: req.redirect, signal: req.signal };
  if (req.cache === 'no-store') init.cache = 'no-store';
  if (req.method !== 'GET' && req.method !== 'HEAD') init.body = await req.text();
  return fetch(req.url, init);
}

const deps: GatewayDeps = { fetch: upstreamFetch, now: …, randomBytes: …, sample: …, log: … };   // C-7

function reportInvalid(invalid: readonly string[]): void {   // C-28 — 무효 이름 집합이 이 isolate에서 처음일 때만 한 줄
  if (invalid.length === 0) return;
  const key = invalid.join(',');               // validateEnv가 정렬해 준다 · env 이름에는 ','가 없다
  if (reportedInvalid.has(key)) return;
  reportedInvalid.add(key);
  try {
    console.log(JSON.stringify({ ts: new Date().toISOString(), level: 'error', event: 'bff_config_invalid', invalid }));   // 값 0
  } catch {
    // 로그 실패는 응답을 막지 않는다
  }
}

function gateway(rt: Runtime | undefined): Gateway {
  if (instance) return instance;
  const env = pickEnv(rt);
  const created = createGateway(env, deps);
  reportInvalid(validateEnv(env));
  if (rt !== undefined) instance = created;    // 대체 원천({})으로 만든 것은 보관하지 않는다
  return created;
}

const FALLBACK_ROUTE: Record<RouteName, string> = {   // C-26 — 마지막 방어선의 로그 route(gateway 상수와 같은 글자열 — ad-12가 대조한다)
  login: '/api/auth/login', callback: '/api/auth/callback', logout: '/api/auth/logout', refresh: '/api/auth/refresh',
  session: '/api/session', health: '/api/health', proxy: '/api/proxy/[pod]/[...path]',
};

function failClosed(name: RouteName, request: Request): Response {   // C-26 — 자기 완결(gateway를 다시 부르지 않는다) · 오류 객체 · 요청 헤더 · env를 읽지 않는다
  const requestId = crypto.randomUUID();
  let pathname = '/';
  try {
    pathname = new URL(request.url).pathname;
  } catch {
    // 그대로 둔다
  }
  try {
    console.log(JSON.stringify({
      ts: new Date().toISOString(), level: 'error', request_id: requestId, route: FALLBACK_ROUTE[name], status: 503,
      upstream: null, upstream_ms: null, exchange_result: null, trace_id: crypto.randomUUID().replaceAll('-', ''),   // 32 hex · 0이 아니다
    }));
  } catch {
    // 로그 실패는 응답을 막지 않는다
  }
  const body = { type: 'https://joshuatech.dev/problems/upstream-unavailable', title: …, status: 503, instance: pathname, request_id: requestId };   // title = gateway의 같은 슬러그와 같은 고정 문구 · detail 없음(선택 키)
  return new Response(JSON.stringify(body), {
    status: 503,
    headers: [['content-type', 'application/problem+json'], ['cache-control', 'no-store'], ['x-content-type-options', 'nosniff'], ['x-request-id', requestId]],
  });
}

export function bffRoute(name: RouteName): (request: Request) => Promise<Response> {
  return async (request) => {
    try {
      return await gateway(runtime())[name](request);   // Request · Response를 고치지 않는다 · waitUntil은 OpenNext 래퍼가 맡는다(C-25)
    } catch {
      return failClosed(name, request);             // gateway 생성의 동기 예외 · 핸들러 promise의 거부(이중 결함)
    }
  };
}
```

- **대체 원천을 보관하지 않는 까닭**: T092에는 dev 초기화가 없어(판정 R-4) 맥락 없는 실행(`next start` · `next dev` · vitest)은 끝까지 `{}`다. 그래도 붙들지 않는다 — T081 「web 설정 묶음」이 dev 초기화를 넣으면 그 초기화는 await되지 않아 첫 요청이 맥락보다 먼저 올 수 있고(추론 — 〔브리프 §3-3〕), 그때 만든 `{}` 인스턴스를 붙들면 맥락이 생긴 뒤에도 503이 남는다. 설정 무효 인스턴스는 캐시를 쓰지 않으므로 버려도 잃는 것이 없다.
- **맥락은 요청마다 읽는다**: `getCloudflareContext()`는 그 요청 범위의 값이다(인스턴스는 한 번 만들어 붙들지만 맥락은 붙들지 않는다).
- **끊긴 요청**(C-25 — 판정 R-7을 확정에서 바꿈 · F-1 · 〔VA-1〕): 어댑터는 `ctx.waitUntil`을 부르지 않는다. OpenNext의 필수 래퍼 `cloudflare-node`가 Next 핸들러 전체를 이미 `ctx.waitUntil`에 올린다(OAWS 4.2.1 `dist/overrides/wrappers/cloudflare-node.js`:90–:93 · 기본 래퍼 = OCF `dist/api/config.js`:13 · 다른 래퍼는 설정 오류로 멈춘다 = OCF `dist/cli/build/utils/ensure-cf-config.js`:12 · :32 — 단 `cloudflare.dangerousDisableConfigValidation`이 있으면 경고만 내고 강제가 풀린다 = 같은 파일 :58–:62 · 그래서 `apps/web/open-next.config.ts`에 그 플래그를 두지 않고 래퍼 키를 덮지 않는다 · G-9). 그래서 클라이언트가 끊겨도 logout은 끝까지 돈다(로컬 실측 CP-S S10 — 등록이 있든 없든 상류 4/4 · 배포 꼴 확인 = T093 M14 · `waitUntil` 상한 30 s ≥ logout 최대 15 s). 어댑터에 같은 등록을 또 두면 효과 없는 코드라 시험할 수 없다 — OpenNext 판을 올릴 때 래퍼의 등록을 다시 확인한다(위험 R-32).
- **마지막 방어선**(C-26 · 판정 R-14): `failClosed`는 gateway가 낸 것과 같은 꼴의 503 problem을 **gateway를 부르지 않고** 만든다. 계약 :74(공통 응답 헤더 셋) · :123(problem 키 — `detail`은 선택이라 뺀다 · `instance` = 요청 pathname · `request_id` = `x-request-id`) · :128(요청마다 정확히 한 줄 · 키 9)을 그대로 지킨다. 쿠키는 싣지 않는다(닫는 꼴은 gateway의 맥락에만 있다). 리터럴 셋(problem `type` · `title` · 라우트 템플릿 표)이 gateway 상수와 겹친다 — ad-12가 실제 gateway의 같은 라우트 503과 글자 그대로 대조한다.
  - 한 요청에 로그 줄이 둘 나가는 길은 없다: gateway는 응답을 돌려주기 직전에만 줄을 내고, 줄을 낸 뒤에는 거부하지 않는다.
- **`init`은 호출마다 새 객체**다 — OpenNext가 Worker에서 전역 `fetch`를 감싸 `delete init.cache`를 한다(OCF `dist/cli/templates/init.js`:48–:54). 동결 · 공유 상수면 Worker에서만 던지거나 값이 사라진다.
- **`cache`**: gateway의 폐기 확인 Request만 `no-store`다. Node 경로(`next dev` · `next start`)에서는 그 값이 Next의 fetch에 전달되고, Worker에서는 OpenNext가 지운다(Q5 f — 계약 문장).
- **설정 무효 한 줄**(Q5 h · C-28): 키 정확히 {`ts`, `level`, `event`, `invalid`} · `level` = `error` · `event` = `bff_config_invalid` · `invalid` = `validateEnv`가 낸 이름 배열. 값은 싣지 않는다. **무효 이름 집합이 그 프로세스(isolate)에서 처음일 때** 한 줄을 낸다 — 표식은 `Set<string>`이고 키는 정렬된 이름을 `,`로 이은 문자열이다. `next start`처럼 맥락이 없는 실행은 요청마다 인스턴스를 새로 만들지만 집합이 같아 한 줄뿐이고, 뒤에 맥락이 생겨 무효 이름이 달라지면 그 집합으로 한 줄이 더 나간다(〔A-10 ④〕 · 〔B-14〕).
- **형**: 전역 `CloudflareEnv`를 넓히지 않고 `Record<string, unknown>`으로 읽는다(`@cloudflare/workers-types` 미설치 — pnpm-lock.yaml의 선택 peer).

**라우트 파일 일곱**(C-6 — 파일마다 아래 꼴 그대로 · 달라지는 것은 키 이름과 상대 경로뿐)

```ts
// apps/web/app/api/auth/login/route.ts — BFF 라우트(계약 bff-api.md 표): 어댑터에 위임만 한다.
import { bffRoute } from '../../../../src/lib/bff-adapter';

export const dynamic = 'force-dynamic';

// 표준 메서드 일곱을 모두 같은 핸들러로 받는다 — 계약 행 밖 메서드는 gateway가 404 not_found로 답한다.
// HEAD를 export하지 않으면 Next가 GET 핸들러를 대신 돌린다(쿠키 설정 · 코드 교환 · 상류 호출이 HEAD로 일어난다).
const handler = bffRoute('login');
export const GET = handler;
export const HEAD = handler;
export const OPTIONS = handler;
export const POST = handler;
export const PUT = handler;
export const PATCH = handler;
export const DELETE = handler;
```

| 파일 | 키 | 어댑터 상대 경로 |
|---|---|---|
| `app/api/auth/login/route.ts` | `login` | `../../../../src/lib/bff-adapter` |
| `app/api/auth/callback/route.ts` | `callback` | 같음 |
| `app/api/auth/logout/route.ts` | `logout` | 같음 |
| `app/api/auth/refresh/route.ts` | `refresh` | 같음 |
| `app/api/session/route.ts` | `session` | `../../../src/lib/bff-adapter` |
| `app/api/health/route.ts` | `health` | 같음 |
| `app/api/proxy/[pod]/[...path]/route.ts` | `proxy` | `../../../../../src/lib/bff-adapter` |

- 프록시 판정은 `request.url`의 pathname으로 한다 — Next의 `params`(디코딩된 캐치올)는 쓰지 않는다(계약 :45).
- 주석에도 금지 문자열(C-6 목록)을 쓰지 않는다 — `rf-3`이 원문을 그대로 본다(rt-4 선례).

**`next.config.ts`**(C-3 · 판정 R-4 — 코드 줄 변경 0 · nc-1의 기본 내보내기 키 넷 · import 하나(`next`의 형) 그대로)

- **dev 초기화 블록을 넣지 않는다.** 이 파일에 `@opennextjs/cloudflare` import와 초기화 호출은 생기지 않는다 — `next dev`의 BFF는 `next start`와 같이 `{}` 대체 원천으로 404 · 503만 답한다. 초기화 · 그 가드 시험(정적 · 동적) · Windows `next dev` 스모크는 T081 「web 설정 묶음」이 한꺼번에 넣는다(W-19 · §5-2 T081 — 그때 지킬 것: `NODE_ENV === 'development'` 가드 · `environment: 'preview'` 고정 · 초기화 실패를 미처리 거부로 두지 않는다 — 〔B-9〕).
- T092가 이 파일에서 고치는 것은 주석 둘뿐이다(컨트롤러 ⑪): jose 주석(:13–:17)과 형 검사 주석(:19)을 §4-2 초안대로(nc-2 바늘 셋 유지 · nc-1–nc-4 그대로 초록). 판정 R-4의 괄호 「jose 주석 정정만」은 dev 초기화 블록을 빼라는 뜻으로 읽었다 — 형 검사 주석은 Q3 몫으로 r0부터 이 목록에 있었다(F-8 · 〔VA-11〕).
- `NODE_ENV` 가드(판정 R-14 · 〔B-15〕): Next CLI는 이미 있는 `NODE_ENV`를 그대로 쓴다(NX `dist/bin/next`:80). 초기화 블록이 없는 T092에서도 측정의 전제를 맞추려고, 셸에 `NODE_ENV`가 없음을 ⓪-1 · 빌더의 Next · vitest 실행 · CP에서 확인한다(있으면 이름만 내고 멈춘다).

### D6 계약 빈틈의 닫음(Q5 a–j + C-19 k–v + r1이 더한 넷 — 문장은 §4-2 · 사례는 D9 · 사용자 알림은 §0-5)

| # | 빈틈 | 닫음 | 구현 자리 | 사례 |
|---|---|---|---|---|
| a | callback 코드 교환 4xx | 400 + `invalid_grant` → 400 `invalid_state`(pkce 삭제 · 세션 0) · 그 밖 4xx → 503 | D4-9 callback ⑧ | gw-cb-1 · gw-cb-2 |
| b | callback `error=` · `code` 없음 · `code`/`state` 중복 | pkce · state 검증 뒤 400 `invalid_state` · 토큰 호출 0 | callback ④ · ⑤ | gw-cb-3–5 |
| c | 프록시 내부 refresh 실패 | 전부 503 · Set-Cookie 0 · 교환 0 · pod 0 | proxy ⑤ | gw-px-1 · gw-px-2 |
| d | 메서드 · 프레임워크 응답 | 표준 일곱 export · 계약 행 밖 404 `not_found` · 프레임워크 응답은 BFF 응답 밖 | D5 라우트 · D4-9 머리 | gw-m-1–3 · rf-2 · VD-T092-8 |
| e | 계약 :74 `cache-control` | gateway는 정확히 `no-store` · 계약 문장 = 「`no-store`를 포함하는 값」 + OpenNext 사실 | 문장만 | G12-3(gateway) · VD-T092-3 |
| f | 계약 :78 `cache: "no-store"` | gateway Request의 값 · Worker에서는 지워진다 · 방어선 문장 | 문장 + C-4 | iv ③ · ad-3 · VD-T092-6 |
| g | 규칙 :28 시간 초과 문구 | 계약 :87 예외(inactive RFC 7009) 반영 | 문장만 | G6-3 · G11-7b |
| h | 설정 무효 한 줄 | 어댑터가 무효 이름 집합을 그 isolate에서 처음 볼 때 이름만(C-28) | D5 | ad-7 |
| i | `sub` 해시 문구 | 「원문 `sub` 0 · 9키에 `sub` 칸 없음」 | 문장만 | G13 |
| j | 「T092가 정한다」 문구 | 닫음 · VD 결과 자리 | 문장만 | — |
| k | 메서드 404의 자리 | 설정 무효 · 쿠키보다 먼저 · 부수효과 0 | D4-9 머리 | gw-m-1 · gw-m-3 |
| l | logout 본문 | 원문 바이트에 고정 문법 하나(토큰 사이와 본문 앞뒤의 JSON 공백만 — F-4) · 0바이트 = 없음 · 1,024 B 상한 · 읽기 오류 = 400(F-15) · 범위는 잡힌 낱말(판정 R-1) | logout ③ · D4-9 아래 문법 | gw-lo-1–3 |
| m | CSRF 쿠키 꼴 · refresh 순서 | 소문자 하나 · refresh는 쿠키가 먼저 | D4-5 · refresh ② ③ | gw-cs-1–3 |
| n | 회전 응답 CSRF | 유효하면 그 값 · 아니면 새 값 | D4-5 | gw-px-6 |
| o | 상류 본문 상한 | 1 MiB — 넘으면 꼴 오류 | D4-7 호출기 | gw-px-5 |
| p | 프록시 미디어 타입 · 본문 금지 상태 | 매개 변수 제외 · 대소문자 무관 정확 일치 · `content-type` 원문 · 204 · 205는 미디어 타입과 무관하게 그 밖(판정 R-2) | proxy ⑦ | gw-px-4 |
| q | health | 미디어 타입 · `checks` 항목 정화 | health ③ | gw-he-1–3 |
| r | callback 토큰 응답 · ID 토큰 | `refresh_token` 필수 · `email` · `name` 문자열만 · `aud` 배열 | callback ⑧–⑩ | gw-cb-6–8 |
| s | 폐기 확인 캐시 | 두 판정 모두 2 s | D4-8 | gw-ca-1 |
| t | 최종 방어선 | 예기치 못한 예외 → 503 + 그 라우트의 닫는 꼴(callback pkce 삭제 · logout 두 쿠키 삭제 + 종료 주소 · 회전했으면 새 두 쿠키 · 그 밖 쿠키 없음 — 판정 R-2) · 전함수(맥락이 없어도 라우트 · 메서드로 같은 꼴 · 로그는 늘 한 줄 — F-6) | D4-6 | gw-rj-1–5 |
| u | 키 대소문자 | 무관 | D4-3 | gw-env-1 · gw-env-2 |
| v | 「출력 가능 ASCII」 풀이 | `!`–`~`(공백 · 줄바꿈 없음) | D4-3 | G16-1(끝 줄바꿈 행) |
| — | 어댑터의 마지막 방어선(C-26) | gateway 밖 예외 → 같은 503 problem · B 헤더 · 요청 줄 한 줄 · 쿠키 없음 | D5 `failClosed` | ad-12 · ad-13 |
| — | 끊긴 요청(C-25 — F-1) | 어댑터는 등록하지 않는다 — OpenNext 필수 래퍼가 핸들러 전체를 `ctx.waitUntil`에 올린다(사실) | 문장만(계약 :41 · 규칙 새 불릿) | VD-T092-14(기록 — CP-S S10) |
| — | 상류 헤더 집합의 범위(판정 R-8) | 계약 표 = gateway가 만드는 요청 기준 · 전송 헤더는 별개(실측 목록 — CP-S S6) | 문장만 | iv ④(gateway) · VD-T092-13 |
| — | 프레임워크 · 런타임 응답(F-10 — 판정 R-10 ②를 바꿈) | 표준 일곱 밖 메서드와 핸들러 앞에서 답하는 응답은 BFF 응답 밖 · 상류 0 · `Set-Cookie` 0 · 공통 헤더 없음 · 상태는 런타임마다 다르다 | 문장만 | VD-T092-8 |

### D7 인가 scope 상수(Q6)

- 값은 `openid email profile offline_access tenant`(공백 하나로 나눈 다섯 — research.md:2408–:2413 블루프린트 초안의 매핑 다섯과 같은 이름)이고 `bff/constants.ts` 한 곳에 둔다. `gateway.ts`가 `AUTHORIZE_SCOPE`로 다시 내보낸다. login의 authorize URL은 이 상수만 쓴다(리터럴을 따로 적지 않는다).
- 고정하는 사례 = gw-sc-1(조각 ① — 공개 표면의 `AUTHORIZE_SCOPE` 글자열이 위 값과 같다 · 다섯 이름에 중복이 없다) · gw-sc-2(조각 ② — login 302 `Location`의 `scope` 질의 값이 상수와 같다). T089 G1-1은 `openid` · `offline_access` 포함만 본다(시험:652) — 충돌 0.
- 다섯째 이름 `tenant`는 **scope 이름**이다 — 매핑이 ID 토큰에 넣는 클레임 이름 `tenant_id`와 다르다(research.md:2387 `scope_name: tenant` · :2390–:2391 표현식이 `tenant_id`를 돌려준다 · W-21). T080 · T081 블루프린트는 `scope_name`을 글자 그대로 `tenant`로 둔다.
- 계약 :39에는 「정확한 scope 문자열은 T081 실측(VD-T089-4) 뒤 확정 — 그때까지 정본 = gateway의 scope 상수」 한 문장만 더한다(§4-2). T080 블루프린트는 이 상수를 따른다(§5-2). `tenant` scope가 `tenant_id` 클레임을 넣지 않으면 callback은 503이다(계약 :40 — 설정 결함이 드러나는 자리 · T081).

### D8 사전 지정 diff — 승인 시험 · T091 시험(컨트롤러가 적용한다 · C-2)

빌더는 승인 시험 파일을 고치지 않는다. 아래 넷이 전부이고, 적용 직후 빨강을 관찰해 기록한다.

- **불변 확인의 기준선**(C-22 · 판정 R-14 · 〔B-16〕): ① ②를 적용한 직후 `git diff HEAD -- apps/web/src/lib/gateway.test.ts apps/web/src/lib/__tests__/fake-upstream.ts`의 출력을 `.superpowers/t092/evidence/prespec/approved-tests.patch`로 두고 그 sha256과 `--numstat`(`54 0` · `1 1`)을 build-notes에 적는다. 렌즈 C가 패치의 추가 블록을 아래 ②의 전문과 대조하고, 커밋 ③ 전에 같은 명령의 sha256이 그 값과 같은지 본다 — 줄 수만 보면 블록 안을 고친 것을 가리지 못한다.

**① `apps/web/src/lib/__tests__/fake-upstream.ts`:133**(Q3 — 한 줄)

```ts
// 앞
  fetch: ReturnType<typeof vi.fn>;
// 뒤
  fetch: ReturnType<typeof vi.fn<(input: unknown) => Promise<Response>>>;
```

- 원인 · 검증은 〔브리프 §2-7〕: vitest 5.0.5의 `fn<T extends Procedure | Constructable>`에서 `ReturnType`이 호출할 수 없는 합집합 `Mock`이 된다 → or의 직접 호출 23곳 TS2348. 매개 변수는 `unknown`이어야 한다(O3-4가 일부러 문자열을 넘긴다 — `Request`로 좁히면 TS2345).

**② `apps/web/src/lib/gateway.test.ts` — `G8-3b` 블록 추가**(t086 정정 노트 14 — :1590의 `  );` 뒤 · :1591의 `});` 앞 · 추가 54줄 · 삭제 0)

```ts

  // T092 착수(t086 정정 노트 14 · 검증 V3-1): G8-3은 라우트마다 정상 갈래 하나만 돈다 — logout `{"all_devices":true}` 갈래와
  // /api/session inactive 갈래(RFC 7009 호출)에도 적대 쿠키 · 헤더를 실어 하류 · 로그 · 응답 0을 본다. 라우트마다 새 인스턴스
  // (캐시 공유 0)이고 하류 호출 종류 · 순서가 정확해야 한다(공허 0). 기존 G8-3 세 행은 그대로다(추가만).
  it.each([
    [
      "logout all_devices:true",
      "logout",
      '{"all_devices":true}',
      true,
      204,
      ["check", "token-refresh", "token-exchange", "sessions-revoke", "rfc7009"],
      "logout-deleted",
    ],
    ["session inactive", "session", null, false, 401, ["check", "rfc7009"], "session-deleted"],
  ] as Array<[string, "session" | "logout", string | null, boolean, number, CallKind[], Outcome]>)(
    "G8-3b [%s] 새 인스턴스(캐시 0) — 세션 · CSRF + 적대 쿠키(CF_Authorization · 옛 이름 · pkce) · 적대 헤더 → 하류 호출 있음 · 하류 · 로그 · 응답 0",
    async (_l, route, body, active, status, kinds, outcome) => {
      const ctx = await setup();
      standard(ctx);
      if (!active) ctx.up.on("check", json(200, { active: false }));
      const s = await mintSession(ctx);
      const all = await hostileClient(ctx);
      expect(all.map((i) => i.label)).toEqual(HOSTILE_LABELS);
      const cookie = cookieOf(s, all.flatMap((i) => i.cookies));
      const headers = all.flatMap((i) => i.headers);
      const needles = Object.assign({}, ...all.map((i) => i.needles), sessionNeedles(s)) as Needles;
      expect(Object.keys(needles), "needles carry the incoming session · CSRF · pkce values (V3-1)").toEqual(
        expect.arrayContaining([
          "incoming __Host-jt_session",
          "incoming __Host-jt_csrf",
          "incoming __Host-jt_pkce",
          "incoming pkce verifier",
          "incoming pkce state",
        ]),
      );
      const request =
        route === "session"
          ? get(ROUTE_PATH.session, { cookie, headers })
          : post(ROUTE_PATH.logout, { cookie, csrf: s.csrf, body, headers });
      const out = await run(ctx, route, request);
      expect(out.status, `${route} status`).toBe(status);
      expect(ctx.up.kinds(), `${route} downstream kinds (fresh instance — no cache hit)`).toEqual(kinds);
      if (route === "logout") {
        expect(ctx.up.ofKind("sessions-revoke")[0].json, "all-devices body is not narrowed").toEqual({
          all_devices: true,
          reason: "logout_all",
        });
      }
      expectNoNeedlesDownstream(ctx, needles);
      expectNoNeedles(ctx, [out], needles);
      assertResponseHeaders(route, outcome, out.res, { endSession: route === "logout" });
    },
  );
```

- 「모든 기기」 본문은 표 안에 글자 그대로 적는다 — 뒤에 선언되는 상수(`ALL_DEVICES` — 시험:1928)를 표에서 쓰지 않는다(선언 순서에 기대지 않게).
- 사전 확인(저장소 밖 사본 — 초안 r0): ① + ②를 적용한 사본에서 `tsc --noEmit` 오류 0(같은 형 표면의 대역 `gateway.ts`를 둔 채 — `.superpowers/t092/evidence/r0/g83b-tsc.log`) · 등록 사례 331 · 이름 331개 모두 다름 · G8-3 계열 5(`r0/g83b-count.log`) · HEAD 대비 삭제 줄 0 · 추가 54.
- 적용 직후 기대: `… exec vitest run src/lib/gateway.test.ts` → `Tests  325 failed | 6 passed (331)`(G8-3b 두 건도 `Cannot find module '/src/lib/gateway'`) · 전체 tsc = TS2307 한 줄.

**③ cfg pk-3**(⓪-0 — D3): :88 `const DEPENDENCIES = ['jose', 'next', 'react', 'react-dom'];` · :225의 배열에서 `'jose'` 삭제 · :222 주석 「(ulid · tailwindcss · …)」로. 그 밖 줄 0.

**④ cfg pk-2 + `apps/web/package.json` `scripts.typecheck`**(Q3)

```
// cfg :83(기대 — 시험 먼저) = package.json scripts.typecheck(뒤)
node scripts/gen-content.mts --mode production && next typegen && tsc --noEmit -p tsconfig.build.json && tsc --noEmit -p tsconfig.json
```

- 빨강: pk-2 `scripts.typecheck 정확(D7)` → 스크립트 한 줄을 고치면 초록. `run typecheck` 자체는 `src/lib/gateway.ts`가 생길 때(조각 ①)까지 TS2307 한 줄로 실패한다(올바른 이유 — 기록).
- 두 tsc를 다 두는 까닭: 앞의 것은 `next build`와 같은 범위(제품 코드)라 오류가 어느 쪽인지 바로 가린다. 뒤의 것은 `tests/**` · `**/*.test.ts` · `__tests__/**` · `scripts/**`까지 본다(`tsconfig.json` include — t091 D7). 둘 다 `incremental`이라 `tsconfig.build.tsbuildinfo` · `tsconfig.tsbuildinfo`를 쓴다(`apps/web/.gitignore` `*.tsbuildinfo`).
- `next.config.ts`의 `typescript.tsconfigPath: './tsconfig.build.json'`은 그대로다(nc-4 — `next build`는 계속 시험을 뺀 범위).

### D9 TDD 조각 · 사례(web-builder opus 하나 · 순서대로 · 조각마다 시험 먼저 빨강 → 구현 → 초록)

**새 gateway 수준 사례의 자리 — 선택지**(C-1)

| 선택지 | 내용 | 장점 | 비용 |
|---|---|---|---|
| (A) 시험 끝에 덧붙임 | `gateway.test.ts` 끝에 T092 묶음(G18–)을 더한다(〔브리프 K-9〕 권고) | 하네스가 하나다 · gateway 계약 사례가 한 파일에 모인다 | 승인 시험 파일 변경이 「G8-3 두 행 · fu:133」 밖으로 넓어진다(**사용자 결정 필요** — U-4) · 빌더가 빌드 내내 승인 사례 329개가 든 파일을 연다 · 파일이 3,600줄 안팎이 된다 |
| **(B) 새 파일**(택함) | `apps/web/tests/bff-gateway.test.ts` + `tests/helpers/gateway-harness.ts` | 승인 파일 변경이 D8의 사전 지정 diff로 닫힌다(빌더 수정 0 · `git diff --numstat`으로 기계 확인) · T091 선례(il-n) · gateway를 형이 있는 정적 import로 받아 Q3 관문이 형까지 본다 · `--dir tests`(지금 run-all 슬롯)가 그대로 덮는다 | 하네스 사본 약 250줄(원본은 불변이라 어긋나 갈 일은 없다 — 사본의 `run` 세 불변식은 자기 시험 gw-hs-1–3이 고정하고 렌즈 C가 사본 전체를 원본의 같은 이름과 한 번 대조 — F-7) |
| (C) 하네스 추출 | 시험 파일의 하네스를 `__tests__/harness.ts`로 옮겨 두 파일이 함께 쓴다 | 사본 0 | 승인 파일의 약 300줄이 움직인다 — 329사례 전체를 다시 검토해야 한다 |

**하네스 `tests/helpers/gateway-harness.ts`**(C-1)
- 승인 도우미는 **import만** 한다: `../../src/lib/__tests__/{fake-upstream,headers,cookies,invariants,needles,oracle-jwe}`. 고치지 않는다.
- 옮기는 것(시험 파일의 같은 이름 함수와 뜻이 같아야 한다 — 출처 줄): `T0` · `T0S`(:120 · :121) · `baseEnv`(:162) · `setup`(:193 — 단 gateway는 정적 import) · `run`(:228 — reject 0 · `Response` 인스턴스 · **로그 정확히 1줄**) · `get` · `post`(:257 · :263 — `post`는 메서드 인자를 더 받는다) · `claims` · `mintSession` · `cookieOf`(:290–:311) · `follow`(:314) · 요청 꼴 `sessionReq` · `proxyReq` · `refreshReq` · `logoutReq`(:319 · :323 · :327 · :331) · `sealPkce` · `callbackReq` · `idClaims` · `codeTokens`(:351–:412) · `standard`(:422) · `expectProblem` · `expectLogForm` · `expectLog`(:469 · :484 · :503) · `expectNoNeedles`(:515) · `expectNoNeedlesDownstream`(:543) · `expectEndSession`(:554) · `expectRotated`(:570) · `expectTimeoutAt3s`(:586) · `HOSTILE_LABELS` · `sessionNeedles` · `hostileClient`(:1443 · :1459 · :1471). **규칙**(F-7 · 〔VA-7〕 · 〔VB-12〕): 이 목록은 최소다 — 새 사례가 쓰는 시험 파일 안 도우미는 목록에 없어도 같은 뜻으로 옮긴다(빌더는 옮긴 것을 조각 보고에 적는다). 렌즈 C의 대조 범위는 **사본 전체 ↔ 원본의 같은 이름**이다.
- `bff-gateway.test.ts`도 맨 위에서 `installFileInvariants()`를 부르고 가짜 상류를 `track()`으로 올린다 — 전역 `fetch` 0 · `console` 0 · `redirect: 'manual'` · origin 허용 목록 · C8 헤더 이름 정확 · 폐기 확인 `no-store` 불변식이 새 `gw` 사례에도 그대로 걸린다(iv:50–:96). 어댑터 · 라우트 시험(`ad` · `rf`)은 전역 `fetch` · `console.log`를 일부러 지나므로 이 불변식을 설치하지 않고, 사례마다 자기 대역(`vi.stubGlobal` · `vi.spyOn`)을 두고 끝에 되돌린다 — 실제 네트워크로 나가는 길은 없다(대역이 없는 사례에서 전역 `fetch`가 불리면 실패하게 기본 대역을 「불리면 던짐」으로 둔다).
- 가짜 비밀은 전부 실행 중에 만든다(`fake()` · `randomHex()` · `fakeJwt()` — t086 D9-5). 비밀 꼴 리터럴 0.
- **사본에만 있는 것 셋**(원본 `setup`에는 없다 — 모두 선택 인자이고, 주지 않으면 원본과 같은 동작이다)
  - `setup({ deps })`: 주입 의존 가운데 하나를 그 사례의 것으로 바꾼다. 최종 방어선 사례(gw-rj)가 「한 번만 던지는 시계」를 넣는 자리다 — 가짜 상류의 처리기가 특정 호출을 받은 순간 표식을 켜고, 그 뒤 첫 `now()`가 한 번 던진 뒤 표식을 끈다(호출 횟수에 기대지 않는다 · 방어선은 로그 `ts`에 맥락의 진입 시각을 쓴다 — D4-6). gw-rj-5 `[시계]`는 같은 자리에 「처음부터 늘 던지는 시계」를 넣는다(맥락 생성부터 실패한다 — F-6). gw-rj-5 `[url 던짐]`은 이 자리를 쓰지 않는다 — 시계는 그대로 두고 `url` getter가 던지는 `Request` 하위 클래스를 보내 맥락 생성을 반드시 실패시킨다(G-4). 하네스의 도우미는 시계를 부르지 않는다(`sealPkce`는 상수 `T0S`를 쓴다 — 시험:356).
  - `setup({ wrapFetch })`: `deps.fetch`를 그 사례에서만 감싼다(판정 R-13 · 〔B-4〕). gw-px-4의 첫 행이 가짜 상류의 응답을 받아 `content-type`을 뺀 **바이트 본문** `Response`로 다시 만들어 돌려주는 자리다 — 승인 가짜 상류의 `raw()`는 문자열 본문만 받고(fu:91–:93), 문자열 본문 `Response`에는 런타임이 `text/plain;charset=UTF-8`을 붙인다(실측(비판 B 탐침 P4 — 측정 전용): 바이트 본문이면 `null`). 감싼 함수도 인자는 `Request` 하나다(iv 불변식 그대로).
  - `setup({ create })`: `createGateway`를 그 사례가 넘긴 것으로 쓴다. cc-4가 상수 모듈을 대역으로 바꾼 뒤 다시 적재한 gateway를 넣는 자리다. gw-rj-4 `[refresh]`도 이 자리로 `bff/cache.ts`를 대역으로 바꾼(공장이 만든 캐시의 `delete`가 던진다 · 나머지는 실제 것) gateway를 넣는다(F-3).
- **새 사례의 이름 규칙**(판정 R-11 — 판정 정규식이 이 규칙에 기댄다): 모든 새 사례의 이름은 「`<id>` + 공백」으로 시작한다. `it.each` 행은 「`<id> [<행 이름>] …`」 꼴이고, 라우트가 갈리는 행의 `<행 이름>`은 라우트 이름으로 시작한다(예: `gw-m-1 [login POST] …` · `gw-cs-1 [refresh] …` · `gw-px-3 [logout] check …`). 한 id의 행들은 서로 다른 이름이어야 한다. 이름의 `<id>` 뒤에는 다른 사례 id를 적지 않는다 — 끝 구분자가 없는 판정 정규식(`gw-hs-` · `gw-cb-` · `gw-he-` · `gw-lo-` 등)이 이름 어디에든 걸리기 때문이다(G-16 · 〔VFB-12〕).
- **하네스 자기 시험**(gw-hs-1–3 — 판정 R-11 · 〔A-10 ③〕 · 〔B-12〕): 사본의 `run`이 원본과 같은 세 불변식을 실제로 거는지 본다 — 거부하는 가짜 핸들러 · `Response`가 아닌 값을 돌려주는 가짜 핸들러 · 로그를 0줄 또는 2줄 내는 가짜 핸들러를 `run`에 넣으면 `run`이 실패해야 한다(`await expect(run(…)).rejects…`). 가짜 핸들러는 그 사례 안에서만 만든 객체다(실제 gateway를 건드리지 않는다).

**조각**(담당 · 구현 대상 · 판정)

| 조각 | 담당 | 구현 대상 | T089 — 초록이 되는 묶음(판정 정규식 이름 · **고르는 수**) | 새 사례(파일 · 판정 정규식 이름 · 계획 수) |
|---|---|---|---|---|
| CP-S | 컨트롤러 | **설계 확정 전** 스파이크(§3 — 대역 gateway + D5의 어댑터 · 라우트 꼴 · 저장소 밖 사본 · 커밋 0 · 빌더에게 주지 않는다) | — | — |
| ⓪ | 컨트롤러 | jose 설치(D3) | cfg pk-3 | — |
| Ⓟ | 컨트롤러 | 사전 지정 diff(D8 ① ② ④) → 빨강 관찰 · 기록 → 패치 sha256 기록(C-22) | (빨강: `gateway.test.ts` `325 failed \| 6 passed (331)` · 전체 tsc 1줄) | cfg pk-2 |
| Ⓒ | 컨트롤러 | §0-5 표를 사용자에게 알린 뒤 계약 선적용(§4-2 문장을 작업 트리에) → 세 파일의 사본 · sha256 기록(합격선 13) | — | — |
| ① | 빌더 | 하네스(+ 자기 시험) · `bff/constants` · `env` · `paths` · `seal`(s256) · `gateway.ts` 표면(핸들러 일곱은 아직 고정 503 — 방어선의 「그 밖」 꼴 — 만 돌려준다) | G0-1 · G1-3 · G2-4 · G10-9 · G16-1 — `T089-①` · **24** | `bff-gateway`: gw-hs-1–3 · gw-env-1 · gw-sc-1 — `gw-①` · 7 / `bff-source`: sg-1–sg-4 — `sg-①` · 4 |
| ② | 빌더 | `respond` · `cookies` · `seal`(봉인 · 복호) · 메서드 판정 · `routes/login` | G1-1 · G1-2 · G2-1–G2-3 · G13-3 — `T089-②` · **34** | `bff-gateway`: gw-m-1–3의 `[login …]` 행 · gw-or-1 · gw-or-3 · gw-sc-2 · gw-rj-1 — `gw-②` · 13 |
| ③ | 빌더 | `upstream`(호출기 · 코드 교환) · `routes/callback` | G2-5 · G3 전부 · G4-1 · G13-4 · G13-5 · G17-1 callback · G9-1 · G9-2 · G13-9의 `[callback]` 행 — `T089-③` · **37** | `bff-gateway`: gw-cb-1–8 · gw-or-2 · gw-m-1–3의 `[callback …]` 행 · gw-rj-2 · gw-rj-5(`[시계]` · `[url 던짐]`) — `gw-③` · 41 |
| ④ | 빌더 | `cache` · `session`(관문 · 확인 캐시 · inactive의 RFC 7009) · `routes/session` · `routes/health` | G4-2 · G4-3 · G5-1–G5-4 · G6-3 · G6-4 · G15 전부와 `session` · `[session]` · `[health]` 행(G4-4 · G6-1 · G6-2 · G8-3 · **G8-3b** `[session inactive]` · G9-1 · G9-2 · G13-9) — `T089-④` · **51** | `bff-gateway`: gw-ca-1 · gw-he-1–3 · gw-env-2 · gw-m-1–3의 `[session …]` · `[health …]` 행 — `gw-④` · 23 / `bff-cache`: cc-1–cc-3 — `cc-④` · 3 |
| ⑤ | 빌더 | `session`(교환 캐시 · 교환 토큰 확보) · `routes/refresh` · `routes/proxy` | G5-5 · G7 전부 · G8-1 · G10-1–G10-8 · G11-14–G11-17 · G12-1 · G12-2 · G13-6 · G13-8 · G16-2–G16-4와 `refresh` · `proxy` 행(G4-4 · G6-1 · G6-2 · G8-3 · G9-1 · G9-2 · G11-1 · G13-9 · G17-1) — `T089-⑤` · **111** | `bff-gateway`: gw-px-1 · 2 · 4 · 5 · 6 · gw-px-3의 `[proxy]` · `[refresh]` 행 · gw-cs-1 · gw-cs-2의 `[refresh]` 행 · gw-cs-3 · gw-m-1–3의 `[refresh …]` 행 · gw-rj-4(`[proxy]` · `[refresh]`) — `gw-⑤` · 39 / `bff-cache`: cc-4 — `cc-⑤` · 1 |
| ⑥ | 빌더 | `routes/logout` | G8-2 · G11-2–G11-13 · G12-3 · G13-1 · G13-2 · G13-7 · G16-5와 `logout` 행(G4-4 · G8-3 · **G8-3b** `[logout all_devices:true]` · G9-1 · G11-1 · G13-9 · G17-1) — `T089-⑥` · **68** → `gateway.test.ts` **331 passed**(T092 몫 325) | `bff-gateway`: gw-lo-1–3 · gw-cs-1 · gw-cs-2의 `[logout]` 행 · gw-px-3의 `[logout]` 행 · gw-rq-1 · gw-m-1–3의 `[logout …]` 행 · gw-rj-3 — `gw-⑥` · 31 |
| ⑦ | 빌더 | `bff-adapter.ts` · `app/api/**/route.ts` 일곱 | — | `bff-adapter`: ad-1–9 · ad-12 · ad-13 — 파일 전체 · 17 / `bff-routes`: rf-1–6 — 파일 전체 · 24 / `bff-source`: sg-5 — `sg-⑦` · 1 |
| ⑧ | 빌더 | 통합: `typecheck` · `build` · `next start` + `site` + 손 요청 | 합격선 5–8 | — |
| ⑨ | 컨트롤러 | 컨테이너 실측 — **구현을 끼운 재확인**(§3 CP-0–CP-5 · CP-7 — CP-S가 이미 닫은 것은 다시 확인하고, 구현이 있어야 잴 수 있는 것을 처음 잰다) | 합격선 9 | — |
| ⑩ | 빌더(사본) | 변이(D10) | — | (살아남으면 사례를 시험 먼저 보탠다) |
| ⑪ | 컨트롤러 | 문서 · 미러 · 슬롯(§4-1) · VD 결과 문장 | 합격선 11 | — |

**판정 정규식 원문**(판정 R-11 · 〔B-12〕 — `-t`에 넣는 글자 그대로다. 따옴표 안이 정규식이고, 끝의 공백도 정규식의 일부다)

```
T089-①  -t "G0-1 |G1-3 |G2-4 |G10-9 |G16-1 "
T089-②  -t "G1-[12] |G2-[123] |G13-3 "
T089-③  -t "G2-5 |G3-|G4-1 |G9-[12] \[callback\]|G13-[45] |G13-9 \[callback\]|G17-1 callback "
T089-④  -t "G4-[23] |G4-4 session |G5-[1-4] |G6-[12] session |G6-[34] |G8-3 \[session\]|G8-3b \[session |G9-[12] \[(session|health)\]|G13-9 \[(session|health)\]|G15-"
T089-⑤  -t "G4-4 (proxy|refresh) |G5-5 |G6-[12] (refresh|proxy) |G7-|G8-1 |G8-3 \[refresh\]|G9-[12] \[(refresh|proxy)\]|G10-[1-8] |G11-1 refresh |G11-1[4-7]b? |G12-[12] |G13-[68] |G13-9 \[(refresh|proxy)\]|G16-[234] |G17-1 (refresh|proxy-)"
T089-⑥  -t "G4-4 logout |G8-2 |G8-3 \[logout\]|G8-3b \[logout |G9-1 \[logout\]|G11-1 logout |G11-[2-9]b? |G11-1[0-3] |G12-3 |G13-[127] |G13-9 \[logout\]|G16-5 |G17-1 logout-"
T091    -t "G0-2 |G14-"
gw-①    -t "gw-hs-|gw-env-1 |gw-sc-1 "
gw-②    -t "gw-m-[123] \[login|gw-or-[13] |gw-sc-2 |gw-rj-1 "
gw-③    -t "gw-cb-|gw-or-2 |gw-m-[123] \[callback|gw-rj-[25] "
gw-④    -t "gw-ca-1 |gw-he-|gw-env-2 |gw-m-[123] \[(session|health)"
gw-⑤    -t "gw-px-[12456] |gw-px-3 \[(proxy|refresh)\]|gw-cs-[12] \[refresh\]|gw-cs-3 |gw-m-[123] \[refresh|gw-rj-4 "
gw-⑥    -t "gw-lo-|gw-cs-[12] \[logout\]|gw-px-3 \[logout\]|gw-rq-1 |gw-m-[123] \[logout|gw-rj-3 "
cc-④    -t "cc-[123] "
cc-⑤    -t "cc-4 "
sg-①    -t "sg-[1-4] "
sg-⑦    -t "sg-5 "
```

- **T089 쪽은 계산한 수다**(이 판 · `.superpowers/t092/evidence/r1/`): 등록 이름 329개(HEAD — `vitest list --staticParse=false src/lib/gateway.test.ts`)에 D8 ②가 더할 `G8-3b` 두 이름을 보탠 331개를 위 일곱 정규식(`T089-①`–`⑥` + `T091`)이 **겹침 0 · 빠짐 0**으로 가른다 — 24 + 34 + 37 + 51 + 111 + 68 + 6 = 331. 같은 정규식을 실제 CLI(`vitest list … -t`)에 넣은 줄 수도 HEAD에서 24 · 34 · 37 · 50 · 111 · 67 · 6이다(④ · ⑥이 하나씩 적은 것은 `G8-3b`가 아직 없어서다 — Git Bash에서 일곱 모두, pwsh(작은따옴표)에서 `T089-③`을 확인했다).
- **id만 적으면 접두가 겹친다**(r0의 「묶음 id를 `|`로 이은 패턴」을 버린 까닭 — 실측(비판 B 탐침 P4 — 측정 전용) · 이 판 재계산): `-t "G11-1"` = 16건(뜻한 것은 2) · `"G7-1"` = 3(1) · `"G3-1"` = 8(7). 그래서 id 뒤에 공백을 붙이거나 `[행 이름]`까지 적는다.
- vitest는 `-t`를 「`<describe 이름> > <사례 이름>`」(` > `로 이은 전체 이름 — vitest@5.0.5 `dist/task-utils.js`:51–:53 · :224 · F-8 · 〔VB-9〕)에 건다. 지금 정규식은 그 경계를 넘지 않아 사례 이름에만 걸어도 결과가 같다(검증 B가 실제 CLI로 확인). 새 시험 파일의 `describe` 이름에는 사례 id 꼴(`gw-` · `cc-` · `ad-` · `rf-` · `sg-`로 시작하는 낱말)을 쓰지 않는다.
- **새 사례 쪽은 계획 수다**(아래 사례 표의 「계획 수」 칸의 합 — 아직 등록 전이라 계산이 아니다). 빌더가 행을 더하거나 줄이면 조각 보고에 id · 행 단위로 적고, 컨트롤러가 조각 ⑦ 뒤 등록 이름으로 N을 고정한다(합격선 3).

**판정 명령과 기대 수**

- 조각 판정(멈춤 기준): `pnpm --filter @jt/web --fail-if-no-match exec vitest run src/lib/gateway.test.ts -t "<T089-n>"` → `Tests  <고르는 수> passed | <331 − 고르는 수> skipped (331)` · failed 0 · exit 0. 새 사례는 `pnpm --filter @jt/web --fail-if-no-match exec vitest run --dir tests <파일 이름> -t "<정규식>"` → `<계획 수> passed` · failed 0(`ad` · `rf`는 파일 전체).
- 처음 쓰는 셸에서는 먼저 `… exec vitest list --staticParse=false src/lib/gateway.test.ts -t "<정규식>"`의 줄 수가 아래 「고르는 수」와 같은지 본다(따옴표 · 역슬래시가 셸을 지나며 바뀌지 않았는지 — `vitest list`의 기본값인 정적 판독은 `it.each`를 펴지 않으므로 `--staticParse=false`를 붙인다).
- 회귀: 조각 끝마다 `… exec vitest run src/` 전체와 `… exec vitest run --dir tests`를 한 번씩 돌려 아래 누적 수와 대조한다. passed가 표보다 **작으면 멈춘다**(앞 조각에서 초록이던 사례가 다시 빨강이거나 이 조각 몫이 덜 됐다). **크면 멈추지 않고** 먼저 초록이 된 사례 이름을 적는다(뒤 조각 몫이 앞 조각 구현으로 이미 만족된 것 — 예: 설정 무효 503만 보는 G16-4).

| 조각 끝 | `gateway.test.ts -t "<T089-n>"` | `gateway.test.ts` 전체(331) | `vitest run src/`(353) | `vitest run --dir tests`(계획) |
|---|---|---|---|---|
| Ⓟ 뒤 | — | 6 passed · 325 failed | 28 passed · 325 failed | 71 passed |
| ① | 24 passed · 307 skipped | 30 · 301 | 52 · 301 | 82 |
| ② | 34 · 297 | 64 · 267 | 86 · 267 | 95 |
| ③ | 37 · 294 | 101 · 230 | 123 · 230 | 136 |
| ④ | 51 · 280 | 152 · 179 | 174 · 179 | 162 |
| ⑤ | 111 · 220 | 263 · 68 | 285 · 68 | 202 |
| ⑥ | 68 · 263 | **331 · 0** | **353 · 0** | 233 |
| ⑦ | — | 331 · 0 | 353 · 0 | 275 |

- 빨강 이유(조각의 첫 실행에서 관찰해 기록한다)
  - ①: `bff-gateway.test.ts`는 `../src/lib/gateway` 부재로 수집 실패(이때만 인정) · T089 쪽은 `Cannot find module '/src/lib/gateway'` · `sg-1`은 범위 단언 실패(`gateway.ts`가 없다). **`sg-2`–`sg-4`는 범위가 생기면 처음부터 초록이다**(위반이 아직 없다) — 올바른 이유의 빨강은 sg-4의 양성 짝(심은 말뭉치)과 변이 bm-41로 본다(판정 R-11). `sg`를 ①에 두는 까닭: ⑦에 두면 조각 ①–⑥ 동안 원문 규율 위반을 모른다(〔B-12 ④〕).
  - ②–⑥: 핸들러가 아직 고정 503(또는 앞 조각까지의 동작)만 내므로 **단언 실패**다(상태 · 헤더 이름 집합 · 호출 종류). 적재 · 구문 오류면 안 된다. ④의 `bff-cache.test.ts`는 `../src/lib/bff/cache` 부재로 수집 실패(이때만 인정 — 그 파일은 ④에서 처음 생긴다).
  - ⑦: 어댑터 · 라우트 파일 부재 → `rf-1` 인벤토리 단언 실패 · `sg-5` 실재 단언 실패 · `ad`는 모듈 부재(첫 실행만).
- 여러 라우트를 한 사례가 부르는 T089 사례는 **마지막 라우트가 생기는 조각**에서 초록이 된다 — 위 표와 정규식은 그 기준으로 갈랐다: G12-1 · G12-2 · G13-8 · G16-2 · G16-4는 ⑤(refresh · proxy가 마지막) · G8-2 · G11-2 · G11-13 · G12-3 · G13-1 · G13-2는 ⑥(logout이 마지막). 행마다 라우트가 다른 `it.each`(G4-4 · G6-1 · G6-2 · G8-3 · G8-3b · G9-1 · G9-2 · G11-1 · G13-9 · G17-1)는 행 이름으로 갈랐다 — r0의 묶음 표는 이 가운데 열두 행을 한두 조각 늦게 적었었다(〔B-12 ①〕).

**`gw` — `tests/bff-gateway.test.ts`**(gateway 수준 · 값 출력 0 · 사례마다 새 인스턴스 · id 43 · 계획 수 154 — 조각과 행 수는 아래 「새 사례 인벤토리」)

| id | 사례 | 단언 |
|---|---|---|
| gw-hs-1 | 하네스 자기 시험 — 거부(판정 R-11) | 거부하는 가짜 핸들러를 `run`에 넣으면 `run`이 실패한다(원본 :231–:235의 G17 불변식) |
| gw-hs-2 | 하네스 자기 시험 — `Response` 아님 | `Response`가 아닌 값(객체 · `undefined`)으로 이행하는 가짜 핸들러 → `run`이 실패한다(원본 :236–:238) |
| gw-hs-3 | 하네스 자기 시험 — 로그 줄 수(`it.each` 2: `[0줄]` · `[2줄]`) | 로그를 내지 않거나 두 번 내는 가짜 핸들러 → `run`이 실패한다(원본 :246–:247 「정확히 한 줄」) · 대조: 한 줄을 내는 가짜 핸들러는 통과한다 |
| gw-sc-1 | scope 상수(Q6) | 공개 표면의 `AUTHORIZE_SCOPE` 글자열 = `openid email profile offline_access tenant` · 다섯 이름 중복 0 |
| gw-sc-2 | login의 scope = 상수(Q6) | login 302 `Location`의 `scope` 질의 값 = `AUTHORIZE_SCOPE` |
| gw-m-1 | 계약 행 밖 메서드(Q5 d) — 여섯 라우트 × 표준 메서드 중 계약 밖 여섯(`it.each` 36 — 행 이름 `[<라우트> <메서드>]`) | 유효 설정 · 유효 세션 + 맞는 CSRF(callback은 유효 pkce + `code` + 맞는 `state`)를 실어도 404 `not-found` problem · 헤더 = `body` 꼴(Set-Cookie 0 · `x-end-session-url` 0 · `location` 0) · 상류 0 · 로그 1줄(route 템플릿 · upstream `null` · exchange `null`). HEAD 행은 G10-3 꼴(상태 · B 헤더 · 쿠키 0) |
| gw-m-2 | 양성 짝(공허 방지 — `it.each` 6: `[<라우트>]`) | 같은 요청을 계약 메서드로 보내면 동작한다 — login GET 302 · callback GET 302 · session GET 200 · health GET 200 · refresh POST 204 · logout POST 204 |
| gw-m-3 | 설정 무효(`{}`)에서도 메서드 404가 먼저(C-19 k — `it.each` 6: `[<라우트>]`) | 라우트마다 계약 밖 메서드 하나 → 404(503 아님) · 상류 0 · callback 행은 유효 꼴 pkce 쿠키를 실어도 `Set-Cookie` 0(pkce 삭제 0) |
| gw-or-1 | login origin(C-14) | 적대 헤더(`origin` · `referer` · `x-forwarded-host` · `x-forwarded-proto` · `host` · `forwarded`)를 실어도 `redirect_uri` = 요청 URL origin + `/api/auth/callback` · `Location`에 적대 호스트 0 |
| gw-or-2 | callback origin | 같은 적대 헤더 → 코드 교환 form의 `redirect_uri` = 요청 URL origin + `/api/auth/callback` · 302 `Location` = 봉인 값 |
| gw-or-3 | `return_to` 해석 origin(`it.each` 2: `[적대 origin]` · `[요청 origin]`) | `[적대 origin]` 적대 헤더를 실은 `return_to=<적대 origin의 절대 URL>` → 400 `invalid-return-to`(적대 헤더가 그 origin을 「같은 origin」으로 만들지 못한다) / `[요청 origin]` `return_to=<요청 origin 자신의 절대 URL>` → 400 `invalid-return-to` · pkce 0 · 상류 0(절대 URL은 같은 origin이어도 받지 않는다 — 계약 :39 · T089 G2-2에는 이 행이 없다 · F-18 · 〔VB-13〕) |
| gw-cb-1 | 코드 교환 400 `invalid_grant`(Q5 a) | 400 `invalid-state` · `callback-error` 꼴(pkce 삭제) · 세션 쿠키 0 · 토큰 호출 1 · 로그 = (callback, `authentik`, `null`) · level `warn` |
| gw-cb-2 | 그 밖 4xx(`it.each` 10: 400 `invalid_request` · 400 JSON 아닌 본문 · 401 `invalid_client` · 403 · 404 · 429 · **401 + `invalid_grant`** · **403 + `invalid_grant`** · **400 + `error`가 대문자 `INVALID_GRANT`** · **400 + `error`가 배열 `["invalid_grant"]`** — 뒤 넷은 판정 R-14 · 〔A-10 ②〕 · 〔B-13 ④〕) | 모두 503 `upstream-unavailable` · `callback-error` 꼴 · 세션 쿠키 0(400 `invalid_state`가 아니다 — 판정은 「상태 400 **이고** 글자 그대로 그 문자열」) |
| gw-cb-3 | `error=` 질의(Q5 b — `it.each` 2: `code` 있음 · 없음) | 유효 pkce · 맞는 `state`여도 400 `invalid-state` · 토큰 호출 0 · pkce 삭제 |
| gw-cb-4 | `code` 꼴(`it.each` 3: 없음 · 빈 값 · 둘) | 400 `invalid-state` · 토큰 호출 0 |
| gw-cb-5 | `state` 둘(`it.each` 2: 같은 값 · 다른 값) | 400 `invalid-state` · 토큰 호출 0 |
| gw-cb-6 | 200인데 `refresh_token`이 꼴 밖(`it.each` 3: 없음 · 빈 문자열 · 숫자 — C-19 r) | 503 · 세션 쿠키 0 · pkce 삭제 |
| gw-cb-7 | ID 토큰 `email` · `name`이 꼴 밖(`it.each` 4: 숫자 · 객체 · `null` · 빈 문자열 — §0-5 #11의 권고 쪽) | 302(로그인 성공) · 세션 평문에 그 키 0(나머지 키 정확) |
| gw-cb-8 | ID 토큰 `aud` 배열(`it.each` 4) | client id를 담은 배열 → 302 · 담지 않은 배열 · 빈 배열 · 숫자 → 503 |
| gw-px-1 | 프록시 내부 refresh 실패(Q5 c — `it.each` 6: 400 `invalid_grant` · 400 `invalid_request` · 401 · 500 · 302 · fetch TypeError) | 503 `upstream-unavailable` · `body` 꼴(**Set-Cookie 0**) · 호출 = [check, token-refresh] · 교환 0 · pod 0 · 로그 = (proxy, `authentik`, `null`) |
| gw-px-2 | 프록시 내부 refresh의 시간 초과(`it.each` 2: 매달림 · 헤더 뒤 본문 정지) | 2999 ms 미결 · 3000 ms에 gw-px-1과 같은 503(호출 1 · abort) |
| gw-px-3 | 매달림 사례가 없던 확인 호출 셋(〔브리프 §2-5 4〕 — `it.each` 3: `[proxy] check` · `[refresh] check` · `[logout] check`) | 3000 ms에 proxy · refresh = 503 · Set-Cookie 0 · 호출 [check] / logout = [check, rfc7009] → 두 쿠키 삭제 503 · `x-end-session-url` |
| gw-px-4 | 중계 경계(C-19 p · 판정 R-2 · R-13 — `it.each` 10) | ① 200 본문 있음 + `content-type` 없음 → 503: **이 행만 `setup({ wrapFetch })`로 `deps.fetch`를 감싸** 가짜 상류의 응답을 `content-type` 없는 바이트 본문 `Response`로 다시 만들어 준다 — 사례는 먼저 「gateway가 받은 응답의 `content-type`이 `null`이다」를 단언한다(공허 방지 · 승인 도우미 수정 0) ② 200 `application/problem+json` → 503 ③–⑤ 200 `application/jsonx` · `application/json-seq` · `text/json` → 503 ⑥ 200 `Application/JSON; charset=UTF-8` → 중계(`content-type` 원문 그대로) ⑦ 201 `application/json` → 중계 ⑧ 409 `Application/Problem+JSON` → 중계 ⑨ **204 `application/json`(본문 0)** → 503 + 회전 쿠키 ⑩ **205 `application/json`(본문 0)** → 503 + 회전 쿠키(⑨ · ⑩의 가짜 응답은 `{ status, headers, body: null }` 꼴 — fu `Reply`가 받는다). 503 행은 모두 `rotated` 꼴(회전 쿠키) · reject 0 |
| gw-px-5 | 상류 본문 상한(C-19 o — `it.each` 2) | pod 200 `application/json` 본문 1,048,577 B → 503 · 정확히 1,048,576 B → 중계(바이트 수 같음) |
| gw-px-6 | 회전 응답의 CSRF(C-19 n — `it.each` 4) | 프록시 요청에 CSRF 쿠키 없음 · 꼴 밖 · 둘 → 200 + 새 `__Host-jt_csrf`(소문자 16진 32자 · 들어온 값과 다름) · 유효 하나 → 같은 값(양성 짝) |
| gw-cs-1 | CSRF 대문자 16진(쿠키 · 헤더 같은 값 — C-19 m · `it.each` 2: `[logout]` · `[refresh]`) | 403 `csrf-mismatch` · 상류 0 · Set-Cookie 0(`[logout]` 행은 `x-end-session-url` 0도 — H-10) |
| gw-cs-2 | `__Host-jt_csrf` 둘(같은 값 · 헤더 일치 — `it.each` 2: `[logout]` · `[refresh]`) | 403 · 상류 0 · `Set-Cookie` 0 · `x-end-session-url` 0(G-3 — `[logout]` 행이 ① 뒤에 닫는 꼴을 켜는 꼴을 죽인다 · bm-50) |
| gw-cs-3 | refresh: 무효 세션 쿠키 + CSRF 불일치 | 401 `session-revoked` + 두 쿠키 삭제(쿠키 판정이 먼저 — 계약 :51) |
| gw-lo-1 | logout 본문 — 문법 밖 · 읽기 오류(C-19 l · 판정 R-1 · F-15 — `it.each` 12) | ① 중복 키(`true` 뒤 `false`) ② 중복 키(`false` 뒤 `true`) ③ 이스케이프된 키 ④ BOM 접두 ⑤ 유효 본문 뒤 글자 ⑥ **낱말 안 공백 `tr ue`** ⑦ **낱말 안 줄바꿈 `fal<LF>se`** ⑧ **키 안 공백 `"all_ devices"`** ⑨ **키 안 탭** ⑩ 토큰 사이의 비ASCII 공백(NBSP) ⑪ 토큰 사이의 폼 피드 ⑫ **`[본문 읽기 오류]`** 유효 세션 · CSRF + 첫 읽기에서 오류 나는 본문 스트림(F-15 · 〔VB-6〕 — F-15 400 매핑 — 정상 400도 `closing`으로 쿠키를 정하므로 ③ 읽기 중에 켜는 꼴을 죽인다 · G-3) — 요청 꼴 = `new Request(url, { method: 'POST', headers, body: <첫 pull에서 오류 내는 ReadableStream>, duplex: 'half' })`(하네스 `post`는 문자열 본문만 받는다 · init은 `RequestInit`으로 단언하거나 변수로 넘긴다 — TS 5.9.3 lib.dom의 `RequestInit`에 `duplex`가 없어 객체 리터럴이면 합격선 5 형 검사에서 TS2353이다 · H-5) · 사례는 먼저 `request.body`가 스트림인지 단언한다(G-16) → 모두 400 `invalid-request` · 상류 0 · Set-Cookie 0 · `x-end-session-url` 0. ⑥–⑨는 r0의 「공백을 모두 지우고 비교」가 「모든 기기」 또는 유효로 통과시키던 꼴이다(〔A-1〕 · 〔B-2〕 — T089 `BAD_BODIES` 11에는 없다). 본문은 `String.fromCharCode`로 만든다(시험 소스에 날 제어 글자 · BOM을 쓰지 않는다) |
| gw-lo-2 | 토큰 사이 · 본문 앞뒤 공백은 허용(`it.each` 3 — F-4) | ① 네 공백 글자(space · tab · LF · CR)를 모든 토큰 사이와 앞뒤에 낀 `all_devices: true` 본문 → `/sessions/revoke` 본문 = 모든 기기 꼴 · 204 ② 같은 꼴의 `false` → 이 기기 꼴 · 204 ③ 공백을 두른 `{}` → 이 기기 꼴 · 204 |
| gw-lo-3 | 본문 상한(바이트 — `it.each` 2) | 유효 본문 뒤를 공백으로 채워 1,025 B → 400 · 상류 0 / 정확히 1,024 B → 204(모든 기기 본문이면 모든 기기 꼴 그대로) |
| gw-he-1 | health `checks`가 객체가 아님(C-19 q — `it.each` 3: 없음 · 배열 · 문자열) | 200 · `checks` = `{}` · 본문 키 정확 넷 |
| gw-he-2 | health 항목 꼴 | 항목 `status`가 `ok` · `fail` 밖 · `latency_ms`가 문자열 · 음수 · 항목이 객체가 아님 → 그 항목만 빠지고 나머지는 남는다 |
| gw-he-3 | health 상류 200 `text/plain`(본문은 유효 JSON) | 503 |
| gw-env-1 | 키 대소문자 — `validateEnv`(C-9 · `it.each` 2: `[대문자]` · `[섞임]`) | 대문자 64자 · 대소문자가 섞인 64자 → `validateEnv` `[]` |
| gw-env-2 | 키 대소문자 — 같은 바이트(C-9) | 소문자 키로 봉인한 세션 쿠키를 같은 키의 대문자 표기 env로 만든 인스턴스가 연다(`/api/session` 200) |
| gw-ca-1 | 폐기 확인 캐시(C-19 s) | inactive 뒤 2 s 안 같은 세션 재요청 → 확인 호출 그대로 1 · RFC 7009 2 · 401 + 삭제 / 2000 ms 뒤 → 확인 2 |
| gw-rq-1 | init을 고치는 `Request`(C-8 ① — 전역 `Request`를 OpenNext `CustomRequest` 꼴 하위 클래스로 바꿔 끼움 · 이 사례의 가짜 상류는 `track()`하지 않는다) | session 200 · proxy 200 · logout 204(TypeError 0) · 기록된 호출이 모두 `redirect: 'manual'` |
| gw-rj-1 | 최종 방어선 — login(C-19 t · 판정 R-2 「그 밖」) | `deps.randomBytes`가 던지는 login → 503 `upstream-unavailable` · `body` 꼴(쿠키 없음) · 로그 1줄(`error`) · reject 0 |
| gw-rj-2 | 최종 방어선 — callback(닫는 꼴 `pkce`) | 유효 pkce · 표준 코드 교환에서 「`token-code` 호출을 받은 뒤 첫 `now()`가 한 번 던지는」 시계(`setup({ deps })`) → 503 · `callback-error` 꼴(pkce 삭제 한 줄 · 세션 쿠키 0) · 로그 1줄(꼴은 `expectLogForm` — `upstream` · `upstream_ms` 짝 일관) · reject 0 · 호출 = [token-code] |
| gw-rj-3 | 최종 방어선 — logout(`it.each` 2) | `[본문 통과 뒤]` 유효 세션 · CSRF · 본문에서 「`check` 호출을 받은 뒤 첫 `now()`가 한 번 던지는」 시계 → 503 · `logout-deleted` 꼴(두 쿠키 삭제) + `x-end-session-url`(값은 `expectEndSession`) · 호출 = [check](방어선은 상류를 부르지 않는다) / `[검사 전]` `headers`를 읽으면 던지는 `Request` 하위 클래스(검사 ① 전의 예외) → 503 · `body` 꼴(쿠키 없음 · `x-end-session-url` 없음) · 상류 0 — 닫는 꼴이 ③ 통과 뒤에만 켜지는지 본다 |
| gw-rj-4 | 최종 방어선 — 회전 뒤(닫는 꼴 `none` + `rotated` — `it.each` 2: `[proxy]` · `[refresh]`) | `[proxy]` 첫 프록시 요청에서 「`token-exchange` 호출을 받은 뒤 첫 `now()`가 한 번 던지는」 시계 → 503 · `rotated` 꼴(새 세션 쿠키 + CSRF) · `expectRotated`(새 refresh · 나머지 평문 그대로 · CSRF 같은 값) · 호출 = [check, token-refresh, token-exchange] · pod 0 · reject 0 / `[refresh]`(F-3 · 〔VA-3〕 · 〔VB-10〕) refresh 라우트에서 refresh가 성공해 맥락 `rotated`가 놓인 **뒤** 던지게 한다 — `bff/cache.ts`를 대역으로 바꿔(공장이 만든 캐시의 `delete`가 던진다) 다시 적재한 gateway(`setup({ create })` — cc-4와 같은 자리)로 유효 세션 · CSRF의 refresh → 교환 캐시 비움에서 던짐(비움은 있는지 묻지 않고 `delete`를 부르므로 빈 캐시에서도 닿는다 — D4-8 · G-16) → 503 · `rotated` 꼴 · `expectRotated` · 호출 = [check, token-refresh] · reject 0 |
| gw-rj-5 | 최종 방어선 — 맥락 없음(전함수 — F-6 · 〔VA-6〕 · 〔VB-15〕 · `it.each` 2: `[시계]` · `[url 던짐]` — G-4 · 〔VFB-7〕) | `[시계]` 처음부터 늘 던지는 시계(`setup({ deps })`)로 유효 pkce 쿠키 · `code` · 맞는 `state`를 실은 callback `GET` → 맥락 생성(진입 시각)부터 던져 맥락이 없다 → 503 `upstream-unavailable` · `callback-error` 꼴(라우트 이름 + 메서드 `GET`으로 pkce 삭제 한 줄 · 세션 쿠키 0) · 로그 정확히 1줄(`expectLogForm` · `ts` = `1970-01-01T00:00:00.000Z` · `upstream` · `upstream_ms` · `exchange_result` `null` · `request_id` = `x-request-id`) · 상류 0 · reject 0 / `[url 던짐]` 시계는 그대로 두고 `url` getter가 던지는 `Request` 하위 클래스로 callback `GET`(맥락 생성이 반드시 던진다 — 시계를 맥락 생성에서 읽지 않는 구현이어도 맥락 없음 갈래가 돈다) → 503 `upstream-unavailable` · `callback-error` 꼴(pkce 삭제 한 줄 · 세션 쿠키 0) · problem `instance` `/` · 로그 정확히 1줄(`ts`는 시계 값) · 상류 0 · reject 0 |

**`ad` — `tests/bff-adapter.test.ts`**(`@opennextjs/cloudflare`를 `vi.mock` · 전역 `fetch` · `console.log`는 사례마다 감시 · `vi.resetModules()`로 모듈 상태 초기화 · id 11 · 계획 수 17 — 번호는 r0 · r1의 것을 지킨다: 열째 번호는 dev 초기화 사례였고 판정 R-4로 빠져 비어 있다(T081 「web 설정 묶음」이 초기화와 함께 다시 쓴다) · 열한째 번호는 끊긴 요청의 `waitUntil` 등록 사례였고 F-1로 지웠다(다시 쓰지 않는다))

| id | 사례 | 단언 |
|---|---|---|
| ad-1 | env 고르기 | 맥락 env에 7개 이름 + 다른 키 + 문자열이 아닌 값(객체 바인딩)을 두면 gateway에 닿는 것은 7개 이름의 문자열뿐(유효 설정으로 동작 — login 302) |
| ad-2 | 대체 원천 = `{}` | 맥락이 던지면 `process.env`에 같은 7개 이름을 심어 두어도 읽지 않는다 — session 503 · 맵 밖 프록시 404 |
| ad-3 | fetch 꼴(C-4) | 전역 `fetch`의 첫 인자가 문자열 URL(`Request` 아님) · POST: `init.body`가 문자열이고 원문과 같다 · GET: `body` 키 0 · `method` · 헤더 쌍 · `redirect: 'manual'` · `signal` 전달(abort가 전해진다) · `cache`는 `no-store`일 때만 키가 있다 |
| ad-4 | init은 호출마다 새 객체 | 두 호출의 init이 다른 객체 · 동결 0 · init을 고치는 가짜 `fetch`(`delete init.cache`)에서도 던지지 않는다 |
| ad-5 | 싱글턴(C-5) | 유효 맥락에서 일곱 키를 두 번씩 불러도 gateway 생성 1회(확인 캐시가 라우트 사이에 공유된다 — session 뒤 proxy의 확인 호출 0 · F-8 · 〔VB-11〕) |
| ad-6 | 대체 원천 비보관 | 던짐 → 던짐 → 유효 순서의 세 요청에서 세 번째부터 유효 설정으로 동작하고 그 뒤 생성 0 |
| ad-7 | 설정 무효 한 줄 — 무효 이름 집합마다 처음 한 번(Q5 h · C-28) | 한 모듈 상태에서 차례로: ① 맥락이 던짐 → `console.log` = 요청 줄 1 + 무효 줄 1(`invalid` = 일곱 이름 정렬) ② 다시 던짐 → 요청 줄 1뿐 ③ 맥락이 생겼는데 이름 하나가 빠짐 → 요청 줄 1 + 무효 줄 1(`invalid` = **정확히 그 이름 하나** — 처음 찍은 일곱과 다른 집합이라 다시 나간다) ④ 같은 맥락 → 요청 줄 1뿐. 무효 줄 키 정확 {`ts`, `level`, `event`, `invalid`} · 심은 값 바늘 0. 따로: 유효 설정이면 무효 줄 0 |
| ad-8 | deps | `now()` 정수 ms · `randomBytes(n)` 길이 n(두 번 다름) · `sample()` boolean · `log(line)` = `console.log(line)` 한 번 |
| ad-9 | 사슬(실제 gateway + 모킹한 유효 맥락) | `bffRoute('login')` → 302 · 전역 `fetch` 0 / `bffRoute('health')` → 전역 `fetch` 1회(URL = `<M2M>/health` · 헤더 이름 다섯) · 응답 그대로 반환 |
| ad-12 | 마지막 방어선 — 핸들러 거부(C-26 · 판정 R-14 — `it.each` 7: `[<라우트>]`) | 유효 맥락(모킹 — 설정이 유효해 무효 줄 0 · `console.log` 줄 수가 방어선 한 줄만 센다 · F-8 · 〔VB-11〕)에서 `./gateway`를 대역으로 바꿔(`createGateway`가 「바늘 문구를 담아 거부하는 핸들러 일곱」을 돌려준다) 라우트마다: 응답 503 · `application/problem+json` · 헤더 이름 = B + `content-type`(쿠키 없음) · 본문 키 정확 {`type`, `title`, `status`, `instance`, `request_id`} · `request_id` = `x-request-id`(UUID) · `instance` = 요청 pathname(질의 0) · `console.log` 정확히 1줄 · 키 9 정확 · `level` `error` · `status` 503 · `upstream` · `upstream_ms` · `exchange_result` `null` · `trace_id` 32 hex(0 아님) · 바늘 0(본문 · 헤더 · 로그). **리터럴 대조**: `type` · `title`과 로그 `route`가 실제 gateway(`vi.importActual` · 설정 `{}`)의 같은 라우트 503(logout은 세션 · CSRF · 유효 본문을 실어 ④의 503)에서 얻은 값과 글자 그대로 같다 |
| ad-13 | 마지막 방어선 — 생성이 던짐(C-26) | `createGateway`가 동기로 던지는 대역 → ad-12와 같은 꼴의 503 · 로그 1줄 · 다음 요청도 같은 꼴(던진 생성을 붙들지 않는다 — 생성 시도는 요청마다 한 번) · reject 0 |

**`rf` — `tests/bff-routes.test.ts`**(id 6 · 계획 수 24)

| id | 사례 | 단언 |
|---|---|---|
| rf-1 | 서버 진입점 인벤토리(판정 R-9 · 〔B-8〕 — r0는 `app/api/` 아래만 셌다) | **apps/web 전체**(`node_modules` · `.next` · `.open-next` 제외)를 훑어: ① 이름이 `route.<확장자>`(ts · tsx · js · jsx · mjs · cjs · mts · cts)인 파일 = **정확히 여덟** — `app/route.ts` + D5 표의 일곱(다른 자리의 `route.*` 0) ② `app/api/` 아래 파일 = 정확히 그 일곱(`page` · `layout` · 그 밖 파일 0) ③ `pages/` 디렉터리 0(Next가 읽는 두 자리 — apps/web 루트와 `src/` 바로 아래) ④ 같은 두 자리에서 이름이 `middleware.*` · `proxy.*`(Next 16의 미들웨어 파일 이름) · `instrumentation*`인 파일 0 — 더 깊은 자리의 같은 이름(내부 모듈 `src/lib/bff/routes/proxy.ts`)은 진입점이 아니다 · 두 자리의 `app/` 아래에서 Next 메타데이터 라우트 이름의 코드 파일 0(Route Handler로 빌드되는 서버 코드다 — F-16 · 〔VB-7〕). 판독식은 NX `dist/lib/metadata/is-metadata-route.js` `getCompiledRegexes`(:137–:178)의 이름 규칙 그대로다(G-15 · 〔VFB-11〕): 확장자 앞 이름이 `sitemap` · `robots` · `manifest`이거나, `icon` · `apple-icon` · `opengraph-image` · `twitter-image` 뒤에 숫자 0–1자가 붙은 것(`icon1` 꼴 — 숫자 접미 정규식 `\d?` :146 · 이름 일곱 :165–:174) · 확장자는 위 여덟. NX는 `robots` · `manifest`를 `app/` 바로 아래에서만 보지만(:165 · :166 — 앞이 `^`로 고정) rf-1은 `app/` 아래 어디서든 잡는다(보수적). `rewrites` · `redirects` · `headers`는 nc-1이 설정 키 넷으로 이미 막는다(cfg:330–:342) |
| rf-2 | export(`it.each` 7: `[<라우트>]`) | 모듈마다 키 = 정확히 {`dynamic`, `GET`, `HEAD`, `OPTIONS`, `POST`, `PUT`, `PATCH`, `DELETE`} · `dynamic === 'force-dynamic'` · 일곱 메서드가 같은 함수 |
| rf-3 | 원문(rt-4 꼴 — `it.each` 7: `[<라우트>]`) | `export const dynamic = 'force-dynamic'` 정확히 한 번 · 금지 문자열(C-6 목록) 0 · import 지정자 = D5 표의 상대 경로 하나 |
| rf-4 | 위임(`it.each` 7: `[<라우트>]`) | 어댑터를 모킹하면 파일마다 자기 키로 `bffRoute`를 정확히 한 번 부르고(D5 표), 일곱 메서드 호출이 같은 `Request`를 넘기고 받은 `Response`를 그대로 돌려준다 |
| rf-5 | h-8 꼴(실제 사슬 · 맥락 없음) | 프록시 라우트 `GET /api/proxy/not-a-pod/x` → 404 · `application/problem+json` · `type` not-found · `request_id` = `x-request-id` · nosniff · Set-Cookie 0 |
| rf-6 | 판독식 양성 짝(임시 트리 · 심은 말뭉치) | rf-1의 훑기를 임시 디렉터리(`mkdtempSync` — 끝나면 지운다 · bd 선례)에 만든 트리에 걸면 심은 것을 **하나씩 모두** 잡는다: `app/x/route.ts` · `src/app/y/route.js` · `pages/api/a.ts` · `src/pages/b.tsx` · `middleware.ts` · `src/proxy.ts` · `instrumentation.ts` · `src/instrumentation-client.ts` · `app/sitemap.ts` · `app/[lang]/opengraph-image.tsx`(F-16) · `app/icon1.tsx`(숫자 접미 — G-15) — 그리고 `node_modules/` · `.next/` 아래에 심은 같은 이름과 더 깊은 자리의 `src/lib/bff/routes/proxy.ts`는 잡지 않는다. rf-3의 원문 판독식도 심은 금지 문자열(C-6 목록 하나씩)을 모두 잡는다 |

- rf-4의 어댑터 모킹은 그 사례 안에서만 건다(`vi.doMock` + `vi.resetModules()` · 끝나면 `vi.doUnmock`) — rf-2 · rf-5는 실제 어댑터를 쓴다. rf-5의 맥락 부재는 `@opennextjs/cloudflare`를 건드리지 않고 얻는다(vitest에는 Cloudflare 맥락이 없어 `getCloudflareContext()`가 던진다 — OCF `dist/api/cloudflare-context.js`:31–:48).
- `ad`의 전역 `fetch` 대역은 `(url, init)`을 받아 `new Request(url, init)`으로 승인 가짜 상류(fu `createUpstream`)에 넘기는 다리 하나다 — 어댑터가 실제로 부르는 꼴 그대로를 가짜 상류가 기록한다.
- ad-12 · ad-13의 `./gateway` 대역은 `createGateway`만 바꾸고 `validateEnv`는 실제 것(`vi.importActual`)을 둔다 — 어댑터가 모듈 머리에서 일곱 이름을 얻는 길(`validateEnv({})`)은 그대로여야 한다. 대역은 그 사례 안에서만 걸고 끝나면 푼다(rf-4와 같은 규율).

**`sg` — `tests/bff-source.test.ts`**(원문 정적 판독 — 주석 포함 · id 5 · 계획 수 5 · sg-1–sg-4는 조각 ①부터 건다 — 판정 R-11)

| id | 사례 | 단언 |
|---|---|---|
| sg-1 | 범위(조각 ①) | gateway 쪽 = `src/lib/gateway.ts` + `src/lib/bff/**/*.ts`(파일 수 ≥ 3 · `gateway.ts` 실재). sg-2 · sg-3은 이 목록이 비어 있지 않을 때만 뜻이 있다(빈 목록이면 실패) |
| sg-2 | gateway 쪽 금지 토큰(C-16 ② — 조각 ①) | `console.` · `process.` · `Date.now` · `Math.random` · `AbortSignal.timeout` · `globalThis.fetch` 0 · **맨 `fetch(`**(바로 앞 글자가 `.`도 식별자 글자도 아닌 것) · **인자 없는 `new Date()`** · **`performance.now`** · **`setInterval`** · **전역 `Buffer`**(낱말 경계) 0(뒤 다섯 = 판정 R-14 · 〔B-18 ①〕) · `new Response(` 호출의 첫 인자에 `.body` 0(스트림 중계) · `Object.freeze(` 0 |
| sg-3 | gateway 쪽 import 허용 목록(C-16 ③ — 조각 ①) | 지정자 = `jose` 또는 `./` · `../`로 시작하는 것만(`next/` · `@opennextjs/` · `node:` 0) |
| sg-4 | 판독식 양성 짝(조각 ①) | 금지 토큰 · 금지 지정자를 심은 글자열마다 그 토큰을 잡는다 — 새 다섯 토큰 포함 · 허용 꼴(`deps.fetch(` · 형 선언의 속성 꼴 `fetch: (req: Request) => Promise<Response>;`(D4-1 — F-13) · `new Date(deps.now())` · `ArrayBuffer`)은 잡지 않는다 |
| sg-5 | 어댑터(조각 ⑦) | `src/lib/bff-adapter.ts` 실재 · import 지정자 = 정확히 `@opennextjs/cloudflare` · `./gateway` 둘(C-16 ③ — C-25 · C-26이 목록을 넓히지 않았다) · 원문에 `process.` 0(대체 원천은 `{}` — ad-2의 정적 짝) |

**`cc` — `tests/bff-cache.test.ts`**(내부 캐시 모듈 단위 + 상한 배선 — C-27 · 판정 R-14 · id 4 · 계획 수 4 · 이 파일은 조각 ④에서 처음 생긴다)

| id | 사례 | 단언 |
|---|---|---|
| cc-1 | 상한에서 유효 항목뿐(조각 ④) | `createBoundedCache(3)`에 만료 전 항목 셋을 넣고 넷째 새 키를 넣는다 → 크기 1(비운 뒤 넷째만) · 앞 셋은 미스 · 넷째는 적중 |
| cc-2 | 상한에서 만료 항목이 섞임(조각 ④) | 상한 3 · 만료 하나 + 유효 둘 → 새 키를 넣으면 만료 하나만 지워져 크기 3 · 유효 둘과 새 키 모두 적중(비우지 않는다) |
| cc-3 | 덮어쓰기 · TTL 경계 · 지우기(조각 ④) | 상한에서 **같은 키**를 다시 넣어도 크기 그대로(비우지 않는다) · `now === expiresAt − 1` 적중 · `now === expiresAt` 미스(만료 항목은 읽을 때 사라진다 — `size()`가 준다) · `delete(key)` 뒤 미스 |
| cc-4 | 배선 — gateway의 두 캐시가 그 상한을 쓴다(조각 ⑤) | `bff/constants.ts`를 대역으로 바꿔 `CACHE_MAX_ENTRIES` = 2(나머지 export는 실제 것) → gateway를 다시 적재(`setup({ create })`) → 서로 다른 세션 셋으로 프록시 한 번씩 → 첫 세션(회전 쿠키를 따라간 것)의 재요청이 호출 [check, token-refresh, token-exchange, pod] · 로그 `exchanged`(확인 캐시 · 교환 캐시 둘 다 비워졌다). 대조: 상수를 건드리지 않은 인스턴스에서 같은 순서의 재요청은 [pod]뿐 · `cache_hit` |

**새 사례 인벤토리**(id 69 · `it.each`를 편 계획 수 204 — 조각 표의 「계획 수」가 이 표의 합이다)

| 파일 | 조각 | id(행 수) | 계획 수 |
|---|---|---|---|
| `bff-gateway` | ① | gw-hs-1(1) · gw-hs-2(1) · gw-hs-3(2) · gw-env-1(2) · gw-sc-1(1) | 7 |
| `bff-gateway` | ② | gw-m-1 `[login …]`(6) · gw-m-2 `[login]`(1) · gw-m-3 `[login]`(1) · gw-or-1(1) · gw-or-3(2) · gw-sc-2(1) · gw-rj-1(1) | 13 |
| `bff-gateway` | ③ | gw-cb-1(1) · gw-cb-2(10) · gw-cb-3(2) · gw-cb-4(3) · gw-cb-5(2) · gw-cb-6(3) · gw-cb-7(4) · gw-cb-8(4) · gw-or-2(1) · gw-m-1 `[callback …]`(6) · gw-m-2 `[callback]`(1) · gw-m-3 `[callback]`(1) · gw-rj-2(1) · gw-rj-5(2) | 41 |
| `bff-gateway` | ④ | gw-ca-1(1) · gw-he-1(3) · gw-he-2(1) · gw-he-3(1) · gw-env-2(1) · gw-m-1 `[session …]`(6) · `[health …]`(6) · gw-m-2 `[session]` · `[health]`(2) · gw-m-3 `[session]` · `[health]`(2) | 23 |
| `bff-gateway` | ⑤ | gw-px-1(6) · gw-px-2(2) · gw-px-3 `[proxy]` · `[refresh]`(2) · gw-px-4(10) · gw-px-5(2) · gw-px-6(4) · gw-cs-1 `[refresh]`(1) · gw-cs-2 `[refresh]`(1) · gw-cs-3(1) · gw-m-1 `[refresh …]`(6) · gw-m-2 `[refresh]`(1) · gw-m-3 `[refresh]`(1) · gw-rj-4(2) | 39 |
| `bff-gateway` | ⑥ | gw-lo-1(12) · gw-lo-2(3) · gw-lo-3(2) · gw-cs-1 `[logout]`(1) · gw-cs-2 `[logout]`(1) · gw-px-3 `[logout]`(1) · gw-rq-1(1) · gw-m-1 `[logout …]`(6) · gw-m-2 `[logout]`(1) · gw-m-3 `[logout]`(1) · gw-rj-3(2) | 31 |
| `bff-cache` | ④ · ⑤ | cc-1(1) · cc-2(1) · cc-3(1) — ④ / cc-4(1) — ⑤ | 3 + 1 |
| `bff-source` | ① · ⑦ | sg-1–sg-4(1씩) — ① / sg-5(1) — ⑦ | 4 + 1 |
| `bff-adapter` | ⑦ | ad-1–ad-9(1씩) · ad-12(7) · ad-13(1) | 17 |
| `bff-routes` | ⑦ | rf-1(1) · rf-2(7) · rf-3(7) · rf-4(7) · rf-5(1) · rf-6(1) | 24 |

- id 수: gw 43(hs 3 · sc 2 · env 2 · m 3 · or 3 · cb 8 · px 6 · cs 3 · lo 3 · he 3 · ca 1 · rq 1 · rj 5) + cc 4 + sg 5 + ad 11 + rf 6 = **69**. 계획 수: gw 154 + cc 4 + sg 5 + ad 17 + rf 24 = **204**. 조각별: ① 11 · ② 13 · ③ 41 · ④ 26 · ⑤ 40 · ⑥ 31 · ⑦ 42.
- `apps/web/tests/config.test.ts`에는 새 사례가 없다 — pk-2 · pk-3의 기대값만 컨트롤러가 고친다(D8 ③ ④). r0가 그 파일과 어댑터 시험에 두려던 dev 초기화 가드 사례 둘은 판정 R-4로 빠졌다(T081 「web 설정 묶음」이 초기화와 함께 시험 먼저 넣는다).
- r0의 수와의 차: r0는 id 54(gw 34 · ad 10 · rf 5 · sg 4 · cfg 1)였다. r1 = − dev 초기화 사례 둘 + gw 8(하네스 자기 시험 3 · 방어선 3 · gw-sc · gw-env를 조각에 맞춰 둘로 가른 2) + cc 4 + ad 3 + rf 1 + sg 1 = 69.
- r1 → 확정의 차(부록 B): id = 69 + gw-rj-5(F-6) − ad-11(F-1) = 69 그대로. 계획 수 = 202 + gw-rj-5 1(F-6) + gw-or-3 `[요청 origin]` 1(F-18) + gw-rj-4 `[refresh]` 1(F-3) + gw-lo-1 ⑫ 1(F-15) − ad-11 3(F-1) = 203. 조각별로는 ② · ③ · ⑤ · ⑥이 하나씩 늘고 ⑦이 셋 줄었다.
- 확정 → 확정 검증의 차(부록 C): id = 69 그대로. 계획 수 = 203 + gw-rj-5 `[url 던짐]` 1(G-4) = 204 — 조각 ③만 하나 늘었다(41 · `--dir tests` 누적 82 · 95 · 136 · 162 · 202 · 233 · 275 · 판정 정규식 그대로).

### D10 공허 · 변이 검사(참조 구현 없이)

**공허**
- 조각마다 새 시험이 구현 전에 올바른 이유로 빨강인지 관찰해 기록한다(D9). cfg pk-2 · pk-3은 기대를 먼저 고쳐 빨강을 본다.
- 부재 단언은 양성 짝과 둔다: gw-m-1(부수효과 0) ↔ gw-m-2(계약 메서드로는 동작) · gw-px-1의 「교환 0 · pod 0」 ↔ G7-1(정상 갈래의 호출 순서) · gw-px-6 새 값 ↔ 유효 값 유지 · gw-lo-1 400 ↔ gw-lo-2 204 · gw-px-5 상한 초과 ↔ 정확히 상한 · ad-2 `process.env` 무시 ↔ ad-1 맥락 env 사용 · ad-7 무효 줄 0 ↔ 1 · rf-3 · sg-2 · sg-3 ↔ 심은 양성(판독식 대조 — rf-6 · sg-4) · rf-1의 「진입점 0」 ↔ rf-6(임시 트리에 심은 것을 모두 잡는다) · gw-px-4 ①의 503 ↔ 「받은 응답에 `content-type`이 없다」 선단언(판정 R-13) · gw-rj의 닫는 꼴 ↔ 서로(쿠키 없음 login · pkce 삭제 callback(맥락 없는 gw-rj-5 포함) · 두 쿠키 삭제 logout · 회전 쿠키 proxy · refresh · logout `[검사 전]`은 쿠키 없음) · gw-lo-1 ⑫ 읽기 오류 400(쿠키 0) ↔ gw-lo-2 204 · logout ③ 통과 전의 403 · 400(쿠키 0 · `x-end-session-url` 0 — gw-cs-1 · gw-cs-2 `[logout]` · gw-lo-1) ↔ ③′ 뒤 응답의 두 쿠키 삭제(G11 · gw-px-3 `[logout]` · gw-rj-3 `[본문 통과 뒤]` — 정상 · 방어선 모두 같은 `closing` 한 자리에서 · G-3) · gw-or-3 `[요청 origin]` 절대 URL 400 ↔ G2-1 같은 origin 경로 302 · cc-1 비움 ↔ cc-2 비우지 않음 · gw-hs(실패해야 하는 가짜 핸들러) ↔ 한 줄을 내는 가짜 핸들러 통과 · 「상류 0」 단언 앞에 그 사례가 실제로 핸들러를 지났음을 로그 1줄로 본다(`run`).
- 처음부터 초록인 사례(빨강을 조각에서 볼 수 없는 것 — 판정 R-11): sg-2 · sg-3(위반이 아직 없다)과 cfg pk-3 회귀. 이들의 빨강은 양성 짝(sg-4)과 변이(bm-41 · bm-43)로 본다.
- h-8은 `next start`(맥락 없음)에서만 돈다 — 설정 유효 갈래의 라우트 사슬은 ad-9 · VD-T092-3(탐침 사본)이 덮는다.

**변이**
- 아래 표의 56개다(bm-1–bm-57 — r0의 45에 r1이 bm-46–bm-55를, 확정이 bm-56 · bm-57을 더했고, bm-45는 G8-3b만 잡는 꼴로 바꿨다 · bm-42는 확정에서 지웠다(F-1 — 번호는 비워 두고 다시 쓰지 않는다)).
- 사본 `.superpowers/t092/evidence/mutants/<id>/apps/web`에서 돈다(`node_modules`는 junction으로 잇고 끝나면 junction을 먼저 걷는다 — t091 D15 꼴). 저장소 작업 트리에서 돌리지 않는다.
- 변이 전 무변이 사본에서 `vitest run --exclude "scripts/**"` 초록 1회를 확인한다(기준선 — 실패면 그 사본의 결과를 쓰지 않는다).
- 변이마다 `src/` + `--dir tests`를 돌려 FAIL ≥ 1을 확인한다. 살아남으면 사례를 시험 먼저 더하거나(새 파일에) 동등을 기록한다. 승인 시험 파일에 사례를 더해야만 잡히는 변이가 나오면 멈춘다(U-4).

| bm | 변이 | 잡을 사례(기대) |
|---|---|---|
| 1 | callback: `invalid_grant` 400을 503으로 | gw-cb-1 |
| 2 | callback: 그 밖 4xx를 400 `invalid_state`로 | gw-cb-2 |
| 3 | callback: `error` 질의를 보지 않는다 | gw-cb-3 |
| 4 | callback: `code`가 둘이면 첫 값을 쓴다 · `state`가 둘이면 첫 값을 쓴다 | gw-cb-4 · gw-cb-5 |
| 5 | callback: `refresh_token` 없는 200으로 세션을 만든다 | gw-cb-6 |
| 6 | callback: `email` · `name`을 형 확인 없이 봉인한다 | gw-cb-7 |
| 7 | callback: `aud` 배열을 문자열 비교한다 | gw-cb-8 |
| 8 | proxy: 내부 refresh `invalid_grant`에 refresh 라우트 규칙(삭제 + 401)을 쓴다 | gw-px-1 |
| 9 | proxy: 내부 refresh 실패 뒤 옛 access 없이 교환을 시도한다 · 회전 쿠키를 싣는다 | gw-px-1 |
| 10 | 메서드 판정 제거(login이 POST에도 302) | gw-m-1 |
| 11 | HEAD를 GET처럼 처리 | gw-m-1(HEAD 행 — Set-Cookie · 상류) |
| 12 | 메서드 판정을 설정 판정 뒤로 | gw-m-3 |
| 13 | callback 메서드 404에 pkce 삭제 쿠키를 싣는다 | gw-m-1(callback 행 — Set-Cookie 0) |
| 14 | authorize `scope`를 상수 대신 다른 리터럴로 · 상수에서 `tenant` 삭제 | gw-sc-2 · gw-sc-1 |
| 15 | origin을 `x-forwarded-host` · `host` 헤더에서 만든다 | gw-or-1 · gw-or-2 · G11-12 |
| 16 | 중계: `content-type` 없는 200을 중계 | gw-px-4 |
| 17 | 중계: 미디어 타입을 접두(`startsWith`)로 비교 | gw-px-4(`application/jsonx`) |
| 18 | 중계: 미디어 타입을 대소문자 구분으로 비교 | gw-px-4(`Application/JSON`) |
| 19 | 중계: 2xx `problem+json`을 중계 | gw-px-4 |
| 20 | 상류 본문 상한 제거 | gw-px-5 |
| 21 | 회전 응답 CSRF: 쿠키가 없으면 빈 값 · 생략 | gw-px-6 |
| 22 | CSRF: 대문자 허용 · 중복이면 첫 값 사용 | gw-cs-1 · gw-cs-2 |
| 23 | refresh: CSRF를 쿠키 판정보다 먼저 | gw-cs-3 |
| 24 | logout 본문을 `JSON.parse`로 판정 | gw-lo-1(중복 키 · 이스케이프 키) |
| 25 | logout 본문 상한 제거 | gw-lo-3 |
| 26 | health: `checks` 항목 꼴 검사 제거 · 미디어 타입 검사 제거 | gw-he-2 · gw-he-3 |
| 27 | 키: 대문자 거부 | gw-env-1 · gw-env-2 |
| 28 | 확인 캐시: inactive를 저장하지 않는다 | gw-ca-1 |
| 29 | 상류 Request init을 모듈 상수(동결)로 공유 | gw-rq-1 |
| 30 | 최상위 try/catch 제거 | gw-rj-1–5 |
| 31 | 어댑터: `fetch(req)`로 호출 · `body: req.body` | ad-3 |
| 32 | 어댑터: init을 모듈 상수로 공유 · 동결 | ad-4 |
| 33 | 어댑터: 대체 원천을 `process.env`로 | ad-2 |
| 34 | 어댑터: 대체 원천 인스턴스를 보관 | ad-6 |
| 35 | 어댑터: 요청마다 gateway를 새로 만든다 | ad-5 |
| 36 | 어댑터: 무효 줄을 요청마다 · 무효 줄에 값 포함 · 표식을 불리언 하나로(무효 이름 집합을 보지 않는다) | ad-7(②의 「요청 줄 1뿐」 · 바늘 · ③의 둘째 무효 줄) |
| 37 | 어댑터: `redirect` · `signal`을 넘기지 않는다 | ad-3 |
| 38 | 라우트: 한 파일에서 `HEAD` export 삭제 · `dynamic` 삭제 | rf-2 |
| 39 | 라우트 · 서버 진입점: `runtime` 선언 추가 · `app/api/` 아래 여덟 번째 라우트 파일 추가 · **`app/x/route.ts` 추가 · apps/web 루트에 `proxy.ts` 추가 · `pages/api/a.ts` 추가**(판정 R-9 · 〔B-8〕) · **`app/sitemap.ts` 추가**(F-16 · 〔VB-7〕) · **`app/icon1.tsx` 추가**(숫자 접미 — G-15 · 〔VFB-11〕) | rf-3 · rf-1 |
| 40 | 라우트: login 파일이 `callback` 키로 위임 | rf-4 |
| 41 | gateway 쪽에 `console.log` · `Date.now()` · `globalThis.fetch` · 스트림 중계 꼴 · **맨 `fetch(` · `new Date()` · `performance.now()` · `setInterval(` · `Buffer.from(`**(판정 R-14)을 하나씩 심는다 | sg-2(+ iv 불변식 — 전역 `fetch` · `console`) |
| 43 | `typecheck`에서 시험 tsc 제거 · jose 범위를 `^6.2.18`로 | pk-2 · pk-3 |
| 44 | (T089 대조) 3 s → 5 s · `redirect: 'follow'` · 확인 캐시 2 s → 3 s · 교환 TTL의 `− 30` 제거 · 삭제 쿠키의 `Max-Age` 누락 · 로그 키 추가 | G9-1 · iv ① · G5-2 · G7-3 · ck · G13-1 |
| 45 | (G8-3b 대조 — 판정 R-14 · 〔B-13 ①〕) logout `all_devices: true` 갈래와 session inactive 갈래**에서만**, 클라이언트가 보낸 `x-request-id`(또는 `traceparent` · `x-forwarded-user-sub`)의 **값**을 하류의 같은 이름 헤더에 싣는다 — 헤더 이름 집합은 그대로라 iv ④(이름 정확)는 못 잡는다 | G8-3b 두 행. **두 번 돈다**: 시험 파일을 HEAD 것(G8-3b 블록 없음 · 329)으로 둔 사본에서 **생존**하는 것과, 블록을 넣은 사본(331)에서 **사망**하는 것을 둘 다 기록한다(t086 정정 노트 14의 「탐침 변이 둘 생존」을 닫는다). r0의 꼴(클라이언트 `cookie`를 하류로 옮긴다)은 헤더 이름이 늘어 iv ④가 G11-6 · G6-1에서 이미 잡으므로 G8-3b의 날을 재지 못한다 |
| 46 | logout 본문: 판정 전에 본문 전체에서 JSON 공백을 지운다(토큰 안까지) · 본문을 `request.text()`로 읽는다(머리의 BOM이 지워진다) · 본문에 `all_devices` 키가 있으면 모든 기기로 정한다(판정 R-1 · F-17) | gw-lo-1(⑥–⑨ · ④) · gw-lo-2 ②(`false` 본문이 모든 기기 꼴이 된다). (참고 — 동등: r1의 셋째 꼴 「범위를 잡힌 낱말이 아니라 `includes('true')`로 정한다」는 문법 판정이 남아 있는 한 동등 변이다 — 문법을 통과한 본문에서 `true`라는 글자는 값 자리에만 있다(검증 B 탐침) · 동등으로 기록한다 · 〔VB-8〕) |
| 47 | 캐시 모듈: 상한 검사 제거 · 만료 쓸기 없이 바로 비움 · 같은 키 덮어쓰기에서도 비움 · TTL 경계를 `<=`로(판정 R-14) | cc-1 · cc-2 · cc-3 |
| 48 | `session.ts`: 캐시 하나를 상한 없는 `Map`으로 · 상수 대신 큰 리터럴을 공장에 넘긴다 | cc-4 |
| 49 | 방어선: 닫는 꼴을 보지 않는다(늘 쿠키 없이 503) · `rotated`를 버린다 · logout에서 `x-end-session-url`을 빼먹는다(판정 R-2) | gw-rj-2 · gw-rj-3 `[본문 통과 뒤]` · gw-rj-4 — `rotated`를 버리는 꼴은 `[proxy]` · `[refresh]` 두 행이 모두 죽인다(F-3 · 〔VB-10〕) |
| 50 | 방어선 · logout: 닫는 꼴을 ③ 통과 전 어디서든(진입 때 · ① 뒤 · ② 뒤 · ③ 읽기 중) 켠다(F-15 · 〔VB-6〕) | 진입 때 = gw-rj-3 `[검사 전]`(방어선 — `body` 꼴) / ① 뒤 = gw-cs-1 · gw-cs-2 `[logout]`(403 — `Set-Cookie` 0 · gw-cs-2는 `x-end-session-url` 0도 본다) / ② 뒤 = gw-lo-1 ①–⑪(400 — `Set-Cookie` 0 · `x-end-session-url` 0) / ③ 읽기 중 = gw-lo-1 ⑫ `[본문 읽기 오류]`(400). 정상 403 · 400도 `closing`으로 쿠키를 정하므로(응답 한 자리 — D4-6 · G-3 · 〔VFA-1〕 · 〔VFB-6〕) 이른 켜짐이 그 응답의 `Set-Cookie`로 드러난다. 살아남는 꼴이 있으면 사례를 시험 먼저 보탠다 |
| 51 | 프록시: 204 · 205 `application/json`을 본문 없이 그 상태 그대로 중계한다 | gw-px-4 ⑨ ⑩. (참고 — 동등: 「본문 금지 상태 검사만 지우는」 변이는 응답 생성이 던져 방어선이 같은 503 + 회전 쿠키를 내므로 밖에서 구별되지 않는다 — 동등으로 기록한다) |
| 52 | callback: `invalid_grant` 판정에서 상태를 보지 않는다(`error`만 본다) · `error`를 대소문자 없이 비교 · 배열의 첫 값을 본다(판정 R-14) | gw-cb-2(뒤 네 행) |
| 53 | 어댑터: `bffRoute`의 마지막 try/catch 제거 · 방어선 응답 · 로그에 오류 문구를 싣는다 · 방어선이 로그 줄을 내지 않는다 · 방어선의 `route` · `type` 리터럴 하나를 바꾼다(판정 R-14) | ad-12 · ad-13 |
| 54 | 하네스 사본: `run`의 「로그 정확히 한 줄」 단언 제거 · 거부를 삼킨다 · `Response` 확인 제거(판정 R-11) | gw-hs-3 · gw-hs-1 · gw-hs-2 |
| 55 | 맥락의 `upstream`을 종류와 ms로 따로 적는다(종류를 먼저 적고 ms를 나중에) | gw-rj-2(`expectLogForm` — `upstream`이 있는데 `upstream_ms`가 `null`) — 살아남으면 사례를 보탠다 |
| 56 | 방어선(전함수 — F-6 · 〔VA-6〕 · 〔VB-15〕): 맥락이 없으면 쿠키 없이 닫는다(callback `GET`의 pkce 삭제 누락) · `ts`를 얻다 던지면 로그 줄을 내지 않는다(r1의 꼴) | gw-rj-5 — 첫 꼴은 `[url 던짐]`이 죽인다(시계를 맥락 생성에서 읽지 않는 구현이어도 맥락 생성이 던진다 · G-4) · 둘째 꼴은 `[시계]` |
| 57 | `return_to`: 요청 origin과 같은 origin의 절대 URL을 받는다(F-18 · 〔VB-13〕) | gw-or-3 `[요청 origin]` |

### D11 로컬 실측의 꼴(절차 = §3 CP · 누가 · 어긋나면 = §3 VD 표)

**환경**

| ID | 환경 | 누가 | 쓰임 · 제약 |
|---|---|---|---|
| E1 | vitest(Node 24) | 빌더 | T089 · T092 자기 시험(합격선 2–4) |
| E2 | `next start -H 127.0.0.1 -p <port>`(Windows — 제품 그대로) | 빌더 · 컨트롤러 재관찰 | 맥락이 없어 env = `{}` — h-8 · 설정 무효 503 · logout 앞 갈래 · 메서드 404 · 프레임워크 응답 · 압축. Route Handler가 보는 `request.url`의 origin은 `http://localhost:<port>`다 — `-H 127.0.0.1`로 띄워도 같다(실측(비판 B 탐침 P5 — 측정 전용) · 판정 R-10 ③ · W-22) |
| E3 | (T092에서는 쓰지 않는다) `next dev` + dev 초기화 | — | T081 「web 설정 묶음」이 초기화를 넣을 때 잰다(판정 R-4 — t086:778의 VD-T092-2 범위는 `next start` · OpenNext preview뿐이다) |
| E4 | OpenNext build + preview(`--env preview` · 컨테이너 안 루프백) — **Linux 컨테이너 · `--network none`** | 컨트롤러 | **CP-S(대역 gateway — 구현 전)**: 빌드 · jose 번들 · 봉인 왕복 · env 원천 · origin · 본문 꼴 · 인스턴스 공유 · 끊긴 요청 · 상류 헤더 · 프레임워크 응답 / **⑨(구현 — 재확인)**: 제품 그대로 = 번들 · env 원천 · 설정 유효 갈래 중 상류가 없는 것(login 302 등) · 메서드 · 비정규 경로 · 탐침 변형 = 상류 갈래 · 본문 꼴 · 인스턴스 공유 · 동시 refresh. preview의 origin = `http://localhost:<port>`(보낸 `Host`가 `127.0.0.1:<port>`여도 핸들러에서는 `localhost` · 클라이언트 `Host`를 따른다 — CP-S S3 · U-3 (A) 기록). 로그인 흐름은 재지 않는다 |
| E5 | 순수 workerd 탐침 Worker(`<scratch>` · 같은 compat date · flags) + 루프백 가짜 상류 — `--network none` | 컨트롤러 | fetch 의미론(VD-T092-6) · 로컬 workerd가 루프백 주소를 부를 수 있는가(VD-T092-15 — CP-S S9: 부른다 · 연결 실패 0) |
| E6 | 배포된 preview · prod | — | **T092 밖**(T093 이후 — M14) |

**가짜 env**(실측 사본의 `apps/web/.dev.vars`에만 둔다 — 계약의 정본 이름 그대로(C-12 · 〔A-9〕) · `--env preview`로 띄워도 `.dev.vars.preview`가 없으면 wrangler는 이 파일을 읽는다(WR `wrangler-dist/cli.js`:72562–:72566 · CP-S S2 `pv-dv` 실측) · 컨테이너 볼륨 안 · 측정 뒤 볼륨과 함께 치운다 · 저장소에 만들지 않는다)

| 이름 | 생성 방법(값은 기록하지 않는다) |
|---|---|
| `SESSION_ENCRYPTION_KEY` | `openssl rand -hex 32` |
| `CF_ACCESS_CLIENT_ID` | `openssl rand -hex 16` 뒤에 `.access` |
| `CF_ACCESS_CLIENT_SECRET` · `WEB_BFF_CLIENT_SECRET` | `probe-` 뒤에 `uuidgen` |
| `WEB_BFF_CLIENT_ID` | `probe-web-bff`(Q7 — vars에 없으므로 여기서 준다) |
| `IDENTITY_M2M_URL` | `https://m2m.example.test` |
| `AUTHENTIK_ISSUER` | `https://auth.example.test/application/o/web-bff-test/` |

- 두 URL은 RFC 2606 이름이라 해석되지 않는다 → 제품 그대로 실행에서 상류를 부르는 갈래는 「fetch 실패 → 503」으로만 끝난다(라이브 호출이 구조적으로 0).
- **라이브 호출 0은 세 겹으로 만든다**(판정 R-6 · 〔B-5〕 — 이름 약속과 손 순서에만 기대지 않는다)
  1. **치환을 맨 앞에(CP-0)**: 사본을 만들자마자 `wrangler.jsonc`의 최상위 · `env.preview` vars 두 URL(실제 prod · dev 상류 주소 — wrangler.jsonc:26–:27 · :36–:37)을 위 RFC 2606 값으로 바꾸고, **그 뒤의 모든 사본(스파이크 사본 · 탐침 변형 · 「사본의 사본」)은 치환본에서만 만든다.** `.dev.vars`가 wrangler `vars`의 같은 이름을 덮는다는 사실(소스 판독 — WR `wrangler-dist/cli.js`:72501–:72567 · CP-S S2 실측: 설정에 `secrets` 블록이 없을 때)에만 기대지 않는다 — 치환은 심층 방어로 그대로 둔다(F-8 · 〔VB-14〕). 치환본에서는 `vitest run`을 돌리지 않는다(cfg wc-7 · wc-8이 vars 값을 고정한다 — 시험의 판정은 저장소에서만 돈다 · 예외는 ⑨ CP-2 1 · 2의 `vitest list` 등록 수 대조뿐이다: 목록 수집만 하고 시험 몸체를 돌리지 않는다 — G-5 · H-3).
  2. **망을 끊는다**: 설치(CP-1) 밖의 모든 컨테이너 단계는 `--network none`으로 돈다. 가짜 상류 · 요청 스크립트 · preview 서버가 모두 한 컨테이너 안에 있고 요청은 컨테이너 안 루프백으로 보낸다(포트를 게시하지 않는다). 예외는 Windows에서 `site`를 돌리는 한 건뿐이다(bridge + `127.0.0.1` 게시 — 그 실행에는 상류를 부르는 갈래가 없다: h-8은 맵 밖 404다).
  3. **상류를 부르기 전에 원천을 본다**: 상류를 부르는 요청을 보내기 전에 `GET /api/auth/login` 302의 `Location` origin이 `https://auth.example.test`인지 확인한다(상류 호출 없이 issuer 원천을 보여 준다 — 아니면 멈춘다 · 합격선 9 ②).
  - `--network none`에서 OpenNext preview(`wrangler dev`)가 뜨지 않거나 workerd가 루프백을 부르지 못하면(추론 — 〔B-5〕는 preview 명령에 인증 · 원격 호출이 없다고 읽었다: OCF `dist/cli/commands/preview.js`:16–:28) 사유를 적고 bridge 꼴로 돌아간다 — 그때의 보장은 1과 3이다(VD-T092-15 — CP-S S9: `--network none`에서 preview가 떴고 workerd가 루프백 가짜 상류를 불렀다 · ⑨도 이 꼴).
- 진짜 자격 · 진짜 호스트 값은 어디에도 넣지 않는다. 컨테이너에는 저장소의 비밀 · 자격 파일을 붙이지 않는다(CP-0).

**탐침 변형**(사본 한정 · 측정 전용 — 제품 코드 0 · 커밋 0 · 빌더에게 주지 않는다)
- 어댑터 두 곳만 바꾼다: ① `pickEnv()`가 위 가짜 env를 돌려준다(맥락 없이도 — E2에서도 설정 유효) ② `upstreamFetch`가 URL의 origin을 루프백 http 가짜 상류로 사상한다(`https://m2m.example.test` → `http://127.0.0.1:<p1>` · `https://auth.example.test` → `http://127.0.0.1:<p2>`) — 호출 꼴 `fetch(url, init)`은 그대로다.
- **가짜 상류**(컨트롤러가 `<scratch>`에 쓰는 Node http 서버 둘): 토큰 엔드포인트(`grant_type`별 응답 — 토큰 값은 실행 중 생성 · ID 토큰은 서명 자리가 무작위인 세 조각) · revoke 200 · `/session/check`(active 전환 가능) · `/tenants/me` · `/sessions/revoke` 202 · `/health` · 갈래 전환(302 · 500 · 지연 · 본문 정지). **기록하는 것은 메서드 · 경로 · 헤더 이름 · `content-length` · `transfer-encoding` 유무 · 본문 바이트 수 · 호출 순서뿐이다**(헤더 값 · 본문 · 질의 값 0).
- **적대 클라이언트 헤더와 표식**(판정 R-8 — CP-S · CP-4의 **모든** 요청에 싣는다 · 실제 CP-S는 아래 15개 가운데 7개만 실었다 — 나머지 8개는 ⑨ CP-4가 처음 잰다: §3 「CP-S 결과」의 못 잰 것 · G-8): 요청 스크립트는 실행 중에 만든 표식 값을 `cookie`(계약 쿠키 옆에 덧붙인 가짜 쿠키) · `authorization` · `cf-access-client-id` · `cf-access-client-secret` · `cf-access-jwt-assertion` · `cf-access-token` · `x-forwarded-user-sub` · `traceparent` · `tracestate` · `x-request-id` · `x-csrf-token`(GET 요청에) · `x-forwarded-host` · `forwarded` · `origin` · `referer`에 싣는다. 가짜 상류는 받은 요청의 헤더 값 · URL · 본문에 그 표식이 **있는지만**(불리언) 적고, 받은 헤더 이름 집합을 적는다. 판정은 VD-T092-13이다.

**E2 손 요청**(빌더 · 제품 그대로 — 합격선 8 · 기록 = 상태 · 헤더 이름 집합(C-18 제외 뒤) · Set-Cookie 줄 수)

| 요청 | 기대 상태 | 기대 |
|---|---|---|
| `GET /api/proxy/not-a-pod/x` | 404 | B + `content-type`(problem) · Set-Cookie 0(h-8과 같은 응답) |
| `GET /api/proxy/identity-admin/tenants/me` · `GET /api/session` · `GET /api/health` · `GET /api/auth/login` · `POST /api/auth/refresh` | 503 | 설정 무효 — B + `content-type` · Set-Cookie 0 |
| `GET /api/auth/callback?code=x&state=y` | 503 | + Set-Cookie 1줄(pkce 삭제) |
| `POST /api/auth/logout`(쿠키 없음) | 401 | Set-Cookie 0 · `x-end-session-url` 0(종료 설정 무효) |
| `POST /api/auth/logout`(가짜 세션 · CSRF 쿠키 + 다른 `x-csrf-token`) | 403 | Set-Cookie 0 |
| `POST /api/auth/logout`(가짜 세션 · CSRF 쿠키 + 맞는 헤더) | 503 | Set-Cookie 2줄(삭제 둘) |
| `HEAD /api/auth/login` · `OPTIONS /api/session` · `PUT /api/health` · `DELETE /api/auth/logout` | 404 | B(HEAD는 본문 0) · Set-Cookie 0 |
| `PROPFIND /api/session` · `TRACE /api/session` · `GET /api/session/` · `GET /api//session` · `GET /api/nope` · `GET /api/proxy/identity-admin` | 기록 | 프레임워크 응답 — 미리 적는 기대(`next start` 값 — 실측(비판 B 탐침 P5 — 측정 전용) · CP-S S7과 같다 · 상태는 런타임마다 다르다: F-10): PROPFIND 400 · TRACE 500(`text/plain` · 서버 로그에 한 줄 — preview는 400) · 끝 슬래시 · 겹친 슬래시 308(같은 origin 상대 `Location`) · 그 밖 404 페이지. 상태 · `location` 꼴(상대 · 절대) · `refresh` 헤더 유무 · B 헤더 유무 · `Set-Cookie` 수만 적는다. `Set-Cookie` ≥ 1이면 멈춘다(합격선 9 ⑧). 요청 줄이 absolute-form인 한 건(raw 소켓)은 컨트롤러가 CP-S · CP-3에서 본다 |
| 서버 stdout | — | 핸들러가 답한 요청마다 JSON 한 줄(키 9) + `bff_config_invalid` 줄이 처음 한 번 — 줄 수만 적는다 |

- 요청 스크립트는 `<scratch>`에 두고 `redirect: 'manual'`로 보낸다. 가짜 쿠키 값은 실행 중에 만든다. 출력은 상태 · 헤더 이름 · 수뿐이다(값 0).

### D12 CI · run-all(T093과의 경계)

- **CI는 T093 소유를 유지한다**: ci.yml에 apps/web job이 없다(vitest job은 events-test 하나 — 〔브리프 §4-2〕). T092의 회귀는 T093 전까지 run-all과 로컬이 잡는다. ⓪ push 뒤 lint · test · events-test 세 job이 새 lock으로 frozen 설치를 다시 돈다(D3 끝 확인).
- **run-all 슬롯**(C-11) — `tests/run-all.ps1`:113–:125 `1b2a8. web-scaffold`
  - 명령 한 곳(:120)을 `pnpm --filter @jt/web --fail-if-no-match exec vitest run --exclude "scripts/**"`로 바꾸고 머리 주석(:113–:116)을 §4-2 초안대로 고친다. SKIP · FAIL · PASS 판정식은 그대로다(`apps/web/node_modules/next` 부재 SKIP · pnpm 부재 FAIL 줄 · exit 0 + `Tests  N passed (N)`).
  - 범위 = `tests/`(T091 · T092 자기 시험) + `src/`(T089 gateway · 오라클). `scripts/bundle-budget.test.mjs`는 T093까지 빨강이라 뺀다 — T093이 전체 `test`로 넓힌다.
  - 바꾸는 때 = 조각 ⑥ 뒤(gateway 331이 초록이 된 뒤) · 커밋은 ③.
  - 손 확인 세 상태(합격선 11): 설치됨 → PASS · pnpm 없음 → FAIL 줄 · next 없는 사본 → SKIP.
- 형 검사 · 빌드 · e2e는 run-all에 넣지 않는다(무겁고 산출물을 쓴다 — T093 CI 몫 · t091 D16 그대로). `typecheck` 스크립트가 시험까지 보게 됐으므로 T093 web job은 그 스크립트를 그대로 부르면 된다(§5-2).

### D13 빌더 · 리뷰 · 커밋 · tick

**순서**

| 단계 | 담당 | 내용 | 확인 |
|---|---|---|---|
| CP-S 스파이크 | 컨트롤러 | **설계 확정 전**(r1 · 검증과 나란히 — 2026-12-01 마쳤다): §3 CP-S — 저장소 밖 사본 · 대역 gateway · 측정 전용 · 커밋 0 · 빌더에게 주지 않는다(판정 R-5) | 결과 = §3 「CP-S 결과」 — 멈춤 해당 1(S3 `Host`)은 사용자 결정 U-3 (A)로 기록이 됐고, 설계에 반영할 사실은 판정 F-1 · F-10 · F-12 · F-14 · F-19로 반영했다(부록 B) |
| 확정 보고 | 컨트롤러 → 사용자 | §0-5 표를 그대로 보이고 이견이 있는 항목만 받는다(판정 R-3) | 이견 처리 뒤 커밋 ① |
| 커밋 ① | 컨트롤러 | 설계 확정본 → `specs/003-platform-foundation/design/t092-design.md` · build-notes 「## T092」 머리 · `.claude/settings.json` deny 두 줄 · `tests/agents/codex-parity.tests.ps1` 기대 deny 29 → 31 + 주석 한 줄(`claude-1`이 deny 수를 고정한다 — T076 선례 27 → 29 · 고치기 전 빨강 `11 passed, 1 failed` 관찰 · 고침 검증 처리) | run-all 3번(설정 파싱) · codex-parity `12 passed, 0 failed` |
| ⓪ | 컨트롤러 | D3 → 커밋 ② | 합격선 1 |
| Ⓟ 사전 지정 diff | 컨트롤러 | D8 ① ② ④ 적용 → 빨강 관찰(`gateway.test.ts` 331 가운데 325 failed · 6 passed · 전체 tsc 1줄 · pk-2 빨강 → `scripts.typecheck` 한 줄로 초록) → 승인 시험 두 파일의 패치 · sha256 기록 | `git diff --numstat` = `54 0` · `1 1` + sha256(C-22) |
| Ⓒ 계약 선적용 | 컨트롤러 | §4-2의 계약 · 규칙 문장을 작업 트리에만 적는다(커밋은 ③ · 날짜는 계약 문장에만 — 규칙 영어 문장은 「(T092)」 꼴) → 세 파일의 사본 · sha256을 `.superpowers/t092/evidence/contract-first/`에 둔다(〔B-16〕 — 「계약 먼저」의 기준선 · 별도 커밋은 두지 않는다: C-24) | 이 단계 전후 `git status --short` 차이 = `contracts/bff-api.md` · `.claude/rules/web.md` · `contracts/hostnames-and-access.md` |
| ①–⑦ | **web-builder(opus) 하나** | D9 조각 | 조각마다 빨강 → 초록 · 판정 정규식의 통과 수 · 누적 수(D9 표) |
| ⑦ 뒤 | 컨트롤러 | N · M 고정(합격선 3 · 4): `vitest list --staticParse=false --dir tests`의 등록 수 · D9 id 69개가 등록 이름(` > ` 뒤 사례 이름)의 머리에 모두 있는지 · T089 파일 등록 331(G8-3b 두 이름) → build-notes에 적는다 | 계획 값(275 · 628)과 다르면 차이를 id · 행 단위로 |
| ⑧ | 빌더 | 합격선 5–8 | 서버 수명 절차 · TE env · `NODE_ENV` 없음 |
| ⑨ | 컨트롤러 | §3 CP-0–CP-5 · CP-7 — 구현을 끼운 재확인 | 합격선 9(멈춤 조건 ①–⑫) |
| ⑩ | 빌더(사본) | D10 | 변이 보고 |
| 리뷰 | 렌즈 A · B · C | 아래 | approve(HIGH 0) |
| ⑪ | 컨트롤러 | §4-1 문서 · `next.config.ts` 주석 둘 · KR pending · 슬롯 · VD 결과 문장(`<결과 한 줄>` 자리) · build-notes · 학습 로그 `content/tmp/003-t092/<날짜>.md` | 합격선 10–13 |
| 커밋 ③ · tick | 컨트롤러 | 아래 | run-all 1회 뒤 |

**빌더 지시문 절**(전체 파일 0 — rules/specs.md)
- tasks.md:247(T092 줄) + Q1의 범위 문장(「Workers Secrets 투입은 T092 밖」) · spec FR-023 · FR-027(:263 · :270) · US5 AC3(:125)
- 계약 bff-api.md :1–:99 · :117–:136(〔A-11 ④〕 — :94 `run_worker_first` · :97–:99 쿠키를 다루는 자리까지 넣는다 · :100 이미지 로더 · :102–:115 VD-2 · VD-3은 뺀다) · 규칙 web.md 전체 — 둘 다 **「계약 선적용」을 마친 작업 트리 판**(줄 번호는 HEAD 기준이다 — 선적용이 :80 뒤에 불릿 한 줄을 더하므로 그 판에서 같은 절 경계로 다시 센다)
- 시험 정본: `apps/web/src/lib/gateway.test.ts` · `src/lib/__tests__/**`(읽기만 — 수정 0) · `apps/web/tests/root-route.test.ts`(rt-4 — 원문 판독 선례) · `apps/web/tests/boundary.test.ts`:1–:75(스캐너 규칙)
- 이 설계 §0-3(C) · §1-1 합격선 2–8 · §2 D1 · D2 · D4–D7 · D9 · D10 · D11의 E2 표
- **넣지 않는 것**: `.superpowers/t086/evidence/` · `.superpowers/t090/evidence/` · `.superpowers/t091/evidence/` · `<scratch>/t092/**`의 탐침 원천(조사 · 반박 검증 · 비판 A · B의 탐침 · **CP-S 스파이크의 대역 gateway · 어댑터 · 라우트 원천**) · 조사 R1–R3 · 반박 검증 원문 · 비판 원문 · §3 CP-S · CP(컨트롤러 몫) · D11의 탐침 변형 · 가짜 상류
- 빌더 규칙
  - 커밋 0 · 설치 0 · 의존 변경 0(`package.json`은 건드리지 않는다 — `scripts.typecheck`는 컨트롤러가 이미 고쳤다) · 루트 파일 0 · `wrangler.jsonc` 0 · `next.config.ts` 0 · `apps/web/tests/config.test.ts`를 비롯한 기존 시험 파일 0 · 표시 코드 0. 만드는 것은 새 파일뿐이다(D1).
  - **승인 시험 파일 수정 0**(`src/lib/gateway.test.ts` · `src/lib/__tests__/**` · `scripts/bundle-budget.test.mjs` · `e2e/**`). 시험이 틀렸다고 판단되면 고치지 말고 멈춰 보고한다.
  - 새 gateway 수준 사례는 `tests/bff-gateway.test.ts`에만 쓴다(캐시 모듈 사례는 `tests/bff-cache.test.ts`). 사례 이름은 D9의 이름 규칙(「`<id>` + 공백」 · `[<행 이름>]`)을 지킨다 — 조각 판정 정규식이 그 규칙에 기댄다. 가짜 비밀은 실행 중 생성 · 비밀 꼴 리터럴 0 · 단언은 값을 출력하지 않는다(바늘 단언은 불리언 꼴).
  - 조각 끝마다 D9의 판정 정규식 실행 결과(통과 수)와 누적 수를 보고한다. 행을 더하거나 줄였으면 id · 행 단위로 적는다.
  - 계약과 시험이 말하지 않는 갈래를 만나면 구현으로 정하지 말고 멈춰 보고한다(계약 먼저 — 규칙:10).
  - gateway 쪽은 C-16 원문 규율을 지킨다(정규식은 `const NAME = /…/` 꼴로만 · 금지 토큰은 주석에도 쓰지 않는다).
  - 모든 Next CLI 실행(`run build` · `run typecheck` 안의 `next typegen` · `next start`)에 TE env 다섯을 둔다. Next · vitest를 돌리기 전에 셸에 `NODE_ENV`가 없는지 본다(있으면 이름만 내고 멈춘다 — 판정 R-14). **OpenNext · wrangler는 실행하지 않는다**(작업 트리에 `.open-next/`가 생기면 안 된다). `.dev.vars*` · `.env*` 파일을 만들지 않는다.
  - `next dev`는 돌리지 않는다 — T092의 합격선에 없고, 띄워도 맥락이 없어 `next start`와 같은 404 · 503만 답한다(dev 초기화는 T081 「web 설정 묶음」 — 판정 R-4).
  - 공개 호스트 · 인증 명령 0. 합격선 7은 서버 수명 절차대로(포트 거부 확인 → 자식 PID → 준비 대기 → `site` → 끝냄 → 포트 거부 재확인).
  - 정규식 · 역슬래시가 든 파일은 Edit/Write로만 쓰고, 쓴 뒤 시험 실행으로 확인한다. 시험 소스에 U+ 범위 글자가 필요하면 `String.fromCharCode`로 만든다.

**리뷰 렌즈 셋**
- **A 정합**: 계약 · 규칙(선적용 문장 포함) · 문면 ↔ 구현 · D4-9 판정 순서 ↔ 계약 :49–:53 · Q5 a–j · C-19 k–v와 r1 · 확정 · 확정 검증이 더한 문장(§0-5 #1–#26 · #34–#37)과 사용자 결정 U-3의 문장 ↔ 사례 ↔ 구현 세 곳 일치 · §0-5에서 받은 이견의 반영 · logout 본문 문법 = 결정 문서의 정규식 글자 그대로 · 닫는 꼴(`closing`을 켜는 두 자리 · callback · logout의 쿠키 삭제가 정상 · 방어선 모두 `respond`의 `closing` 한 자리에서만 나오는지 — 따로 싣는 자리 0 · G-3) · §0-4 W · 〔92-n〕 · scope 상수 한 곳(`bff/constants.ts`) · 라우트 일곱 = 계약 :47 글자 그대로 · VD 결과 문장.
- **B 보안 · 런타임 · 공급망**: lock 관문(⓪-4) · 쿠키 속성 · 삭제 꼴 · CSRF · `return_to` · 프록시 정적 맵 · 하류 헤더 한 곳(`upstream.ts`) · 클라이언트 헤더 비전달 · 요청 origin · 로그 9키 · 설정 무효 줄(이름만) · 비밀이 클로저 밖으로 나가는 길(오류 · 로그 · problem) · 봉인 사전 검사 · 본문 상한 둘 · logout 본문을 바이트로 읽는지(`text()` · UTF-8 디코더 0) · 어댑터 fetch 꼴 · init 새 객체 · 캐시에 데이터만 · 캐시 상한 배선 · 스트림 중계 0 · 방어선이 상류를 부르지 않고 값(오류 문구)을 싣지 않는지 · 방어선의 전함수 꼴(맥락 없음 · 시계 실패에도 닫는 꼴과 로그 한 줄 — F-6) · logout 본문 읽기 오류가 400으로 닫히는지(F-15) · 어댑터에 `waitUntil` 등록이 없는지(OpenNext 래퍼가 맡는다 — C-25 · F-1) · 어댑터 마지막 방어선(오류 객체 · 요청 헤더 · env를 읽지 않는다) · 서버 진입점 여덟뿐 · `next.config.ts`에 dev 초기화가 들지 않았는지 · `.dev.vars*` · `.env*` 0 · TE env · `NODE_ENV` 없음 · 실측 기록 위생(값 0) · 가짜 env · 가짜 상류 · 스파이크 원천이 저장소에 남지 않았는지.
- **C 하네스 · 변이**: 조각별 빨강 증거 · 조각별 판정 정규식의 통과 수와 누적 수(D9 표) · N · M 고정과 id 69개 기계 확인 · 하네스 사본 전체 ↔ 원본의 같은 이름 대조(`run`의 세 불변식 · `installFileInvariants` · `track` · 옮긴 도우미 전부 — F-7)와 자기 시험 gw-hs · 빌더 지시문에 실린 초안 코드(D4-1 · D5 · 라우트 파일 꼴)가 원문 가드(sg · rf-3)를 통과하는지(F-13) · `apps/web/open-next.config.ts`에 `cloudflare.dangerousDisableConfigValidation`이 없고 래퍼 키를 덮지 않았는지(원문 — 래퍼 강제가 풀리는 길 · 시험은 더하지 않는다 · G-9) · 승인 시험 불변(C-22 — `54 0` · `1 1` · 패치 sha256 · 추가 블록 ↔ D8 ② 전문) · 변이 45가 G8-3b 없이 생존하고 있으면 사망하는지 · 변이 표(무변이 기준선 · 생존 · 동등 기록) · 공허 짝 · run-all 슬롯 세 상태 · `typecheck` 사슬 · frozen · events · 런처 끝 줄 · 서버 수명 절차 · CP-S · CP 기록 · 「계약 먼저」 기준선(Ⓒ 사본 ↔ 작업 트리).

**커밋**(순서 고정 — C-24)
1. `docs(003-platform-foundation): T092 설계 확정 — BFF 라우트 7 · gateway · 어댑터 · 사용자 결정 Q1–Q8 · 에이전트 .dev.vars · .env 읽기 차단`
2. `chore(003-platform-foundation): T092 ⓪ 기반 — apps/web 의존 jose 6.2.18(정확 판 · lock +8 −0 · 새 이름 1) · pk-3 기대(tick 없음)`
3. `feat(003-platform-foundation): T092 — BFF Route Handler 7 · gateway(PKCE · JWE 쿠키 · 폐기 확인 2 s · RFC 8693 교환 캐시 · 프록시 정적 맵 · 3 s · RFC 9457 · 로그 9키) · 어댑터 · 시험 형 검사 관문 · 계약 보정 a–v → T089 gateway.test.ts 331 passed(T092 몫 325) · vitest run src/ 353 · T087 로컬 h-8 PASS · tick 91/119`
   - 함께 드는 것: D8 사전 지정 diff · §4-1 문서 · 계약 · 규칙 보정 · run-all 슬롯 · build-notes · 학습 로그.

push는 run-all 뒤 사용자 확인으로 한다. 커밋은 이 셋 그대로다 — 「계약 선적용」을 빌더 조각 앞의 별도 커밋으로 떼자는 제안(〔A-11 ⑤〕)은 받지 않았다(판정 R-14 · C-24: 과제당 커밋 하나 관례 — 「계약 먼저」는 작업 순서 · build-notes 기록 · Ⓒ 사본의 sha256으로 남긴다).

**tick 조건**
- §1-1 합격선 1–13
- 컨트롤러가 빨강 · 초록을 한 번 더 관찰한다. 명령과 끝 줄을 build-notes에 그대로 적는다(컨테이너 · wrangler 출력은 수 · 이름만).
- 리뷰 A · B · C approve(HIGH 0)와 고침 반영
- 변이 보고 · VD 결과 · 〔92-n〕 기록
- 표와 다른 FAIL이나 새 편차가 있으면 tick 0 → 사용자 결정(t091 D17)

### D14 기존 시험 · 계약이 고정한 표면 대조(새로 닫은 것이 T089 사례와 부딪치지 않는가)

| 닫음 | 관련 T089 사례 | 판정 |
|---|---|---|
| k 메서드 404가 맨 앞 | 비프록시 핸들러는 계약 메서드로만 불린다(`get` · `post` — 시험:257–:272) · 다른 메서드는 프록시 G10-3뿐(:1797–:1814) | 충돌 0 |
| l logout 본문 문법(판정 R-1 — 새 문법으로 다시 대조) | 시험이 logout에 보내는 본문 전부: 없음(`null`) · `{}` · `{"all_devices":false}`(DEVICE_BODIES :1923–:1927) · `{"all_devices":true}`(`ALL_DEVICES` :1928 · G8-3b) · G11-3의 `[]`(:1991) · G11-4 `BAD_BODIES` 11(:1997–:2009) · G16-5의 `{}`(:2857) | 충돌 0 — 문법 정규식을 이 본문들에 걸었다(이 판 계산 — `.superpowers/t092/evidence/r1/slice-regex-counts.txt`): 받는 넷은 같은 범위로 받고(없음 · `{}` · `false` = 이 기기 · `true` = 모든 기기), `[]`와 `BAD_BODIES` 11(`all_devices=true` · 공백 셋 · `[]` · `null` · `true` · `"x"` · 값이 문자열 · 수 · `null` · 모르는 키 둘)은 모두 400이다 |
| m CSRF 꼴 | G11-1 다섯 변형(:1943–:1950) — 대문자 · 중복 사례 없음 | 충돌 0 |
| n 회전 CSRF | 회전을 보는 사례는 모두 유효 CSRF 쿠키를 싣는다(`cookieOf` — :309) · `expectRotated`는 같은 값을 본다(:576) | 충돌 0 |
| o 본문 상한 | 가짜 상류 본문은 모두 수백 바이트 | 충돌 0 |
| p 미디어 타입 | G10-6(`application/json; charset=utf-8` 중계 · `content-type` 원문 — :1843–:1848 · :1859) · G10-7(:1866–:1875) | 충돌 0(같은 결과) |
| q health | G15-1의 `fail` 항목 · 이름 꼴 밖 항목(:2660–:2665 · :2677) · G15-3 일곱(:2696–:2704 — `text/html` 200 포함) | 충돌 0 |
| r callback | `codeTokens`는 늘 `refresh_token`을 싣는다(:400–:411) · G3-2b는 `email` · `name` 부재(:886–:904) · `aud`는 문자열(:382) | 충돌 0 |
| s inactive 캐시 | G6 · G11-7 · G8-3b는 사례마다 새 인스턴스 · G11-13(:2210–:2233)은 로그아웃이 확인 항목을 비운 뒤 다시 묻는 것을 본다(D4-8 「캐시 비움」의 logout 몫) — inactive 저장 뒤의 프록시 요청은 확인 수를 단언하지 않는다 | 충돌 0 |
| p′ 204 · 205는 그 밖(판정 R-2) | G10-7의 204 행은 `content-type` 없는 `empty(204)`다(:1868 → 503 · 회전 쿠키) · `application/json`을 단 204 · 205 사례는 없다 | 충돌 0(같은 갈래) |
| t 최종 방어선(닫는 꼴 — 판정 R-2) | G17 · G13-9는 호출기의 실패 값 갈래다(방어선에 닿지 않는다) · 방어선이 내는 꼴은 hd가 그 라우트에 허용하는 것뿐이다(`callback-error` = callback만 · `logout-deleted` = logout만 · `rotated` = refresh · proxy만 — hd:80–:99) · 응답 한 자리(G-3)는 정상 응답의 `Set-Cookie` 줄 집합 · 순서를 바꾸지 않는다(원천만 `closing`) | 충돌 0 |
| 캐시 상한 10,000(C-27) | T089 사례는 인스턴스마다 세션이 한둘이다(상한에 닿지 않는다) | 충돌 0 |
| 어댑터 동작(C-26 · C-28 — C-25는 어댑터에 두지 않는다) | T089는 `createGateway`를 직접 부른다 — 어댑터를 지나지 않는다(시험:193–:211) | 충돌 0 |
| u 키 대소문자 | G16-1의 키 사례 넷(:2721–:2724)은 길이 · 16진 밖 글자 · 부재 | 충돌 0 |
| a · b · c | 사례 0(〔브리프 §2-5 A · C〕) · G17 `proxy-refresh`(깨진 200 → 503 · `body` 꼴 — :2922–:2926)는 c와 같은 결과 | 충돌 0 |
| `AUTHORIZE_SCOPE` export | G0-1은 다섯 함수의 존재만 본다(:617–:619) · G1-1은 포함 관계(:652) | 충돌 0 |

- 확인 방법: 시험 원문 대조(초안 r0 · 비판 A가 k · m · n · p · q · r · s · u를 다시 대조해 같은 결론 — l 행은 이 판이 새 문법으로 다시 계산했다). 조각 ⑥ 끝의 `gateway.test.ts` 331 passed가 최종 판정이다 — 부딪치면 닫음을 고치고(시험은 그대로) 계약 문장을 함께 고친다.

## 3. VD(검증 후 결정 — T092 실측)

**컨트롤러 측정 절차 CP**(합격선 9 — t091 CP의 꼴 그대로 · 빌더는 돌리지 않는다 · 모든 단계에 TE env + `CI=1` · `NODE_ENV` 없음 · 인증이 필요한 wrangler 명령 · `--remote` 0)

**두 번 잰다**(판정 R-5 · C-20)
- **CP-S 스파이크** — 설계 확정 **전**(r1 · 검증과 나란히 — 2026-12-01 마쳤다). 대역 gateway + D5의 어댑터 · 라우트 꼴로 OpenNext · workerd의 멈춤 조건을 먼저 쟀다. 결과는 아래 절차의 결과 표와 「CP-S 결과(2026-12-01)」(증거 번호 S1–S15 ↔ 절차 번호 S-1–S-11 대응표 포함)다.
- **⑨ = CP-2–CP-5**(+ 함께 쓰는 CP-0 · CP-1 · CP-7 — 합격선 9의 「CP-0–CP-5 · CP-7」) — 구현 뒤. 실제 구현을 끼운 **재확인**이고, 구현이 있어야 뜻이 있는 것(전체 흐름 · 헤더 이름 집합 · 실패 갈래 · 동시 refresh · 크기)을 처음 잰다.
- CP-0 · CP-1 · CP-7은 둘이 함께 쓴다. 번호는 r0의 것을 지킨다 — 여섯째 번호는 `next dev` 초기화 측정이었고 판정 R-4로 빠져 비어 있다(T081 「web 설정 묶음」이 초기화와 함께 잰다).

- **CP-0 사본 · 전제 · 치환**: 이미지 = t091 CP-0과 같은 Linux x86_64 `node:24` 고정 digest(build-notes 「T091」 기록). 저장소는 읽기 전용으로만 붙이고 비밀 · 자격 파일은 붙이지 않는다. 컨테이너 안 사본 `/w`에는 `git ls-files -z --cached --others --exclude-standard` 목록의 파일만 작업 트리 내용으로 복사한다(커밋 전 T092 파일은 들고, gitignore된 `.env*` · `.dev.vars*` · `node_modules` · `.next` · `.superpowers`는 들지 않는다). 사본과 저장소(루트 · `apps/web`)에서 `.env` · `.env.*`(`.env.example` 밖) · `.dev.vars*` 이름 0을 확인한다(이름만 · 있으면 멈춤 — t091 C-24). 이 `.env*` 0 확인은 「가짜 env 파일을 뺀 실행」(S-3 · CP-3 1)의 판정도 떠받친다 — `.dev.vars*`가 없으면 wrangler가 `.env` · `.env.local` · `.env.<env>` · `.env.<env>.local`을 읽으므로(WR `cli.js`:72397 · 기본 켜짐 :10069) 그 실행에서 기대한 무효 이름 집합은 `.env*` 0일 때만 성립한다(F-8 · 〔VB-14〕). 셸에 `NODE_ENV`가 없음을 확인한다.
  - **치환(판정 R-6 — 사본을 만든 직후 · 다른 어떤 단계보다 먼저)**: `/w/apps/web/wrangler.jsonc`의 최상위 · `env.preview` vars 두 URL을 RFC 2606 값(`https://m2m.example.test` · `https://auth.example.test/application/o/web-bff-test/`)으로 바꾸고, 바꾼 파일에 실제 호스트 이름이 남지 않았는지 본다(이름 수만 — 0이어야 한다). **그 뒤의 모든 사본(스파이크 사본 `/s` · 탐침 변형 · 「사본의 사본」)은 이 치환본에서만 만든다.** 치환본에서는 `vitest run`을 돌리지 않는다(cfg wc-7 · wc-8이 vars 값을 고정한다 — 시험의 판정은 저장소에서만 돈다 · 예외는 ⑨ CP-2 1 · 2의 `vitest list` 등록 수 대조뿐이다: 목록 수집만 하고 시험 몸체를 돌리지 않는다 — G-5 · H-3).
- **CP-1 설치**(bridge — 레지스트리만 · **망을 쓰는 유일한 컨테이너 단계**): corepack으로 pnpm 10.34.9 → `pnpm install --frozen-lockfile --ignore-scripts` exit 0 · lock 변화 0 · `apps/web/node_modules/jose` 판 6.2.18. store · node_modules는 이름 붙은 볼륨에 둔다.
  - 스파이크 사본 `/s`는 jose가 아직 저장소 매니페스트에 없을 때(⓪ 전) 만든다 — `apps/web/package.json` · `pnpm-lock.yaml`을 사전 해석 증거(`.superpowers/t092/evidence/preresolve/expected-web-package.json` · `expected-pnpm-lock.yaml` — sha256 대조)로 바꾼 뒤 frozen 설치한다(⓪이 만들 바이트와 같다).
- **CP-S 스파이크**(설계 확정 전 · 컨트롤러 · 사본 한정 · 측정 전용 · 커밋 0 — 판정 R-5)
  - **무엇으로**: 치환본에서 만든 사본 `/s`에 컨트롤러가 `<scratch>/t092/spike/`에서 쓴 파일을 얹는다.
    - ① **대역 gateway**(`src/lib/gateway.ts`) — 공개 표면만 같다(`createGateway` → 핸들러 일곱 · `validateEnv`). 속은 측정용이다: 생성 횟수를 세고, jose로 봉인 → 복호 왕복을 하고, 주입 fetch로 가짜 상류에 GET · POST를 보내고, 본 것을 불리언 · 수 · 이름만 담은 JSON으로 답한다(값 0).
    - ② **D5의 어댑터 꼴 그대로**(`runtime` · `pickEnv` · `upstreamFetch` · `keepAlive` · `failClosed` · `bffRoute` — 판정 R-4 · R-7 · R-14를 반영한 r1 꼴. `keepAlive`는 확정에서 지웠다 — F-1 · 대조 변형 `nowu`가 그것을 뺀 꼴이다) + D11의 탐침 변형 둘째(상류 origin을 루프백 가짜 상류로 사상).
    - ③ **D5의 라우트 파일 일곱 그대로**.
    - 이 원천은 구현 참조가 아니다 — 빌더에게 주지 않고, 저장소에 두지 않고, 결과 · 로그만 인용한다(D13 「넣지 않는 것」).
  - **왜 대역으로 충분한가**: 멈춤 조건들은 gateway의 판정 논리가 아니라 어댑터 · 프레임워크 · 런타임의 사실이다(본문 길이 · origin · 인스턴스 공유 · 번들 · 봉인 프리미티브 — 〔B-10〕). 대역이 닫지 못하는 것은 ⑨가 실제 구현으로 다시 본다(아래 「CP-S ↔ ⑨」 표 · 위험 R-31).
  - **절차**(CP-0 · CP-1 뒤 · 설치 밖은 `--network none` · 요청은 컨테이너 안 루프백 · 모든 요청에 D11의 적대 헤더 · 표식 — 실제로는 15개 가운데 7개를 실었다: 아래 「CP-S 결과」의 못 잰 것 · G-8)
    1. **S-1 빌드**: `pnpm --filter @jt/web run build`(경로 표 `/api/*` 일곱 ƒ) → `pnpm --filter @jt/web exec opennextjs-cloudflare build` exit 0 → 번들 판독(CP-2 4와 같은 넷).
    2. **S-2 망 조건**(VD-T092-15): `--network none`에서 `opennextjs-cloudflare preview --env preview`가 뜨는가 · workerd가 `global_fetch_strictly_public` 아래에서 컨테이너 안 루프백 가짜 상류를 부를 수 있는가. 안 되면 사유를 적고 그 단계만 bridge 꼴로 잇는다(가짜 상류의 주소 꼴도 여기서 정한다 — CP-4가 그대로 쓴다).
    3. **S-3 env 원천**(VD-T092-2): 가짜 env 파일 `apps/web/.dev.vars`를 두고 preview → 대역 응답의 「일곱 이름이 문자열로 보이는가」(불리언 일곱) · 파일을 뺀 실행 → 무효 줄의 이름 집합 · `.dev.vars.preview`를 함께 두면 `.dev.vars`가 가려지는가(기록) · 같은 사본의 `next start` → 맥락이 던져 `{}`(불리언 일곱이 모두 거짓) · `next build` · `next start`에서 workerd 프로세스 수 0.
    4. **S-4 봉인 왕복**(VD-T089-5): 대역 login이 봉인한 값을 대역 session이 복호해 「같다」를 답한다 — preview(workerd)와 `next start`.
    5. **S-5 origin**(VD-T092-5): `Host` · `X-Forwarded-Host` · `X-Forwarded-Proto` · `Forwarded`를 하나씩 바꿔 대역이 본 `request.url`의 origin(origin의 프로토콜 · 호스트 · 포트를 적는다 — 값은 RFC 2606 이름 · 루프백뿐 · G-6) — preview와 `next start`. 판정(미리 가름 — 사용자 결정 U-3 (A) · F-11): `Host`(와 요청 줄 authority)가 바꾸는 것은 로컬 서버의 Host 라우팅이라 **기록** · 그 밖 클라이언트 헤더가 바꾸면 **멈춤**(합격선 9 ⑤ — `next start`의 `X-Forwarded-Proto`는 위험 R-22로 기록).
    6. **S-6 본문 꼴**(VD-T092-7): 대역이 주입 fetch로 form POST · JSON POST를 하나씩 → 가짜 상류가 받은 `content-length` 유무 · `transfer-encoding` 유무 · 본문 바이트 수 — preview와 `next start`.
    7. **S-7 인스턴스 공유**(VD-T092-9): 일곱 라우트를 한 번씩 부른 뒤의 생성 횟수(기대 1) — preview와 `next start`.
    8. **S-8 상류 헤더**(VD-T092-13): S-6의 두 POST와 GET 하나(`cache: 'no-store'`)에서 가짜 상류가 받은 헤더 이름 집합 · 표식 유무 — preview와 `next start`. 여기서 **런타임별 전송 헤더 허용 목록을 확정**한다.
    9. **S-9 끊긴 요청**(VD-T092-14): 대역 logout이 주입 fetch로 POST 둘을 차례로 보낸다(가짜 상류가 첫 응답을 1 s 늦춘다). 클라이언트가 0.2 s에 연결을 끊는다 → 가짜 상류가 받은 호출 수(0 · 1 · 2) — `keepAlive`를 둔 어댑터와 뺀 어댑터로 한 번씩(preview — r1 꼴의 비교였다 · 둘이 갈리지 않아 확정은 C-25 「두지 않는다」 · F-1).
    10. **S-10 프레임워크 응답**(판정 R-10): raw 소켓으로 ① 요청 줄 absolute-form(`GET http://evil.invalid/api/session HTTP/1.1`) ② TRACE ③ PROPFIND ④ 끝 슬래시 · `//` ⑤ 맞는 라우트 없는 `/api/x` · 빈 캐치올 → 상태 · `Location`(같은 origin 상대인가 · 다른 origin 절대인가) · B 헤더 유무 · `Set-Cookie` 수 · 가짜 상류 호출 수 — preview와 `next start`.
    11. **S-11 마지막 방어선**: 대역 핸들러 하나가 거부하게 하고 → 응답이 `failClosed` 꼴(503 · B 헤더 · problem)인가 · 프레임워크의 빈 500이 아닌가 — preview.
  - **미리 적는 판정**
    - 멈춤 = 합격선 9의 ① ② ⑤ ⑦ ⑨ ⑪과, S-10에서 `Set-Cookie` ≥ 1 또는 상류 호출 ≥ 1(⑧ · ④ — URL 파서 · 런타임이 정규 경로로 접은 꼴은 제외: 계약 :45 · F-12).
    - 기록 = S-2(안 되면 bridge) · S-9(로컬이 배포 꼴을 대표하지 못할 수 있다 — 배포 확인은 T093 M14) · S-10 ② ③ 표준 밖 메서드의 상태(런타임마다 다르다 — F-10) · S-5의 `Host` · 요청 줄 authority(로컬 서버의 Host 라우팅 — U-3 (A)) · S-10 ① **absolute-form 한 건**(F-11): preview = 핸들러 도달 · origin 안 바뀜(요청 줄의 호스트가 아니라 `Host`) / `next start` = 다른 origin 절대 `Location` 308 — 브라우저는 origin 서버에 absolute-form을 보내지 않는다 · 엣지 정규화 = T093 M14. (r1의 미리 적은 판단 「OpenNext는 핸들러에 `req.url`을 늘 상대 경로로 준다(OAWS `dist/core/requestHandler.js`:164 · :252) — preview에서는 나지 않을 것」은 실측에서 핸들러 도달 · origin 안 바뀜으로 갈렸다.)
  - **멈춤 조건이 걸리면** 설계를 고친 뒤 확정한다: 본문 꼴 → C-4의 어댑터 fetch 꼴(U-2) · origin → U-3 · 인스턴스 → C-5를 `globalThis` 꼴로 · 상류 헤더 → 어댑터가 헤더를 명시적으로 지우거나 덮는다(U-7) · 빌드 · 봉인 → 원인을 찾을 때까지 확정하지 않는다. **걸린 것은 S-5의 `Host` 하나였다 → 사용자 결정 U-3 (A)(로컬 Host 라우팅이라 기록)로 닫았다.**
  - **결과**(2026-12-01 — 괄호는 증거 번호 「CP-S Sn」 · 자세한 것은 아래 「CP-S 결과」 · 적는 것은 수 · 이름 · 상태 · 불리언뿐이다)

    | # | 잰 것 | VD | 결과 |
    |---|---|---|---|
    | S-1 | OpenNext 빌드 · jose가 번들에 드는 경로 | VD-T089-5 | build exit 0(4 사본) · `handler.mjs` 메타 입력 425 중 jose 경로 46 · 업로드 = `worker.js`(+ 맵 · README)뿐 · 외부 jose import · require 0 · Turbopack 외부 이름 `jose-<hash>` + `.next/node_modules` 링크 · 경로 표 `/api/*` 일곱 ƒ(S1 · S15) — 멈춤 아님 |
    | S-2 | `--network none`에서 preview 기동 · workerd의 루프백 fetch | VD-T092-15 | 기동 · 루프백 가짜 상류 호출(workerd 요청 116 + 순수 148 · 연결 실패 0)(S9) — 기록 |
    | S-3 | env 원천(preview 맥락 · `next start` `{}` · 무효 줄 · `.dev.vars.<env>` 가림 · workerd 프로세스 수) | VD-T092-2 | preview 맥락 env = vars 2 + 파일 5이름 · 어댑터 7이름 문자열 · 두 파일이면 `.dev.vars.<env>` 하나(합치지 않음) · 파일이 vars를 덮음 · 파일 없음 → 무효 줄 1(15요청 · Secrets 넷 + `WEB_BFF_CLIENT_ID`) / `next start` `{}` · 무효 줄 1(146요청 · 7이름) / workerd 프로세스 수는 세지 않았다(⑨ CP-2 1 · CP-4 8)(S2) — 멈춤 아님 |
    | S-4 | 봉인 → 복호 왕복(workerd · Node) | VD-T089-5 | preview 2/2 · `next start` 2/2 · 변조 · 다른 키 = `ERR_JWE_DECRYPTION_FAILED` 거부 — 한 요청 안의 왕복(라우트 간은 ⑨ CP-4 1)(S1) — 멈춤 아님 |
    | S-5 | 조작한 네 헤더와 `request.url` origin | VD-T092-5 | preview: `Host`(호스트 · 포트 두 꼴)가 origin이 됨 — **멈춤 문구 해당 → 사용자 결정 U-3 (A) 기록** · 클라이언트 헤더 13꼴은 안 바뀜 / `next start`: 호스트는 15꼴 모두 `localhost` · 프로토콜은 `X-Forwarded-Proto: https`가 든 두 꼴만 `https`(위험 R-22 · G-18)(S3) |
    | S-6 | POST 본문의 `content-length` · `transfer-encoding` · 바이트 수 | VD-T092-7 | 어댑터 꼴: form 88 B · JSON 57 B 모두 `content-length` · `transfer-encoding` 없음 · 길이 = 본문(두 런타임) / 대조 `fetch(Request)`: `next start` chunked(S4) — 멈춤 아님 |
    | S-7 | 라우트 일곱의 gateway 생성 횟수 | VD-T092-9 | preview 생성 1(14요청 · 본 실행 149요청도 1) / `next start` 모듈 하나 · 맥락이 없어 요청마다 생성(C-3 꼴)(S5) — 멈춤 아님 |
    | S-8 | 상류가 받은 헤더 이름 집합 · 표식 유무 · 전송 헤더 허용 목록 | VD-T092-13 | 적대 헤더 7개(D11의 15개 가운데 — 나머지 8개는 ⑨ CP-4가 처음 · G-8)에서 표식 0 · 금지 이름 0(307요청) · 허용 목록 확정: workerd = `host` · `cf-worker`(+ `content-length`) / Node = `host` · `connection` · `user-agent` · `accept-encoding` · `accept-language` · `sec-fetch-mode`(+ `content-length` · `cache-control` · `pragma`)(S6) — 멈춤 아님 |
    | S-9 | 끊긴 요청에서 상류가 받은 호출 수(`waitUntil` 등록 있음 · 없음) | VD-T092-14 | 0.2 s에 끊어도 등록 있음 · 없음 · 순수 workerd · `next start` 모두 상류 4/4 — OpenNext 래퍼가 이미 등록한다(F-1) · workerd는 `request.signal`을 abort하지 않음 · Node는 함(S10) — 기록 |
    | S-10 | 프레임워크 응답 다섯(absolute-form · TRACE · PROPFIND · 308 · 404) | VD-T092-4 · 8 | 표준 밖 메서드: preview PROPFIND · QUERY · TRACE 400 · 모르는 토큰 501 / `next start` 400 · TRACE 500 — 핸들러 0 · 상류 0 · B 0 · Set-Cookie 0(F-10) · 끝 `/` · `//` 308 같은 origin 상대(경로의 퍼센트 인코딩은 `Location`에 그대로 — `%5C` 꼴은 디코딩하면 `\`가 들지만 디코딩하지 않은 값의 WHATWG 해석은 같은 origin: 계약 :45의 `Location` 판정 · G-1) · 점 세그먼트 · (preview) 가운데 역슬래시는 정규 경로로 접힘(상류 1 — 계약 :45 허용 · F-12) · absolute-form: preview 핸들러 도달 · origin 안 바뀜 / `next start` 다른 origin 절대 `Location` 308(F-11)(S7) — 계약상 멈춤 아님 |
    | S-11 | 어댑터의 마지막 방어선이 프레임워크 500을 대신하는가 | VD-T092-16(C-26) | try/catch 있음: 동기 throw · 비동기 거부 · POST 동기 throw → 두 런타임 503 problem(95 B · B 헤더 · `no-store`) / 없음: 두 런타임 `x-request-id` · `x-content-type-options` 없음 · problem 아님 · 본문 0인 500(preview는 OpenNext `cache-control`만 붙는다 · G-7)(S14) — 멈춤 아님 |

**CP-S 결과(2026-12-01 — 확정 보정 · 측정 전용 · 대역 gateway)**

- **증거 자리**: `.superpowers/t092/evidence/spike/report.md`(S1–S15 결과 · 멈춤 판정 · 설계에 반영할 사실) · `summary.txt`(이름 · 수 · 상태 · 불리언만). 함께: `stage-exits.txt`(설치 · 빌드 · typecheck · dry-run 13단계 exit 0) · `bundle-inspect.txt` · `s2-wrangler-dev-vars-source.txt` · `mkcopy-p-vars.json`(치환 뒤 두 URL 모두 RFC 2606 · 실제 도메인 언급 0). 헤더 값 · 쿠키 값 · 토큰 · 본문 원문 · 가짜 키 기록 0 · 표식의 상류 노출 0/307.
- **환경**: Linux x64 `node:24` 고정 digest · Node 24.22.3 · pnpm 10.34.9 · next 16.4.6 · @opennextjs/cloudflare 1.20.19 · @opennextjs/aws 4.2.1 · wrangler 4.168.0 · workerd 1.20261123.1 · jose 6.2.18 · compat date 2026-08-04 · flags `nodejs_compat` · `global_fetch_strictly_public`(HEAD `apps/web/wrangler.jsonc`:8–:9와 같다). 사본은 모두 CP-0 치환본에서 만들었고, 망을 쓴 것은 CP-1 설치(레지스트리)뿐이다 — 런타임 컨테이너는 `--network none`.
- **표기**: `pv` = OpenNext preview(`--env preview` → `wrangler dev` · workerd) · `ns` = `next start`(Node) · `pure` = 순수 workerd 탐침 Worker. 변형: `nojose`(`serverExternalPackages`에서 jose를 뺌) · `notc`(마지막 try/catch 없음) · `nowu`(어댑터의 `waitUntil` 등록 없음) · `none` · `both` · `dv`(가짜 env 파일 조합) · `direct`(wrangler 프록시를 건너 workerd로 직접).
- **끊김과 재개**(한 줄): 앞 측정자가 2026-12-01 11:43Z–12:21Z에 CP-1 설치부터 빌드 · dry-run · 런타임 측정(증거 S1–S15의 원천)과 S10 순수 workerd 보강까지 마치고 사용 한도로 끊겼다(최종 보고 0) → 컨트롤러가 주인 없는 런타임 컨테이너를 기록 뒤 멈췄다 → 마무리 측정자(12:36Z–12:59Z)가 서버를 다시 띄우지 않고 증거로 S1–S15를 판정하고 빈 곳 둘(S2의 wrangler 원문 판독 · S10 순수 탐침 결과 반입)만 채웠다.
- **판정 요약**: 15항목 모두 쟀다. **멈춤 해당 1 = S3**(VD-T092-5 — preview에서 클라이언트 `Host`가 origin이 된다 → 사용자 결정 U-3 (A): 로컬 서버의 Host 라우팅이라 기록) · **문면과 어긋나지만 계약상 멈춤 아님 1 = S7**(VD-T092-4 — 정규 경로로 접힌 꼴의 상류 1 → F-12) · 그 밖 해당 0. 설계 예측과 달랐던 기록 넷: TRACE가 preview에서 400(→ F-10) · 끊긴 요청은 등록 여부와 무관하게 끝까지 돈다(→ F-1) · OpenNext가 404 · 500의 `cache-control`을 바꾼다(→ 계약 :74) · workerd의 이름 해석 실패는 `TypeError`가 아니다(→ D4-7).

**번호 대응**(F-9 · 〔VA-10〕 · 〔VB-5〕 — 증거는 S1–S15, 이 문서 절차는 S-1–S-11이다)

| 증거 | 이 문서 | VD | 잰 것 |
|---|---|---|---|
| S1 | S-1 · S-4 | VD-T089-5 | 빌드 · 번들 판독 · 봉인 왕복(한 요청 안) |
| S2 | S-3 | VD-T092-2 | env 원천 · `.dev.vars*` 조합 넷 · wrangler 원문 |
| S3 | S-5 | VD-T092-5 | origin |
| S4 | S-6 | VD-T092-7 | POST 본문 꼴 |
| S5 | S-7 | VD-T092-9 | 생성 횟수 |
| S6 | S-8 | VD-T092-13 | 상류 헤더 · 표식 |
| S7 | S-10 | VD-T092-4 · 8 | 메서드 · 요청 본문 보존 · 경로 52꼴 · absolute-form |
| S8 | (절차에 없음 — CP-3 6 몫을 앞당김) | VD-T092-3 | 응답 헤더 · `Set-Cookie` 줄 · `cache-control` |
| S9 | S-2 | VD-T092-15 | 망 조건(따로 절 없이 상류 기록으로 판정) |
| S10 | S-9 | VD-T092-14 | 끊긴 요청 |
| S11 | (절차에 없음 — CP-5 ①–③ · ⑤ 몫을 앞당김) | VD-T092-6 | workerd fetch 의미론 |
| S12 | (절차에 없음 — CP-5 ⑥ 몫을 앞당김) | VD-T092-1 | isolate 안 promise 공유 |
| S13 | (절차에 없음 — CP-2 3 몫의 근사) | VD-T092-10 | dry-run 크기 |
| S14 | S-11(+ CP-4 9 몫) | VD-T092-16 · 11 | 어댑터 마지막 방어선 · 첫 청크 전 스트림 오류 |
| S15 | (S-1의 경로 표 + CP-2 1 몫) | VD-T092-12 | 경로 표 · typecheck |

**결과 표**(관찰은 수 · 이름 · 상태 · ms만)

| 증거 | VD | 관찰 요지 | 멈춤 | 설계 반영 자리 |
|---|---|---|---|---|
| S1 | VD-T089-5 | OpenNext build exit 0(p 18,934 ms · 변형 셋도 0) · `handler.mjs` 메타 입력 425 중 jose 경로 46(입력 122,629 B → 출력 103,986 B) · `handler.mjs`에 jose 고유 문자열 있음(`ERR_JWE_DECRYPTION_FAILED` 2) · 맨 `jose` import · require 0 · Turbopack 산출은 외부 이름 `jose-<hash>` 1곳 + `.next/node_modules/jose-<hash>` 링크 · 업로드 파일 = `README.md` · `worker.js` · `worker.js.map`뿐 · 봉인 왕복 pv 2/2 · ns 2/2(변조 · 다른 키 = `ERR_JWE_DECRYPTION_FAILED`) · `nojose`: 빌드 0 · jose가 Turbopack 청크에 축약돼 들고 왕복 2/2 · 오류 클래스 이름 축약 · `code` 그대로 | 아님 | C-12 · §4-2 계약 :136 · 규칙 :16 · `next.config.ts` 주석 · D4-7(jose `code`) · §0-5 #25 |
| S2 | VD-T092-2 | pv(가짜 `.dev.vars.preview`만): 맥락 env = vars 2이름 + 파일 5이름(+ 탐침 이름 · `ASSETS`) · `ctx.waitUntil` function · 어댑터 7이름 모두 문자열 · 조합: 둘 다 → `.dev.vars.preview` 하나(`.dev.vars` 고유 이름 0 — 합치지 않음) · `.dev.vars`만(`pv-dv`) → 그것 · 둘 다 없음 → vars 2이름 + 무효 줄 1(15요청 · 5이름 = Secrets 넷 + `WEB_BFF_CLIENT_ID`) · 같은 이름(`IDENTITY_M2M_URL`)은 파일이 vars를 덮음 · wrangler 원문 `cli.js`:72565 · :72501 · :10069 · :72397과 일치 · ns: 맥락이 던져 `{}` · 무효 줄 1(146요청 · 7이름) · `process.env`의 7이름 0 | 아님 | C-3 그대로 · C-12 · §4-2 계약 :11 · :13 · 규칙 :44 · D11 · CP-0 · §0-5 #24 |
| S3 | VD-T092-5 | pv 기준선 origin = `http://localhost:<port>`(보낸 Host가 `127.0.0.1:<port>`여도) · **`Host`(호스트 · 포트 두 꼴)가 origin이 됨** · 클라이언트 헤더 13꼴(`X-Forwarded-Host`(포트 포함) · `X-Forwarded-Proto` · `Forwarded` · `X-Forwarded-Port` · 넷 함께 · `X-Original-Host` 류 · OpenNext · Next 내부 헤더 · `cf-connecting-ip` 류)은 안 바뀜 · 핸들러가 보는 `x-forwarded-host`는 Host 값(클라이언트 값을 덮음) · `pv-nowu`의 Worker 쪽 URL도 Host를 따름 · ns: 기준선 밖 15꼴 모두 호스트는 `localhost`(Host 무시) · 프로토콜은 `X-Forwarded-Proto: https`가 든 두 꼴만 `https`(G-18) | **해당**(`Host`) → 사용자 결정 U-3 (A) 기록 | §0-1 · §0-2 U-3 · VD-T092-5 · 합격선 9 ⑤ · §4-2 계약 :15 · :41 · C-14 · 위험 R-22 · E4 |
| S4 | VD-T092-7 | 어댑터 꼴(`(url, init)` + 문자열 본문): form 88 B · JSON 57 B — pv · ns · pv-nojose 모두 `content-length` 있음 · `transfer-encoding` 없음 · 길이 = 본문 · 대조 `fetch(Request)` 그대로: ns = chunked(`content-length` 없음) · pv = `content-length` | 아님 | C-4 그대로 · VD-T092-7 |
| S5 | VD-T092-9 | pv: 7라우트 × 2 = 14요청에 생성 1 · 본 실행 149요청도 1(변형들도 1) · ns: 모듈 하나 · 맥락이 없어 요청마다 생성(보관 0 — C-3 꼴) | 아님 | C-5 그대로(`globalThis` 꼴 불필요) · VD-T092-9 |
| S6 | VD-T092-13 | 적대 헤더 7개(`cookie` · `authorization` · `cf-access-client-id` · `x-forwarded-user-sub` · `traceparent` · `tracestate` · `x-request-id` — 표식 값 · D11 목록 15개 가운데 7개 — 나머지 8개는 ⑨ CP-4가 처음 · G-8)를 모든 요청에 실음 · 가짜 상류 기록 307요청(본 측정 159 = workerd 116 · Node 43, + pure 148)에서 표식 0 · 금지 이름 0 · 대역이 명시하지 않은 이름(= 전송 헤더): pv · pure = `host` · `cf-worker`(+ 본문이 있으면 `content-length` — 어댑터 꼴의 `cache: 'no-store'`는 이름을 더하지 않음) / ns = `host` · `connection` · `user-agent` · `accept-encoding` · `accept-language` · `sec-fetch-mode`(+ `content-length` · `cache: 'no-store'`면 `cache-control` · `pragma`) · `transfer-encoding`은 `fetch(Request)` 그대로 꼴에서만 | 아님 | §4-2 계약 :61 · CP-4 6 · VD-T092-13 · U-7 자료 · §0-5 #19 |
| S7 | VD-T092-4 · 8 | 메서드: 표준 일곱 × 7라우트 49요청 모두 핸들러 도달(HEAD는 HEAD export로 · 본문 0 · HEAD · OPTIONS 상류 0) · 표준 밖(7라우트씩) pv PROPFIND · QUERY · TRACE 400 · 모르는 토큰 501 / ns PROPFIND · QUERY · 모르는 토큰 400 · TRACE 500 — 모두 핸들러 0 · 상류 0 · B 0 · Set-Cookie 0 · 요청 본문 9꼴(BOM · 비ASCII · 2 KiB · 0바이트 · chunked) 바이트 수 · sha 일치(본문 없는 꼴은 sha 대조 대상이 아니다 — G-18) · 경로 52꼴: 끝 `/` · `//` · 앞 역슬래시 · 호스트 꼴 · 빈 캐치올 → 308 상대 `Location`(디코딩하지 않은 값의 WHATWG 해석 = 같은 origin) · 상류 0 — **끝 슬래시 308은 경로의 퍼센트 인코딩을 `Location`에 그대로 싣는다**: `/%5Cevil.example.test/api/session/` → 두 런타임 `Location: /%5Cevil.example.test/api/session`(디코딩하면 `\`가 든다 · 디코딩하지 않는 브라우저 해석은 같은 origin → 계약 :45의 `Location` 판정 · G-1) · 질의가 붙은 끝 슬래시 308은 질의의 `+`를 `%20`으로 다시 인코딩한다(디코딩한 쌍은 같다 — G-18) / 퍼센트 인코딩 · 대문자 · `;` · 자리표시자 글자 → 404 · 상류 0 / **점 세그먼트(`..` · `%2e%2e` · `%2E%2E` · `%2e`) → 두 런타임 정규 경로로 접힘 · 상류 1** / **가운데 역슬래시 → pv 접힘(상류 1) · ns 308** / 캐치올 자리의 깨진 퍼센트 → 두 런타임 500 `text/plain` / absolute-form 넷: ns 308 다른 origin 절대 `Location` · 상류 0 / pv 셋은 핸들러 도달(origin 안 바뀜 · proxy 꼴은 상류 1) · 끝 슬래시 꼴만 308 상대(G-18) | 계약상 아님(접힌 꼴 = 계약 :45 허용) — 문면 「상류 0」과는 어긋남 → F-12 · `%5C` 꼴 308 = 계약 :45의 `Location` 판정으로 만족 → G-1 | VD-T092-4(F-11 · F-12 · G-1) · VD-T092-8(F-10) · §4-2 계약 :45 · :47 · :55 · 규칙 :21 · :24 · :25 · W-11 · §0-5 #20 · #35 · #37 · CP-3 4 · 5 |
| S8 | VD-T092-3 | BFF 응답(200 · 302 · 401 · 403 · 404 · 500 · 503 · 204 · HEAD)에서 대역 이름 집합 보존 · B 헤더 셋 있음 · `Set-Cookie` 3줄이 따로 옴(모두 `__Host-jt_` — 302 · 200 · gzip 200 · 두 런타임) · 런타임 몫 이름: pv `connection` · `transfer-encoding` · `vary` / ns + `date` · BFF 응답 `content-length` 0(204 · HEAD 밖은 chunked) · `accept-encoding: gzip, br` → gzip(pv의 BFF 404 problem 한 꼴만 압축 안 됨) · Next `vary` = 라우터 넷(ns + `accept-encoding`) · **pv에서만 BFF 404 · 500의 `cache-control`이 `private` · `no-cache` · `no-store` · `max-age` · `must-revalidate` 지시자로 바뀜**(401 · 403 · 503 그대로 · ns 전부 그대로) | 아님(멈춤 ③ 「`Set-Cookie` 합쳐짐」 0 — CP-S 닫음 · ⑨ 재확인) | C-18 · §4-2 계약 :74 · VD-T092-3 · §0-5 #36 · 「CP-S ↔ ⑨」 표 |
| S9 | VD-T092-15 | `--network none` 컨테이너에서 pv 기동 · workerd가 compat flags 그대로 루프백 가짜 상류를 부름(workerd 요청 116 + pure 148 · 연결 실패 0) · flag의 운영 효과는 로컬에서 관찰 대상이 아니다 | 아님 | VD-T092-15 · D11 · CP-4 머리 |
| S10 | VD-T092-14 | 상류 1 s × 4 순차 요청을 0.2 s에 끊음(각 3회): pv · pv-nowu · pv-direct · pv-nowu-direct · ns 모두 상류 4/4 · pure(wrangler 경유 · 직접 · 등록 없음 · 등록 있음) 모두 4 · 상류가 본 조기 닫힘 0 · `request.signal.aborted`: pv류 끝까지 false · ns는 끊긴 뒤 true(그래도 끝까지 돈다) | 아님(기록) | C-25(F-1) · D5 · VD-T092-14 · §4-2 계약 :41 · 규칙 새 불릿 · 위험 R-19 · R-32 |
| S11 | VD-T092-6 | `redirect: 'manual'` → 302 그대로(따라가지 않음 · `Location` 읽힘 · `type` pv `default` / ns `basic`) · 상류 500 그대로 · 헤더 전 정지 + 3 s abort: pv 3,015 ms · ns 3,095 ms(`AbortError` · 상류 연결 닫힘) · 본문 중 정지: abort가 본문 읽기를 끊음(3,002–3,029 ms) · `cache: 'no-store'`: pv 전역 `Request`(OpenNext `CustomRequest`)는 지움 · 런타임 `Request`는 `default` · `reload` · `force-cache`에서 TypeError · 해석 안 되는 호스트: pv `Error`(TypeError 아님) 18 ms / ns `TypeError`(cause `EAI_AGAIN`) 75 ms | 아님 | D4-7 · §4-2 계약 :80 · VD-T092-6 · CP-5 |
| S12 | VD-T092-1 | 동시 두 요청: 데이터 promise → pv · ns 모두 풀림 · Response promise → ns 풀리고 본문 읽힘 / pv 풀리지만 본문 읽기 오류(「Cannot perform I/O on behalf of a different request」) · 끝난 요청의 promise → ns 풀림 / pv 대기 쪽이 1–13 ms에 거부되고 시작 요청의 fetch는 상류에 닿지 않음(0) | 아님(기록) | C-13 · C-8 ⑦ · VD-T092-1 · CP-5 ⑥ |
| S13 | VD-T092-10 | dry-run(top · preview 같은 값): 대역 base gzip 1,083,050 B(raw 5,182,206 B) = 예산 2,621,440 B의 41.3 % · T091 기준선 대비 +51,225 B · `nojose` 1,057,950 B(40.4 %) — 탐침 코드가 섞인 근사 | 아님(80 % 미만) | VD-T092-10(실제 크기는 ⑨ CP-2 3) · §0-5 #25 |
| S14 | VD-T092-16 · 11 | try/catch 있음: 동기 throw · 비동기 거부 · POST 동기 throw → 두 런타임 503 problem+json 95 B · B 헤더 · `no-store` / 없음(`notc`): pv · ns 모두 `x-request-id` · `x-content-type-options` 없음 · problem 아님 · 본문 0인 500(pv는 OpenNext `cache-control`만 붙는다 — G-7) · 첫 pull 오류 스트림: pv 500(같은 꼴 — `cache-control`만) · ns 응답 없음(연결 닫힘) · 둘째 pull 오류: 200 + B 헤더 + 잘린 본문 | 아님(기록) | C-26 · C-8 ② · VD-T092-16(F-14 · G-7) · VD-T092-11 |
| S15 | VD-T092-12 | 대역 구성 `next build` 경로 표: `/api/*` 일곱 모두 ƒ + `/` ƒ · `/_not-found` ○ · `/[lang]` ● 셋 · typecheck(생성 → `next typegen` → `tsc --noEmit -p tsconfig.build.json`) p · pn exit 0 | 아님 | 합격선 6(정확 집합 — F-16) · VD-T092-12 |

- **`pv`가 `.dev.vars.preview`를 쓴 까닭**(F-9 · 〔VB-5〕 · 판정 R-14 「측정이 다른 이름을 쓰면 까닭을 적는다」): `pv`는 `--env preview`로 띄운 실행이라 wrangler가 `.dev.vars.preview`를 앞세운다(WR `cli.js`:72565 — 있으면 그것 하나만). 주 실행은 그 파일에 가짜 env를 두어 env 조합을 하나로 고정했고, 정본 이름 `apps/web/.dev.vars`의 꼴은 `pv-dv`(`.dev.vars`만)가 따로 쟀다 — 맥락 env 이름 집합이 같고 같은 이름은 파일이 vars를 덮는다. `pv-both`는 두 파일이 함께 있으면 `.dev.vars.preview`가 `.dev.vars`를 가린다(합치지 않는다)는 것을 보였다 — 정본 이름 규칙(C-12)과 「`.dev.vars.<env>`는 두지 않는다」는 그대로다.
- **못 잰 것**(증거 report §5 + 확정 검증): 운영 엣지 동작(Host 라우팅 제한 · 끊긴 요청 · 엣지가 더하는 이름 · absolute-form · `//` 합침 — T093 M14) · `next build` · `next start` · vitest의 workerd 프로세스 수(간접 근거만 — ⑨ CP-2 1 · 2 · CP-4 8에서 센다 · vitest 몫은 CP-2 1 · 2의 수집 실행과 컨트롤러 최종 관찰의 몸체 실행 · G-5 · H-11) · 라우트 간 봉인 왕복(⑨ CP-4 1) · 적대 헤더 15 중 8(`cf-access-client-secret` · `cf-access-jwt-assertion` · `cf-access-token` · `x-csrf-token` · `x-forwarded-host` · `forwarded` · `origin` · `referer`)은 CP-S 측정 0 → ⑨ CP-4가 15개 전부를 처음 잰다(G-8 · 〔VFB-5〕) · 실제 gateway의 응답 · 헤더 · 크기 · 동시 refresh 수(⑨).
- **남은 것**: 스파이크 사본 볼륨과 그 안의 가짜 env 파일은 이 문서로 옮기지 않는다 — 정리는 CP-7(⑨가 같은 볼륨을 다시 쓸 수 있다).

**CP-S ↔ ⑨ — 무엇을 스파이크가 이미 닫고, 무엇이 구현 뒤에만 잴 수 있는가**

| VD | CP-S(대역 gateway)가 닫는 것 | ⑨(구현)가 하는 것 |
|---|---|---|
| VD-T089-5 | OpenNext 빌드 성공 · jose의 번들 경로 · workerd에서 jose 봉인 → 복호 왕복(닫음 — S1) | **재확인**: 실제 gateway의 login 302 pkce 봉인 · 흐름의 세션 복호(CP-4 1) · 번들 판독(CP-2 4) |
| VD-T092-2 | preview의 맥락 env가 어댑터에 닿는다 · `next start`는 `{}` · 무효 줄의 이름 집합 · `.dev.vars.<env>` 가림 · 파일이 vars를 덮음(닫음 — S2 · workerd 프로세스 수는 세지 않았다) | **재확인**: 실제 구현의 login 302(CP-3 1) · 가짜 env를 뺀 503 + 무효 줄 · **처음**: `next build` · vitest · `next start`의 workerd 프로세스 수(CP-2 1 · 2 · CP-4 8 · 최종 관찰 — G-5 · H-11) |
| VD-T092-5 | 헤더를 바꿔 본 origin(닫음 — S3: 클라이언트 헤더 13꼴은 안 바뀜 · `Host`가 바꾸는 것은 기록 — U-3 (A)) | **재확인**: login `redirect_uri` · logout `x-end-session-url` 안의 origin(CP-3 3) |
| VD-T092-7 | 어댑터 fetch 꼴의 POST가 `content-length`로 나간다(닫음 — S4) | **재확인**: 실제 다섯 POST 종류마다(CP-4 2) |
| VD-T092-9 | 라우트 일곱이 인스턴스 하나를 쓴다(생성 1 — 닫음 · S5) | **재확인**: session 뒤 proxy의 확인 호출 수 · proxy 두 번째의 `cache_hit`(CP-4 1 · 3) |
| VD-T092-13 | 전송 헤더 허용 목록 확정 · 표식 0(7개) — 나머지 8은 ⑨ 처음(S6 · G-8) | **재확인(정확 대조)**: 실제 하류 요청 여덟 종류마다(CP-4 6) · **처음**: 적대 헤더 15개 전부(CP-S가 싣지 않은 8개 — G-8) |
| VD-T092-14 | 끊긴 요청에서 핸들러가 끝까지 도는가(닫음 — S10: 어댑터 등록 여부와 무관하게 4/4 · OpenNext 래퍼 — F-1) | **재확인**: 실제 logout으로 한 번(CP-4 7) — 둘 다 기록 |
| VD-T092-15 | `--network none` 꼴이 되는가 · 가짜 상류의 주소 꼴(닫음 — S9: 루프백) | 그 꼴을 그대로 쓴다 |
| VD-T092-4 · 8의 프레임워크 몫 | absolute-form · 표준 밖 메서드 · 308 · 404 페이지 · 접는 꼴(닫음 — S7: 상태는 런타임마다 · F-10 / 접힌 꼴의 상류 1은 계약 :45 허용 · F-12) | **재확인** + 실제 메서드 정책(표준 일곱 = 404 problem · 부수효과 0) · 비정규 경로의 상류 호출 0 · 접힌 꼴의 응답 = 정규 경로 응답 · 클라이언트 질의 상류 0(CP-3 4 · 5) — 구현이 있어야 뜻이 있다 |
| VD-T092-3 | 런타임 사실: `Set-Cookie` 여러 줄 보존(3줄) · OpenNext의 404 · 500 `cache-control` · Next `vary` · chunked · gzip(닫음 — S8 · F-9) | **재확인**: 실제 응답의 이름 집합을 hd 표와(CP-3 6 · CP-4 1 · 8) |
| VD-T092-1 | 다른 요청의 진행 중 promise를 기다릴 수 있는가(닫음 — S12: 데이터 promise만 · 시작 요청이 살아 있을 때) | **처음 잰다**: 실제 동시 refresh 호출 수(CP-4 4 — 기록) |
| VD-T092-10 · 11 · 12 | 근사 · 꼴만: 대역 dry-run gzip 41.3 %(S13 — 탐침 코드 포함) · 첫 청크 전 스트림 오류의 꼴(S14) · 대역 구성의 경로 표 · typecheck(S15) | **처음 잰다**: 실제 구현의 크기(CP-2 3) · 경로 표 · typecheck · build 전후 시험 등록 수(CP-2 1 · 2 — G-5 · H-3) · (선택) CP-4 9 |
| VD-T092-16 | 어댑터 마지막 방어선이 프레임워크의 빈 500을 대신한다(닫음 — S14) | **재확인**: 실제 흐름 · 실패 갈래에 빈 500이 없다(CP-4 1 · 5) |
| VD-T092-6 | `redirect: 'manual'` · 3 s abort(헤더 전 · 본문 중) · `cache` 옵션 · 이름 해석 실패의 예외 꼴(닫음 — S11 · S4 · S12가 CP-5 ①–⑥ 몫을 앞당겨 쟀다) | CP-5는 다시 돌리지 않는다(앞당긴 결과를 쓴다) — 실제 구현의 헤더 전 정지 3 s는 CP-4 5에서 본다 |

**⑨ — 구현을 끼운 재확인**(조각 ①–⑧ 뒤 · 실제 구현 · 치환본 `/w`와 그 사본 · 설치 밖은 `--network none`)

- **CP-2 빌드 단계**(`--network none` · 치환본 `/w`)
  1. build 전에 시험 등록 수를 적는다(G-5 · H-3 · 〔VFB-8〕 · 〔VFA-6〕 · 〔VXA-3〕): `pnpm --filter @jt/web exec vitest list --staticParse=false --exclude "scripts/**"`(run-all 슬롯과 같은 범위 — 디렉터리를 거르지 않아 `.next/` · `.open-next/` 아래 시험 꼴 파일도 수집 대상이다 · vitest 5.0.5의 기본 제외는 `node_modules` · `.git`뿐 · 목록 수집만 하고 시험 몸체를 돌리지 않는다)의 줄 수 · 그 실행 동안 workerd 프로세스 수 0(표본 셈 — VD-T092-2 · 합격선 9 ②. vitest 몫은 이 수집 실행의 표본이다 — 시험 몸체에서 workerd가 뜰 길은 C-3(동기 맥락 · async 0 · dev 초기화 0)으로 구조상 0이고, 몸체 실행 몫은 컨트롤러 최종 관찰(tick 전)의 저장소 `vitest run --exclude "scripts/**"` 동안 workerd 프로세스 수를 한 번 센다 · H-11 · 〔VXB-5〕) → `pnpm --filter @jt/web run build` → 경로 표(정확 집합 — 합격선 6의 Linux 몫 · F-16) · `pnpm --filter @jt/web run typecheck` exit 0(Linux 몫 · VD-T092-12 — **처음**) · 빌드 동안 workerd 프로세스 수 0(VD-T092-2 멈춤 조건 — CP-S는 세지 않았다).
  2. `pnpm --filter @jt/web exec opennextjs-cloudflare build` exit 0(**재확인** — 실패 = 합격선 9 ①) → 1의 같은 `vitest list` 줄 수 = build 전 값(같아야 한다 — `next build` · OpenNext 빌드가 모두 끝난 뒤의 대조 · VD-T092-12 · 합격선 9 ⑩ · H-3) · 그 실행 동안에도 workerd 프로세스 수 0.
  3. dry-run 둘: `pnpm --filter @jt/web exec wrangler versions upload --dry-run --outdir <tmp> --env=""` · `… --env preview` → `Total Upload` · gzip · `bundle_size`(VD-T092-10 — **처음**: 실제 구현의 크기 · T091 기준선과 같은 명령 · 같은 셈).
  4. 번들 판독(VD-T089-5 — **재확인**): `.open-next/server-functions/default/apps/web/handler.mjs.meta.json` inputs의 jose 경로 · dry-run `worker.js`에 jose 고유 문자열(`ERR_JWE_DECRYPTION_FAILED`) 유무 · Turbopack 산출의 jose 참조 꼴(외부 import 이름) · `.open-next/cloudflare/next-env.mjs` 세 export의 키 수 0(값 없이).
- **CP-3 미리보기 — 제품 그대로**(`--network none` · 요청은 컨테이너 안 루프백 — 7만 예외): 치환본에 가짜 env 파일 `apps/web/.dev.vars`를 만든 뒤 `pnpm --filter @jt/web exec opennextjs-cloudflare preview --env preview`(wrangler 인자 꼴은 그 판 `--help`로 확인). `localhost`가 아니라 `127.0.0.1`로 부른다(OpenNext가 `localhost`에는 `Content-Encoding: identity`를 붙인다 — OAWS `dist/overrides/wrappers/cloudflare-node.js`:23–:27).
  1. **env 원천**(VD-T092-2 — 재확인): `GET /api/auth/login` → 302(설정 유효 = 맥락 env가 어댑터에 닿았다) · 그 `Location`의 origin = `https://auth.example.test`(아니면 멈춘다 — 합격선 9 ②) · 가짜 env 파일을 뺀 사본 → 503 + 출력의 `bff_config_invalid` 줄 1 · 이름 집합 = Secrets 넷 + `WEB_BFF_CLIENT_ID`(`.env*` 0일 때만 성립 — CP-0 · CP-S S2와 같다).
  2. **설정 유효 · 상류 없는 갈래**(처음): login 302(`Location` origin · Set-Cookie 1줄) · session 쿠키 없음 401 · logout 쿠키 없음 401 + `x-end-session-url` · 맵 밖 프록시 404 · `GET /api/health` → 503(해석되지 않는 호스트 — workerd에서 fetch 실패가 problem 503으로 끝나는지 · 소요).
  3. **origin**(VD-T092-5 — 재확인): `Host` · `X-Forwarded-Host` · `X-Forwarded-Proto` · `Forwarded`를 바꿔 login의 `redirect_uri` origin과 logout의 `x-end-session-url` 안 `post_logout_redirect_uri` origin을 본다(origin의 프로토콜 · 호스트 · 포트를 적는다 — 값은 RFC 2606 이름 · 루프백뿐 · G-6). `Host`가 바꾸는 것은 기록(U-3 (A) — CP-S S3과 같은 꼴이어야 한다) · 그 밖 헤더가 바꾸면 멈춤(합격선 9 ⑤).
  4. **메서드**(VD-T092-8 — 처음): 7라우트 × {HEAD, OPTIONS, PUT, PROPFIND, TRACE} → 상태 · B 헤더 유무 · Set-Cookie 수. 기대: 표준 메서드 = BFF 404 problem(B 헤더 · Set-Cookie 0) · PROPFIND · TRACE = 프레임워크 응답(preview는 둘 다 400 — CP-S S7) — 판정은 상태가 아니라 B 헤더 0 · Set-Cookie 0 · 상류 0이다(F-10 — 판정 R-10 ②를 바꿈).
  5. **비정규 경로**(VD-T092-4 — 처음 · `curl --path-as-is`): 끝 `/` · `//` · 역슬래시 · `%2e%2e` · `%2F` · `%5C` · `m%65` · `[pod]` 자리표시자 글자 · 맞는 라우트가 없는 `/api/x` · 빈 캐치올 · 질의가 붙은 끝 슬래시(login `return_to` 포함) · 끝 슬래시와 `%5C` · `%20`을 함께 담은 BFF 경로(`/api/proxy/identity-admin/%5Ctenants/me/` · `/api/session%20x/` 꼴 — 308 `Location`이 퍼센트 인코딩을 그대로 싣는지 · 디코딩하지 않은 값의 WHATWG 해석이 같은 origin인지 · 해석된 pathname이 `//`로 시작하는지: 계약 :45의 `Location` 판정 · G-1 · H-4) → 상태 · `Location`(상대 · 절대 · 질의 재인코딩 · 해석된 pathname의 `//` 시작 여부) · B 헤더 유무. + 요청 줄이 absolute-form인 한 건(raw 소켓 — 판정 R-10 ① · **기록**: 판정은 CP-S에 미리 적었다). 정규 경로로 접히는 꼴(점 세그먼트 · 가운데 역슬래시 — CP-S S7)은 상류 호출이 있어도 실제 구현에서 응답 = 정규 경로 응답 · 클라이언트 질의 상류 0인지 본다(같으면 계약 :45 만족 — F-12).
  6. **헤더 이름 집합**(VD-T092-3 — 실제 구현으로는 처음 · 런타임 몫은 CP-S S8이 닫았다): 2–5의 응답마다 이름 집합 · `cache-control` 값(404 · 500과 그 밖을 갈라) · Set-Cookie 줄 수.
  7. **Windows `site`**(유일한 망 예외 — 판정 R-6): preview를 bridge로 다시 띄워 `127.0.0.1:<port>`만 게시하고, Windows에서 `BASE_URL=http://127.0.0.1:<port>` · `JT_E2E_SITE_MODE=local`로 `node e2e/lib/launch.mjs site` → 끝 줄(h-8 포함) 기록. 이 실행에는 상류를 부르는 갈래가 없다(h-8 = 맵 밖 404 · 사본의 vars는 RFC 2606 이름).
- **CP-4 탐침 변형**(`--network none` · 치환본의 사본 — D11 · 제품 코드 0): 가짜 상류 둘을 **같은 컨테이너 안**에 띄우고 탐침 변형을 OpenNext 빌드 → preview. 가짜 상류의 주소 꼴은 CP-S S-2가 정한 것을 쓴다(루프백 — CP-S S9: 로컬 workerd가 `global_fetch_strictly_public` 아래에서도 루프백 가짜 상류를 불렀다). 모든 요청에 D11의 적대 헤더 · 표식을 싣는다(15개 전부 — CP-S가 싣지 않은 8개는 여기서 처음 잰다 · G-8).
  1. **전체 흐름**(처음 — workerd에서 실제 gateway의 봉인 · 복호 · 캐시): login 302 → 받은 pkce 쿠키 + 가짜 code + 맞는 state로 callback → 302 + Set-Cookie **3줄**(세션 · CSRF 설정 + pkce 삭제) → session 200 → proxy 200(회전 쿠키 2줄 · 로그 `exchanged`) → **proxy 두 번째 = 토큰 호출 0 · 로그 `cache_hit`**(판정 R-14 · 〔B-13 ③〕 — 교환 캐시의 요청 간 재사용이 workerd에서 실제로 도는지) → refresh 204 → logout 204(+ `x-end-session-url`). 어느 단계든 복호 실패면 합격선 9 ① · 프레임워크의 빈 500(`x-request-id` · `x-content-type-options` 없음 · problem 아님 · 본문 0 — preview는 OpenNext `cache-control`만 붙는다)이면 합격선 9 ⑫(VD-T092-16 — F-14 · G-7).
  2. **본문 꼴**(VD-T092-7 — 재확인): 가짜 상류가 받은 POST(코드 교환 · refresh · 교환 · RFC 7009 · `/sessions/revoke`)마다 `content-length` 있음 · `transfer-encoding` 없음 · 본문 바이트 수 > 0.
  3. **인스턴스 공유**(VD-T092-9 — 재확인): session 뒤 2 s 안의 proxy에서 가짜 상류의 확인 호출이 늘지 않는다(공유) / 는다(라우트마다 따로 — 합격선 9 ⑨).
  4. **동시 refresh**(VD-T092-1 — 처음 · 기록): 교환 캐시가 빈 같은 세션 쿠키로 프록시 요청 둘을 동시에 → refresh 호출 수 · 두 응답의 상태 · Set-Cookie 유무.
  5. **실패 갈래**(처음): 가짜 상류의 302 · 500 · 헤더 전 지연 · 헤더 뒤 본문 정지 → 503과 소요 · B 헤더 · 로그 줄 수. 헤더 전 정지 3,015–3,095 ms(CP-S S11) · 멈춤 = 정지시킨 호출 하나가 정지 시작부터 3,500 ms(3 s + 여유 0.5 s) 안에 끊기지 않음(요청 전체가 아니라 호출 하나 기준 — logout처럼 호출이 이어지는 갈래의 거짓 멈춤을 막는다 · 합격선 9 ⑥ · G-18) · 프레임워크의 빈 500(`x-request-id` · `x-content-type-options` 없음 · problem 아님 · 본문 0 — preview는 OpenNext `cache-control`만 붙는다)이면 합격선 9 ⑫(F-14 · G-7).
  6. **상류 헤더**(VD-T092-13 — 재확인 · 정확 대조): 1 · 5에서 가짜 상류가 받은 요청마다, 헤더 이름 집합 = 계약 표의 그 상류 집합 ∪ 런타임별 전송 헤더 허용 목록(CP-S S6으로 확정 — workerd = `host` · `cf-worker`(+ 본문이 있으면 `content-length`) / Node(8의 `next start`) = `host` · `connection` · `user-agent` · `accept-encoding` · `accept-language` · `sec-fetch-mode`(+ `content-length` · `cache: 'no-store'`면 `cache-control` · `pragma`)) · 표식 0. 어긋나면 멈춘다(합격선 9 ⑪).
  7. **끊긴 요청**(VD-T092-14 — 실제 logout으로 한 번 · 기록): 가짜 상류가 `/sessions/revoke`를 1 s 늦게 답하게 두고 클라이언트가 0.2 s에 끊는다 → 가짜 상류가 받은 호출 종류(`/sessions/revoke` · RFC 7009에 닿았는가).
  8. 같은 탐침 변형을 `next start`로 한 번 더(E2 — 본문 꼴 · Set-Cookie 3줄 · 압축이 붙는 헤더 · 상류가 받은 헤더 이름 · `redirect_uri`의 origin = `http://localhost:<port>`(W-22 · 판정 R-10 ③) · `X-Forwarded-Proto`가 origin의 프로토콜을 바꾸는지(위험 R-22 — 기록) · 실행 동안 workerd 프로세스 수 0(VD-T092-2 — CP-S는 세지 않았다)).
  9. (선택 — VD-T092-11) 탐침 사본에만 「첫 읽기에서 오류 나는 스트림을 본문으로 돌려주는」 라우트 하나를 더해 preview · `next start`의 응답 꼴(상태 · 헤더 · 본문)을 적는다.
- **CP-5 순수 workerd 탐침**(E5 — VD-T092-6 · `--network none`): `<scratch>`의 작은 Worker(같은 `compatibility_date` · `compatibility_flags`)와 가짜 상류로 ① 3xx + `redirect: 'manual'`의 `status` · `type`(따라가면 멈춘다 — 합격선 9 ⑥) ② 헤더 전 정지에서 3 s abort ③ 헤더 뒤 본문 정지에서 abort가 본문 읽기를 끊는지 ④ POST 본문 꼴 셋(Request 그대로 · Next 재조립 꼴 · `(url, 문자열)`)의 `content-length` · `transfer-encoding` ⑤ `new Request(url, {cache: 'no-store'}).cache`의 값 ⑥ 한 요청이 시작한 진행 중 promise를 다른 요청이 기다릴 때의 동작(끝남 · 매달림 · 오류 — VD-T092-1의 가능성 판단 자료). 구현과 무관한 탐침이라 CP-S와 같은 볼륨에서 앞당겨 돌려도 된다(앞당겼으면 ⑨에서는 그 결과를 쓴다). **앞당겼다**(F-9 · F-19): ①–③ · ⑤ = CP-S S11 · ④ = S4 · ⑥ = S12(VD-T092-1의 가능성 판단 자료를 닫았다) — ⑨에서는 다시 돌리지 않는다.
- (여섯째 번호는 비어 있다 — `next dev` 초기화 측정은 T081 「web 설정 묶음」. `next build` · `next start`에서 workerd 프로세스가 뜨지 않는지는 CP-S S-3에 두었으나 CP-S가 세지 않아 ⑨ CP-2 1 · CP-4 8이 센다. vitest 몫은 재는 단계가 없었다 — CP-2 1 · 2의 수집 실행과 컨트롤러 최종 관찰의 몸체 실행이 센다 · G-5 · H-11.)
- **CP-7 기록 위생**(t091의 기록 위생 절차 그대로): 컨테이너 로그 · wrangler 출력 원문 · 가짜 env 파일 · 가짜 상류 기록 · 스파이크 원천(대역 gateway · 어댑터 · 라우트)은 볼륨 · `<scratch>`에만 둔다. build-notes와 확정본 「확정 보정」에는 수 · 이름 · 상태 · 불리언만 옮긴다(헤더 값 · 쿠키 값 · 토큰 · 표식 값 · 로컬 경로 0). 끝나면 컨테이너 · 볼륨 · 사본을 지운다.

**VD 표**(「판정」 칸이 멈춤 조건의 정본이다 — 합격선 9의 ①–⑫는 이 칸의 「멈춤」 전부이고, 「기록」이라고만 적힌 것은 수 · 이름 · 상태를 적고 넘어간다 · 판정 R-12)

| VD | 무엇 | 언제 · 누가 | 판정(멈춤 · 기록) | 멈춘 뒤 · 기록한 뒤 |
|---|---|---|---|---|
| VD-T089-5 | jose 6 `CompactEncrypt` ↔ 오라클 왕복 · jose가 Worker 번들에 드는 경로(`serverExternalPackages` → Turbopack 외부 import → OpenNext esbuild — 〔브리프 §3-1〕 · CP-S S1 실측: Turbopack 외부 이름 `jose-<hash>` + `.next/node_modules` 링크 → OpenNext esbuild가 `dist/webapi`를 `handler.mjs`에 · 업로드 `worker.js` 하나 · workerd 왕복 성공). 사전 확인: Node 왕복 일치(`.superpowers/t092/evidence/r0/jose-interop.log`) · `next start`(Windows · Turbopack)에서 외부 패키지 링크로 풀려 왕복이 된다(실측 — 비판 B 탐침 P5) | 조각 ② · ③(E1 — G1-1 · G3-2 · G4-1) · **CP-S S-1 · S-4**(S1 — 닫음) · ⑨ CP-2 2 · 4 · CP-4 1 | **멈춤**: OpenNext 빌드 실패 · 번들에 jose 없음 · workerd에서 봉인 · 복호 실패(합격선 9 ①). **기록**: 번들 경로가 예측과 다름 | 멈춤 → 원인을 찾을 때까지 설계를 확정하지 않는다 · 기록 → C-12 문구를 실측대로 확정(확정했다 — §4-2 :136 · 규칙 :16 · `next.config.ts` 주석) |
| VD-T092-1 | 같은 isolate 동시 요청 둘의 refresh 호출 수(예상 2 — single-flight 없음) · 다른 요청 맥락의 진행 중 promise 대기가 되는지(CP-S S12로 닫음 — 데이터 promise만 · 시작 요청이 살아 있을 때 · Response 본문은 못 읽음 · 끝난 요청의 promise는 바로 거부) | ⑨ CP-4 4 · CP-S S12(CP-5 ⑥ 몫) | **기록** | T081(VD-T089-12)에서 직렬화 · IdP 설정을 다시 정한다(C-13 · 〔92-14〕) |
| VD-T092-2 | env 원천: `next start`(맥락 없음 → `{}`) · OpenNext preview(맥락 = vars + `apps/web/.dev.vars` — `.dev.vars.<env>`가 있으면 그것이 앞선다) · 설정 무효 한 줄(이름만 · 무효 이름 집합마다 한 번). `next dev`는 T092의 범위가 아니다(판정 R-4 — t086:778의 범위 그대로) | ⑧ 빌더(E2) · **CP-S S-3** · ⑨ CP-3 1 | **멈춤**: 맥락이 있는데 어댑터가 env를 못 읽음 · 제품 그대로 실행의 login `Location` origin이 치환한 RFC 2606 이름이 아님 · `next build` · `next start` · vitest에서 workerd 프로세스가 뜸(합격선 9 ② — CP-S는 프로세스 수를 세지 않았다 → ⑨: `next build` · vitest 수집 = CP-2 1 · 2 · `next start` = CP-4 8 · vitest 몸체 = 컨트롤러 최종 관찰(tick 전 — 몸체에서 뜰 길은 C-3으로 구조상 0) · G-5 · H-11). **기록**: `.dev.vars`가 vars의 같은 이름을 덮는가 · `.dev.vars.<env>` 가림 · 무효 줄의 이름 집합(CP-S S2 · 소스 판독으로 닫음: 덮는다 · 가린다(합치지 않는다) · 이름 집합 = Secrets 넷 + `WEB_BFF_CLIENT_ID` — F-8) | 멈춤 → 어댑터 고침(시험 먼저) · 치환 다시 확인. 기록 → 계약 로컬 행 문구(§4-2 :11 · :13) |
| VD-T092-3 | 응답 헤더: 라우트 × 결과의 이름 집합을 hd 표와 대조(C-18 제외 뒤) · Set-Cookie 여러 줄 보존(callback 3줄) · `content-length` · `content-encoding` · `transfer-encoding` 제거 · `next start` 압축 · OpenNext의 404 · 500 `cache-control` 값 | ⑧ 빌더(E2 표) · **CP-S(S8)** · ⑨ CP-3 6 · CP-4 1 · 8 | **멈춤**: BFF가 답한 응답에서 B 헤더가 빠짐 · Set-Cookie 여러 줄이 합쳐짐(합격선 9 ③ — 런타임 몫은 CP-S S8이 닫았다: 3줄 보존 · ⑨ 재확인 · F-9). **기록**: 프레임워크가 더하거나 바꾼 헤더(CP-S S8: preview에서만 404 · 500의 `cache-control`이 바뀐다 · Next `vary` 라우터 넷 · chunked · gzip) | 멈춤 → 원인. 기록 → 계약 :74 문장(Q5 e · §0-5 #36)에 반영 |
| VD-T092-4 | 비정규 경로: 프레임워크 308 · 404 페이지 · WHATWG가 접는 꼴의 상태 · `Location`(디코딩하지 않은 값의 WHATWG 해석이 같은 origin이고 pathname이 `//`로 시작하지 않는가 — 계약 :45 · G-1 · H-4) · 상류 호출 0 · 질의 재인코딩이 `return_to`에 주는 영향 · 요청 줄이 absolute-form일 때(판정 R-10 ①) | ⑧ 빌더(E2 기록) · **CP-S S-10**(S7) · ⑨ CP-3 5 | **멈춤**: 상류 호출 ≥ 1(URL 파서 · 런타임이 정규 경로로 접은 꼴은 제외 — 계약 :45: 응답이 정규 경로와 같고 클라이언트 질의 상류 0이면 만족 · F-12) · `Location`이 계약 :45 판정을 어김 — 디코딩하지 않은 값의 WHATWG 해석이 다른 origin이거나 pathname이 `//`로 시작(합격선 9 ④ · G-1 · H-4). **기록**: 그 밖의 상태 · `Location` 꼴 · 접힌 꼴(점 세그먼트 = 두 런타임 · 가운데 역슬래시 = preview — CP-S S7) · **absolute-form 한 건**(F-11: preview는 핸들러 도달 · origin 안 바뀜 — origin 기록 / `next start`는 다른 origin 절대 `Location` 308 — 다른 origin `Location`이 나와도 기록이다: 브라우저는 origin 서버에 absolute-form을 보내지 않는다 · 엣지 정규화 = T093 M14) · 끝 슬래시 308의 `Location`은 경로의 퍼센트 인코딩을 그대로 싣는다 — `%5C` 꼴은 디코딩하면 `\`가 들지만 디코딩하지 않은 값의 WHATWG 해석은 같은 origin이라 계약 :45의 `Location` 판정을 만족한다(CP-S S7 · G-1) · 질의가 붙은 끝 슬래시 308은 질의의 `+`를 `%20`으로 다시 인코딩하고 디코딩한 쌍은 같다(위 「질의 재인코딩이 `return_to`에 주는 영향」의 답 — `return_to` 값 그대로) · absolute-form 가운데 preview의 끝 슬래시 꼴은 308 상대 · proxy 꼴은 핸들러 도달(상류 1) · CP-S S7 요청 본문 9꼴 가운데 본문 없는 꼴은 sha 대조 대상이 아니다(G-18) | 기록 → 계약 :45 결과 자리(Q5 j) · 접는 꼴 사실 둘(§0-5 #35) · `Location` 판정(§0-5 #37) · absolute-form의 배포 꼴은 T093 M14 |
| VD-T092-5 | 요청 origin: 배포 꼴(OpenNext)에서 `request.url` origin = 라우팅된 Host · 클라이언트 `x-forwarded-host` 무시(소스 판독상 무력화 — 〔VR1 R1〕). `next start`에서는 origin이 `http://localhost:<port>`이고 `X-Forwarded-Proto`만 프로토콜을 바꾼다(실측 — 비판 B 탐침 P5 · W-22). CP-S S3: preview는 클라이언트 `Host`(포트 포함)를 따르고, 클라이언트 헤더 13꼴은 origin을 바꾸지 않았다 | **CP-S S-5**(S3) · ⑨ CP-3 3 · CP-4 8(`next start` — 기록) | **멈춤**: `Host` 밖의 클라이언트 헤더(`X-Forwarded-Host` · `Forwarded` · `X-Forwarded-Proto` 등)가 preview의 origin을 바꿈 · `next start`에서 `X-Forwarded-Proto` 밖의 클라이언트 헤더가 origin을 바꿈(합격선 9 ⑤). **기록**: 로컬(preview · `next start`)에서 `Host` · 요청 줄 authority가 origin을 바꾸는 것(로컬 서버의 Host 라우팅 — 사용자 결정 U-3 (A) · F-11) · `next start`의 `X-Forwarded-Proto`(위험 R-22) | 멈춤 → 어댑터 · 진입 꼴 확인 → 계약 변경이 필요하면 U-3의 남은 트리거로 여쭌다(엣지 뒤 배포 꼴 확인 = T093 M14) |
| VD-T092-6 | workerd fetch: `redirect: 'manual'`이 3xx를 그대로 돌려줌 · 3 s abort · 본문 정지에서의 abort · POST 본문 꼴 · `cache` 옵션(계약 :80 「Workers 런타임 동작은 T092가 로컬 서버로 확인한다」). CP-S S11: 3xx 그대로(`type` preview `default` / Node `basic`) · abort가 헤더 전 · 본문 중 모두 끊음(3,002–3,095 ms) · 이름 해석 실패 = workerd `Error`(TypeError 아님) | **CP-S S11**(CP-5 몫을 앞당김) · ⑨ CP-4 5(실제 구현의 3 s) | **멈춤**: `redirect: 'manual'`인데 3xx를 따라감 · 정지시킨 호출 하나가 정지 시작부터 3,500 ms(3 s + 여유 0.5 s — 헤더 전 정지 실측 3,015–3,095 ms · CP-S) 안에 끊기지 않음(요청 전체가 아니라 호출 하나 기준 — logout처럼 호출이 이어지는 갈래의 거짓 멈춤을 막는다 · 합격선 9 ⑥ — F-14 · G-18). **기록**: 3xx가 `opaqueredirect` · `status` 0으로 옴(호출기가 이미 실패로 본다) · abort가 본문 읽기를 못 끊음(호출기가 이미 덮는다) | 멈춤 → 호출기 판정 보강(시험 먼저). 결과 한 줄을 계약 :80에 적는다(적었다 — §4-2 :80 · D4-7) |
| VD-T092-7 | 어댑터 본문 꼴: `(url, init)` + 문자열 본문이 Next의 fetch 감싸기 · OpenNext를 지나도 `content-length`로 나간다(Node 쪽은 실측 — 비판 B 탐침 P5 · workerd 쪽 = CP-S S4 실측: form 88 B · JSON 57 B 모두 `content-length` · `transfer-encoding` 없음 — NX `dist/server/lib/patch-fetch.js`:674–:691) | **CP-S S-6**(S4 — 닫음) · ⑨ CP-4 2 · 8 | **멈춤**: 상류가 받은 POST에 `content-length`가 없거나 본문 길이 0(합격선 9 ⑦) | 컨트롤러가 어댑터 꼴을 고쳐 다시 잰다 → 그래도면 U-2 |
| VD-T092-8 | 메서드: 표준 일곱 = BFF 404 problem(HEAD는 본문 0 · 부수효과 0) · 표준 밖 = 프레임워크 · 런타임 응답(B 헤더 0 · 상태는 런타임마다 다르다 — F-10 · 판정 R-10 ②를 바꿈) | ⑧ 빌더(E2) · **CP-S S-10**(S7) · ⑨ CP-3 4 | **멈춤**: 계약 행 밖의 표준 메서드가 404 problem이 아님 · HEAD · OPTIONS에서 부수효과(`Set-Cookie` ≥ 1 · 상류 호출 ≥ 1) · 프레임워크 응답에 `Set-Cookie`(합격선 9 ⑧). **기록**: 표준 밖 메서드의 상태(CP-S S7: preview PROPFIND · QUERY · TRACE 400 · 모르는 토큰 501 / `next start` PROPFIND · QUERY · 모르는 토큰 400 · TRACE 500 · TRACK · 소문자 메서드 = Node 파서 400 — 비판 B 탐침 P5) | 멈춤 → 라우트 export 확인. 기록 → 계약 :47 문장(런타임 중립 — §0-5 #20) |
| VD-T092-9 | 7라우트가 gateway 인스턴스 하나를 쓴다(모듈 범위 싱글턴 — `next start`는 실측(비판 B 탐침 P5) · OpenNext preview = CP-S S5 실측: 생성 1) | **CP-S S-7**(S5 — 닫음) · ⑨ CP-4 1 · 3 · 8 | **멈춤**: 라우트마다 따로(합격선 9 ⑨) | `globalThis` 꼴로 바꾼다(C-5 · ad-5 보강 · 시험 먼저) |
| VD-T092-10 | dry-run 크기: T091 기준선(`wrangler versions upload --dry-run`의 `bundle_size` gzip 1,031,825 B = 2.5 MiB의 39.4% — build-notes.md:5952) 대비 증분 · 예산 2,621,440 B 대비 비율(예상 41–48% — 〔브리프 §3-5〕 · 비판 B 추정 40–41% · jose 봉인 · 복호만의 gzip 탐침 10,489 B · CP-S S13 대역 근사: gzip 1,083,050 B = 41.3 % — 탐침 코드 포함) | ⑨ CP-2 3(CP-S S13은 근사) | **질문으로 멈춤**: 80% 초과(U-5). **기록**: 그 밖(게이트는 T093) | U-5 |
| VD-T092-11 | 첫 청크 전 본문 오류의 응답 꼴(OpenNext 원문으로 본 예측 — OAWS `dist/http/openNextResponse.js`:291–:323 · CP-S S14 실측: preview 500(`x-request-id` · `x-content-type-options` 없음 · problem 아님 · 본문 0 — OpenNext `cache-control`만 붙는다 · G-7) · `next start` 응답 없음(연결 닫힘) · 둘째 pull 오류 = 200 + 잘린 본문) | CP-S S14 · ⑨ CP-4 9(선택) | **기록** | gateway는 스트림을 중계하지 않는다(sg-2). 못 재면 사유를 적는다 |
| VD-T092-12 | `next build` 경로 표(정확 집합 — 합격선 6 · F-16) · `typecheck` 사슬(Windows · Linux) · 빌드 뒤 시험 수집 수 불변. CP-S S15(대역 구성): `/api/*` 일곱 ƒ + `/` ƒ · `/_not-found` ○ · `/[lang]` ● 셋 · typecheck exit 0 | ⑧ 빌더 · CP-S S15 · ⑨ CP-2 1 | **멈춤**: 경로 집합이 정확 집합이 아님 · `typecheck` exit ≠ 0 · 수집 수가 변함(합격선 9 ⑩ — 잰다: ⑨ CP-2 1 · 2의 거름 없는 `vitest list` 대조 — build 전 ↔ OpenNext 빌드 뒤 · G-5 · H-3) | 원인 |
| VD-T092-13(r1 — 판정 R-8) | **런타임 층의 상류 헤더**: 어댑터 → Next의 fetch 감싸기 → OpenNext → 런타임을 지난 실제 요청에 무엇이 더해지거나 옮겨지는가. gateway 수준(G8 · iv ④)은 gateway가 만든 `Request`까지만 본다. `next start` 실측(비판 B 탐침 P5 — 측정 전용): 클라이언트 표식은 상류에 0 · 런타임이 더한 이름 = `host` · `connection` · `user-agent` · `accept-encoding` · `accept-language` · `sec-fetch-mode` · (본문이 있으면) `content-length` · (`cache: 'no-store'` GET이면) `cache-control` · `pragma`. workerd 쪽 = CP-S S6 실측: `host` · `cf-worker`(+ 본문이 있으면 `content-length`) · 어댑터 꼴의 `cache: 'no-store'`는 이름을 더하지 않는다(OpenNext `CustomRequest`가 지운다) · 표식 0 · 금지 이름 0(307요청 · 적대 헤더 7개 — 나머지 8개는 ⑨ CP-4 6이 처음 · G-8) | **CP-S S-8**(S6 — 허용 목록 확정) · ⑨ CP-4 6 · 8(정확 대조) | **멈춤**: ① 클라이언트 표식 값이 상류가 받은 헤더 값 · URL · 본문 어디에든 보임 ② 계약 :61이 「옮기지 않는다」고 적은 이름(`cookie` · 표 밖 상류의 `authorization` · `cf-access-*` · `tracestate` · 클라이언트의 `x-csrf-token` · `x-forwarded-host` · `forwarded` · `origin` · `referer`)이 보임 ③ 계약 표의 이름이 빠짐 ④ (⑨에서) CP-S가 확정한 허용 목록 밖의 이름이 보임(합격선 9 ⑪). **기록**: CP-S에서 처음 보는 전송 헤더 이름(①–③에 안 걸리는 것) — 이름을 적고 런타임별 허용 목록을 확정본에서 닫는다(닫았다 — CP-4 6 · §4-2 계약 :61) | 멈춤 → 어댑터가 헤더를 명시적으로 지우거나 덮는다(시험 먼저) → 안 닫히면 U-7. 결과 한 줄을 계약 :61에 적는다 |
| VD-T092-14(r1 — 판정 R-7 · 확정 F-1) | **끊긴 요청**: 클라이언트가 응답 전에 끊겼을 때 핸들러가 남은 상류 호출(`/sessions/revoke` · RFC 7009)을 끝내는가. OpenNext 필수 래퍼가 핸들러 전체를 `ctx.waitUntil`에 올린다(OAWS 4.2.1 `cloudflare-node.js`:90–:93 — 어댑터는 등록하지 않는다 · C-25). CP-S S10(로컬): r1 어댑터(등록 있음) · 등록 없음 · 순수 workerd · `next start` 모두 상류 4/4 · workerd는 `request.signal`을 abort하지 않음 · Node는 함 | **CP-S S-9**(S10 — 닫음) · ⑨ CP-4 7(실제 logout) | **기록**(CP-S 결과로 닫음 — 로컬 workerd가 배포 꼴을 대표하지 못할 수 있다) | 배포 꼴 확인은 T093 M14 인계(§5-2) · OpenNext 판을 올리면 다시 잰다(위험 R-32) |
| VD-T092-15(r1 — 판정 R-6) | **측정 망 조건**: `--network none`에서 OpenNext preview(`wrangler dev`)가 뜨는가 · workerd가 `global_fetch_strictly_public` 아래에서 컨테이너 안 루프백 가짜 상류를 부를 수 있는가(CP-S S9: 떴고 루프백 가짜 상류를 불렀다 · 연결 실패 0 — 닫음) | **CP-S S-2**(S9) | **기록**: 안 되면 사유를 적고 그 단계를 bridge 꼴로 돌린다 — 그때 라이브 호출 0의 보장은 CP-0 치환과 login `Location` 확인(VD-T092-2의 멈춤)이다 | ⑨는 S-2가 정한 꼴(루프백 · `--network none`)을 그대로 쓴다 |
| VD-T092-16(확정 — F-14 · C-26) | **어댑터의 마지막 방어선**: gateway 밖 예외(생성의 동기 예외 · 핸들러 거부)가 프레임워크의 빈 500 대신 계약 꼴 503 problem(B 헤더 · `no-store`)으로 나가는가. CP-S S14: try/catch가 있으면 두 런타임 모두 503 problem(95 B · B 헤더) · 없으면 `x-request-id` · `x-content-type-options` 없음 · problem 아님 · 본문 0인 500(preview는 OpenNext `cache-control`만 붙는다 · G-7) | **CP-S S-11**(S14 — 닫음) · ⑨ CP-4 1 · 5(실제 흐름 · 실패 갈래) | **멈춤**: BFF 라우트의 응답이 프레임워크의 빈 500(`x-request-id` · `x-content-type-options` 없음 · problem 아님 · 본문 0 — preview는 OpenNext `cache-control`만 붙는다)으로 나감(합격선 9 ⑫ · G-7) | 멈춤 → `bffRoute` try/catch · `failClosed` 확인(시험 먼저 — ad-12 · ad-13) |
| VD-T092-a(기존 — t077) | dev 체인 `e2e/revocation.spec.ts`(login → callback → session · proxy → logout `all_devices` → 401) | **T081 뒤**(UD-1을 다시 여쭌 뒤) | — (T092 밖) | T085 설계 |

**브리프 실측 계획 대응**(〔브리프 §3-6〕 M1–M15)

| 브리프 | 이 설계 |
|---|---|
| M1 jose 번들 경로 | VD-T089-5(CP-2 4) |
| M2 헤더 이름 집합 · M3 Set-Cookie 3줄 · 지워지는 세 헤더 | VD-T092-3 |
| M4 첫 pull에서 오류 나는 스트림 | VD-T092-11(선택 · 기록만) |
| M5 비정규 경로 | VD-T092-4 |
| M6 env 원천 | VD-T092-2(E2 · E4 몫 — 브리프가 E3 `next dev`에 둔 몫은 T081 「web 설정 묶음」으로: 판정 R-4) |
| M7 origin | VD-T092-5 |
| M8 workerd fetch | VD-T092-6 |
| M9 본문 CL/TE | VD-T092-7 |
| M10 메서드 | VD-T092-8 |
| M11 인스턴스 공유 | VD-T092-9 |
| M12 번들 증분 | VD-T092-10 |
| M13 동시 refresh | VD-T092-1 |
| M14 엣지(`//` 합침 · `m%65` · 역슬래시 · 비표준 메서드 필터 · `cf-cache-status` · Workers Logs의 Cookie · `x-csrf-token` · `redact_query_string` · `CF_Authorization`) | **T093**(배포 뒤 · 사용자 동석 — §5-2). r1이 더한 M14 항목: 비중계 상류 응답의 실제 꼴(W-20) · 끊긴 요청에서 OpenNext 래퍼 `waitUntil`의 동작(VD-T092-14) · 하위 요청 URL 질의의 관측 노출(〔B-17 ①〕) · absolute-form 요청 줄과 TRACE가 엣지에서 어떻게 되는가(판정 R-10). 확정이 더한 것: 엣지 뒤 요청 origin — 클라이언트 헤더가 origin을 바꾸지 않는가와 Host가 커스텀 도메인뿐인가(U-3) |
| M15 dev 체인(revocation.spec · VD-T085-b · 로그인 흐름 · 동시 refresh의 라이브 캡처) | **T081 뒤**(UD-1을 다시 여쭌 뒤 — §5-2) · `next dev` 초기화와 그 env 원천도 T081 「web 설정 묶음」 |
| (브리프에 없음 — 비판 B · 검증 B) | VD-T092-13(런타임 층의 상류 헤더) · VD-T092-14(끊긴 요청) · VD-T092-15(측정 망 조건) · 프레임워크 응답 셋(VD-T092-4 · 5 · 8에 넣음) · VD-T092-16(어댑터의 마지막 방어선 — 〔VB-4〕 · F-14) |

## 4. 문서 · 계약 · 규칙 보정 목록

### 4-1. 지금(T092 커밋 — 표식 「T092 보정 <날짜>」)

- `<날짜>` = 커밋 ③ 날짜다. 계약 · 규칙 문장은 「계약 선적용」(D13 — 빌더 조각 전)에서 작업 트리에 먼저 적는다. 날짜는 계약(한국어) 문장에만 넣고 규칙(영어) 문장은 「(T092)」 꼴이다(t091 선례). 실측 결과가 드는 문장 가운데 CP-S가 닫은 것(VD-T089-5 · VD-T092-6 · VD-T092-8 · VD-T092-13과 접는 꼴의 사실 — F-19 · F-10 · F-12)은 이 초안에 결과를 적었다(Ⓒ에서 그대로 적는다). 남은 `<결과 한 줄>` 자리(:45의 VD-T092-4 — 실제 구현의 결과)는 ⑪에서 채운다.
- **선적용 전에 사용자에게 알린다**(판정 R-3): Ⓒ는 설계 확정 보고에서 §0-5 표를 보이고 이견을 처리한 **뒤**에 한다. 「남는 선택」(§0-5 #11)에서 대안이 골라지면 §4-2의 :23 행 · gw-cb-7 · bm-6을 그 뜻으로 고친 뒤 선적용한다.
- 표지 관례: 제자리에서 고치는 곳에도 빠짐없이 「T092 보정 <날짜>」를 단다 — r0에서 표지가 빠졌던 두 곳(:16의 「출력 가능 ASCII」 풀이 · :45의 「VD는 T076 · T093」)을 포함한다(〔A-8 ②〕).

| 파일 | 고칠 것 | 커밋 |
|---|---|---|
| `specs/003-platform-foundation/design/t092-design.md`(새) · `design/build-notes.md` | 이 설계 확정본 · 「## T092」 절 | ① · ③ |
| `.claude/settings.json` | deny 두 줄(Q8 — 작업 트리에 이미 있다) | ① |
| `apps/web/package.json` · `pnpm-lock.yaml` · `apps/web/tests/config.test.ts`(pk-3) | D3 | ② |
| `specs/003-platform-foundation/contracts/bff-api.md` | §4-2 「계약」 표 전부(:11 · :13 · :15 · :16 · :23 · :25 · :31 · :39 · :40 · :41 · :44 · :45 · :47 · :49 · :55 · :57 · :61 · :74 · :78 · :80 + 새 불릿 · :100 · :123 · :128 · :129 · :136) | ③(선적용) |
| `.claude/rules/web.md` + `docs/kr/rules/web_kr.md` | §4-2 「규칙」 표(:16 · :21 · :23 · :24 · :25 · :28 · :31 · :35 · :42 · :43 · :44 + 새 불릿). KR은 ⑪에서 첫 줄 `> translation-pending (YYYY-MM-DD) — …` 목록에 항목을 덧붙인다(날짜는 그대로 — `tests/agents/agent-layer.tests.ps1`의 `mirror-rules-web-2` 꼴) | ③(선적용) |
| `specs/003-platform-foundation/contracts/hostnames-and-access.md` | :109 `x-request-id: <ulid>` → UUID(W-17) | ③ |
| `docs/runbooks/vault-unseal.md` | :354 행에 한 문장(W-1) | ③ |
| `apps/web/src/lib/__tests__/fake-upstream.ts` · `apps/web/src/lib/gateway.test.ts` · cfg pk-2 · `package.json` `scripts.typecheck` | D8 ① ② ④ | ③ |
| `apps/web/app/api/**` · `src/lib/gateway.ts` · `src/lib/bff/**` · `src/lib/bff-adapter.ts` · `tests/bff-*.test.ts` 다섯 · `tests/helpers/**` | 빌더 조각 ①–⑦ | ③ |
| `apps/web/next.config.ts` | 주석 둘(jose 근거 · 형 검사 — §4-2 · 코드 줄 변경 0 · dev 초기화 0) — 컨트롤러 ⑪ | ③ |
| `tests/run-all.ps1` | `1b2a8. web-scaffold` 명령 · 머리 주석(§4-2) | ③ |
| `AGENTS.md` + `docs/kr/AGENTS_kr.md` | :56 · :58 · :59(KR :56 · :58 · :59) — §4-2 | ③ |
| 학습 로그 · tasks.md | `content/tmp/003-t092/<날짜>.md` · :247 tick | ③ |

**고치지 않는 것**
- spec · plan · tasks 문면(tick만) · ADR 0004 · 0011 본문 · t086 · t091 설계 · T087 시험 · `e2e/**` · `e2e/README.md` · `.claude/rules/e2e.md`(「until T091」 문구는 T093 — t091 §4-3 그대로)
- `apps/web/wrangler.jsonc`(Q7) · cfg wc-1–wc-8 · 계약 :9의 `www.` 표기(T094 인계) · 계약 :134 · 규칙 :15의 「허용 의존성 … `ulid`」(C-21)
- `CLAUDE.md`(Active Technologies · Recent Changes는 `/finish`)

### 4-2. 새 문장 원문 초안

**계약 `contracts/bff-api.md`**(「→」 = 그 자리를 바꾼다 · 「+」 = 그 줄 끝 또는 지정한 곳에 덧붙인다)

| 자리 | 초안 |
|---|---|
| :11 로컬 행 끝 칸(C-12 · 판정 R-4 · R-14 — 문구만) | 「로컬 `.dev.vars`」 → 「로컬 `apps/web/.dev.vars`(gitignore — 파일 이름 규칙은 아래 Workers Secrets 불릿의 로컬 비밀 문장. `next dev`가 이 파일과 wrangler `env.preview`의 vars를 읽게 하는 dev 초기화는 T081이 넣는다 — 그때까지 로컬 `next dev`의 BFF는 설정 무효다 · T092 보정 <날짜>)」 |
| :13 +(Q1 · C-12 · 〔A-8〕 · 〔A-9〕) | 「투입은 그 Worker의 첫 배포 뒤 운영자 블록에서 한다(T093 · `WEB_BFF_CLIENT_SECRET`은 T081 뒤) — Worker가 없을 때 `wrangler secret put`은 빈 Worker를 만들고 `--env`를 빼면 prod Worker로 가므로(wrangler 4.168.0 소스 판독), 대상이 있는지 먼저 확인하고 `--env`를 늘 적는다. 로컬 비밀은 `apps/web/.dev.vars` 하나에만 둔다 — 환경을 고르면 wrangler가 `.dev.vars.<env>`가 있을 때 그것 하나만 읽어 이 파일을 가리고(두 파일을 합치지 않는다), 둘 다 없으면 `.env` · `.env.*`를 읽으며, 읽은 값은 wrangler `vars`의 같은 이름을 덮으므로(wrangler 4.168.0 소스 판독 · T092 로컬 실측) `.dev.vars.<env>`는 두지 않는다. 저장소 루트 · `apps/web`에 `.env` · `.env.*`를 만들지 않는다(Next가 `process.env`에 싣고 OpenNext가 그 값을 Worker 번들 · 소스맵에 컴파일한다 · T092 보정 <날짜>).」 |
| :15 +(Q7) | 「`WEB_BFF_CLIENT_ID`의 값과 wrangler `vars` 등록은 T081(provider 생성)에서 한다 — 그때까지 배포 · 로컬 BFF는 설정 무효다(T092 보정 <날짜>).」 |
| :15 +(U-3 — `redirect_uri` 문장 뒤) | 「요청 URL의 origin은 런타임이 라우팅된 호스트로 만든다 — 운영은 이 Worker의 커스텀 도메인뿐이다(`workers_dev` · `preview_urls` false — `apps/web/wrangler.jsonc` · T091 시험 wc-6 · 커스텀 도메인 = OpenTofu `infra/cloudflare/workers.tf` · 엣지 뒤 확인 = T093 M14). 마지막 방어선은 Authentik에 등록한 주소다(redirect · post-logout — T080 · 사용자 결정 2026-12-01 · T092 보정 <날짜>).」 |
| :16(C-9 · C-19 v · Q5 h · C-28) | 「`SESSION_ENCRYPTION_KEY` = 16진 64자(→ 32바이트 · 생성 `openssl rand -hex 32` — T084 런북)」 → 「`SESSION_ENCRYPTION_KEY` = 16진 64자(대소문자 무관 · → 32바이트 · 생성 `openssl rand -hex 32` — T084 런북 · T092 보정 <날짜>)」 · 「비지 않은 출력 가능 ASCII」 → 「비지 않은 출력 가능 ASCII(`!`–`~` — 공백 · 줄바꿈 없음 · T092 보정 <날짜>)」(〔A-8 ②〕 — 제자리 고침에도 표지) · 끝에 + 「설정 무효를 보면 어댑터가 요청 줄과 따로 무효 이름만 한 줄 남긴다 — 무효 이름의 집합이 그 isolate에서 처음일 때 한 번(§로그 · 마스킹 · T092 보정 <날짜>).」 |
| :23(C-19 r) | 「`email` · `name`은 ID 토큰에 있을 때만 싣는다」 → 「`email` · `name`은 ID 토큰에 비지 않은 문자열로 있을 때만 싣는다(T092 보정 <날짜>)」 |
| :25(판정 R-2 · C-19 k) | 「login이 싣고 callback이 성공 · 실패 모두 지운다」 → 「login이 싣고 callback이 계약 메서드(`GET`) 요청의 성공 · 실패 모두에서 지운다 — 메서드 404는 지우지 않는다(T092 보정 <날짜>)」 |
| :31(C-19 m) | 「`__Host-jt_csrf`는 16진 32자이고」 → 「`__Host-jt_csrf`는 소문자 16진 32자이고(대문자 · 같은 이름 둘 이상이면 없는 것과 같다 · T092 보정 <날짜>)」 |
| :39 +(Q6) | 「정확한 scope 문자열은 T081 실측(VD-T089-4) 뒤 확정한다 — 그때까지 정본은 gateway의 scope 상수(`apps/web/src/lib/gateway.ts`의 `AUTHORIZE_SCOPE`)다(T092 보정 <날짜>).」 |
| :40(Q5 a · C-23 · 〔A-8 ①〕) | 「(코드 교환 4xx의 응답은 T092가 §오류 형식 슬러그 안에서 정한다 · T070 r6 마감)」 → 「코드 교환 4xx는 둘로 가른다 — 상태가 400이고 본문 JSON의 `error`가 글자 그대로 `invalid_grant`면 400 `invalid_state`(세션 쿠키 0 — 다시 로그인하면 풀린다), 그 밖의 4xx(다른 상태에 실린 같은 문자열 포함)는 503 `upstream_unavailable`이다. RFC 6749 §5.2 · RFC 7636 §4.6대로라면 `invalid_grant`는 만료 · 재사용된 code만이 아니라 인가 요청과 다른 `redirect_uri` · PKCE 검증 실패에서도 난다(Authentik 실측 = T081) — 요청 로그에서 `route` = `/api/auth/callback` · `status` 400 · `upstream` = `authentik`인 줄이 되풀이되면 그 설정을 먼저 본다(그 밖의 callback 400은 상류 호출 전이라 `upstream`이 `null`이다 · T092 보정 <날짜> — 이전 문구 「T092가 정한다」를 닫는다)」 |
| :40(판정 R-2 · C-19 k — pkce 삭제 문장) | 「어느 결과든 `__Host-jt_pkce`를 지운다(T089 보정 2026-11-24).」 → 「계약 메서드(`GET`) 요청은 어느 결과든 — 최종 방어선의 503 포함 — `__Host-jt_pkce`를 지운다(T089 보정 2026-11-24 · 메서드 404는 지우지 않는다 — T092 보정 <날짜>).」 |
| :40 +(Q5 b — `state` 검증 문장 뒤) | 「`state` 검증을 통과해도 질의에 `error`가 있거나 `code`가 없거나(빈 값 포함) `code` · `state`가 둘 이상이면 400 `invalid_state`다(토큰 호출 0 · T092 보정 <날짜>).」 |
| :40(C-19 r — 200 본문 꼴 목록 · ID 토큰) | 꼴 목록에 「`refresh_token`이 비지 않은 문자열이 아님」을 더한다 · 「`aud` ∋ `WEB_BFF_CLIENT_ID`」 → 「`aud`(문자열 또는 문자열 배열) ∋ `WEB_BFF_CLIENT_ID`」(T092 보정 <날짜>) |
| :41 +(C-19 l · 판정 R-1 — 본문 넷 문장 뒤) | 「본문은 원문 바이트로 판정한다 — 0바이트면 「없음」이고, 그 밖에는 본문 전체가 토큰 `{` · `"all_devices"` · `:` · `true` 또는 `false` · `}`와 토큰 **사이**와 본문 앞뒤의 JSON 공백(space · tab · LF · CR)만으로 된 세 꼴(`{}` · `{"all_devices":false}` · `{"all_devices":true}`) 가운데 하나여야 한다. 토큰 안의 공백(`tr ue`) · 중복 키 · 이스케이프된 키 · BOM · 비ASCII 바이트 · 뒤에 붙은 글자 · 공백만 있는 본문 · 1,024바이트 초과 · 읽다 난 오류(스트림 오류 · 끊김)는 그 밖(400)이고, 「모든 기기」는 그 자리에 낱말 `true`가 있을 때뿐이다(T092 보정 <날짜>).」 |
| :41 +(C-25 · 판정 R-7 → F-1 · G-9 — 「실패 갈래」 문장 뒤) | 「배포 Worker에서는 브라우저가 응답 전에 연결을 끊어도 BFF가 시작한 처리가 끝까지 돈다 — OpenNext의 `cloudflare-node` 래퍼(필수 — `open-next.config.ts`에 설정 검사를 끄는 `cloudflare.dangerousDisableConfigValidation`을 두지 않고 래퍼 키를 덮지 않는다)가 핸들러 전체를 런타임의 `waitUntil`에 올린다(최대 30 s ≥ logout의 상류 호출 최대 15 s · 로컬 실측 T092 · 배포 꼴 확인 = T093). 끊긴 브라우저에는 그 응답(쿠키 삭제 · `x-end-session-url` · 회전 쿠키)이 닿지 않는다(T092 보정 <날짜>).」 |
| :41(U-3 · G-2 · H-1 · 〔VFB-2〕 · 〔VFA-2〕 · 〔VXA-1〕 — `post_logout_redirect_uri` 문장 뒤의 「오지 않는다」 문장과 U-3 문장을 하나로) | 「클라이언트 입력 · 요청 헤더(`host` · `forwarded` · `x-forwarded-host` · `origin` · `referer` 포함) · 상류 응답 헤더에서 오지 않는다.」 → 「이 주소(그 origin 포함)를 만들 때 BFF 코드는 요청 헤더(`host` · `forwarded` · `x-forwarded-host` · `origin` · `referer` 포함) · 클라이언트 입력 · 상류 응답 헤더를 읽지 않는다 — 요청 URL의 origin은 런타임이 라우팅된 호스트로 만든다(§Worker · 환경의 `redirect_uri` 문장과 같다 · 로컬 preview는 클라이언트 `Host`를 그대로 쓴다 — 기록 · 사용자 결정 U-3 (A) 2026-12-01 · T092 보정 <날짜>).」 |
| :41(Q4) | 「**클라이언트 규약**(T091 · T092)」 → 「**클라이언트 규약**(로그인 · 로그아웃 UI가 생기는 과제 — SP-2 등 · T092는 BFF 라우트만 만든다 · T092 보정 <날짜>)」 |
| :44 +(C-19 q) | 「상류 응답의 미디어 타입이 `application/json`이 아니어도 503이다. `checks` 항목은 `status`가 `ok` · `fail`이고 `latency_ms`가 0 이상의 유한한 수일 때만 옮기고, `checks`가 객체가 아니면 `{}`다(T092 보정 <날짜>).」 |
| :45(Q5 c) | 「프록시 안의 refresh가 `invalid_grant`일 때의 응답은 T092가 정한다(권고 503 · 쿠키 유지).」 → 「프록시 안의 refresh가 실패하면(`invalid_grant` · 그 밖의 4xx · 5xx · 3xx · 시간 초과 · 응답 꼴 오류 모두) 503 `upstream_unavailable`이다 — `Set-Cookie` 0(쿠키 유지 — 다른 isolate의 회전 경합이면 먼저 도착한 새 쿠키를 지우지 않는다) · 교환 0 · pod 호출 0(T092 보정 <날짜> — 이전 문구 「T092가 정한다」를 닫는다).」 |
| :45 +(C-19 n — 회전 쿠키 문장 뒤) | 「들어온 `__Host-jt_csrf`가 유효 꼴이 아니면 회전 응답의 CSRF는 새 값이다(T092 보정 <날짜>).」 |
| :45 +(C-19 p · o · 판정 R-2 — 중계 문장 뒤) | 「미디어 타입은 매개 변수를 뺀 값을 대소문자 없이 정확히 비교한다(`application/jsonx` · `text/json`은 그 밖이다) · `content-type`은 원문 그대로 옮긴다 · 본문을 실을 수 없는 상태 204 · 205는 미디어 타입이 무엇이든 그 밖이다(503 — 내부 refresh가 회전했으면 새 쿠키를 싣는다) · 본문은 1 MiB까지다(§하류 호출 규약 · T092 보정 <날짜>).」 |
| :45(Q5 j — 네 곳) | 「그 응답들의 실제 꼴은 VD T092」 → 「그 응답들의 실제 꼴은 배포 뒤 T093이 잰다(T092는 로컬 가짜 상류로 갈래만 확인했다 — T092 보정 <날짜>)」 · 「VD는 T076 · T092」 → 「VD는 T076 · T093(T092 보정 <날짜>)」(〔A-8 ②〕 — 제자리 고침에도 표지) · 「(T092는 상태 · `Location` 꼴 · 상류 호출 수 · 상류 질의를 함께 잰다 · T070 r6 마감)」 → 「(로컬 실측 T092 VD-T092-4: `<결과 한 줄>` · 엣지 몫은 T093 · T092 보정 <날짜>)」 · 「(T092가 꼴을 검사한다 · T070 r6)」 → 「(gateway `validateEnv`가 검사한다 · T092 보정 <날짜>)」 |
| :45 +(F-12 — 「URL 파서나 엣지가 접는 꼴」 문장의 목록) | 「접는 꼴에는 점 세그먼트(`..` · `%2e%2e` · `%2e` — 대소문자 무관 · 두 런타임)와 가운데 역슬래시(→ `/` — Workers 런타임 · `next start`는 308)가 든다 — 접힌 요청은 정규 경로 요청으로 핸들러에 닿는다(로컬 실측 T092 CP-S · T092 보정 <날짜>).」 |
| :45(G-1 · 〔VFB-1〕 — 프레임워크 리디렉션 문장) | 「`Location`이 「같은 origin 경로」(표 아래 정의)면 이 규칙을 만족한다」 → 「`Location`이 같은 origin을 가리키면 이 규칙을 만족한다 — `Location`은 디코딩하지 않은 값을 요청 URL에 대해 WHATWG로 해석해 판정하고, origin이 같고 pathname이 `//`로 시작하지 않으면 만족이다(표 아래 「같은 origin 경로」의 퍼센트 디코딩 뒤 글자 검사는 `return_to`에만 쓴다 — 브라우저는 `Location`의 `%5C`를 풀지 않는다 · T092 보정 <날짜>)」 |
| :47 +(Q5 d · C-19 k · F-10 — 판정 R-10 ②를 바꿈) | 「일곱 라우트의 파일은 표준 메서드 일곱(GET · HEAD · OPTIONS · POST · PUT · PATCH · DELETE)을 모두 같은 핸들러로 받고, 위 표의 메서드가 아니면 404 `not_found`로 답한다(상류 0 · `Set-Cookie` 0 · 설정이 무효여도 먼저) — HEAD가 GET 핸들러를 타서 쿠키 설정 · 코드 교환 · 상류 호출을 일으키지 않게. 표준 일곱 밖 메서드와 프레임워크 · 런타임이 핸들러 앞에서 답하는 응답(어느 라우트에도 맞지 않는 `/api/*` · 빈 캐치올 · 끝 슬래시 · 겹친 슬래시 308 · 캐치올 자리의 깨진 퍼센트 500)은 BFF 응답 밖이다 — 상류 호출 0 · `Set-Cookie` 0이고 §하류 호출 규약의 공통 응답 헤더는 붙지 않으며, 상태는 런타임마다 다르다(로컬 실측 T092: 표준 밖 메서드는 Workers 런타임에서 PROPFIND · QUERY · TRACE 400 · 모르는 메서드 501, `next start`에서 400 · TRACE 500 · T092 보정 <날짜>).」 |
| :49 +(C-19 k) | 「모든 라우트에서 메서드 판정이 아래 순서보다 먼저다(T092 보정 <날짜>).」 |
| :55(G-1 — 「같은 origin 경로」 머리 괄호 · :45 새 문장과 맞춤) | 「(`return_to` · 프레임워크 리디렉션 `Location`이 함께 쓰는 정의 · T070 r6 마감)」 → 「(`return_to`의 정의 · T070 r6 마감 — 프레임워크 리디렉션 `Location`은 프록시 행의 판정(디코딩하지 않은 값의 WHATWG 해석)을 따른다 · T092 보정 <날짜>)」 |
| :57 끝(Q4) | 「(T091 · T092)」 → 「(UI가 생기는 과제 — T092 보정 <날짜>)」 |
| :61 +(판정 R-8 — 「정확히 아래 집합이다(…)」 문장 뒤) | 「이 집합은 BFF 코드(gateway)가 만드는 요청 기준이다 — 실행 환경(Next의 fetch 감싸기 · OpenNext · Workers 런타임)이 스스로 붙이는 전송 헤더(로컬 실측 T092 VD-T092-13: Workers 런타임 = `host` · `cf-worker`(+ 본문이 있으면 `content-length`) / `next start` = `host` · `connection` · `user-agent` · `accept-encoding` · `accept-language` · `sec-fetch-mode`(+ `content-length` · `cache: "no-store"`면 `cache-control` · `pragma`) · 운영 엣지가 더하는 이름은 T093)는 별개이고, 클라이언트 요청 헤더의 값이 어느 상류에도 닿지 않는다는 점은 실행 환경을 지난 뒤에도 같다(T092 보정 <날짜>).」 |
| :74(Q5 e · G-14 · 〔VFB-10〕) | 「모든 BFF 응답에 `cache-control: no-store` · …」 → 「모든 BFF 응답에 `cache-control`(값에 `no-store`를 담는다 — gateway는 정확히 `no-store`를 싣고, 배포 Worker에서는 OpenNext가 404 · 500 응답의 값을 `private, no-cache, no-store, max-age=0, must-revalidate`로 바꾸며 그 밖 상태는 그대로다(로컬 실측 + 소스 판독 — `@opennextjs/aws` 4.2.1 `dist/utils/cacheHeaders.js`:34 · T092) · T092 보정 <날짜>) · …」 + 그 불릿 끝에 「실행 환경이 붙이는 것은 별개다 — Next가 모든 BFF 응답에 `vary`(라우터 헤더 넷)를 붙이고, 응답은 `content-length` 없이 청크로 나가며, 요청이 받으면 gzip으로 압축된다(로컬 preview의 BFF 404 problem 한 꼴은 압축되지 않았다 — 기록 · 로컬 실측 T092 · T092 보정 <날짜>).」(H-8 — 계약 인용문에는 설계 판정 id를 싣지 않는다) |
| :78(Q5 f · C-19 s) | 「이 fetch는 `cache: "no-store"`이고」 → 「이 fetch는 `cache: "no-store"`이고(gateway가 만드는 요청의 값이다 — 배포 Worker에서는 OpenNext가 fetch · Request의 `cache` 옵션을 지워 효력이 없다. 그때의 방어선은 pod의 `Cache-Control: no-store`와 m2m 호스트를 덮는 존 Cache Rule 0이다 · T092 보정 <날짜>)」 · 「결과를 **2 s** 캐시한다」 → 「결과(active · inactive 판정 모두 — 판정 아님은 저장하지 않는다 · T092 보정 <날짜>)를 **2 s** 캐시한다」 |
| :80(Q5 j · F-19) | 「(Workers 런타임 동작은 T092가 로컬 서버로 확인한다)」 → 「(Workers 런타임 동작 = T092 VD-T092-6 로컬 workerd 실측: `redirect: "manual"`은 3xx를 그대로 돌려준다 · 3 s abort는 헤더 전 정지와 본문 중 정지를 모두 끊는다 · 이름 해석 실패는 `TypeError`가 아닌 `Error`로 던진다 — gateway는 fetch 예외를 종류로 가르지 않는다 · T092 보정 <날짜>)」 |
| :80 뒤 새 불릿(C-19 o) | 「- 상류 응답 본문은 1 MiB(1,048,576바이트)까지만 읽는다 — 넘으면 그 호출은 응답 꼴 오류다(시간 초과와 같은 갈래 · T092 보정 <날짜>).」 |
| :100(H-6 · 〔VXA-6〕 — 이미지 로더 끝 문장 · :55 머리와 맞춤) | 「위 「같은 origin 경로」 정의(`return_to` · `Location` — 퍼센트 디코딩 · 2,048자 상한)와 다르다(T091 보정 2026-12-01).」 → 「위 「같은 origin 경로」 정의(`return_to`와 callback 302 `Location` — 퍼센트 디코딩 · 2,048자 상한)와 다르다(T091 보정 2026-12-01 · T092 보정 <날짜>).」 |
| :123 +(C-19 t · C-26 · 판정 R-2 · R-14) | 「핸들러가 예기치 못한 예외를 만나면 503 `upstream_unavailable`로 답하고 로그 한 줄(`level` `error`)을 남긴다. 쿠키는 그 라우트가 실패할 때의 꼴을 따른다 — callback(계약 메서드 요청) = `__Host-jt_pkce` 삭제 · logout(쿠키 · CSRF · body 검사를 통과한 뒤) = 두 쿠키 삭제 + (`AUTHENTIK_ISSUER` · `WEB_BFF_CLIENT_ID`가 유효하면) `x-end-session-url` · 그 요청에서 refresh(refresh 라우트 · 프록시 안의 refresh)가 이미 회전했으면(logout 밖) 새 `__Host-jt_session` · `__Host-jt_csrf` · 그 밖은 `Set-Cookie` 0. gateway 밖(어댑터)에서 난 예외도 같은 503 problem(`detail` 없음 · 공통 응답 헤더 · 요청 로그 한 줄)으로 답하고 쿠키는 싣지 않는다. 이 응답에 닿으면 결함이다 — 상류 장애와 같은 슬러그로 보인다(T092 보정 <날짜>).」 |
| :128 +(Q5 h · C-28 — 「키는 정확히 이 9개다」 문장 뒤) | 「예외는 하나다: 설정 무효를 보면 어댑터가 요청 줄과 따로 한 줄을 남긴다 — 키 정확히 `ts` · `level`(`error`) · `event`(`bff_config_invalid`) · `invalid`(무효 env 이름의 정렬된 배열 — 값 0) · 무효 이름의 집합이 그 isolate에서 처음일 때 한 번(집합이 달라지면 다시 한 줄 · T092 보정 <날짜>).」 |
| :129 끝(Q5 i) | 「`sub`는 해시로만.」 → 「원문 `sub`는 싣지 않는다 — 요청 줄 9키에는 `sub` 칸이 없다(해시한 `sub`도 싣지 않는다 · T092 보정 <날짜>).」 |
| :136(C-12 — VD-T089-5 뒤 확정) | 「OpenNext의 workerd 가이드가 `jose`처럼 workerd 조건부 export를 가진 패키지를 여기에 넣도록 명시하고 있고, 이 설정은 Next의 서버 번들러만 건너뛰게 할 뿐 **OpenNext의 esbuild 단계가 `jose`를 Worker 번들에 그대로 포함**한다」 → 「OpenNext의 workerd 안내가 `jose`를 이 키에 넣을 패키지 목록에 둔다. jose 6.x는 exports에 `workerd` 조건이 없는 webapi 단일 빌드라 어느 번들러가 묶어도 같은 파일이 들어간다 — 이 키는 Next 서버 번들러가 `jose`를 외부 import로 남기게 할 뿐이고, **OpenNext의 esbuild 단계가 그 import를 풀어 `jose`를 Worker 번들에 포함**한다(T092 VD-T089-5 실측: Turbopack은 jose를 외부 이름 `jose-<hash>`로 남기고 `.next/node_modules`의 링크로 풀며, OpenNext esbuild가 그 링크를 따라 jose `dist/webapi`를 서버 함수 번들에 넣는다 — 업로드는 `worker.js` 하나이고 외부 jose import는 0이며 workerd에서 봉인 왕복이 된다 · T092 보정 <날짜>)」 — 뒤 문장(「external은 실행 실패」는 이 조합에서 성립하지 않는다 · 주석으로 남긴다)은 그대로 |

**규칙 `.claude/rules/web.md`**(영어 — 「(T092)」 꼴)

| 자리 | 초안 |
|---|---|
| :16(C-12) | "OpenNext's workerd guidance puts packages with workerd conditional exports there; the setting only makes Next's server bundler skip `jose`, while OpenNext's esbuild step still inlines it into the Worker bundle" → "OpenNext's workerd guidance lists `jose` for this key; `jose` 6.x ships a single webapi build with no `workerd` export condition, so the key only makes Next's server bundler leave `jose` as an external import, and OpenNext's esbuild step resolves that import and inlines it into the Worker bundle (measured in T092: Turbopack leaves an external `jose-<hash>` resolved through a `.next/node_modules` link, and the uploaded `worker.js` carries jose's webapi build with no external import)" — 앞뒤 문장(유지 · 주석 · NEVER remove)은 그대로 |
| :21 +(Q5 d · C-19 k · F-10 — 판정 R-10 ②를 바꿈) | "Each route file exports all seven standard methods bound to the same handler and answers 404 `not_found` (no upstream call, no `Set-Cookie`, checked before the configuration) for a method outside its contract row — HEAD included, so that the framework's HEAD-via-GET fallback cannot set cookies, exchange a code, or call upstream. A non-standard method and the responses the framework or the runtime produces before the handler (an unmatched `/api/*` path or an empty catch-all, the trailing- or duplicate-slash 308, the 500 for a malformed percent escape in the catch-all) are outside the BFF response contract: no upstream call, no `Set-Cookie`, no common headers, and the status differs by runtime (T092)." |
| :23 +(Q5 c · C-19 p · o · 판정 R-2) | "Media types are compared exactly, ignoring case and parameters, and the upstream `content-type` is relayed verbatim; a 204 or 205, which cannot carry a body, is never relayed whatever its media type (503, with the rotated cookies if the internal refresh rotated them); an upstream body over 1 MiB is a malformed response. A failed internal refresh in the proxy — an `invalid_grant` included — is 503 `upstream_unavailable` with no `Set-Cookie`, no exchange and no pod call (T092)." |
| :24(G-1 · 〔VFB-1〕 — 프레임워크 리디렉션 `Location`) | "and its `Location` is a same-origin path (defined in the `return_to` rule below)" → "and its `Location`, resolved undecoded with the WHATWG URL parser against the request URL, keeps the request origin and a pathname that does not start with `//` (the percent-decoded checks of the same-origin-path rule below apply to `return_to` only — browsers do not decode `%5C` in a `Location`) (T092)" |
| :25(G-1 — 같은 뜻으로 맞춤) | "`return_to` (returnTo) and a framework-redirect `Location` must be a same-origin path:" → "`return_to` (returnTo) must be a same-origin path (a framework-redirect `Location` is judged by the proxy-variant rule above instead) (T092):" |
| :28(Q5 g) | "Upstream fetches (pod and Authentik) use a 3 s `AbortController` timeout with no retry; timeout → 503 `upstream_unavailable`." → "Upstream fetches (pod and Authentik) use a 3 s `AbortController` timeout with no retry; timeout → 503 `upstream_unavailable` — except the RFC 7009 revoke inside an inactive-session branch, whose timeout or failure still proceeds to the cookie deletion and that route's inactive response (T092)." |
| :31 +(Q5 a · b · C-19 l · 판정 R-1) | "A code-exchange 400 whose `error` is exactly `invalid_grant` is 400 `invalid_state`, and any other code-exchange 4xx is 503. A callback carrying an `error` parameter, no or empty `code`, or a duplicated `code` or `state` is 400 `invalid_state` with no token call. The logout body is judged on its raw bytes: zero bytes is no body; otherwise the whole body must be one of `{}`, `{"all_devices":false}` or `{"all_devices":true}` with JSON whitespace (space, tab, LF, CR) allowed only between the tokens and around the body — whitespace inside a token, a duplicated or escaped key, a BOM, a non-ASCII byte, trailing text, a whitespace-only body, more than 1,024 bytes, or a body that fails to read (stream error, disconnect) is 400, and only a literal `true` in that place means all devices (T092)." |
| :31(U-3 · G-2 · H-1 · 〔VFB-2〕 · 〔VXA-1〕 — end-session URL 문장) | "never derived from client input, a request header or an upstream header." → "never derived from client input, a request header or an upstream header — for this URL the BFF reads only `request.url`; the runtime builds its origin from the routed host (T092)." |
| :35(판정 R-2 · C-19 k) | "`__Host-jt_pkce` (`Path=/`, `Max-Age=300`) is set by login and deleted by callback on every outcome." → "`__Host-jt_pkce` (`Path=/`, `Max-Age=300`) is set by login and deleted by callback on every outcome of a request with the contract method (`GET`); the method 404 deletes nothing (T092)." |
| :42 +(Q5 h · C-28 · 〔A-7〕) | "Each request logs exactly one such line. The one exception is the adapter's separate `bff_config_invalid` line — exactly `ts`, `level` (`error`), `event` and `invalid` (the sorted invalid env names, never their values) — written the first time a given set of invalid names is seen in an isolate (T092)." |
| :43(Q5 i) | "`sub` appears only hashed." → "The raw `sub` is never logged — the nine-key request line has no `sub` field, hashed or not (T092)." |
| :44 +(C-12 · 〔A-9〕) | "Local secrets live only in `apps/web/.dev.vars` (gitignored); keep no `.dev.vars.<env>` file — when an environment is selected, wrangler reads only `.dev.vars.<env>` if it exists (the files are never merged), falls back to `.env` files when neither exists, and the loaded values override same-named `vars`. NEVER create `.env` or `.env.*` files in `apps/web` or the repository root: Next loads them into `process.env` and OpenNext compiles their values into the Worker bundle and its source map (T092)." |
| 「BFF contract」 끝 새 불릿(C-4 · C-16 · C-17 · G-9) | "- Route files only delegate: one import (the adapter), `export const dynamic = 'force-dynamic'`, and the seven method exports. `src/lib/bff-adapter.ts` is the only BFF file that touches the runtime (`getCloudflareContext`, the global `fetch`, `console`, the clock); `src/lib/gateway.ts` and `src/lib/bff/**` reach the outside only through the injected dependencies and build every downstream request in one place. The adapter calls upstream as `fetch(url, init)` with a string body and a fresh `init` object per call — NEVER `fetch(request)`: Next re-assembles a `Request` into a chunked stream that the WSGI pods read as an empty body, and OpenNext mutates the `init` it receives. The gateway never relays an upstream body as a stream. OpenNext's required `cloudflare-node` wrapper puts the whole handler under `ctx.waitUntil`, so a client disconnect does not cut a logout short (measured locally; the deployed behavior is confirmed in T093; the `waitUntil` limit of 30 s covers the logout's 15 s of upstream calls) — the adapter does not register it again, and `open-next.config.ts` never sets `cloudflare.dangerousDisableConfigValidation` or overrides the wrapper key (the flag turns the wrapper requirement into a warning, after which an overridden wrapper key takes effect). The adapter answers an exception that escapes the gateway with the contract's 503 problem — common headers, one log line, no `Set-Cookie`, never the error text (T092)." |

- **`docs/kr/rules/web_kr.md`** 첫 줄(`> translation-pending (2026-11-06) — …` — 날짜 그대로)에 덧붙일 항목: 「jose 근거 문구(webapi 단일 빌드 · 실측 번들 경로) · 일곱 메서드 export와 계약 행 밖 404 · 표준 밖 메서드와 프레임워크 · 런타임 응답은 BFF 응답 밖(상태는 런타임마다 다르다) · 프록시 미디어 타입 정확 비교 · 204 · 205 비중계 · 본문 1 MiB · 프록시 내부 refresh 실패 503 · 시간 초과 문구의 RFC 7009 예외 · 코드 교환 `invalid_grant` 400 · callback `error` · 없거나 빈 `code` · `state` 판정 · logout 본문 문법(원문 바이트 · 토큰 사이와 본문 앞뒤 JSON 공백만 · 읽기 오류 400) · pkce 삭제는 계약 메서드 요청 · 설정 무효 한 줄(무효 이름 집합마다) · `sub` 문구 · 로컬 비밀 `.dev.vars`만(`.dev.vars.<env>` 두지 않음 · 합치지 않음 · `.env*` 대체 · vars 덮음) · `.env*` 금지 · 프레임워크 리디렉션 `Location` 판정(디코딩하지 않은 값의 WHATWG 해석 — 퍼센트 디코딩 뒤 글자 검사는 `return_to`만) · end-session URL의 origin(이 주소를 만들 때 BFF는 `request.url`만 읽고 origin은 런타임이 라우팅된 호스트로 만든다) · 라우트 · 어댑터 · gateway의 경계(끊김에도 logout이 끝나는 까닭 = OpenNext 래퍼 · 래퍼 강제를 푸는 플래그와 그 뒤 래퍼를 바꾸는 설정 금지 · 어댑터 마지막 방어선 포함)(T092)」 — 확정 검증이 더한 것: `Location` 판정(규칙 :24 · :25 — G-1) · end-session URL의 origin(규칙 :31 — G-2) · 래퍼를 푸는 설정 금지(새 불릿 — G-9)

**`AGENTS.md`**(+ `docs/kr/AGENTS_kr.md`의 같은 세 행 — 뜻이 같게)

```
(:56) | Web typecheck (T091 · T092) | `pnpm --filter @jt/web --fail-if-no-match run typecheck` — generation, `next typegen`, then `tsc` on `tsconfig.build.json` and on `tsconfig.json` (tests included since T092) |
(:58) | Web tests without the bundle budget (T091 · T092) | `pnpm --filter @jt/web --fail-if-no-match exec vitest run --exclude "scripts/**"` — `tests/` (scaffold, BFF adapter, routes and gateway gap cases) and `src/` (T089 gateway); the full `test` stays red until T093 (bundle budget) |
```

- :59는 행 끝의 「— h-8 fails until T092; stop the server afterwards」만 「— stop the server afterwards (h-7 is skipped locally)」로 바꾼다. :54(「Web app tests (vitest — BFF gateway, bundle budget)」 전체 `test`)는 그대로다 — T093까지 빨강이라는 사실은 :58이 말한다.

**`tests/run-all.ps1`** :113–:116 주석 · :120 명령

```
# 1b2a8. web-scaffold (T091 · T092) — pnpm --filter @jt/web --fail-if-no-match exec vitest run --exclude "scripts/**": apps/web 시험 가운데 tests/(T091 자기 시험 +
#        T092 BFF 어댑터 · 라우트 · gateway 빈틈 · 원문 가드)와 src/(T089 gateway · 오라클 — T092에서 초록)를 돈다(네트워크 0). scripts/bundle-budget.test.mjs(T093까지
#        빨강)만 뺀다 — T093이 전체 test로 넓힌다. apps/web/node_modules/next가 없으면 SKIP(의존 설치 전). pnpm이 PATH에 없으면 FAIL 줄. 그 밖에는 exit 0 이면서
#        ANSI를 지운 요약 줄 'Tests  N passed (N)'(실패 · 건너뜀 0)이 있어야 PASS(1b2a7과 같은 규율).
    $o = pnpm --filter @jt/web --fail-if-no-match exec vitest run --exclude "scripts/**" 2>&1 | Out-String
```

**`apps/web/next.config.ts` 주석**(nc-2 바늘 `지우지 않는다` · 안내 URL · `OpenNext esbuild` 유지)

```ts
  // 지우지 않는다(.claude/rules/web.md · contracts/bff-api.md 「번들 예산」 · FR-027).
  // OpenNext workerd 안내(https://opennext.js.org/cloudflare/howtos/workerd)가 jose를 이 키에 넣을 패키지 목록에 둔다.
  // jose 6.x는 exports에 workerd 조건이 없는 webapi 단일 빌드다 — 이 키는 Next 서버 번들러가 jose를 외부 import로 남기게 할 뿐이고,
  // OpenNext esbuild 단계가 그 import를 풀어 Worker 번들에 넣는다(실측 T092 VD-T089-5: Turbopack이 jose-<hash> 외부 이름과
  // .next/node_modules 링크로 남기고, OpenNext esbuild가 jose dist/webapi를 handler.mjs에 넣는다 — 업로드는 worker.js 하나).
  serverExternalPackages: ['jose'],
  // next build 형 검사는 시험을 뺀 설정으로 한다(빌드 범위 = 제품 코드). 시험까지 보는 검사는 typecheck 스크립트의 둘째 tsc다(T092).
  typescript: { tsconfigPath: './tsconfig.build.json' },
```

**그 밖**
- `docs/runbooks/vault-unseal.md`:354 행 끝에 +(Q1 · W-1 · 〔A-4 d〕 — 이 행은 Access 서비스 토큰 경로의 행이고 「T092가 복사」는 시드가 이미 있다고 읽힌다): 「(T092 보정 <날짜>: `web-bff` 값을 Workers Secrets로 복사하는 일은 T093 첫 배포 뒤 운영자 블록으로 옮겼다 — client secret은 T081 뒤 · 사용자 결정 2026-12-01. 그 블록이 읽는 세 경로의 시드도 아직 없다: `kv/{env}/access/web-bff`(이 행)는 그 블록의 앞 단계에서 운영자 stdin으로 넣고(위 `tester-m2m` 꼴), `kv/{env}/web/session`은 T084 키 생성 런북 · `kv/{env}/authentik/web-bff`는 T081 provider 생성 때 넣는다 — 담당은 그 과제 설계가 확정한다)」
- `contracts/hostnames-and-access.md`:109 `x-request-id: <ulid>` → `x-request-id: <uuid>`(+ 같은 줄 주석 「BFF가 만든 값 — `crypto.randomUUID()` · contracts/bff-api.md · T092 보정 <날짜>」)

### 4-3. 나중(그 과제와 함께)

| 시점 | 파일 · 대상 | 고칠 것 |
|---|---|---|
| T080 | Authentik 블루프린트 | scope 매핑 이름 = `AUTHORIZE_SCOPE`의 다섯 — 다섯째의 `scope_name`은 글자 그대로 `tenant`(매핑이 넣는 클레임 `tenant_id`와 다르다 — W-21) · `client_id` 원천 · `refresh_token_threshold` 등 동시 refresh 완화 설정 검토(C-13) · post-logout 등록 · 전용 invalidation 흐름(t086:994) |
| T081 | `apps/web/wrangler.jsonc` · cfg wc-7 · wc-8 · 계약 :15 | vars `WEB_BFF_CLIENT_ID`(prod · preview — 서로 다른 값) · 시험 먼저(Q7) |
| T081 | 계약 :39 | scope 문자열 고정(VD-T089-4 뒤 — Q6) · 「T081 뒤 확정」 문장을 닫는다 |
| T081(「web 설정 묶음」 — 판정 R-4) | `apps/web/next.config.ts` · cfg(nc) · `tests/bff-adapter.test.ts`(ad) · 계약 :11 | dev 초기화(`initOpenNextCloudflareForDev`)와 그 가드 시험(정적 · 동적)을 시험 먼저 — 가드 = `NODE_ENV === 'development'` · `environment: 'preview'` 고정(초기화 기본값이 prod vars를 읽어 로컬 dev가 prod 상류를 가리키지 않게 — r0의 위험 R-12) · 초기화 실패를 미처리 거부로 두지 않는다 · Windows `next dev` 스모크 · 계약 :11의 「T081이 넣는다」 문구를 닫는다(W-19) |
| T081 | 계약 :23 · :40 · gateway | 세션 쿠키 4,096 상한 규칙(D-9 — 사용자 결정) · VD-T089-12 결과에 따른 logout `invalid_grant` 갈래 · single-flight(C-13) · VD-1이 옵션 A면 교환 조립 한 곳(`bff/upstream.ts`)에 `actor_token` + T089 사례(승인 시험 변경 — 그때 사용자 확인 · W-23) |
| T085 | `apps/web/.dev.vars`(운영자 작성 · gitignore) | dev 체인 실제 자격 — 에이전트는 읽지 않는다(Q8 — 한계는 위험 R-30) · `.dev.vars.<env>`는 두지 않는다(가림 — C-12) · VD-T092-a · VD-T085-b |
| T093 | `ci.yml` web job · `deploy-web.yml` | `run typecheck`(시험 포함) · vitest 전체 · TE env · `.env*` · `.dev.vars*` 0 가드 · 배포 명령 `--env` 명시 |
| T093 | 운영자 블록(Workers Secrets) | 앞 단계 = 세 경로 시드 확인(`kv/{env}/access/web-bff`는 이 블록이 운영자 stdin으로 넣는다 · `kv/{env}/web/session` = T084 · `kv/{env}/authentik/web-bff` = T081 — W-1 · 〔A-4 d〕) · 대상 Worker 실재 확인(없으면 멈춤) · `--env=""` / `--env preview` 명시 · Vault 값과 해시 대조(값 출력 0) · `secret put` 한 번에 하나 · `secret list`로 이름 확인(〔브리프 §5-3 8〕) |
| T093 | `tests/run-all.ps1` `web-scaffold` · AGENTS.md:54 · :58 | 전체 `test`로 넓힘 · 슬롯 이름 정리 |
| T093 | 계약 :15 · :41 · :45 · :47 · :74 · :78 · :127 | 엣지 실측(M14) 결과 — :15 · :41의 「확인 = T093」 구절(U-3 엣지 뒤 요청 origin · 이 Worker에 닿는 Host가 커스텀 도메인뿐인가 / OpenNext 래퍼 `waitUntil`의 배포 꼴)과 :47(엣지의 표준 밖 메서드 필터)을 엣지 실측 결과로 닫는다(G-11 · 〔VFA-5〕) · VD-T091-16 · 임시 Cache Rule은 apex 페이지로 한정(m2m 호스트 제외 — Q5 f의 방어선) |
| T093 | `e2e/README.md` · `.claude/rules/e2e.md`(+ KR) | 「until T091」 서명 문구(t091 §4-3 그대로) |
| T094 | 계약 :9 | prod 호스트 칸의 `www.` 표기(존 redirect 301 — infra/cloudflare/workers.tf) 정리 |
| SP-2 | 표시 코드 · `apps/web/tests/page.test.tsx` pg-7 | 로그인 링크 · 로그아웃 조작 · 클라이언트 규약 ①–④ · `return_to` 인코딩 · CSRF 읽기 도우미 예외(시험 먼저) · CSP |
| `/finish` | report · KR 미러 · CLAUDE.md | 〔92-1〕–〔92-22〕 · web_kr pending 항목 동기화 · Recent Changes |

## 5. 위험 · 인계

### 5-1. 받아들인 위험 · 남는 위험

| # | 정도 | 위험 | 대응 |
|---|---|---|---|
| R-1 | 높음 → 닫는다 | Next가 다시 조립한 POST가 chunked로 나가 identity-admin(WSGI)이 빈 본문을 받는다 → logout 503 | C-4(필수) · ad-3 · VD-T092-7(합격선 9 ⑦ — CP-S S-6(S4)이 구현 전에 확인했다: 두 런타임 모두 `content-length` · `transfer-encoding` 없음). 남는 것: BFF 밖 클라이언트의 chunked 본문은 pod가 여전히 조용히 빈 본문으로 읽는다(pod 변경 0 — N1 · U-2 (나)) |
| R-2 | 중 | 라우트마다 gateway 인스턴스가 다르면 refresh · logout의 캐시 비움이 다른 라우트에 닿지 않는다(교환 토큰 ≤ 270 s · 확인 2 s) — T089 331이 초록이어도 드러나지 않는다 | C-5 · ad-5 · VD-T092-9(합격선 9 ⑨ — CP-S S-7(S5)이 구현 전에 확인했다: preview 생성 1) |
| R-3 | 중 | 어댑터 · 프레임워크 · 런타임 층은 T089 밖이다. vitest는 Next · OpenNext를 띄우지 않으므로, 이 층의 회귀는 T093 CI의 Playwright `site`(h-8)와 다음 실측까지 잡히지 않는다 | ad · rf · CP-S(구현 전) · ⑨(구현 뒤) · VD-T092-2–9 · 13 · 14 · 16 · T093 인계 |
| R-4 | 중 | 동시 refresh: 같은 refresh 토큰으로 둘이 회전하면 둘째가 `invalid_grant`를 받는다(isolate 사이 · 같은 isolate 안 모두 — single-flight 없음). refresh 라우트는 쿠키를 지우고 401로 답하므로(G11-15) 다른 응답이 막 심은 새 쿠키까지 지울 수 있다. VD-T089-12가 「토큰 가족 폐기」로 나오면 영향이 커진다. 회전 응답을 잃은 세션(응답 헤더 전에 끊긴 요청 · 경합에서 진 쪽)이 굳는 꼴과 회복 규약은 위험 R-29 | SP-1에는 UI가 없어(Q4) 브라우저의 동시 BFF 요청이 없다 · 클라이언트 규약 ①(SP-2) · IdP 쪽 설정(T080) · VD-T092-1 기록 → T081에서 다시 정한다(C-13) |
| R-5 | 중 | 비밀 투입 실수(T093 블록)는 전 라우트 503으로만 보이고 값을 다시 읽을 수 없다. `--env`를 빼면 prod로 가고, Worker가 없으면 빈 Worker가 생긴다 | 설정 무효 한 줄(이름 — Q5 h) · 키 대소문자 무관(C-9) · T093 블록 요건(§4-3) |
| R-6 | 중 | Vault eso 정책이 BFF 세 경로를 클러스터로 끌어올 수 있다(〔브리프 W-6〕 — `kv/data/{env}/*` 전체 읽기) | D-6(T080–T081 · T077-b와 한 묶음 — 사용자) · T092 코드 영향 0 |
| R-7 | 중(근거 부족) | Workers Logs 호출 로그가 요청 `Cookie` · `x-csrf-token`을 담을 수 있다(문서끼리 어긋난다 — 〔브리프 §4-2〕) | T092에는 배포가 없어 노출 0 · T093 M14 실측 · D-7 |
| R-8 | 중 | 배포 Worker에서 `cache: 'no-store'`가 지워진다 — 폐기 확인의 캐시 0이 pod 헤더와 Cache Rule 부재에만 기댄다 | 계약 문장(Q5 f) · T093 임시 Cache Rule을 apex 페이지로 한정 · M14 `cf-cache-status` |
| R-9 | 낮–중 | 실제 토큰 길이로 세션 쿠키가 4,096 B를 넘으면 브라우저가 버려 로그인이 되풀이된다. T092는 세션 쿠키 상한 규칙을 두지 않는다(계약 공백 — G4-1은 128자 가짜 refresh만 잰다) | D-9(T081 실측 뒤 사용자 결정 — `email` · `name` 생략 또는 503) |
| R-10 | 낮 | 프레임워크 · 런타임이 답하는 응답(표준 밖 메서드 · 404 페이지 · 308 · 캐치올 자리의 깨진 퍼센트 500 — 상태는 런타임마다 다르다: CP-S S7)에는 B 헤더 · problem 본문이 없다 | 계약 문장(Q5 d · F-10) · VD-T092-4 · 8 기록 · 엣지가 표준 밖 메서드를 거르는지는 M14 |
| R-11 | 낮 | 코드 교환 `invalid_grant` → 400 `invalid_state`가 설정 결함(인가 요청과 다른 `redirect_uri` · PKCE 검증 실패 — RFC 6749 §5.2 · RFC 7636 §4.6 기준 추론 · Authentik 실측 T081)을 warn으로 가린다 | 로그 서명 문장(C-23) · T081 첫 로그인 실측 |
| R-12 | — | (r1에서 옮김) r0의 「로컬 dev가 초기화 기본값(prod vars)으로 prod 상류를 가리킨다」는 T092에 dev 초기화가 없어(판정 R-4) 이 과제에서는 생기지 않는다 | T081 「web 설정 묶음」 인계의 지킬 것으로 옮겼다(`environment: 'preview'` 고정 — §4-3 · §5-2 T081) |
| R-13 | 낮 | `.env*` 값이 Worker 번들 · `process.env`로 샌다 | 대체 원천 `{}`(C-3) · 계약 · 규칙 문장 · Q8 읽기 차단 · T093 가드 |
| R-14 | 낮 | Rate Limiting 옵션 A가 apex의 BFF 전부를 IP당 10 s 60회로 묶는다(preview는 `/api/auth/*`만) | 자동화 호출 간격 ≥ 200 ms(계약 :115) · DA-6(T095 뒤) |
| R-15 | 낮 | CSP 없이 첫 세션이 생긴다 · end-session 이동에는 확인 화면이 없어 아무 사이트나 로그아웃을 유도할 수 있다(UD-4 B 웹훅이 켜지면 사용자 단위 폐기로 커진다 — t086:1096–:1099) | SP-2 CSP · UD-7c · UD-4 결정 때 |
| R-16 | 낮 | 키 회전 = 전원 로그아웃(`v1.` 하나 — T084 키 고리 전) · Access 서비스 토큰 만료(2027-09-03 — build-notes 기록) = 세션 라우트 전부 503 | T084 · 캘린더 |
| R-17 | 낮 | T093 전 CI 공백 — apps/web 회귀는 run-all 슬롯과 로컬만 잡는다 | C-11 · D12 |
| R-18 | 낮 | 배포 때부터 Traefik 접근 로그에 `/session/check` 질의의 원문 `sub` · `sid`가 남는다(UD-10) | D-8(T093 배포 전 검토 — 사용자) |
| R-19 | 중 → 닫힘(OpenNext 래퍼 — C-25) | 클라이언트가 응답 전에 끊기면 Workers는 그 호출을 끝낼 수 있고, await도 `waitUntil`도 아닌 일은 그때 취소될 수 있다(Workers 문서 2026-12-01 조회 — 〔B-6〕 · `compatibility_date`와 무관). logout은 상류 호출이 최대 다섯(3 s씩 15 s)이라 누른 직후 탭을 닫으면 `/sessions/revoke` · RFC 7009가 기록되지 않은 채 끝날 수 있다(공용 기기) — 배포 꼴에서는 OpenNext 필수 래퍼가 핸들러 전체를 `ctx.waitUntil`에 올려 이 길을 이미 막는다(F-1) | C-25(어댑터는 등록하지 않는다 — OpenNext `cloudflare-node` 래퍼가 핸들러 전체를 `ctx.waitUntil`에 올린다 · OAWS 4.2.1 `dist/overrides/wrappers/cloudflare-node.js`:90–:93 · 최대 30 s ≥ logout 15 s) · VD-T092-14(CP-S S10 · CP-4 7 — 로컬 관찰 · 기록: 등록 여부와 무관하게 상류 4/4) · 배포 꼴 = T093 M14 · 판 올림 = 위험 R-32. 남는 것은 위험 R-27. 따로: workerd는 끊겨도 `request.signal`을 abort하지 않고 Node는 한다(CP-S S10). compat date를 2026-11-17(`enable_request_signal` 기본일 — 〔브리프 §3-4〕) 뒤로 올려 `request.signal`이 끊김에서 울리면 OpenNext가 그 signal을 Next 핸들러에 넘긴다(OCF `dist/cli/templates/worker.js`:39) — gateway는 클라이언트의 `request.signal`을 읽지도 상류 호출에 잇지도 않는다(호출기는 자기 `AbortController`만 쓴다)는 점은 그대로지만, 응답 쪽 영향은 그때 다시 잰다(추론) · ADR 0011(날짜는 의도적으로만 올린다) |
| R-20 | 낮 | Free CPU 10 ms 안에 JWE 봉인 · 복호 · JSON 처리가 드는지 미측정 | T095(ADR 0004 위험 수용) |
| R-21 | 낮 | 엣지 URL 정규화 때문에 로컬과 배포의 경로 결과가 다를 수 있다(`m%65` · 역슬래시) | 계약이 「접는 꼴」을 허용한다(:45) · M14 |
| R-22 | 낮 | 로컬 `next start` · `next dev`에서는 클라이언트 `X-Forwarded-Proto`가 origin의 프로토콜을 바꾼다(NX `dist/server/next-server.js`:1302 — 〔브리프 §3-2 2〕 · CP-S S3). origin의 호스트는 `-H`와 무관하게 `localhost`다(W-22). 로컬 preview(`wrangler dev`)에서는 클라이언트 `Host`(포트 포함)가 origin이 된다(CP-S S3 — 로컬 서버의 Host 라우팅) | 로컬 한정(배포 꼴은 https 고정) · VD-T092-5에 기록 · `Host`는 사용자 결정 U-3 (A)로 기록 — 운영 origin은 이 Worker의 커스텀 도메인뿐(`workers_dev` · `preview_urls` false) · 마지막 방어선은 Authentik 등록 주소(T080) · 엣지 뒤 확인 = T093 M14 |
| R-23 | 낮 | 하네스 사본(C-1)이 원본보다 약하게 옮겨질 수 있다 | 불변식 모듈은 import · 사본의 `run` 세 불변식은 자기 시험 gw-hs-1–3과 변이 bm-54가 고정한다 · 렌즈 C가 사본 전체를 원본의 같은 이름과 한 번 대조(옮긴 도우미 전부 — F-7) |
| R-24 | 낮 | 원문 가드(`sg` · `rf-3`)는 글자 판독이라 별칭 · 계산된 이름은 못 잡는다 | iv 불변식(전역 `fetch` · `console` 호출 0)이 실행으로 다시 본다 |
| R-25 | 낮 | 탐침 변형은 제품 그대로가 아니다(어댑터 두 곳이 다르다) | 제품 그대로 실행(CP-3)과 겹치는 갈래(login 302 · 401 · 404)에서 두 실행의 응답 꼴이 같은지 대조한다 |
| R-26 | 낮 | `Cookie` 헤더가 두 줄로 와서 런타임이 `, `로 합치면 `;` 분할이 둘째 줄의 쿠키를 못 본다(중복 판정이 빠진다) | 브라우저 · 엣지는 `; `로 합친다(RFC 9113 §8.2.3) · 두 줄을 보내는 쪽은 자기 쿠키만 다루는 비브라우저 클라이언트다 — 받아들인다 |
| R-27 | 낮 | 끊긴 요청(C-25 — OpenNext 래퍼): 래퍼의 `waitUntil`이 남은 상류 호출(`/sessions/revoke` · RFC 7009)을 끝내도, 응답(두 쿠키 삭제 · `x-end-session-url`)은 이미 끊긴 브라우저에 닿지 않는다 — 그 브라우저에는 쿠키와 Authentik 세션이 남는다(폐기가 기록됐으면 남은 쿠키는 BFF를 거칠 때 2 s 안에 401이다 — 계약 :41). 로컬 workerd가 배포 꼴을 대표하지 못할 수도 있다 | 클라이언트 규약 ①(진행 중 요청을 기다린다 — SP-2) · VD-T092-14 기록(로컬) · 배포 꼴 = T093 M14 · 계약 :41에 한 문장(§4-2) |
| R-28 | 낮 | 최종 방어선(C-19 t · C-26)은 구현 결함을 503 `upstream_unavailable`로 답한다 — 운영에서는 결함이 상류 장애와 같은 슬러그 · 같은 `level`(`error`)로 보이고, 로그 9키만으로는 둘을 가를 수 없다 | 슬러그 · 로그 키를 늘리지 않는다(계약의 여덟 · 9키 그대로 — §0-5 #13) · 도달 자체가 결함이므로 시험(gw-rj-1–5 · ad-12 · ad-13)과 변이(bm-30 · bm-49–bm-51 · bm-53 · bm-56)가 그 길을 지키고 리뷰 렌즈 B가 방어선에 닿는 길을 본다 · 닫는 꼴은 정상 응답과 한 자리라(G-3) 정상 갈래 사례(gw-cs-1 · gw-cs-2 · gw-lo-1)도 그 꼴을 지킨다 · 받아들인다 |
| R-29 | 중 | 회전 응답을 잃었거나(응답 헤더 전에 끊긴 요청 — OpenNext 래퍼가 끊긴 요청도 끝까지 돌리므로 회전은 일어나고 응답만 잃는다(C-25) · 다른 isolate의 회전 경합에서 진 쪽) refresh 토큰이 IdP 쪽에서 만료 · 폐기됐는데 폐기 확인은 active인 세션: 프록시는 내부 refresh가 실패할 때마다 503(쿠키 유지 — Q5 c)이고 `/api/session`은 200이라 「로그인은 된 채 기능만 안 되는」 상태로 굳는다(〔A-4 g〕 · 〔B-17 ②〕). 풀리는 길 = `/api/auth/refresh`(`invalid_grant` → 쿠키 삭제 + 401) 또는 logout | Q5 c의 대가로 받아들인다(쿠키를 지우면 다른 isolate가 막 심은 새 쿠키를 지울 수 있다) · 클라이언트 회복 규약 「프록시 503이 되풀이되면 refresh 한 번 → 401이면 재로그인」을 SP-2로 인계(§5-2) · VD-T089-12(T081)가 토큰 가족 폐기로 나오면 다시 본다 |
| R-30 | 낮 | Q8 deny 두 줄(`Read(**/.dev.vars*)` · `Read(**/.env*)`)이 막는 것은 내장 파일 도구와, 분석되는 Bash 명령 가운데 인식되는 파일 명령까지다 — 파일 이름을 대지 않는 읽기(`grep -r` 꼴)와 스스로 파일을 여는 하위 프로세스(Node 스크립트 · dev 초기화를 거친 `next dev` — T081 뒤)는 남는다(Claude Code 권한 문서 2026-12-01 조회 — 〔B-17 ③〕) | 결정은 그대로(Q8) · 빌더 규칙(`.dev.vars*` · `.env*`를 만들지 않는다 · `next dev` 0) · T085 인계에 한계 한 줄(§5-2) · t077 G-6의 나머지는 첫 자격 실행 전(결정 문서 Q8 · H-9) |
| R-31 | 낮 | CP-S는 대역 gateway로 잰다 — 실제 구현의 응답 · 캐시 · 크기 · 하류 요청 여덟 종류는 대역이 닫지 못한다(§3 「CP-S ↔ ⑨」 표의 「처음 잰다」 · 「재확인」 칸) | ⑨가 실제 구현으로 다시 잰다(멈춤 조건은 두 번 모두 같은 VD 표 — 합격선 9) · 대역 원천은 빌더에게 주지 않고 저장소에 두지 않는다(D13 「넣지 않는 것」) |
| R-32 | 낮 | 끊긴 요청에서 처리가 끝나는 것은 OpenNext `cloudflare-node` 래퍼의 `ctx.waitUntil` 등록에 기댄다(C-25 — 어댑터는 등록하지 않는다 · F-1). OpenNext 판이 바뀌어 래퍼가 등록을 그만두면 끊긴 logout이 중간에 멈출 수 있고, vitest는 이것을 보지 못한다 | ADR 0011 판 올림 때 래퍼 원문(OAWS `dist/overrides/wrappers/cloudflare-node.js`의 `ctx.waitUntil(handler(…))`)과 래퍼 강제(OCF `dist/cli/build/utils/ensure-cf-config.js`)를 다시 확인하고 VD-T092-14를 다시 잰다 · `apps/web/open-next.config.ts`에 `cloudflare.dangerousDisableConfigValidation`을 두지 않고 래퍼 키를 덮지 않는다(그 플래그가 있으면 강제가 경고로 바뀐다 — 같은 파일 :58–:62 · 시험은 더하지 않는다: 렌즈 C가 원문을 보고 배포 꼴 `waitUntil`은 T093 M14가 잰다 · G-9 · 〔VFA-3〕) · 받아들인다 |

### 5-2. 인계

- **T080**: scope 매핑 이름 = `AUTHORIZE_SCOPE`의 다섯(`openid` · `email` · `profile` · `offline_access` · `tenant`) · 다섯째 매핑의 `scope_name`은 글자 그대로 `tenant`이고 그 매핑이 클레임 `tenant_id`(UUID)를 넣는다 — tasks.md:217의 「ScopeMapping `tenant_id`」를 scope 이름으로 읽지 않는다(W-21 · 클레임이 없으면 callback 503 — 계약 :40) · ID 토큰 `sid` · redirect 셋 · post-logout 등록 셋 · 전용 invalidation 흐름(t086:994) · 동시 refresh 완화 설정(`refresh_token_threshold` 등 — C-13 · 값은 T081 실측) · UD-7c 답 뒤 확정.
- **T081**
  - **「web 설정 묶음」**(web-builder 조각 하나 · T085 dev 체인 착수 전 · 판정 R-4): `WEB_BFF_CLIENT_ID` 값 → wrangler vars(prod · preview — 서로 다른 값) · wc-7 · wc-8 · 계약 :15를 시험 먼저 한 번에(Q7) · scope 계약 고정(Q6) · `next.config.ts`의 dev 초기화(`initOpenNextCloudflareForDev`)와 그 가드 시험(정적 · 동적) 먼저. 지킬 것: `NODE_ENV === 'development'` 가드 · `environment: 'preview'` 고정(초기화 기본값이 top-level = prod vars를 읽어 로컬 dev가 prod 상류를 가리키는 위험 — r0의 위험 R-12) · 초기화 실패를 미처리 거부로 두지 않는다 · Windows `next dev` 스모크(`/ko` · 맵 밖 프록시 404 · login 302 · workerd 프로세스 수 · 작업 트리 산출물 — 〔B-9〕) · 맥락이 늦게 오는 dev 경합에서 무효 줄이 집합별로 다시 나는지(C-28) · 로컬 로그인 흐름은 `localhost` 주소로만 일관된다(W-22) · 계약 :11의 「T081이 넣는다」 문구를 닫는다.
  - **Q7의 숨은 결합**(〔A-4 e〕): `WEB_BFF_CLIENT_ID`가 vars에 드는 순간 배포 BFF의 「종료 설정 유효」가 참이 되어 logout 응답이 `x-end-session-url`을 내기 시작한다 — t086:995의 순서 제약(「필터가 라이브에 들기 전에는 Rule · 대조 권한을 켜지 않거나 어느 BFF도 end-session을 내지 않는다」 · UD-7c)과 한 묶음으로 순서를 정한다. vars 변경은 Worker 재배포다 — main 발행이면 UD-1을 다시 여쭌다.
  - VD-T089-4 · 7–12를 logout Rule 전에 · 첫 로그인 실측에서 볼 것: 토큰 엔드포인트 4xx의 오류 코드 꼴(`invalid_grant` 판독 — Q5 a · 위험 R-11) · 세션 쿠키 줄 길이(D-9) · 동시 refresh(VD-T089-12 → single-flight · logout `invalid_grant` 갈래) · t073:2315가 T092에 맡겼던 몫 — 같은 쿠키의 동시 refresh 둘째 `invalid_grant`를 Workers에서 캡처하고 완화(`refresh_token_threshold`)를 정한다(W-6 · 〔A-4 b〕) · VD-T092-a(revocation.spec dev 체인 — UD-1을 다시 여쭌 뒤).
  - VD-1이 옵션 A로 확정되면 교환 조립 한 곳(`bff/upstream.ts`)에 `actor_token`을 더하고 T089 사례를 고친다(승인 시험 변경 — 그때 사용자 확인 · W-23 · 〔A-4 a〕).
  - provider 블루프린트의 다섯째 scope는 `scope_name: tenant` 글자 그대로(W-21 · 〔A-4 f〕) · Vault `kv/{env}/authentik/web-bff` 시드는 provider 생성 때(W-1 · 〔A-4 d〕).
- **T084**: 키 생성은 소문자 hex(`openssl rand -hex 32`) — gateway는 대소문자를 가리지 않지만 운영 값은 한 꼴로 둔다 · `v2.` 키 고리 · Vault `kv/{env}/web/session` 시드(W-1 · 〔A-4 d〕).
- **T085**: 로컬 비밀 = `apps/web/.dev.vars`(운영자가 만든다 · 이름 = Secrets 넷 — `WEB_BFF_CLIENT_ID`는 T081 뒤 vars · F-5) · `.dev.vars.<env>`는 두지 않는다(환경을 고르면 wrangler가 그 파일을 앞세워 `.dev.vars`를 가린다 — 합치지 않는다 · 둘 다 없으면 `.env*`를 읽는다 · C-12 · CP-S S2) · 에이전트는 그 파일을 읽지 않는다(Q8 — 한계: deny는 내장 파일 도구와 인식되는 Bash 파일 명령까지다 · 이름을 대지 않는 읽기와 스스로 파일을 여는 하위 프로세스는 남는다 — 위험 R-30 · 〔B-17 ③〕) · `next dev`가 `.dev.vars`를 읽게 하는 dev 초기화는 T081 「web 설정 묶음」이 넣는다(T085는 tester 과제라 `next.config.ts`를 고치지 않는다) · `next dev`는 `localhost:3000`(등록된 redirect — 계약 :11 · W-22) · VD-T085-b.
- **T093**
  - ci.yml web job: `run typecheck`(시험 포함 — 그대로 부른다) · `vitest run`(전체) · TE env · `.env*` · `.dev.vars*` 0 가드 · run-all 슬롯을 전체 `test`로.
  - 첫 배포 뒤 **Workers Secrets 투입 블록**(Q1): 앞 단계 = Vault 시드 — 세 경로 × 두 env가 모두 있는지 먼저 본다(`kv/{env}/access/web-bff`는 이 블록이 운영자 stdin으로 넣는다 · `kv/{env}/web/session` = T084 · `kv/{env}/authentik/web-bff` = T081 — W-1 · 〔A-4 d〕 · 〔브리프 §5-3 5〕) · 대상 Worker 실재 확인(없으면 멈춤 — `secret put`이 빈 Worker를 만든다) · `--env=""` / `--env preview` 명시 · Vault 세 경로(`kv/{env}/web/session` · `kv/{env}/authentik/web-bff` · `kv/{env}/access/web-bff`) 값과 해시 대조(값 출력 0) · 한 번에 하나 · `secret list`로 이름 확인 · 투입 뒤 로그에 `bff_config_invalid` 줄이 없는지. `secrets.required`는 쓰지 않는 쪽 권고(D-5 — 그때 여쭌다). D-5를 정할 때 함께 볼 것(F-8 · 〔VB-14〕 · G-10 · H-7 · 〔VFA-4〕 · 〔VFB-9〕 · 〔VXA-7〕): wrangler 4.168.0은 설정에 `secrets` 블록이 있으면 로컬 적재 규칙을 바꾼다 — 적재된 비밀(`.dev.vars*` 또는 `.env*` 대체) 가운데 vars · `required`에 없는 키를 버리고, `.dev.vars*`가 없을 때의 `.env*` 대체 적재에 `process.env`를 더한다(WR `cli.js`:72497 · :72506–:72526 — 소스 판독). 그때 계약 :13 · 규칙 :44의 적재 문장과 T085 키 목록을 함께 고친다 · T085 dev 체인의 적재 규칙과 한 묶음으로 정한다.
  - 배포 뒤 확인의 자리: `/api/health` 200은 설정 7개 꼴과 엣지 Access 통과만 증명한다(CN 일치는 세션 경로 — T081 뒤) · prod는 apex 커스텀 도메인(T094) 뒤에만 닿는다 · preview는 Access 뒤라 운영자 브라우저로만.
  - 엣지 실측 M14: `//` 합침 · `m%65` · 역슬래시 · 표준 밖 메서드 필터 · 하위 요청 `cf-cache-status` · Workers Logs가 `Cookie` · `x-csrf-token`을 싣는지(D-7) · `redact_query_string` 효과(VD-T091-16) · `CF_Authorization` · 압축 · Set-Cookie 줄 수. r1이 더한 것: 비중계 상류 응답(엣지 530 · Traefik · Access가 만든 응답)의 실제 꼴(W-20 · 〔A-4 c〕) · 끊긴 요청에서 OpenNext 래퍼의 `waitUntil`이 logout의 남은 상류 호출을 끝내는가(VD-T092-14 · 위험 R-27 · R-32) · 엣지 뒤 배포 꼴에서 클라이언트 헤더(`X-Forwarded-Host` · `Forwarded` · `X-Forwarded-Proto` 등)가 요청 origin을 바꾸지 않는가와 이 Worker에 닿는 Host가 커스텀 도메인뿐인가(U-3의 남은 트리거 — 사용자 결정 2026-12-01) · 하위 요청 URL의 질의(`/session/check?sub=…&sid=…`)가 Workers 관측(호출 로그 · 추적)에 실리는가와 `redact_query_string`이 거기에도 미치는가(원문 `sub` · `sid`가 BFF 밖으로 나가는 둘째 자리 — 첫째는 UD-10 · 〔B-17 ①〕) · absolute-form 요청 줄과 TRACE가 엣지에서 어떻게 되는가(판정 R-10).
  - 임시 Cache Rule(VD-2)은 apex 페이지로 한정하고 m2m 호스트를 덮지 않는다(Q5 f의 방어선).
  - `e2e/README.md` · `.claude/rules/e2e.md`의 「until T091」 문구 · Linux CI site job.
- **T094**: 계약 :9 prod 호스트 칸의 `www.` 표기 정리.
- **T095**: h-7(`/api/health` 200 — US5 AC3 · W-15) · `upstream_ms` · CPU p95(JWE · JSON 처리 포함 — 위험 R-20).
- **T098**: UD-10(Traefik 접근 로그의 `/session/check` 질의) — 시점 재검토는 D-8.
- **SP-2**: 로그인 링크(`<a>` — 프리페치 대상 아님) · 로그아웃 조작 · 클라이언트 규약 ①–④ · `return_to` = `encodeURIComponent(pathname + search + hash)` · CSRF 읽기 도우미(pg-7 예외 한 곳 — 시험 먼저) · CSP · 동시 BFF 요청이 생기는 첫 화면에서 위험 R-4를 다시 본다 · 회복 규약 「프록시 503이 되풀이되면 `/api/auth/refresh`를 한 번 부르고, 401이면 재로그인으로 보낸다」(위험 R-29 · 〔A-4 g〕 · 〔B-17 ②〕) · callback `error=`(사용자가 Authentik에서 취소)의 「취소」 UX — T092는 400 `invalid_state`로만 답한다(Q5 b · 〔브리프 Q5 b 대안〕).
- **`/finish`**: 〔92-1〕–〔92-22〕 · web_kr pending 동기화 · CLAUDE.md Recent Changes.

### 5-3. 시점별 사용자 질문(한 번에 하나 — user-decision-style)

| 순서 · 시점 | 질문 | 상태 · 자료 |
|---|---|---|
| 1–8 · 설계 전 | Q1 tick 기준 · Q2 jose · Q3 U-6 · Q4 UI · Q5 계약 빈틈 묶음 · Q6 scope · Q7 client id · Q8 읽기 차단 | ✅ 2026-12-01 — §0-1 |
| 설계 확정 보고 — 계약 선적용 Ⓒ 전(알림 · 이견이 있는 항목만 받는다 — 판정 R-3 · Q5 (가)와 같은 방식) | §0-5 표 37항목(성격 · 정하는 문장 요지 · 고르지 않은 대안과 대가 — #11 「남는 선택」은 권고와 대안을 나란히) + 표 밖(사용자 결정을 옮기는 문장 — U-3 포함 — 과 덧붙인 사실 둘) · CP-S 결과(§3 「CP-S 결과」 — 멈춤 해당 1(S3 `Host`)은 사용자 결정 U-3 (A)로 닫았다) | §0-5 · §3 CP-S · D13 「확정 보고」 |
| 조건부 · ⓪ | U-1 lock 관문 어긋남(강등 · exotic · 새 이름 · 새 설치 스크립트 · 기대 lock과 다름) | D3 ⓪-8 |
| 조건부 · ①–⑩ · 리뷰 | U-4 승인 시험 파일을 사전 지정 diff 밖으로 고쳐야 한다는 결론 | C-1 · C-2 · D8 |
| 조건부 · CP-S · ⑨ | U-2 문자열 본문으로도 상류가 길이 없는 본문을 받음(VD-T092-7) | 〔브리프 N1〕 |
| ✅ 2026-12-01(CP-S 뒤) · 남는 조건부 = T093 M14 | U-3 = (A) 기록으로 분류(로컬 `Host` · 요청 줄 authority는 기록 · 클라이언트 헤더가 바꾸면 멈춤). 남는 트리거: 엣지 뒤 배포 꼴에서 클라이언트 헤더가 origin을 바꿈(VD-T092-5 — 계약 변경이 필요할 때만) | §0-1 U-3 · 〔VR1 R1〕 · CP-S S3 |
| 조건부 · CP-S · ⑨ | U-7 런타임 층이 클라이언트 헤더 값이나 계약 :61이 옮기지 않는다고 적은 이름을 상류에 싣고, 어댑터를 고쳐도 닫히지 않음(VD-T092-13 — 계약의 보안 문장을 좁혀야 할 때만) | 판정 R-8 · §0-2 |
| 조건부 · ⑨ | U-5 번들 gzip이 예산의 80% 초과(VD-T092-10) | ADR 0011 |
| T092 마감 보고(알림 — 질문 아님) | C-1–C-28(설계 확정 보고에서 이미 알린 §0-5 항목은 받은 이견의 처리만) · 〔92-n〕 · VD 결과(CP-S · ⑨) · 「사용자가 PC에서 직접 돌리는 빌드 · dev는 텔레메트리 기본값(켜짐)」(t091 C-23 그대로) | §0-3 · §0-5 · §1-4 · §3 |
| T080 블루프린트 전(UD-4와 함께) | UD-7c | t086 §5-3 |
| T080–T081(같은 infra apply) | D-6 eso deny(`access/*` · `web/*` · `authentik/web-bff`) + T077-b | 〔브리프 「나중에 여쭐 것」〕 |
| BFF가 identity-admin을 처음 라이브로 부르기 전 · T093 prod 배포 전 | UD-1 다시 여쭘 | t086:1017 |
| T081(VD 결과에 따라) | `sid` 없음 → UD-7 재질문 · end-session 확인 화면 · VD-T089-12(가족 폐기) → 직렬화 · logout `invalid_grant` 갈래 · D-9 세션 쿠키 4,096 상한 | t086 §5-3 · C-13 · 위험 R-9 |
| T093 | D-5 `secrets.required` · D-7 Workers Logs · DA-4 투입 블록과 확인의 tick 조건 · 임시 Cache Rule 범위 · D-8 UD-10 시점 | §5-2 T093 |
| T095 뒤 | DA-6 Rate Limiting 옵션 A 유지 여부 | 위험 R-14 |

## 정정 노트

없음(확정본). 과제가 닫힌 뒤 달라진 점을 이 절에 번호를 붙여 덧붙인다(t086 · t091 「정정 노트 n」과 같은 쓰임).

## 부록 A. 브리프 「컨트롤러 몫」 K-n ↔ 이 설계 C-n

| 브리프 | 이 설계 | 달라진 점 |
|---|---|---|
| K-1 어댑터 env 원천 | C-3 | 같음(대체 원천 `{}` · 비보관 · async 0) — 브리프의 dev 초기화 · 그 가드는 T081 「web 설정 묶음」으로 넘겼다(판정 R-4 · W-19) |
| K-2 어댑터 fetch | C-4 | 같음(필수) + init 새 객체를 ad-4로 고정 |
| K-3 인스턴스 | C-5 | 같음 |
| K-4 라우트 파일 꼴 | C-6 | 같음 + 표준 일곱 메서드 export(Q5 d) |
| K-5 deps 구성 | C-7 | 같음 |
| K-6 gateway 내부 | C-8 | + 상류 본문 상한 1 MiB · 본문 읽기를 abort와 함께 끝냄 · 캐시 항목 수 상한(내부 모듈 `bff/cache.ts` · 공장 인자 주입 — C-27) · 최종 방어선의 닫는 꼴(C-19 t) |
| K-7 키 대소문자 | C-9 | 같음 |
| K-8 `node:crypto` | C-10 | 쓰지 않는다(순수 JS 고정 길이 비교) |
| K-9 새 시험의 자리 | C-1 | **다름** — 시험 끝 덧붙임(G18–) 대신 새 파일 + 하네스 사본(승인 파일 변경을 D8로 닫는다 · 사본의 `run` 세 불변식은 자기 시험 gw-hs-1–3) |
| K-10 run-all · 문서 | C-11 | 같음 |
| K-11 C-16 · `.dev.vars` 문구 | C-12 | 같음(「jose 5.x의 꼴」 문장은 넣지 않는다) |
| K-12 single-flight | C-13 | T092는 측정만 — 구현 여부는 T081 뒤로 못박음 |
| K-13 `x-forwarded-host` | C-14 | 같음 + gateway 수준 적대 헤더 사례 셋 |
| K-14 `@opennextjs/cloudflare` 자리 | C-15 | 같음 |
| K-15 bd-2 스캐너 모호함 | C-16 | + 원문 금지 토큰(r1이 다섯 더함 — 맨 `fetch(` · 인자 없는 `new Date()` · `performance.now` · `setInterval` · 전역 `Buffer`) · import 허용 목록(`sg`) |
| (없음) | C-2 · C-17–C-28 | G8-3b 꼴 · 모듈 분할 · 로컬 헤더 판정 · 계약 추가 닫음 k–v · 실측의 꼴(CP-S 먼저 · 망 끊기) · ulid · 승인 시험 불변 확인(수 + 패치 sha256) · `invalid_grant` 로그 서명 · 커밋 수 · 끊긴 요청의 `waitUntil`(C-25) · 어댑터 마지막 방어선(C-26) · 캐시 모듈과 상한 주입(C-27) · 무효 이름 집합별 한 줄(C-28) |

## 부록 B. r1 → 확정 대응표(2026-12-01)

사용자 결정 Q1–Q8을 바꾸지 않는다 · U-3은 사용자 결정(12-01) · 부록 A는 이력이라 고치지 않았다.

| id | 지적 | 결정 요지 | 확정본 자리(절 · 줄) | 비고 |
|---|---|---|---|---|
| U-3 | VB-2 · CP-S S3(스파이크의 멈춤 해당 1) | (A) 로컬(preview · `next start`)에서 `Host` · 요청 줄 authority가 origin을 바꾸는 것은 기록 · `Host` 밖의 클라이언트 헤더가 바꾸면 멈춤 · 계약 :15 · :41에 origin 문장(운영 = 이 Worker의 커스텀 도메인뿐 · 마지막 방어선 = Authentik 등록 주소) · 트리거 = 엣지 뒤 배포 꼴(T093 M14) | 상태 :4 · §0-1 :64 · §0-2 :97 · §0-5 표 밖 :220 · 합격선 9 ④ ⑤ :244–:245 · C-14 :124 · E4 :1225 · S-5 :1386 · 미리 적는 판정 :1395–:1396 · 결과 S-5 :1405 · VD-T092-4 · 5 :1521–:1522 · CP-3 3 :1494 · §4-2 계약 :15 · :41 :1594 · :1606 · 위험 R-22 :1726 · §5-2 T093 :1753 · §5-3 :1771 | 결정 문서의 「17꼴」은 증거(`summary.txt` §S3)로 재현되지 않아, 본문에는 preview 사례 기준 13꼴(기준선 · `Host` 두 꼴 밖)을 적었다 — 「클라이언트 헤더가 origin을 바꾼 것 0건」이라는 뜻은 같다 |
| F-1 | VA-1 | 어댑터는 `ctx.waitUntil`을 등록하지 않는다(C-25 번호는 남기고 결정 = 「두지 않는다」 — OpenNext 필수 래퍼가 핸들러 전체를 등록) · ad-11 · bm-42 지움(번호 비움) · §0-5 #18 = 읽기(사실) · 계약 :41 · 규칙 불릿의 주어 = 래퍼 · 위험 R-19의 「사실과 반대」 문장 지움 · 새 위험 행(판 올림 때 재확인) · S-9 · VD-T092-14 = 기록(CP-S S10) | C-16 :126 · C-25 :135 · §0-5 #18 · #26 :199 · :207 · 〔92-9〕 · 〔92-21〕 :308 · :320 · §1-5 :331 · D2 :380 · D4-1 :486 · D5 :648–:664 · :743 · :752–:755 · D6 :827 · ad :1071 · :1084 · bm-42 :1199 · 렌즈 B :1320 · CP-S ② · S-9 :1377 · :1390 · 결과 S-9 :1409 · CP-S ↔ ⑨ :1475 · VD-T092-14 :1531 · §4-2 계약 :41 :1605 · 규칙 새 불릿 :1640 · 위험 R-19 · R-27 · R-29 · R-32 :1723 · :1731 · :1733 · :1736 · §5-2 T093 :1753 | 근거 = OAWS 4.2.1 `dist/overrides/wrappers/cloudflare-node.js`:90–:93 · OCF `dist/api/config.js`:13 · `dist/cli/build/utils/ensure-cf-config.js`:12 · :32(래퍼 강제) · CP-S S10. 위험 R-19의 OCF `worker.js` 줄을 :40 → :39로 바로잡았다(검증 B §3-7 — 설치 원문 확인) |
| F-2 | VA-2 | §0-5에 범위 이동 한 행(계약 :45의 「VD T092」 → T093 — Q1의 귀결 · `CF_Authorization` · 비중계 응답 검증) · 표의 수 · §5-3 항목 수 | §0-5 설명 :178 · #33 :214 · 표의 수 :219 · W-20 :163 · 〔92-19〕 :318 · §5-3 :1767 | 32 → 36항목(#33–#36 — F-2 · F-15 · F-12 · F-19) |
| F-3 | VA-3 · VB-10 | 계약 :123 = 「refresh(refresh 라우트 · 프록시 안의 refresh)가 이미 회전했으면(logout 밖)」 · §0-5 #13 「(로그아웃 밖)」 · gw-rj-4 `[refresh]` 행 · bm-49가 그 행으로도 죽음 | C-19 t :129 · §0-5 #13 :194 · D4-9 refresh ⑤ :620 · 하네스 `setup({ create })` :949 · 조각 ⑤ :965 · gw-rj-4 :1068 · 인벤토리 :1130 · :1137 · :1140 · bm-49 :1206 · §4-2 계약 :123 :1622 | 판정 R-2의 「내부 refresh」는 D4-6의 뜻(refresh 라우트의 회전 포함)으로 읽었다. 그 행이 방어선에 닿는 꼴 = `bff/cache.ts` 대역의 `delete`가 던짐(refresh ⑤에 「`rotated`를 먼저 두고 캐시를 비운다」를 적었다) |
| F-4 | VA-4 | 산문을 「토큰 사이와 본문 앞뒤」로(규칙 「between the tokens and around the body」) — 정규식이 정본 | C-19 l :129 · §0-5 #2 :183 · D4-9 :633 · D6 l :815 · gw-lo-2 :1056 · §4-2 계약 :41 :1604 · 규칙 :31 :1635 · web_kr :1642 | 문법 정규식 줄(:628)은 r1과 바이트 같다 |
| F-5 | VA-5 | T085의 「T081 전에는 + `WEB_BFF_CLIENT_ID`」 → 「(`WEB_BFF_CLIENT_ID`는 T081 뒤 vars)」 | §5-2 T085 :1748 | — |
| F-6 | VA-6 · VB-15 | 방어선을 전함수로 — 맥락이 없으면 라우트 이름(클로저) + try로 읽은 메서드로 닫는 꼴(callback `GET` = pkce 삭제) · 로그는 어떤 경우에도 정확히 한 줄(`ts` = 맥락 진입 시각 → `deps.now()` → 고정 표지 값) · 사례 하나(gw-rj-5 — 시계가 늘 던짐) · 변이 하나(bm-56) · 계약 :128 · :40은 예외 없이 그대로 | C-19 t :129 · §0-5 #13 :194 · D4-1 :489 · D4-2 :495 · :501 · D4-6 :545 · :551–:562 · D4-9 callback :618 · D6 t :823 · 하네스 `setup({ deps })` :947 · 조각 ③ · 정규식 gw-③ :963 · :985 · gw-rj-5 :1069 · bm-30 · bm-56 :1187 · :1213 · 렌즈 B :1320 · 위험 R-28 :1732 | 고정 표지 `ts` = `1970-01-01T00:00:00.000Z`(epoch 0의 ISO 꼴 — 시험의 ISO 꼴 검사를 통과한다). 맥락에 진입 시각 `startedAt`(`deps.now()` 한 번)을 더했다 — T089는 시계를 `clock.t`로만 읽는다(시험:202) |
| F-7 | VA-7 · VB-12 | 하네스 「옮기는 것」 = 새 사례가 쓰는 시험 파일 안 도우미는 같은 뜻으로 옮긴다 + 목록 채움(줄과 함께) · 렌즈 C 대조 범위 = 사본 전체 ↔ 같은 이름의 원본 | C-1 :111 · 선택지 (B) :938 · 하네스 :943 · 렌즈 C :1321 · 위험 R-23 :1727 | 줄 번호는 HEAD 시험 원문에서 다시 확인했다(:120 · :121 · :314 · :319 · :323 · :327 · :331 · :484 · :543 · :554 · :570 · :1443 · :1459 · :1471) |
| F-8 | VA-8 · VA-9 · VA-11 · VB-9 · VB-11 · VB-14 | 규칙 「no or empty `code`」 · 계약 :11 「아래」 · `next.config.ts` 변경 = 주석 둘 · `-t` = 「` > `로 이은 전체 이름」 · ad-12 맥락 = 유효 맥락(모킹) · ad-5 「확인 캐시」 · `.dev.vars`의 vars 덮어쓰기 = 소스 판독 + CP-S 실측(WR `cli.js`:72501–:72567) · §5-2 T093 D-5에 `secrets` 블록의 적재 규칙 · CP-0 `.env*` 0이 「파일을 뺀 실행」을 떠받침 | 합격선 3 :234 · 규칙 :31 :1635 · 계약 :11 :1591 · D5 `next.config.ts` :797 · D9 :997 · D13 ⑦ 뒤 :1292 · ad-5 · ad-12 :1079 · :1085 · D11 :1242 · VD-T092-2 :1519 · CP-0 :1370 · §5-2 T093 :1751 | 판정 R-4의 괄호 「jose 주석 정정만」은 dev 초기화 블록을 빼라는 뜻으로 읽었다 — 형 검사 주석은 Q3 몫(D5 :797) |
| F-9 | VA-10 · VB-5 | 확정 보정에 스파이크 번호 대응표(증거 S1–S15 ↔ 절차 S-1–S-11) · `pv`가 `.dev.vars.preview`를 쓴 까닭 · VD-T092-3 멈춤 ③(`Set-Cookie` 병합)과 OpenNext 404 · 500 `cache-control` = CP-S 닫음(S8) · ⑨ 재확인 | §3 「CP-S 결과」 :1413 · 번호 대응 :1421 · `pv`의 까닭 :1461 · CP-S ↔ ⑨ VD-T092-3 :1478 · VD-T092-3 :1520 · CP-5 :1509 | — |
| F-10 | VB-1(+ CP-S S7) | 표준 일곱 밖 메서드와 프레임워크 · 런타임이 핸들러 앞에서 답하는 응답은 BFF 응답 밖(상류 0 · `Set-Cookie` 0 · 공통 헤더 없음 · 상태는 런타임마다 다르다) · VD-T092-8 기록 = preview 400(PROPFIND · QUERY · TRACE) · 501(모르는 토큰) / `next start` 400 · 500(TRACE) · 판정 R-10 ②를 이것으로 바꿈 | W-11 :154 · §0-5 #20 :201 · 〔92-9〕 · 〔92-15〕 :308 · :314 · D6 :829 · E2 :1264 · 미리 적는 판정 :1395 · VD-T092-8 :1525 · CP-3 4 :1495 · §4-2 계약 :47 :1614 · 규칙 :21 :1632 · web_kr :1642 · 위험 R-10 :1714 | TRACE의 상태는 런타임마다 나눠 적는다(`next start` 500 · preview 400) |
| F-11 | VB-2(+ U-3 (A)) | S-5 · S-10 ① · VD-T092-5 · 합격선 9 ⑤ · VD-T092-4를 U-3 (A)대로 미리 가름 — absolute-form: preview 핸들러 도달 · origin 안 바뀜(기록) / `next start` 다른 origin 절대 `Location` 308(기록 — 브라우저는 보내지 않는다 · 엣지 정규화 = T093 M14) | 합격선 9 ④ ⑤ :244–:245 · S-5 :1386 · 미리 적는 판정 :1395 · 결과 S-5 · S-10 :1405 · :1410 · VD-T092-4 · 5 :1521–:1522 | — |
| F-12 | CP-S S7(경로 접기) | VD-T092-4 멈춤 「상류 호출 ≥ 1」에서 URL 파서 · 런타임이 정규 경로로 접은 꼴은 제외(계약 :45) · 계약 :45 접는 꼴 목록에 사실 둘(점 세그먼트 = 두 런타임 · 가운데 역슬래시 = workerd · `next start`는 308) · ⑨ CP-3 5에서 실제 구현으로 재확인 | 합격선 9 ④ :244 · §0-5 #35 :216 · 미리 적는 판정 :1394 · VD-T092-4 :1521 · CP-3 5 :1496 · §4-2 계약 :45 :1613 | 규칙 :24 괄호는 예시 목록 — 접는 꼴의 정본은 계약 :45(빌더 구현에 영향 0 · ⑨ 판정만 쓴다 · G-12) |
| F-13 | VB-3 | D4-1 `GatewayDeps.fetch`를 속성 꼴로 · sg-4 허용 짝 · D5 주석 「Node 환경 변수는 읽지 않는다」 · 렌즈 C가 빌더 지시문의 초안 코드가 가드를 통과하는지 본다 | D4-1 :470 · :486 · D5 :664 · sg-4 :1110 · 렌즈 C :1321 | 초안 코드의 주석에도 금지 토큰(맨 `fetch(` · `process.`)을 두지 않았다 |
| F-14 | VB-4 | VD-T092-6 멈춤에 「헤더 전 정지가 3 s(+ 여유)에 503으로 끝나지 않음」 · C-26 VD 행 신설 = VD-T092-16(멈춤 = 프레임워크 빈 500 · B 헤더 없음 — CP-S S14 확인) · CP-4 1의 「500」은 그 행으로 · 합격선 9 목록 | 합격선 9 ⑥ ⑫ :246 · :252 · D13 ⑨ :1294 · VD 표 머리 :1513 · VD-T092-6 · 16 :1523 · :1533 · 결과 S-11 :1411 · CP-S ↔ ⑨ :1481 · CP-4 1 · 5 :1500 · :1504 · 위험 R-3 :1707 · 브리프 대응 :1554 | 여유 = 0.5 s(3,500 ms — CP-S S11 실측 3,002–3,095 ms) — 값은 설계가 정했다 |
| F-15 | VB-6 | logout ③의 본문 읽기 오류(스트림 오류 · 끊김) = 400 `invalid_request` · 상류 0 · `Set-Cookie` 0(계약 :41 「그 밖」의 읽기 — §0-5 읽기 한 행) · gw-lo에 `[본문 읽기 오류]` 행 · bm-50 = 「③ 통과 전 어디서든 닫는 꼴을 켠다」 | C-19 l :129 · §0-5 #34 :215 · D4-9 logout ③ :623 · 문법 아래 :631 · D6 l :815 · 조각 ⑥ :966 · gw-lo-1 ⑫ :1055 · bm-50 :1207 · 렌즈 B :1320 · §4-2 계약 :41 :1604 · 규칙 :31 :1635 | 행은 gw-lo-1의 ⑫로 두었다(단언이 같다 — 400 · 상류 0 · 쿠키 0) |
| F-16 | VB-7 | rf-1 ④에 `app/` 아래 Next 메타데이터 라우트 이름의 코드 파일 0 · rf-6 심은 표본 · bm-39 한 꼴 · 합격선 6 경로 표 = 정확 집합(`/` · `/_not-found` · `/[lang]` 셋 · `/api/*` 일곱) | D2 :410 · 합격선 6 :237 · 합격선 9 ⑩ :250 · rf-1 · rf-6 :1092 · :1097 · bm-39 :1196 · VD-T092-12 :1529 · CP-2 1 :1487 | 사례 수 변화 0 |
| F-17 | VB-8 | bm-46 셋째 꼴(`includes('true')`)은 동등 변이로 기록하고 죽일 수 있는 꼴(「본문에 `all_devices` 키가 있으면 모든 기기」 → gw-lo-2 ②)로 바꿈 | bm-46 :1203 | — |
| F-18 | VB-13 | gw-or-3에 「요청 origin 자신의 절대 URL → 400」 행 + 변이(같은 origin 절대 URL 허용 — bm-57) | gw-or-3 :1037 · 조각 ② :962 · 인벤토리 :1127 · :1137 · :1140 · 공허 짝 :1146 · bm-57 :1214 | — |
| F-19 | (CP-S 사실 — 증거 report §2 · §4) | S1 · S2 · S6 · S8 · S11 · S12 · S13 · S14 · S15의 사실을 계약 · 규칙 · 설계 자리로 옮김(jose 번들 경로 · `.dev.vars` 규칙 · 런타임 전송 헤더 허용 목록 · 404 · 500 `cache-control` · Next `vary` · chunked · gzip · workerd fetch · isolate 안 promise · 크기 근사 · 마지막 방어선 · 경로 표) · 확정 보정에 S1–S15 결과 표 | C-5 · C-8 · C-12 · C-13 · C-15 · C-18 · C-26 :115–:136 · §0-5 #19 · #24 · #25 · #36 :200 · :205 · :206 · :217 · D4-7 :571 · :575 · §3 결과 표 :1441 · CP-S ↔ ⑨ :1465 · VD 표 :1517–:1533 · CP-4 6 :1505 · CP-5 :1509 · §4-2 계약 :13 · :61 · :74 · :80 · :136 :1592 · :1617 · :1618 · :1620 · :1625 · 규칙 :16 · :44 :1631 · :1639 · `next.config.ts` 주석 :1669 · 위험 R-1 · R-2 :1705–:1706 | 헤더 값 · 쿠키 값 · 토큰은 옮기지 않았다(이름 · 수 · 상태만) |
| F-20 | (규율) | 검증자 둘과 스파이크 마무리 측정자의 Bash `cd` 각 1회(저장소 밖 · 영향 0) — 기록만 · 빌더 지시문 「cd 금지」는 그대로 | (본문 변경 0) | 이 확정본 작성은 `cd`를 쓰지 않았다 |

**읽은 방식 · 다시 센 수**(확정 보정 메모)
- 판정 R-2의 「내부 refresh」는 D4-6의 뜻(refresh 라우트의 회전 포함)으로 읽었다(F-3) · 판정 R-4의 괄호 「jose 주석 정정만」은 dev 초기화 블록을 빼라는 뜻으로 읽었다(F-8 · 〔VA-11〕) · 판정 R-1의 「토큰 사이 공백만」은 정규식(본문 앞뒤 공백 포함)이 정본이라는 뜻으로 읽었다(F-4).
- 다시 센 수: 새 사례 id 69 그대로(+ gw-rj-5 − ad-11) · 계획 수 203(= 202 + 4 − 3) · 조각별 11 · 13 · 40 · 26 · 40 · 31 · 42 · `--dir tests` 계획 274 · 넓힌 범위 계획 627 · 변이 56(bm-1–bm-57 · bm-42 지움) · §0-5 36항목(닫힘 8 · 읽기 12 · 강제 3 · 위임된 선택 9 · 남는 선택 1 · 범위 이동 3) · VD-T092-1–16 · 합격선 9 ①–⑫ · 위험 R-1–R-32. T089 몫(331 · 325 · 353)과 T089 조각 정규식 7줄(:976–:982)은 r1과 같다. (확정 v1의 수다 — 확정 검증(G-1 · G-4) 뒤의 수는 부록 C 끝 줄)

## 부록 C. 확정 검증 대응표(VFA · VFB → G)

입력 = 확정 검증 `.superpowers/t092/reviews/verify-final-A.md`(VFA-1–VFA-8) · `.superpowers/t092/reviews/verify-final-B.md`(VFB-1–VFB-14) / 판정 = `.superpowers/t092/decisions-controller.md` 「확정본 검증 처리(2026-12-02)」의 G-1–G-19 / 고치기 전 바이트 사본 = `.superpowers/t092/design/design-final-v1.md`(1,837줄 · sha256 `81abeb00d854…`) / 「바뀐 자리」의 줄은 이 판의 줄이다(머리 :4 · :12 · :17 · :32–:33의 상태 · 경과 · 입력 · 표기 줄도 이 처리로 고쳤다) — 부록 B의 줄 번호 · 수는 확정 v1 기준 그대로다 / G-19(컨트롤러의 Bash `cd` 1회 — 규율)는 기록뿐이라 본문 변경 0이다.

| 지적 id | 심각도 | G | 바뀐 자리(줄) |
|---|---|---|---|
| VFA-1 | LOW | G-3 | C-19 t :130 · D4-2 `respond` :503 · D4-6 `closing` 정의 :547 · 「응답 한 자리」 :549 · 최종 방어선 :554 · D4-9 callback ⓪ :621 · logout ① · ③′ :626 · gw-cs-2 :1056 · gw-lo-1 ⑫ :1058 · D10 공허 짝 :1149 · bm-50 :1209 · 렌즈 A :1321 · D14 t :1354 · 위험 R-28 :1739 — 밖에서 보이는 동작 · 계약 · 규칙 문장 · 수 변화 0 |
| VFA-2 | NIT | G-2 | §4-2 계약 :41 :1608(「:15와 같다」 → 「§Worker · 환경의 `redirect_uri` 문장과 같다」 · 기존 「오지 않는다」 문장과 한 문장) · §0-1 U-3 :65 · §0-5 표의 수 · 표 밖 U-3 :221–:222 · 〔92-9〕 :310 · 규칙 :31 :1642 · web_kr :1649 |
| VFA-3 | NIT | G-9 | C-25 :136 · §0-5 #18 :200 · #26 :208 · D5 끊긴 요청 :756 · 렌즈 C :1323 · §4-2 계약 :41 :1607 · 규칙 새 불릿 :1647 · web_kr :1649 · 위험 R-32 :1743 — 시험은 더하지 않았다 |
| VFA-4 | NIT | G-10 | §5-2 T093 D-5 :1758 |
| VFA-5 | NIT | G-11 | §4-3 T093 행 :1700 |
| VFA-6 | NIT | G-5 | 합격선 9 ② :244 · ⑩ :252 · D11 치환본 :1244 · CP-0 :1373 · 못 잰 것 :1464 · CP-S ↔ ⑨ :1472 · :1482 · CP-2 1 :1489 · 여섯째 번호 줄 :1512 · VD-T092-2 :1521 · VD-T092-12 :1531 |
| VFA-7 | NIT | G-12 | 부록 B F-12 비고 :1832(규칙 :24의 접는 꼴 괄호는 고치지 않는다 — G-1의 규칙 :24 초안은 `Location` 구절뿐이다) |
| VFA-8 | NIT | G-13 | ① §0-3 절 제목 :106 · ② D14 :1356 · ③ 렌즈 A :1321 · ④ 부록 B 메모 :1843 |
| VFB-1 | MEDIUM | G-1 | §0-5 설명 :179 · #37 :219 · 표의 수 :221 · 〔92-9〕 :310 · 렌즈 A :1321 · S-10 결과 :1412 · S7 결과 :1453 · CP-3 5 :1498 · VD-T092-4 :1523 · §4-1 :1571–:1572 · §4-2 계약 :45 :1616 · :55 :1619 · 규칙 :24 · :25 :1638–:1639 · web_kr :1649 · §5-3 :1774 · 부록 B 메모 :1844 — 계약 :55 머리 괄호와 규칙 :24 · :25(「같은 origin 경로」를 프레임워크 리디렉션 `Location`에 거는 문장)는 :45 새 문장과 어긋나지 않게 같은 뜻으로 맞췄다 |
| VFB-2 | MEDIUM | G-2 | §4-2 계약 :41 :1608 · 규칙 :31 :1642 · web_kr :1649 · §0-1 U-3 :65 · §0-5 표의 수 · 표 밖 U-3 :221–:222 · 〔92-9〕 :310 — U-3 결정의 뜻 그대로 |
| VFB-3 | LOW | G-6 | CP-S S-5 :1388 · CP-3 3 :1496 |
| VFB-4 | LOW | G-7 | C-8 ② :119 · C-26 :137 · §0-5 #14 :196 · 합격선 9 ⑫ :254 · S-11 결과 :1413 · S14 결과 :1460 · CP-4 1 :1502 · CP-4 5 :1506 · VD-T092-11 :1530 · VD-T092-16 :1535 |
| VFB-5 | LOW | G-8 | §0-2 U-7 :101 · §0-5 #19 :201 · D11 적대 헤더 :1253 · CP-S 절차 머리 :1383 · S-8 결과 :1410 · S6 결과 :1452 · 못 잰 것 :1464 · CP-S ↔ ⑨ VD-T092-13 :1476 · CP-4 머리 :1501 · VD-T092-13 :1532 |
| VFB-6 | LOW | G-3 | C-19 t :130 · D4-2 `respond` :503 · D4-6 `closing` 정의 :547 · 「응답 한 자리」 :549 · 최종 방어선 :554 · D4-9 callback ⓪ :621 · logout ① · ③′ :626 · gw-cs-2 :1056 · gw-lo-1 ⑫ :1058 · D10 공허 짝 :1149 · bm-50 :1209 · 렌즈 A :1321 · D14 t :1354 · 위험 R-28 :1739 — (b)(gw-rj-3에 CSRF 판정 중 예외 행)는 두지 않았다 |
| VFB-7 | LOW | G-4 | gw-rj-5 :1072(`it.each` 2 — `[시계]` · `[url 던짐]`) · 하네스 :950 · bm-56 :1215 · 수: 머리 :38 · 합격선 3 · 4 :236–:237 · §1-3 :291 · 조각 ③ :966 · 누적 :1014–:1018 · gw 머리 :1026 · 인벤토리 :1124 · :1130 · :1139 · 확정 → 확정 검증의 차 :1143 · D13 ⑦ 뒤 :1294 · 부록 B 메모 :1844 |
| VFB-8 | LOW | G-5 | 합격선 9 ② :244 · ⑩ :252 · D11 치환본 :1244 · CP-0 :1373 · 못 잰 것 :1464 · CP-S ↔ ⑨ :1472 · :1482 · CP-2 1 :1489 · 여섯째 번호 줄 :1512 · VD-T092-2 :1521 · VD-T092-12 :1531 |
| VFB-9 | NIT | G-10 | §5-2 T093 D-5 :1758 |
| VFB-10 | NIT | G-14 | §4-2 계약 :74 :1622 · §0-5 #36 :218 |
| VFB-11 | NIT | G-15 | D2 :412 · rf-1 ④ :1094 · rf-6 :1099 · bm-39 :1199 — 수 변화 0 |
| VFB-12 | NIT | G-16 | ① D4-8 :606 · :611 · gw-rj-4 :1071 ② gw-lo-1 ⑫ :1058 ③ ad-11 행을 뺐다(:1086과 :1087 사이) · bm-42 행을 뺐다(:1201과 :1202 사이) ④ 이름 규칙 :953 |
| VFB-13 | NIT | G-17 | D4-6 로그 :553 |
| VFB-14 | NIT | G-18 | ① 합격선 9 ⑥ :248 · CP-4 5 :1506 · VD-T092-6 :1525 ② S7 결과 :1453 · VD-T092-4 :1523 ③ S-5 결과 :1407 · S3 결과 :1449 |

- 다시 센 수(이 판 · 저장소 밖 대조 스크립트로 확인): 새 사례 id 69(D9 표 행 69 — ad-11 행을 뺐다) · 계획 수 204(= 203 + gw-rj-5 `[url 던짐]` 1) · 조각별 11 · 13 · 41 · 26 · 40 · 31 · 42 · `--dir tests` 누적 71 → 82 · 95 · 136 · 162 · 202 · 233 · 275 · 합격선 3 N 275 · 합격선 4 M 628 · 변이 56(표 행 56 — bm-42 행을 뺐다) · §0-5 37항목(닫힘 8 · 읽기 13 · 강제 3 · 위임된 선택 9 · 남는 선택 1 · 범위 이동 3) · §4-2 계약 초안 37행 · 규칙 초안 13행 · VD-T092-1–16 · 합격선 9 ①–⑫ · 위험 R-1–R-32 · T089 몫(331 · 325 · 353) · T089 조각 정규식 7줄 · 새 사례 판정 정규식 10줄 · logout 문법 줄은 확정 v1과 바이트 같다 · 인벤토리대로 합성한 gw 이름 154가 판정 정규식 여섯에 7 · 13 · 41 · 23 · 39 · 31로 겹침 0 · 빠짐 0 · 표 49개 열 어긋남 0 · 울타리 12쌍 · 위생(로컬 경로 · 임시 디렉터리 경로 · 사설 IP · 이메일 · 토큰 꼴 · CR · 역슬래시-u 이스케이프) 0.

**고침 검증 대응표(VXA · VXB → H)** — 입력 = 고침 검증 `.superpowers/t092/reviews/verify-fix-A.md`(VXA-1–VXA-9 · approve) · `.superpowers/t092/reviews/verify-fix-B.md`(VXB-1–VXB-6 · approve) / 판정 = `.superpowers/t092/decisions-controller.md` 「고침 검증 처리(2026-12-02)」의 H-1–H-12 / 문장 수준이라 r 판 없이 컨트롤러가 고쳤다 · 위 G 표의 줄은 이 처리 전의 줄이다.

| 지적 id | 심각도 | H | 바뀐 자리 |
|---|---|---|---|
| VXA-1 · VXB-3 | LOW | H-1 | §4-2 계약 :41 행(「이 주소(그 origin 포함)를 만들 때 BFF 코드는 …」) · 규칙 :31 행(「for this URL the BFF reads only `request.url`」) · §0-5 표 밖 U-3 줄 · web_kr pending — U-3 · G-2의 뜻 그대로 |
| VXA-2 | LOW | H-2 | 규칙 「BFF contract」 새 불릿 괄호(플래그가 강제를 경고로 바꾸고 그 뒤에야 래퍼 키가 효과를 낸다) · §0-5 #18 · web_kr pending — 지시(둘 다 두지 않는다)는 그대로 |
| VXA-3 | LOW | H-3 | ⑨ CP-2 1 · 2(거름 없는 `vitest list --exclude "scripts/**"` · 뒤 대조는 OpenNext 빌드 뒤) · CP-0 · D11 예외 문장 · 합격선 9 ⑩ · VD-T092-12 · CP-S ↔ ⑨ VD-T092-10 · 11 · 12 행 |
| VXA-4 · VXB-2 | LOW | H-4 | 합격선 9 ④ · VD-T092-4(무엇 · 멈춤 — 「계약 :45 판정을 어김: 다른 origin이거나 해석된 pathname이 `//`로 시작」) · CP-3 5(해석된 pathname의 `//` 시작 여부를 적는다) |
| VXA-5 · VXB-1 | NIT · LOW | H-5 | gw-lo-1 ⑫ 요청 꼴(init은 `RequestInit`으로 단언하거나 변수로 — 객체 리터럴이면 TS2353) |
| VXA-6 | NIT | H-6 | §4-2 계약 :100 행 새로(「(`return_to`와 callback 302 `Location` — …)」) · §4-1 계약 자리 목록 · §0-5 #37 근거 · 표의 수 줄 |
| VXA-7 | NIT | H-7 | §5-2 T093 D-5(거름은 적재된 비밀 전체 — WR `cli.js`:72497 · :72506–:72526) |
| VXA-8 · VXB-6 | NIT | H-8 | §4-2 계약 :74 행 인용문에서 「F-19」를 뺐다 |
| VXA-9 | NIT | H-9 | 〔92-12〕 · 위험 R-30 · 표기 줄 — 「t077 G-6」 |
| VXB-4 | NIT | H-10 | gw-cs-1 단언(`[logout]` 행은 `x-end-session-url` 0도) |
| VXB-5 | NIT | H-11 | CP-2 1 · 합격선 9 ② · VD-T092-2 · 못 잰 것 · CP-S ↔ ⑨ VD-T092-2 행 · 여섯째 번호 줄(vitest 몫 = 수집 실행 + 컨트롤러 최종 관찰의 몸체 실행 · 몸체에서 뜰 길은 C-3으로 구조상 0) |
| (작성자 열린 질문 4) | — | H-12 | 본문 변경 0 — 부록 B의 줄 번호는 확정 v1 기준 그대로 둔다(이력) |

- 같은 처리에서 D13 「커밋 ①」 행에 `tests/agents/codex-parity.tests.ps1`의 기대 deny 29 → 31(+ 주석 한 줄)을 더했다 — `claude-1`이 deny 수를 고정해 Q8 두 줄로 빨강(`11 passed, 1 failed`)이 된 것을 컨트롤러가 관찰했다(T076 선례 27 → 29 · 고친 뒤 `12 passed, 0 failed`).
- 다시 센 수(H 뒤): 새 사례 id 69 · 계획 204 · 조각 11 · 13 · 41 · 26 · 40 · 31 · 42 · N 275 · M 628 · 변이 56 · §0-5 37항목 그대로 · §4-2 계약 초안 38행(+ :100 — H-6) · 규칙 초안 13행.
