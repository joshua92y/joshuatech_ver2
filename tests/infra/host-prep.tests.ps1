# tests/infra/host-prep.tests.ps1 — infra/bootstrap/host-prep.sh 정적 검사 스위트 (T014, test-first)
# Run: pwsh -NoProfile -File tests/infra/host-prep.tests.ps1
# Exit 0 = all pass, 1 = failures. 외부 프레임워크 없음(tests/agents·tests/infra/tofu 하네스와 같은 구조). 문자열 비교는 전부 Ordinal.
#
# fail closed: 대상 파일이 없으면 전 단언 FAIL. 유일한 SKIP은 syntax-1(bash -n) — Windows에서 Git bash를 찾지 못하면
# 'SKIP syntax-1 -- ...' 한 줄을 내고 합계(passed/failed)에 넣지 않는다(WSL의 System32\bash.exe는 쓰지 않는다: Windows 경로를 못 읽는다).
# SSH·노드 실행은 하지 않는다 — 원문을 읽는 정적 단언에 더해, RUN 절만 iptables 단계를 원문 그대로 떼어 이 PC 의 bash 로 픽스처에서 돌린다
# (가짜 iptables · 격리한 자식 환경 — 아래 RUN 절 머리 주석). 노드에서의 실행 검증(두 번 실행해 같은 결과)은 운영자가 한다(.claude/rules/infra.md).
#
# 검사 계약(host-prep.sh 구현자가 따라야 하는 형태 — 이 스위트가 곧 계약이다):
#   FILE   file-1 존재  file-2 첫 줄 '#!/usr/bin/env bash'  file-3 CR 없음(LF only)·끝 개행  file-4 'set -euo pipefail' 한 줄
#   FORBID forbid-1 'cloud-init clean' 없음  forbid-2 /var/lib/cloud 삭제 없음  forbid-3 ufw 편집/활성 없음
#          forbid-4 apt upgrade 없음  forbid-5 OCI 자격 설정(oci setup config·~/.oci/config 쓰기) 없음  forbid-6 authorized_keys rm 없음
#   IPT    ipt-1 6443/tcp  ipt-2 51820/udp  ipt-3 10250/tcp  ipt-4 파드 CIDR 규칙(기본 10.42.0.0/16)  ipt-5 VXLAN 8472 없음
#          ipt-6 REJECT 앞 삽입 앵커('-j REJECT')  ipt-7 netfilter-persistent reload  ipt-8 iptables -C 검증  ipt-9 K3s 활성 시 reload 회피 가드
#          ipt-10 FORWARD 앵커 부재 폴백(정책 ACCEPT → skip, 아니면 COMMIT 앞 append) + INPUT 앵커 부재는 die
#          (T098 보정 2026-12-23 — VD-T098-d) ipt-11 9100/tcp(node-exporter) 규칙 = 10250 과 같은 꼴 · input_rules 의 무조건 목록(두 역할)에서
#          10250 바로 뒤 · 코드에 한 번  ipt-12 'iptables OK (…)' 로그 줄이 9100/tcp 를 센다  ipt-13 주석의 포트 열거(VCN_CIDR 주석)에 9100 +
#          input_rules 의 근거 주석(VD-T098-d)  ipt-14 파일 삽입 · 라이브 삽입 · 적용 뒤 -C 검증 · summary 커널 목록이 모두 input_rules 를 돈다
#   RUN    (T098 보정 2026-12-23 — VD-T098-d) iptables 절((a))을 원문에서 그대로 떼어 bash 로 실제 실행한다 — 아래 「RUN」 절 머리 주석.
#          run-0 가짜 우선순위 탐침  run-1 새 노드(data · K3s 없음) rules.v4 렌더 · reload · 로그  run-2 같은 노드 재실행 = 변경 0
#          run-3 새 노드(platform) 9100 + 443  run-4 실행 중 노드(data · k3s-agent 활성) T014 상태 → 9100 한 줄만 파일 · 커널 REJECT 앞
#          run-5 그 재실행 = 변경 0  run-6 실행 중 노드(platform · k3s 활성)  run-7 라이브 삽입이 안 먹으면 적용 뒤 검증이 9100 에서 die
#          SELF-canary · SELF-home 자식 격리 자기검사
#   WG     wg-1 'lsmod | grep -q '^wireguard' || modprobe wireguard'  wg-2 /etc/modules-load.d/wireguard.conf  wg-3 등재 전 grep -qxF 가드
#   AK     ak-1 경로 /home/ubuntu/.ssh/authorized_keys  ak-2 NEW_PUBKEY 필수 + ed25519 정규식  ak-3 추가 전 grep -qxF 가드
#          ak-4 chmod 600 + chown ubuntu  ak-5 줄 수 출력  ak-6 제거 함수 호출은 정확히 1회이며 DROP_V1_KEY=1 게이트 안
#          ak-7 제거 함수에 세션 지문 가드(sshd 'Accepted publickey')  ak-8 제거 함수가 빈 결과로 파일을 덮어쓰지 않는다(-s 가드)
#   IDEM   idem-1 ensure_rule_before_reject: grep -qxF가 insert_rule_before 호출보다 앞  idem-2 write_if_changed: cmp -s
#          idem-3 apt_install_missing: dpkg-query 가드  idem-4 install_oci_cli: pipx list가 pipx install보다 앞
#          idem-5 install_vault_cli: 키링 -s 가드가 curl보다 앞  idem-6 setup_timezone: timedatectl show가 set-timezone보다 앞
#          idem-7 rules.v4·authorized_keys 교체는 같은 디렉터리 mktemp + mv(rename) 원자 교체('cat >' 덮어쓰기 없음)
#   CG     cg-1 stat -fc %T /sys/fs/cgroup == cgroup2fs
#   PKG    pkg-1 sqlite3·age  pkg-2 vault(HashiCorp apt, arch=arm64, signed-by, Pin: version)  pkg-3 oci-cli(pipx)
#          pkg-4 NODE_ROLE platform|data 검증 + platform 전용 게이트
#   UU     uu-1 50unattended-upgrades·20auto-upgrades  uu-2 -security 오리진만(주석 아닌 줄에 -updates 없음)  uu-3 Unattended-Upgrade "1"
#   TZ     tz-1 set-timezone Asia/Seoul
#   STDIN  stdin-1 마지막 줄 'main "$@" </dev/null; exit' (bash -s 스트리밍 시 자식이 스크립트 본문을 먹지 않게)
#   SECRET secret-1 비밀로 보이는 문자열 없음
#   SYNTAX syntax-1 bash -n (bash 없으면 SKIP)
#   RUN 은 bash 가 없으면 'SKIP run -- ...' 한 줄(합계 밖). 대상 파일 부재 · 추출 실패 · 탐침 실패는 SKIP 이 아니라 FAIL 이다(fail closed).
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$target = Join-Path $repo 'infra/bootstrap/host-prep.sh'

$script:pass = 0
$script:fail = 0

function Assert([string]$name, [bool]$cond, [string]$detail) {
    if ($cond) { $script:pass++; Write-Host "PASS $name" }
    else { $script:fail++; Write-Host "FAIL $name -- $detail" }
}

function Test-Group([string]$name, [scriptblock]$body) {
    try { . $body }
    catch { $script:fail++; Write-Host "FAIL $name -- unhandled $($_.Exception.GetType().Name): $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }
}

function Read-Text([string]$path) {
    $raw = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8)
    if ($raw.Length -gt 0 -and $raw[0] -eq [char]0xFEFF) { $raw = $raw.Substring(1) }
    return $raw
}

function Has([string]$hay, [string]$needle) { return $hay.IndexOf($needle, [StringComparison]::Ordinal) -ge 0 }
function Idx([string]$hay, [string]$needle) { return $hay.IndexOf($needle, [StringComparison]::Ordinal) }

# 'name() {' 부터 열 0의 '}' 까지 — 함수 본문. 없으면 $null(fail closed 단언용).
function Get-FunctionBody([string]$text, [string]$name) {
    $m = [regex]::Match($text, '(?ms)^' + [regex]::Escape($name) + '\(\) \{\n(.*?)^\}')
    if ($m.Success) { return $m.Groups[1].Value }
    return $null
}

# 주석(#로 시작) 아닌 줄만
function Get-CodeLines([string[]]$lines) { return @($lines | Where-Object { $_ -cnotmatch '^\s*#' }) }

if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
    # fail closed: 파일이 없으면 계약의 단언 전부 FAIL
    foreach ($n in @('file-1', 'file-2', 'file-3', 'file-4', 'forbid-1', 'forbid-2', 'forbid-3', 'forbid-4', 'forbid-5', 'forbid-6',
            'ipt-1', 'ipt-2', 'ipt-3', 'ipt-4', 'ipt-5', 'ipt-6', 'ipt-7', 'ipt-8', 'ipt-9', 'ipt-10', 'ipt-11', 'ipt-12', 'ipt-13', 'ipt-14',
            'run-1', 'run-2', 'run-3', 'run-4', 'run-5', 'run-6', 'run-7', 'wg-1', 'wg-2', 'wg-3',
            'ak-1', 'ak-2', 'ak-3', 'ak-4', 'ak-5', 'ak-6', 'ak-7', 'ak-8', 'idem-1', 'idem-2', 'idem-3', 'idem-4', 'idem-5', 'idem-6', 'idem-7',
            'cg-1', 'pkg-1', 'pkg-2', 'pkg-3', 'pkg-4', 'uu-1', 'uu-2', 'uu-3', 'tz-1', 'stdin-1', 'secret-1', 'syntax-1')) {
        Assert $n $false "missing: infra/bootstrap/host-prep.sh"
    }
    Write-Host "`n$($script:pass) passed, $($script:fail) failed"
    exit 1
}

