// apps/web/tests/helpers/gateway-harness.ts — T092 새 gateway 수준 시험(tests/bff-*.test.ts)의 하네스 사본(시험 파일 아님 · 수집 대상 밖).
//
// 정본: specs/003-platform-foundation/design/t092-design.md — C-1 · D9 「하네스」. 원본 = apps/web/src/lib/gateway.test.ts(승인 시험 ·
//   불변 입력 — 이 파일은 원본을 고치지 않고 같은 이름 · 같은 뜻으로 옮긴 사본이다). 승인 도우미 모듈(src/lib/__tests__/*)은 import만 한다.
// 원본과 다른 곳(사본에만 있는 것 — 모두 선택 인자이고, 주지 않으면 원본과 같은 동작이다):
//   ① gateway를 정적 import로 받는다(원본 :111–:114의 늦은 적재 · `any` 대신 형이 있는 표면 — Q3 형 검사 관문이 형까지 본다).
//   ② setup({ deps })  — 주입 의존 가운데 하나를 그 사례의 것으로 바꾼다(gw-rj의 「한 번만 던지는 시계」 · 「늘 던지는 시계」).
//      setup({ wrapFetch }) — deps.fetch를 그 사례에서만 감싼다(gw-px-4 ① — 감싼 함수도 인자는 Request 하나 · iv 불변식 그대로).
//      setup({ create })  — createGateway를 그 사례가 넘긴 것으로 쓴다(cc-4 · gw-rj-4 [refresh] — 대역 모듈로 다시 적재한 gateway ·
//      gw-hs — 그 사례 안에서만 만든 가짜 Gateway).
//   ③ post(path, init, method) — 메서드 인자를 더 받는다(기본 POST — 원본과 같다).
// 출처 줄(원본): T0 · T0S :120–:121 · ROUTES · ENV_NAMES · ROUTE_PATH · ROUTE_TEMPLATE · PROBLEM_BASE · UUID_V4 · B64URL43 · HEX32 ·
//   PRINTABLE_ASCII · TRACEPARENT · ISO_TS · AUTHORIZE_KEYS · LOG_KEYS :122–:150 · Env · baseEnv :159–:173 · Ctx · setup :183–:211 ·
//   keyOf :213 · Out · run :218–:255 · get · post :257–:272 · Claims · Session · claims · mintSession · cookieOf :275–:311 · follow :314 ·
//   sessionReq · proxyReq · refreshReq · logoutReq :319–:342 · Pkce · sealPkce · startLogin · callbackReq · idClaims · CodeTokens ·
//   codeTokens :345–:412 · Issued · standard :415–:457 · mediaType :460 · expectProblem :469 · expectLogForm :484 · expectLog :503 ·
//   Needles · expectNoNeedles :509–:540 · expectNoNeedlesDownstream :543 · expectEndSession :554 · expectRotated :570 · drain :579 ·
//   expectTimeoutAt3s :586 · HostileClient · HOSTILE_LABELS · sessionNeedles · pkceNeedles · hostileClient :1435–:1507 ·
//   hostileNeedles :1648 · PROXY_ME :1657(조각 ⑤가 옮겼다).
// 가짜 비밀은 전부 실행 중에 만든다(fake() · randomHex() · fakeJwt() — t086 D9-5). 비밀 꼴 리터럴 0.
// 바늘 단언은 불리언 꼴(hasNeedle(...) === false)로만 쓴다 — 실패 메시지에 값이 찍히지 않게.

import { randomUUID } from "node:crypto";

import { expect, vi } from "vitest";

