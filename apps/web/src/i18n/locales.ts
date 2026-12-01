// apps/web/src/i18n/locales.ts — T091(D10): 사이트 로케일 — URL 경로 접두(/ko · /en · /ja — .claude/rules/web.md 「i18n」).
// 형 Lang은 @jt/content에서 import type으로만 가져온다. 값 LANGS는 가져오지 않는다(web.md:14 · 경계 가드 C-4) —
//   두 목록의 같음(순서 포함)은 tests/i18n.test.ts dc-4가 고정한다. `satisfies`는 이 목록의 각 값이 Lang인지 형 검사로 본다.
// 순수 모듈이다(I/O · 전역 상태 0).

import type { Lang } from '@jt/content';

export const LOCALES = ['ko', 'en', 'ja'] as const satisfies readonly Lang[];

/** 사이트 로케일인가 — 정확히 같은 글자열만(대소문자 · 앞뒤 공백 · 지역 하위 태그를 받지 않는다) */
export function isLocale(value: string): value is Lang {
  return (LOCALES as readonly string[]).includes(value);
}
