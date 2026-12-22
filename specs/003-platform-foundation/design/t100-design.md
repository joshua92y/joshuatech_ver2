# T100 설계(초안 r1): Sentry — identity-admin DSN 시드 블록 · 스모크 명령 `sentry_smoke` · web 클라이언트 전용 `@sentry/nextjs` · CI 소스맵 업로드 → US7 AC3(`sentry-1` PASS)

- **상태**
  - **초안 r1(2026-12-17) — 사용자 결정 U-1–U-8 대기. 결정 칸(§0-2)은 비워 둔다.** 이 판은 브리프 §10 (A)의 1(설계 초안)과 6(gitops 읽기 확인 — §2-4)에 독립 리뷰 지적 3건(경과 3)을 반영한 결과다. 사용자 결정에 매인 설계는 권고안을 전제로 적고, 그 문장 · 행 · 절에 〔U-n (x) 전제〕 표식을 단다 — 절 머리의 표식은 그 절 전체를 덮고, §0-3 표는 「매인 결정」 칸이 표식이다. 답이 권고와 다르면 ① §0-2 「이 답에 매인 것」 칸의 자리 목록과 ② `U-n` 전문 검색(표식 · 「매인 결정」 칸 · 조건 문장이 모두 걸린다)으로 다시 쓸 곳을 찾는다 — 표식만 믿지 않는다.
  - 경과
    1. 사전 조사 → 브리프 `.superpowers/t100/research/brief.md`(2026-12-16 · 리뷰 반영 r1 같은 날 · 686줄)
    2. 초안 r0(2026-12-17 · 설계 트랙 · 623줄 · sha256 `b9ef25af…`): 저장소 쓰기 = 이 파일 하나 · gitops = 공유 클론 `origin/main`을 `git show` · `git log`로 읽기만(fetch 0 · worktree 0) · 외부 호출 0(Vault · 클러스터 · Sentry · GitHub · 레지스트리)
    3. 독립 리뷰(r0 — high 1 · medium 2 · 셋 다 받음) → 이 판 r1(같은 날 · 같은 읽기 규칙 · 외부 호출 0)
       - ① identity-admin 이미지 경로: `sentry_smoke`는 새 코드라 main 발행 → dev bump → prod 승격 뒤에야 클러스터에서 돈다. U-8 신설 · §5 L0 · LP · C-9 · §1-1 · §2-4 결론 · U-3 근거 · §1-6 T115 · t086 D15-8 행 · R-23 · R-24 · 〔100-9〕. 리뷰가 낸 순서(승격까지 마친 뒤 시드 · 스모크)는 「dev 확인(L1) 뒤 승격(LP)」으로 다듬어 받았다(GitOps 승격 관문 — §9).
       - ② env별 도착 판정: `sentry-1`은 environment를 거르지 않아 L2의 증거가 못 된다. C-17(`sentry-2`) · 합격선 4 · L1 · L2 · VD-T100-11 · 12 · R-21 · R-25 · D5 프로젝트 번호 대조를 기본으로(C-18).
       - ③ 결정 표식 전수: 이 머리 규칙 · 표식 보강 · §0-2 「이 답에 매인 것」 자리 목록.
       - 검사: 스크래치 검사 스크립트(문서 위생 재실행 + 세 지적의 불변식) — 고치기 전 빨강을 본 뒤 고쳐 초록.
    4. (다음) 사용자 결정(§0-2 「여쭙는 순서」 — 한 번에 하나) → 결정 칸 채움 · 〔… 전제〕 표시 정리 → 비판 · 검증 → 확정 → 커밋 ①(컨트롤러)
  - 과제가 닫힌 뒤에는 고치지 않는다(`.claude/rules/specs.md` design 규칙). 달라진 점은 끝의 「정정 노트」 절에 덧붙인다.
- **입력**
  - 브리프. 인용은 〔브리프 §3.2〕 · 〔브리프 §7.1 U-7〕 꼴이다. 브리프는 자료이고, 저장소 · 승인 문서와 다르면 저장소가 이긴다(대조 = §0-5). 브리프가 패키지 원문 · 레지스트리 · 로컬 산출로 확인한 동작은 「브리프 실측」으로 인용한다 — 이 초안은 다시 재지 않았다.
  - 저장소 정본(이 초안이 HEAD에서 다시 읽어 줄을 확인한 것): tasks.md:274 · :279 · spec.md:162 · :248 · :270 · :275 · :289 · :349 · plan.md:139 · :151 · data-model.md:178 · contracts(pod-template.md:83 · :115–:117 · identity-admin-api.md:143 · bff-api.md:130–:131 · :135 · gitops-repo.md:43 · :182 · :244 · network-policy.md:114 · hostnames-and-access.md:79) · research.md:3576–:3588 · :3889–:3890 · build-notes.md:3381 · :3386 · :3561–:3564 · :3731 · :6316–:6338 · t073-design.md:1248–:1261 · 코드 · 시험 · 런북(§2). r1이 보탠 것: build-notes.md:5125 · :5218 · :5746 · gitops-repo.md:87 · :88 · :91 · :93 · :94 · :102 · :359 · t074-design.md:690 · :719–:726 · t086-design.md:751 · :785 · :952 · :1262–:1265 · bootstrap.md:575–:586 · .github/workflows/publish-pod.yml:73–:81 · tests/platform/observability.tests.ps1:693–:701 · :996–:997 · tasks.md:339 · `git diff --stat origin/main..HEAD`(identity-admin · django-common).
  - gitops 공유 클론의 `origin/main`(§2-4 — 읽은 방법과 한계 포함).
  - 선례: `design/t091-design.md` · `design/t092-design.md`(web — OpenNext 권위 = Linux 컨테이너 · TE env · `.env*` 0) · `design/t098-blocks/` · `t099-blocks/` · `t080-blocks/` · `t075-blocks/`(시드 블록 꼴) · build-notes 「T096 관측 검사」(`sentry-1`).
- **기준**
  - 모노레포 HEAD `a269089`(브랜치 `003-platform-foundation` · r0을 쓰기 전 작업 트리 깨끗). 이 문서의 모노레포 줄 번호는 모두 HEAD 실물이다. r1 시점의 작업 트리에는 같은 회차 다른 트랙의 변경이 있다(계약 둘 수정 · 미추적 새 파일 `sentry_smoke` · 서버 번들 가드 · 시드 블록). 이 판은 「`sentry_smoke`가 아직 어느 커밋에도 없다」는 사실에만 그것을 쓴다.
  - gitops `origin/main` = `cb3ba13`(2026-11-20 17:26 KST 커밋). 로컬 추적 ref의 마지막 fetch도 같은 날 17:26:48 KST다(`git log -g`). **그 뒤 머지된 gitops PR은 이 초안이 보지 못했다**(C-10 · 위험 R-18).
  - Node 24 · pnpm 10.34.9 · `minimumReleaseAge: 4320`(pnpm-workspace.yaml:10) · `blockExoticSubdeps: true`(:15) · `trustPolicy: no-downgrade`(:21) · next 16.4.6 · @opennextjs/cloudflare 1.20.19 · wrangler 4.168.0(apps/web/package.json · ADR 0011) · sentry-sdk 2.74.0(identity-admin lock — django-common 범위 `>=2.73,<3` = packages/django-common/pyproject.toml:32).
  - 작성 시각 r0 2026-12-17T02:56Z(11:56 KST) · r1 같은 날 03:54Z(12:54 KST).
- **표기**
  - U-n = 사용자 결정(§0-2) · C-n = 컨트롤러 결정(§0-3) · W-n = 문면 · plan과의 차이 기록(§0-4) · VD-T100-n = 검증 후 결정(§7) · 위험 R-n(§8) · 〔100-n〕 = report 편차 후보(§1-5).
  - (A) · (B) · (C) = 브리프 §10의 세 묶음 — (A) 결정 0 · (B) U-1 · U-7 답 뒤 · (C) U-2 · U-3 · U-4 답 뒤. 라이브 회차 L0 · L1 · LP · L2(§5)는 U-8 답 뒤다.
  - 「확인」 = 이 초안이 저장소 · gitops 원문을 읽어 확인한 것 · 「브리프 실측」 = 위 입력 설명 · 「추론」 = 실측 전 판단(VD로 넘긴다).
  - 시험 id: `sn-n`(web Sentry) · `sg-n`(서버 번들 가드) · `wf-n`(deploy-web 정적 — T093 뒤) · `ss-n`(`sentry_smoke`) · `sb-n`(시드 블록 하네스 — 이 초안이 붙인 접두) · `rb-1`(런북 시험 보정) · `s2-n`(`sentry-2` 짝 하네스 — C-17). 기존 시험 `pk-n` · `nc-n` · `bd-n`(T091) · `sentry-1`(T096). `sentry-2` = T100이 `observability.tests.ps1`에 더할 선택 단언(C-17).
  - `<gitops>` = gitops 공유 클론 · `<env>` = `dev` 또는 `prod` · `<sha>` = 커밋 해시.
- **과제 문면**(tasks.md:274 그대로)
  > 「Sentry: 프로젝트 `identity-admin`(DSN → `kv/{env}/sentry/identity-admin` → ExternalSecret; 서버 SDK는 **`send_default_pii=False`** + **`before_send`에서 `authorization`·`cookie`·`x-authentik-signature` 헤더 제거**(T071))·`web`(클라이언트 전용 `instrumentation-client.ts`, `tracesSampleRate 0.1`, `enableLogs false`, replay onError + **`maskAllText: true`**; `withSentryConfig` 소스맵 업로드는 CI **`SENTRY_AUTH_TOKEN`(GitHub Environment `production` 시크릿 — PR·프리뷰 job에서는 노출되지 않는다)**) — 서버 SDK 미포함으로 bundle-budget 영향 0 확인, 보존 30일(Developer 기본)」
- **규약**
  - 시험 먼저(헌법 II): 바뀐 불변식은 시험을 먼저 고쳐 올바른 이유의 빨강을 본 뒤 구현한다. T091 시험(pk · nc · bd)은 지우지 않고 새 불변식으로 고친다(§5).
  - 승인된 spec · plan · tasks 문면은 고치지 않는다(tick과 VD 결과 한 줄만). 어긋나면 W-n · 〔100-n〕 · 사용자 질문으로 적는다.
  - 계약이 정본이다. 행동을 정하는 계약 문장은 빌드 전에 먼저 적는다(「T100 보정 <날짜>」 표식). **이 초안은 계약을 고치지 않는다**(같은 회차의 다른 트랙 몫 — §3 D10).
  - 값 0: DSN · 토큰 값은 이 문서 · 시험 · 기록 어디에도 싣지 않는다. 시험의 DSN은 실행 중에 만든 꼴만 맞는 가짜다. 라이브 호출은 사용자 동석 회차(§5 L0 · L1 · LP · L2 · L3 · L4)에서만 한다.
  - T093(CI · 배포) · T094(도메인 전환) · T095(web E2E) · T102(US7 E2E)의 일은 끌어오지 않는다(§1-6).

## 0. 이어받은 결정 · 열린 결정

### 0-1. 이어받은 결정(바꾸지 않는다)

| 결정 | 내용 | 근거 | 이 설계에서 |
|---|---|---|---|
| research D8 | Sentry = 오류 전용 · Developer(Free) org 1 · 프로젝트 2. Django는 트레이스 0(OTel → Tempo). web은 클라이언트 전용 + `tracesSampleRate 0.1` · `enableLogs: false` · replay onError 1.0(세션 0) | research.md:3576–:3581 | D3 · D6 |
| research D9 | Next 서버 SDK 0(`sentry.server.config` · `sentry.edge.config` · `instrumentation.ts` 생성 안 함) · `withSentryConfig`는 소스맵 업로드 전용(CI `SENTRY_AUTH_TOKEN`) · `tunnelRoute` 미사용. 남은 미확인 둘(래퍼의 서버 스텁 영향 · Next 16 지원 — :3889–:3890)은 브리프 §3.2 · §8이 닫는다 | research.md:3583–:3588 | D6–D8 · U-7 |
| 계약 bff-api | 클라이언트 Sentry = 브라우저 측만 · replay `maskAllText: true` · `tracesSampleRate 0.1` · 서버 SDK 없음(:131) · 서버 번들 금지 목록에 `@sentry/nextjs` 서버 측(:135) · 마스킹 금지 값(:130) | bff-api.md:130–:135 | D6 · D8 · sn-4 |
| 규칙 web.md | 같은 금지(:15) · Sentry 이벤트에도 자격 값 금지(:44) · `.env` · `.env.*` 파일 금지 — OpenNext가 값을 Worker 번들 · 소스맵에 넣는다(:45) | `.claude/rules/web.md` | D6 · D7(`.env.sentry-build-plugin` 금지 — 루트 `.gitignore:43–:44`가 이미 무시) · D9 |
| T071 서버 SDK | `configure_sentry()` — 예외만 · 헤더 허용 목록 5 · `request_id` 태그 · release `<pod>@<APP_GIT_SHA>` · `send_default_pii` 생략(= False) · DSN이 비면 끔 · web 프로세스만(wsgi) | pod-template.md:83 · identity-admin-api.md:143 · observability.py:826–:992 · identity_admin/wsgi.py:18–:21 | §2-2 · D3 · D4 |
| T075 시드 | `kv/{dev,prod}/sentry/identity-admin` = `{"dsn": ""}` v1(2026-11-20 · `-cas=0`) · 실값은 T100 | data-model.md:178 · bootstrap.md:2171 | D5(W는 `-cas=<현재 판>`) |
| T073 D28 | US7 AC3 「의도적 예외」 = 운영 코드의 고의 500 경로 0. 권고 = 관리 명령 `sentry_smoke`(합성 요청 → RequestIdMiddleware → handler500 → `request_id` 태그 · 시험 전용 urlconf는 그 프로세스에서만) | t073-design.md:1257–:1261 · build-notes.md:3381 | D4 · U-3 |
| T096 `sentry-1` | 최근 24 h 이벤트 ≥ 1 · 그중 비어 있지 않은 `request_id` 태그 ≥ 1 · 기본 org `joshtech` · project `joshtech-admin` · API `https://sentry.io/` · 지금 `[gate] until T100`. **environment를 거르지 않는다** — 목록 조회에 `statsPeriod=24h`만 붙는다(:996–:997) | tests/platform/observability.tests.ps1:41 · :152–:156 · :693–:701 · :993–:999 · build-notes.md:6333–:6334 | §1 합격선 · L1 · L2 · C-17(env별 판정은 `sentry-2`) |
| 이름 예외 | Sentry 프로젝트 실명 `joshtech-admin`(django) · `joshuatech-web`(javascript-nextjs). 과제의 `identity-admin` · `web` 표기는 이 실명으로 읽는다(사용자 결정 2026-09-02) | bootstrap.md:39–:40 | W-1 |
| FR-032 | prod 배포 job만 Environment `production`(main만 · 승인자 없음 · 환경 시크릿에 `SENTRY_AUTH_TOKEN`). 프리뷰 job은 Environment 밖 | spec.md:275 | D9 · U-4 |
| ADR 0011 | web 판 고정. 그 밖 의존 판의 정본 = package.json · lock. 판 규칙 2(숙성 3일 · trustPolicy · exotic) · 규칙 3(예외는 정확 판 + 근거 + 사용자 결정) · 폭주 폴백 1 `experimental.optimisticRouting: false` | ADR 0011 「Decision Outcome」(:40 규칙 3) | C-1 · U-6 · C-5 보정 |
| t091 · t092 web 규율 | OpenNext · wrangler 권위 = Linux 컨테이너(빌더 Windows 실행 0 — t091 C-17) · TE env(C-23) · `.env*` 0 전제(C-24) · 자식 env 허용 목록(C-20) | t091:107 · :110 · :113 · :114 | D7 측정 · D8 · §5 |
| 14일 채택 원칙 | 새 판은 발행 14일 뒤에 들인다 — 통합 · 머지 시각에 건다 | content/tmp/003-t074/2026-11-17.md:18 · t080-design.md:126 | §4 · C-1 |
| 진행 원칙 | 완성 먼저(판 올림 · 정비는 뒤로 — 보안 관문은 생략 안 함) · 설계 세부는 프로덕션 기준 조사 → 권고대로 진행 · 사용자 결정은 한 번에 하나 · 표로 | t091 §5-3 · t092 §5-3과 같다 | §0-2 순서 · §0-3 |

### 0-2. 사용자 결정(지금 여쭐 것 — 결정 칸은 비워 둔다)

결정 칸은 답을 받은 뒤 컨트롤러가 채운다. 「이 답에 매인 것」이 그 답 전에는 빌드하지 않는 범위다.