import {
  CSRF_COOKIE,
  LEGACY_CSRF_COOKIE,
  LEGACY_SESSION_COOKIE,
  type ParsedCookie,
  PKCE_COOKIE,
  SESSION_COOKIE,
  cookieHeader,
  cookieNamed,
  setCookies,
} from "../../src/lib/__tests__/cookies";
import {
  type CallKind,
  END_SESSION_URL,
  ISSUER,
  M2M,
  type Reply,
  SITE,
  TOKEN_TYPE_ACCESS,
  type Upstream,
  createUpstream,
  empty,
  json,
} from "../../src/lib/__tests__/fake-upstream";
import type { RouteName } from "../../src/lib/__tests__/headers";
import { track } from "../../src/lib/__tests__/invariants";
import { b64url, fake, fakeJwt, hasNeedle, randomBytes, randomHex } from "../../src/lib/__tests__/needles";
import { seal, splitCompact, unseal } from "../../src/lib/__tests__/oracle-jwe";
import * as gatewayModule from "../../src/lib/gateway";
import type { Gateway, GatewayDeps, GatewayEnv } from "../../src/lib/gateway";

// ── 상수(원본 :120–:150) ─────────────────────────────────────────────────────────────────────────────────
export const T0 = Date.UTC(2026, 10, 24, 3, 0, 0);
export const T0S = T0 / 1000;
export const ROUTES = ["callback", "health", "login", "logout", "proxy", "refresh", "session"] as const;
export const ENV_NAMES = [
  "AUTHENTIK_ISSUER",
  "CF_ACCESS_CLIENT_ID",
  "CF_ACCESS_CLIENT_SECRET",
  "IDENTITY_M2M_URL",
  "SESSION_ENCRYPTION_KEY",
  "WEB_BFF_CLIENT_ID",
  "WEB_BFF_CLIENT_SECRET",
];
export const ROUTE_PATH: Record<Exclude<RouteName, "proxy">, string> = {
  login: "/api/auth/login",
  callback: "/api/auth/callback",
  logout: "/api/auth/logout",
  refresh: "/api/auth/refresh",
  session: "/api/session",
  health: "/api/health",
};
export const ROUTE_TEMPLATE: Record<RouteName, string> = { ...ROUTE_PATH, proxy: "/api/proxy/[pod]/[...path]" };
export const PROBLEM_BASE = "https://joshuatech.dev/problems/";
export const UUID_V4 = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/;
export const B64URL43 = /^[A-Za-z0-9_-]{43}$/;
export const HEX32 = /^[0-9a-f]{32}$/;
export const PRINTABLE_ASCII = /^[\x21-\x7e]+$/;
export const TRACEPARENT = /^00-([0-9a-f]{32})-([0-9a-f]{16})-(0[01])$/;
export const ISO_TS = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$/;
export const AUTHORIZE_KEYS = ["client_id", "code_challenge", "code_challenge_method", "redirect_uri", "response_type", "scope", "state"];
export const LOG_KEYS = ["exchange_result", "level", "request_id", "route", "status", "trace_id", "ts", "upstream", "upstream_ms"];

// ── 고정물(원본 :159–:215) ───────────────────────────────────────────────────────────────────────────────
export type Env = Record<string, string | undefined>;

/** 유효한 env — 비밀성 값은 전부 실행 중 생성(비밀 이름 옆 리터럴 0). */
export function baseEnv(): Env {
  const env: Env = {
    AUTHENTIK_ISSUER: ISSUER,
    IDENTITY_M2M_URL: M2M,
    CF_ACCESS_CLIENT_ID: `${randomHex(16)}.access`,
    SESSION_ENCRYPTION_KEY: randomHex(32),
  };
  for (const name of ["WEB_BFF_CLIENT_ID", "WEB_BFF_CLIENT_SECRET", "CF_ACCESS_CLIENT_SECRET"]) {
    env[name] = fake(name.toLowerCase().replaceAll("_", "-"));
  }
  return env;
}

export interface Ctx {
  mod: typeof gatewayModule;
  gw: Gateway;
  env: Env;
  up: Upstream;
  clock: { t: number };
  logs: string[];
  sampled: { v: boolean };
}

