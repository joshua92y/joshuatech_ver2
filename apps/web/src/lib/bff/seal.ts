// apps/web/src/lib/bff/seal.ts — 부호화 · PKCE S256 · 쿠키 봉인 · 복호(설계 t092 D4-2 · D4-4).
// 쓰는 것: 전역 Web Crypto(crypto.subtle)와 jose뿐(설계 C-10).
// 조각 ②: 봉인(login의 __Host-jt_pkce). 조각 ③: 복호(접두 · 조각 · 보호 헤더를 jose 앞에서 먼저 보는 판정 — D4-4 ①–⑦) ·
//   pkce 평문 꼴(asPkce) · 엄격한 UTF-8 JSON 객체 판독 · base64url 복호(callback이 처음 쓴다). 조각 ④: 세션 평문 꼴(asSession —
//   /api/session의 쿠키 판독이 처음 쓴다) · sub · sid 꼴(isClaimId — callback의 ID 토큰 검사와 함께 쓴다).

import { CompactEncrypt, base64url, compactDecrypt } from 'jose';

import { BASE64URL_CHARS, CLAIM_MAX_LENGTH, PRINTABLE_ASCII, SEAL_PREFIX, SEALED_VALUE_MAX_LENGTH, UUID } from './constants';

const utf8 = new TextEncoder();
/** 엄격한 UTF-8(잘못된 바이트열이면 던진다 — 대체 글자로 바꾸지 않는다) */
const strictUtf8 = new TextDecoder('utf-8', { fatal: true });

/** base64url(무패딩) */
export function toBase64url(bytes: Uint8Array): string {
  return base64url.encode(bytes);
}

/** base64url 복호 — base64url 글자만 받는다(패딩 · 표준 base64 글자 · 길이 오류면 null). */
export function fromBase64url(text: string): Uint8Array | null {
  if (!BASE64URL_CHARS.test(text)) return null;
  try {
    return base64url.decode(text);
  } catch {
    return null;
  }
}

/** 소문자 16진 */
export function toHex(bytes: Uint8Array): string {
  let out = '';
  for (const byte of bytes) out += byte.toString(16).padStart(2, '0');
  return out;
}

/** 바이트 → 엄격한 UTF-8 → JSON 객체(배열 · null · 원시 값 · 깨진 바이트 · 깨진 JSON이면 null — 원인 객체는 버린다). */
export function jsonObject(bytes: Uint8Array): Record<string, unknown> | null {
  let value: unknown;
  try {
    value = JSON.parse(strictUtf8.decode(bytes));
  } catch {
    return null;
  }
  return typeof value === 'object' && value !== null && !Array.isArray(value) ? (value as Record<string, unknown>) : null;
}

/** PKCE S256(RFC 7636 §4.2): base64url(SHA-256(ASCII(verifier))) 무패딩 */
export async function s256(verifier: string): Promise<string> {
  const digest = await crypto.subtle.digest('SHA-256', utf8.encode(verifier));
  return toBase64url(new Uint8Array(digest));
}

/**
 * 봉인(계약 §봉인 꼴): 'v1.' + JWE compact — 평문 = JSON의 UTF-8 · 보호 헤더 정확히 {alg: dir, enc: A256GCM, typ}(이 순서) ·
 * 키 = 32바이트. IV(12바이트)는 jose가 봉인마다 새로 만든다.
 */
export async function seal(key: Uint8Array, typ: string, payload: Readonly<Record<string, unknown>>): Promise<string> {
  const compact = await new CompactEncrypt(utf8.encode(JSON.stringify(payload)))
    .setProtectedHeader({ alg: 'dir', enc: 'A256GCM', typ })
    .encrypt(key);
  return `${SEAL_PREFIX}${compact}`;
}

/** 보호 헤더가 정확히 {alg: dir, enc: A256GCM, typ: <기대 typ>}인가(키 집합 정확 — jose는 키 추가 · 다른 typ을 스스로 거부하지 않는다). */
function isSealHeader(header: Record<string, unknown>, typ: string): boolean {
  const keys = Object.keys(header).sort();
  return (
    keys.length === 3 &&
    keys[0] === 'alg' &&
    keys[1] === 'enc' &&
    keys[2] === 'typ' &&
    header.alg === 'dir' &&
    header.enc === 'A256GCM' &&
    header.typ === typ
  );
}

/**
 * 복호(설계 D4-4) — 무효면 사유 없이 null(오류 객체는 버린다). 순서: ① 길이 ≤ 4,096 ② 'v1.' 접두 ③ 나머지가 정확히 다섯 조각이고
 * 둘째(암호화된 키 칸)가 빈 문자열 ④ 나머지 네 조각이 base64url 글자만 ⑤ 보호 헤더 = 엄격한 UTF-8 JSON · 키 집합 정확히
 * {alg, enc, typ} · dir · A256GCM · 기대 typ ⑥ jose compactDecrypt(dir · A256GCM만 · 압축 거부) ⑦ 평문 = 엄격한 UTF-8 JSON 객체.
 */
