// apps/web/tests/server-bundle-guard.test.ts — T100(US7 · 시험 먼저 · vitest). 짝 구현 = apps/web/scripts/server-bundle-guard.mjs.
//
// 과제(tasks.md T100): 「서버 SDK 미포함으로 bundle-budget 영향 0 확인」의 단정 몫 — 빌드 산출만 읽어 Worker(서버 번들)에 Sentry SDK 코드가
//   0임을 판정하는 가드. 근거: .claude/rules/web.md(서버 번들 금지 — `@sentry/nextjs` server side · Sentry는 브라우저 전용) ·
//   T100 설계 D8 「서버 번들 Sentry 가드」 · sg-* · C-11(시험 자리 — tests/에 둬서 run-all web-scaffold 슬롯이 돈다. 그 슬롯이 빼는
//   scripts/**는 bundle-budget 몫이고 그대로 둔다). bundle-budget(T088 시험 · T093 구현)과 따로 도는 검사다 — 예산 관문의 인자 · 출력 ·
//   종료 코드는 건드리지 않는다.
// 빨강(구현 전): 맨 위 await import가 "../scripts/server-bundle-guard.mjs" 부재로 던져 수집이 실패한다(T088 선례와 같은 꼴).
//   allowJs가 꺼져 있어 .mjs의 형은 이 파일의 GuardModule이 맡는다(정적 import면 TS7016).
//
// 이 시험이 고정하는 모듈 API(시험 머리 주석이 정본 — T088 선례):
//   ESM · Node 내장만 import한다.
//   · SENTRY_PATH_NEEDLES = ['@sentry/', '@sentry-internal/'] — (i) · (ii)의 경로 바늘(Sentry가 내는 두 npm 스코프).
//       경로는 %XX를 한 번 디코딩하고 역슬래시를 '/'로 바꾸고 소문자로 만든 뒤에 본다(Turbopack은 '@'를 %40으로 적는다).
//       pnpm 가상 저장소 이름의 '@sentry+…'(다른 패키지의 peer 접미)는 Sentry 코드가 아니다 — 바늘이 아니다.
//   · SDK_RUNTIME_MARKERS = ['sentry.javascript.', '__SENTRY__'] — (iii) SDK 런타임 표지. **잠정**: 최종 목록은 VD-T100-10(실빌드 양성 짝에서
//       걸리고 음성 짝 = 정상 B 빌드에서 0인 것)이 정한다. 동결 배열 · 이 상수 한 곳에만 둔다. 글자 그대로 맞춘다(대소문자 구분).
//   · CODE_EXTENSIONS = ['.js', '.mjs', '.cjs'] — (i) · (iii)의 코드 파일 확장자.
//   · pathHasSentry(p) → boolean
//   · collectMapSources(map) → string[] — 평평한 맵의 sources(sourceRoot 접두 · null 항목은 건너뜀)와 index map sections[].map(재귀)의 sources.
//       꼴 오류(객체 아님 · sources도 sections도 없음 · 배열 아님 · 문자열 · null 밖 항목 · map 객체 없는 section)는 GuardError('map-invalid').
//   · findInlineDataSpans(text) → [시작, 끝)[] — 디코딩 값이 JSON 객체 · 배열 텍스트인 문자열 리터럴('…' · "…" · 치환 없는 `…`)의 구간
//       (따옴표 포함 · 오름차순). OpenNext가 Worker에 넣는 인라인 데이터(설정 define 문자열 · 인라인 매니페스트 문자열)가 이 꼴이다.
//       주석 · 정규식 리터럴 · 템플릿 치환을 건너뛰며 훑는다. 판정이 흔들리면 덜 빼는 쪽(표지를 센다)으로 간다.
//   · scanWorkerText(text) → { total, counts } — 인라인 데이터 구간 밖의 표지 수(counts = 표지별 · total = 합).
//       코드 · 주석 · 정규식 · 일반 문자열 · 치환 있는 템플릿 · JSON이 아닌 문자열 안의 표지는 센다.
//   · checkServerMaps(nextDir) → { maps, mapHits, hits } · checkMetafile(file) → { inputs, metaHits, hits } · checkWorker(dir) → { files, markerHits, hits }
//   · GuardError — 판정 불가 · 사용 오류(code = 소문자 · 숫자 · '-')
// CLI node scripts/server-bundle-guard.mjs --next <.next 디렉터리> --metafile <handler.mjs.meta.json> --worker <Worker 모듈 디렉터리>
//   셋 다 필수 · 순서 무관 · 한 번씩(인자 없음 = 사용 오류 — 이 스크립트는 빌드하지 않는다).
//   stdout 정확히 한 줄(인쇄 가능 ASCII + LF):
//     server-bundle-guard maps=<n> map_hits=<n> meta_inputs=<n> meta_hits=<n> worker_files=<n> marker_hits=<n> result=pass|fail
//   (i)   maps = <next>/server 아래 .map 수(전부 읽는다) · map_hits = sources에 바늘이 있는 맵 수. 맵(<코드 파일>.map)이 없는 코드 파일은 판정 불가 —
//         이름이 '-manifest.js'로 끝나는 .js(매니페스트 데이터 · 로컬 Turbopack 산출에서 맵 없는 .js는 이것뿐)만 맵 없이 지나간다.
//         증거 0으로는 통과하지 않는다(실패 쪽으로 닫힘 — Next · Turbopack 판이 바뀌어 서버 코드 자리나 맵 꼴이 달라져도 이 층이 아무것도 못 본 채
//         통과하지 않게): 맵이 있어야 하는 코드 파일(면제 .js 밖)이 0이면 server-empty(매니페스트 .js · 짝 없는 맵은 서버 코드가 아니다),
//         모든 맵의 sources 합(빈 문자열 · null 항목은 세지 않는다)이 0이면 map-sources-empty. 바닥은 트리 전체 합이다 — 맵마다가 아니다
//         (로컬 Turbopack 산출도 맵 60개 가운데 23개가 sources 0개다).
//   (ii)  meta_inputs = inputs 키 수 · meta_hits = 바늘이 있는 서로 다른 경로 수(inputs 키 · inputs[].imports[].path · outputs[].inputs 키 ·
//         outputs[].imports[].path — external로 남은 import 포함. import의 original은 보지 않는다 — 번들에 실린 것은 path다).
//   (iii) worker_files = Worker 디렉터리 아래 코드 파일 수 · marker_hits = 인라인 데이터 밖 표지 수(.map · .wasm · .json · .txt는 읽지 않는다).
//   종료 코드 0 = 세 층 모두 0(result=pass · stderr 빈 값) · 1 = 하나라도 걸림(result=fail · stderr = `server-bundle-guard: hit <층> <자리>` 줄 1–20개,
//     층 = maps | metafile | worker · 인쇄 가능 ASCII 밖 글자는 '?')
//     · 2 = 사용 오류 · 판정 불가(stdout 빈 값 · stderr 정확히 한 줄 `server-bundle-guard: error <code>` — 걸림보다 앞선다):
//       usage(인자 누락 · 값 없음 · '--'로 시작하는 값 · 모르는 인자 · 중복) · next-missing · server-empty(맵이 있어야 하는 코드 파일 0) ·
//       map-missing · map-invalid · map-sources-empty(모든 맵의 sources 합 0) · metafile-missing · metafile-invalid · worker-missing · worker-empty ·
//       not-regular(검사 트리 안 링크 · 정션 · 특수 파일 — 따라가지 않는다) · unexpected
//   import만으로는 돌지 않는다(import.meta.main 가드).
// T093 뒤 CI 연결(시험 밖 — 설계 D9 「build 뒤 검사 넷」 · deploy 전 · bundle-budget과 따로):
//   node scripts/server-bundle-guard.mjs --next .next --metafile .open-next/server-functions/default/apps/web/handler.mjs.meta.json
//     --worker <bundle-budget이 재는 dry-run outdir> — 두 경로는 VD-T100-10 실빌드에서 확인한다.
// 픽스처는 커밋하지 않는다: mkdtempSync → afterEach 삭제. 자식 node = 허용 목록 env(PATH · SystemRoot — 부모에 있을 때만) + 격리 HOME 무리
//   (HOME · USERPROFILE · APPDATA · LOCALAPPDATA · TEMP · TMP · TMPDIR = 사례 임시 디렉터리) · cwd = 빈 임시 디렉터리 · stdin ignore · 네트워크 0.
// 시험 단언 메시지는 값을 싣지 않는다(사례 id · 규칙만). 역슬래시 · 따옴표 · 백틱 · 줄 바꿈은 String.fromCharCode 상수로 만든다
//   (편집 도구 · 셸이 날글자나 이스케이프를 바꾸지 않게 — gen-content.test.ts 선례).

import { spawnSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

import { afterEach, describe, expect, it } from 'vitest';

/** 가드 본체 */
const SCRIPT = fileURLToPath(new URL('../scripts/server-bundle-guard.mjs', import.meta.url));

type Span = [number, number];
type WorkerHit = { file: string; marker: string; count: number };
interface GuardErrorLike extends Error {
  readonly code: string;
}
/** 가드 모듈의 형(.mjs — allowJs 꺼짐) */
interface GuardModule {
  readonly SENTRY_PATH_NEEDLES: readonly string[];
  readonly SDK_RUNTIME_MARKERS: readonly string[];
  readonly CODE_EXTENSIONS: readonly string[];
  readonly GuardError: new (code: string) => GuardErrorLike;
  readonly pathHasSentry: (path: string) => boolean;
  readonly collectMapSources: (map: unknown) => string[];
  readonly findInlineDataSpans: (text: string) => Span[];
  readonly scanWorkerText: (text: string) => { total: number; counts: Record<string, number> };
  readonly checkServerMaps: (nextDir: string) => { maps: number; mapHits: number; hits: string[] };
  readonly checkMetafile: (file: string) => { inputs: number; metaHits: number; hits: string[] };
  readonly checkWorker: (dir: string) => { files: number; markerHits: number; hits: WorkerHit[] };
}

const guard = (await import(pathToFileURL(SCRIPT).href)) as GuardModule;
const {
  CODE_EXTENSIONS,
  GuardError,
  SDK_RUNTIME_MARKERS,
  SENTRY_PATH_NEEDLES,
  checkMetafile,
  checkServerMaps,
  checkWorker,
  collectMapSources,
  findInlineDataSpans,
  pathHasSentry,
  scanWorkerText,
} = guard;

const SUMMARY_RE =
  /^server-bundle-guard maps=(\d+) map_hits=(\d+) meta_inputs=(\d+) meta_hits=(\d+) worker_files=(\d+) marker_hits=(\d+) result=(pass|fail)$/;
const ERROR_RE = /^server-bundle-guard: error ([a-z0-9-]+)$/;
const HIT_RE = /^server-bundle-guard: hit (maps|metafile|worker) [ -~]+$/;
const CHILD_TIMEOUT_MS = 60_000;
/** 자식을 부르는 사례의 vitest 시간 한도(자식 수 × 자식 한도 + 여유) */
const caseTimeout = (children: number): number => CHILD_TIMEOUT_MS * children + 15_000;

/** 잠정 표지(VD-T100-10 전 — 구현 상수를 빌리지 않는 시험 자기 목록) */
const PROVISIONAL_MARKERS = ['sentry.javascript.', '__SENTRY__'];

// 글자 상수(편집 도구 · 셸이 바꾸지 않게)
const LF = String.fromCharCode(0x0a);
const BS = String.fromCharCode(0x5c);
const SQ = String.fromCharCode(0x27);
const DQ = String.fromCharCode(0x22);
const BT = String.fromCharCode(0x60);
const sq = (s: string): string => SQ + s + SQ;
const dq = (s: string): string => DQ + s + DQ;
const bt = (s: string): string => BT + s + BT;

/** null · undefined면 label과 함께 던진다(형 좁히기 — 앞 단언이 이미 실패를 알린 자리) */
function must<T>(value: T | null | undefined, label: string): T {
  if (value === null || value === undefined) throw new Error(`${label}: 값 없음`);
  return value;
}

// ── 픽스처 ─────────────────────────────────────────────────────────────

const temps: string[] = [];

afterEach(() => {
  for (const dir of temps.splice(0)) rmSync(dir, { recursive: true, force: true });
});

/** afterEach가 지우는 빈 임시 디렉터리 */
function tempDir(): string {
  const dir = mkdtempSync(join(tmpdir(), 'jt-server-bundle-guard-'));
  temps.push(dir);
  return dir;
}

/** 파일 내용 — 문자열 · 객체(JSON) · null(쓰지 않음) */
type FileContent = string | object | null;

/** files { 상대 경로: 내용 }을 root 아래에 쓴다 */
function writeFiles(root: string, files: Readonly<Record<string, FileContent>>): string {
  for (const [rel, content] of Object.entries(files)) {
    if (content === null) continue;
    const full = join(root, ...rel.split('/'));
    mkdirSync(dirname(full), { recursive: true });
    writeFileSync(full, typeof content === 'string' ? content : JSON.stringify(content));
  }
  return root;
}

/** 디렉터리 링크(Windows = junction — 관리자 권한 없이 만든다 · gen-content.test.ts 선례) */
function linkDir(target: string, at: string): void {
  mkdirSync(dirname(at), { recursive: true });
  symlinkSync(target, at, process.platform === 'win32' ? 'junction' : 'dir');
}

type SourceMapLike = Record<string, unknown>;
const flatMap = (sources: readonly (string | null)[], extra: Record<string, unknown> = {}): SourceMapLike => ({
  version: 3,
  sources,
  sourcesContent: sources.map(() => ''),
  names: [],
  mappings: '',
  ...extra,
});
const indexMap = (...maps: SourceMapLike[]): SourceMapLike => ({
  version: 3,
  sources: [],
  sections: maps.map((map, k) => ({ offset: { line: k * 10, column: 0 }, map })),
});

// 로컬 Turbopack 산출(next 16.4.6) 꼴의 이름 · sources
const CHUNK = 'server/chunks/ssr/[root-of-the-server]__0abc123def456._.js';
const RUNTIME = 'server/chunks/[turbopack]_runtime.js';
const NEXT_SOURCE = '../../../../../../node_modules/.pnpm/next%4016.4.6_%40playwright%2Btes_0123abcd/node_modules/next/dist/esm/server/request/params.js';
const SENTRY_RAW = '../../../../../../node_modules/.pnpm/@sentry+core@11.23.0/node_modules/@sentry/core/build/esm/carrier.js';
const SENTRY_ENCODED = '../../../../../../node_modules/.pnpm/%40sentry%2Bcore%4011.23.0/node_modules/%40sentry/core/build/esm/carrier.js';
const MANIFEST_JS = [
  'server/app/route_client-reference-manifest.js',
  'server/app/[lang]/page_client-reference-manifest.js',
  'server/server-reference-manifest.js',
  'server/middleware-build-manifest.js',
  'server/next-font-manifest.js',
  'server/interception-route-rewrite-manifest.js',
];

/** 깨끗한 .next(맵 4 — index 3 · 평평 1 · 매니페스트 .js 6 · 그 밖 데이터 파일). overrides로 파일을 더하거나 null로 뺀다 */
function cleanNext(overrides: Readonly<Record<string, FileContent>> = {}): string {
  const files: Record<string, FileContent> = {
    'server/app/route.js': 'module.exports=require("../chunks/[turbopack]_runtime.js")("server/app/route.js");',
    'server/app/route.js.map': indexMap(),
    'server/app/[lang]/page.js': 'module.exports=require("../../chunks/[turbopack]_runtime.js")("server/app/[lang]/page.js");',
    'server/app/[lang]/page.js.map': indexMap(),
    [CHUNK]: 'module.exports=[];',
    [`${CHUNK}.map`]: flatMap(['turbopack:///[project]/apps/web/src/content/notes.ts', NEXT_SOURCE]),
    [RUNTIME]: 'var R={};',
    [`${RUNTIME}.map`]: indexMap(
      flatMap(['turbopack:///[turbopack]/shared/runtime/runtime-utils.ts']),
      flatMap(['turbopack:///[turbopack]/nodejs/runtime/runtime-base.ts']),
    ),
    'server/app/ko.html': '<!DOCTYPE html><html></html>',
    'server/app/ko.rsc': '0:{}',
    'server/pages-manifest.json': {},
    'server/app/route.js.nft.json': { version: 1, files: [] },
    'build-manifest.json': { rootMainFiles: [] },
    ...Object.fromEntries(MANIFEST_JS.map((rel) => [rel, 'globalThis.__RSC_MANIFEST=globalThis.__RSC_MANIFEST||{};'])),
    ...overrides,
  };
  return writeFiles(tempDir(), files);
}

/** cleanNext의 맵이 있어야 하는 코드 파일(면제 .js 밖) 넷 */
const SERVER_CODE = ['server/app/route.js', 'server/app/[lang]/page.js', CHUNK, RUNTIME];
/** cleanNext overrides — 그 코드 파일과 맵을 모두 뺀다(매니페스트 .js · 데이터 파일만 남는다 — 서버 코드가 다른 자리로 옮겨 간 꼴) */
const WITHOUT_SERVER_CODE: Readonly<Record<string, FileContent>> = Object.fromEntries(
  SERVER_CODE.flatMap((rel): [string, FileContent][] => [
    [rel, null],
    [`${rel}.map`, null],
  ]),
);
/** cleanNext overrides — 맵 넷을 모두 sources 0으로(빈 평평 맵 · 빈 index map — route · page 맵은 이미 빈 index map이다) */
const EMPTY_SOURCES: Readonly<Record<string, FileContent>> = {
  [`${CHUNK}.map`]: flatMap([]),
  [`${RUNTIME}.map`]: indexMap(flatMap([]), flatMap([])),
};

type MetaImport = { path?: string; kind: string; external?: boolean; original?: string };
type MetaInput = { bytes: number; imports: MetaImport[]; format?: string };
type MetaOutput = { bytes: number; inputs: Record<string, { bytesInOutput: number }>; imports: MetaImport[]; exports: string[]; entryPoint: string };
type Metafile = { inputs: Record<string, MetaInput>; outputs: Record<string, MetaOutput> };

const JOSE_INPUT = '../../node_modules/.pnpm/jose@6.2.18/node_modules/jose/dist/webapi/index.js';
const NEXT_INPUT = '../../node_modules/.pnpm/next@16.4.6_@playwright+test@1.65.1_react-dom@19.3.1_react@19.3.1/node_modules/next/dist/server/next-server.js';
const CHUNK_INPUT = `.open-next/server-functions/default/apps/web/.next/${CHUNK}`;
const SENTRY_PNPM_INPUT = '../../node_modules/.pnpm/@sentry+nextjs@11.23.0_next@16.4.6_react@19.3.1/node_modules/@sentry/nextjs/build/cjs/index.server.js';

/** 깨끗한 esbuild metafile(inputs 3 · output 1) — extra.inputs · extra.outputs로 더한다 */
function cleanMetafile(extra: { readonly inputs?: Record<string, MetaInput>; readonly outputs?: Record<string, MetaOutput> } = {}): Metafile {
  const inputs: Record<string, MetaInput> = {
    [CHUNK_INPUT]: { bytes: 10, imports: [] },
    [JOSE_INPUT]: { bytes: 10, imports: [], format: 'esm' },
    [NEXT_INPUT]: { bytes: 10, imports: [{ path: 'node:timers', kind: 'import-statement', external: true }], format: 'cjs' },
    ...(extra.inputs ?? {}),
  };
  const outputs: Record<string, MetaOutput> = {
    'handler.mjs': {
      bytes: 30,
      inputs: Object.fromEntries(Object.keys(inputs).map((key) => [key, { bytesInOutput: 10 }])),
      imports: [{ path: 'node:timers', kind: 'import-statement', external: true }],
      exports: ['handler'],
      entryPoint: 'index.mjs',
    },
    ...(extra.outputs ?? {}),
  };
  return { inputs, outputs };
}

/** metafile 객체(또는 날 문자열)를 임시 파일로 쓴다 */
function writeMetafile(meta: unknown): string {
  const file = join(tempDir(), 'handler.mjs.meta.json');
  writeFileSync(file, typeof meta === 'string' ? meta : JSON.stringify(meta));
  return file;
}

// OpenNext가 Worker에 넣는 인라인 데이터 꼴(설정 define · 인라인 매니페스트) — 래퍼가 더한 로더 경로 · 서버 값 이름이 들어 있다(설계 D7 ⑤ · ⑥)
const LOADER_PATH = '/build/node_modules/.pnpm/@sentry+nextjs@11.23.0/node_modules/@sentry/nextjs/build/cjs/config/loaders/valueInjectionLoader.js';
const INLINE_CONFIG = JSON.stringify({
  env: { _sentryRewriteFramesDistDir: '.next' },
  turbopack: {
    rules: {
      '**/instrumentation-client.*': { loaders: [{ loader: LOADER_PATH, options: { values: { __SENTRY_SERVER_MODULES__: { next: '16.4.6' } } } }] },
    },
  },
  serverExternalPackages: ['jose'],
});
const INLINE_MANIFEST = JSON.stringify({ rootMainFiles: ['static/chunks/0abc123def456.js'], pages: {} });
const CLEAN_WORKER = [
  'import{setInterval,clearInterval,setTimeout,clearTimeout}from"node:timers";',
  `var nextConfig=JSON.parse(${sq(INLINE_CONFIG)});`,
  `function readInlinedManifest(path){path=path.replaceAll(${dq(BS + BS)},"/");if(path.endsWith("/build-manifest.json")){return ${sq(
    INLINE_MANIFEST,
  )}}throw new Error(${bt('Unexpected loadManifest(${path}) call!')})}`,
  'var half=total/2,re=/^[a-z]+$/i;',
  'export{handler};',
].join(LF);
/** SDK 런타임 코드 꼴(전역 운반체 · SDK 메타데이터 이름) — __SENTRY__ 2 · sentry.javascript. 1 */
const LEAK_SNIPPET = `var carrier=globalThis.__SENTRY__=globalThis.__SENTRY__||{};var sdk={name:${dq('sentry.javascript.nextjs')}};`;
/** 표지 둘을 값으로 품은 JSON 텍스트(따옴표 ' · 백틱 · ${ 없음) */
const JSON_WITH_MARKERS = JSON.stringify({ note: '__SENTRY__', sdk: 'sentry.javascript.nextjs' });

/** 깨끗한 Worker 디렉터리(코드 파일 1 + 읽지 않는 파일) */
function cleanWorkerDir(overrides: Readonly<Record<string, FileContent>> = {}): string {
  return writeFiles(tempDir(), { 'worker.js': CLEAN_WORKER, 'README.txt': 'worker bundle', ...overrides });
}

// ── 자식 실행 ──────────────────────────────────────────────────────────

/** 자식 env — 허용 목록(PATH · SystemRoot — 부모에 있을 때만) + 격리 HOME 무리(전부 home). 그 밖 이름(NODE_OPTIONS · OneDrive* 등) 0 */
function childEnv(home: string, parent: Readonly<Record<string, string | undefined>> = process.env): Record<string, string> {
  const env: Record<string, string> = {};
  for (const name of ['PATH', 'SystemRoot']) {
    const value = parent[name];
    if (typeof value === 'string') env[name] = value;
  }
  for (const name of ['HOME', 'USERPROFILE', 'APPDATA', 'LOCALAPPDATA', 'TEMP', 'TMP', 'TMPDIR']) env[name] = home;
  return env;
}

type Run = { status: number | null; stdout: string; stderr: string };

/** CLI를 자식 node로 돌린다(cwd = 빈 임시 디렉터리 · 격리 env) */
function runCli(args: readonly string[]): Run {
  const r = spawnSync(process.execPath, [SCRIPT, ...args], {
    cwd: tempDir(),
    // 형 단언: next 형 확장이 ProcessEnv에 NODE_ENV를 필수로 둔다 — 허용 목록 env에는 없다(gen-content.test.ts 선례)
    env: childEnv(tempDir()) as NodeJS.ProcessEnv,
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'pipe'],
    timeout: CHILD_TIMEOUT_MS,
  });
  return { status: r.status, stdout: r.stdout ?? '', stderr: r.stderr ?? '' };
}

