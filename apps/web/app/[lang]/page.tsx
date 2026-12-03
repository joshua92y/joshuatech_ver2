// apps/web/app/[lang]/page.tsx — T091(D11 · AC2 · AC5): hello 페이지 — 프로젝트 소개 · 학습 노트 목록(번역 없음 배지) · 로케일 전환(Nav).
// 세 로케일을 빌드 때 모두 만든다(generateStaticParams · dynamicParams = false — 레이아웃과 같은 꼴). params는 Promise다(Next 16).
// 노트 = getStudyNotes(lang)(생성 산출물 · 모드 가드 — src/content/notes.ts). 요청 언어의 번역이 없으면 ko 원본 항목이 오고 NoteCard가 배지를 단다.
// 0편이면 사전 notes.empty. 제목 순서 h1(사이트) → h2(절) → h3(노트 — NoteCard). 상세 페이지 · 인증 UI는 없다(SP-2 · T092 — C-11).
// 언어 = URL 경로 · 쿠키 · 저장소 0(web.md:35). 시험: tests/page.test.tsx pg-1 · pg-2 · pg-4 · pg-5 · pg-7.

import { notFound } from 'next/navigation';

import { getStudyNotes } from '../../src/content/notes';
import { Layout } from '../../src/design/components/Layout';
import { Nav } from '../../src/design/components/Nav';
import { NoteCard } from '../../src/design/components/NoteCard';
import { getDictionary } from '../../src/i18n/dictionary';
import { isLocale, LOCALES } from '../../src/i18n/locales';

export const dynamicParams = false;

export function generateStaticParams() {
  return LOCALES.map((lang) => ({ lang }));
}

export default async function Page({ params }: { params: Promise<{ lang: string }> }) {
  const { lang } = await params;
  if (!isLocale(lang)) notFound();
  const dict = getDictionary(lang);
  const notes = getStudyNotes(lang);
  const labels = { translationMissing: dict.notes.translationMissing, readingTime: dict.notes.readingTime };
  return (
    <Layout
      header={<Nav lang={lang} label={dict.nav.label} localeNames={dict.nav.locale} />}
      footer={<p>{dict.footer.text}</p>}
    >
      <h1>{dict.site.title}</h1>
      <section aria-labelledby="project-heading">
        <h2 id="project-heading">{dict.project.heading}</h2>
        <p>{dict.project.body}</p>
      </section>
      <section aria-labelledby="notes-heading">
        <h2 id="notes-heading">{dict.notes.heading}</h2>
        {notes.length === 0 ? (
          <p>{dict.notes.empty}</p>
        ) : (
          <ul>
            {notes.map((note) => (
              <li key={note.slug}>
                <NoteCard note={note} lang={lang} labels={labels} />
              </li>
            ))}
          </ul>
        )}
      </section>
    </Layout>
  );
}
