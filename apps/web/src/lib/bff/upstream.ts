// apps/web/src/lib/bff/upstream.ts — 상류 호출기 · 하류 요청 조립 · 토큰 응답 판독(계약 §하류 호출 규약 · §타임아웃 · 재시도 ·
//   설계 t092 D4-7).
// 상류 호출은 전부 call 하나를 지난다 — 호출마다 AbortController + 3 s 타이머(헤더 + 본문 읽기까지) · 재시도 0 · 리디렉션을 따르지
//   않는다(redirect manual — 3xx는 그대로 돌아와 부르는 쪽이 「기대한 상태가 아님」으로 실패 처리한다 · 시간 초과와 같은 갈래).
// 하류 요청(URL · 헤더 · 본문)은 이 파일의 조립 함수에서만 만든다 — 상류 Request는 호출마다 새 init 리터럴로 만든다(C-8 ①) ·
//   본문은 글자열이다. 통로 예외 · 본문 오류 · 시간 초과는 종류로 가르지 않고 모두 실패 값이다(원인 객체는 버린다 — CP-S S11).
// 맥락의 upstream은 호출이 끝날 때(성공 · 실패 모두) 종류와 ms를 한 객체로 한 번에 적는다 — 재는 도중에 던지면 앞의 짝이 그대로
//   남는다(C-8 ⑥).
// 조각 ③: 호출기 · 코드 교환 조립(callback) · 코드 교환 응답 판독 · invalid_grant 판정. 조각 ④: 폐기 확인 · health · RFC 7009 조립 ·
//   M2M 공통 헤더(Access 서비스 토큰 · x-request-id · traceparent) · 폐기 확인의 cache no-store · 응답 미디어 타입(health가 처음 쓴다).
// 조각 ⑤: 상류 본문 상한(1 MiB까지만 읽는다 — 넘으면 읽기를 끊고 실패 · C-19 o) · 응답 content-type 원문(프록시 중계) · refresh · 교환 ·
//   pod 조립 · refresh · 교환 응답 판독.
// 조각 ⑥: /sessions/revoke 조립(logout — 하류 요청 조립 여덟이 다 섰다) · 2xx 판정(logout의 /sessions/revoke · RFC 7009).
// 조각 ⑥+ 보강(K-1 · C-8 ③): 본문 판독이 호출기 자신의 abort 신호와 경주한다 — 런타임이 abort로 본문 읽기를 끊지 않아도 3 s에 실패 값으로
//   끝나고, 진 쪽 promise(판독 · 취소)에는 빈 catch를 단다(unhandled rejection 0).
// 리뷰 고침(판정 N-1 · 리뷰 B-1): 토큰 응답 셋(코드 교환 · refresh · 교환)의 access_token 판정을 하나(isAccessToken — 출력 가능 ASCII 한 글자
//   이상)로 맞춘다 — 헤더에 쓸 수 없는 교환 토큰이 호출기 밖에서 던져 최종 방어선에 닿거나 교환 캐시에 들어가지 않는다.

import { JWS_COMPACT, PRINTABLE_ASCII, ROUTE_TEMPLATES, UPSTREAM_BODY_MAX_BYTES, UPSTREAM_TIMEOUT_MS } from './constants';
import type { BffConfig } from './env';
import type { RequestScope, UpstreamKind } from './respond';
import { type SessionPlain, jsonObject } from './seal';

/** 상류 호출에 쓰는 주입 의존 둘 — 유일한 상류 통로(속성 꼴로 선언한다 · 인자는 Request 하나) · 유일한 시계 */
export interface UpstreamDeps {
  fetch: (req: Request) => Promise<Response>;
  now(): number;
}

/** 하류 요청 하나 — 조립 함수가 만들고 call이 이것으로 호출마다 새 Request를 만든다 */
export interface Outgoing {
  readonly url: string;
  readonly method: 'GET' | 'POST';
  readonly headers: ReadonlyArray<readonly [string, string]>;
  /** 글자열 본문(form · JSON) — GET은 없다 */
  readonly body?: string;
  /** 폐기 확인만 'no-store'(계약 :78) — 그 밖 호출은 Request init에 cache 키를 두지 않는다 */
  readonly cache?: 'no-store';
}

