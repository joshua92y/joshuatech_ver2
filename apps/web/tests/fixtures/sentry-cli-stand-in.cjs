'use strict';
// apps/web/tests/fixtures/sentry-cli-stand-in.cjs — T100 sn-6 기록 대역(시험 몫 · 제품 코드 0). sentry-hook-runner.mjs의 resolve 갈고리가
//   @sentry/bundler-plugins 11.23.0 build/cjs/core/cli.js의 require("sentry")(Sentry CLI 프로그래밍 SDK)를 이 파일로 돌린다.
// 꼴: createSentrySDK(options) → { release.<명령>(args) · sourcemap.<명령>(args) · run(args) } — 어댑터(cli.js SentryCliAdapter)가 부르는 그대로.
//   부름마다 실행기의 기록(globalThis.__jtSentryHook.cli)에 한 줄을 남기고 네트워크 · 자식 프로세스는 쓰지 않는다.
// 기록에는 값을 싣지 않는다: 토큰은 「env 값과 같음 · 다름 · 없음」만, 릴리스 이름은 「web@<GITHUB_SHA> · 가짜 git HEAD · 그 밖」만(비교는 이 프로세스 안에서).
// sourcemap upload: 디렉터리를 이 프로세스 cwd 기준으로 푼다(실제 CLI와 같다) — distDir 기준 상대 경로와 그 아래 파일 목록(업로드에 내놓인 파일)을 적는다.
// 실패 갈래(리뷰 r4 C3): 실행기 상태의 cliFail과 이름이 같은 부름은 기록(failed: true)한 뒤 고정 문구로 던진다 — 실제 CLI의 업로드 실패
//   (네트워크 · 자격 · 서버 오류)가 어댑터를 거쳐 번들러 플러그인에 닿는 자리와 같다.

const fs = require('node:fs');
const path = require('node:path');

/** 실행기가 만든 공유 상태(distDir · 기대 릴리스 · 가짜 HEAD · 기록 배열) */
function state() {
  const shared = globalThis.__jtSentryHook;
  if (shared === undefined) throw new Error('sn-6 stand-in: runner state missing');
  return shared;
}

/** root 아래 파일(상대 · / 구분 · 정렬). 없으면 빈 목록 */
function listFiles(root) {
  const out = [];
  const walk = (dir) => {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) walk(full);
      else out.push(path.relative(root, full).split(path.sep).join('/'));
    }
  };
  if (fs.existsSync(root)) walk(root);
  return out.sort();
}

/** 릴리스 이름의 종류(값 0) */
function releaseKind(value) {
  const shared = state();
  if (typeof shared.expectedRelease === 'string' && value === shared.expectedRelease) return 'web@GITHUB_SHA';
  if (value === shared.fakeHead) return 'git-head';
  return value === undefined ? 'none' : 'other';
}

/** 토큰의 종류(값 0) */
function tokenKind(token) {
  if (typeof token !== 'string' || token.length === 0) return 'none';
  return token === process.env.SENTRY_AUTH_TOKEN ? 'env' : 'other';
}

/** 디렉터리 → distDir 기준 상대 경로(밖이면 표지) */
function distRelative(directory) {
  const shared = state();
  const absolute = path.resolve(directory);
  const rel = path.relative(shared.distDir, absolute);
  if (rel === '' || rel.startsWith('..') || path.isAbsolute(rel)) return { absolute, label: '<outside distDir>' };
  return { absolute, label: rel.split(path.sep).join('/') };
}

function handle(name, args) {
  const shared = state();
  const fails = shared.cliFail === name;
  if (name === 'sourcemap.upload') {
    const { absolute, label } = distRelative(String(args?.directory));
    const files = listFiles(absolute);
    shared.cli.push({ call: name, release: releaseKind(args?.release), directory: label, files, ...(fails ? { failed: true } : {}) });
    if (fails) throw new Error('sn-6 stand-in: forced CLI failure');
    return { filesUploaded: files.filter((file) => file.endsWith('.map')).length };
  }
  shared.cli.push({ call: name, release: releaseKind(args?.orgVersion), ...(fails ? { failed: true } : {}) });
  if (fails) throw new Error('sn-6 stand-in: forced CLI failure');
  return {};
}

exports.createSentrySDK = function createSentrySDK(options) {
  state().cli.push({ call: 'client', token: tokenKind(options?.token) });
  const namespace = (ns) =>
    new Proxy(
      {},
      { get: (_target, method) => (typeof method === 'string' && method !== 'then' ? async (args) => handle(`${ns}.${method}`, args) : undefined) },
    );
  return new Proxy(
    {},
    {
      get: (_target, key) => {
        if (typeof key !== 'string' || key === 'then') return undefined;
        if (key === 'run') return async (args) => handle('run', args);
        return namespace(key);
      },
    },
  );
};
