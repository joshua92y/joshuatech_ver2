// apps/web/tests/image-fallback.test.ts — T091 조각 ②(시험 먼저 · vitest). 짝 구현 = apps/web/src/lib/image-fallback.ts(순수 처리기)
//   · apps/web/src/design/components/CdnImage.tsx(감싸개 — 'use client' · 소비자 0) · apps/web/src/lib/image-loader.ts(il-5 — C-22 확장 ·
//   K-1 정확한 cdn 접두 · il-6 — K-2 · K-3 · K-11 루트 상대 닮은꼴 · il-7 — K-3 · K-11 cdn 원본 경로 닮은꼴).
//   로더 본체(C21)는 T089 src/lib/gateway.test.ts G0-2 · G14가 고정한다(그 시험은 고치지 않는다 — 읽기만).
//
// 정본: specs/003-platform-foundation/design/t091-design.md — D13 · D14 ② il-1–il-5 · §0-3 C-12 · C-22.
//   il-5의 K-1 사례 · il-6 · il-7은 컨트롤러 결정 K-1 · K-2 · K-3 · K-11(2026-11-30 — 조각 ② 고침 · 재고침 · 리뷰 고침 ①)이다(정정 노트 1–3 · 12).
//   계약: contracts/bff-api.md:100(「이미지 로더」 — T091 보정 2026-12-01 포함 · K-1 · K-2 · K-3 · K-11 문장까지) · spec FR-030.
// 빨강(구현 전): 대상 파일 부재 → 존재 단언 실패(동적 import는 존재 단언 뒤에만 돈다). 조각 ② 고침: il-6은 음성이 던지지 않아
//   빨강 · il-5의 K-1 사례는 이미 구현된 동작이라 로더의 cdn 판정을 잠시 URL origin 비교로 바꿔 빨강을 한 번 보고 되돌렸다.
//   조각 ② 재고침(K-3): il-6의 새 음성(점 세그먼트가 풀어 낸 경로를 `//`로 시작하게 하는 꼴) · il-7 음성이 던지지 않아 빨강.
//   리뷰 고침 ①(K-11): il-6 · il-7의 새 음성(풀어 낸 경로가 예약 경로 `/cdn-cgi/`로 시작 · cdn 원본의 첫 세그먼트에 `:`)이 던지지 않아 빨강.
// 처리기 시험은 DOM 없이 돈다 — 대상은 img의 세 속성(currentSrc 읽기 전용 · src · srcset)을 흉내 내고 쓰기를 이름으로 기록한다.
//   DOM에서는 같은 값을 다시 써도 이미지를 다시 받는다 — 그래서 「변경 0」은 「쓰기 0」으로 본다(끝없는 재시도 0).
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 id · 파일 · 규칙만이다. 거절 사례의 어긋남은 사례 이름과 까닭만 싣는다.
// 제어 문자 · 역슬래시는 String.fromCharCode로 만든다(편집 도구 · 셸이 날글자나 이스케이프를 바꾸지 않게).

import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

import { describe, expect, it } from 'vitest';

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL('..', import.meta.url));

const FALLBACK_FILE = 'src/lib/image-fallback.ts';
const LOADER_FILE = 'src/lib/image-loader.ts';
const CDN_IMAGE_FILE = 'src/design/components/CdnImage.tsx';

const CDN = 'https://cdn.joshuatech.dev';
/** cdn 원본(업로드 자산) */
const ORIGINAL = `${CDN}/notes/a.png`;
/** ORIGINAL의 변환 URL — 계약 bff-api.md:100 꼴을 로더 출력과 따로 적는다 */
const TRANSFORMED = `${CDN}/cdn-cgi/image/width=640,quality=75,format=auto,onerror=redirect/notes/a.png`;
/** srcset이 고른 다른 폭의 변환 URL */
const TRANSFORMED_320 = `${CDN}/cdn-cgi/image/width=320,quality=75,format=auto,onerror=redirect/notes/a.png`;

/** 시험 소스에 날글자 · 이스케이프로 쓰지 않는 글자(머리 주석) */
const BACKSLASH = String.fromCharCode(0x5c);
const TAB = String.fromCharCode(0x09);
const LF = String.fromCharCode(0x0a);
const CR = String.fromCharCode(0x0d);
const DEL = String.fromCharCode(0x7f);

