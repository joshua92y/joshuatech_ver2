> translation-pending (2026-11-06) — 영어 원본 §BFF contract(프록시 허용 경로 정확 일치 · 상류 URL = 기준 URL + 허용 경로 상수 · `/session/check` 질의를 세션 값으로 다시 만든다 · 폐기 확인 판정은 200 + boolean `active`뿐 · 자격을 싣는 하류 호출은 리디렉션을 따르지 않는다 · 상류 3xx는 시간 초과와 같은 503 · 프록시는 pod가 만든 응답(2xx JSON · 4xx problem+json)만 상태 · 본문 · `content-type`을 중계(그 밖 = 503 · 옮긴 pod 4xx 본문은 pod 계약 몫) · 정적 맵 = 경로 + 메서드 · 같은 origin 경로 정의(`return_to` · `Location` — `\` · 제어 문자 금지 · WHATWG origin 대조) · 어느 라우트도 하류 응답 헤더를 옮기지 않는다 · 변형 판정은 핸들러 기준(`Location` 꼴 · 파서가 접는 꼴) · logout 실패 갈래(세션 · CSRF 검사 통과 뒤 쿠키는 늘 지운다) — T070 r3 · r4 · r5 · r6 · r6 마감) · §Logging and masking(응답 쪽 자격 `Set-Cookie` · `CF_Authorization` 금지 — T070 r6 마감) · §Cookies and caching invariants(`jt_csrf` 수명 = `jt_session` — T070 r6 마감) · §BFF contract(폐기 확인은 세션 쿠키를 쓰는 네 라우트 모두 · `/session/check` 재작성의 `sid` = 쿠키 필수 키 · 같은 origin 경로에 해석 pathname `//` 금지와 디코딩 2,048자 상한 · `return_to`만의 규칙(중복 · 빈 값 · 깨진 퍼센트 인코딩 400 · `URLSearchParams` 한 번 디코딩 · 출력 가능 ASCII · WHATWG 직렬화 · 봉인 쿠키 4,096바이트 · callback은 코드 교환 앞에서 다시 디코딩하지 않고 재검증 — 프레임워크 리디렉션 `Location`은 규칙 밖) · 폐기 확인 판정 규칙은 모든 세션 라우트 · logout 판정 순서(쿠키 없음 401 → CSRF 403 → body 400 `invalid_request` → 설정 무효 = 두 쿠키 삭제 503 → 무효 쿠키 401) · 기본 = 이 기기(UD-7 (나)) · `x-end-session-url`(UD-7a) · 클라이언트 규약(진행 중 요청 완료 대기 · 204가 아니면 이동 전 안내) · callback은 ID 토큰 `sid` 필수 — T089 보정 2026-11-24) · §Cookies and caching invariants(쿠키 이름 `__Host-jt_session` · `__Host-jt_csrf` · `__Host-jt_pkce`(B-6) · 페이지와 `/` 응답 `Set-Cookie` 0 · 계약이 정한 자리에서만 설정 · 삭제 · 접두 없는 옛 이름은 읽지 않음 · 같은 이름 둘 이상 = 무효 — T089 보정 2026-11-24) · §Logging and masking(마스킹 대상 쿠키 이름 — T089 보정 2026-11-24) · §OpenNext lean(`packages/content`는 Node 전용 — 콘텐츠 생성 단계와 그 시험에서만 돈다 · 페이지와 레이아웃은 생성 산출물만 import하고 `@jt/content`에서는 `import type`까지만 — T090 보정 2026-11-27) · §OpenNext lean(`/` 로케일 302 Route Handler(FR-027)는 BFF 밖 유일한 서버 경로 — 상태 · 쿠키 · 상류 호출 0 — T091 보정 2026-12-01) · §Logging and masking(Workers Logs 호출 로그 · 추적 URL의 쿼리 문자열을 지우도록 설정 — `observability.redact_query_string: true` · 효과 확인 = T093 VD-T091-16 — T091 보정 2026-12-01) · §OpenNext lean · §BFF contract · §Cookies and caching invariants · §Logging and masking(jose 근거 문구(webapi 단일 빌드 · 실측 번들 경로) · 일곱 메서드 export와 계약 행 밖 404 · 표준 밖 메서드와 프레임워크 · 런타임 응답은 BFF 응답 밖(BFF의 `x-request-id` · `x-content-type-options` 없음 · 프레임워크 자신의 `cache-control`은 별개 · 상태는 런타임마다 다르다) · 프록시 미디어 타입 정확 비교 · 204 · 205 비중계 · 본문 1 MiB · 프록시 내부 refresh 실패 503 · 시간 초과 문구의 RFC 7009 예외 · 코드 교환 `invalid_grant` 400 · callback `error` · 없거나 빈 `code` · `state` 판정 · logout 본문 문법(원문 바이트 · 토큰 사이와 본문 앞뒤 JSON 공백만 · 읽기 오류 400) · pkce 삭제는 계약 메서드 요청 · 설정 무효 한 줄(무효 이름 집합마다) · `sub` 문구 · 로컬 비밀 `.dev.vars`만(`.dev.vars.<env>` 두지 않음 · 합치지 않음 · `.env*` 대체 · vars 덮음) · `.env*` 금지 · 프레임워크 리디렉션 `Location` 판정(디코딩하지 않은 값의 WHATWG 해석 — 퍼센트 디코딩 뒤 글자 검사는 `return_to`만) · end-session URL의 origin(이 주소를 만들 때 BFF는 `request.url`만 읽고 origin은 런타임이 라우팅된 호스트로 만든다) · 라우트 · 어댑터 · gateway의 경계(끊김에도 logout이 끝나는 까닭 = OpenNext 래퍼 · 래퍼 강제를 푸는 플래그와 그 뒤 래퍼를 바꾸는 설정 금지 · 어댑터 마지막 방어선 포함) — T092 보정 2026-12-03) · §Sentry (browser only — T100)(새 절: `@sentry/nextjs` 런타임 import는 `instrumentation-client.ts` 하나 · 설정은 빌드 전용 `@sentry/nextjs/config` · 옵션과 스크럽 규칙은 SDK 없는 `src/observability/sentry-client.ts` · DSN 없는 빌드는 init 0 · 업로드와 릴리스는 다듬은 `SENTRY_AUTH_TOKEN`과 `GITHUB_SHA`가 둘 다 있을 때만 · Turbopack 빌드는 업로드와 무관하게 클라이언트 맵과 `sourceMappingURL` 주석을 지운다(webpack 갈래는 지우지 않음 — 남은 맵 배포 관문은 T093) · Worker 번들 Sentry 0(서버 번들 가드 — CI 연결 T093) · 스크럽 범위와 한계는 bff-api.md T100 계약 줄 · Replay `maskAllText` · `blockAllMedia` · `stickySession: false` · 앱 코드는 페이지 URL 질의 · 조각(`location` · `location.search` · `location.hash` · `useSearchParams()` · 페이지 `searchParams` props와 그 파생값)을 콘솔 · Sentry에 넘기지 않는다 — T100 보정 2026-12-22) 개정분 미반영. /finish에서 동기화.
> 번역본(편의용). 정본은 영어 원본 `.claude/rules/web.md`이며 충돌 시 영어가 우선한다. 동기화: /finish.

```yaml
paths:
  - "apps/web/**"
  - "packages/content/**"
```

# Rules for `apps/web/` and `packages/content/`

기록 계약(contract of record): `specs/003-platform-foundation/contracts/bff-api.md`. 충돌 시 계약이 우선한다; 여기의 동작을 바꾸기 전에 계약을 먼저 개정한다.

## OpenNext lean

- `apps/web`은 OpenNext를 통해 Cloudflare Workers에 배포되는 Next.js다. `/api/*` 아래의 BFF Route Handler만이 유일한 서버 코드다; 페이지는 서버 전용 의존성 없이 렌더링된다.
- 서버 번들(`.open-next/worker.js` 계열)은 gzip ≤ 2.5 MiB. 허용되는 서버 의존성: `jose`, 표준 Web Crypto, `ulid`. 서버 번들에서 금지: `@sentry/nextjs` 서버 사이드, `next-intl` 런타임, 모든 ORM, `better-auth`. Sentry는 브라우저 전용(`maskAllText: true`, `tracesSampleRate 0.1`, 서버 SDK 없음).
- `next.config`의 `serverExternalPackages: ['jose']`를 유지하고, "정리"당하지 않도록 그 근거를 설정 바로 옆에 주석으로 남긴다: OpenNext의 workerd 지침은 workerd 조건부 export를 가진 패키지를 거기에 두라고 한다; 이 설정은 Next의 서버 번들러가 `jose`를 건너뛰게 할 뿐이고, OpenNext의 esbuild 단계는 여전히 그것을 Worker 번들에 인라인한다 — "Workers에는 node_modules가 없으니 external은 런타임에 실패한다"는 이 조합에는 적용되지 않는다. 절대 제거하지 않는다.
- `e2e/hello.spec.ts`의 prefetch 가드는 유지한다: 로드 후 30초 안에 `Next-Router-Prefetch: 1` 요청 ≤ 10개(prefetch 폭주가 Free 쿼터를 태우는 것을 막는다).

## BFF contract

- 정확히 7개 라우트로 고정: `/api/auth/login`, `/api/auth/callback`, `/api/auth/logout`, `/api/auth/refresh`, `/api/session`, `/api/health`, `/api/proxy/[pod]/[...path]`. `contracts/bff-api.md`를 먼저 개정하지 않고 BFF 라우트를 절대 추가·삭제·개명하지 않는다. `/api/session/check` 라우트는 없다 — 폐기(revocation) 확인은 `/api/session` 내부에서 업스트림 `/session/check`로 수행한다.
- `/api/proxy/<pod>/<path>`는 정적 맵으로만 라우팅한다(SP-1: `identity-admin` → `IDENTITY_M2M_URL`, 허용 경로 `/tenants/me`, `/session/check`). `<pod>` 세그먼트로 업스트림 호스트를 절대 조립하지 않는다. 맵에 없는 pod 또는 허용 목록 밖의 경로 → 업스트림 호출 없이 404 `not_found`.
- `return_to`(returnTo): `/`로 시작하고 `//`로 시작하지 않는 상대 경로만 허용한다; 절대 URL과 스킴 상대(scheme-relative) URL → 400 `invalid_return_to`. 콜백에서 리다이렉트 전에 같은 규칙으로 재검증한다.
- 에러는 `request_id`를 담은 RFC 9457 `application/problem+json`이다; 모든 응답은 `x-request-id`를 담고, `traceparent`와 함께 다운스트림으로 전파한다.
- 나가는 호출의 URL 경로나 쿼리 스트링에 `access_token`, `code`, `state`를 절대 넣지 않는다; 토큰 교환과 폐기 확인은 헤더/본문을 쓴다.
- 업스트림 fetch(pod와 Authentik)는 재시도 없는 3초 `AbortController` 타임아웃을 쓴다; 타임아웃 → 503 `upstream_unavailable`.

## Cookies and caching invariants

- 어떤 `app/[lang]` 응답에도 `Set-Cookie`를 설정해서는 안 된다. 쿠키(`jt_session`, `jt_csrf`, PKCE 임시 쿠키)는 `/api/auth/*` 핸들러만 설정한다. 언어와 테마는 URL 경로와 `prefers-color-scheme`로 표현하며, 쿠키로는 절대 표현하지 않는다.
- `wrangler.jsonc`의 `assets.run_worker_first`에는 Worker가 먼저 봐야 하는 경로(`/api/*`)만 나열한다. 페이지 경로(`/ko`, `/en`, `/ja`, 그 외 어떤 페이지 라우트도)를 절대 넣지 않는다 — 에셋으로 서빙 가능한 요청이 과금되는 Worker 호출로 바뀐다.
- Workers Caching `[cache]`는 비활성 상태를 유지한다: 기본값을 명시적으로 유지하고 절대 켜지 않는다(에셋 요청이 과금 대상이 된다).
- 액세스 토큰은 절대 쿠키에 넣지 않는다; isolate 메모리 교환 캐시(≤ 5분)에만 존재한다.

## Logging and masking

- 로그는 한 줄 JSON: `ts`, `level`, `request_id`, `route`, `status`, `upstream`, `upstream_ms`, `exchange_result`, `trace_id`.
- `Authorization`, `Cookie`(`jt_session`/`jt_csrf`), `CF-Access-*` 헤더 값과 `code`/`state` 쿼리 값을 절대 로깅하지 않는다 — 로그에도, problem `detail`에도, Sentry 이벤트에도. 로깅하는 모든 URL에서 쿼리 스트링을 제거한다. `sub`는 해시로만 나타난다.
- 시크릿은 Workers Secrets(`wrangler secret put`)에만 둔다; 비밀이 아닌 설정은 wrangler `vars`에 둔다. prod와 preview Worker는 시크릿이나 업스트림을 절대 공유하지 않는다.

## i18n

- 로케일은 `ko`, `en`, `ja`이며 URL 경로(`app/[lang]`)로만 표현한다. 런타임 i18n 라이브러리는 없다; 번역은 빌드/렌더 시점에 해석되는 정적 사전이다. `packages/content`가 사이트가 소비하는 로케일 콘텐츠를 보관한다.
- 로케일 추가 = 새 `[lang]` 값 + 사전 + 정적 에셋. 페이지 라우트에 로케일 쿠키와 `Accept-Language` 리다이렉트 로직은 없다.

## Design tokens

- 3계층: primitive(원시 값) → semantic(목적 이름, 테마 인지) → component(컴포넌트별 슬롯). 컴포넌트는 semantic 또는 component 토큰만 참조한다; 컴포넌트 코드에 원시 색상/크기 리터럴을 절대 쓰지 않는다.
- 테마 전환은 semantic 계층만 다시 매핑한다; primitive와 component 배선은 그대로 유지한다.

## CI

- `pnpm install --frozen-lockfile --ignore-scripts`; `engines.node >= 24`; Renovate `automerge: false`.
- 프리뷰 배포(`wrangler deploy --env preview`)는 운영자가 연 same-repo PR에만 한다; fork와 bot PR은 프리뷰를 받지 않는다.