/** 세 층 인자 */
const argsOf = (next: string, metafile: string, worker: string): string[] => ['--next', next, '--metafile', metafile, '--worker', worker];

type Summary = { maps: number; mapHits: number; metaInputs: number; metaHits: number; workerFiles: number; markerHits: number; result: string };

/** stdout이 요약 한 줄인지 보고 필드를 돌려준다 */
function summaryOf(stdout: string, label: string): Summary {
  const lines = stdout.split(LF);
  expect(lines.length === 2 && lines[1] === '', `${label}: stdout 정확히 한 줄(LF로 끝남)`).toBe(true);
  const m = SUMMARY_RE.exec(lines[0] ?? '');
  expect(m !== null, `${label}: 요약 줄 꼴`).toBe(true);
  const g = must(m, label);
  return {
    maps: Number(g[1]),
    mapHits: Number(g[2]),
    metaInputs: Number(g[3]),
    metaHits: Number(g[4]),
    workerFiles: Number(g[5]),
    markerHits: Number(g[6]),
    result: must(g[7], label),
  };
}

/** stderr 줄 목록(LF로 끝나야 한다 — 빈 stderr는 빈 목록) */
function stderrLines(stderr: string, label: string): string[] {
  if (stderr === '') return [];
  const lines = stderr.split(LF);
  expect(lines.at(-1), `${label}: stderr가 LF로 끝남`).toBe('');
  return lines.slice(0, -1);
}

