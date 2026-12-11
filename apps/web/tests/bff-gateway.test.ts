// apps/web/tests/bff-gateway.test.ts — T092 gateway 수준 새 사례(시험 먼저 · vitest · 조각 ①부터 조각마다 더한다).
//
// 정본: specs/003-platform-foundation/design/t092-design.md — D9 「gw — tests/bff-gateway.test.ts」 · C-1(새 파일 · 하네스 사본) ·
//   계약 contracts/bff-api.md · .claude/rules/web.md. 승인 시험(src/lib/gateway.test.ts · src/lib/__tests__/**)은 고치지 않는다 —
//   공통 도우미는 tests/helpers/gateway-harness.ts(사본)와 승인 도우미 모듈의 import로 쓴다.
// 사례 이름 규칙(설계 D9 · 판정 R-11): 「<id> + 공백」으로 시작 · it.each 행은 「<id> [<행 이름>] …」 · id 뒤에 다른 사례 id를 적지 않는다.
//   describe 이름에는 사례 id 꼴을 쓰지 않는다(조각 판정 정규식이 전체 이름에 걸린다).
// 조각 ①: gw-hs-1–3(하네스 자기 시험) · gw-env-1(키 16진 대소문자 — C-9) · gw-sc-1(scope 상수 — Q6 · D7).
// 빨강(조각 ① 첫 실행): ../src/lib/gateway 부재로 이 파일의 수집이 실패한다(설계 D9 — 이때만 인정).
// 조각 ②: 메서드 판정의 login 행(계약 밖 여섯 · 양성 짝 · 설정 무효에서도 먼저 — Q5 d · C-19 k) · 요청 origin(login 적대 헤더 ·
//   return_to 절대 URL 둘 — C-14 · F-18) · login scope = 상수(Q6) · 최종 방어선 login(C-19 t 「그 밖」).
// 빨강(조각 ② 첫 실행): 핸들러가 아직 고정 503만 내므로 단언 실패(상태 · login이 randomBytes에 닿지 않음) — 적재 · 구문 오류가 아니다.
// 조각 ③: callback — 코드 교환 4xx(Q5 a) · 질의 꼴(Q5 b) · 토큰 응답 · ID 토큰(C-19 r) · 요청 origin(C-14) · 메서드 판정의 callback 행 ·
//   최종 방어선 callback(닫는 꼴 pkce — 맥락 있음 · 맥락 없음 F-6 · G-4).
// 빨강(조각 ③ 첫 실행): callback 핸들러가 아직 고정 503(쿠키 0)만 내고 맥락 생성이 방어선 밖이라 단언 실패(상태 · 헤더 이름 집합 ·
//   pkce 삭제 · 호출 종류 · 거부) — 적재 · 구문 오류가 아니다.
// 조각 ③이 설계 D9 인벤토리에 더한 행 둘(조각 보고에 적었다): gw-cb-8 [aud client id와 숫자를 담은 배열(문자열 배열 아님)](계약 :40
//   「문자열 배열」) · gw-rj-5 [메서드 던짐](설계 D4-6 표 「메서드를 읽다 던짐 → 쿠키 없음」) — 둘 다 그 조건을 지운 구현에서 빨강을 본 뒤 넣었다.
// 조각 ④: /api/session · /api/health — 폐기 확인 캐시의 inactive 판정(C-19 s) · health checks 정화 · 상류 미디어 타입(C-19 q) ·
//   키 대소문자 = 같은 바이트(C-9 — 세션 쿠키를 연다) · 메서드 판정의 session · health 행.
// 빨강(조각 ④ 첫 실행): session · health 핸들러가 아직 고정 503만 내므로 단언 실패(상태 · 헤더 이름 집합 · 호출 종류) — 적재 · 구문 오류가 아니다.
// 조각 ⑤: /api/proxy · /api/auth/refresh — 프록시 내부 refresh 실패 · 시간 초과(Q5 c) · 매달린 폐기 확인 · 중계 경계(C-19 p) · 상류 본문
//   상한(C-19 o) · 회전 응답의 CSRF(C-19 n) · CSRF 쿠키 꼴과 판정 순서(C-19 m) · 메서드 판정의 refresh 행 · 최종 방어선 회전 뒤(rotated) ·
//   inactive의 교환 캐시 비움(설계 D4-8 — 조각 ④가 미룬 것 · 조각 ⑤가 더한 id gw-ca-2 · 조각 보고에 적었다).
// 빨강(조각 ⑤ 첫 실행): refresh · proxy 핸들러가 아직 고정 503만 내므로 단언 실패(상태 · 헤더 이름 집합 · 호출 종류) — 적재 · 구문 오류가 아니다.
// 조각 ⑥: /api/auth/logout — 본문 문법 · 읽기 오류 · 공백 · 바이트 상한(C-19 l · F-4 · F-15) · CSRF 쿠키 꼴의 logout 행(C-19 m) ·
//   매달린 폐기 확인의 logout 행 · init을 고치는 Request(C-8 ① — OpenNext CustomRequest 꼴) · 메서드 판정의 logout 행 ·
//   최종 방어선 logout(닫는 꼴 logout — 본문 통과 뒤 · 검사 전).
// 빨강(조각 ⑥ 첫 실행): logout 핸들러가 아직 고정 503(쿠키 0)만 내므로 단언 실패(상태 · 헤더 이름 집합 · 호출 종류 · x-end-session-url) —
//   적재 · 구문 오류가 아니다.
// 조각 ⑥+ 보강(컨트롤러 판정 K-1 — 설계 C-8 ③): 상류 본문 판독은 호출기 자신의 abort와 함께 끝난다 — 런타임이 abort로 본문 읽기를 끊지 않아도
//   3 s에 끝난다(gw-to-1 · pod 본문이 abort를 듣지 않고 취소에도 오류를 내지 않는 꼴 — setup({ wrapFetch })로 만든다).
// 빨강(조각 ⑥+ 첫 실행): 본문 판독이 abort와 경주하지 않아 3000 ms에 끝나지 않는다(단언 실패) — 적재 · 구문 오류가 아니다.
// ⑩+ 생존 변이 사례(컨트롤러 판정 M-1 — ⑩ 변이 측정에서 살아남은 변이를 죽인다 · 문면 = 묶음 MB · MD 제안): 제자리 — gw-px-4의
//   [409 application/problem+jsonx] 행 · gw-px-7 · gw-hc-1 · gw-cs-4 · gw-lb-1 · gw-lb-2 / 파일 끝의 새 describe — gw-sl-1–4 · gw-ck-1 ·
//   gw-tk-1–4 · gw-ca-3 · gw-to-2 · gw-to-3 · gw-rv-1 · gw-rv-2. 모두 지금 구현에서 처음부터 초록이다(지금 동작을 고정한다 — 설계 D9 · D10
//   「처음부터 초록」) · 올바른 이유의 빨강은 그 변이를 건 사본에서 본다. 판정 M-3 · M-4의 것(세션 email · name 빈 글자열 · request.body
//   getter 던짐 · gw-to-1 끝 정리 강화)은 넣지 않는다 — 밖에서 닿을 수 없는 갈래 · 기록.
// 리뷰 고침(컨트롤러 판정 N-1 · N-2 — 리뷰 B-1 · B-2): 「토큰 응답 판독」 describe — gw-tk-1 · gw-tk-2의 [access_token 제어 글자] 행 ·
//   gw-tk-5(교환 토큰 가운데에 출력 가능 ASCII 밖 글자 — proxy 둘 · logout 하나) / 파일 끝의 새 describe — gw-px-8(정적 맵 항목 = GET뿐).
// 빨강(리뷰 고침 첫 실행 — access_token 판정이 「비지 않은 글자열」): callback 302 · refresh 204 · proxy 공백 200(pod 중계) · proxy 줄바꿈 로그
//   exchanged(최종 방어선 — 상태 · 쿠키 · 호출은 같다) · logout 호출에 RFC 7009 없음(최종 방어선) — 단언 실패다(적재 · 구문 오류가 아니다).
//   gw-px-8은 처음부터 초록이다(지금 맵을 고정한다 — 빨강은 정적 맵에 POST 항목을 더한 변이 사본에서 본다).
// 리뷰 고침 2(검증 V-1 — 판정의 「ASCII」 쪽 절반): gw-tk-5에 행 넷 — [proxy · CR](B-1이 든 꼴 가운데 행이 없던 것) · [proxy · U+20AC] ·
//   [proxy · U+00E9] · [logout · U+20AC]. 모두 지금 구현에서 처음부터 초록이다 — 올바른 이유의 빨강은 변이 사본에서 본다: isAccessToken을
//   블랙리스트(제어 글자 · 공백 · DEL만 막는다)로 바꾸면 비ASCII 세 행만 빨강이고, 「비지 않은 글자열」로 되돌리면 [proxy · CR]도 빨강이다.
// 메서드 판정 표(METHOD_ROUTES)는 조각마다 라우트 행을 더한다(③ callback · ④ session · health · ⑤ refresh · ⑥ logout).
// 파일 수준 불변식(installFileInvariants — 전역 fetch 0 · console 0 · 하류 redirect manual · origin · 헤더 이름 C8)이 모든 사례에 걸린다.
// 가짜 비밀은 실행 중 생성 · 단언은 값을 출력하지 않는다(바늘 단언은 불리언 꼴).

import { describe, expect, it, vi } from "vitest";

import type { CacheValue } from "../src/lib/bff/cache";
import { PROXY_MAP } from "../src/lib/bff/constants";
import { CSRF_COOKIE, PKCE_COOKIE, SESSION_COOKIE, cookieHeader, cookieNamed } from "../src/lib/__tests__/cookies";
import {
  AUTHORIZE_URL,
  EVIL_ORIGIN,
  HANG,
  M2M,
  type Reply,
  SITE,
  TOKEN_TYPE_ACCESS,
  createUpstream,
  empty,
  html,
  json,
  raw,
  stall,
  throwsTypeError,
} from "../src/lib/__tests__/fake-upstream";
import { type Outcome, type RouteName, assertResponseHeaders } from "../src/lib/__tests__/headers";
import { installFileInvariants } from "../src/lib/__tests__/invariants";
import { b64url, fake, fakeJwt, randomBytes, randomHex } from "../src/lib/__tests__/needles";
import { seal, tamper, unseal } from "../src/lib/__tests__/oracle-jwe";
import { AUTHORIZE_SCOPE, type Gateway, type Handler, validateEnv } from "../src/lib/gateway";
import {
  type Ctx,
  HEX32,
  type Out,
  PROXY_ME,
  type Pkce,
  ROUTE_PATH,
  type Session,
  T0,
  T0S,
  UUID_V4,
  baseEnv,
  callbackReq,
  claims,
  codeTokens,
  cookieOf,
  drain,
  expectEndSession,
  expectLog,
  expectLogForm,
  expectNoNeedles,
  expectProblem,
  expectRotated,
  expectTimeoutAt3s,
  follow,
  get,
  hostileNeedles,
  idClaims,
  keyOf,
  logoutReq,
  mintSession,
  post,
  proxyReq,
  refreshReq,
  run,
  sealPkce,
  sessionReq,
  setup,
  standard,
} from "./helpers/gateway-harness";

installFileInvariants();

// ── 하네스 자기 시험 ─────────────────────────────────────────────────────────────────────────────────────

/** 그 사례 안에서만 만든 가짜 Gateway — 일곱 키가 모두 같은 가짜 핸들러다(실제 gateway를 건드리지 않는다). */
function fakeGateway(handler: Handler): Gateway {
  return {
    login: handler,
    callback: handler,
    logout: handler,
    refresh: handler,
    session: handler,
    health: handler,
    proxy: handler,
  };
}

/** 가짜 핸들러가 내는 로그 한 줄(JSON — 값 0) */
const ONE_LINE = JSON.stringify({ fake: "log line" });

describe("하네스 자기 시험 — 사본 run의 세 불변식(설계 D9 · 판정 R-11)", () => {
  it("gw-hs-1 거부하는 핸들러 → run이 「거부 0」 불변식으로 실패한다(원본 :231–:235) · 대조: Response로 이행하는 핸들러는 통과", async () => {
    const rejecting = await setup({
      create: (_env, deps) =>
        fakeGateway(async () => {
          deps.log(ONE_LINE);
          throw new Error("fake handler rejection");
        }),
    });
    await expect(run(rejecting, "login", get("/api/auth/login"))).rejects.toThrow("G17 invariant");

    const passing = await setup({
      create: (_env, deps) =>
        fakeGateway(async () => {
          deps.log(ONE_LINE);
          return new Response(null, { status: 204 });
        }),
    });
    const out = await run(passing, "login", get("/api/auth/login"));
    expect(out.status).toBe(204);
  });

  it("gw-hs-2 Response가 아닌 값(Response처럼 보이는 객체 · undefined)으로 이행하는 핸들러 → run이 실패한다(원본 :236–:238) · 대조: Response면 통과", async () => {
    // 객체는 clone · headers를 갖춘 꼴이라 instanceof 확인이 없으면 run을 지나간다 — 그 확인을 지운 사본을 잡는다.
    const lookalike = { status: 200, headers: new Headers(), clone: () => ({ text: async () => "" }) };
    for (const value of [lookalike, undefined]) {
      const ctx = await setup({
        create: (_env, deps) =>
          fakeGateway(async () => {
            deps.log(ONE_LINE);
            return value as unknown as Response;
          }),
      });
      await expect(run(ctx, "session", get("/api/session"))).rejects.toThrow("did not resolve to a Response");
    }

    const passing = await setup({
      create: (_env, deps) =>
        fakeGateway(async () => {
          deps.log(ONE_LINE);
          return new Response(null, { status: 204 });
        }),
    });
    const out = await run(passing, "session", get("/api/session"));
    expect(out.status).toBe(204);
  });

  it.each([
    ["0줄", 0],
    ["2줄", 2],
  ] as Array<[string, number]>)(
    "gw-hs-3 [%s] 로그 줄 수가 1이 아닌 핸들러 → run이 「정확히 한 줄」로 실패한다(원본 :246–:247) · 대조: 한 줄이면 통과",
    async (_label, lines) => {
      const bad = await setup({
        create: (_env, deps) =>
          fakeGateway(async () => {
            for (let i = 0; i < lines; i += 1) deps.log(ONE_LINE);
            return new Response(null, { status: 204 });
          }),
      });
      await expect(run(bad, "health", get("/api/health"))).rejects.toThrow("exactly one log line per request");
      expect(bad.logs).toHaveLength(lines);

      const good = await setup({
        create: (_env, deps) =>
          fakeGateway(async () => {
            deps.log(ONE_LINE);
            return new Response(null, { status: 204 });
          }),
      });
      const out = await run(good, "health", get("/api/health"));
      expect(out.status).toBe(204);
      expect(good.logs).toHaveLength(1);
    },
  );
});

// ── 설정(validateEnv) ───────────────────────────────────────────────────────────────────────────────────

/** 홀수 자리 글자를 대문자로 — 끝 두 글자가 「af」면 소문자 a · 대문자 F가 반드시 섞인다. */
function mixCase(hex: string): string {
  return [...hex].map((c, i) => (i % 2 === 1 ? c.toUpperCase() : c)).join("");
}

describe("설정 — SESSION_ENCRYPTION_KEY 16진 대소문자(C-9 · 계약 :16)", () => {
  it.each([
    ["대문자", (hex: string) => hex.toUpperCase(), false],
    ["섞임", mixCase, true],
  ] as Array<[string, (hex: string) => string, boolean]>)(
    "gw-env-1 [%s] 16진 64자 키 → validateEnv [](대소문자 무관 — 같은 32바이트)",
    (_label, transform, mixed) => {
      const env = baseEnv();
      expect(validateEnv(env), "기준: 소문자 키의 유효 env").toEqual([]);
      const key = transform(`${randomHex(31)}af`);
      expect(key.length, "키 길이 64").toBe(64);
      expect(/[A-F]/.test(key), "변환한 키에 대문자 16진이 있다(공허 방지)").toBe(true);
      expect(/[a-f]/.test(key), "섞임이면 소문자 16진도 있다 · 대문자면 없다").toBe(mixed);
      expect(validateEnv({ ...env, SESSION_ENCRYPTION_KEY: key })).toEqual([]);
    },
  );

  it("gw-env-2 소문자 키로 봉인한 세션 쿠키를 같은 키의 대문자 표기 env로 만든 인스턴스가 연다 — /api/session 200(같은 32바이트)", async () => {
    const lower = `${randomHex(31)}af`;
    const upper = lower.toUpperCase();
    expect(/[A-F]/.test(upper) && !/[a-f]/.test(upper), "시험 입력 대조(env 키는 대문자 표기)").toBe(true);
    const ctx = await setup({ env: { ...baseEnv(), SESSION_ENCRYPTION_KEY: upper } });
    standard(ctx);
    expect(validateEnv(ctx.env), "대문자 표기 키의 env는 유효").toEqual([]);
    const c = claims();
    const s: Session = { claims: c, value: await seal(lower, "jt-session", c), csrf: randomHex(16) };
    const out = await run(ctx, "session", sessionReq(s));
    expect(out.status, "/api/session 200 — 쿠키가 열렸다").toBe(200);
    assertResponseHeaders("session", "body", out.res);
    expect(out.body?.sub === c.sub && out.body?.tenant_id === c.tenant_id, "응답 본문 = 그 세션 평문의 값").toBe(true);
    expect(ctx.up.kinds(), "확인 호출 하나").toEqual(["check"]);
    expectLog(out, "session", "identity-admin", null);
  });
});

// ── 인가 scope 상수 ─────────────────────────────────────────────────────────────────────────────────────

