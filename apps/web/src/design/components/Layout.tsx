// apps/web/src/design/components/Layout.tsx — T091(D11 · FR-031): 페이지 뼈대 — header · main · footer 자리(props slot).
// 반응형 slot 체계는 SP-2(FR-031). 값은 Layout.module.css의 컴포넌트 토큰만 쓴다(D12). 시험: tests/components.test.tsx cp-4.

import type { ReactNode } from 'react';

import styles from './Layout.module.css';

export type LayoutProps = {
  header: ReactNode;
  footer: ReactNode;
  children: ReactNode;
};

export function Layout({ header, footer, children }: LayoutProps) {
  return (
    <div className={styles.layout}>
      <header>{header}</header>
      <main className={styles.main}>{children}</main>
      <footer className={styles.footer}>{footer}</footer>
    </div>
  );
}
