// apps/web/src/lib/bff/paths.ts — 경로 판정(계약 §같은 origin 경로 · 엔드포인트 표 proxy 행 · 설계 t092 D4-10).

import { PRINTABLE_ASCII, PROXY_MAP, RETURN_TO_MAX_LENGTH } from './constants';

/** 프록시 라우트의 원문 pathname 머리 */
const PROXY_PREFIX = '/api/proxy/';

/** login 질의에서 읽는 이름 */
const RETURN_TO = 'return_to';
/** return_to 원문에서 % 뒤가 16진 두 글자가 아닌 자리(깨진 퍼센트 인코딩 — 계약 §return_to만의 규칙 ②) */
const BROKEN_PERCENT = /%(?![0-9A-Fa-f]{2})/;

/** 「같은 origin 경로」에 올 수 없는 글자 — C0 제어 문자(탭 · CR · LF 포함) · 공백(0x20) · 역슬래시(0x5c) · DEL(0x7f) */
function isUnsafePathCode(code: number): boolean {
  return code <= 0x20 || code === 0x5c || code === 0x7f;
}

/**
 * 「같은 origin 경로」(return_to의 정의 — 디코딩한 값): / 로 시작하고 // 로 시작하지 않으며, 역슬래시 · 공백 · C0 제어 문자 · DEL이
 * 없고, 2,048자 이하이며, origin 기준 WHATWG URL 해석의 origin이 같고 그 pathname이 // 로 시작하지 않는다.
 * 출력 가능 ASCII는 여기서 보지 않는다 — return_to 규칙(login · callback 재검증)이 따로 본다.
 */
export function isSameOriginPath(decoded: string, origin: string): boolean {
  if (decoded.length === 0 || decoded.length > RETURN_TO_MAX_LENGTH) return false;
  if (decoded.charCodeAt(0) !== 0x2f || decoded.startsWith('//')) return false;
  for (let i = 0; i < decoded.length; i += 1) {
    if (isUnsafePathCode(decoded.charCodeAt(i))) return false;
  }
  let resolved: URL;
  try {
    resolved = new URL(decoded, origin);
  } catch {
    return false;
  }
  return resolved.origin === origin && !resolved.pathname.startsWith('//');
}

/** application/x-www-form-urlencoded 한 조각을 URLSearchParams 의미로 한 번 디코딩한다(+ 는 공백 · 깨진 % 는 그대로 남는다). */
function formDecode(raw: string): string {
  return new URLSearchParams(`v=${raw}`).get('v') ?? '';
}

/**
 * login의 return_to 판독(계약 §같은 origin 경로 · §return_to만의 규칙 · 설계 D4-10). 실패면 null(→ 400 invalid_return_to).
 * ① 이름이 return_to인 쌍을 센다(이름은 URLSearchParams 의미로 디코딩해 비교) — 0이면 / · 둘 이상이면 실패
 * ② 그 쌍의 원문 값이 비었거나 깨진 퍼센트 인코딩이 있으면 실패 ③ 값을 한 번 디코딩한다 ④ 출력 가능 ASCII가 아니면 실패
 * ⑤ 같은 origin 경로가 아니면 실패 ⑥ 결과 = origin 기준 WHATWG 해석의 pathname + search + hash(봉인 · callback Location의 값).
 * ④–⑥은 returnToLocation이 한다(callback의 재검증과 같은 판정).
 */
export function readReturnTo(rawUrl: string, origin: string): string | null {
  let count = 0;
  let raw = '';
  for (const pair of new URL(rawUrl).search.slice(1).split('&')) {
    if (pair === '') continue;
    const eq = pair.indexOf('=');
    if (formDecode(eq === -1 ? pair : pair.slice(0, eq)) !== RETURN_TO) continue;
    count += 1;
    raw = eq === -1 ? '' : pair.slice(eq + 1);
  }
  if (count === 0) return '/';
  if (count > 1 || raw === '' || BROKEN_PERCENT.test(raw)) return null;
  return returnToLocation(formDecode(raw), origin);
}

/**
 * return_to 값의 판정과 직렬화(계약 §return_to만의 규칙 ③ 뒤 · ④ · ⑥ — login의 디코딩한 값 · callback의 봉인 값이 함께 쓴다):
 * 출력 가능 ASCII이고 같은 origin 경로면 origin 기준 WHATWG 해석의 pathname + search + hash(봉인 · 302 Location의 값), 아니면 null.
 * 값을 디코딩하지 않는다 — callback은 봉인 값을 다시 디코딩하지 않고 이 판정에 그대로 넣는다(⑥).
 */
export function returnToLocation(value: string, origin: string): string | null {
  if (!PRINTABLE_ASCII.test(value) || !isSameOriginPath(value, origin)) return null;
  const resolved = new URL(value, origin);
  return `${resolved.pathname}${resolved.search}${resolved.hash}`;
}

/**
 * 프록시 정적 맵 판정 — 원문 pathname(요청 URL의 것 · 디코딩하지 않는다)이 /api/proxy/ + 맵의 자기 키 pod + 허용 경로 상수와
 * 글자 그대로 같고 메서드가 그 항목의 메서드일 때만 { pod, path }(path = 일치한 상수). 퍼센트 인코딩 · 끝 슬래시 · 대소문자 ·
 * ; 매개 변수 · 빈 세그먼트 변형은 글자 비교에서 떨어진다. 그 밖은 null(→ 404 not_found · 상류 0).
 */
export function matchProxyRoute(rawUrl: string, method: string): { pod: string; path: string } | null {
  let pathname: string;
  try {
    pathname = new URL(rawUrl).pathname;
  } catch {
    return null;
  }
  if (!pathname.startsWith(PROXY_PREFIX)) return null;
  const rest = pathname.slice(PROXY_PREFIX.length);
  const slash = rest.indexOf('/');
  if (slash <= 0) return null;
  const pod = rest.slice(0, slash);
  const path = rest.slice(slash);
  const target = PROXY_MAP.get(pod);
  if (target === undefined || target.paths.get(path) !== method) return null;
  return { pod, path };
}