$text = Read-Text $target
$lines = $text -split "`n"
$code = Get-CodeLines $lines
$codeText = ($code -join "`n")

# ---------- FILE ----------
Test-Group 'file' {
    Assert 'file-1: infra/bootstrap/host-prep.sh exists' $true ''
    Assert 'file-2: first line is #!/usr/bin/env bash' ([string]::Equals($lines[0], '#!/usr/bin/env bash', [StringComparison]::Ordinal)) "first line: '$($lines[0])'"
    Assert 'file-3: LF only (no CR) and ends with newline' ((-not (Has $text "`r")) -and $text.EndsWith("`n", [StringComparison]::Ordinal)) 'CR found or missing final newline (.gitattributes forces LF; bash chokes on CRLF)'
    Assert 'file-4: set -euo pipefail present as a whole line' (@($lines | Where-Object { [string]::Equals($_, 'set -euo pipefail', [StringComparison]::Ordinal) }).Count -ge 1) 'no exact line "set -euo pipefail"'
}

# ---------- FORBID ----------
Test-Group 'forbid' {
    Assert 'forbid-1: no "cloud-init clean"' (-not (Has $codeText 'cloud-init clean')) 'cloud-init clean re-injects the immutable-metadata v1 key on next boot'
    Assert 'forbid-2: no deletion of /var/lib/cloud' ($codeText -cnotmatch '\brm\b[^\n]*/var/lib/cloud') 'rm ... /var/lib/cloud found'
    Assert 'forbid-3: ufw is never edited or enabled' ($codeText -cnotmatch '\bufw\s+(allow|deny|enable|default|reject|route|insert)\b') 'ufw editing found (Oracle: never edit rules with ufw on OCI Ubuntu)'
    Assert 'forbid-4: no apt-get upgrade / dist-upgrade' ($codeText -cnotmatch '\bapt(-get)?\s+(dist-)?upgrade\b') 'apt upgrade found (host-prep installs packages only)'
    Assert 'forbid-5: no OCI credential setup (oci setup config / ~/.oci/config write)' ((-not (Has $codeText 'oci setup')) -and ($codeText -cnotmatch '\.oci/config')) 'instance-principal is a runtime flag; nothing secret is configured'
    # rm 의 인자(옵션 뒤 첫 경로)가 authorized_keys 또는 $AK_FILE 인 경우만 — 같은 줄의 메시지 문자열은 보지 않는다
    Assert 'forbid-6: authorized_keys is never rm-ed' ($codeText -cnotmatch '\brm\s+(-[A-Za-z]+\s+)*("?\$\{?AK_FILE\}?"?|\S*authorized_keys)') 'rm <...>authorized_keys / rm "$AK_FILE" found'
}

# ---------- IPT ----------
Test-Group 'ipt' {
    Assert 'ipt-1: 6443/tcp ACCEPT rule' ($codeText -cmatch '-A INPUT -s \$VCN_CIDR -p tcp -m tcp --dport 6443 -j ACCEPT') 'expected "-A INPUT -s $VCN_CIDR -p tcp -m tcp --dport 6443 -j ACCEPT"'
    Assert 'ipt-2: 51820/udp ACCEPT rule (flannel wireguard-native)' ($codeText -cmatch '-A INPUT -s \$VCN_CIDR -p udp -m udp --dport 51820 -j ACCEPT') 'expected "-A INPUT -s $VCN_CIDR -p udp -m udp --dport 51820 -j ACCEPT"'
    Assert 'ipt-3: 10250/tcp ACCEPT rule' ($codeText -cmatch '-A INPUT -s \$VCN_CIDR -p tcp -m tcp --dport 10250 -j ACCEPT') 'expected "-A INPUT -s $VCN_CIDR -p tcp -m tcp --dport 10250 -j ACCEPT"'
    Assert 'ipt-4: pod CIDR rule with K3s default 10.42.0.0/16' ((Has $codeText '-A INPUT -s $POD_CIDR -j ACCEPT') -and (Has $codeText 'POD_CIDR="${POD_CIDR:-10.42.0.0/16}"')) 'expected "-A INPUT -s $POD_CIDR -j ACCEPT" and default POD_CIDR 10.42.0.0/16'
    Assert 'ipt-5: no VXLAN 8472 anywhere in code' (-not (Has $codeText '8472')) 'wireguard-native uses 51820/udp only; 8472 must not be opened'
    Assert 'ipt-6: rules are inserted before the "-j REJECT" anchor' ((Has $codeText 'insert_rule_before "^-A $chain -j REJECT" "$rule"') -and (Has $codeText '$0 ~ anchor { print rule; done = 1 }')) 'insert_rule_before "^-A $chain -j REJECT" call / awk anchor insert not found'
    Assert 'ipt-10: FORWARD anchor fallback (policy ACCEPT -> skip; else append before COMMIT) and INPUT anchor missing -> die' ((Has $codeText 'grep -qE ''^:FORWARD ACCEPT '' "$RULES_V4"') -and (Has $codeText 'insert_rule_before ''^COMMIT$'' "$rule"') -and (Has $codeText 'die "$RULES_V4 에 ''-A $chain -j REJECT'' 줄이 없다')) 'FORWARD fallback branches or INPUT die missing'
    Assert 'ipt-7: netfilter-persistent reload' (Has $codeText 'netfilter-persistent reload') 'missing netfilter-persistent reload'
    Assert 'ipt-8: live verification with iptables -C' ($codeText -cmatch 'iptables \$\{rule/#-A /-C \}') 'missing iptables -C verification'
    Assert 'ipt-9: full reload is skipped while k3s/k3s-agent is active' ((Has $codeText 'systemctl is-active --quiet k3s') -and (Has $codeText 'systemctl is-active --quiet k3s-agent')) 'iptables-restore would flush kube-proxy/flannel chains'
    # (T098 보정 2026-12-23 — VD-T098-d) 9100/tcp(node-exporter): 10250 과 같은 꼴 · 같은 목록(두 역할 — platform 게이트 앞) · 10250 바로 뒤
    $ib = Get-FunctionBody $text 'input_rules'
    $i10250 = if ($null -ne $ib) { Idx $ib '"-A INPUT -s $VCN_CIDR -p tcp -m tcp --dport 10250 -j ACCEPT" \' } else { -1 }
    $i9100 = if ($null -ne $ib) { Idx $ib '"-A INPUT -s $VCN_CIDR -p tcp -m tcp --dport 9100 -j ACCEPT" \' } else { -1 }
    $iPod = if ($null -ne $ib) { Idx $ib '"-A INPUT -s $POD_CIDR -j ACCEPT" \' } else { -1 }
    $iGate = if ($null -ne $ib) { Idx $ib 'if [ "$NODE_ROLE" = platform ]; then' } else { -1 }
    $n9100 = [regex]::Matches($codeText, '--dport 9100\b').Count
    Assert 'ipt-11: 9100/tcp ACCEPT rule from $VCN_CIDR (same shape as 10250) in the unconditional input_rules list (both roles), right after 10250, once in code' ($i10250 -ge 0 -and $i9100 -gt $i10250 -and $iPod -gt $i9100 -and $iGate -gt $iPod -and $n9100 -eq 1) "input_rules=$($null -ne $ib) 10250@$i10250 9100@$i9100 pod@$iPod gate@$iGate; '--dport 9100' in code x$n9100 (expected 1)"
    Assert 'ipt-12: the "iptables OK (...)" log line lists 9100/tcp after 10250/tcp' (Has $codeText 'log "iptables OK (6443/tcp, 51820/udp, 10250/tcp, 9100/tcp, pod $POD_CIDR, svc $SERVICE_CIDR, forward $POD_CIDR') 'expected log "iptables OK (6443/tcp, 51820/udp, 10250/tcp, 9100/tcp, pod $POD_CIDR, ..."'
    $vi = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if ([string]::Equals($lines[$i], 'VCN_CIDR="${VCN_CIDR:-10.0.0.0/16}"', [StringComparison]::Ordinal)) { $vi = $i; break } }
    $vcnComment = if ($vi -ge 2) { ($lines[($vi - 2)..($vi - 1)] -join "`n") } else { '' }
    Assert 'ipt-13: port enumerations in comments include 9100 (VCN_CIDR comment) and input_rules carries the VD-T098-d rationale' ((Has $vcnComment '9100') -and $vcnComment.StartsWith('#', [StringComparison]::Ordinal) -and $null -ne $ib -and (Has $ib 'VD-T098-d') -and (Has $ib 'masquerade')) "VCN_CIDR line@$vi comment-has-9100=$(Has $vcnComment '9100'); input_rules VD-T098-d=$($null -ne $ib -and (Has $ib 'VD-T098-d')) masquerade=$($null -ne $ib -and (Has $ib 'masquerade'))"
    # 새 INPUT 규칙이 따로 손대지 않아도 네 경로를 모두 타는지(목록 하나가 정본) — 파일 삽입 · 라이브 삽입 · 적용 뒤 -C 검증 · summary 커널 목록
    $sb = Get-FunctionBody $text 'setup_iptables'
    $sm = Get-FunctionBody $text 'summary'
    Assert 'ipt-14: rules.v4 insert, live insert, post-apply -C verification and the summary kernel listing all iterate input_rules (one list is the source of truth)' ($null -ne $sb -and $null -ne $sm -and (Has $sb 'do ensure_rule_before_reject INPUT "$rule"; done < <(input_rules)') -and (Has $sb 'do live_insert_before_reject INPUT "$rule"; done < <(input_rules)') -and (Has $sb 'done < <(input_rules; forward_rules)') -and (Has $sm 'done < <(input_rules; forward_rules)')) "setup_iptables=$($null -ne $sb) summary=$($null -ne $sm)"
}

# ---------- WG ----------
Test-Group 'wg' {
    Assert 'wg-1: lsmod | grep -q ''^wireguard'' || modprobe wireguard' (Has $codeText "lsmod | grep -q '^wireguard' || modprobe wireguard") 'exact task-text form expected'
    Assert 'wg-2: /etc/modules-load.d/wireguard.conf' (Has $codeText 'WG_MODULES_CONF=/etc/modules-load.d/wireguard.conf') 'missing WG_MODULES_CONF=/etc/modules-load.d/wireguard.conf'
    $b = Get-FunctionBody $text 'setup_wireguard_module'
    Assert 'wg-3: modules-load entry guarded by grep -qxF before append' ($null -ne $b -and (Has $b 'grep -qxF wireguard "$WG_MODULES_CONF"') -and ((Idx $b 'grep -qxF wireguard') -lt (Idx $b '>> "$WG_MODULES_CONF"'))) 'setup_wireguard_module missing or guard not before append'
}

# ---------- AK ----------
Test-Group 'ak' {
    Assert 'ak-1: authorized_keys path /home/ubuntu/.ssh/authorized_keys' ((Has $codeText 'AK_DIR=/home/ubuntu/.ssh') -and (Has $codeText 'AK_FILE="$AK_DIR/authorized_keys"')) 'path constants missing'
    Assert 'ak-2: NEW_PUBKEY required and validated as exactly ssh-ed25519 | sk-ssh-ed25519@openssh.com' ((Has $codeText '[ -n "${NEW_PUBKEY:-}" ] || die') -and (Has $codeText '^(ssh-ed25519|sk-ssh-ed25519@openssh\.com) [A-Za-z0-9+/]+=*( [^[:cntrl:]]*)?$')) 'required check or tightened ed25519 regex missing'
    $b = Get-FunctionBody $text 'setup_authorized_keys'
    Assert 'ak-3: add guarded by grep -qxF -- "$NEW_PUBKEY" before append' ($null -ne $b -and (Has $b 'grep -qxF -- "$NEW_PUBKEY" "$AK_FILE"') -and ((Idx $b 'grep -qxF -- "$NEW_PUBKEY"') -lt (Idx $b '>> "$AK_FILE"'))) 'setup_authorized_keys missing or guard not before append'
    Assert 'ak-4: chmod 600 + chown ubuntu:ubuntu on authorized_keys' ($null -ne $b -and (Has $b 'chmod 600 "$AK_FILE"') -and (Has $b 'chown ubuntu:ubuntu "$AK_FILE"')) 'perm/owner fix missing'
    Assert 'ak-5: resulting line count is printed' ($null -ne $b -and (Has $b 'AK_LINES=$(grep -c . "$AK_FILE"') -and (Has $b 'authorized_keys 줄 수: $AK_LINES')) 'line count print missing'
    # ak-6: 제거 함수 호출(정의 제외)은 정확히 1회, DROP_V1_KEY=1 게이트 블록 안
    $callLines = @()
    for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -cmatch '^\s+drop_other_keys\s*$') { $callLines += $i } }
    $gateStart = -1; $gateEnd = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if ([string]::Equals($lines[$i], '  if [ "${DROP_V1_KEY:-0}" = 1 ]; then', [StringComparison]::Ordinal)) { $gateStart = $i; break } }
    if ($gateStart -ge 0) {
        for ($i = $gateStart + 1; $i -lt $lines.Count; $i++) { if ($lines[$i] -cmatch '^  (else|fi)\s*$') { $gateEnd = $i; break } }
    }
    $inGate = ($callLines.Count -eq 1 -and $gateStart -ge 0 -and $gateEnd -gt $gateStart -and $callLines[0] -gt $gateStart -and $callLines[0] -lt $gateEnd)
    Assert 'ak-6: drop_other_keys is called exactly once, inside the DROP_V1_KEY=1 gate' $inGate "calls=$($callLines.Count) gate=[$gateStart,$gateEnd] call=$($callLines -join ',')"
    $d = Get-FunctionBody $text 'drop_other_keys'
    Assert 'ak-7: drop_other_keys refuses unless this session logged in with NEW_PUBKEY (sshd Accepted publickey fingerprint)' ($null -ne $d -and (Has $d 'current_session_fingerprint') -and (Has $codeText 'Accepted publickey for ubuntu') -and (Has $d '[ "$have" = "$want" ] || die')) 'session fingerprint guard missing'
    Assert 'ak-8: drop_other_keys never replaces the file with an empty result (-s guard before the atomic mv)' ($null -ne $d -and (Has $d '[ -s "$tmp" ] ||') -and (Has $d 'mktemp -p "$AK_DIR"') -and (Has $d 'mv -f "$tmp" "$AK_FILE"') -and ((Idx $d '[ -s "$tmp" ] ||') -lt (Idx $d 'mv -f "$tmp" "$AK_FILE"'))) '-s guard missing, or not before mv, or temp not in $AK_DIR'
}

