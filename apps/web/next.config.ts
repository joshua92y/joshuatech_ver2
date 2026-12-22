import { existsSync } from 'node:fs';
import { join } from 'node:path';

import type { NextConfig } from 'next';
import { withSentryConfig } from '@sentry/nextjs/config';

// apps/web/next.config.ts — T091 · OpenNext lean(ADR 0004 · ADR 0011). 기본값에서 벗어나는 키만 둔다.
// cacheComponents · experimental 키는 두지 않는다: Cache Components는 dynamicParams와 함께 쓸 수 없고(Next 문서),
// @opennextjs/cloudflare 1.20.19 빌드가 「not fully supported」 경고를 낸다.
// T100(US7 · 설계 t100-design.md D7 · U-7 (a)): Sentry 소스맵 업로드 전용 래핑 — withSentryConfig는 빌드 전용 엔트리 @sentry/nextjs/config에서
//   가져온다(루트 @sentry/nextjs import 0 · 서버 SDK 0 — 시험 sn-2). 래퍼는 입력 설정 · 옵션 객체를 직접 바꾸므로 둘 다 팩터리로 만들고
//   호출마다 새 객체를 넘긴다. 기본 내보내기 = Next가 부르는 함수(Next 16.4.6 설정 적재기는 기본 내보내기만 쓴다 — 이름 내보내기는 시험용).
//   래핑 뒤 서버에 닿는 것은 기본 설정 값으로 되돌린다(restoreServerTouching — C-5 보정). 래핑 결과의 불변식 = tests/sentry-config.test.ts sn-5.
//   빌드 뒤 훅의 행동(토큰 × 릴리스 이름 네 조합 + 공백만 토큰의 CLI 부름 · 맵 삭제 · 업로드 대상의 cwd 무관 · distDir 이름 · 업로드 실패 때도 맵 삭제)
//   = sn-6(리뷰 r3 · r4 — 실제 훅을 권한 모델로 쓰기를 묶은 자식 node에서 부른다). 업로드 실패는 오늘 빌드를 실패시키지 않는다(번들러 플러그인이
//   CLI 오류를 회복 가능으로 다룬다 — sn-6c) · 실패를 배포 실패로 볼지는 배포 워크플로 T093 몫.

/** 래퍼 옵션 형(withSentryConfig의 둘째 인자 — /config import 하나로 값과 형을 함께 얻는다) */
type SentryBuildOptions = NonNullable<Parameters<typeof withSentryConfig>[1]>;

/** Next의 빌드 뒤 훅 형(Next 16.4.6 config-shared.d.ts — metadata = { projectDir, distDir(절대 — build/index.js의 join(dir, distDir 설정)) }) */
type AfterProductionCompile = NonNullable<NonNullable<NextConfig['compiler']>['runAfterProductionCompile']>;

/**
 * 업로드에 내놓는 브라우저 청크 디렉터리(distDir 기준) — 래퍼의 Turbopack 기본 목록(@sentry/nextjs 11.23.0 getBuildPluginOptions.js:84–89 =
 * <distDir>/server + static/chunks + 있으면 static/immutable/chunks)에서 서버 디렉터리만 뺀 것. static/immutable/chunks는 Next 16.3+가 어댑터의
 * supportsImmutableAssets로 내는 자리다(@opennextjs/cloudflare 1.20.19는 켜지 않는다 — 지금 빌드에는 없다).
 */
const CLIENT_CHUNK_DIRS: ReadonlyArray<readonly string[]> = [
  ['static', 'chunks'],
  ['static', 'immutable', 'chunks'],
];

/** distDir 아래 브라우저 청크 디렉터리 가운데 있는 것만(래퍼 기본 목록과 같은 existsSync 거르기 — 없는 디렉터리는 CLI에 넘기지 않는다) */
function clientChunkDirs(distDir: string): string[] {
  return CLIENT_CHUNK_DIRS.map((parts) => join(distDir, ...parts)).filter((dir) => existsSync(dir));
}

