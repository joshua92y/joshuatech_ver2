// apps/web/src/observability/sentry-client.ts — T100(US7) 브라우저 Sentry의 옵션 값 · 스크럽(순수 모듈 — SDK import 0).
//   조립 = apps/web/instrumentation-client.ts(SDK 런타임 import의 유일한 자리 — 설계 C-2 · 시험 sn-2). 시험 = tests/sentry-client.test.ts sn-3 · sn-4.
// 설계: specs/003-platform-foundation/design/t100-design.md D6(옵션 표) · C-3 — 계약 contracts/bff-api.md 「로그 · 마스킹」(클라이언트 Sentry 줄 ·
//   마스킹 금지 값) · .claude/rules/web.md(Sentry는 브라우저 전용 · 서버 SDK 0).
// 값을 여기 두는 까닭: node vitest가 SDK 없이 정확값을 단언한다(jsdom · happy-dom 추가 0 — D6). 형은 시험 파일이 v11 SDK 형과 대조한다(sn-3d).
// 로그: @sentry/nextjs 11.23.0에는 로그를 끄는 옵션이 없고 로그 API를 부르기만 하면 보낸다(@sentry/core 11.23.0 logs/internal.js). 그래서
//   로그 API · 콘솔 로깅 통합을 쓰지 않고(sn-3g 원문 스캔) beforeSendLog가 모든 로그를 버린다(편차 〔100-2〕).
// 스크럽은 심층 방어다. 1차는 dataCollection(v11 — 사용자 정보 · 쿠키 · 몸 · 질의 · 응답 머리 0 · 요청 머리는 user-agent만)이고, 이 모듈은
//   계약의 마스킹 금지 값(code · state 질의 · __Host-jt_* 쿠키 · Authorization · CF-Access-* · CF_Authorization)이 오류 이벤트 · 브레드크럼 ·
//   스트리밍 span · Replay 어디에도 남지 않게 URL의 질의 · 조각과 자격 꼴 값을 지운다. 자리는 넷이다:
//   ① beforeSend · beforeBreadcrumb · beforeSendSpan ② replay 이벤트(urls · request) = 처리기 통합 ③ 녹화의 Custom(5) 프레임(브레드크럼 ·
//   성능 span) = beforeAddRecordingEvent ④ 녹화의 Meta(4 — 페이지 href) · DOM 스냅숏(2 · 3 — href · src · action 같은 URL 속성) = 전송
//   감싸개(scrubbingTransport → scrubEnvelope). ④가 따로인 까닭: @sentry/replay 11.23.0은 beforeAddRecordingEvent를 Custom 프레임에만 부른다
//   (build/npm/esm/index.js:4656–4658 maybeApplyCallback · 리뷰 r2 2026-12-17). 그래서 녹화 압축을 끄고(useCompression false — payload가
//   문자열) 전송 직전에 지운다. 읽을 수 없는 녹화 payload는 보내지 않는다(실패 쪽으로 닫힘).
//   ①–③은 들어온 객체를 바꾸지 않고 복사본을 돌려준다. 평범한 객체 · 배열만 따라 내려간다(클래스 인스턴스는 그대로 — 이벤트 · span · 녹화에는
//   SDK 정규화가 평범한 값으로 바꾼 것만 온다). 키 글도 값과 같은 글 규칙으로 지운다(URL · 질의를 키로 쓴 객체 — 리뷰 r5 재수정 · 시험 sn-4u).
//   예외는 콘솔 브레드크럼 인자(beforeBreadcrumb — 리뷰 r5 재수정 · 시험 sn-4t): 설치본 Replay는 이 콜백 뒤 · 녹화 콜백 앞에 객체 인자를 펼치고
//   JSON이 5000자를 넘으면 예쁜 JSON 글로 바꿔 5000자 + …에서 자른다. Error · 클래스 인스턴스를 그대로 두면 녹화 콜백은 글만 받아 키 규칙을 잃고
//   그 자르기가 userinfo를 걸쳤다. 그래서 인자는 SDK와 같은 내용의 평범한 사본으로 바꿔 지운다(Error = message · name · stack + 자기 열거 속성 ·
//   toJSON이 있으면 그 결과 · 전역 · DOM 노드 · 바이너리 값 = 이름 표지 · 배열 · 객체 · 인자 목록 = 자기 키 1000개 + SDK 표지 [MaxProperties ~] ·
//   인자 아래 7단부터의 객체 = [Filtered] — 리뷰 r5 최종 점검 G3 · G4 · 시험 sn-4x) — SDK가 자르는 것은 이미 지운 값뿐이다.
//   URL 자리(리뷰 r3 · r4): URL을 싣는 키(URL_KEYS)의 글은 꼴과 무관하게 첫 ? · # 앞까지만 남긴다 — 상대 · 질의만 값도, 그 키에 실린 URL이
//   아닌 글도 표지 없이 잘린다(키 이름만 본다). 절대 URL이면 userinfo도 뗀다(scrubUrl — sn-4n). 스택 프레임 filename · abs_path와 성능
//   span(op navigation.* · resource.*)의 description · data.previous도 URL 자리다(시험 sn-4g · sn-4i). Location 꼴 객체의 search · hash도 URL
//   키다(리뷰 r5 최종 점검 G1 · 시험 sn-4v).
//   쿠키 이름을 키로 쓴 값(__Host-jt_* · __Secure-jt_* · jt_* · CF_Authorization — 리뷰 r4 재수정 · sn-4q)도 자격 키처럼 키째 버린다.
//   글 규칙(scrubText — 아래 「글 · URL」 머리에 결합 방식 · 대가 · 알아보지 않는 꼴): 규칙 일곱을 모두 같은 원문에 대고 지울 자리(URL 꼬리 ·
//   userinfo)와 거를 자리(자격 값)를 모은 뒤 그 합을 한 번에 바꾼다(리뷰 r4 — 차례로 바꾸면 URL 꼬리가 자격 이름을 삼켜 값이 이름 없이 남았다 ·
//   시험 sn-4j · 생성 글 성질 sn-4l). 글 꼴 URL은 '에서 끝나지 않는다(r3 후속).
//   상한(TEXT_SCRUB_CAP — 남은 2차 시간 정규식의 주 스레드 비용 상한)은 정규식 입력과 출력을 둘 다 묶는다: 상한까지만 정규식에 넣고, 바꾼 뒤 몸도
//   상한에서 다시 자른다(출력 ≤ 상한 + 표지 · 두 번 돌려도 같다 — 시험 sn-4h · sn-4m). 자른 몸이 열린 절대 URL authority(마지막 scheme:// 뒤가
//   끝까지 authority 글자)로 끝나면 그 :// 바로 뒤에서 자른다 — userinfo는 값 뒤의 @로 알아보므로 상한 밖 @ 앞의 user 이름 · 비밀번호 머리가
//   남았다(리뷰 r5 F1 · 시험 sn-4r · 비밀 꼴마다 상한 경계 성질 sn-4s). 이 자르기는 규칙보다 먼저 돈다 — 거름 값 안의 URL은 규칙이 :// 를 값째
//   삼키면 다시 찾을 수 없다(리뷰 r5 최종 점검 G2 · 시험 sn-4w). 상한 뒤 꼬리를 잃는 자리 = SDK가 자르지 않는 글 — 예외 메시지 · extra ·
//   콘솔 브레드크럼 data.arguments(@sentry/core 11.23.0 integrations/console.js:52 — 인자 그대로).
// 기본 통합은 허용 목록으로만 받는다(selectIntegrations) — BrowserSession(DSN이 있으면 방문마다 세션 envelope)과 쓰는 곳 없는 것은 빼고,
//   판을 올려 새로 생긴 기본 통합도 이름이 목록에 없으면 빠진다(시험 sn-3h가 설치본 목록과 대조한다).

/** 이 사이트의 Sentry environment — identity-admin ENV와 같은 이름(C-3 · DSN은 prod 배포 빌드에만 들어간다 — D9) */
export const SENTRY_ENVIRONMENT = 'prod';

/** 스크럽 통합의 이름(replay 이벤트 처리기 — replay 이벤트에는 beforeSend가 돌지 않는다) */
export const SCRUB_INTEGRATION_NAME = 'JoshuaTechScrub';

const FILTERED = '[Filtered]';

/** 이보다 깊은 값은 지운다(실패 쪽으로 닫힘 — SDK 정규화 뒤 이벤트 깊이는 이보다 훨씬 얕다) */
const MAX_DEPTH = 32;

type HttpBodyTarget = 'incomingRequest' | 'outgoingRequest' | 'incomingResponse' | 'outgoingResponse';

/** v11 dataCollection 중 이 사이트가 정하는 값(@sentry/core 11.23.0 types/datacollection.d.ts) */
export interface SentryDataCollection {
  userInfo: boolean;
  cookies: boolean;
  httpHeaders: { request: { allow: string[] }; response: boolean };
  httpBodies: HttpBodyTarget[];
  urlQueryParams: boolean;
  stackFrameVariables: boolean;
  graphQL: { document: boolean; variables: boolean };
  genAI: { inputs: boolean; outputs: boolean };
  mcp: { inputs: boolean; outputs: boolean };
  databaseQueryData: boolean;
  queues: boolean;
}