type FallbackModule = typeof import('../src/lib/image-fallback.ts');
type LoaderModule = typeof import('../src/lib/image-loader.ts');

/** 처리기가 읽고 쓰는 img의 세 속성 */
type ImageFields = { currentSrc: string; src: string; srcset: string };

/** 로더 꼴 — 실제 로더와 판정 도우미 대조용 가짜 로더가 함께 맞춘다 */
type LoaderFn = (input: { src: string; width: number }) => string;

/** 거절 사례 — mark는 src에서 메시지에 실리면 안 되는 표지 조각이다(src 전체와 함께 본다) */
type RejectedCase = { name: string; src: string; mark: string };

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
async function loadFallback(id: string): Promise<FallbackModule> {
  check(existsSync(join(WEB, FALLBACK_FILE)), `${id} apps/web/${FALLBACK_FILE} 존재`);
  return await import('../src/lib/image-fallback.ts');
}

async function loadLoader(id: string): Promise<LoaderModule> {
  check(existsSync(join(WEB, LOADER_FILE)), `${id} apps/web/${LOADER_FILE} 존재`);
  return await import('../src/lib/image-loader.ts');
}

/**
 * img 흉내 — currentSrc는 읽기 전용이다(setter가 없는 접근자라 쓰면 던진다 — 구현 모듈은 ES 모듈이라 strict).
 * src · srcset 쓰기는 이름으로 기록한다. state는 브라우저 몫(원본을 고른 뒤의 currentSrc)을 시험이 흉내 낼 때만 쓴다.
 */
function fakeImage(init: ImageFields): { target: ImageFields; state: ImageFields; writes: string[] } {
  const state = { ...init };
  const writes: string[] = [];
  const target = {
    get currentSrc(): string {
      return state.currentSrc;
    },
    get src(): string {
      return state.src;
    },
    set src(value: string) {
      writes.push('src');
      state.src = value;
    },
    get srcset(): string {
      return state.srcset;
    },
    set srcset(value: string) {
      writes.push('srcset');
      state.srcset = value;
    },
  };
  return { target, state, writes };
}

/** 세 속성의 지금 값(접근자를 거쳐 읽는다) */
function fieldsOf(target: ImageFields): ImageFields {
  return { currentSrc: target.currentSrc, src: target.src, srcset: target.srcset };
}

/** 로더 출력 — 던지면 null(실패 메시지에 오류 값이 실리지 않게) */
function loadOrNull(loader: LoaderFn, src: string): string | null {
  try {
    return loader({ src, width: 64 });
  } catch {
    return null;
  }
}

/**
 * 로더의 거절 꼴 판정 — TypeError를 던지고 그 메시지에 입력 값(src 전체 · 표지 조각 mark)이 없으면 null,
 * 아니면 어긋난 까닭(값 없이)을 돌려준다.
 */
function rejectionFault(loader: LoaderFn, src: string, mark: string): string | null {
  let threw = false;
  let error: unknown;
  try {
    loader({ src, width: 64 });
  } catch (caught) {
    threw = true;
    error = caught;
  }
  if (!threw) return '던지지 않음';
  if (!(error instanceof TypeError)) return 'TypeError 아님';
  if (error.message.includes(src) || error.message.includes(mark)) return '메시지에 입력 값';
  return null;
}

/** 거절 사례들의 어긋남(사례 이름 + 까닭 — 값 없이)을 모은다 — 한 단언에 실어 빨강에서 어긋난 사례가 모두 보이게 한다 */
function rejectionFaults(loader: LoaderFn, cases: readonly RejectedCase[]): string[] {
  return cases.flatMap(({ name, src, mark }) => {
    const fault = rejectionFault(loader, src, mark);
    return fault === null ? [] : [`${name}(${fault})`];
  });
}

