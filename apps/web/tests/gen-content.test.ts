// apps/web/tests/gen-content.test.ts — T091 조각 ⑤(시험 먼저 · vitest). 짝 구현 = apps/web/scripts/gen-content.mts(콘텐츠 생성 단계 —
//   `node scripts/gen-content.mts --mode production|development [--out <dir>]` · Node 타입 스트리핑 실행).
//
// 정본: specs/003-platform-foundation/design/t091-design.md — D8(생성 스크립트 계약: 인자 · 호출 · 출력 자리 · 소유 판정 · 표식 · 원자성 ·
//   성공 · 검증 오류 · 그 밖 예외 · 결정성 · 끝내기) · C-5 · C-20 · D14 ⑤ gc-1–gc-12 · D15(부재 단언의 양성 짝).
// 빨강(구현 전): 스크립트 부재 → 자식 exit 1 ≠ 기대(갈래 단언 실패) · gc-10 존재 단언 실패. gc-12(시험 도우미의 단위 사례)는 도우미와 함께
//   쓰여 처음부터 초록일 수 있다 — 빨강은 ⑦ wm-60(거부 목록 꼴)이 한 번 본다(D15).
// 자식(D14 공통 · C-20): spawnSync(process.execPath, [스크립트, …]) · timeout 60 s · stdin ignore · env = 허용 목록 도우미 childEnv(gc-12).
//   동기 호출이라 vitest 사례 timeout이 끼어들지 못한다 — 사례 timeout = 60 s × 그 사례의 자식 실행 수 + 15 s(caseTimeout).
// 시험은 --out <mkdtemp>에만 쓴다(src/generated/content/ 0 — 그 자리는 build · dev · typecheck 사슬이 쓴다).
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 id · 파일 · 규칙만이다(바늘 · 경로 · 자식 출력 0).
// 제어 문자 · BOM은 String.fromCharCode로 만든다(편집 도구 · 셸이 날글자나 이스케이프를 바꾸지 않게).

import { spawnSync } from 'node:child_process';
import { randomUUID } from 'node:crypto';
import { existsSync, lstatSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

import { afterEach, describe, expect, it } from 'vitest';

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL('..', import.meta.url));

/** gc-2 독립 계산 root — 시험 파일 위치에서 계산한 <repo>/content(로더 기본 root와 같은 자리 · 부모 셸의 JT_CONTENT_ROOT 무관 — 〔VB-3〕) */
const REPO_CONTENT = fileURLToPath(new URL('../../../content/', import.meta.url));

const SCRIPT_REL = 'scripts/gen-content.mts';
const SCRIPT = join(WEB, SCRIPT_REL);

/** 자식 timeout(D14 :732 — T090 선례 mdx.test.ts:128) · 사례 timeout = 60 s × 자식 실행 수 + 15 s */
const CHILD_TIMEOUT_MS = 60_000;
const caseTimeout = (children: number): number => CHILD_TIMEOUT_MS * children + 15_000;

/** 시험 소스에 날글자 · 이스케이프로 쓰지 않는 글자(머리 주석) */
const LF = String.fromCharCode(0x0a);
const CR = String.fromCharCode(0x0d);
const BOM = String.fromCharCode(0xfeff);
const FENCE = '`'.repeat(3);

const PROG = 'content-gen';
/** 인자 오류 · 소유 거부의 stderr(D8 — 정확히 한 줄) */
const USAGE = `${PROG}: error usage${LF}`;
const MARKER_NAME = '_content-gen.json';
/** 산출 9(D8 「파일」 — <컬렉션>.<lang>.json · 시험 자기 상수 — gc-2가 COLLECTIONS × LANGS와 대조한다) */
const OUTPUT_NAMES = ['study', 'blog', 'projects'].flatMap((collection) => ['ko', 'en', 'ja'].map((lang) => `${collection}.${lang}.json`));
const ALL_NAMES = [...OUTPUT_NAMES, MARKER_NAME].sort();
/** 항목 꼴(D8) — 키 순서까지 */
const ITEM_KEYS = ['collection', 'slug', 'lang', 'translations', 'readingTime', 'data'];
/** 실제 노트(정확 수 고정 0 — 노트 공개만으로 깨지지 않게 · gc-2 · gc-8) */
const REAL_SLUGS = ['001-claude-setup', '002-smoke'];

/** 자식 env 허용 목록(C-20 · 〔B-15〕 — 부모에 있는 것만 싣는다) + 사례 키 JT_CONTENT_ROOT · NODE_ENV */
const ALLOWED_ENV = ['PATH', 'SystemRoot', 'TEMP', 'TMP', 'TMPDIR', 'HOME', 'USERPROFILE', 'LOCALAPPDATA'] as const;
const CASE_KEYS = ['JT_CONTENT_ROOT', 'NODE_ENV'] as const;
type CaseEnv = { readonly JT_CONTENT_ROOT?: string; readonly NODE_ENV?: string };

/** 생성기가 남길 수 있는 임시 디렉터리 이름 꼴 `.<T 이름>.tmp-<pid>`(gc-9 — 「.*.tmp-*」) */
const TEMP_RESIDUE = /^\..*\.tmp-/;

