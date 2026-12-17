// apps/web/scripts/server-bundle-guard.mjs — T100(US7) 서버 번들 Sentry 가드.
//
// 무엇: 빌드 산출만 읽어 Worker(서버 번들)에 Sentry SDK 코드가 0임을 판정한다 — tasks.md T100 「서버 SDK 미포함으로 bundle-budget 영향 0 확인」의
//   단정 몫 · .claude/rules/web.md 서버 번들 금지 목록(`@sentry/nextjs` server side). Sentry는 브라우저 전용이다.
// 계약(정본) = apps/web/tests/server-bundle-guard.test.ts 머리 주석(T088 선례 — 인자 · 출력 · 종료 코드 · 오류 코드 · 시험 자리는 설계 C-11).
//   설계 = specs/003-platform-foundation/design/t100-design.md D8 「서버 번들 Sentry 가드」 · sg-*.
// 세 겹(한 겹만으로는 거짓 판정이 난다 — 설계 D8 「피해야 할 거짓 판정」):
//   (i)   .next/server 소스맵의 sources — Turbopack이 서버 청크에 이미 묶은 SDK(예: 'use client' 파일의 @sentry/nextjs import → SSR 청크)를 잡는다.
//         esbuild metafile에서는 이 코드가 .next/server/chunks/** 입력으로만 보이기 때문이다. 증거 0(맵이 있어야 하는 코드 파일 0 ·
//         모든 맵의 sources 합 0)은 판정 불가다 — 이 층이 아무것도 못 본 채 통과하지 않게 한다.
//   (ii)  OpenNext esbuild metafile(handler.mjs.meta.json)의 경로 — Next가 external로 남긴 뒤 esbuild가 Worker에 넣었거나 external로 남긴
//         Sentry 패키지를 잡는다.
//   (iii) Worker 텍스트의 SDK 런타임 표지 — 인라인 데이터(설정 define 문자열 · 인라인 매니페스트 문자열 = JSON 텍스트 문자열 리터럴)를 뺀
//         나머지에서 센다. Worker 텍스트를 '@sentry/'로 훑으면 래퍼가 설정에 더한 로더 경로 때문에 늘 걸린다(거짓 양성).
// bundle-budget(T088 시험 · T093 구현)과 따로 도는 검사다 — 예산 관문은 건드리지 않는다.
// 읽기만 한다: 빌드 · 파일 쓰기 · 네트워크 · 자식 프로세스 0. 검사 트리 안의 링크는 따라가지 않고 판정 불가로 끝낸다.
// T093 뒤 CI 연결(설계 D9 「build 뒤 검사 넷」 — deploy job · ci.yml web job에서 build 뒤 · deploy 전):
//   node scripts/server-bundle-guard.mjs --next .next --metafile .open-next/server-functions/default/apps/web/handler.mjs.meta.json
//     --worker <bundle-budget이 재는 dry-run outdir>
//   두 경로는 VD-T100-10 실빌드에서 확인한다. 래퍼의 sourcemaps.delete가 서버 맵까지 지우면 (i)이 map-missing(exit 2)으로 드러낸다.

