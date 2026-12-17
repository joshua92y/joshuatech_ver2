// apps/web/scripts/gen-content.mts — T091(설계 D8 · C-5): 콘텐츠 생성 단계.
//   node scripts/gen-content.mts --mode production|development [--out <dir>]
//   Node 24 타입 스트리핑으로 돈다 — 지울 수 있는 형 문법만 쓰고, 형은 import type으로만 가져온다. 모듈은 @jt/content와 node: 내장뿐이다.
// 산출: 컬렉션 3 × lang 3 = 9 파일 <컬렉션>.<lang>.json(메타만 — html · headings · sources 0) + 표식 파일 하나(소유 + 모드).
//   기본 자리 = 이 스크립트 기준 ../src/generated/content/(cwd 무관 · gitignore) · --out <dir>이면 그 디렉터리(시험용).
// draft 포함 여부는 --mode로만 정한다(includeDrafts를 명시해서 넘긴다 — 실행 환경 변수에 기대지 않는다 · N-1).
//   root는 넘기지 않는다(로더 기본 root → JT_CONTENT_ROOT가 있으면 그것 — 정본 하나).
// 소유 판정(쓰기 · 지우기 전에 한 번): 대상이 없거나, 디렉터리이고 항목이 모두 일반 파일이며 이름이 표식 · 산출 이름이고, 표식이 있으면
//   그 파싱 값이 정확히 { owner, mode }일 때만 진행한다. 링크(junction 포함) · 디렉터리 아닌 것 · 그 밖 항목은 거부한다
//   (usage 줄 · exit 2 · 쓰기 · 지우기 0).
// 원자성: 같은 부모의 임시 디렉터리 .<대상 이름>.tmp-<pid>에 10 파일을 다 쓴 뒤, 대상에서 확인한 파일만 이름으로 지우고 옵션 없이
//   디렉터리를 지운 다음 rename한다. 재귀 삭제는 쓰지 않는다 — 그 사이 다른 항목이 생기면 디렉터리 지우기가 실패해 그 밖 예외가 된다.
// 출력: 성공 = stdout 한 줄(수만) · 검증 오류 = stderr에 issue 줄(값 0) · 그 밖 예외 = stderr 한 줄 content-gen: error <name>
//   (오류 이름만 — code · 메시지 · 경로 · 스택 0). 실패하면 대상(소유 확인된 것)과 임시 디렉터리를 같은 방식으로 지운다
//   (낡은 산출로 다음 빌드가 통과하지 않게).
// 끝내기: 모든 갈래가 process.exitCode를 정하고 자연 종료한다(즉시 종료 호출 0 — 다음 틱에 나가는 경고도 stderr에 실린다).
// 규칙: infra.md(멱등 — 두 번 돌려도 같은 끝 상태 · 두 번째 실행은 표식으로 소유를 확인한다). 시험: tests/gen-content.test.ts gc-1–gc-12.