# ---------- IDEM ----------
Test-Group 'idem' {
    $b = Get-FunctionBody $text 'ensure_rule_before_reject'
    Assert 'idem-1: ensure_rule_before_reject greps (-qxF) before calling insert_rule_before' ($null -ne $b -and (Has $b 'grep -qxF -- "$rule" "$RULES_V4"') -and ((Idx $b 'grep -qxF') -lt (Idx $b 'insert_rule_before'))) 'guard missing or after insert'
    $b = Get-FunctionBody $text 'insert_rule_before'
    Assert 'idem-7: insert_rule_before replaces rules.v4 atomically (same-dir mktemp + mv), never "cat >" overwrite' ($null -ne $b -and (Has $b 'mktemp -p "$(dirname "$RULES_V4")"') -and (Has $b 'mv -f "$tmp" "$RULES_V4"') -and (-not (Has $codeText 'cat "$tmp" > "$RULES_V4"'))) 'atomic replace missing or cat > overwrite present'
    $b = Get-FunctionBody $text 'write_if_changed'
    Assert 'idem-2: write_if_changed compares with cmp -s before writing' ($null -ne $b -and (Has $b 'cmp -s') -and ((Idx $b 'cmp -s') -lt (Idx $b 'install -m'))) 'cmp -s guard missing'
    $b = Get-FunctionBody $text 'apt_install_missing'
    Assert 'idem-3: apt_install_missing checks dpkg-query before apt-get install' ($null -ne $b -and (Has $b 'dpkg-query -W') -and ((Idx $b 'dpkg-query -W') -lt (Idx $b 'apt-get install'))) 'dpkg-query guard missing'
    $b = Get-FunctionBody $text 'install_oci_cli'
    Assert 'idem-4: install_oci_cli checks pipx list before pipx install' ($null -ne $b -and (Has $b 'pipx list --short') -and ((Idx $b 'pipx list --short') -lt (Idx $b 'pipx install oci-cli'))) 'pipx list guard missing'
    $b = Get-FunctionBody $text 'install_vault_cli'
    Assert 'idem-5: install_vault_cli downloads the keyring only when absent (-s guard before curl)' ($null -ne $b -and (Has $b '[ ! -s "$HC_KEYRING" ]') -and ((Idx $b '[ ! -s "$HC_KEYRING" ]') -lt (Idx $b 'curl -fsSL'))) 'keyring guard missing'
    $b = Get-FunctionBody $text 'setup_timezone'
    Assert 'idem-6: setup_timezone reads current zone before set-timezone' ($null -ne $b -and (Has $b 'timedatectl show -p Timezone --value') -and ((Idx $b 'timedatectl show') -lt (Idx $b 'timedatectl set-timezone'))) 'timezone guard missing'
}

# ---------- CG ----------
Test-Group 'cg' {
    Assert 'cg-1: cgroup v2 check (stat -fc %T /sys/fs/cgroup == cgroup2fs, fail otherwise)' ((Has $codeText 'stat -fc %T /sys/fs/cgroup') -and (Has $codeText '[ "$fs" = cgroup2fs ] || die')) 'cgroup2fs check missing'
}

