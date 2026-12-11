// apps/web/tests/notes.test.ts — T091 조각 ④(시험 먼저 · vitest). 짝 구현 = apps/web/src/content/artifact-mode.ts(assertArtifactMode — 순수)
//   · apps/web/src/content/notes.ts(생성 JSON 접근 · 모드 가드 연결 — nt-3 원문 판독).
//
// 정본: specs/003-platform-foundation/design/t091-design.md — D8 끝 목록(artifact-mode.ts · notes.ts — 〔B-4〕) · D14 ④ nt-1–nt-3.
//   까닭: next build(NODE_ENV = production)가 development 산출(draft 포함)이나 표식 없는 산출로 프리렌더하면 그 자리에서 던져 빌드가 실패한다(닫힌 쪽).
// 빨강(구현 전): 모듈 부재 → 존재 단언 실패(동적 import · 원문 읽기는 존재 단언 뒤에만 돈다).
// notes.ts는 import하지 않는다 — 생성 산출물(src/generated/content/*.json)은 조각 ⑤ 생성기가 만든다. nt-3은 원문 판독이다.
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 이름 · 규칙만이다(바늘 · 오류 메시지 0).
// 부재 단언마다 양성 짝을 둔다(D15): nt-1 통과 짝 · nt-2 바늘 판정식 대조 · nt-3 판독식 대조.

import { randomUUID } from 'node:crypto';
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

import { describe, expect, it } from 'vitest';

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL('..', import.meta.url));

const ARTIFACT_MODE_FILE = 'src/content/artifact-mode.ts';
const NOTES_FILE = 'src/content/notes.ts';

/** nt-3 기대 import 지정자(D8 — 생성 산출 자리 src/generated/content/) */
const MARKER_SPECIFIER = '../generated/content/_content-gen.json';
const STUDY_SPECIFIERS = ['../generated/content/study.ko.json', '../generated/content/study.en.json', '../generated/content/study.ja.json'];
const ARTIFACT_MODE_SPECIFIERS = ['./artifact-mode', './artifact-mode.ts'];
const GUARD_CALL = 'assertArtifactMode(';
const NODE_ENV_EXPR = 'process.env.NODE_ENV';

/** 시험 소스에 날글자 · 이스케이프로 쓰지 않는 글자(머리 주석) */
const LF = String.fromCharCode(0x0a);

type ArtifactModeModule = typeof import('../src/content/artifact-mode.ts');
type AssertFn = ArtifactModeModule['assertArtifactMode'];

const PRODUCTION_MARKER = { owner: 'content-gen', mode: 'production' };
const DEVELOPMENT_MARKER = { owner: 'content-gen', mode: 'development' };

/** nt-1 모드 가드 표(설계 사례 + 닫힌 쪽 사례) — pass = 던지지 않는다 · throw = Error를 던진다 */
const MODE_CASES: ReadonlyArray<{ name: string; meta: unknown; nodeEnv: string | undefined; expect: 'pass' | 'throw' }> = [
  { name: 'production 표식 · production → 통과(설계)', meta: PRODUCTION_MARKER, nodeEnv: 'production', expect: 'pass' },
  { name: 'development 표식 · production → 던짐(설계)', meta: DEVELOPMENT_MARKER, nodeEnv: 'production', expect: 'throw' },
  { name: 'undefined(표식 없음) · production → 던짐(설계)', meta: undefined, nodeEnv: 'production', expect: 'throw' },
  { name: '{} · production → 던짐(설계)', meta: {}, nodeEnv: 'production', expect: 'throw' },
  { name: "owner 'x' · production → 던짐(설계)", meta: { owner: 'x', mode: 'production' }, nodeEnv: 'production', expect: 'throw' },
  { name: '키 셋 · production → 던짐(설계)', meta: { owner: 'content-gen', mode: 'production', extra: 'x' }, nodeEnv: 'production', expect: 'throw' },
  { name: 'development 표식 · development → 통과(설계)', meta: DEVELOPMENT_MARKER, nodeEnv: 'development', expect: 'pass' },
  { name: 'development 표식 · test → 통과(설계)', meta: DEVELOPMENT_MARKER, nodeEnv: 'test', expect: 'pass' },
  { name: 'development 표식 · undefined → 통과(설계)', meta: DEVELOPMENT_MARKER, nodeEnv: undefined, expect: 'pass' },
  { name: '키 순서 바뀐 production 표식 · production → 통과', meta: { mode: 'production', owner: 'content-gen' }, nodeEnv: 'production', expect: 'pass' },
  { name: '표식 없음 · development → 통과(그 밖 nodeEnv는 아무것도 하지 않는다)', meta: undefined, nodeEnv: 'development', expect: 'pass' },
  { name: 'null · production → 던짐', meta: null, nodeEnv: 'production', expect: 'throw' },
  { name: '배열 · production → 던짐', meta: ['content-gen', 'production'], nodeEnv: 'production', expect: 'throw' },
  { name: '문자열 · production → 던짐', meta: 'production', nodeEnv: 'production', expect: 'throw' },
  { name: 'owner만(키 하나) · production → 던짐', meta: { owner: 'content-gen' }, nodeEnv: 'production', expect: 'throw' },
  { name: "mode 'PRODUCTION'(대소문자) · production → 던짐", meta: { owner: 'content-gen', mode: 'PRODUCTION' }, nodeEnv: 'production', expect: 'throw' },
  { name: "owner · mode 이름 바뀐 키 둘 · production → 던짐", meta: { owner: 'content-gen', modes: 'production' }, nodeEnv: 'production', expect: 'throw' },
];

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
async function loadArtifactMode(id: string): Promise<ArtifactModeModule> {
  check(existsSync(join(WEB, ARTIFACT_MODE_FILE)), `${id} apps/web/${ARTIFACT_MODE_FILE} 존재`);
  return await import('../src/content/artifact-mode.ts');
}

