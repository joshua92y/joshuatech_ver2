// apps/web/src/lib/bff/session.ts — 세션 관문 · isolate 캐시(계약 contracts/bff-api.md §세션 쿠키 「쿠키 판독 · CSRF」 · §하류 호출 규약
//   「폐기 확인」 · §타임아웃 · 재시도 · 설계 t092 D4-8).
// 관문 = 쿠키 판독(없음 · 무효 · 세션) → 폐기 확인(2 s 캐시 — active · inactive 판정 모두 저장 · 판정 아님은 저장 0 · C-19 s).
//   active일 때만 VerifiedSession 낙인이 나온다 — refresh · 교환은 이 낙인의 세션만 받는다(확인 없는 회전 경로 0 — 계약 :78 「gateway의
//   관문 하나를 거친 세션만」 · 낙인은 형 수준이다 — 런타임 값 0).
// inactive: 쿠키의 refresh 토큰을 RFC 7009로 폐기한다(3 s · 결과를 보지 않는다 — 시간 초과 · 실패해도 진행 · 계약 :78 ① · :88).
// 캐시는 gateway 인스턴스마다 createSessionCaches()로 한 번 만든다 — 공장 createBoundedCache(CACHE_MAX_ENTRIES) 하나로만(C-27).
// 조각 ④: 쿠키 판독 · 폐기 확인 캐시 · inactive의 RFC 7009.
// 조각 ⑤: 교환 캐시 · 내부 refresh(회전 — 새 두 쿠키를 맥락 rotated에 한 번에 둔다) · 교환 토큰 확보(캐시 → refresh → 교환) · 그 세션의
//   교환 항목 비움(정적 맵의 aud를 돌며 있는지 묻지 않고 지운다 — G-16 · refresh 라우트 성공과 session · refresh · proxy의 inactive) ·
//   inactive 응답 한 자리(rejectInactive). refresh · 교환은 VerifiedSession만 받는다(확인 없는 회전 경로 0).
// 조각 ⑥(logout): 세션 쿠키가 있는가(키 없이 — 검사 ①) · 회전 · 교환 결과가 그 세션이 지금 쥔 refresh 토큰을 함께 돌려준다(회전했으면 새 값 —
//   RFC 7009가 폐기한다) · RFC 7009의 2xx 여부 · 그 세션의 확인 항목 + 교환 항목 비움(logout ⑩ — 같은 쿠키 사본이 캐시된 active를 타지 못하게).

import { type BoundedCache, createBoundedCache } from './cache';
import {
  CACHE_MAX_ENTRIES,
  CHECK_CACHE_TTL_MS,
  CSRF_BYTES,
  EXCHANGE_TTL_CAP_SECONDS,
  EXCHANGE_TTL_MARGIN_SECONDS,
  PROXY_MAP,
  SESSION_COOKIE,
  SESSION_TYP,
} from './constants';
import { deleteSessionCookieLines, readCookies, readCsrfCookie } from './cookies';
import type { BffConfig } from './env';
import { type RequestScope, problem } from './respond';
import { type SessionPlain, asSession, jsonObject, seal, toHex, unseal } from './seal';
import {
  type CallResult,
  type UpstreamDeps,
  call,
  isInvalidGrant,
  isSuccess,
  readExchangedToken,
  readRefreshTokens,
  refreshGrant,
  sessionCheck,
  tokenExchange,
  tokenRevocation,
} from './upstream';

/** gateway 인스턴스 하나의 isolate 캐시 */
export interface SessionCaches {
  /** 폐기 확인 판정(active 여부) — 키 = [sub, issued_at, sid] · 수명 2 s */
  readonly checks: BoundedCache<boolean>;
  /** 교환 토큰 — 키 = [sub, issued_at, aud] · 수명 = 저장 시각 + (min(expires_in, 300) − 30) s(계약 :33 · :90) */
  readonly exchanges: BoundedCache<string>;
}

/** 인스턴스마다 한 번 — 캐시는 상한이 있는 공장으로만 만든다(맨 Map 0) */
export function createSessionCaches(): SessionCaches {
  return { checks: createBoundedCache<boolean>(CACHE_MAX_ENTRIES), exchanges: createBoundedCache<string>(CACHE_MAX_ENTRIES) };
}