# ---------- PKG ----------
Test-Group 'pkg' {
    Assert 'pkg-1: sqlite3 and age installed via apt' ($codeText -cmatch 'apt_install_missing [^\n]*\bsqlite3\b[^\n]*\bage\b') 'apt_install_missing ... sqlite3 ... age missing'
    Assert 'pkg-2: vault CLI from the official HashiCorp apt repo (arm64, signed-by, major pinned)' ((Has $codeText 'https://apt.releases.hashicorp.com') -and (Has $codeText 'deb [arch=arm64 signed-by=$HC_KEYRING] https://apt.releases.hashicorp.com noble main') -and (Has $codeText 'Pin: version') -and (Has $codeText 'VAULT_MAJOR=2')) 'hashicorp repo/pin missing'
    Assert 'pkg-3: OCI CLI via pipx (no pip pollution), instance principal only at runtime' ((Has $codeText 'pipx install oci-cli') -and (Has $codeText 'PIPX_HOME_DIR=/opt/pipx') -and (Has $codeText 'export PIPX_HOME="$PIPX_HOME_DIR"') -and (Has $text '--auth instance_principal')) 'pipx oci-cli install (PIPX_HOME_DIR=/opt/pipx, export PIPX_HOME) missing'
    Assert 'pkg-4: NODE_ROLE validated (platform|data) and platform-only gate for vault/oci' ((Has $codeText 'case "${NODE_ROLE:-}" in platform|data)') -and (Has $codeText 'if [ "$NODE_ROLE" = platform ]; then')) 'NODE_ROLE validation/gate missing'
}

# ---------- UU ----------
Test-Group 'uu' {
    Assert 'uu-1: writes 50unattended-upgrades and 20auto-upgrades' ((Has $codeText 'UU_CONF=/etc/apt/apt.conf.d/50unattended-upgrades') -and (Has $codeText 'UU_AUTO=/etc/apt/apt.conf.d/20auto-upgrades')) 'paths missing'
    $sec = @($lines | Where-Object { $_ -cmatch '^\s*"\$\{distro_id\}[A-Za-z]*:\$\{distro_codename\}-[a-z-]*security";' })
    $upd = @($lines | Where-Object { $_ -cmatch '^\s*"\$\{distro_id\}:\$\{distro_codename\}(-updates|-proposed|-backports)?";' })
    Assert 'uu-2: Allowed-Origins are security pockets only (no release/-updates/-proposed/-backports lines)' ($sec.Count -ge 1 -and $upd.Count -eq 0) "security lines=$($sec.Count), non-security lines=$($upd.Count)"
    Assert 'uu-3: APT::Periodic::Unattended-Upgrade "1" and Update-Package-Lists "1"' ((Has $codeText 'APT::Periodic::Unattended-Upgrade "1";') -and (Has $codeText 'APT::Periodic::Update-Package-Lists "1";')) 'periodic settings missing'
}

# ---------- TZ ----------
Test-Group 'tz' {
    Assert 'tz-1: timedatectl set-timezone Asia/Seoul' ((Has $codeText 'TZ_WANT=Asia/Seoul') -and (Has $codeText 'timedatectl set-timezone "$TZ_WANT"')) 'timezone step missing'
}

# ---------- STDIN ----------
Test-Group 'stdin' {
    $nonEmpty = @($lines | Where-Object { $_.Length -gt 0 })
    $last = if ($nonEmpty.Count -gt 0) { $nonEmpty[$nonEmpty.Count - 1] } else { '' }
    Assert 'stdin-1: last line is main "$@" </dev/null; exit (safe under bash -s streaming)' ([string]::Equals($last, 'main "$@" </dev/null; exit', [StringComparison]::Ordinal)) "last line: '$last'"
}

# ---------- SECRET ----------
Test-Group 'secret' {
    $patterns = @(
        '-----BEGIN [A-Z ]*PRIVATE KEY-----',
        'AKIA[0-9A-Z]{16}',
        'hvs\.[A-Za-z0-9]{20,}',
        'ghp_[A-Za-z0-9]{30,}',
        'ssh-rsa AAAA',
        'ssh-ed25519 AAAA',
        'ocid1\.(user|tenancy|key|instance|credential)\.',
        '(?i)(password|passwd|secret|api[_-]?key|token)\s*=\s*[''"][^''"$][^''"]{7,}[''"]',
        '(?i)CLOUDFLARE_API_TOKEN\s*=\s*\S'
    )
    $hits = @()
    foreach ($p in $patterns) { if ($text -cmatch $p) { $hits += $p } }
    Assert 'secret-1: no secret-looking strings (private key blocks, cloud tokens, embedded public keys/OCIDs, literal passwords)' ($hits.Count -eq 0) ("matched: " + ($hits -join ' | '))
}

# ---------- SYNTAX ----------
Test-Group 'syntax' {
    $bash = $null
    foreach ($c in @('C:\Program Files\Git\bin\bash.exe', 'C:\Program Files\Git\usr\bin\bash.exe')) { if (Test-Path -LiteralPath $c -PathType Leaf) { $bash = $c; break } }
    if (-not $bash) {
        $cmd = Get-Command bash -ErrorAction SilentlyContinue
        if ($cmd -and $cmd.Source -and $cmd.Source -notmatch '(?i)\\System32\\') { $bash = $cmd.Source }
    }
    if (-not $bash) {
        Write-Host 'SKIP syntax-1 -- bash -n: no Git/POSIX bash found on this machine (WSL System32 bash is not used); run "bash -n infra/bootstrap/host-prep.sh" where bash exists'
    } else {
        $unixPath = $target -replace '\\', '/'
        $out = & $bash -n $unixPath 2>&1 | Out-String
        $c = $LASTEXITCODE
        Assert "syntax-1: bash -n passes ($bash)" ($c -eq 0) "exit=$c; $($out.Trim())"
    }
}

