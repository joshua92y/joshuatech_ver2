import type { NextConfig } from 'next';

// apps/web/next.config.ts — T091 · OpenNext lean(ADR 0004 · ADR 0011). 기본값에서 벗어나는 키만 둔다.
// cacheComponents · experimental 키는 두지 않는다: Cache Components는 dynamicParams와 함께 쓸 수 없고(Next 문서),
// @opennextjs/cloudflare 1.20.19 빌드가 「not fully supported」 경고를 낸다.
const nextConfig: NextConfig = {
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
};

export default nextConfig;
