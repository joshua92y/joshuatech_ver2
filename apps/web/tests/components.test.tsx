// apps/web/tests/components.test.tsx — T091 조각 ④(시험 먼저 · vitest). 짝 구현 = apps/web/src/design/components/{Badge,Card,NoteCard,Nav,Layout}.tsx.
//
// 정본: specs/003-platform-foundation/design/t091-design.md — D11(컴포넌트) · D14 ④ cp-1–cp-4 · §0-3 C-13(Nav = next/link prefetch={false}
//   · `/`로 가는 링크 0) · C-21(날짜 = pubDate 문자열 그대로). 표식 정본 = e2e/lib/site.ts:240–:254(NOTES · NOTE_TAG · NOTE_SEL)
//   · e2e/hello.spec.ts h-2 · h-5(뿌리 한 요소에 slug · lang · 안에 제목 · 날짜 · 태그 · 배지 각 하나).
// 빨강(구현 전): 컴포넌트 모듈 부재 → 존재 단언 실패(동적 import는 존재 단언 뒤에만 돈다).
// 렌더 = react-dom/server renderToStaticMarkup(C-20 — 새 의존 0). next/link는 vi.mock 대역이다(cp-3 — 받은 props를 표식 속성
//   data-test-link · data-prefetch로 그린다 · Nav가 <a>를 직접 그리면 표식이 0이 된다). 마크업은 이 파일의 작은 판독기(여는 태그
//   · 속성 · 짝 닫는 태그)로 센다 — 속성 이름은 소문자로 읽는다(React는 dateTime · hrefLang을 그 대소문자로 직렬화한다 — 〔R3 §5〕).
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 id · 컴포넌트 · 속성 이름 · 규칙만이다.
// 부재 단언마다 양성 짝을 둔다(D15): 판독기 대조 · ja 배지 1 ↔ ko 배지 0 · 표식 3 ↔ href="/" 0.

import { existsSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

import type { ReactNode } from 'react';
import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it, vi } from 'vitest';

import type { NoteCardLabels, NoteCardNote } from '../src/design/components/NoteCard.tsx';

// next/link 대역(cp-3) — 받은 props를 그대로 <a>에 싣고 prefetch는 표식 속성 문자열로 남긴다(hoist — 바깥 이름을 쓰지 않는다)
vi.mock('next/link', async () => {
  const { createElement } = await import('react');
  function StubLink({ prefetch, children, ...rest }: { prefetch?: unknown; children?: ReactNode; [prop: string]: unknown }) {
    return createElement('a', { ...rest, 'data-test-link': '', 'data-prefetch': String(prefetch) }, children);
  }
  return { default: StubLink };
});

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL('..', import.meta.url));

const BADGE_FILE = 'src/design/components/Badge.tsx';
const CARD_FILE = 'src/design/components/Card.tsx';
const NOTE_CARD_FILE = 'src/design/components/NoteCard.tsx';
const NAV_FILE = 'src/design/components/Nav.tsx';
const LAYOUT_FILE = 'src/design/components/Layout.tsx';

/** e2e/lib/site.ts:244 NOTE_TAG */
const NOTE_TAG = 'claude-code';

/** cp-2 노트 픽스처(props 주입 · 2편 · ko 원본) — slug · pubDate는 e2e/lib/site.ts:240–:243 NOTES · 태그는 NOTE_TAG를 품는다 */
const NOTE_FIXTURES = [
  {
    slug: '001-claude-setup',
    lang: 'ko',
    readingTime: 4,
    data: { title: '픽스처 노트 하나', description: '픽스처 설명 하나', pubDate: '2026-08-26', tags: ['claude-code', 'spec-kit'] },
  },
  {
    slug: '002-smoke',
    lang: 'ko',
    readingTime: 2,
    data: { title: '픽스처 노트 둘', description: '픽스처 설명 둘', pubDate: '2026-08-27', tags: ['claude-code'] },
  },
] satisfies NoteCardNote[];

/** cp-2 문구(시험 자기 값 — 사전 문면과 무관) · readingTime의 자리표시(D10 notes.readingTime) */
const MINUTES_PLACEHOLDER = '{minutes}';
const LABELS: NoteCardLabels = { translationMissing: '픽스처-번역-없음', readingTime: `${MINUTES_PLACEHOLDER}-픽스처-분` };

/** cp-3 Nav 문구(시험 자기 값) */
const NAV_LABEL = '픽스처-언어';
const LOCALE_NAMES = { ko: '픽스처-한', en: 'fixture-en', ja: 'fixture-ja' } as const;

