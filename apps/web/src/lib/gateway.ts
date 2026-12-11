// apps/web/src/lib/gateway.ts — BFF gateway의 공개 표면(계약 contracts/bff-api.md · 설계 t092 D4-1 · T089 시험 머리 주석이 API 정본).
// 밖으로 나가는 길은 주입된 deps 다섯뿐이다(상류 통로 · 시계 · 난수 · 표본 · 로그 한 줄). 내부는 ./bff/* 로 나눈다(설계 D2 · D4-2).
// 핸들러마다: 요청 맥락 → 라우트 판정 → 응답 한 자리(respond) → 로그 한 줄(finish). 맥락 생성부터 로그 줄까지 예기치 못한 예외는
//   최종 방어선(fallback — 503 upstream_unavailable · 그 라우트의 닫는 꼴 · 로그 한 줄)이 받는다(설계 D4-6). 방어선은 전함수다 —
//   맥락을 만들다 던져도 라우트 이름과 try로 읽은 메서드로 같은 꼴을 정한다(F-6).
// 조각 ②: login. 조각 ③: callback · 방어선의 맥락 없음 갈래. 조각 ④: session · health · 인스턴스마다 isolate 캐시(폐기 확인) ·
//   맥락의 span-id · sampled. 조각 ⑤: refresh · proxy · 교환 캐시 · 맥락의 회전 쿠키(rotated — 처음 null). 조각 ⑥: logout · 종료 설정
//   (AUTHENTIK_ISSUER · WEB_BFF_CLIENT_ID — 설정 전체와 따로 한 번 계산) · 맥락의 종료 주소(endSessionUrl — 처음 null). 일곱 라우트가 다 섰다.

import type { RouteName } from './bff/constants';
import { resolveConfig, resolveEndSession } from './bff/env';
import { type RequestScope, type ResponseScope, fallback, fallbackTs, finish } from './bff/respond';
import { callback } from './bff/routes/callback';
import { health } from './bff/routes/health';
import { login } from './bff/routes/login';
import { logout } from './bff/routes/logout';
import { proxy } from './bff/routes/proxy';
import { refresh } from './bff/routes/refresh';
import { session } from './bff/routes/session';
import { toHex } from './bff/seal';
import { createSessionCaches } from './bff/session';

export { AUTHORIZE_SCOPE } from './bff/constants';
export { validateEnv } from './bff/env';
export { isSameOriginPath, matchProxyRoute } from './bff/paths';
export { s256 } from './bff/seal';

/** 일곱 이름만 읽는다(SESSION_ENCRYPTION_KEY · WEB_BFF_CLIENT_SECRET · CF_ACCESS_CLIENT_ID · CF_ACCESS_CLIENT_SECRET ·
 *  IDENTITY_M2M_URL · AUTHENTIK_ISSUER · WEB_BFF_CLIENT_ID). */
export type GatewayEnv = Readonly<Record<string, string | undefined>>;

export interface GatewayDeps {
  /** 유일한 상류 통로 — 인자는 Request 하나(속성 꼴로 선언한다 · 설계 D4-1 · F-13) */
  fetch: (req: Request) => Promise<Response>;
  /** epoch ms — 유일한 시계 */
  now(): number;
  /** PKCE verifier · state · CSRF 값만 */
  randomBytes(n: number): Uint8Array;
  /** traceparent sampled */
  sample(): boolean;
  /** 요청마다 정확히 한 줄 JSON */
  log(line: string): void;
}

export type Handler = (req: Request) => Promise<Response>;

export interface Gateway {
  login: Handler;
  callback: Handler;
  logout: Handler;
  refresh: Handler;
  session: Handler;
  health: Handler;
  proxy: Handler;
}

/** 라우트 판정 — 맥락과 요청을 받아 응답 하나(로그 · 방어선은 guard가 맡는다) */
type RouteHandler = (scope: RequestScope, request: Request) => Promise<Response>;

/** traceparent의 trace-id · span-id 바이트 수(계약 :71 — 16 · 8바이트 · 0이 아님) */
const TRACE_ID_BYTES = 16;
const SPAN_ID_BYTES = 8;

/** 0이 아닌 무작위 size바이트의 소문자 16진(trace-id · span-id — 주입 난수는 PKCE · CSRF에만 쓴다) */
function nonZeroHex(size: number): string {
  for (;;) {
    const bytes = crypto.getRandomValues(new Uint8Array(size));
    if (bytes.some((byte) => byte !== 0)) return toHex(bytes);
  }
}

