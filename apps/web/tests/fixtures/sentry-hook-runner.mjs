// apps/web/tests/fixtures/sentry-hook-runner.mjs — T100 sn-6 자식 실행기(시험 몫 · 제품 코드 0). 짝 시험 = tests/sentry-config.test.ts sn-6.
// 사용: node --permission --allow-fs-read=* --allow-fs-write=<작업 폴더> sentry-hook-runner.mjs <next.config.ts 절대 경로> <픽스처 프로젝트 디렉터리>
//   <결과 JSON 경로> <픽스처 홈> [--dist=<distDir 이름 — 기본 .next>] [--probe-denied=<쓰기가 거부돼야 할 디렉터리>] [--cli-fail=<대역이 던질 부름>]
//   — 부모(시험)가 허용 목록 env(HOME · USERPROFILE · APPDATA · LOCALAPPDATA · OneDrive* · TEMP · TMP = 픽스처)와 사례 값만 넘긴다.
//   홈 격리는 이 프로세스 안에서 비교해 참 · 거짓만 적는다(HOME 류 env · HOMEDRIVE + HOMEPATH · os.homedir() = 픽스처 홈).
// 하는 일: ⓪ 쓰기 경계 탐침(리뷰 r4 C5 — --probe-denied가 있을 때): 권한 모델이 켜졌는지 · 프로젝트는 쓸 수 있고 탐침 디렉터리는 못 쓰는지
//   (process.permission.has) · 그 디렉터리에 파일 쓰기 · 디렉터리 만들기 · 부모가 둔 control.txt 지우기 · 자식 프로세스 생성을 실제로 해 보고
//   결과(오류 코드 또는 'ok')를 적는다 — 밖을 건드리는 시도는 이 탐침 디렉터리 하나에만 한다(실제 홈 0).
//   ① 자식 프로세스(child_process 일곱 함수)와 네트워크(fetch · http(s) · net · tls · dns)를 막고 시도를 적는다 — 예외 하나:
//   `git rev-parse HEAD`(execSync)는 가짜 HEAD를 돌려준다(체크아웃이 있는 빌드를 본뜬다 — 번들러 플러그인이 릴리스 이름을 git에서 찾는 갈래가
//   실제로 돌게) ② @sentry/bundler-plugins의 require("sentry")(Sentry CLI SDK)를 기록 대역 sentry-cli-stand-in.cjs로 돌린다(module.registerHooks)
//   ③ 실제 next.config.ts를 Node 형 지우기로 적재해 기본 내보내기(Next가 부르는 함수)를 phase-production-build로 부른다 ④ 결과의
//   compiler.runAfterProductionCompile을 Next 꼴 인자({ distDir: <프로젝트>/<--dist>(절대) · projectDir })로 부른다 — 훅이 던져도 ⑤까지 간다
//   (hookCompleted · hookError) ⑤ 훅 앞뒤 파일 목록(distDir 기준) · sourceMappingURL 주석이 남은 파일 · 프로젝트 전체 목록 · 주석(프로젝트 기준) ·
//   CLI 부름 · 막은 시도 · env 이름(값 0)을 결과 JSON에 쓴다.
// 결과에는 env 값을 싣지 않는다(토큰 · 릴리스 이름은 대역이 이 프로세스 안에서 비교한 종류만).

import { createRequire, registerHooks, syncBuiltinESMExports } from 'node:module';
import { fileURLToPath, pathToFileURL } from 'node:url';

const require = createRequire(import.meta.url);
const fs = require('node:fs');
const path = require('node:path');

const positional = process.argv.slice(2).filter((arg) => !arg.startsWith('--'));
const flags = new Map(
  process.argv
    .slice(2)
    .filter((arg) => arg.startsWith('--'))
    .map((arg) => {
      const eq = arg.indexOf('=');
      return eq === -1 ? [arg.slice(2), ''] : [arg.slice(2, eq), arg.slice(eq + 1)];
    }),
);
const [configPath, projectDir, resultPath, fixtureHome] = positional;
if (configPath === undefined || projectDir === undefined || resultPath === undefined || fixtureHome === undefined) throw new Error('sn-6 runner: arguments missing');
const unknownFlags = [...flags.keys()].filter((name) => !['dist', 'probe-denied', 'cli-fail'].includes(name));
if (unknownFlags.length > 0) throw new Error(`sn-6 runner: unknown flags ${unknownFlags.join(' ')}`);
const distName = flags.get('dist') || '.next';
const probeDenied = flags.get('probe-denied');