/** exit 2 · stdout 빈 값 · stderr 정확히 한 줄 `error <code>` */
function expectError(run: Run, code: string, label: string): void {
  expect(run.status, `${label}: exit`).toBe(2);
  expect(run.stdout, `${label}: stdout 빈 값`).toBe('');
  const lines = stderrLines(run.stderr, label);
  expect(lines.length, `${label}: stderr 한 줄`).toBe(1);
  expect(ERROR_RE.exec(lines[0] ?? '')?.[1], `${label}: 오류 코드`).toBe(code);
}

/** fn이 GuardError(code)를 던지는가 */
function expectGuardError(fn: () => unknown, code: string, label: string): void {
  let caught: unknown;
  try {
    fn();
  } catch (error) {
    caught = error;
  }
  expect(caught instanceof GuardError, `${label}: GuardError를 던진다`).toBe(true);
  expect((caught as GuardErrorLike).code, `${label}: 코드`).toBe(code);
}

// ── 상수 · 경로 바늘 ────────────────────────────────────────────────────

describe('server-bundle-guard — 상수 · 경로 바늘', () => {
  it('sg-1 상수 — 경로 바늘 둘 · 잠정 표지 목록(동결 · VD-T100-10 전) · 코드 확장자', () => {
    expect(SENTRY_PATH_NEEDLES).toEqual(['@sentry/', '@sentry-internal/']);
    expect(Object.isFrozen(SENTRY_PATH_NEEDLES), 'sg-1 바늘 동결').toBe(true);
    expect(SDK_RUNTIME_MARKERS).toEqual(PROVISIONAL_MARKERS);
    expect(Object.isFrozen(SDK_RUNTIME_MARKERS), 'sg-1 표지 동결').toBe(true);
    expect(CODE_EXTENSIONS).toEqual(['.js', '.mjs', '.cjs']);
  });

  it.each([
    ['날 @sentry/(pnpm 경로)', SENTRY_RAW],
    ['%40 인코딩(Turbopack sources 꼴)', SENTRY_ENCODED],
    ['%2F까지 인코딩', 'node_modules/%40sentry%2Fnextjs/build/cjs/index.server.js'],
    ['turbopack:/// 접두', 'turbopack:///[project]/node_modules/@sentry/nextjs/build/esm/index.server.js'],
    ['역슬래시 경로', ['node_modules', '@sentry', 'node', 'build', 'cjs', 'index.js'].join(BS)],
    ['대문자', 'node_modules/%40Sentry/Core/index.js'],
    ['@sentry-internal 스코프', 'node_modules/.pnpm/node_modules/@sentry-internal/browser-utils/build/esm/index.js'],
    ['Turbopack external 링크(.next/node_modules)', '.next/node_modules/@sentry/nextjs-0a1b2c3d/build/cjs/index.server.js'],
  ])('sg-2 pathHasSentry 양성 — %s → true', (_name, path) => {
    expect(pathHasSentry(path)).toBe(true);
  });

  it.each([
    ['pnpm peer 접미 @sentry+core(Next 코드)', 'node_modules/.pnpm/next%4016.4.6_%40sentry%2Bcore%4011.23.0_ab12/node_modules/next/dist/server/next-server.js'],
    ['peer 접미 날글자', '../../node_modules/.pnpm/next@16.4.6_@sentry+core@11.23.0/node_modules/next/dist/server/base-server.js'],
    ['이름만 sentry(@ 없음)', 'turbopack:///[project]/apps/web/src/observability/sentry-client.ts'],
    ['비슷한 스코프 @sentryx', 'node_modules/@sentryx/core/index.js'],
    ['깨진 % 꼴', 'node_modules/%ZZsentry/%4/x.js'],
    ['Next 소스(로컬 산출 꼴)', NEXT_SOURCE],
  ])('sg-3 pathHasSentry 음성 짝 — %s → false', (_name, path) => {
    expect(pathHasSentry(path)).toBe(false);
  });
});

// ── (i) 서버 맵 ────────────────────────────────────────────────────────

