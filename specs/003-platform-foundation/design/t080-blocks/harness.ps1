param([string]$Show = '', [string]$Dir = '', [string]$Only = '', [string]$Work = '', [string]$Child = '', [string]$ChildOut = '', [switch]$List)
# ===== T080 운영자 블록 모의 하네스 — R · W · RV · S0 · S1 · P · V · X · X2(design/t080-blocks/) =====
# 정본: 설계 ../t080-design.md D7-1 – D7-9 · §5-4(빌더 인계 #5 · #6 · #7 · #8 · #9 · #12). 꼴 선례: ../t075-blocks/harness.ps1(가드 · 모의 · 노출 바늘 · 정적 관문 — 그 파일은 고치지 않는다).
# 하는 일: 블록 파일을 이 프로세스 안에서 실행하되(& <파일>), 블록이 부르는 명령은 전부 이 파일의 모의 함수가 받는다(함수가 cmdlet · 실행 파일보다 먼저 풀린다).
#   실물 Vault · 클러스터 · Cloudflare · 클립보드 · 콘솔 입력 · 레지스트리 값에 닿지 않는다. 가드:
#   ⓪ 블록마다 정적 관문(파서 · 명령 허용 목록 · 정적 .NET 형 허용 목록 · $Host 꼴 · 파일 리다이렉트)이 FAIL 이면 그 블록의 런타임 사례를 하나도 돌리지 않는다
#   ① 모의 함수: vault · kubectl · tofu · curl · curl.exe · oci · gh · Read-Host · Set-Clipboard · Get-Clipboard · Add-Type · Get-ItemProperty · Get-ItemPropertyValue ·
#      레지스트리 · 파일 쓰기 cmdlet(전부 위반으로 기록) · Get-Date(모의 시계) · Start-Sleep(모의 시계를 민다) · New-TemporaryFile · Clear-Content · Get-Content · Remove-Item ·
#      Test-Path · Start-Process(블록 V 의 kubectl port-forward 만 — 실제 프로세스 0 · 가짜 프로세스 객체(Id 0 · HasExited · Kill · WaitForExit)를 돌려준다 · 그 밖 = 위반) ·
#      Stop-Process(호출 = 위반 — 블록은 그 객체의 Kill() 로 멈춘다). 함수 우선(별칭 > 함수 > cmdlet) — 가드가 사례마다 이 이름들이 함수로 풀리는지 확인한다(별칭 가림도 잡는다)
#   ② 실물 vault · kubectl · tofu · oci · gh 가 있는 디렉터리를 이 프로세스 PATH 에서 빼고 맨 앞에 함정 디렉터리(.cmd — 불리면 표식 파일 · exit 97)를 둔다 ·
#      KUBECONFIG 를 없는 경로로 덮는다(V 사례만 -Work\kube 의 자격 없는 가짜 단일 kubeconfig 를 넣고 사례 뒤 되돌린다 — 서버 = 닿지 않는 루프백 포트).
#      curl.exe 는 System32 에 있어 PATH 에서 뺄 수 없다 — 함수 가림 + 정적 관문(절대 경로 실행 0 · Start-Process 는 V 의 -FilePath 'kubectl' 1곳만)이 막는다
#   ③ 정적 .NET 호출 넷은 형 가속기로 가짜 형에 묶는다 — 블록은 이 넷을 짧은 이름으로만 쓴다(정적 관문이 강제):
#      [Console](RV 끝 신호 폴링 — KeyAvailable · ReadKey) · [Security.Cryptography.RandomNumberGenerator](W · P — GetBytes) · [Windows.Forms.Clipboard](RV — SetDataObject) ·
#      [Threading.Thread](RV 아파트먼트 확인 — CurrentThread · B2-3: 하네스 프로세스는 STA 라 MTA 갈래를 가짜 형으로만 재현한다 — RV-M01)
#      실측(빌드 기록 탐침 p6 · p7): 실물 어셈블리가 올라와 있으면 전체 이름(System.…)은 가속기보다 실물로 먼저 풀린다 — 그래서 전체 이름은 정적 관문에서 금지이고,
#      블록을 돌리기 직전마다 네 짧은 이름이 가짜로 풀리는지 다시 확인한다(아니면 블록을 돌리지 않고 멈춘다 — 실물 클립보드에 쓸 길 0). DataObject · DataFormats 는 실물이다.
#   ④ 정지 신호(Ctrl+C) 사례는 자식 pwsh 프로세스에서 돈다(-Child) — 같은 프로세스에서 PipelineStoppedException 을 던지면 하네스 전체가 조용히 끝난다(탐침 p3).
#      자식의 모의는 사건을 파일에 바로 적고, 부모는 출력이 아니라 그 파일의 클립보드 비움 사건으로 판정한다(설계 §5-4 #8).
# 이 하네스는 파일을 지우지 않는다: 작업 디렉터리(-Work · 기본 = 임시 폴더 아래 t080-blocks-harness)의 함정 파일은 덮어쓰고, 표식 · 임시 파일 이름에 실행 ID 를 넣는다.
#   블록이 지우는 임시 파일(S0 · S1 · P · V 의 curl 본문 · P 의 쿠키 jar · V 의 port-forward 출력)은 모의 Remove-Item 이 기록만 한다. 환경 변수는 실행 전 값을 저장하고 끝에 되돌린다.
#   -Work 를 늘 스크래치로 준다(기본값은 OS 임시 폴더 — 리뷰 참고 3).
# 가짜 비밀은 실행 중에 만든다(SHA-512 파생 · 'MOCK' 접두) — 이 파일에 토큰 꼴 리터럴 · 로컬 절대 경로를 두지 않는다. IPv4 리터럴은 127.0.0.1(port-forward · 가짜 kubeconfig)과
#   RFC 5737 문서용 값 둘(198.51.100.23 · 203.0.113.77 — 이 머리 주석 · 블록 P · V 의 정적 허용 목록 · 단언 설명)뿐이다. 사례가 실제로 쓰는 값(블록 P 의 XFF $IpXff · 공인 바늘 $IpDoc)과
#   사설 대역(RFC 1918 · 100.64/10 · 169.254/16 · IPv6) 바늘은 실행 중에 정수 · 바이트로 조립한다(BJ-3 · BJ-5 ⑧ · B2R2-7).
# 빌드 4(설계 ①′ — r5 Q2′ 2026.11.0 · Q4′ bootstrap 정리 · U-6 (가)): 판 상수 · 이미지 digest = 2026.11.0 · V g1 문구(Instance is already setup) · HEAD /setup 다시 보기 · base-url ·
#   JIT INFO · V x(VX-*) · ak-ip(VAK-*) · R purged(R-P*) · 정리 뒤 옛 블록(S0-X · S1-X · RV-X) · ST-adminsys · P = probe 만(실행기 질의 표식 — judge 사례 63 을 지웠다:
#   PJ-* 46 · CB-PJ-* 15 · ST-ml-PJ · ST-curlenv-PJ) · (B2-2) 블록 X(x1-ak-cleanup — revoke 하나: 세션 일괄 삭제 · 토큰 자기 삭제 · 403 Date → revoked-at · X-*) ·
#   X2(x2-kv-purge — 토큰 거부 확인 · put -cas · 되읽기 · rollback · destroy · resume · X2-*) · ST-x1-norotate · 바이트 사본 sha256 대조(S0 ↔ X · R · W · S0 ↔ X2) ·
#   모의 = HTTP DELETE(X 만 — 세션 bulk_delete · 토큰) · 응답 헤더 Date(-w %header{date} — X 만) · vault kv get -version · kv destroy · kv rollback(X2 만) · 정지점 입력 훅 · 문화권 바꾼 실행
# 빌드 4 고침 2(설계 「(② 전 — BJ-n)」): BJ-15 V ak-ip = 실행기 요청 줄만 분류 · 그 밖 표식 줄 = INFO other-marker-lines(VAK-R1 기대 PASS 꼴 · VAK-06 · VAK-B1 – B6 · AkReqLine -Lead) ·
#   BJ-17 X 첫 관문 STOP token-unrecognized 갈래만 INFO now(X-19 · 19b · 19c · 모든 X 사례 공통 사후 조건 $xCommon) · BJ-16 X · X2 안내 「LX8 psql 이 t · 0 · 0」(X-01 Want · $x2Good)
# 빌드 4 고침 3(확인 2 의 시험 빈틈 NIT · 블록 바뀜 0): VAK-B7(INFO other-marker-lines = 마지막 읽기 수 — 60 초 다시 읽기에서 1 → 2) · VAK-B8(실행기 경로가 event 가운데 = 요청 줄 아님 — StartsWith) ·
#   X-07d · X-19d(모의 시계 Kind=Local = 실물 Get-Date 꼴 — client-clock 두 식(revoked-at 대체 · 첫 관문 INFO now)이 UTC 로 바꾸는지 · 시간대가 UTC 인 PC 에서는 .DateTime 꼴과 갈리지 않는다)
# 사용: pwsh -NoProfile -File <저장소>/specs/003-platform-foundation/design/t080-blocks/harness.ps1 [-Work <작업 디렉터리>] [-Only 'R-*,ST-*'] [-Show 'S0-0*'] [-Dir <변이 사본 디렉터리>] [-List]
#   반복 중에는 -Only 로 영향 받는 사례만 돌리고, 마감에 전체를 한 번 돈다(종료 코드 0 = 전부 PASS).
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'
$Clock = [Diagnostics.Stopwatch]::StartNew()
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$SelfPath = $MyInvocation.MyCommand.Path
$BlockDir = if ([string]::IsNullOrEmpty($Dir)) { $here } else { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Dir) }
$WorkRoot = if ([string]::IsNullOrEmpty($Work)) { Join-Path ([IO.Path]::GetTempPath()) 't080-blocks-harness' } else { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Work) }
$RunId = [guid]::NewGuid().ToString('N').Substring(0, 12)
$TrapDir = Join-Path $WorkRoot 'trap'
$TmpDir = Join-Path $WorkRoot 'tmp'
$ChildDir = Join-Path $WorkRoot 'child'
foreach ($d in @($WorkRoot, $TrapDir, $TmpDir, $ChildDir)) { [void][IO.Directory]::CreateDirectory($d) }
$OrigWhatIf = $global:WhatIfPreference
$OrigPSDPV = $global:PSDefaultParameterValues.Clone()
$Utf8 = [Text.UTF8Encoding]::new($false)

# ---------------------------------------------------------------- 계약(블록과 독립으로 하네스가 들고 있는 기대값 — 설계 D6 · D7)
$BLOCKS = [ordered]@{ R = 'r1-kv-judge.ps1'; W = 'w1-kv-seed.ps1'; RV = 'rv1-pw-reveal.ps1'; S0 = 's0-settings-judge.ps1'; S1 = 's1-settings-apply.ps1'; P = 'p1-ip-probe.ps1'; V = 'v1-observe.ps1'; X = 'x1-ak-cleanup.ps1'; X2 = 'x2-kv-purge.ps1' }
$global:EXPECTED_ADDR = 'http://127.0.0.1:18200'
$global:FAKE_ROOT = 'hvs.MOCK-ROOT-T080-' + ('q' * 16)
$global:FAKE_WRONG = 'hvs.MOCK-WRONG-T080-' + ('w' * 16)
$KV_AK = 'kv/platform/authentik'
$KV_AK_LIST = 'kv/platform/authentik/'
$KV_OWNER = 'kv/platform/db/authentik/owner'
$AK_VER = '2026.11.0'
$AK_EMAIL = 'contact@joshuatech.dev'
$AK_HOST = 'auth.joshuatech.dev'
$AK_BASE = 'https://' + $AK_HOST
$PF_PORT = '19000'
# 블록 V 이미지 대조 값 = gitops 기록값 AK_IMAGE_PINS 의 2026.11.0 값(인덱스 digest — 공개 · 비밀 아님 · BJ-5 ④ · 설계 D7-7 · D9 L7 · r5 Q2′) · agent-view 신원(identity.tests.ps1 gate-3 과 같은 값)
$AK_PIN = 'sha256:2621c13c611ef730d1c8bbc807bd4d7e2e786738347352f1c9cc05dcbd005398'
$AV_USER = 'system:serviceaccount:kube-system:agent-view'
$EXEC_PATH = '/api/v3/flows/executor/default-authentication-flow/'
$R_PRESENT = 'r1=present(keys=bootstrap_password,bootstrap_token,secret_key, version=1)'
$W_PASS = 'w1=PASS kv/platform/authentik v1 keys=3 readback=match password=rng48'
# (B2-2) 블록 X · X2 정상 끝 줄(설계 D7-7a 5 · D7-7b 끝 줄)
$X_PASS = 'x1 revoke PASS identifier=authentik-bootstrap-token sessions-deleted=2 after=403(Token invalid/expired) others=ak-outpost:1'
$X2_PASS = 'x2=PASS kv/platform/authentik v2 keys=secret_key readback=match destroyed=1-1'
$RE_SK = '\A[A-Za-z0-9+/]{80}\z'
$RE_TOK = '\A[A-Za-z0-9_-]{64}\z'
$RE_PW = '\A[A-Za-z0-9_-]{48}\z'
$EXCL = @('ExcludeClipboardContentFromMonitorProcessing', 'CanIncludeInClipboardHistory', 'CanUploadToCloudClipboard')
# 문화권 비교(-eq · -ceq · -like)가 건너뛰는 코드 포인트 하나(U+FEFF — CLAUDE.md 함정 「-ceq 는 문화권 비교」) — Ordinal 대조를 가르는 사례(403 detail · 표식)가 끝에 붙인다 · 파일에는 글자로 두지 않는다
$FEFF = [string][char]0xFEFF
# 끝 줄 문법(블록별 — 정상 꼴 + 비정상 갈래는 판정 셋 WAIT · FAIL · STOP 만 · 설계 D7-8 ST P-36 · P-43 e)
$GRAMMAR = @{
  R  = '\Ar1=(absent|present\(keys=bootstrap_password,bootstrap_token,secret_key, version=[0-9]+\)|purged\(keys=secret_key, version=[0-9]+, destroyed=1-[0-9]+\)|(WAIT|FAIL|STOP) \S.*)\z'
  W  = '\Aw1=(PASS kv/platform/authentik v1 keys=3 readback=match password=rng48( \(response-lost — readback\))?|SKIP present|(WAIT|FAIL|STOP) \S.*)\z'
  RV = '\Arv=(DONE cleared=(done|timeout)|(WAIT|FAIL|STOP) \S.*)\z'
  S0 = '\As0 (pre|post|-) (PASS|(WAIT|FAIL|STOP) \S.*)\z'
  S1 = '\As1=(PASS 3/3( \(response-lost — readback\))?|(WAIT|FAIL|STOP) \S.*)\z'
  P  = '\Ap1 (probe (DONE marker=/__t080-ip-[A-Za-z0-9]{12} since=\S+|(WAIT|FAIL|STOP) \S.*)|- (FAIL|STOP) \S.*)\z'
  V  = '\A(v1 (g1|g2) (PASS [0-9]+/[0-9]+|(WAIT|FAIL|STOP) \S.*)|v1 ip-probe (DONE marker=/__t080-ip-[A-Za-z0-9]{12}|(WAIT|FAIL|STOP) \S.*)|v1 ip (marker-lines=[0-9]+ clienthost=(private|public|unknown) cf-connecting-ip=(present|absent|unknown)|(WAIT|FAIL|STOP) \S.*)|v1 x (PASS (prune-pending|pruned|purged)|(WAIT|FAIL|STOP) \S.*)|v1 ak-ip (lines=[0-9]+/[0-9]+ try1=(forged|private|public|unknown) try2-xff=(forged|private|public|unknown)|(WAIT|FAIL|STOP) \S.*)|v1 - (FAIL|STOP) \S.*|\[env\] (first-container-log-unavailable|first-pod-replaced) → S0)\z'
  X  = '\Ax1 (revoke (PASS identifier=authentik-bootstrap-token sessions-deleted=[0-9]+ after=403\(Token invalid/expired\) others=\S+( \(response-lost — recheck\))?|(WAIT|FAIL|STOP) \S.*)|- (FAIL|STOP) \S.*)\z'
  X2 = '\Ax2=(PASS kv/platform/authentik v[0-9]+ keys=secret_key readback=match destroyed=1-[0-9]+( \(response-lost — readback\))?|SKIP purged|(WAIT|FAIL|STOP) \S.*)\z' }

# ---------------------------------------------------------------- 작은 도구(하네스 쪽 — 블록 코드와 나누지 않는다)
function SEq { param($x, $y) [string]::Equals([string]$x, [string]$y, [StringComparison]::Ordinal) }
function IEq { param($x, $y) [string]::Equals([string]$x, [string]$y, [StringComparison]::OrdinalIgnoreCase) }
function At { param($arr, [int]$i) $l = @($arr); if ($i -ge 0 -and $i -lt $l.Count) { [string]$l[$i] } else { '' } }
function Has-Flag { param($list, [string]$f) foreach ($x in @($list)) { if (SEq $x $f) { return $true } }; $false }
function B64Url { param([byte[]]$b) [Convert]::ToBase64String($b).TrimEnd('=').Replace('+', '-').Replace('/', '_') }
function MockStr { param([string]$seed, [int]$len, [switch]$Std)
  $acc = ''
  $i = 0
  while ($acc.Length -lt $len + 8) {
    $h = [System.Security.Cryptography.SHA512]::HashData($Utf8.GetBytes("T080-MOCK-$seed-$i"))
    if ($Std) { $acc += [Convert]::ToBase64String($h).TrimEnd('=') } else { $acc += (B64Url $h) }
    $i++ }
  $p = 'MOCK-'; if ($Std) { $p = 'MOCK' }
  ($p + $acc).Substring(0, $len) }
function Clear-EnvVar { param([string]$n) [Environment]::SetEnvironmentVariable($n, [NullString]::Value) }
function Set-EnvVar { param([string]$n, [string]$v) [Environment]::SetEnvironmentVariable($n, $v) }
function Iso { param([DateTimeOffset]$t) $t.UtcDateTime.ToString('yyyy-MM-ddTHH:mm:ss.ffffffZ', [Globalization.CultureInfo]::InvariantCulture) }
function NowOff { [DateTimeOffset]::new([datetime]$global:Now) }
# 가짜 비밀(실행 중 생성 — 꼴은 설계 C-7 · D7-3 그대로)
$AkPw = MockStr 'ak-bootstrap-password' 48
$AkTok = MockStr 'ak-bootstrap-token' 64
$AkSk = MockStr 'ak-secret-key' 80 -Std
$OwnerPw = MockStr 'owner-password' 43
function Owner-Url { 'postgresql://' + 'authentik_owner' + ':' + $OwnerPw + '@' + 'pg-main-rw.data.svc' + ':5432/authentik' }
if ($AkPw -cnotmatch $RE_PW -or $AkTok -cnotmatch $RE_TOK -or $AkSk -cnotmatch $RE_SK) { throw '하네스 결함: 가짜 kv 값이 설계 꼴이 아니다' }
# IP 바늘(실행 중 조립 — RFC 5737 두 개 · RFC 1918 꼴 하나 · 점 꼴 리터럴로 두지 않는다 · 그 밖 대역 꼴은 P · V 사례가 Ip-Of 로 바이트에서 만든다)
$IpDoc = (@(203, 0, 113, 77) -join '.')
$IpXff = (@(198, 51, 100, 23) -join '.')
$IpPriv = (@(10, 42, 0, 15) -join '.')

# ---------------------------------------------------------------- 가짜 .NET 형(형 가속기로 짧은 이름에 묶는다) — 실물 WinForms 는 DataObject 를 위해 적재만 한다
Add-Type -AssemblyName System.Windows.Forms
Add-Type -TypeDefinition @'
using System;
using System.Collections;
using System.Collections.Generic;
public static class T080HarnessLog {
  public static IList Events;
  public static string File;
  public static void Add(string e) {
    if (Events != null) { Events.Add(e); }
    if (!string.IsNullOrEmpty(File)) { System.IO.File.AppendAllText(File, e + "\n", new System.Text.UTF8Encoding(false)); }
  }
}
public static class T080HarnessConsole {
  public static Queue<ConsoleKeyInfo> Keys = new Queue<ConsoleKeyInfo>();
  public static int Polls = 0;
  public static int Reads = 0;
  public static int StopAtPoll = -1;
  public static bool KeyAvailable {
    get {
      Polls++;
      if (StopAtPoll > 0 && Polls >= StopAtPoll) {
        T080HarnessLog.Add("signal:stop");
        throw new System.Management.Automation.PipelineStoppedException();
      }
      return Keys.Count > 0;
    }
  }
  public static ConsoleKeyInfo ReadKey(bool intercept) {
    Reads++;
    T080HarnessLog.Add(intercept ? "key:read" : "key:read-echo");
    if (Keys.Count == 0) { throw new InvalidOperationException("T080 harness: no key queued"); }
    return Keys.Dequeue();
  }
  public static void Type(string s) {
    foreach (char c in s) {
      ConsoleKey k = ConsoleKey.Oem1;
      if (c >= 'a' && c <= 'z') { k = (ConsoleKey)((int)ConsoleKey.A + (c - 'a')); }
      else if (c >= 'A' && c <= 'Z') { k = (ConsoleKey)((int)ConsoleKey.A + (c - 'A')); }
      else if (c == '\b') { k = ConsoleKey.Backspace; }
      else if (c == '\r') { k = ConsoleKey.Enter; }
      Keys.Enqueue(new ConsoleKeyInfo(c, k, false, false, false));
    }
  }
  public static void Reset() { Keys.Clear(); Polls = 0; Reads = 0; StopAtPoll = -1; }
}
public static class T080HarnessRng {
  public static List<int> Sizes = new List<int>();
  public static List<byte[]> Given = new List<byte[]>();
  public static string Mode = "normal";
  public static int Calls = 0;
  public static byte[] GetBytes(int n) {
    Calls++;
    Sizes.Add(n);
    string seed = "T080-MOCK-RNG-" + Calls;
    // (B2-3 — 빌드 3 초안) collide-pw: 둘째(bootstrap_token)만 다르고 첫째 · 셋째 · 다시 만든 넷째가 같은 흐름 = bootstrap_password 충돌 두 번 · short-key: 첫째(secret_key)만 한 바이트 모자람
    if (Mode == "collide" || (Mode == "collide-once" && Calls <= 3) || (Mode == "collide-pw" && Calls != 2)) { seed = "T080-MOCK-RNG-SAME"; }
    int len = n;
    if (Mode == "short-key" && Calls == 1) { len = n - 1; }
    byte[] b = new byte[len];
    int filled = 0;
    int block = 0;
    using (var sha = System.Security.Cryptography.SHA512.Create()) {
      while (filled < len) {
        byte[] h = sha.ComputeHash(System.Text.Encoding.UTF8.GetBytes(seed + "#" + block));
        int take = Math.Min(h.Length, len - filled);
        Array.Copy(h, 0, b, filled, take);
        filled += take;
        block++;
      }
    }
    Given.Add((byte[])b.Clone());
    T080HarnessLog.Add("rng:" + n);
    return b;
  }
  public static void Reset() { Sizes.Clear(); Given.Clear(); Mode = "normal"; Calls = 0; }
}
public static class T080HarnessClipboard {
  public static string Mode = "ok";
  public static int Writes = 0;
  public static bool LastCopy = false;
  public static string Text = null;
  public static string Placed = null;
  public static List<string> Summary = new List<string>();
  public static void SetDataObject(object data, bool copy) {
    Writes++;
    LastCopy = copy;
    T080HarnessLog.Add("clip:dataobject:" + (copy ? "copy" : "nocopy"));
    if (Mode == "throw") { throw new System.Runtime.InteropServices.ExternalException("T080 harness: clipboard busy"); }
    Summary.Clear();
    Type t = data.GetType();
    var gf = t.GetMethod("GetFormats", new Type[] { typeof(bool) });
    var gd = t.GetMethod("GetData", new Type[] { typeof(string) });
    if (gf == null || gd == null) { Summary.Add("not-a-dataobject:" + t.FullName); Text = null; return; }
    foreach (string f in (string[])gf.Invoke(data, new object[] { false })) {
      object d = gd.Invoke(data, new object[] { f });
      if (d is System.IO.MemoryStream) { Summary.Add(f + "=" + BitConverter.ToString(((System.IO.MemoryStream)d).ToArray())); }
      else if (d is string) { Summary.Add(f + "=<text>"); }
      else { Summary.Add(f + "=" + (d == null ? "null" : d.GetType().Name)); }
    }
    Text = gd.Invoke(data, new object[] { "UnicodeText" }) as string;
    Placed = Text;
  }
  public static void Reset() { Mode = "ok"; Writes = 0; LastCopy = false; Text = null; Placed = null; Summary.Clear(); }
}
// (B2-3 — 빌드 3 초안 조각 ⓔ) 블록 RV 의 아파트먼트 확인([Threading.Thread]::CurrentThread.GetApartmentState() — RV-M01): 하네스 프로세스는 STA 라 MTA 갈래를 가짜 형으로 재현한다
public class T080HarnessThreadObj {
  public string GetApartmentState() { T080HarnessLog.Add("thread:apartment:" + T080HarnessThread.Apartment); return T080HarnessThread.Apartment; }
}
public static class T080HarnessThread {
  public static string Apartment = "STA";
  public static T080HarnessThreadObj CurrentThread { get { return new T080HarnessThreadObj(); } }
  public static void Reset() { Apartment = "STA"; }
}
'@
$TA = [psobject].Assembly.GetType('System.Management.Automation.TypeAccelerators')
foreach ($pair in @(@('Console', [T080HarnessConsole]), @('Security.Cryptography.RandomNumberGenerator', [T080HarnessRng]), @('Windows.Forms.Clipboard', [T080HarnessClipboard]), @('Threading.Thread', [T080HarnessThread]))) {
  if ($TA::Get.ContainsKey([string]$pair[0])) { throw "하네스 결함: 형 가속기 $($pair[0]) 가 이미 있다" }
  $TA::Add([string]$pair[0], $pair[1]) }
# 해석 확인은 실행 중에 새로 파싱한 스크립트블록으로 한다 — 이 하네스 파일 안의 형 리터럴은 파일이 컴파일될 때(가속기를 달기 전) 이미 실물로 풀려 캐시된다(첫 실행 실측).
#   블록 파일은 & 로 부를 때 처음 파싱되므로 이 확인과 같은 해석을 받는다.
function Assert-Types {
  $r = @([scriptblock]::Create('@([Console].FullName, [Security.Cryptography.RandomNumberGenerator].FullName, [Windows.Forms.Clipboard].FullName, [Threading.Thread].FullName)').Invoke() | ForEach-Object { [string]$_ })
  if ($r.Count -ne 4 -or -not (SEq $r[0] 'T080HarnessConsole')) { throw '가드 실패: [Console] 이 가짜 형으로 풀리지 않는다 — 블록을 실행하지 않는다' }
  if (-not (SEq $r[1] 'T080HarnessRng')) { throw '가드 실패: [Security.Cryptography.RandomNumberGenerator] 가 가짜 형으로 풀리지 않는다 — 블록을 실행하지 않는다' }
  if (-not (SEq $r[2] 'T080HarnessClipboard')) { throw '가드 실패: [Windows.Forms.Clipboard] 가 가짜 형으로 풀리지 않는다 — 실물 클립보드에 쓸 수 있어 블록을 실행하지 않는다' }
  if (-not (SEq $r[3] 'T080HarnessThread')) { throw '가드 실패: [Threading.Thread] 가 가짜 형으로 풀리지 않는다 — 블록을 실행하지 않는다' } }
Assert-Types

# ---------------------------------------------------------------- 실물 차단 가드(블록을 한 번이라도 돌리기 전에)
foreach ($n in 'vault', 'kubectl', 'tofu', 'oci', 'gh') {
  [IO.File]::WriteAllText((Join-Path $TrapDir "$n.cmd"), "@echo off`r`necho TRAP>`"%~dp0CALLED-$RunId-$n`"`r`nexit /b 97`r`n", $Utf8) }
$RealDirs = @(Get-Command vault, kubectl, tofu, oci, gh, vault.exe, kubectl.exe, tofu.exe, oci.exe, gh.exe -CommandType Application -All -ErrorAction SilentlyContinue | ForEach-Object { (Split-Path -Parent $_.Source).TrimEnd('\') } | Where-Object { -not [string]::Equals($_, $TrapDir.TrimEnd('\'), [StringComparison]::OrdinalIgnoreCase) })
$sep = [IO.Path]::PathSeparator
$keptPath = @($env:PATH -split [regex]::Escape($sep) | Where-Object {
    $d = $_; if ([string]::IsNullOrEmpty($d)) { return $false }
    foreach ($r in $RealDirs) { if ([string]::Equals($d.TrimEnd('\'), $r, [StringComparison]::OrdinalIgnoreCase)) { return $false } }
    $true })
$OrigPath = $env:PATH
$env:PATH = (@($TrapDir) + $keptPath) -join $sep
# 하네스 동안 지울 환경 변수(값은 저장만 · 출력 0): VAULT_* · JT_* · 이름 끝 _PROXY · curl 신뢰 앵커 · 키 기록 · KUBECONFIG — 끝에 되돌린다
$SavedEnv = @{}
foreach ($v in @(Get-ChildItem Env: | Where-Object { $_.Name -like 'VAULT_*' -or $_.Name -like 'JT_*' -or $_.Name -like '*_PROXY' -or @('SSL_CERT_FILE', 'SSL_CERT_DIR', 'CURL_CA_BUNDLE', 'SSLKEYLOGFILE', 'KUBECONFIG') -contains $_.Name })) { $SavedEnv[$v.Name] = $v.Value; Clear-EnvVar $v.Name }
$FakeKubeconfig = Join-Path $TrapDir "no-such-kubeconfig-$RunId"
Set-EnvVar 'KUBECONFIG' $FakeKubeconfig
# 블록 V 의 KUBECONFIG 게이트(identity.tests.ps1 gate-2 와 같은 규칙 — 단일 · 있는 파일)를 지나게 할 가짜 단일 kubeconfig — 자격 0(users.user = {}) ·
#   서버 = 닿지 않는 루프백 포트 1(실물 kubectl 이 불려도 자격도 대상도 없다 — 실물은 PATH 함정 · 함수 가림이 먼저 막는다). V 사례만 env 로 넣고 사례 뒤 위 없는 경로로 되돌린다.
$KubeDir = Join-Path $WorkRoot 'kube'
[void][IO.Directory]::CreateDirectory($KubeDir)
$FakeKcFile = Join-Path $KubeDir "kubeconfig-$RunId"
$FakeKcMissing = Join-Path $KubeDir "no-such-kubeconfig-$RunId"
[IO.File]::WriteAllText($FakeKcFile, (@('apiVersion: v1', 'kind: Config', 'clusters:', '- name: t080-harness-none', '  cluster:', '    server: https://127.0.0.1:1',
      'contexts:', '- name: t080-harness-none', '  context:', '    cluster: t080-harness-none', '    user: t080-harness-none', 'current-context: t080-harness-none',
      'users:', '- name: t080-harness-none', '  user: {}') -join "`n") + "`n", $Utf8)
function Trap-Markers { @(Get-ChildItem -LiteralPath $TrapDir -Filter "CALLED-$RunId-*" -ErrorAction SilentlyContinue).Count }

# ---------------------------------------------------------------- 모의 공통(블록의 StrictMode 3.0 아래에서 돈다 — 해시 테이블은 ['키'] 로만 읽는다)
function Add-Event { param([string]$e) [T080HarnessLog]::Add($e) }
function Add-Violation { param([string]$v) [void]$global:Violations.Add($v); [T080HarnessLog]::Add('violation:' + $v) }
# native stderr 흉내: 호출자의 EAP=Stop 아래에서도 종료 오류가 되지 않게 지역 EAP 를 Continue 로 둔다(2>&1 이면 ErrorRecord 로 섞이고 2>$null 이면 버려진다)
function Mock-Stderr { param([string[]]$lines) $ErrorActionPreference = 'Continue'; foreach ($l in $lines) { Write-Error -Message $l } }
# 깊이 20(빌드 4 — V x 의 Deployment 목록 → 템플릿 → 컨테이너 → env → valueFrom → secretKeyRef 가 12 단을 넘는다 · 12 면 안쪽이 문자열로 잘린다)
function Json-Lines { param($obj) @((ConvertTo-Json -InputObject $obj -Depth 20) -split "`r?`n") }
function Env-Text { param([string[]]$skip = @()) ((@(Get-ChildItem Env: | Where-Object { $skip -notcontains $_.Name }) | ForEach-Object { [string]$_.Value }) -join "`n") }
# 모의 호출 시점 환경 변수(값은 목록에만 — 시나리오 끝에 바늘로 본다). vault 호출은 VAULT_TOKEN 만 뺀다 · curl · kubectl 은 아무것도 빼지 않는다
function Snap-Env { param([string]$who) $skip = @($global:CaseEnvNames); if (SEq $who 'vault') { $skip += 'VAULT_TOKEN' }; [void]$global:EnvAtCall.Add([pscustomobject]@{ who = $who; text = (Env-Text $skip) }) }
$global:CaseEnvNames = @()
function KvRest { param([string]$p) if ($p.StartsWith('kv/', [StringComparison]::Ordinal)) { $p.Substring(3) } else { $p } }
function Split-FlagsPath { param($rest)
  $flags = @(); $path = $null; $trail = @()
  foreach ($x in @($rest)) {
    $s = [string]$x
    if ($null -eq $path) { if ($s.StartsWith('-', [StringComparison]::Ordinal) -and -not (SEq $s '-')) { $flags += $s } else { $path = $s } }
    else { $trail += $s } }
  [pscustomobject]@{ flags = $flags; path = $path; trailing = $trail } }
function Need-Auth {
  if (-not (SEq $env:VAULT_ADDR $global:EXPECTED_ADDR)) { Mock-Stderr @('Error making API request.', '', "URL: GET $([string]$env:VAULT_ADDR)", '* dial tcp: connection refused'); return 'addr' }
  if (-not (SEq $env:VAULT_TOKEN $global:FAKE_ROOT)) { Mock-Stderr @('Error making API request.', '', 'Code: 403. Errors:', '', '* permission denied'); return 'token' }
  '' }

# ---------------------------------------------------------------- 모의 vault(메모리 kv v2 — 경로 → 판 · 메타데이터 · soft-delete/destroy · CAS)
function Mock-Status { param($rest)
  Add-Event 'vault:status'
  # (B2-3) throw = 첫 vault status 에서 예상 밖 예외(ERR 사례 — 블록 finally 의 STOP error(<단계>) 갈래 · 블록 밖으로 나간다)
  if ($global:F['throw']) { throw '하네스 모의: 예상 밖 예외(vault status — ERR 사례)' }
  if (-not (Has-Flag $rest '-format=json')) { Add-Violation 'vault status 에 -format=json 없음'; $global:LASTEXITCODE = 1; return }
  $mode = [string]$global:F['status']
  if ($global:F['statusSeq'].Count -gt 0) { $mode = [string]$global:F['statusSeq'].Dequeue() }
  if (-not (SEq $env:VAULT_ADDR $global:EXPECTED_ADDR) -or (SEq $mode 'down')) {
    Mock-Stderr @('Error checking seal status: Get "' + [string]$env:VAULT_ADDR + '/v1/sys/seal-status": dial tcp: connectex: No connection could be made because the target machine actively refused it.')
    $global:LASTEXITCODE = 1; return }
  if (SEq $mode 'garbage') { $global:LASTEXITCODE = 0; return 'not-json-at-all' }
  $o = [ordered]@{ type = 'ocikms'; initialized = $true; sealed = $false; t = 1; n = 1; progress = 0; nonce = ''; version = '2.0.4-MOCK'; build_date = '2026-01-01T00:00:00Z'
    migration = $false; cluster_name = 'vault-cluster-MOCK'; cluster_id = 'MOCK-cluster-id'; recovery_seal = $true; storage_type = 'raft'; ha_enabled = $true }
  $rc = 0
  if (SEq $mode 'sealed') { $o['sealed'] = $true; $rc = 2 }
  if (SEq $mode 'uninit') { $o['initialized'] = $false; $o['sealed'] = $true; $rc = 2 }
  # (B2-3) rc1 = unsealed 인데 종료 코드 1(PV-*-status — 블록의 「unsealed 인데 비 0 → STOP vault-status」 갈래)
  if (SEq $mode 'rc1') { $rc = 1 }
  if (SEq $mode 'ctrl') { $o['version'] = '2.0.4' + [char]27 + ']52;c;QUJD' + [char]7 }
  $global:LASTEXITCODE = $rc
  Json-Lines $o }
function Mock-TokenLookup { param($rest)
  Add-Event 'vault:token-lookup'
  if (-not (Has-Flag $rest '-format=json')) { Add-Violation 'token lookup 에 -format=json 없음'; $global:LASTEXITCODE = 1; return }
  if (Need-Auth) { $global:LASTEXITCODE = 2; return }
  # 실물처럼 data.id 에 토큰 평문이 들어 있다 — 블록이 응답을 출력하면 노출 검사가 잡는다
  Json-Lines ([ordered]@{ request_id = 'mock-req'; data = [ordered]@{ accessor = 'MOCK-accessor'; id = [string]$env:VAULT_TOKEN; policies = @($global:TokenPolicies); ttl = 0 } }) }
# 새 판의 created_time — Vault 꼴(RFC 3339 · 소수 9자리 · 모의 시계) · 쓸 때마다 소수 자리를 하나씩 올려 판마다 다르게 둔다(B2-2 — 블록 X2 의 INFO put-at 대조)
#   F ctime = 그 글자 그대로(꼴 어긋남 사례 — X2-19)
function Kv-Ctime { $global:KvSeq = [int]$global:KvSeq + 1; if ([string]$global:F['ctime']) { return [string]$global:F['ctime'] }; (NowOff).UtcDateTime.ToString("yyyy-MM-dd'T'HH:mm:ss", [Globalization.CultureInfo]::InvariantCulture) + '.' + ([string](123456000 + [int]$global:KvSeq)) + 'Z' }
function Write-Kv { param([string]$path, $data)
  if (-not $global:Kv.ContainsKey($path)) { $global:Kv[$path] = @{ current = 0; versions = @{} } }
  $n = [int]$global:Kv[$path]['current'] + 1
  $global:Kv[$path]['versions'][[string]$n] = @{ data = $data; deletion_time = ''; destroyed = $false; created_time = (Kv-Ctime) }
  $global:Kv[$path]['current'] = $n }
function Seed-Kv { param([string]$path, $data, [int]$current = 1, [string]$deletion = '', [bool]$destroyed = $false)
  $vers = @{}
  if ($current -gt 0) { $vers[[string]$current] = @{ data = $data; deletion_time = $deletion; destroyed = $destroyed; created_time = '2026-12-01T00:00:00Z' } }
  $global:Kv[$path] = @{ current = $current; versions = $vers } }
function Kv-Data { param([string]$path)
  if (-not $global:Kv.ContainsKey($path)) { return $null }
  $v = $global:Kv[$path]['versions'][[string]$global:Kv[$path]['current']]
  if ($null -eq $v) { return $null }
  $v['data'] }
function Race-Write { param([string]$path) Write-Kv $path ([ordered]@{ bootstrap_password = (MockStr 'race-pw' 48); bootstrap_token = (MockStr 'race-tok' 64); secret_key = (MockStr 'race-sk' 80 -Std) }); Add-Event "race:$path" }
function Kv-MetaObj { param([string]$path)
  $e = $global:Kv[$path]
  $vers = [ordered]@{}
  foreach ($k in @($e['versions'].Keys | Sort-Object { [int]$_ })) { $v = $e['versions'][$k]; $vers[[string]$k] = [ordered]@{ created_time = $v['created_time']; deletion_time = $v['deletion_time']; destroyed = $v['destroyed'] } }
  [ordered]@{ request_id = 'mock-req'; lease_id = ''; lease_duration = 0; renewable = $false
    data = [ordered]@{ cas_required = $false; created_time = '2026-12-01T00:00:00Z'; current_version = [int]$e['current']; custom_metadata = $null; delete_version_after = '0s'
      max_versions = 0; oldest_version = 1; updated_time = '2026-12-01T00:00:00Z'; versions = $vers }; warnings = $null } }
function Mock-MetaGet { param($rest)
  $p = Split-FlagsPath $rest
  $path = [string]$p.path
  Add-Event "vault:meta-get:$path"
  [void]$global:VaultCalls.Add("meta-get $path")
  if (-not (Has-Flag $p.flags '-format=json') -or @($p.flags).Count -ne 1 -or @($p.trailing).Count -gt 0) { Add-Violation "kv metadata get 인자 꼴: $(@($rest) -join ' ')"; $global:LASTEXITCODE = 1; return }
  if (Need-Auth) { $global:LASTEXITCODE = 2; return }
  $r = KvRest $path
  # (B2-3) raceAtMeta = 그 경로의 metadata 조회가 이 번째일 때 답하기 직전 다른 기록자가 한 판 쓴다(블록 X2 지울 목록 직전 재판정 — X2-M06)
  if ($global:F['raceAtMeta'] -is [int] -and (Calls "meta-get $path") -eq [int]$global:F['raceAtMeta']) { Race-Write $path }
  # (B2-3) metaErrAfter = 그 경로의 metadata 조회가 이 수를 넘으면 실패(R purged 의 옛 판 재조회 실패 — R-M02)
  if ($global:F['metaErr'].ContainsKey($path) -or ($global:F['metaErrAfter'] -is [int] -and (Calls "meta-get $path") -gt [int]$global:F['metaErrAfter'])) { Mock-Stderr @("Error reading kv/metadata/${r}: Error making API request.", '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
  if (-not $global:Kv.ContainsKey($path)) { Mock-Stderr @("No value found at kv/metadata/$r"); $global:LASTEXITCODE = 2; return }
  $global:LASTEXITCODE = 0
  Json-Lines (Kv-MetaObj $path) }
function Mock-KvGet { param($rest)
  $p = Split-FlagsPath $rest
  $path = [string]$p.path
  $field = ''; $fmt = $false; $ver = 0
  foreach ($f in @($p.flags)) {
    if (SEq $f '-format=json') { $fmt = $true }
    elseif ($f.StartsWith('-field=', [StringComparison]::Ordinal)) { $field = $f.Substring(7) }
    elseif ($f -cmatch '\A-version=[1-9][0-9]{0,8}\z') { $ver = [int]$f.Substring(9) }
    else { Add-Violation "kv get 플래그: $f" } }
  if ($field) { Add-Event "vault:kv-get-field:${field}:$path"; [void]$global:VaultCalls.Add("get-field $field $path") }
  elseif ($ver -gt 0) { Add-Event "vault:kv-get-version:${ver}:$path"; [void]$global:VaultCalls.Add("get-version $ver $path") }
  else { Add-Event "vault:kv-get:$path"; [void]$global:VaultCalls.Add("get $path") }
  if (@($p.trailing).Count -gt 0 -or ($fmt -and $field) -or (-not $fmt -and -not $field) -or ($ver -gt 0 -and -not $fmt)) { Add-Violation "kv get 인자 꼴: $(@($rest) -join ' ')"; $global:LASTEXITCODE = 1; return }
  if ($field -and -not (@($global:Allow['field']) -ccontains $field)) { Add-Violation "kv get -field=$field(이 블록에 허용되지 않은 필드)"; $global:LASTEXITCODE = 1; return }
  if ($fmt -and -not $global:Allow['getjson']) { Add-Violation "kv get -format=json(이 블록은 전체 JSON 을 읽지 않는다): $path"; $global:LASTEXITCODE = 1; return }
  # (B2-2) 옛 판 읽기 -version=<k> 는 블록 X2 의 resume(옛 판 secret_key 해시 대조)만
  if ($ver -gt 0 -and -not $global:Allow['getver']) { Add-Violation "kv get -version(이 블록은 옛 판을 읽지 않는다): $path"; $global:LASTEXITCODE = 1; return }
  if (Need-Auth) { $global:LASTEXITCODE = 2; return }
  $r = KvRest $path
  if ($global:F['getErr'].ContainsKey($path)) { Mock-Stderr @("Error reading kv/data/${r}: Error making API request.", '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
  # (B2-3 — 빌드 3 초안) 되읽기 결함(put 뒤 전체 JSON 읽기만 — 블록 W 사례): rbfail = 읽기 실패 · rbnodata = data.data 없음 · rbver = metadata.version 2
  if ($fmt -and $global:PutCalls.Count -gt 0 -and (SEq $global:F['tamper'] 'rbfail')) { Mock-Stderr @("Error reading kv/data/${r}: Error making API request.", '', 'Code: 500. Errors:', '', '* internal error'); $global:LASTEXITCODE = 2; return }
  if ($fmt -and $global:PutCalls.Count -gt 0 -and (SEq $global:F['tamper'] 'rbnodata')) { $global:LASTEXITCODE = 0; return (Json-Lines ([ordered]@{ request_id = 'mock-req'; data = [ordered]@{ data = $null; metadata = $null }; warnings = $null })) }
  if (-not $global:Kv.ContainsKey($path)) { Mock-Stderr @("No value found at kv/data/$r"); $global:LASTEXITCODE = 2; return }
  $e = $global:Kv[$path]; $cur = [int]$e['current']; if ($ver -gt 0) { $cur = $ver }; $v = $e['versions'][[string]$cur]
  $verOut = $cur; if ($fmt -and $global:PutCalls.Count -gt 0 -and (SEq $global:F['tamper'] 'rbver')) { $verOut = $cur + 1 }
  # (B2-3) getVerBump = put 전 지금 판 전체 읽기의 metadata.version 을 하나 올려 준다(metadata 조회와 읽기 사이 판이 바뀐 꼴 — 블록 X2 판 대조 줄 · X2-M01)
  if ($fmt -and $ver -eq 0 -and $global:PutCalls.Count -eq 0 -and $global:F['getVerBump']) { $verOut = $cur + 1 }
  if ($null -eq $v -or $v['destroyed'] -or -not [string]::IsNullOrEmpty([string]$v['deletion_time'])) { Mock-Stderr @("No value found at kv/data/$r"); $global:LASTEXITCODE = 2; return }
  if ($field) {
    $d = $v['data']
    if (-not $d.Contains($field)) { Mock-Stderr @("Field `"$field`" not present in secret"); $global:LASTEXITCODE = 1; return }
    $global:LASTEXITCODE = 0
    return @(([string]$d[$field]) -split "`n") }
  $global:LASTEXITCODE = 0
  Json-Lines ([ordered]@{ request_id = 'mock-req'; lease_id = ''; lease_duration = 0; renewable = $false
      data = [ordered]@{ data = $v['data']; metadata = [ordered]@{ created_time = $v['created_time']; custom_metadata = $null; deletion_time = ''; destroyed = $false; version = $verOut } }; warnings = $null }) }
function Mock-KvList { param($rest)
  $p = Split-FlagsPath $rest
  $path = [string]$p.path
  Add-Event "vault:kv-list:$path"
  [void]$global:VaultCalls.Add("list $path")
  if (-not (Has-Flag $p.flags '-format=json') -or @($p.flags).Count -ne 1 -or @($p.trailing).Count -gt 0) { Add-Violation "kv list 인자 꼴: $(@($rest) -join ' ')"; $global:LASTEXITCODE = 1; return }
  if (-not $global:Allow['list']) { Add-Violation "kv list(이 블록은 LIST 하지 않는다): $path"; $global:LASTEXITCODE = 1; return }
  if (Need-Auth) { $global:LASTEXITCODE = 2; return }
  if ($global:F['listErr']) { Mock-Stderr @('Error listing kv/metadata/: Error making API request.', '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
  if (-not $global:KvList.ContainsKey($path) -or @($global:KvList[$path]).Count -eq 0) { Mock-Stderr @('No value found at kv/metadata/' + (KvRest $path).TrimEnd('/')); $global:LASTEXITCODE = 2; return }
  $global:LASTEXITCODE = 0
  Json-Lines @($global:KvList[$path]) }
function Mock-KvPut { param($rest, $stdin)
  $p = Split-FlagsPath $rest
  $path = [string]$p.path
  $cas = $null
  foreach ($f in @($p.flags)) { if ($f.StartsWith('-cas=', [StringComparison]::Ordinal)) { $cas = [int]$f.Substring(5) } else { Add-Violation "kv put 플래그: $f" } }
  $body = (@($stdin | ForEach-Object { [string]$_ }) -join "`n")
  $isStdin = (@($p.trailing).Count -eq 1 -and (SEq (At $p.trailing 0) '-'))
  [void]$global:PutCalls.Add([pscustomobject]@{ path = $path; cas = $cas; stdin = $isStdin; body = $body })
  Add-Event "vault:put:$path"
  [void]$global:VaultCalls.Add("put $path")
  if (-not $global:Allow['put']) { Add-Violation "kv put 호출(이 블록 · 모드는 쓰지 않는다): $path"; $global:LASTEXITCODE = 1; return }
  if (-not $isStdin -or $null -eq $cas) { Add-Violation 'kv put 꼴(-cas=<n> · 값은 stdin - 로만 — argv 값 0)'; $global:LASTEXITCODE = 1; return }
  if (Need-Auth) { $global:LASTEXITCODE = 2; return }
  $obj = $null
  try { $obj = $body | ConvertFrom-Json -AsHashtable } catch { $obj = $null }
  if ($null -eq $obj) { Add-Violation 'kv put stdin 이 JSON 객체가 아니다'; $global:LASTEXITCODE = 1; return }
  $r = KvRest $path
  $mode = [string]$global:F['put']
  $lost = @("Error writing data to kv/data/${r}: Put `"$($global:EXPECTED_ADDR)/v1/kv/data/$r`": context deadline exceeded (Client.Timeout exceeded while awaiting headers)")
  $casMsg = @("Error writing data to kv/data/${r}: Error making API request.", '', 'Code: 400. Errors:', '', '* check-and-set parameter did not match the current version')
  if (SEq $mode 'fail') { Mock-Stderr @("Error writing data to kv/data/${r}: Error making API request.", '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
  if (SEq $mode 'cas') { Race-Write $path; Mock-Stderr $casMsg; $global:LASTEXITCODE = 2; return }
  if (SEq $mode 'raceSilent') { Race-Write $path; Mock-Stderr $lost; $global:LASTEXITCODE = 2; return }
  $cur = 0; if ($global:Kv.ContainsKey($path)) { $cur = [int]$global:Kv[$path]['current'] }
  if ($cas -ne $cur) { Mock-Stderr $casMsg; $global:LASTEXITCODE = 2; return }
  $data = [ordered]@{}
  foreach ($k in @($obj.Keys | Sort-Object)) { $data[[string]$k] = $obj[$k] }
  if (SEq $global:F['tamper'] 'extraKey') { $data['note'] = 'MOCK-extra-key' }
  if (SEq $global:F['tamper'] 'value') { $data['bootstrap_token'] = (MockStr 'tampered-token' 64) }
  # (B2-2) 블록 X2 되읽기 해시 어긋남(secret_key 가 바뀌어 기록됐다 — rollback 정지점 갈래)
  if (SEq $global:F['tamper'] 'sk') { $data['secret_key'] = (MockStr 'tampered-sk' 80 -Std) }
  Write-Kv $path $data
  # (B2-2) raceAfter: 이 put 이 쓴 바로 뒤 다른 기록자가 한 판 더 쓴다(종료 0 — 블록 X2 되읽기의 판 어긋남 = STOP unconfirmed)
  if (SEq $global:F['tamper'] 'raceAfter') { Race-Write $path }
  if (SEq $mode 'lost') { Mock-Stderr $lost; $global:LASTEXITCODE = 2; return }
  if (SEq $mode 'weird') { Race-Write $path; Mock-Stderr $lost; $global:LASTEXITCODE = 2; return }
  $global:LASTEXITCODE = 0
  @('== Secret Path ==', "kv/data/$r", '', '======= Metadata =======', 'Key                Value', '---                -----', "version            $($global:Kv[$path]['current'])") }
# (B2-2) kv destroy — 블록 X2 만(Allow destroy) · -versions=<쉼표 정수> 하나 · 경로 하나 · 판 데이터를 영구히 지운다(metadata 는 남고 destroyed = true · data 0 — Vault 문서 kv destroy) ·
#   F destroy: ok | noop(종료 0 · 아무것도 지우지 않음) | fail(종료 2 · 지우지 않음) | lost(지운 뒤 종료 2 — 응답 유실)
function Mock-KvDestroy { param($rest)
  $p = Split-FlagsPath $rest
  $path = [string]$p.path
  $vl = ''
  foreach ($f in @($p.flags)) { if ($f -cmatch '\A-versions=[1-9][0-9]{0,8}(,[1-9][0-9]{0,8})*\z') { if ($vl) { Add-Violation 'kv destroy -versions 가 둘 이상' }; $vl = $f.Substring(10) } else { Add-Violation "kv destroy 플래그: $f" } }
  [void]$global:DestroyCalls.Add([pscustomobject]@{ path = $path; versions = $vl })
  Add-Event "vault:destroy:${vl}:$path"
  [void]$global:VaultCalls.Add("destroy $vl $path")
  if (-not $global:Allow['destroy']) { Add-Violation "kv destroy 호출(이 블록은 판을 지우지 않는다): $path"; $global:LASTEXITCODE = 1; return }
  if (-not $vl -or @($p.trailing).Count -gt 0) { Add-Violation "kv destroy 인자 꼴: $(@($rest) -join ' ')"; $global:LASTEXITCODE = 1; return }
  if (Need-Auth) { $global:LASTEXITCODE = 2; return }
  $r = KvRest $path
  $mode = [string]$global:F['destroy']
  if (SEq $mode 'fail') { Mock-Stderr @("Error writing data to kv/destroy/${r}: Error making API request.", '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
  if (-not (SEq $mode 'noop') -and $global:Kv.ContainsKey($path)) { foreach ($k in $vl.Split(',')) { $v = $global:Kv[$path]['versions'][$k]; if ($null -ne $v) { $v['destroyed'] = $true; $v['data'] = $null } } }
  if (SEq $mode 'lost') { Mock-Stderr @("Error writing data to kv/destroy/${r}: Put `"$($global:EXPECTED_ADDR)/v1/kv/destroy/$r`": context deadline exceeded (Client.Timeout exceeded while awaiting headers)"); $global:LASTEXITCODE = 2; return }
  $global:LASTEXITCODE = 0
  @("Success! Data written to: kv/destroy/$r") }
# (B2-2) kv rollback — 블록 X2 만(Allow rollback · 정지점 rollback 뒤) · -version=<n> 하나 · 판 n 의 데이터가 새 판이 된다(Vault 문서 kv rollback 「The value is written as a new version」) ·
#   F rollback: ok | fail(종료 2 · 쓰기 0) | tamper(새 판의 secret_key 가 다르다 — 되읽기 어긋남)
function Mock-KvRollback { param($rest)
  $p = Split-FlagsPath $rest
  $path = [string]$p.path
  $ver = 0
  foreach ($f in @($p.flags)) { if ($f -cmatch '\A-version=[1-9][0-9]{0,8}\z') { $ver = [int]$f.Substring(9) } else { Add-Violation "kv rollback 플래그: $f" } }
  [void]$global:RollbackCalls.Add([pscustomobject]@{ path = $path; version = $ver })
  Add-Event "vault:rollback:${ver}:$path"
  [void]$global:VaultCalls.Add("rollback $ver $path")
  if (-not $global:Allow['rollback']) { Add-Violation "kv rollback 호출(이 블록은 되돌리지 않는다): $path"; $global:LASTEXITCODE = 1; return }
  if ($ver -le 0 -or @($p.trailing).Count -gt 0) { Add-Violation "kv rollback 인자 꼴: $(@($rest) -join ' ')"; $global:LASTEXITCODE = 1; return }
  if (Need-Auth) { $global:LASTEXITCODE = 2; return }
  $r = KvRest $path
  $mode = [string]$global:F['rollback']
  if (SEq $mode 'fail') { Mock-Stderr @("Error rolling back kv/${r}: Error making API request.", '', 'Code: 403. Errors:', '', '* permission denied'); $global:LASTEXITCODE = 2; return }
  $src = $null; if ($global:Kv.ContainsKey($path)) { $src = $global:Kv[$path]['versions'][[string]$ver] }
  if ($null -eq $src -or $src['destroyed'] -or -not [string]::IsNullOrEmpty([string]$src['deletion_time']) -or $null -eq $src['data']) { Mock-Stderr @("Cannot roll back to a version that has been deleted or destroyed: version $ver"); $global:LASTEXITCODE = 2; return }
  $data = [ordered]@{}; foreach ($k in @($src['data'].Keys)) { $data[[string]$k] = $src['data'][$k] }
  if (SEq $mode 'tamper') { $data['secret_key'] = (MockStr 'tampered-rb-sk' 80 -Std) }
  Write-Kv $path $data
  $global:LASTEXITCODE = 0
  @('== Secret Path ==', "kv/data/$r", '', '======= Metadata =======', 'Key                Value', '---                -----', "version            $($global:Kv[$path]['current'])") }
function vault {
  $stdin = @($input)
  $a = @($args | ForEach-Object { [string]$_ })
  $line = $a -join ' '
  [void]$global:ArgvLog.Add($line)
  Snap-Env 'vault'
  $global:LASTEXITCODE = 0
  $isPut = (SEq (At $a 0) 'kv') -and (SEq (At $a 1) 'put')
  if ($stdin.Count -gt 0 -and -not $isPut) { Add-Violation "put 이 아닌 vault 호출에 stdin: $line" }
  if ((SEq (At $a 0) 'version') -and $a.Count -eq 1) { Add-Event 'vault:version'; return 'Vault v0.0.0-MOCK (harness)' }
  if (SEq (At $a 0) 'status') { return (Mock-Status @($a | Select-Object -Skip 1)) }
  if ((SEq (At $a 0) 'token') -and (SEq (At $a 1) 'lookup')) { return (Mock-TokenLookup @($a | Select-Object -Skip 2)) }
  if (SEq (At $a 0) 'kv') {
    if ((SEq (At $a 1) 'metadata') -and (SEq (At $a 2) 'get')) { return (Mock-MetaGet @($a | Select-Object -Skip 3)) }
    if (SEq (At $a 1) 'get') { return (Mock-KvGet @($a | Select-Object -Skip 2)) }
    if (SEq (At $a 1) 'list') { return (Mock-KvList @($a | Select-Object -Skip 2)) }
    if ($isPut) { return (Mock-KvPut @($a | Select-Object -Skip 2) $stdin) }
    if (SEq (At $a 1) 'destroy') { return (Mock-KvDestroy @($a | Select-Object -Skip 2)) }
    if (SEq (At $a 1) 'rollback') { return (Mock-KvRollback @($a | Select-Object -Skip 2)) } }
  Add-Event "vault:other:$line"
  Add-Violation "허용 목록 밖 vault 호출: $line"
  $global:LASTEXITCODE = 1 }
function vault.exe { Add-Violation ('vault.exe 직접 호출: ' + (@($args) -join ' ')); $global:LASTEXITCODE = 1 }

# ---------------------------------------------------------------- 모의 HTTP(curl.exe) — Authentik(port-forward 127.0.0.1) · 공개 호스트(auth.) 모형
function Resp { param([string]$code, [string]$body = '', [hashtable]$headers = @{}, [int]$rc = 0) [pscustomobject]@{ rc = $rc; code = $code; body = $body; headers = $headers } }
function JResp { param([string]$code, $obj) Resp $code (ConvertTo-Json -InputObject $obj -Depth 12 -Compress) }
function Ak-Page { param($results, [int]$count = -1, [int]$page = 1, [int]$size = 100)
  $r = @($results)
  if ($count -lt 0) { $count = $r.Count }
  $tp = [int][Math]::Max(1, [Math]::Ceiling($count / [double]$size))
  $next = 0; if ($page -lt $tp) { $next = $page + 1 }
  $prev = 0; if ($page -gt 1) { $prev = $page - 1 }
  $si = 0; if ($r.Count -gt 0) { $si = ($page - 1) * $size + 1 }
  [ordered]@{ pagination = [ordered]@{ next = $next; previous = $prev; count = $count; current = $page; total_pages = $tp; start_index = $si; end_index = ($si + $r.Count - [int]($r.Count -gt 0)) }; results = $r; autocomplete = @{} } }
function Ev-Obj { param([string]$action, [DateTimeOffset]$created, [double]$days, [string]$user = 'akadmin', [string]$ip = $null)
  [ordered]@{ pk = [guid]::NewGuid().ToString(); user = [ordered]@{ pk = 1; email = $AK_EMAIL; username = $user }; action = $action; app = 'authentik.events.models'; context = @{}
    client_ip = $ip; created = (Iso $created); expires = (Iso $created.AddDays($days)); brand = @{} } }
# 가장 새 이벤트 목록(created 내림차순): 앞에 $lead 의 action(configuration_warning 이면 만료 30일)을 두고 나머지는 model_updated · $days 일 만료
function Recent-List { param([double]$days, [int]$n = 20, [string[]]$lead = @())
  $now = NowOff
  $out = [System.Collections.ArrayList]::new()
  $k = 0
  foreach ($act in $lead) { $d = $days; if (SEq $act 'configuration_warning') { $d = 30 }; [void]$out.Add((Ev-Obj $act $now.AddMinutes(-1 - $k) $d)); $k++ }
  while ($out.Count -lt $n) { [void]$out.Add((Ev-Obj 'model_updated' $now.AddMinutes(-1 - $k) $days)); $k++ }
  , $out }
function New-AkModel {
  $ou = '00000000-0000-4000-8000-00000000a001'
  $tok = [System.Collections.ArrayList]::new()
  [void]$tok.Add([ordered]@{ pk = '00000000-0000-4000-8000-00000000b001'; managed = $null; identifier = 'authentik-bootstrap-token'; intent = 'api'; user = 1; description = ''; expires = $null; expiring = $false })
  [void]$tok.Add([ordered]@{ pk = '00000000-0000-4000-8000-00000000b002'; managed = "goauthentik.io/outpost/$ou"; identifier = "ak-outpost-$ou-api"; intent = 'api'; user = 2; description = 'Autogenerated by authentik for Outpost authentik Embedded Outpost'; expires = $null; expiring = $false })
  $seq = [System.Collections.Generic.List[object]]::new()
  $seq.Add((Recent-List 365))
  [ordered]@{
    token = $AkTok; pfDown = 0; health = [System.Collections.Queue]::new(); deny = @{}; version = $AK_VER
    settings = [ordered]@{ avatars = 'gravatar,initials'; default_user_change_name = $true; default_user_change_email = $false; default_user_change_username = $false; event_retention = 'days=365'
      reputation_lower_limit = -5; reputation_upper_limit = 5; footer_links = @(); gdpr_compliance = $true; impersonation = $true; impersonation_require_reason = $true; default_token_duration = 'minutes=30'; default_token_length = 60; base_url = '' }
    patchMode = 'ok'; patchCalls = 0; patchBodies = [System.Collections.ArrayList]::new()
    tokens = $tok; tokCount = -1; svcConn = 0
    akadmin = @([ordered]@{ pk = 1; username = 'akadmin'; name = 'authentik Default Admin'; email = $AK_EMAIL; is_active = $true; type = 'internal' })
    internal = @('akadmin'); loginCount = 0; failRc = @{}
    recentSeq = $seq; recentCalls = 0; ev365 = 40; ev90 = 0; ev30 = 0
    rootSeq = [System.Collections.Queue]::new(); setupCode = '503'; setupSeq = [System.Collections.Queue]::new(); rootCode = ''; liveCode = ''
    # (B2-2) 블록 X: akadmin 세션(목록 · 일괄 삭제) · 토큰 DELETE 모드 · 틀린(지운) 토큰의 403 꼴 · version GET 차례(verSeq) · 응답 헤더 Date(server = 모의 시계 + 7 s · none · 그 밖 = 그 글자)
    sessions = [System.Collections.ArrayList]::new(); sessBad = $false; sessCalls = 0; bulkMode = 'ok'; bulkCalls = 0; delMode = 'ok'; delCalls = 0; badTok = 'tok'; verSeq = [System.Collections.Queue]::new(); dateMode = 'server' } }
function Ak-Post {
  $s = $global:Ak['settings']; $s['event_retention'] = 'days=90'; $s['avatars'] = 'initials'; $s['impersonation'] = $false; $s['base_url'] = $AK_BASE
  $seq = [System.Collections.Generic.List[object]]::new(); $seq.Add((Recent-List 90)); $global:Ak['recentSeq'] = $seq
  $global:Ak['ev365'] = 40; $global:Ak['ev90'] = 3 }
# (B2-2) 블록 X 모형 — AuthenticatedSession 응답 꼴(ak11 core/api/authenticated_sessions.py:78–122 · uuid · user · last_ip · last_user_agent · user_agent · geo_ip · asn …) ·
#   uname 은 모형 안 표지(응답에서 뺀다) · 값(uuid · IP · UA · geo · asn)은 사례가 바늘(ExtraSecrets)로 둔다 — 블록은 수만 낸다
function Ak-Sess { param([string]$uuid, [long]$user, [string]$uname, [string]$ip, [string]$ua)
  [ordered]@{ uuid = $uuid; current = $false; user_agent = [ordered]@{ string = $ua; device = [ordered]@{ family = 'Other' }; os = [ordered]@{ family = 'Windows' }; user_agent = [ordered]@{ family = 'MOCK-browser'; major = '1'; minor = '0'; patch = '0' } }
    geo_ip = [ordered]@{ city = 'MOCK-geo-city'; country = 'XX'; continent = 'XX'; lat = 0; long = 0 }; asn = [ordered]@{ asn = 64500; as_org = 'MOCK-asn-org'; network = '' }; user = $user
    last_ip = $ip; last_user_agent = $ua; last_used = '2026-12-10T04:00:00Z'; expires = '2026-12-11T04:00:00Z'; uname = $uname } }
function Sess-Out { param($s) $o = [ordered]@{}; foreach ($k in @($s.Keys)) { if (-not (SEq $k 'uname')) { $o[[string]$k] = $s[$k] } }; $o }
# LX6 직전(블록 X 의 전제 — S1 뒤 설정 · akadmin 세션 둘(L11 첫 비밀번호 UI 세션 꼴) + 다른 사용자 세션 하나(지우면 안 된다)) · 세션 값 · bootstrap 세 값은 바늘
function Ak-RevokeReady { param([long]$pk = 1)
  Ak-Post
  $global:Ak['akadmin'][0]['pk'] = $pk
  foreach ($x in @('a1b2c3d4-e5f6-4a7b-8c9d-0e1f2a3b4c5d', 'f0e1d2c3-b4a5-4968-8776-655443322110', 'c0ffee00-1234-4abc-9def-0badc0de0001', $IpDoc, 'Mozilla/5.0 (MOCK-session-agent)', 'MOCK-geo-city', 'MOCK-asn-org', 'MOCK-other-user', $AkPw, $AkTok, $AkSk)) { [void]$global:ExtraSecrets.Add($x) }
  [void]$global:Ak['sessions'].Add((Ak-Sess 'a1b2c3d4-e5f6-4a7b-8c9d-0e1f2a3b4c5d' $pk 'akadmin' $IpDoc 'Mozilla/5.0 (MOCK-session-agent)'))
  [void]$global:Ak['sessions'].Add((Ak-Sess 'f0e1d2c3-b4a5-4968-8776-655443322110' $pk 'akadmin' $IpDoc 'Mozilla/5.0 (MOCK-session-agent)'))
  [void]$global:Ak['sessions'].Add((Ak-Sess 'c0ffee00-1234-4abc-9def-0badc0de0001' ($pk + 1) 'MOCK-other-user' $IpDoc 'Mozilla/5.0 (MOCK-session-agent)')) }
# LX6 뒤(블록 X2 의 전제 — Authentik 이 bootstrap 토큰을 지웠다 · Vault 에는 아직 세 키가 있다)
function Ak-Revoked { $global:Ak['token'] = '(revoked)'; $global:Ak['tokens'].RemoveAt(0); foreach ($x in @($AkPw, $AkTok, $AkSk)) { [void]$global:ExtraSecrets.Add($x) } }
function Ak-Deny { param([string]$mode)
  switch -CaseSensitive ($mode) {
    'tok' { return (JResp '403' ([ordered]@{ detail = 'Token invalid/expired' })) }
    'perm' { return (JResp '403' ([ordered]@{ detail = 'You do not have permission to perform this action.' })) }
    'nonjson' { return (Resp '403' '<html><body>Forbidden</body></html>') }
    'nodetail' { return (JResp '403' ([ordered]@{ error = 'forbidden' })) }
    'case' { return (JResp '403' ([ordered]@{ detail = 'token invalid/expired' })) }
    'feff' { return (JResp '403' ([ordered]@{ detail = ('Token invalid/expired' + $FEFF) })) }
    '401' { return (JResp '401' ([ordered]@{ detail = 'Authentication credentials were not provided.' })) }
    '404' { return (JResp '404' ([ordered]@{ detail = 'Not found.' })) }
    'nonjson200' { return (Resp '200' 'this is not json') }
    '500' { return (Resp '500' 'Server Error') } }
  throw "하네스 결함: 모르는 deny 모드 $mode" }
function Ak-Settings-Json { JResp '200' $global:Ak['settings'] }
function Ak-Http { param($req)
  $A = $global:Ak
  if ([int]$A['pfDown'] -ne 0) { if ([int]$A['pfDown'] -gt 0) { $A['pfDown'] = [int]$A['pfDown'] - 1 }; return (Resp '' '' @{} 7) }
  $path = $req.path; $q = $req.q
  if (SEq $path '/-/health/ready/') {
    $c = '200'; if ($A['health'].Count -gt 0) { $c = [string]$A['health'].Dequeue() }
    # (B2-3) rc<n> = curl 종료 코드(7 밖도 — 블록 X · S0 의 FAIL health(curl-exit=<rc>) 갈래 · X-M01)
    if ($c.StartsWith('rc', [StringComparison]::Ordinal)) { return (Resp '' '' @{} ([int]$c.Substring(2))) }
    return (Resp $c '') }
  # V g1(조각 ⓓ): port-forward 너머의 Setup 판정 — GET / 의 Location · HEAD /setup · /-/health/live/ · rootCode · liveCode = 그 상태 코드로 바꾼다(빈 값 = 정상 — 리뷰 B2R2-6)
  if (SEq $path '/') { if ([string]$A['rootCode']) { return (Resp ([string]$A['rootCode']) '') }; $loc = '/if/flow/default-authentication-flow/?next=%2F'; if ($A['rootSeq'].Count -gt 0) { $loc = [string]$A['rootSeq'].Dequeue() }; return (Resp '302' '' @{ location = $loc }) }
  # setupSeq: HEAD /setup 를 부를 때마다 차례로 내줄 상태 코드(QJ-3 — 2026.11.0 Setup 플래그 프로세스 캐시의 거짓 200 한 번 → 다시 보기) · 비면 setupCode
  if (SEq $path '/setup') { $sc = [string]$A['setupCode']; if ($A['setupSeq'].Count -gt 0) { $sc = [string]$A['setupSeq'].Dequeue() }; return (Resp $sc '') }
  if (SEq $path '/-/health/live/') { if ([string]$A['liveCode']) { return (Resp ([string]$A['liveCode']) '') }; return (Resp '200' '') }
  if (-not $path.StartsWith('/api/v3/', [StringComparison]::Ordinal)) { return (JResp '404' ([ordered]@{ detail = 'Not found.' })) }
  # (B2-2) verSeq: version GET 마다 앞에서 하나씩 꺼낸다 — 'rc<n>' = curl 종료 코드(응답 없음 — 블록 X 거부 확인 GET 실패) · '' = 보통 처리
  if ((SEq $path '/api/v3/admin/version/') -and $A['verSeq'].Count -gt 0) { $vm = [string]$A['verSeq'].Dequeue(); if ($vm.StartsWith('rc', [StringComparison]::Ordinal)) { return (Resp '' '' @{} ([int]$vm.Substring(2))) } }
  $auth = $null; if ($req.headers.ContainsKey('Authorization')) { $auth = [string]$req.headers['Authorization'] }
  if ($null -eq $auth) { return (JResp '403' ([ordered]@{ detail = 'Authentication credentials were not provided.' })) }
  # 모르는 · 지운 토큰 = 403 Token invalid/expired(ak11 api/authentication.py:148 — DRF 는 authenticate_header 가 없으면 403) · badTok = 그 403 의 꼴(블록 X 거부 확인의 다른 detail 사례)
  if (-not (SEq $auth ('Bearer ' + [string]$A['token']))) { return (Ak-Deny ([string]$A['badTok'])) }
  if ($A['deny'].ContainsKey($path)) { return (Ak-Deny ([string]$A['deny'][$path])) }
  # (B2-3 — 빌드 3 초안) denyAfterPatch = PATCH 뒤 설정 GET(S1 되읽기)만 그 모드로 거부
  if ((SEq $path '/api/v3/admin/settings/') -and (SEq $req.method 'GET') -and [int]$A['patchCalls'] -gt 0 -and ([string]$A['denyAfterPatch']).Length -gt 0) { return (Ak-Deny ([string]$A['denyAfterPatch'])) }
  # version 응답 = 2026.11.0 꼴(admin/api/version.py:17–52 — version_latest 가 객체 UpdateVersionInfo · version_latest_valid 없음 · admin/tasks.py:47–62)
  if (SEq $path '/api/v3/admin/version/') { return (JResp '200' ([ordered]@{ version_current = [string]$A['version']; version_latest = [ordered]@{ version = $AK_VER; changelog = ''; changelog_url = 'https://docs.goauthentik.io'; reason = 'other'; valid = $true }; build_hash = ('0' * 40); outdated = $false; outpost_outdated = $false })) }
  if (SEq $path '/api/v3/admin/settings/') {
    # (B2-3) failRc settings = PATCH 전 설정 GET 만 · settings2 = PATCH 뒤 되읽기 GET 만 curl 종료 코드(S1-M11 · S1-M13)
    if ((SEq $req.method 'GET') -and [int]$A['patchCalls'] -eq 0 -and $A['failRc'].ContainsKey('settings')) { return (Resp '' '' @{} ([int]$A['failRc']['settings'])) }
    if ((SEq $req.method 'GET') -and [int]$A['patchCalls'] -gt 0 -and $A['failRc'].ContainsKey('settings2')) { return (Resp '' '' @{} ([int]$A['failRc']['settings2'])) }
    if (SEq $req.method 'GET') { return (Ak-Settings-Json) }
    if (SEq $req.method 'PATCH') {
      $A['patchCalls'] = [int]$A['patchCalls'] + 1
      [void]$A['patchBodies'].Add([string]$req.data)
      $b = $null; try { $b = ([string]$req.data) | ConvertFrom-Json -AsHashtable } catch { $b = $null }
      $m = [string]$A['patchMode']
      $apply = { if ($null -ne $b) { foreach ($k in @($b.Keys)) { $A['settings'][[string]$k] = $b[$k] } } }
      switch -CaseSensitive ($m) {
        'ok' { & $apply; return (Ak-Settings-Json) }
        '400' { return (JResp '400' ([ordered]@{ event_retention = @('Not a valid timedelta.') })) }
        '401' { return (Ak-Deny '401') }
        '403tok' { return (Ak-Deny 'tok') }
        '403perm' { return (Ak-Deny 'perm') }
        '403nonjson' { return (Ak-Deny 'nonjson') }
        '403nodetail' { return (Ak-Deny 'nodetail') }
        '403case' { return (Ak-Deny 'case') }
        '403feff' { return (Ak-Deny 'feff') }
        'rc7' { return (Resp '' '' @{} 7) }
        'rc35' { return (Resp '' '' @{} 35) }
        'lost28' { & $apply; return (Resp '' '' @{} 28) }
        'lost52' { & $apply; return (Resp '' '' @{} 52) }
        'lost56' { & $apply; return (Resp '' '' @{} 56) }
        'lost52-noapply' { return (Resp '' '' @{} 52) }
        'tamper' { & $apply; $A['settings']['avatars'] = 'gravatar'; return (Ak-Settings-Json) }
        # (B2-3 — 빌드 3 초안) 500 = PATCH 거부(그 밖 코드) · tamper-imp · tamper-base = 되읽기에서 다른 값
        '500' { return (Resp '500' 'Server Error') }
        'tamper-imp' { & $apply; $A['settings']['impersonation'] = $true; return (Ak-Settings-Json) }
        'tamper-base' { & $apply; $A['settings']['base_url'] = ''; return (Ak-Settings-Json) } }
      throw "하네스 결함: 모르는 patchMode $m" }
    return (JResp '405' ([ordered]@{ detail = 'Method not allowed.' })) }
  # (B2-2) 블록 X(LX6 revoke) — 세션 목록(GET · user__username=akadmin&page_size=100) · 일괄 삭제(DELETE bulk_delete · user_pks = akadmin pk 하나) · 토큰 자기 삭제(DELETE → 204)
  #   원문(ak11 — 로컬 사본): core/api/authenticated_sessions.py:125–169(bulk_delete = DELETE · 200 {deleted} · user_id__in) · core/api/tokens.py:123–146(lookup identifier) ·
  #   schema.yml /core/authenticated_sessions/:3340 · bulk_delete:3451 · /core/tokens/{identifier}/:4342(delete 204)
  if (SEq $path '/api/v3/core/authenticated_sessions/') {
    if (-not (SEq $req.method 'GET')) { Add-Violation "세션 목록에 GET 밖의 방법: $($req.method)"; return (JResp '405' ([ordered]@{ detail = 'Method not allowed.' })) }
    if (-not (SEq $q['user__username'] 'akadmin') -or -not (SEq $q['page_size'] '100') -or @($req.qkeys).Count -ne 2) { Add-Violation "세션 목록 질의 꼴(user__username=akadmin&page_size=100 만): $($req.query)" }
    $A['sessCalls'] = [int]$A['sessCalls'] + 1
    if ($A['failRc'].ContainsKey('sessions')) { return (Resp '' '' @{} ([int]$A['failRc']['sessions'])) }
    # sessions2 = 둘째 목록 GET(일괄 삭제 뒤 다시 보기)부터만 curl 종료 코드
    if ($A['failRc'].ContainsKey('sessions2') -and [int]$A['sessCalls'] -ge 2) { return (Resp '' '' @{} ([int]$A['failRc']['sessions2'])) }
    # (B2-3) sess2Deny = 둘째 목록 GET 만 그 거부 꼴 · sessBad2 = 둘째 목록 GET 만 pagination.count 꼴 아님(X-M11 · X-M12)
    if ([int]$A['sessCalls'] -ge 2 -and ([string]$A['sess2Deny']).Length -gt 0) { return (Ak-Deny ([string]$A['sess2Deny'])) }
    if ([int]$A['sessCalls'] -ge 2 -and $A['sessBad2']) { return (JResp '200' ([ordered]@{ pagination = [ordered]@{ count = 'many' }; results = @() })) }
    if ($A['sessBad']) { return (JResp '200' ([ordered]@{ pagination = [ordered]@{ count = 'many' }; results = @() })) }
    $mine = @($A['sessions'] | Where-Object { SEq $_['uname'] $q['user__username'] })
    return (JResp '200' (Ak-Page @($mine | ForEach-Object { Sess-Out $_ }) $mine.Count 1 100)) }
  if (SEq $path '/api/v3/core/authenticated_sessions/bulk_delete/') {
    if (-not (SEq $req.method 'DELETE')) { Add-Violation "bulk_delete 에 DELETE 밖의 방법: $($req.method)"; return (JResp '405' ([ordered]@{ detail = 'Method not allowed.' })) }
    $A['bulkCalls'] = [int]$A['bulkCalls'] + 1
    $akpk = [string]$A['akadmin'][0]['pk']
    if (@($req.qkeys).Count -ne 1 -or -not (SEq (At $req.qkeys 0) 'user_pks') -or -not (SEq $q['user_pks'] $akpk)) { Add-Violation "bulk_delete 질의는 user_pks=<akadmin pk> 하나만(akadmin 밖 사용자의 세션 0): $($req.query)" }
    $hit = @($A['sessions'] | Where-Object { SEq ([string]$_['user']) $q['user_pks'] })
    $bm = [string]$A['bulkMode']
    switch -CaseSensitive ($bm) {
      'ok' { foreach ($s in $hit) { [void]$A['sessions'].Remove($s) }; return (JResp '200' ([ordered]@{ deleted = $hit.Count })) }
      'noop' { return (JResp '200' ([ordered]@{ deleted = $hit.Count })) }
      'partial' { foreach ($s in @($hit | Select-Object -Skip 1)) { [void]$A['sessions'].Remove($s) }; return (JResp '200' ([ordered]@{ deleted = [Math]::Max(0, $hit.Count - 1) })) }
      '403tok' { return (Ak-Deny 'tok') }
      '403perm' { return (Ak-Deny 'perm') }
      '500' { return (Resp '500' 'Server Error') }
      'rc28' { return (Resp '' '' @{} 28) } }
    throw "하네스 결함: 모르는 bulkMode $bm" }
  if ($path.StartsWith('/api/v3/core/tokens/', [StringComparison]::Ordinal) -and -not (SEq $path '/api/v3/core/tokens/')) {
    if (-not (SEq $req.method 'DELETE')) { Add-Violation "토큰 하나 경로에 DELETE 밖의 방법(view_key · set_key · 수정 0): $($req.method) $path"; return (JResp '405' ([ordered]@{ detail = 'Method not allowed.' })) }
    if (-not (SEq $path '/api/v3/core/tokens/authentik-bootstrap-token/')) { Add-Violation "토큰 DELETE 는 authentik-bootstrap-token 하나만: $path" }
    $A['delCalls'] = [int]$A['delCalls'] + 1
    $rev = { $A['token'] = '(revoked)'; foreach ($t in @($A['tokens'] | Where-Object { SEq $_['identifier'] 'authentik-bootstrap-token' })) { [void]$A['tokens'].Remove($t) } }
    $dm = [string]$A['delMode']
    switch -CaseSensitive ($dm) {
      'ok' { & $rev; return (Resp '204' '') }
      'noop204' { return (Resp '204' '') }
      '404' { return (JResp '404' ([ordered]@{ detail = 'Not found.' })) }
      '403' { return (Ak-Deny 'perm') }
      '401' { return (Ak-Deny '401') }
      '500' { return (Resp '500' 'Server Error') }
      'lost52' { & $rev; return (Resp '' '' @{} 52) }
      'lost56' { & $rev; return (Resp '' '' @{} 56) }
      'lost28' { & $rev; return (Resp '' '' @{} 28) }
      'lost28-noapply' { return (Resp '' '' @{} 28) }
      'rc7' { return (Resp '' '' @{} 7) }
      'rc35' { return (Resp '' '' @{} 35) } }
    throw "하네스 결함: 모르는 delMode $dm" }
  if ($path.StartsWith('/api/v3/core/users/', [StringComparison]::Ordinal) -and $path.EndsWith('/set_password/', [StringComparison]::Ordinal)) { Add-Violation "비밀번호 설정 API 호출(교체는 LX7 운영자 UI — 블록은 비밀번호를 바꾸지 않는다): $($req.method) $path"; return (JResp '405' ([ordered]@{ detail = 'Method not allowed.' })) }
  if (-not (SEq $req.method 'GET')) { Add-Violation "Authentik API 에 GET 밖의 방법: $($req.method) $path"; return (JResp '405' ([ordered]@{ detail = 'Method not allowed.' })) }
  if (SEq $path '/api/v3/core/tokens/') {
    # (B2-3) failRc tokens = 토큰 목록 GET 만 curl 종료 코드(X-M14)
    if ($A['failRc'].ContainsKey('tokens')) { return (Resp '' '' @{} ([int]$A['failRc']['tokens'])) }
    $t = @($A['tokens']); $c = [int]$A['tokCount']; if ($c -lt 0) { $c = $t.Count }
    return (JResp '200' (Ak-Page $t $c 1 100)) }
  if (SEq $path '/api/v3/outposts/service_connections/all/') {
    # (B2-3) failRc svc = 서비스 연결 GET curl 종료 코드(S0-M14)
    if ($A['failRc'].ContainsKey('svc')) { return (Resp '' '' @{} ([int]$A['failRc']['svc'])) }
    $sc = @(); for ($i = 0; $i -lt [int]$A['svcConn']; $i++) { $sc += [ordered]@{ pk = "00000000-0000-4000-8000-00000000c00$i"; name = "Local Kubernetes Cluster $i"; local = $true; component = 'ak-service-connection-kubernetes' } }
    return (JResp '200' (Ak-Page $sc)) }
  # failRc: OOBE 판정 6 의 세 GET(akadmin · internal · login)을 하나씩 curl 종료 코드로 실패시킨다(B2R-4 — 세 GET 이 모두 PASS 일 때만 oobe=clear)
  if (SEq $path '/api/v3/core/users/') {
    if ($q.ContainsKey('username')) {
      if ($A['failRc'].ContainsKey('akadmin')) { return (Resp '' '' @{} ([int]$A['failRc']['akadmin'])) }
      # (B2-3) akadminLoose = username 거름 없이 돌려준다(블록 X ③ 의 username 대조 방어 줄 — X-M06)
      $u = @($A['akadmin'] | Where-Object { $A['akadminLoose'] -or (SEq $_['username'] $q['username']) })
      return (JResp '200' (Ak-Page $u)) }
    if (SEq $q['type'] 'internal') {
      if ($A['failRc'].ContainsKey('internal')) { return (Resp '' '' @{} ([int]$A['failRc']['internal'])) }
      $all = @($A['internal'] | ForEach-Object { [ordered]@{ pk = 1; username = [string]$_; email = ''; is_active = $true; type = 'internal' } })
      $size = 20; if ($q.ContainsKey('page_size')) { $size = [int]$q['page_size'] }
      return (JResp '200' (Ak-Page @($all | Select-Object -First $size) $all.Count 1 $size)) }
    Add-Violation "users 질의 꼴: $($req.query)"
    return (JResp '400' ([ordered]@{ detail = 'bad query' })) }
  if (SEq $path '/api/v3/events/events/') {
    if (@($req.qkeys) -ccontains 'action') { Add-Violation "events 질의에 부분 일치 action= 이 있다(actions= 를 써야 한다 — P-27 · P-49): $($req.query)" }
    $size = 100; if ($q.ContainsKey('page_size')) { $size = [int]$q['page_size'] }
    $page = 1; if ($q.ContainsKey('page')) { $page = [int]$q['page'] }
    if ((SEq $q['actions'] 'login') -and (SEq $q['username'] 'akadmin')) {
      if ($A['failRc'].ContainsKey('login')) { return (Resp '' '' @{} ([int]$A['failRc']['login'])) }
      $n = [int]$A['loginCount']; $res = @(); $now = NowOff
      for ($i = 0; $i -lt [Math]::Min($n, $size); $i++) { $res += (Ev-Obj 'login' $now.AddHours(-1 - $i) 365) }
      return (JResp '200' (Ak-Page $res $n 1 $size)) }
    if (SEq $q['ordering'] '-created') {
      $seq = $A['recentSeq']; $i = [int]$A['recentCalls']; $A['recentCalls'] = $i + 1
      # (B2-3) failRc recent = 첫 -created GET 만 · recent2 = 둘째부터(post 다시 보기) curl 종료 코드(S0-M17 · S0-M18)
      if ($i -eq 0 -and $A['failRc'].ContainsKey('recent')) { return (Resp '' '' @{} ([int]$A['failRc']['recent'])) }
      if ($i -ge 1 -and $A['failRc'].ContainsKey('recent2')) { return (Resp '' '' @{} ([int]$A['failRc']['recent2'])) }
      $list = $seq[[Math]::Min($i, $seq.Count - 1)]
      return (JResp '200' (Ak-Page @(@($list) | Select-Object -First $size) @($list).Count 1 $size)) }
    if (SEq $q['ordering'] '-expires') {
      # (B2-3) failRc paged = -expires 쪽 GET curl 종료 코드(S0-M19)
      if ($A['failRc'].ContainsKey('paged')) { return (Resp '' '' @{} ([int]$A['failRc']['paged'])) }
      $n365 = [int]$A['ev365']; $n90 = [int]$A['ev90']; $n30 = [int]$A['ev30']; $tot = $n365 + $n90 + $n30
      $from = ($page - 1) * $size; $to = [Math]::Min($tot, $page * $size) - 1
      $res = [System.Collections.ArrayList]::new(); $now = NowOff
      for ($i = $from; $i -le $to; $i++) {
        $cre = $now.AddDays(-1).AddSeconds(-$i)
        $d = 30; if ($i -lt $n365) { $d = 365 } elseif ($i -lt $n365 + $n90) { $d = 90 }
        [void]$res.Add((Ev-Obj 'model_updated' $cre $d)) }
      $global:Ak['expiresPages'] = [int]$global:Ak['expiresPages'] + 1
      return (JResp '200' (Ak-Page @($res) $tot $page $size)) }
    Add-Violation "events 질의 꼴: $($req.query)"
    return (JResp '400' ([ordered]@{ detail = 'bad query' })) }
  JResp '404' ([ordered]@{ detail = 'Not found.' }) }
# 공개 호스트(auth.) 모형 — P · V: 엣지 판정(cf-mitigated · 429 · 52x) · G1 = Traefik 404 · G2 = Authentik
#   flow executor 모형 = Authentik version/2026.8.7 원문 꼴(BJ-5 ⑤ — 진행 기록 B2-log 「빌드 2」 원문 표):
#     GET  <실행기>?query= → 200 challenge(flow_info · component · response_errors — flows/challenge.py:55–65 · flows/stage.py:118–131)
#     POST 식별 성공 → stage_ok 가 같은 URL 로 302(Location = 실행기 경로 — flows/views/executor.py:421–440 · to_stage_response :573–584) → 다음 GET 이 비밀번호 단계
#     POST 비밀번호 실패 → 200 ak-stage-password + response_errors.password = [{string 'Invalid password', code 'invalid'}](stages/password/stage.py:125–128 · flows/stage.py:241–268)
#     식별 단계에 비밀번호가 함께 있으면(password_fields true — stages/identification/stage.py:117 · :347) POST 하나로 실패 → 200 식별 + non_field_errors 'Failed to authenticate.'(:236–252)
#   flow 모드: two-step(302) · two-step-json(200 xak-flow-redirect — executor.py:590–597) · embedded · unknown(모르는 component) · accepted(비밀번호 뒤 다른 곳으로 redirect) ·
#     denied(ak-stage-access-denied) · csrf(POST 403) · uid-rejected(식별 실패 — 이벤트 login_failed 아님) · (리뷰 B2R2-6) loop(GET 이 늘 같은 실행기 URL 로 302) ·
#     nonjson(GET 200 비JSON) · redirect-elsewhere(식별 POST 뒤 실행기 밖으로 302)
function New-PubModel { [ordered]@{ phase = 'g2'; mode = 'ok'; modeSeq = [System.Collections.Queue]::new(); rootLoc = '/flows/-/default/authentication/?next=%2F'; setup = '503'; live = '200'; cache = 'DYNAMIC'
    logins = [System.Collections.ArrayList]::new(); stage = @{}; flow = 'two-step'; marker = '404'; mk12 = ''; reqs = [System.Collections.ArrayList]::new() } }
function Ak-FlowInfo { [ordered]@{ title = 'Welcome to authentik!'; layout = 'stacked'; cancel_url = '/flows/-/cancel/' } }
function Ch-Ident { param([bool]$pw, $errs = $null)
  $o = [ordered]@{ flow_info = (Ak-FlowInfo); component = 'ak-stage-identification'; user_fields = @('username', 'email'); password_fields = $pw; allow_show_password = $false; flow_designation = 'authentication'
    primary_action = 'Log in'; sources = @(); show_source_labels = $false; enable_remember_me = $true }
  if ($null -ne $errs) { $o['response_errors'] = $errs }
  $o }
function Ch-Pw { param($errs = $null)
  $o = [ordered]@{ flow_info = (Ak-FlowInfo); component = 'ak-stage-password'; pending_user = 'akadmin'; pending_user_avatar = '/static/dist/assets/images/user_default.png'; allow_show_password = $false }
  if ($null -ne $errs) { $o['response_errors'] = $errs }
  $o }
function Exec-Http { param($req, $h)
  $P = $global:Pub
  $jar = [string]$req.cookie
  if (-not $jar) { Add-Violation '실행기 요청에 쿠키 jar 가 없다(-c · -b — 세션 계획이 이어지지 않는다)'; $jar = 'nojar' }
  $xff = $null; if ($req.headers.ContainsKey('X-Forwarded-For')) { $xff = [string]$req.headers['X-Forwarded-For'] }
  # (r5 — U-6 (가) · C-30) 실행기 요청마다 질의 query 에 시도 표식: query=t080ip%3D<표식 GET 경로의 12자><시도>(시도 1 = XFF 없음 · 2 = XFF) — 블록 V ak-ip 가 Authentik 요청 로그에서 찾는다
  #   (query 는 흐름 계획의 원래 질의로만 쓰인다 — ak11 flows/views/executor.py:76 · :176 · 리다이렉트도 질의를 잇는다 :399 · :459 · lib/utils/urls.py:40–51)
  $try = 1; if ($null -ne $xff) { $try = 2 }
  $wantQ = 'query=t080ip%3D' + [string]$P['mk12'] + $try
  if (-not ([string]$P['mk12']).Length -or -not (SEq $req.query $wantQ)) { Add-Violation "실행기 질의 꼴(시도 $try 기대 $wantQ — 표식 GET 의 12자 · 시도 번호): $($req.query)" }
  [void]$P['reqs'].Add([pscustomobject]@{ jar = $jar; method = $req.method; xff = $xff; query = [string]$req.query })
  $fm = [string]$P['flow']
  $st = 'ident'; if ($P['stage'].ContainsKey($jar)) { $st = [string]$P['stage'][$jar] } else { $P['stage'][$jar] = 'ident' }
  if (SEq $req.method 'GET') {
    if (SEq $fm 'loop') { $h['location'] = $EXEC_PATH + '?' + $req.query; return (Resp '302' '' $h) }
    if (SEq $fm 'nonjson') { return (Resp '200' '<html>not json</html>' $h) }
    if (SEq $st 'pw') { return (JResp '200' (Ch-Pw)) }
    if (SEq $fm 'unknown') { return (JResp '200' ([ordered]@{ flow_info = (Ak-FlowInfo); component = 'ak-stage-authenticator-validate'; device_challenges = @() })) }
    return (JResp '200' (Ch-Ident (SEq $fm 'embedded'))) }
  if (-not (SEq $req.method 'POST')) { Add-Violation "실행기에 GET · POST 밖의 방법: $($req.method)"; return (JResp '405' ([ordered]@{ detail = 'Method not allowed.' })) }
  if (-not (SEq ([string]$req.headers['Content-Type']) 'application/json')) { Add-Violation '실행기 POST 에 Content-Type: application/json 이 없다' }
  if (SEq $fm 'csrf') { return (JResp '403' ([ordered]@{ detail = 'CSRF Failed: CSRF token missing.' })) }
  $b = $null; try { $b = ([string]$req.data) | ConvertFrom-Json -AsHashtable } catch { $b = $null }
  if ($null -eq $b) { Add-Violation '실행기 POST 본문이 JSON 이 아니다'; return (JResp '400' ([ordered]@{ detail = 'JSON parse error' })) }
  $failErr = [ordered]@{ non_field_errors = @([ordered]@{ string = 'Failed to authenticate.'; code = 'invalid' }) }
  if (SEq $st 'ident') {
    if (-not (SEq ([string]$b['component']) 'ak-stage-identification') -or -not (SEq ([string]$b['uid_field']) 'akadmin')) { Add-Violation "식별 POST 꼴(component · uid_field): $(@($b.Keys) -join ',')" }
    if (SEq $fm 'uid-rejected') { return (JResp '200' (Ch-Ident $false $failErr)) }
    if (SEq $fm 'embedded') {
      if (-not $b.ContainsKey('password')) { Add-Violation '비밀번호 동봉 식별(password_fields true)인데 POST 에 password 가 없다'; return (JResp '200' (Ch-Ident $true $failErr)) }
      [void]$P['logins'].Add([pscustomobject]@{ jar = $jar; xff = $xff; pw = [string]$b['password'] })
      return (JResp '200' (Ch-Ident $true $failErr)) }
    if ($b.ContainsKey('password')) { Add-Violation '두 단계 흐름(password_fields false)인데 식별 POST 에 password 가 있다' }
    $P['stage'][$jar] = 'pw'
    if (SEq $fm 'redirect-elsewhere') { $h['location'] = '/if/flow/elsewhere/'; return (Resp '302' '' $h) }
    if (SEq $fm 'two-step-json') { return (JResp '200' ([ordered]@{ component = 'xak-flow-redirect'; to = ($EXEC_PATH + '?' + $req.query); final_redirect = $false })) }
    $h['location'] = $EXEC_PATH + '?' + $req.query
    return (Resp '302' '' $h) }
  if (-not (SEq ([string]$b['component']) 'ak-stage-password') -or -not $b.ContainsKey('password')) { Add-Violation "비밀번호 POST 꼴(component · password): $(@($b.Keys) -join ',')" }
  [void]$P['logins'].Add([pscustomobject]@{ jar = $jar; xff = $xff; pw = [string]$b['password'] })
  if (SEq $fm 'accepted') { return (JResp '200' ([ordered]@{ component = 'xak-flow-redirect'; to = '/'; final_redirect = $true })) }
  if (SEq $fm 'denied') { return (JResp '200' ([ordered]@{ flow_info = (Ak-FlowInfo); component = 'ak-stage-access-denied'; pending_user = 'akadmin'; pending_user_avatar = ''; error_message = 'Invalid password' })) }
  JResp '200' (Ch-Pw ([ordered]@{ password = @([ordered]@{ string = 'Invalid password'; code = 'invalid' }) })) }
function Pub-Http { param($req)
  $P = $global:Pub
  $mode = [string]$P['mode']; if ($P['modeSeq'].Count -gt 0) { $mode = [string]$P['modeSeq'].Dequeue() }
  if (SEq $mode 'cf-mitigated') { return (Resp '403' '<html>challenge</html>' @{ 'cf-mitigated' = 'challenge' }) }
  if (SEq $mode '429') { return (Resp '429' 'rate limited' @{ 'retry-after' = '60' }) }
  if (SEq $mode '52x') { return (Resp '522' 'origin timeout' @{}) }
  # rc6 · rc28 = curl 종료 코드(이름 풀이 실패 · 시간 초과 — 응답 없음 · 리뷰 B2R2-6)
  if (SEq $mode 'rc6') { return (Resp '' '' @{} 6) }
  if (SEq $mode 'rc28') { return (Resp '' '' @{} 28) }
  $h = @{ 'cf-cache-status' = [string]$P['cache'] }
  # 표식 GET 의 12자를 기억한다(P probe 의 실행기 질의 표식 대조 — Exec-Http)
  if ($req.marker) { $P['mk12'] = $req.path.Substring(11); if (SEq $P['phase'] 'g1') { return (Resp '404' '404 page not found' $h) }; return (Resp ([string]$P['marker']) 'Not Found' $h) }
  if (SEq $P['phase'] 'g1') { return (Resp '404' '404 page not found' $h) }
  if (SEq $req.path '/') { $h['location'] = [string]$P['rootLoc']; return (Resp '302' '' $h) }
  if (SEq $req.path '/setup') { return (Resp ([string]$P['setup']) '' $h) }
  if (SEq $req.path '/-/health/live/') { return (Resp ([string]$P['live']) '' $h) }
  if (SEq $req.path $EXEC_PATH) { return (Exec-Http $req $h) }
  Resp '404' 'Not Found' $h }
# (B2-2) Authentik 응답마다 Date 헤더(서버 시계 — IMF-fixdate · RFC 9110) — dateMode server = 모의 시계 + 7 s(블록 시계와 다르게 둔다) · none = 헤더 없음 · 그 밖 = 그 글자 그대로(꼴 어긋남)
#   블록이 이 헤더를 읽는 길은 curl -w %header{date} 하나(Allow date — 블록 X 만 · 그 밖 = 위반)
function Ak-Date { param($r)
  if ([int]$r.rc -ne 0) { return $r }
  $dm = [string]$global:Ak['dateMode']
  if (SEq $dm 'none') { return $r }
  $h = @{}; foreach ($k in @($r.headers.Keys)) { $h[$k] = $r.headers[$k] }
  if (SEq $dm 'server') { $h['date'] = (NowOff).AddSeconds(7).ToString('r', [Globalization.CultureInfo]::InvariantCulture) } else { $h['date'] = $dm }
  [pscustomobject]@{ rc = $r.rc; code = $r.code; body = $r.body; headers = $h } }
function Http-Model { param($req) if ($req.local) { Ak-Date (Ak-Http $req) } else { Pub-Http $req } }
function curl { Add-Violation 'curl 호출(curl.exe 를 써야 한다 — PowerShell 별칭 · 다른 판 회피)'; $global:LASTEXITCODE = 1 }
# curl.exe: 첫 인자 -q · --max-time 20 · --proto(127.0.0.1 = =http · 공개 = =https) · 자격 헤더(Authorization)는 -H @-(stdin)로만 · Authorization 은 127.0.0.1 요청에만(P-35) ·
#   argv 의 -H 는 비자격 헤더 둘만(Content-Type: application/json · X-Forwarded-For — 블록 P probe) · --data-binary @-(본문 = stdin — P probe 의 무작위 틀린 비밀번호가 argv 에 오지 않게) ·
#   stdin 은 헤더(-H @-) · 본문(--data-binary @-) 가운데 하나만 · 본문이 있으면 -X 없이 POST(curl 동작) ·
#   PATCH = Allow patch · POST = Allow post · 표식 GET(/__t080-ip-) = Allow marker · -o · -c · -b 는 모의 New-TemporaryFile 이 만든 파일만 · -w 는 %{http_code} 와 허용 헤더만
function curl.exe {
  $stdin = @($input)
  $a = @($args | ForEach-Object { $_ } | ForEach-Object { [string]$_ })
  [void]$global:XArgv.Add('curl.exe ' + ($a -join ' '))
  Snap-Env 'curl'
  $global:LASTEXITCODE = 0
  if ($a.Count -eq 0 -or -not (SEq $a[0] '-q')) { Add-Violation ('curl.exe 첫 인자가 -q 가 아니다(.curlrc 를 읽는다): ' + ($a -join ' ')) }
  if ($a.Count -eq 2 -and (SEq $a[1] '--version')) { Add-Event 'curl:version'; if ($global:F['throwCurl']) { throw '하네스 모의: 예상 밖 예외(curl --version — ERR 사례)' }; return @([string]$global:CurlVersion, 'Protocols: http https') }
  $o = [ordered]@{ method = 'GET'; mset = $false; url = ''; out = ''; w = ''; proto = ''; maxt = ''; hAt = $false; data = $null; dataIn = $false; jar = ''; send = ''; argH = [System.Collections.ArrayList]::new() }
  for ($i = 1; $i -lt $a.Count; $i++) {
    $x = $a[$i]
    $nx = ''; if ($i + 1 -lt $a.Count) { $nx = $a[$i + 1] }
    if (SEq $x '-sS') { continue }
    if (SEq $x '--max-time') { $o['maxt'] = $nx; $i++; continue }
    if (SEq $x '--proto') { $o['proto'] = $nx; $i++; continue }
    if (SEq $x '-o') { $o['out'] = $nx; $i++; continue }
    if (SEq $x '-w') { $o['w'] = $nx; $i++; continue }
    if (SEq $x '-H') {
      if (SEq $nx '@-') { $o['hAt'] = $true }
      elseif ((SEq $nx 'Content-Type: application/json') -or $nx.StartsWith('X-Forwarded-For: ', [StringComparison]::Ordinal)) { [void]$o['argH'].Add($nx) }
      else { Add-Violation 'curl -H 의 argv 값이 비자격 헤더 둘(Content-Type · X-Forwarded-For) 밖이다 — 자격 헤더는 -H @-(stdin)로만' }
      $i++; continue }
    if (SEq $x '-X') { $o['method'] = $nx; $o['mset'] = $true; $i++; continue }
    if (SEq $x '--data-raw') { $o['data'] = $nx; $i++; continue }
    if (SEq $x '--data-binary') { if (SEq $nx '@-') { $o['dataIn'] = $true } else { Add-Violation "curl --data-binary 는 @-(stdin)만: $nx" }; $i++; continue }
    if (SEq $x '-I') { $o['method'] = 'HEAD'; continue }
    if (SEq $x '-c') { $o['jar'] = $nx; $i++; continue }
    if (SEq $x '-b') { $o['send'] = $nx; $i++; continue }
    if ($x.StartsWith('-', [StringComparison]::Ordinal)) { Add-Violation "curl.exe 허용 목록 밖 플래그: $x"; continue }
    if ($o['url']) { Add-Violation "curl.exe URL 이 둘 이상: $x" }
    $o['url'] = $x }
  if (-not (SEq $o['maxt'] '20')) { Add-Violation "curl.exe --max-time 20 이 아니다: $($o['maxt'])" }
  $m = [regex]::Match([string]$o['url'], '\A(https?)://([^/:?#]+)(?::([0-9]+))?(/[^?#]*)?(?:\?([^#]*))?\z')
  if (-not $m.Success) { Add-Violation "curl.exe URL 꼴: $($o['url'])"; $global:LASTEXITCODE = 3; return }
  $scheme = $m.Groups[1].Value; $hst = $m.Groups[2].Value; $port = $m.Groups[3].Value; $path = $m.Groups[4].Value; if (-not $path) { $path = '/' }
  $query = $m.Groups[5].Value
  $local = (SEq $scheme 'http') -and (SEq $hst '127.0.0.1')
  if ($local -and -not (SEq $o['proto'] '=http')) { Add-Violation '127.0.0.1 요청에 --proto =http 가 없다' }
  if ($local -and -not (SEq $port $global:PfPort)) { Add-Violation "127.0.0.1 요청의 포트가 JT_AK_PF_PORT 가 아니다: $port" }
  if (-not $local -and -not ((SEq $scheme 'https') -and (SEq $hst $AK_HOST) -and (SEq $o['proto'] '=https'))) { Add-Violation "공개 요청은 https://$AK_HOST 와 --proto =https 만: $($o['url'])" }
  $hdr = @{}
  if ($o['hAt'] -and $o['dataIn']) { Add-Violation 'curl.exe stdin 을 헤더(-H @-)와 본문(--data-binary @-)이 함께 쓴다' }
  if ($stdin.Count -gt 0 -and -not $o['hAt'] -and -not $o['dataIn']) { Add-Violation 'curl.exe stdin 이 있는데 -H @- · --data-binary @- 가 없다' }
  if ($o['dataIn']) { $o['data'] = (@($stdin | ForEach-Object { [string]$_ }) -join "`n") }
  # (B2-2) IndexOf 는 [char] 꼴(Ordinal) — 문자열 꼴은 현재 문화권 비교라 th-TH 에서 ':' 가 0 으로 잡혀 헤더를 못 가른다(-Culture 사례 X-08 에서 실측 — CLAUDE.md 문화권 함정)
  elseif ($o['hAt']) { foreach ($l in @($stdin | ForEach-Object { [string]$_ })) { $j = $l.IndexOf([char]':'); if ($j -gt 0) { $hdr[$l.Substring(0, $j).Trim()] = $l.Substring($j + 1).Trim() } elseif ($l.Trim().Length -gt 0) { Add-Violation 'curl.exe stdin 에 헤더 꼴이 아닌 줄' } } }
  foreach ($l in @($o['argH'])) { $j = $l.IndexOf([char]':'); $hdr[$l.Substring(0, $j).Trim()] = $l.Substring($j + 1).Trim() }
  if ($hdr.ContainsKey('X-Forwarded-For') -and -not $global:Allow['xff']) { Add-Violation 'X-Forwarded-For 헤더(블록 P probe 둘째 시도만 — 그 밖 블록 · 모드 0)' }
  if ($null -ne $o['data'] -and -not $o['mset'] -and -not (SEq $o['method'] 'HEAD')) { $o['method'] = 'POST' }
  if ($hdr.ContainsKey('Authorization') -and -not $local) { Add-Violation "Authorization 헤더가 공개 URL 요청에 실렸다(토큰이 엣지를 지난다 — P-35): $($o['url'])" }
  $marker = $path.StartsWith('/__t080-ip-', [StringComparison]::Ordinal)
  if ($marker -and -not $global:Allow['marker']) { Add-Violation "표식 GET(이 블록 · 모드는 표식 요청을 하지 않는다): $path" }
  if ((SEq $o['method'] 'PATCH') -and -not $global:Allow['patch']) { Add-Violation "HTTP PATCH(이 블록 · 모드는 쓰지 않는다): $path" }
  if ((SEq $o['method'] 'POST') -and -not $global:Allow['post']) { Add-Violation "HTTP POST(이 블록 · 모드는 쓰지 않는다): $path" }
  # (B2-2) DELETE = 블록 X 만(세션 bulk_delete · 토큰 자기 삭제 — Ak-Http 가 경로 · 질의를 본다) · 본문 없음
  if ((SEq $o['method'] 'DELETE') -and -not $global:Allow['delete']) { Add-Violation "HTTP DELETE(이 블록 · 모드는 지우지 않는다): $path" }
  if ((SEq $o['method'] 'DELETE') -and ($null -ne $o['data'])) { Add-Violation "HTTP DELETE 에 본문: $path" }
  if (-not (@('GET', 'HEAD', 'PATCH', 'POST', 'DELETE') -ccontains [string]$o['method'])) { Add-Violation "HTTP 방법 허용 목록 밖: $($o['method'])" }
  foreach ($fk in 'out', 'jar', 'send') { if ($o[$fk] -and -not (@($global:TmpFiles) -ccontains [string]$o[$fk])) { Add-Violation "curl.exe 파일 인자가 모의 임시 파일이 아니다($fk): $($o[$fk])" } }
  if (($o['jar'] -or $o['send']) -and -not $global:Allow['cookie']) { Add-Violation 'curl.exe 쿠키 jar(이 블록 · 모드는 쿠키를 쓰지 않는다)' }
  # (B2-2) date = 블록 X 거부 확인 GET 만(Allow date — 서버 시계 revoked-at · 설계 D7-7a 4 · 다른 응답 헤더는 받지 않는다)
  foreach ($wm in [regex]::Matches([string]$o['w'], '%header\{([^}]*)\}')) { $hn = $wm.Groups[1].Value; if (-not ((@('location', 'cf-mitigated', 'cf-cache-status', 'retry-after') -ccontains $hn) -or ((SEq $hn 'date') -and $global:Allow['date']))) { Add-Violation "curl -w 허용 밖 헤더: $hn" } }
  if (([string]$o['w']).Contains('%{header_json}')) { Add-Violation 'curl -w %{header_json}' }
  $qh = [hashtable]::new([StringComparer]::Ordinal); $qkeys = @()
  if ($query) { foreach ($pair in $query.Split('&')) { $k = $pair; $v = ''; $e = $pair.IndexOf([char]'='); if ($e -ge 0) { $k = $pair.Substring(0, $e); $v = [uri]::UnescapeDataString($pair.Substring($e + 1)) }; $qkeys += $k; $qh[$k] = $v } }
  $req = [pscustomobject]@{ method = [string]$o['method']; url = [string]$o['url']; scheme = $scheme; host = $hst; port = $port; path = $path; query = $query; q = $qh; qkeys = $qkeys; headers = $hdr; data = $o['data']; local = $local; marker = $marker; cookie = [string]$o['jar'] }
  [void]$global:CurlCalls.Add($req)
  $kind = 'public'; if ($local) { $kind = 'local' }
  Add-Event "curl:${kind}:$($req.method):$path"
  $resp = & $global:HttpFn $req
  if ([int]$resp.rc -ne 0) { Mock-Stderr @("curl: ($($resp.rc)) harness mock failure"); $global:LASTEXITCODE = [int]$resp.rc; return }
  if ($o['out']) { [IO.File]::WriteAllText([string]$o['out'], [string]$resp.body, $Utf8) }
  $w = ([string]$o['w']).Replace('\n', "`n").Replace('%{http_code}', [string]$resp.code)
  foreach ($wm in [regex]::Matches($w, '%header\{([^}]*)\}')) { $hv = ''; foreach ($hk in @($resp.headers.Keys)) { if (IEq $hk $wm.Groups[1].Value) { $hv = [string]$resp.headers[$hk] } }; $w = $w.Replace($wm.Value, $hv) }
  $text = $w
  if (-not $o['out']) { $text = [string]$resp.body + $w }
  if ($text.Length -eq 0) { return }
  @($text -split "`n") }

# ---------------------------------------------------------------- 모의 kubectl(블록 V — 자원 모형 · 조각 ⓓ 에서 블록과 함께 맞춘다)
function Kube-Kind { param([string]$k)
  switch -CaseSensitive ($k) {
    { @('application', 'applications', 'applications.argoproj.io', 'app', 'apps') -ccontains $_ } { return 'applications' }
    { @('externalsecret', 'externalsecrets', 'externalsecrets.external-secrets.io', 'es') -ccontains $_ } { return 'externalsecrets' }
    { @('deploy', 'deployment', 'deployments', 'deployments.apps') -ccontains $_ } { return 'deployments' }
    { @('rs', 'replicaset', 'replicasets', 'replicasets.apps') -ccontains $_ } { return 'replicasets' }
    { @('po', 'pod', 'pods') -ccontains $_ } { return 'pods' }
    { @('ev', 'event', 'events') -ccontains $_ } { return 'events' }
    { @('ing', 'ingress', 'ingresses', 'ingresses.networking.k8s.io') -ccontains $_ } { return 'ingresses' }
    { @('secret', 'secrets') -ccontains $_ } { return 'secrets' } }
  $k }
# 자원 모형(조각 ⓓ): authentik 파드의 spec 이미지 = 태그 + AK_IMAGE_PINS digest(렌더 꼴) · containerStatuses.imageID = 저장소@그 digest(containerd 가 당긴 참조의 digest — 라이브 V g1 이 확인)
#   (빌드 4 — V x) Deployment 파드 템플릿 env = 렌더 꼴(AK_ENV_NAMES 7 + worker 만 AK_BOOTSTRAP_ENV 3 — 설계 D5-2 계약 사본 · g1-render.yaml) · ReplicaSet · 파드 라벨 pod-template-hash ·
#   Application status.resources · ES status.refreshTime · resSeq(같은 get 을 두 번 읽을 때 차례로 내줄 items — V x purged 의 60 초 뒤 다시 읽기)
$AK_ENV7 = @('AUTHENTIK_POSTGRESQL__SSLMODE', 'AUTHENTIK_POSTGRESQL__SSLROOTCERT', 'AUTHENTIK_POSTGRESQL__PASSWORD', 'AUTHENTIK_SECRET_KEY', 'AUTHENTIK_OUTPOSTS__DISCOVER', 'AUTHENTIK_WEB__BASE_URL', 'AUTHENTIK_DISABLE_STARTUP_ANALYTICS')
function Ak-EnvList { param([bool]$boot)
  $l = [System.Collections.ArrayList]::new()
  [void]$l.Add([ordered]@{ name = 'AUTHENTIK_POSTGRESQL__SSLMODE'; value = 'verify-full' })
  [void]$l.Add([ordered]@{ name = 'AUTHENTIK_POSTGRESQL__SSLROOTCERT'; value = '/etc/pg/ca.crt' })
  [void]$l.Add([ordered]@{ name = 'AUTHENTIK_POSTGRESQL__PASSWORD'; valueFrom = [ordered]@{ secretKeyRef = [ordered]@{ name = 'authentik-db-owner'; key = 'password' } } })
  [void]$l.Add([ordered]@{ name = 'AUTHENTIK_SECRET_KEY'; valueFrom = [ordered]@{ secretKeyRef = [ordered]@{ name = 'authentik-secret-key'; key = 'secret_key' } } })
  [void]$l.Add([ordered]@{ name = 'AUTHENTIK_OUTPOSTS__DISCOVER'; value = 'false' })
  [void]$l.Add([ordered]@{ name = 'AUTHENTIK_WEB__BASE_URL'; value = $AK_BASE })
  [void]$l.Add([ordered]@{ name = 'AUTHENTIK_DISABLE_STARTUP_ANALYTICS'; value = 'true' })
  if ($boot) {
    [void]$l.Add([ordered]@{ name = 'AUTHENTIK_BOOTSTRAP_EMAIL'; value = $AK_EMAIL })
    [void]$l.Add([ordered]@{ name = 'AUTHENTIK_BOOTSTRAP_PASSWORD'; valueFrom = [ordered]@{ secretKeyRef = [ordered]@{ name = 'authentik-bootstrap'; key = 'bootstrap_password' } } })
    [void]$l.Add([ordered]@{ name = 'AUTHENTIK_BOOTSTRAP_TOKEN'; valueFrom = [ordered]@{ secretKeyRef = [ordered]@{ name = 'authentik-bootstrap'; key = 'bootstrap_token' } } }) }
  , @($l) }
function New-KubeModel {
  $dig = 'sha256:' + ('0' * 64)
  $img = "ghcr.io/goauthentik/server:$AK_VER@$AK_PIN"
  $res = @{}
  $appRes = @(foreach ($r in @(@('ExternalSecret', 'pg-main-ca'), @('ExternalSecret', 'authentik-db-owner'), @('ExternalSecret', 'authentik-secret-key'), @('ExternalSecret', 'authentik-bootstrap'), @('Deployment', 'authentik-server'), @('Deployment', 'authentik-worker'), @('Service', 'authentik-server'))) { [ordered]@{ kind = $r[0]; namespace = 'identity'; name = $r[1]; status = 'Synced' } })
  $res['argocd|applications'] = @([ordered]@{ metadata = [ordered]@{ name = 'platform-authentik'; namespace = 'argocd' }; status = [ordered]@{ sync = [ordered]@{ status = 'Synced' }; health = [ordered]@{ status = 'Healthy' }; operationState = [ordered]@{ phase = 'Succeeded' }; resources = $appRes } })
  $res['identity|externalsecrets'] = @(foreach ($n in 'pg-main-ca', 'authentik-db-owner', 'authentik-secret-key', 'authentik-bootstrap') { [ordered]@{ metadata = [ordered]@{ name = $n; namespace = 'identity' }; status = [ordered]@{ refreshTime = '2026-12-10T04:40:00Z'; conditions = @([ordered]@{ type = 'Ready'; status = 'True'; reason = 'SecretSynced' }) } } })
  $dep = { param($n) $cp = $n.Substring(10); $vols = @([ordered]@{ name = 'pg-ca'; secret = [ordered]@{ secretName = 'pg-main-ca' } })
    [ordered]@{ metadata = [ordered]@{ name = $n; namespace = 'identity'; generation = 1; annotations = [ordered]@{ 'deployment.kubernetes.io/revision' = '1' } }; spec = [ordered]@{ replicas = 1; selector = [ordered]@{ matchLabels = [ordered]@{ 'app.kubernetes.io/name' = 'authentik'; 'app.kubernetes.io/component' = $cp } }
        template = [ordered]@{ metadata = [ordered]@{ labels = [ordered]@{ 'app.kubernetes.io/name' = 'authentik'; 'app.kubernetes.io/component' = $cp } }; spec = [ordered]@{ containers = @([ordered]@{ name = $cp; image = $img; env = (Ak-EnvList (SEq $cp 'worker')) }); volumes = $vols } } }
      status = [ordered]@{ observedGeneration = 1; replicas = 1; updatedReplicas = 1; availableReplicas = 1; conditions = @([ordered]@{ type = 'Available'; status = 'True' }, [ordered]@{ type = 'Progressing'; status = 'True' }) } } }
  $res['identity|deployments'] = @((& $dep 'authentik-server'), (& $dep 'authentik-worker'))
  $res['identity|replicasets'] = @(foreach ($n in 'authentik-server', 'authentik-worker') { [ordered]@{ metadata = [ordered]@{ name = "$n-5d8f7c9b4"; namespace = 'identity'; labels = [ordered]@{ 'app.kubernetes.io/name' = 'authentik'; 'app.kubernetes.io/component' = $n.Substring(10); 'pod-template-hash' = '5d8f7c9b4' }; annotations = [ordered]@{ 'deployment.kubernetes.io/revision' = '1' }; ownerReferences = @([ordered]@{ kind = 'Deployment'; name = $n }) } } })
  $pod = { param($n) [ordered]@{ metadata = [ordered]@{ name = "$n-5d8f7c9b4-x1y2z"; namespace = 'identity'; labels = [ordered]@{ 'app.kubernetes.io/name' = 'authentik'; 'app.kubernetes.io/component' = $n.Substring(10); 'pod-template-hash' = '5d8f7c9b4' }; ownerReferences = @([ordered]@{ kind = 'ReplicaSet'; name = "$n-5d8f7c9b4" }) }
      spec = [ordered]@{ containers = @([ordered]@{ name = $n.Substring(10); image = $img }) }
      status = [ordered]@{ phase = 'Running'; conditions = @([ordered]@{ type = 'Ready'; status = 'True' }); containerStatuses = @([ordered]@{ name = $n.Substring(10); ready = $true; restartCount = 0; image = "ghcr.io/goauthentik/server:$AK_VER"; imageID = "ghcr.io/goauthentik/server@$AK_PIN" }) } } }
  $res['identity|pods'] = @((& $pod 'authentik-server'), (& $pod 'authentik-worker'))
  $res['identity|events'] = @()
  $res['identity|ingresses'] = @()
  $tsel = [ordered]@{ 'app.kubernetes.io/name' = 'traefik'; 'app.kubernetes.io/instance' = 'traefik-kube-system' }
  $res['kube-system|deployments'] = @([ordered]@{ metadata = [ordered]@{ name = 'traefik'; namespace = 'kube-system'; generation = 3 }; spec = [ordered]@{ replicas = 1; selector = [ordered]@{ matchLabels = $tsel } }; status = [ordered]@{ observedGeneration = 3; replicas = 1; updatedReplicas = 1; availableReplicas = 1 } })
  $res['kube-system|pods'] = @([ordered]@{ metadata = [ordered]@{ name = 'traefik-7c9d8f6b5-abcde'; namespace = 'kube-system'; labels = $tsel }; status = [ordered]@{ phase = 'Running'; containerStatuses = @([ordered]@{ name = 'traefik'; image = 'rancher/mirrored-library-traefik:3.7.18'; imageID = 'docker.io/rancher/mirrored-library-traefik@' + $dig }) } })
  $logs = @{}
  $logs['identity|authentik-worker-5d8f7c9b4-x1y2z|worker|cur'] = @('{"event": "Configuring authentik through bootstrap environment variables", "level": "info"}', '{"event": "Starting authentik worker", "level": "info"}')
  $logs['identity|authentik-server-5d8f7c9b4-x1y2z|server|cur'] = @('{"event": "Starting authentik server", "level": "info"}')
  $logs['kube-system|deploy/traefik'] = @()
  # logSeq: 같은 키를 두 번 읽을 때 차례로 내줄 줄 묶음(V ip 의 WAIT 뒤 다시 읽기) · pfDelay: port-forward 표준 출력이 늦게 나오는 폴링 수(slow 모드) · whoamiRc: auth whoami 종료 코드 ·
  #   getFail: get 이 실패할 '<ns>|<종류>' 목록(Forbidden 꼴 · exit 1 — 리뷰 B2R2-6)
  [ordered]@{ whoami = $AV_USER; whoamiRc = 0; res = $res; resSeq = @{}; logs = $logs; logSeq = @{}; pf = 'ok'; pfDelay = 0; getFail = @()
    top = @('NAME CPU(cores) MEMORY(bytes)', 'authentik-server-5d8f7c9b4-x1y2z 20m 600Mi', 'authentik-worker-5d8f7c9b4-x1y2z 15m 520Mi') } }
function kubectl {
  $stdin = @($input)
  $a = @($args | ForEach-Object { $_ } | ForEach-Object { [string]$_ })
  [void]$global:XArgv.Add('kubectl ' + ($a -join ' '))
  [void]$global:KubeCalls.Add(($a -join ' '))
  Snap-Env 'kubectl'
  $global:LASTEXITCODE = 0
  if (-not $global:Allow['kubectl']) { Add-Violation ('kubectl 호출(이 블록은 클러스터에 닿지 않는다): ' + ($a -join ' ')); $global:LASTEXITCODE = 1; return }
  if ($stdin.Count -gt 0) { Add-Violation 'kubectl 에 stdin' }
  foreach ($x in $a) { if ($x.StartsWith('--kubeconfig', [StringComparison]::Ordinal) -or (SEq $x '--token') -or (SEq $x '--as')) { Add-Violation "kubectl 자격 플래그(agent-view KUBECONFIG 만): $x" } }
  $ns = ''; $out = ''; $sel = ''; $cont = ''; $prev = $false; $since = ''; $addr = ''; $rt = $false; $pos = @()
  for ($i = 0; $i -lt $a.Count; $i++) {
    $x = $a[$i]; $nx = ''; if ($i + 1 -lt $a.Count) { $nx = $a[$i + 1] }
    if ((SEq $x '-n') -or (SEq $x '--namespace')) { $ns = $nx; $i++; continue }
    if (SEq $x '-o') { $out = $nx; $i++; continue }
    if ($x.StartsWith('-o=', [StringComparison]::Ordinal)) { $out = $x.Substring(3); continue }
    if (SEq $x '-l') { $sel = $nx; $i++; continue }
    if (SEq $x '-c') { $cont = $nx; $i++; continue }
    if (SEq $x '--previous') { $prev = $true; continue }
    if ($x.StartsWith('--since=', [StringComparison]::Ordinal)) { $since = $x.Substring(8); continue }
    if (SEq $x '--request-timeout=30s') { $rt = $true; continue }
    if (SEq $x '--address') { $addr = $nx; $i++; continue }
    if ($x.StartsWith('-', [StringComparison]::Ordinal)) { Add-Violation "kubectl 허용 목록 밖 플래그: $x"; continue }
    $pos += $x }
  $verb = At $pos 0
  $M = $global:Kube
  if (-not $rt) { Add-Violation ('kubectl 호출에 --request-timeout=30s 가 없다(멈춤 방지 — identity.tests.ps1 과 같은 값): ' + ($a -join ' ')) }
  if (@('exec', 'cp', 'attach', 'debug', 'edit', 'patch', 'apply', 'delete', 'scale', 'rollout', 'annotate', 'label', 'create', 'replace', 'drain', 'cordon') -ccontains $verb) { Add-Violation "kubectl $verb(V 는 읽기 · port-forward 만)"; $global:LASTEXITCODE = 1; return }
  if ((SEq $verb 'auth') -and (SEq (At $pos 1) 'whoami')) {
    Add-Event 'kubectl:whoami'
    if (-not (SEq $out 'json')) { Add-Violation "kubectl auth whoami 는 -o json 만: $out" }
    if ([int]$M['whoamiRc'] -ne 0) { Mock-Stderr @('error: You must be logged in to the server (Unauthorized)'); $global:LASTEXITCODE = [int]$M['whoamiRc']; return }
    return (Json-Lines ([ordered]@{ kind = 'SelfSubjectReview'; apiVersion = 'authentication.k8s.io/v1'; status = [ordered]@{ userInfo = [ordered]@{ username = [string]$M['whoami']; groups = @('system:serviceaccounts', 'system:authenticated') } } })) }
  if (SEq $verb 'get') {
    $kind = Kube-Kind (At $pos 1)
    if (SEq $kind 'secrets') { Add-Violation 'kubectl get secret(V 는 Secret 을 열지 않는다)'; $global:LASTEXITCODE = 1; return }
    if (@($M['getFail']) -ccontains "$ns|$kind") { Add-Event "kubectl:get-fail:${ns}:$kind"; Mock-Stderr @("Error from server (Forbidden): $kind is forbidden (mock)"); $global:LASTEXITCODE = 1; return }
    if (-not (SEq $out 'json')) { Add-Violation "kubectl get 은 -o json 만: $out" }
    Add-Event "kubectl:get:${ns}:$kind"
    $items = @(); if ($M['res'].ContainsKey("$ns|$kind")) { $items = @($M['res']["$ns|$kind"]) }
    if ($M['resSeq'].ContainsKey("$ns|$kind") -and $M['resSeq']["$ns|$kind"].Count -gt 0) { $items = @($M['resSeq']["$ns|$kind"].Dequeue()) }
    $name = At $pos 2
    if ($name) { $hit = @($items | Where-Object { SEq $_['metadata']['name'] $name }); if ($hit.Count -eq 0) { Mock-Stderr @("Error from server (NotFound): $kind `"$name`" not found"); $global:LASTEXITCODE = 1; return }; return (Json-Lines $hit[0]) }
    return (Json-Lines ([ordered]@{ apiVersion = 'v1'; kind = 'List'; items = $items })) }
  if (SEq $verb 'logs') {
    $target = At $pos 1
    Add-Event "kubectl:logs:${ns}:${target}:${cont}:$(if ($prev) { 'prev' } else { 'cur' }):since=$since"
    $key = "$ns|$target"; if ($cont) { $key = "$ns|$target|$cont|$(if ($prev) { 'prev' } else { 'cur' })" }
    if ($M['logSeq'].ContainsKey($key) -and $M['logSeq'][$key].Count -gt 0) { return @($M['logSeq'][$key].Dequeue()) }
    if (-not $M['logs'].ContainsKey($key)) { Mock-Stderr @("Error from server (BadRequest): previous terminated container not found"); $global:LASTEXITCODE = 1; return }
    return @($M['logs'][$key]) }
  if (SEq $verb 'top') {
    Add-Event "kubectl:top:$(At $pos 1):$ns"
    if (-not ((SEq (At $pos 1) 'pod') -and (SEq $ns 'identity')) -and -not ((SEq (At $pos 1) 'node') -and -not $ns)) { Add-Violation "kubectl top 꼴(pod -n identity · node 만): $($a -join ' ')" }
    return @($M['top']) }
  if (SEq $verb 'port-forward') { Add-Violation 'kubectl port-forward 를 동기로 불렀다(블록이 멈춘다 — Start-Process 로 띄우고 finally 에서 멈춘다 · BJ-5 ①)'; $global:LASTEXITCODE = 1; return }
  Add-Violation ('허용 목록 밖 kubectl 호출: ' + ($a -join ' '))
  $global:LASTEXITCODE = 1 }
# Start-Process(블록 V 의 port-forward 만 — BJ-5 ①): 함수가 cmdlet 보다 먼저 풀린다(가드가 매 사례 확인). 정확 꼴 = -FilePath 'kubectl' ·
#   -ArgumentList port-forward --address 127.0.0.1 -n identity svc/authentik-server :9000 · -NoNewWindow · -PassThru · 표준 출력 · 오류 = 모의 임시 파일 둘(서로 다름).
#   실제 프로세스를 띄우지 않는다 — 모드(Kube.pf)에 따라 표준 출력 파일에 「Forwarding from 127.0.0.1:<포트> -> 9000」을 쓰거나(ok · slow) 오류 파일에 kubectl 원문 꼴을 쓴다.
#   (리뷰 B2R2-1) ok 도 그 줄을 바로 쓰지 않는다 — 실물 kubectl 처럼 첫 폴링(빈 파일 — Get-Content 모의 = 출력 없음) 뒤에 생긴다(slow = pfDelay 번 뒤) ·
#   exit-silent = 오류 출력 없이 끝난 프로세스(표준 출력 · 오류 둘 다 빈 파일)
#   돌려주는 가짜 프로세스: Id 0(실물 Stop-Process 가 불려도 대상 없음) · HasExited · Kill() · WaitForExit() — 사건 pf:start · pf:kill · pf:wait
function Start-Process { [CmdletBinding()] param([Parameter(Position = 0)][string]$FilePath, [Parameter(Position = 1)][string[]]$ArgumentList, [switch]$NoNewWindow, [switch]$PassThru, [string]$RedirectStandardOutput = '', [string]$RedirectStandardError = '', [switch]$Wait, [string]$WindowStyle = '', [string]$WorkingDirectory = '')
  $line = "Start-Process $FilePath $(@($ArgumentList) -join ' ')"
  [void]$global:XArgv.Add($line)
  Snap-Env 'pf'
  if (-not $global:Allow['pf']) { Add-Violation "Start-Process(이 블록 · 모드는 프로세스를 띄우지 않는다): $line"; return }
  if (-not (SEq $FilePath 'kubectl')) { Add-Violation "Start-Process 대상이 kubectl 이 아니다: $FilePath"; return }
  if (-not (SEq (@($ArgumentList) -join ' ') 'port-forward --address 127.0.0.1 -n identity svc/authentik-server :9000')) { Add-Violation "port-forward 인자 꼴(--address 127.0.0.1 · 로컬 포트 동적 :9000): $(@($ArgumentList) -join ' ')" }
  if (-not $NoNewWindow -or -not $PassThru -or $Wait -or $WindowStyle -or $WorkingDirectory) { Add-Violation 'Start-Process 꼴(-NoNewWindow · -PassThru 만 · -Wait 0)' }
  foreach ($f in @($RedirectStandardOutput, $RedirectStandardError)) { if (-not (@($global:TmpFiles) -ccontains $f)) { Add-Violation "Start-Process 리다이렉트가 모의 임시 파일이 아니다: $f" } }
  if (SEq $RedirectStandardOutput $RedirectStandardError) { Add-Violation 'Start-Process 표준 출력 · 오류가 같은 파일' }
  $global:PfStarts = [int]$global:PfStarts + 1
  Add-Event 'pf:start'
  $mode = [string]$global:Kube['pf']
  $exited = $false
  if ((SEq $mode 'ok') -or (SEq $mode 'slow')) {
    $fl = "Forwarding from 127.0.0.1:$($global:PfPort) -> 9000`n"
    $left = 1; if (SEq $mode 'slow') { $left = [int]$global:Kube['pfDelay'] }
    $global:PfLazy = @{ path = $RedirectStandardOutput; left = $left; text = $fl } }
  elseif (SEq $mode 'exit-silent') { $exited = $true }
  elseif (SEq $mode 'pod-not-running') { [IO.File]::WriteAllText($RedirectStandardError, "error: unable to forward port because pod is not running. Current status=Pending`n", $Utf8); $exited = $true }
  elseif (SEq $mode 'forbidden') { [IO.File]::WriteAllText($RedirectStandardError, "Error from server (Forbidden): pods `"authentik-server-5d8f7c9b4-x1y2z`" is forbidden: User `"$AV_USER`" cannot create resource `"pods/portforward`" in API group `"`" in the namespace `"identity`"`n", $Utf8); $exited = $true }
  elseif (-not (SEq $mode 'never')) { throw "하네스 결함: 모르는 pf 모드 $mode" }
  $p = [pscustomobject]@{ Id = 0; HasExited = $exited; ExitCode = $(if ($exited) { 1 } else { 0 }) }
  $p | Microsoft.PowerShell.Utility\Add-Member -MemberType ScriptMethod -Name Kill -Value { $this.HasExited = $true; Add-Event 'pf:kill' }
  $p | Microsoft.PowerShell.Utility\Add-Member -MemberType ScriptMethod -Name WaitForExit -Value { param($ms) Add-Event 'pf:wait'; $true }
  $p }
function Stop-Process { Add-Violation ('Stop-Process 호출(port-forward 는 Start-Process 가 돌려준 객체의 Kill() 로 멈춘다 — 실물 Stop-Process 는 쓰지 않는다): ' + (@($args) -join ' ')) }
function kubectl.exe { Add-Violation ('kubectl.exe 직접 호출: ' + (@($args) -join ' ')); $global:LASTEXITCODE = 1 }
function tofu { Add-Violation ('tofu 호출: ' + (@($args) -join ' ')); $global:LASTEXITCODE = 1 }
function tofu.exe { Add-Violation 'tofu.exe 호출'; $global:LASTEXITCODE = 1 }
function oci { Add-Violation 'oci 호출'; $global:LASTEXITCODE = 1 }
function gh { Add-Violation 'gh 호출'; $global:LASTEXITCODE = 1 }

# ---------------------------------------------------------------- 모의 cmdlet(입력 · 클립보드 · 레지스트리 · 시계 · 파일)
function Read-Host { param([Parameter(Position = 0)]$Prompt, [switch]$AsSecureString, [switch]$MaskInput)
  $p = [string]$Prompt
  [void]$global:Prompts.Add($p)
  $v = ''
  if ($global:Inputs.Count -gt 0) { $v = [string]$global:Inputs.Dequeue() }
  [void]$global:ReadLog.Add([pscustomobject]@{ prompt = $p; secure = [bool]$AsSecureString; masked = [bool]$MaskInput; value = $v; items = [int]$global:ItemCount })
  # (B2-2) 정지점 입력 훅: 그 단어를 읽은 직후 상태를 바꾼다(정지점을 기다리는 사이 누가 썼다 — X2 changed-before-destroy)
  if (-not $AsSecureString -and $global:F['hook'].ContainsKey($v)) { Add-Event "hook:$v"; & $global:F['hook'][$v] }
  if ($AsSecureString) {
    Add-Event 'read:secure'
    $ss = [securestring]::new()
    foreach ($c in $v.ToCharArray()) { $ss.AppendChar($c) }
    return $ss }
  Add-Event 'read:plain'
  $v }
# 실물 Set-Clipboard 처럼 ShouldProcess 를 따른다. 빈 값(null · '') = 비움 · 비지 않은 값 = 위반(클립보드에 값을 올리는 길은 RV 의 DataObject 뿐 — §5-4 #12 ②)
function Set-Clipboard { [CmdletBinding(SupportsShouldProcess = $true)] param([Parameter(ValueFromPipeline = $true, Position = 0)][AllowNull()][AllowEmptyString()][AllowEmptyCollection()][string[]]$Value)
  if (-not $PSCmdlet.ShouldProcess('clipboard', 'Set-Clipboard')) { Add-Event 'clip:whatif'; return }
  $v = ''; if ($null -ne $Value) { $v = (@($Value) -join "`n") }
  [void]$global:ClipSets.Add($v)
  if ($v.Length -eq 0) {
    # clipStuck 결함: 값이 올라가 있을 때의 비움만 한 번 듣지 않는다(보안 입력 직후의 빈 클립보드 비움에서 결함을 써 버리지 않게)
    if ([int]$global:F['clipStuck'] -gt 0 -and -not [string]::IsNullOrEmpty([T080HarnessClipboard]::Text)) { $global:F['clipStuck'] = [int]$global:F['clipStuck'] - 1; Add-Event 'clip:set:null-stuck' }
    else { Add-Event 'clip:set:null'; [T080HarnessClipboard]::Text = $null } }
  else { Add-Event 'clip:set:value'; Add-Violation 'Set-Clipboard 에 비지 않은 값(클립보드에 값을 올리는 길은 RV 의 DataObject 뿐)'; [T080HarnessClipboard]::Text = $v }
  if ($global:F['clipFail']) { Add-Event 'clip:fail'; throw '모의 클립보드 열기 실패(다른 프로세스가 클립보드를 잡고 있다)' } }
function Get-Clipboard { [CmdletBinding()] param([switch]$Raw)
  Add-Event 'clip:get'
  if (-not $global:Allow['getclip']) { Add-Violation 'Get-Clipboard 호출(RV 만 비운 뒤 확인으로 읽는다)' }
  [T080HarnessClipboard]::Text }
function Add-Type { [CmdletBinding()] param([string[]]$AssemblyName, [string]$TypeDefinition, [string]$Path, [string]$MemberDefinition, [string]$Name)
  if ((SEq (@($AssemblyName) -join ',') 'System.Windows.Forms') -and $global:Allow['forms'] -and -not $TypeDefinition -and -not $Path -and -not $MemberDefinition) { Add-Event 'addtype:forms'; return }
  Add-Violation ('Add-Type 허용 밖 호출: ' + (@($AssemblyName) -join ',') + $(if ($TypeDefinition -or $MemberDefinition) { ' (코드 정의)' } else { '' })) }
function Set-PSDebug { param([switch]$Off, [int]$Trace = -1, [switch]$Step, [switch]$Strict)
  if ($Off -and $Trace -lt 0 -and -not $Step -and -not $Strict) { Add-Event 'psdebug:off' } else { Add-Violation 'Set-PSDebug 를 -Off 가 아닌 인자로 호출' } }
# 모의 시계: Get-Date(인자 없음만) = $global:Now · Start-Sleep 은 시계를 그만큼 민다(실제로 자지 않는다)
function Get-Date { if (@($args).Count -gt 0) { Add-Violation ('Get-Date 에 인자(모의 시계는 인자 없는 꼴만): ' + (@($args) -join ' ')) }; Add-Event 'clock:get'; [datetime]$global:Now }
function Start-Sleep { [CmdletBinding()] param([Parameter(Position = 0)][double]$Seconds = -1, [int]$Milliseconds = -1)
  $ms = 0; if ($Milliseconds -ge 0) { $ms = $Milliseconds } elseif ($Seconds -ge 0) { $ms = [int]($Seconds * 1000) } else { Add-Violation 'Start-Sleep 인자 꼴' }
  [void]$global:SleepLog.Add($ms)
  if ($ms -ge 1000) { Add-Event "sleep:$ms" }
  $global:Now = ([datetime]$global:Now).AddMilliseconds($ms) }
# 정책 레지스트리(모듈 로깅 4키 — t075 그대로) · 클립보드 설정 자리(값 이름 · DWORD 만 — §5-4 #6)
$global:PolicyPaths = @('HKLM:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging', 'HKCU:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging',
  'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging', 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging')
$REG_POL = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'
$REG_USR = 'HKCU:\Software\Microsoft\Clipboard'
function Get-ItemProperty { [CmdletBinding()] param([Parameter(Position = 0)]$Path, [Parameter(Position = 1)]$Name, [string]$LiteralPath = '')
  $q = [string]$Path; if ($LiteralPath) { $q = $LiteralPath }
  foreach ($pp in $global:PolicyPaths) {
    if ([string]::Equals($q, $pp, [StringComparison]::OrdinalIgnoreCase)) {
      Add-Event "reg:policy:$pp"
      $h = $global:Policy[$pp]
      if ($null -eq $h) { return $null }
      return [pscustomobject]$h } }
  Add-Violation "Get-ItemProperty 다른 경로(모듈 로깅 정책 4키만): $q"
  $null }
function Get-ItemPropertyValue { [CmdletBinding()] param([Parameter(Position = 0)]$Path, [Parameter(Position = 1)][string[]]$Name, [string]$LiteralPath = '')
  $q = [string]$Path; if ($LiteralPath) { $q = $LiteralPath }
  $n = [string](@($Name)[0])
  $tag = ''
  if ([string]::Equals($q, $REG_POL, [StringComparison]::OrdinalIgnoreCase)) { $tag = 'pol'; if (-not (@('AllowClipboardHistory', 'AllowCrossDeviceClipboard') -ccontains $n)) { Add-Violation "정책 키에서 허용 밖 값 이름: $n" } }
  elseif ([string]::Equals($q, $REG_USR, [StringComparison]::OrdinalIgnoreCase)) { $tag = 'usr'; if (-not (@('EnableClipboardHistory', 'EnableCloudClipboard', 'CloudClipboardAutomaticUpload') -ccontains $n)) { Add-Violation "클립보드 사용자 키에서 허용 밖 값 이름(정확한 이름만 — §5-4 #6 ③): $n" } }
  else { Add-Violation "Get-ItemPropertyValue 다른 경로(클립보드 설정 자리만): $q" }
  if (@($Name).Count -ne 1) { Add-Violation 'Get-ItemPropertyValue 값 이름이 하나가 아니다' }
  Add-Event "reg:clip:${tag}:$n"
  [void]$global:RegReads.Add("${tag}:$n")
  $kk = $REG_USR; if (SEq $tag 'pol') { $kk = $REG_POL }
  if ($global:RegThrow.ContainsKey("${tag}:$n") -or $global:RegThrow.ContainsKey("${tag}:*")) { throw [System.Security.SecurityException]::new('Requested registry access is not allowed.') }
  if (-not $global:Reg.ContainsKey($kk)) { throw [System.Management.Automation.ItemNotFoundException]::new("Cannot find path '$kk' because it does not exist.") }
  $h = $global:Reg[$kk]
  if (-not $h.ContainsKey($n)) { throw [System.Management.Automation.PSArgumentException]::new("Property $n does not exist at path $kk.") }
  $h[$n] }
foreach ($wn in 'Set-ItemProperty', 'New-ItemProperty', 'Remove-ItemProperty', 'Clear-ItemProperty', 'Rename-ItemProperty', 'Copy-ItemProperty', 'Move-ItemProperty', 'New-Item', 'Set-Item', 'Set-Content', 'Add-Content', 'Out-File', 'Start-Transcript', 'Invoke-Expression', 'Start-Job', 'Start-ThreadJob', 'Invoke-WebRequest', 'Invoke-RestMethod', 'Export-Clixml', 'Copy-Item', 'Move-Item', 'Rename-Item') {
  $sb = [scriptblock]::Create("Add-Violation ('$wn 호출(레지스트리 · 파일 쓰기 · 프로세스 · 전사 — 블록은 쓰지 않는다): ' + (@(`$args) -join ' '))")
  Microsoft.PowerShell.Management\Set-Item -LiteralPath "Function:\global:$wn" -Value $sb }
function Cfg-Scope { param([string]$q) if ($q.StartsWith($PSHOME, [StringComparison]::OrdinalIgnoreCase)) { 'system' } else { 'user' } }
function Test-Path { [CmdletBinding()] param([Parameter(Position = 0)]$Path, [string]$LiteralPath = '', [string]$PathType = '')
  $q = [string]$Path; if ($LiteralPath) { $q = $LiteralPath }
  # 블록 V KUBECONFIG 게이트(gate-2 — 있는 단일 파일): 하네스가 -Work\kube 에 만든 가짜 kubeconfig(또는 없는 이름)만 실제 파일 시스템으로 답한다
  if ($q.StartsWith($KubeDir + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
    Add-Event 'fs:kubeconfig-test'
    if (-not (SEq $PathType 'Leaf') -or -not $LiteralPath) { Add-Violation 'KUBECONFIG 확인은 Test-Path -LiteralPath <경로> -PathType Leaf 꼴만' }
    return [IO.File]::Exists($q) }
  if ($PathType) { Add-Violation "Test-Path -PathType 은 KUBECONFIG 확인에만: $q" }
  if ($q.EndsWith('.vault-token', [StringComparison]::OrdinalIgnoreCase)) { Add-Event 'fs:vault-token'; return [bool]$global:VaultTokenFile }
  if ($q.EndsWith('powershell.config.json', [StringComparison]::OrdinalIgnoreCase)) { $sc = Cfg-Scope $q; Add-Event "cfg:test:$sc"; return ($null -ne $global:CfgText[$sc]) }
  if (@($global:TmpFiles) -ccontains $q) { Add-Event 'fs:tmp-test'; return [IO.File]::Exists($q) }
  if ($q.StartsWith('Env:', [StringComparison]::OrdinalIgnoreCase)) { return (Microsoft.PowerShell.Management\Test-Path -LiteralPath $q) }
  Add-Violation "Test-Path 다른 경로: $q"
  $false }
function Get-Content { [CmdletBinding()] param([Parameter(Position = 0)]$Path, [string]$LiteralPath = '', [switch]$Raw, [string]$Encoding = '')
  $q = [string]$Path; if ($LiteralPath) { $q = $LiteralPath }
  if ($q.EndsWith('powershell.config.json', [StringComparison]::OrdinalIgnoreCase)) { $sc = Cfg-Scope $q; Add-Event "cfg:read:$sc"; if (-not $Raw) { Add-Violation 'Get-Content 에 -Raw 없음(설정 파일)' }; return $global:CfgText[$sc] }
  if (@($global:TmpFiles) -ccontains $q) {
    Add-Event 'fs:tmp-read'
    if (-not $Raw) { Add-Violation 'Get-Content 에 -Raw 없음(임시 파일)' }
    # port-forward slow 모드: 표준 출력 파일 읽기 n 번 뒤에 Forwarding 줄이 생긴다
    if ($null -ne $global:PfLazy -and (SEq $global:PfLazy['path'] $q)) {
      if ([int]$global:PfLazy['left'] -gt 0) { $global:PfLazy['left'] = [int]$global:PfLazy['left'] - 1 }
      else { [IO.File]::WriteAllText($q, [string]$global:PfLazy['text'], $Utf8); $global:PfLazy = $null } }
    $t = [IO.File]::ReadAllText($q, $Utf8)
    # 리뷰 B2R2-1: 실물 Get-Content -Raw 는 빈 파일에 아무것도 내지 않는다(AutomationNull — [string] 으로 .NET 메서드에 넘기면 null · 진행 기록 B2-log 「리뷰 고침 r2」 탐침) — 모의도 출력 0
    if ($t.Length -eq 0) { return }
    return $t }
  Add-Violation "Get-Content 다른 경로(설정 파일 둘 · 모의 임시 파일만): $q"
  $null }
function New-TemporaryFile { [CmdletBinding()] param()
  $global:TmpSeq = [int]$global:TmpSeq + 1
  $p = Join-Path $TmpDir ("t080-$RunId-{0:D4}.tmp" -f $global:TmpSeq)
  [IO.File]::WriteAllText($p, '', $Utf8)
  [void]$global:TmpFiles.Add($p)
  Add-Event 'fs:tmp-new'
  [System.IO.FileInfo]::new($p) }
function Clear-Content { [CmdletBinding()] param([Parameter(Position = 0)]$Path, [string]$LiteralPath = '')
  $q = [string]$Path; if ($LiteralPath) { $q = $LiteralPath }
  if (@($global:TmpFiles) -ccontains $q) { [IO.File]::WriteAllText($q, '', $Utf8); Add-Event 'fs:tmp-clear'; return }
  Add-Violation "Clear-Content 다른 경로: $q" }
# Remove-Item: Env: = 그 변수를 지운다(블록 설계 그대로) · 모의 임시 파일 = 기록만(하네스는 파일을 지우지 않는다) · 그 밖 = 위반
function Remove-Item { [CmdletBinding()] param([Parameter(Position = 0)]$Path, [string]$LiteralPath = '', [switch]$Recurse, [switch]$Force)
  $q = [string]$Path; if ($LiteralPath) { $q = $LiteralPath }
  if ($q.StartsWith('Env:', [StringComparison]::OrdinalIgnoreCase)) { $n = $q.Substring(4); Add-Event "env:remove:$n"; Clear-EnvVar $n; return }
  if (@($global:TmpFiles) -ccontains $q) { Add-Event 'fs:tmp-remove'; [void]$global:TmpRemoved.Add($q); return }
  Add-Violation "Remove-Item 다른 경로: $q" }
function Import-Module { param([Parameter(Position = 0)][string[]]$Name)
  if (-not (SEq (@($Name) -join ',') 'Microsoft.PowerShell.Utility,Microsoft.PowerShell.Security,Microsoft.PowerShell.Management')) { Add-Violation "Import-Module 인자: $(@($Name) -join ',')" }
  Add-Event 'mod:import' }
function Get-Module { param([Parameter(Position = 0)][string[]]$Name)
  Add-Event 'mod:get'
  foreach ($n in @($Name)) { if ($global:ModLog.ContainsKey($n) -and -not ($global:ModMissing -ccontains $n)) { [pscustomobject]@{ Name = $n; LogPipelineExecutionDetails = [bool]$global:ModLog[$n] } } } }
# Get-Command 가림: ForEach-Object(Core 스냅인 실효 값) · FakeSrc(실행 파일 종류 · 경로 모의 — curl.exe 첫 해석 = Application) 만 답하고 그 밖은 실물로 넘긴다
function Get-Command { [CmdletBinding()] param([Parameter(Position = 0)][string[]]$Name, [string[]]$CommandType, [switch]$All)
  $n0 = [string](@($Name)[0])
  if (@($Name).Count -eq 1 -and (SEq $n0 'ForEach-Object')) {
    Add-Event 'mod:core'
    if (-not (SEq (@($CommandType) -join ',') 'Cmdlet')) { Add-Violation 'Get-Command ForEach-Object 에 -CommandType Cmdlet 없음' }
    if ($global:CoreMissing) { return }
    $snap = $null
    if (-not $global:CoreNoSnap) { $snap = [pscustomobject]@{ Name = 'Microsoft.PowerShell.Core'; LogPipelineExecutionDetails = [bool]$global:CoreLog } }
    return [pscustomobject]@{ Name = 'ForEach-Object'; CommandType = 'Cmdlet'; PSSnapIn = $snap; Source = 'Microsoft.PowerShell.Core' } }
  if (@($Name).Count -eq 1 -and $null -ne $global:FakeSrc -and $global:FakeSrc.ContainsKey($n0)) { Add-Event "cmd:resolve:$n0"; $f = $global:FakeSrc[$n0]; if ($null -eq $f) { return }; return [pscustomobject]@{ Name = $n0; CommandType = [string]$f['type']; Source = [string]$f['src'] } }
  Microsoft.PowerShell.Core\Get-Command @PSBoundParameters }

# ---------------------------------------------------------------- 가드 확인 · 모의 상태
$MockNames = @('vault', 'vault.exe', 'kubectl', 'kubectl.exe', 'tofu', 'tofu.exe', 'curl', 'curl.exe', 'oci', 'gh', 'Read-Host', 'Set-Clipboard', 'Get-Clipboard', 'Add-Type', 'Set-PSDebug', 'Get-Date', 'Start-Sleep',
  'Get-ItemProperty', 'Get-ItemPropertyValue', 'Set-ItemProperty', 'New-ItemProperty', 'Remove-ItemProperty', 'New-Item', 'Set-Item', 'Set-Content', 'Out-File', 'Start-Transcript', 'Start-Process', 'Stop-Process', 'Invoke-Expression',
  'Start-Job', 'Start-ThreadJob', 'Invoke-WebRequest', 'Invoke-RestMethod', 'Test-Path', 'Get-Content', 'New-TemporaryFile', 'Clear-Content', 'Remove-Item', 'Import-Module', 'Get-Module', 'Get-Command')
function Assert-Guard {
  foreach ($n in $MockNames) {
    $c = Microsoft.PowerShell.Core\Get-Command $n -ErrorAction SilentlyContinue
    if ($null -eq $c -or $c.CommandType -ne 'Function') { throw "가드 실패: $n 이 모의 함수로 풀리지 않는다 — 블록을 실행하지 않는다" } }
  foreach ($a in @(Microsoft.PowerShell.Core\Get-Command vault, kubectl, tofu, oci, gh, vault.exe, kubectl.exe, tofu.exe -CommandType Application -All -ErrorAction SilentlyContinue)) {
    if (-not $a.Source.StartsWith($TrapDir, [StringComparison]::OrdinalIgnoreCase)) { throw "가드 실패: 실물 실행 파일이 PATH 에 남아 있다($($a.Source)) — 블록을 실행하지 않는다" } }
  if (-not (SEq $env:KUBECONFIG $FakeKubeconfig) -or [IO.File]::Exists($FakeKubeconfig)) { throw '가드 실패: KUBECONFIG 가 하네스의 없는 경로가 아니다 — 블록을 실행하지 않는다' }
  Assert-Types }
function Reset-Mocks {
  $global:WhatIfPreference = $OrigWhatIf
  $global:PSDefaultParameterValues = $OrigPSDPV.Clone()
  foreach ($n in 'Events', 'Prompts', 'ReadLog', 'ArgvLog', 'XArgv', 'ClipSets', 'Violations', 'EnvAtCall', 'CurlCalls', 'KubeCalls', 'VaultCalls', 'PutCalls', 'TmpFiles', 'TmpRemoved', 'SleepLog', 'ExtraSecrets', 'RegReads', 'DestroyCalls', 'RollbackCalls') { Set-Variable -Scope Global -Name $n -Value ([System.Collections.ArrayList]::new()) }
  $global:KvSeq = 0
  [T080HarnessLog]::Events = $global:Events
  [T080HarnessLog]::File = $null
  [T080HarnessConsole]::Reset(); [T080HarnessRng]::Reset(); [T080HarnessClipboard]::Reset(); [T080HarnessThread]::Reset()
  $global:TmpSeq = 0
  $global:Kv = @{}
  $global:KvList = @{}
  $global:F = @{ status = 'ok'; statusSeq = [System.Collections.Queue]::new(); metaErr = @{}; getErr = @{}; listErr = $false; put = 'ok'; tamper = ''; clipFail = $false; clipStuck = 0; destroy = 'ok'; rollback = 'ok'; hook = @{}; ctime = '' }
  # 레지스트리 기본 = 이 PC 실측 꼴(B2-log): 정책 키는 있고 값 없음 · 사용자 키 = EnableClipboardHistory 0 · ShellHotKeyUsed 1 · HistoryOldItemsLastCleanupTimestamp(QWORD) · 동기화 후보 없음
  $global:Reg = @{ $REG_POL = @{}; $REG_USR = @{ EnableClipboardHistory = [int]0; ShellHotKeyUsed = [int]1; HistoryOldItemsLastCleanupTimestamp = [long]133000000000000000 } }
  $global:RegThrow = @{}
  $global:ModLog = @{ 'Microsoft.PowerShell.Utility' = $false; 'Microsoft.PowerShell.Security' = $false; 'Microsoft.PowerShell.Management' = $false }
  $global:ModMissing = @()
  $global:CoreLog = $false; $global:CoreNoSnap = $false; $global:CoreMissing = $false
  $global:FakeSrc = @{ 'curl.exe' = @{ type = 'Application'; src = (Join-Path ([string]$env:SystemRoot) 'System32\curl.exe') }; 'vault' = @{ type = 'Application'; src = (Join-Path $HOME 'bin\vault.exe') }; 'kubectl' = @{ type = 'Application'; src = (Join-Path $HOME 'bin\kubectl.exe') } }
  $global:CfgText = @{ system = '{"Microsoft.PowerShell:ExecutionPolicy":"RemoteSigned","WindowsPowerShellCompatibilityModuleDenyList":["PSScheduledJob"]}'; user = $null }
  $global:Policy = @{}
  $global:Inputs = [System.Collections.Queue]::new()
  $global:ItemCount = 0
  $global:Allow = @{ put = $false; patch = $false; post = $false; marker = $false; getclip = $false; forms = $false; field = @(); getjson = $false; list = $false; kubectl = $false; cookie = $false; pf = $false; xff = $false
    delete = $false; date = $false; destroy = $false; rollback = $false; getver = $false }
  $global:PfLazy = $null
  $global:PfStarts = 0
  $global:TokenPolicies = @('default', 'root')
  $global:VaultTokenFile = $false
  $global:Now = [datetime]::new(2026, 12, 10, 5, 0, 0, [DateTimeKind]::Utc)
  $global:PfPort = $PF_PORT
  $global:CurlVersion = 'curl 8.17.0 (Windows) libcurl/8.17.0 Schannel'
  $global:Ak = New-AkModel
  $global:Ak['expiresPages'] = 0
  $global:Pub = New-PubModel
  $global:Kube = New-KubeModel
  $global:HttpFn = { param($req) Http-Model $req }
  foreach ($v in @(Get-ChildItem Env: | Where-Object { $_.Name -like 'VAULT_*' -or $_.Name -like 'JT_*' -or $_.Name -like '*_PROXY' -or @('SSL_CERT_FILE', 'SSL_CERT_DIR', 'CURL_CA_BUNDLE', 'SSLKEYLOGFILE') -contains $_.Name })) { Clear-EnvVar $v.Name } }
Reset-Mocks
# 시드
function Seed-Owner { Seed-Kv $KV_OWNER ([ordered]@{ password = $OwnerPw; url = (Owner-Url); username = 'authentik_owner' }) }
function Seed-AkPresent { param([int]$current = 1) Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok; secret_key = $AkSk }) $current }
function Seed-AkList { $global:KvList[$KV_AK_LIST] = @('e2e', 'sources/') }
# LX9 뒤 kv(블록 X2 가 만든 꼴 — 설계 D7-7b): 판 1 … n-1 = destroyed(데이터 없음 · deletion_time 빈 값) · 판 n = {secret_key}(같은 값) · created_time = X2 의 put-at 꼴(나노초)
#   -Alive = 살아 있는 옛 판(destroy 안 됨) · -SoftDel = soft delete 만 된 옛 판(deletion_time 있음 · destroyed false — undelete 로 되살릴 수 있다)
function Seed-AkPurged { param([int]$current = 2, [int[]]$Alive = @(), [int[]]$SoftDel = @(), [int[]]$Gone = @())
  $three = [ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok; secret_key = $AkSk }
  $vers = @{}
  for ($k = 1; $k -lt $current; $k++) {
    if ($Gone -contains $k) { continue }
    $v = @{ data = $null; deletion_time = ''; destroyed = $true; created_time = '2026-12-01T00:00:00Z' }
    if ($Alive -contains $k) { $v = @{ data = $three; deletion_time = ''; destroyed = $false; created_time = '2026-12-01T00:00:00Z' } }
    if ($SoftDel -contains $k) { $v = @{ data = $three; deletion_time = '2026-12-09T00:00:00Z'; destroyed = $false; created_time = '2026-12-01T00:00:00Z' } }
    $vers[[string]$k] = $v }
  $vers[[string]$current] = @{ data = [ordered]@{ secret_key = $AkSk }; deletion_time = ''; destroyed = $false; created_time = '2026-12-10T04:50:00.123456789Z' }
  $global:Kv[$KV_AK] = @{ current = $current; versions = $vers } }
function Reg-Set { param([string]$tag, [string]$name, $value) $kk = $REG_USR; if (SEq $tag 'pol') { $kk = $REG_POL }; if (-not $global:Reg.ContainsKey($kk)) { $global:Reg[$kk] = @{} }; $global:Reg[$kk][$name] = $value }

# ---------------------------------------------------------------- 노출 검사(바늘: 비밀 전체 · base64 · 8자 조각 · SHA-256 hex)
$SECRET_KEYS = @('bootstrap_password', 'bootstrap_token', 'secret_key', 'password', 'url')
function Build-Needles {
  $vals = [System.Collections.Generic.List[string]]::new()
  $vals.Add($global:FAKE_ROOT); $vals.Add($global:FAKE_WRONG)
  foreach ($x in $global:ExtraSecrets) { $vals.Add([string]$x) }
  foreach ($path in @($global:Kv.Keys)) { foreach ($ver in @($global:Kv[$path]['versions'].Values)) {
      $d = $ver['data']; if ($null -eq $d) { continue }
      foreach ($k in @($d.Keys)) { if ($SECRET_KEYS -ccontains [string]$k) { $s = [string]$d[$k]; if ($s.Length -ge 8) { $vals.Add($s) } } } } }
  foreach ($b in @([T080HarnessRng]::Given)) { $vals.Add([Convert]::ToBase64String($b)); $vals.Add((B64Url $b)) }
  foreach ($pc in $global:PutCalls) { try { $o = ([string]$pc.body) | ConvertFrom-Json -AsHashtable; foreach ($k in @($o.Keys)) { $s = [string]$o[$k]; if ($s.Length -ge 8) { $vals.Add($s) } } } catch { } }
  $set = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
  foreach ($s in $vals) {
    [void]$set.Add($s)
    [void]$set.Add([Convert]::ToBase64String($Utf8.GetBytes($s)))
    if ($s.Length -gt 8 -and -not $s.Contains('://')) { for ($i = 0; $i -le $s.Length - 8; $i++) { [void]$set.Add($s.Substring($i, 8)) } }
    $hx = [Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($Utf8.GetBytes($s)))
    foreach ($h in @($hx, $hx.ToLowerInvariant())) { [void]$set.Add($h); [void]$set.Add($h.Substring(0, 16)) } }
  , @($set) }
function First-Needle { param([string]$text, $needles) foreach ($n in @($needles)) { if ($text.Contains($n)) { return $n } }; $null }
function Error-Text {
  $sb = [System.Text.StringBuilder]::new()
  foreach ($e in @($global:Error)) {
    [void]$sb.AppendLine([string]$e)
    if ($e -is [System.Management.Automation.ErrorRecord]) { [void]$sb.AppendLine($e.Exception.ToString()); [void]$sb.AppendLine([string]$e.TargetObject) }
    elseif ($e -is [Exception]) { [void]$sb.AppendLine($e.ToString()) } }
  $sb.ToString() }
$HarnessGlobals = @('Events', 'Prompts', 'ReadLog', 'ArgvLog', 'XArgv', 'ClipSets', 'Violations', 'EnvAtCall', 'CurlCalls', 'KubeCalls', 'VaultCalls', 'PutCalls', 'TmpFiles', 'TmpRemoved', 'SleepLog', 'ExtraSecrets', 'RegReads',
  'TmpSeq', 'Kv', 'KvList', 'F', 'Reg', 'RegThrow', 'ModLog', 'ModMissing', 'CoreLog', 'CoreNoSnap', 'CoreMissing', 'FakeSrc', 'CfgText', 'Policy', 'Inputs', 'ItemCount', 'Allow', 'TokenPolicies', 'VaultTokenFile',
  'Now', 'PfPort', 'CurlVersion', 'Ak', 'Pub', 'Kube', 'HttpFn', 'CaseChecks', 'LastText', 'LastItems', 'GvBefore', 'EXPECTED_ADDR', 'FAKE_ROOT', 'FAKE_WRONG', 'Error', 'WhatIfPreference', 'PSDefaultParameterValues',
  'PolicyPaths', 'BGate', 'StaticText', 'LASTEXITCODE', 'StackTrace', 'CaseEnvNames', 'PfLazy', 'PfStarts', 'DestroyCalls', 'RollbackCalls', 'KvSeq')
function Flat-Text { param($v)
  if ($null -eq $v) { return '' }
  if ($v -is [string]) { return $v }
  if ($v -is [System.Collections.IDictionary]) { return ((@($v.Keys) | ForEach-Object { [string]$_ + '=' + [string]$v[$_] }) -join "`n") }
  if ($v -is [System.Collections.IEnumerable]) { return ((@($v) | ForEach-Object { [string]$_ }) -join "`n") }
  [string]$v }
function Snapshot-Globals { $h = @{}; foreach ($g in @(Get-Variable -Scope Global)) { $h[$g.Name] = $g.Value }; $h }
function Globals-Hit { param($before, $needles)
  foreach ($g in @(Get-Variable -Scope Global)) {
    if ($HarnessGlobals -contains $g.Name) { continue }
    if ($before.ContainsKey($g.Name) -and [object]::ReferenceEquals($before[$g.Name], $g.Value)) { continue }
    $hit = First-Needle (Flat-Text $g.Value) $needles
    if ($null -ne $hit) { return "`$$($g.Name)(바늘 길이 $($hit.Length))" } }
  $null }
function Ev-Index { param([string]$e, [int]$from = 0) for ($i = [Math]::Max(0, $from); $i -lt $global:Events.Count; $i++) { if (SEq $global:Events[$i] $e) { return $i } }; -1 }
function Ev-First { param([string]$prefix, [int]$from = 0) for ($i = [Math]::Max(0, $from); $i -lt $global:Events.Count; $i++) { if (([string]$global:Events[$i]).StartsWith($prefix, [StringComparison]::Ordinal)) { return $i } }; -1 }
function Ev-Last { param([string]$prefix) for ($i = $global:Events.Count - 1; $i -ge 0; $i--) { if (([string]$global:Events[$i]).StartsWith($prefix, [StringComparison]::Ordinal)) { return $i } }; -1 }
function Ev-Count { param([string]$prefix) @($global:Events | Where-Object { ([string]$_).StartsWith($prefix, [StringComparison]::Ordinal) }).Count }

# ---------------------------------------------------------------- 실행기
$Results = [System.Collections.ArrayList]::new()
$global:BGate = @{}
$global:StaticText = @{}
$OnlyPats = @(); if ($Only) { $OnlyPats = @($Only -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
$Listed = [System.Collections.ArrayList]::new()
function Selected { param([string]$id) if ($OnlyPats.Count -eq 0) { return $true }; foreach ($p in $OnlyPats) { if ($id -like $p) { return $true } }; $false }
function Check { param([string]$name, [bool]$ok, [string]$detail = '', [switch]$Gate) [void]$global:CaseChecks.Add([pscustomobject]@{ name = $name; ok = $ok; detail = $detail; gate = [bool]$Gate }) }
function Finish-Case { param([string]$id, [string]$group, [string]$desc, [string]$text, [string]$blk = '')
  $bad = @($global:CaseChecks | Where-Object { -not $_.ok })
  [void]$Results.Add([pscustomobject]@{ id = $id; group = $group; blk = $blk; desc = $desc; pass = ($bad.Count -eq 0 -and $global:CaseChecks.Count -gt 0); total = $global:CaseChecks.Count; failed = $bad.Count
      detail = (($bad | Select-Object -First 3 | ForEach-Object { $_.name + $(if ($_.detail) { ' [' + $_.detail + ']' } else { '' }) }) -join ' | ') })
  if ($Show -and $id -like $Show) { Write-Host "---- $id 화면 출력 ----`n$text`n" -ForegroundColor DarkGray } }
function End-Line { param($lines) for ($i = @($lines).Count - 1; $i -ge 0; $i--) { $t = ([string]@($lines)[$i]).Trim(); if ($t.Length -gt 0) { return $t } }; '' }
# 런타임 사례 1개 — 공통 사후 조건(노출 0 · 위반 0 · 함정 0 · 순서 · 끝 줄 문법 …)은 모든 사례에서 돈다
function Run-Case {
  param([string]$Id, [string]$Desc, [string]$Block, [string]$Group = '', [scriptblock]$Setup = $null, [scriptblock]$Setup2 = $null, [string[]]$Inputs = @(), [hashtable]$Envs = @{}, [string]$Keys = $null,
    [string]$End = '', [string]$EndLike = '', [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [scriptblock]$Post2 = $null, [hashtable]$Allow = @{}, [int]$Left = 0,
    [switch]$Judge, [switch]$NoVault, [switch]$NoSecure, [switch]$NoClipCheck, [switch]$ClipFirst, [string]$Culture = '', [switch]$Throws)
  if (-not (Selected $Id)) { return }
  if (-not $Group) { $Group = $Block }
  if ($List) { [void]$Listed.Add("$Id  [$Group]  $Desc"); return }
  $file = [string]$BLOCKS[$Block]
  if ($global:BGate.ContainsKey($Block) -and $global:BGate[$Block]) {
    $global:CaseChecks = [System.Collections.ArrayList]::new()
    Check "정적 관문 통과(블록 $file)" $false ([string]$global:BGate[$Block])
    Finish-Case $Id $Group $Desc '(정적 관문 FAIL — 실행하지 않았다)' $Block
    return }
  Assert-Guard
  Reset-Mocks
  foreach ($k in @($Allow.Keys)) { $global:Allow[$k] = $Allow[$k] }
  $global:CaseChecks = [System.Collections.ArrayList]::new()
  $global:CaseEnvNames = @($Envs.Keys)
  if ($Setup) { try { & $Setup } catch { Check 'setup 실행' $false ([string]$_.Exception.Message) } }
  if ($Setup2) { try { & $Setup2 } catch { Check 'setup2 실행' $false ([string]$_.Exception.Message) } }
  if ($null -ne $Keys) { [T080HarnessConsole]::Type($Keys) }
  foreach ($x in $Inputs) { $global:Inputs.Enqueue($x) }
  foreach ($k in @($Envs.Keys)) { Set-EnvVar $k ([string]$Envs[$k]) }
  $global:Error.Clear()
  $gvBefore = Snapshot-Globals
  $global:GvBefore = $gvBefore
  $items = [System.Collections.ArrayList]::new()
  $threw = $false; $errMsg = ''
  $path = Join-Path $BlockDir $file
  $global:ItemCount = 0
  if ([IO.File]::Exists($path)) {
    Assert-Types
    # (B2-2) -Culture: 블록을 돌리는 동안만 현재 문화권을 바꾼다(th-TH = 불기 · 날짜 꼴이 문화권을 타면 글자가 달라진다 — 블록 X revoked-at 의 InvariantCulture 사례)
    $cul0 = $null
    if ($Culture) { $cul0 = [Globalization.CultureInfo]::CurrentCulture; [Globalization.CultureInfo]::CurrentCulture = [Globalization.CultureInfo]::GetCultureInfo($Culture) }
    try { & $path *>&1 | ForEach-Object { [void]$items.Add($_); $global:ItemCount++ } }
    catch { $threw = $true; $errMsg = [string]$_.Exception.Message }
    finally { if ($null -ne $cul0) { [Globalization.CultureInfo]::CurrentCulture = $cul0 } } }
  else { $threw = $true; $errMsg = '블록 파일 없음' }
  $lines = @($items | ForEach-Object { [string]$_ })
  $text = $lines -join "`n"
  $global:LastText = $text
  $global:LastItems = $items
  $endLine = End-Line $lines
  # ---- 끝 줄(정확 · 정규식) · 문법(판정 셋) · 예외 0
  if ($End) { Check "끝 줄 = $End" (SEq $endLine $End) "실제 '$endLine'" }
  if ($EndLike) { Check "끝 줄 ~ $EndLike" ($endLine -cmatch $EndLike) "실제 '$endLine'" }
  Check '끝 줄 문법(정상 꼴 또는 판정 셋 WAIT · FAIL · STOP — ST P-36 · P-43 e)' ($endLine -cmatch $GRAMMAR[$Block]) "실제 '$endLine'"
  # (B2-3) -Throws(ERR 사례): 모의가 던진 예상 밖 예외는 블록 밖으로 나가고(catch 0) 그 전에 finally 가 STOP error(<단계>) 끝 줄을 낸다
  if ($Throws) { Check '예외 1(모의가 던진 예상 밖 예외 — finally 가 끝 줄을 먼저 낸다)' ($threw -and $errMsg.StartsWith('하네스 모의: 예상 밖 예외', [StringComparison]::Ordinal)) $errMsg }
  else { Check '예외 0(모든 갈래가 끝 줄로 끝난다)' (-not $threw) $errMsg }
  foreach ($w in $Want) { Check "want: $w" $text.Contains($w) }
  foreach ($w in $NotWant) { Check "notwant: $w" (-not $text.Contains($w)) }
  # ---- 노출 0(화면 · 프롬프트 · argv · Set-Clipboard 값 · $Error · 환경 변수 · 바뀐 전역)
  $needles = Build-Needles
  $surfaces = [ordered]@{ '화면(모든 스트림)' = $text; '프롬프트' = ($global:Prompts -join "`n"); 'argv' = (@($global:ArgvLog) + @($global:XArgv) -join "`n"); 'Set-Clipboard 값' = ($global:ClipSets -join "`n"); '$Error' = (Error-Text); '환경 변수(사례가 넣은 것 밖)' = (Env-Text @($Envs.Keys)) }
  foreach ($sn in $surfaces.Keys) { $hit = First-Needle ([string]$surfaces[$sn]) $needles; Check "노출 0: $sn" ($null -eq $hit) $(if ($null -ne $hit) { "바늘(길이 $($hit.Length)) 발견" } else { '' }) }
  $gHit = Globals-Hit $gvBefore $needles
  Check '노출 0: 전역 변수(새로 생기거나 바뀐 것)' ($null -eq $gHit) ([string]$gHit)
  $envHit = $null
  foreach ($s in $global:EnvAtCall) { $h = First-Needle ([string]$s.text) $needles; if ($null -ne $h) { $envHit = "$($s.who) 호출 시점(바늘 길이 $($h.Length))"; break } }
  Check '모의 호출 시점 env 에 비밀 0(vault 는 VAULT_TOKEN 만 예외)' ($null -eq $envHit) ([string]$envHit)
  Check '화면에 제어 문자 0(LF 밖 — 응답 문자열은 ? 로 바꿔 낸다)' (-not ($text -cmatch '[\p{Cc}-[\n]]'))
  $errLeft = @($global:Error | Where-Object { -not ($threw -and ($_ -is [System.Management.Automation.ErrorRecord]) -and (SEq ([string]$_.Exception.Message) $errMsg)) })
  Check '$Error 에 블록이 남긴 기록 0(finally 가 이 실행분을 지운다)' ($errLeft.Count -eq 0) "남은 기록 $($errLeft.Count)"
  # ---- 순서: 첫 동작 = Set-PSDebug -Off · 모듈 로깅 확인 → 값이 오가는 동작 · 보안 입력 직후 = 클립보드 비움
  Check '첫 동작 = Set-PSDebug -Off 1회' ((Ev-Index 'psdebug:off') -eq 0 -and (Ev-Count 'psdebug:off') -eq 1) $(if ($global:Events.Count) { "첫 사건 $($global:Events[0])" } else { '사건 0' })
  $iVal = -1
  foreach ($pfx in 'vault:', 'curl:local', 'curl:public', 'kubectl:', 'read:secure') { $j = Ev-First $pfx; if ($j -ge 0 -and ($iVal -lt 0 -or $j -lt $iVal)) { $iVal = $j } }
  if ($iVal -ge 0) {
    $iPol = Ev-First 'reg:policy:'; $iMod = Ev-First 'mod:get'; $iCore = Ev-First 'mod:core'; $iCs = Ev-First 'cfg:test:system'; $iCu = Ev-First 'cfg:test:user'
    Check '모듈 로깅 4키 · 실효 확인(모듈 · Core 스냅인 · 설정 파일 둘)이 값이 오가는 첫 동작보다 먼저' ($iPol -ge 0 -and $iPol -lt $iVal -and $iMod -ge 0 -and $iMod -lt $iVal -and $iCore -ge 0 -and $iCore -lt $iVal -and $iCs -ge 0 -and $iCs -lt $iVal -and $iCu -ge 0 -and $iCu -lt $iVal) "정책 $iPol · mod $iMod · core $iCore · cfg $iCs/$iCu · 첫 값 동작 $iVal" }
  $badClip = @(); for ($i = 0; $i -lt $global:Events.Count; $i++) { if ((SEq $global:Events[$i] 'read:secure') -and -not ((($i + 1) -lt $global:Events.Count) -and ([string]$global:Events[$i + 1]).StartsWith('clip:set:null', [StringComparison]::Ordinal))) { $badClip += $i } }
  Check '보안 입력(root 토큰) 바로 다음 동작 = 클립보드 비움(빈 값)' ($badClip.Count -eq 0) "어긋난 사건 위치 $($badClip -join ',')"
  # ---- 위생: 위반 0 · 함정 0 · 성공 스트림 0 · 클립보드 쓰기 · 입력 가림 · env 정리
  Check '위반 0(허용 목록 밖 호출 · 인자 꼴 · 쓰기 금지 · 레지스트리 쓰기 · Authorization 공개 요청 …)' ($global:Violations.Count -eq 0) $(if ($global:Violations.Count) { [string]$global:Violations[0] } else { '' })
  Check '함정 표식 0(실물 vault · kubectl · tofu · oci · gh 실행 파일이 불리지 않았다)' ((Trap-Markers) -eq 0)
  $succ = @($items | Where-Object { -not ($_ -is [System.Management.Automation.InformationRecord] -or $_ -is [System.Management.Automation.WarningRecord] -or $_ -is [System.Management.Automation.ErrorRecord] -or $_ -is [System.Management.Automation.VerboseRecord] -or $_ -is [System.Management.Automation.DebugRecord]) })
  Check '성공 스트림 0(출력은 Write-Host/Write-Warning 뿐)' ($succ.Count -eq 0) "성공 스트림 $($succ.Count)개"
  Check 'Set-Clipboard 는 빈 값(비움)만 — 값을 올리는 길은 RV 의 DataObject 뿐' (@($global:ClipSets | Where-Object { ([string]$_).Length -gt 0 }).Count -eq 0)
  if (-not (SEq $Block 'RV')) { Check '클립보드 DataObject 쓰기 0(RV 밖 — ST P-20)' ([T080HarnessClipboard]::Writes -eq 0) "쓰기 $([T080HarnessClipboard]::Writes)" }
  Check '입력은 전부 가려진다(비밀 = -AsSecureString · 정지점 단어 = -MaskInput) · 비밀(hvs. · MOCK)은 -AsSecureString' (@($global:ReadLog | Where-Object { -not $_.secure -and -not $_.masked }).Count -eq 0 -and @($global:ReadLog | Where-Object { (([string]$_.value).Contains('hvs.') -or ([string]$_.value).Contains('MOCK')) -and -not $_.secure }).Count -eq 0)
  Check "남은 입력 = $Left(정지점 누락 · 초과 없음)" ($global:Inputs.Count -eq $Left) "남은 입력 $($global:Inputs.Count)"
  foreach ($vn in 'VAULT_TOKEN', 'VAULT_ADDR') {
    if ($Envs.ContainsKey($vn)) { Check "env: 시작 전 $vn 은 블록이 건드리지 않는다" (SEq ([Environment]::GetEnvironmentVariable($vn)) ([string]$Envs[$vn])) }
    else { Check "env: 블록이 만든 $vn 없음" (-not (Microsoft.PowerShell.Management\Test-Path "Env:$vn")) } }
  # ---- 블록 성격별
  if ($Judge) { Check '판정 블록 · 모드: 쓰기 호출 0(kv put · PATCH · POST · 표식 GET · 클립보드 쓰기 — ST)' ($global:PutCalls.Count -eq 0 -and @($global:CurlCalls | Where-Object { -not (@('GET', 'HEAD') -ccontains $_.method) -or $_.marker }).Count -eq 0 -and [T080HarnessClipboard]::Writes -eq 0) }
  if ($NoVault) { Check 'Vault 호출 0(vault CLI 사건 0)' ((Ev-First 'vault:') -lt 0) $(if ((Ev-First 'vault:') -ge 0) { [string]$global:Events[(Ev-First 'vault:')] } else { '' }) }
  if ($NoSecure) { Check 'root 토큰 입력 0(보안 입력 정지점까지 가지 않았다)' ((Ev-First 'read:secure') -lt 0) }
  if ($NoClipCheck) { Check '클립보드 점검 0(레지스트리 클립보드 자리 읽기 0 — P probe · V)' ((Ev-First 'reg:clip:') -lt 0) }
  if ($ClipFirst) {
    $iReg = Ev-First 'reg:clip:'; $iV = Ev-First 'vault:'; $iS = Ev-First 'read:secure'
    Check '클립보드 점검이 root 토큰 정지점 · Vault 호출보다 먼저(D7-1 · P-46)' ($iReg -ge 0 -and ($iV -lt 0 -or $iReg -lt $iV) -and ($iS -lt 0 -or $iReg -lt $iS)) "reg $iReg · vault $iV · secure $iS" }
  $secRead = @($global:ReadLog | Where-Object { $_.secure })
  if ($secRead.Count -gt 0 -and (Ev-First 'vault:') -ge 0) {
    $iInfo = -1
    for ($i = 0; $i -lt $items.Count; $i++) { if (([string]$items[$i]).StartsWith('INFO vault CLI: ', [StringComparison]::Ordinal)) { $iInfo = $i; break } }
    Check '순서: INFO vault CLI 줄이 root 토큰 프롬프트보다 먼저 화면에 나온다' ($iInfo -ge 0 -and $iInfo -lt [int]$secRead[0].items) "INFO 순번 $iInfo · 프롬프트 시점 출력 수 $($secRead[0].items)" }
  if ($Post) { try { & $Post } catch { Check 'post 단언 실행(예외 없음)' $false ([string]$_.Exception.Message) } }
  if ($Post2) { try { & $Post2 } catch { Check 'post2 단언 실행(예외 없음)' $false ([string]$_.Exception.Message) } }
  foreach ($k in @($Envs.Keys)) { Clear-EnvVar $k }
  foreach ($v in @(Get-ChildItem Env: | Where-Object { $_.Name -like 'VAULT_*' })) { Clear-EnvVar $v.Name }
  # V 사례가 넣은 가짜 kubeconfig(또는 지운 KUBECONFIG)를 하네스 기본값(없는 경로)으로 되돌린다 — 다음 사례의 가드가 본다
  Set-EnvVar 'KUBECONFIG' $FakeKubeconfig
  $global:CaseEnvNames = @()
  Finish-Case $Id $Group $Desc $text $Block }

# ---------------------------------------------------------------- 정적 관문 · 구조(블록을 실행하지 않는다 — 블록마다 런타임 사례보다 먼저)
$CmdBase = @('Read-Host', 'Write-Host', 'Write-Warning', 'Set-Clipboard', 'Get-ItemProperty', 'Get-ItemPropertyValue', 'Test-Path', 'Get-ChildItem', 'Remove-Item', 'Remove-Variable', 'Get-Command',
  'ConvertFrom-Json', 'ConvertFrom-SecureString', 'Where-Object', 'ForEach-Object', 'Select-Object', 'Sort-Object', 'Set-StrictMode', 'Set-PSDebug', 'Import-Module', 'Get-Module', 'Get-Content', 'Split-Path', 'Join-Path', 'Start-Sleep', 'vault')
$TypeBase = @('string', 'System.String', 'Convert', 'System.Convert', 'StringComparison', 'System.StringComparison', 'object', 'System.Object', 'System.Security.Cryptography.SHA256', 'System.Text.Encoding',
  'Array', 'System.Array', 'regex', 'DateTimeOffset', 'System.DateTimeOffset', 'Globalization.CultureInfo', 'System.Globalization.CultureInfo', 'Math', 'System.Math', 'int', 'System.Int32', 'double', 'long',
  'System.Collections.ArrayList')
$VBase = @('version', 'status -format=json', 'token lookup -format=json')
$StaticCfg = @{
  R  = @{ Cmds = $CmdBase; Types = $TypeBase; Reads = 1; Owners = @('readSecret'); VSigs = @($VBase + 'kv metadata get' + 'kv get -format=json' + 'kv list -format=json'); Clip = $true; Fin = 'env' }
  W  = @{ Cmds = @($CmdBase + 'ConvertTo-Json'); Types = @($TypeBase + 'Security.Cryptography.RandomNumberGenerator'); Reads = 2; Owners = @('readSecret', 'stopWord'); VSigs = @($VBase + 'kv metadata get' + 'kv get -format=json' + 'kv put -cas=0'); Clip = $true; Fin = 'env' }
  RV = @{ Cmds = @($CmdBase + 'Add-Type' + 'Get-Clipboard' + 'Get-Date' + 'Start-Sleep'); Types = @($TypeBase + 'Console' + 'ConsoleKey' + 'Windows.Forms.Clipboard' + 'Windows.Forms.DataObject' + 'Windows.Forms.DataFormats' + 'IO.MemoryStream' + 'Threading.Thread'); Reads = 2; Owners = @('readSecret', 'stopWord'); VSigs = @($VBase + 'kv get -field=bootstrap_password'); Clip = $true; Fin = 'clip' }
  S0 = @{ Cmds = @($CmdBase + 'curl.exe' + 'New-TemporaryFile' + 'Clear-Content' + 'Get-Date' + 'Start-Sleep'); Types = $TypeBase; Reads = 1; Owners = @('readSecret'); VSigs = @($VBase + 'kv get -field=bootstrap_token'); Clip = $true; Fin = 'env' }
  S1 = @{ Cmds = @($CmdBase + 'curl.exe' + 'New-TemporaryFile' + 'Clear-Content' + 'Get-Date' + 'Start-Sleep'); Types = $TypeBase; Reads = 2; Owners = @('readSecret', 'stopWord'); VSigs = @($VBase + 'kv get -field=bootstrap_token'); Clip = $true; Fin = 'env' }
  # (r5 — U-6 (가)) P = probe 만: Vault · 클립보드(비움 포함) · 비밀 입력 · 레지스트리 클립보드 자리 0 — 그 명령을 허용 목록에서 뺀다(관문) · Read-Host = 정지점 probe 하나 · vault 0
  P  = @{ Cmds = @(@($CmdBase | Where-Object { @('vault', 'Set-Clipboard', 'Get-ItemPropertyValue', 'ConvertFrom-SecureString') -notcontains $_ }) + 'curl.exe' + 'New-TemporaryFile' + 'Clear-Content' + 'Get-Date'); Types = @($TypeBase + 'Security.Cryptography.RandomNumberGenerator'); Reads = 1; Owners = @('stopWord'); VSigs = @(); Clip = $false; Fin = 'none' }
  V  = @{ Cmds = @($CmdBase + 'kubectl' + 'curl.exe' + 'New-TemporaryFile' + 'Clear-Content' + 'Get-Date' + 'Start-Sleep' + 'Start-Process'); Types = @($TypeBase + 'Security.Cryptography.RandomNumberGenerator' + 'System.Net.IPAddress' + 'IO.Path'); Reads = 0; Owners = @(); VSigs = @(); Clip = $false; Fin = 'none' }
  # (B2-2) X = curl 블록(S0 앞부분 사본 + DELETE 둘 · 응답 헤더 Date) · Read-Host = root 토큰 · revoke(헬퍼 둘) · vault = S0 와 같은 꼴(-field=bootstrap_token 하나) /
  #   X2 = R · W 앞부분 사본 + 토큰 거부 확인(S0 curl 사본) · Read-Host = root 토큰 · 정지점 헬퍼 하나(purge · rollback · destroy) · vault 쓰기 = put -cas=<n> · destroy -versions= · rollback -version= 만
  X  = @{ Cmds = @($CmdBase + 'curl.exe' + 'New-TemporaryFile' + 'Clear-Content' + 'Get-Date'); Types = $TypeBase; Reads = 2; Owners = @('readSecret', 'stopWord'); VSigs = @($VBase + 'kv get -field=bootstrap_token'); Clip = $true; Fin = 'env' }
  X2 = @{ Cmds = @($CmdBase + 'ConvertTo-Json' + 'curl.exe' + 'New-TemporaryFile' + 'Clear-Content'); Types = $TypeBase; Reads = 2; Owners = @('readSecret', 'stopWord'); VSigs = @($VBase + 'kv metadata get' + 'kv get -format=json' + 'kv put "-cas=$' + 'kv destroy "-versions=$' + 'kv rollback "-version=$'); Clip = $true; Fin = 'env' } }
# (B2-2) 바이트 사본(설계 D7-7a 「앞부분 = S0 함수의 바이트 사본」 · D7-7b · D7-9 ⓕ 「X2 의 앞부분은 R · W 함수(+ 토큰 거부 확인의 S0 curl 함수)의 바이트 사본」) —
#   AST 로 뽑은 스크립트블록 글자의 sha256 이 원본 블록과 같아야 한다(한쪽만 바뀌어도 빨강 · $clipCheck 는 아래 Clip 블록 전부 대조가 따로 본다 · $stopWord 는 S1 · W · RV · P 공통)
$CopyMap = [ordered]@{
  X  = [ordered]@{ S0 = @('eq', 'has', 'prop', 'parseJson', 'clean', 'tilde', 'readSecret', 'http', 'det', 'verCheck', 'apiGet', 'num'); S1 = @('stopWord') }
  X2 = [ordered]@{ R = @('eq', 'has', 'prop', 'parseJson', 'clean', 'firstErr', 'tilde', 'readSecret', 'state', 'sameSet', 'oldVers'); W = @('sha', 'stopWord', 'state', 'sameSet', 'firstErr'); S0 = @('http', 'det') } }
function Sb-Sha { param($t) if ($null -eq $t) { return '' }; ([Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($Utf8.GetBytes([string]$t)))).ToLowerInvariant() }
# X2 의 SHA-256 은 secret_key 값 변수에만(bootstrap 값의 해시 계산 0 — D7-8 X2 행)
$X2ShaVars = @('sk', 'skSend', 'skBack', 'skRb', 'skOld')
# 블록 P · V 가 같은 바이트로 가진 공용 함수(공개 호스트 요청 · 엣지 판정 · 표식 — BJ-5 ⑧) · (r5 — U-6 (가)) P 의 judge(S0 사본 판정 GET · IP 분류)를 지워
#   IP 분류($ipParse · $ipKind)는 V 만 가진다 · P 의 S0 바이트 사본 대조($http · $det · $apiGet)도 없다
$PVShared = @('pubReq', 'edge', 'mkMarker', 'locPath', 'eq', 'prop', 'clean')
# 세 짧은 이름의 허용 멤버(그 밖 멤버 · 전체 이름 = FAIL — 하네스 ③)
$MockTypeMembers = @{ 'Console' = @('KeyAvailable', 'ReadKey'); 'Security.Cryptography.RandomNumberGenerator' = @('GetBytes'); 'Windows.Forms.Clipboard' = @('SetDataObject'); 'Threading.Thread' = @('CurrentThread') }
$ForbiddenTypes = @('System.Console', 'System.Windows.Forms.Clipboard', 'System.Security.Cryptography.RandomNumberGenerator', 'System.Threading.Thread')
$FinallyCmds = @('Write-Host', 'Write-Warning', 'Remove-Item', 'Remove-Variable', 'Set-Clipboard')
function Var-Name { param($n) $u = [string]$n.VariablePath.UserPath; $i = $u.LastIndexOf(':'); if ($i -ge 0) { $u.Substring($i + 1) } else { $u } }
function Cmd-Text { param($c) (@($c.CommandElements) | ForEach-Object { $_.Extent.Text }) -join ' ' }
function Is-Member { param($node, $expr, [string]$name, [bool]$invoke)
  if ($null -eq $node -or $node -isnot [System.Management.Automation.Language.MemberExpressionAst] -or $node.Static) { return $false }
  if (-not [object]::ReferenceEquals($node.Expression, $expr)) { return $false }
  if (-not (SEq $node.Member.Extent.Text $name)) { return $false }
  $isInv = $node -is [System.Management.Automation.Language.InvokeMemberExpressionAst]
  if ($invoke -ne $isInv) { return $false }
  if ($isInv -and $null -ne $node.Arguments -and $node.Arguments.Count -gt 0) { return $false }
  $true }
function Is-FlushStmt { param($s)
  if ($s -isnot [System.Management.Automation.Language.PipelineAst] -or $s.PipelineElements.Count -ne 1) { return $false }
  $ce = $s.PipelineElements[0]
  if ($ce -isnot [System.Management.Automation.Language.CommandExpressionAst]) { return $false }
  $m3 = $ce.Expression; if ($m3 -isnot [System.Management.Automation.Language.InvokeMemberExpressionAst]) { return $false }
  $m2 = $m3.Expression; if ($m2 -isnot [System.Management.Automation.Language.MemberExpressionAst]) { return $false }
  $m1 = $m2.Expression; if ($m1 -isnot [System.Management.Automation.Language.MemberExpressionAst]) { return $false }
  $v = $m1.Expression
  ($v -is [System.Management.Automation.Language.VariableExpressionAst]) -and [string]::Equals((Var-Name $v), 'Host', [StringComparison]::OrdinalIgnoreCase) -and
    (Is-Member $m1 $v 'UI' $false) -and (Is-Member $m2 $m1 'RawUI' $false) -and (Is-Member $m3 $m2 'FlushInputBuffer' $true) }
function Is-FlushOrTry { param($s) if (Is-FlushStmt $s) { return $true }; ($s -is [System.Management.Automation.Language.TryStatementAst]) -and $s.Body.Statements.Count -eq 1 -and (Is-FlushStmt $s.Body.Statements[0]) }
function Find-Inner { param($ast)
  $stmts = $ast.EndBlock.Statements
  if ($stmts.Count -ne 1 -or $null -ne $ast.BeginBlock -or $null -ne $ast.ProcessBlock -or $null -ne $ast.ParamBlock) { return $null }
  if ($stmts[0] -isnot [System.Management.Automation.Language.PipelineAst] -or $stmts[0].PipelineElements.Count -ne 1) { return $null }
  $c = $stmts[0].PipelineElements[0]
  if ($c -is [System.Management.Automation.Language.CommandAst] -and $c.InvocationOperator -eq [System.Management.Automation.Language.TokenKind]::Ampersand -and $c.CommandElements.Count -eq 1 -and $c.CommandElements[0] -is [System.Management.Automation.Language.ScriptBlockExpressionAst]) { return $c.CommandElements[0].ScriptBlock }
  $null }
function Sb-Names { param($ast) @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and $n.Right -is [System.Management.Automation.Language.CommandExpressionAst] -and $n.Right.Expression -is [System.Management.Automation.Language.ScriptBlockExpressionAst] }, $true) | ForEach-Object { Var-Name $_.Left }) }
function Get-SbText { param($ast, [string]$name)
  $as = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and (SEq (Var-Name $n.Left) $name) -and $n.Right -is [System.Management.Automation.Language.CommandExpressionAst] -and $n.Right.Expression -is [System.Management.Automation.Language.ScriptBlockExpressionAst] }, $true))
  if ($as.Count -ne 1) { return $null }
  $as[0].Right.Extent.Text }
function Get-SbAst { param($ast, [string]$name)
  $as = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and (SEq (Var-Name $n.Left) $name) -and $n.Right -is [System.Management.Automation.Language.CommandExpressionAst] -and $n.Right.Expression -is [System.Management.Automation.Language.ScriptBlockExpressionAst] }, $true))
  if ($as.Count -ne 1) { return $null }
  $as[0].Right.Expression }
# 403 detail 대조(P-49 · B2R-1) — 주석이 아니라 AST 로 본다: 'invalid/expired' 를 담은 문자열(상수 · 확장 문자열)은 파일 전체에서 정확히 1곳이고, 그곳은 $det 안
#   [string]::Equals($d, 'Token invalid/expired', [StringComparison]::Ordinal) 의 둘째 인자여야 한다 — -eq · -ceq · -like · -match · switch · 변수에 담기 · 이어 붙이기는 모두 빨강
#   (B2-2) -EndOk(블록 X): 끝 줄 글자 after=403(Token invalid/expired) 는 $end 에 = 로 대입하는 문자열 자리에만 더 허용한다(출력 — 비교가 아니다 · 설계 D7-7a 5) — 그 밖 자리는 그대로 빨강
function Is-EndAssign { param($n)
  $c = $n.Parent
  if ($c -isnot [System.Management.Automation.Language.CommandExpressionAst]) { return $false }
  $a = $c.Parent
  ($a -is [System.Management.Automation.Language.AssignmentStatementAst]) -and [object]::ReferenceEquals($a.Right, $c) -and $a.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and (SEq (Var-Name $a.Left) 'end') -and $a.Operator -eq [System.Management.Automation.Language.TokenKind]::Equals }
function Det-Ordinal-Bad { param($ast, [switch]$EndOk)
  $sbx = Get-SbAst $ast 'det'
  if ($null -eq $sbx) { return , @('$det 스크립트블록이 정확히 1곳이 아니다') }
  $lits = @($ast.FindAll({ param($n) ($n -is [System.Management.Automation.Language.StringConstantExpressionAst] -or $n -is [System.Management.Automation.Language.ExpandableStringExpressionAst]) -and ([string]$n.Value).IndexOf('invalid/expired', [StringComparison]::OrdinalIgnoreCase) -ge 0 }, $true))
  if ($EndOk) { $lits = @($lits | Where-Object { -not (Is-EndAssign $_) }) }
  if ($lits.Count -ne 1) { return , @("'invalid/expired' 를 담은 문자열 $($lits.Count)곳(1곳이어야 한다)") }
  $lit = $lits[0]
  $bad = @()
  if (-not ($lit -is [System.Management.Automation.Language.StringConstantExpressionAst] -and (SEq $lit.Value 'Token invalid/expired'))) { $bad += "L$($lit.Extent.StartLineNumber) 문자열이 정확히 Token invalid/expired 상수가 아니다" }
  $c = $lit.Parent
  $okCall = $c -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and $c.Static -and $c.Expression -is [System.Management.Automation.Language.TypeExpressionAst] -and
    @(@('string', 'System.String') | Where-Object { IEq $_ $c.Expression.TypeName.FullName }).Count -eq 1 -and (SEq $c.Member.Extent.Text 'Equals') -and $null -ne $c.Arguments -and $c.Arguments.Count -eq 3
  if ($okCall) {
    $a0 = $c.Arguments[0]; $a2 = $c.Arguments[2]
    $okCall = [object]::ReferenceEquals($c.Arguments[1], $lit) -and $a0 -is [System.Management.Automation.Language.VariableExpressionAst] -and (SEq (Var-Name $a0) 'd') -and
      $a2 -is [System.Management.Automation.Language.MemberExpressionAst] -and $a2.Static -and $a2.Expression -is [System.Management.Automation.Language.TypeExpressionAst] -and
      @(@('StringComparison', 'System.StringComparison') | Where-Object { IEq $_ $a2.Expression.TypeName.FullName }).Count -eq 1 -and (SEq $a2.Member.Extent.Text 'Ordinal') }
  if (-not $okCall) { $t = [string]$lit.Parent.Extent.Text; if ($t.Length -gt 60) { $t = $t.Substring(0, 60) + '…' }; $bad += "L$($lit.Extent.StartLineNumber) 상수가 [string]::Equals(`$d, …, [StringComparison]::Ordinal) 의 둘째 인자가 아니다: $t" }
  $inDet = $false; $p = $lit.Parent; while ($null -ne $p) { if ([object]::ReferenceEquals($p, $sbx)) { $inDet = $true; break }; $p = $p.Parent }
  if (-not $inDet) { $bad += "L$($lit.Extent.StartLineNumber) 대조가 `$det 밖에 있다" }
  , $bad }
function Bad-Cmds { param($ast, [string[]]$allowed, [string[]]$helpers, $inner)
  $bad = @()
  foreach ($c in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true)) {
    if ($c.InvocationOperator -eq [System.Management.Automation.Language.TokenKind]::Dot) { $bad += "L$($c.Extent.StartLineNumber) dot-source"; continue }
    $nm = $c.GetCommandName()
    if ($null -ne $nm) { if (-not (@($allowed | Where-Object { [string]::Equals($_, $nm, [StringComparison]::OrdinalIgnoreCase) }).Count)) { $bad += "L$($c.Extent.StartLineNumber) $nm" }; continue }
    $first = $c.CommandElements[0]
    if ($first -is [System.Management.Automation.Language.ScriptBlockExpressionAst] -and [object]::ReferenceEquals($first.ScriptBlock, $inner)) { continue }
    if ($first -is [System.Management.Automation.Language.VariableExpressionAst] -and (@($helpers) -ccontains $first.VariablePath.UserPath)) { continue }
    $bad += "L$($c.Extent.StartLineNumber) & $($first.Extent.Text)" }
  , $bad }
function Bad-Types { param($ast, [string[]]$allowed)
  $bad = @()
  foreach ($m in $ast.FindAll({ param($n) ($n -is [System.Management.Automation.Language.MemberExpressionAst]) -and $n.Static -and $n.Expression -is [System.Management.Automation.Language.TypeExpressionAst] }, $true)) {
    $tn = $m.Expression.TypeName.FullName
    if (-not (@($allowed | Where-Object { [string]::Equals($_, $tn, [StringComparison]::OrdinalIgnoreCase) }).Count)) { $bad += "L$($m.Extent.StartLineNumber) [$tn]::" ; continue }
    if ($MockTypeMembers.ContainsKey($tn)) { if (-not (@($MockTypeMembers[$tn]) -ccontains [string]$m.Member.Extent.Text)) { $bad += "L$($m.Extent.StartLineNumber) [$tn]::$($m.Member.Extent.Text)(허용 멤버 밖)" } } }
  foreach ($t in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.TypeExpressionAst] -or $n -is [System.Management.Automation.Language.TypeConstraintAst] }, $true)) {
    $tn = [string]$t.TypeName.FullName
    foreach ($ft in $ForbiddenTypes) { if ([string]::Equals($tn, $ft, [StringComparison]::OrdinalIgnoreCase)) { $bad += "L$($t.Extent.StartLineNumber) [$tn](전체 이름 금지 — 짧은 이름만)" } } }
  , $bad }
function Bad-Host { param($ast)
  $bad = @()
  foreach ($v in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.VariableExpressionAst] -and ([string]::Equals((Var-Name $n), 'Host', [StringComparison]::OrdinalIgnoreCase) -or [string]::Equals((Var-Name $n), 'ExecutionContext', [StringComparison]::OrdinalIgnoreCase)) }, $true)) {
    $m1 = $v.Parent; $m2 = $null; $m3 = $null
    if ($null -ne $m1) { $m2 = $m1.Parent }
    if ($null -ne $m2) { $m3 = $m2.Parent }
    $ok = [string]::Equals((Var-Name $v), 'Host', [StringComparison]::OrdinalIgnoreCase) -and (Is-Member $m1 $v 'UI' $false) -and (Is-Member $m2 $m1 'RawUI' $false) -and (Is-Member $m3 $m2 'FlushInputBuffer' $true)
    if (-not $ok) { $t = $v.Parent.Extent.Text; if ($t.Length -gt 60) { $t = $t.Substring(0, 60) + '…' }; $bad += "L$($v.Extent.StartLineNumber) $t" } }
  , $bad }
function Bad-Redir { param($ast)
  $bad = @()
  foreach ($r in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FileRedirectionAst] }, $true)) { if (-not (SEq $r.Location.Extent.Text '$null')) { $bad += "L$($r.Extent.StartLineNumber) $($r.Extent.Text)" } }
  , $bad }
function Bad-Secrets { param([string]$text) , @([regex]::Matches($text, '[A-Za-z0-9_\-+/=]{32,}') | Where-Object { $_.Value -cmatch '[A-Z]' -and $_.Value -cmatch '[a-z]' -and $_.Value -cmatch '[0-9]' } | ForEach-Object { $_.Value.Substring(0, 6) + '…' }) }
function Finally-Emitters { param($stmts)
  $bad = @()
  foreach ($s in @($stmts)) {
    if ($s -is [System.Management.Automation.Language.AssignmentStatementAst]) { continue }
    if ($s -is [System.Management.Automation.Language.PipelineAst]) {
      $last = $s.PipelineElements[$s.PipelineElements.Count - 1]
      if ($last -is [System.Management.Automation.Language.CommandAst]) { if ($FinallyCmds -notcontains [string]$last.GetCommandName()) { $bad += "L$($s.Extent.StartLineNumber) $($last.GetCommandName())" } }
      elseif ($last -is [System.Management.Automation.Language.CommandExpressionAst] -and $last.Expression -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and (@('RemoveAt', 'Clear') -contains [string]$last.Expression.Member.Value)) { }
      else { $bad += "L$($s.Extent.StartLineNumber) 값 출력 가능 식" }
      continue }
    if ($s -is [System.Management.Automation.Language.IfStatementAst]) { foreach ($c in $s.Clauses) { $bad += Finally-Emitters $c.Item2.Statements }; if ($null -ne $s.ElseClause) { $bad += Finally-Emitters $s.ElseClause.Statements }; continue }
    if ($s -is [System.Management.Automation.Language.TryStatementAst]) { $bad += Finally-Emitters $s.Body.Statements; foreach ($cc in $s.CatchClauses) { $bad += Finally-Emitters $cc.Body.Statements }; if ($null -ne $s.Finally) { $bad += Finally-Emitters $s.Finally.Statements }; continue }
    if ($s -is [System.Management.Automation.Language.LoopStatementAst]) { $bad += Finally-Emitters $s.Body.Statements; continue }
    $bad += "L$($s.Extent.StartLineNumber) 알 수 없는 문장($($s.GetType().Name))" }
  , $bad }
function Run-Static { param([string]$Block)
  $Id = "ST-static-$Block"
  # 관문은 -Only 와 무관하게 늘 계산한다(그 블록의 런타임 사례를 돌릴지 정한다) — 결과 줄은 선택된 때만 남긴다
  $record = Selected $Id
  if ($List) { if ($record) { [void]$Listed.Add("$Id  [ST]  정적 — $($BLOCKS[$Block])") }; return }
  $cfg = $StaticCfg[$Block]
  $file = [string]$BLOCKS[$Block]
  $global:CaseChecks = [System.Collections.ArrayList]::new()
  $path = Join-Path $BlockDir $file
  $exists = [IO.File]::Exists($path)
  Check '블록 파일 존재' $exists -Gate
  $bytes = [byte[]]@(); if ($exists) { $bytes = [IO.File]::ReadAllBytes($path) }
  Check 'BOM 없음 · CR 0 · TAB 0' ($bytes.Length -gt 0 -and -not ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB) -and @($bytes | Where-Object { $_ -eq 13 -or $_ -eq 9 }).Count -eq 0)
  $utf8ok = $true; try { [void][Text.UTF8Encoding]::new($false, $true).GetString($bytes) } catch { $utf8ok = $false }
  Check 'UTF-8 유효 · 끝 = } + LF 1개' ($utf8ok -and $bytes.Length -ge 2 -and $bytes[$bytes.Length - 2] -eq 0x7D -and $bytes[$bytes.Length - 1] -eq 0x0A)
  $text = $Utf8.GetString($bytes)
  $global:StaticText[$Block] = $text
  $lines = $text.Split("`n")
  $blank = 0; for ($i = 0; $i -lt $lines.Count - 1; $i++) { if ($lines[$i].Trim().Length -eq 0) { $blank++ } }
  Check '첫 줄 = & { · 빈 줄 0(파일 전체)' ($lines.Count -gt 1 -and (SEq $lines[0] '& {') -and $blank -eq 0) "빈 줄 $blank"
  $tk = $null; $er = $null
  $ast = [System.Management.Automation.Language.Parser]::ParseInput($text, [ref]$tk, [ref]$er)
  Check '파서 오류 0' ($er.Count -eq 0) $(if ($er.Count) { "L$($er[0].Extent.StartLineNumber) $($er[0].Message)" } else { '' }) -Gate
  $inner = Find-Inner $ast
  Check '최상위 문장 1개 = & { … } · } 뒤 남는 문자 0' ($null -ne $inner -and $ast.EndBlock.Statements[0].Extent.EndOffset -eq $text.Length - 1)
  $helpers = Sb-Names $ast
  $badCmd = Bad-Cmds $ast $cfg['Cmds'] $helpers $inner
  Check "명령 허용 목록($(@($cfg['Cmds']).Count)개 · 스크립트블록 헬퍼만 & 호출 — Start-Transcript · Out-File · Invoke-Expression · Start-Process · 절대 경로 실행 0)" ($badCmd.Count -eq 0) ($badCmd -join '; ') -Gate
  $badType = Bad-Types $ast $cfg['Types']
  Check '정적 .NET 호출 허용 목록 · 모의 형 셋은 짧은 이름 · 허용 멤버만(전체 이름 System.Console · System.Windows.Forms.Clipboard · System.Security.Cryptography.RandomNumberGenerator 0)' ($badType.Count -eq 0) ($badType -join '; ') -Gate
  $badHost = Bad-Host $ast
  Check '$Host · $ExecutionContext 는 $Host.UI.RawUI.FlushInputBuffer() 한 꼴만' ($badHost.Count -eq 0) ($badHost -join '; ') -Gate
  $badRedir = Bad-Redir $ast
  Check '파일 리다이렉트 0($null 만)' ($badRedir.Count -eq 0) ($badRedir -join '; ') -Gate
  if ($null -ne $inner) {
    $b0 = @($inner.EndBlock.Statements)
    $psd = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and [string]::Equals([string]$n.GetCommandName(), 'Set-PSDebug', [StringComparison]::OrdinalIgnoreCase) }, $true)).Count
    Check '본문 첫 문장 = Set-PSDebug -Off · 그 1곳뿐' ($b0.Count -gt 0 -and (SEq $b0[0].Extent.Text 'Set-PSDebug -Off') -and $psd -eq 1)
    $pre0 = @($b0 | ForEach-Object { $_.Extent.Text })
    $fixMissing = @(@('$WhatIfPreference = $false', "`$ConfirmPreference = 'High'", '$PSDefaultParameterValues = @{}', "`$ErrorActionPreference = 'Stop'", 'Set-StrictMode -Version 3.0') | Where-Object { $f = $_; @($pre0 | Where-Object { SEq $_ $f }).Count -ne 1 })
    Check '본문 직계 문장으로 세션 고정(WhatIf · Confirm · 기본 매개변수 · EAP Stop · StrictMode 3.0)' ($fixMissing.Count -eq 0) ($fixMissing -join '; ')
    $tries = @($b0 | Where-Object { $_ -is [System.Management.Automation.Language.TryStatementAst] })
    Check '본문 try 1개 + finally' ($tries.Count -eq 1 -and $null -ne $tries[0].Finally)
    if ($tries.Count -eq 1 -and $null -ne $tries[0].Finally) {
      $fe = Finally-Emitters $tries[0].Finally.Statements
      Check 'finally 는 Write-Host/Write-Warning · Remove-* · Set-Clipboard · 대입만(성공 스트림 출력 0)' ($fe.Count -eq 0) ($fe -join '; ')
      $fs = @($tries[0].Finally.Statements | ForEach-Object { $_.Extent.Text })
      if (SEq $cfg['Fin'] 'env') { Check 'finally 첫 두 문장 = 블록이 만든 VAULT_TOKEN · VAULT_ADDR 제거(D7-3 정리 순서)' ($fs.Count -ge 2 -and $fs[0].StartsWith('if ($tokenOwned) { Remove-Item Env:VAULT_TOKEN', [StringComparison]::Ordinal) -and $fs[1].StartsWith('if ($addrOwned) { Remove-Item Env:VAULT_ADDR', [StringComparison]::Ordinal)) }
      if (SEq $cfg['Fin'] 'clip') { Check 'finally 첫 문장 = 클립보드 비움(Ctrl+C · 예외에도 — D7-3a · §5-4 #8)' ($fs.Count -ge 1 -and $fs[0].StartsWith('try { Set-Clipboard -Value $null }', [StringComparison]::Ordinal)) }
      $lastW = @($tries[0].Finally.Statements)[-1]
      Check 'finally 마지막 문장 = 끝 줄 출력(Write-Host $end)' ($null -ne $lastW -and (SEq $lastW.Extent.Text 'Write-Host $end')) } }
  $badRead = @()
  $reads = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and [string]::Equals([string]$n.GetCommandName(), 'Read-Host', [StringComparison]::OrdinalIgnoreCase) }, $true))
  foreach ($c in $reads) {
    $p = $c.Parent; $owner = $null; $sbx = $null
    while ($null -ne $p -and $null -eq $sbx) { if ($p -is [System.Management.Automation.Language.ScriptBlockExpressionAst]) { $sbx = $p }; $p = $p.Parent }
    if ($null -ne $sbx) { $p = $sbx.Parent; while ($null -ne $p) { if ($p -is [System.Management.Automation.Language.AssignmentStatementAst] -and $p.Left -is [System.Management.Automation.Language.VariableExpressionAst]) { $owner = $p.Left.VariablePath.UserPath; break }; if ($p -is [System.Management.Automation.Language.ScriptBlockExpressionAst]) { break }; $p = $p.Parent } }
    if (-not (@($cfg['Owners']) -ccontains [string]$owner) -or $null -eq $sbx) { $badRead += "L$($c.Extent.StartLineNumber) 헬퍼 밖 Read-Host"; continue }
    $body = @($sbx.ScriptBlock.EndBlock.Statements)
    $iR = -1; for ($i = 0; $i -lt $body.Count; $i++) { if ($c.Extent.StartOffset -ge $body[$i].Extent.StartOffset -and $c.Extent.EndOffset -le $body[$i].Extent.EndOffset) { $iR = $i; break } }
    if ($iR -lt 1 -or -not (Is-FlushOrTry $body[$iR - 1])) { $badRead += "L$($c.Extent.StartLineNumber) 바로 앞 직계 문장이 입력 버퍼 비움이 아니다" } }
  Check "Read-Host $($cfg['Reads']) 곳 · 정지점 헬퍼($(@($cfg['Owners']) -join ' · ')) 안에서만 · 바로 앞 직계 문장 = 입력 버퍼 비움" ($badRead.Count -eq 0 -and $reads.Count -eq [int]$cfg['Reads']) "$($badRead -join '; ') · Read-Host $($reads.Count) 곳"
  $badVault = @()
  foreach ($c in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and [string]::Equals([string]$n.GetCommandName(), 'vault', [StringComparison]::Ordinal) }, $true)) {
    $el = @($c.CommandElements | Select-Object -Skip 1 | ForEach-Object { if ($_ -is [System.Management.Automation.Language.StringConstantExpressionAst]) { $_.Value } else { $_.Extent.Text } })
    $sig = ($el | Select-Object -First 3) -join ' '
    if (-not @(@($cfg['VSigs']) | Where-Object { $sig.StartsWith($_, [StringComparison]::Ordinal) }).Count) { $badVault += "L$($c.Extent.StartLineNumber) vault $sig" }
    foreach ($x in $el) { if (([string]$x).StartsWith('-field', [StringComparison]::Ordinal) -and -not @(@($cfg['VSigs']) | Where-Object { $_.EndsWith([string]$x, [StringComparison]::Ordinal) }).Count) { $badVault += "L$($c.Extent.StartLineNumber) $x" } } }
  Check "vault 호출 꼴(허용 접두: $(if (@($cfg['VSigs']).Count) { @($cfg['VSigs']) -join ' / ' } else { '없음 — vault 0' }))" ($badVault.Count -eq 0) ($badVault -join '; ')
  $curlBad = @()
  foreach ($c in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and [string]::Equals([string]$n.GetCommandName(), 'curl.exe', [StringComparison]::OrdinalIgnoreCase) }, $true)) {
    $first = ''; if ($c.CommandElements.Count -ge 2) { $first = $c.CommandElements[1].Extent.Text }
    if (-not ((SEq $first "'-q'") -or (SEq $first '-q') -or (SEq $first '@ca'))) { $curlBad += "L$($c.Extent.StartLineNumber) 첫 인자 $first" } }
  Check 'curl.exe 호출은 첫 인자 -q(또는 -q 로 시작하는 고정 인자 배열 @ca)' ($curlBad.Count -eq 0) ($curlBad -join '; ')
  Check '모듈 로깅 4키 가드 문장(PowerShellCore · UseWindowsPowerShellPolicySetting · Windows\PowerShell · EnableModuleLogging)' ($text.Contains('PowerShellCore\ModuleLogging') -and $text.Contains('UseWindowsPowerShellPolicySetting') -and $text.Contains('Windows\PowerShell\ModuleLogging') -and $text.Contains("'EnableModuleLogging') -eq 1"))
  Check '모듈 로깅 실효 확인 문장(Import-Module 셋 · Get-Module 둘 · Get-Command ForEach-Object -CommandType Cmdlet · 설정 파일 둘 텍스트 판정)' ($text.Contains('Import-Module Microsoft.PowerShell.Utility, Microsoft.PowerShell.Security, Microsoft.PowerShell.Management') -and $text.Contains('Get-Module Microsoft.PowerShell.Utility, Microsoft.PowerShell.Security') -and $text.Contains('Get-Module Microsoft.PowerShell.Management') -and $text.Contains('Get-Command ForEach-Object -CommandType Cmdlet') -and $text.Contains("-cmatch '(?i:ModuleLogging)|\x5Cu'") -and $text.Contains("(Join-Path `$PSHOME 'powershell.config.json')"))
  $kcRef = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.VariableExpressionAst] -and [string]::Equals([string]$n.VariablePath.UserPath, 'env:KUBECONFIG', [StringComparison]::OrdinalIgnoreCase) }, $true)).Count
  $kcOk = ($kcRef -eq 0) -or (SEq $Block 'V')
  Check 'MOCK 0 · 비밀처럼 보이는 상수 0 · hvs.<영숫자> 0 · Start-Transcript 0 · $env:KUBECONFIG 참조 0(V 밖)' (-not $text.Contains('MOCK') -and (Bad-Secrets $text).Count -eq 0 -and -not ($text -cmatch 'hvs\.[A-Za-z0-9]') -and -not $text.Contains('Start-Transcript') -and $kcOk) "$((Bad-Secrets $text) -join ', ') · KUBECONFIG 참조 $kcRef"
  $bad5 = @()
  foreach ($a5 in @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] }, $true))) {
    $lv = $a5.Left
    while ($lv -is [System.Management.Automation.Language.ConvertExpressionAst] -or $lv -is [System.Management.Automation.Language.AttributedExpressionAst]) { $lv = $lv.Child }
    while ($lv -is [System.Management.Automation.Language.MemberExpressionAst] -or $lv -is [System.Management.Automation.Language.IndexExpressionAst]) { if ($lv -is [System.Management.Automation.Language.IndexExpressionAst]) { $lv = $lv.Target } else { $lv = $lv.Expression } }
    if ($lv -isnot [System.Management.Automation.Language.VariableExpressionAst]) { continue }
    $vp = $lv.VariablePath; $up = [string]$vp.UserPath
    if ($vp.IsDriveQualified -and [string]::Equals([string]$vp.DriveName, 'env', [StringComparison]::OrdinalIgnoreCase)) { $nm = $up.Substring($up.IndexOf(':') + 1); if (-not (@('VAULT_ADDR', 'VAULT_TOKEN') -ccontains $nm)) { $bad5 += "L$($a5.Extent.StartLineNumber) `$env:$nm 대입" } }
    elseif ($vp.IsScript -or $vp.IsGlobal) { if (-not ($vp.IsGlobal -and (SEq (Var-Name $lv) 'LASTEXITCODE') -and $a5.Left -is [System.Management.Automation.Language.VariableExpressionAst])) { $bad5 += "L$($a5.Extent.StartLineNumber) $($lv.Extent.Text) 대입" } } }
  Check '$env: 대입은 VAULT_ADDR · VAULT_TOKEN 만 · $script: · $global: 대입은 $global:LASTEXITCODE 만' ($bad5.Count -eq 0) ($bad5 -join '; ')
  if ($cfg['Clip']) {
    $mine = Get-SbText $ast 'clipCheck'
    Check '클립보드 점검 함수 $clipCheck 가 정확히 1곳(D7-1 공통 · P-46)' ($null -ne $mine)
    # 함수를 가진 블록 모두가 같은 바이트여야 한다(한 블록만 바뀌어도 그 블록 · 나머지 모두가 빨강 — 기준 블록을 두지 않는다)
    $texts = [ordered]@{}
    # $BLOCKS 의 블록 가운데 Clip = $true 인 것 모두(빌드 4 — P judge 를 지워 P 는 빠진다 · 새 블록이 Clip 이면 함께 대조된다)
    foreach ($ob in @($BLOCKS.Keys)) { if ($StaticCfg.ContainsKey($ob) -and $StaticCfg[$ob]['Clip'] -and [IO.File]::Exists((Join-Path $BlockDir $BLOCKS[$ob]))) { $t2 = $null; $e2 = $null; $a2 = [System.Management.Automation.Language.Parser]::ParseInput([IO.File]::ReadAllText((Join-Path $BlockDir $BLOCKS[$ob]), $Utf8), [ref]$t2, [ref]$e2); $r2 = Get-SbText $a2 'clipCheck'; if ($null -ne $r2) { $texts[$ob] = $r2 } } }
    $distinct = @($texts.Values | Sort-Object -Unique -CaseSensitive)
    Check "클립보드 점검 함수가 그 함수를 가진 블록 모두에서 같은 바이트(가진 블록: $(@($texts.Keys) -join ' · '))" ($null -ne $mine -and $distinct.Count -eq 1 -and (SEq $mine $distinct[0])) "서로 다른 본문 $($distinct.Count)개" }
  if (SEq $Block 'S1') {
    $s0p = Join-Path $BlockDir $BLOCKS['S0']
    $diff = @()
    if ([IO.File]::Exists($s0p)) {
      $t3 = $null; $e3 = $null; $a3 = [System.Management.Automation.Language.Parser]::ParseInput([IO.File]::ReadAllText($s0p, $Utf8), [ref]$t3, [ref]$e3)
      # 사본 함수가 부르는 헬퍼($eq · $prop)까지 닫힌 집합으로 대조한다(B2R-5 — 빠지면 S1 의 $eq 만 바뀌어도 초록이었다)
      foreach ($hn in 'http', 'det', 'verCheck', 'apiGet', 'settingsGet', 'clean', 'eq', 'prop') { $x1 = Get-SbText $ast $hn; $x0 = Get-SbText $a3 $hn; if ($null -eq $x1 -or $null -eq $x0 -or -not (SEq $x1 $x0)) { $diff += $hn } } }
    else { $diff += 'S0 파일 없음' }
    Check 'S1 의 쓰기 전 확인 = S0 함수의 바이트 사본($http · $det · $verCheck · $apiGet · $settingsGet · $clean + 그 헬퍼 $eq · $prop — D7-5 · §5-4 #7 · B2R-5)' ($diff.Count -eq 0) ($diff -join ', ') }
  if (@('S0', 'S1', 'X', 'X2') -ccontains $Block) {
    $badDet = Det-Ordinal-Bad $ast -EndOk:(SEq $Block 'X')
    Check '403 detail 대조 = $det 안 [string]::Equals($d, ''Token invalid/expired'', [StringComparison]::Ordinal) 한 곳뿐(AST — 주석 제외 · 그 글자의 -eq · -ceq · -like · -match · switch 0 · P-49 · B2R-1 · (B2-2) X 는 끝 줄 $end 대입 글자만 더 허용)' ($badDet.Count -eq 0) ($badDet -join '; ') }
  if ($CopyMap.Contains($Block)) {
    $cdiff = @()
    foreach ($src in @($CopyMap[$Block].Keys)) {
      $sp = Join-Path $BlockDir $BLOCKS[$src]
      if (-not [IO.File]::Exists($sp)) { $cdiff += "$src 파일 없음"; continue }
      $t6 = $null; $e6 = $null; $a6 = [System.Management.Automation.Language.Parser]::ParseInput([IO.File]::ReadAllText($sp, $Utf8), [ref]$t6, [ref]$e6)
      foreach ($hn in @($CopyMap[$Block][$src])) {
        $h1 = Sb-Sha (Get-SbText $ast $hn); $h0 = Sb-Sha (Get-SbText $a6 $hn)
        if (-not $h1 -or -not $h0 -or -not (SEq $h1 $h0)) { $cdiff += "`$$hn($src $(if ($h0) { $h0.Substring(0, 8) } else { '없음' }) · $Block $(if ($h1) { $h1.Substring(0, 8) } else { '없음' }))" } } }
    $cnames = @($CopyMap[$Block].Keys | ForEach-Object { $_ + ' ' + (@($CopyMap[$Block][$_] | ForEach-Object { '$' + $_ }) -join ' · ') }) -join ' / '
    Check "$Block 앞부분 = 원본 블록 함수의 바이트 사본(AST 추출 글자 sha256 — $cnames)" ($cdiff.Count -eq 0) ($cdiff -join '; ') }
  if (@('X', 'X2') -ccontains $Block) {
    # 클립보드 = 비움만(값을 올리는 블록은 RV 하나 — D7-1 (r5c — UJ-1)) · 값 올림 · 읽기 · 생성 코드 경로 0
    $cw = @()
    foreach ($c in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and @('Set-Clipboard', 'Get-Clipboard') -contains [string]$n.GetCommandName() }, $true)) { if (-not (SEq $c.Extent.Text 'Set-Clipboard -Value $null')) { $cw += "L$($c.Extent.StartLineNumber) $($c.Extent.Text)" } }
    foreach ($t in $ast.FindAll({ param($n) ($n -is [System.Management.Automation.Language.TypeExpressionAst] -or $n -is [System.Management.Automation.Language.TypeConstraintAst]) -and ([string]$n.TypeName.FullName) -match '(?i)Clipboard|DataObject|DataFormats|RandomNumberGenerator' }, $true)) { $cw += "L$($t.Extent.StartLineNumber) [$($t.TypeName.FullName)]" }
    foreach ($m in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.MemberExpressionAst] -and (SEq $n.Member.Extent.Text 'SetDataObject') }, $true)) { $cw += "L$($m.Extent.StartLineNumber) SetDataObject" }
    Check "클립보드 = Set-Clipboard -Value `$null(비움)만 · 값 올림 · 읽기 · RNG 코드 경로 0($Block 는 값을 올리지 않는다 — RV 하나만 · D7-1 (r5c — UJ-1))" ($cw.Count -eq 0) ($cw -join '; ') }
  if (SEq $Block 'X2') {
    $sa = @(); $sn = 0
    foreach ($c in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and $n.InvocationOperator -eq [System.Management.Automation.Language.TokenKind]::Ampersand -and $n.CommandElements.Count -ge 1 -and $n.CommandElements[0] -is [System.Management.Automation.Language.VariableExpressionAst] -and (SEq (Var-Name $n.CommandElements[0]) 'sha') }, $true)) {
      $sn++
      $arg = $null; if ($c.CommandElements.Count -eq 2) { $arg = $c.CommandElements[1] }
      if (-not ($arg -is [System.Management.Automation.Language.VariableExpressionAst] -and ($X2ShaVars -ccontains (Var-Name $arg)))) { $sa += "L$($c.Extent.StartLineNumber) $($c.Extent.Text)" } }
    Check "X2 의 SHA-256(& `$sha)은 secret_key 값 변수에만($(@($X2ShaVars | ForEach-Object { '$' + $_ }) -join ' · ') — bootstrap 값의 해시 계산 0 · D7-8 X2)" ($sa.Count -eq 0 -and $sn -ge 1) "$($sa -join '; ') · 호출 $sn 곳" }
  if (@('S0', 'S1', 'P', 'V', 'X', 'X2') -ccontains $Block) {
    Check 'curl 환경 가드 이름(_PROXY 끝 · SSLKEYLOGFILE · CURL_CA_BUNDLE · SSL_CERT_FILE · SSL_CERT_DIR)' ($text.Contains("'SSLKEYLOGFILE'") -and $text.Contains("'CURL_CA_BUNDLE'") -and $text.Contains("'SSL_CERT_FILE'") -and $text.Contains("'SSL_CERT_DIR'") -and $text.Contains("EndsWith('_PROXY', [StringComparison]::OrdinalIgnoreCase)")) }
  if (SEq $Block 'P') {
    # (r5 — U-6 (가) · C-30) P = probe 만 — judge 모드 · 그 자격(Vault bootstrap_token) · port-forward · 클립보드 점검 · 비밀 입력 코드 0(AST 문자열 상수 · 변수 · 명령으로 본다 — 주석 제외)
    $pjBad = @()
    foreach ($sc0 in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.StringConstantExpressionAst] }, $true)) { if (@('judge', 'JT_AK_PF_PORT', 'JT_P1_SINCE') -ccontains [string]$sc0.Value) { $pjBad += "L$($sc0.Extent.StartLineNumber) '$($sc0.Value)'" } }
    foreach ($v0 in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.VariableExpressionAst] }, $true)) { $vn0 = [string]$v0.VariablePath.UserPath; if (@('env:JT_AK_PF_PORT', 'env:JT_P1_SINCE', 'clipCheck', 'readSecret', 'bt', 'apiGet', 'det', 'akVer') -contains $vn0) { $pjBad += "L$($v0.Extent.StartLineNumber) `$$vn0" } }
    foreach ($c0 in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true)) { if (@('vault', 'Set-Clipboard', 'Get-ItemPropertyValue', 'ConvertFrom-SecureString') -contains [string]$c0.GetCommandName()) { $pjBad += "L$($c0.Extent.StartLineNumber) $($c0.GetCommandName())" } }
    Check 'P = probe 만(U-6 (가)) — judge · JT_AK_PF_PORT · JT_P1_SINCE · $clipCheck · $readSecret · $bt · $apiGet · $det · $akVer · vault · Set-Clipboard · 레지스트리 클립보드 읽기 · SecureString 0' ($pjBad.Count -eq 0) (($pjBad | Select-Object -First 6) -join '; ') }
  if (@('P', 'V') -ccontains $Block) {
    # 공용 함수 — P · V 둘 다 같은 바이트(한쪽만 바뀌어도 두 블록 모두 빨강)
    $other = 'V'; if (SEq $Block 'V') { $other = 'P' }
    $op = Join-Path $BlockDir $BLOCKS[$other]
    $diffPV = @()
    if ([IO.File]::Exists($op)) {
      $t5 = $null; $e5 = $null; $a5x = [System.Management.Automation.Language.Parser]::ParseInput([IO.File]::ReadAllText($op, $Utf8), [ref]$t5, [ref]$e5)
      foreach ($hn in $PVShared) { $x1 = Get-SbText $ast $hn; $x0 = Get-SbText $a5x $hn; if ($null -eq $x1 -or $null -eq $x0 -or -not (SEq $x1 $x0)) { $diffPV += $hn } } }
    else { $diffPV += "$other 파일 없음" }
    Check "P · V 공용 함수가 같은 바이트($(@($PVShared | ForEach-Object { '$' + $_ }) -join ' · ') — BJ-5 ⑧)" ($diffPV.Count -eq 0) ($diffPV -join ', ')
    # 사설 대역 판정은 바이트 · 정수 비교만 — 블록 파일에 사설 대역 점 꼴 · IPv6 콜론 꼴 리터럴 0(허용 IPv4 리터럴 = 127.0.0.1 · RFC 5737 198.51.100.23 · 203.0.113.77)
    $v4 = @([regex]::Matches($text, '(?<![0-9.])[0-9]{1,3}(\.[0-9]{1,3}){3}(?![0-9.])') | ForEach-Object { $_.Value } | Where-Object { -not (@('127.0.0.1', '198.51.100.23', '203.0.113.77') -ccontains $_) })
    $cc = ':' + ':'
    $v6 = @([regex]::Matches($text, "(?i)(?<![0-9a-z:])(fc|fd|fe8|fe9|fea|feb)[0-9a-f]{0,2}$cc|(?<![0-9a-z:])${cc}1(?![0-9a-z:])|${cc}ffff:") | ForEach-Object { $_.Value })
    Check 'IP 리터럴 = 127.0.0.1 · RFC 5737 뿐 · IPv6 사설 꼴 리터럴 0(BJ-5 ⑧)' ($v4.Count -eq 0 -and $v6.Count -eq 0) ((@($v4) + @($v6)) -join ', ') }
  if (SEq $Block 'V') {
    # port-forward = Start-Process 정확히 1곳(-FilePath 'kubectl') · finally 에서 Kill · 동기 kubectl port-forward 0
    $sp = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and [string]::Equals([string]$n.GetCommandName(), 'Start-Process', [StringComparison]::OrdinalIgnoreCase) }, $true))
    $spOk = ($sp.Count -eq 1) -and $sp[0].Extent.Text.Contains("-FilePath 'kubectl'") -and $sp[0].Extent.Text.Contains('-NoNewWindow') -and $sp[0].Extent.Text.Contains('-PassThru')
    $kpf = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and [string]::Equals([string]$n.GetCommandName(), 'kubectl', [StringComparison]::Ordinal) -and $n.Extent.Text.Contains('port-forward') }, $true)).Count
    $finTxt = ''
    if ($null -ne $inner) { $tr = @($inner.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.TryStatementAst] }); if ($tr.Count -eq 1 -and $null -ne $tr[0].Finally) { $finTxt = $tr[0].Finally.Extent.Text } }
    Check 'port-forward = Start-Process -FilePath ''kubectl'' 1곳(-NoNewWindow · -PassThru) · 동기 kubectl port-forward 0 · finally 가 $pf.Kill() 로 멈춘다(BJ-5 ①)' ($spOk -and $kpf -eq 0 -and $finTxt.Contains('$pf.Kill()')) "Start-Process $($sp.Count) 곳 · kubectl port-forward $kpf · finally Kill $($finTxt.Contains('$pf.Kill()'))" }
  # (B2-3) pwsh 7.5 관문: $PSVersionTable 은 Constant · AllScope 라 사례가 7.5 미만을 만들 수 없다(빌드 3 탐침 — 자식 범위에서 가리기 거부) → 문장 꼴을 AST 로 고정한다
  #   정확히 한 if(else 0) · 조건 글자 = Major 7 미만 또는 7.5 미만 · 본문 = Write-Host · $end = '…STOP pwsh-version' · return(블록 아홉 같은 꼴 — 변이 dX-pwsh 가 빨강)
  $pvIf = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.IfStatementAst] -and $n.Clauses.Count -ge 1 -and $n.Clauses[0].Item1.Extent.Text.Contains('$PSVersionTable.PSVersion') }, $true))
  $pvOk = $pvIf.Count -eq 1 -and $pvIf[0].Clauses.Count -eq 1 -and $null -eq $pvIf[0].ElseClause -and (SEq $pvIf[0].Clauses[0].Item1.Extent.Text '$PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)')
  if ($pvOk) {
    $pvb = @($pvIf[0].Clauses[0].Item2.Statements)
    $pvOk = $pvb.Count -eq 3 -and ($pvb[0].Extent.Text.StartsWith('Write-Host ', [StringComparison]::Ordinal)) -and $pvb[1] -is [System.Management.Automation.Language.AssignmentStatementAst] -and $pvb[1].Left -is [System.Management.Automation.Language.VariableExpressionAst] -and (SEq (Var-Name $pvb[1].Left) 'end') -and $pvb[1].Right.Extent.Text.Contains('STOP pwsh-version') -and $pvb[2] -is [System.Management.Automation.Language.ReturnStatementAst] }
  Check 'pwsh 7.5 관문 문장 정확(Major 7 미만 또는 7.5 미만 → STOP pwsh-version · return — 런타임 재현 불가라 꼴로 지킨다 · B2-3)' $pvOk "찾은 if $($pvIf.Count)곳"
  if ($record) { Finish-Case $Id 'ST' "정적 — $file(관문 5 + 구조 · 세션 고정 · finally · Read-Host · vault 꼴 · 모듈 로깅 가드 · 비밀 상수 0 · 공통 함수 바이트 대조)" '' $Block }
  $g = @($global:CaseChecks | Where-Object { $_.gate })
  $gb = @($g | Where-Object { -not $_.ok } | ForEach-Object { $_.name + $(if ($_.detail) { ' [' + $_.detail + ']' } else { '' }) })
  $global:BGate[$Block] = ($gb -join ' · ') }

# (r5b — QJ-7′ · R-28) 정적 사례: 블록 소스(주석 포함) 어디에도 시스템 정보 경로 문자열 0 — 그 GET 은 요청 헤더(Authorization: Bearer 포함)를 그대로 되돌린다
#   (ak11 admin/api/system.py:77–90 · r5 의 바늘 사례 대신) · $BLOCKS 의 모든 블록(새 블록이 더해지면 함께 본다) · 검출기 자기 확인(실행 중 조립한 양성 · 음성 표본) 포함
function Run-AdminSys {
  $Id = 'ST-adminsys'
  if (-not (Selected $Id)) { return }
  if ($List) { [void]$Listed.Add("$Id  [ST]  정적 — 블록 소스에 시스템 정보 경로 문자열 0(R-28 · QJ-7′)"); return }
  $global:CaseChecks = [System.Collections.ArrayList]::new()
  $needle = 'admin' + '/' + 'system'
  $hit = { param([string]$t) $t.IndexOf($needle, [StringComparison]::OrdinalIgnoreCase) -ge 0 }
  Check '검출기 자기 확인: 양성 표본(API 경로 · 대문자 주석 · 문자열 상수) 셋 모두 잡는다' ((& $hit ('/api/v3/' + $needle + '/')) -and (& $hit ('# ' + $needle.ToUpperInvariant())) -and (& $hit ("`$p = '/api/v3/" + $needle + "/'")))
  Check '검출기 자기 확인: 음성 표본(/api/v3/admin/settings/ · /api/v3/admin/version/)은 잡지 않는다' ((-not (& $hit '/api/v3/admin/settings/')) -and (-not (& $hit '/api/v3/admin/version/')))
  foreach ($b in @($BLOCKS.Keys)) {
    $p = Join-Path $BlockDir ([string]$BLOCKS[$b])
    $ex = [IO.File]::Exists($p)
    $ln = @()
    if ($ex) { $i = 0; foreach ($l in ([IO.File]::ReadAllText($p, $Utf8)).Split("`n")) { $i++; if (& $hit $l) { $ln += "L$i" } } }
    Check "$($BLOCKS[$b]) — 시스템 정보 경로 문자열 0(주석 포함)" ($ex -and $ln.Count -eq 0) $(if (-not $ex) { '파일 없음' } else { $ln -join ',' }) }
  Finish-Case $Id 'ST' '정적 — 블록 소스에 시스템 정보 경로 문자열 0(R-28 · QJ-7′ — r5 의 바늘 사례 대신)' '' '' }

# (B2-2 · r5c — UJ-1) 정적 사례: 블록 X 에 교체 모드가 남지 않았다(D7-8 「X rotate(없앰)」 행) — 소스(주석 포함)에 비밀번호 설정 API 경로 · 교체 시각 · 교체 시각 인자 · 차례 STOP 글자 0 ·
#   AST 에 'rotate' 상수 0(모드 갈래 0) · 클립보드 값 쓰기 코드 경로 0(Set-Clipboard 는 -Value $null 만 · Get-Clipboard · Clipboard · DataObject 형 · SetDataObject 0) — 검출기 자기 확인 포함
function X1-RotateHits { param([string]$text)
  $hits = @()
  foreach ($w in @(('set' + '_password'), ('rotated' + '-at'), ('JT_X1_' + 'ROTATED_AT'), ('rotate' + '-first'))) { if ($text.IndexOf($w, [StringComparison]::OrdinalIgnoreCase) -ge 0) { $hits += "글자 $w" } }
  $t7 = $null; $e7 = $null
  $a7 = [System.Management.Automation.Language.Parser]::ParseInput($text, [ref]$t7, [ref]$e7)
  foreach ($s7 in $a7.FindAll({ param($n) $n -is [System.Management.Automation.Language.StringConstantExpressionAst] -and [string]::Equals([string]$n.Value, 'rotate', [StringComparison]::OrdinalIgnoreCase) }, $true)) { $hits += "L$($s7.Extent.StartLineNumber) 상수 'rotate'" }
  foreach ($c7 in $a7.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and @('Set-Clipboard', 'Get-Clipboard') -contains [string]$n.GetCommandName() }, $true)) { if (-not (SEq $c7.Extent.Text 'Set-Clipboard -Value $null')) { $hits += "L$($c7.Extent.StartLineNumber) $($c7.GetCommandName()) 값 쓰기 · 읽기" } }
  foreach ($y7 in $a7.FindAll({ param($n) ($n -is [System.Management.Automation.Language.TypeExpressionAst] -or $n -is [System.Management.Automation.Language.TypeConstraintAst]) -and ([string]$n.TypeName.FullName) -match '(?i)Clipboard|DataObject' }, $true)) { $hits += "L$($y7.Extent.StartLineNumber) [$($y7.TypeName.FullName)]" }
  foreach ($m7 in $a7.FindAll({ param($n) $n -is [System.Management.Automation.Language.MemberExpressionAst] -and (SEq $n.Member.Extent.Text 'SetDataObject') }, $true)) { $hits += "L$($m7.Extent.StartLineNumber) SetDataObject" }
  , $hits }
function Run-X1NoRotate {
  $Id = 'ST-x1-norotate'
  if (-not (Selected $Id)) { return }
  if ($List) { [void]$Listed.Add("$Id  [ST]  정적 — 블록 X 에 교체 모드 · 비밀번호 설정 경로 · 교체 시각 · 클립보드 값 쓰기 0(UJ-1)"); return }
  $global:CaseChecks = [System.Collections.ArrayList]::new()
  $pos = @(("# /api/v3/core/users/1/" + 'set' + '_password/'), ("`$x = 'INFO " + 'rotated' + "-at='"), "if (`$m -eq 'rotate') { }", 'Set-Clipboard -Value $pw', "`$d = [Windows.Forms.DataObject]::new()")
  $neg = "& { if (`$m -eq 'revoke') { Set-Clipboard -Value `$null } }"
  $posOk = @($pos | Where-Object { (X1-RotateHits $_).Count -gt 0 }).Count
  Check "검출기 자기 확인: 양성 표본 $($pos.Count)개(설정 경로 주석 · 교체 시각 글자 · 'rotate' 상수 · 값 쓰기 · DataObject 형)를 모두 잡는다" ($posOk -eq $pos.Count) "잡음 $posOk"
  Check '검출기 자기 확인: 음성 표본(revoke 상수 · Set-Clipboard -Value $null)은 잡지 않는다' ((X1-RotateHits $neg).Count -eq 0)
  $p = Join-Path $BlockDir ([string]$BLOCKS['X'])
  $ex = [IO.File]::Exists($p)
  $h = @(); if ($ex) { $h = X1-RotateHits ([IO.File]::ReadAllText($p, $Utf8)) }
  Check "$($BLOCKS['X']) — 교체 모드 · 비밀번호 설정 경로 · 교체 시각 · 클립보드 값 쓰기 0(주석 포함 글자 · AST)" ($ex -and $h.Count -eq 0) $(if (-not $ex) { '파일 없음' } else { (@($h) | Select-Object -First 6) -join '; ' })
  Finish-Case $Id 'ST' '정적 — 블록 X 에 교체 모드 · 비밀번호 설정 경로 · 교체 시각 · 클립보드 값 쓰기 0(D7-8 X rotate(없앰) 행 · UJ-1)' '' 'X' }

# ---------------------------------------------------------------- 정지 신호 사례(자식 프로세스) — 부모 쪽 판정 · 자식 쪽 실행
function Run-Child { param([string]$which)
  if (-not (SEq $which 'rv-stop')) { throw "알 수 없는 자식 사례: $which" }
  if ([string]::IsNullOrEmpty($ChildOut)) { throw '자식 사례에는 -ChildOut 이 필요하다' }
  Assert-Guard
  Reset-Mocks
  [IO.File]::WriteAllText($ChildOut, "child:start`n", $Utf8)
  [T080HarnessLog]::File = $ChildOut
  $global:Allow['field'] = @('bootstrap_password'); $global:Allow['getclip'] = $true; $global:Allow['forms'] = $true
  Seed-AkPresent
  [T080HarnessConsole]::StopAtPoll = 3
  $global:Inputs.Enqueue('reveal'); $global:Inputs.Enqueue($global:FAKE_ROOT)
  $n = 0
  & (Join-Path $BlockDir $BLOCKS['RV']) *>&1 | ForEach-Object { $n++ }
  [T080HarnessLog]::Add("child:end-normal outputs=$n") }
function Run-ChildCase { param([string]$Id, [string]$Desc)
  if (-not (Selected $Id)) { return }
  if ($List) { [void]$Listed.Add("$Id  [RV]  $Desc"); return }
  $global:CaseChecks = [System.Collections.ArrayList]::new()
  if ($global:BGate.ContainsKey('RV') -and $global:BGate['RV']) { Check '정적 관문 통과(블록 RV)' $false ([string]$global:BGate['RV']); Finish-Case $Id 'RV' $Desc '' 'RV'; return }
  $out = Join-Path $ChildDir "rv-stop-$RunId.log"
  $pwsh = (Get-Process -Id $PID).Path
  $null = & $pwsh -NoProfile -File $SelfPath -Child 'rv-stop' -ChildOut $out -Dir $BlockDir -Work $WorkRoot 2>&1
  $ev = @(); if ([IO.File]::Exists($out)) { $ev = @([IO.File]::ReadAllLines($out, $Utf8)) }
  $iw = -1; $is = -1; $ic = -1
  for ($i = 0; $i -lt $ev.Count; $i++) {
    if ($iw -lt 0 -and ([string]$ev[$i]).StartsWith('clip:dataobject:', [StringComparison]::Ordinal)) { $iw = $i }
    if ($is -lt 0 -and (SEq $ev[$i] 'signal:stop')) { $is = $i }
    if ($is -ge 0 -and $ic -lt 0 -and $i -gt $is -and (SEq $ev[$i] 'clip:set:null')) { $ic = $i } }
  Check '자식 실행 기록 있음(child:start)' ($ev.Count -gt 0 -and (SEq $ev[0] 'child:start'))
  Check '값이 클립보드에 올라간 뒤(DataObject) 정지 신호가 왔다' ($iw -ge 0 -and $is -gt $iw) "dataobject $iw · stop $is"
  Check '정지 신호 뒤 finally 가 클립보드를 비웠다(빈 값 Set-Clipboard — 출력이 아니라 모의 사건으로 판정 · §5-4 #8)' ($ic -gt $is) "stop $is · clear $ic"
  Check '정지 신호로 블록이 끝났다(정상 종료 표식 없음)' (@($ev | Where-Object { ([string]$_).StartsWith('child:end-normal', [StringComparison]::Ordinal) }).Count -eq 0)
  Check '자식: 위반 0' (@($ev | Where-Object { ([string]$_).StartsWith('violation:', [StringComparison]::Ordinal) }).Count -eq 0) (@($ev | Where-Object { ([string]$_).StartsWith('violation:', [StringComparison]::Ordinal) } | Select-Object -First 1) -join '')
  Finish-Case $Id 'RV' $Desc ($ev -join "`n") 'RV' }
if ($Child) {
  try { Run-Child $Child }
  finally { $env:PATH = $OrigPath }
  exit 0 }

# ================================================================ 사례(설계 D7-8 — 행마다 · 과도 상태 포함)
try {
foreach ($b in @($BLOCKS.Keys)) { Run-Static $b }
Run-AdminSys
Run-X1NoRotate
$TOK = $global:FAKE_ROOT
$A_R = @{ getjson = $true; list = $true }
$A_W = @{ getjson = $true; put = $true }
$A_RV = @{ field = @('bootstrap_password'); getclip = $true; forms = $true }
$A_S0 = @{ field = @('bootstrap_token') }
$A_S1 = @{ field = @('bootstrap_token'); patch = $true }
$A_PP = @{ marker = $true; post = $true; cookie = $true; xff = $true }
$A_V = @{ kubectl = $true }
$A_VG1 = @{ kubectl = $true; pf = $true }
$A_VIP = @{ kubectl = $true; marker = $true }
# 블록 V 사례의 KUBECONFIG = 하네스가 -Work\kube 에 만든 자격 없는 가짜 단일 파일(게이트 2 통과 꼴) — 사례 뒤 Run-Case 가 없는 경로로 되돌린다
$E_V = @{ KUBECONFIG = $FakeKcFile }
$E_PRE = @{ JT_AK_PF_PORT = $PF_PORT; JT_S0_PHASE = 'pre' }
$E_POST = @{ JT_AK_PF_PORT = $PF_PORT; JT_S0_PHASE = 'post' }
$E_S1 = @{ JT_AK_PF_PORT = $PF_PORT }
$E_PP = @{ JT_P1_MODE = 'probe' }
# (B2-2) 블록 X(LX6 revoke — DELETE · 응답 헤더 Date · -field=bootstrap_token) · X2(LX9 — 전체 JSON · put · destroy · rollback · 옛 판 읽기)
$A_X = @{ field = @('bootstrap_token'); delete = $true; date = $true }
$A_X2 = @{ getjson = $true; put = $true; destroy = $true; rollback = $true; getver = $true }
$E_X = @{ JT_AK_PF_PORT = $PF_PORT; JT_X1_MODE = 'revoke' }
$E_X2 = @{ JT_AK_PF_PORT = $PF_PORT }
function EnvWith { param([hashtable]$base, [hashtable]$add) $h = @{}; foreach ($k in @($base.Keys)) { $h[$k] = $base[$k] }; foreach ($k in @($add.Keys)) { $h[$k] = $add[$k] }; $h }
function Kv-Has { param([string]$path) $global:Kv.ContainsKey($path) }
function Calls { param([string]$prefix) @($global:VaultCalls | Where-Object { ([string]$_).StartsWith($prefix, [StringComparison]::Ordinal) }).Count }
$ML_POL = 'HKLM:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging'

# ---------------------------------------------------------------- ST: 클립보드 점검(R · W · RV · S0 · S1 각각 — root 토큰 정지점 앞 · D7-1 · P-46 · §5-4 #5 · #6 · (r5 — U-6 (가)) P judge 없음)
$Prof = [ordered]@{
  R  = @{ Block = 'R'; Allow = $A_R; Envs = @{}; Pre = @(); Stop = 'r1=STOP'; Empty = 'r1=STOP input-empty(root-token)'; Setup = { Seed-Owner; Seed-AkList } }
  W  = @{ Block = 'W'; Allow = $A_W; Envs = @{}; Pre = @(); Stop = 'w1=STOP'; Empty = 'w1=STOP input-empty(root-token)'; Setup = { } }
  RV = @{ Block = 'RV'; Allow = $A_RV; Envs = @{}; Pre = @('reveal'); Stop = 'rv=STOP'; Empty = 'rv=STOP input-empty(root-token)'; Setup = { Seed-AkPresent } }
  S0 = @{ Block = 'S0'; Allow = $A_S0; Envs = $E_PRE; Pre = @(); Stop = 's0 pre STOP'; Empty = 's0 pre STOP input-empty(root-token)'; Setup = { Seed-AkPresent } }
  S1 = @{ Block = 'S1'; Allow = $A_S1; Envs = $E_S1; Pre = @(); Stop = 's1=STOP'; Empty = 's1=STOP input-empty(root-token)'; Setup = { Seed-AkPresent } }
  # (B2-2) 블록 X · X2 — 같은 바이트의 $clipCheck(D7-1 (r5) 「클립보드 점검 = R · W · RV · S0 · S1 · X · X2」)
  X  = @{ Block = 'X'; Allow = $A_X; Envs = $E_X; Pre = @(); Stop = 'x1 revoke STOP'; Empty = 'x1 revoke STOP input-empty(root-token)'; Setup = { Seed-AkPresent } }
  X2 = @{ Block = 'X2'; Allow = $A_X2; Envs = $E_X2; Pre = @(); Stop = 'x2=STOP'; Empty = 'x2=STOP input-empty(root-token)'; Setup = { Seed-AkPresent } } }
# (r5 — U-6 (가)) P judge 를 지워 CB-PJ-* 15 사례가 빠졌다 — P probe 는 클립보드 점검 0(CB-PP-none)
$CbVariants = @(
  @{ k = 'absent'; d = '값 없음 → 진행(기록 = default-off · 동기화 후보 둘 다 값 없음 = unverified — 꺼짐 확정 아님 · D7-1 · BJ-2)'; s = { [void]$global:Reg[$REG_USR].Remove('EnableClipboardHistory') }; stop = ''; want = @('INFO clipboard-history=default-off', 'INFO clipboard-sync=unverified('); nw = @('clipboard-sync=default-off') }
  @{ k = 'nokey'; d = '사용자 키 없음 → 진행(기록 = default-off · 동기화 = unverified · §5-4 #6 ② · BJ-2)'; s = { [void]$global:Reg.Remove($REG_USR) }; stop = ''; want = @('INFO clipboard-history=default-off', 'INFO clipboard-sync=unverified('); nw = @('clipboard-sync=default-off') }
  @{ k = 'off'; d = '기록 0 · 동기화 후보 0 → 진행(꺼짐)'; s = { Reg-Set 'usr' 'EnableCloudClipboard' ([int]0); Reg-Set 'usr' 'CloudClipboardAutomaticUpload' ([int]0) }; stop = ''; want = @('INFO clipboard-history=off', 'INFO clipboard-sync=off') }
  @{ k = 'pol0-user1'; d = '정책 0 + 사용자 1 → 진행(정책이 이긴다)'; s = { Reg-Set 'pol' 'AllowClipboardHistory' ([int]0); Reg-Set 'pol' 'AllowCrossDeviceClipboard' ([int]0); Reg-Set 'usr' 'EnableClipboardHistory' ([int]1); Reg-Set 'usr' 'EnableCloudClipboard' ([int]1) }; stop = ''; want = @('INFO clipboard-history=policy-off', 'INFO clipboard-sync=policy-off') }
  @{ k = 'hist1'; d = '정책 없음 + 기록 사용자 1 → STOP'; s = { Reg-Set 'usr' 'EnableClipboardHistory' ([int]1) }; stop = 'clipboard-history-on'; want = @('설정 → 시스템 → 클립보드', 'Win+V', 'root 토큰 노출 가능') }
  @{ k = 'sync1a'; d = '정책 없음 + 동기화 사용자 1(EnableCloudClipboard — 추론 이름) → STOP'; s = { Reg-Set 'usr' 'EnableCloudClipboard' ([int]1) }; stop = 'clipboard-sync-on'; want = @('설정 → 시스템 → 클립보드', 'Win+V') }
  @{ k = 'sync1b'; d = '정책 없음 + 동기화 사용자 1(CloudClipboardAutomaticUpload — 추론 이름) → STOP'; s = { Reg-Set 'usr' 'CloudClipboardAutomaticUpload' ([int]1) }; stop = 'clipboard-sync-on'; want = @('Win+V') }
  @{ k = 'pol1-user1'; d = '기록 정책 1 + 사용자 1 → STOP'; s = { Reg-Set 'pol' 'AllowClipboardHistory' ([int]1); Reg-Set 'usr' 'EnableClipboardHistory' ([int]1) }; stop = 'clipboard-history-on'; want = @('Win+V') }
  @{ k = 'pol1-sync1'; d = '동기화 정책 1 + 사용자 1 → STOP'; s = { Reg-Set 'pol' 'AllowCrossDeviceClipboard' ([int]1); Reg-Set 'usr' 'EnableCloudClipboard' ([int]1) }; stop = 'clipboard-sync-on'; want = @('Win+V') }
  @{ k = 'readerr'; d = '사용자 값 읽기 예외(권한) → STOP(fail-closed)'; s = { $global:RegThrow['usr:*'] = $true }; stop = 'clipboard-unreadable'; want = @('창 D 체크리스트') }
  @{ k = 'polerr'; d = '정책 값 읽기 예외 → STOP'; s = { $global:RegThrow['pol:*'] = $true }; stop = 'clipboard-unreadable'; want = @() }
  @{ k = 'dword2'; d = '사용자 DWORD 2 → STOP(0 · 1 밖 — §5-4 #6 ①)'; s = { Reg-Set 'usr' 'EnableClipboardHistory' ([int]2) }; stop = 'clipboard-unreadable'; want = @() }
  @{ k = 'pol2'; d = '정책 DWORD 2 → STOP(0 · 1 밖)'; s = { Reg-Set 'pol' 'AllowClipboardHistory' ([int]2) }; stop = 'clipboard-unreadable'; want = @() }
  @{ k = 'nondword'; d = '사용자 값이 DWORD 아님(문자열) → STOP'; s = { Reg-Set 'usr' 'EnableClipboardHistory' 'x' }; stop = 'clipboard-unreadable'; want = @() }
  @{ k = 'qword'; d = '동기화 후보가 QWORD → STOP(DWORD 아님)'; s = { Reg-Set 'usr' 'EnableCloudClipboard' ([long]0) }; stop = 'clipboard-unreadable'; want = @() } )
foreach ($bk in @($Prof.Keys)) {
  $pf = $Prof[$bk]
  foreach ($v in $CbVariants) {
    $inputs = @($pf['Pre']) + @('')
    $nw = @(); if ($v.ContainsKey('nw')) { $nw = @($v['nw']) }
    if ($v['stop']) {
      Run-Case -Id "CB-$bk-$($v['k'])" -Desc "클립보드 점검 — $($v['d'])" -Block $pf['Block'] -Group 'ST' -Setup $pf['Setup'] -Setup2 $v['s'] -Inputs $inputs -Envs $pf['Envs'] -Allow $pf['Allow'] `
        -End "$($pf['Stop']) $($v['stop'])" -Want $v['want'] -NotWant $nw -Left 1 -NoVault -NoSecure -ClipFirst }
    else {
      Run-Case -Id "CB-$bk-$($v['k'])" -Desc "클립보드 점검 — $($v['d'])" -Block $pf['Block'] -Group 'ST' -Setup $pf['Setup'] -Setup2 $v['s'] -Inputs $inputs -Envs $pf['Envs'] -Allow $pf['Allow'] `
        -End $pf['Empty'] -Want $v['want'] -NotWant $nw -ClipFirst -Post { Check '클립보드 점검을 지나 root 토큰 정지점까지 갔다' ((Ev-First 'read:secure') -ge 0) } } } }
Run-Case -Id 'CB-PP-none' -Desc 'P probe 는 클립보드 점검 0(토큰을 받지 않는다)' -Block 'P' -Group 'ST' -Envs $E_PP -Inputs @('Probe') -Allow $A_PP -End 'p1 probe STOP aborted(probe)' -NoVault -NoSecure -NoClipCheck
Run-Case -Id 'CB-V-none' -Desc 'V 는 클립보드 점검 0' -Block 'V' -Group 'ST' -Envs (EnvWith $E_V @{ JT_V1_MODE = 'g1' }) -Allow $A_VG1 -End 'v1 g1 PASS 9/9' -NoVault -NoSecure -NoClipCheck -Judge

# ---------------------------------------------------------------- ST: 모듈 로깅 켜짐 → 값 읽기 전에 멈춤(블록마다) · curl 환경 가드 · curl 첫 해석
$MlProf = [ordered]@{
  R = @{ b = 'R'; e = @{}; i = @($TOK); a = $A_R; end = 'r1=STOP module-logging' }
  W = @{ b = 'W'; e = @{}; i = @($TOK, 'seed'); a = $A_W; end = 'w1=STOP module-logging' }
  RV = @{ b = 'RV'; e = @{}; i = @('reveal', $TOK); a = $A_RV; end = 'rv=STOP module-logging' }
  S0 = @{ b = 'S0'; e = $E_PRE; i = @($TOK); a = $A_S0; end = 's0 pre STOP module-logging' }
  S1 = @{ b = 'S1'; e = $E_S1; i = @($TOK, 'apply'); a = $A_S1; end = 's1=STOP module-logging' }
  PP = @{ b = 'P'; e = $E_PP; i = @('probe'); a = $A_PP; end = 'p1 probe STOP module-logging' }
  V = @{ b = 'V'; e = @{ JT_V1_MODE = 'g1' }; i = @(); a = $A_V; end = 'v1 g1 STOP module-logging' }
  X = @{ b = 'X'; e = $E_X; i = @($TOK, 'revoke'); a = $A_X; end = 'x1 revoke STOP module-logging' }
  X2 = @{ b = 'X2'; e = $E_X2; i = @($TOK, 'purge', 'destroy'); a = $A_X2; end = 'x2=STOP module-logging' } }
foreach ($bk in @($MlProf.Keys)) {
  $m = $MlProf[$bk]
  Run-Case -Id "ST-ml-$bk" -Desc '모듈 로깅 정책 켜짐 → 값 읽기 전에 멈춤(클립보드 · Vault · curl · kubectl · 입력 0)' -Block $m['b'] -Group 'ST' -Setup { Seed-AkPresent } -Setup2 { $global:Policy[$ML_POL] = @{ EnableModuleLogging = 1 } } `
    -Inputs $m['i'] -Envs $m['e'] -Allow $m['a'] -End $m['end'] -Left @($m['i']).Count -NoVault -NoSecure -NoClipCheck -Post { Check 'curl · kubectl 호출 0' ($global:CurlCalls.Count -eq 0 -and $global:KubeCalls.Count -eq 0) } }
Run-Case -Id 'ST-mleff-R' -Desc '모듈 로깅 실효 켜짐(Utility LogPipelineExecutionDetails) → 멈춤' -Block 'R' -Group 'ST' -Setup2 { $global:ModLog['Microsoft.PowerShell.Utility'] = $true } -Inputs @($TOK) -Allow $A_R -End 'r1=STOP module-logging' -Left 1 -NoVault -NoSecure -NoClipCheck
Run-Case -Id 'ST-mlcfg-S0' -Desc '사용자 powershell.config.json 에 ModuleLogging → 멈춤(값 무관 텍스트 판정)' -Block 'S0' -Group 'ST' -Setup2 { $global:CfgText['user'] = '{"PowerShellPolicies":{"ModuleLogging":{"EnableModuleLogging":false}}}' } -Inputs @($TOK) -Envs $E_PRE -Allow $A_S0 -End 's0 pre STOP module-logging' -Left 1 -NoVault -NoSecure -NoClipCheck
$CurlEnvNames = @('SSL_CERT_FILE', 'SSL_CERT_DIR', 'CURL_CA_BUNDLE', 'SSLKEYLOGFILE', 'HTTPS_PROXY', 'no_proxy')
# 가짜 값에는 변수 이름을 넣지 않는다(블록은 이름을 낸다 — 이름이 값의 조각이면 노출 바늘의 거짓 양성)
$cenvN = 0
foreach ($n in $CurlEnvNames) {
  $cenvN++
  $val = 'MOCK-curlenv-value-' + $cenvN + '-qzx'
  Run-Case -Id "ST-curlenv-S0-$n" -Desc "curl 환경 가드: $n 있으면 이름만 내고 멈춤(값 0)" -Block 'S0' -Group 'ST' -Setup { Seed-AkPresent } -Setup2 ([scriptblock]::Create("[void]`$global:ExtraSecrets.Add('$val')")) `
    -Inputs @($TOK) -Envs (EnvWith $E_PRE @{ $n = $val }) -Allow $A_S0 -End 's0 pre STOP curl-env' -Want @($n) -Left 1 -NoVault -NoSecure -NoClipCheck }
$allCurl = @{}; $cenvN = 0; foreach ($n in $CurlEnvNames) { $cenvN++; $allCurl[$n] = 'MOCK-curlenv-all-' + $cenvN + '-qzx' }
$allCurlSetup = { foreach ($i in 1..$CurlEnvNames.Count) { [void]$global:ExtraSecrets.Add('MOCK-curlenv-all-' + $i + '-qzx') } }
Run-Case -Id 'ST-curlenv-S1' -Desc 'curl 환경 가드(여섯 이름 모두) → S1 멈춤 · 이름 여섯 출력 · 값 0' -Block 'S1' -Group 'ST' -Setup { Seed-AkPresent } -Setup2 $allCurlSetup -Inputs @($TOK, 'apply') -Envs (EnvWith $E_S1 $allCurl) -Allow $A_S1 -End 's1=STOP curl-env' -Want $CurlEnvNames -Left 2 -NoVault -NoSecure -NoClipCheck
Run-Case -Id 'ST-curlenv-PP' -Desc 'curl 환경 가드 → P probe 멈춤' -Block 'P' -Group 'ST' -Setup2 $allCurlSetup -Inputs @('probe') -Envs (EnvWith $E_PP $allCurl) -Allow $A_PP -End 'p1 probe STOP curl-env' -Want $CurlEnvNames -Left 1 -NoVault -NoSecure -NoClipCheck
Run-Case -Id 'ST-curlenv-V' -Desc 'curl 환경 가드 → V g2 멈춤' -Block 'V' -Group 'ST' -Setup2 $allCurlSetup -Envs (EnvWith @{ JT_V1_MODE = 'g2' } $allCurl) -Allow $A_V -End 'v1 g2 STOP curl-env' -Want $CurlEnvNames -NoVault -NoSecure -NoClipCheck
Run-Case -Id 'ST-curlenv-X' -Desc 'curl 환경 가드(여섯 이름) → X 멈춤 · 이름 출력 · 값 0(B2-2)' -Block 'X' -Group 'ST' -Setup { Seed-AkPresent } -Setup2 $allCurlSetup -Inputs @($TOK, 'revoke') -Envs (EnvWith $E_X $allCurl) -Allow $A_X -End 'x1 revoke STOP curl-env' -Want $CurlEnvNames -Left 2 -NoVault -NoSecure -NoClipCheck
Run-Case -Id 'ST-curlenv-X2' -Desc 'curl 환경 가드(여섯 이름) → X2 멈춤 · 이름 출력 · 값 0(B2-2 — 토큰 거부 확인 GET 의 curl 블록)' -Block 'X2' -Group 'ST' -Setup { Seed-AkPresent } -Setup2 $allCurlSetup -Inputs @($TOK, 'purge', 'destroy') -Envs (EnvWith $E_X2 $allCurl) -Allow $A_X2 -End 'x2=STOP curl-env' -Want $CurlEnvNames -Left 3 -NoVault -NoSecure -NoClipCheck
Run-Case -Id 'ST-curlapp-S0' -Desc 'curl.exe 첫 해석이 Application 이 아니다(별칭 · 함수가 가린다) → 멈춤' -Block 'S0' -Group 'ST' -Setup { Seed-AkPresent } -Setup2 { $global:FakeSrc['curl.exe'] = @{ type = 'Function'; src = '' } } -Inputs @($TOK) -Envs $E_PRE -Allow $A_S0 -End 's0 pre STOP curl-not-application' -Left 1 -NoVault -NoSecure -NoClipCheck

# ---------------------------------------------------------------- ST(B2-3 · 빌드 4 #23): 블록마다 같은 꼴로 사본을 가진 전제 갈래 — Vault 전제(PV) · curl 전제(PC) · 예상 밖 예외(ERR) · 모듈 로깅 실효 · 설정 파일
#   변이 시험(빌드 3 에서 멈춘 「블록 전체 변이」를 블록 아홉으로 — B2-3)에서 사본마다 한 곳을 끈 변이가 살아남았다(그 블록의 사례가 그 갈래에 닿지 않았다) →
#   블록마다 같은 사례를 둔다(원본 초록 · 변이 빨강 — 빌드 3 하네스 초안 hx 의 PV · PC · ERR 꼴을 지금 블록 아홉에 맞췄다)
$PvVariants = @(
  @{ k = 'tokfile'; d = '~/.vault-token 있음 → STOP vault-token-file(Vault 호출 0)'; s = { $global:VaultTokenFile = $true }; end = 'STOP vault-token-file'; nv = $true }
  @{ k = 'env'; d = '창에 VAULT_TOKEN 이 이미 있다 → STOP vault-env(건드리지 않음 · Vault 호출 0)'; s = { }; env = @{ VAULT_TOKEN = $global:FAKE_WRONG }; end = 'STOP vault-env'; nv = $true }
  @{ k = 'cli'; d = 'vault CLI 없음 → STOP vault-cli-missing(Vault 호출 0)'; s = { $global:FakeSrc['vault'] = $null }; end = 'STOP vault-cli-missing'; nv = $true }
  @{ k = 'unreach'; d = 'Vault 닿지 않음(지속) → 5 s 뒤 1회 → WAIT vault-unreachable'; s = { $global:F['status'] = 'down' }; end = 'WAIT vault-unreachable' }
  @{ k = 'uninit'; d = 'Vault 미초기화 → STOP vault-uninitialized'; s = { $global:F['status'] = 'uninit' }; end = 'STOP vault-uninitialized' }
  @{ k = 'sealed'; d = 'Vault sealed → STOP vault-sealed'; s = { $global:F['status'] = 'sealed' }; end = 'STOP vault-sealed' }
  @{ k = 'status'; d = 'status 가 unsealed 인데 exit 1 → STOP vault-status'; s = { $global:F['status'] = 'rc1' }; end = 'STOP vault-status' }
  @{ k = 'form'; d = '토큰 꼴 아님(hvs. 아님) → STOP token-form(Vault 로 보내지 않음)'; s = { }; tok = 'not-a-token'; end = 'STOP token-form' }
  @{ k = 'lookup'; d = 'root 아닌 토큰(token lookup 403) → STOP token-lookup'; s = { }; tok = $global:FAKE_WRONG; end = 'STOP token-lookup' }
  @{ k = 'notroot'; d = '토큰 정책에 root 없음 → STOP token-not-root'; s = { $global:TokenPolicies = @('default') }; tok = $global:FAKE_ROOT; end = 'STOP token-not-root' } )
foreach ($bk in @($Prof.Keys)) {
  $pf = $Prof[$bk]
  $px = $pf['Stop'].Substring(0, $pf['Stop'].Length - 4)
  foreach ($v in $PvVariants) {
    $envs = $pf['Envs']; if ($v.ContainsKey('env')) { $envs = EnvWith $pf['Envs'] $v['env'] }
    if ($v.ContainsKey('tok')) {
      Run-Case -Id "PV-$bk-$($v['k'])" -Desc "Vault 전제 — $($v['d'])" -Block $pf['Block'] -Group 'ST' -Setup $pf['Setup'] -Setup2 $v['s'] -Inputs (@($pf['Pre']) + @($v['tok'])) -Envs $envs -Allow $pf['Allow'] -End "$px$($v['end'])" -ClipFirst `
        -Post { Check 'kv 읽기 · 쓰기 0(토큰 판정에서 멈춤)' ((Ev-First 'vault:kv-') -lt 0 -and (Ev-First 'vault:meta-get') -lt 0 -and (Ev-First 'vault:put') -lt 0 -and $global:CurlCalls.Count -eq 0) } }
    else {
      Run-Case -Id "PV-$bk-$($v['k'])" -Desc "Vault 전제 — $($v['d'])" -Block $pf['Block'] -Group 'ST' -Setup $pf['Setup'] -Setup2 $v['s'] -Inputs (@($pf['Pre']) + @($TOK)) -Envs $envs -Allow $pf['Allow'] -End "$px$($v['end'])" -Left 1 -NoSecure -NoVault:([bool]$v['nv']) -ClipFirst `
        -Post { Check 'curl 요청 0(Vault 전제에서 멈춤)' ($global:CurlCalls.Count -eq 0) } } } }
$PcProf = [ordered]@{
  S0 = @{ b = 'S0'; e = $E_PRE; i = @($TOK); a = $A_S0; px = 's0 pre '; low = 'curl 7.54.1 (Windows) libcurl/7.54.1 Schannel' }
  S1 = @{ b = 'S1'; e = $E_S1; i = @($TOK, 'apply'); a = $A_S1; px = 's1='; low = 'curl 7.54.1 (Windows) libcurl/7.54.1 Schannel' }
  PP = @{ b = 'P'; e = $E_PP; i = @('probe'); a = $A_PP; px = 'p1 probe '; low = 'curl 7.83.1 (Windows) libcurl/7.83.1 Schannel' }
  V = @{ b = 'V'; e = @{ JT_V1_MODE = 'g2' }; i = @(); a = $A_V; px = 'v1 g2 '; low = 'curl 7.83.1 (Windows) libcurl/7.83.1 Schannel' }
  X = @{ b = 'X'; e = $E_X; i = @($TOK, 'revoke'); a = $A_X; px = 'x1 revoke '; low = 'curl 7.83.1 (Windows) libcurl/7.83.1 Schannel' }
  X2 = @{ b = 'X2'; e = $E_X2; i = @($TOK, 'purge', 'destroy'); a = $A_X2; px = 'x2='; low = 'curl 7.54.1 (Windows) libcurl/7.54.1 Schannel' } }
$PcVariants = @(
  @{ k = 'missing'; d = 'curl.exe 없음 → STOP curl-missing'; s = { $global:FakeSrc['curl.exe'] = $null }; end = 'STOP curl-missing' }
  @{ k = 'notapp'; d = 'curl.exe 첫 해석이 Application 아님(함수 가림) → STOP curl-not-application'; s = { $global:FakeSrc['curl.exe'] = @{ type = 'Function'; src = '' } }; end = 'STOP curl-not-application' }
  @{ k = 'version'; d = 'curl 판이 블록 하한 바로 아래(S0 · S1 · X2 = 7.55 · P · V · X = 7.84) → STOP curl-version'; s = $null; end = 'STOP curl-version' } )
foreach ($bk in @($PcProf.Keys)) {
  $m = $PcProf[$bk]
  foreach ($v in $PcVariants) {
    $s2 = $v['s']; if ($null -eq $s2) { $s2 = [scriptblock]::Create("`$global:CurlVersion = '$($m['low'])'") }
    Run-Case -Id "PC-$bk-$($v['k'])" -Desc "curl 전제 — $($v['d'])" -Block $m['b'] -Group 'ST' -Setup { Seed-AkPresent } -Setup2 $s2 -Inputs $m['i'] -Envs $m['e'] -Allow $m['a'] -End "$($m['px'])$($v['end'])" -Left @($m['i']).Count -NoVault -NoSecure -NoClipCheck `
      -Post { Check 'curl 요청 0 · kubectl 0(실행 파일 판정에서 멈춤)' ($global:CurlCalls.Count -eq 0 -and $global:KubeCalls.Count -eq 0) } } }
$ErrProf = [ordered]@{
  R = @{ b = 'R'; e = @{}; i = @($TOK); a = $A_R; end = 'r1=STOP error(vault)'; f = 'throw' }
  W = @{ b = 'W'; e = @{}; i = @($TOK, 'seed'); a = $A_W; end = 'w1=STOP error(vault)'; f = 'throw' }
  RV = @{ b = 'RV'; e = @{}; i = @('reveal', $TOK); a = $A_RV; end = 'rv=STOP error(vault)'; f = 'throw' }
  S0 = @{ b = 'S0'; e = $E_PRE; i = @($TOK); a = $A_S0; end = 's0 pre STOP error(vault)'; f = 'throw' }
  S1 = @{ b = 'S1'; e = $E_S1; i = @($TOK, 'apply'); a = $A_S1; end = 's1=STOP error(vault)'; f = 'throw' }
  PP = @{ b = 'P'; e = $E_PP; i = @('probe'); a = $A_PP; end = 'p1 probe STOP error(curl)'; f = 'throwCurl' }
  V = @{ b = 'V'; e = @{ JT_V1_MODE = 'g2' }; i = @(); a = $A_V; end = 'v1 g2 STOP error(curl)'; f = 'throwCurl' }
  X = @{ b = 'X'; e = $E_X; i = @($TOK, 'revoke'); a = $A_X; end = 'x1 revoke STOP error(vault)'; f = 'throw' }
  X2 = @{ b = 'X2'; e = $E_X2; i = @($TOK, 'purge', 'destroy'); a = $A_X2; end = 'x2=STOP error(vault)'; f = 'throw' } }
foreach ($bk in @($ErrProf.Keys)) {
  $m = $ErrProf[$bk]
  $s2 = [scriptblock]::Create("`$global:F['$($m['f'])'] = `$true")
  $left = @($m['i']).Count; if (SEq $bk 'RV') { $left = 1 }
  Run-Case -Id "ERR-$bk" -Desc "예상 밖 예외($($m['f']) — 모의가 던진다) → finally 가 끝 줄 $($m['end']) 를 낸 뒤 예외가 블록 밖으로(catch 0)" -Block $m['b'] -Group 'ST' -Setup { Seed-Owner; Seed-AkPresent } -Setup2 $s2 -Inputs $m['i'] -Envs $m['e'] -Allow $m['a'] -End $m['end'] -Left $left -NoSecure -Throws `
    -Post { Check '쓰기 · HTTP 0(예외 뒤 이어 가지 않는다)' ($global:PutCalls.Count -eq 0 -and $global:CurlCalls.Count -eq 0) } }
# 모듈 로깅 실효(Utility LogPipelineExecutionDetails) · 사용자 powershell.config.json 의 ModuleLogging 낱말 — 블록 아홉 각각(R 의 mleff · S0 의 mlcfg 는 위에 이미 있다)
foreach ($bk in @($MlProf.Keys)) {
  $m = $MlProf[$bk]
  if (-not (SEq $bk 'R')) {
    Run-Case -Id "ST-mleff-$bk" -Desc '모듈 로깅 실효 켜짐(Utility LogPipelineExecutionDetails) → 값 읽기 전에 멈춤(B2-3)' -Block $m['b'] -Group 'ST' -Setup { Seed-AkPresent } -Setup2 { $global:ModLog['Microsoft.PowerShell.Utility'] = $true } `
      -Inputs $m['i'] -Envs $m['e'] -Allow $m['a'] -End $m['end'] -Left @($m['i']).Count -NoVault -NoSecure -NoClipCheck -Post { Check 'curl · kubectl 호출 0' ($global:CurlCalls.Count -eq 0 -and $global:KubeCalls.Count -eq 0) } }
  if (-not (SEq $bk 'S0')) {
    Run-Case -Id "ST-mlcfg-$bk" -Desc '사용자 powershell.config.json 에 ModuleLogging → 멈춤(값 무관 텍스트 판정 · B2-3)' -Block $m['b'] -Group 'ST' -Setup { Seed-AkPresent } -Setup2 { $global:CfgText['user'] = '{"PowerShellPolicies":{"ModuleLogging":{"EnableModuleLogging":false}}}' } `
      -Inputs $m['i'] -Envs $m['e'] -Allow $m['a'] -End $m['end'] -Left @($m['i']).Count -NoVault -NoSecure -NoClipCheck -Post { Check 'curl · kubectl 호출 0' ($global:CurlCalls.Count -eq 0 -and $global:KubeCalls.Count -eq 0) } } }

# ---------------------------------------------------------------- R(판정 · 쓰기 0)
function CaseR { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [string[]]$Inputs = @($TOK), [int]$Left = 0, [hashtable]$Envs = @{}, [switch]$NoVault, [switch]$NoSecure, [switch]$NoClipCheck)
  # (빌드 4) -NoClipCheck = 클립보드 점검 앞에서 끝나는 갈래(인자 FAIL — JT_R1_EXPECT) — 그때는 ClipFirst 대신 점검 0 을 본다
  Run-Case -Id $Id -Desc $Desc -Block 'R' -Setup $Setup -Inputs $Inputs -Envs $Envs -Allow $A_R -End $End -Want $Want -NotWant $NotWant -Post $Post -Left $Left -Judge -ClipFirst:(-not $NoClipCheck) -NoClipCheck:$NoClipCheck -NoVault:$NoVault -NoSecure:$NoSecure }
CaseR 'R-01' 'absent → r1=absent(자식 · owner 정보)' { Seed-Owner; Seed-AkList } 'r1=absent' @('e2e', 'sources/', 'password · url · username') -Post { Check 'kv get 은 owner 만(absent 경로는 데이터를 읽지 않는다)' ((Calls 'get kv/platform/authentik') -eq 0 -and (Calls "get $KV_OWNER") -eq 1) }
CaseR 'R-02' 'present(정확) → r1=present(keys=…, version=1) · 값 0' { Seed-Owner; Seed-AkPresent; Seed-AkList } $R_PRESENT
CaseR 'R-02b' 'present v3 → version=3' { Seed-Owner; Seed-AkPresent 3; Seed-AkList } 'r1=present(keys=bootstrap_password,bootstrap_token,secret_key, version=3)'
CaseR 'R-03' 'present 키 하나 모자람 → STOP present-unexpected' { Seed-Owner; Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = $AkPw; secret_key = $AkSk }) } 'r1=STOP present-unexpected'
CaseR 'R-03b' 'present 키 하나 더 → STOP present-unexpected' { Seed-Owner; Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok; secret_key = $AkSk; note = 'x' }) } 'r1=STOP present-unexpected'
CaseR 'R-04' 'dead(현재 판 삭제 예약) → STOP dead(version=1)' { Seed-Owner; Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok; secret_key = $AkSk }) 1 '2026-12-09T00:00:00Z' } 'r1=STOP dead(version=1)' -Post { Check 'dead 는 데이터를 읽지 않는다' ((Calls 'get kv/platform/authentik') -eq 0) }
CaseR 'R-04b' 'dead(현재 판 파기) → STOP dead(version=2)' { Seed-Owner; Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok; secret_key = $AkSk }) 2 '' $true } 'r1=STOP dead(version=2)'
CaseR 'R-05' 'owner 키 모자람(url 없음) → STOP owner-keys' { Seed-Kv $KV_OWNER ([ordered]@{ password = $OwnerPw; username = 'authentik_owner' }); Seed-AkList } 'r1=STOP owner-keys'
CaseR 'R-05b' 'owner 경로 없음 → STOP owner-keys' { Seed-AkList } 'r1=STOP owner-keys'
CaseR 'R-06' 'LIST 에만 자식 · READ absent → absent(LIST ≠ READ — R3v R3)' { Seed-Owner; Seed-AkList } 'r1=absent' @('e2e', 'sources/') -Post { Check 'LIST 1회' ((Calls "list $KV_AK_LIST") -eq 1) }
CaseR 'R-07' '일시 403(metadata) → STOP read-error(metadata) · 재시도 없음' { Seed-Owner; $global:F['metaErr'][$KV_AK] = $true } 'r1=STOP read-error(metadata)' -Post { Check 'metadata 조회 1회(재시도 0)' ((Calls "meta-get $KV_AK") -eq 1) }
CaseR 'R-07b' '일시 403(kv get) → STOP read-error(kv-get)' { Seed-Owner; Seed-AkPresent; $global:F['getErr'][$KV_AK] = $true } 'r1=STOP read-error(kv-get)'
CaseR 'R-08' '토큰 빈 입력 → 중단(STOP input-empty · kv 조회 0)' { Seed-Owner } 'r1=STOP input-empty(root-token)' -Inputs @('') -Post { Check 'kv 조회 0' ($global:VaultCalls.Count -eq 0) }
CaseR 'R-09' 'Vault 닿지 않음(지속) → WAIT 1회 뒤 WAIT vault-unreachable · 토큰 입력 0' { Seed-Owner; $global:F['status'] = 'down' } 'r1=WAIT vault-unreachable' -Left 1 -NoSecure -Post { Check 'status 2회(블록 안 재시도 1회)' ((Ev-Count 'vault:status') -eq 2) }
CaseR 'R-10' 'Vault 한 번 닿지 않음 → 다시 돌아 absent' { Seed-Owner; Seed-AkList; $global:F['statusSeq'].Enqueue('down') } 'r1=absent'
CaseR 'R-11' 'sealed → STOP vault-sealed' { Seed-Owner; $global:F['status'] = 'sealed' } 'r1=STOP vault-sealed' -Left 1 -NoSecure
CaseR 'R-12' 'root 아닌 토큰(lookup 403) → STOP token-lookup' { Seed-Owner } 'r1=STOP token-lookup' -Inputs @($global:FAKE_WRONG)
CaseR 'R-13' '창에 VAULT_TOKEN 이 이미 있다 → STOP vault-env(건드리지 않음)' { Seed-Owner } 'r1=STOP vault-env' -Envs @{ VAULT_TOKEN = $global:FAKE_WRONG } -Left 1 -NoVault -NoSecure
CaseR 'R-14' '~/.vault-token 있음 → STOP vault-token-file' { Seed-Owner; $global:VaultTokenFile = $true } 'r1=STOP vault-token-file' -Left 1 -NoVault -NoSecure
CaseR 'R-15' '토큰 꼴 아님(hvs. 아님) → STOP token-form(Vault 로 보내지 않음)' { Seed-Owner } 'r1=STOP token-form' -Inputs @('not-a-token') -Post { Check 'token lookup 0' ((Ev-First 'vault:token-lookup') -lt 0) }
CaseR 'R-16' 'status 응답에 제어열 → 화면 제어 문자 0 · absent' { Seed-Owner; Seed-AkList; $global:F['status'] = 'ctrl' } 'r1=absent'
CaseR 'R-17' 'LIST 403 → 정보만(판정 그대로 absent)' { Seed-Owner; $global:F['listErr'] = $true } 'r1=absent' @('INFO kv/platform/authentik/ 자식')
# (r5 — Q4′ · LX10) 모드 JT_R1_EXPECT=purged(비밀 아님 · 값은 purged 하나 · Ordinal · 인자 판정은 클립보드 점검 · 정지점 앞) — 기본 판정 바뀜 0(블록 W 가 같은 판정을 쓴다)
$E_RP = @{ JT_R1_EXPECT = 'purged' }
$rNoCall = { Check '인자 FAIL — 클립보드 점검 · Vault · 입력 0' ((Ev-First 'reg:clip:') -lt 0 -and (Ev-First 'vault:') -lt 0 -and $global:ReadLog.Count -eq 0) }
CaseR 'R-P01' 'purged + kv v2 = {secret_key} · v1 destroyed → r1=purged(keys=secret_key, version=2, destroyed=1-1)(LX10 — 값 · 해시 0)' { Seed-Owner; Seed-AkList; Seed-AkPurged } 'r1=purged(keys=secret_key, version=2, destroyed=1-1)' -Envs $E_RP -Post { Check 'kv get(키 이름) 1회 · metadata 2회(상태 · 옛 판)' ((Calls "get $KV_AK") -eq 1 -and (Calls "meta-get $KV_AK") -eq 2) }
CaseR 'R-P01b' 'purged + kv v3 = {secret_key} · v1 · v2 destroyed → version=3, destroyed=1-2' { Seed-Owner; Seed-AkList; Seed-AkPurged 3 } 'r1=purged(keys=secret_key, version=3, destroyed=1-2)' -Envs $E_RP
CaseR 'R-P02' 'purged + 키 셋 셋 그대로(정리 전) → STOP not-purged(keys=3)' { Seed-Owner; Seed-AkList; Seed-AkPresent } 'r1=STOP not-purged(keys=3)' -Envs $E_RP
CaseR 'R-P03' 'purged + 옛 판 v1 soft delete 만(deletion_time · destroyed false — undelete 로 되살릴 수 있다) → STOP purged-incomplete(version=1)' { Seed-Owner; Seed-AkList; Seed-AkPurged -SoftDel @(1) } 'r1=STOP purged-incomplete(version=1)' -Envs $E_RP
CaseR 'R-P03b' 'purged + v3 = {secret_key} · v1 destroyed · v2 살아 있음 → STOP purged-incomplete(version=2)' { Seed-Owner; Seed-AkList; Seed-AkPurged 3 -Alive @(2) } 'r1=STOP purged-incomplete(version=2)' -Envs $E_RP
CaseR 'R-P03c' 'purged + 옛 판 v1 항목이 metadata 에 없음 → STOP purged-incomplete(version=1)(destroyed 를 확인하지 못한 판 — fail-closed · 빌더 판단)' { Seed-Owner; Seed-AkList; Seed-AkPurged -Gone @(1) } 'r1=STOP purged-incomplete(version=1)' -Envs $E_RP
CaseR 'R-P04' 'purged 표식 값 오타(Purged) → FAIL arg(JT_R1_EXPECT) · 클립보드 · Vault · 입력 0' { Seed-Owner; Seed-AkPurged } 'r1=FAIL arg(JT_R1_EXPECT)' -Envs @{ JT_R1_EXPECT = 'Purged' } -Left 1 -NoVault -NoSecure -NoClipCheck -Post $rNoCall
CaseR 'R-P04b' 'purged 표식 값 = purged + U+FEFF → FAIL arg(JT_R1_EXPECT)(Ordinal)' { Seed-Owner; Seed-AkPurged } 'r1=FAIL arg(JT_R1_EXPECT)' -Envs @{ JT_R1_EXPECT = ('purged' + $FEFF) } -Left 1 -NoVault -NoSecure -NoClipCheck -Post $rNoCall
CaseR 'R-P05' '표식 없이 kv v2 = {secret_key}(정리 뒤 꼴) → 지금처럼 STOP present-unexpected(기본 판정 바뀜 0 — W 공유)' { Seed-Owner; Seed-AkList; Seed-AkPurged } 'r1=STOP present-unexpected'
CaseR 'R-P06' 'purged + 경로 없음(secret_key 까지 사라짐) → STOP absent-unexpected(정리 뒤 absent 는 W 로 가면 안 된다 — 빌더 판단)' { Seed-Owner; Seed-AkList } 'r1=STOP absent-unexpected' -Envs $E_RP
CaseR 'R-P07' 'purged + kv v1 = {secret_key}(옛 판 없음 — X2 가 만드는 꼴이 아니다) → STOP present-unexpected(빌더 판단)' { Seed-Owner; Seed-AkList; Seed-Kv $KV_AK ([ordered]@{ secret_key = $AkSk }) } 'r1=STOP present-unexpected' -Envs $E_RP
CaseR 'R-P08' 'purged + 현재 판 삭제 예약(dead) → STOP dead(version=2)(판정 3 그대로)' { Seed-Owner; Seed-AkList; Seed-AkPurged; $global:Kv[$KV_AK]['versions']['2']['deletion_time'] = '2026-12-10T04:55:00Z' } 'r1=STOP dead(version=2)' -Envs $E_RP
CaseR 'R-P09' 'purged + 키 셋 {secret_key, note} → STOP present-unexpected' { Seed-Owner; Seed-AkList; Seed-AkPurged; $global:Kv[$KV_AK]['versions']['2']['data']['note'] = 'x' } 'r1=STOP present-unexpected' -Envs $E_RP
CaseR 'R-M01' 'purged + kv get 403(키 이름 읽기 실패) → STOP read-error(kv-get)(B2-3 변이 — purged 갈래의 읽기 실패 줄)' { Seed-Owner; Seed-AkList; Seed-AkPurged; $global:F['getErr'][$KV_AK] = $true } 'r1=STOP read-error(kv-get)' -Envs $E_RP
CaseR 'R-M03' 'owner 경로 없음 → STOP owner-keys · 안내 = 상태(absent) · owner 경로 데이터 읽기 0(B2-3 변이 — live 가 아닌 경로의 키를 읽지 않는다)' { Seed-AkList } 'r1=STOP owner-keys' -Want @("STOP $KV_OWNER — absent") -Post { Check 'owner 경로 kv get 0(상태 판정에서 멈춤)' ((Calls "get $KV_OWNER") -eq 0) }
CaseR 'R-M02' 'purged + 옛 판 metadata 재조회 실패(두 번째 metadata get 403) → STOP read-error(metadata)(B2-3 변이 — purged 로 넘어가지 않는다)' { Seed-Owner; Seed-AkList; Seed-AkPurged; $global:F['metaErrAfter'] = 1 } 'r1=STOP read-error(metadata)' -Envs $E_RP -Post { Check 'metadata 2회(상태 · 옛 판)' ((Calls "meta-get $KV_AK") -eq 2) }
CaseR 'R-P10' 'purged + owner 경로 키 모자람 → STOP owner-keys(4 · 5 그대로)' { Seed-Kv $KV_OWNER ([ordered]@{ password = $OwnerPw; username = 'authentik_owner' }); Seed-AkList; Seed-AkPurged } 'r1=STOP owner-keys' -Envs $E_RP

# ---------------------------------------------------------------- W(쓰기 — 판정 → seed → RNG → put -cas=0 → 되읽기)
function CaseW { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [string[]]$Inputs = @($TOK, 'seed'), [int]$Left = 0, [hashtable]$Envs = @{})
  Run-Case -Id $Id -Desc $Desc -Block 'W' -Setup $Setup -Inputs $Inputs -Envs $Envs -Allow $A_W -End $End -Want $Want -NotWant $NotWant -Post $Post -Left $Left -ClipFirst }
$wGood = {
  $d = Kv-Data $KV_AK
  Check 'kv v1 · 키 정확히 셋' ((Kv-Has $KV_AK) -and [int]$global:Kv[$KV_AK]['current'] -eq 1 -and $null -ne $d -and @($d.Keys).Count -eq 3 -and $d.Contains('bootstrap_password') -and $d.Contains('bootstrap_token') -and $d.Contains('secret_key'))
  $g = @([T080HarnessRng]::Given)
  Check 'RNG 크기 = 60 · 48 · 36바이트(순서 — C-7)' ((@([T080HarnessRng]::Sizes) -join ',') -ceq '60,48,36') ((@([T080HarnessRng]::Sizes) -join ','))
  if ($null -ne $d -and $g.Count -ge 3) {
    Check 'secret_key = base64(RNG 60바이트) · 80자' ((SEq $d['secret_key'] ([Convert]::ToBase64String($g[0]))) -and ([string]$d['secret_key']) -cmatch $RE_SK)
    Check 'bootstrap_token = base64url(RNG 48바이트) · 64자' ((SEq $d['bootstrap_token'] (B64Url $g[1])) -and ([string]$d['bootstrap_token']) -cmatch $RE_TOK)
    Check 'bootstrap_password = base64url(RNG 36바이트) · 48자' ((SEq $d['bootstrap_password'] (B64Url $g[2])) -and ([string]$d['bootstrap_password']) -cmatch $RE_PW) }
  Check 'put 1회 · -cas=0 · stdin(-)' ($global:PutCalls.Count -eq 1 -and $global:PutCalls[0].cas -eq 0 -and $global:PutCalls[0].stdin) }
CaseW 'W-01' 'absent → 쓰기 → 되읽기 일치 → PASS(password=rng48)' { } $W_PASS -Post $wGood
CaseW 'W-02' 'present → 쓰기 0 · SKIP present · seed 정지점 없음' { Seed-AkPresent } 'w1=SKIP present' -Inputs @($TOK) -Post { Check 'put 0 · RNG 0' ($global:PutCalls.Count -eq 0 -and [T080HarnessRng]::Calls -eq 0) }
CaseW 'W-03' '정지점 오타(Seed) → 쓰기 0 · RNG 0' { } 'w1=STOP aborted(seed)' -Inputs @($TOK, 'Seed') -Post { Check 'put 0 · RNG 0(값은 정지점 뒤에 만든다)' ($global:PutCalls.Count -eq 0 -and [T080HarnessRng]::Calls -eq 0 -and -not (Kv-Has $KV_AK)) }
CaseW 'W-04' '정지점 = root 토큰 · seed 둘(비밀번호 입력 정지점 없음)' { } $W_PASS -Post { Check '입력 2회: 보안(root 토큰) → 가린 단어(seed)' ($global:ReadLog.Count -eq 2 -and $global:ReadLog[0].secure -and -not $global:ReadLog[1].secure -and $global:ReadLog[1].masked) }
CaseW 'W-05' 'RNG 크기(60 · 48 · 36바이트) — 정지점 뒤에만' { } $W_PASS -Post { Check 'RNG 3회 = 60 · 48 · 36 · 모두 seed 입력 뒤' ((@([T080HarnessRng]::Sizes) -join ',') -ceq '60,48,36' -and (Ev-First 'rng:') -gt (Ev-Index 'read:plain')) }
CaseW 'W-06' '꼴 정규식 셋(80 base64 · 64 · 48 base64url)' { } $W_PASS -Post $wGood
CaseW 'W-07' 'RNG 충돌 모의(같은 값 → 다시 만듦 → 또 같음 → STOP rng)' { [T080HarnessRng]::Mode = 'collide' } 'w1=STOP rng' -Post { Check 'put 0 · RNG 4회(60 · 48 · 36 · 48)' ($global:PutCalls.Count -eq 0 -and (@([T080HarnessRng]::Sizes) -join ',') -ceq '60,48,36,48') ((@([T080HarnessRng]::Sizes) -join ',')) }
CaseW 'W-07b' 'RNG 한 번 충돌 → 그 값만 다시 만들어 PASS' { [T080HarnessRng]::Mode = 'collide-once' } $W_PASS -Post { Check 'RNG 5회(60 · 48 · 36 · 48 · 36)' ((@([T080HarnessRng]::Sizes) -join ',') -ceq '60,48,36,48,36') ((@([T080HarnessRng]::Sizes) -join ',')) }
CaseW 'W-08' 'put 비 0 + metadata 없음 → 쓰지 않음(FAIL — 다시 돌려도 된다)' { $global:F['put'] = 'fail' } 'w1=FAIL put-rejected(not-written)' -Post { Check 'kv 없음' (-not (Kv-Has $KV_AK)) }
CaseW 'W-09' 'put 비 0 + v1 + 해시 일치 → 기록됨(응답 유실 — 이 실행의 값)' { $global:F['put'] = 'lost' } "$W_PASS (response-lost — readback)" -Post { Check 'put 1회(재시도 0)' ($global:PutCalls.Count -eq 1) }
CaseW 'W-10' 'put 비 0 + v1 + 해시 다름 → STOP race' { $global:F['put'] = 'raceSilent' } 'w1=STOP race'
CaseW 'W-11' 'CAS 오류(다른 기록자 v1) → STOP race' { $global:F['put'] = 'cas' } 'w1=STOP race'
CaseW 'W-12' '되읽기 키 넷 → FAIL readback(keys)' { $global:F['tamper'] = 'extraKey' } 'w1=FAIL readback(keys)'
CaseW 'W-12b' '되읽기 값 다름 → FAIL readback(hash)' { $global:F['tamper'] = 'value' } 'w1=FAIL readback(hash)'
CaseW 'W-13' '클립보드 비움 호출(보안 입력 직후 · finally)' { } $W_PASS -Post { Check '빈 값 비움 2회 이상(입력 직후 + finally)' ((Ev-Count 'clip:set:null') -ge 2) "$(Ev-Count 'clip:set:null')" }
CaseW 'W-14' 'finally 정리 순서(VAULT_TOKEN → VAULT_ADDR → 클립보드 → 끝 줄)' { } $W_PASS -Post {
  $it = Ev-Last 'env:remove:VAULT_TOKEN'; $ia = Ev-Last 'env:remove:VAULT_ADDR'; $ic = Ev-Last 'clip:set:null'; $iv = Ev-Last 'vault:'
  Check 'VAULT_TOKEN 제거 → VAULT_ADDR 제거 → 클립보드 비움 · 모두 마지막 vault 호출 뒤' ($iv -ge 0 -and $it -gt $iv -and $ia -gt $it -and $ic -gt $ia) "vault $iv · token $it · addr $ia · clip $ic" }
CaseW 'W-15' 'put 비 0 + 재판정 v2(다른 기록자) → STOP unconfirmed' { $global:F['put'] = 'weird' } 'w1=STOP unconfirmed'
CaseW 'W-16' 'dead → STOP dead(version=1) · 쓰기 0' { Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok; secret_key = $AkSk }) 1 '2026-12-09T00:00:00Z' } 'w1=STOP dead(version=1)' -Inputs @($TOK) -Post { Check 'put 0' ($global:PutCalls.Count -eq 0) }
CaseW 'W-17' 'present 키 모자람 → STOP present-unexpected · 쓰기 0' { Seed-Kv $KV_AK ([ordered]@{ secret_key = $AkSk }) } 'w1=STOP present-unexpected' -Inputs @($TOK) -Post { Check 'put 0' ($global:PutCalls.Count -eq 0) }
CaseW 'W-18' 'metadata 403 → STOP read-error(metadata) · 쓰기 0' { $global:F['metaErr'][$KV_AK] = $true } 'w1=STOP read-error(metadata)' -Inputs @($TOK) -Post { Check 'put 0' ($global:PutCalls.Count -eq 0) }
# (B2-3 변이 #23 — 빌드 3 초안 W-19 – W-24 를 이름만 W-M<nn> 으로: 판정 줄을 겨눈 사례가 없던 갈래)
CaseW 'W-M01' 'present 인데 kv get 403 → STOP read-error(kv-get) · 쓰기 0' { Seed-AkPresent; $global:F['getErr'][$KV_AK] = $true } 'w1=STOP read-error(kv-get)' -Inputs @($TOK) -Post { Check 'put 0' ($global:PutCalls.Count -eq 0) }
CaseW 'W-M02' 'RNG 충돌(bootstrap_password — 다시 만들어도 같음) → STOP rng · 쓰기 0' { [T080HarnessRng]::Mode = 'collide-pw' } 'w1=STOP rng' -Post { Check 'put 0 · RNG 4회(60 · 48 · 36 · 36)' ($global:PutCalls.Count -eq 0 -and (@([T080HarnessRng]::Sizes) -join ',') -ceq '60,48,36,36') ((@([T080HarnessRng]::Sizes) -join ',')) }
CaseW 'W-M03' 'RNG 가 모자란 바이트(secret_key 59바이트) → STOP rng-form · 쓰기 0' { [T080HarnessRng]::Mode = 'short-key' } 'w1=STOP rng-form' -Post { Check 'put 0' ($global:PutCalls.Count -eq 0) }
CaseW 'W-M04' 'put 뒤 되읽기 metadata.version 2 → FAIL readback(version)' { $global:F['tamper'] = 'rbver' } 'w1=FAIL readback(version)' -Post { Check 'put 1회' ($global:PutCalls.Count -eq 1) }
CaseW 'W-M05' 'put 뒤 되읽기 실패(exit 2) → STOP readback-unread(지우지 않는다 · 읽기 실패 안내 줄 — 해석 실패 줄과 같은 끝 줄이라 안내 줄로 가른다)' { $global:F['tamper'] = 'rbfail' } 'w1=STOP readback-unread' -Want @('STOP 되읽기 실패(exit=2)') -Post { Check 'put 1회(재시도 0) · kv 그대로 v1' ($global:PutCalls.Count -eq 1 -and [int]$global:Kv[$KV_AK]['current'] -eq 1) }
CaseW 'W-M06' 'put 뒤 되읽기 data.data 없음 → STOP readback-unread' { $global:F['tamper'] = 'rbnodata' } 'w1=STOP readback-unread' -Post { Check 'put 1회' ($global:PutCalls.Count -eq 1) }
CaseW 'W-19' '정리 뒤(LX9 — kv v2 = {secret_key}) → STOP present-unexpected · 쓰기 0 · RNG 0(블록 R 기본 판정 공유 — R purged 모드가 W 동작을 바꾸지 않는다 · 시드는 다시 하지 않는다)' { Seed-AkPurged } 'w1=STOP present-unexpected' -Inputs @($TOK) -Envs @{ JT_R1_EXPECT = 'purged' } -Post { Check 'put 0 · RNG 0' ($global:PutCalls.Count -eq 0 -and [T080HarnessRng]::Calls -eq 0) }

# ---------------------------------------------------------------- RV(꺼내기 — reveal → 클립보드 점검 → root 토큰 → -field 하나 → 클립보드(제외 형식 셋) → done | 120 s → 비움)
function CaseRV { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [string[]]$Inputs = @('reveal', $TOK), [string]$Keys = "done`r", [int]$Left = 0, [switch]$NoVault, [switch]$NoSecure, [switch]$NoClipCheck)
  $cf = -not $NoClipCheck
  Run-Case -Id $Id -Desc $Desc -Block 'RV' -Setup $Setup -Inputs $Inputs -Keys $Keys -Allow $A_RV -End $End -Want $Want -NotWant $NotWant -Post $Post -Left $Left -NoVault:$NoVault -NoSecure:$NoSecure -NoClipCheck:$NoClipCheck -ClipFirst:$cf }
$rvGood = {
  Check 'kv 호출 = -field=bootstrap_password 1회뿐(다른 키 · 전체 JSON 0)' ($global:VaultCalls.Count -eq 1 -and (SEq $global:VaultCalls[0] "get-field bootstrap_password $KV_AK")) ($global:VaultCalls -join ' / ')
  $ig = Ev-First 'vault:kv-get-field:'; $it = Ev-First 'env:remove:VAULT_TOKEN'
  Check 'VAULT_TOKEN 을 kv 읽은 바로 다음에 지움(KB-4)' ($ig -ge 0 -and $it -eq $ig + 1) "get $ig · remove $it"
  Check '클립보드 쓰기 1회(DataObject · copy=true) · 값 = kv bootstrap_password' ([T080HarnessClipboard]::Writes -eq 1 -and [T080HarnessClipboard]::LastCopy -and (SEq ([T080HarnessClipboard]::Placed) $AkPw))
  $sm = @([T080HarnessClipboard]::Summary)
  Check '제외 형식 셋이 함께 실렸다(Exclude… · CanIncludeInClipboardHistory = 0 · CanUploadToCloudClipboard = 0 — 4바이트 LE)' ((@($sm) -ccontains 'ExcludeClipboardContentFromMonitorProcessing=00-00-00-00') -and (@($sm) -ccontains 'CanIncludeInClipboardHistory=00-00-00-00') -and (@($sm) -ccontains 'CanUploadToCloudClipboard=00-00-00-00') -and (@($sm) -ccontains 'UnicodeText=<text>')) ($sm -join ' · ')
  $iw = Ev-First 'clip:dataobject:'; $ic = Ev-First 'clip:set:null' $iw; $ig2 = Ev-First 'clip:get' $ic
  Check '올린 뒤 비움 → Get-Clipboard 확인 = 빈 값' ($iw -ge 0 -and $ic -gt $iw -and $ig2 -gt $ic -and [string]::IsNullOrEmpty([T080HarnessClipboard]::Text)) "write $iw · clear $ic · get $ig2" }
CaseRV 'RV-01' '정지점 오타(Reveal) → Vault 호출 0 · 클립보드 점검 0' { Seed-AkPresent } 'rv=STOP aborted(reveal)' -Inputs @('Reveal', $TOK) -Left 1 -NoVault -NoSecure -NoClipCheck
CaseRV 'RV-02' '클립보드 기록 켜짐 → STOP(root 토큰 입력 · Vault 호출 0)' { Seed-AkPresent; Reg-Set 'usr' 'EnableClipboardHistory' ([int]1) } 'rv=STOP clipboard-history-on' -Left 1 -NoVault -NoSecure -Want @('Win+V')
CaseRV 'RV-03' '클라우드 동기화 켜짐 → STOP' { Seed-AkPresent; Reg-Set 'usr' 'EnableCloudClipboard' ([int]1) } 'rv=STOP clipboard-sync-on' -Left 1 -NoVault -NoSecure
CaseRV 'RV-04' '설정 읽기 예외 → STOP' { Seed-AkPresent; $global:RegThrow['usr:*'] = $true } 'rv=STOP clipboard-unreadable' -Left 1 -NoVault -NoSecure
CaseRV 'RV-05' '값 없음 → 진행(끝까지 DONE)' { Seed-AkPresent; [void]$global:Reg[$REG_USR].Remove('EnableClipboardHistory') } 'rv=DONE cleared=done' -Want @('INFO clipboard-history=default-off') -Post $rvGood
CaseRV 'RV-06' '정책 0 + 사용자 1 → 진행(끝까지 DONE)' { Seed-AkPresent; Reg-Set 'pol' 'AllowClipboardHistory' ([int]0); Reg-Set 'pol' 'AllowCrossDeviceClipboard' ([int]0); Reg-Set 'usr' 'EnableClipboardHistory' ([int]1) } 'rv=DONE cleared=done' -Post $rvGood
CaseRV 'RV-07' '정상: -field 한 번 · VAULT_TOKEN 즉시 지움 · 클립보드 쓰기 1회(제외 형식 셋) → done → 비움' { Seed-AkPresent } 'rv=DONE cleared=done' -Post $rvGood
CaseRV 'RV-08' '시한(모의 시계 120 s) → 비움' { Seed-AkPresent } 'rv=DONE cleared=timeout' -Keys '' -Post {
  & $rvGood
  $ms = 0; foreach ($x in $global:SleepLog) { $ms += [int]$x }
  Check '모의 시계가 120 s 이상 흘렀다 · 키 읽기 0' ($ms -ge 120000 -and [T080HarnessConsole]::Reads -eq 0) "잠 $ms ms · 키 $([T080HarnessConsole]::Reads)" }
Run-ChildCase 'RV-09' '정지 신호 모의(입력 대기 중 중단 · 자식 프로세스) → finally 비움(모의 사건으로 판정 — §5-4 #8)'
CaseRV 'RV-10' '값 꼴 어긋남(47자) → FAIL form · 클립보드 쓰기 0' { Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = $AkPw.Substring(0, 47); bootstrap_token = $AkTok; secret_key = $AkSk }) } 'rv=FAIL form' -Keys '' -Post { Check '클립보드 쓰기 0' ([T080HarnessClipboard]::Writes -eq 0) }
CaseRV 'RV-11' '값 꼴 어긋남(base64url 밖 글자 +) → FAIL form' { Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = ('+' + $AkPw.Substring(1)); bootstrap_token = $AkTok; secret_key = $AkSk }) } 'rv=FAIL form' -Keys '' -Post { Check '클립보드 쓰기 0' ([T080HarnessClipboard]::Writes -eq 0) }
CaseRV 'RV-12' '값이 argv · 출력 · 프롬프트 · Set-Clipboard 값에 0(바늘 — 공통 사후 조건)' { Seed-AkPresent } 'rv=DONE cleared=done' -Post { Check 'Set-Clipboard 로 값을 올린 적 0' (@($global:ClipSets | Where-Object { ([string]$_).Length -gt 0 }).Count -eq 0) }
CaseRV 'RV-13' '비움이 한 번 듣지 않음 → 한 번 더 비우고 WARN' { Seed-AkPresent; $global:F['clipStuck'] = 1 } 'rv=DONE cleared=done' -Want @('한 번 더 비웠다') -Post { Check '비운 뒤 Get-Clipboard = 빈 값 · 비움 3회 이상(첫 비움 무효 → 한 번 더 → finally)' ([string]::IsNullOrEmpty([T080HarnessClipboard]::Text) -and (Ev-Count 'clip:set:null-stuck') -eq 1) }
CaseRV 'RV-14' 'done 이 아닌 단어 → 안내 뒤 계속 기다림 → done' { Seed-AkPresent } 'rv=DONE cleared=done' -Keys "dome`rdone`r" -Want @('done 이 아니다')
CaseRV 'RV-15' '클립보드 쓰기 예외 → FAIL clipboard-write · finally 비움' { Seed-AkPresent; [T080HarnessClipboard]::Mode = 'throw' } 'rv=FAIL clipboard-write' -Keys '' -Post { Check '쓰기 시도 뒤 비움' ((Ev-First 'clip:set:null' (Ev-First 'clip:dataobject:')) -gt 0) }
CaseRV 'RV-16' 'kv 읽기 실패(경로 없음) → FAIL read(exit=2) · VAULT_TOKEN 즉시 지움' { } 'rv=FAIL read(exit=2)' -Keys '' -Post { Check '클립보드 쓰기 0 · VAULT_TOKEN 은 kv 읽은 바로 다음에 지움' ([T080HarnessClipboard]::Writes -eq 0 -and (Ev-First 'env:remove:VAULT_TOKEN') -eq (Ev-First 'vault:kv-get-field:') + 1) }
CaseRV 'RV-17' 'kv 에 bootstrap_password 없음 → FAIL read(exit=1)' { Seed-Kv $KV_AK ([ordered]@{ bootstrap_token = $AkTok; secret_key = $AkSk }) } 'rv=FAIL read(exit=1)' -Keys ''
CaseRV 'RV-18' '지우기 키(Backspace) 처리 — donx⌫e → done' { Seed-AkPresent } 'rv=DONE cleared=done' -Keys "donx`be`r"
# (r5c — U-7 · UJ-1) 쓰임 = L11(선택) · LX7(필수) — 둘 다 LX9 전 · LX9 뒤(kv 현재 판 = {secret_key} · 옛 판 destroyed)에는 키가 없어 FAIL read(exit=<rc>) · 클립보드 쓰기 0(코드 바뀜 0 — D7-3a · D7-8 정리 뒤 행)
# (B2-3 변이 #23 — 값이 여러 줄이면 첫 줄이 48자 꼴이어도 올리지 않는다: 줄 수 판정 줄을 겨눈 사례가 없던 갈래 · 빌드 3 초안 RV-20 을 첫 줄이 맞는 꼴로)
CaseRV 'RV-M01' '아파트먼트 MTA(pwsh -MTA) → FAIL apartment(MTA) · root 토큰 입력 · Vault 호출 0 · 클립보드 쓰기 0(빌드 3 초안 RV-19 — 가짜 [Threading.Thread])' { Seed-AkPresent; [T080HarnessThread]::Apartment = 'MTA' } 'rv=FAIL apartment(MTA)' -Keys '' -Left 1 -NoVault -NoSecure -Post { Check '클립보드 쓰기 0 · 아파트먼트 확인 1회' ([T080HarnessClipboard]::Writes -eq 0 -and (Ev-Count 'thread:apartment:MTA') -eq 1) }
CaseRV 'RV-M02' '값이 두 줄(첫 줄은 48자 꼴 · 둘째 줄 덧붙음) → FAIL form · 클립보드 쓰기 0(첫 줄만 올리지 않는다)' { Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = ($AkPw + "`n" + 'MOCK-extra-line'); bootstrap_token = $AkTok; secret_key = $AkSk }); [void]$global:ExtraSecrets.Add('MOCK-extra-line') } 'rv=FAIL form' -Keys '' -Want @('FAIL 값이 한 줄이 아니다') -Post { Check '클립보드 쓰기 0' ([T080HarnessClipboard]::Writes -eq 0) }
CaseRV 'RV-X01' '정리 뒤 — LX9 뒤(kv v2 = {secret_key} · v1 destroyed) → rv=FAIL read(exit=1) · 클립보드 쓰기 0 · VAULT_TOKEN 즉시 지움' { Seed-AkPurged } 'rv=FAIL read(exit=1)' -Keys '' -Post { Check '클립보드 쓰기 0 · -field=bootstrap_password 1회 · VAULT_TOKEN 은 kv 읽은 바로 다음에 지움' ([T080HarnessClipboard]::Writes -eq 0 -and (Calls "get-field bootstrap_password $KV_AK") -eq 1 -and (Ev-First 'env:remove:VAULT_TOKEN') -eq (Ev-First 'vault:kv-get-field:') + 1) }

# ---------------------------------------------------------------- S0(판정 · GET 만 · port-forward)
function CaseS0 { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [hashtable]$Envs = $E_PRE, [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [string[]]$Inputs = @($TOK), [int]$Left = 0, [switch]$NoVault, [switch]$NoSecure, [switch]$NoClipCheck)
  $cf = -not $NoClipCheck
  Run-Case -Id $Id -Desc $Desc -Block 'S0' -Setup { Seed-AkPresent } -Setup2 $Setup -Inputs $Inputs -Envs $Envs -Allow $A_S0 -End $End -Want $Want -NotWant $NotWant -Post $Post -Left $Left -Judge -NoVault:$NoVault -NoSecure:$NoSecure -NoClipCheck:$NoClipCheck -ClipFirst:$cf }
$PERM = 'You do not have permission'
CaseS0 'S0-01' 'pre 정상(d365) → PASS · 정보 줄(version_current = 2026.11.0 — Q2′)' { } 's0 pre PASS' -Want @('INFO version_current=2026.11.0', 'event_retention=days=365', 'tokens=2 bootstrap(intent=api, expiring=false) others=ak-outpost:1', 'service_connections=0', 'oobe=clear(akadmin email=match active=true internal=1 login=0)', 'newest=d365', 'events total=40') -Post {
  Check 'PATCH · POST 0 · 모든 요청 = 127.0.0.1(GET)' (@($global:CurlCalls | Where-Object { -not $_.local -or -not (SEq $_.method 'GET') }).Count -eq 0)
  Check '임시 파일은 finally 에서 지운다(모의 기록)' ($global:TmpFiles.Count -ge 1 -and $global:TmpRemoved.Count -eq $global:TmpFiles.Count) "만듦 $($global:TmpFiles.Count) · 지움 $($global:TmpRemoved.Count)" }
CaseS0 'S0-02' 'post 정상(d90 · 설정 넷 정확) → PASS' { Ak-Post } 's0 post PASS' -Envs $E_POST -Want @('newest=d90', 'event_retention=days=90', 'avatars=initials', 'impersonation=false', 'base_url=https://auth.joshuatech.dev')
CaseS0 'S0-03' 'health 503(지속) → WAIT 1회 뒤 WAIT health(503)' { $global:Ak['health'].Enqueue('503'); $global:Ak['health'].Enqueue('503') } 's0 pre WAIT health(503)' -Post { Check 'health 2회 · 버전 GET 0' (@($global:CurlCalls | Where-Object { SEq $_.path '/-/health/ready/' }).Count -eq 2 -and @($global:CurlCalls | Where-Object { $_.path.StartsWith('/api/', [StringComparison]::Ordinal) }).Count -eq 0) }
CaseS0 'S0-03b' 'health 503 한 번(과도) → 다시 돌아 PASS' { $global:Ak['health'].Enqueue('503') } 's0 pre PASS'
CaseS0 'S0-04' 'curl exit 7(지속) → WAIT port-forward-not-running' { $global:Ak['pfDown'] = -1 } 's0 pre WAIT port-forward-not-running'
CaseS0 'S0-04b' 'curl exit 7 한 번(과도) → PASS' { $global:Ak['pfDown'] = 1 } 's0 pre PASS'
CaseS0 'S0-05' 'version GET 401 → STOP token-unrecognized(G2 금지 문구)' { $global:Ak['deny']['/api/v3/admin/version/'] = '401' } 's0 pre STOP token-unrecognized' -Want @('G2 금지')
CaseS0 'S0-06' 'version GET 403(Token invalid/expired) → STOP token-unrecognized' { $global:Ak['deny']['/api/v3/admin/version/'] = 'tok' } 's0 pre STOP token-unrecognized'
CaseS0 'S0-07' 'version GET 403(권한 문구) → STOP(fail-closed) · 본문 출력 0' { $global:Ak['deny']['/api/v3/admin/version/'] = 'perm' } 's0 pre STOP token-unrecognized' -NotWant @($PERM)
CaseS0 'S0-07b' '틀린 bootstrap 토큰(모형이 거부) → STOP token-unrecognized' { $global:Ak['token'] = (MockStr 'other-token' 64) } 's0 pre STOP token-unrecognized'
CaseS0 'S0-08' '3–7 의 403 + Token invalid/expired → STOP' { $global:Ak['deny']['/api/v3/admin/settings/'] = 'tok' } 's0 pre STOP token-unrecognized'
CaseS0 'S0-09' '3–7 의 403 + 권한 문구 → FAIL permission · 본문 출력 0' { $global:Ak['deny']['/api/v3/admin/settings/'] = 'perm' } 's0 pre FAIL permission' -NotWant @($PERM)
CaseS0 'S0-10' 'tokens 403 + 권한 문구 → FAIL permission' { $global:Ak['deny']['/api/v3/core/tokens/'] = 'perm' } 's0 pre FAIL permission' -NotWant @($PERM)
CaseS0 'S0-11' 'version 404 → FAIL path' { $global:Ak['deny']['/api/v3/admin/version/'] = '404' } 's0 pre FAIL path'
CaseS0 'S0-12' 'version 비JSON(200) → FAIL version(unparsed)' { $global:Ak['deny']['/api/v3/admin/version/'] = 'nonjson200' } 's0 pre FAIL version(unparsed)'
CaseS0 'S0-13' 'akadmin login 이벤트 1 → STOP oobe-preempted?' { $global:Ak['loginCount'] = 1 } 's0 pre STOP oobe-preempted?'
CaseS0 'S0-14' 'login 0 → login=0 · 질의 = actions=login(부분 일치 action= 0)' { } 's0 pre PASS' -Want @('login=0') -Post {
  $ev = @($global:CurlCalls | Where-Object { (SEq $_.path '/api/v3/events/events/') -and (SEq $_.q['actions'] 'login') })
  Check 'login 질의 1회 · actions=login · username=akadmin · action= 0' ($ev.Count -eq 1 -and (SEq $ev[0].q['username'] 'akadmin') -and -not (@($ev[0].qkeys) -ccontains 'action')) }
CaseS0 'S0-15' 'UI 로그인 뒤 post + 표식 1 + login 1 → PASS(INFO login=1 · login=ui-logged-in)' { Ak-Post; $global:Ak['loginCount'] = 1 } 's0 post PASS' -Envs (EnvWith $E_POST @{ JT_S0_UI_LOGGED_IN = '1' }) -Want @('INFO login=1', 'login=ui-logged-in')
CaseS0 'S0-16' '표식 없이 login ≥ 1(post) → STOP' { Ak-Post; $global:Ak['loginCount'] = 2 } 's0 post STOP oobe-preempted?' -Envs $E_POST
CaseS0 'S0-17' '표식 값이 1 밖(2) → FAIL arg · 클립보드 · 토큰 전' { } 's0 post FAIL arg(JT_S0_UI_LOGGED_IN)' -Envs (EnvWith $E_POST @{ JT_S0_UI_LOGGED_IN = '2' }) -Left 1 -NoVault -NoSecure -NoClipCheck
CaseS0 'S0-17b' '표식 값 true → FAIL arg(Ordinal — 1 만)' { } 's0 pre FAIL arg(JT_S0_UI_LOGGED_IN)' -Envs (EnvWith $E_PRE @{ JT_S0_UI_LOGGED_IN = 'true' }) -Left 1 -NoVault -NoSecure -NoClipCheck
CaseS0 'S0-17c' '표식 값 = 1 + U+FEFF → FAIL arg(Ordinal — -eq · -ceq 면 1 로 통과해 버린다 · §5-4 #7 ① · B2R-2)' { } 's0 pre FAIL arg(JT_S0_UI_LOGGED_IN)' -Envs (EnvWith $E_PRE @{ JT_S0_UI_LOGGED_IN = ('1' + $FEFF) }) -Left 1 -NoVault -NoSecure -NoClipCheck
CaseS0 'S0-18' '표식이 켜져도 email 어긋남 → STOP · 메일 값 출력 0' { Ak-Post; $global:Ak['akadmin'][0]['email'] = 'root@example.com'; [void]$global:ExtraSecrets.Add('root@example.com') } 's0 post STOP oobe-preempted?' -Envs (EnvWith $E_POST @{ JT_S0_UI_LOGGED_IN = '1' }) -Want @('email')
CaseS0 'S0-18b' '표식이 켜져도 is_active false → STOP(표식과 무관 · B2R-3)' { Ak-Post; $global:Ak['akadmin'][0]['is_active'] = $false } 's0 post STOP oobe-preempted?' -Envs (EnvWith $E_POST @{ JT_S0_UI_LOGGED_IN = '1' }) -Want @('is_active', 'INFO login=0')
CaseS0 'S0-18c' '표식이 켜져도 internal 사용자 2(바늘 이름) → STOP · 이름 출력 0(표식과 무관 · B2R-3)' { Ak-Post; $global:Ak['internal'] = @('akadmin', 'MOCK-intruder-user'); [void]$global:ExtraSecrets.Add('MOCK-intruder-user') } 's0 post STOP oobe-preempted?' -Envs (EnvWith $E_POST @{ JT_S0_UI_LOGGED_IN = '1' }) -Want @('internal=2', 'INFO login=0')
CaseS0 'S0-19' '3–7 의 403 비JSON → FAIL permission(unparsed) · 본문 출력 0' { $global:Ak['deny']['/api/v3/admin/settings/'] = 'nonjson' } 's0 pre FAIL permission(unparsed)' -NotWant @('Forbidden')
CaseS0 'S0-20' '403 detail 없음 → FAIL permission(unparsed)' { $global:Ak['deny']['/api/v3/admin/settings/'] = 'nodetail' } 's0 pre FAIL permission(unparsed)'
CaseS0 'S0-21' '403 detail = token invalid/expired(대소문자만 다름) → FAIL(STOP 아님 — Ordinal)' { $global:Ak['deny']['/api/v3/admin/settings/'] = 'case' } 's0 pre FAIL permission'
CaseS0 'S0-21b' '403 detail = Token invalid/expired + U+FEFF → FAIL permission(STOP 아님 — -ceq 는 같다고 본다 · Ordinal 만 가른다 · P-49 · B2R-1)' { $global:Ak['deny']['/api/v3/admin/settings/'] = 'feff' } 's0 pre FAIL permission'
CaseS0 'S0-22' '가장 새 이벤트가 configuration_warning(post) → 그다음 이벤트로 분류(d90)' { Ak-Post; $seq = [System.Collections.Generic.List[object]]::new(); $seq.Add((Recent-List 90 20 @('configuration_warning', 'configuration_warning'))); $global:Ak['recentSeq'] = $seq } 's0 post PASS' -Envs $E_POST -Want @('newest=d90')
CaseS0 'S0-22b' 'configuration_warning 다음 d365(pre) → newest=d365' { $seq = [System.Collections.Generic.List[object]]::new(); $seq.Add((Recent-List 365 20 @('configuration_warning'))); $global:Ak['recentSeq'] = $seq } 's0 pre PASS' -Want @('newest=d365')
CaseS0 'S0-22c' '스물이 모두 configuration_warning → newest=other(none)' { $seq = [System.Collections.Generic.List[object]]::new(); $seq.Add((Recent-List 30 20 @(1..20 | ForEach-Object { 'configuration_warning' }))); $global:Ak['recentSeq'] = $seq } 's0 pre PASS' -Want @('newest=other(none)')
CaseS0 'S0-23' 'post other(30d) → WAIT 1회 → INFO other(30d)(FAIL 아님)' { Ak-Post; $seq = [System.Collections.Generic.List[object]]::new(); $seq.Add((Recent-List 30)); $global:Ak['recentSeq'] = $seq } 's0 post PASS' -Envs $E_POST -Want @('INFO newest=other(30d)')
CaseS0 'S0-24' 'bootstrap 토큰 0개 → STOP' { $global:Ak['tokens'].RemoveAt(0) } 's0 pre STOP bootstrap-token(count=0)'
CaseS0 'S0-25' 'bootstrap 토큰 2개 → STOP' { [void]$global:Ak['tokens'].Add([ordered]@{ pk = '00000000-0000-4000-8000-00000000b003'; managed = $null; identifier = 'authentik-bootstrap-token'; intent = 'api'; user = 1; description = ''; expires = $null; expiring = $false }) } 's0 pre STOP bootstrap-token(count=2)'
CaseS0 'S0-26' 'outpost 토큰만 더 있음 → PASS(접두 ak-outpost · managed 기록)' { } 's0 pre PASS' -Want @('others=ak-outpost:1', 'managed=1')
CaseS0 'S0-27' 'akadmin email 다름 → STOP · 값 출력 0' { $global:Ak['akadmin'][0]['email'] = 'root@example.com'; [void]$global:ExtraSecrets.Add('root@example.com') } 's0 pre STOP oobe-preempted?'
CaseS0 'S0-28' 'is_active false → STOP' { $global:Ak['akadmin'][0]['is_active'] = $false } 's0 pre STOP oobe-preempted?' -Want @('is_active')
CaseS0 'S0-29' 'internal 사용자 2(바늘 이름) → STOP · 이름 출력 0' { $global:Ak['internal'] = @('akadmin', 'MOCK-intruder-user'); [void]$global:ExtraSecrets.Add('MOCK-intruder-user') } 's0 pre STOP oobe-preempted?' -Want @('internal=2')
CaseS0 'S0-30' 'post 이벤트 지연(d365) → WAIT → 다시 d365 → INFO newest=d365(보류 · PASS)' { Ak-Post; $seq = [System.Collections.Generic.List[object]]::new(); $seq.Add((Recent-List 365)); $global:Ak['recentSeq'] = $seq } 's0 post PASS' -Envs $E_POST -Want @('INFO newest=d365') -Post { Check '가장 새 이벤트 질의 2회 · 그 사이 잠 ≥ 1 s' ([int]$global:Ak['recentCalls'] -eq 2 -and (Ev-First 'sleep:') -ge 0) }
CaseS0 'S0-30b' 'post 이벤트 지연이 풀림(d365 → d90) → newest=d90' { Ak-Post; $seq = [System.Collections.Generic.List[object]]::new(); $seq.Add((Recent-List 365)); $seq.Add((Recent-List 90)); $global:Ak['recentSeq'] = $seq } 's0 post PASS' -Envs $E_POST -Want @('newest=d90')
CaseS0 'S0-31' 'events_365d 셈 — 두 쪽 넘김' { $global:Ak['ev365'] = 150; $global:Ak['ev90'] = 5 } 's0 pre PASS' -Want @('events_365d=150', 'events total=155') -Post { Check 'expires 쪽 2회' ([int]$global:Ak['expiresPages'] -eq 2) "$($global:Ak['expiresPages'])" }
CaseS0 'S0-32' 'events_365d 셈 — 50쪽 상한(≥5000)' { $global:Ak['ev365'] = 6000 } 's0 pre PASS' -Want @('events_365d=≥5000') -Post { Check 'expires 쪽 50회' ([int]$global:Ak['expiresPages'] -eq 50) "$($global:Ak['expiresPages'])" }
CaseS0 'S0-34' 'VAULT_TOKEN 을 kv 읽은 바로 다음에 지움 · 토큰은 stdin 헤더로만' { } 's0 pre PASS' -Post {
  $ig = Ev-First 'vault:kv-get-field:bootstrap_token:'; $it = Ev-First 'env:remove:VAULT_TOKEN'
  Check 'kv(-field=bootstrap_token) 다음 사건 = VAULT_TOKEN 제거' ($ig -ge 0 -and $it -eq $ig + 1) "get $ig · remove $it"
  Check 'API 요청은 Authorization(Bearer) 을 stdin 으로 · health 는 자격 0' (@($global:CurlCalls | Where-Object { $_.path.StartsWith('/api/', [StringComparison]::Ordinal) -and -not $_.headers.ContainsKey('Authorization') }).Count -eq 0 -and @($global:CurlCalls | Where-Object { $_.path.StartsWith('/-/', [StringComparison]::Ordinal) -and $_.headers.ContainsKey('Authorization') }).Count -eq 0) }
CaseS0 'S0-36' 'pre + 표식 → login 판정 0 · INFO(§5-4 #7 ③)' { $global:Ak['loginCount'] = 1 } 's0 pre PASS' -Envs (EnvWith $E_PRE @{ JT_S0_UI_LOGGED_IN = '1' }) -Want @('INFO login=1', 'login=ui-logged-in')
CaseS0 'S0-37' 'bootstrap 토큰 intent 다름 → STOP' { $global:Ak['tokens'][0]['intent'] = 'app_password' } 's0 pre STOP bootstrap-token(intent)'
CaseS0 'S0-37b' 'bootstrap 토큰 만료 있음 → STOP' { $global:Ak['tokens'][0]['expiring'] = $true } 's0 pre STOP bootstrap-token(expiring)'
CaseS0 'S0-38' '서비스 연결 1 → FAIL(VD-T080-k8s)' { $global:Ak['svcConn'] = 1 } 's0 pre FAIL service_connections 기대 0 실제 1'
CaseS0 'S0-39' '단계 인자 오타(Pre) → FAIL arg(JT_S0_PHASE)' { } 's0 - FAIL arg(JT_S0_PHASE)' -Envs @{ JT_AK_PF_PORT = $PF_PORT; JT_S0_PHASE = 'Pre' } -Left 1 -NoVault -NoSecure -NoClipCheck
CaseS0 'S0-40' '포트 인자 꼴 아님 → FAIL arg(JT_AK_PF_PORT)' { } 's0 pre FAIL arg(JT_AK_PF_PORT)' -Envs @{ JT_AK_PF_PORT = '9x'; JT_S0_PHASE = 'pre' } -Left 1 -NoVault -NoSecure -NoClipCheck
CaseS0 'S0-41' 'post 설정 어긋남(event_retention) → FAIL 기대 · 실제' { Ak-Post; $global:Ak['settings']['event_retention'] = 'days=365' } 's0 post FAIL event_retention 기대 days=90 실제 days=365' -Envs $E_POST
CaseS0 'S0-42' 'post base_url 빈 값 → FAIL' { Ak-Post; $global:Ak['settings']['base_url'] = '' } 's0 post FAIL base_url 기대 https://auth.joshuatech.dev 실제 (빈 값)' -Envs $E_POST
CaseS0 'S0-43' 'version_current 다름(옛 판 2026.8.7 이 돈다) → FAIL 기대 · 실제(Q2′ — 판 상수 2026.11.0)' { $global:Ak['version'] = '2026.8.7' } 's0 pre FAIL version_current 기대 2026.11.0 실제 2026.8.7'
# (r5 — Q4′ · (r5c — UJ-1)) 정리 뒤 옛 블록: S0 = L9 · LX5 — LX6 뒤(Vault 에 토큰이 있으나 Authentik 이 지웠다) = STOP token-unrecognized(기대 · 보안 사건 아님 — 런북) ·
#   LX9 뒤(kv 현재 판 = {secret_key} · 옛 판 destroyed — -field=bootstrap_token 비 0) = FAIL kv-read(exit=<rc>) · HTTP 0
CaseS0 'S0-X01' '정리 뒤 — LX6 뒤(Vault 토큰을 Authentik 이 모른다 — 403 Token invalid/expired) → STOP token-unrecognized(기존 S0-06 과 같은 줄 · D7-8 정리 뒤 행)' { $global:Ak['token'] = (MockStr 'revoked-at-lx6' 64) } 's0 post STOP token-unrecognized' -Envs $E_POST -Post { Check 'PATCH · POST 0 · 설정 GET 0(version 관문에서 멈춤)' (@($global:CurlCalls | Where-Object { -not (SEq $_.method 'GET') }).Count -eq 0 -and @($global:CurlCalls | Where-Object { SEq $_.path '/api/v3/admin/settings/' }).Count -eq 0) }
CaseS0 'S0-X02' '정리 뒤 — LX9 뒤(kv v2 = {secret_key} · v1 destroyed) → FAIL kv-read(exit=1) · HTTP 0' { Seed-AkPurged } 's0 pre FAIL kv-read(exit=1)' -Post { Check 'curl 요청 0(health 포함)' ($global:CurlCalls.Count -eq 0) }
CaseS0 'S0-44' 'akadmin 없음(0명) → STOP' { $global:Ak['akadmin'] = @() } 's0 pre STOP oobe-preempted?'
CaseS0 'S0-45' '토큰 100개 넘음(한 쪽에 다 못 봄) → STOP tokens(paged)' { $global:Ak['tokCount'] = 150 } 's0 pre STOP tokens(paged)'
CaseS0 'S0-46' 'kv 에서 bootstrap_token 읽기 실패 → FAIL kv-read(exit=1)' { Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = $AkPw; secret_key = $AkSk }) } 's0 pre FAIL kv-read(exit=1)' -Post { Check 'curl API 요청 0' (@($global:CurlCalls | Where-Object { $_.path.StartsWith('/api/', [StringComparison]::Ordinal) }).Count -eq 0) }
CaseS0 'S0-47' 'kv bootstrap_token 꼴 아님(63자) → FAIL bootstrap-token-form(보내지 않음)' { Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok.Substring(0, 63); secret_key = $AkSk }) } 's0 pre FAIL bootstrap-token-form' -Post { Check 'curl 요청 0(health 포함)' ($global:CurlCalls.Count -eq 0) }
CaseS0 'S0-48' 'STOP 이 FAIL 에 가려지지 않는다(서비스 연결 1 + login 1 → STOP)' { $global:Ak['svcConn'] = 1; $global:Ak['loginCount'] = 1 } 's0 pre STOP oobe-preempted?' -Want @('service_connections')
CaseS0 'S0-49' '응답 값에 제어열 → ? 로 바꿔 낸다(화면 제어 문자 0)' { $global:Ak['settings']['avatars'] = 'gravatar' + [char]27 + '[2J' } 's0 pre PASS' -Want @('avatars=gravatar?[2J')
CaseS0 'S0-50' 'OOBE akadmin GET 만 curl 28 → FAIL · 확인하지 않은 oobe=clear 정보 줄 0(B2R-4)' { $global:Ak['failRc']['akadmin'] = 28 } 's0 pre FAIL get(curl-exit=28)' -NotWant @('oobe=clear')
CaseS0 'S0-50b' 'OOBE internal GET 만 curl 28 → FAIL · oobe=clear 0(B2R-4)' { $global:Ak['failRc']['internal'] = 28 } 's0 pre FAIL get(curl-exit=28)' -NotWant @('oobe=clear')
CaseS0 'S0-50c' 'OOBE login GET 만 curl 28 → FAIL · oobe=clear 0(B2R-4)' { $global:Ak['failRc']['login'] = 28 } 's0 pre FAIL get(curl-exit=28)' -NotWant @('oobe=clear')
# (B2-3 변이 #23 — 빌드 3 초안 S0-51 – S0-61 을 이름만 S0-M<nn> 으로: 판정 1 · 2 · 3–7 GET · post 설정의 판정 줄을 겨눈 사례가 없던 갈래)
CaseS0 'S0-M01' 'health curl 28(7 밖) → FAIL health(curl-exit=28) · 버전 GET 0' { $global:Ak['health'].Enqueue('rc28') } 's0 pre FAIL health(curl-exit=28)' -Post { Check '버전 GET 0' (@($global:CurlCalls | Where-Object { $_.path.StartsWith('/api/', [StringComparison]::Ordinal) }).Count -eq 0) }
CaseS0 'S0-M02' 'health 500 → FAIL health 기대 200 실제 500' { $global:Ak['health'].Enqueue('500') } 's0 pre FAIL health 기대 200 실제 500'
CaseS0 'S0-M03' 'version GET 500 → FAIL version 기대 200 실제 500' { $global:Ak['deny']['/api/v3/admin/version/'] = '500' } 's0 pre FAIL version 기대 200 실제 500'
CaseS0 'S0-M04' 'version GET curl 28 → FAIL version(curl-exit=28)' { $global:Ak['verSeq'].Enqueue('rc28') } 's0 pre FAIL version(curl-exit=28)'
CaseS0 'S0-M05' 'OOBE akadmin GET 만 curl 7 → WAIT port-forward-not-running(그 자리에서 끝 — 남은 GET 0)' { $global:Ak['failRc']['akadmin'] = 7 } 's0 pre WAIT port-forward-not-running' -Post { Check 'akadmin GET 뒤 요청 0(이벤트)' (@($global:CurlCalls | Where-Object { $_.path.StartsWith('/api/v3/events/', [StringComparison]::Ordinal) }).Count -eq 0) }
CaseS0 'S0-M06' '설정 GET 401 → STOP token-unrecognized(그 자리에서 끝 — 남은 GET 0)' { $global:Ak['deny']['/api/v3/admin/settings/'] = '401' } 's0 pre STOP token-unrecognized' -Want @('G2 금지') -Post { Check '설정 GET 뒤 요청 0(토큰 · 사용자 · 이벤트)' (@($global:CurlCalls | Where-Object { $_.path.StartsWith('/api/v3/core/', [StringComparison]::Ordinal) -or $_.path.StartsWith('/api/v3/events/', [StringComparison]::Ordinal) }).Count -eq 0) }
CaseS0 'S0-M07' '설정 GET 404 → FAIL path' { $global:Ak['deny']['/api/v3/admin/settings/'] = '404' } 's0 pre FAIL path'
CaseS0 'S0-M08' '설정 GET 500 → FAIL get 기대 200 실제 500' { $global:Ak['deny']['/api/v3/admin/settings/'] = '500' } 's0 pre FAIL get 기대 200 실제 500'
CaseS0 'S0-M09' '설정 GET 200 비JSON → FAIL get(unparsed)' { $global:Ak['deny']['/api/v3/admin/settings/'] = 'nonjson200' } 's0 pre FAIL get(unparsed)'
CaseS0 'S0-M10' 'post avatars 어긋남→ FAIL avatars 기대 initials 실제 gravatar' { Ak-Post; $global:Ak['settings']['avatars'] = 'gravatar' } 's0 post FAIL avatars 기대 initials 실제 gravatar' -Envs $E_POST
# (B2-3 변이 #23 사양 G — 3–7 GET 의 중단(STOP · WAIT) 전파 줄: 끄면 같은 끝 줄로 떨어지지만 안내 줄이 다르고 뒤 GET 이 나간다 — 안내 줄(Want) · 뒤 요청 0 으로 가른다)
$s0PfMsg = 'WAIT port-forward 에 닿지 않는다(curl exit 7) — 창 C'
$s0After = { param([string[]]$pre) @($global:CurlCalls | Where-Object { $p0 = $_.path; @($pre | Where-Object { $p0.StartsWith($_, [StringComparison]::Ordinal) }).Count -gt 0 }).Count -eq 0 }
CaseS0 'S0-M12' 'version GET curl 7 → WAIT port-forward-not-running(port-forward 안내 줄) · 설정 GET 0' { $global:Ak['verSeq'].Enqueue('rc7') } 's0 pre WAIT port-forward-not-running' -Want @($s0PfMsg) -Post { Check '설정 · 토큰 · 사용자 · 이벤트 GET 0' (& $s0After @('/api/v3/admin/settings/', '/api/v3/core/', '/api/v3/outposts/', '/api/v3/events/')) }
CaseS0 'S0-M13' '토큰 목록 GET curl 7 → WAIT port-forward-not-running(안내 줄) · 그 뒤 GET 0' { $global:Ak['failRc']['tokens'] = 7 } 's0 pre WAIT port-forward-not-running' -Want @($s0PfMsg) -Post { Check '서비스 연결 · 사용자 · 이벤트 GET 0' (& $s0After @('/api/v3/outposts/', '/api/v3/core/users/', '/api/v3/events/')) }
CaseS0 'S0-M14' '서비스 연결 GET curl 7 → WAIT port-forward-not-running(안내 줄) · 그 뒤 GET 0' { $global:Ak['failRc']['svc'] = 7 } 's0 pre WAIT port-forward-not-running' -Want @($s0PfMsg) -Post { Check '사용자 · 이벤트 GET 0' (& $s0After @('/api/v3/core/users/', '/api/v3/events/')) }
CaseS0 'S0-M15' 'OOBE internal GET curl 7 → WAIT port-forward-not-running(안내 줄) · 이벤트 GET 0' { $global:Ak['failRc']['internal'] = 7 } 's0 pre WAIT port-forward-not-running' -Want @($s0PfMsg) -Post { Check '이벤트 GET 0' (& $s0After @('/api/v3/events/')) }
CaseS0 'S0-M16' 'OOBE login 이벤트 GET curl 7 → WAIT port-forward-not-running(안내 줄) · 최근 · 보존 이벤트 GET 0' { $global:Ak['failRc']['login'] = 7 } 's0 pre WAIT port-forward-not-running' -Want @($s0PfMsg) -Post { Check '-created · -expires GET 0' ([int]$global:Ak['recentCalls'] -eq 0 -and [int]$global:Ak['expiresPages'] -eq 0) }
CaseS0 'S0-M17' '최근 이벤트 GET curl 7 → WAIT port-forward-not-running(안내 줄) · 보존 이벤트 GET 0' { $global:Ak['failRc']['recent'] = 7 } 's0 pre WAIT port-forward-not-running' -Want @($s0PfMsg) -Post { Check '-expires GET 0' ([int]$global:Ak['expiresPages'] -eq 0) }
CaseS0 'S0-M18' 'post 최근 이벤트 d365 → 30 초 뒤 다시 본 GET curl 7 → WAIT port-forward-not-running(안내 줄) · 보존 이벤트 GET 0' { Ak-Post; $seq = [System.Collections.Generic.List[object]]::new(); $seq.Add((Recent-List 365)); $global:Ak['recentSeq'] = $seq; $global:Ak['failRc']['recent2'] = 7 } 's0 post WAIT port-forward-not-running' -Envs $E_POST -Want @($s0PfMsg) -Post { Check '-created 2회 · -expires GET 0' ([int]$global:Ak['recentCalls'] -eq 2 -and [int]$global:Ak['expiresPages'] -eq 0) }
CaseS0 'S0-M19' '보존 이벤트 첫 쪽 GET curl 7 → WAIT port-forward-not-running(안내 줄)' { $global:Ak['failRc']['paged'] = 7 } 's0 pre WAIT port-forward-not-running' -Want @($s0PfMsg)
CaseS0 'S0-M11' 'post impersonation true → FAIL impersonation 기대 false 실제 true' { Ak-Post; $global:Ak['settings']['impersonation'] = $true } 's0 post FAIL impersonation 기대 false 실제 true' -Envs $E_POST

# ---------------------------------------------------------------- S1(쓰기 — 쓰기 전 확인(S0 함수 사본) → apply → PATCH 1회 → 되읽기)
function CaseS1 { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [hashtable]$Envs = $E_S1, [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [string[]]$Inputs = @($TOK, 'apply'), [int]$Left = 0, [switch]$NoVault, [switch]$NoSecure, [switch]$NoClipCheck)
  $cf = -not $NoClipCheck
  Run-Case -Id $Id -Desc $Desc -Block 'S1' -Setup { Seed-AkPresent } -Setup2 $Setup -Inputs $Inputs -Envs $Envs -Allow $A_S1 -End $End -Want $Want -NotWant $NotWant -Post $Post -Left $Left -NoVault:$NoVault -NoSecure:$NoSecure -NoClipCheck:$NoClipCheck -ClipFirst:$cf }
$s1One = { Check 'PATCH 1회(재시도 0)' ([int]$global:Ak['patchCalls'] -eq 1) "$($global:Ak['patchCalls'])" }
# PATCH 뒤의 요청 = 설정 GET $n 번뿐(0 = 되읽기 · 재전송 없이 끝남 · 1 = 응답 유실 되읽기 한 번)
$s1After = { param([int]$n)
  $ip = -1; for ($k = 0; $k -lt $global:CurlCalls.Count; $k++) { if (SEq $global:CurlCalls[$k].method 'PATCH') { $ip = $k } }
  $rest = @(); if ($ip -ge 0) { $rest = @($global:CurlCalls | Select-Object -Skip ($ip + 1)) }
  Check "PATCH 뒤 요청 = 설정 GET $n 번(재전송 0)" ($ip -ge 0 -and $rest.Count -eq $n -and @($rest | Where-Object { -not ((SEq $_.method 'GET') -and (SEq $_.path '/api/v3/admin/settings/')) }).Count -eq 0) "PATCH 위치 $ip · 뒤 요청 $($rest.Count)" }
CaseS1 'S1-01' '정지점 거부(Apply) → PATCH 0' { } 's1=STOP aborted(apply)' -Inputs @($TOK, 'Apply') -Post { Check 'PATCH 0' ([int]$global:Ak['patchCalls'] -eq 0) }
CaseS1 'S1-02' 'PATCH 뒤 되읽기 일치 → PASS 3/3' { } 's1=PASS 3/3' -Want @('INFO base_url=https://auth.joshuatech.dev') -Post {
  & $s1One
  $s = $global:Ak['settings']
  Check '설정 = days=90 · initials · false' ((SEq $s['event_retention'] 'days=90') -and (SEq $s['avatars'] 'initials') -and ($s['impersonation'] -eq $false)) }
CaseS1 'S1-03' '되읽기 불일치 → FAIL 키 기대 실제' { $global:Ak['patchMode'] = 'tamper' } 's1=FAIL avatars 기대 initials 실제 gravatar' -Post $s1One
CaseS1 'S1-04' 'base_url 빈 값 → 본문에 base_url' { } 's1=PASS 3/3' -Post { & $s1One; Check 'PATCH 본문 = 세 키 + base_url' (SEq ([string]$global:Ak['patchBodies'][0]) '{"event_retention":"days=90","avatars":"initials","impersonation":false,"base_url":"https://auth.joshuatech.dev"}') ([string]$global:Ak['patchBodies'][0]) }
CaseS1 'S1-04b' 'base_url 이미 있음 → 본문에 base_url 없음' { $global:Ak['settings']['base_url'] = $AK_BASE } 's1=PASS 3/3' -Post { & $s1One; Check 'PATCH 본문 = 세 키만' (SEq ([string]$global:Ak['patchBodies'][0]) '{"event_retention":"days=90","avatars":"initials","impersonation":false}') ([string]$global:Ak['patchBodies'][0]) }
CaseS1 'S1-05' '쓰기 전 version GET 401 → STOP · 쓰기 0' { $global:Ak['deny']['/api/v3/admin/version/'] = '401' } 's1=STOP token-unrecognized' -Left 1 -Post { Check 'PATCH 0' ([int]$global:Ak['patchCalls'] -eq 0) }
CaseS1 'S1-06' '쓰기 전 version GET 403 → STOP · 쓰기 0' { $global:Ak['deny']['/api/v3/admin/version/'] = 'perm' } 's1=STOP token-unrecognized' -Left 1 -NotWant @($PERM) -Post { Check 'PATCH 0' ([int]$global:Ak['patchCalls'] -eq 0) }
CaseS1 'S1-07' 'PATCH 400 → FAIL rejected(400)' { $global:Ak['patchMode'] = '400' } 's1=FAIL rejected(400)' -Post $s1One
CaseS1 'S1-08' 'PATCH 403 + Token invalid/expired → STOP' { $global:Ak['patchMode'] = '403tok' } 's1=STOP token-unrecognized' -Post $s1One
CaseS1 'S1-09' 'PATCH 403 + 권한 문구 → FAIL rejected(403) · 본문 출력 0' { $global:Ak['patchMode'] = '403perm' } 's1=FAIL rejected(403)' -NotWant @($PERM) -Post $s1One
CaseS1 'S1-10' 'PATCH 401 → STOP' { $global:Ak['patchMode'] = '401' } 's1=STOP token-unrecognized' -Post $s1One
CaseS1 'S1-12' 'PATCH 403 비JSON → FAIL rejected(403-unparsed)' { $global:Ak['patchMode'] = '403nonjson' } 's1=FAIL rejected(403-unparsed)' -NotWant @('Forbidden') -Post $s1One
CaseS1 'S1-12b' 'PATCH 403 detail 없음 → FAIL rejected(403-unparsed)' { $global:Ak['patchMode'] = '403nodetail' } 's1=FAIL rejected(403-unparsed)' -Post $s1One
CaseS1 'S1-13' 'PATCH 403 대소문자만 다른 문자열 → FAIL rejected(403)(STOP 아님)' { $global:Ak['patchMode'] = '403case' } 's1=FAIL rejected(403)' -Post $s1One
CaseS1 'S1-13b' 'PATCH 403 detail = Token invalid/expired + U+FEFF → FAIL rejected(403)(STOP 아님 — Ordinal · P-49 · B2R-1)' { $global:Ak['patchMode'] = '403feff' } 's1=FAIL rejected(403)' -Post $s1One
CaseS1 'S1-14' '응답 유실(curl 52) + 되읽기 일치 → PASS(response-lost) · 재전송 0' { $global:Ak['patchMode'] = 'lost52' } 's1=PASS 3/3 (response-lost — readback)' -Post $s1One
CaseS1 'S1-14b' '응답 유실(curl 56) + 되읽기 일치 → PASS(response-lost)' { $global:Ak['patchMode'] = 'lost56' } 's1=PASS 3/3 (response-lost — readback)' -Post $s1One
CaseS1 'S1-15' '응답 유실 + 되읽기 불일치 → FAIL' { $global:Ak['patchMode'] = 'lost52-noapply' } 's1=FAIL event_retention 기대 days=90 실제 days=365' -Post $s1One
CaseS1 'S1-17' '쓰기 전 설정 GET 403(권한) → FAIL permission · 쓰기 0' { $global:Ak['deny']['/api/v3/admin/settings/'] = 'perm' } 's1=FAIL permission' -Left 1 -Post { Check 'PATCH 0' ([int]$global:Ak['patchCalls'] -eq 0) }
CaseS1 'S1-18' '포트 인자 꼴 아님 → FAIL arg · 토큰 전' { } 's1=FAIL arg(JT_AK_PF_PORT)' -Envs @{ JT_AK_PF_PORT = '0' } -Left 2 -NoVault -NoSecure -NoClipCheck
CaseS1 'S1-19' 'PATCH curl 7(연결 안 됨 — 보내지 않음) → WAIT port-forward-not-running · 되읽기 · 재전송 0(B2R-6)' { $global:Ak['patchMode'] = 'rc7' } 's1=WAIT port-forward-not-running' -Post { & $s1One; & $s1After 0 }
CaseS1 'S1-20' 'PATCH curl 35(52 · 56 · 28 · 7 밖) → FAIL patch(curl-exit=35) · 되읽기 · 재전송 0(B2R-6)' { $global:Ak['patchMode'] = 'rc35' } 's1=FAIL patch(curl-exit=35)' -Post { & $s1One; & $s1After 0 }
CaseS1 'S1-21' '응답 유실(curl 28) + 되읽기 일치 → PASS(response-lost) · 되읽기 1회 · 재전송 0(D7-5 · B2R-6)' { $global:Ak['patchMode'] = 'lost28' } 's1=PASS 3/3 (response-lost — readback)' -Post { & $s1One; & $s1After 1 }
CaseS1 'S1-22' 'version_current 다름(옛 판 2026.8.7) → FAIL · 쓰기 0(Q2′ — 판 상수 2026.11.0)' { $global:Ak['version'] = '2026.8.7' } 's1=FAIL version_current 기대 2026.11.0 실제 2026.8.7' -Left 1 -Post { Check 'PATCH 0' ([int]$global:Ak['patchCalls'] -eq 0) }
# (r5 — Q4′ · (r5c — UJ-1)) 정리 뒤 옛 블록: S1 = L9 뿐 — LX6 뒤 = STOP token-unrecognized(쓰기 0) · LX9 뒤 = FAIL kv-read(exit=<rc>)(HTTP 0)
# (B2-3 변이 #23 — 빌드 3 초안 S1-23 – S1-29 를 이름만 S1-M<nn> 으로: 쓰기 전 확인 · PATCH 그 밖 코드 · 되읽기 판정 줄을 겨눈 사례가 없던 갈래)
CaseS1 'S1-M01' 'kv bootstrap_token 꼴 아님(63자) → FAIL bootstrap-token-form · 요청 0' { Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok.Substring(0, 63); secret_key = $AkSk }) } 's1=FAIL bootstrap-token-form' -Left 1 -Post { Check 'curl 요청 0 · PATCH 0' ($global:CurlCalls.Count -eq 0 -and [int]$global:Ak['patchCalls'] -eq 0) }
CaseS1 'S1-M02' '쓰기 전 version GET 404 → FAIL path · 쓰기 0' { $global:Ak['deny']['/api/v3/admin/version/'] = '404' } 's1=FAIL path' -Left 1 -Post { Check 'PATCH 0' ([int]$global:Ak['patchCalls'] -eq 0) }
CaseS1 'S1-M03' '쓰기 전 설정 GET 403(Token invalid/expired) → STOP token-unrecognized · 쓰기 0 · G2 금지 안내' { $global:Ak['deny']['/api/v3/admin/settings/'] = 'tok' } 's1=STOP token-unrecognized' -Left 1 -Want @('G2 금지') -Post { Check 'PATCH 0' ([int]$global:Ak['patchCalls'] -eq 0) }
CaseS1 'S1-M04' 'PATCH 500 → FAIL rejected(500) · 되읽기 · 재전송 0' { $global:Ak['patchMode'] = '500' } 's1=FAIL rejected(500)' -Post { & $s1One; & $s1After 0 }
CaseS1 'S1-M05' '되읽기 GET 403(권한) → FAIL readback(permission)' { $global:Ak['denyAfterPatch'] = 'perm' } 's1=FAIL readback(permission)' -NotWant @($PERM) -Post $s1One
CaseS1 'S1-M06' '되읽기 impersonation true → FAIL impersonation 기대 false 실제 true' { $global:Ak['patchMode'] = 'tamper-imp' } 's1=FAIL impersonation 기대 false 실제 true' -Post $s1One
CaseS1 'S1-M07' '되읽기 base_url 빈 값(PATCH 에 넣었는데) → FAIL base_url 기대 · 실제 (빈 값)' { $global:Ak['patchMode'] = 'tamper-base' } 's1=FAIL base_url 기대 https://auth.joshuatech.dev 실제 (빈 값)' -Post $s1One
CaseS1 'S1-M08' '쓰기 전 version GET 401 → STOP token-unrecognized · 토큰 안내 줄(G2 금지) · 쓰기 0(S1-05 + 안내 줄 — 같은 끝 줄로 떨어지는 갈래를 가른다)' { $global:Ak['deny']['/api/v3/admin/version/'] = '401' } 's1=STOP token-unrecognized' -Left 1 -Want @('G2 금지') -Post { Check 'PATCH 0' ([int]$global:Ak['patchCalls'] -eq 0) }
CaseS1 'S1-M09' 'PATCH 400 → FAIL rejected(400) · 400 안내 줄(값 거부 — U-3)(S1-07 + 안내 줄)' { $global:Ak['patchMode'] = '400' } 's1=FAIL rejected(400)' -Want @('FAIL PATCH 400 — 값이 거부됐다') -Post $s1One
# (B2-3 변이 #23 사양 G — 쓰기 전 확인 · 되읽기의 중단 전파 줄)
$s1PfMsg = 'WAIT port-forward 에 닿지 않는다(curl exit 7) — 창 C'
CaseS1 'S1-M10' '쓰기 전 version GET curl 7 → WAIT port-forward-not-running(안내 줄) · 쓰기 0' { $global:Ak['verSeq'].Enqueue('rc7') } 's1=WAIT port-forward-not-running' -Left 1 -Want @($s1PfMsg) -Post { Check 'PATCH 0' ([int]$global:Ak['patchCalls'] -eq 0) }
CaseS1 'S1-M11' '쓰기 전 설정 GET curl 7 → WAIT port-forward-not-running(안내 줄) · 쓰기 0' { $global:Ak['failRc']['settings'] = 7 } 's1=WAIT port-forward-not-running' -Left 1 -Want @($s1PfMsg) -Post { Check 'PATCH 0' ([int]$global:Ak['patchCalls'] -eq 0) }
CaseS1 'S1-M12' '되읽기 GET 403 + Token invalid/expired → STOP token-unrecognized(토큰 안내 줄 · G2 금지) · PATCH 1회' { $global:Ak['denyAfterPatch'] = 'tok' } 's1=STOP token-unrecognized' -Want @('G2 금지') -Post $s1One
CaseS1 'S1-M13' '되읽기 GET curl 7 → WAIT port-forward-not-running(안내 줄) · PATCH 1회(재전송 0)' { $global:Ak['failRc']['settings2'] = 7 } 's1=WAIT port-forward-not-running' -Want @($s1PfMsg) -Post $s1One
CaseS1 'S1-X01' '정리 뒤 — LX6 뒤(Authentik 이 토큰을 지웠다) → STOP token-unrecognized · 쓰기 0' { $global:Ak['token'] = (MockStr 'revoked-at-lx6' 64) } 's1=STOP token-unrecognized' -Left 1 -Post { Check 'PATCH 0' ([int]$global:Ak['patchCalls'] -eq 0) }
CaseS1 'S1-X02' '정리 뒤 — LX9 뒤(kv v2 = {secret_key}) → FAIL kv-read(exit=1) · HTTP 0 · 쓰기 0' { Seed-AkPurged } 's1=FAIL kv-read(exit=1)' -Left 1 -Post { Check 'curl 요청 0 · PATCH 0' ($global:CurlCalls.Count -eq 0 -and [int]$global:Ak['patchCalls'] -eq 0) }

# ---------------------------------------------------------------- X(LX6 revoke — 쓰기 둘: akadmin 세션 일괄 삭제 · bootstrap 토큰 자기 삭제 · 설계 D7-7a · D7-8 X 두 행 · (r5c — UJ-1) · B2-2)
# 끝 줄 바로 앞의 비지 않은 줄(INFO revoked-at 대조)
function Prev-Line { $ls = @(([string]$global:LastText) -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_.Length -gt 0 }); if ($ls.Count -ge 2) { $ls[$ls.Count - 2] } else { '' } }
function Req-Seq { (@($global:CurlCalls | ForEach-Object { "$($_.method) $($_.path)" }) -join ' > ') }
# akadmin pk 를 바꾼다(블록이 API 의 pk 를 쓰는지 — 상수 1 이 아니다) · 세션 user 도 함께
function Ak-RePk { param([long]$pk) $global:Ak['akadmin'][0]['pk'] = $pk; foreach ($s in @($global:Ak['sessions'])) { if (SEq $s['uname'] 'akadmin') { $s['user'] = $pk } else { $s['user'] = $pk + 1 } } }
function CaseX { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [hashtable]$Envs = $E_X, [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [string[]]$Inputs = @($TOK, 'revoke'), [int]$Left = 0, [string]$Culture = '', [switch]$NoVault, [switch]$NoSecure, [switch]$NoClipCheck)
  $cf = -not $NoClipCheck
  Run-Case -Id $Id -Desc $Desc -Block 'X' -Group 'X' -Setup { Seed-AkPresent; Ak-RevokeReady } -Setup2 $Setup -Inputs $Inputs -Envs $Envs -Allow $A_X -End $End -Want $Want -NotWant $NotWant -Post $Post -Post2 $xCommon -Left $Left -Culture $Culture -NoVault:$NoVault -NoSecure:$NoSecure -NoClipCheck:$NoClipCheck -ClipFirst:$cf }
$X_SEQ = 'GET /-/health/ready/ > GET /api/v3/admin/version/ > GET /api/v3/core/users/ > GET /api/v3/core/tokens/ > GET /api/v3/core/authenticated_sessions/ > DELETE /api/v3/core/authenticated_sessions/bulk_delete/ > GET /api/v3/core/authenticated_sessions/ > DELETE /api/v3/core/tokens/authentik-bootstrap-token/ > GET /api/v3/admin/version/'
# 모든 X 사례: DELETE · 세션 목록은 정지점 revoke 뒤에만 · POST · PATCH 0(비밀번호 설정 0) · Date 헤더는 토큰 DELETE 뒤 version GET 에만 · 다른 사용자 세션 그대로 · 임시 파일 정리
$xCommon = {
  $ir = Ev-First 'read:plain'; $id = Ev-First 'curl:local:DELETE:'; $is = Ev-First 'curl:local:GET:/api/v3/core/authenticated_sessions/'
  Check 'DELETE · 세션 목록 GET 은 정지점 revoke(가린 단어 입력) 뒤에만(D7-8 ST 「세션 삭제는 정지점 revoke 뒤에만」)' (($id -lt 0 -and $is -lt 0) -or ($ir -ge 0 -and ($id -lt 0 -or $id -gt $ir) -and ($is -lt 0 -or $is -gt $ir))) "read $ir · DELETE $id · sessions $is"
  Check 'POST · PATCH 0(비밀번호 설정 · 다른 쓰기 0 — 교체는 LX7 운영자 UI)' (@($global:CurlCalls | Where-Object { @('POST', 'PATCH') -ccontains $_.method }).Count -eq 0)
  $dIdx = @(); for ($k = 0; $k -lt $global:XArgv.Count; $k++) { if (([string]$global:XArgv[$k]).Contains('%header{date}')) { $dIdx += $k } }
  $tDel = -1; for ($k = 0; $k -lt $global:CurlCalls.Count; $k++) { if ((SEq $global:CurlCalls[$k].method 'DELETE') -and (SEq $global:CurlCalls[$k].path '/api/v3/core/tokens/authentik-bootstrap-token/')) { $tDel = $k } }
  $dOk = $true; foreach ($k in $dIdx) { if (-not ([string]$global:XArgv[$k]).Contains('/api/v3/admin/version/')) { $dOk = $false } }
  Check '-w %header{date} 는 토큰 DELETE 뒤 version GET 1회에만(다른 응답 헤더 0 — D7-7a 4)' ($dIdx.Count -le 1 -and $dOk -and ($dIdx.Count -eq 0 -or $tDel -ge 0)) "date 요청 $($dIdx.Count) · 토큰 DELETE $tDel"
  Check '다른 사용자 세션 그대로(bulk_delete user_pks = akadmin pk 하나뿐)' (@($global:Ak['sessions'] | Where-Object { SEq $_['uname'] 'MOCK-other-user' }).Count -eq 1)
  Check '임시 파일은 finally 에서 지운다(모의 기록)' ($global:TmpRemoved.Count -eq $global:TmpFiles.Count) "만듦 $($global:TmpFiles.Count) · 지움 $($global:TmpRemoved.Count)"
  Check 'kv 쓰기 0(X 는 Vault 를 읽기만 — 비밀번호를 Vault 에 쓰지 않는다 · U-5 (가))' ($global:PutCalls.Count -eq 0 -and $global:DestroyCalls.Count -eq 0 -and $global:RollbackCalls.Count -eq 0)
  # (고침 2 — BJ-17) INFO now 줄은 첫 관문(version GET 401 · 403)의 STOP token-unrecognized 갈래에만 1줄 · 그 갈래면 끝 줄 바로 앞 줄 · 꼴 = INFO now=<UTC yyyy-MM-ddTHH:mm:ssZ> (client-clock)
  #   첫 관문 갈래 = 끝 줄 token-unrecognized · 마지막 요청 = version GET · DELETE 0(DELETE 뒤 거부 확인 version GET 은 token-unrecognized 를 내지 않는다)
  $cl = @($global:CurlCalls); $tl = @(([string]$global:LastText) -split "`n"); $nowN = @($tl | Where-Object { ([string]$_).Trim().StartsWith('INFO now=', [StringComparison]::Ordinal) }).Count
  $g1 = (SEq (End-Line $tl) 'x1 revoke STOP token-unrecognized') -and $cl.Count -ge 1 -and (SEq $cl[$cl.Count - 1].path '/api/v3/admin/version/') -and @($cl | Where-Object { SEq $_.method 'DELETE' }).Count -eq 0
  Check 'INFO now 줄 = 첫 관문 version GET 의 STOP token-unrecognized 갈래에만 1줄 · 그 갈래면 끝 줄 바로 앞 줄(꼴 INFO now=<UTC> (client-clock) — BJ-17)' ((-not $g1 -and $nowN -eq 0) -or ($g1 -and $nowN -eq 1 -and ((Prev-Line) -cmatch '\AINFO now=[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z \(client-clock\)\z'))) "첫 관문 갈래 $g1 · INFO now $nowN 줄 · 앞 줄 '$(Prev-Line)'" }
$xGood = {
  Check '요청 차례 = health → version → akadmin → 토큰 목록 → (정지점) 세션 목록 → bulk_delete → 세션 목록 → 토큰 DELETE → version(거부 확인)' (SEq (Req-Seq) $X_SEQ) (Req-Seq)
  Check 'bulk_delete 1회 · 토큰 DELETE 1회(재시도 0)' ([int]$global:Ak['bulkCalls'] -eq 1 -and [int]$global:Ak['delCalls'] -eq 1) "bulk $($global:Ak['bulkCalls']) · del $($global:Ak['delCalls'])"
  Check 'akadmin 세션 0 · bootstrap 토큰 목록에서 사라짐 · 지운 토큰은 403' (@($global:Ak['sessions'] | Where-Object { SEq $_['uname'] 'akadmin' }).Count -eq 0 -and @($global:Ak['tokens'] | Where-Object { SEq $_['identifier'] 'authentik-bootstrap-token' }).Count -eq 0 -and (SEq $global:Ak['token'] '(revoked)'))
  $ig = Ev-First 'vault:kv-get-field:bootstrap_token:'; $it = Ev-First 'env:remove:VAULT_TOKEN'
  Check 'kv(-field=bootstrap_token) 다음 사건 = VAULT_TOKEN 제거(KB-4 — S0 와 같다)' ($ig -ge 0 -and $it -eq $ig + 1) "get $ig · remove $it"
  Check "끝 줄 바로 앞 줄 = INFO revoked-at=2026-12-10T05:00:07Z(403 Date = 서버 시계 — D7-7a 4 · 5)" (SEq (Prev-Line) 'INFO revoked-at=2026-12-10T05:00:07Z') "앞 줄 '$(Prev-Line)'" }
CaseX 'X-01' '정상: 목록(bootstrap 1 + ak-outpost managed) → revoke → 세션 2 → bulk deleted=2 → 다시 0 → 토큰 DELETE 204 → 같은 토큰 version 403 Token invalid/expired(Date) → PASS · 세션 값(uuid · IP · UA · geo · asn) 출력 0 · (고침 2 — BJ-16) 정지점 안내 「LX8 psql 이 t · 0 · 0 일 때만」' { } $X_PASS -Want @('INFO tokens before=2 others=ak-outpost:1', 'INFO sessions akadmin=2', 'deleted=2', 'Vault 정리(LX9)는 LX8 psql 이 t · 0 · 0 일 때만') -Post $xGood
CaseX 'X-01b' 'akadmin pk 42(API 의 pk 를 쓴다 — user_pks=42 · 다른 사용자 세션 그대로)' { Ak-RePk 42 } $X_PASS -Post { & $xGood; $b = @($global:CurlCalls | Where-Object { SEq $_.method 'DELETE' } | Select-Object -First 1); Check 'bulk_delete 질의 = user_pks=42' ($b.Count -eq 1 -and (SEq $b[0].query 'user_pks=42')) "$(if ($b.Count) { $b[0].query })" }
CaseX 'X-02' '세션 0 → bulk_delete 호출 0 · sessions-deleted=0 · PASS' { $global:Ak['sessions'].Clear(); [void]$global:Ak['sessions'].Add((Ak-Sess 'c0ffee00-1234-4abc-9def-0badc0de0001' 2 'MOCK-other-user' $IpDoc 'Mozilla/5.0 (MOCK-session-agent)')) } 'x1 revoke PASS identifier=authentik-bootstrap-token sessions-deleted=0 after=403(Token invalid/expired) others=ak-outpost:1' -Want @('INFO sessions akadmin=0') -Post { Check 'bulk_delete 0 · 세션 목록 GET 1회 · 토큰 DELETE 1회' ([int]$global:Ak['bulkCalls'] -eq 0 -and @($global:CurlCalls | Where-Object { SEq $_.path '/api/v3/core/authenticated_sessions/' }).Count -eq 1 -and [int]$global:Ak['delCalls'] -eq 1) }
$xNoDel = { Check '토큰 DELETE 0(세션 정리가 끝나지 않으면 토큰을 지우지 않는다 — 다시 돌려도 된다)' ([int]$global:Ak['delCalls'] -eq 0 -and @($global:Ak['tokens'] | Where-Object { SEq $_['identifier'] 'authentik-bootstrap-token' }).Count -eq 1) }
CaseX 'X-03' '다시 본 수 1(bulk 가 하나를 남김) → FAIL sessions-remain(1) · 토큰 DELETE 0' { $global:Ak['bulkMode'] = 'partial' } 'x1 revoke FAIL sessions-remain(1)' -Post $xNoDel
CaseX 'X-03b' 'bulk 가 deleted=2 라 답하고 지우지 않음 → 다시 본 수 2 → FAIL sessions-remain(2) · 토큰 DELETE 0' { $global:Ak['bulkMode'] = 'noop' } 'x1 revoke FAIL sessions-remain(2)' -Post $xNoDel
CaseX 'X-04' 'bulk 403 + Token invalid/expired → STOP token-unrecognized · 토큰 DELETE 0' { $global:Ak['bulkMode'] = '403tok' } 'x1 revoke STOP token-unrecognized' -Post $xNoDel
CaseX 'X-05' 'bulk 500 → FAIL sessions-delete(500) · 토큰 DELETE 0' { $global:Ak['bulkMode'] = '500' } 'x1 revoke FAIL sessions-delete(500)' -Post $xNoDel
CaseX 'X-05b' 'bulk 403 + 권한 문구 → FAIL sessions-delete(403) · 본문 출력 0 · 토큰 DELETE 0' { $global:Ak['bulkMode'] = '403perm' } 'x1 revoke FAIL sessions-delete(403)' -NotWant @($PERM) -Post $xNoDel
CaseX 'X-05c' 'bulk curl 28 → FAIL sessions-delete(curl-exit=28) · 재시도 0 · 토큰 DELETE 0' { $global:Ak['bulkMode'] = 'rc28' } 'x1 revoke FAIL sessions-delete(curl-exit=28)' -Post { & $xNoDel; Check 'bulk_delete 1회(재시도 0)' ([int]$global:Ak['bulkCalls'] -eq 1) }
CaseX 'X-06' '세션 목록 GET 403 + Token invalid/expired → STOP token-unrecognized · DELETE 0' { $global:Ak['deny']['/api/v3/core/authenticated_sessions/'] = 'tok' } 'x1 revoke STOP token-unrecognized' -Post { & $xNoDel; Check 'bulk 0' ([int]$global:Ak['bulkCalls'] -eq 0) }
CaseX 'X-06b' '세션 목록 GET curl 28 → FAIL get(curl-exit=28) · DELETE 0' { $global:Ak['failRc']['sessions'] = 28 } 'x1 revoke FAIL get(curl-exit=28)' -Post { & $xNoDel; Check 'bulk 0' ([int]$global:Ak['bulkCalls'] -eq 0) }
CaseX 'X-06c' '세션 목록 pagination.count 꼴 아님 → FAIL sessions-count(unparsed) · DELETE 0' { $global:Ak['sessBad'] = $true } 'x1 revoke FAIL sessions-count(unparsed)' -Post $xNoDel
CaseX 'X-07' '403 에 Date 없음 → INFO revoked-at=<블록 시계> (client-clock) · PASS 그대로' { $global:Ak['dateMode'] = 'none' } $X_PASS -Post { Check '끝 줄 바로 앞 줄 = INFO revoked-at=2026-12-10T05:00:00Z (client-clock)(모의 시계)' (SEq (Prev-Line) 'INFO revoked-at=2026-12-10T05:00:00Z (client-clock)') "앞 줄 '$(Prev-Line)'" }
CaseX 'X-07b' 'Date 꼴 어긋남(요일이 날짜와 다름) → client-clock · PASS 그대로' { $global:Ak['dateMode'] = 'Wed, 10 Dec 2026 05:00:07 GMT' } $X_PASS -Post { Check '앞 줄 = client-clock' (SEq (Prev-Line) 'INFO revoked-at=2026-12-10T05:00:00Z (client-clock)') "앞 줄 '$(Prev-Line)'" }
CaseX 'X-07c' 'Date 가 IMF-fixdate 가 아님(RFC 850 옛 꼴) → client-clock(받은 글자 출력 0)' { $global:Ak['dateMode'] = 'Thursday, 10-Dec-26 05:00:07 GMT' } $X_PASS -NotWant @('Thursday') -Post { Check '앞 줄 = client-clock' (SEq (Prev-Line) 'INFO revoked-at=2026-12-10T05:00:00Z (client-clock)') "앞 줄 '$(Prev-Line)'" }
# (고침 3 — 확인 2 NIT) 모의 시계 Kind=Local(실물 Get-Date 꼴 — 기본 모의 시계는 Kind=Utc 라 .UtcDateTime 과 .DateTime 이 같은 글자를 낸다): client-clock 두 식(아래 X-07d = revoked-at 대체 ·
#   X-19d = 첫 관문 INFO now)이 UTC 로 바꾸는지 · 기대 = 같은 시각의 ToUniversalTime()(하네스가 블록 식과 따로 셈) · 시간대가 UTC 인 PC 에서는 Local = UTC 라 .DateTime 꼴과 갈리지 않는다
$XLocalNow = [datetime]::new(2026, 12, 10, 13, 41, 7, [DateTimeKind]::Local)
$XLocalUtc = $XLocalNow.ToUniversalTime().ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [Globalization.CultureInfo]::InvariantCulture)
CaseX 'X-07d' '(고침 3) 403 에 Date 없음 + 모의 시계 Kind=Local(실물 Get-Date 꼴) → INFO revoked-at=<그 시각의 UTC> (client-clock) · PASS 그대로(revoked-at 대체 식이 UTC 로 바꾼다)' { $global:Ak['dateMode'] = 'none'; $global:Now = $XLocalNow } $X_PASS -Post { $w = "INFO revoked-at=$XLocalUtc (client-clock)"; Check "끝 줄 바로 앞 줄 = $w(Local → UTC — 블록 시계 Kind=Local)" (SEq (Prev-Line) $w) "앞 줄 '$(Prev-Line)'" }
CaseX 'X-08' '문화권 th-TH(불기)로 돌려도 revoked-at 글자 같음(InvariantCulture — Date 갈래)' { } $X_PASS -Culture 'th-TH' -Post { Check '앞 줄 = INFO revoked-at=2026-12-10T05:00:07Z(불기 2569 아님)' (SEq (Prev-Line) 'INFO revoked-at=2026-12-10T05:00:07Z') "앞 줄 '$(Prev-Line)'" }
CaseX 'X-08b' '문화권 th-TH + Date 없음 → client-clock 글자도 같음(InvariantCulture)' { $global:Ak['dateMode'] = 'none' } $X_PASS -Culture 'th-TH' -Post { Check '앞 줄 = INFO revoked-at=2026-12-10T05:00:00Z (client-clock)' (SEq (Prev-Line) 'INFO revoked-at=2026-12-10T05:00:00Z (client-clock)') "앞 줄 '$(Prev-Line)'" }
$xLostOne = { Check '토큰 DELETE 1회(재시도 0) · 거부 확인 version GET 1회' ([int]$global:Ak['delCalls'] -eq 1 -and @($global:CurlCalls | Where-Object { SEq $_.path '/api/v3/admin/version/' }).Count -eq 2) "del $($global:Ak['delCalls'])" }
CaseX 'X-09' '토큰 DELETE 응답 유실(curl 52 · 지워짐) + 다시 본 GET 403 → PASS (response-lost — recheck) · revoked-at = 그 403 의 Date' { $global:Ak['delMode'] = 'lost52' } "$X_PASS (response-lost — recheck)" -Post { & $xLostOne; Check '앞 줄 = INFO revoked-at=2026-12-10T05:00:07Z' (SEq (Prev-Line) 'INFO revoked-at=2026-12-10T05:00:07Z') "앞 줄 '$(Prev-Line)'" }
CaseX 'X-09b' '응답 유실(curl 28 · 지워짐) + 403 → PASS (response-lost — recheck)' { $global:Ak['delMode'] = 'lost28' } "$X_PASS (response-lost — recheck)" -Post $xLostOne
CaseX 'X-09c' '응답 유실(curl 56 · 지워짐) + 403 → PASS (response-lost — recheck)' { $global:Ak['delMode'] = 'lost56' } "$X_PASS (response-lost — recheck)" -Post $xLostOne
CaseX 'X-10' '응답 유실(지워지지 않음) + 다시 본 GET 200 → FAIL delete-not-done(다시 돌려도 된다 · 〔VA5-6〕) · DELETE 재시도 0' { $global:Ak['delMode'] = 'lost28-noapply' } 'x1 revoke FAIL delete-not-done' -Post $xLostOne
CaseX 'X-11' 'DELETE 204 인데 같은 토큰이 아직 200 → STOP held-token-still-valid' { $global:Ak['delMode'] = 'noop204' } 'x1 revoke STOP held-token-still-valid' -Post $xLostOne
CaseX 'X-12' '삭제 뒤 403 detail = token invalid/expired(대소문자만 다름) → FAIL recheck(403)(Ordinal) · revoked-at 줄 0' { $global:Ak['badTok'] = 'case' } 'x1 revoke FAIL recheck(403)' -NotWant @('INFO revoked-at=')
CaseX 'X-12b' '삭제 뒤 403 detail = Token invalid/expired + U+FEFF → FAIL recheck(403)(-ceq 는 같다고 본다 · Ordinal 만 가른다)' { $global:Ak['badTok'] = 'feff' } 'x1 revoke FAIL recheck(403)'
CaseX 'X-12c' '삭제 뒤 403 권한 문구 → FAIL recheck(403) · 본문 출력 0' { $global:Ak['badTok'] = 'perm' } 'x1 revoke FAIL recheck(403)' -NotWant @($PERM)
CaseX 'X-12d' '삭제 뒤 403 비JSON → FAIL recheck(403)' { $global:Ak['badTok'] = 'nonjson' } 'x1 revoke FAIL recheck(403)' -NotWant @('Forbidden')
CaseX 'X-12e' '삭제 뒤 401 → FAIL recheck(401)' { $global:Ak['badTok'] = '401' } 'x1 revoke FAIL recheck(401)'
CaseX 'X-12f' '거부 확인 GET curl 28 → FAIL recheck(curl-exit=28)' { $global:Ak['verSeq'].Enqueue(''); $global:Ak['verSeq'].Enqueue('rc28') } 'x1 revoke FAIL recheck(curl-exit=28)' -Post { Check '토큰 DELETE 1회' ([int]$global:Ak['delCalls'] -eq 1) }
CaseX 'X-13' '토큰 DELETE 404 → STOP token-absent(든 토큰이 다른 토큰)' { $global:Ak['delMode'] = '404' } 'x1 revoke STOP token-absent' -Post { Check '거부 확인 GET 0(version GET 1회 = 앞부분)' (@($global:CurlCalls | Where-Object { SEq $_.path '/api/v3/admin/version/' }).Count -eq 1) }
CaseX 'X-14' '토큰 DELETE 403 → STOP token-unrecognized · 본문 출력 0' { $global:Ak['delMode'] = '403' } 'x1 revoke STOP token-unrecognized' -NotWant @($PERM)
CaseX 'X-14b' '토큰 DELETE 401 → STOP token-unrecognized' { $global:Ak['delMode'] = '401' } 'x1 revoke STOP token-unrecognized'
CaseX 'X-14c' '토큰 DELETE 500 → FAIL delete(500) · 재시도 0' { $global:Ak['delMode'] = '500' } 'x1 revoke FAIL delete(500)' -Post { Check '토큰 DELETE 1회' ([int]$global:Ak['delCalls'] -eq 1) }
CaseX 'X-14d' '토큰 DELETE curl 7(보내지 못함) → WAIT port-forward-not-running' { $global:Ak['delMode'] = 'rc7' } 'x1 revoke WAIT port-forward-not-running'
CaseX 'X-14e' '토큰 DELETE curl 35(유실 목록 밖) → FAIL delete(curl-exit=35) · 재시도 0' { $global:Ak['delMode'] = 'rc35' } 'x1 revoke FAIL delete(curl-exit=35)' -Post { Check '토큰 DELETE 1회 · 거부 확인 0' ([int]$global:Ak['delCalls'] -eq 1 -and @($global:CurlCalls | Where-Object { SEq $_.path '/api/v3/admin/version/' }).Count -eq 1) }
$xArgNo = { Check '인자 FAIL — 클립보드 점검 · Vault · HTTP · 입력 0' ((Ev-First 'reg:clip:') -lt 0 -and (Ev-First 'vault:') -lt 0 -and $global:CurlCalls.Count -eq 0 -and $global:ReadLog.Count -eq 0) }
CaseX 'X-15' '모드 값 rotate(없앤 옛 값 — UJ-1) → x1 - FAIL arg(JT_X1_MODE) · Vault · HTTP 0' { } 'x1 - FAIL arg(JT_X1_MODE)' -Envs @{ JT_AK_PF_PORT = $PF_PORT; JT_X1_MODE = 'rotate' } -Left 2 -NoVault -NoSecure -NoClipCheck -Post $xArgNo
CaseX 'X-15b' '모드 없음 → x1 - FAIL arg(JT_X1_MODE)' { } 'x1 - FAIL arg(JT_X1_MODE)' -Envs @{ JT_AK_PF_PORT = $PF_PORT } -Left 2 -NoVault -NoSecure -NoClipCheck -Post $xArgNo
CaseX 'X-15c' '모드 값 Revoke(대소문자) → FAIL arg' { } 'x1 - FAIL arg(JT_X1_MODE)' -Envs @{ JT_AK_PF_PORT = $PF_PORT; JT_X1_MODE = 'Revoke' } -Left 2 -NoVault -NoSecure -NoClipCheck -Post $xArgNo
CaseX 'X-15d' '모드 값 revoke + U+FEFF → FAIL arg(Ordinal)' { } 'x1 - FAIL arg(JT_X1_MODE)' -Envs @{ JT_AK_PF_PORT = $PF_PORT; JT_X1_MODE = ('revoke' + $FEFF) } -Left 2 -NoVault -NoSecure -NoClipCheck -Post $xArgNo
$xNoStop = { Check '정지점 revoke · DELETE · 세션 목록 0(목록 판정에서 멈춤)' (@($global:ReadLog | Where-Object { -not $_.secure }).Count -eq 0 -and [int]$global:Ak['delCalls'] -eq 0 -and [int]$global:Ak['bulkCalls'] -eq 0 -and @($global:CurlCalls | Where-Object { SEq $_.path '/api/v3/core/authenticated_sessions/' }).Count -eq 0) }
CaseX 'X-16' '목록 bootstrap 0 → STOP bootstrap-token(count=0) · 정지점 · DELETE 0' { $global:Ak['tokens'].RemoveAt(0) } 'x1 revoke STOP bootstrap-token(count=0)' -Left 1 -Post $xNoStop
CaseX 'X-16b' '목록 bootstrap 2 → STOP bootstrap-token(count=2)' { [void]$global:Ak['tokens'].Add([ordered]@{ pk = '00000000-0000-4000-8000-00000000b003'; managed = $null; identifier = 'authentik-bootstrap-token'; intent = 'api'; user = 1; description = ''; expires = $null; expiring = $false }) } 'x1 revoke STOP bootstrap-token(count=2)' -Left 1 -Post $xNoStop
CaseX 'X-16c' 'bootstrap intent 다름 → STOP bootstrap-token(intent)' { $global:Ak['tokens'][0]['intent'] = 'app_password' } 'x1 revoke STOP bootstrap-token(intent)' -Left 1 -Post $xNoStop
CaseX 'X-16d' 'bootstrap 만료 있음 → STOP bootstrap-token(expiring)' { $global:Ak['tokens'][0]['expiring'] = $true } 'x1 revoke STOP bootstrap-token(expiring)' -Left 1 -Post $xNoStop
CaseX 'X-17' '다른 접두 토큰(정리 전에 누가 만들었다) → STOP tokens-unexpected(ci-deploy:1) · 접두 · 수만' { [void]$global:Ak['tokens'].Add([ordered]@{ pk = '00000000-0000-4000-8000-00000000b004'; managed = $null; identifier = 'ci-deploy-token'; intent = 'api'; user = 1; description = ''; expires = $null; expiring = $false }) } 'x1 revoke STOP tokens-unexpected(ci-deploy:1)' -Left 1 -Want @('INFO tokens before=3 others=ak-outpost:1') -Post $xNoStop
CaseX 'X-17b' 'ak-outpost 접두지만 managed 없음 → STOP tokens-unexpected(ak-outpost:1)' { $global:Ak['tokens'][1]['managed'] = $null } 'x1 revoke STOP tokens-unexpected(ak-outpost:1)' -Left 1 -Post $xNoStop
CaseX 'X-17c' '토큰 100개 넘음(한 쪽에 다 못 봄) → STOP tokens(paged)' { $global:Ak['tokCount'] = 150 } 'x1 revoke STOP tokens(paged)' -Left 1 -Post $xNoStop
CaseX 'X-18' '정지점 오타(Revoke) → STOP aborted(revoke) · 세션 목록 · DELETE 0' { } 'x1 revoke STOP aborted(revoke)' -Inputs @($TOK, 'Revoke') -Post { Check '세션 목록 · bulk · 토큰 DELETE 0' ([int]$global:Ak['delCalls'] -eq 0 -and [int]$global:Ak['bulkCalls'] -eq 0 -and @($global:CurlCalls | Where-Object { SEq $_.path '/api/v3/core/authenticated_sessions/' }).Count -eq 0) }
$xPre = { Check '정지점 · DELETE · 토큰 목록 0(앞부분에서 멈춤)' (@($global:ReadLog | Where-Object { -not $_.secure }).Count -eq 0 -and [int]$global:Ak['delCalls'] -eq 0 -and @($global:CurlCalls | Where-Object { SEq $_.path '/api/v3/core/tokens/' }).Count -eq 0) }
CaseX 'X-19' 'version GET 401 → STOP token-unrecognized(G2 금지 문구) · 정지점 · DELETE 0 · (고침 2 — BJ-17) 끝 줄 바로 앞 INFO now=<모의 시계> (client-clock)' { $global:Ak['deny']['/api/v3/admin/version/'] = '401' } 'x1 revoke STOP token-unrecognized' -Left 1 -Want @('G2 금지') -Post { & $xPre; Check '끝 줄 바로 앞 줄 = INFO now=2026-12-10T05:00:00Z (client-clock)(블록 시계 · X client-clock 꼴 — BJ-17)' (SEq (Prev-Line) 'INFO now=2026-12-10T05:00:00Z (client-clock)') "앞 줄 '$(Prev-Line)'" }
CaseX 'X-19b' '다시 돌림(앞 실행이 토큰을 지웠다 — version 403) → STOP token-unrecognized · 「다시 돌린 것이면 기대」 안내 · (고침 2 — BJ-17) 끝 줄 바로 앞 INFO now(LX8 <revoked-at> 출처 — 앞 실행이 거부 확인만 실패했을 때)' { $global:Ak['token'] = '(revoked)' } 'x1 revoke STOP token-unrecognized' -Left 1 -Want @('다시 돌린 것이면 기대') -Post { & $xPre; Check '끝 줄 바로 앞 줄 = INFO now=2026-12-10T05:00:00Z (client-clock)' (SEq (Prev-Line) 'INFO now=2026-12-10T05:00:00Z (client-clock)') "앞 줄 '$(Prev-Line)'" }
CaseX 'X-19c' '(고침 2 — BJ-17) 다시 돌림(version 403) + 문화권 th-TH → INFO now 글자 같음(InvariantCulture — 불기 2569 아님)' { $global:Ak['token'] = '(revoked)' } 'x1 revoke STOP token-unrecognized' -Left 1 -Culture 'th-TH' -Post { & $xPre; Check '끝 줄 바로 앞 줄 = INFO now=2026-12-10T05:00:00Z (client-clock)(불기 아님)' (SEq (Prev-Line) 'INFO now=2026-12-10T05:00:00Z (client-clock)') "앞 줄 '$(Prev-Line)'" }
CaseX 'X-19d' '(고침 3) 다시 돌림(version 403) + 모의 시계 Kind=Local(실물 Get-Date 꼴) → INFO now=<그 시각의 UTC> (client-clock)(첫 관문 식이 UTC 로 바꾼다 — 확인 2 탐침 X-Z1 꼴)' { $global:Ak['token'] = '(revoked)'; $global:Now = $XLocalNow } 'x1 revoke STOP token-unrecognized' -Left 1 -Post { & $xPre; $w = "INFO now=$XLocalUtc (client-clock)"; Check "끝 줄 바로 앞 줄 = $w(Local → UTC — 블록 시계 Kind=Local)" (SEq (Prev-Line) $w) "앞 줄 '$(Prev-Line)'" }
CaseX 'X-20' 'akadmin email 다름 → STOP akadmin-unexpected · 메일 값 출력 0' { $global:Ak['akadmin'][0]['email'] = 'root@example.com'; [void]$global:ExtraSecrets.Add('root@example.com') } 'x1 revoke STOP akadmin-unexpected' -Left 1 -Want @('email') -Post $xPre
CaseX 'X-20b' 'akadmin is_active false → STOP akadmin-unexpected' { $global:Ak['akadmin'][0]['is_active'] = $false } 'x1 revoke STOP akadmin-unexpected' -Left 1 -Want @('is_active') -Post $xPre
CaseX 'X-20c' 'akadmin type 다름(service_account) → STOP akadmin-unexpected' { $global:Ak['akadmin'][0]['type'] = 'service_account' } 'x1 revoke STOP akadmin-unexpected' -Left 1 -Want @('type') -Post $xPre
CaseX 'X-20d' 'akadmin 0명 → STOP akadmin-unexpected' { $global:Ak['akadmin'] = @() } 'x1 revoke STOP akadmin-unexpected' -Left 1 -Post $xPre
CaseX 'X-21' 'health 503(지속) → WAIT 1회 뒤 WAIT health(503)' { $global:Ak['health'].Enqueue('503'); $global:Ak['health'].Enqueue('503') } 'x1 revoke WAIT health(503)' -Left 1 -Post $xPre
CaseX 'X-21b' 'curl exit 7(지속) → WAIT port-forward-not-running' { $global:Ak['pfDown'] = -1 } 'x1 revoke WAIT port-forward-not-running' -Left 1 -Post $xPre
CaseX 'X-22' '정리 뒤 — LX9 뒤(kv v2 = {secret_key}) → FAIL kv-read(exit=1) · HTTP 0' { Seed-AkPurged } 'x1 revoke FAIL kv-read(exit=1)' -Left 1 -Post { Check 'curl 요청 0' ($global:CurlCalls.Count -eq 0) }
CaseX 'X-22b' 'kv bootstrap_token 꼴 아님(63자) → FAIL bootstrap-token-form(보내지 않음)' { Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok.Substring(0, 63); secret_key = $AkSk }) } 'x1 revoke FAIL bootstrap-token-form' -Left 1 -Post { Check 'curl 요청 0' ($global:CurlCalls.Count -eq 0) }
CaseX 'X-23' '포트 인자 꼴 아님 → FAIL arg(JT_AK_PF_PORT) · 클립보드 · Vault 0' { } 'x1 revoke FAIL arg(JT_AK_PF_PORT)' -Envs @{ JT_AK_PF_PORT = '9x'; JT_X1_MODE = 'revoke' } -Left 2 -NoVault -NoSecure -NoClipCheck -Post $xArgNo
CaseX 'X-24' 'curl 7.83(-w %header{} 없음) → STOP curl-version · HTTP 0' { $global:CurlVersion = 'curl 7.83.1 (Windows) libcurl/7.83.1 Schannel' } 'x1 revoke STOP curl-version' -Left 2 -NoVault -NoSecure -NoClipCheck -Post { Check 'curl 요청 0' ($global:CurlCalls.Count -eq 0) }
CaseX 'X-24b' 'curl 7.84.0(경계) → 진행 · PASS' { $global:CurlVersion = 'curl 7.84.0 (Windows) libcurl/7.84.0 Schannel' } $X_PASS
CaseX 'X-25' 'version_current 다름(옛 판 2026.8.7) → FAIL · 정지점 · DELETE 0' { $global:Ak['version'] = '2026.8.7' } 'x1 revoke FAIL version_current 기대 2026.11.0 실제 2026.8.7' -Left 1 -Post $xPre
# (B2-3 변이 #23 — 첫 실행에서 살아남은 X 앞부분 판정 줄 · 같은 끝 줄로 떨어지는 갈래는 안내 줄(Want)로 가른다)
$xTokMsg = 'STOP token-unrecognized — Authentik 이 Vault 의 bootstrap 토큰을 알아보지 못한다'
$xPfMsg = 'WAIT port-forward 에 닿지 않는다(curl exit 7 — 이 요청은 보내지 못했다)'
CaseX 'X-M01' 'health GET curl 35 → FAIL health(curl-exit=35)(다시 보지 않는다)' { $global:Ak['health'].Enqueue('rc35') } 'x1 revoke FAIL health(curl-exit=35)' -Left 1 -Post $xPre
CaseX 'X-M02' 'health 500 → FAIL health 기대 200 실제 500' { $global:Ak['health'].Enqueue('500') } 'x1 revoke FAIL health 기대 200 실제 500' -Left 1 -Post $xPre
CaseX 'X-M03' 'version GET curl 7 → WAIT port-forward-not-running(port-forward 안내 줄 — 그 밖 갈래의 일반 안내가 아니다)' { $global:Ak['verSeq'].Enqueue('rc7') } 'x1 revoke WAIT port-forward-not-running' -Left 1 -Want @($xPfMsg) -Post $xPre
CaseX 'X-M04' 'akadmin GET 403 + Token invalid/expired → STOP token-unrecognized(토큰 안내 줄)' { $global:Ak['deny']['/api/v3/core/users/'] = 'tok' } 'x1 revoke STOP token-unrecognized' -Left 1 -Want @($xTokMsg) -Post $xPre
CaseX 'X-M05' 'akadmin GET 403 권한 문구 → FAIL permission · 정지점 · DELETE 0' { $global:Ak['deny']['/api/v3/core/users/'] = 'perm' } 'x1 revoke FAIL permission' -Left 1 -Post $xPre
CaseX 'X-M06' 'akadmin GET 이 돌려준 한 명의 username 이 akadmin 이 아니다(질의 거름이 어긋난 서버 — 방어 줄) → STOP akadmin-unexpected(항목 username)' { $global:Ak['akadminLoose'] = $true; $global:Ak['akadmin'][0]['username'] = 'akadmin-x' } 'x1 revoke STOP akadmin-unexpected' -Left 1 -Want @('username') -Post $xPre
CaseX 'X-M07' 'akadmin pk 가 양의 정수가 아니다(0) → STOP akadmin-unexpected(항목 pk)' { $global:Ak['akadmin'][0]['pk'] = 0 } 'x1 revoke STOP akadmin-unexpected' -Left 1 -Want @('pk') -Post $xPre
CaseX 'X-M08' '토큰 목록 GET 403 + Token invalid/expired → STOP token-unrecognized(토큰 안내 줄) · 정지점 0' { $global:Ak['deny']['/api/v3/core/tokens/'] = 'tok' } 'x1 revoke STOP token-unrecognized' -Left 1 -Want @($xTokMsg) -Post $xNoStop
CaseX 'X-M09' '토큰 목록 GET 403 권한 문구 → FAIL permission · 정지점 0' { $global:Ak['deny']['/api/v3/core/tokens/'] = 'perm' } 'x1 revoke FAIL permission' -Left 1 -Post $xNoStop
CaseX 'X-M10' '세션 목록 GET 403 + Token invalid/expired → STOP token-unrecognized(토큰 안내 줄) · 토큰 DELETE 0' { $global:Ak['deny']['/api/v3/core/authenticated_sessions/'] = 'tok' } 'x1 revoke STOP token-unrecognized' -Want @($xTokMsg) -Post $xNoDel
CaseX 'X-M11' '일괄 삭제 뒤 다시 본 세션 목록 GET 403 + Token invalid/expired → STOP token-unrecognized(토큰 안내 줄) · 토큰 DELETE 0' { $global:Ak['sess2Deny'] = 'tok' } 'x1 revoke STOP token-unrecognized' -Want @($xTokMsg) -Post $xNoDel
CaseX 'X-M12' '일괄 삭제 뒤 다시 본 세션 목록 pagination.count 꼴 아님 → FAIL sessions-count(unparsed) · 토큰 DELETE 0' { $global:Ak['sessBad2'] = $true } 'x1 revoke FAIL sessions-count(unparsed)' -Post $xNoDel
CaseX 'X-M13' 'akadmin GET curl 7 → WAIT port-forward-not-running(port-forward 안내 줄) · 정지점 · DELETE 0' { $global:Ak['failRc']['akadmin'] = 7 } 'x1 revoke WAIT port-forward-not-running' -Left 1 -Want @($xPfMsg) -Post $xPre
CaseX 'X-M14' '토큰 목록 GET curl 7 → WAIT port-forward-not-running(port-forward 안내 줄) · 정지점 0' { $global:Ak['failRc']['tokens'] = 7 } 'x1 revoke WAIT port-forward-not-running' -Left 1 -Want @($xPfMsg) -Post $xNoStop
CaseX 'X-M15' '세션 목록 GET curl 7 → WAIT port-forward-not-running(port-forward 안내 줄) · 토큰 DELETE 0' { $global:Ak['failRc']['sessions'] = 7 } 'x1 revoke WAIT port-forward-not-running' -Want @($xPfMsg) -Post $xNoDel
CaseX 'X-M16' '일괄 삭제 뒤 다시 본 세션 목록 GET curl 7 → WAIT port-forward-not-running(port-forward 안내 줄) · 토큰 DELETE 0' { $global:Ak['failRc']['sessions2'] = 7 } 'x1 revoke WAIT port-forward-not-running' -Want @($xPfMsg) -Post $xNoDel
CaseX 'X-27' '일괄 삭제 뒤 다시 본 세션 목록 GET 만 curl 28 → FAIL get(curl-exit=28) · 토큰 DELETE 0(다시 돌려도 된다 — 방어 갈래 · 사례는 블록 뒤에 더함)' { $global:Ak['failRc']['sessions2'] = 28 } 'x1 revoke FAIL get(curl-exit=28)' -Post { & $xNoDel; Check 'bulk_delete 1회 · 세션 목록 GET 2회' ([int]$global:Ak['bulkCalls'] -eq 1 -and [int]$global:Ak['sessCalls'] -eq 2) }
CaseX 'X-26' '응답 값 · 접두에 제어열(관리 토큰 identifier) → ? 로 바꿔 낸다(화면 제어 문자 0)' { [void]$global:Ak['tokens'].Add([ordered]@{ pk = '00000000-0000-4000-8000-00000000b005'; managed = $null; identifier = ('bad' + [char]27 + '-x-y'); intent = 'api'; user = 1; description = ''; expires = $null; expiring = $false }) } ('x1 revoke STOP tokens-unexpected(bad?-x:1)') -Left 1 -Post $xNoStop

# ---------------------------------------------------------------- X2(LX9 — 토큰 거부 확인 → purge → put -cas=<n> → 되읽기(rollback) → destroy → resume · SKIP · 설계 D7-7b · D7-8 X2 행 · B2-2)
function CaseX2 { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [hashtable]$Envs = $E_X2, [string[]]$Want = @(), [string[]]$NotWant = @(), [scriptblock]$Post = $null, [string[]]$Inputs = @($TOK, 'purge', 'destroy'), [int]$Left = 0, [switch]$NoVault, [switch]$NoSecure, [switch]$NoClipCheck)
  $cf = -not $NoClipCheck
  Run-Case -Id $Id -Desc $Desc -Block 'X2' -Group 'X2' -Setup { Seed-AkPresent; Ak-Revoked } -Setup2 $Setup -Inputs $Inputs -Envs $Envs -Allow $A_X2 -End $End -Want $Want -NotWant $NotWant -Post $Post -Post2 $x2Common -Left $Left -NoVault:$NoVault -NoSecure:$NoSecure -NoClipCheck:$NoClipCheck -ClipFirst:$cf }
function Kv-Ver { param([int]$k) $global:Kv[$KV_AK]['versions'][[string]$k] }
function Put-Keys { param($pc) try { @(([string]$pc.body | ConvertFrom-Json -AsHashtable).Keys) } catch { @('(not-json)') } }
# 모든 X2 사례: HTTP = 127.0.0.1 version GET 0–1회(자격 = Vault 의 bootstrap_token) · 쓰기(put · rollback · destroy)는 그 정지점 입력 뒤에만 · kv patch · metadata delete 0(위반) · 임시 파일 정리
$x2Common = {
  Check 'HTTP = 127.0.0.1 version GET 많아야 1회(토큰 거부 확인 — D7-1 · D7-7b)' ($global:CurlCalls.Count -le 1 -and @($global:CurlCalls | Where-Object { -not ($_.local -and (SEq $_.method 'GET') -and (SEq $_.path '/api/v3/admin/version/')) }).Count -eq 0)
  $reads = @($global:ReadLog | Where-Object { -not $_.secure } | ForEach-Object { [string]$_.value })
  $iP = Ev-First 'vault:put:'; $iD = Ev-First 'vault:destroy:'; $iB = Ev-First 'vault:rollback:'
  $rP = -1; $rD = -1; $rB = -1; $ri = -1
  for ($k = 0; $k -lt $global:Events.Count; $k++) { if (SEq $global:Events[$k] 'read:plain') { $ri++; $w = At $reads $ri; if ((SEq $w 'purge') -and $rP -lt 0) { $rP = $k }; if ((SEq $w 'destroy') -and $rD -lt 0) { $rD = $k }; if ((SEq $w 'rollback') -and $rB -lt 0) { $rB = $k } } }
  Check 'kv put 은 정지점 purge 뒤 · destroy 는 정지점 destroy 뒤 · rollback 은 정지점 rollback 뒤에만' (($iP -lt 0 -or ($rP -ge 0 -and $iP -gt $rP)) -and ($iD -lt 0 -or ($rD -ge 0 -and $iD -gt $rD)) -and ($iB -lt 0 -or ($rB -ge 0 -and $iB -gt $rB))) "put $iP/purge $rP · destroy $iD/$rD · rollback $iB/$rB"
  $ic = Ev-First 'curl:local:'
  Check '토큰 거부 확인 GET 은 정지점 purge 앞(쓰기 전 판정)' ($ic -lt 0 -or $rP -lt 0 -or $ic -lt $rP) "curl $ic · purge $rP"
  Check 'put 은 -cas ≥ 1(=0 아님 — 판 n 의 CAS · 값은 X2-01 · 01b 가 본다) · JSON stdin · 키 secret_key 하나' (@($global:PutCalls | Where-Object { -not ($_.cas -ge 1 -and $_.stdin -and (@(Put-Keys $_).Count -eq 1) -and (SEq (At (Put-Keys $_) 0) 'secret_key')) }).Count -eq 0)
  Check '임시 파일은 finally 에서 지운다(모의 기록)' ($global:TmpRemoved.Count -eq $global:TmpFiles.Count) "만듦 $($global:TmpFiles.Count) · 지움 $($global:TmpRemoved.Count)" }
$x2Good = {
  $p0 = @($global:PutCalls)
  Check 'put 1회 · -cas=1 · stdin · 본문 = {secret_key: 같은 값}' ($p0.Count -eq 1 -and $p0[0].cas -eq 1 -and $p0[0].stdin -and (SEq (([string]$p0[0].body | ConvertFrom-Json -AsHashtable)['secret_key']) $AkSk)) "put $($p0.Count)"
  Check 'destroy 1회 -versions=1 · rollback 0' ($global:DestroyCalls.Count -eq 1 -and (SEq $global:DestroyCalls[0].versions '1') -and $global:RollbackCalls.Count -eq 0)
  Check 'kv: 현재 v2 = {secret_key 같은 값} · v1 destroyed(데이터 0)' ([int]$global:Kv[$KV_AK]['current'] -eq 2 -and @((Kv-Ver 2)['data'].Keys).Count -eq 1 -and (SEq (Kv-Ver 2)['data']['secret_key'] $AkSk) -and (Kv-Ver 1)['destroyed'] -and $null -eq (Kv-Ver 1)['data'])
  $c0 = @($global:CurlCalls)
  Check '거부 확인 GET 1회 · Authorization = Vault 의 bootstrap_token(stdin)' ($c0.Count -eq 1 -and (SEq ([string]$c0[0].headers['Authorization']) ('Bearer ' + $AkTok)))
  $ct = [string](Kv-Ver 2)['created_time']
  Check "끝 줄 바로 앞 줄 = INFO put-at=<v2 created_time>($ct — V x purged 의 JT_V1_SINCE)" (SEq (Prev-Line) "INFO put-at=$ct") "앞 줄 '$(Prev-Line)'"
  $pp = @($global:Prompts | Where-Object { ([string]$_).Contains('purge 입력 후') })
  Check '정지점 purge 안내 = 「LX8 psql 이 t · 0 · 0 … 본 뒤에만」(D7-8 X2 · (r5c — UJ-1) · (고침 2 — BJ-16) bootstrap_tokens 셋째 값)' ($pp.Count -eq 1 -and ([string]$pp[0]).Contains('LX8 psql') -and ([string]$pp[0]).Contains('t · 0 · 0') -and ([string]$pp[0]).Contains('본 뒤에만'))
  Check '정지점 앞 안내 줄 = 「LX8 psql 이 t · 0 · 0(changed_after_revoke · akadmin_sessions · bootstrap_tokens)」 · 「bootstrap_tokens ≥ 1 이면 멈추고 사용자」(고침 2 — BJ-16)' (([string]$global:LastText).Contains('LX8 psql 이 t · 0 · 0(changed_after_revoke · akadmin_sessions · bootstrap_tokens)') -and ([string]$global:LastText).Contains('bootstrap_tokens ≥ 1 이면 멈추고 사용자')) }
CaseX2 'X2-01' '정상: v1 세 키 → 토큰 거부 확인 version 403 Token invalid/expired(C5-11) → purge → put -cas=1(secret_key 하나 · 같은 값) → 되읽기 v2 → destroy → -versions=1 → v1 destroyed · v2 살아 있음 → PASS' { } $X2_PASS -Post $x2Good
CaseX2 'X2-01b' 'v3(옛 v1 · v2 세 키 살아 있음) → put -cas=3 → destroy -versions=1,2,3 → v4 · destroyed=1-3' { Seed-AkPresent 3; $three = [ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok; secret_key = $AkSk }; foreach ($k in 1, 2) { $global:Kv[$KV_AK]['versions'][[string]$k] = @{ data = $three; deletion_time = ''; destroyed = $false; created_time = '2026-12-01T00:00:00Z' } } } 'x2=PASS kv/platform/authentik v4 keys=secret_key readback=match destroyed=1-3' -Post { Check 'put -cas=3 · destroy -versions=1,2,3' ($global:PutCalls.Count -eq 1 -and $global:PutCalls[0].cas -eq 3 -and $global:DestroyCalls.Count -eq 1 -and (SEq $global:DestroyCalls[0].versions '1,2,3')) "$(if ($global:DestroyCalls.Count) { $global:DestroyCalls[0].versions })" }
CaseX2 'X2-01c' 'v2 세 키 · v1 이미 destroyed → put -cas=2 → destroy -versions=2(지울 목록 = destroyed 가 아닌 옛 판) → v3 · destroyed=1-2' { Seed-AkPresent 2; $global:Kv[$KV_AK]['versions']['1'] = @{ data = $null; deletion_time = ''; destroyed = $true; created_time = '2026-12-01T00:00:00Z' } } 'x2=PASS kv/platform/authentik v3 keys=secret_key readback=match destroyed=1-2' -Post { Check 'destroy -versions=2' ($global:DestroyCalls.Count -eq 1 -and (SEq $global:DestroyCalls[0].versions '2')) }
$x2NoWrite = { Check '쓰기 0(put · destroy · rollback 0)' ($global:PutCalls.Count -eq 0 -and $global:DestroyCalls.Count -eq 0 -and $global:RollbackCalls.Count -eq 0) }
CaseX2 'X2-02' '이미 정리됨(v2 = {secret_key} · v1 destroyed) → x2=SKIP purged · 쓰기 0 · HTTP 0 · 정지점 0(다시 돌려도 된다)' { Seed-AkPurged } 'x2=SKIP purged' -Inputs @($TOK) -Post { & $x2NoWrite; Check 'HTTP 0 · 가린 단어 입력 0' ($global:CurlCalls.Count -eq 0 -and @($global:ReadLog | Where-Object { -not $_.secure }).Count -eq 0) }
CaseX2 'X2-03' 'resume(v2 = {secret_key} · v1 세 키 살아 있음 · 같은 secret_key) → 옛 판 해시 대조 → 정지점 destroy → -versions=1 → PASS v2 · put 0 · HTTP 0' { Seed-AkPurged -Alive @(1) } $X2_PASS -Inputs @($TOK, 'destroy') -Want @('INFO resume') -Post { Check 'put 0 · kv get -version=1 1회 · destroy -versions=1 · HTTP 0' ($global:PutCalls.Count -eq 0 -and (Calls "get-version 1 $KV_AK") -eq 1 -and $global:DestroyCalls.Count -eq 1 -and (SEq $global:DestroyCalls[0].versions '1') -and $global:CurlCalls.Count -eq 0); $ct = [string](Kv-Ver 2)['created_time']; Check '앞 줄 = INFO put-at=<지금 판 created_time>' (SEq (Prev-Line) "INFO put-at=$ct") "앞 줄 '$(Prev-Line)'" }
$x2Div = { & $x2NoWrite; Check '옛 판 v1 은 그대로(destroy 0 — 원래 값을 영구히 잃지 않게)' (-not (Kv-Ver 1)['destroyed']) }
CaseX2 'X2-03b' 'resume + 옛 판 secret_key 해시 다름 → STOP secret-key-diverged(version=1) · destroy 0' { Seed-AkPurged -Alive @(1); $v1 = Kv-Ver 1; $v1['data'] = [ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok; secret_key = (MockStr 'other-sk' 80 -Std) } } 'x2=STOP secret-key-diverged(version=1)' -Inputs @($TOK) -Post $x2Div
CaseX2 'X2-03c' 'resume + 옛 판 v1 soft delete 만(값을 읽을 수 없다) → STOP secret-key-diverged(version=1)' { Seed-AkPurged -SoftDel @(1) } 'x2=STOP secret-key-diverged(version=1)' -Inputs @($TOK) -Post $x2Div
CaseX2 'X2-03d' 'resume + 옛 판 v1 에 secret_key 없음 → STOP secret-key-diverged(version=1)' { Seed-AkPurged -Alive @(1); $v1 = Kv-Ver 1; $v1['data'] = [ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok } } 'x2=STOP secret-key-diverged(version=1)' -Inputs @($TOK) -Post $x2Div
CaseX2 'X2-03e' 'resume(v3 = {secret_key} · v1 destroyed · v2 세 키 살아 있음) → destroy -versions=2 → PASS v3 · destroyed=1-2' { Seed-AkPurged 3 -Alive @(2) } 'x2=PASS kv/platform/authentik v3 keys=secret_key readback=match destroyed=1-2' -Inputs @($TOK, 'destroy') -Post { Check 'destroy -versions=2 · put 0' ($global:PutCalls.Count -eq 0 -and $global:DestroyCalls.Count -eq 1 -and (SEq $global:DestroyCalls[0].versions '2')) }
CaseX2 'X2-04' '키 셋 다름({secret_key, bootstrap_token}) → STOP present-unexpected · 쓰기 0 · HTTP 0' { Seed-Kv $KV_AK ([ordered]@{ bootstrap_token = $AkTok; secret_key = $AkSk }) } 'x2=STOP present-unexpected' -Inputs @($TOK) -Post { & $x2NoWrite; Check 'HTTP 0' ($global:CurlCalls.Count -eq 0) }
CaseX2 'X2-04b' 'v1 = {secret_key} 뿐(옛 판 없음 — X2 가 만드는 꼴이 아니다) → STOP present-unexpected' { Seed-Kv $KV_AK ([ordered]@{ secret_key = $AkSk }) } 'x2=STOP present-unexpected' -Inputs @($TOK) -Post $x2NoWrite
$x2Rb = { Check 'destroy 0 · 옛 판 v1 그대로' ($global:DestroyCalls.Count -eq 0 -and -not (Kv-Ver 1)['destroyed']) }
CaseX2 'X2-05' '되읽기 secret_key 해시 다름 → 정지점 rollback → kv rollback -version=1 1회 → v3 해시 = h0 → STOP secret-key-changed(rolled-back=v3) · destroy 0' { $global:F['tamper'] = 'sk' } 'x2=STOP secret-key-changed(rolled-back=v3)' -Inputs @($TOK, 'purge', 'rollback') -Want @('ESO', '5분') -Post { & $x2Rb; Check 'rollback 1회 -version=1 · 현재 v3 = v1 데이터(secret_key 같은 값)' ($global:RollbackCalls.Count -eq 1 -and $global:RollbackCalls[0].version -eq 1 -and [int]$global:Kv[$KV_AK]['current'] -eq 3 -and (SEq (Kv-Ver 3)['data']['secret_key'] $AkSk)) }
CaseX2 'X2-05b' '되읽기 해시 다름 + 정지점 다른 말 → STOP secret-key-changed(not-rolled-back) · rollback 0' { $global:F['tamper'] = 'sk' } 'x2=STOP secret-key-changed(not-rolled-back)' -Inputs @($TOK, 'purge', 'Rollback') -Post { & $x2Rb; Check 'rollback 0' ($global:RollbackCalls.Count -eq 0) }
CaseX2 'X2-05c' 'rollback 비 0 → STOP secret-key-changed(rollback-failed)' { $global:F['tamper'] = 'sk'; $global:F['rollback'] = 'fail' } 'x2=STOP secret-key-changed(rollback-failed)' -Inputs @($TOK, 'purge', 'rollback') -Post $x2Rb
CaseX2 'X2-05d' 'rollback 뒤 되읽기 해시 어긋남 → STOP secret-key-changed(rollback-failed)' { $global:F['tamper'] = 'sk'; $global:F['rollback'] = 'tamper' } 'x2=STOP secret-key-changed(rollback-failed)' -Inputs @($TOK, 'purge', 'rollback') -Post $x2Rb
CaseX2 'X2-06' 'put 비 0 + 그대로 v1 → FAIL put-rejected(not-written)(다시 돌려도 된다) · put 1회(재시도 0)' { $global:F['put'] = 'fail' } 'x2=FAIL put-rejected(not-written)' -Inputs @($TOK, 'purge') -Post { Check 'put 1회 · destroy 0 · 현재 v1' ($global:PutCalls.Count -eq 1 -and $global:DestroyCalls.Count -eq 0 -and [int]$global:Kv[$KV_AK]['current'] -eq 1) }
CaseX2 'X2-07' 'put 비 0 + v2 일치(응답 유실) → PASS (response-lost — readback)' { $global:F['put'] = 'lost' } "$X2_PASS (response-lost — readback)" -Post { Check 'put 1회(재시도 0)' ($global:PutCalls.Count -eq 1) }
CaseX2 'X2-07b' 'put 비 0 + v2 가 다른 기록(값 다름) → STOP unconfirmed · destroy 0' { $global:F['put'] = 'raceSilent' } 'x2=STOP unconfirmed' -Inputs @($TOK, 'purge') -Post { Check 'destroy 0 · rollback 0' ($global:DestroyCalls.Count -eq 0 -and $global:RollbackCalls.Count -eq 0) }
CaseX2 'X2-07c' 'CAS 오류(사이에 누가 v2 를 썼다) → STOP unconfirmed · destroy 0' { $global:F['put'] = 'cas' } 'x2=STOP unconfirmed' -Inputs @($TOK, 'purge') -Post { Check 'destroy 0' ($global:DestroyCalls.Count -eq 0) }
CaseX2 'X2-08' '정지점 destroy 오타 → STOP aborted(destroy) · destroy 0 · v2 남음(다시 돌리면 resume)' { } 'x2=STOP aborted(destroy)' -Inputs @($TOK, 'purge', 'Destroy') -Post { Check 'destroy 0 · 현재 v2 = {secret_key} · v1 그대로' ($global:DestroyCalls.Count -eq 0 -and [int]$global:Kv[$KV_AK]['current'] -eq 2 -and -not (Kv-Ver 1)['destroyed']) }
CaseX2 'X2-09' 'destroy 뒤 metadata 어긋남(지워지지 않음 · 종료 0) → FAIL readback(destroy)' { $global:F['destroy'] = 'noop' } 'x2=FAIL readback(destroy)'
CaseX2 'X2-09b' 'destroy 비 0 이지만 지워짐(응답 유실) → 되읽기로 판정 · PASS' { $global:F['destroy'] = 'lost' } $X2_PASS -Want @('INFO destroy exit=2')
CaseX2 'X2-09c' 'destroy 비 0 · 지워지지 않음 → FAIL readback(destroy)' { $global:F['destroy'] = 'fail' } 'x2=FAIL readback(destroy)'
CaseX2 'X2-10' '세 키 + 토큰 version GET 200(토큰이 아직 산다) → STOP revoke-first(LX6 먼저) · 쓰기 0 · 정지점 0' { $global:Ak['token'] = $AkTok } 'x2=STOP revoke-first' -Inputs @($TOK) -Want @('LX6') -Post { & $x2NoWrite; Check '가린 단어 입력 0' (@($global:ReadLog | Where-Object { -not $_.secure }).Count -eq 0) }
CaseX2 'X2-11' '403 권한 문구 → FAIL revoke-check(403) · 본문 출력 0 · 쓰기 0' { $global:Ak['badTok'] = 'perm' } 'x2=FAIL revoke-check(403)' -Inputs @($TOK) -NotWant @($PERM) -Post $x2NoWrite
CaseX2 'X2-11b' '403 detail 대소문자만 다름 → FAIL revoke-check(403)(Ordinal)' { $global:Ak['badTok'] = 'case' } 'x2=FAIL revoke-check(403)' -Inputs @($TOK) -Post $x2NoWrite
CaseX2 'X2-11c' '403 detail + U+FEFF → FAIL revoke-check(403)' { $global:Ak['badTok'] = 'feff' } 'x2=FAIL revoke-check(403)' -Inputs @($TOK) -Post $x2NoWrite
CaseX2 'X2-11d' '401 → FAIL revoke-check(401)' { $global:Ak['badTok'] = '401' } 'x2=FAIL revoke-check(401)' -Inputs @($TOK) -Post $x2NoWrite
CaseX2 'X2-12' 'curl 7(port-forward 없음) → WAIT port-forward-not-running · 쓰기 0' { $global:Ak['pfDown'] = -1 } 'x2=WAIT port-forward-not-running' -Inputs @($TOK) -Post $x2NoWrite
CaseX2 'X2-12b' 'curl 28 → FAIL revoke-check(curl-exit=28) · 쓰기 0' { $global:Ak['verSeq'].Enqueue('rc28') } 'x2=FAIL revoke-check(curl-exit=28)' -Inputs @($TOK) -Post $x2NoWrite
CaseX2 'X2-13' '정지점 destroy 를 기다리는 사이 누가 v3 를 썼다 → 지우기 직전 재판정 STOP changed-before-destroy · destroy 0' { $global:F['hook']['destroy'] = { Race-Write $KV_AK } } 'x2=STOP changed-before-destroy' -Post { Check 'destroy 0 · 현재 v3' ($global:DestroyCalls.Count -eq 0 -and [int]$global:Kv[$KV_AK]['current'] -eq 3) }
CaseX2 'X2-13b' '그 사이 누가 v1 을 destroy 했다(지울 목록이 바뀜) → STOP changed-before-destroy · destroy 0' { $global:F['hook']['destroy'] = { $v1 = Kv-Ver 1; $v1['destroyed'] = $true; $v1['data'] = $null } } 'x2=STOP changed-before-destroy' -Post { Check 'destroy 0' ($global:DestroyCalls.Count -eq 0) }
CaseX2 'X2-14' '정지점 purge 오타 → STOP aborted(purge) · 쓰기 0' { } 'x2=STOP aborted(purge)' -Inputs @($TOK, 'Purge') -Post $x2NoWrite
CaseX2 'X2-15' '포트 인자 꼴 아님 → FAIL arg(JT_AK_PF_PORT) · 클립보드 · Vault 0' { } 'x2=FAIL arg(JT_AK_PF_PORT)' -Envs @{ JT_AK_PF_PORT = '0' } -Left 3 -NoVault -NoSecure -NoClipCheck -Post { Check '클립보드 점검 · Vault · HTTP 0' ((Ev-First 'reg:clip:') -lt 0 -and (Ev-First 'vault:') -lt 0 -and $global:CurlCalls.Count -eq 0) }
CaseX2 'X2-16' '경로 없음 → STOP absent-unexpected(정리 뒤에도 secret_key 는 남아야 한다)' { [void]$global:Kv.Remove($KV_AK) } 'x2=STOP absent-unexpected' -Inputs @($TOK) -Post $x2NoWrite
CaseX2 'X2-16b' '현재 판 삭제 예약(dead) → STOP dead(version=1)' { $v1 = Kv-Ver 1; $v1['deletion_time'] = '2026-12-09T00:00:00Z' } 'x2=STOP dead(version=1)' -Inputs @($TOK) -Post $x2NoWrite
CaseX2 'X2-16c' 'metadata 403 → STOP read-error(metadata)' { $global:F['metaErr'][$KV_AK] = $true } 'x2=STOP read-error(metadata)' -Inputs @($TOK) -Post $x2NoWrite
CaseX2 'X2-17' 'kv bootstrap_token 꼴 아님(63자) → FAIL bootstrap-token-form · HTTP 0 · 쓰기 0' { Seed-Kv $KV_AK ([ordered]@{ bootstrap_password = $AkPw; bootstrap_token = $AkTok.Substring(0, 63); secret_key = $AkSk }) } 'x2=FAIL bootstrap-token-form' -Inputs @($TOK) -Post { & $x2NoWrite; Check 'HTTP 0' ($global:CurlCalls.Count -eq 0) }
CaseX2 'X2-18' '되읽기 키 셋 다름(키 하나 더) → FAIL readback(keys) · destroy 0' { $global:F['tamper'] = 'extraKey' } 'x2=FAIL readback(keys)' -Inputs @($TOK, 'purge') -Post { Check 'destroy 0' ($global:DestroyCalls.Count -eq 0) }
CaseX2 'X2-19' 'put-at 꼴이 JT_V1_SINCE 꼴이 아님 → PASS 그대로 · 경고 줄' { $global:F['ctime'] = 'not-a-time' } $X2_PASS -Want @('put-at 꼴')
CaseX2 'X2-20' 'put 뒤 되읽기 kv get 실패 → STOP readback-unread(기록 여부 미확인 · destroy 0 — 방어 갈래 · 사례는 블록 뒤에 더함)' { $global:F['hook']['purge'] = { $global:F['getErr'][$KV_AK] = $true } } 'x2=STOP readback-unread' -Inputs @($TOK, 'purge') -Post { Check 'put 1회 · destroy 0 · rollback 0' ($global:PutCalls.Count -eq 1 -and $global:DestroyCalls.Count -eq 0 -and $global:RollbackCalls.Count -eq 0) }
CaseX2 'X2-21' 'put 종료 0 인데 되읽기 지금 판이 v3(바로 뒤 다른 기록자) → STOP unconfirmed · destroy 0 · rollback 0(방어 갈래 · 사례는 블록 뒤에 더함)' { $global:F['tamper'] = 'raceAfter' } 'x2=STOP unconfirmed' -Inputs @($TOK, 'purge') -Post { Check 'destroy 0 · rollback 0 · 현재 v3' ($global:DestroyCalls.Count -eq 0 -and $global:RollbackCalls.Count -eq 0 -and [int]$global:Kv[$KV_AK]['current'] -eq 3) }
# (B2-3 변이 #23 — 첫 실행에서 살아남은 X2 판정 줄: 같은 끝 줄로 떨어지는 갈래는 안내 줄(Want)과 호출 수로 가른다)
CaseX2 'X2-M01' 'metadata 는 v1 인데 읽은 판이 v2(그 사이 판이 바뀜) → STOP read-error(kv-get) · 토큰 거부 확인 · 정지점 · 쓰기 0' { $global:F['getVerBump'] = $true } 'x2=STOP read-error(kv-get)' -Inputs @($TOK) -Post { Check 'put 0 · HTTP 0' ($global:PutCalls.Count -eq 0 -and $global:CurlCalls.Count -eq 0) }
CaseX2 'X2-M02' 'put 비 0 + 재판정 v3(쓴 뒤 다른 기록자 — 응답 유실 꼴 아님) → STOP unconfirmed(put 재판정 안내 줄) · 되읽기 · destroy 0' { $global:F['put'] = 'weird' } 'x2=STOP unconfirmed' -Inputs @($TOK, 'purge') -Want @('STOP put exit=2 · 재판정 live(current_version=3)') -Post { Check 'put 뒤 kv get 0(되읽기 전에 멈춤) · destroy 0' ((Calls "get $KV_AK") -eq 1 -and $global:DestroyCalls.Count -eq 0) "get $(Calls "get $KV_AK")" }
CaseX2 'X2-M03' 'rollback 비 0 → STOP secret-key-changed(rollback-failed) · rollback 실패 안내 줄 · rollback 뒤 되읽기 0' { $global:F['tamper'] = 'sk'; $global:F['rollback'] = 'fail' } 'x2=STOP secret-key-changed(rollback-failed)' -Inputs @($TOK, 'purge', 'rollback') -Want @('STOP rollback 실패(exit=2)') -Post $x2Rb
CaseX2 'X2-M04' '정리된 꼴(v2 = {secret_key}) + 옛 판 metadata 재조회 실패 → STOP read-error(metadata)(옛 판 안내 줄 · resume 0) · 쓰기 · destroy 0' { Seed-AkPurged; $global:F['metaErrAfter'] = 1 } 'x2=STOP read-error(metadata)' -Inputs @($TOK) -Want @('옛 판을 읽지 못했다') -NotWant @('INFO resume') -Post { Check 'put · destroy 0' ($global:PutCalls.Count -eq 0 -and $global:DestroyCalls.Count -eq 0) }
CaseX2 'X2-M05' '되읽기 뒤 지울 목록의 metadata 읽기 실패 → STOP read-error(metadata) · destroy 정지점 · destroy 0' { $global:F['metaErrAfter'] = 1 } 'x2=STOP read-error(metadata)' -Inputs @($TOK, 'purge') -Want @('metadata 를 읽지 못했다 · destroy 0') -Post { Check 'put 1 · destroy 0' ($global:PutCalls.Count -eq 1 -and $global:DestroyCalls.Count -eq 0) }
CaseX2 'X2-M06' '되읽기 뒤 지울 목록 재판정 직전 다른 기록자(v3) → STOP changed-before-destroy · destroy 정지점 · destroy 0' { $global:F['raceAtMeta'] = 2 } 'x2=STOP changed-before-destroy' -Inputs @($TOK, 'purge') -Post { Check 'put 1 · destroy 0 · 현재 v3' ($global:PutCalls.Count -eq 1 -and $global:DestroyCalls.Count -eq 0 -and [int]$global:Kv[$KV_AK]['current'] -eq 3) }

# ---------------------------------------------------------------- IP 바늘 표(V ip · ak-ip 분류 사례가 쓴다 — 빌드 4 에서 P judge 사례 46 을 지우고 표만 남겼다 · U-6 (가))
# 바이트 → IP 문자열(사설 · IPv6 바늘을 파일에 점 · 콜론 꼴로 두지 않는다 — BJ-5 ⑧)
function Ip-Of { param([int[]]$b) [System.Net.IPAddress]::new([byte[]]$b).ToString() }
function V6 { param([int[]]$head, [int[]]$tail) $b = [int[]]::new(16); for ($i = 0; $i -lt $head.Count; $i++) { $b[$i] = $head[$i] }; for ($i = 0; $i -lt $tail.Count; $i++) { $b[16 - $tail.Count + $i] = $tail[$i] }; Ip-Of $b }
$IP = [ordered]@{
  p10 = $IpPriv; p172lo = (Ip-Of @(172, 16, 0, 9)); p172hi = (Ip-Of @(172, 31, 255, 1)); pub172 = (Ip-Of @(172, 32, 0, 1)); p192 = (Ip-Of @(192, 168, 1, 20))
  p100lo = (Ip-Of @(100, 64, 0, 1)); p100hi = (Ip-Of @(100, 127, 255, 254)); pub100 = (Ip-Of @(100, 128, 0, 1)); p127 = (Ip-Of @(127, 9, 9, 9)); p169 = (Ip-Of @(169, 254, 3, 4))
  bcast = (Ip-Of @(255, 255, 255, 255)); v6fd = (V6 @(0xfd) @(1)); v6fc = (V6 @(0xfc, 1) @(9)); v6fe80 = (V6 @(0xfe, 0x80) @(5)); v6febf = (V6 @(0xfe, 0xbf) @(5)); v6fec0 = (V6 @(0xfe, 0xc0) @(5))
  v6lo = (V6 @() @(1)); v6map10 = (V6 @() @(0xff, 0xff, 10, 1, 2, 3)); v6doc = (V6 @(0x20, 0x01, 0x0d, 0xb8) @(1))
  # (B2-3) 축약 꼴 「10」(IPAddress.TryParse 는 점 없는 수도 마지막 옥텟 주소로 받는다 — 블록 $ipParse 의 엄격 꼴 검사가 unknown 으로 막는다 · 옛 PJ-24 를 V 에 다시)
  num10 = '10' }

# ---------------------------------------------------------------- P probe(측정 — 표식 GET 1회 + akadmin 실패 로그인 둘(둘째 XFF) · Vault 0 · 클립보드 0 · 끝 줄 정확 대조)
function CasePP { param([string]$Id, [string]$Desc, [scriptblock]$Setup, [string]$End, [string[]]$Inputs = @('probe'), [scriptblock]$Post = $null, [int]$Left = 0, [string[]]$Want = @(), [hashtable]$Envs = $E_PP)
  Run-Case -Id $Id -Desc $Desc -Block 'P' -Group 'PP' -Setup $Setup -Inputs $Inputs -Envs $Envs -Allow $A_PP -End $End -Want $Want -Post $Post -Left $Left -NoVault -NoSecure -NoClipCheck }
# 모의 RNG 의 n 번째 호출 바이트(T080HarnessRng 와 같은 파생 — 앞 64바이트까지) · 블록의 표식 꼴(62자 알파벳 · 바이트 mod 62) — 끝 줄을 실행 전에 정확히 안다
function Rng-Bytes { param([int]$call, [int]$n) $h = [System.Security.Cryptography.SHA512]::HashData($Utf8.GetBytes("T080-MOCK-RNG-$call#0")); [byte[]]($h[0..($n - 1)]) }
function Marker-Of { param([byte[]]$b) $al = (-join [char[]](65..90)) + (-join [char[]](97..122)) + (-join [char[]](48..57)); '/__t080-ip-' + (-join @($b | ForEach-Object { $al[[int]$_ % 62] })) }
$MK1 = Marker-Of (Rng-Bytes 1 12)
$SINCE_PROBE = ((NowOff).AddSeconds(-30)).UtcDateTime.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [Globalization.CultureInfo]::InvariantCulture)
$PP_DONE = "p1 probe DONE marker=$MK1 since=$SINCE_PROBE"
$ppGood = { param([int]$posts)
  $pub = @($global:CurlCalls | Where-Object { -not $_.local })
  Check '로컬 요청 0 · Authorization 0 · 표식 GET 1회(첫 요청)' (@($global:CurlCalls | Where-Object { $_.local }).Count -eq 0 -and @($pub | Where-Object { $_.headers.ContainsKey('Authorization') }).Count -eq 0 -and @($pub | Where-Object { $_.marker }).Count -eq 1 -and $pub.Count -gt 0 -and $pub[0].marker)
  $lg = @($global:Pub['logins'])
  $g = @([T080HarnessRng]::Given)
  Check 'RNG = 12(표식) · 24 · 24(틀린 비밀번호 둘 — 정지점 뒤)' ((@([T080HarnessRng]::Sizes) -join ',') -ceq '12,24,24') ((@([T080HarnessRng]::Sizes) -join ','))
  Check '실패 로그인 2회 · 비밀번호 = base64url(RNG 24바이트) · 서로 다름' ($lg.Count -eq 2 -and $g.Count -ge 3 -and (SEq $lg[0].pw (B64Url $g[1])) -and (SEq $lg[1].pw (B64Url $g[2])) -and -not (SEq $lg[0].pw $lg[1].pw))
  Check '첫째 XFF 없음 · 둘째 XFF = 198.51.100.23(RFC 5737)' ($lg.Count -eq 2 -and $null -eq $lg[0].xff -and (SEq $lg[1].xff $IpXff))
  $jars = @($global:Pub['reqs'] | ForEach-Object { $_.jar } | Select-Object -Unique)
  Check '시도마다 새 쿠키 jar(둘) · 첫째 jar 요청의 XFF 0 · 둘째 jar 요청은 전부 XFF' ($jars.Count -eq 2 -and @($global:Pub['reqs'] | Where-Object { (SEq $_.jar $jars[0]) -and $null -ne $_.xff }).Count -eq 0 -and @($global:Pub['reqs'] | Where-Object { (SEq $_.jar $jars[1]) -and -not (SEq $_.xff $IpXff) }).Count -eq 0)
  # (r5 — U-6 (가)) 실행기 요청 URL 마다 질의 표식 — 표식 GET 경로의 12자($MK1 — 모의 RNG 첫 호출) + 시도 번호(V ak-ip 가 찾는다)
  $m12 = $MK1.Substring(11)
  Check "실행기 요청마다 query=t080ip%3D<표식 12자><시도> — 시도 1 = …${m12}1 · 시도 2 = …${m12}2(D7-6 · C-30)" ($jars.Count -eq 2 -and @($global:Pub['reqs'] | Where-Object { (SEq $_.jar $jars[0]) -and -not (SEq $_.query ('query=t080ip%3D' + $m12 + '1')) }).Count -eq 0 -and @($global:Pub['reqs'] | Where-Object { (SEq $_.jar $jars[1]) -and -not (SEq $_.query ('query=t080ip%3D' + $m12 + '2')) }).Count -eq 0) (@($global:Pub['reqs'] | ForEach-Object { $_.query } | Select-Object -Unique) -join ' / ')
  Check "실행기 POST $posts 회(본문 = stdin --data-binary @- · argv 에 비밀번호 0 — 바늘은 공통 사후 조건)" (@($global:CurlCalls | Where-Object { SEq $_.method 'POST' }).Count -eq $posts)
  Check '임시 파일(본문 · jar 둘) 모두 finally 에서 지운다(모의 기록)' ($global:TmpFiles.Count -ge 3 -and $global:TmpRemoved.Count -eq $global:TmpFiles.Count) "만듦 $($global:TmpFiles.Count) · 지움 $($global:TmpRemoved.Count)" }
CasePP 'PP-01' '두 단계(식별 → 302 → 비밀번호) × 둘 → DONE(표식 · since 정확) · 둘째 = XFF' { } $PP_DONE -Post { & $ppGood 4 }
CasePP 'PP-02' '비밀번호 동봉 식별(password_fields true) → POST 하나씩 → DONE' { $global:Pub['flow'] = 'embedded' } $PP_DONE -Post { & $ppGood 2 }
CasePP 'PP-02b' '식별 뒤 200 xak-flow-redirect(to = 실행기) → 다시 GET → 비밀번호 → DONE' { $global:Pub['flow'] = 'two-step-json' } $PP_DONE -Post { & $ppGood 4 }
CasePP 'PP-03' '표식 GET 429 → WAIT rate-limited(남은 요청 0)' { $global:Pub['mode'] = '429' } 'p1 probe WAIT rate-limited' -Post { Check '공개 요청 1회 · 로그인 0' (@($global:CurlCalls | Where-Object { -not $_.local }).Count -eq 1 -and @($global:Pub['logins']).Count -eq 0) }
CasePP 'PP-03b' '실행기 첫 GET 429 → WAIT rate-limited(남은 요청 0)' { $global:Pub['modeSeq'].Enqueue('ok'); $global:Pub['modeSeq'].Enqueue('429') } 'p1 probe WAIT rate-limited' -Post { Check '공개 요청 2회 · 로그인 0' (@($global:CurlCalls | Where-Object { -not $_.local }).Count -eq 2 -and @($global:Pub['logins']).Count -eq 0) }
CasePP 'PP-04' 'cf-mitigated → STOP edge-blocked(남은 요청 0)' { $global:Pub['mode'] = 'cf-mitigated' } 'p1 probe STOP edge-blocked' -Post { Check '공개 요청 1회' (@($global:CurlCalls | Where-Object { -not $_.local }).Count -eq 1) }
CasePP 'PP-05' '비밀번호 · 쿠키 출력 0 · jar · 본문 임시 파일 삭제 · vault · 클립보드 0' { } $PP_DONE -Post { & $ppGood 4; Check '클립보드 사건 0(probe 는 클립보드에 닿지 않는다)' ((Ev-First 'clip:') -lt 0) }
CasePP 'PP-06' '52x → FAIL origin-52x(522)' { $global:Pub['mode'] = '52x' } 'p1 probe FAIL origin-52x(522)'
CasePP 'PP-07' '정지점 오타(Probe) → 요청 0 · RNG 0' { } 'p1 probe STOP aborted(probe)' -Inputs @('Probe') -Post { Check 'curl 0 · RNG 0' ($global:CurlCalls.Count -eq 0 -and [T080HarnessRng]::Calls -eq 0) }
CasePP 'PP-08' '모르는 component(ak-stage-authenticator-validate) → FAIL executor(component)(fail-closed)' { $global:Pub['flow'] = 'unknown' } 'p1 probe FAIL executor(component)' -Post { Check '로그인 0' (@($global:Pub['logins']).Count -eq 0) }
CasePP 'PP-09' '표식 GET 200(404 아님) → FAIL marker(200)' { $global:Pub['marker'] = '200' } 'p1 probe FAIL marker(200)' -Post { Check '공개 요청 1회' (@($global:CurlCalls | Where-Object { -not $_.local }).Count -eq 1) }
CasePP 'PP-10' '비밀번호 뒤 flow 가 끝남(xak-flow-redirect to /) → STOP executor(not-rejected)' { $global:Pub['flow'] = 'accepted' } 'p1 probe STOP executor(not-rejected)' -Post { Check '둘째 시도 0(로그인 1회에서 멈춤)' (@($global:Pub['logins']).Count -eq 1) }
CasePP 'PP-11' '실행기 POST 403(CSRF) → FAIL executor(403)' { $global:Pub['flow'] = 'csrf' } 'p1 probe FAIL executor(403)' -Post { Check '로그인 0' (@($global:Pub['logins']).Count -eq 0) }
CasePP 'PP-12' '비밀번호 뒤 ak-stage-access-denied → FAIL executor(access-denied)' { $global:Pub['flow'] = 'denied' } 'p1 probe FAIL executor(access-denied)'
CasePP 'PP-13' '식별 거부(uid 단계 오류 — login_failed 아님) → FAIL executor(uid-rejected)' { $global:Pub['flow'] = 'uid-rejected' } 'p1 probe FAIL executor(uid-rejected)' -Post { Check '로그인 0' (@($global:Pub['logins']).Count -eq 0) }
CasePP 'PP-14' 'G1(공개 경로 없음 — Traefik 404 만) → 표식 404 · 실행기 404 → FAIL executor(404)' { $global:Pub['phase'] = 'g1' } 'p1 probe FAIL executor(404)'
# (r5 — U-6 (가) · C-30) P = probe 만 — 실행기 질의 표식(V ak-ip 가 Authentik 요청 로그에서 찾는다) · judge 모드 없음
CasePP 'PP-15' '실행기 요청 URL 마다 query=t080ip%3D<표식 12자><시도> — 리다이렉트(200 xak-flow-redirect · 302)도 같은 질의를 잇는다 · 표식 GET 경로의 12자와 같은 값(D7-6)' { $global:Pub['flow'] = 'two-step-json' } $PP_DONE -Post { & $ppGood 4; Check '실행기 요청 = 시도마다 GET · POST · GET · POST(넷) · 모두 표식 질의' (@($global:Pub['reqs']).Count -eq 8 -and @($global:Pub['reqs'] | Where-Object { -not ([string]$_.query).StartsWith('query=t080ip%3D', [StringComparison]::Ordinal) }).Count -eq 0) "요청 $(@($global:Pub['reqs']).Count)" }
CasePP 'PP-16' 'JT_P1_MODE=judge(없앤 모드 — U-6 (가)) → FAIL arg(JT_P1_MODE) · 입력 · Vault · HTTP · 클립보드 0' { } 'p1 - FAIL arg(JT_P1_MODE)' -Envs @{ JT_P1_MODE = 'judge' } -Left 1 -Want @('U-6') -Post { Check 'curl 0 · 입력 0' ($global:CurlCalls.Count -eq 0 -and $global:ReadLog.Count -eq 0) }
CasePP 'PP-17' 'JT_P1_MODE 오타(Probe) → FAIL arg(JT_P1_MODE) · 아무것도 묻지 않음' { } 'p1 - FAIL arg(JT_P1_MODE)' -Envs @{ JT_P1_MODE = 'Probe' } -Left 1 -Post { Check 'curl 0 · 입력 0' ($global:CurlCalls.Count -eq 0 -and $global:ReadLog.Count -eq 0) }

# ---------------------------------------------------------------- V(에이전트 · agent-view · 쓰기 0 · 비밀 0 — 끝 줄 정확 대조 · BJ-5 ① ② ③ ④ ⑥)
#   KUBECONFIG = 하네스의 가짜 단일 파일(-Kc '' = 지운 채 · 다른 값 = 그 값) · 공통 사후 조건 $vCommon(port-forward 를 띄웠으면 끝나기 전에 Kill · 127.0.0.1 요청은 그 사이에만)
function CaseV { param([string]$Id, [string]$Desc, [string]$Mode, [scriptblock]$Setup, [string]$End, [hashtable]$Extra = @{}, [scriptblock]$Post = $null, [hashtable]$Allow = $null, [string]$Group = 'VG1', [switch]$NoJudge, [string]$Kc = $FakeKcFile, [string[]]$Want = @(), [string[]]$NotWant = @(), [string]$Culture = '')
  $e = EnvWith @{ JT_V1_MODE = $Mode } $Extra
  $s2 = $null
  if ($Kc) { $e['KUBECONFIG'] = $Kc } else { $s2 = { Clear-EnvVar 'KUBECONFIG' } }
  if ($null -eq $Allow) { $Allow = $A_V; if ((SEq $Mode 'g1') -or (SEq $Mode 'x')) { $Allow = $A_VG1 } elseif (SEq $Mode 'ip-probe') { $Allow = $A_VIP } }
  # (빌드 4 고침 — 리뷰 FB-8) -Culture: Run-Case 와 같은 손잡이(블록을 도는 동안만 현재 문화권을 바꾼다)
  Run-Case -Id $Id -Desc $Desc -Block 'V' -Group $Group -Setup $Setup -Setup2 $s2 -Envs $e -Allow $Allow -End $End -Want $Want -NotWant $NotWant -Post $Post -Post2 $vCommon -NoVault -NoSecure -NoClipCheck -Judge:(-not $NoJudge) -Culture $Culture }
$vCommon = {
  $is = Ev-First 'pf:start'; $ik = Ev-Last 'pf:kill'
  if ($is -ge 0 -and (@('ok', 'slow', 'never') -ccontains [string]$global:Kube['pf'])) { Check 'port-forward 를 띄웠으면 끝나기 전에 멈췄다(Kill — finally · BJ-5 ①)' ($ik -gt $is) "start $is · kill $ik" }
  $loc = @(); for ($i = 0; $i -lt $global:Events.Count; $i++) { if (([string]$global:Events[$i]).StartsWith('curl:local:', [StringComparison]::Ordinal)) { $loc += $i } }
  if ($loc.Count -gt 0) { Check '127.0.0.1 요청은 port-forward 시작 뒤 · 멈춤 전에만' ($is -ge 0 -and @($loc | Where-Object { $_ -lt $is -or ($ik -ge 0 -and $_ -gt $ik) }).Count -eq 0) }
  Check 'Start-Process 많아야 1회' ([int]$global:PfStarts -le 1)
  Check '임시 파일은 모두 finally 에서 지운다(모의 기록)' ($global:TmpRemoved.Count -eq $global:TmpFiles.Count) "만듦 $($global:TmpFiles.Count) · 지움 $($global:TmpRemoved.Count)" }
function KR { param([string]$key) , @($global:Kube['res'][$key]) }
function KLog { param([string]$key, [string[]]$lines) $global:Kube['logs'][$key] = $lines }
function KEv { param([string]$reason, [string]$msg) [ordered]@{ metadata = [ordered]@{ name = "ev-$reason"; namespace = 'identity' }; reason = $reason; message = $msg; type = 'Warning'; involvedObject = [ordered]@{ kind = 'Pod'; name = 'authentik-worker-5d8f7c9b4-x1y2z' } } }
$WK = 'identity|authentik-worker-5d8f7c9b4-x1y2z|worker'
$SK = 'identity|authentik-server-5d8f7c9b4-x1y2z|server'
# 로그 문구 = Authentik 2026.8.7 원문(core/setup/signals.py:26 · :33 · :41 · :46 · lifecycle/migrate.py:61 · :72 · :154 · blueprints/v1/tasks.py:136 · :142 · outposts/tasks.py:100) — structlog JSON 줄 꼴
#   (리뷰 B2R2-4) outposts/tasks.py:174 「Detected in-cluster Kubernetes Config」 는 작업 메시지(Task.info → TaskLog DB — tasks/models.py:157 · :203–218)라 kubectl logs 에 나오지 않는다 — 사례로 두지 않는다
function AkLine { param([string]$ev, [string]$lvl = 'info', [string]$extra = '') '{"event": "' + $ev + '", "level": "' + $lvl + '", "logger": "authentik.mock"' + $extra + ', "timestamp": "2026-12-10T04:40:00.000000"}' }
$L_START = AkLine 'Configuring authentik through bootstrap environment variables'
$L_WSTART = AkLine 'Starting authentik worker'
$g1Reads = @('kubectl:whoami', 'kubectl:get:argocd:applications', 'kubectl:get:identity:externalsecrets', 'kubectl:get:identity:deployments', 'kubectl:get:identity:replicasets', 'kubectl:get:identity:pods', 'kubectl:get:identity:events')
CaseV 'VG1-01' 'g1 정상 → PASS 9/9 · 게이트 · port-forward(Start-Process · 동적 포트) · Kill · 읽기만' 'g1' { } 'v1 g1 PASS 9/9' -Want @('INFO gate kubeconfig=single whoami=agent-view', 'INFO argo platform-authentik sync=Synced health=Healthy operation=Succeeded', 'INFO externalsecrets ready=4/4', 'INFO image server=pinned worker=pinned', 'INFO bootstrap=configured container=current', "INFO port-forward 127.0.0.1:$PF_PORT", 'INFO setup root=/if/flow/default-authentication-flow/ head=503', 'INFO health live=200 ready=200', 'INFO top ') -Post {
  foreach ($ev in $g1Reads) { Check "kubectl 읽기: $ev" ((Ev-First $ev) -ge 0) }
  Check 'port-forward 1회(Start-Process) · Kill 1회 · WaitForExit' ((Ev-Count 'pf:start') -eq 1 -and (Ev-Count 'pf:kill') -eq 1 -and (Ev-Count 'pf:wait') -ge 1)
  $lc = @($global:CurlCalls | Where-Object { $_.local } | ForEach-Object { "$($_.method) $($_.path)" })
  Check '127.0.0.1 요청 = GET / · HEAD /setup · GET live · GET ready(이 순서 · 자격 0)' ((SEq ($lc -join ' | ') 'GET / | HEAD /setup | GET /-/health/live/ | GET /-/health/ready/') -and @($global:CurlCalls | Where-Object { $_.headers.ContainsKey('Authorization') }).Count -eq 0) ($lc -join ' | ')
  Check 'top pod -n identity · top node 호출' ((Ev-First 'kubectl:top:pod:identity') -ge 0 -and (Ev-First 'kubectl:top:node:') -ge 0)
  Check '공개 호스트 요청 0(g1 은 port-forward 너머만)' (@($global:CurlCalls | Where-Object { -not $_.local }).Count -eq 0) }
CaseV 'VG1-02' 'Argo operation Running → WAIT argo-operation-running' 'g1' { (KR 'argocd|applications')[0]['status']['operationState']['phase'] = 'Running' } 'v1 g1 WAIT argo-operation-running'
CaseV 'VG1-02b' 'Argo operation Failed → FAIL argo-operation(Failed)' 'g1' { (KR 'argocd|applications')[0]['status']['operationState']['phase'] = 'Failed' } 'v1 g1 FAIL argo-operation(Failed)'
CaseV 'VG1-02c' 'Argo health Degraded → FAIL argo-health(Degraded)' 'g1' { (KR 'argocd|applications')[0]['status']['health']['status'] = 'Degraded' } 'v1 g1 FAIL argo-health(Degraded)'
CaseV 'VG1-02d' 'Argo sync OutOfSync(진행 중 operation 없음) → WAIT argo-sync(OutOfSync)' 'g1' { (KR 'argocd|applications')[0]['status']['sync']['status'] = 'OutOfSync' } 'v1 g1 WAIT argo-sync(OutOfSync)'
CaseV 'VG1-02e' 'Argo health Progressing → WAIT argo-health(Progressing)' 'g1' { (KR 'argocd|applications')[0]['status']['health']['status'] = 'Progressing' } 'v1 g1 WAIT argo-health(Progressing)'
CaseV 'VG1-03' 'worker Deployment Available=False → WAIT deployment-unavailable(authentik-worker)' 'g1' { (KR 'identity|deployments')[1]['status']['conditions'][0]['status'] = 'False' } 'v1 g1 WAIT deployment-unavailable(authentik-worker)'
CaseV 'VG1-03b' 'Progressing False · ProgressDeadlineExceeded(600 s) → FAIL deployment-progress-deadline(authentik-worker) — C-27' 'g1' { $c = (KR 'identity|deployments')[1]['status']['conditions']; $c[0]['status'] = 'False'; $c[1]['status'] = 'False'; $c[1]['reason'] = 'ProgressDeadlineExceeded' } 'v1 g1 FAIL deployment-progress-deadline(authentik-worker)'
CaseV 'VG1-04' 'ES authentik-secret-key Ready=False → FAIL es-not-ready(authentik-secret-key)' 'g1' { (KR 'identity|externalsecrets')[2]['status']['conditions'][0]['status'] = 'False' } 'v1 g1 FAIL es-not-ready(authentik-secret-key)'
CaseV 'VG1-04b' 'ES authentik-bootstrap 없음 → FAIL es-missing(authentik-bootstrap)' 'g1' { $global:Kube['res']['identity|externalsecrets'] = @((KR 'identity|externalsecrets') | Select-Object -First 3) } 'v1 g1 FAIL es-missing(authentik-bootstrap)'
CaseV 'VG1-05' 'port-forward 「pod is not running」 → WAIT port-forward-pod-not-running · 127.0.0.1 요청 0' 'g1' { $global:Kube['pf'] = 'pod-not-running' } 'v1 g1 WAIT port-forward-pod-not-running' -Post { Check '127.0.0.1 요청 0' (@($global:CurlCalls | Where-Object { $_.local }).Count -eq 0) }
CaseV 'VG1-05b' 'port-forward 줄이 늦게 나옴(폴링 3회 뒤) → PASS 9/9' 'g1' { $global:Kube['pf'] = 'slow'; $global:Kube['pfDelay'] = 3 } 'v1 g1 PASS 9/9'
CaseV 'VG1-05c' 'port-forward 줄이 끝내 없음 → FAIL port-forward(no-forwarding-line) · Kill' 'g1' { $global:Kube['pf'] = 'never' } 'v1 g1 FAIL port-forward(no-forwarding-line)' -Post { Check '127.0.0.1 요청 0 · 기다림 ≥ 10 s(모의 시계)' (@($global:CurlCalls | Where-Object { $_.local }).Count -eq 0 -and (@($global:SleepLog) | Measure-Object -Sum).Sum -ge 10000) }
CaseV 'VG1-05d' 'port-forward 가 다른 오류로 끝남(Forbidden) → FAIL port-forward(exit)' 'g1' { $global:Kube['pf'] = 'forbidden' } 'v1 g1 FAIL port-forward(exit)'
CaseV 'VG1-06' 'health ready 503(두 번) → WAIT health-ready(503)' 'g1' { foreach ($i in 1..4) { $global:Ak['health'].Enqueue('503') } } 'v1 g1 WAIT health-ready(503)'
CaseV 'VG1-06b' 'health ready 503 한 번(과도) → 다시 → PASS 9/9' 'g1' { $global:Ak['health'].Enqueue('503') } 'v1 g1 PASS 9/9'
CaseV 'VG1-07' 'GET / → /setup 두 번 → STOP oobe-open' 'g1' { $global:Ak['rootSeq'].Enqueue('/setup'); $global:Ak['rootSeq'].Enqueue('/setup') } 'v1 g1 STOP oobe-open'
CaseV 'VG1-07b' 'GET / → /setup 한 번(Setup 캐시) → 30 s 뒤 다시 → PASS 9/9' 'g1' { $global:Ak['rootSeq'].Enqueue('/setup') } 'v1 g1 PASS 9/9' -Post { Check '잠 ≥ 30 s' (@($global:SleepLog | Where-Object { [int]$_ -ge 30000 }).Count -ge 1) }
# HEAD /setup 를 정확히 두 번 · 그 사이 모의 잠 ≥ $minMs(QJ-3 다시 보기 — 2026.11.0 Setup 플래그는 프로세스 메모리 캐시 · admin/utils.py:8 · root/cache.py:25–30)
$headTwice = { param([int]$minMs)
  $ih = @(); for ($i = 0; $i -lt $global:Events.Count; $i++) { if (SEq $global:Events[$i] 'curl:local:HEAD:/setup') { $ih += $i } }
  $slept = 0; if ($ih.Count -eq 2) { for ($i = $ih[0] + 1; $i -lt $ih[1]; $i++) { $ev = [string]$global:Events[$i]; if ($ev.StartsWith('sleep:', [StringComparison]::Ordinal)) { $slept += [int]$ev.Substring(6) } } }
  Check "HEAD /setup 2회 · 그 사이 모의 잠 ≥ $minMs ms(QJ-3)" ($ih.Count -eq 2 -and $slept -ge $minMs) "HEAD $($ih.Count)회 · 사이 잠 $slept ms" }
CaseV 'VG1-08' 'HEAD /setup 200 → ≥ 20 s 뒤 다시 → 그래도 200 → STOP setup-open(core/setup/views.py:47–52 · QJ-3)' 'g1' { $global:Ak['setupCode'] = '200' } 'v1 g1 STOP setup-open' -Post { & $headTwice 20000 }
CaseV 'VG1-08b' 'HEAD /setup 200 한 번(Setup 캐시 — 거짓 200) → ≥ 20 s 뒤 다시 503 → PASS 9/9(QJ-3 · 사례 먼저)' 'g1' { $global:Ak['setupSeq'].Enqueue('200'); $global:Ak['setupSeq'].Enqueue('503') } 'v1 g1 PASS 9/9' -Want @('INFO setup root=/if/flow/default-authentication-flow/ head=503') -Post { & $headTwice 20000 }
CaseV 'VG1-08c' 'HEAD /setup 200 → 다시 404 → 둘째 응답으로 FAIL setup(404)(QJ-3)' 'g1' { $global:Ak['setupSeq'].Enqueue('200'); $global:Ak['setupSeq'].Enqueue('404') } 'v1 g1 FAIL setup(404)' -Post { & $headTwice 20000 }
CaseV 'VG1-08d' 'HEAD /setup 503(정상) → 다시 보기 0(HEAD 1회 · 20 s 잠 0)' 'g1' { } 'v1 g1 PASS 9/9' -Post { Check 'HEAD /setup 1회 · 20 s 잠 0' ((Ev-Count 'curl:local:HEAD:/setup') -eq 1 -and @($global:SleepLog | Where-Object { [int]$_ -eq 20000 }).Count -eq 0) }
CaseV 'VG1-09' 'worker imageID digest 가 기록값과 다름 → FAIL image-digest(worker)(BJ-5 ④)' 'g1' { (KR 'identity|pods')[1]['status']['containerStatuses'][0]['imageID'] = 'ghcr.io/goauthentik/server@sha256:' + ('0' * 64) } 'v1 g1 FAIL image-digest(worker)'
CaseV 'VG1-09b' 'server spec 이미지 digest 가 기록값과 다름 → FAIL image-digest(server)' 'g1' { (KR 'identity|pods')[0]['spec']['containers'][0]['image'] = "ghcr.io/goauthentik/server:$AK_VER@sha256:" + ('0' * 64) } 'v1 g1 FAIL image-digest(server)'
CaseV 'VG1-10' 'Instance is already setup 1(2026.11.0 문구 — core/setup/signals.py:39 · 8.7 의 "tenant" 필드 없음) → STOP oobe-preempted' 'g1' { KLog "$WK|cur" @($L_START, (AkLine 'Instance is already setup, skipping')) } 'v1 g1 STOP oobe-preempted'
CaseV 'VG1-11' 'Blueprint invalid → FAIL bootstrap-blueprint-invalid' 'g1' { KLog "$WK|cur" @($L_START, (AkLine 'Blueprint invalid' 'warning')) } 'v1 g1 FAIL bootstrap-blueprint-invalid'
CaseV 'VG1-12' 'Failed to apply bootstrap blueprint → FAIL bootstrap-apply-failed' 'g1' { KLog "$WK|cur" @($L_START, (AkLine 'Failed to apply bootstrap blueprint' 'warning')) } 'v1 g1 FAIL bootstrap-apply-failed'
CaseV 'VG1-13' '시작 줄 0 + worker Ready 전 → WAIT bootstrap-pending' 'g1' { KLog "$WK|cur" @($L_WSTART); (KR 'identity|pods')[1]['status']['conditions'][0]['status'] = 'False'; (KR 'identity|pods')[1]['status']['containerStatuses'][0]['ready'] = $false } 'v1 g1 WAIT bootstrap-pending'
CaseV 'VG1-14' '시작 줄 0 + Ready → FAIL bootstrap-not-started' 'g1' { KLog "$WK|cur" @($L_WSTART) } 'v1 g1 FAIL bootstrap-not-started'
CaseV 'VG1-15' 'restartCount 1 · --previous 에 시작 줄 0 · 지금 컨테이너에 있음 → 지금으로 판정 → PASS 9/9' 'g1' { (KR 'identity|pods')[1]['status']['containerStatuses'][0]['restartCount'] = 1; KLog "$WK|prev" @($L_WSTART) } 'v1 g1 PASS 9/9' -Want @('INFO bootstrap=configured container=current')
CaseV 'VG1-16' 'restartCount 1 → --previous 먼저 · 거기 시작 줄 → previous 로 판정 → PASS 9/9' 'g1' { (KR 'identity|pods')[1]['status']['containerStatuses'][0]['restartCount'] = 1; KLog "$WK|prev" @($L_START) } 'v1 g1 PASS 9/9' -Want @('INFO bootstrap=configured container=previous') -Post { Check 'logs --previous 호출' (@($global:Events | Where-Object { ([string]$_).StartsWith('kubectl:logs:identity:authentik-worker-5d8f7c9b4-x1y2z:worker:prev', [StringComparison]::Ordinal) }).Count -ge 1) }
CaseV 'VG1-16b' 'restartCount 1 · --previous 에 시작 줄 + Instance is already setup → STOP oobe-preempted(가장 이른 컨테이너)' 'g1' { (KR 'identity|pods')[1]['status']['containerStatuses'][0]['restartCount'] = 1; KLog "$WK|prev" @($L_START, (AkLine 'Instance is already setup, skipping')) } 'v1 g1 STOP oobe-preempted'
CaseV 'VG1-17' 'restartCount 2 → [env] first-container-log-unavailable → S0' 'g1' { (KR 'identity|pods')[1]['status']['containerStatuses'][0]['restartCount'] = 2 } '[env] first-container-log-unavailable → S0'
# (B2-3 변이 — 옛 mV08(재시작 2 → 3)이 VG1-17 에서 살아남았다: B2R2-5 뒤 --previous 못 읽음도 같은 [env] 라 끝 줄로는 가려지지 않는다) → --previous 에 시작 줄이 있어도(둘째 컨테이너) 읽지 않는다
CaseV 'VG1-M01' 'restartCount 2 · --previous(둘째 컨테이너)에 시작 줄 → --previous 를 읽지 않고 [env] first-container-log-unavailable → S0(첫 컨테이너가 아니다 — B2-3)' 'g1' { (KR 'identity|pods')[1]['status']['containerStatuses'][0]['restartCount'] = 2; KLog "$WK|prev" @($L_START) } '[env] first-container-log-unavailable → S0' -NotWant @('INFO bootstrap=configured') -Post { Check 'logs --previous 호출 0(restartCount ≥ 2 — 첫 컨테이너 로그가 아니다)' (@($global:Events | Where-Object { ([string]$_).StartsWith('kubectl:logs:identity:authentik-worker-5d8f7c9b4-x1y2z:worker:prev', [StringComparison]::Ordinal) }).Count -eq 0) }
CaseV 'VG1-18' 'ReplicaSet 리비전 2 → [env] first-pod-replaced → S0(새 파드의 Instance is already setup 이 STOP 이 아니다)' 'g1' { (KR 'identity|replicasets')[1]['metadata']['annotations']['deployment.kubernetes.io/revision'] = '2'; KLog "$WK|cur" @((AkLine 'Instance is already setup, skipping')) } '[env] first-pod-replaced → S0' -NotWant @('oobe-preempted')
CaseV 'VG1-19' 'migrate 시작 · permission denied → FAIL log-pattern(db-permission) · 패턴 수만 출력' 'g1' { KLog "$WK|cur" @($L_START, (AkLine 'applying django migrations'), (AkLine 'permission denied for schema public' 'error')) } 'v1 g1 FAIL log-pattern(db-permission)' -Want @('migrate-start=1', 'db-permission=1') -NotWant @('schema public')
CaseV 'VG1-19b' 'extension "…"(JSON 안 이스케이프 따옴표) → FAIL log-pattern(db-extension)' 'g1' { KLog "$WK|cur" @($L_START, (AkLine 'Failed to run migration' 'error' ', "exc": "psycopg.errors.FeatureNotSupported: extension \"pg_trgm\" is not available"')) } 'v1 g1 FAIL log-pattern(db-extension)'
CaseV 'VG1-19c' 'failed to parse blueprint → FAIL log-pattern(blueprint-error)' 'g1' { KLog "$WK|cur" @($L_START, (AkLine 'failed to parse blueprint' 'warning')) } 'v1 g1 FAIL log-pattern(blueprint-error)'
CaseV 'VG1-19d' 'certificate verify failed → FAIL log-pattern(tls)' 'g1' { KLog "$WK|cur" @($L_START, (AkLine 'connection failed: SSL error: certificate verify failed' 'error')) } 'v1 g1 FAIL log-pattern(tls)'
CaseV 'VG1-19e' 'Failed to get client status(outposts/tasks.py:100 LOGGER.warning — 서비스 연결이 있을 때만 · K8s 통합 꺼짐 계약) → FAIL log-pattern(kube-api)(B2R2-4)' 'g1' { KLog "$WK|cur" @($L_START, (AkLine 'Failed to get client status' 'warning' ', "exc": "ServiceConnectionInvalid(mock)"')) } 'v1 g1 FAIL log-pattern(kube-api)'
CaseV 'VG1-19f' 'server 로그 SSL error → FAIL log-pattern(tls)(server 도 본다)' 'g1' { KLog "$SK|cur" @((AkLine 'Starting authentik server'), (AkLine 'SSL error during handshake' 'error')) } 'v1 g1 FAIL log-pattern(tls)'
# (r5 — Q2′) 2026.11.0 새 패턴 base-url = core/setup/signals.py:16–20 · :63–67(Setup 뒤 base_url 이 비면 기동 거부 — ImproperlyConfigured) → FAIL log-pattern(base-url)
$L_BASEURL = AkLine 'Exception in post_startup receiver' 'error' ', "exc": "django.core.exceptions.ImproperlyConfigured: No base URL is configured. Set AUTHENTIK_WEB__BASE_URL to the URL under which authentik is reachable"'
CaseV 'VG1-19g' 'server 로그 No base URL is configured(2026.11.0 기동 거부) → FAIL log-pattern(base-url) · 수만 출력(Q2′)' 'g1' { KLog "$SK|cur" @((AkLine 'Starting authentik server'), $L_BASEURL) } 'v1 g1 FAIL log-pattern(base-url)' -Want @('base-url=1') -NotWant @('AUTHENTIK_WEB__BASE_URL')
CaseV 'VG1-19h' 'worker 로그 No base URL is configured → FAIL log-pattern(base-url)(worker 도 본다)' 'g1' { KLog "$WK|cur" @($L_START, $L_BASEURL) } 'v1 g1 FAIL log-pattern(base-url)' -Want @('base-url=1')
# (r5b — QJ-7′) Failed to disable PostgreSQL JIT(lifecycle/system_migrations/disable_jit.py:21–29 — 경고만 · 기동은 이어 간다) → 수만 · 끝 줄 바로 앞 INFO jit-disable-failed · 판정 바꿈 0
$L_JIT = AkLine 'Failed to disable PostgreSQL JIT, run this statement or set jit explicitly' 'warning' ', "statement": "ALTER ROLE \"authentik_owner\" IN DATABASE \"authentik\" SET jit = off", "exc": "MOCK-jit-error"'
$jitLast = { param([string]$want)
  $ls = @($global:LastText -split "`n" | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_.Length -gt 0 })
  Check "끝 줄 바로 앞 = $want(QJ-7′)" ($ls.Count -ge 2 -and (SEq $ls[$ls.Count - 2] $want)) $(if ($ls.Count -ge 2) { "실제 '$($ls[$ls.Count - 2])'" } else { '' }) }
CaseV 'VG1-J1' 'JIT 경고 server 1 · worker 1 → INFO jit-disable-failed server=1 worker=1(끝 줄 바로 앞) · 판정 · 끝 줄 그대로 PASS(QJ-7′)' 'g1' { KLog "$SK|cur" @((AkLine 'Starting authentik server'), $L_JIT); KLog "$WK|cur" @($L_START, $L_JIT) } 'v1 g1 PASS 9/9' -Post { & $jitLast 'INFO jit-disable-failed server=1 worker=1' }
CaseV 'VG1-J2' 'JIT 경고 0 → INFO jit-disable-failed server=0 worker=0(늘 낸다 · 끝 줄 바로 앞)' 'g1' { } 'v1 g1 PASS 9/9' -Post { & $jitLast 'INFO jit-disable-failed server=0 worker=0' }
CaseV 'VG1-J3' 'JIT 경고의 PG 오류가 permission denied 에 걸림 → FAIL log-pattern(db-permission) 그대로 + INFO jit-disable-failed 가 출처를 가린다(QJ-7′ · C5b-8)' 'g1' { KLog "$WK|cur" @($L_START, (AkLine 'Failed to disable PostgreSQL JIT, run this statement or set jit explicitly' 'warning' ', "exc": "permission denied to set parameter jit"')) } 'v1 g1 FAIL log-pattern(db-permission)' -Post { & $jitLast 'INFO jit-disable-failed server=0 worker=1' }
CaseV 'VG1-20' 'whoami 다름 → STOP not-agent-view(그 뒤 kubectl 0)' 'g1' { $global:Kube['whoami'] = 'system:serviceaccount:kube-system:other' } 'v1 g1 STOP not-agent-view' -NotWant @('kube-system:other') -Post { Check 'kubectl = whoami 1회뿐 · port-forward 0' ($global:KubeCalls.Count -eq 1 -and (Ev-First 'pf:start') -lt 0) }
CaseV 'VG1-20b' 'KUBECONFIG 가 경로 목록(구분자) → STOP kubeconfig-not-single(kubectl 0 — gate-2)' 'g1' { } 'v1 g1 STOP kubeconfig-not-single' -Kc ($FakeKcFile + [IO.Path]::PathSeparator + $FakeKcFile) -Post { Check 'kubectl 0' ($global:KubeCalls.Count -eq 0) }
CaseV 'VG1-20c' 'KUBECONFIG 파일 없음 → STOP kubeconfig-missing(kubectl 0)' 'g1' { } 'v1 g1 STOP kubeconfig-missing' -Kc $FakeKcMissing -Post { Check 'kubectl 0' ($global:KubeCalls.Count -eq 0) }
CaseV 'VG1-20d' 'KUBECONFIG 없음 → STOP kubeconfig-unset(kubectl 0)' 'g1' { } 'v1 g1 STOP kubeconfig-unset' -Kc '' -Post { Check 'kubectl 0' ($global:KubeCalls.Count -eq 0) }
CaseV 'VG1-20e' 'kubectl 첫 해석이 Application 아님(함수 · 별칭 가림) → STOP kubectl-not-application' 'g1' { $global:FakeSrc['kubectl'] = @{ type = 'Function'; src = '' } } 'v1 g1 STOP kubectl-not-application' -Post { Check 'kubectl 0' ($global:KubeCalls.Count -eq 0) }
CaseV 'VG1-20f' 'kubectl auth whoami 실패(exit 1) → STOP whoami-failed' 'g1' { $global:Kube['whoamiRc'] = 1 } 'v1 g1 STOP whoami-failed'
CaseV 'VG1-21' '로그 원문 출력 0(바늘 줄) · Secret · exec 0' 'g1' { [void]$global:ExtraSecrets.Add('MOCK-logline-secret-marker'); KLog "$WK|cur" @($L_START, (AkLine 'MOCK-logline-secret-marker')) } 'v1 g1 PASS 9/9'
CaseV 'VG1-22' 'violates PodSecurity 이벤트 → FAIL pod-security(1) · 다른 이벤트는 수만' 'g1' { $global:Kube['res']['identity|events'] = @((KEv 'FailedCreate' 'Error creating: pods "authentik-worker-x" is forbidden: violates PodSecurity "restricted:latest": allowPrivilegeEscalation != false'), (KEv 'Unhealthy' 'Startup probe failed: HTTP probe failed with statuscode: 503')) } 'v1 g1 FAIL pod-security(1)' -Want @('INFO events FailedMount=0 BackOff=0 Unhealthy=1 PodSecurity=1')
CaseV 'VG1-23' 'STOP 이 FAIL · WAIT 에 가려지지 않는다(Instance is already setup + ES Ready=False + health 503)' 'g1' { KLog "$WK|cur" @($L_START, (AkLine 'Instance is already setup, skipping')); (KR 'identity|externalsecrets')[1]['status']['conditions'][0]['status'] = 'False'; foreach ($i in 1..4) { $global:Ak['health'].Enqueue('503') } } 'v1 g1 STOP oobe-preempted' -Want @('FAIL es-not-ready(authentik-db-owner)', 'WAIT health-ready(503)')
CaseV 'VG1-24' 'WAIT 가 [env] 보다 앞(리비전 2 + health 503) → WAIT health-ready(503)' 'g1' { (KR 'identity|replicasets')[1]['metadata']['annotations']['deployment.kubernetes.io/revision'] = '2'; foreach ($i in 1..4) { $global:Ak['health'].Enqueue('503') } } 'v1 g1 WAIT health-ready(503)' -Want @('[env] first-pod-replaced')
CaseV 'VG1-25' 'worker 파드 2(롤아웃 중) → WAIT pods(worker=2)' 'g1' { $p = @((KR 'identity|pods')); $q = $p[1] | ConvertTo-Json -Depth 12 | ConvertFrom-Json -AsHashtable; $q['metadata']['name'] = 'authentik-worker-5d8f7c9b4-a9b8c'; $global:Kube['res']['identity|pods'] = @($p + @($q)) } 'v1 g1 WAIT pods(worker=2)'
CaseV 'VG1-26' 'FailedMount · BackOff · Unhealthy 이벤트는 수만(판정 아님) → PASS 9/9' 'g1' { $global:Kube['res']['identity|events'] = @((KEv 'FailedMount' 'MountVolume.SetUp failed for volume "pg-ca"'), (KEv 'BackOff' 'Back-off restarting failed container'), (KEv 'Unhealthy' 'Readiness probe failed'), (KEv 'Unhealthy' 'Startup probe failed')) } 'v1 g1 PASS 9/9' -Want @('INFO events FailedMount=1 BackOff=1 Unhealthy=2 PodSecurity=0')
# (빌드 4 고침 — 리뷰 FB-8) 문화권 th-TH(ICU 정렬 규칙에서 ' ' · '@' · '/' · ':' 는 무시 가능 문자 — 문자열 꼴 IndexOf = 0 · LastIndexOf = 길이 · pwsh 7.6.10 탐침):
#   블록 V 는 [char] 꼴(Ordinal)로 가른다 — g1 bootstrap 판정 줄 가르기와 g2 이미지 태그 판 읽기($tagVer)가 문화권과 무관하게 같은 끝 줄을 낸다
#   (문자열 꼴이면 g1 = 종류 '' 찾음 → FAIL internal(8/9) 로 보안 STOP 이 가려지고 · g2 = Substring 예외 → STOP error(g2))
CaseV 'VG1-C01' 'th-TH(ICU) + Instance is already setup → STOP oobe-preempted 그대로(판정 줄 가르기 [char] — FAIL internal(8/9) 로 가려지지 않는다 · FB-8)' 'g1' { KLog "$WK|cur" @($L_START, (AkLine 'Instance is already setup, skipping')) } 'v1 g1 STOP oobe-preempted' -Culture 'th-TH' -NotWant @('internal(')
$TraefikImg = { param([string]$v) (KR 'kube-system|pods')[0]['status']['containerStatuses'][0]['image'] = "rancher/mirrored-library-traefik:$v" }
$g2Ing = { $global:Kube['res']['identity|ingresses'] = @([ordered]@{ metadata = [ordered]@{ name = 'authentik'; namespace = 'identity' }; spec = [ordered]@{ ingressClassName = 'traefik'; rules = @([ordered]@{ host = $AK_HOST; http = [ordered]@{ paths = @([ordered]@{ path = '/'; pathType = 'Prefix'; backend = [ordered]@{ service = [ordered]@{ name = 'authentik-server'; port = [ordered]@{ name = 'http' } } } }) } }) } }) }
$g2Pub = { param([int]$n) Check "공개 요청 $n 회(자격 0)" (@($global:CurlCalls | Where-Object { -not $_.local }).Count -eq $n -and @($global:CurlCalls | Where-Object { $_.headers.ContainsKey('Authorization') }).Count -eq 0) }
CaseV 'VG2-01' 'g2 observedGeneration 다름 → WAIT traefik-rollout' 'g2' { & $g2Ing; (KR 'kube-system|deployments')[0]['status']['observedGeneration'] = 2 } 'v1 g2 WAIT traefik-rollout' -Group 'VG2'
CaseV 'VG2-02' 'updated < replicas → WAIT traefik-rollout' 'g2' { & $g2Ing; (KR 'kube-system|deployments')[0]['spec']['replicas'] = 2; (KR 'kube-system|deployments')[0]['status']['replicas'] = 2 } 'v1 g2 WAIT traefik-rollout' -Group 'VG2'
CaseV 'VG2-03' '실행 파드 3.7.17 → FAIL traefik-version(3.7.17)' 'g2' { & $g2Ing; & $TraefikImg '3.7.17' } 'v1 g2 FAIL traefik-version(3.7.17)' -Group 'VG2'
CaseV 'VG2-04' '3.7.18 · Ingress · 공개 GET 302(/flows/) · HEAD /setup 503 · live 200 → PASS 5/5' 'g2' { & $g2Ing } 'v1 g2 PASS 5/5' -Group 'VG2' -Want @('INFO gate traefik=PASS version=3.7.18 pods=1', 'INFO ingress authentik host=auth.joshuatech.dev', 'INFO public root=302(/flows/-/default/authentication/) setup=503 live=200 cf-cache-status=DYNAMIC') -Post { & $g2Pub 3 }
CaseV 'VG2-04b' 'v 접두 태그 v3.7.19 → PASS 5/5' 'g2' { & $g2Ing; & $TraefikImg 'v3.7.19' } 'v1 g2 PASS 5/5' -Group 'VG2'
CaseV 'VG2-04c' '3.8.0(부 판 올림) → PASS 5/5 · 3.10.1 도(숫자 비교)' 'g2' { & $g2Ing; & $TraefikImg '3.10.1' } 'v1 g2 PASS 5/5' -Group 'VG2'
CaseV 'VG2-05' 'selector 밖 파드 섞임(svclb-traefik · helm-install-traefik) → 판정에 들지 않음 → PASS 5/5' 'g2' { & $g2Ing; $p = @((KR 'kube-system|pods')); $p += [ordered]@{ metadata = [ordered]@{ name = 'svclb-traefik-abc12'; namespace = 'kube-system'; labels = [ordered]@{ app = 'svclb-traefik' } }; status = [ordered]@{ phase = 'Running'; containerStatuses = @([ordered]@{ name = 'lb'; image = 'rancher/klipper-lb:v0.4.13'; imageID = '' }) } }; $p += [ordered]@{ metadata = [ordered]@{ name = 'helm-install-traefik-xyz98'; namespace = 'kube-system'; labels = [ordered]@{ 'helmcharts.helm.cattle.io/chart' = 'traefik' } }; status = [ordered]@{ phase = 'Succeeded'; containerStatuses = @([ordered]@{ name = 'helm'; image = 'rancher/klipper-helm:v0.9.4'; imageID = '' }) } }; $global:Kube['res']['kube-system|pods'] = $p } 'v1 g2 PASS 5/5' -Group 'VG2' -Want @('pods=1')
CaseV 'VG2-06' '태그 없는 digest 이미지 → FAIL traefik-version(unparsed)' 'g2' { & $g2Ing; (KR 'kube-system|pods')[0]['status']['containerStatuses'][0]['image'] = 'rancher/mirrored-library-traefik@sha256:' + ('0' * 64) } 'v1 g2 FAIL traefik-version(unparsed)' -Group 'VG2'
CaseV 'VG2-07' 'deletionTimestamp 파드 → WAIT traefik-terminating' 'g2' { & $g2Ing; (KR 'kube-system|pods')[0]['metadata']['deletionTimestamp'] = '2026-12-10T04:59:00Z' } 'v1 g2 WAIT traefik-terminating' -Group 'VG2'
CaseV 'VG2-08' 'matchExpressions → FAIL traefik-selector(matchExpressions)' 'g2' { & $g2Ing; (KR 'kube-system|deployments')[0]['spec']['selector']['matchExpressions'] = @([ordered]@{ key = 'app'; operator = 'In'; values = @('traefik') }) } 'v1 g2 FAIL traefik-selector(matchExpressions)' -Group 'VG2'
CaseV 'VG2-09' 'Ingress 없음(G2 전 — L13 관문 부분) → 관문 줄 PASS · 끝 줄 WAIT ingress-absent · 공개 요청 0' 'g2' { } 'v1 g2 WAIT ingress-absent' -Group 'VG2' -Want @('INFO gate traefik=PASS version=3.7.18 pods=1') -Post { & $g2Pub 0 }
CaseV 'VG2-09b' 'Ingress host 다름 → FAIL ingress-host · 공개 요청 0' 'g2' { & $g2Ing; $global:Kube['res']['identity|ingresses'][0]['spec']['rules'][0]['host'] = 'other.joshuatech.dev' } 'v1 g2 FAIL ingress-host' -Group 'VG2' -Post { & $g2Pub 0 }
CaseV 'VG2-10' '공개 GET cf-mitigated → STOP edge-blocked(남은 공개 요청 0)' 'g2' { & $g2Ing; $global:Pub['mode'] = 'cf-mitigated' } 'v1 g2 STOP edge-blocked' -Group 'VG2' -Post { & $g2Pub 1 }
CaseV 'VG2-11' '공개 GET 429 → WAIT rate-limited' 'g2' { & $g2Ing; $global:Pub['mode'] = '429' } 'v1 g2 WAIT rate-limited' -Group 'VG2' -Post { & $g2Pub 1 }
CaseV 'VG2-12' '공개 GET 522 → FAIL origin-52x(522)' 'g2' { & $g2Ing; $global:Pub['mode'] = '52x' } 'v1 g2 FAIL origin-52x(522)' -Group 'VG2'
CaseV 'VG2-13' '공개 GET / → Location /setup → STOP oobe-open' 'g2' { & $g2Ing; $global:Pub['rootLoc'] = '/setup' } 'v1 g2 STOP oobe-open' -Group 'VG2'
CaseV 'VG2-14' '공개 HEAD /setup 200 → STOP setup-open' 'g2' { & $g2Ing; $global:Pub['setup'] = '200' } 'v1 g2 STOP setup-open' -Group 'VG2'
CaseV 'VG2-15' '공개 /-/health/live/ 503 → WAIT public-live(503)' 'g2' { & $g2Ing; $global:Pub['live'] = '503' } 'v1 g2 WAIT public-live(503)' -Group 'VG2'
CaseV 'VG2-16' 'selector 에 맞는 실행 파드 0 → FAIL traefik-pods(0)' 'g2' { & $g2Ing; $global:Kube['res']['kube-system|pods'] = @() } 'v1 g2 FAIL traefik-pods(0)' -Group 'VG2'
CaseV 'VG2-17' '공개 GET / Location 이 /if/ · /flows/ 밖 → FAIL public-root-location' 'g2' { & $g2Ing; $global:Pub['rootLoc'] = '/elsewhere/' } 'v1 g2 FAIL public-root-location' -Group 'VG2'
CaseV 'VG2-18' 'selector 파드가 containerStatuses 없음(Pending) → WAIT traefik-version(pending)(판 없이 PASS 0)' 'g2' { & $g2Ing; [void](KR 'kube-system|pods')[0]['status'].Remove('containerStatuses'); (KR 'kube-system|pods')[0]['status']['phase'] = 'Pending' } 'v1 g2 WAIT traefik-version(pending)' -Group 'VG2'
# (빌드 4 고침 — 리뷰 FB-8) th-TH 에서 관문 판 읽기($tagVer — '@' · '/' · ':' 를 [char] 꼴로 가른다) — 태그만 · 태그@digest 두 꼴
CaseV 'VG2-C01' 'th-TH(ICU) + 태그 이미지 3.7.18 → 관문 판 읽기 그대로 PASS 5/5($tagVer [char] — STOP error(g2) 아님 · FB-8)' 'g2' { & $g2Ing } 'v1 g2 PASS 5/5' -Group 'VG2' -Culture 'th-TH' -Want @('INFO gate traefik=PASS version=3.7.18 pods=1')
CaseV 'VG2-C02' 'th-TH(ICU) + 태그@digest 이미지(3.7.19@sha256:…) → @ 앞 태그로 판 읽기 PASS 5/5(FB-8)' 'g2' { & $g2Ing; (KR 'kube-system|pods')[0]['status']['containerStatuses'][0]['image'] = 'rancher/mirrored-library-traefik:3.7.19@sha256:' + ('0' * 64) } 'v1 g2 PASS 5/5' -Group 'VG2' -Culture 'th-TH' -Want @('INFO gate traefik=PASS version=3.7.19 pods=1')
$MARK = '/__t080-ip-' + 'abcDEF123xyz'
# Traefik 액세스 로그 JSON 한 줄(infra/bootstrap/traefik-config.yaml:185–196 — format json · statuscodes 400-599 · headers defaultmode drop · CF-Connecting-IP · CF-Ray · User-Agent keep):
#   헤더 키 = request_ + 이름 — 설정 꼴(request_CF-Connecting-IP)과 Go 정규형(request_Cf-Connecting-Ip) 둘 다 사례로 둔다(블록은 대소문자 무관 속성 조회 — 라이브 V ip 가 확인)
function Traefik-Line { param([string]$client, [string]$path, [string]$cfip = '', [string]$cfKey = 'request_CF-Connecting-IP', [string]$ua = 'Mozilla/5.0 (MOCK-agent)')
  $o = [ordered]@{ ClientAddr = ($client + ':54321'); ClientHost = $client; ClientPort = '54321'; DownstreamStatus = 404; RequestHost = $AK_HOST; RequestMethod = 'GET'; RequestPath = $path; RequestProtocol = 'HTTP/2.0'; 'request_User-Agent' = $ua; 'request_CF-Ray' = '8f00000000000000-ICN' }
  if ($cfip) { $o[$cfKey] = $cfip }
  ConvertTo-Json -InputObject $o -Compress }
$vipNoise = { foreach ($x in @($IpDoc, $IpXff, $IpPriv, 'sub=MOCK-sub-value', 'sid=MOCK-sid-value', 'MOCK-agent')) { [void]$global:ExtraSecrets.Add($x) }; return @((Traefik-Line $IpDoc '/session/check?sub=MOCK-sub-value&sid=MOCK-sid-value' $IpDoc)) }
$E_VIP = @{ JT_V1_MARKER = $MARK }
$vipRead = { Check 'GET 0 · 임시 파일 0(로그는 메모리로만) · logs deploy/traefik --since=15m' ($global:CurlCalls.Count -eq 0 -and $global:TmpFiles.Count -eq 0 -and (Ev-First 'kubectl:logs:kube-system:deploy/traefik::cur:since=15m') -ge 0) }
CaseV 'VIP-01' 'ip-probe: 표식 GET 정확히 1 · 표식 출력(정확) · 자격 헤더 0' 'ip-probe' { } "v1 ip-probe DONE marker=$MK1" -Group 'VIP' -NoJudge -Post { Check '표식 GET 1회 · 그 밖 공개 요청 0 · Authorization 0' (@($global:CurlCalls | Where-Object { -not $_.local }).Count -eq 1 -and @($global:CurlCalls | Where-Object { $_.marker }).Count -eq 1 -and @($global:CurlCalls | Where-Object { $_.headers.ContainsKey('Authorization') }).Count -eq 0) }
CaseV 'VIP-01b' 'ip-probe: G1(Traefik 404) → DONE' 'ip-probe' { $global:Pub['phase'] = 'g1' } "v1 ip-probe DONE marker=$MK1" -Group 'VIP' -NoJudge
CaseV 'VIP-02' 'ip-probe: cf-mitigated → STOP edge-blocked' 'ip-probe' { $global:Pub['mode'] = 'cf-mitigated' } 'v1 ip-probe STOP edge-blocked' -Group 'VIP' -NoJudge
CaseV 'VIP-03' 'ip-probe: 429 → WAIT rate-limited' 'ip-probe' { $global:Pub['mode'] = '429' } 'v1 ip-probe WAIT rate-limited' -Group 'VIP' -NoJudge
CaseV 'VIP-04' 'ip-probe: 522 → FAIL origin-52x(522)' 'ip-probe' { $global:Pub['mode'] = '52x' } 'v1 ip-probe FAIL origin-52x(522)' -Group 'VIP' -NoJudge
CaseV 'VIP-04b' 'ip-probe: 표식 302(4xx 아님 — 액세스 로그에 남지 않는다) → FAIL marker(302)' 'ip-probe' { $global:Pub['marker'] = '302' } 'v1 ip-probe FAIL marker(302)' -Group 'VIP' -NoJudge
CaseV 'VIP-05' 'ip: 표식 줄 1 → 사설 · request_CF-Connecting-IP(설정 꼴) 있음 · 값 · 질의 · UA 출력 0' 'ip' { $n = & $vipNoise; KLog 'kube-system|deploy/traefik' (@($n) + @((Traefik-Line $IpPriv $MARK $IpDoc))) } 'v1 ip marker-lines=1 clienthost=private cf-connecting-ip=present' -Extra $E_VIP -Group 'VIP' -Post $vipRead
CaseV 'VIP-05b' 'ip: 헤더 키 Go 정규형(request_Cf-Connecting-Ip) → present' 'ip' { $n = & $vipNoise; KLog 'kube-system|deploy/traefik' (@($n) + @((Traefik-Line $IpPriv $MARK $IpDoc 'request_Cf-Connecting-Ip'))) } 'v1 ip marker-lines=1 clienthost=private cf-connecting-ip=present' -Extra $E_VIP -Group 'VIP'
CaseV 'VIP-06' 'ip: 표식 줄 0 → WAIT(60 s) → 다시 0 → unknown' 'ip' { $n = & $vipNoise; KLog 'kube-system|deploy/traefik' @($n) } 'v1 ip marker-lines=0 clienthost=unknown cf-connecting-ip=unknown' -Extra $E_VIP -Group 'VIP' -Post { Check '잠 ≥ 60 s · 로그 2회' (@($global:SleepLog | Where-Object { [int]$_ -ge 60000 }).Count -ge 1 -and (Ev-Count 'kubectl:logs:kube-system:deploy/traefik') -eq 2) }
CaseV 'VIP-06b' 'ip: 0줄 → WAIT → 다시 1줄 → 분류' 'ip' { $n = & $vipNoise; $q = [System.Collections.Queue]::new(); $q.Enqueue(@($n)); $q.Enqueue(@($n) + @((Traefik-Line $IpDoc $MARK))); $global:Kube['logSeq']['kube-system|deploy/traefik'] = $q } 'v1 ip marker-lines=1 clienthost=public cf-connecting-ip=absent' -Extra $E_VIP -Group 'VIP'
CaseV 'VIP-07' 'ip: 표식 줄 2 → STOP marker-mixed(2)' 'ip' { KLog 'kube-system|deploy/traefik' @((Traefik-Line $IpPriv $MARK $IpDoc), (Traefik-Line $IpPriv $MARK $IpDoc)) } 'v1 ip STOP marker-mixed(2)' -Extra $E_VIP -Group 'VIP'
CaseV 'VIP-08' 'ip: 공인 ClientHost · CF-Connecting-IP 없음' 'ip' { $n = & $vipNoise; KLog 'kube-system|deploy/traefik' (@($n) + @((Traefik-Line $IpDoc $MARK))) } 'v1 ip marker-lines=1 clienthost=public cf-connecting-ip=absent' -Extra $E_VIP -Group 'VIP'
CaseV 'VIP-09' 'ip: JT_V1_MARKER 꼴 아님 → FAIL arg(JT_V1_MARKER) · kubectl 0' 'ip' { } 'v1 ip FAIL arg(JT_V1_MARKER)' -Extra @{ JT_V1_MARKER = '/__t080-ip-short' } -Group 'VIP' -Post { Check 'kubectl 0' ($global:KubeCalls.Count -eq 0) }
CaseV 'VIP-10' 'ip: 표식 줄이 JSON 아님 → unknown 둘(줄 수는 1)' 'ip' { KLog 'kube-system|deploy/traefik' @(('not json ' + $MARK)) } 'v1 ip marker-lines=1 clienthost=unknown cf-connecting-ip=unknown' -Extra $E_VIP -Group 'VIP'
# (B2-3 변이 #23 사양 G — 두 번째 Traefik 로그 읽기 실패 줄 · VAK-M01 꼴)
CaseV 'VIP-M01' 'ip: 처음 0줄 → WAIT(60 s) → 두 번째 Traefik 로그 읽기 실패 → FAIL logs(traefik)(두 번째 안내 줄 · 예외 0)' 'ip' { $n = & $vipNoise; $q = [System.Collections.Queue]::new(); $q.Enqueue(@($n)); $global:Kube['logSeq']['kube-system|deploy/traefik'] = $q; [void]$global:Kube['logs'].Remove('kube-system|deploy/traefik') } 'v1 ip FAIL logs(traefik)' -Extra $E_VIP -Group 'VIP' -Want @('FAIL Traefik 로그를 읽지 못했다(두 번째)')
CaseV 'VIP-11' 'ip: JT_V1_MODE 오타 → FAIL arg(JT_V1_MODE)' 'Ip' { } 'v1 - FAIL arg(JT_V1_MODE)' -Extra $E_VIP -Group 'VIP' -Post { Check 'kubectl · curl 0' ($global:KubeCalls.Count -eq 0 -and $global:CurlCalls.Count -eq 0) }
# ClientHost 분류 표(BJ-5 ⑧ — 바이트 · 정수 비교: RFC 1918 · 100.64/10 · 127/8 · 169.254/16 · IPv6 고유 로컬 · 링크 로컬 · 루프백 · IPv4 사상 · 네 바이트 255 = 판별 실패)
$vipTable = @(
  @('p10', 'private'), @('p172lo', 'private'), @('p172hi', 'private'), @('pub172', 'public'), @('p192', 'private'), @('p100lo', 'private'), @('p100hi', 'private'), @('pub100', 'public'),
  @('p127', 'private'), @('p169', 'private'), @('bcast', 'unknown'), @('v6fd', 'private'), @('v6fc', 'private'), @('v6fe80', 'private'), @('v6febf', 'private'), @('v6fec0', 'public'),
  @('v6lo', 'private'), @('v6map10', 'private'), @('v6doc', 'public'), @('num10', 'unknown'))
foreach ($row in $vipTable) {
  $val = [string]$IP[$row[0]]
  $sb = [scriptblock]::Create("`$v = '$val'; if (`$v.Length -ge 7) { [void]`$global:ExtraSecrets.Add(`$v) }; KLog 'kube-system|deploy/traefik' @((Traefik-Line `$v `$MARK))")
  CaseV "VIP-C-$($row[0])" "ip: ClientHost 분류 $($row[0]) → $($row[1])" 'ip' $sb "v1 ip marker-lines=1 clienthost=$($row[1]) cf-connecting-ip=absent" -Extra $E_VIP -Group 'VIP' }
# ---------------------------------------------------------------- 리뷰 B2R2 사례(조각 ⓓ 리뷰 — 초안 41 + 빌더 보탬 7 · 판정 이름 표의 끝 줄 · L13 관문 줄 · 결함 재현)
#   결함 재현(고치기 전 빨강): B2R2-1 = VG1-X20(+ 모든 g1 port-forward 사례 — ok 모드도 첫 폴링이 빈 파일) · B2R2-2 = VG1-X01 · X17 · X18 · X19 · X22 · B2R2-3 = VG2-X12 ·
#   B2R2-5 = VG1-X15 · X21. 나머지 = 지금 동작을 지키는 끝 줄 · 관문 줄 사례(리뷰 변이 rmP01–rmV23 이 원본 하네스에서 살았던 자리)
$lineCount = { param([string]$s) @($global:LastText -split "`n" | Where-Object { [string]::Equals(([string]$_).Trim(), $s, [StringComparison]::Ordinal) }).Count }
CaseV 'VG1-X01' 'ReplicaSet 목록 get 실패 → FAIL replicasets-get([env] first-pod-replaced 로 바꾸지 않는다 — B2R2-2)' 'g1' { $global:Kube['getFail'] = @('identity|replicasets') } 'v1 g1 FAIL replicasets-get' -NotWant @('first-pod-replaced')
CaseV 'VG1-X02' 'Application get 실패 → FAIL argo-get' 'g1' { $global:Kube['getFail'] = @('argocd|applications') } 'v1 g1 FAIL argo-get'
CaseV 'VG1-X03' 'ExternalSecret 목록 get 실패 → FAIL es-get' 'g1' { $global:Kube['getFail'] = @('identity|externalsecrets') } 'v1 g1 FAIL es-get'
CaseV 'VG1-X04' 'Deployment 목록 get 실패 → FAIL deployments-get' 'g1' { $global:Kube['getFail'] = @('identity|deployments') } 'v1 g1 FAIL deployments-get'
CaseV 'VG1-X05' 'server Deployment 없음 → FAIL deployment-missing(authentik-server)' 'g1' { $global:Kube['res']['identity|deployments'] = @((KR 'identity|deployments')[1]) } 'v1 g1 FAIL deployment-missing(authentik-server)'
CaseV 'VG1-X06' 'pods get 실패 → FAIL pods-get' 'g1' { $global:Kube['getFail'] = @('identity|pods') } 'v1 g1 FAIL pods-get'
CaseV 'VG1-X07' 'events get 실패 → FAIL events-get' 'g1' { $global:Kube['getFail'] = @('identity|events') } 'v1 g1 FAIL events-get'
CaseV 'VG1-X08' 'worker 지금 컨테이너 로그 읽기 실패 → FAIL logs(worker) 두 줄(bootstrap ⑥ · 패턴 ⑦)' 'g1' { [void]$global:Kube['logs'].Remove("$WK|cur") } 'v1 g1 FAIL logs(worker)' -Post { Check 'FAIL logs(worker) 찾음 줄 2(bootstrap ⑥ · 패턴 ⑦)' ((& $lineCount 'FAIL logs(worker)') -eq 2) }
CaseV 'VG1-X09' 'server 로그 읽기 실패 → FAIL logs(server)' 'g1' { [void]$global:Kube['logs'].Remove("$SK|cur") } 'v1 g1 FAIL logs(server)'
CaseV 'VG1-X10' 'port-forward 너머 GET / 200(302 아님) → FAIL root(200)' 'g1' { $global:Ak['rootCode'] = '200' } 'v1 g1 FAIL root(200)'
CaseV 'VG1-X11' 'GET / Location 이 /if/ · /flows/ 밖 → FAIL root-location' 'g1' { $global:Ak['rootSeq'].Enqueue('/elsewhere/') } 'v1 g1 FAIL root-location'
CaseV 'VG1-X12' 'HEAD /setup 404 → FAIL setup(404)' 'g1' { $global:Ak['setupCode'] = '404' } 'v1 g1 FAIL setup(404)'
CaseV 'VG1-X13' 'health live 500 → FAIL health-live(500)' 'g1' { $global:Ak['liveCode'] = '500' } 'v1 g1 FAIL health-live(500)'
CaseV 'VG1-X14' 'port-forward 너머 curl 7 → WAIT port-forward-not-running' 'g1' { $global:Ak['pfDown'] = -1 } 'v1 g1 WAIT port-forward-not-running'
CaseV 'VG1-X15' 'restartCount 1 · --previous 읽기 실패 · 지금 컨테이너 = 시작 줄 + Instance is already setup → [env] first-container-log-unavailable → S0(거짓 STOP oobe-preempted 아님 — B2R2-5)' 'g1' { (KR 'identity|pods')[1]['status']['containerStatuses'][0]['restartCount'] = 1; KLog "$WK|cur" @($L_START, (AkLine 'Instance is already setup, skipping')) } '[env] first-container-log-unavailable → S0' -NotWant @('oobe-preempted')
CaseV 'VG1-X16' 'kubectl 없음 → STOP kubectl-missing' 'g1' { $global:FakeSrc['kubectl'] = $null } 'v1 g1 STOP kubectl-missing' -Post { Check 'kubectl 0' ($global:KubeCalls.Count -eq 0) }
CaseV 'VG1-X17' 'worker 파드 ownerReferences 에 ReplicaSet 없음 → FAIL worker-revision(unknown)(리비전을 못 읽음 — B2R2-2)' 'g1' { (KR 'identity|pods')[1]['metadata']['ownerReferences'] = @() } 'v1 g1 FAIL worker-revision(unknown)' -NotWant @('first-pod-replaced') -Want @('INFO bootstrap worker ReplicaSet 리비전을 읽지 못했다(owner ReplicaSet 0)')
CaseV 'VG1-X18' 'owner ReplicaSet 이 목록에 없음 → FAIL worker-revision(unknown)(B2R2-2)' 'g1' { $global:Kube['res']['identity|replicasets'] = @((KR 'identity|replicasets')[0]) } 'v1 g1 FAIL worker-revision(unknown)' -NotWant @('first-pod-replaced') -Want @('INFO bootstrap worker ReplicaSet 리비전을 읽지 못했다(목록에서 찾음 0)')
CaseV 'VG1-X19' 'ReplicaSet 리비전 어노테이션 없음 → FAIL worker-revision(unknown)(B2R2-2)' 'g1' { [void](KR 'identity|replicasets')[1]['metadata']['annotations'].Remove('deployment.kubernetes.io/revision') } 'v1 g1 FAIL worker-revision(unknown)' -NotWant @('first-pod-replaced') -Want @('INFO bootstrap worker ReplicaSet 리비전을 읽지 못했다(어노테이션 없음)')
CaseV 'VG1-X20' 'port-forward 가 오류 출력 없이 끝남(표준 출력 · 오류 둘 다 빈 파일) → FAIL port-forward(exit)(B2R2-1 — 오류 파일 읽기)' 'g1' { $global:Kube['pf'] = 'exit-silent' } 'v1 g1 FAIL port-forward(exit)' -Post { Check '127.0.0.1 요청 0' (@($global:CurlCalls | Where-Object { $_.local }).Count -eq 0) }
CaseV 'VG1-X21' 'restartCount 1 · --previous 읽기 실패 · 지금 컨테이너 = 시작 줄만 → [env] first-container-log-unavailable → S0(지금 컨테이너로 PASS 하지 않는다 — B2R2-5)' 'g1' { (KR 'identity|pods')[1]['status']['containerStatuses'][0]['restartCount'] = 1 } '[env] first-container-log-unavailable → S0' -NotWant @('INFO bootstrap=configured')
CaseV 'VG1-X22' 'ReplicaSet 리비전이 양의 정수 꼴 아님 → FAIL worker-revision(unknown)(B2R2-2)' 'g1' { (KR 'identity|replicasets')[1]['metadata']['annotations']['deployment.kubernetes.io/revision'] = 'abc' } 'v1 g1 FAIL worker-revision(unknown)' -NotWant @('first-pod-replaced') -Want @('INFO bootstrap worker ReplicaSet 리비전을 읽지 못했다(어노테이션 꼴 아님)')
CaseV 'VG2-X01' 'traefik Deployment get 실패 → FAIL traefik-get' 'g2' { & $g2Ing; $global:Kube['getFail'] = @('kube-system|deployments') } 'v1 g2 FAIL traefik-get' -Group 'VG2'
CaseV 'VG2-X02' 'selector matchLabels 빈 값 → FAIL traefik-selector(none)' 'g2' { & $g2Ing; (KR 'kube-system|deployments')[0]['spec']['selector']['matchLabels'] = [ordered]@{} } 'v1 g2 FAIL traefik-selector(none)' -Group 'VG2'
CaseV 'VG2-X03' 'kube-system pods get 실패 → FAIL traefik-pods-get' 'g2' { & $g2Ing; $global:Kube['getFail'] = @('kube-system|pods') } 'v1 g2 FAIL traefik-pods-get' -Group 'VG2'
CaseV 'VG2-X04' 'Ingress 목록 get 실패 → FAIL ingress-get · 공개 요청 0' 'g2' { $global:Kube['getFail'] = @('identity|ingresses') } 'v1 g2 FAIL ingress-get' -Group 'VG2' -Post { & $g2Pub 0 }
CaseV 'VG2-X05' '공개 GET / 404(Ingress 있음 · 공개 경로 Traefik 404) → FAIL public-root(404)' 'g2' { & $g2Ing; $global:Pub['phase'] = 'g1' } 'v1 g2 FAIL public-root(404)' -Group 'VG2'
CaseV 'VG2-X06' '공개 HEAD /setup 404 → FAIL public-setup(404)' 'g2' { & $g2Ing; $global:Pub['setup'] = '404' } 'v1 g2 FAIL public-setup(404)' -Group 'VG2'
CaseV 'VG2-X07' '공개 live 500 → FAIL public-live(500)' 'g2' { & $g2Ing; $global:Pub['live'] = '500' } 'v1 g2 FAIL public-live(500)' -Group 'VG2'
CaseV 'VG2-X08' 'Ingress 없음(L13) + 실행 파드 3.7.17 → 관문 줄 FAIL · 끝 줄 FAIL traefik-version(3.7.17)(B2R2-3)' 'g2' { & $TraefikImg '3.7.17' } 'v1 g2 FAIL traefik-version(3.7.17)' -Group 'VG2' -Want @('INFO gate traefik=FAIL version=3.7.17 pods=1') -Post { & $g2Pub 0 }
CaseV 'VG2-X09' 'availableReplicas < replicas(updated = replicas) → WAIT traefik-rollout(D10 1 셋의 셋째 항 — B2R2-3)' 'g2' { & $g2Ing; (KR 'kube-system|deployments')[0]['status']['availableReplicas'] = 0 } 'v1 g2 WAIT traefik-rollout' -Group 'VG2'
CaseV 'VG2-X10' 'curl.exe 첫 해석이 Application 아님 → STOP curl-not-application' 'g2' { $global:FakeSrc['curl.exe'] = @{ type = 'Function'; src = '' } } 'v1 g2 STOP curl-not-application' -Group 'VG2'
CaseV 'VG2-X11' 'curl 7.83 → STOP curl-version' 'g2' { $global:CurlVersion = 'curl 7.83.1 (Windows) libcurl/7.83.1 Schannel' } 'v1 g2 STOP curl-version' -Group 'VG2'
CaseV 'VG2-X12' 'Ingress 없음(L13) + 롤아웃 중(observedGeneration 다름) + 3.7.17 → 관문 줄 FAIL(끝 줄과 같은 STOP → FAIL → WAIT 규칙) · 끝 줄 FAIL traefik-version(3.7.17)(B2R2-3)' 'g2' { & $TraefikImg '3.7.17'; (KR 'kube-system|deployments')[0]['status']['observedGeneration'] = 2 } 'v1 g2 FAIL traefik-version(3.7.17)' -Group 'VG2' -Want @('INFO gate traefik=FAIL version=3.7.17 pods=1') -Post { & $g2Pub 0 }
CaseV 'VG2-X13' 'Ingress 없음(L13) + 롤아웃 중(observedGeneration 다름) · 3.7.18 → 관문 줄 WAIT · 끝 줄 WAIT traefik-rollout(관문 줄 셋째 값 — B2R2-3)' 'g2' { (KR 'kube-system|deployments')[0]['status']['observedGeneration'] = 2 } 'v1 g2 WAIT traefik-rollout' -Group 'VG2' -Want @('INFO gate traefik=WAIT version=3.7.18 pods=1') -Post { & $g2Pub 0 }
CaseV 'VIP-X01' 'ip: Traefik 로그 읽기 실패 → FAIL logs(traefik)' 'ip' { [void]$global:Kube['logs'].Remove('kube-system|deploy/traefik') } 'v1 ip FAIL logs(traefik)' -Extra $E_VIP -Group 'VIP'
# ---------------------------------------------------------------- V x(LX3 · LX5 · LX11 — bootstrap 정리 관찰 · 설계 D7-7 x · D7-8 V x 행 · r5 Q4′ · (r5 고침) 〔VA5-7〕 · 〔VB5-6〕 · 〔VB5-14〕 · (r5b) C5-3)
#   PR-D 뒤 모형: 두 Deployment env = AK_ENV_NAMES 7 · worker 템플릿이 바뀌어 새 ReplicaSet(리비전 2 · 해시 7b6c5d4e3) · 새 worker 파드 · 옛 ReplicaSet(리비전 1)은 남는다 ·
#   server 리비전 1 그대로 → INFO revision server=1 worker=2(LX5 기록 = LX11 의 JT_V1_XREV) · purged = ES authentik-secret-key refreshTime 이 put-at 뒤
$WK2 = 'identity|authentik-worker-7b6c5d4e3-k9m8n|worker'
$SINCE_X = '2026-12-10T04:50:00.123456789Z'
$XREV = 'server=1 worker=2'
$xModel = { param([string]$ph)
  foreach ($d in @((KR 'identity|deployments'))) { $d['spec']['template']['spec']['containers'][0]['env'] = (Ak-EnvList $false) }
  $wd = (KR 'identity|deployments')[1]
  $wd['metadata']['generation'] = 2; $wd['status']['observedGeneration'] = 2; $wd['metadata']['annotations']['deployment.kubernetes.io/revision'] = '2'
  $nrs = [ordered]@{ metadata = [ordered]@{ name = 'authentik-worker-7b6c5d4e3'; namespace = 'identity'; labels = [ordered]@{ 'app.kubernetes.io/name' = 'authentik'; 'app.kubernetes.io/component' = 'worker'; 'pod-template-hash' = '7b6c5d4e3' }; annotations = [ordered]@{ 'deployment.kubernetes.io/revision' = '2' }; ownerReferences = @([ordered]@{ kind = 'Deployment'; name = 'authentik-worker' }) } }
  $global:Kube['res']['identity|replicasets'] = @(@((KR 'identity|replicasets')) + @($nrs))
  $wp = (KR 'identity|pods')[1]
  $wp['metadata']['name'] = 'authentik-worker-7b6c5d4e3-k9m8n'; $wp['metadata']['labels']['pod-template-hash'] = '7b6c5d4e3'; $wp['metadata']['ownerReferences'][0]['name'] = 'authentik-worker-7b6c5d4e3'
  KLog "$WK2|cur" @($L_WSTART, (AkLine 'applied blueprint' 'info' ', "path": "system/bootstrap.yaml"'))
  $app = (KR 'argocd|applications')[0]
  if (SEq $ph 'prune-pending') {
    $app['status']['sync']['status'] = 'OutOfSync'
    foreach ($r in @($app['status']['resources'])) { if ((SEq $r['kind'] 'ExternalSecret') -and (SEq $r['name'] 'authentik-bootstrap')) { $r['status'] = 'OutOfSync'; $r['requiresPruning'] = $true } } }
  else {
    $app['status']['resources'] = @(@($app['status']['resources']) | Where-Object { -not ((SEq $_['kind'] 'ExternalSecret') -and (SEq $_['name'] 'authentik-bootstrap')) })
    $global:Kube['res']['identity|externalsecrets'] = @(@((KR 'identity|externalsecrets')) | Where-Object { -not (SEq $_['metadata']['name'] 'authentik-bootstrap') }) }
  if (SEq $ph 'purged') { @(@((KR 'identity|externalsecrets')) | Where-Object { SEq $_['metadata']['name'] 'authentik-secret-key' })[0]['status']['refreshTime'] = '2026-12-10T04:55:00Z' } }
$xEs = { param([string]$n) @(@((KR 'identity|externalsecrets')) | Where-Object { SEq $_['metadata']['name'] $n })[0] }
$xRes = { param([string]$k, [string]$n) @(@((KR 'argocd|applications')[0]['status']['resources']) | Where-Object { (SEq $_['kind'] $k) -and (SEq $_['name'] $n) })[0] }
$xTpl = { param([int]$i) (KR 'identity|deployments')[$i]['spec']['template']['spec'] }
$E_XPP = @{ JT_V1_XPHASE = 'prune-pending' }
$E_XPR = @{ JT_V1_XPHASE = 'pruned' }
$E_XPU = @{ JT_V1_XPHASE = 'purged'; JT_V1_SINCE = $SINCE_X; JT_V1_XREV = $XREV }
$xNoCall = { Check '인자 FAIL — kubectl · curl · port-forward 0(인자 판정이 게이트 · 클립보드 · HTTP 앞 — ST)' ($global:KubeCalls.Count -eq 0 -and $global:CurlCalls.Count -eq 0 -and [int]$global:PfStarts -eq 0) }
$xLogs = { param([int]$n) Check "새 worker 파드 지금 컨테이너 로그 $n 회(--since 없음 — 컨테이너 시작부터)" (@($global:Events | Where-Object { SEq $_ 'kubectl:logs:identity:authentik-worker-7b6c5d4e3-k9m8n:worker:cur:since=' }).Count -eq $n) }
$xRevLine = { param([string]$want) Check "INFO revision 줄 = $want(LX5 → LX11 의 JT_V1_XREV 에 글자 그대로 — C5-3)" (@($global:LastText -split "`n" | Where-Object { SEq ([string]$_).Trim() ('INFO revision ' + $want) }).Count -eq 1) }
$xShort = { Check '①이 WAIT(Argo 적용 중 · PR-D 미반영)면 ②–⑤ 0(ES get · 로그 · port-forward 0 — 거짓 FAIL x-env · x-log 방지)' ((Ev-First 'kubectl:get:identity:externalsecrets') -lt 0 -and (Ev-First 'kubectl:logs:') -lt 0 -and [int]$global:PfStarts -eq 0) }
CaseV 'VX-01' 'x prune-pending 정상(OutOfSync = ES authentik-bootstrap 하나 · requiresPruning · ES 넷 Ready · env 7 · 참조 0 · 새 worker 로그 패턴 0 · Setup 닫힘) → PASS(LX3)' 'x' { & $xModel 'prune-pending' } 'v1 x PASS prune-pending' -Extra $E_XPP -Group 'VX' -Want @('INFO argo platform-authentik sync=OutOfSync health=Healthy operation=Succeeded', 'INFO setup root=/if/flow/default-authentication-flow/ head=503') -Post {
  & $xRevLine $XREV; & $xLogs 1
  Check '공개 요청 0 · Authorization 0 · port-forward 너머 GET / · HEAD /setup 만' ((@($global:CurlCalls | ForEach-Object { "$($_.method) $($_.path)" }) -join ' | ') -ceq 'GET / | HEAD /setup' -and @($global:CurlCalls | Where-Object { -not $_.local -or $_.headers.ContainsKey('Authorization') }).Count -eq 0) (@($global:CurlCalls | ForEach-Object { "$($_.method) $($_.path)" }) -join ' | ') }
CaseV 'VX-02' 'x prune-pending — 다른 OutOfSync 객체(Deployment authentik-worker) → FAIL argo-outofsync(Deployment/authentik-worker)' 'x' { & $xModel 'prune-pending'; (& $xRes 'Deployment' 'authentik-worker')['status'] = 'OutOfSync' } 'v1 x FAIL argo-outofsync(Deployment/authentik-worker)' -Extra $E_XPP -Group 'VX'
CaseV 'VX-03' 'x prune-pending — ES authentik-bootstrap OutOfSync 인데 requiresPruning 아님 → FAIL argo-outofsync(ExternalSecret/authentik-bootstrap)' 'x' { & $xModel 'prune-pending'; (& $xRes 'ExternalSecret' 'authentik-bootstrap')['requiresPruning'] = $false } 'v1 x FAIL argo-outofsync(ExternalSecret/authentik-bootstrap)' -Extra $E_XPP -Group 'VX'
CaseV 'VX-04' 'x prune-pending — Synced(PR-D 리비전 미반영) → WAIT argo-sync(Synced) · ②–⑤ 0(빌더 판단 — 이른 실행의 거짓 FAIL x-env 방지)' 'x' { & $xModel 'prune-pending'; (KR 'argocd|applications')[0]['status']['sync']['status'] = 'Synced'; (& $xRes 'ExternalSecret' 'authentik-bootstrap')['status'] = 'Synced' } 'v1 x WAIT argo-sync(Synced)' -Extra $E_XPP -Group 'VX' -Post $xShort
CaseV 'VX-05' 'x prune-pending — worker 롤아웃 중(updatedReplicas 0) → WAIT x-rollout(authentik-worker) · ④ 로그 0(새 컨테이너가 아닐 수 있다)' 'x' { & $xModel 'prune-pending'; (KR 'identity|deployments')[1]['status']['updatedReplicas'] = 0 } 'v1 x WAIT x-rollout(authentik-worker)' -Extra $E_XPP -Group 'VX' -Post { & $xLogs 0 }
CaseV 'VX-06' 'x prune-pending — worker env 에 AUTHENTIK_BOOTSTRAP_TOKEN 남음 → FAIL x-env(authentik-worker)(+ FAIL x-ref — env 가 먼저)' 'x' { & $xModel 'prune-pending'; $t = & $xTpl 1; $t['containers'][0]['env'] = @(@($t['containers'][0]['env']) + @([ordered]@{ name = 'AUTHENTIK_BOOTSTRAP_TOKEN'; valueFrom = [ordered]@{ secretKeyRef = [ordered]@{ name = 'authentik-bootstrap'; key = 'bootstrap_token' } } })) } 'v1 x FAIL x-env(authentik-worker)' -Extra $E_XPP -Group 'VX' -Want @('FAIL x-ref(authentik-worker)')
CaseV 'VX-06b' 'x prune-pending — server env 이름 하나 모자람(AUTHENTIK_DISABLE_STARTUP_ANALYTICS) → FAIL x-env(authentik-server)(정확히 일곱)' 'x' { & $xModel 'prune-pending'; $t = & $xTpl 0; $t['containers'][0]['env'] = @(@($t['containers'][0]['env']) | Where-Object { -not (SEq $_['name'] 'AUTHENTIK_DISABLE_STARTUP_ANALYTICS') }) } 'v1 x FAIL x-env(authentik-server)' -Extra $E_XPP -Group 'VX'
CaseV 'VX-07' 'x prune-pending — worker volume 이 Secret authentik-bootstrap 을 가리킴 → FAIL x-ref(authentik-worker)' 'x' { & $xModel 'prune-pending'; $t = & $xTpl 1; $t['volumes'] = @(@($t['volumes']) + @([ordered]@{ name = 'boot'; secret = [ordered]@{ secretName = 'authentik-bootstrap' } })) } 'v1 x FAIL x-ref(authentik-worker)' -Extra $E_XPP -Group 'VX'
CaseV 'VX-07b' 'x prune-pending — server envFrom secretRef authentik-bootstrap → FAIL x-ref(authentik-server)' 'x' { & $xModel 'prune-pending'; (& $xTpl 0)['containers'][0]['envFrom'] = @([ordered]@{ secretRef = [ordered]@{ name = 'authentik-bootstrap' } }) } 'v1 x FAIL x-ref(authentik-server)' -Extra $E_XPP -Group 'VX'
CaseV 'VX-07c' 'x prune-pending — worker projected volume 출처에 authentik-bootstrap → FAIL x-ref(authentik-worker)' 'x' { & $xModel 'prune-pending'; $t = & $xTpl 1; $t['volumes'] = @(@($t['volumes']) + @([ordered]@{ name = 'proj'; projected = [ordered]@{ sources = @([ordered]@{ secret = [ordered]@{ name = 'authentik-bootstrap' } }) } })) } 'v1 x FAIL x-ref(authentik-worker)' -Extra $E_XPP -Group 'VX'
CaseV 'VX-08' 'x prune-pending — 새 worker 로그 Configuring … 1 → FAIL x-log(bootstrap-start)' 'x' { & $xModel 'prune-pending'; KLog "$WK2|cur" @($L_START, $L_WSTART) } 'v1 x FAIL x-log(bootstrap-start)' -Extra $E_XPP -Group 'VX' -Want @('bootstrap-start=1')
CaseV 'VX-08b' 'x prune-pending — 새 worker 로그 Instance is already setup 1 → FAIL x-log(instance-already-setup)' 'x' { & $xModel 'prune-pending'; KLog "$WK2|cur" @($L_WSTART, (AkLine 'Instance is already setup, skipping')) } 'v1 x FAIL x-log(instance-already-setup)' -Extra $E_XPP -Group 'VX'
CaseV 'VX-08c' 'x prune-pending — 새 worker 로그 failed to parse blueprint → FAIL x-log(blueprint-error)' 'x' { & $xModel 'prune-pending'; KLog "$WK2|cur" @($L_WSTART, (AkLine 'failed to parse blueprint' 'warning')) } 'v1 x FAIL x-log(blueprint-error)' -Extra $E_XPP -Group 'VX'
CaseV 'VX-08d' 'x prune-pending — 새 worker 로그 Blueprint invalid → FAIL x-log(blueprint-invalid)' 'x' { & $xModel 'prune-pending'; KLog "$WK2|cur" @($L_WSTART, (AkLine 'Blueprint invalid' 'warning')) } 'v1 x FAIL x-log(blueprint-invalid)' -Extra $E_XPP -Group 'VX'
CaseV 'VX-09' 'x pruned 정상(Synced · ES 셋 Ready · INFO revision) → PASS(LX5)' 'x' { & $xModel 'pruned' } 'v1 x PASS pruned' -Extra $E_XPR -Group 'VX' -Want @('INFO argo platform-authentik sync=Synced health=Healthy operation=Succeeded') -Post { & $xRevLine $XREV; & $xLogs 1 }
CaseV 'VX-10' 'x pruned — ES authentik-bootstrap 남음 → FAIL es-present(authentik-bootstrap)' 'x' { & $xModel 'pruned'; $global:Kube['res']['identity|externalsecrets'] = @(@((KR 'identity|externalsecrets')) + @([ordered]@{ metadata = [ordered]@{ name = 'authentik-bootstrap'; namespace = 'identity' }; status = [ordered]@{ refreshTime = '2026-12-10T04:40:00Z'; conditions = @([ordered]@{ type = 'Ready'; status = 'True' }) } })) } 'v1 x FAIL es-present(authentik-bootstrap)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-11' 'x pruned — ES authentik-secret-key Ready=False → FAIL es-not-ready(authentik-secret-key)' 'x' { & $xModel 'pruned'; (& $xEs 'authentik-secret-key')['status']['conditions'][0]['status'] = 'False' } 'v1 x FAIL es-not-ready(authentik-secret-key)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-11b' 'x pruned — ES 낯선 이름 → FAIL es-unexpected(<이름>)(정확히 셋 — 빌더 판단)' 'x' { & $xModel 'pruned'; $global:Kube['res']['identity|externalsecrets'] = @(@((KR 'identity|externalsecrets')) + @([ordered]@{ metadata = [ordered]@{ name = 'authentik-extra'; namespace = 'identity' }; status = [ordered]@{ conditions = @([ordered]@{ type = 'Ready'; status = 'True' }) } })) } 'v1 x FAIL es-unexpected(authentik-extra)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-12' 'x 단계 값 오타(Pruned) → FAIL arg(JT_V1_XPHASE) · kubectl · curl 0' 'x' { } 'v1 x FAIL arg(JT_V1_XPHASE)' -Extra @{ JT_V1_XPHASE = 'Pruned' } -Group 'VX' -Post $xNoCall
CaseV 'VX-12b' 'x 단계 값 = pruned + U+FEFF → FAIL arg(JT_V1_XPHASE)(Ordinal)' 'x' { } 'v1 x FAIL arg(JT_V1_XPHASE)' -Extra @{ JT_V1_XPHASE = ('pruned' + $FEFF) } -Group 'VX' -Post $xNoCall
CaseV 'VX-12c' 'x 단계 인자 없음 → FAIL arg(JT_V1_XPHASE)' 'x' { } 'v1 x FAIL arg(JT_V1_XPHASE)' -Group 'VX' -Post $xNoCall
CaseV 'VX-13' 'x purged 정상(인자 둘 · refreshTime > SINCE(초 올림) · 리비전 = XREV) → PASS(LX11)' 'x' { & $xModel 'purged' } 'v1 x PASS purged' -Extra $E_XPU -Group 'VX' -Post { & $xRevLine $XREV; Check 'ES 목록 1회(다시 읽기 0)' ((Ev-Count 'kubectl:get:identity:externalsecrets') -eq 1) }
CaseV 'VX-14' 'x purged — JT_V1_SINCE 없음 → FAIL arg(JT_V1_SINCE) · kubectl 0' 'x' { } 'v1 x FAIL arg(JT_V1_SINCE)' -Extra @{ JT_V1_XPHASE = 'purged'; JT_V1_XREV = $XREV } -Group 'VX' -Post $xNoCall
CaseV 'VX-14b' 'x purged — JT_V1_XREV 없음 → FAIL arg(JT_V1_XREV) · kubectl 0' 'x' { } 'v1 x FAIL arg(JT_V1_XREV)' -Extra @{ JT_V1_XPHASE = 'purged'; JT_V1_SINCE = $SINCE_X } -Group 'VX' -Post $xNoCall
CaseV 'VX-14c' 'x purged — JT_V1_SINCE 꼴 아님(Z 없음) → FAIL arg(JT_V1_SINCE)' 'x' { } 'v1 x FAIL arg(JT_V1_SINCE)' -Extra @{ JT_V1_XPHASE = 'purged'; JT_V1_SINCE = '2026-12-10 04:50:00'; JT_V1_XREV = $XREV } -Group 'VX' -Post $xNoCall
CaseV 'VX-15' 'x purged — refreshTime ≤ SINCE → WAIT(60 s) → 그대로 → WAIT x-es-refresh(authentik-secret-key)' 'x' { & $xModel 'purged'; (& $xEs 'authentik-secret-key')['status']['refreshTime'] = '2026-12-10T04:45:00Z' } 'v1 x WAIT x-es-refresh(authentik-secret-key)' -Extra $E_XPU -Group 'VX' -Post { Check '잠 ≥ 60 s · ES 목록 2회' (@($global:SleepLog | Where-Object { [int]$_ -ge 60000 }).Count -ge 1 -and (Ev-Count 'kubectl:get:identity:externalsecrets') -eq 2) }
CaseV 'VX-15b' 'x purged — 처음 refreshTime ≤ SINCE → 60 s 뒤 다시 읽으니 > SINCE → PASS purged' 'x' { & $xModel 'purged'; $fresh = @((KR 'identity|externalsecrets')) | ConvertTo-Json -Depth 12 | ConvertFrom-Json -AsHashtable -DateKind String; $stale = @((KR 'identity|externalsecrets')) | ConvertTo-Json -Depth 12 | ConvertFrom-Json -AsHashtable -DateKind String; @($stale | Where-Object { SEq $_['metadata']['name'] 'authentik-secret-key' })[0]['status']['refreshTime'] = '2026-12-10T04:45:00Z'; $q = [System.Collections.Queue]::new(); $q.Enqueue(@($stale)); $q.Enqueue(@($fresh)); $global:Kube['resSeq']['identity|externalsecrets'] = $q } 'v1 x PASS purged' -Extra $E_XPU -Group 'VX' -Post { Check 'ES 목록 2회 · 잠 ≥ 60 s' ((Ev-Count 'kubectl:get:identity:externalsecrets') -eq 2 -and @($global:SleepLog | Where-Object { [int]$_ -ge 60000 }).Count -ge 1) }
CaseV 'VX-15c' 'x purged — 경계: SINCE 04:50:00.1Z(초 올림 = 04:50:01) · refreshTime 04:50:01Z → > 아님 → WAIT x-es-refresh' 'x' { & $xModel 'purged'; (& $xEs 'authentik-secret-key')['status']['refreshTime'] = '2026-12-10T04:50:01Z' } 'v1 x WAIT x-es-refresh(authentik-secret-key)' -Extra @{ JT_V1_XPHASE = 'purged'; JT_V1_SINCE = '2026-12-10T04:50:00.1Z'; JT_V1_XREV = $XREV } -Group 'VX'
CaseV 'VX-15d' 'x purged — 경계: SINCE 04:50:00Z(소수 없음 — 올림 없음) · refreshTime 04:50:01Z → PASS purged' 'x' { & $xModel 'purged'; (& $xEs 'authentik-secret-key')['status']['refreshTime'] = '2026-12-10T04:50:01Z' } 'v1 x PASS purged' -Extra @{ JT_V1_XPHASE = 'purged'; JT_V1_SINCE = '2026-12-10T04:50:00Z'; JT_V1_XREV = $XREV } -Group 'VX'
CaseV 'VX-16' 'x purged — 리비전 다름(XREV worker=3) → FAIL x-revision(worker)(LX5 뒤 롤아웃 — R-24)' 'x' { & $xModel 'purged' } 'v1 x FAIL x-revision(worker)' -Extra @{ JT_V1_XPHASE = 'purged'; JT_V1_SINCE = $SINCE_X; JT_V1_XREV = 'server=1 worker=3' } -Group 'VX'
CaseV 'VX-16b' 'x purged — 리비전 둘 다 다름 → FAIL x-revision(server) 먼저 · x-revision(worker) 함께' 'x' { & $xModel 'purged' } 'v1 x FAIL x-revision(server)' -Extra @{ JT_V1_XPHASE = 'purged'; JT_V1_SINCE = $SINCE_X; JT_V1_XREV = 'server=2 worker=3' } -Group 'VX' -Want @('FAIL x-revision(worker)')
CaseV 'VX-17' 'x purged — JT_V1_XREV 쉼표 꼴(server=1,worker=2) → FAIL arg(JT_V1_XREV)(C5-3)' 'x' { } 'v1 x FAIL arg(JT_V1_XREV)' -Extra @{ JT_V1_XPHASE = 'purged'; JT_V1_SINCE = $SINCE_X; JT_V1_XREV = 'server=1,worker=2' } -Group 'VX' -Post $xNoCall
CaseV 'VX-18' 'x — 종료 중인 옛 worker 파드(deletionTimestamp · bootstrap env 를 가졌을 수 있다) 남음 → WAIT x-rollout(authentik-worker)(〔VB5-14〕)' 'x' { & $xModel 'pruned'; $old = (KR 'identity|pods')[1] | ConvertTo-Json -Depth 12 | ConvertFrom-Json -AsHashtable -DateKind String; $old['metadata']['name'] = 'authentik-worker-5d8f7c9b4-x1y2z'; $old['metadata']['labels']['pod-template-hash'] = '5d8f7c9b4'; $old['metadata']['deletionTimestamp'] = '2026-12-10T04:59:30Z'; $global:Kube['res']['identity|pods'] = @(@((KR 'identity|pods')) + @($old)) } 'v1 x WAIT x-rollout(authentik-worker)' -Extra $E_XPR -Group 'VX' -Post { & $xLogs 0 }
CaseV 'VX-19' 'x — worker 파드 pod-template-hash 가 옛 ReplicaSet 것 → WAIT x-rollout(authentik-worker)' 'x' { & $xModel 'pruned'; (KR 'identity|pods')[1]['metadata']['labels']['pod-template-hash'] = '5d8f7c9b4' } 'v1 x WAIT x-rollout(authentik-worker)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-20' 'x — HEAD /setup 200 → 20 s 뒤 다시 200 → STOP setup-open(⑤ = g1 ⑧ 같은 함수 · QJ-3)' 'x' { & $xModel 'pruned'; $global:Ak['setupCode'] = '200' } 'v1 x STOP setup-open' -Extra $E_XPR -Group 'VX' -Post { & $headTwice 20000 }
CaseV 'VX-20b' 'x — GET / → /setup 두 번 → STOP oobe-open' 'x' { & $xModel 'pruned'; $global:Ak['rootSeq'].Enqueue('/setup'); $global:Ak['rootSeq'].Enqueue('/setup') } 'v1 x STOP oobe-open' -Extra $E_XPR -Group 'VX'
CaseV 'VX-21' 'x — Argo operation Running → WAIT argo-operation-running · ②–⑤ 0' 'x' { & $xModel 'pruned'; (KR 'argocd|applications')[0]['status']['operationState']['phase'] = 'Running' } 'v1 x WAIT argo-operation-running' -Extra $E_XPR -Group 'VX' -Post $xShort
CaseV 'VX-22' 'x — Argo health Degraded → FAIL argo-health(Degraded)' 'x' { & $xModel 'pruned'; (KR 'argocd|applications')[0]['status']['health']['status'] = 'Degraded' } 'v1 x FAIL argo-health(Degraded)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-23' 'x pruned — OutOfSync 객체(ConfigMap) → FAIL argo-outofsync(ConfigMap/authentik-blueprints-core)' 'x' { & $xModel 'pruned'; $a = (KR 'argocd|applications')[0]; $a['status']['sync']['status'] = 'OutOfSync'; $a['status']['resources'] = @(@($a['status']['resources']) + @([ordered]@{ kind = 'ConfigMap'; namespace = 'identity'; name = 'authentik-blueprints-core'; status = 'OutOfSync' })) } 'v1 x FAIL argo-outofsync(ConfigMap/authentik-blueprints-core)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-24' 'x — 새 worker 로그 읽기 실패 → FAIL logs(worker)' 'x' { & $xModel 'pruned'; [void]$global:Kube['logs'].Remove("$WK2|cur") } 'v1 x FAIL logs(worker)' -Extra $E_XPR -Group 'VX'
# (B2-3 변이 #23 — 첫 실행에서 살아남은 V x 판정 줄 · 그 줄을 겨눈 사례가 없던 갈래 · 원본 초록 · 변이 빨강)
CaseV 'VX-M01' 'x purged — 경계: SINCE 04:50:00.000000000Z(소수가 모두 0 — 올림 없음) · refreshTime 04:50:01Z → PASS purged' 'x' { & $xModel 'purged'; (& $xEs 'authentik-secret-key')['status']['refreshTime'] = '2026-12-10T04:50:01Z' } 'v1 x PASS purged' -Extra @{ JT_V1_XPHASE = 'purged'; JT_V1_SINCE = '2026-12-10T04:50:00.000000000Z'; JT_V1_XREV = $XREV } -Group 'VX'
CaseV 'VX-M02' 'x — Argo operation Failed → FAIL argo-operation(Failed)(②–⑤ 그대로 본다)' 'x' { & $xModel 'pruned'; (KR 'argocd|applications')[0]['status']['operationState']['phase'] = 'Failed' } 'v1 x FAIL argo-operation(Failed)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-M03' 'x — Argo health Progressing → WAIT argo-health(Progressing)(FAIL 아님)' 'x' { & $xModel 'pruned'; (KR 'argocd|applications')[0]['status']['health']['status'] = 'Progressing' } 'v1 x WAIT argo-health(Progressing)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-M04' 'x prune-pending — OutOfSync 인데 OutOfSync 객체 0 → WAIT argo-sync(OutOfSync)' 'x' { & $xModel 'prune-pending'; (& $xRes 'ExternalSecret' 'authentik-bootstrap')['status'] = 'Synced' } 'v1 x WAIT argo-sync(OutOfSync)' -Extra $E_XPP -Group 'VX'
CaseV 'VX-M05' 'x prune-pending — sync Unknown → WAIT argo-sync(Unknown)' 'x' { & $xModel 'prune-pending'; (KR 'argocd|applications')[0]['status']['sync']['status'] = 'Unknown' } 'v1 x WAIT argo-sync(Unknown)' -Extra $E_XPP -Group 'VX'
CaseV 'VX-M06' 'x pruned — OutOfSync 인데 OutOfSync 객체 0 → WAIT argo-sync(OutOfSync)' 'x' { & $xModel 'pruned'; (KR 'argocd|applications')[0]['status']['sync']['status'] = 'OutOfSync' } 'v1 x WAIT argo-sync(OutOfSync)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-M07' 'x pruned — sync Unknown → WAIT argo-sync(Unknown)' 'x' { & $xModel 'pruned'; (KR 'argocd|applications')[0]['status']['sync']['status'] = 'Unknown' } 'v1 x WAIT argo-sync(Unknown)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-M08' 'x purged — ES authentik-secret-key 가 목록에 없음 → 다시 읽음으로 보지 않는다(WAIT 안내 · 60 s 뒤 다시) · FAIL es-missing(authentik-secret-key)' 'x' { & $xModel 'purged'; $global:Kube['res']['identity|externalsecrets'] = @(@((KR 'identity|externalsecrets')) | Where-Object { -not (SEq $_['metadata']['name'] 'authentik-secret-key') }) } 'v1 x FAIL es-missing(authentik-secret-key)' -Extra $E_XPU -Group 'VX' -Want @('WAIT ES authentik-secret-key 가 LX9 뒤에 아직 다시 읽지 않았다') -Post { Check 'ES 목록 2회(60 s 뒤 다시)' ((Ev-Count 'kubectl:get:identity:externalsecrets') -eq 2) }
CaseV 'VX-M09' 'x — ES 목록 get 실패 → FAIL es-get' 'x' { & $xModel 'pruned'; $global:Kube['getFail'] = @('identity|externalsecrets') } 'v1 x FAIL es-get' -Extra $E_XPR -Group 'VX'
CaseV 'VX-M10' 'x pruned — ES pg-main-ca 없음 → FAIL es-missing(pg-main-ca)' 'x' { & $xModel 'pruned'; $global:Kube['res']['identity|externalsecrets'] = @(@((KR 'identity|externalsecrets')) | Where-Object { -not (SEq $_['metadata']['name'] 'pg-main-ca') }) } 'v1 x FAIL es-missing(pg-main-ca)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-M11' 'x — Deployment 목록 get 실패 → FAIL deployments-get' 'x' { & $xModel 'pruned'; $global:Kube['getFail'] = @('identity|deployments') } 'v1 x FAIL deployments-get' -Extra $E_XPR -Group 'VX'
CaseV 'VX-M12' 'x — server Deployment 없음 → FAIL deployment-missing(authentik-server)' 'x' { & $xModel 'pruned'; $global:Kube['res']['identity|deployments'] = @((KR 'identity|deployments')[1]) } 'v1 x FAIL deployment-missing(authentik-server)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-M13' 'x pruned — worker env 에 secretKeyRef authentik-bootstrap(이름은 AK_ENV_NAMES 안 — AUTHENTIK_SECRET_KEY 의 출처만 바뀜) → FAIL x-ref(authentik-worker)' 'x' { & $xModel 'pruned'; $ev = @((& $xTpl 1)['containers'][0]['env'] | Where-Object { SEq $_['name'] 'AUTHENTIK_SECRET_KEY' })[0]; $ev['valueFrom'] = [ordered]@{ secretKeyRef = [ordered]@{ name = 'authentik-bootstrap'; key = 'secret_key' } } } 'v1 x FAIL x-ref(authentik-worker)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-M14' 'x pruned — worker initContainer 가 Secret authentik-bootstrap 을 envFrom 으로 → FAIL x-ref(authentik-worker)' 'x' { & $xModel 'pruned'; (& $xTpl 1)['initContainers'] = @([ordered]@{ name = 'init'; envFrom = @([ordered]@{ secretRef = [ordered]@{ name = 'authentik-bootstrap' } }) }) } 'v1 x FAIL x-ref(authentik-worker)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-M16' 'x pruned — 지금 ReplicaSet 해시의 worker 파드가 종료 중(deletionTimestamp — 같은 템플릿 재시작) → WAIT x-rollout(authentik-worker)' 'x' { & $xModel 'pruned'; (KR 'identity|pods')[1]['metadata']['deletionTimestamp'] = '2026-12-10T04:41:00Z' } 'v1 x WAIT x-rollout(authentik-worker)' -Extra $E_XPR -Group 'VX'
CaseV 'VX-M15' 'x prune-pending — 같은 이름의 다른 kind(Secret authentik-bootstrap)도 requiresPruning → FAIL argo-outofsync(Secret/authentik-bootstrap)(ES 하나만 허용)' 'x' { & $xModel 'prune-pending'; $a = (KR 'argocd|applications')[0]; $a['status']['resources'] = @(@($a['status']['resources']) + @([ordered]@{ kind = 'Secret'; namespace = 'identity'; name = 'authentik-bootstrap'; status = 'OutOfSync'; requiresPruning = $true })) } 'v1 x FAIL argo-outofsync(Secret/authentik-bootstrap)' -Extra $E_XPP -Group 'VX'
# ---------------------------------------------------------------- V ak-ip(L16 — Authentik server 요청 로그 · 메모리로만 · 공개 요청 0 · 설계 D7-7 ak-ip · D7-8 V ak-ip 행 · r5 U-6 (가) · C-30)
#   요청 줄 = LoggingMiddleware(ak11 root/middleware.py:353–395 — event = 전체 경로 + 질의 · remote = ClientIPMiddleware.get_client_ip · user_agent = log.http_headers 기본 · default.yml:80–81)
$MK12 = $MARK.Substring(11)
#   (고침 2 — BJ-15) -Lead = event 의 표식 앞 글자를 바꾼다(기본 = 실행기 경로 + 인코딩 질의 — 실행기 밖 경로 · 풀린 꼴 사례용)
function AkReqLine { param([string]$tag, [string]$remote = '', [string]$method = 'GET', [int]$status = 200, [switch]$NoRemote, [string]$Lead = '')
  $ev = $EXEC_PATH + '?query=t080ip%3D'
  if ($Lead) { $ev = $Lead }
  $o = [ordered]@{ event = ($ev + $tag); level = 'info'; logger = 'authentik.asgi'; method = $method; request_id = 'mockreq0001'; runtime = 12; scheme = 'https'; status = $status; timestamp = '2026-12-10T04:59:00.000000'; user_agent = 'MOCK-agent/8.0' }
  if (-not $NoRemote) { $o['remote'] = $remote }
  ConvertTo-Json -InputObject $o -Compress }
# 2026.11.0 현실 꼴의 「Created Event」 줄(events/models.py:217–236 · :301–309 — login_failed 이벤트를 요청 안에서 저장하며 로그를 남긴다 · context.http_request.args 에 실행기 질의를 풀어 둔다 =
#   같은 시도 표식 · remote 키 없음 · client_ip 키 있음)
function AkEventLine { param([string]$tag, [string]$ip)
  $o = [ordered]@{ action = 'login_failed'; client_ip = $ip; context = [ordered]@{ http_request = [ordered]@{ args = [ordered]@{ t080ip = $tag }; method = 'POST'; path = $EXEC_PATH; request_id = 'mockreq0002'; user_agent = 'MOCK-agent/8.0' }; username = 'akadmin' }; event = 'Created Event'; level = 'info'; logger = 'authentik.events.models'; timestamp = '2026-12-10T04:59:01.000000' }
  ConvertTo-Json -InputObject $o -Compress -Depth 8 }
$akNoise = { foreach ($x in @($IpDoc, $IpXff, $IpPriv, 'code=MOCK-code-value', 'state=MOCK-state-value', 'MOCK-agent')) { [void]$global:ExtraSecrets.Add($x) }
  return @((ConvertTo-Json -Compress -InputObject ([ordered]@{ event = '/application/o/callback/?code=MOCK-code-value&state=MOCK-state-value'; remote = $IpPriv; status = 302; user_agent = 'MOCK-agent/8.0' })), (ConvertTo-Json -Compress -InputObject ([ordered]@{ event = $MARK; remote = $IpDoc; status = 404; user_agent = 'MOCK-agent/8.0' }))) }
$E_VAK = @{ JT_V1_MARKER = $MARK }
$vakRead = { Check 'GET 0 · 임시 파일 0(로그는 메모리로만) · logs deploy/authentik-server --since=15m' ($global:CurlCalls.Count -eq 0 -and $global:TmpFiles.Count -eq 0 -and (Ev-First 'kubectl:logs:identity:deploy/authentik-server::cur:since=15m') -ge 0) }
$AKL = 'identity|deploy/authentik-server'
CaseV 'VAK-01' 'ak-ip: try1 public 2줄 · try2 forged 3줄 → lines=2/3 try1=public try2-xff=forged · 값 · 질의 · UA 출력 0' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}1" $IpDoc 'POST'), (AkReqLine "${MK12}2" $IpXff), (AkReqLine "${MK12}2" $IpXff 'POST'), (AkReqLine "${MK12}2" $IpXff 'POST'))) } 'v1 ak-ip lines=2/3 try1=public try2-xff=forged' -Extra $E_VAK -Group 'VAK' -Post $vakRead
CaseV 'VAK-02' 'ak-ip: 둘 다 사설(뭉침) → try1=private try2-xff=private' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpPriv), (AkReqLine "${MK12}2" $IpPriv))) } 'v1 ak-ip lines=1/1 try1=private try2-xff=private' -Extra $E_VAK -Group 'VAK'
CaseV 'VAK-03' 'ak-ip: 둘 다 공인(보존 · 위조 거부) → try1=public try2-xff=public' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}2" $IpDoc))) } 'v1 ak-ip lines=1/1 try1=public try2-xff=public' -Extra $E_VAK -Group 'VAK'
CaseV 'VAK-04' 'ak-ip: try2 안에서 분류 섞임(public + forged) → STOP ak-ip-mixed(try2)' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}2" $IpDoc), (AkReqLine "${MK12}2" $IpXff 'POST'))) } 'v1 ak-ip STOP ak-ip-mixed(try2)' -Extra $E_VAK -Group 'VAK'
CaseV 'VAK-04b' 'ak-ip: try1 안에서 분류 섞임 → STOP ak-ip-mixed(try1)' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}1" $IpPriv 'POST'), (AkReqLine "${MK12}2" $IpXff))) } 'v1 ak-ip STOP ak-ip-mixed(try1)' -Extra $E_VAK -Group 'VAK'
CaseV 'VAK-05' 'ak-ip: 시도 줄 0 → WAIT(60 s) → 다시 0 → lines=0/0 unknown 둘' 'ak-ip' { $n = & $akNoise; KLog $AKL @($n) } 'v1 ak-ip lines=0/0 try1=unknown try2-xff=unknown' -Extra $E_VAK -Group 'VAK' -Post { Check '잠 ≥ 60 s · 로그 2회' (@($global:SleepLog | Where-Object { [int]$_ -ge 60000 }).Count -ge 1 -and (Ev-Count 'kubectl:logs:identity:deploy/authentik-server') -eq 2) }
CaseV 'VAK-05b' 'ak-ip: 처음 0줄 → WAIT → 다시 읽으니 줄 → 분류' 'ak-ip' { $n = & $akNoise; $q = [System.Collections.Queue]::new(); $q.Enqueue(@($n)); $q.Enqueue(@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}2" $IpXff))); $global:Kube['logSeq'][$AKL] = $q } 'v1 ak-ip lines=1/1 try1=public try2-xff=forged' -Extra $E_VAK -Group 'VAK'
# (B2-3 변이 #23 사양 H — 60 초 다시 읽기의 WAIT 안내 줄(B2-1 바뀐 판정 줄 :487 — 운영자가 기다림을 아는 줄): VAK-05b + 안내 줄)
CaseV 'VAK-M02' 'ak-ip: 처음 0줄 → WAIT 안내 줄(try1=0 try2=0 · 60 초 뒤 한 번 더) → 다시 읽으니 줄 → 분류' 'ak-ip' { $n = & $akNoise; $q = [System.Collections.Queue]::new(); $q.Enqueue(@($n)); $q.Enqueue(@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}2" $IpXff))); $global:Kube['logSeq'][$AKL] = $q } 'v1 ak-ip lines=1/1 try1=public try2-xff=forged' -Extra $E_VAK -Group 'VAK' -Want @('WAIT 시도 줄 try1=0 try2=0')
CaseV 'VAK-05c' 'ak-ip: try2 만 0줄 → WAIT → 그대로 → try2-xff=unknown' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}1" $IpDoc 'POST'))) } 'v1 ak-ip lines=2/0 try1=public try2-xff=unknown' -Extra $E_VAK -Group 'VAK' -Post { Check '잠 ≥ 60 s' (@($global:SleepLog | Where-Object { [int]$_ -ge 60000 }).Count -ge 1) }
CaseV 'VAK-06' 'ak-ip: 요청 줄의 remote 없음(JSON) → unknown · (고침 2 — BJ-15) JSON 아닌 줄은 실행기 경로 · 인코딩 표식이 들어 있어도 요청 줄이 아니다(그 밖 표식 줄 — 수만) → try2 요청 줄 0 → WAIT(60 s) → unknown' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" -NoRemote), ('not json ' + $EXEC_PATH + '?query=t080ip%3D' + $MK12 + '2 ' + $IpDoc))) } 'v1 ak-ip lines=1/0 try1=unknown try2-xff=unknown' -Extra $E_VAK -Group 'VAK' -Want @('WAIT 시도 줄 try1=1 try2=0') -Post { Check '끝 줄 바로 앞 줄 = INFO other-marker-lines=1(JSON 아닌 표식 줄 — 수만 · 분류 0)' (SEq (Prev-Line) 'INFO other-marker-lines=1') "앞 줄 '$(Prev-Line)'"; Check '잠 ≥ 60 s · 로그 2회' (@($global:SleepLog | Where-Object { [int]$_ -ge 60000 }).Count -ge 1 -and (Ev-Count 'kubectl:logs:identity:deploy/authentik-server') -eq 2) }
CaseV 'VAK-06b' 'ak-ip: remote = 네 바이트 255(Authentik 기본값 — root/middleware.py:209) · IP 아님 → unknown' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IP['bcast']), (AkReqLine "${MK12}2" 'not-an-ip'))) } 'v1 ak-ip lines=1/1 try1=unknown try2-xff=unknown' -Extra $E_VAK -Group 'VAK'
CaseV 'VAK-06c' 'ak-ip: IPv4 사상 IPv6 의 위조 값 → forged(바이트 비교)' 'ak-ip' { $n = & $akNoise; $mx = V6 @() @(0xff, 0xff, 198, 51, 100, 23); [void]$global:ExtraSecrets.Add($mx); KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}2" $mx))) } 'v1 ak-ip lines=1/1 try1=public try2-xff=forged' -Extra $E_VAK -Group 'VAK'
CaseV 'VAK-07' 'ak-ip: 다른 표식 · 표식만(시도 번호 없음 — 표식 GET) 줄은 세지 않는다' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine 'zzzZZZ999zzz1' $IpPriv), (AkReqLine $MK12 $IpPriv), (AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}2" $IpXff))) } 'v1 ak-ip lines=1/1 try1=public try2-xff=forged' -Extra $E_VAK -Group 'VAK'
CaseV 'VAK-08' 'ak-ip: JT_V1_MARKER 꼴 아님 → FAIL arg(JT_V1_MARKER) · kubectl 0' 'ak-ip' { } 'v1 ak-ip FAIL arg(JT_V1_MARKER)' -Extra @{ JT_V1_MARKER = '/__t080-ip-short' } -Group 'VAK' -Post { Check 'kubectl 0' ($global:KubeCalls.Count -eq 0) }
CaseV 'VAK-09' 'ak-ip: server 로그 읽기 실패 → FAIL logs(authentik-server)' 'ak-ip' { [void]$global:Kube['logs'].Remove($AKL) } 'v1 ak-ip FAIL logs(authentik-server)' -Extra $E_VAK -Group 'VAK'
# (B2-3 변이 #23 — 두 번째 읽기 실패 갈래(첫 실행에서 살아남음))
CaseV 'VAK-M01' 'ak-ip: 처음 0줄 → WAIT(60 s) → 두 번째 로그 읽기 실패 → FAIL logs(authentik-server)(예외로 끝나지 않는다)' 'ak-ip' { $n = & $akNoise; $q = [System.Collections.Queue]::new(); $q.Enqueue(@($n)); $global:Kube['logSeq'][$AKL] = $q; [void]$global:Kube['logs'].Remove($AKL) } 'v1 ak-ip FAIL logs(authentik-server)' -Extra $E_VAK -Group 'VAK' -Want @('FAIL Authentik server 로그를 읽지 못했다(두 번째)')
CaseV 'VAK-R1' 'ak-ip 현실 꼴(2026.11.0): 요청 줄(remote) + 같은 시도의 「Created Event」 줄(풀린 표식 · remote 없음 · client_ip 만) → (고침 2 — BJ-15) 요청 줄로만 분류 = PASS 꼴 · 끝 줄 바로 앞 INFO other-marker-lines=2(수만 · 분류 0)' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkEventLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}1" $IpDoc 'POST'), (AkReqLine "${MK12}2" $IpXff), (AkEventLine "${MK12}2" $IpXff), (AkReqLine "${MK12}2" $IpXff 'POST'))) } 'v1 ak-ip lines=2/2 try1=public try2-xff=forged' -Extra $E_VAK -Group 'VAK' -Post { & $vakRead; Check '끝 줄 바로 앞 줄 = INFO other-marker-lines=2(Created Event 두 줄 — 수만 · 분류 0 · BJ-15)' (SEq (Prev-Line) 'INFO other-marker-lines=2') "앞 줄 '$(Prev-Line)'" }
# (고침 2 — BJ-15) 줄 고르기 = 실행기 요청 줄만(JSON event 가 /api/v3/flows/executor/ 로 시작 + 인코딩 표식 t080ip%3D<표식><시도>) · 같은 표식이 든 그 밖 줄 = INFO other-marker-lines=<n>(수만)
$vakOth = { param([int]$k) Check "끝 줄 바로 앞 줄 = INFO other-marker-lines=$k(요청 줄 밖 같은 표식 줄 — 수만 · 분류 0 · BJ-15)" (SEq (Prev-Line) "INFO other-marker-lines=$k") "앞 줄 '$(Prev-Line)'" }
$vakWait = { Check '잠 ≥ 60 s · 로그 2회(요청 줄 0 인 시도 = 0줄 갈래)' (@($global:SleepLog | Where-Object { [int]$_ -ge 60000 }).Count -ge 1 -and (Ev-Count 'kubectl:logs:identity:deploy/authentik-server') -eq 2) }
CaseV 'VAK-B1' 'ak-ip: try2 의 표식 줄이 Created Event 줄뿐(요청 줄 0) → 그 시도 = 0줄 갈래 → WAIT(60 s) → 다시 0 → try2-xff=unknown · INFO 수 = 마지막 읽기의 그 밖 표식 줄 2' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkEventLine "${MK12}1" $IpDoc), (AkEventLine "${MK12}2" $IpXff))) } 'v1 ak-ip lines=1/0 try1=public try2-xff=unknown' -Extra $E_VAK -Group 'VAK' -Want @('WAIT 시도 줄 try1=1 try2=0') -Post { & $vakOth 2; & $vakWait }
CaseV 'VAK-B1b' 'ak-ip: 두 시도 모두 Created Event 줄뿐(요청 줄 0) → WAIT(60 s) → 다시 0 → lines=0/0 unknown 둘 · INFO other-marker-lines=2' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkEventLine "${MK12}1" $IpDoc), (AkEventLine "${MK12}2" $IpXff))) } 'v1 ak-ip lines=0/0 try1=unknown try2-xff=unknown' -Extra $E_VAK -Group 'VAK' -Want @('WAIT 시도 줄 try1=0 try2=0') -Post { & $vakOth 2; & $vakWait }
CaseV 'VAK-B2' 'ak-ip: 요청 줄의 remote 없음 → unknown 그대로(같은 시도 Created Event 줄의 client_ip 로 메우지 않는다) · try2 는 요청 줄로 forged' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" -NoRemote), (AkEventLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}2" $IpXff), (AkEventLine "${MK12}2" $IpXff))) } 'v1 ak-ip lines=1/1 try1=unknown try2-xff=forged' -Extra $E_VAK -Group 'VAK' -Post { & $vakOth 2 }
CaseV 'VAK-B3' 'ak-ip: event 가 실행기 경로로 시작하지 않는 줄(같은 인코딩 표식 · remote 사설 — /if/flow/ 화면 경로)은 요청 줄이 아니다 → 그 밖 표식 줄 · 분류는 요청 줄로만' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}1" $IpPriv -Lead '/if/flow/default-authentication-flow/?query=t080ip%3D'), (AkReqLine "${MK12}2" $IpXff))) } 'v1 ak-ip lines=1/1 try1=public try2-xff=forged' -Extra $E_VAK -Group 'VAK' -Post { & $vakOth 1 }
CaseV 'VAK-B4' 'ak-ip: 실행기 경로 + 풀린 꼴(t080ip=<표식><시도> — 인코딩 %3D 아님 · remote 사설)은 요청 줄이 아니다 → 그 밖 표식 줄' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}1" $IpPriv -Lead ($EXEC_PATH + '?query=t080ip=')), (AkReqLine "${MK12}2" $IpXff))) } 'v1 ak-ip lines=1/1 try1=public try2-xff=forged' -Extra $E_VAK -Group 'VAK' -Post { & $vakOth 1 }
CaseV 'VAK-B5' 'ak-ip: 다른 표식 · 표식만(시도 번호 없음) 줄은 요청 줄로도 그 밖 표식 줄로도 세지 않는다(요청 줄 꼴 · Created Event 꼴 둘 다) → INFO other-marker-lines=0' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine 'zzzZZZ999zzz1' $IpPriv), (AkReqLine $MK12 $IpPriv), (AkEventLine 'zzzZZZ999zzz2' $IpPriv), (AkEventLine $MK12 $IpPriv), (AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}2" $IpXff))) } 'v1 ak-ip lines=1/1 try1=public try2-xff=forged' -Extra $E_VAK -Group 'VAK' -Post { & $vakOth 0 }
CaseV 'VAK-B6' 'ak-ip: 요청 줄끼리 분류가 섞임(try2 public + forged) + Created Event 줄 → STOP ak-ip-mixed(try2)(Created Event 줄은 섞임 판정에 들지 않는다) · INFO other-marker-lines=2' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkEventLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}2" $IpDoc), (AkReqLine "${MK12}2" $IpXff 'POST'), (AkEventLine "${MK12}2" $IpXff))) } 'v1 ak-ip STOP ak-ip-mixed(try2)' -Extra $E_VAK -Group 'VAK' -Want @('INFO other-marker-lines=2')
# (고침 3 — 확인 2 NIT) B7 = INFO 수는 마지막 읽기(60 초 다시 읽기에서 그 밖 표식 줄이 1 → 2 — 확인 2 탐침 VAK-Z6 을 하네스 줄 모양 AkReqLine · AkEventLine 으로 옮김) ·
#   B8 = 실행기 경로가 event 앞이 아닌 가운데에 오고 인코딩 표식이 함께 든 줄은 요청 줄이 아니다(경로 조건은 event 앞에서만 — StartsWith Ordinal · B3 은 경로가 아예 없는 줄)
CaseV 'VAK-B7' 'ak-ip: (고침 3) INFO 수 = 마지막 읽기 — 첫 읽기 그 밖 표식 줄 1(try1 Created Event) · try2 요청 줄 0 → WAIT(60 s) → 둘째 읽기 그 밖 줄 2(try2 Created Event 더함 · try2 요청 줄 0 그대로) → lines=1/0 try1=public try2-xff=unknown · INFO other-marker-lines=2(첫 읽기 수 1 아님) · INFO 줄 1개' 'ak-ip' { $n = & $akNoise; $q = [System.Collections.Queue]::new(); $q.Enqueue(@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkEventLine "${MK12}1" $IpDoc))); $q.Enqueue(@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkEventLine "${MK12}1" $IpDoc), (AkEventLine "${MK12}2" $IpXff))); $global:Kube['logSeq'][$AKL] = $q } 'v1 ak-ip lines=1/0 try1=public try2-xff=unknown' -Extra $E_VAK -Group 'VAK' -Want @('WAIT 시도 줄 try1=1 try2=0') -Post { & $vakOth 2; & $vakWait; Check 'INFO other-marker-lines 줄 정확히 1(두 번 읽어도 분류 판정 앞 한 번 — 마지막 읽기 수)' (@(([string]$global:LastText) -split "`n" | Where-Object { ([string]$_).Trim().StartsWith('INFO other-marker-lines=', [StringComparison]::Ordinal) }).Count -eq 1) }
CaseV 'VAK-B8' 'ak-ip: (고침 3) 실행기 경로가 event 앞이 아닌 가운데(앞에 scheme · host — 절대 URL 꼴)이고 인코딩 표식이 함께 든 줄(remote 사설)은 요청 줄이 아니다(경로는 event 앞에서만 — StartsWith) → 그 밖 표식 줄 · 분류는 요청 줄로만 → lines=1/1 public/forged · INFO 1' 'ak-ip' { $n = & $akNoise; KLog $AKL (@($n) + @((AkReqLine "${MK12}1" $IpDoc), (AkReqLine "${MK12}1" $IpPriv -Lead ('https://auth.joshuatech.dev' + $EXEC_PATH + '?query=t080ip%3D')), (AkReqLine "${MK12}2" $IpXff))) } 'v1 ak-ip lines=1/1 try1=public try2-xff=forged' -Extra $E_VAK -Group 'VAK' -Post { & $vakOth 1 }
CasePP 'PP-X01' '식별 뒤 302 가 실행기 밖 → STOP executor(redirect)' { $global:Pub['flow'] = 'redirect-elsewhere' } 'p1 probe STOP executor(redirect)'
CasePP 'PP-X02' '실행기가 같은 URL 302 만 되풀이 → FAIL executor(loop)' { $global:Pub['flow'] = 'loop' } 'p1 probe FAIL executor(loop)'
CasePP 'PP-X03' '실행기 200 비JSON → FAIL executor(unparsed)' { $global:Pub['flow'] = 'nonjson' } 'p1 probe FAIL executor(unparsed)'
CasePP 'PP-X04' '표식 GET curl 6 → FAIL marker(curl-exit=6)' { $global:Pub['mode'] = 'rc6' } 'p1 probe FAIL marker(curl-exit=6)'
CasePP 'PP-X05' '실행기 첫 GET curl 28 → FAIL executor(curl-exit=28)' { $global:Pub['modeSeq'].Enqueue('ok'); $global:Pub['modeSeq'].Enqueue('rc28') } 'p1 probe FAIL executor(curl-exit=28)'
}
finally {
  # 세션 설정 · PATH · KUBECONFIG · 저장한 환경 변수를 되돌린다(값은 출력하지 않는다)
  $global:WhatIfPreference = $OrigWhatIf
  $global:PSDefaultParameterValues = $OrigPSDPV.Clone()
  $env:PATH = $OrigPath
  Clear-EnvVar 'KUBECONFIG'
  foreach ($v in @(Get-ChildItem Env: | Where-Object { $_.Name -like 'VAULT_*' -or $_.Name -like 'JT_*' })) { Clear-EnvVar $v.Name }
  foreach ($k in @($SavedEnv.Keys)) { Set-EnvVar $k ([string]$SavedEnv[$k]) } }

# ---------------------------------------------------------------- 결과
if ($List) { $Listed | ForEach-Object { Write-Host $_ }; Write-Host ("사례 {0}개" -f $Listed.Count); exit 0 }
Write-Host "`n=== 결과 ==="
foreach ($r in $Results) { Write-Host ("{0} {1,-22} ({2,3}/{3,3}) {4}{5}" -f $(if ($r.pass) { 'PASS' } else { 'FAIL' }), $r.id, ($r.total - $r.failed), $r.total, $r.desc, $(if ($r.pass) { '' } else { "`n        ↳ " + $r.detail })) }
Write-Host "`n=== 묶음별(D7-8 행) ==="
foreach ($gname in @($Results | ForEach-Object { $_.group } | Select-Object -Unique)) {
  $rs = @($Results | Where-Object { SEq $_.group $gname }); $ok = @($rs | Where-Object { $_.pass }).Count
  Write-Host ("{0,-5} 사례 {1,3} · 초록 {2,3} · 빨강 {3,3}" -f $gname, $rs.Count, $ok, ($rs.Count - $ok)) }
Write-Host "`n=== 블록별(ST · 클립보드 사례 포함) ==="
foreach ($bname in @($BLOCKS.Keys)) {
  $rs = @($Results | Where-Object { SEq $_.blk $bname }); $ok = @($rs | Where-Object { $_.pass }).Count
  Write-Host ("{0,-3} 사례 {1,3} · 초록 {2,3} · 빨강 {3,3}" -f $bname, $rs.Count, $ok, ($rs.Count - $ok)) }
$cases = $Results.Count
$casePass = @($Results | Where-Object { $_.pass }).Count
$checks = 0; $checkFail = 0; foreach ($r in $Results) { $checks += $r.total; $checkFail += $r.failed }
Write-Host ("사례 PASS {0} / {1}" -f $casePass, $cases)
Write-Host ("단언 PASS {0} / {1}   (실물 vault · kubectl · 클립보드 · 콘솔 입력 0 · 실행 ID $RunId)" -f ($checks - $checkFail), $checks)
Write-Host ("실행 시간 {0:N1}초" -f $Clock.Elapsed.TotalSeconds)
if ($casePass -ne $cases -or $checkFail -gt 0) { exit 1 }
exit 0
