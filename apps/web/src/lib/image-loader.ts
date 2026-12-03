// apps/web/src/lib/image-loader.ts — T091(FR-030 · C21): next/image 커스텀 로더 — next.config.ts `images.loaderFile`이 고른다.
// 계약: contracts/bff-api.md 「이미지 로더」(T089 보정 2026-11-24 · T091 보정 2026-12-01 — K-1 · K-2 · K-3 · K-11 문장까지). 시험:
//   src/lib/gateway.test.ts G0-2 · G14(T089 — API 정본 = 그 파일 머리 :29–:30) · tests/image-fallback.test.ts il-5(C-22 · K-1) ·
//   il-6(K-2 · K-3 · K-11) · il-7(K-3 · K-11).
// 설계: specs/003-platform-foundation/design/t091-design.md D13(+ 컨트롤러 결정 K-1 · K-2 · K-3 · K-11 2026-11-30 — 정정 노트 1–3 · 12).
// 경로 판정(isSafeLocalPath)은 이미지 전용이다 — 계약 :55의 「같은 origin 경로」(return_to · Location)와 다른 판정이라 그 이름을 쓰지 않는다(렌즈 A RA-4).
// 순수 함수만 둔다 — 전역 fetch · console · import 0. 'use client' 지시문은 두지 않는다(loaderFile — 설계 D13).

/** 업로드 자산 원본의 origin(R2 + Cloudflare Image Transformations) */
const CDN_ORIGIN = 'https://cdn.joshuatech.dev';
/** 변환 URL 접두 — 뒤에 옵션 세그먼트 하나 · `/` · 원본 경로가 온다 */
const TRANSFORM_PREFIX = `${CDN_ORIGIN}/cdn-cgi/image/`;
const DEFAULT_QUALITY = 75;
/** 경로(루트 상대 src · cdn 원본의 접두 뒤 경로)를 풀어 볼 기준 origin(계약 K-2 · K-3 문면) — 예약 TLD `.invalid`(RFC 6761)라 실제 호스트와 겹치지 않는다 */
const PATH_PROBE_ORIGIN = 'https://jt.invalid';
/** Cloudflare 예약 경로 접두(대소문자 무관 — 계약 K-11 문면) */
const RESERVED_PATH_PREFIX = /^\/cdn-cgi\//i;
/** 첫 세그먼트에 `:`가 있는 경로(한 슬래시 `/https:/…` 포함 — 계약 K-11 문면) */
const FIRST_SEGMENT_COLON = /^\/[^/]*:/;

/** next/image가 로더에 넘기는 인자(next ImageLoaderProps와 같은 꼴 — 함께 오는 config는 읽지 않는다) */
type ImageLoaderInput = { src: string; width: number; quality?: number };

/**
 * 안전한 로컬 경로인가 — 이미지 전용 판정 — 계약 :55의 「같은 origin 경로」 정의(퍼센트 디코딩 · 2,048자 상한 · T092 gateway export)와
 * 다르다(정정 노트 3 · 렌즈 A RA-4 — return_to · Location 판정과 섞어 읽지 않는다). 계약 bff-api.md:100(K-2 · K-3 · K-11):
 * `/`로 시작 · `//`로 시작하지 않음 · 역슬래시 · 공백(U+0020) · C0 제어(U+0000–U+001F) · DEL(U+007F)이 없음 · WHATWG URL로
 * 풀어도 같은 origin이고 풀어 낸 경로(pathname)가 `//`로도, Cloudflare 예약 경로 `/cdn-cgi/`(대소문자 무관)로도 시작하지 않음.
 * 루트 상대 src와 cdn 원본의 접두 뒤 경로가 함께 쓴다.
 * 브라우저 URL 파서는 역슬래시를 `/`로 읽고 탭 · 줄바꿈을 지운다 — `/` 뒤 역슬래시 + 호스트 · `/<탭>/호스트` 꼴은 다른 호스트로 풀린다(K-2).
 * 점 세그먼트(`..` · `.` · `%2e%2e` 대소문자 무관)는 같은 origin으로 풀려도 `/..//호스트` · `/.//호스트`처럼 풀어 낸 경로를 `//`로
 * 시작하게 한다(K-3) — 그 경로가 다른 URL의 경로 자리(변환 URL의 원본 세그먼트)에 옮겨지면 스킴 상대 꼴이 된다.
 * 점 세그먼트 정상 꼴(`/a/../b.png` → `/b.png`)은 지난다.
 * 예약 경로(K-11): `/cdn-cgi/`는 모든 존 호스트에서 Cloudflare가 가로채는 경로다(중첩 변환 · 엣지 기능) — 점 세그먼트가 풀어 낸 꼴
 * (`/a/../cdn-cgi/…`)도 같다. 세그먼트 전체만 본다 — `/cdn-cgi.png` · `/images/cdn-cgi.png`는 지난다.
 * percent 인코딩(`%5C` · `%2F` · `%63dn-cgi` …)은 풀지 않는다 — 파서도 풀지 않아 경로 안에 머문다(그대로 허용 · Cloudflare가
 * 그 꼴을 어떻게 읽는지는 T093 측정 — 정정 노트 14).
 * `//` 검사를 먼저 두는 까닭: `//`(빈 호스트) 같은 꼴은 URL 생성자가 던지고, 그 오류 객체는 입력 값을 싣는다(Node: `input` 속성).
 * 문자 검사를 지난 입력에서 origin 비교가 거짓인 꼴은 알려진 것이 없다(파서가 기준 호스트를 이어받는다) — 계약 문면대로
 * 마지막 방어선으로 둔다.
 */
