// apps/web/tests/root-route.test.ts — T091 조각 ③(시험 먼저 · vitest). 짝 구현 = apps/web/app/route.ts(GET / → 302 /<lang>)
//   · apps/web/src/i18n/negotiate.ts(Accept-Language → Lang · 순수).
//
// 정본: specs/003-platform-foundation/design/t091-design.md — D10(`app/route.ts` · negotiate) · D14 ③ rt-1–rt-4 · §0-3 C-7.
//   계약: contracts/bff-api.md :97(T091 보정 — `/` 응답 꼴) · :3(BFF 밖 유일한 서버 경로 — 상태 · 쿠키 · 상류 호출 0) · spec FR-027.
// ROOT_CASES는 e2e/lib/site.ts:158–:166(h-4)의 일곱 헤더 값을 이 시험의 자기 상수로 옮긴 것이다(e2e를 import하지 않는다).
// 빨강(구현 전): 모듈 부재 → 존재 단언 실패(원문 읽기 · 동적 import는 존재 단언 뒤에만 돈다).
// 시험은 Next를 띄우지 않는다 — Route Handler의 GET을 표준 Request로 직접 부른다(D14 공통).
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 id · 규칙 · 기대 상수만이다(응답 값 0).
// 제어 문자는 String.fromCharCode로 만든다(편집 도구 · 셸이 날글자나 이스케이프를 바꾸지 않게).

import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

import { describe, expect, it } from 'vitest';

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL('..', import.meta.url));

const ROUTE_FILE = 'app/route.ts';
const NEGOTIATE_FILE = 'src/i18n/negotiate.ts';

/** 요청 URL — h-4 로컬 꼴(응답 location은 이 origin에 기대지 않는다 — 상대 참조) */
const ROOT_URL = 'http://127.0.0.1:3000/';

type Locale = 'ko' | 'en' | 'ja';

/** e2e/lib/site.ts:158–:166 ROOT_CASES — 시험 자기 상수(값 그대로 옮김) */
const ROOT_CASES: readonly { id: string; acceptLanguage: string | null; expect: '/ko' | '/en' | '/ja' }[] = [
  { id: 'r1', acceptLanguage: 'ko', expect: '/ko' },
  { id: 'r2', acceptLanguage: 'ko-KR,ko;q=0.9,en;q=0.8', expect: '/ko' },
  { id: 'r3', acceptLanguage: 'en-US,en;q=0.9', expect: '/en' },
  { id: 'r4', acceptLanguage: 'ja,en;q=0.5', expect: '/ja' },
  { id: 'r5', acceptLanguage: null, expect: '/ko' },
  { id: 'r6', acceptLanguage: 'fr-FR,fr;q=0.9', expect: '/ko' },
  { id: 'r7', acceptLanguage: 'fr, en;q=0.5, ja;q=0.8', expect: '/ja' },
];

/** rt-1 응답 헤더 이름(정확 — set-cookie 0 · 그 밖 헤더 0) */
const ROOT_RESPONSE_HEADERS = ['cache-control', 'location', 'vary'];

/** 시험 소스에 날글자 · 이스케이프로 쓰지 않는 글자(머리 주석) */
const TAB = String.fromCharCode(0x09);

/**
 * rt-2 협상 표 — 설계 D14 ③ rt-2 사례(n1–n13) + 짝(n14 · n15 — 기본값 ko와 가르는 사례) +
 * 꼴 사례(n16–n24 — 설계 D10 「RFC 9110 §12.5.4 꼴 · 소수 셋째 자리까지 · 꼴 밖이면 그 항목을 버린다」).
 */