/** Sentry.init에 넘기는 값(integrations는 instrumentation-client.ts가 더한다 · release는 래퍼가 빌드 값으로 넣는다) */
export interface SentryClientOptions {
  dsn: string;
  environment: string;
  tracesSampleRate: number;
  tracePropagationTargets: string[];
  replaysSessionSampleRate: number;
  replaysOnErrorSampleRate: number;
  sendClientReports: boolean;
  dataCollection: SentryDataCollection;
  beforeSend: typeof scrubEvent;
  beforeSendSpan: typeof scrubSpan;
  beforeBreadcrumb: typeof scrubBreadcrumb;
  beforeSendLog: typeof dropLog;
}

// ---------- 글 · URL ----------
//
// 결합(리뷰 r4 S1): 규칙 일곱(TEXT_RULES)이 모두 같은 원문(상한까지)에서 일치를 찾고 글자마다 표시한다 — 지움(URL 꼬리 · userinfo)이 거름(자격
//   값)보다 앞선다. 표시가 맞닿거나 겹쳐 이어진 글자 덩어리 하나는 거른 글자가 하나라도 있으면 [Filtered] 하나로, 지움만이면 빈 글로 바뀐다(URL
//   꼬리 안에 통째로 든 값은 그냥 사라진다 — https://h/cb?code=v → https://h/cb). 빈 값(code= · 이름: 뒤가 바로 끝)은 그 틈에 [Filtered]를 두고,
//   바로 앞 글자가 지움이면(URL 꼬리 안) 꼬리와 함께 사라진다. 그래서 한 규칙이 원문에서 표시한 자리는 다른 규칙이 무엇을 지우든 출력에 없거나
//   [Filtered]다 — URL 다음 자격(url='/a?y=1',x-csrf-token: v → url='/a [Filtered]) · 자격 다음 URL(Bearer v(/it's/p?q=1 →
//   Bearer [Filtered]'s/p) 어느 순서든(시험 sn-4j · 생성 글 성질 sn-4l). 한 규칙 안에서도 같다: 거름 규칙은 일치를 찾은 뒤 값 처음부터 다시
//   찾아, 앞 값이 삼킨 이름에서 시작하는 일치도 본다(Bearer v}.Basic w → Bearer [Filtered] [Filtered]). 바꾼 글은 바뀌지 않을 때까지(최대 MAX_TEXT_PASSES번) 같은 규칙에
//   다시 넣는다 — 지운 꼬리 양옆이 맞닿아 새로 생긴 꼴(경로 끝 낱말이 Bearer · 자격 이름인 URL의 꼬리를 지운 뒤 같은 줄의 값)도 거르고, 두 번
//   돌려도 같다(sn-4m).
// 대가: URL 꼬리는 ? · #부터 다음 공백 · " · < · > 앞까지라 그 안에 붙은 보통 글자(닫는 ' · 괄호 · 쉼표 · 자격 이름 · 낱말)도 함께 지운다
//   (fetch('https://x/a?b=1') failed → fetch('https://x/a failed). userinfo는 :// 뒤 첫 / · ? · # · 공백 · " · < · > 앞의 마지막 @까지라 그 사이의
//   @ 앞 글(따옴표로 닫힌 호스트 뒤 다른 글의 @ 포함)도 지운다. code= · state= 값은 & · # · ; · 공백 · " · ' · < · > 앞까지라 닫는 괄호도 함께
//   거른다((code=v) → (code=[Filtered]). 머리 줄 · 따옴표 친 쿠키 이름 키는 그 줄 끝까지 거른다(같은 줄 뒤 키 · 값 포함). Bearer · Basic 뒤
//   공백은 원문 그대로 둔다(r3까지는 공백 하나로 바꿨다). 상한에서 다시 자른 몸은 [Filtered] 가운데서 끝날 수 있다(…code=[Fil[Truncated]).
//   자른 몸이 열린 절대 URL authority로 끝나면 :// 뒤를 모두 잃는다 — 상한 밖 @ 앞의 userinfo와 함께 호스트 머리도(…see https://h.ex를 자른
//   몸 → …see https://[Truncated] · 질의를 지운 뒤 호스트가 몸 끝에 온 꼴 포함 — 리뷰 r5 F1).
// 알아보지 않는 꼴(설계상 — 시험 sn-4j · sn-4k · sn-4l 머리 · sn-4p · sn-4v): 영숫자 · _ 바로 뒤에 붙은 자격 머리 이름 · Bearer · Basic(\b가 없다 —
//   앞 낱말의 일부. URL 꼬리가 그 이름을 지우면 값이 이름 없이 남는다: /a?y=1xcookie: v → /a v) · 영숫자 · _ · - 바로 뒤의 code= · state=
//   (낱말의 일부 — status_code= · error-code=) · 퍼센트 인코딩 구분자 뒤(%26code=) · 이름이 code · state인 JSON · 객체 글 키({"code":"v"} — R1은
//   = 가 있어야 한다) · 이름이 code · state인 객체 속성의 값({ code: v } — 키째 버리는 이름은 자격 · 쿠키 이름 키뿐이다. HTTP 상태 code 같은 보통
//   값까지 잃지 않게) · 이름과 값을 : · = 아닌 것(탭 등)으로 가른 머리 · 배열 쌍(["x-csrf-token","v"]) · 이름을 감싼 따옴표가 역슬래시 따옴표(두 번
//   JSON.stringify한 {\"x-csrf-token\":…}) · 백틱 · HTML 개체(&quot;)이거나 이름 뒤 따옴표가 둘인 꼴 · 따옴표 없이 :로 가른 쿠키 이름(jt_session: v) ·
//   글자가 없는 scheme run(123://) · scheme 없는 // 꼴 URL의 userinfo(//user:pass@host — 절대 URL이 아니다 · 경로 규칙은 질의 · 조각만 지운다) ·
//   글 처음 · 공백 · " · ' · ( · < · > · = · , · [ · { 밖의 글자 뒤에서 시작하는 /path · ; 경로 매개변수(;jsessionid=…) · 앞에 URL이 없는 질의 ·
//   조각만의 글(console.log(location.search) · location.hash처럼 글로 넘긴 ?email=… · #… — code= · state= 값만 거른다. 키가 search · hash면 URL
//   자리다 — 리뷰 r5 최종 점검 G1) · 상한 뒤의 글.