import { lstatSync, readdirSync, readFileSync, realpathSync, statSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const PROG = 'server-bundle-guard';

/** (i) · (ii) 경로 바늘 — Sentry가 내는 두 npm 스코프. 경로는 %XX 한 번 디코딩 · 역슬래시 → '/' · 소문자 뒤에 본다 */
export const SENTRY_PATH_NEEDLES = Object.freeze(['@sentry/', '@sentry-internal/']);

/**
 * (iii) SDK 런타임 표지 — **잠정**. SDK 메타데이터 이름 접두(sentry.javascript.<sdk>)와 전역 운반체 키(globalThis.__SENTRY__).
 * 최종 목록은 VD-T100-10이 정한다: 실빌드 양성 짝(임시 'use client' 컴포넌트의 @sentry/nextjs import)에서 걸리고 음성 짝(정상 B 빌드)에서 0인 것.
 * 이 상수 한 곳에만 둔다(다른 파일 · CI가 목록을 따로 들지 않는다).
 */
export const SDK_RUNTIME_MARKERS = Object.freeze(['sentry.javascript.', '__SENTRY__']);

/** (i) · (iii) 코드 파일 확장자 */
export const CODE_EXTENSIONS = Object.freeze(['.js', '.mjs', '.cjs']);

/** (i) 맵 없이 지나가는 .js — 매니페스트 데이터(로컬 Turbopack 산출에서 맵 없는 .js는 *_client-reference-manifest.js · *-manifest.js뿐) */
const MANIFEST_JS_SUFFIX = '-manifest.js';

/** 걸림 때 stderr hit 줄의 최대 수(요약 줄의 수는 전체다) */
const MAX_HIT_LINES = 20;

/** 판정 불가 · 사용 오류 — code = 소문자 · 숫자 · '-' */
export class GuardError extends Error {
  constructor(code) {
    super(code);
    this.name = 'GuardError';
    this.code = code;
  }
}

// ── 글자 · 꼴 도우미 ────────────────────────────────────────────────────

const BACKSLASH = String.fromCharCode(0x5c);

const isPlainObject = (value) => value !== null && typeof value === 'object' && !Array.isArray(value);

/** 인쇄 가능 ASCII(0x20–0x7e) 밖 글자(코드 포인트 단위)를 '?'로 */
function asciiOnly(text) {
  let out = '';
  for (const ch of text) {
    const code = ch.codePointAt(0);
    out += code >= 0x20 && code <= 0x7e ? ch : '?';
  }
  return out;
}

const hasCodeExtension = (rel) => CODE_EXTENSIONS.some((ext) => rel.endsWith(ext));

/** 경로에 Sentry 스코프가 있는가 — %XX 한 번 디코딩(바이트 단위 · ASCII 바늘만 보므로 충분) · 역슬래시 → '/' · 소문자 */
export function pathHasSentry(path) {
  const decoded = String(path).replace(/%([0-9A-Fa-f]{2})/g, (_match, hex) => String.fromCharCode(Number.parseInt(hex, 16)));
  const normalized = decoded.split(BACKSLASH).join('/').toLowerCase();
  return SENTRY_PATH_NEEDLES.some((needle) => normalized.includes(needle));
}

// ── 파일 트리 ──────────────────────────────────────────────────────────

/** 인자로 받은 자리(링크면 따라간다 — 운영자가 고른 경로) */
function statOf(path) {
  return statSync(path, { throwIfNoEntry: false });
}

/**
 * root 아래 일반 파일의 상대 경로('/' 구분 · 디렉터리마다 이름순). 링크 · 정션 · 특수 파일은 따라가지 않고 GuardError('not-regular') —
 * 건너뛰면 그 너머의 코드를 못 본 채 통과하기 때문이다.
 */
function walkFiles(root) {
  const files = [];
  const visit = (dir, prefix) => {
    for (const name of readdirSync(dir).sort()) {
      const full = join(dir, name);
      const rel = prefix === '' ? name : `${prefix}/${name}`;
      const stat = lstatSync(full);
      if (stat.isSymbolicLink()) throw new GuardError('not-regular');
      if (stat.isDirectory()) visit(full, rel);
      else if (stat.isFile()) files.push(rel);
      else throw new GuardError('not-regular');
    }
  };
  visit(root, '');
  return files;
}

/** JSON 파일을 읽는다 — 읽기 · 해석 실패는 GuardError(code) */
function readJson(file, code) {
  try {
    return JSON.parse(readFileSync(file, 'utf8'));
  } catch {
    throw new GuardError(code);
  }
}

// ── (i) .next/server 소스맵 ────────────────────────────────────────────

/**
 * 소스맵의 sources — 평평한 맵은 sources(sourceRoot 접두 · null 항목 건너뜀), index map은 sections[].map을 재귀로(+ 최상위 sources가 있으면 그것도).
 * 꼴 오류는 GuardError('map-invalid').
 */
export function collectMapSources(map) {
  const out = [];
  collectInto(map, out);
  return out;
}

function collectInto(map, out) {
  if (!isPlainObject(map)) throw new GuardError('map-invalid');
  if (Object.hasOwn(map, 'sections')) {
    if (!Array.isArray(map.sections)) throw new GuardError('map-invalid');
    for (const section of map.sections) {
      if (!isPlainObject(section) || !isPlainObject(section.map)) throw new GuardError('map-invalid');
      collectInto(section.map, out);
    }
    // Turbopack index map은 최상위에 빈 sources를 함께 둔다(로컬 산출) — 있으면 같은 규칙으로 읽는다.
    if (Object.hasOwn(map, 'sources')) pushSources(map, out);
    return;
  }
  if (!Object.hasOwn(map, 'sources')) throw new GuardError('map-invalid');
  pushSources(map, out);
}

function pushSources(map, out) {
  if (!Array.isArray(map.sources)) throw new GuardError('map-invalid');
  const root = typeof map.sourceRoot === 'string' ? map.sourceRoot : '';
  for (const source of map.sources) {
    if (source === null) continue;
    if (typeof source !== 'string') throw new GuardError('map-invalid');
    out.push(root + source);
  }
}

/**
 * (i) <nextDir>/server의 .map을 전부 읽어 sources에 Sentry 경로가 있는 맵을 센다.
 * 맵(<코드 파일>.map)이 없는 코드 파일은 판정 불가(map-missing) — 이름이 '-manifest.js'로 끝나는 .js만 맵 없이 지나간다.
 * 증거 0으로는 통과하지 않는다(실패 쪽으로 닫힘 — Next · Turbopack 판이 바뀌어 서버 코드 자리나 맵 꼴이 달라지면 이 층이 아무것도 못 본 채
 * 통과하기 때문이다. 'use client' import → SSR 청크 누출을 확정적으로 잡는 층은 이것뿐이다):
 *   · 맵이 있어야 하는 코드 파일(면제 .js 밖)이 0 → server-empty — 매니페스트 .js · 짝 없는 맵은 서버 코드가 아니다.
 *   · 모든 맵의 sources 합(빈 문자열 · null 항목 제외)이 0 → map-sources-empty. 바닥은 트리 전체 합이다 — 실산출에도 sources 0인 맵이
 *     있어(로컬 Turbopack 산출 = 맵 60개 가운데 23개) 맵마다 두면 거짓으로 멈춘다.
 * hits = .next 기준 상대 경로('server/…').
 */
export function checkServerMaps(nextDir) {
  const serverDir = join(nextDir, 'server');
  if (statOf(nextDir)?.isDirectory() !== true) throw new GuardError('next-missing');
  const serverStat = lstatSync(serverDir, { throwIfNoEntry: false });
  if (serverStat?.isSymbolicLink() === true) throw new GuardError('not-regular');
  if (serverStat?.isDirectory() !== true) throw new GuardError('next-missing');

  const files = walkFiles(serverDir);
  const present = new Set(files);
  const needMaps = files.filter((rel) => hasCodeExtension(rel) && !rel.endsWith(MANIFEST_JS_SUFFIX));
  if (needMaps.length === 0) throw new GuardError('server-empty');
  for (const rel of needMaps) {
    if (!present.has(`${rel}.map`)) throw new GuardError('map-missing');
  }

  const maps = files.filter((rel) => rel.endsWith('.map'));
  const hits = [];
  let sourcePaths = 0;
  for (const rel of maps) {
    const sources = collectMapSources(readJson(join(serverDir, ...rel.split('/')), 'map-invalid'));
    sourcePaths += sources.filter((source) => source !== '').length;
    if (sources.some(pathHasSentry)) hits.push(`server/${rel}`);
  }
  if (sourcePaths === 0) throw new GuardError('map-sources-empty');
  return { maps: maps.length, mapHits: hits.length, hits };
}

// ── (ii) esbuild metafile ──────────────────────────────────────────────

/** entry.imports[].path를 paths에 더한다(imports 없음 = 빈 목록) — 꼴 오류는 metafile-invalid */
function addImportPaths(entry, paths) {
  if (!isPlainObject(entry)) throw new GuardError('metafile-invalid');
  if (!Object.hasOwn(entry, 'imports')) return;
  if (!Array.isArray(entry.imports)) throw new GuardError('metafile-invalid');
  for (const item of entry.imports) {
    if (!isPlainObject(item) || typeof item.path !== 'string') throw new GuardError('metafile-invalid');
    paths.add(item.path);
  }
}

/**
 * (ii) metafile이 이름 붙인 경로(inputs 키 · inputs[].imports[].path · outputs[].inputs 키 · outputs[].imports[].path — external 포함) 가운데
 * Sentry 경로를 센다(서로 다른 경로 단위). import의 original은 보지 않는다 — 번들에 실린 것은 해석된 path다.
 */
export function checkMetafile(file) {
  if (statOf(file)?.isFile() !== true) throw new GuardError('metafile-missing');
  const meta = readJson(file, 'metafile-invalid');
  if (!isPlainObject(meta) || !isPlainObject(meta.inputs)) throw new GuardError('metafile-invalid');
  const inputKeys = Object.keys(meta.inputs);
  if (inputKeys.length === 0) throw new GuardError('metafile-invalid');

  const paths = new Set(inputKeys);
  for (const key of inputKeys) addImportPaths(meta.inputs[key], paths);
  if (Object.hasOwn(meta, 'outputs')) {
    if (!isPlainObject(meta.outputs)) throw new GuardError('metafile-invalid');
    for (const output of Object.values(meta.outputs)) {
      if (!isPlainObject(output)) throw new GuardError('metafile-invalid');
      if (Object.hasOwn(output, 'inputs')) {
        if (!isPlainObject(output.inputs)) throw new GuardError('metafile-invalid');
        for (const key of Object.keys(output.inputs)) paths.add(key);
      }
      addImportPaths(output, paths);
    }
  }
  const hits = [...paths].filter(pathHasSentry).sort();
  return { inputs: inputKeys.length, metaHits: hits.length, hits };
}

// ── (iii) Worker 텍스트 ────────────────────────────────────────────────
//
// 인라인 데이터 = 디코딩 값이 JSON 객체 · 배열 텍스트인 문자열 리터럴. OpenNext는 Next 설정(define)과 매니페스트를
// JSON.stringify(JSON.stringify(…)) 꼴 문자열로 Worker에 넣는다(@opennextjs/cloudflare 1.20.19 bundle-server.js · load-manifest.js).
// 리터럴 경계를 찾으려고 주석 · 정규식 리터럴 · 템플릿 치환을 건너뛰며 훑는다(정규식 / 나눗셈은 앞 토큰으로 가른다).
// 판정이 흔들리면 덜 빼는 쪽으로 간다: JSON으로 해석되는 리터럴만 빼므로, 경계를 잘못 잡은 구간은 JSON이 아니어서 표지를 그대로 센다.

const CH = Object.freeze({
  TAB: 0x09,
  LF: 0x0a,
  VT: 0x0b,
  FF: 0x0c,
  CR: 0x0d,
  SPACE: 0x20,
  DQ: 0x22,
  HASH: 0x23,
  DOLLAR: 0x24,
  SQ: 0x27,
  RPAREN: 0x29,
  STAR: 0x2a,
  PLUS: 0x2b,
  MINUS: 0x2d,
  DOT: 0x2e,
  SLASH: 0x2f,
  LBRACKET: 0x5b,
  BACKSLASH: 0x5c,
  RBRACKET: 0x5d,
  BACKTICK: 0x60,
  LBRACE: 0x7b,
  RBRACE: 0x7d,
  NBSP: 0xa0,
  LS: 0x2028,
  PS: 0x2029,
  BOM: 0xfeff,
});

/** 뒤에 오는 '/'가 정규식 리터럴일 수 있는 키워드(식 자리) */
const KEYWORDS_BEFORE_EXPRESSION = new Set(['return', 'typeof', 'instanceof', 'in', 'of', 'new', 'delete', 'void', 'throw', 'case', 'do', 'else', 'yield', 'await']);

const isLineTerminator = (c) => c === CH.LF || c === CH.CR || c === CH.LS || c === CH.PS;
const isDigit = (c) => c >= 0x30 && c <= 0x39;
const isAsciiLetter = (c) => (c >= 0x41 && c <= 0x5a) || (c >= 0x61 && c <= 0x7a);

function isWhitespace(c) {
  if (c === CH.TAB || c === CH.VT || c === CH.FF || c === CH.SPACE || c === CH.NBSP || c === CH.BOM) return true;
  if (isLineTerminator(c)) return true;
  return c === 0x1680 || (c >= 0x2000 && c <= 0x200a) || c === 0x202f || c === 0x205f || c === 0x3000;
}

const isIdentStart = (c) => isAsciiLetter(c) || c === 0x5f || c === CH.DOLLAR || c === CH.HASH || (c >= 0x80 && !isWhitespace(c));
const isIdentPart = (c) => isIdentStart(c) || isDigit(c);
const isNumberPart = (c) => isDigit(c) || isAsciiLetter(c) || c === 0x5f || c === CH.DOT;
const isJsonWhitespace = (c) => c === CH.SPACE || c === CH.TAB || c === CH.LF || c === CH.CR;

/** 줄 끝(줄 바꿈 글자 앞)까지 건너뛴다 */
function skipLine(text, from) {
  let k = from;
  while (k < text.length && !isLineTerminator(text.charCodeAt(k))) k += 1;
  return k;
}

/** '…' · "…" 리터럴의 끝(닫는 따옴표 다음) — 줄 바꿈 · 끝에 닿으면 -1 */
function scanString(text, start, quote) {
  for (let k = start + 1; k < text.length; k += 1) {
    const c = text.charCodeAt(k);
    if (c === CH.BACKSLASH) {
      k += text.charCodeAt(k + 1) === CH.CR && text.charCodeAt(k + 2) === CH.LF ? 2 : 1;
      continue;
    }
    if (c === quote) return k + 1;
    if (c === CH.LF || c === CH.CR) return -1;
  }
  return -1;
}

/** 템플릿 한 조각: from(백틱 또는 치환을 닫는 '}' 다음)부터 닫는 백틱(end) · 치환 시작 '${'(subst) · 끝(eof) */
function scanTemplatePart(text, from) {
  for (let k = from; k < text.length; k += 1) {
    const c = text.charCodeAt(k);
    if (c === CH.BACKSLASH) {
      k += 1;
      continue;
    }
    if (c === CH.BACKTICK) return { kind: 'end', end: k + 1 };
    if (c === CH.DOLLAR && text.charCodeAt(k + 1) === CH.LBRACE) return { kind: 'subst', end: k + 2 };
  }
  return { kind: 'eof', end: text.length };
}

/** 정규식 리터럴의 끝(플래그 다음) — 줄 바꿈 · 끝에 닿으면 -1(정규식이 아니다) */
function scanRegex(text, start) {
  let inClass = false;
  for (let k = start + 1; k < text.length; k += 1) {
    const c = text.charCodeAt(k);
    if (isLineTerminator(c)) return -1;
    if (c === CH.BACKSLASH) {
      k += 1;
      continue;
    }
    if (c === CH.LBRACKET) inClass = true;
    else if (c === CH.RBRACKET) inClass = false;
    else if (c === CH.SLASH && !inClass) {
      let end = k + 1;
      while (end < text.length && isIdentPart(text.charCodeAt(end))) end += 1;
      return end;
    }
  }
  return -1;
}

const isHexText = (text, length) => text.length === length && /^[0-9A-Fa-f]+$/.test(text);

const SIMPLE_ESCAPES = new Map([
  ['n', String.fromCharCode(CH.LF)],
  ['r', String.fromCharCode(CH.CR)],
  ['t', String.fromCharCode(CH.TAB)],
  ['b', String.fromCharCode(0x08)],
  ['f', String.fromCharCode(CH.FF)],
  ['v', String.fromCharCode(CH.VT)],
]);
const LINE_CONTINUATIONS = new Set([CH.LF, CH.LS, CH.PS].map((c) => String.fromCharCode(c)));
const CR_TEXT = String.fromCharCode(CH.CR);
const LF_TEXT = String.fromCharCode(CH.LF);

/** 리터럴 본문(따옴표 안)의 이스케이프를 푼 값 — 옛 8진 · 깨진 이스케이프면 null(데이터 리터럴로 보지 않는다) */
function cook(raw) {
  if (!raw.includes(BACKSLASH)) return raw;
  let out = '';
  for (let k = 0; k < raw.length; k += 1) {
    const ch = raw[k];
    if (ch !== BACKSLASH) {
      out += ch;
      continue;
    }
    k += 1;
    if (k >= raw.length) return null;
    const e = raw[k];
    const simple = SIMPLE_ESCAPES.get(e);
    if (simple !== undefined) {
      out += simple;
    } else if (e === 'x') {
      const hex = raw.slice(k + 1, k + 3);
      if (!isHexText(hex, 2)) return null;
      out += String.fromCharCode(Number.parseInt(hex, 16));
      k += 2;
    } else if (e === 'u') {
      if (raw[k + 1] === '{') {
        const close = raw.indexOf('}', k + 2);
        const hex = close === -1 ? '' : raw.slice(k + 2, close);
        if (hex.length < 1 || hex.length > 6 || !/^[0-9A-Fa-f]+$/.test(hex) || Number.parseInt(hex, 16) > 0x10ffff) return null;
        out += String.fromCodePoint(Number.parseInt(hex, 16));
        k = close;
      } else {
        const hex = raw.slice(k + 1, k + 5);
        if (!isHexText(hex, 4)) return null;
        out += String.fromCharCode(Number.parseInt(hex, 16));
        k += 4;
      }
    } else if (e === '0' && !isDigit(raw.charCodeAt(k + 1))) {
      out += String.fromCharCode(0);
    } else if (isDigit(e.charCodeAt(0))) {
      return null;
    } else if (e === CR_TEXT) {
      if (raw[k + 1] === LF_TEXT) k += 1;
    } else if (!LINE_CONTINUATIONS.has(e)) {
      out += e;
    }
  }
  return out;
}

/** 값이 JSON 객체 · 배열 텍스트인가 */
function isJsonContainerText(value) {
  if (value === null) return false;
  let k = 0;
  while (k < value.length && isJsonWhitespace(value.charCodeAt(k))) k += 1;
  const first = value.charCodeAt(k);
  if (first !== CH.LBRACE && first !== CH.LBRACKET) return false;
  try {
    const parsed = JSON.parse(value);
    return parsed !== null && typeof parsed === 'object';
  } catch {
    return false;
  }
}

/**
 * 디코딩 값이 JSON 객체 · 배열 텍스트인 문자열 리터럴('…' · "…" · 치환 없는 `…`)의 [시작, 끝) 구간(따옴표 포함 · 오름차순).
 * 주석 · 정규식 리터럴 · 템플릿 치환(중첩 중괄호 포함)을 건너뛰며 훑는다.
 */
export function findInlineDataSpans(text) {
  const spans = [];
  const n = text.length;
  const templates = []; // 열린 치환 '${'마다 그 안의 중괄호 깊이
  let exprAllowed = true; // 다음 '/'가 정규식일 수 있는가(식 자리)
  let lastPunct = -1; // 바로 앞 토큰이 구두점이면 그 글자 코드
  let i = text.startsWith('#!') ? skipLine(text, 2) : 0;

  // 템플릿 조각 뒤 상태: 치환이 열리면 그 안은 식 자리다 — 다음 위치를 돌려준다
  const afterTemplatePart = (part) => {
    if (part.kind === 'subst') templates.push(0);
    exprAllowed = part.kind === 'subst';
    lastPunct = -1;
    return part.end;
  };

  while (i < n) {
    const c = text.charCodeAt(i);
    if (isWhitespace(c)) {
      i += 1;
      continue;
    }
    if (c === CH.SLASH) {
      const next = text.charCodeAt(i + 1);
      if (next === CH.SLASH) {
        i = skipLine(text, i + 2);
        continue;
      }
      if (next === CH.STAR) {
        const close = text.indexOf('*/', i + 2);
        i = close === -1 ? n : close + 2;
        continue;
      }
      if (exprAllowed) {
        const end = scanRegex(text, i);
        if (end !== -1) {
          i = end;
          exprAllowed = false;
          lastPunct = -1;
          continue;
        }
      }
      i += 1;
      exprAllowed = true;
      lastPunct = c;
      continue;
    }
    if (c === CH.SQ || c === CH.DQ) {
      const end = scanString(text, i, c);
      if (end === -1) {
        // 닫히지 않은 따옴표 — 그 글자만 넘긴다(유효한 코드에서는 생기지 않는다 — 앞의 판정이 흔들린 자리)
        i += 1;
      } else {
        if (isJsonContainerText(cook(text.slice(i + 1, end - 1)))) spans.push([i, end]);
        i = end;
      }
      exprAllowed = false;
      lastPunct = -1;
      continue;
    }
    if (c === CH.BACKTICK) {
      // 치환 없는 템플릿(첫 조각이 바로 닫힘)만 데이터 리터럴 후보다
      const part = scanTemplatePart(text, i + 1);
      if (part.kind === 'end' && isJsonContainerText(cook(text.slice(i + 1, part.end - 1)))) spans.push([i, part.end]);
      i = afterTemplatePart(part);
      continue;
    }
    if (c === CH.LBRACE) {
      if (templates.length > 0) templates[templates.length - 1] += 1;
      i += 1;
      exprAllowed = true;
      lastPunct = c;
      continue;
    }
    if (c === CH.RBRACE) {
      if (templates.length > 0 && templates[templates.length - 1] === 0) {
        // 치환을 닫는 '}' — 템플릿의 다음 조각으로 돌아간다
        templates.pop();
        i = afterTemplatePart(scanTemplatePart(text, i + 1));
        continue;
      }
      if (templates.length > 0) templates[templates.length - 1] -= 1;
      i += 1;
      exprAllowed = true;
      lastPunct = c;
      continue;
    }
    if (isIdentStart(c)) {
      let end = i + 1;
      while (end < n && isIdentPart(text.charCodeAt(end))) end += 1;
      const word = text.slice(i, end);
      exprAllowed = lastPunct !== CH.DOT && KEYWORDS_BEFORE_EXPRESSION.has(word);
      lastPunct = -1;
      i = end;
      continue;
    }
    if (isDigit(c) || (c === CH.DOT && isDigit(text.charCodeAt(i + 1)))) {
      let end = i + 1;
      while (end < n && isNumberPart(text.charCodeAt(end))) end += 1;
      i = end;
      exprAllowed = false;
      lastPunct = -1;
      continue;
    }
    if ((c === CH.PLUS || c === CH.MINUS) && text.charCodeAt(i + 1) === c) {
      // ++ · -- — 압축 코드에서는 후위(값 뒤)로 본다
      i += 2;
      exprAllowed = false;
      lastPunct = -1;
      continue;
    }
    exprAllowed = c !== CH.RPAREN && c !== CH.RBRACKET;
    lastPunct = c;
    i += 1;
  }
  return spans;
}

/** at이 오름차순 구간 목록의 어느 구간 안인가 */
function insideSpan(spans, at) {
  let lo = 0;
  let hi = spans.length - 1;
  while (lo <= hi) {
    const mid = (lo + hi) >> 1;
    const [start, end] = spans[mid];
    if (at < start) hi = mid - 1;
    else if (at >= end) lo = mid + 1;
    else return true;
  }
  return false;
}

/** 인라인 데이터 구간 밖의 SDK 런타임 표지 수 — counts = 표지별 · total = 합 */
export function scanWorkerText(text) {
  const spans = findInlineDataSpans(text);
  const counts = {};
  let total = 0;
  for (const marker of SDK_RUNTIME_MARKERS) {
    let count = 0;
    for (let at = text.indexOf(marker); at !== -1; at = text.indexOf(marker, at + 1)) {
      if (!insideSpan(spans, at)) count += 1;
    }
    counts[marker] = count;
    total += count;
  }
  return { total, counts };
}

/** (iii) Worker 디렉터리의 코드 파일(.js · .mjs · .cjs — 재귀)마다 표지를 센다. hits = (파일, 표지, 수) */
export function checkWorker(dir) {
  if (statOf(dir)?.isDirectory() !== true) throw new GuardError('worker-missing');
  const code = walkFiles(dir).filter(hasCodeExtension);
  if (code.length === 0) throw new GuardError('worker-empty');
  let markerHits = 0;
  const hits = [];
  for (const rel of code) {
    const { counts } = scanWorkerText(readFileSync(join(dir, ...rel.split('/')), 'utf8'));
    for (const marker of SDK_RUNTIME_MARKERS) {
      if (counts[marker] > 0) {
        markerHits += counts[marker];
        hits.push({ file: rel, marker, count: counts[marker] });
      }
    }
  }
  return { files: code.length, markerHits, hits };
}

// ── CLI ────────────────────────────────────────────────────────────────

const FLAGS = new Map([
  ['--next', 'next'],
  ['--metafile', 'metafile'],
  ['--worker', 'worker'],
]);

/** --next · --metafile · --worker 셋 다 한 번씩(순서 무관) — 그 밖은 GuardError('usage') */
function parseArgs(argv) {
  const values = new Map();
  for (let k = 0; k < argv.length; k += 2) {
    const name = FLAGS.get(argv[k]);
    const value = argv[k + 1];
    if (name === undefined || values.has(name) || value === undefined || value === '' || value.startsWith('--')) throw new GuardError('usage');
    values.set(name, value);
  }
  if (values.size !== FLAGS.size) throw new GuardError('usage');
  return { next: values.get('next'), metafile: values.get('metafile'), worker: values.get('worker') };
}

/** 세 층을 차례로 판정한다 — 어느 층이든 판정 불가면 GuardError(걸림보다 앞선다) */
export function runGuard(paths) {
  const maps = checkServerMaps(paths.next);
  const meta = checkMetafile(paths.metafile);
  const worker = checkWorker(paths.worker);
  const hitLines = [
    ...maps.hits.map((rel) => `maps ${rel}`),
    ...meta.hits.map((path) => `metafile ${path}`),
    ...worker.hits.map((hit) => `worker ${hit.file} marker=${hit.marker} count=${hit.count}`),
  ];
  return {
    maps: maps.maps,
    mapHits: maps.mapHits,
    metaInputs: meta.inputs,
    metaHits: meta.metaHits,
    workerFiles: worker.files,
    markerHits: worker.markerHits,
    pass: maps.mapHits + meta.metaHits + worker.markerHits === 0,
    hitLines,
  };
}

/** 요약 한 줄(개행 없음) */
export function formatSummary(r) {
  return `${PROG} maps=${r.maps} map_hits=${r.mapHits} meta_inputs=${r.metaInputs} meta_hits=${r.metaHits} worker_files=${r.workerFiles} marker_hits=${r.markerHits} result=${r.pass ? 'pass' : 'fail'}`;
}

/** CLI 본체 — { exitCode, out, err }(쓰기는 진입부가 한다) */
export function runCli(argv) {
  let result;
  try {
    const paths = parseArgs(argv);
    result = runGuard({ next: resolve(paths.next), metafile: resolve(paths.metafile), worker: resolve(paths.worker) });
  } catch (error) {
    const code = error instanceof GuardError ? error.code : 'unexpected';
    return { exitCode: 2, out: '', err: `${PROG}: error ${code}\n` };
  }
  const out = `${formatSummary(result)}\n`;
  if (result.pass) return { exitCode: 0, out, err: '' };
  const err = result.hitLines
    .slice(0, MAX_HIT_LINES)
    .map((line) => `${PROG}: hit ${asciiOnly(line)}\n`)
    .join('');
  return { exitCode: 1, out, err };
}

/**
 * 직접 실행됐는가 — import.meta.main(Node 22.18 · 24.2+)이 불리언이면 그 값, 없으면 argv[1]과 이 파일의 실경로를 비교한다
 * (packages/events/scripts/check-compat.mjs 선례 — 가드가 꺼져 조용히 통과하지 않게). import만으로는 돌지 않는다.
 */
function isEntryPoint() {
  if (typeof import.meta.main === 'boolean') return import.meta.main;
  const entry = process.argv[1];
  if (entry === undefined) return false;
  try {
    return realpathSync(entry) === realpathSync(fileURLToPath(import.meta.url));
  } catch {
    return false;
  }
}

if (isEntryPoint()) {
  const { exitCode, out, err } = runCli(process.argv.slice(2));
  if (out !== '') process.stdout.write(out);
  if (err !== '') process.stderr.write(err);
  process.exitCode = exitCode;
}