const NEGOTIATE_CASES: readonly { name: string; header: string | null; expect: Locale }[] = [
  { name: 'n1 * → ko(* 건너뜀)', header: '*', expect: 'ko' },
  { name: 'n2 en;q=0 → ko(q=0 제외)', header: 'en;q=0', expect: 'ko' },
  { name: 'n3 EN-us → en(주 태그 · 대소문자 무관)', header: 'EN-us', expect: 'en' },
  { name: 'n4 ja;q=0.8, en;q=0.9 → en(q 내림차순)', header: 'ja;q=0.8, en;q=0.9', expect: 'en' },
  { name: 'n5 en-GB;q=0.5, ja;q=0.5 → en(동률 = 원래 순서)', header: 'en-GB;q=0.5, ja;q=0.5', expect: 'en' },
  { name: 'n6 ja;q=abc → ko(꼴 밖 버림)', header: 'ja;q=abc', expect: 'ko' },
  { name: 'n7 en;q=1.5 → ko(꼴 밖 버림)', header: 'en;q=1.5', expect: 'ko' },
  { name: "n8 '' → ko", header: '', expect: 'ko' },
  { name: 'n9 공백만(SP · HTAB) → ko', header: `  ${TAB} `, expect: 'ko' },
  { name: 'n10 null → ko', header: null, expect: 'ko' },
  { name: 'n11 zh-Hant-TW → ko', header: 'zh-Hant-TW', expect: 'ko' },
  { name: 'n12 ko-KR → ko', header: 'ko-KR', expect: 'ko' },
  { name: 'n13 ja;q=abc, en;q=0.5 → en(꼴 밖 항목만 버리고 다음을 본다)', header: 'ja;q=abc, en;q=0.5', expect: 'en' },
  { name: 'n14 짝: *, ja;q=0.5 → ja(*는 맞춤이 아니라 건너뜀)', header: '*, ja;q=0.5', expect: 'ja' },
  { name: 'n15 짝: ko-KR, en;q=0.9 → ko(주 태그로 맞춤 — 기본값이 아니다)', header: 'ko-KR, en;q=0.9', expect: 'ko' },
  { name: 'n16 en;q=0.001 → en(셋째 자리 · 0 아님)', header: 'en;q=0.001', expect: 'en' },
  { name: 'n17 en;q=0.0001 → ko(넷째 자리 = 꼴 밖)', header: 'en;q=0.0001', expect: 'ko' },
  { name: 'n18 en;q=1.000 → en', header: 'en;q=1.000', expect: 'en' },
  { name: 'n19 en;q=1.001 → ko(1 뒤는 0만)', header: 'en;q=1.001', expect: 'ko' },
  { name: 'n20 en ; q=0.5 → en(; 앞뒤 OWS)', header: 'en ; q=0.5', expect: 'en' },
  { name: 'n21 en;Q=0.5 → en(ABNF 글자열은 대소문자 무관 — RFC 5234 §2.3)', header: 'en;Q=0.5', expect: 'en' },
  { name: 'n22 en;level=1 → ko(q 밖 매개변수 = 꼴 밖)', header: 'en;level=1', expect: 'ko' },
  { name: 'n23 en- → ko(빈 하위 태그 = 범위 꼴 밖 — RFC 4647 §2.1)', header: 'en-', expect: 'ko' },
  { name: 'n24 en;q= → ko(빈 q)', header: 'en;q=', expect: 'ko' },
];

/** rt-4 app/route.ts 원문에 없어야 하는 것(설계 rt-4 다섯 + 상류 호출 0의 `fetch(`) */
const ROUTE_BANNED = ['revalidate', 'generateStaticParams', 'next/headers', 'cookies(', 'NextResponse', 'fetch('];
/** rt-4 정확히 한 번 */
const FORCE_DYNAMIC = "export const dynamic = 'force-dynamic'";

type RouteModule = typeof import('../app/route.ts');
type NegotiateModule = typeof import('../src/i18n/negotiate.ts');
type NegotiateFn = NegotiateModule['negotiate'];

// ---------- 도우미 ----------

function check(cond: boolean, label: string): void {
  expect(cond, label).toBe(true);
}

/** apps/web 기준 rel의 원문 — 없으면 존재 단언으로 실패한다(빨강의 이유) */
function readWeb(rel: string, id: string): string {
  const abs = join(WEB, rel);
  check(existsSync(abs), `${id} apps/web/${rel} 존재`);
  return readFileSync(abs, 'utf8');
}

/** 존재 단언 뒤에만 동적 import한다 */
async function loadRoute(id: string): Promise<RouteModule> {
  check(existsSync(join(WEB, ROUTE_FILE)), `${id} apps/web/${ROUTE_FILE} 존재`);
  return await import('../app/route.ts');
}

async function loadNegotiate(id: string): Promise<NegotiateModule> {
  check(existsSync(join(WEB, NEGOTIATE_FILE)), `${id} apps/web/${NEGOTIATE_FILE} 존재`);
  return await import('../src/i18n/negotiate.ts');
}

