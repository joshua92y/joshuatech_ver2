// apps/web/tests/sentry-client.test.ts — T100(US7 · 시험 먼저 · vitest node). 짝 구현 = apps/web/package.json(의존 핀)
//   · apps/web/instrumentation-client.ts(조립 — SDK 런타임 import의 유일한 자리) · apps/web/src/observability/sentry-client.ts(순수 옵션 · 스크럽 — SDK import 0).
//
// 정본: specs/003-platform-foundation/design/t100-design.md — D6(옵션 표) · C-1(정확 핀) · C-3(클라이언트 옵션) · §5 sn-1 · sn-3 · sn-4.
//   계약: contracts/bff-api.md 「로그 · 마스킹」(마스킹 금지 값 · 클라이언트 Sentry 줄) — .claude/rules/web.md(서버 번들 금지 · 마스킹).
//   sn-2(import 간선)는 bd 스캐너를 그대로 쓰려고 boundary.test.ts에, sn-5(next.config 래핑)는 process.env를 바꾸므로 sentry-config.test.ts에 둔다
//   (설계 D2 「파일 나눔은 빌드 때」).
// 빨강(구현 전): sn-1 = 의존 없음 · sn-3 · sn-4 = 순수 모듈 · instrumentation-client.ts 부재(수집 실패는 조각의 첫 빨강으로만 인정 · 그 뒤는 단언 실패).
// 편차 〔100-2〕(과제 문면의 로그 끔 옵션): @sentry/nextjs 11.23.0에는 그 옵션이 없다 — 로그 API를 부르기만 하면 보낸다(@sentry/core 11.23.0
//   logs/internal.js captureLogEvent). 그래서 같은 효과를 셋으로 고정한다: ① 원문 스캔 — 두 Sentry 파일에 로그 API(logger) · 콘솔 로깅 통합 ·
//   옛 옵션 이름 · 실험 묶음 0 ② init 통합 = 기본 통합 허용 목록(로깅 통합 없음) + Replay + 스크럽 ③ beforeSendLog = 모든 로그를 버린다(null).
// SDK 대역: @sentry/nextjs는 vi.mock으로 바꾼다 — node에서 그 이름은 서버 SDK(build/cjs/index.server.js)로 풀린다. 시험하는 것은 SDK가 아니라
//   instrumentation-client.ts의 조립(DSN이 비면 init 0 · 옵션 · 통합 · onRouterTransitionStart 내보내기)이다. 형은 진짜 SDK 형으로 본다
//   (아래 형 단언 — typecheck의 둘째 tsc가 시험 파일까지 본다).
// 시험 단언은 값을 출력하지 않는다 — 실패 메시지는 사례 id · 규칙 · 키 이름만이다. DSN은 실행 중에 만든 꼴만 맞는 가짜다(설계 규약 「값 0」).
// 리뷰 반영(2026-12-17 r2): ① Replay 녹화의 Meta(4) · DOM 스냅숏(2 · 3) URL은 beforeAddRecordingEvent가 닿지 않는다 — @sentry/replay 11.23.0
//   maybeApplyCallback은 Custom(5)에만 콜백을 부른다(build/npm/esm/index.js:4656–4658). 그래서 전송 감싸개(scrubbingTransport → scrubEnvelope)가
//   replay_recording payload를 지우고(sn-4c · sn-4f), 압축을 끈다(useCompression false — payload가 문자열). ② 기본 통합은 허용 목록으로만 받는다
//   (BrowserSession = 방문마다 세션 envelope · sn-3f · sn-3h). ③ 갈고리 배선은 동일성 + SENTINEL 통과로 본다(sn-3a). ④ 스크럽 표 사례(sn-4e).
// 리뷰 반영(2026-12-21 r4): 글 규칙을 차례로 돌리면 앞 규칙이 지운 자리 때문에 뒤 규칙이 이름을 못 본다(URL 꼬리가 자격 이름을 삼킴 — sn-4j).
//   그래서 모든 규칙을 같은 원문에 대고 자리를 모은 뒤 한 번에 지운다. 그 불변식을 생성 글 성질 시험(sn-4l)이 지킨다. 그 밖: JSON · 객체 글의
//   머리 이름(sn-4k) · 상한 출력 · 두 번 돌림(sn-4m) · URL userinfo(sn-4n) · 변이 감도(sn-4g · sn-4h · sn-4i 보강).
// 리뷰 반영(2026-12-21 r4 재수정): 절대 URL scheme을 scheme 글자 run의 머리부터 본다(2차 비용 제거 · 숫자 · _ 뒤에 붙은 scheme — sn-4o) ·
//   code= · state= 앞 글자를 영숫자 · _ · - 아닌 글자 전부로 넓힘(컨트롤러 결정 R1 — sn-4p) · 쿠키 이름 키(객체 키 · 따옴표 친 글 키 — sn-4q) ·
//   sn-4l 생성기에 R1 · 붙은 scheme · 값 자리에 다른 자격 이름이 오는 꼴 · 쿠키 이름 키를 더함 · 손 사례(sn-4j 이어진 자격 · sn-4n @ 다섯 ·
//   sn-4k 한계 고정 넷).
// 리뷰 반영(2026-12-22 r5): 값 뒤의 @로 알아보는 userinfo는 :// 가 상한 안 · @가 상한 밖이면 머리가 표지 앞에 남았다(F1) — 자른 몸이 열린
//   절대 URL authority로 끝나면 그 :// 뒤에서 자른다(sn-4r 쓸기 · 갈고리) · 생성기의 비밀 조각마다 상한 경계를 모든 자리에 두는 성질(sn-4s —
//   성질 A는 통째 SENTINEL만 본다) · sn-4l 생성기가 시드마다 R1 앞 글자 33개 각각 뒤에 맨 code= · state=를 둔다(F2 — 앞 글자 하나를 뺀 R1 변이 30개).
// 리뷰 반영(2026-12-22 r5 재수정): 콘솔 인자의 Error · 클래스 인스턴스는 beforeBreadcrumb가 그대로 두어, 설치본 Replay가 녹화 콜백보다 먼저 예쁜
//   JSON 글로 바꿔 5000자 + …에서 자르면 키 규칙을 잃고 그 자르기가 userinfo를 걸쳤다 — SDK보다 먼저 평범한 스크럽 사본으로 바꾼다(sn-4t — 설치본
//   Replay 정규화 함수를 그대로 돌린다) · 객체 키 글도 지운다(sn-4u) · sn-4r 정확 출력 둘(둘째 패스의 열린 authority · x_1://) · 쓸기 수 단언(sn-4r · sn-4s).
// 리뷰 반영(2026-12-22 r5 최종 점검 · 수정 6회차): Location 꼴 객체의 search · hash = URL 키(G1 — sn-4v) · 열린 authority 자르기가 규칙 앞에서 도는
//   안전 단계임을 거름 값 안의 URL로 고정(G2 — sn-4w · 규칙 앞 자르기를 뺀 변이 둘이 빨강) · 콘솔 인자의 바이너리 값 = 이름 표지 · 배열은 자기
//   인덱스만 · 배열 · 객체 · 인자 목록 너비 = SDK normalizeMaxBreadth 1000 + 표지(G3 · G4 — sn-4x) · sn-4t 쓸기 자리 수 단언(G5).

import { randomBytes } from 'node:crypto';
import { readdirSync, readFileSync, realpathSync } from 'node:fs';
import { createRequire } from 'node:module';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

import type { BrowserOptions, replayIntegration } from '@sentry/nextjs';
import { afterEach, describe, expect, it, vi } from 'vitest';

import {
  ALLOWED_DEFAULT_INTEGRATIONS,
  buildSentryClientOptions,
  REPLAY_OPTIONS,
  SCRUB_INTEGRATION_NAME,
  scrubBreadcrumb,
  scrubbingTransport,
  scrubEnvelope,
  scrubEvent,
  scrubIntegration,
  scrubRecordingEvent,
  scrubSpan,
  scrubText,
  scrubUrl,
  selectIntegrations,
  SENTRY_ENVIRONMENT,
  TEXT_SCRUB_CAP,
  TRUNCATION_MARKER,
} from '../src/observability/sentry-client';

/** apps/web 디렉터리 */
const WEB = fileURLToPath(new URL('..', import.meta.url));

/** C-1 정확 핀(U-1 (a) 2026-12-17 · 11.24+는 Renovate PR + 서버 번들 가드로만) */
const SENTRY_PACKAGE = '@sentry/nextjs';
const SENTRY_VERSION = '11.23.0';

const DEPENDENCY_FIELDS = ['dependencies', 'devDependencies', 'optionalDependencies', 'peerDependencies'] as const;

/** sn-3 옵션 키(정확) — release는 래퍼가 빌드 값(_sentryRelease)으로 넣으므로 0 · integrations는 instrumentation-client.ts가 조립한다 */
const OPTION_KEYS = [
  'beforeBreadcrumb',
  'beforeSend',
  'beforeSendLog',
  'beforeSendSpan',
  'dataCollection',
  'dsn',
  'environment',
  'replaysOnErrorSampleRate',
  'replaysSessionSampleRate',
  'sendClientReports',
  'tracePropagationTargets',
  'tracesSampleRate',
];

/** sn-3 dataCollection(D6 — v11은 없으면 넓게 모은다 · 머리 · 몸 · 질의 · 쿠키 · 사용자 정보 0 · 요청 머리는 user-agent만) */
const DATA_COLLECTION = {
  userInfo: false,
  cookies: false,
  httpHeaders: { request: { allow: ['user-agent'] }, response: false },
  httpBodies: [],
  urlQueryParams: false,
  stackFrameVariables: false,
  graphQL: { document: false, variables: false },
  genAI: { inputs: false, outputs: false },
  mcp: { inputs: false, outputs: false },
  databaseQueryData: false,
  queues: false,
};

/**
 * sn-3 Replay 옵션 키(정확 — 네트워크 본문 · 머리는 기본값 = 끔(opt-in)이라 키 0 · useCompression false = 녹화 payload가 문자열이라 전송 감싸개가 지운다 ·
 * stickySession false = Replay 세션을 sessionStorage(sentryReplaySession)에 두지 않는다 — Sentry SDK는 방문자 기기에 아무것도 남기지 않는다 · 리뷰 r3)
 */
const REPLAY_KEYS = ['beforeAddRecordingEvent', 'blockAllMedia', 'maskAllInputs', 'maskAllText', 'stickySession', 'useCompression'];

/** @sentry/browser 11.23.0 getDefaultIntegrations 이름(build/npm/esm/prod/sdk.js:17–36 — sn-3h가 설치본에서 다시 읽는다) */
const BROWSER_DEFAULT_INTEGRATIONS = [
  'EventFilters',
  'FunctionToString',
  'ConversationId',
  'BrowserApiErrors',
  'Breadcrumbs',
  'Console',
  'GlobalHandlers',
  'LinkedErrors',
  'Dedupe',
  'HttpContext',
  'CultureContext',
  'BrowserSession',
];

/** @sentry/nextjs 11.23.0 클라이언트 init이 기본 통합에 더하는 것(build/esm/client/index.js:63–77) */
const NEXTJS_ADDED_INTEGRATIONS = ['BrowserTracing', 'NextjsClientStackFrameNormalization'];

/** 허용 목록(정확 · 기본 순서) — 오류 포착 · 브레드크럼 · 맥락 · 추적 · 스택 정규화 */
const ALLOWED = [
  'EventFilters',
  'FunctionToString',
  'BrowserApiErrors',
  'Breadcrumbs',
  'Console',
  'GlobalHandlers',
  'LinkedErrors',
  'Dedupe',
  'HttpContext',
  'CultureContext',
  'BrowserTracing',
  'NextjsClientStackFrameNormalization',
];

/** 일부러 빼는 기본 통합 — BrowserSession = DSN이 있으면 방문마다 세션 envelope(표본 · 오류와 무관) · ConversationId = gen_ai span 속성(쓰는 곳 0) */
const EXCLUDED = ['BrowserSession', 'ConversationId'];

/** sn-3 원문 스캔 — 두 Sentry 파일에 0이어야 하는 낱말(로그 API · 콘솔 로깅 통합 · 옛 로그 옵션 · 실험 묶음 · 터널) */
const FORBIDDEN_WORDS = [/\blogger\b/, /consoleLoggingIntegration/, /\benableLogs\b/, /_experiments/, /\btunnel\b/i];

const SENTRY_FILES = ['instrumentation-client.ts', 'src/observability/sentry-client.ts'];

/**
 * sn-3g 쿠키 · 저장소 API 0 — page.test.tsx pg-7이 T100 보정으로 src/observability/**를 범위에서 빼므로 그 몫을 여기서 본다. pg-7과 같은 토큰
 * (대소문자 구분) + sessionStorage. Set-Cookie 머리 이름만 뺀다 — 스크럽이 그 키를 지우려고 이름을 적는다(쿠키를 쓰지 않는다).
 */
const STORAGE_API_TOKENS = ['document.cookie', 'cookies(', 'localStorage', 'sessionStorage', 'cookieStore', '.cookies.set('];

// ---------- 형 단언(tsc 몫 — 옵션 · dataCollection · Replay 키가 v11 형에 있는 이름뿐이다. 오타는 여기서 형 오류다) ----------

type ClientOptions = NonNullable<ReturnType<typeof buildSentryClientOptions>>;
type UnknownOptionKeys = Exclude<keyof ClientOptions, keyof BrowserOptions>;
type UnknownDataCollectionKeys = Exclude<keyof ClientOptions['dataCollection'], keyof NonNullable<BrowserOptions['dataCollection']>>;
type ReplayOptions = NonNullable<Parameters<typeof replayIntegration>[0]>;
type UnknownReplayKeys = Exclude<keyof typeof REPLAY_OPTIONS, keyof ReplayOptions>;
const optionKeysKnown: [UnknownOptionKeys] extends [never] ? true : false = true;
const dataCollectionKeysKnown: [UnknownDataCollectionKeys] extends [never] ? true : false = true;
const replayKeysKnown: [UnknownReplayKeys] extends [never] ? true : false = true;

// ---------- 도우미 ----------

