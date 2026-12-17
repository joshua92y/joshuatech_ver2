// apps/web/src/lib/bff-adapter.ts — BFF의 유일한 런타임 접점(계약 contracts/bff-api.md · 설계 t092 D5 · .claude/rules/web.md :32).
// Cloudflare 맥락(env) · 전역 fetch · console · 시계는 이 파일에서만 닿는다 — gateway는 주입된 deps 다섯으로만 밖에 닿는다.
// ① env 원천(C-3): 요청마다 동기 getCloudflareContext()의 env에서 일곱 이름의 문자열만 고른다. 맥락이 던지면(next start · vitest) 대체
//   원천은 빈 객체다 — Node 환경 변수는 읽지 않는다(.env* 값이 Node 경로로 BFF에 닿을 길을 구조로 막는다).
// ② 인스턴스(C-5): 모듈 범위 지연 싱글턴 — 맥락에서 읽은 env로 만든 것만 붙든다. 대체 원천으로 만든 것은 붙들지 않는다(뒤에 맥락이 생기면
//   그때 다시 만든다). 생성이 던지면 붙들 것이 없다(다음 요청이 다시 시도한다).
// ③ 상류 통로(C-4): 전역 fetch에 (url, init)으로 넘긴다 — init은 호출마다 새 객체 리터럴(OpenNext가 받은 init을 고친다) · 본문은 문자열
//   (GET · HEAD 밖 — Next가 다시 조립한 Request는 본문을 chunked로 보내 WSGI pod가 빈 본문으로 읽는다) · cache 키는 no-store일 때만.
// ④ 설정 무효 한 줄(C-28): 무효 이름 집합이 이 isolate에서 처음일 때 한 줄(ts · level · event · invalid — 이름만 · 값 0).
// ⑤ 마지막 방어선(C-26): gateway 생성의 예외와 핸들러 거부(gateway 방어선까지 실패한 이중 결함)를 계약 꼴 503 problem으로 답한다 — 자기 완결
//   (gateway를 다시 부르지 않는다) · 오류 객체 · 요청 헤더 · env를 읽지 않는다 · 쿠키 0 · 요청 줄 한 줄(키 아홉).
// 끊긴 요청은 OpenNext의 필수 래퍼(cloudflare-node)가 핸들러 전체를 ctx.waitUntil에 올려 맡는다 — 이 파일은 그 등록을 다시 두지 않는다(C-25 · F-1).

import { getCloudflareContext } from '@opennextjs/cloudflare';
import { type Gateway, type GatewayDeps, type GatewayEnv, createGateway, validateEnv } from './gateway';

/** Gateway의 일곱 키(= 라우트 이름) */
type RouteName = keyof Gateway;

/** getCloudflareContext()에서 읽는 것 — env 하나(ctx · cf는 쓰지 않는다) */
interface Runtime {
  readonly env: Readonly<Record<string, unknown>>;
}

/** gateway가 읽는 env 이름 일곱(정렬 — 빈 원천의 무효 이름 그대로 · 목록을 따로 적지 않는다) */
const ENV_NAMES = validateEnv({});

/** traceparent 표본 추출 비율(계약 :71 — 기본 10%) */
const TRACE_SAMPLE_RATE = 0.1;

/** 맥락에서 읽은 env로 만든 인스턴스(C-5 — 일곱 라우트가 이 모듈을 함께 쓴다 · isolate 캐시가 라우트 사이에 공유된다) */
let instance: Gateway | undefined;

/** 설정 무효 한 줄의 표식 — 무효 이름 집합(정렬한 이름을 쉼표로 이은 키)마다 한 번(C-28 · env 이름에는 쉼표가 없다) */
const reportedInvalid = new Set<string>();

/** 맥락은 요청 범위다 — 요청마다 읽는다(던지면 맥락 없음) */
function runtime(): Runtime | undefined {
  try {
    return getCloudflareContext() as unknown as Runtime;
  } catch {
    return undefined;
  }
}

/** 일곱 이름의 문자열만 고른다(바인딩 객체 · 그 밖 키 · 문자열이 아닌 값은 넘기지 않는다) · 맥락이 없으면 빈 원천 */
function pickEnv(rt: Runtime | undefined): GatewayEnv {
  const env: Record<string, string> = {};
  if (rt === undefined) return env;
  for (const name of ENV_NAMES) {
    const value = rt.env[name];
    if (typeof value === 'string') env[name] = value;
  }
  return env;
}

