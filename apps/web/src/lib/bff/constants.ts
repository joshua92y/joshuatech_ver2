// apps/web/src/lib/bff/constants.ts — BFF 고정 값(계약 contracts/bff-api.md · 설계 t092 D4-2).
// 이름과 export가 고정인 것은 셋이다(시험이 직접 가리킨다 — 설계 C-17 · 판정 N-2): AUTHORIZE_SCOPE · CACHE_MAX_ENTRIES · PROXY_MAP(gw-px-8이
//   값으로 직접 import한다).
// 이 모듈은 아무것도 가져오지 않는다(의존 방향의 맨 아래 — D4-2).

/** Gateway의 일곱 키(= 라우트 이름) */
export type RouteName = 'login' | 'callback' | 'logout' | 'refresh' | 'session' | 'health' | 'proxy';

/** 로그 route = 라우트 템플릿 일곱(계약 §로그 · 마스킹) */
export const ROUTE_TEMPLATES: Readonly<Record<RouteName, string>> = {
  login: '/api/auth/login',
  callback: '/api/auth/callback',
  logout: '/api/auth/logout',
  refresh: '/api/auth/refresh',
  session: '/api/session',
  health: '/api/health',
  proxy: '/api/proxy/[pod]/[...path]',
};

/** 프록시 정적 맵의 항목 — 상류 env 이름 · 허용 경로(정확 일치 상수) → 메서드 */
export interface ProxyTarget {
  readonly envName: 'IDENTITY_M2M_URL';
  readonly paths: ReadonlyMap<string, string>;
}

/**
 * identity-admin pod 이름 — 프록시 정적 맵의 SP-1 키(= 교환 audience)이자 logout의 /sessions/revoke가 부르는 pod(계약 :41 「교환 토큰 +
 * 서비스 토큰」 · :45). 교환 캐시 키의 aud도 이 이름이라 프록시와 logout이 같은 항목을 쓴다.
 */
export const IDENTITY_ADMIN_POD = 'identity-admin';

/**
 * 프록시 정적 맵(SP-1 — 계약 엔드포인트 표 proxy 행). pod 이름은 자기 키로만 찾는다(Map — constructor · __proto__ 는 없는 키).
 * 상류 호스트는 이 맵의 env 이름에서만 나온다 — 요청의 pod 세그먼트로 호스트를 조립하지 않는다.
 * 모든 항목은 GET이다 — 비-GET 항목을 더하려면 계약 proxy 행대로 CSRF 판정을 세션 쿠키 판정 뒤에 먼저 넣는다(gw-px-8이 이 맵을 GET뿐으로
 * 고정한다).
 */
export const PROXY_MAP: ReadonlyMap<string, ProxyTarget> = new Map<string, ProxyTarget>([
  [
    IDENTITY_ADMIN_POD,
    {
      envName: 'IDENTITY_M2M_URL',
      paths: new Map<string, string>([
        ['/tenants/me', 'GET'],
        ['/session/check', 'GET'],
      ]),
    },
  ],
]);

/** 인가 요청 scope — 글자열이 사는 한 곳(계약 :39 「정본 = gateway의 scope 상수」 · 설계 D7 · T081 실측 전까지) */
export const AUTHORIZE_SCOPE = 'openid email profile offline_access tenant';

/** isolate 캐시 둘(폐기 확인 · 교환)의 항목 수 상한(설계 C-27) — 캐시 공장의 인자로만 흐른다 */
export const CACHE_MAX_ENTRIES = 10000;

/** 폐기 확인 결과(active · inactive 판정)의 캐시 수명(ms — 적중 ⇔ now − 저장 < 2000 · 계약 :78 · :89 · C-19 s) */
export const CHECK_CACHE_TTL_MS = 2000;

/** 「같은 origin 경로」의 길이 상한(디코딩한 값 · 계약 §같은 origin 경로) */
export const RETURN_TO_MAX_LENGTH = 2048;

/** 출력 가능 ASCII — 한 글자 이상이고 모든 글자가 ! 부터 ~ 까지(공백 · 제어 문자 · 줄바꿈 · 비ASCII 없음 · 계약 :16 · :57 · C-19 v) */
export const PRINTABLE_ASCII = /^[!-~]+$/;

