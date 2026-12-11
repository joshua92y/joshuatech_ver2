// apps/web/tests/tokens.test.ts — T091 조각 ④(시험 먼저 · vitest). 짝 구현 = apps/web/src/design/tokens/{primitive,semantic,component}.css
//   · apps/web/src/design/components/**(.tsx · .module.css — tk-4 · tk-5 · tk-6이 함께 읽는다).
//
// 정본: specs/003-platform-foundation/design/t091-design.md — D12(디자인 토큰) · D14 ④ tk-1–tk-6.
//   규칙: .claude/rules/web.md 「Design tokens」(3계층 · 컴포넌트는 semantic · component 토큰만 · 날 색 · 크기 리터럴 0 · 테마는 semantic만 다시 잇는다).
//   브라우저 판정 정본 = e2e/lib/site-probe.ts(h-6 — :root 정확 셀렉터 · 참조 방향 · 계산값 · dark에서 ref 불변). 이 시험은 원문을 읽어 같은 규칙을 앞당겨 본다.
// 빨강(구현 전): 토큰 CSS · 컴포넌트 파일 부재 → 존재 단언 실패(원문 읽기는 존재 단언 뒤에만 돈다).
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 id · 파일 · 속성 이름 · 규칙 이름만이다(토큰 값 0).
// 부재 단언마다 양성 짝을 둔다(D15): 판정 도우미 대조(심은 위반을 잡는다) · 선언 수 하한 · 사슬 ≥ 1 · 스캔 목록이 D2 파일을 품는다.
// 역슬래시 · 줄바꿈은 String.fromCharCode로 만든다(편집 도구 · 셸이 날글자나 이스케이프를 바꾸지 않게).

import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

import { describe, expect, it } from 'vitest';

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL('..', import.meta.url));

/** 토큰 파일(D12) — 층 → 파일 */
const TOKEN_FILES = {
  ref: 'src/design/tokens/primitive.css',
  sys: 'src/design/tokens/semantic.css',
  comp: 'src/design/tokens/component.css',
} as const;
type Layer = keyof typeof TOKEN_FILES;
const LAYERS: readonly Layer[] = ['ref', 'sys', 'comp'];

/** 층 접두(D12 · site-probe.ts:16–:18) */
const PREFIX: Readonly<Record<Layer, string>> = { ref: '--jt-ref-', sys: '--jt-sys-', comp: '--jt-comp-' };
/** 모든 토큰의 공통 접두(tk-6 매달린 참조의 대상) */
const JT_PREFIX = '--jt-';

/** 정확 셀렉터(site-probe.ts:21 — html · :root:not(…) 0) */
const ROOT_SELECTOR = ':root';
/** semantic의 유일한 미디어 조건(D12 — 공백은 하나로 접어 비교한다) */
const DARK_MEDIA = '(prefers-color-scheme: dark)';

const COMPONENT_DIR = 'src/design/components';
/** 컴포넌트 코드로 읽는 확장자(D9 ① 소스 확장자 집합 + CSS) */
const COMPONENT_EXTENSIONS = ['.ts', '.tsx', '.mts', '.cts', '.js', '.jsx', '.mjs', '.cjs', '.css'];
/** D2 트리의 컴포넌트 파일 — 스캔 목록이 품어야 한다(공허 방지) */
const REQUIRED_COMPONENT_FILES = [
  'Badge.module.css',
  'Badge.tsx',
  'Card.module.css',
  'Card.tsx',
  'CdnImage.tsx',
  'Layout.module.css',
  'Layout.tsx',
  'Nav.module.css',
  'Nav.tsx',
  'NoteCard.tsx',
];
/** D2 트리의 컴포넌트 CSS 수(tk-4 · tk-6 하한) */
const REQUIRED_COMPONENT_CSS = REQUIRED_COMPONENT_FILES.filter((name) => name.endsWith('.css')).length;