/** setup 인자 — env · sampled는 원본과 같다. deps · wrapFetch · create는 사본에만 있다(머리 주석 ②). */
export interface SetupOptions {
  env?: Env;
  sampled?: boolean;
  /** 주입 의존 가운데 일부를 그 사례의 것으로 바꾼다(주지 않은 것은 원본과 같은 기본값). */
  deps?: Partial<GatewayDeps>;
  /** deps.fetch(기본 = 가짜 상류)를 그 사례에서만 감싼다 — 감싼 함수의 인자도 Request 하나다. */
  wrapFetch?: (inner: GatewayDeps["fetch"]) => GatewayDeps["fetch"];
  /** createGateway 대신 쓸 공장(같은 서명). */
  create?: (env: GatewayEnv, deps: GatewayDeps) => Gateway;
}

export async function setup(over: SetupOptions = {}): Promise<Ctx> {
  const mod = gatewayModule;
  const up = track(createUpstream());
  const clock = { t: T0 };
  const logs: string[] = [];
  const sampled = { v: over.sampled ?? false };
  const env = over.env ?? baseEnv();
  const base: GatewayDeps = {
    fetch: up.fetch,
    now: () => clock.t,
    randomBytes: (n: number) => randomBytes(n),
    sample: () => sampled.v,
    log: (line: string) => {
      logs.push(line);
    },
  };
  const deps: GatewayDeps = { ...base, ...over.deps };
  if (over.wrapFetch !== undefined) deps.fetch = over.wrapFetch(deps.fetch);
  const gw = (over.create ?? mod.createGateway)(env, deps);
  return { mod, gw, env, up, clock, logs, sampled };
}

export function keyOf(ctx: Ctx): string {
  return ctx.env.SESSION_ENCRYPTION_KEY as string;
}

// ── 호출(원본 :217–:272) ─────────────────────────────────────────────────────────────────────────────────
export interface Out {
  res: Response;
  status: number;
  text: string;
  // 응답 본문 JSON(원본과 같이 형 없이 받는다 — 사례가 꼴을 단언한다)
  body: any;
  cookies: ParsedCookie[];
  log: Record<string, unknown>;
}

/** 모든 호출은 여기를 지난다(G17 불변식 — reject면 그 사례 실패) · 요청마다 로그 정확히 1줄(C15). */
export async function run(ctx: Ctx, route: RouteName, request: Request): Promise<Out> {
  const before = ctx.logs.length;
  let res: unknown;
  try {
    res = await ctx.gw[route](request);
  } catch (err) {
    throw new Error(`G17 invariant: ${route} rejected (${(err as Error)?.name ?? typeof err}) — reject 0 for any input`);
  }
  if (!(res instanceof Response)) {
    throw new Error(`${route} did not resolve to a Response`);
  }
  const text = await res.clone().text();
  let body: any;
  try {
    body = text === "" ? undefined : JSON.parse(text);
  } catch {
    body = undefined;
  }
  const added = ctx.logs.slice(before);
  expect(added.length, `${route}: exactly one log line per request (C15)`).toBe(1);
  let log: Record<string, unknown>;
  try {
    log = JSON.parse(added[0]) as Record<string, unknown>;
  } catch {
    throw new Error(`${route}: log line is not JSON (C15)`);
  }
  return { res, status: res.status, text, body, cookies: setCookies(res), log };
}

export function get(path: string, init: { cookie?: string; headers?: Array<[string, string]> } = {}): Request {
  const headers = new Headers(init.headers ?? []);
  if (init.cookie !== undefined) headers.set("cookie", init.cookie);
  return new Request(`${SITE}${path}`, { method: "GET", headers });
}

/** 원본 post + 메서드 인자(사본에만 — 기본 POST). */
export function post(
  path: string,
  init: { cookie?: string; csrf?: string | null; body?: string | null; headers?: Array<[string, string]> } = {},
  method = "POST",
): Request {
  const headers = new Headers(init.headers ?? []);
  if (init.cookie !== undefined) headers.set("cookie", init.cookie);
  if (init.csrf) headers.set("x-csrf-token", init.csrf);
  if (init.body !== undefined && init.body !== null) headers.set("content-type", "application/json");
  return new Request(`${SITE}${path}`, { method, headers, body: init.body ?? undefined });
}

// ── 세션(원본 :274–:342) ─────────────────────────────────────────────────────────────────────────────────
export interface Claims {
  refresh_token: string;
  sub: string;
  sid: string;
  tenant_id: string;
  issued_at: number;
  email?: string;
  name?: string;
}
export interface Session {
  claims: Claims;
  value: string;
  csrf: string;
}

