// apps/web/src/design/components/Badge.tsx — T091(D11 · FR-031): 배지 — 표시 전용. 뿌리 = <span> · data-* 속성만 통과 · 자식 그대로.
// tone = neutral(기본) · notice(번역 없음 같은 알림). 값은 Badge.module.css의 컴포넌트 토큰만 쓴다(D12 — 날 리터럴 · 인라인 스타일 0).
// 시험: tests/components.test.tsx cp-1 · tests/tokens.test.ts tk-5.

import type { ReactNode } from 'react';

import styles from './Badge.module.css';

/** 통과시키는 속성 — data-* 만(표식 · 판정 훅). 스타일 속성은 받지 않는다(D12) */
type DataAttributes = { [name: `data-${string}`]: string | undefined };

export type BadgeProps = DataAttributes & {
  children: ReactNode;
  tone?: 'neutral' | 'notice';
};

export function Badge({ children, tone = 'neutral', ...data }: BadgeProps) {
  const className = tone === 'notice' ? `${styles.badge} ${styles.notice}` : styles.badge;
  return (
    <span className={className} {...data}>
      {children}
    </span>
  );
}
