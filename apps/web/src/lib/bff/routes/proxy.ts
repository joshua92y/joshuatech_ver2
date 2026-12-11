// apps/web/src/lib/bff/routes/proxy.ts — ALL /api/proxy/<pod>/<path>(계약 엔드포인트 표 proxy 행 · 판정 순서 :50 · §하류 호출 규약 · 설계 t092
//   D4-9 · C-19 p).
// 판정 순서: 정적 맵 · 메서드 · 경로(matchProxyRoute — 요청 URL의 원문 pathname 정확 일치 · GET만 · 맵 밖이면 404 not_found — 설정 · 쿠키보다
//   먼저 · 상류 0) → 설정(무효 → 503) → 세션 쿠키(없음 → 401 · Set-Cookie 0 / 무효 → 두 쿠키를 지운 401) → 폐기 확인(inactive → RFC 7009 →
//   그 세션의 교환 항목 비움 → 두 쿠키를 지운 401 / 판정 아님 → 503 · 쿠키 유지) → 교환 토큰 확보(캐시 적중 · 또는 내부 refresh → 교환:
//   내부 refresh 실패(invalid_grant 포함 전부) → 503 · Set-Cookie 0 · 교환 0 · pod 0 / 교환 400 · 403 → 401 exchange_denied / 그 밖 교환
//   실패 → 503) → pod 호출 → 중계.
// 중계(C-19 p): pod가 만든 꼴 — 2xx(본문을 실을 수 없는 204 · 205 제외)이고 미디어 타입이 application/json · 또는 4xx이고
//   application/problem+json — 만 상태 · 본문(바이트 그대로 · 1 MiB 상한 안) · content-type(원문 그대로)을 옮긴다. 그 밖(실패 · 3xx · 5xx · 다른
//   타입 · 상한 초과 · 204 · 205)은 503 upstream_unavailable(BFF problem). 그 밖의 상류 응답 헤더는 옮기지 않는다.
// 내부 refresh가 회전했으면 그 뒤의 모든 응답(2xx · 4xx · 503 · 방어선)은 respond가 맥락 rotated에서 새 두 쿠키를 싣는다.
// 상류 URL은 정적 맵의 기준 URL + 일치한 허용 경로 상수다(pod 세그먼트로 호스트를 조립하지 않는다 · 클라이언트 경로 · 질의를 잇지 않는다).

import { deleteSessionCookieLines } from '../cookies';
import type { BffConfig } from '../env';
import { matchProxyRoute } from '../paths';
import { type RequestScope, problem, respond } from '../respond';
import { type SessionCaches, type SessionDeps, ensureExchange, readSessionCookie, rejectInactive, verifySession } from '../session';
import { type Answered, type CallResult, call, podRequest } from '../upstream';

export async function proxy(
  scope: RequestScope,
  request: Request,
  config: BffConfig | null,
  caches: SessionCaches,
  deps: SessionDeps,
): Promise<Response> {
  const match = matchProxyRoute(request.url, request.method);
  if (match === null) return problem(scope, 404, 'not_found');
  if (config === null) return problem(scope, 503, 'upstream_unavailable');

  const read = await readSessionCookie(request, config.key);
  if (read.kind === 'none') return problem(scope, 401, 'session_revoked');
  if (read.kind === 'invalid') return problem(scope, 401, 'session_revoked', { setCookies: deleteSessionCookieLines() });

  const verdict = await verifySession(scope, deps, config, caches, read.session);
  if (verdict.kind === 'unknown') return problem(scope, 503, 'upstream_unavailable');
  if (verdict.kind === 'inactive') return rejectInactive(scope, deps, config, caches, read.session);

  const exchange = await ensureExchange(scope, deps, config, caches, verdict.session, match.pod, request);
  if (exchange.kind === 'denied') return problem(scope, 401, 'exchange_denied');
  if (exchange.kind !== 'token') return problem(scope, 503, 'upstream_unavailable');

  const result = await call(scope, deps, 'identity-admin', podRequest(config, scope, verdict.session, match.path, exchange.token));
  if (!isRelayable(result)) return problem(scope, 503, 'upstream_unavailable');
  return respond(scope, { status: result.status, bytes: result.bytes, contentType: result.contentType ?? undefined });
}

/**
 * 중계하는 상류 응답(계약 :45 · C-19 p · 판정 R-2): 2xx이고 본문을 실을 수 있으며(204 · 205 아님) 미디어 타입이 application/json, 또는 4xx이고
 * 미디어 타입이 application/problem+json. 미디어 타입은 매개 변수를 뗀 값을 대소문자 없이 정확히 비교한다.
 */
function isRelayable(result: CallResult): result is Answered {
  if (!result.ok) return false;
  const { status, mediaType } = result;
  if (status >= 200 && status < 300) return status !== 204 && status !== 205 && mediaType === 'application/json';
  return status >= 400 && status < 500 && mediaType === 'application/problem+json';
}
