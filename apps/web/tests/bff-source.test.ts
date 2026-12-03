// apps/web/tests/bff-source.test.ts — T092 BFF 원문 규율(정적 판독 · 주석 포함 · 시험 먼저 · vitest).
//
// 정본: specs/003-platform-foundation/design/t092-design.md — C-16(② gateway 쪽 금지 토큰 · ③ import 허용 목록) · D9 「sg」.
//   선례: apps/web/tests/root-route.test.ts rt-4(원문 판독 · 모듈 지정자 판독식) · apps/web/tests/boundary.test.ts(심은 말뭉치 양성 짝).
// 조각 ①: sg-1(범위) · sg-2(금지 토큰) · sg-3(import 허용 목록) · sg-4(판독식 양성 짝). 조각 ⑦: sg-5(어댑터 — 실재 · import 지정자 정확히
//   둘 · Node 환경 변수 접근 0 — 대체 원천은 {}다: C-3 · C-16 ③ · C-25 · C-26이 목록을 넓히지 않았다).
// 빨강(조각 ① 첫 실행): gateway 쪽 파일이 없어 sg-1 범위 단언이 실패한다(sg-2 · sg-3도 빈 범위라 실패 — 빈 목록이면 뜻이 없다).
//   sg-2 · sg-3은 범위가 생기면 처음부터 초록이다(위반이 아직 없다) — 판독식의 빨강은 sg-4의 심은 말뭉치와 변이(bm-41)로 본다.
// 빨강(조각 ⑦ 첫 실행): src/lib/bff-adapter.ts 부재 → sg-5 실재 단언 실패.
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 id · 파일 · 토큰 이름 · 지정자만이다.

import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

import { describe, expect, it } from "vitest";

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL("..", import.meta.url));

/** gateway 쪽 범위(C-16 · D9 sg-1): 공개 표면 한 파일 + 내부 디렉터리 아래 .ts 전부 */
const GATEWAY_FILE = "src/lib/gateway.ts";
const BFF_DIR = "src/lib/bff";
/** sg-1 하한(공허 방지 · 범위 축소 방지) */
const MIN_FILES = 3;
/** 런타임 접점(어댑터 — gateway 쪽 범위 밖 · 자기 규율은 sg-5) */
const ADAPTER_FILE = "src/lib/bff-adapter.ts";
/** 어댑터 import 지정자(정렬 — 정확히 둘 · C-16 ③) */
const ADAPTER_SPECIFIERS = ["./gateway", "@opennextjs/cloudflare"];

// ---------- 범위 ----------

/** apps/web 기준 rel 디렉터리 아래 .ts 파일(재귀 · apps/web 기준 / 구분 경로) */
function tsFilesUnder(rel: string): string[] {
  const abs = join(WEB, rel);
  if (!existsSync(abs)) return [];
  const out: string[] = [];
  for (const entry of readdirSync(abs, { withFileTypes: true })) {
    const child = `${rel}/${entry.name}`;
    if (entry.isDirectory()) out.push(...tsFilesUnder(child));
    else if (entry.isFile() && entry.name.endsWith(".ts")) out.push(child);
  }
  return out;
}

/** gateway 쪽 파일 = src/lib/gateway.ts(있으면) + src/lib/bff/**\/*.ts */
function gatewaySideFiles(): string[] {
  const head = existsSync(join(WEB, GATEWAY_FILE)) ? [GATEWAY_FILE] : [];
  return [...head, ...tsFilesUnder(BFF_DIR)].sort();
}

function readWeb(rel: string): string {
  return readFileSync(join(WEB, rel), "utf8");
}

// ---------- 판독식(C-16 ②) ----------

/** 부분 일치로 잡는 금지 토큰(주석 · 문자열 안도 센다 — 닫힌 쪽) */
const PLAIN_TOKENS: readonly string[] = [
  "console.",
  "process.",
  "Date.now",
  "Math.random",
  "AbortSignal.timeout",
  "globalThis.fetch",
  "next/",
  "@opennextjs/",
  "node:",
  "performance.now",
  "setInterval",
  "Object.freeze(",
];

/** 맨 fetch( — 바로 앞 글자가 . 도 식별자 글자도 아닌 것(deps.fetch( · prefetch(는 아니다) */
const BARE_FETCH = "fetch(";
const IDENT_OR_DOT = /[A-Za-z0-9_$.]/;
/** 인자 없는 new Date() — new Date(deps.now())는 아니다 */
const NEW_DATE_NO_ARGS = /\bnew\s+Date\s*\(\s*\)/;
/** 전역 Buffer(낱말 경계 — ArrayBuffer · BufferSource는 아니다) */
const GLOBAL_BUFFER = /\bBuffer\b/;
/** 스트림 중계 — new Response( 호출의 첫 인자에 .body */
const STREAM_RELAY = /\bnew\s+Response\s*\(\s*[^,)]*\.body\b/;