/** 오류 → 코드(없으면 이름) · 성공 → 'ok' */
const attempt = (fn) => {
  try {
    fn();
    return 'ok';
  } catch (error) {
    return typeof error?.code === 'string' ? error.code : error instanceof Error ? error.name : 'non-error throw';
  }
};

// ⓪ 쓰기 경계 탐침(C5) — 아래 ①이 child_process를 바꾸기 전에 실제 spawnSync로 생성 거부를 본다
let boundary;
if (probeDenied !== undefined && probeDenied !== '') {
  const permission = process.permission;
  const active = typeof permission === 'object' && permission !== null && typeof permission.has === 'function';
  const realSpawnSync = require('node:child_process').spawnSync;
  boundary = {
    permission: active,
    writableProject: active ? permission.has('fs.write', path.join(projectDir, 'probe')) : true,
    writableDenied: active ? permission.has('fs.write', path.join(probeDenied, 'probe')) : true,
    writeOutside: attempt(() => fs.writeFileSync(path.join(probeDenied, 'child.txt'), 'child')),
    mkdirOutside: attempt(() => fs.mkdirSync(path.join(probeDenied, 'child-dir'))),
    rmOutside: attempt(() => fs.rmSync(path.join(probeDenied, 'control.txt'))),
    spawn: attempt(() => {
      const spawned = realSpawnSync(process.execPath, ['-e', '0'], { stdio: 'ignore', windowsHide: true });
      if (spawned.error) throw spawned.error;
    }),
  };
}

/** 홈 격리(값 비교는 여기서 — 결과에는 이름별 참 · 거짓만) */
const homeChecks = {};
for (const name of ['HOME', 'USERPROFILE', 'APPDATA', 'LOCALAPPDATA', 'OneDrive', 'OneDriveConsumer', 'OneDriveCommercial']) {
  const value = process.env[name];
  homeChecks[name] = typeof value === 'string' && path.resolve(value) === path.resolve(fixtureHome);
}
for (const name of ['TEMP', 'TMP']) {
  const value = process.env[name];
  homeChecks[name] = typeof value === 'string' && path.resolve(value).startsWith(`${path.resolve(fixtureHome, '..')}${path.sep}`);
}
if (process.platform === 'win32') homeChecks.HOMEDRIVE_HOMEPATH = path.resolve(`${process.env.HOMEDRIVE ?? ''}${process.env.HOMEPATH ?? ''}`) === path.resolve(fixtureHome);
homeChecks.osHomedir = path.resolve(require('node:os').homedir()) === path.resolve(fixtureHome);

/** Next 16.4.6 build/index.js: distDir = join(projectDir, distDir 설정) — 이름은 --dist로 받는다(리뷰 r4 C2) */
const distDir = path.join(projectDir, distName);
/** 가짜 git HEAD(40자 — 값 아님 · 고정) */
const FAKE_HEAD = 'f'.repeat(40);

const state = {
  distDir,
  fakeHead: FAKE_HEAD,
  expectedRelease: process.env.GITHUB_SHA ? `web@${process.env.GITHUB_SHA}` : undefined,
  /** 대역이 기록한 뒤 던질 부름 이름(리뷰 r4 C3 — 예: sourcemap.upload) */
  cliFail: flags.get('cli-fail') || undefined,
  cli: [],
  childProcess: [],
  network: [],
  standInLoads: 0,
};
globalThis.__jtSentryHook = state;

