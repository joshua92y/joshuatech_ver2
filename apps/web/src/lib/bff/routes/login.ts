// apps/web/src/lib/bff/routes/login.ts — GET /api/auth/login(계약 엔드포인트 표 login 행 · §return_to만의 규칙 · 설계 t092 D4-9).
// 판정 순서: 메서드(GET 밖 → 404 not_found — 설정보다 먼저) → 설정(무효 → 503) → return_to(실패 → 400 invalid_return_to) →
//   state · verifier · challenge → __Host-jt_pkce 봉인 → 「이름=값」 바이트 상한(넘으면 400) → 302 authorize + pkce 설정.
// 상류 호출 0. 들어온 쿠키 · 요청 헤더를 읽지 않는다(origin은 요청 URL의 것 — C-14).

import { AUTHORIZE_SCOPE, COOKIE_MAX_BYTES, PKCE_COOKIE, PKCE_TYP, ROUTE_TEMPLATES } from '../constants';
import { setCookieLine } from '../cookies';
import type { BffConfig } from '../env';
import { readReturnTo } from '../paths';
import { type RequestScope, problem, respond } from '../respond';
import { s256, seal, toBase64url } from '../seal';

/** login이 쓰는 주입 의존 둘(시계 · 난수) */
export interface LoginDeps {
  now(): number;
  randomBytes(n: number): Uint8Array;
}

const utf8 = new TextEncoder();

export async function login(scope: RequestScope, request: Request, config: BffConfig | null, deps: LoginDeps): Promise<Response> {
  if (request.method !== 'GET') return problem(scope, 404, 'not_found');
  if (config === null) return problem(scope, 503, 'upstream_unavailable');
  const returnTo = readReturnTo(request.url, scope.origin);
  if (returnTo === null) return problem(scope, 400, 'invalid_return_to');

  const state = toBase64url(deps.randomBytes(32));
  const verifier = toBase64url(deps.randomBytes(32));
  const challenge = await s256(verifier);
  const sealed = await seal(config.key, PKCE_TYP, {
    state,
    verifier,
    return_to: returnTo,
    created_at: Math.floor(deps.now() / 1000),
  });
  if (utf8.encode(`${PKCE_COOKIE.name}=${sealed}`).length > COOKIE_MAX_BYTES) return problem(scope, 400, 'invalid_return_to');

  // 질의는 정확히 일곱(계약 :39 · 설계 D4-9) — scope는 공개 표면의 상수 하나만 쓴다(D7)
  const location = new URL(config.authorizeUrl);
  const query = location.searchParams;
  query.set('response_type', 'code');
  query.set('client_id', config.clientId);
  query.set('redirect_uri', `${scope.origin}${ROUTE_TEMPLATES.callback}`);
  query.set('scope', AUTHORIZE_SCOPE);
  query.set('state', state);
  query.set('code_challenge', challenge);
  query.set('code_challenge_method', 'S256');
  return respond(scope, { status: 302, location: location.href, setCookies: [setCookieLine(PKCE_COOKIE, sealed)] });
}