/** 판독식이 내는 토큰 이름(PLAIN_TOKENS 밖의 넷) */
const LABEL_BARE_FETCH = "맨 fetch(";
const LABEL_NEW_DATE = "인자 없는 new Date()";
const LABEL_BUFFER = "전역 Buffer";
const LABEL_STREAM_RELAY = "new Response(<첫 인자>.body";

function hasBareFetch(source: string): boolean {
  for (let at = source.indexOf(BARE_FETCH); at !== -1; at = source.indexOf(BARE_FETCH, at + 1)) {
    if (at === 0 || !IDENT_OR_DOT.test(source[at - 1])) return true;
  }
  return false;
}

/** 원문에 든 금지 토큰 이름(없으면 []) */
function forbiddenIn(source: string): string[] {
  const found = PLAIN_TOKENS.filter((token) => source.includes(token));
  if (hasBareFetch(source)) found.push(LABEL_BARE_FETCH);
  if (NEW_DATE_NO_ARGS.test(source)) found.push(LABEL_NEW_DATE);
  if (GLOBAL_BUFFER.test(source)) found.push(LABEL_BUFFER);
  if (STREAM_RELAY.test(source)) found.push(LABEL_STREAM_RELAY);
  return found;
}

// ---------- 판독식(C-16 ③) ----------

