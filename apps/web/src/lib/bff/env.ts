// apps/web/src/lib/bff/env.ts — BFF 설정 유효성(계약 §Worker · 환경 「설정 유효성」 · 설계 t092 D4-3 · C-9).
// 일곱 이름만 읽는다. 반환 · 오류 어디에도 값을 싣지 않는다(이름만).

import { PRINTABLE_ASCII } from './constants';

/** gateway가 받는 env의 꼴(공개 표면의 GatewayEnv와 같은 꼴) */
type EnvSource = Readonly<Record<string, string | undefined>>;

/** SESSION_ENCRYPTION_KEY — 16진 정확히 64자(대소문자 무관 — 같은 32바이트 · C-9) */
const KEY_HEX64 = /^[0-9a-fA-F]{64}$/;
/** CF_ACCESS_CLIENT_ID — 소문자 16진 32자 + .access(전체 일치) */
const ACCESS_CLIENT_ID = /^[0-9a-f]{32}\.access$/;
// client secret · Access secret — 한 글자 이상 · 모든 글자가 출력 가능 ASCII(PRINTABLE_ASCII — constants)

/** https origin(경로 · 끝 / · 사용자 정보 · 질의 · 조각 없음) — 원문이 그 URL의 origin과 글자 그대로 같다 */
function isHttpsOrigin(value: string): boolean {
  let url: URL;
  try {
    url = new URL(value);
  } catch {
    return false;
  }
  return url.protocol === 'https:' && value === url.origin;
}

/** issuer — https · 원문이 <origin>/ 로 시작(사용자 정보 없음) · / 로 끝남 · 질의 · 조각 없음 */
function isIssuer(value: string): boolean {
  let url: URL;
  try {
    url = new URL(value);
  } catch {
    return false;
  }
  return (
    url.protocol === 'https:' &&
    value.startsWith(`${url.origin}/`) &&
    value.endsWith('/') &&
    !value.includes('?') &&
    !value.includes('#')
  );
}

/** 이름(정렬) → 유효 꼴 */
const RULES: ReadonlyArray<readonly [string, (value: string) => boolean]> = [
  ['AUTHENTIK_ISSUER', isIssuer],
  ['CF_ACCESS_CLIENT_ID', (value) => ACCESS_CLIENT_ID.test(value)],
  ['CF_ACCESS_CLIENT_SECRET', (value) => PRINTABLE_ASCII.test(value)],
  ['IDENTITY_M2M_URL', isHttpsOrigin],
  ['SESSION_ENCRYPTION_KEY', (value) => KEY_HEX64.test(value)],
  ['WEB_BFF_CLIENT_ID', (value) => value.length > 0],
  ['WEB_BFF_CLIENT_SECRET', (value) => PRINTABLE_ASCII.test(value)],
];

/** 꼴이 틀리거나 없는 env 이름(정렬) — 값이 문자열이 아니면(없음 포함) 무효다. */
export function validateEnv(env: EnvSource): readonly string[] {
  const invalid: string[] = [];
  for (const [name, valid] of RULES) {
    const value = env[name];
    if (typeof value !== 'string' || !valid(value)) invalid.push(name);
  }
  return invalid.sort();
}

/**
 * createGateway가 한 번 계산하는 설정(일곱 이름이 모두 유효할 때만 — 설계 D4-2 · D4-3). 비밀 값은 이 객체를 쥔 gateway의
 * 클로저 안에만 있다 — 오류 · 로그 · problem 어디에도 싣지 않는다.
 */
