// apps/web/tests/i18n.test.ts — T091 조각 ③(시험 먼저 · vitest). 짝 구현 = apps/web/src/i18n/{ko,en,ja}.json(사전 문면)
//   · apps/web/src/i18n/locales.ts(LOCALES · isLocale).
//
// 정본: specs/003-platform-foundation/design/t091-design.md — D10(i18n — 사전 · 로케일) · D14 ③ dc-1–dc-4.
//   규칙: .claude/rules/web.md 「i18n」(로케일은 URL 경로로만 · 런타임 i18n 라이브러리 0 · 정적 사전).
// 빨강(구현 전): 사전 JSON · 로케일 모듈 부재 → 존재 단언 실패(읽기 · 동적 import는 존재 단언 뒤에만 돈다).
// 사전 모듈의 형 검사(`const en: Dictionary = enJson`)는 빠진 키만 잡는다 — JSON 모듈 값에는 초과 속성 검사가 없어서
//   양방향 키 동치 · 빈 값 0 · 자리표시 집합 같음은 이 런타임 시험이 본다(D10).
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 id · 파일 · 키 경로 · 규칙만이다(사전 문면 0).
// 부재 단언(어긋남 0)마다 양성 짝을 둔다(D15): 판정 도우미 대조(심은 어긋남을 잡는다) · D10 최소 키 하한 · notes.readingTime의 {minutes}.
// 제어 문자는 String.fromCharCode로 만든다(편집 도구 · 셸이 날글자나 이스케이프를 바꾸지 않게).

import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

import { describe, expect, it } from 'vitest';

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL('..', import.meta.url));

const I18N_DIR = 'src/i18n';
const LOCALES_FILE = 'src/i18n/locales.ts';

/** 사전 파일의 언어 — 시험 자기 상수(파일 이름 src/i18n/<lang>.json · ko가 기준) */
const DICT_LANGS = ['ko', 'en', 'ja'] as const;
type DictLang = (typeof DICT_LANGS)[number];

/** D10 「키(최소)」 — 잎 키 경로(nav.locale.<lang> = 그 언어의 자기 이름) */
const MIN_KEYS = [
  'site.title',
  'site.description',
  'nav.label',
  'nav.locale.ko',
  'nav.locale.en',
  'nav.locale.ja',
  'project.heading',
  'project.body',
  'notes.heading',
  'notes.empty',
  'notes.readingTime',
  'notes.translationMissing',
  'footer.text',
];

/** D10 — notes.readingTime의 자리표시 */
const READING_TIME_KEY = 'notes.readingTime';
const READING_TIME_PLACEHOLDERS = ['minutes'];

/** 키 이름 꼴 — 식별자(경로를 `.`으로 이어도 모호하지 않다 · 사전 접근 dict.a.b) */
const KEY_NAME = /^[A-Za-z][A-Za-z0-9]*$/;
/** 자리표시 `{name}` — name은 식별자 */
const PLACEHOLDER = /\{([A-Za-z][A-Za-z0-9]*)\}/g;

/** 시험 소스에 날글자 · 이스케이프로 쓰지 않는 글자(머리 주석) */
const LF = String.fromCharCode(0x0a);

type LocalesModule = typeof import('../src/i18n/locales.ts');

type Dictionaries = Record<DictLang, Record<string, unknown>>;

/** 잎 — 키 경로와 값(값은 판정에만 쓰고 출력하지 않는다) */
type Leaf = { path: string; value: unknown };

// ---------- 도우미 ----------

