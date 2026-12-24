// apps/web/src/content/artifact-mode.ts — T091(D8 · 〔B-4〕): 생성 산출물의 모드 가드(순수 — I/O · 전역 상태 0).
// nodeEnv가 production인데 표식(src/generated/content/_content-gen.json)이 정확히 { owner: 'content-gen', mode: 'production' }(키 둘)이
//   아니면 고정 문구로 던진다 — next build가 development 산출(draft 포함)이나 표식 없는 산출로 프리렌더하지 못하게 한다(닫힌 쪽 —
//   사슬 밖 next build · 낡은 산출 재사용 경로). 그 밖 nodeEnv(development · test · 없음)에서는 아무것도 하지 않는다.
// 오류 문구에는 입력 값을 싣지 않는다. 시험: tests/notes.test.ts nt-1 · nt-2.

const OWNER = 'content-gen';
const PRODUCTION = 'production';
const MESSAGE = 'content artifacts were not generated in production mode (run the web build script)';

/** 표식이 정확히 production 생성기 표식인가 — 배열 아닌 객체 · 자기 열거 키가 owner · mode 둘뿐 · 값이 정확히 같다 */
function isProductionMarker(meta: unknown): boolean {
  if (typeof meta !== 'object' || meta === null || Array.isArray(meta)) return false;
  const keys = Object.keys(meta);
  if (keys.length !== 2 || !keys.includes('owner') || !keys.includes('mode')) return false;
  const marker = meta as { owner?: unknown; mode?: unknown };
  return marker.owner === OWNER && marker.mode === PRODUCTION;
}

export function assertArtifactMode(meta: unknown, nodeEnv: string | undefined): void {
  if (nodeEnv !== PRODUCTION) return;
  if (!isProductionMarker(meta)) throw new Error(MESSAGE);
}
