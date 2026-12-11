// apps/web/src/lib/bff/cookies.ts — Cookie 헤더 판독 · CSRF 판정 · Set-Cookie 직렬화(계약 §세션 쿠키 표 · 「쿠키 판독 · CSRF」 ·
//   설계 t092 D4-5).
// 조각 ②: 「설정」 꼴(login의 __Host-jt_pkce). 조각 ③: Cookie 헤더 판독(이름 → 값 목록 — 중복 판정은 쓰는 자리가 한다) ·
//   「삭제」 꼴(callback의 __Host-jt_pkce). 조각 ④: 세션 · CSRF 두 쿠키의 삭제 꼴(/api/session의 무효 쿠키 · inactive).
// 조각 ⑤: CSRF 쿠키 판독(정확히 하나 · 소문자 16진 32자 — 그 밖은 없는 것) · CSRF 판정(x-csrf-token과 길이 확인 뒤 고정 길이 XOR 누적 —
//   C-10) · 회전 응답의 두 쿠키 「설정」 꼴(refresh · 프록시 안의 refresh).

import { CSRF_COOKIE, CSRF_HEADER, CSRF_VALUE, type CookieSpec, SESSION_COOKIE } from './constants';

/**
 * 「설정」 꼴 한 줄 — 이름=값; Path=/; Max-Age=<계약 값>; Secure(; HttpOnly); SameSite=Lax.
 * Domain · Expires · Partitioned는 싣지 않는다(__Host- 접두 조건 · 계약 :27). 응답에는 줄마다 따로 싣는다(respond).
 */
export function setCookieLine(spec: CookieSpec, value: string): string {
  return attributesLine(spec, value, spec.maxAge);
}

/** 「삭제」 꼴 한 줄 — 설정과 같은 속성 · 빈 값 · Max-Age=0(계약 :27). */
export function deleteCookieLine(spec: CookieSpec): string {
  return attributesLine(spec, '', 0);
}

/** __Host-jt_session · __Host-jt_csrf 두 쿠키의 「삭제」 꼴 두 줄(무효 쿠키 · inactive의 401 — 계약 :31 · :78 ②) */
export function deleteSessionCookieLines(): readonly string[] {
  return [deleteCookieLine(SESSION_COOKIE), deleteCookieLine(CSRF_COOKIE)];
}

/** 회전 응답의 두 쿠키 「설정」 꼴 두 줄 — 새 __Host-jt_session(봉인 값) · __Host-jt_csrf(같은 Max-Age로 다시 — 계약 :24 · :42 · :45) */
export function setSessionCookieLines(session: string, csrf: string): readonly string[] {
  return [setCookieLine(SESSION_COOKIE, session), setCookieLine(CSRF_COOKIE, csrf)];
}

function attributesLine(spec: CookieSpec, value: string, maxAge: number): string {
  const httpOnly = spec.httpOnly ? '; HttpOnly' : '';
  return `${spec.name}=${value}; Path=/; Max-Age=${maxAge}; Secure${httpOnly}; SameSite=Lax`;
}

/**
 * 요청 Cookie 헤더 판독(설계 D4-5): ; 로 갈라 앞뒤 공백을 떼고 첫 = 로 이름 · 값을 가른다 — 값은 디코딩하지 않고 이름은 글자 그대로
 * 비교한다(접두 없는 옛 이름은 다른 이름이다). = 가 없거나 이름이 빈 조각은 건너뛴다. 반환 = 이름 → 값 목록(같은 이름이 둘 이상이면
 * 목록 길이 ≥ 2 — 무엇으로 볼지는 쓰는 자리가 정한다: __Host-jt_pkce 둘 = invalid_state).
 */
export function readCookies(header: string | null): ReadonlyMap<string, readonly string[]> {
  const jar = new Map<string, string[]>();
  if (header === null) return jar;
  for (const piece of header.split(';')) {
    const pair = piece.trim();
    const eq = pair.indexOf('=');
    if (eq <= 0) continue;
    const name = pair.slice(0, eq);
    const values = jar.get(name);
    if (values === undefined) jar.set(name, [pair.slice(eq + 1)]);
    else values.push(pair.slice(eq + 1));
  }
  return jar;
}

/**
 * __Host-jt_csrf 값 — 정확히 하나이고 소문자 16진 32자일 때만 그 값(계약 :31 · 설계 D4-5 · C-19 m). 없음 · 같은 이름 둘 이상 · 대문자 ·
 * 그 밖 꼴은 null(없는 것과 같다). 접두 없는 옛 이름은 다른 이름이라 보지 않는다.
 */
export function readCsrfCookie(request: Request): string | null {
  const values = readCookies(request.headers.get('cookie')).get(CSRF_COOKIE.name);
  return values !== undefined && values.length === 1 && CSRF_VALUE.test(values[0]) ? values[0] : null;
}

/** CSRF 판정(상태 변경 요청 — 계약 :31): 유효 꼴 CSRF 쿠키가 있고 x-csrf-token 헤더와 같다. 아니면 거짓(→ 403 csrf_mismatch). */
export function csrfMatches(request: Request): boolean {
  const cookie = readCsrfCookie(request);
  const header = request.headers.get(CSRF_HEADER);
  return cookie !== null && header !== null && sameText(cookie, header);
}

/** 글자열 같음 — 길이 확인 뒤 고정 길이 XOR 누적(값에 따라 일찍 끝나지 않는다 · 설계 C-10 — 순수 JS) */
function sameText(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i += 1) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}