/** 상류가 답한 호출의 결과 — 상태 · content-type 원문 · 미디어 타입(매개 변수를 뗀 소문자) · 본문 전체(상한 안) */
export interface Answered {
  readonly ok: true;
  readonly status: number;
  /** content-type 헤더 원문(없으면 null — 프록시 중계가 그대로 옮긴다) */
  readonly contentType: string | null;
  /** content-type의 매개 변수를 뗀 소문자(없으면 null) */
  readonly mediaType: string | null;
  readonly bytes: Uint8Array<ArrayBuffer>;
}

/** 호출 결과 — 상류가 답했으면 Answered, 시간 초과 · 통로 예외 · 본문 오류 · 본문 상한 초과면 실패(원인 0) */
export type CallResult = Answered | { readonly ok: false };

const FAILED: CallResult = { ok: false };

/** Authentik 토큰 엔드포인트 호출의 헤더 — 정확히 accept · content-type(계약 §하류 호출 규약 표 · client_secret_post) */
const AUTHENTIK_HEADERS: ReadonlyArray<readonly [string, string]> = [
  ['accept', 'application/json'],
  ['content-type', 'application/x-www-form-urlencoded'],
];

/** M2M(identity-admin) 상수 경로 — 상류 URL은 IDENTITY_M2M_URL origin + 이 상수로만 만든다(클라이언트 경로 · 질의를 잇지 않는다) */
const SESSION_CHECK_PATH = '/session/check';
const HEALTH_PATH = '/health';
const SESSIONS_REVOKE_PATH = '/sessions/revoke';

/** 비지 않은 글자열인가 */
export function isNonEmptyString(value: unknown): value is string {
  return typeof value === 'string' && value.length > 0;
}

/**
 * 토큰 응답의 access_token인가 — 출력 가능 ASCII(! 부터 ~ 까지) 한 글자 이상(계약 :40 · :76 끝). 교환 토큰은 authorization 헤더 값이 되므로
 * 공백 · 제어 글자 · 비ASCII를 담은 값은 응답 꼴 오류다(값 가운데의 NUL · CR · LF · U+00FF 초과는 Headers 조립에서 던지고, 공백 · 그 밖 제어
 * 글자(탭 · DEL 등) · U+0080–U+00FF는 던지지 않고 그대로 하류에 실린다 — Node 실측 · 둘 다 막는다 · 리뷰 B-1 · 판정 N-1 · 검증 V-4). 토큰 응답
 * 판독 셋(코드 교환 · refresh · 교환)이 이 판정 하나를 쓴다.
 */
function isAccessToken(value: unknown): value is string {
  return typeof value === 'string' && PRINTABLE_ASCII.test(value);
}

/**
 * 상류 호출 하나(설계 D4-7 호출기): AbortController + setTimeout 3 s → 새 Request(redirect manual · signal) → 주입 통로 → 본문을
 * 끝까지 읽는다. 끝나면(성공 · 실패 모두) 타이머를 거두고 맥락의 upstream에 종류 · ms를 함께 적는다. 상류 예외는 실패 값으로 돌려주고
 * 던지지 않는다 — 던지는 것은 이 함수의 계산(시계 등)뿐이고, 그것은 최종 방어선이 받는다. 조립(Headers · Request)이 받는 헤더 값은 모두
 * 상수(accept · content-type)이거나 판정을 지난 것이다 — 설정(validateEnv) · 세션 sub(isClaimId) · 생성 값(x-request-id · traceparent) ·
 * 교환 토큰(isAccessToken — 출력 가능 ASCII) — 그래서 상류 응답 값이 조립에서 던지는 길은 없다. 조립을 try 안으로 옮겨 실패 값으로 접지
 * 않는다(원인이 「호출 실패」로 가려지고 나가지 않은 호출이 기록된다 — 판정 N-1).
 */
export async function call(scope: RequestScope, deps: UpstreamDeps, kind: UpstreamKind, outgoing: Outgoing): Promise<CallResult> {
  const controller = new AbortController();
  const headers = new Headers();
  for (const [name, value] of outgoing.headers) headers.set(name, value);
  const request = new Request(outgoing.url, {
    method: outgoing.method,
    headers,
    body: outgoing.body,
    redirect: 'manual',
    signal: controller.signal,
    ...(outgoing.cache === undefined ? {} : { cache: outgoing.cache }),
  });
  const startedAt = deps.now();
  const timer = setTimeout(() => controller.abort(), UPSTREAM_TIMEOUT_MS);
  try {
    return await attempt(deps, request, controller.signal);
  } finally {
    clearTimeout(timer);
    scope.upstream = { kind, ms: Math.max(0, Math.round(deps.now() - startedAt)) };
  }
}

