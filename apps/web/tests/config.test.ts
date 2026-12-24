// apps/web/tests/config.test.ts — T091 조각 ①(시험 먼저 · vitest). 짝 구현 = apps/web/{wrangler.jsonc, next.config.ts,
//   open-next.config.ts, tsconfig.json, tsconfig.build.json} · apps/web/package.json의 scripts 키.
//
// 정본: specs/003-platform-foundation/design/t091-design.md — D4(next.config.ts) · D5(open-next.config.ts) · D6(wrangler.jsonc)
//   · D7(scripts · tsconfig) · D14 ① wc-1–wc-8 · nc-1–nc-4 · oc-1 · oc-2 · ts-1 · ts-2 · pk-1–pk-3 · §0-3 C-8 · C-9 · C-16.
//   계약: contracts/bff-api.md :14–:16(vars · 설정 유효성) · :94 · :95 · :127 · :136 — .claude/rules/web.md :16 · :36 · :37 · :43 · :44.
// 빨강(구현 전): 설정 파일 부재 → 존재 단언 실패(동적 import는 존재 단언 뒤에만 돈다) · scripts 없음 → 단언 실패.
//   pk-3은 ⓪(의존 커밋) 산출을 고정하는 회귀 사례라 처음부터 초록이다 — 올바른 이유의 빨강은 ⑦ 변이 wm-51에서 본다(설계 §1-2).
// 시험은 Next · OpenNext · wrangler CLI를 띄우지 않는다 — 설정 파일은 동적 import · 원문 판독만 한다(D14 공통).
// T100 보정 2026-12-17(설계 t100-design.md D7 · §5 「T091 시험의 처리」 — 지우지 않고 새 불변식으로): next.config.ts의 기본 내보내기는 Next가 부르는
//   함수(withSentryConfig 래핑 + 되돌리기)가 됐다. nc-1–nc-4는 이름 내보내기 createBaseConfig()(래핑 전 기본 설정 팩터리 — 호출마다 새 객체)를 읽고,
//   래핑 결과는 sn-5(sentry-config.test.ts)가 본다. nc-1 키 4 → 5(productionBrowserSourceMaps) · pk-3 금지 규칙 → @sentry/nextjs 하나만 허용.
//   Next 16.4.6 설정 적재기는 interopDefault(mod.default || mod)로 기본 내보내기만 쓴다 — 이름 내보내기는 무시된다(dist/server/config.js).
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 id · 파일 · 키 · 규칙만이다(값 비교는 check(isDeepStrictEqual …)).

import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

import { describe, expect, it } from 'vitest';

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL('..', import.meta.url));

// ---------- 기대 값(설계 D4–D7 전문 초안 그대로) ----------

/** wc-1 최상위 키 허용 목록(정확 — 바인딩 · routes · route · triggers · images · upload_source_maps · logs 등 모르는 키는 FAIL) */
const WRANGLER_TOP_KEYS = [
  '$schema',
  'name',
  'main',
  'compatibility_date',
  'compatibility_flags',
  'workers_dev',
  'preview_urls',
  'assets',
  'cache',
  'observability',
  'vars',
  'env',
];

/** wc-7 prod Worker vars(계약 bff-api.md:9 · :15) */
const PROD_VARS: Record<string, string> = {
  IDENTITY_M2M_URL: 'https://identity-m2m-prod.joshuatech.dev',
  AUTHENTIK_ISSUER: 'https://auth.joshuatech.dev/application/o/web-bff/',
};

/** wc-8 preview Worker vars(계약 bff-api.md:10 · :15) */
const PREVIEW_VARS: Record<string, string> = {
  IDENTITY_M2M_URL: 'https://identity-m2m-dev.joshuatech.dev',
  AUTHENTIK_ISSUER: 'https://auth.joshuatech.dev/application/o/web-bff-dev/',
};