describe('server-bundle-guard — (i) .next/server 소스맵', () => {
  it('sg-4 깨끗한 .next — maps 4 · mapHits 0(매니페스트 .js 6은 맵 없이 지나간다 · .html · .rsc · .json은 코드가 아니다)', () => {
    const r = checkServerMaps(cleanNext());
    expect(r.maps, 'sg-4 maps').toBe(4);
    expect(r.mapHits, 'sg-4 mapHits').toBe(0);
    expect(r.hits, 'sg-4 hits').toEqual([]);
  });

  it('sg-5 평평한 맵 sources — 날 @sentry/ · %40sentry/ 각각 1 · 둘 다면 2(맵 단위) · hits = .next 기준 상대 경로', () => {
    const raw = checkServerMaps(cleanNext({ [`${CHUNK}.map`]: flatMap([NEXT_SOURCE, SENTRY_RAW]) }));
    expect(raw.mapHits, 'sg-5 날글자').toBe(1);
    expect(raw.hits, 'sg-5 hits 자리').toEqual([`${CHUNK}.map`]);
    const encoded = checkServerMaps(cleanNext({ [`${CHUNK}.map`]: flatMap([SENTRY_ENCODED]) }));
    expect(encoded.mapHits, 'sg-5 %40 꼴').toBe(1);
    const both = checkServerMaps(
      cleanNext({ [`${CHUNK}.map`]: flatMap([SENTRY_ENCODED, SENTRY_RAW]), [`${RUNTIME}.map`]: indexMap(flatMap([SENTRY_RAW])) }),
    );
    expect(both.mapHits, 'sg-5 두 맵').toBe(2);
    expect(both.maps, 'sg-5 maps 그대로').toBe(4);
  });

  it('sg-6 index map — sections 안 · 중첩 index map · sourceRoot 접두로만 생기는 바늘도 1', () => {
    const inSection = checkServerMaps(
      cleanNext({ [`${RUNTIME}.map`]: indexMap(flatMap(['turbopack:///[turbopack]/shared/runtime/runtime-utils.ts']), flatMap([SENTRY_ENCODED])) }),
    );
    expect(inSection.mapHits, 'sg-6 section').toBe(1);
    const nested = checkServerMaps(cleanNext({ [`${RUNTIME}.map`]: indexMap(indexMap(flatMap([SENTRY_RAW]))) }));
    expect(nested.mapHits, 'sg-6 중첩').toBe(1);
    const rooted = checkServerMaps(
      cleanNext({ [`${CHUNK}.map`]: flatMap(['core/build/esm/carrier.js'], { sourceRoot: '../../node_modules/%40sentry/' }) }),
    );
    expect(rooted.mapHits, 'sg-6 sourceRoot').toBe(1);
  });

  it('sg-7 collectMapSources — 평평 · index(재귀) 순서대로 · null 항목 건너뜀 · sourceRoot 접두', () => {
    expect(collectMapSources(flatMap(['a.ts', 'b.ts']))).toEqual(['a.ts', 'b.ts']);
    expect(collectMapSources({ version: 3, sources: ['x.ts', null], mappings: '' })).toEqual(['x.ts']);
    expect(collectMapSources(indexMap(flatMap(['a.ts']), indexMap(flatMap(['b.ts']))))).toEqual(['a.ts', 'b.ts']);
    expect(collectMapSources(flatMap(['c.ts'], { sourceRoot: 'src/' }))).toEqual(['src/c.ts']);
    expect(collectMapSources(indexMap())).toEqual([]);
  });

  it.each<[string, Record<string, FileContent>]>([
    ['청크 .js', { [`${CHUNK}.map`]: null }],
    ['page.js', { 'server/app/[lang]/page.js.map': null }],
    ['맵 없는 .mjs(매니페스트 이름이어도 .js만 면제)', { 'server/edge-manifest.mjs': 'export{}' }],
    ['맵 없는 .cjs', { 'server/chunks/extra.cjs': 'module.exports=1' }],
    ["이름에 manifest가 있지만 '-manifest.js'로 끝나지 않음", { 'server/chunks/manifest-loader.js': 'var m=1;' }],
  ])('sg-8 맵 없는 코드 파일 — %s → GuardError map-missing(판정 불가)', (_name, overrides) => {
    const next = cleanNext(overrides);
    expectGuardError(() => checkServerMaps(next), 'map-missing', 'sg-8');
  });

  it.each<[string, FileContent]>([
    ['JSON 아님', '{"version":3,'],
    ['sources도 sections도 없음', { version: 3, mappings: '' }],
    ['sources가 배열 아님', { version: 3, sources: 'a.ts' }],
    ['sources 항목이 숫자', { version: 3, sources: ['a.ts', 7] }],
    ['sections가 배열 아님', { version: 3, sections: {} }],
    ['map 없는 section(url 꼴)', { version: 3, sections: [{ offset: { line: 0, column: 0 }, url: 'x.js.map' }] }],
    ['맵이 배열', [1, 2]],
  ])('sg-9 맵 꼴 오류 — %s → GuardError map-invalid', (_name, map) => {
    const next = cleanNext({ [`${CHUNK}.map`]: map });
    expectGuardError(() => checkServerMaps(next), 'map-invalid', 'sg-9');
  });

  it('sg-10 자리 오류 — .next 없음 · server 없음 → next-missing / 맵이 있어야 하는 코드 파일 0(.json · .html만 · 매니페스트 .js만 · 그 위에 짝 없는 맵) → server-empty / 트리 안 디렉터리 링크 → not-regular', () => {
    const parent = tempDir();
    expectGuardError(() => checkServerMaps(join(parent, 'absent')), 'next-missing', 'sg-10 .next 없음');
    const noServer = writeFiles(tempDir(), { 'build-manifest.json': {} });
    expectGuardError(() => checkServerMaps(noServer), 'next-missing', 'sg-10 server 없음');
    const dataOnly = writeFiles(tempDir(), { 'server/pages-manifest.json': {}, 'server/app/ko.html': '<html></html>' });
    expectGuardError(() => checkServerMaps(dataOnly), 'server-empty', 'sg-10 코드 0');
    // 증거 0: 매니페스트 .js는 맵 없이 지나가는 데이터라 서버 코드로 세지 않는다(maps 0인 채 통과하지 않는다)
    const manifestOnly = cleanNext(WITHOUT_SERVER_CODE);
    expectGuardError(() => checkServerMaps(manifestOnly), 'server-empty', 'sg-10 매니페스트 .js만');
    // 코드 파일 없는 맵(짝 없는 맵)도 서버 코드가 아니다 — 맵 수가 아니라 맵이 있어야 하는 코드 파일 수로 본다
    const orphanMap = cleanNext({ ...WITHOUT_SERVER_CODE, [`${CHUNK}.map`]: flatMap([NEXT_SOURCE]) });
    expectGuardError(() => checkServerMaps(orphanMap), 'server-empty', 'sg-10 짝 없는 맵');
    const outside = writeFiles(tempDir(), { 'leak.js': 'var x=1;', 'leak.js.map': flatMap([SENTRY_RAW]) });
    const linked = cleanNext();
    linkDir(outside, join(linked, 'server', 'chunks', 'linked'));
    expectGuardError(() => checkServerMaps(linked), 'not-regular', 'sg-10 링크');
  });

  it.each<[string, () => string]>([
    [
      '빈 평평 맵 하나(코드 본문의 SDK 표지는 (i)이 보지 않는다)',
      () => writeFiles(tempDir(), { 'server/chunks/x.js': LEAK_SNIPPET, 'server/chunks/x.js.map': { version: 3, sources: [] } }),
    ],
    ['빈 index map 하나(sources · sections 모두 빈 배열)', () => writeFiles(tempDir(), { 'server/app/page.js': 'module.exports=1;', 'server/app/page.js.map': indexMap() })],
    ['null 항목뿐', () => writeFiles(tempDir(), { 'server/app/page.js': 'module.exports=1;', 'server/app/page.js.map': flatMap([null, null]) })],
    ['빈 문자열 항목뿐(sourceRoot 없음)', () => writeFiles(tempDir(), { 'server/app/page.js': 'module.exports=1;', 'server/app/page.js.map': flatMap(['', '']) })],
    ['깨끗한 .next의 맵 넷을 모두 비움(코드 파일 · 매니페스트 .js · 데이터 파일 그대로)', () => cleanNext(EMPTY_SOURCES)],
  ])('sg-33 증거 0 — %s → GuardError map-sources-empty(모든 맵의 sources 합 0 · 판정 불가)', (_name, build) => {
    const next = build();
    expectGuardError(() => checkServerMaps(next), 'map-sources-empty', 'sg-33');
  });

  it('sg-34 바닥은 트리 전체 합 · 경로 하나면 충분 — 빈 맵 셋 + 넷째 맵의 경로 1(빈 문자열 · null 곁들임) → 통과 · maps 4 · mapHits 0', () => {
    const r = checkServerMaps(cleanNext({ ...EMPTY_SOURCES, [`${RUNTIME}.map`]: indexMap(flatMap(['', null]), flatMap([NEXT_SOURCE])) }));
    expect(r.maps, 'sg-34 maps').toBe(4);
    expect(r.mapHits, 'sg-34 mapHits').toBe(0);
    expect(r.hits, 'sg-34 hits').toEqual([]);
  });
});

// ── (ii) esbuild metafile ──────────────────────────────────────────────