/** 판정 도우미 대조(부재 단언 「메시지에 입력 값 0」의 양성 짝 — D15): 어긋남 넷을 각각 잡고 값 없는 TypeError만 통과시킨다 */
function checkRejectionProbe(id: string): void {
  const src = '/probe/needle.png';
  const mark = 'needle';
  const label = `${id} 판정 도우미 대조`;
  const returns: LoaderFn = () => src;
  const throwsError: LoaderFn = () => {
    throw new Error('imageLoader: rejected');
  };
  const echoesSrc: LoaderFn = (input) => {
    throw new TypeError(`imageLoader: ${input.src}`);
  };
  const echoesMark: LoaderFn = () => {
    throw new TypeError(`imageLoader: ${mark}`);
  };
  const rejectsClean: LoaderFn = () => {
    throw new TypeError('imageLoader: rejected');
  };
  check(rejectionFault(returns, src, mark) === '던지지 않음', `${label}: 던지지 않음을 잡는다`);
  check(rejectionFault(throwsError, src, mark) === 'TypeError 아님', `${label}: TypeError 아닌 오류를 잡는다`);
  check(rejectionFault(echoesSrc, src, mark) === '메시지에 입력 값', `${label}: 메시지 속 src를 잡는다`);
  check(rejectionFault(echoesMark, src, mark) === '메시지에 입력 값', `${label}: 메시지 속 표지 조각을 잡는다`);
  check(rejectionFault(rejectsClean, src, mark) === null, `${label}: 값 없는 TypeError는 통과`);
}

/** 앞의 공백 · 주석(줄 주석 · 블록 주석)을 걷은 나머지 — 첫 문장 판독용 */
function stripLeadingTrivia(source: string): string {
  let rest = source;
  for (;;) {
    rest = rest.replace(/^\s+/, '');
    if (rest.startsWith('//')) {
      const end = rest.indexOf('\n');
      rest = end === -1 ? '' : rest.slice(end + 1);
    } else if (rest.startsWith('/*')) {
      const end = rest.indexOf('*/', 2);
      rest = end === -1 ? '' : rest.slice(end + 2);
    } else {
      return rest;
    }
  }
}