/**
 * 통로 호출 + 본문 전체(상한 안) — 무엇이 던지든 실패 값. 시간 초과의 abort는 통로를 거부로 끊고, 본문 판독은 호출기 자신의 abort 신호(signal)와
 * 경주한다(readWithin).
 */
async function attempt(deps: UpstreamDeps, request: Request, signal: AbortSignal): Promise<CallResult> {
  try {
    const response = await deps.fetch(request);
    const contentType = response.headers.get('content-type');
    const bytes = await readWithin(response, signal);
    if (bytes === null) return FAILED;
    return { ok: true, status: response.status, contentType, mediaType: mediaTypeOf(contentType), bytes };
  } catch {
    return FAILED;
  }
}

/** 본문 판독이 abort에 진 표지(본문 바이트 · 상한 초과의 null과 겹치지 않는다) */
const ABORTED = Symbol('aborted');

/** 호출기 자신의 abort 신호가 울리면(이미 울렸으면 곧바로) ABORTED로 이행한다 — 거부하지 않는다 */
function whenAborted(signal: AbortSignal): Promise<typeof ABORTED> {
  return new Promise((resolve) => {
    if (signal.aborted) resolve(ABORTED);
    else signal.addEventListener('abort', () => resolve(ABORTED));
  });
}

/** 진 쪽 promise의 결과를 버리는 빈 catch(unhandled rejection 0 — C-8 ③) */
function discard(): void {}

/**
 * 본문 판독은 abort와 함께 끝난다(C-8 ③ · 계약 :87 「헤더 + 본문 읽기까지」 · VD-T092-6): 상한 판독(readBounded)을 호출기 자신의 abort 신호와
 * 경주시킨다 — 런타임이 abort로 본문 스트림을 끊지 않아도 3 s 창이 닫히면 그 호출은 실패 값(null)이다. abort가 이기면 읽기를 취소하되 기다리지
 * 않는다(다른 가지가 남은 tee처럼 끝나지 않는 취소도 있다). 진 쪽 promise(판독 · 취소)에는 빈 catch를 단다. 런타임이 abort로 스트림을 끊으면(오류)
 * 어느 쪽이 이기든 같은 실패 값이다. 본문이 없으면 0바이트다.
 */
async function readWithin(response: Response, signal: AbortSignal): Promise<Uint8Array<ArrayBuffer> | null> {
  const stream = response.body;
  if (stream === null) return new Uint8Array(0);
  const reader = stream.getReader();
  const reading = readBounded(reader);
  const outcome = await Promise.race([reading, whenAborted(signal)]);
  if (outcome !== ABORTED) return outcome;
  reading.catch(discard);
  reader.cancel().catch(discard);
  return null;
}

/**
 * 상류 본문을 상한까지만 읽는다(계약 :81 — 1,048,576 B까지만 읽고, 넘으면 그 호출은 응답 꼴 오류다). 넘는 순간 읽기를 끊고 나머지를 취소한 뒤
 * (취소도 응답 전에 끝낸다 — 남는 promise 0 · C-8 ⑦) null. 읽기 · 취소 오류는 부르는 쪽의 catch가 받는다(같은 실패 값).
 */
async function readBounded(reader: ReadableStreamDefaultReader<Uint8Array>): Promise<Uint8Array<ArrayBuffer> | null> {
  const chunks: Uint8Array[] = [];
  let total = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    total += value.byteLength;
    if (total > UPSTREAM_BODY_MAX_BYTES) {
      await reader.cancel();
      return null;
    }
    chunks.push(value);
  }
  const bytes = new Uint8Array(total);
  let offset = 0;
  for (const chunk of chunks) {
    bytes.set(chunk, offset);
    offset += chunk.byteLength;
  }
  return bytes;
}

/** content-type의 미디어 타입 — 매개 변수(; 뒤)를 떼고 앞뒤 공백을 지운 소문자(없으면 null · 계약 :44 · :45 「대소문자 없이 정확히」) */
function mediaTypeOf(contentType: string | null): string | null {
  return contentType === null ? null : contentType.split(';')[0].trim().toLowerCase();
}

/** traceparent(계약 :71) — 00-<trace-id>-<span-id>-<sampled면 01 · 아니면 00>(한 요청의 모든 M2M 호출이 같은 값 · 클라이언트 값 0) */
function traceparent(scope: RequestScope): string {
  return `00-${scope.traceId}-${scope.spanId}-${scope.sampled ? '01' : '00'}`;
}

