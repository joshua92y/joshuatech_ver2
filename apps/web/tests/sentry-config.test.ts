// apps/web/tests/sentry-config.test.ts — T100(US7 · 시험 먼저 · vitest node) sn-5. 짝 구현 = apps/web/next.config.ts
//   (기본 설정 팩터리 createBaseConfig · Sentry 빌드 옵션 팩터리 createSentryBuildOptions · 기본 내보내기 = withSentryConfig 래핑 + 되돌리기).
//
// 정본: specs/003-platform-foundation/design/t100-design.md — D7(래퍼 옵션 표 · Worker 바이트를 바꾸는 길 일곱 · 되돌리기) · C-4 · C-5(보정 —
//   리터럴이 아니라 「기본 설정 값으로 되돌리기」 · 대입 꼴) · §5 sn-5 세부 · U-7 (a)(2026-12-17 사용자). 근거 원문 = @sentry/nextjs 11.23.0
//   build/cjs/config/withSentryConfig/*(getFinalConfigObject · getFinalConfigObjectBundlerUtils · buildTime · release · tunnel) · turbopack/*.
// 무엇을 고정하나: 래핑 결과에서 서버에 닿는 것이 기본 설정과 같다 — serverExternalPackages = 기본 설정 값(래퍼가 22개를 덧붙인다) ·
//   experimental = 기본 설정 값(래퍼가 clientTraceMetadata를 더한다 — 지금 기본 설정에는 없다) · headers · rewrites · webpack 0 ·
//   turbopack.rules = 클라이언트 값 주입 규칙 하나(서버 값 규칙 **/instrumentation.*은 지운다 — 파일이 없어 컴파일 효과 0 · 설정 직렬화만 키운다) ·
//   빌드 뒤 훅 = 함수 · compiler.define = bundleSizeOptimizations 값 · productionBrowserSourceMaps = true. 그리고 토큰 유무가 래핑 결과를 바꾸지
//   않는다(함수는 형만 비교) · 같은 팩터리를 두 번 불러도 같다(입력 · 옵션 변경 누수 0).
// 번들러 갈래: 래퍼는 process.env.TURBOPACK(또는 argv --turbo)로만 정한다 — next build · next typegen이 'auto'를 넣는다. 그래서 사례마다
//   TURBOPACK='auto'를 넣고 끝나면 되돌린다. 대조 사례(TURBOPACK 없음 = webpack 갈래)는 turbopack 규칙 · 훅이 0이고, webpack.disableSentryConfig로
//   Sentry webpack 함수도 0임을 본다(리뷰 r2 — 켜 두면 서버 컴파일에 서버 SDK import 주입 로더가 붙는다). 실제 빌드의 갈래는 VD-T100-2
//   (산출 required-server-files.json의 turbopack.rules).
// 격리: 사례마다 env 이름 목록(아래 ENV_NAMES)을 저장 → 지움 → 사례 값만 넣음 → 되돌림. 경고 표지 env(__SENTRY_*_SHOWN__)도 되돌린다.
//   cwd = apps/web(래퍼가 cwd에서 next 판 · app 디렉터리 · instrumentation-client를 읽는다 — 먼저 단언한다) · 네트워크 0(전역 fetch 대역이 부름을 센다) ·
//   git 실행 0(PATH 맨 앞 임시 디렉터리의 가짜 git이 불리면 표지 파일을 남긴다 — 양성 짝으로 그 탐침이 실제로 잡는지 먼저 본다).
//   토큰은 실행 중에 만든 꼴만 맞는 가짜다(자격 0 · 출력 0).
// 빨강(구현 전): next.config.ts에 createSentryBuildOptions 내보내기 · 래핑 없음 → 단언 실패.
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 id · 키 이름 · 규칙만이다.
// 리뷰 r3(2026-12-21): sn-6 = 빌드 뒤 훅의 행동 시험. 옵션 값만 보는 단언(sn-5c)으로는 토큰 관문의 틈(토큰 env + 릴리스 이름 없음 →
//   번들러 플러그인이 authToken ?? env로 토큰을 되찾아 set-commits · 업로드)이 드러나지 않았다. 그래서 실제 next.config.ts가 만든 훅을 자식 node
//   프로세스(tests/fixtures/sentry-hook-runner.mjs)에서 Next 꼴 인자로 부른다 — Sentry CLI SDK는 기록 대역(sentry-cli-stand-in.cjs) · 네트워크 ·
//   자식 프로세스는 막힘 · env는 허용 목록 · HOME 류는 픽스처. 판정: 토큰 × 릴리스 이름 네 조합의 CLI 부름(순서까지) · 클라이언트 맵 ·
//   sourceMappingURL 주석 삭제 · 업로드에 내놓인 파일이 cwd와 무관(Next의 distDir 기준)한지.
// 리뷰 r4(2026-12-21): C1 공백만 토큰 = 없는 토큰(sn-5c · sn-6a — 다듬은 값을 넘긴다) · C2 distDir 이름이 .next가 아닌 빌드(sn-6b — 실행기가
//   distDir 이름을 받는다 · 낡은 .next 미끼는 올리지도 지우지도 않는다) · C3 업로드 실패(sn-6c — 기록 대역이 upload에서 던진다).
//   C5 쓰기 경계: sn-6은 파일을 지우는 저장소 코드(실제 빌드 뒤 훅)를 자식에서 돌리므로 자식을 Node 권한 모델로 띄운다 — --permission ·
//   읽기는 어디나(--allow-fs-read=*) · 쓰기는 실행마다 만든 작업 폴더(픽스처 프로젝트 · 픽스처 홈 · 픽스처 TEMP를 담은 곳 — 실제 경로)
//   안에서만(--allow-fs-write) · 자식 프로세스 생성 0. env에서 오지 않은 경로로 밖을 쓰거나 지우는 변이 · 이후 SDK 판도 런타임이 막는다.
//   경계가 실제로 켜졌는지는 실행마다 탐침으로 본다(작업 폴더 밖 형제 폴더 — 부모는 그곳에 대조 파일을 쓸 수 있고, 자식의 쓰기 · 디렉터리
//   만들기 · 지우기는 ERR_ACCESS_DENIED). 이 경계가 vitest 안에서 실제 홈 목록을 앞뒤로 대조하는 방식을 대신한다(시험 파일이 나란히 돌면
//   다른 시험 · 도구가 홈을 건드려 잡음이 된다). 지키는 저장소 규칙 = CLAUDE.md 「Test harnesses reach the real operator home and environment」.