// URL 글 꼴의 끝 = 공백 · " · < · >(WHATWG URL 직렬화가 경로 · 질의 · 조각에서 늘 퍼센트 인코딩하는 글자). '는 끝이 아니다 — http(s) 경로 · 조각은
//   '를 그대로 두므로(질의에서만 %27) '에서 끝내면 질의 · 조각이 남는다(리뷰 r3 후속 실측: Replay 성능 span description · 인라인 스크립트 프레임
//   filename).
// scheme은 scheme 글자(영숫자 · + · . · -) run의 머리에서만 시작한다(리뷰 r4 재수정 — look-behind 없이 앞 글자 하나를 먹는다: 글 처음이나 scheme
//   글자가 아닌 글자). \b로 시작하면 'a.a.a.…://'처럼 run 안의 시작 자리마다 run 끝까지 다시 훑어 2차 시간이 들었다(리뷰 r4 실측 — 상한 길이 글
//   하나에 rewriteMarked 한 번 약 12–15 ms · 지운 꼬리 양옆이 맞닿아 세 번 돌면 35–57 ms. 머리 고정 뒤 0.1–0.3 ms). run은 글자를 하나는 품어야
//   한다(글자가 없는 123://은 scheme이 아니다). 그래서 숫자 · _ 바로 뒤에 붙은 scheme도 알아본다(1https:// · x_https:// — sn-4o. run 머리가 앞
//   낱말 쪽에 있어도 scheme 몫으로 남길 뿐 지우는 자리는 같다).
/** 글 안의 절대 URL(scheme://…)의 질의 · 조각 — 지움 */
const ABSOLUTE_URL_TAIL = /(^|[^a-z0-9+.-])([0-9+.-]*[a-z][a-z0-9+.-]*:\/\/[^\s"<>?#]*)[?#][^\s"<>]*/gi;
/** 글 안의 절대 URL의 userinfo — :// 뒤 첫 / · ? · # (· 공백 · " · < · >) 앞의 마지막 @까지 지움(리뷰 r4 S6) */
const ABSOLUTE_URL_USERINFO = /(^|[^a-z0-9+.-])([0-9+.-]*[a-z][a-z0-9+.-]*:\/\/)[^\s"<>\/?#]*@/gi;
/**
 * 글 안의 경로(글 처음이나 공백 · " · ' · ( · < · > · = · , · [ · { 뒤의 /…)의 질의 · 조각 — 지움. 경로 몸은 다음 「구분자 + /」 앞에서 멈춘다(리뷰 r4
 * 재수정 — 거기가 다음 시작 자리다): '(/(/(/…'처럼 시작 자리가 많은 글에서 자리마다 끝까지 다시 훑던 2차 시간이 없고, 지우는 자리(경로 뒤 첫 ? · #부터
 * 다음 공백 · " · < · > 앞까지)는 몸이 구분자를 건너던 때와 같다(더 뒤 시작 자리에서 같은 ? · #에 닿는다).
 */
const PATH_URL_TAIL = /(^|[\s"'(<>=,[{])(\/(?:[^\s"'(<>=,[{?#]|['(=,[{](?!\/))*)[?#][^\s"<>]*/g;
/**
 * code · state 질의 꼴 값 — 거름. 앞 글자 = 글 처음이나 단어 글자(영숫자 · _) · - 아닌 글자 전부(컨트롤러 결정 R1 2026-12-21 — ? · & · ; · # ·
 * 공백에 더해 {"q":"code=…"} · (code=…) · /code=… · |code=… 같은 구두점 뒤). 낱말의 일부(status_code= · error-code= · postcode= · encode=)는 아니다.
 */
const AUTH_PARAMS = /(^|[^a-z0-9_-])(code|state)=[^&#;\s"'<>]*/gi;
/**
 * 쿠키 꼴 자격 — __Host-jt_* · __Secure-jt_* · 접두 없는 옛 이름 jt_* · CF_Authorization(앞 글자 조건 없음) — 거름. 이름 바로 뒤 =면 쿠키 쌍(값 =
 * ; · , · 공백 · " · ' · < · > 앞까지), 이름 뒤 따옴표 하나 + : · =면 JSON · 객체 글의 키(그 줄 끝까지 — 머리 줄과 같다 · 리뷰 r4 재수정 L1).
 * 둘을 한 정규식에 두어 이름 훑기를 한 번만 한다.
 */
const COOKIE_PAIRS = /((?:__Host-|__Secure-)?jt_[A-Za-z0-9_]+|CF_Authorization)(?:(=)[^;,\s"'<>]*|(["']\s*[:=]\s*)[^\r\n]*)/g;
/** Authorization 값 꼴(Bearer · Basic + 공백 + 값) — 값만 거름 */
const AUTH_SCHEMES = /\b(Bearer|Basic)(\s+)[^\s"'<>,;]+/gi;
/**
 * 자격 머리 줄 꼴 — 이름 뒤 : · =(앞뒤 공백)부터 그 줄 끝까지 거름(x-csrf-token = 브라우저 JS가 다루는 유일한 자격 값 · 리뷰 r3). 이름과 구분자
 * 사이에 따옴표 하나(" 또는 ')를 받는다 — JSON.stringify(headers) · 객체 글 {"x-csrf-token":"v"} · { 'cookie': 'v' }(리뷰 r4 S2).
 */
const CREDENTIAL_HEADER_LINES = /\b(cf-access-[a-z-]+|cookie|set-cookie|authorization|proxy-authorization|x-csrf-token)(["']?\s*[:=]\s*)[^\r\n]*/gi;

/** 글자 표시 — 지움이 거름보다 앞선다(값이 큰 쪽이 이긴다) */
const MARK_FILTER = 1;
const MARK_DELETE = 2;

interface TextRule {
  readonly pattern: RegExp;
  readonly mark: typeof MARK_FILTER | typeof MARK_DELETE;
  /** 일치 처음부터 남기는 길이(앞 글자 · 이름 · 구분자 · 경로) — 그 뒤부터 일치 끝까지가 표시 자리 */
  readonly kept: (match: RegExpExecArray) => number;
  /** 일치에 꼭 드는 글(없으면 규칙을 건너뛴다 — 결과는 같고, 절대 URL 규칙 둘의 scheme 훑기 비용을 URL 없는 글에서 없앤다) */
  readonly literal?: string;
  /** 정규식이 일치 앞 글자 하나를 먹는다(첫 묶음 = 글 처음이나 구분자 한 글자 — look-behind 대신) */
  readonly lead?: true;
}

/** 글 규칙 일곱(순서는 결과에 영향 없다 — 모두 같은 원문에서 표시한다) */
const TEXT_RULES: readonly TextRule[] = [
  { pattern: ABSOLUTE_URL_TAIL, mark: MARK_DELETE, kept: (match) => match[1].length + match[2].length, literal: '://', lead: true },
  { pattern: ABSOLUTE_URL_USERINFO, mark: MARK_DELETE, kept: (match) => match[1].length + match[2].length, literal: '://', lead: true },
  { pattern: PATH_URL_TAIL, mark: MARK_DELETE, kept: (match) => match[1].length + match[2].length, lead: true },
  { pattern: AUTH_PARAMS, mark: MARK_FILTER, kept: (match) => match[1].length + match[2].length + 1, lead: true },
  { pattern: COOKIE_PAIRS, mark: MARK_FILTER, kept: (match) => match[1].length + (match[2] ?? match[3] ?? '').length },
  { pattern: AUTH_SCHEMES, mark: MARK_FILTER, kept: (match) => match[1].length + match[2].length },
  { pattern: CREDENTIAL_HEADER_LINES, mark: MARK_FILTER, kept: (match) => match[1].length + match[2].length },
];

/** 바꾼 글을 다시 넣는 최대 횟수(보통 둘째 번에 바뀌지 않아 멈춘다) */
const MAX_TEXT_PASSES = 4;

/**
 * 정규식 스크럽에 넣는 글의 상한이자 출력 몸의 상한(UTF-16 단위 — 리뷰 r3 (e) · r4 S4). 위 정규식 몇은 구분자 없는 긴 글에서 시작 자리마다
 * 끝까지 훑고 되돌아가 2차 시간이 든다(실측 r3: 200 KB 적대 글 한 번에 9–18 s — r4 재수정이 scheme · 경로 몸 훑기를 1차로 바꾼 뒤에도 :// 반복 뒤
 * 꼬리 · jt_ 반복 쿠키 이름 · cf-access- 이름 · 거름 규칙이 값 처음부터 다시 찾기는 2차로 남는다). 이 스크럽은 콘솔 호출 ·
 * fetch · 클릭마다 주 스레드에서, 전송 감싸개에서 녹화 Custom 프레임마다 돈다. 그래서 상한을 넘는 글은 상한까지만 스크럽하고 꼬리는 버린 뒤
 * (내보내지 않는다) 고정 표지를 붙이고, 바꾼 뒤 몸이 상한을 넘으면(값보다 긴 [Filtered]) 다시 상한에서 잘라 표지를 붙인다 — 출력은 상한 +
 * 표지를 넘지 않는다. 자른 몸(이미 자른 글의 몸 포함)이 열린 절대 URL authority로 끝나면 그 :// 뒤도 버린다(closeOpenAuthority — 리뷰 r5 F1).
 * 표지로 끝나고 몸이 상한 이하인 글은 이미 자른 글로 본다(몸만 스크럽하고 표지를 한 번 붙인다 — 바꾼 글이 표지로 끝나도 그렇게 다룬다): 같은 값이
 * 두 번 지나는 자리 — 콘솔 브레드크럼 data.arguments(beforeBreadcrumb 뒤 beforeSend) · 녹화 Custom 프레임(콜백 뒤 전송 감싸개) — 에서 표지가
 * 다시 잘려 겹치지 않고, scrubText(scrubText(x)) = scrubText(x)다.
 * 값 5120(5 KiB)은 설치본 SDK가 이 경로들에서 남기는 가장 긴 글(5001자) 이상이다 — SDK가 자른 글을 상한이 다시 자르지 않는다는 뜻이고 안전
 * 근거는 아니다. @sentry/replay 11.23.0의 콘솔 인자 자르기(5000자 + '…' — build/npm/esm/index.js:19 CONSOLE_ARG_MAX_SIZE · :4781–4790)는
 * beforeBreadcrumb 뒤 · 녹화 콜백 앞에 일어나고 표지 [Truncated]가 없어 열린 authority 자르기도 돌지 않는다. 그래서 그 인자는 beforeBreadcrumb가
 * 미리 지운 값이어야 한다(글은 여기서 · 객체는 평범한 사본으로 — scrubBreadcrumb · 리뷰 r5 재수정). @sentry/core 11.23.0 브레드크럼 message
 * 2048자 + '...'(scope.js:341)도 beforeBreadcrumb 뒤라 이미 지운 글을 자른다. SDK가 자르지 않는 값 — 예외 메시지 · extra(v11 기본 maxValueLength
 * 없음) · 콘솔 브레드크럼 data.arguments(integrations/console.js:52 — 인자 그대로) — 은 5120자를 넘으면 여기서 꼬리를 잃는다(드묾).
 * 실측 r3(이 PC · node 24): 200 KB 적대 글 한 번 = 정규식 하나당 약 10 ms(상한 8192면 약 40 ms · 상한 없으면 9–18 s) — 시험은 시간을 단언하지 않는다.
 * 실측 r4 재수정(같은 PC · node 24.11.1 — 지운 꼬리 양옆이 맞닿아 rewriteMarked가 세 번 도는 상한 길이 적대 글 · 15번 중 최소): 'a.' · 'a-' run 안
 * :// = 0.1 ms(머리 고정 전 35 ms — 리뷰 r4 측정 중앙값 57 ms) · '(/' · '=/' · '{/' · "'/" 경로 run = 0.1–0.2 ms(몸 멈춤 전 12–20 ms) · 'a://' 반복 = 약 9 ms ·
 * 'jt_' 반복 = 약 8 ms · '(code=' · 'cookie:' 반복 = 약 2 ms — node 최솟값이다(방문자 브라우저 값이 아니고, 이 값이 r3과 같다는 뜻도 아니다). 재 본
 * 꼴 가운데 가장 나쁜 것은 'a://' · 'jt_' 반복(맞닿아 세 번 돈다)이다 — 같은 글을 한 번만 돌리면 그 약 1/3.
 * 방문자 런타임(헤드리스 Chromium 159 · 같은 PC · 같은 꼴 · 101번): r4 최종 점검 = 'jt_' 반복 p50 약 14–22 ms · p95 약 31 ms까지 · 최대 약 39 ms ·
 * 'a://' 반복 p50 약 14 ms · p95 약 21 ms / r5(열린 authority 자르기를 더한 뒤 — r4 끝 모듈과 같은 자리에서 두 번 잼): 'jt_' 반복 p50 약 11–12 ms ·
 * p95 약 19–21 ms · 최대 약 25–30 ms(표지로 끝나는 같은 꼴 p50 약 12–15 ms · p95 약 25 ms) · 'a://' 반복 p50 약 7 ms · p95 약 10–13 ms — r4 끝 모듈과
 * 차이 없음(되풀이 횟수도 같다 · 날마다 PC 부하에 따라 두 배쯤 오간다).
 * 열린 authority 자르기는 1차 시간이다(상한 길이 적대 몸 한 번 = node p50 10 µs · 최대 약 0.1 ms — 한 호출에 많아야 다섯 번). ://가 없는 글은
 * 절대 URL 규칙 둘을 건너뛴다.
 */
export const TEXT_SCRUB_CAP = 5120;

/** 상한에서 자른 글 끝에 붙는 고정 표지(스크럽 규칙에 걸리지 않는다) */
export const TRUNCATION_MARKER = '[Truncated]';

/** 절대 URL 값 처음의 userinfo — scheme:// 뒤 첫 / · ? · # 앞의 마지막 @까지(리뷰 r4 S6 — mailto: · 경로 뒤 @ · 상대 값은 그대로) */
const URL_USERINFO = /^([a-z][a-z0-9+.-]*:\/\/)[^\/?#]*@/i;

/**
 * URL 값의 userinfo · 질의 · 조각을 지운다 — 절대 URL이면 userinfo를 떼고, 첫 ? 또는 # 앞까지(없으면 그대로). 값 처음의 URL만 본다
 * (srcset 둘째 뒤 후보의 userinfo는 보지 않는다). ; 경로 매개변수는 지우지 않는다(한계).
 */
export function scrubUrl(url: string): string {
  const bare = url.replace(URL_USERINFO, '$1');
  const cut = bare.search(/[?#]/);
  return cut === -1 ? bare : bare.slice(0, cut);
}

/** 상한까지 — 상한 자리가 서로게이트 쌍의 앞쪽이면 그 앞에서 자른다 */
function capHead(text: string): string {
  if (text.length <= TEXT_SCRUB_CAP) return text;
  const last = text.charCodeAt(TEXT_SCRUB_CAP - 1);
  return text.slice(0, last >= 0xd800 && last <= 0xdbff ? TEXT_SCRUB_CAP - 1 : TEXT_SCRUB_CAP);
}

/** 절대 URL authority를 닫는 글자 — userinfo 규칙(ABSOLUTE_URL_USERINFO)의 [^\s"<>\/?#]와 같은 무리 */
const AUTHORITY_STOP = /[\s"<>\/?#]/;

/** ASCII 글자(scheme run이 하나는 품어야 하는 글자) */
const isAsciiLetter = (code: number): boolean => (code >= 0x41 && code <= 0x5a) || (code >= 0x61 && code <= 0x7a);

/** 글자 밖의 scheme 글자(숫자 · + · - · .) */
const isSchemeMark = (code: number): boolean => (code >= 0x30 && code <= 0x39) || code === 0x2b || code === 0x2d || code === 0x2e;

/**
 * 자른 몸이 열린 절대 URL authority 안에서 끝나면 그 :// 바로 뒤에서 자른다(리뷰 r5 F1 — 호스트 머리도 함께 잃는다). userinfo 규칙은 값 뒤의
 * @로 userinfo를 알아보므로 상한 밖의 @는 볼 수 없다 — :// 는 상한 안 · 마지막 @는 상한 밖이면 user 이름과 비밀번호 머리가 표지 앞에 남았다
 * (다른 규칙은 이름 · 표지가 값 앞에 온다). 열림 = 몸의 마지막 :// 뒤가 끝까지 authority 글자(위 무리 밖 — @ 포함)이고 그 앞 scheme 글자 run이
 * 글자를 품는다(절대 URL 규칙의 scheme과 같다 — run 머리는 글 처음이나 scheme 글자 아닌 글자 뒤). 앞 URL의 authority는 뒤 :// 의 / 에서 닫히므로
 * 마지막 :// 만 본다. 1차 시간: lastIndexOf 한 번 · 꼬리의 닫는 글자 찾기 한 번 · scheme 글자 거꾸로 걷기 한 번(자리마다 다시 도는 정규식 0).
 */
function closeOpenAuthority(body: string): string {
  const at = body.lastIndexOf('://');
  const after = at + 3;
  if (at === -1 || after === body.length || AUTHORITY_STOP.test(body.slice(after))) return body;
  for (let i = at - 1; i >= 0; i -= 1) {
    const code = body.charCodeAt(i);
    if (isAsciiLetter(code)) return body.slice(0, after);
    if (!isSchemeMark(code)) break;
  }
  return body;
}

/** 한 번: 규칙마다 같은 글에서 표시를 모으고 그 합을 바꾼다(위 「결합」). 표시가 없으면 같은 글을 돌려준다 */
function rewriteMarked(text: string): string {
  const n = text.length;
  let marks: Uint8Array | null = null;
  let empties: Uint8Array | null = null;
  for (const rule of TEXT_RULES) {
    if (rule.literal !== undefined && !text.includes(rule.literal)) continue;
    const pattern = rule.pattern;
    pattern.lastIndex = 0;
    for (let match = pattern.exec(text); match !== null; match = pattern.exec(text)) {
      if (match[0].length === 0) {
        pattern.lastIndex += 1;
        continue;
      }
      const end = match.index + match[0].length;
      const start = match.index + rule.kept(match);
      if (start === end) {
        if (empties === null) empties = new Uint8Array(n + 1);
        empties[start] = 1;
        continue;
      }
      if (marks === null) marks = new Uint8Array(n);
      for (let i = start; i < end; i += 1) if (marks[i] < rule.mark) marks[i] = rule.mark;
      // 거름 규칙은 값 처음부터 다시 찾는다 — 값 안에서 시작해 값 뒤로 이어지는 같은 규칙의 일치(Bearer v}.Basic w의 w · 머리 줄 값 끝의
      //   이름: 뒤 다음 줄 값)를 놓치지 않는다(겹치는 일치 — 생성 글 성질 sn-4l이 찾은 틈). 지움 규칙의 안쪽 일치는 같은 끝에서 멈추므로 잇는다.
      //   앞 글자를 먹는 지움 규칙은 일치의 마지막 글자부터 잇는다 — userinfo 일치는 @로 끝나고 그 @가 바로 뒤 URL scheme의 앞 글자다
      //   (https://a@http://b@… — URL 꼬리 · 경로 일치는 공백 · " · < · > 앞에서 끝나므로 결과가 같다).
      if (rule.mark === MARK_FILTER) pattern.lastIndex = Math.max(start, match.index + 1);
      else if (rule.lead === true) pattern.lastIndex = Math.max(end - 1, match.index + 1);
    }
  }
  if (marks === null && empties === null) return text;
  const parts: string[] = [];
  let keptFrom = 0;
  let inRun = false;
  let filtered = false;
  for (let i = 0; i <= n; i += 1) {
    // 틈 i의 빈 값 — 바로 앞 글자가 지움이면 꼬리와 함께 사라진다
    if (empties !== null && empties[i] === 1 && !(i > 0 && marks !== null && marks[i - 1] === MARK_DELETE)) {
      if (!inRun) parts.push(text.slice(keptFrom, i));
      inRun = true;
      filtered = true;
    }
    if (i === n) break;
    const mark = marks === null ? 0 : marks[i];
    if (mark !== 0) {
      if (!inRun) parts.push(text.slice(keptFrom, i));
      inRun = true;
      if (mark === MARK_FILTER) filtered = true;
    } else if (inRun) {
      if (filtered) parts.push(FILTERED);
      inRun = false;
      filtered = false;
      keptFrom = i;
    }
  }
  if (!inRun) parts.push(text.slice(keptFrom));
  else if (filtered) parts.push(FILTERED);
  return parts.join('');
}

/**
 * 글 안의 URL userinfo · 질의 · 조각과 자격 꼴 값을 지운다(질의 없는 URL · 경로는 그대로 · 결합 방식은 위 「결합」). 상한(TEXT_SCRUB_CAP)을
 * 넘는 글은 앞 상한까지만 스크럽하고, 바꾼 몸이 상한을 넘으면 다시 자른 뒤 표지를 붙인다(출력 ≤ 상한 + 표지). 표지로 끝나고 몸이 상한
 * 이하인 글은 이미 자른 글이다(몸만 스크럽 · 표지 한 번 — 바꾼 글이 표지로 끝나도 그렇게 다룬다). 상한을 걸친 값: 이름 · 표지가 값 앞에 오는
 * 꼴(질의 · 조각 · 머리 줄 · 쿠키 · Bearer · Basic · code= · state=)은 머리 쪽이 그 이름 · 표지로 지워지고 꼬리는 버려진다. 값 뒤의 @로 알아보는
 * userinfo는 상한 밖 @를 볼 수 없으므로, 자른 몸이 열린 절대 URL authority로 끝나면 그 :// 바로 뒤에서 자른다(closeOpenAuthority — 호스트
 * 머리도 잃는다 · 규칙보다 먼저 한 번(거름 값이 :// 를 삼키기 전 — sn-4w) · 바꾼 뒤 몸 끝에 생긴 열린 authority도 자른다 · 시험 sn-4r · sn-4s).
 */
export function scrubText(text: string): string {
  let body = text;
  let cut = false;
  // 자른 몸의 열린 authority는 규칙에 넣기 전에 자른다 — 안전 단계다(루프 안 자르기로 대신할 수 없다 · 리뷰 r5 최종 점검 G2): 거름 값(Bearer ·
  //   Basic · code= · state= · 쿠키 쌍)은 , ; ' & 같은 authority 안 글자에서 멈추므로, 값이 열린 authority를 품으면 규칙이 그 머리를 :// 와 함께
  //   [Filtered]로 바꾸고 멈춘 글자 뒤 userinfo는 그대로 둔다. 그러면 루프 안 자르기는 :// 를 찾지 못해 상한 밖 @ 앞의 userinfo가 표지 앞에
  //   남는다(see Bearer https://QJZ,VWY[Truncated] → see Bearer [Filtered],VWY[Truncated] — 두 경로 모두 · 시험 sn-4w). 루프 안 자르기는 바꾼
  //   뒤 몸 끝에 새로 열린 authority(질의를 지워 호스트가 몸 끝에 온 꼴 · 둘째 패스가 연 꼴 — sn-4r) 몫이다.
  if (text.endsWith(TRUNCATION_MARKER) && text.length - TRUNCATION_MARKER.length <= TEXT_SCRUB_CAP) {
    body = closeOpenAuthority(text.slice(0, text.length - TRUNCATION_MARKER.length));
    cut = true;
  } else if (text.length > TEXT_SCRUB_CAP) {
    body = closeOpenAuthority(capHead(text));
    cut = true;
  }
  for (let pass = 0; pass < MAX_TEXT_PASSES; pass += 1) {
    let next = rewriteMarked(body);
    if (next.length > TEXT_SCRUB_CAP) {
      next = capHead(next);
      cut = true;
    } else if (!cut && next.endsWith(TRUNCATION_MARKER)) {
      // 바꾼 글이 표지로 끝나면(표지 뒤 질의를 지운 글) 다음 호출이 이미 자른 글로 읽는다 — 지금 그렇게 다룬다(두 번 = 한 번)
      next = next.slice(0, next.length - TRUNCATION_MARKER.length);
      cut = true;
    }
    // 자른 몸은 열린 authority로 끝나지 않는다 — 바꾼 뒤 생긴 것(질의를 지워 호스트가 몸 끝)도 자른다(두 번 = 한 번)
    if (cut) next = closeOpenAuthority(next);
    if (next === body) break;
    body = next;
  }
  return cut ? `${body}${TRUNCATION_MARKER}` : body;
}

// ---------- 깊은 스크럽 ----------

/** 값째 버리는 키(대소문자 무시 — http.request.header. · http.response.header. 접두는 떼고 본다) */
const SENSITIVE_KEYS = new Set([
  'cookie',
  'cookies',
  'set-cookie',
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
  // BFF CSRF 머리(브라우저 JS가 다루는 유일한 자격 값 — src/lib/bff/constants.ts CSRF_HEADER · 리뷰 r3)
  'x-csrf-token',
]);

/** 쿠키 이름을 키로 쓴 값(소문자 비교 — __Host-jt_* · __Secure-jt_* · 접두 없는 jt_* · 리뷰 r4 재수정 L1 · CF_Authorization은 위 목록) */
const COOKIE_NAME_KEY = /^(?:__host-|__secure-)?jt_/;

function isSensitiveKey(key: string): boolean {
  const name = key.toLowerCase().replace(/^http\.(?:request|response)\.header\./, '');
  return SENSITIVE_KEYS.has(name) || name.startsWith('cf-access-') || COOKIE_NAME_KEY.test(name);
}

/**
 * URL을 싣는 키(대소문자 무시 — 리뷰 r3 (b)): 이 키의 글은 꼴과 무관하게 첫 ? · # 앞까지만 남긴다(슬래시 없는 상대 경로 · 질의만 · 조각만도 —
 * 표지 없이 자르고, 키 이름만 보므로 그 키에 실린 URL이 아닌 글도 첫 ? · # 뒤를 잃는다). 절대 URL이면 userinfo도 뗀다(scrubUrl — 리뷰 r4 S6).
 * SDK가 URL을 넣는 자리 — 브레드크럼 data.url(fetch · xhr) · data.from · data.to(navigation — @sentry/browser 11.23.0 breadcrumbs.js:96 ·
 * :135 · :146 · :184) · replay_event urls · span 속성 url.full · url.path · http.url(@sentry/core 11.23.0 fetch.js getFetchSpanAttributes) ·
 * 스택 프레임 filename · abs_path(인라인 스크립트면 문서 URL — 리뷰 r3 후속) — 와 콘솔 객체의 href · src · search · hash(리뷰 r5 최종 점검 G1 —
 * Location 객체를 통째로 넘기면 자기 열거 접근자 search · hash에 페이지 질의(?…) · 조각(#…)이 실린다. 이 둘은 값이 ? · #로 시작하므로 빈 값이
 * 되고, ? · # 없는 값 — 검색어 · 내용 해시 — 은 그대로다. 시험 sn-4v). 성능 span의 description · data.previous는 아래 URL_SPAN_OP 문맥에서만
 * URL이다. 그 밖 키의 글(message · name · description 등)은 글 꼴 규칙(scrubText)만 받는다 — 글로 넘긴 location.search는 아래 한계다.
 */
const URL_KEYS = new Set(['url', 'urls', 'from', 'to', 'href', 'src', 'search', 'hash', 'url.full', 'url.path', 'http.url', 'filename', 'abs_path']);

const isUrlKey = (key: string): boolean => URL_KEYS.has(key.toLowerCase());

/**
 * description이 URL인 성능 span의 op(리뷰 r3 후속): Replay 녹화 Custom 프레임 performanceSpan의 payload(@sentry/replay 11.23.0
 * createPerformanceSpans — description = 항목 이름 · build/npm/esm/index.js:4934–4952)에서 navigation.<type>(문서 URL — :3901–3923) ·
 * navigation.push(이동한 URL · data.previous = 이전 URL — :4954–4964) · resource.<initiator>(자원 URL — :3924–3939 · fetch · xhr = :5036–5051).
 * 같은 꼴의 트랜잭션 span(op resource.* · description = 자원 URL)에도 닿는다. paint · web-vital · memory · 점 없는 navigation의 description은
 * URL이 아니라 글 규칙만 받는다.
 */
const URL_SPAN_OP = /^(?:navigation|resource)\./i;

/** 이 객체가 description(과 data.previous)이 URL인 성능 span payload인가 */
const isUrlSpan = (value: Record<string, unknown>): boolean => typeof value.op === 'string' && URL_SPAN_OP.test(value.op);

const NO_KEYS: ReadonlySet<string> = new Set();
/** URL 성능 span의 data 아래에서 URL인 키 */
const URL_SPAN_DATA_KEYS: ReadonlySet<string> = new Set(['previous']);

function isPlainObject(value: unknown): value is Record<string, unknown> {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) return false;
  const proto: unknown = Object.getPrototypeOf(value);
  return proto === Object.prototype || proto === null;
}

const hasOwn = (object: object, key: PropertyKey): boolean => Object.prototype.hasOwnProperty.call(object, key);

/**
 * 콘솔 인자 사본의 깊이(인자 = 0단 — 리뷰 r5 재수정): 이 단부터의 객체는 [Filtered]. 설치본 SDK가 콘솔 인자를 펼치는 가장 깊은 자리와 같다 —
 * @sentry/replay 11.23.0 normalizeConsoleBreadcrumb의 normalize(arg, 7)(build/npm/esm/index.js:4787)과 녹화 Custom 프레임의 normalize(breadcrumb,
 * 10, 1e3)(:3455 — 브레드크럼 · data · arguments 아래 7단)은 7단의 객체를 펼치지 않고 [Object] 같은 이름만 둔다. 그래서 보이는 내용은 같고,
 * 큰 객체 그래프(컴포넌트 인스턴스 · 상태 저장소)를 훑는 자리는 SDK 자신의 정규화가 훑는 자리를 넘지 않는다(같은 객체는 한 번만 — seen).
 * 실측(리뷰 r5 재수정 · node 24.11.1 · 중앙값 — 방문자 브라우저 값이 아니다): 클래스 인스턴스 나무(7단 안 5,461개) 약 0.4–0.5 ms(같은 인자에
 * SDK normalize(arg, 7) 약 0.26 ms) · 5 KB 메시지 Error 약 0.2–0.4 ms. 키 글 스크럽은 짧은 키 하나 약 0.13 µs · 질의 든 URL 키 약 2 µs다
 * (beforeSend 100 브레드크럼 이벤트 약 0.2 → 0.4 ms · 녹화 300 프레임 전송 감싸개 약 1.5–1.8 → 1.8–2.0 ms).
 * 한 단의 너비는 MAX_BREADTH까지이고 바이너리 값은 원소를 훑지 않는다(리뷰 r5 최종 점검 G3 · G4 — 실측 r6 · 같은 PC · node 중앙값 · r5 끝 →
 * 지금): Uint8Array(100,000) 약 37 → 0.04 ms(같은 인자에 SDK normalize(arg, 7) 약 14 ms) · 키 10만 개 객체 약 106 → 19 ms(대부분 Object.keys ·
 * SDK 약 39 ms) · 숫자 10만 개 배열 약 1.3 → 0.07 ms · length 1e7 희소 배열 = 사전 꼴 약 543 → 0.07 ms · 빈 칸 저장소 꼴(new Array(1e7)) 약
 * 213 → 18 ms(자기 키 찾기가 저장소를 훑는다 — SDK 약 17 ms) · 1000키 객체는 값을 키마다 읽어 약 0.72 → 0.80 ms. length가 큰 희소 배열의
 * 남는 비용은 SDK 몫이다 — Replay가 정규화한 인자를 JSON으로 바꿀 때 length만큼 든다(length 1e7 약 1.3 s · 이 갈고리가 없어도 같다).
 */
const CONSOLE_ARG_DEPTH = 7;

/** 콘솔 인자의 깊이(MAX_DEPTH 셈 — 브레드크럼 0 · data 1 · arguments 2 · 인자 3) */
const CONSOLE_ARG_ROOT = 3;

/**
 * 콘솔 인자 사본의 너비(리뷰 r5 최종 점검 G4): 배열 · 객체 하나(인자 목록 포함)에 자기 항목을 이만큼 옮긴 뒤 다음 자기 키 자리에 MAX_PROPERTIES를
 * 두고 멈춘다. 설치본 SDK가 그 자리에 쓰는 너비 · 표지와 같다 — @sentry/core 11.23.0 이벤트 정규화 기본 normalizeMaxBreadth 1e3
 * (utils/prepareEvent.js:33 — 브레드크럼 data) · @sentry/replay 11.23.0 녹화 Custom 프레임 normalize(breadcrumb, 10, 1e3)(build/npm/esm/index.js:3455)
 * · 표지 = normalize의 "[MaxProperties ~]"(utils/normalize.js:88 — 넘친 첫 자기 키 자리). 그래서 SDK가 사본을 다시 정규화해도 같은 자리 · 같은 글이고
 * (시험 sn-4x), 큰 배열 · 객체를 SDK가 자르기 전에 통째로 옮기지 않는다. Replay 콘솔 정규화 normalize(arg, 7)에는 너비가 없어, 1000개를 넘는
 * 인자는 녹화에서 JSON 길이에 따라 글(예쁜 JSON 5000자 — 앞 1000개 안)이 되던 것이 1000개 + 표지 객체가 될 수 있다(둘 다 이미 지운 값).
 * 콘솔 밖(이벤트 · span · 녹화 프레임)은 자르지 않는다 — SDK가 이미 같은 너비로 정규화했거나 SDK가 만든 값(replay_event urls · error_ids 등)이다.
 */
const MAX_BREADTH = 1000;

/** 너비를 넘친 자리의 표지(SDK normalize와 같은 글) */
const MAX_PROPERTIES = '[MaxProperties ~]';

/** 생성자 이름(프로토타입의 constructor.name — 없으면 fallback) */
function constructorName(value: object, fallback: string): string {
  const maker: unknown = (Object.getPrototypeOf(value) as { constructor?: unknown } | null)?.constructor;
  return typeof maker === 'function' && maker.name !== '' ? maker.name : fallback;
}

/** 바이너리 값(ArrayBuffer · SharedArrayBuffer · DataView · 형식 배열과 그 하위 클래스) — 글이 아니라 바이트다 */
const isBinary = (value: object): boolean =>
  ArrayBuffer.isView(value) || value instanceof ArrayBuffer || (typeof SharedArrayBuffer === 'function' && value instanceof SharedArrayBuffer);

/**
 * 이름 표지로 두는 콘솔 인자(SDK normalize의 [Window] · [HTMLElement: …] · 깊이 끝의 [Uint8Array]와 같은 꼴) — 전역 객체(웹 저장소 · 문서 전체)와
 * DOM 노드(React 내부 속성이 컴포넌트 나무 전체를 잇는다)는 속성을 훑지 않는다. 바이너리 값은 원소를 훑지 않는다(리뷰 r5 최종 점검 G3 — 글이 없어
 * 잃는 것이 없고, Uint8Array(100,000)를 원소마다 옮기면 콘솔 호출 하나에 수십 ms였다). 아니면 null
 */
function standIn(value: object): string | null {
  if (value === globalThis) return '[Window]';
  if (isBinary(value)) return `[${constructorName(value, 'ArrayBuffer')}]`;
  if (typeof Node !== 'function' || !(value instanceof Node)) return null;
  const name = constructorName(value, 'Node');
  return /^HTML\w*Element$/.test(name) ? `[HTMLElement: ${name}]` : `[${name}]`;
}

/** toJSON이 있으면 그 결과(SDK normalize와 같다 — Date · URL 등). 없거나 던지면 null(그때는 SDK처럼 자기 속성을 훑는다) */
function callToJSON(value: object): { value: unknown } | null {
  const toJSON: unknown = (value as { toJSON?: unknown }).toJSON;
  if (typeof toJSON !== 'function') return null;
  try {
    return { value: toJSON.call(value) as unknown };
  } catch {
    return null;
  }
}

/**
 * 배열 사본을 list에 채운다 — 자기 인덱스만 오름차순으로(빈 칸은 빈 칸 — JSON null · 사본 length는 마지막으로 채운 자리 + 1 · SDK normalize와
 * 같다. 인덱스 밖 자기 속성은 JSON이 버리므로 옮기지 않는다). limited(콘솔 인자 몫)면 MAX_BREADTH개를 옮긴 뒤 다음 자기 인덱스에
 * MAX_PROPERTIES를 두고 멈춘다. 앞에서부터 인덱스를 걷다가 빈 칸이 MAX_BREADTH개에 닿으면 남은 자기 인덱스는 Object.keys(인덱스 키가 오름차순으로
 * 먼저 온다)로 찾는다 — 빽빽한 배열은 한도까지만, 희소 배열은 length가 아니라 자기 인덱스 수만큼 걷는다(리뷰 r5 최종 점검 G4 — length 1e7 희소
 * 배열을 빽빽하게 옮기던 for…of 대신).
 */
function fillArray(list: unknown[], source: readonly unknown[], limited: boolean, visit: (item: unknown) => unknown): void {
  let kept = 0;
  /** 인덱스 하나를 옮긴다 — 너비를 다 채웠으면 표지를 두고 false(멈춤) */
  const take = (index: number): boolean => {
    if (limited && kept >= MAX_BREADTH) {
      list[index] = MAX_PROPERTIES;
      return false;
    }
    list[index] = visit(source[index]);
    kept += 1;
    return true;
  };
  let index = 0;
  for (; index < source.length && index - kept < MAX_BREADTH; index += 1) if (hasOwn(source, index) && !take(index)) return;
  if (index >= source.length) return;
  for (const key of Object.keys(source)) {
    const at = Number(key);
    // 정규 인덱스 글(앞 0 · 지수 꼴이 아닌 것)만 — 인덱스 밖 키(note · 1e9)는 건너뛴다
    if (at >= index && String(at) === key && !take(at)) return;
  }
}

/**
 * 글은 scrubText(URL 자리면 scrubUrl 먼저) · 평범한 객체 · 배열은 복사하며 내려간다(자격 키는 버리고, 그 밖 키 글도 scrubText — 지운 키가 앞
 * 키와 같아지면 앞 값만 남긴다 · 순환은 같은 복사본 · 배열은 자기 인덱스만 옮기고 URL 자리 여부를 물려받는다 — urls) · 그 밖은 그대로. URL 자리 =
 * URL 키 · urlKeys(부모가 정한 이 객체의 URL 키) · URL 성능 span의 description. 콘솔 인자 몫(argDepth ≥ 0 — 인자 아래 단 수 · scrubBreadcrumb)은
 * 평범하지 않은 값도 바꾼다: 전역 · DOM 노드 · 바이너리 값 = 이름 표지 · toJSON이 있으면 그 결과 · Error = message · name · stack + 자기 열거 속성 ·
 * 그 밖 = 자기 열거 속성(SDK normalize와 같은 내용) — 사본에는 toJSON 함수를 두지 않는다(SDK가 사본에서 다시 불러 원래 값을 낼 수 있다). 콘솔 인자
 * 몫의 배열 · 객체는 MAX_BREADTH개 뒤 표지(버린 자격 키 · 겹친 키는 세지 않는다)이고, 인자 아래 CONSOLE_ARG_DEPTH단부터의 객체는 [Filtered].
 */
function scrubDeep(value: unknown, seen: WeakMap<object, unknown>, depth: number, urlValued: boolean, urlKeys: ReadonlySet<string>, argDepth: number): unknown {
  if (typeof value === 'string') return scrubText(urlValued ? scrubUrl(value) : value);
  if (typeof value !== 'object' || value === null) return value;
  const known = seen.get(value);
  if (known !== undefined) return known;
  const inArgument = argDepth >= 0;
  const plain = Array.isArray(value) || isPlainObject(value);
  if (!plain && !inArgument) return value;
  if (depth >= MAX_DEPTH || argDepth >= CONSOLE_ARG_DEPTH) return FILTERED;
  const below = inArgument ? argDepth + 1 : -1;
  let source: object = value;
  if (inArgument) {
    const label = standIn(value);
    if (label !== null) return label;
    const json = callToJSON(value);
    if (json !== null) {
      const out = scrubDeep(json.value, seen, depth + 1, urlValued, NO_KEYS, below);
      seen.set(value, out);
      return out;
    }
    // Error의 message · name · stack은 자기 열거 속성이 아니라 따로 둔다(SDK convertToPlainObject와 같다 — 자기 열거 속성이 같은 이름이면 그것이 이긴다)
    if (!plain) source = value instanceof Error ? { message: value.message, name: value.name, stack: value.stack, ...(value as object) } : value;
  }
  if (Array.isArray(source)) {
    const list: unknown[] = [];
    seen.set(value, list);
    fillArray(list, source, inArgument, (item) => scrubDeep(item, seen, depth + 1, urlValued, NO_KEYS, below));
    return list;
  }
  const record = source as Record<string, unknown>;
  const copy: Record<string, unknown> = {};
  seen.set(value, copy);
  const urlSpan = isUrlSpan(record);
  let kept = 0;
  // 값은 옮길 키에서만 읽는다 — 자격 키 · 겹친 키 · 너비를 넘친 키의 getter는 부르지 않는다
  for (const key of Object.keys(record)) {
    if (isSensitiveKey(key)) continue;
    const outKey = scrubText(key);
    if (hasOwn(copy, outKey)) continue;
    if (inArgument && kept >= MAX_BREADTH) {
      copy[outKey] = MAX_PROPERTIES;
      break;
    }
    const entry = record[key];
    if (inArgument && key === 'toJSON' && typeof entry === 'function') continue;
    const name = key.toLowerCase();
    const urlKey = isUrlKey(key) || urlKeys.has(name) || (urlSpan && name === 'description');
    copy[outKey] = scrubDeep(entry, seen, depth + 1, urlKey, urlSpan && name === 'data' ? URL_SPAN_DATA_KEYS : NO_KEYS, below);
    kept += 1;
  }
  return copy;
}

const scrubCopy = <T>(value: T): T => scrubDeep(value, new WeakMap(), 0, false, NO_KEYS, -1) as T;

/** 콘솔 브레드크럼(category console — Replay normalizeBreadcrumb와 같은 조건)의 data.arguments 배열 · 아니면 null */
function consoleArguments(breadcrumb: object): unknown[] | null {
  if (!isPlainObject(breadcrumb) || breadcrumb.category !== 'console' || !isPlainObject(breadcrumb.data)) return null;
  const args = breadcrumb.data.arguments;
  return Array.isArray(args) ? args : null;
}

/** 이벤트의 request = url(질의 · 조각 0) · method · headers(User-Agent만)만 */
function scrubRequest(request: Record<string, unknown>): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  if (typeof request.url === 'string') out.url = scrubUrl(request.url);
  if (typeof request.method === 'string') out.method = request.method;
  if (isPlainObject(request.headers)) {
    const kept = Object.entries(request.headers).filter(([name]) => name.toLowerCase() === 'user-agent');
    if (kept.length > 0) out.headers = Object.fromEntries(kept);
  }
  return out;
}

// ---------- SDK 처리기 ----------

/** 오류 · replay · (static) 트랜잭션 이벤트 — beforeSend · 스크럽 통합 processEvent */
export function scrubEvent<T extends object>(event: T): T {
  const copy = scrubCopy(event) as Record<string, unknown>;
  delete copy.user;
  if (isPlainObject(copy.request)) copy.request = scrubRequest(copy.request);
  return copy as T;
}

/**
 * 브레드크럼 — beforeBreadcrumb(navigation from · to · fetch · xhr url · console 글 · 인자). 콘솔 브레드크럼의 data.arguments는 인자마다 평범한
 * 스크럽 사본으로 바꾼다(리뷰 r5 재수정 — 시험 sn-4t): @sentry/core 11.23.0은 이 콜백의 결과로 beforeAddBreadcrumb를 내고(breadcrumbs.js:28–30),
 * @sentry/replay 11.23.0은 그 갈고리에서 객체 인자를 normalize(arg, 7)로 펼쳐 JSON이 5000자를 넘으면 예쁜 JSON 글 5000자 + …로 바꾼다
 * (build/npm/esm/index.js:4773–4804 — 녹화 콜백보다 먼저). 그래서 SDK가 펼치고 자르는 것은 여기서 이미 지운 값뿐이어야 한다. 인자 하나를 바꾸다
 * 던지면(속성 getter · Proxy) 그 인자만 [Filtered](브레드크럼은 남긴다). 인자 목록도 MAX_BREADTH개 뒤 표지다(SDK가 data를 정규화할 때와 같다 — sn-4x).
 */
export function scrubBreadcrumb<T extends object>(breadcrumb: T): T {
  const seen = new WeakMap<object, unknown>();
  const args = consoleArguments(breadcrumb);
  if (args !== null) {
    const list: unknown[] = [];
    seen.set(args, list);
    fillArray(list, args, true, (arg) => {
      try {
        return scrubDeep(arg, seen, CONSOLE_ARG_ROOT, false, NO_KEYS, 0);
      } catch {
        return FILTERED;
      }
    });
  }
  return scrubDeep(breadcrumb, seen, 0, false, NO_KEYS, -1) as T;
}

/** 스트리밍 span(v11 기본 traceLifecycle stream) — beforeSendSpan(name · 속성) */
export function scrubSpan<T extends object>(span: T): T {
  return scrubCopy(span);
}

/** rrweb 프레임 종류(@sentry/replay 11.23.0 EventType) */
const FRAME_FULL_SNAPSHOT = 2;
const FRAME_INCREMENTAL = 3;
const FRAME_META = 4;
const FRAME_CUSTOM = 5;

/**
 * Replay 녹화 Custom(5 — 브레드크럼 · 성능 span 프레임) — beforeAddRecordingEvent. SDK가 이 콜백을 Custom 프레임에만 부르므로 그 밖은 같은
 * 참조로 돌려준다. Meta(4) · DOM 스냅숏(2 · 3)의 URL은 전송 감싸개(scrubEnvelope)가 지운다.
 */
export function scrubRecordingEvent<T>(event: T): T {
  if (!isPlainObject(event) || event.type !== FRAME_CUSTOM) return event;
  return scrubCopy(event);
}

// ---------- 녹화 payload · 전송 감싸개 ----------

/**
 * DOM 스냅숏에서 URL을 싣는 속성(소문자 비교 — rrweb는 href · src를 절대 URL로 바꿔 싣는다 · imagesrcset = link rel=preload의 이미지 후보 · 리뷰 r3).
 * 목록 밖 속성과 CSS 글(style 속성 · _cssText)은 지우지 않는다 — 그 자리에 자격 · 질의를 싣지 않는다(contracts/bff-api.md 로그 · 마스킹 T100 줄).
 */
const URL_ATTRIBUTES = new Set(['href', 'src', 'srcset', 'imagesrcset', 'action', 'formaction', 'poster', 'cite', 'data', 'background', 'ping', 'xlink:href']);

/**
 * URL 속성 값 — 절대 URL의 userinfo · 질의 · 조각을 지운다(scrubUrl만 — 경로 · ; 매개변수에 실린 값과 srcset 둘째 뒤 후보의 userinfo는 지우지
 * 않는다. 글 규칙은 상한이 data: URL 같은 긴 값을 자르므로 쓰지 않는다). 문서 안 조각 참조(#…)만인 값은 그대로(SVG use 같은 것 — 페이지 URL이 아니다)
 */
function scrubAttributesInPlace(attributes: Record<string, unknown>): void {
  for (const [name, value] of Object.entries(attributes)) {
    if (typeof value === 'string' && !value.startsWith('#') && URL_ATTRIBUTES.has(name.toLowerCase())) attributes[name] = scrubUrl(value);
  }
}

/** 직렬화된 DOM 노드 나무(rrweb serializedNode — childNodes) — 반복으로 내려간다(깊이 제한 없음 · 파싱한 사본이라 제자리에서 고친다) */
function scrubNodeTreeInPlace(root: unknown): void {
  const stack: unknown[] = [root];
  while (stack.length > 0) {
    const node = stack.pop();
    if (!isPlainObject(node)) continue;
    if (isPlainObject(node.attributes)) scrubAttributesInPlace(node.attributes);
    if (Array.isArray(node.childNodes)) stack.push(...node.childNodes);
  }
}

/** 녹화 프레임 하나 — Meta href(scrubUrl만 — 속성 값과 같다) · 스냅숏 노드 속성 · 증분(추가 노드 · 속성 변경) · Custom(콜백과 같은 스크럽 — 한 번 더) */
function scrubFrame(frame: unknown): unknown {
  if (!isPlainObject(frame) || !isPlainObject(frame.data)) return frame;
  const data = frame.data;
  switch (frame.type) {
    case FRAME_META:
      if (typeof data.href === 'string') data.href = scrubUrl(data.href);
      return frame;
    case FRAME_FULL_SNAPSHOT:
      scrubNodeTreeInPlace(data.node);
      return frame;
    case FRAME_INCREMENTAL:
      if (Array.isArray(data.adds)) for (const add of data.adds) if (isPlainObject(add)) scrubNodeTreeInPlace(add.node);
      if (Array.isArray(data.attributes)) {
        for (const change of data.attributes) if (isPlainObject(change) && isPlainObject(change.attributes)) scrubAttributesInPlace(change.attributes);
      }
      return frame;
    case FRAME_CUSTOM:
      return scrubCopy(frame);
    default:
      return frame;
  }
}

/**
 * 녹화 payload(@sentry/replay 11.23.0 prepareRecordingData — 압축 끔: `<머리 JSON>\n<프레임 배열 JSON>`)를 지운 새 문자열.
 * 문자열이 아니거나(압축 바이트) 꼴이 다르면 null — 지울 수 없으면 보내지 않는다.
 */
function scrubRecordingPayload(payload: unknown): string | null {
  if (typeof payload !== 'string') return null;
  const cut = payload.indexOf('\n');
  if (cut === -1) return null;
  const head = payload.slice(0, cut);
  let frames: unknown;
  try {
    if (!isPlainObject(JSON.parse(head))) return null;
    frames = JSON.parse(payload.slice(cut + 1));
  } catch {
    return null;
  }
  if (!Array.isArray(frames)) return null;
  return `${head}\n${JSON.stringify(frames.map(scrubFrame))}`;
}

const utf8Length = (text: string): number => new TextEncoder().encode(text).length;

/**
 * 전송 직전의 envelope(`[머리, [[항목 머리, payload], …]]` — SDK 형 import 0)에서 replay_recording 항목의 payload를 지운다.
 * 녹화 항목이 없으면 같은 참조, 있으면 새 envelope(항목 머리 length = 새 payload의 UTF-8 바이트 수 — 직렬화가 머리 값을 그대로 쓴다).
 * envelope 꼴이 아니거나 지울 수 없는 녹화가 있으면 null(보내지 않는다).
 */
export function scrubEnvelope<E>(envelope: E): E | null {
  if (!Array.isArray(envelope) || envelope.length !== 2 || !Array.isArray(envelope[1])) return null;
  const items: unknown[] = envelope[1];
  if (!items.every((item) => Array.isArray(item) && item.length === 2 && isPlainObject(item[0]))) return null;
  const pairs = items as Array<[Record<string, unknown>, unknown]>;
  if (!pairs.some(([header]) => header.type === 'replay_recording')) return envelope;
  const next: Array<[Record<string, unknown>, unknown]> = [];
  for (const [header, payload] of pairs) {
    if (header.type !== 'replay_recording') {
      next.push([header, payload]);
      continue;
    }
    const scrubbed = scrubRecordingPayload(payload);
    if (scrubbed === null) return null;
    next.push([{ ...header, length: utf8Length(scrubbed) }, scrubbed]);
  }
  return [envelope[0], next] as unknown as E;
}

/** SDK 전송(Transport)의 꼴 — send · flush만 쓴다(SDK 형 import 0) */
export interface TransportLike<E, R extends object> {
  send(envelope: E): PromiseLike<R>;
  flush(timeout?: number): PromiseLike<boolean>;
}

/** 전송 감싸개 — send 전에 scrubEnvelope. 버린 envelope은 보내지 않고 빈 응답(statusCode 없음 — 재시도 · 오류 0)을 돌려준다 */
export function scrubbingTransport<E, R extends object>(transport: TransportLike<E, R>): TransportLike<E, Partial<R>> {
  return {
    send(envelope: E): PromiseLike<Partial<R>> {
      const scrubbed = scrubEnvelope(envelope);
      return scrubbed === null ? Promise.resolve({}) : transport.send(scrubbed);
    },
    flush(timeout?: number): PromiseLike<boolean> {
      return transport.flush(timeout);
    },
  };
}

// ---------- 기본 통합 ----------

/**
 * 받는 기본 통합(이름 · SDK 순서) — 오류 포착(GlobalHandlers · BrowserApiErrors · LinkedErrors · Dedupe · EventFilters · FunctionToString) ·
 * 브레드크럼(Breadcrumbs · Console) · 맥락(HttpContext · CultureContext) · 추적(BrowserTracing) · 스택 정규화(NextjsClientStackFrameNormalization).
 * 빼는 것: BrowserSession(DSN이 있으면 표본 · 오류와 무관하게 방문마다 세션 envelope — sendClientReports false와 같은 취지) ·
 * ConversationId(gen_ai span 속성 — 쓰는 곳 0). 목록에 없는 이름(판 올림으로 새로 생긴 기본 통합 포함)은 빠진다.
 * BrowserTracing이 init 뒤 스스로 더하는 하위 통합(span 스트리밍 · 웹 바이탈 · fetch/xhr 추적 등)은 이 거르기 밖이다.
 */
export const ALLOWED_DEFAULT_INTEGRATIONS: readonly string[] = Object.freeze([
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
]);

/** SDK 기본 통합에서 허용 이름만(SDK 순서 · 객체 그대로) + 덧붙임 — init의 integrations 함수 몫. 입력 배열은 바꾸지 않는다 */
export function selectIntegrations<T extends { name: string }>(defaults: readonly T[], extras: readonly T[]): T[] {
  return [...defaults.filter((integration) => ALLOWED_DEFAULT_INTEGRATIONS.includes(integration.name)), ...extras];
}

/** 로그는 하나도 보내지 않는다(〔100-2〕 — 로그를 끄는 옵션이 v11에 없다) */
export function dropLog(): null {
  return null;
}

/** replay 이벤트 처리기를 단 통합(평범한 객체 — SDK import 0). 호출마다 새 객체 */
export function scrubIntegration(): { name: string; processEvent: typeof scrubEvent } {
  return { name: SCRUB_INTEGRATION_NAME, processEvent: scrubEvent };
}

/**
 * Replay 옵션 — 오류 때만 · 글 · 입력 가림 · 미디어 막음 · Custom 프레임 스크럽 · 압축 끔(녹화 payload가 문자열이어야 전송 감싸개가 Meta ·
 * DOM URL을 지운다 — 압축 워커도 생기지 않는다 · 빌드는 bundleSizeOptimizations.excludeReplayWorker로 워커 코드를 뺀다).
 * stickySession false(리뷰 r3 — Sentry SDK는 방문자 기기에 아무것도 남기지 않는다): 기본값 true면 Replay가 DSN이 있는 빌드에서 방문마다(버퍼 모드 포함)
 * 브라우저 session storage에 sentryReplaySession을 쓴다(@sentry/replay 11.23.0 build/npm/esm/index.js:4478–4486 saveSession · :4520 createSession ·
 * :4925 · :5548 · :6545). false면 쓰기 · 읽기(fetchSession :4572)가 없고 세션은 메모리에만 있다 — 남는 저장소 접근은 stop() 때의
 * removeItem(:4460–4465 — 지우기만)뿐이다. 잃는 것: 한 탭 안에서 문서를 새로 적재하면(새로 고침 · 전체 이동) Replay 세션이 이어지지 않고 새로
 * 시작한다(새 replay_id · previousSessionId 연결 0). 같은 문서 안의 App Router 이동은 그대로 이어진다.
 * 네트워크 본문 · 머리는 기본값(끔 — opt-in)이라 두지 않는다.
 */
export const REPLAY_OPTIONS = Object.freeze({
  maskAllText: true,
  maskAllInputs: true,
  blockAllMedia: true,
  useCompression: false,
  stickySession: false,
  beforeAddRecordingEvent: scrubRecordingEvent,
});

/**
 * DSN(빌드 때 인라인된 공개 env)이 있으면 Sentry.init 값을, 없거나 비면 null(init 0 — 로컬 · PR · 프리뷰 빌드). 호출마다 새 객체.
 * release는 두지 않는다 — 래퍼가 빌드 값 _sentryRelease(web@<GITHUB_SHA>)로 넣고 SDK가 읽는다.
 */
export function buildSentryClientOptions(dsn: string | undefined): SentryClientOptions | null {
  if (typeof dsn !== 'string' || dsn.trim() === '') return null;
  return {
    dsn,
    environment: SENTRY_ENVIRONMENT,
    tracesSampleRate: 0.1,
    // 같은 출처 /api/*에도 sentry-trace · baggage를 붙이지 않는다(pod의 trace_propagation_targets=[]와 같다)
    tracePropagationTargets: [],
    replaysSessionSampleRate: 0,
    replaysOnErrorSampleRate: 1.0,
    // 표본에서 빠진 90%의 보고 비컨이 방문마다 나가지 않게(VD-T100-8로 관찰)
    sendClientReports: false,
    dataCollection: {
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
    },
    beforeSend: scrubEvent,
    beforeSendSpan: scrubSpan,
    beforeBreadcrumb: scrubBreadcrumb,
    beforeSendLog: dropLog,
  };
}