/** refresh · 교환이 쓰는 주입 의존 — 상류 통로 · 시계 · 난수(회전 응답의 새 CSRF 값만) */
export interface SessionDeps extends UpstreamDeps {
  randomBytes(n: number): Uint8Array;
}

/** 세션 쿠키 판독 결과 */
export type CookieRead =
  | { readonly kind: 'none' }
  | { readonly kind: 'invalid' }
  | { readonly kind: 'session'; readonly session: SessionPlain };

const NO_COOKIE: CookieRead = { kind: 'none' };
const INVALID_COOKIE: CookieRead = { kind: 'invalid' };

/**
 * __Host-jt_session이 있는가(값 · 개수와 무관 · 키 없이 — logout 검사 ①은 「없음」만 가른다: 설정이 무효여도 먼저 판정하고, 무효 쿠키는 ⑤에서
 * 가른다 · 계약 :41 · :52). 접두 없는 옛 이름은 다른 이름이라 없는 것과 같다.
 */
export function hasSessionCookie(request: Request): boolean {
  return readCookies(request.headers.get('cookie')).has(SESSION_COOKIE.name);
}

/**
 * __Host-jt_session 판독(계약 :27 · :31 · 설계 D4-4 · D4-5): 없음 → none(401 · Set-Cookie 0) · 같은 이름 둘 이상 · 복호 실패(모르는 접두 ·
 * typ 다름 · 보호 헤더 · 변조 · 다른 키) · 평문 꼴 오류(키 집합 · 필수 sid 없음 등) → invalid(두 쿠키를 지운 401). 접두 없는 옛 이름은
 * 다른 이름이라 보지 않는다(없는 것과 같다).
 */
export async function readSessionCookie(request: Request, key: Uint8Array): Promise<CookieRead> {
  const values = readCookies(request.headers.get('cookie')).get(SESSION_COOKIE.name);
  if (values === undefined) return NO_COOKIE;
  if (values.length !== 1) return INVALID_COOKIE;
  const plain = await unseal(key, SESSION_TYP, values[0]);
  const session = plain === null ? null : asSession(plain);
  return session === null ? INVALID_COOKIE : { kind: 'session', session };
}

declare const VERIFIED: unique symbol;

/** 폐기 확인에서 active로 판정된 세션 — 이 모듈의 verifySession만 내는 낙인 형(형 수준 · 런타임 값 0) */
export type VerifiedSession = SessionPlain & { readonly [VERIFIED]: true };

/** 폐기 확인 판정 — active(낙인) · inactive · 판정 아님(4xx · 5xx · 3xx · 시간 초과 · 통로 예외 · 본문 꼴 오류 · active 없음) */
export type Verdict =
  | { readonly kind: 'active'; readonly session: VerifiedSession }
  | { readonly kind: 'inactive' }
  | { readonly kind: 'unknown' };

const INACTIVE: Verdict = { kind: 'inactive' };
const UNKNOWN: Verdict = { kind: 'unknown' };

/** 판정에 쓰는 상류 응답 = 상태 200이고 본문 JSON 객체의 active가 boolean인 것뿐(계약 :78) — 그 밖은 undefined(판정 아님) */
function verdictOf(result: CallResult): boolean | undefined {
  if (!result.ok || result.status !== 200) return undefined;
  const active = jsonObject(result.bytes)?.active;
  return typeof active === 'boolean' ? active : undefined;
}

/** 폐기 확인 캐시 키 — JSON [sub, issued_at, sid](구분자 충돌 0 · 계약 :89) */
function checkKey(session: SessionPlain): string {
  return JSON.stringify([session.sub, session.issued_at, session.sid]);
}

/**
 * 폐기 확인(계약 :78 · :89 · 설계 D4-8): 캐시 키 = JSON [sub, issued_at, sid](구분자 충돌 0) · 적중 ⇔ now − 저장 < 2000 ms. 미스면
 * GET /session/check(3 s · cache no-store) → 판정이면 저장한다(active · inactive 모두) · 판정 아님은 저장하지 않는다(다음 요청이 다시
 * 묻는다). 적중이면 상류 호출 0이다.
 */
export async function verifySession(
  scope: RequestScope,
  deps: UpstreamDeps,
  config: BffConfig,
  caches: SessionCaches,
  session: SessionPlain,
): Promise<Verdict> {
  const key = checkKey(session);
  let active = caches.checks.get(key, deps.now());
  if (active === undefined) {
    active = verdictOf(await call(scope, deps, 'identity-admin', sessionCheck(config, scope, session)));
    if (active === undefined) return UNKNOWN;
    const storedAt = deps.now();
    caches.checks.set(key, active, storedAt + CHECK_CACHE_TTL_MS, storedAt);
  }
  return active ? { kind: 'active', session: session as VerifiedSession } : INACTIVE;
}

