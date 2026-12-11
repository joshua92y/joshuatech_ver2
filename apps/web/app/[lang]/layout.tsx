// apps/web/app/[lang]/layout.tsx — T091(D11 · C-19): 루트 레이아웃 — <html lang data-jt-app="web">(v2 표식 — e2e/lib/site.ts:49).
// 세 로케일을 빌드 때 모두 만든다(generateStaticParams · dynamicParams = false — 그 밖 경로는 내장 404 · C-10). params는 Promise다(Next 16).
// 토큰 CSS 셋을 primitive → semantic → component 순으로 싣는다(D12). 메타데이터 = 사전 site.title · site.description + 아이콘 /icon.svg
//   (public 정적 자산 — 브라우저의 기본 아이콘 요청이 Worker 호출로 계상되지 않게 — C-19). metadataBase · hreflang alternates는 SP-2.
// viewport colorScheme = light dark: 캔버스(페이지 바탕)와 기본 글자색이 prefers-color-scheme을 따른다 — 토큰 CSS는 사용자 지정 속성만
//   담으므로(D12) dark에서 sys 글자색이 밝아질 때 바탕도 함께 어두워지게 하는 자리다.
// 언어 = URL 경로 · 테마 = prefers-color-scheme · 쿠키 · 저장소 0(web.md:35). 시험: tests/page.test.tsx pg-3–pg-6.

import type { Metadata, Viewport } from 'next';
import { notFound } from 'next/navigation';
import type { ReactNode } from 'react';

import '../../src/design/tokens/primitive.css';
import '../../src/design/tokens/semantic.css';
import '../../src/design/tokens/component.css';
import { getDictionary } from '../../src/i18n/dictionary';
import { isLocale, LOCALES } from '../../src/i18n/locales';

type LangParams = { params: Promise<{ lang: string }> };

export const dynamicParams = false;

export function generateStaticParams() {
  return LOCALES.map((lang) => ({ lang }));
}

export const viewport: Viewport = { colorScheme: 'light dark' };

export async function generateMetadata({ params }: LangParams): Promise<Metadata> {
  const { lang } = await params;
  if (!isLocale(lang)) notFound();
  const dict = getDictionary(lang);
  return { title: dict.site.title, description: dict.site.description, icons: { icon: '/icon.svg' } };
}

export default async function RootLayout({ children, params }: LangParams & { children: ReactNode }) {
  const { lang } = await params;
  if (!isLocale(lang)) notFound();
  return (
    <html lang={lang} data-jt-app="web">
      <body>{children}</body>
    </html>
  );
}
