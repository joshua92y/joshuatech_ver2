// apps/web/tests/bff-cache.test.ts — T092 isolate 캐시 모듈 단위(시험 먼저 · vitest — 조각 ④부터 조각마다 더한다).
//
// 정본: specs/003-platform-foundation/design/t092-design.md — C-27(캐시 모듈 · 항목 상한의 주입 자리) · D4-8 「캐시 모듈」 ·
//   D9 「cc — tests/bff-cache.test.ts」. 계약 contracts/bff-api.md :33 · :78 · :89–:90(isolate 메모리 캐시 둘 — 폐기 확인 · 교환).
// 조각 ④: 상한 · 만료 쓸기 · 덮어쓰기 · TTL 경계 · 지우기(작은 상한을 공장 인자로 직접 준다).
// 조각 ⑤: 배선 cc-4 — gateway의 두 캐시(폐기 확인 · 교환)가 CACHE_MAX_ENTRIES를 쓰는지 본다(bff/constants를 대역으로 바꿔 gateway를
//   다시 적재 — 설계 C-27 · D4-8). 이 사례는 가짜 상류를 지나므로 그 describe에만 파일 수준 불변식(전역 fetch 0 · console 0 · 하류
//   redirect manual · 헤더 이름 C8)을 건다.
// 빨강(조각 ④ 첫 실행): ../src/lib/bff/cache 부재로 이 파일의 수집이 실패한다(설계 D9 — 이 파일은 조각 ④에서 처음 생긴다 · 이때만 인정).
// 빨강(조각 ⑤ 첫 실행): proxy 핸들러가 아직 고정 503만 내므로 cc-4가 단언 실패한다(상태) — 적재 · 구문 오류가 아니다.
// ⑩+ 생존 변이 사례(컨트롤러 판정 M-1 · 묶음 MD 제안): cc-5 — 수명 0 이하인 교환은 캐시에 넣지 않는다(넣는 순간 만료인 항목이 상한에서
//   유효 항목을 비우지 않는다 · 설계 D4-8). 지금 구현에서 처음부터 초록이다(지금 동작을 고정한다) · 올바른 이유의 빨강은 변이 사본에서 본다.
// 사례 이름 규칙(설계 D9 · 판정 R-11): 「<id> + 공백」으로 시작 · id 뒤에 다른 사례 id를 적지 않는다 · describe 이름에는 사례 id 꼴을
//   쓰지 않는다(조각 판정 정규식이 전체 이름에 걸린다).
// 캐시 값은 문자열 · 수 · 불리언뿐이다(설계 C-8 ⑤) — 사례도 그 꼴만 넣는다. 시계는 인자로 준다(모듈은 주입 의존을 모른다).

import { describe, expect, it, vi } from "vitest";

import { TOKEN_TYPE_ACCESS, json } from "../src/lib/__tests__/fake-upstream";
import { installFileInvariants } from "../src/lib/__tests__/invariants";
import { fake } from "../src/lib/__tests__/needles";
import { createBoundedCache } from "../src/lib/bff/cache";
import { type Ctx, type Out, type Session, expectLog, follow, mintSession, proxyReq, run, setup, standard } from "./helpers/gateway-harness";

/** 임의 기준 시각(epoch ms) — 캐시는 시계를 인자로만 받는다 */
const T = Date.UTC(2026, 11, 2, 0, 0, 0);

