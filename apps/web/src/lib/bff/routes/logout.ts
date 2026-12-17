// apps/web/src/lib/bff/routes/logout.ts — POST /api/auth/logout(계약 엔드포인트 표 logout 행 · 판정 순서 :52 · §하류 호출 규약 「폐기 확인」 ·
//   설계 t092 D4-9 · C-19 l).
// 판정 순서: 메서드(POST 밖 → 404 not_found — 설정 · 쿠키보다 먼저 · 쿠키 · 종료 주소 0) → 세션 쿠키 없음(401 · Set-Cookie 0 · 종료 설정이
//   유효하면 x-end-session-url — 이 응답이 맥락의 종료 주소를 직접 싣는다) → CSRF(403 · 상류 0 · Set-Cookie 0) → 본문(원문 바이트 · 고정 문법 ·
//   1,024 B · 읽기 오류 → 400 invalid_request · 상류 0 · Set-Cookie 0) → 닫는 꼴 logout(여기서부터의 응답은 정상 · 방어선 모두 두 쿠키를 지우고
//   종료 주소를 싣는다 — respond가 맥락의 closing에서 싣는다 · 이 파일이 삭제를 따로 싣는 자리 0 · 응답 한 자리 G-3) → 설정 무효(503 · 상류 0) →
//   쿠키 무효(401 · 상류 0) → 폐기 확인(inactive → RFC 7009(쿠키의 refresh · 실패해도 진행) → 모든 기기를 명시했으면 401 · 아니면 204 /
//   판정 아님 → RFC 7009 → 503) → active: 교환 토큰 확보(내부 refresh 실패 → RFC 7009(옛 refresh) → 503 · /sessions/revoke · 교환 0 / 교환 실패 →
//   RFC 7009(회전했으면 새 refresh) → 503) → /sessions/revoke(본문이 정한 범위 그대로) → RFC 7009(회전했으면 새 refresh — /sessions/revoke가
//   실패해도 부른다) → 그 세션의 확인 · 교환 캐시 항목 비움 → 둘 다 2xx면 204 · 아니면 503.
// 기본은 이 기기다 — 모든 기기는 본문의 그 자리에 낱말 true가 있을 때뿐이다(이 기기 요청은 어떤 실패에서도 넓히지 않는다). 내부 refresh가
//   회전시킨 새 쿠키는 싣지 않는다(쿠키를 지우는 응답 — 닫는 꼴 logout).
// 종료 주소 = AUTHENTIK_ISSUER + end-session/ · 질의 정확히 client_id · post_logout_redirect_uri(= 요청 URL의 origin + /) — 설정과 요청 URL만
//   읽는다(요청 헤더 · 클라이언트 입력 · 상류 응답 헤더 0 · C-14).

import { IDENTITY_ADMIN_POD, LOGOUT_BODY, LOGOUT_BODY_MAX_BYTES } from '../constants';
import { csrfMatches } from '../cookies';
import type { BffConfig, EndSessionConfig } from '../env';
import { type RequestScope, problem, respond } from '../respond';
import {
  type SessionCaches,
  type SessionDeps,
  ensureExchange,
  forgetSession,
  hasSessionCookie,
  readSessionCookie,
  revokeRefreshToken,
  verifySession,
} from '../session';
import { call, isSuccess, sessionsRevoke } from '../upstream';

/** 본문이 정한 범위 — 이 기기(기본) · 모든 기기(낱말 true를 명시했을 때만) */
type LogoutRange = 'this_device' | 'all_devices';