describe('server-bundle-guard — (ii) OpenNext esbuild metafile', () => {
  it('sg-11 깨끗한 metafile — inputs 3 · metaHits 0(jose · next pnpm 경로 · .next 청크 · node: external)', () => {
    const r = checkMetafile(writeMetafile(cleanMetafile()));
    expect(r.inputs, 'sg-11 inputs').toBe(3);
    expect(r.metaHits, 'sg-11 metaHits').toBe(0);
    expect(r.hits, 'sg-11 hits').toEqual([]);
  });

  it('sg-12 inputs에 Sentry — pnpm 경로(outputs.inputs에도 같은 키 → 서로 다른 경로 1) · .next/node_modules 링크 · @sentry-internal', () => {
    const pnpm = checkMetafile(writeMetafile(cleanMetafile({ inputs: { [SENTRY_PNPM_INPUT]: { bytes: 10, imports: [] } } })));
    expect(pnpm.inputs, 'sg-12 inputs 4').toBe(4);
    expect(pnpm.metaHits, 'sg-12 pnpm 경로 = 1(중복 제거)').toBe(1);
    expect(pnpm.hits, 'sg-12 hits').toEqual([SENTRY_PNPM_INPUT]);
    const linked = '.open-next/server-functions/default/apps/web/.next/node_modules/@sentry/nextjs-0a1b2c3d/build/cjs/index.server.js';
    expect(checkMetafile(writeMetafile(cleanMetafile({ inputs: { [linked]: { bytes: 1, imports: [] } } }))).metaHits, 'sg-12 링크').toBe(1);
    const internal = '../../node_modules/.pnpm/@sentry-internal+replay@11.23.0/node_modules/@sentry-internal/replay/build/npm/esm/index.js';
    expect(checkMetafile(writeMetafile(cleanMetafile({ inputs: { [internal]: { bytes: 1, imports: [] } } }))).metaHits, 'sg-12 internal').toBe(1);
  });

  it('sg-13 import 경로(external 포함) — inputs[].imports · outputs[].imports · outputs[].inputs 키 각각 1', () => {
    const external: MetaImport = { path: '@sentry/nextjs', kind: 'require-call', external: true };
    const viaInputImport = cleanMetafile();
    must(viaInputImport.inputs[CHUNK_INPUT], 'sg-13').imports.push(external);
    expect(checkMetafile(writeMetafile(viaInputImport)).metaHits, 'sg-13 inputs[].imports').toBe(1);
    const viaOutputImport = cleanMetafile();
    must(viaOutputImport.outputs['handler.mjs'], 'sg-13').imports.push(external);
    expect(checkMetafile(writeMetafile(viaOutputImport)).metaHits, 'sg-13 outputs[].imports').toBe(1);
    const viaOutputInput = cleanMetafile();
    must(viaOutputInput.outputs['handler.mjs'], 'sg-13').inputs[SENTRY_PNPM_INPUT] = { bytesInOutput: 10 };
    expect(checkMetafile(writeMetafile(viaOutputInput)).metaHits, 'sg-13 outputs[].inputs').toBe(1);
  });

  it('sg-14 음성 짝 — peer 접미 @sentry+core 경로 · original만 @sentry/nextjs(path = 빈 shim) → 0', () => {
    const peer = '../../node_modules/.pnpm/next@16.4.6_@sentry+core@11.23.0/node_modules/next/dist/server/base-server.js';
    const meta = cleanMetafile({ inputs: { [peer]: { bytes: 1, imports: [] } } });
    must(meta.inputs[CHUNK_INPUT], 'sg-14').imports.push({
      path: '.open-next/cloudflare-templates/shims/empty.js',
      kind: 'require-call',
      original: '@sentry/nextjs',
    });
    const r = checkMetafile(writeMetafile(meta));
    expect(r.inputs, 'sg-14 inputs').toBe(4);
    expect(r.metaHits, 'sg-14 metaHits').toBe(0);
  });

  it.each<[string, unknown]>([
    ['JSON 아님', '{"inputs":'],
    ['inputs 없음', { outputs: {} }],
    ['inputs가 배열', { inputs: [] }],
    ['inputs 빈 객체', { inputs: {}, outputs: {} }],
    ['imports가 배열 아님', { inputs: { 'a.js': { bytes: 1, imports: {} } } }],
    ['import에 문자열 path 없음', { inputs: { 'a.js': { bytes: 1, imports: [{ kind: 'import-statement' }] } } }],
    ['outputs가 배열', { inputs: { 'a.js': { bytes: 1, imports: [] } }, outputs: [] }],
    ['output.inputs가 배열', { inputs: { 'a.js': { bytes: 1, imports: [] } }, outputs: { 'h.mjs': { inputs: [], imports: [] } } }],
  ])('sg-15 metafile 꼴 오류 — %s → GuardError metafile-invalid', (_name, meta) => {
    const file = writeMetafile(meta);
    expectGuardError(() => checkMetafile(file), 'metafile-invalid', 'sg-15');
  });

  it('sg-16 metafile 자리 — 없음 · 디렉터리 → metafile-missing', () => {
    const dir = tempDir();
    expectGuardError(() => checkMetafile(join(dir, 'absent.meta.json')), 'metafile-missing', 'sg-16 없음');
    expectGuardError(() => checkMetafile(dir), 'metafile-missing', 'sg-16 디렉터리');
  });
});

// ── (iii) Worker 표지 · 인라인 데이터 ────────────────────────────────────