| # | 질문 | 선택지 | 권고 | 결정 | 이 답에 매인 것 | 되돌림 비용 |
|---|---|---|---|---|---|---|
| U-1 | 웹 SDK 주판 | (a) v11 `@sentry/nextjs` 11.23.0 / (b) v10 10.78.0 | **(a)** | **(a)**(2026-12-17 사용자 — 전이 의존 14일 미달은 `minimumReleaseAge 20160`으로 한 번 해석해 0으로) | (B) 전부 — `dataCollection` · `@sentry/nextjs/config` import · `enableLogs` 편차 · sn 기대값 · VD-T100-4의 판(판단 자료 — 둘 다 잰다). 자리: C-1 · C-2 · C-3 · W-4 · 〔100-2〕 · D1 (B) 행 · D2(package.json · next.config 줄) · D6 전체 · D7 전체 · D9(플러그인 CLI 줄) · D10 bff-api 행 · §4 권고 행 · §5 sn-1 · sn-2 · sn-3 · sn-5 · R-1 · R-2 · R-5 · §9 (B) | 설치 전이면 0. 설치 뒤 (a) → (b)는 import 경로 · 옵션 이름 · 시험 기대값을 다시 쓴다 |
| U-2 | identity-admin DSN 구성 | (a) 같은 프로젝트 · env별 키 2개 / (b) 키 1개 공유 / (c) prod만(dev 끔) | **(a)** | **(a) env별 키 2개**(2026-12-17 사용자 — 처음 (b) 키 1개 공유로 답했다가 「env 따로 해도 무료면 따로」로 바꿈. 무료(Developer) 플랜에서 같은 프로젝트에 두 번째 client key를 만들 수 있는지는 공식 문서가 정하지 않는다(키별 rate limit만 Business 이상) → **VD-T100-13**: 운영자 작업 1에서 Client Keys 화면의 「새 키」로 확인 · 안 되면 폴백 = dev 전용 프로젝트(Developer 플랜 프로젝트 무제한 — sentry.io/pricing) · 그 경우 sentry-1 · C-17 대상 프로젝트를 그때 고친다) | 블록 W의 교차 env 판정 · 프로젝트 번호 대조 ② · dev 시드 여부 · secret-rotation identity-admin DSN 행. 자리: 합격선 1 · D3 1 · D5 W 2 · §5 sb-w · L1 · §6 1 · 5 · D10 secret-rotation 행 · C-8 · C-18 | 키 폐기 → 새 키 시드(회전 절차 한 번) |
| U-3 | 의도적 예외 수단 · 실행자 | (a) `sentry_smoke` 관리 명령 + 운영자 `kubectl exec` / (b) 같은 명령을 gitops 검사 Job(`platform-tests` · jt-dev)으로 / (c) 같은 명령을 dev PostSync 훅으로(배포마다 1건) | **(a)** | **(a) 운영자 `kubectl exec`**(2026-12-21 사용자) | gitops 사람 PR 여부 · T102 일정(「24 h 안 dev 스모크」). **명령 구현과 이미지 반영(U-8)은 매이지 않는다**(세 선택지가 같은 명령 · 같은 이미지를 쓴다). 자리: C-9 · §1-1 · §2-4 결론 · 합격선 3 · D1 「바꾸지 않는 것」 · D2 `<gitops>` 줄 · D4 실행 · §5 L1 · L2 · §6 6 · R-11 · §9 (C) · §1-6 T102 행 | (b) · (c)는 gitops 사람 PR 1회 + 넓은 env 묶음 · (b)는 bump마다 검사 Job의 digest를 사람 PR로 맞춘다(아래 근거). 이미지 bump · 승격(U-8)은 세 선택지 공통 |
| U-4 | 웹 DSN 보관 · 주입 | (a) GitHub Environment `production` 변수 / (b) Environment 비밀 / (c) 저장소 커밋 | **(a)** | **(a) GitHub Environment 변수만**(2026-12-21 사용자 — 「Vault 원본 + 블록이 변수 갱신」 · 「T084 뒤 CI가 Vault 직접 읽기」와 견준 뒤 고름: Vault 사본 없음 · CI에 Vault를 열지 않음 · 회전 = 변수 교체 + 재배포) | deploy job build 스텝 env · wf 시험 · secret-rotation web DSN 행. 자리: C-6 · D6 `dsn` 행 · D9 전체 · D10 secret-rotation 행 · §5 wf 세부 · §6 2 | 변수 ↔ 비밀 옮김 = 설정 한 번 + 재배포 |
| U-5 | Sentry 개인정보 설정 묶음 | 항목마다 켬 · 끔: IP 저장 끔 · web Allowed Domains = apex · Inbound Filters 4종 · 기본 스크러버 유지 | **전부 켬** | **전부 켬**(2026-12-21 컨트롤러 — 사용자 답이 아니라 2026-12-08 원칙 「설계 세부는 프로덕션 기준 권고대로 진행」에 따른 진행 · 사용자에게 알림 · 설정은 운영자 작업 4에서 사용자가 직접 하므로 그때 항목별로 바꿀 수 있다) | 운영자 작업 4. 자리: §6 4 · R-6 · R-8 | UI 토글 |
| U-7 | 과제 문면 「서버 SDK 미포함으로 bundle-budget 영향 0 확인」을 무엇으로 판정하나 | (a) SDK 코드 0 + 예산 통과 + 차이 설명(`withSentryConfig` 그대로 — §5 판정 1–3) / (b) `withSentryConfig` 없이: 기본 설정 `productionBrowserSourceMaps: true` + CI 스크립트가 Sentry CLI로 `.next/static`에 debug ID 주입 · 업로드 · 맵 삭제(D7 ⑤는 0 · ⑥ · ⑦은 남음 · 승인 문면 편차) / (c) 바이트 차이 0 — 고를 수 없음(기록용) | **(a)** | **(a)**(2026-12-17 사용자) | 래핑 여부 = `next.config.ts` 꼴 · 가드의 음성 짝 · 측정 판정. 자리: C-4 · C-5 · W-5 · 〔100-3〕 · 합격선 6 · D1 (B) 행 · D2 next.config 줄 · D7 전체 · D9 · §5 「T091 시험의 처리」 · sn-2 · sn-5 · 판정 1–3 · VD-T100-2 · R-4 · R-22 · §9 (B) | (a) → (b)는 next.config와 CI 스크립트를 다시 짠다 |
| U-8 | identity-admin 변경(`sentry_smoke`)을 dev · prod 이미지에 싣는 main 발행 — build-notes.md:5125 재질문(UD-1 「T074 한정」 뒤 첫 identity-admin 반영 지점) | (a) 단계 통합 · T100 한정(T074 D17 꼴 — 과제 경계 · CI 초록 · merge commit · 사용자가 머지 · 기록) → L0 dev 반영 → L1 → LP prod 승격(사람 승인 · 머지) → L2 / (b) (a)와 같되 LP · L2를 다음 prod 승격(T115 실연 등) 뒤로 — T100은 dev 판정으로 AC3를 닫고 prod는 시드만 / (c) 같은 예외를 남은 main 발행 지점 전부(US5 T092–T095 · T115 · T081 identity-admin 후속 조각)로 넓힌다(t074-design.md:719 「A-기능 전체」 — 이번 실행은 (a)와 같다) / (d) 통합하지 않는다 — 시드만 지금 · 스모크 · 판정 · tick (a)는 다음 main 발행 뒤 | **(a)** |  | 명령이 클러스터 이미지에 실리는 때 = 스모크 · 판정 · tick (a)의 때. 자리: 합격선 0 · 3 · 4 · §1-3 (a) · 〔100-9〕 · §1-6 T115 · t086 D15-8 · T081 행 · §2-1 이미지 행 · D1 「라이브 전」 행 · D4 이미지 전제 · §5 L0 · LP · L1 · L2 · §6 0 · 5 · 6 · 9 · R-23 · R-24 · §9 · C-9 · C-13 · C-16 | 통합은 되돌리지 않는다(되돌림 = revert PR = 또 한 번의 발행). 승격 되돌림 = gitops `git revert` PR(사람 머지) |
| U-6(조건부) | VD-T100-4 또는 설치에서 pnpm `trustPolicy` · `blockExoticSubdeps`가 Sentry 전이 의존을 거부하면 | `trustPolicyExclude` 정확 판 + 근거 / 다른 판 | 거부가 나면 그때 표로 여쭌다(ADR 0011 규칙 3) |  | (B) 설치 | 우회 없이 멈춘다 |