/**
 * RFC 7009(계약 :78 ① · :88 · :41): refresh 토큰을 폐기하고 2xx였는지 돌려준다. inactive · 판정 아님 · logout 실패 갈래는 결과를 보지 않고
 * 진행한다(시간 초과 · 실패해도) — logout의 active 갈래만 그 결과로 204 · 503을 가른다.
 */
export async function revokeRefreshToken(scope: RequestScope, deps: UpstreamDeps, config: BffConfig, refreshToken: string): Promise<boolean> {
  return isSuccess(await call(scope, deps, 'authentik', tokenRevocation(config, refreshToken)));
}

/**
 * inactive 응답(계약 :78 ①–③ · 설계 D4-8 · D4-9 session ③ — session · refresh · proxy가 함께 쓴다): 쿠키의 refresh 토큰을 RFC 7009로 폐기한다
 * (결과를 보지 않는다) → 그 세션의 교환 항목을 지운다(교환 항목만 — 방금 저장한 inactive 판정은 2 s 동안 남는다) → 두 쿠키를 지운 401
 * session_revoked. 교환 토큰을 확인 뒤에만 쓰는 규율의 방어선이다(폐기는 되돌아가지 않는다 — 계약 :33).
 */
export async function rejectInactive(
  scope: RequestScope,
  deps: UpstreamDeps,
  config: BffConfig,
  caches: SessionCaches,
  session: SessionPlain,
): Promise<Response> {
  await revokeRefreshToken(scope, deps, config, session.refresh_token);
  forgetExchanges(caches, session);
  return problem(scope, 401, 'session_revoked', { setCookies: deleteSessionCookieLines() });
}

/**
 * 내부 refresh 결과 — 회전(새 access — 교환의 subject_token · 새 세션 쿠키에 봉인한 refresh 토큰 — 응답에 없었으면 옛 값) 또는 실패(invalid_grant
 * 여부 — refresh 라우트만 가른다)
 */
export type Rotation =
  | { readonly kind: 'rotated'; readonly accessToken: string; readonly refreshToken: string }
  | { readonly kind: 'failed'; readonly invalidGrant: boolean };

/**
 * 내부 refresh(계약 :42 · :45 · 설계 D4-8 ② ③): 쿠키의 refresh 토큰으로 재발급한다. 성공하면 새 세션 평문(새 refresh_token — 응답에 없으면
 * 옛 값 · 나머지 그대로 · issued_at 그대로)을 봉인하고, 함께 실을 CSRF 값(들어온 __Host-jt_csrf가 유효 꼴이면 그 값 · 아니면 새 값 — C-19 n)을
 * 정해 맥락 rotated에 한 번에 둔다 — 그 뒤의 응답(방어선 포함)은 이 값으로 새 두 쿠키를 싣는다. 실패(3xx · 4xx · 5xx · 시간 초과 · 통로
 * 예외 · 응답 꼴 오류)면 회전 0.
 */
export async function rotateSession(
  scope: RequestScope,
  deps: SessionDeps,
  config: BffConfig,
  session: VerifiedSession,
  request: Request,
): Promise<Rotation> {
  const result = await call(scope, deps, 'authentik', refreshGrant(config, session.refresh_token));
  const tokens = readRefreshTokens(result);
  if (tokens === null) return { kind: 'failed', invalidGrant: isInvalidGrant(result) };
  const refreshToken = tokens.refreshToken ?? session.refresh_token;
  const sealed = await seal(config.key, SESSION_TYP, { ...session, refresh_token: refreshToken });
  const csrf = readCsrfCookie(request) ?? toHex(deps.randomBytes(CSRF_BYTES));
  scope.rotated = { session: sealed, csrf };
  return { kind: 'rotated', accessToken: tokens.accessToken, refreshToken };
}

