---
status: accepted
date: 2026-11-30
decision-makers:
  - joshua92y
  - Claude (analysis)
---
# ADR 0011: 웹 프레임워크 판 고정 — Next.js 16.4 + @opennextjs/cloudflare 1.20.19 (ADR 0004의 판 고정 · prefetch 핀 규칙 대체)

<!-- 근거: 사용자 결정 2026-11-30(T091 전 질문 1 = (A) · 질문 2 = (가) · 질문 3 = (1) B-13 pnpm 신뢰 설정(판 규칙 2 · 3의 출처) · T091 U-2 = (가)), specs/003-platform-foundation/design/t091-design.md §0 · D3 · §3, ADR 0004(이 ADR이 부분 대체), spec FR-027 · FR-028 · FR-030 · SC-007 · Edge(OpenNext 서버 번들 초과 · RSC prefetch 폭주), plan A1 · A2 -->

## Context and Problem Statement

ADR 0004(2026-09-02)는 Next.js 16.3(≥ 16.3.3 — 보안 수정 라인) + OpenNext lean을 채택하고 16.3.4를 핀으로 두었으며, RSC prefetch 이슈(opennextjs-cloudflare #1334)를 전제로 한 핀 규칙과 Workers Free 압축 한도에 기댄 번들 예산 근거를 적었다. 2026-11-30 기준으로 그 전제가 바뀌었다.

- 16.3 라인은 16.3.8(2026-09-30)이 마지막이고, 2026-10-14 · 11-03 보안 수정은 16.4.x · 15.5.x에만 나왔다(https://nextjs.org/blog/november-2026-security-release · https://nextjs.org/support-policy). 16.3.x는 더 이상 보안 수정 라인이 아니다.
- @opennextjs/cloudflare 최신 1.20.19의 peer는 next `>=15.5.29 <16 || >=16.4.5` · wrangler `^4.148.0`이다(https://registry.npmjs.org/@opennextjs/cloudflare). 16.3.4를 peer로 받는 판은 1.20.6(2026-09-02)까지다.
- #1334는 1.20.7에서 고쳐졌고, ADR 0004가 기다리던 PR #1348은 병합 없이 닫혔다(https://github.com/opennextjs/opennextjs-cloudflare/issues/1334 · https://github.com/opennextjs/opennextjs-cloudflare/pull/1348). 남은 prefetch 위험은 Next 쪽 #100431(열림 — 307을 받는 리디렉트 링크나 미들웨어 rewrite 뒤 세그먼트 프리페치가 반복된다는 보고 · 우회 `experimental.optimisticRouting: false`)이다(https://github.com/vercel/next.js/issues/100431).
- @opennextjs/cloudflare 1.20.19는 `assets.run_worker_first`에 부정 패턴이 아닌 항목이 있으면 `assets.html_handling: "none"`을 요구하고, 없으면 Next 빌드를 시작하기 전에 멈춘다(https://unpkg.com/@opennextjs/cloudflare@1.20.19/dist/cli/build/utils/ensure-assets-config.js · https://unpkg.com/@opennextjs/cloudflare@1.20.19/dist/cli/build/build.js).
- Workers 압축 크기 한도(Free 3 MB · Paid 10 MB)가 2026-09-04에 폐지됐다. 남은 크기 한도는 비압축 64 MiB(전 플랜)이고 시작 시간 한도는 1초(Free = Paid)다(https://developers.cloudflare.com/changelog/post/2026-09-04-increased-worker-size-limit/ · https://developers.cloudflare.com/workers/platform/limits/). ADR 0004의 「Free 한도 3 MiB의 안전 마진」과 크기 관점의 「$5 탈출구」는 근거를 잃었다.
- ADR 0004 lean 줄의 두 문구가 승인된 spec과 글자 그대로 어긋난다. 「`images.unoptimized`」는 FR-030 · contracts/bff-api.md 「이미지 로더」의 `next/image` 커스텀 로더와 함께 둘 수 없고(`unoptimized`면 Next가 로더를 부르지 않는다), 「동적인 것은 BFF Route Handler만」은 같은 FR-027이 요구하는 `/` `Accept-Language` 302 Route Handler와 어긋난다.

판 고정을 다시 정하고, 낡은 근거와 두 문구의 읽는 법을 바로잡아야 한다. 승인된 spec · plan · tasks의 판 문구(16.3.4 · 1.20.5 · 4.127.1)는 고치지 않는다 — 차이는 이 ADR과 T091 설계 문서가 기록한다.

## Considered Options

- **(A) Next.js 16.4.6 + @opennextjs/cloudflare 1.20.19 + 설치 시각에 숙성 3일을 채운 최신 wrangler 4.x (채택)** — 보안 수정 라인 · peer 정합 · #1334 · #1385 · #1454 수정에 더해 보안 지원 기간까지 맞는 유일한 조합
- (B) Next.js 16.3.4 + @opennextjs/cloudflare 1.20.6 + wrangler 4.127.1(ADR 0004 핀 유지) — 16.3.4에 해당하는 공개 보안 권고가 남고(2026-11-27 OSV 조회) 앞으로 패치가 없다. #1334 미수정이라 cache interception 폴백이 영구화된다
- (C) Next.js 16.3.8 + @opennextjs/cloudflare 1.20.8–1.20.11 — 2026-10-14 · 11-03 권고 범위 안이고, 정적 자산 캐시 404(#1454) 수정판이 Next ≥ 16.4.5를 요구하는 막다른 라인이다
- (D) Next.js 15.5.29(Maintenance LTS) + @opennextjs/cloudflare 1.20.19 — peer와 OpenNext 수정은 갖지만 15.x 보안 지원이 2027-01-31에 끝난다

## Decision Outcome

(A)를 채택한다.

- **판 고정**: next 16.4.6 · @opennextjs/cloudflare 1.20.19 · wrangler 4.168.0. 그 밖 의존(react · react-dom · typescript · @types 등)의 판은 apps/web/package.json과 pnpm-lock.yaml이 정본이다.
- **판 규칙**(ADR 0004의 「보안 패치 라인 밖 다운그레이드 금지」를 이어 간다)
  1. Next는 보안 수정이 나오는 라인만 쓴다. 지금은 16.4.x이고 16.3.x · 16.2.x로 내려가지 않는다.
  2. 판을 올릴 때는 pnpm-workspace.yaml의 숙성 3일(`minimumReleaseAge` 4320분) · `trustPolicy: no-downgrade` · `blockExoticSubdeps: true` 아래에서 해석하고 @opennextjs/cloudflare peer와 맞춘다. 숙성 전 판의 정확 고정은 pnpm이 거부한다.
  3. 신뢰 강등 · exotic 예외(`trustPolicyExclude`)는 정확 판 + 근거로만, 사용자 결정으로 넣는다.
- **설정 귀결**: `assets.html_handling: "none"`(1.20.19가 빌드 전에 검사한다). 페이지 경로는 여전히 `run_worker_first`에 넣지 않는다(plan A1 · `.claude/rules/web.md` · contracts/bff-api.md 그대로).
- **prefetch 가드**(ADR 0004 「RSC prefetch 이슈 핀 규칙」을 대체)
  - `e2e/hello.spec.ts`의 「로드 뒤 30초 안 `Next-Router-Prefetch: 1` 요청 ≤ 10」을 유지한다.
  - 사이트의 링크는 프리페치를 끈다(`next/link` `prefetch={false}`) — ADR 0004 「페이지 GET도 Worker 1회」 전제를 지키기 위해서다. 프리페치를 켜는 것은 그 전제를 바꾸므로 사용자 결정으로만 한다.
  - 가드는 `next start`에서 잰다(로컬 — T091 · CI — T093). 가드에 하한이 없으므로 T091은 실제 사이트와 탐침 사본(기본 `next/link` 링크 + `/`(302) 링크)을 `next start`와 로컬 OpenNext 미리보기(workerd)에서 한 번 재어, 가드가 공허하지 않은지(탐침 n ≥ 1)와 탐침 사본의 cache interception 켬 · 끔 두 구성에서 반복이 있는지 본다. 배포된 Worker에서는 prod E2E(T095)가 잰다 — preview는 Access 뒤라 자동 측정 대상이 아니다. T093의 VD-2 옵션 B(프리렌더 HTML 자산화) 시험도 RSC 프리페치 부작용을 이 가드로 판정한다.
- **폭주 시 폴백**(판을 내리지 않는다 — 원인으로 고른다)
  1. 리디렉트 · rewrite 링크의 세그먼트 프리페치가 반복되면(#100431 꼴) `experimental.optimisticRouting: false`를 적용한다.
  2. cache interception 경로에서 반복되면(#1334 꼴) `enableCacheInterception: false`를 임시로 적용한다.
  3. 원인을 가르지 못하면 1 → 2 순서로 적용한다.
  4. 둘 다 써도 가드를 넘으면 멈추고 사용자에게 여쭌다.
  - 재활성: 원인 이슈의 수정이 보안 수정 라인 판에 실리고 숙성 3일을 채운 뒤, 가드를 적용 전 · 후 두 구성에서 다시 잰다. interception 폴백 중에는 배포된 prod Worker에서 두 구성의 CPU p95를 잰다(T095).
- **근거 정정 — 번들 예산**(ADR 0004 「번들 예산 2.5 MiB」): 「Free 한도 3 MiB의 안전 마진」은 낡았다. 2.5 MiB gzip 게이트(FR-028 · SC-007 · `scripts/bundle-budget.mjs`)는 그대로 두되, 플랫폼 한도가 아니라 이 저장소의 자체 성능 예산으로 읽는다(Cloudflare 문서: 「Larger Worker bundles can impact startup time.」). 비압축 크기(`Total Upload`)와 `startup_time_ms`는 기록만 모은다(게이트 아님). 기록이 쌓이면 크기 + 시작 시간 기준을 다시 본다.
- **근거 정정 — $5 탈출구**(ADR 0004 「$5 탈출구」): 크기 · 시작 한도는 Workers Paid도 같다(비압축 64 MiB · 1초). Paid가 넓히는 것은 CPU · 요청 한도뿐이므로 탈출구는 CPU · 요청 한도 초과에만 해당한다. 번들 크기 초과의 대응은 의존성 제거다.
- **lean 줄 두 문구의 읽는 법**: ADR 0004 lean 줄의 「`images.unoptimized`」는 FR-030 · contracts/bff-api.md 「이미지 로더」가 정한 `next/image` 커스텀 로더(`images.loader: 'custom'` + `src/lib/image-loader.ts`)로 읽는다 — 둘은 함께 둘 수 없다(`unoptimized`면 Next가 로더를 부르지 않는다). 바인딩 0(IMAGES 미선언)은 그대로다. 「동적인 것은 BFF Route Handler만」은 FR-027의 `/` `Accept-Language` 302 Route Handler를 의도된 예외로 둔다(상태 · 쿠키 · 상류 호출 0).
- **ADR 0004와의 관계**: 이 ADR은 0004의 판 고정(제목의 「현재 핀 16.3.4」 · 결정 첫 줄의 「Next.js 16.3(≥ 16.3.3 — 보안 수정 라인)」)과 「RSC prefetch 이슈 핀 규칙」 문단을 대체하고, 「번들 예산」 · 「$5 탈출구」 문단의 근거만 정정한다. lean 구성은 0004 그대로이되, lean 줄 두 문구의 읽는 법은 위 단락을 따른다. 2.5 MiB 게이트 자체 · 페이지 GET Worker 경유 수용 · D19 부록도 0004 그대로다. 0004는 부분만 대체되므로 본문과 status(`accepted`)를 그대로 둔다 — 판 · prefetch 규칙 · 두 문구의 읽는 법은 이 ADR을 읽는다.

### Consequences

- 좋음: 해당 공개 보안 권고가 없는 보안 수정 라인(2026-11-27 OSV 조회) · peer 정합 · OpenNext 수정(#1334 · #1385 · #1454 · 첫 청크 전 본문 오류 → 500)을 함께 얻는다. 판 규칙이 숙성 · 신뢰 정책과 묶여 Renovate 갱신도 같은 문턱을 지난다.
- 나쁨: 16.4 동작 차이를 T091 · T092에서 실측해야 한다(#100431 · 16.4.5+ Route Handler 응답의 `content-length` · `content-encoding` · `transfer-encoding` 제거 · Cache Components가 기본인 create-next-app 기본값). `html_handling: "none"` 때문에 확장자 없는 경로를 HTML 자산으로 서빙하는 실험(VD-2 옵션 B)은 다른 꼴이 필요하다. 의존 설치량이 크다(새 패키지 수백 개 · node_modules 수백 MiB 증가 — 수치는 T091 설계 D3 · build-notes). OpenNext는 여전히 Windows 빌드를 보장하지 않는다 — Linux 빌드가 권위다(ADR 0004 그대로).
- 위험 수용: `compatibility_date` 2026-08-04는 의도적으로만 올린다. @opennextjs/cloudflare 1.20.19 빌드는 이 날짜가 180일을 넘으면(2027-01-31부터) 경고를 낸다(실패 아님) — 그 전에 올릴지 정한다. 16.4 라인의 보안 지원이 끝나면 새 ADR로 다음 라인을 정한다.
