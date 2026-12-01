// apps/web/src/design/components/Card.tsx — T091(D11 · FR-031): 카드 — 표시 전용. 뿌리 = <article> · data-* 속성만 통과 · 자식 그대로.
// 값은 Card.module.css의 컴포넌트 토큰만 쓴다(D12 — 날 리터럴 · 인라인 스타일 0). 시험: tests/components.test.tsx cp-1 · tests/tokens.test.ts tk-5.

import type { ReactNode } from 'react';

import styles from './Card.module.css';

/** 통과시키는 속성 — data-* 만(표식 · 판정 훅). 스타일 속성은 받지 않는다(D12) */
type DataAttributes = { [name: `data-${string}`]: string | undefined };

export type CardProps = DataAttributes & {
  children: ReactNode;
};

export function Card({ children, ...data }: CardProps) {
  return (
    <article className={styles.card} {...data}>
      {children}
    </article>
  );
}