describe('server-bundle-guard — (iii) Worker 텍스트 표지', () => {
  it('sg-17 findInlineDataSpans — 세 따옴표 꼴의 JSON 객체 · 배열 리터럴 구간만(일반 문자열 · 깨진 JSON · 치환 있는 템플릿 0)', () => {
    const escapedDq = dq(JSON_WITH_MARKERS.split(DQ).join(BS + DQ));
    const parts = [
      'var a=',
      sq(JSON_WITH_MARKERS),
      ',b=',
      escapedDq,
      ',c=',
      bt(JSON_WITH_MARKERS),
      ',d=',
      dq('plain __SENTRY__'),
      ',e=',
      sq('[1,2'),
      ',f=',
      sq(' [1, 2] '),
      ',g=',
      bt('{"k":"${v}"}'),
      ';',
    ];
    const text = parts.join('');
    const spanOf = (literal: string): Span => {
      const at = text.indexOf(literal);
      return [at, at + literal.length];
    };
    expect(findInlineDataSpans(text)).toEqual([spanOf(sq(JSON_WITH_MARKERS)), spanOf(escapedDq), spanOf(bt(JSON_WITH_MARKERS)), spanOf(sq(' [1, 2] '))]);
  });

  it('sg-18 코드 안 SDK 표지 — __SENTRY__ 2 · sentry.javascript. 2(일반 문자열 1 · 치환 있는 템플릿 1) → total 4 / 음성 짝: 대소문자가 다른 꼴 → 0', () => {
    const text = `${LEAK_SNIPPET}var t=${bt('sentry.javascript.${n}')};`;
    expect(scanWorkerText(text)).toEqual({ total: 4, counts: { 'sentry.javascript.': 2, __SENTRY__: 2 } });
    expect(scanWorkerText(`var a=${dq('__sentry__')},b=${dq('Sentry.JavaScript.x')},__Sentry__=1;`).total, 'sg-18 표지는 글자 그대로 맞춘다').toBe(0);
  });

  it('sg-19 음성 짝(설계 sg 세부) — 인라인 설정 문자열 안의 @sentry/nextjs 로더 경로 · __SENTRY_SERVER_MODULES__ · 인라인 매니페스트 → 0', () => {
    expect(CLEAN_WORKER.includes('@sentry/nextjs/'), 'sg-19 픽스처에 로더 경로가 있다(문자열 훑기라면 걸린다)').toBe(true);
    expect(CLEAN_WORKER.includes('__SENTRY_SERVER_MODULES__'), 'sg-19 픽스처에 서버 값 이름이 있다').toBe(true);
    expect(scanWorkerText(CLEAN_WORKER)).toEqual({ total: 0, counts: { 'sentry.javascript.': 0, __SENTRY__: 0 } });
  });

  it.each([
    ["'…' — define 꼴 JSON.parse 인자", `var cfg=JSON.parse(${sq(JSON_WITH_MARKERS)});`],
    ['"…" — 이스케이프된 따옴표', `var cfg=JSON.parse(${dq(JSON_WITH_MARKERS.split(DQ).join(BS + DQ))});`],
    ['`…` — 치환 없는 템플릿', `var cfg=JSON.parse(${bt(JSON_WITH_MARKERS)});`],
    ["'…' — 안에 이스케이프된 ' 와 JSON 역슬래시(JS 리터럴에서 넷)", `return ${sq(`{"k":"it${BS}${SQ}s ${BS.repeat(4)} __SENTRY__","m":["sentry.javascript.x"]}`)};`],
    ['"…" — 따옴표를 역슬래시-u · 역슬래시-x 꼴로', `return ${dq(`{${BS}u0022k${BS}u0022:${BS}x22__SENTRY__${BS}x22}`)};`],
    ['인라인 매니페스트 꼴(if … return)', `if(path.endsWith("/x-manifest.json")){return ${sq(`[${JSON_WITH_MARKERS}]`)}}`],
  ])('sg-20 인라인 데이터 빼기 — %s → 0 / 양성 짝: 뒤에 코드 표지 하나 → 정확히 1', (_name, snippet) => {
    expect(scanWorkerText(snippet).total, 'sg-20 인라인 데이터 안 표지는 세지 않는다').toBe(0);
    expect(scanWorkerText(`${snippet}globalThis.__SENTRY__;`).total, 'sg-20 코드 표지는 센다').toBe(1);
  });

  it.each([
    ['일반 문자열', `var n=${dq('sentry.javascript.nextjs')};`],
    ['잘린 JSON', `var x=${sq('{"k":"__SENTRY__"')};`],
    ['JSON 문자열 스칼라', `var x=${sq('"__SENTRY__"')};`],
    ['치환 있는 템플릿', `var x=${bt('{"k":"${v}","m":"__SENTRY__"}')};`],
    ['옛 8진 이스케이프가 든 문자열', `var x=${sq(`{"k":"${BS}1 __SENTRY__"}`)};`],
    ['정규식 리터럴', 'var r=/__SENTRY__/g;'],
    ['줄 주석', `// __SENTRY__${LF}var a=1;`],
    ['블록 주석', '/* sentry.javascript.x */var a=1;'],
    ['객체 키', 'var o={__SENTRY__:1};'],
  ])('sg-21 판정은 덜 빼는 쪽 — %s 안의 표지 → 1', (_name, snippet) => {
    expect(scanWorkerText(snippet).total).toBe(1);
  });

  it.each([
    ['따옴표 · 백틱이 든 정규식', `var r=/["'${BT}]/g;var c=${sq(JSON_WITH_MARKERS)};`],
    ['문자 클래스 안 / 와 따옴표', `var r=/[/]"/;var c=${sq(JSON_WITH_MARKERS)};`],
    ['식별자 뒤 나눗셈', `var h=a/2,c=${sq(JSON_WITH_MARKERS)},t=b/4;`],
    ['괄호 뒤 나눗셈', `var h=(a)/2,c=${sq(JSON_WITH_MARKERS)},t=(b)/4;`],
    ['여러 줄 블록 주석 안 아포스트로피(한 줄짜리는 정규식 꼴과 겹친다)', `/* x${LF} it's */var c=${sq(JSON_WITH_MARKERS)};`],
    ['줄 주석 안 백틱', `// see ${BT}x${LF}var c=${sq(JSON_WITH_MARKERS)};${LF}var d=1;`],
    ['치환 안 중첩 중괄호 뒤 JSON 리터럴', `var s=${bt(`a\${(()=>{return 1})()+${sq(JSON_WITH_MARKERS)}}b`)};`],
    ['return 뒤 정규식', `function f(){return /'/.test(x)}var c=${sq(JSON_WITH_MARKERS)};`],
    ['후위 ++ 뒤 나눗셈', `var i=j++/2,c=${sq(JSON_WITH_MARKERS)},k=m/2;`],
  ])('sg-22 훑기 정렬 — %s 뒤의 JSON 리터럴은 빠지고 끝의 코드 표지 하나만 센다', (_name, snippet) => {
    expect(scanWorkerText(`${snippet}globalThis.__SENTRY__;`).total).toBe(1);
  });

  it('sg-23 checkWorker — .js · .mjs · .cjs만 재귀로 읽는다(.map · .txt · .wasm · .json 안 표지 0) · hits = (파일, 표지, 수)', () => {
    const dir = writeFiles(tempDir(), {
      'worker.js': CLEAN_WORKER,
      'chunks/a.mjs': 'globalThis.__SENTRY__;',
      'chunks/b.cjs': `module.exports=${dq('sentry.javascript.node')};`,
      'worker.js.map': JSON.stringify(flatMap([SENTRY_RAW], { names: ['__SENTRY__'] })),
      'notes.txt': '__SENTRY__ sentry.javascript.',
      'module.wasm': '__SENTRY__',
      'data.json': '{"k":"__SENTRY__"}',
    });
    const r = checkWorker(dir);
    expect(r.files, 'sg-23 files').toBe(3);
    expect(r.markerHits, 'sg-23 markerHits').toBe(2);
    expect(r.hits, 'sg-23 hits').toEqual([
      { file: 'chunks/a.mjs', marker: '__SENTRY__', count: 1 },
      { file: 'chunks/b.cjs', marker: 'sentry.javascript.', count: 1 },
    ]);
  });

  it('sg-24 Worker 자리 — 없음 → worker-missing / 코드 파일 0 → worker-empty / 트리 안 링크 → not-regular', () => {
    expectGuardError(() => checkWorker(join(tempDir(), 'absent')), 'worker-missing', 'sg-24 없음');
    const noCode = writeFiles(tempDir(), { 'worker.js.map': '{}', 'README.txt': 'x' });
    expectGuardError(() => checkWorker(noCode), 'worker-empty', 'sg-24 코드 0');
    const linked = cleanWorkerDir();
    linkDir(writeFiles(tempDir(), { 'x.js': 'var a=1;' }), join(linked, 'chunks'));
    expectGuardError(() => checkWorker(linked), 'not-regular', 'sg-24 링크');
  });
});

// ── CLI ────────────────────────────────────────────────────────────────

type CliPaths = { parent: string; next: string; leakNext: string; meta: string; worker: string; leak: string };

/** CLI 사례의 기본 자리(깨끗한 세 층 + 걸리는 .next · Worker) */
function cliPaths(): CliPaths {
  return {
    parent: tempDir(),
    next: cleanNext(),
    leakNext: cleanNext({ [`${CHUNK}.map`]: flatMap([SENTRY_ENCODED]) }),
    meta: writeMetafile(cleanMetafile()),
    worker: cleanWorkerDir(),
    leak: cleanWorkerDir({ 'worker.js': LEAK_SNIPPET }),
  };
}

