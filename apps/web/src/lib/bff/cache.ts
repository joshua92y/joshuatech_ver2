// apps/web/src/lib/bff/cache.ts — isolate 메모리 캐시의 공장(계약 contracts/bff-api.md :33 · :78 · :89–:90 · 설계 t092 C-27 · D4-8).
// 두 isolate 캐시(폐기 확인 2 s · 교환 토큰)는 이 공장 하나로만 만든다 — 맨 Map을 캐시로 쓰지 않는다. 항목 수 상한은 공장의 인자로만
//   흐른다(gateway 쪽은 constants의 CACHE_MAX_ENTRIES를 넘긴다 — 이름과 export가 고정인 파일 · C-17).
// 넣을 때 새 키이고 크기가 상한이면 ① 만료 항목(expiresAt <= now)을 지우고 ② 그래도 상한이면 전부 비운 뒤 넣는다 — 크기 ≤ 상한이 늘
//   성립한다(잃는 것은 재조회 한 번). 이미 있는 키는 덮어쓴다(크기 그대로 — 비우지 않는다).
// 값은 문자열 · 수 · 불리언(과 그것들만 담은 평평한 객체)뿐이다(스트림 · Response · promise 0 — C-8 ⑤ · 형으로 막는다).
// 시계는 인자로 받는다 — 이 모듈은 주입 의존을 모른다(부르는 쪽이 주입된 시계의 값을 넘긴다). 이 모듈은 아무것도 가져오지 않는다.

/** 캐시에 둘 수 있는 원시 값 */
export type CacheScalar = string | number | boolean;

/** 캐시 값 — 원시 값 또는 원시 값만 담은 평평한 객체 */
export type CacheValue = CacheScalar | Readonly<Record<string, CacheScalar>>;

/** 항목 수 상한이 있는 만료 캐시(키 = 글자열) */
export interface BoundedCache<V extends CacheValue> {
  /** 항목이 있고 now < expiresAt이면 값 — 아니면 undefined(만료 항목은 읽을 때 지운다) */
  get(key: string, now: number): V | undefined;
  /** 넣기 — 이미 있는 키면 덮어쓴다. 새 키이고 크기가 상한이면 만료 항목을 지우고, 그래도 상한이면 비운 뒤 넣는다 */
  set(key: string, value: V, expiresAt: number, now: number): void;
  /** 지우기(항목이 없어도 된다) */
  delete(key: string): void;
  size(): number;
}

interface Entry<V> {
  readonly value: V;
  readonly expiresAt: number;
}

export function createBoundedCache<V extends CacheValue>(limit: number): BoundedCache<V> {
  const entries = new Map<string, Entry<V>>();
  return {
    get(key, now) {
      const entry = entries.get(key);
      if (entry === undefined) return undefined;
      if (now < entry.expiresAt) return entry.value;
      entries.delete(key);
      return undefined;
    },
    set(key, value, expiresAt, now) {
      if (!entries.has(key) && entries.size >= limit) {
        for (const [stale, entry] of entries) {
          if (entry.expiresAt <= now) entries.delete(stale);
        }
        if (entries.size >= limit) entries.clear();
      }
      entries.set(key, { value, expiresAt });
    },
    delete(key) {
      entries.delete(key);
    },
    size() {
      return entries.size;
    },
  };
}