/** 원문의 모듈 지정자 — 정적 import · export … from · 부수 효과 import · 동적 import() · require()(주석 속 꼴도 센다 — 닫힌 쪽) */
function moduleSpecifiers(source: string): string[] {
  return [...source.matchAll(/\b(?:from|import|require)\s*\(?\s*(['"`])([^'"`]*)\1/g)].map((m) => m[2]);
}

/** 첫 문장 = 'use client' 지시문(작은 · 큰따옴표 — C-4) · 뒤는 `;` 또는 줄 끝 */
const USE_CLIENT_FIRST = /^(['"])use client\1[ \t]*(?:;|\r?\n|$)/;
/** next/image 기본 import — 지역 이름을 잡는다(이름 붙은 import가 함께 있어도 된다) */
const NEXT_IMAGE_DEFAULT_IMPORT = /^[ \t]*import[ \t]+([A-Za-z_$][\w$]*)(?:[ \t]*,[ \t]*\{[^}]*\})?[ \t]+from[ \t]*(['"])next\/image\2/m;
/** handleImageError를 ../../lib/image-fallback에서 가져온다 */
const HANDLER_IMPORT = /^[ \t]*import[ \t]*\{[^}]*\bhandleImageError\b[^}]*\}[ \t]*from[ \t]*(['"])\.\.\/\.\.\/lib\/image-fallback\1/m;
/** onError={(e) => handleImageError(e.currentTarget)} — 매개변수 이름 무관 · 괄호 선택 */
const ON_ERROR_CALLS_HANDLER = /\bonError=\{\s*\(?\s*([A-Za-z_$][\w$]*)\s*\)?\s*=>\s*handleImageError\(\s*\1\.currentTarget\s*\)\s*\}/;
/** loader= prop — 로더는 설정(next.config.ts images.loaderFile)이 고른다 */
const LOADER_PROP = /\bloader\s*=/;

// ---------- image-fallback.ts(D13 · C-12) ----------

describe('image-fallback.ts — handleImageError(D13 · C-12)', () => {
  it("il-1 처리기 — 변환 URL: true · srcset = '' · src = 원본(currentSrc 우선 · 비면 src) · 쓰기는 src · srcset 각 한 번", async () => {
    const { handleImageError } = await loadFallback('il-1');
    const cases: { name: string; init: ImageFields }[] = [
      { name: '설계 사례(currentSrc = src = 변환 URL)', init: { currentSrc: TRANSFORMED, src: TRANSFORMED, srcset: 'a 1x' } },
      {
        name: 'srcset이 고른 다른 폭(currentSrc)',
        init: { currentSrc: TRANSFORMED_320, src: TRANSFORMED, srcset: `${TRANSFORMED_320} 320w, ${TRANSFORMED} 640w` },
      },
      { name: 'currentSrc 빈 문자열 → src', init: { currentSrc: '', src: TRANSFORMED, srcset: 'a 1x' } },
    ];
    for (const { name, init } of cases) {
      const img = fakeImage(init);
      check(handleImageError(img.target) === true, `il-1 ${name}: 반환 true`);
      check(img.target.src === ORIGINAL, `il-1 ${name}: src = 원본`);
      check(img.target.srcset === '', `il-1 ${name}: srcset = ''`);
      check(isDeepStrictEqual([...img.writes].sort(), ['src', 'srcset']), `il-1 ${name}: 쓰기 = src · srcset 각 한 번`);
    }
  });

  it('il-2 처리기 — 원본 오류: false · 쓰기 0(끝없는 재시도 0) · 연쇄(변환 오류 → 원본 → 원본 오류)', async () => {
    const { handleImageError } = await loadFallback('il-2');
    const cases: { name: string; init: ImageFields }[] = [
      { name: 'currentSrc = src = 원본', init: { currentSrc: ORIGINAL, src: ORIGINAL, srcset: '' } },
      { name: 'currentSrc 빈 문자열 · src = 원본', init: { currentSrc: '', src: ORIGINAL, srcset: '' } },
      // 설계 D13 「지금 src와 다르면」: currentSrc가 변환 URL이어도 src가 이미 원본이면 다시 쓰지 않는다.
      { name: 'src = 원본 · currentSrc = 변환 URL', init: { currentSrc: TRANSFORMED, src: ORIGINAL, srcset: `${TRANSFORMED} 1x` } },
    ];
    for (const { name, init } of cases) {
      const img = fakeImage(init);
      check(handleImageError(img.target) === false, `il-2 ${name}: 반환 false`);
      check(img.writes.length === 0, `il-2 ${name}: 쓰기 0`);
      check(isDeepStrictEqual(fieldsOf(img.target), init), `il-2 ${name}: 세 속성 그대로`);
    }
    // 연쇄: 변환 URL 오류 → 원본으로 바꾼다 → 브라우저가 원본을 고른다(currentSrc) → 원본도 오류 → 더 바꾸지 않는다.
    const chain = fakeImage({ currentSrc: TRANSFORMED, src: TRANSFORMED, srcset: 'a 1x' });
    check(handleImageError(chain.target) === true, 'il-2 연쇄: 첫 오류(변환 URL) → true');
    chain.state.currentSrc = chain.state.src;
    const writesBefore = chain.writes.length;
    check(handleImageError(chain.target) === false, 'il-2 연쇄: 두 번째 오류(원본) → false');
    check(chain.writes.length === writesBefore, 'il-2 연쇄: 두 번째 오류에서 쓰기 0');
  });

  it('il-3 처리기 — 다른 호스트의 /cdn-cgi/image/ 꼴: false · 쓰기 0', async () => {
    const { handleImageError } = await loadFallback('il-3');
    const urls = [
      { name: '다른 호스트(설계 사례)', url: 'https://evil.example/cdn-cgi/image/width=1/x.png' },
      { name: '접미 속임', url: 'https://cdn.joshuatech.dev.evil.example/cdn-cgi/image/width=1/x.png' },
    ];
    for (const { name, url } of urls) {
      const init = { currentSrc: url, src: url, srcset: `${url} 1x` };
      const img = fakeImage(init);
      check(handleImageError(img.target) === false, `il-3 ${name}: 반환 false`);
      check(img.writes.length === 0, `il-3 ${name}: 쓰기 0`);
      check(isDeepStrictEqual(fieldsOf(img.target), init), `il-3 ${name}: 세 속성 그대로`);
    }
  });
});

// ---------- CdnImage.tsx(D13 · C-12) ----------

describe('CdnImage.tsx — 감싸개(D13 · C-12)', () => {
  it("il-4 감싸개 정적 — 첫 문장 'use client' · next/image import · onError가 handleImageError를 부른다 · loader= prop 0", () => {
    const source = readWeb(CDN_IMAGE_FILE, 'il-4');
    check(
      !USE_CLIENT_FIRST.test(stripLeadingTrivia("import Image from 'next/image';\n'use client';\n")),
      'il-4 판독식 대조: import 뒤의 지시문은 첫 문장이 아니다',
    );
    check(USE_CLIENT_FIRST.test(stripLeadingTrivia(source)), "il-4 첫 문장 = 'use client' 지시문");
    const imageImport = NEXT_IMAGE_DEFAULT_IMPORT.exec(source);
    check(imageImport !== null, 'il-4 next/image 기본 import');
    const local = imageImport?.[1] ?? '';
    check(
      [' ', '\n', '\r', '\t', '/', '>'].some((next) => source.includes(`<${local}${next}`)),
      'il-4 next/image 기본 import를 JSX 요소로 그린다',
    );
    check(HANDLER_IMPORT.test(source), 'il-4 handleImageError를 ../../lib/image-fallback에서 import');
    check(ON_ERROR_CALLS_HANDLER.test(source), 'il-4 onError = (e) => handleImageError(e.currentTarget)');
    check(LOADER_PROP.test('<Image loader={custom} />'), 'il-4 판독식 양성 짝: loader= prop을 잡는다');
    check(!LOADER_PROP.test(source), 'il-4 loader= prop 0(설정 loaderFile이 고른다)');
    check(
      isDeepStrictEqual([...new Set(moduleSpecifiers(source))].sort(), ['../../lib/image-fallback', 'next/image']),
      'il-4 import 지정자 = 정확히 next/image · ../../lib/image-fallback(D13)',
    );
  });
});

// ---------- image-loader.ts C-22 확장 · K-1 · K-2 · K-3 · K-11(D13 · 계약 bff-api.md:100) ----------

describe('image-loader.ts — C-22 확장 · K-1 · K-2 · K-3 · K-11(D13)', () => {
  it('il-5 로더 확장(C-22 · K-1) — cdn 원본의 질의 · 조각, 정확한 접두 밖의 같은 origin 표기(대문자 · :443 · 사용자 정보 · blob:) → TypeError(메시지에 입력 값 0) / 질의 · 조각 없는 같은 경로 → 변환(양성 짝)', async () => {
    const { default: imageLoader } = await loadLoader('il-5');
    checkRejectionProbe('il-5');
    check(
      imageLoader({ src: `${CDN}/a.png`, width: 64 }) === `${CDN}/cdn-cgi/image/width=64,quality=75,format=auto,onerror=redirect/a.png`,
      'il-5 양성 짝: 질의 · 조각 없는 같은 경로 → 변환 URL',
    );
    const rejected: RejectedCase[] = [
      { name: '질의 ?v=1(설계 사례)', src: `${CDN}/a.png?v=1`, mark: 'a.png' },
      { name: '조각 #x(설계 사례)', src: `${CDN}/a.png#x`, mark: 'a.png' },
      { name: '빈 질의 ?', src: `${CDN}/a.png?`, mark: 'a.png' },
      { name: '빈 조각 #', src: `${CDN}/a.png#`, mark: 'a.png' },
      // K-1: 원문이 정확히 `https://cdn.joshuatech.dev/`로 시작해야 한다. 아래 넷은 URL origin이 cdn과 같아서 origin 비교라면
      //   모두 통과한다(blob:은 안쪽 URL의 origin을 갖는다). 대문자 · :443 · 사용자 정보를 받으면 G14-2 왕복도 깨진다.
      { name: '대문자 스킴 · 호스트(K-1)', src: 'HTTPS://CDN.JOSHUATECH.DEV/a.png', mark: 'CDN.JOSHUATECH.DEV' },
      { name: '기본 포트 :443(K-1)', src: `${CDN}:443/a.png`, mark: ':443' },
      { name: '사용자 정보(K-1)', src: 'https://u@cdn.joshuatech.dev/a.png', mark: 'u@cdn' },
      { name: 'blob: 스킴(K-1)', src: `blob:${CDN}/x`, mark: 'blob:' },
    ];
    const faults = rejectionFaults(imageLoader, rejected);
    check(faults.length === 0, `il-5 음성 → TypeError(메시지에 입력 값 0) — 어긋남: ${faults.join(' · ')}`);
  });

  it('il-6 루트 상대 닮은꼴(K-2 · K-3 · K-11) — 역슬래시 · 탭 · LF · CR · 공백 · DEL · // · 풀어 낸 경로가 //로 시작하는 점 세그먼트 꼴(.. · %2e%2e · %2E%2E · .) · 풀어 낸 경로가 예약 경로 /cdn-cgi/로 시작하는 꼴(대소문자 무관 · 점 세그먼트 포함) → TypeError(메시지에 입력 값 0) / 일반 경로 · percent 인코딩(%5C · %2F) · 점 세그먼트 정상 꼴 · 이름에 cdn-cgi가 든 파일(/images/cdn-cgi.png · /cdn-cgi.png)은 그대로(양성 짝)', async () => {
    const { default: imageLoader } = await loadLoader('il-6');
    checkRejectionProbe('il-6');
    const accepted = [
      { name: '일반 경로(G14-3과 같은 꼴)', src: '/images/a.png' },
      { name: 'percent 인코딩 역슬래시 %5C(풀지 않는다)', src: '/a%5Cb.png' },
      { name: 'percent 인코딩 슬래시 %2F%2F(풀지 않는다)', src: '/a%2F%2Fb.png' },
      // K-3: 점 세그먼트가 있어도 풀어 낸 경로(/b.png)가 `//`로 시작하지 않으면 같은 origin 경로다 — 원문 그대로 돌려준다.
      { name: '점 세그먼트 정상 꼴 /a/../b.png(K-3)', src: '/a/../b.png' },
      // K-11: 예약 경로는 `/cdn-cgi/` 접두(세그먼트 전체)뿐이다 — 이름에 cdn-cgi가 든 파일은 그대로다.
      { name: '뒤 세그먼트의 파일 이름 cdn-cgi.png(K-11)', src: '/images/cdn-cgi.png' },
      { name: '첫 세그먼트가 cdn-cgi.png(K-11 — /cdn-cgi/ 접두 아님)', src: '/cdn-cgi.png' },
    ];
    for (const { name, src } of accepted) {
      check(loadOrNull(imageLoader, src) === src, `il-6 양성 짝 ${name} → 그대로`);
    }
    // WHATWG URL 파서는 역슬래시를 `/`로 읽고 탭 · LF · CR을 지운다 — 앞의 넷과 스킴 상대 `//`는 다른 호스트(evil.example)로 풀린다.
    //   공백 · 경로 속 역슬래시 · DEL은 같은 origin으로 풀려도 문자 규칙으로 던진다(계약 bff-api.md:100 — K-2).
    //   끝의 점 세그먼트 넷(K-3)은 같은 origin으로 풀리지만 풀어 낸 경로가 `//evil.example/a.png`다(`..` · `%2e%2e`(대소문자 무관)는
    //   앞 세그먼트를 지우고 `.`은 사라진 뒤 빈 세그먼트가 남는다) — 계약 bff-api.md:100 `/..//host` · web.md:25 return_to와 같은 꼴.
    const rejected: RejectedCase[] = [
      { name: '역슬래시 뒤 호스트', src: `/${BACKSLASH}evil.example/a.png`, mark: 'evil.example' },
      { name: '탭 뒤 //', src: `/${TAB}/evil.example/a.png`, mark: 'evil.example' },
      { name: 'LF 뒤 //', src: `/${LF}/evil.example/a.png`, mark: 'evil.example' },
      { name: 'CR 뒤 //', src: `/${CR}/evil.example/a.png`, mark: 'evil.example' },
      { name: '공백', src: '/ /evil.example', mark: 'evil.example' },
      { name: '경로 속 역슬래시', src: `/a${BACKSLASH}b.png`, mark: 'b.png' },
      { name: '경로 속 DEL', src: `/a${DEL}b.png`, mark: 'b.png' },
      { name: '스킴 상대 //(G14-4와 같은 꼴 — 재확인)', src: '//evil.example/a.png', mark: 'evil.example' },
      { name: '.. 뒤 //(K-3)', src: '/..//evil.example/a.png', mark: 'evil.example' },
      { name: '%2e%2e 뒤 //(K-3)', src: '/%2e%2e//evil.example/a.png', mark: 'evil.example' },
      { name: '%2E%2E 뒤 //(K-3 — 대문자)', src: '/%2E%2E//evil.example/a.png', mark: 'evil.example' },
      { name: '. 뒤 //(K-3)', src: '/.//evil.example/a.png', mark: 'evil.example' },
      // K-11: 풀어 낸 경로가 Cloudflare 예약 경로 `/cdn-cgi/`로 시작하면(대소문자 무관) 던진다 — 같은 origin으로 풀려도 중첩 변환 ·
      //   엣지 기능 경로다. 표지 조각 x.png는 풀어 낸 경로(원문과 다른 문자열 — 점 세그먼트 · 소문자화)를 메시지에 실어도 잡는다.
      { name: '/cdn-cgi/ 예약 경로 + 절대 URL 원본(K-11 — 중첩 변환)', src: '/cdn-cgi/image/width=1/https://evil.example/x.png', mark: 'evil.example' },
      { name: '/CDN-CGI/ 예약 경로(K-11 — 대문자)', src: '/CDN-CGI/image/width=1/x.png', mark: 'x.png' },
      { name: '점 세그먼트가 풀어 낸 /cdn-cgi/(K-11)', src: '/a/../cdn-cgi/image/width=1/x.png', mark: 'x.png' },
    ];
    const faults = rejectionFaults(imageLoader, rejected);
    check(faults.length === 0, `il-6 음성 → TypeError(메시지에 입력 값 0) — 어긋남: ${faults.join(' · ')}`);
  });

  it('il-7 cdn 원본 경로 닮은꼴(K-3 · K-11) — 접두 뒤 경로의 // · 탭 · LF · 역슬래시 · 풀어 낸 경로가 //로 시작하는 점 세그먼트 꼴(.. · %2e%2e · .) · 공백 · DEL · 풀어 낸 경로의 첫 세그먼트에 :(절대 URL 원본 꼴 — 대문자 스킴 · 점 세그먼트 · 한 슬래시 포함) · 풀어 낸 경로가 예약 경로 /cdn-cgi/로 시작하는 꼴(대소문자 무관 · 점 세그먼트 포함) → TypeError(메시지에 입력 값 0) / 일반 경로(왕복) · 점 세그먼트 정상 꼴 · percent 인코딩 %5C · 뒤 세그먼트의 : · 뒤 세그먼트의 cdn-cgi → 변환(양성 짝)', async () => {
    const { default: imageLoader, fallbackSrc } = await loadLoader('il-7');
    checkRejectionProbe('il-7');
    /** 너비 64 · 품질 기본 75의 변환 URL에서 원본 세그먼트(경로) 앞까지 — 계약 bff-api.md:100 꼴을 로더 출력과 따로 적는다 */
    const transform64 = `${CDN}/cdn-cgi/image/width=64,quality=75,format=auto,onerror=redirect`;
    // 양성 짝은 변환 URL 전체를 맞춘다 — 끝 일치만 보면 `/a/../b.png` 원문이 그대로 남아도 `/b.png`로 끝나 통과한다.
    const uploads = `${CDN}/uploads/a.png`;
    const uploadsOut = loadOrNull(imageLoader, uploads);
    check(uploadsOut === `${transform64}/uploads/a.png`, 'il-7 양성 짝 일반 경로 /uploads/a.png → 변환 URL 원본 세그먼트 /uploads/a.png');
    check(uploadsOut !== null && fallbackSrc(uploadsOut) === uploads, 'il-7 양성 짝 일반 경로: fallbackSrc 왕복 = 원문');
    // 점 세그먼트 정상 꼴은 WHATWG URL이 푼 경로(/b.png)로 옮긴다 — 왕복이 원문과 달라지는 것은 받아들인다(K-3).
    check(
      loadOrNull(imageLoader, `${CDN}/a/../b.png`) === `${transform64}/b.png`,
      'il-7 양성 짝 점 세그먼트 정상 꼴 /a/../b.png → 변환 URL(원본 세그먼트 /b.png로 끝남)',
    );
    // percent 인코딩은 풀지 않는다 — 파서도 풀지 않아 원본 세그먼트에 그대로 남는다(il-6 %5C와 같은 판정).
    check(
      loadOrNull(imageLoader, `${CDN}/%5Ca.png`) === `${transform64}/%5Ca.png`,
      'il-7 양성 짝 percent 인코딩 %5C → 변환 URL(원본 세그먼트 /%5Ca.png로 끝남)',
    );
    // K-11: `:` 판정은 풀어 낸 경로의 첫 세그먼트만 · 예약 경로 판정은 `/cdn-cgi/` 접두만 본다 — 뒤 세그먼트의 둘은 변환한다.
    check(
      loadOrNull(imageLoader, `${CDN}/uploads/a:b.png`) === `${transform64}/uploads/a:b.png`,
      'il-7 양성 짝 뒤 세그먼트의 :(K-11) → 변환 URL(원본 세그먼트 /uploads/a:b.png)',
    );
    check(
      loadOrNull(imageLoader, `${CDN}/uploads/cdn-cgi/a.png`) === `${transform64}/uploads/cdn-cgi/a.png`,
      'il-7 양성 짝 뒤 세그먼트의 cdn-cgi(K-11) → 변환 URL(원본 세그먼트 /uploads/cdn-cgi/a.png)',
    );
    // 접두(K-1) · 질의 · 조각(C-22)을 지나도 접두 뒤 경로가 같은 origin 경로가 아니면 던진다 — 앞의 일곱은 변환 URL의 원본 세그먼트를
    //   `//evil.example/a.png`로 시작하게 한다(파서가 탭 · LF를 지우고 역슬래시를 `/`로 읽고 점 세그먼트를 푼다 — 계약 bff-api.md:100).
    //   공백 · DEL은 파서가 percent 인코딩해 같은 경로로 풀려도 문자 규칙으로 던진다(루트 상대 il-6과 같은 판정).
    const rejected: RejectedCase[] = [
      { name: '접두 뒤 //', src: `${CDN}//evil.example/a.png`, mark: 'evil.example' },
      { name: '탭 뒤 //', src: `${CDN}/${TAB}/evil.example/a.png`, mark: 'evil.example' },
      { name: 'LF 뒤 //', src: `${CDN}/${LF}/evil.example/a.png`, mark: 'evil.example' },
      { name: '역슬래시 뒤 호스트', src: `${CDN}/${BACKSLASH}evil.example/a.png`, mark: 'evil.example' },
      { name: '.. 뒤 //', src: `${CDN}/..//evil.example/a.png`, mark: 'evil.example' },
      { name: '%2e%2e 뒤 //', src: `${CDN}/%2e%2e//evil.example/a.png`, mark: 'evil.example' },
      { name: '. 뒤 //', src: `${CDN}/.//evil.example/a.png`, mark: 'evil.example' },
      { name: '공백', src: `${CDN}/a b.png`, mark: 'b.png' },
      { name: 'DEL', src: `${CDN}/a${DEL}.png`, mark: '.png' },
      // K-11: 풀어 낸 경로의 첫 세그먼트에 `:`가 있으면 던진다 — 변환이 원본 세그먼트를 절대 URL 원본으로 읽는 꼴(한 슬래시 `https:/` ·
      //   점 세그먼트가 풀어 낸 꼴 포함). 풀어 낸 경로가 예약 경로 `/cdn-cgi/`로 시작하면(대소문자 무관) 루트 상대(il-6)와 같이 던진다.
      { name: '첫 세그먼트의 : — 절대 URL 원본(K-11)', src: `${CDN}/https://evil.example/a.png`, mark: 'evil.example' },
      { name: '첫 세그먼트의 : — 대문자 스킴(K-11)', src: `${CDN}/HTTPS://evil.example/a.png`, mark: 'evil.example' },
      { name: '점 세그먼트가 풀어 낸 첫 세그먼트의 :(K-11)', src: `${CDN}/./https://evil.example/a.png`, mark: 'evil.example' },
      { name: '첫 세그먼트의 : — 한 슬래시 https:/(K-11)', src: `${CDN}/https:/evil.example/a.png`, mark: 'evil.example' },
      { name: '첫 세그먼트의 : — 같은 사이트 다른 호스트(K-11)', src: `${CDN}/http://auth.joshuatech.dev/x.png`, mark: 'auth.joshuatech.dev' },
      { name: '/cdn-cgi/ 예약 경로 + 절대 URL 원본(K-11 — 중첩 변환)', src: `${CDN}/cdn-cgi/image/width=1/https://evil.example/x.png`, mark: 'evil.example' },
      { name: '/CDN-CGI/ 예약 경로(K-11 — 대문자)', src: `${CDN}/CDN-CGI/image/x.png`, mark: 'x.png' },
      { name: '점 세그먼트가 풀어 낸 /cdn-cgi/(K-11)', src: `${CDN}/a/../cdn-cgi/image/x.png`, mark: 'x.png' },
    ];
    const faults = rejectionFaults(imageLoader, rejected);
    check(faults.length === 0, `il-7 음성 → TypeError(메시지에 입력 값 0) — 어긋남: ${faults.join(' · ')}`);
  });
});
