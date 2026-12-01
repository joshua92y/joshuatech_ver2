// packages/content/src/node-only.js — T091(설계 D9 ② · C-3 ①): 조건부 exports에서 Node 밖 조건(react-server · browser · worker ·
//   workerd · edge-light)이 가리키는 모듈. import되면 고정 문구 하나로 던진다(값 0).
// 파일 이름 자체가 진단이다 — 번들러(Turbopack · OpenNext esbuild)의 값 import 오류가 이 파일 이름을 보인다.
// 페이지 · 레이아웃은 생성 산출물만 import하고 @jt/content에서는 많아야 import type을 쓴다(.claude/rules/web.md). Node 실행(생성 단계)
//   · vitest(node) · TypeScript(moduleResolution bundler)는 default 조건(./src/index.ts)을 고른다.
// 시험: apps/web/tests/boundary.test.ts bd-4.

throw new Error('@jt/content is Node-only: pages import the generated artifacts and at most import type from it (web.md; T091)');