describe("인가 scope 상수(Q6 · 설계 D7)", () => {
  it("gw-sc-1 공개 표면의 AUTHORIZE_SCOPE = openid email profile offline_access tenant · 다섯 이름 중복 0", () => {
    expect(AUTHORIZE_SCOPE).toBe("openid email profile offline_access tenant");
    const names = AUTHORIZE_SCOPE.split(" ");
    expect(names).toHaveLength(5);
    expect(new Set(names).size).toBe(5);
  });

  it("gw-sc-2 login 302 Location의 scope 질의 값 = 공개 표면의 AUTHORIZE_SCOPE(정확히 하나 · 글자 그대로)", async () => {
    const ctx = await setup();
    const out = await run(ctx, "login", get("/api/auth/login"));
    expect(out.status, "login 302").toBe(302);
    assertResponseHeaders("login", "login-302", out.res);
    const loc = new URL(out.res.headers.get("location") ?? "");
    expect(`${loc.origin}${loc.pathname}`).toBe(AUTHORIZE_URL);
    expect(loc.searchParams.getAll("scope")).toEqual([AUTHORIZE_SCOPE]);
    expect(ctx.up.calls.length, "상류 0").toBe(0);
  });
});

// ── 메서드 판정(Q5 d · C-19 k — 계약 :47 · :49) ─────────────────────────────────────────────────────────────

/** 표준 메서드 일곱 — 라우트 파일은 모두 같은 핸들러로 받는다(계약 :47) */
const STANDARD_METHODS = ["GET", "HEAD", "OPTIONS", "POST", "PUT", "PATCH", "DELETE"] as const;

type MethodRoute = Exclude<RouteName, "proxy">;

interface MethodRow {
  route: MethodRoute;
  /** 계약 메서드(엔드포인트 표) */
  contract: "GET" | "POST";
  /** gw-m-3에서 보내는 계약 밖 메서드 하나 */
  other: string;
  /** gw-m-2 — 계약 메서드로 보낸 같은 요청의 기대(상태 · 헤더 꼴 · x-end-session-url 유무 — logout만) */
  positive: { status: number; outcome: Outcome; endSession?: boolean };
  /** gw-m-3 대조 — 설정 무효({})에서 계약 메서드 요청의 503 헤더 꼴(callback은 pkce 삭제 · logout은 두 쿠키 삭제 — 계약 :52 · :53) */
  misconfigured: Outcome;
}

/** 메서드 판정이 구현된 라우트 — 조각마다 행을 더한다(머리 주석). */
const METHOD_ROUTES: readonly MethodRow[] = [
  { route: "login", contract: "GET", other: "POST", positive: { status: 302, outcome: "login-302" }, misconfigured: "body" },
  { route: "callback", contract: "GET", other: "POST", positive: { status: 302, outcome: "callback-302" }, misconfigured: "callback-error" },
  { route: "session", contract: "GET", other: "OPTIONS", positive: { status: 200, outcome: "body" }, misconfigured: "body" },
  { route: "health", contract: "GET", other: "PUT", positive: { status: 200, outcome: "body" }, misconfigured: "body" },
  { route: "refresh", contract: "POST", other: "GET", positive: { status: 204, outcome: "rotated" }, misconfigured: "body" },
  {
    route: "logout",
    contract: "POST",
    other: "DELETE",
    positive: { status: 204, outcome: "logout-deleted", endSession: true },
    misconfigured: "logout-deleted",
  },
];

/** 주어진 키(16진)로 봉인한 세션 — 설정 무효 인스턴스(키 없음)에서도 「유효 꼴 쿠키」를 싣기 위해 키를 따로 받는다. */
async function sessionWithKey(keyHex: string): Promise<Session> {
  const c = claims();
  return { claims: c, value: await seal(keyHex, "jt-session", c), csrf: randomHex(16) };
}

/**
 * 메서드 사례의 요청 — 유효 꼴 세션 쿠키 + 맞는 x-csrf-token(라우트가 읽지 않아도 싣는다 — 「실어도 404」).
 * callback 행은 여기에 그 키로 봉인한 유효 pkce 쿠키 + code + 맞는 state 질의를 더 싣는다(설계 D9 gw-m-1).
 */
async function methodRequest(route: MethodRoute, method: string, keyHex: string): Promise<Request> {
  const s = await sessionWithKey(keyHex);
  if (route !== "callback") return post(ROUTE_PATH[route], { cookie: cookieOf(s), csrf: s.csrf }, method);
  const state = fake("state");
  const pkce = await seal(keyHex, "jt-pkce", { state, verifier: b64url(randomBytes(32)), return_to: "/ko", created_at: T0S });
  const query = new URLSearchParams({ code: fake("code"), state });
  return post(`${ROUTE_PATH.callback}?${query.toString()}`, { cookie: cookieOf(s, [[PKCE_COOKIE, pkce]]), csrf: s.csrf }, method);
}

/** gw-m-1 행: [<라우트> <메서드>, 라우트, 메서드] — 표준 일곱 가운데 계약 메서드 밖 여섯 */
const OUTSIDE_ROWS: Array<[string, MethodRoute, string]> = METHOD_ROUTES.flatMap(({ route, contract }) =>
  STANDARD_METHODS.filter((method) => method !== contract).map((method): [string, MethodRoute, string] => [`${route} ${method}`, route, method]),
);

describe("메서드 판정 — 계약 행 밖 표준 메서드는 404 not_found(Q5 d · C-19 k · 설계 D4-9 머리)", () => {
  it.each(OUTSIDE_ROWS)(
    "gw-m-1 [%s] 유효 설정 · 유효 세션 · 맞는 CSRF를 실어도 404 not_found · body 꼴(Set-Cookie 0 · x-end-session-url 0 · location 0) · 상류 0 · 로그 1줄",
    async (_l, route, method) => {
      const ctx = await setup();
      standard(ctx);
      const request = await methodRequest(route, method, keyOf(ctx));
      expect(request.method, "시험 입력 대조(요청 메서드)").toBe(method);
      expect(request.headers.has("cookie") && request.headers.has("x-csrf-token"), "시험 입력 대조(세션 쿠키 · CSRF 헤더)").toBe(true);
      const out = await run(ctx, route, request);
      expect(out.status, "status 404").toBe(404);
      if (method === "HEAD") {
        expect(out.res.headers.get("x-request-id")).toMatch(UUID_V4);
        expect(out.res.headers.get("cache-control")).toBe("no-store");
        expect(out.res.headers.get("x-content-type-options")).toBe("nosniff");
      } else {
        expectProblem(out, 404, "not-found", ROUTE_PATH[route]);
        assertResponseHeaders(route, "body", out.res);
      }
      expect(out.cookies.length, "Set-Cookie 0").toBe(0);
      expect(out.res.headers.has("x-end-session-url"), "x-end-session-url 0").toBe(false);
      expect(out.res.headers.has("location"), "location 0").toBe(false);
      expect(ctx.up.calls.length, "상류 0").toBe(0);
      expectLog(out, route, null, null);
    },
  );

  it.each(METHOD_ROUTES.map((row): [MethodRoute, MethodRow] => [row.route, row]))(
    "gw-m-2 [%s] 양성 짝 — 같은 요청을 계약 메서드로 보내면 라우트가 동작한다(404가 아니다)",
    async (route, row) => {
      const ctx = await setup();
      standard(ctx);
      ctx.up.on("token-code", codeTokens(ctx, idClaims(ctx)).reply); // callback 행의 코드 교환(표준 상류에는 token-code가 없다)
      const out = await run(ctx, route, await methodRequest(route, row.contract, keyOf(ctx)));
      expect(out.status, "계약 메서드의 기대 상태").toBe(row.positive.status);
      assertResponseHeaders(route, row.positive.outcome, out.res, { endSession: row.positive.endSession === true });
    },
  );

  it.each(METHOD_ROUTES.map((row): [MethodRoute, MethodRow] => [row.route, row]))(
    "gw-m-3 [%s] 설정 무효({})에서도 메서드 판정이 먼저 — 계약 밖 메서드 → 404(503 아님) · 상류 0 · 대조: 계약 메서드는 503",
    async (route, row) => {
      const ctx = await setup({ env: {} });
      standard(ctx);
      expect(validateEnv(ctx.env).length, "설정 무효 — 일곱 이름 모두").toBe(7);
      const request = await methodRequest(route, row.other, randomHex(32));
      if (route === "callback") {
        expect(request.headers.get("cookie")?.includes(`${PKCE_COOKIE}=`), "시험 입력 대조(유효 꼴 pkce 쿠키)").toBe(true);
      }
      const out = await run(ctx, route, request);
      expectProblem(out, 404, "not-found", ROUTE_PATH[route]);
      assertResponseHeaders(route, "body", out.res); // callback 행 — pkce 쿠키를 실어도 Set-Cookie 0(pkce 삭제 0)
      expect(ctx.up.calls.length, "상류 0").toBe(0);
      expectLog(out, route, null, null);
      const control = await run(ctx, route, await methodRequest(route, row.contract, randomHex(32)));
      expectProblem(control, 503, "upstream-unavailable", ROUTE_PATH[route]);
      // 대조의 헤더 꼴 — callback은 계약 메서드 요청이라 설정 무효 503에도 pkce를 지운다(계약 :53) · logout은 세션 · CSRF · 본문 검사를
      // 통과한 설정 무효라 두 쿠키를 지운다(계약 :52 — 종료 설정도 무효({})라 x-end-session-url 0)
      assertResponseHeaders(route, row.misconfigured, control.res);
      expect(ctx.up.calls.length, "대조도 상류 0").toBe(0);
    },
  );
});

// ── 요청 origin(C-14 — 요청 URL만 · 요청 헤더 0) ───────────────────────────────────────────────────────────

/** 적대 origin 헤더 여섯 — 요청 URL의 origin(SITE)과 다른 호스트(RFC 2606 .invalid)를 가리킨다. 비밀 값이 아니다. */
function hostileOriginHeaders(): Array<[string, string]> {
  const host = new URL(EVIL_ORIGIN).host;
  return [
    ["origin", EVIL_ORIGIN],
    ["referer", `${EVIL_ORIGIN}/ko`],
    ["x-forwarded-host", host],
    ["x-forwarded-proto", "http"],
    ["host", host],
    ["forwarded", `host=${host};proto=http`],
  ];
}

describe("요청 origin — login · callback은 요청 URL의 origin만 쓴다(C-14 · 계약 :15 · :39 · :40)", () => {
  it("gw-or-1 login — 적대 origin 헤더 여섯을 실어도 redirect_uri = 요청 URL origin + /api/auth/callback · Location에 적대 호스트 0", async () => {
    const ctx = await setup();
    const headers = hostileOriginHeaders();
    const request = get(`/api/auth/login?return_to=${encodeURIComponent("/ko")}`, { headers });
    for (const [name] of headers) {
      expect(request.headers.has(name), `시험 입력 대조(요청 헤더 ${name})`).toBe(true);
    }
    const out = await run(ctx, "login", request);
    expect(out.status, "login 302").toBe(302);
    const cookies = assertResponseHeaders("login", "login-302", out.res);
    const location = out.res.headers.get("location") ?? "";
    const loc = new URL(location);
    expect(`${loc.origin}${loc.pathname}`).toBe(AUTHORIZE_URL);
    expect(loc.searchParams.get("redirect_uri")).toBe(`${SITE}/api/auth/callback`);
    expect(location.includes(new URL(EVIL_ORIGIN).host), "Location에 적대 호스트 0").toBe(false);
    const sealed = await unseal(keyOf(ctx), cookieNamed(cookies, PKCE_COOKIE)?.value as string);
    expect(sealed.payload.return_to, "봉인 return_to는 요청 origin 기준 해석").toBe("/ko");
    expect(ctx.up.calls.length, "상류 0").toBe(0);
    expectLog(out, "login", null, null);
  });

  it.each([
    ["적대 origin", `${EVIL_ORIGIN}/ko`, true],
    ["요청 origin", `${SITE}/ko`, false],
  ] as Array<[string, string, boolean]>)(
    "gw-or-3 [%s] return_to = 그 origin의 절대 URL → 400 invalid_return_to · pkce 0 · 상류 0 · 대조: 같은 헤더의 상대 경로 /ko는 302",
    async (_l, absolute, hostile) => {
      const ctx = await setup();
      const headers = hostile ? hostileOriginHeaders() : [];
      const out = await run(ctx, "login", get(`/api/auth/login?return_to=${encodeURIComponent(absolute)}`, { headers }));
      expectProblem(out, 400, "invalid-return-to", "/api/auth/login");
      assertResponseHeaders("login", "body", out.res);
      expect(ctx.up.calls.length, "상류 0").toBe(0);
      expectLog(out, "login", null, null);
      const relative = await run(ctx, "login", get(`/api/auth/login?return_to=${encodeURIComponent("/ko")}`, { headers }));
      expect(relative.status, "대조: 같은 헤더의 상대 경로는 받는다").toBe(302);
      assertResponseHeaders("login", "login-302", relative.res);
    },
  );

  it("gw-or-2 callback — 적대 origin 헤더 여섯을 실어도 코드 교환 form redirect_uri = 요청 URL origin + /api/auth/callback · 302 Location = 봉인 값", async () => {
    const ctx = await setup();
    ctx.up.on("token-code", codeTokens(ctx, idClaims(ctx)).reply);
    const pkce = await sealPkce(ctx, { return_to: "/ko/notes?x=1#y" });
    const headers = hostileOriginHeaders();
    const query = new URLSearchParams({ code: fake("code"), state: pkce.state });
    const request = get(`/api/auth/callback?${query.toString()}`, { cookie: cookieHeader([[PKCE_COOKIE, pkce.value]]), headers });
    for (const [name] of headers) {
      expect(request.headers.has(name), `시험 입력 대조(요청 헤더 ${name})`).toBe(true);
    }
    const out = await run(ctx, "callback", request);
    expect(out.status, "callback 302").toBe(302);
    assertResponseHeaders("callback", "callback-302", out.res, { location: "/ko/notes?x=1#y" });
    expect(ctx.up.kinds(), "토큰 호출 1").toEqual(["token-code"]);
    const [exchange] = ctx.up.ofKind("token-code");
    expect(exchange.form?.get("redirect_uri"), "코드 교환 redirect_uri = 요청 URL origin + 콜백 경로").toBe(`${SITE}/api/auth/callback`);
    expect(exchange.body.includes(new URL(EVIL_ORIGIN).host), "코드 교환 본문에 적대 호스트 0").toBe(false);
    expectLog(out, "callback", "authentik", null);
  });
});

// ── callback — 코드 교환 4xx · 질의 꼴 · 토큰 응답 · ID 토큰(계약 :40 · Q5 a · b · C-19 r · 설계 D4-9) ────────────────────

