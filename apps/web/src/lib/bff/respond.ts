// apps/web/src/lib/bff/respond.ts — 요청 맥락 · 응답 한 자리 · 로그 한 줄 · 최종 방어선(계약 §하류 호출 규약 「응답 헤더」 ·
//   §오류 형식 · §로그 · 마스킹 · 설계 t092 D4-6).
// BFF 응답은 이 파일의 respond 하나가 만든다 — 헤더 = B(cache-control no-store · x-content-type-options nosniff · x-request-id)
//   + 그 응답의 몫(content-type · location · set-cookie · x-end-session-url)뿐이다. 하류 응답 헤더는 어디에도 옮기지 않는다.
// 닫는 꼴(closing — 응답 한 자리 · G-3): callback의 pkce 삭제 · logout의 두 쿠키 삭제 + x-end-session-url은 정상 응답 · 방어선 모두 맥락의
//   closing 한 값에서 respond가 싣는다 — 라우트가 삭제를 따로 싣는 자리는 없다(그 라우트의 Set-Cookie 줄 뒤에 붙는다).
// 조각 ②: 맥락 · problem · 302 · 로그 한 줄 · 방어선의 「그 밖」 꼴. 조각 ③: 닫는 꼴 none · pkce(callback) · 방어선의 맥락 없음
//   갈래(전함수 — 맥락이 없어도 응답 · 로그 한 줄)와 로그 ts 사슬(진입 시각 → 시계 → 고정 표지). 조각 ④: 맥락의 span-id · sampled
//   (M2M 호출의 traceparent) · 그 응답이 직접 싣는 쿠키 삭제가 있는 problem(session의 무효 쿠키 · inactive) · JSON 본문 응답.
// 조각 ⑤: 회전 쿠키(맥락 rotated — refresh가 성공한 자리에서 한 번에 놓는다 · 그 뒤의 응답은 정상 · 방어선 모두 respond가 새 두 쿠키를
//   싣는다 — 설계 D4-6 · F-3) · 프록시 중계의 바이트 본문(상류 본문 바이트 그대로 · content-type 원문).
// 조각 ⑥: 닫는 꼴 logout(본문 판정을 통과한 바로 다음에 켠다 — 두 쿠키 삭제 + 종료 주소 · 회전 쿠키는 싣지 않는다) · 맥락의 종료 주소
//   (endSessionUrl — logout이 진입 때 한 번 만든다) · 닫는 꼴과 무관하게 그 응답이 종료 주소를 직접 싣는 자리(logout 검사 ① 401).

import { FALLBACK_LOG_TS, PKCE_COOKIE, PROBLEM_TYPE_BASE, PROBLEMS, type ProblemSlug, ROUTE_TEMPLATES, type RouteName } from './constants';
import { deleteCookieLine, deleteSessionCookieLines, setSessionCookieLines } from './cookies';

/** 로그 upstream — 마지막 상류 호출의 종류 */
export type UpstreamKind = 'identity-admin' | 'authentik';

/** 로그 exchange_result(교환 캐시를 쓰지도 교환을 시도하지도 않았으면 null) */
export type ExchangeResult = 'cache_hit' | 'exchanged' | 'denied' | 'error';

/** 마지막 상류 호출의 종류와 ms(한 객체로 한 번에 적는다 — 반쪽 상태 0 · C-8 ⑥) */
export interface UpstreamMark {
  readonly kind: UpstreamKind;
  readonly ms: number;
}

/**
 * 닫는 꼴 — 이 요청의 응답이 쿠키를 어떻게 닫는가(설계 D4-6). none = 그 응답의 몫만(회전했으면 새 두 쿠키) · pkce = __Host-jt_pkce 삭제를
 * 더한다(callback이 메서드 판정을 통과한 바로 다음에 켠다) · logout = __Host-jt_session · __Host-jt_csrf 삭제 + 맥락의 종료 주소(logout이 본문
 * 판정 ③을 통과한 바로 다음에 켠다 — 회전 쿠키는 싣지 않는다). 켠 뒤의 정상 응답 · 방어선 모두 이 꼴로 닫는다.
 */
export type Closing = 'none' | 'pkce' | 'logout';

/** refresh가 회전시킨 새 두 쿠키의 값 — 봉인한 __Host-jt_session · 함께 실을 __Host-jt_csrf(계약 :42 · :45 · C-19 n) */
export interface RotatedCookies {
  readonly session: string;
  readonly csrf: string;
}

/** 응답 · 로그 한 줄이 읽는 맥락의 몫 — 요청 맥락과 맥락 없음의 방어선(gateway가 만든다)이 함께 채운다. */
export interface ResponseScope {
  readonly route: RouteName;
  readonly requestId: string;
  readonly traceId: string;
  /** 요청 URL의 pathname(problem instance — 질의 0) */
  readonly pathname: string;
  readonly upstream: UpstreamMark | null;
  readonly exchange: ExchangeResult | null;
  readonly closing: Closing;
  /** 그 요청에서 refresh가 회전시킨 새 두 쿠키(처음 null — 새 refresh 토큰의 유일한 사본이라 그 뒤의 응답은 이것을 싣는다) */
  readonly rotated: RotatedCookies | null;
  /**
   * Authentik 종료 주소(x-end-session-url 값 — logout만 · 종료 설정이 유효하면 진입 때 한 번 만든다 · 처음 null). 닫는 꼴 logout인 응답과
   * 그 주소를 직접 싣는 응답(logout 검사 ① 401)이 같은 값을 싣는다(계약 :41).
   */
  readonly endSessionUrl: string | null;
}