# ---------- RUN (T098 보정 2026-12-23 — VD-T098-d) ----------
# iptables 절 '# ---------- (a) iptables ----------' 부터 '# ---------- (e) 패키지 ----------' 앞까지(input_rules · forward_rules · insert_rule_before ·
#   ensure_rule_before_reject · live_insert_before_reject · setup_iptables)와 상수 POD_CIDR · SERVICE_CIDR · VCN_CIDR 세 줄, 한 줄 함수 log · warn ·
#   die · mark_changed 를 원문에서 글자 그대로 떼어 드라이버(픽스처)에 싣고 bash 로 실제 실행한다. RULES_V4 · NODE_ROLE 은 드라이버가 픽스처 값으로
#   준다. 떼어 낸 절의 코드 줄(주석 줄 제외)에 /etc/ · /var/ · /usr/ · /root/ · /home/ · $HOME · ~/ 가 있으면 실행하지 않는다(FAIL) — 픽스처 밖을
#   건드릴 수 있는 회귀는 돌리지 않는다. 이 PC 의 방화벽 · /etc 에는 닿지 않는다(iptables 계열은 전부 가짜).
# 가짜(PATH 맨 앞 — 시작할 때 우선순위 탐침 run-0): iptables(-C · -S · -I · -A 만 — 체인별 상태 파일 state/kernel.<체인>, 줄마다 '-A <체인> …' ·
#   -S 는 첫 줄에 '-P <체인> ACCEPT' · state/drop-writes 가 있으면 -I · -A 가 성공만 하고 아무것도 넣지 않는다) · systemctl(is-active --quiet <unit>
#   만 — state/active.<unit> 이 있으면 활성) · netfilter-persistent(reload 만 = rules.v4 의 *filter INPUT · FORWARD 규칙으로 커널 상태를 통째로
#   바꾼다 — 런타임 체인이 사라지는 실제 iptables-restore 와 같다). 덫(불리면 기록 + exit 99): iptables-restore · iptables-save · ip6tables ·
#   apt-get · modprobe · ufw. 가짜마다 호출을 state/calls.log 에 남긴다(실행마다 비운다).
# 픽스처 rules.v4 = OCI Ubuntu 이미지 기본 꼴(22 · ICMP · NTP · lo · RELATED,ESTABLISHED + 마지막 INPUT · FORWARD REJECT + InstanceServices —
#   그 체인의 REJECT 는 앵커가 아니다). 'T014 상태' = 그 위에 T014 가 넣은 7(data) · 8(platform) 줄(docs/runbooks/bootstrap.md §2 T014 실행 기록).
#   실행 중 노드의 커널 INPUT · FORWARD 는 K3s 런타임 점프(kube-router · kube-proxy · flannel — 주소 없음)가 맨 앞에 있는 꼴이다.
# 자식 격리(CLAUDE.md 「Test harnesses reach the real operator home and environment」): 자식 환경은 비운 뒤 허용 목록만 준다 — HOME · USERPROFILE ·
#   APPDATA · LOCALAPPDATA · OneDrive · OneDriveConsumer · OneDriveCommercial = 픽스처 home/, TMP · TEMP · TMPDIR = 픽스처 tmp/, PATH = 가짜 bin +
#   bash 디렉터리(Windows 는 Git usr/bin — Git bin/bash.exe 는 PATH 앞에 /mingw64/bin:/usr/bin 을 붙인다), LC_ALL=C, Windows 는 SYSTEMROOT ·
#   WINDIR · MSYS_NO_PATHCONV · MSYS2_ARG_CONV_EXCL, 그리고 HP_*(픽스처 경로 · 역할 · 기대 홈). 드라이버는 setup_iptables 전에 자식 안에서 그 값이
#   픽스처를 가리키는지 비교해 'isolation: ok' 만 낸다(값은 출력하지 않는다 — 어긋나면 exit 97 로 아무것도 실행하지 않는다).
#   부모 프로세스에만 심은 카나리(JT_HP_CANARY)는 자식 출력 · 픽스처 어디에도 없어야 하고(SELF-canary), 실제 홈의 감시 항목(최상위의 이름 +
#   LastWriteTimeUtc 만 — 그 안은 열지 않는다)은 실행 앞뒤가 같아야 한다(SELF-home). 실패 문구에는 실제 홈 경로를 싣지 않는다(이름만).
function Find-RunBash {
    if ($IsWindows) {
        $roots = [Collections.Generic.List[string]]::new()
        foreach ($r in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramW6432)) { if ($r) { $roots.Add((Join-Path $r 'Git')) } }
        if ($env:LOCALAPPDATA) { $roots.Add((Join-Path $env:LOCALAPPDATA 'Programs/Git')) }
        foreach ($r in $roots) {
            $c = Join-Path $r 'usr/bin/bash.exe'
            if (Test-Path -LiteralPath $c -PathType Leaf) { return (Resolve-Path -LiteralPath $c).Path }
        }
        return $null
    }
    $cmd = Get-Command bash -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { return $cmd.Source }
    return $null
}
function Bash-Path([string]$p) { return $p.Replace('\', '/') }
function Same([string]$a, [string]$b) { return [string]::Equals($a, $b, [StringComparison]::Ordinal) }
function Same-Lines([string[]]$a, [string[]]$b) {
    if ($null -eq $a -or $null -eq $b -or $a.Count -ne $b.Count) { return $false }
    for ($i = 0; $i -lt $a.Count; $i++) { if (-not (Same $a[$i] $b[$i])) { return $false } }
    return $true
}
function Join-Lf([string[]]$l) { return (($l -join "`n") + "`n") }
function Write-Lf([string]$path, [string]$t) {
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
    [IO.File]::WriteAllText($path, $t, [Text.UTF8Encoding]::new($false))
}
function Read-Lf([string]$path) { if ([IO.File]::Exists($path)) { return [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) } else { return $null } }
function Read-NonEmptyLines([string]$path) {
    $t = Read-Lf $path
    if ($null -eq $t) { return [string[]]@() }
    return [string[]]@($t -split "`n" | Where-Object { $_ -ne '' })
}
# $lines 의 첫 $anchor 줄 바로 앞에 $new 를 넣는다(없으면 예외 — 픽스처 오류)
function Insert-Before([string[]]$lines, [string]$anchor, [string[]]$new) {
    $out = [Collections.Generic.List[string]]::new(); $done = $false
    foreach ($l in $lines) {
        if (-not $done -and (Same $l $anchor)) { foreach ($n in $new) { $out.Add($n) }; $done = $true }
        $out.Add($l)
    }
    if (-not $done) { throw "fixture: anchor not found: $anchor" }
    return [string[]]$out.ToArray()
}
function Get-ChainLines([string[]]$lines, [string]$chain) { return [string[]]@($lines | Where-Object { $_.StartsWith("-A $chain ", [StringComparison]::Ordinal) }) }

# 원문에서 iptables 절 · 상수 · 로그 함수를 떼어 드라이버 글을 만든다. 실패하면 Ok=$false + 이유(fail closed).
function New-HpDriverText([string]$src) {
    $consts = @([regex]::Matches($src, '(?m)^(?:POD_CIDR|SERVICE_CIDR|VCN_CIDR)="\$\{(?:POD_CIDR|SERVICE_CIDR|VCN_CIDR):-[0-9./]+\}"$') | ForEach-Object { $_.Value })
    $helpers = @([regex]::Matches($src, '(?m)^(?:log|warn|die|mark_changed)\(\) +\{ [^\n]* \}$') | ForEach-Object { $_.Value })
    $a = Idx $src '# ---------- (a) iptables ----------'
    $e = Idx $src '# ---------- (e) 패키지 ----------'
    if ($consts.Count -ne 3 -or $helpers.Count -ne 4 -or $a -lt 0 -or $e -le $a) {
        return [pscustomobject]@{ Ok = $false; Why = "extract: consts=$($consts.Count)/3 helpers=$($helpers.Count)/4 section=[$a,$e]"; Text = '' }
    }
    $section = $src.Substring($a, $e - $a)
    $sectionCode = (Get-CodeLines ($section -split "`n")) -join "`n"
    $bad = @(@('/etc/', '/var/', '/usr/', '/root/', '/home/', '$HOME', '${HOME', '~/') | Where-Object { Has $sectionCode $_ })
    if ($bad.Count -gt 0) { return [pscustomobject]@{ Ok = $false; Why = "refusing to run: the iptables section code names $($bad -join ' ') (could reach outside the fixture)"; Text = '' } }
    $pre = @'
set -euo pipefail
# tests/infra/host-prep.tests.ps1 RUN 드라이버(픽스처): 격리 확인 → infra/bootstrap/host-prep.sh 의 iptables 절만 실행
hp_norm() { [ -n "$1" ] || return 0; if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else printf '%s' "$1"; fi; }
if command -v cygpath >/dev/null 2>&1; then shopt -s nocasematch; fi
hp_iso=ok
hp_chk() { local want=$1 v n; shift; for v in "$@"; do n=$(hp_norm "${!v:-}"); case "$n" in "$want"|"$want"/*) ;; *) hp_iso="FAIL($v)" ;; esac; done; }
hp_chk "$HP_EXPECT_HOME" HOME USERPROFILE APPDATA LOCALAPPDATA OneDrive OneDriveConsumer OneDriveCommercial
hp_chk "$HP_EXPECT_TMP" TMP TEMP TMPDIR
[ -z "${JT_HP_CANARY:-}" ] || hp_iso="FAIL(canary)"
printf 'isolation: %s\n' "$hp_iso"
[ "$hp_iso" = ok ] || exit 97
shopt -u nocasematch
'@
    $mid = @'
RULES_V4="$HP_RULES"
NODE_ROLE="$HP_ROLE"
CHANGES=()
'@
    $post = @'
setup_iptables </dev/null
printf 'changes this run: %d\n' "${#CHANGES[@]}"
'@
    $t = (@($pre.TrimEnd("`n"), ($consts -join "`n"), $mid.TrimEnd("`n"), ($helpers -join "`n"), $section.TrimEnd("`n"), $post.TrimEnd("`n")) -join "`n") + "`n"
    return [pscustomobject]@{ Ok = $true; Why = ''; Text = ($t -replace "`r`n", "`n") }
}

$hpFakes = [ordered]@{}
$hpFakes['iptables'] = @'
#!/bin/sh
# fake iptables (host-prep harness): kernel rules live in $HP_STATE/kernel.<CHAIN>, one '-A <CHAIN> ...' per line
S="$HP_STATE"
printf 'iptables %s\n' "$*" >> "$S/calls.log"
[ "$#" -ge 2 ] || { echo "fake iptables: need op and chain" >&2; exit 2; }
op=$1; chain=$2; shift 2
f="$S/kernel.$chain"
[ -f "$f" ] || { echo "fake iptables: no chain $chain" >&2; exit 1; }
case "$op" in
  -C) grep -qxF -- "-A $chain $*" "$f" ;;
  -S) [ "$#" -eq 0 ] || exit 2; printf -- '-P %s ACCEPT\n' "$chain"; cat "$f" ;;
  -A) [ -f "$S/drop-writes" ] && exit 0; printf -- '-A %s %s\n' "$chain" "$*" >> "$f" ;;
  -I) n=$1; shift; [ -f "$S/drop-writes" ] && exit 0
      awk -v n="$n" -v r="-A $chain $*" 'NR == n { print r; d = 1 } { print } END { if (!d) print r }' "$f" > "$f.tmp" && mv -f "$f.tmp" "$f" ;;
  *) echo "fake iptables: unsupported $op" >&2; exit 2 ;;
esac
'@
$hpFakes['systemctl'] = @'
#!/bin/sh
# fake systemctl (host-prep harness): only "is-active --quiet <unit>" -> active iff $HP_STATE/active.<unit> exists
printf 'systemctl %s\n' "$*" >> "$HP_STATE/calls.log"
if [ "$#" -eq 3 ] && [ "$1" = is-active ] && [ "$2" = --quiet ]; then [ -f "$HP_STATE/active.$3" ] && exit 0; exit 3; fi
echo "fake systemctl: unsupported $*" >&2
exit 99
'@
$hpFakes['netfilter-persistent'] = @'
#!/bin/sh
# fake netfilter-persistent (host-prep harness): "reload" replaces the kernel INPUT/FORWARD state with the *filter rules of $HP_RULES
printf 'netfilter-persistent %s\n' "$*" >> "$HP_STATE/calls.log"
[ "$*" = reload ] || { echo "fake netfilter-persistent: unsupported $*" >&2; exit 99; }
for c in INPUT FORWARD; do
  awk -v c="$c" '/^\*/ { f = ($0 == "*filter") } f && index($0, "-A " c " ") == 1' "$HP_RULES" > "$HP_STATE/kernel.$c" || exit 1
done
'@
$hpTrip = @'
#!/bin/sh
# tripwire (host-prep harness): the iptables section must never call this command
printf 'TRIPWIRE %s %s\n' "${0##*/}" "$*" >> "$HP_STATE/calls.log"
echo "tripwire: ${0##*/} must never be called" >&2
exit 99
'@
$hpTripNames = @('iptables-restore', 'iptables-save', 'ip6tables', 'apt-get', 'modprobe', 'ufw')
foreach ($t in $hpTripNames) { $hpFakes[$t] = $hpTrip }

# 픽스처 상수 — 규칙 문자열은 host-prep.sh 기본 상수(VCN · 파드 · 서비스 CIDR)로 만든 iptables-save 정규형이다
$vcn = '10.0.0.0/16'; $podC = '10.42.0.0/16'; $svcC = '10.43.0.0/16'
$r6443 = "-A INPUT -s $vcn -p tcp -m tcp --dport 6443 -j ACCEPT"
$r51820 = "-A INPUT -s $vcn -p udp -m udp --dport 51820 -j ACCEPT"
$r10250 = "-A INPUT -s $vcn -p tcp -m tcp --dport 10250 -j ACCEPT"
$r9100 = "-A INPUT -s $vcn -p tcp -m tcp --dport 9100 -j ACCEPT"
$rPod = "-A INPUT -s $podC -j ACCEPT"
$rSvc = "-A INPUT -s $svcC -j ACCEPT"
$r443 = '-A INPUT -p tcp -m tcp --dport 443 -j ACCEPT'
$fPodS = "-A FORWARD -s $podC -j ACCEPT"
$fPodD = "-A FORWARD -d $podC -j ACCEPT"
$inReject = '-A INPUT -j REJECT --reject-with icmp-host-prohibited'
$fwReject = '-A FORWARD -j REJECT --reject-with icmp-host-prohibited'
[string[]]$img = @(
    '# CLOUD_IMG: This file was created/modified by the Cloud Image build process',
    '# iptables configuration for Oracle Cloud Infrastructure (host-prep harness fixture)',
    '',
    '*filter',
    ':INPUT ACCEPT [0:0]',
    ':FORWARD ACCEPT [0:0]',
    ':OUTPUT ACCEPT [0:0]',
    ':InstanceServices - [0:0]',
    '-A INPUT -m state --state RELATED,ESTABLISHED -j ACCEPT',
    '-A INPUT -p icmp -j ACCEPT',
    '-A INPUT -i lo -j ACCEPT',
    '-A INPUT -p udp --sport 123 -j ACCEPT',
    '-A INPUT -p tcp -m state --state NEW -m tcp --dport 22 -j ACCEPT',
    $inReject,
    $fwReject,
    '-A OUTPUT -d 169.254.0.0/16 -j InstanceServices',
    '-A InstanceServices -d 169.254.0.2/32 -p tcp -m owner --uid-owner 0 -m tcp --dport 3260 -j ACCEPT',
    '-A InstanceServices -d 169.254.0.0/16 -p tcp -m tcp -j REJECT --reject-with tcp-reset',
    'COMMIT'
)
$imgText = Join-Lf $img
[string[]]$k3sIn = @(
    '-A INPUT -m comment --comment "kube-router netpol - HPHARNESSFIXTURE" -j KUBE-ROUTER-INPUT',
    '-A INPUT -m comment --comment "kubernetes health check service ports" -j KUBE-NODEPORTS',
    '-A INPUT -m conntrack --ctstate NEW -m comment --comment "kubernetes externally visible service portals" -j KUBE-EXTERNAL-SERVICES',
    '-A INPUT -j KUBE-FIREWALL'
)
[string[]]$k3sFw = @(
    '-A FORWARD -m comment --comment "kube-router netpol - HPHARNESSFIXTURE" -j KUBE-ROUTER-FORWARD',
    '-A FORWARD -m comment --comment "kubernetes forwarding rules" -j KUBE-FORWARD',
    '-A FORWARD -m comment --comment "flanneld forward" -j FLANNEL-FWD'
)
[string[]]$t014Data = Insert-Before (Insert-Before $img $inReject @($r6443, $r51820, $r10250, $rPod, $rSvc)) $fwReject @($fPodS, $fPodD)
[string[]]$t014Plat = Insert-Before (Insert-Before $img $inReject @($r6443, $r51820, $r10250, $rPod, $rSvc, $r443)) $fwReject @($fPodS, $fPodD)
[string[]]$freshData = Insert-Before (Insert-Before $img $inReject @($r6443, $r51820, $r10250, $r9100, $rPod, $rSvc)) $fwReject @($fPodS, $fPodD)
[string[]]$freshPlat = Insert-Before (Insert-Before $img $inReject @($r6443, $r51820, $r10250, $r9100, $rPod, $rSvc, $r443)) $fwReject @($fPodS, $fPodD)
[string[]]$liveData = Insert-Before $t014Data $inReject @($r9100)
[string[]]$livePlat = Insert-Before $t014Plat $inReject @($r9100)
$logData = "[host-prep] iptables OK (6443/tcp, 51820/udp, 10250/tcp, 9100/tcp, pod $podC, svc $svcC, forward $podC)"
$logPlat = "[host-prep] iptables OK (6443/tcp, 51820/udp, 10250/tcp, 9100/tcp, pod $podC, svc $svcC, forward $podC, 443/tcp)"

function New-HpCase([string]$name, [string[]]$rules, [string]$orig, [string[]]$kIn, [string[]]$kFw, [string]$activeUnit, [switch]$DropWrites) {
    $d = Join-Path $script:hpRoot $name
    $st = Join-Path $d 'state'
    $rp = [IO.Path]::Combine($d, 'etc', 'iptables', 'rules.v4')
    Write-Lf $rp (Join-Lf $rules)
    if ($orig) { Write-Lf "$rp.host-prep.orig" $orig }
    Write-Lf (Join-Path $st 'kernel.INPUT') (Join-Lf $kIn)
    Write-Lf (Join-Path $st 'kernel.FORWARD') (Join-Lf $kFw)
    if ($activeUnit) { Write-Lf (Join-Path $st "active.$activeUnit") '' }
    if ($DropWrites) { Write-Lf (Join-Path $st 'drop-writes') '' }
    return [pscustomobject]@{ Dir = $d; Rules = $rp; Orig = "$rp.host-prep.orig"; State = $st }
}

function Get-HpEnv {
    $h = $script:hpHome; $tmp = $script:hpTmp
    $m = [ordered]@{
        HOME = $h; USERPROFILE = $h
        APPDATA = [IO.Path]::Combine($h, 'AppData', 'Roaming'); LOCALAPPDATA = [IO.Path]::Combine($h, 'AppData', 'Local')
        OneDrive = (Join-Path $h 'OneDrive'); OneDriveConsumer = (Join-Path $h 'OneDrive'); OneDriveCommercial = (Join-Path $h 'OneDrive')
        TMP = $tmp; TEMP = $tmp; TMPDIR = $tmp
        PATH = $script:hpPath
        LC_ALL = 'C'
        HP_EXPECT_HOME = (Bash-Path $h); HP_EXPECT_TMP = (Bash-Path $tmp)
    }
    if ($IsWindows) { $m.SYSTEMROOT = $env:SYSTEMROOT; $m.WINDIR = $env:WINDIR; $m.MSYS_NO_PATHCONV = '1'; $m.MSYS2_ARG_CONV_EXCL = '*' }
    return $m
}

function Start-HpBash([string[]]$argv, [hashtable]$extra, [string]$cwd) {
    $psi = [Diagnostics.ProcessStartInfo]::new($script:runBash)
    foreach ($a in $argv) { $psi.ArgumentList.Add($a) }
    $psi.UseShellExecute = $false
    $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = [Text.UTF8Encoding]::new($false); $psi.StandardErrorEncoding = [Text.UTF8Encoding]::new($false)
    $psi.WorkingDirectory = $cwd
    $psi.Environment.Clear()
    $m = Get-HpEnv
    foreach ($k in @($m.Keys)) { if ($null -ne $m[$k]) { $psi.Environment[$k] = [string]$m[$k] } }
    foreach ($k in @($extra.Keys)) { $psi.Environment[$k] = [string]$extra[$k] }
    $p = [Diagnostics.Process]::Start($psi)
    try {
        $p.StandardInput.Close()
        $ot = $p.StandardOutput.ReadToEndAsync(); $et = $p.StandardError.ReadToEndAsync()
        if ($p.WaitForExit(90000)) { $p.WaitForExit(); $code = $p.ExitCode } else { try { $p.Kill($true) } catch { }; $code = -2 }
        $out = $ot.GetAwaiter().GetResult(); $err = $et.GetAwaiter().GetResult()
    } finally { $p.Dispose() }
    $script:hpOutputs.Add($out + "`n" + $err)
    return [pscustomobject]@{ code = $code; out = $out; err = $err }
}

function Invoke-Hp($case, [string]$role) {
    Write-Lf (Join-Path $case.State 'calls.log') ''
    $x = @{ HP_RULES = (Bash-Path $case.Rules); HP_STATE = (Bash-Path $case.State); HP_ROLE = $role }
    $p = Start-HpBash @('--noprofile', '--norc', (Bash-Path $script:hpDriver)) $x $case.Dir
    $lines = [string[]]@($p.out -split "`n" | Where-Object { $_ -ne '' })
    $errLines = [string[]]@($p.err -split "`n" | Where-Object { $_ -ne '' })
    $calls = Read-NonEmptyLines (Join-Path $case.State 'calls.log')
    return [pscustomobject]@{
        code = $p.code; out = $p.out; err = $p.err; lines = $lines; errLines = $errLines; calls = $calls
        iso = ($lines.Count -gt 0 -and (Same $lines[0] 'isolation: ok'))
        changed = [string[]]@($lines | Where-Object { $_.StartsWith('[host-prep] CHANGED: ', [StringComparison]::Ordinal) })
        mut = [string[]]@($calls | Where-Object { $_.StartsWith('iptables -I ', [StringComparison]::Ordinal) -or $_.StartsWith('iptables -A ', [StringComparison]::Ordinal) })
        nfp = @($calls | Where-Object { $_.StartsWith('netfilter-persistent ', [StringComparison]::Ordinal) }).Count
        trip = @($calls | Where-Object { $_.StartsWith('TRIPWIRE ', [StringComparison]::Ordinal) }).Count
        checks = @($calls | Where-Object { $_.StartsWith('iptables -C ', [StringComparison]::Ordinal) }).Count
    }
}
function Format-Hp($r) {
    return "exit=$($r.code) iso=$($r.iso) out=[$(($r.lines | Select-Object -Last 14) -join ' | ')] err=[$($r.errLines -join ' | ')] calls(mut)=[$($r.mut -join ' ; ')] nfp=$($r.nfp) trip=$($r.trip)"
}
function Has-Line([string[]]$l, [string]$want) { foreach ($x in $l) { if (Same $x $want) { return $true } }; return $false }

# 실제 홈 감시 항목(최상위 이름 + LastWriteTimeUtc — 그 안은 열지 않는다)
$hpWatch = @('.bash_history', '.bash_profile', '.bashrc', '.cache', '.cloudflared', '.config', '.inputrc', '.kube', '.local', '.oci', '.profile', '.ssh')
function Get-HomeWatch {
    $m = @{}
    $rh = [Environment]::GetFolderPath('UserProfile')
    if ($rh -and [IO.Directory]::Exists($rh)) {
        foreach ($i in [IO.DirectoryInfo]::new($rh).EnumerateFileSystemInfos()) { if ($hpWatch -contains $i.Name) { $m[$i.Name] = $i.LastWriteTimeUtc.Ticks } }
    }
    return $m
}

$runNames = @('run-1', 'run-2', 'run-3', 'run-4', 'run-5', 'run-6', 'run-7')
$script:runBash = Find-RunBash
if (-not $script:runBash) {
    Write-Host 'SKIP run -- no POSIX bash found (Windows: Git for Windows usr/bin/bash.exe; Git bin/bash.exe and WSL bash are not used)'
} else {
    $script:hpOutputs = [Collections.Generic.List[string]]::new()
    $script:hpRoot = [IO.Path]::GetFullPath((Join-Path ([IO.Path]::GetTempPath()) ('jt-hp-' + [guid]::NewGuid().ToString('N'))))
    $script:hpHome = Join-Path $script:hpRoot 'home'
    $script:hpTmp = Join-Path $script:hpRoot 'tmp'
    $hpBin = Join-Path $script:hpRoot 'bin'
    $canary = 'jt-hp-canary-' + [guid]::NewGuid().ToString('N')
    $homeBefore = Get-HomeWatch
    [Environment]::SetEnvironmentVariable('JT_HP_CANARY', $canary, 'Process')
    try {
        foreach ($d in @($script:hpHome, [IO.Path]::Combine($script:hpHome, 'AppData', 'Roaming'), [IO.Path]::Combine($script:hpHome, 'AppData', 'Local'), (Join-Path $script:hpHome 'OneDrive'), $script:hpTmp, $hpBin)) { [void][IO.Directory]::CreateDirectory($d) }
        Write-Lf (Join-Path $hpBin '.hp-fake-bin') "host-prep harness fake bin`n"
        foreach ($n in $hpFakes.Keys) {
            $fp = Join-Path $hpBin $n
            Write-Lf $fp ($hpFakes[$n] -replace "`r`n", "`n")
            if (-not $IsWindows) { [IO.File]::SetUnixFileMode($fp, [IO.UnixFileMode]'UserRead, UserWrite, UserExecute') }
        }
        $script:hpPath = if ($IsWindows) { $hpBin + [IO.Path]::PathSeparator + (Split-Path -Parent $script:runBash) } else { $hpBin + ':/usr/bin:/bin' }
        $drv = New-HpDriverText $text
        $script:hpDriver = Join-Path $script:hpRoot 'driver.sh'
        if ($drv.Ok) { Write-Lf $script:hpDriver $drv.Text }

        # run-0: 가짜 · 덫이 자식 PATH 에서 먼저 풀리고, 절이 쓰는 실제 도구는 있다
        $fakeNames = @('iptables', 'systemctl', 'netfilter-persistent') + $hpTripNames
        $realNames = @('grep', 'awk', 'cp', 'mktemp', 'dirname', 'chmod', 'chown', 'mv', 'rm', 'cat')
        $probe = 'for c in "$@"; do p=$(command -v "$c") || { echo "MISSING $c"; continue; }; if [ -f "${p%/*}/.hp-fake-bin" ]; then echo "FAKE $c"; else echo "REAL $c"; fi; done'
        $pr = Start-HpBash (@('--noprofile', '--norc', '-c', $probe, 'probe') + $fakeNames + $realNames) @{} $script:hpRoot
        $pl = [string[]]@($pr.out -split "`n" | Where-Object { $_ -ne '' })
        $wantProbe = [string[]]@(($fakeNames | ForEach-Object { "FAKE $_" }) + ($realNames | ForEach-Object { "REAL $_" }))
        $probeOk = ($pr.code -eq 0 -and (Same-Lines $pl $wantProbe))
        Assert "run-0: on the isolated child PATH the $($fakeNames.Count) fakes/tripwires resolve into the fake bin first and the $($realNames.Count) real tools exist (bash $script:runBash)" $probeOk "exit=$($pr.code) out=[$($pl -join '; ')] err=[$($pr.err.Trim())]"

        if (-not $drv.Ok -or -not $probeOk) {
            $why = if (-not $drv.Ok) { $drv.Why } else { 'PATH precedence probe failed' }
            foreach ($n in $runNames) { Assert $n $false "not run: $why" }
        } else {
            # ---- run-1 · run-2: 새 노드(data — K3s 없음), 같은 노드 재실행 ----
            Test-Group 'run-1' {
                $c = New-HpCase 'r1' $img '' (Get-ChainLines $img 'INPUT') (Get-ChainLines $img 'FORWARD') ''
                $r = Invoke-Hp $c 'data'
                $wantChanged = [string[]]@(@($r6443, $r51820, $r10250, $r9100, $rPod, $rSvc, $fPodS, $fPodD) | ForEach-Object { "[host-prep] CHANGED: rules.v4: inserted  $_" })
                Assert 'run-1a: fresh data node (K3s absent): rules.v4 = image + 6443, 51820, 10250, 9100, pod, svc before the INPUT REJECT and pod -s/-d before the FORWARD REJECT; the original is kept once as rules.v4.host-prep.orig' ($r.code -eq 0 -and $r.iso -and (Same (Read-Lf $c.Rules) (Join-Lf $freshData)) -and (Same (Read-Lf $c.Orig) $imgText)) (Format-Hp $r)
                Assert 'run-1b: changes this run: 8 (the 8 inserted lines, 9100 included), one netfilter-persistent reload, no live insert, the log line lists 9100/tcp, stderr empty' ($r.code -eq 0 -and (Same-Lines $r.changed $wantChanged) -and (Has-Line $r.lines 'changes this run: 8') -and (Has-Line $r.lines $logData) -and $r.nfp -eq 1 -and $r.mut.Count -eq 0 -and $r.trip -eq 0 -and $r.errLines.Count -eq 0) (Format-Hp $r)
                Assert 'run-1c: after the reload the kernel INPUT/FORWARD equal the file, and the post-apply verification ran iptables -C for all 8 rules (9100 included)' ($r.code -eq 0 -and (Same-Lines (Read-NonEmptyLines (Join-Path $c.State 'kernel.INPUT')) (Get-ChainLines $freshData 'INPUT')) -and (Same-Lines (Read-NonEmptyLines (Join-Path $c.State 'kernel.FORWARD')) (Get-ChainLines $freshData 'FORWARD')) -and $r.checks -eq 8 -and (Has-Line $r.calls "iptables -C INPUT -s $vcn -p tcp -m tcp --dport 9100 -j ACCEPT")) (Format-Hp $r)
                $script:r1Case = $c
            }
            Test-Group 'run-2' {
                $c = $script:r1Case
                $before = Read-Lf $c.Rules
                $r = Invoke-Hp $c 'data'
                Assert 'run-2: re-run on the same node is idempotent: rules.v4 and .orig byte-identical, changes this run: 0, "rules.v4: present  <9100 rule>", no live insert' ($r.code -eq 0 -and $r.iso -and (Same (Read-Lf $c.Rules) $before) -and (Same (Read-Lf $c.Orig) $imgText) -and $r.changed.Count -eq 0 -and (Has-Line $r.lines 'changes this run: 0') -and (Has-Line $r.lines "[host-prep] rules.v4: present  $r9100") -and $r.mut.Count -eq 0 -and $r.trip -eq 0) (Format-Hp $r)
            }
            # ---- run-3: 새 노드(platform) ----
            Test-Group 'run-3' {
                $c = New-HpCase 'r3' $img '' (Get-ChainLines $img 'INPUT') (Get-ChainLines $img 'FORWARD') ''
                $r = Invoke-Hp $c 'platform'
                Assert 'run-3: fresh platform node: rules.v4 carries 9100 and 443 before the INPUT REJECT, changes this run: 9, the log line ends with ", 443/tcp)"' ($r.code -eq 0 -and $r.iso -and (Same (Read-Lf $c.Rules) (Join-Lf $freshPlat)) -and (Has-Line $r.lines 'changes this run: 9') -and (Has-Line $r.lines $logPlat) -and $r.nfp -eq 1 -and $r.mut.Count -eq 0 -and $r.trip -eq 0) (Format-Hp $r)
            }
            # ---- run-4 · run-5: 실행 중 노드 B(data — k3s-agent 활성, T014 상태) ----
            Test-Group 'run-4' {
                [string[]]$kIn = $k3sIn + (Get-ChainLines $t014Data 'INPUT')
                [string[]]$kFw = $k3sFw + (Get-ChainLines $t014Data 'FORWARD')
                $c = New-HpCase 'r4' $t014Data $imgText $kIn $kFw 'k3s-agent'
                $r = Invoke-Hp $c 'data'
                $pos = [Array]::IndexOf($kIn, $inReject) + 1
                $wantMut = [string[]]@("iptables -I INPUT $pos -s $vcn -p tcp -m tcp --dport 9100 -j ACCEPT")
                $wantChanged = [string[]]@("[host-prep] CHANGED: rules.v4: inserted  $r9100", "[host-prep] CHANGED: iptables(live): $r9100")
                Assert 'run-4a: running data node (k3s-agent active, T014 state): rules.v4 gains exactly the 9100 line, directly before the INPUT REJECT; .orig untouched' ($r.code -eq 0 -and $r.iso -and (Same (Read-Lf $c.Rules) (Join-Lf $liveData)) -and (Same (Read-Lf $c.Orig) $imgText)) (Format-Hp $r)
                Assert "run-4b: live path: no reload, exactly one mutating call 'iptables -I INPUT $pos <9100 rule>' (the REJECT position from iptables -S); kernel INPUT = before + 9100 directly before REJECT with the K3s runtime jumps still first; FORWARD unchanged" ($r.code -eq 0 -and $r.nfp -eq 0 -and (Same-Lines $r.mut $wantMut) -and (Same-Lines (Read-NonEmptyLines (Join-Path $c.State 'kernel.INPUT')) (Insert-Before $kIn $inReject @($r9100))) -and (Same-Lines (Read-NonEmptyLines (Join-Path $c.State 'kernel.FORWARD')) $kFw) -and $r.trip -eq 0) (Format-Hp $r)
                Assert 'run-4c: changes this run: 2 (rules.v4 inserted + iptables(live) for 9100 only), exactly one stderr line = the K3s-active WARN (reload skipped), the log line lists 9100/tcp' ($r.code -eq 0 -and (Same-Lines $r.changed $wantChanged) -and (Has-Line $r.lines 'changes this run: 2') -and (Has-Line $r.lines $logData) -and $r.errLines.Count -eq 1 -and $r.errLines[0].StartsWith('[host-prep] WARN: K3s ', [StringComparison]::Ordinal) -and (Has $r.errLines[0] 'netfilter-persistent reload')) (Format-Hp $r)
                $script:r4Case = $c
            }
            Test-Group 'run-5' {
                $c = $script:r4Case
                $beforeRules = Read-Lf $c.Rules
                [string[]]$beforeIn = Read-NonEmptyLines (Join-Path $c.State 'kernel.INPUT')
                [string[]]$beforeFw = Read-NonEmptyLines (Join-Path $c.State 'kernel.FORWARD')
                $r = Invoke-Hp $c 'data'
                Assert 'run-5: re-run on the running data node is idempotent: changes this run: 0, no mutating iptables call, no reload, rules.v4 and kernel unchanged' ($r.code -eq 0 -and $r.iso -and $r.changed.Count -eq 0 -and (Has-Line $r.lines 'changes this run: 0') -and $r.mut.Count -eq 0 -and $r.nfp -eq 0 -and (Same (Read-Lf $c.Rules) $beforeRules) -and (Same-Lines (Read-NonEmptyLines (Join-Path $c.State 'kernel.INPUT')) $beforeIn) -and (Same-Lines (Read-NonEmptyLines (Join-Path $c.State 'kernel.FORWARD')) $beforeFw) -and $r.trip -eq 0) (Format-Hp $r)
            }
            # ---- run-6: 실행 중 노드 A(platform — k3s 활성, T014 상태) ----
            Test-Group 'run-6' {
                [string[]]$kIn = $k3sIn + (Get-ChainLines $t014Plat 'INPUT')
                [string[]]$kFw = $k3sFw + (Get-ChainLines $t014Plat 'FORWARD')
                $c = New-HpCase 'r6' $t014Plat $imgText $kIn $kFw 'k3s'
                $r = Invoke-Hp $c 'platform'
                $pos = [Array]::IndexOf($kIn, $inReject) + 1
                Assert 'run-6: running platform node (k3s active, T014 state): rules.v4 and kernel gain only 9100 directly before the INPUT REJECT (after 443), one live insert, no reload, changes this run: 2, log line with 9100/tcp and 443/tcp' ($r.code -eq 0 -and $r.iso -and (Same (Read-Lf $c.Rules) (Join-Lf $livePlat)) -and (Same (Read-Lf $c.Orig) $imgText) -and $r.nfp -eq 0 -and (Same-Lines $r.mut ([string[]]@("iptables -I INPUT $pos -s $vcn -p tcp -m tcp --dport 9100 -j ACCEPT"))) -and (Same-Lines (Read-NonEmptyLines (Join-Path $c.State 'kernel.INPUT')) (Insert-Before $kIn $inReject @($r9100))) -and (Same-Lines (Read-NonEmptyLines (Join-Path $c.State 'kernel.FORWARD')) $kFw) -and (Has-Line $r.lines 'changes this run: 2') -and (Has-Line $r.lines $logPlat) -and $r.trip -eq 0) (Format-Hp $r)
            }
            # ---- run-7: 라이브 삽입이 커널에 닿지 않으면 적용 뒤 검증이 9100 에서 멈춘다 ----
            Test-Group 'run-7' {
                [string[]]$kIn = $k3sIn + (Get-ChainLines $t014Data 'INPUT')
                [string[]]$kFw = $k3sFw + (Get-ChainLines $t014Data 'FORWARD')
                $c = New-HpCase 'r7' $t014Data $imgText $kIn $kFw 'k3s-agent' -DropWrites
                $r = Invoke-Hp $c 'data'
                Assert 'run-7: post-apply verification covers 9100: when the live insert does not land, the run dies on the 9100 rule (exit 1, ERROR line names the rule, no "iptables OK" line)' ($r.code -eq 1 -and $r.iso -and (Has-Line $r.errLines "[host-prep] ERROR: 적용 뒤에도 커널에 없다: $r9100") -and -not (Has-Line $r.lines $logData)) (Format-Hp $r)
            }
        }

        # ---- 자기검사: 카나리 · 실제 홈 ----
        $leaks = [Collections.Generic.List[string]]::new()
        foreach ($f in [IO.Directory]::EnumerateFiles($script:hpRoot, '*', [IO.SearchOption]::AllDirectories)) {
            if ([IO.File]::ReadAllText($f).IndexOf($canary, [StringComparison]::Ordinal) -ge 0) { $leaks.Add([IO.Path]::GetRelativePath($script:hpRoot, $f)) }
        }
        foreach ($o in $script:hpOutputs) { if ($o.IndexOf($canary, [StringComparison]::Ordinal) -ge 0) { $leaks.Add('<child output>'); break } }
        Assert 'SELF-canary: the parent-only canary appears in no child output and nowhere in the fixture work folder' ($leaks.Count -eq 0) "found in: $($leaks -join ', ')"
    } finally {
        [Environment]::SetEnvironmentVariable('JT_HP_CANARY', $null, 'Process')
        if ($script:hpRoot -and [IO.Directory]::Exists($script:hpRoot)) { Remove-Item -LiteralPath $script:hpRoot -Recurse -Force -ErrorAction SilentlyContinue }
    }
    $homeAfter = Get-HomeWatch
    $hd = [Collections.Generic.List[string]]::new()
    foreach ($k in $homeBefore.Keys) { if (-not $homeAfter.ContainsKey($k)) { $hd.Add("$k removed") } elseif ($homeAfter[$k] -ne $homeBefore[$k]) { $hd.Add("$k time changed") } }
    foreach ($k in $homeAfter.Keys) { if (-not $homeBefore.ContainsKey($k)) { $hd.Add("$k added") } }
    Assert "SELF-home: the real home watch list ($($hpWatch.Count) top-level names; names + LastWriteTimeUtc only, contents not read) is unchanged by the runs" ($hd.Count -eq 0) "CHANGED -- $($hd -join '; ') (if another program touched it during the run, judge by the names; otherwise treat it as an isolation breach)"
}

Write-Host "`n$($script:pass) passed, $($script:fail) failed"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }
