// apps/web/app/route.ts — T091(FR-027 · h-4): GET / → 302 /<lang>(Accept-Language 협상 — 맞는 것이 없으면 /ko).
// 페이지 라우트가 아니라 Route Handler다 — .claude/rules/web.md 「i18n」의 페이지 라우트 규칙과 모순 없음(t086 D11).
// BFF 밖 유일한 서버 경로다 — 상태 · 쿠키 · 상류 호출 0, 요청 헤더만 읽는다(web.md · contracts/bff-api.md :3 · :97 「T091 보정」 · ADR 0011).
// 응답 꼴(설계 D10 · C-7): 상대 location(호스트 헤더 · 프록시 origin에 기대지 않는다 — RFC 9110은 상대 참조를 허용) ·
//   vary: accept-language(표준 의미) · cache-control: no-store(존 Cache Rule이 `/`를 덮어도 다른 로케일로 가는 302가 캐시되지 않게 —
//   Cloudflare 캐시는 Vary를 거의 보지 않는다). Next의 리디렉트 도우미는 기본 307이고 절대 URL만 받아 쓰지 않는다 — 표준 Response.
// 시험: tests/root-route.test.ts rt-1(ROOT_CASES — e2e/lib/site.ts:158–:166) · rt-4(원문 정적 판독).

import { negotiate } from '../src/i18n/negotiate';

export const dynamic = 'force-dynamic';

export function GET(request: Request): Response {
  const lang = negotiate(request.headers.get('accept-language'));
  return new Response(null, {
    status: 302,
    headers: { location: `/${lang}`, vary: 'accept-language', 'cache-control': 'no-store' },
  });
}
