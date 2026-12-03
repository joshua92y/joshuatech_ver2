// apps/web/src/lib/image-fallback.ts — T091(FR-030 · C-12): next/image `onError`의 순수 처리기(DOM 없이 시험 —
//   tests/image-fallback.test.ts il-1–il-3). 감싸개 = src/design/components/CdnImage.tsx.
// 설계: specs/003-platform-foundation/design/t091-design.md D13 · 계약: contracts/bff-api.md 「이미지 로더」(fallbackSrc).
// 변환 URL(cdn.joshuatech.dev/cdn-cgi/image/…)을 받다가 실패하면 원본으로 한 번 바꾼다. 원본도 실패하면 아무것도 쓰지 않는다 —
//   DOM은 같은 값을 다시 써도 이미지를 다시 받으므로, 쓰기 0이 끝없는 재시도 0의 조건이다.
// src/lib/ 안의 표시 코드는 image-loader.ts와 이 파일 둘뿐이다(설계 D17).

import { fallbackSrc } from './image-loader';

/**
 * `fallbackSrc(currentSrc || src)`가 원본이고 지금 src와 다르면 srcset을 비우고 src를 원본으로 바꾼 뒤 true.
 * 아니면 아무것도 쓰지 않고 false. srcset을 먼저 비운다 — 남아 있으면 브라우저가 src 대신 srcset 후보를 고른다.
 */
export function handleImageError(target: { currentSrc: string; src: string; srcset: string }): boolean {
  const original = fallbackSrc(target.currentSrc || target.src);
  if (original === null || original === target.src) return false;
  target.srcset = '';
  target.src = original;
  return true;
}