import { lstatSync, mkdirSync, readdirSync, readFileSync, renameSync, rmdirSync, unlinkSync, writeFileSync } from 'node:fs';
import { basename, dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import type { Collection, ContentItem, Frontmatter, Lang } from '@jt/content';

type ContentModule = typeof import('@jt/content');

const PROG = 'content-gen';
/** 표식 파일 이름(소유 + 모드) — 앞 _ 때문에 산출 이름 꼴 밖이다 */
const MARKER = '_content-gen.json';
/** 산출 이름 꼴(소유 판정) */
const OUTPUT_NAME = /^(study|blog|projects)\.(ko|en|ja)\.json$/;
/** 그 밖 예외 줄에 싣는 오류 이름 꼴(식별자) — 아니면 Error로 쓴다(한 줄 · 값 0) */
const ERROR_NAME = /^[A-Za-z_$][\w$]*$/;

type Mode = 'production' | 'development';

/** 기본 출력 자리 — 이 스크립트 기준(cwd 무관) */
const DEFAULT_TARGET = resolve(fileURLToPath(new URL('../src/generated/content/', import.meta.url)));

/** 산출 항목(D8 항목 꼴 — 이 키 순서로 쓴다) · data = 프런트매터에서 sources만 뺀 것 */
type MetaItem = {
  readonly collection: Collection;
  readonly slug: string;
  readonly lang: Lang;
  readonly translations: Lang[];
  readonly readingTime: number;
  readonly data: Omit<Frontmatter, 'sources'>;
};

type Args = { readonly mode: Mode; readonly out: string | undefined };

/** 소유 판정 결과 — 대상 없음 · 소유 확인(확인한 파일 이름) · 거부 */
type Ownership = { readonly kind: 'absent' } | { readonly kind: 'owned'; readonly files: readonly string[] } | { readonly kind: 'refused' };

/** 인자(D8): --mode 정확히 한 번(production · development) · --out 많아야 한 번이고 바로 뒤 값이 비지 않고 --로 시작하지 않는다 — 아니면 null */
function parseArgs(argv: readonly string[]): Args | null {
  let mode: Mode | undefined;
  let out: string | undefined;
  let seenMode = false;
  let seenOut = false;
  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];
    const value = argv[i + 1];
    if (arg === '--mode' && !seenMode) {
      seenMode = true;
      if (value !== 'production' && value !== 'development') return null;
      mode = value;
      i += 1;
    } else if (arg === '--out' && !seenOut) {
      seenOut = true;
      if (value === undefined || value === '' || value.startsWith('--')) return null;
      out = value;
      i += 1;
    } else {
      return null;
    }
  }
  return mode === undefined ? null : { mode, out };
}

const errorCode = (error: unknown): unknown => (typeof error === 'object' && error !== null ? (error as { code?: unknown }).code : undefined);

/** 그 밖 예외 줄의 이름 — error.name이 식별자 꼴이면 그것, 아니면 Error */
function errorName(error: unknown): string {
  const name = typeof error === 'object' && error !== null ? (error as { name?: unknown }).name : undefined;
  return typeof name === 'string' && ERROR_NAME.test(name) ? name : 'Error';
}

/** 표식 원문이 생성기 표식인가 — 파싱 값이 키 정확히 둘(owner · mode)인 일반 객체 · owner = content-gen · mode = production · development */
function isOwnMarker(text: string): boolean {
  let value: unknown;
  try {
    value = JSON.parse(text);
  } catch {
    return false; // 깨진 JSON · 앞에 BOM이 붙은 원문
  }
  if (typeof value !== 'object' || value === null || Array.isArray(value)) return false;
  const keys = Object.keys(value);
  const marker = value as { owner?: unknown; mode?: unknown };
  return (
    keys.length === 2 &&
    keys.includes('owner') &&
    keys.includes('mode') &&
    marker.owner === PROG &&
    (marker.mode === 'production' || marker.mode === 'development')
  );
}

/** 소유 판정(D8 · 〔B-1〕) — 대상이 없을 때만 absent. 그 밖 lstat · readdir 오류는 그대로 던진다(그 밖 예외) */
function inspect(target: string): Ownership {
  const stat = lstatSync(target, { throwIfNoEntry: false });
  if (stat === undefined) return { kind: 'absent' };
  if (stat.isSymbolicLink() || !stat.isDirectory()) return { kind: 'refused' };
  const names = readdirSync(target);
  for (const name of names) {
    if (name !== MARKER && !OUTPUT_NAME.test(name)) return { kind: 'refused' };
    if (!lstatSync(join(target, name)).isFile()) return { kind: 'refused' };
  }
  if (names.includes(MARKER) && !isOwnMarker(readFileSync(join(target, MARKER), 'utf8'))) return { kind: 'refused' };
  return { kind: 'owned', files: names };
}