**근거**(〔브리프 §7.1〕을 줄이고, 이 초안이 확인한 사실을 보탰다)
- U-1 (a): 지금의 주판(v10은 유지보수 라인) · `dataCollection`으로 수집을 명시 통제 · 번들러 플러그인의 CLI가 순수 JS(설치 스크립트 · 네이티브 내려받기 0 — `--ignore-scripts` CI와 맞는다) · 공식 OpenNext/Cloudflare 안내와 수정이 v11 대상 · `withSentryConfig`가 `/config`로 분리됐다(v10 서버 엔트리 재수출 → Workers 콜드 스타트 오류 #22794의 교훈). **편차**: 문면의 `enableLogs false`는 v11에 옵션이 없다 → 「로그 API · 로깅 통합 미사용」을 sn-3이 원문으로 고정한다(〔100-2〕). U-1 (b)는 문면과 글자 그대로 맞고 래퍼가 서버 쪽에 덜 닿지만, 머지않아 주판 이전이 필요하고 D7 ⑤–⑦은 v10에도 똑같이 생긴다.
- U-2 (a): env마다 키를 따로 폐기 · 회전한다. env 구분은 `environment` 태그(`dev` · `prod`)다. 키별 rate limit은 Business 이상이라 쓸 수 없고 월 5k 한도는 같이 쓴다. (c)는 dev 오류를 못 본다 — T102의 dev 스모크도 갈 곳이 없다.
- U-3 (a): T073 권고이고 운영 표면이 0이다. 에이전트는 exec 권한이 없으므로 T102 전 24 h 안에 운영자가 dev 1회를 돌린다(위험 R-11). **이미지 전제(리뷰 반영)**: 세 선택지 모두 명령이 든 이미지가 필요하다 — dev bump(봇) · prod 승격 PR(사람)은 세 선택지 공통 비용이다(U-8). 차이는 그 위에 더하는 것이다. (b)의 Job은 다른 Application(`platform-tests`)에 있어 봇 bump가 닿지 않는다 — 봇 경로 lint는 `apps/*/overlays/dev/kustomization.yaml`의 digest 줄만 허용한다(gitops-repo.md:102). 그래서 bump마다 Job의 identity-admin digest를 사람 PR로 맞춘다. (c)의 훅은 같은 dev overlay에 두면 kustomize `images` 변환이 훅 Job에도 닿아 digest가 따라간다(추론 — 채택 때 렌더로 확인). 대신 훅 리소스를 넣는 사람 PR 1회가 든다. **gitops 읽기로 보탠 사실(§2-4)**: (b)의 Application `platform-tests`는 Job을 일반 리소스로 두고 `ttlSecondsAfterFinished` 7일 뒤 selfHeal이 다시 만든다(= 주간 재실행) · 수시 재실행은 운영자가 admin kubeconfig로 Job을 지우는 것이고 · Job 스펙(이미지 digest)을 바꾸는 PR은 완료된 Job이 남아 있으면 서버 측 diff가 거부해 운영자 삭제가 필요하다(`<gitops>` `clusters/oci-k3s/apps/platform-tests.yaml:13–:17`). 그래서 (b)도 「24 h 안」을 운영자 없이 맞추지 못한다. 또 `manage.py`는 runtime 프로필 설정 전부(DB · Kafka · Authentik · OpenFGA 자격)를 요구하므로 (b) · (c)의 Job은 `identity-admin-env` 묶음 전체를 받아야 한다 — 검사 Job의 자격 격리(같은 파일 :12 「ES 분할(결정 D5)」)와 어긋난다. (c)는 배포마다 이벤트가 생겨 잡음 · 한도 소모다.
- U-4 (a): DSN은 번들에 공개되는 값이다(Sentry: 「공개해도 안전 — 이벤트 제출만 허용」). Environment 범위라 PR · 프리뷰 빌드에는 DSN이 없어 Sentry가 꺼진다. 회전 = 변수 교체 + 재배포. 남용 방어는 U-5다. (c)는 회전마다 커밋이 필요하다. 변수 이름은 가칭 `SENTRY_WEB_DSN`(build 스텝에서 env `NEXT_PUBLIC_SENTRY_DSN`으로 넘긴다 — D9).
- U-5: 국외 이전 최소화(위험 R-8) · 공개 DSN 남용 방어(위험 R-6).
- U-7 (a): 문면의 이유(서버 SDK가 없으니 예산에 영향이 없다)를 증명할 수 있는 꼴로 옮긴다 — 코드 0은 가드가 단정하고, 남는 바이트는 원인별로 기록한다. (b)는 ⑤만 없애고 차이는 0이 되지 않으며, 승인 문면(「`withSentryConfig` 소스맵 업로드」)과 어긋나고, 래퍼가 하던 릴리스 · route manifest · 프레임 정리 값 주입을 CI 스크립트 · 설정으로 직접 짜야 한다. (a)의 측정에서 ⑤가 예산을 위협할 만큼 크면 그때 다시 본다. (c)를 「불가」로 기록해 두면 「차이가 0이 아니다」가 뒤에 다시 쟁점이 되지 않는다.
- U-8 (a)(리뷰 반영 — 새 결정)
  - 까닭: ① AC3와 tick (a)를 T100 안에서 닫는다. ② 같은 발행이 UD-7a(ㄴ)(7637ef4)의 「다음 main 발행」이 된다. 그 배포 시한은 BFF가 처음 identity-admin을 부르기 전(T093 프리뷰 · 로컬 `next dev` — t086-design.md:751)이라, 어느 안이든 그 전에 한 번은 필요하다. ③ dev에서 새 이미지 · 함께 실린 변경 · 스모크를 먼저 보고 prod로 올린다(GitOps 승격 관문 그대로 — LP는 L1 PASS 뒤).
  - 다른 안: (c)는 2026-11-16에 사용자가 좁힌 예외 범위를 넓힌다 — 지금 규칙은 지점마다 다시 여쭙는 것이다(build-notes.md:5125). (b)는 prod 경로(DSN · egress · 스크럽)를 다음 prod 승격까지 확인하지 못한다 — 그 승격이 T115 실연이면 US5의 `wrangler rollback`까지 기다린다(tasks.md:339). (d)는 AC3와 UD-7a 배포를 US5 통합에 묶어 둘 다 늦춘다.
  - 기각(T074 UD-1 표와 같은 이유 — t074-design.md:721 · :723 · :726): 부분 통합(cherry-pick — 같은 파일이 두 경로로 main에 들어간다) · 기능 브랜치 발행(FR-037 · ADR 0002 원칙 5) · PR 이미지 push.
  - **함께 실리는 것**(통합하는 안 모두): `9fd9f2c..HEAD` 전체(커밋 78). 그중 identity-admin · django-common 런타임 모듈은 7개다(`git diff --stat origin/main..HEAD` — 시험 · 문서 제외).
    - 7637ef4(UD-7a(ㄴ) — 동작 변경): `django_common/auth.py`(`revoked:sub` · `revoked:sid` 값이 정규 꼴 밖이면 503 · sid 판정 = 값 > 토큰 iat) · `denylist_writer.py` · `session_floor.py` · `identity_api.py` · `revocation.py`.
    - 62f6d9e: `celery.py` · `outbox_relay.py` — 두 파일 모두 독스트링만 바뀌었다(동작 0 — diff 확인).
    - T100 밖의 production behaviour change는 7637ef4다. 검증 책임과 순서는 R-23 · §5 L0 · LP.
    - 그 밖: main push에서 `ci.yml`의 새 job `authz-model`이 처음 돈다. `packages/events` 변경은 0이다(events-compat 필수 집합 고정 효과가 새로 생기지 않는다).

**여쭙는 순서**(한 번에 하나): U-1 → U-7(둘 다 (B)의 전제) → U-2 → U-4 → U-3 → U-8 → U-5. U-6은 거부가 날 때만. (B)는 두 답 뒤에, (C)는 U-2 · U-3 · U-4 답 뒤에, 라이브(L0–L2)는 U-8 답 뒤에 시작한다. U-8은 `sentry_smoke` 커밋((A)) 뒤 · L0 전이면 언제든 여쭐 수 있다 — U-3에 이어 여쭈면 같은 스모크의 실행자와 이미지 경로를 한 번에 본다. 11.23.0의 채택 문턱(2026-12-16T14:00Z)은 이 초안 시각에 이미 지났다(§4).

### 0-3. 컨트롤러 결정(권고대로 진행 — 사용자 질문 아님 · 결정에 매인 것은 표시)

C-1–C-8은 브리프 §7.2 그대로다. C-9–C-15는 초안 r0이, C-16–C-18은 r1(리뷰 반영)이 저장소 · gitops를 읽고 보탠 제안이다(「초안 제안」 — 확정 전 컨트롤러가 받거나 고친다). 「매인 결정」 칸이 그 행의 결정 표식이다(머리 「상태」).

| # | 항목 | 정함 | 매인 결정 | 근거 | 자리 |
|---|---|---|---|---|---|
| C-1 | 판 고정 | `@sentry/nextjs` 11.23.0 정확 핀(lock 커밋 · 통합 · 머지는 2026-12-16T14:00Z 뒤 — 이미 지났다). 11.24+는 Renovate PR로만 올리고 서버 번들 가드가 판정한다. sentry-sdk 2.74.0 유지(판 올림은 완성 뒤) | U-1 (a) | §4 · 14일 원칙 | D6 · §4 |
| C-2 | `@sentry/*` import 간선 | 정확히 둘: `instrumentation-client.ts` → `@sentry/nextjs`(런타임) · `next.config.ts` → `@sentry/nextjs/config`(빌드 전용). `instrumentation.*` · `sentry.*.config.*` · `app/**/global-error.*` 0 | U-1 (a)(경로 `/config`) | research D9 · web.md:15 | D6 · sn-2 |
| C-3 | 클라이언트 옵션 | D6 표 값 · `sendClientReports: false` · `tracePropagationTargets: []` · 스크럽 포함. **초안 제안**: `environment`를 브리프의 `production` 대신 `prod`로 — identity-admin `ENV` 값과 같은 이름이면 조직 전역 환경 목록이 `dev` · `prod` 둘로 남아 프로젝트를 가로질러 거를 수 있다 | U-1 (a) | 〔브리프 §3.1〕 · observability.py:828 | D6 · sn-3 |
| C-4 | 래퍼 옵션 | D7 표 값: `telemetry: false` · `buildTimeInstrumentation: false` · `sourcemaps.delete: true` · `routeManifestInjection` exclude `/api` · `bundleSizeOptimizations` · 업로드 실패는 경고만. 기본 설정에 `productionBrowserSourceMaps: true` | U-7 (a) | 〔브리프 §3.2〕 | D7 · sn-5 |
| C-5 | 래핑 뒤 되돌리기 셋 · 팩터리 | 브리프: `serverExternalPackages = ['jose']` · `experimental` 제거 · `turbopack.rules['**/instrumentation.*']` 제거 · 기본 설정과 Sentry 옵션은 팩터리 · 기본 내보내기는 함수. **초안 보정**: ① 덮어쓰기는 리터럴이 아니라 「기본 설정 값으로 되돌리기」 꼴로 쓴다(`serverExternalPackages` = 기본 설정의 값 · `experimental` = 기본 설정의 값 — 지금은 없음). `experimental`을 통째로 지우면 ADR 0011 폭주 폴백 1(`experimental.optimisticRouting: false`)을 나중에 넣어도 조용히 사라진다 — 래퍼가 더한 키(`clientTraceMetadata`)만 지우고 기본 설정의 `experimental`은 남긴다. ② 대입 꼴로 쓴다 — nc-2는 `^\s*serverExternalPackages\s*:` 줄이 정확히 1이라고 단언한다(config.test.ts:348–:349) | U-7 (a) | 〔브리프 §3.2 처리 권고〕 · ADR 0011 · config.test.ts:344–:357 | D7 · sn-5 |
| C-6 | CI | 토큰 · DSN은 deploy job **build 스텝 env에만** · build 뒤 검사 넷(가드 3겹 포함) · 경고 억제 env. 토큰 부재 검사는 토큰을 argv에 싣지 않는다(초안 보정 — `grep -F -f`에 0600 임시 파일 또는 프로세스 치환) | U-4 (a) · U-7 (a) · T093 | FR-032 · 〔브리프 §3.2 CI 연결〕 | D9 · wf-* |
| C-7 | `sentry_smoke` 꼴 | D4. 계약 보정이 먼저다 | 없음 | t073 D28 · 〔브리프 §3.4〕 | D4 · ss-* |
| C-8 | 시드 블록 꼴 | D5(T098 · T075 선례). R · 하네스 공통 관문은 결정 무관 · W의 교차 env 판정은 U-2 | R: 없음 · W: U-2 | 〔브리프 §3.6〕 · t098-blocks/README.md | D5 · sb-* |
| C-9 | gitops 변경(r1 — 리뷰 반영으로 고침) | **매니페스트 구조 변경 0** — Reloader 감시 · 외부 443 · ES 매핑이 `origin/main`에 있다(§2-4 Q1 · Q2). **이미지 digest 줄은 바뀐다**: dev overlay 한 줄은 봇 bump PR(자동 머지 — VD-5 옵션 A)이, prod overlay 한 줄은 promote.yml PR(사람 승인 · 머지)이 바꾼다(§2-4 Q3 · U-8). 사람이 쓰는 gitops PR은 0이다(U-3 (a)) | U-3 · U-8 | §2-4 · gitops-repo.md:87 · :91 · :93 · :359 | §2-4 · §5 L0 · LP |
| C-10 | gitops 재확인(초안 제안) | §2-4는 로컬 추적 ref(2026-11-20 fetch) 기준이다. 라이브 회차 L0 전에 컨트롤러가 fetch한 뒤 같은 줄을 다시 읽어 결과를 build-notes에 한 줄로 남긴다(바뀌었으면 멈추고 다시 판단). Q3의 digest 줄은 L0 · LP가 바꾸므로, 그 뒤에는 「발행 digest와 같은가」로 다시 본다(r1) | 없음 | 위험 R-18 | §9 |
| C-11 | sg 시험 자리(초안 제안) | `apps/web/tests/server-bundle-guard.test.ts`(가드 본체는 `apps/web/scripts/server-bundle-guard.mjs`). 픽스처는 실행 중 임시 디렉터리에 만든다. 까닭: run-all 슬롯 `web-scaffold`는 `--exclude "scripts/**"`(AGENTS.md 명령 표)라 `scripts/`에 둔 시험은 T093까지 돌지 않는다 | 없음 | AGENTS.md 「Web tests without the bundle budget」 행 · t091 C-20 | D8 · sg-* |
| C-12 | DB 예외 `DETAIL:` 줄(초안 제안 — **컨트롤러 결정 대기**) | T071이 T100에 넘긴 「DB 예외 value의 `DETAIL:` 줄을 before_send에서 지울지 정한다 · 로그 · span 렌더에도 같은 결정」(build-notes.md:3563 — B-9). T073은 알려진 경로를 코드로 닫았다(`RevocationWriteError() from None` · `seed_tenant` `CommandError` · 그 밖 detail 없는 500 — t073-design.md:634 · :1636). 남는 것은 앞으로 생길 경로다. 권고안: `_scrub_event`가 예외 형 모듈이 `psycopg` · `django.db`인 `exception.values[].value`(연쇄 포함)에서 첫 줄만 남긴다(`DETAIL:` · `HINT:` · `CONTEXT:` 줄 제거) + 시험 먼저 + 계약 pod-template 「트레이스 · Sentry」 행 보정. 받지 않으면 「알려진 경로는 T073이 닫음 · 새 경로는 리뷰 몫」을 위험으로 적는다 | 없음 | build-notes.md:3555 · :3563 | D3 · 위험 R-20 |
| C-13 | tick 기준(초안 제안) | §1-3의 (a) · (b) · (c). web 라이브 오류 확인(L4)은 T094 뒤로 미룬다(VD-T100-7 — T095 · T102 증거와 함께). **(c)를 T093으로 넘기고 tick할지**는 T092 Q1(로컬 완결 뒤 tick)이 사용자 결정이었던 선례가 있어, 사용자에게 확인할지 컨트롤러가 정한다 | (a): U-8 · (b): U-1 · U-7 | 〔브리프 §1〕 · t092 §0-1 Q1 | §1-3 |
| C-14 | 시드 블록 끝 줄 접두(초안 제안) | `r1se=` · `w1se=`(T098 `r1gc` · T099 `r1gx`처럼 두 글자 — 브리프의 `r1s`를 바꾼다) | 없음 | t098-blocks/README.md:63–:64 | D5 |
| C-15 | 스모크 urlconf의 오류 처리기 자리(초안 제안 — 빌드 확인) | Django는 요청의 urlconf에서 처리기를 찾는다(django-pod 규칙 §Errors). 스모크 urlconf는 handler400 · 403 · 404 · 500을 스스로 갖는다. 권고: 원래 `ROOT_URLCONF` 모듈의 처리기를 그대로 다시 내보내 pod의 실제 500 경로를 지나게 하고(identity-admin = `identity_admin.errors.server_error` — urls.py:16), 그 모듈에 처리기가 없으면 `problem_response("internal_error", 500)`로 둔다. 함정: `override_settings` 안에서는 `settings.ROOT_URLCONF`가 스모크 모듈 자신이므로, 원래 값은 명령이 override **전에** 읽어 넘긴다 | 없음 | apps/identity-admin/identity_admin/urls.py:13–:16 · errors.py:33–:35 | D4 · ss-3 |
| C-16 | T115와의 경계(초안 제안 — 리뷰 반영) | T100의 LP는 보통 승격이다 — T115 증거로 세지 않는다. 다만 promote.yml이 끝까지 도는 첫 실행이 된다(VD-T074-5 「하지 않음 → T115」 — build-notes.md:5218 · 런북 bootstrap.md:575). 그래서 관찰(검사 실행 승인 대기 · 렌더 코멘트 · 관문 · sync 시간 · ③ attestation 검증 줄)을 build-notes에 T115 참고로 남긴다. ③은 지금 계약대로 `--owner`다(네 플래그는 T115 — gitops-repo.md:94). 까닭: T115는 봇 경로 출처 검증과 promote ③ 네 플래그를 먼저 구현하고(t074-design.md:690), US5 뒤의 `wrangler rollback`까지 한 회차로 잰다(tasks.md:339). 사용자가 묶기를 원하면 U-8 답에서 바꾼다 | U-8 | t074-design.md:690 · tasks.md:339 | §1-6 · §5 LP · R-24 |
| C-17 | env별 도착 판정 `sentry-2`(초안 제안 — 리뷰 반영) | `tests/platform/observability.tests.ps1`에 선택 단언 `sentry-2`를 더한다. 입력 env 셋: `SENTRY_SMOKE_EVENT_ID`(32 hex) · `SENTRY_SMOKE_ENVIRONMENT`(`dev` 또는 `prod`) · `SENTRY_SMOKE_REQUEST_ID`(수락 꼴 `^[A-Za-z0-9._:-]{1,128}$`). 셋 다 없으면 SKIP(호출 0) · 일부만 있거나 꼴 밖이면 보내지 않고 FAIL. `GET api/0/projects/<org>/<proj>/events/<event_id>/`(읽기 토큰 · `sentry-1`과 같은 전송 · 마스킹)로 읽어, 200이고 `tags`의 `environment` · `request_id`가 기대값과 같으면 PASS · 404면 「이 프로젝트에 없음」 FAIL. 출력은 일치 여부만(id · 태그 값 0). 시험 먼저: 짝 하네스 `tests/scripts/observability-tests.tests.ps1`(모의 응답 — s2-*) · 단언 수 20 → 21(수를 단언하는 시험이 있으면 함께 고친다). 받지 않으면 대안: 운영자가 Sentry UI에서 그 event_id를 열어 같은 셋을 보고 일치 여부만 기록한다 | 없음 | 리뷰 지적 · observability.tests.ps1:693–:701 · :996–:997 | §5 L1 · L2 · VD-T100-12 · R-25 |
| C-18 | 블록 W 프로젝트 번호 대조(초안 제안 — 리뷰 반영) | 기본으로 둔다(r0에서는 「빌드 때 정할 후보」). ① 운영자가 Sentry UI에서 `joshtech-admin` 프로젝트 번호를 입력한다(저장 0 · 저장소에 적지 않는다) → DSN 끝 번호와 같아야 한다. ② 다른 env 경로가 이미 실값이면 그 DSN의 프로젝트 번호와도 같아야 한다(〔U-2 (a) · (b) 전제〕 — 같은 프로젝트). 어긋나면 `STOP project-mismatch`(출력은 match · STOP만 · 번호 0). ①은 운영자가 잘못된 프로젝트 화면에서 DSN과 번호를 함께 베끼면 통과한다 — ②가 L2 때 그 경우를 L1에서 확인된 dev DSN으로 잡는다 | W: U-2 | 리뷰 지적 · R-21 | D5 · §5 sb-w |

### 0-4. 문면 · plan과의 차이(W-n — 승인 문면은 고치지 않는다)

| W | 문면(tasks.md:274) | 정해진 값 · 사실 | 근거 |
|---|---|---|---|
| W-1 | 프로젝트 `identity-admin` · `web` | 실명 `joshtech-admin` · `joshuatech-web`(이름 예외) | bootstrap.md:40 |
| W-2 | `before_send`에서 `authorization` · `cookie` · `x-authentik-signature` 헤더 제거 | 허용 목록 5(`host` · `user-agent` · `accept` · `content-type` · `content-length`)만 남긴다 — 문면 3종을 포함해 더 좁다(T071) | pod-template.md:83 · observability.py:832 · build-notes.md:3386 |
| W-3 | `send_default_pii=False` | 인자를 넘기지 않는다(생략 = False · 2.72+ 폐기 예고 — 넘기면 DeprecationWarning) | pod-template.md:83 · build-notes.md:3562 |
| W-4 | `enableLogs false` | 〔U-1 (a) 전제〕 v11에는 옵션이 없다 → sn-3이 효과를 고정(〔100-2〕). (b)면 문면 그대로 `enableLogs: false` | 〔브리프 §3.1 로그 행〕 |
| W-5 | 「서버 SDK 미포함으로 bundle-budget 영향 0 확인」 | 바이트 차이 0은 어떤 설계로도 이룰 수 없다(D7 ⑤–⑦) → U-7 답의 판정(〔100-3〕) | 〔브리프 §3.2〕 |
| W-6 | `SENTRY_AUTH_TOKEN` — PR · 프리뷰 job에 노출 0 | 더 좁게: deploy job의 build 스텝 env에만(job · workflow 수준 0 · `wrangler deploy` 스텝 0) | C-6 |
| W-7 | DSN → `kv/{env}/sentry/identity-admin` | 경로 그대로. 값은 T075 v1(`{"dsn": ""}`) 위에 v2로 쓴다(`-cas=<현재 판>`) | data-model.md:178 |
| W-8 | 보존 30일(Developer 기본) | 설정 변경 0 — Developer 플랜의 30일 lookback을 확인만 한다(운영자 작업 4) | spec.md:349 · 〔브리프 §4 플랜〕 |

### 0-5. 브리프 대조(저장소 · gitops가 이긴다)

| # | 브리프 | 저장소(HEAD) · gitops | 처리 |
|---|---|---|---|
| 1 | `SENTRY_AUTH_TOKEN` 행 = secret-rotation.md:48 · 「회전 캘린더 행은 없다」 | 그 행은 지금 :50이고 「발급 전 — 다음 기한 = 발급일 + 1년 · 캘린더 행은 발급할 때 더한다」가 붙었다(T116 보정 2026-12-16). 읽기 토큰 행 :52 · 캘린더 기한 :95 | 이 문서는 새 줄로 인용한다 |
| 2 | 기동 전제 `ENV` ∈ {dev, prod} | 코드는 {dev, prod, test}(observability.py:828). 클러스터에서는 `POD_NAMESPACE` 교차 검사가 `test`를 막는다(django-pod 규칙 §Settings) | 결과는 같다 · 문장만 바로잡는다 |
| 3 | 「gitops 변경 없음 — ES 매핑 · 외부 443이 이미 배포돼 있다」 | 이 초안이 확인한 것은 `origin/main`(로컬 추적 ref · 2026-11-20 fetch)의 매니페스트다(§2-4). 라이브 적용은 T075 · T076 기록이 근거이고 이 초안은 클러스터를 보지 않았다. 매니페스트 구조는 그대로지만 이미지 digest 줄은 바뀐다(r1 — #10 · C-9) | C-10 · VD-T100-6 · #10 |
| 4 | (없음) | T071 → T100 인계 「DB 예외 `DETAIL:` 줄」(build-notes.md:3563) | C-12 |
| 5 | (없음) | `loadNextConfig`(config.test.ts:186–:187)가 `importDefault`(:180–:184)로 「기본 내보내기 = 객체」를 단언한다 — 함수 내보내기로 바꾸면 nc-1–nc-4가 모두 빨강이 된다. 브리프는 pk-3 · nc-1 · nc-3 · bd-2만 적었다 | §5 「T091 시험의 처리」 |
| 6 | C-5 「`experimental` 제거」 | ADR 0011 폭주 폴백 1이 `experimental.optimisticRouting: false`를 쓴다 | C-5 보정 |
| 7 | (없음) | CSP 없음(apps/web · infra/cloudflare · contracts 검색 0) — 지금은 브라우저 → Sentry ingest가 막히지 않는다 | 위험 R-19(인계) |
| 8 | 채택 문턱 — 브리프 작성 때(21:51 KST)는 전 | 이 초안 시각(2026-12-17T02:56Z)에는 지났다 | §4 |
| 9 | t073-design.md D28 | 절 머리 :1248 · AC3 줄 :1257–:1261(일치 — 줄만 보탠다) | — |
| 10 | 라이브 L1 · L2 = 시드 → 스모크(이미지 단계 없음 — 브리프 라이브 표) | `sentry_smoke`는 main(`9fd9f2c`)에도 클러스터 이미지(T074 발행본 — §2-1)에도 없다. main 발행 · dev bump · prod 승격이 먼저다(r1 — 리뷰 지적) | U-8 · §5 L0 · LP · C-9 |
| 11 | L1 · L2 판정 = `sentry-1` PASS | `sentry-1`은 environment를 거르지 않는다(observability.tests.ps1:996–:997). L1 뒤 24 h 안의 L2는 dev 이벤트로 PASS한다(r1 — 리뷰 지적) | C-17 `sentry-2` · R-25 |

## 1. 목표 · AC 대응 · 합격선

### 1-1. 목표

- Sentry 프로젝트 둘을 운영 상태로 만든다.
  - **identity-admin**(`joshtech-admin`): 서버 SDK 코드는 T071에서 끝났고 지금 이미지(T074 main 발행본 — §2-1)에도 있다. 남은 것은 셋이다. ① Vault 실 DSN 시드(빈 v1 → v2). ② US7 AC3의 「의도적 예외」 수단 `sentry_smoke`(새 코드). ③ 그 명령을 dev · prod 이미지에 싣는 main 발행(U-8) → dev digest bump(봇) → prod 승격 PR(사람). gitops는 매니페스트 구조 변경 0 · digest 줄 bump만이다(C-9 〔U-3 (a) · U-8 (a) 전제〕).
  - **web**(`joshuatech-web`): 지금 Sentry가 0이다. 클라이언트 전용 SDK · `withSentryConfig` 소스맵 업로드(CI) · 서버 번들 Sentry 가드 · U-7 판정 기록을 더한다.
- **수용 기준**(spec.md:162 US7 AC3): identity-admin에서 의도적 예외를 일으키면 Sentry에 이벤트가 `request_id` 태그와 함께 도착한다. 판정 = T096 `sentry-1`(identity-admin 프로젝트만 본다 — web 이벤트는 L4). `sentry-1`은 environment를 거르지 않으므로, env별 도착(특히 L2 prod)은 `sentry-2`(C-17 — event_id · environment · request_id 일치)로 본다.

### 1-2. 과제 ↔ AC ↔ 합격선

| 과제 | AC · FR | 산출 | 초록 |
|---|---|---|---|
| T100 | US7 AC3(spec.md:162) · FR-014(:248 — Sentry 비밀도 Vault → ESO) · FR-027(:270 — 서버 번들 금지 목록) · FR-032(:275 — `SENTRY_AUTH_TOKEN` 범위) · 보존(:349) | 시드 블록 4파일 · `sentry_smoke` + 시험 · `sentry-2` + 짝 시험(C-17) · web 클라이언트 · 래핑 · 가드 + 시험 · 계약 · 규칙 · 런북 보정 · 측정 기록 · (U-8 뒤) 통합 · dev bump · prod 승격 기록 · (T093 뒤) CI 연결 | dev · prod 스모크의 `sentry-2` PASS(env별 도착) · `sentry-1` 라이브 PASS(AC3) · 로컬 시험 초록 · 가드 PASS · U-7 판정 기록 · (T093 뒤) 첫 prod 배포의 업로드 · 릴리스 확인 |

**합격선**(초안 — 확정 때 수로 닫는다)
0. **이미지**(L0 · LP — 운영자 · 관찰은 agent-view · 〔U-8 (a) 전제〕): 통합 머지 → publish-pod의 publish · bump job 성공 → dev bump PR 자동 머지 → `jt-dev` Deployment 둘 새 ReplicaSet Ready · 실행 이미지 digest = 발행 digest → VD-UD7a-1(dev) · 기존 라이브 검사 회귀 0. LP: promote PR 사람 승인 · 머지 → `jt-prod`에서 같은 확인 → VD-UD7a-1(prod).
1. **시드**(L1 · L2 — 운영자): env마다 R `present(… dsn=empty, version=1)` → W PASS(되읽기 일치) → R `present(… dsn=set, version=2)`. U-2 (c)면 prod만.
2. **동기화 · 롤아웃**(agent-view로 관찰): `identity-admin-env` `SecretSynced` · Deployment 둘(web+relay · celery) 새 ReplicaSet Ready.
3. **스모크**(운영자 `kubectl exec` · 〔U-3 (a) · U-8 (a) 전제〕): `sentry_smoke: event_id=<32 hex> request_id=<id> environment=<env>` 한 줄 · exit 0 — dev(L1) · prod(L2) 각 1회. 명령이 든 이미지가 그 env에 반영된 뒤에만 돈다(합격선 0).
4. **판정**(L1 · L2 각각): `sentry-2` PASS — 그 스모크의 event_id가 `joshtech-admin`에 있고 `environment` = 그 env · `request_id` 태그 = stdout 값(일치 여부만 기록 · C-17). 그리고 `sentry-1` PASS(AC3 — 읽기 토큰 · `SENTRY_PROJECT` 기본 `joshtech-admin`). L2의 `sentry-1`은 prod 증거가 아니다 — environment를 거르지 않아 L1 뒤 24 h 안에는 dev 이벤트로 PASS한다(observability.tests.ps1:996–:997).
5. **django**: ss-1–ss-7 초록 · django-common · identity-admin 기존 시험 그대로 초록 · OpenAPI 스냅샷 불변 · 템플릿 하네스 1회 초록(django-pod 규칙 — Docker 필요).
6. **web**(B · 〔U-7 (a) 전제〕 — nc 고침 · 래핑): sn-1–sn-5 · sg-* 초록 · T091 · T092 시험 초록(고친 pk-3 · nc-1–nc-4 · bd-2 포함) · `typecheck` · `build` exit 0 · 페이지 `/ko` · `/en` · `/ja` 정적 그대로 · e2e 로컬 `site` 결과가 T092 마감 때와 같다(DSN 없음 = init 0).
7. **측정**(Linux 컨테이너): A · A′ · B 세 빌드의 gzip · config diff · 매니페스트 diff · 서버 코드 파일 diff를 build-notes에 기록 · U-7 답대로 판정(§5).
8. **시드 블록 하네스 · 짝 하네스**: sb-* 전체 PASS · 변이 PASS · 결과 파일에 env 값 0 · `sentry-2` 짝 하네스 s2-* PASS(C-17).
9. **CI**(T093 뒤): wf-* 초록 · deploy job build 뒤 검사 넷 PASS · L3(업로드 · 릴리스 `web@<sha>` · assets `.map` 0 · 토큰 부재).
10. **run-all**: 마감에 1회 — 실패는 알려진 기준선뿐.
11. **위생**: 값 · 사설 IP · 로컬 경로 0 · `.env*` · `.dev.vars*` 0 · 계약 「T100 보정」 표식 · 컨트롤러가 파일 이름으로 스테이징.

### 1-3. tick 조건(초안 제안 — C-13)

- (a) 〔U-8 (a) 전제〕 이미지 반영(L0 · LP — 합격선 0) 뒤 dev · prod 시드 · 스모크 · 판정(`sentry-2` env별 + `sentry-1`) 라이브 PASS(합격선 0–4).
- (b) web 코드 · 시험 · CI 연결 머지 — CI bundle-budget 통과 · 서버 번들 가드 PASS · U-7 답대로 차이 기록(합격선 6 · 7 · 9).
- (c) 첫 prod 배포에서 소스맵 업로드 · 릴리스 확인(L3 · VD-T100-3).
- 미룸: web 라이브 오류 1건 확인(L4)은 도메인 전환(T094) 뒤 — VD-T100-7로 기록하고 T095 · T102 증거와 함께 본다.
- 열린 점: (b) · (c)는 T093에 매인다. (c)를 T093으로 넘기고 (a) + 로컬 (b)로 tick할지는 C-13의 확인 대상이다. (a)는 U-8에 매인다 — (b)면 (a)는 dev까지(L1)이고 LP · L2는 다음 prod 승격 뒤에 기록한다 · (d)면 (a) 전체가 다음 main 발행 뒤로 밀린다.

### 1-4. 착수 전 기대(올바른 이유의 빨강 — 추론 · 착수 때 실측해 기록)

| 대상 | 지금 | 첫 빨강의 이유 |
|---|---|---|
| `sentry-1` | `[gate] until T100`(라이브 회차 1 — build-notes.md:6333) | 이벤트 0 |
| `manage.py sentry_smoke` | 명령 없음 — 작업 트리의 미추적 파일뿐이다. main(`9fd9f2c`)과 클러스터 이미지(T074 발행본 — §2-1)에도 없다 | 로컬 = `Unknown command`. 클러스터도 같다 — U-8 통합 · dev bump 전에 L1을 열면 스모크가 `Unknown command`로 끝난다(그래서 L0이 먼저다) |
| `sentry-2` | 단언 없음 | 짝 하네스 s2-*를 먼저 쓰면 단언 부재로 빨강 |
| sn-1 | pk-3이 `@sentry/*`를 금지 이름으로 단언한다(config.test.ts:222–:228 — 지금 초록) | 시험 먼저 「`@sentry/nextjs` 하나만 허용 · 정확 판」으로 고치면 의존 없음으로 빨강 |
| sn-2 · sn-3 · sn-4 · sn-5 | 파일 · 모듈 · 래핑 없음 | 대상 부재(수집 실패는 조각의 첫 빨강으로만 인정 · 그 뒤는 단언 실패) |
| sg-* | 가드 스크립트 없음 | 모듈 부재 |
| sb-* | 블록 없음 | 파일 부재 |
| rb-1 | `runbooks.tests.ps1:911` 행 이름 목록에 DSN 행 없음 | 시험 먼저 이름을 더하면 매트릭스에 행 없음으로 빨강 |

### 1-5. report 편차 후보(`/finish`가 report.md 「편차」로 옮긴다)

| 번호 | 내용 | 근거 |
|---|---|---|
| 100-1 | 프로젝트 실명 `joshtech-admin` · `joshuatech-web`(문면 `identity-admin` · `web`) | W-1 |
| 100-2 | 〔U-1 (a) 전제〕 `enableLogs false` → v11에 옵션 없음 · 시험으로 효과 고정 | W-4 |
| 100-3 | 「bundle-budget 영향 0」 = U-7 답의 판정 · 바이트 차이 0 불가 | W-5 |
| 100-4 | `before_send` = 헤더 허용 목록(문면의 3종 제거보다 좁다) · `send_default_pii` 생략 | W-2 · W-3 |
| 100-5 | web 라이브 오류 확인을 T094 뒤로 | VD-T100-7 |
| 100-6 | relay · celery 프로세스 예외는 Sentry로 가지 않는다(T071 계약 — web 프로세스만) | 위험 R-15 |
| 100-7 | 「의도적 예외」 = 관리 명령(운영 urlconf에 경로 0) | T073 D28 · D4 |
| 100-8 | (조건부) web `environment` = `prod`(C-3 초안 제안을 받으면) | C-3 |
| 100-9 | (U-8 (a) · (b) · (c)일 때) 단계 통합 — 기능 머지 전 main 발행(생명주기 편차 · T074 〔편차 7〕과 같은 꼴). 함께 실린 UD-7a(ㄴ)(7637ef4)의 첫 배포가 이 통합으로 일어난다 | U-8 · R-23 |

### 1-6. 다른 과제와의 경계(끌어오지 않는다)

| 과제 | 그 과제의 몫 | T100이 하는 것 |
|---|---|---|
| T093 | `deploy-web.yml` · `ci.yml` web job · `scripts/bundle-budget.mjs` · 첫 배포 | 그 위에 Sentry env · build 뒤 검사를 얹는다(wf-* 시험 먼저 — T093 뒤) |
| T094 | 도메인 전환 | L4(브라우저 오류 1건)를 그 뒤에 |
| T095 | web E2E | VD-T100-7 증거를 함께 본다 |
| T102 | US7 E2E(`sentry-1` 포함) | 〔U-3 (a) 전제〕 「T102 전 24 h 안 dev 스모크」를 운영자 일정에 넣는다(위험 R-11) |
| T115 | 승격 · 롤백 실연(SC-010 — dev bump 자동 머지 · promote → 사람 머지 · sync ≤ 5분 · revert 롤백 · `wrangler rollback`)과 그 전제인 봇 경로 출처 검증 · promote ③ 네 플래그(tasks.md:339 · t074-design.md:690) | 〔U-8 (a) 전제〕 T100의 LP가 promote.yml이 끝까지 도는 첫 실행이 된다(VD-T074-5 → T115 — build-notes.md:5218). T115 증거로 세지 않고 관찰만 남긴다(C-16 · R-24) |
| t086 D15-8(UD-7a(ㄴ) 배포) | 7637ef4의 dev · prod 배포 · VD-UD7a-1. 시한 = BFF가 처음 identity-admin을 부르기 전(t086-design.md:751 · :785 · 정정 노트 28 — :1262–:1265) | 〔U-8 (a) 전제〕 T100 통합이 그 「다음 main 발행」이 된다. VD-UD7a-1을 L0(dev) · LP(prod) 뒤에 잰다(옛 celery 파드가 끝나고 한 tick 30 s 뒤). t086의 「UD-7c 해소 조각과 같은 발행」 권고와는 다르다 — UD-7c는 아직 풀리지 않았다(T080 · T081 전 · R-23) |
| T081 | identity-admin 후속 조각(UD-7c 필터 — t086-design.md:952) | 그 조각은 또 한 번의 main 발행이 필요하다(build-notes.md:5125 재질문). T100 통합과 묶지 않는다 |
| T084 | SSO 전환(root 토큰 → OIDC admin) | T084 전이라 시드 블록은 root 토큰을 쓴다 |
| T116 | Renovate · 회전 캘린더 정비 | Sentry 묶음 규칙 · 기한 몰림은 후보로만 넘긴다(위험 R-2) |
| SP-2 | `global-error` · 서버 쪽 오류 포착(`@sentry/cloudflare` 재검토 — research D9 대안) · CSP · 개인정보처리방침 고지 | 인계만(위험 R-8 · R-19) |

## 2. 현재 상태(2026-12-17 — 모노레포 HEAD `a269089` · gitops `origin/main` `cb3ba13`)

### 2-1. 표

| 항목 | 상태 | 근거 |
|---|---|---|
| Sentry 조직 · 프로젝트 | org `joshtech`(Developer) · 프로젝트 `joshtech-admin`(django) · `joshuatech-web`(javascript-nextjs) — 2026-09-02 생성 | bootstrap.md:39–:40 |
| 읽기 토큰 | ⑤ `joshuatech-sentry-read`(scope 전부 read) 2026-09-03 발급 · 비밀번호 관리자 · 캘린더 기한 2027-09-03 | bootstrap.md:54 · :68 · secret-rotation.md:52 · :95 · hostnames-and-access.md:79 |
| `SENTRY_AUTH_TOKEN` | 문서에만 있다 — 발급 기록 0 · 등록 여부는 운영자 확인(이 초안은 GitHub API를 부르지 않았다) | spec.md:275 · secret-rotation.md:50 |
| identity-admin 서버 SDK | T071 완료(§2-2) | observability.py:826–:992 · wsgi.py:18–:21 |
| identity-admin 이미지(r1) | gitops `origin/main`의 dev · prod overlay digest 줄이 같은 값이다 = T074 main 발행본(dev = 봇 PR #60 · 2026-11-17 / prod = 사람 seed PR · T075 GP-3 · 2026-11-20). 모노레포 `origin/main` = `9fd9f2c`(로컬 추적 ref가 마지막으로 바뀐 때 2026-11-17) · 그 뒤 main 발행 기록 0(재배포는 UD-1 재질문 대기 — build-notes.md:5746). 이 이미지에 `configure_sentry()`는 있고(`origin/main` observability.py:938 · wsgi.py:21) `sentry_smoke`는 없다(`origin/main`의 management/commands = check_rls · outbox_* 뿐) | §2-4 Q3 · `git ls-tree origin/main` · `git log -g origin/main` |
| promote.yml | 끝까지 돈 실행 0 — VD-T074-5(선택)는 하지 않고 T115로 넘겼다. prod overlay의 첫 항목은 사람 seed PR이 넣었다 | build-notes.md:5218 · bootstrap.md:575 · §2-4 Q3 |
| Vault | `kv/{dev,prod}/sentry/identity-admin` = `{"dsn": ""}` v1(T075 · 2026-11-20) | data-model.md:178 · bootstrap.md:2171 |
| ExternalSecret | `identity-admin-env` `data[6]` `sentry_dsn` ← `<env>/sentry/identity-admin` `dsn` → env `SENTRY_DSN` | gitops-repo.md:244 · §2-4 |
| NetworkPolicy | `jt-dev` · `jt-prod` → 외부 443(행에 Sentry ingest 명시) | network-policy.md:114 · §2-4 |
| Reloader | Deployment 둘에 `reloader.stakater.com/auto: "true"` · 감시 ns에 jt-dev · jt-prod | apps/identity-admin/deploy/base/deployment.yaml:13 · deployment-celery.yaml:11 · §2-4 |
| 검사 | `sentry-1` = `[gate] until T100`(라이브 회차 1 · 2026-12-16 · 20/20 `[gate]`). 배포 전 VD: 기본 API `https://sentry.io/` · org · project slug 유효 | build-notes.md:6333–:6334 |
| 의도적 예외 | 운영 코드에 고의 500 경로 0 · 권고 = 관리 명령 | t073-design.md:1257–:1261 |
| web | Sentry 0 · 시험이 지금 꼴을 고정(§2-3) · ci.yml job 여덟(gitleaks · lint · test · kubeconform · identity-admin · events-compat · events-test · authz-model)에 web 없음 · `deploy-web.yml` 없음(T093) | .github/workflows/ci.yml |
| OpenNext 인라인 | 브리프 실측: Worker에 Next 설정 전체(`process.env.__NEXT_PRIVATE_STANDALONE_CONFIG` define)와 `.next` 매니페스트(`*-manifest.json` · `required-server-files.json` · `server/preview-props.json`)가 문자열로 들어간다 | 〔브리프 §2〕 |
| 로컬 서버 산출 | 브리프 실측(12-02 Windows `next build`): 서버 청크 이름 = 내용 해시 · 코드 파일마다 `.js.map` · 맵 `sources`는 퍼센트 인코딩(`@` → `%40`) · 평평한 맵 47 · index map 13 | 〔브리프 §2〕 |
| CSP | 없음 — 브라우저 → Sentry ingest가 막히지 않는다. 뒤에 CSP를 두면 `connect-src`(+ Replay `worker-src`)가 필요하다 | 이 초안 검색 · 위험 R-19 |

### 2-2. `configure_sentry()` 동작(T071 — 계약 pod-template.md:83 · 코드 observability.py:826–:992)

- wsgi의 web 프로세스에서만 부른다(wsgi.py:20–:21 — `configure_otel()` 뒤 · `WSGIHandler` 앞). relay · migrate Job은 logging만.
- `SENTRY_DSN`이 없거나 빈 값이면 init하지 않고 False. 있으면 str · `sentry_sdk.utils.Dsn` 꼴 · `ENV` ∈ {dev, prod, test} · `APP_GIT_SHA` 소문자 hex 7–64 · `OUTBOX_SOURCE` kebab-case — 아니면 이름만 실은 `ImproperlyConfigured`. `sentry_sdk.init`의 `Exception`은 예외 클래스 이름만 실은 기동 실패(연쇄 0).
- 예외만 포착: `LoggingIntegration(level=None, event_level=None, sentry_logs_level=None)` · `max_breadcrumbs=0` · 트레이스 · 세션 0 · `include_local_variables=False` · `max_request_body_size="never"` · `trace_propagation_targets=[]` · 자동 통합 끔 · `StdlibIntegration` 끔.
- `before_send`: `request`는 `url`(`?` · `#` 앞까지) · `method` · `headers`(허용 목록 5) · `env`(`SERVER_NAME` · `SERVER_PORT`)만 · `user` · 프레임 vars 제거 · trace 문맥 = 기록 중 OTel span이면 그 값 · 아니면 제거 · 태그 `request_id`(structlog contextvars에서) · 기록 중 span이면 `trace_id`.
- release = `<pod>@<APP_GIT_SHA>` · environment = `ENV`.

### 2-3. web의 지금 꼴을 고정하는 시험

- `apps/web/tests/config.test.ts`
  - pk-3(:461–:481): dependencies · devDependencies 키 집합 · 정확 판 꼴 · 금지 이름(:222–:228 — `@sentry/*` 포함) · engines 없음.
  - nc-1(:330 — 기본 내보내기 키 넷 정확) · nc-2(:344–:357 — `serverExternalPackages` 정확히 `['jose']` · 키 줄 1 · 위 주석 근거 문구) · nc-3(:359 — `experimental` 등 키 0) · nc-4(:366 — `typescript` · `poweredByHeader`).
  - `loadNextConfig`(:186–:187) → `importDefault`(:180–:184)가 기본 내보내기 = 객체를 단언한다.
- `apps/web/tests/boundary.test.ts` bd-2: 스캔 범위 = 소스 확장자 전체(:54) − 맨 위 `scripts` · `tests`(:55) − `node_modules` · `.next` · `.open-next`(:56) · 필수 파일(:58–:66)에 `next.config.ts`.
- `apps/web/scripts/bundle-budget.test.mjs`(T088) — 본체 `bundle-budget.mjs`는 T093 몫이라 지금 빨강이다.

### 2-4. gitops 읽기 확인(브리프 §10 (A) 6 — 결과)

- **읽은 방법**: `git -C <gitops> show origin/main:<경로>`와 `git -C <gitops> log`(`-g origin/main` · r1의 Q3은 `origin/main -- <경로>`)만(쓰기 · fetch · worktree 0). 아래 줄 번호는 `origin/main` = `cb3ba13` 실물이다. 모노레포 사본 `apps/identity-admin/deploy/base/{deployment.yaml, deployment-celery.yaml, externalsecret-env.yaml}`은 gitops `apps/identity-admin/base/`의 같은 파일과 sha256이 같다(이 초안이 대조).
- **한계**: 로컬 추적 ref의 마지막 fetch가 2026-11-20 17:26:48 KST다. 그 뒤 머지된 PR이 아래 줄을 바꿨는지는 모른다 → C-10(라이브 회차 전 재확인).

**Q1. Reloader는 어느 ns를 보나 — 답: `identity` · `jt-dev` · `jt-prod`(+ 릴리스 ns `reloader`는 차트가 자동 포함)**
- `platform/reloader/kustomization.yaml:63`(`watchGlobally: false`) · `:64`(`namespaces: [identity, jt-dev, jt-prod]`) · `:65`(`reloadStrategy: annotations`) · 머리 주석 `:15`(기대 Deployment 인자 `--namespaces=identity,jt-dev,jt-prod,reloader`).
- 렌더 가드: `tests/validate.sh:516`(`REL_WATCH_NS='identity jt-dev jt-prod'`) · 10.2 REL-args-exact(`:119`) · 10.4 REL-rbac-ns(`:125`). 계약 정본 = 모노레포 contracts/gitops-repo.md:43(같은 목록).
- 소비 쪽: `apps/identity-admin/base/deployment.yaml:13` · `deployment-celery.yaml:11`(`reloader.stakater.com/auto: "true"`). `identity-admin-env`를 받는 envFrom = deployment.yaml `:59–:63`(initContainer `startup-check`) · `:96–:100`(`web`) · `:163–:167`(relay) · deployment-celery.yaml `:65–:69`.
- ES: `apps/identity-admin/base/externalsecret-env.yaml:16`(`refreshInterval: 5m`) · `:33`(템플릿 `SENTRY_DSN: '{{ .sentry_dsn }}'`) · `:65–:68`(`data[6]` `sentry_dsn` ← `dev/sentry/identity-admin` `dsn`). prod overlay `apps/identity-admin/overlays/prod/kustomization.yaml:105–:110`(`test` secretKey = `sentry_dsn` 뒤 `replace` key = `prod/sentry/identity-admin`).
- Application: `clusters/oci-k3s/apps/identity-admin-dev.yaml:51–:54`(overlay dev → ns `jt-dev`) · `identity-admin-prod.yaml:58–:61`(overlay prod → ns `jt-prod`) · `platform-reloader.yaml:42–:45`(→ ns `reloader`).
- **결론**: DSN v2 → ESO(5분 안) → Secret `identity-admin-env` 갱신 → Reloader가 Deployment 둘(web+relay · celery)을 롤아웃한다. 이 경로는 지금 이미지로도 돌고 매니페스트 변경이 0이다. 다만 스모크 명령은 새 이미지가 필요해 overlay의 digest 줄이 바뀐다 — dev는 봇 bump PR · prod는 승격 PR이다(Q3 · C-9 · U-8). 〔U-3 (a) 전제〕 · r1 고침.

**Q2. `jt-dev` · `jt-prod`가 identity-admin pod의 외부 443 egress를 이미 허용하나 — 답: 허용한다(ns의 모든 pod)**
- `platform/policies/policies-external.yaml:66–:83`(jt-dev — 머리 주석 :66 「`jt-dev` → 외부 443: Cloudflare Access certs · Sentry ingest」) · `:84–:97`(jt-prod — 같은 행의 나머지 절반). 두 정책 모두 `name: allow-egress-external-443` · `podSelector: {}`(:79 · :93 — identity-admin을 포함한 ns의 모든 pod) · `policyTypes: [Egress]` · 목적지 `0.0.0.0/0` except 사설 3대역 + IMDS(:82 · :96) · TCP 443(:83 · :97).
- 같은 ns의 `default-deny`(Ingress · Egress)가 `platform/policies/policies-common.yaml:114–:119`(jt-dev) · `:124–:129`(jt-prod)에 있다 — 그래서 위 허용 규칙이 외부로 나가는 유일한 길이다. 이름 풀이는 `allow-dns`(kube-dns 53 UDP · TCP)가 `:268–:276`(jt-dev) · `:281–:289`(jt-prod)에서 연다.
- 계약 정본 = 모노레포 contracts/network-policy.md:114(행에 「Sentry ingest」 명시) · 매니페스트 머리 주석(policies-external.yaml:43–:45)이 「추가 허용 규칙 금지 — 계약을 그대로 옮긴다」고 적는다.
- **결론**: 정책상 identity-admin pod는 Sentry ingest(외부 443)에 닿는다. 라이브 도달은 VD-T100-6(L1 · L2 스모크 결과)으로 본다.

**Q3(r1 — 리뷰 반영 · 같은 읽기 규칙). identity-admin 이미지는 어디서 정하나 — 답: overlay의 `images` digest 줄 하나씩(dev = 봇 bump · prod = 승격 PR). 지금 두 값이 같다(T074 main 발행본)**
- dev: `apps/identity-admin/overlays/dev/kustomization.yaml:12–:15`(`images` 항목 하나 · digest 줄 :15). 머리 주석 :10–:11 — 모노레포 main의 publish-pod 빌드가 dev bump 봇 PR(auto-merge · T074)로 들어오고, 봇은 digest 줄의 hex만 제자리에서 바꾼다.
- prod: `apps/identity-admin/overlays/prod/kustomization.yaml:19–:22`(digest 줄 :22). 머리 주석 :16–:18 — 첫 항목은 사람 seed PR(T075 GP-3)이 넣었고, 이후 prod digest 변경은 promote.yml이 연 PR을 사람이 승인 · 머지한다(FR-038 — auto-merge 금지).
- 이력(`git log origin/main --` 두 파일): 봇 PR #60(2026-11-17 · dev bump) · T075 GP-2(11-19 · dev 첫 배포) · GP-3(11-20 · prod 첫 배포 — 사람 seed). 두 digest 줄의 값이 같다(이 초안이 대조 · 값은 싣지 않는다).
- **결론**: 새 명령(`sentry_smoke`)이 클러스터에서 돌려면 main 발행(U-8) → publish-pod → dev 봇 bump(자동 머지) → promote.yml PR(사람)로 이 두 줄이 차례로 바뀌어야 한다. 매니페스트 구조는 그대로다(C-9).

**U-3 판단 자료(같은 읽기에서)**: `clusters/oci-k3s/apps/platform-tests.yaml:59–:77`(Application `platform-tests` · project `tests` · path `platform/policies/tests` · ns `jt-dev` · prune false · selfHeal true) · 재실행 모델 `:13–:17`(위 §0-2 U-3 근거).

## 3. 권장 설계(부분별)

### D1 범위 · 산출물(묶음별)

| 묶음 | 산출 | 결정 |
|---|---|---|
| (A) 지금 · 결정 0 · 라이브 0 · 자격 0 | ① 이 설계 초안 ② 계약 보정 중 결정 무관 몫(pod-template.md 「django-common 공개 API」 · identity-admin-api.md Sentry 행에 `sentry_smoke` — 「T100 보정」) ③ `sentry_smoke`(시험 먼저 ss-1–ss-7 → 구현 → 템플릿 하네스 1회) ④ 시드 블록 R + 하네스 공통 관문 + README 골격 → 독립 리뷰 → 고침(모의만) ⑤ 서버 번들 가드(픽스처 시험 먼저 sg-* → 구현 — (iii) 표지 목록은 (B)의 VD-T100-10에서 확정) ⑥ gitops 읽기 확인(§2-4) ⑦ Linux A · A′ 기준 빌드(새 의존 0) ⑧ 스크래치 pnpm 해석 VD-T100-4(저장소 lock 변경 0) ⑨ (r1) `sentry-2`(C-17 — 짝 하네스 시험 먼저 → 구현 · 라이브 0) | 없음 |
| (B) U-1 · U-7 답 뒤 | 〔U-1 (a) · U-7 (a) 전제〕 `@sentry/nextjs` 정확 핀 · lock · 시험 먼저 sn-1–sn-5(pk-3 · nc-1–nc-4 · bd-2 고침) → `instrumentation-client.ts` · 순수 옵션 모듈 · 스크럽 · next.config 래핑 · bff-api.md · web.md(+ 미러) 줄 · Linux B 빌드 → VD-T100-1 · 2 · 10 | U-1 · U-7 |
| (C) U-2 · U-3 · U-4 답 뒤 | 블록 W(교차 env 판정 · 프로젝트 번호 대조 — C-18) → 독립 리뷰 → 고침 · secret-rotation DSN 두 행(시험 먼저 rb-1) · (U-3 (b) · (c)일 때) gitops Job · 훅 PR | U-2 · U-3 · U-4 |
| 라이브 전 · U-8 답 뒤(r1) | 〔U-8 (a) 전제〕 통합(사용자 merge commit) → publish-pod → dev bump(봇 자동 머지) → L0 확인 → L1 → LP 승격 PR(사람) → L2 · 기록(build-notes · bootstrap §4 T100). 코드와 사람 gitops PR은 0이다 — digest 줄은 봇과 승격 워크플로가 바꾼다 | U-8 · U-2 · U-3 |
| T093 뒤 | `deploy-web.yml` · `ci.yml` Sentry env · build 뒤 검사(wf-* 시험 먼저) | U-4 · U-7 |
| 바꾸지 않는 것 | `configure_sentry()` 동작(C-12를 받지 않는 한) · identity-admin 운영 urlconf · OpenAPI 스냅샷 · gitops 매니페스트 구조(〔U-3 (a) 전제〕 — digest 줄은 L0 · LP의 bump · 승격이 바꾼다) · wrangler.jsonc · sentry-sdk 판 | — |

### D2 디렉터리 트리(T100 뒤 — 새 것 · 바뀌는 것만)

```
<모노레포>/
├── apps/
│   ├── identity-admin/tests/test_sentry_smoke.py          # 새 (A) ss-7 — pod 설정으로 명령 발견 · 실행(전송 대역)
│   └── web/                                               # (B) — U-1 · U-7 답 뒤(가드만 (A))
│       ├── instrumentation-client.ts                      # 새 — `@sentry/nextjs` 런타임 import의 유일한 자리(C-2)
│       ├── next.config.ts                                 # 바뀜 — 팩터리 + withSentryConfig(`@sentry/nextjs/config`) + 되돌리기 셋(C-5) 〔U-1 (a) · U-7 (a) 전제〕
│       ├── package.json · ../../pnpm-lock.yaml            # 바뀜 — dependencies `@sentry/nextjs` 11.23.0 정확 핀(C-1) 〔U-1 (a) 전제〕
│       ├── scripts/server-bundle-guard.mjs                # 새 (A) — 서버 번들 Sentry 가드 3겹 · 출력 한 줄 · exit 0/1/2(D8)
│       ├── src/observability/sentry-client.ts             # 새 — 순수 옵션 · 스크럽(SDK import 0 · 가칭)
│       └── tests/
│           ├── config.test.ts · boundary.test.ts          # 바뀜 — pk-3 · nc-1–nc-4 도우미 · nc-3 · bd-2(시험 먼저)
│           ├── sentry-client.test.ts                      # 새 — sn-1–sn-5(가칭 · 파일 나눔은 빌드 때)
│           └── server-bundle-guard.test.ts                # 새 (A) — sg-*(픽스처는 실행 중 임시 디렉터리 · C-11)
├── packages/django-common/
│   ├── src/django_common/management/commands/sentry_smoke.py   # 새 (A) — 관리 명령(D4)
│   ├── src/django_common/sentry_smoke_urls.py             # 새 (A) — 스모크 전용 urlconf · 뷰 · SentrySmokeError(가칭)
│   └── tests/test_sentry_smoke.py                         # 새 (A) — ss-1–ss-6
├── specs/003-platform-foundation/
│   ├── contracts/pod-template.md · identity-admin-api.md  # 바뀜 (A · 다른 트랙) — 「T100 보정」 sentry_smoke
│   ├── contracts/bff-api.md                               # 바뀜 (B) — 클라이언트 Sentry 줄
│   └── design/
│       ├── t100-design.md                                 # 새 — 이 문서
│       ├── t100-blocks/r1-sentry-kv-judge.ps1 · harness.ps1 · README.md   # 새 (A)
│       ├── t100-blocks/w1-sentry-kv-seed.ps1              # 새 (C)
│       └── build-notes.md                                 # 바뀜 — T100 절(측정 A · A′ · B · 라이브 기록)
├── docs/runbooks/bootstrap.md                             # 바뀜(라이브 전) — §4 「T100」 절(L0 · L1 · LP · L2 — 다른 작업이 편집 중 — 그 뒤 재기반)
├── docs/runbooks/secret-rotation.md                       # 바뀜 (C) — DSN 두 행 · 조직 토큰 발급 뒤 캘린더 행
├── tests/platform/observability.tests.ps1                 # 바뀜 (A · r1) — 선택 단언 `sentry-2`(C-17)
├── tests/scripts/observability-tests.tests.ps1            # 바뀜 (A · r1) — 짝 사례 s2-*(시험 먼저)
├── tests/scripts/runbooks.tests.ps1                       # 바뀜 (C) — :911 행 이름 목록(시험 먼저 rb-1)
├── .claude/rules/web.md · docs/kr/rules/web_kr.md          # 바뀜 (B) — 한 줄
└── .github/workflows/deploy-web.yml · ci.yml              # (T093 뒤) — Sentry env · build 뒤 검사
<gitops>/                                                  # 매니페스트 구조 변경 0 〔U-3 (a) 전제〕 · overlays/{dev,prod}의 digest 줄은 봇 bump · 승격 PR이 바꾼다(U-8 · §2-4 Q3 · C-9)
```

### D3 identity-admin DSN 경로(코드 0 · 매니페스트 0 — 스모크용 이미지 반영은 D4 · U-8)

1. Sentry `joshtech-admin` → Client Keys: env별 키를 만들고 DSN을 비밀번호 관리자에 둔다 〔U-2 (a) 전제〕.
2. 블록 W가 `vault kv put "-cas=<현재 판>" kv/<env>/sentry/identity-admin -`(JSON stdin)로 v2를 쓴다.
3. ESO가 `refreshInterval` 5m 안에 Secret `identity-admin-env`의 `SENTRY_DSN`을 바꾼다.
4. Reloader가 web+relay · celery를 롤아웃한다(§2-4 Q1).
5. web 프로세스의 wsgi `configure_sentry()`가 True가 되어 예외만 보낸다.

- 기동 전제(충족): `ENV` · `APP_GIT_SHA` · `OUTBOX_SOURCE`(§2-2). DSN이 `Dsn` 꼴이 아니면 web 기동이 실패한다(이름만) — 그래서 블록 W가 꼴을 먼저 본다.
- 이미지(r1): 이 경로는 지금 이미지(T074 발행본 — §2-1)로도 돈다. DSN만 넣어도 web 프로세스의 실오류는 Sentry로 간다. 새 이미지가 필요한 것은 스모크(D4)뿐이다(U-8).
- 범위 밖(기록만): relay · celery 예외는 Sentry로 가지 않는다(〔100-6〕). 로그 · 지표 · `MetricsAbsent`가 덮는다.
- 그대로 지키는 겹 방어: Sentry `query_string`은 요청 키 허용 목록과 마스킹 이름 `query-string`이 겹으로 막는다 — 하나를 바꿀 때 다른 하나를 남긴다(build-notes.md:3731).
- C-12(대기): DB 예외 `DETAIL:` 줄.

### D4 의도적 예외 — 관리 명령 `sentry_smoke`(T073 D28 권고 구체화 · C-7)

- **자리**: `packages/django-common/src/django_common/management/commands/sentry_smoke.py` + 전용 urlconf 모듈(가칭 `django_common/sentry_smoke_urls.py`). 모든 pod 공용이다 — identity-admin `INSTALLED_APPS`에 `django_common`이 있다(settings.py:40). **계약 먼저**: pod-template.md 「django-common 공개 API」(:115–:117) · identity-admin-api.md Sentry 행(:143)에 「T100 보정」.
- **동작**
  1. `configure_sentry()`를 부른다. False면 이름만 실은 `CommandError`(「SENTRY_DSN 비어 있음 = 끔」)로 끝낸다. `configure_otel()`은 부르지 않는다(span 0 → `trace_id` 태그 0 — `sentry-1`은 `request_id`만 본다).
  2. True면 `override_settings(ROOT_URLCONF=<스모크 urlconf>, MIDDLEWARE=[django_common.observability.RequestIdMiddleware])` 안에서 새 `WSGIHandler`로 합성 `GET` 하나를 보낸다. Host = `ALLOWED_HOSTS`의 svc 호스트(`<pod>.<ns>.svc` — 설정에서 읽는다) · `X-Request-ID` = 새 값(수락 꼴 `^[A-Za-z0-9._:-]{1,128}$`). JwtAuth를 빼는 이유: 그대로 두면 401이라 뷰에 닿지 않는다.
  3. 뷰가 고정 문구의 `SentrySmokeError`를 던진다.
  4. 예외는 Django 예외 경로를 지난다 — DjangoIntegration이 잡고 `before_send`가 `request_id` 태그 · 헤더 허용 목록을 적용한다. 응답은 handler500의 problem+json `internal_error`(C-15).
  5. flush 뒤 stdout 한 줄: `sentry_smoke: event_id=<32 hex> request_id=<id> environment=<env>`(DSN · 호스트 0). event_id가 없거나 flush가 실패 · 시간 초과면 비 0. flush 성공의 판정 수단은 sentry-sdk 2.74.0 원문으로 정한다(빌드 확인).
- **운영 urlconf에는 경로가 없다**: OpenAPI 스냅샷 · m2m Ingress 경로 불변 — T073 「계약 밖 고의 500 경로 없음」을 지킨다.
- **이미지 전제(r1 — 리뷰 반영)**: 이 명령은 새 코드라 dev · prod 이미지에 실려야 돈다. 지금 이미지(T074 발행본)에는 없다(§2-1 · §2-4 Q3). 순서 = 통합(U-8) → publish-pod → dev bump(봇 자동 머지 — VD-5 옵션 A) → L1 → promote PR(사람) → L2(§5 라이브 · §9). 그 전에 exec하면 `Unknown command`다(§1-4).
- **실행(〔U-3 (a) · U-8 (a) 전제〕)**: 운영자가 web 컨테이너에서 `kubectl -n jt-<env> exec <pod> -c web -- python manage.py sentry_smoke`(admin kubeconfig). agent-view에는 exec가 없고 에이전트 신원 확장은 금지다(`.claude/rules/infra.md:38`). 세 선택지 모두 이 명령을 그대로 돌린다(실행자 · 자리만 다르다).
- **시험 규율**(django-pod 규칙 §Tests): 패키지 자체 ini(`--tb=short` · `--show-capture=no`)로만 돌린다 · DSN · env 매핑을 `assert` 식에 넣지 않는다 · 전송 대역은 T071의 가로채는 Transport 선례(build-notes.md:3369). django-common이 바뀌므로 템플릿 하네스(`uv run --directory templates/django-pod --locked pytest -q`)를 1회 돌린다 — arm64 Docker 빌드를 포함하니 메모리 여유를 본 뒤 한 번에 하나.

### D5 DSN을 Vault에 넣는 법 — 시드 블록(C-8 · C-14)

- **선례 꼴 그대로**: T098 `t098-blocks`(R · W · 하네스 · README)와 T075 W-2(대상 env 정지점). 파일은 `specs/003-platform-foundation/design/t100-blocks/` 아래 넷 — `r1-sentry-kv-judge.ps1`(R) · `w1-sentry-kv-seed.ps1`(W) · `harness.ps1` · `README.md`.
- **공통 규약**(T080 바이트 사본 · 정적 관문 동일): `& { … }` 한 문장 · `Set-PSDebug -Off` · 세션 고정 · `try`/`finally` · 출력은 `Write-Host`뿐 · 끝 줄 문법. 가드: pwsh 7.5 · 모듈 로깅 4키 · 남는 인자 · 클립보드 기록 · 동기화 · `~/.vault-token` · `VAULT_*` · `vault` 첫 해석. Vault: 도달 · 신원 확인 → root 토큰(보안 입력 · 꼴 검사 · `token lookup`).
- **R(판정 · 쓰기 0 — 결정 무관)**: 대상 env 정지점(가려진 입력 `dev` 또는 `prod` · dev 먼저) → metadata → 키 이름과 `dsn`의 빈 값 여부만 낸다(값 · 해시 0). absent · 삭제 표지 · 키 어긋남은 STOP(T075 시드와 다름 — 원인 확인 전 쓰기 0).
  - 끝 줄 문법(초안): `\Ar1se=(present\(env=(dev|prod), keys=dsn, dsn=(empty|set), version=[0-9]+\)|(WAIT|FAIL|STOP) \S.*)\z`
- **W(쓰기 — 교차 env 판정은 U-2)**
  1. env 정지점 → DSN 보안 입력(붙인 직후 클립보드를 비운다 · 앞뒤 공백만 다듬는다).
  2. 꼴 판정(Vault 0): `\Ahttps://[0-9a-f]{32}@o[0-9]+\.ingest(\.(us|de))?\.sentry\.io/[0-9]+\z` — 구현 때 실제 DSN 꼴로 다시 확인한다. `hvs.` 등 다른 비밀 꼴이면 멈춘다. 교차 env: U-2 (a) = 다른 env 경로의 dsn과 해시가 같으면 멈춤 · (b) = 같아야 정상 · (c) = dev 갈래 없음. 프로젝트 번호 대조(기본 — C-18): ① 운영자 입력 번호 = DSN 끝 번호 ② 다른 env가 실값이면 그 DSN의 끝 번호와도 같다(〔U-2 (a) · (b) 전제〕) — 어긋나면 `STOP project-mismatch`.
  3. 도달 · 신원 → root.
  4. 판정: present v1 빈 dsn → 쓰기 예정 · 같은 해시 → `SKIP present-same` · 다른 실값 → `STOP present-different`(교체는 회전 절차).
  5. 정지점 `seed` → 그 요청에만 `VAULT_MAX_RETRIES=0` → `vault kv put "-cas=<현재 판>" kv/<env>/sentry/identity-admin -`(JSON stdin).
  6. 되읽기 SHA-256 일치 · 새 판 확인. CAS 거부 · 응답 유실 갈래는 T098 W와 같다.
  - 끝 줄 문법(초안): `\Aw1se=(PASS kv/(dev|prod)/sentry/identity-admin v[0-9]+ keys=1 readback=match( \(response-lost — readback\))?|SKIP present-same\(version=[0-9]+\)|(WAIT|FAIL|STOP) \S.*)\z`
  - 프로젝트 번호 대조(기본 — C-18 · r1에서 후보 → 기본 · 위험 R-21): 다른 프로젝트(`joshuatech-web`)의 DSN을 넣는 실수를 쓰기 전에 막는다. 번호는 저장소 · 결과 파일에 적지 않고 출력은 match · STOP만이다. 쓰고 나서 드러내는 쪽은 L1 · L2의 `sentry-2`다(그 event_id가 `joshtech-admin`에 없으면 FAIL). `sentry-1`은 L1(dev)에서만 드러낸다 — 그때는 두 env DSN이 비어 있던 직후라 24 h 창의 출처가 dev 스모크뿐이다. L2에서는 창에 dev 이벤트가 남아 있어 prod 오배치를 가린다.
- **하네스**: 사례마다 격리된 자식 pwsh(env 허용 목록) · 모의 vault · 정적 관문 · SELF-home · SELF-canary · 변이(`-Mutate`) · **결과 파일에 env 값 0**(T098 리뷰 교훈).
- **절차**: 빌드(infra-builder · 라이브 0) → 독립 리뷰 → 고침 → 라이브. 라이브는 운영자(사용자 동석)가 L1에서 dev R → W → R, LP(prod 승격) 뒤 L2에서 prod를 같은 순서로 한다 〔U-2 (a) · U-8 (a) 전제〕.

### D6 web 클라이언트 — `instrumentation-client.ts` + 순수 옵션 모듈(C-2 · C-3 · 〔U-1 (a) 전제〕)

- **파일**: `apps/web/instrumentation-client.ts`(앱 루트 — `app/`과 같은 층). 브라우저에서 하이드레이션 전에만 돈다(Turbopack 클라이언트 진입 `app-next-turbopack`이 불러온다 — 브리프 실측). SDK 런타임(`@sentry/nextjs`)을 import하는 파일은 이것 하나다.
- **만들지 않는 것**: `instrumentation.ts` · `sentry.server.config.*` · `sentry.edge.config.*` · `app/global-error.tsx`. `'use client'` 컴포넌트도 서버에서 SSR되므로, 거기서 `@sentry/nextjs`를 import하면 SDK가 Worker 번들에 들어간다(FR-027 · web.md:15). React 렌더 오류는 브라우저 전역 오류 핸들러가 잡는 범위만 본다 — `global-error`는 SP-2.
- **옵션 조립**: 값은 순수 모듈(가칭 `apps/web/src/observability/sentry-client.ts` — SDK import 0)이 만들고, `instrumentation-client.ts`는 조립만 한다 → node vitest로 정확값을 단언한다(jsdom · happy-dom 추가 0).

| 옵션 | 값(권고) | 근거 |
|---|---|---|
| `dsn` | `process.env.NEXT_PUBLIC_SENTRY_DSN`(빌드 때 인라인). **비면 `Sentry.init`을 부르지 않는다** | 〔U-4 (a) 전제〕 로컬 · PR · 프리뷰 빌드는 끈 상태(DSN이 Environment 범위라 그 빌드에 없다 · 버퍼 Replay CPU도 0) |
| `environment` | `prod`(C-3 초안 제안 — 브리프는 `production`) | DSN은 prod 빌드에만 들어간다(〔U-4 (a) 전제〕) · identity-admin `ENV`와 같은 이름 |
| `release` | `web@<GITHUB_SHA>`(래퍼 `release.name`으로 주입) | identity-admin `<pod>@<sha>` 꼴 · release 이름은 조직 전역이라 접두가 필요하다 |
| `tracesSampleRate` | `0.1` | 문면 · v11은 span streaming 기본(spans 5M/월 한도) |
| `tracePropagationTargets` | `[]` | pod의 `trace_propagation_targets=[]`와 같다 — 같은 출처 `/api/*`에 `sentry-trace` · `baggage`를 붙이지 않는다 |
| Replay | `replaysSessionSampleRate: 0` · `replaysOnErrorSampleRate: 1.0` · `replayIntegration({ maskAllText: true, maskAllInputs: true, blockAllMedia: true })` | 문면 · bff-api.md:131. 네트워크 본문 · 헤더는 opt-in이라 끈 채로 · URL 쿼리는 `beforeAddRecordingEvent` · replay 이벤트 처리기로 지운다 |
| `dataCollection`(v11) | `userInfo: false` · `cookies: false` · `httpHeaders: { request: { allow: ['user-agent'] }, response: false }` · `httpBodies: []` · `urlQueryParams: false` · `stackFrameVariables: false` · `graphQL` · `genAI` · `mcp` · `databaseQueryData` · `queues` 전부 false | v11은 없으면 넓게 수집한다 · 형 = `@sentry/core` 11.23.0 `datacollection.d.ts`(브리프 실측) |
| 로그 | 옵션 없음 · `Sentry.logger` · `consoleLoggingIntegration` 사용 0(sn-3이 원문으로 단언) | v11에서 `enableLogs` 제거(〔100-2〕) |
| `sendClientReports` | `false` | 표본에서 빠진 90%의 보고 비컨이 방문마다 나가지 않게(VD-T100-8로 관찰) |
| `beforeSend` · `beforeBreadcrumb` | URL의 쿼리 · 조각 제거(`request.url` · navigation from/to · fetch/xhr url) · `request.cookies` · 허용 밖 헤더 · `user` 제거 | 심층 방어 — `code` · `state` · `__Host-jt_*` · `Authorization` · `CF-Access-*` 값 0(bff-api.md:130 · web.md:44) |
| `tunnel` | 없음 | 서버 라우트가 생긴다 · 광고 차단기 유실은 받아들인다(research D9) |
| 내보내기 | `export const onRouterTransitionStart = Sentry.captureRouterTransitionStart` | App Router 이동 계측 · 없으면 래퍼가 경고한다 |

- 선택(기본 아님): Replay 지연 로드로 첫 JS를 줄일 수 있다 — VD-T100-8 측정 뒤 판단.

### D7 next.config 래핑 · Worker 바이트(C-4 · C-5 · 〔U-1 (a) · U-7 (a) 전제〕)

- **import 경로**: `withSentryConfig`는 `@sentry/nextjs/config`에서 가져온다(11.23.0 `exports["./config"]` — 브리프 실측). `next.config.ts`는 루트 `@sentry/nextjs`를 import하지 않는다(sn-2 음성 단언).
- **기본 설정에 키 하나**: `productionBrowserSourceMaps: true` — 래퍼는 업로드 자격이 있고 사용자 값이 없을 때만 이 값을 켜므로, 미리 고정하면 토큰 유무가 래핑 결과를 바꾸지 않는다. 무토큰 빌드의 클라이언트 맵은 `sourcemaps.delete: true`가 지운다(브리프 실측). nc-1 키 수 4 → 5.
- **꼴**: 기본 설정 · Sentry 옵션 둘 다 팩터리 · 기본 내보내기 = Next가 부르는 함수(`(phase) => …`). 래퍼가 입력 설정 · 옵션 객체를 직접 바꾸므로 호출마다 새 객체를 넘긴다. 시험이 기본 설정 팩터리를 읽는 꼴(이름 내보내기 또는 별도 모듈)은 Next 16.4.6 설정 적재기가 이름 내보내기를 어떻게 다루는지 원문으로 확인한 뒤 정한다(빌드 확인).
- **경고 억제**: `SENTRY_SUPPRESS_INSTRUMENTATION_FILE_WARNING=1` — 일부러 만들지 않는 `instrumentation.ts`에 대한 빌드마다의 경고.

| 래퍼 옵션 | 값 | 이유 |
|---|---|---|
| `org` · `project` · `sentryUrl` | `joshtech` · `joshuatech-web` · `https://sentry.io/` | US 지역(T096 실측) · 11.13에서 `url` 기본값이 빠졌다 |
| `authToken` | `process.env.SENTRY_AUTH_TOKEN`만 | 파일로 받지 않는다 · `.env.sentry-build-plugin` 금지(번들러 플러그인이 `process.env`에 싣는다 — 브리프 실측 · web.md:45와 같은 이유 · 루트 `.gitignore:44`의 `.env.*`가 이미 무시) |
| `telemetry` | `false` | 플러그인 원격 측정 0 |
| `silent` | `!process.env.CI` | 문서 예시 |
| `buildTimeInstrumentation` | `false` | Next 16 Turbopack에서 기본으로 켜져 서버 의존성 orchestrion 규칙 · 런타임 external을 더한다 |
| `routeManifestInjection` | `{ exclude: [/^\/api\//] }` | 클라이언트 이름 매개변수화에는 페이지 경로만 |
| `widenClientFileUpload` | `true` | 문서 예시 |
| `sourcemaps` | `delete: true` · `ignore`에 `<distDir>/server/**` · `injectDebugIds` · `upload`는 기본값(토큰과 무관하게 같은 값) | 무토큰 빌드도 클라이언트 맵 · `sourceMappingURL`을 지운다 · 서버 맵은 업로드 · 사후 debug ID 주입 둘 다 `ignore`를 따른다(패턴 꼴은 구현 때 확인) |
| `release` | `{ name: GITHUB_SHA ? 'web@' + sha : undefined, create · finalize: 토큰 있을 때만 }` | `create`가 false면 이름은 `release.name`에서만 정한다(env · `git rev-parse`로 대신 채우지 않는다). PR(merge SHA)과 배포(main SHA)는 값이 다르다 |
| `bundleSizeOptimizations` | `excludeDebugStatements` · `excludeReplayIframe` · `excludeReplayShadowDom` = true | 사이트에 iframe · shadow DOM 0 |
| `errorHandler` | 기본 | 업로드 실패는 경고만 · 배포를 막지 않는다 |
| `tunnelRoute` | 없음 | 폐기 예고 · 서버 라우트 |

**11.23.0 래퍼가 하는 일**(브리프 실측 — 요약)
1. `env`에 `_sentry*` 빌드 값(`_sentryRewriteFramesDistDir` · `_sentryRewriteFramesAssetPrefixPath` · `_sentryHasPagesRouter` · 이름이 있으면 `_sentryRelease`).
2. `experimental.clientTraceMetadata`(Next ≥ 15).
3. `serverExternalPackages`에 기본 22개를 덧붙인다.
4. `turbopack`: 값 주입 규칙 둘(`**/instrumentation-client.*` 클라이언트 값 · `**/instrumentation.*` 서버 값 — 파일이 없어 컴파일 효과 0 · 로더 경로는 절대 경로라 `@sentry/nextjs`가 문자열로 실린다) · (기본) orchestrion 규칙 · `debugIds: true`.
5. `compiler.define`에 `bundleSizeOptimizations` 값.
6. `compiler.runAfterProductionCompile` 훅: 릴리스 생성 · debug ID 주입 · 업로드(Turbopack 기본 자산 `.next/server` + `.next/static/chunks`) · 클라이언트 맵 삭제 · `sourceMappingURL` 제거. webpack 갈래에는 기본으로 달지 않는다.
7. `productionBrowserSourceMaps: true`는 업로드 자격이 있고 사용자 값이 없을 때만 켠다.
8. 번들러 갈래는 `process.env.TURBOPACK`(또는 argv `--turbo`)으로만 정한다 — `next build` · `next typegen`이 `auto`를 넣고, vitest가 설정 파일을 바로 평가하면 webpack 갈래로 간다.
9. 입력 설정 · 옵션 객체를 직접 바꾸고 경고 표지를 `process.env`에 남긴다.

**Worker 바이트를 바꾸는 길 일곱**(브리프 실측 · 로컬 산출)

| # | 길 | 종류 | 처리 |
|---|---|---|---|
| ① | orchestrion 빌드 계측(서버 의존성 규칙 · 런타임 external) | 코드 | `buildTimeInstrumentation: false` |
| ② | `serverExternalPackages` 덧붙임 | 번들 경계 | 래핑 뒤 기본 설정 값(`['jose']`)으로 되돌린다(C-5) |
| ③ | Turbopack 네이티브 debug ID(`turbopack.debugIds`) | 코드 — 서버 청크에 붙는지 미확인 | VD-T100-1. 붙으면 `turbopack.debugIds: false` + 사후 주입(서버는 `ignore`로 제외)으로 바꾸고 다시 잰다 |
| ④ | 11.24+의 서버 번들 주입(설치 모듈 판 · route manifest) | 코드 | 11.23.0 정확 핀 · 판을 올릴 때 가드가 판정 |
| ⑤ | 설정 직렬화 — Next는 설정 전체를 `required-server-files.json`에 쓰고 OpenNext는 그것을 define 문자열 · 인라인 매니페스트로 Worker에 넣는다(`env._sentry*` · `turbopack.rules` · `debugIds` · `compiler.define` · `productionBrowserSourceMaps`) | 데이터 | 막을 수 없다 — 줄이고(죽은 서버 값 규칙 · 래퍼가 더한 `experimental` 키 삭제) · 토큰과 무관하게 맞추고 · A/B마다 config diff를 남긴다 |
| ⑥ | 매니페스트 인라인 — `instrumentation-client`가 클라이언트 진입에 들어가 진입 청크 이름(내용 해시)이 바뀌고, OpenNext가 `*-manifest.json`을 Worker에 인라인한다 | 데이터 | 클라이언트에 SDK를 넣는 설계면 어느 것이든 생긴다(래퍼와 무관) · 매니페스트 diff를 남긴다 |
| ⑦ | 빌드마다 바뀌는 값 — 빌드 시각 · 빌드 ID · preview 키 | 잡음 | 같은 커밋을 깨끗한 캐시로 두 번(A · A′) 빌드해 바닥을 잰다 |

- 결론: ①–④는 막을 수 있고 ⑤–⑦은 막을 수 없다 → 「바이트 차이 0」은 어떤 설계로도 이룰 수 없다(W-5 · U-7).
- 남는 차이: 래핑 결과 설정은 토큰 유무와 무관하다(sn-5). 남는 것은 릴리스 이름 값(PR = merge SHA · 배포 = main SHA)과 ⑦뿐이다. **그래도 PR 빌드와 배포 빌드의 서버 번들 바이트는 같지 않다** — PR CI의 가드 · 예산 결과는 배포 빌드를 대표할 뿐이고, 배포 job이 같은 검사를 스스로 다시 돈다.

### D8 서버 번들 Sentry 가드(`apps/web/scripts/server-bundle-guard.mjs` — (A) · C-11)

- 꼴: T088 꼴 — 출력 한 줄 · exit 0(PASS) · 1(걸림) · 2(판정 불가 · 사용 오류). 입력 = `.next` · `.open-next` 디렉터리(인자).
- (i) `.next/server`의 코드 파일(매니페스트 `.js` 제외)마다 `.js.map`이 있고 그 `sources`에 `@sentry/`가 0이다. 평평한 `sources`와 index map `sections[].map.sources`를 둘 다 읽고 퍼센트 디코딩 뒤에 본다(Turbopack은 `@`를 `%40`으로 적는다). 맵이 없는 코드 파일이 있으면 판정 불가(2). (A) 리뷰 보정(2026-12-17): 증거 0도 판정 불가(2)다 — 맵이 있어야 하는 코드 파일이 0이면 `server-empty`, 모든 맵의 `sources`(빈 문자열 · null 제외) 합이 0이면 `map-sources-empty`(바닥은 트리 합 — `chunks/ssr`만의 증거 0은 (iii) · VD-T100-10 양성 짝으로 본다). 계약 정본 = `apps/web/tests/server-bundle-guard.test.ts` 머리 주석.
- (ii) OpenNext esbuild metafile(`handler.mjs.meta.json`) 입력에 `@sentry/`가 0(디코딩 포함 · pnpm 경로 포함) — external로 남은 Sentry 패키지를 잡는다.
- (iii) Worker 텍스트에서 인라인 데이터(설정 define 문자열 · 인라인 매니페스트 문자열)를 빼고 SDK 런타임 표지(후보 `sentry.javascript.` · `__SENTRY__`)를 본다 — 최종 목록은 VD-T100-10(양성 짝에서 걸리고 음성 짝에서 안 걸리는 것).
- 피해야 할 거짓 판정: Worker 텍스트를 `@sentry/` 문자열로 훑으면 ⑤ 때문에 늘 걸린다(거짓 양성) · metafile만 보면 Turbopack이 서버 청크에 이미 묶은 SDK를 놓친다(거짓 음성 — Next 기본 서버 external의 Sentry는 `@sentry/profiling-node` 하나뿐이라 `'use client'` 파일의 import가 SSR 청크에 묶인다).

### D9 CI 연결(T093 `deploy-web.yml` · `ci.yml` 위 — T093 뒤 · C-6 · 〔U-4 (a) · U-7 (a) 전제〕)

- **deploy job**(Environment `production` — main만 · 승인자 없음): build 스텝 env에만 `SENTRY_AUTH_TOKEN: ${{ secrets.SENTRY_AUTH_TOKEN }}` · `NEXT_PUBLIC_SENTRY_DSN: ${{ vars.<웹 DSN 변수> }}`(〔U-4 (a) 전제〕 · 가칭 `SENTRY_WEB_DSN` — (b)면 `secrets.`) · 경고 억제 env. job · workflow 수준에는 두지 않는다 · `wrangler deploy` 스텝은 토큰을 받지 않는다.
- **build 뒤 검사 넷**(deploy 전 · 같은 job): bundle-budget(T093) · 서버 번들 가드(D8) · 토큰 부재(`.open-next` · `.next`에 토큰 값 0 — 출력 0 · 토큰을 argv에 싣지 않는다 · 배포 job만) · `.open-next/assets`에 `.map` 0(+ `sourceMappingURL` 주석 0).
- **PR(ci.yml web job)** · **preview job**: 토큰 · DSN 0 → 업로드 0 · init 0. bundle-budget · 가드 · `.map` 0은 같다.
- **업로드 순서**: `opennextjs-cloudflare build` → `pnpm build` → `next build`(Turbopack) → 훅이 업로드 · 맵 삭제 → OpenNext가 `.next/static`을 `.open-next/assets`로 복사(맵이 공개 자산에 남지 않는다 — VD-T100-3).
- `pnpm install --frozen-lockfile --ignore-scripts`와 맞는다(v11 플러그인 CLI = 순수 JS — 〔U-1 (a) 전제〕).
- TE env(t091 C-23)는 그대로 둔다 — Sentry 원격 측정은 `telemetry: false`가 따로 끈다.

### D10 문서 · 계약 · 규칙 보정 목록

| 때 | 파일 | 보정 |
|---|---|---|
| (A) — 다른 트랙 | contracts/pod-template.md :115–:117 | django-common 공개 API에 명령 `sentry_smoke` 「T100 보정」 |
| (A) — 다른 트랙 | contracts/identity-admin-api.md :143 | Sentry 행에 스모크 수단 한 문장 |
| (A) | design/build-notes.md | T100 절 — A · A′ 측정 · gitops 재확인 한 줄(C-10) |
| (A · r1) | tests/platform/observability.tests.ps1 · tests/scripts/observability-tests.tests.ps1 | `sentry-2`(C-17) — 짝 하네스 시험 먼저 · 머리 주석의 단언 목록 · 수 20 → 21 |
| (B) | contracts/bff-api.md :131 | 〔U-1 (a) 전제〕 클라이언트 Sentry 줄(`dataCollection` · 전파 0 · 래퍼 불변식 · DSN 빌드 주입) |
| (B) | `.claude/rules/web.md` :15 + `docs/kr/rules/web_kr.md` | 한 줄(import 간선 둘 · 서버 번들 가드) |
| (B) 뒤 | AGENTS.md 명령 표(+ 미러) | 가드 실행 명령 행(후보) |
| (C) | docs/runbooks/secret-rotation.md · tests/scripts/runbooks.tests.ps1:911 | DSN 두 행(identity-admin — U-2 · web — U-4) · 시험 먼저 rb-1 |
| 조직 토큰 발급 뒤 | docs/runbooks/secret-rotation.md 캘린더 | `SENTRY_AUTH_TOKEN` 발급일 + 1년(:50 문구대로) |
| 라이브 전 | docs/runbooks/bootstrap.md §4 | 「T100」 절(실행 꼴 · 기록 칸 — L0 통합 · bump 관찰 · L1 · LP 승격(:575–:586 절차를 따른다) · L2 · `sentry-2` 판정 · VD-UD7a-1) — 지금 다른 작업이 편집 중이라 그 뒤 재기반 |
| U-8 답 뒤 | design/build-notes.md 「T100」 · report 〔100-9〕 | 통합 일시 · 머지 커밋 · bump · 승격 PR 번호와 시각 · VD-UD7a-1 결과(dev · prod) · C-16 관찰 |
| C-12를 받으면 | contracts/pod-template.md :83 | `before_send`의 DB 예외 줄 처리 |
| `/finish` | report.md | 〔100-n〕 |

## 4. 판 · 발행일(브리프 §4 — 2026-12-16 레지스트리 조회 · 이 초안은 다시 조회하지 않았다)

| 구성요소 | 판 | 발행(UTC) | 14일 문턱(이 초안 시각 기준) | 비고 |
|---|---|---|---|---|
| `@sentry/nextjs` **권고** 〔U-1 (a) 전제〕 | **11.23.0** | 2026-12-02T13:59:58.814Z | 2026-12-16T13:59:58Z — **지났다**(lock 커밋 · 통합 · 머지 모두 문턱 뒤가 된다) | peer next `^14.0 \|\| ^15.0.0-rc.0 \|\| ^16.0.0-0` · engines(Node 24 ✓) · npm provenance 이력 없음(trustPolicy 강등 아님) |
| 〃 대안(v11) | 11.22.0 | 2026-12-01T20:11:19Z | 지났다(12-15T20:11Z) | 11.23과 Next 관련 차이 없음 |
| 〃 11.24.0 | — | 2026-12-07T19:41:58Z | 2026-12-21T19:42Z 뒤 | 서버 번들에 설치 모듈 판 주입 · `sourcemaps.disable` · `deleteSourcemapsAfterUpload` 폐기 예고 → 올릴 때 VD |
| 〃 최신(12-16 조회) | 11.27.0 | 2026-12-11T15:18:34Z | 2026-12-25T15:19Z 뒤 | route manifest를 서버 번들에 주입 · 11.25.0(12-09) · 11.26.0(12-10)도 미달 |
| 〃 v11 GA | 11.0.0 | 2026-09-23 | — | `sendDefaultPii` → `dataCollection` · `enableLogs` 제거 · `withSentryConfig` → `/config` |
| 〃 v10 최신 충족 | 10.78.0 | 2026-10-28T16:59:00Z | 지났다 | 유지보수 라인 · 10.78.1(12-14T14:04Z)은 2026-12-28T14:04Z 뒤 |
| `sentry`(CLI SDK · 전이) | `^0.50.0` → 0.51.0 | 2026-11-24 | pnpm 숙성 3일 충족 | 순수 JS(`bin` = cjs) · 설치 스크립트 0 |
| sentry-sdk(Python) | **2.74.0 유지** | 2026-11-05 | 충족 | 판 올림 범위 밖(완성 먼저) · 2.x 최신 2.78.0(12-09) · 3.1.0(12-10)은 django-common 상한 `<3` 밖 |
| next · OpenNext · wrangler | 16.4.6 · 1.20.19 · 4.168.0 | ADR 0011 | — | 그대로 |

- 12-16 조회 뒤 나온 판 · 보안 권고는 이 초안이 모른다 → (B) 설치 직전에 컨트롤러가 레지스트리와 권고를 다시 본다(VD-T100-4와 함께).
- **Sentry Developer 플랜**(〔브리프 §4〕 — 2026-12-16 가격표): errors 5k/월 · spans 5M · replays 50 · logs 5 GB · attachments 1 GB · 사용자 1 · 30일 lookback(= 문면 「보존 30일」) · 프로젝트 무제한 · 알림은 이메일만. Developer에서 되는 것 = 스파이크 보호 · Inbound Filters · IP 필터. DSN 키별 rate limit · 메시지/릴리스 필터는 Business 이상. 가격표의 「API: Developer = No」와 본문 「All plans include API access」가 모순이다 — T096이 읽기 토큰으로 events API를 실측했으므로 API 의존을 유지한다(VD-T100-9 · 위험 R-10).

## 5. 시험 먼저 계획

- 원칙: 바뀐 불변식을 먼저 시험에 쓰고 빨강을 본 뒤 구현한다. 사례는 값을 출력하지 않는다(실패 메시지는 id · 규칙만).
- **T091 시험의 처리**(〔U-7 (a) 전제〕 · 지우지 않고 새 불변식으로 고친다 — §0-5 #5): pk-3(금지 규칙 → 「`@sentry/nextjs` 하나만 허용 · 정확 판」) · `loadNextConfig` · `importDefault`(기본 내보내기가 함수가 된다 → 기본 설정 팩터리를 읽는 꼴로) · nc-1(키 4 → 5) · nc-2(키 줄 1 · 주석 — C-5 대입 꼴이면 그대로) · nc-3(기본 설정 기준 — 래핑 결과는 sn-5) · nc-4(기본 설정 기준) · bd-2(필수 파일에 `instrumentation-client.ts`).

**web(`apps/web/tests` · vitest · node)**

| id | 단언 | 처음 빨강의 이유 | 묶음 |
|---|---|---|---|
| sn-1 | dependencies에 `@sentry/nextjs` 정확 판 `11.23.0` · 그 밖 `@sentry/*` 0 〔U-1 (a) 전제〕 | 의존 없음 | (B) |
| sn-2 | 〔U-1 (a) · U-7 (a) 전제〕 `@sentry/*` import 간선이 정확히 둘(C-2) · 그 밖 0(`next.config.ts`의 루트 `@sentry/nextjs` import 포함) · `instrumentation.*` · `sentry.*.config.*` · `app/**/global-error.*` 0 · bd 스캐너 재사용. 양성 짝: next.config 꼴 파일의 루트 import · 임시 `'use client'` 파일의 import · 다른 파일의 `/config` import가 걸린다 | 파일 없음 | (B) |
| sn-3 | 〔U-1 (a) 전제〕 순수 옵션 모듈 정확값(D6 표) · DSN이 빈 값이면 init 0 · `Sentry.logger` · 로깅 통합 0(원문 스캔) | 모듈 없음 | (B) |
| sn-4 | 스크럽: SENTINEL(쿼리 `code` · `state` · 쿠키 `__Host-jt_*` · `Authorization` · `CF-Access-*`)이 이벤트 · 브레드크럼 · replay URL 어디에도 0. 양성 짝: 쿼리 없는 URL은 그대로 | 모듈 없음 | (B) |
| sn-5 | `next.config.ts` 래핑(아래) 〔U-7 (a) 전제〕 | 래핑 없음 | (B) |
| sg-1… | 가드 픽스처(아래) · 사용 오류 → 2 | 스크립트 없음 | (A) |
| wf-… | `deploy-web.yml` 정적(아래) | 스텝 없음 | T093 뒤 |

- **sn-5 세부**(〔U-1 (a) · U-7 (a) 전제〕): 사례마다 `process.env.TURBOPACK='auto'`를 넣고 끝나면 되돌린다 · 경고 표지 env(`__SENTRY_MISSING_INSTRUMENTATION_FILE_WARNING_SHOWN__`)를 지운다 · `GITHUB_SHA` 고정 · cwd = `apps/web` · 네트워크 0 · git 실행 0.
  - Turbopack 갈래 래핑 결과(토큰 없음 · 더미 토큰 두 모드): `serverExternalPackages` = 기본 설정 값(`['jose']`) · `experimental` = 기본 설정 값(지금 없음 — C-5 보정) · `headers` · `rewrites` · `webpack` 0 · `turbopack.rules` 키가 정확히 `**/instrumentation-client.*` 하나 · `compiler.runAfterProductionCompile` = 함수 · `compiler.define` = bundleSizeOptimizations 값 · `productionBrowserSourceMaps` = true · **두 모드의 래핑 결과가 같다**(함수는 형만 비교).
  - Sentry 옵션 정확값: `telemetry: false` · `buildTimeInstrumentation: false` · `sourcemaps.delete: true` · `authToken`은 env에서만. 같은 팩터리를 두 번 불러 래핑해도 결과가 같다(입력 · 옵션 변경 누수 0).
  - webpack 갈래 대조(`TURBOPACK` 없음): `webpack` 함수가 붙고 turbopack 규칙 · 훅 0 — 시험이 갈래를 실제로 고정한다는 짝. 실제 빌드의 갈래는 VD-T100-2.
- **sg 세부**(픽스처 = 실행 중 임시 디렉터리 — C-11): (i) 서버 맵 `sources`에 `@sentry/` 또는 `%40sentry/` → 1 · index map `sections` 안 → 1 · 코드 파일 맵 없음 → 2 · 매니페스트 `.js`의 맵 없음 → 0. (ii) metafile 입력에 `node_modules/@sentry/…`(pnpm 경로 포함) → 1. (iii) Worker 텍스트에 SDK 표지 → 1 · 인라인 설정 문자열 안의 `@sentry/nextjs` 로더 경로 · `__SENTRY_SERVER_MODULES__`만 → 0(음성 짝).
- **wf 세부**(T093 뒤 · 〔U-4 (a) 전제〕): 토큰 · DSN 변수는 deploy job build 스텝 env에만 · `ci.yml` · preview job 0 · build 뒤 검사 넷 · deploy 스텝은 토큰 0 · 토큰 부재 검사가 토큰을 argv에 싣지 않는다.

**bundle-budget 영향 판정(〔U-7 (a) 전제〕)**
1. **단정(가드)**: 서버 번들 가드 PASS(3겹 모두 0). 먼저 실빌드 양성 짝 · 음성 짝으로 가드가 실제로 걸리는지 본다(VD-T100-10).
2. **측정(기록)**: Linux 컨테이너에서 OpenNext 빌드 셋 — A = T100 직전 커밋 · A′ = A를 깨끗한 작업 트리 · 캐시로 다시 · B = T100. 셋마다 T088 방식 `gzip_bytes`(gzip -9 합 · `.js .mjs .wasm .bin`) · `required-server-files.json` `.config` diff(키 경로) · 인라인 매니페스트 diff · `.next/server` 코드 파일 목록 · 바이트 diff를 build-notes에 남긴다(T093 뒤에는 CI 두 실행의 요약 줄도). TE env · `.env*` 0 전제 그대로.
3. **판정**: 가드 PASS · 예산 ≤ 2.5 MiB · 서버 코드 파일이 A와 B에서 같다(VD-T100-1의 debug ID 몫이면 D7 ③대로 고치고 다시 잰다) · A↔A′ 덩이는 ⑦ 자리뿐 · A↔B 덩이는 ⑤ · ⑥ · ⑦ 자리뿐. 하나라도 어긋나면 원인 · 크기 · 대안을 표로 여쭌다.
4. **불변**: `/ko` · `/en` · `/ja`는 프리렌더(정적)로 남는다. `e2e/hello.spec.ts` 로컬 초록은 회귀 확인만(DSN 없음 = init 0).

**django(`packages/django-common/tests` · `apps/identity-admin/tests`)**

| id | 단언 | 묶음 |
|---|---|---|
| ss-1 | DSN이 빈 값이면 비 0 · 이름만 실은 메시지 · 이벤트 0 · 전송 대역 호출 0 | (A) |
| ss-2 | 가짜 DSN + 전송 대역이면 오류 이벤트 정확히 1 · 예외 형 `SentrySmokeError`(고정 문구) · `tags.request_id` 꼴 `^[A-Za-z0-9._:-]{1,128}$`이고 stdout 값과 같다 · `environment` = `ENV` · `release` = `<pod>@<sha>` | (A) |
| ss-3 | 응답 = 500 problem+json `internal_error`(handler500 경로 — `capture_exception` 직접 호출이 아님을 증명 · C-15) | (A) |
| ss-4 | 이벤트 `request` = 허용 키 · 헤더 허용 목록만 · 쿼리 · 쿠키 · 본문 · user 0 | (A) |
| ss-5 | 격리: 명령 뒤 `ROOT_URLCONF` · `MIDDLEWARE` 원상 · pod 운영 urlconf로는 스모크 경로가 404 · OpenAPI 스냅샷 불변 | (A) |
| ss-6 | stdout 정확히 한 줄 · DSN · 호스트 0 · flush 실패 · 시간 초과 · event_id 없음 → 비 0 | (A) |
| ss-7(pod) | identity-admin 설정으로 `call_command('sentry_smoke')`가 발견 · 실행된다(전송 대역). identity-admin 시험 묶음이 컨테이너를 띄우는지 빌드 때 확인 — 띄우면 메모리 여유를 보고 한 번에 하나 | (A) |

- 빨강: 명령이 없으면 `Unknown command`. pytest 실행 규약(`--tb=short` · `--show-capture=no` · 패키지 ini)은 그대로.

**시드 블록 하네스(`t100-blocks/harness.ps1`)**

| id | 단언 | 묶음 |
|---|---|---|
| sb-static | 정적 관문(T080 바이트 사본 · 문장 꼴 · 끝 줄 문법) | (A) |
| sb-guard | pwsh 7.5 · 모듈 로깅 4키 · 남는 인자 · 클립보드 · `~/.vault-token` · `VAULT_*` · `vault` 첫 해석 | (A) |
| sb-r | R 판정 갈래(present empty · present set · absent · 삭제 표지 · 키 어긋남 · 읽기 오류) · env 정지점 · 값 · 해시 출력 0 | (A) |
| sb-self | SELF-home · SELF-canary · 결과 파일 env 값 0 · 변이(`-Mutate`) | (A) |
| sb-w | W 갈래(꼴 · 다른 비밀 꼴 STOP · 교차 env(U-2) · 프로젝트 번호 ① · ② 어긋남 STOP(C-18) · SKIP present-same · STOP present-different · CAS 거부 · 응답 유실 · 되읽기) | (C) |

**플랫폼 검사 `sentry-2`(짝 하네스 `tests/scripts/observability-tests.tests.ps1` · 모의 응답 · C-17 · r1)**

| id | 단언 | 묶음 |
|---|---|---|
| s2-1 | 입력 env 셋이 모두 없으면 SKIP · curl 호출 0 | (A) |
| s2-2 | 일부만 있거나 꼴 밖(event_id가 32 hex 아님 · environment가 `dev` · `prod` 밖 · request_id가 수락 꼴 밖)이면 보내지 않고 FAIL | (A) |
| s2-3 | 응답 404 → FAIL 「이 프로젝트에 없음」(다른 프로젝트 DSN — R-21) | (A) |
| s2-4 | 200인데 `environment` 태그가 기대와 다르면 FAIL(L2에서 dev 이벤트를 고른 경우) · `request_id` 태그가 다르거나 없으면 FAIL | (A) |
| s2-5 | 200이고 둘 다 같으면 PASS · 출력 줄에 event_id · request_id · 토큰 값 0(마스킹 그대로) | (A) |
| s2-6 | 단언 수 20 → 21 · 토큰 없는 실행은 여전히 전부 SKIP(exit 0) | (A) |

**문서**: rb-1 — `runbooks.tests.ps1:911`의 행 이름 목록에 DSN 두 행을 먼저 넣는다(U-2 · U-4 답 뒤 · (C)).

**라이브(사용자 동석)**

| 회차 | 시점 | 확인할 것 |
|---|---|---|
| L0 | U-8 답 뒤 · 과제 경계(r1 · 〔U-8 (a) 전제〕) | C-10 재확인 → 통합 PR(기능 브랜치 → main · merge commit · CI 초록 · 사용자 머지 — T074 D17) → main push가 publish-pod를 부른다(paths — publish-pod.yml:73–:81) → publish · 단언 · attest → bump job → dev bump PR 봇 자동 머지(VD-5 옵션 A — gitops-repo.md:91) → Argo sync `jt-dev` → Deployment 둘 새 ReplicaSet Ready · 실행 이미지 digest = 발행 digest(agent-view) → VD-UD7a-1(dev — 재는 법 = t086-design.md:785 · 정정 노트 28: 옛 celery 파드가 끝나고 30 s 뒤) → 기존 라이브 검사(run-platform-tests) 회귀 0. 하나라도 어긋나면 멈춘다(L1로 가지 않는다) |
| L1 | dev — L0 PASS 뒤 | R(present v1 · `dsn=empty`) → W(seed) → R(v2 · `dsn=set`) → ES `SecretSynced` · 롤아웃(agent-view) → 스모크(stdout의 event_id · request_id는 그 셸에만) → **`sentry-2`**(event_id가 `joshtech-admin`에 있고 `environment` = `dev` · `request_id` 태그 = stdout 값 — 일치 여부만 기록) · `sentry-1` PASS(AC3 — 이 시점 24 h 창의 출처는 dev 스모크뿐이라 dev 증거도 된다) · 첫 이벤트의 키 · 태그 이름 목록(값 0 — VD-T100-11) |
| LP | prod 승격 — L1 PASS 뒤(r1 · 〔U-8 (a) 전제〕) | 운영자: promote.yml 실행 → 검사 실행 승인 → 렌더 diff 확인 → 관문 승인 → 머지(`--match-head-commit` · auto-merge 0 — 런북 bootstrap.md:575–:586) → Argo sync `jt-prod` → 새 ReplicaSet Ready · 실행 digest = dev와 같은 digest → VD-UD7a-1(prod). promote.yml이 끝까지 도는 첫 실행이다 — 관찰은 T115 참고로만 남긴다(C-16). ③은 지금 계약대로 `--owner`다(gitops-repo.md:94 · R-24) |
| L2 | prod — LP PASS 뒤 | R → W → R → ES · 롤아웃 → 스모크 → **판정은 `sentry-2`다**(event_id가 `joshtech-admin`에 있고 `environment` = `prod` · `request_id` 태그 = stdout 값). `sentry-1`은 environment를 거르지 않아(observability.tests.ps1:996–:997) L1 뒤 24 h 안에는 dev 이벤트로 PASS한다 — prod 증거로 세지 않고 기록만 한다 · VD-T100-11(prod) |
| L3 | T093 첫 prod 배포 | 업로드 로그 · 릴리스 `web@<sha>` · 아티팩트 번들 · assets `.map` 0 · 토큰 부재 검사 PASS |
| L4 | T094 뒤 | 브라우저 오류 1건(Playwright `page.evaluate` 안 비동기 throw) — 기호화된 스택 · Replay 마스킹 · 쿼리 · 쿠키 · 사용자 정보 0 |

## 6. 운영자 작업(사용자)

0. **main 통합(L0 · 〔U-8 (a) 전제〕 — r1)**: 과제 경계에서 통합 PR을 merge commit으로 머지한다(T074 D17 — squash · rebase 0 · 브랜치 삭제 버튼 0). 그 뒤 publish-pod 실행과 dev bump PR 자동 머지를 GET으로 본다(컨트롤러가 대신 읽어도 된다).
1. **Sentry `joshtech-admin` → Client Keys(DSN)**: 키 2개(dev · prod)에 이름을 지정하고 DSN 둘을 비밀번호 관리자에 둔다 〔U-2 (a) 전제〕.
2. **Sentry `joshuatech-web`**: 기본 키 DSN을 GitHub Environment `production` **변수**에 넣는다 〔U-4 (a) 전제〕.
3. **조직 토큰(Organization Token · 스코프 `org:ci` 고정)** 발급: 릴리스 생성 · 소스맵 업로드만 덮는다(개인 토큰은 만든 사람이 빠지면 무효라 CI에 권장되지 않는다). Environment `production` **비밀** `SENTRY_AUTH_TOKEN`에 넣는다(저장소 · 조직 수준 비밀 금지). 회전 캘린더에 발급일 + 1년을 적는다(secret-rotation.md:50).
4. **프로젝트 설정**(〔U-5 전부 켬 전제〕): 두 프로젝트 IP 저장 끔(Prevent Storing of IP Addresses) · 기본 데이터 스크러버 유지 · web Allowed Domains = `joshuatech.dev`(기본 `*` — 메뉴 위치는 UI에서 확인) · Inbound Filters 4종(브라우저 확장 · localhost · 레거시 브라우저 · 크롤러) · 스파이크 보호 · 기본 알림(새 이슈 이메일) · 30일 보존 확인.
5. **Vault 시드**(〔U-2 (a) 전제〕): L1에서 dev R → W → R, LP 뒤 L2에서 prod를 같은 순서로. T084 전이라 root 토큰. 블록 README의 창 체크리스트를 따른다.
6. **스모크**(〔U-3 (a) · U-8 (a) 전제〕): `kubectl exec`로 dev(L1) → prod(L2) 각 1회 — 명령이 든 이미지가 그 env에 반영된 뒤(L0 · LP)에만. 출력 한 줄의 event_id · request_id는 `sentry-2` 입력으로 그 셸에만 넘기고, 기록에는 일치 여부만 남긴다. 스모크 이슈는 확인 뒤 정리한다(다음 스모크가 같은 이슈로 묶이는지 · 재발 알림이 오는지를 L1에서 본다).
7. **판정 `sentry-2` · `sentry-1`**: 읽기 토큰을 `Read-Host -AsSecureString`으로 그 셸에만 넣고, 스모크 줄의 세 값을 `sentry-2` 입력 env(C-17)로 넣은 뒤 `observability.tests.ps1`을 돌린다(파일 머리 :6–:8의 꼴 — 끝나면 env를 지운다) — 또는 tester 실행 때 넘긴다. T102 전 24 h 안에 dev 스모크 1회.
8. **push 확인**(관례) · 배포 뒤 L3 · T094 뒤 L4.
9. **prod 승격(LP · 〔U-8 (a) 전제〕 — r1)**: L1 PASS 뒤 promote.yml 실행 → 검사 실행 승인 → 렌더 diff 확인 → 관문 승인 → 머지(런북 bootstrap.md:575–:586 — auto-merge 0). 그 뒤 L2(작업 5 · 6 · 7의 prod 갈래).

## 7. VD(검증 후 결정 — 기본값 + 실측 시점)

| id | 무엇을 | 기본 가정 | 언제 · 누가 |
|---|---|---|---|
| VD-T100-1 | Worker 차이의 원인 분해(A · A′ · B — §5 판정 2). 특히 Turbopack 네이티브 debug ID가 서버 코드 파일(→ Worker)을 바꾸는가 | 목표는 서버 코드 파일 A = B · 붙으면 D7 ③ | 구현 중 · 컨트롤러(Linux 컨테이너 — A · A′는 (A) · B는 (B)) |
| VD-T100-2 | 〔U-7 (a) 전제〕 OpenNext 빌드가 래핑 설정(되돌린 externals · 죽은 규칙 삭제 · 함수 내보내기 · 훅)으로 성공하고 페이지 셋이 정적으로 남는가 · 실제 빌드가 Turbopack 갈래인가(결정적 확인 = 산출 `required-server-files.json`의 `turbopack.rules`에 클라이언트 값 규칙 · 빌드 로그 After Production Compile 줄은 보조) | 성공 · Turbopack | 구현 중 · 컨트롤러 |
| VD-T100-3 | 토큰 빌드: 업로드 · 맵 삭제 · `sourceMappingURL` 제거 · assets `.map` 0 · 릴리스 생성 | 원문 흐름대로 | T093 첫 prod 배포 · CI 로그(L3) |
| VD-T100-4 | pnpm 해석(숙성 3일 · trustPolicy · exotic)으로 추가가 통과하는가 · lock 증가량 · 새 설치 스크립트 이름 — 11.23.0과 10.78.0 둘 다(U-1 판단 자료) | 통과(provenance 이력 없음) | (A) · 스크래치 사본(저장소 lock 변경 0) · **결과(2026-12-17 스크래치 · pnpm 10.34.9 · 저장소 해석 설정)**: 둘 다 해석 통과(TRUST_DOWNGRADE · EXOTIC · NO_MATURE 0 — U-6 불발). 실 잠금 증가 11.23.0 +77(일반 32 · 플랫폼 45 · 삭제 0) / 10.78.0 +153(webpack 5 자동 peer 설치 49 포함). 설치 스크립트: 11.23.0 = Linux · Windows 실행 0 / 10.78.0 = `@sentry/cli` postinstall + 플랫폼 바이너리 8. deprecated 추가 11.23.0 0 / 10.78.0 3. 직접 의존은 둘 다 14일 충족(11.23.0 14.42일). **전이 의존 14일 미달**: 11.23.0 실 잠금 28(rollup 4.71.0 + 플랫폼 26 + `@rollup/pluginutils` 5.6.1 — 2026-12-27T10:01:24Z에 충족) · 10.78.0 42 → `minimumReleaseAge 20160`으로 한 번 해석하면 미달 0(rollup 4.69.3 · pluginutils 5.5.1 · +76). 새로 본 것: Sentry를 더하면 next의 선택 peer `@opentelemetry/api`가 묶여 next 인스턴스 경로가 바뀌고 `tracer.js`의 `require('@opentelemetry/api')`가 npm 패키지로 풀린다 → (B) Linux B 빌드에서 Worker에 실리는지 · 바이트를 기록하고 가드 (iii)가 오판하지 않는지 본다(D7 일곱 길 밖의 「의존 그래프」 길). 브리프 §4 정정: `sentry` `^0.50.0`은 0.50.0으로 풀린다(0.x 캐럿) · v10 줄에 10.78.1(12-14) · 10.78.2(12-16) 새 판(숙성 미달) |
| VD-T100-5 | events 목록 API 기본 응답(`full` 없이)에 `tags`가 실리는가(`sentry-1` 전제) | 실린다 | L1 첫 스모크 뒤 |
| VD-T100-6 | dev · prod pod가 Sentry ingest(외부 443)에 닿는가 | 닿는다(§2-4 Q2 — 정책 확인) | L1 · L2 스모크 결과(`sentry-2` — env별) |
| VD-T100-7 | 브라우저 이벤트: 쿼리 · 쿠키 · 사용자 정보 0 · 기호화 · Replay 마스킹 | 설정대로 | T094 뒤(L4) |
| VD-T100-8 | 클라이언트 JS 증가량 · 표본 제외 비컨 유무(`sendClientReports` 효과) · Replay의 sessionStorage 사용 | 수십 KB gzip(Replay가 가장 큼) — 기록만 | 구현 중 · L4 |
| VD-T100-9 | Developer 플랜 API 접근(가격표 모순) | 된다(T096 실측) | L1 |
| VD-T100-10 | 가드 실빌드 짝 — 양성: 임시 `'use client'` 컴포넌트의 `@sentry/nextjs` import에 (i) · (iii)이 걸리고, 임시 external 꼴(서버 라우트 import + `serverExternalPackages` 추가)에 (ii)가 걸리는가 · 음성: 정상 B 빌드는 0인가(인라인 설정의 `@sentry/nextjs` 문자열에 걸리지 않는가) · (iii) 표지 목록 확정 | 걸린다 · 0 | 구현 중 · 컨트롤러(스크래치 — 커밋 0) |
| VD-T100-11(새) | 실제 도착한 identity-admin 이벤트의 최상위 키 · 태그 이름 목록(값 0) — 스크럽이 라이브 경로에서도 ss-4와 같은가 | 같다 | L1 · L2(r1 — prod 경로도 본다) |
| VD-T100-12(r1) | 읽기 토큰으로 `GET api/0/projects/<org>/<proj>/events/<event_id>/`가 200을 주고 `tags`에 `environment` · `request_id`가 실리는가 · 다른 프로젝트의 event_id면 404인가 · 스모크 뒤 몇 분 안에 조회되는가(도착 지연) — `sentry-2`의 전제(C-17) | 200 · 둘 다 실린다 · 404 · 수 분 안(늦으면 다시 돈다) | L1 첫 스모크 뒤(L2 전) |

## 8. 위험

| id | 위험 | 대응 |
|---|---|---|
| R-1 | 승인 문면 편차(`enableLogs`) 〔U-1 (a) 전제〕 | U-1에서 편차 기록 · sn-3이 효과 고정 |
| R-2 | 〔U-1 (a) 전제〕 Sentry 릴리스 주기가 빠르다(주 2회 이상) · 11.24+는 서버 번들에 주입한다 | 정확 핀 · Renovate `automerge: false` · 서버 번들 가드 · Sentry 묶음 규칙은 T116 후보 |
| R-3 | Worker 바이트 차이는 반드시 생긴다(⑤ · ⑥ · ⑦) → 「영향 0」 문면과 어긋나 보인다 | U-7을 지금 결정 · A · A′ · B 원인 분해 기록(VD-T100-1) |
| R-4 | 〔U-7 (a) 전제〕 래퍼가 T091 불변식을 깬다(externals · experimental · 입력 · 옵션 객체 변경) · 번들러 갈래 오판으로 시험이 엉뚱한 갈래를 본다 | C-5 되돌리기 · 팩터리 + sn-5(TURBOPACK 고정 · webpack 대조) |
| R-5 | 〔U-1 (a) 전제〕 v11 기본 수집이 넓어 설정을 빠뜨리면 쿠키 · 쿼리 · 사용자 정보가 나간다 | `dataCollection` 명시 + 스크럽 + sn-4 SENTINEL |
| R-6 | 공개 DSN 남용(가짜 이벤트로 5k 한도 소진) | 〔U-5 전부 켬 전제〕 Allowed Domains · Inbound Filters · 스파이크 보호 · 키 회전(키별 rate limit은 플랜 밖) |
| R-7 | 광고 차단기가 ingest를 막아 유실 | 수용(tunnel은 서버 라우트 — 금지) |
| R-8 | 개인정보 국외 이전(Sentry US) | 〔U-5 전부 켬 전제〕 IP 저장 끔 · 텍스트 마스킹 · 쿠키 · 쿼리 0 · 처리방침 고지 필요 여부는 로그인 사용자 공개 시점(SP-2)에 사용자가 판단 |
| R-9 | `SENTRY_AUTH_TOKEN` 노출 | Environment · 스텝 범위 · 조직 토큰 `org:ci` · 산출물 토큰 부재 검사(argv 0) · `.env*` 파일 금지 · 1년 회전 |
| R-10 | Developer 플랜 API 접근 표기 모순 | T096 실측으로 유지 · 거부되면 `sentry-1`이 드러낸다 · 대안은 운영자 UI 확인 |
| R-11 | 〔U-3 (a) 전제〕 스모크는 운영자 exec가 필요하다(에이전트 불가) | T102 일정에 「24 h 안 dev 스모크」 |
| R-12 | 순서 의존: U-1 · U-7 답 · U-8(통합 · 승격 — 라이브의 전제) · T093(CI · bundle-budget) · T094(웹 라이브) | §9 세 묶음 · (A) 먼저 · 라이브는 L0 → L1 → LP → L2 |
| R-13 | Replay onError 1.0 + 50/월이면 오류가 몰릴 때 금세 소진 | 수용(이벤트는 계속 온다) · 비율 조정은 SP-2 |
| R-14 | 알림 메일이 계정 이메일로 간다(대표 메일 통일 결정 — 메일함 준비 전) | 기록만 · 메일 라우팅 뒤 계정 이메일 변경 |
| R-15 | relay · celery 예외 미포착(T071 계약) | 로그 · 지표 · `MetricsAbsent`가 덮는다(〔100-6〕) |
| R-16 | OpenNext 빌드가 Windows에서 지원 밖 · 이 PC 메모리 여유가 작다 | 측정은 Linux 컨테이너 · CI · 컨테이너 빌드는 메모리 여유를 본 뒤 한 번에 하나 |
| R-17 | 가드 거짓 판정(인라인 설정 거짓 양성 · metafile 거짓 음성 · 퍼센트 인코딩 · index map) | 3겹 · 디코딩 · `sections` · 양성 짝 · 음성 짝(VD-T100-10) · 맵 없으면 판정 불가 · 증거 0(`server-empty` · `map-sources-empty`)도 판정 불가((A) 리뷰 보정 2026-12-17) |
| R-18(새) | §2-4는 로컬 추적 ref(2026-11-20 fetch) 기준이다 — 그 뒤 gitops 머지가 Reloader 감시 · 외부 443 · ES 매핑을 바꿨을 수 있다 | C-10: L0 전에 fetch 뒤 같은 줄 재확인 · 바뀌었으면 멈추고 다시 판단 |
| R-19(새) | 뒤에 CSP를 두면 Sentry 전송 · Replay 워커가 막힌다 | 인계(SP-2 · CSP를 두는 과제): `connect-src`에 ingest 호스트 · Replay `worker-src` · 이 설계에서 CSP 0을 확인했다 |
| R-20(새) | T071 → T100 인계 「DB 예외 `DETAIL:` 줄」이 미결이면, 앞으로 생길 IntegrityError 경로의 행 값이 Sentry 이벤트 value에 실릴 수 있다 | C-12(컨트롤러 결정 대기) · 받지 않으면 위험으로 기록 |
| R-21(새 · r1 고침) | 다른 프로젝트의 DSN을 identity-admin 경로에 넣는 실수 | 쓰기 전: 블록 W 프로젝트 번호 대조 ① · ②(기본 — C-18 · D5). 쓴 뒤: L1 · L2의 `sentry-2`(그 event_id가 `joshtech-admin`에 없으면 FAIL — s2-3). `sentry-1`은 L1(dev)에서만 드러낸다 — L2에서는 24 h 창의 dev 이벤트로 PASS해 prod 오배치를 가린다(R-25) |
| R-22(새) | 〔U-7 (a) 전제〕 래핑 뒤 `experimental` 통째 삭제가 ADR 0011 폭주 폴백 1을 조용히 지운다 | C-5 보정(래퍼가 더한 키만 지운다 · 기본 설정 값 유지) |
| R-23(r1) | 통합이 T100 밖의 런타임 변경을 dev · prod에 함께 싣는다 — 7637ef4(UD-7a(ㄴ): `django_common/auth.py` · `denylist_writer.py` · `session_floor.py` · `identity_api.py` · `revocation.py` — 값이 정규 꼴 밖이면 503 · 세션 단위 하한) · 62f6d9e(`celery.py` · `outbox_relay.py` — 독스트링만). t086 D15-8의 「UD-7c 해소 조각과 같은 발행」 권고와도 다르다(UD-7c 미해소) | 검증 책임 = 컨트롤러(관찰 · agent-view) + 운영자(통합 · 승격). dev 먼저(L0): VD-UD7a-1(t086-design.md:785 — 옛 celery 파드가 끝나고 30 s 뒤) · 기존 라이브 검사 회귀 0을 본 뒤에만 L1 · LP로 간다. prod(LP)도 같은 확인. 전환 창은 사실상 0이다 — 라이브 `revoked:sid` 호출자 0(BFF 미배포 — t086-design.md:751). 어긋나면 승격하지 않는다 · dev 되돌림 = gitops bump 커밋의 `git revert` PR(사람 머지) · prod는 승격 전이라 영향 0 |
| R-24(r1) | LP가 promote.yml이 끝까지 도는 첫 실행이다(VD-T074-5 → T115) — 첫 실행의 실패 갈래(검사 실행 승인 대기 · 관문 · ③ attestation 검증의 러너 권한)를 T100 회차에서 처음 만난다. ③은 지금 `--owner`라 같은 워크플로 파일의 PR 실행이 만든 attestation도 통과한다(받아들인 틈 — gitops-repo.md:94 · T115 전) | 런북 bootstrap.md:575–:586 절차 그대로 · 실패하면 원인을 적고 멈춘다(L2 0 · prod 그대로). 승격 PR 본문의 실행 기록 링크로 그 digest가 main push의 publish-pod 실행에서 왔는지 운영자가 본다. T115 증거로 세지 않는다(C-16) |
| R-25(r1) | `sentry-1`이 environment를 거르지 않아(observability.tests.ps1:996–:997) L1 뒤 24 h 안의 L2가 dev 이벤트로 PASS한다 — prod 도착을 증명하지 못한다 | L2 판정 = `sentry-2`(C-17 — event_id · `environment` = `prod` · `request_id` 일치). `sentry-1`은 AC3 시험으로 남기고 L2에서는 기록만 한다 |

## 9. 순서 · 사용자 없이 할 수 있는 것

**(A) 지금 — 결정 0 · 라이브 0 · 자격 0**(이 회차의 처리 상태)
1. 설계 초안 — **이 문서**(결정 칸 비움 · r1 = 독립 리뷰 3건 반영).
2. 계약 보정(결정 무관 몫) — 다른 트랙.
3. `sentry_smoke`: 시험 먼저 ss-1–ss-7 → 구현 → 템플릿 하네스 1회 — 다른 트랙(하네스의 Docker 빌드는 메모리 여유를 본 뒤).
4. 시드 블록 R + 하네스 공통 관문 + README 골격 → 독립 리뷰 → 고침(모의만) — 다른 트랙.
5. 서버 번들 가드: 픽스처 시험 먼저 sg-* → 구현 — 다른 트랙.
6. gitops 읽기 확인 — **이 문서 §2-4**(Q1 · Q2 답 + U-3 판단 자료 · r1의 Q3 이미지 digest 줄).
7. Linux A · A′ 기준 빌드 — Docker 컨테이너가 필요하다 · 이 회차는 Docker 빌드를 하지 않으므로 대기(메모리 여유를 본 뒤 컨트롤러).
8. 스크래치 VD-T100-4(11.23.0 · 10.78.0 해석 · 저장소 lock 변경 0) — 이 문서 밖.
9. (r1) `sentry-2`: 짝 하네스 시험 먼저 s2-* → 구현(C-17 · 라이브 0) — 다음 (A) 회차.

**(B) U-1 · U-7 답 뒤**(〔U-1 (a) · U-7 (a) 전제〕): 정확 핀 + lock 커밋(문턱은 지났다) → 시험 먼저 sn-1–sn-5(T091 시험 고침 포함) → `instrumentation-client.ts` · 순수 옵션 모듈 · 스크럽 · next.config 래핑 → bff-api.md · web.md(+ 미러) 줄 → Linux B 빌드 → VD-T100-1 · 2 · 10 기록. U-7 (b)면 래핑 대신 CI 스크립트 꼴로 바뀐다.

**(C) U-2 · U-3 · U-4 답 뒤**: 블록 W(프로젝트 번호 대조 포함 — C-18) → 독립 리뷰 → 고침(모의만) · secret-rotation DSN 두 행(rb-1 먼저) · U-3 (b) · (c)면 gitops Job · 훅 PR((b)는 bump마다 Job digest를 사람 PR로 맞춘다).

**T093 뒤**: `deploy-web.yml` · `ci.yml`에 Sentry env · build 뒤 검사(wf-* 먼저).

**사용자와 함께**: 결정 U-1–U-5 · U-7 · U-8(+ U-6) → §6 운영자 작업 1–4 → **L0**(작업 0 — 통합 → publish-pod → dev bump 자동 머지 → `jt-dev` 반영 · VD-UD7a-1) → L1(작업 5 · 6 · 7의 dev 갈래 — `sentry-2` · `sentry-1` 초록 = US7 AC3) → **LP**(작업 9 — prod 승격 PR 사람 승인 · 머지 · VD-UD7a-1) → L2(작업 5 · 6 · 7의 prod 갈래 — `sentry-2` environment = `prod`) → L3(첫 prod 배포) · L4(T094 뒤). 승격은 dev 확인(L1) 뒤에 한다 — 새 이미지 · 함께 실린 UD-7a(ㄴ) · 스모크를 dev에서 먼저 본다(리뷰가 낸 「승격까지 마친 뒤 시드 · 스모크」 순서를 다듬었다). bootstrap.md §4 T100 절은 편집 중인 다른 작업이 끝난 뒤 재기반해 쓴다. 커밋은 컨트롤러가, push는 사용자 확인 뒤에 한다.

**병목 순서(권고)**: (A)를 계속한다 → 같은 때 U-1 · U-7을 먼저 여쭙는다(한 번에 하나) → U-2 · U-4 · U-3 · U-8 · U-5 → (B) · (C) → 사용자 창에서 §6의 0 · 1 · 3 · 4 · 5 · 6 · 7 · 9(L0 → L1 → LP → L2) → `sentry-2` · `sentry-1` 초록. 웹 CI · 라이브는 T093 · T094를 따라간다. UD-7a(ㄴ)의 배포 시한(BFF가 처음 identity-admin을 부르기 전 — T093 프리뷰 · 로컬 `next dev` · t086-design.md:751) 때문에 L0은 그보다 앞서야 한다 〔U-8 (a) 전제〕.

## 10. 열린 질문 · 대기 결정(요약)

- 사용자: U-1 · U-7(먼저) → U-2 · U-4 · U-3 · U-8 · U-5 · (조건부) U-6 — §0-2 결정 칸. U-8은 `sentry_smoke` 커밋 뒤 · L0 전이면 언제든 여쭐 수 있다.
- 컨트롤러(초안 제안을 받을지): C-3 `environment` 이름 · C-5 보정(되돌리기 꼴 · 대입 꼴) · C-10 gitops 재확인 · C-11 sg 시험 자리 · C-12 DB 예외 `DETAIL:`(대기) · C-13 tick 기준(사용자 확인 여부 포함) · C-14 끝 줄 접두 · C-15 스모크 urlconf 처리기 자리 · (r1) C-9 고침(매니페스트 0 · digest 줄 bump 둘) · C-16 T115와의 경계 · C-17 `sentry-2` · C-18 블록 W 프로젝트 번호 대조 기본.
- 빌드 때 원문으로 정할 것: 기본 설정 팩터리의 노출 꼴(D7) · `sourcemaps.ignore` 패턴 꼴(D7) · flush 성공 판정 수단(D4) · DSN 꼴 정규식(D5) · 프로젝트 번호를 읽는 Sentry UI 위치(D5 · C-18) · `sentry-2` 응답의 태그 꼴(VD-T100-12 — 첫 L1에서 실측).

## 정정 노트

(묶음 (B) 빌드 · 리뷰 r1–r6(2026-12-17 · 12-21–12-22)에서 위 본문과 달라진 점. 결정 경과의 정본 = `.superpowers/t100/decisions-controller.md` · 동작의 정본 = 계약 `contracts/bff-api.md`의 T100 줄 + `apps/web/src/observability/sentry-client.ts` 주석.)

1. **D7 판정 3 「서버 코드 A = B」 → 「SDK 코드 0 + 차이 원인별 기록」**: Turbopack 네이티브 debug ID 등록 코드(서버 청크)와 next의 선택 피어 `@opentelemetry/api`가 서버 쪽에 남는다. 둘 다 Sentry SDK 코드가 아니다 — U-7 (a) 범위 안에서 받아들이고, 바이트는 Linux Worker 빌드(VD-T100-1)에서 원인별로 기록한다. `resolveAlias`(Next 내부 경로 의존)는 쓰지 않는다. 로컬 build 실측(12-22): `.next/server`의 맵 아닌 파일에 `@sentry` 0.
2. **업로드 관문**: 소스맵 업로드 · 릴리스 생성 · 마감은 앞뒤 공백을 다듬은 `SENTRY_AUTH_TOKEN`과 `GITHUB_SHA`(릴리스 이름 `web@<sha>`)가 **둘 다** 있을 때만이다. 이름이 없으면 래퍼에 빈 문자열을 넘긴다(`undefined`면 번들러 플러그인이 env 토큰을 다시 읽는다). `setCommits: false` · `deploy: false` · 플러그인 `telemetry: false`.
3. **업로드 대상 = 훅 안에서 Next가 넘긴 distDir 기준**(`sourcemaps.assets = []` + 훅 결합 — cwd 의존 제거). Turbopack 빌드는 업로드 유무와 실패에 상관없이 클라이언트 맵과 `sourceMappingURL` 주석을 지운다(플러그인은 CLI 오류를 기록하고 던지지 않는다 — 실패를 배포 실패로 볼지는 T093 · 던지는 `errorHandler`를 넣으면 삭제 전에 던지므로 「삭제 뒤 판정」 꼴이 필요하다).
4. **webpack 갈래**: 던지지 않고 Sentry webpack 설정을 끈다(`webpack.disableSentryConfig`) — 맵을 지우지 않으므로 「배포 assets 아래 `.map` 0」 관문은 T093 몫. 계약 문장은 Turbopack 빌드로 한정한다.
5. **D6 옵션**: 기본 통합은 허용 목록(BrowserSession · ConversationId 제외 — 조용한 방문 요청 0) · Replay `stickySession: false`(방문자 기기 쓰기 0 — `maskAllText` · `blockAllMedia` · 세션 표본 0 · 오류 시 1.0) · 전송은 스크럽 감싸개(Replay Meta · DOM URL은 콜백이 닿지 않는다).
6. **스크럽 설계(본문 D6 「값 = 순수 모듈」의 구체화)**: 글 규칙을 같은 원문에 대고 구간의 합을 한 번에 적용(지움 > 거름 · 한 규칙이 지운 글 때문에 다른 규칙이 증거를 잃지 않는다) · 바뀌지 않을 때까지 최대 4패스 · 입력과 출력 모두 5120자 + `[Truncated]` 한 번 · 상한에서 자른 몸이 열린 authority 안에서 끝나면 `://` 뒤에서 자름(규칙 앞 = 안전 단계) · 절대 URL userinfo · `code=`/`state=` 시작 집합 = 글 처음이나 `[A-Za-z0-9_-]` 아닌 글자 뒤 · 머리 이름 뒤 따옴표 하나(JSON 글) · 쿠키 이름 키 · 키 글 스크럽 · 콘솔 인자는 SDK보다 먼저 스크럽 사본으로(바이너리 = 이름 표지 · 너비 1000 = SDK와 같은 `[MaxProperties ~]`) · URL 자리 = URL 키(`search` · `hash` 포함 · 대소문자 무시) · `navigation.*`/`resource.*` span의 description · `data.previous` · 프레임 `filename` · `abs_path` · Meta href · DOM URL 속성. 알아보지 않는 꼴(문서화한 한계)은 모듈 주석 목록과 계약 줄.
7. **앱 코드 규칙(`.claude/rules/web.md` §Sentry)**: 페이지 URL 질의 · 조각과 그 파생값(`location` · `location.search` · `location.hash` · `useSearchParams()` · 페이지 `searchParams` props · `URLSearchParams` 결과)을 콘솔 · Sentry에 넘기지 않는다 — 맨 `?…`/`#…` 글은 `code=`/`state=` 값만 걸러진다.
8. **시험 하네스**: sn-6(실제 빌드 뒤 훅) 자식은 Node 권한 모델(`--permission` · 쓰기 = 작업 폴더)로 돈다 — 실제 홈 목록 대조를 대신한다(CLAUDE.md 「Test harnesses reach the real operator home」). Windows에서 Node `spawn`은 env에 없는 이름 11개를 부모 값으로 채우므로 홈 류는 픽스처 값으로 정해서 넘긴다.
9. **리뷰 경과 · 수렴**: r1–r5는 리뷰마다 새 경로(따옴표로 닫힌 URL → 붙은 이름 → 상한 경계 userinfo → 콘솔 인자 → Location 객체)를 찾았다. r6부터 리뷰 하나가 그 회차 변경과 회귀만 판정하고, 처음부터 있던 꼴은 한계 기록 · 후속 과제로 넘긴다(스크러버는 앱 콘솔 호출 0 · Sentry 서버 스크러버(U-5)와 함께 다층 방어의 한 층). r6 = approve-with-nits(high · medium 0).
10. **T093 인계**: 빌드 cwd = `apps/web` · 업로드 실패 정책(3) · 「배포 assets 아래 `.map` 0」 관문(4) · build 스텝 env `SENTRY_CLI_NO_TELEMETRY=1` · `DO_NOT_TRACK=1` · 워크플로 시험 「`VERCEL` 0」 · DSN = GitHub Environment `production` 변수 → `NEXT_PUBLIC_SENTRY_DSN`(U-4) · 서버 번들 가드 CI 연결 + AGENTS.md 명령 행(후보) · 웹 시험의 Linux CI 연결(권한 모델 아래 sn-6의 첫 Linux 실행 · `.node-version` `24`가 최신 24.x로 떠다님 — 판 기록이나 핀) · 실제 배포 빌드에서 Replay 저장소 0 확인.
11. **후속(T116 후보 · 기록만)**: r6 low — SharedArrayBuffer 가드 시험(빠지면 실패 쪽으로 닫힘) · 객체 너비 루프 쓰기 자리 고정 시험 · 희소 배열 특이 꼴 비용 · 바이너리 표지 주석 문구와 fallback 이름 / Renovate로 `@sentry/nextjs`를 올릴 때 「훅이 넘겨받은 옵션 객체를 부를 때 읽는다」 결합을 다시 본다(sn-6이 지킨다) / 이 규칙보다 먼저 쓰인 Node 하네스의 홈 격리 일괄 점검(`apps/web/tests/gen-content.test.ts` 등).