/** 유일한 상류 통로(C-4) — (url, init) · init은 호출마다 새 객체 · 본문은 문자열 · redirect · signal은 gateway가 만든 Request의 것 */
async function upstreamFetch(req: Request): Promise<Response> {
  const init: RequestInit = { method: req.method, headers: [...req.headers], redirect: req.redirect, signal: req.signal };
  if (req.cache === 'no-store') init.cache = 'no-store';
  if (req.method !== 'GET' && req.method !== 'HEAD') init.body = await req.text();
  return await fetch(req.url, init);
}

/** 주입 의존 다섯(C-7) — 시계 · 난수 · 표본 · 로그 한 줄은 이 파일의 런타임 접점이다 */
const deps: GatewayDeps = {
  fetch: upstreamFetch,
  now: () => Date.now(),
  randomBytes: (n) => crypto.getRandomValues(new Uint8Array(n)),
  sample: () => Math.random() < TRACE_SAMPLE_RATE,
  log: (line) => {
    console.log(line);
  },
};

/** 설정 무효 한 줄(C-28) — 무효 이름 집합이 이 isolate에서 처음일 때만 · 이름만(값 0) */
function reportInvalid(invalid: readonly string[]): void {
  if (invalid.length === 0) return;
  const key = invalid.join(',');
  if (reportedInvalid.has(key)) return;
  reportedInvalid.add(key);
  try {
    console.log(JSON.stringify({ ts: new Date().toISOString(), level: 'error', event: 'bff_config_invalid', invalid }));
  } catch {
    // 로그 실패는 응답을 막지 않는다
  }
}

/** 인스턴스 — 붙든 것이 있으면 그것, 없으면 새로 만든다(맥락이 있을 때만 붙든다) */
function gateway(rt: Runtime | undefined): Gateway {
  if (instance !== undefined) return instance;
  const env = pickEnv(rt);
  const created = createGateway(env, deps);
  reportInvalid(validateEnv(env));
  if (rt !== undefined) instance = created;
  return created;
}

/** 마지막 방어선의 로그 route — gateway의 라우트 템플릿과 같은 글자열(실제 gateway의 같은 라우트 503과 대조하는 시험이 있다) */
const FALLBACK_ROUTE: Readonly<Record<RouteName, string>> = {
  login: '/api/auth/login',
  callback: '/api/auth/callback',
  logout: '/api/auth/logout',
  refresh: '/api/auth/refresh',
  session: '/api/session',
  health: '/api/health',
  proxy: '/api/proxy/[pod]/[...path]',
};

/** 마지막 방어선의 problem type · title — gateway의 upstream_unavailable과 같은 글자열(detail은 선택 키라 싣지 않는다) */
const FALLBACK_PROBLEM_TYPE = 'https://joshuatech.dev/problems/upstream-unavailable';
const FALLBACK_PROBLEM_TITLE = 'Upstream unavailable';

/**
 * 마지막 방어선(C-26) — 503 upstream_unavailable problem · 공통 응답 헤더 셋 + content-type · 쿠키 0 · 요청 줄 한 줄(키 아홉 · error).
 * gateway를 부르지 않고, 오류 객체 · 요청 헤더 · env를 읽지 않는다(요청에서 읽는 것은 URL의 pathname 하나 — 던지면 /).
 */
function failClosed(name: RouteName, request: Request): Response {
  const requestId = crypto.randomUUID();
  let pathname = '/';
  try {
    pathname = new URL(request.url).pathname;
  } catch {
    // instance는 / 로 둔다
  }
  try {
    console.log(
      JSON.stringify({
        ts: new Date().toISOString(),
        level: 'error',
        request_id: requestId,
        route: FALLBACK_ROUTE[name],
        status: 503,
        upstream: null,
        upstream_ms: null,
        exchange_result: null,
        trace_id: crypto.randomUUID().replaceAll('-', ''),
      }),
    );
  } catch {
    // 로그 실패는 응답을 막지 않는다
  }
  const body = { type: FALLBACK_PROBLEM_TYPE, title: FALLBACK_PROBLEM_TITLE, status: 503, instance: pathname, request_id: requestId };
  return new Response(JSON.stringify(body), {
    status: 503,
    headers: [
      ['content-type', 'application/problem+json'],
      ['cache-control', 'no-store'],
      ['x-content-type-options', 'nosniff'],
      ['x-request-id', requestId],
    ],
  });
}

/**
 * 라우트 파일이 쓰는 핸들러 — 요청마다 맥락을 읽어 인스턴스의 그 라우트에 위임한다(Request · Response를 고치지 않는다). gateway 생성의
 * 예외 · 핸들러 거부는 마지막 방어선이 받는다.
 */
export function bffRoute(name: RouteName): (request: Request) => Promise<Response> {
  return async (request) => {
    try {
      return await gateway(runtime())[name](request);
    } catch {
      return failClosed(name, request);
    }
  };
}