/** 협상 결과 — 던지면 표지(실패 메시지에 오류 값이 실리지 않게) */
function outcomeOf(negotiate: NegotiateFn, header: string | null): string {
  try {
    return negotiate(header);
  } catch {
    return '(던짐)';
  }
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

/** 원문의 모듈 지정자 — 정적 import · export … from · 부수 효과 import · 동적 import() · require()(주석 속 꼴도 센다 — 닫힌 쪽) */
function moduleSpecifiers(source: string): string[] {
  return [...source.matchAll(/\b(?:from|import|require)\s*\(?\s*(['"`])([^'"`]*)\1/g)].map((match) => match[2]);
}

// ---------- app/route.ts(D10 · C-7) ----------

describe('app/route.ts — GET / → 302 /<lang>(D10 · C-7)', () => {
  it('rt-1 ROOT_CASES 7 — GET(new Request(…)) → 302 · location 정확(/ko · /en · /ja) · vary accept-language · cache-control no-store · set-cookie 0 · 본문 0바이트', async () => {
    const { GET } = await loadRoute('rt-1');
    check(ROOT_CASES.length === 7, 'rt-1 사례 수 = 7(site.ts:158–:166)');
    for (const c of ROOT_CASES) {
      const request = new Request(ROOT_URL, c.acceptLanguage === null ? {} : { headers: { 'accept-language': c.acceptLanguage } });
      check(request.headers.get('accept-language') === c.acceptLanguage, `rt-1 ${c.id}: 시험 입력 대조(요청 accept-language)`);
      const response = await GET(request);
      check(response.status === 302, `rt-1 ${c.id}: status 302`);
      check(response.headers.get('location') === c.expect, `rt-1 ${c.id}: location = ${c.expect}(상대 · 정확)`);
      check(response.headers.get('vary') === 'accept-language', `rt-1 ${c.id}: vary = accept-language`);
      check(response.headers.get('cache-control') === 'no-store', `rt-1 ${c.id}: cache-control = no-store`);
      check(response.headers.get('set-cookie') === null, `rt-1 ${c.id}: set-cookie 0`);
      check(response.headers.getSetCookie().length === 0, `rt-1 ${c.id}: getSetCookie() 0`);
      check(
        isDeepStrictEqual([...response.headers.keys()].sort(), ROOT_RESPONSE_HEADERS),
        `rt-1 ${c.id}: 응답 헤더 이름 = cache-control · location · vary(그 밖 0)`,
      );
      check((await response.arrayBuffer()).byteLength === 0, `rt-1 ${c.id}: 본문 0바이트`);
    }
  });

  it("rt-4 정적 — app/route.ts 원문: export const dynamic = 'force-dynamic' 정확 한 번 · revalidate · generateStaticParams · next/headers · cookies( · NextResponse 0(+ fetch( 0 · import 지정자 = negotiate 하나 · export = GET · dynamic)", async () => {
    const source = readWeb(ROUTE_FILE, 'rt-4');
    check(
      isDeepStrictEqual(bannedIn(ROUTE_BANNED.join(' ')), ROUTE_BANNED),
      'rt-4 판독식 대조: 심은 금지 문자열을 모두 잡는다',
    );
    check(countOf(`${FORCE_DYNAMIC};${FORCE_DYNAMIC}`, FORCE_DYNAMIC) === 2, 'rt-4 판독식 대조: 두 번 쓴 선언을 2로 센다');
    check(countOf(source, FORCE_DYNAMIC) === 1, "rt-4 export const dynamic = 'force-dynamic' 정확 한 번");
    const banned = bannedIn(source);
    check(banned.length === 0, `rt-4 금지 문자열 0 — 나옴: ${banned.join(' · ')}`);
    check(
      isDeepStrictEqual(moduleSpecifiers(source), ['../src/i18n/negotiate']),
      'rt-4 import 지정자 = 정확히 ../src/i18n/negotiate(next/server · next/headers 0 — 상태 · 쿠키 · 상류 호출 0)',
    );
    const route = await loadRoute('rt-4');
    check(route.dynamic === 'force-dynamic', "rt-4 모듈 값 dynamic = 'force-dynamic'");
    check(isDeepStrictEqual(Object.keys(route).sort(), ['GET', 'dynamic']), 'rt-4 export 이름 = 정확히 GET · dynamic');
  });
});

// ---------- src/i18n/negotiate.ts(D10) ----------

describe('src/i18n/negotiate.ts — Accept-Language 협상(D10)', () => {
  it('rt-2 협상 표 — * · q=0 · 주 태그 대소문자 무관 · q 내림차순 · 동률 원래 순서 · 꼴 밖 버림 · 빈 값 · null · 미지원 → ko(+ 짝 · 꼴 사례)', async () => {
    const { negotiate } = await loadNegotiate('rt-2');
    const wrong = NEGOTIATE_CASES.filter(({ header, expect: want }) => outcomeOf(negotiate, header) !== want).map(({ name }) => name);
    check(wrong.length === 0, `rt-2 협상 표 — 어긋난 사례: ${wrong.join(' · ')}`);
  });

  it('rt-3 상한 — 앞 32항목이 모두 미지원이고 33번째가 en → ko(33번째를 보지 않는다) · 짝: 32번째 en → en · 긴 헤더(항목 1,000) → 결과 · 던짐 0', async () => {
    const { negotiate } = await loadNegotiate('rt-3');
    const unsupported = (count: number): string[] => Array.from({ length: count }, () => 'fr');
    check(outcomeOf(negotiate, [...unsupported(32), 'en'].join(',')) === 'ko', 'rt-3 33번째 en → ko(33번째를 보지 않는다)');
    check(outcomeOf(negotiate, [...unsupported(31), 'en'].join(',')) === 'en', 'rt-3 짝: 32번째 en → en(32번째까지 본다)');
    const longUnsupported = Array.from({ length: 1000 }, () => 'fr;q=0.5').join(', ');
    check(outcomeOf(negotiate, longUnsupported) === 'ko', 'rt-3 항목 1,000(모두 미지원) → ko · 던짐 0');
    const longLeadingJa = ['ja', ...Array.from({ length: 999 }, () => 'en;q=0.5')].join(', ');
    check(outcomeOf(negotiate, longLeadingJa) === 'ja', 'rt-3 항목 1,000(첫 항목 ja) → ja · 던짐 0');
  });
});
