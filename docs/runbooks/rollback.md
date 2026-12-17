# Runbook: rollback

> 배포 · 플랫폼 · 데이터 · 인프라 · 도메인을 **되돌리는 경로와 각 시간 한계**, **K3s 롤백 절차**(FR-041 순서 그대로), **비가역 변경 표**의 정본이다(T106 문서 부분). 명령 블록이 이미 있는 절차는 그 런북이 정본이고 여기서 복제하지 않는다 — CNPG = [restore-drill.md](restore-drill.md) §3 · §4, Vault = [vault-unseal.md](vault-unseal.md) §7, K3s 번들 복호화 · 반입 블록 = [restore-drill.md](restore-drill.md) §5-1 · §6, 업그레이드 창 = [bootstrap.md](bootstrap.md) §6. 요약은 plan [§Observability & Rollback](../../specs/003-platform-foundation/plan.md#observability--rollback)의 「롤백」 항목과 quickstart 「롤백 요약」이다.

## 목적

- 무엇을 되돌릴 때 **어느 경로**로 가고, 그 경로가 **언제까지**(시간 한계) 유효한지를 표 하나로 고정한다.
- 단일 서버 K3s의 업그레이드 롤백 · 데이터스토어 복구를 FR-041의 순서 그대로 실행하게 한다 — SUC(`rancher/k3s-upgrade`)는 다운그레이드를 거부하므로 이 절차가 유일한 길이다([bootstrap.md](bootstrap.md) §6 「롤백 불가」).
- revert로 되돌아가지 않는 변경(비가역 변경)의 복구 경로 · RPO · RTO를 미리 적어, 그런 변경을 머지하기 **전에** 스냅샷을 확인하게 한다.

## 전제

- **사람 · 자격**: 운영자 — admin kubeconfig(변경 · `exec`) · gitops PR 머지(머지 · 승인은 운영자 전용 — `.claude/rules/infra.md`) · cloudflared Access 경유 `ssh-a` · `ssh-b` · 오프라인 age 개인키 · Cloudflare 계정(wrangler · 대시보드) · OpenTofu 운영자 자격. 조회는 agent-view · `svc-verify` 세션으로도 된다. 에이전트는 이 문서의 변경 명령을 실행하지 않는다.
- **창 · 비밀 위생**: [vault-unseal.md](vault-unseal.md) §0(창 A–D · 창 시작 체크리스트 · 비밀이 새는 6곳). 판정 블록과 변경 블록은 다른 코드 블록이고, 변경 블록은 직전 확인 → `Read-Host`/`read` 정지점(`yes`) → 변경 순서다(restore-drill §0 규칙 5).
- **스냅샷 3종**: 비가역 변경(아래 표)을 일으키는 gitops PR은 PR 템플릿의 스냅샷 3종(Vault raft · CNPG 백업 · K3s SQLite) 확인 체크박스를 채운 뒤에만 머지한다([contracts/gitops-repo.md](../../specs/003-platform-foundation/contracts/gitops-repo.md) — 비가역 변경 파일 PR 템플릿).
- **보존**(복원점의 수명): CNPG 베이스 백업 + WAL 30일 · Vault 스냅샷 30일 · K3s 번들 7일(버킷 `joshuatech-backup-platform` — 설계 표기 `jt-backup-platform`) · 버킷 이전 버전 60일(VD-6).

## 절차

### 롤백 경로 표

| 대상 | 방법 | 시간 한계 | 정본 |
|---|---|---|---|
| 앱 배포(pod 이미지 · 매니페스트) | gitops `git revert` PR → 운영자 머지 → Argo sync | 반영 ≤ 5분(sync). DB 스키마가 함께 바뀌었으면 아래 「pod 단위 롤백」 한계를 따른다 | gitops PR |
| pod 단위 롤백(DB 포함) | 가역 마이그레이션(역방향 migrate) + gitops revert — CNPG PITR을 쓰지 않는다(PITR은 클러스터 전체) | expand 단계 머지 ~ contract 단계 머지 전까지만. contract 뒤는 비가역 표 | 아래 「비가역 변경 표」 |
| 웹(prod Worker) | `wrangler rollback <version-id>`(`wrangler deployments list`로 고른다). preview Worker는 PR 재배포 | Cloudflare가 보관하는 최근 버전 안에서만 — 보관 수 · 바인딩/Secrets가 바뀐 버전 사이의 동작은 첫 사용 때 실측(VD-R2) | Cloudflare |
| 플랫폼 컴포넌트 | gitops revert PR. CRD · 보호 리소스 제거는 `Delete=confirm`으로 사람이 확인한다 | 반영 ≤ 5분(sync). 비가역 변경이면 revert로 돌아가지 않는다 — 비가역 표 | contracts/gitops-repo.md §삭제 보호 |
| DB 전체(재해 복구) | CNPG PITR = `pg-main` **클러스터 전체**(재해 복구 전용 — 모든 pod DB가 함께 되돌아감) | 베이스 백업 보존 30일 안 · RPO ≤ 5분(`archive_timeout 300`) | [restore-drill.md](restore-drill.md) §3 |
| 단일 DB | restore-drill 절차 B(side Cluster PITR → `pg_dump` → 운영 클러스터 복원) | 보존 30일 안 · 그 DB만(다른 DB는 그대로) | [restore-drill.md](restore-drill.md) §4 |
| Vault | 스냅샷 age 복호화 → `vault operator raft snapshot restore -force`(같은 KMS 키 필수) | 스냅샷 보존 30일 안 · RPO ≤ 24시간(02:30 KST 일 1회 + 업그레이드 직전) | [vault-unseal.md](vault-unseal.md) §7 |
| K3s(업그레이드 · 데이터스토어) | 아래 「K3s 롤백」 | 번들 보존 7일 안 · RPO ≤ 24시간(또는 SUC `--pre-upgrade` 번들 = 업그레이드 직전) · 계획 다운타임 | 아래 |
| 인프라(OpenTofu) | 이전 커밋으로 revert → `tofu plan`에서 destroy 0 확인 → apply. 인스턴스 · KMS 키는 `prevent_destroy` | plan에 destroy가 보이면 멈춘다(사용자 승인 + PR 기록 — `.claude/rules/infra.md`). KMS 키 삭제 예약은 즉시 접근 불능 · 취소 창 최대 30일 | [vault-unseal.md](vault-unseal.md) §6 |
| 도메인(DNS) | `infra/cloudflare` 레코드 revert → `tofu plan` · apply(또는 대시보드에서 레코드 복원 뒤 코드 정합) | 전파 = TTL auto(≈ 5분) | `infra/cloudflare` |

### K3s 롤백

언제 쓰나: SUC 업그레이드 뒤의 회귀 · 노드 A 데이터스토어(`server/db/state.db`) 손상 · 노드 A 디스크 손실. 번들 레이아웃은 `infra/bootstrap/platform-backup.sh` 머리 주석 「번들 레이아웃」대로 `server/` 접두 그대로다.

⚠ **`k3s server --cluster-reset`은 실행 금지**다 — embedded etcd 전용 명령이며, 이 클러스터처럼 SQLite(kine) 데이터스토어인 구성에서 실행하면 etcd로 **비가역 전환**된다(FR-041 · plan A34). 데이터스토어 복구는 아래 파일 복원뿐이다.

**계획 다운타임**: 단일 서버라 2단계(정지)부터 5단계(기동)까지 API · 스케줄링 · 조정이 멈춘다. 파드는 계속 돌 수 있다(`k3s.service` 정지에도 containerd-shim이 살아남았다 — [bootstrap.md](bootstrap.md) §6 2026-10-04 기록). 소요는 미실측이다 — 첫 실행 때 아래 「검증」 기록 표에 적고, 사고 보고(`report.md`)에 다운타임을 명시한다.

**전제(K3s)**:
- 번들을 고른다: [restore-drill.md](restore-drill.md) §5-1 입구로 `k3s/` 접두 목록을 보고, 번들 ts를 [bootstrap.md](bootstrap.md) §6 실행 기록과 대조해 **번들 시점 K3s 버전**을 정한다(업그레이드 롤백이면 SUC `prepare`가 만든 `--pre-upgrade` 번들 = 업그레이드 직전). 내려받기와 무결성 검사(`scripts/backup-verify.ps1`)는 이 전제 단계에서 끝내 둔다 — **복호화는 3단계에서 한다**.
- SUC가 다음 창에 다시 올리지 않게 두 노드에 `plan.upgrade.cattle.io/k3s-server=disabled` · `plan.upgrade.cattle.io/k3s-agent=disabled` 라벨을 먼저 붙인다(운영자 · [bootstrap.md](bootstrap.md) §6 실패 시 ①). 라벨 제거는 회귀 원인이 고쳐진 판이 채널에 나온 뒤다.
- 노드 A가 살아 있고 데이터스토어가 읽히면 지금 상태 번들을 하나 더 올린다(되돌리기 재료 — 멱등): `ssh ssh-a "sudo /usr/local/bin/platform-backup.sh --components k3s"`.
- 노드 A가 **새 디스크**면 [bootstrap.md](bootstrap.md) §2 host-prep → `k3s-server.sh` 머리 주석 절차 1–3을 먼저 한다. 서버 토큰은 **새로 만들지 않는다** — 비밀번호 관리자의 원래 서버 토큰(데이터스토어 기밀 데이터를 그 토큰이 암호화한다 — restore-drill §10 VD-15). fresh install이 만든 노드 A `agent/` 인증서와 복원한 `server/tls` CA가 어긋나는지(agent 재등록 필요 여부)는 미확인이다(VD-R4).
- **번들 · 토큰 짝**: 고른 번들의 ts가 마지막 K3s 토큰 회전([secret-rotation.md](secret-rotation.md) 「K3s 토큰」 행)보다 앞서면, config `token-file`(`/etc/rancher/k3s/token`)에 **그 번들 시점의 서버 토큰**을 둔다 — 회전 뒤 7일(번들 보존과 같다) 비밀번호 관리자에 남겨 둔 옛 서버 토큰이다. 토큰이 다르면 복원한 데이터스토어로 기동하지 못한다(restore-drill §10 VD-15). 번들이 회전 뒤의 것이면 지금 토큰 그대로다.
  - **노드 B도 짝에 든다**: 회전 절차는 노드 B `token-file`(`/etc/rancher/k3s/token` — 보안 형식, 값 = 노드 A `server/token`)도 새 토큰으로 바꿨다. 회전 전 번들이면 노드 B `token-file`도 **같은 옛 토큰**으로 되돌린 뒤 6단계로 간다 — 그 값은 4단계로 복원한 노드 A `/var/lib/rancher/k3s/server/token`이고, 옮기는 방법은 처음 조인 때와 같다([bootstrap.md](bootstrap.md) §3 T036 「사전 준비」 조인 토큰 — 화면 출력 0 · 임시 사본 `shred`). 새 토큰을 가진 노드 B agent가 재접속 · 재기동 때 거부되는지(되돌리지 않아도 되는지)는 라이브 미실측이다(VD-R5) — 그때까지는 되돌리는 쪽이 기본이다.
  - 회전 전 번들로 돌아가면 회전이 폐기한 옛 토큰이 다시 살아난다 — 회전 이유(유출 의심)가 남아 있으면 「검증」 통과 뒤 secret-rotation 「K3s 토큰」 행대로 다시 회전한다.

**순서**(과제 T106 · FR-041 문면 그대로 — 바꾸지 않는다):

1. **핀 재설치** — 노드 A에 번들 시점 버전을 `INSTALL_K3S_VERSION`으로 설치한다(재시작하지 않는다 — `INSTALL_K3S_SKIP_START=true`).
2. **정지** — `sudo systemctl stop k3s` → `systemctl is-active k3s`가 `inactive`일 때만 다음으로 간다.
3. **복호화** — `jt-backup-platform/k3s/`(실명 `joshuatech-backup-platform/k3s/`)의 고른 `.tar.age` 번들을 운영자 age 개인키로 복호화(`age -d -i <개인키>`)해 노드 A `/root`로 반입한다(0600).
4. **복원** — 번들에서 `server/db/state.db`(남은 `state.db-wal` · `state.db-shm` 잔재 파일 제거) · `server/token` · `server/cred/` · `server/tls/`를 `/var/lib/rancher/k3s/`로 복원한다.
5. **기동** — `sudo systemctl start k3s` → `systemctl is-active k3s`가 `active` · `k3s --version`이 번들 시점 버전.
6. **노드 B 재조인 확인** — `kubectl get nodes -L role -o wide`에서 두 노드 Ready · 같은 VERSION. 같은 `server/token` · `server/tls/`를 되돌렸으므로 토큰 회전이 끼지 않은 경우 노드 B는 손대지 않아도 다시 붙는다(FR-047 — 회전 전 번들이면 「전제(K3s)」 번들 · 토큰 짝대로 노드 B `token-file`을 먼저 되돌린다).

**1단계 — 핀 재설치**(노드 A · 운영자): `k3s-server.sh`는 다른 버전이 이미 있으면 중단하므로(머리 주석) 같은 노드의 다운그레이드는 검토한 공식 설치 스크립트 사본을 직접 돌린다. 격리 방식은 `k3s-server.sh`와 같다(`env -i` — 설치 스크립트가 `K3S_*` 환경 변수를 서비스 env 파일에 적지 않게). 새 디스크면 이 단계 대신 `K3S_VERSION=<번들 시점 버전>`으로 `k3s-server.sh`를 돌린다(그 스크립트는 기동까지 하므로 곧바로 2단계로 세운다).

```bash
# ssh ssh-a 로 들어가서. /tmp/install-k3s.sh = 운영자가 내려받아 검토한 get.k3s.io 사본(bootstrap.md §3 T035 사전 준비 · 바이너리는 verify_binary가 sha256 대조)
{
  WANT=v1.36.4+k3s1     # 번들 시점 버전으로 바꾼다(예시 값)
  k3s --version | head -n 1
  read -r -p "노드 A: k3s 바이너리를 $WANT 로 교체(재시작 없음 — INSTALL_K3S_SKIP_START). yes 입력: " ans
  if [ "$ans" = yes ]; then
    sudo env -i PATH="$PATH" HOME=/root INSTALL_K3S_VERSION="$WANT" INSTALL_K3S_EXEC=server INSTALL_K3S_SKIP_START=true sh /tmp/install-k3s.sh &&
      k3s --version | head -n 1        # k3s version $WANT (…)
  else
    echo '중단 — 아무것도 바꾸지 않았다'
  fi
}
```

- 실행 중인 `k3s` 프로세스는 옛 바이너리로 계속 돈다(파일 교체만 — 2단계에서 멈춘다). 이 조합(실행 중 교체 · `SKIP_START`)은 라이브 미실측이다(VD-R1).

**2단계 — 정지**(노드 A · 운영자): `sudo systemctl stop k3s && systemctl is-active k3s` → `inactive`. `active`가 남으면 3단계로 가지 않는다.

**3단계 — 복호화 · 반입**(워크스테이션 → 노드 A · 운영자): 명령은 [restore-drill.md](restore-drill.md) §6 ① 블록(K3s 줄 하나만 복호화)과 ② 블록(`scp` → `install -m 600` → `shred`)을 그대로 쓴다. 평문 tar는 비밀(서버 토큰 · TLS 개인키 · cred)이다 — 「되돌리기」 끝의 소거 블록 전까지만 존재한다.

**4단계 — 복원**(노드 A · 운영자 · 정지점):

```bash
# ssh ssh-a 로 들어가서 블록 전체를 붙여 넣는다 — { … } 한 덩어리라 read가 yes를 기다리기 전에는 아무것도 바뀌지 않는다
{
  BTS=20261028T173010Z      # 고른 번들의 ts로 바꾼다(예시 값)
  if systemctl is-active --quiet k3s; then
    echo 'k3s가 돌고 있다 — 2단계(정지)부터. 전개하지 않았다'
  else
    read -r -p "노드 A: /root/k3s-$BTS.tar 전개(server/db/state.db · token · cred/ · tls/) → state.db-wal · -shm 제거. yes 입력: " ans
    if [ "$ans" = yes ]; then
      sudo tar -C /var/lib/rancher/k3s -xf "/root/k3s-$BTS.tar" &&
        sudo rm -f /var/lib/rancher/k3s/server/db/state.db-wal /var/lib/rancher/k3s/server/db/state.db-shm &&
        sudo ls -l /var/lib/rancher/k3s/server/db/ &&
        echo '복원 완료 — 5단계(기동)로'
    else
      echo '중단 — 아무것도 바꾸지 않았다'
    fi
  fi
}
```

- 잔재 제거의 이유: 남은 `state.db-wal` · `state.db-shm`은 옛 DB의 것이라, 두면 SQLite가 그 WAL을 복원한 `state.db`에 적용하려 한다(FR-041).
- `tar -x`는 번들에 없는 파일을 지우지 않는다(새 판이 `server/tls/`에 만든 파일이 남는다). 그 잔존이 기동에 영향을 주는지는 미실측이다(VD-R3) — 기동이 인증서 오류로 실패하면 운영자가 `server/tls/`를 옆으로 옮긴 뒤(`mv`, 지우지 않는다) 4단계를 다시 한다.

**5단계 — 기동**(노드 A · 운영자): `sudo systemctl start k3s && systemctl is-active k3s && k3s --version | head -n 1` → `active` · 번들 시점 버전. 실패하면 `sudo journalctl -u k3s --since -10min --no-pager | tail -n 60`.

**6단계 — 노드 B 재조인 확인**(agent-view 가능):

```powershell
kubectl get nodes -L role -o wide
#   두 노드 Ready · role platform/data · VERSION 같음
kubectl -n argocd get applications -o 'custom-columns=N:.metadata.name,S:.status.sync.status,H:.status.health.status'
#   전부 Synced Healthy — 재조정에 수 분(T048 재부팅 실측: 전부 Healthy 78초 · 전부 재조정 6분 9초)
```

- 노드 B agent 판이 서버보다 **높으면**(업그레이드 롤백에서 노드 B도 올라가 있던 경우) kubelet이 API 서버보다 새 판이 되어 버전 차이 정책을 어긴다 → 노드 B에도 같은 판을 핀 재설치한다: 1단계 블록에서 `INSTALL_K3S_EXEC=agent`(노드 B · `ssh ssh-b`) → `sudo systemctl restart k3s-agent`. `k3s-agent.sh`도 다른 판이면 중단하므로 같은 이유로 설치 스크립트를 직접 쓴다(라이브 미실측 — VD-R1).
- 노드 B가 NotReady로 남으면 `ssh ssh-b "sudo systemctl status k3s-agent --no-pager; sudo journalctl -u k3s-agent --since -10min --no-pager | tail -n 40"`부터 본다. 같은 이름 재조인 거부(`Node password rejected`)는 restore-drill §10 VD-14.

### 비가역 변경 표

revert PR로 되돌아가지 않는 변경이다. 이 표의 변경을 일으키는 PR은 머지 전에 스냅샷 3종을 확인하고(위 「전제」), **직전 수동 백업**(CNPG 수동 Backup — restore-drill §1-4 · `platform-backup.sh` 수동 실행)을 만든다. RTO는 SP-3 복원 실연(SC-011) 전이라 미실측이다.

| 변경 | 되돌릴 수 없는 이유 | 복구 경로 | RPO | RTO |
|---|---|---|---|---|
| CNPG 오퍼레이터 다운그레이드 | 새 오퍼레이터가 CRD · Cluster 상태 · 관리 객체를 새 스키마로 바꾼다 — 옛 오퍼레이터가 읽는다는 보장이 없다 | 오퍼레이터는 되돌리지 않고 고친 판으로 올린다(fix-forward). 데이터가 상했으면 [restore-drill.md](restore-drill.md) §3 전체 PITR(변경 직전 수동 Backup 지점) | ≤ 5분(WAL) · 직전 수동 Backup 지점이면 0 | 미실측(전체 PITR — SP-3) |
| Strimzi 오퍼레이터 다운그레이드 | CRD 저장 버전 · Kafka 리소스 변환이 앞으로만 간다 | fix-forward. 브로커 데이터가 상했으면 클러스터 재생성 → 남은 pending 행은 relay가 새 클러스터로 발행(dead 행은 `outbox_requeue`로 되돌린다) → 잃은 이벤트는 소비자가 재색인 · 재투영으로 보정한다(원천은 각 pod DB — [contracts/events.md](../../specs/003-platform-foundation/contracts/events.md) 「보존 7일」) | 발행돼 토픽에만 있던 이벤트 전부(최대 보존 7일 분)와 소비 오프셋을 잃는다 — outbox는 발행 성공 행을 DELETE하므로([data-model §4](../../specs/003-platform-foundation/data-model.md#4-outboxevent--소유-각-pod-자기-db-outbox-등급-b)) 남는 것은 pending · dead 행뿐이다 | 미실측 |
| Kafka `metadataVersion` 올림 | KRaft `metadata.version`은 내리는 경로가 없다고 본다(판마다 다르다 — 올리기 전에 그 판의 업그레이드 문서로 확인) | 브로커 판을 그 `metadataVersion`을 지원하는 판 이상으로 유지. 되돌려야 하면 클러스터 재생성 — 그 뒤는 위 Strimzi 행과 같다(pending 행 자동 발행 · 잃은 이벤트는 소비자 재색인 · 재투영) | 위 Strimzi 행과 같다 — 토픽에만 있던 이벤트(최대 보존 7일 분)와 소비 오프셋을 잃고, outbox에는 pending · dead 행만 남는다 | 미실측 |
| PG major 업그레이드 | 새 major의 데이터 디렉터리는 옛 major가 읽지 못한다 | 업그레이드 직전 수동 Backup → 옛 major 이미지로 새 Cluster PITR(restore-drill §3 경로 · 새 세대 serverName) | 직전 수동 Backup 지점(≈ 0) · 그 뒤 쓰기는 잃는다 | 미실측 |
| Authentik 스키마(업그레이드 마이그레이션) | Authentik은 다운그레이드를 지원하지 않는다(업그레이드가 스키마를 앞으로 옮긴다) | 공유 DB `authentik` 단일 DB 복구([restore-drill.md](restore-drill.md) §4 — 업그레이드 직전 Backup 시점) + 옛 차트로 gitops revert | 직전 수동 Backup 지점 | 미실측 |
| Django contract 단계(expand/contract의 contract) | 컬럼 · 테이블 삭제는 데이터를 지운다 — 역방향 마이그레이션이 데이터를 되살리지 못한다 | 그 pod DB 단일 DB 복구(restore-drill §4) + 이전 이미지로 gitops revert | 직전 수동 Backup 지점 · 그 뒤 쓰기는 잃는다 | 미실측 |

- 이 표를 바꾸는 PR(행 추가 · 복구 경로 변경)도 같은 체크박스를 채운다(plan §Observability & Rollback 「롤백」).

### 운영자 몫 — 구 자원 정리(T106 나머지 · 나중)

- **구 부트 볼륨 2개 삭제 확인은 운영자 작업이다**(이 문서 작성 시점에는 실행하지 않았다). T013 · T014 재이미지가 남긴 구 부트 볼륨이 지워졌는지를 운영자가 OCI 콘솔(또는 운영자 프로파일 `oci bv boot-volume list`)로 확인하고 결과(날짜 · 남은 수 0)를 [bootstrap.md](bootstrap.md) §5에 적는다. 남아 있으면 detached · `AVAILABLE` 확인 → 정지점 → 삭제 순서(`infra/oci/instances.tf` 머리 주석 7단계 꼴)이며 되돌릴 수 없다.
- **Object Storage 임시 자료 정리도 운영자 작업이다**(나중). 버킷별로 목록(`svc-verify` 조회) → 지울 객체 목록을 사용자에게 보여 확인 → 운영자 자격으로 삭제 순서다. 백업 접두(`joshuatech-backup`의 CNPG 경로 · `joshuatech-backup-platform`의 `k3s/` · `vault/`)와 상태 버킷(`joshuatech-tfstate`)은 정리 대상이 아니다 — lifecycle이 관리한다.

## 검증

| 경로 | 판정 | 누가 |
|---|---|---|
| 앱 · 플랫폼 revert | `kubectl -n argocd get applications`에서 대상 Synced Healthy · 앱 `/ready` 200 | agent-view |
| 웹 | `wrangler deployments list`의 현재 버전 = 고른 버전 · `curl.exe -sI https://joshuatech.dev/ko` 200 | 운영자 |
| K3s | [restore-drill.md](restore-drill.md) §7 「K3s」 K1–K4(두 노드 Ready · 같은 버전 · Argo · Vault · ESO · CNPG) + `cluster.tests.ps1` 기준선 + K5 = 평문 소거(K1–K4 통과 뒤 — 「되돌리기」 끝) | agent-view · 운영자 |
| Vault | restore-drill §7 V1–V4 | agent-view · 운영자 |
| DB | restore-drill §7 P1–P11(전체) · S1–S6(단일) | agent-view · 운영자 |
| 인프라 | `tofu plan` → `No changes` · destroy 0 | 운영자 |
| DNS | `Resolve-DnsName joshuatech.dev` · 대상 레코드가 기대 값(Cloudflare 프록시) | 누구나 |

기록 표(실행마다 한 행 — 값 · 토큰 0):

| 날짜 | 경로 | 수행자 | 다운타임(K3s) | 결과 | 증거 경로 |
|---|---|---|---|---|---|
| — | (첫 기록 대기) | — | — | — | — |

## 되돌리기

- **revert의 되돌리기**: revert 커밋을 다시 revert하는 PR.
- **K3s 롤백의 되돌리기**: 「전제(K3s)」에서 올린 지금 상태 번들(없으면 그다음 최신)로 K3s 롤백을 **같은 순서**로 다시 한다(1단계 버전 = 그 번들 시점 · 「번들 · 토큰 짝」도 그 번들 기준으로 노드 A · 노드 B 둘 다 다시 맞춘다). `--cluster-reset` 금지는 그대로다. disabled 라벨은 그대로 두거나 제거한다(제거하면 다음 창에 SUC가 채널 판으로 올린다).
- **Vault · DB**: vault-unseal §7 4단계의 `vault-pre-restore.snap` · restore-drill §4-3 pre-restore dump — 각 런북의 되돌리기 절.
- **평문 소거**(K3s — 검증 K1–K4 통과 뒤 · 별도 블록 · 이것이 K5다): [restore-drill.md](restore-drill.md) §6 ⑩ 블록 그대로(워크스테이션 TEMP의 그 백업 쌍 파일 전부 + 노드 A `/root/k3s-<ts>.tar` `shred`). 되돌리기 재료가 먼저 지워지지 않도록 검증 전에는 실행하지 않는다.
- VD(라이브 미실측 — 첫 실행 때 닫는다): **VD-R1** 같은 노드 다운그레이드의 설치 스크립트 직접 실행(`SKIP_START` · 실행 중 바이너리 교체 · agent 쪽) · **VD-R2** `wrangler rollback`의 보관 범위와 바인딩 · Secrets 변경 버전 사이 동작 · **VD-R3** 4단계 뒤 `server/tls/`에 남는 새 판 파일의 영향 · **VD-R4** 새 디스크 노드 A — fresh install이 만든 `agent/` 인증서와 복원한 `server/tls` CA의 불일치(agent 재등록 필요 여부 — restore-drill §10 VD-15에서 넘겨받음) · **VD-R5** 회전 전 번들로 롤백할 때 새 토큰을 가진 노드 B agent의 재접속 · 재기동(거부되는지 — 「전제(K3s)」 번들 · 토큰 짝은 그때까지 노드 B `token-file`을 옛 토큰으로 되돌리는 쪽을 기본으로 둔다).

## 관련 문서

| 문서 | 내용 |
|---|---|
| [restore-drill.md](restore-drill.md) | §3 전체 PITR · §4 단일 DB · §5-1 복호화 입구 · §6 K3s 번들 블록(①–⑩) · §7 검증 체크리스트 |
| [vault-unseal.md](vault-unseal.md) | §6 KMS 키 삭제 = 복구 불능 · §7 Raft 스냅샷 복원 |
| [bootstrap.md](bootstrap.md) | §2 host-prep · §3 T035 설치 · §5 v1 삭제 기록 · §6 업그레이드 창 · 롤백 불가 · 실패 시 · §7 K3s 번들 복원(포인터) |
| [incident-response.md](incident-response.md) | 알림 → 첫 대응 · `UpgradeJobFailed` |
| [contracts/gitops-repo.md](../../specs/003-platform-foundation/contracts/gitops-repo.md) | 삭제 보호 · PR 템플릿 스냅샷 3종 체크박스 |
| `infra/bootstrap/platform-backup.sh` · `k3s-server.sh` · `k3s-agent.sh` | 번들 레이아웃 · 버전 핀 설치(다른 판이면 중단) |
