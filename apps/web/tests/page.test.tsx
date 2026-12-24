// apps/web/tests/page.test.tsx — T091 조각 ④(시험 먼저 · vitest). 짝 구현 = apps/web/app/[lang]/{page,layout}.tsx · apps/web/public/icon.svg
//   (+ 페이지가 쓰는 src/design/components · src/i18n/{dictionary,locales}.ts). src/content/notes.ts는 vi.mock이다 — 생성 산출물
//   (src/generated/content/*.json)은 조각 ⑤ 생성기가 만든다(D14 ④ · C-20).
//
// 정본: specs/003-platform-foundation/design/t091-design.md — D11(hello 페이지 · 루트 레이아웃 · 쿠키 · 저장소 가드 · 접근성) · D14 ④ pg-1–pg-7
//   · §0-3 C-10(404 = 내장) · C-19(아이콘) · C-21(날짜). 표식 정본 = e2e/lib/site.ts:49(SITE_MARKER) · :240–:254(NOTES · NOTE_SEL)
//   · e2e/hello.spec.ts h-2 · h-5 · t086 h 표(:186–:196).
// 빨강(구현 전): 페이지 · 레이아웃 모듈 · 아이콘 부재 → 존재 단언 실패(동적 import는 존재 단언 뒤에만 돈다) · pg-7은 스캔 수 하한 실패.
// 비동기 서버 컴포넌트는 요소가 아니라 호출로 렌더한다 — renderToStaticMarkup(await Page({ params }))(〔R3 §5〕).
// notFound()는 digest가 NEXT_HTTP_ERROR_FALLBACK;404인 Error를 던진다(next@16.4.6 dist/client/components/not-found.js — VD-T091-15).
// 시험 단언은 값을 출력하지 않는다 — 사전 문면은 시험이 사전 JSON을 직접 읽어 같음만 본다.
// 부재 단언마다 양성 짝을 둔다(D15): 판독기 · 판정식 대조 · ja 배지 2 ↔ ko 배지 0 · 스캔 수 하한 · 필수 파일.
// 리뷰 고침 ①(RB-4 · 2026-11-30): pg-7 금지 토큰에 cookieStore · .cookies.set( · set-cookie(대소문자 무관)를 더했다 — 빨강 = 새 토큰마다
//   심은 꼴 대조가 놓침(토큰 추가 전) · 표시 코드 적중은 추가 뒤에도 0.
// T100 보정 2026-12-17(설계 t100-design.md D6 — 지우지 않고 새 불변식으로): src/observability/**(브라우저 Sentry 옵션 · 스크럽 — 표시 코드가
//   아니다)를 pg-7 범위에서 뺀다. 그 모듈은 Sentry 데이터에서 지우려고 Set-Cookie 머리 이름을 적는다. 대신 그 자리의 쿠키 · 저장소 API 0은
//   tests/sentry-client.test.ts sn-3g가 같은 API 토큰(머리 이름 하나만 뺀)으로 본다.

import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

import { notFound } from 'next/navigation';
import { renderToStaticMarkup } from 'react-dom/server';
import { beforeEach, describe, expect, it, vi } from 'vitest';

import type { ContentMeta } from '../src/content/notes.ts';

// notes.ts 대역 — 돌려줄 노트는 사례가 정하고, 받은 lang을 적어 둔다(hoist — vi.hoisted 값만 쓴다)
const mocked = vi.hoisted(() => ({ notes: [] as unknown[], calls: [] as string[] }));

vi.mock('../src/content/notes.ts', () => ({
  getStudyNotes: (lang: string): unknown[] => {
    mocked.calls.push(lang);
    return mocked.notes;
  },
}));

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL('..', import.meta.url));

const PAGE_FILE = 'app/[lang]/page.tsx';
const LAYOUT_FILE = 'app/[lang]/layout.tsx';
const ICON_FILE = 'public/icon.svg';

/** 사이트 로케일(시험 자기 상수 — e2e/lib/site.ts:48) */
const LOCALES = ['ko', 'en', 'ja'] as const;
type Locale = (typeof LOCALES)[number];

/** pg-4 기대 */
const STATIC_PARAMS = [{ lang: 'ko' }, { lang: 'en' }, { lang: 'ja' }];

/** e2e/lib/site.ts:244 NOTE_TAG */
const NOTE_TAG = 'claude-code';