/** M2M 호출의 공통 헤더 다섯 — accept · Access 서비스 토큰 둘 · x-request-id(BFF 값) · traceparent(계약 :69 /health 행과 같은 집합) */
function m2mHeaders(config: BffConfig, scope: RequestScope): Array<readonly [string, string]> {
  return [
    ['accept', 'application/json'],
    ['cf-access-client-id', config.accessClientId],
    ['cf-access-client-secret', config.accessClientSecret],
    ['x-request-id', scope.requestId],
    ['traceparent', traceparent(scope)],
  ];
}

/** /session/check의 질의 — 세션 값으로만 만든다(sub · iat = 쿠키 issued_at(세션 시작 시각 · 토큰 iat 아님) · sid — 클라이언트 질의 0) */
function sessionCheckUrl(config: BffConfig, session: SessionPlain): string {
  const url = new URL(SESSION_CHECK_PATH, config.m2m);
  url.searchParams.set('sub', session.sub);
  url.searchParams.set('iat', String(session.issued_at));
  url.searchParams.set('sid', session.sid);
  return url.href;
}

/**
 * 폐기 확인(계약 :78 · 설계 D4-7 표): GET <M2M>/session/check?sub&iat&sid — sid는 쿠키의 필수 키 · 헤더 = 공통 다섯 +
 * x-forwarded-user-sub(정보용 · Bearer 없음) · cache no-store.
 */
export function sessionCheck(config: BffConfig, scope: RequestScope, session: SessionPlain): Outgoing {
  return {
    url: sessionCheckUrl(config, session),
    method: 'GET',
    headers: [...m2mHeaders(config, scope), ['x-forwarded-user-sub', session.sub]],
    cache: 'no-store',
  };
}

/** 교환 토큰을 싣는 M2M 호출의 헤더 일곱 — 폐기 확인 여섯(공통 다섯 + x-forwarded-user-sub) + authorization: Bearer <교환 토큰>(계약 :67) */
function bearerHeaders(config: BffConfig, scope: RequestScope, session: SessionPlain, token: string): Array<readonly [string, string]> {
  return [...m2mHeaders(config, scope), ['x-forwarded-user-sub', session.sub], ['authorization', `Bearer ${token}`]];
}

/**
 * 프록시 pod 호출(계약 엔드포인트 표 proxy 행 · 설계 D4-7 표): GET <M2M> + 일치한 허용 경로 상수 — 클라이언트 경로 문자열 · 질의를 잇지
 * 않는다(/tenants/me는 질의를 버린다). /session/check는 폐기 확인과 같은 세션 값으로 질의를 다시 만든다(남의 sub · sid를 묻지 못하게).
 * 헤더 = 폐기 확인 여섯 + authorization: Bearer <교환 토큰>. cache 키 0.
 */
export function podRequest(config: BffConfig, scope: RequestScope, session: SessionPlain, path: string, token: string): Outgoing {
  return {
    url: path === SESSION_CHECK_PATH ? sessionCheckUrl(config, session) : new URL(path, config.m2m).href,
    method: 'GET',
    headers: bearerHeaders(config, scope, session, token),
  };
}

/**
 * /sessions/revoke(logout — 계약 :41 · :68 · 설계 D4-7 표): POST <M2M>/sessions/revoke · 헤더 = pod 일곱 + content-type application/json ·
 * 본문(JSON 글자열) = 이 기기 {all_devices: false, reason: logout, sid: 쿠키 sid} · 모든 기기 {all_devices: true, reason: logout_all}(sid 키 0).
 * 범위는 부르는 쪽이 본문 판정에서 잡은 낱말 그대로다 — 어느 갈래에서도 넓히거나 좁히지 않는다. cache 키 0.
 */
export function sessionsRevoke(config: BffConfig, scope: RequestScope, session: SessionPlain, token: string, allDevices: boolean): Outgoing {
  return {
    url: new URL(SESSIONS_REVOKE_PATH, config.m2m).href,
    method: 'POST',
    headers: [...bearerHeaders(config, scope, session, token), ['content-type', 'application/json']],
    body: JSON.stringify(allDevices ? { all_devices: true, reason: 'logout_all' } : { all_devices: false, reason: 'logout', sid: session.sid }),
  };
}

/** 상류가 2xx로 답했는가(logout의 /sessions/revoke · RFC 7009 — 시간 초과 · 통로 예외 · 3xx · 그 밖 상태는 실패 · 계약 :41) */
export function isSuccess(result: CallResult): boolean {
  return result.ok && result.status >= 200 && result.status < 300;
}

