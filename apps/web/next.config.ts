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
  // OpenNext workerd 안내(https://opennext.js.org/cloudflare/howtos/workerd)가 jose를 workerd 전용 코드가 있는 패키지 목록에 두고
  // 그런 패키지를 이 키에 넣으라고 한다. 이 키는 Next 서버 번들러만 jose를 건너뛰게 하고, OpenNext esbuild 단계가 jose를
  // Worker 번들에 넣는다 — 「Workers에는 node_modules가 없어 external이면 실행이 실패한다」는 이 조합에 해당하지 않는다.
  // 참고(2026-11-30): jose 6.x exports에는 workerd 조건이 없다(webapi 단일 빌드). 효과 확인 = VD-T089-5(T092).
  serverExternalPackages: ['jose'],
  // next build 형 검사는 시험을 뺀 설정으로 한다 — T089 시험 파일의 알려진 형 오류(T092에서 정리)가 빌드를 막지 않게(T091 설계 D7).
  typescript: { tsconfigPath: './tsconfig.build.json' },
  // X-Powered-By: Next.js · X-OpenNext: 1 응답 헤더를 내지 않는다.
  poweredByHeader: false,
};

export default nextConfig;