/** next@16.4.6 not-found.js DIGEST */
const NOT_FOUND_DIGEST = 'NEXT_HTTP_ERROR_FALLBACK;404';

/** pg-1 · pg-2 노트 픽스처(ko 원본 2편 · 번역 0) — slug · pubDate는 e2e/lib/site.ts:240–:243 NOTES · 태그는 NOTE_TAG를 품는다 */
const KO_NOTES: ContentMeta[] = [
  {
    collection: 'study',
    slug: '001-claude-setup',
    lang: 'ko',
    translations: [],
    readingTime: 4,
    data: {
      title: '픽스처 노트 하나',
      description: '픽스처 설명 하나',
      pubDate: '2026-08-26',
      tags: ['claude-code', 'spec-kit'],
      draft: false,
      change: '001-claude-setup',
    },
  },
  {
    collection: 'study',
    slug: '002-smoke',
    lang: 'ko',
    translations: [],
    readingTime: 2,
    data: { title: '픽스처 노트 둘', description: '픽스처 설명 둘', pubDate: '2026-08-27', tags: ['claude-code'], draft: false, change: '002-smoke' },
  },
];

/** pg-6 메타데이터 키(정확 — metadataBase · alternates 0 · D11) · 아이콘 */
const METADATA_KEYS = ['description', 'icons', 'title'];
const ICONS = { icon: '/icon.svg' };
/** pg-6 viewport — dark 테마의 바탕(캔버스)을 prefers-color-scheme에 맞춘다(토큰 CSS는 사용자 지정 속성만 담는다 — D12) */
const VIEWPORT = { colorScheme: 'light dark' };

/** pg-6 아이콘 원문 금지 꼴(같은 origin에서 직접 열려도 스크립트 · 외부 참조 0) */
const ICON_BANNED: ReadonlyArray<readonly [string, RegExp]> = [
  ['<script', /<script/i],
  ['on…= 이벤트 속성', /(?:^|[\s"'/])on[a-z]+\s*=/i],
  ['href=(외부 참조)', /href\s*=/i],
];

/** pg-7 범위(D11 · D9 ① 확장자) — 여집합 꼴 「app/** · src/** − {app/api/**, src/lib/**, src/observability/**}」 ∪ 표시 lib 둘(T100 보정 — src/observability) */
const SOURCE_EXTENSIONS = ['.ts', '.tsx', '.mts', '.cts', '.js', '.jsx', '.mjs', '.cjs'];
const SCAN_ROOTS = ['app', 'src'];
const SCAN_EXCLUDED = ['app/api', 'src/lib', 'src/observability'];
const DISPLAY_LIBS = ['src/lib/image-loader.ts', 'src/lib/image-fallback.ts'];
const SCAN_REQUIRED = ['app/[lang]/page.tsx', 'src/design/components/Nav.tsx', 'src/lib/image-fallback.ts'];
const SCAN_MIN = 10;
/** 대소문자를 가려 보는 금지 토큰(RB-4 — cookieStore · .cookies.set( 보탬) */
const STORAGE_TOKENS = ['document.cookie', 'cookies(', 'localStorage', 'cookieStore', '.cookies.set('];
/** 대소문자 무관 금지 토큰 — 소문자로 적고 원문을 소문자로 바꿔 본다(RB-4 — HTTP 헤더 이름 Set-Cookie) */
const STORAGE_TOKENS_ANY_CASE = ['set-cookie'];

type PageModule = typeof import('../app/[lang]/page.tsx');
type LayoutModule = typeof import('../app/[lang]/layout.tsx');

/** 시험이 읽는 사전 키(D10 최소 키의 일부) */
type DictionaryView = {
  site: { title: string; description: string };
  nav: { label: string };
  notes: { empty: string; readingTime: string; translationMissing: string };
};

/** D10 notes.readingTime의 자리표시 */
const MINUTES_PLACEHOLDER = '{minutes}';

// ---------- 도우미 ----------

function check(cond: boolean, label: string): void {
  expect(cond, label).toBe(true);
}

function present(rel: string, id: string): void {
  check(existsSync(join(WEB, rel)), `${id} apps/web/${rel} 존재`);
}

/** apps/web 기준 rel의 원문 — 없으면 존재 단언으로 실패한다 */
function readWeb(rel: string, id: string): string {
  present(rel, id);
  return readFileSync(join(WEB, rel), 'utf8');
}

/** 존재 단언 뒤에만 동적 import한다 */
async function loadPage(id: string): Promise<PageModule> {
  present(PAGE_FILE, id);
  return await import('../app/[lang]/page.tsx');
}

async function loadLayout(id: string): Promise<LayoutModule> {
  present(LAYOUT_FILE, id);
  return await import('../app/[lang]/layout.tsx');
}

/** 사전 JSON(src/i18n/<lang>.json) — 기대 문구의 원천(출력하지 않는다) */
function readDictionary(lang: Locale, id: string): DictionaryView {
  return JSON.parse(readWeb(`src/i18n/${lang}.json`, id)) as DictionaryView;
}

/** React 글자 직렬화와 같은 이스케이프(& < > " ') */
function escapeHtml(text: string): string {
  return text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;').replaceAll("'", '&#x27;');
}

/** 원문에서 needle이 나오는 횟수(겹치지 않게) */
function countOf(source: string, needle: string): number {
  let count = 0;
  for (let at = source.indexOf(needle); at !== -1; at = source.indexOf(needle, at + needle.length)) count += 1;
  return count;
}

const RESOLVED = Symbol('resolved');

/** 실행 결과 — 끝나면 RESOLVED, 던지면(동기 · 비동기) 그 값 */
async function attempt(run: () => unknown): Promise<unknown> {
  try {
    await run();
    return RESOLVED;
  } catch (error) {
    return error;
  }
}

function isNotFound(outcome: unknown): boolean {
  return outcome instanceof Error && (outcome as Error & { digest?: unknown }).digest === NOT_FOUND_DIGEST;
}

/** 아이콘 원문의 금지 꼴 이름(값 0) */
function iconHits(svg: string): string[] {
  return ICON_BANNED.filter(([, pattern]) => pattern.test(svg)).map(([name]) => name);
}

/** 표시 코드 원문의 쿠키 · 저장소 접근 꼴(토큰 이름 — 대소문자 가림 토큰 뒤에 대소문자 무관 토큰) */
function storageHits(source: string): string[] {
  const lower = source.toLowerCase();
  return [...STORAGE_TOKENS.filter((token) => source.includes(token)), ...STORAGE_TOKENS_ANY_CASE.filter((token) => lower.includes(token))];
}

/** pg-7 스캔 목록(apps/web 기준 · 이름순) — 디렉터리 · 일반 파일 밖의 항목(링크 등)은 위반(닫힌 쪽) */
function displayFiles(id: string): string[] {
  const files: string[] = [];
  const odd: string[] = [];
  const walk = (rel: string): void => {
    if (SCAN_EXCLUDED.includes(rel)) return;
    for (const entry of readdirSync(join(WEB, rel), { withFileTypes: true })) {
      const child = `${rel}/${entry.name}`;
      if (entry.isDirectory()) walk(child);
      else if (!entry.isFile()) odd.push(child);
      else if (SOURCE_EXTENSIONS.some((ext) => entry.name.endsWith(ext))) files.push(child);
    }
  };
  for (const root of SCAN_ROOTS) {
    present(root, id);
    walk(root);
  }
  for (const lib of DISPLAY_LIBS) {
    present(lib, id);
    files.push(lib);
  }
  check(odd.length === 0, `${id} 스캔 범위의 디렉터리 · 일반 파일 밖 항목 0 — 나옴: ${odd.join(' · ')}`);
  return [...new Set(files)].sort();
}

// ---------- 마크업 판독기(components.test.tsx와 같은 꼴 — React 정적 마크업 · 속성 이름 소문자) ----------

type Tag = { name: string; attrs: Map<string, string>; start: number; end: number };
type Element = { tag: Tag; inner: string; end: number };

const OPEN_TAG = /<([A-Za-z][A-Za-z0-9-]*)((?:\s+[^\s"'>/=]+(?:="[^"]*")?)*)\s*\/?>/g;
const ATTRIBUTE = /\s+([^\s"'>/=]+)(?:="([^"]*)")?/g;
const HEADING = /^h[1-6]$/;

function openTags(markup: string): Tag[] {
  return [...markup.matchAll(OPEN_TAG)].map((match) => {
    const attrs = new Map<string, string>();
    for (const attr of match[2].matchAll(ATTRIBUTE)) attrs.set(attr[1].toLowerCase(), attr[2] ?? '');
    return { name: match[1].toLowerCase(), attrs, start: match.index, end: match.index + match[0].length };
  });
}

function withAttr(tags: readonly Tag[], name: string, value?: string): Tag[] {
  return tags.filter((tag) => tag.attrs.has(name) && (value === undefined || tag.attrs.get(name) === value));
}

function elementOf(markup: string, tag: Tag): Element | null {
  if (markup.slice(tag.start, tag.end).endsWith('/>')) return { tag, inner: '', end: tag.end };
  const pattern = new RegExp(`<(/?)${tag.name}(?=[\\s/>])`, 'gi');
  pattern.lastIndex = tag.end;
  let depth = 1;
  for (let match = pattern.exec(markup); match !== null; match = pattern.exec(markup)) {
    const gt = markup.indexOf('>', match.index);
    if (gt === -1) return null;
    if (match[1] === '/') {
      depth -= 1;
      if (depth === 0) return { tag, inner: markup.slice(tag.end, match.index), end: gt + 1 };
    } else if (markup[gt - 1] !== '/') {
      depth += 1;
    }
  }
  return null;
}

/** 판독기 대조(부재 단언의 양성 짝 — D15) */
function checkMarkupProbe(id: string): void {
  const label = `${id} 판독기 대조`;
  const planted = '<main><article data-note-slug="a" data-note-lang="ko"><h3 data-note-title="">t</h3><time dateTime="d">d</time></article><article data-note-slug="b"></article></main>';
  const tags = openTags(planted);
  const notes = withAttr(tags, 'data-note-slug', 'a');
  check(notes.length === 1 && withAttr(tags, 'data-note-slug').length === 2, `${label}: 속성 · 값으로 고른다`);
  const note = notes.length === 1 ? elementOf(planted, notes[0]) : null;
  check(note !== null && note.inner.startsWith('<h3') && note.inner.endsWith('</time>'), `${label}: 요소 안(짝 닫는 태그까지)`);
  check(
    note !== null && openTags(note.inner).some((tag) => tag.name === 'time' && tag.attrs.get('datetime') === 'd'),
    `${label}: 속성 이름은 소문자로 읽는다(dateTime)`,
  );
}

// ---------- hello 페이지(D11) ----------

describe('app/[lang]/page.tsx — hello 페이지(D11)', () => {
  beforeEach(() => {
    mocked.notes = KO_NOTES;
    mocked.calls.length = 0;
  });

  it('pg-1 /ja — notes.ts vi.mock(ko 2편) → 페이지 전체 마크업에서 slug별 data-note-slug 정확히 1 · 그 요소 안에 data-note-title · time[datetime=pubDate] · data-note-tag="claude-code" · data-translation-missing 각 정확히 1 · 그 요소의 data-note-lang="ko" · 배지 문구 · 읽기 시간 = ja 사전 · getStudyNotes(ja) 한 번 · 접근성(h1 하나 · 제목 단계 건너뜀 0 · nav aria-label = 사전 · main 하나 · href="/" 0)', async () => {
    checkMarkupProbe('pg-1');
    const { default: Page } = await loadPage('pg-1');
    const ja = readDictionary('ja', 'pg-1');
    const markup = renderToStaticMarkup(await Page({ params: Promise.resolve({ lang: 'ja' }) }));
    check(isDeepStrictEqual(mocked.calls, ['ja']), 'pg-1 getStudyNotes 호출 = ja 한 번');
    const tags = openTags(markup);
    check(withAttr(tags, 'data-note-slug').length === KO_NOTES.length, 'pg-1 data-note-slug 요소 수 = 노트 수(2)');
    for (const note of KO_NOTES) {
      const where = `pg-1 ${note.slug}`;
      const roots = withAttr(tags, 'data-note-slug', note.slug);
      check(roots.length === 1, `${where}: data-note-slug 정확히 1`);
      const root = roots.length === 1 ? elementOf(markup, roots[0]) : null;
      check(root !== null, `${where}: 그 요소의 짝 닫는 태그`);
      if (root === null) continue;
      check(root.tag.attrs.get('data-note-lang') === 'ko', `${where}: 그 요소의 data-note-lang = ko`);
      const inner = openTags(root.inner);
      check(withAttr(inner, 'data-note-title').length === 1, `${where}: 안에 data-note-title 1`);
      check(
        inner.filter((tag) => tag.name === 'time').length === 1 &&
          inner.filter((tag) => tag.name === 'time' && tag.attrs.get('datetime') === note.data.pubDate).length === 1,
        `${where}: 안에 time 1 · time[datetime=pubDate] 1`,
      );
      check(withAttr(inner, 'data-note-tag', NOTE_TAG).length === 1, `${where}: 안에 data-note-tag="claude-code" 1`);
      const badges = withAttr(inner, 'data-translation-missing');
      check(badges.length === 1, `${where}: 안에 data-translation-missing 1`);
      const badge = badges.length === 1 ? elementOf(root.inner, badges[0]) : null;
      check(badge?.inner === escapeHtml(ja.notes.translationMissing), `${where}: 배지 문구 = ja 사전 notes.translationMissing`);
      const readingTime = ja.notes.readingTime.replaceAll(MINUTES_PLACEHOLDER, String(note.readingTime));
      check(countOf(root.inner, escapeHtml(readingTime)) === 1, `${where}: 읽기 시간 = ja 사전 notes.readingTime({minutes} = readingTime)`);
    }
    const levels = tags.filter((tag) => HEADING.test(tag.name)).map((tag) => Number(tag.name.slice(1)));
    check(levels[0] === 1 && levels.filter((level) => level === 1).length === 1, 'pg-1 접근성: h1 하나 · 첫 제목');
    check(
      levels.every((level, i) => i === 0 || level <= levels[i - 1] + 1),
      'pg-1 접근성: 제목 단계 건너뜀 0(h1 → h2 → h3)',
    );
    const navs = tags.filter((tag) => tag.name === 'nav');
    check(navs.length === 1 && navs[0].attrs.get('aria-label') === escapeHtml(ja.nav.label), 'pg-1 접근성: <nav aria-label> 하나 = ja 사전 nav.label');
    check(tags.filter((tag) => tag.name === 'main').length === 1, 'pg-1 접근성: <main> 하나');
    check(withAttr(tags, 'href', '/').length === 0, 'pg-1 href="/" 0(C-13)');
  });

  it('pg-2 /ko · /en — ko → 배지 0(노트 2는 그대로 — 양성 짝) · en → 배지 2(번역 0편) · 노트 0편 → 사전 notes.empty 문구 · 노트 표식 0', async () => {
    const { default: Page } = await loadPage('pg-2');
    for (const [lang, want] of [
      ['ko', 0],
      ['en', 2],
    ] as const) {
      mocked.calls.length = 0;
      const tags = openTags(renderToStaticMarkup(await Page({ params: Promise.resolve({ lang }) })));
      check(isDeepStrictEqual(mocked.calls, [lang]), `pg-2 ${lang}: getStudyNotes 호출 = ${lang} 한 번`);
      check(withAttr(tags, 'data-note-slug').length === KO_NOTES.length, `pg-2 ${lang}: 노트 2(양성 짝)`);
      check(withAttr(tags, 'data-translation-missing').length === want, `pg-2 ${lang}: 번역 없음 배지 ${want}`);
    }
    mocked.notes = [];
    for (const lang of LOCALES) {
      const dict = readDictionary(lang, 'pg-2');
      const markup = renderToStaticMarkup(await Page({ params: Promise.resolve({ lang }) }));
      check(withAttr(openTags(markup), 'data-note-slug').length === 0, `pg-2 ${lang} 0편: 노트 표식 0`);
      check(countOf(markup, escapeHtml(dict.notes.empty)) === 1, `pg-2 ${lang} 0편: 사전 notes.empty 문구 한 번`);
    }
  });

  it('pg-4 정적 매개변수 — layout · page 둘 다 generateStaticParams() = [{lang:ko},{lang:en},{lang:ja}] · dynamicParams === false', async () => {
    const page = await loadPage('pg-4');
    const layout = await loadLayout('pg-4');
    for (const [name, mod] of [
      ['page', page],
      ['layout', layout],
    ] as const) {
      check(isDeepStrictEqual(await mod.generateStaticParams(), STATIC_PARAMS), `pg-4 ${name}: generateStaticParams() = ko · en · ja`);
      check(mod.dynamicParams === false, `pg-4 ${name}: dynamicParams === false`);
    }
  });

  it("pg-5 잘못된 lang — Page · 루트 Layout · generateMetadata({ lang: 'fr' · 'KO' }) → notFound 던짐(digest NEXT_HTTP_ERROR_FALLBACK;404) · getStudyNotes 호출 0", async () => {
    check(isNotFound(await attempt(() => notFound())), 'pg-5 판정식 대조: next/navigation notFound()를 잡는다(양성 짝)');
    check(!isNotFound(await attempt(() => Promise.reject(new Error('x')))) && !isNotFound(RESOLVED), 'pg-5 판정식 대조: 다른 오류 · 정상 끝은 notFound가 아니다');
    const { default: Page } = await loadPage('pg-5');
    const { default: RootLayout, generateMetadata } = await loadLayout('pg-5');
    for (const lang of ['fr', 'KO']) {
      const params = (): Promise<{ lang: string }> => Promise.resolve({ lang });
      check(isNotFound(await attempt(() => Page({ params: params() }))), `pg-5 Page ${lang}: notFound`);
      check(isNotFound(await attempt(() => RootLayout({ children: null, params: params() }))), `pg-5 Layout ${lang}: notFound`);
      check(isNotFound(await attempt(() => generateMetadata({ params: params() }))), `pg-5 generateMetadata ${lang}: notFound`);
    }
    check(mocked.calls.length === 0, 'pg-5 잘못된 lang에서 getStudyNotes 호출 0');
  });

  it('pg-7 쿠키 · 저장소 0(표시 코드) — 여집합 꼴 「app/** · src/** − {app/api/**, src/lib/**, src/observability/**(T100 보정 — sn-3g가 본다)}」 ∪ 표시 lib 둘의 소스 파일 원문에 document.cookie · cookies( · localStorage · cookieStore · .cookies.set( · set-cookie(대소문자 무관) 0 · 스캔 수 ≥ 10 · page.tsx · Nav.tsx · image-fallback.ts 포함 / 양성 짝: 심은 document.cookie · cookieStore · .cookies.set( · Set-Cookie를 판정 함수가 잡는다', () => {
    check(isDeepStrictEqual(storageHits('const c = document.cookie;'), ['document.cookie']), 'pg-7 판정식 대조: 심은 document.cookie를 잡는다(설계 양성 짝)');
    check(
      isDeepStrictEqual(storageHits('await cookies(); localStorage.getItem(k);'), ['cookies(', 'localStorage']),
      'pg-7 판정식 대조: cookies( · localStorage를 잡는다',
    );
    // RB-4: 쿠키 API의 다른 꼴 — 심은 꼴마다 그 토큰 하나만 잡혀야 한다(Set-Cookie는 섞인 대소문자로 심는다 — 헤더 이름은 대소문자 무관).
    const plantedCookieForms: ReadonlyArray<readonly [string, string]> = [
      ['cookieStore', 'const c = await cookieStore.get(k);'],
      ['.cookies.set(', 'response.cookies.set(k, v);'],
      ['set-cookie', "headers.append('Set-Cookie', v);"],
    ];
    const missedCookieForms = plantedCookieForms.filter(([token, source]) => !isDeepStrictEqual(storageHits(source), [token])).map(([token]) => token);
    check(
      missedCookieForms.length === 0,
      `pg-7 판정식 대조: 심은 cookieStore · .cookies.set( · Set-Cookie(대소문자 무관)를 잡는다 — 놓침: ${missedCookieForms.join(' · ')}`,
    );
    const files = displayFiles('pg-7');
    check(files.length >= SCAN_MIN, 'pg-7 스캔한 파일 수 ≥ 10(범위 축소 방지)');
    const missing = SCAN_REQUIRED.filter((rel) => !files.includes(rel));
    check(missing.length === 0, `pg-7 스캔 목록 ⊇ 필수 파일(표시 lib 되넣기 포함) — 빠짐: ${missing.join(' · ')}`);
    const outside = files.filter(
      (rel) => (rel.startsWith('app/api/') || rel.startsWith('src/lib/') || rel.startsWith('src/observability/')) && !DISPLAY_LIBS.includes(rel),
    );
    check(outside.length === 0, 'pg-7 BFF · 게이트웨이 자리(app/api/** · 표시 lib 둘 밖 src/lib/**) · Sentry 옵션 자리(src/observability/**)는 범위 밖');
    const hits = files.flatMap((rel) => {
      const found = storageHits(readFileSync(join(WEB, rel), 'utf8'));
      return found.length === 0 ? [] : [`${rel}(${found.join(',')})`];
    });
    check(hits.length === 0, `pg-7 표시 코드의 쿠키 · 저장소 접근 0 — 나옴: ${hits.join(' · ')}`);
  });
});

// ---------- 루트 레이아웃(D11 · C-19) ----------

describe('app/[lang]/layout.tsx — 루트 레이아웃 · 메타데이터(D11 · C-19)', () => {
  it('pg-3 레이아웃 html — await Layout({ children, params }) → <html lang="<lang>" data-jt-app="web"> 정확히 한 번 · 자식은 <body> 안(세 로케일)', async () => {
    const { default: RootLayout } = await loadLayout('pg-3');
    for (const lang of LOCALES) {
      const markup = renderToStaticMarkup(await RootLayout({ children: <p data-layout-probe="child" />, params: Promise.resolve({ lang }) }));
      check(countOf(markup, `<html lang="${lang}" data-jt-app="web">`) === 1, `pg-3 ${lang}: <html lang="${lang}" data-jt-app="web"> 정확히 한 번(SITE_MARKER)`);
      const bodies = openTags(markup).filter((tag) => tag.name === 'body');
      const body = bodies.length === 1 ? elementOf(markup, bodies[0]) : null;
      check(body !== null && withAttr(openTags(body.inner), 'data-layout-probe', 'child').length === 1, `pg-3 ${lang}: 자식이 <body> 안에 한 번`);
    }
  });

  it('pg-6 메타데이터 · 아이콘 — generateMetadata 키 = description · icons · title(metadataBase · alternates 0) · title · description = 사전 값 · icons.icon = /icon.svg · public/icon.svg 실재 · 그 원문에 <script · on…= · href= 0(+ viewport colorScheme = light dark)', async () => {
    const planted: ReadonlyArray<readonly [string, string]> = [
      ['<script', '<svg><script>x</script></svg>'],
      ['on…= 이벤트 속성', '<svg onload="x"></svg>'],
      ['href=(외부 참조)', '<svg><use href="#a"/></svg>'],
      ['href=(외부 참조)', '<svg><image xlink:href="https://example.com/a.png"/></svg>'],
    ];
    const missed = planted.filter(([name, svg]) => !iconHits(svg).includes(name)).map(([name]) => name);
    check(missed.length === 0, `pg-6 판정식 대조: 심은 금지 꼴을 잡는다 — 놓침: ${missed.join(' · ')}`);
    check(iconHits('<svg xmlns="http://www.w3.org/2000/svg" version="1.1" viewBox="0 0 1 1"></svg>').length === 0, 'pg-6 판정식 대조: 이름공간 · version 속성은 통과');
    const { generateMetadata, viewport } = await loadLayout('pg-6');
    for (const lang of LOCALES) {
      const dict = readDictionary(lang, 'pg-6');
      const metadata = await generateMetadata({ params: Promise.resolve({ lang }) });
      check(isDeepStrictEqual(Object.keys(metadata).sort(), METADATA_KEYS), `pg-6 ${lang}: 메타데이터 키 = description · icons · title`);
      check(metadata.title === dict.site.title, `pg-6 ${lang}: title = 사전 site.title`);
      check(metadata.description === dict.site.description, `pg-6 ${lang}: description = 사전 site.description`);
      check(isDeepStrictEqual(metadata.icons, ICONS), `pg-6 ${lang}: icons = { icon: /icon.svg }(C-19)`);
    }
    check(isDeepStrictEqual(viewport, VIEWPORT), 'pg-6 viewport = { colorScheme: light dark }');
    const icon = readWeb(ICON_FILE, 'pg-6');
    check(icon.trimStart().startsWith('<svg') && icon.trimEnd().endsWith('</svg>'), 'pg-6 public/icon.svg = <svg> 원문(양성)');
    const hits = iconHits(icon);
    check(hits.length === 0, `pg-6 public/icon.svg 금지 꼴 0 — 나옴: ${hits.join(' · ')}`);
  });
});