export async function unseal(key: Uint8Array, typ: string, value: string): Promise<Record<string, unknown> | null> {
  if (value.length > SEALED_VALUE_MAX_LENGTH || !value.startsWith(SEAL_PREFIX)) return null;
  const compact = value.slice(SEAL_PREFIX.length);
  const pieces = compact.split('.');
  if (pieces.length !== 5 || pieces[1] !== '') return null;
  const [head, , iv, ciphertext, tag] = pieces;
  if (![head, iv, ciphertext, tag].every((piece) => BASE64URL_CHARS.test(piece))) return null;
  const headBytes = fromBase64url(head);
  const header = headBytes === null ? null : jsonObject(headBytes);
  if (header === null || !isSealHeader(header, typ)) return null;
  let plaintext: Uint8Array;
  try {
    ({ plaintext } = await compactDecrypt(compact, key, {
      keyManagementAlgorithms: ['dir'],
      contentEncryptionAlgorithms: ['A256GCM'],
      maxDecompressedLength: 0,
    }));
  } catch {
    return null;
  }
  return jsonObject(plaintext);
}

/** __Host-jt_pkce 평문(계약 :25 · 설계 D4-4) */
export interface PkcePlain {
  readonly state: string;
  readonly verifier: string;
  readonly return_to: string;
  readonly created_at: number;
}

/** pkce 평문 꼴 — 키 집합 정확히 {state, verifier, return_to, created_at} · 앞 셋 문자열 · created_at 정수. 어긋나면 null. */
export function asPkce(plain: Record<string, unknown>): PkcePlain | null {
  const keys = Object.keys(plain).sort();
  if (keys.length !== 4 || keys.join(',') !== 'created_at,return_to,state,verifier') return null;
  const { state, verifier, return_to: returnTo, created_at: createdAt } = plain;
  if (typeof state !== 'string' || typeof verifier !== 'string' || typeof returnTo !== 'string') return null;
  if (typeof createdAt !== 'number' || !Number.isInteger(createdAt)) return null;
  return { state, verifier, return_to: returnTo, created_at: createdAt };
}

/** sub · sid — 출력 가능 ASCII 1–255자(계약 :40 — ID 토큰 클레임 · 세션 평문 모두) */
export function isClaimId(value: unknown): value is string {
  return typeof value === 'string' && PRINTABLE_ASCII.test(value) && value.length <= CLAIM_MAX_LENGTH;
}

/** __Host-jt_session 평문(계약 :23 · :29 · 설계 D4-4) — 필수 다섯 + 선택 email · name */
export interface SessionPlain {
  readonly refresh_token: string;
  readonly sub: string;
  readonly sid: string;
  readonly tenant_id: string;
  readonly issued_at: number;
  readonly email?: string;
  readonly name?: string;
}

/** 세션 평문의 필수 키 다섯 · 선택 키 둘 */
const SESSION_REQUIRED_KEYS: readonly string[] = ['refresh_token', 'sub', 'sid', 'tenant_id', 'issued_at'];
const SESSION_OPTIONAL_KEYS: readonly string[] = ['email', 'name'];

/**
 * 세션 평문 꼴(설계 D4-4) — 키 집합이 필수 다섯 + 선택 둘의 부분집합이고 필수가 다 있다 · refresh_token 비지 않은 글자열 · sub · sid
 * 출력 가능 ASCII 1–255자 · tenant_id UUID · issued_at 정수 · email · name은 있으면 글자열. 어긋나면 null(→ 무효 쿠키 — 계약 :31).
 * 결과는 그 키들만 담은 새 객체다(없는 선택 키는 두지 않는다).
 */
export function asSession(plain: Record<string, unknown>): SessionPlain | null {
  const keys = Object.keys(plain);
  if (!keys.every((key) => SESSION_REQUIRED_KEYS.includes(key) || SESSION_OPTIONAL_KEYS.includes(key))) return null;
  if (!SESSION_REQUIRED_KEYS.every((key) => keys.includes(key))) return null;
  const { refresh_token: refreshToken, sub, sid, tenant_id: tenantId, issued_at: issuedAt, email, name } = plain;
  if (typeof refreshToken !== 'string' || refreshToken.length === 0) return null;
  if (!isClaimId(sub) || !isClaimId(sid)) return null;
  if (typeof tenantId !== 'string' || !UUID.test(tenantId)) return null;
  if (typeof issuedAt !== 'number' || !Number.isInteger(issuedAt)) return null;
  if ((email !== undefined && typeof email !== 'string') || (name !== undefined && typeof name !== 'string')) return null;
  return {
    refresh_token: refreshToken,
    sub,
    sid,
    tenant_id: tenantId,
    issued_at: issuedAt,
    ...(email === undefined ? {} : { email }),
    ...(name === undefined ? {} : { name }),
  };
}
