// apps/web/app/api/proxy/[pod]/[...path]/route.ts — BFF 라우트(계약 bff-api.md 표 · 설계 t092 D5): 어댑터에 위임만 한다.
import { bffRoute } from '../../../../../src/lib/bff-adapter';

export const dynamic = 'force-dynamic';

// 표준 메서드 일곱을 모두 같은 핸들러로 받는다 — 계약 행 밖 메서드는 gateway가 404 not_found로 답한다.
// HEAD를 export하지 않으면 Next가 GET 핸들러를 대신 돌린다(쿠키 설정 · 코드 교환 · 상류 호출이 HEAD로 일어난다).
const handler = bffRoute('proxy');
export const GET = handler;
export const HEAD = handler;
export const OPTIONS = handler;
export const POST = handler;
export const PUT = handler;
export const PATCH = handler;
export const DELETE = handler;