describe('server-bundle-guard — CLI', () => {
  it(
    'sg-25 세 층 깨끗 → exit 0 · result=pass · 수 정확 · stderr 빈 값',
    () => {
      const run = runCli(argsOf(cleanNext(), writeMetafile(cleanMetafile()), cleanWorkerDir()));
      expect(run.status, 'sg-25 exit').toBe(0);
      expect(run.stderr, 'sg-25 stderr').toBe('');
      expect(summaryOf(run.stdout, 'sg-25')).toEqual({ maps: 4, mapHits: 0, metaInputs: 3, metaHits: 0, workerFiles: 1, markerHits: 0, result: 'pass' });
    },
    caseTimeout(1),
  );

  it(
    'sg-26 층마다 따로 걸림 → exit 1 · result=fail · 그 층 수만 > 0 · stderr hit 줄이 그 층 · 자리',
    () => {
      const p = cliPaths();

      const maps = runCli(argsOf(p.leakNext, p.meta, p.worker));
      expect(maps.status, 'sg-26 maps exit').toBe(1);
      expect(summaryOf(maps.stdout, 'sg-26 maps')).toMatchObject({ mapHits: 1, metaHits: 0, markerHits: 0, result: 'fail' });
      expect(stderrLines(maps.stderr, 'sg-26 maps')).toEqual([`server-bundle-guard: hit maps ${CHUNK}.map`]);

      const metaLeak = writeMetafile(cleanMetafile({ inputs: { [SENTRY_PNPM_INPUT]: { bytes: 10, imports: [] } } }));
      const metafile = runCli(argsOf(p.next, metaLeak, p.worker));
      expect(metafile.status, 'sg-26 metafile exit').toBe(1);
      expect(summaryOf(metafile.stdout, 'sg-26 metafile')).toMatchObject({ mapHits: 0, metaHits: 1, markerHits: 0, result: 'fail' });
      expect(stderrLines(metafile.stderr, 'sg-26 metafile')).toEqual([`server-bundle-guard: hit metafile ${SENTRY_PNPM_INPUT}`]);

      const workerLeak = runCli(argsOf(p.next, p.meta, cleanWorkerDir({ 'worker.js': `${CLEAN_WORKER}${LF}${LEAK_SNIPPET}` })));
      expect(workerLeak.status, 'sg-26 worker exit').toBe(1);
      expect(summaryOf(workerLeak.stdout, 'sg-26 worker')).toMatchObject({ mapHits: 0, metaHits: 0, workerFiles: 1, markerHits: 3, result: 'fail' });
      expect(stderrLines(workerLeak.stderr, 'sg-26 worker')).toEqual([
        'server-bundle-guard: hit worker worker.js marker=sentry.javascript. count=1',
        'server-bundle-guard: hit worker worker.js marker=__SENTRY__ count=2',
      ]);
    },
    caseTimeout(3),
  );

  it(
    'sg-27 hit 줄은 20개까지 — 표지 든 파일 25 → stderr 20줄(모두 hit 꼴) · 요약 수는 전체',
    () => {
      const files = Object.fromEntries(Array.from({ length: 25 }, (_, k) => [`chunks/c${String(k).padStart(2, '0')}.js`, 'globalThis.__SENTRY__;']));
      const run = runCli(argsOf(cleanNext(), writeMetafile(cleanMetafile()), cleanWorkerDir(files)));
      expect(run.status, 'sg-27 exit').toBe(1);
      expect(summaryOf(run.stdout, 'sg-27')).toMatchObject({ workerFiles: 26, markerHits: 25, result: 'fail' });
      const lines = stderrLines(run.stderr, 'sg-27');
      expect(lines.length, 'sg-27 hit 줄 수').toBe(20);
      expect(lines.every((line) => HIT_RE.test(line)), 'sg-27 hit 꼴').toBe(true);
    },
    caseTimeout(1),
  );

  it.each<[string, (p: CliPaths) => string[]]>([
    ['인자 없음', () => []],
    ['--worker 누락', (p) => ['--next', p.next, '--metafile', p.meta]],
    ['끝 인자 값 없음', (p) => ['--next', p.next, '--metafile', p.meta, '--worker']],
    ["값이 '--'로 시작(그 값을 경로로 받으면 next-missing이 된다)", (p) => ['--next', '--worker', '--metafile', p.meta, '--worker', p.worker]],
    ['빈 값', (p) => ['--next', '', '--metafile', p.meta, '--worker', p.worker]],
    ['모르는 인자', (p) => [...argsOf(p.next, p.meta, p.worker), '--limit', '1']],
    ['중복 인자', (p) => [...argsOf(p.next, p.meta, p.worker), '--next', p.next]],
    ['위치 인자', (p) => [p.next, p.meta, p.worker]],
  ])(
    'sg-28 사용 오류 — %s → exit 2 · stdout 빈 값 · stderr `error usage`',
    (_name, argv) => {
      expectError(runCli(argv(cliPaths())), 'usage', 'sg-28');
    },
    caseTimeout(1),
  );

  it.each<[string, string, (p: CliPaths) => string[]]>([
    ['맵 없는 청크(Worker 표지와 함께 — 오류가 걸림보다 앞선다)', 'map-missing', (p) => argsOf(cleanNext({ [`${CHUNK}.map`]: null }), p.meta, p.leak)],
    ['.next 없음', 'next-missing', (p) => argsOf(join(p.parent, 'absent'), p.meta, p.worker)],
    ['매니페스트 .js만(맵이 있어야 하는 코드 파일 0 — 증거 0으로 통과하지 않는다)', 'server-empty', (p) => argsOf(cleanNext(WITHOUT_SERVER_CODE), p.meta, p.worker)],
    ['모든 맵의 sources 합 0(빈 평평 맵 · 빈 index map — 증거 0으로 통과하지 않는다)', 'map-sources-empty', (p) => argsOf(cleanNext(EMPTY_SOURCES), p.meta, p.worker)],
    ['metafile 깨짐', 'metafile-invalid', (p) => argsOf(p.next, writeMetafile('{'), p.worker)],
    ['metafile 없음', 'metafile-missing', (p) => argsOf(p.next, join(p.parent, 'absent.json'), p.worker)],
    ['맵 걸림 + Worker 코드 0(뒤 층 오류도 앞 층 걸림보다 앞선다)', 'worker-empty', (p) => argsOf(p.leakNext, p.meta, writeFiles(tempDir(), { 'a.txt': 'x' }))],
    ['Worker 없음', 'worker-missing', (p) => argsOf(p.next, p.meta, join(p.parent, 'absent'))],
  ])(
    'sg-29 판정 불가 — %s → exit 2 · stderr `error %s`',
    (_name, code, argv) => {
      expectError(runCli(argv(cliPaths())), code, 'sg-29');
    },
    caseTimeout(1),
  );

  it(
    'sg-30 출력 위생 — 통과 · 걸림 모두 stdout 한 줄 인쇄 가능 ASCII · 비ASCII 파일 이름의 hit 줄도 ASCII(? 치환)',
    () => {
      const printable = (s: string): boolean => [...s].every((ch) => ch >= ' ' && ch <= '~');
      const pass = runCli(argsOf(cleanNext(), writeMetafile(cleanMetafile()), cleanWorkerDir()));
      expect(printable(pass.stdout.slice(0, -1)), 'sg-30 pass stdout ASCII').toBe(true);
      const fail = runCli(argsOf(cleanNext(), writeMetafile(cleanMetafile()), cleanWorkerDir({ '청크-한글.js': 'globalThis.__SENTRY__;' })));
      expect(fail.status, 'sg-30 fail exit').toBe(1);
      expect(printable(fail.stdout.slice(0, -1)), 'sg-30 fail stdout ASCII').toBe(true);
      expect(stderrLines(fail.stderr, 'sg-30'), 'sg-30 hit 줄(비ASCII 글자 하나 = ?)').toEqual([
        'server-bundle-guard: hit worker ??-??.js marker=__SENTRY__ count=1',
      ]);
    },
    caseTimeout(2),
  );

  it(
    'sg-31 import 무실행 — 자식 import → stdout · stderr 빈 값 · exit 0 / 직접 실행은 요약 줄',
    () => {
      const child = spawnSync(process.execPath, ['--input-type=module', '-e', `await import(${JSON.stringify(pathToFileURL(SCRIPT).href)});`], {
        cwd: tempDir(),
        env: childEnv(tempDir()) as NodeJS.ProcessEnv,
        encoding: 'utf8',
        stdio: ['ignore', 'pipe', 'pipe'],
        timeout: CHILD_TIMEOUT_MS,
      });
      expect(child.status, 'sg-31 import exit').toBe(0);
      expect(child.stdout, 'sg-31 import stdout').toBe('');
      expect(child.stderr, 'sg-31 import stderr').toBe('');
      const direct = runCli(argsOf(cleanNext(), writeMetafile(cleanMetafile()), cleanWorkerDir()));
      expect(direct.status, 'sg-31 직접 실행 exit').toBe(0);
      expect(summaryOf(direct.stdout, 'sg-31 직접 실행').result).toBe('pass');
    },
    caseTimeout(2),
  );

  it('sg-32 자식 env 도우미(순수 · 자식 0) — 허용 이름 + 격리 HOME 무리만 · 카나리 · NODE_OPTIONS · OneDrive 0 · 부모에 없는 허용 이름은 싣지 않는다', () => {
    const canary = `JT_CANARY_${Math.random().toString(36).slice(2, 10).toUpperCase()}`;
    const parent: Record<string, string> = {
      PATH: 'path-value',
      SystemRoot: 'system-root-value',
      HOME: 'real-home',
      APPDATA: 'real-appdata',
      NODE_OPTIONS: '--require x',
      OneDrive: 'real-onedrive',
      [canary]: 'canary-value',
    };
    const env = childEnv('iso-home', parent);
    expect(Object.keys(env).sort(), 'sg-32 키 집합').toEqual(
      ['APPDATA', 'HOME', 'LOCALAPPDATA', 'PATH', 'SystemRoot', 'TEMP', 'TMP', 'TMPDIR', 'USERPROFILE'].sort(),
    );
    expect(
      ['HOME', 'USERPROFILE', 'APPDATA', 'LOCALAPPDATA', 'TEMP', 'TMP', 'TMPDIR'].every((name) => env[name] === 'iso-home'),
      'sg-32 HOME 무리 = 격리 값',
    ).toBe(true);
    expect(env.PATH === 'path-value' && env.SystemRoot === 'system-root-value', 'sg-32 허용 이름은 부모 값 그대로').toBe(true);
    expect(Object.hasOwn(env, canary), 'sg-32 카나리 0').toBe(false);
    expect(Object.hasOwn(childEnv('iso-home', { HOME: 'h' }), 'PATH'), 'sg-32 부모에 없는 PATH는 싣지 않는다').toBe(false);
  });
});