/**
 * 교환 토큰 확보 결과 — 토큰(캐시 적중 · 교환 성공) · 내부 refresh 실패(교환 0) · 교환 거부(400 · 403) · 교환 오류(그 밖 실패). 모두 그 세션이
 * 지금 쥔 refresh 토큰을 함께 싣는다 — 내부 refresh가 회전했으면 새 값, 아니면(캐시 적중 · refresh 실패) 쿠키의 값(logout의 RFC 7009 —
 * 계약 :41 「내부 refresh가 회전했으면 새 refresh」).
 */
export type Exchange =
  | { readonly kind: 'token'; readonly token: string; readonly refreshToken: string }
  | { readonly kind: 'refresh_failed' | 'denied' | 'error'; readonly refreshToken: string };

/** 교환 캐시 키 — JSON [sub, issued_at, aud](구분자 충돌 0 · issued_at을 넣어 재로그인한 세션이 옛 교환 토큰을 받지 않는다 — 계약 :33) */
function exchangeKey(session: SessionPlain, aud: string): string {
  return JSON.stringify([session.sub, session.issued_at, aud]);
}

/**
 * 교환 토큰 확보(설계 D4-8 ensureExchange — 폐기 확인 active 뒤에만): ① 교환 캐시 적중 → cache_hit ② 미스 → 내부 refresh(실패면 교환 0 ·
 * exchange_result는 null 그대로) ③ 교환(audience = pod): 400 · 403 → denied / 그 밖 실패 → error / 성공 → exchanged · expires_in이 정수이고
 * 수명 min(expires_in, 300) − 30 s가 0보다 크면 캐시한다.
 */
export async function ensureExchange(
  scope: RequestScope,
  deps: SessionDeps,
  config: BffConfig,
  caches: SessionCaches,
  session: VerifiedSession,
  aud: string,
  request: Request,
): Promise<Exchange> {
  const key = exchangeKey(session, aud);
  const cached = caches.exchanges.get(key, deps.now());
  if (cached !== undefined) {
    scope.exchange = 'cache_hit';
    return { kind: 'token', token: cached, refreshToken: session.refresh_token };
  }
  const rotation = await rotateSession(scope, deps, config, session, request);
  if (rotation.kind === 'failed') return { kind: 'refresh_failed', refreshToken: session.refresh_token };
  const { refreshToken } = rotation;
  const result = await call(scope, deps, 'authentik', tokenExchange(config, rotation.accessToken, aud));
  if (result.ok && (result.status === 400 || result.status === 403)) {
    scope.exchange = 'denied';
    return { kind: 'denied', refreshToken };
  }
  const exchanged = readExchangedToken(result);
  if (exchanged === null) {
    scope.exchange = 'error';
    return { kind: 'error', refreshToken };
  }
  scope.exchange = 'exchanged';
  if (exchanged.expiresIn !== undefined) {
    const ttlSeconds = Math.min(exchanged.expiresIn, EXCHANGE_TTL_CAP_SECONDS) - EXCHANGE_TTL_MARGIN_SECONDS;
    if (ttlSeconds > 0) {
      const storedAt = deps.now();
      caches.exchanges.set(key, exchanged.accessToken, storedAt + ttlSeconds * 1000, storedAt);
    }
  }
  return { kind: 'token', token: exchanged.accessToken, refreshToken };
}

/**
 * 그 세션(sub + issued_at)의 교환 항목을 모든 aud에서 지운다(계약 :42 · :90 — refresh 라우트 성공). 정적 맵의 pod 이름(= aud)을 돌며
 * 항목이 있는지 묻지 않고 지운다(접두 훑기 0 · 설계 D4-8 · G-16).
 */
export function forgetExchanges(caches: SessionCaches, session: SessionPlain): void {
  for (const aud of PROXY_MAP.keys()) caches.exchanges.delete(exchangeKey(session, aud));
}

/**
 * logout의 캐시 비움(계약 :41 「그 isolate의 폐기 확인 · 교환 캐시에서 이 세션 항목을 지움」 · 설계 D4-8 · D4-9 logout ⑩): 그 세션의 폐기 확인
 * 항목(키 [sub, issued_at, sid]) + 교환 항목(모든 aud) — 로그아웃 뒤 같은 쿠키 사본이 캐시된 active · 교환 토큰을 타지 못하게(G11-13).
 * 있는지 묻지 않고 지운다. 다른 isolate의 확인 캐시는 2 s까지 남는다.
 */
export function forgetSession(caches: SessionCaches, session: SessionPlain): void {
  caches.checks.delete(checkKey(session));
  forgetExchanges(caches, session);
}