/** 기본 설정(Sentry 래핑 전) — 호출마다 새 객체. nc-1–nc-4가 이것을 읽는다 */
export function createBaseConfig(): NextConfig {
  return {
    // FR-030 · contracts/bff-api.md 「이미지 로더」 · T089 G14: next/image 커스텀 로더(cdn.joshuatech.dev/cdn-cgi/image/…).
    // images.unoptimized는 두지 않는다 — 켜면 Next가 로더를 부르지 않는다(Next 16.4.6 get-img-props · ADR 0011).
    images: {
      loader: 'custom',
      loaderFile: './src/lib/image-loader.ts',
    },
    // 지우지 않는다(.claude/rules/web.md · contracts/bff-api.md 「번들 예산」 · FR-027).
    // OpenNext workerd 안내(https://opennext.js.org/cloudflare/howtos/workerd)가 jose를 이 키에 넣을 패키지 목록에 둔다.
    // jose 6.x는 exports에 workerd 조건이 없는 webapi 단일 빌드다 — 이 키는 Next 서버 번들러가 jose를 외부 import로 남기게 할 뿐이고,
    // OpenNext esbuild 단계가 그 import를 풀어 Worker 번들에 넣는다(실측 T092 VD-T089-5: Turbopack이 jose-<hash> 외부 이름과
    // .next/node_modules 링크로 남기고, OpenNext esbuild가 jose dist/webapi를 handler.mjs에 넣는다 — 번들 코드 모듈은 worker.js 하나).
    serverExternalPackages: ['jose'],
    // next build 형 검사는 시험을 뺀 설정으로 한다(빌드 범위 = 제품 코드). 시험까지 보는 검사는 typecheck 스크립트의 둘째 tsc다(T092).
    typescript: { tsconfigPath: './tsconfig.build.json' },
    // X-Powered-By: Next.js · X-OpenNext: 1 응답 헤더를 내지 않는다.
    poweredByHeader: false,
    // T100 D7: 클라이언트 소스맵. 래퍼는 업로드 자격이 있고 이 값이 없을 때만 켠다 — 미리 고정해 토큰 유무가 래핑 결과를 바꾸지 않게 한다.
    // 맵은 Turbopack 빌드 뒤 훅이 지운다(sourcemaps.delete — 토큰 없는 빌드도 · <distDir>/static만 · 주석도) · 서버 맵은 남는다(서버 번들 가드 (i)의 증거).
    productionBrowserSourceMaps: true,
  };
}

/**
 * Sentry 빌드 옵션(소스맵 업로드 · 릴리스 전용 — D7 표) — 호출마다 새 객체. 자격은 env SENTRY_AUTH_TOKEN에서만 읽는다
 * (배포 job의 build 스텝 env — D9 · 파일 0: .env.sentry-build-plugin 금지 — 번들러 플러그인이 그 값을 process.env에 싣는다).
 */