describe("callback — 코드 교환 4xx · 질의 꼴 · 토큰 응답 · ID 토큰(계약 :40 · Q5 a · b · C-19 r · 설계 D4-9)", () => {
  it("gw-cb-1 코드 교환 400 invalid_grant → 400 invalid_state · callback-error 꼴(pkce 삭제 · 세션 쿠키 0) · 토큰 호출 1 · 로그 (callback, authentik, null) · warn", async () => {
    const ctx = await setup();
    const pkce = await sealPkce(ctx);
    ctx.up.on("token-code", json(400, { error: "invalid_grant", error_description: fake("upstream-description") }));
    const out = await run(ctx, "callback", callbackReq(fake("code"), pkce.state, pkce.value));
    expectProblem(out, 400, "invalid-state", ROUTE_PATH.callback);
    assertResponseHeaders("callback", "callback-error", out.res);
    expect(ctx.up.kinds(), "토큰 호출 1").toEqual(["token-code"]);
    expectLog(out, "callback", "authentik", null);
    expect(out.log.level, "4xx → warn").toBe("warn");
  });

  it.each([
    ["400 invalid_request", () => json(400, { error: "invalid_request" })],
    ["400 JSON 아닌 본문", () => html(400)],
    ["401 invalid_client", () => json(401, { error: "invalid_client" })],
    ["403", () => json(403, { error: "access_denied" })],
    ["404", () => html(404)],
    ["429", () => json(429, { error: "slow_down" })],
    ["401 + invalid_grant", () => json(401, { error: "invalid_grant" })],
    ["403 + invalid_grant", () => json(403, { error: "invalid_grant" })],
    ["400 + 대문자 error", () => json(400, { error: "INVALID_GRANT" })],
    ["400 + 배열 error", () => json(400, { error: ["invalid_grant"] })],
  ] as Array<[string, () => Reply]>)(
    "gw-cb-2 [%s] 코드 교환 그 밖의 4xx → 503 upstream_unavailable · callback-error 꼴 · 세션 쿠키 0(400 invalid_state는 상태 400 이고 error가 글자 그대로 invalid_grant일 때뿐)",
    async (_l, reply) => {
      const ctx = await setup();
      const pkce = await sealPkce(ctx);
      ctx.up.on("token-code", reply());
      const out = await run(ctx, "callback", callbackReq(fake("code"), pkce.state, pkce.value));
      expectProblem(out, 503, "upstream-unavailable", ROUTE_PATH.callback);
      assertResponseHeaders("callback", "callback-error", out.res);
      expect(ctx.up.kinds(), "토큰 호출 1").toEqual(["token-code"]);
      expectLog(out, "callback", "authentik", null);
    },
  );

  it.each([
    ["code 있음", true],
    ["code 없음", false],
  ] as Array<[string, boolean]>)(
    "gw-cb-3 [%s] 질의 error= → 유효 pkce · 맞는 state여도 400 invalid_state · 토큰 호출 0 · pkce 삭제 · 대조: error 없이 code를 실으면 302",
    async (_l, withCode) => {
      const ctx = await setup();
      ctx.up.on("token-code", codeTokens(ctx, idClaims(ctx)).reply);
      const pkce = await sealPkce(ctx);
      const code = fake("code");
      const request = callbackReq(withCode ? code : null, pkce.state, pkce.value, "&error=access_denied");
      expect(new URL(request.url).searchParams.has("error"), "시험 입력 대조(error 질의)").toBe(true);
      const out = await run(ctx, "callback", request);
      expectProblem(out, 400, "invalid-state", ROUTE_PATH.callback);
      assertResponseHeaders("callback", "callback-error", out.res);
      expect(ctx.up.calls.length, "토큰 호출 0").toBe(0);
      expectLog(out, "callback", null, null);
      const control = await run(ctx, "callback", callbackReq(code, pkce.state, pkce.value));
      expect(control.status, "대조: error 없이 code를 실은 같은 pkce · state는 코드 교환 뒤 302").toBe(302);
    },
  );

  it.each([
    ["없음", (p: Pkce) => callbackReq(null, p.state, p.value)],
    ["빈 값", (p: Pkce) => callbackReq("", p.state, p.value)],
    ["둘", (p: Pkce) => callbackReq(fake("code"), p.state, p.value, `&code=${fake("code")}`)],
  ] as Array<[string, (p: Pkce) => Request]>)(
    "gw-cb-4 [code %s] code가 정확히 하나의 비지 않은 값이 아님 → 400 invalid_state · 토큰 호출 0 · pkce 삭제",
    async (_l, build) => {
      const ctx = await setup();
      ctx.up.on("token-code", codeTokens(ctx, idClaims(ctx)).reply);
      const pkce = await sealPkce(ctx);
      const request = build(pkce);
      const codes = new URL(request.url).searchParams.getAll("code");
      expect(codes.length !== 1 || codes[0] === "", "시험 입력 대조(code 꼴 밖)").toBe(true);
      const out = await run(ctx, "callback", request);
      expectProblem(out, 400, "invalid-state", ROUTE_PATH.callback);
      assertResponseHeaders("callback", "callback-error", out.res);
      expect(ctx.up.calls.length, "토큰 호출 0").toBe(0);
      expectLog(out, "callback", null, null);
    },
  );

  it.each([
    ["같은 값", (p: Pkce) => p.state],
    ["다른 값", () => fake("state")],
  ] as Array<[string, (p: Pkce) => string]>)(
    "gw-cb-5 [state 둘 — %s] → 400 invalid_state · 토큰 호출 0 · pkce 삭제",
    async (_l, second) => {
      const ctx = await setup();
      ctx.up.on("token-code", codeTokens(ctx, idClaims(ctx)).reply);
      const pkce = await sealPkce(ctx);
      const request = callbackReq(fake("code"), pkce.state, pkce.value, `&state=${encodeURIComponent(second(pkce))}`);
      expect(new URL(request.url).searchParams.getAll("state").length, "시험 입력 대조(state 둘)").toBe(2);
      const out = await run(ctx, "callback", request);
      expectProblem(out, 400, "invalid-state", ROUTE_PATH.callback);
      assertResponseHeaders("callback", "callback-error", out.res);
      expect(ctx.up.calls.length, "토큰 호출 0").toBe(0);
      expectLog(out, "callback", null, null);
    },
  );

  it.each([
    ["없음", undefined],
    ["빈 문자열", ""],
    ["숫자", 12345],
  ] as Array<[string, unknown]>)(
    "gw-cb-6 [refresh_token %s] 코드 교환 200인데 refresh_token이 비지 않은 문자열이 아님 → 503 upstream_unavailable · 세션 쿠키 0 · pkce 삭제 · 대조: 유효 refresh_token은 302",
    async (_l, refresh) => {
      const ctx = await setup();
      const pkce = await sealPkce(ctx);
      const body: Record<string, unknown> = { access_token: fake("at"), id_token: fakeJwt(idClaims(ctx)), token_type: "Bearer", expires_in: 300 };
      if (refresh !== undefined) body.refresh_token = refresh;
      ctx.up.on("token-code", [json(200, body), json(200, { ...body, refresh_token: fake("rt") })]);
      const out = await run(ctx, "callback", callbackReq(fake("code"), pkce.state, pkce.value));
      expectProblem(out, 503, "upstream-unavailable", ROUTE_PATH.callback);
      assertResponseHeaders("callback", "callback-error", out.res);
      expect(ctx.up.kinds(), "토큰 호출 1").toEqual(["token-code"]);
      expectLog(out, "callback", "authentik", null);
      const control = await run(ctx, "callback", callbackReq(fake("code"), pkce.state, pkce.value));
      expect(control.status, "대조: 같은 본문에 유효 refresh_token이면 302").toBe(302);
      assertResponseHeaders("callback", "callback-302", control.res, { location: "/ko" });
    },
  );

  it.each([
    ["숫자", 12345],
    ["객체", { value: "x" }],
    ["null", null],
    ["빈 문자열", ""],
  ] as Array<[string, unknown]>)(
    "gw-cb-7 [email · name %s] ID 토큰 email · name이 비지 않은 문자열이 아니면 → 302(로그인 성공) · 세션 평문에 그 키 0 · 나머지 키 정확",
    async (_l, value) => {
      const ctx = await setup();
      const pkce = await sealPkce(ctx);
      const id = idClaims(ctx, { email: value, name: value });
      const { tokens, reply } = codeTokens(ctx, id);
      ctx.up.on("token-code", reply);
      const out = await run(ctx, "callback", callbackReq(fake("code"), pkce.state, pkce.value));
      expect(out.status, "로그인 성공 302").toBe(302);
      const cookies = assertResponseHeaders("callback", "callback-302", out.res, { location: "/ko" });
      const session = await unseal(keyOf(ctx), cookieNamed(cookies, SESSION_COOKIE)?.value as string);
      expect(Object.keys(session.payload).sort(), "세션 평문 키 정확 5(email · name 0)").toEqual(["issued_at", "refresh_token", "sid", "sub", "tenant_id"]);
      expect(session.payload).toEqual({
        refresh_token: tokens.refresh,
        sub: id.sub,
        sid: id.sid,
        tenant_id: id.tenant_id,
        issued_at: id.iat,
      });
    },
  );

  it.each([
    ["client id를 담은 배열", (clientId: string) => [fake("other-audience"), clientId], 302],
    ["client id 없는 배열", () => [fake("other-audience"), fake("another-audience")], 503],
    ["빈 배열", () => [], 503],
    ["숫자", () => 12345, 503],
    ["client id와 숫자를 담은 배열(문자열 배열 아님)", (clientId: string) => [clientId, 12345], 503],
  ] as Array<[string, (clientId: string) => unknown, number]>)(
    "gw-cb-8 [aud %s] ID 토큰 aud(문자열 또는 문자열 배열) ∋ WEB_BFF_CLIENT_ID일 때만 302 · 그 밖 503 · 세션 쿠키 0",
    async (_l, aud, status) => {
      const ctx = await setup();
      const pkce = await sealPkce(ctx);
      const id = idClaims(ctx, { aud: aud(ctx.env.WEB_BFF_CLIENT_ID as string) });
      ctx.up.on("token-code", codeTokens(ctx, id).reply);
      const out = await run(ctx, "callback", callbackReq(fake("code"), pkce.state, pkce.value));
      if (status === 302) {
        expect(out.status, "aud 배열이 client id를 담으면 302").toBe(302);
        const cookies = assertResponseHeaders("callback", "callback-302", out.res, { location: "/ko" });
        const session = await unseal(keyOf(ctx), cookieNamed(cookies, SESSION_COOKIE)?.value as string);
        expect(session.payload.sub === id.sub, "세션 평문 sub = ID 토큰 sub").toBe(true);
      } else {
        expectProblem(out, 503, "upstream-unavailable", ROUTE_PATH.callback);
        assertResponseHeaders("callback", "callback-error", out.res);
      }
      expect(ctx.up.kinds(), "토큰 호출 1").toEqual(["token-code"]);
      expectLog(out, "callback", "authentik", null);
    },
  );
});

// ── 폐기 확인 캐시(C-19 s — 계약 :78 「결과(active · inactive 판정 모두)를 2 s 캐시」 · :89) ──────────────────────────

describe("폐기 확인 캐시 — inactive 판정도 2 s 저장한다(C-19 s · 계약 :78 · :89 · 설계 D4-8)", () => {
  it("gw-ca-1 inactive 뒤 2 s 안의 같은 세션 재요청 → 확인 호출 1 그대로 · RFC 7009 2 · 401 + 두 쿠키 삭제 / 2000 ms 뒤 → 확인 2", async () => {
    const ctx = await setup();
    standard(ctx);
    ctx.up.on("check", json(200, { active: false }));
    const s = await mintSession(ctx);

    const first = await run(ctx, "session", sessionReq(s));
    expectProblem(first, 401, "session-revoked", ROUTE_PATH.session);
    assertResponseHeaders("session", "session-deleted", first.res);
    expect(ctx.up.kinds(), "첫 요청 = 확인 → RFC 7009").toEqual(["check", "rfc7009"]);
    expectLog(first, "session", "authentik", null);

    ctx.clock.t = T0 + 1999;
    const cached = await run(ctx, "session", sessionReq(s));
    expectProblem(cached, 401, "session-revoked", ROUTE_PATH.session);
    assertResponseHeaders("session", "session-deleted", cached.res);
    expect(ctx.up.count("check"), "2 s 안 — inactive 판정이 적중해 확인 호출 1 그대로").toBe(1);
    expect(ctx.up.count("rfc7009"), "inactive 응답마다 RFC 7009 — 2").toBe(2);
    expect(ctx.up.ofKind("rfc7009")[1].form?.get("token") === s.claims.refresh_token, "적중 갈래도 쿠키의 refresh 토큰을 폐기한다").toBe(true);
    expectLog(cached, "session", "authentik", null);

    ctx.clock.t = T0 + 2000;
    const expired = await run(ctx, "session", sessionReq(s));
    expectProblem(expired, 401, "session-revoked", ROUTE_PATH.session);
    assertResponseHeaders("session", "session-deleted", expired.res);
    expect(ctx.up.count("check"), "2000 ms 뒤 — 다시 확인").toBe(2);
    expect(ctx.up.kinds()).toEqual(["check", "rfc7009", "rfc7009", "check", "rfc7009"]);
  });
});

// ── /api/health — checks 정화 · 상류 미디어 타입(C-19 q — 계약 :44) ──────────────────────────────────────────────

/** 상류 /health 본문(identity-admin 상세 꼴) — 사례마다 checks만 바꾼다(undefined면 키를 두지 않는다) */
function healthBody(checks: unknown): Record<string, unknown> {
  const body: Record<string, unknown> = { status: "ok", version: "1.0.0", git_sha: randomHex(20) };
  if (checks !== undefined) body.checks = checks;
  return body;
}

describe("/api/health — checks 정화 · 상류 미디어 타입(C-19 q · 계약 :44)", () => {
  it.each([
    ["없음", undefined],
    ["배열", [{ status: "ok", latency_ms: 1 }]],
    ["문자열", "db ok"],
  ] as Array<[string, unknown]>)(
    "gw-he-1 [checks %s] 상류 checks가 객체가 아님 → 200 · checks = {} · 본문 키 정확 넷",
    async (_l, checks) => {
      const ctx = await setup();
      ctx.up.on("health", json(200, healthBody(checks)));
      const out = await run(ctx, "health", get(ROUTE_PATH.health));
      expect(out.status, "health 200").toBe(200);
      assertResponseHeaders("health", "body", out.res);
      expect(Object.keys(out.body ?? {}).sort(), "본문 키 정확 넷").toEqual(["checks", "status", "upstream", "upstream_ms"]);
      expect(out.body.status).toBe("ok");
      expect(out.body.upstream).toBe("identity-admin");
      expect(Number.isInteger(out.body.upstream_ms) && out.body.upstream_ms >= 0, "upstream_ms 0 이상 정수").toBe(true);
      expect(out.body.checks, "checks = {}").toEqual({});
      expect(ctx.up.kinds()).toEqual(["health"]);
      expectLog(out, "health", "identity-admin", null);
    },
  );

  it("gw-he-2 항목 꼴 — status가 ok · fail 밖 · latency_ms가 문자열 · 음수 · 없음 · 항목이 객체가 아님 → 그 항목만 빠지고 나머지는 status · latency_ms만 남는다", async () => {
    const ctx = await setup();
    const leak = fake("check-extra-field");
    ctx.up.on(
      "health",
      json(
        200,
        healthBody({
          db: { status: "ok", latency_ms: 3, detail: leak },
          dragonfly: { status: "fail", latency_ms: 0 },
          kafka_producer: { status: "ok", latency_ms: 2.5 },
          queue: { status: "degraded", latency_ms: 1 },
          search: { status: "ok", latency_ms: "4" },
          storage: { status: "fail", latency_ms: -1 },
          ledger: { status: "ok" },
          mailer: "ok",
          cache: null,
        }),
      ),
    );
    const out = await run(ctx, "health", get(ROUTE_PATH.health));
    expect(out.status, "health 200").toBe(200);
    assertResponseHeaders("health", "body", out.res);
    expect(out.body.checks, "꼴 밖 항목만 빠진다").toEqual({
      db: { status: "ok", latency_ms: 3 },
      dragonfly: { status: "fail", latency_ms: 0 },
      kafka_producer: { status: "ok", latency_ms: 2.5 },
    });
    expectNoNeedles(ctx, [out], { "check extra field": leak });
    expectLog(out, "health", "identity-admin", null);
  });

  it("gw-he-3 상류 200 text/plain(본문은 유효 JSON) → 503 upstream_unavailable · 대조: 같은 본문을 application/json으로 받으면 200", async () => {
    const ctx = await setup();
    const body = JSON.stringify(healthBody({ db: { status: "ok", latency_ms: 3 } }));
    ctx.up.on("health", [raw(200, body, "text/plain"), raw(200, body, "application/json")]);
    const out = await run(ctx, "health", get(ROUTE_PATH.health));
    expectProblem(out, 503, "upstream-unavailable", ROUTE_PATH.health);
    assertResponseHeaders("health", "body", out.res);
    expect(ctx.up.kinds(), "호출 1").toEqual(["health"]);
    expectLog(out, "health", "identity-admin", null);

    const control = await run(ctx, "health", get(ROUTE_PATH.health));
    expect(control.status, "대조: 같은 본문 · application/json → 200").toBe(200);
    expect(control.body.checks).toEqual({ db: { status: "ok", latency_ms: 3 } });
  });

  it("gw-hc-1 [checks null] 상류 checks가 null(객체 아님) → 200 · checks = {} · 본문 키 정확 넷 · 호출 [health]", async () => {
    const ctx = await setup();
    const body = healthBody(null);
    expect(Object.hasOwn(body, "checks") && body.checks === null, "시험 입력 대조(checks 키가 있고 값이 null)").toBe(true);
    ctx.up.on("health", json(200, body));
    const out = await run(ctx, "health", get(ROUTE_PATH.health));
    expect(out.status, "health 200").toBe(200);
    assertResponseHeaders("health", "body", out.res);
    expect(Object.keys(out.body ?? {}).sort(), "본문 키 정확 넷").toEqual(["checks", "status", "upstream", "upstream_ms"]);
    expect(out.body.checks, "checks = {}").toEqual({});
    expect(ctx.up.kinds()).toEqual(["health"]);
    expectLog(out, "health", "identity-admin", null);
  });
});

// ── 교환 캐시 — inactive 판정은 그 세션의 교환 항목을 지운다(설계 D4-8 · 조각 ④가 미룬 것) ─────────────────────────

describe("교환 캐시 — session · refresh · proxy의 inactive 판정은 그 세션의 교환 항목을 지운다(설계 D4-8 · 계약 :33 · :78)", () => {
  it.each([
    ["session", (s: Session) => sessionReq(s), ROUTE_PATH.session],
    ["refresh", (s: Session) => refreshReq(s), ROUTE_PATH.refresh],
    ["proxy", (s: Session) => proxyReq(s), PROXY_ME],
  ] as Array<["session" | "refresh" | "proxy", (s: Session) => Request, string]>)(
    "gw-ca-2 [%s] inactive → 401 + 두 쿠키 삭제 뒤 그 세션의 교환 캐시 항목이 없다 — 확인이 다시 active여도 교환 캐시 적중 0(refresh → 교환을 다시 한다) · 대조: inactive 전에는 적중",
    async (route, build, instance) => {
      const ctx = await setup();
      standard(ctx);
      let s = await mintSession(ctx);
      const first = await run(ctx, "proxy", proxyReq(s));
      expect(first.status, "교환 캐시에 그 세션 항목을 둔다").toBe(200);
      s = follow(s, first);

      ctx.clock.t = T0 + 2000;
      const hit = await run(ctx, "proxy", proxyReq(s));
      expect(hit.status).toBe(200);
      expectLog(hit, "proxy", "identity-admin", "cache_hit"); // 대조(공허 방지): 확인 캐시가 지난 뒤에도 교환 캐시는 적중한다

      ctx.up.on("check", json(200, { active: false }));
      ctx.clock.t = T0 + 4000;
      const revoked = await run(ctx, route, build(s));
      expectProblem(revoked, 401, "session-revoked", instance);
      assertResponseHeaders(route, "session-deleted", revoked.res);

      // 폐기는 되돌아가지 않는다 — 확인이 다시 active가 되는 이 꼴이 비움을 밖에서 보는 유일한 길이다(inactive 판정은 2 s 캐시).
      ctx.up.on("check", json(200, { active: true }));
      ctx.clock.t = T0 + 6000;
      const before = ctx.up.calls.length;
      const again = await run(ctx, "proxy", proxyReq(s));
      expect(again.status).toBe(200);
      expect(ctx.up.kinds().slice(before), "교환 캐시 미스 — 확인 → refresh → 교환 → pod").toEqual([
        "check",
        "token-refresh",
        "token-exchange",
        "pod",
      ]);
      expectLog(again, "proxy", "identity-admin", "exchanged");
    },
  );
});

// ── 프록시 · refresh — 내부 refresh 실패 · 상류 시간 초과(Q5 c · 계약 :45 · :80 · :87 · 설계 D4-9) ─────────────────────

