// apps/web/src/lib/bff/routes/callback.ts — GET /api/auth/callback(계약 엔드포인트 표 callback 행 · §return_to만의 규칙 ⑥ ·
//   판정 순서 :53 · 설계 t092 D4-9).
// 판정 순서: 메서드(GET 밖 → 404 not_found · pkce 삭제 0) → 닫는 꼴 pkce(이 뒤의 모든 응답 — 정상 · 최종 방어선 — 은 __Host-jt_pkce를
//   지운다 · 삭제는 respond가 맥락의 closing에서 싣는다) → 설정(무효 → 503) → pkce 쿠키(없음 · 둘 이상 · 복호 실패 · typ 다름 · 평문 꼴
//   오류 → 400 invalid_state) → 만료(created_at + 300 s를 넘으면 400 — 정확히 300 s는 유효) → 질의 state(정확히 하나이고 봉인 값과
//   같아야 한다 — 아니면 400) → 질의 error · code(error가 있거나 code가 정확히 하나의 비지 않은 값이 아니면 400 · 토큰 호출 0) →
//   봉인 return_to 재검증(다시 디코딩하지 않는다 — 어긋나면 400 invalid_return_to · 토큰 호출 0) → 코드 교환 → 결과(400 + invalid_grant →
//   400 invalid_state / 그 밖 실패 · 3xx · 4xx · 5xx · 꼴 오류 → 503) → ID 토큰 클레임(위반 → 503) → 세션 · CSRF 봉인 → 302.
// identity-admin을 부르지 않는다(로그인이 identity-admin 장애에 묶이지 않는다). ID 토큰은 서명을 검증하지 않는다 — 토큰 엔드포인트에서
//   TLS로 직접 받은 ID 토큰이다(OIDC Core 3.1.3.7 · JWKS 호출 0). origin은 요청 URL의 것이다(요청 헤더 0 — C-14).

import { CSRF_BYTES, CSRF_COOKIE, PKCE_COOKIE, PKCE_TTL_SECONDS, PKCE_TYP, SESSION_COOKIE, SESSION_TYP, UUID } from '../constants';
import { readCookies, setCookieLine } from '../cookies';
import type { BffConfig } from '../env';
import { returnToLocation } from '../paths';
import { type RequestScope, problem, respond } from '../respond';
import { type PkcePlain, asPkce, fromBase64url, isClaimId, jsonObject, seal, toHex, unseal } from '../seal';
import { type UpstreamDeps, call, codeExchange, isInvalidGrant, isNonEmptyString, readCodeTokens } from '../upstream';

/** callback이 쓰는 주입 의존 — 상류 통로 · 시계 · 난수(CSRF 값) */
export interface CallbackDeps extends UpstreamDeps {
  randomBytes(n: number): Uint8Array;
}

/** ID 토큰에서 세션 평문으로 옮기는 몫(계약 :23 — email · name은 비지 않은 글자열일 때만) */
interface SessionClaims {
  readonly sub: string;
  readonly sid: string;
  readonly tenant_id: string;
  readonly issued_at: number;
  readonly email?: string;
  readonly name?: string;
}

export async function callback(scope: RequestScope, request: Request, config: BffConfig | null, deps: CallbackDeps): Promise<Response> {
  if (request.method !== 'GET') return problem(scope, 404, 'not_found');
  scope.closing = 'pkce';
  if (config === null) return problem(scope, 503, 'upstream_unavailable');

  const pkce = await readPkce(request, config.key);
  if (pkce === null || deps.now() > (pkce.created_at + PKCE_TTL_SECONDS) * 1000) return problem(scope, 400, 'invalid_state');

  const query = new URL(request.url).searchParams;
  const states = query.getAll('state');
  if (states.length !== 1 || states[0] !== pkce.state) return problem(scope, 400, 'invalid_state');
  const codes = query.getAll('code');
  if (query.has('error') || codes.length !== 1 || codes[0] === '') return problem(scope, 400, 'invalid_state');

  const location = returnToLocation(pkce.return_to, scope.origin);
  if (location === null) return problem(scope, 400, 'invalid_return_to');

  const result = await call(scope, deps, 'authentik', codeExchange(config, scope.origin, codes[0], pkce.verifier));
  if (isInvalidGrant(result)) return problem(scope, 400, 'invalid_state');
  const tokens = readCodeTokens(result);
  if (tokens === null) return problem(scope, 503, 'upstream_unavailable');
  const claims = idTokenClaims(tokens.idToken, config, deps.now());
  if (claims === null) return problem(scope, 503, 'upstream_unavailable');

  const session = await seal(config.key, SESSION_TYP, { refresh_token: tokens.refreshToken, ...claims });
  const csrf = toHex(deps.randomBytes(CSRF_BYTES));
  return respond(scope, {
    status: 302,
    location,
    setCookies: [setCookieLine(SESSION_COOKIE, session), setCookieLine(CSRF_COOKIE, csrf)],
  });
}

/** __Host-jt_pkce — 정확히 하나 · 복호(typ jt-pkce) · 평문 꼴. 없음 · 둘 이상 · 그 밖 실패면 null(→ 400 invalid_state). */
async function readPkce(request: Request, key: Uint8Array): Promise<PkcePlain | null> {
  const values = readCookies(request.headers.get('cookie')).get(PKCE_COOKIE.name) ?? [];
  if (values.length !== 1) return null;
  const plain = await unseal(key, PKCE_TYP, values[0]);
  return plain === null ? null : asPkce(plain);
}

/** aud — 글자열이면 같아야 하고, 배열이면 모두 글자열이며 client id를 담아야 한다(계약 :40). 그 밖의 꼴은 거부. */
function hasAudience(aud: unknown, clientId: string): boolean {
  if (typeof aud === 'string') return aud === clientId;
  return Array.isArray(aud) && aud.every((item) => typeof item === 'string') && aud.includes(clientId);
}

/**
 * ID 토큰 클레임 검사(계약 :40 · 설계 D4-9 ⑨): iss = AUTHENTIK_ISSUER · aud ∋ WEB_BFF_CLIENT_ID · exp × 1000 > 지금 · iat 정수 ·
 * sub · sid 출력 가능 ASCII 1–255자 · tenant_id UUID. 위반이면 null(→ 503). 결과 = 세션 평문의 몫(issued_at = iat — 세션 시작 시각).
 */
function idTokenClaims(idToken: string, config: BffConfig, now: number): SessionClaims | null {
  const payload = fromBase64url(idToken.split('.')[1]);
  const id = payload === null ? null : jsonObject(payload);
  if (id === null) return null;
  const { iss, aud, exp, iat, sub, sid, tenant_id: tenantId, email, name } = id;
  if (iss !== config.issuer || !hasAudience(aud, config.clientId)) return null;
  if (typeof exp !== 'number' || !(exp * 1000 > now)) return null;
  if (typeof iat !== 'number' || !Number.isInteger(iat)) return null;
  if (!isClaimId(sub) || !isClaimId(sid) || typeof tenantId !== 'string' || !UUID.test(tenantId)) return null;
  return {
    sub,
    sid,
    tenant_id: tenantId,
    issued_at: iat,
    ...(isNonEmptyString(email) ? { email } : {}),
    ...(isNonEmptyString(name) ? { name } : {}),
  };
}