export function claims(over: Partial<Claims> = {}): Claims {
  return {
    refresh_token: fake("rt"),
    sub: fake("sub"),
    sid: fake("sid"),
    tenant_id: randomUUID(),
    issued_at: T0S - 600,
    email: `${fake("user")}@example.test`,
    name: fake("name"),
    ...over,
  };
}

export async function mintSession(ctx: Ctx, over: Partial<Claims> = {}, drop: Array<keyof Claims> = []): Promise<Session> {
  const c = claims(over) as unknown as Record<string, unknown>;
  for (const k of drop) delete c[k];
  return { claims: c as unknown as Claims, value: await seal(keyOf(ctx), "jt-session", c), csrf: randomHex(16) };
}

export function cookieOf(s: Session, extra: Array<[string, string]> = []): string {
  return cookieHeader([[SESSION_COOKIE, s.value], [CSRF_COOKIE, s.csrf], ...extra]);
}

/** 회전 응답이 있으면 새 세션 쿠키 값으로 바꾼 사본(브라우저처럼). */
export function follow(s: Session, out: Out): Session {
  const next = cookieNamed(out.cookies, SESSION_COOKIE);
  return next && next.value !== "" ? { ...s, value: next.value } : s;
}

export function sessionReq(s: Session | null, headers: Array<[string, string]> = []): Request {
  return get("/api/session", { cookie: s ? cookieOf(s) : undefined, headers });
}

export function proxyReq(s: Session | null, path = "/tenants/me", headers: Array<[string, string]> = []): Request {
  return get(`/api/proxy/identity-admin${path}`, { cookie: s ? cookieOf(s) : undefined, headers });
}

export function refreshReq(s: Session, csrf: string | null = s.csrf, cookie = cookieOf(s)): Request {
  return post("/api/auth/refresh", { cookie, csrf });
}

export function logoutReq(
  s: Session | null,
  body: string | null = null,
  opts: { csrf?: string | null; cookie?: string; query?: string; headers?: Array<[string, string]> } = {},
): Request {
  return post(`/api/auth/logout${opts.query ?? ""}`, {
    cookie: opts.cookie ?? (s ? cookieOf(s) : undefined),
    csrf: opts.csrf === undefined ? s?.csrf : opts.csrf,
    body,
    headers: opts.headers,
  });
}

// ── login · callback(원본 :344–:412) ─────────────────────────────────────────────────────────────────────
export interface Pkce {
  value: string;
  state: string;
  verifier: string;
}

export async function sealPkce(
  ctx: Ctx,
  over: Partial<{ state: string; verifier: string; return_to: string; created_at: number }> = {},
  typ = "jt-pkce",
): Promise<Pkce> {
  const p = { state: fake("state"), verifier: b64url(randomBytes(32)), return_to: "/ko", created_at: T0S, ...over };
  return { value: await seal(keyOf(ctx), typ, p), state: p.state, verifier: p.verifier };
}

/** 실제 login 응답에서 pkce 쿠키 · state · verifier를 얻는다(왕복 시험). */
export async function startLogin(ctx: Ctx, rawReturnTo: string | null = null): Promise<Pkce> {
  const out = await run(ctx, "login", get(`/api/auth/login${rawReturnTo === null ? "" : `?return_to=${rawReturnTo}`}`));
  expect(out.status, "login 302").toBe(302);
  const value = cookieNamed(out.cookies, PKCE_COOKIE)?.value as string;
  const state = new URL(out.res.headers.get("location") as string).searchParams.get("state") as string;
  const verifier = (await unseal(keyOf(ctx), value)).payload.verifier as string;
  return { value, state, verifier };
}

