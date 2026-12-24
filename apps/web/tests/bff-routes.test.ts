// apps/web/tests/bff-routes.test.ts — T092 BFF 라우트 파일 일곱 · 서버 진입점 인벤토리(시험 먼저 · vitest · 조각 ⑦).
//
// 정본: specs/003-platform-foundation/design/t092-design.md — D5(라우트 파일 일곱 · 표 — 키 · 어댑터 상대 경로) · C-6(라우트 파일 꼴 — import
//   하나 · force-dynamic · 표준 메서드 일곱 · 금지 문자열) · D2(서버 진입점은 app/route.ts + BFF 일곱이 전부) · D9 「rf」. 계약
//   contracts/bff-api.md :47(이 일곱이 BFF 라우트의 전부 · 표준 메서드 일곱을 같은 핸들러로) · .claude/rules/web.md :21 · :32.
// 선례: tests/root-route.test.ts rt-4(원문 판독 · 모듈 지정자 판독식 · 존재 단언 뒤 적재) · tests/boundary.test.ts(임시 트리 · mkdtempSync —
//   끝나면 지운다).
// rf-4는 어댑터를 그 사례 안에서만 대역으로 바꾼다(vi.doMock + vi.resetModules — 끝나면 vi.doUnmock). rf-2 · rf-5는 실제 어댑터를 쓴다 —
//   vitest에는 Cloudflare 맥락이 없어 getCloudflareContext()가 던지므로 env는 대체 원천 {}다(rf-5 = h-8 꼴).
// 전역 fetch는 「불리면 던짐」 대역이고 console 다섯 메서드는 엿보며 조용히 한다(실제 어댑터가 요청 줄 · 설정 무효 줄을 console.log로 낸다).
// 빨강(조각 ⑦ 첫 실행): 라우트 파일 부재 → 인벤토리 단언 실패 · 라우트마다 존재 단언 실패(적재는 존재 단언 뒤에만 한다).
//   판독식 양성 짝(임시 트리 · 심은 말뭉치)은 구현과 무관해 처음부터 초록이다 — 판독식의 빨강은 변이(bm-39)로 본다(bff-source의 판독식 짝 선례).
// 사례 이름 규칙(설계 D9 · 판정 R-11): 「<id> + 공백」으로 시작 · it.each 행은 「<id> [<행 이름>] …」(라우트 이름) · id 뒤에 다른 사례 id를
//   적지 않는다. describe 이름에는 사례 id 꼴을 쓰지 않는다.
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 · 파일 · 규칙 · 토큰 이름뿐이다.
// T100 보정 2026-12-17(설계 t100-design.md D6 · C-2 — 지우지 않고 새 불변식으로): 루트의 instrumentation-client.ts(브라우저 Sentry 진입 —
//   Next가 브라우저에서만 돌리는 클라이언트 진입이라 서버 진입점이 아니다)가 생겼다. rf-1 ④는 「middleware · proxy · instrumentation(서버 훅) 0 ·
//   instrumentation-client = 루트의 instrumentation-client.ts 정확히 하나」로 바꾼다 — 판독식 SPECIAL_NAME과 rf-6 양성 짝은 그대로다(src/ 바로 아래의
//   두 번째 instrumentation-client · instrumentation.*은 여전히 잡힌다). 그 파일의 import 간선은 boundary.test.ts sn-2가 본다.

import { existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, statSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

import { afterEach, beforeEach, describe, expect, it, type MockInstance, vi } from "vitest";

import { PROBLEM_BASE, mediaType } from "./helpers/gateway-harness";

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL("..", import.meta.url));

type RouteKey = "login" | "callback" | "logout" | "refresh" | "session" | "health" | "proxy";
type RouteModule = typeof import("../app/api/auth/login/route.ts");

/** D5 표 — 라우트 키 · 파일(apps/web 기준) · 어댑터 상대 경로 */
const ROUTE_FILES: ReadonlyArray<readonly [RouteKey, string, string]> = [
  ["login", "app/api/auth/login/route.ts", "../../../../src/lib/bff-adapter"],
  ["callback", "app/api/auth/callback/route.ts", "../../../../src/lib/bff-adapter"],
  ["logout", "app/api/auth/logout/route.ts", "../../../../src/lib/bff-adapter"],
  ["refresh", "app/api/auth/refresh/route.ts", "../../../../src/lib/bff-adapter"],
  ["session", "app/api/session/route.ts", "../../../src/lib/bff-adapter"],
  ["health", "app/api/health/route.ts", "../../../src/lib/bff-adapter"],
  ["proxy", "app/api/proxy/[pod]/[...path]/route.ts", "../../../../../src/lib/bff-adapter"],
];