describe("프록시 · refresh — 내부 refresh 실패 · 상류 시간 초과(Q5 c · 계약 :45 · :80 · :87 · 설계 D4-9)", () => {
  it.each([
    ["400 invalid_grant", () => json(400, { error: "invalid_grant" })],
    ["400 invalid_request", () => json(400, { error: "invalid_request" })],
    ["401", () => json(401, { error: "invalid_client" })],
    ["500", () => html(500)],
    ["302", () => empty(302)],
    ["fetch TypeError", () => throwsTypeError(fake("refresh-transport-failure"))],
  ] as Array<[string, () => Reply]>)(
    "gw-px-1 [%s] 프록시 내부 refresh 실패 → 503 upstream_unavailable · body 꼴(Set-Cookie 0 — 쿠키 유지 · invalid_grant도 삭제 0) · 호출 [check, token-refresh](교환 0 · pod 0) · 로그 (proxy, authentik, null)",
    async (_l, reply) => {
      const ctx = await setup();
      standard(ctx);
      ctx.up.on("token-refresh", reply());
      const s = await mintSession(ctx);
      const out = await run(ctx, "proxy", proxyReq(s));
      expectProblem(out, 503, "upstream-unavailable", PROXY_ME);
      assertResponseHeaders("proxy", "body", out.res);
      expect(ctx.up.kinds(), "호출 = 확인 → refresh(교환 0 · pod 0)").toEqual(["check", "token-refresh"]);
      expectLog(out, "proxy", "authentik", null);
    },
  );

  it.each([
    ["매달림", HANG],
    ["헤더 뒤 본문 정지", stall(200, "application/json", '{"access_token":')],
  ] as Array<[string, Reply]>)(
    "gw-px-2 [%s] 프록시 내부 refresh 시간 초과 → 2999 ms 미결 · 3000 ms에 503 upstream_unavailable · body 꼴(Set-Cookie 0) · 호출 [check, token-refresh](재시도 0) · abort",
    async (_l, reply) => {
      const ctx = await setup();
      standard(ctx);
      ctx.up.on("token-refresh", reply);
      const s = await mintSession(ctx);
      const out = await expectTimeoutAt3s(ctx, "token-refresh", () => run(ctx, "proxy", proxyReq(s)));
      expect(ctx.up.count("token-refresh"), "refresh 호출 1(재시도 0)").toBe(1);
      expectProblem(out, 503, "upstream-unavailable", PROXY_ME);
      assertResponseHeaders("proxy", "body", out.res);
      expect(ctx.up.kinds()).toEqual(["check", "token-refresh"]);
      expectLog(out, "proxy", "authentik", null);
    },
  );

  // 매달림 사례가 없던 확인 호출(〔브리프 §2-5 4〕) — 행은 라우트마다 더한다(⑤ proxy · refresh · ⑥ logout).
  // 행: [라우트, 요청, instance, 응답 헤더 꼴, 호출 종류, 로그 upstream] — logout은 확인 503에서 RFC 7009만 시도하고 두 쿠키를 지운다(계약 :41).
  it.each([
    ["proxy", (s: Session) => proxyReq(s), PROXY_ME, "body", ["check"], "identity-admin"],
    ["refresh", (s: Session) => refreshReq(s), ROUTE_PATH.refresh, "body", ["check"], "identity-admin"],
    ["logout", (s: Session) => logoutReq(s), ROUTE_PATH.logout, "logout-deleted", ["check", "rfc7009"], "authentik"],
  ] as Array<["proxy" | "refresh" | "logout", (s: Session) => Request, string, Outcome, string[], string]>)(
    "gw-px-3 [%s] check — 매달린 폐기 확인 → 2999 ms 미결 · 3000 ms에 503 upstream_unavailable · proxy · refresh = Set-Cookie 0(쿠키 유지) · 호출 [check](refresh · 교환 0) / logout = 호출 [check, rfc7009](쿠키의 refresh) · 두 쿠키 삭제 + x-end-session-url",
    async (route, build, instance, outcome, kinds, upstream) => {
      const ctx = await setup();
      standard(ctx);
      ctx.up.on("check", HANG);
      const s = await mintSession(ctx);
      const out = await expectTimeoutAt3s(ctx, "check", () => run(ctx, route, build(s)));
      expectProblem(out, 503, "upstream-unavailable", instance);
      assertResponseHeaders(route, outcome, out.res, { endSession: route === "logout" });
      if (route === "logout") {
        expectEndSession(ctx, out.res);
        expect(ctx.up.ofKind("rfc7009")[0]?.form?.get("token") === s.claims.refresh_token, "RFC 7009 = 쿠키의 refresh 토큰").toBe(true);
      }
      expect(ctx.up.kinds()).toEqual(kinds);
      expectLog(out, route, upstream, null);
    },
  );
});

// ── 상류 호출기 — 본문 판독은 호출기 자신의 abort와 함께 끝난다(C-8 ③ · 계약 :87 · VD-T092-6 — 조각 ⑥+ 보강 K-1) ───────────────

/**
 * 본문 abort 사례의 시간 제한(ms) — 가짜 타이머라 실제로는 수십 ms에 끝난다. 경주가 없으면 하네스의 「3000 ms에 답했다」 단언이 먼저 실패하고,
 * 그래도 매달리면 이 제한이 짧게 끊는다(가짜 상류 waitFor 예산 2000 ms보다는 길게 둔다 — 그 메시지가 먼저 보이게).
 */
const BODY_ABORT_TIMEOUT_MS = 3000;

/**
 * 끝나지 않는 pod 본문의 원천 — 머리 조각 하나를 보낸 뒤 더 보내지도 닫지도 않는다. abort 신호를 모르고(듣지 않는다) 취소도 오류 없이 받는다
 * (cancel 처리기 없음 = 오류 0) — 「런타임이 abort로 본문 읽기를 끊지 않는」 꼴(설계 C-8 ③)이다. 승인 가짜 상류의 stall은 abort에서 스트림
 * 오류를 내므로 이 꼴을 만들지 못한다 — 사례가 setup({ wrapFetch })로 deps.fetch를 감싸 만든다(승인 도우미 수정 0).
 */
function endlessBody(prefix: string): ReadableStream<Uint8Array> {
  return new ReadableStream<Uint8Array>({
    start(controller) {
      controller.enqueue(new TextEncoder().encode(prefix));
    },
  });
}

describe("상류 호출기 — 본문 판독은 호출기 자신의 abort와 함께 끝난다(C-8 ③ · 계약 :87 — 런타임이 abort로 본문을 끊지 않아도 3 s)", () => {
  it(
    "gw-to-1 [pod 본문 abort 무시] 교환이 성공한 프록시 요청 · pod가 200 application/json 헤더 뒤 본문을 끝내지 않는다(abort를 듣지 않고 취소에도 오류 0) → 2999 ms 미결 · 3000 ms에 503 upstream_unavailable · rotated 꼴(회전 쿠키) · 호출 [check, token-refresh, token-exchange, pod] · 로그 (proxy, identity-admin, exchanged) · reject 0",
    async () => {
      // 같은 원천을 둘로 나눠(tee) 한 가지를 gateway에 주고 남은 가지(목격 가지)로 원천의 상태를 본다. gateway가 자기 가지를 취소해도 원천은
      // 열린 채다(두 가지가 모두 취소돼야 원천이 닫힌다) — 그래서 gateway 쪽 취소 promise는 끝에 목격 가지를 닫을 때까지 끝나지 않는다(취소를
      // 기다리는 구현은 3000 ms에 끝나지 못한다).
      const seen: { witness?: ReadableStreamDefaultReader<Uint8Array> } = {};
      const ctx = await setup({
        wrapFetch: (inner) => async (request) => {
          const res = await inner(request); // 가짜 상류가 호출을 기록한다(C8 헤더 이름 · redirect manual 불변식 그대로)
          if (new URL(request.url).pathname !== "/tenants/me") return res;
          await res.body?.cancel(); // 표준 pod 응답의 본문은 버린다 — 상태 · 미디어 타입은 같은 200 application/json으로 다시 싣는다
          const [toGateway, toWitness] = endlessBody('{"tenant_id":').tee();
          seen.witness = toWitness.getReader();
          return new Response(toGateway, { status: 200, headers: [["content-type", "application/json"]] });
        },
      });
      const issued = standard(ctx);
      const s = await mintSession(ctx);
      const out = await expectTimeoutAt3s(ctx, "pod", () => run(ctx, "proxy", proxyReq(s)));

      // 공허 방지(먼저): 3 s AbortController가 pod 호출을 abort한 뒤에도(위 하네스 단언) 감싼 응답의 본문은 닫히지 않았다 — 목격 가지는 머리
      // 조각을 내준 뒤 다음 읽기가 미결이다(원천 닫힘 · 오류 0). 그러니 호출을 3000 ms에 끝낸 것은 gateway 자신의 경주다.
      const witness = seen.witness;
      if (witness === undefined) throw new Error("pod 호출이 감싼 응답을 받지 않았다(시험 입력 대조)");
      expect((await witness.read()).done, "목격 가지 — 머리 조각").toBe(false);
      let witnessSettled = false;
      void witness.read().then(
        () => {
          witnessSettled = true;
        },
        () => {
          witnessSettled = true;
        },
      );
      await drain();
      expect(witnessSettled, "감싼 응답의 본문이 abort 뒤에도 닫히지 않았다(공허 방지)").toBe(false);

      expectProblem(out, 503, "upstream-unavailable", PROXY_ME);
      assertResponseHeaders("proxy", "rotated", out.res);
      await expectRotated(ctx, out, s, issued.refresh[0]);
      expect(ctx.up.kinds(), "호출 = 확인 → refresh → 교환 → pod(재시도 0)").toEqual(["check", "token-refresh", "token-exchange", "pod"]);
      expectLog(out, "proxy", "identity-admin", "exchanged");
      await witness.cancel(); // 정리 — 두 가지가 모두 취소돼 원천이 닫힌다
    },
    BODY_ABORT_TIMEOUT_MS,
  );
});

// ── 프록시 — 중계 경계 · 상류 본문 상한 · 회전 응답의 CSRF(C-19 n · o · p · 판정 R-2 · R-13 · 계약 :45 · :81) ─────────────

/** gw-px-4 행: [행 이름, pod 응답(사례마다 새로), 중계하는가, content-type을 지운 바이트 본문으로 바꾸는가(첫 행 — wrapFetch)] */
const RELAY_BOUNDARY: Array<[string, () => Reply, boolean, boolean]> = [
  ["200 본문 있음 · content-type 없음", () => json(200, { tenant_id: fake("tenant") }), false, true],
  ["200 application/problem+json", () => json(200, { type: "about:blank", status: 200 }, "application/problem+json"), false, false],
  ["200 application/jsonx", () => json(200, { ok: 1 }, "application/jsonx"), false, false],
  ["200 application/json-seq", () => json(200, { ok: 1 }, "application/json-seq"), false, false],
  ["200 text/json", () => json(200, { ok: 1 }, "text/json"), false, false],
  ["200 Application/JSON; charset=UTF-8", () => json(200, { ok: 1 }, "Application/JSON; charset=UTF-8"), true, false],
  ["201 application/json", () => json(201, { id: fake("created") }), true, false],
  [
    "409 Application/Problem+JSON",
    () => json(409, { type: "https://joshuatech.dev/problems/conflict", title: "Conflict", status: 409 }, "Application/Problem+JSON"),
    true,
    false,
  ],
  ["204 application/json(본문 0)", () => ({ status: 204, headers: [["content-type", "application/json"]], body: null }), false, false],
  ["205 application/json(본문 0)", () => ({ status: 205, headers: [["content-type", "application/json"]], body: null }), false, false],
  // ⑩+(판정 M-1 · 묶음 MB 제안 A): 4xx 자리의 미디어 타입도 접두가 아니라 정확히 비교한다 — problem+json을 접두로 담은 다른 타입은 503
  [
    "409 application/problem+jsonx",
    () => json(409, { type: "https://joshuatech.dev/problems/conflict", title: "Conflict", status: 409 }, "application/problem+jsonx"),
    false,
    false,
  ],
];

/** gw-px-6 행: [행 이름, 요청 Cookie 헤더 · 들어온 CSRF 값들, 회전 CSRF가 들어온 값을 그대로 쓰는가] */
const ROTATED_CSRF: Array<[string, (s: Session) => { cookie: string; incoming: string[] }, boolean]> = [
  ["CSRF 쿠키 없음", (s) => ({ cookie: cookieHeader([[SESSION_COOKIE, s.value]]), incoming: [] }), false],
  [
    "꼴 밖(대문자 16진 32자)",
    (s) => ({
      cookie: cookieHeader([
        [SESSION_COOKIE, s.value],
        [CSRF_COOKIE, s.csrf.toUpperCase()],
      ]),
      incoming: [s.csrf.toUpperCase()],
    }),
    false,
  ],
  [
    "둘",
    (s) => {
      const other = randomHex(16);
      return { cookie: cookieOf(s, [[CSRF_COOKIE, other]]), incoming: [s.csrf, other] };
    },
    false,
  ],
  ["유효 하나", (s) => ({ cookie: cookieOf(s), incoming: [s.csrf] }), true],
];

describe("프록시 — 중계 경계 · 상류 본문 상한 · 회전 응답의 CSRF(C-19 n · o · p · 계약 :45 · :81)", () => {
  it.each(RELAY_BOUNDARY)(
    "gw-px-4 [%s] 중계 경계 — 2xx application/json(204 · 205 제외) · 4xx application/problem+json만 상태 · 본문 · content-type 원문을 옮기고 그 밖은 503 upstream_unavailable · 모두 회전 쿠키(rotated 꼴) · 상류 적대 헤더 0",
    async (_l, reply, relay, strip) => {
      const received: Array<string | null> = [];
      const ctx = await setup(
        strip
          ? {
              wrapFetch: (inner) => async (request) => {
                const res = await inner(request);
                if (new URL(request.url).pathname !== "/tenants/me") return res;
                const headers = new Headers(res.headers);
                headers.delete("content-type");
                const stripped = new Response(new Uint8Array(await res.arrayBuffer()), { status: res.status, headers });
                received.push(stripped.headers.get("content-type"));
                return stripped;
              },
            }
          : {},
      );
      const issued = standard(ctx);
      const sent = reply();
      ctx.up.on("pod", sent);
      const s = await mintSession(ctx);
      const out = await run(ctx, "proxy", proxyReq(s));
      if (strip) expect(received, "gateway가 받은 pod 응답의 content-type = null(바이트 본문 · 공허 방지)").toEqual([null]);
      if (relay) {
        const original = sent as { status: number; headers: Array<[string, string]>; body: string };
        expect(out.status, "pod 상태 그대로").toBe(original.status);
        expect(out.text === original.body, "pod 본문 그대로").toBe(true);
        expect(out.res.headers.get("content-type"), "content-type 원문 그대로").toBe(original.headers[0][1]);
      } else {
        expectProblem(out, 503, "upstream-unavailable", PROXY_ME);
      }
      assertResponseHeaders("proxy", "rotated", out.res);
      await expectRotated(ctx, out, s, issued.refresh[0]);
      expect(ctx.up.kinds()).toEqual(["check", "token-refresh", "token-exchange", "pod"]);
      expectNoNeedles(ctx, [out], hostileNeedles(ctx));
      expectLog(out, "proxy", "identity-admin", "exchanged");
    },
  );

  it.each([
    ["1,048,577 B", 1048577, false],
    ["정확히 1,048,576 B", 1048576, true],
  ] as Array<[string, number, boolean]>)(
    "gw-px-5 [%s] 상류 본문 상한 1 MiB — pod 200 application/json 본문이 1,048,576 B를 넘으면 503(응답 꼴 오류) · 정확히 상한이면 중계(바이트 수 같음) · 둘 다 회전 쿠키",
    async (_l, size, relay) => {
      const ctx = await setup();
      const issued = standard(ctx);
      const body = JSON.stringify({ p: "x".repeat(size - 8) });
      expect(new TextEncoder().encode(body).byteLength, "시험 입력 대조(본문 바이트 수)").toBe(size);
      ctx.up.on("pod", raw(200, body, "application/json"));
      const s = await mintSession(ctx);
      const out = await run(ctx, "proxy", proxyReq(s));
      if (relay) {
        expect(out.status, "정확히 상한 — 중계").toBe(200);
        expect(new Uint8Array(await out.res.clone().arrayBuffer()).byteLength, "중계 본문 바이트 수 = 상류 본문 바이트 수").toBe(size);
        expect(out.text === body, "중계 본문 = 상류 본문").toBe(true);
      } else {
        expectProblem(out, 503, "upstream-unavailable", PROXY_ME);
      }
      assertResponseHeaders("proxy", "rotated", out.res);
      await expectRotated(ctx, out, s, issued.refresh[0]);
      expect(ctx.up.kinds()).toEqual(["check", "token-refresh", "token-exchange", "pod"]);
      expectLog(out, "proxy", "identity-admin", "exchanged");
    },
  );

  it.each(ROTATED_CSRF)(
    "gw-px-6 [%s] 회전 응답의 __Host-jt_csrf — 들어온 CSRF 쿠키가 유효 꼴(하나 · 소문자 16진 32자)이면 그 값 · 아니면 새 값(소문자 16진 32자 · 들어온 값과 다름) · pod 200 중계",
    async (_l, request, keep) => {
      const ctx = await setup();
      const issued = standard(ctx);
      const s: Session = { ...(await mintSession(ctx)), csrf: `${randomHex(15)}af` }; // 대문자 행이 실제로 대문자를 담게(공허 방지)
      const { cookie, incoming } = request(s);
      const out = await run(ctx, "proxy", get(PROXY_ME, { cookie }));
      expect(out.status, "pod 200 중계").toBe(200);
      const cookies = assertResponseHeaders("proxy", "rotated", out.res);
      const csrf = cookieNamed(cookies, CSRF_COOKIE)?.value ?? "";
      expect(HEX32.test(csrf), "회전 CSRF = 소문자 16진 32자").toBe(true);
      if (keep) {
        await expectRotated(ctx, out, s, issued.refresh[0]); // CSRF 같은 값 다시
      } else {
        expect(incoming.some((value) => value.toLowerCase() === csrf), "새 값 — 들어온 값(대소문자 무관)과 다르다").toBe(false);
        const opened = await unseal(keyOf(ctx), cookieNamed(cookies, SESSION_COOKIE)?.value as string);
        expect(opened.payload, "회전 세션 = 새 refresh · 나머지 평문 그대로").toEqual({ ...s.claims, refresh_token: issued.refresh[0] });
      }
      expect(ctx.up.kinds()).toEqual(["check", "token-refresh", "token-exchange", "pod"]);
      expectLog(out, "proxy", "identity-admin", "exchanged");
    },
  );

  // ⑩+(판정 M-1 · 묶음 MD 제안): 중계하는 2xx는 200 · 201만이 아니다 — 본문을 실을 수 있는 2xx 전체(204 · 205 제외 · 계약 :45 · C-19 p)
  it.each([
    ["202", 202],
    ["206", 206],
  ] as Array<[string, number]>)(
    "gw-px-7 [%s] pod 2xx(200 · 201 · 204 · 205 밖) application/json → 상태 · 본문 · content-type 원문 그대로 중계 · rotated 꼴(회전 쿠키) · 상류 적대 헤더 0",
    async (_l, status) => {
      const ctx = await setup();
      const issued = standard(ctx);
      const sent = json(status, { pod: "identity-admin", status, id: fake("relayed") }) as {
        status: number;
        headers: Array<[string, string]>;
        body: string;
      };
      ctx.up.on("pod", sent);
      const s = await mintSession(ctx);
      const out = await run(ctx, "proxy", proxyReq(s));
      expect(out.status, "pod 상태 그대로").toBe(status);
      expect(out.text === sent.body, "pod 본문 그대로").toBe(true);
      expect(out.res.headers.get("content-type"), "content-type 원문 그대로").toBe(sent.headers[0][1]);
      assertResponseHeaders("proxy", "rotated", out.res);
      await expectRotated(ctx, out, s, issued.refresh[0]);
      expect(ctx.up.kinds()).toEqual(["check", "token-refresh", "token-exchange", "pod"]);
      expectNoNeedles(ctx, [out], hostileNeedles(ctx));
      expectLog(out, "proxy", "identity-admin", "exchanged");
    },
  );
});

