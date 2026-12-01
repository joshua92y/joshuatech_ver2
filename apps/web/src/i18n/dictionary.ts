// apps/web/src/i18n/dictionary.ts — T091(D2 · D10 · D11): 정적 사전 접근(런타임 i18n 라이브러리 0 — .claude/rules/web.md 「i18n」).
// 형 Dictionary = ko.json의 꼴. en · ja를 같은 형 자리에 넣어 빠진 키를 형 검사가 잡는다 — JSON 모듈 값에는 초과 속성 검사가 없어서
//   양방향 키 동치 · 빈 값 0 · 자리표시 같음은 tests/i18n.test.ts dc-1–dc-3(런타임)이 본다.
// 서버 컴포넌트 전용이다 — 'use client' 파일은 이 모듈을 import하지 않는다(C-4). 형 Lang은 @jt/content에서 import type으로만 가져온다(web.md:14).
// 시험: tests/page.test.tsx pg-1 · pg-2 · pg-6(사전 문구가 페이지 · 메타데이터에 그대로 나온다).

import type { Lang } from '@jt/content';

import en from './en.json';
import ja from './ja.json';
import ko from './ko.json';

export type Dictionary = typeof ko;

const DICTIONARIES: Readonly<Record<Lang, Dictionary>> = { ko, en, ja };

export function getDictionary(lang: Lang): Dictionary {
  return DICTIONARIES[lang];
}