/** base64url 글자만(패딩 · 표준 base64 글자 없음 — 봉인 compact의 조각 판정 · 설계 D4-4 ④) */
export const BASE64URL_CHARS = /^[A-Za-z0-9_-]*$/;

/** JWS compact — base64url 세 조각(빈 조각 없음 · 코드 교환 id_token의 꼴 · 계약 :40) */
export const JWS_COMPACT = /^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$/;

/** UUID 꼴(8-4-4-4-12 16진 · 대소문자 무관 — ID 토큰 · 세션 평문의 tenant_id) */
export const UUID = /^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$/;

/** ID 토큰 · 세션 평문 sub · sid의 길이 상한(출력 가능 ASCII 1–255자 — 계약 :40) */
export const CLAIM_MAX_LENGTH = 255;

/** 봉인 쿠키 값의 판 접두(계약 §봉인 꼴 — 'v1.' + JWE compact) */
export const SEAL_PREFIX = 'v1.';

/** 복호하는 봉인 쿠키 값의 길이 상한(설계 D4-4 ①) */
export const SEALED_VALUE_MAX_LENGTH = 4096;

/** 상류 호출 하나의 시간 제한(ms — 헤더 + 본문 읽기까지 · 재시도 0 · 계약 §타임아웃 · 재시도) */
export const UPSTREAM_TIMEOUT_MS = 3000;

/** 상류 응답 본문의 바이트 상한(1 MiB — 이만큼까지만 읽고, 넘으면 그 호출은 응답 꼴 오류다 · 계약 §하류 호출 규약 · C-19 o) */
export const UPSTREAM_BODY_MAX_BYTES = 1048576;

/**
 * 교환 토큰 캐시 수명(계약 :33 · :90): 저장 시각 + (min(expires_in, 상한) − 여유) s. expires_in이 정수가 아니거나 수명이 0 이하면 캐시하지
 * 않는다(그 응답은 그대로 쓴다 — G7-10).
 */
export const EXCHANGE_TTL_CAP_SECONDS = 300;
export const EXCHANGE_TTL_MARGIN_SECONDS = 30;

/** CSRF 값의 꼴 — 소문자 16진 정확히 32자(대문자 · 그 밖 꼴은 없는 것과 같다 · 계약 :31 · C-19 m) */
export const CSRF_VALUE = /^[0-9a-f]{32}$/;

/** 상태 변경 요청이 CSRF 쿠키 값을 싣는 요청 헤더 이름(계약 :24) */
export const CSRF_HEADER = 'x-csrf-token';

/** logout 본문의 바이트 상한(계약 :41 — 넘으면 400 invalid_request · 넘는 순간 읽기를 끊는다 · 설계 D4-9) */
export const LOGOUT_BODY_MAX_BYTES = 1024;

/**
 * logout 본문 문법(계약 :41 · 설계 D4-9 · C-19 l · 판정 R-1 — 결정 문서의 정규식 글자 그대로): 토큰 여는 중괄호 · "all_devices" · 쌍점 ·
 * true 또는 false · 닫는 중괄호와, 토큰 사이 · 본문 앞뒤의 JSON 공백(space · tab · LF · CR)만. 원문 바이트를 바이트 하나 = 코드 단위 하나로 옮긴
 * 글자열에 건다(0x80 이상 바이트 · BOM · 그 밖 공백 글자는 어느 자리에도 맞지 않는다). 묶음 1 = 잡힌 낱말(true면 모든 기기 · 그 밖은 이 기기).
 */
export const LOGOUT_BODY = /^[ \t\n\r]*\{[ \t\n\r]*(?:"all_devices"[ \t\n\r]*:[ \t\n\r]*(true|false)[ \t\n\r]*)?\}[ \t\n\r]*$/;

/** BFF가 싣는 쿠키 하나의 이름 · Max-Age(초) · HttpOnly(계약 §세션 쿠키 표 — 나머지 속성은 cookies.ts가 같은 꼴로 싣는다) */
export interface CookieSpec {
  readonly name: string;
  readonly maxAge: number;
  readonly httpOnly: boolean;
}

