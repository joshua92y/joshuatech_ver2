'use client';

// apps/web/src/design/components/CdnImage.tsx — T091(FR-030 · C-12): next/image 감싸개. 변환 URL이 실패하면 원본으로 한 번 바꾸는
//   onError 처리기(src/lib/image-fallback.ts)만 더한다. 로더는 설정(next.config.ts images.loaderFile)이 고른다.
// 소비자 0 — hello 페이지에는 이미지가 없다(설계 D13 · D18 FR-031 읽기). 첫 소비자는 SP-2다.
// import는 next/image · ../../lib/image-fallback 둘뿐이다(설계 D13 · bd-5 — 'use client' 파일의 사전 · 생성 · JSON import 0).
// props 형에서 loader · onError를 뺀다 — 설정 밖에서 로더를 고르거나 소비자의 onError가 조용히 덮이는 일을 형 검사에서 막는다.

import Image from 'next/image';
import type { ImageProps } from 'next/image';

import { handleImageError } from '../../lib/image-fallback';

export function CdnImage(props: Omit<ImageProps, 'loader' | 'onError'>) {
  return <Image {...props} onError={(event) => handleImageError(event.currentTarget)} />;
}