function isSafeLocalPath(path: string): boolean {
  if (!path.startsWith('/') || path.startsWith('//')) return false;
  for (let i = 0; i < path.length; i += 1) {
    const code = path.charCodeAt(i);
    if (code <= 0x20 || code === 0x5c || code === 0x7f) return false; // C0 제어 · 공백 · 역슬래시 · DEL
  }
  const resolved = new URL(path, PATH_PROBE_ORIGIN);
  return resolved.origin === PATH_PROBE_ORIGIN && !resolved.pathname.startsWith('//') && !RESERVED_PATH_PREFIX.test(resolved.pathname);
}

/**
 * 저장소 자산(루트 상대 경로 — 안전한 로컬 경로 · isSafeLocalPath)은 그대로 둔다 — 빌드 때 변형된다(FR-030). 닮은꼴은 던진다
 * (K-2 · K-3 · K-11).
 * cdn 원본(원문이 정확히 `https://cdn.joshuatech.dev/`로 시작 — 대문자 · 포트 · 사용자 정보 표기 · `blob:` 같은 다른 스킴은
 * 받지 않는다 · K-1 — URL origin 비교는 이것들을 통과시킨다)은 변환 URL로 바꾼다. 변환이 실패하면 Cloudflare가 원본으로
 * 리디렉션한다(onerror=redirect).
 * cdn 원본에 질의(`?`)나 조각(`#`)이 있으면 던진다(C-22 — 경로만 옮기면 다른 자원을 가리킨다 · 빈 `?` · `#`도 같다).
 * cdn 원본의 접두 뒤 경로(`https://cdn.joshuatech.dev`를 뗀 나머지 — `/`로 시작)도 안전한 로컬 경로여야 한다(K-3 · K-11) — 아니면
 * 변환 URL의 원본 세그먼트가 `//`로 시작하거나(접두 뒤 `//호스트` · `/<탭>/호스트` · `/` 뒤 역슬래시 + 호스트 · `/..//호스트`)
 * 예약 경로 `/cdn-cgi/`를 가리킨다(중첩 변환).
 * cdn 원본은 풀어 낸 경로의 첫 세그먼트에 `:`가 있어도 던진다(K-11 — `…dev/https://호스트/…`는 변환이 원본 세그먼트를 절대 URL
 * 원본으로 읽는 꼴 · 한 슬래시 `https:/` · 점 세그먼트가 풀어 낸 꼴 포함). 이 판정은 cdn 갈래에만 둔다(계약 문면 — 루트 상대 src는
 * 변환 URL에 옮겨지지 않는다). 뒤 세그먼트의 `:`(`/uploads/a:b.png`)는 지난다.
 * 변환 URL에는 WHATWG URL이 푼 경로를 옮긴다 — 점 세그먼트 정상 꼴은 풀린 경로가 되어 fallbackSrc 왕복이 원문과 다르다(받아들인다).
 * 그 밖(다른 호스트 · 접미 속임 · 스킴 상대 · 다른 스킴)도 던진다. 오류 메시지에는 src 값을 싣지 않는다.
 */
export default function imageLoader({ src, width, quality }: ImageLoaderInput): string {
  if (isSafeLocalPath(src)) return src;
  if (!src.startsWith(`${CDN_ORIGIN}/`)) {
    throw new TypeError('imageLoader: src must be a safe root-relative path or an https://cdn.joshuatech.dev/ URL');
  }
  if (src.includes('?') || src.includes('#')) {
    throw new TypeError('imageLoader: a cdn src must not carry a query or a fragment');
  }
  if (!isSafeLocalPath(src.slice(CDN_ORIGIN.length))) {
    throw new TypeError('imageLoader: the path of a cdn src must be a safe local path');
  }
  const { pathname } = new URL(src);
  if (FIRST_SEGMENT_COLON.test(pathname)) {
    throw new TypeError('imageLoader: the first path segment of a cdn src must not contain a colon');
  }
  return `${TRANSFORM_PREFIX}width=${width},quality=${quality ?? DEFAULT_QUALITY},format=auto,onerror=redirect${pathname}`;
}

/**
 * 변환 URL → 원본 URL. 정확히 변환 접두 + 옵션 세그먼트 하나 + `/` + 경로일 때만 원본(`https://cdn.joshuatech.dev/<경로>`)을
 * 돌려준다. 그 밖(cdn 원본 · 루트 상대 · 다른 호스트의 /cdn-cgi/image/ 꼴)은 null이다.
 */
export function fallbackSrc(url: string): string | null {
  if (!url.startsWith(TRANSFORM_PREFIX)) return null;
  const rest = url.slice(TRANSFORM_PREFIX.length);
  const slash = rest.indexOf('/');
  if (slash <= 0) return null;
  return `${CDN_ORIGIN}/${rest.slice(slash + 1)}`;
}
