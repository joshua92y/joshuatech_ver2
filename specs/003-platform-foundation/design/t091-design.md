# T091 설계: `apps/web` 스캐폴드 — Next.js 16.4.6 + OpenNext lean · 콘텐츠 생성 단계 → T089 image-loader 6 · T087 로컬 7 PASS

- **상태**
  - **확정(2026-11-30) = r2 본문 + 확정 보정(컨트롤러 — r2 재검증 LOW 2 · NIT 9 + 확정본 대조 검증 LOW 1 · NIT 5 · 부록 C).** r2는 r1에 검증 A(VA-1–VA-11)와 검증 B(VB-1–VB-14)의 지적을 반영한 판이고(대응 = 부록 B), r1은 비판 A · B와 사용자 결정 5–7 · 컨트롤러 결정(「비판 r0 처리」)을 반영한 판이다(대응 = 부록 A). 「결정됨」은 사용자 결정 1–7(§0-1)과 컨트롤러 결정(§0-3)이고, 남은 것은 조건부 질문(U-4 · U-5 · U-6 · U-7 · U-8 — §0-2)뿐이다. r2와 확정 보정에서 사용자 결정을 바꾼 것은 0이다.
  - 경과
    1. 사전 조사 워크플로 `wf_9874acfd-d4c`(2026-11-27 — 조사 3 → 반박 검증 3 → 종합 1 · refuted 0) → 브리프 `.superpowers/t091/research/brief-20261127.md`
    2. 사용자 결정 넷(2026-11-30 — 질문 1 = (A) · 질문 2 = (가) · 질문 3 = B-13 둘 다 켬 · T086-a 공개) → 커밋 `8abb03c` · `95b8e97` · `6e45e3e` · `f988fa8` → push · PR #2 CI 초록
    3. 설계 워크플로 `wf_3bca2a8b-852`: 조사 R1(계약 · 시험 정본) · R2(스택 통합 · 의존 사전 해석) · R3(생성 · 경계 · 형 검사 · UI) → 초안 r0(1174줄 · sha256 `ef301fc7…`) → 비판 A(**revise** — HIGH 2 · MEDIUM 6 · LOW 11 · NIT 6) · 비판 B(**조건부 승인 — r1 필요** — HIGH 1 · MEDIUM 7 · LOW 8 · INFO 9)
    4. 사용자 결정 5–7(2026-11-30 — U-1 = (A) · U-3 = (a) · U-2 = (가)) · 컨트롤러 결정(비판 r0 처리 — A-1–A-25 · B-1–B-16 · I-1–I-9 전부 받음)
    5. 워크플로 `wf_c985878f-c63`: r1(1344줄 · sha256 `1f5ecae9…`) → 검증 A(**revise** — HIGH 0 · MEDIUM 1 · LOW 3 · NIT 7) · 검증 B(**approve** — HIGH 0 · MEDIUM 0 · LOW 7 · NIT 7) → r2(1409줄 · sha256 `fafbf156…`) → 재검증 A(**approve** — HIGH 0 · MEDIUM 0 · LOW 1 · NIT 6) · 재검증 B(**approve** — HIGH 0 · MEDIUM 0 · LOW 1 · NIT 3)
    6. 컨트롤러 확정 보정 결정(2026-11-30 — 결정 문서 「검증 r1 · r2 결과」 · 11건 전부 받음 · 사용자 결정 변경 0) → 워크플로 `wf_7c6a1484-c5a`: 확정본 작성 → 대조 검증(**approve** — HIGH 0 · MEDIUM 0 · LOW 1 · NIT 5) → 컨트롤러 보정(VF-1–VF-6 전부 받음) → **확정본(이 문서 — 대응 = 부록 C)**
  - 과제가 닫힌 뒤에는 고치지 않는다(`.claude/rules/specs.md` design 규칙). 달라진 점은 「정정 노트」 절(부록 A 앞)에 덧붙인다.
- **입력**
  - 조사 `.superpowers/t091/research/R1-contract.md` · `R2-stack.md` · `R3-integration.md`. 인용은 〔R1 §4-1〕 · 〔R2 A-2-3〕 · 〔R3 §2-2〕 꼴로 한다.
  - 브리프 `.superpowers/t091/research/brief-20261127.md`. 인용은 〔브리프 [n]〕(「확인된 사실과 출처」 번호 — 반박 검증 통과본)이다.
  - 비판 `.superpowers/t091/reviews/critique-A-r0.md` · `critique-B-r0.md`. 인용은 〔A-n〕 · 〔B-n〕 · 〔I-n〕(비판 B 탐침 기록)이다 — 앞 과제 비판의 항목은 「t090 〔B-n〕」처럼 과제를 앞에 붙여 가른다. 비판 B의 탐침 원천(`<scratch>/t091/critic-b/`)은 구현 참조가 아니다 — 결과 · 로그만 인용한다.
  - 검증(r1) `.superpowers/t091/reviews/verify-A-r1.md` · `verify-B-r1.md`. 인용은 〔VA-n〕 · 〔VB-n〕 · 〔VP-n〕(검증 B 탐침 기록 — 저장소 밖 사본 · 컨테이너에서 잰 결과)이다. 검증 B의 탐침 원천(`<scratch>/t091/verify-b/`)도 구현 참조가 아니다 — 결과만 인용한다.
  - 검증(r2) `.superpowers/t091/reviews/verify-A-r2.md` · `verify-B-r2.md`. 인용은 〔VA2-n〕 · 〔VB2-n〕 · 〔VP2-n〕이다. 처리는 결정 문서 「검증 r1 · r2 결과」 절이 정본이다(대응 = 부록 C).
  - 확정본 대조 검증 `.superpowers/t091/reviews/verify-final.md`. 인용은 〔VF-n〕 · 〔VFP-n〕(대조 검증 탐침)이다. 처리는 결정 문서 「확정본 대조 검증」 절이 정본이다(대응 = 부록 C 끝 표).
  - **컨트롤러 결정 `.superpowers/t091/decisions-controller.md`(정본 · gitignore)** — 「사용자 결정」 1–7 · 「비판 r0 처리」 · 「검증 r1 · r2 결과」 절. 이 문서와 다르면 결정 문서를 따른다.
  - 증거(저장소 안 · gitignore)
    - `.superpowers/t091/evidence/preresolve/` = 〔사전 해석〕(R2 · 2026-11-30 03:59Z–04:35Z): `expected-pnpm-lock.yaml`(sha256 `60712f9bd038e38c…`) · `expected-web-package.json` · `lock.diff` · `new-packages.tsv` · `summary.{json,txt}` · `sizes.txt` · `expiry.txt` · `candidates.txt` · `forecast-wrangler-4.169.0/` · `tools/rerun.sh` · `logs/`
    - `.superpowers/t091/evidence/r1/` — 실행 로그 `runs/` · 외부 원문 사본 `ext/`(Next 16.4.6 · @opennextjs/cloudflare 1.20.19 · @opennextjs/aws 4.2.1 · wrangler 4.169.0 스키마 발췌 · jose)
    - `.superpowers/t091/evidence/r3/` — 로그 `logs/` · 탐침 원천 `probe-src/`. **`probe-src/`는 측정 전용이다 — 구현 참조 금지 · 빌더 지시문에서 뺀다.**
  - 선례: `design/t090-design.md`(인용 「t090:줄」) · `design/t086-design.md`(「t086:줄」) · `design/build-notes.md`
- **기준**
  - HEAD `f988fa8`(브랜치 `003-platform-foundation`). 이 문서의 저장소 줄 번호는 모두 HEAD 실물이다. 패키지 근거는 「패키지@판 경로:줄」(레지스트리 tarball과 같은 파일 — 저장소 밖 사본에서 읽었다)이다.
  - Node v24.11.1 · pnpm 10.34.9(package.json:4) · `minimumReleaseAge: 4320`(pnpm-workspace.yaml:10) · `blockExoticSubdeps: true`(:15) · `trustPolicy: no-downgrade`(:21)
- **표기**
  - 「실측」 = 이 설계 · 조사 · 비판이 직접 돌리거나 원문을 읽어 확인한 것. 「추론」 = 실측 전 판단이다. §3 VD로 넘긴다.
  - DC-n = 이어받은 결정(§0-1) · U-n = 조건부 사용자 질문(§0-2) · C-n = 컨트롤러 결정(§0-3) · W-n = 문면 · plan 고정값 정정 기록(§0-4) · 〔91-n〕 = report 편차 후보(§1-4) · CP-n = 컨트롤러 측정 절차(§3) · TE = 외부 전송 끔 env 묶음(C-23)
  - 시험 id
    - `h-n`(T087 `e2e/hello.spec.ts`) · `G0-2` · `G14-n`(T089 `apps/web/src/lib/gateway.test.ts`) = 기존 시험이다. **고치지 않는다.**
    - T091 새 시험(D14): `wc` wrangler · `nc` next.config · `oc` open-next.config · `ts` tsconfig · `pk` package.json · `il` 이미지 폴백 · `dc` 사전 · `rt` `/` 라우트 · `tk` 토큰 · `cp` 컴포넌트 · `pg` 페이지 · `nt` 산출 모드 가드 · `gc` 생성 단계 · `bd` 경계
    - `wm-n` = T091 변이(D15) — t090의 `mu-n`과 섞이지 않게 접두를 따로 둔다.
  - `<repo>` = 저장소 루트 · `<scratch>` = 저장소 밖 임시 사본 · `<port>` = 루프백 포트 · `<tmp>` = mkdtemp 디렉터리 · `<날짜>` = 그 커밋 날짜(문서 안 표기)
- **과제 문면**(tasks.md:246 그대로)
  > 「`apps/web` 스캐폴드: Next.js 16.3.4 App Router, `app/[lang]/{layout,page}.tsx`(`generateStaticParams(['ko','en','ja'])`, `dynamicParams=false`, 사전 JSON `src/i18n/{ko,en,ja}.json`), `app/route.ts`(`/` → 302 로케일), hello 페이지(학습 노트 목록·프로젝트 소개·i18n 전환·번역 없음 배지), `src/design/tokens/{primitive,semantic,component}.css` + 최소 컴포넌트(Layout slot·Card·Badge·Nav — Material 어휘, 소스 소유), `next.config.ts`(`images.loader custom` + `src/lib/image-loader.ts` `/cdn-cgi/image/…` + 변환 오류 시 원본 폴백, **`serverExternalPackages: ['jose']` 유지** — OpenNext workerd howto가 조건부 export 패키지를 이 목록에 넣으라고 명시하며 제거하면 서버 번들에서 빠진다; 이 근거를 파일 주석으로 남긴다), `open-next.config.ts`(staticAssetsIncrementalCache + enableCacheInterception), `wrangler.jsonc`(name `joshuatech-web`, assets `.open-next/assets` binding ASSETS, `run_worker_first: ["/api/*"]` — **`/ko`·`/en`·`/ja` 같은 페이지 경로는 넣지 않는다**(자산으로 서빙될 수 있는 요청까지 Worker 호출로 계상됨), **Workers Caching `[cache]`는 비활성 기본값을 명시적으로 유지**(활성화하면 자산 요청까지 과금), `compatibility_date 2026-08-04`, flags `nodejs_compat`·`global_fetch_strictly_public`, 바인딩 없음, `observability: {enabled: true, head_sampling_rate: 1}`, vars `IDENTITY_M2M_URL=https://identity-m2m-prod.joshuatech.dev`; `env.preview`: name `joshuatech-web-preview`, 커스텀 도메인 `preview.joshuatech.dev`, `IDENTITY_M2M_URL=https://identity-m2m-dev.joshuatech.dev`) — Next 16.3 prefetch 루프(#1334) 확인, 미해결 시 16.3.4 유지 + `enableCacheInterception: false` 임시(수정 PR #1348 포함 패치 뒤 재활성) + CPU p95 두 구성 실측(16.2.x 다운그레이드 금지 — ADR 0004)」
- **규약**
  - 「Tests MUST be written and FAIL before implementation」(tasks.md:371) · 「T090 ∥ T091」(:381 — T090은 닫혔다 · tick 89/119) · 헌법 II
  - 승인된 spec · plan · tasks와 T087 · T089 시험은 불변 입력이다. 어긋나면 §0-4 정정 기록 · 〔91-n〕 · 사용자 질문으로 적는다.
  - T092(BFF) · T093(CI · 측정 · 배포) · T095(E2E)의 일은 끌어오지 않는다. 경계는 §1-5 표다.

## 0. 이어받은 결정 · 열린 결정

### 0-1. 이어받은 결정(바꾸지 않는다)

| 결정 | 근거 | 이 설계에서 |
|---|---|---|
| **DC-1** 판 고정 (A) | 결정 문서 「사용자 결정」 1 · 〔브리프 질문 1〕 | D3 · D4–D6 · ADR 0011(§4-2) · §0-4 |
| **DC-2** 2.5 MiB gzip = 자체 성능 예산(T088 · spec 변경 0) | 「사용자 결정」 2 · 〔브리프 질문 2〕 | ADR 0011 근거 정정 · VD-T091-7 · 8(기록만 — 게이트 아님) |
| **DC-3** B-13 — pnpm@10.34.9 · `blockExoticSubdeps` · `trustPolicy: no-downgrade` | 「사용자 결정」 3 · build-notes.md:5864–:5878 | D3 ⓪ — 강등 · exotic이 나오면 우회 없이 멈추고 U-4 |
| **DC-4** T086-a — 노트 001 · 002 `draft: false` | 「사용자 결정」 4 · build-notes.md:5880–:5885 | h-2 · h-5가 T091 뒤 초록 대상이다(§1-3) |
| **DC-5** U-1 = **(A) 권고 세트 설치** — next 16.4.6 · react · react-dom 19.3.1 · @opennextjs/cloudflare 1.20.19 · wrangler(설치 시각에 숙성 3일을 채운 최신 — 14:25Z 전이면 4.168.0) · typescript 5.9.3 · @types/node 24.19.4 · @types/react 19.3.3 · @types/react-dom 19.3.0 · `@jt/content` `workspace:*`. 승인 범위 = 직접 판 + 같은 정책 아래 그 시각의 전이 해석. 재생성 lock이 승인본(sha256 `60712f9b…`)과 숙성 창 밖으로 다르거나 새 이름 · 강등 · exotic · 새 설치 스크립트 이름이면 멈추고 다시 여쭌다(U-4). 설치 시점 = 설계 확정(커밋 ①) 직후 | 「사용자 결정」 5(2026-11-30 06:3xZ) | D3 ⓪ · 합격선 1 · D17 커밋 ② |
| **DC-6** U-3 = **(a) `observability.redact_query_string: true`** — 호출 로그는 유지한다. 효과 확인 = T093 preview 배포 뒤 VD-T091-16(`?code=x&state=y` 요청 → 로그 확인). 효과가 없으면 (b) `observability.logs.invocation_logs: false`(`logs`는 `observability` 안의 속성 — 〔VA-9〕)로 바꾸고 한 줄 알린다. 계약 bff-api.md:127 · web.md:43(+ web_kr translation-pending)에 「지우도록 설정한다(효과 확인 = T093 VD-T091-16)」 꼴 한 문장 | 「사용자 결정」 6(06:4xZ) | D6 · wc-5 · wc-8 · §4-2 · 〔91-3〕 · 〔91-18〕 |
| **DC-7** U-2 = **(가) ADR 0011이 0004 lean 줄 두 문구의 읽는 법도 적는다** — 「`images.unoptimized`」 → 커스텀 로더(`next/image` `loader: 'custom'`)로 읽는다(바인딩 0 · IMAGES 미선언은 그대로) · 「동적인 것은 BFF Route Handler만」 → `/` 로케일 302 Route Handler(FR-027)는 의도된 예외(상태 0 · 쿠키 0 · 상류 호출 0). 「0004와의 관계」 단락 = 「lean 구성은 0004 그대로이되 두 문구의 읽는 법은 위 단락을 따른다」 | 「사용자 결정」 7(06:5xZ) | ADR 0011 · 〔91-6〕 · 〔91-7〕 = 정합(알림) |
| t086 T091 인계 | t086:999(T091 항목) · :954(§4-3 T091 행) · :84–:88(클라이언트 규약) · :186–:196(h 표) · VD-T086-5 · 6(:762–:763) · VD-T087-3 · 5(:781 · :783) · VD-T089-5(:769) · VD-T092-2(:778 — T092로 · W-22) | D4–D13 · §3 · 클라이언트 규약은 C-11 |
| t090 T091 인계 | t090:1248–:1264(생성 스크립트 · t090 〔B-8〕 조건부 exports · html 0 · 형 검사 · infra.md 주입) · :1266–:1267(T093 순서 · 110 이름 가드) · :1271(T095) | D7 · D8 · D9 · §5-2 |
| K-11 | build-notes.md:5813 | gc-7 · 시험 도우미의 자식 env 허용 목록(C-20) |
| 브리프 「T091 때 실측」 · 「미확인 · 남은 질문」 | brief :32–:40 · :64–:70 · :94–:101 · :141–:155 | §3 대응 표 · W-20 |

DC-1이 이 설계에 정하는 것
- Next 16.4.6 · @opennextjs/cloudflare 1.20.19 · wrangler = **설치 시각에** 숙성 3일을 채운 최신 4.x(D3 시각 창 표).
- 새 ADR 0011이 ADR 0004의 판 고정 · prefetch 핀 규칙을 대체한다. lean 구성 · 예산 · 페이지 GET Worker 경유 수용 · D19 부록은 0004 그대로다 — lean 줄 두 문구의 읽는 법만 0011이 적는다(DC-7).
- T091 문면 · plan 고정값과의 차이는 §0-4(W-n)에 적는다. 결정 1이 「T091 설계 정정 노트」라 부른 기록이 §0-4다 — 끝의 「정정 노트」 절(과제가 닫힌 뒤 덧붙이는 자리)과는 다르다. 승인 문면은 고치지 않는다.

**질문 기록**(r0 §0-2 — 고른 것과 대가 · 되돌릴 때 다시 볼 자료)

| 질문 | 고른 것 | 고르지 않은 것과 그 대가 |
|---|---|---|
| U-1 의존 설치 | (A) 권고 세트(DC-5) | (B) OpenNext · wrangler를 T093으로 미룸 — `wrangler.jsonc` · `open-next.config.ts`가 실행 검증 없이 커밋되고 `ensureAssetsConfig`(`html_handling` 검사)는 OpenNext 빌드에서만 돈다. **결정 1 · 2의 T091 측정(빌드 · 미리보기 · 프리페치 on/off · dry-run 크기)을 T093으로 옮기는 것이라 결정 변경이다**(〔A-12〕). (C) 보류 — T091 정지 |
| U-3 Workers Logs URL 쿼리 | (a) `redact_query_string: true`(DC-6) | (b) `observability.logs.invocation_logs: false` — 호출 메타데이터(메서드 · URL · 상태 · 소요)를 잃는다. (c) 받아들이고 편차 기록 — `code` · `state`가 Workers Logs에 최대 3일 남을 수 있다. 다만 callback은 PKCE(verifier = 봉인 쿠키) + `client_secret_post`라 로그에 남은 `code`만으로는 교환할 수 없고 1회용이다(〔I-8〕). 그래도 계약 「로그 어디에도」(bff-api.md:129 · web.md:43)와 어긋난다 |
| U-2 ADR 0011 범위 | (가) 두 문구의 읽는 법(DC-7) | (나) 편차 기록만 — 0004만 읽은 사람(에이전트 포함)이 `images.unoptimized`를 「고칠」 위험이 남는다. (다) 0004에 맞춤 — FR-030 · bff-api.md:100 · T089 G14 · tasks.md:246 위반이라 사실상 불가 |

### 0-2. 조건부 사용자 질문(그 상황이 생길 때만 — 미리 답을 받지 않는다 · 순서 · 시점은 §5-3)

| id | 생기는 때 | 질문 | 자료 |
|---|---|---|---|
| U-4 | ⓪ 해석 · 재생성에서 `ERR_PNPM_TRUST_DOWNGRADE` · `ERR_PNPM_EXOTIC_SUBDEP` · 새 이름 · 새 설치 스크립트 이름 · 승인본 대비 숙성 창 밖 차이 | `trustPolicyExclude` 정확 판 + 근거 vs 그 의존 빼기 · 판 바꾸기 | DC-3 · DC-5 · pnpm-workspace.yaml:17–:21 |
| U-5 | VD-T091-10에서 ADR 0011 폴백(원인별 ① · ②)을 다 써도 프리페치 가드(30초 ≤ 10)를 넘음 | 판 · 구성 결정(16.4 다음 패치 기다림 · 링크 꼴 축소 등) | ADR 0011 「폭주 시 폴백」 |
| U-6 | T092 착수(시험 형 검사를 켤 때) | `apps/web/src/lib/__tests__/fake-upstream.ts:133` `ReturnType<typeof vi.fn>`(TS2348 23건 원인) 형 고침 = 승인된 시험 도우미 수정 | 〔R3 §3-4〕 · C-2 |
| U-7 | VD-T091-1 실패(typescript 5.9.3 + Next CLI 형 검사) | typescript 6.0.3(plan 「5.x」 편차 · typescript-eslint peer `<6.1.0` 안) | 〔R3 §3-3〕 · C-1 |
| **U-8**(새 — 〔A-10〕) | VD-T091-4(= VD-T087-3) 탐침 사본에서 (a) 요청 기록기(CP-4 0 — 〔VB-5〕)에 프리페치 요청은 있는데 `Next-Router-Prefetch` 값이 `'1'`이 아니다(`'2'` · `'3'` · 헤더 없음) (b) 탐침 링크 꼴을 다시 확인해도 프리페치 요청 자체가 0이다(〔VA-8〕) (c) 프리페치 링크만 둔 정상 페이지에서도 30초 수가 상한 10에 닿는다 | (a) · (c): T087 계수기의 헤더 값 · 상한(승인된 시험 `e2e/lib/site-probe.ts`:137–:156 변경) — t086이 정한 단계 그대로 「헤더 이름 · 상한 = 사용자 결정」 · (b): h-9의 공허 방지를 무엇으로 둘지(탐침 링크 꼴 · 받아들인 위험) | t086-design.md:781 · 〔R1 §2-5〕 · site-probe.ts:147(값 `'1'`인 요청만 센다) · CP-4 기록기 분포 |

- 질문이 아닌 보고(VD 칸에 적힌 것): VD-T091-4의 실제 사이트 n > 0(ADR 0004:30 전제 확인 — 기록 · 사용자 보고) · VD-T091-13 오류(jose를 T091에 당길지 — 멈추고 여쭘) · VD-T091-16 무효(DC-6 (b)로 바꾸고 한 줄 알림).

### 0-3. 컨트롤러 결정(최종 꼴 — 마감 보고에서 한 줄씩 알린다)

| # | 항목 | 정함 | 근거 | 자리 |
|---|---|---|---|---|
| C-1 | TypeScript 판 | **5.9.3**(plan 「TypeScript 5.x」 그대로 · 편차 0). JS API가 있다 · typescript-eslint 8.74.0 peer `>=4.8.4 <6.1.0` 안 · Next 최소 권장 5.1.0. 5.9의 Next CLI 형 검사는 최소 앱으로 사전 양성(〔I-4〕 — Windows · Linux 「Finished TypeScript」) → 실물은 VD-T091-1 · 실패면 U-7 | plan.md:15 · 〔R3 §3-3〕 · 〔R2 0-1〕 | D3 · D7 |
| C-2 | 형 검사 범위 | `tsconfig.build.json`(시험 제외)을 `next build`(`typescript.tsconfigPath`) · `typecheck` 관문에 쓴다. 전체 `tsconfig.json`(시험 포함)은 **오류 파일 집합 ⊆ {`src/lib/gateway.test.ts`, `src/lib/__tests__/**`}(T089) · T091 파일 0**을 합격선 4로 보고(〔B-13〕), 수는 기록한다(예상 24 = TS2348 23 + TS2307 1). 시험 형 검사 관문은 T092(그때 U-6) · e2e 형 검사는 T093 이후(기록 15건 — 〔R3 §3-6〕) | 〔R3 §3-4〕 · t086:1285–:1287(정정 노트 34) | D7 · 합격선 4 |
| C-3 | packages/content 변경(T090 산출물) | ① `exports` 조건부 꼴(`react-server` · `browser` · `worker` · `workerd` · `edge-light` → `./src/node-only.js`(import 때 던짐) · `default` 끝 → `./src/index.ts`) ② `mdx.ts:481` 형 표기 고침은 **설치한 5.9.3에서 TS2345가 관찰될 때만**(R3는 6.0.3 · 7.0.2로 관찰 — 〔A-18〕). 안 나면 고치지 않고 「관찰 0」을 기록한다. content 398 그대로가 조건 · 마감 보고 알림. packages/content 자체 형 검사 스크립트 · devDependencies는 두지 않는다(apps/web 형 검사가 `src` 4개를 덮고, 시험까지 보는 검사는 T093 — t090 §4-3) | t090:1259(「T091이 정한다」) · 〔R3 §2-2 · §2-4 · §2-7〕 | D9 · D7 · ty-1 |
| C-4 | 원천 가드 꼴 | 정규식 스캐너(TS 판 무관 — TS 7에는 JS API가 없다) · **문자열 · 템플릿 리터럴(중첩 `${…}` 포함) · 정규식 리터럴을 아는 주석 제거**(문자열 속 `//` 뒤 같은 줄 import를 가리지 않는다 — 〔B-12〕 · 정규식 리터럴 속 `/*` · `//`를 주석 시작으로 읽지 않는다 — 〔VB-4〕 · 문자열 · 정규식은 이스케이프되지 않은 줄 끝에서 끝나고 `.tsx` · `.jsx`의 `</`는 닫는 태그다 — 〔VB2-1〕 · 파일 끝 상태가 코드가 아니면 그 파일은 위반 — 닫힌 쪽 · 규칙 = D9 ①) · 범위 = **apps/web 소스 확장자 전체 − {`scripts/**` · `tests/**` · `node_modules` · `.next` · `.open-next`}**(루트 `next.config.ts` · `open-next.config.ts`와 생기면 `proxy.ts` · `middleware.ts` · `instrumentation.ts` 포함 — 〔B-12〕) · `import { type X } from '@jt/content'`(인라인 type) 금지(web.md:14 「at most `import type`」) · `'use server'` · `"use server"` 0 · **첫 문장이 `'use client'` · `"use client"`인 파일은 `src/content/**` · `src/i18n/dictionary.ts` · `src/generated/**` · `*.json`을 import하지 않는다**(〔A-19〕 = 〔B-14〕 · 큰따옴표 꼴 〔VB-8〕) | 〔R3 §2-5〕 · web.md:14 | D9 · bd-1–bd-5 |
| C-5 | 생성 단계 꼴 | 명시 사슬(`build` · `dev` · `typecheck` — `prebuild` 아님) · root를 넘기지 않는다(로더 기본 + `JT_CONTENT_ROOT` — 정본 하나) · `--out <dir>` 선택 인자(시험용) · 산출 9개 메타만(html · headings · sources 0) + **표식 `_content-gen.json`(소유 + 모드 한 파일 — 〔B-1〕 · 〔B-4〕)** · **소유 판정**(대상이 없거나, 항목이 표식 · 산출 이름의 부분집합인 일반 파일일 때만 진행 · 링크 · junction 거부 · 그 밖 = `content-gen: error usage` · exit 2 · 쓰기 0) · **재귀 삭제 0**(확인한 파일만 이름으로 지우고 `rmdir`) · `src/content/notes.ts` **모드 가드**(`NODE_ENV === 'production'`인데 표식이 production이 아니면 던진다) · 산출물 형은 `@jt/content` 형에서 `Pick` · `Omit`으로 만든다(`import type` — 〔R3 §2-7〕 (ii)를 택하지 않음) · **그 밖 오류 줄은 t090 꼴 그대로 `content-gen: error <name>`(code 덧붙임 0 — 〔A-2〕)** | t090:1249–:1257 · 〔R3 §1-3 · §1-4〕 · 〔B-1〕 · 〔B-4〕 | D8 · 〔91-19〕 |
| C-6 | gitignore 자리 | `apps/web/.gitignore`(중첩 · 빌더 영역): `/src/generated/` · `/next-env.d.ts` · `*.tsbuildinfo`. 루트 `.gitignore`는 그대로(`.open-next/` · `.wrangler/` · `.next/` — .gitignore:36–:40 · `.env` · `.env.*` — :43–:45 · `.dev.vars` — :55–:56) | 〔R1 §4-15〕 · 〔R3 §1-5〕 · web-builder.md:18 | D2 |
| C-7 | `/` 응답 꼴 | 상대 `location: /<lang>` · `vary: accept-language` · `cache-control: no-store` · `dynamic = 'force-dynamic'` · `NextResponse` 대신 표준 `Response`(Next 결합 0 · 단위 시험 쉬움) · 협상은 앞 32항목만 · 계약 bff-api.md:97에 `/` 응답 꼴 한 문장(T091 보정 — 〔A-11〕 r1 판단: T093 Cache Rule 판단 자료 · 계약이 정본) | 〔R1 §4-2 · §4-16〕 · site.ts:168–:181(절대 · 상대 둘 다 받는다) · 〔I-5〕(`next start`가 `vary` 앞에 RSC 헤더를 붙인다) | D10 · §4-2 |
| C-8 | wrangler 세부 | `routes` 없음(커스텀 도메인 = OpenTofu `infra/cloudflare/workers.tf`:8–:24 소유) · `WEB_BFF_CLIENT_ID` 키 없음(값 원천 T080 미완 — T092가 더한다 · 〔91-4〕) · `nodejs_compat` 문면대로 둔다(2026-08-04부터 기본 켜짐 — 중복이지만 무해) · `not_found_handling` 생략(= `none`) · `upload_source_maps` · `images` 키 없음(T093) · 최상위 `observability.redact_query_string: true`(DC-6 — `env.preview`로 상속 · 〔B-10〕 탐침) · 주석은 줄 단위 `//`만 · 4.168.0 dry-run 미지 필드 경고 0(〔I-9〕) | 〔R1 §4-4 · §4-5 · §4-14〕 · 〔R2 A-3-4 · A-3-6 · A-3-9〕 | D6 |
| C-9 | next.config 세부 | `poweredByHeader: false`(`X-Powered-By` · `X-OpenNext: 1` 없앰) · `typescript.tsconfigPath` · `initOpenNextCloudflareForDev()` 없음(바인딩 0 · T091에 env 소비 코드 0 — 어댑터 env 원천 VD-T092-2는 T092 · W-22 · 〔A-9〕) · `experimental` · `cacheComponents` 0 | 〔R2 A-1-12 · C-10〕 · t086:778 | D4 |
| C-10 | 404 | Next 내장 기본(`/_not-found` ○)을 쓴다. `experimental.globalNotFound`(실험 키) 0. 꼴은 VD-T091-3 기록 | 〔R2 A-1-3〕 · 〔R3 §4-3〕 | D11 |
| C-11 | 로그인 · 로그아웃 UI | T092로 미룬다(BFF 라우트가 생기는 과제). 클라이언트 규약 ①–④(bff-api.md:41) · `return_to` 인코딩(:57)도 T092. T091 hello에는 인증 UI 0 · 〔91-13〕 | tasks.md:246 hello 목록에 없음 · t086:999 · :1000(이중 배정의 정리 — 비판 A 「볼 것 7」) · 〔R1 §4-11〕 | D11 · §5-2 |
| C-12 | 이미지 `onError` 폴백 | 순수 처리기 `src/lib/image-fallback.ts` + 감싸개 `src/design/components/CdnImage.tsx`(`'use client'` · 소비자 0)를 둔다. hello 페이지의 이미지는 0. FR-031 「hello 페이지에 필요한 컴포넌트만」은 「hello + FR-030 폴백 계약이 요구한 감싸개」로 읽는다(D18 · 〔A-15〕) | t086:999 · :214(〔86-9〕 「클라이언트 `onError`는 T091」) · 〔R3 §4-5〕 | D13 · D18 |
| C-13 | Nav 링크 꼴 | 로케일 전환은 `next/link` **`prefetch={false}`**(ADR 0004:30 「페이지 GET도 Worker 1회」 사용자 결정 전제 유지 · t086:999 「프리페치 링크 요구 0」 — 〔A-8〕) · `/`로 가는 링크 0(#100431 · 302 링크 회피) · 외부 링크는 `<a>`. h-9의 공허 방지(VD-T087-3 n ≥ 1)는 제품 코드가 아니라 탐침 사본(CP-4)에서 본다. 프리페치를 켜는 것은 사용자 결정 전제 변경이라 여쭐 때만 한다 | 〔A-8〕 · next@16.4.6 `dist/client/app-dir/link.js`:106 · :321 · :337 · `dist/client/components/links.js`:134–:150(`prefetch={false}`면 화면 진입 관찰 · 마우스 · 터치 프리페치 0 — 실측 판독) | D11 · cp-3 · 〔91-20〕 |
| C-14 | eslint | T093(ci.yml web job과 함께 · 새 의존 사전 해석 따로). T091은 설정 · 의존 0 | tasks.md:248 · 〔R2 B-2〕 · 〔R1 Q14〕 | §1-5 |
| C-15 | ADR 운영 | ADR 0004 본문 · status `accepted` 그대로(부분 대체 — madr 시험이 0002–0010 status `accepted`를 단언: tests/decisions/madr.tests.ps1:96) · docs/README.md에 0011 행 + 0004 행 끝 메모(§4-1 = §4-2 같은 문구 — 〔A-24〕 ③) · madr 시험 `$ids`를 2..11로(:25 — 시험 먼저 빨강 → ADR → 초록) · **ADR 커밋 ③은 ⓪ 뒤**(wrangler 판 확정 — 〔A-6〕) | rules/docs.md · 0000-use-madr.md:17 | §4 · D17 |
| C-16 | jose 근거 문구 | T091 = `next.config.ts` 주석에 사실만(OpenNext 안내가 jose를 목록에 둔다 · jose 6 exports에 `workerd` 조건 없음 · Worker 번들 포함은 OpenNext esbuild). 과제 문면의 「제거하면 서버 번들에서 빠진다」는 옮기지 않는다(W-12). web.md:16 · bff-api.md:136 문구 정정은 T092(VD-T089-5 뒤) | 〔R1 §4-7〕 · https://registry.npmjs.org/jose | D4 · §4-3 |
| C-17 | 로컬 판정 경로 | ① `next start` + `site`(e2e/README.md:86 정본 — 빌더 · Windows · 합격선 6) ② **OpenNext 경로 실측(컨트롤러 · Linux 컨테이너 — 필수 · 판정 = 돌렸고 기록했다)**: 빌드 · dry-run 넷(합격선 7) · OpenNext preview `site` · `html_handling: "none"` 뒤 응답 · 프리페치 interception on/off + `/`→302 탐침 + `optimisticRouting` 비교(헤더 값 · 반복 = 요청 기록기 — 〔VB-5〕) · startup · 경계 실물 · 모드 가드 실빌드(VD-T091-19 — 〔VB-6〕)(합격선 7 · 11 — 〔A-1〕 · 〔B-9〕) ③ Windows OpenNext 빌드는 컨트롤러가 1회 시도해 결과만 기록한다(증상 고정 0). **빌더(Windows)는 OpenNext · wrangler를 실행하지 않는다.** dry-run은 `wrangler versions upload --dry-run --outdir`(ADR 0004:29 게이트 명령)와 `wrangler deploy --dry-run --outdir`를 `--env=""` · `--env preview`로 둘 다 잰다(〔A-17〕 · 〔B-10〕) | 〔R1 §4-13〕 · ADR 0004:37 · build-notes.md:5828(VD-T090-8 선례) · 〔I-3〕 | §1-1 · §3 CP · D17 |
| C-18 | run-all 슬롯 | `1b2a8. web-scaffold`(T091 시험 디렉터리만 — gateway · bundle-budget은 아직 빨강). T092 · T093이 범위를 넓힌다 | t090 D14 C1 선례 · tests/run-all.ps1:99–:111 | D16 · §4-2 |
| C-19 | 아이콘 | `public/icon.svg` + metadata `icons`(브라우저의 `/favicon.ico` 요청이 Worker 호출로 계상되지 않게 — 자산 요청은 무료) | ADR 0004:30 · plan.md:184(A1) | D11 |
| C-20 | 시험 자리 · 꼴 | `apps/web/tests/`(`app/` · `src/` 밖 — build tsconfig 제외 · 가드 범위와 분리) · vitest 설정 파일 0 · TSX 렌더 = `react-dom/server` `renderToStaticMarkup`(새 의존 0) · 페이지 시험은 `src/content/notes.ts`를 `vi.mock` · **자식 프로세스 env = 허용 목록**(`PATH` · `SystemRoot` · `TEMP` · `TMP` · `TMPDIR` · `HOME` · `USERPROFILE` · `LOCALAPPDATA` 가운데 부모에 있는 것 + 사례별 `JT_CONTENT_ROOT` · `NODE_ENV` — 〔B-15〕 · e2e.md:16과 같은 방향 · 부모 env를 인자로 받는 순수 도우미 — 거부 목록과 가르는 단위 사례 gc-12 · 〔VB-7〕) · **자식 `timeout` 60 s · stdin `ignore` · 사례 timeout = 60 s × 그 사례의 자식 실행 수 + 15 s · 사례별 소요 기록**(〔B-16〕 · 〔VB-13〕 — `spawnSync`는 동기라 vitest 사례 timeout이 끼어들지 못한다) | 〔R3 §5〕 · 〔I-6〕 · packages/content/tests/mdx.test.ts:128(자식 timeout 선례) | D14 |
| C-21 | 날짜 표시 | `pubDate` 문자열 그대로(`YYYY-MM-DD` · ICU 무관 · 결정적) · `time[datetime]`도 같은 값 | data-model.md:240 · site.ts:249 | D11 |
| C-22 | 로더 확장 | cdn 원본의 `?query` · `#hash`는 던진다(닫힌 쪽 — `pathname`만 옮기면 다른 자원이 된다) + **계약 bff-api.md:100 「T091 보정」 한 문장**(〔A-11〕 — web.md:10 「amend it before changing behavior」). G14 사례와 충돌 0(실측 — gateway.test.ts:2602–:2646의 cdn 원본에 `?` · `#` 0). 그 밖은 C21 그대로 | bff-api.md:100 · gateway.test.ts:29–:30 | D13 · D18 · §4-2 |
| C-23(새) | 외부 전송 끔 env 묶음 **TE**(〔B-2〕) | 모든 Next · OpenNext · wrangler 실행(빌더 · 컨트롤러 · 컨테이너 · e2e 로컬 `next start`)에 TE = `NEXT_TELEMETRY_DISABLED=1` · `WRANGLER_SEND_METRICS=false` · `WRANGLER_SEND_ERROR_REPORTS=false` · `WRANGLER_HIDE_BANNER=true` · `CLOUDFLARE_CF_FETCH_ENABLED=false`를 둔다(컨테이너 · Windows 시도는 + `CI=1`). 뒤 둘은 결정의 셋에 r1이 더한 것이다 — wrangler 4.168.0의 배너 경로 업데이트 확인(레지스트리 GET · 임시 디렉터리 캐시 쓰기)은 배너를 끌 때 꺼지고(`CI=1`로는 꺼지지 않는다), `wrangler dev`(OpenNext preview)의 Miniflare는 `https://workers.cloudflare.com/cf.json`을 받는다(실측 판독 — 아래 근거). 배너와 무관하게 업데이트 확인을 부르는 조건부 경로가 셋 더 있다 — 설정 미지 필드 경고 · Miniflare 호환 날짜 대체 경고 · 예기치 못한 오류 메시지(모두 레지스트리 GET · 지금 설정의 정상 경로에는 서지 않는다 · env로 끄지 못한다 — 〔VB-11〕). 컨테이너의 빌드 · dry-run · startup 단계는 `--network none`(CP-2)이 그 경로까지 막고, CP-3 · CP-5는 그 경고 · 오류가 출력에 0이면 시도도 0이다(출력에서 확인). 사용자가 PC에서 직접 돌리는 빌드는 기본값(켜짐) — 마감 보고에 알린다 · T093 job env로 인계 | 〔B-2〕(next@16.4.6 `dist/telemetry/storage.js`:262 · :303–:309 · wrangler@4.168.0 `wrangler-dist/cli.js`:55853) · wrangler@4.168.0 `wrangler-dist/cli.js`:80652–:80660 · :119368–:119370 · :10082–:10085 · :19742–:19797 · miniflare@5.20261123.1-beta `dist/src/index.js`:113821–:113822 · :113880–:113911 · 조건부 세 경로 = wrangler@4.168.0 `wrangler-dist/cli.js`:75831 · :73384 · :216061(캐시는 응답을 받은 뒤에만 쓴다 — :19761–:19768 · 캐시 파일 부재는 시도 0의 증거가 아니다 · 〔VB-11〕) | D1 · D17 · CP · 합격선 4–7 · 10 · 〔91-21〕 |
| C-24(새) | `.env*` 전제(〔B-3〕) | OpenNext build · preview · dry-run 전에 저장소 루트 · `apps/web`의 `.env` · `.env.*`(`.env.example` 밖)가 0이어야 한다 — 이름만 출력하고, 있으면 멈춘다. 까닭: @opennextjs/cloudflare 1.20.19는 루트 · 앱의 `.env` · `.env.<mode>` · `.env.local` · `.env.<mode>.local`을 세 모드 모두 `.open-next/cloudflare/next-env.mjs`로 컴파일하고 Worker `init.js`가 그것으로 `process.env`를 채운다 — 업로드 번들 · 소스맵에 값이 실린다(Workers Secrets 우회). VD-T091-6에 `next-env.mjs` 세 export의 키 수 = 0을 값 없이 기록한다. T092(로컬 비밀 = `.dev.vars`만 · `.env.local` 금지) · T093(deploy · preview · CI web job 단언 가드 · 빌드 시점 값은 vars · Secrets만) 인계 | 〔B-3〕(@opennextjs/cloudflare@1.20.19 `dist/cli/build/open-next/compile-env-files.js`:7–:13 · `dist/cli/utils/extract-project-env-vars.js`:25–:31 · `dist/cli/templates/init.js`:10 · :94–:96 — 비판 B 탐침: 루트 `.env.local` 바늘이 `worker.js` · `worker.js.map`에 실림) | CP-0 · CP-1 · 합격선 7 · VD-T091-6 · §5-2 · 〔91-22〕 |

### 0-4. 문면 · plan 고정값 정정 기록(결정 1의 「T091 설계 정정 노트」 — 승인 문면은 고치지 않는다)

| W | 파일:줄 | 지금 문면 | 정해진 값 · 사실 | 근거 |
|---|---|---|---|---|
| W-1 | tasks.md:246 · plan.md:17 | 「Next.js 16.3.4」 · 「@opennextjs/cloudflare 1.20.5 + wrangler 4.127.1」 | next 16.4.6 · @opennextjs/cloudflare 1.20.19 · wrangler = 설치 시각 숙성 충족 최신 4.x(11-30 14:25Z 전 4.168.0 · 14:25Z 뒤 4.169.0 · 12-02 08:22Z 뒤 4.169.1)¹ | DC-1 · DC-5 · ADR 0011 |
| W-2 | tasks.md:246 · plan.md:185 · spec.md:210 · ADR 0004:32 | 「#1334 확인, 미해결 시 16.3.4 유지 + `enableCacheInterception: false` 임시(수정 PR #1348 포함 패치 뒤 재활성)」 | `#1334`는 cf 1.20.7에서 고쳐졌고 1.20.19에 들어 있다. PR `#1348`은 병합 없이 닫혔다(〔브리프 [5]〕). 남은 위험 = Next `#100431`(우회 `experimental.optimisticRouting: false` · 16.4.6 기본 true — config-shared.js:212). h-9 가드는 유지하고 폴백은 ADR 0011이 원인별로 정한다 | ADR 0011 |
| W-3 | tasks.md:246 | 「16.2.x 다운그레이드 금지」 | 「보안 패치 라인 밖(16.3.x · 16.2.x 포함) 금지」로 읽는다 — 16.3 라인은 16.3.8(09-30)에서 끝났다(〔브리프 [3]〕) | ADR 0011 판 규칙 |
| W-4 | tasks.md:246 | 「CPU p95 두 구성 실측」 | 배포된 Worker 대시보드에서만 잰다 → T095(tasks.md:253 「cache interception 폴백 적용 시 두 구성 CPU p95」 — T093 문면 :248에는 CPU p95가 없다 · 〔VA2-5〕) | 〔R1 §4-9〕 |
| W-5 | tasks.md:246 | wrangler.jsonc 목록에 `html_handling` 없음 | `assets.html_handling: "none"` 필수 — cf 1.20.19 `ensureAssetsConfig`가 `run_worker_first`에 부정 패턴 아닌 항목이 있으면 빌드 시작 전에 던진다(ensure-assets-config.js:18–:37) | 〔R2 A-2-3〕 · 〔I-9〕 |
| W-6 | tasks.md:246 | `main` 없음 | `"main": ".open-next/worker.js"`(OpenNext 안내 「should not change」) | 〔R2 A-2-2〕 |
| W-7 | tasks.md:246 | `workers_dev` · `preview_urls` 없음 | 최상위와 `env.preview` 모두 `false`(wrangler 스키마 기본 `workers_dev` true) | t086:954 · :999 |
| W-8 | tasks.md:246 | vars는 `IDENTITY_M2M_URL`뿐 | `AUTHENTIK_ISSUER`를 prod · preview에 각각 더한다(vars 비상속). `WEB_BFF_CLIENT_ID`는 T092(C-8 · 〔91-4〕) | bff-api.md:15 · t086:954 |
| W-9 | tasks.md:246 | 「`[cache]` 비활성 기본값 명시」 | JSONC 표기 `"cache": { "enabled": false }`(최상위 — `env.preview`로 상속된다) | 〔R1 §4-8〕 · 〔R2 A-3-2〕 |
| W-10 | tasks.md:246 | 「바인딩 없음」 · 같은 줄 「binding ASSETS」 | 「ASSETS 밖 바인딩 0」으로 읽는다. OpenNext 템플릿의 `services`(WORKER_SELF_REFERENCE) · `r2_buckets` · `images`는 옮기지 않는다 | 〔R1 §4-4〕 |
| W-11 | tasks.md:246 | 「커스텀 도메인 `preview.joshuatech.dev`」 | preview Worker가 서빙되는 호스트라는 서술로 읽는다. 도메인 리소스는 OpenTofu(workers.tf:8–:15 · apply = T093) — wrangler `routes` 없음(C-8) | 〔R1 §4-5〕 |
| W-12 | tasks.md:246 · spec.md:270 · web.md:16 · bff-api.md:136 | 「조건부 export 패키지를 이 목록에 넣으라고 명시」 · 「OpenNext가 요구하므로」 · 「제거하면 서버 번들에서 빠진다」 | 설정은 유지한다. jose 6.2.18(최신) exports에는 `workerd` 조건이 없다 — 주석은 사실만(C-16). 문면의 「제거하면 서버 번들에서 빠진다」는 주석에 옮기지 않는다 — 사실 미확인이고(VD-T089-5), 제거하면 오히려 Next가 jose를 번들하는 쪽이다(추론 — 〔A-25〕) | 〔R1 §4-7〕 |
| W-13 | tasks.md:246 | 생성 단계 언급 없음 | `apps/web/scripts/gen-content.mts` · `build` = 생성 `&&` `next build`(T086-e — t086:233 · t090:1257). OpenNext build는 앱의 `build` 스크립트를 부르므로 생성이 그 안에서도 돈다(@opennextjs/aws 4.2.1 `buildNextApp.js`) | 〔R2 A-1-11〕 |
| W-14 | spec.md:22 · :123 · :270 · :389 · :466 · plan.md:70 · ADR 0004:8 · :18 · :26 | 「Next.js 16.3」 | 16.4 라인(16.4.6)으로 읽는다 | DC-1 · 〔A-14〕 |
| W-15 | ADR 0004:14 · :29 | 「Worker 번들 3 MiB gzip」 · 「Free 한도 3 MiB의 안전 마진」 | 압축 크기 한도는 2026-09-04에 폐지됐다. 남은 크기 한도 = 비압축 64 MiB · 시작 1초. 2.5 MiB gzip = 자체 성능 예산(T088 그대로) | DC-2 · 〔브리프 [15]〕 |
| W-16 | ADR 0004:31 · spec.md:209 · :271 · :452 · :466 | 「$5 탈출구」 · 「초과 시 탈출구(Workers Paid)」 · 「의존성 제거 → Workers Paid(ADR 0004, 사용자 승인)」 | 크기 · 시작 한도는 Paid도 같다(64 MiB · 1초) — Paid가 넓히는 것은 CPU · 요청 한도뿐이다. 번들 크기 초과의 대응은 의존 제거다 | DC-2 · 〔브리프 [20]〕 · 〔A-14〕 |
| W-17 | spec.md:343 | 「한도 변경 시 ADR 0004·0006에 기록한다」 | 이 한도 변경은 ADR 0011이 기록한다 | DC-2 |
| W-18 | plan.md:70 | 「…, e2e/ — e2e/.auth/는 gitignore」(web 아래 e2e) | 시험 트리는 루트 `e2e/`다(T077 결정 · e2e.md:14). `apps/web/e2e/`를 만들지 않는다(이미 처리된 편차 — 지시문 혼동 방지) | 〔R1 §3 #18〕 |
| W-19 | plan.md:15 | 「TypeScript 5.x」 | 5.9.3 — 편차 아님(C-1). 6 · 7은 U-7일 때만 | 〔R3 §3-3〕 |
| W-20(새) | `.superpowers/t091/decisions-controller.md`:20(결정 1 「T091 실측 항목」 — brief :33–:40 8줄) | 「T091 때 실측」 8줄 | T091 안에서 잴 수 있는 것은 **필수 합격선**이다(판정 = 돌렸고 기록했다 — 합격선 6 · 7 · 11 · 〔A-1〕): Windows · Linux OpenNext 빌드(VD-T091-5) · `html_handling` 뒤 public · `/ko` `/en` `/ja` · 404(VD-T091-9) · 프리페치 on/off + `/`→302 + `optimisticRouting`(VD-T091-4 · 10) · Server Action 0(VD-T091-2 · bd-3) · create-next-app 기본값 걷어 내기(VD-T091-2 · nc-3). 라우트가 필요한 것 → **T092**: BFF 헤더 제거 · 압축 · 첫 청크 전 실패 500 · 비정규 `/api/*` 308. 배포가 필요한 것 → **T093**(preview 배포 직후 `/ko` `/en` `/ja` 200 · 307 · 404 0 — #1454) · **T095**(prod 같은 판정 · 폴백 중 두 구성 CPU p95 — W-4 · 〔VA2-5〕) | 〔A-1〕 · 〔A-3〕 · 〔91-2〕 · §5-2 |
| W-21(새) | spec.md:127(US5 AC5) | 「`/ja`에 번역이 없는 노트를 열면 ko 본문을 보여주고 "번역 없음" 표시를 붙인다」 | T091 = `/ja` 목록의 ko 항목 + 번역 없음 배지(h-5)로 읽는다. 노트 열기 · ko 본문 표시는 SP-2(상세 페이지 · 본문 렌더 — t090 〔B-9〕 · t090-design.md:677 · :1260) | 〔A-5〕 · 〔91-15〕 · §5-2 T095 |
| W-22(새) | t086-design.md:778(VD-T092-2) | 「언제 = T091 · T093」 | T092로 옮긴다 — T091에 env를 읽는 코드가 0이다(BFF 라우트가 처음 읽는다). OpenNext preview 몫은 T092 · T093 | 〔A-9〕 · 〔91-16〕 · C-9 |
| W-23(새) | spec.md:333(SC-008) | 「ADR 9개가 run-all MADR 검사를 통과하고 `docs/README.md`·spec에서 링크됨」 | ADR 0011은 10번째다 — madr 시험 `$ids` 2..11 · docs/README.md 링크로 덮는다. 불변 spec에서는 링크하지 않는다(이 행이 기록한다 — ADR 0011 본문은 SC-008을 말하지 않는다 · 〔VA-3〕). 같은 현재형 진술인 data-model.md:254 「SP-1은 0002–0010, 전부 `accepted`」는 불변 목록(specs.md — spec · plan · tasks) 밖이라 커밋 ④에서 「T091 보정」 한 문장으로 고친다(§4-1 · §4-2 · 같은 파일의 「T090 보정」 선례) | 〔A-14〕 · C-15 · 〔VA-3〕 |

¹ pnpm 10.34.5 → 10.34.9는 이 줄 문면 밖의 변경이다(tasks.md:36 「pnpm 10」 · B-13 기록 build-notes.md:5864–:5878 참조 — 〔A-21〕).

## 1. AC 대응과 합격선

### 1-1. 과제 ↔ AC ↔ 합격선

| 과제 | AC · FR · SC · Edge | 산출 | 초록 |
|---|---|---|---|
| T091 | AC1(spec.md:123 — 프리렌더 · interception 구성 · 자산 무료 계상의 전제) · AC2(:124 — 목록 표시 · 프로덕션 draft 제외 · 위반 빌드 실패의 연결) · AC5(:127 — 목록 읽기 W-21) · FR-023(:263 — 페이지 `Set-Cookie` 0) · FR-027(:270) · FR-029(:272 — 빌드 연결) · FR-030(:273) · FR-031(:274 — 읽기 D18) · SC-007(:332 — 노트 2편 표시) · Edge :210 · :212 · :221 | `apps/web` 설정 · 앱 · 디자인 · 생성 단계 · 자기 시험(D2 트리) · packages/content `exports`(+ 조건부 `mdx.ts` 형 — C-3) · ADR 0011 · 문서 · 계약 · 규칙 보정(§4-1) · ⓪ 기반 | T089 G0-2 · G14(6) · T087 로컬 h-1–h-6 · h-9(7) · OpenNext 경로 실측(합격선 7 · 11). 배포 측정은 T093 · T095다(AC4 번들 게이트 = T093 · #1454 = T093 preview · T095 prod · AC1 CPU p95 = T095 — tasks.md:253 · 〔VA2-5〕) |

**합격선**(1–11을 모두 채워야 tick — D17)

1. **설치 관문 ⓪**(D3 — 컨트롤러 · DC-5): 작업 트리 lock = 설치 시각 기대 lock E(T)(바이트 동일 — 14:25Z 전이면 E(T) = 승인본) · 승인본 대비 차이가 숙성 창만으로 설명됨 · 강등 · exotic · 금지 이름 0 · 설치 스크립트 이름 집합 = 승인본(〔B-11〕) · 「Ignored build scripts」 줄 0(나오면 기록 — 멈출 사유 아님) · frozen 두 번 · `@jt/events` `Tests  267 passed (267)` · content `Tests  398 passed (398)` · web 빨강 원인 그대로(⓪-7).
2. **이미지 로더**: `pnpm --filter @jt/web --fail-if-no-match exec vitest run src/lib/gateway.test.ts -t "G0-2|G14"` → `Tests  6 passed | 323 skipped (329)` · exit 0(t086 정정 노트 18의 꼴에 G0-2를 더한 것 — 〔R1 §2-2〕).
3. **T091 자기 시험**: `pnpm --filter @jt/web --fail-if-no-match exec vitest run --dir tests` → `Tests  N passed (N)` · 건너뜀 0 · exit 0 · gc 사례별 소요를 기록한다(명시 timeout 안 — C-20). 조각마다 올바른 이유의 빨강을 먼저 관찰해 기록했다(§1-2 · D14).
4. **형 검사**: TE env로 `pnpm --filter @jt/web --fail-if-no-match run typecheck` → exit 0. 전체 `tsc --noEmit -p tsconfig.json`은 **오류가 나는 파일 집합 ⊆ {`src/lib/gateway.test.ts`, `src/lib/__tests__/**`}(T089) · T091 파일 0**이어야 하고, 수와 code별 분포를 기록한다(예상 24 — TS2348 23 · TS2307 1 · C-2 · 〔B-13〕).
5. **빌드**: TE env로 `pnpm --filter @jt/web --fail-if-no-match run build` → exit 0 · 경로 표 `/` ƒ · `/ko` `/en` `/ja` ● · Server Action 0 · Cache Components 경고 0 · 빌드 뒤 `git diff --exit-code -- apps/web/tsconfig.json apps/web/tsconfig.build.json` = 0(VD-T091-2) · `JT_CONTENT_ROOT=<위반 픽스처>` 빌드 → 생성 exit 1 · `next build` 실행 0(T095 경로 — t090:1271 · 〔R1 HO-29〕).
6. **e2e 로컬**(빌더 실행 · 컨트롤러 재관찰 — 서버 수명 절차 〔B-8〕 · TE env)
   1. 합격선 5의 `pnpm build` 직후 그 산출로만 잰다. 이 작업 트리에서는 OpenNext 빌드를 돌리지 않는다(OpenNext는 CP 사본 — `.next`가 OpenNext env로 다시 만들어지지 않게).
   2. `127.0.0.1:<port>`가 연결 거부인지 확인한다. 이미 답하면 멈춘다(남은 서버를 재는 거짓 초록 방지).
   3. cwd = `apps/web`에서 `node node_modules/next/dist/bin/next start -H 127.0.0.1 -p <port>`를 자식 프로세스로 띄운다(pnpm 셈 없이 — 자식 PID를 직접 쥔다 · TE env).
   4. `/ko`가 200을 낼 때까지 기다린다(상한 60 s — 넘으면 자식을 끝내고 멈춘다).
   5. `BASE_URL=http://127.0.0.1:<port>` · `JT_E2E_SITE_MODE=local`로 `node e2e/lib/launch.mjs site` → 끝 줄 `site passed=7 failed=1 skipped=1 allowed-skip=1 child-exit=1 root=removed`. 실패 1 = h-8(T092 몫 — 실패 줄 원문 기록 · 예상 `[product] proxy-not-found-media-type` 꼴 — 추론 · 〔91-17〕). **exit 0을 합격선으로 쓰지 않는다**(h-8 때문에 T092까지 exit 1 — 〔R1 §2-5 6〕).
   6. 자식을 끝내고 포트가 다시 거부인지 확인해 결과 줄(`port closed after kill true` 꼴)을 남긴다.
   7. **프리페치 판정**: 실제 사이트의 `INFO prefetch n=<n>`을 기록한다(예상 0 — Nav `prefetch={false}` · C-13). 공허 방지는 **탐침**이다 — 컨트롤러가 CP-4 사본(Nav 기본 Link — 제품 코드 0)의 `next start`에 같은 `site`를 돌려 `INFO prefetch n ≥ 1`을 관찰하고, 요청 기록기(CP-4 0)로 프리페치 요청의 헤더 값 분포(`'1'`이어야 한다)를 함께 기록한다 — `site`는 값이 `'1'`인 요청 수만 세므로 값 · 반복은 기록기로 본다(VD-T091-4 = VD-T087-3 · 〔VB-5〕 — 어긋나면 U-8).
7. **OpenNext 빌드 · dry-run(Linux — 컨트롤러 · CP-0–CP-2)**: `.env*` 전제 0(C-24) · TE env + `CI=1` · `--network none` 단계에서 `pnpm --filter @jt/web exec opennextjs-cloudflare build` exit 0 → dry-run 넷(`wrangler versions upload --dry-run --outdir <tmp>` · `wrangler deploy --dry-run --outdir <tmp>` × `--env=""` · `--env preview`) 각 exit 0 → VD-T091-5(Linux) · 6 · 7 · 11 · 12 · 13 · 19(모드 가드 실빌드 — 〔VB-6〕)를 기록한다(build-notes에는 수 · 이름만 — 세션 줄 · 로컬 경로 0 · 〔B-10〕). 기본 사본 `/w`에는 기본 root 빌드만 돌리고, 픽스처 · 위반 · 심은 import · 모드 가드 빌드는 사본의 사본에서 돈다(OpenNext는 빌드 첫 단계에서 `.open-next`를 통째로 지운다 — 〔VB-1〕 · 〔VP-4〕).
8. **그대로여야 하는 것**: `node e2e/lib/launch.mjs selftest` 213 · `selftest-browser` 30 · `list` `site=9` · content 398 · events 267 · web 전체 `test` = exit 1이면서 실패 집합이 예상과 같다(`Test Files  2 failed | <1+k> passed` · `Tests  323 failed | <28+n> passed` — gateway 323 · bundle-budget 수집 실패 · k · n = T091 시험 파일 · 사례 수).
9. **run-all**: `pwsh -NoProfile -File tests/run-all.ps1` → 실패는 알려진 기준선 `platform`(infra `tofu plan` 변수 `budget_alert_email` — build-notes.md T090 합격선 8)뿐 · `PASS web-scaffold`(C-18) · `PASS content` · `PASS adr-madr`(0011 포함 — C-15) · `PASS e2e-selftest` · `PASS agent-layer` · `PASS codex-parity`.
10. **위생**: CI 꼴 gitleaks staged 0 · `git status` = 지정 파일 · 스테이징 diff에 로컬 절대 경로 · 사설 IP 0 · 부산물은 gitignore 자리뿐(`apps/web/.next/` · `apps/web/src/generated/` · `next-env.d.ts` · `node_modules/.vite` · `.superpowers/t091/`) · **env 확인**: 빌더 · 컨트롤러의 Next · OpenNext · wrangler 실행 기록 머리에 TE 다섯 이름이 있다(컨테이너 · Windows 시도는 + `CI` — 이름만 · 값 · 경로 0 — 〔B-2〕) · 컨테이너 로그 · wrangler 출력 원문(`WRANGLER_OUTPUT_FILE_PATH`의 세션 줄 등)은 build-notes로 옮기지 않는다 — 수만(〔B-10〕).
11. **OpenNext 경로 실측(컨트롤러 · 필수 — 〔A-1〕 · 〔B-9〕 · 판정 = 돌렸고 기록했다)**: VD-T091-5 Windows 시도(CP-5 — 실패 = 기록 · 증상 고정 0) · VD-T091-8(`wrangler check startup` 3–5회) · VD-T091-9(OpenNext preview `site` · `html_handling: "none"` 뒤 public · `/ko` `/en` `/ja` · 404) · VD-T091-10(탐침 사본의 interception on/off 프리페치 n · 요청 기록기 분포 · `/`→302 링크 · 폭주 때 `optimisticRouting` 비교) · VD-T091-14(조건부 exports 실물 — `next build` · OpenNext 몫) · VD-T091-17(preview `/` 302 · 페이지 헤더) · VD-T091-18(OpenNext 몫). Linux 빌드 실패는 멈추고 원인을 본다. 폭주면 ADR 0011 원인별 폴백 → 그래도 넘으면 U-5. 배포 · 자격이 필요한 것만 T093 · T095로 넘긴다(W-20 · §5-2).

### 1-2. 착수 전 기대(올바른 이유의 빨강 — 〔R1 §2-1〕 2026-11-30 04:01–04:03Z 실측)

| 명령 | 지금 출력 | 증거 |
|---|---|---|
| `pnpm --filter @jt/web --fail-if-no-match test` | `Test Files  2 failed \| 1 passed (3)` · `Tests  329 failed \| 22 passed (351)` · exit 1 · 원인 셋 = `/src/lib/gateway`(93블록) · `/src/lib/image-loader`(6) · `./bundle-budget.mjs`(1) | `.superpowers/t091/evidence/r1/runs/web-test.log` |
| `… exec vitest run src/lib/gateway.test.ts -t "G0-2\|G14"` | `Tests  6 failed \| 323 skipped (329)` · 6건 모두 `Cannot find module '/src/lib/image-loader'` | `runs/web-imageloader.log` |
| `node e2e/lib/launch.mjs site-red` | `T087 reach FAIL [gate] site-absent until T091 — loopback refused and apps/web scaffold absent (next.config.ts)` × 8 · `site-red passed=0 failed=8 skipped=1 gate-site=8/8 child-exit=1 root=removed` · exit 1 | `runs/site-red.log` |
| content · selftest · list | `Tests  398 passed (398)` · `213 passed, 0 failed` · `site=9` | `runs/content-test.log` · `selftest.log` · `list.log` |

- ⓪ 설치 뒤에도 같은 꼴이어야 한다(⓪-7 — 새 의존이 시험 해석을 바꾸지 않았는지).
- T091 새 시험의 조각별 첫 빨강(D14): 대상 파일 · 모듈 부재(`existsSync` 거짓 → 단언 실패 · 동적 import 실패 · 자식 exit ≠ 기대). 대상이 생긴 뒤의 빨강은 사례마다 「기대 동작 없음」(단언 실패)이어야 한다. 구문 · 적재 오류면 안 된다.
- pk-3은 ⓪ 산출을 고정하는 회귀 사례라 처음부터 초록이다. 올바른 이유의 빨강은 ⑦ 변이 wm-51(사본 매니페스트를 HEAD 꼴로)로 한 번 관찰해 기록한다(〔B-16〕). gc-12(시험 도우미의 단위 사례)도 도우미와 함께 쓰여 처음부터 초록일 수 있다 — 빨강은 wm-60(거부 목록 꼴)으로 한 번 관찰해 기록한다(〔VB-7〕).
- **`site-red` 서명이 바뀐다**: 조각 ①이 `apps/web/next.config.ts`를 만드는 순간 `scaffoldPresent()`(site.ts:89–:95)가 참이 되어, 같은 명령이 `[env] site-server-not-running` × 8 · `gate-site=0/8`을 낸다. 「until T091」 서명이 끝나는 것이지 회귀가 아니다(〔R1 §2-4〕). 바뀐 줄을 build-notes에 기록하고, AGENTS.md:56(+ KR)의 site-red 행을 커밋 ④에서 고친다(§4-2 · 〔A-16〕 · 〔91-17〕).

### 1-3. 초록이 되는 순서

| 대상 | 초록이 되는 때 |
|---|---|
| T089 G0-2 · G14-1–5 | T091 조각 ② |
| T087 h-1 · h-3 · h-4 · h-6 · h-9(로컬) | T091 조각 ③–⑤ + ⑥ 판정 |
| T087 h-2 · h-5(로컬) | T091(T090 · T086-a는 끝났다) |
| T087 h-8 | T092(그때까지 `[product]` — 〔91-17〕) |
| T087 h-7 · prod 9건 | T092 · T094 뒤 T095 |
| T089 gateway 323 | T092 |
| T088 bb-1–bb-9 | T093 |
| VD-T086-5 | T091(VD-T091-11 · gc-8) |
| VD-T086-6 | T091 1회 관찰(VD-T091-6 — metafile · 바늘) · T093 매 빌드 가드 |
| `site-red` 서명 | T091 조각 ① 뒤 `[env] site-server-not-running`(AGENTS.md:56 보정 — 커밋 ④) |
| CI web job · Linux site | T093 |

### 1-4. report 편차 후보(`/finish`가 report.md 「편차」로 옮긴다)

- 「알림」 행(〔91-6〕 · 〔91-7〕 · 〔91-12〕)은 편차가 아니다 — `/finish`는 이 셋을 report의 「편차」가 아니라 알림으로 옮긴다(결정 7 · 〔VA-11〕). 〔91-10〕은 번호만 남긴 빈 행이다(옮기지 않는다).

| 번호 | 내용 | 근거 |
|---|---|---|
| 91-1 | 판: Next 16.3.4 → 16.4.6 · cf 1.20.5 → 1.20.19 · wrangler 4.127.1 → 설치 시각 숙성 최신 4.x(⓪ 실제 판) · pnpm 10.34.5 → 10.34.9 — 사용자 결정 2026-11-30 | W-1 · ADR 0011 · DC-5 |
| 91-2 | prefetch · 결정 1 실측: `#1334` · `#1348` 전제 소멸 → h-9 유지 + ADR 0011 원인별 폴백. T091 안 실측(빌드 · 미리보기 · 프리페치 on/off · `/`→302 탐침)은 필수 합격선 7 · 11로 했다. 라우트가 필요한 것(BFF 헤더 제거 · 압축 · 첫 청크 전 500 · 비정규 `/api/*` 308)은 T092, 배포가 필요한 것은 T093 · T095(preview · prod의 `/ko` `/en` `/ja` 200 · 307 · 404 0 — #1454)이고, 폴백 중 두 구성 CPU p95는 T095다(tasks.md:253 · 〔VA2-5〕) | W-2–W-4 · W-20 · 〔A-1〕 · 〔A-3〕 |
| 91-3 | wrangler.jsonc 문면 밖 키: `main` · `assets.html_handling: "none"` · `workers_dev` · `preview_urls: false` · vars `AUTHENTIK_ISSUER` · `observability.redact_query_string: true`(DC-6 — 효과 확인 T093 VD-T091-16 · 무효면 `observability.logs.invocation_logs: false`로 바꾸고 알림) | W-5–W-8 · D6 · DC-6 |
| 91-4 | vars `WEB_BFF_CLIENT_ID`를 T091(t086:954) → T092로(값 원천 T080 미완) | C-8 |
| 91-5 | 생성 단계(`scripts/gen-content.mts` · `build` 사슬 · 산출 9 + 표식 · `--out`) — 문면 밖(T086-e) | W-13 · D8 |
| 91-6 | ADR 0004:28 `images.unoptimized` ↔ 커스텀 로더 — **ADR 0011 정합(알림 — U-2 (가))**: 0011이 「커스텀 로더로 읽는다」를 적는다 | DC-7 · 〔86-9〕 |
| 91-7 | `/` Route Handler = 「서버 코드는 BFF만」(FR-027 · web.md:14 · ADR 0004:28)의 의도된 예외 — **ADR 0011 정합(알림 — U-2 (가))** · 규칙 · 계약 문장은 〔91-18〕 | DC-7 · 〔A-4〕 |
| 91-8 | packages/content(T090 산출물): `exports` 조건부 꼴 + `src/node-only.js` · (5.9.3에서 TS2345가 관찰됐을 때만) `mdx.ts:481` 형 표기 | C-3 · D9 |
| 91-9 | 형 검사: build tsconfig가 시험을 뺀다 · 전체 형 검사는 오류 파일 집합으로만 본다 · 시험 형 검사 관문은 T092 · e2e는 T093 이후 | C-2 · D7 |
| 91-10 | (비움 — 〔A-2〕: 그 밖 오류 줄은 t090 꼴 그대로라 편차가 없다) | — |
| 91-11 | 번들 예산 근거 정정(「Free 한도 3 MiB」 · 크기 관점 「$5 탈출구」) — ADR 0011 · spec 문구는 그대로 | DC-2 · W-15–W-17 |
| 91-12 | `compatibility_flags`의 `nodejs_compat`은 2026-08-04부터 기본 켜짐이라 중복 — 문면대로 둔다(편차 아님 · 알림) | C-8 · 〔R2 A-3-4〕 |
| 91-13 | 로그인 · 로그아웃 UI · 클라이언트 규약 ①–④ · `return_to` 인코딩(계약 「T091 · T092」)을 T092로 | C-11 |
| 91-14 | 이미지 `onError` 감싸개는 두되 소비자 0(hello 이미지 0) — FR-031 「필요한 컴포넌트」 = hello + FR-030 폴백 계약이 요구한 감싸개로 읽는다. 실제 폴백 동작 확인은 첫 소비자(SP-2) · VD-T089-6(T093) | C-12 · D18 · 〔A-15〕 |
| 91-15(새) | AC5 = `/ja` 목록의 ko 항목 + 번역 없음 배지(h-5)로 읽는다 · 노트 열기 · ko 본문 표시는 SP-2(t090 〔B-9〕) | W-21 · 〔A-5〕 |
| 91-16(새) | VD-T092-2(어댑터 env 원천 — t086 「T091 · T093」)를 T092로 — T091에 env 소비 코드 0 | W-22 · 〔A-9〕 |
| 91-17(새) | h-8은 T092까지 `[product]`로 실패한다(e2e.md:33 — 부재의 빨강 증거는 `[gate]`뿐이지만, 라우트가 생기는 과제가 T092라 예상된 `[product]`다) · `site-red` 서명이 `[env] site-server-not-running`으로 바뀐다(회귀 아님 — AGENTS.md:56 보정) | §1-2 · 〔A-16〕 |
| 91-18(새) | 계약 · 규칙 「T091 보정」: bff-api.md:3(`/` Route Handler = BFF 밖 유일한 서버 경로) · :97(`/` 응답 꼴) · :100(cdn 원본 질의 · 조각 = 오류) · :127(`redact_query_string`) · web.md:14 · :43(+ web_kr translation-pending) · data-model.md:254(SP-1 ADR 0002–0011 — 〔VA-3〕). bff-api.md · web.md 문장은 조각 ① 전에 작업 트리에 먼저 적는다(web.md:10 「amend it before changing behavior」 — 커밋은 ④ · 〔VA-4〕) | §4-2 · 〔A-4〕 · 〔A-11〕 · DC-6 · 〔VA-3〕 · 〔VA-4〕 |
| 91-19(새) | t090 생성 계약 확장: 소유 판정(남의 디렉터리 · 링크 거부 → exit 2) · 재귀 삭제 0 · 표식 `_content-gen.json`(소유 + 모드 — 산출 디렉터리의 10번째 파일) · `src/content/notes.ts` 모드 가드(production 빌드에 development 산출이 들면 프리렌더에서 던진다) | C-5 · D8 · 〔B-1〕 · 〔B-4〕 |
| 91-20(새) | Nav `next/link` `prefetch={false}` — 실제 사이트 h-9 n = 0(받아들인 위험 — 링크 꼴이 바뀌면 VD-T087-3 재관찰) · 공허 방지는 탐침 사본(VD-T091-4) | C-13 · 〔A-8〕 |
| 91-21(새) | 외부 전송 env 묶음 TE(Next 텔레메트리 · wrangler 지표 · 오류 보고 · 업데이트 확인 · Miniflare `cf.json`) — T091 실행은 모두 끔 · 사용자가 PC에서 직접 돌리는 빌드는 기본값(켜짐 — 알림) · T093 job env 인계 | C-23 · 〔B-2〕 |
| 91-22(새) | OpenNext가 `.env*` 값을 Worker 번들 · 소스맵에 컴파일하는 경로 — T091은 전제 0으로 막고(이름만 확인) T092 · T093에 가드를 넘긴다 | C-24 · 〔B-3〕 |
| 91-23(새) | Windows 로컬 OpenNext 빌드 = 지원 밖(ADR 0004:37 · ADR 0011) — 컨트롤러 1회 시도 결과만 기록(증상 고정 0) · 권위 = Linux 컨테이너 | C-17 · VD-T091-5 · 〔B-9〕 |

### 1-5. 다른 과제와의 경계(끌어오지 않는다)

| 과제 | 그 과제 몫(문면) | T091이 하는 것 | T091이 하지 않는 것 |
|---|---|---|---|
| T092 | BFF 라우트 7 · `src/lib/gateway.ts` · Workers Secrets · BFF 로그(tasks.md:247) | `run_worker_first: ["/api/*"]` · vars 자리(`IDENTITY_M2M_URL` · `AUTHENTIK_ISSUER`) · `serverExternalPackages: ['jose']` · `.env*` 전제(C-24) | `app/api/**` · jose · ulid 설치 · `WEB_BFF_CLIENT_ID` · 로그인 UI(C-11) · 결정 1의 BFF 측정(헤더 제거 · 압축 · 첫 청크 전 500 · 비정규 `/api/*` 308) · VD-T092-2(W-22) |
| T093 | `scripts/bundle-budget.mjs` · `deploy-web.yml` · ci.yml web jobs(eslint · tsc · vitest · bundle-budget · Playwright `next start`) · VD-2 · preview 도메인 apply(tasks.md:248) | 형 검사 스크립트 · 로컬 빌드 · OpenNext 경로 실측(컨테이너 — 합격선 7 · 11) · run-all 슬롯 | CI 배선 · 게이트 · 배포 · 인증 업로드(`startup_time_ms` 권위 값) · eslint(C-14) · 110 이름 meta 가드 · middleware 번들 가드 · preview 배포 뒤 #1454 판정 |
| T094 | 도메인 전환(tasks.md:249) | 없음 | — |
| T095 | prod hello 9 · CPU p95 · `upstream_ms` · 위반 빌드 실패 증거 · 프리뷰 코멘트(tasks.md:253) | 생성 exit 1 → 빌드 정지 경로를 만든다(합격선 5 · VD-T091-11) | 측정 · 증거 수집 · prod #1454 판정 · AC5 판정(W-21 읽기) |
| T100 | web Sentry 클라이언트(tasks.md:274) | Sentry 0 | — |
| T080 | Authentik provider · 블루프린트(tasks.md:216) | — | `WEB_BFF_CLIENT_ID` 값 |

## 2. 결정

### D1 범위 · 산출물

- **바꾸는 것**
  - ⓪ 컨트롤러: `apps/web/package.json`(의존 두 묶음 · description) · `pnpm-lock.yaml`. scripts는 조각 ①에서 빌더가 시험 먼저로 더한다(lock 영향 0).
  - 빌더(web-builder opus)
    - `apps/web/` 설정: `next.config.ts` · `open-next.config.ts` · `wrangler.jsonc` · `tsconfig.json` · `tsconfig.build.json` · `.gitignore`(C-6) · `package.json`의 `scripts` 키(예외 — 의존 · 그 밖 키 0)
    - `apps/web/app/` · `apps/web/src/`(D2 트리) · `apps/web/public/icon.svg`(C-19) · `apps/web/scripts/gen-content.mts` · `apps/web/tests/**`
    - `packages/content/package.json`의 `exports` 한 키(예외 — 의존 · 스크립트 0 · lock 변화 0 확인) · `packages/content/src/node-only.js` · (조건부) `packages/content/src/mdx.ts` 형 표기(C-3 ②)
  - 컨트롤러 문서 · 시험 · 슬롯 · 계약 · 규칙 보정: §4-1(계약 bff-api.md · 규칙 web.md의 「T091 보정」 문장은 조각 ① 전에 작업 트리에 먼저 적는다 — D17 「계약 선적용」 · 〔VA-4〕)
- **바꾸지 않는 것**
  - `apps/web/src/lib/gateway.test.ts` · `src/lib/__tests__/**`(T089) · `scripts/bundle-budget.test.mjs`(T088) · `e2e/**` · 루트 `package.json` · `playwright.config.ts`(config-hygiene · tracked-files selftest가 고정 — e2e.md:14)
  - spec · plan · tasks 문면(tick만) · ADR 0004 본문 · status · t086 · t090 설계 · `content/study/*`
  - `pnpm-workspace.yaml`(B-13 정책) · 루트 `.gitignore` · `ci.yml` · `deploy-web.yml`(T093)
  - 계약 · 규칙 · data-model.md는 §4-2의 「T091 보정」 문장만 고친다(그 밖 문장 0)
  - 라이브 · 배포 · 자격 0(인증 `wrangler` 명령 · `--remote` · `wrangler login` 0 — dry-run · 로컬 미리보기만)
- **네트워크(〔B-2〕 · C-23)**: 외부 전송은 npm 레지스트리에서 의존을 받는 것뿐이다(⓪ 설치 · CP 사본의 frozen 설치 · corepack의 pnpm 받기 — 같은 lock). pnpm 10.34.9 자신의 업데이트 확인은 `install` · `add`에서만 돌고 CI · offline이면 돌지 않는다(pnpm 10.34.9 main의 `checkForUpdates` 호출 조건 — 실측 판독) — 설치 때의 레지스트리 요청이라 이 경계 안이다. Next 텔레메트리 · wrangler 지표 · 오류 보고 · 배너 경로 업데이트 확인 · Miniflare `cf.json` 받기는 TE env로 끈다. wrangler의 조건부 업데이트 확인 세 경로(설정 미지 필드 경고 · 호환 날짜 대체 경고 · 예기치 못한 오류 — 〔VB-11〕)는 env로 끄지 못한다 — 지금 설정의 정상 경로에는 서지 않고, CP-2는 `--network none`이 막으며, CP-3 · CP-5는 그 경고 · 오류가 0인지 출력에서 확인한다. 시험은 네트워크 0이다. 컨테이너의 빌드 · dry-run · startup 단계는 `--network none`으로 돈다(CP-2 — 기계적 보장). 미리보기 단계는 포트 게시가 필요해 bridge 네트워크 + TE env다(CP-3 · CP-4).

### D2 `apps/web` 디렉터리 전체 트리(T091 뒤)

```
apps/web/
├── .gitignore                       # (C-6) /src/generated/ · /next-env.d.ts · *.tsbuildinfo
├── package.json                     # ⓪ 의존(컨트롤러) · scripts(빌더 — D7)
├── next.config.ts                   # D4 — 스캐폴드 판정 파일(site.ts:51)
├── open-next.config.ts              # D5
├── wrangler.jsonc                   # D6
├── tsconfig.json                    # D7 — 전체(편집기 · 기록용 전체 검사)
├── tsconfig.build.json              # D7 — 시험 제외(next build · typecheck 관문)
├── next-env.d.ts                    # (생성 · gitignore) next build · next typegen
├── public/
│   └── icon.svg                     # (C-19) 정적 자산 — Worker 호출 0
├── app/
│   ├── route.ts                     # D10 — GET / → 302 /<lang>
│   └── [lang]/
│       ├── layout.tsx               # D11 — 루트 레이아웃 <html lang data-jt-app="web"> · 토큰 CSS · generateStaticParams · dynamicParams = false · generateMetadata
│       └── page.tsx                 # D11 — hello(소개 · 노트 목록 · 배지)
├── src/
│   ├── content/
│   │   ├── notes.ts                 # D8 — 생성 JSON 접근(서버 컴포넌트 전용) · 형은 import type · 모드 가드 호출
│   │   └── artifact-mode.ts         # D8 — assertArtifactMode(순수 — 〔B-4〕)
│   ├── design/
│   │   ├── tokens/
│   │   │   ├── primitive.css        # D12 — --jt-ref-*
│   │   │   ├── semantic.css         # D12 — --jt-sys-* + dark 미디어 규칙
│   │   │   └── component.css        # D12 — --jt-comp-*
│   │   └── components/
│   │       ├── Layout.tsx · Layout.module.css   # header · main · footer 자리(slot)
│   │       ├── Card.tsx · Card.module.css
│   │       ├── Badge.tsx · Badge.module.css
│   │       ├── Nav.tsx · Nav.module.css         # 로케일 전환(next/link prefetch={false} — C-13)
│   │       ├── NoteCard.tsx                     # Card + Badge — hello 표식(site.ts:240–:254)
│   │       └── CdnImage.tsx                     # (C-12) 'use client' · 소비자 0
│   ├── i18n/
│   │   ├── ko.json · en.json · ja.json          # 사전(문면)
│   │   ├── locales.ts                           # LOCALES · isLocale
│   │   ├── dictionary.ts                        # getDictionary(lang)
│   │   └── negotiate.ts                         # Accept-Language → Lang(순수)
│   ├── generated/                               # (생성 · gitignore — D8)
│   │   └── content/
│   │       ├── {study,blog,projects}.{ko,en,ja}.json   # 산출 9
│   │       └── _content-gen.json                       # 표식(소유 + 모드 — 〔B-1〕 · 〔B-4〕)
│   └── lib/
│       ├── image-loader.ts                      # D13 — C21
│       ├── image-fallback.ts                    # (C-12) 순수 처리기
│       ├── gateway.test.ts                      # T089 — 그대로
│       └── __tests__/…                          # T089 — 그대로
├── scripts/
│   ├── gen-content.mts                          # D8 — Node 타입 스트리핑 실행
│   └── bundle-budget.test.mjs                   # T088 — 그대로
└── tests/                                       # T091 자기 시험(C-20)
    ├── config.test.ts                           # wc · nc · oc · ts · pk
    ├── image-fallback.test.ts                   # il
    ├── i18n.test.ts                             # dc
    ├── root-route.test.ts                       # rt
    ├── tokens.test.ts                           # tk
    ├── components.test.tsx                      # cp
    ├── page.test.tsx                            # pg
    ├── notes.test.ts                            # nt(〔B-4〕)
    ├── gen-content.test.ts                      # gc
    ├── boundary.test.ts                         # bd
    └── fixtures/                                # 필요할 때만 — 대부분 mkdtemp
```

- 저장소의 다른 자리: `packages/content/package.json`(`exports`) · `packages/content/src/node-only.js`(새) · (조건부) `packages/content/src/mdx.ts`(형 표기) — C-3.
- 산출물 자리: `apps/web/.next/`(루트 `.gitignore`의 `.next/`가 깊이 무관으로 무시 — .gitignore:40). `.open-next/`는 CP 사본에만 생긴다(작업 트리에서 OpenNext를 돌리지 않는다 — 생겨도 .gitignore:36이 무시).
- create-next-app은 돌리지 않는다. 템플릿 값만 참고해 손으로 쓴다(t086:999 「create-next-app 수동 병합」). 걷어 내는 것: `cacheComponents` · `partialPrefetching` · Tailwind · eslint · 앱 AGENTS.md · `@/*` paths · `pnpm-workspace.yaml`의 `ignoredBuiltDependencies` 추가(〔R2 A-1-2〕).

### D3 의존 판 고정 · 설치 절차(⓪ — 컨트롤러 · DC-5)

**시점**: ⓪은 설계 확정 커밋 ① 직후에 돈다. 11-30 14:25Z 전이면 wrangler 4.168.0 · E(T) = 승인본과 바이트 동일(⓪-3 1)이라 가장 단순하다(〔I-1〕 — 비판 B가 05:44Z에 기대 lock과 바이트 동일로 재현). 그 뒤면 아래 시각 창 규칙을 따른다.

**권고 세트**(〔사전 해석〕 `expected-web-package.json` — 정확 판 · 레지스트리 2026-11-30 04:05Z)

| 패키지 | 판 | 게시(UTC) | 숙성(3일) | 신뢰 증거 | 자리 | 근거 |
|---|---|---|---|---|---|---|
| next | 16.4.6 | 11-09 20:33 | 충족 | trustedPublisher | dependencies | DC-1 · latest |
| react · react-dom | 19.3.1 | 10-14 16:47 · 16:49 | 충족 | trustedPublisher | dependencies | next peer `^19.0.0` 안 최신 |
| @opennextjs/cloudflare | 1.20.19 | 11-25 16:51 | 충족(11-28 16:51부터) | trustedPublisher | devDependencies | DC-1 · peer next `>=15.5.29 <16 \|\| >=16.4.5` · wrangler `^4.148.0` |
| wrangler | 설치 시각 판(아래 창) | 4.168.0 11-24 13:46 · 4.169.0 11-27 14:25 · 4.169.1 11-29 08:22 | 4.168.0 충족 · 4.169.0은 11-30 14:25Z부터 · 4.169.1은 12-02 08:22Z부터 | trustedPublisher | devDependencies | DC-1 · DC-5 |
| typescript | 5.9.3 | 2025-09-30 | 충족 | 없음(앞선 판도 없음 — 강등 아님) | devDependencies | plan.md:15 · C-1 |
| @types/node | 24.19.4 | 11-25 11:36 | 충족 | 없음 | devDependencies | Node 24 |
| @types/react | 19.3.3 | 11-25 14:37 | 충족(11-28 14:37부터) | 없음 | devDependencies | |
| @types/react-dom | 19.3.0 | 09-09 | 충족 | 없음 | devDependencies | peer `@types/react ^19.3.0` |
| @jt/content | `workspace:*` | — | — | — | devDependencies | t090:1257(빌드 전용) |
| vitest | `^5.0.5`(그대로) | — | — | — | devDependencies | 기존 |

- 넣지 않는 것: eslint · eslint-config-next(T093 — C-14) · jose · ulid(T092) · tailwindcss(토큰 = CSS 3계층) · @cloudflare/workers-types(바인딩 0) · server-only(사전은 서버 컴포넌트만 import) · babel-plugin-react-compiler · sass · @opentelemetry/api(〔R2 B-2〕).
- @opennextjs/cloudflare를 devDependencies에 둔다. 번들은 OpenNext · wrangler가 만들고 CI는 `--prod` 없이 설치하므로 동작 차이는 없다(〔R2 B-2〕 판단).

**사전 해석 수치**(`summary.txt` · `summary.json` — 〔I-1〕 독립 재현 · 바이트 동일)

| 항목 | 값 |
|---|---|
| 해석 | `pnpm install --lockfile-only --ignore-scripts`(pnpm 10.34.9 · 빈 store/cache · 정책 원본) → exit 0 · resolved 561 · downloaded 0 |
| 새 패키지 | **382**(179 → 561) · 삭제 0 · 직접 9 · 전이 373 |
| lock 줄 | **+3727 / −9**(`--diff-algorithm=histogram` · minimal · patience 같음 — 기본 myers는 +3967 / −249로 정렬만 다름) |
| 삭제 9줄 | vitest peer 접미 대체뿐: 세 importer `5.0.5(vite@8.3.5(yaml@2.9.1))` → `5.0.5(@types/node@24.19.4)(vite@8.3.5(@types/node@24.19.4)(esbuild@0.28.2)(terser@5.46.0)(yaml@2.9.1))` · snapshot 키 3 · snapshot 안 줄 3 → **events importer 줄도 바뀐다**(events-test 방어 경로 — ci.yml:63–:66 머리 주석) |
| optional 플랫폼 | 73(@esbuild 26 · @img/sharp-* 25 · @ast-grep/napi-* 9 · @next/swc-* 8 · @cloudflare/workerd-* 5) |
| 신뢰 · exotic · 숙성 | 강등 0(pnpm 판정 + 독립 재계산) · exotic 0 · 숙성 미달 0(가장 늦은 게시 baseline-browser-mapping@2.11.40 11-26 22:55Z) · trustedPublisher 146 · provenance 5 · 없음 231 |
| integrity | 382/382 레지스트리 `dist.integrity` 일치 |
| deprecated | node-domexception@1.0.0(formdata-node@4.4.1 ← cloudflare@4.5.0 ← @opennextjs/cloudflare) |
| 설치 스크립트 | 이름 집합 = {`esbuild@0.28.2 [postinstall]`, `workerd@1.20261123.1 [postinstall]`}(`summary.json` `lifecycleScripts`) — `--ignore-scripts`로 막아도 win32-x64에서 바이너리 8종 실행 확인(`logs/r5-binary-smoke.log`) · Linux x64도 실행 확인(〔I-2〕) |
| peer | edges 54 · 충족 22 · 선택 미해석 32 · 문제 0 |
| 크기 | win32-x64 node_modules 82 → 659 MiB(+577) · 추정 linux-x64-glibc 635 MiB · linux-arm64-glibc 628 MiB(`sizes.txt`) · Linux x64 컨테이너 실측 node_modules 808 MiB · store 802 MiB(〔I-2〕) |
| 큰 묶음 | next 192 MB · workerd 플랫폼 112–159 MB · @next/swc 플랫폼 90–110 MB · Cloudflare SDK 두 판 52 MB · AWS SDK 계열(@aws-sdk 40 · @smithy 38 — @opennextjs/aws 의존 · Worker 번들 포함 여부는 VD-T091-6 · 최소 앱 metafile에서는 0 — 〔I-3〕) |
| 금지 이름 | 0 — `^(jose\|ulid\|tailwindcss\|next-intl\|better-auth\|eslint)$` · `^@tailwindcss/` · `^@sentry/` · `^eslint-` · `^@eslint/` · `typescript-eslint` |
| 재현 | `tools/rerun.sh`(매니페스트 + lock만 복사한 새 사본) → 기대 lock과 바이트 동일(2회 + 비판 B 1회) |

**시각 창**(결정 1의 기계 적용 — 〔R2 B-7〕 · `expiry.txt`)

| 설치 시각(UTC) | wrangler | 관문 기대 lock |
|---|---|---|
| ~ 11-30 14:25 | 4.168.0 | `expected-pnpm-lock.yaml`(sha256 `60712f9b…`) 그대로 |
| 11-30 14:25 ~ 19:44 | 4.169.0 | 그 시각에 `rerun.sh <scratch> 4.169.0`으로 다시 만든 것(예측본 `forecast-wrangler-4.169.0/` sha256 `948069c6…`은 참고 — 관문 아님 · 기대본 대비 9 키 차이: wrangler · miniflare · workerd + 플랫폼 5 · workers-utils) |
| 11-30 19:44 ~ 12-02 08:22 | 4.169.0 | 재생성(전이 판 숙성 — 첫 변화 @aws-sdk/dynamodb-codec 3.973.61) |
| 12-02 08:22 ~ | 4.169.1(그 사이 새 판이 없으면) | 재생성 |

- 숙성 전 판을 정확 고정하면 pnpm이 거부한다 — 4.169.0 실측 `ERR_PNPM_NO_MATURE_MATCHING_VERSION  Version 4.169.0 (released 2 days ago) of wrangler does not meet the minimumReleaseAge constraint`(`logs/m1-maturity-4.169.0.log`). 메시지가 권하는 `minimumReleaseAgeExclude`는 쓰지 않는다(예외 경로).
- **숙성 경계 ±15분 규칙**(〔B-11〕 (c)): E(T) 생성(⓪-3 1)과 설치(⓪-2)는 숙성 경계(11-30 14:25Z · 19:44:32Z · 12-01 12:22:45Z · 19:02:33Z · 21:58:22Z · 12-02 03:28:34Z …— `expiry.txt`) ±15분 밖에서 연달아 돈다. 경계가 끼면 바이트 대조가 실패한다(닫힌 쪽이지만 재작업).

**⓪-0 매니페스트**(컨트롤러 — 빌더는 의존을 건드리지 않는다)
- `apps/web/package.json` = `expected-web-package.json`(wrangler만 설치 시각 판) + `description` 교체: `Next.js web app (US5) — App Router + OpenNext lean on Cloudflare Workers; T091 scaffold, BFF routes in T092`. `scripts`는 HEAD 그대로(`test`) — 조각 ①이 시험 먼저로 더한다.

**⓪-1 env 가드**(t090 D11 ⓪-1 꼴): `HTTP_PROXY` · `HTTPS_PROXY` · `ALL_PROXY` · `NODE_OPTIONS` · `NODE_TLS_REJECT_UNAUTHORIZED` · `NODE_EXTRA_CA_CERTS` · `npm_config_*` · `pnpm_config_*` 이름 0(대소문자 무관 · 있으면 이름만 내고 멈춘다) · `pnpm config get registry` = `https://registry.npmjs.org/` · `pnpm --version` = `10.34.9`(B-13 — 핀 거부를 exit로 알 수 없어 판 문자열 비교 · build-notes.md:5876).

**⓪-2 설치**: 설치 시각 판으로 ⓪-0을 적고 `pnpm --dir <repo> install --ignore-scripts`. 출력에서 `ERR_PNPM_*` 0 · 「Ignored build scripts」 줄 0을 확인한다 — `--ignore-scripts`면 pnpm 10.34.9는 그 줄을 내지 않는다(사전 해석 `logs/r2-resolve.log` · `r4-frozen-ignore-scripts.log` · 비판 B 재현 — 〔B-11〕 (a)). 나오면 기록한다(멈출 사유 아님). `pnpm-workspace.yaml`은 고치지 않는다.

**⓪-3 lock 관문**
1. 같은 시각에 `bash .superpowers/t091/evidence/preresolve/tools/rerun.sh <scratch> <wrangler 판>`으로 기대 lock E(T)를 만든다(14:25Z 전이면 E(T) = 승인본이어야 한다 — 바이트 비교로 확인).
2. 작업 트리 `pnpm-lock.yaml` = E(T)(바이트 동일 — `git diff --no-index --exit-code`).
3. **승인본 대비 차이 = 숙성 창만으로 설명된다**: 승인본(`60712f9b…`)과 E(T)의 차이가 판 바뀜뿐이고(새 이름 0 · 빠진 이름 0), 바뀐 판마다 「그 판의 숙성 시각 ∈ (승인 해석 시각, T]」이며 신뢰 증거가 앞선 판 이상이다(`tools/analyze.mjs` 독립 재계산 · 판 표 = `candidates.txt` 꼴).
4. E(T)의 성질: 삭제 = vitest 접미 9줄뿐 · integrity 전부 레지스트리와 일치 · 강등 · exotic 0 · deprecated = node-domexception 하나 · 금지 이름 0 · **설치 스크립트 이름 집합 = 승인본**(`esbuild@0.28.2 [postinstall]` · `workerd@<판> [postinstall]` — wrangler 판이 바뀌면 workerd 판만 다르다 · 〔B-11〕 (b)).
5. 어느 하나라도 어긋나면 ⓪-8(새 이름 · 강등 · exotic · 새 설치 스크립트 이름 · 숙성 창 밖 차이 → U-4).

**⓪-4** `pnpm install --frozen-lockfile --ignore-scripts` 두 번 — 저장소 한 번 · 매니페스트와 lock만 복사한 빈 트리 한 번(ci.yml 꼴).

**⓪-5** `pnpm --filter @jt/events --fail-if-no-match test` → `Tests  267 passed (267)` — **필수**(events importer 줄이 바뀐다).

**⓪-6** `pnpm --filter @jt/content --fail-if-no-match test` → `Tests  398 passed (398)`(content importer 줄도 바뀐다).

**⓪-7** `pnpm --filter @jt/web --fail-if-no-match test` → §1-2와 같은 빨강(`2 failed | 1 passed (3)` · `329 failed | 22 passed (351)` · 원인 셋 그대로).

**⓪-8** 조건이 깨지면 되돌리고(`git checkout -- apps/web/package.json pnpm-lock.yaml` + frozen 재설치) 멈춘 뒤 여쭌다(U-4). 강등 · exotic은 예외 없이 멈춘다(DC-3 — 우회 금지).

**⓪-9 커밋**: gitleaks staged 0 → 파일 이름으로 스테이징(`apps/web/package.json` · `pnpm-lock.yaml`) → 커밋 ②(D17 — 설계 확정 커밋 ① 바로 뒤). 설치한 wrangler 정확 판을 build-notes와 ADR 0011(커밋 ③)에 옮긴다.

### D4 `next.config.ts` 전문 초안

```ts
import type { NextConfig } from 'next';

// apps/web/next.config.ts — T091 · OpenNext lean(ADR 0004 · ADR 0011). 기본값에서 벗어나는 키만 둔다.
// cacheComponents · experimental 키는 두지 않는다: Cache Components는 dynamicParams와 함께 쓸 수 없고(Next 문서),
// @opennextjs/cloudflare 1.20.19 빌드가 「not fully supported」 경고를 낸다.
const nextConfig: NextConfig = {
  // FR-030 · contracts/bff-api.md 「이미지 로더」 · T089 G14: next/image 커스텀 로더(cdn.joshuatech.dev/cdn-cgi/image/…).
  // images.unoptimized는 두지 않는다 — 켜면 Next가 로더를 부르지 않는다(Next 16.4.6 get-img-props · ADR 0011).
  images: {
    loader: 'custom',
    loaderFile: './src/lib/image-loader.ts',
  },
  // 지우지 않는다(.claude/rules/web.md · contracts/bff-api.md 「번들 예산」 · FR-027).
  // OpenNext workerd 안내(https://opennext.js.org/cloudflare/howtos/workerd)가 jose를 workerd 전용 코드가 있는 패키지 목록에 두고
  // 그런 패키지를 이 키에 넣으라고 한다. 이 키는 Next 서버 번들러만 jose를 건너뛰게 하고, OpenNext esbuild 단계가 jose를
  // Worker 번들에 넣는다 — 「Workers에는 node_modules가 없어 external이면 실행이 실패한다」는 이 조합에 해당하지 않는다.
  // 참고(2026-11-30): jose 6.x exports에는 workerd 조건이 없다(webapi 단일 빌드). 효과 확인 = VD-T089-5(T092).
  serverExternalPackages: ['jose'],
  // next build 형 검사는 시험을 뺀 설정으로 한다 — T089 시험 파일의 알려진 형 오류(T092에서 정리)가 빌드를 막지 않게(T091 설계 D7).
  typescript: { tsconfigPath: './tsconfig.build.json' },
  // X-Powered-By: Next.js · X-OpenNext: 1 응답 헤더를 내지 않는다.
  poweredByHeader: false,
};

export default nextConfig;
```

- `trailingSlash` 없음(기본 false) — h-1은 `/ko`를 리디렉트 없이 200으로 받아야 한다(TS-07 · hello.spec.ts의 `freshGet(…, { maxRedirects: 0 })`).
- jose는 T091에 설치되지 않는다. 최소 앱의 컨테이너 OpenNext 빌드에서 jose 미설치 + 이 키는 경고만 · 오류 0이었다(〔I-3〕) — 실물은 VD-T091-13.
- 과제 문면의 「제거하면 서버 번들에서 빠진다」는 주석에 옮기지 않는다(W-12 · C-16).

### D5 `open-next.config.ts` 전문 초안

```ts
import { defineCloudflareConfig } from '@opennextjs/cloudflare';
import staticAssetsIncrementalCache from '@opennextjs/cloudflare/overrides/incremental-cache/static-assets-incremental-cache';

// apps/web/open-next.config.ts — T091 · ADR 0004 lean: 캐시는 static-assets incremental cache + cache interception만.
// 재검증 · 큐 · 태그 캐시 · 퍼지는 쓰지 않는다(기본 dummy) — 페이지는 전부 프리렌더(완전 정적)다.
// interception 폴백(enableCacheInterception: false)의 조건 · 순서는 ADR 0011(원인별).
export default defineCloudflareConfig({
  incrementalCache: staticAssetsIncrementalCache,
  enableCacheInterception: true,
});
```

- 근거: `defineCloudflareConfig`는 `dangerous.enableCacheInterception`(기본 false) · `default.override.incrementalCache`(값이면 `() => value`로 감싼다) · `tagCache` · `queue` · `cdnInvalidation`(기본 `"dummy"`) · `default.routePreloadingBehavior`(기본 `"none"`)를 돌려준다(https://unpkg.com/@opennextjs/cloudflare@1.20.19/dist/api/config.js — 〔R2 A-2-4〕). static-assets 캐시는 읽기 전용이고 항목은 `cdn-cgi/_next_cache` 아래 자산에 있다(https://opennext.js.org/cloudflare/caching). vitest에서 이 모듈을 동적 import해 위 값이 그대로 나오는 것을 비판 B가 확인했다(〔I-6〕 — oc-1 실현 가능).

### D6 `wrangler.jsonc` 전문 초안(주석은 줄 단위 `//`만 — C-8 · wc-1 판독 규율)

```jsonc
// apps/web/wrangler.jsonc — T091 · prod Worker + env preview(ADR 0004 · ADR 0011 · contracts/bff-api.md §Worker · 환경 · §Cloudflare 존 설정).
// 바인딩은 ASSETS 하나뿐이다(KV · R2 · D1 · DO · IMAGES · services 0). 커스텀 도메인은 OpenTofu(infra/cloudflare/workers.tf)가 소유한다 — routes 없음.
{
  "$schema": "node_modules/wrangler/config-schema.json",
  "name": "joshuatech-web",
  "main": ".open-next/worker.js",
  // 날짜는 의도적으로만 올린다(ADR 0011). 2026-08-04부터 nodejs_compat이 기본으로 켜지지만 문면대로 남긴다(중복 · 무해).
  "compatibility_date": "2026-08-04",
  "compatibility_flags": ["nodejs_compat", "global_fetch_strictly_public"],
  "workers_dev": false,
  "preview_urls": false,
  "assets": {
    "directory": ".open-next/assets",
    "binding": "ASSETS",
    // Worker가 반드시 먼저 볼 경로만 — 페이지 경로(/ko · /en · /ja 등)는 넣지 않는다(자산으로 서빙될 수 있는 요청이 Worker 호출로 계상된다).
    "run_worker_first": ["/api/*"],
    // run_worker_first가 있으면 @opennextjs/cloudflare 1.20.16+가 요구한다(Next는 public 파일을 정확한 경로에서만 서빙한다).
    "html_handling": "none"
  },
  // Workers Caching은 꺼 둔다 — 켜면 정적 자산 요청까지 Worker 요청으로 과금된다. 기본값(꺼짐)을 명시해 둔다(env.preview로 상속).
  "cache": { "enabled": false },
  // Workers Logs. redact_query_string: 호출 로그 · 추적의 요청 URL에서 쿼리(callback code · state)를 지운다(env.preview로 상속).
  // 효과 확인 = T093 VD-T091-16 — 효과가 없으면 observability.logs.invocation_logs: false로 바꾼다(contracts/bff-api.md 「로그 · 마스킹」).
  "observability": { "enabled": true, "head_sampling_rate": 1, "redact_query_string": true },
  "vars": {
    "IDENTITY_M2M_URL": "https://identity-m2m-prod.joshuatech.dev",
    "AUTHENTIK_ISSUER": "https://auth.joshuatech.dev/application/o/web-bff/"
  },
  "env": {
    "preview": {
      "name": "joshuatech-web-preview",
      "workers_dev": false,
      "preview_urls": false,
      // vars는 상속되지 않는다 — env마다 다시 적는다. prod와 preview는 상류를 공유하지 않는다(web.md).
      "vars": {
        "IDENTITY_M2M_URL": "https://identity-m2m-dev.joshuatech.dev",
        "AUTHENTIK_ISSUER": "https://auth.joshuatech.dev/application/o/web-bff-dev/"
      }
    }
  }
}
```

- DC-6 (a)로 정해졌다 — 위 `observability` 줄이 커밋본이다. VD-T091-16에서 효과가 없으면 `"observability": { "enabled": true, "head_sampling_rate": 1, "logs": { "invocation_logs": false } }` 꼴로 바꾸고(`logs`는 `observability` 안의 속성이다 — 최상위 `logs` 키는 스키마 밖이고 wc-1이 모르는 키로 거부한다 · wrangler 4.169.0 스키마 `Observability.logs.invocation_logs` — `.superpowers/t091/evidence/r1/ext/wrangler-4.169.0/config-schema-excerpt.json`:27 · :59–:74 · 〔VA-9〕) wc-5 기대 · 계약 :127 · web.md:43 문장을 같은 변경에서 고친다(시험 먼저 · 한 줄 알림 — T093 몫).
- 상속(wrangler 4.168.0 `inheritable` · `notInheritable` — 〔R2 A-3-3〕): `compatibility_*` · `assets` · `workers_dev` · `preview_urls` · `observability` · `cache`는 env로 상속, `vars` · `images` · 바인딩류는 비상속. `--env preview` dry-run에서 assets · observability 상속 + vars 교체를 비판 B가 확인했다(〔B-10〕 탐침). `env.preview`의 `workers_dev` · `preview_urls`는 상속되지만 t086 인계 문구(「최상위와 `env.preview` 모두」 — t086:999)대로 적는다.
- 4.168.0 dry-run에서 이 설정의 미지 필드 경고는 0이다(`redact_query_string` · `cache` · `preview_urls` 포함 — 〔I-9〕).
- `not_found_handling`을 생략하면 `none`이다 — 자산에 없는 요청은 Worker로 간다(페이지는 HTML 자산이 없어 Worker를 거친다 — plan A1 그대로).
- `html_handling: "none"`이면 자산 서버는 `.html` 정확 경로만 HTML로 서빙한다 → T093 VD-2 옵션 B(프리렌더 HTML을 `/ko` 같은 확장자 없는 경로로 자산화)와 부딪힌다(〔R2 C-4〕 — §5-2 T093 인계).
- `AUTHENTIK_ISSUER` 값은 계약에서 나온다(bff-api.md:15 · 공개 호스트 — hostnames-and-access.md:25). 값 꼴은 계약 「설정 유효성」(:16)을 따른다.
- vars 값은 공개 호스트뿐이다. 비밀은 Workers Secrets(T092)다(web.md:44). `.env*` 파일은 Worker 번들 경로가 있어 쓰지 않는다(C-24).

### D7 package.json scripts · tsconfig · 형 검사

**scripts**(조각 ① — pk 시험 먼저)

```json
{
  "build": "node scripts/gen-content.mts --mode production && next build",
  "dev": "node scripts/gen-content.mts --mode development && next dev",
  "start": "next start",
  "typecheck": "node scripts/gen-content.mts --mode production && next typegen && tsc --noEmit -p tsconfig.build.json",
  "test": "vitest run"
}
```

- `build`를 OpenNext가 그대로 부른다(`config.buildCommand ?? "pnpm build"` · cwd = apps/web · env = process.env — @opennextjs/aws 4.2.1 `buildNextApp.js` · `helper.js` — 〔R2 A-1-11 · A-2-9〕). 그래서 **어떤 스크립트도 `build` 이름으로 `opennextjs-cloudflare build`를 부르지 않는다**(재귀 — pk-1). OpenNext 명령은 `pnpm --filter @jt/web exec opennextjs-cloudflare <cmd>`로 부른다(배포 스크립트는 T093).
- `prebuild` 수명주기는 쓰지 않는다 — `next build`를 직접 부르면 생성이 빠지고, pnpm `enablePrePostScripts`에 숨은 의존이 생긴다(〔R3 §1-4〕 (나)). 사슬 밖 빌드가 낡은 · dev 산출을 쓰는 경로는 모드 가드가 닫는다(D8 · 〔B-4〕).
- `typecheck`가 생성을 먼저 돈다 — `src/content/notes.ts`가 생성 JSON을 import한다. `next typegen`은 `next-env.d.ts` · `.next/types`를 만든다(독립 tsc 전제 — 〔R3 §3-1〕).
- `start`는 사용자 편의 꼴이다. 합격선 6의 측정은 자식 PID를 쥐려고 `node node_modules/next/dist/bin/next start`를 직접 부른다(〔B-8〕).

**`tsconfig.json`**(전체 — 편집기 · 기록용 전체 검사 · Next가 고칠 키 0)

```json
{
  "compilerOptions": {
    "target": "ES2017",
    "lib": ["dom", "dom.iterable", "esnext"],
    "allowJs": false,
    "skipLibCheck": true,
    "strict": true,
    "noEmit": true,
    "esModuleInterop": true,
    "module": "esnext",
    "moduleResolution": "bundler",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "allowImportingTsExtensions": true,
    "jsx": "react-jsx",
    "incremental": true,
    "plugins": [{ "name": "next" }]
  },
  "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx", "**/*.mts", ".next/types/**/*.ts", ".next/dev/types/**/*.ts"],
  "exclude": ["node_modules", ".open-next"]
}
```

- 강제 키(module · esModuleInterop · moduleResolution · resolveJsonModule · isolatedModules · jsx) · 제안 키(target · lib · allowJs · skipLibCheck · strict · noEmit · incremental) · include의 `.next` 글롭 · plugins를 모두 커밋본에 둔다 → `next build`가 바꿀 키 0(writeConfigurationDefaults.js — 〔R2 A-1-9〕 · 〔R3 §3-1〕 실측: 없던 `allowJs` · `.next/dev/types` · `plugins`만 더했다 · 〔I-4〕 빌드 뒤 두 tsconfig diff 0). `allowJs: false`는 「없을 때만 쓰는」 제안 키라 그대로 남는다.
- `allowImportingTsExtensions`(+ `noEmit`) = t090 인계(t090:1261). `@jt/content` 형 import가 packages/content `src/*.ts`(`.ts` 확장자 import)를 프로그램에 넣기 때문이다 — 없으면 TS5097 6건(〔R3 §2-7〕).
- `paths`(`@/*`)는 두지 않는다 — 생성 스크립트를 Node가 직접 돌려 tsconfig를 읽지 않는다(〔R3 §1-4〕).

**`tsconfig.build.json`**(next build · `typecheck` 관문)

```json
{
  "extends": "./tsconfig.json",
  "exclude": ["node_modules", ".open-next", "tests", "**/*.test.ts", "**/*.test.tsx", "**/*.test.mts", "**/__tests__"]
}
```

- `exclude`는 상속 시 합쳐지지 않고 바뀐다 — 그래서 `node_modules` · `.open-next`를 다시 적는다.
- 근거: Next 16.4.6 build는 「the complete project selected by the configured `tsconfig`, including test files」를 project-local `tsc`로 검사한다. 지금 T089 시험 파일은 24건으로 깨진다(TS2348 23 — `fake-upstream.ts:133` · TS2307 1 — `./gateway` 부재). `typescript.tsconfigPath`로 시험을 뺀 설정을 주면 통과했고 Next는 그 파일을 고치지 않았다(〔R3 §3-4〕 · `logs/nx-build-tsconfigpath.log`).
- packages/content `src` 4개가 이 프로그램에 든다(`import type` · 생성 스크립트). R3는 typescript 6.0.3 · 7.0.2에서 `mdx.ts:481` TS2345 1건을 관찰했다. **설치한 5.9.3에서 조각 ⑤의 `typecheck` 첫 빨강이 그 줄이면** 형 표기만 고친다(C-3 ② — 동작 0 · content 398 · mx-6 그대로). 5.9.3에서 그 오류가 없으면 고치지 않고 「관찰 0」을 기록한다(〔A-18〕). 그 밖 오류가 나오면 기록하고 같은 규율로 고친다 — 시험 파일이면 멈춘다.
- 전체 `tsc --noEmit -p tsconfig.json`은 오류 파일 집합으로만 판정한다(합격선 4 — ⊆ T089 두 자리 · T091 파일 0 · 수와 code별 분포는 기록 — 〔B-13〕). e2e 형 검사는 루트에 typescript를 둘 수 없어(config-hygiene) 경로를 T093 이후에 정한다(기록 15건 — 〔R3 §3-6〕).

### D8 생성 단계 — `apps/web/scripts/gen-content.mts`(t090:1249–:1257 계약 + C-5)

| 항목 | 정함 |
|---|---|
| 실행 | `node scripts/gen-content.mts --mode production\|development [--out <dir>]`(Node 24 타입 스트리핑 — erasable 문법만 · 형은 `import type` · import는 `@jt/content` · `node:*`뿐 — `@/` 0) |
| 인자 | `--mode`는 정확히 한 번 · 값은 `production` · `development`만. `--out`은 많아야 한 번이고 바로 뒤에 값이 있어야 하며, 그 값은 비지 않고 `--`로 시작하지 않는다(〔VB-10〕 ②). 어긋나면(없음 · 모르는 값 · 둘 · 모르는 인자 · `--out` 두 번 · 값 없음 · 빈 값 · `--`로 시작하는 값 — 〔VB2-3〕 ①) stdout 0 · stderr 한 줄 `content-gen: error usage` · exit 2 · 파일 쓰기 0 |
| 호출 | `COLLECTIONS` × `LANGS`(3 × 3)마다 `getCollection(c, { lang, includeDrafts: mode === 'development' })` — **명시해서** 넘긴다(N-1 · `NODE_ENV`에 기대지 않는다). root는 넘기지 않는다(로더 기본 → `JT_CONTENT_ROOT`가 있으면 그것 — loader.ts:376–:386 · C-5) |
| 출력 자리 T | 기본 = 스크립트 위치 기준 `../src/generated/content/`(cwd 무관 — `new URL(…, import.meta.url)`) · `--out <dir>`이면 그 디렉터리(시험용 · `path.resolve`) |
| **소유 판정**(〔B-1〕 — 쓰기 · 지우기 전에 한 번) | `lstat(T)`: ENOENT = 없음 → 진행. 링크(심볼릭 링크 · junction — `isSymbolicLink()`)이거나 디렉터리가 아니면 → 거부. 디렉터리면 항목마다 `lstat`: 모두 일반 파일이고 이름이 표식 `_content-gen.json` 또는 산출 이름 `^(study\|blog\|projects)\.(ko\|en\|ja)\.json$`이며, 표식이 있으면 그 내용을 UTF-8로 읽어 `JSON.parse`한 값이 키가 정확히 둘(`owner` · `mode`)인 일반 객체이고 `owner`가 `content-gen` · `mode`가 `production` 또는 `development`일 때만 진행한다(파싱한 값으로 비교 — 공백 · 키 순서 무관 · 〔VB-10〕 ①). 표식이 JSON이 아니면(깨짐 · 앞에 BOM — `JSON.parse`는 BOM을 받지 않는다) 거부다. 빈 디렉터리도 진행한다. 거부 = stdout 0 · stderr 정확히 한 줄 `content-gen: error usage` · exit 2 · 쓰기 · 지우기 0. ENOENT 밖의 `lstat` 오류는 「그 밖 예외」다 |
| 파일 | 산출 `<컬렉션>.<lang>.json` 9개 · `JSON.stringify(items, null, 2)` + `\n`(LF · 끝 줄바꿈 하나) + 표식 1개 |
| **표식 `_content-gen.json`**(〔B-1〕 소유 + 〔B-4〕 모드 — 한 파일) | `{ "owner": "content-gen", "mode": "<mode>" }`를 `JSON.stringify(v, null, 2)` + `\n`로 쓴다. 이름은 앞 `_` 때문에 산출 이름 정규식 밖이다. 생성기가 쓴 디렉터리라는 증거이자 `notes.ts` 모드 가드의 입력이다 |
| 항목 꼴 | `{ collection, slug, lang, translations, readingTime, data }` — `data` = 프런트매터에서 `sources`만 뺀 것(키 순서는 로더 결과 그대로). **html · headings · sources 0**(t090:1260 〔B-9〕 · 〔R3 §1-2〕: html 포함 18,642 B → 뺀 목록 3,009 B · 서버 청크에만 들고 브라우저 청크 0) |
| 원자성 · 지우기 | 같은 부모에 임시 디렉터리 `.<T 이름>.tmp-<pid>`를 비재귀 `mkdir`로 만들고(부모가 없으면 부모만 재귀로 만든다) 10개를 다 쓴다 → T가 있으면 소유 판정에서 확인한 파일만 이름으로 하나씩 `unlink`하고 옵션 없는 `rmdir`(재귀 삭제 0 — 그 사이 다른 항목이 생기면 `rmdir`이 실패해 「그 밖 예외」가 된다) → rename. 임시 디렉터리도 자기가 쓴 파일만 지운다. 지우기와 rename 사이의 짧은 틈은 빌드 시점 전용이라 받아들인다(§5-1 11) |
| 성공 | exit 0 · stderr 0 · stdout 한 줄 `content-gen mode=<mode> files=9 items=<n>`(files = 산출 9 — 표식은 세지 않는다 · n = 9 파일 항목 합) |
| `ContentValidationError` | stderr = `error.message`(issue마다 `<file>[:<line>]: <field> (<code>)` 줄 · 값 0 — loader.ts:47–:70) · **T(소유 확인된 것)와 임시 디렉터리를 위 방식으로 지운다**(낡은 산출물로 다음 `next build`가 통과하지 않게) · exit 1 · stdout 0 |
| 그 밖 예외 | stderr 정확히 한 줄 `content-gen: error <name>`(**`error.name`만 — t090:1254 그대로 · code · 메시지 · 경로 · 스택 0** — 〔A-2〕 · t090 〔B-11〕) · 두 디렉터리를 위 방식으로 지운다(T는 소유 확인된 경우만) · exit 1 |
| 결정성 | 같은 입력 → 바이트 같은 10 파일(시각 · pid · 절대 경로 0) |
| 끝내기(〔VF-1〕) | 모든 갈래(성공 · 인자 오류 · 검증 오류 · 그 밖 예외)에서 `process.exitCode`를 정하고 자연 종료한다 — `process.exit(` 호출 0(gc-10 · t090 선례 `packages/content/src/schema.ts`:399). 까닭: `process.emitWarning`은 `process.nextTick`으로 stderr에 나가므로, 같은 틱에서 `process.exit()`로 끝내면 경고(예: DEP0147)가 stderr에 실리지 않아 gc-4 · gc-11 (e) · (e')의 stderr `''` 단언이 공허해진다(〔VFP-2〕 Node v24.11.1: 즉시 exit = stderr 0 B · 자연 종료 = 247 B). 열린 핸들 때문에 자연 종료가 되지 않으면(자식 timeout 60 s가 드러낸다) 우회하지 않고 멈춰 보고한다 |
| 규칙 | `apps/web/scripts/**`에는 infra.md도 주입된다(t086 정정 노트 8 — 「MUST be idempotent」: 두 번 돌려도 같은 끝 상태 = gc-4 · 두 번째 실행은 표식으로 소유가 확인된다) |

- 「파일 아래 경로」(`--out <파일>/sub`)는 OS마다 `lstat` 결과가 다르다(Linux ENOTDIR · Windows ENOENT — 〔VP-1〕 실측. 〔B-5〕 탐침은 `mkdir` · `mkdtemp` · `writeFile`만 쟀다 — 〔VA-6〕). 이 설계에서는 Linux는 `lstat` 단계의 그 밖 예외, Windows는 임시 디렉터리를 만드는 단계의 그 밖 예외(파일 아래 비재귀 `mkdir` = ENOENT · 파일에 재귀 `mkdir` = EEXIST — 부모 확인 방식과 무관하게 `error.name`은 `Error` · 〔VP-1〕)가 되어 **두 OS 모두 `content-gen: error Error` · exit 1**이다(code를 싣지 않으므로 OS 차이가 줄에 나타나지 않는다 — 〔A-2〕가 〔B-5〕를 해소).
- **`src/content/artifact-mode.ts`**(순수 — 〔B-4〕): `export function assertArtifactMode(meta: unknown, nodeEnv: string | undefined): void` — `nodeEnv === 'production'`인데 `meta`가 정확히 `{ owner: 'content-gen', mode: 'production' }`(키 둘)이 아니면 고정 문구로 던진다(값 0 — 예: `content artifacts were not generated in production mode (run the web build script)`). 그 밖 `nodeEnv`(development · test · 없음)에서는 아무것도 하지 않는다.
- **`src/content/notes.ts`**(서버 컴포넌트 전용): study 세 파일과 `_content-gen.json`을 정적 import하고 `getStudyNotes(lang)`를 낸다. `getStudyNotes`는 맨 먼저 `assertArtifactMode(meta, process.env.NODE_ENV)`를 부른다 — `next build`(NODE_ENV = production)가 development 산출(draft 포함)이나 표식 없는 산출로 프리렌더하면 그 자리에서 던져 빌드가 실패한다(닫힌 쪽 — 사슬 밖 `exec next build` · 낡은 산출 재사용 경로 · 〔B-4〕). 형 `ContentMeta`는 `import type { ContentItem, Frontmatter, Lang } from '@jt/content'`에서 만든다(`Pick` · `Omit` — web.md:14 「at most `import type`」). JSON 추론이 넓어(`lang: string`) `as readonly ContentMeta[]` 단언을 한 곳에 둔다 — 꼴은 생성기 시험(gc-2)이 고정한다.
- 시험 도우미의 자식 env는 허용 목록이다(C-20 · 〔B-15〕): `PATH` · `SystemRoot` · `TEMP` · `TMP` · `TMPDIR` · `HOME` · `USERPROFILE` · `LOCALAPPDATA` 가운데 부모에 있는 것 + 사례별 `JT_CONTENT_ROOT` · `NODE_ENV`. 그래서 `FORCE_COLOR` · `NO_COLOR`(K-11) · `NODE_OPTIONS` · `NODE_PATH`(pnpm 실행 셈이 넣는다 — ci.yml 머리 주석)가 새지 않는다. 지금 노트 2편은 코드 펜스가 없어 K-11 경고가 재현되지 않는다 → 펜스 픽스처로만 잡힌다(gc-7 — 공허 방지 · 〔R3 §1-3〕). 도우미는 부모 env를 인자로 받는 순수 함수다(기본값 `process.env`). 거부 목록(T090 `childEnv` 꼴 — packages/content/tests/mdx.test.ts:114–:123)으로 되돌리면 목록에 없는 이름(`NODE_PATH` 등)이 다시 새므로, gc-12가 무작위 바늘 이름으로 둘을 가른다(〔VB-7〕). 부모의 `JT_CONTENT_ROOT`도 넘기지 않는다 — 사례가 명시할 때만 싣는다.

### D9 경계 가드 — 원천 · 조건부 exports · T093 meta(3겹 — 〔R3 §2-4〕 (C))

| 층 | 무엇을 · 언제 | 소유 |
|---|---|---|
| ① 원천 가드 | **apps/web 소스 확장자 전체**(`.ts` `.tsx` `.mts` `.cts` `.js` `.jsx` `.mjs` `.cjs`) − {`scripts/**` · `tests/**` · `node_modules` · `.next` · `.open-next`}의 `@jt/content` import 꼴 · `'use server'` 지시문 · `'use client'` 파일의 import(지시문은 두 따옴표 꼴 모두 — 〔VB-8〕) — vitest 시점. 루트 진입 파일(`next.config.ts` · `open-next.config.ts` · 생기면 `proxy.ts` · `middleware.ts` · `instrumentation.ts`)이 범위에 든다(〔B-12〕) | T091(bd-1–bd-3 · bd-5) |
| ② 조건부 exports | 번들러 해석 — `next build`(Turbopack)의 페이지 · Route Handler · 클라이언트 컴포넌트 값 import가 컴파일 실패 · OpenNext esbuild(`conditions: ["workerd"]`)도 덮는다 | T091(C-3 ① · bd-4 · VD-T091-14) |
| ③ meta 가드 | `.open-next/server-functions/default/apps/web/handler.mjs.meta.json` inputs에 packages/content 전이 닫힘 110 이름 · `packages/content/` 0 — 매 빌드 | T093(t090:1267 — **경로 정정 확인**: 모노레포에서는 번들 · metafile이 `…/default/apps/web/handler.mjs{,.meta.json}`이고 `…/default/handler.mjs`는 다시 내보내기 한 줄 · `.meta.json` 없음 — 〔R2 A-2-9〕 · 최소 앱 컨테이너 빌드로 확인 〔I-3〕 · 실물 VD-T091-6). `.open-next/middleware/handler.mjs`는 옆에 metafile이 없다 — 미들웨어가 생기면 그 번들을 보는 가드는 T093이 정한다(〔B-12〕) |

**① 원천 가드 판정**(정규식 스캐너 — 문자열 · 템플릿 · 정규식 리터럴을 아는 주석 제거 뒤 · C-4 · 〔VB-4〕)

| 꼴 | 판정 |
|---|---|
| `import type { X } from '@jt/content'`(여러 줄 포함) · `export type { X } from '@jt/content'` · 형 자리의 `typeof import('@jt/content')` | 허용 |
| `import { type X } from '@jt/content'`(인라인 type) | **금지**(C-4) |
| 값 named · default · namespace · `import type, { a }`(default 이름 `type` + 값) · 부수 효과 `import '@jt/content'` · `export { x } from` · `export * from` · 동적 `import()` · `require()` · 하위 경로 `@jt/content/…` · 상대 경로로 `packages/content` 진입 | 금지 |
| 문자열 속 `//` 뒤 같은 줄의 값 import(예: `const u = 'https://x'; import { getCollection } from '@jt/content';`) | 금지(주석으로 가려지면 안 된다 — 〔B-12〕) |
| 정규식 리터럴 속 `/*` · `//`(예: `s.replace(/\/*$/, '')` · `/^\/\//.test(u)`) 뒤 같은 줄 · 다음 줄의 값 import · 중첩 템플릿(`${…}` 안의 템플릿) 뒤의 값 import | 금지(정규식 · 템플릿을 주석으로 읽어 뒤 코드를 가리면 안 된다 — 〔VB-4〕) |
| `.tsx` · `.jsx`의 JSX — 닫는 태그(`</span>` — 닫는 태그가 하나뿐인 컴포넌트 포함) · JSX 텍스트의 `'`(예: `Don't`) · 닫는 태그 뒤 같은 줄 JSX 주석 속 언급(예: `<div><p>x</p>{/* import('@jt/content') */}</div>` — 〔VF-2〕) | 허용(위반 0 — `</`를 정규식으로, 텍스트의 `'`를 줄을 넘는 문자열로 읽어 끝 상태를 깨면 안 된다 — 〔VB2-1〕. 닫는 태그 규칙이 없으면 `/p>{/`를 정규식으로 읽어 뒤 주석 속 `import(`가 코드로 드러난다 — 〔VF-2〕) |
| 주석 · 문자열 안 언급 · 다른 패키지 | 허용 |
| `'use server'` · `"use server"` 지시문 | 금지(Server Action 0 — 〔브리프 [8]〕 GHSA-p3m5 비해당 근거) |
| 첫 문장이 `'use client'` · `"use client"`인 파일의 `src/content/**` · `src/i18n/dictionary.ts` · `src/generated/**` · `*.json` import(상대 경로 포함) | 금지(사전 · 생성 JSON이 브라우저 청크로 새지 않게 — 〔A-19〕 = 〔B-14〕 · 큰따옴표 꼴 〔VB-8〕) |

- `scripts/**`는 범위 밖이다(생성 스크립트는 값 import가 정상). `tests/**`도 범위 밖이다(i18n 시험이 `LANGS` 값을, gc 시험이 `getCollection`을 import한다 — dc-4 · gc-2).
- 말뭉치: R3 탐침 21건(정규식 · TS 파서 모두 21/21 — `logs/guard-proto.log`)과 같은 꼴 + 문자열 속 `//` 사례 + 정규식 리터럴 · 중첩 템플릿 사례(〔VB-4〕) + `'use client'` · `"use client"` 사례(〔VB-8〕) + JSX 사례(`.tsx` 임시 파일 — 허용(위반 0): 닫는 태그가 하나뿐인 컴포넌트 · JSX 텍스트의 `'`(예: `Don't`) · 닫는 태그 뒤 같은 줄 JSX 주석 속 `@jt/content` 언급 — 〔VB2-1〕 · 〔VF-2〕)를 시험 안 임시 파일로 다시 쓴다(탐침 원천은 보지 않는다). 금지 꼴은 각각 걸려야 하고 허용 꼴은 0이어야 한다(양성 대조 — bd-1 · bd-5).
- **주석 제거기 규칙**(C-4 · 〔VB-4〕 — 〔VP-7〕: 문자열 · 템플릿만 아는 제거기는 `/\/*$/` 줄 다음의 동적 `import('@jt/content')`를 지웠고 끝 상태도 「코드」였다)
  - 문자열(작은따옴표 · 큰따옴표 — `\` 이스케이프를 따른다) · 템플릿(백틱 — `${` … `}` 안은 코드로 다시 읽고 중괄호 깊이를 센다 · 그 안의 템플릿도 같다) · 정규식 리터럴 안의 `//` · `/*`는 주석이 아니다.
  - 정규식 리터럴 판별 = 직전 의미 토큰 규칙: 직전 토큰이 식의 끝(식별자 · 수 · 문자열 · 템플릿 끝 · `)` · `]` · `}`)이면 `/`는 나눗셈이고, 그 밖(연산자 · 구두점 · 파일 처음 · 키워드 `return` · `typeof` · `case` · `do` · `else` · `in` · `instanceof` · `new` · `delete` · `void` · `throw` · `yield` · `await` 뒤)이면 정규식 시작이다. 정규식 안에서는 `[…]` 문자 클래스와 `\` 이스케이프를 따르고, 닫는 `/` 뒤 플래그 글자를 건너뛴다.
  - **줄 끝 규칙**(〔VB2-1〕 ①): 문자열 · 정규식 리터럴은 이스케이프되지 않은 줄 끝에서 끝난다 — 거기서 코드 상태로 돌아간다(JS 문법 · 줄을 넘는 것은 블록 주석 · 템플릿뿐이다).
  - **JSX 닫는 태그**(〔VB2-1〕 ②): `.tsx` · `.jsx`에서 `<` 바로 뒤의 `/`는 닫는 태그다(정규식 시작이 아니다).
  - 파일 끝 상태가 코드가 아니면(닫히지 않은 블록 주석 · 템플릿 — 문자열 · 정규식은 줄 끝 규칙으로 그 줄에서 끝난다) 그 파일은 위반이다(닫힌 쪽 — bd-1).
  - 남는 모호함: `)` · `}` 바로 뒤의 정규식(`if (x) /re/.test(y)` 꼴)은 나눗셈으로 읽힌다. 드문 꼴이고 뒤 코드가 가려지는 경우는 더 드물다. JSX 텍스트(`//` · `/*` · 따옴표)는 파싱하지 않는다 — 식별자 · `)` 뒤 텍스트의 `/*`(예: `<p>a/*b</p>`)는 블록 주석 시작으로 읽혀 다음 `*/`까지를 가리고, `*/`가 없으면 파일 끝 상태로 위반이 된다(닫힌 쪽). `>` 뒤의 `/`(예: `<code>/api/*</code>`)는 정규식 리터럴 `/api/`로 읽혀 닫히므로 가리지 않는다(§5-1 20 — 받아들인 위험 · 〔VB2-1〕 · 〔VF-3〕). 값 import는 ② 조건부 exports가 빌드에서, `'use server'`는 VD-T091-2(Server Action 0)가 빌드에서 다시 본다. `'use client'` 파일의 JSON import는 ①만 본다(§5-1 17 · 20).

**② 조건부 exports**(C-3 ① — `packages/content/package.json`)

```json
"exports": {
  ".": {
    "react-server": "./src/node-only.js",
    "browser": "./src/node-only.js",
    "worker": "./src/node-only.js",
    "workerd": "./src/node-only.js",
    "edge-light": "./src/node-only.js",
    "default": "./src/index.ts"
  }
}
```

- `src/node-only.js`: import되면 고정 문구 하나로 던진다(값 0 — 예: `@jt/content is Node-only: pages import the generated artifacts and at most import type from it (web.md; T091)`). 파일 이름 자체가 진단이다 — Turbopack 값 import 오류가 「not found in module …/node-only.js [app-rsc]」로 그 이름을 보인다(〔R3 §2-2〕 throw 꼴).
- 순서: 조건을 앞에, `default`를 끝에 둔다(Node 규칙 「earlier entries have higher priority」 · `default` 「should always come last」 — 〔R3 §2-3〕). client-only 선례는 `default`가 앞이지만 Next 특수 처리 덕이라(추론) 따르지 않는다.
- 영향 없음(실측 — 〔R3 §2-2〕): vitest(node)는 `default`를 고른다 · Node 실행도 `default`(생성 스크립트) · packages/content 시험은 상대 import(tests/loader.test.ts:62) · JSON Schema CLI는 `node src/schema.ts`. TypeScript(`moduleResolution: bundler`)는 이 조건들을 맞추지 않아 `default` → `src/index.ts`로 형을 푼다(추론 — 조각 ⑤ `typecheck`로 확인).
- `null` 꼴은 「Can't resolve」로 읽혀 의존 누락처럼 보여 택하지 않는다(〔R3 §2-4〕).
- webpack 모드(`next build --webpack`)는 미측정이다 — 쓰지 않는다(Turbopack 기본 · OpenNext 1.12.0+ 지원 — 〔R3 §2-3〕).

### D10 i18n · `/` 라우트

- **로케일**: `src/i18n/locales.ts` `LOCALES = ['ko','en','ja'] as const` · `isLocale(x)`. 형 `Lang`은 `import type`로 `@jt/content`에서. 값 `LANGS`는 import하지 않는다(가드) — 대신 dc-4가 `LOCALES`와 `LANGS`(mdx.ts:46 · index.ts:10 — 〔VA-5〕)의 같음을 고정한다.
- **사전**: `src/i18n/{ko,en,ja}.json`(문면) · `getDictionary(lang)` = 정적 import 셋에서 고르기(동기 · 서버 컴포넌트만 import — 브라우저 청크 0: 〔R3 §1-2〕 실측과 같은 기제 · 클라이언트 컴포넌트의 import는 bd-5가 막는다). 형 `Dictionary = typeof ko` · `const en: Dictionary = enJson`(빠진 키는 형 검사가 잡는다) + 양방향 키 동치 · 빈 값 0 · 자리표시 `{name}` 집합 같음은 런타임 시험(dc-1–dc-3 — JSON 모듈 값에는 초과 속성 검사가 없다 · 〔R3 §4-4〕). 런타임 i18n 라이브러리 0(web.md:48).
- 키(최소): `site.title` · `site.description` · `nav.label` · `nav.locale.{ko,en,ja}`(자기 언어 이름) · `project.heading` · `project.body` · `notes.heading` · `notes.empty` · `notes.readingTime`(`{minutes}`) · `notes.translationMissing` · `footer.text`.
- **`app/route.ts`**(C-7)

```ts
// GET / → 302 /<lang>(FR-027 · h-4). 페이지 라우트가 아니라 Route Handler다 — web.md:49와 모순 없음(t086 D11).
// BFF 밖 유일한 서버 경로(상태 · 쿠키 · 상류 호출 0 — web.md · contracts/bff-api.md T091 보정 · ADR 0011).
export const dynamic = 'force-dynamic';
export function GET(request: Request): Response {
  const lang = negotiate(request.headers.get('accept-language'));
  return new Response(null, {
    status: 302,
    headers: { location: `/${lang}`, vary: 'accept-language', 'cache-control': 'no-store' },
  });
}
```

  - 상대 `Location`: 호스트 헤더 · 프록시 origin에 기대지 않는다(RFC 9110은 상대 참조를 허용). h-4는 `new URL(loc, base)`로 풀어 origin · pathname을 본다(site.ts:168–:181). `NextResponse.redirect`는 기본 307이고 절대 URL만 받는다(response.js:94–:105 · utils.js:125–:132 — 〔R1 §4-2〕) → 쓰지 않는다.
  - `cache-control: no-store`: 302는 휴리스틱 캐시 대상이 아니지만 T093 VD-2 Cache Rule(존 규칙)이 `/`를 덮으면 다른 로케일로 가는 302가 캐시될 수 있다(추론). Cloudflare 캐시는 `Vary`를 거의 보지 않으므로 `no-store`가 실제 방어다. `vary`는 표준 의미를 위해 둔다. 최소 앱 `next start`에서 `cache-control: no-store`는 유지되고, Next가 `vary` 앞에 `rsc, next-router-state-tree, next-router-prefetch, next-router-segment-prefetch`를 붙이며 `accept-language`는 남았다(〔I-5〕) — 계약 :97 문장은 「`Vary`에 `accept-language`가 든다」로 쓴다(§4-2).
  - 쿠키 · 상태 · 상류 호출 0. 요청 헤더만 읽는다(`next/headers` · `cookies()` 0 — rt-4).
- **`negotiate(header)`**(`src/i18n/negotiate.ts` · 순수): RFC 9110 §12.5.4 꼴 — 쉼표로 나눈 앞 32항목만 본다(Worker CPU 상한 — 긴 헤더 방어) · 항목 = 범위 + 선택 `;q=`(0–1 · 소수 셋째 자리까지 · 꼴 밖이면 그 항목을 버린다) · q 내림차순 · 같으면 원래 순서 · `q=0`은 제외 · `*`는 건너뛴다 · 범위의 주 태그(첫 `-` 앞)를 대소문자 무관으로 `LOCALES`와 맞춘다 · 맞는 것이 없으면 `ko`.

### D11 hello 페이지 · 레이아웃 · 컴포넌트

- **`app/[lang]/layout.tsx`**(루트 레이아웃 — 〔R3 §4-3〕 실측 꼴): `generateStaticParams()` = `LOCALES.map((lang) => ({ lang }))` · `export const dynamicParams = false` · `params`(Promise)를 풀어 `isLocale`이 아니면 `notFound()` · `<html lang={lang} data-jt-app="web"><body>{children}</body></html>` · 토큰 CSS 셋을 primitive → semantic → component 순으로 import · `generateMetadata` = 사전의 `site.title` · `site.description` + `icons: { icon: '/icon.svg' }`(C-19). `metadataBase` · hreflang `alternates`는 두지 않는다(SP-2).
- **`app/[lang]/page.tsx`**: 같은 `generateStaticParams` · `dynamicParams = false` · `notFound()` 꼴. 내용 = `Layout`(header = `Nav` · footer = 사전 문구) 안에 소개 절(`site.title` h1 · `project.body` — 「프로젝트 소개」 = 사전의 정적 문구 · 외부 링크를 둔다면 고정 https origin `<a>`) + 노트 절(h2 · `getStudyNotes(lang)` → `<ul>` · 항목마다 `NoteCard` · 0편이면 `notes.empty`).
- **`NoteCard`**(표식 정본 = site.ts:240–:254 · hello.spec.ts:141–:210)
  - 뿌리 요소 하나(`<article>`)에 `data-note-slug={slug}` · `data-note-lang={item.lang}` — **같은 slug를 다른 요소에 두지 않는다**(h-2는 slug별 요소가 정확히 1이길 요구 · h-5는 뿌리 그 요소의 `data-note-lang`을 본다 · pg-1이 페이지 전체에서 센다).
  - 뿌리 **안에** 제목 요소 하나(`data-note-title`) · `<time dateTime={pubDate}>`(값 = `pubDate` 문자열 · 표시 글자도 같은 값 — C-21) 하나 · 태그마다 `Badge`(`data-note-tag={tag}`) 하나씩 · `updatedDate` 등 다른 `<time>`은 목록에 그리지 않는다(같은 pubDate `time`이 둘이 되지 않게).
  - 배지 = `item.lang !== lang`일 때만 `Badge`(`data-translation-missing`) 하나 · 문구 = 사전 `notes.translationMissing`(판정은 속성 — 〔86-7〕).
  - 상세 페이지가 없어(SP-2 · W-21) 제목은 링크가 아니다 — 노트에서 생기는 프리페치 0.
- **`Nav`**(C-13): 세 로케일 `next/link`(`href="/ko"` 등 · **`prefetch={false}`** · `hrefLang` · 현재 로케일 `aria-current="page"`) · `/`로 가는 링크 0 · `nav aria-label`. `prefetch={false}`면 Next 16.4.6 Link는 화면 진입 관찰도, 마우스 · 터치 프리페치도 하지 않는다(link.js:106 · :321 · :337 · links.js:134–:150 — 실측 판독). 클릭 이동의 RSC 요청 하나는 남는다(페이지 이동 = 뷰 — ADR 0004:30 전제와 같다).
- **`Layout`**: `header` · `children`(main) · `footer` 자리(props slot). 반응형 slot 체계는 SP-2(FR-031 — spec.md:274 · 〔R1 §4-12〕).
- **`Card` · `Badge`**: 표시 전용 · `data-*` 속성 통과 · 스타일은 CSS Module(D12 규칙).
- **쿠키 · 저장소**: 페이지 · 레이아웃 · 컴포넌트에 `document.cookie` · `cookies(` · `localStorage` 0(테마 = `prefers-color-scheme`만 · 언어 = URL — web.md:35 · bff-api.md:97). 가드(pg-7) 범위는 표시 코드 = 여집합 꼴 「`app/**` · `src/**` − {`app/api/**`, `src/lib/**`}」 ∪ 표시 lib 둘(`src/lib/image-loader.ts` · `src/lib/image-fallback.ts`)이다 — 새로 생기는 표시 파일(`app/not-found.tsx` · `app/global-error.tsx` · `src/hooks/**` 등)은 기본으로 범위에 든다(〔VB2-4〕). BFF · 게이트웨이 자리(`app/api/**` · 표시 lib 둘을 뺀 `src/lib/**`)는 T092가 계약대로 쿠키를 다루는 곳이라 범위 밖이다(〔VB-2〕 · 〔VA2-4〕). 새 표시 코드는 `src/lib/` 밖에 둔다(이미지 lib 둘 예외 — D17 빌더 규칙). `sessionStorage`는 T092 로그아웃 표식이 쓸 수 있어 가드하지 않는다(t086:87). T092가 로그아웃 조작(`__Host-jt_csrf`를 읽어 `x-csrf-token` 헤더로 보냄 — bff-api.md:24)을 표시 코드에 두면 pg-7을 시험 먼저로 고쳐 읽기 도우미 한 곳만 예외로 둔다. 쿠키 쓰기(`document.cookie =`) 0은 그대로다(§5-2 T092 · §4-3).
- **404**(C-10): 내장 `/_not-found`. `/fr` · `/ko/x`의 응답 꼴은 VD-T091-3 · 9에서 기록한다(`data-jt-app` 표식이 없어도 시험 영향 0 · 최소 앱 `next start`의 `/fr`는 404 · `private, no-cache, no-store…` — 〔I-5〕).
- **접근성(최소)**: `<html lang>` · 제목 순서 h1 → h2 → h3 · `nav aria-label` · `aria-current`.

### D12 디자인 토큰(web.md:53–:54 · 판정 정본 = e2e/lib/site-probe.ts)

| 파일 | 접두 | 규칙 |
|---|---|---|
| `primitive.css` | `--jt-ref-*` | `:root { … }`에 원시 값만(`var(` 0) — 색 · 간격 · 모서리 · 글꼴 크기 · 굵기 |
| `semantic.css` | `--jt-sys-*` | `:root`의 각 값은 `var(--jt-ref-*)` · `var(--jt-sys-*)`만 참조 · sys → ref 사슬 ≥ 1 · **dark = `@media (prefers-color-scheme: dark) { :root { --jt-sys-*: var(--jt-ref-*) } }`로 sys만 다시 선언** |
| `component.css` | `--jt-comp-*` | `:root`의 각 값은 `var(--jt-sys-*)` · `var(--jt-comp-*)`만(ref 직접 참조 0) · comp → sys 사슬 ≥ 1 |

- 셀렉터는 정확히 `:root`만 — 탐침은 `selectorText`가 `:root`인 규칙만 센다(site-probe.ts:21 — `html` · `:root:not(…)` 0). 미디어 규칙 안의 `:root`는 센다.
- **`light-dark()` 금지**: LightningCSS가 sys 값을 `var(--lightningcss-light, var(--jt-ref-a))var(--lightningcss-dark, …)`로 바꿔 h-6의 「sys는 ref · sys만 참조」가 거짓이 된다(〔R3 §4-2〕 — 코드 판독 추론 · 브라우저 미측정). `color-scheme: light dark` 속성은 둬도 된다(LightningCSS가 `--lightningcss-*`를 더하지만 `--jt-` 밖이라 탐침이 무시).
- **컴포넌트 코드**(`src/design/components/**`의 `.tsx` · `.module.css`): 값은 `var(--jt-sys-*)` · `var(--jt-comp-*)`만 · 날 색 리터럴(`#…` · `rgb(` · `hsl(` · `hwb(` · `lab(` · `lch(` · `oklab(` · `oklch(` · `color(`) 0 · 단위 길이 리터럴(`px` · `rem` · `em` · `vh` · `vw` · `ch` · `ex` · `vmin` · `vmax` · `pt`) 0 · `var(--jt-ref-` 0 · TSX `style=` 0. 단위 없는 수(`0` · `1`)와 `%` · 키워드는 허용한다(규칙 「raw color/size literals」의 기계 판정 — D18 해석 열).
- Material 어휘 대응: ref = reference tokens(「hold concrete values」) · sys = system tokens(「decisions and roles」) · comp = component tokens. 웹의 Material은 컴포넌트 토큰에 `comp` 접두를 두지 않지만 우리 계약은 `--jt-comp-`다(〔86-4〕 · 〔R3 §4-2〕).
- 같은 origin 시트여야 탐침이 CSSOM을 읽는다 — `next start`는 `/_next/static/chunks/*.css`(같은 origin — 〔R3 §4-1〕 실측).

### D13 이미지 로더 · 폴백(C21 · C-12 · C-22)

- **`src/lib/image-loader.ts`**(정본 = gateway.test.ts:29–:30 머리 · G0-2 :627–:634 · G14 :2602–:2646 · bff-api.md:100)
  - `export default function imageLoader({ src, width, quality })` · `export function fallbackSrc(url)`.
  - `/`로 시작하고 `//`가 아닌 루트 상대 경로 → 그대로(저장소 자산 — 빌드 시 변형 · G14-3).
  - 절대 URL은 origin이 정확히 `https://cdn.joshuatech.dev`일 때만 → `https://cdn.joshuatech.dev/cdn-cgi/image/width=<w>,quality=<q ?? 75>,format=auto,onerror=redirect<pathname>`. 다른 호스트 · 접미 속임(`cdn.joshuatech.dev.evil.example`) · 스킴 상대 → 던진다(G14-4). 확장(C-22): cdn 원본에 `?` · `#`가 있으면 던진다 — 계약 bff-api.md:100에 「T091 보정」 한 문장으로 적는다(§4-2 · 〔A-11〕). G14 사례의 cdn 원본에는 `?` · `#`가 없다(실측 — :2602–:2646).
  - `fallbackSrc`: 정확히 `https://cdn.joshuatech.dev/cdn-cgi/image/` 접두 + 옵션 세그먼트 하나 + `/` + 경로일 때만 원본 `https://cdn.joshuatech.dev/<경로>` · 그 밖(cdn 원본 · 루트 상대 · 다른 호스트의 `/cdn-cgi/image/…`)은 `null`(G14-5).
  - 순수 함수: 전역 `fetch` 0 · `console.*` 0(invariants.ts:70–:96).
  - `'use client'`는 두지 않는다 — `loaderFile`로 쓴 TS 파일(지시문 없음 · `<Image>` 0)로 next build가 통과했다(〔R3 §4-5〕). 첫 `<Image>` 소비자(SP-2)에서 다시 확인한다.
- **`src/lib/image-fallback.ts`**(순수 처리기 — DOM 없이 시험): `handleImageError(target: { currentSrc: string; src: string; srcset: string }): boolean` — `fallbackSrc(target.currentSrc || target.src)`가 원본이고 지금 `src`와 다르면 `srcset = ''` · `src = 원본` · `true`, 아니면 바꾸지 않고 `false`(원본 오류에서 끝없는 재시도 0).
- **`src/design/components/CdnImage.tsx`**(`'use client'`): `next/image`를 감싸 `onError={(e) => handleImageError(e.currentTarget)}`만 더한다. 로더는 설정(`loaderFile`)이 고른다. 소비자 0(hello 이미지 0 — 존의 Image Transformations 설정 · `onerror=redirect` 동작(VD-T089-6 · T093)과 무관하게 T087이 초록). import는 `next/image` · `../../lib/image-fallback`뿐이다(bd-5 — `'use client'` 파일의 사전 · 생성 · JSON import 0).

### D14 TDD 조각 · 사례(web-builder opus 하나 · 순서대로 · 조각마다 시험 먼저 빨강 → 구현 → 초록)

- 공통
  - 시험은 값을 출력하지 않는다(실패 메시지는 id · 파일 · 키 · 규칙). 환경에 따른 건너뜀 0(run-all 판정이 `N passed (N)`). 새 픽스처는 mkdtemp를 우선한다.
  - 자식 프로세스는 `process.execPath`로 띄우고 env는 **허용 목록**으로 만든다(C-20 · 〔B-15〕 — D8 끝 줄의 목록 + 사례별 `JT_CONTENT_ROOT` · `NODE_ENV`).
  - `gen-content.test.ts`의 자식은 `spawnSync`에 `timeout: 60_000`(T090 선례 — packages/content/tests/mdx.test.ts:128) · stdin `ignore`를 준다 — 동기 호출이라 vitest 사례 timeout이 끼어들지 못하므로 자식 쪽에서 끊는다(〔VB-13〕). 끊기면 status가 `null`이라 exit 단언이 사유와 함께 실패한다. 사례 timeout은 사례마다 명시한다 = 60 s × 그 사례의 자식 실행 수 + 15 s(gc-3 · gc-4 · gc-7은 둘 · gc-1 · gc-11은 하위 입력 수). 사례별 소요를 기록한다(〔B-16〕 — 자식마다 packages/content(unified · Shiki)를 적재해 vitest 기본 5 s를 Windows 백신 · arm64에서 넘을 수 있다).
  - 시험은 Next · OpenNext · wrangler CLI를 띄우지 않는다(설정 파일은 동적 import · 원문 판독만).
- 각 조각의 판정 명령: `pnpm --filter @jt/web --fail-if-no-match exec vitest run --dir tests <파일 이름>`(조각 ②는 + `vitest run src/lib/gateway.test.ts -t "G0-2|G14"`). 디렉터리는 위치 인자(부분 문자열 필터 — 저장소가 `tests/`가 든 경로에 clone되면 다른 파일까지 걸릴 수 있다 · 추론)가 아니라 `--dir`로 준다. 조각 ① 첫 실행에서 `Test Files` 수가 `apps/web/tests/` 아래 시험 파일 수와 같은지 확인한다(gateway · bundle-budget이 끼면 그 꼴을 버리고 파일 목록을 직접 준다).

**① 설정 — `tests/config.test.ts`**(빨강 = 파일 부재 → 존재 단언 실패 · 동적 import 실패)

| id | 사례 | 단언 |
|---|---|---|
| wc-1 | 판독 · 최상위 키 | 줄 단위 `//` 주석만 걷고 `JSON.parse`(그 밖 꼴이면 실패 — 닫힌 쪽) · 최상위 키 집합 = {`$schema`, `name`, `main`, `compatibility_date`, `compatibility_flags`, `workers_dev`, `preview_urls`, `assets`, `cache`, `observability`, `vars`, `env`} **정확**(허용 목록 — 바인딩 · `routes` · `route` · `triggers` · `images` · `upload_source_maps` · `logs` 등 모르는 키는 전부 FAIL) |
| wc-2 | 기본 값 | name `joshuatech-web` · main `.open-next/worker.js` · compatibility_date `2026-08-04` · flags 정확히 [`nodejs_compat`, `global_fetch_strictly_public`] |
| wc-3 | assets | 키 집합 = {directory, binding, run_worker_first, html_handling} · `.open-next/assets` · `ASSETS` · run_worker_first 정확히 `["/api/*"]` · html_handling `none` |
| wc-4 | cache | 정확히 `{ "enabled": false }` |
| wc-5 | observability(DC-6) | 최상위 정확히 `{ enabled: true, head_sampling_rate: 1, redact_query_string: true }`(키 셋 정확 — `logs` · `traces` 0) |
| wc-6 | workers.dev · preview URL | 최상위 · `env.preview` 모두 `workers_dev: false` · `preview_urls: false` |
| wc-7 | prod vars | 키 집합 정확 {IDENTITY_M2M_URL, AUTHENTIK_ISSUER} · 값 정확 · 계약 꼴(bff-api.md:16 그대로 — `IDENTITY_M2M_URL` = https origin(경로 · 끝 `/` · 사용자 정보 · 질의 · 조각 없음) / `AUTHENTIK_ISSUER` = https · 경로가 `/`로 끝남 · 사용자 정보 · 질의 · 조각 없음 — 〔A-22〕) |
| wc-8 | env.preview | `env` 키 = {preview} · preview 키 집합 = {name, workers_dev, preview_urls, vars} 정확(`observability` · `assets` · `cache`는 상속 — preview에 키 0) · name `joshuatech-web-preview` · vars dev 값 · 두 env의 vars 값이 모두 다르다(상류 공유 0 — web.md:44) |
| nc-1 | images · 키 집합 | `import('../next.config.ts')` 기본 내보내기 키 = {images, serverExternalPackages, typescript, poweredByHeader} 정확 · images = `{ loader: 'custom', loaderFile: './src/lib/image-loader.ts' }` 정확(`unoptimized` 0) |
| nc-2 | jose 주석 | serverExternalPackages 정확히 `['jose']` · 원문에서 그 키 줄 바로 위 연속 주석 블록이 `지우지 않는다` · `https://opennext.js.org/cloudflare/howtos/workerd` · `OpenNext esbuild`를 담는다 |
| nc-3 | 기본 유지 | `cacheComponents` · `experimental` · `trailingSlash` · `output` · `basePath` · `i18n` · `eslint` 키 0 |
| nc-4 | typescript · 헤더 | `typescript` = `{ tsconfigPath: './tsconfig.build.json' }` 정확(`ignoreBuildErrors` 0) · `poweredByHeader === false` |
| oc-1 | 구성 값 | 기본 내보내기의 `dangerous.enableCacheInterception === true` · `await default.override.incrementalCache()` === static-assets 캐시 모듈의 기본 내보내기(같은 객체) · `tagCache` · `queue` · `cdnInvalidation` = `"dummy"` · `default.routePreloadingBehavior === "none"`(〔I-6〕 실현 가능) |
| oc-2 | import | 원문의 import 지정자 = 정확히 둘(`@opennextjs/cloudflare` · `…/overrides/incremental-cache/static-assets-incremental-cache`) — r2 · kv · d1 · do override 0 |
| ts-1 | tsconfig.json | D7의 키 · 값 정확(강제 · 제안 키 · `allowImportingTsExtensions` · `plugins` · include 6 · exclude) — Next가 고칠 키 0 |
| ts-2 | tsconfig.build.json | `extends` `./tsconfig.json` · exclude ⊇ {`node_modules`, `.open-next`, `tests`, `**/*.test.ts`, `**/*.test.tsx`, `**/*.test.mts`, `**/__tests__`} · compilerOptions 0 |
| pk-1 | build | `scripts.build` 정확히 `node scripts/gen-content.mts --mode production && next build` · 어떤 스크립트 이름이 `build`이면서 `opennextjs-cloudflare`를 담지 않는다 · `prebuild` · `postbuild` 0 |
| pk-2 | dev · start · typecheck · test | D7 문자열 정확 |
| pk-3 | 의존(**⓪ 산출 회귀 고정 사례** — 〔B-16〕) | dependencies 키 = {next, react, react-dom}(정확 판 꼴 `^\d+\.\d+\.\d+$`) · devDependencies 키 = D3 표 집합(vitest만 `^5.0.5` · `@jt/content`만 `workspace:*` · 나머지 정확 판) · 금지 이름 0(`jose` · `ulid` · `tailwindcss` · `@tailwindcss/*` · `eslint*` · `next-intl` · `@sentry/*` · `better-auth`) · `engines` 없음(루트가 정한다 — package.json:5–:8). ⓪이 먼저라 처음부터 초록이다 — 올바른 이유의 빨강은 wm-51(사본 매니페스트를 HEAD 꼴로)로 한 번 관찰해 기록한다 |

**② 이미지 — `src/lib/gateway.test.ts -t "G0-2|G14"`(기존 6 — 빨강 = `Cannot find module '/src/lib/image-loader'`) + `tests/image-fallback.test.ts`**

| id | 사례 | 단언 |
|---|---|---|
| il-1 | 처리기 — 변환 URL | `{currentSrc: <변환 URL>, src: <변환 URL>, srcset: 'a 1x'}` → `true` · src = 원본 · srcset = `''` |
| il-2 | 처리기 — 원본 오류 | src가 이미 원본(변환 URL 아님) → `false` · 객체 변경 0(끝없는 재시도 0) |
| il-3 | 처리기 — 다른 호스트 꼴 | `https://evil.example/cdn-cgi/image/width=1/x.png` → `false` · 변경 0 |
| il-4 | 감싸개 정적 | `CdnImage.tsx` 원문 첫 문장 `'use client'` · `next/image` import · `onError`가 `handleImageError`를 부른다 · `loader=` prop 0(설정이 고른다) |
| il-5 | 로더 확장(C-22) | `imageLoader({ src: CDN + '/a.png?v=1', width: 64 })` · `#x` → 던진다 / 같은 경로 질의 없음 → 변환(양성 짝) |

**③ i18n · `/` — `tests/i18n.test.ts` · `tests/root-route.test.ts`**(빨강 = JSON · 모듈 부재)

| id | 사례 | 단언 |
|---|---|---|
| dc-1 | 키 동치 | ko · en · ja 잎 키 경로 집합이 같다(양방향 — 다른 키는 경로만 출력) |
| dc-2 | 값 | 모든 잎 = 비지 않은 문자열 · 앞뒤 공백 0 |
| dc-3 | 자리표시 | 같은 키의 `{name}` 자리표시 집합이 세 언어에서 같다 |
| dc-4 | 로케일 | `LOCALES`가 `@jt/content` `LANGS`와 같다(순서 포함 — 시험의 값 import는 가드 밖) · `isLocale` 양성 셋 · 음성(`fr` · `KO` · `''`) |
| rt-1 | ROOT_CASES 7 | site.ts:158–:166의 일곱 헤더 값을 시험 자기 상수로 → `GET(new Request('http://127.0.0.1:3000/', …))` → status 302 · `location` 정확(`/ko` · `/en` · `/ja`) · `vary` `accept-language` · `cache-control` `no-store` · `set-cookie` 0 · 본문 0바이트 |
| rt-2 | 협상 표 | `negotiate`: `*` → ko · `en;q=0` → ko · **`EN-us` → en**(주 태그 · 대소문자 무관 — wm-18의 킬러 · 〔B-7〕 ①) · `ja;q=0.8, en;q=0.9` → en · `en-GB;q=0.5, ja;q=0.5` → en(동률 = 원래 순서) · `ja;q=abc` → ko(꼴 밖 버림) · `en;q=1.5` → ko · `''` · 공백만 · `null` → ko · `zh-Hant-TW` → ko · `ko-KR` → ko |
| rt-3 | 상한 | 앞 32항목이 모두 미지원이고 33번째가 `en`이면 → ko(33번째를 보지 않는다) · 긴 헤더(항목 1,000)도 결과 · 던짐 0 |
| rt-4 | 정적 | `app/route.ts` 원문: `export const dynamic = 'force-dynamic'` 정확 한 번 · `revalidate` · `generateStaticParams` · `next/headers` · `cookies(` · `NextResponse` 0 |

**④ 토큰 · 컴포넌트 · 페이지 · 모드 가드 — `tests/tokens.test.ts` · `tests/components.test.tsx` · `tests/page.test.tsx` · `tests/notes.test.ts`**(빨강 = CSS · 모듈 부재)

| id | 사례 | 단언 |
|---|---|---|
| tk-1 | primitive | 선언 전부 `--jt-ref-*` · `:root` 정확 셀렉터 안 · 값에 `var(` 0 · 수 ≥ 1 |
| tk-2 | semantic | 선언 전부 `--jt-sys-*` · 모든 `var(--X)` 대상 ∈ ref ∪ sys · sys → ref 사슬 ≥ 1 · `@media (prefers-color-scheme: dark)` 블록이 있고 그 안 `:root`의 선언은 `--jt-sys-*`뿐(ref 재선언 0) |
| tk-3 | component | 선언 전부 `--jt-comp-*` · `var()` 대상 ∈ sys ∪ comp(ref 0) · comp → sys 사슬 ≥ 1 |
| tk-4 | 금지 함수 | 토큰 · 컴포넌트 CSS 어디에도 `light-dark(` 0 |
| tk-5 | 컴포넌트 코드 | `src/design/components/**`: D12 금지 리터럴 0 · `var(--jt-ref-` 0 · TSX `style=` 0 / 양성 짝: 시험 안 임시 문자열에 `#fff` · `12px` · `var(--jt-ref-x)`를 심으면 판정 함수가 각각 잡는다 |
| tk-6 | 매달린 참조 0 | 세 파일 + 컴포넌트 CSS의 모든 `var(--jt-…)` 대상이 어딘가에 선언돼 있다 |
| cp-1 | Badge · Card | `renderToStaticMarkup` → 뿌리 태그 · `data-*` 통과 · 자식 그대로 |
| cp-2 | NoteCard 표식 | 2편 픽스처(props 주입) · 요청 lang ja → 뿌리마다 `data-note-slug` 하나 · `data-note-lang="ko"`(뿌리 그 요소) · 안에 `data-note-title` 1 · `<time` 하나(`date[tT]ime="2026-08-26"` — React 직렬화 대소문자 · 〔R3 §5〕) · `data-note-tag="claude-code"` 1 · 배지 1 / 요청 lang ko → 배지 0 |
| cp-3 | Nav(〔B-7〕 ② · 〔A-8〕) | `vi.mock('next/link')`로 받은 props를 표식 속성(예: `data-test-link` · `data-prefetch={String(prefetch)}`)으로 그리는 대역 컴포넌트를 넣고 Nav(lang ja)를 렌더 → 표식 **정확히 3**(Link 경유 — `<a>` 직접이면 0) · 셋 모두 `data-prefetch="false"` · href 집합 = {`/ko`, `/en`, `/ja`} · `aria-current="page"` 정확히 1(`/ja`) · `href="/"` 0 |
| cp-4 | Layout | header · main · footer 자리에 자식이 들어간다 |
| pg-1 | /ja(〔B-7〕 ③) | `notes.ts`를 `vi.mock`(ko 2편) → `renderToStaticMarkup(await Page({ params: Promise.resolve({ lang: 'ja' }) }))`(비동기 페이지는 요소가 아니라 호출로 — 〔R3 §5〕) → **페이지 전체 마크업**에서 slug별 `data-note-slug="<slug>"` 정확히 1 · 그 요소 안에 `data-note-title` · `time[datetime=<pubDate>]` · `data-note-tag="claude-code"` · `data-translation-missing` 각 정확히 1 · 그 요소의 `data-note-lang="ko"` |
| pg-2 | /ko · /en | ko → 배지 0 · en → 배지 2(번역 0편) |
| pg-3 | 레이아웃 html | `await Layout({ children, params: Promise.resolve({ lang: 'ja' }) })` → `<html lang="ja" data-jt-app="web">` |
| pg-4 | 정적 매개변수 | layout · page 둘 다 `generateStaticParams()` = `[{lang:'ko'},{lang:'en'},{lang:'ja'}]` · `dynamicParams === false` |
| pg-5 | 잘못된 lang | `Page({ params: Promise.resolve({ lang: 'fr' }) })` → `notFound` 던짐(digest `NEXT_HTTP_ERROR_FALLBACK;404` 꼴 — VD-T091-15 · 〔I-6〕) |
| pg-6 | 메타데이터 · 아이콘 | `generateMetadata` → title · description = 사전 값 · `icons.icon` = `/icon.svg` · `public/icon.svg` 실재 · 그 원문에 `<script` · `on…=` 이벤트 속성 · `href=`(외부 참조) 0(같은 origin에서 직접 열려도 스크립트 0) |
| pg-7 | 쿠키 · 저장소 0(표시 코드 — 〔VB-2〕 · 〔VA2-4〕 · 〔VB2-4〕) | 여집합 꼴 「`app/**` · `src/**` − {`app/api/**`, `src/lib/**`}」 ∪ {`src/lib/image-loader.ts`, `src/lib/image-fallback.ts`}의 소스 파일(확장자 = D9 ① 집합) 원문에 `document.cookie` · `cookies(` · `localStorage` 0 · 스캔한 파일 수 ≥ 10(T091 뒤 16)이고 `app/[lang]/page.tsx` · `src/design/components/Nav.tsx` · `src/lib/image-fallback.ts`(표시 lib 되넣기 확인)를 포함(범위 축소 방지) / 양성 짝: 시험 안 임시 문자열의 `document.cookie`를 판정 함수가 잡는다. BFF · 게이트웨이 자리(`app/api/**` · 표시 lib 둘을 뺀 `src/lib/**`)는 범위 밖이다(T092 — D11) |
| nt-1 | 모드 가드 표(〔B-4〕) | `assertArtifactMode`: (`{owner:'content-gen', mode:'production'}`, `'production'`) → 통과 · (`mode: 'development'`, `'production'`) → 던짐 · (`undefined` · `{}` · `{owner:'x', mode:'production'}` · 키 셋, `'production'`) → 던짐 · (`mode: 'development'`, `'development'` · `'test'` · `undefined`) → 통과 |
| nt-2 | 값 0 | 던진 Error의 message가 입력 값을 싣지 않는다(바늘 문자열을 `mode` · `owner`에 넣고 message에 바늘 0) |
| nt-3 | 연결(정적) | `src/content/notes.ts` 원문이 `../generated/content/_content-gen.json`을 import하고, `getStudyNotes` 본문의 첫 호출이 `assertArtifactMode(`이며, `process.env.NODE_ENV`는 그 호출 인자로만 나온다 |

**⑤ 생성 · 경계 · 형 검사 — `tests/gen-content.test.ts` · `tests/boundary.test.ts` + `typecheck`**(빨강 = 스크립트 부재 → 자식 exit 1 ≠ 기대 · exports 꼴 단언 실패 · (5.9.3에서 관찰되면) TS2345)

| id | 사례 | 단언 |
|---|---|---|
| gc-1 | 인자 | 인자 없음 · `--mode staging` · `--mode production --mode development` · `--bogus` · `--out` 두 번 · `--out`이 마지막(값 없음) · `--out ''` · `--mode production --out --bogus`(값이 `--`로 시작 — 〔VB2-3〕 ①) → 각각 exit 2 · stdout 0 · stderr 정확 한 줄 `content-gen: error usage` · `--out` 디렉터리 생성 0(〔VB-10〕 ②) · 자식 cwd(`<tmp>`)에 `--bogus` 항목 0(〔VB2-3〕 ①) |
| gc-2 | production · 실제 노트(〔B-6〕 · 〔B-7〕 ④) | 자식 env = 허용 목록(`JT_CONTENT_ROOT` 없음) · `--out <tmp>/out` → exit 0 · stderr `''` · stdout이 정확히 한 줄 `^content-gen mode=production files=9 items=(\d+)$`이고 그 수 = **같은 시험 프로세스에서 독립 계산한 항목 합**(`getCollection` — `COLLECTIONS` × `LANGS` · `includeDrafts: false` · `root`를 명시 = 시험 파일 위치에서 계산한 `<repo>/content` — 로더 기본 root와 같은 자리(loader.ts:364)이고, 부모 셸에 남은 `JT_CONTENT_ROOT`가 독립 계산만 바꿔 거짓 빨강이 되는 것을 막는다 · 〔VB-3〕) · 파일 이름 10 정확(산출 9 + `_content-gen.json`) · 표식 = 파싱 값 {owner: `content-gen`, mode: `production`}(키 둘) · 바이트 = `JSON.stringify(v, null, 2)` + `\n`(D8 쓰기 꼴 — 〔VB2-3〕 ②) · 9 파일 각각의 항목 배열 = 독립 계산 결과에서 `html` · `headings` · `data.sources`를 뺀 꼴과 **깊은 같음**(항목 키 정확 {collection, slug, lang, translations, readingTime, data} · 각 `data` = 로더 frontmatter − `sources`) · study.* slug 집합 ⊇ {`001-claude-setup`, `002-smoke`}(정확 수 고정 0 — 노트 공개만으로 깨지지 않게) |
| gc-3 | draft · 명시 플래그 · 표식 모드 | draft 픽스처 root(`JT_CONTENT_ROOT` — 공개 1 · draft 1 — 픽스처라 정확 수) · 자식 env `NODE_ENV=development` → production 산출 = 공개 1편 · `draft: true` 0 · 표식 mode `production`(NODE_ENV 무시 — N-1) / development → 2편 · 표식 mode `development` |
| gc-4 | 결정성 · 멱등 | 같은 입력 두 번(두 번째는 표식으로 소유 확인) → 10 파일 바이트 같음 · LF · 끝 줄바꿈 하나 · 두 번째 실행 뒤 디렉터리 내용 = 첫 실행과 같음(infra.md 멱등) · 두 번째 실행(지우기 경로)의 자식 stderr `''`(DEP0147 같은 경고 부류를 잡는다 — 〔VB2-2〕) |
| gc-5 | 검증 오류 | pubDate 누락 픽스처 + 미리 둔 `--out`(산출 이름의 낡은 파일 `study.ko.json` 하나 — 바늘 바이트) → exit 1 · stderr = issue 줄(바늘 값 0 — 픽스처 title에 바늘) · `--out` 없음 · stdout 0 |
| gc-6 | 그 밖 오류(〔A-2〕) | `--out <tmp>/<파일>/sub`(파일 아래 경로) → exit 1 · stderr 정확히 `^content-gen: error Error$`(code 덧붙임 0 — 두 OS 같은 줄) · 절대 경로 · 임시 디렉터리 이름 0 / `JT_CONTENT_ROOT=''` → 정확히 `content-gen: error TypeError` |
| gc-7 | K-11 · 허용 목록 | 코드 펜스 픽스처 root · 부모 env에 `NO_COLOR=1` · `FORCE_COLOR=1`을 둔 채 허용 목록 도우미로 띄움 → exit 0 · stderr `''` · 산출 html 0(펜스가 있어도 목록에 html 없음) / 대조: 두 env를 자식에 명시로 넘기면 stderr ≠ `''`(경고 재현 — 공허 방지 · 기록 사례) |
| gc-8 | 기본 root · cwd | 자식 cwd = `<tmp>` · `JT_CONTENT_ROOT` 없음 → study slug 집합 ⊇ {`001-claude-setup`, `002-smoke`}(VD-T086-5 기제 — 로더 기본 root는 cwd 무관) |
| gc-9 | 잔여 0 | gc-5 · gc-6 · gc-11 뒤 `--out`의 부모에 `.*.tmp-*` 0 |
| gc-10 | 정적 | 원문: `includeDrafts: mode === 'development'` 꼴 · `NODE_ENV` 0 · `getCollection(` 호출에 `root:` 0 · `console.` 0(`process.stdout.write` · `process.stderr.write`만) · `process.exit(` 0(끝내기 = `process.exitCode` + 자연 종료 — D8 · 〔VF-1〕) · `from '@/` 0 · **재귀 삭제 0**(정규식 `\brm(Sync)?\s*\(` · `promises\.rm\b`에 맞는 곳 0 — 단어 경계 꼴이라 `platform(` · `transform(` · `rmdirSync(`에는 걸리지 않는다 · 〔VB-9〕 · 지우기는 `unlinkSync` · 옵션 없는 `rmdirSync`만 · 〔B-1〕) · **`rmdir(Sync)?` 호출의 인자는 하나**(정규식 `\brmdir(Sync)?\s*\([^)]*,`에 맞는 곳 0 — Node 24는 `rmdirSync(…, { recursive: true })`를 아직 재귀로 지운다(DEP0147 경고만) · 인자 안의 쉼표(`join(a, b)` 등)도 걸리므로 경로는 변수로 넘긴다 · 〔VB2-2〕 · 〔VP2-3〕) · 표식 이름 상수 `_content-gen.json` 한 곳 |
| gc-11 | 소유 판정(〔B-1〕 ④) | (a) `--out` 디렉터리에 남의 파일 `notes.txt`(바늘 바이트) → exit 2 · stdout 0 · stderr 정확히 `content-gen: error usage` · 그 파일 바이트 그대로 · 부모에 임시 0 (b) 표식 꼴이 틀린 디렉터리(`{"owner":"x"}`) → (a)와 같음 (b') 표식이 JSON이 아님(`{` 한 글자 · 앞에 BOM이 붙은 바른 표식 — BOM은 시험 소스에서 `String.fromCharCode(0xfeff)`로 만든다) → (a)와 같음(〔VB-10〕 ①) (c) `--out`이 디렉터리 링크(Windows junction · POSIX symlink — 대상 안은 표식 + 산출 이름만) → exit 2 · 링크 대상 내용 그대로 (d) `--out`이 일반 파일 → exit 2 · 바이트 그대로 / 양성 짝: (e) 표식만 있는 디렉터리 → exit 0 · 10 파일로 교체 · 자식 stderr `''` (e') 표식의 공백 · 키 순서만 다름(`{ "mode": "production", "owner": "content-gen" }`) → exit 0 · 자식 stderr `''`(파싱한 값 비교 — 〔VB-10〕 ① · stderr — 〔VB2-2〕) (f) 빈 디렉터리(mkdtemp) → exit 0 |
| gc-12 | 자식 env 도우미(〔VB-7〕 — 순수 · 자식 0) | 부모 env 객체 = {`PATH`, `SystemRoot`, `TEMP`, `NODE_OPTIONS`, `NODE_PATH`, `FORCE_COLOR`, `NO_COLOR`, `JT_CONTENT_ROOT`, 무작위 바늘 이름 `JT_NEEDLE_<무작위>`} · 사례 키 {`NODE_ENV`: `development`} → 결과 키 ⊆ 허용 목록 ∪ 사례 키 · `NODE_OPTIONS` · `NODE_PATH` · `FORCE_COLOR` · `NO_COLOR` · 부모의 `JT_CONTENT_ROOT` · 바늘 0 · 부모에 있던 허용 이름(`PATH` · `SystemRoot` · `TEMP`)은 값 그대로 / 사례 키로 `JT_CONTENT_ROOT`를 주면 그 값만 실린다(양성 짝) |
| bd-1 | 가드 말뭉치 | 시험 안 임시 파일에 D9 금지 꼴 각각(문자열 속 `//` 뒤 같은 줄 import — 〔B-12〕 · 정규식 리터럴 `/\/*$/` · `/^\/\//` 뒤 같은 줄 · 다음 줄 import와 중첩 템플릿 뒤 import — 〔VB-4〕 포함) → 하나씩 걸린다 · 끝 상태가 코드가 아닌 파일(닫히지 않은 블록 주석) → 위반 · 허용 꼴 → 0(양성 대조 — JSX 사례(`.tsx` — 닫는 태그가 하나뿐인 컴포넌트 · JSX 텍스트의 `'` · 닫는 태그 뒤 같은 줄 JSX 주석 속 언급) 포함 · 〔VB2-1〕 · 〔VF-2〕) |
| bd-2 | 실제 트리(〔B-12〕) | 스캔 집합 = apps/web 소스 확장자 전체 − {`scripts/**`, `tests/**`, `node_modules`, `.next`, `.open-next`} · 파일 수 ≥ 12이고 `next.config.ts` · `open-next.config.ts` · `app/route.ts` · `app/[lang]/layout.tsx` · `app/[lang]/page.tsx` · `src/content/notes.ts` · `src/content/artifact-mode.ts`를 포함(공허 방지 · 범위 축소 방지) · 제외 자리의 파일 0 · 위반 0 |
| bd-3 | `'use server'` 0 | 실제 트리에 지시문 0 / 양성 짝(임시 파일) |
| bd-4 | 조건부 exports | `packages/content/package.json` `exports["."]` 키 순서 정확 [`react-server`, `browser`, `worker`, `workerd`, `edge-light`, `default`] · 앞 다섯 = `./src/node-only.js` · `default` = `./src/index.ts` · `import('<repo>/packages/content/src/node-only.js')` → 고정 문구로 reject · 같은 시험 프로세스에서 `@jt/content` 값 import는 `default`(vitest node — `LANGS` 셋) |
| bd-5 | `'use client'` import(〔A-19〕 = 〔B-14〕 · 〔VB-8〕) | 실제 트리에서 첫 문장이 `'use client'` · `"use client"`인 파일 ≥ 1(`CdnImage.tsx` — 공허 방지)이고 그 파일들의 `src/content/**` · `src/i18n/dictionary.ts` · `src/generated/**` · `*.json` import 0 / 양성 짝: 임시 파일(`'use client'` + `import ko from '../i18n/ko.json'`과 같은 꼴의 `"use client"` 파일)은 둘 다 걸린다 · 지시문 없는 임시 파일의 같은 import는 걸리지 않는다 |
| ty-1 | 형 검사(명령) | TE env로 `pnpm --filter @jt/web --fail-if-no-match run typecheck` exit 0. 첫 빨강이 `packages/content/src/mdx.ts(481,…): error TS2345`이면 형 표기만 고친다(C-3 ②) → content 398 그대로. 5.9.3에서 그 오류가 없으면 고치지 않고 「관찰 0」을 기록한다(〔A-18〕) |

- 조각 ⑤에서 `packages/content`를 바꾼 뒤 `pnpm --filter @jt/content --fail-if-no-match test` → `398 passed (398)` 다시 확인 · `git diff -- pnpm-lock.yaml` 0.

**⑥ 통합(명령)**
- 빌더(Windows · TE env): 합격선 4–6 · VD-T091-1 · 2 · 3 · 18(`next build` 몫). VD-T091-15는 조각 ④ 몫이다(〔VA-10〕).
- 컨트롤러: 합격선 7 · 11(CP-0–CP-6 — VD-T091-19 포함) · VD-T091-4(탐침 · 요청 기록기) · 빌더 결과 재관찰(T060 꼴).

### D15 공허 · 변이 검사(참조 구현 없이)

**공허**
- 조각마다 새 시험이 구현 전에 올바른 이유로 빨강인지 관찰하고 기록한다(§1-2). pk-3은 wm-51로, gc-12는 wm-60으로 빨강을 한 번 본다(〔B-16〕 · 〔VB-7〕).
- 부재 단언은 양성 짝과 둔다: gc-2 · gc-4(두 번째 실행) · gc-11 (e) · (e') stderr `''` ↔ gc-5 · gc-7 대조(stderr가 실제로 찍히는 경로) · gc-11 (e) · (e') · (f) ↔ (a)–(d) · gc-12 허용 이름 보존 · 사례 키 · bd-2 · pg-7 스캔 수 하한 · 필수 파일 · pg-7 심은 `document.cookie` · tk-5 심은 리터럴 · bd-1 · bd-3 · bd-5 양성 · il-5 질의 없는 양성 · nt-1 통과 짝.
- h-9는 하한이 없다. 실제 사이트는 Nav `prefetch={false}`라 n = 0이 예상이므로, 가드가 공허하지 않음은 탐침 사본(Nav 기본 Link — CP-4)의 n ≥ 1로 보고, 헤더 값 · 반복은 요청 기록기(CP-4 0)로 본다(VD-T091-4 = VD-T087-3 · 〔VB-5〕 — 어긋나면 U-8).

**변이**
- 사본 `.superpowers/t091/evidence/mutants/<id>/{apps/web,content/study}`(+ 필요하면 `packages/content` — t090:941 꼴)에서 돈다. `content/study`를 함께 두는 까닭: gc-2의 독립 계산 root(시험 파일 기준 `<repo>/content` — gc-2 문면)가 사본에서는 `mutants/<id>/content/`를 가리킨다(〔VA2-1〕). `node_modules`는 junction으로 잇고 끝나면 junction을 먼저 걷는다(t086 정정 노트 30 · t090 D13 꼴). 저장소 작업 트리에서 돌리지 않는다(T090 과정 편차 — build-notes.md T090 「과정 편차」).
- 변이 전 무변이 사본에서 해당 시험 파일 초록 1회를 확인한다(기준선 — 실패면 그 사본의 변이 결과를 쓰지 않는다 · 사본 구성 잘못을 잡는다 — 〔VA2-1〕).
- 변이마다 해당 시험 파일을 돌려 FAIL ≥ 1을 확인한다. 살아남으면 사례를 시험 먼저 더하거나 동등을 기록한다.

| wm | 변이 | 잡을 사례(기대) |
|---|---|---|
| 1 | `run_worker_first`에 `/ko` 추가 | wc-3 |
| 2 | `html_handling` 삭제 | wc-3(+ OpenNext 빌드가 던진다 — VD-T091-5) |
| 3 | `cache.enabled: true` · `cache` 블록 삭제 | wc-4 · wc-1 |
| 4 | `head_sampling_rate: 0.5` · `redact_query_string` 삭제 | wc-5 |
| 5 | `env.preview.vars`에서 `AUTHENTIK_ISSUER` 삭제(상속 오해) | wc-8 |
| 6 | `env.preview.workers_dev: true` | wc-6 |
| 7 | `kv_namespaces` · `routes` 추가 | wc-1 |
| 8 | preview vars를 prod 값으로 | wc-8 |
| 9 | `images.unoptimized: true` 추가 | nc-1 |
| 10 | jose 주석 블록 삭제 · 한 줄 띄움 | nc-2 |
| 11 | `cacheComponents: true` | nc-3 |
| 12 | `trailingSlash: true` | nc-3(+ h-1 TS-07) |
| 13 | `enableCacheInterception: false` | oc-1 |
| 14 | `tagCache` override 추가 | oc-1 · oc-2 |
| 15 | `build` = `next build`(생성 빠짐) | pk-1 |
| 16 | `build` = `opennextjs-cloudflare build`(재귀) | pk-1 |
| 17 | 협상이 q를 무시(순서만) | rt-1 r7 · rt-2 |
| 18 | 주 태그 대신 정확 태그 비교 | **rt-2**(`EN-us` → en — rt-1 r2 · r3은 헤더가 맨 주 태그를 따로 실어 변이도 같은 답을 낸다 · 〔B-7〕 ① 탐침) |
| 19 | status 307 | rt-1(+ h-4) |
| 20 | `q=0`을 받아들임 | rt-2 |
| 21 | 32항목 상한 없음 | rt-3 |
| 22 | `/` 응답에 `Set-Cookie` 추가 | rt-1(+ h-3 · h-4) |
| 23 | `cache-control` 삭제 | rt-1 |
| 24 | ja 사전 키 하나 삭제 | dc-1 |
| 25 | sys가 `light-dark()`로 ref 참조 | tk-4 |
| 26 | comp가 ref 직접 참조 | tk-3 |
| 27 | dark 블록에서 ref 재선언 | tk-2(+ h-6 ref 불변) |
| 28 | 컴포넌트 CSS에 `#fff` · `12px` | tk-5 |
| 29 | NoteCard가 태그를 두 번 그림 | cp-2 · pg-1(+ h-2) |
| 30 | 배지를 lang 같을 때도 그림 | cp-2 · pg-2(+ h-5) |
| 31 | `data-note-lang`을 `<li>`에 둠 | cp-2 · pg-1(+ h-5) |
| 32 | `data-note-slug`를 `<li>`와 `<article>` 둘 다 | **pg-1**(페이지 전체 slug별 정확히 1 — cp-2는 NoteCard만 렌더해 page.tsx `<li>`를 못 본다 · 〔B-7〕 ③) |
| 33 | Nav가 `next/link` 대신 `<a>`(import는 남김) | **cp-3**(대역 표식 정확히 3 → 0 — 원문 import 단언으로는 못 잡는다 · 〔B-7〕 ②) |
| 34 | `dynamicParams` 삭제 | pg-4 |
| 35 | 이미지 quality 기본 80 | G14-1 · G0-2 |
| 36 | 다른 호스트 허용(접미 일치) | G14-4 |
| 37 | 폴백 처리기가 원본에서도 다시 바꿈 | il-2 |
| 38 | 생성이 `includeDrafts` 생략(NODE_ENV 기댐) | gc-3(NODE_ENV=development) |
| 39 | 생성이 `root`를 직접 넘김(env 무시) | gc-3 · gc-5 |
| 40 | 검증 오류 때 출력 디렉터리 남김 | gc-5 |
| 41 | 그 밖 오류에 `error.message` 출력 | gc-6(줄 정확) |
| 42 | 산출에 html 포함 | gc-2 |
| 43 | 산출에 시각 필드 추가(`data` 안 · 밖) | **gc-2**(항목 키 정확 + `data` 깊은 같음 — gc-4는 같은 날 두 번 실행에서 바이트가 같아 못 잡을 수 있다 · 〔B-7〕 ④) |
| 44 | 가드가 `import { type X }` 허용 | bd-1 |
| 45 | 가드가 `export * from` · 동적 `import()` · 하위 경로 놓침 | bd-1 |
| 46 | exports에서 `browser` 조건 삭제 | bd-4(+ VD-T091-14 클라이언트 컴포넌트 경로 — 〔R3 §2-2〕 v3) |
| 47 | `default`를 맨 앞으로 | bd-4 |
| 48 | 페이지에 `'use server'` 함수 | bd-3 |
| 49 | 생성기가 소유 판정 없이 대상 디렉터리를 비움(남의 파일 포함 — 〔B-1〕) | gc-11 (a) |
| 50 | `notes.ts`가 `assertArtifactMode`를 부르지 않음 · 가드가 mode를 보지 않음(〔B-4〕) | nt-3 · nt-1 |
| 51 | 사본 `apps/web/package.json`의 의존을 HEAD 꼴로(⓪ 전 — 〔B-16〕) | pk-3 |
| 52 | Nav Link의 `prefetch={false}` 삭제(〔A-8〕) | cp-3 |
| 53 | 그 밖 오류 줄에 ` <code>` 덧붙임(〔A-2〕) | gc-6 |
| 54 | 원천 가드 범위를 `app/**` · `src/**`로 좁힘(〔B-12〕) | bd-2 |
| 55 | 주석 제거가 문자열을 모름(문자열 속 `//` 뒤를 주석으로 — 〔B-12〕) | bd-1 |
| 56 | `'use client'` 파일의 사전 · JSON import 허용(〔A-19〕) | bd-5 |
| 57 | 소유 판정이 `lstat` 대신 `stat`(링크를 따라감 — 〔B-1〕 ②) | gc-11 (c) |
| 58 | 표식 mode를 늘 `production`으로 씀(〔B-4〕) | gc-3 |
| 59 | 주석 제거기가 정규식 리터럴을 모름(정규식 속 `/*`를 블록 주석 시작으로 읽음 — 〔VB-4〕) | bd-1(정규식 리터럴 사례) |
| 60 | 자식 env 도우미를 거부 목록 꼴로(`NO_COLOR` · `FORCE_COLOR`만 지움 — 〔VB-7〕) | gc-12(바늘 · `NODE_PATH`) |
| 61 | 소유 판정이 표식 내용을 보지 않음(이름만 — 〔VB-14〕) | gc-11 (b) · (b') |
| 62 | 소유 확인 뒤 대상을 재귀 `rmSync`로 지움(〔VB-14〕) | gc-10(정적 판정) |
| 63 | `'use client'` 판정이 작은따옴표 꼴만 봄(〔VB-8〕) | bd-5(`"use client"` 양성) |
| 64 | `--out`을 여러 번 받아 마지막 값을 씀(〔VB-10〕 ②) | gc-1 |
| 65 | 주석 제거기에 줄 끝 규칙이 없음(문자열 · 정규식 상태가 줄을 넘는다 — 〔VB2-1〕 ①) | bd-1(JSX 텍스트 `'` 사례 — 〔VF-2〕) |
| 66 | 소유 확인 뒤 대상을 `rmdirSync(T, { recursive: true })`로 지움(〔VB2-2〕) | gc-10(인자 하나 판정) · gc-4(두 번째 실행 stderr — DEP0147 경고 · D8 끝내기가 자연 종료일 때 — 〔VF-1〕) |
| 67 | `--out` 값의 `--` 시작 검사를 뺌(〔VB2-3〕 ①) | gc-1(`--mode production --out --bogus`) |
| 68 | 주석 제거기에 JSX 닫는 태그 규칙이 없음(`</`의 `/`를 정규식 시작으로 읽음 — 〔VB2-1〕 ② · 〔VF-2〕) | bd-1(닫는 태그 뒤 같은 줄 JSX 주석 속 언급 사례) |

- 동등 후보(기록): wm-2의 OpenNext 빌드 실패는 vitest가 아니라 VD-T091-5(CP-2)에서 드러난다. wm-62는 행동 사례로는 잡히지 않는다 — 소유가 확인된 디렉터리에는 표식 · 산출 이름 파일만 있어 재귀 삭제와 이름별 삭제의 끝 상태가 같다(정적 판정 gc-10만 죽인다 · 〔VB-14〕). wm-66(`rmdirSync(T, { recursive: true })`)도 끝 상태는 같다 — gc-10의 인자 판정과 gc-4 두 번째 실행의 stderr `''`(DEP0147 경고)가 잡는다(〔VB2-2〕 · 〔VP2-3〕). wm-66 기록에는 gc-10과 별도로 gc-4도 FAIL했는지 적는다 — gc-4 쪽은 D8 끝내기(자연 종료)가 지켜질 때만 경고를 본다(〔VF-1〕).

### D16 CI · run-all(T093과의 경계)

- **CI는 T093 소유를 유지한다**(t086 §0-5 :134 · t090 D14).
  - T091 push 뒤 ci.yml lint · test · events-test 세 job이 새 lock으로 frozen 설치(arm64)를 돈다(ci.yml:329 · :373 · :622). lint는 자리 표시(:331–:332), test는 Python 계약 시험 · 템플릿 하네스(설치 예산 10분 — :339 머리 주석), events-test는 vitest(job 상한 10분 — :610)다(〔A-24〕 ②). 설치량이 job마다 는다(arm64 추정 +628 MiB — 〔R2 C-11〕 · Linux x64 컨테이너 실측 node_modules 808 MiB · store 802 MiB — job당 디스크 약 1.6 GiB 증가 · 〔I-2〕). `--filter` 범위 설치는 events-test 방어 경로와 함께 T093이 본다.
  - push 뒤 확인(사용자 확인): 세 job의 frozen 설치 성공 · events-test `Tests  267 passed (267)` · GitGuardian · **test job 설치 스텝 소요(예산 10분 대비) · events-test job 전체 소요(상한 10분 대비) · 디스크 관찰 한 줄**(〔I-2〕). events-test가 상한에 가까우면(8분 넘음) T093 전에 컨트롤러가 여쭌다.
- **run-all 슬롯**(C-18) — `1b2a7. content` 다음 `1b2a8. web-scaffold`(§4-2 원문)
  1. `apps/web/node_modules/next`가 없으면 `SKIP web-scaffold -- allowed (apps/web T091 dependencies not installed)`.
  2. pnpm이 PATH에 없으면 `FAIL web-scaffold -- pnpm not found on PATH`(run-all은 계속).
  3. 그 밖에는 `pnpm --filter @jt/web --fail-if-no-match exec vitest run --dir tests`가 exit 0이고 ANSI를 지운 출력에 `(?m)^\s*Tests\s+(\d+) passed \(\1\)\s*$`가 있을 때만 PASS.
  - 범위: `tests/`만(gateway.test.ts는 T092까지 · bundle-budget.test.mjs는 T093까지 빨강). T092가 gateway를, T093이 전체 `test`로 넓힌다(§5-2).
  - 생성 · 형 검사 · 빌드는 run-all에 넣지 않는다(무겁고 산출물을 쓴다 — T093 CI 몫).
- 손 확인 세 상태(합격선 9): 설치됨 → PASS · pnpm 없음 → FAIL 줄 · next 없는 사본 → SKIP.

### D17 빌더 · 리뷰 · 커밋 · tick

**조각**

| 조각 | 담당 | 파일 | 확인 |
|---|---|---|---|
| ⓪ 기반 | 컨트롤러(커밋 ① 직후 — DC-5) | `apps/web/package.json`(의존) · lock | D3 ⓪-0–⓪-9 |
| 계약 선적용 | 컨트롤러(커밋 ③ 뒤 · 조각 ① 전 — web.md:10 「amend it before changing behavior」 · 〔VA-4〕) | §4-2의 bff-api.md :3 · :97 · :100 · :127 · web.md :14 · :43 문장을 작업 트리에만 적는다(커밋은 ④ · 날짜는 bff-api.md 문장에만 — web.md 영어는 기존 꼴 「(T091)」 · 날짜 없음 · 〔VA2-2〕) | 이 단계 전후 `git status --short` 차이 = 그 두 파일(⓪-9의 build-notes 등 앞 단계의 변경은 차이에 들지 않는다 — 〔VA2-2〕) · 빌더 지시문이 보정된 판을 받는다 |
| ①–⑤ 구현 | **web-builder(opus) 하나**(영역 — web-builder.md:18 · web.md `paths` `apps/web/**` · `packages/content/**`) | D1 빌더 몫 | D14 표 · 조각마다 빨강 → 초록 |
| ⑥ 통합 | 빌더(Windows — 합격선 4–6 · VD-T091-1 · 2 · 3 · 18 `next build` 몫 · VD-T091-15는 ④ — 〔VA-10〕) + 컨트롤러(Linux 컨테이너 · Windows 시도 · 탐침 · 요청 기록기 — 합격선 7 · 11 · VD-T091-4 · CP · 재관찰) | — | 합격선 4–7 · 11 · §3 |
| ⑦ 변이 | 같은 빌더(사본) | `.superpowers/t091/evidence/mutants/` | D15 |
| ⑧ 문서 · 미러 · 슬롯 | 컨트롤러 | §4-1(계약 · 규칙은 선적용분을 확인하고 bff-api.md의 `<날짜>`를 커밋 날짜로 맞춘다 — web.md 영어에는 날짜가 없다 · 〔VA2-2〕 · data-model.md · web_kr · AGENTS · run-all) | 합격선 9 |

**빌더 지시문 절**(전체 파일 0 — specs.md)
- tasks.md:246(T091 줄) · spec AC1 · AC2 · AC5(:123 · :124 · :127) · FR-023 · FR-027 · FR-029 · FR-030 · FR-031(:263 · :270 · :272–:274) · Edge :210 · :212 · :221
- 계약 bff-api.md :3 · :9–:17 · :94–:100 · :127–:136 · web.md 전체 — 둘 다 **「계약 선적용」을 마친 작업 트리 판**(§4-2의 「T091 보정」 문장이 든다 — 〔VA-4〕) · content.md(소비만) · e2e.md 「The `site` project」(실행만)
- t086 :999(T091 인계) · :186–:196(h 표) · t090 :1248–:1264(T091 인계)
- 이 설계 §0-3(C) · §1-1 합격선 3–6(서버 수명 절차 포함) · §2 · §3의 빌더 몫 VD(1 · 2 · 3 · 15 · 18)
- **넣지 않는 것**: `.superpowers/t086/evidence/` · `.superpowers/t090/evidence/` · `.superpowers/t091/evidence/r3/probe-src/`(측정 전용) · 비판 B 탐침 원천 · R1 · R2 · R3 · 비판 원문 전체 · §3 CP(컨트롤러 몫)
- 빌더 규칙
  - 커밋 0 · 설치 0 · 의존 변경 0(package.json은 `scripts` 키만 · packages/content는 `exports` 키(+ 조건부 `mdx.ts` 형 표기)만) · 루트 파일 0 · 공개 호스트 · 인증 명령 0(배포 · `wrangler login` · `--remote` · 비밀 0) · 컨트롤러가 파일 이름으로 스테이징한다.
  - **모든 Next CLI 실행(`pnpm build` · `typecheck` 안의 `next typegen` · `next start`)에 TE env 다섯을 둔다**(C-23 — 실행 기록 머리에 이름만 남긴다).
  - **OpenNext · wrangler는 실행하지 않는다**(컨트롤러 몫 — C-17 · 〔B-9〕). 작업 트리에 `.open-next/`가 생기면 안 된다.
  - 합격선 6은 서버 수명 절차대로 한다(포트 거부 확인 → 자식 PID → 준비 대기 → `site` → 끝냄 → 포트 거부 재확인 · 결과 줄).
  - 정규식 · 역슬래시가 든 파일은 Edit/Write로만 쓰고, 쓴 뒤 하네스 실행으로 확인한다(CLAUDE.md Known Issues). 편집 도구가 역슬래시-u 유니코드 이스케이프를 실제 글자로 바꾼 일이 있다 — 시험 소스에 U+ 범위가 필요하면 `String.fromCharCode`로 만든다.
  - **새 표시 코드(페이지 · 컴포넌트 · 표시 도우미)는 `src/lib/` 밖에 둔다**(이미지 lib 둘 — `image-loader.ts` · `image-fallback.ts` — 예외). `src/lib/**`의 그 밖 파일은 BFF · 게이트웨이 자리라 pg-7(쿠키 · 저장소 0) 범위 밖이다(〔VA2-4〕 · 〔VB2-4〕).

**리뷰 렌즈 셋**
- **A 정합**: 계약 · 규칙 · 문면 ↔ 구현 · §0-4 · 〔91-n〕 · h · G 기대값(D18) · ADR 0011은 커밋본 = §4-2 초안 + `<⓪ 설치 판>` 치환(그 밖 diff 0)인지 대조한 확인만(문구 · 잴 자리는 설계 검증이 초안에서 봤다 — 받아들여진 ADR은 본문을 고칠 수 없다 · rules/docs.md:23 · 〔VA2-7〕) · 계약 · 규칙 · data-model.md 「T091 보정」 문장(§4-2 — 선적용 순서) · DC-5–DC-7
- **B 노출 · 보안 · 공급망 · 번들**: lock 관문(⓪-3) · 금지 이름 · 판 · 설치 스크립트 이름 집합 · Set-Cookie 0 · `/` 협상 상한 · 이미지 호스트 판정 · vars = 공개 값 · Workers Logs(DC-6) · 생성 오류 줄 값 0 · 생성기 소유 판정(표식 파싱 · 링크) · 재귀 삭제 0 · 모드 가드(실빌드 VD-T091-19) · 경계 3겹(주석 제거기의 정규식 리터럴 · 줄 끝 규칙 · JSX 닫는 태그 · 끝 상태 — 〔VB2-1〕) · 표시 코드 쿠키 0(pg-7 범위) · metafile inputs · `.env*` 전제(C-24) · TE env(C-23) · 컨테이너 · wrangler 로그 위생 · `/cdn-cgi/image` · `/_next/image`의 Worker 경로(VD-T091-16 — 관찰 항목)
- **C 하네스 · 변이**: 빨강 증거 · 변이 표(무변이 기준선 초록 1회 — 〔VA2-1〕 · 동등 후보 기록) · 공허 짝 · run-all 슬롯(세 상태) · frozen · events · 런처 끝 줄 · 서버 수명 절차 · 탐침 n · 요청 기록기 분포 · 자식 env 허용 목록(gc-12) · 자식 timeout · gc 소요 · CP 사본 순서(`/w` = 기본 root 빌드만) · Linux 1회

**커밋**(과제마다 하나 + 기반 + ADR — 순서 고정)
1. `docs(003-platform-foundation): T091 설계 확정 — …`(이 문서 → `specs/003-platform-foundation/design/t091-design.md` + build-notes 「## T091」 머리)
2. `chore(003-platform-foundation): T091 ⓪ 기반 — apps/web 의존 정확 판(next 16.4.6 · react 19.3.1 · @opennextjs/cloudflare 1.20.19 · wrangler <⓪ 설치 판> · typescript 5.9.3 · @types 셋 · @jt/content workspace) · 새 <n> · vitest peer 접미(세 importer)(tick 없음)` — 커밋 ① 직후(DC-5)
3. `docs(decisions): ADR 0011 웹 프레임워크 판 고정 — Next.js 16.4 · @opennextjs/cloudflare 1.20.19 · wrangler <⓪ 설치 판>(0004 판 고정 · prefetch 핀 규칙 대체 · 번들 예산 · $5 근거 정정 · lean 줄 두 문구의 읽는 법)`(+ docs/README.md · madr 시험 `$ids` — 시험 먼저 `adr-0011-*` FAIL 관찰 → ADR → 71 passed) — **⓪ 뒤**(wrangler 판 확정 — 〔A-6〕 · C-15). 커밋본 = §4-2 초안 + `<⓪ 설치 판>` 치환 · 그 밖 diff 0(컨트롤러가 커밋 전 대조 — 〔VA2-7〕)
   - 커밋 ③ 뒤 · 조각 ① 전: 「계약 선적용」(bff-api.md · web.md 「T091 보정」 문장을 작업 트리에만 적는다 — 커밋은 ④ · 〔VA-4〕)
4. `feat(003-platform-foundation): T091 — apps/web 스캐폴드(App Router · [lang] 프리렌더 · / 302 · hello · 토큰 3계층 · 이미지 로더 · 생성 단계 · 경계 가드 · OpenNext lean 설정) → T089 image-loader 6 PASS · T087 로컬 7 PASS · tick 90/119`
   - 함께 드는 것: §4-1 문서 · 계약 · 규칙 보정(bff-api.md · web.md는 조각 ① 전에 선적용한 것) · data-model.md:254 보정 · run-all 슬롯 · build-notes · 학습 로그 `content/tmp/003-t091/<날짜>.md` · packages/content 변경(C-3)

push는 run-all 뒤 사용자 확인으로 한다.

**tick 조건**
- §1-1 합격선 1–11
- 컨트롤러가 빨강 · 초록을 한 번 더 관찰한다(T060 꼴). 명령과 끝 줄을 build-notes에 그대로 적는다(컨테이너 · wrangler 출력은 수 · 이름만 — 〔B-10〕).
- 리뷰 A · B · C approve(HIGH 0)와 고침 반영
- 변이 보고 · VD 결과 · 〔91-n〕 기록
- 표와 다른 FAIL이나 새 편차가 있으면 tick 0 → 사용자 결정

### D18 기존 시험 · 계약이 고정한 표면 대조(뜻이 다른 곳 0 · 해석 · 확장은 이 열에 전부)

| 고정한 것 | 설계 자리 | 판정 | 해석 · 확장 |
|---|---|---|---|
| `SITE_MARKER` · `SCAFFOLD_FILE`(site.ts:49–:51) | D4 · D11 | 같은 뜻 | 표식은 루트 레이아웃 `<html>`에 · 판정 파일 이름은 정확히 `next.config.ts`(`.mjs`면 「없음」으로 읽힌다 — 〔R1 TS-09〕) |
| reach 분류(site.ts:71–:87 · e2e.md 「Reach classification」) | §1-2 | 같은 뜻 | 조각 ① 뒤 `site-red` = `[env] site-server-not-running` — 회귀 아님(AGENTS.md:56 보정 · 〔91-17〕) |
| h-1 리디렉트 0(TS-07) | D4 | 같은 뜻 | `trailingSlash` 기본 |
| `NOTES` · `NOTE_TAG` · `NOTE_SEL`(site.ts:240–:254) · h-2 · h-5 개수 규율 | D11 NoteCard | 같은 뜻 | 「정확히 1」을 위해 slug · title · time · tag를 한 번씩만 그린다 · 상세 링크 0 · pg-1이 페이지 전체에서 센다 |
| `ROOT_CASES` · `judgeRootRedirect`(site.ts:158–:181) | D10 | 같은 뜻 | 상대 Location 선택(둘 다 받는 판정) · 확장: `vary` · `cache-control` · 32항목 상한 · `*` · `q=0` 처리 — 계약 :97 보정 문장 |
| 토큰 탐침(site-probe.ts:11–:99 · :127–:134) | D12 | 같은 뜻 | 「raw color/size literals」 기계 판정 = 색 함수 · 단위 길이 0(단위 없는 수 · `%` 허용) · `light-dark()` 금지 · `:root` 정확 셀렉터 |
| 프리페치 계수(site-probe.ts:137–:156 — 값 `'1'`만) | D11 · VD-T091-4 | 같은 뜻 | 실제 사이트 Nav `prefetch={false}` → n = 0 예상(받아들인 위험 — 〔91-20〕) · 공허 방지 = 탐침 사본 n ≥ 1(VD-T087-3) · Cache Components 0(값 `'2'` · `'3'` 갈래 회피 — 〔R1 §2-5〕) · 헤더 값 · 반복은 요청 기록기(CP-4 0 — 〔VB-5〕)로 본다 · 어긋나면 U-8 |
| t086 VD-T087-3(:781 — 「어긋나면 = 헤더 이름 · 상한 = 사용자 결정」) | §0-2 U-8 · VD-T091-4 | 같은 뜻 | 단계 그대로(〔A-10〕) |
| t086 VD-T092-2(:778 — 「T091 · T093」) | W-22 | 확장(시점) | T092로(〔91-16〕 — T091에 env 소비 코드 0) |
| Set-Cookie 0(site.ts:114–:149 · bff-api.md:97) | D10 · D11 | 같은 뜻 | 확장: 표시 코드(pg-7 범위 — 「`app/**` · `src/**` − {`app/api/**`, `src/lib/**`}」 ∪ 표시 lib 둘 · BFF · 게이트웨이 자리 밖 · 〔VB-2〕 · 〔VA2-4〕 · 〔VB2-4〕)의 `document.cookie` · `cookies(` · `localStorage` 0 |
| C21 이미지 로더(gateway.test.ts:29–:30 · G0-2 · G14) · invariants.ts:70–:96 · bff-api.md:100 | D13 | 같은 뜻(계약 보정 뒤) | 확장: cdn 원본의 질의 · 조각 → 던짐(C-22 — 계약 :100에 「T091 보정」으로 적어 계약과 같은 뜻이 된다 · G14 충돌 0) · 폴백 처리기 · 감싸개(C-12) |
| 계약 vars · 설정 유효성(bff-api.md:14–:16) | D6 | 같은 뜻 | `WEB_BFF_CLIENT_ID`는 T092(〔91-4〕) |
| 계약 「로그 · 마스킹」(bff-api.md:127 · :129 · web.md:43) | D6 | 같은 뜻(계약 보정 뒤) | `redact_query_string: true`(DC-6 — 계약 :127 · web.md:43에 「지우도록 설정한다(효과 확인 = T093 VD-T091-16)」) |
| 「서버 코드는 BFF만」(FR-027 · web.md:14 · bff-api.md:3 · ADR 0004:28) | D10 | 같은 뜻(보정 뒤) | `/` 로케일 302 Route Handler = BFF 밖 유일한 서버 경로(상태 · 쿠키 · 상류 호출 0) — ADR 0011(DC-7) · web.md:14 · bff-api.md:3 「T091 보정」(〔A-4〕 · 〔91-7〕 · 〔91-18〕) |
| t090 §5-2 생성 계약(t090:1249–:1257) | D8 | 같은 뜻 + 확장 | 그 밖 오류 줄은 t090 꼴 그대로(`content-gen: error <name>` — 〔A-2〕). 확장: `--out`(많아야 한 번 · 값 필수) · 소유 판정(남의 디렉터리 · 링크 · JSON이 아닌 표식 거부 → exit 2) · 재귀 삭제 0 · 표식 `_content-gen.json` · `notes.ts` 모드 가드 · 임시 디렉터리 이름 꼴(〔91-19〕) |
| spec AC5(:127 — 「열면 ko 본문」) | D11 · h-5 | 해석 | `/ja` 목록의 ko 항목 + 번역 없음 배지(h-5)로 읽는다 · 노트 열기 · ko 본문 = SP-2(t090 〔B-9〕 — W-21 · 〔91-15〕) |
| FR-031(:274 — 「hello 페이지에 필요한 컴포넌트만」) | D2 · D13 | 해석 | 「필요한 컴포넌트」 = hello + FR-030 폴백 계약이 요구한 감싸개(`CdnImage` — 소비자 0 · t086 〔86-9〕 「클라이언트 `onError`는 T091」 — 〔A-15〕 · 〔91-14〕) |

## 3. VD(검증 후 결정 — T091 실측)

**컨트롤러 측정 절차 CP**(합격선 7 · 11 · VD-T091-4 — 〔A-1〕 · 〔B-9〕 · C-17 · C-23 · C-24). 빌더는 돌리지 않는다. 모든 단계에 TE env + `CI=1`을 둔다.

- **CP-0 사본**: 이미지 = VD-T090-8과 같은 `node@sha256:49f7adaf…`(`node:24` · Linux x86_64 — build-notes.md:5829). 저장소는 읽기 전용으로만 붙이고(`<repo>` → 컨테이너 `/src:ro`), 비밀 · 자격 파일은 붙이지 않는다. 컨테이너 안 사본 `/w`에는 `git ls-files -z --cached --others --exclude-standard` 목록의 파일만 작업 트리 내용으로 복사한다(목록은 Windows에서 만들어 넘겨도 된다 — VD-T090-8 꼴). 그래서 커밋 전 T091 파일은 들고, gitignore된 `.env*`(.gitignore:43–:45) · `.dev.vars*` · `node_modules` · `.next` · `.superpowers`는 들지 않는다. 사본과 저장소 작업 트리(루트 · `apps/web`) 모두에서 `.env` · `.env.*`(`.env.example` 밖) 이름 0을 확인한다(C-24 — 이름만 · 있으면 멈춤).
- **CP-1 설치**(bridge 네트워크 — 레지스트리만): corepack으로 pnpm 10.34.9(packageManager) → `pnpm install --frozen-lockfile --ignore-scripts` exit 0 · lock 변화 0 → 바이너리(esbuild · workerd · sharp · @ast-grep/napi · @next/swc) 실행 확인(VD-T091-12 — 〔I-2〕와 같은 확인). store · node_modules · corepack 캐시(`COREPACK_HOME`)는 이름 붙은 볼륨에 둬서 다음 단계가 네트워크 없이 쓴다(같은 컨테이너에서 네트워크만 끊어도 된다).
- **CP-2 빌드 단계**(`--network none` · 같은 볼륨). 기본 사본 `/w`에는 **기본 root 빌드만** 돌린다. OpenNext 빌드는 앱 빌드 전에 `.open-next`를 통째로 지우므로(@opennextjs/aws 4.2.1 `initOutputDir` → @opennextjs/cloudflare 1.20.19 `dist/cli/build/build.js`:60 · :68 — 앱 빌드가 실패하면 `.open-next`에는 `.build`만 남고 `.next`는 그대로다 · 〔VB-1〕 · 〔VP-4〕), 픽스처 · 위반 · 심은 import · 모드 가드 빌드(5 (c) · 6 · 7 · 9)는 **사본의 사본**(`/w`를 복사한 것 — pnpm의 상대 링크 그대로)에서 돈다. 그래야 CP-2 8과 CP-3이 기본 root 산출을 잰다.
  1. `/w`: `pnpm --filter @jt/web run build` → 경로 표 · 「Cache Components」 경고 0 · 빌드 전후 `Test Files` 수(VD-T091-1 · 18 Linux 몫)
  2. `/w`: `pnpm --filter @jt/web exec opennextjs-cloudflare build` exit 0 → 로그에서 OpenNext가 `pnpm build`를 부른 줄 · 「Monorepo detected」 · `ensureAssetsConfig` 통과 · 「Cache Components」 경고 0 · 생성 산출 = 기본 root 2편(VD-T091-5 · 11)
  3. `/w`: dry-run 넷 — `WRANGLER_OUTPUT_FILE_PATH`를 볼륨 안 파일로 두고 `pnpm --filter @jt/web exec wrangler versions upload --dry-run --outdir <tmp> --env=""` · `… --env preview` · `pnpm --filter @jt/web exec wrangler deploy --dry-run --outdir <tmp> --env=""` · `… --env preview`(VD-T091-7 — 〔A-17〕 · 〔B-10〕)
  4. `/w`: `pnpm --filter @jt/web exec wrangler check startup --args="--env=" --outfile <tmp>/startup-<i>.cpuprofile` 3–5회(VD-T091-8 — `check startup`은 안에서 `deploy --dry-run`을 `--env` 없이 부르고 프로파일을 cwd에 쓰므로, prod 대상과 산출 자리를 문면에 고정한다 · 〔VB-12〕 · 〔VP-3〕 오프라인 exit 0)
  5. metafile · `next-env.mjs`(VD-T091-6 (a) · (b) — `/w`의 2 산출) · draft 바늘(VD-T091-6 (c) — 사본의 사본)
  6. 사본의 사본: `JT_CONTENT_ROOT=<위반 픽스처>`로 OpenNext 빌드 → 생성 exit 1 · 빌드 정지(VD-T091-11 — T095 경로)
  7. 사본의 사본: 조건부 exports 실물 — 값 import를 하나씩 심어 `pnpm build` · OpenNext 빌드(VD-T091-14)
  8. `/w`: **확인 한 줄**(직전 OpenNext 빌드 = 2의 기본 root 빌드 · `apps/web/.open-next/worker.js` 실재 — 〔VB-1〕) 뒤 jose 미설치 경고 · 오류(VD-T091-13) · `vitest run --dir tests` · 전체 `test`의 `Test Files` 수(VD-T091-18 OpenNext 몫)
  9. 사본의 사본: 모드 가드 실빌드(VD-T091-19 — 〔VB-6〕) — draft 픽스처 root로 `node scripts/gen-content.mts --mode development`(cwd = `apps/web`) → `pnpm --filter @jt/web exec next build` → exit ≠ 0 · 가드 고정 문구 줄 ≥ 1(값 · 바늘 0)
  - 네트워크 없이 실패하는 단계가 있으면 그 단계만 bridge + TE env로 다시 돌고 실패 줄(이름만)을 기록한다 — 밖으로 나가려 한 것이 그대로 기록이 된다.
- **CP-3 미리보기**(bridge 네트워크 · `127.0.0.1:<port>`만 게시 · `--remote` 금지): 먼저 CP-2 8과 같은 확인 한 줄(`/w`의 직전 OpenNext 빌드 = 기본 root 빌드 · `.open-next/worker.js` 실재 — preview는 빌드하지 않는다 · 〔VB-1〕). 그다음 `pnpm --filter @jt/web exec opennextjs-cloudflare preview`(wrangler 인자 `--ip 0.0.0.0 --port <port>`를 넘긴다 — 꼴은 그 판 `--help`로 확인) → Windows에서 `BASE_URL=http://127.0.0.1:<port>` · `JT_E2E_SITE_MODE=local`로 `node e2e/lib/launch.mjs site` + 손 요청(`/ko` `/en` `/ja` · `/icon.svg` · `/fr` · `/` 헤더 · 페이지 헤더 · Set-Cookie)(VD-T091-9 · 17). 출력에 업데이트 표시 · `cf.json` 받기 줄 · wrangler 설정 경고 · 예기치 못한 오류 줄이 없는지 본다(TE 효과 관찰 · 조건부 업데이트 확인 경로 — 〔VB-11〕).
- **CP-4 탐침 사본 P**(제품 코드 0 · 〔A-8〕): CP-0 사본의 사본에서 Nav의 `prefetch={false}`를 지우고(기본 Link) `/`로 가는 링크 하나를 더한다.
  0. **요청 기록기**(〔VB-5〕): `site`는 `Next-Router-Prefetch` 값이 정확히 `'1'`인 요청 수 n만 센다(site-probe.ts:147) — 값 분포와 같은 경로의 반복은 n으로 가를 수 없다. 그래서 저장소 밖 `<scratch>/t091/prefetch-rec/`의 기록 스크립트(저장소에 설치된 Playwright를 절대 경로로 불러 쓴다 · 저장소 쓰기 0)가 `/ko`를 연 뒤 상호작용 없이 30초 동안 `page.on('request')`로 같은 origin 요청을 받아, (경로(pathname — 질의 제외), `next-router-prefetch` 값 또는 「없음」, `next-router-segment-prefetch` 값 또는 「없음」, `rsc` 유무)별 수만 적는다 — 쿠키 · 본문 · 그 밖 헤더 0. 「반복」 = 같은 (경로, 두 헤더 값) 조가 30초 안에 2회 이상. e2e.md의 launcher · listener 규칙(:15 · :31 · :32)은 `e2e/**` 스위트 규칙이다. 기록기는 저장소 밖 · 루프백 탐침 사본 전용 · 라이브러리 API만(리포터 · trace · 산출물 0) · 커밋 0이고, 기록은 (경로, 두 헤더 값, `rsc` 유무)별 수뿐이다(〔VA2-6〕).
  1. `pnpm build` → `node node_modules/next/dist/bin/next start -H 0.0.0.0 -p <port>`(게시 `127.0.0.1:<port>`) → Windows `site` → `INFO prefetch n` + 기록기 분포(VD-T091-4 = VD-T087-3)
  2. OpenNext 빌드 → preview(interception 켬) → `site` → n(켬) + 기록기 분포
  3. `enableCacheInterception: false`로 다시 빌드 → preview → `site` → n(끔) + 기록기 분포
  4. 30초 수가 10을 넘거나 반복이 보이면 기록기 분포로 원인을 가르고(반복이 리디렉트 · rewrite 링크의 세그먼트 프리페치에 몰림 = #100431 꼴 · interception 켬에서만 반복 = #1334 꼴) ADR 0011 원인별 폴백을 비교한다(VD-T091-10 칸)
- **CP-5 Windows 시도**(VD-T091-5 W — 〔B-9〕): 저장소 밖 `<scratch>/t091/win-opennext/`에 CP-0과 같은 목록의 사본 → frozen 설치(같은 lock — 로컬 store) → `pnpm --filter @jt/web exec opennextjs-cloudflare build` 1회 → exit code · 실패 단계 이름 · 오류 줄 수만 기록한다(경로는 가린다 · 증상 고정 0). 저장소 작업 트리의 `.next`를 건드리지 않는다(〔B-8〕).
- **CP-6 기록 위생**(〔B-10〕): 컨테이너 로그 · `WRANGLER_OUTPUT_FILE_PATH` 파일(세션 줄의 `command_line_args` · `log_file_path`에 로컬 경로가 실린다)은 볼륨 · `<scratch>`에만 둔다. build-notes에는 수(`bundle_size` raw · gzip · `Total Upload` · 소요 · n)와 이름(단계 · 경고 이름)만 옮긴다. 끝나면 컨테이너 · 볼륨 · 스크래치 사본(자기 산출물)을 지운다.

| VD | 무엇 | 언제 · 누가 | 어긋나면 |
|---|---|---|---|
| VD-T091-1 | typescript 5.9.3에서 `next build`의 형 검사(project-local tsc CLI — `useTypeScriptCli` 기본 true)와 `typecheck`가 통과하는가(Next 문서는 6 · 7을 명시 · 5.9는 최소 앱으로 사전 양성 — 〔I-4〕 Windows · Linux) | ⑤ · ⑥ 빌더(Windows) · CP-2 1(Linux) | U-7(6.0.3 — plan 편차) |
| VD-T091-2 | `next build` 산출: 경로 표(`/` ƒ · `/ko` `/en` `/ja` ● · `/_not-found` ○) · Server Action 0(`.next/server/server-reference-manifest.json` 항목 0) · 「Cache Components」 경고 0 · 빌드 뒤 tsconfig 두 파일 diff 0(최소 앱 0 — 〔I-4〕) · `next-env.d.ts` 자리 · 내용(〔R1 BR-06〕 일부 · 〔R1 BR-07〕 · 〔R2 D-9〕) | ⑥ 빌더 | 키를 커밋본에 보태고 다시 · Server Action이 있으면 원인 제거 |
| VD-T091-3 | `next start` 응답: `/` 302의 `location` 꼴(VD-T087-5) · `vary` · `cache-control`(Next가 덧붙이는지) · `set-cookie` 0 · 페이지 응답 `cache-control` · `/fr` · `/ko/x` · `/ko/` 응답(상태 · 본문 꼴 · Set-Cookie 0). 사전 확인(〔I-5〕 — 최소 앱): `/` 302 상대 · `no-store` 유지 · `vary` 앞에 RSC 헤더 넷 + 끝에 `accept-language` · `/ko` `s-maxage=31536000` · `/fr` 404 · `/ko/` 308 → `/ko` · Set-Cookie 0 · `x-powered-by` 0 — 실물로 다시 잰다 | ⑥ 빌더 | 기록만(C-10 · VD-T087-5 「기록만」) |
| VD-T091-4 | **VD-T087-3**: 탐침 사본 P(Nav 기본 Link — CP-4 1)의 `next start` `/ko`에서 `INFO prefetch n` ≥ 1 · 요청 기록기(CP-4 0 — 〔VB-5〕)가 본 프리페치 요청의 헤더 값 `'1'`(16.4.6은 전략에 따라 `'2'` · `'3'` · 헤더 없음도 보낸다 — 〔R1 §2-5〕 · Cache Components 0이면 기본 Link = PPR 전략 — next@16.4.6 `dist/client/app-dir/link.js`:373–:383 실측 판독) + 실제 사이트(합격선 6) n 기록(예상 0 — `prefetch={false}`) | ⑥ 컨트롤러(CP-4 0 · 1 — 합격선 6) · 빌더(실제 사이트 n 기록) | ① 탐침 n = 0이거나 기록기에 `'1'` 밖 값이 있으면 기록기 분포를 본다(〔VA2-3〕): 값이 `'1'`이 아닌 프리페치 요청이 있음 → **U-8** (a) · 프리페치 요청 자체가 0 → 탐침 링크 꼴(기본 Link · 화면 안 · `prefetch` 속성 0)을 다시 확인하고 그래도 0이면 **U-8** (b)(〔VA-8〕). ② ①과 무관하게(〔VF-5〕): 링크만 둔 정상 페이지에서 10 근접 → **U-8** (c)(헤더 이름 · 상한 = 사용자 결정 — t086 단계 그대로 · 〔A-10〕) · 실제 사이트 n > 0 → 기록 · 사용자 보고(ADR 0004:30 전제 — C-13) |
| VD-T091-5 | OpenNext 빌드: **Linux 컨테이너 권위**(CP-2 2 — OpenNext가 `pnpm build`(생성 사슬)를 부른 로그 · 「Monorepo detected」 · 「Cache Components」 경고 0 · `ensureAssetsConfig` 통과 · `--network none`에서 성공했는지) + **Windows 1회 시도 기록**(CP-5 — 결과 기록 · 증상 고정 0 · 〔B-9〕). 사전 확인: 최소 앱 컨테이너 11 s · exit 0(〔I-3〕) · 같은 앱 Windows = 「Bundling the OpenNext server」 `Access is denied` 7건 + `Could not resolve "styled-jsx"` · exit 1(〔B-9〕 — #1394의 sharp 증상과 다름) | ⑥ 컨트롤러(필수 — 합격선 7 · 11) | Linux 실패 = 멈추고 원인 · Windows 실패 = 기록(ADR 0004:37 · ADR 0011 — Linux 권위 · 〔91-23〕) |
| VD-T091-6 | VD-T086-6 T091 몫(CP-2 5): **(a) metafile** — `.open-next/server-functions/default/apps/web/handler.mjs.meta.json` 실재 · inputs에 `packages/content/` 0 · 콘텐츠 컴파일 의존 접두(`unified` · `remark-` · `rehype-` · `mdast-` · `hast-` · `micromark` · `shiki` · `@shikijs/` · `yaml` · `zod` · `vfile` · `unist-`) 0 · `@aws-sdk/` · `@smithy/` · `cloudflare`(SDK) 포함 여부 기록(최소 앱 inputs 349 중 0 — 〔I-3〕) — 110 이름 전체 판정은 T093(목록은 컨트롤러가 가진 t090 증거 — 빌더는 열지 않는다) **(b) env 파일** — `.open-next/cloudflare/next-env.mjs` 세 export(production · development · test)의 키 수 = 0(값 없이 — C-24 · 〔B-3〕) **(c) draft 바늘**(사본의 사본 — 〔VB-1〕) — draft 픽스처 root(공개 1 · draft 1 — 제목마다 바늘)로 `JT_CONTENT_ROOT=<픽스처> pnpm --filter @jt/web run build` + OpenNext 빌드 → `.next/server/app/**` · `.next/static/**` · `.open-next/{assets,cache,server-functions}`에서 draft 바늘 0 · 공개 바늘 ≥ 1(양성 대조 — 〔B-4〕 ②) | ⑥ 컨트롤러(필수) | (a) 페이지 import 경로 정정 · T093 가드 경로 정정 인계 (b) 키가 있으면 멈추고 출처(`.env*`)를 찾는다 (c) 바늘이 새면 멈추고 경로를 찾는다 · T093 CI 가드 후보 인계 |
| VD-T091-7 | dry-run 크기(DC-2 기록 — CP-2 3): `wrangler versions upload --dry-run --outdir`(ADR 0004:29 게이트 명령)와 `wrangler deploy --dry-run --outdir`를 `--env=""` · `--env preview`로 넷 · 각 `Total Upload`(비압축) · wrangler gzip · `bundle_size`(raw · gzip — `WRANGLER_OUTPUT_FILE_PATH` · dry-run에서도 쓰인다 — 〔B-10〕) · T088 규칙 손 계산 합(`.js` `.mjs` `.wasm` `.bin` 파일마다 gzip -9 — `bundle-budget.mjs` 전) · outdir 파일 목록(`.map` · `README.md` · 네 확장자 밖 모듈) · 두 명령의 차이 · 「Multiple environments」 경고 0(〔A-17〕 · 〔B-10〕). 사전 확인(최소 앱 · `deploy --dry-run`): `Total Upload: 4793.36 KiB / gzip: 1005.52 KiB` · `bundle_size` raw 4,908,401 · gzip 1,029,649 B(2.5 MiB의 39 %) · outdir = README.md · worker.js · worker.js.map(〔I-3〕) | ⑥ 컨트롤러(필수 · Linux) | 기록만 — 2.5 MiB를 넘으면 의존 제거 검토 · 사용자 보고(게이트는 T093 · 기준선 = `versions upload`의 `--env=""` · `--env preview` 두 값 — 같으면 한 값으로 적는다 · 결정 A-17) |
| VD-T091-8 | `wrangler check startup --args="--env=" --outfile <tmp>/…` 3–5회(prod 대상 · 산출 자리 고정 — 〔VB-12〕 · 로컬 값 — 문서상 Cloudflare 값과 다름 · 권위 아님 — 〔R1 BR-13〕) | ⑥ 컨트롤러(CP-2 4 — 필수) | 기록만(권위 `startup_time_ms` = T093 인증 업로드) |
| VD-T091-9 | OpenNext preview(로컬 workerd — `opennextjs-cloudflare preview`: populateCache local + `wrangler dev`) 뒤 `site` local(루프백 origin 허용 — site.ts:27–:45): h-1–h-6 · h-9 결과 · `INFO prefetch n`(실제 사이트 — 예상 0) · `html_handling: "none"` 뒤 `/ko` `/en` `/ja` 200 · public 정확 경로(`/icon.svg`) 200 · 404 · Set-Cookie 0(〔R1 BR-02〕) | ⑥ 컨트롤러(CP-3 — 필수 · 확인 한 줄 뒤 — 〔VB-1〕) | 기록 · 어긋나면 원인 · T093 인계 |
| VD-T091-10 | 프리페치 OpenNext 경로(〔R1 BR-04〕 — CP-4 2–4): 탐침 사본 P의 interception 켬 n · 끔 n · 요청 기록기 분포(〔VB-5〕) · `/`→302 링크 · 폭주 때 `experimental.optimisticRouting: false` 비교(제품 코드 변경 0) | ⑥ 컨트롤러(필수) | ADR 0011 원인별 폴백(원인 = 기록기 분포 — CP-4 4): 리디렉트 · rewrite 링크의 세그먼트 프리페치 반복(#100431 꼴) → ① `experimental.optimisticRouting: false` · interception 경로의 반복(#1334 꼴) → ② `enableCacheInterception: false` · 원인을 못 가르면 ① → ② · 둘 다 써도 가드 초과 → U-5(〔A-7〕) |
| VD-T091-11 | VD-T086-5 · T095 경로: OpenNext 빌드(cwd = apps/web)가 부른 생성의 기본 root = 저장소 `content/`(산출 2편) · `JT_CONTENT_ROOT=<위반 픽스처>`가 OpenNext 빌드까지 전달돼 생성 exit 1 → 빌드 정지(〔R2 D-18〕) | ⑥ 컨트롤러(CP-2 2 · 6 — 필수) | `JT_CONTENT_ROOT` 기본 주입 등(t086:762) |
| VD-T091-12 | Linux `--ignore-scripts` 설치 뒤 바이너리(esbuild · workerd · sharp · @ast-grep/napi · @next/swc) 실행 — **x64는 비판 B 실측으로 해소**(〔I-2〕 — exit 0 · lock 변화 0 · `Packages: +467`(Windows +466) · 바이너리 전부 동작) · CP-1에서 같은 확인을 기록 · arm64 = T093 CI 첫 실행 | ⑥ 컨트롤러(CP-1) | 원인 · T093 CI 설치 꼴 인계 |
| VD-T091-13 | jose 미설치 상태의 `serverExternalPackages: ['jose']` — `next build` · OpenNext 빌드 경고 · 오류 0(최소 앱: 경고만 · 오류 0 — 〔I-3〕) | ⑥ 빌더(`next build`) · 컨트롤러(CP-2 8) | 경고면 기록 · 오류면 멈추고 여쭘(jose를 T091에 당길지) |
| VD-T091-14 | 조건부 exports 실물(C-3 ①): 사본에 페이지 · 클라이언트 컴포넌트 · Route Handler의 `@jt/content` 값 import를 심으면 `next build` 실패(메시지에 `node-only.js`) · `import type`만이면 통과 · OpenNext esbuild(workerd 조건) 경로도 같은지 — R3 탐침(가짜 패키지)을 실제 패키지로 다시 | ⑥ 컨트롤러(CP-2 7 — 필수 · `next build` 몫 포함) | 꼴 정정(null 꼴 등) · 원천 가드만으로 둘지 컨트롤러 결정 |
| VD-T091-15 | vitest(node)에서 `next/link` 렌더 · `next/navigation` `notFound()` 던짐 꼴(cp-3 · pg-5) — 사전 양성(〔I-6〕: `next/link` 렌더 · `notFound()` digest `NEXT_HTTP_ERROR_FALLBACK;404`) | ④ 빌더 | 순수 함수(`localeLinks(lang)`)로 대체 · 실제 마크업은 e2e(h-1 · h-9)가 본다 |
| VD-T091-16 | (T093 · 배포 뒤) Workers Logs 쿼리 지우기(DC-6 — `?code=x&state=y` 요청 뒤 로그) · Worker 호스트의 `/cdn-cgi/image/<opts>/<외부 URL>` · `/_next/image?url=…`가 엣지 변환으로 끝나는지 OpenNext 개발용 핸들러가 외부를 fetch하는지(〔R1 Q16〕 · 〔R2 A-2-8 · D-13〕 · 〔I-7〕) | T093 | (a) 무효 → (b) `observability.logs.invocation_logs: false` + 한 줄 알림(DC-6) · 외부 fetch면 보안 렌즈 · 사용자 보고 |
| VD-T091-17 | OpenNext preview의 `/` 302 헤더(OpenNext가 `cache-control`을 붙이는지) · 페이지 `cache-control: public, max-age=0, s-maxage=31536000, must-revalidate`(〔R2 A-1-12〕 — VD-2 옵션 A 판단 자료) | ⑥ 컨트롤러(CP-3 — 필수) | 기록 · T093 인계 |
| VD-T091-18 | 빌드 산출물이 시험 수집 · 형 검사에 끼지 않는가: `next build` · OpenNext 빌드 뒤 `pnpm --filter @jt/web --fail-if-no-match test`의 `Test Files` 수가 빌드 전과 같고(`.next/` · `.open-next/` 안 파일 0 — vitest 기본 제외는 `node_modules` 등만이다 · 추론) `typecheck` 결과가 같다 | ⑥ 빌더(`next build` 몫) · 컨트롤러(CP-2 8 — OpenNext 몫 · 확인 한 줄 뒤) | vitest 설정 파일(제외 목록) 도입 = 컨트롤러 결정(C-20 「설정 파일 0」 정정) |
| VD-T091-19(새 — 〔VB-6〕) | 모드 가드 실빌드(〔B-4〕 (a)가 막으려던 경로 — development 산출 → 사슬 밖 `next build`): 사본의 사본에서 draft 픽스처 root로 `node scripts/gen-content.mts --mode development` → `pnpm --filter @jt/web exec next build` → exit ≠ 0 · 출력에 가드 고정 문구 줄 ≥ 1(값 · 바늘 0). 실패 뒤 `.next` 안 draft 바늘 수는 기록만 한다 — 프리렌더 전 컴파일이 생성 JSON을 서버 청크에 넣을 수 있고(추론), 실패한 빌드는 배포 경로가 아니다(OpenNext는 앱 빌드 실패에서 멈춘다 — 〔VP-4〕) | ⑥ 컨트롤러(CP-2 9 — 필수 · 합격선 7) | 빌드가 통과하면 멈추고 원인(가드 연결 · 표식 import 경로)을 고친다 — 시험 먼저(nt-3 보강) |

**브리프 실측 목록 대응**(DC-1 · DC-2 · DC-3의 「T091 때 실측」 — W-20)

| 브리프 항목 | 이 설계 |
|---|---|
| `opennextjs-cloudflare build` Linux · Windows(#1394) | VD-T091-5(합격선 7 · 11 — 필수) |
| `html_handling: "none"` 뒤 public · `/ko` `/en` `/ja` · 404 | VD-T091-9(합격선 11 — 필수) |
| 실배포 프리렌더 200 · 307 · 404(#1454) | T093(preview 배포 직후) · T095(prod) — §5-2 · 〔91-2〕 |
| 프리페치 가드 on/off · `/`→302 링크 · `optimisticRouting` | VD-T091-4 · 10(합격선 6 · 11 — 필수) |
| BFF 헤더 제거 · 압축 · 첫 청크 전 500 | T092(라우트 필요 — §5-2) |
| 비정규 `/api/*` 308 · Server Action 0 | 308 = T092 · Server Action 0 = VD-T091-2 + bd-3 |
| create-next-app 16.4 기본값(`cacheComponents` 등) 걷어 내기 | VD-T091-2 · nc-3 · D2 |
| interception on/off CPU p95 | T095(배포된 prod Worker 대시보드 — tasks.md:253 · W-4 · 〔VA2-5〕) |
| (질문 2) `Total Upload` · gzip · T088 합 · 파일 목록 · `bundle_size` | VD-T091-7(합격선 7) |
| (질문 2) 인증 `versions upload` 3회 `startup_time_ms` | T093(자격 필요) |
| (질문 2) `wrangler check startup` 3–5회 | VD-T091-8(컨테이너) · T093(CI) |
| (질문 2) 소스맵 `upload_source_maps` | T093(T091은 키 0 — C-8) · `.map`은 VD-T091-7에 기록 |
| (질문 3) `pnpm add` 신뢰 · exotic 오류 기록 · 예외 규칙 | D3 ⓪-2 · ⓪-3 · U-4 |
| (질문 3) optional 플랫폼 패키지 강등 | 〔사전 해석〕 73개 포함 0 · ⓪-3 재확인 |
| (질문 3) Renovate 첫 PR lockfile 갱신 | T091 뒤 관찰(§5-2) |
| (미확인) #100431이 OpenNext · `/`→302에서도 재현되는가 | VD-T091-10(CP-4) |
| (미확인) Windows 로컬 빌드를 지원 대상으로 둘지 | C-17 · ADR 0011(Linux 권위 — 0004:37 그대로) · VD-T091-5 W 기록 |
| (미확인) jose `workerd` 조건 주석 근거 | C-16 · D4 주석 · VD-T089-5(T092) |
| (미확인) T091 전이 의존 전체의 신뢰 강등 | 〔사전 해석〕 382 · 0(〔R2 B-4〕 · 〔I-1〕 재현) |
| (미확인) Cloudflare 문서에 없는 것(startup 분산 · 소스맵 한도 초과 동작 등) | T093 |
| (미확인) pnpm 11/12 이전 · 12월 Next 보안 릴리스 | 범위 밖 · ADR 0011 위험 수용 |

## 4. 문서 · 계약 · 규칙 보정 목록

### 4-1. 지금(T091 커밋 — 표식 「T091 보정 <날짜>」)

- `<날짜>` = 커밋 ④ 날짜다. bff-api.md · web.md 문장은 「계약 선적용」(D17 — 커밋 ③ 뒤 · 조각 ① 전)에서 작업 트리에 먼저 적는다. 날짜는 bff-api.md 문장에만 그날 날짜로 넣는다(web.md 영어 문장은 기존 꼴대로 「(T091)」 — 날짜 없음 · 〔VA2-2〕). ⑧에서 커밋 날짜와 다르면 커밋 날짜로 맞춘다(〔VA-4〕).

| 파일 | 고칠 것 | 커밋 |
|---|---|---|
| `docs/decisions/0011-web-framework-version-pin.md`(새) | §4-2 전문(wrangler 판 = ⓪ 설치 판) | ③ |
| `docs/README.md` | 0011 행 추가 · 0004 행 끝 메모 — 문구는 §4-2 그대로(판 고정 · prefetch 핀 규칙 대체 + 번들 예산 · $5 근거 정정 + lean 줄 두 문구의 읽는 법 — C-15 · 〔A-24〕 ③) | ③ |
| `tests/decisions/madr.tests.ps1` | `$ids` 2..11(:25) · 머리 주석(:1 · :6 · :8 · :12 — 0002–0011 · 10개 ID · 71) · SKIP 문구(:34)(C-15 — 시험 먼저: ADR 전 `adr-0011-*` FAIL 관찰) | ③ |
| `tests/run-all.ps1` | `1b2a8. web-scaffold` 슬롯(C-18 · §4-2) · 1e 주석 :200의 「00{02..10}-*.md 0/9」 → 「00{02..11}-*.md 0/10」 | ④ |
| `specs/003-platform-foundation/contracts/bff-api.md` | :3 · :97 · :100 · :127 「T091 보정」(§4-2 — 〔A-4〕 · 〔A-11〕 · DC-6) | ④(작업 트리 선적용 = 조각 ① 전 — 〔VA-4〕) |
| `specs/003-platform-foundation/data-model.md` | :254 「SP-1은 0002–0010」 → 0002–0011 「T091 보정」(§4-2 — 〔VA-3〕 · W-23) | ④ |
| `.claude/rules/web.md` + `docs/kr/rules/web_kr.md` | :14 · :43(§4-2 — web.md는 조각 ① 전 선적용 · 〔VA-4〕) · KR은 ⑧에서 첫 줄 `> translation-pending (YYYY-MM-DD) — …` 목록에 두 항목을 덧붙인다(agent-layer `mirror-rules-web-2` 정규식 `translation-pending \(\d{4}-\d{2}-\d{2}\)` — tests/agents/agent-layer.tests.ps1:252–:253 · 날짜는 그대로) | ④ |
| `AGENTS.md` + `docs/kr/AGENTS_kr.md` | :6 「ADR 0002–0010」 → 「0002–0011」(〔A-14〕) · :56 site-red 행(〔A-16〕) · Commands 새 행 다섯(§4-2). 제목 줄은 바꾸지 않는다(run-all 9 — 미러 제목 동일) | ④ |
| `packages/content/package.json` · `src/node-only.js` · (조건부) `src/mdx.ts` | C-3(빌더 조각 ⑤) | ④ |
| `apps/web/package.json` | ⓪ 의존 · description(컨트롤러) / scripts(빌더 조각 ①) | ② · ④ |
| build-notes · 학습 로그 · tasks.md | 「## T091」 · `content/tmp/003-t091/<날짜>.md` · :246 tick | ① · ④ |

**고치지 않는 것**
- ADR 0004 본문 · status — 부분 대체라 `accepted` 그대로(C-15 · madr 시험 :96).
- spec · plan · tasks 문면 · t086 · t090 설계(닫힌 과제) · T087 · T089 시험 · `e2e/**` · 루트 package.json
- web.md:16 · bff-api.md:136의 jose 근거 문구(T092 — C-16) · `e2e/README.md` · e2e.md의 site-red 문구(T093 CI site job과 함께 — §4-3)
- `CLAUDE.md`(Active Technologies · Recent Changes는 `/finish` — 〔A-14〕)

### 4-2. 새 문장 원문 초안

**`docs/decisions/0011-web-framework-version-pin.md`**(MADR 4.0 minimal — rules/docs.md 꼴 · madr 시험 -1–-7 충족: -1 `0011-*.md` 정확히 하나 · -2 `status: accepted` · -3 `date: YYYY-MM-DD` · -4 `decision-makers` 다음 줄 `- ` 항목 · -5 `## Context and Problem Statement` · `## Considered Options` · `## Decision Outcome` · `### Consequences`(ATX) · -6 Considered Options 아래 열 0 목록 항목 4 · -7 docs/README.md `](decisions/0011-web-framework-version-pin.md)` 링크)

```markdown
---
status: accepted
date: 2026-11-30
decision-makers:
  - joshua92y
  - Claude (analysis)
---
# ADR 0011: 웹 프레임워크 판 고정 — Next.js 16.4 + @opennextjs/cloudflare 1.20.19 (ADR 0004의 판 고정 · prefetch 핀 규칙 대체)

<!-- 근거: 사용자 결정 2026-11-30(T091 전 질문 1 = (A) · 질문 2 = (가) · 질문 3 = (1) B-13 pnpm 신뢰 설정(판 규칙 2 · 3의 출처) · T091 U-2 = (가)), specs/003-platform-foundation/design/t091-design.md §0 · D3 · §3, ADR 0004(이 ADR이 부분 대체), spec FR-027 · FR-028 · FR-030 · SC-007 · Edge(OpenNext 서버 번들 초과 · RSC prefetch 폭주), plan A1 · A2 -->

## Context and Problem Statement

ADR 0004(2026-09-02)는 Next.js 16.3(≥ 16.3.3 — 보안 수정 라인) + OpenNext lean을 채택하고 16.3.4를 핀으로 두었으며, RSC prefetch 이슈(opennextjs-cloudflare #1334)를 전제로 한 핀 규칙과 Workers Free 압축 한도에 기댄 번들 예산 근거를 적었다. 2026-11-30 기준으로 그 전제가 바뀌었다.

- 16.3 라인은 16.3.8(2026-09-30)이 마지막이고, 2026-10-14 · 11-03 보안 수정은 16.4.x · 15.5.x에만 나왔다(https://nextjs.org/blog/november-2026-security-release · https://nextjs.org/support-policy). 16.3.x는 더 이상 보안 수정 라인이 아니다.
- @opennextjs/cloudflare 최신 1.20.19의 peer는 next `>=15.5.29 <16 || >=16.4.5` · wrangler `^4.148.0`이다(https://registry.npmjs.org/@opennextjs/cloudflare). 16.3.4를 peer로 받는 판은 1.20.6(2026-09-02)까지다.
- #1334는 1.20.7에서 고쳐졌고, ADR 0004가 기다리던 PR #1348은 병합 없이 닫혔다(https://github.com/opennextjs/opennextjs-cloudflare/issues/1334 · https://github.com/opennextjs/opennextjs-cloudflare/pull/1348). 남은 prefetch 위험은 Next 쪽 #100431(열림 — 307을 받는 리디렉트 링크나 미들웨어 rewrite 뒤 세그먼트 프리페치가 반복된다는 보고 · 우회 `experimental.optimisticRouting: false`)이다(https://github.com/vercel/next.js/issues/100431).
- @opennextjs/cloudflare 1.20.19는 `assets.run_worker_first`에 부정 패턴이 아닌 항목이 있으면 `assets.html_handling: "none"`을 요구하고, 없으면 Next 빌드를 시작하기 전에 멈춘다(https://unpkg.com/@opennextjs/cloudflare@1.20.19/dist/cli/build/utils/ensure-assets-config.js · https://unpkg.com/@opennextjs/cloudflare@1.20.19/dist/cli/build/build.js).
- Workers 압축 크기 한도(Free 3 MB · Paid 10 MB)가 2026-09-04에 폐지됐다. 남은 크기 한도는 비압축 64 MiB(전 플랜)이고 시작 시간 한도는 1초(Free = Paid)다(https://developers.cloudflare.com/changelog/post/2026-09-04-increased-worker-size-limit/ · https://developers.cloudflare.com/workers/platform/limits/). ADR 0004의 「Free 한도 3 MiB의 안전 마진」과 크기 관점의 「$5 탈출구」는 근거를 잃었다.
- ADR 0004 lean 줄의 두 문구가 승인된 spec과 글자 그대로 어긋난다. 「`images.unoptimized`」는 FR-030 · contracts/bff-api.md 「이미지 로더」의 `next/image` 커스텀 로더와 함께 둘 수 없고(`unoptimized`면 Next가 로더를 부르지 않는다), 「동적인 것은 BFF Route Handler만」은 같은 FR-027이 요구하는 `/` `Accept-Language` 302 Route Handler와 어긋난다.

판 고정을 다시 정하고, 낡은 근거와 두 문구의 읽는 법을 바로잡아야 한다. 승인된 spec · plan · tasks의 판 문구(16.3.4 · 1.20.5 · 4.127.1)는 고치지 않는다 — 차이는 이 ADR과 T091 설계 문서가 기록한다.

## Considered Options

- **(A) Next.js 16.4.6 + @opennextjs/cloudflare 1.20.19 + 설치 시각에 숙성 3일을 채운 최신 wrangler 4.x (채택)** — 보안 수정 라인 · peer 정합 · #1334 · #1385 · #1454 수정에 더해 보안 지원 기간까지 맞는 유일한 조합
- (B) Next.js 16.3.4 + @opennextjs/cloudflare 1.20.6 + wrangler 4.127.1(ADR 0004 핀 유지) — 16.3.4에 해당하는 공개 보안 권고가 남고(2026-11-27 OSV 조회) 앞으로 패치가 없다. #1334 미수정이라 cache interception 폴백이 영구화된다
- (C) Next.js 16.3.8 + @opennextjs/cloudflare 1.20.8–1.20.11 — 2026-10-14 · 11-03 권고 범위 안이고, 정적 자산 캐시 404(#1454) 수정판이 Next ≥ 16.4.5를 요구하는 막다른 라인이다
- (D) Next.js 15.5.29(Maintenance LTS) + @opennextjs/cloudflare 1.20.19 — peer와 OpenNext 수정은 갖지만 15.x 보안 지원이 2027-01-31에 끝난다

## Decision Outcome

(A)를 채택한다.

- **판 고정**: next 16.4.6 · @opennextjs/cloudflare 1.20.19 · wrangler <⓪ 설치 판>. 그 밖 의존(react · react-dom · typescript · @types 등)의 판은 apps/web/package.json과 pnpm-lock.yaml이 정본이다.
- **판 규칙**(ADR 0004의 「보안 패치 라인 밖 다운그레이드 금지」를 이어 간다)
  1. Next는 보안 수정이 나오는 라인만 쓴다. 지금은 16.4.x이고 16.3.x · 16.2.x로 내려가지 않는다.
  2. 판을 올릴 때는 pnpm-workspace.yaml의 숙성 3일(`minimumReleaseAge` 4320분) · `trustPolicy: no-downgrade` · `blockExoticSubdeps: true` 아래에서 해석하고 @opennextjs/cloudflare peer와 맞춘다. 숙성 전 판의 정확 고정은 pnpm이 거부한다.
  3. 신뢰 강등 · exotic 예외(`trustPolicyExclude`)는 정확 판 + 근거로만, 사용자 결정으로 넣는다.
- **설정 귀결**: `assets.html_handling: "none"`(1.20.19가 빌드 전에 검사한다). 페이지 경로는 여전히 `run_worker_first`에 넣지 않는다(plan A1 · `.claude/rules/web.md` · contracts/bff-api.md 그대로).
- **prefetch 가드**(ADR 0004 「RSC prefetch 이슈 핀 규칙」을 대체)
  - `e2e/hello.spec.ts`의 「로드 뒤 30초 안 `Next-Router-Prefetch: 1` 요청 ≤ 10」을 유지한다.
  - 사이트의 링크는 프리페치를 끈다(`next/link` `prefetch={false}`) — ADR 0004 「페이지 GET도 Worker 1회」 전제를 지키기 위해서다. 프리페치를 켜는 것은 그 전제를 바꾸므로 사용자 결정으로만 한다.
  - 가드는 `next start`에서 잰다(로컬 — T091 · CI — T093). 가드에 하한이 없으므로 T091은 실제 사이트와 탐침 사본(기본 `next/link` 링크 + `/`(302) 링크)을 `next start`와 로컬 OpenNext 미리보기(workerd)에서 한 번 재어, 가드가 공허하지 않은지(탐침 n ≥ 1)와 탐침 사본의 cache interception 켬 · 끔 두 구성에서 반복이 있는지 본다. 배포된 Worker에서는 prod E2E(T095)가 잰다 — preview는 Access 뒤라 자동 측정 대상이 아니다. T093의 VD-2 옵션 B(프리렌더 HTML 자산화) 시험도 RSC 프리페치 부작용을 이 가드로 판정한다.
- **폭주 시 폴백**(판을 내리지 않는다 — 원인으로 고른다)
  1. 리디렉트 · rewrite 링크의 세그먼트 프리페치가 반복되면(#100431 꼴) `experimental.optimisticRouting: false`를 적용한다.
  2. cache interception 경로에서 반복되면(#1334 꼴) `enableCacheInterception: false`를 임시로 적용한다.
  3. 원인을 가르지 못하면 1 → 2 순서로 적용한다.
  4. 둘 다 써도 가드를 넘으면 멈추고 사용자에게 여쭌다.
  - 재활성: 원인 이슈의 수정이 보안 수정 라인 판에 실리고 숙성 3일을 채운 뒤, 가드를 적용 전 · 후 두 구성에서 다시 잰다. interception 폴백 중에는 배포된 prod Worker에서 두 구성의 CPU p95를 잰다(T095).
- **근거 정정 — 번들 예산**(ADR 0004 「번들 예산 2.5 MiB」): 「Free 한도 3 MiB의 안전 마진」은 낡았다. 2.5 MiB gzip 게이트(FR-028 · SC-007 · `scripts/bundle-budget.mjs`)는 그대로 두되, 플랫폼 한도가 아니라 이 저장소의 자체 성능 예산으로 읽는다(Cloudflare 문서: 「Larger Worker bundles can impact startup time.」). 비압축 크기(`Total Upload`)와 `startup_time_ms`는 기록만 모은다(게이트 아님). 기록이 쌓이면 크기 + 시작 시간 기준을 다시 본다.
- **근거 정정 — $5 탈출구**(ADR 0004 「$5 탈출구」): 크기 · 시작 한도는 Workers Paid도 같다(비압축 64 MiB · 1초). Paid가 넓히는 것은 CPU · 요청 한도뿐이므로 탈출구는 CPU · 요청 한도 초과에만 해당한다. 번들 크기 초과의 대응은 의존성 제거다.
- **lean 줄 두 문구의 읽는 법**: ADR 0004 lean 줄의 「`images.unoptimized`」는 FR-030 · contracts/bff-api.md 「이미지 로더」가 정한 `next/image` 커스텀 로더(`images.loader: 'custom'` + `src/lib/image-loader.ts`)로 읽는다 — 둘은 함께 둘 수 없다(`unoptimized`면 Next가 로더를 부르지 않는다). 바인딩 0(IMAGES 미선언)은 그대로다. 「동적인 것은 BFF Route Handler만」은 FR-027의 `/` `Accept-Language` 302 Route Handler를 의도된 예외로 둔다(상태 · 쿠키 · 상류 호출 0).
- **ADR 0004와의 관계**: 이 ADR은 0004의 판 고정(제목의 「현재 핀 16.3.4」 · 결정 첫 줄의 「Next.js 16.3(≥ 16.3.3 — 보안 수정 라인)」)과 「RSC prefetch 이슈 핀 규칙」 문단을 대체하고, 「번들 예산」 · 「$5 탈출구」 문단의 근거만 정정한다. lean 구성은 0004 그대로이되, lean 줄 두 문구의 읽는 법은 위 단락을 따른다. 2.5 MiB 게이트 자체 · 페이지 GET Worker 경유 수용 · D19 부록도 0004 그대로다. 0004는 부분만 대체되므로 본문과 status(`accepted`)를 그대로 둔다 — 판 · prefetch 규칙 · 두 문구의 읽는 법은 이 ADR을 읽는다.

### Consequences

- 좋음: 해당 공개 보안 권고가 없는 보안 수정 라인(2026-11-27 OSV 조회) · peer 정합 · OpenNext 수정(#1334 · #1385 · #1454 · 첫 청크 전 본문 오류 → 500)을 함께 얻는다. 판 규칙이 숙성 · 신뢰 정책과 묶여 Renovate 갱신도 같은 문턱을 지난다.
- 나쁨: 16.4 동작 차이를 T091 · T092에서 실측해야 한다(#100431 · 16.4.5+ Route Handler 응답의 `content-length` · `content-encoding` · `transfer-encoding` 제거 · Cache Components가 기본인 create-next-app 기본값). `html_handling: "none"` 때문에 확장자 없는 경로를 HTML 자산으로 서빙하는 실험(VD-2 옵션 B)은 다른 꼴이 필요하다. 의존 설치량이 크다(새 패키지 수백 개 · node_modules 수백 MiB 증가 — 수치는 T091 설계 D3 · build-notes). OpenNext는 여전히 Windows 빌드를 보장하지 않는다 — Linux 빌드가 권위다(ADR 0004 그대로).
- 위험 수용: `compatibility_date` 2026-08-04는 의도적으로만 올린다. @opennextjs/cloudflare 1.20.19 빌드는 이 날짜가 180일을 넘으면(2027-01-31부터) 경고를 낸다(실패 아님) — 그 전에 올릴지 정한다. 16.4 라인의 보안 지원이 끝나면 새 ADR로 다음 라인을 정한다.
```

- 작성 메모(커밋본에 넣지 않는다)
  - `<⓪ 설치 판>`은 ⓪-9가 기록한 정확 판(예: `4.168.0`)으로 바꾼다. 커밋 ③은 ⓪ 뒤라 판이 정해져 있다(〔A-6〕). 그 밖의 diff는 0이다 — 컨트롤러가 커밋 전에 이 초안과 대조한다(D17 커밋 ③ · 〔VA2-7〕).
  - `date`는 결정일(2026-11-30)이다 — 커밋 날짜가 늦어도 그대로 둔다.
  - 받아들여진 ADR은 본문을 고칠 수 없다(rules/docs.md) — 미측정 사실을 단정하지 않는다: (B)의 OSV는 건수를 싣지 않고 조회일만 적는다. prefetch는 잴 자리와 규칙만 적고 결과는 적지 않는다(결과 = T091 build-notes · report). 설치량은 수치 대신 「수백」으로 적고 정본을 가리킨다.
  - 잴 자리는 실제 시험 · 과제 문면과 맞춘다(〔VA-1〕): CI `next start` = tasks.md:248(ci.yml web jobs의 Playwright 로컬 `next start`) · VD-2 옵션 B = 같은 줄(「RSC 프리페치 부작용은 `e2e/hello.spec.ts` prefetch 가드로 판정」) · prod = tasks.md:253(T095 — prod 도메인 hello.spec · 폴백 시 두 구성 CPU p95) · preview = e2e.md:39(「sits behind Access and is never an automated target」 — `validateSiteTarget`이 거부).
  - 출처 귀속(〔VA-7〕): `run_worker_first` 페이지 경로 금지는 ADR 0004 본문이 아니라 plan A1(plan.md:184) · web.md:36 · bff-api.md:94에 있다. `html_handling` 요구는 판을 1.20.19로 적는다(링크한 파일이 1.20.19 판이다 — 「1.20.16부터」는 브리프 [8]의 CHANGELOG 근거라 ADR 본문에 싣지 않는다).
  - madr 시험 -1–-7은 위 머리 괄호대로 충족한다(Context의 목록은 Considered Options 아래가 아니라 세지 않는다 · Decision Outcome의 목록은 다음 제목 뒤라 세지 않는다).

**`docs/README.md`** — 0010 행 다음
> `| [decisions/0011](decisions/0011-web-framework-version-pin.md) | ADR 0011 웹 프레임워크 판 고정 — Next.js 16.4 + @opennextjs/cloudflare 1.20.19 · 판 규칙(보안 수정 라인 · 숙성 3일 · 신뢰 정책) · prefetch 가드 · 원인별 폴백 · 번들 예산 · $5 탈출구 근거 정정 · lean 줄 두 문구의 읽는 법(0004 부분 대체) |`
- 0004 행(docs/README.md:11) 끝에 ` · 판 고정 · prefetch 핀 규칙은 ADR 0011이 대체(번들 예산 · $5 탈출구 근거 정정과 lean 줄 두 문구의 읽는 법도 ADR 0011)`를 덧붙인다(§4-1과 같은 문구 — 〔A-24〕 ③).

**`tests/decisions/madr.tests.ps1`**
- :1 `ADR 0002–0010 MADR 검사 스위트 (T016, test-first)` → `ADR 0002–0011 MADR 검사 스위트 (T016, test-first · 0011 T091)`
- :6 `00{02..10}-*.md(9개 ID)` → `00{02..11}-*.md(10개 ID)` · :8 `9개 전부` → `10개 전부` · :12 `ID당 7 × 9 = 64` → `ID당 7 × 10 = 71`
- :25 `$ids = @(2..10 | ForEach-Object { $_.ToString('0000') })   # 0002..0010` → `@(2..11 | …)   # 0002..0011`
- :34 SKIP 문구의 `00{02..10}` → `00{02..11}`
- 시험 먼저: `$ids`만 바꾼 상태에서 `adr-0011-1` FAIL(+ -2–-7 precondition FAIL) · 그 밖 PASS를 관찰 → ADR + README → `71 passed, 0 failed`.

**`contracts/bff-api.md`**(한국어 — 「T091 보정 <날짜>」 · 아래 넷과 web.md 두 문장은 「계약 선적용」에서 조각 ① 전에 작업 트리에 먼저 적는다 — 커밋은 ④ · 〔VA-4〕)
- :3 첫 문장 「Workers에서 실행되는 유일한 서버 코드.」 → 「Workers에서 실행되는 유일한 서버 코드다 — 예외는 `/` 로케일 302 Route Handler(FR-027) 하나로, BFF 밖 유일한 서버 경로이며 상태 · 쿠키 · 상류 호출이 0이다(T091 보정 <날짜>).」(〔A-4〕)
- :97 끝에 덧붙임: 「`/`는 Route Handler(FR-027)가 302 · 상대 `Location: /<lang>` · `Cache-Control: no-store`로 답하고 `Vary`에 `accept-language`가 든다(T091 보정 <날짜>).」(〔A-11〕 — r1 판단: T093 Cache Rule 판단 자료 · 계약이 정본 · 〔I-5〕 때문에 `Vary`는 「든다」로 쓴다)
- :100 끝에 덧붙임: 「cdn 원본 URL에 질의(`?`)나 조각(`#`)이 있으면 오류다 — 경로만 옮기면 다른 자원을 가리킨다(T091 보정 <날짜>).」(〔A-11〕 · C-22)
- :127 줄 전체: 「- wrangler.jsonc `observability: { enabled: true, head_sampling_rate: 1, redact_query_string: true }`(Workers Logs, Free 200k 이벤트/일). `redact_query_string`은 Workers Logs 호출 로그 · 추적의 요청 URL에서 쿼리 문자열(callback `code` · `state`)을 지우도록 설정한다(효과 확인 = T093 VD-T091-16 — 효과가 없으면 `observability.logs.invocation_logs: false`로 바꾼다 · T091 보정 <날짜>).」(DC-6 · 〔I-8〕 · 키 자리 〔VA-9〕)

**`specs/003-platform-foundation/data-model.md`**(한국어 — ⑧ · 〔VA-3〕)
- :254 끝 문장 「SP-1은 0002–0010, 전부 `accepted`(근거 = 이 spec).」 → 「SP-1은 0002–0011, 전부 `accepted`(근거 = 이 spec · 0011은 T091 판 고정 — 사용자 결정 2026-11-30 · T091 보정 <날짜>).」(앞 문장은 그대로 — 불변 목록 밖 · 같은 파일 「T090 보정」 선례)

**`.claude/rules/web.md`**(영어 정본)
- :14 — 문장 「The BFF Route Handlers under `/api/*` are the only server code; pages render without server-only dependencies.」를 다음으로 바꾼다:
  > The BFF Route Handlers under `/api/*` are the only server code, apart from the `/` locale 302 Route Handler (FR-027) — the one server path outside the BFF, with no state, no cookies, and no upstream calls (T091); pages render without server-only dependencies.
- :43 끝에 덧붙임:
  > Workers Logs is configured to strip query strings from invocation-log and trace URLs (`observability.redact_query_string: true` in `wrangler.jsonc`; the effect is to be confirmed in T093, VD-T091-16 — if it has none, invocation logs are turned off instead; T091).
  - 「effect verified」(완료형)가 아니라 「to be confirmed」(확인 전)로 쓴다 — DC-6 「지우도록 설정한다(효과 확인 = T093 VD-T091-16)」와 계약 :127 · web_kr 문구와 같은 뜻(〔VA-2〕).

**`docs/kr/rules/web_kr.md`** 첫 줄 — 날짜 `(2026-11-06)`과 앞 목록은 그대로 두고, 끝 「 개정분 미반영. /finish에서 동기화.」 바로 앞에 다음을 덧붙인다(본문 줄은 고치지 않는다 — `/finish`에서 동기화):
> 덧붙일 글(맨 앞 「 · 」 포함): 「 · §OpenNext lean(`/` 로케일 302 Route Handler(FR-027)는 BFF 밖 유일한 서버 경로 — 상태 · 쿠키 · 상류 호출 0 — T091 보정 <날짜>) · §Logging and masking(Workers Logs 호출 로그 · 추적 URL의 쿼리 문자열을 지우도록 설정 — `observability.redact_query_string: true` · 효과 확인 = T093 VD-T091-16 — T091 보정 <날짜>)」
- 결과 첫 줄은 여전히 `>`로 시작하고 `translation-pending (2026-11-06)`을 담는다(agent-layer.tests.ps1:252–:253 판정 그대로).

**`AGENTS.md`**(영어) · **`docs/kr/AGENTS_kr.md`**(한국어 — 같은 뜻)
- :6 — `the stack is recorded in ADR 0002–0010.` → `the stack is recorded in ADR 0002–0011.` / KR `스택은 ADR 0002–0010에 기록되어 있다.` → `스택은 ADR 0002–0011에 기록되어 있다.`(〔A-14〕)
- :56 — site-red 행(〔A-16〕)
  > `| E2E \`site\` red observation (T087) | \`node e2e/lib/launch.mjs site-red\` — a closed loopback port; its red signature \`[gate] site-absent until T091\` ended with the T091 scaffold, after which it prints \`[env] site-server-not-running\` (not a regression) |`
  > KR: `| E2E \`site\` 빨강 관찰(T087) | \`node e2e/lib/launch.mjs site-red\` — 닫힌 루프백 포트; 빨강 서명 \`[gate] site-absent until T091\`은 T091 스캐폴드로 끝났고 그 뒤로는 \`[env] site-server-not-running\`을 낸다(회귀 아님) |`
- Commands 표 — `Web app tests` 행(:54) 다음에 다섯 행(KR은 같은 뜻으로)
  > `| Web content generation (T091) | \`pnpm --filter @jt/web --fail-if-no-match exec node scripts/gen-content.mts --mode production\` — writes \`apps/web/src/generated/content/\` (gitignored; refuses a directory it does not own); \`build\`, \`dev\` and \`typecheck\` run it first |`
  > `| Web typecheck (T091) | \`pnpm --filter @jt/web --fail-if-no-match run typecheck\` — generation, \`next typegen\`, then \`tsc\` on \`tsconfig.build.json\` (tests excluded until T092) |`
  > `| Web build (T091) | \`pnpm --filter @jt/web --fail-if-no-match run build\`; the Worker build \`pnpm --filter @jt/web exec opennextjs-cloudflare build\` is authoritative on Linux only (Windows unsupported — ADR 0004, ADR 0011) |`
  > `| Web scaffold tests (T091) | \`pnpm --filter @jt/web --fail-if-no-match exec vitest run --dir tests\` — the full \`test\` stays red until T092 (gateway) and T093 (bundle budget) |`
  > `| E2E \`site\` local (T091) | after \`run build\`, \`pnpm --filter @jt/web exec next start -H 127.0.0.1 -p <port>\`, then \`node e2e/lib/launch.mjs site\` with \`BASE_URL=http://127.0.0.1:<port>\` and \`JT_E2E_SITE_MODE=local\` — h-8 fails until T092; stop the server afterwards |`

**`tests/run-all.ps1`** — `1b2a7. content` 블록 다음(C-18)

```powershell
# 1b2a8. web-scaffold (T091) — pnpm --filter @jt/web --fail-if-no-match exec vitest run --dir tests: apps/web T091 자기 시험(설정 · / 라우트 · 사전 · 토큰 ·
#        렌더 · 산출 모드 가드 · 생성 단계 · 경계 가드 — 네트워크 0). gateway.test.ts(T092까지 빨강) · bundle-budget.test.mjs(T093까지 빨강)는 돌지 않는다 —
#        T092 · T093이 범위를 넓힌다. apps/web/node_modules/next가 없으면 SKIP(T091 의존 설치 전). pnpm이 PATH에 없으면 FAIL 줄. 그 밖에는 exit 0 이면서
#        ANSI를 지운 요약 줄 'Tests  N passed (N)'(실패 · 건너뜀 0)이 있어야 PASS(1b2a7과 같은 규율).
if (-not (Test-Path 'apps/web/node_modules/next')) { Write-Host 'SKIP web-scaffold -- allowed (apps/web T091 dependencies not installed)' }
elseif (-not (Get-Command pnpm -ErrorAction SilentlyContinue)) { Check 'web-scaffold' $false 'pnpm not found on PATH' }
else {
    $o = pnpm --filter @jt/web --fail-if-no-match exec vitest run --dir tests 2>&1 | Out-String
    $c = $LASTEXITCODE
    Write-Host ($o.TrimEnd())
    $plain = $o -replace '\x1b\[[0-?]*[ -/]*[@-~]', ''
    Check 'web-scaffold' ($c -eq 0 -and $plain -match '(?m)^\s*Tests\s+(\d+) passed \(\1\)\s*$') "exit=$c; see web scaffold vitest output above"
}
```

### 4-3. 나중(그 과제와 함께)

| 시점 | 파일 | 고칠 것 |
|---|---|---|
| T092 | `apps/web/wrangler.jsonc` | vars `WEB_BFF_CLIENT_ID`(prod · preview — 값은 T080) · wc-7 · wc-8 기대 갱신(시험 먼저) |
| T092 | web.md:16 · bff-api.md:136(+ KR) | jose 근거 문구를 VD-T089-5 실측대로(C-16) |
| T092 | `contracts/bff-api.md` 「Worker · 환경」 로컬 행 · web.md 「Logging and masking」 | 로컬 비밀 = `.dev.vars`만 · `.env*` 금지 문구(OpenNext가 `.env*`를 Worker 번들 · 소스맵에 컴파일 — C-24 · 〔B-3〕 ④) |
| T092 | `apps/web/tsconfig.build.json` · 시험 형 검사 | gateway.ts가 생기면 TS2307 해소 · TS2348 23건(U-6) · 전체 형 검사 관문 여부 |
| T092 | hello · 로그인 UI · `apps/web/tests/page.test.tsx` pg-7 | 로그인 링크(`<a>` — 프리페치 대상 아님) · 로그아웃 조작 · 클라이언트 규약 ①–④ · `return_to` 인코딩(C-11) · CSRF 값 읽기(bff-api.md:24)를 표시 코드(pg-7 범위 — BFF · 게이트웨이 자리 밖 · D11 · 〔VA2-4〕)에 두면 pg-7에 읽기 도우미 한 곳만 예외로 둔다(시험 먼저 · 쿠키 쓰기 0 유지 — 〔VB-2〕) |
| T092 · T093 | `tests/run-all.ps1` `web-scaffold` | 범위 넓힘(gateway → 전체 `test`) |
| T093 | `ci.yml` web job | 순서(frozen → content vitest → 생성 → typecheck → eslint → web vitest → OpenNext build → bundle-budget + 콘텐츠 코드 가드 → Playwright site local `next start`) · job env = TE(C-23) · `.env*` 0 단언 가드(C-24) · 가드 metafile 경로 정정(`…/default/apps/web/handler.mjs.meta.json` — VD-T091-6) · middleware 번들 가드(〔B-12〕) · draft 바늘 가드 후보(〔B-4〕 ③) · eslint 의존 사전 해석(C-14) |
| T093 | `deploy-web.yml` · 배포 명령 | prod `--env=""` · preview `--env preview`(〔B-10〕) · 같은 TE env · `.env*` 가드 |
| T093 | `e2e/README.md`:19 · e2e.md:15 · :42(+ KR) | 「until T091」 서명이 끝났음을 반영(CI site job과 함께 — AGENTS.md:56은 T091에서 고쳤다) |
| T093 | `wrangler.jsonc` | `upload_source_maps` · `images.url_transformations` 결정(VD-T091-7 · 16) · DC-6 (b) 전환이 필요하면 그 변경 |
| SP-2 | `CdnImage` 첫 소비자 · hreflang · `metadataBase` · `globalNotFound` · slot 반응형 · CSP · 상세 페이지(AC5 본문) | §5-2 |
| `/finish` | report · CLAUDE.md(Active Technologies에 ADR 0011 · Next 16.4.6) · 학습 노트 · KR 미러 동기화(web_kr pending) | 〔91-1〕–〔91-23〕 |

## 5. 위험 · 인계

### 5-1. 받아들인 위험

1. **설치량**: 새 382 · node_modules +577 MiB(win32) · Linux x64 컨테이너 node_modules 808 MiB · store 802 MiB(〔I-2〕) · CI job마다 설치 시간 · 디스크가 는다. events-test는 job 상한 10분 안에 설치 + 시험이 끝나야 한다 — push 뒤 소요를 관찰한다(D16). `--filter` 설치는 events-test 방어 경로와 함께 T093이 본다(〔R2 C-11〕).
2. **Windows OpenNext 빌드 비보장**(#1394 — sharp는 miniflare의 정확 의존이라 뺄 수 없다 — 〔R2 A-2-6〕 · 최소 앱은 #1394와 다른 `Access is denied` · `styled-jsx` 해석 실패로 멈췄다 — 〔B-9〕): Linux 컨테이너가 권위다(ADR 0004:37). Windows는 1회 시도 결과만 기록한다(〔91-23〕). 이 PC의 Docker는 x86_64만이다(Docker Desktop arm64 binfmt 꺼짐 — T072 실측 · t090 VD-T090-2) → arm64 실행은 T093 CI 첫 실행.
3. **사전 해석 유효 창**: 11-30 19:44:32Z부터 전이 판이 바뀐다. ⓪-3 「숙성 창으로 설명되는 차이만」 규칙으로 받는다 — 새 이름 · 강등 · exotic · 새 설치 스크립트 이름은 멈춘다. 숙성 경계 ±15분에는 ⓪을 돌리지 않는다(D3).
4. **h-9는 실제 사이트에서 n = 0이 예상이다**(Nav `prefetch={false}` — C-13 · 〔91-20〕). 가드 하한이 없어 링크 꼴이 바뀌면 조용히 공허해질 수 있다 — 공허 방지는 탐침 사본(VD-T091-4)이고, 링크 꼴을 바꾸면 VD-T087-3을 다시 관찰한다. interception · OpenNext 라우팅 경로의 폭주는 탐침 사본의 미리보기(VD-T091-10)와, 배포된 Worker에서는 prod E2E(T095)에서만 드러난다 — preview는 Access 뒤라 자동 측정 대상이 아니다(e2e.md:39 · 〔VA-1〕). T093 VD-2 옵션 B 시험도 같은 가드로 프리페치 부작용을 판정한다(tasks.md:248).
5. **`html_handling: "none"` ↔ T093 VD-2 옵션 B**(HTML 자산화)가 부딪힌다(〔R2 C-4〕) — T093이 다른 꼴을 정해야 한다(인계).
6. **Workers Logs 쿼리**: DC-6 (a)는 스키마 키뿐이다 — 서버 동작은 T093 VD-T091-16에서 확인된다. 그때까지 BFF 라우트가 없어 callback 요청도 없다(T092 전). 무효면 (b)로 바꾼다.
7. **OpenNext Worker의 `/cdn-cgi/image` 개발용 핸들러**: Worker까지 온 `/cdn-cgi/image/<opts>/<절대 URL>`을 그대로 fetch한다(이미지 형식 · SVG 거부 — 〔R2 A-2-8〕). 1.20.19 `dist/cli/templates/images.js`:150–:167 주석은 「In production, the edge serves /cdn-cgi/image/ but requests sent through service bindings bypass the edge」라 적는다 — 이 구성은 service binding 0이다(〔I-7〕). 운영 엣지가 먼저 가로채는지는 미확인 → VD-T091-16(T093) · 보안 렌즈 관찰 항목. `/_next/image`는 IMAGES 0이면 원본을 돌려주고 remotePatterns 기본 `[]`다(〔R1 §4-1〕 덧붙임).
8. **T090 산출물 변경**(C-3): 조건부 exports · (조건부) `mdx.ts` 형 표기. content 398 · lock 0 · 형만으로 막는다. 조건 문자열을 새로 쓰는 번들러(다른 조건 이름)는 덮지 못한다 — 원천 가드 · T093 meta 가드가 남는다.
9. **순서 결합**: 형 검사 · 빌드 · 페이지 import가 생성 산출물에 기댄다 → 스크립트 사슬로만 부른다. 사슬 밖 `next build`는 산출이 없으면 JSON import 실패로, development · 표식 없는 산출이면 모드 가드로 닫힌 쪽이다(D8 · 〔B-4〕 — 실빌드에서 한 번 관찰한다 = VD-T091-19 · 〔VB-6〕).
10. **`compatibility_date`** 2026-08-04 → 2027-01-31부터 OpenNext 빌드 경고. CI가 빌드 stderr 0을 단언하면 그날 뒤 깨질 수 있다(경고 스트림 미확인 — 〔R1 §4-3〕 · ADR 0011 위험 수용).
11. **생성 디렉터리 교체 틈**(확인한 파일 지우기 → `rmdir` → rename): 빌드 시점 전용 · 동시 소비자 0이라 받아들인다. 그 틈에 남의 항목이 생기면 `rmdir`이 실패해 멈춘다(지우지 않는다).
12. **`site` exit 1이 T092까지 계속**된다(h-8 — 〔91-17〕). 합격선은 개수 · 사유 원문으로 판정한다.
13. **jose 미설치** 상태에서 `serverExternalPackages`가 없는 이름을 가리킨다(VD-T091-13 — 최소 앱은 경고만).
14. **TypeScript 5.9.3**은 2025-09 판이다. 6 · 7 이전은 typescript-eslint 범위(`<6.1.0`)와 JS API(가드 · 설정 판독은 이미 TS 무관 꼴)를 함께 본다(별도 결정).
15. **events importer 줄 변화**(vitest 접미) → events-test 방어 경로. CODEOWNERS는 여전히 미설정이다(ci.yml 머리 주석의 운영자 인계 그대로).
16. **CSP · 보안 헤더 0**(SP-1 페이지): 페이지는 정적이고 입력을 반영하지 않는다. CSP는 상세 본문 렌더(SP-2 — t090 §5-2)와 함께 정한다.
17. **사전 · 생성 JSON의 브라우저 청크 유입**: 사전 · 생성 JSON은 서버 컴포넌트만 import한다. `'use client'` 파일의 import는 bd-5가 막는다(〔A-19〕 = 〔B-14〕). 그 밖 경로(클라이언트 컴포넌트가 서버 컴포넌트 props로 큰 데이터를 받는 것 등)로 브라우저 청크가 커지는 것은 측정 대상이 아니다 — T093 번들 예산과 가드는 서버(Worker) 번들만 본다. 받아들인 위험으로만 둔다(비밀은 아님 — 크기 문제).
18. **외부 전송**: T091의 실행은 TE env로 텔레메트리 · 지표 · 배너 경로 업데이트 확인 · `cf.json` 받기를 끈다(C-23 — 뒤 둘은 소스 판독이 근거 · 효과는 CP-3 출력으로 관찰). wrangler의 조건부 업데이트 확인 세 경로(설정 미지 필드 경고 · 호환 날짜 대체 경고 · 예기치 못한 오류)는 env로 끄지 못한다 — 그 경고 · 오류가 없으면 서지 않고, CP-2는 `--network none`이 막는다(〔VB-11〕). 사용자가 PC에서 직접 돌리는 빌드 · 미리보기는 기본값(켜짐)이다 — 마감 보고에 알린다(〔91-21〕).
19. **`.env*` → Worker 번들**: OpenNext는 루트 · 앱의 `.env*` 값을 세 모드 모두 Worker 번들 · 소스맵에 컴파일한다(〔B-3〕). T091은 전제 0으로 막을 뿐이고, 로컬 `next dev`(T092) · 배포 job(T093)에서 실제 경로가 된다 — 가드를 넘긴다(C-24 · 〔91-22〕).
20. **원천 가드의 정규식 리터럴 판별**은 직전 의미 토큰 규칙이라 `)` · `}` 바로 뒤의 정규식(`if (x) /re/.test(y)` 꼴)을 나눗셈으로 읽는다(D9 ① · 〔VB-4〕). 드문 꼴이다 — 값 import는 ② 조건부 exports가, `'use server'`는 VD-T091-2(Server Action 0)가 빌드에서 다시 본다. `'use client'` 파일의 JSON import는 ①만 본다(17과 같은 크기 문제). JSX 텍스트(`//` · `/*` · 따옴표)는 파싱하지 않는다 — 받아들인 위험이다(예: `<p>a/*b</p>` 꼴 — 식별자 · `)` 뒤 텍스트의 `/*`는 블록 주석 시작으로 읽혀 다음 `*/`까지의 import를 놓칠 수 있고, `*/`가 없으면 파일 끝 상태로 위반이다(닫힌 쪽) · 〔VB2-1〕 · 〔VF-3〕).

### 5-2. 인계

- **T092**
  - BFF 라우트 7 · gateway.ts · Workers Secrets. 로그인 링크는 `<a>`(Link 프리페치 · RSC 요청 대상 아님 — h-9) · 로그아웃 조작 · 클라이언트 규약 ①–④(bff-api.md:41) · `return_to` = `encodeURIComponent(pathname + search + hash)`(:57)(C-11).
  - vars `WEB_BFF_CLIENT_ID`(T080 값) · `initOpenNextCloudflareForDev` / 어댑터 env 원천 VD-T092-2(`next start` · OpenNext preview — W-22 · 〔91-16〕) · jose 설치 + VD-T089-5 + web.md:16 · bff-api.md:136 문구(C-16).
  - 시험 형 검사: TS2307 해소 · TS2348 23건(U-6) · run-all 슬롯 범위.
  - **결정 1 실측 중 라우트가 필요한 것**(W-20 · 〔91-2〕): 16.4.5+ Route Handler 응답의 헤더 제거(`content-length` · `content-encoding` · `transfer-encoding`)가 릴레이 계약과 맞는지 · 압축(Worker 안 Next가 아니라 엣지 몫 — OpenNext `compress: false` · 〔R2 A-1-6〕) · upstream이 첫 청크 전에 실패하면 500인지(cf 1.20.19) · 비정규 `/api/*`가 같은 출처 308이고 upstream을 부르지 않는지.
  - **로컬 비밀 = `.dev.vars`만**(계약 bff-api.md:11 · OpenNext의 env 파일 컴파일 함수는 `.dev.vars`를 읽지 않는다) · `.env.local` 등 `.env*` 금지 문구(C-24 · 〔B-3〕 ④ · §4-3).
  - **pg-7(표시 코드 쿠키 · 저장소 0)과 CSRF 읽기**(〔VB-2〕): 로그아웃 조작은 `__Host-jt_csrf`를 브라우저에서 읽어 `x-csrf-token` 헤더로 보내야 한다(bff-api.md:24 — HttpOnly 아님). 그 읽기를 표시 코드(pg-7 범위 — 「`app/**` · `src/**` − {`app/api/**`, `src/lib/**`}」 ∪ 표시 lib 둘 · 〔VA2-4〕 · 〔VB2-4〕)에 두면 pg-7을 시험 먼저로 고쳐 읽기 도우미 한 곳만 예외로 둔다 · 쿠키 쓰기(`document.cookie =`) 0은 유지. BFF · 게이트웨이 자리(`app/api/**` · 표시 lib 둘을 뺀 `src/lib/**`)의 `cookies()`는 pg-7 범위 밖이다. 새 표시 코드는 `src/lib/` 밖에 둔다(이미지 lib 둘 예외 — D17 빌더 규칙).
  - Next · OpenNext · wrangler 실행은 TE env로(C-23).
- **T093**
  - CI web job 순서와 가드 경로(§4-3) · eslint(C-14 — typescript-eslint peer 확인) · `bundle-budget.mjs`(dry-run 크기 기록 VD-T091-7을 기준선으로 — **`wrangler versions upload --dry-run --outdir`** 쪽의 `--env=""` · `--env preview` 두 값 · 같으면 한 값 — 〔A-17〕 결정) · `startup_time_ms` 권위 값 · 소스맵.
  - **job env = TE**(`NEXT_TELEMETRY_DISABLED=1` · `WRANGLER_SEND_METRICS=false` · `WRANGLER_SEND_ERROR_REPORTS=false` · `WRANGLER_HIDE_BANNER=true` · `CLOUDFLARE_CF_FETCH_ENABLED=false` — GitHub Actions는 `CI=true`를 이미 둔다 · C-23 · 〔B-2〕).
  - **`.env*` 가드**: deploy · preview · CI web job에 `.env` · `.env.*`(`.env.example` 밖) 0 단언 · 빌드 시점 값은 vars · Secrets로만(C-24 · 〔B-3〕 ③).
  - **배포 명령**: prod도 `--env=""`(env가 둘인 설정에서 `--env` 없으면 「Multiple environments」 경고 — 〔B-10〕) · preview `--env preview`. `wrangler deploy`는 OpenNext 프로젝트에서 `opennextjs-cloudflare deploy`로 넘어간다(`--config` 없음 · dry-run 아님일 때) — static-assets 캐시 채우기(populateCache)는 OpenNext의 preview · deploy · upload에서만 돈다. OpenNext 명령 없이 올리면 프리렌더 캐시가 자산에 없다(〔R2 A-2-5〕).
  - preview 커스텀 도메인 apply는 Worker 생성 뒤(workers.tf:1–:6). `routes`가 없어 deploy가 「No targets deployed」만 찍을 수 있다(오류 아님 — 〔R2 A-3-7〕).
  - **#1454 판정**(W-20 · 〔91-2〕): preview 배포 직후 `/ko` `/en` `/ja`가 200이고 307 · 404가 0인지.
  - middleware 번들 가드(`.open-next/middleware/handler.mjs` 옆 metafile 0 — 미들웨어가 생기면 — 〔B-12〕) · draft 바늘 CI 가드 후보(VD-T091-6 (c) — 〔B-4〕 ③). D9 ③ 가드의 대상 · 바늘 · 양성 대조는 정정 노트 11(T091 실측 — metafile inputs만으로는 Turbopack 청크 안 모듈이 안 보인다).
  - VD-2 옵션 B ↔ `html_handling: "none"`(5-1 5) · VD-T091-16(DC-6 (a) 효과 · `/cdn-cgi/image` — 측정 항목 보탬 = 정정 노트 14) · 17. 폴백 중 두 구성 CPU p95는 T093이 아니라 T095다(tasks.md:253 · 〔VA2-5〕).
  - Linux CI site job(런처 Linux 판) · `site-red` 문구 정리(e2e/README.md · e2e.md) · VD-T091-12 arm64(CI 첫 실행) · events-test 소요(D16).
- **T095**
  - `JT_CONTENT_ROOT=<위반 픽스처>`로 `pnpm --filter @jt/web build` → 생성 exit 1 · next build 0(합격선 5 · VD-T091-11이 경로를 만든다) · prod hello 9 · CPU p95(페이지 GET · interception 폴백 중이면 두 구성 — tasks.md:253 · W-4 · 〔VA2-5〕).
  - **#1454 판정**(prod 배포 뒤 `/ko` `/en` `/ja` 200 · 307 · 404 0 — W-20).
  - **AC5 읽기**: tester의 「US5 AC1–AC5」 판정에서 AC5 = `/ja` 목록의 ko 항목 + 번역 없음 배지(h-5)다. 노트 열기 · ko 본문 표시는 SP-2(W-21 · 〔91-15〕).
- **T080**: `WEB_BFF_CLIENT_ID` 값(블루프린트 `!Env WEB_BFF_CLIENT_ID` — research.md:2397).
- **SP-2**: 상세 페이지 본문(html 조각 · CSP · AC5 「열면 ko 본문」) · `CdnImage` 첫 소비자 + VD-T089-6 · `metadataBase` · hreflang · `globalNotFound`(실험 키) · slot 반응형 · TypeScript 6 · 7 · vinext 추이(ADR 0004 위험 수용).
- **T091 뒤 관찰**: Renovate 첫 lockfile PR이 trustPolicy 아래 artifact 오류 없이 도는지(〔브리프 [33]〕 · Renovate store가 비면 잠긴 항목까지 다시 해석).
- **`/finish`**: 〔91-1〕–〔91-23〕 · CLAUDE.md(ADR 0011 · Next 16.4.6) · KR 미러(web_kr pending 두 항목 동기화).

### 5-3. 시점별 사용자 질문(한 번에 하나 — user-decision-style)

| 순서 · 시점 | 질문 | 상태 · 자료 |
|---|---|---|
| 1 · 설계 확정 전 | U-1 의존 설치 승인 | ✅ 2026-11-30 06:3xZ (A) — DC-5 |
| 2 · 설계 확정 전 | U-3 Workers Logs URL 쿼리 | ✅ 06:4xZ (a) — DC-6 |
| 3 · 설계 확정 전 | U-2 ADR 0011 대체 범위 | ✅ 06:5xZ (가) — DC-7 |
| 조건부 · ⓪ | U-4 신뢰 강등 · exotic · 새 이름 · 새 설치 스크립트 이름 · 숙성 창 밖 차이 | DC-3 · DC-5 · D3 ⓪-8 |
| 조건부 · ⑤ · ⑥ | U-7 typescript 6.0.3(VD-T091-1 실패 시) | C-1 |
| 조건부 · ⑥ | U-8 프리페치 헤더 값 · 상한 · 공허 방지(VD-T091-4 탐침 어긋남 — 요청 기록기 분포로 (a)–(c)를 가른다) | t086-design.md:781 · §0-2 · CP-4 0 |
| 조건부 · ⑥ | U-5 프리페치 폴백 둘 다 써도 가드 초과(VD-T091-10) | ADR 0011 |
| T092 착수 | U-6 `fake-upstream.ts:133` 형 고침(승인된 시험 도우미 수정) | C-2 |
| T091 마감 보고(알림 — 질문 아님) | C-3(T090 산출물 변경 · mdx.ts 고침 여부) · C-8(`WEB_BFF_CLIENT_ID` → T092) · C-11(로그인 UI → T092) · C-12(감싸개 소비자 0) · C-13(실제 사이트 프리페치 0) · C-23(T091 실행은 텔레메트리 끔 · **사용자가 PC에서 직접 돌리는 빌드는 기본값 켜짐** — `NEXT_TELEMETRY_DISABLED=1` 등으로 끌 수 있음) · C-24(`.env*` 금지 경로) · 계약 · 규칙 「T091 보정」 문장(〔91-18〕) · 〔91-n〕 목록 · VD 결과(Windows 빌드 · 크기 · 프리페치 n · startup) | §0-3 · §1-4 · §3 |

## 정정 노트

- 결정 1이 부른 「T091 설계 정정 노트」(문면 · plan 고정값과의 차이) = §0-4(W-n)다. 이 절은 과제가 닫힌 뒤 달라진 점을 덧붙이는 자리이고, 번호 n은 이 절의 번호다(t086 · t090 「정정 노트 n」과 같은 쓰임 — 〔A-24〕 ①).
- 1–7은 빌드 중 컨트롤러 결정(K-n · 2026-11-30 — 정본 기록 `.superpowers/t091/decisions-controller.md` 「빌드 중 컨트롤러 결정」 · build-notes 「T091」)이다: 1–5 = K-1–K-5 · 6 = K-7 · 7 = K-8 · 10–14 = K-9–K-13. K-6(빌더 도구 출력에 빌드 키가 한 번 나간 일 — 설계 변경 아님)은 build-notes 「과정 기록」에만 둔다. 8 · 9 · 15 · 16은 설계 예상 · 목록 · 변이 표 결과 정정이고, 17 · 18 = K-14 · K-15(실측 기록 · 인계) · 19 = 사용자 결정 U-8 (c) · 20 = 렌즈 C 변이 보강이다. 계약이 바뀐 것은 계약을 먼저 고쳤다(web.md:10 순서).

1. **(K-1) D13 cdn 판정**: 「origin이 정확히 `https://cdn.joshuatech.dev`」를 **문자열이 정확히 `https://cdn.joshuatech.dev/`로 시작**으로 닫는다. `URL.origin` 비교는 `blob:https://cdn.joshuatech.dev/…`를 통과시키고, 대문자 · `:443` · 사용자 정보 표기는 G14-2 왕복(`fallbackSrc(imageLoader(x)) === x.src`)을 깬다. 고정 사례 = il-5(D14 ② 표 밖 추가) · 계약 bff-api.md:100 「T091 보정」.
2. **(K-2) 루트 상대 닮은꼴**: D13 「루트 상대 경로는 그대로」를 `/`로 시작 · `//`로 시작하지 않음 · `\` · 공백 · C0 제어 · DEL 0 · WHATWG URL로 풀어도 같은 origin일 때만으로 닫는다(`/\host` · `/<탭>/host`는 브라우저가 다른 호스트로 푼다 — web.md:25 return_to와 같은 꼴). 고정 사례 = il-6(D14 ② 표 밖) · 계약 :100.
3. **(K-3) 이미지 경로 판정 하나**: 2의 규칙에 「풀어 낸 pathname이 `//`로 시작하지 않음」을 더하고(점 세그먼트 `/..//host` · `/%2e%2e//host`), cdn 원본의 경로 몫(`https://cdn.joshuatech.dev` 뒤)에도 같은 판정을 쓴다 — K-1 접두만으로는 `…dev//host` · `…dev/<탭>/host` · `…dev/\host`가 변환 URL 원본 세그먼트를 `//`로 시작하게 했다(Cloudflare가 그 꼴을 어떻게 읽는지는 미측정 — VD-T091-16과 같은 결). 이 판정은 이미지 전용이다 — 계약 :55의 「같은 origin 경로」 정의(퍼센트 디코딩 · 2,048자 상한 · T092 gateway export `isSameOriginPath`)와 다르다 · 섞어 읽지 않게 로더의 함수 이름도 그 이름을 쓰지 않는다(렌즈 A RA-4). 변환 URL의 원본 세그먼트는 WHATWG가 푼 경로라 `fallbackSrc` 왕복이 원문 문자열과 같은 것은 정규형 경로일 때뿐이다 — 점 세그먼트 · 퍼센트 인코딩되는 글자(비ASCII · `"`)는 같은 URL · 다른 문자열(RA-5 · G14-2는 정규형 경로만 단언한다). 고정 사례 = il-6 보강 · il-7(D14 ② 표 밖) · 계약 :100.
4. **(K-4) D11 export 목록**: `app/[lang]/layout.tsx`가 `export const viewport = { colorScheme: 'light dark' }`(Next Viewport API — `<meta name="color-scheme">`)를 더한다(pg-6 고정). D12 「`color-scheme: light dark`를 둬도 된다」를 둘 자리가 토큰 파일(`--jt-*` 선언만 — tk-1–3)에도 CSS Module(루트 셀렉터 없음)에도 없어서다 — 없으면 dark에서 sys 글자색이 흰 캔버스 위에 놓인다. 쿠키 0 · prefers-color-scheme만(web.md:35 그대로).
5. **(K-5) 합격선 10 부산물 목록**: 괄호 목록에 `apps/web/tsconfig.build.tsbuildinfo`가 빠졌다 — `typecheck`의 tsc가 D7 tsconfig `incremental: true` 때문에 만든다. C-6 `*.tsbuildinfo`가 무시하므로 「gitignore 자리뿐」은 그대로다(코드 변경 0).
6. **(K-7) D9 :630 말뭉치 문장**: 「R3 탐침 21건과 같은 꼴」은 꼴 목록이고 판정은 :621 판정표가 정본이다 — 「상대 경로로 `packages/content` 진입」은 `import type`이어도 금지(R3 탐침은 그 한 꼴을 허용으로 적었다 · web.md:14는 `@jt/content`에서의 `import type`만 허용). 21꼴 사본 대조 결과 = build-notes(⑦).
7. **(K-8) 합격선 5 · VD-T091-2 tsconfig diff**: 「빌드 뒤 `git diff --exit-code -- apps/web/tsconfig.json apps/web/tsconfig.build.json` = 0」은 두 파일이 커밋 전(untracked)인 동안 공허하다 — 빌더는 빌드 전후 sha256 대조로 보탰고, 컨트롤러가 커밋 ④ 직전 파일 이름 스테이징 뒤 빌드를 다시 돌려 그 명령을 실제로 본다.
8. **〔A-18〕 예상 정정**: typescript 5.9.3에서 C-3 ② 조건(`packages/content/src/mdx.ts` TS2345)이 실제로 관찰됐다(「관찰 0」 예상과 다름) — 설계가 정한 조건부 고침(호출 자리 형 표기 + `import type` 한 줄)을 조각 ⑤가 적용했다.
9. **§4-3 `/finish` 행 보탬**: `.specify/memory/product.md`:38 「ADR 0002–0010」 → 0002–0011(현재 상태 문서 — `/finish` · archive 때 함께 · 렌즈 A RA-6). T091 커밋에서는 고치지 않는다.
10. **(K-9) VD-T091-14 클라이언트 컴포넌트 몫**: CdnImage는 소비자 0이라 값 import를 심어도 모듈 그래프 밖이라 빌드가 통과한다(공허) → 소비자를 붙인 실측으로 판정한다. [app-client] 층은 `node-only.js`로 실패하지만, 클라이언트 컴포넌트 **SSR 층은 조건부 exports의 `default`로 풀려** 실제 로더를 묶으려다 Module not found(로더의 디렉터리 `new URL` 참조)로 실패한다 — 설계 의도 밖의 우연한 실패다. 꼴은 그대로 두고(SSR 조건을 `node-only.js`로 보내면 Node 생성기 · vitest가 쓰는 `default`가 깨진다 — 추론), 정본 방어선은 원천 가드(bd-1 — `'use client'` 파일 포함 값 import 금지 · bd-5)와 T093 ③(노트 11 — SSR 청크 포함)이다.
11. **(K-10 · 렌즈 B RB-3) D9 ③ 가드 — T093 인계**: OpenNext metafile inputs에는 esbuild 입력만 나오고 Turbopack이 묶은 청크 안 모듈은 따로 나오지 않는다(T091 실측) — inputs 판정만으로는 공허할 수 있다. T093 가드는 ① 대상 = `.next/server/app/**` · `.next/server/chunks/**`(`ssr/**` 포함) · `.open-next/server-functions/default/**` · dry-run outdir `worker.js` ② 바늘 = Turbopack 모듈 id `[project]/packages/content/` · `[project]/apps/web/node_modules/@jt/content/` + 문자열 `packages/content` · `node-only.js` · `@jt/content` · `getCollection` · `ContentValidationError` · `remark-gfm` · `rehype-slug` · `micromark` · `shiki` · `zod` + VD-T091-6 (a) 접두 12종 + metafile inputs `packages/content/` ③ 기준선 = T091 실측 0 ④ 양성 대조 = 사본에 값 import(클라이언트 컴포넌트 + 페이지 소비자 꼴 · namespace import)를 심어 바늘 ≥ 1을 한 번 본다 ⑤ SSR 층의 Module not found는 우연이라 가드의 근거로 세지 않는다.
12. **(K-11 · 렌즈 B RB-1) 이미지 경로 판정 보탬**: 풀어 낸 경로가 Cloudflare 예약 경로 `/cdn-cgi/`로 시작하면(대소문자 무관 — 중첩 변환) 루트 상대 · cdn 원본 모두 던지고, cdn 원본은 풀어 낸 경로의 첫 세그먼트에 `:`가 있어도 던진다(`…dev/https://host/…` — 변환 문서가 절대 URL 원본으로 읽는 꼴 · OpenNext 개발 이미지 핸들러도 같은 꼴을 흉내 낸다). 거짓 양성 0(`/cdn-cgi/`는 모든 존 호스트의 예약 경로 · R2 키 첫 세그먼트에 `:`를 둘 까닭이 없다) · 퍼센트 꼴은 노트 14. 계약 :100 · 시험 먼저 il-6 · il-7.
13. **(K-12 · 렌즈 B RB-2) 원천 가드 링크 경로**: 상대 지정자를 어휘적으로만 풀면 workspace 링크(`../../node_modules/@jt/content/…`)로 들어온 import가 packages/content 밖으로 판정된다(② 조건부 exports도 적용되지 않는다) → 지정자 경로에 `node_modules/@jt/content` 세그먼트가 있으면 packages/content 진입과 같이 금지한다(형 전용 포함 — 노트 6과 같은 결). bd-1 사례 · 시험 먼저.
14. **(K-13 · 렌즈 B RB-5) VD-T091-16 보탬(T093)**: (a) 존 이미지 변환 원본 설정(같은 존만 · any origin · 허용 목록)을 기록한다 (b) cdn 호스트에서 퍼센트 꼴(`%2F%2F` · `%5C` · `%09` · `https%3A%2F%2F` · `%63dn-cgi`)과 노트 12 꼴의 원본을 어디서 가져오는지 잰다 — 외부 대역은 같은 존의 공개 이미지로 쓰고 제3자 호스트는 부르지 않는다 (c) Cloudflare가 퍼센트 꼴을 풀어 읽으면 cdn 갈래에 `%2F` · `%5C` · `%2E` · `%3A` · 인코딩된 제어 문자 거부(web.md 프록시 선례) 또는 R2 키 허용 문자 목록을 더한다(K-2 양성 짝 `%5C` · `%2F%2F`를 함께 뒤집는다 — 시험 먼저) (d) Worker 호스트의 `/cdn-cgi/image/`가 OpenNext 개발용 이미지 핸들러(remotePatterns를 보지 않고 시간 제한 없이 리디렉션을 따라 fetch)에 닿으면 `.open-next/worker.js` 앞에 `/cdn-cgi/image/*`를 404로 답하는 진입 래퍼를 두고 사용자에게 알린다.
15. **D15 변이 표 결과 정정**: wm-36(「다른 호스트 허용(접미 일치)」 → G14-4)은 K-3 뒤 단일 지점 변이로는 동등이다 — K-3 경로 판정이 접두 경계 `/`를 함의한다(논리 + 차등 실행 5만여 입력 차이 0). 접미 속임 호스트를 끝까지 통과시키는 보강 변이는 G14-4가 잡는다. wm-65(줄 끝 규칙 삭제)는 D9 :636 끝 상태 규칙(문자열 · 정규식은 끝 상태에 들지 않는다) 때문에 bd-1 허용 사례로는 잡히지 않았다 — JSX 글 `'` 다음 줄 값 import 사례를 bd-1 금지 말뭉치에 더해 잡는다(렌즈 C 전 고침).
16. **VD-T091-17 예상 정정**: OpenNext preview의 페이지 `cache-control`은 예상(`public, max-age=0, s-maxage=31536000, must-revalidate` — 〔R2 A-1-12〕)이 아니라 interception 켬 = `s-maxage=31536000, stale-while-revalidate=2592000` · 끔 = `s-maxage=31536000`(next start와 같음)이었다. `/` 302는 `no-store` 그대로. VD-2 옵션 A 판단은 이 실측으로 한다(T093).
17. **(K-14) VD-T091-10 실측 — 폴백 순서**: 폭주(30초 10 초과) 0이라 폴백은 적용하지 않았다. 반복 하나((`/ko`, `1`, `/_tree`)×3)가 「`/` 302 링크 + interception 켬」에서만 났고 `optimisticRouting: false`(①)로는 남고 interception 끔(②)으로 사라졌다 — 원인 = interception 경로(#1334 꼴 · 트리거 = 리디렉트 링크). 기본 프리페치 Link로 `/` 같은 리디렉트 링크를 두게 되면 ②를 먼저 본다(ADR 0011 「원인을 못 가르면 ① → ②」보다 이 실측이 앞선다 — T093 · SP-2).
18. **(K-15) h-9 계수 해석**: site의 계수기(Playwright `request.headers()`)는 리디렉트 hop의 라우터 헤더를 보지 않는다(추론 — 진단 기록기 · 서버 307 hop). 302 링크 프리페치 1건이 서버에서는 요청 셋(302 · 307 · 200)이어도 n은 1이다 — 가드는 브라우저가 낸 프리페치 요청 수이지 Worker 호출 수(과금 셈)가 아니다(T093 가드 해석 · U-8 자료).
19. **U-8 (c) 사용자 결정(2026-12-01) = (A) 그대로 두고 기록**: 기본 Link만 둔 탐침 페이지(링크 4)가 next start 7 · preview(interception 켬) 9 · 끔 7로 가드 10에 가까웠다(16.4.6 기본 Link 하나 = 프리페치 2건 — `/_tree` + `__PAGE__` 세그먼트). 승인된 T087 시험(`e2e/lib/site-probe.ts`)은 바꾸지 않는다. 기본 Link가 5개 이상이면 상한을 넘으므로, SP-2에서 목록 · 상세에 기본 프리페치 Link를 둘 때 실측으로 상한 · 셈 단위를 다시 정한다(가드는 실패하는 쪽으로 닫혀 있어 그때 h-9가 먼저 알린다).
20. **렌즈 C RC-1 — 줄 끝 규칙의 정규식 몫**: wm-65를 문자열 몫 · 정규식 몫으로 나누면 정규식 몫만 지운 변이가 bd-1–bd-5를 지나 살아남았다(동등 아님). D9 :633 직전 토큰 규칙상 후위 `++` · `--` 뒤의 `/`는 정규식 시작으로 읽히고(JS에서는 나눗셈), 줄 끝 규칙이 없으면 그 「정규식」이 다음 줄 지정자 안의 `/`까지 삼켜 값 import를 놓친다 → bd-1 금지 말뭉치에 「후위 `++` 뒤 `/` 다음 줄 import」 사례를 더했다(사본 변이로 빨강 1회). D9 :637 「남는 모호함」에 더할 한 줄: `++` · `--` 뒤 `/`는 정규식으로 읽힌다 — 줄 끝 규칙이 그 줄로 묶어 다음 줄을 가리지 않는다(같은 줄 뒤쪽 코드는 가릴 수 있다 — 받아들인 위험 · ② · ③이 덮는다).

## 부록 A. r0 → r1 대응표

r0 = `.superpowers/t091/design/design-r0.md`(1174줄 · sha256 `ef301fc7…`) · 결정 정본 = 결정 문서 「비판 r0 처리」. 「비고」에 결정과 다르게 한 것 · 결정 밖에서 더한 것의 까닭을 적는다.

| id | 결정 요지 | r1 자리 | 비고 |
|---|---|---|---|
| A-1 | 결정 1의 T091 실측 셋을 필수 합격선으로(판정 = 돌렸고 기록) · D14 ⑥ · §3 · 합격선 한 꼴 · ADR prefetch 문장 = 필수 측정 | §1-1 합격선 6 · 7 · 11 · D17 tick(1–11) · §3 CP · VD-T091-4 · 5 · 8 · 9 · 10 · 14 · 17 · 18 「언제 · 누가」 · D14 ⑥ · C-17 · W-20 · ADR 0011 「prefetch 가드」 | 컨트롤러 메모대로 OpenNext 몫은 컨트롤러가 Linux 컨테이너에서 돈다(빌더 0) |
| A-2 | 그 밖 오류 줄 = t090 꼴 그대로 · code 덧붙임 · 〔91-10〕 삭제 · gc-6 `^content-gen: error Error$` | C-5 · D8 「그 밖 예외」 · gc-6 · wm-53 · 〔91-10〕(비움) · D18 t090 행 | 〔B-5〕도 해소(D8 끝 줄 — 두 OS 같은 줄) |
| A-3 | 결정 1 실측 이관 기록 | W-20 · 〔91-2〕 · §5-2 T092 · T093 · T095 · §3 대응 표 · §1-5 | — |
| A-4 | bff-api.md:3 · web.md:14(+ web_kr) 「T091 보정」 | §4-1 · §4-2(:3 · :14 · web_kr 첫 줄) · 〔91-7〕 · 〔91-18〕 · D18 · D10 주석 | — |
| A-5 | AC5 읽기 | W-21 · 〔91-15〕 · D18 · §5-2 T095 · §1-1 | — |
| A-6 | ADR 「판 고정」 = next · cf · wrangler <⓪ 판>만 + 정본 한 줄 · ADR 커밋은 ⓪ 뒤 | §4-2 ADR 「판 고정」 · 작성 메모 · D17 커밋 ③ · C-15 | — |
| A-7 | 폴백을 원인으로 고름(① optimisticRouting · ② interception off · ① → ② · U-5) | ADR 0011 「폭주 시 폴백」 · VD-T091-10 · CP-4 4 · U-5 | — |
| A-8 | Nav `prefetch={false}` · VD-T087-3은 탐침 · 합격선 6 = 실제 n 기록 + 탐침 n ≥ 1 | C-13 · D11 Nav · cp-3 · wm-52 · 합격선 6의 7.(프리페치 판정) · VD-T091-4 · CP-4 · 〔91-20〕 · §5-1 4 · ADR 「prefetch 가드」 · D18 | Next 16.4.6 Link 소스로 `prefetch={false}` = 프리페치 0을 판독했다(C-13 근거) |
| A-9 | VD-T092-2 → T092 기록 | W-22 · 〔91-16〕 · C-9 · §5-2 T092 · §1-5 | — |
| A-10 | VD-T091-4 어긋남 = t086 단계 → 조건부 U-8 | §0-2 U-8 · VD-T091-4 · D18 · §5-3 | — |
| A-11 | C-22 유지 + bff-api.md:100 보정 · G14 충돌 확인 · :97 한 줄은 r1 판단 | C-22 · C-7 · D13 · D18 · §4-2(:100 · :97) · 〔91-18〕 | :97 문장을 넣었다 — T093 Cache Rule 판단 자료이고 계약이 정본이다. G14 충돌 0은 실측(gateway.test.ts:2602–:2646) |
| A-12 | U-1 (B) 대가에 「결정 1 · 2의 T091 측정을 T093으로 = 결정 변경」 | §0-1 질문 기록(U-1) | U-1은 (A)로 정해져 기록으로만 남겼다 |
| A-13 | 「0004와의 관계」 = 「lean 구성은 0004 그대로이되 두 문구의 읽는 법은 위 단락」 | ADR 0011 「ADR 0004와의 관계」 | — |
| A-14 | §0-4에 spec.md:466 · :452 · SC-008 · AGENTS.md:6(+KR)은 커밋 ④ · CLAUDE.md는 /finish | W-14 · W-16 · W-23 · §4-1 AGENTS 행 · §4-2 · §4-1 「고치지 않는 것」 · §4-3 /finish | — |
| A-15 | D18에 FR-031 읽기 행 | D18 FR-031 행 · C-12 · 〔91-14〕 | — |
| A-16 | AGENTS.md:56(+KR) 커밋 ④ · h-8 예상 `[product]` 〔91-n〕 | §4-1 · §4-2 :56 · 〔91-17〕 · §1-2 · §1-3 · D18 reach 행 | e2e.md:15 · e2e/README.md:19는 T093(§4-3) |
| A-17 | dry-run `versions upload` · `deploy` 둘 다 · T093 기준선 = versions upload(`--env=""` · `--env preview`) | VD-T091-7 · 합격선 7 · CP-2 3 · C-17 · §5-2 T093 | — |
| A-18 | `mdx.ts:481` 고침은 5.9.3에서 TS2345가 관찰될 때만 | C-3 ② · D7 · ty-1 · 〔91-8〕 · D1 · D2 | — |
| A-19 | §5-1 17 정정 + bd `'use client'` 사례 | §5-1 17 · bd-5 · wm-56 · D9 · C-4 · D10 · D13 | = B-14 |
| A-20 | Considered Options (A) 문구 | ADR 0011 Considered Options (A) · (D) | — |
| A-21 | pnpm 판은 각주 · B-13 기록 참조 | W-1 각주 ¹ | — |
| A-22 | wc-7 계약 문구 그대로 | wc-7 | — |
| A-23 | §1-1 Edge에 :212 | §1-1 표 | — |
| A-24 | ① §0-4 접두 W-n · 끝 절 한 줄 ② D16 ③ README 메모 일치 ④ ADR 근거 주석에 질문 3 | §0-4 W-n · 「정정 노트」 절 · D16 · §4-1 = §4-2 README 문구 · ADR 0011 근거 주석 | — |
| A-25 | W-12에 「주석에 옮기지 않는다 — 사실 미확인(VD-T089-5)」 | W-12 · C-16 · D4 | — |
| B-1 | 소유한 디렉터리만 지움(소유 표식 + 산출 이름 부분집합 · 그 밖 exit 2 · lstat 링크 거부) · gc-5 산출 이름 · gc-11 · wm-49 · 표식은 B-4와 한 파일 | C-5 · D8 「소유 판정」 · 「표식」 · 「원자성 · 지우기」 · D2 · gc-5 · gc-9 · gc-10 · gc-11 · wm-49 · wm-57 · 〔91-19〕 · §5-1 11 | 표식 이름 = `_content-gen.json`(앞 `_` — 산출 이름 정규식 밖). 결정의 「부분집합」 규칙 그대로(빈 디렉터리 · 표식 없는 산출 이름만도 진행) — 표식이 있으면 꼴을 본다. 지우기는 확인한 파일 `unlink` + 옵션 없는 `rmdir`(재귀 삭제 0)로 구현 방향을 정했다 |
| B-2 | 모든 Next · OpenNext · wrangler 실행에 env 셋(컨테이너 `CI=1`) · D1 문구 · 합격선 10 · T093 인계 · 사용자 PC 기본값 알림 | C-23 · D1 · D17 빌더 규칙 · CP · 합격선 4–7 · 10 · §5-2 T093 · 〔91-21〕 · §5-1 18 · §5-3 | **결정 밖에서 더한 것**: TE에 `WRANGLER_HIDE_BANNER=true` · `CLOUDFLARE_CF_FETCH_ENABLED=false`를 더하고, 컨테이너 빌드 단계를 `--network none`으로 돈다. 까닭: wrangler 4.168.0의 업데이트 확인(레지스트리 GET · 임시 디렉터리 캐시 쓰기)은 배너를 끌 때만 꺼지고 `CI=1`로는 꺼지지 않으며, `wrangler dev`의 Miniflare가 `cf.json`을 받는다(r1 소스 판독 — C-23 근거). 결정의 뜻(「레지스트리(⓪) 밖 외부 전송 0 — env로 끈다」)을 채우려는 보강이다 |
| B-3 | OpenNext build · preview · dry-run 전 `.env*` 0 · VD-6 `next-env.mjs` 키 0 · T093 · T092 인계 | C-24 · CP-0 · 합격선 7 · VD-T091-6 (b) · §5-2 T092 · T093 · §4-3 · 〔91-22〕 · §5-1 19 | 사본은 `git ls-files --exclude-standard`라 gitignore된 `.env*`가 처음부터 안 든다 — 이름 확인은 저장소 작업 트리와 사본 둘 다 |
| B-4 | 생성기 모드 표식 + `notes.ts`가 production인데 표식이 아니면 던짐(시험 먼저 + 변이) · VD-6 바늘 보강 · T093 CI 가드 후보 | C-5 · D8 · `src/content/artifact-mode.ts` · D2 · nt-1–nt-3 · gc-3 · wm-50 · wm-58 · VD-T091-6 (c) · §5-2 T093 · 〔91-19〕 · §5-1 9 | 가드는 순수 함수 파일로 떼어 시험이 생성 JSON 없이 돌게 했다 |
| B-5 | A-2로 해소 | gc-6 · D8 끝 줄 | — |
| B-6 | 실제 노트 사례 = ⊇ {001, 002} · 수는 같은 시험 프로세스 독립 계산 · stdout 정규식 · 정확 수는 픽스처 root만 | gc-2 · gc-8 · gc-3(픽스처 정확 수) | gc-2의 「en · ja 항목 `lang` = ko」 같은 실제 노트 고정도 독립 계산 깊은 같음으로 바꿨다 |
| B-7 | wm-18 킬러 = rt-2 · cp-3 = `vi.mock('next/link')` 표식 정확히 3(+ `prefetch={false}`) · pg-1 = 페이지 전체 slug별 정확히 1 · gc-2 = `data` 깊은 같음 | rt-2 · cp-3 · pg-1 · gc-2 · D15 wm-18 · 29 · 31 · 32 · 33 · 43 | — |
| B-8 | 합격선 6 서버 수명 절차 · `pnpm build` 직후 그 산출로만 · OpenNext는 e2e 뒤 또는 컨테이너 | 합격선 6의 1.–6. · D17 빌더 규칙 · CP-5(작업 트리 `.next` 불변) · D7 `start` 메모 | — |
| B-9 | VD-5 = Windows 결과 기록 · VD-8 · 9 · 10은 처음부터 컨테이너 · 빌더 OpenNext 0 | VD-T091-5 · 8 · 9 · 10 · CP-3 · CP-4 · CP-5 · C-17 · D17 · 〔91-23〕 · §5-1 2 | — |
| B-10 | dry-run `--env=""` · `--env preview` · build-notes엔 `bundle_size` 수만 · T093 인계(prod `--env=""`) | VD-T091-7 · 합격선 7 · 10 · CP-2 3 · CP-6 · D17 tick · §5-2 T093 · §4-3 | — |
| B-11 | ⓪-2 「Ignored build scripts」 0 · ⓪-3 4 설치 스크립트 이름 집합 · 숙성 경계 ±15분 | D3 ⓪-2 · ⓪-3 4 · 「숙성 경계 ±15분 규칙」 · 합격선 1 · U-4 | — |
| B-12 | 원천 가드 범위 = apps/web 소스 전체 − 제외 · 문자열 속 `//` 말뭉치 · T093 middleware 가드 | C-4 · D9 ① · ③ · bd-1 · bd-2 · wm-54 · wm-55 · §5-2 T093 · §4-3 | — |
| B-13 | 합격선 4 = 전체 tsc 오류 파일 집합 ⊆ T089 두 자리 · T091 파일 0 | 합격선 4 · C-2 · D7 | — |
| B-14 | = A-19 | bd-5 · §5-1 17 | — |
| B-15 | 자식 env 허용 목록 | C-20 · D8 끝 줄 · D14 공통 · gc-7 | — |
| B-16 | pk-3 = ⓪ 산출 회귀 고정 사례(+ 빨강 1회) · gc 명시 timeout + 소요 기록 | pk-3 · wm-51 · §1-2 · D15 공허 · D14 공통 · C-20 · 합격선 3 | 빨강은 변이 사본(wm-51)으로 관찰한다 |
| I-1 | ⓪ 재현(바이트 동일) | D3 「시점」 · 사전 해석 표 · ⓪-3 | 14:25Z 전 ⓪이면 E(T) = 승인본 |
| I-2 | Linux x64 `--ignore-scripts` 설치 · 바이너리 동작 · 디스크 | VD-T091-12(x64 해소 · arm64 T093) · D16 push 뒤 관찰 줄 · D3 크기 · §5-1 1 | — |
| I-3 | 컨테이너 OpenNext 빌드(경로 표 · metafile 경로 · dry-run 크기) | D9 ③ 경로 확인 · VD-T091-5 · 6 · 7 · 13 사전 확인 · D4 | — |
| I-4 | TS 5.9.3 형 검사 · tsconfig diff 0 | C-1 · VD-T091-1 · 2 사전 양성 · D7 | U-7 가능성은 낮다 |
| I-5 | `next start` 응답(302 상대 · vary · Set-Cookie 0 등) | VD-T091-3 사전 확인 · D10 · C-7 · §4-2 :97 문장(「`Vary`에 든다」) · D11 404 | — |
| I-6 | vitest 실현성(설정 동적 import · `next/link` 렌더 · `notFound()` digest) | VD-T091-15 · oc-1 · pg-5 · D5 · C-20 | — |
| I-7 | `/cdn-cgi/image` 개발 핸들러 주석(service binding 우회) | §5-1 7 · VD-T091-16 | — |
| I-8 | U-3 (c) 대가 정확화(PKCE + `client_secret_post`) | §0-1 질문 기록(U-3) · §4-2 :127 | U-3은 (a)로 정해졌다 |
| I-9 | wrangler.jsonc 판독(미지 필드 경고 0) | D6 · C-8 · W-5 · wc-* 근거 | — |

## 부록 B. r1 → r2 대응표

r1 = `.superpowers/t091/design/design-r1.md`(1344줄 · sha256 `1f5ecae9…`) · 검증 = `.superpowers/t091/reviews/verify-A-r1.md`(**revise** — HIGH 0 · MEDIUM 1 · LOW 3 · NIT 7) · `verify-B-r1.md`(**approve** — HIGH 0 · MEDIUM 0 · LOW 7 · NIT 7) · 결정 정본 = 결정 문서 「사용자 결정」 1–7 · 「비판 r0 처리」. 모든 행이 사용자 결정 1–7을 바꾸지 않는다. 「비고」에 검증이 권한 방향과 다르게 한 것의 까닭을 적는다.

| id | 처리 | r2 자리 | 비고 |
|---|---|---|---|
| VA-1(MEDIUM) | 고침 | ADR 0011 「prefetch 가드」 셋째 하위 항목 · 같은 절 「재활성」 문장 · ADR 작성 메모(잴 자리 대조) · §5-1 4 | 가드 = `next start`(로컬 T091 · CI T093). T091 = 실제 사이트와 탐침 사본을 `next start` · 로컬 OpenNext 미리보기에서 한 번. 배포된 Worker = prod E2E(T095). preview = Access 뒤 자동 측정 대상 아님(e2e.md:39). T093 VD-2 옵션 B도 이 가드로 판정(tasks.md:248). 폴백 중 CPU p95 = prod(T095 — tasks.md:253) |
| VA-2(LOW) | 고침 | §4-2 web.md :43 덧붙임 + 메모 한 줄 | 「the effect is to be confirmed in T093, VD-T091-16 — if it has none, invocation logs are turned off instead」 — DC-6 · 계약 :127 · web_kr과 같은 「확인 전」 뜻 |
| VA-3(LOW) | 고침 | W-23 · §4-1 data-model.md 행 · §4-2 data-model.md :254 문장 · 〔91-18〕 · D1 「바꾸지 않는 것」 · D17 커밋 ④ · ⑧ | W-23의 「ADR 0011이 기록」을 지웠다(ADR 본문은 SC-008을 말하지 않는다). data-model.md는 불변 목록(specs.md — spec · plan · tasks) 밖이고 같은 파일에 「T090 보정」 선례가 있어 ADR 지적의 두 갈래 가운데 「T091 보정」 한 문장을 택했다 |
| VA-4(LOW) | 고침 | D17 조각 표 「계약 선적용」 행 · 커밋 목록 ③ 뒤 줄 · 빌더 지시문 절 · D1 「바꾸는 것」 · §4-1(`<날짜>` 규칙 · bff-api.md · web.md 행) · §4-2 bff-api.md 머리 · 〔91-18〕 · 리뷰 렌즈 A | 〔A-4〕 · 〔A-11〕 · DC-6의 문장 · 범위는 그대로이고 적는 시점만 조각 ① 전으로 당겼다(작업 트리만 · 커밋 ④). web_kr · AGENTS · data-model.md · run-all은 ⑧ |
| VA-5(NIT) | 고침 | D10 로케일 | 「mdx.ts:46 · index.ts:10」(HEAD schema.ts:18은 `COLLECTIONS`) |
| VA-6(NIT) | 고침 | D8 끝 둘째 bullet | `lstat` 값의 근거를 〔VP-1〕 실측(Windows ENOENT · Linux ENOTDIR)으로 바꾸고 〔B-5〕가 잰 범위를 적었다. Windows 갈래는 「임시 디렉터리를 만드는 단계(ENOENT 또는 EEXIST — 이름은 `Error`)」로 정확히 했다 |
| VA-7(NIT) | 고침 | ADR 0011 Context 넷째 bullet · 「설정 귀결」 · 작성 메모(출처 귀속) | (a) 「plan A1 · `.claude/rules/web.md` · contracts/bff-api.md 그대로」 (b) 「1.20.19는 … 요구하고 Next 빌드를 시작하기 전에 멈춘다」 + build.js 링크(:58 `ensureAssetsConfig` → :68 앱 빌드 — r1 증거 사본에서 확인). D6 wrangler.jsonc 주석의 「1.20.16+」는 ADR 밖 코드 주석이고 브리프 [8](반박 검증 통과)이 근거라 그대로 둔다 |
| VA-8(NIT) | 고침 | §0-2 U-8 「생기는 때」 (b) · 질문 칸 · VD-T091-4 「어긋나면」 · §5-3 U-8 행 | 프리페치 요청 자체가 0 → 탐침 링크 꼴 재확인 → 그래도 0이면 U-8 (b)(질문 = h-9 공허 방지 수단) |
| VA-9(NIT) | 고침 | D6 첫 bullet · wrangler.jsonc 주석 · DC-6 · §0-1 U-3 기록 · 〔91-3〕 · VD-T091-16 · §4-2 :127 | `observability.logs.invocation_logs: false`(스키마 발췌 :27 · :59–:74) |
| VA-10(NIT) | 고침 | D14 ⑥ · D17 ⑥ 행 | ⑥ 목록에서 VD-T091-15를 뺐다(= ④ 빌더). 빌더 지시문의 「빌더 몫 VD(1 · 2 · 3 · 15 · 18)」은 몫의 목록이라 그대로 |
| VA-11(NIT) | 고침 | §1-4 머리 | 「알림」 행(〔91-6〕 · 〔91-7〕 · 〔91-12〕)은 report의 편차가 아니라 알림 · 〔91-10〕은 빈 행 |
| VA 판정 표 A-17 비고 | 고침 | VD-T091-7 「어긋나면」 · §5-2 T093 | 결정 A-17 문면(「T093 기준선 = versions upload 쪽 — `--env=""` · `--env preview`」)대로 두 값(같으면 한 값). r1은 `--env=""` 하나로 좁혀 적었다 |
| VB-1(LOW) | 고침 | 합격선 7 · CP-2 머리 · 1–9 · CP-3 머리 · VD-T091-6 (c) · 9 · 18 · 리뷰 렌즈 C | `/w` = 기본 root 빌드만. 5 (c) · 6 · 7 · 9는 사본의 사본. CP-2 8 · CP-3 앞에 확인 한 줄(`.open-next/worker.js` 실재 · 직전 OpenNext 빌드 = 기본 root) |
| VB-2(LOW) | 고침 | pg-7 · D11 「쿠키 · 저장소」 · D18 Set-Cookie 행 · §4-3 T092 행 · §5-2 T092 | pg-7 범위 = 표시 코드(`app/[lang]/**` · `app/route.ts` · `src/design/**` · `src/content/**` · `src/i18n/**`) + 스캔 수 하한 · 양성 짝. T092가 CSRF 읽기를 표시 코드에 두면 읽기 도우미 한 곳만 예외(시험 먼저 · 쿠키 쓰기 0 유지) — 검증이 권한 두 갈래를 함께 썼다 |
| VB-3(LOW) | 고침 | gc-2 | 독립 계산의 `root` 명시(`<repo>/content` — loader.ts:364 기본 root와 같은 자리) |
| VB-4(LOW) | 고침 | C-4 · D9 ① 표 새 행 · 표 머리 · 「주석 제거기 규칙」 · 말뭉치 · bd-1 · wm-59 · §5-1 20 | 직전 의미 토큰 규칙 · 끝 상태 위반 · 남는 모호함은 §5-1 20에 받아들인 위험으로. 검증이 함께 권한 「설치된 TS 5.9.3 스캐너」는 C-4(정규식 스캐너 · TS 판 무관 — TS 7에는 JS API가 없다)와 어긋나 택하지 않았다 |
| VB-5(LOW) | 고침 | CP-4 0(요청 기록기 — 새) · 1–4 · 합격선 6.7 · VD-T091-4 · 10 · U-8 · D15 공허 · D18 프리페치 행 · C-17 · D14 ⑥ · D17 ⑥ · 리뷰 렌즈 C | 저장소 밖 스크래치 스크립트(설치된 Playwright · 저장소 쓰기 0) · (경로, 두 헤더 값, `rsc` 유무)별 수만 · 「반복」 = 같은 조 30초 안 2회 이상 · 폴백 원인(#100431 꼴 · #1334 꼴)은 분포로 가른다 |
| VB-6(LOW) | 고침(일부는 기록으로) | VD-T091-19(새) · CP-2 9 · 합격선 7 · C-17 · §5-1 9 · 리뷰 렌즈 B | 자리는 CP-2(컨트롤러 · 사본의 사본)로 정했다 — 빌더 작업 트리의 `.next`를 흔들지 않는다. 검증이 덧붙인 「실패 뒤 `.next` draft 바늘 0」은 단언하지 않고 수만 기록한다 — 프리렌더 전 컴파일이 생성 JSON을 서버 청크에 넣을 수 있어(추론) 거짓 빨강이 되고, 실패한 빌드는 배포 경로가 아니다(OpenNext는 앱 빌드 실패에서 멈춘다 — 〔VP-4〕) |
| VB-7(LOW) | 고침 | gc-12(새) · C-20 · D8 끝 bullet · wm-60 · D15 공허 | 도우미 = 부모 env를 인자로 받는 순수 함수. 무작위 바늘 이름이 어떤 거부 목록 꼴이든 죽인다 |
| VB-8(NIT) | 고침 | C-4 · D9 ① 표(두 행) · 3겹 표 ① 행 · 말뭉치 · bd-5 · wm-63 | `'use client'` · `"use client"` 둘 다 |
| VB-9(NIT) | 고침 | gc-10 | `\brm(Sync)?\s*\(` · `promises\.rm\b` — `platform(` · `transform(` · `rmdirSync(`에 걸리지 않는다 |
| VB-10(NIT) | 고침 | D8 「인자」 · 「소유 판정」 · gc-1 · gc-11 (b') · (e') · wm-61 · wm-64 · D18 t090 행 | ① 표식 = `JSON.parse` 값으로 비교(키 둘 · 공백 · 키 순서 무관) · JSON이 아님(앞 BOM 포함) = 거부(exit 2 · usage) ② `--out` 많아야 한 번 · 값 필수 · 빈 값 · `--` 시작 = usage |
| VB-11(NIT) | 고침 | C-23(본문 · 근거) · D1 네트워크 · CP-3 · §5-1 18 | 「배너 경로는 env로 끈다 — 조건부 세 경로는 CP-2 `--network none`이 막고, CP-3 · CP-5는 그 경고 · 오류가 0이면 시도도 0」. 부록 A B-2 행의 r1 문구는 이력이라 그대로 둔다 |
| VB-12(NIT) | 고침 | CP-2 4 · VD-T091-8 | `wrangler check startup --args="--env=" --outfile <tmp>/startup-<i>.cpuprofile`(〔VP-3〕 오프라인 exit 0) |
| VB-13(NIT) | 고침 | D14 공통 · C-20 | 자식 `timeout: 60_000`(mdx.test.ts:128 선례) · stdin `ignore` · 사례 timeout = 60 s × 그 사례의 자식 실행 수 + 15 s |
| VB-14(NIT) | 고침 | D15 wm-61 · wm-62 · 동등 후보 줄 | wm-62(재귀 `rmSync`)는 행동 사례로는 잡히지 않는다(소유가 확인된 디렉터리의 끝 상태가 같다) — 정적 gc-10만 죽인다고 기록 |

## 부록 C. r2 → 확정 대응표(컨트롤러 확정 보정 · 2026-11-30)

r2 = `.superpowers/t091/design/design-r2.md`(1409줄 · sha256 `fafbf156…`) · 재검증 = `.superpowers/t091/reviews/verify-A-r2.md`(**approve** — HIGH 0 · MEDIUM 0 · LOW 1 · NIT 6) · `verify-B-r2.md`(**approve** — HIGH 0 · MEDIUM 0 · LOW 1 · NIT 3) · 결정 정본 = 결정 문서 「검증 r1 · r2 결과」 → 「확정 보정 결정」(11건 전부 받음). 「확정본 자리」의 줄은 이 문서의 줄이다. 「비고」에 같은 사실을 맞춘 다른 자리와 결정 문면에 더한 것의 까닭을 적는다.

모든 행이 사용자 결정 1–7을 바꾸지 않는다 · 부록 A · B는 이력이라 고치지 않았다.

| id | 심각도 | 결정 요지 | 확정본 자리(절 · 줄) | 비고 |
|---|---|---|---|---|
| VA2-1 | LOW | 갈래 (a): D15 변이 사본 = `mutants/<id>/{apps/web,content/study}`(+ 필요하면 `packages/content` — t090:941 꼴) · gc-2 root는 r2 그대로 · 변이 전 무변이 사본에서 해당 시험 파일 초록 1회(기준선 — 실패면 그 사본의 변이 결과를 쓰지 않는다) | D15 변이(:843 · :844) · 리뷰 렌즈 C(:962) | gc-2(:811)의 root 문구는 바꾸지 않았다. 렌즈 C에 기준선을 더한 것은 같은 사실의 목록 맞춤이다 |
| VA2-2 | NIT | 선적용 날짜는 bff-api.md 문장만(web.md 영어는 기존 꼴 「(T091)」 · 날짜 없음) · 확인 = 이 단계 전후 `git status --short` 차이 = 그 두 파일 | §4-1 머리(:1082) · D17 「계약 선적용」 행(:939) · D17 ⑧ 행(:943) | ⑧ 행의 「`<날짜>`를 커밋 날짜로 맞춘다」도 bff-api.md로 좁혔다(같은 사실) |
| VA2-3 | NIT | VD-T091-4 「어긋나면」 첫머리 = 「탐침 n = 0이거나 기록기에 `'1'` 밖 값이 있으면」 | VD-T091-4(:1035) | (a) 갈래 문구도 「값이 `'1'`이 아닌 프리페치 요청이 있음」으로 맞췄다 — n ≥ 1이면서 값이 섞인 경우를 덮고, U-8 (a) 「생기는 때」(§0-2)와 같은 뜻이다 |
| VA2-4 | NIT | pg-7 범위 = 여집합 꼴 「`app/**` · `src/**` − {`app/api/**`, `src/lib/**`}」 ∪ 표시 lib 둘 → T091 뒤 스캔 수 16 · 이름 「BFF · 게이트웨이 자리(`app/api/**` · 표시 lib 둘을 뺀 `src/lib/**`)」 · 빌더 규칙 「새 표시 코드는 `src/lib/` 밖(이미지 lib 둘 예외)」 · 하한 · 기존 필수 파일 둘 · T092 예외 문장은 그대로 · 필수 파일에 `src/lib/image-fallback.ts`를 더함(되넣기 확인 — 확정 작업 지시 · 〔VF-4〕로 결정 문서에 반영) | pg-7(:801) · D11 「쿠키 · 저장소」(:695) · D17 빌더 규칙(:957) · D18 Set-Cookie 행(:994) · §4-3 T092 행(:1249) · §5-2 T092(:1291) | **VB2-4와 같은 고침**(결정 표 「VA2-4 + VB2-4」 한 행). 하한 ≥ 10을 그대로 둔 까닭: 하한은 범위가 통째로 비는 잘못(glob · 경로 오류)을 잡는 용도다. 되넣기 누락(16 → 14)은 하한을 넘으므로 필수 파일 `image-fallback.ts`가 잡는다(〔VF-4〕) |
| VA2-5 | NIT | 폴백 중 두 구성 CPU p95 = T095(tasks.md:253) · ADR 그대로 | W-4(:122) · W-20(:138) · 〔91-2〕(:211) · 브리프 대응 표(:1063) · §5-2 T093(:1301) · 같은 뜻 자리 §1-1 표(:151) · §5-2 T095(:1304) | ADR 「재활성」(:1159)과 작성 메모(:1176)는 이미 T095라 그대로다 |
| VA2-6 | NIT | CP-4 0에 e2e.md launcher · listener 규칙(:15 · :31 · :32)과 기록기의 관계 한 줄 | CP-4 0(:1022) | 기록 조는 CP-4 0의 정의와 같은 꼴(경로, 두 헤더 값, `rsc` 유무)로 적었다 — 결정 문면 「(경로, 헤더 값)」을 풀어 쓴 것이다 |
| VA2-7 | NIT | D17 커밋 ③ = §4-2 초안 + `<⓪ 설치 판>` 치환 · 그 밖 diff 0(컨트롤러가 커밋 전 대조) · 리뷰 렌즈 A의 ADR 항목은 그 대조 확인 | D17 커밋 ③(:967) · 리뷰 렌즈 A(:960) · ADR 작성 메모(:1173) | 작성 메모에도 같은 대조를 적었다(같은 사실) |
| VB2-1 | LOW | 주석 제거기 규칙 두 줄(줄 끝 규칙 · JSX 닫는 태그) · 말뭉치 JSX 사례(허용 — 닫는 태그 하나뿐인 컴포넌트 · JSX 텍스트의 `'`) · §5-1 20 받아들인 위험 · 변이 「줄 끝 규칙 없음」 → bd-1(JSX 사례) · bd-2 | D9 ① 주석 제거기 규칙(:632 · :633) · 판정 표 JSX 행(:622) · 말뭉치(:628) · bd-1(:822) · wm-65(:913) · §5-1 20(:1281) · 요약 C-4(:93) · 리뷰 렌즈 B(:961) | 파일 끝 규칙(:634)의 괄호를 줄 끝 규칙에 맞췄다(줄을 넘는 상태 = 블록 주석 · 템플릿). 남는 모호함(:635)에 JSX 텍스트 한 줄을 더했다 |
| VB2-2 | NIT | gc-10 「`rmdir(Sync)?` 호출의 인자는 하나」(:819의 정규식에 맞는 곳 0) · gc-4 둘째 실행 · gc-11 (e) · (e') 자식 stderr `''` · 변이 `rmdirSync(T, { recursive: true })` → gc-10 · gc-4 | gc-10(:819) · gc-4(:813) · gc-11(:820) · wm-66(:914) · D15 공허(:839) · 동등 후보(:917) | gc-10에 「인자 안의 쉼표(`join(a, b)` 등)도 걸리므로 경로는 변수로 넘긴다」를 덧붙였다 — 같은 정규식의 귀결이다 |
| VB2-3 | NIT | gc-1에 `--mode production --out --bogus` → exit 2 · cwd에 `--bogus` 0 + 변이(`--` 시작 검사 뺌) · gc-2 표식 = 파싱 값(키 둘) · 바이트 = D8 쓰기 꼴 | gc-1(:810) · gc-2(:811) · wm-67(:915) · D8 「인자」(:586) | D8 「어긋나면」 목록에 `--`로 시작하는 값을 더했다(같은 사실) |
| VB2-4 | NIT | pg-7 범위를 여집합 꼴로 적는다 | = VA2-4 자리 | **VA2-4와 같은 고침**(결정 표 한 행) |

**확정본 대조 검증(〔VF-n〕) 처리** — `.superpowers/t091/reviews/verify-final.md`(**approve** — HIGH 0 · MEDIUM 0 · LOW 1 · NIT 5). 결정 정본 = 결정 문서 「확정본 대조 검증」(6건 전부 받음 · 컨트롤러가 직접 고침 · 사용자 결정 변경 0).

| id | 심각도 | 결정 요지 | 확정본 자리 | 비고 |
|---|---|---|---|---|
| VF-1 | LOW | 생성기 끝내기 = `process.exitCode` + 자연 종료 · `process.exit(` 0(gc-10 정적 판정에 더함 — t090 `schema.ts`:399 선례) · wm-66 기록에 gc-4 FAIL 여부를 따로 적는다 | D8 「끝내기」 행 · gc-10 · wm-66 킬러 칸 · D15 동등 후보 줄 | 경고는 `nextTick`으로 나가므로 즉시 exit면 stderr `''` 단언이 공허해진다(〔VFP-2〕). 자연 종료가 안 되면 멈춰 보고(우회 0) |
| VF-2 | NIT | 허용 말뭉치에 「닫는 태그 뒤 같은 줄 JSX 주석 속 `@jt/content` 언급」 · 새 변이 wm-68(JSX 닫는 태그 규칙 없음) → bd-1 · wm-65 킬러 = bd-1(JSX 텍스트 `'` 사례) | D9 ① 판정 표 JSX 행 · 말뭉치 · bd-1 · wm-65 · wm-68 | 규칙 ②를 가르는 사례 · 변이가 생겼다 |
| VF-3 | NIT | §5-1 20 · 남는 모호함의 예를 실제 위험 꼴 `<p>a/*b</p>`(식별자 · `)` 뒤 `/*`)로 바꾼다 | D9 ① 「남는 모호함」 · §5-1 20 | `<code>/api/*</code>`는 정규식 리터럴로 닫혀 가리지 않는다고 함께 적었다 |
| VF-4 | NIT | 필수 파일 `image-fallback.ts` 추가를 받아들이고 결정 문서 VA2-4 행에 남긴다 · 하한 ≥ 10을 둔 까닭을 적는다 | 부록 C VA2-4 행 | 결정 요지 칸에 기존 필수 파일 둘 · 추가 하나를 함께 적었다 |
| VF-5 | NIT | VD-T091-4 「어긋나면」을 ①(머리 조건 → (a) · (b))과 ②(머리와 무관 — (c) · 실제 사이트 n > 0)로 나눈다 | VD-T091-4 | — |
| VF-6 | NIT | D15 변이 줄의 「r2 그대로」(개정 이력 표기) → 「gc-2 문면」 | D15 변이 첫 bullet | 빌더 지시문에 드는 본문에서 이력 표기를 뺐다 |