/** __Host-jt_pkce — login이 싣고 callback이 지운다(Path=/ · Max-Age=300 · HttpOnly) */
export const PKCE_COOKIE: CookieSpec = { name: '__Host-jt_pkce', maxAge: 300, httpOnly: true };

/** __Host-jt_pkce 봉인의 보호 헤더 typ */
export const PKCE_TYP = 'jt-pkce';

/** pkce 봉인의 수명(초) — created_at + 300 s를 넘으면 invalid_state(정확히 300 s는 유효 — 계약 :25 · :40) */
export const PKCE_TTL_SECONDS = 300;

/**
 * 세션 수명(초 · 30일) — __Host-jt_session · __Host-jt_csrf의 Max-Age(계약 :23 · :24)이자 /api/session 본문 exp = issued_at + 이 값
 * (계약 엔드포인트 표 session 행). 세션 절대 수명의 집행은 /session/check가 한다(BFF는 active만 본다 — 계약 :78).
 */
export const SESSION_MAX_AGE = 2592000;

/** __Host-jt_session — callback · refresh가 싣는다(Path=/ · Max-Age=2592000 · HttpOnly — 계약 :23) */
export const SESSION_COOKIE: CookieSpec = { name: '__Host-jt_session', maxAge: SESSION_MAX_AGE, httpOnly: true };

/** __Host-jt_session 봉인의 보호 헤더 typ */
export const SESSION_TYP = 'jt-session';

/** __Host-jt_csrf — 세션 쿠키와 같은 자리 · 같은 수명(HttpOnly 없음 — 계약 :24) */
export const CSRF_COOKIE: CookieSpec = { name: '__Host-jt_csrf', maxAge: SESSION_MAX_AGE, httpOnly: false };

/** CSRF 값의 무작위 바이트 수(16 → 소문자 16진 32자 — 계약 :24) */
export const CSRF_BYTES = 16;

/** 봉인한 쿠키 「이름=값」의 바이트 상한(계약 §return_to만의 규칙 ⑤ — 넘으면 400 invalid_return_to) */
export const COOKIE_MAX_BYTES = 4096;

/** problem(RFC 9457) type의 기준 — 슬러그의 _를 -로 바꿔 잇는다(계약 §오류 형식) */
export const PROBLEM_TYPE_BASE = 'https://joshuatech.dev/problems/';

/** 계약 §오류 형식의 슬러그 여덟 */
export type ProblemSlug =
  | 'invalid_state'
  | 'invalid_return_to'
  | 'invalid_request'
  | 'session_revoked'
  | 'exchange_denied'
  | 'upstream_unavailable'
  | 'csrf_mismatch'
  | 'not_found';

/** 슬러그마다 고정 문구(title · detail — 입력 · 상류 값 0) */
export const PROBLEMS: Readonly<Record<ProblemSlug, { readonly title: string; readonly detail: string }>> = {
  invalid_state: { title: 'Invalid state', detail: 'The login state is missing, expired, or does not match.' },
  invalid_return_to: { title: 'Invalid return_to', detail: 'return_to must be a same-origin path.' },
  invalid_request: { title: 'Invalid request', detail: 'The request body is not one of the accepted forms.' },
  session_revoked: { title: 'Session revoked', detail: 'The session is missing, invalid, or revoked.' },
  exchange_denied: { title: 'Exchange denied', detail: 'The token exchange was denied.' },
  upstream_unavailable: { title: 'Upstream unavailable', detail: 'An upstream service did not answer as expected.' },
  csrf_mismatch: { title: 'CSRF mismatch', detail: 'The CSRF token is missing or does not match.' },
  not_found: { title: 'Not found', detail: 'No BFF route answers this path and method.' },
};

/** 최종 방어선 로그 ts의 마지막 원천 — epoch 0의 ISO 꼴(실제 시각과 헷갈리지 않는다 · 설계 D4-6 · F-6) */
export const FALLBACK_LOG_TS = '1970-01-01T00:00:00.000Z';