describe("isolate 캐시 공장 — 항목 상한 · 만료(C-27 · 설계 D4-8)", () => {
  it("cc-1 상한에서 항목이 모두 만료 전 — 넷째 새 키를 넣으면 비운 뒤 넷째만(크기 1) · 앞 셋은 미스 · 넷째는 적중", () => {
    const cache = createBoundedCache<string>(3);
    for (const key of ["a", "b", "c"]) cache.set(key, `value-${key}`, T + 60_000, T);
    expect(cache.size(), "상한까지 셋").toBe(3);
    for (const key of ["a", "b", "c"]) {
      expect(cache.get(key, T), `공허 방지: 상한에 닿은 뒤에도 ${key}는 적중`).toBe(`value-${key}`);
    }

    cache.set("d", "value-d", T + 60_000, T);
    expect(cache.size(), "만료 항목이 없어 비운 뒤 넷째만").toBe(1);
    for (const key of ["a", "b", "c"]) {
      expect(cache.get(key, T), `${key}는 비워졌다`).toBeUndefined();
    }
    expect(cache.get("d", T)).toBe("value-d");
  });

  it("cc-2 상한에서 만료 항목이 섞임 — 새 키를 넣으면 만료 항목만 지워져 크기 3 · 유효 둘과 새 키 모두 적중(비우지 않는다)", () => {
    const cache = createBoundedCache<boolean>(3);
    cache.set("stale", true, T + 10, T);
    cache.set("a", true, T + 60_000, T);
    cache.set("b", false, T + 60_000, T);
    const now = T + 10; // stale: expiresAt <= now → 만료
    expect(cache.size(), "상한에 닿음(만료 항목은 아직 읽지 않아 남아 있다)").toBe(3);

    cache.set("c", true, now + 2000, now);
    expect(cache.size(), "만료 하나만 지우고 새 키를 넣었다").toBe(3);
    expect(cache.get("a", now)).toBe(true);
    expect(cache.get("b", now)).toBe(false);
    expect(cache.get("c", now)).toBe(true);
    expect(cache.get("stale", now)).toBeUndefined();
    expect(cache.size()).toBe(3);
  });

  it("cc-3 덮어쓰기 · TTL 경계 · 지우기 — 상한에서 같은 키를 다시 넣어도 크기 그대로(비우지 않는다) · expiresAt − 1 적중 · expiresAt 미스(읽을 때 사라진다) · delete 뒤 미스", () => {
    const cache = createBoundedCache<number>(2);
    cache.set("a", 1, T + 100, T);
    cache.set("b", 2, T + 100, T);
    expect(cache.size(), "상한까지 둘").toBe(2);

    cache.set("a", 3, T + 200, T);
    expect(cache.size(), "같은 키 덮어쓰기 — 크기 그대로").toBe(2);
    expect(cache.get("b", T), "다른 항목이 남아 있다(비우지 않았다)").toBe(2);

    expect(cache.get("a", T + 199), "expiresAt − 1 적중(덮어쓴 값 · 새 만료 시각)").toBe(3);
    expect(cache.get("a", T + 200), "expiresAt 미스").toBeUndefined();
    expect(cache.size(), "만료 항목은 읽을 때 사라진다").toBe(1);

    cache.delete("b");
    expect(cache.get("b", T), "delete 뒤 미스").toBeUndefined();
    expect(cache.size()).toBe(0);
  });
});

/** 서로 다른 세션 셋으로 프록시를 한 번씩 부르고(시계는 그대로 — 두 캐시의 항목이 모두 살아 있다) 첫 세션(회전 쿠키를 따라간 것)으로 다시 부른다. */
async function revisitFirstOfThree(ctx: Ctx): Promise<{ again: Out; kinds: string[] }> {
  standard(ctx);
  const followed: Session[] = [];
  for (let i = 0; i < 3; i += 1) {
    const s = await mintSession(ctx);
    const out = await run(ctx, "proxy", proxyReq(s));
    expect(out.status, `세션 ${i + 1} 프록시 200`).toBe(200);
    followed.push(follow(s, out));
  }
  const before = ctx.up.calls.length;
  const again = await run(ctx, "proxy", proxyReq(followed[0]));
  expect(again.status, "첫 세션 재요청 200").toBe(200);
  return { again, kinds: ctx.up.kinds().slice(before) };
}