export interface BffConfig {
  /** SESSION_ENCRYPTION_KEY의 32바이트(16진 대소문자 무관 — C-9) */
  readonly key: Uint8Array;
  /** WEB_BFF_CLIENT_ID */
  readonly clientId: string;
  /** WEB_BFF_CLIENT_SECRET(토큰 엔드포인트 호출의 client_secret_post) */
  readonly clientSecret: string;
  /** AUTHENTIK_ISSUER 원문(ID 토큰 iss와 글자 그대로 비교한다 — 계약 :40) */
  readonly issuer: string;
  /** 인가 엔드포인트 = issuer의 origin + /application/o/authorize/(계약 §Worker · 환경 — 추론 · VD-T089-4) */
  readonly authorizeUrl: string;
  /** 토큰 엔드포인트 = issuer의 origin + /application/o/token/(같은 추론) */
  readonly tokenUrl: string;
  /** RFC 7009 폐기 엔드포인트 = issuer의 origin + /application/o/revoke/(같은 추론) */
  readonly revokeUrl: string;
  /** IDENTITY_M2M_URL — https origin(경로 · 끝 / 없음 · 계약 :16) · 상류 URL은 이 origin + 상수 경로로만 만든다 */
  readonly m2m: string;
  /** CF_ACCESS_CLIENT_ID · CF_ACCESS_CLIENT_SECRET — Access 서비스 토큰(M2M 호출의 헤더 · 계약 §하류 호출 규약 표) */
  readonly accessClientId: string;
  readonly accessClientSecret: string;
}

/** 16진 글자열(검사를 마친 짝수 길이 값 — 대소문자 무관) → 바이트 */
function hexBytes(hex: string): Uint8Array {
  const out = new Uint8Array(hex.length / 2);
  for (let i = 0; i < out.length; i += 1) out[i] = Number.parseInt(hex.slice(2 * i, 2 * i + 2), 16);
  return out;
}

/** 종료 설정 — logout의 x-end-session-url을 만드는 두 값(계약 :41 「BFF가 설정으로만 만든다」) */
export interface EndSessionConfig {
  /** Authentik end-session 주소 = AUTHENTIK_ISSUER + end-session/(계약 :15 — 경로는 추론 · VD-T089-4) */
  readonly url: string;
  /** WEB_BFF_CLIENT_ID(질의 client_id) */
  readonly clientId: string;
}

/**
 * 종료 설정(계약 :41 「AUTHENTIK_ISSUER · WEB_BFF_CLIENT_ID가 유효할 때만」 · 설계 D4-3): 두 이름이 모두 유효하면 그 값, 아니면 null(던지지
 * 않는다). 나머지 다섯 이름과 따로 본다 — 설정 전체가 무효여도(키만 무효 등) 그 둘이 유효하면 logout은 종료 주소를 싣는다(G16-5 (a)).
 */
export function resolveEndSession(env: EnvSource): EndSessionConfig | null {
  const invalid = validateEnv(env);
  if (invalid.includes('AUTHENTIK_ISSUER') || invalid.includes('WEB_BFF_CLIENT_ID')) return null;
  return { url: new URL('end-session/', env.AUTHENTIK_ISSUER as string).href, clientId: env.WEB_BFF_CLIENT_ID as string };
}

/** 설정 파생 — 하나라도 무효면 null(던지지 않는다 · 라우트마다 판정 순서대로 503 등으로 답한다 — 계약 :16). */
export function resolveConfig(env: EnvSource): BffConfig | null {
  if (validateEnv(env).length > 0) return null;
  const issuer = env.AUTHENTIK_ISSUER as string;
  const issuerOrigin = new URL(issuer).origin;
  return {
    key: hexBytes(env.SESSION_ENCRYPTION_KEY as string),
    clientId: env.WEB_BFF_CLIENT_ID as string,
    clientSecret: env.WEB_BFF_CLIENT_SECRET as string,
    issuer,
    authorizeUrl: `${issuerOrigin}/application/o/authorize/`,
    tokenUrl: `${issuerOrigin}/application/o/token/`,
    revokeUrl: `${issuerOrigin}/application/o/revoke/`,
    m2m: env.IDENTITY_M2M_URL as string,
    accessClientId: env.CF_ACCESS_CLIENT_ID as string,
    accessClientSecret: env.CF_ACCESS_CLIENT_SECRET as string,
  };
}
