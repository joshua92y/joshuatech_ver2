// apps/web/src/lib/bff/routes/health.ts — GET /api/health(계약 엔드포인트 표 health 행 · 판정 순서 :53 · 설계 t092 D4-9 · C-19 q).
// 판정 순서: 메서드(GET 밖 → 404 not_found — 설정보다 먼저) → 설정(무효 → 503 · Set-Cookie 0) → GET <M2M>/health(Access 서비스 토큰 ·
//   3 s · 쿠키는 보지 않는다) → 상류 응답이 상태 200 · 미디어 타입 application/json · 본문 JSON 객체 · status ∈ {ok, degraded}면
//   200 {status, upstream, upstream_ms, checks}, 그 밖(3xx · 4xx · 5xx · 다른 미디어 타입 · 깨진 본문 · status 밖 · 시간 초과 · 통로 예외)은
//   503 upstream_unavailable.
// 본문은 BFF가 만든 꼴뿐이다 — 상류 응답 헤더(set-cookie 포함)와 그 밖 본문 키(version · git_sha 등)는 옮기지 않는다. checks는 이름이 꼴에
//   맞고 status ∈ {ok, fail} · latency_ms가 0 이상의 유한한 수인 항목만 {status, latency_ms}로 옮기고, checks가 객체가 아니면 {}다.
// upstream_ms = 그 /health 호출의 정수 ms(로그 upstream_ms와 같은 값 — 맥락의 upstream 짝에서 읽는다).

import type { BffConfig } from '../env';
import { type RequestScope, jsonResponse, problem } from '../respond';
import { jsonObject } from '../seal';
import { type UpstreamDeps, call, healthCheck } from '../upstream';

/** checks 항목 이름(계약 :44) — 소문자로 시작하는 소문자 · 숫자 · _ 1–32자 */
const CHECK_NAME = /^[a-z][a-z0-9_]{0,31}$/;

/** 옮기는 checks 항목의 꼴 */
interface HealthCheck {
  readonly status: 'ok' | 'fail';
  readonly latency_ms: number;
}

export async function health(scope: RequestScope, request: Request, config: BffConfig | null, deps: UpstreamDeps): Promise<Response> {
  if (request.method !== 'GET') return problem(scope, 404, 'not_found');
  if (config === null) return problem(scope, 503, 'upstream_unavailable');

  const result = await call(scope, deps, 'identity-admin', healthCheck(config, scope));
  const mark = scope.upstream; // call은 끝날 때 늘 종류 · ms를 적는다 — 없으면 판정하지 않는다(fail-closed)
  const body = result.ok && result.status === 200 && result.mediaType === 'application/json' ? jsonObject(result.bytes) : null;
  const status = body?.status;
  if (mark === null || (status !== 'ok' && status !== 'degraded')) return problem(scope, 503, 'upstream_unavailable');

  return jsonResponse(scope, 200, { status, upstream: 'identity-admin', upstream_ms: mark.ms, checks: sanitizeChecks(body?.checks) });
}

/**
 * checks 정화(계약 :44 · C-19 q): 객체가 아니면(없음 · 배열 · 글자열 · null) {} · 항목은 이름이 꼴에 맞고 값이 객체이며 status ∈ {ok, fail} ·
 * latency_ms가 0 이상의 유한한 수일 때만 {status, latency_ms}로 옮긴다(그 밖 키는 버린다 · 꼴 밖 항목만 빠지고 나머지는 남는다).
 */
function sanitizeChecks(value: unknown): Record<string, HealthCheck> {
  const checks: Record<string, HealthCheck> = {};
  if (typeof value !== 'object' || value === null || Array.isArray(value)) return checks;
  for (const [name, item] of Object.entries(value)) {
    if (!CHECK_NAME.test(name) || typeof item !== 'object' || item === null) continue;
    const { status, latency_ms: latency } = item as Record<string, unknown>;
    if ((status === 'ok' || status === 'fail') && typeof latency === 'number' && Number.isFinite(latency) && latency >= 0) {
      checks[name] = { status, latency_ms: latency };
    }
  }
  return checks;
}
