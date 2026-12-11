// apps/web/src/design/components/NoteCard.tsx — T091(D11 · AC2 · AC5): 학습 노트 카드 = Card + Badge. 표식 정본 = e2e/lib/site.ts:240–:254(h-2 · h-5).
// 뿌리 Card(<article>) 하나에만 data-note-slug · data-note-lang을 둔다 — slug별 요소가 정확히 하나여야 하고, h-5는 뿌리 그 요소의 언어를 본다.
// 안에는 제목(data-note-title) · <time>(pubDate 문자열 그대로 — C-21) · 태그 배지(data-note-tag)를 한 번씩만 그린다. updatedDate 등
//   다른 <time>은 그리지 않는다. 번역 없음 배지(data-translation-missing — 판정은 글자가 아니라 속성)는 노트 언어가 요청 언어와 다를 때만 하나 둔다.
// 상세 페이지가 없어(SP-2) 제목은 링크가 아니다 — 노트에서 생기는 프리페치 0.
// 형은 @jt/content에서 import type으로만 가져온다(web.md:14). 시험: tests/components.test.tsx cp-2 · tests/page.test.tsx pg-1 · pg-2.

import type { ContentItem, Frontmatter, Lang } from '@jt/content';

import { Badge } from './Badge';
import { Card } from './Card';

/** 카드가 읽는 노트 꼴 — 생성 산출 항목(src/content/notes.ts ContentMeta)이 그대로 맞는다 */
export type NoteCardNote = Pick<ContentItem, 'slug' | 'lang' | 'readingTime'> & {
  data: Pick<Frontmatter, 'title' | 'description' | 'pubDate' | 'tags'>;
};

/** 요청 언어의 사전 문구 — readingTime은 {minutes} 자리표시를 품는다(src/i18n/*.json notes.*) */
export type NoteCardLabels = {
  translationMissing: string;
  readingTime: string;
};

export type NoteCardProps = {
  note: NoteCardNote;
  /** 요청(페이지) 언어 */
  lang: Lang;
  labels: NoteCardLabels;
};

const MINUTES = '{minutes}';

export function NoteCard({ note, lang, labels }: NoteCardProps) {
  const { title, description, pubDate, tags } = note.data;
  const missing = note.lang !== lang;
  return (
    <Card data-note-slug={note.slug} data-note-lang={note.lang}>
      <h3 data-note-title="">{title}</h3>
      <p>{description}</p>
      <p>
        <time dateTime={pubDate}>{pubDate}</time> · {labels.readingTime.replaceAll(MINUTES, String(note.readingTime))}
      </p>
      {tags.length > 0 || missing ? (
        <p>
          {tags.map((tag, index) => (
            <Badge key={index} data-note-tag={tag}>
              {tag}
            </Badge>
          ))}
          {missing ? (
            <Badge tone="notice" data-translation-missing="">
              {labels.translationMissing}
            </Badge>
          ) : null}
        </p>
      ) : null}
    </Card>
  );
}