describe("isolate 캐시 배선 — gateway의 두 캐시가 CACHE_MAX_ENTRIES를 쓴다(C-27 · 설계 D4-8)", () => {
  installFileInvariants();

  it("cc-4 bff/constants 대역(CACHE_MAX_ENTRIES = 2 · 나머지 export는 실제 것)으로 다시 적재한 gateway — 세션 셋 뒤 첫 세션 재요청은 확인 · 교환 캐시가 모두 비워져 [check, token-refresh, token-exchange, pod] · exchanged / 대조: 실제 상수는 [pod] · cache_hit", async () => {
    vi.doMock("../src/lib/bff/constants", async (importOriginal) => ({
      ...(await importOriginal<typeof import("../src/lib/bff/constants")>()),
      CACHE_MAX_ENTRIES: 2,
    }));
    vi.resetModules();
    try {
      const constants = await import("../src/lib/bff/constants");
      expect(constants.CACHE_MAX_ENTRIES, "대역 상수가 적재된다(공허 방지)").toBe(2);
      const doubled = await import("../src/lib/gateway");
      const small = await revisitFirstOfThree(await setup({ create: doubled.createGateway }));
      expect(small.kinds, "상한 2 — 셋째 세션이 두 캐시를 비웠다").toEqual(["check", "token-refresh", "token-exchange", "pod"]);
      expectLog(small.again, "proxy", "identity-admin", "exchanged");
    } finally {
      vi.doUnmock("../src/lib/bff/constants");
      vi.resetModules();
    }

    const control = await revisitFirstOfThree(await setup());
    expect(control.kinds, "대조: 실제 상수(10,000) — 두 캐시가 적중").toEqual(["pod"]);
    expectLog(control.again, "proxy", "identity-admin", "cache_hit");
  });
});

/** 교환 응답 처리기 — 부를 때마다 새 교환 토큰 · expires_in = ttl(초) */
function exchangeReply(ttl: number): () => ReturnType<typeof json> {
  return () => json(200, { access_token: fake("xt"), issued_token_type: TOKEN_TYPE_ACCESS, token_type: "Bearer", expires_in: ttl });
}

describe("isolate 캐시 배선 — 수명 0 이하인 교환은 교환 캐시에 넣지 않는다(상한에서 유효 항목을 비우지 않는다 · 설계 D4-8)", () => {
  installFileInvariants();

  it("cc-5 bff/constants 대역(CACHE_MAX_ENTRIES = 2)으로 다시 적재한 gateway — 세션 A · B(expires_in 300) 뒤 C(expires_in 30 — 수명 0)의 프록시, A 재요청 = [check, pod] · cache_hit(확인 캐시만 상한에서 비워졌고 교환 캐시의 A · B는 그대로)", async () => {
    vi.doMock("../src/lib/bff/constants", async (importOriginal) => ({
      ...(await importOriginal<typeof import("../src/lib/bff/constants")>()),
      CACHE_MAX_ENTRIES: 2,
    }));
    vi.resetModules();
    try {
      const constants = await import("../src/lib/bff/constants");
      expect(constants.CACHE_MAX_ENTRIES, "대역 상수가 적재된다(공허 방지)").toBe(2);
      const doubled = await import("../src/lib/gateway");
      const ctx = await setup({ create: doubled.createGateway });
      standard(ctx);
      // 차례: A(300) · B(300) · C(30) — 넷째(300)는 A의 교환 항목이 비워졌을 때만 쓰인다
      ctx.up.on("token-exchange", [exchangeReply(300), exchangeReply(300), exchangeReply(30), exchangeReply(300)]);
      let a = await mintSession(ctx);
      const b = await mintSession(ctx);
      const c = await mintSession(ctx);
      const first = await run(ctx, "proxy", proxyReq(a));
      expect(first.status, "세션 A 프록시 200").toBe(200);
      a = follow(a, first);
      expect((await run(ctx, "proxy", proxyReq(b))).status, "세션 B 프록시 200").toBe(200);
      const third = await run(ctx, "proxy", proxyReq(c));
      expect(third.status, "세션 C 프록시 200").toBe(200);
      expectLog(third, "proxy", "identity-admin", "exchanged");
      const before = ctx.up.calls.length;
      const again = await run(ctx, "proxy", proxyReq(a));
      expect(again.status, "A 재요청 200").toBe(200);
      expect(ctx.up.kinds().slice(before), "A 재요청 — 확인 캐시만 상한에서 비워졌고(확인 호출) 교환 캐시는 A · B 그대로(refresh · 교환 0)").toEqual([
        "check",
        "pod",
      ]);
      expectLog(again, "proxy", "identity-admin", "cache_hit");
    } finally {
      vi.doUnmock("../src/lib/bff/constants");
      vi.resetModules();
    }
  });
});
