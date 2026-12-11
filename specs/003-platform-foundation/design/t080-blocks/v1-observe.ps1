& {
  # ===== T080 블록 V — 관찰(에이전트 · agent-view · 쓰기 0 · 비밀 0): 모드 g1 · g2 · ip-probe · ip · x · ak-ip =====
  # 설계: specs/003-platform-foundation/design/t080-design.md D7-1 · D7-7(이 블록) · D9 L1 · L8 · L13 · L15 · L16 · LX3 · LX5 · LX11 · D10 1 · D11 · C-19 · C-25 · C-29 · C-30 ·
  #   BJ-5(조각 ⓓ 컨트롤러 결정) · r5(Q2′ 2026.11.0 · Q4′ bootstrap 정리 · QJ-2 · QJ-3 · U-6 (가)) · r5b(C5-3 · QJ-7′).
  # 실행(에이전트 셸 · agent-view 8h 토큰 kubeconfig): $env:KUBECONFIG='<agent-view 단일 파일>'; $env:JT_V1_MODE='g1|g2|ip-probe|ip|x|ak-ip'(ip · ak-ip 는 + $env:JT_V1_MARKER='<표식>' ·
  #   x 는 + $env:JT_V1_XPHASE='prune-pending|pruned|purged' — purged 는 + $env:JT_V1_SINCE='<LX9 X2 INFO put-at 그대로>' · $env:JT_V1_XREV='<LX5 INFO revision 줄의 server=<n> worker=<n>>');
  #   pwsh -NoProfile -File '<이 파일의 절대 경로>' — 입력 정지점 0 · Vault · 클립보드 0 · Secret · exec 0 · 인자 판정은 게이트 · HTTP 앞(꼴이 아니면 FAIL arg(<이름>) · 호출 0)
  # 게이트(모든 모드 — tests/platform/identity.tests.ps1 gate-1..3 과 같은 규칙): kubectl 첫 해석 = Application(함수 · 별칭 가림 = STOP) · KUBECONFIG = 있는 단일 파일(없음 · 경로 목록 ·
  #   없는 파일 = STOP — 경로 값은 내지 않는다) · kubectl auth whoami = system:serviceaccount:kube-system:agent-view(다르면 STOP — 이름은 내지 않는다)
  # kubectl: 동사 = get(-o json) · logs · top · auth whoami 뿐 · 모든 호출에 --request-timeout=30s · port-forward 는 g1 · x 가 함께 쓰는 Start-Process 한 곳($pfOpen — BJ-5 ①)
  # g1(L8 — 머지 뒤 배포 판정 · 항목 9): ① Application platform-authentik(operation Running = WAIT · Failed/Error = FAIL · OutOfSync = WAIT · Progressing = WAIT · 그 밖 health = FAIL)
  #   ② ns identity ExternalSecret 넷 Ready(아니면 FAIL — 시드 · 경로) ③ Deployment 둘 Available(아니면 WAIT · ProgressDeadlineExceeded = FAIL — C-27)
  #   ④ 파드 구성 요소마다 1(아니면 WAIT) · 재시작 수 · 이미지 digest = AK_IMAGE_PINS 2026.11.0 값(인덱스 digest — spec 이미지 · imageID 둘 다 · BJ-5 ④ · imageID 가 플랫폼 digest 로
  #     나오면 라이브가 알려 준다)
  #   ⑤ 이벤트 수(FailedMount · BackOff · Unhealthy · violates PodSecurity — 이름 · 수만 · PodSecurity > 0 = FAIL)
  #   ⑥ bootstrap 판정(worker 에서 Configuring … 이 있는 가장 이른 컨테이너 — restartCount ≥ 1 이면 --previous 먼저): Instance is already setup(2026.11.0 문구 — QJ-2) = STOP
  #     oobe-preempted · Blueprint invalid · Failed to apply bootstrap blueprint = FAIL · Configuring 0 + Ready 전 = WAIT · Ready = FAIL bootstrap-not-started ·
  #     ReplicaSet 리비전 1 아님 · restartCount ≥ 2 · restartCount 1 의 --previous 못 읽음 = [env] → S0(판정 셋 밖의 유일한 끝 줄 — P-43 e · B2R2-5) ·
  #     ReplicaSet 목록 읽기 실패 = FAIL replicasets-get · 리비전 못 읽음 = FAIL worker-revision(unknown)(B2R2-2)
  #   ⑦ 로그 패턴(server · worker 지금 컨테이너 · --since=24h · 패턴별 수만 — 원문 출력 0) — 오류 여섯(db-permission · db-extension · blueprint-error · tls · kube-api · base-url) > 0 = FAIL ·
  #     JIT 경고(Failed to disable PostgreSQL JIT)는 수만 세어 끝 줄 바로 앞 INFO jit-disable-failed server=<n> worker=<n>(판정 바뀜 0 — QJ-7′)
  #   ⑧ port-forward(Start-Process kubectl port-forward --address 127.0.0.1 -n identity svc/authentik-server :9000 — 로컬 포트 동적 · 표준 출력 「Forwarding from 127.0.0.1:<포트>」에서 읽는다
  #     (빈 파일 = Get-Content 출력 없음 → 배열로 받아 이어 붙인다 — B2R2-1) · 「pod is not running」 = WAIT · 그 밖 종료 = FAIL port-forward(exit) · finally 가 Kill) →
  #     Setup 1차 GET /(Location 경로 /setup = 30 초 뒤 1회 → 다시 /setup = STOP oobe-open) · 2차 HEAD /setup(503 기대 · 200 = 20 초 뒤 1회 → 다시 200 = STOP setup-open — QJ-3)
  #   ⑨ /-/health/live/ · /-/health/ready/ 200(503 = WAIT · ready 는 10 초 뒤 1회) · 정보: kubectl top pod -n identity · top node(VD-T080-mem)
  # g2(L13 관문 부분 · L15 — 항목 5): ① Traefik 관문(D10 1 — observedGeneration = generation · updatedReplicas = replicas = availableReplicas(아니면 WAIT) · 실행 파드 = selector
  #   matchLabels 로 고른 파드(matchExpressions = FAIL) · 종료 중 파드 = WAIT · 판 = containerStatuses[].image 태그 ≥ 3.7.18(태그 없음 = FAIL) · imageID 는 기록만)
  #   → 관문 줄 INFO gate traefik=<PASS|WAIT|FAIL>(관문 찾음 가운데 STOP → FAIL → WAIT — 끝 줄과 같은 규칙 · B2R2-3)
  #   ② Ingress authentik host auth.joshuatech.dev(없음 = WAIT ingress-absent — L13 은 G2 전이라 이 끝 줄 + 관문 줄 PASS 가 기대 · 관문 줄과 끝 줄을 함께 본다)
  #   ③ – ⑤ 공개 GET /(302 · Location /if/ · /flows/ — /setup = STOP oobe-open) · HEAD /setup(503 — 200 = STOP setup-open) · GET /-/health/live/(200) · cf-cache-status 기록
  # ip-probe(L1 — 측정): 표식 /__t080-ip-<무작위 12> 로 공개 GET 정확히 1회(자격 0 · G1 = Traefik 404 · G2 = Authentik 404 — 4xx 라 액세스 로그에 남는다) → v1 ip-probe DONE marker=<표식>
  # ip(L1 · L16 — 판정 · 공개 요청 0): kubectl -n kube-system logs deploy/traefik --since=15m 을 메모리로만 → 표식이 든 줄 1 = 분류 둘 · 0 = 60 초 뒤 1회 → 다시 0 = unknown · 2 이상 = STOP
  #   필드(infra/bootstrap/traefik-config.yaml:185–196 — access format json · statuscodes 400-599 · headers defaultmode drop · CF-Connecting-IP keep): ClientHost · request_CF-Connecting-IP —
  #   Traefik 이 헤더 키를 Go 정규형(request_Cf-Connecting-Ip)으로 낼 수 있어 대소문자 무관 속성 조회로 둘 다 받는다(라이브 V ip 가 확인) · 줄 원문 · IP · 질의 · UA 출력 0
  # x(LX3 · LX5 · LX11 — bootstrap 정리 관찰 · 판정 · GET 만): 아래 x 절 머리 주석 ① – ⑤ · ②′ · ③′(설계 D7-7 x · r5 고침 〔VA5-7〕 · 〔VB5-6〕 · 〔VB5-14〕)
  # ak-ip(L16 — 판정 · 공개 요청 0 · U-6 (가)): 블록 P probe 의 실행기 질의 표식이 든 Authentik server 실행기 요청 줄의 remote 만 분류 · 같은 표식의 그 밖 줄은 수만(고침 2 — BJ-15 ·
  #   아래 ak-ip 절 머리 주석)
  # 끝 줄: v1 g1 PASS 9/9 | v1 g2 PASS 5/5 | v1 ip-probe DONE marker=<표식> | v1 ip marker-lines=<n> clienthost=<private|public|unknown> cf-connecting-ip=<present|absent|unknown> |
  #   v1 x PASS <prune-pending|pruned|purged>(바로 앞 INFO revision server=<n> worker=<n>) | v1 ak-ip lines=<n1>/<n2> try1=<forged|private|public|unknown> try2-xff=<같은 넷>
  #   (바로 앞 INFO other-marker-lines=<n> — 고침 2 · BJ-15) |
  #   v1 <모드> WAIT|FAIL|STOP <분류>(찾은 것 가운데 STOP → FAIL → WAIT 순 — STOP 이 가려지지 않게) | [env] <first-container-log-unavailable|first-pod-replaced> → S0(g1 · 그 밖 찾음 0 일 때) |
  #   모드 인자 오류 = v1 - FAIL arg(JT_V1_MODE) — 분류 이름은 하네스가 정확한 문자열로 대조한다(BJ-5 ⑥)
  # 로그 문구(Authentik 2026.11.0 원문 — 로컬 사본 · 설계 D7-7 · 〔q2p R4〕): core/setup/signals.py:16–20(base-url) · :33 · :39 · :53 · :58 · lifecycle/migrate.py:61 · :72 · :179 ·
  #   blueprints/v1/tasks.py:132 · :138 · outposts/tasks.py:96(:174 는 작업 메시지라 표준 출력에 없다 — 아래 $logPats 주석 · 리뷰 B2R2-4) · lifecycle/system_migrations/disable_jit.py:21–29 ·
  #   Setup 경로 /setup · HEAD 503(core/urls.py:75–79 · core/setup/views.py:42–52 · views/interface.py:45–46) · health(root/urls.py:56–57)
  #   ⚠ 판 올림마다 위 문구 · 줄을 새 판 원문으로 다시 대조한다 — 특히 음성 판정 문구(Instance is already setup)는 바뀌면 fail-open 이다(R-26)
  # 모의 하네스: pwsh -NoProfile -File <저장소>/specs/003-platform-foundation/design/t080-blocks/harness.ps1 -Work <스크래치> -Only 'VG1-*,VG2-*,VIP-*,VX-*,VAK-*,CB-V-*,ST-*-V,ST-static-V,ST-adminsys'
  Set-PSDebug -Off
  $ErrorActionPreference = 'Stop'
  $WarningPreference = 'Continue'
  $PSNativeCommandUseErrorActionPreference = $false
  $WhatIfPreference = $false
  $ConfirmPreference = 'High'
  $PSDefaultParameterValues = @{}
  Set-StrictMode -Version 3.0
  $akBase = 'https://auth.joshuatech.dev'
  $akHost = 'auth.joshuatech.dev'
  $akPin = 'sha256:2621c13c611ef730d1c8bbc807bd4d7e2e786738347352f1c9cc05dcbd005398'
  $avUser = 'system:serviceaccount:kube-system:agent-view'
  # x ③: 두 Deployment 파드 템플릿 env 이름 = 정확히 이 일곱(계약 「(T080)」 줄 AK_ENV_NAMES 의 사본 — 설계 D5-2 · PR-D 뒤 worker 도 같다 · 바꿀 때는 계약 먼저)
  $akEnvNames = @('AUTHENTIK_POSTGRESQL__SSLMODE', 'AUTHENTIK_POSTGRESQL__SSLROOTCERT', 'AUTHENTIK_POSTGRESQL__PASSWORD', 'AUTHENTIK_SECRET_KEY', 'AUTHENTIK_OUTPOSTS__DISCOVER', 'AUTHENTIK_WEB__BASE_URL', 'AUTHENTIK_DISABLE_STARTUP_ANALYTICS')
  # ak-ip: 블록 P probe 둘째 시도의 X-Forwarded-For 문서용 값(RFC 5737) — remote 가 이 바이트면 forged
  $xffIp = '198.51.100.23'
  $mode = '-'
  $pfx = 'v1 -'
  $end = ''
  $stage = 'start'
  $tmp = ''
  $tmps = [System.Collections.ArrayList]::new()
  $pf = $null
  $errTop = $null
  if ($Error.Count -gt 0) { $errTop = $Error[0] }
  try {
    # ---------- 헬퍼(값을 출력하지 않는다) ----------
    $eq = { param($a, $b) [string]::Equals([string]$a, [string]$b, [StringComparison]::Ordinal) }
    $has = { param($list, $x) foreach ($i in @($list)) { if (& $eq $i $x) { return $true } }; $false }
    $prop = { param($o, $n)
      if ($null -eq $o) { return $null }
      $p = $o.PSObject.Properties[$n]
      if ($null -eq $p) { return $null }
      $p.Value }
    $parseJson = { param($lines)
      $t = (@($lines) | ForEach-Object { [string]$_ }) -join "`n"
      if ([string]::IsNullOrWhiteSpace($t)) { return $null }
      try { $t | ConvertFrom-Json -DateKind String } catch { $null } }
    $clean = { param($s) $t = ([string]$s) -replace '\p{Cc}', '?'; if ($t.Length -gt 80) { $t = $t.Substring(0, 80) + '…' }; $t }
    $tilde = { param($s)
      $s = [string]$s
      if ([string]::IsNullOrEmpty($s)) { return '(경로 없음)' }
      if (-not [string]::IsNullOrEmpty($HOME) -and $s.StartsWith($HOME, [StringComparison]::OrdinalIgnoreCase)) { return '~' + $s.Substring($HOME.Length) }
      $s }
    $show = { param($v) if ($null -eq $v -or ([string]$v).Length -eq 0) { return '(빈 값)' }; & $clean $v }
    # ---------- 공용 함수(블록 P 와 같은 바이트 — $pubReq · $edge · $mkMarker · $locPath · $ipParse · $ipKind · 하네스가 대조한다) ----------
    # 공개 호스트 요청 1회 — curl.exe(첫 인자 -q · --max-time 20 · --proto =https · 자격 헤더 0 · 리다이렉트 따라가지 않음) · 본문은 임시 파일($tmp) → 판정 키만 ·
    #   쿠키 jar($jar — 임시 파일) · X-Forwarded-For($xff — 문서용 값) · 요청 본문($body — JSON · stdin(--data-binary @-) 이라 argv 에 값 0 · 있으면 POST). V 는 jar · xff · body 를 쓰지 않는다.
    #   돌려주는 것 = rc · code · cfm(cf-mitigated 헤더 값) · loc(Location) · cache(cf-cache-status) · json
    $pubReq = { param($method, $path, $jar, $body, $xff)
      Clear-Content -LiteralPath $tmp
      $ca = @('-q', '-sS', '--max-time', '20', '--proto', '=https', '-o', $tmp, '-w', '%{http_code}\n%header{cf-mitigated}\n%header{location}\n%header{cf-cache-status}\n')
      if ($jar) { $ca += @('-c', $jar, '-b', $jar) }
      if ($xff) { $ca += @('-H', ('X-Forwarded-For: ' + $xff)) }
      if (& $eq $method 'HEAD') { $ca += '-I' }
      if ($null -ne $body) { $ca += @('-H', 'Content-Type: application/json', '--data-binary', '@-') }
      $ca += ($akBase + $path)
      if ($null -ne $body) { $out = @($body | curl.exe @ca 2>$null) } else { $out = @(curl.exe @ca 2>$null) }
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      $w = @(@($out) | ForEach-Object { ([string]$_).TrimEnd("`r") })
      $out = $null
      $code = ''
      $cfm = ''
      $loc = ''
      $cache = ''
      if ($rc -eq 0 -and $w.Count -ge 1) { $code = $w[0].Trim() }
      if ($rc -eq 0 -and $w.Count -ge 2) { $cfm = $w[1].Trim() }
      if ($rc -eq 0 -and $w.Count -ge 3) { $loc = $w[2].Trim() }
      if ($rc -eq 0 -and $w.Count -ge 4) { $cache = $w[3].Trim() }
      $w = $null
      if ($code -cnotmatch '\A[0-9]{3}\z') { return [pscustomobject]@{ rc = $rc; code = ''; cfm = ''; loc = ''; cache = ''; json = $null } }
      $txt = Get-Content -Raw -LiteralPath $tmp
      $j = $null
      if (-not [string]::IsNullOrWhiteSpace([string]$txt)) { try { $j = ([string]$txt) | ConvertFrom-Json -DateKind String } catch { $j = $null } }
      $txt = $null
      [pscustomobject]@{ rc = $rc; code = $code; cfm = $cfm; loc = $loc; cache = $cache; json = $j } }
    # 공개 응답의 엣지 판정(D7-1 — cf-mitigated · 429 · 52x 를 판정 셋으로 먼저 가른다) — 돌려주는 것 = 찾음(kind · what) 또는 $null(엣지 통과)
    $edge = { param($r, $what)
      if ($r.rc -ne 0) { return [pscustomobject]@{ kind = 'FAIL'; what = "$what(curl-exit=$($r.rc))" } }
      if ($r.cfm.Length -gt 0) { return [pscustomobject]@{ kind = 'STOP'; what = 'edge-blocked' } }
      if (& $eq $r.code '429') { return [pscustomobject]@{ kind = 'WAIT'; what = 'rate-limited' } }
      if ($r.code -cmatch '\A52[0-9]\z') { return [pscustomobject]@{ kind = 'FAIL'; what = "origin-52x($($r.code))" } }
      $null }
    # 표식 경로(비밀 아님): /__t080-ip-<영숫자 12> — RandomNumberGenerator 바이트 mod 62(알파벳은 실행 중에 만든다)
    $mkMarker = {
      $al = (-join [char[]](65..90)) + (-join [char[]](97..122)) + (-join [char[]](48..57))
      $rb = [Security.Cryptography.RandomNumberGenerator]::GetBytes(12)
      '/__t080-ip-' + (-join @($rb | ForEach-Object { $al[[int]$_ % 62] })) }
    # Location · redirect 대상의 경로만(질의 · 조각 · 호스트를 뗀다)
    $locPath = { param($l)
      $m = [regex]::Match([string]$l, '\A(?:https?://[^/?#]+)?(/[^?#]*)')
      if (-not $m.Success) { return '' }
      $m.Groups[1].Value }
    # IP 문자열 → 바이트(IPv4 4 · IPv6 16 · IPv4 사상 IPv6 는 IPv4 로) — 점 넷 꼴 또는 콜론이 든 꼴만 받는다(IPAddress.TryParse 는 「10」 같은 축약도 받는다) · 그 밖 = $null
    $ipParse = { param($s)
      $s = [string]$s
      $ok = ($s -cmatch '\A[0-9]{1,3}(\.[0-9]{1,3}){3}\z') -or ($s.Contains(':') -and $s -cmatch '\A[0-9A-Fa-f:.]{2,45}\z')
      if (-not $ok) { return $null }
      $ip = $null
      if (-not [System.Net.IPAddress]::TryParse($s, [ref]$ip)) { return $null }
      if ($ip.IsIPv4MappedToIPv6) { $ip = $ip.MapToIPv4() }
      , [byte[]]$ip.GetAddressBytes() }
    # 바이트 → private | public | unknown(BJ-5 ⑧ — 바이트 · 정수 비교만 · 점 꼴 · 콜론 꼴 리터럴 0):
    #   IPv4 사설 = RFC 1918 셋(10/8 — 클러스터 파드 · 서비스 대역 10.42/16 · 10.43/16 이 그 안 · infra/bootstrap/host-prep.sh:38–39 · 172.16/12 · 192.168/16) · 100.64/10 · 127/8 · 169.254/16
    #   IPv6 사설 = 고유 로컬(첫 바이트 FC · FD — /7) · 링크 로컬(FE 다음 바이트 80–BF — /10) · 루프백(앞 15 바이트 0 · 끝 1) ·
    #   판별 실패 = 바이트 없음 · 네 바이트 모두 255(Authentik 이 IP 를 못 정할 때 넣는 값 — root/middleware.py:201)
    $ipKind = { param($b)
      if ($null -eq $b) { return 'unknown' }
      $b = [byte[]]$b
      if ($b.Length -eq 4) {
        if ($b[0] -eq 255 -and $b[1] -eq 255 -and $b[2] -eq 255 -and $b[3] -eq 255) { return 'unknown' }
        if ($b[0] -eq 10) { return 'private' }
        if ($b[0] -eq 172 -and $b[1] -ge 16 -and $b[1] -le 31) { return 'private' }
        if ($b[0] -eq 192 -and $b[1] -eq 168) { return 'private' }
        if ($b[0] -eq 100 -and $b[1] -ge 64 -and $b[1] -le 127) { return 'private' }
        if ($b[0] -eq 127) { return 'private' }
        if ($b[0] -eq 169 -and $b[1] -eq 254) { return 'private' }
        return 'public' }
      if ($b.Length -eq 16) {
        if (($b[0] -band 0xFE) -eq 0xFC) { return 'private' }
        if ($b[0] -eq 0xFE -and ($b[1] -band 0xC0) -eq 0x80) { return 'private' }
        $z = $true
        for ($i = 0; $i -lt 15; $i++) { if ($b[$i] -ne 0) { $z = $false } }
        if ($z -and $b[15] -eq 1) { return 'private' }
        return 'public' }
      'unknown' }
    # ---------- V 전용 ----------
    # ak-ip 분류(값 출력 0): forged = 위조로 보낸 문서용 값($xffIp)과 같은 바이트(IPv4 사상 IPv6 도 — $ipParse 가 IPv4 로 바꾼다) · 그 밖 = $ipKind
    $ipClass = { param($s)
      $b = & $ipParse $s
      if ($null -eq $b) { return 'unknown' }
      $xb = & $ipParse $xffIp
      if (& $eq ((@($b) | ForEach-Object { [string]$_ }) -join '.') ((@($xb) | ForEach-Object { [string]$_ }) -join '.')) { return 'forged' }
      [string](& $ipKind $b) }
    # kubectl 한 번(읽기만 · 모든 호출에 --request-timeout=30s · 오류 출력은 버린다 · 출력 0) — 돌려주는 것 = rc · lines(표준 출력 줄 — 메모리에만)
    $kube = { param([string[]]$a)
      $o = @(kubectl @a '--request-timeout=30s' 2>$null)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      [pscustomobject]@{ rc = $rc; lines = $o } }
    # get -o json(이름이 없으면 목록) → 해석한 객체 · 실패 = $null
    $kget = { param($ns, $what, $name)
      $a = @('-n', $ns, 'get', $what)
      if ($name) { $a += $name }
      $a += @('-o', 'json')
      $r = & $kube $a
      if ($r.rc -ne 0) { return $null }
      & $parseJson $r.lines }
    $finds = [System.Collections.ArrayList]::new()
    $take = { param($kind, $what) [void]$finds.Add([pscustomobject]@{ kind = [string]$kind; what = [string]$what }); Write-Host "$kind $what" }
    # 끝 줄 고르기: 찾은 것($from 번째부터) 가운데 STOP → FAIL → WAIT 순(STOP 이 FAIL · WAIT 에 가려지지 않게) · 없으면 $null —
    #   g2 관문 줄(INFO gate traefik=…)도 관문 찾음만 넘겨 같은 규칙으로 고른다(리뷰 B2R2-3 — 전에는 첫 찾음이라 WAIT 가 FAIL 을 가렸다)
    $pickEnd = { param([int]$from = 0)
      foreach ($kd in @('STOP', 'FAIL', 'WAIT')) { for ($j = $from; $j -lt $finds.Count; $j++) { if (& $eq $finds[$j].kind $kd) { return $finds[$j] } } }
      $null }
    $hasPat = { param($lines, $pats) foreach ($l in @($lines)) { $s = [string]$l; foreach ($p in @($pats)) { if ($s.Contains([string]$p)) { return $true } } }; $false }
    $cntPat = { param($lines, $pats) $n = 0; foreach ($l in @($lines)) { $s = [string]$l; foreach ($p in @($pats)) { if ($s.Contains([string]$p)) { $n++; break } } }; $n }
    # 라벨 선택(matchLabels 의 키 · 값이 모두 Ordinal 로 같아야 한다)
    $lblMatch = { param($labels, $sel)
      if ($null -eq $labels -or $null -eq $sel) { return $false }
      foreach ($k in @($sel.PSObject.Properties)) {
        $hit = $false
        foreach ($l in @($labels.PSObject.Properties)) { if ((& $eq $l.Name $k.Name) -and (& $eq ([string]$l.Value) ([string]$k.Value))) { $hit = $true } }
        if (-not $hit) { return $false } }
      $true }
    # 이미지 참조의 태그 → 판(주 · 부 · 수) · 태그 없음(digest 만) · 판 꼴 아님 = $null — 가르기는 [char] 꼴(Ordinal · 문자열 꼴은 현재 문화권 비교라 th-TH 에서 0 · 길이 — 리뷰 FB-8)
    $tagVer = { param($img)
      $s = [string]$img
      $at = $s.IndexOf([char]'@')
      if ($at -ge 0) { $s = $s.Substring(0, $at) }
      $sl = $s.LastIndexOf([char]'/')
      if ($sl -ge 0) { $s = $s.Substring($sl + 1) }
      $c = $s.LastIndexOf([char]':')
      if ($c -lt 0) { return $null }
      $m = [regex]::Match($s.Substring($c + 1), '\A[vV]?([0-9]{1,4})\.([0-9]{1,4})\.([0-9]{1,4})')
      if (-not $m.Success) { return $null }
      , @([int]$m.Groups[1].Value, [int]$m.Groups[2].Value, [int]$m.Groups[3].Value) }
    $verGe = { param($v, $min) for ($i = 0; $i -lt 3; $i++) { if ($v[$i] -gt $min[$i]) { return $true }; if ($v[$i] -lt $min[$i]) { return $false } }; $true }
    # port-forward 너머 요청 1회 — curl.exe(-q · --max-time 20 · --proto =http · 127.0.0.1 만 · 자격 0 · 본문은 임시 파일로 버린다) — 돌려주는 것 = rc · code · loc
    $locReq = { param($method, $path)
      Clear-Content -LiteralPath $tmp
      $ca = @('-q', '-sS', '--max-time', '20', '--proto', '=http', '-o', $tmp, '-w', '%{http_code}\n%header{location}\n')
      if (& $eq $method 'HEAD') { $ca += '-I' }
      $ca += ($base + $path)
      $out = @(curl.exe @ca 2>$null)
      $rc = $LASTEXITCODE
      $global:LASTEXITCODE = 0
      $w = @(@($out) | ForEach-Object { ([string]$_).TrimEnd("`r") })
      $out = $null
      $code = ''
      $loc = ''
      if ($rc -eq 0 -and $w.Count -ge 1) { $code = $w[0].Trim() }
      if ($rc -eq 0 -and $w.Count -ge 2) { $loc = $w[1].Trim() }
      if ($code -cnotmatch '\A[0-9]{3}\z') { $code = '' }
      [pscustomobject]@{ rc = $rc; code = $code; loc = $loc } }
    $locBad = { param($r, $what)
      if ($r.rc -eq 7) { return [pscustomobject]@{ kind = 'WAIT'; what = 'port-forward-not-running' } }
      if ($r.rc -ne 0 -or $r.code.Length -eq 0) { return [pscustomobject]@{ kind = 'FAIL'; what = "$what(curl-exit=$($r.rc))" } }
      $null }
    # port-forward 하나(g1 ⑧ · x ⑤ 가 같은 함수를 쓴다 — Start-Process 는 이 한 곳 · 로컬 포트 동적 · 표준 출력 · 오류 = 부르는 쪽의 임시 파일 $pfOut · $pfErr) —
    #   돌려주는 것 = 프로세스 객체(부르는 쪽이 $pf 에 둔다 — finally 가 $pf.Kill() 로 멈춘다)
    $pfOpen = { Start-Process -FilePath 'kubectl' -ArgumentList @('port-forward', '--address', '127.0.0.1', '-n', 'identity', 'svc/authentik-server', ':9000') -NoNewWindow -PassThru -RedirectStandardOutput $pfOut -RedirectStandardError $pfErr }
    # 포트 읽기(표준 출력 「Forwarding from 127.0.0.1:<포트> -> 9000」 · 200 ms × 50) — 실물 Get-Content -Raw 는 빈 파일에 아무것도 내지 않는다(AutomationNull —
    #   [string] 으로 감싸 .NET 메서드에 넘기면 null · 그 값의 메서드 호출도 예외) — Start-Process 직후 첫 폴링 · 오류 없이 끝난 프로세스의 오류 파일이 그 꼴이라
    #   배열로 받아 이어 붙인다(늘 문자열 — 리뷰 B2R2-1) · 돌려주는 것 = 포트(못 읽음 = '' — 그 자리에서 찾음을 남긴다)
    $pfPort = {
      $pt = ''
      for ($i = 0; $i -lt 50; $i++) {
        $pfTxt = @(Get-Content -Raw -LiteralPath $pfOut) -join ''
        $fm2 = [regex]::Match($pfTxt, 'Forwarding from 127\.0\.0\.1:([0-9]{1,5}) -> 9000')
        if ($fm2.Success) { $pt = $fm2.Groups[1].Value; break }
        if ($pf.HasExited) { break }
        Start-Sleep -Milliseconds 200 }
      if ($pt.Length -eq 0) {
        $et = @(Get-Content -Raw -LiteralPath $pfErr) -join ''
        if ($pf.HasExited -and $et.Contains('pod is not running')) { & $take 'WAIT' 'port-forward-pod-not-running' }
        elseif ($pf.HasExited) { & $take 'FAIL' 'port-forward(exit)' }
        else { & $take 'FAIL' 'port-forward(no-forwarding-line)' }
        $et = $null }
      $pt }
    # Setup 판정(g1 ⑧ · x ⑤ 같은 함수 — 부르는 쪽이 $base · $tmp 를 정한 뒤): 1차 GET / 의 Location 경로(/setup = 30 초 뒤 1회 → 다시 /setup = STOP oobe-open) ·
    #   2차 HEAD /setup(503 기대 · 503 만으로는 판정하지 않는다 — initial-setup 흐름이 아직 없을 때도 503 · core/setup/views.py:47–52) — 200 이면 20 초 뒤 한 번 더 보고
    #   그래도 200 = STOP setup-open(QJ-3: 2026.11.0 은 Setup 플래그를 프로세스 메모리 캐시로 읽고 만료 뒤 첫 접근도 옛 값을 돌려준 뒤 뒤에서 갱신한다 —
    #   admin/flags.py · admin/utils.py:8 · root/cache.py:25–30 — 그 프로세스가 bootstrap 전에 캐시했다면 첫 200 이 거짓일 수 있고 다시 보면 맞다 · 관찰만 늦다)
    #   돌려주는 것 = 통과 여부($true = 찾음 0)
    $setupJudge = {
      $sOk = $true
      $s1 = & $locReq 'GET' '/'
      $lp = [string](& $locPath $s1.loc)
      if ((& $eq $s1.code '302') -and (& $eq $lp '/setup')) {
        Write-Host 'WAIT GET / → /setup — Setup 캐시일 수 있다(추론) · 30 초 뒤 한 번 더 본다'
        Start-Sleep -Seconds 30
        $s1 = & $locReq 'GET' '/'
        $lp = [string](& $locPath $s1.loc) }
      $x = & $locBad $s1 'root'
      if ($null -ne $x) { & $take $x.kind $x.what; $sOk = $false }
      elseif (-not (& $eq $s1.code '302')) { & $take 'FAIL' "root($($s1.code))"; $sOk = $false }
      elseif (& $eq $lp '/setup') { & $take 'STOP' 'oobe-open'; $sOk = $false }
      elseif (-not ($lp.StartsWith('/if/', [StringComparison]::Ordinal) -or $lp.StartsWith('/flows/', [StringComparison]::Ordinal))) { & $take 'FAIL' 'root-location'; $sOk = $false }
      $s2 = & $locReq 'HEAD' '/setup'
      if (& $eq $s2.code '200') {
        Write-Host 'WAIT HEAD /setup 200 — Setup 캐시(프로세스별 · 만료 뒤 첫 접근도 옛 값)일 수 있다 · 20 초 뒤 한 번 더 본다(QJ-3)'
        Start-Sleep -Seconds 20
        $s2 = & $locReq 'HEAD' '/setup' }
      $x = & $locBad $s2 'setup'
      if ($null -ne $x) { & $take $x.kind $x.what; $sOk = $false }
      elseif (& $eq $s2.code '200') { & $take 'STOP' 'setup-open'; $sOk = $false }
      elseif (-not (& $eq $s2.code '503')) { & $take 'FAIL' "setup($($s2.code))"; $sOk = $false }
      Write-Host "INFO setup root=$(& $show $lp) head=$(& $show $s2.code)"
      $sOk }
    # x ②′(purged): ES authentik-secret-key 의 status.refreshTime(RFC 3339 — 초 아래는 버린다) > JT_V1_SINCE(초로 올린 값 $sinceS) 이면 LX9 뒤에 다시 읽었다 —
    #   못 읽음 · 꼴 아님 = $false(다시 읽음으로 본다 — WAIT 쪽). ESO 가 동기화를 마친 때를 refreshTime 에 적는다는 것은 추론(설계 D7-7 ②′)
    $esFresh = { param($l)
      $e = @(@(& $prop $l 'items') | Where-Object { & $eq (& $prop (& $prop $_ 'metadata') 'name') 'authentik-secret-key' })
      if ($e.Count -ne 1) { return $false }
      $rt = [string](& $prop (& $prop $e[0] 'status') 'refreshTime')
      $rm2 = [regex]::Match($rt, '\A([0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2})(?:\.[0-9]{1,9})?Z\z')
      $rs = -1
      if ($rm2.Success) { try { $rs = [DateTimeOffset]::ParseExact($rm2.Groups[1].Value + 'Z', "yyyy-MM-dd'T'HH:mm:ssK", [Globalization.CultureInfo]::InvariantCulture).ToUnixTimeSeconds() } catch { $rs = -1 } }
      Write-Host "INFO es authentik-secret-key refreshTime=$(& $show $rt) since(초 올림)=$([DateTimeOffset]::FromUnixTimeSeconds($sinceS).UtcDateTime.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [Globalization.CultureInfo]::InvariantCulture))"
      ($rs -ge 0 -and $rs -gt $sinceS) }
    # bootstrap · 로그 문구(Authentik 2026.11.0 원문 — Ordinal 부분 문자열 · JSON 줄 안의 따옴표는 \" 로 이스케이프되어 둘 다 센다)
    #   core/setup/signals.py:33 Configuring … · :39 Instance is already setup, skipping · :53 Blueprint invalid · :58 Failed to apply bootstrap blueprint
    #   ⚠ 건너뜀 문구는 음성 판정이다 — 판 올림마다 새 판 원문으로 다시 대조한다(8.7 문구 「Tenant is already setup」로 두면 11.0 에서 선점 · 재시작 갈래가
    #   STOP 대신 PASS = fail-open · 설계 R-26 · QJ-2 · 하네스 VG1-10 · 16b · 23 이 그 빨강을 지킨다)
    $pBoot = @('Configuring authentik through bootstrap environment variables')
    $pPre = @('Instance is already setup, skipping')
    $pInv = @('Blueprint invalid')
    $pApf = @('Failed to apply bootstrap blueprint')
    $logPats = [ordered]@{
      'migrate-start' = @('waiting to acquire database lock', 'applying django migrations')
      'migrate-release' = @('releasing database lock')
      'db-permission' = @('permission denied')
      'db-extension' = @('extension "', 'extension \"')
      'blueprint-error' = @('failed to parse blueprint', 'invalid blueprint version')
      'tls' = @('certificate verify failed', 'SSL error')
      'kube-api' = @('Failed to get client status')
      'base-url' = @('No base URL is configured') }
    # base-url(2026.11.0 새 패턴 — core/setup/signals.py:16–20 · :63–67: Setup 뒤 base_url 이 비면 post_startup 이 ImproperlyConfigured 로 기동을 거부한다) = 오류
    # 열 패턴 모두 2026.11.0 에 같은 글자로 있다(lifecycle/migrate.py:61 · :72 · :179 · blueprints/v1/tasks.py:132 · :138 · outposts/tasks.py:96 — 설계 D7-7 · 〔q2p R4〕)
    # JIT(r5b — QJ-7′): lifecycle/system_migrations/disable_jit.py:21–29 의 경고 「Failed to disable PostgreSQL JIT …」 — 수만 세어 끝 줄 바로 앞 INFO 로 낸다(판정 · 끝 줄 바뀜 0).
    #   같은 경고의 PG 오류가 permission denied 패턴에 함께 걸렸을 때 그 FAIL 의 출처를 가리는 자료다(기록 = D9 L10 psql)
    $pJit = @('Failed to disable PostgreSQL JIT')
    # kube-api = outposts/tasks.py:100 LOGGER.warning(서비스 연결 상태 조회 실패 — 표준 출력 · 서비스 연결이 있을 때만 난다). :174 「Detected in-cluster Kubernetes Config」 는
    #   작업 메시지(Task.info → TaskLog DB — tasks/models.py:157 · :203–218 · 콘솔은 IntegrityError 때만)라 kubectl logs 에 나오지 않아 두지 않는다(리뷰 B2R2-4).
    #   K8s 통합 꺼짐의 실제 지킴 = 렌더 automountServiceAccountToken false · SA/RBAC 0(gitops 검사 15.2 AK-sa) · AUTHENTIK_OUTPOSTS__DISCOVER=false(설계 C1) · 블록 S0 항목 5 service_connections = 0
    $logErr = @('db-permission', 'db-extension', 'blueprint-error', 'tls', 'kube-api', 'base-url')
    # ---------- 0) 창 전제 — 모듈 로깅 4키 가드 + 실효 확인이 첫 단계 ----------
    $stage = 'module-logging'
    foreach ($m0 in @('g1', 'g2', 'ip-probe', 'ip', 'x', 'ak-ip')) { if (& $eq $env:JT_V1_MODE $m0) { $mode = $m0; $pfx = "v1 $m0" } }
    if ($PSVersionTable.PSVersion.Major -lt 7 -or ($PSVersionTable.PSVersion.Major -eq 7 -and $PSVersionTable.PSVersion.Minor -lt 5)) {
      Write-Host 'STOP PowerShell 7.5 이상(pwsh)이 필요하다 — powershell.exe(5.1)에서는 실행하지 않는다'
      $end = "$pfx STOP pwsh-version"; return }
    $mlKeys = @('HKLM:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging', 'HKCU:\SOFTWARE\Policies\Microsoft\PowerShellCore\ModuleLogging')
    $mlWin = $false
    foreach ($mk in $mlKeys) { if ((& $prop (Get-ItemProperty $mk -ErrorAction SilentlyContinue) 'UseWindowsPowerShellPolicySetting') -eq 1) { $mlWin = $true } }
    if ($mlWin) { $mlKeys += @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging', 'HKCU:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging') }
    $mlOn = @($mlKeys | Where-Object { (& $prop (Get-ItemProperty $_ -ErrorAction SilentlyContinue) 'EnableModuleLogging') -eq 1 })
    Import-Module Microsoft.PowerShell.Utility, Microsoft.PowerShell.Security, Microsoft.PowerShell.Management
    $mlMods = @(Get-Module Microsoft.PowerShell.Utility, Microsoft.PowerShell.Security)
    $mlMgmt = @(Get-Module Microsoft.PowerShell.Management)
    $mlFe = @(Get-Command ForEach-Object -CommandType Cmdlet)
    $mlCore = $null
    if ($mlFe.Count -eq 1) { $mlCore = $mlFe[0].PSSnapIn }
    $mlEff = @(@($mlMods) + @($mlMgmt) | Where-Object { $_.LogPipelineExecutionDetails } | ForEach-Object { $_.Name })
    if ($null -ne $mlCore -and $mlCore.LogPipelineExecutionDetails) { $mlEff += 'Microsoft.PowerShell.Core' }
    $mlUser = ''
    if ($null -ne $PROFILE -and $null -ne $PROFILE.PSObject.Properties['CurrentUserAllHosts']) { $mlUser = Join-Path (Split-Path -Parent ([string]$PROFILE.CurrentUserAllHosts)) 'powershell.config.json' }
    $mlCfgOn = @(@((Join-Path $PSHOME 'powershell.config.json'), $mlUser) | Where-Object { $_.Length -gt 0 -and (Test-Path -LiteralPath $_) -and ((Get-Content -Raw -LiteralPath $_) -cmatch '(?i:ModuleLogging)|\x5Cu') } | ForEach-Object { if ($_.StartsWith($PSHOME, [StringComparison]::OrdinalIgnoreCase)) { 'system' } else { 'user' } })
    if ($mlOn.Count -gt 0 -or $mlMods.Count -ne 2 -or $mlMgmt.Count -ne 1 -or $null -eq $mlCore -or $mlUser.Length -eq 0 -or $mlEff.Count -gt 0 -or $mlCfgOn.Count -gt 0) {
      Write-Host "STOP PowerShell 모듈 로깅이 켜져 있거나 확인하지 못했다(정책 키 $($mlOn.Count) · 실효 켜짐: $($mlEff -join ', ') · 설정 파일(값 무관): $($mlCfgOn -join ', ') · 모듈 $($mlMods.Count)/2 · Management $($mlMgmt.Count)/1 · Core 스냅인 $(if ($null -ne $mlCore) { '확인' } else { '모름' }) · 사용자 설정 위치 $(if ($mlUser) { '확인' } else { '모름' })) — 켜진 채로는 kubectl · 로그 응답 원문이 이벤트 로그(4103)에 남는다. 끈 창에서 다시"
      $end = "$pfx STOP module-logging"; return }
    # ---------- 1) env 인자 ----------
    $stage = 'args'
    if (& $eq $mode '-') { Write-Host 'FAIL JT_V1_MODE 가 g1 · g2 · ip-probe · ip · x · ak-ip 가 아니다(대소문자 구분) — $env:JT_V1_MODE 를 정한 뒤 다시'; $end = 'v1 - FAIL arg(JT_V1_MODE)'; return }
    $mark = ''
    if ((& $eq $mode 'ip') -or (& $eq $mode 'ak-ip')) {
      $mark = [string]$env:JT_V1_MARKER
      if ($mark -cnotmatch '\A/__t080-ip-[A-Za-z0-9]{12}\z') { Write-Host 'FAIL JT_V1_MARKER 가 /__t080-ip-<영숫자 12> 꼴이 아니다 — ip-probe 또는 블록 P probe 끝 줄의 marker 를 그대로 넣는다'; $end = "$pfx FAIL arg(JT_V1_MARKER)"; return } }
    # x 인자(비밀 아님 · Ordinal — 게이트 · HTTP 앞): JT_V1_XPHASE = prune-pending(LX3) | pruned(LX5) | purged(LX11 — + JT_V1_SINCE = LX9 블록 X2 의 INFO put-at 그대로(ISO 8601 UTC ·
    #   소수 9자리까지) · JT_V1_XREV = LX5 INFO revision 줄에서 「INFO revision 」 뒤 글자 그대로(server=<n> worker=<n> — 공백 하나 · 쉼표 꼴은 FAIL — C5-3))
    $xph = ''
    $sinceS = [long]-1
    $xrevS = ''
    $xrevW = ''
    if (& $eq $mode 'x') {
      foreach ($p0 in @('prune-pending', 'pruned', 'purged')) { if (& $eq $env:JT_V1_XPHASE $p0) { $xph = $p0 } }
      if ($xph.Length -eq 0) { Write-Host 'FAIL JT_V1_XPHASE 가 prune-pending · pruned · purged 가 아니다(대소문자 구분) — LX3 = prune-pending · LX5 = pruned · LX11 = purged'; $end = 'v1 x FAIL arg(JT_V1_XPHASE)'; return }
      if (& $eq $xph 'purged') {
        $sm = [regex]::Match([string]$env:JT_V1_SINCE, '\A([0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2})(?:\.([0-9]{1,9}))?Z\z')
        if ($sm.Success) {
          try { $sinceS = [DateTimeOffset]::ParseExact($sm.Groups[1].Value + 'Z', "yyyy-MM-dd'T'HH:mm:ssK", [Globalization.CultureInfo]::InvariantCulture).ToUnixTimeSeconds() } catch { $sinceS = [long]-1 }
          if ($sinceS -ge 0 -and $sm.Groups[2].Success -and $sm.Groups[2].Value.Trim('0').Length -gt 0) { $sinceS = $sinceS + 1 } }
        if ($sinceS -lt 0) { Write-Host 'FAIL JT_V1_SINCE 가 LX9 블록 X2 의 INFO put-at 꼴(yyyy-MM-ddTHH:mm:ss[.소수]Z)이 아니다 — 그 값을 그대로 넣는다(아무것도 부르지 않았다)'; $end = 'v1 x FAIL arg(JT_V1_SINCE)'; return }
        $rm = [regex]::Match([string]$env:JT_V1_XREV, '\Aserver=([1-9][0-9]{0,8}) worker=([1-9][0-9]{0,8})\z')
        if (-not $rm.Success) { Write-Host 'FAIL JT_V1_XREV 가 LX5 INFO revision 줄의 값 꼴(server=<n> worker=<n> — 공백 하나 · 쉼표 아님)이 아니다 — 그 줄에서 「INFO revision 」 뒤 글자를 그대로 넣는다(아무것도 부르지 않았다)'; $end = 'v1 x FAIL arg(JT_V1_XREV)'; return }
        $xrevS = $rm.Groups[1].Value
        $xrevW = $rm.Groups[2].Value } }
    # ---------- 2) curl 환경 가드 · 실행 파일(g1 · g2 · ip-probe · x — ip · ak-ip 는 HTTP 0) ----------
    if (-not ((& $eq $mode 'ip') -or (& $eq $mode 'ak-ip'))) {
      $stage = 'curl'
      $netBad = @(Get-ChildItem Env: | Where-Object { $_.Name.EndsWith('_PROXY', [StringComparison]::OrdinalIgnoreCase) -or @('SSLKEYLOGFILE', 'CURL_CA_BUNDLE', 'SSL_CERT_FILE', 'SSL_CERT_DIR') -contains $_.Name } | ForEach-Object { $_.Name })
      if ($netBad.Count -gt 0) { Write-Host "STOP 이 셸에 curl 동작을 바꾸는 환경 변수가 있다: $($netBad -join ', ') — 값은 내지 않는다. 그 변수를 지운 셸에서 다시(아무것도 보내지 않았다)"; $end = "$pfx STOP curl-env"; return }
      $ccs = @(Get-Command curl.exe -ErrorAction SilentlyContinue)
      if ($ccs.Count -eq 0) { Write-Host 'STOP curl.exe 를 찾을 수 없다(PATH)'; $end = "$pfx STOP curl-missing"; return }
      if (-not (& $eq ([string]$ccs[0].CommandType) 'Application')) { Write-Host "STOP curl.exe 의 첫 해석이 실행 파일이 아니다($([string]$ccs[0].CommandType)) — 별칭 · 함수가 가린다"; $end = "$pfx STOP curl-not-application"; return }
      $cv = @(curl.exe -q --version 2>$null)
      $global:LASTEXITCODE = 0
      $cm = $null
      if ($cv.Count -gt 0) { $cm = [regex]::Match([string]$cv[0], '\Acurl ([0-9]+)\.([0-9]+)') }
      if ($null -eq $cm -or -not $cm.Success -or [int]$cm.Groups[1].Value -lt 7 -or ([int]$cm.Groups[1].Value -eq 7 -and [int]$cm.Groups[2].Value -lt 84)) { Write-Host 'STOP curl 7.84 이상이 필요하다(-w %header{}) — 아무것도 보내지 않았다'; $end = "$pfx STOP curl-version"; return }
      Write-Host "INFO curl $($cm.Groups[1].Value).$($cm.Groups[2].Value) · $([string]$ccs[0].CommandType) $(& $tilde $ccs[0].Source) — 자격 헤더 0" }
    # ---------- 3) 게이트(identity.tests.ps1 gate-1..3 과 같은 규칙 — 경로 · 이름 값은 내지 않는다) ----------
    $stage = 'gate'
    $kcs = @(Get-Command kubectl -ErrorAction SilentlyContinue)
    if ($kcs.Count -eq 0) { Write-Host 'STOP kubectl 을 찾을 수 없다(PATH)'; $end = "$pfx STOP kubectl-missing"; return }
    if (-not (& $eq ([string]$kcs[0].CommandType) 'Application')) { Write-Host "STOP kubectl 의 첫 해석이 실행 파일이 아니다($([string]$kcs[0].CommandType)) — 별칭 · 함수가 가린다"; $end = "$pfx STOP kubectl-not-application"; return }
    $kcfg = [string]$env:KUBECONFIG
    if ([string]::IsNullOrWhiteSpace($kcfg)) { Write-Host 'STOP KUBECONFIG 가 없다 — agent-view 토큰 kubeconfig(단일 파일)를 넣고 다시'; $end = "$pfx STOP kubeconfig-unset"; return }
    if ($kcfg.IndexOf([IO.Path]::PathSeparator) -ge 0) { Write-Host 'STOP KUBECONFIG 가 경로 목록이다 — 단일 파일만 받는다'; $end = "$pfx STOP kubeconfig-not-single"; return }
    if (-not (Test-Path -LiteralPath $kcfg -PathType Leaf)) { Write-Host 'STOP KUBECONFIG 파일이 없다'; $end = "$pfx STOP kubeconfig-missing"; return }
    $w = & $kube @('auth', 'whoami', '-o', 'json')
    $who = $null
    if ($w.rc -eq 0) { $who = & $parseJson $w.lines }
    $w = $null
    $un = [string](& $prop (& $prop (& $prop $who 'status') 'userInfo') 'username')
    $who = $null
    if ($un.Length -eq 0) { Write-Host 'STOP kubectl auth whoami 를 읽지 못했다 — 클러스터 도달 · 토큰 만료를 확인한다'; $end = "$pfx STOP whoami-failed"; return }
    if (-not (& $eq $un $avUser)) { $un = $null; Write-Host 'STOP 이 KUBECONFIG 의 신원이 agent-view 가 아니다(이름은 내지 않는다) — 관리자 · 다른 kubeconfig 는 쓰지 않는다'; $end = "$pfx STOP not-agent-view"; return }
    $un = $null
    Write-Host "INFO gate kubeconfig=single whoami=agent-view · kubectl $([string]$kcs[0].CommandType) $(& $tilde $kcs[0].Source)"
    # ---------- ip-probe(측정 — 공개 GET 정확히 1회) ----------
    if (& $eq $mode 'ip-probe') {
      $stage = 'ip-probe'
      $tmp = [string](New-TemporaryFile).FullName
      [void]$tmps.Add($tmp)
      $mk = [string](& $mkMarker)
      $r = & $pubReq 'GET' $mk $null $null $null
      $x = & $edge $r 'marker'
      if ($null -ne $x) { Write-Host "$($x.kind) $($x.what) — 표식 GET 1회만(다시 돌리면 새 표식)"; $end = "v1 ip-probe $($x.kind) $($x.what)"; return }
      if (-not (& $eq $r.code '404')) { Write-Host "FAIL 표식 GET 기대 404 실제 $($r.code) — 4xx 가 아니면 Traefik 액세스 로그(400–599)에 남지 않는다"; $end = "v1 ip-probe FAIL marker($($r.code))"; return }
      Write-Host "INFO 표식 GET 404 · cf-cache-status=$(& $show $r.cache) — 같은 표식으로 ip 를 돌린다(JT_V1_MARKER)"
      $end = "v1 ip-probe DONE marker=$mk"; return }
    # ---------- ip(판정 — Traefik 액세스 로그를 메모리로만 · 공개 요청 0) ----------
    if (& $eq $mode 'ip') {
      $stage = 'ip'
      $readMk = {
        $lr = & $kube @('-n', 'kube-system', 'logs', 'deploy/traefik', '--since=15m')
        if ($lr.rc -ne 0) { return $null }
        , @(@($lr.lines) | ForEach-Object { [string]$_ } | Where-Object { $_.Contains($mark) }) }
      $hits = & $readMk
      if ($null -eq $hits) { Write-Host 'FAIL Traefik 로그를 읽지 못했다(kubectl logs deploy/traefik — 권한 · 도달)'; $end = 'v1 ip FAIL logs(traefik)'; return }
      if ($hits.Count -eq 0) {
        Write-Host 'WAIT 표식 줄 0 — 액세스 로그 지연일 수 있어 60 초 뒤 한 번 더 읽는다'
        Start-Sleep -Seconds 60
        $hits = & $readMk
        if ($null -eq $hits) { Write-Host 'FAIL Traefik 로그를 읽지 못했다(두 번째)'; $end = 'v1 ip FAIL logs(traefik)'; return } }
      $n = $hits.Count
      if ($n -ge 2) { $hits = $null; Write-Host "STOP 표식 줄 $n — 표식이 섞였다(같은 표식을 두 번 썼거나 다른 요청) · 분류하지 않는다(사람 판단)"; $end = "v1 ip STOP marker-mixed($n)"; return }
      $ch = 'unknown'
      $cf = 'unknown'
      if ($n -eq 1) {
        $o = $null
        try { $o = $hits[0] | ConvertFrom-Json -DateKind String } catch { $o = $null }
        if ($null -ne $o) {
          $ch = [string](& $ipKind (& $ipParse (& $prop $o 'ClientHost')))
          $cv2 = & $prop $o 'request_CF-Connecting-IP'
          $cf = 'absent'
          if ($cv2 -is [string] -and $cv2.Length -gt 0) { $cf = 'present' }
          $cv2 = $null }
        $o = $null }
      $hits = $null
      $end = "v1 ip marker-lines=$n clienthost=$ch cf-connecting-ip=$cf"; return }
    # ---------- ak-ip(L16 — 판정 · Authentik server 요청 로그를 메모리로만 · 공개 요청 0 · 비밀 0 · U-6 (가) · C-30) ----------
    #   (고침 2 — BJ-15) 실행기 요청 줄만 분류한다: JSON 최상위 event 가 /api/v3/flows/executor/ 로 시작하고 블록 P probe 의 인코딩 표식 t080ip%3D<표식 12자><시도>가 든 줄
    #   (LoggingMiddleware 요청 줄 — ak11 root/middleware.py:386–395 · event = request.get_full_path() · 질의는 받은 인코딩 꼴 그대로) → 그 줄의 최상위 remote(ClientIPMiddleware.get_client_ip
    #   — 이벤트 client_ip 와 같은 함수 events/models.py:268)만 꺼내 분류(forged · private · public · unknown = remote 없음 · IP 아님 · 네 바이트 255). 시도마다 요청 줄 ≥ 1 이고 분류가
    #   하나여야 한다(섞이면 STOP ak-ip-mixed(try<k>)) · 한 시도라도 요청 줄 0 → 60 초 뒤 1회 → 그래도 0 = unknown. 같은 표식(풀린 꼴 포함)이 든 그 밖 줄 — 2026.11.0 login_failed
    #   이벤트의 Created Event 줄(풀린 꼴 {"t080ip":"<표식><시도>"} · remote 없음 · client_ip 만 — events/models.py:217–236 · :301–309) · JSON 아닌 줄 · 실행기 밖 경로 · 풀린 질의 —
    #   은 분류하지 않고 수만 INFO other-marker-lines=<n>(마지막 읽기 · 분류 판정 앞에 한 번 — PASS 꼴이면 끝 줄 바로 앞 줄) · 표식만(시도 번호 없음 — 표식 GET) · 다른 표식 줄은
    #   어느 쪽으로도 세지 않는다 · 출력 = 끝 줄 · INFO 수 줄 · 섞임 요약(분류 · 수)뿐 — 줄 원문 · IP · 경로 · 질의 · User-Agent 0
    if (& $eq $mode 'ak-ip') {
      $stage = 'ak-ip'
      $m12 = $mark.Substring(11)
      $tags = @(($m12 + '1'), ($m12 + '2'))
      $akScan = {
        $lr = & $kube @('-n', 'identity', 'logs', 'deploy/authentik-server', '--since=15m')
        if ($lr.rc -ne 0) { return $null }
        $sc = @([pscustomobject]@{ n = 0; cls = [System.Collections.ArrayList]::new() }, [pscustomobject]@{ n = 0; cls = [System.Collections.ArrayList]::new() }, [pscustomobject]@{ n = 0; cls = $null })
        foreach ($l in @($lr.lines)) {
          $s = [string]$l
          if (-not ($s.Contains($tags[0]) -or $s.Contains($tags[1]))) { continue }
          $o = $null
          try { $o = $s | ConvertFrom-Json -DateKind String } catch { $o = $null }
          $ev = & $prop $o 'event'
          $req = $false
          for ($k = 0; $k -lt 2; $k++) {
            if (-not ($ev -is [string] -and $ev.StartsWith('/api/v3/flows/executor/', [StringComparison]::Ordinal) -and $ev.Contains('t080ip%3D' + $tags[$k]))) { continue }
            $req = $true
            $sc[$k].n = $sc[$k].n + 1
            [void]$sc[$k].cls.Add([string](& $ipClass (& $prop $o 'remote'))) }
          if (-not $req) { $sc[2].n = $sc[2].n + 1 }
          $o = $null
          $ev = $null }
        $lr = $null
        , $sc }
      $sc = & $akScan
      if ($null -eq $sc) { Write-Host 'FAIL Authentik server 로그를 읽지 못했다(kubectl logs deploy/authentik-server — 권한 · 도달)'; $end = 'v1 ak-ip FAIL logs(authentik-server)'; return }
      if ($sc[0].n -eq 0 -or $sc[1].n -eq 0) {
        Write-Host "WAIT 시도 줄 try1=$($sc[0].n) try2=$($sc[1].n) — 로그 지연일 수 있어 60 초 뒤 한 번 더 읽는다"
        Start-Sleep -Seconds 60
        $sc = & $akScan
        if ($null -eq $sc) { Write-Host 'FAIL Authentik server 로그를 읽지 못했다(두 번째)'; $end = 'v1 ak-ip FAIL logs(authentik-server)'; return } }
      # (고침 2 — BJ-15) 그 밖 표식 줄 수(마지막 읽기 — 요청 줄 밖 같은 표식 줄 · 판정 바뀜 0)
      Write-Host "INFO other-marker-lines=$($sc[2].n)"
      $res = @('unknown', 'unknown')
      for ($k = 0; $k -lt 2; $k++) {
        if ($sc[$k].n -eq 0) { continue }
        $u = @(@($sc[$k].cls) | Sort-Object -Unique)
        if ($u.Count -ne 1) {
          $sum = (@($u) | ForEach-Object { $c0 = [string]$_; "$c0 $(@(@($sc[$k].cls) | Where-Object { & $eq $_ $c0 }).Count)" }) -join ' · '
          Write-Host "STOP 시도 $($k + 1) 의 요청 줄 $($sc[$k].n) 개가 분류 하나로 모이지 않는다($sum) — 표식이 섞였거나 remote 없는 요청 줄이 같은 시도에 있다 · 분류하지 않는다(사람 판단)"
          $end = "v1 ak-ip STOP ak-ip-mixed(try$($k + 1))"; return }
        $res[$k] = [string]$u[0] }
      $n1 = $sc[0].n
      $n2 = $sc[1].n
      $sc = $null
      $end = "v1 ak-ip lines=$n1/$n2 try1=$($res[0]) try2-xff=$($res[1])"; return }
    # ---------- x(LX3 prune-pending · LX5 pruned · LX11 purged — bootstrap 정리 관찰 · GET 만 · 비밀 0 · 설계 D7-7 x) ----------
    #   ① Application: operation Running · prune-pending 인데 Synced(PR-D 리비전 미반영 — 또는 ES 를 이미 지웠다)는 WAIT 이고 ②–⑤ 를 보지 않는다(빌더 판단 — Argo 가 아직 적용하지 않은
    #     템플릿 · 옛 파드 로그로 x-env · x-log 를 거짓 FAIL 로 내지 않게) · health ≠ Healthy = FAIL(Progressing = WAIT) · prune-pending = OutOfSync 이고 OutOfSync 객체가 정확히
    #     ExternalSecret identity/authentik-bootstrap 하나 · requiresPruning true(그 밖 = FAIL argo-outofsync(<종류>/<이름>)) · pruned · purged = Synced
    #   ② ES 이름 집합 — prune-pending = 넷(authentik-bootstrap 포함) · pruned · purged = 정확히 셋 · 모두 Ready(authentik-bootstrap 있음 = FAIL es-present · 낯선 이름 = FAIL es-unexpected)
    #   ②′ purged — ES authentik-secret-key refreshTime(초) > JT_V1_SINCE(초 올림) — 아니면 60 초 뒤 1회 → 그래도면 WAIT x-es-refresh(authentik-secret-key)(refreshInterval 5m)
    #   ③ Deployment 둘 — 롤아웃 끝(observedGeneration · updated = replicas = available) · selector 파드에 종료 중(deletionTimestamp) 0 · 모든 파드 pod-template-hash = 지금 ReplicaSet
    #     (Deployment 리비전과 같은 리비전의 ReplicaSet) — 아니면 WAIT x-rollout(<이름>) · 템플릿 env 이름 = 정확히 AK_ENV_NAMES 일곱(아니면 FAIL x-env(<이름>)) · Secret
    #     authentik-bootstrap 참조(env secretKeyRef · envFrom · volume · projected) 0(아니면 FAIL x-ref(<이름>)) · INFO revision server=<n> worker=<n>(끝 줄 바로 앞)
    #   ③′ purged — 리비전 = JT_V1_XREV(Ordinal · 다르면 FAIL x-revision(<server|worker>) — LX5 뒤 롤아웃이 있었다 · R-24)
    #   ④ 롤아웃이 끝난 새 worker 파드의 지금 컨테이너 로그(--since 없음 = 컨테이너 시작부터 · 수만): Configuring … · Instance is already setup … · Blueprint invalid ·
    #     Failed to apply bootstrap blueprint · 블루프린트 오류 = 0(하나라도 ≥ 1 = FAIL x-log(<패턴>) — env 가 없으면 post_startup bootstrap 은 첫 조건에서 돌아간다 · ak11
    #     core/setup/signals.py:27–32) · 새 파드가 없으면(③ WAIT) 보지 않는다
    #   ⑤ Setup 판정($setupJudge — g1 ⑧ 과 같은 함수 · 다시 보기 포함) · Secret 은 보지 않는다(agent-view 권한 밖 — LX4 에서 운영자가 이름으로 본다)
    if (& $eq $mode 'x') {
      $stage = 'x'
      $ok = 0
      $short = $false
      $app = & $kget 'argocd' 'applications.argoproj.io' 'platform-authentik'
      if ($null -eq $app) { & $take 'FAIL' 'argo-get' }
      else {
        $n0 = $finds.Count
        $as = & $prop $app 'status'
        $sy = [string](& $prop (& $prop $as 'sync') 'status')
        $he = [string](& $prop (& $prop $as 'health') 'status')
        $op = [string](& $prop (& $prop $as 'operationState') 'phase')
        Write-Host "INFO argo platform-authentik sync=$(& $show $sy) health=$(& $show $he) operation=$(& $show $op)"
        if (& $eq $op 'Running') { & $take 'WAIT' 'argo-operation-running'; $short = $true }
        else {
          if ((& $eq $op 'Failed') -or (& $eq $op 'Error')) { & $take 'FAIL' "argo-operation($op)" }
          if (& $eq $he 'Progressing') { & $take 'WAIT' 'argo-health(Progressing)' }
          elseif (-not (& $eq $he 'Healthy')) { & $take 'FAIL' "argo-health($(& $show $he))" }
          $oos = @(@(& $prop $as 'resources') | Where-Object { & $eq (& $prop $_ 'status') 'OutOfSync' })
          if (& $eq $xph 'prune-pending') {
            if (& $eq $sy 'Synced') { Write-Host 'WAIT Argo 가 Synced — PR-D 리비전이 아직 반영되지 않았다(또는 ES 를 이미 지웠다) · 몇 분 뒤 다시(②–⑤ 는 보지 않았다)'; & $take 'WAIT' 'argo-sync(Synced)'; $short = $true }
            elseif (& $eq $sy 'OutOfSync') {
              $bsOk = $false
              $nf = $finds.Count
              foreach ($rr in $oos) {
                $rp = & $prop $rr 'requiresPruning'
                $isBs = (& $eq (& $prop $rr 'kind') 'ExternalSecret') -and (& $eq (& $prop $rr 'name') 'authentik-bootstrap') -and (& $eq (& $prop $rr 'namespace') 'identity')
                if ($isBs -and ($rp -is [bool]) -and $rp) { $bsOk = $true }
                else { & $take 'FAIL' "argo-outofsync($(& $clean (& $prop $rr 'kind'))/$(& $clean (& $prop $rr 'name')))" } }
              if (-not $bsOk -and $finds.Count -eq $nf) { & $take 'WAIT' 'argo-sync(OutOfSync)' } }
            else { & $take 'WAIT' "argo-sync($(& $show $sy))" } }
          else {
            if (& $eq $sy 'OutOfSync') {
              if ($oos.Count -eq 0) { & $take 'WAIT' 'argo-sync(OutOfSync)' }
              foreach ($rr in $oos) { & $take 'FAIL' "argo-outofsync($(& $clean (& $prop $rr 'kind'))/$(& $clean (& $prop $rr 'name')))" } }
            elseif (-not (& $eq $sy 'Synced')) { & $take 'WAIT' "argo-sync($(& $show $sy))" } } }
        if ($finds.Count -eq $n0) { $ok++ } }
      $app = $null
      if ($short) { $pick = & $pickEnd; $end = "v1 x $($pick.kind) $($pick.what)"; return }
      # ② · ②′ ExternalSecret
      $esWant = @('authentik-db-owner', 'authentik-secret-key', 'pg-main-ca')
      if (& $eq $xph 'prune-pending') { $esWant += 'authentik-bootstrap' }
      $esl = & $kget 'identity' 'externalsecrets.external-secrets.io' ''
      if ((& $eq $xph 'purged') -and $null -ne $esl) {
        $rf = [bool](& $esFresh $esl)
        if (-not $rf) {
          Write-Host 'WAIT ES authentik-secret-key 가 LX9 뒤에 아직 다시 읽지 않았다(refreshTime ≤ JT_V1_SINCE — refreshInterval 5m) · 60 초 뒤 한 번 더 본다'
          Start-Sleep -Seconds 60
          $esl = & $kget 'identity' 'externalsecrets.external-secrets.io' ''
          if ($null -ne $esl) { $rf = [bool](& $esFresh $esl) } }
        if ($null -ne $esl -and -not $rf) { & $take 'WAIT' 'x-es-refresh(authentik-secret-key)' } }
      if ($null -eq $esl) { & $take 'FAIL' 'es-get' }
      else {
        $n0 = $finds.Count
        $items = @(& $prop $esl 'items')
        $names = @($items | ForEach-Object { [string](& $prop (& $prop $_ 'metadata') 'name') })
        foreach ($nm in $names) { if (-not (& $has $esWant $nm)) { if (& $eq $nm 'authentik-bootstrap') { & $take 'FAIL' 'es-present(authentik-bootstrap)' } else { & $take 'FAIL' "es-unexpected($(& $clean $nm))" } } }
        $rdy = 0
        foreach ($nm in $esWant) {
          $e = @($items | Where-Object { & $eq (& $prop (& $prop $_ 'metadata') 'name') $nm })
          if ($e.Count -eq 0) { & $take 'FAIL' "es-missing($nm)"; continue }
          $c = @(@(& $prop (& $prop $e[0] 'status') 'conditions') | Where-Object { & $eq (& $prop $_ 'type') 'Ready' })
          if ($c.Count -eq 1 -and (& $eq (& $prop $c[0] 'status') 'True')) { $rdy++ } else { & $take 'FAIL' "es-not-ready($nm)" } }
        Write-Host "INFO externalsecrets ready=$rdy/$($esWant.Count) names=$((@($names) | ForEach-Object { & $clean $_ }) -join ',')"
        if ($finds.Count -eq $n0) { $ok++ } }
      $esl = $null
      # ③ Deployment 둘
      $dl = & $kget 'identity' 'deployments.apps' ''
      $rsl = & $kget 'identity' 'replicasets.apps' ''
      $pl = & $kget 'identity' 'pods' ''
      $rev = @{ server = ''; worker = '' }
      $wpod = ''
      if ($null -eq $dl) { & $take 'FAIL' 'deployments-get' }
      elseif ($null -eq $rsl) { & $take 'FAIL' 'replicasets-get' }
      elseif ($null -eq $pl) { & $take 'FAIL' 'pods-get' }
      else {
        $n0 = $finds.Count
        $dtx = @()
        foreach ($cp in @('server', 'worker')) {
          $dn = "authentik-$cp"
          $d = @(@(& $prop $dl 'items') | Where-Object { & $eq (& $prop (& $prop $_ 'metadata') 'name') $dn })
          if ($d.Count -ne 1) { & $take 'FAIL' "deployment-missing($dn)"; continue }
          $md = & $prop $d[0] 'metadata'
          $sp = & $prop $d[0] 'spec'
          $st = & $prop $d[0] 'status'
          $rep = [string](& $prop $sp 'replicas')
          $rolled = (& $eq ([string](& $prop $st 'observedGeneration')) ([string](& $prop $md 'generation'))) -and (& $eq ([string](& $prop $st 'updatedReplicas')) $rep) -and (& $eq ([string](& $prop $st 'replicas')) $rep) -and (& $eq ([string](& $prop $st 'availableReplicas')) $rep)
          $rv = [string](& $prop (& $prop $md 'annotations') 'deployment.kubernetes.io/revision')
          $rvOk = $rv -cmatch '\A[1-9][0-9]{0,8}\z'
          $hash = ''
          if ($rvOk) {
            $rs = @(@(& $prop $rsl 'items') | Where-Object { $rm3 = & $prop $_ 'metadata'; (& $eq ([string](& $prop (& $prop $rm3 'annotations') 'deployment.kubernetes.io/revision')) $rv) -and @(@(& $prop $rm3 'ownerReferences') | Where-Object { (& $eq (& $prop $_ 'kind') 'Deployment') -and (& $eq (& $prop $_ 'name') $dn) }).Count -eq 1 })
            if ($rs.Count -eq 1) { $hash = [string](& $prop (& $prop (& $prop $rs[0] 'metadata') 'labels') 'pod-template-hash') }
            $rev[$cp] = $rv }
          $ml = & $prop (& $prop $sp 'selector') 'matchLabels'
          $ps = @()
          if ($null -ne $ml -and @($ml.PSObject.Properties).Count -gt 0) { $ps = @(@(& $prop $pl 'items') | Where-Object { & $lblMatch (& $prop (& $prop $_ 'metadata') 'labels') $ml }) }
          $term = @($ps | Where-Object { $null -ne (& $prop (& $prop $_ 'metadata') 'deletionTimestamp') }).Count
          $stale = @($ps | Where-Object { -not (& $eq ([string](& $prop (& $prop (& $prop $_ 'metadata') 'labels') 'pod-template-hash')) $hash) }).Count
          $cur = $rolled -and $hash.Length -gt 0 -and $ps.Count -gt 0 -and $term -eq 0 -and $stale -eq 0
          if (-not $cur) { & $take 'WAIT' "x-rollout($dn)" }
          elseif (& $eq $cp 'worker') { $wpod = [string](& $prop (& $prop $ps[0] 'metadata') 'name') }
          # 템플릿(Argo 가 적용한 것) — env 이름 · Secret authentik-bootstrap 참조
          $tsp = & $prop (& $prop $sp 'template') 'spec'
          $ctr = @(@(& $prop $tsp 'containers') | Where-Object { & $eq (& $prop $_ 'name') $cp })
          $en = @()
          if ($ctr.Count -eq 1) { $en = @(@(& $prop $ctr[0] 'env') | Where-Object { $null -ne $_ } | ForEach-Object { [string](& $prop $_ 'name') }) }
          $envOk = $ctr.Count -eq 1 -and $en.Count -eq $akEnvNames.Count -and @($akEnvNames | Where-Object { -not (& $has $en $_) }).Count -eq 0 -and @($en | Where-Object { -not (& $has $akEnvNames $_) }).Count -eq 0
          $bootN = @($en | Where-Object { $_.StartsWith('AUTHENTIK_BOOTSTRAP_', [StringComparison]::Ordinal) }).Count
          if (-not $envOk) { & $take 'FAIL' "x-env($dn)" }
          $refs = 0
          foreach ($c in @(@(& $prop $tsp 'containers') + @(& $prop $tsp 'initContainers'))) {
            if ($null -eq $c) { continue }
            foreach ($ev in @(& $prop $c 'env')) { if (& $eq (& $prop (& $prop (& $prop $ev 'valueFrom') 'secretKeyRef') 'name') 'authentik-bootstrap') { $refs++ } }
            foreach ($ef in @(& $prop $c 'envFrom')) { if (& $eq (& $prop (& $prop $ef 'secretRef') 'name') 'authentik-bootstrap') { $refs++ } } }
          foreach ($vo in @(& $prop $tsp 'volumes')) {
            if (& $eq (& $prop (& $prop $vo 'secret') 'secretName') 'authentik-bootstrap') { $refs++ }
            foreach ($so in @(& $prop (& $prop $vo 'projected') 'sources')) { if (& $eq (& $prop (& $prop $so 'secret') 'name') 'authentik-bootstrap') { $refs++ } } }
          if ($refs -gt 0) { & $take 'FAIL' "x-ref($dn)" }
          $dtx += "$dn=revision:$(& $show $rv) rolled:$(if ($rolled) { 'true' } else { 'false' }) pods:$($ps.Count) terminating:$term stale-hash:$stale env:$($en.Count)(bootstrap $bootN) refs:$refs" }
        Write-Host "INFO deployments $($dtx -join ' · ')"
        if ($finds.Count -eq $n0) { $ok++ } }
      $dl = $null
      $rsl = $null
      $pl = $null
      # ④ 새 worker 파드의 지금 컨테이너 로그(패턴 수만)
      $xPats = [ordered]@{ 'bootstrap-start' = $pBoot; 'instance-already-setup' = $pPre; 'blueprint-invalid' = $pInv; 'bootstrap-apply-failed' = $pApf; 'blueprint-error' = $logPats['blueprint-error'] }
      if ($wpod.Length -gt 0) {
        $n0 = $finds.Count
        $lr = & $kube @('-n', 'identity', 'logs', $wpod, '-c', 'worker')
        if ($lr.rc -ne 0) { & $take 'FAIL' 'logs(worker)' }
        else {
          $parts = @()
          foreach ($k in @($xPats.Keys)) {
            $c = [int](& $cntPat $lr.lines $xPats[$k])
            $parts += "$k=$c"
            if ($c -gt 0) { & $take 'FAIL' "x-log($k)" } }
          Write-Host "INFO x-log worker $($parts -join ' ')" }
        $lr = $null
        if ($finds.Count -eq $n0) { $ok++ } }
      else { Write-Host 'INFO x-log worker 건너뜀 — 롤아웃이 끝난 새 worker 파드가 없다(위 찾음)' }
      # ⑤ Setup 판정(port-forward — g1 ⑧ 과 같은 함수)
      $tmp = [string](New-TemporaryFile).FullName
      [void]$tmps.Add($tmp)
      $pfOut = [string](New-TemporaryFile).FullName
      [void]$tmps.Add($pfOut)
      $pfErr = [string](New-TemporaryFile).FullName
      [void]$tmps.Add($pfErr)
      $pf = & $pfOpen
      $port = [string](& $pfPort)
      if ($port.Length -gt 0) {
        Write-Host "INFO port-forward 127.0.0.1:$port → svc/authentik-server:9000(Start-Process · 끝에 멈춘다)"
        $base = "http://127.0.0.1:$port"
        if (& $setupJudge) { $ok++ } }
      # ③′ purged — 리비전 대조(③ 의 INFO revision 줄과 같은 꼴 server=<n> worker=<n> 의 두 수를 Ordinal 로)
      $revTxt = ''
      if ($rev['server'].Length -gt 0 -and $rev['worker'].Length -gt 0) { $revTxt = "server=$($rev['server']) worker=$($rev['worker'])" }
      if ((& $eq $xph 'purged') -and $revTxt.Length -gt 0) {
        if (-not (& $eq $rev['server'] $xrevS)) { & $take 'FAIL' 'x-revision(server)' }
        if (-not (& $eq $rev['worker'] $xrevW)) { & $take 'FAIL' 'x-revision(worker)' } }
      if ($revTxt.Length -gt 0) { Write-Host "INFO revision $revTxt" }
      $pick = & $pickEnd
      if ($null -ne $pick) { $end = "v1 x $($pick.kind) $($pick.what)"; return }
      if ($ok -ne 5) { Write-Host "FAIL 항목 $ok/5 만 통과했는데 찾음이 없다 — 블록 결함(사람 판단)"; $end = "v1 x FAIL internal($ok/5)"; return }
      $end = "v1 x PASS $xph"; return }
    # ---------- g2(L13 관문 부분 · L15) ----------
    if (& $eq $mode 'g2') {
      $stage = 'g2'
      $ok = 0
      # ① Traefik 관문(D10 1 — 롤아웃 셋 · 실행 파드 판 ≥ 3.7.18 · P-32)
      $n0 = $finds.Count
      $gv = '?'
      $np = 0
      $d = & $kget 'kube-system' 'deployments.apps' 'traefik'
      if ($null -eq $d) { & $take 'FAIL' 'traefik-get' }
      else {
        $sel = & $prop (& $prop $d 'spec') 'selector'
        $me = @(@(& $prop $sel 'matchExpressions') | Where-Object { $null -ne $_ })
        $ml = & $prop $sel 'matchLabels'
        if ($me.Count -gt 0) { & $take 'FAIL' 'traefik-selector(matchExpressions)' }
        elseif ($null -eq $ml -or @($ml.PSObject.Properties).Count -eq 0) { & $take 'FAIL' 'traefik-selector(none)' }
        else {
          $st = & $prop $d 'status'
          $rep = [string](& $prop (& $prop $d 'spec') 'replicas')
          $rolled = (& $eq ([string](& $prop $st 'observedGeneration')) ([string](& $prop (& $prop $d 'metadata') 'generation'))) -and (& $eq ([string](& $prop $st 'updatedReplicas')) $rep) -and (& $eq ([string](& $prop $st 'replicas')) $rep) -and (& $eq ([string](& $prop $st 'availableReplicas')) $rep)
          if (-not $rolled) { & $take 'WAIT' 'traefik-rollout' }
          $tpl = & $kget 'kube-system' 'pods' ''
          if ($null -eq $tpl) { & $take 'FAIL' 'traefik-pods-get' }
          else {
            $tps = @(@(& $prop $tpl 'items') | Where-Object { & $lblMatch (& $prop (& $prop $_ 'metadata') 'labels') $ml })
            $tpl = $null
            $np = $tps.Count
            if ($np -eq 0) { & $take 'FAIL' 'traefik-pods(0)' }
            if (@($tps | Where-Object { $null -ne (& $prop (& $prop $_ 'metadata') 'deletionTimestamp') }).Count -gt 0) { & $take 'WAIT' 'traefik-terminating' }
            $min = $null
            $badTag = $false
            foreach ($tp in $tps) {
              foreach ($cs in @(@(& $prop (& $prop $tp 'status') 'containerStatuses') | Where-Object { $null -ne $_ })) {
                Write-Host "INFO traefik pod imageID=$(& $show (& $prop $cs 'imageID'))"
                $tv = & $tagVer (& $prop $cs 'image')
                if ($null -eq $tv) { $badTag = $true; continue }
                if ($null -eq $min -or -not (& $verGe $tv $min)) { $min = $tv } } }
            if ($badTag) { & $take 'FAIL' 'traefik-version(unparsed)' }
            elseif ($null -eq $min -and $np -gt 0) { & $take 'WAIT' 'traefik-version(pending)' }
            elseif ($null -ne $min) {
              $gv = (@($min) | ForEach-Object { [string]$_ }) -join '.'
              if (-not (& $verGe $min @(3, 7, 18))) { & $take 'FAIL' "traefik-version($gv)" } } } } }
      $gate = 'PASS'
      $gp = & $pickEnd $n0
      if ($null -ne $gp) { $gate = [string]$gp.kind }
      $gp = $null
      Write-Host "INFO gate traefik=$gate version=$gv pods=$np"
      if ($finds.Count -eq $n0) { $ok++ }
      # ② Ingress authentik(host = auth.joshuatech.dev) — 없음 = WAIT ingress-absent(G2 전 · 동기화 대기 — 공개 판정 0)
      $ingOk = $false
      $il = & $kget 'identity' 'ingresses.networking.k8s.io' ''
      if ($null -eq $il) { & $take 'FAIL' 'ingress-get' }
      else {
        $ing = @(@(& $prop $il 'items') | Where-Object { & $eq (& $prop (& $prop $_ 'metadata') 'name') 'authentik' })
        if ($ing.Count -eq 0) { Write-Host 'INFO ingress authentik 없음 — G2 전이면 위 gate 줄이 L13 관문 판정이다 · G2 뒤면 Argo 동기화를 기다린다(공개 판정 0)'; & $take 'WAIT' 'ingress-absent' }
        else {
          $hosts = @(@(& $prop (& $prop $ing[0] 'spec') 'rules') | ForEach-Object { [string](& $prop $_ 'host') })
          if (& $has $hosts $akHost) { Write-Host "INFO ingress authentik host=$akHost"; $ok++; $ingOk = $true }
          else { & $take 'FAIL' 'ingress-host' } } }
      $il = $null
      # ③ – ⑤ 공개 호스트(자격 0 · 엣지 판정 먼저 — 찾으면 남은 공개 요청 0)
      if ($ingOk) {
        $tmp = [string](New-TemporaryFile).FullName
        [void]$tmps.Add($tmp)
        $rc1 = '-'
        $lp = ''
        $sc = '-'
        $lc = '-'
        $cache = ''
        $go = $true
        $r = & $pubReq 'GET' '/' $null $null $null
        $x = & $edge $r 'public-root'
        if ($null -ne $x) { & $take $x.kind $x.what; $go = $false }
        else {
          $rc1 = $r.code
          $cache = $r.cache
          $lp = [string](& $locPath $r.loc)
          if (-not (& $eq $r.code '302')) { & $take 'FAIL' "public-root($($r.code))" }
          elseif (& $eq $lp '/setup') { & $take 'STOP' 'oobe-open' }
          elseif ($lp.StartsWith('/if/', [StringComparison]::Ordinal) -or $lp.StartsWith('/flows/', [StringComparison]::Ordinal)) { $ok++ }
          else { & $take 'FAIL' 'public-root-location' } }
        if ($go) {
          $r = & $pubReq 'HEAD' '/setup' $null $null $null
          $x = & $edge $r 'public-setup'
          if ($null -ne $x) { & $take $x.kind $x.what; $go = $false }
          else {
            $sc = $r.code
            if (& $eq $r.code '503') { $ok++ } elseif (& $eq $r.code '200') { & $take 'STOP' 'setup-open' } else { & $take 'FAIL' "public-setup($($r.code))" } } }
        if ($go) {
          $r = & $pubReq 'GET' '/-/health/live/' $null $null $null
          $x = & $edge $r 'public-live'
          if ($null -ne $x) { & $take $x.kind $x.what; $go = $false }
          else {
            $lc = $r.code
            if (& $eq $r.code '200') { $ok++ } elseif (& $eq $r.code '503') { & $take 'WAIT' 'public-live(503)' } else { & $take 'FAIL' "public-live($($r.code))" } } }
        Write-Host "INFO public root=$rc1($(& $clean $lp)) setup=$sc live=$lc cf-cache-status=$(& $show $cache)" }
      $pick = & $pickEnd
      if ($null -ne $pick) { $end = "v1 g2 $($pick.kind) $($pick.what)"; return }
      if ($ok -ne 5) { Write-Host "FAIL 항목 $ok/5 만 통과했는데 찾음이 없다 — 블록 결함(사람 판단)"; $end = "v1 g2 FAIL internal($ok/5)"; return }
      $end = 'v1 g2 PASS 5/5'; return }
    # ---------- g1(L8 — 항목 9) ----------
    $stage = 'g1'
    $ok = 0
    $envCls = ''
    # ① Application platform-authentik
    $app = & $kget 'argocd' 'applications.argoproj.io' 'platform-authentik'
    if ($null -eq $app) { & $take 'FAIL' 'argo-get' }
    else {
      $n0 = $finds.Count
      $as = & $prop $app 'status'
      $sy = [string](& $prop (& $prop $as 'sync') 'status')
      $he = [string](& $prop (& $prop $as 'health') 'status')
      $op = [string](& $prop (& $prop $as 'operationState') 'phase')
      Write-Host "INFO argo platform-authentik sync=$(& $show $sy) health=$(& $show $he) operation=$(& $show $op)"
      if (& $eq $op 'Running') { & $take 'WAIT' 'argo-operation-running' }
      else {
        if ((& $eq $op 'Failed') -or (& $eq $op 'Error')) { & $take 'FAIL' "argo-operation($op)" }
        if (-not (& $eq $sy 'Synced')) { & $take 'WAIT' "argo-sync($(& $show $sy))" }
        if (& $eq $he 'Progressing') { & $take 'WAIT' 'argo-health(Progressing)' }
        elseif (-not (& $eq $he 'Healthy')) { & $take 'FAIL' "argo-health($(& $show $he))" } }
      if ($finds.Count -eq $n0) { $ok++ } }
    $app = $null
    # ② ExternalSecret 넷 Ready(아니면 FAIL — 시드 · 경로)
    $esl = & $kget 'identity' 'externalsecrets.external-secrets.io' ''
    if ($null -eq $esl) { & $take 'FAIL' 'es-get' }
    else {
      $n0 = $finds.Count
      $rdy = 0
      $items = @(& $prop $esl 'items')
      foreach ($nm in @('pg-main-ca', 'authentik-db-owner', 'authentik-secret-key', 'authentik-bootstrap')) {
        $e = @($items | Where-Object { & $eq (& $prop (& $prop $_ 'metadata') 'name') $nm })
        if ($e.Count -eq 0) { & $take 'FAIL' "es-missing($nm)"; continue }
        $c = @(@(& $prop (& $prop $e[0] 'status') 'conditions') | Where-Object { & $eq (& $prop $_ 'type') 'Ready' })
        if ($c.Count -eq 1 -and (& $eq (& $prop $c[0] 'status') 'True')) { $rdy++ } else { & $take 'FAIL' "es-not-ready($nm)" } }
      Write-Host "INFO externalsecrets ready=$rdy/4"
      if ($finds.Count -eq $n0) { $ok++ } }
    $esl = $null
    # ③ Deployment 둘 Available(아니면 WAIT · 진행 기한 넘김 = FAIL — C-27)
    $dl = & $kget 'identity' 'deployments.apps' ''
    if ($null -eq $dl) { & $take 'FAIL' 'deployments-get' }
    else {
      $n0 = $finds.Count
      $dtx = @()
      foreach ($nm in @('authentik-server', 'authentik-worker')) {
        $d = @(@(& $prop $dl 'items') | Where-Object { & $eq (& $prop (& $prop $_ 'metadata') 'name') $nm })
        if ($d.Count -eq 0) { & $take 'FAIL' "deployment-missing($nm)"; continue }
        $cs = @(& $prop (& $prop $d[0] 'status') 'conditions')
        $av = @($cs | Where-Object { & $eq (& $prop $_ 'type') 'Available' })
        $pg = @($cs | Where-Object { & $eq (& $prop $_ 'type') 'Progressing' })
        if ($pg.Count -eq 1 -and (& $eq (& $prop $pg[0] 'status') 'False') -and (& $eq (& $prop $pg[0] 'reason') 'ProgressDeadlineExceeded')) { & $take 'FAIL' "deployment-progress-deadline($nm)"; $dtx += "$nm=deadline"; continue }
        if ($av.Count -eq 1 -and (& $eq (& $prop $av[0] 'status') 'True')) { $dtx += "$nm=available" } else { & $take 'WAIT' "deployment-unavailable($nm)"; $dtx += "$nm=unavailable" } }
      Write-Host "INFO deployments $($dtx -join ' ')"
      if ($finds.Count -eq $n0) { $ok++ } }
    $dl = $null
    # ④ 파드(구성 요소마다 실행 · 종료 중 아님 정확히 1) · 재시작 수 · 이미지 digest = 기록값(spec 이미지 · imageID 둘 다 — BJ-5 ④)
    $pl = & $kget 'identity' 'pods' ''
    $rsl = & $kget 'identity' 'replicasets.apps' ''
    $pods = @{}
    if ($null -eq $pl) { & $take 'FAIL' 'pods-get' }
    else {
      $n0 = $finds.Count
      $rst = @()
      $img = @()
      foreach ($cp in @('server', 'worker')) {
        $ps = @(@(& $prop $pl 'items') | Where-Object { $lb = & $prop (& $prop $_ 'metadata') 'labels'; (& $eq (& $prop $lb 'app.kubernetes.io/name') 'authentik') -and (& $eq (& $prop $lb 'app.kubernetes.io/component') $cp) -and $null -eq (& $prop (& $prop $_ 'metadata') 'deletionTimestamp') })
        if ($ps.Count -ne 1) { & $take 'WAIT' "pods($cp=$($ps.Count))"; continue }
        $pods[$cp] = $ps[0]
        $cst = @(@(& $prop (& $prop $ps[0] 'status') 'containerStatuses') | Where-Object { & $eq (& $prop $_ 'name') $cp })
        $spc = @(@(& $prop (& $prop $ps[0] 'spec') 'containers') | Where-Object { & $eq (& $prop $_ 'name') $cp })
        $rn = 0
        if ($cst.Count -eq 1) { $rn = [int](& $prop $cst[0] 'restartCount') }
        $rst += "$cp=$rn"
        $si = ''
        if ($spc.Count -eq 1) { $si = [string](& $prop $spc[0] 'image') }
        $ii = ''
        if ($cst.Count -eq 1) { $ii = [string](& $prop $cst[0] 'imageID') }
        if ($si.EndsWith('@' + $akPin, [StringComparison]::Ordinal) -and $ii.EndsWith('@' + $akPin, [StringComparison]::Ordinal)) { $img += "$cp=pinned" }
        else { & $take 'FAIL' "image-digest($cp)"; $img += "$cp=differs" } }
      Write-Host "INFO pods restarts $($rst -join ' ')"
      Write-Host "INFO image $($img -join ' ')"
      if ($finds.Count -eq $n0) { $ok++ } }
    $pl = $null
    # ⑤ 이벤트(이름 · 수만 — violates PodSecurity = FAIL)
    $el = & $kget 'identity' 'events' ''
    if ($null -eq $el) { & $take 'FAIL' 'events-get' }
    else {
      $fm = 0
      $bo = 0
      $uh = 0
      $psv = 0
      foreach ($ev in @(& $prop $el 'items')) {
        $rsn = [string](& $prop $ev 'reason')
        if (& $eq $rsn 'FailedMount') { $fm++ } elseif (& $eq $rsn 'BackOff') { $bo++ } elseif (& $eq $rsn 'Unhealthy') { $uh++ }
        if (([string](& $prop $ev 'message')).Contains('violates PodSecurity')) { $psv++ } }
      Write-Host "INFO events FailedMount=$fm BackOff=$bo Unhealthy=$uh PodSecurity=$psv"
      if ($psv -gt 0) { & $take 'FAIL' "pod-security($psv)" } else { $ok++ } }
    $el = $null
    # ⑥ bootstrap 판정(worker — Configuring 이 있는 가장 이른 컨테이너 · P-8 · P-34 · P-43 e)
    #   (리뷰 B2R2-2) ReplicaSet 목록 읽기 실패 = FAIL replicasets-get · 리비전을 못 읽음(owner ReplicaSet 1 아님 · 목록에 없음 · 어노테이션 없음 · 양의 정수 꼴 아님) =
    #   FAIL worker-revision(unknown) — 읽은 리비전이 1 이 아닐 때만 [env] first-pod-replaced(전에는 읽기 실패도 [env] 로 가서 bootstrap 판정을 건너뛰었다)
    #   (리뷰 B2R2-5) restartCount 1 에서 --previous 를 못 읽으면 [env] first-container-log-unavailable — 지금 컨테이너로 판정하지 않는다(재시작한 worker 는 post_startup 을
    #   다시 돌아 Configuring 과 Instance is already setup 을 함께 남긴다 — ak11 core/setup/signals.py:33 · :38–40 · 거짓 STOP oobe-preempted). 읽혔는데 시작 줄이 없을 때만 지금 컨테이너
    if ($pods.ContainsKey('worker')) {
      $wp = $pods['worker']
      $wname = [string](& $prop (& $prop $wp 'metadata') 'name')
      $owner = @(@(& $prop (& $prop $wp 'metadata') 'ownerReferences') | Where-Object { & $eq (& $prop $_ 'kind') 'ReplicaSet' })
      $rev = ''
      $rsHit = 0
      if ($owner.Count -eq 1 -and $null -ne $rsl) {
        $on = [string](& $prop $owner[0] 'name')
        $rsi = @(@(& $prop $rsl 'items') | Where-Object { & $eq (& $prop (& $prop $_ 'metadata') 'name') $on })
        $rsHit = $rsi.Count
        if ($rsi.Count -eq 1) { $rev = [string](& $prop (& $prop (& $prop $rsi[0] 'metadata') 'annotations') 'deployment.kubernetes.io/revision') } }
      $wcs = @(@(& $prop (& $prop $wp 'status') 'containerStatuses') | Where-Object { & $eq (& $prop $_ 'name') 'worker' })
      $wrc = 0
      if ($wcs.Count -eq 1) { $wrc = [int](& $prop $wcs[0] 'restartCount') }
      $wrd = @(@(& $prop (& $prop $wp 'status') 'conditions') | Where-Object { (& $eq (& $prop $_ 'type') 'Ready') -and (& $eq (& $prop $_ 'status') 'True') }).Count -eq 1
      if ($null -eq $rsl) { & $take 'FAIL' 'replicasets-get' }
      elseif ($rev -cnotmatch '\A[1-9][0-9]*\z') {
        $why = if ($owner.Count -ne 1) { "owner ReplicaSet $($owner.Count)" } elseif ($rsHit -ne 1) { "목록에서 찾음 $rsHit" } elseif ($rev.Length -eq 0) { '어노테이션 없음' } else { '어노테이션 꼴 아님' }
        Write-Host "INFO bootstrap worker ReplicaSet 리비전을 읽지 못했다($why) — 판정하지 않는다"
        & $take 'FAIL' 'worker-revision(unknown)' }
      elseif (-not (& $eq $rev '1')) { $envCls = 'first-pod-replaced'; Write-Host "INFO bootstrap=[env] first-pod-replaced — worker ReplicaSet 리비전 $(& $show $rev)(첫 파드가 교체됐다) → 판정을 블록 S0 의 OOBE 선점 탐지로 넘긴다" }
      elseif ($wrc -ge 2) { $envCls = 'first-container-log-unavailable'; Write-Host "INFO bootstrap=[env] first-container-log-unavailable — worker restartCount $wrc(첫 컨테이너 로그를 못 읽는다) → 판정을 블록 S0 의 OOBE 선점 탐지로 넘긴다" }
      else {
        $boot = ''
        $txt = $null
        $which = ''
        $prevGone = $false
        if ($wrc -ge 1) {
          $lr = & $kube @('-n', 'identity', 'logs', $wname, '-c', 'worker', '--previous')
          if ($lr.rc -ne 0) { $prevGone = $true }
          elseif (& $hasPat $lr.lines $pBoot) { $txt = $lr.lines; $which = 'previous' }
          $lr = $null }
        if ($prevGone) { $envCls = 'first-container-log-unavailable'; Write-Host "INFO bootstrap=[env] first-container-log-unavailable — worker restartCount $wrc · --previous 를 읽지 못했다(첫 컨테이너 로그를 못 읽는다) → 판정을 블록 S0 의 OOBE 선점 탐지로 넘긴다" }
        else {
          if ($null -eq $txt) {
            $lr = & $kube @('-n', 'identity', 'logs', $wname, '-c', 'worker')
            if ($lr.rc -ne 0) { $boot = 'FAIL logs(worker)' }
            elseif (& $hasPat $lr.lines $pBoot) { $txt = $lr.lines; $which = 'current' }
            $lr = $null }
          if ($null -ne $txt) {
            if (& $hasPat $txt $pPre) { $boot = 'STOP oobe-preempted' }
            elseif (& $hasPat $txt $pInv) { $boot = 'FAIL bootstrap-blueprint-invalid' }
            elseif (& $hasPat $txt $pApf) { $boot = 'FAIL bootstrap-apply-failed' }
            else { $boot = 'PASS' } }
          elseif ($boot.Length -eq 0) { if ($wrd) { $boot = 'FAIL bootstrap-not-started' } else { $boot = 'WAIT bootstrap-pending' } }
          $txt = $null
          if (& $eq $boot 'PASS') { Write-Host "INFO bootstrap=configured container=$which"; $ok++ }
          else { $sp = $boot.IndexOf([char]' '); & $take $boot.Substring(0, $sp) $boot.Substring($sp + 1) } } } }
    $rsl = $null
    # ⑦ 로그 패턴(server · worker 지금 컨테이너 · --since=24h · 패턴별 수만 — 원문 출력 0)
    $n0 = $finds.Count
    $lpAll = $true
    $jit = @{ server = '-'; worker = '-' }
    foreach ($cp in @('server', 'worker')) {
      if (-not $pods.ContainsKey($cp)) { $lpAll = $false; continue }
      $pn = [string](& $prop (& $prop $pods[$cp] 'metadata') 'name')
      $lr = & $kube @('-n', 'identity', 'logs', $pn, '-c', $cp, '--since=24h')
      if ($lr.rc -ne 0) { & $take 'FAIL' "logs($cp)"; continue }
      $parts = @()
      foreach ($k in @($logPats.Keys)) {
        $c = [int](& $cntPat $lr.lines $logPats[$k])
        $parts += "$k=$c"
        if ($c -gt 0 -and (& $has $logErr $k)) { & $take 'FAIL' "log-pattern($k)" } }
      $jit[$cp] = [string](& $cntPat $lr.lines $pJit)
      $lr = $null
      Write-Host "INFO log-patterns $cp $($parts -join ' ')" }
    if ($lpAll -and $finds.Count -eq $n0) { $ok++ }
    # ⑧ · ⑨ port-forward(Start-Process — 로컬 포트 동적 · 표준 출력에서 읽는다 · finally 가 멈춘다) → Setup · health
    $tmp = [string](New-TemporaryFile).FullName
    [void]$tmps.Add($tmp)
    $pfOut = [string](New-TemporaryFile).FullName
    [void]$tmps.Add($pfOut)
    $pfErr = [string](New-TemporaryFile).FullName
    [void]$tmps.Add($pfErr)
    $pf = & $pfOpen
    $port = [string](& $pfPort)
    if ($port.Length -gt 0) {
      Write-Host "INFO port-forward 127.0.0.1:$port → svc/authentik-server:9000(Start-Process · 끝에 멈춘다)"
      $base = "http://127.0.0.1:$port"
      # ⑧ Setup 판정(1차 GET / 의 Location 경로 · 2차 HEAD /setup — $setupJudge · 다시 보기 각 1회)
      if (& $setupJudge) { $ok++ }
      # ⑨ health(live · ready — ready 503 은 10 초 뒤 1회)
      $hOk = $true
      $h1 = & $locReq 'GET' '/-/health/live/'
      $h2 = $null
      foreach ($try in 1, 2) {
        $h2 = & $locReq 'GET' '/-/health/ready/'
        if (-not (& $eq $h2.code '503')) { break }
        if ($try -eq 1) { Write-Host 'WAIT health ready 503 — 10 초 뒤 한 번 더 본다'; Start-Sleep -Seconds 10 } }
      foreach ($hp in @(@('health-live', $h1), @('health-ready', $h2))) {
        $hn = [string]$hp[0]
        $hr = $hp[1]
        $x = & $locBad $hr $hn
        if ($null -ne $x) { & $take $x.kind $x.what; $hOk = $false }
        elseif (& $eq $hr.code '503') { & $take 'WAIT' "$hn(503)"; $hOk = $false }
        elseif (-not (& $eq $hr.code '200')) { & $take 'FAIL' "$hn($($hr.code))"; $hOk = $false } }
      Write-Host "INFO health live=$(& $show $h1.code) ready=$(& $show $h2.code)"
      if ($hOk) { $ok++ } }
    # 정보: 메모리(VD-T080-mem)
    foreach ($ta in @(@('top', 'pod', '-n', 'identity'), @('top', 'node'))) {
      $tr = & $kube $ta
      if ($tr.rc -eq 0) { foreach ($tl in @(@($tr.lines) | Select-Object -First 12)) { Write-Host "INFO top $(& $clean $tl)" } }
      else { Write-Host "INFO top $($ta[1])=unavailable(exit $($tr.rc))" }
      $tr = $null }
    # 끝 줄 바로 앞(QJ-7′ — 수만 · 판정 바뀜 0 · 못 읽은 컨테이너 = -)
    Write-Host "INFO jit-disable-failed server=$($jit['server']) worker=$($jit['worker'])"
    $pick = & $pickEnd
    if ($null -ne $pick) { $end = "v1 g1 $($pick.kind) $($pick.what)"; return }
    if ($envCls.Length -gt 0) { $end = "[env] $envCls → S0"; return }
    if ($ok -ne 9) { Write-Host "FAIL 항목 $ok/9 만 통과했는데 찾음이 없다 — 블록 결함(사람 판단)"; $end = "v1 g1 FAIL internal($ok/9)"; return }
    $end = 'v1 g1 PASS 9/9' }
  finally {
    if ($null -ne $pf) {
      try { if (-not $pf.HasExited) { $null = $pf.Kill() } } catch { }
      try { $null = $pf.WaitForExit(5000) } catch { } }
    foreach ($t in @($tmps)) { Remove-Item -LiteralPath $t -ErrorAction SilentlyContinue }
    Remove-Variable lr, txt, hits, o, w, who, un, pl, rsl, el, dl, esl, app, tpl, il, r -ErrorAction SilentlyContinue
    try { while ($Error.Count -gt 0 -and -not [object]::ReferenceEquals($Error[0], $errTop)) { $Error.RemoveAt(0) } } catch { }
    if (-not $end) { $end = "$pfx STOP error($stage)" }
    Write-Host $end
  }
}