/** 확인한 파일만 이름으로 하나씩 지우고 디렉터리를 옵션 없이 지운다(이미 없는 것은 넘어간다 — 재귀 삭제 0) */
function removeOwned(dir: string, names: readonly string[]): void {
  for (const name of names) {
    try {
      unlinkSync(join(dir, name));
    } catch (error) {
      if (errorCode(error) !== 'ENOENT') throw error;
    }
  }
  try {
    rmdirSync(dir);
  } catch (error) {
    if (errorCode(error) !== 'ENOENT') throw error;
  }
}

/** 실패 갈래의 정리 — 정리가 실패해도 처음 오류가 줄과 종료 코드를 정한다 */
function removeQuietly(dir: string, names: readonly string[]): void {
  try {
    removeOwned(dir, names);
  } catch {
    // 처음 오류를 덮지 않는다
  }
}

/** D8 쓰기 꼴 — JSON.stringify(v, null, 2) + LF */
const serialize = (value: unknown): string => `${JSON.stringify(value, null, 2)}\n`;

/** 로더 항목 → 산출 항목(html · headings · data.sources 0 — 키 순서는 D8 꼴 · data의 키 순서는 로더 결과 그대로) */
function toMeta(item: ContentItem): MetaItem {
  const { sources: _sources, ...data } = item.data;
  return { collection: item.collection, slug: item.slug, lang: item.lang, translations: item.translations, readingTime: item.readingTime, data };
}

/** 컬렉션 × lang마다 목록을 읽어 산출 9(이름 · 원문)와 항목 합을 만든다 */
async function collect(content: ContentModule, mode: Mode): Promise<{ readonly outputs: ReadonlyArray<readonly [string, string]>; readonly items: number }> {
  const outputs: Array<readonly [string, string]> = [];
  let items = 0;
  for (const collection of content.COLLECTIONS) {
    for (const lang of content.LANGS) {
      const list = await content.getCollection(collection, { lang, includeDrafts: mode === 'development' });
      outputs.push([`${collection}.${lang}.json`, serialize(list.map(toMeta))]);
      items += list.length;
    }
  }
  return { outputs, items };
}

/** usage 줄(인자 오류 · 소유 거부) */
function usage(): number {
  process.stderr.write(`${PROG}: error usage\n`);
  return 2;
}

async function main(argv: readonly string[]): Promise<number> {
  const args = parseArgs(argv);
  if (args === null) return usage();
  const target = args.out === undefined ? DEFAULT_TARGET : resolve(args.out);
  let content: ContentModule | null = null;
  let owned: readonly string[] | null = null;
  let temp: string | null = null;
  const written: string[] = [];
  try {
    const ownership = inspect(target);
    if (ownership.kind === 'refused') return usage();
    if (ownership.kind === 'owned') owned = ownership.files;
    content = await import('@jt/content');
    const { outputs, items } = await collect(content, args.mode);
    const parent = dirname(target);
    mkdirSync(parent, { recursive: true });
    const tempPath = join(parent, `.${basename(target)}.tmp-${process.pid}`);
    mkdirSync(tempPath);
    temp = tempPath;
    for (const [name, text] of [...outputs, [MARKER, serialize({ owner: PROG, mode: args.mode })] as const]) {
      writeFileSync(join(tempPath, name), text, { flag: 'wx' });
      written.push(name);
    }
    if (owned !== null) removeOwned(target, owned);
    renameSync(tempPath, target);
    temp = null;
    owned = null;
    process.stdout.write(`${PROG} mode=${args.mode} files=${outputs.length} items=${items}\n`);
    return 0;
  } catch (error) {
    if (temp !== null) removeQuietly(temp, written);
    if (owned !== null) removeQuietly(target, owned);
    if (content !== null && error instanceof content.ContentValidationError) {
      process.stderr.write(`${error.message}\n`);
    } else {
      process.stderr.write(`${PROG}: error ${errorName(error)}\n`);
    }
    return 1;
  }
}

process.exitCode = await main(process.argv.slice(2));