/** ts-1 tsconfig.json(D7 — 강제 · 제안 키 · allowImportingTsExtensions · plugins · include 6 · exclude) */
const TSCONFIG = {
  compilerOptions: {
    target: 'ES2017',
    lib: ['dom', 'dom.iterable', 'esnext'],
    allowJs: false,
    skipLibCheck: true,
    strict: true,
    noEmit: true,
    esModuleInterop: true,
    module: 'esnext',
    moduleResolution: 'bundler',
    resolveJsonModule: true,
    isolatedModules: true,
    allowImportingTsExtensions: true,
    jsx: 'react-jsx',
    incremental: true,
    plugins: [{ name: 'next' }],
  },
  include: ['next-env.d.ts', '**/*.ts', '**/*.tsx', '**/*.mts', '.next/types/**/*.ts', '.next/dev/types/**/*.ts'],
  exclude: ['node_modules', '.open-next'],
};

/** ts-2 tsconfig.build.json exclude가 품어야 하는 것(시험 제외 — C-2) */
const BUILD_EXCLUDE = ['node_modules', '.open-next', 'tests', '**/*.test.ts', '**/*.test.tsx', '**/*.test.mts', '**/__tests__'];

/** pk-1 · pk-2 scripts(D7 — 명시 사슬 · prebuild 0) */
const SCRIPTS: Record<string, string> = {
  build: 'node scripts/gen-content.mts --mode production && next build',
  dev: 'node scripts/gen-content.mts --mode development && next dev',
  start: 'next start',
  typecheck: 'node scripts/gen-content.mts --mode production && next typegen && tsc --noEmit -p tsconfig.build.json && tsc --noEmit -p tsconfig.json',
  test: 'vitest run',
};

/** pk-3 dependencies 키(T092 ⓪ — jose 6.2.18 정확 판을 더했다 · T100 — @sentry/nextjs 11.23.0 정확 판을 더했다(설계 C-1 · sn-1)) */
const DEPENDENCIES = ['@sentry/nextjs', 'jose', 'next', 'react', 'react-dom'];

/** pk-3 @sentry/* 가운데 허용하는 단 하나(T100 — dependencies 칸에서만 · 판은 sn-1이 정확값으로 본다) */
const ALLOWED_SENTRY = '@sentry/nextjs';

/** pk-3 devDependencies 키(⓪ 의존 묶음 — vitest만 ^5.0.5 · @jt/content만 workspace:* · 나머지 정확 판) */
const DEV_DEPENDENCIES = [
  '@jt/content',
  '@opennextjs/cloudflare',
  '@types/node',
  '@types/react',
  '@types/react-dom',
  'typescript',
  'vitest',
  'wrangler',
];

/** pk-3 정확 판 꼴 */
const EXACT_VERSION = /^\d+\.\d+\.\d+$/;

/** oc-2 open-next.config.ts의 import 지정자(정확히 둘) */
const OPEN_NEXT_SPECIFIERS = [
  '@opennextjs/cloudflare',
  '@opennextjs/cloudflare/overrides/incremental-cache/static-assets-incremental-cache',
];

// ---------- 도우미 ----------