/**
 * 요청 맥락 — 진입 시각은 시계를 한 번 읽은 값 · origin · pathname은 요청 URL에서만(요청 헤더 0 — C-14) · trace-id · span-id는 요청마다
 * 새로(클라이언트 traceparent 0) · sampled는 주입 표본 함수를 한 번 읽는다(한 요청의 모든 M2M 호출이 같은 값) · 닫는 꼴은 none에서 시작
 */
function openScope(route: RouteName, request: Request, deps: GatewayDeps): RequestScope {
  const startedAt = deps.now();
  const url = new URL(request.url);
  return {
    route,
    requestId: crypto.randomUUID(),
    traceId: nonZeroHex(TRACE_ID_BYTES),
    spanId: nonZeroHex(SPAN_ID_BYTES),
    sampled: deps.sample(),
    startedAt,
    origin: url.origin,
    pathname: url.pathname,
    upstream: null,
    exchange: null,
    closing: 'none',
    rotated: null,
    endSessionUrl: null,
  };
}

/**
 * 맥락 없음(맥락을 만들다 던짐 — 설계 D4-6 · F-6)의 방어선 대역 — 새 요청 id · 새 추적 id · try로 읽은 pathname(던지면 /) ·
 * 닫는 꼴 = 라우트 이름(조립 때 클로저로 받은 것)과 try로 읽은 메서드: callback이고 GET이면 pkce(계약 :40 「계약 메서드 요청은
 * 어느 결과든」), 그 밖은 none(logout은 검사 통과를 알 수 없어 지우지 않는다 · 메서드를 읽다 던지면 none). 던지지 않는다.
 */
function detachedScope(route: RouteName, request: Request): ResponseScope {
  let pathname = '/';
  try {
    pathname = new URL(request.url).pathname;
  } catch {
    // instance는 / 로 둔다
  }
  let method: string | null = null;
  try {
    method = request.method;
  } catch {
    // 메서드를 모르면 계약 메서드 요청인지 알 수 없으므로 쿠키를 싣지 않는다
  }
  return {
    route,
    requestId: crypto.randomUUID(),
    traceId: nonZeroHex(TRACE_ID_BYTES),
    pathname,
    upstream: null,
    exchange: null,
    closing: route === 'callback' && method === 'GET' ? 'pkce' : 'none',
    rotated: null,
    endSessionUrl: null,
  };
}

/** 핸들러 하나 — 맥락 생성 · 판정 · 응답 · 로그 한 줄을 모두 최종 방어선 안에서 한다(거부 0 — 방어선마저 던지는 이중 결함은 어댑터 몫) */
function guard(route: RouteName, deps: GatewayDeps, handle: RouteHandler): Handler {
  return async (request) => {
    let scope: RequestScope | null = null;
    try {
      scope = openScope(route, request, deps);
      return finish(scope, deps, await handle(scope, request));
    } catch {
      return fallback(scope ?? detachedScope(route, request), fallbackTs(scope, deps), deps);
    }
  };
}

/**
 * 던지지 않는다(설정이 무효여도 — 설정 · 종료 설정은 여기서 한 번 계산한다) · 반환 객체의 자기 키는 정확히 일곱이다. isolate 캐시는
 * 인스턴스마다 한 번 만든다(라우트 사이에 공유된다 — 상한이 있는 공장으로만 · C-27).
 */
export function createGateway(env: GatewayEnv, deps: GatewayDeps): Gateway {
  const config = resolveConfig(env);
  const endSession = resolveEndSession(env);
  const caches = createSessionCaches();
  return {
    login: guard('login', deps, (scope, request) => login(scope, request, config, deps)),
    callback: guard('callback', deps, (scope, request) => callback(scope, request, config, deps)),
    logout: guard('logout', deps, (scope, request) => logout(scope, request, config, endSession, caches, deps)),
    refresh: guard('refresh', deps, (scope, request) => refresh(scope, request, config, caches, deps)),
    session: guard('session', deps, (scope, request) => session(scope, request, config, caches, deps)),
    health: guard('health', deps, (scope, request) => health(scope, request, config, deps)),
    proxy: guard('proxy', deps, (scope, request) => proxy(scope, request, config, caches, deps)),
  };
}
