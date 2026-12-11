// apps/web/src/i18n/negotiate.ts — T091(FR-027 · D10): Accept-Language → Lang. 순수 함수다(I/O · 전역 상태 0).
//   소비자 = app/route.ts(GET / → 302 /<lang>). 시험 = tests/root-route.test.ts rt-1–rt-3.
// 꼴: RFC 9110 §12.5.4(Accept-Language = #( language-range [ weight ] )) · §12.4.2(weight = OWS ";" OWS "q=" qvalue ·
//   qvalue = 0[.ddd] | 1[.000]) · RFC 4647 §2.1(language-range = 1*8ALPHA *("-" 1*8alphanum) / "*").
//   ABNF 글자열은 대소문자를 가리지 않는다(RFC 5234 §2.3) — 「Q=」도 받는다.
// 설계 D10: 쉼표로 나눈 앞 32항목만 본다(Worker CPU 상한 — 긴 헤더 방어) · 꼴 밖 항목은 버린다 · q 내림차순 · 같으면 원래
//   순서 · q=0은 제외 · *는 건너뛴다 · 범위의 주 태그(첫 - 앞)를 대소문자 무관으로 LOCALES와 맞춘다 · 맞는 것이 없으면 ko.

import type { Lang } from '@jt/content';

import { isLocale } from './locales';

/** 앞에서부터 보는 항목 수(설계 D10) */
const MAX_ITEMS = 32;
/** 맞는 것이 없을 때(FR-027 「없으면 /ko」) */
const DEFAULT_LANG: Lang = 'ko';
/** 항목 꼴(앞뒤 OWS를 걷은 뒤) — 1 = 범위 또는 * · 2 = qvalue(선택). 하위 태그마다 `-`로 시작해 되돌아감이 선형이다. */
const ITEM = /^(\*|[A-Za-z]{1,8}(?:-[A-Za-z0-9]{1,8})*)(?:[ \t]*;[ \t]*[qQ]=(0(?:\.[0-9]{0,3})?|1(?:\.0{0,3})?))?$/;

/** OWS = SP · HTAB(RFC 9110 §5.6.3) */
function isOws(code: number): boolean {
  return code === 0x20 || code === 0x09;
}

/** 앞뒤 OWS를 걷는다 — 색인으로 걷는다(긴 공백열에서도 선형 · 정규식 되돌아감 0) */
function trimOws(text: string): string {
  let start = 0;
  let end = text.length;
  while (start < end && isOws(text.charCodeAt(start))) start += 1;
  while (end > start && isOws(text.charCodeAt(end - 1))) end -= 1;
  return text.slice(start, end);
}

/** qvalue(꼴 검사를 지난 글자열 · 없으면 q=1) → 천분율 정수 0–1000(부동소수 비교를 피한다) */
function toPermille(qvalue: string | undefined): number {
  if (qvalue === undefined || qvalue.startsWith('1')) return 1000;
  return Number(qvalue.slice(2).padEnd(3, '0'));
}

/**
 * Accept-Language 헤더 값(없으면 null)에서 사이트 로케일 하나를 고른다. q가 가장 큰 맞는 항목을 고르고, q가 같으면 먼저 온
 * 항목을 고른다(q 내림차순 안정 정렬 뒤 첫 맞춤과 같다). 던지지 않는다.
 */
export function negotiate(header: string | null): Lang {
  if (header === null) return DEFAULT_LANG;
  let best: Lang = DEFAULT_LANG;
  let bestPermille = 0;
  for (const raw of header.split(',', MAX_ITEMS)) {
    const match = ITEM.exec(trimOws(raw));
    if (match === null) continue; // 꼴 밖 — 그 항목을 버린다
    const range = match[1];
    const qvalue: string | undefined = match[2];
    if (range === '*') continue; // *는 건너뛴다
    const permille = toPermille(qvalue);
    if (permille === 0) continue; // q=0은 제외
    const dash = range.indexOf('-');
    const primary = (dash === -1 ? range : range.slice(0, dash)).toLowerCase();
    if (isLocale(primary) && permille > bestPermille) {
      best = primary;
      bestPermille = permille;
    }
  }
  return best;
}