type BadgeModule = typeof import('../src/design/components/Badge.tsx');
type CardModule = typeof import('../src/design/components/Card.tsx');
type NoteCardModule = typeof import('../src/design/components/NoteCard.tsx');
type NavModule = typeof import('../src/design/components/Nav.tsx');
type LayoutModule = typeof import('../src/design/components/Layout.tsx');

// ---------- 도우미 ----------

function check(cond: boolean, label: string): void {
  expect(cond, label).toBe(true);
}

function present(rel: string, id: string): void {
  check(existsSync(join(WEB, rel)), `${id} apps/web/${rel} 존재`);
}

/** 존재 단언 뒤에만 동적 import한다 */
async function loadBadge(id: string): Promise<BadgeModule> {
  present(BADGE_FILE, id);
  return await import('../src/design/components/Badge.tsx');
}

async function loadCard(id: string): Promise<CardModule> {
  present(CARD_FILE, id);
  return await import('../src/design/components/Card.tsx');
}

async function loadNoteCard(id: string): Promise<NoteCardModule> {
  present(NOTE_CARD_FILE, id);
  return await import('../src/design/components/NoteCard.tsx');
}

async function loadNav(id: string): Promise<NavModule> {
  present(NAV_FILE, id);
  return await import('../src/design/components/Nav.tsx');
}

async function loadLayout(id: string): Promise<LayoutModule> {
  present(LAYOUT_FILE, id);
  return await import('../src/design/components/Layout.tsx');
}

/** 원문에서 needle이 나오는 횟수(겹치지 않게) */
function countOf(source: string, needle: string): number {
  let count = 0;
  for (let at = source.indexOf(needle); at !== -1; at = source.indexOf(needle, at + needle.length)) count += 1;
  return count;
}

/** React 글자 직렬화와 같은 이스케이프(& < > " ') — 기대 문구를 마크업과 견줄 때 쓴다 */
function escapeHtml(text: string): string {
  return text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;').replaceAll("'", '&#x27;');
}

// ---------- 마크업 판독기(React 정적 마크업 꼴 — 속성 값은 늘 큰따옴표 · 꺾쇠는 이스케이프된다) ----------

type Tag = { name: string; attrs: Map<string, string>; start: number; end: number };
type Element = { tag: Tag; inner: string; end: number };