import { execSync, spawnSync } from 'node:child_process';
import { randomBytes } from 'node:crypto';
import { chmodSync, existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, realpathSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { delimiter, dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

import { describe, expect, it } from 'vitest';

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL('..', import.meta.url));

/** 사례마다 저장 · 지움 · 되돌림하는 env 이름(래퍼 · 번들러 플러그인이 읽는 것 · 경고 표지 · 탐침) */
const ENV_NAMES = [
  'TURBOPACK',
  'GITHUB_SHA',
  'SENTRY_AUTH_TOKEN',
  'SENTRY_ORG',
  'SENTRY_PROJECT',
  'SENTRY_RELEASE',
  'CI',
  'VERCEL',
  'VERCEL_ENV',
  'NEXT_PUBLIC_SENTRY_DSN',
  'SENTRY_SUPPRESS_INSTRUMENTATION_FILE_WARNING',
  '__SENTRY_MISSING_INSTRUMENTATION_FILE_WARNING_SHOWN__',
  '__SENTRY_UNSUPPORTED_TURBOPACK_WARNING_SHOWN__',
  'JT_GIT_PROBE',
  'PATH',
] as const;

/** Next가 기본 내보내기 함수를 부를 때의 첫 인자(next build) */
const PHASE_PRODUCTION_BUILD = 'phase-production-build';

/** 래핑 결과의 최상위 키(정확 — 11.24+가 키를 더하면 여기서 드러난다) */
const WRAPPED_KEYS = ['compiler', 'env', 'images', 'poweredByHeader', 'productionBrowserSourceMaps', 'serverExternalPackages', 'turbopack', 'typescript'];

/** 래퍼가 env에 넣는 빌드 값(데이터 — Worker에는 설정 직렬화로만 실린다 · D7 ⑤) */
const WRAPPED_ENV_KEYS = ['_sentryHasPagesRouter', '_sentryRelease', '_sentryRewriteFramesAssetPrefixPath', '_sentryRewriteFramesDistDir'];

/** bundleSizeOptimizations → compiler.define(@sentry/nextjs 11.23.0 webpack.js getTreeshakeDefines — 압축 워커 제외는 useCompression false와 짝) */
const TREESHAKE_DEFINES = { __SENTRY_DEBUG__: false, __RRWEB_EXCLUDE_IFRAME__: true, __RRWEB_EXCLUDE_SHADOW_DOM__: true, __SENTRY_EXCLUDE_REPLAY_WORKER__: true };

/** bundleSizeOptimizations(정확) */
const BUNDLE_SIZE_OPTIMIZATIONS = { excludeDebugStatements: true, excludeReplayIframe: true, excludeReplayShadowDom: true, excludeReplayWorker: true };

/** Sentry 빌드 옵션 키(정확) */
const SENTRY_OPTION_KEYS = [
  'authToken',
  'buildTimeInstrumentation',
  'bundleSizeOptimizations',
  'org',
  'project',
  'release',
  'routeManifestInjection',
  'sentryUrl',
  'silent',
  'sourcemaps',
  'telemetry',
  'webpack',
  'widenClientFileUpload',
];

/**
 * webpack 갈래(next build --webpack · TURBOPACK 없음)의 Sentry webpack 설정 전부 끔 — 켜 두면 서버 컴파일에 wrappingLoader(route · page · layout ·
 * middleware에 서버 SDK import 주입) · 서버 맵 업로드 플러그인 · __SENTRY_SERVER_MODULES__ define이 붙는다(@sentry/nextjs 11.23.0 webpack.js:113–169 ·
 * :183–215 · getFinalConfigObjectBundlerUtils.js:160 — 리뷰 r2).
 */
const WEBPACK_OPTIONS = { disableSentryConfig: true };

/**
 * 소스맵 옵션(D7 · 빌드 확인으로 꼴을 정함): delete = 클라이언트 맵 삭제(서버 맵은 남는다 — 서버 번들 가드 (i)의 증거) ·
 * assets = 설정 평가 때는 빈 목록(실패 쪽으로 닫힘 — 이대로 훅이 돌면 번들러 플러그인이 「no-assets」로 업로드 0). 업로드 대상은 빌드 뒤 훅이
 * Next가 넘긴 distDir 아래 브라우저 청크 디렉터리 중 있는 것으로 채운다(cwd와 무관 · 서버 디렉터리 0 — sn-6b) ·
 * ignore = 사후 debug ID 주입 대상 .next에서 서버 하위 트리를 뺀다.
 * sentry CLI 0.50.0의 ignore는 대상 디렉터리 기준 gitignore 꼴이라 <distDir>/server/** 같은 경로 꼴로는 업로드 대상 .next/server를 뺄 수 없다.
 */
const SOURCEMAPS = { delete: true, assets: [], ignore: ['/server/'] };

type Mode = { readonly turbopack: boolean; readonly token: string | undefined; readonly sha: string | undefined };

type Wrapped = {
  readonly config: Record<string, unknown>;
  readonly options: Record<string, unknown>;
  readonly base: Record<string, unknown>;
  readonly fetches: number;
  readonly gitRan: boolean;
};

// ---------- 도우미 ----------

function check(cond: boolean, label: string): void {
  expect(cond, label).toBe(true);
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

function record(value: unknown, label: string): Record<string, unknown> {
  check(isRecord(value), label);
  return value as Record<string, unknown>;
}

const keysOf = (value: Record<string, unknown>): string[] => Object.keys(value).sort();

const hex = (bytes: number): string => randomBytes(bytes).toString('hex');

/** 함수는 형만 · 정규식은 원문으로(구조 비교용) */
function normalize(value: unknown): unknown {
  if (typeof value === 'function') return '[function]';
  if (value instanceof RegExp) return `[regexp ${String(value)}]`;
  if (Array.isArray(value)) return value.map(normalize);
  if (isRecord(value)) return Object.fromEntries(Object.entries(value).map(([key, entry]) => [key, normalize(entry)]));
  return value;
}

const samePath = (a: string, b: string): boolean =>
  process.platform === 'win32' ? resolve(a).toLowerCase() === resolve(b).toLowerCase() : resolve(a) === resolve(b);

/** 부모에만 심는 canary env 이름(sn-5a — 자식 env가 허용 목록인지 자식 안에서 본다) */
const SN5_CANARY = 'JT_SN5_CANARY';

/**
 * PATH 맨 앞에 둘 가짜 git — 불리면 JT_GIT_PROBE 자리에 표지를 남기고 실패한다(값 0). 자식 env에 SN5_CANARY가 있으면 표지 옆에
 * `.canary` 표지를 하나 더 남긴다(값은 쓰지 않는다 — 있음 · 없음만).
 */
function writeFakeGit(dir: string): void {
  if (process.platform === 'win32') {
    writeFileSync(
      join(dir, 'git.cmd'),
      ['@echo off', 'echo ran>"%JT_GIT_PROBE%"', `if defined ${SN5_CANARY} echo leaked>"%JT_GIT_PROBE%.canary"`, 'exit /b 1', ''].join('\r\n'),
    );
  } else {
    const file = join(dir, 'git');
    writeFileSync(file, ['#!/bin/sh', 'echo ran > "$JT_GIT_PROBE"', `if [ -n "\${${SN5_CANARY}:-}" ]; then echo leaked > "$JT_GIT_PROBE.canary"; fi`, 'exit 1', ''].join('\n'));
    chmodSync(file, 0o755);
  }
}

/** 사례 env로 next.config.ts를 평가한다 — 끝나면 env · fetch · 임시 디렉터리를 되돌린다 */
async function wrapIn(mode: Mode): Promise<Wrapped> {
  const saved = new Map(ENV_NAMES.map((name) => [name, process.env[name]] as const));
  const probe = mkdtempSync(join(tmpdir(), 'jt-sn5-'));
  const marker = join(probe, 'git-ran');
  writeFakeGit(probe);
  const realFetch = globalThis.fetch;
  let fetches = 0;
  globalThis.fetch = (() => {
    fetches += 1;
    return Promise.reject(new Error('sn-5: network 0'));
  }) as typeof fetch;
  try {
    for (const name of ENV_NAMES) if (name !== 'PATH') delete process.env[name];
    if (mode.turbopack) process.env.TURBOPACK = 'auto';
    if (mode.sha !== undefined) process.env.GITHUB_SHA = mode.sha;
    if (mode.token !== undefined) process.env.SENTRY_AUTH_TOKEN = mode.token;
    process.env.JT_GIT_PROBE = marker;
    process.env.PATH = `${probe}${delimiter}${saved.get('PATH') ?? ''}`;
    const mod = (await import('../next.config.ts')) as Record<string, unknown>;
    check(typeof mod.default === 'function', 'sn-5 기본 내보내기 = 함수');
    check(typeof mod.createSentryBuildOptions === 'function', 'sn-5 이름 내보내기 createSentryBuildOptions = 함수');
    check(typeof mod.createBaseConfig === 'function', 'sn-5 이름 내보내기 createBaseConfig = 함수');
    const config = record(await (mod.default as (...args: unknown[]) => unknown)(PHASE_PRODUCTION_BUILD, { defaultConfig: {} }), 'sn-5 래핑 결과 = 객체');
    const options = record((mod.createSentryBuildOptions as () => unknown)(), 'sn-5 Sentry 빌드 옵션 = 객체');
    const base = record((mod.createBaseConfig as () => unknown)(), 'sn-5 기본 설정 = 객체');
    return { config, options, base, fetches, gitRan: existsSync(marker) };
  } finally {
    globalThis.fetch = realFetch;
    for (const [name, value] of saved) {
      if (value === undefined) delete process.env[name];
      else process.env[name] = value;
    }
    rmSync(probe, { recursive: true, force: true });
  }
}

/** Turbopack 갈래 래핑 결과의 불변식(토큰 · SHA 모드와 무관한 몫) */
function checkTurbopackResult(id: string, wrapped: Wrapped): void {
  const { config, base } = wrapped;
  expect(keysOf(config), `${id} 래핑 결과 최상위 키(정확)`).toEqual(WRAPPED_KEYS);
  check(isDeepStrictEqual(config.serverExternalPackages, base.serverExternalPackages), `${id} serverExternalPackages = 기본 설정 값(되돌림 — C-5 ②)`);
  check(isDeepStrictEqual(config.serverExternalPackages, ['jose']), `${id} serverExternalPackages = ['jose'](web.md)`);
  for (const key of ['experimental', 'headers', 'rewrites', 'redirects', 'webpack']) check(!Object.hasOwn(config, key), `${id} ${key} 0`);
  for (const key of ['images', 'typescript', 'poweredByHeader', 'productionBrowserSourceMaps']) {
    check(isDeepStrictEqual(config[key], base[key]), `${id} ${key} = 기본 설정 값`);
  }
  check(config.productionBrowserSourceMaps === true, `${id} productionBrowserSourceMaps === true`);
  const turbopack = record(config.turbopack, `${id} turbopack = 객체`);
  expect(keysOf(turbopack), `${id} turbopack 키(정확)`).toEqual(['debugIds', 'rules']);
  check(turbopack.debugIds === true, `${id} turbopack.debugIds === true(네이티브 debug ID — 서버 청크 영향은 VD-T100-1)`);
  const rules = record(turbopack.rules, `${id} turbopack.rules = 객체`);
  expect(keysOf(rules), `${id} turbopack.rules 키 = 클라이언트 값 주입 규칙 하나`).toEqual(['**/instrumentation-client.*']);
  const rule = record(rules['**/instrumentation-client.*'], `${id} 클라이언트 규칙 = 객체`);
  const loaders = rule.loaders;
  check(Array.isArray(loaders) && loaders.length === 1, `${id} 클라이언트 규칙 로더 하나`);
  const loader = record((loaders as unknown[])[0], `${id} 로더 = 객체`);
  check(typeof loader.loader === 'string' && /valueInjectionLoader\.js$/.test(loader.loader), `${id} 로더 = Sentry 값 주입 로더`);
  const values = record(record(loader.options, `${id} 로더 options = 객체`).values, `${id} 로더 values = 객체`);
  expect(keysOf(values), `${id} 클라이언트 주입 값 키(정확)`).toEqual(['_sentryNextJsVersion', '_sentryRouteManifest']);
  check(values._sentryNextJsVersion === '16.4.6', `${id} _sentryNextJsVersion = 16.4.6(cwd의 next)`);
  const manifest = record(JSON.parse(String(values._sentryRouteManifest)), `${id} 경로 표 = 객체`);
  const paths = [...(manifest.staticRoutes as Array<{ path: string }>), ...(manifest.dynamicRoutes as Array<{ path: string }>)].map((route) => route.path);
  check(paths.length >= 1, `${id} 경로 표 공허 방지(페이지 경로 ≥ 1)`);
  check(paths.every((path) => !path.startsWith('/api')), `${id} 경로 표에 /api 경로 0(routeManifestInjection exclude)`);
  const compiler = record(config.compiler, `${id} compiler = 객체`);
  expect(keysOf(compiler), `${id} compiler 키(정확)`).toEqual(['define', 'runAfterProductionCompile']);
  check(isDeepStrictEqual(compiler.define, TREESHAKE_DEFINES), `${id} compiler.define = bundleSizeOptimizations 값`);
  check(typeof compiler.runAfterProductionCompile === 'function', `${id} compiler.runAfterProductionCompile = 함수(업로드 · 맵 삭제 훅)`);
  const env = record(config.env, `${id} env = 객체`);
  check(env._sentryHasPagesRouter === 'false' && env._sentryRewriteFramesDistDir === '.next' && env._sentryRewriteFramesAssetPrefixPath === '', `${id} env 빌드 값(App Router · .next · 접두 0)`);
  check(wrapped.fetches === 0, `${id} 네트워크 0(fetch 부름 0)`);
  check(!wrapped.gitRan, `${id} git 실행 0`);
}

// ---------- 자식 프로세스 env(허용 목록 — sn-5a · sn-6) ----------

/** HOME 류 — 전부 픽스처로(실제 홈 0 · CLAUDE.md 「Test harnesses reach the real operator home」) */
const HOME_NAMES = ['HOME', 'USERPROFILE', 'APPDATA', 'LOCALAPPDATA', 'OneDrive', 'OneDriveConsumer', 'OneDriveCommercial'] as const;

/**
 * Windows에서 libuv가 자식 env 블록에 없으면 부모 값으로 채워 넣는 이름(uv_spawn make_program_env의 required_vars — 실측 r3: 허용 목록만
 * 넘겨도 HOMEDRIVE · HOMEPATH · LOGONSERVER · PATH · SYSTEMDRIVE · USERDOMAIN · USERNAME · WINDIR가 자식에 보였다). 그래서 이 이름은 전부
 * 직접 정한다 — HOMEDRIVE · HOMEPATH = 픽스처 홈 · 신원 셋 = 고정 자리표시 · PATH = 빈 값(사례가 따로 주지 않으면) · 시스템 디렉터리 둘만 부모 값.
 */
const WINDOWS_INJECTED_NAMES = ['HOMEDRIVE', 'HOMEPATH', 'LOGONSERVER', 'PATH', 'SYSTEMDRIVE', 'USERDOMAIN', 'USERNAME', 'WINDIR'] as const;

/**
 * 허용 목록 env — HOME 류 · TEMP · TMP = 픽스처, Windows 시스템 이름만 부모 값(그 밖 부모 env는 넘기지 않는다). 반환 형은 ProcessEnv로 단언한다
 * (Next 형 보강이 NODE_ENV를 필수로 만든다 — 자식에 NODE_ENV를 넣을지는 사례가 정한다).
 */
function isolatedEnv(home: string, tmp: string, extra: Record<string, string>): NodeJS.ProcessEnv {
  const env: Record<string, string> = { TEMP: tmp, TMP: tmp };
  for (const name of HOME_NAMES) env[name] = home;
  if (process.platform === 'win32') {
    for (const name of ['SystemRoot', 'ComSpec', 'PATHEXT', 'SYSTEMDRIVE', 'WINDIR'] as const) {
      const value = process.env[name];
      if (value !== undefined) env[name] = value;
    }
    const drive = /^[A-Za-z]:/.exec(home)?.[0] ?? '';
    env.HOMEDRIVE = drive;
    env.HOMEPATH = home.slice(drive.length);
    for (const name of ['LOGONSERVER', 'USERDOMAIN', 'USERNAME'] as const) env[name] = 'jt-fixture';
    env.PATH = '';
  }
  return { ...env, ...extra } as unknown as NodeJS.ProcessEnv;
}

// ---------- 빌드 뒤 훅 행동(sn-6 · 리뷰 r3) ----------

/** 자식 실행기 · 실제 설정 파일 */
const HOOK_RUNNER = join(WEB, 'tests', 'fixtures', 'sentry-hook-runner.mjs');
const NEXT_CONFIG = join(WEB, 'next.config.ts');

/** 픽스처 빌드 산출(distDir 기준) — 브라우저 청크(js · css · 하위 app/ · 맵 · 주석) · 빌드 매니페스트 · 서버 청크(맵 · 주석) */
const FIXTURE_FILES: Readonly<Record<string, string>> = {
  'static/chunks/a.js': 'console.log(1);\n//# sourceMappingURL=a.js.map',
  'static/chunks/a.js.map': '{"version":3,"sources":["a.ts"],"names":[],"mappings":"AAAA"}',
  'static/chunks/app/page-1.js': 'console.log(2);\n//# sourceMappingURL=page-1.js.map',
  'static/chunks/app/page-1.js.map': '{"version":3,"sources":["page.tsx"],"names":[],"mappings":"AAAA"}',
  'static/chunks/s.css': 'a{color:red}\n/*# sourceMappingURL=s.css.map */',
  'static/chunks/s.css.map': '{"version":3,"sources":["s.css"],"names":[],"mappings":"AAAA"}',
  'static/build-id/_buildManifest.js': 'self.__BUILD_MANIFEST={};',
  'server/chunks/srv.js': 'module.exports = 1;\n//# sourceMappingURL=srv.js.map',
  'server/chunks/srv.js.map': '{"version":3,"sources":["srv.ts"],"names":[],"mappings":"AAAA"}',
};

/** Next 16.3+가 어댑터의 supportsImmutableAssets로 내는 두 번째 브라우저 청크 디렉터리(래퍼 기본 목록 getBuildPluginOptions.js:88–89) */
const IMMUTABLE_FILES: Readonly<Record<string, string>> = {
  'static/immutable/chunks/i.js': 'console.log(3);\n//# sourceMappingURL=i.js.map',
  'static/immutable/chunks/i.js.map': '{"version":3,"sources":["i.ts"],"names":[],"mappings":"AAAA"}',
};

/** 업로드에 내놓여야 하는 파일(디렉터리 기준) */
const CHUNK_FILES = ['a.js', 'a.js.map', 'app/page-1.js', 'app/page-1.js.map', 's.css', 's.css.map'];
const IMMUTABLE_CHUNK_FILES = ['i.js', 'i.js.map'];

/** 배포 조합(토큰 · 릴리스 이름)의 CLI 부름 순서 — 릴리스 어댑터 클라이언트 → create → finalize → 업로드 어댑터 · 프로젝트 클라이언트 → 디렉터리마다 upload */
const DEPLOY_CALLS = ['client', 'release.create', 'release.finalize', 'client', 'client'];

/** 자식에 넘기는 env 이름(이 밖의 이름이 자식에 보이면 빨강) */
const CHILD_ENV_NAMES = new Set([
  ...HOME_NAMES,
  ...WINDOWS_INJECTED_NAMES,
  'TEMP',
  'TMP',
  'SystemRoot',
  'ComSpec',
  'PATHEXT',
  'NODE_ENV',
  'TURBOPACK',
  'GITHUB_SHA',
  'SENTRY_AUTH_TOKEN',
]);

type CliCall = {
  readonly call: string;
  readonly token?: string;
  readonly release?: string;
  readonly directory?: string;
  readonly files?: string[];
  readonly failed?: boolean;
};

/** 쓰기 경계 탐침(C5) — 자식 안에서 본 권한 모델 상태와 작업 폴더 밖 형제 폴더에 대한 시도 결과(오류 코드 또는 'ok') */
type Boundary = {
  readonly permission: boolean;
  readonly writableProject: boolean;
  readonly writableDenied: boolean;
  readonly writeOutside: string;
  readonly mkdirOutside: string;
  readonly rmOutside: string;
  readonly spawn: string;
};

type HookRun = {
  readonly ok: boolean;
  readonly error?: string;
  readonly envNames: string[];
  readonly homeChecks: Record<string, boolean>;
  readonly boundary?: Boundary;
  readonly hookType: string;
  readonly hookCompleted?: boolean;
  readonly hookError?: string;
  readonly before: string[];
  readonly after: string[];
  readonly mappingComments: string[];
  readonly projectAfter: string[];
  readonly projectComments: string[];
  readonly cli: CliCall[];
  readonly childProcess: string[];
  readonly network: string[];
  readonly standInLoads: number;
};

/**
 * token: true = 실행 중에 만든 가짜 · 'blank' = 공백만(C1 — 없는 토큰으로 다룬다) · false = env 없음.
 * dist = Next distDir 설정(기본 .next — C2) · decoy = dist가 .next가 아닐 때 낡은 .next 미끼도 둔다 · cliFail = 기록 대역이 던질 부름(C3).
 */
type HookCase = {
  readonly token: boolean | 'blank';
  readonly name: boolean;
  readonly cwd: 'project' | 'outside';
  readonly immutable: boolean;
  readonly dist?: string;
  readonly decoy?: boolean;
  readonly cliFail?: string;
};

/** 경계 탐침 기대값(C5 — 권한 모델 켜짐 · 프로젝트 쓰기 가능 · 밖 거부 · 자식 프로세스 거부) */
const DENIED = 'ERR_ACCESS_DENIED';

/** root 아래 파일(상대 · / 구분) */
function listTree(root: string): string[] {
  const out: string[] = [];
  const walk = (dir: string): void => {
    for (const entry of readdirSync(dir, { withFileTypes: true })) {
      const full = join(dir, entry.name);
      if (entry.isDirectory()) walk(full);
      else out.push(full);
    }
  };
  walk(root);
  return out;
}

/** 픽스처 빌드 산출을 dir(프로젝트 안 distDir) 아래에 쓴다 */
function writeFixture(dir: string, files: Readonly<Record<string, string>>): void {
  for (const [rel, text] of Object.entries(files)) {
    const file = join(dir, ...rel.split('/'));
    mkdirSync(dirname(file), { recursive: true });
    writeFileSync(file, text);
  }
}

/**
 * 픽스처 프로젝트를 만들고 자식 node로 실제 next.config.ts의 빌드 뒤 훅을 부른다. 자식 env = 허용 목록(HOME 류 · TEMP = 픽스처 ·
 * NODE_ENV production(next build) · TURBOPACK auto · 사례의 GITHUB_SHA · SENTRY_AUTH_TOKEN(실행 중에 만든 가짜)). 부모에만 심은 canary가
 * 자식 env 이름 · 실행 폴더 어디에도 없는지 본다. 끝나면 실행 폴더를 지운다.
 * 쓰기 경계(C5): 실행 폴더 = work(자식이 쓸 수 있는 유일한 곳 — 프로젝트 · 홈 · TEMP · 결과 파일) + denied(형제 — 경계 탐침). 자식은
 * --permission으로 띄우고 쓰기는 work의 실제 경로(realpath)만 허락한다. 부모가 denied에 대조 파일을 쓰고(경계 밖이면 쓸 수 있다),
 * 자식의 같은 폴더 쓰기 · 만들기 · 지우기가 ERR_ACCESS_DENIED이고 대조 파일이 그대로인지 본다.
 */
function runHook(id: string, hookCase: HookCase): HookRun {
  const root = realpathSync.native(mkdtempSync(join(tmpdir(), 'jt-sn6-')));
  const canaryName = 'JT_SN6_PARENT_CANARY';
  const canary = `sn6canary${hex(12)}`;
  process.env[canaryName] = canary;
  try {
    const work = join(root, 'work');
    const denied = join(root, 'denied');
    const project = join(work, 'project');
    const outside = join(work, 'outside');
    const home = join(work, 'home');
    const tmp = join(work, 'tmp');
    for (const dir of [project, outside, home, tmp, denied]) mkdirSync(dir, { recursive: true });
    const control = join(denied, 'control.txt');
    writeFileSync(control, 'parent');
    const dist = hookCase.dist ?? '.next';
    writeFixture(join(project, dist), { ...FIXTURE_FILES, ...(hookCase.immutable ? IMMUTABLE_FILES : {}) });
    if (hookCase.decoy === true) writeFixture(join(project, '.next'), FIXTURE_FILES);
    const extra: Record<string, string> = { NODE_ENV: 'production', TURBOPACK: 'auto' };
    if (hookCase.name) extra.GITHUB_SHA = hex(20);
    if (hookCase.token === 'blank') extra.SENTRY_AUTH_TOKEN = ' \t ';
    else if (hookCase.token) extra.SENTRY_AUTH_TOKEN = `sn6-${hex(16)}`;
    const resultPath = join(work, 'result.json');
    const runnerArgs = [NEXT_CONFIG, project, resultPath, home, `--dist=${dist}`, `--probe-denied=${denied}`];
    if (hookCase.cliFail !== undefined) runnerArgs.push(`--cli-fail=${hookCase.cliFail}`);
    const child = spawnSync(
      process.execPath,
      [
        '--permission',
        '--allow-fs-read=*',
        `--allow-fs-write=${work}`,
        '--disable-warning=ExperimentalWarning',
        '--disable-warning=MODULE_TYPELESS_PACKAGE_JSON',
        HOOK_RUNNER,
        ...runnerArgs,
      ],
      { cwd: hookCase.cwd === 'project' ? project : outside, env: isolatedEnv(home, tmp, extra), encoding: 'utf8', timeout: 60_000, windowsHide: true },
    );
    check(child.status === 0 && existsSync(resultPath), `${id} 자식 실행기 exit 0 · 결과 파일`);
    const run = JSON.parse(readFileSync(resultPath, 'utf8')) as HookRun;
    check(run.ok, `${id} 자식 실행기 ok — ${run.error ?? ''}`);
    // C5 경계 탐침: 켜짐 · 프로젝트는 쓸 수 있음 · 형제 폴더는 거부(쓰기 · 만들기 · 지우기) · 자식 프로세스 생성 거부 · 대조 파일 그대로
    const boundary = run.boundary;
    check(boundary !== undefined && boundary.permission && boundary.writableProject && !boundary.writableDenied, `${id} 쓰기 경계 켜짐(권한 모델 · 쓰기 = 작업 폴더만)`);
    expect(
      [boundary?.writeOutside, boundary?.mkdirOutside, boundary?.rmOutside, boundary?.spawn],
      `${id} 쓰기 경계 탐침 — 작업 폴더 밖 쓰기 · 디렉터리 만들기 · 지우기 · 자식 프로세스 = 거부`,
    ).toEqual([DENIED, DENIED, DENIED, DENIED]);
    expect(readdirSync(denied), `${id} 쓰기 경계 대조 — 부모가 쓴 대조 파일만 남는다(자식이 만든 것 0 · 지운 것 0)`).toEqual(['control.txt']);
    const strangers = run.envNames.filter((name) => !CHILD_ENV_NAMES.has(name));
    check(strangers.length === 0, `${id} 자식 env = 허용 목록 이름만 — 밖: ${strangers.join(' · ')}`);
    const notIsolated = Object.entries(run.homeChecks).flatMap(([name, ok]) => (ok ? [] : [name]));
    check(Object.keys(run.homeChecks).length >= 10 && notIsolated.length === 0, `${id} 자식의 홈 류 = 픽스처(자식 안에서 비교) — 아님: ${notIsolated.join(' · ')}`);
    const leaked = listTree(root).filter((file) => readFileSync(file, 'utf8').includes(canary));
    check(leaked.length === 0 && !run.envNames.includes(canaryName), `${id} 부모 canary가 자식 env · 작업 폴더에 0`);
    return run;
  } finally {
    delete process.env[canaryName];
    rmSync(root, { recursive: true, force: true });
  }
}

/**
 * 모든 조합의 공통 불변식 — 훅 = 함수 · 대역 적재(공허 방지) · 네트워크 0 · 클라이언트 맵 · 주석 삭제(서버 맵은 남는다) · 훅이 끝까지 돈다.
 * 목록(before · after · mappingComments)은 실행기가 받은 distDir 기준이다. 맵 · 주석 단언(개인 정보 쪽 보장)을 훅 완료 단언보다 먼저 둔다(sn-6c).
 */
function checkHookCommon(id: string, run: HookRun, immutable: boolean): void {
  check(run.hookType === 'function', `${id} compiler.runAfterProductionCompile = 함수`);
  check(run.standInLoads === 1, `${id} 공허 방지: 번들러 플러그인이 적재되고 그 require("sentry")가 기록 대역으로 돌았다`);
  check(run.network.length === 0, `${id} 네트워크 시도 0 — ${run.network.join(' · ')}`);
  const expected = Object.keys({ ...FIXTURE_FILES, ...(immutable ? IMMUTABLE_FILES : {}) }).sort();
  expect(run.before, `${id} 공허 방지: 훅 앞 픽스처 그대로(맵 · 주석 있음)`).toEqual(expected);
  const clientMaps = run.after.filter((file) => file.startsWith('static/') && file.endsWith('.map'));
  check(clientMaps.length === 0, `${id} 훅 뒤 클라이언트 .map 0 — ${clientMaps.join(' · ')}`);
  const comments = run.mappingComments.filter((file) => file.startsWith('static/'));
  check(comments.length === 0, `${id} 훅 뒤 클라이언트 js · css의 sourceMappingURL 주석 0 — ${comments.join(' · ')}`);
  const kept = expected.filter((file) => !(file.startsWith('static/') && file.endsWith('.map')));
  expect(run.after, `${id} 훅 뒤 = 클라이언트 맵만 빠진 목록(js · css · 매니페스트 · 서버 맵 그대로)`).toEqual(kept);
  check(run.hookCompleted === true, `${id} 빌드 뒤 훅이 끝까지 돌았다 — ${run.hookError ?? ''}`);
}

// =====================================================================================================

describe('next.config 래핑(sn-5 · D7 · C-4 · C-5 · U-7 (a))', () => {
  it('sn-5a 전제 — cwd = apps/web · 가짜 git 탐침이 실제 git 부름을 잡는다(양성 짝 — 자식 env = 허용 목록 · HOME 류 = 픽스처 · cwd = 픽스처)', () => {
    check(samePath(process.cwd(), WEB), 'sn-5a cwd = apps/web(래퍼가 cwd에서 next 판 · app 디렉터리를 읽는다)');
    const probe = mkdtempSync(join(tmpdir(), 'jt-sn5-'));
    const marker = join(probe, 'git-ran');
    const home = join(probe, 'home');
    const tmp = join(probe, 'tmp');
    mkdirSync(home);
    mkdirSync(tmp);
    writeFakeGit(probe);
    const runGit = (env: NodeJS.ProcessEnv): void => {
      try {
        execSync('git rev-parse HEAD', { cwd: probe, env, stdio: ['ignore', 'ignore', 'ignore'], windowsHide: true });
      } catch {
        // 가짜 git은 exit 1로 끝난다 — 표지 파일만 본다
      }
    };
    // canary는 부모 process.env에만 심는다 — 허용 목록 env의 자식에는 보이지 않아야 한다
    process.env[SN5_CANARY] = `sn5canary${hex(8)}`;
    try {
      // PATH는 가짜 git 디렉터리를 앞에 둔 부모 값(wrapIn이 래퍼에 주는 꼴과 같은 앞섬을 본다)
      const path = `${probe}${delimiter}${process.env.PATH ?? ''}`;
      // 탐침 대조: canary를 자식 env에 직접 넣으면 .canary 표지가 생긴다(판정이 실제로 잡는지)
      const control = join(probe, 'control');
      runGit({ ...isolatedEnv(home, tmp, { PATH: path, JT_GIT_PROBE: control }), [SN5_CANARY]: 'present' });
      check(existsSync(`${control}.canary`), 'sn-5a 탐침 대조 — 자식 env에 canary가 있으면 .canary 표지가 생긴다');
      // 자식에는 허용 목록만 넘긴다(리뷰 r3 — 부모 env 전체 상속 0 · HOME 류 = 픽스처 · cwd = 픽스처)
      runGit(isolatedEnv(home, tmp, { PATH: path, JT_GIT_PROBE: marker }));
      check(existsSync(marker), 'sn-5a 양성 짝 — 가짜 git이 불리면 표지 파일이 생긴다');
      check(!existsSync(`${marker}.canary`), 'sn-5a 자식 env = 허용 목록(부모에만 심은 canary 0)');
    } finally {
      delete process.env[SN5_CANARY];
      rmSync(probe, { recursive: true, force: true });
    }
  });

  it('sn-5b Turbopack 갈래 · 토큰 없음 — 서버에 닿는 것 = 기본 설정 값 · 규칙 = 클라이언트 값 주입 하나 · 훅 · define · 맵 · env 빌드 값 · 릴리스 web@<sha> · 네트워크 · git 0 · 관리형 터널 파일 0', async () => {
    const sha = hex(20);
    const wrapped = await wrapIn({ turbopack: true, token: undefined, sha });
    checkTurbopackResult('sn-5b', wrapped);
    const env = record(wrapped.config.env, 'sn-5b env = 객체');
    expect(keysOf(env), 'sn-5b env 키(정확)').toEqual(WRAPPED_ENV_KEYS);
    check(env._sentryRelease === `web@${sha}`, 'sn-5b env._sentryRelease = web@<GITHUB_SHA>');
    check(!existsSync(join(WEB, 'app', 'sentry-tunnel')), 'sn-5b app/sentry-tunnel 0(관리형 터널 경로 파일을 쓰지 않는다 — BFF 라우트 7개 그대로)');
  });

  it('sn-5c Sentry 빌드 옵션 정확값 — telemetry false · buildTimeInstrumentation false · sourcemaps.delete true · 업로드 = 클라이언트 청크만 · authToken은 env에서만 · 토큰을 넘기는 것과 릴리스 생성은 토큰과 SHA가 다 있을 때만 · set-commits · deploy 0 · webpack 갈래 Sentry 설정 0', async () => {
    const sha = hex(20);
    const token = `sn5-${hex(12)}`;
    // 리뷰 r4 C1: env 값은 한 번 다듬어(trim) 쓴다 — 공백만인 토큰은 없는 토큰이고(관문을 통과하면 CLI가 빈 자격으로 여섯 번 불린다 — 실측 r4),
    //   앞뒤 공백이 붙은 토큰은 다듬은 값을 넘긴다. authToken은 사례마다 기대값을 정확히 적는다.
    const cases = [
      { id: 'sn-5c 토큰 없음 · SHA', mode: { turbopack: true, token: undefined, sha }, name: `web@${sha}`, authToken: '', create: false },
      { id: 'sn-5c 토큰 · SHA', mode: { turbopack: true, token, sha }, name: `web@${sha}`, authToken: token, create: true },
      { id: 'sn-5c 토큰 · SHA 없음', mode: { turbopack: true, token, sha: undefined }, name: undefined, authToken: '', create: false },
      { id: 'sn-5c 토큰 없음 · SHA 없음', mode: { turbopack: true, token: undefined, sha: undefined }, name: undefined, authToken: '', create: false },
      { id: 'sn-5c 공백만 토큰 · SHA', mode: { turbopack: true, token: ' \t ', sha }, name: `web@${sha}`, authToken: '', create: false },
      { id: 'sn-5c 앞뒤 공백 토큰 · SHA', mode: { turbopack: true, token: ` ${token}\t`, sha }, name: `web@${sha}`, authToken: token, create: true },
    ] as const;
    for (const { id, mode, name, authToken, create } of cases) {
      const { options, fetches, gitRan } = await wrapIn(mode);
      expect(keysOf(options), `${id} 옵션 키(정확 — tunnelRoute 0)`).toEqual(SENTRY_OPTION_KEYS);
      check(options.org === 'joshtech' && options.project === 'joshuatech-web' && options.sentryUrl === 'https://sentry.io/', `${id} org · project · sentryUrl`);
      // 토큰은 SHA가 있을 때만 넘기고, 그 밖에는 빈 문자열이다(리뷰 r3) — undefined면 번들러 플러그인이 authToken ?? env SENTRY_AUTH_TOKEN으로
      // 토큰을 되찾아(@sentry/bundler-plugins 11.23.0 options-mapping.js:10) 이름을 git rev-parse HEAD로 정하고 set-commits(기본 auto) · 업로드를 한다
      // (options-mapping.js:39–55 · build-plugin-manager.js:277 · getBuildPluginOptions.js:137–153). 행동은 sn-6a가 본다.
      check(options.authToken === authToken, `${id} authToken = SHA가 있을 때만 다듬은 env SENTRY_AUTH_TOKEN · 그 밖(공백만 포함) 빈 문자열`);
      check(options.telemetry === false, `${id} telemetry === false`);
      check(options.buildTimeInstrumentation === false, `${id} buildTimeInstrumentation === false(D7 ① orchestrion 0)`);
      check(options.silent === true, `${id} silent === !CI(CI 없음 → true)`);
      check(options.widenClientFileUpload === true, `${id} widenClientFileUpload === true`);
      check(isDeepStrictEqual(options.sourcemaps, SOURCEMAPS), `${id} sourcemaps 정확(delete · assets · ignore)`);
      check(
        isDeepStrictEqual(options.release, { name, create, finalize: create, setCommits: false, deploy: false }),
        `${id} release 정확(이름 = web@<sha> · 생성 · 확정 = 토큰과 SHA가 다 있을 때만 · setCommits · deploy = false · inject 키 0)`,
      );
      check(isDeepStrictEqual(options.webpack, WEBPACK_OPTIONS), `${id} webpack = { disableSentryConfig: true }(webpack 갈래 서버 감싸기 0)`);
      check(isDeepStrictEqual(normalize(options.routeManifestInjection), normalize({ exclude: [/^\/api\//] })), `${id} routeManifestInjection = /api 제외`);
      check(isDeepStrictEqual(options.bundleSizeOptimizations, BUNDLE_SIZE_OPTIMIZATIONS), `${id} bundleSizeOptimizations 정확(압축 워커 제외 포함)`);
      check(fetches === 0 && !gitRan, `${id} 네트워크 · git 0`);
    }
  });

  it('sn-5d 두 모드(토큰 없음 · 가짜 토큰)의 래핑 결과가 같다 · 같은 팩터리를 두 번 불러도 같다(입력 · 옵션 변경 누수 0 — 함수는 형만 비교)', async () => {
    const sha = hex(20);
    const first = await wrapIn({ turbopack: true, token: undefined, sha });
    const again = await wrapIn({ turbopack: true, token: undefined, sha });
    const tokened = await wrapIn({ turbopack: true, token: `sn5-${hex(12)}`, sha });
    checkTurbopackResult('sn-5d 토큰 모드', tokened);
    check(isDeepStrictEqual(normalize(first.config), normalize(again.config)), 'sn-5d 같은 모드를 두 번 래핑해도 같다');
    check(isDeepStrictEqual(normalize(first.config), normalize(tokened.config)), 'sn-5d 토큰 유무가 래핑 결과를 바꾸지 않는다');
    check(first.config !== again.config, 'sn-5d 호출마다 새 래핑 결과 객체');
  });

  it('sn-5e webpack 갈래 대조(TURBOPACK 없음) — Sentry webpack 함수 0(서버 wrappingLoader · 서버 맵 업로드 · 서버 define 0) · turbopack 규칙 · 빌드 뒤 훅 0 · 서버에 닿는 것은 같은 되돌림', async () => {
    const wrapped = await wrapIn({ turbopack: false, token: `sn5-${hex(12)}`, sha: hex(20) });
    const { config, base } = wrapped;
    // 갈래 대조: Turbopack 갈래(sn-5b)에는 있는 turbopack 키가 여기는 없다 — 이 시험이 갈래를 실제로 고정한다
    check(!Object.hasOwn(config, 'turbopack'), 'sn-5e turbopack 0(webpack 갈래)');
    check(!Object.hasOwn(config, 'webpack'), 'sn-5e webpack 0(disableSentryConfig — 서버 컴파일에 Sentry 로더 · 플러그인 0)');
    const compiler = config.compiler;
    check(compiler === undefined || !Object.hasOwn(record(compiler, 'sn-5e compiler = 객체'), 'runAfterProductionCompile'), 'sn-5e 빌드 뒤 훅 0');
    check(isDeepStrictEqual(config.serverExternalPackages, base.serverExternalPackages), 'sn-5e serverExternalPackages = 기본 설정 값');
    check(!Object.hasOwn(config, 'experimental'), 'sn-5e experimental 0');
    check(wrapped.fetches === 0 && !wrapped.gitRan, 'sn-5e 네트워크 · git 0');
  });
});

describe('빌드 뒤 훅 행동(sn-6 · 리뷰 r3 — 실제 next.config.ts의 훅을 자식 node에서 · CLI = 기록 대역 · 네트워크 · 자식 프로세스 막힘)', () => {
  it(
    'sn-6a 토큰 × 릴리스 이름 네 조합 + 공백만 토큰 — 배포 조합(둘 다)만 CLI: 클라이언트 → release create → finalize → 업로드(클라이언트 청크만 · set-commits · deploy 0) · 나머지(공백만 토큰 + 이름 포함) = CLI 클라이언트조차 0 · 모든 조합에서 클라이언트 .map · sourceMappingURL 주석 삭제(서버 맵은 남는다)',
    () => {
      const combos = [
        { id: 'sn-6a 토큰 없음 · 이름 없음', token: false, name: false },
        { id: 'sn-6a 토큰 없음 · 이름 있음', token: false, name: true },
        { id: 'sn-6a 토큰 있음 · 이름 없음', token: true, name: false },
        { id: 'sn-6a 토큰 있음 · 이름 있음(배포)', token: true, name: true },
        // C1(리뷰 r4): 공백만인 토큰 + 이름 = 토큰 없음과 같다 — CLI 0(다듬기 전에는 빈 자격으로 클라이언트 · create · finalize · 업로드 여섯 번)
        { id: 'sn-6a 공백만 토큰 · 이름 있음', token: 'blank', name: true },
      ] as const;
      for (const { id, token, name } of combos) {
        const run = runHook(id, { token, name, cwd: 'project', immutable: false });
        checkHookCommon(id, run, false);
        if (token === true && name) {
          const calls = run.cli.map((entry) => entry.call);
          expect(calls, `${id} CLI 부름 순서(정확 — set-commits · deploy 0)`).toEqual([...DEPLOY_CALLS, 'sourcemap.upload']);
          check(run.cli.filter((entry) => entry.call === 'client').every((entry) => entry.token === 'env'), `${id} CLI 클라이언트 토큰 = env SENTRY_AUTH_TOKEN`);
          check(run.cli.filter((entry) => entry.call !== 'client').every((entry) => entry.release === 'web@GITHUB_SHA'), `${id} 릴리스 = web@<GITHUB_SHA>`);
          const upload = run.cli[run.cli.length - 1];
          check(upload.directory === 'static/chunks', `${id} 업로드 디렉터리 = <distDir>/static/chunks`);
          expect(upload.files, `${id} 업로드에 내놓인 파일 = 브라우저 청크(js · css · 맵)만`).toEqual(CHUNK_FILES);
          check(run.childProcess.length === 0, `${id} 자식 프로세스 시도 0 — ${run.childProcess.join(' · ')}`);
        } else {
          expect(run.cli, `${id} CLI 부름 0(클라이언트 생성 0 · 릴리스 · set-commits · 업로드 0)`).toEqual([]);
          // 이름이 없으면 번들러 플러그인이 이름을 SENTRY_RELEASE · CI 커밋 env · git rev-parse HEAD 순으로 찾는다(읽기 — utils.js:193–204).
          // 그 밖의 자식 프로세스(git remote · set-commits 갈래)는 0이어야 한다.
          const allowed = name ? [] : ['git rev-parse HEAD'];
          const others = run.childProcess.filter((command) => !allowed.includes(command));
          check(others.length === 0, `${id} 자식 프로세스 시도 = ${name ? '0' : 'git rev-parse HEAD(이름 찾기)뿐'} — 밖: ${others.join(' · ')}`);
        }
      }
    },
    120_000,
  );

  it(
    'sn-6b 업로드 대상은 Next가 넘긴 distDir 기준 — 프로젝트 밖 cwd에서도 같은 파일이 같은 순서로 내놓인다 · 두 번째 브라우저 디렉터리(static/immutable/chunks)는 있을 때만 올리고 없으면 CLI에 넘기지 않는다 · 서버 디렉터리 0 · distDir 이름이 build-out이면 그 아래만 올리고 지운다(낡은 .next 미끼는 그대로)',
    () => {
      const inside = runHook('sn-6b cwd = 프로젝트', { token: true, name: true, cwd: 'project', immutable: false });
      const outside = runHook('sn-6b cwd = 프로젝트 밖', { token: true, name: true, cwd: 'outside', immutable: false });
      checkHookCommon('sn-6b cwd = 프로젝트', inside, false);
      checkHookCommon('sn-6b cwd = 프로젝트 밖', outside, false);
      const uploads = (run: HookRun): CliCall[] => run.cli.filter((entry) => entry.call === 'sourcemap.upload');
      expect(uploads(inside).map((entry) => [entry.directory, entry.files]), 'sn-6b cwd = 프로젝트 — 업로드 = static/chunks 하나(immutable 없음 → 넘기지 않음)').toEqual([['static/chunks', CHUNK_FILES]]);
      expect(uploads(outside), 'sn-6b 프로젝트 밖 cwd의 업로드 = 프로젝트 cwd와 같다(디렉터리 · 파일)').toEqual(uploads(inside));
      expect(outside.cli.map((entry) => entry.call), 'sn-6b 프로젝트 밖 cwd의 CLI 부름 순서 = 같다').toEqual(inside.cli.map((entry) => entry.call));
      const both = runHook('sn-6b immutable 있음 · cwd = 프로젝트 밖', { token: true, name: true, cwd: 'outside', immutable: true });
      checkHookCommon('sn-6b immutable 있음', both, true);
      expect(both.cli.map((entry) => entry.call), 'sn-6b immutable 있음 — 디렉터리마다 업로드 한 번').toEqual([...DEPLOY_CALLS, 'sourcemap.upload', 'sourcemap.upload']);
      expect(
        uploads(both).map((entry) => [entry.directory, entry.files]),
        'sn-6b immutable 있음 — 업로드 = static/chunks → static/immutable/chunks(서버 0)',
      ).toEqual([
        ['static/chunks', CHUNK_FILES],
        ['static/immutable/chunks', IMMUTABLE_CHUNK_FILES],
      ]);
      // C2(리뷰 r4): distDir 설정이 .next가 아닌 빌드 — 업로드 대상 · 지운 맵 · 지운 주석은 Next가 넘긴 distDir(build-out) 아래의 것이다.
      //   프로젝트에 낡은 .next(미끼 — 맵 · 주석 있음)가 있어도 올리지 않고 건드리지 않는다. 대역의 directory는 실행기의 distDir 기준이라
      //   .next 아래를 올리면 '<outside distDir>'가 된다(변이 clientChunkDirs(join(metadata.projectDir, '.next'))를 잡는다).
      const DIST = 'build-out';
      const renamed = runHook('sn-6b distDir = build-out', { token: true, name: true, cwd: 'outside', immutable: false, dist: DIST, decoy: true });
      checkHookCommon('sn-6b distDir = build-out', renamed, false);
      expect(uploads(renamed).map((entry) => [entry.directory, entry.files]), 'sn-6b distDir = build-out — 업로드 = <distDir>/static/chunks 하나').toEqual([['static/chunks', CHUNK_FILES]]);
      expect(renamed.cli.map((entry) => entry.call), 'sn-6b distDir = build-out — CLI 부름 순서 = 배포 조합').toEqual([...DEPLOY_CALLS, 'sourcemap.upload']);
      const decoyFiles = Object.keys(FIXTURE_FILES).map((file) => `.next/${file}`).sort();
      expect(renamed.projectAfter.filter((file) => file.startsWith('.next/')), 'sn-6b 낡은 .next 미끼는 그대로(맵 포함)').toEqual(decoyFiles);
      const decoyComments = Object.keys(FIXTURE_FILES).filter((file) => FIXTURE_FILES[file].includes('sourceMappingURL=')).map((file) => `.next/${file}`).sort();
      expect(renamed.projectComments.filter((file) => file.startsWith('.next/')), 'sn-6b 낡은 .next 미끼의 주석도 그대로').toEqual(decoyComments);
      expect(
        renamed.projectAfter.filter((file) => file.startsWith(`${DIST}/`)),
        'sn-6b distDir 아래 = 클라이언트 맵만 빠진 목록(실행기 목록과 프로젝트 목록이 같은 자리를 본다)',
      ).toEqual(renamed.after.map((file) => `${DIST}/${file}`));
    },
    120_000,
  );

  it(
    'sn-6c 업로드 실패(기록 대역이 sourcemap upload에서 던진다) — 보장: 클라이언트 .map · sourceMappingURL 주석 0 / 지금 동작: 훅은 정상으로 끝나고 자식은 exit 0',
    () => {
      // C3(리뷰 r4): 번들러 플러그인은 업로드 오류를 「회복 가능」으로 다룬다(@sentry/bundler-plugins 11.23.0 build-plugin-manager.js
      //   uploadSourcemaps catch → handleRecoverableError(e, false) — errorHandler가 없으면 기록만 하고 던지지 않는다). 그래서 맵 삭제 ·
      //   주석 제거(handleRunAfterProductionCompile.js — 업로드 뒤 deleteArtifacts · stripSourceMappingURLComments)가 그대로 돈다.
      // 맵 · 주석 0은 보장으로 고정한다. 「훅이 끝까지 돈다(빌드가 실패하지 않는다)」는 오늘 동작을 적은 것이다 — 업로드 실패가 배포를
      //   실패시켜야 하는지는 배포 워크플로 과제 T093이 정한다(이번 라운드는 훅의 오류 처리를 바꾸지 않는다).
      const id = 'sn-6c 업로드 실패';
      const run = runHook(id, { token: true, name: true, cwd: 'project', immutable: false, cliFail: 'sourcemap.upload' });
      const clientMaps = run.after.filter((file) => file.startsWith('static/') && file.endsWith('.map'));
      const comments = run.mappingComments.filter((file) => file.startsWith('static/'));
      check(clientMaps.length === 0 && comments.length === 0, `${id} 보장 — 업로드가 실패해도 클라이언트 .map · sourceMappingURL 주석 0`);
      const upload = run.cli[run.cli.length - 1];
      check(upload?.call === 'sourcemap.upload' && upload.failed === true, `${id} 공허 방지 — 대역의 upload가 불렸고 던졌다`);
      expect(run.cli.map((entry) => entry.call), `${id} CLI 부름 순서 = 배포 조합(실패한 upload까지)`).toEqual([...DEPLOY_CALLS, 'sourcemap.upload']);
      // 오늘 동작(T093이 정할 때까지): 훅 완료 · 네트워크 0 · 자식 프로세스 0
      checkHookCommon(id, run, false);
      check(run.childProcess.length === 0, `${id} 자식 프로세스 시도 0 — ${run.childProcess.join(' · ')}`);
    },
    120_000,
  );
});