/** health(계약 엔드포인트 표 health 행 · :69): GET <M2M>/health — 헤더 = 공통 다섯(x-forwarded-user-sub 0 · 쿠키를 보지 않는다) */
export function healthCheck(config: BffConfig, scope: RequestScope): Outgoing {
  return { url: new URL(HEALTH_PATH, config.m2m).href, method: 'GET', headers: m2mHeaders(config, scope) };
}

/**
 * RFC 7009 폐기(계약 :78 ① · 설계 D4-7 표): POST <issuer origin>/application/o/revoke/ · 헤더 accept · content-type(form) · form 키
 * 정확히 4 — token · token_type_hint=refresh_token · client_id · client_secret. refresh 토큰은 본문에만 싣는다(URL 0).
 */
export function tokenRevocation(config: BffConfig, refreshToken: string): Outgoing {
  return {
    url: config.revokeUrl,
    method: 'POST',
    headers: AUTHENTIK_HEADERS,
    body: new URLSearchParams([
      ['token', refreshToken],
      ['token_type_hint', 'refresh_token'],
      ['client_id', config.clientId],
      ['client_secret', config.clientSecret],
    ]).toString(),
  };
}

/**
 * 코드 교환(callback — 설계 D4-7 표): POST <issuer origin>/application/o/token/ · 헤더 accept · content-type(form) ·
 * form 키 정확히 6 — grant_type=authorization_code · code · redirect_uri(= 요청 URL origin + 콜백 경로) · code_verifier ·
 * client_id · client_secret. code · verifier는 본문에만 싣는다(URL 0).
 */
export function codeExchange(config: BffConfig, origin: string, code: string, verifier: string): Outgoing {
  return {
    url: config.tokenUrl,
    method: 'POST',
    headers: AUTHENTIK_HEADERS,
    body: new URLSearchParams([
      ['grant_type', 'authorization_code'],
      ['code', code],
      ['redirect_uri', `${origin}${ROUTE_TEMPLATES.callback}`],
      ['code_verifier', verifier],
      ['client_id', config.clientId],
      ['client_secret', config.clientSecret],
    ]).toString(),
  };
}

/**
 * refresh(설계 D4-7 표): POST <issuer origin>/application/o/token/ · 헤더 accept · content-type(form) · form 키 정확히 4 —
 * grant_type=refresh_token · refresh_token · client_id · client_secret. refresh 토큰은 본문에만 싣는다(URL 0).
 */
export function refreshGrant(config: BffConfig, refreshToken: string): Outgoing {
  return {
    url: config.tokenUrl,
    method: 'POST',
    headers: AUTHENTIK_HEADERS,
    body: new URLSearchParams([
      ['grant_type', 'refresh_token'],
      ['refresh_token', refreshToken],
      ['client_id', config.clientId],
      ['client_secret', config.clientSecret],
    ]).toString(),
  };
}

/** RFC 8693 token-exchange grant · access 토큰 형식 URN(계약 :76) */
const TOKEN_EXCHANGE_GRANT = 'urn:ietf:params:oauth:grant-type:token-exchange';
const ACCESS_TOKEN_TYPE = 'urn:ietf:params:oauth:token-type:access_token';

/**
 * 토큰 교환(RFC 8693 impersonation — 계약 :76 · 설계 D4-7 표): POST token · form 키 정확히 6 — grant_type(token-exchange URN) ·
 * subject_token(사용자 access) · subject_token_type(access_token URN) · audience(= pod 이름) · client_id · client_secret. actor_token은
 * 보내지 않는다(호출자 식별은 Access 서비스 토큰이 맡는다).
 */
export function tokenExchange(config: BffConfig, subjectToken: string, audience: string): Outgoing {
  return {
    url: config.tokenUrl,
    method: 'POST',
    headers: AUTHENTIK_HEADERS,
    body: new URLSearchParams([
      ['grant_type', TOKEN_EXCHANGE_GRANT],
      ['subject_token', subjectToken],
      ['subject_token_type', ACCESS_TOKEN_TYPE],
      ['audience', audience],
      ['client_id', config.clientId],
      ['client_secret', config.clientSecret],
    ]).toString(),
  };
}

/** 토큰 응답의 공통 판독 몫 */
interface Grant {
  readonly accessToken: string;
  readonly refreshToken: string | undefined;
  readonly expiresIn: unknown;
}