/**
 * 요청 맥락(설계 D4-6) — 핸들러가 들어오면서 하나 만든다. origin · pathname은 요청 URL에서만 얻는다(요청 헤더 0 — C-14).
 * upstream은 종류와 ms를 한 객체로 한 번에 적는다(반쪽 상태 0 — C-8 ⑥).
 */
export interface RequestScope extends ResponseScope {
  /** 진입 시각(맥락을 만들 때 시계를 한 번 읽은 값 — 방어선 로그 ts의 첫 원천) */
  readonly startedAt: number;
  /** traceparent의 span-id(8바이트 · 0이 아님 · 소문자 16진) — 한 요청의 모든 M2M 호출이 같은 값(계약 :71) */
  readonly spanId: string;
  /** traceparent sampled 플래그(표본 추출 — 주입된 표본 함수를 맥락을 만들 때 한 번 읽는다 · 계약 :71) */
  readonly sampled: boolean;
  readonly origin: string;
  upstream: UpstreamMark | null;
  exchange: ExchangeResult | null;
  closing: Closing;
  rotated: RotatedCookies | null;
  endSessionUrl: string | null;
}

/** 로그를 내는 데 쓰는 주입 의존 둘 — 시계 · 로그 함수(gateway의 deps가 이 꼴을 채운다) */
export interface LogSink {
  now(): number;
  log(line: string): void;
}

/** respond가 싣는 그 응답의 몫 */
export interface ResponseParts {
  readonly status: number;
  /** 본문 JSON 글자열(있으면 contentType도 준다 — 글자열 본문에 런타임이 text/plain을 붙이지 않게) */
  readonly json?: string;
  /** 본문 바이트(프록시 중계 — 상류 본문을 다 읽은 고정 본문 · contentType은 상류 원문을 준다). json과 함께 주지 않는다. */
  readonly bytes?: Uint8Array<ArrayBuffer>;
  readonly contentType?: string;
  readonly location?: string;
  /** 그 응답의 Set-Cookie 줄들(줄마다 따로 싣는다 — 닫는 꼴의 삭제 · 회전 쿠키는 이 뒤에 respond가 붙인다) */
  readonly setCookies?: readonly string[];
  /**
   * 닫는 꼴과 무관하게 맥락의 종료 주소를 이 응답이 직접 싣는다(logout 검사 ① — 세션 쿠키 없음 401 · 설계 D4-9). 맥락의 종료 주소가 null이면
   * 싣지 않는다(종료 설정 무효).
   */
  readonly endSession?: boolean;
}

/** BFF 응답 한 자리 — 헤더 이름 집합 = B + 그 응답의 몫 + 닫는 꼴의 쿠키 · 종료 주소(그 밖 0) */
export function respond(scope: ResponseScope, parts: ResponseParts): Response {
  const headers = new Headers();
  if (parts.contentType !== undefined) headers.set('content-type', parts.contentType);
  headers.set('cache-control', 'no-store');
  headers.set('x-content-type-options', 'nosniff');
  headers.set('x-request-id', scope.requestId);
  if (parts.location !== undefined) headers.set('location', parts.location);
  for (const line of parts.setCookies ?? []) headers.append('set-cookie', line);
  for (const line of closingCookieLines(scope)) headers.append('set-cookie', line);
  if (scope.endSessionUrl !== null && (parts.endSession === true || scope.closing === 'logout')) {
    headers.set('x-end-session-url', scope.endSessionUrl);
  }
  return new Response(parts.json ?? parts.bytes ?? null, { status: parts.status, headers });
}

/**
 * 닫는 꼴의 Set-Cookie 줄(설계 D4-6 표): pkce = __Host-jt_pkce 삭제 · logout = __Host-jt_session · __Host-jt_csrf 삭제(쿠키를 지우는 응답은
 * 회전 쿠키를 싣지 않는다 — logout의 내부 refresh가 회전했어도) · none = 그 요청에서 refresh가 회전했으면 새 두 쿠키.
 */
function closingCookieLines(scope: ResponseScope): readonly string[] {
  if (scope.closing === 'pkce') return [deleteCookieLine(PKCE_COOKIE)];
  if (scope.closing === 'logout') return deleteSessionCookieLines();
  return scope.rotated === null ? [] : setSessionCookieLines(scope.rotated.session, scope.rotated.csrf);
}

/** problem 응답이 더 싣는 것 — 그 응답이 직접 싣는 Set-Cookie 줄 · 맥락의 종료 주소(logout 검사 ① 401) */
export type ProblemExtras = Pick<ResponseParts, 'setCookies' | 'endSession'>;