const OPEN_TAG = /<([A-Za-z][A-Za-z0-9-]*)((?:\s+[^\s"'>/=]+(?:="[^"]*")?)*)\s*\/?>/g;
const ATTRIBUTE = /\s+([^\s"'>/=]+)(?:="([^"]*)")?/g;

/** 여는 태그 목록(문서 순) — 이름 · 속성 이름은 소문자 */
function openTags(markup: string): Tag[] {
  return [...markup.matchAll(OPEN_TAG)].map((match) => {
    const attrs = new Map<string, string>();
    for (const attr of match[2].matchAll(ATTRIBUTE)) attrs.set(attr[1].toLowerCase(), attr[2] ?? '');
    return { name: match[1].toLowerCase(), attrs, start: match.index, end: match.index + match[0].length };
  });
}

/** 속성이 있는(값이 주어지면 그 값인) 태그 */
function withAttr(tags: readonly Tag[], name: string, value?: string): Tag[] {
  return tags.filter((tag) => tag.attrs.has(name) && (value === undefined || tag.attrs.get(name) === value));
}

/** 태그의 요소(짝 닫는 태그까지 — 같은 이름 중첩을 센다) · 스스로 닫히면 안이 빈 요소 · 짝이 없으면 null */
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

/** 마크업 전체가 요소 하나일 때 그 요소 — 아니면 null */
function rootOf(markup: string): Element | null {
  const tags = openTags(markup);
  if (tags.length === 0 || tags[0].start !== 0) return null;
  const root = elementOf(markup, tags[0]);
  return root !== null && root.end === markup.length ? root : null;
}

/** 판독기 대조(부재 단언의 양성 짝 — D15) */
function checkMarkupProbe(id: string): void {
  const label = `${id} 판독기 대조`;
  const planted = '<div a="1"><span data-x="">a<span>b</span></span><span data-x="y"></span><TIME dateTime="2">2</TIME><img src="z"/></div>';
  const tags = openTags(planted);
  check(
    isDeepStrictEqual(
      tags.map((tag) => tag.name),
      ['div', 'span', 'span', 'span', 'time', 'img'],
    ),
    `${label}: 여는 태그(이름 소문자 · 스스로 닫는 태그 포함)`,
  );
  const marked = withAttr(tags, 'data-x');
  check(marked.length === 2 && withAttr(tags, 'data-x', 'y').length === 1, `${label}: 속성 있음 · 속성 값으로 고른다`);
  check(marked.length > 0 && elementOf(planted, marked[0])?.inner === 'a<span>b</span>', `${label}: 같은 이름 중첩의 짝 닫는 태그`);
  check(tags[4]?.attrs.get('datetime') === '2', `${label}: 속성 이름은 소문자로 읽는다(dateTime)`);
  check(rootOf(planted)?.tag.name === 'div' && rootOf(`${planted}<p></p>`) === null, `${label}: 뿌리 하나 · 형제가 있으면 뿌리 없음`);
}

// ---------- Badge · Card · Layout(D11) ----------

describe('src/design/components — Badge · Card · Layout(D11)', () => {
  it('cp-1 Badge · Card — renderToStaticMarkup → 뿌리 태그(Badge <span> · Card <article>) 하나 · data-* 두 속성 통과 · 자식 그대로(글자 · 요소)', async () => {
    checkMarkupProbe('cp-1');
    const { Badge } = await loadBadge('cp-1');
    const { Card } = await loadCard('cp-1');
    const cases = [
      {
        name: 'Badge 글자 자식',
        tag: 'span',
        inner: 'child',
        markup: renderToStaticMarkup(
          <Badge data-probe-a="1" data-probe-b="2">
            child
          </Badge>,
        ),
      },
      {
        name: 'Badge 요소 자식',
        tag: 'span',
        inner: '<em>child</em>',
        markup: renderToStaticMarkup(
          <Badge data-probe-a="1" data-probe-b="2">
            <em>child</em>
          </Badge>,
        ),
      },
      {
        name: 'Card 요소 자식',
        tag: 'article',
        inner: '<h3>t</h3><p>u</p>',
        markup: renderToStaticMarkup(
          <Card data-probe-a="1" data-probe-b="2">
            <h3>t</h3>
            <p>u</p>
          </Card>,
        ),
      },
    ];
    for (const c of cases) {
      const root = rootOf(c.markup);
      check(root !== null && root.tag.name === c.tag, `cp-1 ${c.name}: 뿌리 = <${c.tag}> 하나(마크업 전체)`);
      check(
        root?.tag.attrs.get('data-probe-a') === '1' && root.tag.attrs.get('data-probe-b') === '2',
        `cp-1 ${c.name}: 뿌리에 data-* 두 속성 통과`,
      );
      check(root?.inner === c.inner, `cp-1 ${c.name}: 자식 그대로`);
    }
  });

  it('cp-4 Layout — header · main · footer 자리가 각 하나이고 그 자리의 자식이 들어간다', async () => {
    const { Layout } = await loadLayout('cp-4');
    const markup = renderToStaticMarkup(
      <Layout header={<span data-slot-probe="header" />} footer={<span data-slot-probe="footer" />}>
        <span data-slot-probe="main" />
      </Layout>,
    );
    const tags = openTags(markup);
    for (const slot of ['header', 'main', 'footer'] as const) {
      const found = tags.filter((tag) => tag.name === slot);
      check(found.length === 1, `cp-4 <${slot}> 하나`);
      const element = found.length === 1 ? elementOf(markup, found[0]) : null;
      const probes = element === null ? [] : withAttr(openTags(element.inner), 'data-slot-probe');
      check(probes.length === 1 && probes[0].attrs.get('data-slot-probe') === slot, `cp-4 <${slot}> 안 = ${slot} 자식 하나`);
    }
    check(withAttr(tags, 'data-slot-probe').length === 3, 'cp-4 자식 셋이 한 번씩');
  });
});

// ---------- NoteCard(D11 · site.ts:240–:254) ----------

describe('src/design/components/NoteCard.tsx — 노트 표식(D11)', () => {
  it('cp-2 NoteCard 표식 — 2편 · 요청 lang ja: 뿌리 <article> 하나에 data-note-slug · data-note-lang="ko" · 안에 data-note-title 1 · <time> 1(datetime = pubDate · 글자도 같은 값) · data-note-tag="claude-code" 1 · 번역 없음 배지 1(문구 = labels) · 링크 0 / 요청 lang ko → 배지 0(+ 설명 · 읽기 시간 {minutes} 채움)', async () => {
    const { NoteCard } = await loadNoteCard('cp-2');
    for (const note of NOTE_FIXTURES) {
      for (const lang of ['ja', 'ko'] as const) {
        const where = `cp-2 ${note.slug} 요청 ${lang}`;
        const markup = renderToStaticMarkup(<NoteCard note={note} lang={lang} labels={LABELS} />);
        const root = rootOf(markup);
        check(root !== null && root.tag.name === 'article', `${where}: 뿌리 = <article> 하나(Card)`);
        if (root === null) continue;
        check(
          withAttr(openTags(markup), 'data-note-slug').length === 1 && root.tag.attrs.get('data-note-slug') === note.slug,
          `${where}: data-note-slug = 뿌리 하나(같은 slug를 다른 요소에 두지 않는다)`,
        );
        check(root.tag.attrs.get('data-note-lang') === 'ko', `${where}: 뿌리 data-note-lang = ko(원본 언어)`);
        const inner = openTags(root.inner);
        check(withAttr(inner, 'data-note-title').length === 1, `${where}: data-note-title 1`);
        const times = inner.filter((tag) => tag.name === 'time');
        check(times.length === 1 && times[0].attrs.get('datetime') === note.data.pubDate, `${where}: <time> 1 · datetime = pubDate`);
        const time = times.length === 1 ? elementOf(root.inner, times[0]) : null;
        check(time?.inner === note.data.pubDate, `${where}: <time> 글자 = pubDate 문자열(C-21)`);
        check(countOf(root.inner, escapeHtml(note.data.description)) === 1, `${where}: 설명(description) 한 번`);
        const readingTime = LABELS.readingTime.replaceAll(MINUTES_PLACEHOLDER, String(note.readingTime));
        check(
          countOf(root.inner, escapeHtml(readingTime)) === 1 && !root.inner.includes(MINUTES_PLACEHOLDER),
          `${where}: 읽기 시간 = labels.readingTime의 {minutes} 자리에 readingTime(자리표시 남김 0)`,
        );
        check(withAttr(inner, 'data-note-tag', NOTE_TAG).length === 1, `${where}: data-note-tag="claude-code" 1`);
        check(withAttr(inner, 'data-note-tag').length === note.data.tags.length, `${where}: 태그 배지 수 = 태그 수`);
        const badges = withAttr(inner, 'data-translation-missing');
        const want = lang === 'ja' ? 1 : 0;
        check(badges.length === want, `${where}: 번역 없음 배지 ${want}`);
        if (badges.length === 1) {
          check(elementOf(root.inner, badges[0])?.inner === escapeHtml(LABELS.translationMissing), `${where}: 배지 문구 = labels.translationMissing`);
        }
        check(inner.every((tag) => tag.name !== 'a'), `${where}: 링크 0(상세 페이지 없음 — 노트에서 생기는 프리페치 0)`);
      }
    }
  });
});

// ---------- Nav(D11 · C-13) ----------

describe('src/design/components/Nav.tsx — 로케일 전환(D11 · C-13)', () => {
  it('cp-3 Nav(lang ja) — next/link 대역 표식 정확히 3(Link 경유) · 셋 다 data-prefetch="false" · href 집합 = {/ko, /en, /ja} · aria-current="page" 정확히 1(/ja) · href="/" 0 · hreflang · lang = 링크 로케일 · 링크 글자 = localeNames · <nav aria-label> 하나', async () => {
    const { Nav } = await loadNav('cp-3');
    const markup = renderToStaticMarkup(<Nav lang="ja" label={NAV_LABEL} localeNames={LOCALE_NAMES} />);
    const tags = openTags(markup);
    const links = withAttr(tags, 'data-test-link');
    check(links.length === 3, 'cp-3 next/link 대역 표식 정확히 3(Link 경유 — <a> 직접이면 0)');
    check(links.every((tag) => tag.attrs.get('data-prefetch') === 'false'), 'cp-3 셋 다 prefetch={false}(C-13)');
    check(
      isDeepStrictEqual(links.map((tag) => tag.attrs.get('href')).sort(), ['/en', '/ja', '/ko']),
      'cp-3 href 집합 = /ko · /en · /ja',
    );
    const current = withAttr(tags, 'aria-current');
    check(
      current.length === 1 && current[0].attrs.get('aria-current') === 'page' && current[0].attrs.get('href') === '/ja',
      'cp-3 aria-current="page" 정확히 1(/ja)',
    );
    check(withAttr(tags, 'href', '/').length === 0, 'cp-3 href="/" 0(302 링크 회피)');
    check(
      links.every((tag) => tag.attrs.get('hreflang') === tag.attrs.get('href')?.slice(1) && tag.attrs.get('lang') === tag.attrs.get('href')?.slice(1)),
      'cp-3 hreflang · lang = 링크 로케일(링크 글자는 그 언어의 자기 이름)',
    );
    check(
      links.every((tag) => {
        const locale = tag.attrs.get('href')?.slice(1);
        const text = locale === 'ko' || locale === 'en' || locale === 'ja' ? LOCALE_NAMES[locale] : null;
        return text !== null && elementOf(markup, tag)?.inner === escapeHtml(text);
      }),
      'cp-3 링크 글자 = localeNames[로케일]',
    );
    const navs = tags.filter((tag) => tag.name === 'nav');
    check(navs.length === 1 && navs[0].attrs.get('aria-label') === escapeHtml(NAV_LABEL), 'cp-3 <nav aria-label> 하나 = label');
  });
});
