// apps/web/tests/boundary.test.ts — T091 조각 ⑤(시험 먼저 · vitest). 짝 = apps/web 소스 트리(원천 가드 — D9 ①)
//   · packages/content/package.json exports(조건부 꼴 — D9 ② · C-3 ①) · packages/content/src/node-only.js(import 때 던짐).
//
// 정본: specs/003-platform-foundation/design/t091-design.md — D9(① 원천 가드 판정표 · 주석 제거기 규칙 · ② 조건부 exports) · C-4
//   · D14 ⑤ bd-1–bd-5 · D15(부재 단언의 양성 짝). 규칙: .claude/rules/web.md:14(페이지 · 레이아웃은 @jt/content에서 많아야 import type).
// 빨강(구현 전): bd-4 exports 꼴 단언 실패(지금 exports["."]는 문자열) · node-only.js 부재 → 존재 단언 실패.
//   bd-1 · bd-3 · bd-5의 양성 짝은 이 파일의 스캐너가 시험 안 말뭉치(임시 파일)를 잡는지 본다 · bd-2 · bd-3 · bd-5의 부재 단언은 실제 트리다.
//   리뷰 고침 ①(2026-11-30): bd-1 K-12 사례(workspace 링크 경로 node_modules/@jt/content 진입 — 값 · import type)는 스캐너 고침 전
//   걸리지 않아 빨강. RA-1(import typeFoo) · RE-1(JSX 텍스트 홑따옴표 다음 줄 import) 사례는 지금 스캐너에서 처음부터 초록이라 빨강은
//   사본 변이로 한 번 봤다(RA-1 = 형 전용 판정의 type 뒤 공백 하나 이상 → 0개 이상 · RE-1 = wm-65 줄 끝 규칙 삭제 — D15 절차).
//   리뷰 고침 ②(2026-12-01 · 렌즈 C RC-1): wm-65의 정규식 몫만 지운 변이(정규식 루프의 줄 끝 break 둘 — 일반 · 이스케이프된 줄 끝)는
//   RE-1 사례(문자열 몫)로 잡히지 않는다 → 후위 ++ 뒤 / 가 연 정규식 다음 줄 import 사례 둘(동적 · 값). 지금 스캐너에서 처음부터 초록이라
//   빨강은 같은 사본 변이 절차로 본다(문자열 루프 줄 끝 규칙은 그대로 둔 변이).
// @jt/content 참조(contentReference): 정확 이름 · 하위 경로 · 상대 · 절대 · file: 지정자의 packages/content 진입 · 해석 경로의
//   workspace 링크 세그먼트 node_modules/@jt/content(K-12 — 형 전용 포함 금지 · 정정 노트 6 · 13).
// 스캐너(C-4 — 정규식 · 글자 단위 · TS 판 무관): 주석을 지우되 문자열(작은 · 큰따옴표 — 역슬래시 이스케이프) · 템플릿(${…} 안은 코드 · 중첩)
//   · 정규식 리터럴(직전 의미 토큰 규칙 · [...] · 이스케이프 · 플래그)을 안다. 문자열 · 정규식은 이스케이프되지 않은 줄 끝에서 끝나고,
//   .tsx · .jsx의 </는 닫는 태그다. 파일 끝 상태가 코드가 아니면(닫히지 않은 블록 주석 · 템플릿) 그 파일은 위반이다(닫힌 쪽).
//   남는 모호함(설계 D9 「남는 모호함」 그대로): ) · } 바로 뒤의 정규식은 나눗셈으로 읽힌다 · JSX 텍스트는 파싱하지 않는다.
// 범위(bd-2): apps/web 소스 확장자 전체 − {scripts/**, tests/**, node_modules, .next, .open-next}(루트 진입 파일 포함 — 〔B-12〕).
// T100 보정 2026-12-17(설계 t100-design.md §5 「T091 시험의 처리」 · C-2): bd-2 필수 파일에 instrumentation-client.ts · src/observability/sentry-client.ts.
//   sn-2(Sentry import 간선 정확히 둘)는 이 파일의 스캐너 · 스캔 집합을 그대로 쓰려고 여기 둔다 — 짝 사례 sn-1 · sn-3 · sn-4 = sentry-client.test.ts ·
//   sn-5 = sentry-config.test.ts. 빨강(구현 전): instrumentation-client.ts 부재 → bd-2 필수 파일 · sn-2 간선 단언 실패.
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 id · 파일 · 규칙만이다.

import { existsSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, isAbsolute, join, relative, resolve, sep } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

import { afterEach, describe, expect, it } from 'vitest';

/** apps/web 디렉터리 · 저장소 루트 */
const WEB = fileURLToPath(new URL('..', import.meta.url));
const REPO = fileURLToPath(new URL('../../../', import.meta.url));

const CONTENT = '@jt/content';
const PACKAGE_CONTENT_DIR = join(REPO, 'packages', 'content');
const PACKAGE_JSON = join(PACKAGE_CONTENT_DIR, 'package.json');
/** node-only.js — 동적 import는 file: URL 변수로 한다(형 검사가 .js 선언을 찾지 않게 · vitest는 변수 상대 경로를 루트 기준으로 풀어 저장소 밖을 못 가리킨다 — 관찰) */
const NODE_ONLY_FILE = join(PACKAGE_CONTENT_DIR, 'src', 'node-only.js');
/** node-only.js가 던지는 고정 문구(D9 ② 예시 문구 — 값 0) */
const NODE_ONLY_MESSAGE = '@jt/content is Node-only: pages import the generated artifacts and at most import type from it (web.md; T091)';
/** bd-4 조건 순서(D9 ② — 조건을 앞에 · default를 끝에) */
const CONDITION_ORDER = ['react-server', 'browser', 'worker', 'workerd', 'edge-light', 'default'];
const NODE_ONLY_TARGET = './src/node-only.js';
const DEFAULT_TARGET = './src/index.ts';

/** 시험 소스에 날글자 · 이스케이프로 쓰지 않는 글자 */
const LF = String.fromCharCode(0x0a);
const CR = String.fromCharCode(0x0d);
const BS = String.fromCharCode(0x5c);
const BT = String.fromCharCode(0x60);

/** 스캔 범위(D9 ① · bd-2) */
const SOURCE_EXT = /\.(?:ts|tsx|mts|cts|js|jsx|mjs|cjs)$/;
const EXCLUDED_TOP = new Set(['scripts', 'tests']);
const EXCLUDED_ANY = new Set(['node_modules', '.next', '.open-next']);
/** bd-2 필수 파일(공허 방지 · 범위 축소 방지 — T100: 클라이언트 Sentry 진입 · 순수 옵션 모듈) */
const REQUIRED_FILES = [
  'next.config.ts',
  'open-next.config.ts',
  'instrumentation-client.ts',
  'app/route.ts',
  'app/[lang]/layout.tsx',
  'app/[lang]/page.tsx',
  'src/content/notes.ts',
  'src/content/artifact-mode.ts',
  'src/observability/sentry-client.ts',
];

// ---------- 도우미 ----------

const temps: string[] = [];

afterEach(() => {
  for (const dir of temps.splice(0)) rmSync(dir, { recursive: true, force: true });
});

function check(cond: boolean, label: string): void {
  expect(cond, label).toBe(true);
}

function tempDir(): string {
  const dir = mkdtempSync(join(tmpdir(), 'jt-guard-'));
  temps.push(dir);
  return dir;
}

// ---------- 스캐너(C-4 · D9 「주석 제거기 규칙」) ----------

type Literal = { readonly start: number; readonly end: number; readonly quote: string; readonly value: string };
type EndState = 'code' | 'block-comment' | 'template';
type Scanned = { readonly masked: string; readonly literals: readonly Literal[]; readonly endState: EndState };

/** 이 낱말 뒤의 / 는 정규식 시작이다(D9 직전 의미 토큰 규칙) — 그 밖 식별자 · 수 · 문자열 · 템플릿 끝 · ) · ] · } 뒤는 나눗셈 */
const REGEX_AFTER_WORD = new Set(['return', 'typeof', 'case', 'do', 'else', 'in', 'instanceof', 'new', 'delete', 'void', 'throw', 'yield', 'await']);

