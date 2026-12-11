// apps/web/src/lib/bff/routes/session.ts — GET /api/session(계약 엔드포인트 표 session 행 · 판정 순서 :51 · §하류 호출 규약 「폐기 확인」 ·
//   설계 t092 D4-9).
// 판정 순서: 메서드(GET 밖 → 404 not_found — 설정 · 쿠키보다 먼저) → 설정(무효 → 503 · Set-Cookie 0) → 세션 쿠키(없음 → 401 · Set-Cookie 0 /
//   무효 → 두 쿠키를 지운 401 · 상류 0) → 폐기 확인(inactive — 캐시 적중 포함 → RFC 7009(실패해도 진행) → 그 세션의 교환 항목 비움(조각 ⑤ —
//   설계 D4-8) → 두 쿠키를 지운 401 / 판정 아님 → 503 · Set-Cookie 0 — 쿠키 유지 · fail-closed) → 200 {sub, tenant_id, email, name, exp}.
// 토큰 호출 0(refresh · 교환 0). 본문 키는 정확히 다섯 — email · name은 쿠키 값(없으면 null) · exp = issued_at + 2592000(세션 수명).
// 두 쿠키 삭제는 이 라우트의 응답이 직접 싣는다(이 라우트의 닫는 꼴은 늘 none — 설계 D4-6). 상류 응답 헤더는 옮기지 않는다.

import { SESSION_MAX_AGE } from '../constants';
import { deleteSessionCookieLines } from '../cookies';
import type { BffConfig } from '../env';
import { type RequestScope, jsonResponse, problem } from '../respond';
import { type SessionCaches, readSessionCookie, rejectInactive, verifySession } from '../session';
import type { UpstreamDeps } from '../upstream';

export async function session(
  scope: RequestScope,
  request: Request,
  config: BffConfig | null,
  caches: SessionCaches,
  deps: UpstreamDeps,
): Promise<Response> {
  if (request.method !== 'GET') return problem(scope, 404, 'not_found');
  if (config === null) return problem(scope, 503, 'upstream_unavailable');

  const read = await readSessionCookie(request, config.key);
  if (read.kind === 'none') return problem(scope, 401, 'session_revoked');
  if (read.kind === 'invalid') return problem(scope, 401, 'session_revoked', { setCookies: deleteSessionCookieLines() });

  const verdict = await verifySession(scope, deps, config, caches, read.session);
  if (verdict.kind === 'unknown') return problem(scope, 503, 'upstream_unavailable');
  if (verdict.kind === 'inactive') return rejectInactive(scope, deps, config, caches, read.session);

  const { sub, tenant_id: tenantId, email, name, issued_at: issuedAt } = verdict.session;
  return jsonResponse(scope, 200, { sub, tenant_id: tenantId, email: email ?? null, name: name ?? null, exp: issuedAt + SESSION_MAX_AGE });
}
