# T082 OpenFGA 운영 블록

운영자는 Vault에 서버 인증 키를 시드하고, OpenFGA의 환경별 store와 모델을 준비한 뒤, 네 개의 Vault 사본을 실제 값으로 바꾼다. 컨트롤러는 별도 창에서 마이그레이션과 호출자 롤아웃을 관찰한다. 각 블록은 한 번에 한 단계를 수행한다. 다음 단계는 아래 표의 끝 줄을 확인한 사람이 시작한다. [승인 설계 D6–D8 · D12](../t082-design.md)

## 1. 창과 실행 전제

| 창 | 누가 준비하는가 | 용도 |
|---|---|---|
| C′ | 운영자 · 관리자 kubeconfig | L1부터 Vault에 연결한다. `kubectl -n vault port-forward --address 127.0.0.1 svc/vault 18200:8200`을 실행한 창을 해당 블록이 끝날 때까지 유지한다. |
| C | 운영자 · 관리자 kubeconfig | L4–L5에 OpenFGA를 연결한다. `kubectl -n identity port-forward --address 127.0.0.1 svc/openfga <port>:8080`의 `<port>`에는 선택한 로컬 포트를 적고, 창 D의 `JT_FGA_PF_PORT`에 같은 숫자를 넣는다. |
| D | 운영자 · Windows의 PowerShell 7.5 이상(`pwsh`) | R′ · W′1 · S0 · S1 · W′2를 각각 새 `pwsh -NoProfile -File` 프로세스로 시작한다. 화면 전사, 모듈 로깅, 클립보드 기록과 기기 간 동기화를 끈 창을 사용한다. |
| 관찰 | 컨트롤러 · agent-view 전용 kubeconfig | L3 · L5 · L6에 V를 부른다. `KUBECONFIG`에는 agent-view 파일 하나를 지정한다. Vault 자격이나 관리자 kubeconfig를 전달하지 않는다. |

검토한 체크아웃의 루트에서 블록 디렉터리를 한 번 구해 둔다. 예를 들어 L1의 첫 판정은 다음과 같다.

```powershell
$blocks = (Resolve-Path -LiteralPath 'specs/003-platform-foundation/design/t082-blocks').Path
$env:JT_R1FGA_MODE = 'pre'
pwsh -NoProfile -File (Join-Path $blocks 'r1-fga-kv-judge.ps1')
```

창 D를 열기 전 운영자가 Windows 설정에서 클립보드 기록과 기기 간 동기화를 확인한다. 정책을 읽을 수 없거나 기능이 켜져 있으면 블록이 보안 입력 전에 멈춘다. 창 D에는 기존 `~/.vault-token`이 없어야 한다. `VAULT_*`는 비어 있거나 `VAULT_ADDR=http://127.0.0.1:18200` 하나여야 한다. 운영자는 블록의 보안 입력 정지점에서만 root 토큰을 붙인다. 블록은 입력 직후 클립보드를 비우고, 종료 시 자신이 설정한 자격을 정리한다. root 토큰 · preshared · 데이터베이스 URI · 해시를 실행 인자, 파일, 채팅, 실행 기록에 옮기지 않는다.