// ── CSRF — 쿠키 꼴 · 판정 순서(C-19 m · 계약 :31 · :51 · 설계 D4-5) ────────────────────────────────────────────────

/** 상태 변경 라우트의 요청 — 세션 · CSRF 쿠키(Cookie 헤더 그대로)와 x-csrf-token을 싣는다(logout은 본문 없음 = 이 기기). */
const CSRF_REQUESTS: Record<"logout" | "refresh", (s: Session, cookie: string, header: string) => Request> = {
  logout: (s, cookie, header) => logoutReq(s, null, { cookie, csrf: header }),
  refresh: (s, cookie, header) => refreshReq(s, header, cookie),
};

describe("CSRF — 쿠키 꼴 · 판정 순서(C-19 m · 계약 :31 · :51 · 설계 D4-5)", () => {
  it.each([["logout"], ["refresh"]] as Array<["logout" | "refresh"]>)(
    "gw-cs-1 [%s] CSRF 쿠키 · x-csrf-token이 같은 대문자 16진 32자 → 403 csrf_mismatch · 상류 0 · Set-Cookie 0 · x-end-session-url 0 · 대조: 같은 값의 소문자는 통과",
    async (route) => {
      const ctx = await setup();
      standard(ctx);
      const s: Session = { ...(await mintSession(ctx)), csrf: `${randomHex(15)}af` };
      const upper = s.csrf.toUpperCase();
      const cookie = cookieHeader([
        [SESSION_COOKIE, s.value],
        [CSRF_COOKIE, upper],
      ]);
      const out = await run(ctx, route, CSRF_REQUESTS[route](s, cookie, upper));
      expectProblem(out, 403, "csrf-mismatch", ROUTE_PATH[route]);
      assertResponseHeaders(route, "body", out.res);
      expect(out.res.headers.has("x-end-session-url"), "x-end-session-url 0").toBe(false);
      expect(ctx.up.calls.length, "상류 0").toBe(0);
      expectLog(out, route, null, null);
      const control = await run(ctx, route, CSRF_REQUESTS[route](s, cookieOf(s), s.csrf));
      expect(control.status, "대조: 같은 값의 소문자 → 통과(204)").toBe(204);
    },
  );

  it.each([["logout"], ["refresh"]] as Array<["logout" | "refresh"]>)(
    "gw-cs-2 [%s] __Host-jt_csrf 둘(같은 값 · 헤더 일치) → 없는 것과 같다 — 403 csrf_mismatch · 상류 0 · Set-Cookie 0 · x-end-session-url 0 · 대조: 하나면 통과",
    async (route) => {
      const ctx = await setup();
      standard(ctx);
      const s = await mintSession(ctx);
      const out = await run(ctx, route, CSRF_REQUESTS[route](s, cookieOf(s, [[CSRF_COOKIE, s.csrf]]), s.csrf));
      expectProblem(out, 403, "csrf-mismatch", ROUTE_PATH[route]);
      assertResponseHeaders(route, "body", out.res);
      expect(out.res.headers.has("x-end-session-url"), "x-end-session-url 0").toBe(false);
      expect(ctx.up.calls.length, "상류 0").toBe(0);
      expectLog(out, route, null, null);
      const control = await run(ctx, route, CSRF_REQUESTS[route](s, cookieOf(s), s.csrf));
      expect(control.status, "대조: CSRF 쿠키 하나 → 통과(204)").toBe(204);
    },
  );

  it("gw-cs-3 refresh — 무효 세션 쿠키 + CSRF 불일치 → 401 session_revoked + 두 쿠키 삭제(세션 쿠키 판정이 CSRF보다 먼저) · 상류 0 · 대조: 유효 세션 + 같은 불일치는 403", async () => {
    const ctx = await setup();
    standard(ctx);
    const s = await mintSession(ctx);
    const mismatch = randomHex(16);
    const invalid = cookieHeader([
      [SESSION_COOKIE, tamper(s.value, "tag")],
      [CSRF_COOKIE, s.csrf],
    ]);
    const out = await run(ctx, "refresh", refreshReq(s, mismatch, invalid));
    expectProblem(out, 401, "session-revoked", ROUTE_PATH.refresh);
    assertResponseHeaders("refresh", "session-deleted", out.res);
    expect(ctx.up.calls.length, "상류 0").toBe(0);
    expectLog(out, "refresh", null, null);
    const control = await run(ctx, "refresh", refreshReq(s, mismatch));
    expectProblem(control, 403, "csrf-mismatch", ROUTE_PATH.refresh);
    expect(ctx.up.calls.length, "대조도 상류 0").toBe(0);
  });

  // ⑩+(판정 M-1 · 묶음 MB 제안 B): 쿠키 꼴 판정을 통과한 뒤의 헤더 비교도 글자 그대로다 — 같은 값의 대문자 표기 헤더는 「다르다」(계약 :31).
  // 쿠키 · 헤더가 같은 대문자 값인 행(쿠키 꼴 판정에서 먼저 막힌다)은 이 비교를 가르지 못한다.
  it.each([["logout"], ["refresh"]] as Array<["logout" | "refresh"]>)(
    "gw-cs-4 [%s] 유효 소문자 CSRF 쿠키 + 같은 값의 대문자 x-csrf-token → 403 csrf_mismatch(헤더는 글자 그대로 비교) · 상류 0 · Set-Cookie 0 · x-end-session-url 0 · 대조: 같은 값의 소문자 헤더는 통과(204)",
    async (route) => {
      const ctx = await setup();
      standard(ctx);
      const s: Session = { ...(await mintSession(ctx)), csrf: `${randomHex(15)}af` }; // 대문자 표기가 원래 값과 반드시 다르게(공허 방지)
      const upper = s.csrf.toUpperCase();
      expect(HEX32.test(s.csrf) && upper !== s.csrf, "시험 입력 대조(쿠키 = 유효 꼴 소문자 16진 32자 · 헤더 = 같은 값의 다른 표기)").toBe(true);
      const out = await run(ctx, route, CSRF_REQUESTS[route](s, cookieOf(s), upper));
      expectProblem(out, 403, "csrf-mismatch", ROUTE_PATH[route]);
      assertResponseHeaders(route, "body", out.res);
      expect(out.res.headers.has("x-end-session-url"), "x-end-session-url 0").toBe(false);
      expect(ctx.up.calls.length, "상류 0").toBe(0);
      expectLog(out, route, null, null);
      const control = await run(ctx, route, CSRF_REQUESTS[route](s, cookieOf(s), s.csrf));
      expect(control.status, "대조: 같은 값의 소문자 헤더 → 통과(204)").toBe(204);
    },
  );
});

// ── logout 본문 — 원문 바이트 · 고정 문법 · 바이트 상한 · 읽기 오류(C-19 l · 판정 R-1 · F-4 · F-15 · 계약 :41 · 설계 D4-9) ──────────

/** 시험 소스에 날글자 · 이스케이프로 쓰지 않는 글자(boundary.test.ts 선례) */
const TAB = String.fromCharCode(0x09);
const LF = String.fromCharCode(0x0a);
const FF = String.fromCharCode(0x0c);
const CR = String.fromCharCode(0x0d);
const NBSP = String.fromCharCode(0xa0);
const BOM = String.fromCharCode(0xfeff);
const BACKSLASH = String.fromCharCode(0x5c);
/** JSON 공백 넷(space · tab · LF · CR — 계약 :41 「토큰 사이와 본문 앞뒤」) */
const JSON_WS = ` ${TAB}${LF}${CR}`;

const ALL_DEVICES_BODY = '{"all_devices":true}';

/** /sessions/revoke 본문의 두 꼴(계약 :41) — 이 기기 = 쿠키 sid를 담는다 · 모든 기기 = sid 키 0 */
function revokeBodyOf(s: Session, all: boolean): Record<string, unknown> {
  return all ? { all_devices: true, reason: "logout_all" } : { all_devices: false, reason: "logout", sid: s.claims.sid };
}

/**
 * gw-lo-1 행: [행 이름, 본문] — 모두 문법 밖(400 · T089 BAD_BODIES 11에 없는 꼴). 낱말 · 키 안 공백 넷은 「공백을 모두 지우고 비교」가
 * 「모든 기기」 또는 유효로 통과시키던 꼴이다 · 중복 키 · 이스케이프된 키는 JSON.parse 판정이 받던 꼴이다 · BOM은 text()가 지우던 꼴이다.
 */
const BAD_LOGOUT_BODIES: Array<[string, string]> = [
  ["중복 키(true 뒤 false)", '{"all_devices":true,"all_devices":false}'],
  ["중복 키(false 뒤 true)", '{"all_devices":false,"all_devices":true}'],
  ["이스케이프된 키", `{"all${BACKSLASH}u005fdevices":true}`],
  ["BOM 접두", `${BOM}${ALL_DEVICES_BODY}`],
  ["유효 본문 뒤 글자", '{"all_devices":false}x'],
  ["낱말 안 공백 tr ue", '{"all_devices":tr ue}'],
  ["낱말 안 줄바꿈 fal<LF>se", `{"all_devices":fal${LF}se}`],
  ["키 안 공백", '{"all_ devices":true}'],
  ["키 안 탭", `{"all_${TAB}devices":true}`],
  ["토큰 사이 NBSP", `{"all_devices":${NBSP}true}`],
  ["토큰 사이 폼 피드", `{"all_devices":${FF}true}`],
];

/** logout 본문 거부(검사 ③ — 닫는 꼴을 켜기 전): 400 invalid_request · body 꼴(Set-Cookie 0 · x-end-session-url 0) · 상류 0 · 로그 (logout, null, null) */
function expectLogoutBodyRejected(ctx: Ctx, out: Out): void {
  expectProblem(out, 400, "invalid-request", ROUTE_PATH.logout);
  assertResponseHeaders("logout", "body", out.res);
  expect(out.res.headers.has("x-end-session-url"), "x-end-session-url 0").toBe(false);
  expect(ctx.up.calls.length, "상류 0").toBe(0);
  expectLog(out, "logout", null, null);
}

/**
 * 스트림 본문 logout 요청(⑩+ gw-lb) — 유효 세션 · CSRF 쿠키 + 맞는 x-csrf-token. 스트림 본문은 duplex half가 필요하다 — TS 5.9.3 lib.dom
 * RequestInit에 duplex가 없어 변수로 넘긴다(H-5 · gw-lo-1 [본문 읽기 오류]와 같은 꼴).
 */
function streamLogoutRequest(s: Session, body: ReadableStream<Uint8Array>): Request {
  const headers = new Headers([
    ["cookie", cookieOf(s)],
    ["x-csrf-token", s.csrf],
    ["content-type", "application/json"],
  ]);
  const init: RequestInit & { duplex: "half" } = { method: "POST", headers, body, duplex: "half" };
  return new Request(`${SITE}${ROUTE_PATH.logout}`, init);
}

describe("logout 본문 — 원문 바이트 · 고정 문법 · 바이트 상한 · 읽기 오류(C-19 l · F-4 · F-15 · 계약 :41 · 설계 D4-9)", () => {
  it.each(BAD_LOGOUT_BODIES)(
    "gw-lo-1 [%s] 유효 세션 · CSRF + 문법 밖 본문 → 400 invalid_request · body 꼴(Set-Cookie 0 · x-end-session-url 0) · 상류 0",
    async (_l, body) => {
      const ctx = await setup();
      standard(ctx);
      const s = await mintSession(ctx);
      const out = await run(ctx, "logout", logoutReq(s, body));
      expectLogoutBodyRejected(ctx, out);
    },
  );

  it("gw-lo-1 [본문 읽기 오류] 유효 세션 · CSRF + 첫 읽기에서 오류 나는 본문 스트림 → 400 invalid_request · body 꼴(Set-Cookie 0 · x-end-session-url 0) · 상류 0 · 오류 문구 0", async () => {
    const ctx = await setup();
    standard(ctx);
    const s = await mintSession(ctx);
    const failure = fake("body-read-failure");
    let pulls = 0;
    const failing = new ReadableStream<Uint8Array>(
      {
        pull(controller) {
          pulls += 1;
          controller.error(new Error(failure));
        },
      },
      { highWaterMark: 0 }, // 읽기 요청이 와야 pull이 돈다 — 첫 읽기에서 오류
    );
    const headers = new Headers([
      ["cookie", cookieOf(s)],
      ["x-csrf-token", s.csrf],
      ["content-type", "application/json"],
    ]);
    // 스트림 본문은 duplex half가 필요하다 — TS 5.9.3 lib.dom RequestInit에 duplex가 없어 변수로 넘긴다(H-5).
    const init: RequestInit & { duplex: "half" } = { method: "POST", headers, body: failing, duplex: "half" };
    const request = new Request(`${SITE}${ROUTE_PATH.logout}`, init);
    expect(request.body instanceof ReadableStream, "시험 입력 대조(본문은 스트림)").toBe(true);
    const out = await run(ctx, "logout", request);
    expect(pulls > 0, "gateway가 본문을 읽으려 했다(공허 방지)").toBe(true);
    expectLogoutBodyRejected(ctx, out);
    expectNoNeedles(ctx, [out], { "body read error message": failure });
  });

  it.each([
    ["all_devices true", `${JSON_WS}{${JSON_WS}"all_devices"${JSON_WS}:${JSON_WS}true${JSON_WS}}${JSON_WS}`, true],
    ["all_devices false", `${JSON_WS}{${JSON_WS}"all_devices"${JSON_WS}:${JSON_WS}false${JSON_WS}}${JSON_WS}`, false],
    ["빈 객체", `${JSON_WS}{${JSON_WS}}${JSON_WS}`, false],
  ] as Array<[string, string, boolean]>)(
    "gw-lo-2 [%s] JSON 공백 넷(space · tab · LF · CR)을 모든 토큰 사이와 본문 앞뒤에 둔 본문 → 204 · /sessions/revoke 본문 = 잡힌 낱말의 범위(true = 모든 기기 · 그 밖 = 이 기기)",
    async (_l, body, all) => {
      const ctx = await setup();
      standard(ctx);
      const s = await mintSession(ctx);
      expect([" ", TAB, LF, CR].every((ch) => body.includes(ch)), "시험 입력 대조(공백 넷이 모두 있다)").toBe(true);
      const out = await run(ctx, "logout", logoutReq(s, body));
      expect(out.status, "204").toBe(204);
      assertResponseHeaders("logout", "logout-deleted", out.res, { endSession: true });
      expectEndSession(ctx, out.res);
      expect(ctx.up.kinds()).toEqual(["check", "token-refresh", "token-exchange", "sessions-revoke", "rfc7009"]);
      expect(ctx.up.ofKind("sessions-revoke")[0]?.json, "/sessions/revoke 본문 = 잡힌 낱말의 범위").toEqual(revokeBodyOf(s, all));
      expectLog(out, "logout", "authentik", "exchanged");
    },
  );

  it.each([
    ["1,025 B", 1025, false],
    ["정확히 1,024 B", 1024, true],
  ] as Array<[string, number, boolean]>)(
    "gw-lo-3 [%s] 본문 바이트 상한 — 모든 기기 본문 뒤를 공백으로 채워 1,024 B를 넘으면 400 invalid_request · 상류 0 / 정확히 상한이면 204 · 모든 기기 꼴 그대로",
    async (_l, size, accepted) => {
      const ctx = await setup();
      standard(ctx);
      const s = await mintSession(ctx);
      const body = `${ALL_DEVICES_BODY}${" ".repeat(size - ALL_DEVICES_BODY.length)}`;
      expect(new TextEncoder().encode(body).byteLength, "시험 입력 대조(본문 바이트 수)").toBe(size);
      const out = await run(ctx, "logout", logoutReq(s, body));
      if (accepted) {
        expect(out.status, "정확히 상한 — 204").toBe(204);
        assertResponseHeaders("logout", "logout-deleted", out.res, { endSession: true });
        expect(ctx.up.ofKind("sessions-revoke")[0]?.json, "모든 기기 꼴 그대로").toEqual(revokeBodyOf(s, true));
      } else {
        expectLogoutBodyRejected(ctx, out);
      }
    },
  );

  // ⑩+(판정 M-1 · 묶음 MD 제안): 상한은 끝까지 읽고 재는 것이 아니다 — 넘는 순간 읽기를 끊고 원천을 취소하며, 취소가 끝난 뒤에 답한다
  // (계약 :41 「1,024 B 초과는 400」 · 설계 D4-9 · C-8 ⑦ 「남는 promise 0」).
  it("gw-lb-1 [상한에서 끊고 취소를 기다린다] 유효 세션 · CSRF + 2,048 B 스트림 본문(64 B × 32 · 읽기 요청마다 한 조각) → 1,024 B를 넘는 순간 원천 취소 · 취소가 끝나기 전에는 답하지 않는다 · 끝까지 읽지 않는다 → 400 invalid_request · body 꼴 · x-end-session-url 0 · 상류 0", async () => {
    const ctx = await setup();
    standard(ctx);
    const s = await mintSession(ctx);
    const CHUNK = 64;
    const CHUNKS = 32;
    expect(CHUNK * CHUNKS, "시험 입력 대조(본문 2,048 B — 상한 1,024 B의 두 배)").toBe(2048);
    const source = { pulls: 0, cancelStarted: false, cancelDone: false, release: (): void => undefined };
    const body = new ReadableStream<Uint8Array>(
      {
        pull(controller) {
          source.pulls += 1;
          if (source.pulls > CHUNKS) {
            controller.close();
            return;
          }
          controller.enqueue(new Uint8Array(CHUNK).fill(0x20));
        },
        cancel() {
          source.cancelStarted = true;
          // 시험이 풀 때까지 끝나지 않는 취소 — gateway가 취소를 기다린 뒤에 답하는지 본다
          return new Promise<void>((resolve) => {
            source.release = () => {
              source.cancelDone = true;
              resolve();
            };
          });
        },
      },
      { highWaterMark: 0 }, // 읽기 요청이 와야 pull이 돈다 — pull 수 = 읽은 조각 수 + 1 이하
    );
    let settled = false;
    const pending = run(ctx, "logout", streamLogoutRequest(s, body)).then(
      (o) => {
        settled = true;
        return o;
      },
      (e: unknown) => {
        settled = true;
        throw e;
      },
    );
    for (let i = 0; i < 200 && !source.cancelStarted; i += 1) {
      await new Promise<void>((resolve) => setImmediate(resolve));
    }
    expect(source.cancelStarted, "상한을 넘는 순간 본문 원천 취소").toBe(true);
    await drain();
    expect(settled, "취소가 끝나기 전에는 답하지 않는다").toBe(false);
    source.release();
    const out = await pending;
    expect(source.cancelDone, "취소가 끝난 뒤에 답했다").toBe(true);
    expect(source.pulls < CHUNKS, "끝까지 읽지 않는다").toBe(true);
    expectLogoutBodyRejected(ctx, out);
  });

  // ⑩+(판정 M-1 · 묶음 MD 제안): 본문 판독기를 얻다 던지는 것(이미 잠긴 본문)도 읽기 오류다 — 400(F-15 · 방어선 503 아님).
  it("gw-lb-2 [잠긴 본문] 유효 세션 · CSRF + 이미 판독기가 잡힌 본문 스트림(판독기를 얻다 던진다) → 400 invalid_request · body 꼴 · x-end-session-url 0 · 상류 0(방어선 503 아님)", async () => {
    const ctx = await setup();
    standard(ctx);
    const s = await mintSession(ctx);
    const body = new ReadableStream<Uint8Array>({
      start(controller) {
        controller.enqueue(new TextEncoder().encode("{}"));
        controller.close();
      },
    });
    const request = streamLogoutRequest(s, body);
    const lock = request.body?.getReader();
    expect(request.body?.locked, "시험 입력 대조(본문 스트림이 이미 잠겼다)").toBe(true);
    const out = await run(ctx, "logout", request);
    expectLogoutBodyRejected(ctx, out);
    lock?.releaseLock();
  });
});