/**
 * RFC 9457 problem(계약 §오류 형식): type = 기준 + 슬러그(_ → -) · title · detail = 슬러그마다 고정 문구(입력 · 상류 값 0) ·
 * instance = 요청 pathname(질의 0) · request_id = 응답 x-request-id. extras.setCookies = 그 응답이 직접 싣는 Set-Cookie 줄(session · refresh ·
 * proxy의 무효 쿠키 · inactive 401의 두 쿠키 삭제 — 닫는 꼴의 삭제는 respond가 이 뒤에 붙인다) · extras.endSession = 종료 주소를 직접 싣는다.
 */
export function problem(scope: ResponseScope, status: number, slug: ProblemSlug, extras: ProblemExtras = {}): Response {
  const text = PROBLEMS[slug];
  const json = JSON.stringify({
    type: `${PROBLEM_TYPE_BASE}${slug.replaceAll('_', '-')}`,
    title: text.title,
    status,
    detail: text.detail,
    instance: scope.pathname,
    request_id: scope.requestId,
  });
  return respond(scope, { status, json, contentType: 'application/problem+json', ...extras });
}

/** JSON 본문 응답(/api/session · /api/health의 200 — BFF가 만든 값만 싣는다) — content-type application/json · 그 밖 헤더는 B뿐 */
export function jsonResponse(scope: ResponseScope, status: number, value: unknown): Response {
  return respond(scope, { status, json: JSON.stringify(value), contentType: 'application/json' });
}

/** 로그 level — 5xx error · 4xx warn · 그 밖 info(계약 §로그 · 마스킹) */
function levelOf(status: number): 'error' | 'warn' | 'info' {
  if (status >= 500) return 'error';
  return status >= 400 ? 'warn' : 'info';
}

/** 로그 한 줄 — 키 정확히 아홉 · 값은 맥락의 것만(요청 입력 · 상류 값 · 원문 sub 0) */
function logLine(scope: ResponseScope, ts: string, status: number): string {
  return JSON.stringify({
    ts,
    level: levelOf(status),
    request_id: scope.requestId,
    route: ROUTE_TEMPLATES[scope.route],
    status,
    upstream: scope.upstream === null ? null : scope.upstream.kind,
    upstream_ms: scope.upstream === null ? null : scope.upstream.ms,
    exchange_result: scope.exchange,
    trace_id: scope.traceId,
  });
}

/** 로그 함수 호출만 감싼다 — 로그 실패는 응답을 막지 않는다 */
function emit(sink: LogSink, line: string): void {
  try {
    sink.log(line);
  } catch {
    // 응답은 그대로 나간다
  }
}

/**
 * 정상 갈래의 끝 — 응답을 돌려주기 직전에 로그 한 줄. 줄(ts 포함)은 로그 함수를 감싼 try 밖에서 만든다 — 만들다 던지면
 * (시계 등) 줄을 내기 전이므로 방어선이 한 줄을 낸다(요청마다 정확히 한 줄 — 설계 D4-6).
 */
export function finish(scope: RequestScope, sink: LogSink, response: Response): Response {
  emit(sink, logLine(scope, new Date(sink.now()).toISOString(), response.status));
  return response;
}

/** epoch ms → ISO 글자열(유효한 시각이 아니면 null — 던지지 않는다) */
function isoOf(ms: number): string | null {
  const date = new Date(ms);
  return Number.isNaN(date.getTime()) ? null : date.toISOString();
}

/**
 * 방어선 로그 ts(설계 D4-6 · F-6) — 맥락의 진입 시각 → (맥락이 없으면) 시계 → (그것도 던지면) 고정 표지(epoch 0의 ISO 꼴).
 * 던지지 않는다.
 */
export function fallbackTs(scope: RequestScope | null, sink: LogSink): string {
  const entered = scope === null ? null : isoOf(scope.startedAt);
  if (entered !== null) return entered;
  try {
    return isoOf(sink.now()) ?? FALLBACK_LOG_TS;
  } catch {
    return FALLBACK_LOG_TS;
  }
}

/**
 * 최종 방어선(계약 §오류 형식 · 설계 D4-6): 핸들러의 예기치 못한 예외 → 503 upstream_unavailable problem + 로그 한 줄(error).
 * 쿠키는 그 라우트의 닫는 꼴이다 — 정상 응답과 같은 respond가 맥락(또는 맥락 없음의 대역)의 closing · rotated · endSessionUrl을 읽어 싣는다
 * (응답 한 자리 — 회전 뒤의 예외도 새 두 쿠키가 나가고, logout 본문 판정 통과 뒤의 예외는 두 쿠키 삭제 + 종료 주소다).
 * 상류를 부르지 않고 오류 객체를 읽지 않는다 · 로그 ts는 부르는 쪽이 fallbackTs로 정한다.
 */
export function fallback(scope: ResponseScope, ts: string, sink: LogSink): Response {
  const response = problem(scope, 503, 'upstream_unavailable');
  emit(sink, logLine(scope, ts, 503));
  return response;
}