S0 · S1 · W′2는 Git Bash, jq, fga CLI v0.9.0 및 같은 체크아웃의 `infra/bootstrap/openfga-stores.sh`와 `packages/authz/model.fga`를 사용한다. 창 D에서 `JT_BASH`, `JT_JQ_BIN`, `JT_FGA_BIN`에 각 실행 파일의 정규화된 절대 경로를 지정한다. `.` 또는 `..` 마디나 겹친 구분자가 있으면 `STOP exe-path`로 멈춘다. fga.exe의 SHA-256 고정값은 `3b1afae6e16fe3cb4e1ea4f818adce0d63e44bdbe13bf315c02e74e64102349c`다. 이 값은 v0.9.0 릴리스 압축을 푼 실행 파일을 컨트롤러가 측정한 값이다. 세 실행 파일의 입수 · SHA-256 대조 · `JT_*` 설정은 [런북 §3 T082 「운영자 워크스테이션 준비물」](../../../../docs/runbooks/bootstrap.md#운영자-워크스테이션-준비물)을 따른다.

## 2. 실행 순서와 끝 줄

| 단계 | 실행 및 정지점 | 다음 단계로 넘어가는 기준 |
|---|---|---|
| L1 · PR-1 머지 전 | R′ `pre` → W′1 → R′ `pre`. 각 실행에서 root 토큰을 입력한다. W′1은 platform 경로가 없을 때만 `seed`를 묻는다. | 마지막 R′가 `preshared=present(43) owner=ok env=sentinel4`를 확인한다. 이미 정상 시드가 있으면 W′1은 `SKIP present`다. |
| L2 · 배포 승인 | 컨트롤러가 릴리스·보안 공지 확인, 서버·operator 두 이미지의 서명, 렌더 변경(OpenFGA 9개·정책 1개), L1 끝 줄을 점검한다. | 승인된 PR-1 머지 시각을 UTC RFC 3339로 기록한다. |
| L3 · 배포 | 관찰 창에서 V `deploy`를 실행한다. | `v1fga deploy PASS` |
| L4 · store와 모델 | S0 `pre` → S1 → S0 `post`. 각각 root 토큰을 입력한다. 운영자가 S0 끝 줄에서 `plan=` 뒤의 값을 그대로 `JT_S1FGA_PLAN`에 넣는다. S1이 새로 읽은 계획도 같을 때만 `apply`를 입력한다. | S1의 두 번째 실행 변경 수가 0이고, S0 `post`의 생성·쓰기 계획도 모두 0이다. |
| L5 · 호출자 연결 | W′2에서 root 토큰과 `write` → R′ `post`에서 root 토큰 → 관찰 창의 V `post`. | 네 경로 되읽기, R′ 독립 판정, dev·prod ExternalSecret 갱신 및 Reloader 롤아웃이 모두 PASS다. |
| L6 · 플레이스홀더 면제 축소 | 운영자가 `production` 관문과 PR-2 머지를 승인한 뒤 V `exempt`를 실행한다. | `v1fga exempt PASS` |
| L7 · 인계 | 컨트롤러가 T078의 `identity.tests.ps1`로 검증한다. | FGA 네 항목의 기대 표지는 `[gate] T085`다. T085가 실제 권한 판정을 확인한다. |

| 블록 파일 | 입력 모드 | 정상 끝 줄 |
|---|---|---|
| `r1-fga-kv-judge.ps1` | `JT_R1FGA_MODE=pre` 또는 `post` | `r1fga pre=PASS preshared=absent owner=ok env=sentinel4` 또는 `r1fga pre=PASS preshared=present(43) owner=ok env=sentinel4`. 사본 교체 뒤 `r1fga post gate=PASS 7/7`. |
| `w1-fga-preshared-seed.ps1` | 없음 | `w1fga=PASS kv/platform/openfga/preshared v1 readback=match`. 응답 유실 뒤 되읽기로 확인했으면 ` (response-lost — readback)`이 붙는다. 기존 값이 정상이면 `w1fga=SKIP present`. |
| `s0-fga-status.ps1` | `JT_S0FGA_MODE=pre` 또는 `post` | `s0fga pre=PASS plan=create:<n>,write:<n>` 또는 `s0fga post=PASS plan=create:0,write:0 stores=jt-dev,jt-prod`. |
| `s1-fga-apply.ps1` | `JT_S1FGA_PLAN=create:<n>,write:<n>` | `s1fga=PASS apply1 changes=<n> apply2 changes=0 stores=jt-dev,jt-prod` |
| `w2-fga-env-copies.ps1` | 없음 | `w2fga=PASS 4/4 readback=match store_id=2 preshared=2` |
| `v1-fga-observe.ps1` | `JT_V1FGA_MODE=deploy`, `post` 또는 `exempt` | `v1fga deploy PASS`, `v1fga post PASS` 또는 `v1fga exempt PASS` |

V의 `JT_V1FGA_SINCE`에는 모드마다 이번 작업의 기준 UTC 시각을 넣는다(RFC 3339, `Z` 또는 `+00:00`). `deploy`는 L3의 PR-1 머지 시각, `post`는 W′2가 네 경로의 마지막 쓰기 시각으로 출력하는 `INFO w2-written-at=<UTC>`의 값, `exempt`는 L6의 PR-2 머지 시각이다. D8의 `post`·`exempt`가 이전 롤아웃을 통과로 세지 않도록 같은 입력 이름을 사용한다.

### L5 선택 입력 · W′2 직전 ReplicaSet UID

W′2가 네 경로를 차례로 쓰는 동안 먼저 갱신된 환경은 마지막 쓰기보다 먼저 롤아웃될 수 있다. 이를 구별하려면 **W′2를 시작하기 직전**, 다른 배포가 진행되지 않는 동안 같은 agent-view 관찰 창에서 아래를 한 번 실행한다. 두 환경에서 API와 Celery가 각각 사용하는 현재 ReplicaSet의 UID 네 개와 조회 시작 시각을 모은다.

```powershell
# W′2 직전 · agent-view 관찰 창
$env:JT_V1FGA_PRE_W2_RS = $null
if (-not $env:KUBECONFIG -or $env:KUBECONFIG.Contains([IO.Path]::PathSeparator) -or
    -not (Test-Path -LiteralPath $env:KUBECONFIG -PathType Leaf)) { throw 'agent-view 단일 파일 필요' }
if ((Get-Command kubectl).CommandType -ne 'Application') { throw 'kubectl 실행 파일 필요' }
function Read-BaselineJson {
    $json = kubectl @args --request-timeout=30s -o json
    if ($LASTEXITCODE -ne 0) { throw '기준 UID 조회 실패' }
    ($json -join [char]10) | ConvertFrom-Json -AsHashtable -DateKind String
}
$who = Read-BaselineJson auth whoami
if ($who.status.userInfo.username -cne 'system:serviceaccount:kube-system:agent-view') { throw 'agent-view 필요' }
$parts = @([datetime]::UtcNow.ToString("yyyy-MM-ddTHH:mm:ss'Z'", [cultureinfo]::InvariantCulture))
foreach ($ns in 'jt-dev', 'jt-prod') {
    $sets = (Read-BaselineJson -n $ns get replicasets).items
    foreach ($name in 'identity-admin', 'identity-admin-celery') {
        $d = Read-BaselineJson -n $ns get deployment $name
        $n = $d.spec.replicas
        $available = @($d.status.conditions | Where-Object { $_.type -ceq 'Available' -and $_.status -ceq 'True' })
        if ($available.Count -ne 1 -or $n -lt 1 -or $d.status.observedGeneration -ne $d.metadata.generation -or
            $d.status.updatedReplicas -ne $n -or $d.status.availableReplicas -ne $n) { throw "롤아웃 미완료 $ns/$name" }
        $active = @($sets | Where-Object {
            $owner = @($_.metadata['ownerReferences'] | Where-Object { $_.controller -is [bool] -and $_.controller })
            -not $_.metadata['deletionTimestamp'] -and $_.spec.replicas -gt 0 -and $owner.Count -eq 1 -and
                $owner[0].kind -ceq 'Deployment' -and $owner[0].uid -ceq $d.metadata.uid
        })
        if ($active.Count -ne 1 -or $active[0].spec.replicas -ne $n) { throw "활성 ReplicaSet 불명 $ns/$name" }
        $parts += "$ns/$name=$($active[0].metadata.uid)"
    }
}
$env:JT_V1FGA_PRE_W2_RS = $parts -join '|'
```

이 창에서 W′2의 `INFO w2-written-at` 값을 `JT_V1FGA_SINCE`에 옮긴 뒤 V `post`를 실행한다. UID를 수집한 대상은 현재 UID가 달라야 하고 새 ReplicaSet이 수집 시작 이후에 생성되어야 한다. 기준 UID가 없는 대상은 W′2 마지막 쓰기 뒤에 생성된 ReplicaSet만 통과한다. 첫 조회가 끝나기 전에 W′2를 시작했거나 사이에 다른 배포가 있었다면 그 기준값을 쓰지 않는다. W′2 실행 뒤에 기준값을 새로 채집하면 이미 바뀐 UID를 기록하게 된다.

## 3. 판정과 쓰기

블록은 정리를 마친 뒤 마지막 줄에 판정을 낸다. `WAIT`는 Vault 연결, migration 진행, ExternalSecret 동기화처럼 진행 중인 상태다. 선행 작업이나 해당 시간 한도를 확인한 뒤 같은 판정 블록을 다시 실행한다. `FAIL`은 확인된 계약 위반 또는 작업 실패다. 다음 단계로 넘어가지 않고 판정 줄과 단계를 보고한다. `STOP`은 자격 전제, 경합, 불확실한 쓰기 결과, 운영자 확인처럼 사람이 해결할 사유다. STOP 뒤에는 승인한 쓰기 명령을 그대로 재전송하지 않는다.

- **R′**는 platform preshared의 상태, DB owner의 키·URI 꼴, dev·prod 사본 네 경로를 읽는다. `pre`는 T044 v1 sentinel 네 개, `post`는 서로 다른 두 store ULID와 platform·dev·prod preshared의 일치를 확인한다. 값을 출력하거나 Vault에 쓰지 않는다.
- **W′1**은 R′의 사전 판정을 되풀이한다. 경로가 없으면 CSPRNG 32바이트를 패딩 없는 base64url 43자로 바꿔 JSON stdin으로 `-cas=0`에 한 번 쓴다. 현재 판 1과 되읽기 해시를 비교한다. 경합·응답 유실은 실제 판과 값으로 구분하며 기존 값을 덮어쓰지 않는다. DB owner와 환경별 경로에는 쓰지 않는다.
- **S0**는 인증 없이 `/healthz`를 먼저 조회한다. HTTP 200에 `status=SERVING`이면 Vault를 읽고 스크립트의 `status`로 진행한다. HTTP 500에 `code=unavailable` 또는 `deadline_exceeded`이면 `WAIT`다. 연결 실패, 요청 시간 초과 및 그 밖의 응답은 `FAIL`이다. store와 모델이 있으면 검증한 `STORE`, `MODEL` 줄과 `PLAN`을 표시한다.
- **S1**은 preshared를 읽은 직후 `VAULT_TOKEN`을 제거한다. `status`의 계획이 사람이 확인한 값과 다르면 쓰기 전에 멈춘다. 승인된 `apply` 뒤 같은 명령을 한 번 더 실행해 변경 수 0을 확인한다. 실패하면 현재 상태를 S0 `pre`로 다시 판정한다. store 삭제·튜플 쓰기·Vault 쓰기를 수행하지 않는다.
- **W′2**는 preshared와 네 경로를 먼저 읽고 각 경로가 v1 sentinel일 때만 판 번호를 기억한다. 한 곳이라도 다르면 자식 실행과 쓰기 모두 0회다. root 토큰을 블록의 지역 변수에 옮기고 창 env에서 지운 뒤 `status`가 돌려준 `jt-dev`와 `jt-prod`의 서로 다른 ULID 두 개를 확인한다. root 토큰을 블록 프로세스 env에 되돌리고 확인한 판으로 `-cas=<판>`을 적용한다. 사본마다 판 2·꼴·해시를 되읽는다. 중간 실패 뒤에는 어느 경로가 바뀌었는지 판부터 확인한다. 자동 롤백·반복 쓰기·store ID 수동 입력은 없다.
- **V**는 agent-view로 API 객체를 읽는다. Secret 원문, Vault, 클립보드, 쓰기 명령을 사용하지 않는다. `deploy`에서는 Application, ExternalSecret 둘, Deployment 둘, 파드 이미지의 spec·imageID와 Ready, `identity`의 `allow-kube-api`를 대조한다. `openfga-migration-status`의 controller UID·라벨 셋·`sha256:` 버전·trigger가 현재 서버 Deployment와 일치해야 한다. 재시작 수와 migration 이벤트는 INFO다. Application operation Running은 WAIT다. `MigrationFailed=True`, Ready 파드 없이 미완료 Job이 생성 후 10분 초과, 머지 후 15분 초과에도 Job과 상태 ConfigMap이 모두 없음, ConfigMap 불일치는 FAIL이다. `post`는 두 환경의 ExternalSecret 갱신과 새 ReplicaSet·Ready 파드를 확인한다. `exempt`는 ConfigMap 면제 값이 `AUTHENTIK_API_TOKEN` 하나인지, 다시 기동한 파드가 Ready이고 기동 검사 실패 로그가 0인지 확인한다.

## 4. 자격 전달과 운영 기록

S0 · S1 · W′2는 Vault를 읽기 전에 실행 파일과 듣기 포트를 확인한다. fga.exe 해시가 고정값과 같아야 하고, 선택한 루프백 포트의 유일한 소유자는 `identity`의 `svc/openfga`에 port-forward 중인 `kubectl.exe`여야 한다. 자식을 시작할 때마다 창 env의 `VAULT_TOKEN`이 비었는지 확인한다. Git Bash는 자식 env를 비운 뒤 허용한 키만 받아 `--noprofile --norc`로 시작한다. `PATH`는 Git의 `usr/bin` 하나다. `TEMP`, `TMP`, `HOME`, `APPDATA`, `USERPROFILE`은 모두 자식의 작업 디렉터리로 지정한 빈 임시 디렉터리를 가리킨다. 그 밖에 `SYSTEMROOT`, `WINDIR`, `MSYSTEM`, `JT_FGA_BIN`, `JT_JQ_BIN`, `FGA_API_URL`, `FGA_API_TOKEN`, `JT_FGA_CALL_TIMEOUT_S=60`을 제공한다.

스크립트 한 번의 fga 호출은 최대 17회이며 블록 대기 한도는 19분이다. 블록이 자식을 강제로 종료했거나 출력 파이프가 닫히지 않으면 fga.exe와 Git timeout.exe를 찾아 종료를 시도한다. 종료 직전에 각 프로세스의 경로가 결속된 두 경로 중 하나이고 시작 시각이 자식 시작 시각과 같거나 이후인지 다시 확인한다. 이 조건에는 같은 시간에 다른 창에서 같은 경로로 실행한 프로세스도 포함된다.

끝 줄이 `STOP child-orphan`, `STOP child-cleanup`, `STOP child-timeout`, `STOP child-pipe-timeout` 중 하나이면 **65초 뒤 S0 `pre`**로 다시 판정한다. 65초는 진행 중일 수 있는 fga 호출의 한도 60초와 강제 종료 여유 5초를 합한 시간이다.

Vault 쓰기는 JSON stdin으로 전달하며, 운영 증거는 단계·UTC 시각·끝 줄·변경 수로 남긴다. Vault 감사 장치가 민감한 값은 HMAC으로 기록한다. 키 유출이 확인되면 platform 원본과 호출자 사본 둘을 같은 점검 창에 함께 교체하고 짧은 인증 중단을 감수한다. 현재 계약은 43자 키 하나와 세 값의 일치를 요구한다. 옛 키와 새 키를 쉼표로 연결하는 겹침 회전은 T084에서 계약을 변경한 뒤에 다룬다. [키와 환경별 사본 계약](../../data-model.md)

## 5. 로컬 하네스와 라이브 확인

검토할 체크아웃의 루트에서 아래 명령을 실행한다. 하네스는 이 프로세스에서 Vault·클러스터·Git Bash·OpenFGA 스크립트와 사용자 입력을 모의한다.

```powershell
pwsh -NoProfile -File specs/003-platform-foundation/design/t082-blocks/harness.ps1
```

특정 블록이나 사례만 확인하려면 `-Only`에 블록 ID 또는 사례 이름 패턴을 준다. 예를 들어 `-Only W2`는 W′2만 실행한다.

리허설-b2의 고아 정리는 Windows에서 Git Bash와 로컬 `Win32_Process` 조회 권한이 있는 창으로 검증한다. `pwsh -NoProfile -File specs/003-platform-foundation/design/t082-blocks/rehearse-child-orphan.ps1`은 전용 임시 폴더에 복제한 실행 파일로 네이티브 손자를 띄운다. Bash 종료 뒤 고아가 재현되고 블록의 정리 함수를 거쳐 남은 자손이 0개여야 통과한다.

하네스는 위의 정상·WAIT·FAIL·STOP 갈래, 차단 시 쓰기 횟수, W′2 읽기 → 자식 → 쓰기 순서, 자식 env·argv 및 토큰 정리, V의 UTC 경계와 `th-TH` 결과를 검사한다. 정적 검사는 T080 공통 가드의 AST 텍스트 해시, 판정 블록의 쓰기 명령·인자 및 다음 단계 파일명, 추가 명령·형의 허용 위치를 확인한다. T080 회귀 확인은 같은 루트에서 `pwsh -NoProfile -File specs/003-platform-foundation/design/t080-blocks/harness.ps1`로 실행한다.

실제 DB의 TLS 검증은 리허설-a 및 L3(VD-T082-tls), operator 권한·Argo 추적 상태·프로브는 L3(VD-T082-op · VD-T082-argo · VD-T082-probe), 실제 모델 비교의 멱등성은 리허설-b2 및 L4(VD-T082-2), Reloader 롤아웃은 L5(VD-L10)에서 기록한다. 하네스의 모의 PASS는 이 단계들의 실측 증거를 대신하지 않는다.