// ── 상류 Request init — 호출마다 새 객체(C-8 ① · OpenNext CustomRequest 꼴) ──────────────────────────────────────────

describe("상류 Request init — 호출마다 새 리터럴(C-8 ① — OpenNext가 init을 고치는 Request로 바꿔 끼운다)", () => {
  it("gw-rq-1 전역 Request를 init을 고치는 하위 클래스로 바꿔 끼워도 session 200 · proxy 200 · logout 204(TypeError 0) · 기록된 호출이 모두 redirect manual", async () => {
    const seen = { cacheDeleted: 0 };
    // OpenNext CustomRequest 꼴(@opennextjs/cloudflare 1.20.19 dist/cli/templates/init.js:55–:66): 받은 init에서 cache를 지우고 body를
    // 다시 정의한 뒤 부모 생성자를 부른다 — init이 동결 · 공유 상수면 엄격 모드에서 TypeError다.
    class InitMutatingRequest extends Request {
      constructor(input: RequestInfo | URL, init?: RequestInit) {
        if (init) {
          if ("cache" in init) seen.cacheDeleted += 1;
          delete init.cache;
          Object.defineProperty(init, "body", { value: init.body });
        }
        super(input, init);
      }
    }
    const frozen = Object.freeze({ method: "GET", cache: "no-store" as RequestCache });
    expect(() => new InitMutatingRequest(`${M2M}/session/check`, frozen), "시험 입력 대조(동결 init이면 TypeError)").toThrow(TypeError);
    seen.cacheDeleted = 0;
    vi.stubGlobal("Request", InitMutatingRequest);

    // 이 사례의 가짜 상류는 파일 수준 불변식에 올리지 않는다(track 0) — 하위 클래스가 cache를 지워 폐기 확인의 no-store가 일부러 사라진다.
    // 추적되는 기본 가짜 상류는 deps.fetch에서 떼어 낸다(wrapFetch — 그 상류에 닿는 호출 0).
    const up = createUpstream();
    const base = await setup({ wrapFetch: () => up.fetch });
    const ctx: Ctx = { ...base, up };
    standard(ctx);
    const outs = [
      await run(ctx, "session", sessionReq(await mintSession(ctx))),
      await run(ctx, "proxy", proxyReq(await mintSession(ctx))),
      await run(ctx, "logout", logoutReq(await mintSession(ctx))),
    ];
    expect(outs.map((o) => o.status), "session 200 · proxy 200 · logout 204(TypeError 0)").toEqual([200, 200, 204]);
    expect(up.kinds()).toEqual([
      "check",
      "check",
      "token-refresh",
      "token-exchange",
      "pod",
      "check",
      "token-refresh",
      "token-exchange",
      "sessions-revoke",
      "rfc7009",
    ]);
    expect(up.unexpected, "처리기 없는 호출 · Request 아닌 인자 0").toEqual([]);
    expect(up.calls.every((c) => c.redirect === "manual"), "기록된 호출이 모두 redirect manual").toBe(true);
    expect(seen.cacheDeleted, "폐기 확인 Request의 init이 하위 클래스를 지났다(공허 방지 — 확인 셋)").toBe(3);
    expect(up.ofKind("check").every((c) => c.cache !== "no-store"), "하위 클래스가 init의 cache를 지웠다(공허 방지)").toBe(true);
    expect(base.up.calls.length, "추적되는 기본 가짜 상류에 닿은 호출 0").toBe(0);
  });
});

// ── 최종 방어선(C-19 t · 판정 R-2 — 예기치 못한 예외 → 503 + 그 라우트의 닫는 꼴) ───────────────────────────────

/** 시계도 던질 때 방어선 로그 ts의 고정 표지(설계 D4-6 · F-6 — epoch 0의 ISO 꼴 · 시험의 독립 기대값) */
const FALLBACK_LOG_TS = "1970-01-01T00:00:00.000Z";

/** gw-rj-5의 맥락 생성 실패 — 시계가 늘 던짐 · url getter가 던짐 · url과 method getter가 모두 던짐 */
type ContextFailure = "clock" | "url" | "url-method";

/**
 * url getter가 던지는 Request 하위 클래스 — 맥락 생성(요청 URL 판독)이 반드시 던진다(gw-rj-5 [url 던짐] · G-4). 헤더는 그대로다.
 * methodThrows면 method getter도 던진다(gw-rj-5 [메서드 던짐] — 방어선이 메서드를 try로 읽는지 본다).
 */
class UrlThrowingRequest extends Request {
  constructor(input: Request, message: string, methodThrows = false) {
    super(input);
    const throwing = {
      get: () => {
        throw new Error(message);
      },
    };
    Object.defineProperty(this, "url", throwing);
    if (methodThrows) Object.defineProperty(this, "method", throwing);
  }
}

/**
 * headers getter가 던지는 Request 하위 클래스 — logout 검사 ①(세션 쿠키 판독) 전에 예외가 난다(gw-rj-3 [검사 전]). url · method · 본문은
 * 그대로다 — 맥락은 생기고, 닫는 꼴이 검사 ③ 통과 뒤에만 켜지는지 본다.
 */
class HeadersThrowingRequest extends Request {
  constructor(input: Request, message: string) {
    super(input);
    Object.defineProperty(this, "headers", {
      get: () => {
        throw new Error(message);
      },
    });
  }
}

describe("최종 방어선 — 핸들러 안의 예기치 못한 예외(C-19 t · 설계 D4-6)", () => {
  it("gw-rj-1 login — deps.randomBytes가 던지면 503 upstream_unavailable · body 꼴(쿠키 없음) · 로그 1줄(error) · reject 0 · 던진 오류 문구 0", async () => {
    const thrown = fake("injected-random-failure");
    let reached = 0;
    const ctx = await setup({
      deps: {
        randomBytes: () => {
          reached += 1;
          throw new Error(thrown);
        },
      },
    });
    const out = await run(ctx, "login", get(`/api/auth/login?return_to=${encodeURIComponent("/ko")}`));
    expect(reached > 0, "login이 deps.randomBytes에 닿았다(공허 방지)").toBe(true);
    expectProblem(out, 503, "upstream-unavailable", "/api/auth/login");
    assertResponseHeaders("login", "body", out.res);
    expect(out.cookies.length, "Set-Cookie 0").toBe(0);
    expect(ctx.up.calls.length, "상류 0").toBe(0);
    expectLog(out, "login", null, null);
    expectNoNeedles(ctx, [out], { "thrown error message": thrown });
  });

  it("gw-rj-2 callback — 「token-code 호출을 받은 뒤 첫 now()가 한 번 던지는」 시계 → 503 upstream_unavailable · callback-error 꼴(pkce 삭제 한 줄 · 세션 쿠키 0) · 로그 1줄(upstream · upstream_ms 짝 일관) · 호출 = [token-code] · reject 0", async () => {
    const thrown = fake("injected-clock-failure");
    const armed = { on: false, fired: 0 };
    const ctx = await setup({
      deps: {
        now: () => {
          if (armed.on) {
            armed.on = false;
            armed.fired += 1;
            throw new Error(thrown);
          }
          return T0;
        },
      },
    });
    const pkce = await sealPkce(ctx);
    const { reply } = codeTokens(ctx, idClaims(ctx));
    ctx.up.on("token-code", () => {
      armed.on = true; // 이 호출을 받은 뒤 첫 now()가 한 번 던진다(호출 횟수에 기대지 않는다)
      return reply;
    });
    const out = await run(ctx, "callback", callbackReq(fake("code"), pkce.state, pkce.value));
    expect(armed.fired, "token-code 뒤 시계가 한 번 던졌다(공허 방지)").toBe(1);
    expectProblem(out, 503, "upstream-unavailable", ROUTE_PATH.callback);
    assertResponseHeaders("callback", "callback-error", out.res);
    expectLogForm(out, "callback");
    expect(ctx.up.kinds(), "호출 = [token-code](방어선은 상류를 부르지 않는다)").toEqual(["token-code"]);
    expectNoNeedles(ctx, [out], { "thrown error message": thrown });
  });

  // logout(닫는 꼴 logout — 본문 판정 ③을 통과한 바로 다음에 켜진다 · 설계 D4-6 · D4-9 · G-3): 방어선도 두 쿠키를 지우고 종료 주소를 싣는다 ·
  // ③ 통과 전의 예외는 쿠키 · 종료 주소 0(검사 통과를 알 수 없다).
  it("gw-rj-3 [본문 통과 뒤] 유효 세션 · CSRF · 본문에서 「check 호출을 받은 뒤 첫 now()가 한 번 던지는」 시계 → 503 upstream_unavailable · logout-deleted 꼴(두 쿠키 삭제) + x-end-session-url · 호출 = [check] · reject 0", async () => {
    const thrown = fake("injected-clock-failure");
    const armed = { on: false, fired: 0 };
    const ctx = await setup({
      deps: {
        now: () => {
          if (armed.on) {
            armed.on = false;
            armed.fired += 1;
            throw new Error(thrown);
          }
          return T0;
        },
      },
    });
    standard(ctx);
    ctx.up.on("check", () => {
      armed.on = true; // 이 호출을 받은 뒤 첫 now()가 한 번 던진다(호출 횟수에 기대지 않는다)
      return json(200, { active: true });
    });
    const s = await mintSession(ctx);
    const out = await run(ctx, "logout", logoutReq(s, ALL_DEVICES_BODY));
    expect(armed.fired, "check 뒤 시계가 한 번 던졌다(공허 방지)").toBe(1);
    expectProblem(out, 503, "upstream-unavailable", ROUTE_PATH.logout);
    assertResponseHeaders("logout", "logout-deleted", out.res, { endSession: true });
    expectEndSession(ctx, out.res);
    expect(ctx.up.kinds(), "호출 = [check](방어선은 상류를 부르지 않는다)").toEqual(["check"]);
    expectLogForm(out, "logout");
    expectNoNeedles(ctx, [out], { "thrown error message": thrown });
  });

  it("gw-rj-3 [검사 전] headers를 읽으면 던지는 Request(검사 ① 전의 예외) · 유효 세션 · CSRF · 본문 → 503 upstream_unavailable · body 꼴(쿠키 없음 · x-end-session-url 없음) · 상류 0 · reject 0", async () => {
    const thrown = fake("injected-headers-failure");
    const ctx = await setup();
    standard(ctx);
    const s = await mintSession(ctx);
    const request = new HeadersThrowingRequest(logoutReq(s, ALL_DEVICES_BODY), thrown);
    expect(() => request.headers, "시험 입력 대조(headers getter가 던진다)").toThrow();
    expect(request.method, "시험 입력 대조(계약 메서드 POST)").toBe("POST");
    const out = await run(ctx, "logout", request);
    expectProblem(out, 503, "upstream-unavailable", ROUTE_PATH.logout);
    assertResponseHeaders("logout", "body", out.res);
    expect(out.res.headers.has("x-end-session-url"), "x-end-session-url 0").toBe(false);
    expect(ctx.up.calls.length, "상류 0").toBe(0);
    expectLog(out, "logout", null, null);
    expectNoNeedles(ctx, [out], { "thrown error message": thrown });
  });

  // 회전 뒤(닫는 꼴 none + rotated — 설계 D4-6 · F-3): 맥락의 rotated가 새 refresh 토큰의 유일한 사본이다 — 방어선도 새 두 쿠키를 싣는다.
  it("gw-rj-4 [proxy] 「token-exchange 호출을 받은 뒤 첫 now()가 한 번 던지는」 시계 → 503 upstream_unavailable · rotated 꼴(새 세션 쿠키 + 같은 CSRF) · 회전 평문 정확 · 호출 = [check, token-refresh, token-exchange](pod 0) · reject 0", async () => {
    const thrown = fake("injected-clock-failure");
    const armed = { on: false, fired: 0 };
    const ctx = await setup({
      deps: {
        now: () => {
          if (armed.on) {
            armed.on = false;
            armed.fired += 1;
            throw new Error(thrown);
          }
          return T0;
        },
      },
    });
    const issued = standard(ctx);
    ctx.up.on("token-exchange", () => {
      armed.on = true; // 이 호출을 받은 뒤 첫 now()가 한 번 던진다(호출 횟수에 기대지 않는다)
      return json(200, { access_token: fake("xt"), issued_token_type: TOKEN_TYPE_ACCESS, token_type: "Bearer", expires_in: 300 });
    });
    const s = await mintSession(ctx);
    const out = await run(ctx, "proxy", proxyReq(s));
    expect(armed.fired, "token-exchange 뒤 시계가 한 번 던졌다(공허 방지)").toBe(1);
    expectProblem(out, 503, "upstream-unavailable", PROXY_ME);
    assertResponseHeaders("proxy", "rotated", out.res);
    await expectRotated(ctx, out, s, issued.refresh[0]);
    expect(ctx.up.kinds(), "호출 = [check, token-refresh, token-exchange](방어선은 상류를 부르지 않는다 · pod 0)").toEqual([
      "check",
      "token-refresh",
      "token-exchange",
    ]);
    expectLogForm(out, "proxy");
    expectNoNeedles(ctx, [out], { "thrown error message": thrown });
  });

  it("gw-rj-4 [refresh] refresh가 성공해 rotated가 놓인 뒤 교환 캐시 비움이 던진다(bff/cache 대역 — 공장이 만든 캐시의 delete가 던짐 · 나머지는 실제 것) → 503 upstream_unavailable · rotated 꼴 · 회전 평문 정확 · 호출 = [check, token-refresh] · reject 0", async () => {
    const thrown = fake("injected-cache-failure");
    let deletes = 0;
    vi.doMock("../src/lib/bff/cache", async (importOriginal) => {
      const real = await importOriginal<typeof import("../src/lib/bff/cache")>();
      return {
        ...real,
        createBoundedCache: <V extends CacheValue>(limit: number) => {
          const cache = real.createBoundedCache<V>(limit);
          return {
            ...cache,
            delete: () => {
              deletes += 1;
              throw new Error(thrown);
            },
          };
        },
      };
    });
    vi.resetModules();
    try {
      const doubled = await import("../src/lib/gateway");
      const ctx = await setup({ create: doubled.createGateway });
      const issued = standard(ctx);
      const s = await mintSession(ctx);
      const out = await run(ctx, "refresh", refreshReq(s));
      expect(deletes, "교환 캐시 비움이 대역의 delete에 닿았다(공허 방지 — 비움은 항목이 있는지 묻지 않는다)").toBe(1);
      expectProblem(out, 503, "upstream-unavailable", ROUTE_PATH.refresh);
      assertResponseHeaders("refresh", "rotated", out.res);
      await expectRotated(ctx, out, s, issued.refresh[0]);
      expect(ctx.up.kinds(), "호출 = [check, token-refresh]").toEqual(["check", "token-refresh"]);
      expectLogForm(out, "refresh");
      expectNoNeedles(ctx, [out], { "thrown error message": thrown });
    } finally {
      vi.doUnmock("../src/lib/bff/cache");
      vi.resetModules();
    }
  });

  it.each([
    ["시계", "clock"],
    ["url 던짐", "url"],
    ["메서드 던짐", "url-method"],
  ] as Array<[string, ContextFailure]>)(
    "gw-rj-5 [%s] 맥락 없음(맥락 생성이 던짐) → 503 upstream_unavailable · 닫는 꼴은 라우트 이름 + try로 읽은 메서드(GET → pkce 삭제 한 줄 · 메서드를 읽다 던지면 쿠키 없음) · 세션 쿠키 0 · 로그 정확히 1줄 · 상류 0 · reject 0",
    async (_l, failure) => {
      const thrown = fake("injected-context-failure");
      let clockReads = 0;
      const ctx = await setup(
        failure === "clock"
          ? {
              deps: {
                now: () => {
                  clockReads += 1;
                  throw new Error(thrown);
                },
              },
            }
          : {},
      );
      ctx.up.on("token-code", codeTokens(ctx, idClaims(ctx)).reply); // 불리면 호출로 기록된다(상류 0 단언의 짝)
      const pkce = await sealPkce(ctx); // 봉인은 상수 T0S — 시계를 부르지 않는다
      const base = callbackReq(fake("code"), pkce.state, pkce.value);
      const request = failure === "clock" ? base : new UrlThrowingRequest(base, thrown, failure === "url-method");
      if (failure !== "clock") expect(() => request.url, "시험 입력 대조(url getter가 던진다)").toThrow();
      if (failure === "url-method") expect(() => request.method, "시험 입력 대조(method getter가 던진다)").toThrow();
      else expect(request.method, "시험 입력 대조(계약 메서드 GET)").toBe("GET");
      const out = await run(ctx, "callback", request);
      if (failure === "clock") expect(clockReads > 0, "맥락 생성이 시계에 닿았다(공허 방지)").toBe(true);
      expectProblem(out, 503, "upstream-unavailable", failure === "clock" ? ROUTE_PATH.callback : "/");
      // 메서드를 모르면 계약 메서드 요청인지 알 수 없으므로 쿠키를 싣지 않는다(설계 D4-6 표 「메서드를 읽다 던짐」)
      assertResponseHeaders("callback", failure === "url-method" ? "body" : "callback-error", out.res);
      expectLog(out, "callback", null, null);
      expect(out.log.ts, "로그 ts — 맥락이 없으면 시계 · 시계도 던지면 고정 표지").toBe(failure === "clock" ? FALLBACK_LOG_TS : new Date(T0).toISOString());
      expect(ctx.up.calls.length, "상류 0").toBe(0);
      expectNoNeedles(ctx, [out], { "thrown error message": thrown });
    },
  );
});

