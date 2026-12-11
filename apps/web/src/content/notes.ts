// apps/web/src/content/notes.ts — T091(D8): 생성 산출물 접근 — 서버 컴포넌트 전용(페이지가 부른다).
// study 세 파일과 표식 _content-gen.json을 정적 import한다. 생성 = scripts/gen-content.mts(package.json build · dev · typecheck 사슬)
//   · 산출 자리 src/generated/content/는 gitignore다. 산출 항목은 메타만 싣는다(html · headings · sources 0 — D8).
// getStudyNotes는 맨 먼저 모드 가드(assertArtifactMode)를 부른다 — NODE_ENV가 production인 빌드(next build)가 development 산출이나
//   표식 없는 산출로 프리렌더하면 그 자리에서 던져 빌드가 실패한다(〔B-4〕). 그 값은 빌드가 글자로 바꿔 넣는다.
// 형은 @jt/content에서 import type으로만 만든다(web.md:14 — 값 import 0). JSON 추론이 넓어(lang: string) 단언을 한 곳에만 둔다
//   — 항목 꼴은 생성기 시험(gc-2)이 고정한다.
// 시험: tests/notes.test.ts nt-3(원문 판독) · tests/page.test.tsx(이 모듈은 vi.mock).

import type { ContentItem, Frontmatter, Lang } from '@jt/content';

import meta from '../generated/content/_content-gen.json';
import studyEn from '../generated/content/study.en.json';
import studyJa from '../generated/content/study.ja.json';
import studyKo from '../generated/content/study.ko.json';
import { assertArtifactMode } from './artifact-mode';

/** 생성 산출 항목 하나(D8 항목 꼴) — data = 프런트매터에서 sources만 뺀 것 */
export type ContentMeta = Pick<ContentItem, 'collection' | 'slug' | 'lang' | 'translations' | 'readingTime'> & {
  data: Omit<Frontmatter, 'sources'>;
};

/** 로케일 → study 항목(요청 언어의 번역이 없으면 ko 원본 항목 — 로더 규칙) */
const STUDY = { ko: studyKo, en: studyEn, ja: studyJa } as Readonly<Record<Lang, readonly ContentMeta[]>>;

export function getStudyNotes(lang: Lang): readonly ContentMeta[] {
  assertArtifactMode(meta, process.env.NODE_ENV);
  return STUDY[lang];
}