const isLineEnd = (ch: string | undefined): boolean => ch === LF || ch === CR;
const isSpace = (ch: string | undefined): boolean => ch !== undefined && /\s/.test(ch);
const isIdentStart = (ch: string | undefined): boolean => ch !== undefined && (/[A-Za-z_$]/.test(ch) || ch.charCodeAt(0) > 0x7f);
const isIdentPart = (ch: string | undefined): boolean => ch !== undefined && (/[\w$]/.test(ch) || ch.charCodeAt(0) > 0x7f);
const isDigit = (ch: string | undefined): boolean => ch !== undefined && ch >= '0' && ch <= '9';

/**
 * 원문 → 가린 원문(같은 길이 — 주석 · 문자열 내용 · 템플릿 글자 · 정규식 몸을 공백으로, 줄 끝은 그대로) + 문자열 · 치환 없는 템플릿 리터럴 목록 + 끝 상태.
 * 문자열 · 정규식은 이스케이프되지 않은 줄 끝에서 끝난다. jsx면 < 바로 뒤의 / 는 닫는 태그다.
 */
function scanSource(source: string, jsx: boolean): Scanned {
  const out = source.split('');
  const literals: Literal[] = [];
  const n = source.length;
  const blank = (from: number, to: number): void => {
    for (let k = from; k < to; k += 1) if (!isLineEnd(out[k])) out[k] = ' ';
  };
  /** 열린 ${의 중괄호 깊이(중첩 템플릿마다 하나) */
  const substitutions: number[] = [];
  let depth = 0;
  let regexOk = true;
  let i = 0;

  /** 템플릿 글자 구간(from = ` 또는 } 바로 뒤) — 닫히면 리터럴(fresh일 때만) · ${면 코드로 · 파일 끝이면 false */
  const templateText = (start: number, from: number, fresh: boolean): boolean => {
    let k = from;
    while (k < n) {
      const c = source[k];
      if (c === BS) {
        k += 2;
        continue;
      }
      if (c === BT) {
        blank(from, k);
        if (fresh) literals.push({ start, end: k + 1, quote: BT, value: source.slice(from, k) });
        i = k + 1;
        regexOk = false;
        return true;
      }
      if (c === '$' && source[k + 1] === '{') {
        blank(from, k);
        substitutions.push(depth);
        depth += 1;
        i = k + 2;
        regexOk = true;
        return true;
      }
      k += 1;
    }
    blank(from, n);
    return false;
  };

  const done = (endState: EndState): Scanned => ({ masked: out.join(''), literals, endState });

  while (i < n) {
    const ch = source[i];
    const next = source[i + 1];
    if (isSpace(ch)) {
      i += 1;
      continue;
    }
    if (ch === '/' && next === '/') {
      let k = i;
      while (k < n && !isLineEnd(source[k])) k += 1;
      blank(i, k);
      i = k;
      continue;
    }
    if (ch === '/' && next === '*') {
      const close = source.indexOf('*/', i + 2);
      if (close === -1) {
        blank(i, n);
        return done('block-comment');
      }
      blank(i, close + 2);
      i = close + 2;
      continue;
    }
    if (jsx && ch === '<' && next === '/') {
      i += 2;
      regexOk = false;
      continue;
    }
    if (ch === "'" || ch === '"') {
      let k = i + 1;
      while (k < n) {
        const c = source[k];
        if (c === BS) {
          k += source[k + 1] === CR && source[k + 2] === LF ? 3 : 2;
          continue;
        }
        if (c === ch || isLineEnd(c)) break;
        k += 1;
      }
      const stop = Math.min(k, n);
      const closed = stop < n && source[stop] === ch;
      literals.push({ start: i, end: closed ? stop + 1 : stop, quote: ch, value: source.slice(i + 1, stop) });
      blank(i + 1, stop);
      i = closed ? stop + 1 : stop;
      regexOk = false;
      continue;
    }
    if (ch === BT) {
      if (!templateText(i, i + 1, true)) return done('template');
      continue;
    }
    if (ch === '/') {
      if (!regexOk) {
        i += 1;
        regexOk = true;
        continue;
      }
      let k = i + 1;
      let inClass = false;
      while (k < n) {
        const c = source[k];
        if (isLineEnd(c)) break;
        if (c === BS) {
          if (isLineEnd(source[k + 1])) {
            k += 1;
            break;
          }
          k += 2;
          continue;
        }
        if (inClass) {
          if (c === ']') inClass = false;
          k += 1;
          continue;
        }
        if (c === '[') {
          inClass = true;
          k += 1;
          continue;
        }
        if (c === '/') break;
        k += 1;
      }
      const stop = Math.min(k, n);
      blank(i + 1, stop);
      if (stop < n && source[stop] === '/') {
        k = stop + 1;
        while (k < n && isIdentPart(source[k])) k += 1;
        i = k;
      } else {
        i = stop;
      }
      regexOk = false;
      continue;
    }
    if (ch === '{') {
      depth += 1;
      i += 1;
      regexOk = true;
      continue;
    }
    if (ch === '}') {
      depth -= 1;
      if (substitutions.length > 0 && substitutions[substitutions.length - 1] === depth) {
        substitutions.pop();
        if (!templateText(i, i + 1, false)) return done('template');
        continue;
      }
      i += 1;
      regexOk = false;
      continue;
    }
    if (ch === ')' || ch === ']') {
      i += 1;
      regexOk = false;
      continue;
    }
    if (isIdentStart(ch)) {
      let k = i + 1;
      while (k < n && isIdentPart(source[k])) k += 1;
      regexOk = REGEX_AFTER_WORD.has(source.slice(i, k));
      i = k;
      continue;
    }
    if (isDigit(ch) || (ch === '.' && isDigit(next))) {
      let k = i + 1;
      while (k < n && (isIdentPart(source[k]) || source[k] === '.')) k += 1;
      i = k;
      regexOk = false;
      continue;
    }
    i += 1;
    regexOk = true;
  }
  return done(substitutions.length > 0 ? 'template' : 'code');
}

/** pos 앞 마지막 의미 글자 자리(-1 = 파일 처음) · pos부터 첫 의미 글자 자리 */
function prevIndex(masked: string, pos: number): number {
  let k = pos - 1;
  while (k >= 0 && isSpace(masked[k])) k -= 1;
  return k;
}
function nextIndex(masked: string, pos: number): number {
  let k = pos;
  while (k < masked.length && isSpace(masked[k])) k += 1;
  return k;
}

/** masked[end]에서 끝나는 식별자(없으면 null) */
function wordEndingAt(masked: string, end: number): { readonly word: string; readonly start: number } | null {
  if (end < 0 || !isIdentPart(masked[end])) return null;
  let k = end;
  while (k >= 0 && isIdentPart(masked[k])) k -= 1;
  return { word: masked.slice(k + 1, end + 1), start: k + 1 };
}

type Form =
  | 'type-import'
  | 'type-export'
  | 'typeof-import'
  | 'value-import'
  | 'inline-type-import'
  | 'value-export'
  | 'side-effect'
  | 'dynamic'
  | 'require'
  | 'mention';

const DECLARATION = /(?<![\w$])(import|export)(?![\w$])/g;