export async function logout(
  scope: RequestScope,
  request: Request,
  config: BffConfig | null,
  endSession: EndSessionConfig | null,
  caches: SessionCaches,
  deps: SessionDeps,
): Promise<Response> {
  if (request.method !== 'POST') return problem(scope, 404, 'not_found');
  scope.endSessionUrl = endSession === null ? null : endSessionLocation(endSession, scope.origin);

  if (!hasSessionCookie(request)) return problem(scope, 401, 'session_revoked', { endSession: true });
  if (!csrfMatches(request)) return problem(scope, 403, 'csrf_mismatch');
  const range = await readRange(request);
  if (range === null) return problem(scope, 400, 'invalid_request');
  scope.closing = 'logout';

  if (config === null) return problem(scope, 503, 'upstream_unavailable');
  const read = await readSessionCookie(request, config.key);
  if (read.kind !== 'session') return problem(scope, 401, 'session_revoked');

  const verdict = await verifySession(scope, deps, config, caches, read.session);
  if (verdict.kind !== 'active') {
    await revokeRefreshToken(scope, deps, config, read.session.refresh_token);
    if (verdict.kind === 'unknown') return problem(scope, 503, 'upstream_unavailable');
    return range === 'all_devices' ? problem(scope, 401, 'session_revoked') : respond(scope, { status: 204 });
  }

  const exchange = await ensureExchange(scope, deps, config, caches, verdict.session, IDENTITY_ADMIN_POD, request);
  if (exchange.kind !== 'token') {
    await revokeRefreshToken(scope, deps, config, exchange.refreshToken);
    return problem(scope, 503, 'upstream_unavailable');
  }
  const recorded = await call(
    scope,
    deps,
    'identity-admin',
    sessionsRevoke(config, scope, verdict.session, exchange.token, range === 'all_devices'),
  );
  const revoked = await revokeRefreshToken(scope, deps, config, exchange.refreshToken);
  forgetSession(caches, verdict.session);
  return isSuccess(recorded) && revoked ? respond(scope, { status: 204 }) : problem(scope, 503, 'upstream_unavailable');
}

/**
 * x-end-session-url(계약 :41): 종료 설정의 end-session 주소 + 질의 정확히 client_id · post_logout_redirect_uri(= 요청 URL의 origin + /).
 * 설정과 요청 URL의 origin만 읽는다 — id_token_hint · state · ui_locales는 싣지 않는다.
 */
function endSessionLocation(endSession: EndSessionConfig, origin: string): string {
  const url = new URL(endSession.url);
  url.searchParams.set('client_id', endSession.clientId);
  url.searchParams.set('post_logout_redirect_uri', `${origin}/`);
  return url.href;
}

/**
 * 본문 판정(계약 :41 · 설계 D4-9 · C-19 l): 0바이트(본문 없음 포함)는 이 기기다. 그 밖에는 원문 바이트를 옮긴 글자열이 고정 문법(LOGOUT_BODY)에
 * 맞아야 하고, 범위는 잡힌 낱말로만 정한다(true = 모든 기기 · false · 키 없음 = 이 기기). 상한 초과 · 읽기 오류 · 문법 밖은 null(→ 400).
 */
async function readRange(request: Request): Promise<LogoutRange | null> {
  const text = await readBodyText(request);
  if (text === null) return null;
  if (text === '') return 'this_device';
  const match = LOGOUT_BODY.exec(text);
  if (match === null) return null;
  return match[1] === 'true' ? 'all_devices' : 'this_device';
}

/**
 * 본문 원문 바이트를 스트림 판독기로 읽어 바이트 하나를 같은 값의 코드 단위 하나로 옮긴다(UTF-8 디코더를 쓰지 않는다 — 머리의 BOM을 지운다).
 * 누적이 1,024 B를 넘는 순간 읽기를 끊고 나머지를 취소한 뒤(끝까지 읽지 않는다 · 취소도 응답 전에 끝낸다) null · 읽다 난 오류(스트림 오류 ·
 * 끊김)도 null(방어선으로 보내지 않는다 — F-15).
 */
async function readBodyText(request: Request): Promise<string | null> {
  const stream = request.body;
  if (stream === null) return '';
  try {
    const reader = stream.getReader();
    let text = '';
    for (;;) {
      const { done, value } = await reader.read();
      if (done) return text;
      if (text.length + value.byteLength > LOGOUT_BODY_MAX_BYTES) {
        await reader.cancel();
        return null;
      }
      for (const byte of value) text += String.fromCharCode(byte);
    }
  } catch {
    return null;
  }
}