function check(cond: boolean, label: string): void {
  expect(cond, label).toBe(true);
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

/**
 * 사전 읽기 — 존재 단언(빨강의 이유) → JSON 구문 → 최상위 = 객체.
 * 실패 메시지에 파일 문면 · 파서 메시지를 싣지 않는다(파서 메시지는 입력 조각을 인용한다).
 */
function readDictionary(lang: DictLang, id: string): Record<string, unknown> {
  const rel = `${I18N_DIR}/${lang}.json`;
  const abs = join(WEB, rel);
  check(existsSync(abs), `${id} apps/web/${rel} 존재`);
  let parsed: unknown = null;
  let parsedOk = true;
  try {
    parsed = JSON.parse(readFileSync(abs, 'utf8'));
  } catch {
    parsedOk = false;
  }
  check(parsedOk, `${id} apps/web/${rel} JSON 구문`);
  check(isRecord(parsed), `${id} apps/web/${rel} 최상위 = 객체`);
  return parsed as Record<string, unknown>;
}

function readDictionaries(id: string): Dictionaries {
  return { ko: readDictionary('ko', id), en: readDictionary('en', id), ja: readDictionary('ja', id) };
}

/** 존재 단언 뒤에만 동적 import한다 */
async function loadLocales(id: string): Promise<LocalesModule> {
  check(existsSync(join(WEB, LOCALES_FILE)), `${id} apps/web/${LOCALES_FILE} 존재`);
  return await import('../src/i18n/locales.ts');
}

/** 잎 목록 — 비지 않은 객체는 내려가고, 그 밖(문자열 · 수 · 배열 · null · 빈 객체)은 잎이다(빈 객체도 잎 — dc-2가 잡는다) */
function leavesOf(node: Record<string, unknown>, prefix = ''): Leaf[] {
  const leaves: Leaf[] = [];
  for (const key of Object.keys(node)) {
    const path = prefix === '' ? key : `${prefix}.${key}`;
    const value = node[key];
    if (isRecord(value) && Object.keys(value).length > 0) leaves.push(...leavesOf(value, path));
    else leaves.push({ path, value });
  }
  return leaves;
}

function pathsOf(node: Record<string, unknown>): string[] {
  return leavesOf(node).map((leaf) => leaf.path);
}

/** 키 이름 꼴(KEY_NAME) 밖의 키 — 그 키까지의 경로(모든 깊이) */
function badKeyPaths(node: Record<string, unknown>, prefix = ''): string[] {
  const bad: string[] = [];
  for (const key of Object.keys(node)) {
    const path = prefix === '' ? key : `${prefix}.${key}`;
    if (!KEY_NAME.test(key)) bad.push(path);
    const value = node[key];
    if (isRecord(value)) bad.push(...badKeyPaths(value, path));
  }
  return bad;
}

/** 경로 집합 차이 — a에만 · b에만 */
function pathDiff(a: readonly string[], b: readonly string[]): { onlyA: string[]; onlyB: string[] } {
  return { onlyA: a.filter((path) => !b.includes(path)), onlyB: b.filter((path) => !a.includes(path)) };
}

/** dc-2 잎 값 규칙 — 어긋난 까닭(값 없이) 또는 null */
function leafFault(value: unknown): string | null {
  if (typeof value !== 'string') return '문자열 아님';
  if (value.length === 0) return '빈 문자열';
  if (value.trim() !== value) return '앞뒤 공백';
  return null;
}

/** 문자열 잎만 — 키 경로 → 값 */
function stringLeaves(node: Record<string, unknown>): Map<string, string> {
  const map = new Map<string, string>();
  for (const { path, value } of leavesOf(node)) {
    if (typeof value === 'string') map.set(path, value);
  }
  return map;
}

/** 자리표시 이름 집합(정렬 · 중복 0) */
function placeholdersOf(text: string): string[] {
  return [...new Set([...text.matchAll(PLACEHOLDER)].map((match) => match[1]))].sort();
}

/** 자리표시를 걷은 뒤 중괄호가 남는가(깨진 자리표시 · 날 중괄호) */
function hasStrayBrace(text: string): boolean {
  const rest = text.replace(PLACEHOLDER, '');
  return rest.includes('{') || rest.includes('}');
}

// ---------- 판정 도우미 대조(부재 단언의 양성 짝 — D15) ----------

/** dc-1: 잎 경로 · 집합 차이 · 키 이름 꼴 판정이 심은 어긋남을 잡는다 */
function checkPathProbe(id: string): void {
  const label = `${id} 판정 도우미 대조`;
  check(
    isDeepStrictEqual(pathsOf({ a: { b: 'x', c: { d: 'y' } }, e: 'z', f: {} }), ['a.b', 'a.c.d', 'e', 'f']),
    `${label}: 잎 경로(중첩 · 빈 객체도 잎)`,
  );
  const diff = pathDiff(['a', 'b'], ['a', 'c']);
  check(isDeepStrictEqual(diff, { onlyA: ['b'], onlyB: ['c'] }), `${label}: 집합 차이 양방향`);
  check(isDeepStrictEqual(pathDiff(['a', 'b'], ['b', 'a']), { onlyA: [], onlyB: [] }), `${label}: 같은 집합(순서 무관) → 차이 0`);
  const planted: unknown = JSON.parse('{"ok":{"a.b":"x","b-c":"y","good":"z"},"__proto__":"w"}');
  check(
    isRecord(planted) && isDeepStrictEqual(badKeyPaths(planted).sort(), ['__proto__', 'ok.a.b', 'ok.b-c']),
    `${label}: 키 이름 꼴 밖(점 · 하이픈 · 밑줄 시작)을 잡는다`,
  );
}

/** dc-2: 잎 값 규칙이 빈 값 · 앞뒤 공백 · 문자열 아닌 값을 잡고 정상 문자열은 통과시킨다 */
function checkLeafProbe(id: string): void {
  const label = `${id} 판정 도우미 대조`;
  check(leafFault('') === '빈 문자열', `${label}: 빈 문자열을 잡는다`);
  check(leafFault(' a') === '앞뒤 공백', `${label}: 앞 공백을 잡는다`);
  check(leafFault(`a${LF}`) === '앞뒤 공백', `${label}: 뒤 줄바꿈을 잡는다`);
  check(leafFault(1) === '문자열 아님', `${label}: 수를 잡는다`);
  check(leafFault({}) === '문자열 아님', `${label}: 빈 객체를 잡는다`);
  check(leafFault(['a']) === '문자열 아님', `${label}: 배열을 잡는다`);
  check(leafFault(null) === '문자열 아님', `${label}: null을 잡는다`);
  check(leafFault('a b') === null, `${label}: 가운데 공백은 통과`);
}

/** dc-3: 자리표시 집합 · 날 중괄호 판정 */
function checkPlaceholderProbe(id: string): void {
  const label = `${id} 판정 도우미 대조`;
  check(isDeepStrictEqual(placeholdersOf('{b} · {a} · {a}'), ['a', 'b']), `${label}: 자리표시 집합(정렬 · 중복 0)`);
  check(isDeepStrictEqual(placeholdersOf('none'), []), `${label}: 자리표시 없음 → 빈 집합`);
  check(!hasStrayBrace('{a} · {b}'), `${label}: 자리표시만 → 날 중괄호 0`);
  check(hasStrayBrace('{a'), `${label}: 닫히지 않은 중괄호를 잡는다`);
  check(hasStrayBrace('a}'), `${label}: 날 닫는 중괄호를 잡는다`);
  check(hasStrayBrace('{ a }'), `${label}: 식별자가 아닌 자리표시를 잡는다`);
}

// ---------- 사전(D10) ----------

describe('src/i18n/{ko,en,ja}.json — 사전(D10)', () => {
  it('dc-1 키 동치 — ko · en · ja 잎 키 경로 집합이 같다(양방향 — 다른 키는 경로만) · D10 최소 키 ⊆ ko(공허 방지) · 키 이름 = 식별자', () => {
    const dicts = readDictionaries('dc-1');
    checkPathProbe('dc-1');
    const koPaths = pathsOf(dicts.ko);
    for (const lang of ['en', 'ja'] as const) {
      const { onlyA: onlyKo, onlyB: onlyOther } = pathDiff(koPaths, pathsOf(dicts[lang]));
      check(
        onlyKo.length === 0 && onlyOther.length === 0,
        `dc-1 ${lang}.json 잎 키 경로 = ko.json — ko에만: ${onlyKo.join(' · ')} / ${lang}에만: ${onlyOther.join(' · ')}`,
      );
    }
    const missing = MIN_KEYS.filter((path) => !koPaths.includes(path));
    check(missing.length === 0, `dc-1 D10 최소 키 ⊆ ko.json — 빠짐: ${missing.join(' · ')}`);
    for (const lang of DICT_LANGS) {
      const bad = badKeyPaths(dicts[lang]);
      check(bad.length === 0, `dc-1 ${lang}.json 키 이름 = 식별자 — 꼴 밖: ${bad.join(' · ')}`);
    }
  });

  it('dc-2 값 — 모든 잎 = 비지 않은 문자열 · 앞뒤 공백 0(어긋난 키는 경로만)', () => {
    const dicts = readDictionaries('dc-2');
    checkLeafProbe('dc-2');
    for (const lang of DICT_LANGS) {
      const leaves = leavesOf(dicts[lang]);
      check(leaves.length >= MIN_KEYS.length, `dc-2 ${lang}.json 잎 수 하한(D10 최소 키 수 — 공허 방지)`);
      const faults = leaves.flatMap(({ path, value }) => {
        const fault = leafFault(value);
        return fault === null ? [] : [`${path}(${fault})`];
      });
      check(faults.length === 0, `dc-2 ${lang}.json 잎 = 비지 않은 문자열 · 앞뒤 공백 0 — 어긋남: ${faults.join(' · ')}`);
    }
  });

  it('dc-3 자리표시 — 같은 키의 {name} 집합이 세 언어에서 같다 · 자리표시 밖 중괄호 0 · notes.readingTime = {minutes}(양성 짝)', () => {
    const dicts = readDictionaries('dc-3');
    checkPlaceholderProbe('dc-3');
    const ko = stringLeaves(dicts.ko);
    const koReadingTime = ko.get(READING_TIME_KEY);
    check(
      koReadingTime !== undefined && isDeepStrictEqual(placeholdersOf(koReadingTime), READING_TIME_PLACEHOLDERS),
      `dc-3 ko.json ${READING_TIME_KEY} 자리표시 = {minutes}(D10 — 양성 짝)`,
    );
    for (const lang of ['en', 'ja'] as const) {
      const other = stringLeaves(dicts[lang]);
      const mismatched = [...ko.keys()].filter((path) => {
        const text = other.get(path);
        return text !== undefined && !isDeepStrictEqual(placeholdersOf(text), placeholdersOf(ko.get(path) ?? ''));
      });
      check(mismatched.length === 0, `dc-3 ${lang}.json 자리표시 집합 = ko.json — 어긋난 키: ${mismatched.join(' · ')}`);
    }
    for (const lang of DICT_LANGS) {
      const stray = [...stringLeaves(dicts[lang])].filter(([, text]) => hasStrayBrace(text)).map(([path]) => path);
      check(stray.length === 0, `dc-3 ${lang}.json 자리표시 밖 중괄호 0 — 어긋난 키: ${stray.join(' · ')}`);
    }
  });
});

// ---------- 로케일(D10) ----------

/**
 * dc-4 사례 timeout — `@jt/content` 값 import가 packages/content 전체(unified · Shiki)를 적재한다(관찰 0.7–1.9 s).
 * vitest 기본 5 s를 Windows 백신 · 찬 캐시에서 넘을 수 있어 명시한다(건너뜀 0 — 넘으면 실패로 보인다).
 */
const DC4_TIMEOUT_MS = 30_000;

describe('src/i18n/locales.ts — LOCALES · isLocale(D10)', () => {
  it("dc-4 로케일 — LOCALES = @jt/content LANGS(순서 포함 — 시험의 값 import는 가드 밖) · isLocale 양성 셋 · 음성 fr · KO · ''(+ ko-KR · 앞 공백 · 프로토타입 이름)", async () => {
    const { LOCALES, isLocale } = await loadLocales('dc-4');
    const { LANGS } = await import('@jt/content');
    check(isDeepStrictEqual([...LOCALES], [...LANGS]), 'dc-4 LOCALES = @jt/content LANGS(순서 포함)');
    for (const value of ['ko', 'en', 'ja']) {
      check(isLocale(value), `dc-4 isLocale 양성 ${value}`);
    }
    const negatives = [
      { name: 'fr(설계 사례)', value: 'fr' },
      { name: 'KO(설계 사례 — 대소문자를 가린다)', value: 'KO' },
      { name: "''(설계 사례)", value: '' },
      { name: 'ko-KR(접두 일치 0)', value: 'ko-KR' },
      { name: '앞 공백', value: ' ko' },
      { name: 'constructor(자기 목록만)', value: 'constructor' },
      { name: '__proto__', value: '__proto__' },
      { name: 'toString', value: 'toString' },
    ];
    const wrong = negatives.filter(({ value }) => isLocale(value)).map(({ name }) => name);
    check(wrong.length === 0, `dc-4 isLocale 음성 → false — 어긋남: ${wrong.join(' · ')}`);
  }, DC4_TIMEOUT_MS);
});