/** 라우트 모듈 적재기(문자열 그대로의 동적 import — 존재 단언 뒤에만 부른다) */
const ROUTE_MODULES: Readonly<Record<RouteKey, () => Promise<RouteModule>>> = {
  login: () => import("../app/api/auth/login/route.ts"),
  callback: () => import("../app/api/auth/callback/route.ts"),
  logout: () => import("../app/api/auth/logout/route.ts"),
  refresh: () => import("../app/api/auth/refresh/route.ts"),
  session: () => import("../app/api/session/route.ts"),
  health: () => import("../app/api/health/route.ts"),
  proxy: () => import("../app/api/proxy/[pod]/[...path]/route.ts"),
};

/** BFF 밖 유일한 서버 경로(T091 — FR-027) */
const ROOT_ROUTE_FILE = "app/route.ts";
const PROXY_FILE = "app/api/proxy/[pod]/[...path]/route.ts";

/** 표준 메서드 일곱(계약 :47) */
const STANDARD_METHODS = ["GET", "HEAD", "OPTIONS", "POST", "PUT", "PATCH", "DELETE"] as const;
/** 라우트 모듈의 export 이름(정렬 — 정확히 dynamic + 표준 메서드 일곱) */
const ROUTE_EXPORTS = [...STANDARD_METHODS, "dynamic"].sort();
/** 정확히 한 번 */
const FORCE_DYNAMIC = "export const dynamic = 'force-dynamic'";
/** C-6 금지 문자열(원문 — 주석 포함) */
const ROUTE_BANNED = ["runtime", "revalidate", "next/headers", "next/server", "cookies(", "NextResponse", "params", "fetch(", "process.env", "console."];

/** 인벤토리 판독식(D2 · 판정 R-9 · F-16 · G-15) — 확장자 여덟 */
const ROUTE_NAME = /^route\.(?:ts|tsx|js|jsx|mjs|cjs|mts|cts)$/;
/** Next가 루트 · src/ 바로 아래에서 읽는 진입점 이름(Next 16의 미들웨어 파일 이름 proxy 포함) */
const SPECIAL_NAME = /^(?:(?:middleware|proxy)\.|instrumentation)/;
/** 그 자리에서 허용하는 진입점 하나 — 브라우저 Sentry 진입(T100 · 서버 진입점 아님) */
const CLIENT_INSTRUMENTATION_FILE = "instrumentation-client.ts";
/** Next 메타데이터 라우트 이름의 코드 파일(NX is-metadata-route getCompiledRegexes — 숫자 접미 0–1자) */
const METADATA_NAME = /^(?:sitemap|robots|manifest|(?:icon|apple-icon|opengraph-image|twitter-image)\d?)\.(?:ts|tsx|js|jsx|mjs|cjs|mts|cts)$/;
/** 훑기에서 빼는 디렉터리(어느 깊이든) */
const EXCLUDED_DIRS = new Set(["node_modules", ".next", ".open-next"]);

const CONSOLE_METHODS = ["log", "info", "warn", "error", "debug"] as const;

let consoleSpies: MockInstance[] = [];
let globalFetch: MockInstance | undefined;
const temps: string[] = [];

beforeEach(() => {
  const stub = vi.fn(async () => {
    throw new Error("global fetch called — the route tests make no upstream calls");
  });
  vi.stubGlobal("fetch", stub);
  globalFetch = stub;
  consoleSpies = CONSOLE_METHODS.map((m) => vi.spyOn(console, m).mockImplementation(() => undefined));
});

afterEach(() => {
  for (const spy of consoleSpies) spy.mockRestore();
  consoleSpies = [];
  const calls = globalFetch?.mock.calls.length ?? 0;
  vi.unstubAllGlobals();
  for (const dir of temps.splice(0)) rmSync(dir, { recursive: true, force: true });
  expect(calls, "전역 fetch 0(라우트 시험은 상류를 부르지 않는다)").toBe(0);
});

// ── 도우미 ─────────────────────────────────────────────────────────────────────────────────────────────────

