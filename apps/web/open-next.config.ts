import { defineCloudflareConfig } from '@opennextjs/cloudflare';
import staticAssetsIncrementalCache from '@opennextjs/cloudflare/overrides/incremental-cache/static-assets-incremental-cache';

// apps/web/open-next.config.ts — T091 · ADR 0004 lean: 캐시는 static-assets incremental cache + cache interception만.
// 재검증 · 큐 · 태그 캐시 · 퍼지는 쓰지 않는다(기본 dummy) — 페이지는 전부 프리렌더(완전 정적)다.
// interception 폴백(enableCacheInterception: false)의 조건 · 순서는 ADR 0011(원인별).
export default defineCloudflareConfig({
  incrementalCache: staticAssetsIncrementalCache,
  enableCacheInterception: true,
});