export function callbackReq(code: string | null, state: string | null, pkce: string | string[] | null, extraQuery = ""): Request {
  const q = new URLSearchParams();
  if (code !== null) q.set("code", code);
  if (state !== null) q.set("state", state);
  const values = pkce === null ? [] : Array.isArray(pkce) ? pkce : [pkce];
  const cookie = values.length > 0 ? cookieHeader(values.map((v) => [PKCE_COOKIE, v] as [string, string])) : undefined;
  return get(`/api/auth/callback?${q.toString()}${extraQuery}`, { cookie });
}

export function idClaims(ctx: Ctx, over: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    iss: ISSUER,
    aud: ctx.env.WEB_BFF_CLIENT_ID,
    exp: T0S + 300,
    iat: T0S - 5,
    sub: fake("sub"),
    sid: fake("sid"),
    tenant_id: randomUUID(),
    email: `${fake("user")}@example.test`,
    name: fake("name"),
    ...over,
  };
}

export interface CodeTokens {
  access: string;
  refresh: string;
  idToken: string;
}

export function codeTokens(ctx: Ctx, id: Record<string, unknown>): { tokens: CodeTokens; reply: Reply } {
  const tokens = { access: fake("at"), refresh: fake("rt"), idToken: fakeJwt(id) };
  return {
    tokens,
    reply: json(200, {
      access_token: tokens.access,
      refresh_token: tokens.refresh,
      id_token: tokens.idToken,
      token_type: "Bearer",
      expires_in: 300,
    }),
  };
}

// ── 표준 상류(원본 :414–:457) ────────────────────────────────────────────────────────────────────────────
export interface Issued {
  refresh: string[];
  access: string[];
  exchanged: string[];
}

/** 확인 active · refresh(회전) · 교환 · pod · /sessions/revoke 202 · RFC 7009 200 · /health 200. 발급 토큰을 기록한다. */
export function standard(ctx: Ctx, opts: { exchangeTtl?: unknown } = {}): Issued {
  const issued: Issued = { refresh: [], access: [], exchanged: [] };
  ctx.up.on("check", json(200, { active: true }));
  ctx.up.on("token-refresh", () => {
    const rt = fake("rt-rotated");
    const at = fake("at");
    issued.refresh.push(rt);
    issued.access.push(at);
    return json(200, { access_token: at, refresh_token: rt, token_type: "Bearer", expires_in: 300 });
  });
  ctx.up.on("token-exchange", () => {
    const xt = fake("xt");
    issued.exchanged.push(xt);
    const body: Record<string, unknown> = { access_token: xt, issued_token_type: TOKEN_TYPE_ACCESS, token_type: "Bearer" };
    const ttl = Object.hasOwn(opts, "exchangeTtl") ? opts.exchangeTtl : 300;
    if (ttl !== undefined) body.expires_in = ttl;
    return json(200, body);
  });
  ctx.up.on("pod", (rec) => json(200, { pod: "identity-admin", path: rec.pathname }));
  ctx.up.on("sessions-revoke", json(202, { id: randomUUID(), nbf: T0S + 1, expires_at: new Date((T0S + 331) * 1000).toISOString() }));
  ctx.up.on("rfc7009", empty(200));
  ctx.up.on(
    "health",
    json(200, {
      status: "ok",
      version: "1.0.0",
      git_sha: randomHex(20),
      checks: {
        db: { status: "ok", latency_ms: 3 },
        dragonfly: { status: "ok", latency_ms: 1 },
        kafka_producer: { status: "ok", latency_ms: 2 },
      },
    }),
  );
  return issued;
}

// ── 단언 도우미(원본 :459–:611) ──────────────────────────────────────────────────────────────────────────
export function mediaType(res: Response): string {
  return (res.headers.get("content-type") ?? "").split(";")[0].trim().toLowerCase();
}