/** `… from <리터럴>`의 선언 꼴 — 가장 가까운 앞 import · export 낱말부터 from까지의 절로 가른다 */
function fromClauseForm(masked: string, fromStart: number): Form {
  const head = masked.slice(0, fromStart);
  let keyword: string | null = null;
  let clauseStart = 0;
  for (const match of head.matchAll(DECLARATION)) {
    keyword = match[1];
    clauseStart = (match.index ?? 0) + match[0].length;
  }
  if (keyword === null) return 'value-import';
  const clause = head.slice(clauseStart).trim();
  if (keyword === 'export') return /^type\s*[{*]/.test(clause) ? 'type-export' : 'value-export';
  if (/^type\s*[{*]/.test(clause) || /^type\s+[A-Za-z_$][\w$]*$/.test(clause)) return 'type-import';
  if (/[{,]\s*type\s+[A-Za-z_$]/.test(clause)) return 'inline-type-import';
  return 'value-import';
}

/** 리터럴이 놓인 import 꼴(D9 판정표의 행) — import 자리가 아니면 mention */
function importForm(masked: string, literal: Literal): Form {
  const p = prevIndex(masked, literal.start);
  const word = wordEndingAt(masked, p);
  if (word !== null) {
    if (word.word === 'from') return fromClauseForm(masked, word.start);
    if (word.word === 'import') return 'side-effect';
    return 'mention';
  }
  if (p >= 0 && masked[p] === '(') {
    const callee = wordEndingAt(masked, prevIndex(masked, p));
    if (callee?.word === 'require') return 'require';
    if (callee?.word === 'import') {
      const before = wordEndingAt(masked, prevIndex(masked, callee.start));
      return before?.word === 'typeof' ? 'typeof-import' : 'dynamic';
    }
  }
  return 'mention';
}

/** 상대 · 절대 · file: 지정자의 해석 경로(가상 위치 rel = apps/web 기준) — 꾸러미 이름이면 null */
function resolveLocal(specifier: string, rel: string): string | null {
  if (specifier === '.' || specifier === '..' || specifier.startsWith('./') || specifier.startsWith('../')) return resolve(WEB, dirname(rel), specifier);
  if (isAbsolute(specifier)) return resolve(specifier);
  if (specifier.startsWith('file:')) {
    try {
      return fileURLToPath(specifier);
    } catch {
      return null;
    }
  }
  return null;
}

const isInside = (dir: string, path: string): boolean => {
  const rel = relative(dir, path);
  return rel === '' || (!rel.startsWith('..') && !isAbsolute(rel));
};

/**
 * 해석 경로에 workspace 링크 세그먼트 node_modules/@jt/content가 있는가(K-12 — 정정 노트 13) — 세그먼트 단위로 정확히 본다
 * (content 바로 뒤가 구분자이거나 끝 · @jt/content-extra · @jt/contentful은 아니다). 어휘 해석은 링크를 따라가지 않아
 * apps/web/node_modules/@jt/content/… 를 packages/content 밖으로 읽는다(② 조건부 exports도 상대 경로에는 적용되지 않는다).
 */
function throughContentLink(local: string): boolean {
  const segments = local.split(sep);
  return segments.some((segment, k) => segment === 'node_modules' && segments[k + 1] === '@jt' && segments[k + 2] === 'content');
}

/** @jt/content 참조 — exact = 정확히 '@jt/content' · other = 하위 경로 · 상대 · 절대 경로로 packages/content 진입(workspace 링크 경로 포함 — K-12) */
function contentReference(specifier: string, rel: string): 'exact' | 'other' | null {
  if (specifier === CONTENT) return 'exact';
  if (specifier.startsWith(`${CONTENT}/`)) return 'other';
  const local = resolveLocal(specifier, rel);
  return local !== null && (isInside(PACKAGE_CONTENT_DIR, local) || throughContentLink(local)) ? 'other' : null;
}

const DICTIONARY = /^src\/i18n\/dictionary(?:\.(?:ts|tsx|mts|cts|js|jsx|mjs|cjs))?$/;

/** 'use client' 파일이 import하면 안 되는 대상(C-4 — src/content/** · src/i18n/dictionary.ts · src/generated/** · *.json) */
function clientBanned(specifier: string, rel: string): boolean {
  if (/\.json(?:$|[?#])/i.test(specifier)) return true;
  const local = resolveLocal(specifier, rel);
  if (local === null || !isInside(WEB, local)) return false;
  const webRel = relative(WEB, local).split(sep).join('/');
  return (
    webRel === 'src/content' ||
    webRel.startsWith('src/content/') ||
    webRel === 'src/generated' ||
    webRel.startsWith('src/generated/') ||
    DICTIONARY.test(webRel)
  );
}

/** 지시문 머리(파일 처음의 문자열 문장들)에 'use client' · "use client"가 있는가 */
function isClientFile(scan: Scanned): boolean {
  const byStart = new Map(scan.literals.map((literal) => [literal.start, literal]));
  let pos = nextIndex(scan.masked, 0);
  for (;;) {
    const literal = byStart.get(pos);
    if (literal === undefined || literal.quote === BT) return false;
    if (literal.value === 'use client') return true;
    let after = nextIndex(scan.masked, literal.end);
    if (scan.masked[after] === ';') after = nextIndex(scan.masked, after + 1);
    pos = after;
  }
}

/** 문장 자리의 'use server' · "use server" 지시문 수(값 · 키 · 인자 자리의 같은 문자열은 세지 않는다) */
function useServerDirectives(scan: Scanned): number {
  let count = 0;
  for (const literal of scan.literals) {
    if (literal.quote === BT || literal.value !== 'use server') continue;
    const p = prevIndex(scan.masked, literal.start);
    const before = p < 0 ? '' : scan.masked[p];
    const statementStart = p < 0 || before === '{' || before === ';' || before === '}' || before === "'" || before === '"';
    const nx = nextIndex(scan.masked, literal.end);
    const after = nx < scan.masked.length ? scan.masked[nx] : '';
    const partOfExpression = after !== '' && ':.,[(+?='.includes(after);
    if (statementStart && !partOfExpression) count += 1;
  }
  return count;
}

type Rule = 'content-import' | 'use-server' | 'client-import' | 'end-state';
type Violation = { readonly rule: Rule; readonly form: string };

const ALLOWED_CONTENT_FORMS = new Set<Form>(['type-import', 'type-export', 'typeof-import']);

/** 원천 가드 판정(D9 ①) — rel = apps/web 기준 경로(확장자 · 상대 지정자 해석에 쓴다) */
function checkSource(source: string, rel: string): Violation[] {
  const scan = scanSource(source, /\.(?:tsx|jsx)$/.test(rel));
  const violations: Violation[] = [];
  if (scan.endState !== 'code') violations.push({ rule: 'end-state', form: scan.endState });
  const client = isClientFile(scan);
  for (const literal of scan.literals) {
    const reference = contentReference(literal.value, rel);
    const banned = client && clientBanned(literal.value, rel);
    if (reference === null && !banned) continue;
    const form = importForm(scan.masked, literal);
    if (form === 'mention') continue;
    if (reference !== null && !(reference === 'exact' && ALLOWED_CONTENT_FORMS.has(form))) violations.push({ rule: 'content-import', form });
    if (banned) violations.push({ rule: 'client-import', form });
  }
  for (let k = useServerDirectives(scan); k > 0; k -= 1) violations.push({ rule: 'use-server', form: 'directive' });
  return violations;
}

/** @jt/content 참조(정확 이름 · 하위 경로 · packages/content 진입)마다 놓인 import 꼴 — 판정 대조용 */
function contentForms(source: string, rel: string): Form[] {
  const scan = scanSource(source, /\.(?:tsx|jsx)$/.test(rel));
  return scan.literals.filter((literal) => contentReference(literal.value, rel) !== null).map((literal) => importForm(scan.masked, literal));
}

/** 스캔 집합(D9 ① 범위) — 링크는 따라가지 않고 따로 모은다 */
function scanTree(): { readonly files: string[]; readonly links: string[] } {
  const files: string[] = [];
  const links: string[] = [];
  const walk = (dirRel: string): void => {
    for (const entry of readdirSync(join(WEB, dirRel), { withFileTypes: true })) {
      const rel = dirRel === '' ? entry.name : `${dirRel}/${entry.name}`;
      if (EXCLUDED_ANY.has(entry.name) || (dirRel === '' && EXCLUDED_TOP.has(entry.name))) continue;
      if (entry.isSymbolicLink()) links.push(rel);
      else if (entry.isDirectory()) walk(rel);
      else if (entry.isFile() && SOURCE_EXT.test(entry.name)) files.push(rel);
    }
  };
  walk('');
  return { files: files.sort(), links: links.sort() };
}

const readWebFile = (rel: string): string => readFileSync(join(WEB, rel), 'utf8');

type CorpusCase = { readonly name: string; readonly ext: 'ts' | 'tsx'; readonly text: string; readonly at?: string };

/** 말뭉치를 임시 파일로 쓰고 다시 읽어 판정한다(가상 위치 = at 또는 app/corpus/case-<i>.<ext>) */
function judgeCorpus(cases: readonly CorpusCase[]): Array<{ readonly name: string; readonly violations: Violation[] }> {
  const dir = tempDir();
  return cases.map((entry, index) => {
    const file = join(dir, `case-${index}.${entry.ext}`);
    writeFileSync(file, entry.text);
    const rel = entry.at ?? `app/corpus/case-${index}.${entry.ext}`;
    return { name: entry.name, violations: checkSource(readFileSync(file, 'utf8'), rel) };
  });
}

// ---------- 말뭉치(D9 판정표 — 금지 꼴은 하나씩 걸리고 허용 꼴은 0) ----------

const IMPORT_VALUE = "import { getCollection } from '@jt/content';";
/** 정규식 리터럴 /\/*$/ · /^\/\// (역슬래시는 BS로 만든다) */
const RE_TRAILING = `/${BS}/*$/`;
const RE_PROTOCOL = `/^${BS}/${BS}//`;
/** 중첩 템플릿 `a${`b${c}`}d` */
const NESTED_TEMPLATE = `${BT}a\${${BT}b\${c}${BT}}d${BT}`;
/** packages/content로 들어가는 상대 경로(가상 위치 app/corpus/ 기준) */
const RELATIVE_CONTENT = '../../../../packages/content/src/index.ts';
/** workspace 링크(apps/web/node_modules/@jt/content → packages/content)로 들어가는 상대 경로 · 그 가상 위치(K-12 — 정정 노트 13) */
const LINK_CONTENT = '../../node_modules/@jt/content/src/index.ts';
const PAGE_AT = 'app/[lang]/page.tsx';

const FORBIDDEN: ReadonlyArray<CorpusCase & { readonly rule: Rule }> = [
  { name: '값 named', ext: 'ts', rule: 'content-import', text: IMPORT_VALUE },
  { name: '값 default', ext: 'ts', rule: 'content-import', text: "import content from '@jt/content';" },
  { name: '값 namespace', ext: 'ts', rule: 'content-import', text: "import * as content from '@jt/content';" },
  { name: 'import type, { a }(default 이름 type + 값)', ext: 'ts', rule: 'content-import', text: "import type, { getCollection } from '@jt/content';" },
  { name: 'import type from(default 이름 type)', ext: 'ts', rule: 'content-import', text: "import type from '@jt/content';" },
  // RA-1(R3 꼴): default 이름이 type으로 시작할 뿐인 값 import — 형 전용 판정이 type 뒤 공백을 요구하지 않으면 허용으로 샌다.
  { name: 'import typeFoo from(default 이름이 type으로 시작 — RA-1)', ext: 'ts', rule: 'content-import', text: "import typeFoo from '@jt/content';" },
  { name: '인라인 type(C-4)', ext: 'ts', rule: 'content-import', text: "import { type Lang } from '@jt/content';" },
  { name: '인라인 type + 값', ext: 'ts', rule: 'content-import', text: "import { type Lang, getCollection } from '@jt/content';" },
  { name: '빈 중괄호 import {}', ext: 'ts', rule: 'content-import', text: "import {} from '@jt/content';" },
  { name: '부수 효과 import', ext: 'ts', rule: 'content-import', text: "import '@jt/content';" },
  { name: 'export { x } from', ext: 'ts', rule: 'content-import', text: "export { getCollection } from '@jt/content';" },
  { name: 'export { type X } from(인라인)', ext: 'ts', rule: 'content-import', text: "export { type Lang } from '@jt/content';" },
  { name: 'export * from', ext: 'ts', rule: 'content-import', text: "export * from '@jt/content';" },
  { name: 'export * as from', ext: 'ts', rule: 'content-import', text: "export * as content from '@jt/content';" },
  { name: '동적 import()', ext: 'ts', rule: 'content-import', text: "const m = await import('@jt/content');" },
  { name: '동적 import(템플릿)', ext: 'ts', rule: 'content-import', text: `const m = await import(${BT}@jt/content${BT});` },
  { name: 'require()', ext: 'ts', rule: 'content-import', text: "const m = require('@jt/content');" },
  { name: 'import = require()', ext: 'ts', rule: 'content-import', text: "import content = require('@jt/content');" },
  { name: '하위 경로 값', ext: 'ts', rule: 'content-import', text: "import { getCollection } from '@jt/content/src/loader.ts';" },
  { name: '하위 경로 import type', ext: 'ts', rule: 'content-import', text: "import type { ContentItem } from '@jt/content/src/loader.ts';" },
  { name: '상대 경로로 packages/content 진입(값)', ext: 'ts', rule: 'content-import', text: `import { getCollection } from '${RELATIVE_CONTENT}';` },
  { name: '상대 경로로 packages/content 진입(import type)', ext: 'ts', rule: 'content-import', text: `import type { Lang } from '${RELATIVE_CONTENT}';` },
  // K-12: 어휘 해석으로는 packages/content 밖(apps/web/node_modules)이지만 workspace 링크라 같은 진입이다 — 형 전용도 금지(정정 노트 6 · 13).
  { name: 'workspace 링크 경로 node_modules/@jt/content 진입(값 — K-12)', ext: 'tsx', at: PAGE_AT, rule: 'content-import', text: `import { getCollection } from '${LINK_CONTENT}';` },
  { name: 'workspace 링크 경로 node_modules/@jt/content 진입(import type — K-12)', ext: 'tsx', at: PAGE_AT, rule: 'content-import', text: `import type { Lang } from '${LINK_CONTENT}';` },
  { name: '여러 줄 값 import', ext: 'ts', rule: 'content-import', text: ['import {', '  getCollection,', '  LANGS,', "} from '@jt/content';"].join(LF) },
  { name: '문자열 속 // 뒤 같은 줄 import(〔B-12〕)', ext: 'ts', rule: 'content-import', text: `const u = 'https://x'; ${IMPORT_VALUE}` },
  { name: '템플릿 속 // 뒤 같은 줄 import', ext: 'ts', rule: 'content-import', text: `const u = ${BT}https://x${BT}; ${IMPORT_VALUE}` },
  { name: '정규식 /\\/*$/ 뒤 같은 줄 import(〔VB-4〕)', ext: 'ts', rule: 'content-import', text: `const t = s.replace(${RE_TRAILING}, ''); ${IMPORT_VALUE}` },
  { name: '정규식 /\\/*$/ 다음 줄 동적 import(〔VB-4〕)', ext: 'ts', rule: 'content-import', text: [`const t = s.replace(${RE_TRAILING}, '');`, "const m = import('@jt/content');"].join(LF) },
  { name: '정규식 /^\\/\\// 뒤 같은 줄 import(〔VB-4〕)', ext: 'ts', rule: 'content-import', text: `const ok = ${RE_PROTOCOL}.test(u); ${IMPORT_VALUE}` },
  { name: '정규식 /^\\/\\// 다음 줄 import(〔VB-4〕)', ext: 'ts', rule: 'content-import', text: [`const ok = ${RE_PROTOCOL}.test(u);`, IMPORT_VALUE].join(LF) },
  { name: '중첩 템플릿 뒤 같은 줄 import(〔VB-4〕)', ext: 'ts', rule: 'content-import', text: `const s = ${NESTED_TEMPLATE}; ${IMPORT_VALUE}` },
  { name: '중첩 템플릿 다음 줄 동적 import(〔VB-4〕)', ext: 'ts', rule: 'content-import', text: [`const s = ${NESTED_TEMPLATE};`, "const m = import('@jt/content');"].join(LF) },
  { name: '나눗셈 뒤 import', ext: 'ts', rule: 'content-import', text: `const r = a / b; ${IMPORT_VALUE}` },
  { name: 'JSX 닫는 태그 뒤 import(.tsx)', ext: 'tsx', rule: 'content-import', text: `export const A = () => <p>x</p>; ${IMPORT_VALUE}` },
  // RE-1(정정 노트 15 · wm-65): JSX 텍스트의 홑따옴표가 연 문자열이 줄 끝에서 끝나지 않으면 다음 줄 import의 여는 따옴표까지
  //   문자열로 읽혀 지정자가 코드로 드러나지 않는다(끝 상태는 「코드」라 end-state로도 걸리지 않는다).
  { name: 'JSX 텍스트의 홑따옴표 다음 줄 값 import(.tsx — 줄 끝 규칙 · RE-1)', ext: 'tsx', rule: 'content-import', text: ["export const B = () => <p>Don't stop</p>;", IMPORT_VALUE].join(LF) },
  // RC-1(렌즈 C · wm-65의 정규식 몫): 후위 ++ 뒤의 / 는 직전 토큰 규칙(D9 :633 — 연산자 뒤)상 정규식 시작으로 읽힌다(JS에서는 나눗셈).
  //   정규식 줄 끝 규칙이 없으면 그 「정규식」이 다음 줄 지정자 안의 / 까지 삼켜 import를 놓친다(문자열 몫은 위 RE-1 사례가 잡는다).
  { name: '후위 ++ 뒤 / 가 연 정규식 다음 줄 동적 import(줄 끝 규칙 — 정규식 몫 · RC-1)', ext: 'ts', rule: 'content-import', text: ['const half = count++ / 2;', "const m = import('@jt/content');"].join(LF) },
  { name: '후위 ++ 뒤 / 가 연 정규식 다음 줄 값 import(줄 끝 규칙 — 정규식 몫 · RC-1)', ext: 'ts', rule: 'content-import', text: ['let n = 0; const half = n++ / 2;', IMPORT_VALUE].join(LF) },
  { name: "'use server' 지시문(파일 처음)", ext: 'ts', rule: 'use-server', text: ["'use server';", 'export async function act() {}'].join(LF) },
  { name: '"use server" 지시문(파일 처음 · 큰따옴표)', ext: 'ts', rule: 'use-server', text: ['"use server";', 'export async function act() {}'].join(LF) },
  { name: "'use server' 지시문(함수 본문)", ext: 'ts', rule: 'use-server', text: ['export async function act() {', "  'use server';", '}'].join(LF) },
  { name: '닫히지 않은 블록 주석(끝 상태)', ext: 'ts', rule: 'end-state', text: ['/* 닫히지 않는다', 'export const a = 1;', ''].join(LF) },
  { name: '닫히지 않은 템플릿(끝 상태)', ext: 'ts', rule: 'end-state', text: [`export const s = ${BT}abc`, ''].join(LF) },
  { name: '닫히지 않은 템플릿 치환(끝 상태)', ext: 'ts', rule: 'end-state', text: [`export const s = ${BT}a\${b`, ''].join(LF) },
];

const ALLOWED: readonly CorpusCase[] = [
  { name: 'import type { X }', ext: 'ts', text: "import type { Lang } from '@jt/content';" },
  { name: 'import type 여러 줄', ext: 'ts', text: ['import type {', '  ContentItem,', '  Lang,', "} from '@jt/content';"].join(LF) },
  { name: 'export type { X } from', ext: 'ts', text: "export type { Lang } from '@jt/content';" },
  { name: "형 자리 typeof import('@jt/content')", ext: 'ts', text: "type M = typeof import('@jt/content');" },
  { name: "형 자리 typeof import('@jt/content')[키]", ext: 'ts', text: "type L = typeof import('@jt/content')['LANGS'];" },
  { name: 'import type * as(형 전용 — web.md 「import type」)', ext: 'ts', text: "import type * as Content from '@jt/content';" },
  { name: '주석 안 언급', ext: 'ts', text: [`// ${IMPORT_VALUE}`, "/* import('@jt/content') */", 'export const a = 1;'].join(LF) },
  {
    name: '문자열 · 템플릿 안 언급',
    ext: 'ts',
    text: [`const s = "${IMPORT_VALUE}";`, "const p = '@jt/content';", `const t = ${BT}require('@jt/content')${BT};`].join(LF),
  },
  { name: '다른 꾸러미(이름 접두 충돌 포함)', ext: 'ts', text: ["import { useState } from 'react';", "import x from '@jt/contentful';", "import y from '@jt/content-extra';"].join(LF) },
  {
    name: 'node_modules/@jt/content-extra 링크 경로(세그먼트 정확 — K-12 양성 짝)',
    ext: 'tsx',
    at: PAGE_AT,
    text: "import y from '../../node_modules/@jt/content-extra/index.js';",
  },
  { name: '정규식 리터럴(import 없음)', ext: 'ts', text: [`const a = s.replace(${RE_TRAILING}, '');`, `const b = ${RE_PROTOCOL}.test(u);`, 'const c = /[/*]/.test(v);'].join(LF) },
  { name: '나눗셈', ext: 'ts', text: ['const half = total / 2;', 'const r = (a) / b / c;'].join(LF) },
  { name: '중첩 템플릿', ext: 'ts', text: `const s = ${NESTED_TEMPLATE};` },
  { name: "'use server' 언급(주석 · 값 · 키)", ext: 'ts', text: ["// 'use server'", "const d = 'use server';", "const e = { 'use server': 1 };", "f('use server');"].join(LF) },
  { name: 'JSX 닫는 태그가 하나뿐인 컴포넌트(〔VB2-1〕)', ext: 'tsx', text: ['export function A() {', '  return <span>x</span>;', '}'].join(LF) },
  { name: "JSX 텍스트의 '(Don't — 〔VB2-1〕)", ext: 'tsx', text: ['export function B() {', "  return <p>Don't stop</p>;", '}'].join(LF) },
  {
    name: '닫는 태그 뒤 같은 줄 JSX 주석 속 언급(〔VF-2〕)',
    ext: 'tsx',
    text: ['export function C() {', "  return <div><p>x</p>{/* import('@jt/content') */}</div>;", '}'].join(LF),
  },
  { name: 'JSX 스스로 닫는 태그', ext: 'tsx', text: ['export const D = () => <br />;', "export const E = () => <img alt=\"a\" />;"].join(LF) },
  {
    name: "'use client' 파일의 허용 import",
    ext: 'tsx',
    at: 'src/design/components/Probe.tsx',
    text: ["'use client';", "import Image from 'next/image';", "import { handleImageError } from '../../lib/image-fallback';"].join(LF),
  },
];

// =====================================================================================================

describe('원천 가드(D9 ① · C-4)', () => {
  it(
    'bd-1 가드 말뭉치 — D9 금지 꼴(문자열 속 // 뒤 같은 줄 import · 정규식 리터럴 /\\/*$/ · /^\\/\\// 뒤 같은 줄 · 다음 줄 import · 중첩 템플릿 뒤 import · workspace 링크 경로 node_modules/@jt/content 진입(형 전용 포함 — K-12) · default 이름이 type으로 시작하는 값 import(RA-1) · JSX 텍스트의 홑따옴표 다음 줄 import(줄 끝 규칙 — RE-1) · 후위 ++ 뒤 / 가 연 정규식 다음 줄 import(줄 끝 규칙 정규식 몫 — RC-1) 포함)은 하나씩 걸리고 · 끝 상태가 코드가 아닌 파일은 위반 · 허용 꼴(JSX — 닫는 태그 하나 · 텍스트의 \' · 닫는 태그 뒤 JSX 주석 속 언급 · node_modules/@jt/content-extra 링크 경로(K-12) 포함)은 0',
    () => {
      const forbidden = judgeCorpus(FORBIDDEN);
      const missed = forbidden.filter(({ name, violations }) => {
        const want = FORBIDDEN.find((entry) => entry.name === name)?.rule;
        return !violations.some((violation) => violation.rule === want);
      });
      check(missed.length === 0, `bd-1 금지 꼴 — 걸리지 않은 사례: ${missed.map(({ name }) => name).join(' · ')}`);
      const allowed = judgeCorpus(ALLOWED);
      const flagged = allowed.filter(({ violations }) => violations.length > 0);
      check(flagged.length === 0, `bd-1 허용 꼴 — 위반으로 읽힌 사례: ${flagged.map(({ name, violations }) => `${name}(${violations.map((v) => `${v.rule}/${v.form}`).join(',')})`).join(' · ')}`);
      const masked = scanSource(`const a = 'x'; // c${LF}/* d */ const b = ${RE_TRAILING};`, false);
      check(masked.endState === 'code' && masked.masked.length === `const a = 'x'; // c${LF}/* d */ const b = ${RE_TRAILING};`.length, 'bd-1 가린 원문은 원문과 길이가 같고 끝 상태 = 코드');
      check(!masked.masked.includes('//') && !masked.masked.includes('/*'), 'bd-1 주석 · 정규식 몸이 가려진다');
    },
  );

  it(
    'bd-2 실제 트리 — 스캔 집합 = apps/web 소스 확장자 전체 − {scripts/**, tests/**, node_modules, .next, .open-next} · 파일 수 ≥ 12 · next.config.ts · open-next.config.ts · instrumentation-client.ts · app/route.ts · app/[lang]/layout.tsx · app/[lang]/page.tsx · src/content/notes.ts · src/content/artifact-mode.ts · src/observability/sentry-client.ts 포함 · 제외 자리의 파일 0 · 위반 0',
    () => {
      const { files, links } = scanTree();
      check(files.length >= 12, 'bd-2 스캔 파일 수 ≥ 12(공허 방지)');
      const missing = REQUIRED_FILES.filter((rel) => !files.includes(rel));
      check(missing.length === 0, `bd-2 필수 파일 포함 — 빠짐: ${missing.join(' · ')}`);
      const excluded = files.filter((rel) => {
        const segments = rel.split('/');
        return EXCLUDED_TOP.has(segments[0]) || segments.some((segment) => EXCLUDED_ANY.has(segment));
      });
      check(excluded.length === 0, 'bd-2 제외 자리의 파일 0');
      check(existsSync(join(WEB, 'tests', 'boundary.test.ts')) && existsSync(join(WEB, 'scripts', 'bundle-budget.test.mjs')), 'bd-2 제외 대조: tests · scripts에 소스가 있는데 집합 밖이다');
      check(links.length === 0, `bd-2 범위 안 링크 0(따라가지 않는 항목 — ${links.join(' · ')})`);
      check(
        isDeepStrictEqual(contentForms(readWebFile('src/content/notes.ts'), 'src/content/notes.ts'), ['type-import']),
        'bd-2 판정 대조: src/content/notes.ts의 @jt/content 참조 = import type 하나(스캐너가 실제 트리의 import를 읽는다 — 공허 방지)',
      );
      const violations = files.flatMap((rel) => checkSource(readWebFile(rel), rel).map((violation) => `${rel} ${violation.rule}/${violation.form}`));
      check(violations.length === 0, `bd-2 위반 0 — ${violations.join(' · ')}`);
    },
  );

  it("bd-3 'use server' 0 — 실제 트리에 지시문 0 / 양성 짝(임시 파일의 'use server' · \"use server\" · 함수 본문 지시문은 걸린다 · 언급은 0)", () => {
    const { files } = scanTree();
    const directives = files.filter((rel) => checkSource(readWebFile(rel), rel).some((violation) => violation.rule === 'use-server'));
    check(directives.length === 0, `bd-3 실제 트리 'use server' 지시문 0 — ${directives.join(' · ')}`);
    const planted = judgeCorpus([
      { name: "'use server'", ext: 'ts', text: ["'use server';", 'export async function a() {}'].join(LF) },
      { name: '"use server"', ext: 'ts', text: ['"use server"', 'export async function a() {}'].join(LF) },
      { name: '함수 본문', ext: 'ts', text: ['export async function a() {', '  "use server";', '  return 1;', '}'].join(LF) },
    ]);
    const unseen = planted.filter(({ violations }) => !violations.some((violation) => violation.rule === 'use-server'));
    check(unseen.length === 0, `bd-3 양성 짝 — 걸리지 않은 사례: ${unseen.map(({ name }) => name).join(' · ')}`);
    const mentions = judgeCorpus([{ name: '언급', ext: 'ts', text: ["// 'use server'", "const d = 'use server';"].join(LF) }]);
    check(mentions.every(({ violations }) => violations.length === 0), 'bd-3 주석 · 값 자리의 언급은 0');
  });

  it("bd-5 'use client' import — 실제 트리의 'use client' 파일 ≥ 1(CdnImage.tsx)이고 src/content/** · src/i18n/dictionary.ts · src/generated/** · *.json import 0 / 양성 짝: 임시 'use client' · \"use client\" 파일의 import ko from '../i18n/ko.json'은 둘 다 걸리고 지시문 없는 파일의 같은 import는 걸리지 않는다", () => {
    const { files } = scanTree();
    const clientFiles = files.filter((rel) => isClientFile(scanSource(readWebFile(rel), /\.(?:tsx|jsx)$/.test(rel))));
    check(clientFiles.length >= 1 && clientFiles.includes('src/design/components/CdnImage.tsx'), "bd-5 실제 트리 'use client' 파일 ≥ 1(CdnImage.tsx — 공허 방지)");
    const leaks = clientFiles.filter((rel) => checkSource(readWebFile(rel), rel).some((violation) => violation.rule === 'client-import'));
    check(leaks.length === 0, `bd-5 실제 트리 'use client' 파일의 금지 import 0 — ${leaks.join(' · ')}`);
    const at = 'src/design/Probe.tsx';
    const KO_JSON = "import ko from '../i18n/ko.json';";
    const planted = judgeCorpus([
      { name: "'use client' + ko.json(설계)", ext: 'tsx', at, text: ["'use client';", KO_JSON].join(LF) },
      { name: '"use client" + ko.json(설계)', ext: 'tsx', at, text: ['"use client";', KO_JSON].join(LF) },
      { name: '머리 주석 뒤 지시문 + ko.json', ext: 'tsx', at, text: ['// 머리 주석', "'use client'", KO_JSON].join(LF) },
      { name: 'dictionary', ext: 'tsx', at, text: ["'use client';", "import { getDictionary } from '../i18n/dictionary';"].join(LF) },
      { name: 'dictionary.ts import type', ext: 'tsx', at, text: ["'use client';", "import type { Dictionary } from '../i18n/dictionary.ts';"].join(LF) },
      { name: 'src/content', ext: 'tsx', at, text: ["'use client';", "import { getStudyNotes } from '../content/notes';"].join(LF) },
      { name: 'src/generated', ext: 'tsx', at, text: ["'use client';", "import meta from '../generated/content/meta';"].join(LF) },
      { name: '동적 import dictionary', ext: 'tsx', at, text: ["'use client';", "const m = await import('../i18n/dictionary');"].join(LF) },
    ]);
    const unseen = planted.filter(({ violations }) => !violations.some((violation) => violation.rule === 'client-import'));
    check(unseen.length === 0, `bd-5 양성 짝 — 걸리지 않은 사례: ${unseen.map(({ name }) => name).join(' · ')}`);
    const quiet = judgeCorpus([
      { name: '지시문 없음 + ko.json(설계)', ext: 'tsx', at, text: KO_JSON },
      { name: "'use client' + locales(허용 대상)", ext: 'tsx', at, text: ["'use client';", "import { isLocale } from '../i18n/locales';"].join(LF) },
      { name: "지시문이 첫 문장이 아님 + ko.json", ext: 'tsx', at, text: [KO_JSON, "'use client';"].join(LF) },
    ]);
    const noisy = quiet.filter(({ violations }) => violations.some((violation) => violation.rule === 'client-import'));
    check(noisy.length === 0, `bd-5 지시문 없는 파일 · 허용 대상은 걸리지 않는다 — 걸린 사례: ${noisy.map(({ name }) => name).join(' · ')}`);
  });
});

describe('조건부 exports(D9 ② · C-3 ①)', () => {
  it(
    'bd-4 조건부 exports — packages/content/package.json exports["."] 키 순서 정확 [react-server, browser, worker, workerd, edge-light, default] · 앞 다섯 = ./src/node-only.js · default = ./src/index.ts · node-only.js import → 고정 문구로 reject · 같은 시험 프로세스의 @jt/content 값 import = default(LANGS 셋)',
    async () => {
      const pkg = JSON.parse(readFileSync(PACKAGE_JSON, 'utf8')) as Record<string, unknown>;
      const exportsField = pkg.exports;
      const isObject = (value: unknown): value is Record<string, unknown> => typeof value === 'object' && value !== null && !Array.isArray(value);
      check(isObject(exportsField) && isDeepStrictEqual(Object.keys(exportsField), ['.']), 'bd-4 exports 키 = ["."]');
      const dot = isObject(exportsField) ? exportsField['.'] : undefined;
      check(isObject(dot), 'bd-4 exports["."] = 조건 객체');
      const conditions = isObject(dot) ? dot : {};
      check(isDeepStrictEqual(Object.keys(conditions), CONDITION_ORDER), 'bd-4 조건 키 순서 정확(조건 앞 · default 끝)');
      check(CONDITION_ORDER.slice(0, 5).every((condition) => conditions[condition] === NODE_ONLY_TARGET), 'bd-4 앞 다섯 = ./src/node-only.js');
      check(conditions.default === DEFAULT_TARGET, 'bd-4 default = ./src/index.ts');
      check(existsSync(NODE_ONLY_FILE), 'bd-4 packages/content/src/node-only.js 존재');
      let rejection: unknown = null;
      try {
        await import(/* @vite-ignore */ pathToFileURL(NODE_ONLY_FILE).href);
      } catch (error) {
        rejection = error;
      }
      check(rejection instanceof Error && rejection.message === NODE_ONLY_MESSAGE, 'bd-4 node-only.js import → 고정 문구로 reject');
      const { LANGS } = await import('@jt/content');
      check(isDeepStrictEqual([...LANGS], ['ko', 'en', 'ja']), 'bd-4 같은 시험 프로세스의 @jt/content 값 import = default(LANGS 셋)');
    },
    30_000,
  );
});

// ---------- Sentry import 간선(sn-2 · T100 설계 C-2 · D6) ----------

/**
 * 허용 간선 정확히 둘(`<파일> <지정자> <꼴>`) — 런타임 SDK는 instrumentation-client.ts(브라우저 진입)만, next.config.ts는 빌드 전용 /config만.
 * 'use client' 컴포넌트도 서버에서 SSR되므로 그 밖 자리의 import는 SDK를 Worker 번들에 넣는다(FR-027 · web.md 서버 번들 금지 목록).
 */
const SENTRY_ALLOWED_EDGES = ['instrumentation-client.ts @sentry/nextjs value-import', 'next.config.ts @sentry/nextjs/config value-import'];

/** Sentry 참조 — 두 스코프의 꾸러미 이름(하위 경로 포함) · 해석 경로의 node_modules/@sentry · node_modules/@sentry-internal 세그먼트 */
function sentryReference(specifier: string, rel: string): boolean {
  if (/^@sentry(?:-internal)?\//.test(specifier)) return true;
  const local = resolveLocal(specifier, rel);
  if (local === null) return false;
  const segments = local.split(sep);
  return segments.some((segment, k) => segment === 'node_modules' && (segments[k + 1] === '@sentry' || segments[k + 1] === '@sentry-internal'));
}

/** 원문의 Sentry import 간선(언급 0 · 형 import · typeof import 포함 — 꼴과 무관하게 센다) */
function sentryEdges(source: string, rel: string): string[] {
  const scan = scanSource(source, /\.(?:tsx|jsx)$/.test(rel));
  return scan.literals.flatMap((literal) => {
    if (!sentryReference(literal.value, rel)) return [];
    const form = importForm(scan.masked, literal);
    return form === 'mention' ? [] : [`${rel} ${literal.value} ${form}`];
  });
}

const unallowedSentryEdges = (edges: readonly string[]): string[] => edges.filter((edge) => !SENTRY_ALLOWED_EDGES.includes(edge));

/** 만들지 않는 파일(설계 D6 — instrumentation 훅 · sentry.*.config(서버 · edge · 클라이언트) · global-error) */
const FORBIDDEN_SENTRY_FILES = [/(?:^|\/)instrumentation\.[^/]+$/, /(?:^|\/)sentry\.[^/]*config\.[^/]+$/, /(?:^|\/)global-error\.[^/]+$/];
const isForbiddenSentryFile = (rel: string): boolean => FORBIDDEN_SENTRY_FILES.some((pattern) => pattern.test(rel));

type SentryCase = { readonly name: string; readonly at: string; readonly text: string };

/** 허용 밖 간선이 생겨야 하는 꼴(양성 짝) */
const SENTRY_CAUGHT: readonly SentryCase[] = [
  { name: 'next.config 자리의 루트 @sentry/nextjs import', at: 'next.config.ts', text: "import { withSentryConfig } from '@sentry/nextjs';" },
  { name: "'use client' 파일의 import", at: 'src/design/components/Probe.tsx', text: ["'use client';", "import * as Sentry from '@sentry/nextjs';"].join(LF) },
  { name: '다른 파일의 /config import', at: 'app/[lang]/page.tsx', text: "import { withSentryConfig } from '@sentry/nextjs/config';" },
  { name: '순수 옵션 모듈의 형 import(SDK import 0)', at: 'src/observability/sentry-client.ts', text: "import type { BrowserOptions } from '@sentry/nextjs';" },
  { name: 'instrumentation-client.ts의 /config import', at: 'instrumentation-client.ts', text: "import { withSentryConfig } from '@sentry/nextjs/config';" },
  { name: '동적 import(다른 스코프 꾸러미)', at: 'src/lib/probe.ts', text: "const s = await import('@sentry/browser');" },
  { name: 'require(@sentry-internal)', at: 'src/lib/probe.ts', text: "const s = require('@sentry-internal/replay');" },
  { name: '상대 경로로 node_modules/@sentry 진입', at: 'src/lib/probe.ts', text: "import x from '../../node_modules/@sentry/core/build/esm/index.js';" },
];

/** 허용 간선 · 언급 · 이름 접두 충돌은 걸리지 않는다(음성 짝) */
const SENTRY_QUIET: readonly SentryCase[] = [
  { name: '허용 간선 — instrumentation-client.ts', at: 'instrumentation-client.ts', text: "import * as Sentry from '@sentry/nextjs';" },
  { name: '허용 간선 — next.config.ts', at: 'next.config.ts', text: "import { withSentryConfig } from '@sentry/nextjs/config';" },
  { name: '주석 · 문자열 안 언급', at: 'src/lib/probe.ts', text: ["// import '@sentry/nextjs';", "const name = '@sentry/nextjs';"].join(LF) },
  { name: '이름 접두 충돌', at: 'src/lib/probe.ts', text: "import x from '@sentryx/nextjs';" },
];

// ---------- 루트 instrumentation-client 모듈 import 0(sn-2b · 리뷰 r3) ----------

/** 루트 instrumentation-client 모듈(확장자 없는 절대 경로) · 소스 확장자 · 별칭 꼴(마지막 세그먼트가 instrumentation-client) */
const INSTRUMENTATION_CLIENT = join(WEB, 'instrumentation-client');
const SOURCE_SUFFIX = /\.(?:ts|tsx|mts|cts|js|jsx|mjs|cjs)$/;
const INSTRUMENTATION_CLIENT_ALIAS = /(?:^|\/)instrumentation-client(?:\.(?:ts|tsx|mts|cts|js|jsx|mjs|cjs))?$/;

/**
 * 지정자의 리소스 질의 · 조각 꼬리('?…' · '#…')를 뗀다(리뷰 r4 C4 — 번들러는 꼬리를 뗀 경로로 같은 모듈을 푼다: '../../instrumentation-client?v=1' ·
 * '../../instrumentation-client.ts#frag'). 처음 글자의 '#'는 꼬리가 아니라 하위 경로 import 이름(#entry)이라 그대로 둔다.
 */
function withoutResourceTail(specifier: string): string {
  const cut = specifier.search(/[?#]/);
  return cut > 0 ? specifier.slice(0, cut) : specifier;
}

/**
 * 루트 instrumentation-client 모듈을 가리키는 지정자인가 — 브라우저 진입 파일을 다른 소스가 import하면 그 안의 SDK import가 서버 렌더 코드로
 * 끌려간다(sn-2의 간선 수는 @sentry/* 지정자만 세므로 이 우회를 보지 못한다). 질의 · 조각 꼬리를 먼저 떼고(withoutResourceTail) 판정한다.
 * 상대 · 절대 · file: 지정자는 해석 경로(확장자 뗌)가 루트 모듈과 같은지 본다(다른 위치의 같은 이름은 아니다). 꾸러미 이름 꼴은 별칭(tsconfig
 * paths · '@/' · '~/' · baseUrl)으로 보고 마지막 세그먼트가 instrumentation-client면 잡는다 — 지금 tsconfig에는 paths · baseUrl이 없다.
 * 이름을 바꾸는 별칭(#entry 같은 하위 경로 import)은 이름으로 못 잡는다. 리터럴이 아닌 동적 import(import(변수) · 식으로 만든 지정자)는 정적으로
 * 판정할 수 없다 — 그 꼴의 마지막 방어선은 서버 번들 가드(apps/web/scripts/server-bundle-guard.mjs — 과제 T093: 서버 번들의 Sentry SDK 코드 0)다.
 */
function instrumentationClientReference(rawSpecifier: string, rel: string): boolean {
  const specifier = withoutResourceTail(rawSpecifier);
  const local = resolveLocal(specifier, rel);
  if (local === null) return INSTRUMENTATION_CLIENT_ALIAS.test(specifier);
  const stem = local.replace(SOURCE_SUFFIX, '');
  return process.platform === 'win32' ? stem.toLowerCase() === INSTRUMENTATION_CLIENT.toLowerCase() : stem === INSTRUMENTATION_CLIENT;
}

/** 원문의 루트 instrumentation-client import 간선(언급 0 · 형 import · 동적 · require · 재내보내기 포함 — 꼴과 무관하게 센다) */
function instrumentationClientEdges(source: string, rel: string): string[] {
  const scan = scanSource(source, /\.(?:tsx|jsx)$/.test(rel));
  return scan.literals.flatMap((literal) => {
    if (!instrumentationClientReference(literal.value, rel)) return [];
    const form = importForm(scan.masked, literal);
    return form === 'mention' ? [] : [`${rel} ${literal.value} ${form}`];
  });
}

/** 루트 instrumentation-client를 import하는 꼴(양성 짝 — 상대 · 확장자 · 동적 · 별칭 · 재내보내기 · 형 import) */
const INSTRUMENTATION_CLIENT_CAUGHT: readonly SentryCase[] = [
  { name: '상대 경로 값 import(src/lib)', at: 'src/lib/probe.ts', text: "import { onRouterTransitionStart } from '../../instrumentation-client';" },
  { name: '확장자 붙은 부수 효과 import(app/[lang])', at: 'app/[lang]/page.tsx', text: "import '../../instrumentation-client.ts';" },
  { name: "'use client' 컴포넌트의 동적 import", at: 'src/design/components/Probe.tsx', text: ["'use client';", "const m = await import('../../../instrumentation-client');"].join(LF) },
  { name: '별칭 경로(@/)', at: 'app/[lang]/layout.tsx', text: "import { onRouterTransitionStart } from '@/instrumentation-client';" },
  { name: '루트 파일의 재내보내기', at: 'probe.ts', text: "export * from './instrumentation-client';" },
  { name: 'require', at: 'src/lib/probe.ts', text: "const m = require('../../instrumentation-client.js');" },
  { name: '형 import', at: 'src/lib/probe.ts', text: "import type * as Entry from '../../instrumentation-client';" },
  // 리뷰 r4 C4: 리소스 질의 · 조각 꼬리가 붙은 지정자(번들러가 꼬리를 떼고 같은 모듈로 푼다)
  { name: '리소스 질의 꼬리(?v=1)', at: 'src/lib/probe.ts', text: "import { onRouterTransitionStart } from '../../instrumentation-client?v=1';" },
  { name: '확장자 + 조각 꼬리(.ts#frag)', at: 'src/lib/probe.ts', text: "import '../../instrumentation-client.ts#frag';" },
  { name: '별칭 경로 + 질의 꼬리(@/…?raw)', at: 'app/[lang]/layout.tsx', text: "import entry from '@/instrumentation-client?raw';" },
];

/** 걸리지 않아야 하는 꼴(음성 짝 — 언급 · 이름 접두 충돌 · 다른 위치의 같은 이름 · 진입 파일이 순수 모듈을 import) */
const INSTRUMENTATION_CLIENT_QUIET: readonly SentryCase[] = [
  { name: '주석 · 문자열 안 언급', at: 'src/lib/probe.ts', text: ["// import '../../instrumentation-client';", "const name = '../../instrumentation-client';"].join(LF) },
  { name: '이름 접두 충돌(-helper · s)', at: 'src/lib/probe.ts', text: ["import a from '../../instrumentation-client-helper';", "import b from '../../instrumentation-clients';"].join(LF) },
  { name: '다른 위치의 같은 이름(src/lib/instrumentation-client)', at: 'src/lib/probe.ts', text: "import x from './instrumentation-client';" },
  {
    name: '꼬리가 붙은 접두 충돌 · 다른 위치(C4 음성 짝)',
    at: 'src/lib/probe.ts',
    text: ["import a from '../../instrumentation-client-helper?v=1';", "import b from './instrumentation-client#frag';", "import c from '@/instrumentation-clients?raw';"].join(LF),
  },
  { name: '진입 파일이 순수 옵션 모듈을 import', at: 'instrumentation-client.ts', text: "import { buildSentryClientOptions } from './src/observability/sentry-client';" },
];

describe('Sentry import 간선(sn-2 · T100 C-2)', () => {
  it(
    'sn-2b 실제 트리 — 루트 instrumentation-client 모듈을 상대 · 별칭 경로로 import하는 소스 0(진입 파일의 SDK가 서버 렌더 코드로 끌려가는 우회) / 양성 짝: 상대 · 확장자 · 동적 · 별칭 · 재내보내기 · require · 형 import · 질의 · 조각 꼬리(?v=1 · #frag)는 걸리고, 언급 · 접두 충돌 · 다른 위치의 같은 이름(꼬리가 붙어도)은 0',
    () => {
      const { files } = scanTree();
      check(files.includes('instrumentation-client.ts'), 'sn-2b 공허 방지: 스캔 집합에 instrumentation-client.ts');
      const edges = files.flatMap((rel) => instrumentationClientEdges(readWebFile(rel), rel));
      check(edges.length === 0, `sn-2b 실제 트리 루트 instrumentation-client import 0 — ${edges.join(' · ')}`);
      const missed = INSTRUMENTATION_CLIENT_CAUGHT.filter(({ text, at }) => instrumentationClientEdges(text, at).length === 0);
      check(missed.length === 0, `sn-2b 양성 짝 — 걸리지 않은 사례: ${missed.map(({ name }) => name).join(' · ')}`);
      const noisy = INSTRUMENTATION_CLIENT_QUIET.filter(({ text, at }) => instrumentationClientEdges(text, at).length > 0);
      check(noisy.length === 0, `sn-2b 음성 짝 — 걸린 사례: ${noisy.map(({ name }) => name).join(' · ')}`);
    },
  );

  it(
    "sn-2 실제 트리 — @sentry/* · @sentry-internal/* import 간선 정확히 둘(instrumentation-client.ts → @sentry/nextjs · next.config.ts → @sentry/nextjs/config) · 그 밖 0 · instrumentation.* · sentry.*.config.* · global-error.* 파일 0 · .env.sentry-build-plugin 0 / 양성 짝: next.config 자리의 루트 import · 'use client' 파일의 import · 다른 파일의 /config import 등은 걸리고 허용 간선 · 언급은 0",
    () => {
      const { files } = scanTree();
      check(files.includes('instrumentation-client.ts') && files.includes('next.config.ts'), 'sn-2 스캔 집합에 instrumentation-client.ts · next.config.ts(공허 방지)');
      const edges = files.flatMap((rel) => sentryEdges(readWebFile(rel), rel)).sort();
      check(
        isDeepStrictEqual(edges, [...SENTRY_ALLOWED_EDGES].sort()),
        `sn-2 실제 트리 Sentry 간선 = 허용 둘 정확(수 ${edges.length}) — 허용 밖: ${unallowedSentryEdges(edges).join(' · ')}`,
      );
      const forbiddenFiles = files.filter(isForbiddenSentryFile);
      check(forbiddenFiles.length === 0, `sn-2 만들지 않는 파일 0 — ${forbiddenFiles.join(' · ')}`);
      for (const [label, dir] of [
        ['apps/web', WEB],
        ['저장소 루트', REPO],
      ] as const) {
        check(!existsSync(join(dir, '.env.sentry-build-plugin')), `sn-2 ${label}에 .env.sentry-build-plugin 0(번들러 플러그인이 process.env에 싣는다 — web.md .env 금지)`);
      }
      const missed = SENTRY_CAUGHT.filter(({ text, at }) => unallowedSentryEdges(sentryEdges(text, at)).length === 0);
      check(missed.length === 0, `sn-2 양성 짝 — 걸리지 않은 사례: ${missed.map(({ name }) => name).join(' · ')}`);
      const noisy = SENTRY_QUIET.filter(({ text, at }) => unallowedSentryEdges(sentryEdges(text, at)).length > 0);
      check(noisy.length === 0, `sn-2 음성 짝 — 걸린 사례: ${noisy.map(({ name }) => name).join(' · ')}`);
      const named = ['instrumentation.ts', 'src/instrumentation.js', 'sentry.server.config.ts', 'sentry.edge.config.mjs', 'sentry.client.config.ts', 'app/global-error.tsx', 'app/[lang]/global-error.js'];
      check(named.every(isForbiddenSentryFile), 'sn-2 양성 짝 — 만들지 않는 파일 이름은 모두 걸린다');
      check(!['instrumentation-client.ts', 'src/observability/sentry-client.ts', 'app/[lang]/error.tsx'].some(isForbiddenSentryFile), 'sn-2 음성 짝 — 허용 파일 이름은 걸리지 않는다');
    },
  );
});