/** apps/web 기준 rel의 원문 — 없으면 존재 단언으로 실패한다(빨강의 이유) */
function readWeb(rel: string, id: string): string {
  const abs = join(WEB, rel);
  expect(existsSync(abs), `${id} apps/web/${rel} 실재`).toBe(true);
  return readFileSync(abs, "utf8");
}

/** 존재 단언 뒤에만 적재한다 */
async function loadRoute(key: RouteKey, file: string, id: string): Promise<RouteModule> {
  expect(existsSync(join(WEB, file)), `${id} apps/web/${file} 실재`).toBe(true);
  return await ROUTE_MODULES[key]();
}

/** 원문에서 needle이 나오는 횟수(겹치지 않게) */
function countOf(source: string, needle: string): number {
  let count = 0;
  for (let at = source.indexOf(needle); at !== -1; at = source.indexOf(needle, at + needle.length)) count += 1;
  return count;
}

/** 원문에 든 금지 문자열 */
function bannedIn(source: string): string[] {
  return ROUTE_BANNED.filter((token) => source.includes(token));
}

/** 원문의 모듈 지정자 — 정적 import · export … from · 부수 효과 import · 동적 import() · require()(주석 속 꼴도 센다 — rt-4 선례) */
function moduleSpecifiers(source: string): string[] {
  return [...source.matchAll(/\b(?:from|import|require)\s*\(?\s*(['"`])([^'"`]*)\1/g)].map((m) => m[2]);
}

/** root 아래 파일(root 기준 / 구분 경로 · 제외 디렉터리는 어느 깊이든 건너뛴다) */
function filesUnder(root: string, rel = ""): string[] {
  const out: string[] = [];
  for (const entry of readdirSync(rel === "" ? root : join(root, rel), { withFileTypes: true })) {
    const child = rel === "" ? entry.name : `${rel}/${entry.name}`;
    if (entry.isDirectory()) {
      if (!EXCLUDED_DIRS.has(entry.name)) out.push(...filesUnder(root, child));
    } else if (entry.isFile()) {
      out.push(child);
    }
  }
  return out;
}

interface Inventory {
  /** 이름이 route.<확장자 여덟>인 파일 전부 */
  routeFiles: string[];
  /** app/api/ 아래 파일 전부 */
  apiFiles: string[];
  /** Next가 읽는 두 자리(루트 · src/)의 pages 디렉터리 */
  pagesDirs: string[];
  /** 루트 · src/ 바로 아래의 middleware.* · proxy.* · instrumentation* 파일 */
  specialFiles: string[];
  /** app/ · src/app/ 아래(어디서든)의 메타데이터 라우트 코드 파일 */
  metadataFiles: string[];
}

function baseName(rel: string): string {
  return rel.slice(rel.lastIndexOf("/") + 1);
}

function dirName(rel: string): string {
  const at = rel.lastIndexOf("/");
  return at === -1 ? "" : rel.slice(0, at);
}

/** 서버 진입점 인벤토리(D2 · 판정 R-9) — 결과는 정렬된 경로 목록 */
function inventory(root: string): Inventory {
  const files = filesUnder(root);
  return {
    routeFiles: files.filter((rel) => ROUTE_NAME.test(baseName(rel))).sort(),
    apiFiles: files.filter((rel) => rel.startsWith("app/api/")).sort(),
    pagesDirs: ["pages", "src/pages"].filter((rel) => existsSync(join(root, rel)) && statSync(join(root, rel)).isDirectory()),
    specialFiles: files.filter((rel) => (dirName(rel) === "" || dirName(rel) === "src") && SPECIAL_NAME.test(baseName(rel))).sort(),
    metadataFiles: files.filter((rel) => (rel.startsWith("app/") || rel.startsWith("src/app/")) && METADATA_NAME.test(baseName(rel))).sort(),
  };
}

// ── 사례 ───────────────────────────────────────────────────────────────────────────────────────────────────

describe("BFF 라우트 파일 · 서버 진입점(설계 D5 · C-6 · D2 · 계약 :47)", () => {
  it("rf-1 서버 진입점 인벤토리 — apps/web 전체(node_modules · .next · .open-next 제외): route.<확장자 여덟> = 정확히 여덟(app/route.ts + D5 일곱) · app/api/ 아래 파일 = 그 일곱 · pages/ 0(루트 · src/) · 루트 · src/ 바로 아래 middleware.* · proxy.* · instrumentation.* 0 · instrumentation-client = 루트의 instrumentation-client.ts 하나(T100 보정) · app/ · src/app/ 아래 메타데이터 라우트 코드 파일 0", () => {
    const found = inventory(WEB);
    const bff = ROUTE_FILES.map(([, file]) => file).sort();
    expect(found.routeFiles, "rf-1 ① route.* 파일 = app/route.ts + BFF 일곱").toEqual([ROOT_ROUTE_FILE, ...bff].sort());
    expect(found.apiFiles, "rf-1 ② app/api/ 아래 파일 = BFF 일곱(그 밖 0)").toEqual(bff);
    expect(found.pagesDirs, "rf-1 ③ pages/ 0").toEqual([]);
    expect(found.specialFiles, "rf-1 ④ middleware · proxy · instrumentation 0 · instrumentation-client = 루트 하나(T100 보정 — 브라우저 진입)").toEqual([CLIENT_INSTRUMENTATION_FILE]);
    expect(found.metadataFiles, "rf-1 ④ 메타데이터 라우트 코드 파일 0").toEqual([]);
  });

  it.each(ROUTE_FILES)(
    "rf-2 [%s] export — 모듈 키 = 정확히 dynamic + 표준 메서드 일곱 · dynamic = force-dynamic · 일곱 메서드가 같은 함수",
    async (key, file) => {
      const mod = (await loadRoute(key, file, `rf-2 [${key}]`)) as unknown as Record<string, unknown>;
      expect(Object.keys(mod).sort(), `rf-2 [${key}] export 이름`).toEqual(ROUTE_EXPORTS);
      expect(mod.dynamic, `rf-2 [${key}] dynamic`).toBe("force-dynamic");
      const handlers = STANDARD_METHODS.map((method) => mod[method]);
      expect(typeof handlers[0], `rf-2 [${key}] GET은 함수`).toBe("function");
      expect(handlers.every((handler) => handler === handlers[0]), `rf-2 [${key}] 일곱 메서드가 같은 함수`).toBe(true);
    },
  );

  it.each(ROUTE_FILES)(
    "rf-3 [%s] 원문 — export const dynamic = 'force-dynamic' 정확히 한 번 · 금지 문자열(C-6) 0 · import 지정자 = D5 표의 어댑터 상대 경로 하나",
    (key, file, adapterPath) => {
      const source = readWeb(file, `rf-3 [${key}]`);
      expect(countOf(source, FORCE_DYNAMIC), `rf-3 [${key}] force-dynamic 정확히 한 번`).toBe(1);
      expect(bannedIn(source), `rf-3 [${key}] 금지 문자열(이름)`).toEqual([]);
      expect(moduleSpecifiers(source), `rf-3 [${key}] import 지정자`).toEqual([adapterPath]);
    },
  );

  it.each(ROUTE_FILES)(
    "rf-4 [%s] 위임 — 어댑터 대역: 자기 키로 bffRoute를 정확히 한 번 부르고 · 일곱 메서드가 받은 Request를 그대로 넘기고 받은 Response를 그대로 돌려준다",
    async (key, file) => {
      expect(existsSync(join(WEB, file)), `rf-4 [${key}] apps/web/${file} 실재`).toBe(true);
      const sentinel = new Response(null, { status: 299 });
      const handler = vi.fn(async (_request: Request): Promise<Response> => sentinel);
      const bffRoute = vi.fn((_name: string) => handler);
      vi.doMock("../src/lib/bff-adapter", () => ({ bffRoute }));
      vi.resetModules();
      try {
        const mod = (await ROUTE_MODULES[key]()) as unknown as Record<string, (request: Request) => Promise<Response>>;
        expect(bffRoute.mock.calls.length, `rf-4 [${key}] bffRoute 정확히 한 번`).toBe(1);
        expect(bffRoute.mock.calls[0], `rf-4 [${key}] bffRoute 인자 = 자기 키`).toEqual([key]);
        for (const method of STANDARD_METHODS) {
          const request = new Request(`https://site.example.test/probe/${method.toLowerCase()}`, { method });
          const response = await mod[method](request);
          expect(response === sentinel, `rf-4 [${key}] ${method} — 받은 Response 그대로`).toBe(true);
          expect(handler.mock.calls.at(-1)?.[0] === request, `rf-4 [${key}] ${method} — 받은 Request 그대로`).toBe(true);
        }
        expect(handler.mock.calls.length, `rf-4 [${key}] 어댑터 핸들러 일곱 번`).toBe(STANDARD_METHODS.length);
      } finally {
        vi.doUnmock("../src/lib/bff-adapter");
        vi.resetModules();
      }
    },
  );

  it("rf-5 h-8 꼴(실제 사슬 · 맥락 없음) — 프록시 라우트 GET /api/proxy/not-a-pod/x → 404 · application/problem+json · type not-found · request_id = x-request-id · nosniff · Set-Cookie 0", async () => {
    vi.resetModules();
    const mod = await loadRoute("proxy", PROXY_FILE, "rf-5");
    const res = await mod.GET(new Request("http://127.0.0.1:3000/api/proxy/not-a-pod/x"));
    expect(res.status, "rf-5 404").toBe(404);
    expect(mediaType(res), "rf-5 problem content-type").toBe("application/problem+json");
    const body = (await res.json()) as Record<string, unknown>;
    expect(body.type, "rf-5 type not-found").toBe(`${PROBLEM_BASE}not-found`);
    expect(body.request_id === res.headers.get("x-request-id") && typeof body.request_id === "string", "rf-5 request_id = x-request-id").toBe(true);
    expect(res.headers.get("x-content-type-options"), "rf-5 nosniff").toBe("nosniff");
    expect(res.headers.getSetCookie().length, "rf-5 Set-Cookie 0").toBe(0);
  });

  it("rf-6 판독식 양성 짝(임시 트리 · 심은 말뭉치) — 인벤토리가 심은 진입점을 하나씩 모두 잡고 node_modules/ · .next/ 아래 같은 이름과 깊은 자리의 src/lib/bff/routes/proxy.ts는 잡지 않는다 · 원문 판독식이 심은 금지 문자열(C-6)을 하나씩 모두 잡는다", () => {
    const root = mkdtempSync(join(tmpdir(), "jt-bff-routes-"));
    temps.push(root);
    const planted = {
      route: ["app/x/route.ts", "src/app/y/route.js"],
      pages: ["pages/api/a.ts", "src/pages/b.tsx"],
      special: ["middleware.ts", "src/proxy.ts", "instrumentation.ts", "src/instrumentation-client.ts"],
      metadata: ["app/sitemap.ts", "app/[lang]/opengraph-image.tsx", "app/icon1.tsx"],
    };
    const ignored = [
      "node_modules/pkg/route.ts",
      "node_modules/middleware.ts",
      "node_modules/pkg/app/sitemap.ts",
      ".next/server/app/route.js",
      ".next/proxy.ts",
      ".next/app/icon.tsx",
      "src/lib/bff/routes/proxy.ts",
    ];
    for (const rel of [...planted.route, ...planted.pages, ...planted.special, ...planted.metadata, ...ignored]) {
      mkdirSync(dirname(join(root, rel)), { recursive: true });
      writeFileSync(join(root, rel), "// planted\n");
    }
    const found = inventory(root);
    expect(found.routeFiles, "rf-6 route.* — 심은 둘만(제외 자리 0)").toEqual([...planted.route].sort());
    expect(found.apiFiles, "rf-6 app/api/ 아래 0").toEqual([]);
    expect(found.pagesDirs, "rf-6 pages/ 두 자리").toEqual(["pages", "src/pages"]);
    expect(found.specialFiles, "rf-6 루트 · src/ 바로 아래 진입점 넷(깊은 자리 · 제외 자리 0)").toEqual([...planted.special].sort());
    expect(found.metadataFiles, "rf-6 메타데이터 라우트 코드 파일 셋(제외 자리 0)").toEqual([...planted.metadata].sort());

    for (const token of ROUTE_BANNED) {
      expect(bannedIn(`const value = 1; // ${token} planted`), `rf-6 심은 금지 문자열을 잡는다: ${token}`).toEqual([token]);
    }
    expect(bannedIn("import { bffRoute } from '../src/lib/bff-adapter';\nexport const GET = bffRoute('login');"), "rf-6 허용 꼴은 잡지 않는다").toEqual([]);
    expect(countOf(`${FORCE_DYNAMIC};\n${FORCE_DYNAMIC};`, FORCE_DYNAMIC), "rf-6 두 번 쓴 선언을 2로 센다").toBe(2);
    expect(
      moduleSpecifiers("import { bffRoute } from '../x';\nimport { NextResponse } from 'next/server';\nconst m = await import('node:fs');"),
      "rf-6 지정자 판독식이 정적 · 동적 import를 모두 읽는다",
    ).toEqual(["../x", "next/server", "node:fs"]);
  });
});