/** 시험 소스에 날글자 · 이스케이프로 쓰지 않는 글자(머리 주석) */
const BS = String.fromCharCode(0x5c);
const LF = String.fromCharCode(0x0a);

// ---------- 판정식(D12 — 「raw color/size literals」의 기계 판정 · D18 해석 열) ----------

/** var( 의 대상 이름(대체값 안의 var( 포함 — site-probe.ts:74와 같은 꼴 · 함수 이름은 대소문자 무관) */
const VAR_TARGET = /var\(\s*(--[A-Za-z0-9_-]+)/gi;
const VAR_CALL = /var\(/i;
/** tk-4 금지 함수(LightningCSS가 sys 값을 --lightningcss-* 사슬로 바꾼다 — D12) */
const LIGHT_DARK = /light-dark\(/i;
/** 날 색 — 16진(3 · 4 · 6 · 8자리) · 색 함수 */
const COLOR_HEX = /#(?:[0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})(?![\w-])/;
const COLOR_FUNCTION = /(?:^|[^\w-])(?:rgba?|hsla?|hwb|lab|lch|oklab|oklch|color)\(/i;
/** 단위 길이 — D12 목록의 단위(토큰 이름 속 숫자는 식별자라 잡지 않는다 — 앞 글자가 이름 글자면 리터럴이 아니다) */
const LENGTH_UNIT = /(?:^|[^\w.-])[+-]?(?:\d+(?:\.\d+)?|\.\d+)(?:px|rem|em|vh|vw|ch|ex|vmin|vmax|pt)(?![\w-])/i;
const REF_TOKEN = /var\(\s*--jt-ref-/i;
const STYLE_ATTR = /(?:^|[^\w-])style\s*=/;

type LiteralRule = 'color-hex' | 'color-function' | 'length-unit' | 'ref-token' | 'var-target' | 'style-attr';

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

/** var() 대상 이름 목록(나온 순서) */
function varTargets(text: string): string[] {
  return [...text.matchAll(VAR_TARGET)].map((match) => match[1]);
}

/** 컴포넌트 코드 리터럴 규칙(tk-5) — 어긋난 규칙 이름(값 0) */
function literalFaults(text: string): LiteralRule[] {
  const faults: LiteralRule[] = [];
  if (COLOR_HEX.test(text)) faults.push('color-hex');
  if (COLOR_FUNCTION.test(text)) faults.push('color-function');
  if (LENGTH_UNIT.test(text)) faults.push('length-unit');
  if (REF_TOKEN.test(text)) faults.push('ref-token');
  if (varTargets(text).some((target) => !target.startsWith(PREFIX.sys) && !target.startsWith(PREFIX.comp))) faults.push('var-target');
  if (STYLE_ATTR.test(text)) faults.push('style-attr');
  return faults;
}

/** --jt- 대상 가운데 declared 밖(tk-6) */
function danglingIn(text: string, declared: ReadonlySet<string>): string[] {
  return varTargets(text).filter((target) => target.startsWith(JT_PREFIX) && !declared.has(target));
}

// ---------- CSS 판독기(주석 · 문자열을 아는 최소 꼴 — 규칙 · @media · 선언) ----------

type Decl = { name: string; value: string };
type StyleRule = { selector: string; media: string | null; decls: Decl[] };
type ParsedCss = { rules: StyleRule[]; faults: string[] };

/** 따옴표 문자열의 끝(닫는 따옴표 자리) — 이스케이프되지 않은 줄바꿈 · 파일 끝이면 -1 */
function stringEnd(text: string, start: number): number {
  const quote = text[start];
  for (let i = start + 1; i < text.length; i += 1) {
    const ch = text[i];
    if (ch === BS) i += 1;
    else if (ch === quote) return i;
    else if (ch === LF) return -1;
  }
  return -1;
}

/** 주석을 공백 하나로 바꾼다(문자열 속 주석 꼴은 그대로) — 닫히지 않은 주석 · 문자열이면 null(닫힌 쪽 — 그 파일은 위반) */
function stripCssComments(text: string): string | null {
  let out = '';
  let i = 0;
  while (i < text.length) {
    const ch = text[i];
    if (ch === '"' || ch === "'") {
      const end = stringEnd(text, i);
      if (end === -1) return null;
      out += text.slice(i, end + 1);
      i = end + 1;
    } else if (ch === '/' && text[i + 1] === '*') {
      const end = text.indexOf('*/', i + 2);
      if (end === -1) return null;
      out += ' ';
      i = end + 2;
    } else {
      out += ch;
      i += 1;
    }
  }
  return out;
}

/** from부터 다음 구분 글자({ · } · ;) 자리(문자열 건너뜀) — 없으면 -1 · 닫히지 않은 문자열이면 -2 */
function nextDelimiter(text: string, from: number): number {
  for (let i = from; i < text.length; i += 1) {
    const ch = text[i];
    if (ch === '"' || ch === "'") {
      const end = stringEnd(text, i);
      if (end === -1) return -2;
      i = end;
    } else if (ch === '{' || ch === '}' || ch === ';') return i;
  }
  return -1;
}

/** text[open] = '{'의 짝 '}' 자리(문자열 건너뜀) — 없으면 -1 */
function matchingBrace(text: string, open: number): number {
  let depth = 0;
  for (let i = open; i < text.length; i += 1) {
    const ch = text[i];
    if (ch === '"' || ch === "'") {
      const end = stringEnd(text, i);
      if (end === -1) return -1;
      i = end;
    } else if (ch === '{') depth += 1;
    else if (ch === '}') {
      depth -= 1;
      if (depth === 0) return i;
    }
  }
  return -1;
}

/** 문자열 밖의 중괄호가 있는가(규칙 본문 안의 중첩 블록) */
function hasBrace(text: string): boolean {
  for (let at = nextDelimiter(text, 0); at !== -1; at = nextDelimiter(text, at + 1)) {
    if (at === -2 || text[at] !== ';') return true;
  }
  return false;
}

/** 공백 묶음을 하나로 접고 앞뒤를 깎는다 */
function collapse(text: string): string {
  return text.trim().split(/\s+/).join(' ');
}

function parseDecls(body: string, faults: string[]): Decl[] {
  const decls: Decl[] = [];
  let start = 0;
  for (;;) {
    const at = nextDelimiter(body, start);
    if (at === -2) {
      faults.push('닫히지 않은 문자열');
      return decls;
    }
    const segment = body.slice(start, at === -1 ? body.length : at);
    if (segment.trim() !== '') {
      const colon = segment.indexOf(':');
      if (colon === -1) faults.push('콜론 없는 선언');
      else decls.push({ name: segment.slice(0, colon).trim(), value: segment.slice(colon + 1).trim() });
    }
    if (at === -1) return decls;
    start = at + 1;
  }
}

function parseBlockList(text: string, media: string | null, rules: StyleRule[], faults: string[]): void {
  let cursor = 0;
  for (;;) {
    const at = nextDelimiter(text, cursor);
    if (at === -2) {
      faults.push('닫히지 않은 문자열');
      return;
    }
    if (at === -1) {
      if (text.slice(cursor).trim() !== '') faults.push('블록 밖 조각');
      return;
    }
    const prelude = collapse(text.slice(cursor, at));
    if (text[at] === ';') {
      faults.push('블록 밖 문장');
      cursor = at + 1;
      continue;
    }
    if (text[at] === '}') {
      faults.push('짝 없는 닫는 중괄호');
      cursor = at + 1;
      continue;
    }
    const close = matchingBrace(text, at);
    if (close === -1) {
      faults.push('닫히지 않은 블록');
      return;
    }
    const body = text.slice(at + 1, close);
    const lower = prelude.toLowerCase();
    if (lower === '@media' || lower.startsWith('@media ') || lower.startsWith('@media(')) {
      if (media !== null) faults.push('중첩 @media');
      else parseBlockList(body, collapse(prelude.slice('@media'.length)), rules, faults);
    } else if (prelude.startsWith('@')) {
      faults.push('@media 밖 at-rule');
    } else if (hasBrace(body)) {
      faults.push('중첩 블록');
    } else {
      rules.push({ selector: prelude, media, decls: parseDecls(body, faults) });
    }
    cursor = close + 1;
  }
}

/** CSS 원문 → 규칙 · 구조 위반(위반 이름만 — 값 0) */
function parseCss(source: string): ParsedCss {
  const css = stripCssComments(source);
  if (css === null) return { rules: [], faults: ['닫히지 않은 주석 · 문자열'] };
  const rules: StyleRule[] = [];
  const faults: string[] = [];
  parseBlockList(css, null, rules, faults);
  return { rules, faults };
}

function declsOf(rules: readonly StyleRule[]): Decl[] {
  return rules.flatMap((rule) => rule.decls);
}

function namesOf(rules: readonly StyleRule[]): Set<string> {
  return new Set(declsOf(rules).map((decl) => decl.name));
}

/** 토큰 파일 읽기 — 존재(빨강의 이유) → 구조 위반 0 */
function readTokens(layer: Layer, id: string): ParsedCss {
  const rel = TOKEN_FILES[layer];
  const parsed = parseCss(readWeb(rel, id));
  check(parsed.faults.length === 0, `${id} apps/web/${rel} 구조 — 위반: ${[...new Set(parsed.faults)].join(' · ')}`);
  return parsed;
}

/**
 * src/design/components 아래 컴포넌트 코드(재귀 · 이름순 · apps/web 기준 경로) — 디렉터리 · 일반 파일 밖의 항목(링크 등)은 위반(닫힌 쪽).
 * D2 트리의 컴포넌트 파일을 모두 품어야 한다(공허 방지 — 빨강의 이유이기도 하다).
 */
function componentFiles(id: string): string[] {
  check(existsSync(join(WEB, COMPONENT_DIR)), `${id} apps/web/${COMPONENT_DIR} 존재`);
  const files: string[] = [];
  const odd: string[] = [];
  const walk = (rel: string): void => {
    for (const entry of readdirSync(join(WEB, rel), { withFileTypes: true })) {
      const child = `${rel}/${entry.name}`;
      if (entry.isDirectory()) walk(child);
      else if (!entry.isFile()) odd.push(child);
      else if (COMPONENT_EXTENSIONS.some((ext) => entry.name.endsWith(ext))) files.push(child);
    }
  };
  walk(COMPONENT_DIR);
  check(odd.length === 0, `${id} ${COMPONENT_DIR} 아래 디렉터리 · 일반 파일 밖 항목 0 — 나옴: ${odd.join(' · ')}`);
  const names = files.map((rel) => rel.slice(COMPONENT_DIR.length + 1));
  const missing = REQUIRED_COMPONENT_FILES.filter((name) => !names.includes(name));
  check(missing.length === 0, `${id} 스캔 목록 ⊇ D2 컴포넌트 파일(공허 방지) — 빠짐: ${missing.join(' · ')}`);
  return files.sort();
}

// ---------- 판정 도우미 대조(부재 단언의 양성 짝 — D15) ----------

/** CSS 판독기: 바른 꼴은 위반 0으로 규칙 · 미디어 · 선언 이름을 읽고, 구조 위반은 모두 잡는다 */
function checkParserProbe(id: string): void {
  const label = `${id} 판정 도우미 대조`;
  const good = [
    '/* :root { --jt-x: 1 } */',
    ':root { --jt-ref-a: 1px; --jt-ref-b: "x;}y"; }',
    '@media (prefers-color-scheme:   dark) {',
    '  :root { --jt-sys-a: var(--jt-ref-a) }',
    '}',
  ].join(LF);
  const parsed = parseCss(good);
  check(parsed.faults.length === 0, `${label}: 바른 꼴 → 구조 위반 0`);
  check(
    isDeepStrictEqual(
      parsed.rules.map((rule) => [rule.selector, rule.media, rule.decls.map((decl) => decl.name)]),
      [
        [ROOT_SELECTOR, null, ['--jt-ref-a', '--jt-ref-b']],
        [ROOT_SELECTOR, DARK_MEDIA, ['--jt-sys-a']],
      ],
    ),
    `${label}: 규칙 · 미디어 조건(공백 접기) · 선언 이름(주석 · 문자열 속 구분 글자는 구조가 아니다)`,
  );
  const broken: ReadonlyArray<readonly [string, string]> = [
    ['닫히지 않은 블록', ':root { --a: 1'],
    ['닫히지 않은 주석', ':root { --a: 1 } /* x'],
    ['닫히지 않은 문자열', `:root { --a: "x${LF}" }`],
    ['@media 밖 at-rule', '@supports (color: red) { :root { --a: 1 } }'],
    ['블록 밖 선언', '--a: 1;'],
    ['중첩 블록', ':root { .b { --a: 1 } }'],
    ['중첩 @media', '@media (x) { @media (y) { :root { --a: 1 } } }'],
    ['콜론 없는 선언', ':root { --a }'],
  ];
  const missed = broken.filter(([, text]) => parseCss(text).faults.length === 0).map(([name]) => name);
  check(missed.length === 0, `${label}: 구조 위반을 잡는다 — 놓침: ${missed.join(' · ')}`);
}

/** var() 대상 추출 */
function checkTargetProbe(id: string): void {
  const label = `${id} 판정 도우미 대조`;
  check(
    isDeepStrictEqual(varTargets('var(--jt-sys-a, var(--jt-ref-b)) VAR( --jt-comp-c )'), ['--jt-sys-a', '--jt-ref-b', '--jt-comp-c']),
    `${label}: var() 대상(대체값 안 · 대문자 함수 이름 · 앞 공백)`,
  );
  check(varTargets('1px solid').length === 0, `${label}: var( 없음 → 대상 0`);
}

/** tk-5 리터럴 규칙: 심은 위반을 각각 잡고(설계 양성 짝 #fff · 12px · var(--jt-ref-x)), 허용 꼴은 통과시킨다 */
function checkLiteralProbe(id: string): void {
  const label = `${id} 판정 도우미 대조`;
  const planted: ReadonlyArray<{ name: string; text: string; rule: LiteralRule }> = [
    { name: '#fff(설계 사례)', text: '.a { color: #fff; }', rule: 'color-hex' },
    { name: '12px(설계 사례)', text: '.a { gap: 12px; }', rule: 'length-unit' },
    { name: 'var(--jt-ref-x)(설계 사례)', text: '.a { color: var(--jt-ref-x); }', rule: 'ref-token' },
    { name: '8자리 16진', text: '.a { color: #12345678; }', rule: 'color-hex' },
    { name: 'rgb(', text: '.a { color: rgb(0 0 0); }', rule: 'color-function' },
    { name: 'OKLCH( 대문자', text: '.a { color: OKLCH(0.5 0.1 200); }', rule: 'color-function' },
    { name: '-1.5rem', text: '.a { margin: -1.5rem; }', rule: 'length-unit' },
    { name: '.5EM', text: '.a { margin: .5EM; }', rule: 'length-unit' },
    { name: '100vh', text: '.a { height: 100vh; }', rule: 'length-unit' },
    { name: 'var(--other)', text: '.a { color: var(--other); }', rule: 'var-target' },
    { name: 'TSX style=', text: '<p style={{ margin: 0 }} />', rule: 'style-attr' },
  ];
  const missed = planted.filter(({ text, rule }) => !literalFaults(text).includes(rule)).map(({ name }) => name);
  check(missed.length === 0, `${label}: 심은 위반을 잡는다 — 놓침: ${missed.join(' · ')}`);
  const allowed = '.a { margin: 0; flex: 1; width: 50%; border: var(--jt-comp-w) solid var(--jt-sys-c); gap: var(--jt-comp-gap-2px); }';
  check(literalFaults(allowed).length === 0, `${label}: 허용 꼴(단위 없는 수 · % · 키워드 · sys · comp 토큰 · 토큰 이름 속 숫자)은 통과`);
}

/** tk-6: 선언 밖 --jt- 대상만 잡는다 */
function checkDanglingProbe(id: string): void {
  const label = `${id} 판정 도우미 대조`;
  const declared = new Set(['--jt-ref-a', '--jt-sys-b']);
  check(
    isDeepStrictEqual(danglingIn('x: var(--jt-sys-none, var(--jt-ref-a)); y: var(--jt-sys-b); z: var(--other)', declared), ['--jt-sys-none']),
    `${label}: 선언 밖 --jt- 대상만 잡는다(대체값 안 포함 · --jt- 밖 이름은 tk-5 몫)`,
  );
}

// ---------- 토큰 3계층(D12) ----------

describe('src/design/tokens — 토큰 3계층(D12)', () => {
  it('tk-1 primitive — 선언 전부 --jt-ref-* · 셀렉터 정확히 :root(미디어 규칙 0) · 값에 var( 0 · 빈 값 0 · 선언 수 ≥ 1', () => {
    checkParserProbe('tk-1');
    const ref = readTokens('ref', 'tk-1');
    const decls = declsOf(ref.rules);
    check(decls.length >= 1, 'tk-1 선언 수 ≥ 1(공허 방지)');
    check(ref.rules.every((rule) => rule.selector === ROOT_SELECTOR), 'tk-1 셀렉터 = 정확히 :root');
    check(ref.rules.every((rule) => rule.media === null), 'tk-1 미디어 규칙 0(ref는 테마로 바뀌지 않는다 — web.md:54)');
    const badNames = decls.filter((decl) => !decl.name.startsWith(PREFIX.ref)).map((decl) => decl.name);
    check(badNames.length === 0, `tk-1 선언 이름 = --jt-ref-* — 어긋남: ${badNames.join(' · ')}`);
    const withVar = decls.filter((decl) => VAR_CALL.test(decl.value)).map((decl) => decl.name);
    check(withVar.length === 0, `tk-1 값에 var( 0(원시 값만) — 어긋남: ${withVar.join(' · ')}`);
    const empty = decls.filter((decl) => decl.value === '').map((decl) => decl.name);
    check(empty.length === 0, `tk-1 빈 값 0 — 어긋남: ${empty.join(' · ')}`);
  });

  it('tk-2 semantic — 선언 전부 --jt-sys-* · 셀렉터 정확히 :root · 미디어 = (prefers-color-scheme: dark)만 · 값마다 var( ≥ 1이고 대상 ∈ ref ∪ sys · sys → ref 사슬 ≥ 1 · dark 블록의 :root는 sys만 다시 선언(ref 재선언 0)', () => {
    checkTargetProbe('tk-2');
    const refNames = namesOf(readTokens('ref', 'tk-2').rules);
    const sys = readTokens('sys', 'tk-2');
    const sysNames = namesOf(sys.rules);
    const decls = declsOf(sys.rules);
    const top = declsOf(sys.rules.filter((rule) => rule.media === null));
    const darkRules = sys.rules.filter((rule) => rule.media === DARK_MEDIA);
    const dark = declsOf(darkRules);
    check(top.length >= 1, 'tk-2 미디어 밖 선언 수 ≥ 1(공허 방지)');
    check(sys.rules.every((rule) => rule.selector === ROOT_SELECTOR), 'tk-2 셀렉터 = 정확히 :root(미디어 안 포함)');
    check(sys.rules.every((rule) => rule.media === null || rule.media === DARK_MEDIA), 'tk-2 미디어 조건 = 정확히 (prefers-color-scheme: dark)');
    const badNames = decls.filter((decl) => !decl.name.startsWith(PREFIX.sys)).map((decl) => decl.name);
    check(badNames.length === 0, `tk-2 선언 이름 = --jt-sys-* — 어긋남: ${badNames.join(' · ')}`);
    const noVar = decls.filter((decl) => varTargets(decl.value).length === 0).map((decl) => decl.name);
    check(noVar.length === 0, `tk-2 값마다 var( ≥ 1(D12 — 각 값은 ref · sys만 참조) — 어긋남: ${noVar.join(' · ')}`);
    const allowed = new Set([...refNames, ...sysNames]);
    const outside = decls.filter((decl) => varTargets(decl.value).some((target) => !allowed.has(target))).map((decl) => decl.name);
    check(outside.length === 0, `tk-2 var() 대상 ∈ ref ∪ sys — 어긋난 선언: ${outside.join(' · ')}`);
    check(
      top.some((decl) => varTargets(decl.value).some((target) => refNames.has(target))),
      'tk-2 sys → ref 사슬 ≥ 1',
    );
    check(darkRules.length >= 1 && dark.length >= 1, 'tk-2 @media (prefers-color-scheme: dark) { :root { … } } 블록 · 선언 ≥ 1');
    const darkRef = dark.filter((decl) => !decl.name.startsWith(PREFIX.sys)).map((decl) => decl.name);
    check(darkRef.length === 0, `tk-2 dark 블록의 선언 = --jt-sys-*만(ref 재선언 0) — 어긋남: ${darkRef.join(' · ')}`);
    const topNames = new Set(top.map((decl) => decl.name));
    const darkOnly = dark.filter((decl) => !topNames.has(decl.name)).map((decl) => decl.name);
    check(darkOnly.length === 0, `tk-2 dark 블록은 미디어 밖 sys를 다시 선언한다(새 이름 0) — 어긋남: ${darkOnly.join(' · ')}`);
  });

  it('tk-3 component — 선언 전부 --jt-comp-* · 셀렉터 정확히 :root(미디어 규칙 0) · 값마다 var( ≥ 1이고 대상 ∈ sys ∪ comp(ref 0) · comp → sys 사슬 ≥ 1', () => {
    const sysNames = namesOf(readTokens('sys', 'tk-3').rules);
    const comp = readTokens('comp', 'tk-3');
    const compNames = namesOf(comp.rules);
    const decls = declsOf(comp.rules);
    check(decls.length >= 1, 'tk-3 선언 수 ≥ 1(공허 방지)');
    check(comp.rules.every((rule) => rule.selector === ROOT_SELECTOR), 'tk-3 셀렉터 = 정확히 :root');
    check(comp.rules.every((rule) => rule.media === null), 'tk-3 미디어 규칙 0(테마는 sys만 다시 잇는다 — web.md:54)');
    const badNames = decls.filter((decl) => !decl.name.startsWith(PREFIX.comp)).map((decl) => decl.name);
    check(badNames.length === 0, `tk-3 선언 이름 = --jt-comp-* — 어긋남: ${badNames.join(' · ')}`);
    const noVar = decls.filter((decl) => varTargets(decl.value).length === 0).map((decl) => decl.name);
    check(noVar.length === 0, `tk-3 값마다 var( ≥ 1(D12 — 각 값은 sys · comp만 참조) — 어긋남: ${noVar.join(' · ')}`);
    const refRefs = decls.filter((decl) => varTargets(decl.value).some((target) => target.startsWith(PREFIX.ref))).map((decl) => decl.name);
    check(refRefs.length === 0, `tk-3 ref 직접 참조 0 — 어긋난 선언: ${refRefs.join(' · ')}`);
    const allowed = new Set([...sysNames, ...compNames]);
    const outside = decls.filter((decl) => varTargets(decl.value).some((target) => !allowed.has(target))).map((decl) => decl.name);
    check(outside.length === 0, `tk-3 var() 대상 ∈ sys ∪ comp — 어긋난 선언: ${outside.join(' · ')}`);
    check(
      decls.some((decl) => varTargets(decl.value).some((target) => sysNames.has(target))),
      'tk-3 comp → sys 사슬 ≥ 1',
    );
  });

  it('tk-4 금지 함수 — 토큰 CSS 셋 + 컴포넌트 CSS 어디에도 light-dark( 0(원문 — 주석 포함)', () => {
    check(
      LIGHT_DARK.test('a { color: light-dark(a, b); }') && LIGHT_DARK.test('A { COLOR: LIGHT-DARK(A, B); }'),
      'tk-4 판정식 대조: 소문자 · 대문자 light-dark( 를 잡는다',
    );
    check(!LIGHT_DARK.test('a { color-scheme: light dark; }'), 'tk-4 판정식 대조: color-scheme: light dark 속성은 잡지 않는다(D12 허용)');
    const componentCss = componentFiles('tk-4').filter((rel) => rel.endsWith('.css'));
    const files = [...LAYERS.map((layer) => TOKEN_FILES[layer]), ...componentCss];
    check(files.length >= LAYERS.length + REQUIRED_COMPONENT_CSS, 'tk-4 읽은 CSS 수 ≥ 토큰 3 + D2 컴포넌트 CSS(공허 방지)');
    const hits = files.filter((rel) => LIGHT_DARK.test(readWeb(rel, 'tk-4')));
    check(hits.length === 0, `tk-4 light-dark( 0 — 나온 파일: ${hits.join(' · ')}`);
  });

  it('tk-5 컴포넌트 코드 — src/design/components/**(.tsx · .module.css): 날 색(#… · 색 함수) · 단위 길이 리터럴 0 · var(--jt-ref- 0 · var() 대상 ∈ sys ∪ comp · TSX style= 0 / 양성 짝: 심은 #fff · 12px · var(--jt-ref-x)를 판정 함수가 각각 잡는다', () => {
    checkLiteralProbe('tk-5');
    const files = componentFiles('tk-5');
    const faults = files.flatMap((rel) => {
      const rules = literalFaults(readWeb(rel, 'tk-5'));
      return rules.length === 0 ? [] : [`${rel}(${rules.join(',')})`];
    });
    check(faults.length === 0, `tk-5 컴포넌트 코드 리터럴 규칙 — 어긋남: ${faults.join(' · ')}`);
  });

  it('tk-6 매달린 참조 0 — 토큰 CSS 셋 + 컴포넌트 CSS의 모든 var(--jt-…) 대상이 토큰 파일 어딘가에 선언돼 있다(컴포넌트 CSS의 토큰 참조 ≥ 1)', () => {
    checkDanglingProbe('tk-6');
    const parsed = LAYERS.map((layer) => ({ layer, tokens: readTokens(layer, 'tk-6') }));
    const declared = new Set(parsed.flatMap(({ tokens }) => [...namesOf(tokens.rules)]));
    for (const { layer, tokens } of parsed) {
      const values = declsOf(tokens.rules).map((decl) => decl.value).join(LF);
      const dangling = danglingIn(values, declared);
      check(dangling.length === 0, `tk-6 ${TOKEN_FILES[layer]} 매달린 참조 0 — 대상: ${dangling.join(' · ')}`);
    }
    let references = 0;
    for (const rel of componentFiles('tk-6').filter((file) => file.endsWith('.css'))) {
      const text = stripCssComments(readWeb(rel, 'tk-6'));
      check(text !== null, `tk-6 ${rel} 주석 · 문자열이 닫힌다`);
      const targets = varTargets(text ?? '').filter((target) => target.startsWith(JT_PREFIX));
      references += targets.length;
      const dangling = danglingIn(text ?? '', declared);
      check(dangling.length === 0, `tk-6 ${rel} 매달린 참조 0 — 대상: ${dangling.join(' · ')}`);
    }
    check(references >= 1, 'tk-6 컴포넌트 CSS의 토큰 참조 ≥ 1(공허 방지)');
  });
});