/** 원문의 모듈 지정자 — 정적 import · export … from · 부수 효과 import · 동적 import() · require()(주석 속 꼴도 센다 — 닫힌 쪽 · rt-4 선례) */
function moduleSpecifiers(source: string): string[] {
  return [...source.matchAll(/\b(?:from|import|require)\s*\(?\s*(['"`])([^'"`]*)\1/g)].map((m) => m[2]);
}

/** gateway 쪽 허용 지정자 = jose 또는 상대 경로(./ · ../) */
function isAllowedSpecifier(specifier: string): boolean {
  return specifier === "jose" || specifier.startsWith("./") || specifier.startsWith("../");
}

function disallowedSpecifiers(source: string): string[] {
  return moduleSpecifiers(source).filter((specifier) => !isAllowedSpecifier(specifier));
}

// ---------- 사례 ----------

describe("BFF gateway 쪽 원문 규율(C-16 — 정적 판독 · 주석 포함)", () => {
  it("sg-1 범위 — src/lib/gateway.ts 실재 · src/lib/gateway.ts + src/lib/bff/**/*.ts 파일 3개 이상", () => {
    expect(existsSync(join(WEB, GATEWAY_FILE)), "sg-1 src/lib/gateway.ts 실재").toBe(true);
    expect(gatewaySideFiles().length, "sg-1 gateway 쪽 파일 수 ≥ 3").toBeGreaterThanOrEqual(MIN_FILES);
  });

  it("sg-2 금지 토큰 — gateway 쪽 원문(주석 포함)에 C-16 ② 토큰 0(맨 fetch( · 인자 없는 new Date() · performance.now · setInterval · 전역 Buffer · 스트림 중계 · Object.freeze( 포함)", () => {
    const files = gatewaySideFiles();
    expect(files.length > 0, "sg-2 범위가 비어 있지 않다(빈 목록이면 뜻이 없다)").toBe(true);
    const violations = files.flatMap((file) => forbiddenIn(readWeb(file)).map((token) => `${file}: ${token}`));
    expect(violations, "sg-2 금지 토큰(파일: 토큰 이름)").toEqual([]);
  });

  it("sg-3 import 허용 목록 — gateway 쪽 지정자 = jose 또는 ./ · ../ 로 시작하는 것만(next/ · @opennextjs/ · node: 0)", () => {
    const files = gatewaySideFiles();
    expect(files.length > 0, "sg-3 범위가 비어 있지 않다(빈 목록이면 뜻이 없다)").toBe(true);
    const specifiers = files.flatMap((file) => moduleSpecifiers(readWeb(file)));
    expect(specifiers.length > 0, "sg-3 판독한 지정자가 있다(공허 방지)").toBe(true);
    const violations = files.flatMap((file) => disallowedSpecifiers(readWeb(file)).map((specifier) => `${file}: ${specifier}`));
    expect(violations, "sg-3 허용 밖 지정자(파일: 지정자)").toEqual([]);
  });

  it("sg-4 판독식 양성 짝 — 심은 금지 토큰 · 지정자를 하나씩 잡고, 허용 꼴(deps.fetch( · 속성 꼴 fetch 선언 · new Date(deps.now()) · ArrayBuffer)은 잡지 않는다", () => {
    // [잡아야 하는 토큰 이름, 심은 글자열]
    const planted: Array<[string, string]> = [
      ["console.", "console.log(line);"],
      ["process.", "const v = process.env.X;"],
      ["Date.now", "const t = Date.now();"],
      ["Math.random", "const r = Math.random();"],
      ["AbortSignal.timeout", "const s = AbortSignal.timeout(3000);"],
      ["globalThis.fetch", "const f = globalThis.fetch;"],
      ["next/", "// next/headers is not used here"],
      ["@opennextjs/", "// @opennextjs/cloudflare context"],
      ["node:", "// node:crypto timing-safe compare"],
      ["performance.now", "const p = performance.now();"],
      ["setInterval", "setInterval(sweep, 1000);"],
      ["Object.freeze(", "const init = Object.freeze({ redirect: 'manual' });"],
      [LABEL_BARE_FETCH, "const res = await fetch(url, init);"],
      [LABEL_BARE_FETCH, "fetch(request)"],
      [LABEL_BARE_FETCH, "return (fetch(request));"],
      [LABEL_NEW_DATE, "const d = new Date();"],
      [LABEL_NEW_DATE, "const d = new Date( );"],
      [LABEL_BUFFER, "const b = Buffer.from(bytes).toString('hex');"],
      [LABEL_STREAM_RELAY, "return new Response(upstream.body, { status: 200 });"],
      [LABEL_STREAM_RELAY, "return new Response(res.body.pipeThrough(t), init);"],
    ];
    for (const [label, text] of planted) {
      expect(forbiddenIn(text).includes(label), `sg-4 심은 토큰을 잡는다: ${label}`).toBe(true);
    }

    const allowed = [
      "const res = await deps.fetch(request);",
      "fetch: (req: Request) => Promise<Response>;",
      "const ts = new Date(deps.now()).toISOString();",
      "const view = new Uint8Array(new ArrayBuffer(8));",
      "function digest(data: BufferSource): void {}",
      "return new Response(JSON.stringify(body), { status: 200 });",
      "router.prefetch(href);",
    ];
    for (const [i, text] of allowed.entries()) {
      expect(forbiddenIn(text), `sg-4 허용 꼴 #${i + 1}은 잡지 않는다`).toEqual([]);
    }

    const plantedSpecifiers = [
      "import { headers } from 'next/headers';",
      "import { getCloudflareContext } from '@opennextjs/cloudflare';",
      "import { createHash } from 'node:crypto';",
      "const m = await import('next/server');",
      "const fs = require('node:fs');",
      "export { compactDecrypt } from 'jose/jwe';",
      'import "zod";',
    ];
    for (const [i, text] of plantedSpecifiers.entries()) {
      expect(disallowedSpecifiers(text).length, `sg-4 심은 지정자 #${i + 1}을 잡는다`).toBe(1);
    }

    const allowedSpecifiers = [
      "import { CompactEncrypt, compactDecrypt } from 'jose';",
      "import { PROXY_MAP } from './bff/constants';",
      "export { AUTHORIZE_SCOPE } from './bff/constants';",
      "import type { GatewayDeps } from '../gateway';",
    ];
    for (const [i, text] of allowedSpecifiers.entries()) {
      expect(moduleSpecifiers(text).length, `sg-4 허용 지정자 #${i + 1}을 판독한다(공허 방지)`).toBe(1);
      expect(disallowedSpecifiers(text), `sg-4 허용 지정자 #${i + 1}은 잡지 않는다`).toEqual([]);
    }
  });
});

describe("BFF 어댑터 원문 규율(C-16 ③ — 정적 판독 · 주석 포함)", () => {
  it("sg-5 어댑터 — src/lib/bff-adapter.ts 실재 · import 지정자 = 정확히 @opennextjs/cloudflare · ./gateway 둘 · 원문에 process. 0(대체 원천은 {} — 정적 짝)", () => {
    expect(existsSync(join(WEB, ADAPTER_FILE)), "sg-5 src/lib/bff-adapter.ts 실재").toBe(true);
    const source = readWeb(ADAPTER_FILE);
    expect(moduleSpecifiers(source).sort(), "sg-5 import 지정자(정확히 둘)").toEqual(ADAPTER_SPECIFIERS);
    expect(source.includes("process."), "sg-5 원문에 process. 0").toBe(false);
  });
});