export function createSentryBuildOptions(): SentryBuildOptions {
  const sha = process.env.GITHUB_SHA;
  const releaseName = sha ? `web@${sha}` : undefined;
  // 토큰 관문(리뷰 r2 · r3): 토큰은 릴리스 이름(GITHUB_SHA)이 있을 때만 env SENTRY_AUTH_TOKEN 값을 넘기고, 그 밖에는 빈 문자열을 넘긴다.
  //   undefined를 넘기면 안 된다 — 번들러 플러그인이 authToken ?? process.env.SENTRY_AUTH_TOKEN으로 토큰을 되찾는다(@sentry/bundler-plugins
  //   11.23.0 options-mapping.js:10). 그러면 이름이 없는 빌드에서 플러그인이 이름을 SENTRY_RELEASE · CI 커밋 env · git rev-parse HEAD 순으로 정하고
  //   (utils.js:193–204), 래퍼가 이름 없는 릴리스 설정에 setCommits: false를 싣지 않아(getBuildPluginOptions.js:137–153) 기본값(auto)으로
  //   release set-commits(로컬 git 이력의 커밋 · 작성자 이메일)와 sourcemap upload를 부른다(options-mapping.js:39–55 · build-plugin-manager.js:277 ·
  //   :326 — 실측 r3 · 시험 sn-6a). 빈 문자열이면 ??가 env로 넘어가지 않고, 플러그인은 「no auth token」으로 릴리스 · 업로드를 건너뛴다
  //   (build-plugin-manager.js:243 · upload-credentials.js:26) — CLI 클라이언트도 만들지 않는다. 이름 없는 빌드에서도 플러그인의 이름 찾기
  //   (git rev-parse HEAD 읽기 한 번)는 남는다(업로드 · 전송 0). 이 갈래들과 배포 갈래(토큰 + 이름 = create · finalize · upload)는 sn-6a가 고정한다.
  // env 값은 여기서 한 번 다듬는다(리뷰 r4): 공백만인 값은 없는 토큰이고(다듬지 않으면 빈 문자열 비교를 지나 CLI가 빈 자격으로 여섯 번
  //   불린다 — 실측 r4 · sn-6a) 넘기는 값은 다듬은 값이다(sn-5c).
  const envToken = (process.env.SENTRY_AUTH_TOKEN ?? '').trim();
  const authToken = releaseName === undefined ? '' : envToken;
  // 릴리스 생성 · 확정은 토큰과 이름이 다 있을 때만. create가 false면 래퍼는 설정 평가 때 이름을 release.name에서만 정한다 —
  // env 추정 · git rev-parse로 대신 채우지 않는다(설정 평가의 git 실행 0 — 시험 sn-5).
  const manageRelease = authToken !== '' && releaseName !== undefined;
  return {
    // US 지역(T096 실측) · 11.13에서 url 기본값이 빠졌다
    org: 'joshtech',
    project: 'joshuatech-web',
    sentryUrl: 'https://sentry.io/',
    authToken,
    // 번들러 플러그인 원격 측정 0
    telemetry: false,
    silent: !process.env.CI,
    // D7 ①: Next 16 Turbopack에서 기본으로 켜져 서버 의존성 계측 규칙 · 런타임 external을 더한다
    buildTimeInstrumentation: false,
    // 클라이언트 이름 매개변수화에는 페이지 경로만
    routeManifestInjection: { exclude: [/^\/api\//] },
    widenClientFileUpload: true,
    // delete = 클라이언트 맵 삭제(Turbopack 빌드 뒤 훅 — 토큰 · 업로드와 무관하게 <distDir>/static 아래 .map 삭제 + sourceMappingURL 주석 제거 ·
    //   서버 맵은 남는다 — handleRunAfterProductionCompile.js:39–42 · getBuildPluginOptions.js:112–115). assets = 설정 평가 때는 빈 목록이다:
    //   업로드 대상은 빌드 뒤 훅이 Next가 넘긴 distDir로 채운다(bindUploadAssets — cwd 기준 상대 경로면 다른 디렉터리에서 시작한 빌드가
    //   아무것도 올리지 않은 채 맵만 지운다 · 리뷰 r3). 채워지지 않은 채 훅이 돌면 플러그인이 「no-assets」로 업로드 0(build-plugin-manager.js:600 —
    //   실패 쪽으로 닫힘 · 서버 디렉터리를 올리는 래퍼 기본 목록으로 넘어가지 않는다).
    // ignore = 사후 debug ID 주입(대상 .next — 지금은 네이티브 debug ID라 돌지 않는다 · D7 ③)에서 서버 하위 트리를 뺀다.
    // sentry CLI 0.50.0의 ignore는 대상 디렉터리 기준 gitignore 꼴이라 업로드 대상 .next/server는 ignore로 뺄 수 없다 — 그래서 assets로 고른다.
    sourcemaps: { delete: true, assets: [], ignore: ['/server/'] },
    // set-commits 0(커밋 id · 메시지 · 작성자 이름 · 이메일을 Sentry에 올리지 않는다) · deploy 0 — 릴리스는 이름 · 생성 · 확정만(D7)
    release: { name: releaseName, create: manageRelease, finalize: manageRelease, setCommits: false, deploy: false },
    // webpack 갈래(next build --webpack · TURBOPACK 없음)에서 Sentry webpack 설정을 통째로 끈다 — 켜 두면 서버 컴파일에 route · page ·
    // layout · middleware를 서버 SDK import로 감싸는 로더 · 서버 맵 업로드 플러그인 · 서버 define이 붙는다(11.23.0 webpack.js:113–215 · 리뷰 r2).
    // 이 사이트의 빌드는 Turbopack이다(t091-design.md — webpack 모드는 쓰지 않는다). webpack 빌드에는 클라이언트 맵 삭제 훅도 없다(sn-5e) —
    // 「배포 assets 아래 .map 0」은 배포 워크플로(T093)의 관문 몫.
    webpack: { disableSentryConfig: true },
    // 사이트에 iframe · shadow DOM 0 · Replay 압축 끔(useCompression false — src/observability/sentry-client.ts)이라 압축 워커 코드도 뺀다
    bundleSizeOptimizations: { excludeDebugStatements: true, excludeReplayIframe: true, excludeReplayShadowDom: true, excludeReplayWorker: true },
  };
}

/** 래핑 뒤 서버에 닿는 것을 기본 설정 값으로 되돌린다(C-5 보정 — 리터럴이 아니라 기본 설정의 값 · 대입 꼴) */
function restoreServerTouching(wrapped: NextConfig): NextConfig {
  const base = createBaseConfig();
  // D7 ②: 래퍼가 서버 external 기본 22개를 덧붙인다 — 기본 설정 값으로.
  wrapped.serverExternalPackages = base.serverExternalPackages;
  // 래퍼가 experimental.clientTraceMetadata를 더한다(서버 SDK가 없어 쓰는 곳 0). 통째로 지우지 않고 기본 설정 값으로 되돌린다 —
  // ADR 0011 폭주 폴백 1(experimental.optimisticRouting: false)을 기본 설정에 넣으면 그 값이 그대로 남는다.
  if (base.experimental === undefined) delete wrapped.experimental;
  else wrapped.experimental = base.experimental;
  // 서버 값 주입 규칙(**/instrumentation.*): 그 파일을 만들지 않아 컴파일 효과는 0이고, 설정 직렬화(Worker 인라인 — D7 ⑤)만 키운다.
  const rules = wrapped.turbopack?.rules;
  if (rules !== undefined) delete rules['**/instrumentation.*'];
  return wrapped;
}

/**
 * 업로드 대상을 Next가 빌드 뒤 훅에 넘기는 distDir에 묶는다(리뷰 r3 — 맵 삭제와 같은 기준). 래퍼의 훅은 넘겨받은 옵션 객체를 부를 때 읽으므로
 * (getFinalConfigObjectBundlerUtils.js:91–98 → handleRunAfterProductionCompile → getBuildPluginOptions.js:203 sourcemaps.assets) 래퍼 훅 앞에서
 * 같은 객체의 sourcemaps.assets를 <distDir>/static/chunks(와 있으면 static/immutable/chunks)로 정한다. 훅이 없으면(webpack 갈래) 그대로 둔다.
 */
function bindUploadAssets(wrapped: NextConfig, options: SentryBuildOptions): NextConfig {
  const compiler = wrapped.compiler;
  const sentryHook = compiler?.runAfterProductionCompile;
  if (compiler === undefined || typeof sentryHook !== 'function') return wrapped;
  const hook: AfterProductionCompile = async (metadata) => {
    options.sourcemaps = { ...options.sourcemaps, assets: clientChunkDirs(metadata.distDir) };
    await sentryHook(metadata);
  };
  compiler.runAfterProductionCompile = hook;
  return wrapped;
}

/** Next가 부르는 설정 함수 — 부를 때마다 새 기본 설정 · 새 옵션으로 래핑한다(옵션 객체는 래퍼와 빌드 뒤 훅이 함께 쓴다) */
export default function nextConfig(): NextConfig {
  const options = createSentryBuildOptions();
  return bindUploadAssets(restoreServerTouching(withSentryConfig(createBaseConfig(), options)), options);
}