/** gc-10 재귀 삭제 판독식(단어 경계 — platform( · transform( · rmdirSync(에 걸리지 않는다 · 〔VB-9〕) · rmdir 인자 둘 이상(〔VB2-2〕) */
const RECURSIVE_DELETE = [/\brm(Sync)?\s*\(/, /promises\.rm\b/];
const RMDIR_WITH_ARGS = /\brmdir(Sync)?\s*\([^)]*,/;

type Content = typeof import('@jt/content');
type Item = Awaited<ReturnType<Content['getCollection']>>[number];

// ---------- 도우미 ----------

const temps: string[] = [];

afterEach(() => {
  for (const dir of temps.splice(0)) rmSync(dir, { recursive: true, force: true });
});

function check(cond: boolean, label: string): void {
  expect(cond, label).toBe(true);
}

/** afterEach가 지우는 빈 임시 디렉터리 */
function tempDir(): string {
  const dir = mkdtempSync(join(tmpdir(), 'jt-gen-'));
  temps.push(dir);
  return dir;
}

/**
 * 자식 env(허용 목록 — C-20 · 〔B-15〕 · 〔VB-7〕): 부모에 있는 허용 이름 + 사례가 명시한 JT_CONTENT_ROOT · NODE_ENV만.
 * 순수 함수 — 부모 env는 인자다(기본 process.env). 부모의 JT_CONTENT_ROOT · NODE_OPTIONS · NODE_PATH · FORCE_COLOR · NO_COLOR는 싣지 않는다.
 */
function childEnv(caseEnv: CaseEnv = {}, parent: Readonly<Record<string, string | undefined>> = process.env): Record<string, string> {
  const env: Record<string, string> = {};
  for (const name of ALLOWED_ENV) {
    const value = parent[name];
    if (value !== undefined) env[name] = value;
  }
  for (const name of CASE_KEYS) {
    const value = caseEnv[name];
    if (value !== undefined) env[name] = value;
  }
  return env;
}

type Run = {
  readonly status: number | null;
  readonly finished: boolean;
  readonly stdout: string;
  readonly stderr: string;
};

/** 생성기 자식 하나(process.execPath · stdin ignore · timeout 60 s) — cwd 기본 apps/web · env 기본 허용 목록 */
function runGen(args: readonly string[], options: { readonly cwd?: string; readonly env?: Record<string, string> } = {}): Run {
  const result = spawnSync(process.execPath, [SCRIPT, ...args], {
    cwd: options.cwd ?? WEB,
    // 형 단언: next 형 확장이 ProcessEnv에 NODE_ENV를 필수로 둔다 — 허용 목록 env에는 사례가 줄 때만 있다
    env: (options.env ?? childEnv()) as NodeJS.ProcessEnv,
    encoding: 'utf8',
    timeout: CHILD_TIMEOUT_MS,
    stdio: ['ignore', 'pipe', 'pipe'],
    windowsHide: true,
  });
  return {
    status: result.status,
    finished: result.error === undefined && result.signal === null,
    stdout: result.stdout ?? '',
    stderr: result.stderr ?? '',
  };
}

/** 자식이 시간 초과 · 신호 없이 끝났고 exit가 want다 */
function checkExit(run: Run, want: number, id: string): void {
  check(run.finished, `${id} 자식이 시간 초과 · 신호 없이 끝났다(60 s)`);
  check(run.status === want, `${id} exit ${want}`);
}

/** 인자 오류 · 소유 거부 갈래(D8)에서 어긋난 규칙 이름 */
function usageProblems(run: Run): string[] {
  const problems: string[] = [];
  if (!run.finished) problems.push('시간 초과 · 신호');
  if (run.status !== 2) problems.push('exit 2');
  if (run.stdout !== '') problems.push('stdout 0');
  if (run.stderr !== USAGE) problems.push('stderr = content-gen: error usage 한 줄');
  return problems;
}

/** D8 쓰기 꼴 — JSON.stringify(v, null, 2) + LF */
const serialize = (value: unknown): string => `${JSON.stringify(value, null, 2)}${LF}`;

const isRecord = (value: unknown): value is Record<string, unknown> => typeof value === 'object' && value !== null && !Array.isArray(value);

/** 정렬한 디렉터리 항목 이름 */
const listing = (dir: string): string[] => readdirSync(dir).sort();

/** 디렉터리 항목(이름 · 일반 파일 바이트) — 소유 거부 뒤 「그대로」 대조 */
function snapshot(dir: string): Array<readonly [string, string]> {
  return listing(dir).map((name) => {
    const stat = lstatSync(join(dir, name));
    return [name, stat.isFile() ? readFileSync(join(dir, name)).toString('base64') : 'not-a-file'] as const;
  });
}

/** 경로의 상태(디렉터리 = 항목 스냅숏 · 파일 = 바이트 · 그 밖) */
function pathState(path: string): unknown {
  const stat = lstatSync(path);
  if (stat.isSymbolicLink()) return 'link';
  if (stat.isDirectory()) return snapshot(path);
  if (stat.isFile()) return readFileSync(path).toString('base64');
  return 'other';
}

/** 부모에 남은 임시 디렉터리 이름(gc-9) */
const residue = (parent: string): string[] => readdirSync(parent).filter((name) => TEMP_RESIDUE.test(name)).sort();

/** 산출 파일의 JSON 값(없거나 깨지면 undefined — 단언이 이름으로 실패한다) */
function readJson(file: string): unknown {
  if (!existsSync(file)) return undefined;
  try {
    return JSON.parse(readFileSync(file, 'utf8')) as unknown;
  } catch {
    return undefined;
  }
}

/** 산출 디렉터리의 항목 목록(배열이 아니면 빈 목록) */
function itemsOf(dir: string, name: string): Array<Record<string, unknown>> {
  const value = readJson(join(dir, name));
  return Array.isArray(value) ? value.filter(isRecord) : [];
}

/** study 세 파일의 slug 합집합 */
function studySlugs(dir: string): Set<string> {
  const slugs = new Set<string>();
  for (const lang of ['ko', 'en', 'ja']) {
    for (const item of itemsOf(dir, `study.${lang}.json`)) {
      if (typeof item.slug === 'string') slugs.add(item.slug);
    }
  }
  return slugs;
}

/** 표식의 파싱 값이 정확히 { owner: content-gen, mode }(키 둘)인가 */
function markerIs(dir: string, mode: string): boolean {
  const value = readJson(join(dir, MARKER_NAME));
  return isRecord(value) && isDeepStrictEqual(Object.keys(value).sort(), ['mode', 'owner']) && value.owner === PROG && value.mode === mode;
}

/** 독립 계산의 기대 항목(D8 항목 꼴 — html · headings · data.sources 0) */
function stripped(item: Item): unknown {
  const { sources: _sources, ...data } = item.data;
  return { collection: item.collection, slug: item.slug, lang: item.lang, translations: item.translations, readingTime: item.readingTime, data };
}

/** JSON 왕복(산출은 JSON이다 — undefined 값 키는 사라진다) */
const jsonCopy = (value: unknown): unknown => JSON.parse(JSON.stringify(value)) as unknown;

/** 같은 시험 프로세스에서 독립 계산한 검증 오류 message(root 명시 · study — ContentValidationError가 아니면 null) */
async function validationMessage(root: string): Promise<string | null> {
  const content = await import('@jt/content');
  try {
    await content.getCollection('study', { root, includeDrafts: false });
  } catch (error) {
    if (error instanceof content.ContentValidationError) return error.message;
  }
  return null;
}

type NoteOptions = { readonly title?: string; readonly draft?: boolean; readonly pubDate?: string | null; readonly body?: readonly string[] };

/** 픽스처 노트(content.md 프런트매터 계약 · pubDate: null = 키 없음) */
function noteText(slug: string, options: NoteOptions = {}): string {
  const lines = ['---', `title: "${options.title ?? '픽스처 노트'}"`, 'description: "생성 단계 시험 픽스처."'];
  if (options.pubDate !== null) lines.push(`pubDate: ${options.pubDate ?? '2026-02-03'}`);
  lines.push('tags: []', `draft: ${String(options.draft ?? false)}`, `change: "${slug}"`, 'sources: []', '---', '', ...(options.body ?? ['본문.']), '');
  return lines.join(LF);
}

/** mkdtemp root에 rel → 원문을 쓴다 */
function fixtureRoot(files: Readonly<Record<string, string>>): string {
  const root = tempDir();
  for (const [rel, text] of Object.entries(files)) {
    const abs = join(root, rel);
    mkdirSync(dirname(abs), { recursive: true });
    writeFileSync(abs, text);
  }
  return root;
}

/** apps/web 기준 rel의 원문 — 없으면 존재 단언으로 실패한다(빨강의 이유) */
function readWeb(rel: string, id: string): string {
  const abs = join(WEB, rel);
  check(existsSync(abs), `${id} apps/web/${rel} 존재`);
  return readFileSync(abs, 'utf8');
}

/** 원문에서 needle이 나오는 횟수(겹치지 않게) */
function countOf(source: string, needle: string): number {
  let count = 0;
  for (let at = source.indexOf(needle); at !== -1; at = source.indexOf(needle, at + needle.length)) count += 1;
  return count;
}

/** `<head>…)` 호출마다 괄호 짝 안의 인자 원문(head는 여는 괄호로 끝난다) */
function callArgs(source: string, head: string): string[] {
  const calls: string[] = [];
  for (let at = source.indexOf(head); at !== -1; at = source.indexOf(head, at + head.length)) {
    const open = at + head.length - 1;
    let depth = 0;
    for (let i = open; i < source.length; i += 1) {
      if (source[i] === '(') depth += 1;
      else if (source[i] === ')') {
        depth -= 1;
        if (depth === 0) {
          calls.push(source.slice(open + 1, i));
          break;
        }
      }
    }
  }
  return calls;
}

/** 원문의 모듈 지정자 — 정적 import · export … from · 부수 효과 import · 동적 import() */
function moduleSpecifiers(source: string): string[] {
  return [...source.matchAll(/\b(?:from|import)\s*\(?\s*(['"])([^'"]*)\1/g)].map((match) => match[2]);
}

// ---------- 판정 도우미 대조(부재 단언의 양성 짝 — D15) ----------

/** gc-10 판독식 대조: 심은 꼴을 잡고 비슷한 이름은 잡지 않는다 */
function checkStaticProbes(id: string): void {
  const label = `${id} 판독식 대조`;
  const hits = ['rmSync(dir)', 'fs.rm (dir, cb)', 'await promises.rm(dir)', 'rm(dir)'];
  check(hits.every((text) => RECURSIVE_DELETE.some((re) => re.test(text))), `${label}: 재귀 삭제 꼴을 잡는다`);
  const misses = ['platform()', 'transform(x)', 'rmdirSync(dir)', 'promises.rmdir(dir)', 'unlinkSync(file)'];
  check(misses.every((text) => !RECURSIVE_DELETE.some((re) => re.test(text))), `${label}: platform( · transform( · rmdirSync( · promises.rmdir · unlinkSync(는 걸리지 않는다`);
  check(RMDIR_WITH_ARGS.test('rmdirSync(dir, { recursive: true })') && RMDIR_WITH_ARGS.test('rmdir(dir, cb)'), `${label}: rmdir 인자 둘을 잡는다`);
  check(!RMDIR_WITH_ARGS.test('rmdirSync(dir)'), `${label}: rmdir 인자 하나는 잡지 않는다`);
  check(isDeepStrictEqual(callArgs('f(a, g(b)); f(c)', 'f('), ['a, g(b)', 'c']), `${label}: 호출 인자를 괄호 짝으로 자른다`);
  check(isDeepStrictEqual(moduleSpecifiers("import a from 'node:fs';\nconst m = await import('@jt/content');"), ['node:fs', '@jt/content']), `${label}: 정적 · 동적 지정자`);
  check(countOf('a.json _a.json', 'a.json') === 2, `${label}: 횟수 셈`);
}

/** gc-9 판정식 대조: 심은 .out.tmp-<n>을 잡고 out · out.tmp는 잡지 않는다 */
function checkResidueProbe(id: string): void {
  const parent = tempDir();
  mkdirSync(join(parent, '.out.tmp-999'));
  mkdirSync(join(parent, 'out'));
  mkdirSync(join(parent, 'out.tmp'));
  check(isDeepStrictEqual(residue(parent), ['.out.tmp-999']), `${id} 판정식 대조: .out.tmp-999만 잡는다`);
}

// =====================================================================================================

describe('scripts/gen-content.mts — 인자 · 성공 갈래(D8)', () => {
  it(
    'gc-1 인자 — 인자 없음 · --mode staging · --mode 두 번 · --bogus · --out 두 번 · --out 마지막(값 없음) · --out \'\' · --mode production --out --bogus → 각각 exit 2 · stdout 0 · stderr 정확 한 줄 content-gen: error usage · --out 디렉터리 생성 0 · 자식 cwd에 --bogus 항목 0(+ --mode production --bogus · --mode 값 없음 · --mode= 꼴 · 위치 인자)',
    () => {
      const cwd = tempDir();
      const outs = tempDir();
      const outA = join(outs, 'a');
      const outB = join(outs, 'b');
      const cases: ReadonlyArray<{ readonly name: string; readonly args: readonly string[] }> = [
        { name: '인자 없음(설계)', args: [] },
        { name: '--mode staging(설계)', args: ['--mode', 'staging'] },
        { name: '--mode 두 번(설계)', args: ['--mode', 'production', '--mode', 'development'] },
        { name: '--bogus(설계)', args: ['--bogus'] },
        { name: '--out 두 번(설계)', args: ['--mode', 'production', '--out', outA, '--out', outB] },
        { name: '--out 마지막 · 값 없음(설계)', args: ['--mode', 'production', '--out'] },
        { name: "--out ''(설계)", args: ['--mode', 'production', '--out', ''] },
        { name: '--mode production --out --bogus(설계 — 값이 --로 시작)', args: ['--mode', 'production', '--out', '--bogus'] },
        { name: '--mode production --bogus(모르는 인자 — mode는 바름)', args: ['--mode', 'production', '--bogus'] },
        { name: '--mode 값 없음', args: ['--mode'] },
        { name: '--mode=production(= 꼴은 모르는 인자)', args: ['--mode=production'] },
        { name: '위치 인자', args: ['--mode', 'production', 'stray'] },
      ];
      const wrong: string[] = [];
      for (const { name, args } of cases) {
        const problems = usageProblems(runGen(args, { cwd }));
        if (problems.length > 0) wrong.push(`${name}: ${problems.join(' · ')}`);
      }
      check(wrong.length === 0, `gc-1 인자 오류 — 어긋난 사례: ${wrong.join(' / ')}`);
      check(!existsSync(outA) && !existsSync(outB), 'gc-1 --out 디렉터리 생성 0(--out 두 번)');
      check(!existsSync(join(cwd, '--bogus')), 'gc-1 자식 cwd에 --bogus 항목 0');
      check(listing(cwd).length === 0, 'gc-1 자식 cwd에 항목 0(쓰기 0)');
    },
    caseTimeout(12),
  );

  it(
    'gc-2 production · 실제 노트 — 허용 목록 env(JT_CONTENT_ROOT 없음) · --out <tmp>/out → exit 0 · stderr 0 · stdout 한 줄 items = 독립 계산 항목 합(root 명시 = <repo>/content) · 파일 이름 10 정확 · 표식 {owner, mode: production} · 바이트 = JSON.stringify(v, null, 2) + LF · 9 파일 항목 = 독립 계산 − html · headings · data.sources(깊은 같음 · 항목 키 정확) · study slug ⊇ {001-claude-setup, 002-smoke}',
    async () => {
      const out = join(tempDir(), 'out');
      const run = runGen(['--mode', 'production', '--out', out]);
      checkExit(run, 0, 'gc-2');
      check(run.stderr === '', 'gc-2 stderr 0');
      const content = await import('@jt/content');
      check(
        isDeepStrictEqual([...content.COLLECTIONS], ['study', 'blog', 'projects']) && isDeepStrictEqual([...content.LANGS], ['ko', 'en', 'ja']),
        'gc-2 COLLECTIONS × LANGS = 산출 이름의 3 × 3',
      );
      let total = 0;
      const wrong: string[] = [];
      for (const collection of content.COLLECTIONS) {
        for (const lang of content.LANGS) {
          const name = `${collection}.${lang}.json`;
          const items = await content.getCollection(collection, { lang, includeDrafts: false, root: REPO_CONTENT });
          total += items.length;
          const expected = jsonCopy(items.map(stripped));
          const file = join(out, name);
          if (!existsSync(file)) {
            wrong.push(`${name} 없음`);
            continue;
          }
          const text = readFileSync(file, 'utf8');
          const parsed = readJson(file);
          if (!isDeepStrictEqual(parsed, expected)) wrong.push(`${name} 항목 ≠ 독립 계산 − html · headings · data.sources`);
          if (text !== serialize(expected)) wrong.push(`${name} 바이트 ≠ JSON.stringify(v, null, 2) + LF`);
          const parsedItems = Array.isArray(parsed) ? parsed : [];
          if (!parsedItems.every((item) => isRecord(item) && isDeepStrictEqual(Object.keys(item), ITEM_KEYS))) wrong.push(`${name} 항목 키 ≠ D8 꼴`);
          if (!parsedItems.every((item) => isRecord(item) && isRecord(item.data) && !Object.hasOwn(item.data, 'sources'))) wrong.push(`${name} data.sources 있음`);
        }
      }
      check(wrong.length === 0, `gc-2 산출 9 — 어긋남: ${wrong.join(' · ')}`);
      check(total > 0, 'gc-2 독립 계산 항목 합 > 0(공허 방지)');
      check(run.stdout === `${PROG} mode=production files=9 items=${total}${LF}`, 'gc-2 stdout 정확히 한 줄 content-gen mode=production files=9 items=<독립 계산 항목 합>');
      check(isDeepStrictEqual(listing(out), ALL_NAMES), 'gc-2 파일 이름 10 정확(산출 9 + 표식)');
      check(markerIs(out, 'production'), 'gc-2 표식 파싱 값 = {owner: content-gen, mode: production}(키 둘)');
      check(readFileSync(join(out, MARKER_NAME), 'utf8') === serialize({ owner: PROG, mode: 'production' }), 'gc-2 표식 바이트 = JSON.stringify(v, null, 2) + LF');
      const slugs = studySlugs(out);
      check(REAL_SLUGS.every((slug) => slugs.has(slug)), 'gc-2 study slug 집합 ⊇ {001-claude-setup, 002-smoke}');
    },
    caseTimeout(1),
  );

  it(
    'gc-3 draft · 명시 플래그 · 표식 모드 — draft 픽스처(공개 1 · draft 1) · 자식 NODE_ENV=development → production 산출 = 공개 1편 · draft: true 0 · 표식 production(NODE_ENV 무시 — N-1) / development → 2편 · 표식 development',
    () => {
      const root = fixtureRoot({
        'study/001-public.mdx': noteText('001-public', { draft: false, pubDate: '2026-02-03' }),
        'study/002-draft.mdx': noteText('002-draft', { draft: true, pubDate: '2026-02-04' }),
      });
      const env = childEnv({ JT_CONTENT_ROOT: root, NODE_ENV: 'development' });
      const prodOut = join(tempDir(), 'out');
      const prod = runGen(['--mode', 'production', '--out', prodOut], { env });
      checkExit(prod, 0, 'gc-3 production');
      check(prod.stdout === `${PROG} mode=production files=9 items=3${LF}`, 'gc-3 production stdout(공개 1편 × lang 3)');
      check(isDeepStrictEqual([...studySlugs(prodOut)], ['001-public']), 'gc-3 production 산출 = 공개 1편');
      const drafted = OUTPUT_NAMES.filter((name) => itemsOf(prodOut, name).some((item) => isRecord(item.data) && item.data.draft === true));
      check(drafted.length === 0, 'gc-3 production 산출에 draft: true 0');
      check(markerIs(prodOut, 'production'), 'gc-3 production 표식 mode = production(NODE_ENV 무시)');
      const devOut = join(tempDir(), 'out');
      const dev = runGen(['--mode', 'development', '--out', devOut], { env });
      checkExit(dev, 0, 'gc-3 development');
      check(dev.stdout === `${PROG} mode=development files=9 items=6${LF}`, 'gc-3 development stdout(2편 × lang 3)');
      check(isDeepStrictEqual([...studySlugs(devOut)].sort(), ['001-public', '002-draft']), 'gc-3 development 산출 = 2편');
      check(markerIs(devOut, 'development'), 'gc-3 development 표식 mode = development');
    },
    caseTimeout(2),
  );

  it(
    'gc-4 결정성 · 멱등 — 같은 입력 두 번(두 번째는 표식으로 소유 확인) → 10 파일 바이트 같음 · LF · 끝 줄바꿈 하나 · 두 번째 뒤 디렉터리 내용 = 첫 실행과 같음 · 두 번째 실행(지우기 경로) stderr 0',
    () => {
      const out = join(tempDir(), 'out');
      const first = runGen(['--mode', 'production', '--out', out]);
      checkExit(first, 0, 'gc-4 첫 실행');
      check(first.stderr === '', 'gc-4 첫 실행 stderr 0');
      const before = snapshot(out);
      const second = runGen(['--mode', 'production', '--out', out]);
      checkExit(second, 0, 'gc-4 두 번째 실행(표식으로 소유 확인)');
      check(second.stderr === '', 'gc-4 두 번째 실행(지우기 경로) stderr 0');
      check(second.stdout === first.stdout, 'gc-4 stdout 같음');
      check(isDeepStrictEqual(snapshot(out), before), 'gc-4 두 번째 뒤 디렉터리 내용 = 첫 실행(이름 · 바이트)');
      check(isDeepStrictEqual(listing(out), ALL_NAMES), 'gc-4 파일 이름 10 정확');
      const badEnding = ALL_NAMES.filter((name) => {
        const text = readFileSync(join(out, name), 'utf8');
        return text.includes(CR) || !text.endsWith(LF) || text.endsWith(`${LF}${LF}`);
      });
      check(badEnding.length === 0, `gc-4 LF · 끝 줄바꿈 하나 — 어긋난 파일: ${badEnding.join(' · ')}`);
    },
    caseTimeout(2),
  );
});

describe('scripts/gen-content.mts — 오류 갈래(D8)', () => {
  it(
    'gc-5 검증 오류 — pubDate 누락 픽스처(title에 바늘) + 미리 둔 --out(산출 이름의 낡은 study.ko.json — 바늘 바이트) → exit 1 · stderr = issue 줄(독립 계산 message) · 바늘 0 · --out 없음 · stdout 0',
    async () => {
      const needle = `jtneedle${randomUUID().replaceAll('-', '')}`;
      const root = fixtureRoot({ 'study/001-missing-pubdate.mdx': noteText('001-missing-pubdate', { title: `제목 ${needle}`, pubDate: null }) });
      const parent = tempDir();
      const out = join(parent, 'out');
      mkdirSync(out);
      writeFileSync(join(out, 'study.ko.json'), needle);
      const run = runGen(['--mode', 'production', '--out', out], { env: childEnv({ JT_CONTENT_ROOT: root }) });
      checkExit(run, 1, 'gc-5');
      check(run.stdout === '', 'gc-5 stdout 0');
      const message = await validationMessage(root);
      check(message !== null && message !== '', 'gc-5 독립 계산이 ContentValidationError를 낸다(양성 짝 — stderr가 실제로 찍히는 경로)');
      check(run.stderr === `${message ?? ''}${LF}`, 'gc-5 stderr = issue 줄(ContentValidationError.message + LF)');
      check(!run.stderr.includes(needle), 'gc-5 stderr에 바늘 0');
      check(!existsSync(out), 'gc-5 --out 없음(소유 확인된 낡은 산출을 지웠다)');
      check(residue(parent).length === 0, 'gc-5 부모에 임시 0');
    },
    caseTimeout(1),
  );

  it(
    "gc-6 그 밖 오류 — --out <tmp>/<파일>/sub → exit 1 · stderr 정확히 content-gen: error Error(code 덧붙임 0 — 두 OS 같은 줄) · 절대 경로 · 임시 디렉터리 이름 0 / JT_CONTENT_ROOT='' → 정확히 content-gen: error TypeError",
    () => {
      const parent = tempDir();
      const file = join(parent, 'plain-file');
      writeFileSync(file, 'x');
      const underFile = runGen(['--mode', 'production', '--out', join(file, 'sub')]);
      checkExit(underFile, 1, 'gc-6 파일 아래 경로');
      check(underFile.stdout === '', 'gc-6 파일 아래 경로 stdout 0');
      check(underFile.stderr === `${PROG}: error Error${LF}`, 'gc-6 파일 아래 경로 stderr 정확히 content-gen: error Error');
      check(!underFile.stderr.includes(parent) && !underFile.stderr.includes('.tmp-'), 'gc-6 stderr에 절대 경로 · 임시 디렉터리 이름 0');
      check(readFileSync(file, 'utf8') === 'x', 'gc-6 파일 바이트 그대로');
      const emptyParent = tempDir();
      const out = join(emptyParent, 'out');
      const emptyRoot = runGen(['--mode', 'production', '--out', out], { env: childEnv({ JT_CONTENT_ROOT: '' }) });
      checkExit(emptyRoot, 1, "gc-6 JT_CONTENT_ROOT=''");
      check(emptyRoot.stdout === '', "gc-6 JT_CONTENT_ROOT='' stdout 0");
      check(emptyRoot.stderr === `${PROG}: error TypeError${LF}`, "gc-6 JT_CONTENT_ROOT='' stderr 정확히 content-gen: error TypeError");
      check(!existsSync(out), "gc-6 JT_CONTENT_ROOT='' --out 생성 0");
    },
    caseTimeout(2),
  );

  it(
    'gc-7 K-11 · 허용 목록 — 코드 펜스 픽스처 · 부모 env에 NO_COLOR=1 · FORCE_COLOR=1을 둔 채 허용 목록 도우미로 띄움 → exit 0 · stderr 0 · 산출 html 0 / 대조: 두 env를 자식에 명시로 넘기면 stderr ≠ 0(경고 재현 — 공허 방지)',
    () => {
      const root = fixtureRoot({ 'study/001-fence.mdx': noteText('001-fence', { body: ['## 문제', '', `${FENCE}ts`, 'const a = 1;', FENCE] }) });
      const parentEnv = { ...childEnv(), NO_COLOR: '1', FORCE_COLOR: '1' };
      const out = join(tempDir(), 'out');
      const run = runGen(['--mode', 'production', '--out', out], { env: childEnv({ JT_CONTENT_ROOT: root }, parentEnv) });
      checkExit(run, 0, 'gc-7');
      check(run.stderr === '', 'gc-7 stderr 0(허용 목록이 색 env를 싣지 않는다)');
      check(isDeepStrictEqual([...studySlugs(out)], ['001-fence']), 'gc-7 펜스 노트가 산출에 있다(펜스를 실제로 처리했다)');
      const withHtml = OUTPUT_NAMES.filter((name) => {
        const text = existsSync(join(out, name)) ? readFileSync(join(out, name), 'utf8') : '';
        return itemsOf(out, name).some((item) => Object.hasOwn(item, 'html') || Object.hasOwn(item, 'headings')) || text.includes('<pre') || text.includes('shiki');
      });
      check(withHtml.length === 0, 'gc-7 산출 html 0(펜스가 있어도 목록에 html · headings 없음)');
      const controlOut = join(tempDir(), 'out');
      const control = runGen(['--mode', 'production', '--out', controlOut], {
        env: { ...childEnv({ JT_CONTENT_ROOT: root }), NO_COLOR: '1', FORCE_COLOR: '1' },
      });
      checkExit(control, 0, 'gc-7 대조');
      check(control.stderr !== '', 'gc-7 대조: 두 env를 명시로 넘기면 stderr ≠ 0(K-11 경고 재현 — 공허 방지)');
    },
    caseTimeout(2),
  );

  it(
    'gc-8 기본 root · cwd — 자식 cwd = <tmp> · JT_CONTENT_ROOT 없음 → study slug 집합 ⊇ {001-claude-setup, 002-smoke}(로더 기본 root는 cwd 무관)',
    () => {
      const cwd = tempDir();
      const out = join(tempDir(), 'out');
      const run = runGen(['--mode', 'production', '--out', out], { cwd });
      checkExit(run, 0, 'gc-8');
      check(run.stderr === '', 'gc-8 stderr 0');
      const slugs = studySlugs(out);
      check(REAL_SLUGS.every((slug) => slugs.has(slug)), 'gc-8 study slug 집합 ⊇ {001-claude-setup, 002-smoke}');
      check(listing(cwd).length === 0, 'gc-8 자식 cwd에 쓰기 0');
    },
    caseTimeout(1),
  );

  it(
    "gc-9 잔여 0 — gc-5(검증 오류) · gc-6(파일 아래 경로 · JT_CONTENT_ROOT='') · gc-11(남의 파일) 경로 뒤 --out의 부모에 .*.tmp-* 0(각 경로가 기대 갈래에 닿았는지 함께 본다)",
    async () => {
      checkResidueProbe('gc-9');
      const wrong: string[] = [];
      {
        const root = fixtureRoot({ 'study/001-missing-pubdate.mdx': noteText('001-missing-pubdate', { pubDate: null }) });
        const parent = tempDir();
        const out = join(parent, 'out');
        mkdirSync(out);
        writeFileSync(join(out, 'study.ko.json'), '[]');
        const run = runGen(['--mode', 'production', '--out', out], { env: childEnv({ JT_CONTENT_ROOT: root }) });
        const message = await validationMessage(root);
        if (!run.finished || run.status !== 1 || message === null || run.stderr !== `${message}${LF}`) wrong.push('gc-5 경로: 검증 오류 갈래');
        if (existsSync(out)) wrong.push('gc-5 경로: --out 지움');
        if (residue(parent).length !== 0) wrong.push('gc-5 경로: 부모에 임시');
      }
      {
        const parent = tempDir();
        const file = join(parent, 'plain-file');
        writeFileSync(file, 'x');
        const run = runGen(['--mode', 'production', '--out', join(file, 'sub')]);
        if (!run.finished || run.status !== 1 || run.stderr !== `${PROG}: error Error${LF}`) wrong.push('gc-6 파일 아래 경로: 그 밖 예외 갈래');
        if (residue(parent).length !== 0) wrong.push('gc-6 파일 아래 경로: 부모에 임시');
      }
      {
        const parent = tempDir();
        const out = join(parent, 'out');
        const run = runGen(['--mode', 'production', '--out', out], { env: childEnv({ JT_CONTENT_ROOT: '' }) });
        if (!run.finished || run.status !== 1 || run.stderr !== `${PROG}: error TypeError${LF}`) wrong.push("gc-6 JT_CONTENT_ROOT='': 그 밖 예외 갈래");
        if (residue(parent).length !== 0) wrong.push("gc-6 JT_CONTENT_ROOT='': 부모에 임시");
      }
      {
        const parent = tempDir();
        const out = join(parent, 'out');
        mkdirSync(out);
        writeFileSync(join(out, 'notes.txt'), 'foreign');
        const run = runGen(['--mode', 'production', '--out', out]);
        if (usageProblems(run).length !== 0) wrong.push('gc-11 남의 파일: 소유 거부 갈래');
        if (residue(parent).length !== 0) wrong.push('gc-11 남의 파일: 부모에 임시');
      }
      check(wrong.length === 0, `gc-9 잔여 0 — 어긋남: ${wrong.join(' · ')}`);
    },
    caseTimeout(4),
  );
});

describe('scripts/gen-content.mts — 정적 · 소유 판정 · 자식 env(D8 · C-20)', () => {
  it(
    "gc-10 정적 — includeDrafts: mode === 'development' 꼴 · NODE_ENV 0 · getCollection( 인자에 root: 0 · console. 0(stdout · stderr write만) · process.exit( 0(exitCode) · from '@/ 0 · import는 @jt/content · node:*뿐 · 재귀 삭제 0 · rmdir 인자 하나 · 표식 이름 한 곳",
    () => {
      checkStaticProbes('gc-10');
      const source = readWeb(SCRIPT_REL, 'gc-10');
      check(/includeDrafts:\s*mode\s*===\s*'development'/.test(source), "gc-10 includeDrafts: mode === 'development' 꼴");
      check(!source.includes('NODE_ENV'), 'gc-10 NODE_ENV 0');
      const calls = callArgs(source, 'getCollection(');
      check(calls.length >= 1, 'gc-10 getCollection( 호출 ≥ 1(공허 방지)');
      check(calls.every((args) => !/\broot\s*:/.test(args)), 'gc-10 getCollection( 인자에 root: 0');
      check(!source.includes('console.'), 'gc-10 console. 0');
      check(source.includes('process.stdout.write') && source.includes('process.stderr.write'), 'gc-10 process.stdout.write · process.stderr.write(양성 짝)');
      check(!source.includes('process.exit('), 'gc-10 process.exit( 0');
      check(source.includes('process.exitCode'), 'gc-10 process.exitCode(양성 짝 — 끝내기)');
      check(!/from\s*['"]@\//.test(source), "gc-10 from '@/ 0");
      const specifiers = moduleSpecifiers(source);
      check(specifiers.includes('@jt/content'), 'gc-10 @jt/content import(양성 짝)');
      check(specifiers.every((specifier) => specifier === '@jt/content' || specifier.startsWith('node:')), 'gc-10 import는 @jt/content · node:*뿐');
      check(RECURSIVE_DELETE.every((re) => !re.test(source)), 'gc-10 재귀 삭제 0(rm( · rmSync( · promises.rm)');
      check(!RMDIR_WITH_ARGS.test(source), 'gc-10 rmdir(Sync) 호출의 인자는 하나');
      check(source.includes('unlinkSync(') && source.includes('rmdirSync('), 'gc-10 지우기는 unlinkSync · rmdirSync(양성 짝)');
      check(countOf(source, MARKER_NAME) === 1, 'gc-10 표식 이름 _content-gen.json은 원문에 한 곳');
    },
    caseTimeout(0),
  );

  it(
    "gc-11 소유 판정 — (a) 남의 파일 notes.txt (b) 표식 꼴 틀림 {\"owner\":\"x\"} (b') 표식이 JSON 아님({ · BOM + 바른 표식) (c) --out이 디렉터리 링크(junction · symlink) (d) --out이 일반 파일 → 각각 exit 2 · stdout 0 · stderr 정확히 content-gen: error usage · 내용 그대로 · 부모에 임시 0 / 양성 짝 (e) 표식만 (e') 표식 공백 · 키 순서만 다름 (f) 빈 디렉터리 → exit 0 · 10 파일 · stderr 0(+ 산출 이름의 하위 디렉터리 · 키 셋 표식 거부)",
    () => {
      const needle = `jt-needle-${randomUUID()}`;
      const wrong: string[] = [];

      /** 거부 사례 하나 — prepare가 out(+ 지켜볼 경로)을 만든다 */
      const refusal = (name: string, prepare: (out: string, parent: string) => string): void => {
        const parent = tempDir();
        const out = join(parent, 'out');
        const watch = prepare(out, parent);
        const before = pathState(watch);
        const run = runGen(['--mode', 'production', '--out', out]);
        const problems = usageProblems(run);
        if (!isDeepStrictEqual(pathState(watch), before)) problems.push('내용 그대로');
        if (residue(parent).length !== 0) problems.push('부모에 임시 0');
        if (problems.length > 0) wrong.push(`${name}: ${problems.join(' · ')}`);
      };

      /** 받아들이는 사례 하나(양성 짝) */
      const accepted = (name: string, prepare: (parent: string) => string): void => {
        const parent = tempDir();
        const out = prepare(parent);
        const run = runGen(['--mode', 'production', '--out', out]);
        const problems: string[] = [];
        if (!run.finished) problems.push('시간 초과 · 신호');
        if (run.status !== 0) problems.push('exit 0');
        if (run.stderr !== '') problems.push('stderr 0');
        if (!existsSync(out) || !isDeepStrictEqual(listing(out), ALL_NAMES)) problems.push('10 파일로 교체');
        if (!markerIs(out, 'production')) problems.push('표식 production');
        if (residue(parent).length !== 0) problems.push('부모에 임시 0');
        if (problems.length > 0) wrong.push(`${name}: ${problems.join(' · ')}`);
      };

      refusal('(a) 남의 파일 notes.txt', (out) => {
        mkdirSync(out);
        writeFileSync(join(out, 'notes.txt'), needle);
        return out;
      });
      refusal('(b) 표식 꼴 틀림 {"owner":"x"}', (out) => {
        mkdirSync(out);
        writeFileSync(join(out, MARKER_NAME), '{"owner":"x"}');
        return out;
      });
      refusal("(b') 표식이 JSON 아님 — {", (out) => {
        mkdirSync(out);
        writeFileSync(join(out, MARKER_NAME), '{');
        return out;
      });
      refusal("(b') 표식이 JSON 아님 — BOM + 바른 표식", (out) => {
        mkdirSync(out);
        writeFileSync(join(out, MARKER_NAME), `${BOM}${serialize({ owner: PROG, mode: 'production' })}`);
        return out;
      });
      refusal('(b) 표식 키 셋(owner · mode · 셋째)', (out) => {
        mkdirSync(out);
        writeFileSync(join(out, MARKER_NAME), serialize({ owner: PROG, mode: 'production', extra: needle }));
        return out;
      });
      refusal('(c) --out이 디렉터리 링크(대상 = 표식 + 산출 이름만)', (out, parent) => {
        const target = join(parent, 'target');
        mkdirSync(target);
        writeFileSync(join(target, MARKER_NAME), serialize({ owner: PROG, mode: 'production' }));
        writeFileSync(join(target, 'study.ko.json'), '[]\n');
        symlinkSync(target, out, process.platform === 'win32' ? 'junction' : 'dir');
        return target;
      });
      refusal('(d) --out이 일반 파일', (out) => {
        writeFileSync(out, needle);
        return out;
      });
      refusal('산출 이름의 하위 디렉터리(일반 파일 아님)', (out) => {
        mkdirSync(join(out, 'study.ko.json'), { recursive: true });
        return out;
      });

      accepted('(e) 표식만', (parent) => {
        const out = join(parent, 'out');
        mkdirSync(out);
        writeFileSync(join(out, MARKER_NAME), serialize({ owner: PROG, mode: 'production' }));
        return out;
      });
      accepted("(e') 표식 공백 · 키 순서만 다름", (parent) => {
        const out = join(parent, 'out');
        mkdirSync(out);
        writeFileSync(join(out, MARKER_NAME), '{ "mode": "production", "owner": "content-gen" }');
        return out;
      });
      accepted('(f) 빈 디렉터리(mkdtemp)', (parent) => mkdtempSync(join(parent, 'empty-')));

      check(wrong.length === 0, `gc-11 소유 판정 — 어긋난 사례: ${wrong.join(' / ')}`);
    },
    caseTimeout(11),
  );

  it(
    'gc-12 자식 env 도우미(순수 · 자식 0) — 부모 {PATH, SystemRoot, TEMP, NODE_OPTIONS, NODE_PATH, FORCE_COLOR, NO_COLOR, JT_CONTENT_ROOT, JT_NEEDLE_<무작위>} · 사례 {NODE_ENV: development} → 결과 키 ⊆ 허용 목록 ∪ 사례 키 · 새는 이름 0 · 허용 이름 값 그대로 / 사례 키 JT_CONTENT_ROOT → 그 값만(양성 짝)',
    () => {
      const needleName = `JT_NEEDLE_${randomUUID().replaceAll('-', '').toUpperCase()}`;
      const parent: Record<string, string> = {
        PATH: 'path-value',
        SystemRoot: 'system-root-value',
        TEMP: 'temp-value',
        NODE_OPTIONS: '--no-warnings',
        NODE_PATH: 'node-path-value',
        FORCE_COLOR: '1',
        NO_COLOR: '1',
        JT_CONTENT_ROOT: 'parent-root',
        [needleName]: 'needle-value',
      };
      const env = childEnv({ NODE_ENV: 'development' }, parent);
      const allowed = new Set<string>([...ALLOWED_ENV, 'NODE_ENV']);
      check(Object.keys(env).every((key) => allowed.has(key)), 'gc-12 결과 키 ⊆ 허용 목록 ∪ 사례 키');
      const leaked = ['NODE_OPTIONS', 'NODE_PATH', 'FORCE_COLOR', 'NO_COLOR', 'JT_CONTENT_ROOT'].filter((name) => Object.hasOwn(env, name));
      check(leaked.length === 0, `gc-12 새는 이름 0 — 실린 이름: ${leaked.join(' · ')}`);
      check(!Object.hasOwn(env, needleName), 'gc-12 무작위 바늘 이름 0(거부 목록 꼴과 가른다)');
      check(env.PATH === 'path-value' && env.SystemRoot === 'system-root-value' && env.TEMP === 'temp-value', 'gc-12 부모에 있던 허용 이름은 값 그대로');
      check(!Object.hasOwn(env, 'HOME') && !Object.hasOwn(env, 'TMP'), 'gc-12 부모에 없는 허용 이름은 싣지 않는다');
      check(env.NODE_ENV === 'development', 'gc-12 사례 키 NODE_ENV 그대로');
      const withRoot = childEnv({ JT_CONTENT_ROOT: 'case-root' }, parent);
      check(withRoot.JT_CONTENT_ROOT === 'case-root', 'gc-12 양성 짝: 사례 키 JT_CONTENT_ROOT는 그 값만 실린다');
      check(!Object.hasOwn(withRoot, 'NODE_ENV'), 'gc-12 사례가 주지 않은 NODE_ENV 0');
      check(Object.keys(childEnv()).every((key) => (ALLOWED_ENV as readonly string[]).includes(key)), 'gc-12 기본 부모(process.env)도 허용 이름만');
    },
    caseTimeout(0),
  );
});
