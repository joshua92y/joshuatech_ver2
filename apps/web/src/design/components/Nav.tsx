// apps/web/src/design/components/Nav.tsx — T091(D11 · C-13): 로케일 전환 — 세 로케일을 next/link로 잇는다.
// prefetch={false}: 화면 진입 관찰 · 마우스 · 터치 프리페치를 하지 않는다(ADR 0004 「페이지 GET도 Worker 1회」 전제 — 설계 D11 판독).
//   클릭 이동의 RSC 요청 하나는 남는다(페이지 이동 = 뷰). 프리페치를 켜는 것은 사용자 결정 전제를 바꾸는 일이라 여쭐 때만 한다.
// 루트 경로로 가는 링크는 두지 않는다(로케일 302 회피 — C-13). 현재 로케일은 aria-current="page" · 링크 글자는 그 언어의 자기 이름(lang · hrefLang).
// 형은 @jt/content에서 import type으로만 가져온다(web.md:14). 시험: tests/components.test.tsx cp-3(next/link 대역) · tests/page.test.tsx pg-1.

import type { Lang } from '@jt/content';
import Link from 'next/link';

import { LOCALES } from '../../i18n/locales';
import styles from './Nav.module.css';

export type NavProps = {
  lang: Lang;
  /** nav aria-label(사전 nav.label) */
  label: string;
  /** 로케일마다 그 언어의 자기 이름(사전 nav.locale) */
  localeNames: Readonly<Record<Lang, string>>;
};

export function Nav({ lang, label, localeNames }: NavProps) {
  return (
    <nav aria-label={label}>
      <ul className={styles.list}>
        {LOCALES.map((locale) => (
          <li key={locale}>
            <Link
              href={`/${locale}`}
              prefetch={false}
              hrefLang={locale}
              lang={locale}
              aria-current={locale === lang ? 'page' : undefined}
              className={styles.link}
            >
              {localeNames[locale]}
            </Link>
          </li>
        ))}
      </ul>
    </nav>
  );
}