/** RFC 9457 problem 꼴(C16): 키 정확 · type 슬러그 · status · instance = 요청 pathname · request_id = 헤더. */
export function expectProblem(out: Out, status: number, slug: string, instance: string): void {
  expect(out.status, `status (${slug})`).toBe(status);
  expect(mediaType(out.res), "problem content-type").toBe("application/problem+json");
  expect(out.body, "problem body is a JSON object").toBeTypeOf("object");
  const keys = Object.keys(out.body ?? {}).sort();
  expect(keys.filter((k) => k !== "detail"), "problem keys").toEqual(["instance", "request_id", "status", "title", "type"]);
  expect(out.body.type).toBe(`${PROBLEM_BASE}${slug}`);
  expect(out.body.status).toBe(status);
  expect(typeof out.body.title === "string" && out.body.title.length > 0, "problem title").toBe(true);
  if (Object.hasOwn(out.body, "detail")) expect(out.body.detail).toBeTypeOf("string");
  expect(out.body.instance).toBe(instance);
  expect(out.body.request_id).toBe(out.res.headers.get("x-request-id"));
}

/** 로그 한 줄의 꼴(C15). */
export function expectLogForm(out: Out, route: RouteName): void {
  const e = out.log;
  expect(Object.keys(e).sort(), "log keys (C15)").toEqual(LOG_KEYS);
  expect(e.ts).toMatch(ISO_TS);
  expect(e.level).toBe(out.status >= 500 ? "error" : out.status >= 400 ? "warn" : "info");
  expect(e.request_id).toBe(out.res.headers.get("x-request-id"));
  expect(e.route).toBe(ROUTE_TEMPLATE[route]);
  expect(e.status).toBe(out.status);
  expect(["identity-admin", "authentik", null]).toContain(e.upstream);
  if (e.upstream === null) {
    expect(e.upstream_ms).toBeNull();
  } else {
    expect(Number.isInteger(e.upstream_ms) && (e.upstream_ms as number) >= 0, "upstream_ms integer").toBe(true);
  }
  expect(["cache_hit", "exchanged", "denied", "error", null]).toContain(e.exchange_result);
  expect(e.trace_id).toMatch(/^[0-9a-f]{32}$/);
  expect(e.trace_id).not.toBe("0".repeat(32));
}

export function expectLog(out: Out, route: RouteName, upstream: string | null, exchange: string | null): void {
  expectLogForm(out, route);
  expect(out.log.upstream, "log upstream").toBe(upstream);
  expect(out.log.exchange_result, "log exchange_result").toBe(exchange);
}

export type Needles = Record<string, string>;

/**
 * 바늘 0(G13): 로그 · 응답 본문(problem detail 포함) · 응답 헤더(BFF 자신의 Set-Cookie는 헤더 면에서 제외)에 없다.
 * BFF 자신의 Set-Cookie 값은 로그 · 본문 면에서 바늘이다. 「바늘 0」 앞에 로그 줄 ≥ 1을 먼저 본다.
 */
export function expectNoNeedles(ctx: Ctx, outs: Out[], needles: Needles, bodyExempt: string[] = []): void {
  expect(ctx.logs.length, "log lines >= 1 before needle-absence").toBeGreaterThanOrEqual(1);
  const logText = ctx.logs.join("\n");
  const own: Needles = {};
  for (const out of outs) {
    for (const c of out.cookies) {
      if (c.value.length >= 8) own[`BFF Set-Cookie ${c.name}`] = c.value;
    }
  }
  for (const [label, value] of Object.entries({ ...needles, ...own })) {
    expect(hasNeedle(logText, value), `log contains ${label}`).toBe(false);
  }
  for (const out of outs) {
    const headerText = [...out.res.headers]
      .filter(([k]) => k !== "set-cookie")
      .map(([k, v]) => `${k}: ${v}`)
      .join("\n");
    for (const [label, value] of Object.entries(needles)) {
      if (!bodyExempt.includes(label)) expect(hasNeedle(out.text, value), `body contains ${label}`).toBe(false);
      expect(hasNeedle(headerText, value), `headers contain ${label}`).toBe(false);
    }
    for (const [label, value] of Object.entries(own)) {
      expect(hasNeedle(out.text, value), `body contains ${label}`).toBe(false);
    }
  }
}