function check(cond: boolean, label: string): void {
  expect(cond, label).toBe(true);
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

/** 객체임을 단언하고 돌려준다 */
function record(value: unknown, label: string): Record<string, unknown> {
  check(isRecord(value), label);
  return value as Record<string, unknown>;
}

/** 키 집합(정렬) — 실패 때 키 이름만 출력된다 */
function keysOf(value: Record<string, unknown>): string[] {
  return Object.keys(value).sort();
}

function sorted(list: readonly string[]): string[] {
  return [...list].sort();
}

/** apps/web 기준 rel의 원문 — 없으면 존재 단언으로 실패한다(빨강의 이유) */
function readWeb(rel: string, id: string): string {
  const abs = join(WEB, rel);
  check(existsSync(abs), `${id} apps/web/${rel} 존재`);
  return readFileSync(abs, 'utf8');
}

function parseObject(text: string, label: string): Record<string, unknown> {
  let parsed: unknown;
  try {
    parsed = JSON.parse(text);
  } catch {
    parsed = undefined;
  }
  return record(parsed, label);
}

/** JSON 파일 → 객체(JSON이 아니거나 객체가 아니면 실패) */
function readJsonObject(rel: string, id: string): Record<string, unknown> {
  return parseObject(readWeb(rel, id), `${id} apps/web/${rel} = JSON 객체`);
}

/**
 * wc-1 판독 규율(C-8): 첫 비공백 글자가 `//`인 줄만 걷고 나머지는 그대로 JSON.parse 한다.
 * 줄 끝 주석 · 블록 주석 · 끝 쉼표 같은 그 밖의 꼴은 파싱 실패로 FAIL이다(닫힌 쪽).
 */
function readWrangler(id: string): Record<string, unknown> {
  const kept = readWeb('wrangler.jsonc', id)
    .split('\n')
    .filter((line) => !/^\s*\/\//.test(line))
    .join('\n');
  return parseObject(kept, `${id} apps/web/wrangler.jsonc = 줄 단위 // 주석만 걷은 JSON 객체`);
}

/** env.preview 객체 */
function previewOf(wrangler: Record<string, unknown>, id: string): Record<string, unknown> {
  return record(record(wrangler.env, `${id} env = 객체`).preview, `${id} env.preview = 객체`);
}

/** 존재 단언 뒤에만 동적 import한다 — 기본 내보내기는 객체여야 한다 */
async function importDefault(
  rel: string,
  id: string,
  load: () => Promise<{ default: unknown }>,
): Promise<Record<string, unknown>> {
  check(existsSync(join(WEB, rel)), `${id} apps/web/${rel} 존재`);
  const mod = await load();
  return record(mod.default, `${id} apps/web/${rel} 기본 내보내기 = 객체`);
}

/**
 * next.config.ts 기본 설정 — 존재 단언 뒤에만 동적 import한다. 이름 내보내기 createBaseConfig = 함수 · 그 결과 = 객체(래핑 전 · T100).
 * 기본 내보내기(래핑 결과를 내는 함수)는 nc-1이 형만 보고, 값은 sn-5가 본다.
 */
async function loadNextConfig(id: string): Promise<Record<string, unknown>> {
  check(existsSync(join(WEB, 'next.config.ts')), `${id} apps/web/next.config.ts 존재`);
  const mod = (await import('../next.config.ts')) as Record<string, unknown>;
  check(typeof mod.createBaseConfig === 'function', `${id} next.config.ts 이름 내보내기 createBaseConfig = 함수(T100 — 기본 설정 팩터리)`);
  return record((mod.createBaseConfig as () => unknown)(), `${id} createBaseConfig() = 객체`);
}

const loadOpenNextConfig = (id: string): Promise<Record<string, unknown>> =>
  importDefault('open-next.config.ts', id, () => import('../open-next.config.ts'));

/** 원문의 모듈 지정자 — 정적 import · export … from · 부수 효과 import · 동적 import() · require()(주석 속 꼴도 센다 — 닫힌 쪽) */
function moduleSpecifiers(source: string): string[] {
  return [...source.matchAll(/\b(?:from|import|require)\s*\(?\s*(['"`])([^'"`]*)\1/g)].map((m) => m[2]);
}

/** 계약 bff-api.md:16 — IDENTITY_M2M_URL = https origin(경로 · 끝 / · 사용자 정보 · 질의 · 조각 없음) */
function isHttpsOrigin(value: unknown): boolean {
  if (typeof value !== 'string') return false;
  let url: URL;
  try {
    url = new URL(value);
  } catch {
    return false;
  }
  return url.protocol === 'https:' && value === url.origin;
}

/** 계약 bff-api.md:16 — AUTHENTIK_ISSUER = https · 경로가 /로 끝남 · 사용자 정보 · 질의 · 조각 없음 */
function isIssuer(value: unknown): boolean {
  if (typeof value !== 'string') return false;
  let url: URL;
  try {
    url = new URL(value);
  } catch {
    return false;
  }
  // 원문이 `<origin>/`로 시작해야 사용자 정보(빈 것 포함)가 없다 · `?` · `#`가 없으면 질의 · 조각이 없다(빈 것 포함).
  return url.protocol === 'https:' && value.startsWith(`${url.origin}/`) && value.endsWith('/') && !/[?#]/.test(value);
}

/**
 * pk-3 금지 이름(ulid · tailwindcss · @tailwindcss/* · eslint* · next-intl · better-auth · @sentry/* · @sentry-internal/* — jose는 T092 ⓪부터
 * dependencies). T100 보정: @sentry/*는 dependencies 칸의 @sentry/nextjs 하나만 허용한다(브라우저 전용 SDK · 서버 SDK 0 — web.md · 설계 C-2).
 */
function isForbiddenDependency(name: string, field: string): boolean {
  if (name === ALLOWED_SENTRY && field === 'dependencies') return false;
  return (
    ['ulid', 'tailwindcss', 'next-intl', 'better-auth'].includes(name) ||
    name.startsWith('@tailwindcss/') ||
    name.startsWith('eslint') ||
    name.startsWith('@sentry/') ||
    name.startsWith('@sentry-internal/')
  );
}

// ---------- wrangler.jsonc(D6) ----------

describe('wrangler.jsonc(D6 · C-8)', () => {
  it('wc-1 판독 · 최상위 키 — 줄 단위 // 주석만 걷고 JSON.parse · 최상위 키 집합 정확(허용 목록)', () => {
    const wrangler = readWrangler('wc-1');
    expect(keysOf(wrangler), 'wc-1 wrangler.jsonc 최상위 키 집합(허용 목록 정확)').toEqual(sorted(WRANGLER_TOP_KEYS));
  });

  it('wc-2 기본 값 — name · main · compatibility_date · compatibility_flags 정확', () => {
    const wrangler = readWrangler('wc-2');
    check(wrangler.name === 'joshuatech-web', 'wc-2 name');
    check(wrangler.main === '.open-next/worker.js', 'wc-2 main');
    check(wrangler.compatibility_date === '2026-08-04', 'wc-2 compatibility_date');
    check(
      isDeepStrictEqual(wrangler.compatibility_flags, ['nodejs_compat', 'global_fetch_strictly_public']),
      'wc-2 compatibility_flags 정확히 [nodejs_compat, global_fetch_strictly_public]',
    );
  });

  it('wc-3 assets — 키 집합 · directory · binding · run_worker_first ["/api/*"]만 · html_handling none', () => {
    const assets = record(readWrangler('wc-3').assets, 'wc-3 assets = 객체');
    expect(keysOf(assets), 'wc-3 assets 키 집합').toEqual(['binding', 'directory', 'html_handling', 'run_worker_first']);
    check(assets.directory === '.open-next/assets', 'wc-3 assets.directory');
    check(assets.binding === 'ASSETS', 'wc-3 assets.binding');
    check(
      isDeepStrictEqual(assets.run_worker_first, ['/api/*']),
      'wc-3 assets.run_worker_first 정확히 ["/api/*"](페이지 경로 0 — web.md:36)',
    );
    check(assets.html_handling === 'none', 'wc-3 assets.html_handling');
  });

  it('wc-4 cache — 정확히 { enabled: false }(Workers Caching 비활성 명시 — web.md:37)', () => {
    check(isDeepStrictEqual(readWrangler('wc-4').cache, { enabled: false }), 'wc-4 cache 정확히 { enabled: false }');
  });

  it('wc-5 observability(DC-6) — 최상위 정확히 { enabled: true, head_sampling_rate: 1, redact_query_string: true }', () => {
    const observability = record(readWrangler('wc-5').observability, 'wc-5 observability = 객체');
    expect(keysOf(observability), 'wc-5 observability 키 집합(logs · traces 0)').toEqual([
      'enabled',
      'head_sampling_rate',
      'redact_query_string',
    ]);
    check(
      isDeepStrictEqual(observability, { enabled: true, head_sampling_rate: 1, redact_query_string: true }),
      'wc-5 observability 값 정확',
    );
  });

  it('wc-6 workers.dev · preview URL — 최상위 · env.preview 모두 workers_dev false · preview_urls false', () => {
    const wrangler = readWrangler('wc-6');
    check(wrangler.workers_dev === false, 'wc-6 최상위 workers_dev === false');
    check(wrangler.preview_urls === false, 'wc-6 최상위 preview_urls === false');
    const preview = previewOf(wrangler, 'wc-6');
    check(preview.workers_dev === false, 'wc-6 env.preview workers_dev === false');
    check(preview.preview_urls === false, 'wc-6 env.preview preview_urls === false');
  });

  it('wc-7 prod vars — 키 집합 · 값 정확 · 계약 꼴(bff-api.md:16)', () => {
    const vars = record(readWrangler('wc-7').vars, 'wc-7 vars = 객체');
    expect(keysOf(vars), 'wc-7 vars 키 집합').toEqual(sorted(Object.keys(PROD_VARS)));
    check(vars.IDENTITY_M2M_URL === PROD_VARS.IDENTITY_M2M_URL, 'wc-7 vars.IDENTITY_M2M_URL 값');
    check(vars.AUTHENTIK_ISSUER === PROD_VARS.AUTHENTIK_ISSUER, 'wc-7 vars.AUTHENTIK_ISSUER 값');
    check(
      isHttpsOrigin(vars.IDENTITY_M2M_URL),
      'wc-7 IDENTITY_M2M_URL 꼴 = https origin(경로 · 끝 / · 사용자 정보 · 질의 · 조각 0 — bff-api.md:16)',
    );
    check(
      isIssuer(vars.AUTHENTIK_ISSUER),
      'wc-7 AUTHENTIK_ISSUER 꼴 = https · 경로 끝 / · 사용자 정보 · 질의 · 조각 0(bff-api.md:16)',
    );
  });

  it('wc-8 env.preview — env 키 {preview} · preview 키 집합 정확 · name · dev vars · 두 env vars 값 모두 다름', () => {
    const wrangler = readWrangler('wc-8');
    expect(keysOf(record(wrangler.env, 'wc-8 env = 객체')), 'wc-8 env 키 집합').toEqual(['preview']);
    const preview = previewOf(wrangler, 'wc-8');
    expect(keysOf(preview), 'wc-8 env.preview 키 집합(observability · assets · cache는 상속 — 키 0)').toEqual([
      'name',
      'preview_urls',
      'vars',
      'workers_dev',
    ]);
    check(preview.name === 'joshuatech-web-preview', 'wc-8 env.preview.name');
    const previewVars = record(preview.vars, 'wc-8 env.preview.vars = 객체');
    expect(keysOf(previewVars), 'wc-8 env.preview.vars 키 집합').toEqual(sorted(Object.keys(PREVIEW_VARS)));
    check(isDeepStrictEqual(previewVars, PREVIEW_VARS), 'wc-8 env.preview.vars 값 정확(dev)');
    const prodValues = Object.values(record(wrangler.vars, 'wc-8 vars = 객체'));
    check(prodValues.length > 0, 'wc-8 prod vars 값 있음');
    check(
      Object.values(previewVars).every((value) => !prodValues.includes(value)),
      'wc-8 prod · preview vars 값 모두 다름(상류 공유 0 — web.md:44)',
    );
  });
});

// ---------- next.config.ts(D4) ----------

describe('next.config.ts(D4 · C-9 · C-16 · T100 D7)', () => {
  it('nc-1 images · 키 집합(T100 보정) — 기본 설정 키 다섯 정확 · images 정확(unoptimized 0) · productionBrowserSourceMaps === true · 호출마다 새 객체 · 기본 내보내기 = 함수', async () => {
    const config = await loadNextConfig('nc-1');
    expect(keysOf(config), 'nc-1 next.config 기본 설정 키 집합').toEqual([
      'images',
      'poweredByHeader',
      'productionBrowserSourceMaps',
      'serverExternalPackages',
      'typescript',
    ]);
    check(
      isDeepStrictEqual(config.images, { loader: 'custom', loaderFile: './src/lib/image-loader.ts' }),
      'nc-1 images 정확히 { loader: custom, loaderFile: ./src/lib/image-loader.ts }(unoptimized 0)',
    );
    // T100 D7: 래퍼는 업로드 자격이 있고 사용자 값이 없을 때만 켠다 — 미리 고정해 토큰 유무가 래핑 결과를 바꾸지 않게 한다.
    check(config.productionBrowserSourceMaps === true, 'nc-1 productionBrowserSourceMaps === true(T100 D7)');
    const mod = (await import('../next.config.ts')) as Record<string, unknown>;
    check(typeof mod.default === 'function', 'nc-1 기본 내보내기 = 함수(Next가 부른다 — 래핑 결과는 sn-5)');
    const factory = mod.createBaseConfig as () => unknown;
    check(factory() !== factory(), 'nc-1 createBaseConfig는 호출마다 새 객체(래퍼가 입력을 직접 바꾼다 — T100 D7)');
  });

  it("nc-2 jose 주석 — serverExternalPackages 정확히 ['jose'] · 키 줄 바로 위 연속 주석 블록의 근거 문구", async () => {
    const config = await loadNextConfig('nc-2');
    check(isDeepStrictEqual(config.serverExternalPackages, ['jose']), "nc-2 serverExternalPackages 정확히 ['jose']");
    const lines = readWeb('next.config.ts', 'nc-2').split(/\r?\n/);
    const keyLines = lines.flatMap((line, index) => (/^\s*serverExternalPackages\s*:/.test(line) ? [index] : []));
    expect(keyLines.length, 'nc-2 serverExternalPackages 키 줄 수').toBe(1);
    const block: string[] = [];
    for (let index = keyLines[0] - 1; index >= 0 && /^\s*\/\//.test(lines[index]); index -= 1) block.unshift(lines[index]);
    check(block.length > 0, 'nc-2 키 줄 바로 위 연속 주석 블록 있음');
    const text = block.join('\n');
    for (const needle of ['지우지 않는다', 'https://opennext.js.org/cloudflare/howtos/workerd', 'OpenNext esbuild']) {
      check(text.includes(needle), `nc-2 주석 블록에 「${needle}」`);
    }
  });

  it('nc-3 기본 유지(기본 설정 기준 — 래핑 결과는 sn-5) — cacheComponents · experimental · trailingSlash · output · basePath · i18n · eslint 키 0', async () => {
    const config = await loadNextConfig('nc-3');
    for (const key of ['cacheComponents', 'experimental', 'trailingSlash', 'output', 'basePath', 'i18n', 'eslint']) {
      check(!Object.hasOwn(config, key), `nc-3 ${key} 키 0`);
    }
  });

  it("nc-4 typescript · 헤더(기본 설정 기준) — typescript 정확히 { tsconfigPath: './tsconfig.build.json' } · poweredByHeader === false", async () => {
    const config = await loadNextConfig('nc-4');
    check(
      isDeepStrictEqual(config.typescript, { tsconfigPath: './tsconfig.build.json' }),
      'nc-4 typescript 정확히 { tsconfigPath: ./tsconfig.build.json }(ignoreBuildErrors 0)',
    );
    check(config.poweredByHeader === false, 'nc-4 poweredByHeader === false');
  });
});

// ---------- open-next.config.ts(D5) ----------

describe('open-next.config.ts(D5)', () => {
  it('oc-1 구성 값 — enableCacheInterception · incrementalCache = static-assets 캐시 · dummy 셋 · routePreloadingBehavior none', async () => {
    const config = await loadOpenNextConfig('oc-1');
    const staticAssets = (
      await import('@opennextjs/cloudflare/overrides/incremental-cache/static-assets-incremental-cache')
    ).default as unknown;
    check(typeof staticAssets === 'object' && staticAssets !== null, 'oc-1 static-assets 캐시 모듈 기본 내보내기 = 객체');
    const dangerous = record(config.dangerous, 'oc-1 dangerous = 객체');
    check(dangerous.enableCacheInterception === true, 'oc-1 dangerous.enableCacheInterception === true');
    const defaults = record(config.default, 'oc-1 default = 객체');
    const override = record(defaults.override, 'oc-1 default.override = 객체');
    check(typeof override.incrementalCache === 'function', 'oc-1 default.override.incrementalCache = 함수');
    const resolveIncrementalCache = override.incrementalCache as () => unknown;
    check(
      (await resolveIncrementalCache()) === staticAssets,
      'oc-1 await default.override.incrementalCache() === static-assets 캐시 모듈 기본 내보내기(같은 객체)',
    );
    check(override.tagCache === 'dummy', 'oc-1 default.override.tagCache === dummy');
    check(override.queue === 'dummy', 'oc-1 default.override.queue === dummy');
    check(override.cdnInvalidation === 'dummy', 'oc-1 default.override.cdnInvalidation === dummy');
    check(defaults.routePreloadingBehavior === 'none', 'oc-1 default.routePreloadingBehavior === none');
  });

  it('oc-2 import — 원문의 import 지정자 정확히 둘(r2 · kv · d1 · do override 0)', () => {
    const specifiers = moduleSpecifiers(readWeb('open-next.config.ts', 'oc-2'));
    check(
      isDeepStrictEqual(sorted(specifiers), sorted(OPEN_NEXT_SPECIFIERS)),
      'oc-2 import 지정자 = 정확히 @opennextjs/cloudflare · …/overrides/incremental-cache/static-assets-incremental-cache',
    );
  });
});

// ---------- tsconfig(D7) ----------

describe('tsconfig(D7 · C-2)', () => {
  it('ts-1 tsconfig.json — D7 키 · 값 정확(Next가 고칠 키 0)', () => {
    const tsconfig = readJsonObject('tsconfig.json', 'ts-1');
    expect(keysOf(tsconfig), 'ts-1 tsconfig.json 최상위 키 집합').toEqual(['compilerOptions', 'exclude', 'include']);
    const options = record(tsconfig.compilerOptions, 'ts-1 compilerOptions = 객체');
    expect(keysOf(options), 'ts-1 compilerOptions 키 집합').toEqual(sorted(Object.keys(TSCONFIG.compilerOptions)));
    for (const [key, value] of Object.entries(TSCONFIG.compilerOptions)) {
      check(isDeepStrictEqual(options[key], value), `ts-1 compilerOptions.${key} 값`);
    }
    check(isDeepStrictEqual(tsconfig.include, TSCONFIG.include), 'ts-1 include 정확(6 — 순서 포함)');
    check(isDeepStrictEqual(tsconfig.exclude, TSCONFIG.exclude), 'ts-1 exclude 정확');
  });

  it('ts-2 tsconfig.build.json — extends ./tsconfig.json · exclude ⊇ 시험 제외 일곱 · compilerOptions 0', () => {
    const build = readJsonObject('tsconfig.build.json', 'ts-2');
    check(build.extends === './tsconfig.json', 'ts-2 extends === ./tsconfig.json');
    check(!Object.hasOwn(build, 'compilerOptions'), 'ts-2 compilerOptions 0');
    const exclude = build.exclude;
    check(Array.isArray(exclude), 'ts-2 exclude = 배열');
    for (const pattern of BUILD_EXCLUDE) {
      check((exclude as unknown[]).includes(pattern), `ts-2 exclude ⊇ ${pattern}`);
    }
  });
});

// ---------- package.json(D7 · ⓪) ----------

describe('package.json(D7 scripts · ⓪ 의존)', () => {
  it('pk-1 build — 정확 · 이름이 build인 스크립트에 opennextjs-cloudflare 0 · prebuild · postbuild 0', () => {
    const scripts = record(readJsonObject('package.json', 'pk-1').scripts, 'pk-1 scripts = 객체');
    check(scripts.build === SCRIPTS.build, 'pk-1 scripts.build 정확(D7)');
    for (const [name, command] of Object.entries(scripts)) {
      if (name !== 'build') continue;
      check(
        typeof command === 'string' && !command.includes('opennextjs-cloudflare'),
        'pk-1 이름이 build인 스크립트에 opennextjs-cloudflare 0(OpenNext가 pnpm build를 부른다 — 재귀)',
      );
    }
    check(!Object.hasOwn(scripts, 'prebuild'), 'pk-1 prebuild 0');
    check(!Object.hasOwn(scripts, 'postbuild'), 'pk-1 postbuild 0');
  });

  it('pk-2 dev · start · typecheck · test — D7 문자열 정확', () => {
    const scripts = record(readJsonObject('package.json', 'pk-2').scripts, 'pk-2 scripts = 객체');
    for (const name of ['dev', 'start', 'typecheck', 'test']) {
      check(scripts[name] === SCRIPTS[name], `pk-2 scripts.${name} 정확(D7)`);
    }
  });

  it('pk-3 의존(⓪ 산출 회귀 고정 · T100 보정) — dependencies · devDependencies 키 · 판 꼴 · 금지 이름 0(@sentry/*는 dependencies의 @sentry/nextjs 하나만) · engines 없음', () => {
    const pkg = readJsonObject('package.json', 'pk-3');
    const dependencies = record(pkg.dependencies, 'pk-3 dependencies = 객체');
    expect(keysOf(dependencies), 'pk-3 dependencies 키 집합').toEqual(sorted(DEPENDENCIES));
    for (const [name, range] of Object.entries(dependencies)) {
      check(typeof range === 'string' && EXACT_VERSION.test(range), `pk-3 dependencies.${name} 정확 판 꼴`);
    }
    const devDependencies = record(pkg.devDependencies, 'pk-3 devDependencies = 객체');
    expect(keysOf(devDependencies), 'pk-3 devDependencies 키 집합').toEqual(sorted(DEV_DEPENDENCIES));
    for (const [name, range] of Object.entries(devDependencies)) {
      if (name === 'vitest') check(range === '^5.0.5', 'pk-3 devDependencies.vitest === ^5.0.5');
      else if (name === '@jt/content') check(range === 'workspace:*', 'pk-3 devDependencies.@jt/content === workspace:*');
      else check(typeof range === 'string' && EXACT_VERSION.test(range), `pk-3 devDependencies.${name} 정확 판 꼴`);
    }
    for (const field of ['dependencies', 'devDependencies', 'optionalDependencies', 'peerDependencies']) {
      if (!Object.hasOwn(pkg, field)) continue;
      for (const name of Object.keys(record(pkg[field], `pk-3 ${field} = 객체`))) {
        check(!isForbiddenDependency(name, field), `pk-3 ${field} 금지 이름 0(${name})`);
      }
    }
    check(!Object.hasOwn(pkg, 'engines'), 'pk-3 engines 없음(루트가 정한다)');
  });
});