// ══ ⑩+ 생존 변이 사례 — 새 describe(컨트롤러 판정 M-1 · 묶음 MD 제안 · 모두 지금 구현에서 처음부터 초록 — 빨강은 변이 사본에서 본다) ══════════

// ── 쿠키 봉인 · 평문 꼴(설계 D4-4 — 복호 ① 길이 · ④ base64url 글자 · pkce 평문 · 세션 평문) ─────────────────────────────────────

/** gw-sl-3 행: [행 이름, 그 state로 봉인할 pkce 평문(꼴 밖)] — pkce 평문은 키 집합이 정확히 넷이고 created_at이 정수다(설계 D4-4 asPkce) */
const PKCE_OUTSIDE_SHAPES: Array<[string, (state: string) => Record<string, unknown>]> = [
  ["pkce 평문 키 더함", (state) => ({ state, verifier: b64url(randomBytes(32)), return_to: "/ko", created_at: T0S, extra: 1 })],
  ["pkce created_at 글자열", (state) => ({ state, verifier: b64url(randomBytes(32)), return_to: "/ko", created_at: "later" })],
];

describe("쿠키 봉인 · 평문 꼴 — 복호의 길이 · base64url 글자 판정 · pkce 평문 · 세션 평문(설계 D4-4)", () => {
  it("gw-sl-1 [봉인 값 4,096자 초과] 같은 키로 바르게 봉인한 세션이어도 값이 4,096자를 넘으면 무효 → /api/session 401 session_revoked + 두 쿠키 삭제 · 상류 0 · 대조: 같은 꼴의 4,096자 안 값은 200", async () => {
    const ctx = await setup();
    standard(ctx);
    const long = await mintSession(ctx, { refresh_token: `${fake("rt")}${"r".repeat(3300)}` });
    expect(long.value.length > 4096, "시험 입력 대조(봉인 값 > 4,096자)").toBe(true);
    const out = await run(ctx, "session", sessionReq(long));
    expectProblem(out, 401, "session-revoked", ROUTE_PATH.session);
    assertResponseHeaders("session", "session-deleted", out.res);
    expect(ctx.up.calls.length, "상류 0").toBe(0);
    expectLog(out, "session", null, null);
    const short = await mintSession(ctx, { refresh_token: `${fake("rt")}${"r".repeat(2000)}` });
    expect(short.value.length <= 4096, "대조 입력(봉인 값 ≤ 4,096자)").toBe(true);
    const control = await run(ctx, "session", sessionReq(short));
    expect(control.status, "대조: 같은 꼴의 4,096자 안 값은 200").toBe(200);
  });

  it("gw-sl-2 [태그 뒤 == 패딩] 봉인 조각에 base64url 밖 글자(관대한 base64 복호면 같은 바이트) → 무효 401 session_revoked + 두 쿠키 삭제 · 상류 0 · 대조: 패딩 없는 원래 값은 200", async () => {
    const ctx = await setup();
    standard(ctx);
    const s = await mintSession(ctx);
    const parts = s.value.split(".");
    expect(parts.length === 6 && parts[5].length === 22, "시험 입력 대조(v1. + 다섯 조각 · 태그 22자)").toBe(true);
    const padded = [...parts.slice(0, 5), `${parts[5]}==`].join(".");
    const bad = await run(ctx, "session", get(ROUTE_PATH.session, { cookie: cookieHeader([[SESSION_COOKIE, padded], [CSRF_COOKIE, s.csrf]]) }));
    expectProblem(bad, 401, "session-revoked", ROUTE_PATH.session);
    assertResponseHeaders("session", "session-deleted", bad.res);
    expect(ctx.up.calls.length, "무효 쿠키 — 상류 0").toBe(0);
    expectLog(bad, "session", null, null);
    const good = await run(ctx, "session", sessionReq(s));
    expect(good.status, "대조: 패딩 없는 원래 값은 200").toBe(200);
  });

  it.each(PKCE_OUTSIDE_SHAPES)(
    "gw-sl-3 [%s] 같은 키로 봉인했어도 pkce 평문 꼴 밖 → 400 invalid_state · callback-error 꼴(pkce 삭제 · 세션 쿠키 0) · 토큰 호출 0 · 대조: 같은 state · code의 유효 pkce는 302",
    async (_l, plain) => {
      const ctx = await setup();
      ctx.up.on("token-code", codeTokens(ctx, idClaims(ctx)).reply); // 꼴 판정이 빠지면 코드 교환까지 간다(그때 기록되는 호출 — 상류 0 단언의 짝)
      const state = fake("state");
      const code = fake("code");
      const value = await seal(keyOf(ctx), "jt-pkce", plain(state));
      const out = await run(ctx, "callback", callbackReq(code, state, value));
      expectProblem(out, 400, "invalid-state", ROUTE_PATH.callback);
      assertResponseHeaders("callback", "callback-error", out.res);
      expect(ctx.up.calls.length, "토큰 호출 0").toBe(0);
      expectLog(out, "callback", null, null);
      const valid = await sealPkce(ctx, { state });
      const control = await run(ctx, "callback", callbackReq(code, state, valid.value));
      expect(control.status, "대조: 같은 state · code의 유효 pkce는 302").toBe(302);
    },
  );

  it("gw-sl-4 [세션 평문 email 수] 같은 키로 봉인했어도 세션 평문의 email이 글자열이 아니면 무효 → /api/session 401 session_revoked + 두 쿠키 삭제 · 상류 0 · 대조: 같은 인스턴스의 유효 세션은 200", async () => {
    const ctx = await setup();
    standard(ctx);
    const s = await mintSession(ctx, { email: 12345 as unknown as string });
    expect(typeof (s.claims as unknown as Record<string, unknown>).email, "시험 입력 대조(봉인 평문 email = 수)").toBe("number");
    const out = await run(ctx, "session", sessionReq(s));
    expectProblem(out, 401, "session-revoked", ROUTE_PATH.session);
    assertResponseHeaders("session", "session-deleted", out.res);
    expect(ctx.up.calls.length, "상류 0").toBe(0);
    expectLog(out, "session", null, null);
    const control = await run(ctx, "session", sessionReq(await mintSession(ctx)));
    expect(control.status, "대조: 같은 인스턴스의 유효 세션은 200").toBe(200);
  });
});

// ── Cookie 헤더 판독(설계 D4-5 — = 가 없거나 이름이 빈 조각은 건너뛴다) ─────────────────────────────────────────────────

describe("Cookie 헤더 판독 — = 없는 조각은 쿠키가 아니다(설계 D4-5)", () => {
  it("gw-ck-1 [= 없는 조각] Cookie 헤더 머리의 = 없는 조각(세션 쿠키 이름 낱말)은 건너뛴다 — 유효 세션 · CSRF 쌍과 함께 와도 /api/session 200 · 호출 [check](같은 이름 둘 — 무효로 보지 않는다)", async () => {
    const ctx = await setup();
    standard(ctx);
    const s = await mintSession(ctx);
    const cookie = `${SESSION_COOKIE}; ${cookieOf(s)}`;
    expect(cookie.split(";")[0] === SESSION_COOKIE, "시험 입력 대조(첫 조각 = = 없는 세션 쿠키 이름 낱말)").toBe(true);
    const out = await run(ctx, "session", get(ROUTE_PATH.session, { cookie }));
    expect(out.status, "/api/session 200 — 낱말 조각은 세션 쿠키가 아니다").toBe(200);
    assertResponseHeaders("session", "body", out.res);
    expect(out.body?.sub === s.claims.sub, "응답 본문 = 유효 쌍의 세션 평문").toBe(true);
    expect(ctx.up.kinds(), "확인 호출 하나").toEqual(["check"]);
    expectLog(out, "session", "identity-admin", null);
  });
});

// ── 토큰 응답 판독(설계 D4-7 「토큰 응답 판독」 · 판정 K-4 — 성공은 상태 200만 · 빈 조각 · 빈 글자열 거부 · exp는 수 · 교환 거부는 400 · 403) ──

/**
 * 시험 소스에 날글자 · 이스케이프로 쓰지 않는 글자(위 logout 본문 절 선례). 「access_token 제어 글자」 행은 NUL을 쓴다 — gw-tk-5가 줄바꿈 · 공백을
 * 덮으므로, Headers가 거부하는 나머지 글자 가운데 값 앞뒤 정규화(공백 · 탭 · CR · LF)로 지워지지 않는 글자를 골라 판정 범위를 넓게 덮는다.
 */
const NUL = String.fromCharCode(0x00);
/** gw-tk-5 비ASCII 행의 글자 둘(리뷰 고침 2 · 검증 V-1) — U+20AC(U+00FF 초과 — Headers가 던진다) · U+00E9(U+0080–U+00FF — 그대로 하류에 실린다) */
const EURO = String.fromCharCode(0x20ac);
const E_ACUTE = String.fromCharCode(0xe9);

/** gw-tk-1 행: [행 이름, 코드 교환 응답(그 사례의 ID 토큰 클레임으로 만든다)] — 그 밖은 유효 응답과 같다 */
const CODE_TOKEN_OUTSIDE_SHAPES: Array<[string, (ctx: Ctx) => Reply]> = [
  [
    "access_token 빈 글자열",
    (ctx) => json(200, { access_token: "", refresh_token: fake("rt"), id_token: fakeJwt(idClaims(ctx)), token_type: "Bearer", expires_in: 300 }),
  ],
  [
    "access_token 제어 글자",
    (ctx) =>
      json(200, {
        access_token: `${fake("at")}${NUL}${fake("at")}`,
        refresh_token: fake("rt"),
        id_token: fakeJwt(idClaims(ctx)),
        token_type: "Bearer",
        expires_in: 300,
      }),
  ],
  ["ID 토큰 exp = 앞날의 수를 담은 글자열", (ctx) => codeTokens(ctx, idClaims(ctx, { exp: String(T0S + 300) })).reply],
  [
    "id_token 서명 조각 빈 글자열",
    (ctx) => {
      const [header, payload] = fakeJwt(idClaims(ctx)).split(".");
      return json(200, { access_token: fake("at"), refresh_token: fake("rt"), id_token: `${header}.${payload}.`, token_type: "Bearer", expires_in: 300 });
    },
  ],
  [
    "상태 201 · 본문 유효",
    (ctx) => json(201, { access_token: fake("at"), refresh_token: fake("rt"), id_token: fakeJwt(idClaims(ctx)), token_type: "Bearer", expires_in: 300 }),
  ],
];

/**
 * gw-tk-2 행: [행 이름, refresh 응답] — refresh 응답의 성공은 상태 200 · access_token 출력 가능 ASCII 한 글자 이상 · refresh_token은 없거나 비지
 * 않은 글자열(계약 :76 끝 「토큰 엔드포인트의 refresh · 교환 응답은 같은 꼴로 읽는다」)
 */
const REFRESH_TOKEN_OUTSIDE_SHAPES: Array<[string, () => Reply]> = [
  ["access_token 빈 글자열", () => json(200, { access_token: "", refresh_token: fake("rt-rotated"), token_type: "Bearer", expires_in: 300 })],
  [
    "access_token 제어 글자",
    () => json(200, { access_token: `${fake("at")}${NUL}${fake("at")}`, refresh_token: fake("rt-rotated"), token_type: "Bearer", expires_in: 300 }),
  ],
  ["refresh_token 빈 글자열", () => json(200, { access_token: fake("at"), refresh_token: "", token_type: "Bearer", expires_in: 300 })],
  ["상태 201 · 본문 유효", () => json(201, { access_token: fake("at"), refresh_token: fake("rt-rotated"), token_type: "Bearer", expires_in: 300 })],
];

/**
 * gw-tk-5 행: [행 이름, 라우트, 교환 토큰 가운데에 넣는 글자] — 교환 토큰은 authorization 헤더 값이 된다(계약 :76 끝). 값 앞뒤의 줄바꿈 · 공백은
 * Headers가 정규화로 지우므로 가운데에 넣는다(리뷰 B-1 — 가운데 줄바꿈 · CR · U+00FF 초과(U+20AC)는 Headers가 던지고, 가운데 공백 · U+0080–U+00FF
 * (U+00E9)는 그대로 하류에 실린다). 비ASCII 행(리뷰 고침 2 · 검증 V-1)은 판정의 「ASCII」 쪽 절반을 고정한다 — 제어 글자 · 공백 · DEL만 막는
 * 블랙리스트 판정이면 빨강이다.
 */
const EXCHANGED_TOKEN_UNPRINTABLE: Array<[string, "proxy" | "logout", string]> = [
  ["proxy · 줄바꿈", "proxy", LF],
  ["proxy · 공백", "proxy", " "],
  ["proxy · CR", "proxy", CR],
  ["proxy · U+20AC", "proxy", EURO],
  ["proxy · U+00E9", "proxy", E_ACUTE],
  ["logout · 줄바꿈", "logout", LF],
  ["logout · U+20AC", "logout", EURO],
];