/** 하류로 나간 모든 호출(URL · 헤더 값 · 본문)에 바늘 0. */
export function expectNoNeedlesDownstream(ctx: Ctx, needles: Needles): void {
  expect(ctx.up.calls.length, "downstream calls >= 1 before needle-absence").toBeGreaterThan(0);
  for (const c of ctx.up.calls) {
    const surface = [c.url, ...Object.values(c.headers), c.body].join("\n");
    for (const [label, value] of Object.entries(needles)) {
      expect(hasNeedle(surface, value), `downstream #${c.seq} ${c.kind} contains ${label}`).toBe(false);
    }
  }
}

/** x-end-session-url 값(C23 · G11-12). */
export function expectEndSession(ctx: Ctx, res: Response): string {
  const v = res.headers.get("x-end-session-url");
  expect(v, "x-end-session-url present").not.toBeNull();
  const u = new URL(v as string);
  expect(`${u.origin}${u.pathname}`).toBe(END_SESSION_URL);
  expect([...u.searchParams.keys()].sort()).toEqual(["client_id", "post_logout_redirect_uri"]);
  expect(u.searchParams.get("client_id")).toBe(ctx.env.WEB_BFF_CLIENT_ID);
  expect(u.searchParams.get("post_logout_redirect_uri")).toBe(`${SITE}/`);
  expect(u.hash).toBe("");
  expect(`${u.username}${u.password}`).toBe("");
  expect((v as string).includes("evil.invalid")).toBe(false);
  expect(res.headers.get("location")).toBeNull();
  return v as string;
}

/** 회전 쿠키(C10): 새 refresh · 나머지 평문 그대로 · 새 IV · CSRF 같은 값 다시. */
export async function expectRotated(ctx: Ctx, out: Out, before: Session, newRefresh: string): Promise<void> {
  const next = cookieNamed(out.cookies, SESSION_COOKIE);
  const opened = await unseal(keyOf(ctx), next?.value as string);
  expect(opened.header).toEqual({ alg: "dir", enc: "A256GCM", typ: "jt-session" });
  expect(opened.payload).toEqual({ ...before.claims, refresh_token: newRefresh });
  expect(opened.ivB64).not.toBe(splitCompact(before.value)[2]);
  expect(cookieNamed(out.cookies, CSRF_COOKIE)?.value).toBe(before.csrf);
}

export async function drain(rounds = 25): Promise<void> {
  for (let i = 0; i < rounds; i += 1) {
    await new Promise<void>((resolve) => setImmediate(resolve));
  }
}

/** 3 s 경계(C14 · VD-T089-2): kind 호출이 나간 뒤 2999 ms 미결 · 3000 ms에 응답 · 그 호출의 signal이 abort됐다. */
export async function expectTimeoutAt3s(ctx: Ctx, kind: CallKind, start: () => Promise<Out>): Promise<Out> {
  vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
  let settled = false;
  const p = start();
  p.then(
    () => {
      settled = true;
    },
    () => {
      settled = true;
    },
  );
  const rec = await ctx.up.waitFor(kind);
  await vi.advanceTimersByTimeAsync(2999);
  await drain();
  expect(settled, `${kind}: still pending at 2999 ms`).toBe(false);
  await vi.advanceTimersByTimeAsync(1);
  for (let i = 0; i < 500 && !settled; i += 1) {
    await new Promise<void>((resolve) => setImmediate(resolve));
  }
  expect(settled, `${kind}: answered at 3000 ms`).toBe(true);
  const out = await p;
  expect(rec.signal.aborted, `${kind}: the 3 s AbortController aborted the call`).toBe(true);
  vi.useRealTimers();
  return out;
}

// ── 적대 클라이언트(원본 :1435–:1507) ────────────────────────────────────────────────────────────────────
export interface HostileClient {
  label: string;
  cookies: Array<[string, string]>;
  headers: Array<[string, string]>;
  needles: Needles;
}

/** G8 적대 클라이언트 라벨(it.each 이름) — 값은 사례마다 hostileClient(ctx)가 실행 중에 만든다(pkce는 그 사례의 키로 봉인). */
export const HOSTILE_LABELS: readonly string[] = [
  "cookie CF_Authorization",
  "cookie 옛 이름 jt_session · jt_csrf",
  "cookie __Host-jt_pkce(봉인 · 콜백 밖 — N-9 Path=/)",
  "authorization",
  "cf-access-client-id",
  "cf-access-client-secret",
  "cf-access-jwt-assertion",
  "cf-access-token",
  "x-forwarded-user-sub",
  "traceparent",
  "tracestate",
  "x-request-id",
];