// ① 자식 프로세스 · 네트워크 차단(시도는 명령 · 종류 이름만 적는다)
const childProcess = require('node:child_process');
const describeCommand = (name, args) => {
  if (name === 'exec' || name === 'execSync') return String(args[0]);
  if (name === 'fork') return `fork ${String(args[0])}`;
  return [String(args[0]), ...(Array.isArray(args[1]) ? args[1].map(String) : [])].join(' ');
};
for (const name of ['spawn', 'spawnSync', 'exec', 'execSync', 'execFile', 'execFileSync', 'fork']) {
  childProcess[name] = (...args) => {
    const command = describeCommand(name, args);
    state.childProcess.push(command);
    if (name === 'execSync' && command === 'git rev-parse HEAD') return Buffer.from(`${FAKE_HEAD}\n`);
    throw new Error('sn-6 runner: child process blocked');
  };
}
const blocked = (label) => () => {
  state.network.push(label);
  throw new Error('sn-6 runner: network blocked');
};
const http = require('node:http');
const https = require('node:https');
const http2 = require('node:http2');
const net = require('node:net');
const tls = require('node:tls');
const dns = require('node:dns');
http.request = blocked('http.request');
http.get = blocked('http.get');
https.request = blocked('https.request');
https.get = blocked('https.get');
http2.connect = blocked('http2.connect');
net.connect = blocked('net.connect');
net.createConnection = blocked('net.createConnection');
tls.connect = blocked('tls.connect');
dns.lookup = blocked('dns.lookup');
dns.resolve = blocked('dns.resolve');
globalThis.fetch = async () => {
  state.network.push('fetch');
  throw new Error('sn-6 runner: network blocked');
};
syncBuiltinESMExports();

// ② Sentry CLI SDK → 기록 대역(번들러 플러그인 안의 require("sentry")만)
const standIn = fileURLToPath(new URL('./sentry-cli-stand-in.cjs', import.meta.url));
registerHooks({
  resolve(specifier, context, nextResolve) {
    if (specifier === 'sentry' && String(context.parentURL ?? '').includes('/@sentry/bundler-plugins/')) {
      state.standInLoads += 1;
      return { url: pathToFileURL(standIn).href, format: 'commonjs', shortCircuit: true };
    }
    return nextResolve(specifier, context);
  },
});

/** root 아래 파일(상대 · / 구분 · 정렬) */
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

/** root 아래에서 sourceMappingURL 주석이 남은 js · css(목록은 listFiles 꼴) */
const withMappingComment = (root, files) =>
  files.filter((file) => /\.(?:js|mjs|cjs|css)$/.test(file)).filter((file) => /sourceMappingURL=/.test(fs.readFileSync(path.join(root, file), 'utf8')));

const describeError = (error) => (error instanceof Error ? `${error.name}: ${error.message}` : 'non-error throw');

const result = { ok: false, envNames: Object.keys(process.env).sort(), homeChecks, boundary };
try {
  // ③ 실제 next.config.ts → Next가 부르는 함수 → 래핑 결과
  const mod = await import(pathToFileURL(configPath).href);
  const config = await mod.default('phase-production-build', { defaultConfig: {} });
  const hook = config?.compiler?.runAfterProductionCompile;
  result.hookType = typeof hook;
  result.before = listFiles(distDir);
  // ④ Next 16.4.6 build/index.js가 부르는 꼴(metadata = { projectDir, distDir } — distDir = join(projectDir, distDir 설정)).
  //   훅이 던져도 ⑤를 적는다(맵 · 주석 상태는 훅 완료와 따로 본다 — sn-6c)
  if (typeof hook === 'function') {
    try {
      await hook({ distDir, projectDir });
      result.hookCompleted = true;
    } catch (error) {
      result.hookCompleted = false;
      result.hookError = describeError(error);
    }
  }
  // ⑤ 훅 뒤 상태(distDir 기준 · 프로젝트 기준)
  result.after = listFiles(distDir);
  result.mappingComments = withMappingComment(distDir, result.after);
  result.projectAfter = listFiles(projectDir);
  result.projectComments = withMappingComment(projectDir, result.projectAfter);
  result.ok = true;
} catch (error) {
  result.error = describeError(error);
}
result.cli = state.cli;
result.childProcess = state.childProcess;
result.network = state.network;
result.standInLoads = state.standInLoads;
fs.writeFileSync(resultPath, JSON.stringify(result));