describe("토큰 응답 판독 — 코드 교환 · refresh · 교환 응답의 꼴(설계 D4-7 · 판정 K-4 · 계약 :40 · :42 · :76)", () => {
  it.each(CODE_TOKEN_OUTSIDE_SHAPES)(
    "gw-tk-1 [%s] 코드 교환 응답 꼴 밖 → 503 upstream_unavailable · callback-error 꼴(pkce 삭제 · 세션 쿠키 0) · 토큰 호출 1 · 대조: 같은 pkce · state에 유효 응답이면 302",
    async (_l, reply) => {
      const ctx = await setup();
      const pkce = await sealPkce(ctx);
      ctx.up.on("token-code", [reply(ctx), codeTokens(ctx, idClaims(ctx)).reply]);
      const out = await run(ctx, "callback", callbackReq(fake("code"), pkce.state, pkce.value));
      expectProblem(out, 503, "upstream-unavailable", ROUTE_PATH.callback);
      assertResponseHeaders("callback", "callback-error", out.res);
      expect(ctx.up.kinds(), "토큰 호출 1").toEqual(["token-code"]);
      expectLog(out, "callback", "authentik", null);
      const control = await run(ctx, "callback", callbackReq(fake("code"), pkce.state, pkce.value));
      expect(control.status, "대조: 같은 pkce · state에 유효 코드 교환 응답이면 302").toBe(302);
    },
  );

  it.each(REFRESH_TOKEN_OUTSIDE_SHAPES)(
    "gw-tk-2 [%s] refresh 라우트 — refresh 응답 꼴 밖 → 503 upstream_unavailable · body 꼴(Set-Cookie 0 — 빈 값을 봉인하지 않는다 · 쿠키 유지) · 호출 [check, token-refresh]",
    async (_l, reply) => {
      const ctx = await setup();
      standard(ctx);
      ctx.up.on("token-refresh", reply());
      const s = await mintSession(ctx);
      const out = await run(ctx, "refresh", refreshReq(s));
      expectProblem(out, 503, "upstream-unavailable", ROUTE_PATH.refresh);
      assertResponseHeaders("refresh", "body", out.res);
      expect(ctx.up.kinds(), "호출 = 확인 → refresh").toEqual(["check", "token-refresh"]);
      expectLog(out, "refresh", "authentik", null);
    },
  );

  it("gw-tk-3 [교환 응답 refresh_token 수] 교환 응답에도 공통 판독(refresh_token은 없거나 비지 않은 글자열) → 프록시 503 upstream_unavailable · rotated 꼴(회전 쿠키) · pod 0 · 로그 (proxy, authentik, error)", async () => {
    const ctx = await setup();
    const issued = standard(ctx);
    ctx.up.on(
      "token-exchange",
      json(200, { access_token: fake("xt"), issued_token_type: TOKEN_TYPE_ACCESS, token_type: "Bearer", expires_in: 300, refresh_token: 12345 }),
    );
    const s = await mintSession(ctx);
    const out = await run(ctx, "proxy", proxyReq(s));
    expectProblem(out, 503, "upstream-unavailable", PROXY_ME);
    assertResponseHeaders("proxy", "rotated", out.res);
    await expectRotated(ctx, out, s, issued.refresh[0]);
    expect(ctx.up.kinds(), "호출 = 확인 → refresh → 교환(pod 0)").toEqual(["check", "token-refresh", "token-exchange"]);
    expectLog(out, "proxy", "authentik", "error");
  });

  it("gw-tk-4 [교환 403 text/html] 교환 거부는 상태 400 · 403이면 본문과 무관 → 프록시 401 exchange_denied · rotated 꼴(회전 쿠키) · pod 0 · 로그 (proxy, authentik, denied)", async () => {
    const ctx = await setup();
    const issued = standard(ctx);
    ctx.up.on("token-exchange", html(403));
    const s = await mintSession(ctx);
    const out = await run(ctx, "proxy", proxyReq(s));
    expectProblem(out, 401, "exchange-denied", PROXY_ME);
    assertResponseHeaders("proxy", "rotated", out.res);
    await expectRotated(ctx, out, s, issued.refresh[0]);
    expect(ctx.up.kinds(), "호출 = 확인 → refresh → 교환(pod 0)").toEqual(["check", "token-refresh", "token-exchange"]);
    expectLog(out, "proxy", "authentik", "denied");
  });

  it.each(EXCHANGED_TOKEN_UNPRINTABLE)(
    "gw-tk-5 [%s] 교환 응답 200의 access_token 가운데에 출력 가능 ASCII 밖 글자 → 응답 꼴 오류(교환 그 밖 실패 갈래 · 캐시 0) — proxy = 503 upstream_unavailable · rotated 꼴(회전 쿠키) · pod 0 · 로그 (proxy, authentik, error) · 회전 쿠키를 따른 둘째 프록시가 다시 refresh · 교환(cache_hit 아님) / logout = 503 · logout-deleted 꼴 + x-end-session-url · 호출 [check, token-refresh, token-exchange, rfc7009](/sessions/revoke 0) · RFC 7009 token = 회전된 새 refresh",
    async (_l, route, ch) => {
      const ctx = await setup();
      const issued = standard(ctx);
      const token = `${fake("xt")}${ch}${fake("xt")}`;
      const at = token.indexOf(ch);
      expect(at > 0 && at < token.length - 1, "시험 입력 대조(교환 토큰 가운데에 그 글자)").toBe(true);
      const unusable = json(200, { access_token: token, issued_token_type: TOKEN_TYPE_ACCESS, token_type: "Bearer", expires_in: 300 });
      const s = await mintSession(ctx);
      if (route === "proxy") {
        const fresh = fake("xt");
        ctx.up.on("token-exchange", [
          unusable,
          json(200, { access_token: fresh, issued_token_type: TOKEN_TYPE_ACCESS, token_type: "Bearer", expires_in: 300 }),
        ]);
        const first = await run(ctx, "proxy", proxyReq(s));
        expectProblem(first, 503, "upstream-unavailable", PROXY_ME);
        assertResponseHeaders("proxy", "rotated", first.res);
        await expectRotated(ctx, first, s, issued.refresh[0]);
        expect(ctx.up.kinds(), "첫 프록시 = 확인 → refresh → 교환(pod 0)").toEqual(["check", "token-refresh", "token-exchange"]);
        expectLog(first, "proxy", "authentik", "error");
        ctx.clock.t = T0 + 500;
        const second = await run(ctx, "proxy", proxyReq(follow(s, first)));
        expect(second.status, "둘째 프록시 200 — 다시 교환한 토큰으로 pod").toBe(200);
        expect(ctx.up.kinds(), "둘째 = 확인 캐시 적중 → 교환 캐시 미스(refresh → 교환) → pod").toEqual([
          "check",
          "token-refresh",
          "token-exchange",
          "token-refresh",
          "token-exchange",
          "pod",
        ]);
        expect(ctx.up.ofKind("pod")[0]?.headers.authorization === `Bearer ${fresh}`, "pod = 둘째 교환 토큰").toBe(true);
        expectLog(second, "proxy", "identity-admin", "exchanged");
      } else {
        ctx.up.on("token-exchange", unusable);
        const out = await run(ctx, "logout", logoutReq(s));
        expectProblem(out, 503, "upstream-unavailable", ROUTE_PATH.logout);
        assertResponseHeaders("logout", "logout-deleted", out.res, { endSession: true });
        expectEndSession(ctx, out.res);
        expect(ctx.up.kinds(), "호출 = 확인 → refresh → 교환 → RFC 7009(/sessions/revoke 0)").toEqual([
          "check",
          "token-refresh",
          "token-exchange",
          "rfc7009",
        ]);
        expect(ctx.up.ofKind("rfc7009")[0]?.form?.get("token") === issued.refresh[0], "RFC 7009 token = 회전된 새 refresh").toBe(true);
        expectLog(out, "logout", "authentik", "error");
      }
    },
  );
});

// ── 교환 캐시 수명(설계 D4-8 — 저장 시각 + (min(expires_in, 300) − 30) s · 0 이하면 넣지 않는다) ───────────────────────────

describe("교환 캐시 — 수명 min(expires_in, 300) − 30 s가 0 이하인 교환은 넣지 않는다(설계 D4-8 · 계약 :33)", () => {
  it("gw-ca-3 [교환 expires_in 30] 수명 0 → 교환 캐시에 넣지 않는다 — 500 ms 뒤 같은 세션의 프록시가 다시 refresh · 교환한다(exchanged) · 대조: expires_in 31(수명 1 s)이면 500 ms 뒤 적중(cache_hit)", async () => {
    const ctx = await setup();
    standard(ctx, { exchangeTtl: 30 });
    let s = await mintSession(ctx);
    const first = await run(ctx, "proxy", proxyReq(s));
    expect(first.status, "첫 프록시 200").toBe(200);
    expectLog(first, "proxy", "identity-admin", "exchanged");
    s = follow(s, first);
    ctx.clock.t = T0 + 500;
    const second = await run(ctx, "proxy", proxyReq(s));
    expect(second.status, "500 ms 뒤 프록시 200").toBe(200);
    expect(ctx.up.kinds(), "둘째 = 확인 캐시 적중 → 교환 캐시 미스(refresh → 교환) → pod").toEqual([
      "check",
      "token-refresh",
      "token-exchange",
      "pod",
      "token-refresh",
      "token-exchange",
      "pod",
    ]);
    expectLog(second, "proxy", "identity-admin", "exchanged");

    const control = await setup();
    standard(control, { exchangeTtl: 31 });
    let c = await mintSession(control);
    const warm = await run(control, "proxy", proxyReq(c));
    expect(warm.status, "대조: 첫 프록시 200").toBe(200);
    c = follow(c, warm);
    control.clock.t = T0 + 500;
    const hit = await run(control, "proxy", proxyReq(c));
    expect(hit.status, "대조: 500 ms 뒤 프록시 200").toBe(200);
    expect(control.up.kinds(), "대조: 둘째 = 두 캐시 적중 → pod").toEqual(["check", "token-refresh", "token-exchange", "pod", "pod"]);
    expectLog(hit, "proxy", "identity-admin", "cache_hit");
  });
});

// ── 상류 호출기 — 본문 상한에서 원천 취소 · 이미 울린 abort(C-19 o · C-8 ③) ─────────────────────────────────────────────

describe("상류 호출기 — 본문 상한에서 원천 취소 · 이미 울린 abort도 본문 판독을 끝낸다(C-19 o · C-8 ③ · 계약 :81 · :87)", () => {
  it("gw-to-2 [pod 본문 2 MiB] 상류 본문이 1 MiB를 넘는 순간 읽기를 끊고 원천을 취소한다 — 64 KiB × 32 조각(읽기 요청마다 한 조각) → 503 upstream_unavailable · rotated 꼴(회전 쿠키) · 원천 취소 1 · 끝까지 읽지 않는다 · 로그 (proxy, identity-admin, exchanged)", async () => {
    const CHUNK = 65536;
    const CHUNKS = 32;
    expect(CHUNK * CHUNKS, "시험 입력 대조(본문 2 MiB — 상한 1 MiB의 두 배)").toBe(2 * 1048576);
    const source = { pulls: 0, canceled: 0 };
    const ctx = await setup({
      wrapFetch: (inner) => async (request) => {
        const res = await inner(request); // 가짜 상류가 호출을 기록한다(C8 헤더 이름 · redirect manual 불변식 그대로)
        if (new URL(request.url).pathname !== "/tenants/me") return res;
        await res.body?.cancel(); // 표준 pod 응답의 본문은 버리고 같은 200 application/json으로 큰 본문을 싣는다
        let sent = 0;
        const body = new ReadableStream<Uint8Array>(
          {
            pull(controller) {
              source.pulls += 1;
              if (sent >= CHUNKS) {
                controller.close();
                return;
              }
              sent += 1;
              controller.enqueue(new Uint8Array(CHUNK).fill(0x20));
            },
            cancel() {
              source.canceled += 1;
            },
          },
          { highWaterMark: 0 }, // 읽기 요청이 와야 pull이 돈다
        );
        return new Response(body, { status: 200, headers: [["content-type", "application/json"]] });
      },
    });
    const issued = standard(ctx);
    const s = await mintSession(ctx);
    const out = await run(ctx, "proxy", proxyReq(s));
    expectProblem(out, 503, "upstream-unavailable", PROXY_ME);
    assertResponseHeaders("proxy", "rotated", out.res);
    await expectRotated(ctx, out, s, issued.refresh[0]);
    expect(source.canceled, "상한을 넘는 순간 원천 취소 1").toBe(1);
    expect(source.pulls < CHUNKS, "끝까지 읽지 않는다").toBe(true);
    expect(ctx.up.kinds()).toEqual(["check", "token-refresh", "token-exchange", "pod"]);
    expectLog(out, "proxy", "identity-admin", "exchanged");
  });

  it(
    "gw-to-3 [abort 뒤 이행] pod 통로가 abort를 듣고서야 유효 200 application/json으로 이행해도(본문 판독 시작 때 abort가 이미 울렸다) 2999 ms 미결 · 3000 ms에 503 upstream_unavailable · 늦은 본문 중계 0 · rotated 꼴(회전 쿠키) · 로그 (proxy, identity-admin, exchanged)",
    async () => {
      const late = fake("late-pod-body");
      const ctx = await setup({
        wrapFetch: (inner) => async (request) => {
          const res = await inner(request); // 가짜 상류가 호출을 기록한다(C8 헤더 이름 · redirect manual 불변식 그대로)
          if (new URL(request.url).pathname !== "/tenants/me") return res;
          await res.body?.cancel();
          await new Promise<void>((resolve) => {
            if (request.signal.aborted) resolve();
            else request.signal.addEventListener("abort", () => resolve(), { once: true });
          });
          return new Response(JSON.stringify({ tenant_id: late }), { status: 200, headers: [["content-type", "application/json"]] });
        },
      });
      const issued = standard(ctx);
      const s = await mintSession(ctx);
      const out = await expectTimeoutAt3s(ctx, "pod", () => run(ctx, "proxy", proxyReq(s)));
      expectProblem(out, 503, "upstream-unavailable", PROXY_ME);
      assertResponseHeaders("proxy", "rotated", out.res);
      await expectRotated(ctx, out, s, issued.refresh[0]);
      expect(ctx.up.kinds(), "호출 = 확인 → refresh → 교환 → pod(재시도 0)").toEqual(["check", "token-refresh", "token-exchange", "pod"]);
      expectNoNeedles(ctx, [out], { "late pod body": late });
      expectLog(out, "proxy", "identity-admin", "exchanged");
    },
    BODY_ABORT_TIMEOUT_MS,
  );
});

// ── logout — 상류 성공 판정 · 교환 캐시 적중의 RFC 7009(계약 :41 · 설계 D4-9 · 판정 K-9) ─────────────────────────────────

describe("logout — 상류 성공은 2xx 전체 · 교환 캐시 적중에서도 RFC 7009는 쿠키의 refresh 토큰(계약 :41 · 설계 D4-9 · 판정 K-9)", () => {
  it.each([
    ["/sessions/revoke 204", "sessions-revoke"],
    ["RFC 7009 204", "rfc7009"],
  ] as Array<[string, "sessions-revoke" | "rfc7009"]>)(
    "gw-rv-1 [%s] 그 호출이 204(2xx)여도 성공 → logout 204 · logout-deleted 꼴 + x-end-session-url · 호출 [check, token-refresh, token-exchange, sessions-revoke, rfc7009]",
    async (_l, kind) => {
      const ctx = await setup();
      standard(ctx);
      ctx.up.on(kind, empty(204));
      const s = await mintSession(ctx);
      const out = await run(ctx, "logout", logoutReq(s));
      expect(out.status, "204").toBe(204);
      assertResponseHeaders("logout", "logout-deleted", out.res, { endSession: true });
      expectEndSession(ctx, out.res);
      expect(ctx.up.kinds()).toEqual(["check", "token-refresh", "token-exchange", "sessions-revoke", "rfc7009"]);
      expectLog(out, "logout", "authentik", "exchanged");
    },
  );

  it("gw-rv-2 [교환 캐시 적중] 프록시가 교환 캐시를 채운 뒤(회전 쿠키를 따라) logout → 204 · /sessions/revoke = 캐시의 교환 토큰 · RFC 7009 token = 쿠키의 refresh 토큰(교환 토큰 아님) · 내부 refresh는 프록시의 1회뿐 · 로그 (logout, authentik, cache_hit)", async () => {
    const ctx = await setup();
    const issued = standard(ctx);
    let s = await mintSession(ctx);
    const first = await run(ctx, "proxy", proxyReq(s));
    expect(first.status, "프록시 200 — 교환 캐시에 그 세션 항목을 둔다").toBe(200);
    s = follow(s, first);
    const followed = await unseal(keyOf(ctx), s.value);
    expect(
      followed.payload.refresh_token === issued.refresh[0] && s.claims.refresh_token !== issued.refresh[0],
      "시험 입력 대조(따라간 쿠키 = 회전된 refresh · 처음 쿠키의 값과 다르다)",
    ).toBe(true);
    const out = await run(ctx, "logout", logoutReq(s));
    expect(out.status, "204").toBe(204);
    assertResponseHeaders("logout", "logout-deleted", out.res, { endSession: true });
    expect(ctx.up.kinds(), "프록시 = 확인 → refresh → 교환 → pod / logout = 두 캐시 적중 → /sessions/revoke → RFC 7009").toEqual([
      "check",
      "token-refresh",
      "token-exchange",
      "pod",
      "sessions-revoke",
      "rfc7009",
    ]);
    expect(ctx.up.count("token-refresh"), "캐시 적중 — 내부 refresh는 프록시의 1회뿐").toBe(1);
    expect(ctx.up.ofKind("sessions-revoke")[0]?.headers.authorization === `Bearer ${issued.exchanged[0]}`, "/sessions/revoke = 캐시의 교환 토큰").toBe(true);
    expect(ctx.up.ofKind("rfc7009")[0]?.form?.get("token") === issued.refresh[0], "RFC 7009 token = 쿠키의 refresh 토큰(회전된 값)").toBe(true);
    expectLog(out, "logout", "authentik", "cache_hit");
  });
});

// ══ 리뷰 고침 — 새 describe(컨트롤러 판정 N-2 · 처음부터 초록 — 빨강은 정적 맵에 POST 항목을 더한 변이 사본에서 본다) ══════════════════════

// ── 프록시 정적 맵(계약 proxy 행 인증 칸 「세션 + CSRF(비-GET)」 — proxy 핸들러에는 CSRF 판정이 없다: 맵이 GET뿐이라 비-GET은 경로 판정 404로 닫힌다) ──

describe("프록시 정적 맵 — 항목의 메서드는 GET뿐이다(비-GET 항목은 CSRF 판정을 먼저 넣은 뒤에만 · 계약 proxy 행 · 판정 N-2)", () => {
  it("gw-px-8 [정적 맵 메서드] PROXY_MAP의 모든 항목(pod · 경로)의 메서드 = GET · 항목 1개 이상(공허 방지) · 대조: 지금 맵의 경로 집합 = 계약 그대로 {/tenants/me, /session/check}", () => {
    const entries = [...PROXY_MAP].flatMap(([pod, target]) => [...target.paths].map(([path, method]) => ({ pod, path, method })));
    expect(entries.length >= 1, "항목 1개 이상(공허 방지)").toBe(true);
    expect(
      entries.filter((entry) => entry.method !== "GET").map((entry) => `${entry.pod} ${entry.path}`),
      "GET이 아닌 항목(pod 경로) — 비-GET을 더하려면 계약 proxy 행대로 CSRF 판정을 세션 쿠키 판정 뒤에 먼저 넣는다",
    ).toEqual([]);
    expect(entries.map((entry) => entry.path).sort(), "대조: 지금 맵의 경로 집합 = 계약 SP-1 맵").toEqual(["/session/check", "/tenants/me"]);
  });
});