function check(cond: boolean, label: string): void {
  expect(cond, label).toBe(true);
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

/** Sentry가 내는 두 npm 스코프(서버 번들 가드의 경로 바늘과 같다) */
const isSentryScope = (name: string): boolean => name.startsWith('@sentry/') || name.startsWith('@sentry-internal/');

const hex = (bytes: number): string => randomBytes(bytes).toString('hex');

/** 꼴만 맞는 가짜 DSN(실행마다 새 값 · 저장소 · 출력 0) */
const fakeDsn = (): string => `https://${hex(16)}@o${1 + (randomBytes(1)[0] % 9)}.ingest.us.sentry.io/${1 + (randomBytes(1)[0] % 9)}`;

/** 실행 중에 만든 SENTINEL — 종류마다 따로(값은 출력하지 않는다 · 셈만) */
function sentinels(): Record<string, string> {
  return {
    code: `snc${hex(6)}`,
    state: `sns${hex(6)}`,
    session: `snk${hex(6)}`,
    csrf: `snx${hex(6)}`,
    pkce: `snp${hex(6)}`,
    bearer: `snb${hex(6)}`,
    cfId: `sni${hex(6)}`,
    cfSecret: `snt${hex(6)}`,
    cfJwt: `snj${hex(6)}`,
    cfAuth: `sna${hex(6)}`,
  };
}

/** value의 JSON에 남은 SENTINEL 종류 이름(값 0) */
function leaked(value: unknown, s: Record<string, string>): string[] {
  const text = JSON.stringify(value) ?? '';
  return Object.entries(s).flatMap(([kind, token]) => (text.includes(token) ? [kind] : []));
}

const utf8Length = (text: string): number => new TextEncoder().encode(text).length;

/** replay 녹화 payload(@sentry/replay 11.23.0 prepareRecordingData — 압축 끔: `${JSON.stringify(headers)}\n${JSON.stringify(frames)}`) */
const recordingPayload = (frames: unknown[], segment = 0): string => `${JSON.stringify({ segment_id: segment })}\n${JSON.stringify(frames)}`;

/** replay envelope(createReplayEnvelope 꼴 — [머리, [[replay_event], [replay_recording · length = UTF-8 바이트]]]) */
function replayEnvelope(replayEvent: unknown, payload: unknown): unknown {
  const length = typeof payload === 'string' ? utf8Length(payload) : payload instanceof Uint8Array ? payload.length : 0;
  return [
    { event_id: 'r'.repeat(32), sent_at: '2026-12-17T00:00:00.000Z' },
    [
      [{ type: 'replay_event' }, replayEvent],
      [{ type: 'replay_recording', length }, payload],
    ],
  ];
}

/** envelope에서 replay_recording 항목의 [머리, payload] */
function recordingItem(envelope: unknown): [Record<string, unknown>, string] {
  const items = (envelope as [unknown, Array<[Record<string, unknown>, unknown]>])[1];
  const item = items.find(([header]) => header.type === 'replay_recording');
  check(item !== undefined && typeof item[1] === 'string', 'replay_recording 항목 = 문자열 payload');
  return [item![0], item![1] as string];
}

/** payload의 [머리 줄, 프레임] */
function readPayload(payload: string): [string, Array<Record<string, unknown>>] {
  const cut = payload.indexOf('\n');
  return [payload.slice(0, cut), JSON.parse(payload.slice(cut + 1)) as Array<Record<string, unknown>>];
}

/** Object.prototype을 프로토타입으로 가진 객체(스크럽 사본 꼴 — 클래스 인스턴스 · Error는 아니다) */
const isPlainCopy = (value: unknown): boolean => typeof value === 'object' && value !== null && Object.getPrototypeOf(value) === Object.prototype;

/** SDK normalize(@sentry/core) 꼴 */
type Normalize = (input: unknown, depth?: number, maxProperties?: number) => unknown;

/**
 * 설치본 Sentry(sn-4t) — @sentry/replay ESM 원문 · @sentry/core breadcrumbs.js 원문 · @sentry/core(CJS)의 normalize. 경로는 sn-4h와 같은 차례로
 * 푼다(@sentry/nextjs → react → browser → replay · core).
 */
function installedSentry(): { replaySource: string; breadcrumbsSource: string; normalize: Normalize; coreSource: (file: string) => string } {
  const nextjsManifest = realpathSync(createRequire(import.meta.url).resolve('@sentry/nextjs/package.json'));
  const reactManifest = realpathSync(createRequire(nextjsManifest).resolve('@sentry/react/package.json'));
  const browserManifest = realpathSync(createRequire(reactManifest).resolve('@sentry/browser/package.json'));
  const replayManifest = realpathSync(createRequire(browserManifest).resolve('@sentry/replay/package.json'));
  const coreManifest = realpathSync(createRequire(browserManifest).resolve('@sentry/core/package.json'));
  const core = createRequire(coreManifest)(join(coreManifest, '..')) as { normalize: Normalize };
  return {
    replaySource: readFileSync(join(replayManifest, '..', 'build', 'npm', 'esm', 'index.js'), 'utf8'),
    breadcrumbsSource: readFileSync(join(coreManifest, '..', 'build', 'esm', 'breadcrumbs.js'), 'utf8'),
    normalize: core.normalize,
    // @sentry/core build/esm 아래 파일 원문(sn-4x — 이벤트 정규화 기본 너비 · 너비 표지)
    coreSource: (file) => readFileSync(join(coreManifest, '..', 'build', 'esm', file), 'utf8'),
  };
}

/**
 * 콘솔 호출 하나가 지나는 설치본 SDK 길(sn-4v — sn-4t sendConsole과 같은 차례 · 원문 자리 단언은 sn-4t 몫): 내보낸 옵션의 beforeBreadcrumb →
 * 설치본 Replay 콘솔 정규화(createBreadcrumb + normalizeConsoleBreadcrumb 원문 그대로) → Custom 프레임(normalize(breadcrumb, 10, 1e3)) → 녹화 콜백 →
 * 전송 감싸개 · 이벤트(data를 normalize(data, 3, 1e3)으로 → beforeSend). message는 SDK safeJoin처럼 인자 글을 공백으로 잇는다. 돌려주는 값 = 녹화
 * envelope과 이벤트의 JSON
 */
function sdkConsolePath(): (args: unknown[]) => string {
  const { replaySource, normalize } = installedSentry();
  const functionText = (name: string): string => {
    const start = replaySource.indexOf(`\nfunction ${name}(breadcrumb) {\n`);
    const end = start === -1 ? -1 : replaySource.indexOf('\n}\n', start + 1);
    check(start !== -1 && end !== -1, `설치본 Replay 원문에 ${name}`);
    return replaySource.slice(start + 1, end + 3);
  };
  const maxSize = Number(/const CONSOLE_ARG_MAX_SIZE = ([\d.e]+);/.exec(replaySource)?.[1]);
  const normalizeConsole = new Function('normalize', 'CONSOLE_ARG_MAX_SIZE', `${functionText('createBreadcrumb')}${functionText('normalizeConsoleBreadcrumb')}return normalizeConsoleBreadcrumb;`)(
    normalize,
    maxSize,
  ) as (crumb: unknown) => unknown;
  const options = buildSentryClientOptions(fakeDsn());
  check(options !== null, 'DSN이 있으면 옵션');
  return (args) => {
    const crumb = { timestamp: 1, category: 'console', level: 'log', message: args.map(String).join(' '), data: { arguments: args, logger: 'console' } };
    const kept = options!.beforeBreadcrumb(crumb);
    const frame = REPLAY_OPTIONS.beforeAddRecordingEvent({ type: 5, timestamp: 1, data: { tag: 'breadcrumb', payload: normalize(normalizeConsole(kept), 10, 1e3) } });
    const sent = scrubEnvelope(replayEnvelope({ type: 'replay_event' }, recordingPayload([frame])));
    const event = options!.beforeSend({ message: 'x', breadcrumbs: [{ ...kept, data: normalize(kept.data, 3, 1e3) }] });
    return JSON.stringify([sent, event]);
  };
}

/** 콘솔 브레드크럼(인자 목록)과 그 사본의 인자(sn-4v · sn-4x) */
const consoleCrumb = (...args: unknown[]): Record<string, unknown> => ({ category: 'console', level: 'log', message: 'm', data: { arguments: args, logger: 'console' } });
const consoleArgs = (crumb: unknown): unknown[] => (crumb as { data: { arguments: unknown[] } }).data.arguments;

// ---------- sn-4l 생성 글 성질 시험(리뷰 r4 S3 — 규칙 맞물림 S1을 잡았어야 할 시험) ----------
//
// 생성기는 구현의 정규식을 쓰지 않는다. 글 규칙의 명세(어디서 열리고 어떤 글자 앞에서 닫히는가 — REACH_STOPS)만 따로 적고, 그것으로
//   비밀 자리와 남는 자리를 정한다.
//   조각 = URL 꼴(절대 scheme://host/path + 질의 · 조각 · 둘 다 · '가 든 경로 · '가 든 조각 · userinfo + 질의 · userinfo만 · 앞 낱말에 붙은
//   scheme(x_https:// · 숫자로 시작하는 run 7https://) / 경로 규칙이
//   적은 구분자(공백 " ' ( < > = , [ {) 바로 뒤의 /path + 질의 · 조각 · '가 든 경로 · '가 든 조각) · 이름 있는 자격 꼴(머리 줄 이름: 값 ·
//   이름=값 · 따옴표 친 키 {"이름":"값"} · {'이름': '값'}(S2) · Bearer · Basic · 쿠키 이름 무리 넷(__Host-jt_* · __Secure-jt_* · jt_* ·
//   CF_Authorization)의 쌍과 따옴표 친 키({"__Host-jt_csrf":"값"} — 재수정 L1) · ? & ; # 공백 뒤의 code= · state=와 맨 code= · state=(R1) ·
//   값 자리에 다른 자격 이름이 오는 이어진 꼴(Basic x-csrf-token: 값 · ?code=Bearer 값 등 — 앞 값이 뒤 이름을 삼키고 뒤 값은 그 reach 밖 ·
//   재수정 L3)) · 보통 낱말. 이음 = ASCII 구두점 32자 전부 · 공백 · 빈 글 · 줄바꿈(그 줄의 끝). 순서 둘(URL → 자격 · 자격 → URL)을 이음마다 센다.
//   조각 앞 글자(명세 · leadOf): 절대 URL 조각은 무엇 뒤든 둔다(scheme은 scheme 글자 run의 머리부터 본다 — 단어 글자 · _ 바로 뒤에 붙어도 ·
//   sn-4o) · 맨 code= · state=는 단어 글자(영숫자 · _) · - 바로 뒤에 두지 않는다(R1) · 그 밖에 단어 글자로 시작하는 조각은 단어 글자 바로 뒤에
//   두지 않는다(빈 이음은 앞 글자를 본다 · _ 이음은 늘 — _ 자체가 단어 글자). 시드마다 처음 66글은 R1 앞 글자 33개(글 처음 · 공백 · 줄바꿈 ·
//   구두점 30) 각각 바로 뒤에 맨 code= · state=를 둔다(리뷰 r5 F2 — 보통 낱말 + 앞 글자 + 맨 조각 · 나머지 조각은 무작위).
//   비밀 SENTINEL(qs…w) = 질의 · 조각 · userinfo · 자격 값. 남는 SENTINEL(kp…w) = 보통 낱말 · URL 경로 마디.
//   성질 A: 비밀 SENTINEL은 출력에 0. 성질 B: 어느 규칙도 가지지 않는 자리의 남는 SENTINEL은 출력에 그대로 있다(다 지워서 통과하는 구현을 막는다).
//   성질 C: scrubText를 두 번 돌린 값 = 한 번 돌린 값(S4).
//   규칙이 가지는 자리(명세): URL 꼬리 = ? · #부터 다음 공백 · " · < · > 앞까지 / 자격 머리 줄 · 따옴표 친 쿠키 이름 키 = 값 처음부터 줄 끝까지 /
//   Bearer · Basic 값 = 공백 · " · ' · < · > · , · ; 앞까지 / 쿠키 값 = ; · , · 공백 · " · ' · < · > 앞까지 / code · state 값 = & · # · ; · 공백 ·
//   " · ' · < · > 앞까지. userinfo만 있는 절대 URL은 경로가 이어진다 — 다음 공백 · " · < · > 전에 ? · #가 오면 거기서 URL 꼬리가 열린다. 앞
//   조각이 연 자리는 뒤 조각까지 이어질 수 있다(ownedChars가 글자마다 따라간다).
// 설계상 알아보지 않는 꼴(생성기 밖 — 구현 머리 주석의 한계 목록과 같다): 영숫자 · _ 바로 뒤에 붙은 자격 머리 이름 · Bearer · Basic ·
//   영숫자 · _ · - 바로 뒤의 code= · state= · 퍼센트 인코딩 구분자(%26code=) · 이름이 code · state인 JSON 키({"code":"v"}) · 따옴표 없이 :로 가른
//   쿠키 이름 · 이름과 값을 : · = 아닌 것(탭 등)으로 가른 머리 · 배열 쌍 ["x-csrf-token","v"] · 이름 앞뒤를 역슬래시 따옴표(\") · 백틱 · HTML
//   개체(&quot;)로 감싼 키 · 이름 뒤 따옴표 둘 · 문서화한 구분자 밖에서 시작하는 /path · 글자가 없는 scheme run(123://) · scheme 없는 // 꼴 URL의
//   userinfo(//user:pass@host) · ; 경로 매개변수 · 상한 뒤의 글.

/** 결정적 PRNG(mulberry32 — Math.random · Date 0) */
function seededRandom(seed: number): () => number {
  let state = seed >>> 0;
  return () => {
    state = (state + 0x6d2b79f5) >>> 0;
    let t = state;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

/** 규칙이 가진 자리를 닫는 글자(명세 — 그 글자부터는 가지지 않는다) */
const REACH_STOPS = {
  url: /[\s"<>]/,
  line: /[\r\n]/,
  scheme: /[\s"'<>,;]/,
  cookie: /[;,\s"'<>]/,
  param: /[&#;\s"'<>]/,
} as const;
type Reach = keyof typeof REACH_STOPS;

const SECRET_CLASSES = [
  'query',
  'fragment',
  'userinfo',
  'header :',
  'header =',
  'header quoted-key',
  'bearer',
  'basic',
  'cookie __Host-',
  'cookie __Secure-',
  'cookie jt_',
  'cookie CF_Authorization',
  'cookie quoted-key',
  'code',
  'state',
] as const;
type SecretClass = (typeof SECRET_CLASSES)[number];

/** 조각의 부품 — 글 · 비밀 SENTINEL · 남는 SENTINEL · 규칙 자리 열림(다음 글자부터) · URL 경로 이어짐(조각 끝) */
type Part = string | { readonly secret: SecretClass } | { readonly keep: true } | { readonly open: Reach } | { readonly path: true };
type Family = 'url' | 'cred' | 'word';
/** 조각 앞 글자 조건(명세 — 머리 주석): any = 무엇 뒤든 · word = 단어 글자 뒤 아님 · param = 단어 글자 · - 뒤 아님 */
type Lead = 'any' | 'word' | 'param';
interface Shape {
  readonly family: Family;
  readonly parts: readonly Part[];
  readonly lead: Lead;
}

const isWordChar = (ch: string | undefined): boolean => ch !== undefined && /\w/.test(ch);

/** 첫 부품으로 정하는 앞 글자 조건 — 절대 URL(scheme://)은 any · 맨 code= · state=는 param · 단어 글자로 시작하면 word · 그 밖은 any */
function leadOf(parts: readonly Part[]): Lead {
  const first = parts[0];
  if (typeof first !== 'string') return 'word';
  if (/^[a-z][a-z0-9+.-]*:\/\//i.test(first)) return 'any';
  if (/^(?:code|state)=/.test(first)) return 'param';
  return isWordChar(first[0]) ? 'word' : 'any';
}

/** 앞 글자 prev 바로 뒤에 이 조건의 조각을 둘 수 있는가 */
const leadAccepts = (lead: Lead, prev: string | undefined): boolean =>
  lead === 'any' || prev === undefined || (!isWordChar(prev) && (lead === 'word' || prev !== '-'));

const urlShape = (...parts: Part[]): Shape => ({ family: 'url', parts, lead: leadOf(parts) });
const credShape = (...parts: Part[]): Shape => ({ family: 'cred', parts, lead: leadOf(parts) });

/** 경로 규칙이 적은 /path 앞 구분자(글 처음 밖) */
const PATH_DELIMITERS = [' ', '"', "'", '(', '<', '>', '=', ',', '[', '{'];
const HEADER_NAMES = ['x-csrf-token', 'X-CSRF-Token', 'authorization', 'Proxy-Authorization', 'cookie', 'Set-Cookie', 'cf-access-client-secret', 'CF-Access-Jwt-Assertion'];

const SHAPES: readonly Shape[] = [
  urlShape('https://h.example/', { keep: true }, { open: 'url' }, '?q=', { secret: 'query' }),
  urlShape('http://h.example/p/', { keep: true }, { open: 'url' }, '#', { secret: 'fragment' }),
  urlShape('https://h.example/', { keep: true }, { open: 'url' }, '?code=', { secret: 'query' }, '#', { secret: 'fragment' }),
  urlShape("https://h.example/it's/", { keep: true }, { open: 'url' }, '?e=', { secret: 'query' }),
  urlShape('https://h.example/', { keep: true }, { open: 'url' }, "#it's", { secret: 'fragment' }),
  urlShape('https://u:', { secret: 'userinfo' }, '@h.example/', { keep: true }, { open: 'url' }, '?q=', { secret: 'query' }),
  urlShape('https://', { secret: 'userinfo' }, '@h.example/', { keep: true }, { path: true }),
  // 앞 낱말에 붙은 scheme(재수정 sn-4o — scheme 글자 run의 머리부터 본다): _ 뒤 · 숫자로 시작하는 run(조각 첫 글자가 단어 글자라 leadOf = word)
  urlShape('x_https://u:', { secret: 'userinfo' }, '@h.example/', { keep: true }, { open: 'url' }, '#', { secret: 'fragment' }),
  urlShape('x_http://h.example/', { keep: true }, { open: 'url' }, '?q=', { secret: 'query' }),
  urlShape('7https://', { secret: 'userinfo' }, '@h.example/', { keep: true }, { path: true }),
  urlShape('7wss://h.example/', { keep: true }, { open: 'url' }, '#', { secret: 'fragment' }),
  ...PATH_DELIMITERS.flatMap((d) => [
    urlShape(d, '/', { keep: true }, { open: 'url' }, '?q=', { secret: 'query' }),
    urlShape(d, '/p/', { keep: true }, { open: 'url' }, '#', { secret: 'fragment' }),
    urlShape(d, "/it's/", { keep: true }, { open: 'url' }, '?e=', { secret: 'query' }),
    urlShape(d, '/', { keep: true }, { open: 'url' }, "#it's", { secret: 'fragment' }),
  ]),
  ...HEADER_NAMES.flatMap((name) => [
    credShape(name, ': ', { open: 'line' }, { secret: 'header :' }),
    credShape(name, '=', { open: 'line' }, { secret: 'header =' }),
    credShape('{"', name, '":', { open: 'line' }, '"', { secret: 'header quoted-key' }, '"}'),
    credShape("{'", name, "': ", { open: 'line' }, "'", { secret: 'header quoted-key' }, "'}"),
  ]),
  credShape('Bearer ', { open: 'scheme' }, { secret: 'bearer' }),
  credShape('bearer ', { open: 'scheme' }, { secret: 'bearer' }),
  credShape('Basic ', { open: 'scheme' }, { secret: 'basic' }),
  credShape('__Host-jt_session=', { open: 'cookie' }, { secret: 'cookie __Host-' }),
  credShape('__Secure-jt_csrf=', { open: 'cookie' }, { secret: 'cookie __Secure-' }),
  credShape('jt_pkce=', { open: 'cookie' }, { secret: 'cookie jt_' }),
  credShape('CF_Authorization=', { open: 'cookie' }, { secret: 'cookie CF_Authorization' }),
  // 따옴표 친 쿠키 이름 키(재수정 L1 — JSON · 객체 글) — 값 처음부터 줄 끝까지
  credShape('{"', '__Host-jt_csrf', '":', { open: 'line' }, '"', { secret: 'cookie quoted-key' }, '"}'),
  credShape("{'", 'jt_session', "': ", { open: 'line' }, "'", { secret: 'cookie quoted-key' }, "'}"),
  credShape('{"', 'CF_Authorization', '": ', { open: 'line' }, '"', { secret: 'cookie quoted-key' }, '"}'),
  ...['?', '&', ';', '#', ' '].flatMap((d) => [credShape(d, 'code=', { open: 'param' }, { secret: 'code' }), credShape(d, 'state=', { open: 'param' }, { secret: 'state' })]),
  // 맨 code= · state=(R1 — 앞 글자는 이음이 정한다 · leadOf = param)
  credShape('code=', { open: 'param' }, { secret: 'code' }),
  credShape('state=', { open: 'param' }, { secret: 'state' }),
  // 값 자리에 다른 자격 이름(재수정 L3): 앞 값이 뒤 이름을 삼키고 뒤 값은 앞 reach 밖(공백 · 줄바꿈 뒤)에 있다 — 차례로 바꾸면 뒤 값이 이름 없이 남는 꼴
  credShape('Basic ', { open: 'scheme' }, 'x-csrf-token: ', { open: 'line' }, { secret: 'header :' }),
  credShape('Bearer ', { open: 'scheme' }, 'authorization: ', { open: 'line' }, { secret: 'header :' }),
  credShape('authorization: ', { open: 'line' }, 'Basic\n', { open: 'scheme' }, 'x-csrf-token: ', { open: 'line' }, { secret: 'header :' }),
  credShape('jt_pkce=', { open: 'cookie' }, 'cookie: ', { open: 'line' }, { secret: 'header :' }),
  credShape('?code=', { open: 'param' }, 'Bearer ', { open: 'scheme' }, { secret: 'bearer' }),
  credShape('&state=', { open: 'param' }, 'Basic ', { open: 'scheme' }, { secret: 'basic' }),
  { family: 'word', parts: [{ keep: true }], lead: 'word' },
];

/** 이음 — ASCII 구두점 32자 전부 · 공백 · 빈 글 · 줄바꿈 */
const ASCII_PUNCTUATION = '!"#$%&\'()*+,-./:;<=>?@[\\]^_`{|}~';
const GLUES: readonly string[] = [...ASCII_PUNCTUATION, ' ', '', '\n'];

interface GeneratedText {
  readonly text: string;
  readonly secrets: ReadonlyArray<{ readonly value: string; readonly cls: SecretClass }>;
  readonly keeps: ReadonlyArray<{ readonly at: number; readonly value: string }>;
  readonly opens: ReadonlyArray<{ readonly at: number; readonly reach: Reach | 'path' }>;
}

interface Tally {
  readonly secrets: Map<SecretClass, number>;
  /** 이음 → [URL 다음 자격, 자격 다음 URL] 수 */
  readonly orders: Map<string, [number, number]>;
  /** 시드 → 맨 code= · state= 조각 바로 앞 글자(글 처음 = '') → 수(리뷰 r5 F2) */
  readonly bareLeads: Map<number, Map<string, number>>;
  keepsFree: number;
  keepsOwned: number;
  texts: number;
}

const newTally = (): Tally => ({ secrets: new Map(), orders: new Map(), bareLeads: new Map(), keepsFree: 0, keepsOwned: 0, texts: 0 });

/** R1 앞 글자 집합(명세 — 리뷰 r5 F2): 글 처음('') · 공백 · 줄바꿈 · ASCII 구두점 중 - · _ 밖 30자 */
const R1_LEADS: readonly string[] = ['', ' ', '\n', ...[...ASCII_PUNCTUATION].filter((ch) => ch !== '-' && ch !== '_')];

/**
 * 시드 하나로 글 count개 — 조각 2–4개를 이음으로 잇는다. 조각 앞 글자 조건(leadOf · leadAccepts — 머리 주석)을 어기는 이음은 다시 고른다.
 * 처음 R1_LEADS × 맨 조각(code= · state=) 수만큼의 글은 앞 두 조각을 정한다(리뷰 r5 F2): 보통 낱말 + R1 앞 글자 + 맨 code= · state=(글 처음이면
 *   맨 조각으로 시작) — 무작위로는 ( · \ 뒤에 맨 조각이 한 번도 오지 않아 앞 글자 하나를 뺀 R1 변이 30개 중 12개가 성질 A를 통과했다(r4 최종 점검
 *   실측). 낱말 바로 뒤의 앞 글자 하나는 다른 규칙이 가지는 자리를 열지 않으므로 그 값은 R1만 거른다. 나머지 조각은 무작위다.
 */
function generateTexts(seed: number, count: number, tally: Tally): GeneratedText[] {
  const rnd = seededRandom(seed);
  const pick = <T>(list: readonly T[]): T => list[Math.floor(rnd() * list.length)];
  const byFamily = (family: Family): Shape[] => SHAPES.filter((shape) => shape.family === family);
  const families: Record<Family, Shape[]> = { url: byFamily('url'), cred: byFamily('cred'), word: byFamily('word') };
  const bareShapes = SHAPES.filter((shape) => shape.lead === 'param');
  const forcedTexts = R1_LEADS.length * bareShapes.length;
  let serial = 0;
  const texts: GeneratedText[] = [];
  for (let n = 0; n < count; n += 1) {
    let text = '';
    const secrets: Array<{ value: string; cls: SecretClass }> = [];
    const keeps: Array<{ at: number; value: string }> = [];
    const opens: Array<{ at: number; reach: Reach | 'path' }> = [];
    const pieces = 2 + Math.floor(rnd() * 3);
    const lead = n < forcedTexts ? R1_LEADS[n % R1_LEADS.length] : null;
    const bare = bareShapes[Math.floor(n / R1_LEADS.length)];
    const plan: ReadonlyArray<{ readonly shape: Shape; readonly glue?: string }> =
      lead === null ? [] : lead === '' ? [{ shape: bare }] : [{ shape: families.word[0] }, { shape: bare, glue: lead }];
    let previous: Family | null = null;
    for (let k = 0; k < pieces; k += 1) {
      const planned = plan[k];
      const roll = planned === undefined ? rnd() : 0;
      const family: Family = planned !== undefined ? planned.shape.family : roll < 0.4 ? 'url' : roll < 0.8 ? 'cred' : 'word';
      const shape = planned !== undefined ? planned.shape : pick(families[family]);
      if (previous !== null) {
        let glue = planned?.glue ?? pick(GLUES);
        while (!leadAccepts(shape.lead, glue === '' ? text[text.length - 1] : glue)) glue = pick(GLUES);
        text += glue;
        const order = tally.orders.get(glue) ?? [0, 0];
        if (previous === 'url' && family === 'cred') order[0] += 1;
        if (previous === 'cred' && family === 'url') order[1] += 1;
        tally.orders.set(glue, order);
      }
      if (shape.lead === 'param') {
        const leads = tally.bareLeads.get(seed) ?? new Map<string, number>();
        const lead = text === '' ? '' : text[text.length - 1];
        leads.set(lead, (leads.get(lead) ?? 0) + 1);
        tally.bareLeads.set(seed, leads);
      }
      for (const part of shape.parts) {
        if (typeof part === 'string') text += part;
        else if ('secret' in part) {
          serial += 1;
          const value = `qs${serial}w`;
          secrets.push({ value, cls: part.secret });
          tally.secrets.set(part.secret, (tally.secrets.get(part.secret) ?? 0) + 1);
          text += value;
        } else if ('keep' in part) {
          serial += 1;
          const value = `kp${serial}w`;
          keeps.push({ at: text.length, value });
          text += value;
        } else if ('open' in part) opens.push({ at: text.length, reach: part.open });
        else opens.push({ at: text.length, reach: 'path' });
      }
      previous = family;
    }
    tally.texts += 1;
    texts.push({ text, secrets, keeps, opens });
  }
  return texts;
}

/** 명세로 정한 「규칙이 가진 글자」 — 열린 자리는 닫는 글자 앞까지 이어진다(뒤 조각까지) · 이어지는 URL 경로에서 ? · #를 만나면 URL 꼬리가 열린다 */
function ownedChars(item: GeneratedText): boolean[] {
  const { text } = item;
  const owned: boolean[] = [];
  let active: Reach[] = [];
  let path = false;
  for (let i = 0; i < text.length; i += 1) {
    const ch = text[i];
    active = active.filter((reach) => !REACH_STOPS[reach].test(ch));
    for (const open of item.opens) {
      if (open.at !== i) continue;
      if (open.reach === 'path') path = true;
      else active.push(open.reach);
    }
    if (path && /[\s"<>]/.test(ch)) path = false;
    else if (path && (ch === '?' || ch === '#')) {
      path = false;
      active.push('url');
    }
    owned.push(active.length > 0);
  }
  return owned;
}

/** 실패 보고용 — SENTINEL을 종류 표지로 바꾼 글(값 0) */
function describeGenerated(item: GeneratedText): string {
  let text = item.text;
  for (const secret of item.secrets) text = text.split(secret.value).join(`<${secret.cls}>`);
  for (const keep of item.keeps) text = text.split(keep.value).join('<keep>');
  return JSON.stringify(text);
}

/** sn-4l 시드(고정) · 시드마다 글 수 */
const PROPERTY_SEEDS = [20261221, 7, 1302];
const TEXTS_PER_SEED = 1500;

// ---------- sn-4s 상한 경계 성질(리뷰 r5 F1) ----------
// sn-4l의 비밀 조각(SHAPES 중 비밀 부품이 있는 것) 하나를 상한 경계가 조각 안 모든 자리에 오게 둔다. 성질 A는 SENTINEL 통째만 보므로
//   상한에서 잘린 값(머리만 남은 값)을 보지 못한다 — 여기서는 비밀 SENTINEL의 앞 세 글자가 출력에 없는지 본다(셋 넘는 머리는 그 셋을 품는다).

/** sn-4s 비밀 SENTINEL — 앞 세 글자 QZJ는 조각 글 · 앞 글 · 꼬리 · 표지 어디에도 없다(시험이 공허 방지로 확인한다 — 우연히 생기지 않는다) */
const STRADDLE_SECRET = 'QZJqtwyvx';
const STRADDLE_HEAD = STRADDLE_SECRET.slice(0, 3);

/** sn-4s 조각 글 — 비밀 = STRADDLE_SECRET · 남는 SENTINEL = kpw · 열림 · 경로 표시는 글 0 */
const straddlePiece = (shape: Shape): string =>
  shape.parts.map((part) => (typeof part === 'string' ? part : 'secret' in part ? STRADDLE_SECRET : 'keep' in part ? 'kpw' : '')).join('');

/** 실패 보고용 — 비밀 자리를 종류 표지로 바꾼 조각 글 */
const describeShape = (shape: Shape): string =>
  JSON.stringify(shape.parts.map((part) => (typeof part === 'string' ? part : 'secret' in part ? `<${part.secret}>` : 'keep' in part ? '<keep>' : '')).join(''));

// ---------- SDK 대역(조립 시험 몫) ----------

type FakeTransport = { options: unknown; send: ReturnType<typeof vi.fn>; flush: ReturnType<typeof vi.fn> };

const sdk = vi.hoisted(() => ({
  init: vi.fn(),
  replayIntegration: vi.fn((options: unknown) => ({ name: 'Replay', options })),
  captureRouterTransitionStart: vi.fn(),
  makeFetchTransport: vi.fn((options: unknown) => ({
    options,
    send: vi.fn((_envelope: unknown) => Promise.resolve({ statusCode: 200 })),
    flush: vi.fn((_timeout?: number) => Promise.resolve(true)),
  })),
}));

vi.mock('@sentry/nextjs', () => sdk);

const DSN_ENV = 'NEXT_PUBLIC_SENTRY_DSN';

/** DSN env를 정한 채 instrumentation-client.ts와 순수 모듈을 새로 적재한다(같은 모듈 등록부 — 함수 동일성 비교가 된다) */
async function loadInstrumentation(dsn: string | undefined): Promise<{
  readonly mod: Record<string, unknown>;
  readonly pure: typeof import('../src/observability/sentry-client');
}> {
  vi.resetModules();
  sdk.init.mockClear();
  sdk.replayIntegration.mockClear();
  sdk.makeFetchTransport.mockClear();
  const before = process.env[DSN_ENV];
  if (dsn === undefined) delete process.env[DSN_ENV];
  else process.env[DSN_ENV] = dsn;
  try {
    const mod = (await import('../instrumentation-client.ts')) as Record<string, unknown>;
    const pure = await import('../src/observability/sentry-client');
    return { mod, pure };
  } finally {
    if (before === undefined) delete process.env[DSN_ENV];
    else process.env[DSN_ENV] = before;
  }
}

afterEach(() => {
  vi.resetModules();
});

// =====================================================================================================

describe('의존 핀(sn-1 · C-1)', () => {
  it('sn-1 dependencies의 @sentry/nextjs = 정확히 11.23.0 · 그 밖 @sentry/* · @sentry-internal/* 0(의존 칸 넷 전부)', () => {
    const pkg: unknown = JSON.parse(readFileSync(join(WEB, 'package.json'), 'utf8'));
    check(isRecord(pkg), 'sn-1 apps/web/package.json = 객체');
    const manifest = pkg as Record<string, unknown>;
    const dependencies = manifest.dependencies;
    check(isRecord(dependencies), 'sn-1 dependencies = 객체');
    check((dependencies as Record<string, unknown>)[SENTRY_PACKAGE] === SENTRY_VERSION, 'sn-1 dependencies.@sentry/nextjs === 11.23.0(정확 핀)');
    const others: string[] = [];
    for (const field of DEPENDENCY_FIELDS) {
      const block = manifest[field];
      if (!isRecord(block)) continue;
      for (const name of Object.keys(block)) {
        if (isSentryScope(name) && !(field === 'dependencies' && name === SENTRY_PACKAGE)) others.push(`${field}.${name}`);
      }
    }
    check(others.length === 0, `sn-1 그 밖 @sentry/* · @sentry-internal/* 0 — ${others.join(' · ')}`);
  });
});

describe('클라이언트 옵션(sn-3 · D6 · C-3)', () => {
  it('sn-3a 순수 모듈 정확값 — 키 정확 · tracesSampleRate 0.1 · replay onError 1.0 · 세션 0 · 전파 0 · client report 0 · environment prod · dataCollection 정확 · 처리기 넷 = 함수 · 로그는 모두 버린다', () => {
    const dsn = fakeDsn();
    const options = buildSentryClientOptions(dsn);
    check(isRecord(options), 'sn-3a 실 DSN → 옵션 객체');
    const o = options as unknown as Record<string, unknown>;
    expect(Object.keys(o).sort(), 'sn-3a 옵션 키 집합(정확 — release · integrations · tunnel · debug 0)').toEqual([...OPTION_KEYS].sort());
    check(o.dsn === dsn, 'sn-3a dsn = 입력 그대로');
    check(o.environment === 'prod' && SENTRY_ENVIRONMENT === 'prod', 'sn-3a environment = prod(C-3 — identity-admin ENV와 같은 이름)');
    check(o.tracesSampleRate === 0.1, 'sn-3a tracesSampleRate === 0.1(과제 문면)');
    check(o.replaysSessionSampleRate === 0, 'sn-3a replaysSessionSampleRate === 0(세션 Replay 0)');
    check(o.replaysOnErrorSampleRate === 1, 'sn-3a replaysOnErrorSampleRate === 1.0(오류 때만)');
    check(isDeepStrictEqual(o.tracePropagationTargets, []), 'sn-3a tracePropagationTargets === [](같은 출처 /api/*에도 sentry-trace · baggage 0)');
    check(o.sendClientReports === false, 'sn-3a sendClientReports === false');
    check(isDeepStrictEqual(o.dataCollection, DATA_COLLECTION), 'sn-3a dataCollection 정확(D6)');
    for (const key of ['beforeSend', 'beforeSendSpan', 'beforeBreadcrumb', 'beforeSendLog']) {
      check(typeof o[key] === 'function', `sn-3a ${key} = 함수`);
    }
    // 배선(리뷰 r2): 갈고리 셋이 스크럽 함수 그 자체다 — 항등 함수로 바꾸면 여기서 빨강
    check(o.beforeSend === scrubEvent, 'sn-3a beforeSend === scrubEvent(배선)');
    check(o.beforeSendSpan === scrubSpan, 'sn-3a beforeSendSpan === scrubSpan(배선)');
    check(o.beforeBreadcrumb === scrubBreadcrumb, 'sn-3a beforeBreadcrumb === scrubBreadcrumb(배선)');
    // 행동: 옵션이 돌려준 갈고리에 SENTINEL을 통과시킨다(SDK가 부르는 꼴 — (값, hint))
    const s = sentinels();
    const event = {
      message: `fetch /api/session?code=${s.code}`,
      request: { url: `https://joshuatech.dev/ko?state=${s.state}`, headers: { Cookie: `__Host-jt_session=${s.session}`, 'User-Agent': 'UA-probe' } },
    };
    const crumb = { category: 'fetch', data: { url: `/api/auth/refresh?code=${s.code}`, authorization: `Bearer ${s.bearer}` } };
    const span = { name: `GET /api/session?state=${s.state}`, attributes: { 'http.request.header.cf-access-client-secret': [s.cfSecret] } };
    check(leaked([event, crumb, span], s).length >= 5, 'sn-3a 공허 방지: 갈고리 입력에 SENTINEL이 있다');
    const viaSend = (o.beforeSend as (value: unknown, hint: unknown) => unknown)(event, {});
    const viaCrumb = (o.beforeBreadcrumb as (value: unknown, hint: unknown) => unknown)(crumb, {});
    const viaSpan = (o.beforeSendSpan as (value: unknown) => unknown)(span);
    check(leaked(viaSend, s).length === 0, 'sn-3a beforeSend 통과 뒤 SENTINEL 0');
    check(leaked(viaCrumb, s).length === 0, 'sn-3a beforeBreadcrumb 통과 뒤 SENTINEL 0');
    check(leaked(viaSpan, s).length === 0, 'sn-3a beforeSendSpan 통과 뒤 SENTINEL 0');
    const dropLog = o.beforeSendLog as (log: unknown) => unknown;
    check(dropLog({ level: 'error', message: 'probe' }) === null, 'sn-3a beforeSendLog → null(로그는 하나도 보내지 않는다 — 〔100-2〕)');
    check(buildSentryClientOptions(dsn) !== options, 'sn-3a 호출마다 새 객체');
  });

  it('sn-3b DSN이 비면 옵션 0 — undefined · 빈 문자열 · 공백만 → null', () => {
    for (const [label, value] of [
      ['undefined', undefined],
      ['빈 문자열', ''],
      ['공백만', '  '],
    ] as const) {
      check(buildSentryClientOptions(value) === null, `sn-3b ${label} → null`);
    }
  });

  it('sn-3c Replay 옵션 정확 — maskAllText · maskAllInputs · blockAllMedia = true · useCompression = false · stickySession = false(기기 저장 0) · beforeAddRecordingEvent = 스크럽 · 키 정확(네트워크 상세 0)', () => {
    const replay = REPLAY_OPTIONS as unknown as Record<string, unknown>;
    expect(Object.keys(replay).sort(), 'sn-3c Replay 옵션 키 집합(정확)').toEqual([...REPLAY_KEYS].sort());
    check(replay.maskAllText === true, 'sn-3c maskAllText === true(과제 문면 · bff-api.md)');
    check(replay.maskAllInputs === true, 'sn-3c maskAllInputs === true');
    check(replay.blockAllMedia === true, 'sn-3c blockAllMedia === true');
    check(replay.useCompression === false, 'sn-3c useCompression === false(녹화 payload = 문자열 — 전송 감싸개가 Meta · DOM URL을 지운다)');
    // 기본값 true면 Replay가 방문마다 sessionStorage에 sentryReplaySession을 쓴다(@sentry/replay 11.23.0 build/npm/esm/index.js:4478–4486 saveSession ·
    // :4520 createSession · :6669 기본값) — false면 쓰기 0(읽기 fetchSession도 0 · :4572). 실측 r3: 헤드리스 탐침 전후
    check(replay.stickySession === false, 'sn-3c stickySession === false(sessionStorage 쓰기 0 — Sentry SDK가 방문자 기기에 남기는 것 0)');
    check(replay.beforeAddRecordingEvent === scrubRecordingEvent, 'sn-3c beforeAddRecordingEvent === scrubRecordingEvent');
    check(Object.isFrozen(REPLAY_OPTIONS), 'sn-3c Replay 옵션은 동결');
    const integration = scrubIntegration() as unknown as Record<string, unknown>;
    expect(Object.keys(integration).sort(), 'sn-3c 스크럽 통합 키 집합').toEqual(['name', 'processEvent']);
    check(integration.name === SCRUB_INTEGRATION_NAME && typeof integration.processEvent === 'function', 'sn-3c 스크럽 통합 = { name, processEvent }');
    check(scrubIntegration() !== scrubIntegration(), 'sn-3c 스크럽 통합은 호출마다 새 객체');
  });

  it('sn-3d 형 단언 — 옵션 · dataCollection · Replay 키가 v11 형(BrowserOptions · replayIntegration 인자)에 있는 이름뿐(tsc가 본다)', () => {
    check(optionKeysKnown && dataCollectionKeysKnown && replayKeysKnown, 'sn-3d 형 단언 셋(실패는 typecheck의 형 오류로 드러난다)');
  });

  it('sn-3e 조립 — DSN env가 없거나 비면 init · replayIntegration 0 · onRouterTransitionStart = captureRouterTransitionStart', async () => {
    for (const [label, value] of [
      ['env 없음', undefined],
      ['빈 문자열', ''],
    ] as const) {
      const { mod } = await loadInstrumentation(value);
      check(sdk.init.mock.calls.length === 0, `sn-3e ${label} → init 0`);
      check(sdk.replayIntegration.mock.calls.length === 0, `sn-3e ${label} → replayIntegration 0`);
      check(sdk.makeFetchTransport.mock.calls.length === 0, `sn-3e ${label} → makeFetchTransport 0`);
      check(mod.onRouterTransitionStart === sdk.captureRouterTransitionStart, `sn-3e ${label} → onRouterTransitionStart 내보내기`);
    }
  });

  it('sn-3f 조립 — DSN env가 있으면 init 정확히 1번 · 옵션 = 순수 모듈 값 + integrations(기본 통합은 허용 목록만 + Replay + 스크럽) + transport(makeFetchTransport를 스크럽 감싸개로)', async () => {
    const dsn = fakeDsn();
    const { mod, pure } = await loadInstrumentation(dsn);
    check(sdk.init.mock.calls.length === 1, 'sn-3f init 정확히 1번');
    check(sdk.replayIntegration.mock.calls.length === 1, 'sn-3f replayIntegration 정확히 1번');
    check(sdk.replayIntegration.mock.calls[0][0] === pure.REPLAY_OPTIONS, 'sn-3f replayIntegration 인자 === REPLAY_OPTIONS');
    const arg = sdk.init.mock.calls[0][0] as Record<string, unknown>;
    expect(Object.keys(arg).sort(), 'sn-3f init 옵션 키 = 순수 모듈 키 + integrations + transport').toEqual([...OPTION_KEYS, 'integrations', 'transport'].sort());
    const expected = pure.buildSentryClientOptions(dsn) as unknown as Record<string, unknown>;
    for (const key of OPTION_KEYS) {
      if (typeof expected[key] === 'function') check(arg[key] === expected[key], `sn-3f ${key} = 순수 모듈의 같은 함수`);
      else check(isDeepStrictEqual(arg[key], expected[key]), `sn-3f ${key} = 순수 모듈 값`);
    }
    // integrations = 함수(SDK가 기본 통합 배열을 넘긴다 — 배열을 넘기면 기본 통합이 전부 남는다). 모르는 기본 통합(판 올림 뒤)은 빠진다.
    check(typeof arg.integrations === 'function', 'sn-3f integrations = 함수(배열이면 기본 통합이 전부 켜진다)');
    const defaults = [...BROWSER_DEFAULT_INTEGRATIONS, ...NEXTJS_ADDED_INTEGRATIONS, 'FutureDefaultIntegration'].map((name) => ({ name }));
    const chosen = (arg.integrations as (list: Array<{ name: string }>) => Array<Record<string, unknown>>)(defaults);
    expect(chosen.map((item) => item.name), 'sn-3f 고른 통합 이름(정확 · 순서)').toEqual([...ALLOWED, 'Replay', pure.SCRUB_INTEGRATION_NAME]);
    check(chosen.slice(0, ALLOWED.length).every((item) => defaults.includes(item as { name: string })), 'sn-3f 기본 통합은 SDK가 준 객체 그대로');
    check(chosen[ALLOWED.length] === sdk.replayIntegration.mock.results[0].value, 'sn-3f Replay = replayIntegration 결과');
    const scrub = chosen[ALLOWED.length + 1];
    check(scrub.processEvent === pure.scrubEvent, 'sn-3f 스크럽 통합 processEvent = scrubEvent');
    // transport = 함수 — SDK가 전송 옵션을 넘기면 makeFetchTransport(같은 옵션)를 감싼다. 감싼 send는 replay 녹화 payload를 지운다.
    check(typeof arg.transport === 'function', 'sn-3f transport = 함수');
    check(sdk.makeFetchTransport.mock.calls.length === 0, 'sn-3f init 전에는 makeFetchTransport 0(SDK가 부를 때만)');
    const transportOptions = { url: 'https://o0.ingest.us.sentry.io/api/0/envelope/' };
    const wrapped = (arg.transport as (options: unknown) => { send(envelope: unknown): PromiseLike<unknown>; flush(timeout?: number): PromiseLike<boolean> })(transportOptions);
    check(sdk.makeFetchTransport.mock.calls.length === 1 && sdk.makeFetchTransport.mock.calls[0][0] === transportOptions, 'sn-3f makeFetchTransport(같은 전송 옵션) 정확히 1번');
    const inner = sdk.makeFetchTransport.mock.results[0].value as FakeTransport;
    const s = sentinels();
    const envelope = replayEnvelope({ type: 'replay_event', urls: ['https://joshuatech.dev/ko'] }, recordingPayload([{ type: 4, timestamp: 1, data: { href: `https://joshuatech.dev/ko?code=${s.code}#${s.state}`, width: 1, height: 1 } }]));
    await wrapped.send(envelope);
    check(inner.send.mock.calls.length === 1, 'sn-3f 감싼 send → 안쪽 send 1번');
    check(leaked(envelope, s).length === 2, 'sn-3f 공허 방지: 보낸 envelope에는 SENTINEL이 있다');
    check(leaked(inner.send.mock.calls[0][0], s).length === 0, 'sn-3f 안쪽 send가 받은 envelope SENTINEL 0(Meta href)');
    check(mod.onRouterTransitionStart === sdk.captureRouterTransitionStart, 'sn-3f onRouterTransitionStart 내보내기');
  });

  it('sn-3h 기본 통합 허용 목록 — 정확값 · 설치된 11.23.0 브라우저 기본 통합 + nextjs 추가분 = 허용 ∪ 제외(정확 — 판 올림으로 통합이 늘거나 이름이 바뀌면 빨강)', () => {
    expect([...ALLOWED_DEFAULT_INTEGRATIONS], 'sn-3h 허용 목록(정확 · 순서)').toEqual(ALLOWED);
    check(Object.isFrozen(ALLOWED_DEFAULT_INTEGRATIONS), 'sn-3h 허용 목록은 동결');
    check(ALLOWED.every((name) => !EXCLUDED.includes(name)), 'sn-3h 허용 ∩ 제외 = 0');
    // 설치본에서 읽는다: apps/web → @sentry/nextjs → @sentry/react → @sentry/browser(pnpm 격리 — 직접 의존이 아니라 사슬로 푼다)
    const nextjsManifest = realpathSync(createRequire(import.meta.url).resolve('@sentry/nextjs/package.json'));
    const reactManifest = realpathSync(createRequire(nextjsManifest).resolve('@sentry/react/package.json'));
    const browser = createRequire(reactManifest)('@sentry/browser') as {
      SDK_VERSION: string;
      getDefaultIntegrations: (options: unknown) => Array<{ name: string }>;
      browserTracingIntegration: () => { name: string };
    };
    check(browser.SDK_VERSION === SENTRY_VERSION, 'sn-3h 설치된 @sentry/browser = 11.23.0');
    expect(browser.getDefaultIntegrations({}).map((item) => item.name), 'sn-3h 설치본 브라우저 기본 통합(정확 · 순서)').toEqual(BROWSER_DEFAULT_INTEGRATIONS);
    check(browser.browserTracingIntegration().name === 'BrowserTracing', 'sn-3h nextjs가 더하는 추적 통합 이름 = BrowserTracing');
    expect([...ALLOWED, ...EXCLUDED].sort(), 'sn-3h 허용 ∪ 제외 = 기본 통합 전부').toEqual([...BROWSER_DEFAULT_INTEGRATIONS, ...NEXTJS_ADDED_INTEGRATIONS].sort());
  });

  it('sn-3i selectIntegrations — 허용 이름만(SDK 순서) + 덧붙임 · 모르는 이름 · 제외 이름은 빠진다 · 입력 배열은 그대로', () => {
    const defaults = ['Unknown', ...EXCLUDED, ...ALLOWED].map((name) => ({ name }));
    const before = defaults.map((item) => item.name);
    const extra = { name: 'Extra' };
    const out = selectIntegrations(defaults, [extra]);
    expect(out.map((item) => item.name), 'sn-3i 결과 이름(정확)').toEqual([...ALLOWED, 'Extra']);
    check(out[out.length - 1] === extra, 'sn-3i 덧붙임은 그 객체 그대로');
    expect(defaults.map((item) => item.name), 'sn-3i 입력 배열은 바뀌지 않는다').toEqual(before);
    expect(selectIntegrations([{ name: 'BrowserSession' }, { name: 'ConversationId' }], []), 'sn-3i 제외만 있으면 빈 배열').toEqual([]);
  });

  it('sn-3g 원문 스캔 — instrumentation-client.ts · 순수 모듈에 로그 API · 콘솔 로깅 통합 · 옛 로그 옵션 · 실험 묶음 · 터널 0 · 쿠키 · 저장소 API 0(pg-7 몫 — T100 보정) / 양성 짝: 같은 판정이 심은 글에서는 걸린다', () => {
    for (const rel of SENTRY_FILES) {
      const text = readFileSync(join(WEB, rel), 'utf8');
      const hits = FORBIDDEN_WORDS.filter((pattern) => pattern.test(text)).map(String);
      check(hits.length === 0, `sn-3g ${rel} 금지 낱말 0 — ${hits.join(' · ')}`);
    }
    // 쿠키 · 저장소 API: pg-7이 빼는 자리 전체(src/observability/** — 링크 · 특수 파일은 위반) + instrumentation-client.ts
    const observed: string[] = [];
    const odd: string[] = [];
    const walk = (rel: string): void => {
      for (const entry of readdirSync(join(WEB, rel), { withFileTypes: true })) {
        const child = `${rel}/${entry.name}`;
        if (entry.isDirectory()) walk(child);
        else if (entry.isFile()) observed.push(child);
        else odd.push(child);
      }
    };
    walk('src/observability');
    check(odd.length === 0, 'sn-3g src/observability 아래 디렉터리 · 일반 파일 밖 항목 0');
    check(observed.includes('src/observability/sentry-client.ts'), 'sn-3g 공허 방지: src/observability/sentry-client.ts가 훑는 목록에 있다');
    for (const rel of [...observed, 'instrumentation-client.ts']) {
      const text = readFileSync(join(WEB, rel), 'utf8');
      const storage = STORAGE_API_TOKENS.filter((token) => text.includes(token));
      check(storage.length === 0, `sn-3g ${rel} 쿠키 · 저장소 API 0 — ${storage.join(' · ')}`);
    }
    const planted = ['Sentry.logger.info(1);', 'integrations: [Sentry.consoleLoggingIntegration()]', '{ enableLogs: false }', '{ _experiments: {} }', '{ tunnel: true }'];
    const unseen = planted.filter((text) => !FORBIDDEN_WORDS.some((pattern) => pattern.test(text)));
    check(unseen.length === 0, `sn-3g 양성 짝 — 걸리지 않은 심은 글 ${unseen.length}개`);
    const plantedStorage = ['const c = document.cookie;', 'await cookies();', 'localStorage.getItem(k);', 'sessionStorage.setItem(k, v);', 'await cookieStore.get(k);', 'response.cookies.set(k, v);'];
    const unseenStorage = plantedStorage.filter((text) => !STORAGE_API_TOKENS.some((token) => text.includes(token)));
    check(unseenStorage.length === 0, `sn-3g 양성 짝 — 걸리지 않은 쿠키 · 저장소 API 글 ${unseenStorage.length}개`);
  });
});

describe('스크럽(sn-4 · bff-api.md 마스킹 금지 값)', () => {
  it('sn-4a 오류 이벤트 — SENTINEL(code · state · __Host-jt_* · Authorization · CF-Access-* · CF_Authorization)이 어디에도 0 · 요청 = url(질의 · 조각 0) · 허용 머리(User-Agent)만 · user 0 · 입력은 그대로(복사)', () => {
    const s = sentinels();
    const event = {
      event_id: 'e'.repeat(32),
      message: `load failed https://joshuatech.dev/api/auth/callback?code=${s.code}&state=${s.state}`,
      request: {
        url: `https://joshuatech.dev/ko?code=${s.code}&state=${s.state}#${s.state}`,
        method: 'GET',
        query_string: `code=${s.code}&state=${s.state}`,
        cookies: { '__Host-jt_session': s.session },
        headers: {
          'User-Agent': 'UA-probe',
          Cookie: `__Host-jt_session=${s.session}; __Host-jt_csrf=${s.csrf}`,
          Authorization: `Bearer ${s.bearer}`,
          'CF-Access-Client-Id': s.cfId,
          'CF-Access-Client-Secret': s.cfSecret,
          Referer: `https://joshuatech.dev/en?state=${s.state}`,
        },
        data: { code: s.code },
      },
      user: { id: 'u-probe', ip_address: '{{auto}}', email: 'probe@example.invalid' },
      exception: {
        values: [
          {
            type: 'TypeError',
            value: `Failed to fetch /api/proxy/identity-admin/tenants/me?code=${s.code}`,
            // 둘째 프레임 = 인라인 스크립트(filename = 문서 URL — 경로에 '가 있어도 질의 · 조각 0 · 리뷰 r3 후속)
            stacktrace: {
              frames: [
                { filename: `https://joshuatech.dev/_next/static/chunks/a.js?state=${s.state}`, function: 'f' },
                { filename: `app:///ko/it's-notes?email=probe#${s.state}`, function: '?' },
              ],
            },
          },
        ],
      },
      breadcrumbs: [
        { category: 'navigation', data: { from: `/ko?code=${s.code}`, to: `/en#state=${s.state}` } },
        { category: 'fetch', data: { method: 'GET', url: `/api/session?state=${s.state}`, status_code: 200 } },
        { category: 'xhr', data: { method: 'POST', url: `https://joshuatech.dev/api/auth/logout?code=${s.code}` } },
        {
          category: 'console',
          level: 'log',
          message: `cookie __Host-jt_pkce=${s.pkce}; CF_Authorization=${s.cfAuth}`,
          data: { arguments: [`authorization: Bearer ${s.bearer}`, { 'cf-access-jwt-assertion': s.cfJwt }] },
        },
      ],
      tags: { page: `/ko?code=${s.code}` },
      extra: { link: `https://joshuatech.dev/ja?state=${s.state}` },
      contexts: { trace: { data: { 'url.full': `https://joshuatech.dev/ko?code=${s.code}`, 'url.query': `code=${s.code}` } } },
    };
    const before = JSON.stringify(event);
    const out = scrubEvent(event) as unknown as Record<string, unknown>;
    const left = leaked(out, s);
    check(left.length === 0, `sn-4a SENTINEL 0 — 남은 종류: ${left.join(' · ')}`);
    check(JSON.stringify(event) === before, 'sn-4a 입력 이벤트는 바뀌지 않는다(복사본을 돌려준다)');
    check(leaked(event, s).length === Object.keys(s).length, 'sn-4a 공허 방지: 입력에는 SENTINEL 종류가 모두 있다');
    const request = out.request as Record<string, unknown>;
    expect(Object.keys(request).sort(), 'sn-4a request 키 = url · method · headers').toEqual(['headers', 'method', 'url']);
    check(request.url === 'https://joshuatech.dev/ko', 'sn-4a request.url = 질의 · 조각을 뗀 값');
    check(isDeepStrictEqual(request.headers, { 'User-Agent': 'UA-probe' }), 'sn-4a request.headers = User-Agent만');
    check(!Object.hasOwn(out, 'user'), 'sn-4a user 0');
    const crumbs = out.breadcrumbs as Array<Record<string, Record<string, unknown>>>;
    check(crumbs[0].data.from === '/ko' && crumbs[0].data.to === '/en', 'sn-4a navigation from · to = 경로만');
    check(crumbs[1].data.url === '/api/session' && crumbs[1].data.method === 'GET' && crumbs[1].data.status_code === 200, 'sn-4a fetch url = 경로만 · 나머지 키 그대로');
    check(crumbs[2].data.url === 'https://joshuatech.dev/api/auth/logout', 'sn-4a xhr url = 질의 0');
    const value = ((out.exception as Record<string, unknown[]>).values[0] as Record<string, unknown>).value;
    check(value === 'Failed to fetch /api/proxy/identity-admin/tenants/me', 'sn-4a 예외 value 안 URL의 질의 0 · 나머지 글 그대로');
  });

  it('sn-4b 브레드크럼 — 하나씩 넣어도 SENTINEL 0 / 양성 짝: 질의 없는 URL · 경로는 그대로', () => {
    const s = sentinels();
    const crumbs = [
      { category: 'navigation', data: { from: `https://joshuatech.dev/ko?code=${s.code}&state=${s.state}`, to: `/en?state=${s.state}` } },
      { category: 'fetch', data: { method: 'POST', url: `https://joshuatech.dev/api/auth/refresh?code=${s.code}` } },
      { category: 'console', message: `Authorization: Bearer ${s.bearer}`, data: { arguments: [`__Host-jt_csrf=${s.csrf}`, { cookie: `__Host-jt_session=${s.session}` }] } },
    ];
    for (const [index, crumb] of crumbs.entries()) {
      const left = leaked(scrubBreadcrumb(crumb), s);
      check(left.length === 0, `sn-4b 브레드크럼 ${index} SENTINEL 0 — 남은 종류: ${left.join(' · ')}`);
    }
    const quiet = [
      { category: 'navigation', data: { from: '/ko', to: 'https://joshuatech.dev/en' } },
      { category: 'fetch', data: { method: 'GET', url: '/api/session', status_code: 401 } },
      { category: 'ui.click', message: 'body > main > a.nav' },
    ];
    for (const [index, crumb] of quiet.entries()) {
      check(isDeepStrictEqual(scrubBreadcrumb(crumb), crumb), `sn-4b 양성 짝 ${index} — 질의 없는 브레드크럼은 그대로`);
    }
    for (const url of ['https://joshuatech.dev/en', '/api/session', '/ko', 'https://cdn.joshuatech.dev/cdn-cgi/image/w=640/a.png']) {
      check(scrubUrl(url) === url, 'sn-4b 양성 짝 — 질의 없는 URL은 scrubUrl 뒤 그대로');
    }
    check(scrubUrl('/ko?x=1#y') === '/ko', 'sn-4b scrubUrl = 첫 ? · # 앞까지');
  });

  it('sn-4c Replay — replay 이벤트(처리기 통합) · 녹화(SDK 관문을 본뜬다: beforeAddRecordingEvent는 Custom(5)에만 · Meta(4) · DOM(2 · 3)은 전송 감싸개) 어디에도 SENTINEL 0 / 양성 짝', () => {
    const s = sentinels();
    const integration = scrubIntegration();
    const replayEvent = {
      type: 'replay_event',
      replay_id: 'r'.repeat(32),
      urls: [`https://joshuatech.dev/ko?code=${s.code}&state=${s.state}`, 'https://joshuatech.dev/en'],
      request: { url: `https://joshuatech.dev/ko#state=${s.state}`, headers: { 'User-Agent': 'UA-probe', Cookie: `__Host-jt_session=${s.session}` } },
    };
    const processed = integration.processEvent(replayEvent) as unknown as Record<string, unknown>;
    check(leaked(processed, s).length === 0, 'sn-4c replay 이벤트 SENTINEL 0');
    check(isDeepStrictEqual(processed.urls, ['https://joshuatech.dev/ko', 'https://joshuatech.dev/en']), 'sn-4c replay 이벤트 urls = 질의 · 조각을 뗀 값');
    // rrweb 프레임: Meta(4 — 첫 스냅숏 · pushState 뒤 다시) · 전체 스냅숏(2 — 링크 · 폼 · 이미지 속성) · 증분(3 — 추가 노드 · 속성 변경) · Custom(5)
    const frames: Array<Record<string, unknown>> = [
      { type: 4, timestamp: 1, data: { href: `https://joshuatech.dev/ko?code=${s.code}&state=${s.state}#${s.pkce}`, width: 1, height: 1 } },
      {
        type: 2,
        timestamp: 2,
        data: {
          node: {
            type: 0,
            id: 1,
            childNodes: [
              {
                type: 2,
                id: 2,
                tagName: 'html',
                attributes: { lang: 'ko' },
                childNodes: [
                  { type: 2, id: 3, tagName: 'a', attributes: { href: `https://joshuatech.dev/en?state=${s.state}`, class: 'nav' }, childNodes: [{ type: 3, id: 4, textContent: '***' }] },
                  { type: 2, id: 5, tagName: 'form', attributes: { action: `/api/x?code=${s.code}`, method: 'post' }, childNodes: [] },
                  { type: 2, id: 6, tagName: 'img', attributes: { src: `https://cdn.joshuatech.dev/a.png?sig=${s.cfJwt}`, alt: '사진' }, childNodes: [] },
                  { type: 2, id: 7, tagName: 'use', attributes: { 'xlink:href': '#icon' }, childNodes: [] },
                ],
              },
            ],
          },
          initialOffset: { left: 0, top: 0 },
        },
      },
      {
        type: 3,
        timestamp: 3,
        data: {
          source: 0,
          adds: [{ parentId: 2, nextId: null, node: { type: 2, id: 8, tagName: 'a', attributes: { HREF: `/ja?code=${s.code}` }, childNodes: [] } }],
          removes: [],
          texts: [],
          attributes: [{ id: 3, attributes: { href: `https://joshuatech.dev/ko#state=${s.state}` } }],
        },
      },
      { type: 5, timestamp: 4, data: { tag: 'breadcrumb', payload: { category: 'navigation', data: { from: `/ko?code=${s.code}`, to: '/en' } } } },
      {
        type: 5,
        timestamp: 5,
        data: { tag: 'performanceSpan', payload: { op: 'resource.fetch', description: `https://joshuatech.dev/api/session?state=${s.state}`, startTimestamp: 1, endTimestamp: 2, data: { method: 'GET', statusCode: 200 } } },
      },
      { type: 5, timestamp: 6, data: { tag: 'breadcrumb', payload: { category: 'console', message: `__Host-jt_pkce=${s.pkce}`, data: { arguments: [`Bearer ${s.bearer}`] } } } },
      { type: 4, timestamp: 7, data: { href: `https://joshuatech.dev/en?x=${s.cfAuth}`, width: 1, height: 1 } },
    ];
    // SDK 관문(@sentry/replay 11.23.0 maybeApplyCallback — isCustomEvent일 때만 콜백): Custom만 콜백을 지난다
    const gated = frames.map((frame) => (frame.type === 5 ? REPLAY_OPTIONS.beforeAddRecordingEvent(frame) : frame));
    for (const [index, frame] of gated.entries()) {
      if (frames[index].type === 5) check(leaked(frame, s).length === 0, `sn-4c Custom 프레임 ${index} — 콜백 뒤 SENTINEL 0`);
    }
    check(scrubRecordingEvent(frames[0]) === frames[0], 'sn-4c 콜백은 Meta를 다루지 않는다(SDK가 부르지 않는 갈래 0 — 같은 참조)');
    for (const type of [2, 3]) {
      const dom = frames.find((frame) => frame.type === type)!;
      check(scrubRecordingEvent(dom) === dom, `sn-4c 콜백은 DOM 프레임 type ${type}를 다루지 않는다(같은 참조)`);
    }
    const envelope = replayEnvelope(processed, recordingPayload(gated, 3));
    const before = JSON.stringify(envelope);
    check(leaked(envelope, s).length >= 5, 'sn-4c 공허 방지: 전송 전 envelope에는 Meta · DOM 속성의 SENTINEL이 남아 있다(콜백만으로는 못 지운다)');
    const out = scrubEnvelope(envelope);
    check(out !== null, 'sn-4c 스크럽 결과 = envelope(버리지 않는다)');
    const left = leaked(out, s);
    check(left.length === 0, `sn-4c 전송 감싸개 뒤 SENTINEL 0 — 남은 종류: ${left.join(' · ')}`);
    check(JSON.stringify(envelope) === before, 'sn-4c 입력 envelope은 바뀌지 않는다');
    const [header, payload] = recordingItem(out);
    check(header.length === utf8Length(payload), 'sn-4c 항목 머리 length = 새 payload의 UTF-8 바이트 수(한글 속성 포함)');
    const [headLine, scrubbed] = readPayload(payload);
    check(headLine === JSON.stringify({ segment_id: 3 }), 'sn-4c payload 머리 줄 그대로');
    check(scrubbed.length === frames.length, 'sn-4c 프레임 수 그대로');
    const metaHref = (scrubbed[0].data as Record<string, unknown>).href;
    check(metaHref === 'https://joshuatech.dev/ko' && (scrubbed[6].data as Record<string, unknown>).href === 'https://joshuatech.dev/en', 'sn-4c Meta href = 질의 · 조각을 뗀 값(둘 다)');
    const html = ((((scrubbed[1].data as Record<string, unknown>).node as Record<string, unknown>).childNodes as unknown[])[0] as Record<string, unknown>).childNodes as Array<Record<string, Record<string, unknown>>>;
    check(html[0].attributes.href === 'https://joshuatech.dev/en' && html[0].attributes.class === 'nav', 'sn-4c 스냅숏 a href = 질의 0 · 그 밖 속성 그대로');
    check(html[1].attributes.action === '/api/x' && html[1].attributes.method === 'post', 'sn-4c 스냅숏 form action = 질의 0');
    check(html[2].attributes.src === 'https://cdn.joshuatech.dev/a.png' && html[2].attributes.alt === '사진', 'sn-4c 스냅숏 img src = 질의 0 · alt 그대로');
    check(html[3].attributes['xlink:href'] === '#icon', 'sn-4c 양성 짝 — 문서 안 조각 참조(#…)는 그대로');
    const mutation = scrubbed[2].data as { adds: Array<{ node: { attributes: Record<string, unknown> } }>; attributes: Array<{ attributes: Record<string, unknown> }> };
    check(mutation.adds[0].node.attributes.HREF === '/ja', 'sn-4c 증분 추가 노드 href(대소문자 무시) = 질의 0');
    check(mutation.attributes[0].attributes.href === 'https://joshuatech.dev/ko', 'sn-4c 증분 속성 변경 href = 조각 0');
    // 양성 짝: 질의 · 자격이 없는 녹화는 프레임 내용이 그대로다
    const quietFrames = [
      { type: 4, timestamp: 1, data: { href: 'https://joshuatech.dev/en', width: 2, height: 2 } },
      { type: 2, timestamp: 2, data: { node: { type: 0, id: 1, childNodes: [{ type: 2, id: 2, tagName: 'a', attributes: { href: 'https://joshuatech.dev/ko' }, childNodes: [] }] } } },
      { type: 5, timestamp: 3, data: { tag: 'breadcrumb', payload: { category: 'navigation', data: { from: '/ko', to: '/en' } } } },
    ];
    const quietOut = scrubEnvelope(replayEnvelope({ type: 'replay_event' }, recordingPayload(quietFrames)));
    check(quietOut !== null && isDeepStrictEqual(readPayload(recordingItem(quietOut)[1])[1], quietFrames), 'sn-4c 양성 짝 — 질의 없는 녹화는 프레임 그대로');
  });

  it('sn-4d 스트리밍 span — name · 속성의 URL 질의 0 · url.query · 쿠키 · 자격 머리 속성 0 · 그 밖 속성 그대로', () => {
    const s = sentinels();
    const span = {
      trace_id: 't'.repeat(32),
      span_id: 's'.repeat(16),
      name: `GET /api/session?code=${s.code}`,
      start_timestamp: 1,
      end_timestamp: 2,
      status: 'ok',
      is_segment: false,
      attributes: {
        'sentry.op': 'http.client',
        'url.full': `https://joshuatech.dev/api/session?code=${s.code}&state=${s.state}`,
        'url.query': `code=${s.code}`,
        'url.fragment': `state=${s.state}`,
        'http.request.header.cookie': [`__Host-jt_session=${s.session}`],
        'http.request.header.authorization': [`Bearer ${s.bearer}`],
        'http.request.header.cf-access-client-secret': [s.cfSecret],
        'http.response.status_code': 200,
      },
    };
    const out = scrubSpan(span) as unknown as { name: string; attributes: Record<string, unknown> };
    const left = leaked(out, s);
    check(left.length === 0, `sn-4d span SENTINEL 0 — 남은 종류: ${left.join(' · ')}`);
    check(out.name === 'GET /api/session', 'sn-4d span name = 질의 0');
    expect(Object.keys(out.attributes).sort(), 'sn-4d 남는 속성 키').toEqual(['http.response.status_code', 'sentry.op', 'url.full']);
    check(out.attributes['url.full'] === 'https://joshuatech.dev/api/session', 'sn-4d url.full = 질의 0');
    check(out.attributes['http.response.status_code'] === 200 && out.attributes['sentry.op'] === 'http.client', 'sn-4d 그 밖 속성 그대로');
    const quiet = { ...span, name: 'GET /api/health', attributes: { 'sentry.op': 'http.client', 'url.full': 'https://joshuatech.dev/api/health', 'http.response.status_code': 503 } };
    check(isDeepStrictEqual(scrubSpan(quiet), quiet), 'sn-4d 양성 짝 — 질의 · 자격 속성 없는 span은 그대로(null 0)');
  });

  it('sn-4e 표 사례 — 글 규칙마다(URL 밖 code= · ;state= · 접두 없는 옛 쿠키 · Set-Cookie 머리 줄 · CF-Access 머리 줄 · Basic) · 자격 키마다 · 깊이 상한 · 순환 · 클래스 인스턴스', () => {
    const token = (): string => `snv${hex(6)}`;
    // 글 규칙: 사례마다 그 규칙 하나만 잡을 수 있는 꼴
    const textCases: Array<[string, (v: string) => string]> = [
      ['URL 밖 code=', (v) => `oauth code=${v} done`],
      ['URL 밖 ;state=', (v) => `x;state=${v}`],
      ['접두 없는 옛 쿠키 jt_session=', (v) => `jt_session=${v}`],
      ['__Secure- 접두 쿠키', (v) => `__Secure-jt_csrf=${v}`],
      ['CF_Authorization=', (v) => `CF_Authorization=${v}`],
      ['Set-Cookie 머리 줄(다른 쿠키 이름)', (v) => `Set-Cookie: other=${v}`],
      ['CF-Access 머리 줄', (v) => `cf-access-client-secret: ${v}`],
      ['Proxy-Authorization 머리 줄', (v) => `Proxy-Authorization=${v}`],
      ['Basic 자격', (v) => `auth Basic ${v}`],
      ['Bearer 자격', (v) => `auth bearer ${v}`],
      ['x-csrf-token 머리 줄(리뷰 r3)', (v) => `x-csrf-token: ${v}`],
      ['X-CSRF-Token= 꼴(리뷰 r3)', (v) => `X-CSRF-Token=${v}`],
      ['조각만 있는 #code=(리뷰 r3)', (v) => `#code=${v}`],
      ['글 속 조각 #state=(리뷰 r3)', (v) => `location.hash was #state=${v}&x=1`],
    ];
    for (const [label, make] of textCases) {
      const value = token();
      check(make(value).includes(value), `sn-4e 공허 방지 — ${label}`);
      check(!scrubText(make(value)).includes(value), `sn-4e 글 규칙 — ${label}`);
    }
    // 자격 키: 값은 어느 글 규칙에도 걸리지 않는 토큰 — 키로만 지워진다(대소문자 · http.*.header. 접두 무시)
    const keys = [
      'cookie',
      'Cookie',
      'cookies',
      'set-cookie',
      'SET-COOKIE',
      'authorization',
      'proxy-authorization',
      'cf_authorization',
      'query_string',
      'query',
      'fragment',
      'url.query',
      'url.fragment',
      'http.query',
      'http.fragment',
      'cf-access-client-id',
      'CF-Access-Jwt-Assertion',
      'http.request.header.cookie',
      'http.response.header.set-cookie',
      'x-csrf-token',
      'X-CSRF-Token',
      'http.request.header.x-csrf-token',
    ];
    for (const key of keys) {
      const value = token();
      const out = scrubBreadcrumb({ category: 'probe', data: { [key]: value, keep: 'ok' } }) as unknown as { data: Record<string, unknown> };
      check(!JSON.stringify(out).includes(value) && !Object.hasOwn(out.data, key), `sn-4e 자격 키 — ${key}`);
      check(out.data.keep === 'ok', `sn-4e 자격 키 — ${key} 옆 값 그대로`);
    }
    // 깊이 상한: 32단보다 깊은 값은 [Filtered](실패 쪽으로 닫힘) / 양성 짝: 얕은 값은 그대로
    const deepValue = token();
    let deep: Record<string, unknown> = { leaf: deepValue };
    for (let level = 0; level < 40; level += 1) deep = { next: deep };
    check(!JSON.stringify(scrubBreadcrumb(deep)).includes(deepValue), 'sn-4e 깊이 상한 — 40단 아래 값 0');
    let shallow: Record<string, unknown> = { leaf: 'keep' };
    for (let level = 0; level < 10; level += 1) shallow = { next: shallow };
    check(isDeepStrictEqual(scrubBreadcrumb(shallow), shallow), 'sn-4e 깊이 상한 양성 짝 — 10단은 그대로');
    // 순환: 끝나고 · 순환은 같은 복사본을 가리킨다
    const loop: Record<string, unknown> = { label: 'loop' };
    loop.self = loop;
    const loopOut = scrubBreadcrumb(loop) as Record<string, unknown>;
    check(loopOut !== loop && loopOut.self === loopOut, 'sn-4e 순환 — 끝나고 순환은 같은 복사본');
    // 클래스 인스턴스 · DOM 같은 것: 내려가지 않고 같은 참조
    class Box {
      readonly inner: string;
      constructor(inner: string) {
        this.inner = inner;
      }
    }
    const box = new Box('kept');
    const boxOut = scrubBreadcrumb({ data: { box } }) as unknown as { data: { box: unknown } };
    check(boxOut.data.box === box, 'sn-4e 클래스 인스턴스 — 같은 참조(평범한 객체만 내려간다)');
  });

  it('sn-4f 전송 감싸개 — replay 녹화가 없는 envelope = 같은 참조 · 읽을 수 없는 녹화(압축 바이트 · 머리 줄 없음 · JSON 아님 · 배열 아님) · envelope 꼴이 아님 = 버림(null) · scrubbingTransport는 버린 것을 보내지 않고 flush는 그대로', async () => {
    const s = sentinels();
    const eventEnvelope = [{ event_id: 'e'.repeat(32) }, [[{ type: 'event' }, { message: 'already scrubbed' }]]];
    check(scrubEnvelope(eventEnvelope) === eventEnvelope, 'sn-4f 녹화 없는 envelope = 같은 참조(오류 · span · 세션은 앞 갈고리 몫)');
    const metaFrames = [{ type: 4, timestamp: 1, data: { href: `https://joshuatech.dev/ko?code=${s.code}`, width: 1, height: 1 } }];
    const unreadable: Array<[string, unknown]> = [
      ['압축 바이트(Uint8Array)', new TextEncoder().encode(recordingPayload(metaFrames))],
      ['머리 줄 없음', JSON.stringify(metaFrames)],
      ['JSON 아님', `${JSON.stringify({ segment_id: 0 })}\n[{"type":4,`],
      ['배열 아님', `${JSON.stringify({ segment_id: 0 })}\n{"type":4}`],
      ['머리 줄이 객체 아님', `[1]\n${JSON.stringify(metaFrames)}`],
    ];
    for (const [label, payload] of unreadable) {
      check(scrubEnvelope(replayEnvelope({ type: 'replay_event' }, payload)) === null, `sn-4f 읽을 수 없는 녹화 → 버림 — ${label}`);
    }
    const validRecording = recordingPayload(metaFrames);
    for (const [label, shape] of [
      ['배열 아님', { items: [] }],
      ['항목 칸이 배열 아님', [{}, {}]],
      ['항목이 쌍 아님(녹화 옆)', [{}, [[{ type: 'event' }], [{ type: 'replay_recording', length: utf8Length(validRecording) }, validRecording]]]],
      ['항목 머리가 객체 아님(녹화 옆)', [{}, [['event', {}], [{ type: 'replay_recording', length: utf8Length(validRecording) }, validRecording]]]],
    ] as const) {
      check(scrubEnvelope(shape) === null, `sn-4f envelope 꼴 아님 → 버림 — ${label}`);
    }
    // Custom 프레임이 콜백을 거치지 않았어도(SDK가 콜백을 건너뛴 경우) 전송 감싸개가 한 번 더 지운다
    const rawCustom = [{ type: 5, timestamp: 1, data: { tag: 'breadcrumb', payload: { category: 'fetch', data: { url: `/api/session?state=${s.state}` } } } }];
    const customOut = scrubEnvelope(replayEnvelope({ type: 'replay_event' }, recordingPayload(rawCustom)));
    check(customOut !== null && leaked(customOut, s).length === 0, 'sn-4f 콜백을 거치지 않은 Custom 프레임도 전송 전 SENTINEL 0');
    // scrubbingTransport: 지운 것을 보낸다 · 버린 것은 보내지 않는다(statusCode 없는 빈 응답) · flush는 그대로 넘긴다
    const send = vi.fn((_envelope: unknown) => Promise.resolve({ statusCode: 200 }));
    const flush = vi.fn((_timeout?: number) => Promise.resolve(true));
    const transport = scrubbingTransport({ send, flush });
    const sent = await transport.send(replayEnvelope({ type: 'replay_event' }, recordingPayload(metaFrames)));
    check(send.mock.calls.length === 1 && leaked(send.mock.calls[0][0], s).length === 0, 'sn-4f 감싼 send → 지운 envelope 1번');
    check(isDeepStrictEqual(sent, { statusCode: 200 }), 'sn-4f 감싼 send는 안쪽 응답을 돌려준다');
    check((await transport.send(eventEnvelope)) !== undefined && send.mock.calls[1][0] === eventEnvelope, 'sn-4f 녹화 없는 envelope은 그 객체 그대로 보낸다');
    const dropped = await transport.send(replayEnvelope({ type: 'replay_event' }, new TextEncoder().encode(recordingPayload(metaFrames))));
    check(send.mock.calls.length === 2, 'sn-4f 버린 envelope은 보내지 않는다');
    check(isDeepStrictEqual(dropped, {}), 'sn-4f 버린 envelope의 응답 = {}(statusCode 없음 — replay가 오류로 보지 않는다)');
    check((await transport.flush(1234)) === true && flush.mock.calls.length === 1 && flush.mock.calls[0][0] === 1234, 'sn-4f flush는 그대로 넘긴다');
  });

  it('sn-4g 리뷰 r3 틈 — (b) URL 키(url · from · to · urls · url.full · http.url · href · src)의 상대 · 질의만 값도 질의 · 조각 0 · (c) x-csrf-token 키 · 머리 0 · (d) Replay imagesrcset 질의 0 / 양성 짝: URL 키가 아닌 글의 ?는 그대로', () => {
    const v = (): string => `snv${hex(6)}`;
    // (b) 꼴이 아니라 키로 판정 — 슬래시 없는 상대 경로 · 질의만 · 조각
    const [v1, v2, v3, v4, v5, v6, v7, v8] = [v(), v(), v(), v(), v(), v(), v(), v()];
    const fetchCrumb = scrubBreadcrumb({ category: 'fetch', data: { method: 'GET', url: `api/x?email=${v1}`, status_code: 200 } }) as { data: Record<string, unknown> };
    check(fetchCrumb.data.url === 'api/x' && fetchCrumb.data.method === 'GET' && fetchCrumb.data.status_code === 200, 'sn-4g (b) fetch url(슬래시 없는 상대) = 질의 0 · 나머지 그대로');
    const navCrumb = scrubBreadcrumb({ category: 'navigation', data: { from: `?invite=${v2}`, to: `ko?ref=${v3}#${v4}` } }) as { data: Record<string, unknown> };
    check(navCrumb.data.from === '' && navCrumb.data.to === 'ko', 'sn-4g (b) navigation from(질의만) = 빈 값 · to(상대) = 경로만');
    const span = scrubSpan({ name: 'GET', attributes: { 'url.full': `api/x?email=${v5}`, 'http.url': `x?y=${v6}`, 'sentry.op': 'http.client' } }) as { attributes: Record<string, unknown> };
    check(span.attributes['url.full'] === 'api/x' && span.attributes['http.url'] === 'x' && span.attributes['sentry.op'] === 'http.client', 'sn-4g (b) span url.full · http.url = 질의 0');
    const replayEvent = scrubEvent({ type: 'replay_event', urls: [`?invite=${v7}`, 'https://joshuatech.dev/ko'] }) as { urls: unknown[] };
    check(isDeepStrictEqual(replayEvent.urls, ['', 'https://joshuatech.dev/ko']), 'sn-4g (b) replay_event urls(질의만) = 빈 값 · 질의 없는 URL 그대로');
    const consoleObject = scrubBreadcrumb({ category: 'console', data: { arguments: [{ href: `next?token=${v8}`, src: `img.png#${v8}` }] } });
    check(!JSON.stringify(consoleObject).includes(v8), 'sn-4g (b) 콘솔 객체의 href · src 키 = 질의 · 조각 0');
    check(![fetchCrumb, navCrumb, span, replayEvent].some((value) => [v1, v2, v3, v4, v5, v6, v7].some((token) => JSON.stringify(value).includes(token))), 'sn-4g (b) SENTINEL 0');
    // (b) 리뷰 r4 S5 — 키 판정의 변이 감도: url.path 키(글 규칙이 못 잡는 슬래시 없는 값) · 대문자 키 URL(toLowerCase)
    const [v9, v10] = [v(), v()];
    const pathSpan = scrubSpan({ name: 'GET', attributes: { 'url.path': `api/x?e=${v9}`, 'sentry.op': 'http.client' } }) as { attributes: Record<string, unknown> };
    check(pathSpan.attributes['url.path'] === 'api/x' && !JSON.stringify(pathSpan).includes(v9), 'sn-4g (b) span url.path = 질의 0(URL_KEYS의 url.path)');
    const upperCrumb = scrubBreadcrumb({ category: 'fetch', data: { URL: `api/x?e=${v10}`, method: 'GET' } }) as { data: Record<string, unknown> };
    check(upperCrumb.data.URL === 'api/x' && upperCrumb.data.method === 'GET' && !JSON.stringify(upperCrumb).includes(v10), 'sn-4g (b) 대문자 키 URL = 질의 0(키는 대소문자 무시)');
    // 양성 짝: URL 키가 아닌 글의 ? · #는 글 규칙만 적용된다(자르지 않는다)
    const quiet = { category: 'console', message: 'Are you sure? yes #1', data: { arguments: ['why? because', { label: 'a?b#c' }] } };
    check(isDeepStrictEqual(scrubBreadcrumb(quiet), quiet), 'sn-4g 양성 짝 — URL 키가 아닌 글의 ? · #는 그대로');
    // (c) x-csrf-token — 키(대소문자 · http.request.header. 접두 무시) · 머리 줄
    const csrf = v();
    const csrfSpan = scrubSpan({ name: 'POST /api/auth/refresh', attributes: { 'http.request.header.x-csrf-token': [csrf], 'sentry.op': 'http.client' } });
    const csrfCrumb = scrubBreadcrumb({ category: 'console', message: `x-csrf-token: ${csrf}`, data: { headers: { 'X-CSRF-Token': csrf } } });
    check(!JSON.stringify([csrfSpan, csrfCrumb]).includes(csrf), 'sn-4g (c) x-csrf-token 값 0(span 속성 · 머리 객체 · 머리 줄)');
    // (d) Replay DOM — link imagesrcset의 질의 0(전송 감싸개) / 양성 짝: imagesizes(URL 아님) 그대로
    const sig = v();
    const frames = [
      {
        type: 2,
        timestamp: 1,
        data: {
          node: {
            type: 0,
            id: 1,
            childNodes: [{ type: 2, id: 2, tagName: 'link', attributes: { rel: 'preload', as: 'image', imagesrcset: `https://cdn.joshuatech.dev/a.png?sig=${sig} 1x`, imagesizes: '100vw' }, childNodes: [] }],
          },
          initialOffset: { left: 0, top: 0 },
        },
      },
    ];
    const out = scrubEnvelope(replayEnvelope({ type: 'replay_event' }, recordingPayload(frames)));
    check(out !== null && !JSON.stringify(out).includes(sig), 'sn-4g (d) imagesrcset 질의 0');
    const link = (((readPayload(recordingItem(out)[1])[1][0].data as Record<string, unknown>).node as Record<string, unknown>).childNodes as Array<{ attributes: Record<string, unknown> }>)[0];
    check(link.attributes.imagesrcset === 'https://cdn.joshuatech.dev/a.png' && link.attributes.imagesizes === '100vw', 'sn-4g (d) imagesrcset = 질의 앞까지 · imagesizes 그대로');
  });

  it('sn-4h 글 길이 상한(리뷰 r3 (e)) — 상한 ≥ 설치본 SDK의 글 자르기(Replay 콘솔 인자 · 브레드크럼 message — SDK가 자른 글을 상한이 다시 자르지 않는다. 안전 근거가 아니다: SDK가 자르는 콘솔 인자는 beforeBreadcrumb가 미리 지운 값이다 — sn-4t) · 넘는 글은 상한까지만 정규식에 넣고 꼬리는 버린 뒤 고정 표지 · 꼬리의 SENTINEL 0 · 경계(상한 그대로 = 그대로) · 경계를 걸친 code= 값(이름이 값 앞에 오는 꼴)의 머리도 거른다(값 뒤 @로 알아보는 userinfo는 sn-4r · 비밀 꼴 전부는 sn-4s) · 서로게이트 쌍을 가르지 않는다', () => {
    // 상한의 근거를 설치본에서 다시 읽는다 — @sentry/replay CONSOLE_ARG_MAX_SIZE(콘솔 인자 slice + '…') · @sentry/core scope.js 브레드크럼 message truncate(+ '...')
    const nextjsManifest = realpathSync(createRequire(import.meta.url).resolve('@sentry/nextjs/package.json'));
    const reactManifest = realpathSync(createRequire(nextjsManifest).resolve('@sentry/react/package.json'));
    const browserManifest = realpathSync(createRequire(reactManifest).resolve('@sentry/browser/package.json'));
    const replayManifest = realpathSync(createRequire(browserManifest).resolve('@sentry/replay/package.json'));
    const coreManifest = realpathSync(createRequire(browserManifest).resolve('@sentry/core/package.json'));
    const replaySource = readFileSync(join(replayManifest, '..', 'build', 'npm', 'esm', 'index.js'), 'utf8');
    const scopeSource = readFileSync(join(coreManifest, '..', 'build', 'esm', 'scope.js'), 'utf8');
    const consoleArgMax = Number(/const CONSOLE_ARG_MAX_SIZE = ([\d.e]+);/.exec(replaySource)?.[1]);
    const messageMax = Number(/truncate\(breadcrumb\.message, (\d+)\)/.exec(scopeSource)?.[1]);
    check(consoleArgMax === 5000 && messageMax === 2048, 'sn-4h 설치본 SDK 자르기 = Replay 콘솔 인자 5000 · 브레드크럼 message 2048(판 올림으로 바뀌면 빨강 — 상한을 다시 본다)');
    // 리뷰 r4 S5: 상한 값은 컨트롤러 결정 5120 정확(8192 · 100000 같은 변이는 여기와 아래 구조 입력 둘에서 빨강)
    check(TEXT_SCRUB_CAP === 5120, 'sn-4h 상한 = 5120 정확');
    // 구조 입력(시간 단언 0): 상한 + 1 글자 뒤의 SENTINEL · 상한 길이 질의 뒤 공백 다음의 SENTINEL — 꼬리는 정규식에 넣지 않고 버린다
    //   (둘째 = 「온 글을 먼저 스크럽하고 출력만 자르는」 변이를 잡는다 — 그 변이에서는 질의가 공백 앞에서 끝나 SENTINEL이 앞으로 당겨진다)
    const afterCap = `snt${hex(8)}`;
    check(!scrubText(`${'b'.repeat(5121)}${afterCap}`).includes(afterCap), 'sn-4h 구조 입력 — 5121자 뒤 SENTINEL 0');
    const afterQuery = `snt${hex(8)}`;
    const queryOut = scrubText(`/p?${'q'.repeat(5120)} ${afterQuery}`);
    check(!queryOut.includes(afterQuery) && queryOut === `/p${TRUNCATION_MARKER}`, 'sn-4h 구조 입력 — 상한을 넘는 질의 뒤 SENTINEL 0(출력 = 경로 + 표지)');
    check(Number.isInteger(TEXT_SCRUB_CAP) && TEXT_SCRUB_CAP >= consoleArgMax + 1 && TEXT_SCRUB_CAP >= messageMax + 3, 'sn-4h 상한 ≥ SDK가 남기는 가장 긴 글(5000 + … · 2048 + ...)');
    check(typeof TRUNCATION_MARKER === 'string' && TRUNCATION_MARKER.length > 0 && scrubText(TRUNCATION_MARKER) === TRUNCATION_MARKER, 'sn-4h 표지 = 고정 글(스크럽에 걸리지 않는다)');
    // 적대적 긴 글(구분자 없는 반복 — 정규식 넷의 2차 꼴) + 꼬리 SENTINEL: 출력 길이 ≤ 상한 + 표지 · 표지로 끝남 · SENTINEL 0
    for (const unit of ['a-', '(/', 'jt_', 'cf-access-', 'abc ']) {
      const tail = `snt${hex(8)}`;
      const text = `${unit.repeat(Math.ceil(200_000 / unit.length))}${tail}`;
      const out = scrubText(text);
      check(out.length <= TEXT_SCRUB_CAP + TRUNCATION_MARKER.length, `sn-4h 상한 — 「${unit}」 반복 출력 길이 ≤ 상한 + 표지`);
      check(out.endsWith(TRUNCATION_MARKER) && !out.includes(tail), `sn-4h 상한 — 「${unit}」 반복 꼬리 SENTINEL 0 · 표지로 끝난다`);
    }
    // 경계: 상한 그대로는 그대로 · 하나 넘으면 표지
    const exact = 'b'.repeat(TEXT_SCRUB_CAP);
    check(scrubText(exact) === exact, 'sn-4h 경계 — 상한 길이 글은 그대로(표지 0)');
    check(scrubText(`${exact}c`) === `${exact}${TRUNCATION_MARKER}`, 'sn-4h 경계 — 상한 + 1 = 상한까지 + 표지');
    // 경계를 걸친 code= 값(이름이 값 앞): 머리에 남은 값 조각도 거른다(꼬리는 버린다) — 값 뒤 @로 알아보는 userinfo는 sn-4r
    const secret = `snc${hex(10)}`;
    const straddle = `${'x'.repeat(TEXT_SCRUB_CAP - 10)} code=${secret}`;
    const straddleOut = scrubText(straddle);
    check(straddle.indexOf(secret) < TEXT_SCRUB_CAP && !straddleOut.includes(secret.slice(0, 4)), 'sn-4h 경계를 걸친 code= 값 — 머리 조각 0');
    // 서로게이트 쌍: 상한 자리가 쌍의 앞쪽이면 그 앞에서 자른다
    const pair = String.fromCharCode(0xd83d, 0xde00);
    const surrogateOut = scrubText(`${'a'.repeat(TEXT_SCRUB_CAP - 1)}${pair}tail`);
    const lastCode = surrogateOut.charCodeAt(surrogateOut.length - TRUNCATION_MARKER.length - 1);
    check(surrogateOut.endsWith(TRUNCATION_MARKER) && !(lastCode >= 0xd800 && lastCode <= 0xdbff), 'sn-4h 서로게이트 쌍을 가르지 않는다(외톨이 앞쪽 0)');
    // 갈고리 경로도 같은 상한: 브레드크럼 message · 콘솔 인자 · span 이름
    const long = `${'(/'.repeat(100_000)}snq${hex(6)}`;
    const crumb = scrubBreadcrumb({ category: 'console', message: long, data: { arguments: [long] } }) as { message: string; data: { arguments: string[] } };
    check(crumb.message.length <= TEXT_SCRUB_CAP + TRUNCATION_MARKER.length && crumb.data.arguments[0].length <= TEXT_SCRUB_CAP + TRUNCATION_MARKER.length, 'sn-4h 브레드크럼 message · 콘솔 인자 = 상한');
    const longSpan = scrubSpan({ name: long, attributes: { 'url.full': `https://joshuatech.dev/${'a-'.repeat(100_000)}` } }) as { name: string; attributes: Record<string, string> };
    check(longSpan.name.length <= TEXT_SCRUB_CAP + TRUNCATION_MARKER.length && longSpan.attributes['url.full'].length <= TEXT_SCRUB_CAP + TRUNCATION_MARKER.length, 'sn-4h span 이름 · URL 속성 = 상한');
  });

  it("sn-4i 리뷰 r3 후속 — 경로 · 조각에 '가 든 URL(글 규칙) · 성능 span(op navigation.* · resource.*)의 description · data.previous와 스택 프레임 filename · abs_path(키 규칙)의 질의 · 조각 0 / 양성 짝: URL이 아닌 op의 description · 그 밖 자리의 previous는 그대로", () => {
    const v = (): string => `snv${hex(6)}`;
    // (1) 글 규칙: WHATWG URL 직렬화는 http(s) 경로 · 조각의 '를 그대로 둔다(질의에서만 %27). 글 꼴 정규식이 '에서 URL을 끝내면 질의 · 조각이 남는다
    //     (리뷰 실측: Replay 성능 span description · data.previous · 인라인 스크립트 프레임 filename). 대가 = 질의 뒤에 붙은 닫는 따옴표 · 괄호도 꼬리와 함께 지워진다.
    const [t1, t2, t3, t4, t5, t6] = [v(), v(), v(), v(), v(), v()];
    check(scrubText(`http://h.example/ko/it's-notes?email=${t1}#frag=${t2}`) === "http://h.example/ko/it's-notes", "sn-4i (1) 절대 URL 경로의 ' — 질의 · 조각 0 · 경로 그대로");
    check(scrubText(`see /ko/it's-notes?email=${t3} now`) === "see /ko/it's-notes now", "sn-4i (1) 경로 글의 ' — 질의 0 · 앞뒤 글 그대로");
    check(scrubText(`https://h.example/ko/notes?q=1#sec'${t4}`) === 'https://h.example/ko/notes', "sn-4i (1) 절대 URL 조각의 ' — 조각 꼬리 0");
    check(scrubText(`(/ko/notes/x#it's${t5})`) === '(/ko/notes/x', "sn-4i (1) 경로 글 조각의 ' — 조각 꼬리 0");
    check(scrubText(`fetch('https://x.example/a?b=${t6}') failed`) === "fetch('https://x.example/a failed", 'sn-4i (1) 대가 — 질의 뒤 닫는 따옴표 · 괄호는 꼬리와 함께 지워진다(다른 글은 그대로)');
    // (2) 키 규칙(꼴과 무관 — 상대 · 질의만 값): 녹화 Custom 프레임 performanceSpan(@sentry/replay 11.23.0 createPerformanceSpans — description = 항목 이름 ·
    //     navigation.push의 data.previous = 이전 URL · build/npm/esm/index.js:4934–4964 · :3901–3939)과 스택 프레임 filename · abs_path
    const spanFrame = (op: string, description: string, data: unknown): Record<string, unknown> => ({
      type: 5,
      timestamp: 1,
      data: { tag: 'performanceSpan', payload: { op, description, startTimestamp: 1, endTimestamp: 2, data } },
    });
    const payloadOf = (frame: unknown): Record<string, unknown> => ((frame as Record<string, Record<string, unknown>>).data.payload as Record<string, unknown>);
    const [k1, k2, k3, k4, k5, k6, k7] = [v(), v(), v(), v(), v(), v(), v()];
    const push = spanFrame('navigation.push', `ko/notes/2?invite=${k1}#pf=${k2}`, { previous: `?email=${k3}` });
    const navigate = spanFrame('navigation.navigate', `?invite=${k4}`, { size: 1, duration: 3 });
    const resource = spanFrame('resource.img', `img/a.png?sig=${k5}`, { size: 1, statusCode: 200 });
    const pushOut = payloadOf(scrubRecordingEvent(push));
    check(pushOut.description === 'ko/notes/2', 'sn-4i (2) navigation.push description(슬래시 없는 상대) = 질의 · 조각 0');
    check(isDeepStrictEqual(pushOut.data, { previous: '' }), 'sn-4i (2) navigation.push data.previous(질의만) = 빈 값');
    const navigateOut = payloadOf(scrubRecordingEvent(navigate));
    check(navigateOut.description === '' && isDeepStrictEqual(navigateOut.data, { size: 1, duration: 3 }), 'sn-4i (2) navigation.navigate description(질의만) = 빈 값 · data 그대로');
    const resourceOut = payloadOf(scrubRecordingEvent(resource));
    check(resourceOut.description === 'img/a.png' && resourceOut.op === 'resource.img', 'sn-4i (2) resource.img description = 질의 0 · op 그대로');
    // 리뷰 r4 S5: op는 대소문자 무시(URL_SPAN_OP의 i — 변이 감도)
    const [k8, k9] = [v(), v()];
    const mixedOut = payloadOf(scrubRecordingEvent(spanFrame('Navigation.Push', `ko/x?e=${k8}`, { previous: `?r=${k9}` })));
    check(mixedOut.description === 'ko/x' && isDeepStrictEqual(mixedOut.data, { previous: '' }) && mixedOut.op === 'Navigation.Push', 'sn-4i (2) op Navigation.Push(대소문자 섞임) — description · data.previous 질의 0');
    // 전송 감싸개(콜백을 거치지 않은 Custom 프레임)도 같은 규칙
    const transported = scrubEnvelope(replayEnvelope({ type: 'replay_event' }, recordingPayload([push, navigate, resource])));
    check(transported !== null, 'sn-4i (2) 전송 감싸개 결과 = envelope');
    const transportedFrames = readPayload(recordingItem(transported)[1])[1];
    check(payloadOf(transportedFrames[0]).description === 'ko/notes/2' && isDeepStrictEqual(payloadOf(transportedFrames[0]).data, { previous: '' }), 'sn-4i (2) 전송 감싸개 — navigation.push description · data.previous');
    check(payloadOf(transportedFrames[1]).description === '' && payloadOf(transportedFrames[2]).description === 'img/a.png', 'sn-4i (2) 전송 감싸개 — navigation.navigate · resource.img description');
    const stackEvent = scrubEvent({
      exception: { values: [{ type: 'Error', value: 'boom', stacktrace: { frames: [{ filename: `ko/notes?email=${k6}`, abs_path: `?invite=${k7}`, function: 'onclick', lineno: 1, colno: 2 }] } }] },
    }) as { exception: { values: Array<{ stacktrace: { frames: Array<Record<string, unknown>> } }> } };
    const frame = stackEvent.exception.values[0].stacktrace.frames[0];
    check(isDeepStrictEqual(frame, { filename: 'ko/notes', abs_path: '', function: 'onclick', lineno: 1, colno: 2 }), 'sn-4i (2) 스택 프레임 filename · abs_path = 질의 0 · 나머지 그대로');
    check(![t1, t2, t3, t4, t5, t6, k1, k2, k3, k4, k5, k6, k7].some((token) => JSON.stringify([pushOut, navigateOut, resourceOut, transported, frame]).includes(token)), 'sn-4i SENTINEL 0(키 규칙 결과)');
    // (3) SDK 꼴 재현(리뷰 실측 — 절대 URL · 경로 · 조각의 ') — 콜백 · 전송 감싸개 · 오류 이벤트 모두 SENTINEL 0
    const s = sentinels();
    const origin = 'http://127.0.0.1:3000';
    const measured = [
      spanFrame('navigation.navigate', `${origin}/ko/it's-notes?email=${s.cfJwt}&code=${s.code}#frag=${s.state}`, { size: 1 }),
      spanFrame('navigation.push', `${origin}/ko/it's-notes/2?invite=${s.pkce}#pf=${s.cfAuth}`, { previous: `${origin}/ko/notes/x#it's${s.session}` }),
      spanFrame('resource.img', `${origin}/img/it's.png?sig=${s.cfId}`, { size: 1 }),
    ];
    check(leaked(measured, s).length >= 7, 'sn-4i (3) 공허 방지: 재현 프레임에 SENTINEL이 있다');
    check(leaked(measured.map((item) => scrubRecordingEvent(item)), s).length === 0, 'sn-4i (3) 콜백 뒤 SENTINEL 0');
    check(leaked(scrubEnvelope(replayEnvelope({ type: 'replay_event' }, recordingPayload(measured))), s).length === 0, 'sn-4i (3) 전송 감싸개 뒤 SENTINEL 0');
    const inline = scrubEvent({ exception: { values: [{ type: 'Error', value: 'boom', stacktrace: { frames: [{ filename: `app:///ko/it's-notes?email=${s.csrf}`, function: '?' }] } }] } });
    check(leaked(inline, s).length === 0, 'sn-4i (3) 인라인 스크립트 프레임 filename(문서 URL) SENTINEL 0');
    // 양성 짝: URL이 아닌 op(paint · web-vital · memory · 점 없는 navigation)의 description과 그 밖 자리의 previous는 글 규칙만 받는다(? · #를 자르지 않는다)
    for (const op of ['paint', 'web-vital', 'memory', 'navigation']) {
      const quiet = spanFrame(op, 'a?b#c', { previous: 'p?q#r', value: 1 });
      check(isDeepStrictEqual(scrubRecordingEvent(quiet), quiet), `sn-4i 양성 짝 — op ${op}의 description · data.previous 그대로`);
    }
    const consolePrevious = { category: 'console', message: 'x', data: { arguments: [{ previous: 'why? because#1', description: 'a?b' }] } };
    check(isDeepStrictEqual(scrubBreadcrumb(consolePrevious), consolePrevious), 'sn-4i 양성 짝 — 성능 span 밖의 previous · description은 그대로');
  });

  it("sn-4j 규칙 맞물림(리뷰 r4 S1) — 모든 규칙이 같은 원문에서 표시한 자리의 합을 한 번에 지운다: URL 꼬리가 자격 이름을 삼켜도 값은 [Filtered] · 자격 값이 뒤 URL의 머리를 먹어도 질의 0 / 양성 짝: 자격 꼴이 아닌 cookie · authorization · bearer · basic 글은 그대로 / 한계: 글자 · 숫자 뒤에 붙은 이름", () => {
    const v = (): string => `snv${hex(6)}`;
    const failed: string[] = [];
    /** 값 t가 출력에 0이고 [Filtered]가 있다(값이 URL 꼬리 밖 — 지워진 게 아니라 거른 표지로 바뀐다) */
    const filtered = (label: string, make: (t: string) => string): void => {
      const t = v();
      const input = make(t);
      check(input.includes(t), `sn-4j 공허 방지 — ${label}`);
      const out = scrubText(input);
      if (out.includes(t) || !out.includes('[Filtered]')) failed.push(label);
    };
    // (1) '로 닫힌 질의 URL · 조각 URL 바로 뒤의 머리 줄 이름 · Bearer · Basic(쉼표를 둔 꼴 포함)
    const quotedUrls = ["'/api/x?y=1'", "'/ko#sec'", "'https://h.example/cb?x=1'", "'https://h.example/ko#sec'"];
    const followers: Array<[string, (t: string) => string]> = [
      ['머리 줄 x-csrf-token:', (t) => `x-csrf-token: ${t}`],
      ['Bearer', (t) => `Bearer ${t}`],
      ['Basic', (t) => `Basic ${t}`],
    ];
    for (const quoted of quotedUrls) {
      for (const [name, follow] of followers) {
        filtered(`'로 닫힌 URL ${quoted} 바로 뒤 ${name}`, (t) => `url=${quoted}${follow(t)}`);
        filtered(`'로 닫힌 URL ${quoted} , 뒤 ${name}`, (t) => `url=${quoted},${follow(t)}`);
      }
    }
    // (2) 따옴표 없는 URL 뒤에 붙은 이름(r3 전부터의 틈)
    filtered('따옴표 없는 경로 URL , 뒤 x-csrf-token', (t) => `url=/a?y=1,x-csrf-token: ${t}`);
    filtered('따옴표 없는 절대 URL ; 뒤 authorization', (t) => `https://h.example/a?y=1;authorization: ${t}`);
    // (3) 같은 이름이 이 글자들 바로 뒤에 붙은 꼴: ' , ; ) } ] # = - | : `
    for (const glue of ["'", ',', ';', ')', '}', ']', '#', '=', '-', '|', ':', '`']) {
      filtered(`URL 꼬리 안 ${glue} 뒤 x-csrf-token:`, (t) => `/api/x?y=1${glue}x-csrf-token: ${t}`);
      filtered(`URL 꼬리 안 ${glue} 뒤 cookie:`, (t) => `/api/x?y=1${glue}cookie: sid=${t}`);
      filtered(`URL 꼬리 안 ${glue} 뒤 Bearer`, (t) => `https://h.example/a#s${glue}Bearer ${t}`);
    }
    // (4) 거울 꼴: 자격 값이 뒤따르는 '-경로 URL의 머리를 먹는다 — 질의도 값도 0
    const mirrors: Array<[string, (t: string, q: string) => string, string]> = [
      ['Bearer 값 ( 뒤 경로', (t, q) => `Bearer ${t}(/it's/p?q=${q}`, "Bearer [Filtered]'s/p"],
      ['Basic 값 = 뒤 경로', (t, q) => `Basic ${t}=/it's/p?q=${q}`, "Basic [Filtered]'s/p"],
      ['쿠키 값 ( 뒤 경로 조각', (t, q) => `__Host-jt_session=${t}(/it's/p#${q}`, "__Host-jt_session=[Filtered]'s/p"],
      ['code= 값 , 뒤 경로', (t, q) => `code=${t},/it's/p?q=${q}`, "code=[Filtered]'s/p"],
      ['state= 값 { 뒤 경로', (t, q) => `x state=${t}{/it's/p?q=${q}`, "x state=[Filtered]'s/p"],
    ];
    for (const [label, make, expected] of mirrors) {
      const [t, q] = [v(), v()];
      const out = scrubText(make(t, q));
      if (out !== expected) failed.push(`거울 ${label}`);
    }
    check(failed.length === 0, `sn-4j 남은 값 · 표지 없음 ${failed.length}건 — ${failed.join(' · ')}`);
    // (5) 따옴표 친 URL 뒤 따옴표 친 키 객체 글(값 앞 공백 — S2와 함께)
    const objectToken = v();
    check(scrubText(`'/api/x?y=1',{'x-csrf-token': '${objectToken}'}`) === "'/api/x [Filtered]", "sn-4j (5) '/api/x?y=1',{'x-csrf-token': '…'} = 경로 + 공백 + [Filtered]");
    // 정확한 출력 면(합집합 한 번 — 이름이 꼬리와 함께 지워져도 값 자리는 [Filtered])
    const t = v();
    const exact: Array<[string, string, string]> = [
      ['컨트롤러 탐침 ①', `url='/api/auth/refresh?y=1',x-csrf-token: ${t}`, "url='/api/auth/refresh [Filtered]"],
      ['fetch init 안 authorization(줄 끝까지 — 꼬리와 이어진 한 덩어리)', `fetch('/api/x?y=1',{headers:{authorization:'Bearer ${t}'}})`, "fetch('/api/x[Filtered]"],
      [') 뒤 Basic', `open('/api/x?y=1')Basic ${t}`, "open('/api/x [Filtered]"],
      ['- 뒤 cookie', `/a?y=1-cookie: ${t}`, '/a [Filtered]'],
      ['" 로 닫힌 URL(이미 막힌 꼴 — 이름이 남는다)', `url="/api/auth/refresh?y=1",x-csrf-token: ${t}`, 'url="/api/auth/refresh",x-csrf-token: [Filtered]'],
      ['꼬리 안에 통째로 든 값은 그냥 사라진다', `https://h.example/cb?code=${t}`, 'https://h.example/cb'],
    ];
    for (const [label, input, expected] of exact) check(scrubText(input) === expected, `sn-4j 정확 출력 — ${label}`);
    // 한 규칙 안의 겹침(sn-4l이 찾은 틈 — r3 전부터): 거르는 값 안에서 시작하는 다음 자격 꼴도 원문에서 따로 본다(일치를 값 처음부터 다시 찾는다)
    check(scrubText(`Bearer ${t}}.Basic ${t}x`) === 'Bearer [Filtered] [Filtered]', 'sn-4j 겹침 — Bearer 값이 삼킨 Basic 이름 뒤 값도 [Filtered]');
    check(scrubText(`x-csrf-token: a cookie:\n${t}`) === 'x-csrf-token: [Filtered]\n[Filtered]', 'sn-4j 겹침 — 머리 줄 값 끝의 이름: 뒤 다음 줄 값도 [Filtered]');
    // 값 자리에 다른 자격 이름(리뷰 r4 재수정 L3 — 앞 값이 뒤 이름을 삼키고 뒤 값은 앞 값의 reach 밖): 뒤 값도 원문에서 따로 본다
    const chained: Array<[string, string, string]> = [
      ['머리 줄 값 Basic 다음 줄의 머리 이름', `authorization: Basic\nx-csrf-token: ${t}`, 'authorization: [Filtered]\n[Filtered] [Filtered]'],
      ['Basic 값이 삼킨 머리 이름', `Basic x-csrf-token: ${t}`, 'Basic [Filtered] [Filtered]'],
      ['code= 값이 삼킨 Bearer', `?code=Bearer ${t}`, '?code=[Filtered] [Filtered]'],
      ['쿠키 값이 삼킨 cookie:', `jt_pkce=cookie: ${t}`, 'jt_pkce=[Filtered] [Filtered]'],
    ];
    for (const [label, input, expected] of chained) check(scrubText(input) === expected, `sn-4j 이어진 자격 — ${label}`);
    // 빈 값은 지금 출력 그대로(r3 면)
    check(scrubText('/a;code=#x') === '/a;code=[Filtered]', 'sn-4j 빈 값 — 경로 안 ;code= 뒤 조각');
    check(scrubText('code=') === 'code=[Filtered]' && scrubText('authorization:') === 'authorization:[Filtered]', 'sn-4j 빈 값 — code= · authorization:');
    check(scrubText('https://h.example/cb?code=') === 'https://h.example/cb', 'sn-4j 빈 값 — URL 꼬리 안의 빈 code=는 꼬리와 함께 사라진다');
    // 양성 짝: 자격 꼴(이름 + : · = / Bearer · Basic + 공백 + 값)이 아닌 평문은 바이트 그대로
    for (const quiet of [
      'the cookie banner is gone',
      '"cookie" was not found',
      'cookies: none',
      'no authorization; try later',
      'authorization failed for this request',
      'Is the scheme basic? No, bearer.',
      'basic-auth and bearer-token are names',
      'see /docs/cookie-policy for authorization rules',
    ]) {
      check(scrubText(quiet) === quiet, `sn-4j 양성 짝 — 「${quiet}」 그대로`);
    }
    // 한계(머리 주석): 글자 · 숫자 · _ 바로 뒤에 붙은 이름은 자격 이름이 아니다(\b) — URL 꼬리가 이름을 지우면 값이 이름 없이 남는다
    check(scrubText('/a?y=1xcookie: v') === '/a v', 'sn-4j 한계 고정 — 글자 뒤에 붙은 cookie: 는 알아보지 않는다');
  });

  it("sn-4k JSON · 객체 글의 자격 머리 이름(리뷰 r4 S2) — 이름과 구분자 사이 따옴표 하나(\" 또는 ')를 받는다 · 그 줄 끝까지 [Filtered] / 양성 짝: 따옴표 친 낱말 · 평문 / 한계 고정: 탭 구분 · 배열 쌍", () => {
    const cases: Array<[string, (v: string) => string, string]> = [
      ['JSON x-csrf-token', (v) => `{"x-csrf-token":"${v}"}`, '{"x-csrf-token":[Filtered]'],
      ['객체 글 x-csrf-token', (v) => `{ 'x-csrf-token': '${v}' }`, "{ 'x-csrf-token': [Filtered]"],
      ['JSON cf-access-client-secret', (v) => `{"cf-access-client-secret":"${v}"}`, '{"cf-access-client-secret":[Filtered]'],
      ['JSON cookie', (v) => `{"cookie":"sid=${v}"}`, '{"cookie":[Filtered]'],
      ['JSON authorization(Token)', (v) => `{"authorization":"Token ${v}"}`, '{"authorization":[Filtered]'],
      ['JSON.stringify(headers) 머리 여럿', (v) => `{"accept":"*/*","X-CSRF-Token":"${v}","x-request-id":"r1"}`, '{"accept":"*/*","X-CSRF-Token":[Filtered]'],
      ['들여쓴 JSON(값 앞 공백 · 다음 줄 그대로)', (v) => `{\n  "authorization": "Bearer ${v}"\n}`, '{\n  "authorization": [Filtered]\n}'],
    ];
    for (const [label, make, expected] of cases) {
      const value = `snv${hex(6)}`;
      check(make(value).includes(value), `sn-4k 공허 방지 — ${label}`);
      check(scrubText(make(value)) === expected, `sn-4k ${label} — 값 0 · 정확 출력`);
    }
    for (const quiet of ['the cookie banner is gone', '"cookie" was not found', "'authorization' is required", '{"cookies":[]}']) {
      check(scrubText(quiet) === quiet, `sn-4k 양성 짝 — 「${quiet}」 그대로`);
    }
    // 한계(머리 주석): 이름과 값을 탭으로 가른 꼴 · 배열 쌍은 알아보지 않는다
    check(scrubText('x-csrf-token\tv') === 'x-csrf-token\tv', 'sn-4k 한계 고정 — 탭 구분');
    check(scrubText('["x-csrf-token","v"]') === '["x-csrf-token","v"]', 'sn-4k 한계 고정 — 배열 쌍');
    // 한계(리뷰 r4 재수정 L5 · L1 목록 — 구분자 무리를 넓힐지는 컨트롤러 결정): 이름을 감싼 따옴표가 역슬래시 따옴표(두 번 JSON.stringify) · 백틱 ·
    //   HTML 개체이거나 이름 뒤 따옴표가 둘인 꼴은 알아보지 않는다
    const limits: Array<[string, string]> = [
      ['역슬래시 따옴표 키', '{\\"x-csrf-token\\":\\"v\\"}'],
      ['백틱 키', "{`x-csrf-token`: 'v'}"],
      ['HTML 개체 따옴표 키', '&quot;authorization&quot;:&quot;v&quot;'],
      ['이름 뒤 따옴표 둘', 'x-csrf-token"\': "v"'],
    ];
    for (const [label, input] of limits) check(scrubText(input) === input, `sn-4k 한계 고정 — ${label}`);
  });

  it('sn-4l 생성 글 성질(리뷰 r4 S3) — 시드 셋 · 글 4500개: A 비밀 SENTINEL 0 · B 규칙이 가지지 않는 자리의 남는 SENTINEL 그대로 · C 두 번 = 한 번 / 생성 범위: 비밀 종류마다 · 이음(구두점 32 · 공백 · 빈 글 · 줄바꿈)마다 순서 둘 > 0 · 시드마다 R1 앞 글자 33개(글 처음 · 공백 · 줄바꿈 · 구두점 30) 각각 바로 뒤의 맨 code= · state= > 0(리뷰 r5 F2)', () => {
    check(ASCII_PUNCTUATION.length === 32 && [...ASCII_PUNCTUATION].every((ch) => /^[!-/:-@[-`{-~]$/.test(ch)) && new Set(ASCII_PUNCTUATION).size === 32, 'sn-4l 이음 = ASCII 구두점 32자 전부');
    const tally = newTally();
    const failures: Record<'A' | 'B' | 'C', GeneratedText[]> = { A: [], B: [], C: [] };
    const leftClasses = new Set<string>();
    for (const seed of PROPERTY_SEEDS) {
      for (const item of generateTexts(seed, TEXTS_PER_SEED, tally)) {
        const out = scrubText(item.text);
        const left = item.secrets.filter((secret) => out.includes(secret.value));
        if (left.length > 0) {
          failures.A.push(item);
          for (const secret of left) leftClasses.add(secret.cls);
        }
        const owned = ownedChars(item);
        let lost = false;
        for (const keep of item.keeps) {
          if (owned.slice(keep.at, keep.at + keep.value.length).some(Boolean)) tally.keepsOwned += 1;
          else {
            tally.keepsFree += 1;
            if (!out.includes(keep.value)) lost = true;
          }
        }
        if (lost) failures.B.push(item);
        if (scrubText(out) !== out) failures.C.push(item);
      }
    }
    const shortest = (list: GeneratedText[]): string => (list.length === 0 ? '-' : describeGenerated([...list].sort((a, b) => a.text.length - b.text.length)[0]));
    check(tally.texts === PROPERTY_SEEDS.length * TEXTS_PER_SEED, 'sn-4l 글 수 = 시드 수 × 시드마다 글 수');
    check(failures.A.length === 0, `sn-4l A 비밀 SENTINEL이 남은 글 ${failures.A.length}개(종류: ${[...leftClasses].join(' · ')}) — 가장 짧은 꼴: ${shortest(failures.A)}`);
    check(failures.B.length === 0, `sn-4l B 규칙 밖 남는 SENTINEL을 잃은 글 ${failures.B.length}개 — 가장 짧은 꼴: ${shortest(failures.B)}`);
    check(failures.C.length === 0, `sn-4l C 두 번 ≠ 한 번인 글 ${failures.C.length}개 — 가장 짧은 꼴: ${shortest(failures.C)}`);
    // 공허 방지: 비밀 종류마다 · 이음마다 순서 둘 · 남는 SENTINEL의 두 갈래(규칙 밖 · 규칙 안)
    const missingClasses = SECRET_CLASSES.filter((cls) => (tally.secrets.get(cls) ?? 0) === 0);
    check(missingClasses.length === 0, `sn-4l 생성 범위 — 비밀 종류 0개: ${missingClasses.join(' · ')}`);
    const missingOrders = GLUES.filter((glue) => {
      const order = tally.orders.get(glue);
      return order === undefined || order[0] === 0 || order[1] === 0;
    });
    check(missingOrders.length === 0, `sn-4l 생성 범위 — 순서 둘이 다 없는 이음: ${missingOrders.map((glue) => JSON.stringify(glue)).join(' ')}`);
    check(tally.keepsFree > 0 && tally.keepsOwned > 0, 'sn-4l 생성 범위 — 남는 SENTINEL이 규칙 밖 · 규칙 안 둘 다 있다');
    // R1 앞 글자(리뷰 r5 F2): 시드마다 글 처음 · 공백 · 줄바꿈 · 구두점 30자 각각 바로 뒤에 맨 code= · state= 조각이 있다(앞 글자 하나를 뺀 R1 변이가 A에서 빨강)
    check(R1_LEADS.length === 33 && new Set(R1_LEADS).size === 33, 'sn-4l R1 앞 글자 = 글 처음 · 공백 · 줄바꿈 · 구두점 30');
    const r1Missing = PROPERTY_SEEDS.flatMap((seed) => R1_LEADS.filter((lead) => (tally.bareLeads.get(seed)?.get(lead) ?? 0) === 0).map((lead) => `${seed}:${JSON.stringify(lead)}`));
    check(r1Missing.length === 0, `sn-4l 생성 범위 — 맨 code= · state= 바로 앞에 한 번도 오지 않은 R1 앞 글자(시드:글자) ${r1Missing.length}개: ${r1Missing.join(' ')}`);
  });

  it('sn-4m 상한(리뷰 r4 S4) — 치환으로 늘어난 몸도 상한에서 다시 자른다(출력 ≤ 상한 + 표지) · 두 번 돌려도 같다 · 표지로 끝나고 몸이 상한 이하인 글 = 이미 자른 글(몸만 스크럽 · 표지 한 번) · 버린 꼬리의 SENTINEL 0', () => {
    const bound = TEXT_SCRUB_CAP + TRUNCATION_MARKER.length;
    const tail = `snt${hex(8)}`;
    // 머리가 치환으로 늘어나는 꼴: 상한을 넘는 입력 · 상한 밑이지만 치환 뒤 상한을 넘는 입력
    const growing = `${'&code='.repeat(4000)}${tail}`;
    const growingOut = scrubText(growing);
    check(growingOut.length <= bound && growingOut.endsWith(TRUNCATION_MARKER) && !growingOut.includes(tail), 'sn-4m 늘어나는 머리(상한 초과 입력) — 출력 ≤ 상한 + 표지 · 표지로 끝남 · 꼬리 SENTINEL 0');
    const under = '&code='.repeat(850);
    check(under.length <= TEXT_SCRUB_CAP, 'sn-4m 공허 방지 — 상한 밑 입력');
    const underOut = scrubText(under);
    check(underOut.length <= bound && underOut.endsWith(TRUNCATION_MARKER), 'sn-4m 늘어나는 머리(상한 밑 입력) — 출력 ≤ 상한 + 표지 · 표지로 끝남');
    // 두 번 돌림(콘솔 브레드크럼 data.arguments = beforeBreadcrumb 뒤 beforeSend · Custom 프레임 = 콜백 뒤 전송 감싸개)
    const secret = `snq${hex(8)}`;
    const pair = String.fromCharCode(0xd83d, 0xde00);
    const twice: Array<[string, string]> = [
      ['&code= 반복(상한 초과)', growing],
      ['&code= 반복(상한 밑)', under],
      ['x 5000 + 질의 URL + y 300', `${'x'.repeat(5000)}https://h.example/${'p'.repeat(100)}?q=${secret}${'y'.repeat(300)}`],
      ['state=1 반복', 'state=1 '.repeat(700)],
      ['Bearer 반복', 'Bearer t '.repeat(700)],
      ['빈 code= 반복', 'code= '.repeat(1000)],
      ['줄어드는 머리(질의 경로 반복)', '/p?q=1 '.repeat(900)],
      ['서로게이트 쌍 경계', `${'a'.repeat(TEXT_SCRUB_CAP - 1)}${pair}tail`],
      ['상한 직전 code= 값', `${'x'.repeat(TEXT_SCRUB_CAP - 10)} code=${secret}`],
    ];
    for (const [label, input] of twice) {
      const once = scrubText(input);
      check(scrubText(once) === once, `sn-4m 두 번 = 한 번 — ${label}`);
      check(once.length <= bound && !once.includes(secret), `sn-4m 출력 ≤ 상한 + 표지 · SENTINEL 0 — ${label}`);
    }
    // 지운 꼬리 양옆이 맞닿아 새로 생긴 꼴(경로 끝 낱말 = Bearer · 자격 이름 — 원문에는 없는 꼴): 바뀌지 않을 때까지 다시 넣어 한 번에 거른다(r3까지의
    //   차례 적용도 거르던 꼴) · 두 번 = 한 번
    const joinValue = `snv${hex(6)}`;
    const joined: Array<[string, string, string]> = [
      ['경로 끝 Bearer', `/x/Bearer?q=1 ${joinValue}`, '/x/Bearer [Filtered]'],
      ['경로 끝 authorization', `/x/authorization?q=1 : ${joinValue}`, '/x/authorization : [Filtered]'],
    ];
    for (const [label, input, expected] of joined) {
      check(scrubText(input) === expected && scrubText(expected) === expected, `sn-4m 지운 꼬리 양옆이 맞닿은 꼴 — ${label}`);
    }
    // 이미 자른 글: 몸은 스크럽 · 표지는 정확히 한 번
    check(scrubText(`abc${TRUNCATION_MARKER}`) === `abc${TRUNCATION_MARKER}`, 'sn-4m 이미 자른 글 — 그대로');
    check(scrubText(`code=${TRUNCATION_MARKER}`) === `code=[Filtered]${TRUNCATION_MARKER}`, 'sn-4m 이미 자른 글 — 몸만 스크럽 · 표지 한 번');
    const fullBody = 'b'.repeat(TEXT_SCRUB_CAP);
    check(scrubText(`${fullBody}${TRUNCATION_MARKER}`) === `${fullBody}${TRUNCATION_MARKER}`, 'sn-4m 이미 자른 글 — 몸 = 상한 길이도 표지 한 번');
    const markerCount = (text: string): number => text.split(TRUNCATION_MARKER).length - 1;
    check(markerCount(scrubText(scrubText(`${'x'.repeat(TEXT_SCRUB_CAP - 3)}${TRUNCATION_MARKER}yy`))) === 1, 'sn-4m 표지가 몸 안에 걸린 상한 초과 글 — 두 번 돌려도 표지 하나');
  });

  it('sn-4n URL userinfo(리뷰 r4 S6) — scrubUrl은 절대 URL의 :// 뒤 첫 / · ? · # 앞 마지막 @까지를 지운다 · 글 규칙도 같다(합집합 불변식) · URL 자리(브레드크럼 · 요청 · Meta href · DOM 속성) / 양성 짝: mailto · 경로 뒤 @ · IPv6 · 상대 값', () => {
    const u = `snu${hex(6)}`;
    const urls: Array<[string, string]> = [
      [`https://user:${u}@h.example/p`, 'https://h.example/p'],
      [`https://${u}@h.example/p?x=1#y`, 'https://h.example/p'],
      [`https://a@b:${u}@h.example:8443/p`, 'https://h.example:8443/p'],
      [`HTTP://u:${u}@h.example`, 'HTTP://h.example'],
      [`wss://u:${u}@h.example#f`, 'wss://h.example'],
    ];
    for (const [input, expected] of urls) check(scrubUrl(input) === expected, 'sn-4n scrubUrl — userinfo · 질의 · 조각 0');
    for (const quiet of ['mailto:someone@h.example', 'https://h.example/p@q', 'https://h.example/p', 'http://[::1]:8080/p', '/p@q', 'p@q', 'u@h.example/x']) {
      check(scrubUrl(quiet) === quiet, `sn-4n 양성 짝 — scrubUrl(${quiet}) 그대로`);
    }
    // 글 규칙
    check(scrubText(`see https://user:${u}@h.example/p now`) === 'see https://h.example/p now', 'sn-4n 글 — userinfo 0 · 나머지 그대로');
    check(scrubText(`GET https://u:${u}@h.example/p?q=1 failed`) === 'GET https://h.example/p failed', 'sn-4n 글 — userinfo · 질의 0');
    // 리뷰 r4 재수정 L4: 마지막 @까지 — @ 다섯(첫 @에서 멈추는 규칙은 고정점 반복이 패스마다 한 마디씩 벗겨 넷까지만 가린다)
    check(scrubText(`see https://a@b@c@d@e:${u}@h.example/p now`) === 'see https://h.example/p now', 'sn-4n 글 — userinfo는 마지막 @까지(@ 다섯)');
    const csrf = `snv${hex(6)}`;
    const mixed = scrubText(`'https://u:${u}@h.example/p?x=1',x-csrf-token: ${csrf}`);
    check(!mixed.includes(u) && !mixed.includes(csrf), 'sn-4n 글 — userinfo · 질의 · 붙은 자격 값 모두 0(합집합)');
    for (const quiet of ['mailto:someone@h.example', 'write to a@b.example', 'see https://h.example/p@q now', 'see http://[::1]:8080/p now']) {
      check(scrubText(quiet) === quiet, `sn-4n 양성 짝 — 글 「${quiet}」 그대로`);
    }
    // URL 자리
    const crumb = scrubBreadcrumb({ category: 'fetch', data: { url: `https://u:${u}@h.example/api`, method: 'GET' } }) as { data: Record<string, unknown> };
    check(crumb.data.url === 'https://h.example/api', 'sn-4n 브레드크럼 data.url — userinfo 0');
    const event = scrubEvent({ request: { url: `https://u:${u}@h.example/ko?x=1`, method: 'GET' } }) as { request: Record<string, unknown> };
    check(event.request.url === 'https://h.example/ko', 'sn-4n 이벤트 request.url — userinfo · 질의 0');
    const frames = [
      { type: 4, timestamp: 1, data: { href: `https://u:${u}@h.example/ko`, width: 1, height: 1 } },
      { type: 2, timestamp: 2, data: { node: { type: 0, id: 1, childNodes: [{ type: 2, id: 2, tagName: 'a', attributes: { href: `https://u:${u}@h.example/en` }, childNodes: [] }] } } },
    ];
    const out = scrubEnvelope(replayEnvelope({ type: 'replay_event' }, recordingPayload(frames)));
    check(out !== null && !JSON.stringify(out).includes(u), 'sn-4n Replay Meta href · DOM href — userinfo 0');
    const scrubbedFrames = readPayload(recordingItem(out)[1])[1];
    check((scrubbedFrames[0].data as Record<string, unknown>).href === 'https://h.example/ko', 'sn-4n Meta href = userinfo를 뗀 값');
  });

  it('sn-4o 절대 URL scheme = scheme 글자(영숫자 · + · . · -) run의 머리부터(리뷰 r4 재수정 — 2차 비용 제거) — 숫자 · _ 바로 뒤에 붙은 scheme도 userinfo · 질의 · 조각 0 · run 가운데(+ . - 뒤)의 scheme은 전과 같다 · 적대 글 출력 정확 / 양성 짝: 질의 · userinfo 없는 붙은 scheme · 글자 없는 run', () => {
    const t = `snv${hex(6)}`;
    const exact: Array<[string, string, string]> = [
      ['_ 뒤 userinfo', `_https://u:${t}@h.example/k`, '_https://h.example/k'],
      ['숫자로 시작하는 run의 userinfo', `x 7https://${t}@h.example/k`, 'x 7https://h.example/k'],
      ['숫자로 시작하는 run의 질의', `1https://h.example/k?q=${t}`, '1https://h.example/k'],
      ['글자 · _ 뒤 질의', `see a_http://h.example/k?q=${t} now`, 'see a_http://h.example/k now'],
      ['code= 값 뒤 _에 붙은 scheme의 조각', `?code=x_https://h.example/k#it's${t}`, '?code=[Filtered]'],
      ['run 가운데(+ . - 뒤)의 scheme', `see a.b+c-https://u:${t}@h.example/p?q=${t} now`, 'see a.b+c-https://h.example/p now'],
      ['@ 바로 뒤의 다음 URL userinfo', `https://a@http://b:${t}@h.example/p`, 'https://http://h.example/p'],
      // 앞 userinfo 일치의 @가 다음 scheme의 앞 글자다 — 같은 원문 한 번에 둘째 userinfo도 마지막 @까지(그 안 code= 값 포함) 지운다
      //   (일치 끝에서 이으면 둘째는 다음 패스에야 보여 code= 값을 거른 뒤의 좁은 범위가 된다)
      ['연이은 userinfo — 둘째도 원문에서 마지막 @까지', `https://a@http://b@:code=${t}@h.example/p`, 'https://http://[Filtered]'],
    ];
    for (const [label, input, expected] of exact) check(scrubText(input) === expected, `sn-4o 정확 출력 — ${label}`);
    // 리뷰 r4 측정 꼴(상한 길이 · scheme 글자 run 안의 :// + 지운 꼬리 양옆이 맞닿는 꼴 — rewriteMarked 세 번): 출력 정확. 시간은 단언하지 않는다
    //   (비용 실측은 구현 TEXT_SCRUB_CAP 주석)
    const value = `snv${hex(6)}`;
    const tail = ` /x/Bearer?q=1 ${value}`;
    for (const unit of ['a.', 'a-', '1.']) {
      const run = unit.repeat(Math.floor((TEXT_SCRUB_CAP - 3 - tail.length) / unit.length));
      const input = `${run}://${tail}`;
      check(input.length <= TEXT_SCRUB_CAP, `sn-4o 공허 방지 — 「${unit}」 적대 글은 상한 이하`);
      check(scrubText(input) === `${run}:// /x/Bearer [Filtered]`, `sn-4o 적대 글 「${unit}」 run + :// — 출력 정확`);
    }
    for (const quiet of ['_https://h.example/k', 'x7https://h.example/a-b', 'see a.b+c-https://h.example/p now', 'ratio 3:// 4', 'v1.2://x']) {
      check(scrubText(quiet) === quiet, `sn-4o 양성 짝 — 「${quiet}」 그대로`);
    }
  });

  it('sn-4p code= · state= 앞 글자(컨트롤러 결정 R1 2026-12-21) — 글 처음이나 영숫자 · _ · - 아닌 글자 바로 뒤면 값을 거른다(구두점 30자 전부) / 양성 짝: 영숫자 · _ · - 바로 뒤(낱말의 일부)는 바이트 그대로 / 한계 고정: 퍼센트 인코딩 구분자', () => {
    const named: Array<[string, (t: string) => string, string]> = [
      ['JSON 값 안', (t) => `{"q":"code=${t}"}`, '{"q":"code=[Filtered]"}'],
      ["' 안", (t) => `'state=${t}'`, "'state=[Filtered]'"],
      ['( )', (t) => `(code=${t})`, '(code=[Filtered]'],
      ['{ }', (t) => `{code=${t}}`, '{code=[Filtered]'],
      ['[ ]', (t) => `[state=${t}]`, '[state=[Filtered]'],
      [', 뒤', (t) => `,code=${t}`, ',code=[Filtered]'],
      ['. 뒤', (t) => `.state=${t}`, '.state=[Filtered]'],
      ['/ 뒤', (t) => `/code=${t}`, '/code=[Filtered]'],
      ['| 뒤', (t) => `|code=${t}`, '|code=[Filtered]'],
      [': 뒤', (t) => `:code=${t}`, ':code=[Filtered]'],
      ['글 처음', (t) => `state=${t}`, 'state=[Filtered]'],
    ];
    for (const [label, make, expected] of named) {
      const t = `snv${hex(6)}`;
      check(make(t).includes(t), `sn-4p 공허 방지 — ${label}`);
      check(scrubText(make(t)) === expected, `sn-4p ${label} — 정확 출력`);
    }
    // ASCII 구두점 32자 중 - · _ 를 뺀 30자 전부 — 글자 x 다음 구두점 바로 뒤(앞 글자는 바로 앞 한 글자만 본다)
    const others = [...'!"#$%&\'()*+,-./:;<=>?@[\\]^_`{|}~'].filter((ch) => ch !== '-' && ch !== '_');
    check(others.length === 30, 'sn-4p 구두점 30자');
    const missed: string[] = [];
    for (const p of others) {
      for (const name of ['code', 'state']) {
        const t = `snv${hex(6)}`;
        if (scrubText(`x${p}${name}=${t} y`) !== `x${p}${name}=[Filtered] y`) missed.push(`${p}${name}`);
      }
    }
    check(missed.length === 0, `sn-4p 구두점 뒤 code= · state= — 걸리지 않은 꼴: ${missed.join(' ')}`);
    for (const quiet of ['status_code=500', 'error-code=7', 'postcode=1', 'zip-code=2', 'encode=x', 'unicode=x', 'my_state=ok', 'x-state=1', 'restate=2', 'CODE_STATE=1']) {
      check(scrubText(quiet) === quiet, `sn-4p 양성 짝 — 「${quiet}」 그대로`);
    }
    // 한계(구현 머리 주석): 퍼센트 인코딩 구분자(%26 = &) 뒤는 숫자 뒤라 알아보지 않는다
    check(scrubText('%26code=v') === '%26code=v', 'sn-4p 한계 고정 — %26code=');
  });

  it('sn-4q 쿠키 이름 키(리뷰 r4 재수정 L1) — 객체 키 __Host-jt_* · __Secure-jt_* · jt_* · CF_Authorization은 키째 버리고(대소문자 무시) · 글의 따옴표 친 쿠키 이름 키 뒤는 그 줄 끝까지 [Filtered] / 양성 짝: 따옴표 없는 쿠키 쌍은 값만 · 쿠키 이름을 담은 평문은 그대로', () => {
    const [a, b, c, d] = [`snv${hex(6)}`, `snv${hex(6)}`, `snv${hex(6)}`, `snv${hex(6)}`];
    const crumb = scrubBreadcrumb({
      category: 'console',
      message: 'x',
      data: { arguments: [{ '__Host-jt_csrf': a, jt_session: b, '__Secure-JT_PKCE': c, CF_Authorization: d, keep: 'ok' }] },
    }) as { data: { arguments: unknown[] } };
    check(isDeepStrictEqual(crumb.data.arguments[0], { keep: 'ok' }), 'sn-4q 객체 키 — 쿠키 이름 키는 키째 0 · 옆 키 그대로');
    const cases: Array<[string, (t: string) => string, string]> = [
      ['JSON __Host-jt_csrf', (t) => `{"__Host-jt_csrf":"${t}"}`, '{"__Host-jt_csrf":[Filtered]'],
      ['객체 글 jt_session', (t) => `{ 'jt_session': '${t}' }`, "{ 'jt_session': [Filtered]"],
      ['JSON CF_Authorization(뒤 키도 그 줄 끝까지)', (t) => `{"CF_Authorization":"${t}","x":1}`, '{"CF_Authorization":[Filtered]'],
      ['__Secure-jt_pkce 따옴표 = ', (t) => `{"__Secure-jt_pkce" = "${t}"}`, '{"__Secure-jt_pkce" = [Filtered]'],
    ];
    for (const [label, make, expected] of cases) {
      const t = `snv${hex(6)}`;
      check(make(t).includes(t), `sn-4q 공허 방지 — ${label}`);
      check(scrubText(make(t)) === expected, `sn-4q ${label} — 정확 출력`);
    }
    const pair = `snv${hex(6)}`;
    check(scrubText(`jt_session=${pair}; theme=dark`) === 'jt_session=[Filtered]; theme=dark', 'sn-4q 양성 짝 — 따옴표 없는 쿠키 쌍은 값만(그 뒤 그대로)');
    for (const quiet of ['the jt_session cookie is set', 'the "jt_session" cookie', "set 'CF_Authorization' later"]) {
      check(scrubText(quiet) === quiet, `sn-4q 양성 짝 — 「${quiet}」 그대로`);
    }
  });

  it('sn-4r 상한을 걸친 userinfo(리뷰 r5 F1) — :// 는 상한 안 · 마지막 @는 상한 밖이어도 userinfo 글자 0: 자른 몸이 열린 절대 URL authority로 끝나면(마지막 scheme:// 뒤가 끝까지 authority 글자) 그 :// 바로 뒤에서 자른다(호스트 머리도 잃는다) · 상한 경계를 URL 안 모든 자리에 두는 쓸기(첫 호출 · 이미 자른 글 — 정확 출력 · 두 번 = 한 번 · 출력 ≤ 상한 + 표지) · 갈고리(beforeSend 예외 값 · extra · beforeBreadcrumb → beforeSend 콘솔 data.arguments) / 양성 짝: 몸 안에서 닫힌 authority(/ · \\s · " · < · >)의 호스트 · 글자 없는 scheme run · 앞 :// · 자르지 않은 글의 열린 authority는 그대로', () => {
    const bound = TEXT_SCRUB_CAP + TRUNCATION_MARKER.length;
    const pad = (n: number): string => 'x'.repeat(n);
    // (1) 리뷰 입력(r4 최종 점검 재현 — 고치기 전 출력: …https://user:<값 머리>[Truncated]) — 정확 출력. 앞 글 길이는 상한 5120 기준 고정 수다
    //   (상한 상대식이면 공허 방지가 상한 변이에 따라 움직인다)
    const [t1, t2, t3] = [`snu${hex(8)}`, `snu${hex(8)}`, `snu${hex(6)}`];
    const reviewer: Array<[string, string, string]> = [
      ['x 5100 + 공백 + user:비밀번호', `${pad(5100)} https://user:${t1}@h.example/p`, `${pad(5100)} https://${TRUNCATION_MARKER}`],
      ['x 5088 + deploy:비밀번호(r4 갈고리 꼴)', `${pad(5088)} https://deploy:${t2}@git.h.example/repo.git trailing`, `${pad(5088)} https://${TRUNCATION_MARKER}`],
      ['@가 상한 바로 뒤 첫 글자(x 5090)', `${pad(5090)} see https://a:${t3}@h.example/`, `${pad(5090)} see https://${TRUNCATION_MARKER}`],
    ];
    for (const [label, input, expected] of reviewer) {
      check(input.indexOf('://') + 3 <= TEXT_SCRUB_CAP && input.indexOf('@') >= TEXT_SCRUB_CAP, `sn-4r 공허 방지 — ${label}: :// 는 상한 안 · @는 상한 밖`);
      const out = scrubText(input);
      check(out === expected && scrubText(out) === out, `sn-4r 리뷰 입력 ${label} — 정확 출력 · 두 번 = 한 번`);
    }
    // (2) 쓸기 — userinfo 글자는 대문자 QJZKVWY · : · @뿐이고 앞 글(~ · see) · 앞 글자 · scheme · 호스트 · 꼬리 · 표지에는 대문자 QJZKVWY가 없다
    const HOST = 'h.example/p';
    const REST = ' rest~~~~~~';
    const forms: Array<[string, string, string]> = [
      ['user만', 'https', 'QJZKV'],
      ['user:password', 'https', 'QJ:ZKVWY'],
      ['@ 여럿', 'https', 'QJ@ZK:VW@Y'],
      ['대문자 scheme', 'HTTPS', 'QJ:ZKV'],
      ['숫자 든 scheme', 'ws2', 'QJ:ZK'],
      ['숫자로 시작하는 run', '7https', 'QJ:ZK'],
      ['+ 든 scheme', 'git+ssh', 'QJ:ZK'],
      ['. 든 scheme', 'svn.x', 'QJ:ZK'],
      ['- 든 scheme', 'x-y', 'QJ:ZK'],
      ['글자 뒤에 숫자 · . · - · +만 이어진 scheme', 'a1.2-3+4', 'QJ:ZK'],
    ];
    // URL 바로 앞 글자: 공백 · 줄바꿈 · 낱말 글자(w = scheme 글자라 run에 붙는다) · ASCII 구두점 32자 전부(_ = 낱말 글자 · scheme 글자 아님)
    const allLeads = [' ', '\n', 'w', ...ASCII_PUNCTUATION];
    const someLeads = [' ', 'w', '_', '(', '"'];
    /** 명세 — 몸이 URL 처음부터 k글자에서 끝날 때 남는 URL 몫: :// 가 다 들지 않으면 그대로 · authority가 몸 끝까지 열려 있으면 scheme:// 까지 · / 가 몸 안이면 userinfo만 지운 URL */
    const urlPart = (scheme: string, userinfo: string, k: number): string => {
      const head = `${scheme}://`;
      if (k <= head.length) return head.slice(0, k);
      const inAuthority = k - head.length;
      if (inAuthority <= userinfo.length + 1 + HOST.indexOf('/')) return head;
      return `${head}${`${HOST}${REST}`.slice(0, inAuthority - userinfo.length - 1)}`;
    };
    const failed: string[] = [];
    let swept = 0;
    for (const [name, scheme, userinfo] of forms) {
      const url = `${scheme}://${userinfo}@${HOST}${REST}`;
      const span = scheme.length + 3 + userinfo.length + 1 + HOST.length + 2;
      for (const lead of allLeads) {
        for (let k = 0; k <= span; k += 1) {
          const want = urlPart(scheme, userinfo, k);
          // 첫 호출(상한 경계가 URL 처음부터 k번째 자리 — 앞 글 + 앞 글자 + URL이 상한을 넘는다): 앞 글자 다섯 × 꼴 전부 + 앞 글자 전부 × user:password
          if (someLeads.includes(lead) || name === 'user:password') {
            const prefix = `${'~'.repeat(TEXT_SCRUB_CAP - lead.length - k)}${lead}`;
            const out = scrubText(`${prefix}${url}`);
            swept += 1;
            if (out !== `${prefix}${want}${TRUNCATION_MARKER}` || /[QJZKVWY]/.test(out) || out.length > bound || scrubText(out) !== out) failed.push(`첫 호출 ${name} 앞 ${JSON.stringify(lead)} k=${k}`);
          }
          // 이미 자른 글(URL 앞 k글자 + 표지 — 앞 글자 전부 × 꼴 전부)
          const cutOut = scrubText(`see ${lead}${url.slice(0, k)}${TRUNCATION_MARKER}`);
          swept += 1;
          if (cutOut !== `see ${lead}${want}${TRUNCATION_MARKER}` || /[QJZKVWY]/.test(cutOut) || scrubText(cutOut) !== cutOut) failed.push(`이미 자른 글 ${name} 앞 ${JSON.stringify(lead)} k=${k}`);
        }
      }
    }
    check(failed.length === 0, `sn-4r 쓸기 ${swept}개 중 userinfo 글자가 남거나 출력이 명세와 다르거나 두 번 ≠ 한 번인 글 ${failed.length}개 — ${failed.slice(0, 6).join(' · ')}`);
    // 쓸기 수 정확(리뷰 r5 재수정 — 루프 범위가 줄어 자리가 조용히 빠지면 빨강): 첫 호출 = (꼴 9 × 앞 글자 5 + user:password × 앞 글자 35) · 이미 자른 글 = 꼴 10 × 앞 글자 35,
    //   꼴마다 URL 안 자리 span + 1개
    check(swept === 12570, `sn-4r 쓸기 수 = 12570(지금 ${swept})`);
    // (3) 갈고리 — 내보낸 옵션의 beforeSend(예외 값 · extra — SDK가 자르지 않는다) · beforeBreadcrumb 뒤 beforeSend(콘솔 data.arguments — 두 번 지난다)
    const options = buildSentryClientOptions(fakeDsn());
    check(options !== null, 'sn-4r 갈고리 — DSN이 있으면 옵션');
    const deployToken = `snu${hex(8)}`;
    const long = `${pad(TEXT_SCRUB_CAP - 32)} https://deploy:${deployToken}@git.h.example/repo.git trailing`;
    const expected = `${pad(TEXT_SCRUB_CAP - 32)} https://${TRUNCATION_MARKER}`;
    const event = options!.beforeSend({ exception: { values: [{ type: 'Error', value: long }] }, extra: { note: long } });
    check(event.exception.values[0].value === expected && event.extra.note === expected, 'sn-4r 갈고리 beforeSend — 예외 값 · extra = 정확 출력');
    const crumb = options!.beforeBreadcrumb({ category: 'console', level: 'error', message: 'x', data: { arguments: [long], logger: 'console' } });
    check(crumb.data.arguments[0] === expected, 'sn-4r 갈고리 beforeBreadcrumb — 콘솔 data.arguments = 정확 출력');
    const later = options!.beforeSend({ message: 'x', breadcrumbs: [crumb] });
    check(later.breadcrumbs[0].data.arguments[0] === expected, 'sn-4r 갈고리 beforeBreadcrumb → beforeSend — 두 번 지나도 같은 출력');
    const hooked = JSON.stringify([event, crumb, later]);
    check(!hooked.includes('deploy') && !hooked.includes(deployToken.slice(0, 4)), 'sn-4r 갈고리 — userinfo 0');
    // (4) 정확 출력 — 닫힌 authority는 그대로 · 글자 없는 run은 URL이 아니다 · 마지막 :// 만 본다 · 바꾼 뒤 몸 끝이 열린 authority여도 자른다(두 번 = 한 번)
    /** body가 상한에서 끝나게 앞을 채운 글(뒤에 after) */
    const atCap = (body: string, after: string): string => `${pad(TEXT_SCRUB_CAP - body.length)}${body}${after}`;
    const padFor = (body: string): string => pad(TEXT_SCRUB_CAP - body.length);
    const lastScheme = ' https://h.example/p x://QJZ';
    const queryEnd = ' https://h.example?q=1';
    // 닫는 글자 = userinfo 규칙의 authority 밖 글자(\s 전부 · " · < · > · / — ? · #는 그 뒤를 URL 꼬리가 지운 뒤 몸 끝이 열려 결과가 같다)
    const closers: Array<[string, string]> = [
      ['공백', ' '],
      ['탭', '\t'],
      ['줄바꿈', '\n'],
      ['NBSP(\\s)', ' '],
      ['"', '"'],
      ['<', '<'],
      ['>', '>'],
    ];
    const exact: Array<[string, string, string]> = [
      ['/ 로 닫힌 authority — userinfo만 지운다', atCap(' https://u:QJZ@h.example/pp', 'pppp'), `${padFor(' https://u:QJZ@h.example/pp')} https://h.example/pp${TRUNCATION_MARKER}`],
      ...closers.map(([name, ch]): [string, string, string] => [`닫는 글자 ${name} — authority 그대로`, atCap(` https://ab${ch}cd`, 'efgh'), `${padFor(` https://ab${ch}cd`)} https://ab${ch}cd${TRUNCATION_MARKER}`]),
      ['글자 없는 run(앞 낱말과 떨어짐) — URL이 아니다', atCap(' see 123://abcd', 'efgh'), `${padFor(' see 123://abcd')} see 123://abcd${TRUNCATION_MARKER}`],
      ['마지막 :// 만 본다(앞 URL은 닫힘)', atCap(lastScheme, 'K@h.example/q'), `${padFor(lastScheme)} https://h.example/p x://${TRUNCATION_MARKER}`],
      ['질의를 지운 뒤 몸 끝이 열린 authority', atCap(queryEnd, 'zzzz'), `${padFor(queryEnd)} https://${TRUNCATION_MARKER}`],
      ['바꾼 글이 표지로 끝나면 이미 자른 글로 다룬다', `see https://h.example${TRUNCATION_MARKER}?q=1`, `see https://${TRUNCATION_MARKER}`],
      ['자르지 않은 글의 열린 authority는 그대로', 'see https://h.example', 'see https://h.example'],
      // 리뷰 r5 재수정: 둘째 패스가 연 authority(첫 패스가 code= · userinfo를 지운 뒤 몸 끝이 열린다) — 루프 안 자르기는 패스마다 돈다
      ['둘째 패스가 연 authority', `s://state=s://;@/${TRUNCATION_MARKER}`, `s://${TRUNCATION_MARKER}`],
      // 리뷰 r5 재수정: scheme run은 URL 규칙과 같게 정한다 — _는 scheme 글자가 아니므로 x_1:// 의 run은 1뿐(글자 없음 — URL이 아니다)
      ['_ 뒤 숫자 run(x_1://) — URL이 아니라 그대로', atCap(' see x_1://abcd', 'efgh'), `${padFor(' see x_1://abcd')} see x_1://abcd${TRUNCATION_MARKER}`],
    ];
    for (const [label, input, want] of exact) {
      const out = scrubText(input);
      check(out === want && scrubText(out) === out, `sn-4r 정확 출력 — ${label} · 두 번 = 한 번`);
    }
  });

  it('sn-4s 상한 경계 성질(리뷰 r5 F1) — sn-4l 생성기의 비밀 조각마다 상한 경계를 조각 안 모든 자리에 둔다(첫 호출 · 이미 자른 글): 비밀 SENTINEL의 3글자 이상 머리 0(성질 A는 통째만 본다) · 출력 ≤ 상한 + 표지 · 두 번 = 한 번', () => {
    const bound = TEXT_SCRUB_CAP + TRUNCATION_MARKER.length;
    const shapes = SHAPES.filter((shape) => shape.parts.some((part) => typeof part !== 'string' && 'secret' in part));
    // 공허 방지: 비밀 종류 전부 · QZJ는 비밀 SENTINEL 밖(조각 글 · 앞 글 · 꼬리 · 남는 SENTINEL · 표지)에 없다
    const classes = new Set(shapes.flatMap((shape) => shape.parts.flatMap((part) => (typeof part !== 'string' && 'secret' in part ? [part.secret] : []))));
    check(SECRET_CLASSES.every((cls) => classes.has(cls)), 'sn-4s 공허 방지 — 비밀 종류 전부');
    const literals = shapes.map((shape) => straddlePiece(shape).split(STRADDLE_SECRET).join(' ')).join(' ');
    check(![literals, '~ see kpw ~~~~~~', TRUNCATION_MARKER, '[Filtered]'].some((text) => text.includes(STRADDLE_HEAD)), 'sn-4s 공허 방지 — QZJ는 비밀 SENTINEL에만 있다');
    /** 성질마다 어긴 글 수(조각 글 → 수) */
    const failures: Record<'head' | 'bound' | 'twice', Map<string, number>> = { head: new Map(), bound: new Map(), twice: new Map() };
    const note = (kind: 'head' | 'bound' | 'twice', where: string): void => {
      failures[kind].set(where, (failures[kind].get(where) ?? 0) + 1);
    };
    let texts = 0;
    for (const shape of shapes) {
      const piece = straddlePiece(shape);
      for (let b = 0; b <= piece.length; b += 1) {
        const inputs: Array<[string, string]> = [
          // 첫 호출: 상한 경계가 조각의 b번째 자리(앞 글 + 공백 + 조각 + 꼬리 — 상한을 넘는다)
          ['첫 호출', `${'~'.repeat(TEXT_SCRUB_CAP - 1 - b)} ${piece} ~~~~~~`],
          // 이미 자른 글: 조각 앞 b글자 + 표지
          ['이미 자른 글', `see ${piece.slice(0, b)}${TRUNCATION_MARKER}`],
        ];
        for (const [path, input] of inputs) {
          texts += 1;
          const out = scrubText(input);
          const where = `${path} ${describeShape(shape)}`;
          if (out.includes(STRADDLE_HEAD)) note('head', where);
          if (out.length > bound) note('bound', where);
          if (scrubText(out) !== out) note('twice', where);
        }
      }
    }
    const report = (kind: 'head' | 'bound' | 'twice'): string => {
      const list = [...failures[kind]];
      return `${list.reduce((sum, [, count]) => sum + count, 0)}개 / 글 ${texts}개 — 조각 ${list.length}개: ${list.map(([where, count]) => `${where} ×${count}`).join(' · ')}`;
    };
    // 글 수 정확(리뷰 r5 재수정 — 경계 자리 루프가 줄어 자리가 조용히 빠지면 빨강): 비밀 조각마다 (조각 길이 + 1) × 두 경로
    check(texts === 5512, `sn-4s 글 수 = 5512(지금 ${texts})`);
    check(failures.head.size === 0, `sn-4s 상한 경계에서 비밀 머리(3글자 이상)가 남은 글 ${report('head')}`);
    check(failures.bound.size === 0, `sn-4s 출력 > 상한 + 표지 ${report('bound')}`);
    check(failures.twice.size === 0, `sn-4s 두 번 ≠ 한 번 ${report('twice')}`);
  });

  it('sn-4t 콘솔 인자의 평범하지 않은 값(리뷰 r5 재수정 — Error · 클래스 인스턴스) — beforeBreadcrumb가 설치본 SDK보다 먼저 평범한 스크럽 사본으로 바꾼다: 설치본 Replay는 그 뒤 · 녹화 콜백 앞에 객체 인자를 펼치고 JSON이 5000자를 넘으면 예쁜 JSON 글로 바꿔 5000자 + …에서 자른다(설치본 함수를 그대로 돌린다) — 그 자르기를 userinfo 모든 자리에 두는 쓸기(Error · 하위 클래스 · 자기 속성 인스턴스 · 평범한 객체)와 키 규칙(query · fragment · URL 키 · cf_authorization)에서 userinfo 3글자 조각 · SENTINEL 0 · 사본 꼴(Error = message · name · stack + 자기 열거 속성 · toJSON 결과 · 전역 · DOM 노드 = 이름 표지 · 인자 아래 7단부터의 객체 = [Filtered] · 바꾸다 던지는 인자 = [Filtered]) / 양성 짝: 콘솔 밖 브레드크럼의 인스턴스는 같은 참조 · 입력 그대로 · 두 번 = 한 번', () => {
    // (1) 설치본 차례 — @sentry/core breadcrumbs.js: beforeBreadcrumb 결과로 beforeAddBreadcrumb를 낸다 · @sentry/replay: 그 갈고리에서 콘솔 브레드크럼을
    //     normalizeConsoleBreadcrumb로 펼친 뒤 Custom 프레임(payload = normalize(breadcrumb, 10, 1e3))을 만들고 녹화 콜백(beforeAddRecordingEvent)에 넘긴다.
    //     원문의 이 자리들이 바뀌면(판 올림) 빨강 — 콘솔 인자 사본 깊이(7)와 「SDK가 자르는 것은 이미 지운 값뿐」을 다시 본다.
    const { replaySource, breadcrumbsSource, normalize } = installedSentry();
    const hookAt = breadcrumbsSource.indexOf('beforeBreadcrumb(mergedBreadcrumb, hint)');
    check(hookAt !== -1 && breadcrumbsSource.indexOf('client.emit("beforeAddBreadcrumb", finalBreadcrumb, hint)') > hookAt, 'sn-4t 설치본 @sentry/core — beforeBreadcrumb 결과로 beforeAddBreadcrumb를 낸다');
    check(
      replaySource.includes('client.on("beforeAddBreadcrumb", (breadcrumb) => beforeAddBreadcrumb(replay, breadcrumb));') &&
        replaySource.includes('if (breadcrumb.category === "console") return normalizeConsoleBreadcrumb(breadcrumb);') &&
        replaySource.includes('payload: normalize(breadcrumb, 10, 1e3)'),
      'sn-4t 설치본 Replay — beforeAddBreadcrumb 갈고리 · 콘솔 갈래 · Custom 프레임 payload = normalize(breadcrumb, 10, 1e3)',
    );
    const functionText = (name: string): string => {
      const start = replaySource.indexOf(`\nfunction ${name}(breadcrumb) {\n`);
      const end = start === -1 ? -1 : replaySource.indexOf('\n}\n', start + 1);
      check(start !== -1 && end !== -1, `sn-4t 설치본 Replay 원문에 ${name}`);
      return replaySource.slice(start + 1, end + 3);
    };
    const consoleText = functionText('normalizeConsoleBreadcrumb');
    check(
      consoleText.includes('const normalizedArg = normalize(arg, 7);') &&
        consoleText.includes('if (JSON.stringify(normalizedArg).length > 5e3) {') &&
        consoleText.includes('return `${JSON.stringify(normalizedArg, null, 2).slice(0, CONSOLE_ARG_MAX_SIZE)}…`;'),
      'sn-4t 설치본 Replay 콘솔 인자 = normalize(arg, 7) · JSON이 5000자를 넘으면 예쁜 JSON 글 5000자 + …',
    );
    const maxSize = Number(/const CONSOLE_ARG_MAX_SIZE = ([\d.e]+);/.exec(replaySource)?.[1]);
    check(maxSize === 5000, 'sn-4t 설치본 Replay CONSOLE_ARG_MAX_SIZE = 5000');
    // 설치본 함수 그대로(사본 0): createBreadcrumb + normalizeConsoleBreadcrumb 원문에 설치본 normalize와 상수를 넣어 돌린다
    const normalizeConsole = new Function('normalize', 'CONSOLE_ARG_MAX_SIZE', `${functionText('createBreadcrumb')}${consoleText}return normalizeConsoleBreadcrumb;`)(normalize, maxSize) as (crumb: unknown) => unknown;
    const frameOf = (crumb: unknown): Record<string, unknown> => ({ type: 5, timestamp: 1, data: { tag: 'breadcrumb', payload: normalize(crumb, 10, 1e3) } });
    const options = buildSentryClientOptions(fakeDsn());
    check(options !== null, 'sn-4t DSN이 있으면 옵션');
    /**
     * 콘솔 호출 하나가 지나는 길(SDK 차례): beforeBreadcrumb(우리) → Replay 정규화(설치본) → Custom 프레임 → 녹화 콜백 → 전송 감싸개 · 이벤트(data를
     * 깊이 3으로 정규화 → beforeSend). raw = beforeBreadcrumb를 건너뛴 대조(고치기 전 평범하지 않은 인자 = 그대로 둔 인자)
     */
    const sendConsole = (args: unknown[], raw = false): string => {
      const crumb = { timestamp: 1, category: 'console', level: 'error', message: 'probe', data: { arguments: args, logger: 'console' } };
      const kept = raw ? crumb : options!.beforeBreadcrumb(crumb);
      const frame = REPLAY_OPTIONS.beforeAddRecordingEvent(frameOf(normalizeConsole(kept)));
      const sent = scrubEnvelope(replayEnvelope({ type: 'replay_event' }, recordingPayload([frame])));
      const event = options!.beforeSend({ message: 'x', breadcrumbs: [{ ...kept, data: normalize(kept.data, 3, 1e3) }] });
      return JSON.stringify([sent, event]);
    };
    // (2) 쓸기 — Replay의 5000자 자르기를 'https://' + userinfo + '@' 안 모든 자리에 둔다. userinfo는 대문자 QZJVKWY뿐이고 3글자 조각(콜론 걸친 것
    //     포함)은 앞 글 · 호스트 · 스택 · 프레임 어디에도 없다(아래 URL 없는 대조로 확인)
    const userinfo = 'QZJVKWY:YWKVJZQ';
    const pieces = Array.from({ length: userinfo.length - 2 }, (_, i) => userinfo.slice(i, i + 3));
    const leaks = (text: string): boolean => pieces.some((piece) => text.includes(piece));
    const message = (n: number): string => `${'x'.repeat(n)} https://${userinfo}@git.h.example/repo.git tail`;
    const withStack = <E extends Error>(error: E): E => Object.assign(error, { stack: `${error.name}: ${error.message}\n    at probe (app.js:1:2)` });
    class FetchError extends Error {}
    class Holder {
      constructor(readonly note: string) {}
    }
    const kinds: Array<[string, (text: string) => object]> = [
      ['Error', (text) => withStack(new Error(text))],
      ['Error 하위 클래스', (text) => withStack(new FetchError(text))],
      ['자기 속성 클래스 인스턴스', (text) => new Holder(text)],
      ['평범한 객체', (text) => ({ note: text })],
    ];
    const urlEnd = 'https://'.length + userinfo.length + 1;
    const failed: string[] = [];
    let visited = 0;
    for (const [kind, make] of kinds) {
      check(!leaks(sendConsole([make('no url here')])) && !leaks(sendConsole([make('no url here')], true)), `sn-4t 공허 방지 — ${kind}: URL 없는 인자의 출력에 userinfo 조각 0`);
      const at0 = JSON.stringify(normalize(make(message(4900)), 7), null, 2).indexOf(`https://${userinfo}`);
      let rawLeaks = 0;
      for (let offset = 0; offset <= urlEnd; offset += 1) {
        visited += 1;
        const arg = make(message(4900 + maxSize - offset - at0));
        const normalized = normalize(arg, 7);
        // 공허 방지: 고치지 않은 인자의 예쁜 JSON에서 5000자 자리가 URL 처음부터 offset번째 · JSON이 5000자를 넘는다(글 갈래)
        if (JSON.stringify(normalized, null, 2).indexOf(`https://${userinfo}`) !== maxSize - offset || JSON.stringify(normalized).length <= maxSize) failed.push(`${kind} 자리 ${offset} 공허`);
        if (leaks(sendConsole([arg]))) failed.push(`${kind} 자리 ${offset}`);
        if (leaks(sendConsole([arg], true))) rawLeaks += 1;
      }
      // 공허 방지: beforeBreadcrumb를 건너뛰면(고치기 전 평범하지 않은 인자 꼴) 같은 쓸기의 여러 자리에서 userinfo 조각이 남는다
      if (rawLeaks === 0) failed.push(`${kind} 대조(그대로 둔 인자)에서 조각 0 — 쓸기가 자르기 자리를 걸치지 않는다`);
    }
    check(failed.length === 0, `sn-4t 쓸기 — userinfo 3글자 조각이 남거나 공허한 자리 ${failed.length}개: ${failed.slice(0, 8).join(' · ')}`);
    // 쓸기 자리 수 정확(리뷰 r5 최종 점검 G5 — 자리 루프가 줄어 마지막 자리(@ 바로 뒤)가 조용히 빠지면 빨강): 꼴 4 × (urlEnd 24 + 1)
    check(visited === 100, `sn-4t 쓸기 자리 수 = 100(지금 ${visited})`);
    // (3) 키 규칙 — 자기 속성 query · fragment · url(상대 · 질의) · cf_authorization을 실은 인스턴스(5000자를 넘으면 Replay가 글로 바꾼다)
    const keyed = { query: `kq${hex(6)}`, fragment: `kf${hex(6)}`, url: `ku${hex(6)}`, cf: `kc${hex(6)}` };
    for (const [label, filler] of [
      ['JSON 5000자 초과(Replay 글 갈래)', 5200],
      ['JSON 5000자 이하(Replay 객체 갈래)', 100],
    ] as const) {
      // 자격 · 질의 속성이 앞(예쁜 JSON의 5000자 자리 안) · 긴 속성이 뒤
      const instance = Object.assign(new Holder('n'), { query: `email=${keyed.query}`, fragment: keyed.fragment, url: `ko/notes?email=${keyed.url}`, cf_authorization: keyed.cf, big: 'x'.repeat(filler) });
      const sent = sendConsole([instance]);
      const left = Object.entries(keyed).filter(([, value]) => sent.includes(value)).map(([kind]) => kind);
      check(left.length === 0, `sn-4t 키 규칙 — ${label}: 남은 종류 ${left.join(' · ')}`);
      if (filler > maxSize) check(Object.values(keyed).every((value) => sendConsole([instance], true).includes(value)), `sn-4t 공허 방지 — ${label}: 그대로 둔 인자는 넷 다 남는다`);
    }
    // (4) 사본 꼴(beforeBreadcrumb 결과) — 인자는 평범한 객체 · 배열 · 글 · 이름 표지뿐이고 입력은 바뀌지 않는다
    const t = `snv${hex(6)}`;
    const argsOf = (crumb: unknown): unknown[] => (crumb as { data: { arguments: unknown[] } }).data.arguments;
    const crumbOf = (...args: unknown[]): Record<string, unknown> => ({ category: 'console', level: 'log', message: 'm', data: { arguments: args, logger: 'console' } });
    class RequestError extends Error {
      constructor(
        text: string,
        readonly status: number,
        readonly url: string,
      ) {
        super(text);
        this.name = 'RequestError';
      }
    }
    const error = Object.assign(new RequestError(`load https://u:${t}@h.example/p?code=${t} failed`, 503, `ko/x?e=${t}`), {
      stack: `RequestError: load https://u:${t}@h.example/p?code=${t} failed\n    at f (app.js:1:2)`,
      authorization: `Bearer ${t}`,
      query: `e=${t}`,
    });
    const errorBefore = JSON.stringify([error.message, error.stack, { ...error }]);
    const [errorOut] = argsOf(scrubBreadcrumb(crumbOf(error)));
    const errorWant = { message: 'load https://h.example/p failed', name: 'RequestError', stack: 'RequestError: load https://h.example/p failed\n    at f (app.js:1:2)', status: 503, url: 'ko/x' };
    check(isPlainCopy(errorOut) && isDeepStrictEqual(errorOut, errorWant), 'sn-4t Error → 평범한 사본 { message · name · stack + 자기 열거 속성 } · 값 스크럽 · 자격 키 0 · URL 키(url) 질의 0');
    check(JSON.stringify([error.message, error.stack, { ...error }]) === errorBefore, 'sn-4t 입력 Error는 바뀌지 않는다');
    const holder = new Holder(`see https://u:${t}@h.example/p`);
    Object.assign(holder, { inner: new Holder('ok'), self: holder });
    const [holderOut] = argsOf(scrubBreadcrumb(crumbOf(holder))) as Array<Record<string, unknown>>;
    check(
      isPlainCopy(holderOut) && holderOut.note === 'see https://h.example/p' && isPlainCopy(holderOut.inner) && isDeepStrictEqual(holderOut.inner, { note: 'ok' }) && holderOut.self === holderOut,
      'sn-4t 클래스 인스턴스 → 자기 열거 속성의 평범한 사본(안쪽 인스턴스도 · 순환은 같은 사본)',
    );
    const viaJson = argsOf(
      scrubBreadcrumb(
        crumbOf(
          new Date(0),
          new URL(`https://u:${t}@h.example/p?code=${t}#${t}`),
          { toJSON: () => `Bearer ${t}` },
          { href: { toJSON: () => `ko/x?e=${t}` } },
          {
            note: 'kept',
            toJSON(): never {
              throw new Error('toJSON failed');
            },
          },
        ),
      ),
    );
    check(
      isDeepStrictEqual(viaJson, ['1970-01-01T00:00:00.000Z', 'https://h.example/p', 'Bearer [Filtered]', { href: 'ko/x' }, { note: 'kept' }]),
      'sn-4t toJSON — 결과를 스크럽(Date · URL · 평범한 객체의 toJSON · URL 키 자리는 결과도 URL 자리) · 던지면 자기 속성 사본(toJSON 함수 0 — SDK가 사본에서 다시 부르지 않는다)',
    );
    class FakeNode {}
    vi.stubGlobal('Node', FakeNode);
    try {
      const div = Object.assign(new (class HTMLDivElement extends FakeNode {})(), { __reactFiber$probe: { memoizedProps: { href: `/ko?code=${t}` } } });
      const text = new (class Text extends FakeNode {})();
      check(isDeepStrictEqual(argsOf(scrubBreadcrumb(crumbOf(div, text, globalThis))), ['[HTMLElement: HTMLDivElement]', '[Text]', '[Window]']), 'sn-4t DOM 노드 · 전역 = 이름 표지(속성 · React 내부 속성을 훑지 않는다)');
    } finally {
      vi.unstubAllGlobals();
    }
    // 인자 아래 7단(인자 = 0단 — SDK normalize(arg, 7)이 펼치는 마지막 단은 6단)부터의 객체는 [Filtered] · 7단의 글은 그대로
    class Link {
      constructor(readonly next: unknown) {}
    }
    const chain = (make: (next: unknown) => object, count: number): unknown => {
      let value: unknown = 'leaf';
      for (let i = 0; i < count; i += 1) value = make(value);
      return value;
    };
    const walk = (value: unknown, steps: number): unknown => {
      let at = value;
      for (let i = 0; i < steps; i += 1) at = (at as { next: unknown }).next;
      return at;
    };
    for (const [label, make] of [
      ['클래스 인스턴스 사슬', (next: unknown): object => new Link(next)],
      ['평범한 객체 사슬', (next: unknown): object => ({ next })],
    ] as const) {
      const [deep] = argsOf(scrubBreadcrumb(crumbOf(chain(make, 9))));
      check(isPlainCopy(walk(deep, 6)) && walk(deep, 7) === '[Filtered]', `sn-4t 깊이 — ${label}: 6단 객체는 사본 · 7단 객체는 [Filtered]`);
      const [shallow] = argsOf(scrubBreadcrumb(crumbOf(chain(make, 7))));
      check(isPlainCopy(walk(shallow, 6)) && walk(shallow, 7) === 'leaf', `sn-4t 깊이 — ${label}: 7단의 글은 그대로`);
    }
    const trap = Object.defineProperty(new Holder('n'), 'boom', {
      enumerable: true,
      get(): never {
        throw new Error('getter');
      },
    });
    check(isDeepStrictEqual(argsOf(scrubBreadcrumb(crumbOf('a', trap, { b: 1 }))), ['a', '[Filtered]', { b: 1 }]), 'sn-4t 바꾸다 던지는 인자(getter) = [Filtered] · 다른 인자 그대로(브레드크럼을 잃지 않는다)');
    // 양성 짝: 콘솔 밖 브레드크럼의 인스턴스는 같은 참조(SDK가 만든 값 — Replay는 normalize(breadcrumb, 10)으로 펼친 객체를 녹화 콜백에 넘긴다)
    const box = new Holder('kept');
    check((scrubBreadcrumb({ category: 'probe', data: { arguments: [box] } }) as { data: { arguments: unknown[] } }).data.arguments[0] === box, 'sn-4t 양성 짝 — 콘솔 밖 브레드크럼의 인스턴스는 같은 참조');
    const once = scrubBreadcrumb(crumbOf(error, holder, new Date(0), new URL(`https://u:${t}@h.example/p?code=${t}`)));
    check(isDeepStrictEqual(scrubBreadcrumb(once), once), 'sn-4t 두 번 = 한 번(beforeBreadcrumb 뒤 beforeSend)');
    const onceArgs = argsOf(once);
    check(!JSON.stringify([errorOut, viaJson, holderOut.note, holderOut.inner, onceArgs[0], onceArgs[2], onceArgs[3]]).includes(t), 'sn-4t 사본 SENTINEL 0');
  });

  it('sn-4u 객체 키 글(리뷰 r5 재수정) — 키 글도 값과 같은 글 규칙(scrubText)으로 지운다(URL userinfo · 질의 · code= · state= · Bearer · 머리 줄): 콘솔 인자 · 이벤트 extra · span 속성 · 녹화 콜백 · 전송 감싸개(Custom 프레임) · 지운 키가 앞 키와 같아지면 앞 값만 · 두 번 = 한 번 / 양성 짝: SDK 키 · 보통 키는 그대로', () => {
    const t = `snv${hex(6)}`;
    const keyed = (): Record<string, unknown> => ({
      [`https://user:${t}@h.example/cb?code=${t}`]: 1,
      [`/api/x?state=${t}`]: 2,
      [`Bearer ${t}`]: 3,
      [`see code=${t}`]: 4,
      [`x-csrf-token: ${t}`]: 5,
      keep: 6,
    });
    const want = { 'https://h.example/cb': 1, '/api/x': 2, 'Bearer [Filtered]': 3, 'see code=[Filtered]': 4, 'x-csrf-token: [Filtered]': 5, keep: 6 };
    check(JSON.stringify(keyed()).includes(t), 'sn-4u 공허 방지 — 키에 SENTINEL');
    const frame = { type: 5, timestamp: 1, data: { tag: 'breadcrumb', payload: { category: 'probe', data: keyed() } } };
    const payloadData = (value: unknown): unknown => ((value as { data: { payload: { data: unknown } } }).data.payload.data);
    const outputs: Array<[string, unknown]> = [
      ['콘솔 인자', (scrubBreadcrumb({ category: 'console', message: 'm', data: { arguments: [keyed()] } }) as { data: { arguments: unknown[] } }).data.arguments[0]],
      ['콘솔 밖 브레드크럼 data', (scrubBreadcrumb({ category: 'probe', data: keyed() }) as { data: unknown }).data],
      ['이벤트 extra', (scrubEvent({ extra: { cache: keyed() } }) as { extra: { cache: unknown } }).extra.cache],
      ['span 속성', (scrubSpan({ name: 'GET', attributes: keyed() }) as { attributes: unknown }).attributes],
      ['녹화 콜백', payloadData(scrubRecordingEvent(frame))],
      ['전송 감싸개', payloadData(readPayload(recordingItem(scrubEnvelope(replayEnvelope({ type: 'replay_event' }, recordingPayload([frame]))))[1])[1][0])],
    ];
    for (const [label, out] of outputs) check(isDeepStrictEqual(out, want), `sn-4u ${label} — 키 글 정확 출력`);
    check(!JSON.stringify(outputs).includes(t), 'sn-4u SENTINEL 0');
    // 지운 키가 앞 키와 같아지면 앞 값만(뒤 값은 버린다 — 원래 키가 같은 이름이어도)
    const collided = scrubBreadcrumb({ category: 'probe', data: { [`/cb?code=${t}`]: 'first', [`/cb?state=${t}`]: 'second', '/cb': 'third' } }) as { data: Record<string, unknown> };
    check(isDeepStrictEqual(collided.data, { '/cb': 'first' }), 'sn-4u 지운 키가 겹치면 앞 값만');
    // 두 번 = 한 번(beforeBreadcrumb 뒤 beforeSend · 콜백 뒤 전송 감싸개)
    const crumb = scrubBreadcrumb({ category: 'console', message: 'm', data: { arguments: [keyed()] } });
    check(isDeepStrictEqual(scrubBreadcrumb(crumb), crumb), 'sn-4u 두 번 = 한 번');
    // 양성 짝: SDK 키 · 보통 키(: · ? · 공백 · 숫자가 든 것 포함)는 그대로
    const quiet = { 'url.full': 'https://h.example/p', 'sentry.op': 'http.client', 'http.response.status_code': 200, event_id: 'e', 'xlink:href': '#icon', 'Are you sure?': 1, 'a b': 2, '0': 3, 'code-review': 4 };
    check(isDeepStrictEqual(scrubSpan({ name: 'GET', attributes: quiet }), { name: 'GET', attributes: quiet }), 'sn-4u 양성 짝 — 보통 키 · SDK 키는 그대로');
  });

  it('sn-4v Location 꼴 객체(리뷰 r5 최종 점검 G1) — search · hash도 URL 키다(대소문자 무시 — 첫 ? · # 앞까지): 자기 열거 접근자(href · origin · protocol · host · hostname · port · pathname · search · hash)를 가진 객체를 콘솔 인자로(beforeBreadcrumb 사본 · 설치본 SDK 길 — Replay 정규화 → 녹화 콜백 → 전송 감싸개 · 이벤트 data 정규화 → beforeSend) · 이벤트 extra로(설치본 normalize → beforeSend) 넘기면 질의 · 조각 SENTINEL 0 · pathname · origin 그대로 / 양성 짝: ? · # 없는 search · hash 값(term · abc123)은 그대로 / 한계 고정: 글로 넘긴 location.search · location.hash(앞에 URL이 없는 ?… · #…)는 code= · state= 값만 거른다', () => {
    const [q, f, c] = [`snq${hex(6)}`, `snf${hex(6)}`, `snc${hex(6)}`];
    const page = new URL(`https://h.example/ko/notes?email=${q}&code=${c}#${f}`);
    // 브라우저 Location의 속성은 인스턴스 자신의 열거 접근자다(WebIDL [LegacyUnforgeable]) — 클래스 인스턴스 + 접근자로 본뜬다
    class PageLocation {}
    const pageLocation = new PageLocation();
    const names = ['href', 'origin', 'protocol', 'host', 'hostname', 'port', 'pathname', 'search', 'hash'] as const;
    for (const name of names) Object.defineProperty(pageLocation, name, { enumerable: true, get: () => page[name] });
    const want = { href: 'https://h.example/ko/notes', origin: 'https://h.example', protocol: 'https:', host: 'h.example', hostname: 'h.example', port: '', pathname: '/ko/notes', search: '', hash: '' };
    const raw = JSON.stringify(Object.fromEntries(names.map((name) => [name, page[name]])));
    check(raw.includes(q) && raw.includes(f) && raw.includes(c), 'sn-4v 공허 방지 — 접근자 값에 질의 · 조각 SENTINEL');
    // (1) beforeBreadcrumb 사본 — 정확
    const [copy] = consoleArgs(scrubBreadcrumb(consoleCrumb(pageLocation)));
    check(isPlainCopy(copy) && isDeepStrictEqual(copy, want), 'sn-4v 콘솔 인자 사본 = 평범한 객체 · search · hash = 빈 값 · href = 질의 · 조각 0 · pathname · origin 그대로');
    // (2) 설치본 SDK 길(녹화 · 이벤트) — 두 번 지나도 SENTINEL 0 · pathname · origin은 남는다
    const sent = sdkConsolePath()([pageLocation]);
    check(![q, f, c].some((token) => sent.includes(token)) && sent.includes('/ko/notes') && sent.includes('https://h.example'), 'sn-4v 설치본 SDK 길(녹화 envelope · 이벤트) — 질의 · 조각 SENTINEL 0 · pathname · origin 그대로');
    // (3) 이벤트 extra(SDK가 beforeSend 앞에서 정규화한 값)
    const { normalize } = installedSentry();
    const event = scrubEvent({ message: 'x', extra: normalize({ location: pageLocation }, 3, 1e3) }) as { extra: { location: unknown } };
    check(isDeepStrictEqual(event.extra.location, want), 'sn-4v 이벤트 extra — search · hash = 빈 값 · pathname · origin 그대로');
    // (4) 키는 대소문자 무시 · 이름은 정확히(search2는 URL 키가 아니다 — 글 규칙만)
    const cased = scrubBreadcrumb({ category: 'probe', data: { Search: `?e=${q}`, HASH: `#${f}`, search2: `?e=${q}` } }) as { data: Record<string, unknown> };
    check(cased.data.Search === '' && cased.data.HASH === '' && cased.data.search2 === `?e=${q}`, 'sn-4v 키 대소문자 무시(Search · HASH) / 이름이 다른 키(search2)는 키 규칙 밖');
    // 양성 짝: ? · # 없는 값은 그대로(검색어 · 내용 해시)
    const quiet = { search: 'term', hash: 'abc123' };
    check(isDeepStrictEqual(consoleArgs(scrubBreadcrumb(consoleCrumb(quiet))), [quiet]) && isDeepStrictEqual(scrubBreadcrumb({ category: 'probe', data: quiet }), { category: 'probe', data: quiet }), 'sn-4v 양성 짝 — { search: term } · { hash: abc123 } 그대로');
    // 한계 고정(설계상 — 모듈 머리 주석 「알아보지 않는 꼴」): 글로 넘긴 질의 · 조각만의 값은 URL로 알아보지 않는다 — code= · state= 값만 거른다
    check(scrubText(page.search) === `?email=${q}&code=[Filtered]` && scrubText(page.hash) === `#${f}`, 'sn-4v 한계 고정 — 글 location.search · location.hash는 code= 값만 거른다');
  });

  it("sn-4w 열린 authority 자르기는 규칙 앞에서 돈다(리뷰 r5 최종 점검 G2 — 안전 단계): 거름 값(Bearer · Basic · code= · state= · 쿠키 쌍)이 , ; ' & 앞에서 멈추면 규칙이 :// 를 값과 함께 [Filtered]로 삼켜 루프 안 자르기가 :// 를 찾지 못한다 — 값에 든 절대 URL의 userinfo가 그 글자를 품고 상한을 걸칠 때 두 경로(첫 호출 — @는 상한 밖 · 이미 자른 글)에서 상한 경계를 URL 처음부터 @까지 모든 자리에 두는 쓸기: 정확 출력 · userinfo 글자 0 · 출력 ≤ 상한 + 표지 · 두 번 = 한 번", () => {
    const bound = TEXT_SCRUB_CAP + TRUNCATION_MARKER.length;
    // (1) 리뷰 입력(고치기 전 변이 N08 · N09 출력 = see Bearer [Filtered],VWY[Truncated])
    const reviewer = 'see Bearer https://QJZ,VWY';
    const pad = '~'.repeat(TEXT_SCRUB_CAP - reviewer.length - 1);
    check(scrubText(`${reviewer}${TRUNCATION_MARKER}`) === `see Bearer [Filtered]${TRUNCATION_MARKER}`, 'sn-4w 리뷰 입력 — 이미 자른 글 정확 출력');
    check(scrubText(`${pad} ${reviewer}DGL@h.example/p rest`) === `${pad} see Bearer [Filtered]${TRUNCATION_MARKER}`, 'sn-4w 리뷰 입력 — 첫 호출(@는 상한 밖) 정확 출력');
    // (2) 쓸기 — userinfo 글자 = 대문자 QJZVWYDGL과 이음 글자뿐(앞 글 · 이름 · 호스트 · 꼬리 · [Filtered] · 표지에는 대문자 QJZVWYDGL 0)
    const contexts: Array<[string, string]> = [
      ['Bearer', 'Bearer '],
      ['Basic', 'Basic '],
      ['code=', 'code='],
      ['state=', '(state='],
      ['쿠키 쌍 jt_*', 'jt_a='],
      ['쿠키 쌍 __Host-jt_*', '__Host-jt_session='],
      ['쿠키 쌍 CF_Authorization', 'CF_Authorization='],
    ];
    const failed: string[] = [];
    let swept = 0;
    for (const [name, context] of contexts) {
      for (const glue of [',', ';', "'", '&']) {
        const url = `https://QJZ${glue}VWY${glue}DGL@h.example/p rest`;
        const lead = `see ${context}`;
        const want = `${lead}[Filtered]`;
        for (let k = 1; k <= url.indexOf('@'); k += 1) {
          // 이미 자른 글(값의 URL 앞 k글자 + 표지)
          const cutOut = scrubText(`${lead}${url.slice(0, k)}${TRUNCATION_MARKER}`);
          swept += 1;
          if (cutOut !== `${want}${TRUNCATION_MARKER}` || /[QJZVWYDGL]/.test(cutOut) || scrubText(cutOut) !== cutOut) failed.push(`이미 자른 글 ${name} ${JSON.stringify(glue)} k=${k}`);
          // 첫 호출(상한 경계가 URL 처음부터 k번째 자리 — @는 상한 밖) — [Filtered]가 값보다 길면 몸은 상한에서 다시 잘린다
          const prefix = `${'~'.repeat(TEXT_SCRUB_CAP - lead.length - k - 1)} `;
          const firstOut = scrubText(`${prefix}${lead}${url}`);
          swept += 1;
          if (firstOut !== `${`${prefix}${want}`.slice(0, TEXT_SCRUB_CAP)}${TRUNCATION_MARKER}` || /[QJZVWYDGL]/.test(firstOut) || firstOut.length > bound || scrubText(firstOut) !== firstOut) {
            failed.push(`첫 호출 ${name} ${JSON.stringify(glue)} k=${k}`);
          }
        }
      }
    }
    check(failed.length === 0, `sn-4w 쓸기 ${swept}개 중 출력이 명세와 다르거나 userinfo 글자가 남거나 두 번 ≠ 한 번인 글 ${failed.length}개 — ${failed.slice(0, 6).join(' · ')}`);
    // 쓸기 수 정확: 꼴 7 × 이음 4 × 자리 19(URL 처음 1글자 ~ @ 앞까지) × 두 경로
    check(swept === 1064, `sn-4w 쓸기 수 = 1064(지금 ${swept})`);
  });

  it('sn-4x 콘솔 인자의 크기(리뷰 r5 최종 점검 G3 · G4) — 바이너리 값(ArrayBuffer · SharedArrayBuffer · DataView · 형식 배열 · 그 하위 클래스)은 원소를 훑지 않고 SDK가 깊이 끝에서 쓰는 이름 표지([Uint8Array]) · 배열은 자기 인덱스만(희소 배열 length 1e7 + 둘 = 그 둘 · 빈 칸은 빈 칸) · 배열 · 객체 · 인자 목록은 SDK normalizeMaxBreadth(1000)개를 옮긴 뒤 다음 자리에 SDK 표지 [MaxProperties ~](설치본에서 다시 읽는다 · SDK가 사본을 다시 정규화해도 같다 · 버린 자격 키는 세지 않는다) · 두 번 = 한 번 / 양성 짝: 1000개는 그대로 · 콘솔 밖(이벤트 extra — SDK가 이미 정규화한 자리)의 큰 배열 · 객체와 바이너리 값은 자르지 않는다', () => {
    const { normalize, coreSource } = installedSentry();
    // (1) 설치본 SDK — 이벤트 정규화 기본 너비 1000 · 너비 표지(판 올림으로 바뀌면 빨강 — 사본 너비를 다시 본다)
    check(/const \{ normalizeDepth = 3, normalizeMaxBreadth = 1e3 \} = options;/.test(coreSource('utils/prepareEvent.js')), 'sn-4x 설치본 @sentry/core 이벤트 정규화 기본 normalizeMaxBreadth = 1e3');
    check(coreSource('utils/normalize.js').includes('normalized[visitKey] = "[MaxProperties ~]";'), 'sn-4x 설치본 @sentry/core normalize 너비 표지 = [MaxProperties ~]');
    const t = `snv${hex(6)}`;
    // (2) 바이너리 값 = 이름 표지 — SDK normalize가 깊이 끝에서 쓰는 이름(생성자 이름)과 같다
    class Bytes extends Uint8Array {}
    const binaries: unknown[] = [new Uint8Array(100_000), new Float64Array([1.5]), new DataView(new ArrayBuffer(8)), new ArrayBuffer(16), new BigInt64Array(2), new Bytes(4)];
    if (typeof SharedArrayBuffer === 'function') binaries.push(new SharedArrayBuffer(8));
    const binaryOut = consoleArgs(scrubBreadcrumb(consoleCrumb(...binaries)));
    const sdkNames = binaries.map((value) => (normalize({ value }, 1) as { value: unknown }).value);
    check(
      isDeepStrictEqual(binaryOut.slice(0, 6), ['[Uint8Array]', '[Float64Array]', '[DataView]', '[ArrayBuffer]', '[BigInt64Array]', '[Bytes]']) && isDeepStrictEqual(binaryOut, sdkNames),
      'sn-4x 바이너리 값 = 이름 표지(Uint8Array · Float64Array · DataView · ArrayBuffer · BigInt64Array · 하위 클래스 · SharedArrayBuffer — SDK 깊이 끝 이름과 같다)',
    );
    check(isDeepStrictEqual(consoleArgs(scrubBreadcrumb(consoleCrumb({ buf: new Uint16Array(3), list: [new Int8Array(2)] }))), [{ buf: '[Uint16Array]', list: ['[Int8Array]'] }]), 'sn-4x 바이너리 값 — 객체 · 배열 안에서도 이름 표지');
    // (3) 희소 배열 — 자기 인덱스만(length 1e7 · 원소 둘 — SDK normalize도 그 둘과 같은 length)
    const sparse: unknown[] = [];
    sparse[3] = `see https://u:${t}@h.example/a?q=${t}`;
    sparse[9_999_999] = `Bearer ${t}`;
    check(sparse.length === 10_000_000, 'sn-4x 공허 방지 — 희소 배열 length 1e7');
    const [sparseOut] = consoleArgs(scrubBreadcrumb(consoleCrumb(sparse)));
    const sparseHoles = Array.isArray(sparseOut) && !Object.hasOwn(sparseOut, 4);
    check(sparseHoles && (sparseOut as unknown[]).length === 10_000_000, 'sn-4x 희소 배열 — 빈 칸은 빈 칸 · length = 마지막 자기 인덱스 + 1(여기서는 1e7)');
    if (sparseHoles) {
      const sparseCopy = sparseOut as unknown[];
      const sdkSparse = normalize(sparse, 7) as unknown[];
      check(isDeepStrictEqual(Object.keys(sparseCopy), ['3', '9999999']) && sparseCopy[3] === 'see https://h.example/a' && sparseCopy[9_999_999] === 'Bearer [Filtered]', 'sn-4x 희소 배열 length 1e7 + 둘 = 정확히 그 둘(값 스크럽)');
      check(isDeepStrictEqual(Object.keys(sdkSparse), Object.keys(sparseCopy)) && sdkSparse.length === sparseCopy.length, 'sn-4x 희소 배열 — SDK normalize와 같은 자기 인덱스 · length');
    }
    // 앞 빈 칸이 1000개를 넘은 뒤(남은 자기 인덱스를 키로 찾는 갈래)에도 너비는 자기 인덱스 수로 센다 — SDK normalize와 같은 자리에 표지
    const spread: unknown[] = [];
    spread[3] = 'x';
    for (let i = 2000; i < 3000; i += 1) spread[i] = i;
    const [spreadOut] = consoleArgs(scrubBreadcrumb(consoleCrumb(spread)));
    check(isDeepStrictEqual(spreadOut, normalize(spread, 3, 1e3)) && (spreadOut as unknown[])[2999] === '[MaxProperties ~]', 'sn-4x 희소 배열의 너비 — 3 + 2000…2998(1000개) · 2999 자리 표지(SDK normalize와 같다)');
    // 인덱스가 아닌 자기 키(1e9 — 수로 읽히지만 정규 인덱스 글이 아니다)는 인덱스로 옮기지 않는다(사본 length가 커지지 않는다)
    const odd: unknown[] = [];
    odd[2000] = 'x';
    Object.defineProperty(odd, '1e9', { value: 'y', enumerable: true });
    const [oddOut] = consoleArgs(scrubBreadcrumb(consoleCrumb(odd))) as [unknown[]];
    check(oddOut.length === 2001 && isDeepStrictEqual(Object.keys(oddOut), ['2000']), 'sn-4x 인덱스 아닌 키(1e9)는 옮기지 않는다 — length 2001');
    const holey: unknown[] = [];
    holey[0] = 'a';
    holey[2] = `/p?q=${t}`;
    const [holeyOut] = consoleArgs(scrubBreadcrumb(consoleCrumb(holey))) as [unknown[]];
    check(holeyOut.length === 3 && isDeepStrictEqual(Object.keys(holeyOut), ['0', '2']) && holeyOut[2] === '/p', 'sn-4x 빈 칸 하나 — 빈 칸은 빈 칸(JSON null — SDK와 같다)');
    const trailing: unknown[] = ['a'];
    trailing.length = 5;
    const [trailingOut] = consoleArgs(scrubBreadcrumb(consoleCrumb(trailing)));
    check(isDeepStrictEqual(trailingOut, ['a']) && isDeepStrictEqual(normalize(trailing, 3, 1e3), ['a']), 'sn-4x 끝 빈 칸 — 사본 length는 마지막 자기 인덱스 + 1(SDK normalize와 같다)');
    // (4) 빽빽한 배열 1500 = 앞 1000개(스크럽) + 1000번 자리 표지 — SDK도 같은 자리에 같은 표지 · SDK가 사본을 다시 정규화해도 같다
    const dense = Array.from({ length: 1500 }, (_, i) => `item ${i} https://u:${t}@h.example/${i}?q=${t}`);
    const [denseOut] = consoleArgs(scrubBreadcrumb(consoleCrumb(dense)));
    const denseWant = [...Array.from({ length: 1000 }, (_, i) => `item ${i} https://h.example/${i}`), '[MaxProperties ~]'];
    check(isDeepStrictEqual(denseOut, denseWant), 'sn-4x 빽빽한 배열 1500 = 앞 1000개 스크럽 + 1000번 자리 [MaxProperties ~]');
    const sdkDense = normalize(dense, 3, 1e3) as unknown[];
    check(sdkDense.length === 1001 && sdkDense[1000] === '[MaxProperties ~]' && isDeepStrictEqual(normalize(denseOut, 3, 1e3), denseOut), 'sn-4x 빽빽한 배열 — SDK 표지 자리 · 글 같음 · 사본을 다시 정규화해도 같다');
    // (5) 객체 1500키(앞에 자격 키 하나 — 버린 키는 세지 않는다) = 앞 1000키 + 다음 키 자리 표지
    const wide: Record<string, unknown> = { cookie: `a=${t}` };
    for (let i = 0; i < 1500; i += 1) wide[`k${i}`] = `Bearer ${t}`;
    const [wideOut] = consoleArgs(scrubBreadcrumb(consoleCrumb(wide)));
    const wideWant: Record<string, unknown> = {};
    for (let i = 0; i < 1000; i += 1) wideWant[`k${i}`] = 'Bearer [Filtered]';
    wideWant.k1000 = '[MaxProperties ~]';
    check(isDeepStrictEqual(wideOut, wideWant) && isDeepStrictEqual(normalize(wideOut, 3, 1e3), wideOut), 'sn-4x 객체 1500키 = 앞 1000키 스크럽 + k1000 자리 표지(자격 키는 세지 않는다 · 다시 정규화해도 같다)');
    // (6) 인자 목록 1500개 = 앞 1000개 + 표지
    const many = Array.from({ length: 1500 }, (_, i) => `a${i} code=${t}`);
    check(isDeepStrictEqual(consoleArgs(scrubBreadcrumb(consoleCrumb(...many))), [...Array.from({ length: 1000 }, (_, i) => `a${i} code=[Filtered]`), '[MaxProperties ~]']), 'sn-4x 인자 목록 1500개 = 앞 1000개 + 표지');
    // (7) 경계 — 1000개 배열 · 1000키 객체 · 인자 1000개는 그대로(표지 0)
    const thousand = Array.from({ length: 1000 }, (_, i) => i);
    const thousandKeys = Object.fromEntries(thousand.map((i) => [`k${i}`, i]));
    check(isDeepStrictEqual(consoleArgs(scrubBreadcrumb(consoleCrumb(thousand, thousandKeys))), [thousand, thousandKeys]) && isDeepStrictEqual(consoleArgs(scrubBreadcrumb(consoleCrumb(...thousand))), thousand), 'sn-4x 경계 — 1000개는 그대로(표지 0)');
    // (8) 두 번 = 한 번(beforeBreadcrumb 뒤 beforeSend)
    const once = scrubBreadcrumb(consoleCrumb(dense, wide, ...many.slice(0, 3)));
    check(isDeepStrictEqual(scrubBreadcrumb(once), once), 'sn-4x 두 번 = 한 번');
    // (9) 양성 짝 — 콘솔 밖은 자르지 않는다(SDK가 이미 정규화한 자리 · SDK가 만든 값) · 바이너리 값은 같은 참조
    const bytes = new Uint8Array(4);
    const wideList = Array.from({ length: 1500 }, (_, i) => i);
    const extra = (scrubEvent({ extra: { list: wideList, wide: Object.fromEntries(wideList.map((i) => [`k${i}`, i])), bytes } }) as { extra: { list: unknown[]; wide: object; bytes: unknown } }).extra;
    check(isDeepStrictEqual(extra.list, wideList) && Object.keys(extra.wide).length === 1500 && extra.bytes === bytes, 'sn-4x 양성 짝 — 콘솔 밖의 1500개 배열 · 객체는 그대로 · 바이너리 값은 같은 참조');
    check(!JSON.stringify([holeyOut, spreadOut, denseOut, wideOut]).includes(t), 'sn-4x SENTINEL 0');
  });
});