/**
 * 토큰 응답 공통 판독(설계 D4-7 「토큰 응답 판독」 · 계약 :76 끝): 상태 200 · 본문 JSON 객체 · access_token 출력 가능 ASCII 한 글자 이상
 * (isAccessToken — 교환 토큰은 authorization 헤더에 실린다) · refresh_token은 없거나 비지 않은 글자열. 어긋나면 null(응답 꼴 오류 — 교환이면
 * 그 밖 실패 갈래라 캐시하지 않는다). expires_in은 부르는 쪽이 본다(refresh는 꼴 오류 · 교환은 캐시하지 않음).
 */
function readGrant(result: CallResult): Grant | null {
  if (!result.ok || result.status !== 200) return null;
  const body = jsonObject(result.bytes);
  if (body === null) return null;
  const { access_token: access, refresh_token: refresh, expires_in: expiresIn } = body;
  if (!isAccessToken(access)) return null;
  if (refresh !== undefined && !isNonEmptyString(refresh)) return null;
  return { accessToken: access, refreshToken: refresh, expiresIn };
}

/** refresh 응답에서 쓰는 두 값 — 새 access(교환의 subject_token) · 회전된 refresh(없으면 undefined — 옛 값을 그대로 둔다 · 계약 :42) */
export interface RefreshedTokens {
  readonly accessToken: string;
  readonly refreshToken: string | undefined;
}

/** refresh 응답 판독(계약 :42 · C-19 · G17): 공통 판독 + expires_in은 없거나 정수. 어긋나면 null(응답 꼴 오류 → 503). */
export function readRefreshTokens(result: CallResult): RefreshedTokens | null {
  const grant = readGrant(result);
  if (grant === null || (grant.expiresIn !== undefined && !Number.isInteger(grant.expiresIn))) return null;
  return { accessToken: grant.accessToken, refreshToken: grant.refreshToken };
}

/** 교환 응답에서 쓰는 두 값 — 교환 토큰 · expires_in(정수일 때만 — 아니면 undefined = 캐시하지 않는다 · G7-10) */
export interface ExchangedToken {
  readonly accessToken: string;
  readonly expiresIn: number | undefined;
}

/** 교환 응답 판독(계약 :76 · 설계 D4-7): 공통 판독. expires_in의 꼴 오류는 꼴 오류가 아니라 「캐시하지 않음」이다. 어긋나면 null(→ error). */
export function readExchangedToken(result: CallResult): ExchangedToken | null {
  const grant = readGrant(result);
  if (grant === null) return null;
  const { expiresIn } = grant;
  return { accessToken: grant.accessToken, expiresIn: typeof expiresIn === 'number' && Number.isInteger(expiresIn) ? expiresIn : undefined };
}

/** 코드 교환 응답에서 callback이 쓰는 두 값 */
export interface CodeTokens {
  readonly refreshToken: string;
  readonly idToken: string;
}

/**
 * 코드 교환 응답 판독(계약 :40 · C-19 r · 설계 D4-7): 상태 200 · 본문이 JSON 객체 · access_token 출력 가능 ASCII 한 글자 이상(isAccessToken —
 * refresh · 교환과 같은 판정) · refresh_token 비지 않은 글자열(callback은 필수) · expires_in은 없거나 정수 · id_token = base64url 세
 * 조각(JWS compact). 200이 아니거나 어긋나면 null(→ 503). Authentik 응답의 미디어 타입은 보지 않는다.
 */
export function readCodeTokens(result: CallResult): CodeTokens | null {
  if (!result.ok || result.status !== 200) return null;
  const body = jsonObject(result.bytes);
  if (body === null) return null;
  const { access_token: access, refresh_token: refresh, expires_in: expiresIn, id_token: idToken } = body;
  if (!isAccessToken(access) || !isNonEmptyString(refresh)) return null;
  if (expiresIn !== undefined && !Number.isInteger(expiresIn)) return null;
  if (typeof idToken !== 'string' || !JWS_COMPACT.test(idToken)) return null;
  return { refreshToken: refresh, idToken };
}

/**
 * invalid_grant 판정(설계 D4-7): 상태가 정확히 400 이고 본문 JSON 객체의 error가 글자 그대로 'invalid_grant'인 것뿐이다 —
 * 다른 상태(401 · 403)에 실린 같은 글자열 · 대문자 · 배열은 「그 밖의 4xx」다.
 */
export function isInvalidGrant(result: CallResult): boolean {
  return result.ok && result.status === 400 && jsonObject(result.bytes)?.error === 'invalid_grant';
}