/** 들어온 세션 · CSRF 쿠키 값 바늘(G8 하류 · G13 로그 · 응답 — 리뷰 B-2). */
export function sessionNeedles(s: Session): Needles {
  return { "incoming __Host-jt_session": s.value, "incoming __Host-jt_csrf": s.csrf };
}

/**
 * 콜백 밖 요청에 실려 온 pkce 쿠키(N-9 `Path=/` — 최대 300 s 같은 origin 요청마다)의 바늘: 쿠키 값 · 봉인 평문 verifier · state.
 * login도 예외가 없다 — login은 state를 새로 만든다(C4). 들어온 state가 새 authorize Location에 실리면 재사용 결함이다.
 */
export function pkceNeedles(p: Pkce): Needles {
  return { "incoming __Host-jt_pkce": p.value, "incoming pkce verifier": p.verifier, "incoming pkce state": p.state };
}

// ── 상류 응답 적대 헤더 · 프록시 경로(원본 :1648–:1657) ──────────────────────────────────────────────────────
/** 가짜 상류가 모든 응답에 싣는 적대 헤더 값(set-cookie · location · x-request-id · cf-ray)의 바늘 — BFF 응답 · 로그에 0이어야 한다. */
export function hostileNeedles(ctx: Ctx): Needles {
  return {
    "upstream set-cookie": ctx.up.hostile.cookie,
    "upstream location": ctx.up.hostile.location,
    "upstream x-request-id": ctx.up.hostile.requestId,
    "upstream cf-ray": ctx.up.hostile.cfRay,
  };
}

export const PROXY_ME = "/api/proxy/identity-admin/tenants/me";

export async function hostileClient(ctx: Ctx): Promise<HostileClient[]> {
  const n = (label: string) => fake(label);
  const trace = randomHex(16);
  const cfAuth = n("client-cf-authorization");
  const legacy = n("legacy-session");
  const legacyCsrf = n("legacy-csrf");
  const bearer = n("client-bearer");
  const pkce = await sealPkce(ctx);
  const items: HostileClient[] = [
    { label: "cookie CF_Authorization", cookies: [["CF_Authorization", cfAuth]], headers: [], needles: { CF_Authorization: cfAuth } },
    {
      label: "cookie 옛 이름 jt_session · jt_csrf",
      cookies: [[LEGACY_SESSION_COOKIE, legacy], [LEGACY_CSRF_COOKIE, legacyCsrf]],
      headers: [],
      needles: { "legacy jt_session": legacy, "legacy jt_csrf": legacyCsrf },
    },
    {
      label: "cookie __Host-jt_pkce(봉인 · 콜백 밖 — N-9 Path=/)",
      cookies: [[PKCE_COOKIE, pkce.value]],
      headers: [],
      needles: pkceNeedles(pkce),
    },
    { label: "authorization", cookies: [], headers: [["authorization", `Bearer ${bearer}`]], needles: { authorization: bearer } },
  ];
  for (const h of ["cf-access-client-id", "cf-access-client-secret", "cf-access-jwt-assertion", "cf-access-token", "x-forwarded-user-sub"]) {
    const v = n(`client-${h}`);
    items.push({ label: h, cookies: [], headers: [[h, v]], needles: { [h]: v } });
  }
  const ts = n("client-tracestate");
  const rid = n("client-request-id");
  items.push(
    { label: "traceparent", cookies: [], headers: [["traceparent", `00-${trace}-${randomHex(8)}-01`]], needles: { "client trace-id": trace } },
    { label: "tracestate", cookies: [], headers: [["tracestate", `jt=${ts}`]], needles: { tracestate: ts } },
    { label: "x-request-id", cookies: [], headers: [["x-request-id", rid]], needles: { "client x-request-id": rid } },
  );
  return items;
}