/** 가드 결과 — 던진 것이 Error가 아니면 따로 가른다 */
function outcomeOf(assert: AssertFn, meta: unknown, nodeEnv: string | undefined): 'pass' | 'throw' | 'non-error' {
  try {
    assert(meta, nodeEnv);
    return 'pass';
  } catch (error) {
    return error instanceof Error ? 'throw' : 'non-error';
  }
}

/** 던진 Error(던지지 않거나 Error가 아니면 null) */
function errorOf(assert: AssertFn, meta: unknown, nodeEnv: string | undefined): Error | null {
  try {
    assert(meta, nodeEnv);
    return null;
  } catch (error) {
    return error instanceof Error ? error : null;
  }
}

/** 오류가 바늘을 싣는가(message · cause) */
function carriesNeedle(error: Error, needle: string): boolean {
  return error.message.includes(needle) || error.cause !== undefined;
}

/** 원문에서 needle이 나오는 횟수(겹치지 않게) */
function countOf(source: string, needle: string): number {
  let count = 0;
  for (let at = source.indexOf(needle); at !== -1; at = source.indexOf(needle, at + needle.length)) count += 1;
  return count;
}

/** 원문의 모듈 지정자 — 정적 import · export … from · 부수 효과 import · 동적 import() · require()(root-route.test.ts와 같은 꼴) */
function moduleSpecifiers(source: string): string[] {
  return [...source.matchAll(/\b(?:from|import|require)\s*\(?\s*(['"`])([^'"`]*)\1/g)].map((match) => match[2]);
}

/** `import <이름> from '<지정자>'`의 기본 import 이름 */
function defaultImportName(source: string, specifier: string): string | null {
  for (const match of source.matchAll(/\bimport\s+([A-Za-z_$][\w$]*)\s+from\s+(['"])([^'"]*)\2/g)) {
    if (match[3] === specifier) return match[1];
  }
  return null;
}

/** text[open]('(' · '{')의 짝 닫는 글자 자리 — 없으면 -1 */
function matchingClose(text: string, open: number): number {
  const opener = text[open];
  const closer = opener === '(' ? ')' : '}';
  let depth = 0;
  for (let i = open; i < text.length; i += 1) {
    if (text[i] === opener) depth += 1;
    else if (text[i] === closer) {
      depth -= 1;
      if (depth === 0) return i;
    }
  }
  return -1;
}

/** `function <이름>(`이 정확히 한 번일 때 그 본문(여는 중괄호 뒤 ~ 짝 닫는 중괄호 앞) — 아니면 null(닫힌 쪽) */
function functionBody(source: string, name: string): string | null {
  const head = `function ${name}(`;
  const at = source.indexOf(head);
  if (at === -1 || source.indexOf(head, at + 1) !== -1) return null;
  const paramsClose = matchingClose(source, at + head.length - 1);
  if (paramsClose === -1) return null;
  const bodyOpen = source.indexOf('{', paramsClose);
  if (bodyOpen === -1) return null;
  const bodyClose = matchingClose(source, bodyOpen);
  return bodyClose === -1 ? null : source.slice(bodyOpen + 1, bodyClose);
}

/** 앞 공백 · 줄 주석 · 블록 주석을 걷는다 */
function stripLeadingTrivia(text: string): string {
  let rest = text;
  for (;;) {
    const trimmed = rest.trimStart();
    if (trimmed.startsWith('//')) {
      const lineEnd = trimmed.indexOf(LF);
      rest = lineEnd === -1 ? '' : trimmed.slice(lineEnd + 1);
    } else if (trimmed.startsWith('/*')) {
      const end = trimmed.indexOf('*/');
      rest = end === -1 ? '' : trimmed.slice(end + 2);
    } else {
      return trimmed;
    }
  }
}

/** 최상위 쉼표로 인자를 나눈다(괄호 깊이를 센다) */
function splitArgs(args: string): string[] {
  const parts: string[] = [];
  let depth = 0;
  let start = 0;
  for (let i = 0; i < args.length; i += 1) {
    const ch = args[i];
    if (ch === '(' || ch === '[' || ch === '{') depth += 1;
    else if (ch === ')' || ch === ']' || ch === '}') depth -= 1;
    else if (ch === ',' && depth === 0) {
      parts.push(args.slice(start, i));
      start = i + 1;
    }
  }
  parts.push(args.slice(start));
  return parts.map((part) => part.trim());
}

/** 본문 첫 문장이 가드 호출일 때 그 인자(아니면 null) */
function guardArgs(body: string): string[] | null {
  const first = stripLeadingTrivia(body);
  if (!first.startsWith(GUARD_CALL)) return null;
  const close = matchingClose(first, GUARD_CALL.length - 1);
  return close === -1 ? null : splitArgs(first.slice(GUARD_CALL.length, close));
}

// ---------- 판정 도우미 대조(부재 단언의 양성 짝 — D15) ----------

/** nt-3 판독식: 첫 호출 · 표식 import 이름 · 인자 · 두 번 정의 · 호출 밖 process.env.NODE_ENV를 가른다 */
function checkStaticProbe(id: string): void {
  const label = `${id} 판독식 대조`;
  const good = [
    "import meta from '../generated/content/_content-gen.json';",
    'export function getStudyNotes(lang: Lang): readonly X[] {',
    '  // 주석',
    '  assertArtifactMode(meta, process.env.NODE_ENV);',
    '  return S[lang];',
    '}',
  ].join(LF);
  const body = functionBody(good, 'getStudyNotes');
  check(body !== null && isDeepStrictEqual(guardArgs(body), ['meta', NODE_ENV_EXPR]), `${label}: 첫 호출(앞 주석 건너뜀) · 인자 둘`);
  check(defaultImportName(good, MARKER_SPECIFIER) === 'meta', `${label}: 표식 기본 import 이름`);
  const late = good.replace('  // 주석', '  touch();');
  check(guardArgs(functionBody(late, 'getStudyNotes') ?? '') === null, `${label}: 앞선 다른 호출을 잡는다`);
  check(functionBody(`${good}${LF}${good}`, 'getStudyNotes') === null, `${label}: 두 번 정의 → 본문 없음(닫힌 쪽)`);
  check(countOf(`${good}${LF}const e = process.env.NODE_ENV;`, NODE_ENV_EXPR) === 2, `${label}: 호출 밖의 process.env.NODE_ENV를 센다`);
  check(isDeepStrictEqual(splitArgs('a, f(b, c), [d, e]'), ['a', 'f(b, c)', '[d, e]']), `${label}: 최상위 쉼표로만 인자를 나눈다`);
}

// ---------- assertArtifactMode(D8 · 〔B-4〕) ----------

describe('src/content/artifact-mode.ts — 모드 가드(D8 · 〔B-4〕)', () => {
  it("nt-1 모드 가드 표 — (production 표식, 'production') 통과 · (development 표식, 'production') 던짐 · (undefined · {} · owner 'x' · 키 셋, 'production') 던짐 · (development 표식, 'development' · 'test' · undefined) 통과(+ 닫힌 쪽 사례)", async () => {
    const { assertArtifactMode } = await loadArtifactMode('nt-1');
    check(MODE_CASES.some(({ expect: want }) => want === 'pass') && MODE_CASES.some(({ expect: want }) => want === 'throw'), 'nt-1 표에 통과 · 던짐 사례가 함께 있다(공허 방지)');
    const wrong = MODE_CASES.filter(({ meta, nodeEnv, expect: want }) => outcomeOf(assertArtifactMode, meta, nodeEnv) !== want).map(({ name }) => name);
    check(wrong.length === 0, `nt-1 모드 가드 표 — 어긋난 사례: ${wrong.join(' · ')}`);
  });

  it('nt-2 값 0 — 던진 Error의 message가 입력 값을 싣지 않는다(바늘을 owner · mode · 셋째 키에 넣어도 message에 바늘 0 · cause 0 · 문구는 입력과 무관하게 하나)', async () => {
    const { assertArtifactMode } = await loadArtifactMode('nt-2');
    const needle = `jt-needle-${randomUUID()}`;
    const planted = new Error(`x ${needle} y`);
    check(carriesNeedle(planted, needle), 'nt-2 판정식 대조: message의 바늘을 잡는다(양성 짝)');
    check(carriesNeedle(new Error('x', { cause: needle }), needle), 'nt-2 판정식 대조: cause를 잡는다(양성 짝)');
    const cases: ReadonlyArray<{ name: string; meta: unknown }> = [
      { name: 'owner 바늘', meta: { owner: needle, mode: 'production' } },
      { name: 'mode 바늘', meta: { owner: 'content-gen', mode: needle } },
      { name: 'owner · mode 바늘', meta: { owner: needle, mode: needle } },
      { name: '셋째 키 이름 · 값 바늘', meta: { owner: 'content-gen', mode: 'production', [needle]: needle } },
      { name: '바늘 문자열 자체', meta: needle },
    ];
    const messages = new Set<string>();
    for (const { name, meta } of cases) {
      const error = errorOf(assertArtifactMode, meta, 'production');
      check(error !== null, `nt-2 ${name}: Error를 던진다`);
      if (error === null) continue;
      check(!carriesNeedle(error, needle), `nt-2 ${name}: message · cause에 입력 값 0`);
      messages.add(error.message);
    }
    check(messages.size === 1, 'nt-2 문구는 입력과 무관하게 하나(고정 문구)');
  });
});

// ---------- notes.ts 연결(정적 — D8) ----------

describe('src/content/notes.ts — 모드 가드 연결(정적 · D8)', () => {
  it('nt-3 연결(정적) — notes.ts 원문이 ../generated/content/_content-gen.json(+ study 세 파일 · ./artifact-mode)을 import하고, getStudyNotes 본문의 첫 호출이 assertArtifactMode(<표식 import>, process.env.NODE_ENV)이며, process.env.NODE_ENV는 그 호출 인자로만 나온다(원문 전체 한 번)', () => {
    checkStaticProbe('nt-3');
    const source = readWeb(NOTES_FILE, 'nt-3');
    const specifiers = moduleSpecifiers(source);
    check(specifiers.includes(MARKER_SPECIFIER), 'nt-3 표식 ../generated/content/_content-gen.json import');
    const missingStudy = STUDY_SPECIFIERS.filter((specifier) => !specifiers.includes(specifier));
    check(missingStudy.length === 0, `nt-3 study 세 파일 정적 import — 빠짐: ${missingStudy.join(' · ')}`);
    check(ARTIFACT_MODE_SPECIFIERS.some((specifier) => specifiers.includes(specifier)), 'nt-3 ./artifact-mode import(가드 함수의 원천)');
    const markerName = defaultImportName(source, MARKER_SPECIFIER);
    check(markerName !== null, 'nt-3 표식 기본 import 이름');
    const body = functionBody(source, 'getStudyNotes');
    check(body !== null, 'nt-3 function getStudyNotes( 정확히 한 번 · 본문');
    const args = guardArgs(body ?? '');
    check(args !== null, 'nt-3 getStudyNotes 본문의 첫 호출 = assertArtifactMode(');
    check(isDeepStrictEqual(args, [markerName, NODE_ENV_EXPR]), 'nt-3 assertArtifactMode(<표식 import 이름>, process.env.NODE_ENV)');
    check(countOf(source, NODE_ENV_EXPR) === 1, 'nt-3 process.env.NODE_ENV는 원문 전체에 한 번(그 호출 인자로만)');
  });
});
