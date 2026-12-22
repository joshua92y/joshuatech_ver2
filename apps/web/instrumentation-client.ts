// apps/web/instrumentation-client.ts — T100(US7) 브라우저 Sentry 진입(Next 16: 브라우저에서만 · 하이드레이션 전에 돈다).
//   @sentry/nextjs 런타임을 import하는 유일한 자리다(설계 t100-design.md C-2 · 시험 sn-2). 'use client' 컴포넌트도 서버에서 SSR되므로 그 밖 자리의
//   import는 SDK를 Worker 번들에 넣는다(FR-027 · .claude/rules/web.md 서버 번들 금지 목록). 서버 · edge SDK 설정 · instrumentation 훅 ·
//   global-error는 만들지 않는다(D6 — 서버 쪽 오류 포착은 SP-2).
// 값 = src/observability/sentry-client.ts(순수 모듈 — 시험 sn-3 · sn-4). 여기서는 조립만 한다(시험 sn-3e · sn-3f).
// DSN = 빌드 때 인라인되는 공개 env NEXT_PUBLIC_SENTRY_DSN(배포 job의 build 스텝에서만 주어진다 — D9). 없으면 init하지 않는다:
//   로컬 · PR · 프리뷰 빌드는 Sentry가 꺼진 채다(전송 0 · 버퍼 Replay 0).
// release = 래퍼(next.config.ts의 withSentryConfig)가 빌드 값 _sentryRelease(web@<GITHUB_SHA>)로 넣고 SDK가 읽는다.
// integrations = 함수(배열을 넘기면 SDK 기본 통합이 전부 켜진다) — 기본 통합은 허용 목록만(selectIntegrations) + Replay + 스크럽 통합.
// transport = 기본 fetch 전송을 스크럽 감싸개로 — Replay 녹화의 Meta · DOM URL은 콜백이 닿지 않아 전송 직전에 지운다(리뷰 r2).

import * as Sentry from '@sentry/nextjs';

import {
  buildSentryClientOptions,
  REPLAY_OPTIONS,
  scrubbingTransport,
  scrubIntegration,
  selectIntegrations,
} from './src/observability/sentry-client';

const options = buildSentryClientOptions(process.env.NEXT_PUBLIC_SENTRY_DSN);

if (options !== null) {
  const replay = Sentry.replayIntegration(REPLAY_OPTIONS);
  // init 인자 형은 브라우저 · 서버 · edge 옵션의 합집합이라 transport 인자의 문맥 형이 풀리지 않는다 — 브라우저 옵션 형으로 먼저 묶는다
  const clientOptions: Sentry.BrowserOptions = {
    ...options,
    integrations: (defaults) => selectIntegrations(defaults, [replay, scrubIntegration()]),
    transport: (transportOptions) => scrubbingTransport(Sentry.makeFetchTransport(transportOptions)),
  };
  Sentry.init(clientOptions);
}

// App Router 이동 계측(없으면 래퍼가 빌드마다 경고한다) — init 전이면 아무것도 하지 않는다.
export const onRouterTransitionStart = Sentry.captureRouterTransitionStart;
