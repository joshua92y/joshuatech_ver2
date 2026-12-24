// apps/web/src/lib/bff/routes/refresh.ts — POST /api/auth/refresh(계약 엔드포인트 표 refresh 행 · 판정 순서 :51 · §하류 호출 규약 「폐기 확인」 ·
//   설계 t092 D4-9).
// 판정 순서: 메서드(POST 밖 → 404 not_found — 설정 · 쿠키보다 먼저) → 설정(무효 → 503 · Set-Cookie 0) → 세션 쿠키(없음 → 401 · Set-Cookie 0 /
//   무효 → 두 쿠키를 지운 401 · 상류 0 — CSRF보다 먼저) → CSRF(유효 꼴 쿠키와 x-csrf-token이 같지 않으면 403 · 상류 0 · Set-Cookie 0) →
//   폐기 확인(inactive → RFC 7009(실패해도 진행) → 그 세션의 교환 항목 비움 → 두 쿠키를 지운 401 / 판정 아님 → 503 · 쿠키 유지 · 재발급 0) →
//   refresh(회전 — 새 두 쿠키를 맥락 rotated에 먼저 두고 그 세션의 교환 항목을 모든 aud에서 지운 뒤 204 / 400 invalid_grant → 두 쿠키를 지운 401 /
//   그 밖 실패 → 503 · Set-Cookie 0).
// 회전 쿠키는 respond가 맥락 rotated에서 싣는다 — 교환 항목 비움에서 예기치 못한 예외가 나도 방어선이 새 두 쿠키를 싣는다(gw-rj-4).
// 교환 0(exchange_result는 늘 null). 상류 응답 헤더는 옮기지 않는다.

import { csrfMatches, deleteSessionCookieLines } from '../cookies';
import type { BffConfig } from '../env';
import { type RequestScope, problem, respond } from '../respond';
import { type SessionCaches, type SessionDeps, forgetExchanges, readSessionCookie, rejectInactive, rotateSession, verifySession } from '../session';

export async function refresh(
  scope: RequestScope,
  request: Request,
  config: BffConfig | null,
  caches: SessionCaches,
  deps: SessionDeps,
): Promise<Response> {
  if (request.method !== 'POST') return problem(scope, 404, 'not_found');
  if (config === null) return problem(scope, 503, 'upstream_unavailable');

  const read = await readSessionCookie(request, config.key);
  if (read.kind === 'none') return problem(scope, 401, 'session_revoked');
  if (read.kind === 'invalid') return problem(scope, 401, 'session_revoked', { setCookies: deleteSessionCookieLines() });
  if (!csrfMatches(request)) return problem(scope, 403, 'csrf_mismatch');

  const verdict = await verifySession(scope, deps, config, caches, read.session);
  if (verdict.kind === 'unknown') return problem(scope, 503, 'upstream_unavailable');
  if (verdict.kind === 'inactive') return rejectInactive(scope, deps, config, caches, read.session);

  const rotation = await rotateSession(scope, deps, config, verdict.session, request);
  if (rotation.kind === 'failed') {
    return rotation.invalidGrant
      ? problem(scope, 401, 'session_revoked', { setCookies: deleteSessionCookieLines() })
      : problem(scope, 503, 'upstream_unavailable');
  }
  forgetExchanges(caches, verdict.session);
  return respond(scope, { status: 204 });
}
