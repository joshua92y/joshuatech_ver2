# Runbook: break-glass

> 평소의 관리 경로(cloudflared 터널 + Access · Argo CD SSO · Vault OIDC/root)가 막혔을 때 쓰는 **비상 경로 세 가지**의 런북이다 — ① 노드 22 임시 개방 ② Argo CD `admin` 재활성 ③ Vault `generate-root`(FR-015 · FR-041). 전부 **운영자 전용**이고, 연 것은 같은 세션 안에서 닫고 기록한다. 에이전트는 이 문서의 어떤 명령도 실행하지 않는다(`.claude/rules/infra.md`).

## 목적

- 터널 · SSO · 토큰이 모두 막힌 사고에서도 운영자가 클러스터와 Vault에 다시 닿을 수 있는 경로를, **열린 채로 남지 않는 모양**으로 고정한다.
- 각 경로의 전제(무엇이 살아 있어야 하나)와 닫는 증거를 미리 적어, 사고 때 판단을 줄인다.

## 전제

- **언제 break-glass인가**(하나라도 아니면 평소 경로로 돌아간다):
  - 22: `ssh-a` · `ssh-b` 터널 호스트와 `k8s` 터널이 **모두** 안 되고(Cloudflare 상태 페이지 · `cloudflared access tcp` 오류), 노드 안에서만 고칠 수 있다(cloudflared 파드 · k3s 서비스 · 디스크). [incident-response.md](incident-response.md#노드-a-장애) 「노드 A 장애」 순서를 먼저 거쳤다.
  - Argo admin: T084 뒤(`admin.enabled: "false"`) Authentik SSO가 죽어 Argo UI · CLI 로그인이 안 되고, git → Argo 반영으로는 고칠 수 없다. T084 전에는 admin이 아직 켜져 있으므로 이 절이 필요 없다.
  - Vault generate-root: 관리 토큰(root · T084 뒤 OIDC admin)을 전부 잃었다. Vault 자체가 sealed면 먼저 [vault-unseal.md](vault-unseal.md) §1–§3이다(recovery key는 unseal 수단이 아니다).
- **자격**(운영자 워크스테이션 · PowerShell 7): 운영자 OCI 프로파일 + OpenTofu 상태 프로파일 `joshuatech-tfstate`(22: `infra/oci` plan · apply — 읽기 전용 `svc-verify`로는 안 된다) · SSH 키 `joshuatech-ops`(`ssh-add -c` — 사용마다 확인) · admin kubeconfig · 비밀번호 관리자의 recovery key 조각 · root 토큰(revoke 전).
- **창 · 비밀 위생**: [vault-unseal.md](vault-unseal.md) §0의 창 시작 체크리스트(PSReadLine 히스토리 끄기 · 전사 · 모듈 로깅 · 클립보드 기록 0)를 비밀을 다루는 창마다 먼저 돈다. 값(IP · 토큰 · 비밀번호 · 조각)은 저장소 · 채팅 · 파일에 적지 않는다.
- **기록**: 경로를 연 시각 · 닫은 시각 · 닫은 증거를 「검증」 기록 표에 남긴다.

## 절차

### 22 임시 개방 — OpenTofu 변수 · nsg-cluster · 운영자 /32 · 자동 제거

- **계약**: [contracts/hostnames-and-access.md](../../specs/003-platform-foundation/contracts/hostnames-and-access.md) §오리진 보호 3중 1항이 정본이다 — 22는 평시 닫힘, break-glass는 **OpenTofu 변수 `break_glass_ssh_cidr`**(기본 `null` = 규칙 0 · IPv4 `/32` 하나만 받는 validation)로 `nsg-cluster`에 운영자 `<ip>/32` 22/tcp 규칙 **하나**(`oci_core_network_security_group_security_rule.break_glass_ssh` · `infra/oci/network.tf` — count 0/1 · description `break-glass temp ssh (remove me)`)를 열고 닫는 절차다(T114 보정 2026-12-14 — FR-015 · T114 문면 「OpenTofu 변수로 운영자 IP 22 규칙 임시 개방 + 자동 제거」 그대로). 예전처럼 OCI CLI · 콘솔로 규칙을 손으로 넣고 빼는 방식은 **더 이상 쓰지 않는다** — OpenTofu가 추적하지 못하는 규칙은 닫힘을 plan으로 증명할 수 없다.
- `nsg-cluster`는 두 노드가 함께 쓰므로 창 동안 노드 B의 22도 열린다 — 창은 짧게.
- **블록 규율**: 판정(읽기 전용)과 변경은 다른 블록이다 — J(판정 함수 정의) → O1(열기 plan · 판정 — 읽기 전용) → O2(열기 apply · 작업 대기 · `finally` 자동 닫기 — 변경) / 수동 닫기 C1 또는 C1t(판정 — 읽기 전용) → C2(apply — 변경) / V(검증 — 읽기 전용) / 복구 E1(`errored.tfstate` 판정 — 읽기 전용) → E2(push 또는 저장소 밖으로 옮김 — 상태 쓰기) · R1(상태 밖 규칙 읽기 — 읽기 전용) → R2(import — 상태 쓰기) / 평시 사전 확인 P(VD-BG-1 — 운영자 · 한 번 · 읽기 전용). STOP · 거부로 끝나는 경로는 그 블록이 만든 plan 디렉터리(운영자 IP · 상태 사본)를 지우고 끝난다. apply는 저장한 plan 파일(`-out=`)만, 그것도 판정 블록이 통과시킨 그 파일만 한다: 판정이 plan 파일의 sha256을 기록하고, 변경 블록은 apply 직전에 **해시 재대조**(지금 파일의 sha256 = 기록값)와 `Read-Host` `yes`를 거친다. 판정하지 않은 plan, 저장한 plan 없이 변수만 준 apply는 쓰지 않는다.
- **O2 `finally`의 예외**: 닫기만은 사람 확인 없이 한 블록에서 plan → 판정 → apply한다 — 닫기는 안전한 방향이고 기계 판정(그 규칙 delete 1 · 그 밖 변경 0)이 관문이다(`.claude/rules/infra.md` OpenTofu 첫 항목: 「break-glass 창 닫기」 plan은 별도 승인 없이 apply하는 단일 예외). 판정이 하나라도 어긋나면 apply하지 않고 C1(다른 변경이 막았으면 C1t) → C2로 넘긴다.
- **자동 제거 · 안전망**: O2는 규칙을 연 직후부터 `try { … } finally { … }`로 감싼다 — 블록이 어떻게 끝나든(Enter · 오류 · Ctrl+C) `finally`가 변수 없이 닫기 plan을 저장하고 J로 판정한 뒤 통과할 때만 apply한다. plan이 「닫을 것 없음(변경 0)」이어도 OCI의 description 규칙 수가 0인 것까지 확인해야 닫힘으로 친다 — 열기 apply가 규칙을 만들고 상태 업로드에 실패했거나(`errored.tfstate`) tofu가 강제로 끊겼으면 규칙은 상태 밖에 있고 plan은 그것을 보지 못한다(「실패 시」 「상태 밖 규칙」). `finally`가 도는 동안에는 Ctrl+C를 누르지 않는다(끊기면 C1 → C2). 창을 강제로 닫아 `finally`가 못 돌았으면 곧바로 C1 → C2. 그것까지 잊혔을 때(워크스테이션이 꺼짐 등)의 정기 안전망은 [incident-response.md 「월간 점검」](incident-response.md#월간-점검) M6이다 — 다음 정기 `tofu -chdir=infra/oci plan`이 이 규칙의 delete 1로 드러낸다.
- **창 준비**(창 B · 저장소 루트 · PowerShell 7): 평소 `infra/oci` plan과 같은 셸이다 — 운영자 OCI 프로파일(기본 프로파일 · `svc-verify` 아님) + 상태 프로파일 `joshuatech-tfstate`(`~/.aws/credentials`) + `TF_VAR_budget_alert_email` · `CLOUDFLARE_API_TOKEN` · `AWS_REQUEST_CHECKSUM_CALCULATION=when_required`(`infra/oci/instances.tf` 머리 주석 0단계). `break_glass_ssh_cidr`만은 셸 변수(`TF_VAR_break_glass_ssh_cidr`) · tfvars에 두지 않고 O1의 `-var`로만 준다 — 남아 있으면 닫기 plan이 규칙을 지우지 못한다(O1 · C1이 거부한다).
- **잠금 · 동시 실행**: 이 상태 백엔드에는 잠금이 없다(`infra/oci/backend.tf` `use_lockfile = false` — OCI S3 호환 API가 조건부 쓰기를 지원하지 않는다). 창 동안 다른 창 · 다른 사람 · CI가 `infra/oci`의 plan · apply를 돌리지 않는다. 판정 뒤 상태가 바뀌었으면 저장한 plan의 apply가 「Saved plan is stale」로 거부된다 — 그때는 판정부터 다시 한다.

**J — 판정 함수**(창마다 한 번 붙여 넣는다 — 함수 정의뿐이고 실행 시에도 `tofu show -json`만 부른다):

```powershell
# J — break-glass 판정 함수(읽기 전용). Test-BgCidr = 입력 /32 검사(infra/oci 변수 validation 두 개와 같은 규칙 — 꼴 + 비공인 대역 거부)
#     Test-BgPlan = plan 판정(Mode open = break_glass_ssh[0] create 1 · close = 그 규칙 delete 1 — 둘 다 그 밖의 변경 0) · Get-BgErroredState = errored.tfstate 찾기
function Test-BgCidr([string]$Cidr) {
  $o = '(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])'
  if ($Cidr -notmatch "^($o\.){3}$o/32\z") { return 'IPv4 주소 하나 + /32 만 받는다(0.0.0.0/0 · 대역 · IPv6 · 앞자리 0 · 끝 줄바꿈 금지)' }
  $a, $b = @($Cidr.Split('/')[0].Split('.') | ForEach-Object { [int]$_ })[0, 1]
  if ($a -eq 0 -or $a -eq 10 -or $a -eq 127 -or $a -ge 224 -or ($a -eq 100 -and $b -ge 64 -and $b -le 127) -or ($a -eq 169 -and $b -eq 254) -or
      ($a -eq 172 -and $b -ge 16 -and $b -le 31) -or ($a -eq 192 -and $b -eq 168)) {
    return '공인 IPv4 만 받는다 — 0/8 · 10/8 · 100.64/10 · 127/8 · 169.254/16 · 172.16/12 · 192.168/16 · 224/4 · 240/4 안의 주소 거부'
  }
  return $null
}
function Get-BgErroredState { @('infra/oci/errored.tfstate', 'errored.tfstate') | Where-Object { Test-Path -LiteralPath $_ } }
function Test-BgPlan {
  param([Parameter(Mandatory)][string]$PlanFile, [Parameter(Mandatory)][ValidateSet('open', 'close')][string]$Mode,
        [Parameter(Mandatory)][string]$NsgId, [string]$Cidr)
  $addr = 'oci_core_network_security_group_security_rule.break_glass_ssh[0]'
  $desc = 'break-glass temp ssh (remove me)'
  $why = [System.Collections.Generic.List[string]]::new()
  $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $PlanFile).Hash
  # show -json 은 UTF-8 이다 — CP949 콘솔에서 비ASCII(인스턴스 shape 설명)가 깨져 JSON 파싱이 실패하지 않게 호출 동안만 UTF-8 로 읽는다
  $prev = [Console]::OutputEncoding
  try { [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false); $json = tofu -chdir=infra/oci show -json $PlanFile; $code = $LASTEXITCODE }
  finally { [Console]::OutputEncoding = $prev }
  if ($code -ne 0) { return [pscustomobject]@{ Ok = $false; Nothing = $false; Sha256 = $hash; Why = @("tofu show -json exit $code") } }
  if ((Get-FileHash -Algorithm SHA256 -LiteralPath $PlanFile).Hash -ne $hash) { $why.Add('판정 중에 plan 파일이 바뀌었다') }
  $p = ($json -join "`n") | ConvertFrom-Json -Depth 100
  if ($p.errored) { $why.Add('plan errored = true') }
  $changed = @(@($p.resource_changes) | Where-Object { $null -ne $_ -and (@($_.change.actions) -join ',') -ne 'no-op' })
  foreach ($rd in @($changed | Where-Object { (@($_.change.actions) -join ',') -eq 'read' })) {
    $why.Add("deferred data read: $($rd.address) — 예상 밖이다(infra/oci 의 data 4개는 plan 시점에 읽혀 resource_changes 에 나오지 않는다). 멈추고 보고한다")
  }
  $nothing = ($Mode -eq 'close' -and $changed.Count -eq 0 -and $why.Count -eq 0)
  if (-not $nothing) {
    if ($changed.Count -ne 1) { $why.Add("변경 $($changed.Count)건(기대 1): " + (($changed | ForEach-Object { "$($_.address)[$(@($_.change.actions) -join ',')]" }) -join ', ')) }
    else {
      $c = $changed[0]; $act = @($c.change.actions) -join ','
      $want = if ($Mode -eq 'open') { 'create' } else { 'delete' }
      $v = if ($Mode -eq 'open') { $c.change.after } else { $c.change.before }
      if ($c.address -cne $addr) { $why.Add("주소 $($c.address) (기대 $addr)") }
      if ($act -cne $want) { $why.Add("동작 $act (기대 $want)") }
      if ($v.network_security_group_id -cne $NsgId) { $why.Add('NSG 가 nsg-cluster(tofu output nsg_cluster_id)가 아니다') }
      if ($v.direction -cne 'INGRESS' -or $v.protocol -cne '6' -or $v.source_type -cne 'CIDR_BLOCK') { $why.Add("direction/protocol/source_type = $($v.direction)/$($v.protocol)/$($v.source_type)") }
      if ($v.description -cne $desc) { $why.Add("description '$($v.description)'") }
      $pr = @(@(@($v.tcp_options)[0]).destination_port_range)[0]
      if ("$($pr.min)" -ne '22' -or "$($pr.max)" -ne '22') { $why.Add("포트 $($pr.min)..$($pr.max) (기대 22..22)") }
      if ($Mode -eq 'open' -and $v.source -cne $Cidr) { $why.Add('source 가 입력한 /32 와 다르다') }
    }
  }
  [pscustomobject]@{ Ok = ($why.Count -eq 0); Nothing = $nothing; Sha256 = $hash; Why = $why.ToArray() }
}
```

**O1 — 열기 plan · 판정**(읽기 전용 — 원격 · 상태 변경 0. J 뒤, 같은 창):

```powershell
# O1 — 입력 검사(Test-BgCidr) → plan -var … -out → J 판정 → sha256 기록. 하나라도 어긋나면 STOP(apply 없음 · plan 디렉터리 삭제)
$openHash = $null
if (Test-Path Env:TF_VAR_break_glass_ssh_cidr) { throw 'TF_VAR_break_glass_ssh_cidr 가 셸에 있다 — Remove-Item Env:TF_VAR_break_glass_ssh_cidr 뒤 다시(값은 -var 로만)' }
$tfv = @(Get-ChildItem -LiteralPath infra/oci -File | Where-Object { $_.Name -match '\.tfvars(\.json)?$' } | Select-String -SimpleMatch 'break_glass_ssh_cidr')
if ($tfv.Count -gt 0) { throw "tfvars 에 break_glass_ssh_cidr 가 있다($(@($tfv.Path | Select-Object -Unique) -join ', ')) — 지우고 다시" }
if (Get-BgErroredState) { throw 'errored.tfstate 가 저장소에 있다 — 「실패 시」 E1 → E2 부터(상태가 OCI 와 어긋나 있다 · push 가 거부되면 E2 가 파일을 저장소 밖으로 옮긴다)' }
$cidr = Read-Host '운영자 공인 IPv4/32 (예: 203.0.113.7/32)'
$badCidr = Test-BgCidr $cidr
if ($badCidr) { throw "$badCidr — 아무것도 하지 않았다" }
$NSG = tofu -chdir=infra/oci output -raw nsg_cluster_id
if ($LASTEXITCODE -ne 0 -or -not $NSG) { throw 'nsg_cluster_id 를 읽지 못했다(상태 백엔드 · 자격) — 「실패 시」' }
# 사전 확인(읽기 전용): OCI 에 break-glass description 규칙이 이미 있으면 새로 열지 않는다
$live = oci network nsg rules list --nsg-id $NSG --query 'length(data[?description==`break-glass temp ssh (remove me)`])'
if ($LASTEXITCODE -ne 0 -or "$live".Trim() -ne '0') { throw "description 규칙이 이미 있다(또는 조회 실패: '$live') — 새로 열지 않는다. 같은 /32 로 열린 창이면 그대로 쓰고 작업 뒤 C1 → C2, 다른 주소면 C1 → C2 로 닫고 O1 부터, 변수 없는 plan(C1)이 깨끗하면 상태 밖 규칙(R1) — 「실패 시」" }
$bg = Join-Path $env:TEMP ('bg-' + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $bg | Out-Null
$openPlan = Join-Path $bg 'bg-open.tfplan'
try {
  tofu -chdir=infra/oci plan -input=false -var "break_glass_ssh_cidr=$cidr" "-out=$openPlan"
  if ($LASTEXITCODE -ne 0) { throw "열기 plan 실패(exit $LASTEXITCODE) — 아무것도 바뀌지 않았다 · 「실패 시」" }
  $j = Test-BgPlan -PlanFile $openPlan -Mode open -NsgId $NSG -Cidr $cidr
  $j.Why
  if (-not $j.Ok) { throw 'STOP — 열기 plan 이 기대(break_glass_ssh[0] create 1 · 그 밖 변경 0)와 다르다. apply 하지 않는다 → 「실패 시」' }
  $openHash = $j.Sha256
  "판정 OK · plan sha256 $openHash — O2 로"
} finally {
  if (-not $openHash) { Remove-Item -LiteralPath $bg -Recurse -Force -ErrorAction SilentlyContinue }   # STOP 경로: plan(운영자 IP · 상태 사본)을 남기지 않는다
}
```

**O2 — 열기 apply · 작업 대기 · `finally` 자동 닫기**(변경 — O1과 같은 창. J · `$cidr` · `$NSG` · `$bg` · `$openPlan` · `$openHash`가 살아 있어야 한다):

```powershell
# O2 — 해시 재대조 → yes → apply(판정한 그 파일) → 노드 작업 → finally: 변수 없이 plan -out → J 판정(delete 1 · 그 밖 0) → 해시 재대조 → apply
if (-not $openHash -or -not (Test-Path -LiteralPath $openPlan)) { throw 'O1 판정 OK 가 이 창에 없다 — O1 부터' }
if ((Get-FileHash -Algorithm SHA256 -LiteralPath $openPlan).Hash -ne $openHash) { Remove-Item -LiteralPath $bg -Recurse -Force; $openHash = $null; throw '해시 재대조 실패 — plan 파일이 판정 뒤 바뀌었다(plan 디렉터리를 지웠다). O1 부터' }
if ((Read-Host "nsg-cluster 에 $cidr → 22/tcp 를 연다(두 노드 모두) — 판정한 plan 그대로 apply yes") -ne 'yes') { Remove-Item -LiteralPath $bg -Recurse -Force; $openHash = $null; throw '중단 — 아무것도 바꾸지 않았다(plan 디렉터리를 지웠다)' }
$closed = $false
try {
  tofu -chdir=infra/oci apply -input=false $openPlan
  if ($LASTEXITCODE -ne 0) { throw "열기 apply 실패(exit $LASTEXITCODE) — finally 가 닫기 판정을 돈다" }
  "열림 $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss zzz')) — 기록 표에 옮긴다"
  Read-Host '22 가 열렸다. 다른 창에서 노드 작업을 마친 뒤 이 창에서 Enter — 이 창을 닫지 않는다'
} finally {
  # 닫기 — 사람 확인 없이 기계 판정이 관문(위 「O2 finally의 예외」). 판정 불일치 · 실패 · 상태 밖 규칙이면 apply 하지 않는다
  Remove-Item -LiteralPath Env:TF_VAR_break_glass_ssh_cidr -ErrorAction SilentlyContinue
  if (Get-BgErroredState) { Write-Warning '!!! errored.tfstate 가 있다 — apply 결과가 원격 상태에 올라가지 않았다. 아래 「닫을 것 없음」은 믿지 않는다: 「실패 시」 E1 → E2 → C1 → C2' }
  $closePlan = Join-Path $bg 'bg-close.tfplan'
  tofu -chdir=infra/oci plan -input=false "-out=$closePlan"
  if ($LASTEXITCODE -eq 0) {
    $cj = Test-BgPlan -PlanFile $closePlan -Mode close -NsgId $NSG
    $cj.Why
    if ($cj.Ok -and $cj.Nothing) {
      # plan 이 깨끗해도 상태 밖 규칙일 수 있다 — OCI 에서 description 규칙 0 을 확인해야 닫힘이다(읽기 전용)
      $live = oci network nsg rules list --nsg-id $NSG --query 'length(data[?description==`break-glass temp ssh (remove me)`])'
      if ($LASTEXITCODE -eq 0 -and "$live".Trim() -eq '0' -and -not (Get-BgErroredState)) { $closed = $true; '닫을 규칙이 없다(열리지 않았다 · OCI description 규칙 0) — V 로' }
      else { Write-Warning "!!! plan 은 깨끗한데 OCI 의 break-glass 규칙 수 = '$live'(또는 조회 실패 · errored.tfstate) — 상태 밖 규칙이다. 22 가 열려 있다: 「실패 시」 「상태 밖 규칙」" }
    }
    elseif ($cj.Ok -and (Get-FileHash -Algorithm SHA256 -LiteralPath $closePlan).Hash -eq $cj.Sha256) {
      tofu -chdir=infra/oci apply -input=false $closePlan
      if ($LASTEXITCODE -eq 0) {
        # 추적된 delete 뒤에도 OCI 에서 description 규칙 0 을 확인해야 닫힘이다(같은 description 의 상태 밖 규칙이 하나 더 있을 수 있다)
        $live = oci network nsg rules list --nsg-id $NSG --query 'length(data[?description==`break-glass temp ssh (remove me)`])'
        if ($LASTEXITCODE -eq 0 -and "$live".Trim() -eq '0') { $closed = $true; "닫힘 $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss zzz')) — 기록 표에 옮기고 V 로" }
        else { Write-Warning "!!! 닫기 apply 는 끝났는데 OCI 의 break-glass 규칙 수 = '$live'(또는 조회 실패) — 상태 밖 규칙이 남았다: 「실패 시」 「상태 밖 규칙」" }
      }
    }
  }
  Remove-Item -LiteralPath $bg -Recurse -Force -ErrorAction SilentlyContinue   # plan 파일(운영자 IP · 상태 사본)
  $openHash = $null
  if (-not $closed) { Write-Warning '자동 닫기를 하지 않았다(판정 불일치 · plan/apply 실패 · 상태 밖 규칙) — 22 가 열려 있을 수 있다. 다른 변경이 판정을 막았으면 C1t → C2, 그 밖이면 C1 → C2(상태 밖 규칙이면 「실패 시」가 먼저). 이 창을 닫지 않는다' }
}
```

**C1 — 수동 닫기 판정**(읽기 전용 — O2 `finally`가 못 돌았거나 자동 닫기를 하지 않았을 때 · 월간 점검 M6에서 delete가 보였을 때. 새 창이면 J부터):

```powershell
# C1 — 변수 없이 plan -out → J 판정(break_glass_ssh[0] delete 1 · 그 밖 0) → sha256 기록. 어긋나면 STOP(apply 없음 · plan 디렉터리 삭제)
$closeHash = $null
Remove-Item -LiteralPath Env:TF_VAR_break_glass_ssh_cidr -ErrorAction SilentlyContinue
$tfv = @(Get-ChildItem -LiteralPath infra/oci -File | Where-Object { $_.Name -match '\.tfvars(\.json)?$' } | Select-String -SimpleMatch 'break_glass_ssh_cidr')
if ($tfv.Count -gt 0) { throw "tfvars 에 break_glass_ssh_cidr 가 있다($(@($tfv.Path | Select-Object -Unique) -join ', ')) — 지우고 다시" }
if (Get-BgErroredState) { throw 'errored.tfstate 가 저장소에 있다 — 「실패 시」 E1 → E2 부터(상태에 없는 규칙은 plan 이 보지 못한다 · push 가 거부되면 E2 가 파일을 저장소 밖으로 옮긴다)' }
$NSG = tofu -chdir=infra/oci output -raw nsg_cluster_id
if ($LASTEXITCODE -ne 0 -or -not $NSG) { throw 'nsg_cluster_id 를 읽지 못했다(상태 백엔드 · 자격) — 「실패 시」' }
$bgc = Join-Path $env:TEMP ('bg-' + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $bgc | Out-Null
$closePlan = Join-Path $bgc 'bg-close.tfplan'
try {
  tofu -chdir=infra/oci plan -input=false "-out=$closePlan"
  if ($LASTEXITCODE -ne 0) { throw "닫기 plan 실패(exit $LASTEXITCODE) — 22 가 열려 있을 수 있다 · 「실패 시」" }
  $cj = Test-BgPlan -PlanFile $closePlan -Mode close -NsgId $NSG
  $cj.Why
  if (-not $cj.Ok) { throw 'STOP — 닫기 plan 이 기대(break_glass_ssh[0] delete 1 · 그 밖 변경 0)와 다르다. apply 하지 않는다 — 다른 변경이 막았으면 C1t, 그 밖은 「실패 시」' }
  if ($cj.Nothing) {
    $live = oci network nsg rules list --nsg-id $NSG --query 'length(data[?description==`break-glass temp ssh (remove me)`])'
    if ($LASTEXITCODE -eq 0 -and "$live".Trim() -eq '0') { '이미 닫혀 있다(변경 0 · OCI description 규칙 0) — C2 없이 V 로' }
    else { Write-Warning "!!! plan 은 깨끗한데 OCI 의 break-glass 규칙 수 = '$live'(또는 조회 실패) — 상태 밖 규칙이다. 22 가 열려 있다: 「실패 시」 「상태 밖 규칙」(R1 → R2 → C1 → C2)" }
  }
  else { $closeHash = $cj.Sha256; "판정 OK · plan sha256 $closeHash — C2 로" }
} finally {
  if (-not $closeHash) { Remove-Item -LiteralPath $bgc -Recurse -Force -ErrorAction SilentlyContinue }   # STOP · 닫힘 경로: plan 을 남기지 않는다
}
```

**C1t — 대상을 좁힌 닫기 판정**(읽기 전용 — C1이 「다른 변경」 때문에 STOP했을 때만. 닫기 전용이고 열기에는 쓰지 않는다. 새 창이면 J부터):

```powershell
# C1t — C1 과 같되 plan 을 break_glass_ssh[0] 한 주소로 좁힌다 → 같은 J 판정(그 delete 1 · 그 밖 0). 어긋나면 STOP(apply 없음 · plan 디렉터리 삭제)
$closeHash = $null
Remove-Item -LiteralPath Env:TF_VAR_break_glass_ssh_cidr -ErrorAction SilentlyContinue
$tfv = @(Get-ChildItem -LiteralPath infra/oci -File | Where-Object { $_.Name -match '\.tfvars(\.json)?$' } | Select-String -SimpleMatch 'break_glass_ssh_cidr')
if ($tfv.Count -gt 0) { throw "tfvars 에 break_glass_ssh_cidr 가 있다($(@($tfv.Path | Select-Object -Unique) -join ', ')) — 지우고 다시" }
if (Get-BgErroredState) { throw 'errored.tfstate 가 저장소에 있다 — 「실패 시」 E1 → E2 부터' }
$NSG = tofu -chdir=infra/oci output -raw nsg_cluster_id
if ($LASTEXITCODE -ne 0 -or -not $NSG) { throw 'nsg_cluster_id 를 읽지 못했다(상태 백엔드 · 자격) — 「실패 시」' }
$bgc = Join-Path $env:TEMP ('bg-' + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $bgc | Out-Null
$closePlan = Join-Path $bgc 'bg-close-target.tfplan'
try {
  tofu -chdir=infra/oci plan -input=false '-target=oci_core_network_security_group_security_rule.break_glass_ssh[0]' "-out=$closePlan"
  if ($LASTEXITCODE -ne 0) { throw "좁힌 닫기 plan 실패(exit $LASTEXITCODE) — 22 가 열려 있을 수 있다 · 「실패 시」" }
  $cj = Test-BgPlan -PlanFile $closePlan -Mode close -NsgId $NSG
  $cj.Why
  if (-not $cj.Ok) { throw 'STOP — 좁힌 닫기 plan 도 기대(break_glass_ssh[0] delete 1 · 그 밖 변경 0)와 다르다. apply 하지 않는다 → 사용자에게' }
  if ($cj.Nothing) {
    $live = oci network nsg rules list --nsg-id $NSG --query 'length(data[?description==`break-glass temp ssh (remove me)`])'
    if ($LASTEXITCODE -eq 0 -and "$live".Trim() -eq '0') { '이미 닫혀 있다(변경 0 · OCI description 규칙 0) — C2 없이 V 로' }
    else { Write-Warning "!!! plan 은 깨끗한데 OCI 의 break-glass 규칙 수 = '$live'(또는 조회 실패) — 상태 밖 규칙이다: 「실패 시」 「상태 밖 규칙」" }
  }
  else { $closeHash = $cj.Sha256; "판정 OK(좁힌 닫기) · plan sha256 $closeHash — C2 로. 다른 변경은 그대로 남는다 — 닫은 뒤 평소 흐름으로" }
} finally {
  if (-not $closeHash) { Remove-Item -LiteralPath $bgc -Recurse -Force -ErrorAction SilentlyContinue }
}
```

**C2 — 수동 닫기 apply**(변경 — C1 또는 C1t와 같은 창, 그 판정 OK일 때만):

```powershell
# C2 — 해시 재대조 → yes → apply(C1 · C1t 가 판정한 그 파일). 거부 · 불일치 · 끝 — 어느 경로든 plan 디렉터리를 지운다
if (-not $closeHash -or -not (Test-Path -LiteralPath $closePlan)) { throw 'C1(또는 C1t) 판정 OK 가 이 창에 없다 — C1 부터(이미 닫힘이면 C2 는 없다)' }
if ((Get-FileHash -Algorithm SHA256 -LiteralPath $closePlan).Hash -ne $closeHash) { Remove-Item -LiteralPath (Split-Path -Parent $closePlan) -Recurse -Force; $closeHash = $null; throw '해시 재대조 실패 — plan 파일이 판정 뒤 바뀌었다(plan 디렉터리를 지웠다). C1 부터' }
if ((Read-Host 'break_glass_ssh[0] delete 1 — 판정한 plan 그대로 apply yes') -ne 'yes') { Remove-Item -LiteralPath (Split-Path -Parent $closePlan) -Recurse -Force; $closeHash = $null; throw '중단 — 22 는 아직 열려 있다(plan 디렉터리를 지웠다 — 닫을 때 C1 부터)' }
try {
  tofu -chdir=infra/oci apply -input=false $closePlan
  if ($LASTEXITCODE -ne 0) { throw "닫기 apply 실패(exit $LASTEXITCODE) — errored.tfstate 가 생겼으면 「실패 시」 E1 → E2, 아니면 C1 부터 다시" }
  $live = oci network nsg rules list --nsg-id $NSG --query 'length(data[?description==`break-glass temp ssh (remove me)`])'
  if ($LASTEXITCODE -eq 0 -and "$live".Trim() -eq '0') { "닫힘 $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss zzz')) — 기록 표에 옮기고 V 로" }
  else { Write-Warning "!!! 닫기 apply 는 끝났는데 OCI 의 break-glass 규칙 수 = '$live'(또는 조회 실패) — 상태 밖 규칙이 남았다: 「실패 시」 「상태 밖 규칙」" }
} finally {
  Remove-Item -LiteralPath (Split-Path -Parent $closePlan) -Recurse -Force -ErrorAction SilentlyContinue; $closeHash = $null
}
```

**V — 닫힘 검증**(읽기 전용 — 운영자 프로파일 읽기. `svc-verify` 정책에는 network 읽기가 없다 — [bootstrap.md](bootstrap.md) §0 표 ③):

```powershell
# V — 변수 없는 plan 변경 0 + NSG 규칙 수 1 · break-glass description 규칙 0
Remove-Item -LiteralPath Env:TF_VAR_break_glass_ssh_cidr -ErrorAction SilentlyContinue
tofu -chdir=infra/oci plan -input=false -detailed-exitcode
"plan exit $LASTEXITCODE (기대 0 = No changes — break_glass_ssh delete 0 · 그 밖 0)"
$NSG = tofu -chdir=infra/oci output -raw nsg_cluster_id
$all = oci network nsg rules list --nsg-id $NSG --query 'length(data)'     # 기대 1 (선언 규칙 cluster_self_all 하나)
$bgN = oci network nsg rules list --nsg-id $NSG --query 'length(data[?description==`break-glass temp ssh (remove me)`])'     # 기대 0
"규칙 수 $all (기대 1) · break-glass description 규칙 $bgN (기대 0)"
if ("$bgN".Trim() -ne '0') { Write-Warning '!!! break-glass description 규칙이 남았다 — plan 이 깨끗하면 상태 밖 규칙: 「실패 시」 「상태 밖 규칙」' }
elseif ("$all".Trim() -ne '1') { Write-Warning '!!! description 규칙은 0인데 규칙 수가 1이 아니다 — 선언 밖 규칙(부트스트랩 잔여 · 콘솔): 멈추고 사용자에게(「실패 시」 「선언 밖 규칙」)' }
"errored.tfstate: $(@(@('infra/oci/errored.tfstate', 'errored.tfstate') | Where-Object { Test-Path -LiteralPath $_ }).Count) (기대 0)"
```

**E1 — `errored.tfstate` 판정**(읽기 전용 — apply가 OCI를 바꾼 뒤 원격 상태 업로드에 실패하면 tofu가 `infra/oci/errored.tfstate`를 남긴다. 파일과 원격의 lineage · serial · 리소스 주소를 대조하고 파일 sha256을 기록한다. 원격 상태(`state pull`)는 메모리에서만 읽는다 — 화면 · 파일 0. J 뒤):

```powershell
# E1 — lineage · serial · 주소 대조(파일에만 있는 주소는 break_glass_ssh[0] 하나여야 한다) → push 가능 여부 · sha256 기록. 어긋나면 STOP(E2 없음)
$esHash = $null; $esPushable = $false
$es = @(Get-BgErroredState)
if ($es.Count -ne 1) { throw "errored.tfstate 가 $($es.Count)개다 — 정확히 1개일 때만(0개면 E1 · E2 가 필요 없다 · 여럿이면 멈추고 사용자에게)" }
$esAbs = (Resolve-Path -LiteralPath $es[0]).Path
$h0 = (Get-FileHash -Algorithm SHA256 -LiteralPath $esAbs).Hash
$fileRaw = Get-Content -Raw -LiteralPath $esAbs | ConvertFrom-Json -Depth 100
$prev = [Console]::OutputEncoding
try {
  [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
  $remoteJson = tofu -chdir=infra/oci state pull; $x1 = $LASTEXITCODE
  $fileShow = tofu -chdir=infra/oci show -json $esAbs; $x2 = $LASTEXITCODE
  $remoteShow = tofu -chdir=infra/oci show -json; $x3 = $LASTEXITCODE
} finally { [Console]::OutputEncoding = $prev }
if ($x1 -ne 0 -or $x2 -ne 0 -or $x3 -ne 0) { throw "원격 상태 · 파일을 읽지 못했다(exit $x1/$x2/$x3 — 백엔드 · 자격) — 복구 뒤 E1 부터(파일은 그대로)" }
$remoteRaw = ($remoteJson -join "`n") | ConvertFrom-Json -Depth 100
$fa = @((($fileShow -join "`n") | ConvertFrom-Json -Depth 100).values.root_module.resources | ForEach-Object { "$($_.address)" })
$ra = @((($remoteShow -join "`n") | ConvertFrom-Json -Depth 100).values.root_module.resources | ForEach-Object { "$($_.address)" })
$bgA = 'oci_core_network_security_group_security_rule.break_glass_ssh[0]'
$onlyFile = @($fa | Where-Object { $ra -cnotcontains $_ }); $onlyRemote = @($ra | Where-Object { $fa -cnotcontains $_ })
$sameLineage = [string]::Equals("$($fileRaw.lineage)", "$($remoteRaw.lineage)", [StringComparison]::Ordinal)
$newer = ([int64]$fileRaw.serial -gt [int64]$remoteRaw.serial)
"lineage 같음 = $sameLineage · serial 파일 $($fileRaw.serial) > 원격 $($remoteRaw.serial) = $newer · 파일에만 [$($onlyFile -join ', ')] · 원격에만 [$($onlyRemote -join ', ')] · break_glass_ssh[0] 파일에 있음 = $($fa -ccontains $bgA)"
if ($onlyRemote.Count -gt 0 -or @($onlyFile | Where-Object { $_ -cne $bgA }).Count -gt 0) { throw 'STOP — 파일과 원격의 차이가 break_glass_ssh[0] 하나가 아니다(창 동안 다른 쓰기?). E2 로 가지 않는다 — 멈추고 사용자에게(파일은 그대로)' }
if ((Get-FileHash -Algorithm SHA256 -LiteralPath $esAbs).Hash -ne $h0) { throw '판정 중에 errored.tfstate 가 바뀌었다 — E1 부터' }
$esPushable = ($sameLineage -and $newer); $esHash = $h0
if ($esPushable) { "판정: push 가능 · sha256 $esHash — E2(push)" }
else { Write-Warning "판정: push 가 거부될 것이다(lineage 다름 · 원격 serial 이 같거나 더 새롭다) · sha256 $esHash — E2 는 push 하지 않고 파일을 저장소 밖으로 옮긴다 → R1 → R2 → C1 → C2" }
```

**E2 — 올리기 또는 저장소 밖으로 옮기기**(변경 — 상태 쓰기 · E1과 같은 창. push가 거부되는 것은 창 동안 누가 원격 상태를 썼을 때뿐이다 — 런북이 금지하지만 강제할 수는 없다):

```powershell
# E2 — 해시 재대조 → yes → state push(-force 없음) → 로컬 파일 삭제. push 가 거부되면(또는 E1 이 거부를 예상했으면) 저장소 밖 운영자 전용 위치로 옮긴다(지우지 않는다)
if (-not $esHash -or -not (Test-Path -LiteralPath $esAbs)) { throw 'E1 판정이 이 창에 없다 — E1 부터' }
if ((Get-FileHash -Algorithm SHA256 -LiteralPath $esAbs).Hash -ne $esHash) { $esHash = $null; throw '해시 재대조 실패 — errored.tfstate 가 E1 뒤 바뀌었다. E1 부터' }
$pushed = $false
if ($esPushable) {
  if ((Read-Host 'errored.tfstate 를 원격 상태로 올린다(state push · -force 없음) yes') -ne 'yes') { throw '중단 — 파일은 그대로 있다(O1 · C1 · C1t · R1 은 이 파일이 저장소에 있는 동안 멈춘다)' }
  tofu -chdir=infra/oci state push $esAbs
  $pushed = ($LASTEXITCODE -eq 0)
}
if ($pushed) { Remove-Item -LiteralPath $esAbs -Force; $esHash = $null; '올림 · 로컬 errored.tfstate 삭제 — 이제 C1 → C2(그 plan 이 break_glass_ssh[0] delete 1 을 보인다)' }
else {
  $keep = Join-Path $env:LOCALAPPDATA 'joshuatech-break-glass'   # 저장소 · OneDrive · 공유 폴더 밖의 운영자 계정 전용 위치
  if ((Read-Host "push 하지 못했다 — errored.tfstate 를 저장소 밖 $keep 로 옮긴다(지우지 않는다) yes") -ne 'yes') { throw '중단 — 파일은 그대로 있다' }
  New-Item -ItemType Directory -Force -Path $keep | Out-Null
  $dest = Join-Path $keep ('errored-' + (Get-Date).ToString('yyyyMMdd-HHmmss') + '.tfstate')
  Move-Item -LiteralPath $esAbs -Destination $dest
  $esHash = $null
  Write-Warning "옮김: $dest — 실패한 apply 의 다른 변경이 들어 있을 수 있어 지우지 않는다. 기록 표에 옮긴 사실 · 사유(push 거부 문구)를 적고 사용자에게 보고한 뒤 R1 → R2 → C1 → C2"
}
```

**R1 — 상태 밖 규칙 읽기**(읽기 전용 — plan은 깨끗한데 OCI에 description 규칙이 있을 때. `errored.tfstate`가 저장소에 있으면 E1 → E2가 먼저 — push가 거부돼 옮겼으면 여기로. J 뒤):

```powershell
# R1 — description 규칙의 id · source 를 읽는다. 정확히 1개 · source 가 공인 /32 일 때만 R2 로. 규칙 0인데 규칙 수 ≠ 1 이면 멈추고 사용자에게
if (Get-BgErroredState) { throw 'errored.tfstate 가 저장소에 있다 — E1 → E2 부터(push 가 거부되면 E2 가 파일을 저장소 밖으로 옮긴다)' }
$NSG = tofu -chdir=infra/oci output -raw nsg_cluster_id
if ($LASTEXITCODE -ne 0 -or -not $NSG) { throw 'nsg_cluster_id 를 읽지 못했다(상태 백엔드 · 자격) — 「실패 시」' }
$q = 'data[?description==`break-glass temp ssh (remove me)`].{id:id,source:source}'
$rr = @(oci network nsg rules list --nsg-id $NSG --query $q --output json | ConvertFrom-Json)
if ($rr.Count -eq 0) {
  $all = oci network nsg rules list --nsg-id $NSG --query 'length(data)'
  if ($LASTEXITCODE -eq 0 -and "$all".Trim() -eq '1') { throw 'description 규칙 0 · 규칙 수 1 — 닫혀 있다. 가져올 것이 없다 → V' }
  throw "멈추고 사용자에게 — description 규칙은 0인데 규칙 수 = '$all'(1 이 아니다): 선언 밖 규칙(부트스트랩 예외의 잔여 임시 규칙 · 콘솔 규칙)이다. 이 런북으로 지우거나 가져오지 않는다 — 「실패 시」 「선언 밖 규칙」"
}
if ($rr.Count -ne 1) { throw "description 규칙이 $($rr.Count)개다 — 1개일 때만 가져온다(2개 이상이면 멈추고 사용자에게)" }
$badCidr = Test-BgCidr "$($rr[0].source)"
if ($badCidr) { throw "그 규칙의 source 가 받을 수 있는 /32 가 아니다($badCidr) — 멈춰 사용자에게" }
$ruleId = "$($rr[0].id)"; $ruleSrc = "$($rr[0].source)"
'상태 밖 규칙 1개 — R2 로'
```

**R2 — 상태 밖 규칙을 OpenTofu 상태로 가져오기**(변경 — 상태 쓰기 · OCI 리소스는 바꾸지 않는다. R1과 같은 창):

```powershell
# R2 — import(같은 /32 를 -var 로 — 가져온 뒤 그 값과 설정이 같아야 plan 이 깨끗하다) → C1 → C2
# VD-BG-1 — 평시 사전 확인(P)으로 닫는다: import ID 꼴 networkSecurityGroups/<nsg-id>/securityRules/<rule-id>(OCI provider 문서의 이 리소스
#   import 꼴 · 8.29.0 provider 바이너리의 ID 매처 networkSecurityGroups/.*/securityRules/.* 와 일치). 기록 표에 P 결과가 없으면 이 첫 사용이 확인을 겸한다
if (-not $ruleId -or -not $ruleSrc -or -not $NSG) { throw 'R1 이 이 창에 없다 — R1 부터' }
if ((Read-Host "OCI 규칙 하나를 break_glass_ssh[0] 으로 가져온다(import — 상태만 쓴다) yes") -ne 'yes') { throw '중단 — 아무것도 바꾸지 않았다' }
tofu -chdir=infra/oci import -input=false -var "break_glass_ssh_cidr=$ruleSrc" 'oci_core_network_security_group_security_rule.break_glass_ssh[0]' "networkSecurityGroups/$NSG/securityRules/$ruleId"
if ($LASTEXITCODE -ne 0) { throw 'import 실패 — ID 꼴(VD-BG-1)이 다를 수 있다. 멈춰 사용자에게(오류 문구 그대로)' }
$ruleId = $null; $ruleSrc = $null
'가져옴 — 이제 C1 → C2(변수 없는 plan 이 이 규칙의 delete 1 을 보인다)'
```

**P — VD-BG-1 평시 사전 확인**(운영자 · 한 번 · 평시에 — 읽기 전용: OCI 변경 0 · 실제 백엔드 상태 쓰기 0. 저장소 밖 임시 디렉터리에 로컬 상태 · provider · `import` 블록만 두고 이미 있는 `cluster_self_all` 규칙 id로 R2의 import ID 꼴을 plan으로 확인한다. 결과를 아래 기록 표에 남기면 VD-BG-1이 닫힌다):

```powershell
# P — cluster_self_all 규칙 id 읽기(읽기 전용) → 임시 디렉터리(백엔드 없음 = 로컬 상태)에 provider + import 블록 → init → plan(-generate-config-out) → 디렉터리 삭제
$NSG = tofu -chdir=infra/oci output -raw nsg_cluster_id
if ($LASTEXITCODE -ne 0 -or -not $NSG) { throw 'nsg_cluster_id 를 읽지 못했다(상태 백엔드 · 자격)' }
$selfId = oci network nsg rules list --nsg-id $NSG --query 'data[?description==`cluster-internal: all protocols between members of nsg-cluster`].id | [0]' --raw-output
if ($LASTEXITCODE -ne 0 -or -not $selfId) { throw 'cluster_self_all 규칙 id 를 읽지 못했다' }
$vd = Join-Path $env:TEMP ('bg-vd1-' + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $vd | Out-Null
try {
  Copy-Item -LiteralPath infra/oci/.terraform.lock.hcl -Destination $vd
  $mainTf = @(
    'terraform {'
    '  required_providers {'
    '    oci = { source = "oracle/oci", version = "~> 8.29.0" }'
    '  }'
    '}'
    'provider "oci" {'
    '  region              = "ap-chuncheon-1"'
    '  auth                = "APIKey"'
    '  config_file_profile = "DEFAULT"'
    '}'
    'import {'
    '  to = oci_core_network_security_group_security_rule.probe'
    "  id = `"networkSecurityGroups/$NSG/securityRules/$selfId`""
    '}'
  ) -join "`n"
  Set-Content -NoNewline -Encoding utf8NoBOM -LiteralPath (Join-Path $vd 'main.tf') -Value $mainTf
  tofu "-chdir=$vd" init -input=false
  if ($LASTEXITCODE -ne 0) { throw "init 실패(exit $LASTEXITCODE)" }
  tofu "-chdir=$vd" plan -input=false '-generate-config-out=generated.tf'
  "plan exit $LASTEXITCODE — 기대: 'Plan: 1 to import, 0 to add, 0 to change, 0 to destroy.' 이면 VD-BG-1 닫힘(ID 꼴 확인) → 기록 표. 'invalid import id' 류 오류면 R2 의 ID 꼴을 고친다(사용자에게)"
} finally { Remove-Item -LiteralPath $vd -Recurse -Force -ErrorAction SilentlyContinue }
```

- 노드 작업(다른 창): `ssh -o IdentitiesOnly=yes -i "$HOME\.ssh\joshuatech-ops" ubuntu@<노드 공개 IP>` — 노드 안에서 `sudo k3s kubectl -n cloudflared get pods` · `sudo systemctl status k3s` 등으로 터널 · 서비스를 고친다. 노드 공개 IP는 OCI 콘솔에서 읽고 적지 않는다.
- 터널이 돌아오면 그 뒤의 모든 작업은 평소 경로(`ssh-a` · `ssh-b`)로 한다. 닫힘의 증거는 V의 둘(변수 없는 plan 변경 0 + 규칙 수 1)이다.
- **실패 시**(어느 경우든 판정이 STOP이면 그 plan은 apply하지 않는다. **열기에는 `-target`을 쓰지 않는다** — 다른 drift를 덮고 판정 관문을 건너뛴다. 대상을 좁히는 것은 닫기의 C1t 하나뿐이다. OCI CLI · 콘솔로 규칙을 손으로 넣고 빼는 옛 방식으로 우회하지도 않는다):
  - **열기 판정 STOP — 다른 변경이 섞였다**(Cloudflare IP 목록 갱신으로 `node_a_platform_443` 증감 · 예산 알림 갱신 · 누군가의 미반영 변경): 그 drift를 평소 흐름(plan → 리뷰 → apply — `.claude/rules/infra.md`)으로 먼저 정리하거나 사용자에게 묻고, 그 뒤 O1부터 다시 한다.
  - **열기 STOP — description 규칙이 이미 있다(O1 사전 확인) · 같은 /32로 이미 열린 창**: 같은 주소의 창이 이미 열려 있으면 O1이 사전 확인에서 멈춘다(그 전에 plan까지 갔다면 `-var`를 준 plan이 「변경 0건」으로 STOP). 새로 열지 않고 그 창을 그대로 쓰고, 작업 뒤 C1 → C2로 닫는다(V로 확인). 다른 주소의 창이면 C1 → C2로 닫은 뒤 O1부터. 변수 없는 plan(C1)이 깨끗한데 규칙이 있으면 아래 「상태 밖 규칙」.
  - **닫기 판정 STOP(O2 `finally` · C1) — 다른 변경 때문 · 창이 열린 채다**: C1t → C2로 닫는다. C1t는 plan을 `break_glass_ssh[0]` 한 주소로 좁혀 같은 J 판정(그 delete 1 · 그 밖 변경 0)을 통과해야 한다 — 그 plan의 유일한 변경이 그 delete이므로 `.claude/rules/infra.md` OpenTofu 첫 항목의 단일 예외(무관한 drift가 판정을 막을 때 그 한 주소로 좁힌 닫기 포함 · 열기는 좁히지 않는다)에 맞는다. 다른 drift는 고쳐지지 않고 남아 다음 정기 plan · 월간 점검 M1에 그대로 보인다 — 닫은 뒤 평소 흐름으로 정리한다. O2 `finally`는 C1t를 스스로 돌지 않는다(안내만 하고 apply하지 않는다). C1t도 STOP이면 즉시 사용자에게 보고한다 — 그동안 22는 운영자 /32 하나에만 열려 있다(validation이 대역 · 비공인 주소 · `0.0.0.0/0`을 막는다).
  - **상태 밖 규칙 — plan은 깨끗한데 OCI에 description 규칙이 있다**(O2 `finally` · C1 · C1t의 「닫을 것 없음」 확인 · O2 `finally` · C2의 delete 뒤 확인 · 월간 점검 M6 · V에서 description 규칙 ≠ 0): 열기 apply가 OCI에 규칙을 만든 뒤 상태 업로드에 실패했거나(exit 1 · `errored.tfstate`) Ctrl+C 두 번 · 창 강제 종료로 tofu가 끊긴 것이다. 22는 열려 있다. 복구는 OpenTofu 안에서 한다(계약 1항) — `infra/oci/errored.tfstate`가 남았으면 먼저 E1 → E2(`tofu state push`, `-force` 없음) → C1 → C2, 그 파일이 없거나 push가 거부돼 E2가 저장소 밖으로 옮겼으면 R1(규칙 id · source 읽기 — 읽기 전용) → R2(`tofu -chdir=infra/oci import -var break_glass_ssh_cidr=<같은 /32> 'oci_core_network_security_group_security_rule.break_glass_ssh[0]' 'networkSecurityGroups/<nsg-id>/securityRules/<rule-id>'` — 상태만 쓴다 · ID 꼴은 VD-BG-1 — 평시 사전 확인 P로 닫는다) → C1 → C2. 규칙이 2개 이상이거나 source가 받을 수 있는 /32가 아니면 멈추고 사용자에게 묻는다.
  - **`errored.tfstate`가 생겼다**(apply 뒤 「Failed to persist state」류 오류 · exit 1): E1(판정 — 읽기 전용: 파일과 원격의 lineage · serial · 리소스 주소 대조, 파일에만 있는 주소가 `break_glass_ssh[0]` 하나인지, 파일 sha256 기록) → E2(해시 재대조 → `yes` → `tofu -chdir=infra/oci state push`, `-force` 없음 → 로컬 파일 삭제) → C1 → C2. push가 거부되면(lineage가 다르다 · 원격 serial이 같거나 더 새롭다 — 창 동안 누가 원격 상태를 썼을 때만 생긴다: 런북이 금지하지만 강제할 수는 없다) E2가 파일을 저장소 밖 운영자 전용 위치(`$env:LOCALAPPDATA\joshuatech-break-glass\` — 저장소 · OneDrive · 공유 폴더 밖)로 **옮긴다** — 실패한 apply의 다른 변경이 들어 있을 수 있어 지우지 않는다(처리는 사용자 결정). 옮긴 사실과 사유(push 거부 문구)를 기록 표에 적고 사용자에게 보고한 뒤 R1 → R2 → C1 → C2 — 옮긴 뒤에는 O1 · C1 · C1t · R1의 「errored.tfstate가 저장소에 있다」 멈춤이 풀린다. E1이 차이가 `break_glass_ssh[0]` 하나가 아니라고 보면 E2로 가지 않고 멈추고 사용자에게 묻는다.
  - **선언 밖 규칙 — description 규칙은 0인데 규칙 수가 1이 아니다**(R1 · V · 월간 점검 M6): 부트스트랩 예외 창의 잔여 임시 규칙(`T014 temp ssh (remove me)` · `T035-T039 temp ssh (remove at T039)` 같은 것)이나 콘솔에서 넣은 규칙이다. break-glass 규칙이 아니므로 이 런북으로 지우거나 가져오지 않고, C1 · R1을 되풀이하지도 않는다 — **멈추고 사용자에게** 묻는다. 그 규칙의 제거와 증거는 [.claude/rules/infra.md](../../.claude/rules/infra.md#opentofu) 부트스트랩 예외의 문면(「Removal is proven by `oci network nsg rules list` showing only the declared rules」 — 깨끗한 `tofu plan`은 증거가 아니다)을 따른다.
  - **`deferred data read`로 STOP**: `infra/oci`의 data 4개는 plan 시점에 읽혀 `resource_changes`에 나오지 않는다 — 나왔다면 예상 밖이다. apply하지 않고 멈춰 그 문구 그대로 보고한다.
  - **상태 잠금**: 이 백엔드에는 잠금이 없어(`use_lockfile = false`) 잠금 오류(`Error acquiring the state lock`)는 원래 나지 않는다 — 보이면 백엔드 설정이 바뀐 것이다. `force-unlock`도, 잠금을 끄는 옵션도 쓰지 않고 멈춰 사용자에게 묻는다. 잠금이 없으므로 창 동안의 동시 실행 금지(위 「잠금 · 동시 실행」)가 대신하고, 판정 뒤 상태가 바뀌었으면 「Saved plan is stale」 — 판정부터 다시 한다.
  - **백엔드 · 자격 실패**(`failed to get shared config profile` · Object Storage 엔드포인트 응답 없음 · OCI 401): 이 경로는 열 수 없다 — 우회하지 않고 자격 · 네트워크를 복구하거나 사용자에게 보고한다. 닫는 중에 이렇게 되면 22는 열린 채다 — 복구되는 대로 C1 → C2.
  - **운영자 IP가 창 중간에 바뀌었다**(재접속 · 회선 변경): O2 창에서 Enter로 닫거나 C1 → C2로 닫고 V로 확인한 뒤, 새 `/32`로 O1 → O2. 규칙은 count 0/1이라 두 주소를 함께 열 수 없다 — 열린 채 변수만 바꿔 plan하면 create가 아니라 update/replace가 나와 열기 판정이 STOP한다.
  - **열기 apply 실패 · 중단**(오류 · Ctrl+C): `finally`가 닫기 판정을 돈다 — 규칙이 만들어지지 않았으면 「닫을 규칙이 없다」(OCI description 규칙 0으로 확인), 상태에 올라갔으면 delete 1로 닫는다. 규칙은 생겼는데 상태에 없으면 경고를 띄우고 닫지 않는다 — 위 「상태 밖 규칙」.

### Argo CD admin 재활성

- **정본 위치**: `admin.enabled`는 platform-gitops `bootstrap/argocd/`의 `argocd-cm` 패치에 있다(Argo CD 자가 관리). T084가 SSO 검증 뒤 `"false"`로 바꾸고 초기 admin Secret을 지운다.
- **경로 A — git이 살아 있다(Argo가 자기 설정을 sync한다)**: `bootstrap/argocd/`의 `argocd-cm`에서 `admin.enabled: "true"`로 바꾸는 PR → 운영자 머지 → sync. 이것이 기본이다(selfHeal이 다른 경로의 변경을 되돌린다).
- **경로 B — Argo가 자기 설정을 sync하지 못한다**(창 B · admin kubeconfig): 같은 값을 직접 패치하고, 같은 내용의 PR을 바로 올린다(안 올리면 Argo가 돌아오는 순간 selfHeal이 되돌린다).

```powershell
# 창 B(admin kubeconfig)
$f = Join-Path $env:TEMP 'argocd-admin-on.yaml'
Set-Content -NoNewline -Encoding ascii $f "data:`n  admin.enabled: `"true`"`n"
if ((Read-Host 'argocd-cm admin.enabled=true 패치 yes') -ne 'yes') { throw '중단' }
kubectl -n argocd patch configmap argocd-cm --type merge --patch-file $f
kubectl -n argocd get configmap argocd-cm -o jsonpath='{.data.admin\.enabled}'   # true
Remove-Item -LiteralPath $f
```

- **비밀번호**(초기 admin Secret은 T084에서 지웠다): 비밀번호 관리자에서 새 비밀번호를 만들고 bcrypt 해시를 `argocd-secret`의 `admin.password` · `admin.passwordMtime`에 넣는다(Argo CD 문서 「admin 비밀번호 재설정」 꼴 — T040의 2026-09-08 bcrypt 재설정 선례). 해시도 화면 · 파일에 남기지 않는다.
- **argv 예외(명시)**: `argocd account bcrypt`는 비밀번호를 `--password` 인자로 받는다 — 평문이 그 프로세스가 도는 수 초 동안 명령줄(argv)에 놓인다. 위생 규칙(값은 argv에 내지 않는다 — [secret-rotation.md](secret-rotation.md) 「전제」 · data-model §8)의 예외는 **이 한 줄뿐**이고, 전제는 셋이다: ① 창 시작 체크리스트를 돌았다(PSReadLine 히스토리는 식 `(ConvertFrom-SecureString …)`만 남기고 값은 남기지 않는다) ② 프로세스 생성 명령줄 감사(`ProcessCreationIncludeCmdLine_Enabled`)가 꺼져 있다 — 아래 블록이 비밀번호를 묻기 **전에** 확인하고 켜져 있으면 멈춘다(Sysmon 등 명령줄을 기록하는 도구가 있어도 이 예외를 쓰지 않는다) ③ 같은 워크스테이션에 다른 사용자 세션이 없다. 비밀번호를 stdin으로 받는 bcrypt 도구를 쓸 수 있으면 그쪽이 먼저이고, 그때는 이 예외를 쓰지 않는다. 그 도구의 명령은 여기 예시로 두지 않는다(이 절차로 검증한 도구가 아직 없다) — 쓸 때는 출력에서 **해시만** 남긴다(도구가 붙이는 `admin:` 같은 사용자 이름 접두 · 공백 · 줄바꿈을 뗀다). 남긴 값은 아래 블록과 같은 bcrypt 꼴 판정(`$2a$` · `$2b$` · `$2y$`로 시작)을 거친 뒤에만 쓰고, cost는 10 이상으로 준다(기본 cost가 그보다 낮은 도구가 있다).

```powershell
# 창 B(창 시작 체크리스트 뒤) — 비밀번호는 마스킹 입력 → 변수, 해시는 변수 → 임시 패치 파일 → 즉시 삭제
if ((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit' -ErrorAction SilentlyContinue).ProcessCreationIncludeCmdLine_Enabled -eq 1) { throw '프로세스 명령줄 감사가 켜져 있다 — argv 예외를 쓰지 않는다(stdin bcrypt 도구로)' }
$pw = Read-Host -AsSecureString 'Argo admin 새 비밀번호(PM에서 붙여넣기)'
$hash = (argocd account bcrypt --password (ConvertFrom-SecureString $pw -AsPlainText)).Trim()   # argv 예외 — 위 전제 셋
Set-Clipboard -Value ' '
if ($hash -notmatch '^\$2[aby]\$') { throw 'bcrypt 꼴이 아니다 — 중단' }
$f = Join-Path $env:TEMP ('argocd-pw-' + [guid]::NewGuid().ToString('N') + '.yaml')
Set-Content -NoNewline -Encoding ascii $f ("stringData:`n  admin.password: '" + $hash + "'`n  admin.passwordMtime: '" + (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ') + "'`n")
try { kubectl -n argocd patch secret argocd-secret --type merge --patch-file $f } finally { Remove-Item -LiteralPath $f -Force; Remove-Variable pw, hash }
```

- **로그인**: Access 앞단을 거치지 않게 port-forward로 한다 — 창 C `kubectl -n argocd port-forward svc/argocd-server 18080:80` → `argocd login 127.0.0.1:18080 --plaintext --username admin`(서버는 `server.insecure` · TLS 종단은 Traefik). 로그인 뒤 할 일(SSO 설정 복구 · Authentik 연결)만 하고 끝낸다.
- **닫기**: SSO가 돌아오면 `admin.enabled: "false"` PR(경로 B를 썼다면 같은 PR이 패치도 덮는다) · `argocd-secret`의 `admin.password` · `admin.passwordMtime` 키 제거(운영자) · `argocd logout 127.0.0.1:18080` · port-forward 종료.

### Vault generate-root

- **정본**: [vault-unseal.md](vault-unseal.md) §5 「break-glass」(+ §4 root 토큰 · init 취급). 여기에는 순서와 전제만 둔다.
- **Vault 2.0 전제**: `sys/generate-root/*`는 recovery key 조각과 함께 **유효한 Vault 토큰**을 요구한다 — recovery key만으로는 성립하지 않는다(vault-unseal §5 정정 문면). 유효 토큰 후보: 비밀번호 관리자의 root 토큰(revoke 전) · OIDC admin(T084 뒤) · 예정 K8s auth role `vault-break-glass`(converge 추가 task — 아직 없다 · admin kubeconfig로 단기 토큰을 만든다). 셋 다 없으면 recovery key로는 아무 권한도 못 만든다 → 사용자에게 보고(재초기화 = 데이터 손실 경로 — vault-unseal §11).
- **quorum**: recovery key 조각 **2/3**(3조각 중 2개 — `t:2 · n:3`).
- **순서**(창 C port-forward · 창 D vault CLI · 토큰은 환경 변수로만 — vault-unseal §0 절대 규칙):
  1. `vault operator generate-root -status` — 진행 중인 시도가 없는지(`started: false`). 있으면 `-cancel` 뒤 다시.
  2. `vault operator generate-root -init` — 출력의 OTP를 비밀번호 관리자 임시 항목에만 옮긴다(파일 · 채팅 금지). nonce를 확인한다.
  3. `vault operator generate-root` 두 번 — 각각 조각 1개를 **프롬프트로** 입력한다(명령줄 인자 금지). 두 번째 응답이 `Complete: true`와 인코딩된 토큰을 보인다.
  4. 인코딩된 토큰을 OTP로 푼다: `vault operator generate-root -decode=<인코딩된 토큰> -otp=<OTP>` — 두 값은 변수로 넘기고(히스토리 저장 끔 전제) 결과 토큰은 `$env:VAULT_TOKEN`에만 둔다.
  5. `vault token lookup` — policies = `root`. 필요한 복구 작업(OIDC · 정책 · auth 설정 — 인증 방식 변경은 OpenTofu `infra/vault`로만)만 한다.
  6. 끝나면 `vault token revoke -self` → `Remove-Item Env:VAULT_TOKEN`.
- 이 절차의 quorum 드릴은 아직 없다(vault-unseal §5 — 초기 root revoke 전에 1회 · 미검증). 첫 실제 사용이 드릴을 겸하면 결과를 vault-unseal §5와 아래 기록 표에 남긴다.

## 검증

| 경로 | 닫힘의 증거 | 누가 |
|---|---|---|
| 22 임시 개방 | 블록 V: 변수 없는 `tofu -chdir=infra/oci plan` = No changes(`break_glass_ssh` delete 0) · `oci network nsg rules list --nsg-id <nsg-cluster> --query 'length(data)'` = 1 · description `break-glass temp ssh (remove me)` 규칙 0 · `errored.tfstate` 0 · 평소 `ssh-a` · `ssh-b` 접속 복귀(plan이 깨끗한데 규칙 수 ≠ 1이면 상태 밖 규칙 — 「실패 시」) | 운영자 |
| Argo admin | `kubectl -n argocd get configmap argocd-cm -o jsonpath='{.data.admin\.enabled}'` = `false`(T084 뒤 정상 상태) · SSO 로그인 복귀 · gitops와 라이브 일치(Synced) | agent-view · 운영자 |
| Vault generate-root | 만든 root 토큰 revoke 뒤 그 토큰으로 `vault token lookup` = 403 · 평소 관리 경로(OIDC admin) 복귀 | 운영자 |

기록 표(사용마다 한 행 — 값 · IP · 토큰 0. 22는 연 시각 = O2의 「열림」 줄, 닫은 시각 = O2 `finally` 또는 C2의 「닫힘」 줄, 닫힘 증거 = V의 plan exit 0 · 규칙 수 1. E2가 `errored.tfstate`를 저장소 밖으로 옮겼으면 그 사실 · 사유도 적는다. VD-BG-1 평시 사전 확인 P도 한 행 — 경로 = `VD-BG-1 P`, 닫힘 증거 = plan의 `1 to import` 줄 또는 오류 문구):

| 날짜 | 경로 | 연 시각 | 닫은 시각 | 사유 | 닫힘 증거 |
|---|---|---|---|---|---|
| — | (첫 기록 대기) | — | — | — | — |

## 되돌리기

- **22**: 되돌리기 = 닫기(O2 `finally` 또는 C1/C1t → C2 — 변수 없는 plan의 `break_glass_ssh[0]` delete 1 · 상태 밖 규칙이면 E 또는 R1 → R2가 먼저). V가 닫힘을 보일 때까지 세션을 끝내지 않는다. plan 파일(운영자 IP · 상태 사본이 든다)은 블록이 지운다 — O1 · C1 · C1t는 STOP으로 끝나면 `finally`에서, O2 · C2는 해시 불일치 · `yes` 거부 · 끝에서 그 plan 디렉터리를 지운다. 창이 강제로 닫혀 남았으면 `$env:TEMP`의 `bg-*` 디렉터리를 지운다. `errored.tfstate`는 E2가 올린 뒤 지우고, push가 거부되면 저장소 밖(`$env:LOCALAPPDATA\joshuatech-break-glass\`)으로 옮겨 보존한다(지우지 않는다 — 처리는 사용자 결정). 세션 끝에는 cloudflared 리스너 종료 · `~/.cloudflared/`의 캐시 토큰 삭제(`.claude/rules/infra.md` `jt-ops` 키 규칙).
- **Argo admin**: `admin.enabled: "false"` PR + `argocd-secret`의 admin 키 제거. 재활성 중에 바뀐 설정이 있으면 그 변경도 git에 올라갔는지 대조한다(selfHeal이 되돌리기 전에).
- **Vault generate-root**: generate-root는 새 토큰을 만들 뿐 기존 상태를 바꾸지 않는다 — 만든 토큰을 revoke하면 원상이다(vault-unseal §5). 시도를 중간에 멈췄으면 `vault operator generate-root -cancel`.
- 어느 경로든 쓴 뒤에는 노출됐을 수 있는 값(붙여 넣은 토큰 · 비밀번호)을 회전 대상으로 본다 — [secret-rotation.md](secret-rotation.md).

## 관련 문서

| 문서 | 내용 |
|---|---|
| [contracts/hostnames-and-access.md](../../specs/003-platform-foundation/contracts/hostnames-and-access.md) | 22 평시 닫힘 · break-glass = OpenTofu 변수 `break_glass_ssh_cidr`(정본 — §오리진 보호 3중) · Access 앱 · 에이전트 자격 |
| `infra/oci/network.tf` · `infra/oci/variables.tf` | `break_glass_ssh` 규칙(count 0/1 · nsg-cluster · 22/tcp) · `break_glass_ssh_cidr` 변수(기본 `null` · IPv4 `/32` validation) |
| `tests/infra/tofu.tests.ps1` | nsg-3 · nsg-4의 인스턴스 0 예외(기본값 plan) · nsg-bg-1..7(모양 · 자기 시험 · validation) |
| [vault-unseal.md](vault-unseal.md) | §0 절대 규칙 · 창 체크리스트 · §4 root · init · §5 break-glass(정본) · §11 재초기화 |
| [incident-response.md](incident-response.md) | 노드 A 장애 · `MetricsAbsent` · `VaultSealed` |
| [secret-rotation.md](secret-rotation.md) | 노출 의심 값의 회전 |
