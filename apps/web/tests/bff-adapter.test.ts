// apps/web/tests/bff-adapter.test.ts — T092 BFF 어댑터(src/lib/bff-adapter.ts) 시험(시험 먼저 · vitest · 조각 ⑦).
//
// 정본: specs/003-platform-foundation/design/t092-design.md — D5(어댑터 초안) · C-3(env 원천 = 맥락 · 던지면 {}) · C-4(fetch 꼴 —
//   (url, init) + 문자열 본문 · init은 호출마다 새 객체) · C-5(인스턴스 = 모듈 범위 지연 싱글턴) · C-7(deps) · C-26(마지막 방어선) ·
//   C-28(설정 무효 한 줄 — 무효 이름 집합마다 처음 한 번) · D9 「ad — tests/bff-adapter.test.ts」. 계약 contracts/bff-api.md :16 · :74 · :123 ·
//   :128 · .claude/rules/web.md :32 · :43.
// 어댑터는 전역 fetch · console.log를 일부러 지나므로 파일 수준 불변식(installFileInvariants)을 걸지 않는다 — 사례마다 자기 대역을 두고 끝에
//   되돌린다: 전역 fetch의 기본 대역은 「불리면 던짐」이고(대역이 없는 사례에서 실제 네트워크로 나가는 길 0), 상류가 필요한 사례만 승인 가짜
//   상류(fu createUpstream)로 잇는 다리 대역을 둔다 — 다리는 (url, init)을 받아 new Request(url, init)으로 넘긴다(어댑터가 실제로 부르는 꼴
//   그대로를 가짜 상류가 기록한다). console 다섯 메서드는 엿보며 조용히 하고, log 밖 넷은 사례마다 0이어야 한다(끝에 본다).
// @opennextjs/cloudflare는 vi.mock으로 바꾼다(getCloudflareContext = 사례마다 「던짐」 또는 「모킹한 맥락」). 모듈 상태(싱글턴 · 무효 줄 표식)는
//   사례마다 vi.resetModules()로 비운다. ./gateway를 엿보거나 바꾸는 사례는 그 사례 안에서만 vi.doMock을 걸고 끝나면 푼다 — 대역은
//   createGateway만 바꾸고 validateEnv는 실제 것을 둔다(어댑터가 모듈 머리에서 일곱 이름을 얻는 길 그대로).
// 사례 번호: 열째(dev 초기화)는 판정 R-4로 비어 있고(T081 「web 설정 묶음」이 다시 쓴다), 열한째(waitUntil 등록)는 F-1로 지웠다(다시 쓰지 않는다).
// 빨강(조각 ⑦ 첫 실행): src/lib/bff-adapter.ts 부재 → 존재 단언 실패(적재는 존재 단언 뒤에만 한다 — 모듈 부재).
// ⑩+ 생존 변이 사례(컨트롤러 판정 M-1 · M-2): ad-14 — 꼴이 틀린 env 값(값이 실린 무효 이름)도 무효 줄에는 이름만(묶음 MC 제안) · ad-15 —
//   맥락 env가 객체가 아니면 마지막 방어선이 받고 그 맥락으로 인스턴스를 붙들지 않는다(묶음 MD 제안의 「ad-14」 — 번호 충돌로 15). 둘 다 지금
//   구현에서 처음부터 초록이다(지금 동작을 고정한다) · 올바른 이유의 빨강은 변이 사본에서 본다.
// 사례 이름 규칙(설계 D9 · 판정 R-11): 「<id> + 공백」으로 시작 · it.each 행은 「<id> [<행 이름>] …」(라우트 이름) · id 뒤에 다른 사례 id를
//   적지 않는다. describe 이름에는 사례 id 꼴을 쓰지 않는다.
// 가짜 비밀은 실행 중 생성 · 단언은 값을 출력하지 않는다(바늘 단언은 불리언 꼴).

import { existsSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

import { afterEach, beforeEach, describe, expect, it, type MockInstance, vi } from "vitest";

import { CSRF_COOKIE, SESSION_COOKIE, cookieHeader } from "../src/lib/__tests__/cookies";
import {
  HANG,
  M2M,
  SITE,
  TOKEN_TYPE_ACCESS,
  TOKEN_URL,
  type Upstream,
  createUpstream,
  json,
} from "../src/lib/__tests__/fake-upstream";
import { C8_HEADER_NAMES, upstreamViolations } from "../src/lib/__tests__/invariants";
import { fake, hasNeedle, randomBytes, randomHex } from "../src/lib/__tests__/needles";
import { seal } from "../src/lib/__tests__/oracle-jwe";
import type { Gateway, GatewayDeps, GatewayEnv, Handler } from "../src/lib/gateway";
import {
  ENV_NAMES,
  type Env,
  ISO_TS,
  LOG_KEYS,
  PROBLEM_BASE,
  PROXY_ME,
  ROUTES,
  ROUTE_TEMPLATE,
  type Session,
  T0,
  UUID_V4,
  baseEnv,
  claims,
  cookieOf,
  drain,
} from "./helpers/gateway-harness";

// ── 런타임 대역 ─────────────────────────────────────────────────────────────────────────────────────────────

/** getCloudflareContext 대역 — 사례마다 「던짐」(맥락 없음) 또는 「모킹한 맥락」을 정한다 */
const context = vi.hoisted(() => ({ get: vi.fn<() => unknown>() }));

vi.mock("@opennextjs/cloudflare", () => ({ getCloudflareContext: context.get }));

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL("..", import.meta.url));
const ADAPTER_FILE = "src/lib/bff-adapter.ts";

type AdapterModule = typeof import("../src/lib/bff-adapter");
type GatewayModule = typeof import("../src/lib/gateway");
type RouteKey = keyof Gateway;

/** 응답 헤더 이름(정렬) — B + content-type(마지막 방어선 problem · 쿠키 0) */
const FAIL_CLOSED_HEADERS = ["cache-control", "content-type", "x-content-type-options", "x-request-id"];
/** 마지막 방어선 problem 본문 키(정렬 — detail은 계약 :124의 선택 키라 싣지 않는다) */
const FAIL_CLOSED_BODY_KEYS = ["instance", "request_id", "status", "title", "type"];
/** 설정 무효 한 줄의 키(정렬 — 계약 :129) */
const INVALID_LINE_KEYS = ["event", "invalid", "level", "ts"];
/** 0이 아닌 소문자 16진 32자(trace_id) */
const HEX32 = /^[0-9a-f]{32}$/;

/** console 다섯 메서드(log 밖 넷은 사례마다 0이어야 한다) */
const CONSOLE_METHODS = ["log", "info", "warn", "error", "debug"] as const;

interface FetchCall {
  input: unknown;
  init: RequestInit | undefined;
}

let fetchCalls: FetchCall[] = [];
let consoleSpies: Record<(typeof CONSOLE_METHODS)[number], MockInstance> | null = null;

/** 맥락 없음 — 실제 getCloudflareContext()처럼 던진다 */
function contextThrows(): void {
  context.get.mockImplementation(() => {
    throw new Error("no Cloudflare context in this case");
  });
}

/** 모킹한 맥락 — env만 쓴다(ctx · cf는 어댑터가 읽지 않는다) */
function contextWith(env: Record<string, unknown>): void {
  context.get.mockImplementation(() => ({ env, ctx: {}, cf: undefined }));
}

/**
 * 전역 fetch 대역 — 부를 때마다 (input, init)을 기록한다. bridge가 없으면 던진다(대역이 없는 사례의 전역 fetch 0). bridge가 있으면
 * (mutate로 init을 고친 뒤) new Request(input, init)으로 가짜 상류에 넘긴다.
 */
function stubFetch(bridge?: Upstream, mutate?: (init: RequestInit) => void): void {
  fetchCalls = [];
  vi.stubGlobal(
    "fetch",
    vi.fn(async (input: unknown, init?: RequestInit): Promise<Response> => {
      fetchCalls.push({ input, init });
      if (bridge === undefined) throw new Error("global fetch called without an upstream in this case");
      if (init !== undefined && mutate !== undefined) mutate(init);
      return await bridge.fetch(new Request(input as string, init));
    }),
  );
}

function logSpy(): MockInstance {
  if (consoleSpies === null) throw new Error("console spies are installed in beforeEach");
  return consoleSpies.log;
}

/** 지금까지 console.log에 넘어간 첫 인자들 */
function logLines(): string[] {
  return logSpy().mock.calls.map((args) => String(args[0]));
}

beforeEach(() => {
  vi.resetModules();
  context.get.mockReset();
  contextThrows();
  stubFetch();
  consoleSpies = {
    log: vi.spyOn(console, "log").mockImplementation(() => undefined),
    info: vi.spyOn(console, "info").mockImplementation(() => undefined),
    warn: vi.spyOn(console, "warn").mockImplementation(() => undefined),
    error: vi.spyOn(console, "error").mockImplementation(() => undefined),
    debug: vi.spyOn(console, "debug").mockImplementation(() => undefined),
  };
});

afterEach(() => {
  const others = consoleSpies === null ? [] : (["info", "warn", "error", "debug"] as const).filter((m) => (consoleSpies?.[m].mock.calls.length ?? 0) > 0);
  const oneArgument = consoleSpies === null ? true : consoleSpies.log.mock.calls.every((args) => args.length === 1);
  if (consoleSpies !== null) for (const spy of Object.values(consoleSpies)) spy.mockRestore();
  consoleSpies = null;
  vi.useRealTimers();
  vi.unstubAllGlobals();
  vi.unstubAllEnvs();
  vi.doUnmock("../src/lib/gateway");
  vi.resetModules();
  expect(others, "console.log 밖의 console 메서드 0(어댑터는 console.log 한 줄씩만 쓴다)").toEqual([]);
  expect(oneArgument, "console.log 호출마다 인자 하나(한 줄 JSON)").toBe(true);
});

// ── 도우미 ─────────────────────────────────────────────────────────────────────────────────────────────────

/** 존재 단언 뒤에만 적재한다(빨강의 이유 = 존재 단언 실패) */
async function loadAdapter(): Promise<AdapterModule> {
  expect(existsSync(join(WEB, ADAPTER_FILE)), `apps/web/${ADAPTER_FILE} 실재`).toBe(true);
  return await import("../src/lib/bff-adapter");
}

/** 어댑터 핸들러 호출 — 거부면 그 사례 실패(값 0 · 오류 이름만) */
async function call(adapter: AdapterModule, route: RouteKey, request: Request): Promise<Response> {
  let response: unknown;
  try {
    response = await adapter.bffRoute(route)(request);
  } catch (err) {
    throw new Error(`bffRoute(${route}) rejected (${(err as Error)?.name ?? typeof err}) — the adapter answers every request`);
  }
  if (!(response instanceof Response)) throw new Error(`bffRoute(${route}) did not resolve to a Response`);
  return response;
}

function req(path: string, init: RequestInit = {}): Request {
  return new Request(`${SITE}${path}`, init);
}

/** 그 env의 키로 봉인한 세션(값은 실행 중 생성) */
async function mint(env: Env): Promise<Session> {
  const c = claims();
  return { claims: c, value: await seal(env.SESSION_ENCRYPTION_KEY as string, "jt-session", c), csrf: randomHex(16) };
}

/** 가짜 상류의 표준 처리기 — 확인 active · refresh(회전) · 교환 · pod · /health 200 */
function serve(up: Upstream): void {
  up.on("check", json(200, { active: true }));
  up.on("token-refresh", () =>
    json(200, { access_token: fake("at"), refresh_token: fake("rt-rotated"), token_type: "Bearer", expires_in: 300 }),
  );
  up.on("token-exchange", () =>
    json(200, { access_token: fake("xt"), issued_token_type: TOKEN_TYPE_ACCESS, token_type: "Bearer", expires_in: 300 }),
  );
  up.on("pod", (rec) => json(200, { pod: "identity-admin", path: rec.pathname }));
  up.on("health", json(200, { status: "ok", checks: { db: { status: "ok", latency_ms: 3 } } }));
}

interface Created {
  env: GatewayEnv;
  deps: GatewayDeps;
}

interface GatewaySpy {
  created: Created[];
  responses: Array<{ route: RouteKey; response: Response }>;
}

/**
 * ./gateway 엿보기(그 사례 안에서만) — createGateway는 실제 것을 부르되 받은 env · deps를 기록하고, 핸들러가 돌려준 Response를 기록한다
 * (그대로 넘긴다). validateEnv 등 나머지 export는 실제 것이다.
 */
function spyGateway(): GatewaySpy {
  const spy: GatewaySpy = { created: [], responses: [] };
  vi.doMock("../src/lib/gateway", async (importOriginal) => {
    const actual = await importOriginal<GatewayModule>();
    return {
      ...actual,
      createGateway(env: GatewayEnv, deps: GatewayDeps): Gateway {
        spy.created.push({ env, deps });
        const real = actual.createGateway(env, deps);
        const wrap =
          (route: RouteKey): Handler =>
          async (request) => {
            const response = await real[route](request);
            spy.responses.push({ route, response });
            return response;
          };
        return {
          login: wrap("login"),
          callback: wrap("callback"),
          logout: wrap("logout"),
          refresh: wrap("refresh"),
          session: wrap("session"),
          health: wrap("health"),
          proxy: wrap("proxy"),
        };
      },
    };
  });
  return spy;
}

/** 새 console.log 줄을 요청 줄(키 아홉) · 설정 무효 줄(키 넷) · 그 밖으로 가른다 */
function classify(lines: string[]): { request: Array<Record<string, unknown>>; invalid: Array<Record<string, unknown>>; other: number } {
  const out = { request: [] as Array<Record<string, unknown>>, invalid: [] as Array<Record<string, unknown>>, other: 0 };
  for (const line of lines) {
    let parsed: Record<string, unknown>;
    try {
      parsed = JSON.parse(line) as Record<string, unknown>;
    } catch {
      out.other += 1;
      continue;
    }
    const keys = Object.keys(parsed).sort();
    if (keys.join(",") === LOG_KEYS.join(",")) out.request.push(parsed);
    else if (keys.join(",") === INVALID_LINE_KEYS.join(",")) out.invalid.push(parsed);
    else out.other += 1;
  }
  return out;
}

/** 라우트마다 상류 0의 404 not_found 요청 — 계약 밖 메서드(proxy 행은 맵 밖 pod) */
function outsideMethodRequest(route: RouteKey): Request {
  switch (route) {
    case "login":
      return req("/api/auth/login", { method: "POST" });
    case "callback":
      return req("/api/auth/callback", { method: "POST" });
    case "logout":
      return req("/api/auth/logout", { method: "GET" });
    case "refresh":
      return req("/api/auth/refresh", { method: "GET" });
    case "session":
      return req("/api/session", { method: "POST" });
    case "health":
      return req("/api/health", { method: "POST" });
    case "proxy":
      return req("/api/proxy/not-a-pod/x", { method: "GET" });
  }
}

// ── 마지막 방어선(C-26) 도우미 ──────────────────────────────────────────────────────────────────────────────

/** 라우트마다 계약 메서드 · 경로(마지막 방어선 사례의 요청 — 질의 · 적대 헤더를 더한다) */
const ROUTE_REQUEST: Readonly<Record<RouteKey, { method: string; path: string }>> = {
  login: { method: "GET", path: "/api/auth/login" },
  callback: { method: "GET", path: "/api/auth/callback" },
  logout: { method: "POST", path: "/api/auth/logout" },
  refresh: { method: "POST", path: "/api/auth/refresh" },
  session: { method: "GET", path: "/api/session" },
  health: { method: "GET", path: "/api/health" },
  proxy: { method: "GET", path: PROXY_ME },
};

/** 실제 gateway(설정 {})가 같은 라우트의 설정 무효 503에서 내는 리터럴 — logout은 세션 · CSRF · 유효 본문(없음)을 실어 ④의 503 */
function referenceRequest(route: RouteKey): Request {
  if (route === "logout") {
    const csrf = randomHex(16);
    return req("/api/auth/logout", {
      method: "POST",
      headers: { cookie: cookieHeader([[SESSION_COOKIE, fake("session")], [CSRF_COOKIE, csrf]]), "x-csrf-token": csrf },
    });
  }
  if (route === "callback") return req("/api/auth/callback?code=c&state=s");
  const { method, path } = ROUTE_REQUEST[route];
  return req(path, { method });
}

interface Reference {
  type: string;
  title: string;
  route: string;
}

async function referenceFailure(route: RouteKey): Promise<Reference> {
  const actual = await vi.importActual<GatewayModule>("../src/lib/gateway");
  const lines: string[] = [];
  const gw = actual.createGateway(
    {},
    {
      fetch: async () => {
        throw new Error("the reference gateway must not call upstream");
      },
      now: () => T0,
      randomBytes: (n: number) => randomBytes(n),
      sample: () => false,
      log: (line: string) => {
        lines.push(line);
      },
    },
  );
  const res = await gw[route](referenceRequest(route));
  expect(res.status, `참조: 실제 gateway ${route} 설정 무효 503`).toBe(503);
  const body = (await res.json()) as Record<string, unknown>;
  expect(body.type, "참조: upstream_unavailable problem").toBe(`${PROBLEM_BASE}upstream-unavailable`);
  expect(lines.length, "참조: 로그 한 줄").toBe(1);
  const log = JSON.parse(lines[0]) as Record<string, unknown>;
  return { type: String(body.type), title: String(body.title), route: String(log.route) };
}

/** 마지막 방어선 요청 — 계약 메서드 · 질의 바늘 · 적대 요청 헤더 바늘(쿠키 · Bearer · 클라이언트 x-request-id) */
function hostileRequest(route: RouteKey, needles: Record<string, string>): Request {
  const { method, path } = ROUTE_REQUEST[route];
  return req(`${path}?probe=${needles.query}`, {
    method,
    headers: {
      cookie: cookieHeader([[SESSION_COOKIE, needles.cookie]]),
      authorization: `Bearer ${needles.authorization}`,
      "x-request-id": needles.requestId,
    },
  });
}

/** 마지막 방어선 응답 · 로그 한 줄의 꼴(C-26 · 계약 :74 · :124 · :129) + 리터럴 대조 + 바늘 0 */
async function expectFailClosed(id: string, res: Response, lines: string[], path: string, needles: Record<string, string>, reference: Reference): Promise<void> {
  expect(res.status, `${id} 503`).toBe(503);
  expect([...res.headers.keys()].sort(), `${id} 응답 헤더 이름 = B + content-type(쿠키 0)`).toEqual(FAIL_CLOSED_HEADERS);
  expect(res.headers.get("content-type"), `${id} content-type`).toBe("application/problem+json");
  expect(res.headers.get("cache-control"), `${id} cache-control`).toBe("no-store");
  expect(res.headers.get("x-content-type-options"), `${id} nosniff`).toBe("nosniff");
  expect(res.headers.getSetCookie().length, `${id} Set-Cookie 0`).toBe(0);
  const requestId = res.headers.get("x-request-id") ?? "";
  expect(UUID_V4.test(requestId), `${id} x-request-id = UUID`).toBe(true);

  const text = await res.text();
  const body = JSON.parse(text) as Record<string, unknown>;
  expect(Object.keys(body).sort(), `${id} problem 본문 키 정확(detail 0)`).toEqual(FAIL_CLOSED_BODY_KEYS);
  expect(body.status, `${id} problem status`).toBe(503);
  expect(body.instance, `${id} instance = 요청 pathname(질의 0)`).toBe(path);
  expect(body.request_id === requestId, `${id} request_id = x-request-id`).toBe(true);
  expect(body.type, `${id} type = 실제 gateway 리터럴`).toBe(reference.type);
  expect(body.title, `${id} title = 실제 gateway 리터럴`).toBe(reference.title);

  expect(lines.length, `${id} console.log 정확히 한 줄`).toBe(1);
  const log = JSON.parse(lines[0]) as Record<string, unknown>;
  expect(Object.keys(log).sort(), `${id} 로그 키 아홉 정확`).toEqual(LOG_KEYS);
  expect(log.level, `${id} level`).toBe("error");
  expect(log.status, `${id} 로그 status`).toBe(503);
  expect(log.upstream, `${id} upstream`).toBeNull();
  expect(log.upstream_ms, `${id} upstream_ms`).toBeNull();
  expect(log.exchange_result, `${id} exchange_result`).toBeNull();
  expect(log.request_id === requestId, `${id} 로그 request_id = x-request-id`).toBe(true);
  expect(ISO_TS.test(String(log.ts)), `${id} ts ISO`).toBe(true);
  expect(HEX32.test(String(log.trace_id)) && log.trace_id !== "0".repeat(32), `${id} trace_id 32 hex · 0 아님`).toBe(true);
  expect(log.route, `${id} 로그 route = 실제 gateway 리터럴`).toBe(reference.route);

  const headerText = [...res.headers].map(([k, v]) => `${k}: ${v}`).join("\n");
  const logText = lines.join("\n");
  for (const [label, value] of Object.entries(needles)) {
    expect(hasNeedle(text, value), `${id} 본문에 ${label} 0`).toBe(false);
    expect(hasNeedle(headerText, value), `${id} 헤더에 ${label} 0`).toBe(false);
    expect(hasNeedle(logText, value), `${id} 로그에 ${label} 0`).toBe(false);
  }
}

/** 마지막 방어선 사례의 바늘 — 오류 문구 · 클라이언트 질의 · 쿠키 · Bearer · x-request-id · 맥락 env의 비밀 넷(모두 실행 중 생성) */
function failNeedles(errorText: string, env: Env): Record<string, string> {
  return {
    "error text": errorText,
    query: fake("client-query"),
    cookie: fake("client-cookie"),
    authorization: fake("client-bearer"),
    requestId: fake("client-request-id"),
    "env SESSION_ENCRYPTION_KEY": env.SESSION_ENCRYPTION_KEY as string,
    "env WEB_BFF_CLIENT_SECRET": env.WEB_BFF_CLIENT_SECRET as string,
    "env CF_ACCESS_CLIENT_ID": env.CF_ACCESS_CLIENT_ID as string,
    "env CF_ACCESS_CLIENT_SECRET": env.CF_ACCESS_CLIENT_SECRET as string,
  };
}

// ── 사례 ───────────────────────────────────────────────────────────────────────────────────────────────────

describe("BFF 어댑터 — env 원천 · fetch 꼴 · 인스턴스 · deps · 설정 무효 한 줄(설계 D5 · C-3 · C-4 · C-5 · C-7 · C-28)", () => {
  it("ad-1 env 고르기 — 맥락 env의 일곱 이름 + 다른 키 + 문자열이 아닌 값(바인딩 객체 · 수) → gateway에 닿는 것은 일곱 이름의 문자열뿐 · 유효 설정으로 동작(login 302 · 전역 fetch 0) / 일곱 이름 가운데 하나가 문자열이 아니면(수) 그 이름은 넘기지 않는다(글자로 바꾸지 않는다 — 설정 무효 503)", async () => {
    const spy = spyGateway();
    const env = baseEnv();
    contextWith({
      ...env,
      ASSETS: { fetch: () => undefined },
      IMAGES: {},
      NEXTJS_ENV: "production",
      CF_WORKER_NAME: fake("worker"),
      EXTRA_NUMBER: 42,
    });
    const adapter = await loadAdapter();
    const login = await call(adapter, "login", req("/api/auth/login"));
    expect(login.status, "유효 설정으로 동작 — login 302").toBe(302);
    expect(spy.created.length, "gateway 생성 1").toBe(1);
    const seen = spy.created[0].env;
    expect(Object.keys(seen).sort(), "gateway에 닿는 env 이름 = 정확히 일곱").toEqual(ENV_NAMES);
    for (const name of ENV_NAMES) {
      expect(typeof seen[name] === "string" && seen[name] === env[name], `${name}: 맥락의 문자열 그대로`).toBe(true);
    }
    expect(fetchCalls.length, "login — 전역 fetch 0").toBe(0);

    vi.resetModules();
    const numeric = Number.parseInt(randomHex(2), 16) + 1;
    contextWith({ ...env, WEB_BFF_CLIENT_ID: numeric });
    const again = await loadAdapter();
    const before = spy.created.length;
    const invalid = await call(again, "login", req("/api/auth/login"));
    expect(invalid.status, "수 값은 넘기지 않는다 — 설정 무효 503").toBe(503);
    expect(spy.created.length, "새 모듈 상태에서 생성 1").toBe(before + 1);
    const seenAgain = spy.created[before].env;
    expect(Object.keys(seenAgain).sort(), "문자열이 아닌 WEB_BFF_CLIENT_ID는 빠진다").toEqual(ENV_NAMES.filter((name) => name !== "WEB_BFF_CLIENT_ID"));
    expect(fetchCalls.length, "전역 fetch 0").toBe(0);
  });

  it("ad-2 대체 원천 = {} — 맥락이 던지면 process.env에 일곱 이름(유효 값)을 심어 두어도 읽지 않는다 → gateway env {} · session 503 · 맵 밖 프록시 404", async () => {
    const spy = spyGateway();
    const env = baseEnv();
    for (const name of ENV_NAMES) vi.stubEnv(name, env[name] as string);
    expect(process.env.SESSION_ENCRYPTION_KEY === env.SESSION_ENCRYPTION_KEY, "공허 방지: 심은 값이 Node 환경 변수에 있다").toBe(true);
    contextThrows();
    const adapter = await loadAdapter();

    const session = await call(adapter, "session", req("/api/session"));
    expect(session.status, "session 503(설정 무효 — 401이면 환경 변수를 읽은 것)").toBe(503);
    expect(((await session.json()) as Record<string, unknown>).type).toBe(`${PROBLEM_BASE}upstream-unavailable`);
    const proxy = await call(adapter, "proxy", req("/api/proxy/not-a-pod/x"));
    expect(proxy.status, "맵 밖 프록시 404").toBe(404);
    expect(((await proxy.json()) as Record<string, unknown>).type).toBe(`${PROBLEM_BASE}not-found`);

    expect(spy.created.length, "생성 ≥ 1(공허 방지)").toBeGreaterThanOrEqual(1);
    for (const created of spy.created) expect(Object.keys(created.env), "gateway env = {}").toEqual([]);
    expect(fetchCalls.length, "전역 fetch 0").toBe(0);
  });

  it("ad-3 fetch 꼴(C-4) — 전역 fetch(url 문자열, init) · POST init.body = 원문 문자열(form) · GET body 키 0 · method · 헤더 쌍 · redirect manual · signal 전달(3 s abort가 전해진다) · cache 키는 no-store일 때만", async () => {
    const env = baseEnv();
    contextWith(env);
    const up = createUpstream();
    serve(up);
    stubFetch(up);
    const adapter = await loadAdapter();
    const s = await mint(env);

    const refresh = await call(adapter, "refresh", req("/api/auth/refresh", { method: "POST", headers: { cookie: cookieOf(s), "x-csrf-token": s.csrf } }));
    expect(refresh.status, "refresh 204").toBe(204);
    expect(up.kinds(), "상류 = 확인(GET) · refresh(POST)").toEqual(["check", "token-refresh"]);
    expect(fetchCalls.length, "전역 fetch 2회").toBe(2);
    for (const [i, c] of fetchCalls.entries()) {
      expect(typeof c.input === "string", `#${i + 1} 첫 인자 = 문자열 URL(Request 아님)`).toBe(true);
      expect(c.init !== undefined && Object.getPrototypeOf(c.init) === Object.prototype, `#${i + 1} init = 객체 리터럴`).toBe(true);
      const init = c.init as RequestInit;
      expect(init.redirect, `#${i + 1} redirect`).toBe("manual");
      expect(init.signal instanceof AbortSignal, `#${i + 1} signal 전달`).toBe(true);
      const pairs = init.headers;
      expect(
        Array.isArray(pairs) && pairs.every((p) => Array.isArray(p) && p.length === 2 && typeof p[0] === "string" && typeof p[1] === "string"),
        `#${i + 1} 헤더 = 쌍 배열`,
      ).toBe(true);
    }
    const [check, token] = fetchCalls.map((c) => c.init as RequestInit);
    const checkUrl = new URL(fetchCalls[0].input as string);
    expect(`${checkUrl.origin}${checkUrl.pathname}`, "확인 URL").toBe(`${M2M}/session/check`);
    expect(check.method, "확인 method").toBe("GET");
    expect("body" in check, "GET — body 키 0").toBe(false);
    expect("cache" in check && check.cache === "no-store", "확인 — cache no-store").toBe(true);
    expect((check.headers as Array<[string, string]>).map(([n]) => n).sort(), "확인 헤더 이름(C8)").toEqual([...C8_HEADER_NAMES.check]);

    expect(fetchCalls[1].input, "refresh URL").toBe(TOKEN_URL);
    expect(token.method, "refresh method").toBe("POST");
    expect(typeof token.body === "string", "POST — init.body는 문자열").toBe(true);
    const form = new URLSearchParams(token.body as string);
    expect([...form.keys()].sort(), "form 키 넷").toEqual(["client_id", "client_secret", "grant_type", "refresh_token"]);
    expect(form.get("grant_type"), "grant_type").toBe("refresh_token");
    expect(form.get("refresh_token") === s.claims.refresh_token, "refresh_token = 쿠키의 값(원문 그대로)").toBe(true);
    expect(form.get("client_id") === env.WEB_BFF_CLIENT_ID, "client_id").toBe(true);
    expect(form.get("client_secret") === env.WEB_BFF_CLIENT_SECRET, "client_secret").toBe(true);
    expect("cache" in token, "no-store가 아닌 호출 — cache 키 0").toBe(false);
    expect((token.headers as Array<[string, string]>).map(([n]) => n).sort(), "refresh 헤더 이름(C8)").toEqual([...C8_HEADER_NAMES["token-refresh"]]);
    expect(upstreamViolations(up), "가짜 상류가 받은 꼴(redirect manual · origin · 확인 no-store · C8 이름)").toEqual([]);

    // signal 전달 — 매달린 확인 호출이 3 s에 끊긴다(gateway의 abort가 init.signal로 전해진다)
    const hung = createUpstream();
    hung.on("check", HANG);
    stubFetch(hung);
    const s2 = await mint(env);
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    let settled = false;
    const pending = call(adapter, "session", req("/api/session", { headers: { cookie: cookieOf(s2) } }));
    pending.then(
      () => {
        settled = true;
      },
      () => {
        settled = true;
      },
    );
    await hung.waitFor("check");
    const hungInit = fetchCalls[0].init as RequestInit;
    expect(hungInit.signal?.aborted, "abort 전").toBe(false);
    await vi.advanceTimersByTimeAsync(2999);
    await drain();
    expect(settled, "2999 ms 미결").toBe(false);
    await vi.advanceTimersByTimeAsync(1);
    for (let i = 0; i < 500 && !settled; i += 1) await new Promise<void>((resolve) => setImmediate(resolve));
    expect(settled, "3000 ms에 응답").toBe(true);
    expect(hungInit.signal?.aborted, "3 s abort가 전역 fetch의 init.signal로 전해졌다").toBe(true);
    const timedOut = await pending;
    expect(timedOut.status, "시간 초과 503").toBe(503);
    vi.useRealTimers();
  });

  it("ad-4 init은 호출마다 새 객체 — 프록시 두 요청의 상류 호출 다섯(check · refresh · 교환 · pod · 캐시 적중 뒤 pod) · init이 모두 다른 객체 · 동결 0 · init을 고치는 전역 fetch(delete init.cache — OpenNext 꼴)에서도 던지지 않는다(200)", async () => {
    const env = baseEnv();
    contextWith(env);
    const up = createUpstream();
    serve(up);
    let deletedCache = 0;
    stubFetch(up, (init) => {
      if ("cache" in init) deletedCache += 1;
      delete init.cache;
    });
    const adapter = await loadAdapter();
    const s = await mint(env);

    const first = await call(adapter, "proxy", req(PROXY_ME, { headers: { cookie: cookieOf(s) } }));
    expect(first.status, "프록시 200(init을 고쳐도 던지지 않는다)").toBe(200);
    const second = await call(adapter, "proxy", req(PROXY_ME, { headers: { cookie: cookieOf(s) } }));
    expect(second.status, "두 번째 프록시 200(교환 캐시 적중)").toBe(200);
    expect(up.kinds(), "상류 호출 다섯").toEqual(["check", "token-refresh", "token-exchange", "pod", "pod"]);

    const inits = fetchCalls.map((c) => c.init);
    expect(inits.length, "전역 fetch 다섯").toBe(5);
    expect(new Set(inits).size, "init이 호출마다 다른 객체").toBe(5);
    for (const [i, init] of inits.entries()) {
      expect(init !== undefined && !Object.isFrozen(init), `#${i + 1} init 동결 0`).toBe(true);
    }
    expect(deletedCache, "공허 방지: 고치는 fetch가 폐기 확인의 cache 키를 지웠다").toBe(1);
  });

  it("ad-5 싱글턴(C-5) — 유효 맥락에서 일곱 키를 두 번씩(bffRoute도 매번 새로) 불러도 gateway 생성 1회 · 확인 캐시가 라우트 사이에 공유된다(session 뒤 같은 세션의 proxy는 확인 호출 0)", async () => {
    const spy = spyGateway();
    const env = baseEnv();
    contextWith(env);
    const up = createUpstream();
    serve(up);
    stubFetch(up);
    const adapter = await loadAdapter();

    for (const round of [1, 2]) {
      for (const route of ROUTES) {
        const res = await call(adapter, route, outsideMethodRequest(route));
        expect(res.status, `${route} 상류 0의 404(${round}회째)`).toBe(404);
      }
    }
    expect(up.calls.length, "열네 요청 — 상류 0").toBe(0);
    expect(spy.created.length, "열네 요청 뒤 gateway 생성 1").toBe(1);

    const s = await mint(env);
    const session = await call(adapter, "session", req("/api/session", { headers: { cookie: cookieOf(s) } }));
    expect(session.status, "session 200").toBe(200);
    expect(up.kinds(), "session — 확인 1").toEqual(["check"]);
    const proxy = await call(adapter, "proxy", req(PROXY_ME, { headers: { cookie: cookieOf(s) } }));
    expect(proxy.status, "proxy 200").toBe(200);
    expect(up.kinds(), "proxy — 확인 캐시 적중(라우트 사이 공유) · refresh · 교환 · pod").toEqual(["check", "token-refresh", "token-exchange", "pod"]);
    expect(spy.created.length, "끝까지 생성 1").toBe(1);
  });

  it("ad-6 대체 원천 비보관 — 던짐 → 던짐 → 유효 → 유효 네 요청: 생성 누계 1 · 2 · 3 · 3(대체 원천으로 만든 것은 붙들지 않고 유효 맥락으로 만든 것은 붙든다) · 상태 503 · 503 · 401 · 401", async () => {
    const spy = spyGateway();
    const env = baseEnv();
    const adapter = await loadAdapter();
    const statuses: number[] = [];
    const counts: number[] = [];
    const send = async (): Promise<void> => {
      const res = await call(adapter, "session", req("/api/session"));
      statuses.push(res.status);
      counts.push(spy.created.length);
    };
    contextThrows();
    await send();
    await send();
    contextWith(env);
    await send();
    await send();
    expect(statuses, "상태 — 셋째부터 유효 설정(쿠키 없음 401)").toEqual([503, 503, 401, 401]);
    expect(counts, "생성 누계 — 대체 원천은 요청마다 새로 · 유효는 한 번 뒤 0").toEqual([1, 2, 3, 3]);
    expect(fetchCalls.length, "전역 fetch 0").toBe(0);
  });

  it("ad-7 설정 무효 한 줄 — 무효 이름 집합마다 처음 한 번(Q5 h · C-28): ① 던짐 → 요청 줄 1 + 무효 줄 1(일곱 이름) ② 다시 던짐 → 요청 줄 1 ③ 이름 하나 빠진 맥락 → 요청 줄 1 + 무효 줄 1(그 이름 하나) ④ 같은 맥락 → 요청 줄 1 · 무효 줄 키 정확 넷 · 값 바늘 0 / 따로: 유효 설정이면 무효 줄 0", async () => {
    const env = baseEnv();
    const missing = "WEB_BFF_CLIENT_SECRET";
    const partial: Record<string, unknown> = { ...env };
    delete partial[missing];
    const adapter = await loadAdapter();

    const step = async (label: string, set: () => void, status: number): Promise<ReturnType<typeof classify>> => {
      set();
      const before = logLines().length;
      const res = await call(adapter, "session", req("/api/session"));
      expect(res.status, `${label} 상태`).toBe(status);
      const lines = classify(logLines().slice(before));
      expect(lines.other, `${label} 요청 줄 · 무효 줄 밖의 줄 0`).toBe(0);
      expect(lines.request.length, `${label} 요청 줄 1`).toBe(1);
      return lines;
    };
    const s1 = await step("①", contextThrows, 503);
    expect(s1.invalid.map((line) => line.invalid), "① 무효 줄 1 — 일곱 이름(정렬)").toEqual([ENV_NAMES]);
    const s2 = await step("②", contextThrows, 503);
    expect(s2.invalid.length, "② 같은 집합 — 무효 줄 0").toBe(0);
    const s3 = await step("③", () => contextWith(partial), 503);
    expect(s3.invalid.map((line) => line.invalid), "③ 다른 집합 — 무효 줄 1(그 이름 하나)").toEqual([[missing]]);
    const s4 = await step("④", () => contextWith(partial), 503);
    expect(s4.invalid.length, "④ 같은 맥락 — 무효 줄 0").toBe(0);

    for (const line of [...s1.invalid, ...s3.invalid]) {
      expect(Object.keys(line).sort(), "무효 줄 키 정확 넷").toEqual(INVALID_LINE_KEYS);
      expect(line.level, "무효 줄 level").toBe("error");
      expect(line.event, "무효 줄 event").toBe("bff_config_invalid");
      expect(ISO_TS.test(String(line.ts)), "무효 줄 ts ISO").toBe(true);
    }
    const text = logLines().join("\n");
    for (const name of ENV_NAMES) {
      const value = env[name];
      if (typeof value === "string") expect(hasNeedle(text, value), `로그에 ${name} 값 0`).toBe(false);
    }

    vi.resetModules();
    const fresh = await loadAdapter();
    contextWith(env);
    const before = logLines().length;
    const valid = await call(fresh, "session", req("/api/session"));
    expect(valid.status, "유효 설정 — 쿠키 없음 401").toBe(401);
    const lines = classify(logLines().slice(before));
    expect([lines.request.length, lines.invalid.length, lines.other], "유효 설정 — 요청 줄 1 · 무효 줄 0").toEqual([1, 0, 0]);
  });

  it("ad-8 deps(C-7) — now() 정수 ms(Date.now 꼴) · randomBytes(n) 길이 n · 두 번 다름 · sample() boolean · 표본 10% 안팎 · log(line) = console.log(line) 한 번", async () => {
    const spy = spyGateway();
    contextWith(baseEnv());
    const adapter = await loadAdapter();
    const login = await call(adapter, "login", req("/api/auth/login"));
    expect(login.status, "공허 방지: 생성을 일으킨 login 302").toBe(302);
    expect(spy.created.length, "생성 1").toBe(1);
    const deps = spy.created[0].deps;

    const before = Date.now();
    const t = deps.now();
    const after = Date.now();
    expect(Number.isInteger(t) && t >= before && t <= after, "now() = 정수 epoch ms").toBe(true);

    const a = deps.randomBytes(32);
    const b = deps.randomBytes(32);
    expect(a instanceof Uint8Array && b instanceof Uint8Array, "randomBytes = Uint8Array").toBe(true);
    expect([a.length, b.length, deps.randomBytes(16).length], "randomBytes(n) 길이 n").toEqual([32, 32, 16]);
    expect(Buffer.from(a).equals(Buffer.from(b)), "두 번 다름").toBe(false);

    const draws = Array.from({ length: 4000 }, () => deps.sample());
    expect(draws.every((v) => typeof v === "boolean"), "sample() boolean").toBe(true);
    const sampled = draws.filter((v) => v).length;
    expect(sampled >= 200 && sampled <= 600, "표본 비율 10% 안팎(4,000회 중 200–600)").toBe(true);

    const calls = logSpy().mock.calls.length;
    const line = JSON.stringify({ probe: fake("log-line") });
    deps.log(line);
    const added = logSpy().mock.calls.slice(calls);
    expect(added.length, "log(line) — console.log 한 번").toBe(1);
    expect(added[0].length === 1 && added[0][0] === line, "console.log(line) 그대로").toBe(true);
  });

  it("ad-9 사슬(실제 gateway + 모킹한 유효 맥락) — login → 302 · 전역 fetch 0 / health → 전역 fetch 1회(url = <M2M>/health · 헤더 이름 다섯) · gateway가 돌려준 Response를 그대로 돌려준다", async () => {
    const spy = spyGateway();
    contextWith(baseEnv());
    const up = createUpstream();
    serve(up);
    stubFetch(up);
    const adapter = await loadAdapter();

    const login = await call(adapter, "login", req("/api/auth/login"));
    expect(login.status, "login 302").toBe(302);
    expect(spy.responses.length, "gateway 응답 1").toBe(1);
    expect(login === spy.responses[0].response, "login — gateway의 Response 그대로").toBe(true);
    expect(fetchCalls.length, "login — 전역 fetch 0").toBe(0);

    const health = await call(adapter, "health", req("/api/health"));
    expect(health.status, "health 200").toBe(200);
    expect(health === spy.responses[1]?.response, "health — gateway의 Response 그대로").toBe(true);
    expect(fetchCalls.length, "health — 전역 fetch 1").toBe(1);
    expect(fetchCalls[0].input, "health URL").toBe(`${M2M}/health`);
    const names = ((fetchCalls[0].init as RequestInit).headers as Array<[string, string]>).map(([n]) => n).sort();
    expect(names, "health 헤더 이름 다섯(C8)").toEqual([...C8_HEADER_NAMES.health]);
    expect(upstreamViolations(up), "가짜 상류가 받은 꼴").toEqual([]);
    const body = (await health.json()) as Record<string, unknown>;
    expect(Object.keys(body).sort(), "health 본문 키(gateway가 만든 꼴)").toEqual(["checks", "status", "upstream", "upstream_ms"]);
  });

  it("ad-14 설정 무효 한 줄 — 꼴이 틀린 env 값도 이름만 적는다(C-28): 맥락 env의 SESSION_ENCRYPTION_KEY 63자 · WEB_BFF_CLIENT_SECRET 공백 섞임 → session 503 · 요청 줄 1 + 무효 줄 1 · invalid = 정확히 그 두 이름(정렬) · 로그 전체에 두 값 바늘 0", async () => {
    const env = baseEnv();
    const badKey = (env.SESSION_ENCRYPTION_KEY as string).slice(0, 63);
    const badSecret = `${fake("client-secret")} x`;
    expect(badKey.length === 63 && badSecret.includes(" "), "시험 입력 대조(63자 키 · 공백 섞인 비밀 — 앞부분이 맞는 꼴 오류)").toBe(true);
    contextWith({ ...env, SESSION_ENCRYPTION_KEY: badKey, WEB_BFF_CLIENT_SECRET: badSecret });
    const adapter = await loadAdapter();
    const before = logLines().length;
    const res = await call(adapter, "session", req("/api/session"));
    expect(res.status, "설정 무효 503").toBe(503);
    const lines = classify(logLines().slice(before));
    expect([lines.request.length, lines.invalid.length, lines.other], "요청 줄 1 · 무효 줄 1 · 그 밖 0").toEqual([1, 1, 0]);
    // 값이 새면 실패 메시지에도 찍힌다 — 바늘 · 이름 목록 모두 불리언 꼴로 본다
    const text = logLines().join("\n");
    expect(hasNeedle(text, badKey), "로그에 꼴이 틀린 키 값 0").toBe(false);
    expect(hasNeedle(text, badSecret), "로그에 꼴이 틀린 비밀 값 0").toBe(false);
    const [line] = lines.invalid;
    expect(Object.keys(line).sort(), "무효 줄 키 정확 넷").toEqual(INVALID_LINE_KEYS);
    expect(
      JSON.stringify(line.invalid) === JSON.stringify(["SESSION_ENCRYPTION_KEY", "WEB_BFF_CLIENT_SECRET"]),
      "무효 줄 invalid = 정확히 그 두 이름(정렬 · 값 0)",
    ).toBe(true);
  });
});

describe("BFF 어댑터 — 마지막 방어선(설계 C-26 · 계약 :124)", () => {
  it.each(ROUTES.map((route) => [route] as const))(
    "ad-12 [%s] 핸들러 거부(바늘 문구) → 503 problem(키 다섯 · detail 0) · B 헤더 + content-type · 쿠키 0 · console.log 한 줄(키 아홉 · error · 503 · null 셋 · trace_id 32 hex) · 바늘 0(본문 · 헤더 · 로그) · type · title · route = 실제 gateway의 같은 라우트 503 리터럴",
    async (route) => {
      const errorText = fake("rejection-needle");
      let attempts = 0;
      vi.doMock("../src/lib/gateway", async (importOriginal) => {
        const actual = await importOriginal<GatewayModule>();
        return {
          ...actual,
          createGateway(): Gateway {
            attempts += 1;
            const reject: Handler = async () => {
              throw new Error(errorText);
            };
            return { login: reject, callback: reject, logout: reject, refresh: reject, session: reject, health: reject, proxy: reject };
          },
        };
      });
      const env = baseEnv();
      contextWith(env);
      const adapter = await loadAdapter();
      const needles = failNeedles(errorText, env);
      const before = logLines().length;
      const res = await call(adapter, route, hostileRequest(route, needles));
      expect(attempts, "공허 방지: 대역 createGateway가 불렸다").toBe(1);
      const lines = logLines().slice(before);
      const reference = await referenceFailure(route);
      expect(reference.route, "참조 route = 라우트 템플릿").toBe(ROUTE_TEMPLATE[route]);
      await expectFailClosed(`ad-12 [${route}]`, res, lines, ROUTE_REQUEST[route].path, needles, reference);
    },
  );

  it("ad-13 마지막 방어선 — createGateway가 동기로 던짐(바늘 문구) → 핸들러 거부와 같은 꼴의 503 · 로그 한 줄 · 다음 요청도 같은 꼴(던진 생성을 붙들지 않는다 — 생성 시도는 요청마다 한 번) · 거부 0", async () => {
    const errorText = fake("construction-needle");
    let attempts = 0;
    vi.doMock("../src/lib/gateway", async (importOriginal) => {
      const actual = await importOriginal<GatewayModule>();
      return {
        ...actual,
        createGateway(): Gateway {
          attempts += 1;
          throw new Error(errorText);
        },
      };
    });
    const env = baseEnv();
    contextWith(env);
    const adapter = await loadAdapter();
    const reference = await referenceFailure("session");
    for (const n of [1, 2]) {
      const needles = failNeedles(errorText, env);
      const before = logLines().length;
      const res = await call(adapter, "session", hostileRequest("session", needles));
      expect(attempts, `${n}번째 요청 — 생성 시도 누계 ${n}`).toBe(n);
      await expectFailClosed(`ad-13 #${n}`, res, logLines().slice(before), ROUTE_REQUEST.session.path, needles, reference);
    }
  });

  it("ad-15 마지막 방어선 — 맥락은 있는데 env가 객체가 아니면(null) → 핸들러 거부와 같은 꼴의 503(본문 키 다섯 · detail 0 · 쿠키 0 · console.log 한 줄 · 무효 줄 0) · 그 맥락으로 인스턴스를 붙들지 않는다 — 다음 유효 맥락의 login 302", async () => {
    context.get.mockImplementation(() => ({ env: null, ctx: {}, cf: undefined }));
    const adapter = await loadAdapter();
    const reference = await referenceFailure("login");
    const needles = {
      query: fake("client-query"),
      cookie: fake("client-cookie"),
      authorization: fake("client-bearer"),
      requestId: fake("client-request-id"),
    };
    const before = logLines().length;
    const res = await call(adapter, "login", hostileRequest("login", needles));
    await expectFailClosed("ad-15", res, logLines().slice(before), ROUTE_REQUEST.login.path, needles, reference);

    contextWith(baseEnv());
    const next = await call(adapter, "login", req("/api/auth/login"));
    expect(next.status, "다음 유효 맥락 — login 302(env가 객체가 아닌 맥락으로 만든 인스턴스를 붙들지 않았다)").toBe(302);
    expect(fetchCalls.length, "전역 fetch 0").toBe(0);
  });
});
