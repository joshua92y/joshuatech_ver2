# T080 설계: platform-gitops `platform/authentik/` — Authentik 2026.8.7(G1 = Ingress 없는 내부 배포 · bootstrap · 보존 설정 → G2 = `auth.joshuatech.dev` 공개) · gitops 검사 15 AK · Vault 시드 블록 → T078 라이브 줄 `6/12/4` → (G2 뒤) `11/7/4`

- **상태**
  - **확정 2026-12-03 — 사용자 확인 U-1 (나) · 명시 확인 일곱 모두 확인 · 마지막 검증(r3) 막음 0.** r3를 마지막 검증(검증 A approve · 검증 B 진행 — 둘 다 막음 0)과 컨트롤러 판정 P-50–P-52대로 고쳤다(구조 변경 0 — 검사 15.3에 주 컨테이너 `lifecycle` 0 · 프로브 셋의 처리기 꼴 정확(`AK_PROBES`)을, 15.4 ⑧에 ExternalSecret `spec.target` 키 정확 · `creationPolicy` `Owner`를 더해 계약 「(T080)」 줄 ③ · ④에 한 마디씩 넣었고(사례 넷), hna:45 ④의 Traefik에 추론 표기를 달고, D4-6 · §4-3 T081 행을 고치고, 마지막 검증의 나머지 작은 항목을 §5-4 빌더 인계 표로 옮겼다). 판정 반영은 r0 → r1(부록 B) · r1 → r2(부록 C) · r2 → r3(부록 D) · r3 → 확정(부록 E)이다. 계약 선적용(§4-2 ① ② ③ ④ ⑥ — 독립 대조 어긋남 0) · 확정 대조(고칠 것 0)를 마쳤고, 이 확정본 · 계약 선적용 · build-notes 「## T080」 머리가 커밋 ①이다(§0-5 표는 이미 답을 받았다). 다음 단계: 빌드(D8 · D13 — B1 gitops PR-A ∥ B2 블록 · 하네스 → 커밋 ②).
  - 「결정됨」은 §0-1(사용자 결정 Q1–Q10 · 브리프 C1–C14 · 이어받은 것)이다. 이 확정본이 정한 것은 §0-3 컨트롤러 결정 C-1–C-28이다(r1 · r2 · r3 · 확정에서 바뀐 행은 「(r1 — P-n)」 · 「(r2 — P-n)」 · 「(r3 — P-n)」 · 「(확정 — P-n)」 표지).
  - **새 사용자 질문은 하나**(U-1 — §0-2)였고 답을 받았다((나) — 2026-12-03 · 권고). 조건부 U-2–U-4는 그 상황이 생길 때만 여쭌다. 판정이 고른 확인 항목(뜻 변경 · 받아들인 범위 확대 · 문면과의 편차)은 새 질문이 아니라 §0-5 「명시 확인」 행으로 받았다(일곱 모두 확인 — P-4 · P-25). 그 밖의 질문은 이미 예정된 재질문(Q1 후속 · Q2 재질문 조건 · Q6 측정 뒤)이다(§5-3).
  - 경과
    1. 사전 조사 워크플로 `wf_9e98880d-247`(2026-12-03 — R1 정본 · GitOps 관례 / R2 Authentik 2026.8 스택 / R3 보안 · 운영 · 선행 의존 → 반박 검증 3 → 종합 1) → 브리프 `.superpowers/t080/research/brief.md`
    2. 조사 중 라이브 확인 0건(agent-view 401 × 6) → 운영자 창(agent-view 8h 재발급) → 컨트롤러 읽기 확인 · T078 라이브 빨강 = t077 §1-2 기대(`6 passed, 12 failed, 4 skipped`) · 짝 하네스 `475 passed, 0 failed` × 2 → T078 tick(커밋 `e59e3f5` · 92/119 — bn 「## T078 라이브 관찰 · tick」)
    3. 사용자 결정(2026-12-03 — 한 번에 하나씩): Q1 · Q2 · Q4 · Q7 · Q6 + 묶음(Q5 · Q8 · Q9 · Q10 · C1–C14) → 정본 `.superpowers/t080/decisions-controller.md`
    4. 초안 r0(1,203줄 · sha256 `bd90202b…`) — 렌더 탐침(kustomize 5.8.1 `--enable-helm` · helm 4.3.0) · 외부 재확인(2026-12-03T05:40Z) → 증거 `.superpowers/t080/evidence/r0/`
    5. 비판 A(계약 · 정합 · 결정 반영 — approve_with_fixes · HIGH 0 · MEDIUM 7 · LOW 14 · NIT 2묶음) · 비판 B(보안 · GitOps 검사 · 공급망 · 라이브 실행 가능성 — 조건부 진행 · 높음 1 · 중 8 · 낮음 7) → `.superpowers/t080/reviews/critique-A-r0.md` · `critique-B-r0.md`
    6. 컨트롤러 판정 P-1–P-14(설계 워크플로 `wf_6b07ead7-3c9` · 구조 변경 0) → 결정 정본 「설계 r0 비판 처리」
    7. 초안 r1(1,462줄 · sha256 `db27ce56…5d62`) — 판정 열넷을 모두 반영(대응표 = 부록 B) · 렌더 재확인(r1 values · 머리 주석으로 G1 · G2를 다시 렌더 — r0 렌더와 바이트까지 같다 · 변이 아홉 · gitleaks 픽스처 탐침) → 증거 `.superpowers/t080/evidence/r1/`
    8. 설계 r1 워크플로 `wf_7ff2a823-65f`의 검증 A(판정 반영 · 계약 정합 — approve_with_fixes · MEDIUM 1 · LOW 6 · NIT 1묶음(9)) · 검증 B(보안 · 15 AK · 블록 · 렌더 재탐침 — 조건부 진행 · 필수 넷 VB-1–VB-4 · 권고 · NIT 12 · 판정식을 평가기로 옮겨 변이 36 · 15.11 사례 12를 돌림) → `.superpowers/t080/reviews/verify-A-r1.md` · `verify-B-r1.md`
    9. 컨트롤러 판정 P-15–P-37(구조 변경 0) → 결정 정본 「설계 r1 검증 처리」
    10. 초안 r2(1,579줄 · sha256 `de51ef7a…11fe`) — 판정 스물셋을 모두 반영(대응표 = 부록 C) · 렌더 재확인(D4-2 머리 주석만 바뀜 — G1 · G2 렌더가 r0 · r1과 바이트까지 같다) · 새 사례 변이 열넷 + 15.11 셋 렌더(모두 exit 0) · r2 판정식을 평가기로 옮겨 기본 렌더 · 변이 50 · 15.11 사례 15를 돌림 · vsh 사본 자리 실측 → 증거 `.superpowers/t080/evidence/r2/`
    11. 설계 r2 워크플로 `wf_732c8df6-c97`의 검증 A(판정 반영 · 회귀 · 계약 정합 — approve_with_fixes · HIGH 0 · MEDIUM 0 · LOW 5 · NIT 1묶음(8)) · 검증 B(보안 · 15 AK 평가기 재실행 · 블록 안전 — 조건부 진행 · 필수 둘 VB2-1 · VB2-2 · 권고 넷 · 정보 셋 · 95건 가운데 어긋남 9는 모두 새 탐침 D) → `.superpowers/t080/reviews/verify-A-r2.md` · `verify-B-r2.md`
    12. 컨트롤러 판정 P-38–P-49(구조 변경 0 · 수렴 규칙 — r3 검증이 마지막 회차) → 결정 정본 「설계 r2 검증 처리」
    13. 초안 r3(1,688줄 · sha256 `059b1cae…d985`) — 판정 열둘을 모두 반영(대응표 = 부록 D) · 렌더 재확인(D4-2 · D4-4 머리 주석만 바뀜 — G1 · G2 렌더가 r0–r2와 바이트까지 같다) · r3 새 사례 변이 일곱 렌더(모두 exit 0) · 검증 B 새 탐침 아홉의 렌더 사본 · r3 판정식(D5-2 문면)을 평가기로 옮겨 기본 · 단계 바꿈 · r2 변이 전부(r3 트리로 다시 렌더 — 바이트 같음) · r3 새 사례 · 새 탐침 · 15.11을 돌림(90건 · 어긋남 0 — 부록 D 끝) · 사본 준비 규칙 모의(10/10) → 증거 `.superpowers/t080/evidence/r3/`
    14. 설계 r3 워크플로 `wf_4001c3d3-75c`의 마지막 검증 — 검증 A(판정 반영 · 회귀 · 계약 정합 — approve · 막음 0 · 빌더 인계 7(LOW 2 · NIT 5)) · 검증 B(보안 · 15 AK 평가기 재실행 · 블록 안전 — 진행 · 막음 0 · 131건 가운데 어긋남 4는 모두 새 탐침 D3(막지 않음) · 빌더 인계 11) → `.superpowers/t080/reviews/verify-A-r3.md` · `verify-B-r3.md`. 같은 때 사용자 확인(U-1 = (나) · 「명시 확인」 일곱 모두 확인 — 확인한 문구는 r3 꼴) → 결정 정본 「설계 확정 사용자 확인」
    15. 컨트롤러 판정 P-50–P-52(구조 변경 0 · 계약 ③ · ④ 문장이 바뀌므로 커밋 ① 전에 닫는다) → 결정 정본 「설계 r3 검증 처리」
    16. 확정(이 문서) — 판정 셋을 모두 반영(대응표 = 부록 E) · D4는 r3 그대로(렌더 = r0–r3와 바이트 같음 — 확정 트리로 다시 렌더해 확인) · 새 사례 변이 넷 렌더(모두 exit 0 — 검증 B 새 탐침 D3 넷과 바이트 같음) · 확정 판정식(D5-2 문면)을 평가기로 옮겨 r3의 90건 + 새 사례 넷을 돌림(94건 · 어긋남 0 · 앞 90건은 판정 · FAIL 줄까지 r3 평가와 같다 — 부록 E 끝) → 증거 `.superpowers/t080/evidence/final/`
  - 과제가 닫힌 뒤에는 고치지 않는다(`.claude/rules/specs.md` design 규칙). 달라진 점은 끝 「정정 노트」에 덧붙인다.
- **입력**
  - 브리프. 인용은 〔브리프 §4-3〕 · 〔브리프 Q4〕 · 〔브리프 C5〕 · 〔브리프 D-7〕 · 〔브리프 O-7〕 꼴이다.
  - 조사 원문 `.superpowers/t080/research/R{1,2,3}-report.md` · 반박 검증 `R{1,2,3}-verify.md`. 인용은 〔R2 §3〕 · 〔R1v M4〕 꼴이다. 반박된 주장은 쓰지 않는다.
  - 결정 정본 `.superpowers/t080/decisions-controller.md`(「사용자 결정」 표 · 「설계 r0 비판 처리」 판정 P-1–P-14 · 「설계 r1 검증 처리」 판정 P-15–P-37 · 「설계 r2 검증 처리」 판정 P-38–P-49와 수렴 규칙 · 「설계 확정 사용자 확인」(U-1 · 명시 확인 일곱) · 「설계 r3 검증 처리」 판정 P-50–P-52). 이 문서와 다르면 결정 문서를 따른다.
  - 비판 `.superpowers/t080/reviews/critique-A-r0.md` · `critique-B-r0.md`. 인용은 〔A-3〕 · 〔B-1〕 꼴이다. 판정이 「받음」인 지적은 그 「고칠 방향」을 따르고, 판정 문장이 다르면 판정을 따랐다.
  - 검증 `.superpowers/t080/reviews/verify-A-r1.md` · `verify-B-r1.md`. 인용은 〔VA-1〕 · 〔VB-2〕 꼴이다. 판정이 「받음」인 지적은 그 「고칠 방향」을 따르고, 판정 문장이 다르면 판정을 따랐다(P-20 꺼내기는 따로 부르는 블록 · P-21 방향어만 · P-25 #17 명시 확인 · P-26 VB-15는 넣지 않음).
  - 검증 `.superpowers/t080/reviews/verify-A-r2.md` · `verify-B-r2.md`. 인용은 〔VA2-1〕 · 〔VB2-2〕 꼴이다. 판정이 「받음」인 지적은 그 「고칠 방향」을 따르고, 판정 문장이 다르면 판정을 따랐다(P-38 hna:25는 :45로 넘기는 꼴 · P-41 판을 바꾸지 않는 키 변경은 계약 ④에 키 이름 먼저 · P-46 점검 반응은 모든 토큰 블록에서 STOP · P-48 `AK_MOUNTS`는 계약 사본). 검증 B r2의 평가기 · 변이 트리(새 탐침 D 아홉 포함)는 세션 스크래치에 있었고, 새 탐침의 렌더 사본은 증거 r3로 옮겼다.
  - 검증(마지막 회차) `.superpowers/t080/reviews/verify-A-r3.md` · `verify-B-r3.md` — 둘 다 막음 0. 인용은 〔VA3-1〕 · 〔VB3-2〕 꼴이다. 판정이 받은 지적은 판정 문장대로 반영했고(P-50 = VA3-1 · VB3-2 · P-51 = VB3-1 (가) · P-52 = VA3-2 대안 · VA3-3 · VB3-3), 나머지(VA3-4–VA3-7 · VB3-4–VB3-11)는 §5-4 빌더 인계 표로 옮겼다(P-52).
  - 증거 `.superpowers/t080/evidence/r0/`(저장소 안 · gitignore) — r0 탐침(`g1-render.yaml` · `g2-render.yaml` · 변이 n1–n5 `variants/` · `summary.txt`). r1에서도 그대로 근거로 쓴다.
  - 증거 `.superpowers/t080/evidence/r1/`(저장소 안 · gitignore)
    - `summary.txt` · `SHA256SUMS` — r1 탐침 · 변이 · gitleaks 요약과 파일 해시
    - `probe-g1/platform/authentik/*` — D4-1 · D4-2 · D4-3과 **글자 그대로 같은** 파일(머리 주석까지 — 렌더한 그 파일 · r2에서 D4-2 머리 주석이 바뀌어 D4-2의 사본은 증거 r2가 정본이다)
    - `probe-g2/platform/authentik/*` — 위 셋 + D4-4 + G2 kustomization(D4-1 + `resources` 한 줄)
    - `g1-render.yaml`(sha256 `c9b07999…0ab4`) · `g2-render.yaml`(`99d800a8…e1ac`) — r0 렌더와 바이트까지 같다
    - `variants/` — 변이 va–vi 아홉 + base(values · 렌더 — D4-6 · D5-4 사례 근거)
    - `gitleaks/` — 렌더 사본 픽스처의 `checksum/secret` 탐침(D5-4 값 규율)
  - 증거 `.superpowers/t080/evidence/r2/`(저장소 안 · gitignore)
    - `summary.txt` · `SHA256SUMS` — r2 탐침 · 새 변이 · 평가 · 사본 자리 실측 요약과 파일 해시
    - `probe-g1/platform/authentik/*` · `probe-g2/platform/authentik/*` — D4-1–D4-4(r2)와 글자 그대로 같은 파일(D4-1 · D4-3 · D4-4 · G2 kustomization은 r1 증거와 바이트 같다 · D4-2는 머리 주석만 다르다)
    - `g1-render.yaml` · `g2-render.yaml` — r0 · r1 렌더와 바이트까지 같다
    - `variants/` — r2 새 사례의 변이 입력(values를 고친 kustomization · 추가 파일 · 패치)과 렌더 — 모두 exit 0(차트 · kustomize가 막지 않는다)
    - `eval/` — r2 판정식(D5-2 문면)을 옮긴 평가기 둘 · 실행 스크립트 · 출력(`eval-r2.log` — 기본 렌더 셋 PASS · 단계 바꿈 셋과 변이 50 모두 잡힘 · 15.11 사례 15가 기대대로)
    - `copyguard.txt` — vsh 사본 자리 실측(C-9)
  - 증거 `.superpowers/t080/evidence/r3/`(저장소 안 · gitignore — r3 · D4 사본의 정본)
    - `summary.txt` · `SHA256SUMS`(53) — r3 탐침 · 새 변이 · 평가 요약과 파일 해시
    - `probe-g1/platform/authentik/*` · `probe-g2/platform/authentik/*` — D4-1–D4-4(r3)와 글자 그대로 같은 파일(D4-1 · D4-3 · G2 kustomization은 r2 증거와 바이트 같다 · D4-2 · D4-4는 머리 주석만 다르다)
    - `g1-render.yaml` · `g2-render.yaml` — r0–r2 렌더와 바이트까지 같다
    - `variants/` — r3 새 사례의 변이 입력과 렌더(모두 exit 0) · `vb2/` — 검증 B r2 새 탐침 아홉(`b2-*`)의 렌더 사본(검증 B가 r2 트리로 렌더한 것 — r3 트리와는 주석만 다르고, 그 가운데 여섯은 r3 새 변이와 바이트까지 같다 · `render-compare.txt`)
    - `eval/` — r3 판정식(D5-2 문면)을 옮긴 평가기(`ak-eval-r3.mjs` — r2 평가기 사본을 고침) · 15.11 평가기(r2 그대로 — 15.11 문면 불변) · 변이 · 평가 실행 스크립트(`run-variants-r3.sh` · `run-eval-r3.sh`) · 출력(`eval-r3.log` · `variants-r3.log`) · 사본 준비 규칙 모의(`copyprep-sim.mjs` · `.log` — P-42)
    - `render-compare.txt` — r3 트리로 다시 만든 렌더의 sha256과 검증 B r2 · 증거 r2 렌더 대조
  - 증거 `.superpowers/t080/evidence/final/`(저장소 안 · gitignore — 확정 평가 · D4 사본의 정본은 그대로 증거 r3)
    - `summary.txt` · `SHA256SUMS` — 확정 렌더 · 새 변이 · 평가 요약과 파일 해시
    - `variants/` — 확정 새 사례 넷의 변이 입력(바뀐 파일)과 렌더(yaml · json — 모두 exit 0)
    - `eval/` — 확정 판정식(D5-2 문면)을 옮긴 평가기(`ak-eval-final.mjs` — r3 평가기 사본을 고침) · 15.11 평가기(r2 그대로) · 변이 · 평가 실행 스크립트(`run-variants-final.sh` · `run-eval-final.sh`) · 출력(`variants-final.log` · `eval-final.log`) · 새 문면의 읽기 확인(`readings-final.mjs` · `.log` — 사례 밖)
    - `chart/` — 차트 tgz 사본(sha256 = 기록값 `6308b057…97bf` — 확정 렌더는 이것을 새 디렉터리에 풀어 썼다 · 네트워크 0)
    - `checks/` — 이 문서의 위생(바이트 · 펜스 · 표 칸 · 경로 · IP · 비밀 꼴) · D5-4 사례 수 · §5-4 빌더 인계 글 대조 스크립트와 출력
  - 선례: `design/t075-design.md`(GitOps PR · 운영자 블록 · 라이브 절차 — 「t075:줄」) · `design/t076-design.md` · `design/t075-blocks/`(블록 원문 — 특히 `w2-kv-seed.ps1` · 판정 블록 `o6-pre-…`) · `design/t077-design.md` §1-2(T078 기대) · `design/t092-design.md`(꼴)
- **기준**
  - 모노레포 HEAD `e59e3f5`(브랜치 `003-platform-foundation` · push는 `e623633`까지). 저장소 줄 번호는 HEAD 실물이다.
  - gitops `origin/main` `cb3ba13`(fetch만 — r1 · r2 · r3 작성 때 다시 fetch해 같음을 확인 · 확정 작성은 fetch 0 — 로컬 `origin/main` 참조가 `cb3ba13`임만 읽었다 · 공유 클론의 로컬 main `87d223d`은 7커밋 뒤다 · 기준은 늘 `origin/main`). 인용은 「gitops `<경로>`:줄」 꼴이다.
  - 차트 `authentik` 2026.8.7 — tgz sha256 `6308b057c0c9a3e1b57d38eb42825bb2ce667c4e4d4caf3ee880f6ca0ecc97bf`(새 빈 디렉터리로 다시 받아 index와 대조 — 실측 · 비판 B가 다시 받아 같음).
  - 이미지 `ghcr.io/goauthentik/server:2026.8.7` 인덱스 digest `sha256:1675a017c46ba7f4f15333aeafeeb64538c581673bcbcd36af872cdf7de4e7f7`(2026-12-03T05:40Z 재조회 — 조사 값과 같다).
  - 외부 재확인(2026-12-03T05:40Z — 1차 출처 · 익명 GET · 일반 UA)
    - Authentik 안정 최신 = `version/2026.8.7`(2026-11-25T18:44:08Z) · `2026.11.0-rc3` pre-release(11-29) — https://api.github.com/repos/goauthentik/authentik/releases
    - 보안 공지 최신 공개 = 2026-11-25(그 뒤 0) — https://api.github.com/repos/goauthentik/authentik/security-advisories
    - 차트 index 최신 = 2026.8.7(created 2026-11-25T18:58:50Z) — https://charts.goauthentik.io/index.yaml
    - K3s `v1.36.7+k3s1` = pre-release(2026-12-02T20:29:44Z) — https://api.github.com/repos/k3s-io/k3s/releases · 채널 v1.36 → `v1.36.6+k3s1`(https://update.k3s.io/v1-release/channels/v1.36 의 302)
    - (비판 B 재조회 2026-12-03 06:00Z 무렵) 이미지 인덱스 digest의 attestation 1건 — predicateType `https://slsa.dev/provenance/v1` · subject `ghcr.io/goauthentik/server@1675a017…` · 빌드 워크플로 `goauthentik/authentik` `.github/workflows/release-publish.yml` @ `refs/tags/version/2026.8.7`(https://api.github.com/repos/goauthentik/authentik/attestations/sha256:1675a017c46ba7f4f15333aeafeeb64538c581673bcbcd36af872cdf7de4e7f7) · 차트 tgz `.prov` 404 · 차트 tgz attestation 404(https://api.github.com/repos/goauthentik/helm/attestations/sha256:6308b057c0c9a3e1b57d38eb42825bb2ce667c4e4d4caf3ee880f6ca0ecc97bf)
    - (검증 B 원문 대조 2026-12-03 — r2 반영) 그 attestation 인증서 확장 .11 = `github-hosted` · .14(source ref) = `refs/tags/version/2026.8.7` · gh 2.93.0(cli/cli v2.93.0 `pkg/cmd/attestation/verify/verify.go`:250 `--deny-self-hosted-runners` · :254 `--signer-workflow` · :255 상호 배타 넷(`--cert-identity` · `--cert-identity-regex` · `--signer-repo` · `--signer-workflow` — `--repo`와는 함께 쓴다) · :258 `--source-ref`) · DRF 3.18.3(ak `uv.lock`:1412–1413) `rest_framework/views.py`:458–466(첫 인증기에 `authenticate_header`가 없으면 401을 403으로 바꾼다)
    - (검증 B r2 원문 대조 2026-12-03 — r3 반영) ESO 2.10.0 `providers/v1/vault/client_get.go`:163–189(`getSecretValue` — property가 비면 kv 비밀 전체를 JSON으로 돌려주고(:171–173), property가 키 이름이 아니면 gjson 식으로 읽는다(:183–188)) · Argo CD 상류 `install.yaml`(gitops `bootstrap/argocd/kustomization.yaml`:56이 커밋 `e258ee23…`로 핀 — ClusterRole `argocd-application-controller` = apiGroups · resources · verbs 모두 `*` + nonResourceURLs `*` · ClusterRole `argocd-server` = apiGroups · resources `*`에 get · delete · patch — gitops 패치는 applicationset · dex · NP뿐) · 상류 traefik-helm-chart `templates/rbac/clusterrole.yaml`(`rbac.enabled && !rbac.namespaced`면 core `secrets` get · list · watch — K3s 묶음 판의 실제 ClusterRole은 agent-view 권한 밖이라 미확인 · VD-T080-rbac) · Microsoft Learn(Policy CSP Experience `AllowClipboardHistory` · Privacy `AllowCrossDeviceClipboard` — 둘 다 `HKLM\Software\Policies\Microsoft\Windows\System` · 기본 1 = 허용 · 클립보드 형식 「Cloud Clipboard and Clipboard History Formats」 `ExcludeClipboardContentFromMonitorProcessing` · `CanIncludeInClipboardHistory` · `CanUploadToCloudClipboard` · about_Try_Catch_Finally 7.6 「A `finally` block runs even if you use CTRL+C to stop the script.」)
  - r1 · r2 · r3 · 확정 렌더(2026-12-03): kustomize 5.8.1 `--enable-helm` · helm 4.3.0(CI 핀과 같은 판 — vyml:306–315) · 차트는 sha256을 대조한 tgz를 풀어 `charts/authentik-2026.8.7/authentik/`에 미리 두었다(네트워크 0).
  - 라이브(2026-12-03 운영자 창 — bn:6113–6117 · Secret 값 0)
    - 와일드카드 인증서 rev 3 · notAfter 2027-02-06 · Traefik 3.7.15 · K3s v1.36.6
    - 노드 A: 사용 5,597 Mi(43 %) · 요청 메모리 4,182 Mi(32 %) · 한도 합 7,232 Mi · CPU 요청 1,285m(64 %)
    - Application 25 Synced/Healthy(`platform-authentik` 리소스 0) · ns `identity` PSA restricted · CNPG `authentik` DB · 역할 applied · identity ES `pg-main-ca` SecretSynced · ClusterSecretStore 5 Ready · agent-view의 identity Secret 목록 Forbidden(설계대로)
- **표기**
  - 「실측」 = 이 초안 · 조사 · 반박 검증 · 비판 · 운영자 창이 직접 돌리거나 원문을 읽어 확인한 것. 「추론」 = 실측 전 판단 — §3 VD로 넘긴다. 「근거 부족」 = 반박 검증도 판정하지 못한 것.
  - 번호
    - Q-n = 사용자 결정(§0-1) · C1–C14 = 브리프 §6-2의 기본값(사용자 확인 — §0-1)
    - **C-n = 이 설계의 컨트롤러 결정(§0-3)** — 브리프의 C1–C14와 글자가 다르다(하이픈)
    - **P-n = 컨트롤러 판정**(P-1–P-14 = 결정 정본 「설계 r0 비판 처리」 · P-15–P-37 = 「설계 r1 검증 처리」 · P-38–P-49 = 「설계 r2 검증 처리」 · P-50–P-52 = 「설계 r3 검증 처리」 — 위험 번호 R-n과 겹치지 않게 P로 쓴다) · 〔A-n〕 · 〔B-n〕 = r0 비판 지적 · 〔VA-n〕 · 〔VB-n〕 = r1 검증 지적 · 〔VA2-n〕 · 〔VB2-n〕 = r2 검증 지적 · 〔VA3-n〕 · 〔VB3-n〕 = r3(마지막 회차) 검증 지적
    - U-n = 사용자 질문 후보(§0-2) · W-n = 문면 · 앞 설계와의 차이 정정 기록(§0-4) · 〔80-n〕 = report 편차 후보(§1-5)
    - L-n = 라이브 절차 단계(D9) · 「블록 R · W · RV · S0 · S1 · P · V」 = 운영자 · 에이전트 블록(D7 — 정정 기록 W-n과 다르다) · 15.n = gitops 새 검사 15 AK의 하위 번호(D5)
    - 블록 판정 셋 = `WAIT`(과도 상태 — 쓰기 0 · 다시 돈다) · `FAIL`(확정 실패 — 멈추고 보고) · `STOP`(사람 판단 — 보안 · 모호 · 다음 단계 금지) — D7-1
  - 약어
    - 모노레포 `specs/003-platform-foundation/` 아래: tasks · spec · plan · research · dm(data-model.md) · qs(quickstart.md) · gr(contracts/gitops-repo.md) · np(contracts/network-policy.md) · hna(contracts/hostnames-and-access.md) · iaa(contracts/identity-admin-api.md) · bn(design/build-notes.md) · tNNN(design/tNNN-design.md)
    - gitops 쪽: vsh(`tests/validate.sh`) · vts(`tests/validate.tests.sh`) · vyml(`.github/workflows/validate.yml`) · chart(goauthentik/helm `authentik-2026.8.7` `charts/authentik/`) · ak(goauthentik/authentik `version/2026.8.7` 소스)
    - `<관리자 kubeconfig>` = 운영자 비밀번호 관리자에만 있는 admin kubeconfig(에이전트 0 — infra.md:37) · `<port>` = 루프백 포트
- **과제 문면**(tasks.md:216 그대로)
  > 「`platform/authentik/`(ns `identity`, PSA restricted): Application(helm `authentik/authentik` 2026.8.0, `postgresql.enabled false`, `AUTHENTIK_POSTGRESQL__*` = CNPG `authentik` DB(owner 자격은 `kv/platform/db/authentik/owner`, store `vault-platform`) + **`AUTHENTIK_POSTGRESQL__SSLMODE=verify-full`·`AUTHENTIK_POSTGRESQL__SSLROOTCERT=/etc/pg/ca.crt`를 개별 env로**(2026.5부터 폐기된 `CONN_OPTIONS`는 쓰지 않는다 — 기본값이 `verify-ca`이므로 반드시 명시, 주석으로 근거) + `pg-main-ca` Secret 마운트(T056 미러, `ca.crt`만), `AUTHENTIK_SECRET_KEY`·bootstrap 값 ExternalSecret `kv/platform/authentik`, server/worker replicas 1 requests 512Mi, nodeSelector platform, **helm values에 securityContext 4항목 명시**(`runAsNonRoot`·`allowPrivilegeEscalation false`·`capabilities.drop [ALL]`·`seccompProfile RuntimeDefault`), `reloader.stakater.com/auto: "true"`, Ingress `auth.joshuatech.dev`(공개 — **Access 앱 `auth-admin`(T011)이 보호하는 것은 `/if/admin/*` 하나뿐**이고 `/api/v3/*`는 로그인 SPA가 브라우저에서 부르므로 **공개**로 둔다(보상 통제: `platform-admin` WebAuthn·서비스 계정 권한 한정·Reputation·Rate Limiting; 관리 API 접두 보호는 SP-2 검토), `/application/o/*`·`/if/flow/*`·`/if/user/*`·`/.well-known/*` 공개), `blueprints.configMaps` 참조, 이벤트 보존 90일) — Redis/Dragonfly 연결 없음」
- **규약**
  - 시험 먼저(헌법 II): gitops 검사 보강은 자기검사 빨강 → 구현 → 초록이다. 운영자 · 에이전트 블록도 모의 하네스 사례 → 빨강 → 블록이다(D7-9). 라이브 단언은 T078 줄이 기대대로 바뀌는지로 본다(§1).
  - 승인된 spec · plan · tasks 문면은 고치지 않는다(tick만). 차이는 W-n · 〔80-n〕로 적는다.
  - 계약이 정본이다(infra.md:10 「amend them first」). 계약 문장은 그것에 기대는 gitops PR보다 먼저 모노레포에 커밋한다(D3 · C-22).
  - T081(블루프린트 내용 · provider · VD-1 · UD-4 · UD-7c) · T082 · T083 · T084 · T085 · T093 · T116의 일을 끌어오지 않는다(§1-6).
  - 비밀 값 · 실제 자격은 이 설계 · 블록 · 하네스 · 기록 어디에도 싣지 않는다. 블록 · 하네스의 값은 실행 중에 만든 가짜(형식만)다.

## 0. 이어받은 결정 · 열린 결정

### 0-1. 사용자 결정 · 이어받은 결정(바꾸지 않는다)

| 결정 | 내용 | 근거 | 이 설계에서 |
|---|---|---|---|
| **Q1** = UD-13b 관문을 G2로 좁힘 | 설계 · 계약 보정 · PR-A · Vault 시드 · G1(Ingress 없는 내부 배포)은 지금 진행한다. `auth.` Ingress를 여는 G2 머지 직전에 라이브 Traefik ≥ 3.7.18을 다시 판정한다(지금 3.7.15). 12-06까지 v1.36.7이 승격되지 않으면 「다음 창 대기」 vs 「HelmChartConfig 고정」을 다시 여쭌다 | 결정 문서 Q1 · 〔브리프 Q1〕(G1은 Traefik을 지나는 공개 경로를 만들지 않는다) | D10 G2 관문(r1 — 롤아웃 셋 · P-14) · §5-3 ① |
| **Q2** = Authentik 2026.8.7 | 차트 tgz sha256 · 이미지 digest 고정. plan:17 · tasks:216의 2026.8.0은 report 편차다. G1 머지는 14일 숙성이 차는 **2026-12-10 04:00 KST 뒤**다. 머지 전 새 8.x 패치 · GHSA · 2026.11 GA가 나오면 다시 여쭌다 | 결정 문서 Q2 · 〔브리프 §4-1〕(≤ 8.6의 Critical 중 우리에 해당 2 — jw8g · hp5v) | D4-1 · C-13 · W-1 · 〔80-1〕 · §5-3 ② |
| **Q3** = G1 → G2 | G1 = Ingress 없는 배포 · bootstrap · 보존 설정 · 점검 / G2 = `auth.` Ingress. bootstrap 정리는 Q4대로 개발 마무리로 미룬다 | 결정 문서 Q3 | D8 PR-A · PR-B · W-3 · 〔80-7〕 |
| **Q4** = bootstrap 자격은 계약 그대로 | `kv/platform/authentik` = `secret_key` · `bootstrap_password`(평문) · `bootstrap_token`(dm:159 — 계약 보정 0). 정리(토큰 삭제 · akadmin 비밀번호 교체 · bootstrap env · ES 제거 · prune · Vault 키 정리)는 개발 마무리(T116 · `/finish`)로 미룬다. **받아들인 위험**: G2부터 개발 마무리까지 만료 없는 superuser API 토큰이 공개 `/api/v3` 앞에 있다. 완화는 결정과 어긋나지 않는 것만 — 값 출력 0 · Secret 읽기 범위(agent-view는 Secret을 못 읽는다) · 생성은 운영자 블록에서 강한 무작위 | 결정 문서 Q4(사용자가 위험 설명을 듣고 받아들임) | C-1 · C-7(r1 — 블록 RNG · P-3) · D6 · D7 블록 W · C-23 · §5-1 R-1(r1 — 사본 · 수명을 사실대로 · P-5) · §5-2(6단계 복원 주의) · 〔80-5〕 · §0-5 명시 확인 #15 |
| **Q5** = a | 차트 Secret `authentik`에는 비밀 아닌 설정만 둔다. 비밀(secret_key · bootstrap 둘 · DB 비밀번호)은 이름이 다른 ExternalSecret Secret에서 `global.env` secretKeyRef로 넣는다. bootstrap 값은 worker 몫이다 | 결정 문서 Q5 · 〔브리프 Q5〕 | C-1 · C-2 · D4-1 · 15.4 |
| **Q6** = 측정 뒤 결정 | G2 직후 VD-T080-ip(client IP가 Authentik에 어떻게 보이는지 · 위조 · 뭉침)를 재고 엣지 Rate Limiting 확장을 다시 여쭌다. 그 사이(G2 → 결정) 로그인 POST에 엣지 제한 없음 = 받아들인 위험(Q4의 공개 토큰과 겹친다 — report 위험 목록에 함께) | 결정 문서 Q6 · 〔브리프 D-7〕 · security.tf:11–13 | C-25 · C-26(r1 — 갈래별 후속 · P-14) · §3 VD-T080-ip · §5-3 ④ · 위험 R-2 · 〔80-3〕 · 〔80-16〕 |
| **Q7** = G2는 G1 점검 직후 | 조건: 라이브 Traefik ≥ 3.7.18(Q1) · G1 점검 통과(OOBE 닫힘 · 보존 90일 · DB TLS verify-full · K8s 통합 꺼짐) · akadmin 강한 무작위 비밀번호(선택 TOTP) · G2 직후 VD-T080-ip → Q6 · T080 tick → T081 | 결정 문서 Q7 | D10 · C-26 · §1-4 · R-3(r1 — 받아들인 위험 · P-1) · 〔80-14〕 · §4-2 ③ · ④ |
| **Q8** = 다 | requests 512Mi 그대로 · limits server 1Gi · worker 1.5Gi · CPU limit 0 | 결정 문서 Q8 · 〔브리프 §4-6〕(공개 사례 server p95 739Mi · worker 피크 ≈ 0.95–0.99Gi) | D4-1 · 15.12(r1 — 판정 자리 · P-6) · 합격선 5 · VD-T080-mem |
| **Q9** = a | T080이 빈 자리표시 ConfigMap 셋(`ak-bp-core` · `ak-bp-providers` · `ak-bp-events` — 순수 ConfigMap · `.yaml` 키 없음)을 만들고 `blueprints.configMaps`로 참조한다. T081이 같은 이름으로 채운다 | 결정 문서 Q9 · chart `templates/worker/deployment.yaml`:232–236(optional 없음 → CM 부재 = FailedMount) | C-28 · D4-3 · 15.9 |
| **Q10** = a | gitops 검사 보강: 차트 허용 목록 행(계약 먼저) + `HELM_PORT_KEYS` `.server.containerPorts.http 9000` + authentik 렌더 단언(Service http = 9000 · automount false · SA/Role/RoleBinding/ClusterRole/CRB 0 · securityContext 4항목 · 차트 Secret에 SECRET_KEY/PASSWORD/BOOTSTRAP_* 키 0 · image tag = 차트 판 + digest · SSLMODE/SSLROOTCERT · nodeSelector · Reloader 어노테이션 · OUTPOSTS__DISCOVER=false) + render-diff timeout 재계산 | 결정 문서 Q10 · T046 「10 REL」 선례 | D5 · C-8 · C-9 · C-10 |
| C1 K8s 통합 끔 | `serviceAccount.create: false` · `server.serviceAccountName: default` + `server.automountServiceAccountToken: false` · `worker.automountServiceAccountToken: false` · `AUTHENTIK_OUTPOSTS__DISCOVER=false` | 〔브리프 §4-4〕 · 렌더 실측(D4-6 n1 · n2) | D4-1 · 15.2 · 15.6 · 15.13 · VD-T080-k8s |
| C2 포트 · 이름 | `servicePortHttp: 9000` · `releaseName: authentik` · ns identity · includeCRDs false | iaa:17 · np:135 · chart `templates/_common.tpl`:28–29 | D4-1 · C-5 · 15.1 |
| C3 공급망 | 이미지 tag@인덱스 digest + tgz sha256 주석 · bump 체크리스트에 「차트 판 = image tag · digest 재조회 · attestation」 | gr:86 · 〔브리프 §4-2〕 | D4-1 · 15.5 · 15.0(r1 — tgz 기록값 대조 · P-12) · D4-5 README §6 · VD-T080-dig(r1 — 서명 주체 고정 · P-11) |
| C4 ES 자리 | 컴포넌트 디렉터리 · 리소스 wave "0" ES → "1" 워크로드 · 규약 v1 · 5m · Periodic · Owner | gitops `platform/dragonfly/kustomization.yaml` · `platform/cnpg-databases/externalsecrets.yaml` 선례 · gr:113–186 | C-1 · C-3 · D4-2 · 15.11 |
| C5 env | startup analytics 끔 · error reporting false 명시 · Base URL 씨앗 · 신뢰 CIDR 기본 · update check 기본 유지 | 〔브리프 §4-3〕 · ak `lib/default.yml`(8.7 — `web.base_url: ""` · `disable_update_check: false` · `disable_startup_analytics: false` · 실측) | C-2 · D4-1 · np:112 용도 칸(r1 — update check = 외부 443의 새 용도 · P-14) |
| C6 readOnlyRootFilesystem | G1에서 false(넣지 않는다). 시도는 별도 경화로 | 〔브리프 §4-4〕(`/data` · `/dev/shm` 쓰기) | D4-1 · §4-3 T116(후보) |
| C7 프로브 · strategy | 차트 기본. Recreate는 VD-mem 뒤 검토 · `WEB__WORKERS` 2 | 〔브리프 §4-3〕 · 렌더(strategy 줄 없음 = K8s 기본 RollingUpdate 25 %) | D4-1 · VD-T080-boot · VD-T080-mem · C-27 |
| C8 G1 관리 설정 | 보존 90 · Avatars `initials` · Impersonation 끔 | 〔브리프 C8〕 · ak `schema.yml`:53712(`PatchedSettingsRequest` — `event_retention` · `avatars` · `impersonation` · `base_url`) | C-14 블록 S0 · S1 · VD-T080-retention |
| C9 sourceRepos | AppProject `platform`의 `https://charts.goauthentik.io` 줄 삭제는 별도 작은 PR(classify need · 운영자 관문 승인) | gitops `clusters/oci-k3s/projects/platform.yaml`:35 · :37–71(선례 6회) | C-11 PR-C |
| C10 긴급 패치 | README 한 줄(FR-048 창 밖 보안 예외 · 수동 PR) + T116 | 〔R1v M5〕 · spec FR-048 | D4-5 README §6 · §4-3 T116 · 〔80-13〕 |
| C11 T080/T081 경계 | tasks 그대로. D-4 항목은 T081 인계 · UD-4 · UD-7c는 「T081 블루프린트 전」 | tasks:216–217 | §1-6 · W-11 · W-19 |
| C12 문서 정정 | 설계 정정 기록(§0-4) · report 편차(§1-5)로 한다(D-1 · D-3 · D-6 · D-10 · D-11 · 편차 23) | spec · plan · tasks 불변 | §0-4 · §1-5(r1 — D-6 = 〔80-15〕) |
| C13 에이전트 꼴 | port-forward는 `--address 127.0.0.1` · 로그는 정해진 패턴 grep만(줄 원문 0 — 수 · 이벤트 이름만) | T076 함정(localhost = `[::1]`만) | D7 블록 V(r1 — `ip` 모드가 Traefik 로그 분류까지 맡는다 · P-10) · D9 |
| C14 스냅샷 3종 | helmCharts kustomization을 건드리는 PR마다 PR 템플릿 체크(범위 해석은 설계 — C-12) | gr:335 · gitops `.github/pull_request_template.md`:8 | C-12 · §0-5 명시 확인 #9 |
| 이어받은 것 | 운영자 블록 원칙(읽기 판정 블록과 쓰기 블록 분리 · Read-Host 정지점 · 해시 되읽기 · 조건부 메모리 지우기 · 모의 하네스에 과도 상태 · `$env:X='…'; pwsh -File <절대 경로>` 꼴 · 에이전트는 Vault 로그인 0) · GitOps 머지는 운영자(사용자 확인 뒤) · 커밋은 과제 단위 · 컨트롤러가 파일 이름으로 스테이징 · 빌더 opus · 빌더 커밋 0 · run-all은 마감에 1회 · 반복 중 영향 사례만 · 새 편차가 있으면 tick 전 사용자 결정 | t075 D10 · infra.md:39–41 · 메모리 「Operator blocks must gate on human actions」 · 「Targeted test runs」 | D7(r1 — S0 · S1 분리 · P judge 모드 · 과도 상태 · P-9) · D13 |

**질문 기록**(고른 것과 대가 — 되돌릴 때 다시 볼 자료 · 선택지 전문은 〔브리프 §6〕)

| 질문 | 고른 것 | 고르지 않은 것과 그 대가 |
|---|---|---|
| Q1 관문 | G2로 좁힘 | 가 그대로 대기 — 준비 작업도 멈춘다(v1.36.7 pre-release). 다 HelmChartConfig 3.7.19 고정 — 정적 계약 x-10 개정 · 번들 판 이중 관리. 라 3.7.15로 공개 — xv5x(무인증 DoS) · cp28(경로 인가 우회) 수용 |
| Q2 판 | 2026.8.7 | A 2026.8.0 — 해당 Critical 2(우회책 없음). C 2026.11 GA 대기 — breaking 다수 · 첫 배포 지연 |
| Q4 bootstrap | 계약 그대로 · 개발 마무리 정리 | 나 해시 + 별도 경로 + 토큰 없음 — 해시 생성 경로 미확인(VD-T080-hash). 다 평문 별도 경로. 라 bootstrap 없이 OOBE — 문면 이탈 |
| Q5 Secret | a | b `existingSecret` — `authentik.*` 값 전부 무시(혼란). c `file://` — bootstrap에 못 쓴다 |
| Q6 RL | 측정 뒤 | A 지금 표현식 확장 — 측정 전 판단. C SP-2까지 수용 — 보상 통제가 문면뿐 |
| Q7 G2 시점 | G1 점검 직후 | B T081 블루프린트와 함께 — T080 tick이 T081로 넘어간다 |
| Q8 limits | 다 | 가 없음 — 노드 A 압박이 번진다. 나 1Gi 둘 — worker 피크 · `ak shell` OOM |
| Q9 CM | a | b 참조를 T081로 — 문면 편차. c 같은 PR — T080이 T081을 기다린다 |
| Q10 검사 | a | b 행 + 포트 + timeout만 — 9000 누락 · 비밀 유입 · 통합 재활성을 못 잡는다. c 행만 |

- r1: Q4 · Q7을 고른 대가를 사실대로 넓혀 적었다 — Q4는 토큰 사본에 DB 평문 · 백업(≈ 90일) · 정리 이전 시점 복원이 더해지고(R-1 · P-5), Q7은 G2부터 T081까지 서 있는 보상 통제가 Access(`/if/admin/*`)와 강한 akadmin 비밀번호뿐이다(R-3 · P-1). 결정은 그대로이고, 넓어진 범위는 §0-5에서 명시 확인을 받는다.
- r2: Q4의 대가를 한 번 더 넓혀 적었다 — K8s Secret을 읽는 주체에 클러스터 전 Secret 권한 컨트롤러(cert-manager · CNPG operator · barman 플러그인)가, 사본에 플랫폼 백업 버킷(K3s 번들 ≈ 67일 · Vault 스냅샷 ≈ 90일)이 더해진다(R-1 · P-19). Q7의 대가는 질문 때 보인 「기본 흐름 MFA SKIP · `show_matched_user`」보다 넓다 — G2부터 T081까지 hna:45 보상 통제 넷 가운데 셋이 없고 서 있는 것은 Rate Limiting(`/if/flow/*`)뿐이다(R-3 · P-22 · P-25). 결정은 그대로이고, 둘 다 §0-5 명시 확인(#15 · #17)으로 받는다.
- r3: Q7의 대가를 적는 범주어를 하나로 맞췄다 — 위 r1 줄의 꼴(「서 있는 보상 통제 = Access + 강한 akadmin 비밀번호뿐」)을 모두 r2 줄의 꼴(「hna:45 보상 통제 넷 가운데 서 있는 것은 Rate Limiting뿐 · 관리 UI는 Access에, 로그인은 강한 akadmin 비밀번호에 기댄다」)로 바꾸고 hna:25는 :45 문장으로 넘긴다(R-3 · P-38). Q4의 대가에는 K8s Secret을 읽는 주체로 인터넷에 닿는 둘(argocd-server · Traefik)을 더했다(R-1 · P-47). 결정은 그대로이고, 둘 다 §0-5 명시 확인(#13 · #15 · #17)으로 받는다.
- 확정: 위 r3 꼴 문구 그대로 사용자 확인을 받았다(2026-12-03 — U-1 = (나) · §0-5 「명시 확인」 일곱 모두 확인 · 결정 정본 「설계 확정 사용자 확인」). 마지막 검증의 판정 P-50–P-52는 검사 15.3 · 15.4 ⑧과 계약 「(T080)」 줄 ③ · ④, hna:45 ④의 Traefik 추론 표기만 바꾼다 — 결정 Q1–Q10 · C1–C14와 명시 확인 일곱 행의 문구는 그대로다(다시 여쭐 것 0).

### 0-2. 사용자 질문 후보(새로 필요한 것 — 한 번에 하나)

| id | 질문 | 선택지 | 권고 · 근거 | 되돌림 비용 | 시점 |
|---|---|---|---|---|---|
| **U-1** | G2 뒤 · T081 전에 T078의 pub-3 · pub-4 · pub-5(provider `identity-admin` 경로)가 받을 **Authentik 404**를 어떻게 분류할까 | (가) 하네스 그대로 — 그 셋의 줄 `[product] 404 for GET <url> is not the Traefik no-router signature (<불일치>)`(identity.tests.ps1:548 꼴)를 「T081 전 기대 줄」로 build-notes에 고정한다 / **(나)** 승인 시험 보정 — 짝 하네스 사례를 먼저 더하고(빨강) `identity.tests.ps1`에 표식 `$ProviderPending`(T081이 `$false`로 끈다 — `$FgaPendingIds` 선례 :132)을 둔다: 표식이 켜져 있고 ing-1 PASS인데 provider 경로가 Traefik 서명이 아닌 404면 `[gate] until T081 (provider identity-admin absent — Authentik 404 for GET <url>)` · 표식이 꺼지면 같은 404 = `[product]` / (다) 그 셋을 T081까지 SKIP | **(나)**. 하네스의 분류 뜻(「[product] = 조사」 — identity.tests.ps1:13–15)을 지키면서 빨강의 이유를 정확히 적는다. (가)는 G2 뒤 T081까지 매 실행에 「조사하라」는 줄이 「정상」으로 섞인다. (다)는 SKIP 문구 규율(「자격 블록 전용」 · 「운영자 수동」 둘뿐 — :15–16)을 깬다. (나)는 Authentik 404의 정확한 꼴(본문 해시 · 미디어 타입)에 기대지 않는다 — 꼴은 판마다 바뀔 수 있다(추론). 끝 줄: (가) · (나) `11 passed, 7 failed, 4 skipped` · (다) `11 passed, 4 failed, 7 skipped` | (나) = 승인 시험 파일 둘(`tests/platform/identity.tests.ps1` · `tests/scripts/identity-tests.tests.ps1`) 변경 · 커밋 ②′(D8 · D12 — (r2 — P-23) ②′에는 U-1 답과 상관없이 gr 「(T080)」 줄 Ingress 단계 `g2`도 실린다). 되돌림 = 그 파일 둘만 되돌리는 커밋(라이브 0 · gr 줄은 남긴다) | **커밋 ②′ 전**(PR-B 머지 전 — G2 직후 첫 관찰이 기대 줄이어야 한다) |

- (확정) U-1 답 = **(나)**(사용자 선택 2026-12-03 — 권고 · 결정 정본 「설계 확정 사용자 확인」): 커밋 ②′(PR-B를 열기 전)에 짝 하네스 사례를 먼저 더하고(빨강) 그다음 `tests/platform/identity.tests.ps1`에 표식을 둔다(D12) · T081이 `$false`로 끈다 · G2 뒤 기대 끝 줄 `11 passed, 7 failed, 4 skipped`.
- 이미 예정된 재질문(새 질문이 아니다 — 시점은 §5-3): Q1 후속(12-06 창 뒤 v1.36.7 미승격이면) · Q2 재질문(G1 머지 전 새 8.x · GHSA · 2026.11 GA가 나오면) · Q6(G2 직후 VD-T080-ip 측정 뒤).
- r1 · r2 · r3 · 확정에서 새 U-n은 없다. 판정이 고른 확인 항목은 §0-5 「명시 확인」 행으로 받는다(P-4 · P-25). T083 전 akadmin 비활성화는 이 설계의 질문이 아니다 — 원하면 T083 설계가 여쭐 후보다(Q4와 충돌 — §4-3 T083 · P-2).
- 그 상황이 생길 때만 여쭐 조건부 질문(미리 답을 받지 않는다)

| id | 생기는 때 | 질문(선택지 · 권고) | 자료 |
|---|---|---|---|
| U-2 | VD-T080-boot에서 첫 기동이 startupProbe(server ≈ 10분 · worker ≈ 10.5분) 안에 끝나지 않아 재시작이 되풀이됨 | (가) startupProbe `failureThreshold` 상향 PR(값 = 실측 × 2 · 운영자 머지 — 권고) / (나) `AUTHENTIK_SKIP_MIGRATIONS`로 server의 migrate를 끄고 worker에만 맡김(차트 밖 꼴 · 조사 필요) | C-27 · 〔브리프 §4-3〕 마이그레이션 행 |
| U-3 | (r1 — P-8 · r2 — P-16 · P-27 · r3 — P-39) 블록 S1의 PATCH가 400으로, 또는 403 + 본문 `detail` ≠ `Token invalid/expired`(권한)로 거부됨, 또는 Base URL이 env로 씨앗되지 않았고 PATCH 폴백도 거부됨. **401 · 403(토큰 미인식 — `detail` = `Token invalid/expired`)은 U-3이 아니다** — 2026.8.7은 틀린 · 만료 · 비활성 사용자의 토큰에 401이 아니라 403을 준다(첫 인증기에 `authenticate_header`가 없어 DRF가 401을 403으로 바꾼다 — §0 기준). 블록 S0 · S1이 `STOP token-unrecognized`로 멈추고 G2를 막는다(bootstrap 미적용 · 토큰 불일치 · akadmin 비활성일 수 있다 — 보안 사건 여부와 재설치는 사용자 판단 · D7-4). OOBE 선점은 토큰이 있어도 생길 수 있어 블록 S0 6이 따로 본다(P-27) | (가) 운영자 UI(port-forward — VD-T080-pf)로 같은 세 값을 둔다(권고 — 결과 되읽기는 블록 S0 `post`). (r3 — P-39) 이 UI 로그인은 akadmin `login` 이벤트를 남기므로 그 뒤의 S0는 비밀 아닌 표식 `$env:JT_S0_UI_LOGGED_IN='1'`로 돈다(6의 `login`은 판정하지 않고 `INFO login=<n>`만 — 선점 판정은 그 전 `pre`의 0 기록에 기댄다) / (나) G2 직후 공개 호스트 UI로(Access 뒤 `/if/admin/`) — 보존 설정 전 공개 이벤트가 365일로 남는다(§0-5 #16). (r3 — P-39) 그 뒤의 S0도 같은 표식으로 돈다 | C-14 · VD-T080-baseurl · VD-T080-pf |
| U-4 | VD-T080-ip가 갈래 (나)(모든 사용자가 한 IP)로 나옴 | Q6과 함께 여쭌다 — Reputation IP 축 처리(브리프 Q11)는 T081 바인딩 전 결정 | 〔브리프 §4-5〕 · §5-3 ④ |

### 0-3. 컨트롤러 결정(T080 번호 — 사용자에게 알릴 것은 §0-5 표)

브리프 §6-2의 C1–C14(§0-1)를 출발점으로 받아 실행 꼴을 정했다. 브리프와 다르게 정한 곳은 「근거」 칸에 까닭을 적었다. r1 · r2 · r3에서 바뀐 행은 「(r1 — P-n)」 · 「(r2 — P-n)」 · 「(r3 — P-n)」 표지를 단다.

| # | 항목 | 정함 | 근거 | 자리 |
|---|---|---|---|---|
| C-1 | ExternalSecret 셋(r3 — P-45) | 한 파일 `externalsecrets.yaml`에 셋 — `authentik-db-owner`(← `platform/db/authentik/owner` `password`) · `authentik-secret-key`(← `platform/authentik` `secret_key`) · `authentik-bootstrap`(← `platform/authentik` `bootstrap_password` · `bootstrap_token`). 모두 ns identity · store `vault-platform` · 리소스 wave "0" · `refreshPolicy: Periodic` · `refreshInterval: 5m` · `creationPolicy: Owner` · `target.template` 없음 · `target.name` = ES 이름. (r1 — P-7) 이 kv 경로를 읽는 ES의 **자리**는 검사 15.11이 막는다(`platform/authentik`(· 자식) = 이 디렉터리만 · owner = 이 디렉터리와 `platform/cnpg-databases`만). (r3 — P-45) 세 ES의 **내용**(`target.name` · `data[]`의 secretKey · remoteRef.key · remoteRef.property — 순서 · 개수)은 검사 15.4 ⑧이 정확 표 `AK_ES_DATA`로 본다(`dataFrom` · `target.template` 0 — property를 지우거나 키 이름이 아닌 값으로 바꾸면 ESO가 kv 비밀 전체를 JSON으로, 또는 gjson 식으로 읽어 bootstrap 값이 다른 Secret에 들어간다 · 〔VB2-2〕) | Q5 a(「bootstrap은 별도 Secret」 — 〔브리프 Q5 a〕). bootstrap을 셋째로 떼는 까닭: 개발 마무리 정리(Q4)에서 worker env와 그 ES만 지우면 되고 `secret_key`는 건드리지 않는다. DB 비밀번호는 경로가 달라 따로 둔다. template 없음 = CA 미러 선례(ES 라벨 · 어노테이션이 Secret에 복사되지만 Argo는 세지 않는다 — gitops `platform/kafka-topics/externalsecrets-ca-mirror.yaml` 머리 주석). 이름은 차트가 만드는 이름(`authentik` · `authentik-server` · `authentik-worker`)과 겹치지 않는다 — 겹치면 Argo(SSA · selfHeal)와 ESO(Owner)가 번갈아 고쳐 쓴다(〔브리프 §3-5 함정 4〕 · 추론) | D4-2 · 15.4 · 15.11 |
| C-2 | 값 자리 규칙 | ① 차트 키가 있는 **비밀 아닌** 설정 = `authentik.*`(차트 Secret `authentik`) — `postgresql.{host,name,user,port}` · `error_reporting.enabled: false` ② 차트 키가 없는 설정 = `global.env` 리터럴 — `SSLMODE` · `SSLROOTCERT` · `OUTPOSTS__DISCOVER` · `WEB__BASE_URL` · `DISABLE_STARTUP_ANALYTICS` ③ 비밀 = `global.env`(server · worker) 또는 `worker.env`(bootstrap) secretKeyRef ④ `authentik.secret_key` · `authentik.postgresql.password`는 **두지 않는다**(빈 값은 차트 Secret에서 빠진다 — chart `templates/_helpers.tpl`:42–56 · 렌더 실측: 키 17에 비밀 0) ⑤ (r1 — P-6) `envFrom`을 더하지 않는다(차트의 secretRef `authentik` 하나뿐 — 15.4) | chart `_helpers.tpl`의 `authentik.env`는 `authentik.*`를 통째로 `AUTHENTIK_<K>__<SK>`로 편다(실측 — 변이 n4: `authentik.secret_key` 리터럴 → 차트 Secret에 `AUTHENTIK_SECRET_KEY`). env가 envFrom보다 우선한다(K8s). 차트는 `server.envFrom` · `worker.envFrom` · `global.envFrom`을 그대로 붙인다(변이 vb · vc — 〔B-4〕) | D4-1 · 15.4 · 15.6 |
| C-3 | Deployment 리소스 wave | `global.deploymentAnnotations`에 `argocd.argoproj.io/sync-wave: "1"`(+ `reloader.stakater.com/auto: "true"`). 차트 Secret · Service · CM · ES는 wave 표시 없음/"0" | 렌더 실측: 두 Deployment metadata.annotations에 둘 다 실린다(chart `templates/server/deployment.yaml`:9–14). wave "0" ES가 SecretSynced(Healthy)여야 Deployment가 적용된다 — dragonfly 선례(마지막 wave라 적용 직후 operation이 닫힌다) | D4-1 · 15.8 |
| C-4 | CPU requests | server · worker 각 `cpu: 100m`(문면 밖). CPU limit 0(Q8) | Vault 선례(`platform/vault/kustomization.yaml` requests cpu 100m). 노드 A CPU 요청 1,285m(64 %) → 1,485m(74 %) — 스케줄 여유 안. 없으면 경합 때 첫 migrate가 몫을 못 받는다(추론) | D4-1 · 15.12 · 〔80-8〕 |
| C-5 | 포트 · 수 명시(r1 — P-6) | `server.containerPorts.http: 9000`(차트 기본값과 같다 — 5.4b가 대조하도록 명시) · `server.service.servicePortHttp: 9000` · `server.replicas: 1` · `worker.replicas: 1`(차트 기본과 같다 — 과제 문면 「replicas 1」 · 15.12가 렌더 값을 본다) | vsh:465–466 · :1973–1977(값이 있을 때만 대조 — vault 선례 `platform/vault/kustomization.yaml` 「명시해야 실제로 대조한다」). 렌더 실측: Service `http` 9000→9000 · `https` 443→9443(9443은 NetworkPolicy가 열지 않는다 — 닿지 않는다). values.schema.json이 없어 하위 키 오타가 조용히 무시되므로 기본과 같은 값도 적는다(〔A-6〕 — r1 렌더가 r0과 바이트까지 같다 = 명시 값 = 차트 기본) | D4-1 · D5 · 15.1 · 15.12 |
| C-6 | bootstrap email | `worker.env` 리터럴 `AUTHENTIK_BOOTSTRAP_EMAIL=contact@joshuatech.dev` | 기본값 `root@example.com`(ak `blueprints/system/bootstrap.yaml`) 대신 대표 메일 규칙(2026-09-07 결정 — 연락 · 알림 · ACME · SaaS 메일 통일). 비밀 아님 · identity에 SMTP egress 0이라 메일 발송 0(np:130 「`identity`의 메일(SMTP 587/465) egress는 없다」). 블록 S0의 OOBE 선점 탐지가 이 값을 대조한다(P-8) | D4-1 · D7-4 · §0-5 |
| C-7 | 시드 값 만들기(블록 W) · 꺼내기(블록 RV)(r1 — P-3 · r2 — P-20 · r3 — P-46) | 세 값 모두 블록 `RandomNumberGenerator` — `secret_key` = 60바이트 → base64(80자 · 개행 없음 — 문서 권고 꼴 「`openssl rand -base64 60` 뒤 개행 제거」와 같은 길이) · `bootstrap_token` = 48바이트 → base64url(패딩 없음 · 64자) · `bootstrap_password` = 36바이트 → base64url(패딩 없음 · 48자 · `^[A-Za-z0-9_-]{48}$`). 세 값은 서로 다르다(Ordinal). (r2 — P-20) akadmin UI 로그인 · TOTP 등록(L11) · T116 비밀번호 교체 때는 **블록 RV**(`rv1-pw-reveal.ps1` — 판정 블록 R과 따로 부르는 꺼내기 블록 · D7-3a)가 `bootstrap_password`만 메모리로 읽어 클립보드에 잠시 올린다(클립보드 기록 · 클라우드 동기화가 켜져 있으면 STOP · `done` 또는 120 s 뒤 비움 · Ctrl+C에도 `finally`가 비움 · 콘솔 · argv · 파일 0). (r3 — P-46) 클립보드 점검은 D7-1 공통 함수다 — 토큰을 붙여 넣는 블록(R · W · RV · S0 · S1 · P `judge`)이 모두 root 토큰 정지점 앞에서 돌고, 켜짐 · 읽기 예외면 어느 블록이든 STOP이다. RV는 값을 올릴 때 문서화된 제외 형식 셋을 함께 올린다(D7-3a). 운영자 비밀번호 관리자에 사본을 두지 않는다 | §0-1 Q4 「생성은 운영자 블록에서 강한 무작위」 · Q7 「akadmin 강한 무작위 비밀번호」 문면 그대로 — 블록 RNG면 생성 출처가 블록이라 「무작위」가 기계로 남는다. r0은 비밀번호만 운영자 비밀번호 관리자의 생성기로 옮겼으나 버렸다: 근거 「블록 RNG면 아무도 UI에 못 들어간다」는 사실이 아니고(운영자는 Vault에서 읽을 수 있다), 블록의 강도 판정(길이 · 글자 종류)은 무작위를 증명하지 못한다(사람이 지은 32자 문장도 통과 — 〔A-3〕 (가)). 사본 = Vault · K8s Secret · worker env(R-1). (r2) r1의 「운영자가 Vault에서 직접 읽는다」는 검토된 블록 밖의 즉석 명령이었다 — `vault kv get -field`는 값을 콘솔(전사 · 스크롤백)에 내고, Vault UI는 루트 토큰을 브라우저에 넣어야 한다(〔VB-5〕). 그래서 꺼내기를 정지점 · 조건부 지우기가 있는 블록으로 둔다(이어받은 운영자 블록 원칙) | D7-3 블록 W · D7-3a 블록 RV · D10 3 · §0-5 #4 |
| C-8 | 검사 15 AK 범위(r1 — P-6 · P-7 · P-12 · r2 — P-17 · P-18 · P-26 · P-28–P-31 · r3 — P-40 · P-41 · P-44 · P-45 · P-48 · P-49 · 확정 — P-50 · P-51) | Q10 목록 열 가지 + 보강: ⓐ env 이름에 `SECRET_KEY` · `PASSWORD` · `TOKEN` → `secretKeyRef`만(리터럴 금지 — 비밀 아닌 `AUTHENTIK_BOOTSTRAP_EMAIL`은 리터럴 허용) · 모든 `secretKeyRef.optional` ≠ true ⓑ 그 Secret = 같은 렌더 ES `target.name`이고 `authentik`이 아니다 · `AUTHENTIK_SECRET_KEY` · `AUTHENTIK_POSTGRESQL__PASSWORD`가 두 컨테이너에 secretKeyRef로 정확히 한 번씩 · (r2 — P-28 · r3 — P-40) secretKeyRef를 쓰는 env는 `AK_ENV_REFS`(넷) 가운데서만이고 짝이 정해져 있다(bootstrap 단계 `none`이면 앞 둘) ⓒ 컨테이너 `envFrom` = 정확히 [secretRef `authentik`] · 렌더 ConfigMap `data` · `binaryData` 키에 deny 낱말 0 · (r2 — P-28 · r3 — P-41) 차트 Secret 키 집합 = 정확히 `AK_CHART_SECRET_KEYS`의 그 판 행(판 키 꼴 `<판>=<키 목록>` · 판은 15.5와 같은 `helm.sh/chart` 라벨에서 읽고 표에 없으면 FAIL · 2026.8.7 행 = 렌더 실측 17 · 계약 밖 기록값 — 판 올림 PR이 한 줄 더한다 · 판을 바꾸지 않는 키 집합 변경은 계약 ④에 그 키 이름을 먼저 적는다) · 컨테이너 env 이름 집합 = 정확히 `AK_ENV_NAMES`(7) + worker는 `worker-only`일 때 `AK_BOOTSTRAP_ENV`(3) ⓓ bootstrap 단계 표식 `AK_BOOTSTRAP_PHASE` — `worker-only`면 Secret `authentik-bootstrap` 참조(env · envFrom · volume)는 렌더의 모든 파드 템플릿 가운데 worker에만 · worker `AUTHENTIK_BOOTSTRAP_*` = 정확히 {EMAIL, PASSWORD, TOKEN} 각 한 번 · (r2 — P-17) server env 이름에 `AUTHENTIK_BOOTSTRAP_*` 0 · (r3 — P-45) ES 셋의 내용 = 정확히 `AK_ES_DATA`(ES마다 이름 · `target.name` · `data[]`의 (secretKey, remoteRef.key, remoteRef.property) 순서 · 개수 · 항목 키 = 정확히 {secretKey, remoteRef} · remoteRef 키 = 정확히 {key, property} · `dataFrom` 0 · `target.template` 0 — r2의 「bootstrap property를 읽는 ES」 판정을 대신한다: bootstrap을 읽는 ES = 그 표의 `authentik-bootstrap` 행뿐) · (확정 — P-50) ES마다 `spec.target` 키 = 정확히 {`creationPolicy`, `name`} · `creationPolicy` = `Owner`(렌더 실측) / `none`이면 `AUTHENTIK_BOOTSTRAP_*` · `authentik-bootstrap` 참조 0 · `AK_ES_DATA`에서 `authentik-bootstrap` 행이 빠진다(T116이 바꾼다 — 계약 줄 먼저) ⓔ blueprint CM 존재 ⓕ Service 노출 필드 — (r2 — P-17) 렌더의 **모든** Service에 `spec.type` ∈ {ClusterIP, 빈 값} · `externalIPs` · `loadBalancerIP` · `loadBalancerSourceRanges` · `externalTrafficPolicy` · `nodePort` 0 / `authentik-server` 포트 집합 정확 ⓖ (r2 — P-17 · P-31 · r3 — P-44) 렌더 객체 (group, kind, ns, 이름) 정확 집합 `AK_OBJECTS` — 모든 객체의 `metadata.namespace` = `AK_RELEASE_NS`(`identity` — 없거나 다르면 FAIL) · ES `authentik-bootstrap`은 bootstrap 단계 `worker-only`일 때만 · Ingress `authentik`은 Ingress 단계 표식 `AK_INGRESS_PHASE`가 `g2`일 때만(`g1` = Ingress 0) · 그 밖 객체 0 + Ingress 꼴(spec 키 = 정확히 {`ingressClassName`, `rules`} · 어노테이션 키 정확히 둘) ⓗ replicas 1 × 2 · requests memory 512Mi · cpu 100m · limits memory 1Gi / 1536Mi · CPU limit 0(15.12) ⓘ (r3 — P-48) 볼륨 · 마운트 정확 집합 `AK_MOUNTS`(계약 사본) — Deployment마다 `volumes`(이름 · 출처 종류 · 출처 이름)와 `volumeMounts`(이름 · 경로 · readOnly · subPath 0)가 렌더 실측과 같다: 두 Deployment = secret `pg-main-ca` → `/etc/pg`(ro) · worker만 + configMap `ak-bp-*` 셋 → `/blueprints/mounted/cm-ak-bp-*`(projected SA 토큰 · hostPath · emptyDir · 다른 마운트 0 — 15.13 · r2의 볼륨 허용 목록을 대신한다) ⓙ 저장소 렌더 전체의 소비자 자리(15.11): `vault-platform` ES가 `platform/authentik`(· 자식)을 읽는 자리 = `platform/authentik` 렌더만 · `platform/db/authentik/owner` = {`platform/cnpg-databases`, `platform/authentik`}만 · 그 경로를 `dataFrom`(extract · find)으로 잡는 ES 0 · (r2 — P-18) 키는 path.Clean 규칙으로 정규화한 뒤 비교 · `vault-platform` ES 키에 빈 마디 · `.` · `..` 마디가 있으면 위치와 무관하게 FAIL · `extract`에도 자식 규칙 ⓚ 15.0: 차트 tgz(r2 — P-26: index.yaml `urls`를 curl로 임시 디렉터리에 받는다 · helm 캐시 쓰기 0 · 받기 실패 = FAIL · r3 — P-49: curl 인자 고정 · 상대 URL은 repo URL 기준으로 푼 뒤 `https://`가 아니면 FAIL · FAIL 줄에는 URL까지만) sha256 = vsh 기록값 `AK_CHART_PINS`(판 = sha256) ⓛ (r2 — P-29) 15.5: 렌더 image digest = vsh 기록값 `AK_IMAGE_PINS`(판 = 전체 digest · 계약 밖 기록값) ⓜ (r2 — P-30) 15.3: 파드 `hostNetwork` · `hostPID` · `hostIPC` ≠ true · 컨테이너 `hostPort` 0 · (r3 — P-48) Deployment마다 `containers` = 정확히 하나(이름 `server` / `worker`) · `initContainers` 0 · `command` 없음 · `args` = [`server`] / [`worker`] — 그래서 「두 컨테이너」 = 두 주 컨테이너이고 15.4 · 15.6의 컨테이너 기준이 하나다 · (확정 — P-51) 주 컨테이너 `lifecycle` 0 · 프로브 셋(startup · liveness · readiness)의 처리기 = 정확히 `AK_PROBES`(계약 사본 · 렌더 실측 — server `httpGet`(키 = 정확히 {`path`, `port`} · 포트 `http` · live · startup `/-/health/live/` · ready `/-/health/ready/`) · worker `exec` [`ak`, `healthcheck`] 셋) · 시간 값(지연 · 주기 · 임계)은 묶지 않는다(U-2가 startupProbe 임계를 바꿀 수 있다) | Q10의 「차트 Secret에 비밀 키 0」만으로는 `global.env`의 리터럴 비밀(gitleaks는 파일의 알려진 꼴만 본다 — 짧거나 꼴 밖 값 · 렌더 결과는 못 본다: 〔브리프 §2-4 (e) 8〕 · 추론)과 없는 Secret 참조(CreateContainerConfigError)를 못 잡는다. ⓓ는 Q4 완화 「정리 항목을 T116에 올림」을 기계로 남긴다. ⓔ는 Q9의 FailedMount 함정. ⓖ는 차트 부가물(HPA · PDB · metrics Service · ServiceMonitor · HTTPRoute) · 차트 `additionalObjects` · 같은 디렉터리의 추가 ES가 조용히 들어오는 것과 G2 Ingress의 `websecure` 누락(Access를 지나지 않는 내부 엔트리포인트 — gitops `platform/vault/ingress.yaml` 머리 주석). (r2 — P-17) r1의 kind 허용 집합만으로는 metrics Service(LoadBalancer · NodePort) · `additionalObjects`의 Service(LoadBalancer · `externalIPs` — 클러스터 안 트래픽을 9000으로 돌리는 CVE-2020-8554 꼴) · bootstrap을 참조하는 Deployment · bootstrap을 읽는 추가 ES가 모두 지나갔다 — 그래서 (kind, 이름) 정확 집합으로 바꿨다(〔VB-2〕 탐침 7 · r2 평가기 재현 — 증거 r2 `eval/`). r1 보강의 근거: 변이 실측 아홉(증거 r1 `variants/` — LoadBalancer + externalIPs · NodePort · server `envFrom` bootstrap · `global.envFrom` configMapRef · replicas 2 · `optional: true` · projected SA 토큰 · `_PASSWORD_HASH` · CPU limit — 모두 helm exit 0으로 렌더된다 = 차트가 막지 않는다 · 〔B-3〕 · 〔B-4〕) · 과제 조항 replicas · requests와 Q8 limits의 판정 자리(〔A-6〕) · G2 뒤 Ingress 삭제 PR이 통과하는 빈틈(〔A-8〕) · Q4 완화 「Secret 읽기 범위」의 기계 쪽(〔B-5〕 — `eso-platform`은 `platform/*` 전부를 읽고 `vault-platform`은 12개 ns가 쓴다 · gr:144) · 차트 무결성 기록값 대조(〔B-11〕 ⑤ — 값싼 탐지). (r2) 정확 집합 셋(〔VB-8〕 — 신뢰 프록시 CIDR env · 차트 Secret 키 · 비밀 짝 뒤바뀜이 지나갔다 · 신뢰 CIDR은 R-4 · R-5 · Q6 측정의 전제) · 이미지 기록값(〔VB-9〕 — digest 꼴만 보면 다른 digest가 지나간다) · host 이름공간(〔VB-10〕 — 라이브는 PSA restricted가 입장에서 막지만 CI 쪽 값싼 탐지) · Ingress spec 키(〔VB-11〕 — 앱 14.3과 같은 뜻) · 키 정규화(〔VB-3〕 — ESO는 키를 그대로 잇고 Vault 클라이언트가 요청 경로를 정규화해 보호 경로를 읽는다: ESO 2.10.0 `providers/v1/vault/client_get.go`:289–321 · vault api v1.22.0 `api/client.go`:1355 — 원문 · 라이브 미실측). (r3) r2 문면을 모두 지난 새 탐침 D(검증 B r2 — 증거 r3 `variants/vb2/`)를 닫는다: ES를 다른 ns(`monitoring` — AppProject `platform` · `vault-platform` 조건이 받는 ns)로 옮겨 bootstrap 사본을 그 ns에 만드는 것(〔VB2-1〕 → 객체 키에 group · ns), `authentik-secret-key`의 property를 지우거나 `@this`로 바꿔 bootstrap 토큰 · 비밀번호를 server env `AUTHENTIK_SECRET_KEY`로 흘리는 것(〔VB2-2〕 — ESO 2.10.0 `providers/v1/vault/client_get.go`:171–173 · :183–188 → ES data 정확 표), 같은 이미지의 사이드카 · init 컨테이너 · `/etc/pg/ca.crt` subPath 덮기(〔VB2-5〕 → 컨테이너 꼴 · 마운트 정확 집합). 차트 Secret 키를 판 키로 둔 까닭: 단일 집합이면 판 올림 때 기본 사본 사례가 모두 빨강이 되고, values 변경과 판 올림이 diff에서 구별되지 않는다(〔VA2-4〕 · 〔VB2-6〕). 15.11 · 15.12 · 15.13은 Q10 목록 밖이라 §0-5에서 알린다(15.11은 명시 확인). (확정) r3 문면을 모두 지난 마지막 검증의 새 탐침 D3 넷을 닫는다: worker exec 프로브 명령 · `lifecycle` 훅은 bootstrap env · `SECRET_KEY` · DB 비밀번호를 가진 주 컨테이너 안에서 임의 명령을 돌리고, exec 프로브 출력은 kubelet 이벤트에 실려 agent-view가 읽는 이벤트 · 로그(identity `pods/log` get 가능 — 검증 B 실측)로 값이 흐를 수 있다(〔VB3-1〕 — 의도적 변경 경로 · 〔VB2-5〕 `command` · `args`와 같은 급 → 프로브 처리기 꼴 · `lifecycle` 0). ES `spec.target.manifest`(ESO 일반 대상 — ConfigMap이면 agent-view가 읽는다 · 라이브 ESO 컨트롤러는 `--unsafe-allow-generic-targets` 없이 돌아 지금은 꺼짐)와 `creationPolicy: Orphan`(T116 2단계 뒤 Secret 잔존 — §5-2 2단계 확인이 잡는다)은 오늘 효과가 0이지만 같은 급의 방어 겹이다(〔VA3-1〕 · 〔VB3-2〕 → `spec.target` 키 정확 · `Owner`) | D5 · §0-5 #5 · #6 |
| C-9 | 자기검사 픽스처 꼴(r1 — P-6 · P-14 · r2 — P-15 · r3 — P-42) | 전용 트리 `tests/fixtures/ak-render/<사례>/platform/authentik/`에 **렌더 사본 순수 매니페스트**(G1 렌더의 Secret · Service · Deployment 둘 + ES 셋 + CM 셋 — helm 0 · 네트워크 0)를 두고 변이 하나씩. 픽스처의 차트 Secret 해시 어노테이션 `checksum/secret` 두 곳은 저엔트로피 표식(`0` 64개)으로 바꾼다. (r2 — P-15) **모든** ak-render 사례(+ `helm-src/authentik-allow` · `pol-port-authentik`)는 단계 표식 둘을 명시한 vsh 사본으로 돈다 — 사본 표식 기본값 = `AK_INGRESS_PHASE='g1'` · `AK_BOOTSTRAP_PHASE='worker-only'`이고, 사례는 `g2` · `none` · 기록값(`AK_CHART_PINS` · (r3) `AK_CHART_SECRET_KEYS`)만 바꾼다. 그래서 실제 vsh 상수는 루트 모드 전체 검사(합격선 2 · 조각 ④ · ⑤ · CI의 루트 실행)만 좌우하고, PR-B(`g2`) · T116(`none`)에서 사례 기대가 바뀌지 않는다. 사본 자리 = `$TMP`(= `tests/.tmp`) 바로 아래 `validate.ak-<조합>.sh`(조합 여섯 — `g1 · worker-only` · `g2 · worker-only` · `g1 · none` · 기록값 변이 둘(`AK_CHART_PINS` · `AK_CHART_SECRET_KEYS`) · 원본 값 그대로(`ak-copy-same`) · 조합마다 한 번 만든다 · (r3 — P-42) 준비 판정 = 원본에 표식 줄(`^AK_INGRESS_PHASE=` · `^AK_BOOTSTRAP_PHASE=` · 바꾸는 기록값 줄)이 정확히 하나씩(grep 수 = 1)이고, 사본의 그 줄이 의도한 값과 같다 — 원본과 같은 값인 조합도 정상 · 어긋나면 준비 실패(`fail_case`)) — 사본의 저장소 루트가 `tests/`가 되어 픽스처 트리(`tests/fixtures/…`)를 그대로 `--root`로 받고, 루트와 같지 않아 부분 트리 모드다. helm이 필요한 사례는 넷(최상위 `nodeSelector` → 차트 가드 실패 · 차트 기록값 불일치 · 12.1 허용 목록 · 5.4b 포트 키) | REL 선례(vts:219–220 「긍정 트리의 platform/reloader는 순수 매니페스트라 helm 없이 렌더된다」 · rel-scoped 사례). 기존 `positive` 트리의 `platform/authentik`(ES만)은 그대로 둔다 — 부분 트리에서 Deployment가 없으면 15 AK = 대상 없음(15.11만 돈다 — 그 트리의 ES 둘은 `platform/authentik` 자리라 통과). `checksum/secret`: gitleaks 8.30.1 실측 — 렌더 그대로면 `generic-api-key` 2건(:118 · :268) · 표식이면 0건(증거 r1 `gitleaks/` · 〔A-7〕). 사본 자리(r2 고침): vsh의 `REPO_ROOT`는 스크립트 디렉터리의 부모이고(vsh:304–305) 검사 대상이 그 안이 아니면 exit 2(「검사 대상은 저장소 안이어야 한다」 — vsh:357–362)이며, 루트 모드 판별은 `ROOT == REPO_ROOT`(vsh:305 · :2880)다. r1의 「픽스처 트리 밖 임시 디렉터리」를 `--script` 선례 꼴(`$TMP/<이름>/tests/validate.sh` — vts:1116–1124 helm-src-root · :1255–1266 rbac-root, 그 둘은 루트 모드라 `--root` = 사본 저장소 루트)로 두면 사본의 저장소 루트가 `$TMP/<이름>`이 되어 픽스처가 그 밖이므로 exit 2다(r2 실측 — 증거 r2 `copyguard.txt` · `$TMP` = vts:48). 사본 실행 자체는 시간 영향이 ≈ 0이다(사본 여섯 · 복사와 `sed`뿐 — 추론). (r3 — P-42) r2의 「`sed`로 바꾼 줄 수가 1」은 자연스럽게 읽으면 원본과의 차이 줄 수라, 실제 vsh와 바이트까지 같은 사본(PR-A의 `g1 · worker-only` · PR-B의 `g2 · worker-only` · T116의 `g1 · none`)에서 0이 되어 그 조합의 사례가 모두 「준비 실패」가 된다(〔VA2-5〕) — 그래서 원본 쪽 줄 수와 사본 쪽 값으로 판정하고, 같은 값 조합을 사례 `ak-copy-same`으로 고정한다 | D5-4 · D5-5 |
| C-10 | render-diff 한도 | vyml render-diff `timeout-minutes: 15` → **25**. 공식 주석: 「(PR 쪽 helm 디렉터리 + main 쪽 helm 디렉터리) × 70 s(렌더 60 s + 정리 10 s) + 여유 ≥ 3분」 — SP-1 끝 예상(authentik · openfga · monitoring → 9 + 9 = 18 × 70 s = 21분) + 4분. 같은 PR에서 vyml 「오늘은 helm 차트 넷 · 약 9분 20초」 · `tests/README.md` 같은 문장을 고친다 | 오늘 helm 디렉터리 6(cert-manager · cnpg · external-secrets · kafka · reloader · vault — 실측) → PR-A 7 + main 6 = 13 × 70 s = 15분 10초 > 15분(〔R1v M4〕). 25분은 render-diff job뿐(required 아님 — 머지를 막지 않는다). PR-B · PR-C는 helm 디렉터리 수 불변 | D5 · D8 PR-A |
| C-11 | PR 셋 · 순서(r1 — P-6 · P-14) | PR-A(G1 — 검사 + `platform/authentik` + 문서) → (G1 점검) → PR-B(G2 — Ingress + 단계 표식 `AK_INGRESS_PHASE` `g2` + 문서). PR-C(sourceRepos 한 줄 — classify need)는 PR-A 머지 뒤 아무 때나(G2를 막지 않는다 · tick 전까지). **PR-A를 열기 전 커밋 ① push**(계약 먼저 — 허용 목록 행 · 「(T080)」 줄 · 〔A-23〕 ⑩) · **PR-B를 열기 전 커밋 ②′ push**(「(T080)」 줄의 Ingress 단계 `g2`). PR-B도 `tests/validate.sh`를 바꾸므로 자기검사가 돈다. worktree `.superpowers/t080/gitops-{a,b,c}` · 브랜치 `t080/a-authentik-g1` · `t080/b-authentik-g2` · `t080/c-sourcerepos`(모두 그때의 `origin/main`에서) | t075 D1 선례(공유 클론 브랜치 변경 0 · push · PR은 사용자 확인 뒤). PR-C를 PR-A 뒤로 두는 까닭: need 관문 PR과 첫 배포 PR을 겹치지 않게(렌더 코멘트 · 관문 판단을 하나씩). G2와 묶지 않는 까닭: Q7 「G2는 G1 점검 직후」를 관문 승인 대기가 늦추지 않게. 단계 표식을 PR-B에서 바꾸는 까닭: G2 뒤 Ingress를 지우는 PR이 validate를 지나가지 않게(〔A-8〕) | D8 |
| C-12 | 스냅샷 3종 범위(C14 해석)(r1 — §0-5 명시 확인 · P-4) | **PR-A = 필수**(Authentik 차트 파일 — PR 템플릿 문면). **PR-B = 「해당 없음」**(helmCharts 블록이 바이트 그대로일 때만 — 커밋 diff로 보이고 사유를 적는다). PR-C = 해당 없음. 방법(PR-A): 블록 W 뒤 운영자 `sudo /usr/local/bin/platform-backup.sh --pre-upgrade`(노드 A — K3s SQLite + Vault raft · exit 0) + CNPG 최근 성공 백업 ≤ 24h 확인(정기 02:00 KST) — **L7 머지 전 24시간 안**(넘으면 다시 — C-13 ⑦) | PR 템플릿 :8 · gr:335. Vault 스냅샷을 블록 W **뒤**에 뜨는 까닭: `secret_key`의 첫 사본을 백업에 넣는다(Vault를 잃으면 세션 전부 무효 — ak 「don't change this after the first install」). 이 설계부터 G1 뒤 DB `authentik`은 install_id · 사용자 · 서명 키를 가진다 — DB를 새로 만들면 모든 `sub`가 바뀐다(〔R1v M9〕 · ADR 0007:30). PR-B 「해당 없음」은 C14 문면 「helmCharts kustomization을 건드리는 PR마다 체크」보다 좁힌 해석이다 — PR-B는 같은 파일의 `resources` 한 줄을 바꾸지만 차트 블록 바이트는 그대로다(해석 권한 안이지만 결정 문면보다 좁으므로 사용자 확인을 받는다 — 〔A-20〕 ②) | D8 · D4-5 README §0 · §0-5 #9 |
| C-13 | PR-A 머지 시각 · 선행 조건(r1 — P-11 · P-12 · P-14 · r2 — P-29 · P-37) | ① 2026-12-10 04:00 KST 뒤(Q2) ② 12-06 창 사후 확인 통과(UD-13a — 그 창에 무엇이 적용됐든 Application 25 Synced/Healthy · 노드 Ready · 기록에 **Argo CD 판**을 적는다 — R-22) ③ 일요일 03:00–05:00 · 02:00–02:45 KST 밖 ④ 재질문 조건 확인(새 8.x · GHSA · 2026.11 GA — 있으면 머지 전에 Q2를 다시 여쭌다) ⑤ 이미지 digest 재조회 = `1675a017…e7f7`(= vsh 기록값 `AK_IMAGE_PINS` — r2 · P-29) + 차트 index.yaml의 2026.8.7 digest = `6308b057…97bf`(R-21) + 운영자 `gh attestation verify`(**필수** — 서명 주체 고정: `--repo goauthentik/authentik --signer-workflow goauthentik/authentik/.github/workflows/release-publish.yml --source-ref refs/tags/version/2026.8.7 --deny-self-hosted-runners` · (r2 — P-37) 세 플래그는 gh 2.93.0 원문으로 확인했다(§0 기준) — L7에서 운영자 `gh --version`이 2.93.0이면 그대로 쓰고, 다르면 그 판의 `--help`로 확인한다 — VD-T080-dig) ⑥ 블록 R · W · R의 출력 ⑦ 스냅샷 3종 — L5가 L7 머지 전 **24시간 안** ⑧ CI 초록 · 렌더 코멘트 head = 최신 ⑨ 머지 뒤 1시간 안에 agent-view 창이 열려 있다(np-7 — 이벤트 TTL 1h) | 결정 문서 Q2 · 〔브리프 §5-3 H5〕 · bn:5241 · :5527(14일 원칙) · cluster.tests.ps1:99. attestation은 실측으로 있다(인덱스 digest 1건 · SLSA provenance v1 · `release-publish.yml@refs/tags/version/2026.8.7` — §0 기준)라 「선택」이 아니라 필수로 통일한다(C3 「bump 체크리스트에 attestation」과 같은 뜻 · 〔A-13〕 · 〔B-9〕). `--owner goauthentik`만 주면 그 조직의 어떤 워크플로가 서명한 것도 받는다 — 서명 주체를 고정한다. (r2 — P-37) `--deny-self-hosted-runners`는 이 attestation 인증서 확장 .11 = `github-hosted`라 통과하고, self-hosted 러너가 만든 서명을 값싸게 막는다(검증 B 「VD 줄이기」). 스냅샷이 머지 때 며칠 낡지 않게 24시간 조건을 둔다(〔A-13〕 ②) | D8 · D9 L5–L7 · §5-3 |
| C-14 | G1 관리 설정 = API 블록 S0(판정) · S1(쓰기)(r1 — P-4 · P-8 · P-9 · P-14 · r2 — P-16 · P-27 · P-33 · r3 — P-39 · P-49) | 운영자 블록 **S0**(읽기 판정 — 쓰기 0)을 PATCH 전후로 돌리고(`pre` · `post`), 그 사이에 블록 **S1**이 `PATCH /api/v3/admin/settings/`(`event_retention: "days=90"` · `avatars: "initials"` · `impersonation: false` · Base URL이 비었으면 `base_url`) → 되읽기 판정. 자격 = bootstrap 토큰(Vault에서 블록 메모리로 · 헤더는 curl stdin · 값 출력 0). S0은 버전 · 설정 · 토큰(`identifier = authentik-bootstrap-token` 정확히 1 · 그 밖은 identifier 접두 · managed만 기록) · 서비스 연결 · **OOBE 선점 탐지**(akadmin email = 대표 메일 · is_active · `type=internal` 사용자 = {akadmin} · (r2 — P-27) akadmin `login` 이벤트 수 = 0 — (r3 — P-39) 운영자의 첫 UI 로그인(U-3 (가) · (나) · L11) 전에만 판정한다: 그 뒤의 S0는 비밀 아닌 표식 `JT_S0_UI_LOGGED_IN=1`로 돌고 6의 `login`은 판정하지 않고 `INFO login=<n>`만 낸다 — 판정은 그 전 `pre`의 0 기록에 기댄다) · **이벤트 출력 둘**(가장 새 이벤트 — (r2 — P-33) `configuration_warning` 제외 — 의 `expires − created` 일수 분류 · `expires` > now + 300일 이벤트 수 — 값 0)을 낸다. (r2 — P-16) version GET의 401 · 403 = `STOP token-unrecognized`(G2 금지 · 사용자 판단 — 2026.8.7은 틀린 · 만료 · 비활성 사용자의 토큰에 403을 준다 · akadmin은 superuser라 이 GET에서 권한 403은 나오지 않는다 — fail-closed). S1 PATCH · P `judge pre`의 403은 본문 `detail`을 고정 문자열로만 대조한다(`Token invalid/expired` → STOP · 그 밖 → FAIL(U-3) · 본문 출력 0 · (r3 — P-49) 대조 = `[string]::Equals($d, 'Token invalid/expired', [StringComparison]::Ordinal)` · JSON 파싱 실패 · `detail` 없음 → FAIL). UI 로그인(port-forward)은 **선택** — akadmin TOTP 등록 · VD-T080-pf 관찰 | 브리프 블록 S는 UI 경로였다(「API 토큰이 없으므로(토큰 생략) UI가 경로」 — Q4 (나) 전제). Q4가 「계약 그대로」(토큰 있음)로 정해져 API 경로가 생겼다: 되읽기가 기계 판정이고(스크린샷 0) VD-T080-pf(Host · CSRF · Base URL 리다이렉트)에 기대지 않는다. 토큰 사용은 Q4가 받아들인 위험 안이다(새 노출 0 — 운영자 메모리). 두 블록으로 나눈 까닭 = 이어받은 원칙 「읽기 판정 블록과 쓰기 블록 분리」 — t075의 판정 블록 O-6(pre · post)과 쓰기 블록 W-6 선례(`design/t075-blocks/README.md`:10 · :30 · 〔A-19〕 · 〔B-8〕). 토큰 판정: embedded outpost가 기동 때 만드는 API 토큰(`ak-outpost-<uuid>-api` · 만료 없음 — ak `outposts/models.py`:400–421)이 함께 있어 「토큰 1」은 거짓 STOP이 된다(〔B-13〕). OOBE 선점 갈래(r2 — P-27로 고침): worker 기동 때의 bootstrap(post_startup)은 Setup이 이미 참이면 건너뛰지만(ak `core/setup/signals.py`:31–34), worker의 블루프린트 **발견**이 `system/bootstrap.yaml`을 Setup 플래그와 무관하게 파일 해시로 적용한다(ak `blueprints/v1/tasks.py`:120–187 — instantiate 라벨 없음 · 토큰 항목 `state: created` · `!Env` 조건 — 〔VB-7〕 · 원문 판독 · 라이브 미실측). 그래서 **선점이 있어도 토큰은 발견 경로로 생길 수 있고** S0 2는 통과할 수 있다 — 선점 신호는 S0 6(akadmin email · 사람 사용자 집합 · `login` 이벤트 수)이다. 선점은 설정 문제가 아니라 보안 사건 후보다(〔B-6〕). 403 갈래: 첫 인증기 `TokenAuthentication`에 `authenticate_header`가 없어 DRF가 401을 403으로 바꾼다(ak `root/settings.py`:249–252 · `api/authentication.py`:87–109 · DRF 3.18.3 `rest_framework/views.py`:458–466 — 〔VB-1〕) — r1의 「401 → STOP · 403 → U-3」 갈래는 보안 사건 후보를 권한 문제로 보냈다 | D7-4 · D7-5 · VD-T080-retention · VD-T080-baseurl · VD-T080-oobe · §0-5 #11 · #16 |
| C-15 | G2 Ingress 꼴(r1 — P-14) | 순수 매니페스트 `ingress.yaml` — 이름 `authentik` · `ingressClassName: traefik` · 어노테이션 정확히 둘(`router.entrypoints: websecure` · `router.tls: "true"`) · `spec.tls` 없음 · host `auth.joshuatech.dev` · 경로 `/` Prefix **하나** · 백엔드 Service `authentik-server` 포트 **이름** `http` | gitops `platform/vault/ingress.yaml` · `bootstrap/argocd/ingress.yaml` 선례. 경로 `/` 전체 = 〔브리프 O-10〕 기본(SPA · `/static/*` · `/ws/*` · `/source/oauth/callback/*` · `/-/health/*`가 같은 호스트에 필요 — 〔R2 §4〕. 그 밖의 경로(`/outpost.goauthentik.io/*` 등)도 `/` 전체라서 함께 열린다 — T084의 forward-auth가 `auth.` 호스트의 그 경로를 쓴다는 뜻이 아니다 · 〔A-22〕 ②). 이름 `authentik`은 차트 Ingress(`authentik-server` — 꺼 둠)와 겹치지 않게 | D4-4 · 15.10 |
| C-16 | 계약 선적용(hna · np)(r1 — P-1 · P-5 · P-14) | 커밋 ①에서 hna:25(공개 경로 열거 보정 — D-11 · 열거가 「`/if/admin/*`(Access) 밖 전부」로 뜻이 바뀐다 · 「Authentik 자체 보호」는 T081 뒤에 선다는 단서)와 hna:45(보상 통제 문구에 RL 공백 · G2부터 T081까지 서 있는 보상 통제(Q7) · Q4 토큰과 그 사본 범위)를 고치고, np:112 용도 칸에 「Authentik 업데이트 확인」을 덧붙인다(정책 변화 0 — C5). 원문 §4-2 | infra.md:10 「amend them first」 — G2 Ingress `/` 전체가 hna:25의 열거보다 넓다. hna:45는 보상 통제 넷을 들지만 G2부터 T081까지 셋(WebAuthn · Reputation · 서비스 계정 한정)이 아직 없다(〔A-1〕 · 〔B-12〕). np:112는 「a new path amends the contract first」(infra.md:27)라 용도만이라도 적는다(〔A-21〕). spec(FR-023 · FR-026 · :424)은 고치지 않는다(〔80-2〕 · 〔80-3〕) | §4-1 · §4-2 · §0-5 #13 · #14 |
| C-17 | 렌더 불변 문서 정정(PR-A) | `clusters/oci-k3s/apps/platform-authentik.yaml` 머리 주석의 「현재 상태(T041 시점) … 렌더 결과 0개」를 T080 상태로 · `platform/README.md`:28의 뼈대 목록에서 authentik을 뺀다 | 주석이 렌더와 어긋나면 운영자가 잘못 읽는다(T075 문서 정합 선례 — gitops `cb3ba13`). Application 파일은 classify skip(`*-prod.yaml` 아님) | D8 PR-A |
| C-18 | identity 하네스 보정(r1 — P-14) | U-1 결과를 따른다(권고 (나) — D12). 짝 하네스를 먼저 고쳐 빨강을 본다 — S01-1(머리 주석 필수 문자열)도 함께 고친다 | t077:359 · :390 · :431(VD-T080-a 「하네스 → 상수」 순서) · `tests/scripts/identity-tests.tests.ps1`:1094(S01-1이 머리의 `6 passed, 12 failed, 4 skipped`를 고정한다 — 〔A-10〕) | D12 · 커밋 ②′ |
| C-19 | G2 뒤 관찰 셋(r1 — P-13) | 컨트롤러(agent-view · 운영자 창): `identity.tests.ps1` 1회(줄마다 §1-1 표와 대조) · `node e2e/lib/launch.mjs live-red` 1회(reach 분류 변화 기록만) · 엣지 `/` ≠ 52x · `HEAD /setup` 503(공개) · `GET /` Location 꼴 · adminpath 변형(낮은 우선) + 그 옆 사실 한 줄(내부 jt-* → 9000 경로는 Access 밖 — 측정 아님) | t042-audit-report.md:35 · bn:243(오리진 점검) · 〔브리프 §4-8〕 · 〔B-7〕 ③ | D11 |
| C-20 | 블록 자리 · 이름(r1 — P-9 · P-10 · r2 — P-20 · P-24) | `specs/003-platform-foundation/design/t080-blocks/`: `r1-kv-judge.ps1`(블록 R) · `w1-kv-seed.ps1`(블록 W) · `rv1-pw-reveal.ps1`(블록 RV — akadmin 비밀번호 꺼내기 · 블록 R과 따로 부른다 · r2) · `s0-settings-judge.ps1`(블록 S0 — 판정 · 쓰기 0) · `s1-settings-apply.ps1`(블록 S1 — PATCH · 되읽기) · `p1-ip-probe.ps1`(블록 P — 모드 `judge` · `probe` · G2 뒤 VD-T080-ip) · `v1-observe.ps1`(블록 V — 모드 `g1` · `g2` · `ip-probe` · `ip` · 에이전트 · agent-view · 비밀 0) · `harness.ps1`(모의) · `README.md` | t075-blocks · t076-blocks 선례(블록 = 저장소의 검토된 파일 · 실행은 그 절대 경로) | D7 · C-22 |
| C-21 | 기록 자리 | 라이브 원문 = `.superpowers/t080/live/*.md`(gitignore) → bn 「## T080」(수 · 이름 · 상태만) · 런북 `docs/runbooks/bootstrap.md` §3 T080(절차) · §4 T080(시드 기록 칸 — 경로 · 버전 · 시각 · 값 0) · 학습 로그 `content/tmp/003-t080/<YYYY-MM-DD>.md` | t075 선례 · AGENTS.md Conventions(학습 로그) | D13 |
| C-22 | 커밋(모노레포)(r1 — P-14 · r2 — P-23) | ① 설계 확정(`design/t080-design.md` · 계약 선적용 gr · hna · np:112 용도 · build-notes 「## T080」 머리 + 이어받는 대기 목록 한 줄) ② 블록 · 모의 하네스 · 런북 §3 T080 절차 — **운영자 실행 · L2 전** ②′(**항상** · **PR-B를 열기 전**) gr 「(T080)」 줄 Ingress 단계 `g2` + (U-1 (나)) identity 하네스 보정 D12 — U-1 = (다)면 D12를 (다)의 꼴(SKIP 문구)로 다시 적어 같은 커밋에 싣는다 (③-pre) Q6 = A일 때만: hna:45 · 〔80-16〕 문구 → `infra/cloudflare/security.tf` → plan · apply 기록(L18 — 계약 먼저) ③ 마감(tick · bn 「T080 결과」 · 런북 §4 기록 칸 · VD 결과에 따른 상수 · 문서 정정 · Q6 답에 맞춘 hna:45 문장(B · C일 때) · 학습 로그) | 과제 단위 커밋 관례 + 「계약 먼저」 · 「검토된 블록 = 커밋된 파일」(t075 조각 커밋 선례). push는 커밋마다 사용자 확인 뒤. Q6 답이 무엇이든 hna:45를 답에 맞게 고친다(〔A-14〕) | D13 · §4-1 |
| C-23 | T116 · `/finish` 인계(r1 — P-5 · P-14) | §5-2의 「bootstrap 정리」 표(순서 고정 — 6단계 복원 주의 포함)를 bn 「T080 결과」에 그대로 싣고, bn이 이어받는 대기 목록에 「T080 bootstrap 정리(Q4) — T116 · `/finish` 전 · 순서 = t080 §5-2」 한 줄을 넣는다(커밋 ① 머리부터). 검사 15의 단계 표식(C-8 ⓓ)을 T116이 `none`으로 바꾼다. report 위험 목록에 〔80-3〕 · 〔80-5〕 · 〔80-14〕. 복원 주의 줄은 T116이 `docs/runbooks/restore-drill.md` · `rollback.md`(T106 생성 · T114 완성)에 넣는다 | 결정 문서 Q4 「정리 항목을 T116(보안 마무리) · `/finish` 점검표에 올림」. tasks.md는 고칠 수 없으므로 인계는 bn · 검사 표식 · report로 남긴다(`/finish` SKILL에는 기능별 점검표 자리가 없다 — `.claude/skills/finish/SKILL.md`:26 「Next」). 대기 목록 한 줄은 마감 때 눈에 띄게 하려는 장치다(bn:5523 「UD-16(1회용 — `/finish` 전)」 꼴 · 〔A-16〕) | §5-2 · D5 15.4 · §1-4 |
| C-24 | VD-T080-a 정정 순서 | 어긋나면 짝 하네스 → `identity.tests.ps1` 상수 → `e2e/lib/reach.ts` → qs:94 순서. pub-5 존폐는 **T081 뒤**(provider 없이는 200이 나올 수 없다 — 〔R1v R7〕) | t077:359 · :390 · :431 | D11 · W-10 |
| C-25 | VD-T080-ip 꼴(r1 — P-9 · P-10 · r2 — P-24) | ① 사전(L1 — G2 전 · 컨트롤러 결정): (r2 — P-24) 블록 V `ip-probe`(측정 — P `probe`와 같은 급)가 `auth.`에 표식 경로 GET 1회(Traefik 404)를 하고 표식을 내면, 블록 V `ip`(판정 — GET 0)가 Traefik 액세스 로그의 그 줄을 프로세스 안에서만 읽어 `ClientHost` 사설/공인 · `CF-Connecting-IP` 있음/없음 두 분류만 낸다(Traefik 쪽 절반) ② G2 직후(L16): 블록 P `judge pre`(쓰기 0 — 준비 판정 · 기준 수) → 블록 P `probe`(표식 GET 1회 + akadmin 실패 로그인 2회 — 무작위 틀린 비밀번호 · 둘째는 `X-Forwarded-For: 198.51.100.23` · Vault 0) → 블록 V `ip`(그 표식 줄 분류) → 블록 P `judge post`(이벤트 `login_failed` 2건의 `client_ip`를 **분류만** — `forged` = 198.51.100.23 · `private` = RFC 1918 · `public` = 그 밖 · `unknown` · IP 값 0) | 〔브리프 VD-T080-ip〕. 값(운영자 공인 IP)을 기록에 남기지 않는다. r0의 「에이전트가 Traefik 로그에서 그 줄을 분류」는 검토된 블록 밖의 즉석 명령이었다 — 선례 명령(`infra/bootstrap/traefik-config.yaml`:155)은 줄 원문(ClientHost · CF-Connecting-IP)을 그대로 내고, 10분 창에는 다른 요청의 IP · 질의(UD-10 `/session/check` sub · sid)도 있다(〔A-5〕 · 〔B-10〕). ①은 사용자 결정 「G2 직후 측정」과 어긋나지 않는 사전 자료다 — Q6 자료가 G2 전에 반쯤 갖춰지고 G2 뒤에는 Authentik 쪽 확인이 남는다(P-10). 실패 로그인 2회는 akadmin 사용자명 · 그 IP의 reputation을 −2 낮춘다(만료 86400 s · T081 전에는 정책이 바인딩되지 않는다 — 추론) | D7-6 · D7-7 · D9 L1 · L16 · §3 |
| C-26 | tick 조건의 Q6 몫(r1 — P-14) | Q6 답을 받은 뒤 tick한다. **답이 무엇이든** hna:45 「(T080 보정)」 문장을 답에 맞게 고친다(§4-2 ⑧). 답이 A(표현식 확장)면 hna:45 · 〔80-16〕(FR-023 RL 범위 확장 편차) → `infra/cloudflare/security.tf` → 운영자 `tofu plan`(0 destroy) · apply · VD-T080-rl까지 **T080 안**에서 한다(조건부 커밋 ③-pre — 계약 먼저). B · C면 hna:45 문장만 커밋 ③에서 고친다. 사용자가 따로 하자면 그 답을 따른다 | 결정 문서 Q7(「G2 직후 VD-T080-ip → Q6 결정 · T080 tick → T081」) · infra.md:10 · 〔A-14〕(B · C로 답하면 커밋 ①의 「…사용자가 정한다」가 낡는다 · A면 security.tf 커밋 · FR-023 편차 · 순서가 빠져 있었다) | §1-4 · §4-1 · §4-2 ⑧ |
| C-27 | 첫 기동 실패 대응 | VD-T080-boot가 어긋나면(startupProbe 초과로 재시작 반복) 컨트롤러는 값을 바꾸지 않고 멈춘다 → 증거(로그 패턴 · 재시작 수 · 시각)와 U-2를 여쭌다 | 「새 편차가 있으면 tick 전 사용자 결정」 · 머지 = 배포 | §0-2 U-2 · §3 |
| C-28 | blueprint 자리표시 CM 꼴 | `configmaps-blueprints.yaml`에 ConfigMap 셋 — `data` 없음 · 라벨 `app.kubernetes.io/part-of: platform-authentik` · 리소스 wave "0". T081이 같은 이름으로 채운다(configMapGenerator로 바꾸면 `disableNameSuffixHash: true` 필수 — 이름이 values 안에 있어 kustomize nameReference가 고치지 않는다). (r1) 키 이름에 deny 낱말(SECRET_KEY · PASSWORD · TOKEN · BOOTSTRAP)을 쓰지 않는다(15.4) | Q9 a · 〔브리프 §3-5 함정 8〕(추론). `.yaml`로 끝나는 키만 적용된다(chart values `blueprints` 주석 · 실측) — 빈 CM = 적용 0 | D4-3 · 15.9 · 15.4 · §4-3 T081 |

### 0-4. 문면 · plan · 앞 설계와의 차이 정정 기록(승인 문면은 고치지 않는다)

| W | 파일:줄 | 지금 문면 | 정해진 값 · 사실 | 근거 |
|---|---|---|---|---|
| W-1 | tasks.md:216 · plan.md:17 | 「helm `authentik/authentik` 2026.8.0」 | 2026.8.7(차트 · 이미지) | Q2 · 〔80-1〕(= 편차 23 — t073:147) |
| W-2 | tasks.md:216 | 「기본값이 `verify-ca`이므로 반드시 명시」 | 문서 기본값 `verify-ca`(configuration.mdx:115–118) · **코드 기본값 `disable`**(ak `lib/default.yml`:24 — 실측) — 어느 쪽이든 명시해야 한다. kustomization 주석에 둘 다 적는다 | 〔브리프 D-10〕 · 〔80-10〕 |
| W-3 | tasks.md:216 | Ingress · 이벤트 보존 90일까지 Application 하나 | G1(Ingress 0) → G2(Ingress). 보존 90일은 env · blueprint 경로가 없어(blueprint schema에 tenant 모델 없음 — 〔R2v〕) **시스템 설정**(블록 S1 · API)이다. G1 기동부터 PATCH 전 이벤트는 365일로 남는다(만료 시각은 생성 때 정해진다 — ak `events/models.py`:65–72 · §0-5 #16) | Q3 · C-14 · 〔80-6〕 · 〔80-7〕 |
| W-4 | tasks.md:216 | 「`blueprints.configMaps` 참조」 | 참조하려면 CM이 있어야 한다(optional 없음) → 빈 자리표시 셋을 T080이 만든다 | Q9 a · C-28 |
| W-5 | spec.md:424 | 「`auth.`(… `/if/admin`·`/api/v3`는 Access 앱 `auth-admin`)」 | Access는 `/if/admin/*`만(FR-026 · spec:266 · hna:45 · T011) · `/api/v3/*` 공개 | 〔브리프 D-1〕 · 〔80-2〕 |
| W-6 | spec FR-023 · hna:45 | 보상 통제 「Rate Limiting(`/if/flow/*`)」 | 표현식(security.tf:11–13)은 경로 `/if/flow/*`(SPA)만 덮고 자격 제출 `auth.` `/api/v3/flows/executor/*` POST는 덮지 않는다 — Q6 측정 뒤 결정 · 그 사이 받아들인 위험 | 〔브리프 D-7〕 · Q6 · C-16 · 〔80-3〕 |
| W-7 | hna:25 | 공개 경로 「`/application/o/*` · `/if/flow/*` · `/if/user/*` · `/.well-known/*` · `/api/v3/*`」 | Ingress `/` 전체 → 같은 호스트에서 `/source/oauth/callback/*`(T081 소셜 콜백) · `/static/*` · `/ws/*` · `/-/health/*` · `/setup`(설정 완료 뒤 503 — OOBE)과 그 밖의 경로(`/outpost.goauthentik.io/*` 등 — `/` 전체라서)도 공개다 | 〔브리프 D-11〕 · 〔R2 §4〕 · C-16 · 〔80-4〕 · §0-5 #13 |
| W-8 | research.md:2352 · :2362 · :2403 · :2557 · :2591 | R7 예시(`/etc/cnpg-ca` · user `authentik` · host `.cluster.local` · access 15분 · forwardAuth `authentik-server.authentik.svc` 80 · Argo Dex) | 정본 = 이 설계 · T081 · T084 문면과 계약: `/etc/pg` · `authentik_owner` · `pg-main-rw.data.svc` · forwardAuth `authentik-server.identity.svc:9000`(T084) · Dex 없음 | 〔브리프 D-3〕 |
| W-9 | hna:95 · plan.md:196(A13) | 「FR-046 예외 2: OIDC issuer/JWKS」(넓음) | 예외 2 = Argo CD · Vault의 OIDC discovery 둘뿐(hna:25 · np:133–135) · pod JWKS = svc DNS 9000 | 〔브리프 D-6〕 · 〔80-15〕(r1 — report 편차로도 남긴다 · C12 · 〔A-17〕 ①) |
| W-10 | t077-design.md §1-2 pub-5 행 · 〔77-13〕 | 「T080(상수 확정 …)」 · 「없으면 T080 정정 노트로 pub-5를 지운다」 | provider가 없으면 200이 나올 수 없다 → 존폐 판단은 **T081 뒤**(T080은 G2 뒤 그 404 분류만 — U-1) | 〔R1v R7〕 · C-24 · 〔80-9〕 |
| W-11 | t086:83 · :951 · :994 · :1013 · t091:244 · :1310 · t092:332 · :841–842 · :1695 | provider · 전용 invalidation 흐름 · post-logout · scope `tenant` · `WEB_BFF_CLIENT_ID`를 「T080」에 둔다 | tasks:217 경계대로 **T081**이다(T080은 provider · 흐름 · scope를 만들지 않는다) | 〔브리프 D-4〕 · C11 |
| W-12 | t077-design.md:295 | T078 라이브 빨강 관찰 = 「T080 배포 전」 | 2026-12-03 관찰 · tick 끝(bn:6110–6112 · `e59e3f5`) — G1은 T078 단언 결과를 바꾸지 않는다(〔R1v M10〕) | 기록 |
| W-13 | dm.md:191(§9 Stage/Flow) | 「…, recovery」 | tasks:217 「recovery·enrollment 흐름 없음(SP-2)」 · np:130 — T081 몫 | 〔브리프 D-5〕 |
| W-14 | gitops `platform/traefik/README.md`:35–39 · :142–143 · :170–215 · :400–415 · 모노레포 bootstrap.md:370 · :374(r2 — P-36) | 엣지 생존 판정 = `auth.joshuatech.dev` 404(Traefik no-router) · :374 「edge `auth` 404는 "장애 없음" 판정에만 쓴다」 | G2 뒤 `auth.`는 Authentik이 답한다(`/` = 302 · `/-/health/live/` = 200 · 모르는 경로 = Authentik 404) → 판정을 「오리진이 만든 응답(200 · 302 · Authentik 404) · 52x 아님」으로 고친다(PR-B · 마감 커밋). (r1 — P-14) 같은 판정 문구가 있는 모노레포 `infra/bootstrap/traefik-config.yaml` · `tests/infra/traefik-config.tests.ps1` 쪽은 W-17로 따로 적었다(권고 = 고치지 않음) | 〔R2v · R3v M6〕 · C-19 · 〔A-11〕 |
| W-15 | gitops vyml:475–477 · `tests/README.md`:47 · :49 | 「helm 차트 넷 · 약 9분 20초」 · (r1) :49 「오늘의 차트 넷은 결정적이다」 | 오늘 helm 디렉터리 6 · PR-A 뒤 7 — :47 · vyml은 C-10 공식으로 다시 적는다(PR-A). (r1 — P-14) :49는 **고치지 않음**(권고 — 기록만): authentik 렌더도 결정적이라(같은 입력의 렌더 셋 — r0 · 비판 B · r1 — sha256이 같다) 문장의 뜻은 그대로 맞고, 「넷」이라는 수는 T080 전부터 낡은 표현이다(helm 디렉터리 6) | 실측 · 〔R1v M4〕 · 〔A-11〕 ④ |
| W-16 | dm:159 | `secret_key` · `bootstrap_password` · `bootstrap_token` | 그대로 쓴다(Q4 — 보정 0). 브리프 권고 (나)(해시 · 별도 경로 · 토큰 없음)는 택하지 않았다 — 위험은 §5-1 R-1(r1 — 사본 범위) | Q4 |
| W-17 | (r1 — P-14) 모노레포 `infra/bootstrap/traefik-config.yaml`:139 「443 생존 판정은 edge auth 404 로」 · :40 · :143 · :152의 `auth.` `/__probe-404` 탐침 · `tests/infra/traefik-config.tests.ps1` doc-15 · doc-19(머리 문구 고정 — :22 · :237 · :260) | G2 전 기준의 문구 | G2 뒤 `auth.` `/__probe-404`는 Authentik 404가 된다 — 여전히 4xx라 액세스 로그에 남고 AOP · ClientHost 탐침은 그대로 쓸 수 있다 · 「edge auth 404 = 생존」도 「오리진 응답 · 52x 아님」의 한 꼴로 맞다. **고치지 않음**(권고) — 노드 사본(`server/manifests/`)이 바이트로 같아야 하고 시험이 문구를 고정한다. 고친다면 traefik-config.tests를 함께 돌고 노드 사본을 다시 놓는다(운영자) | 〔A-11〕 ①–③ |
| W-18 | (r1 — P-14) t073-design.md:2306 VD-T080-1 | 과제 T080 · 통과 기준 「jt-dev pod에서 `:9000/api/v3/` 도달」 | T080은 렌더(15.1) · 라이브 `get svc` 포트까지 본다. 실호출(jt-dev pod에서 도달 — JWKS · revoke)은 **T083**으로 시점을 옮긴다 | §3 VD-T080-1 · 〔A-17〕 ② |
| W-19 | (r1 — P-14) bn:5659 UD-7a (ㄱ) | 「RP-Initiated Logout · User Logout 단계 — T080 · T081 VD」 | T080은 흐름 · provider를 만들지 않는다 → **T081**(W-11과 같은 경계) | C11 · 〔A-17〕 ③ |
| W-20 | (r1 — P-14) dm:213 | 「Blueprints는 YAML 파일로 ConfigMap 마운트, `authentik_blueprints` 라벨로 자동 적용」 | 2026.8.7 차트는 `blueprints.configMaps`를 worker `/blueprints/mounted/cm-<이름>`에 마운트하고 worker가 파일을 발견 · 해시가 바뀌면 다시 적용한다(라벨 기반 아님 — 추론 · ak `blueprints/v1/tasks.py`:163–187) → T081 인계 한 줄 | 〔A-23〕 ⑨ · §4-3 T081 |

### 0-5. 설계 확정 때 사용자에게 알릴 것(계약 선적용 커밋 ① 전 · 「명시 확인」 행은 답을 받고 나머지는 이견만 받는다)

| # | 항목 | 한 줄 | 뜻 변경 · 명시 확인 | 자리 |
|---|---|---|---|---|
| 1 | ES 셋 | `authentik-db-owner` · `authentik-secret-key` · `authentik-bootstrap`(bootstrap을 따로 떼어 개발 마무리 정리를 쉽게) | — | C-1 |
| 2 | CPU requests | server · worker 각 100m(문면 밖 · 노드 A CPU 요청 64 % → 74 %) | — | C-4 |
| 3 | akadmin 메일 | `contact@joshuatech.dev`(대표 메일 규칙 · 메일 발송 0) | — | C-6 |
| 4 | **akadmin 비밀번호 생성 · 꺼내기**(r1 — P-3 · r2 — P-20 · P-36 · r3 — P-46) | 세 값 모두 블록 W RNG(비밀번호 = 36바이트 → base64url 48자 — §0-1 Q4 · Q7 「강한 무작위」 문면 그대로) · 로그인 · TOTP 등록 · T116 교체 때 블록 RV가 비밀번호를 클립보드에 잠시 올린다(클립보드 기록 · 클라우드 동기화가 켜져 있으면 멈춤 · `done` 또는 120 s 뒤 비움 · 화면 · 기록 0) · 토큰을 붙여 넣는 블록은 모두 같은 점검으로 시작한다(R · W · RV · S0 · S1 · P — 켜져 있거나 설정을 읽지 못하면 멈춤 · 그룹 정책 값이 있으면 정책이 이긴다 · 값이 없으면 기본 꺼짐) · 운영자 비밀번호 관리자에 사본 0 | **명시 확인** — 새 운영 규칙 셋(블록 RNG 생성 · 클립보드 꺼내기와 토큰 블록 공통 점검 · 비밀번호 관리자 사본 0) | C-7 · D7-1 · D7-3 · D7-3a |
| 5 | 검사 15 AK 보강(r3 — P-41 · P-43 · P-44 · P-45 · P-48 · 확정 — P-50 · P-51) | env 리터럴 비밀 · `optional` 금지 · ES 짝 · 존재 단언 · `envFrom` 정확 · ConfigMap 키 deny · bootstrap 단계 표식(T116이 끈다) · blueprint CM 존재 · Service 노출 필드(렌더의 모든 Service) · 렌더 객체 (group, kind, ns, 이름) 정확 집합(모든 객체 ns = identity) · Ingress 단계 표식(PR-B가 `g2`) · Ingress spec 키 · 어노테이션 키 · replicas · resources(15.12 — 과제 문면 · Q8) · 볼륨 · 마운트 정확 집합(15.13) · 차트 tgz 기록값(15.0 — https만) · env 이름 · 비밀 짝 · 차트 Secret 키 정확 집합(판마다 한 줄인 기록값) · ExternalSecret data 정확 표(이름 · target · secretKey · key · property — `dataFrom` · `target.template` 0 · target 키는 name · creationPolicy(`Owner`)뿐) · 컨테이너 꼴(Deployment마다 하나 · initContainers 0 · command 없음 · args · lifecycle 0 · 프로브 처리기는 렌더 꼴 그대로 — 시간 값은 묶지 않음) · 이미지 digest 기록값 · host 이름공간 · hostPort | — | C-8 · D5 |
| 6 | **15.11 검사 범위**(r1 — P-7 · r2 — P-18 · r3 — P-43) | `vault-platform` ES가 `platform/authentik`(· 자식)을 읽는 자리 = `platform/authentik` 렌더만 · `platform/db/authentik/owner` = {cnpg-databases, authentik}만 · 그 경로(· 자식)를 `dataFrom`으로 잡는 ES 0 — Q4 완화 「Secret 읽기 범위」의 기계 쪽(저장소 렌더 전체를 본다 — Q10 목록 밖). 키는 정규화(빈 마디 · `.` · `..`) 뒤 비교하고, `vault-platform` ES 키에 그런 마디가 있으면 저장소 어디서든 FAIL이다 — 사실상 저장소 전체 규칙(오늘 걸리는 ES 0 — 2026-12-03 gitops 실측) | **명시 확인** — 검사 범위가 `platform/authentik` 밖으로 넓어지고, 키 꼴 규칙은 저장소 전체에 걸린다 | C-8 ⓙ · D5-2 15.11 |
| 7 | render-diff 한도 | 15 → 25분(required 아님) | — | C-10 |
| 8 | PR 셋 순서 | PR-A(G1) → PR-B(G2) · PR-C(sourceRepos · 관문 승인 1회)는 PR-A 뒤 아무 때나 · PR-A를 열기 전 커밋 ① push · PR-B를 열기 전 커밋 ②′ push · PR-B도 자기검사가 돈다(단계 표식) | — | C-11 |
| 9 | **스냅샷 범위 해석**(C-12) | PR-A만 필수(블록 W 뒤 · L7 머지 전 24시간 안 `platform-backup.sh --pre-upgrade` + CNPG 최근 백업) · PR-B는 helmCharts 블록이 바이트 그대로면 「해당 없음」 — C14 문면 「helmCharts kustomization을 건드리는 PR마다」보다 좁힌 해석(PR-B는 같은 파일의 `resources` 한 줄을 바꾼다) | **명시 확인** — 결정 문면보다 좁힌 해석 | C-12 |
| 10 | PR-A 머지 조건 | 12-10 04:00 KST 뒤 · 12-06 창 사후 확인(Argo CD 판 기록) · 이미지 digest · 차트 index digest · attestation **필수**(서명 주체 고정) · L5 ≤ 24h · 머지 뒤 1시간 agent-view 창 | — | C-13 |
| 11 | 보존 설정 방법(r3 — P-39 · P-43) | UI 대신 API 블록 — S0(판정) → S1(PATCH · 되읽기) → S0 — UI는 TOTP용 선택 · 401 · 403(토큰 미인식) = STOP(G2 금지) · OOBE 선점 신호에 akadmin `login` 이벤트 수(운영자의 첫 UI 로그인 전까지 — 그 뒤 S0는 비밀 아닌 표식을 켜고 수를 정보로만 낸다) | — | C-14 |
| 12 | Ingress 범위 | `/` 전체 하나 · 이름 `authentik` · 어노테이션 둘 | — | C-15 |
| 13 | **hna:25 공개 경로 표현**(C-16 · r3 — P-38) | 열거(대표 경로) → 「`/if/admin/*`(Access) 밖 전부 공개」로 뜻이 바뀐다 · 비고 「Authentik 자체 보호(Reputation 정책·MFA)」에 「T081 블루프린트 뒤에 선다 — G2부터 T081까지의 보상 통제는 아래 「보상 통제:」 줄(:45)의 T080 보정 문장대로다」 단서(그 문장 = hna:45 보상 통제 넷 가운데 서 있는 것은 Rate Limiting(`/if/flow/*` — SPA 경로만)뿐 · `platform-admin` WebAuthn · Reputation 바인딩 · 서비스 계정 권한 한정은 T081 · T083 몫 · 그 사이 관리 UI는 Access(`/if/admin/*`)에, 로그인은 강한 akadmin 비밀번호에 기댄다 — #17) | **명시 확인** — 계약 뜻 변경 | C-16 · §4-2 ③ ④ |
| 14 | 계약 보정 나머지 | hna:45(RL 공백 · G2–T081 보상 통제 · Q4 토큰 사본) · np:112 용도 「Authentik 업데이트 확인」(정책 변화 0) · gr 허용 목록 행 · 「(T080)」 줄(15 AK 정본 · 단계 표식 둘) | — | C-16 · §4-2 |
| 15 | **Q4 받아들인 위험의 범위**(r1 — P-5 · r2 — P-19 · r3 — P-47) | 토큰 사본에 **DB `authentik` 평문 → CNPG 베이스 백업 · WAL(보존 30일 + 버킷 이전 판 60일 ≈ 90일)**과 **플랫폼 백업 버킷(K3s 번들 = Secret과 그 복호 키 · ≈ 67일 / Vault 스냅샷 ≈ 90일 — 둘 다 age 암호화 · L5 스냅샷은 블록 W 뒤라 bootstrap 둘도 들어간다)**이 더해지고, K8s Secret을 읽는 주체는 **클러스터 전 Secret 권한 컨트롤러**(ESO · cert-manager · CNPG operator — 전 ns `pods/exec`라 worker env도 읽는다 · barman 플러그인 — 각 README 권한 표) · **인터넷에 닿는 둘** — argocd-server(전 ns 전 리소스 get · delete · patch — 공개 호스트 `argo.` 뒤 · 상류 install.yaml 원문)와 Traefik(K3s 묶음 차트 — 전 ns secrets get · list · watch · 추론 → 운영자가 관리자 kubeconfig로 확인해 기록만 · VD-T080-rbac) · Reloader(identity) · Argo 애플리케이션 컨트롤러(전 리소스 `*` — 원문) · 관리자다. 정리 이전 시점의 DB · Vault · K3s 번들을 복원하면 토큰 · 옛 비밀번호 해시 · ES · Secret이 되살아난다 → 「정리됨」 = 토큰 삭제 + 복원 절차 보정(가장 긴 백업 ≈ 90일이 만료될 때까지 조건부). 결정(Q4)은 그대로 | **명시 확인** — 받아들인 범위가 넓어진다 | R-1 · §5-2 6 · 〔80-5〕 |
| 16 | **보존 설정 전 이벤트 365일**(r1 — P-4) | G1 기동 → 블록 S1 PATCH 사이 이벤트는 365일 남는다(spec:349 「Authentik events 90일」과 편차). 권고 = 수용 + 수 기록(블록 S0 출력 둘: 가장 새 이벤트 `expires − created` 일수 분류 · `expires` > now + 300일 이벤트 수) · 대안 = 운영자 정정(`ak shell` 일괄 — 추론 · VD) | **명시 확인** — 승인 문면과의 편차 | VD-T080-retention · 〔80-6〕 · R-15 |
| 17 | **Q7의 대가 범위**(r1 — P-1 · r2 — P-22 · P-25) | G2부터 T081까지 hna:45 보상 통제 넷 가운데 셋(`platform-admin` WebAuthn · Reputation 바인딩 · 서비스 계정 권한 한정 — T081 · T083 몫)이 없고, 서 있는 것은 Rate Limiting(`/if/flow/*` — SPA 경로만)뿐이다. 그 사이 관리 UI는 Access(`/if/admin/*`)에, 로그인은 강한 akadmin 비밀번호(+ 선택 TOTP)에 기댄다 — R-3 · 〔80-14〕 · hna:25 · :45 문구에 받아들인 위험으로 적는다(결정 그대로) | **명시 확인** — 받아들인 범위가 Q7 질문 때 보인 대가(기본 흐름 MFA SKIP · `show_matched_user` true)보다 넓다 | R-3 · §4-2 ③ ④ |
| 18 | T083에 akadmin 비활성화를 넘기지 않음(r3 — P-43) | akadmin 비활성화는 사용자가 정하지 않은 일이고 Q4(개발 마무리까지 토큰 사용)를 T083에서 뒤집는다(2026.8.7은 비활성 사용자의 토큰을 거부한다) — 인계하지 않는다. 사실만 기록 · 원하면 T083 전 질문 후보 · 금지: akadmin 삭제 · 쓸 수 없는 비밀번호(Setup 플래그가 참인 한 OOBE는 다시 열리지 않지만 보수적으로 둔다) | — | §4-3 T083 · §5-2 |
| 19 | 내부 경로 위험 등급 | R-5 = 중(jt-dev · jt-prod 모든 파드 → identity 모든 파드 9000 — Access · AOP · 엣지 RL 밖 · XFF 위조) · 완화 = 기록 + 인계(NP podSelector를 server로 = T084 또는 SP-2 · 신뢰 CIDR = Q11 · T081 자료) | — | R-5 · §4-3 |
| 20 | 블록 P · V ip(r3 — P-43) | G2 직후 P judge → P probe(실패 로그인 2회 · reputation −2) → V ip(로그 분류 둘) → P judge · L1에서 Traefik 쪽 절반을 먼저(V `ip-probe` 표식 GET 1회 → V `ip` 분류 · 공개 호스트 요청 1회 = 4xx 유발 측정) | — | C-25 |
| 21 | Q6 = A면 · 갈래별 후속 | RL 확장까지 T080 안에서 끝내고 tick(계약 → security.tf → plan · apply) · 답이 무엇이든 hna:45 문장을 답에 맞게 고친다 | — | C-26 |

- 「명시 확인」 일곱 행(#4 · #6 · #9 · #13 · #15 · #16 · #17)은 답을 받는다(권고 그대로면 「네」 한 번). 나머지는 이견만 받는다(r2 — P-25: #17을 더했다).
- (확정) 일곱 행 모두 확인을 받았다(2026-12-03 — 권고 그대로 · 확인한 문구 = 판정 P-38 · P-46 · P-47을 반영한 r3 꼴 · 결정 정본 「설계 확정 사용자 확인」). 마지막 검증과 판정 P-50–P-52는 일곱 행의 문구를 바꾸지 않는다. #5에 더한 두 마디(ES data 표의 target 키 · 컨테이너 꼴의 `lifecycle` 0과 프로브 처리기 꼴 — P-50 · P-51)는 이견만 받는 행의 검사 목록이다.
- (r3 — P-43 a) 「한 줄」 칸에는 판 비교 · 표지를 두지 않는다. 「항목」 칸의 r · P 표지는 추적용이고, 사용자에게 보일 때(§5-3 ⓪) 뺀다.
- 이 표 밖 — 계약 · 규칙에 새로 들어가는 문장(§4-2)은 커밋 ① 전에 원문 그대로 보인다.

## 1. AC 대응과 합격선

### 1-1. 과제 ↔ AC ↔ 합격선

| 과제 | AC · FR · SC | 산출 | 초록 |
|---|---|---|---|
| T080 | US4 AC1의 전제(spec:104 「Authentik이 `identity` 네임스페이스에서 Healthy」) · FR-022(:262 — 설치 · DB `authentik` · `SSLMODE=verify-full` · `SSLROOTCERT` 개별 env) · FR-026(:266 — `/if/admin/*`만 Access · `/api/v3` 공개 — G2) · FR-023 보상 통제 일부(:263 · hna:45 — Q6) · FR-010(:244 — 단일 sync-wave 표 · 리소스 wave) · 이미지 digest(gr:86 · infra.md:21) · securityContext 4항목(np:27 · gr:56 — FR-045 :297은 NP 정본 조항) · FR-017(:254 — DB 비밀 흐름) · spec:349(보존 90일) · FR-046 예외 범위(pod는 svc 9000 — VD-T080-1) | gitops PR-A(검사 15 · 허용 목록 · 포트 키 · render-diff 한도 · `platform/authentik/` · 문서) · PR-B(Ingress · 단계 표식 · 문서) · PR-C(sourceRepos) · 모노레포 계약 보정(gr · hna · np:112 용도) · 블록 R · W · RV · S0 · S1 · P · V + 모의 하네스 · 런북 §3 · §4 T080 · (U-1 (나)) identity 하네스 보정 | G1: 합격선 6–10 · G2: 합격선 11–15(T078 U-1 (가) · (나) `11 passed, 7 failed, 4 skipped` · (다) `11 passed, 4 failed, 7 skipped`). 소셜 · 흐름 · provider · 교환(AC1–AC2의 나머지)은 T081 · T083–T085다(§1-6) |

- 과제 조항 대응(브리프 §2-1의 15개)은 D4 · D5 · D10 · D11 · W 표에 자리가 있다. r1에서 빠졌던 하나를 채웠다: 조항 #8 「server/worker replicas 1 requests 512Mi」와 Q8 limits는 15.12 · 합격선 5가 판정한다(〔A-6〕).

**합격선**(1–16을 모두 채워야 tick — §1-4)

PR-A(빌드 · CI)
1. **자기검사 빨강 → 초록**(D5 · 빌드 조각 ①–③): 조각마다 `VALIDATE_TESTS_ONLY=<사례 id>`로 영향 사례만 돈다. 처음은 빨강(새 사례가 기대하는 `+[PASS] 15 AK` · `+[FAIL] 15.n` · 12.1 · 5.4 줄이 없다 = 검사 부재)이고, 구현 뒤 초록이다. 사례 id · 조항(D5-4 「조항」 열) · 끝 줄 · 종료 코드를 build-notes에 적는다.
2. **로컬 전체 검사**(worktree — 조각 ④ 뒤 1회): `bash tests/validate.sh --root <worktree>` → `[PASS] 12.1 HELM-repo`(사용 목록에 authentik) · `[PASS] 5.4 POL-port` · `[PASS] 15 AK — platform/authentik (rendered): …`(15.11 · 15.12 · 15.13 · 15.0 · 15.5 기록값 · 객체 · env · 차트 Secret 키 정확 집합 · (r3) 객체 group · ns · ES data 표 · 컨테이너 꼴 · 마운트 정확 집합 · (확정) ES target 키 · 프로브 처리기 · `lifecycle` 0 포함) · FAIL 0 · WARN은 PR 전 main 트리와 같은 줄(새 WARN 0 — 4b는 블록 표기라 이 차트를 보지 않는다 · 5.4c 후보 잎 `servicePortHttp` 9000 · `postgresql.port` 5432는 identity 정책 포트에 있다 — vsh:794 · 실측 대조).
3. **gitleaks**: worktree 트리(새 픽스처 포함 — `checksum/secret` 저엔트로피 표식 · 리터럴 사례 값도 표식) `no leaks`. 픽스처 gitleaks는 조각 ①에서 먼저 돈다(〔A-7〕).
4. **CI**(PR-A): `validate`(자기검사 포함 — job 30분 한도 안 · 추정 ≈ 24분 54초 · D5-4) 성공 · `prod-approval` 성공(classify skip) · `render-diff` 코멘트 = 디렉터리 `platform/authentik`(main = 렌더 0객체 뼈대) 추가 10객체(ConfigMap 3 · Deployment 2 · ExternalSecret 3 · Secret 1 · Service 1) · directory source `clusters/oci-k3s/apps`는 주석만 바뀌어 객체 변경 0 · 그 밖 디렉터리 변경 0 · 렌더 실패 0. 머지 뒤 main push `validate` 성공.
5. **렌더 사실 대조**(렌더 코멘트 · 로컬 렌더): D4-6 표의 사실과 하나하나 같다 — 이미지 · 포트 · Service `type: ClusterIP` · 포트 집합 둘 · automount · securityContext · env · `envFrom` = [secretRef `authentik`] ×2 · 마운트 · 볼륨(secret `pg-main-ca` · worker CM 셋) · 어노테이션 · **replicas 1 ×2 · requests memory 512Mi · cpu 100m · limits memory 1Gi / 1536Mi · CPU limit 없음**(r1 — 〔A-6〕).

G1(라이브 — D9 L-단계)
6. **시드**: 블록 R `r1=absent`(+ `owner: present(keys=password,url,username …)`) → 블록 W `w1=PASS kv/platform/authentik v1 keys=3 readback=match password=rng48` → 블록 R `r1=present(keys=bootstrap_password,bootstrap_token,secret_key, version=1)`.
7. **배포**(머지 뒤 ≤ 15분): Application `platform-authentik` = `Synced` · `Healthy` · operation `Succeeded` · ES 넷(셋 + `pg-main-ca`) Ready=True · Deployment 둘 1/1 Available · 재시작 수 기록(0 기대 — 어긋나면 C-27).
8. **에이전트 점검**(블록 V `g1` — 머지 뒤 ≤ 1시간): `cluster.tests.ps1` = 머지 전과 **같은 판정**(PASS/FAIL/SKIP 갈래 그대로 · 수가 든 PASS 줄은 수 변화를 기대한다 — 예: ES 수 +3 · 〔B-16〕 ⑦) + argo-1 PASS · np-7 PASS(PSA 위반 이벤트 0) / OOBE: `GET /`의 Location ≠ `/setup`(1차) · `HEAD /setup` = 503(2차) / `/-/health/live/` · `/-/health/ready/` = 200 / bootstrap 판정(worker에서 `Configuring`이 있는 **가장 이른 컨테이너** 로그 — `Configuring authentik through bootstrap environment variables` ≥ 1 ∧ `Tenant is already setup, skipping` = 0 ∧ `Blueprint invalid` = 0 ∧ `Failed to apply bootstrap blueprint` = 0 · (r2 — P-34) 첫 파드가 교체됐으면 `[env] first-pod-replaced` → 블록 S0 판정) / 로그 패턴 수(migrate 시작 · 끝 · `permission denied` · extension 오류 0 · 블루프린트 오류 0 · TLS · 인증서 오류 0 · kube 접속 시도 0) / `identity.tests.ps1` 끝 줄 = `6 passed, 12 failed, 4 skipped`(G1은 T078 결과를 바꾸지 않는다).
9. **관리 설정**(블록 S0 · S1): `s1=PASS 3/3`(`event_retention` = `days=90` · `avatars` = `initials` · `impersonation` = `false`) + 블록 S0 `post` PASS — 정보 줄(`base_url` = `https://auth.joshuatech.dev` · `version_current` = `2026.8.7` · 토큰 = `identifier` `authentik-bootstrap-token` 정확히 1(intent api · 만료 없음 — Q4) + 그 밖 토큰은 identifier 접두 · managed만(embedded outpost `ak-outpost-…-api`를 기대) · 서비스 연결(K8s 통합) 0 · OOBE 선점 탐지 PASS(akadmin email = 대표 메일 · is_active · `type=internal` 사용자 = {akadmin} · akadmin `login` 이벤트 0 — r2 · (r3 — P-39) 운영자의 첫 UI 로그인 전의 `pre` · `post`에서만 판정 — U-3 (가) · (나)로 UI에 들어간 뒤의 `post`는 표식 `JT_S0_UI_LOGGED_IN=1`로 `INFO login=<n>`) · 이벤트 `newest=d90`(`configuration_warning` 제외 · r2 — P-36: 두 번 `d365`면 `INFO newest=d365` · 그 밖은 `INFO other(<n>d)` — FAIL이 아니고 VD-T080-retention의 그 출력만 보류) · `events_365d=<n>` 기록).
10. **DB TLS · 연결**(운영자 psql — VD-T080-tls · conn): DB `authentik`의 `authentik_owner` 연결 전부 `ssl = t`(판 TLSv1.3) · 연결 수(유휴) 기록.

G2
11. **관문**(D10): 라이브 Traefik ≥ 3.7.18(롤아웃 셋 — observedGeneration · updated = replicas = available · Deployment selector로 고른 실행 파드의 `containerStatuses[].image` 태그 판 — r2 · P-32) · 합격선 6–10 통과 · 커밋 ②′ push(U-1 결과 · Ingress 단계 `g2`) · 차트 index digest 재대조 · PR-B CI 초록(자기검사 포함) · 렌더 코멘트 = `platform/authentik` Ingress 1 추가뿐.
12. **T078 줄**(머지 뒤 — 컨트롤러 · agent-view): `identity.tests.ps1` 끝 줄 = U-1 (가) · (나) `11 passed, 7 failed, 4 skipped` / (다) `11 passed, 4 failed, 7 skipped` · exit 1 · 줄마다 §1-2 「G2 뒤 기대」 표와 같다. 짝 하네스(바뀌었으면) `N passed, 0 failed` × 2.
13. **엣지 · 오리진**: `GET https://auth.joshuatech.dev/` → 302(52x 아님 — VD-T080-edge) · `HEAD …/setup` = 503 · 리다이렉트 꼴이 https(VD-T080-https) · `node e2e/lib/launch.mjs live-red`의 T077 reach 분류가 `[gate] authentik-absent until T080`이 아니다(기록만).
14. **IP 측정 → Q6**: L1 블록 V `ip-probe` → `ip`(Traefik 쪽 분류 둘 — r2 · P-24) + L16 블록 P `judge` · `probe` · V `ip`(분류만) → 사용자 Q6 답 → (A면 C-26까지).
15. **PR-C**: 운영자 관문 승인 · 머지 → 라이브 AppProject `platform` sourceRepos에 `https://charts.goauthentik.io` 없음 · `platform-argocd` Synced.

마감
16. **run-all · 위생**: `pwsh -NoProfile -File tests/run-all.ps1` 1회(실패는 알려진 기준선뿐) · CI 꼴 gitleaks staged 0 · `git status` = 지정 파일 · 스테이징 diff에 로컬 절대 경로 · 사설 IP · 비밀 꼴 리터럴 0.

### 1-2. 착수 전 기대(올바른 이유의 빨강) · G2 뒤 기대

**지금(2026-12-03)**

| 대상 | 지금 출력 | 증거 |
|---|---|---|
| T078 `tests/platform/identity.tests.ps1`(agent-view) | `6 passed, 12 failed, 4 skipped` · exit 1 — ing-1 · acc-1 · pub-1–5 · xchg-0 `[gate] … until T080` · fga-1–4 `[gate] Job jt-dev/authz-assert absent — … (T085)` · xchg-1 · 2 · man-1 · 2 SKIP | bn:6110 |
| 짝 하네스 `tests/scripts/identity-tests.tests.ps1` | `475 passed, 0 failed` × 2 | bn:6111 |
| Argo · 클러스터 | Application 25 Synced/Healthy(`platform-authentik` 리소스 0) · ns identity에 Deployment 0 | bn:6117 |
| e2e `live-red`(T077 · T079 reach) | `[gate] authentik-absent until T080` | `e2e/lib/reach.ts`:86 · t077 D9 |
| gitops vsh(새 `platform/authentik`을 넣고 검사 보강 **전**) | `[FAIL] 12.1 HELM-repo — platform/authentik/kustomization.yaml helmCharts #<n> 'authentik': repo 'https://charts.goauthentik.io' — (이름, 저장소) 쌍이 허용 목록에 없다(…)` · `[FAIL] 1 KUST — kustomize build 건너뜀: platform/authentik — 차트 출처 판정(12.1)에 걸렸다 …` · (r1 — P-14) `[FAIL] 13.0 RBAC-render — 렌더가 없는 kustomization 1개 [platform/authentik] — 빌드가 실패했거나 건너뛰었다(검사 1 · 12 참조). … (fail-closed)` · 검사 15 줄 없음. 그 밖의 렌더 완전성 FAIL(렌더에 기대는 다른 검사)은 조각 ⓪ 실측으로 확정하고, 이 목록 밖이면 멈춘다(잘못된 이유의 빨강) | 문구 꼴 = vsh:1297–1302 · :1471 · :3561(실측은 빌드 조각 ⓪이 worktree에서 한 번 — 끝 줄 · 종료 코드 기록 · 〔B-14〕) |
| vts 새 사례(D5) | 사례 FAIL — 기대 줄(`+[PASS] 15 AK` · `+[FAIL] 15.n`) 없음 | 빌드 조각 ① |
| 렌더 탐침 | G1 10객체 · G2 11객체 · kubeconform Invalid 0 · r1 · r2 · r3 값으로 다시 렌더해도 r0과 바이트까지 같다 | 증거 r0 · r1 · r2 · r3 |

- G1은 T078 줄을 바꾸지 않는다 — Ingress가 없어 `auth.` 경로는 여전히 Traefik 404 서명이다(합격선 8).

**G2 뒤 기대(U-1 (나) 기준 · 추론 — VD-T080-a가 확정)**

| id | G2 뒤 | 근거 |
|---|---|---|
| gate-1–3 · tool-1 · acc-2 · acc-3 | PASS(그대로) | — |
| ing-1 | PASS — `Ingress authentik has rules[].host auth.joshuatech.dev` | D4-4 |
| acc-1 | PASS — 엣지 302(Access 로그인) + `origin route present (ing-1: Ingress authentik)` | identity.tests.ps1:759–776 |
| pub-1 | PASS — `/api/v3/root/config/` 200 · `application/json` · 키 `capabilities` | ak `schema.yml`:23280–23296(익명 허용 `{}`) · :38516(`Config`에 `capabilities`) — 원문 실측 · 라이브는 VD-T080-a |
| pub-2 | PASS — executor 200 · JSON · `component` | 기본 블루프린트가 `default-authentication-flow`를 만든다(추론 — VD-T080-a) |
| pub-3 · pub-4 · pub-5 | FAIL `[gate] until T081 (provider identity-admin absent — Authentik 404 for GET <url>)` · (U-1 (가)면 `[product] 404 for GET <url> is not the Traefik no-router signature (<불일치>)` · (다)면 SKIP) | provider는 T081 · pub-5 존폐는 T081 뒤(W-10) |
| xchg-0 | PASS — `GET /application/o/token/` 405 · Location 없음 | VD-T080-a(추론) |
| xchg-1 · 2 · man-1 · 2 | SKIP(그대로) | — |
| fga-1–4 | FAIL `[gate] … (T085)`(그대로) | — |
| 끝 줄 | (가) · (나) `11 passed, 7 failed, 4 skipped` / (다) `11 passed, 4 failed, 7 skipped` · exit 1 | — |

- 이 표와 다른 줄은 「잘못된 이유의 빨강」이다 — 멈추고 원인을 보고(VD-T080-a) C-24 순서로 고친 뒤 다시 돈다. 고치는 것이 승인 시험의 상수면 그 diff를 사용자에게 보인 뒤 한다(〔80-11〕).

### 1-3. 초록이 되는 순서

| 대상 | 초록이 되는 때 |
|---|---|
| vts 새 사례(15 AK · 12.1 authentik · 5.4b authentik) | PR-A 조각 ①–③(검사 구현) |
| vsh 전체(PR-A 트리) · CI `validate` | PR-A 조각 ④ · CI |
| 모의 하네스(블록 일곱 — r2 블록 RV) | 커밋 ② 전(D7-9 — 하네스 사례 → 빨강 → 블록) |
| ES 셋 SecretSynced | 블록 W 뒤 PR-A 머지(Argo sync) |
| Deployment Ready · argo-1 · np-7 · OOBE 닫힘 · bootstrap 판정 | G1 머지 뒤(≤ 1시간 — 합격선 7–8) |
| 설정 3 · OOBE 선점 탐지 · DB TLS | G1 점검(블록 S0 · S1 · psql — 합격선 9–10) |
| vsh(PR-B 트리 — Ingress 단계 `g2`) | PR-B 조각 ⑤ · CI |
| ing-1 · acc-1 · pub-1 · pub-2 · xchg-0 | G2 머지 뒤(합격선 12) |
| e2e T077 · T079 reach | G2 뒤(다음 빨강 이유 = T081 — 사용자 · 흐름) |
| pub-3 · pub-4 · pub-5(존폐) · `$ProviderPending` 끔 | T081 |
| fga-1–4 | T082 + 검사 Job 렌더(T085) |

### 1-4. tick 조건

- 합격선 1–16을 모두 채웠다.
- §3 VD 표의 T080 행 결과가 build-notes 「T080 결과」에 있다(수 · 이름 · 상태만).
- Q6 답을 받았다(A면 C-26까지 끝 · 답이 무엇이든 hna:45 문장을 답에 맞게 고쳤다).
- (r1 — P-14) bn 「T080 결과」에 §5-2 정리 표(6단계 포함) · 〔80-3〕 · 〔80-5〕 · 〔80-14〕 후보가 실렸고, bn이 이어받는 대기 목록에 「T080 bootstrap 정리(Q4) — T116 · `/finish` 전 · 순서 = t080 §5-2」 줄이 있다(〔A-16〕).
- 새 편차(〔80-n〕 밖)가 생겼으면 tick 전에 사용자 결정을 받았다.
- tick = tasks.md T080 `[X]` 한 글자(spec VD 절차 밖이라 결과 줄을 붙이지 않는다 — `.claude/rules/specs.md`) · 커밋 ③.

### 1-5. report 편차 후보(`/finish`가 report.md 「편차」 · 「위험」으로 옮긴다)

| 번호 | 내용 | 근거 |
|---|---|---|
| 80-1 | 판 2026.8.0(tasks:216 · plan:17) → 2026.8.7 | Q2 · 〔T073 편차 23〕(t073:147) |
| 80-2 | spec:424 「`/if/admin`·`/api/v3`는 Access」 ↔ FR-026 · hna:45 · T011 — `/api/v3` 공개 | W-5 |
| 80-3 | **받아들인 위험** — FR-023 · hna:45의 Rate Limiting은 경로 `/if/flow/*`(SPA)만 덮는다 · 자격 POST(`/api/v3/flows/executor/*`)는 G2부터 Q6 결정까지 엣지 제한 없음 | Q6 · W-6 |
| 80-4 | hna:25 공개 경로 열거 보정(콜백 · 정적 · 웹소켓 · 헬스 · `/setup` · 그 밖 `/` 전체) | C-16 · W-7 |
| 80-5 | **받아들인 위험** — G2부터 개발 마무리(T116 · `/finish`)까지 만료 없는 superuser API 토큰(bootstrap)이 공개 `/api/v3` 앞에 있다. (r1 — P-5 · r2 — P-19 · r3 — P-47) 사본: Vault(판 이력) · K8s Secret(읽는 주체 — 클러스터 전 Secret 권한 컨트롤러 ESO · cert-manager · CNPG operator(전 ns `pods/exec` — worker env도) · barman 플러그인 · 인터넷에 닿는 argocd-server(공개 호스트 `argo.` 뒤 · 원문) · Traefik(K3s 묶음 차트 · 추론 — VD-T080-rbac) · Reloader(identity) · Argo 애플리케이션 컨트롤러(원문) · 관리자) · worker env · DB `authentik` 평문 → CNPG 베이스 백업 · WAL(≈ 90일) · 플랫폼 백업 버킷(K3s 번들 ≈ 67일 · Vault 스냅샷 ≈ 90일 · age 암호화). akadmin 비밀번호 평문은 Vault · K8s Secret · worker env(와 그 백업)에, 해시는 DB · 백업에 있다. 정리 이전 시점의 DB · Vault · K3s 번들 복원 = 되살아남 → 「정리됨」 = 토큰 삭제 + 복원 절차 보정(가장 긴 백업 ≈ 90일이 만료될 때까지 조건부) | Q4 · W-16 · R-1 · §5-2 |
| 80-6 | 보존 90일 = 시스템 설정(블루프린트 · env 경로 없음) · G1 기동부터 설정 전 이벤트는 365일 잔존 — (r1 — P-4) §0-5 #16 명시 확인의 답(권고 = 수용 + 수 기록 · 블록 S0 `events_365d`)을 함께 적는다 | W-3 · VD-T080-retention |
| 80-7 | 공개를 G1 → G2 둘로 나눔(문면은 Application 하나) | Q3 |
| 80-8 | 문면 밖 추가: 검사 15 AK(15.11 · 15.12 · 15.13 · 15.0 · 15.5 기록값 · 정확 집합 포함) · render-diff 한도 · ES 셋 · CPU requests 100m · bootstrap email · 자리표시 CM 셋 · 블록 일곱(R · W · RV · S0 · S1 · P · V) | C-1 · C-4 · C-6 · C-8 · C-10 · C-20 · C-28 |
| 80-9 | pub-5 존폐를 T081 뒤로(t077 「T080」) | W-10 |
| 80-10 | tasks 「기본값이 verify-ca」 — 코드 기본값은 `disable` | W-2 |
| 80-11 | (U-1 (나) · (다)이면 — r3 · P-43 d) 승인 · tick된 T078 하네스 보정 — (나) provider 대기 표식 · (다) pub-3–5 SKIP 문구 | U-1 |
| 80-12 | AppProject sourceRepos 줄 삭제(PR-C — T080 범위의 정리) | C9 |
| 80-13 | FR-048 「Renovate PR + 유지보수 창」 ↔ Renovate 사실상 수동(ruleset-branches가 `renovate/*` 생성을 막는다 — 〔브리프 §3-4〕) → 긴급 패치 README 한 줄 · T116 | C10 |
| 80-14 | (r1 — P-1 · r3 — P-38) **받아들인 위험(Q7)** — G2부터 T081까지 hna:45 보상 통제 넷 가운데 셋(`platform-admin` WebAuthn · Reputation 바인딩 · 서비스 계정 권한 한정)이 없고, 서 있는 것은 Rate Limiting(`/if/flow/*` — SPA 경로만)뿐이다. 그 사이 관리 UI는 Access(`/if/admin/*`)에, 로그인은 강한 akadmin 비밀번호(+ 선택 TOTP)에 기댄다 · 기본 흐름(MFA SKIP · `show_matched_user` true) | Q7 · R-3 · §4-2 ③ ④ |
| 80-15 | (r1 — P-14) plan:196(A13) · hna:95 「FR-046 예외 2: OIDC issuer/JWKS」 — 계약(hna:25 · np:133–135)은 Argo CD · Vault OIDC discovery 둘로 좁혔다(D-6 — C12 「설계 정정 노트 · report 편차」) | W-9 · 〔A-17〕 ① |
| 80-16 | (r1 — P-14 · 조건부) Q6 = A면 FR-023 Rate Limiting 표현식 범위 확장(문면 = 경로 `/api/auth/*` + `/if/flow/*` → + `auth.` `/api/v3/flows/executor/*`) | C-26 · 〔A-14〕 ③ |

### 1-6. 다른 과제와의 경계(끌어오지 않는다)

| 과제 | T080이 하는 것 | 그 과제 몫 |
|---|---|---|
| T081 | 자리표시 CM 이름 고정 · 기본 흐름 그대로 둠 · pub-3–5 분류(U-1) · VD-T080-ip 측정 자료 | 블루프린트 내용 · 흐름(`show_matched_user false` · 실패 5 · MFA) · Reputation 바인딩(IP 축 — 브리프 Q11 · 신뢰 CIDR을 좁히는 안의 자료 — R-5) · 소스 · provider · e2e 사용자 · NotificationTransport · VD-1 · UD-4 · UD-7c · UD-7a (ㄱ)(W-19) · UD-2 · UD-11 · `$ProviderPending` 끔 · pub-5 존폐 · D-4 항목(W-11) · 블루프린트 적용 꼴(W-20) |
| T082 | (render-diff 한도 25분이 OpenFGA 차트를 미리 셈한다) | OpenFGA · `identity` ns 둘째 차트 · 허용 목록 행 |
| T083 | Service 9000(렌더 단언 · `get svc`) | JWKS · revoke 실호출(VD-T080-1 끝 — W-18) · `seed_tenant` · UD-3(platform-admin 소속 주체). (r1 — P-2) akadmin 비활성화는 T083 몫이 **아니다**(사용자가 정하지 않았다 · Q4와 충돌 — §4-3 T083) |
| T084 | — | Argo CD · Vault SSO · forwardAuth(`authentik-server.identity.svc:9000`) · `secret-rotation.md` 매트릭스에 `AUTHENTIK_SECRET_KEY`(회전 = 세션 전부 무효 · embedded outpost API 자격이기도 하다 — R-24) · bootstrap 행 · DB 비밀번호 ES 둘(data · identity) 경합 · j3px 때문에 넓은 skip path 금지 · Go 경로(embedded outpost PG 세션 저장소) verify-full 첫 실측 · identity NP 도착 쪽 podSelector를 server로 좁히는 안(np 계약 개정 — 또는 SP-2 · R-5) |
| T085 | — | US4 E2E |
| T093 | — | CI · 배포 · 측정(무관) |
| T097 · T101 | VD-T080-mem 첫 측정 | 측정 시험(T097) · requests · limits 교정과 완화 적용(T101 — 「초과 시 완화 적용 → 재측정」) — 바꾸면 「(T080)」 줄(15.12)을 먼저 고친다 |
| T098 | — | 로그 수집(`alloy-logs`)이 identity의 Authentik 요청 로그(경로 · client IP · User-Agent)를 그대로 모을 수 있다 — 수집 위생 · UD-10 |
| T099 | — | DB 디스크 경보(jw8g 계열 — 8.7에서 fail-open은 고쳐졌지만 디스크 고갈은 여전히 장애 → 경보 규칙 `PvcUsageHigh` · `NodeDiskLow`) |
| T106 · T114 | — | `rollback.md`(T106 생성 · T114 완성) — Authentik 스키마 비가역 · 스냅샷 · DB 재생성 = `sub` 변경 · 정리 이전 시점 복원 주의(§5-2 6) |
| T116 | 단계 표식 · 정리 순서 인계(C-23) | bootstrap 정리 블록 X · 표식 끔 · 복원 주의 줄(restore-drill · rollback) · 긴급 패치 절차 런북 · Renovate 경로 · readOnlyRootFilesystem 경화 **후보**(C6 「별도 경화」) |

## 2. 결정

### D1 범위 · 산출물

- **gitops**(사람 PR · 운영자 머지)
  - PR-A(G1): `tests/validate.sh`(허용 목록 행 · `HELM_PORT_KEYS` 행 · 검사 15 AK · `AK_*` 상수 · 단계 표식 `g1` · `worker-only` · 기록값 `AK_CHART_PINS` · `AK_IMAGE_PINS` · `AK_CHART_SECRET_KEYS`) · `tests/validate.tests.sh`(사례 · 표식을 명시한 vsh 사본 장치 — C-9) · `tests/fixtures/ak-render/**` 외 픽스처 · `tests/README.md` · `.github/workflows/validate.yml`(render-diff 한도 · 주석) · `platform/authentik/{kustomization.yaml, externalsecrets.yaml, configmaps-blueprints.yaml, README.md}` · `clusters/oci-k3s/apps/platform-authentik.yaml`(머리 주석만) · `platform/README.md`(뼈대 목록)
  - PR-C: `clusters/oci-k3s/projects/platform.yaml` 한 줄 삭제(+ 그 자리 주석)
  - PR-B(G2): `tests/validate.sh`(`AK_INGRESS_PHASE='g2'` · 머리 표 한 줄 — r1 · 〔A-8〕) · `platform/authentik/ingress.yaml` · kustomization `resources` 한 줄 · `platform/authentik/README.md`(§4 · §5) · `platform/traefik/README.md`(엣지 판정 문구 — W-14)
- **모노레포**
  - 커밋 ①: 이 설계 확정본(`design/t080-design.md`) · gr(허용 목록 행 · 「(T080)」 줄) · hna:25 · :45 · np:112(용도 칸만 — r1 · 〔A-21〕) · bn 「## T080」 머리(+ 이어받는 대기 목록 한 줄 — C-23)
  - 커밋 ②: `design/t080-blocks/`(블록 일곱 · 모의 하네스 · README) · `docs/runbooks/bootstrap.md` §3 T080(절차)
  - 커밋 ②′(**항상** · PR-B를 열기 전 — r2 · P-23): gr 「(T080)」 줄의 Ingress 단계 `g2` + (U-1 (나)) `tests/platform/identity.tests.ps1` · `tests/scripts/identity-tests.tests.ps1`(U-1 = (다)면 D12를 그 꼴로 다시 적어 같은 커밋에)
  - (커밋 ③-pre — Q6 = A일 때만) hna:45 · `infra/cloudflare/security.tf`(L18)
  - 커밋 ③: bn 「T080 결과」 · 런북 §4 T080 기록 칸 · bootstrap.md:370 · :374 문구(W-14) · (Q6 = B · C) hna:45 문장 · (VD-T080-a가 어긋났을 때만) qs:94 · `e2e/lib/reach.ts` 상수 · tasks.md T080 `[X]` · 학습 로그 `content/tmp/003-t080/<YYYY-MM-DD>.md`
- **바꾸지 않는 것**
  - spec · plan · tasks 문면(tick만) · dm(Q4 — 보정 0) · np 정책(identity ingress 9000 · egress data 5432 · 외부 443이 이미 있다 — r1은 :112 **용도 칸** 한 구절만)
  - Application `platform-authentik`의 spec(wave "50" · syncPolicy) · AppProject(PR-C 한 줄 밖)
  - Vault 정책(`eso-platform`이 `kv/data/platform/*`를 읽는다 — `platform/authentik` 포함 · `platform/access/*`만 deny — gr:144. 소비자 자리는 정책이 아니라 검사 15.11이 막는다)
  - `infra/cloudflare/`(Q6 답이 A일 때만 — C-26)
  - `infra/bootstrap/traefik-config.yaml` · `tests/infra/traefik-config.tests.ps1`(W-17 — 고치지 않음)
  - 에이전트 파일(CLAUDE.md · AGENTS.md · rules · skills) — 미러 동기화 0

### D2 디렉터리 트리(T080 뒤 — 새 것 · 바뀌는 것만)

```
platform-gitops/
├── platform/authentik/
│   ├── README.md                    # (새 · PR-A, §4 · §5는 PR-B) 운영자 절차 정본 — D4-5
│   ├── kustomization.yaml           # (바뀜 · PR-A) resources 2 + helmCharts authentik 2026.8.7 → (PR-B) resources 3
│   ├── externalsecrets.yaml         # (새 · PR-A) ES 셋 — 리소스 wave "0"
│   ├── configmaps-blueprints.yaml   # (새 · PR-A) 자리표시 CM 셋 — 리소스 wave "0"
│   └── ingress.yaml                 # (새 · PR-B) Ingress authentik
├── platform/README.md               # (PR-A) 뼈대 목록에서 authentik 뺌
├── platform/traefik/README.md       # (PR-B) 엣지 생존 판정 문구
├── clusters/oci-k3s/apps/platform-authentik.yaml   # (PR-A) 머리 주석만(렌더 불변)
├── clusters/oci-k3s/projects/platform.yaml         # (PR-C) sourceRepos 한 줄 삭제
├── tests/validate.sh                # (PR-A) HELM_CHART_TABLE · HELM_PORT_KEYS 행 · AK_* 상수 · check_15_authentik · 머리 표 → (PR-B) AK_INGRESS_PHASE g2
├── tests/validate.tests.sh          # (PR-A) ak-render 사례 · 12.1 · 5.4b 사례
├── tests/fixtures/ak-render/<사례>/platform/authentik/*.yaml   # (PR-A) 렌더 사본 순수 매니페스트(D5-4 — checksum/secret 표식)
├── tests/fixtures/ak-render/<사례>/platform/<다른 디렉터리>/*.yaml   # (PR-A) 15.11 사례의 소비자 ES
├── tests/fixtures/helm-src/authentik-allow/platform/authentik/*.yaml   # (PR-A) D4-1–D4-3 그대로
├── tests/fixtures/pol-port-authentik/platform/authentik/*.yaml        # (PR-A)
├── tests/README.md                  # (PR-A) 검사 표 15 행 · render-diff 한도 문장(:49 결정성 문장은 그대로 — W-15)
└── .github/workflows/validate.yml   # (PR-A) render-diff timeout-minutes · 주석 두 곳

joshuatech_ver2/(모노레포)
├── specs/003-platform-foundation/
│   ├── contracts/gitops-repo.md            # (①) §validate.yml 4 허용 목록 행 · 「(T080)」 줄 → (②′) Ingress 단계 g2
│   ├── contracts/hostnames-and-access.md   # (①) :25 · :45 → (③-pre 또는 ③) :45 Q6 답
│   ├── contracts/network-policy.md         # (①) :112 용도 칸
│   ├── design/t080-design.md               # (①) 이 설계 확정본
│   ├── design/build-notes.md               # (①) 머리 · 대기 목록 한 줄 · (③) 결과
│   ├── design/t080-blocks/                 # (②) r1-kv-judge · w1-kv-seed · rv1-pw-reveal · s0-settings-judge · s1-settings-apply · p1-ip-probe · v1-observe · harness(.ps1) · README.md
│   ├── quickstart.md                       # (③ — VD-T080-a가 어긋날 때만)
│   └── tasks.md                            # (③) T080 [X]
├── docs/runbooks/bootstrap.md              # (②) §3 T080 · (③) §4 T080 기록 칸 · :370 · :374
├── infra/cloudflare/security.tf            # (③-pre — Q6 = A일 때만)
├── tests/platform/identity.tests.ps1       # (②′ — U-1 (나) · (다))
├── tests/scripts/identity-tests.tests.ps1  # (②′ — U-1 (나) · (다))
└── content/tmp/003-t080/<YYYY-MM-DD>.md     # (③) 학습 로그
```

### D3 계약 먼저(순서 · 원문은 §4-2)

1. 커밋 ①이 gr §validate.yml 4에 허용 목록 행 `authentik` · `https://charts.goauthentik.io`와 「(T080) `platform/authentik` 렌더」 줄(검사 15 AK의 정본 — 단계 표식 둘 포함)을 넣는다. PR-A의 vsh 표 · 상수는 그 사본이다(vsh:555–561 「계약이 정본, 이 블록이 유일한 코드 사본」). **PR-A를 열기 전에 커밋 ①을 push한다.**
2. 커밋 ①이 hna:25 · :45와 np:112 용도 칸을 고친다(C-16) — PR-B(Ingress `/` 전체)보다 먼저다.
3. 커밋 ②′가 「(T080)」 줄의 Ingress 단계를 `g2`로 고친다 — **PR-B를 열기 전**(PR-B의 `AK_INGRESS_PHASE='g2'`가 그 사본이다).
4. (Q6 = A) 커밋 ③-pre가 hna:45를 먼저 고치고 그 뒤에 `infra/cloudflare/security.tf`를 바꾼다(L18).
5. dm · np 정책 · gr §공유 컴포넌트 비밀 표는 고치지 않는다. gr:177이 「경로 · 키 · 소비자 전체 목록은 data-model.md §8」이라 적었고 dm:159 · :162가 그대로다(Q4) — 15.11은 dm:159 · :160–161(자식 경로 `sources/*` · `e2e` — r2 · P-36) · :162의 소비자 열을 기계로 지키는 쪽이다.
6. 커밋 ①을 push하기 전에 §0-5 표와 §4-2 문장을 사용자에게 보인다(「명시 확인」 행은 답을 받는다).

### D4 `platform/authentik/` 파일 전문

#### D4-1 `kustomization.yaml`(G1 — PR-A)

아래 YAML은 증거 `.superpowers/t080/evidence/r1/probe-g1/platform/authentik/kustomization.yaml`과 **글자 그대로 같다**(머리 주석까지 — 그 파일을 렌더했다 · D4-6 · sha256 `3ff3dd15…5264db52`). r0과 다른 곳: 머리 주석(단계 표식 · 기본과 같은 값을 명시하는 까닭 · 차트 캐시 문장 — 〔B-11〕 ① · envFrom 금지) · `server.replicas` · `worker.replicas`(〔A-6〕) · tgz 줄 아래 「검사 15.0 기록값」 주석. 렌더 결과는 r0과 바이트까지 같다.

```yaml
# platform/authentik/ — Authentik 2026.8.7(차트 authentik 2026.8.7) · server + worker · 외부 PG(CNPG `authentik` · verify-full) · K8s 통합 끔 (T080)
#
# 정본 계약(모노레포 specs/003-platform-foundation/):
#   - contracts/gitops-repo.md §sync-wave 단일 표(wave 번호는 그 표에만 — 여기 다시 적지 않는다) · §Application 규약(플랫폼 표준 syncPolicy ·
#     워크로드 강화: helm 컴포넌트는 values에 securityContext 4항목 명시) · §이미지(태그에 @sha256 병기) · §ExternalSecret 규약(store vault-platform ·
#     platform/ 접두 — validate 3.3) · §validate.yml 4 「(T047) 차트 저장소 허용 목록」 authentik 행 · 「(T080) platform/authentik 렌더」(검사 15 AK)
#   - network-policy.md(ns identity = PSA restricted · ingress 9000 ← traefik · jt-dev · jt-prod / egress data 5432 · 외부 443 / kube-api 없음 · SMTP 없음)
#   - identity-admin-api.md §호스트(:9000 = Service 포트 — 차트 기본 80을 바꾼다) · hostnames-and-access.md :25–26 · :45(auth. 공개 경로 · Access auth-admin)
#   - data-model.md §8(kv platform/authentik = secret_key · bootstrap_password · bootstrap_token / kv platform/db/authentik/owner)
#   설계: 모노레포 specs/003-platform-foundation/design/t080-design.md(D4 · D5 · C-1–C-28).
#
# 단계: G1 = 이 파일 + externalsecrets.yaml + configmaps-blueprints.yaml(Ingress 없음 — 공개 경로 0) → G2 = ingress.yaml(라이브 Traefik ≥ 3.7.18 판정 뒤 · README §4).
#   검사 15 AK의 단계 표식(계약 「(T080)」 줄이 정본 · tests/validate.sh가 사본): AK_INGRESS_PHASE = g1(Ingress 0) → g2(정확히 1 — G2 PR이 바꾼다) ·
#   AK_BOOTSTRAP_PHASE = worker-only(→ 개발 마무리 T116이 none). 표식은 계약 줄을 먼저 고친 뒤 바꾼다.
#
# ⚠ 머지 = 배포다(automated). 머지 전에 운영자가 kv platform/authentik를 시드한다(README §0 P1 — 모노레포 블록 R · W). 시드 전에 머지하면 wave "0" ES가
#   SecretSyncedError → 그 sync가 Failed → 같은 리비전으로는 다시 시작하지 않는다(platform/dragonfly/README.md §1 증상표 첫 행과 같은 꼴).
# ⚠ 차트 함정(렌더 실측 2026-12-03 — 설계 D4-6):
#   - 최상위 키(image · nodeSelector · env · volumes · replicas · strategy · containerSecurityContext · 프로브 셋 …)는 차트 가드가 렌더를 실패시킨다
#     (templates/deprectations.yaml — Argo에서는 ComparisonError). 반드시 global.* · server.* · worker.* 아래에 쓴다.
#   - values.schema.json이 없다 — 하위 키 오타는 조용히 무시되고 렌더는 성공한다. 방어는 렌더 검사 15 AK(README §2). 그래서 차트 기본과 같은 값
#     (server.replicas · worker.replicas 1 · server.containerPorts.http 9000)도 명시한다 — 검사가 렌더 값을 계약 값과 대조한다.
#   - server의 automountServiceAccountToken은 server.serviceAccountName이 있을 때만 렌더된다(templates/server/deployment.yaml:46–51).
#   - authentik.* 는 통째로 차트 Secret `authentik`의 env(AUTHENTIK_<K>__<SK>)가 된다 — 비밀 값을 여기 두지 않는다(secret_key · postgresql.password는 비운다 =
#     차트 Secret에서 빠진다). 비밀은 이름이 다른 ES Secret에서 global.env/worker.env의 secretKeyRef로만(envFrom을 더하지 않는다 — 검사 15.4).
#   - Service 포트는 차트 기본 80이다 — servicePortHttp 9000을 지우지 않는다(JWKS · revoke · forward-auth가 :9000을 쓴다 · VD-T080-1).
#   - 차트 캐시: kustomize는 차트를 charts/authentik-<판>/에 둔다 — 판을 올리면 캐시 미스라 곧바로 새로 받는다. 가려지는 것은 같은 판 문자열의
#     재푸시뿐이고 그때만 repo-server 재시작(또는 그 charts/ 제거)이 필요하다(platform/cnpg README §2 단계 5 · platform/external-secrets README §2 단계 5와
#     같은 결론 — repo-server 쪽은 라이브 미확인). 대조 수단 = 아래 tgz sha256(검사 15.0이 받은 tgz를 tests/validate.sh의 기록값과 대조한다).
#   - 차트가 고정으로 두는 것(바꾸지 않는다): enableServiceLinks true · podAntiAffinity soft(replicas 1이라 무해) · strategy 줄 없음(K8s 기본 RollingUpdate —
#     롤아웃 동안 파드 하나가 더 뜬다: 노드 A 일시 +약 0.5–1 GiB · VD-T080-mem).
#
# 이 디렉터리가 만들지 "않는" 것: Namespace · PSA 라벨 · NetworkPolicy(→ platform/policies/) · CNPG Database · DatabaseRole · 그 비밀번호 ES(→ platform/cnpg-databases/) ·
#   CA 미러 pg-main-ca(→ platform/kafka-topics/) · 블루프린트 내용(→ T081 — 아래 자리표시 CM 셋과 같은 이름) · Vault 값(운영자 시드) · Redis/Dragonfly 연결(2025.10부터 불필요).
#
# 되돌리기(README §5): Application prune:false — revert 머지는 객체를 지우지 않는다. 공개 진입점 먼저(G2: kubectl -n identity delete ingress authentik) →
#   Deployment 둘 → ES 셋(Secret이 GC된다) → CM 셋 · 차트 Secret · Service. DB `authentik`은 retain(platform/cnpg-databases) — 다시 설치하면 같은 secret_key를 쓴다.
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

# ⚠ 전역 `namespace:` 변환기 · `commonLabels`를 두지 않는다(vault · reloader · cnpg-databases 선례) — 순수 매니페스트는 각자 metadata.namespace를 적는다.
resources:
  - externalsecrets.yaml          # 리소스 wave "0" — ExternalSecret 3(db owner · secret_key · bootstrap) — 시드 전 머지 금지(README §0)
  - configmaps-blueprints.yaml    # 리소스 wave "0" — 빈 자리표시 ConfigMap 3(ak-bp-core · ak-bp-providers · ak-bp-events — T081이 같은 이름으로 채운다)

helmCharts:
  - name: authentik
    repo: https://charts.goauthentik.io       # HTTPS helm repo — `oci://` 접두 금지
    version: 2026.8.7                         # appVersion 2026.8.7. 대조용 실측(값 고정 아님): tgz sha256
                                              #   6308b057c0c9a3e1b57d38eb42825bb2ce667c4e4d4caf3ee880f6ca0ecc97bf (2026-12-03 · index.yaml = 받은 tgz)
                                              #   = tests/validate.sh 기록값(검사 15.0) — 판 올림 PR이 둘을 함께 바꾼다
    releaseName: authentik                    # 필수 — fullname = `authentik` → Service/Deployment `authentik-server` · `authentik-worker` · 차트 Secret `authentik`
    namespace: identity
    includeCRDs: false                        # 이 차트에는 CRD가 없다(명시만)
    valuesInline:
      global:
        image:
          repository: ghcr.io/goauthentik/server
          tag: "2026.8.7"                     # = 차트 version(판 올림 때 함께 바꾼다 — 15 AK가 본다)
          digest: sha256:1675a017c46ba7f4f15333aeafeeb64538c581673bcbcd36af872cdf7de4e7f7   # 멀티아치 인덱스 digest(arm64 포함) — 렌더 = repo:tag@digest
        deploymentAnnotations:
          argocd.argoproj.io/sync-wave: "1"   # 리소스 수준 wave — ES(wave "0")가 SecretSynced(Healthy)여야 Deployment를 적용한다
          reloader.stakater.com/auto: "true"  # T046 — ES Secret · pg-main-ca · 차트 Secret · blueprint CM 변경 → 롤아웃
        nodeSelector:
          role: platform                      # ⚠ 최상위 `nodeSelector:`는 차트 가드가 렌더를 실패시킨다(deprectations.yaml) — global 아래에만
        securityContext:                      # 파드 수준(mergeOverwrite 기본) — 컨테이너 수준은 server/worker.containerSecurityContext
          runAsNonRoot: true
          runAsUser: 1000                     # 이미지 USER 1000
          runAsGroup: 1000
          seccompProfile:
            type: RuntimeDefault
        env:                                  # server · worker 공통(env가 차트 Secret envFrom보다 우선한다)
          - name: AUTHENTIK_POSTGRESQL__SSLMODE
            value: verify-full                # ⚠ 기본값: 문서 verify-ca · 코드(default.yml) disable — 어느 쪽이든 명시가 아니면 verify-full이 아니다
          - name: AUTHENTIK_POSTGRESQL__SSLROOTCERT
            value: /etc/pg/ca.crt             # CONN_OPTIONS(2026.5 폐기)는 쓰지 않는다
          - name: AUTHENTIK_POSTGRESQL__PASSWORD
            valueFrom:
              secretKeyRef:
                name: authentik-db-owner      # ES(kv platform/db/authentik/owner) — 차트 Secret `authentik`과 다른 이름
                key: password
          - name: AUTHENTIK_SECRET_KEY
            valueFrom:
              secretKeyRef:
                name: authentik-secret-key    # ES(kv platform/authentik secret_key) — 첫 설치 뒤 바꾸지 않는다
                key: secret_key
          - name: AUTHENTIK_OUTPOSTS__DISCOVER
            value: "false"                    # K8s 통합 자동 발견 끔(C1)
          - name: AUTHENTIK_WEB__BASE_URL
            value: https://auth.joshuatech.dev
          - name: AUTHENTIK_DISABLE_STARTUP_ANALYTICS
            value: "true"
        volumes:
          - name: pg-ca
            secret:
              secretName: pg-main-ca          # T056 미러(ca.crt만 — 소유 platform/kafka-topics)
        volumeMounts:
          - name: pg-ca
            mountPath: /etc/pg
            readOnly: true
      authentik:                              # → 차트 Secret `authentik`(비밀 아닌 설정만 · secret_key · password는 비운다 = 차트 Secret에서 빠진다)
        error_reporting:
          enabled: false
        postgresql:
          host: pg-main-rw.data.svc           # 서버 인증서 SAN과 같은 이름(verify-full)
          name: authentik
          user: authentik_owner               # DatabaseRole 이름 = 정본(platform/cnpg-databases)
          port: 5432
      blueprints:
        configMaps:                           # worker만 /blueprints/mounted/cm-<이름>으로 마운트 · optional 없음 → CM이 없으면 FailedMount
          - ak-bp-core
          - ak-bp-providers
          - ak-bp-events
      postgresql:
        enabled: false
      serviceAccount:
        create: false                         # 하위 차트 authentik-remote-cluster(SA · Role · RoleBinding · ClusterRole · CRB) 렌더 0
      server:
        replicas: 1                           # 차트 기본과 같다 — 과제 문면 「replicas 1」 · 검사 15.12가 렌더 값을 본다(명시 = 오타 방어)
        serviceAccountName: default           # ⚠ 이 키가 있어야 아래 automount가 렌더된다(server/deployment.yaml:46–51)
        automountServiceAccountToken: false
        containerPorts:
          http: 9000                          # 차트 기본값 — validate 5.4b(HELM_PORT_KEYS)가 대조하도록 명시
        service:
          servicePortHttp: 9000               # 차트 기본 80 → 계약 9000(iaa:17 · VD-T080-1)
        ingress:
          enabled: false                      # Ingress는 G2의 ingress.yaml 순수 매니페스트
        containerSecurityContext:
          allowPrivilegeEscalation: false
          capabilities:
            drop: [ALL]
          runAsNonRoot: true
          seccompProfile:
            type: RuntimeDefault
        resources:
          requests:
            cpu: 100m
            memory: 512Mi
          limits:
            memory: 1Gi                       # CPU limit 없음(저장소 관례)
      worker:
        replicas: 1                           # 차트 기본과 같다 — 검사 15.12
        automountServiceAccountToken: false
        env:                                  # bootstrap = worker 몫(문서 · Q5 a) — 정리는 개발 마무리(T116 · /finish — Q4)
          - name: AUTHENTIK_BOOTSTRAP_EMAIL
            value: contact@joshuatech.dev
          - name: AUTHENTIK_BOOTSTRAP_PASSWORD
            valueFrom:
              secretKeyRef:
                name: authentik-bootstrap
                key: bootstrap_password
          - name: AUTHENTIK_BOOTSTRAP_TOKEN
            valueFrom:
              secretKeyRef:
                name: authentik-bootstrap
                key: bootstrap_token
        containerSecurityContext:
          allowPrivilegeEscalation: false
          capabilities:
            drop: [ALL]
          runAsNonRoot: true
          seccompProfile:
            type: RuntimeDefault
        resources:
          requests:
            cpu: 100m
            memory: 512Mi
          limits:
            memory: 1536Mi
```

- 값의 출처
  - 판 · digest · sha256 = §0 「기준」 재확인 값. PR을 열 때와 머지 직전에 이미지 digest와 차트 index digest를 다시 조회한다(태그 교체 사례 — 〔브리프 §4-2〕 #28198 · VD-T080-dig · R-21).
  - `AUTHENTIK_WEB__BASE_URL` = ak `lib/default.yml` `web.base_url: ""`(8.7 — 실측). UI 설정 `base_url`(schema `PatchedSettingsRequest`)이 따로 있고 우선순위는 VD-T080-baseurl이 잰다.
  - `error_reporting.enabled: false`는 기본값과 같다 — 명시만 한다(C5). 차트 Secret에 `AUTHENTIK_ERROR_REPORTING__ENABLED` = `false`로 실린다(렌더 실측).
  - 넣지 않는 것: `readOnlyRootFilesystem`(C6) · `fsGroup`(쓰는 볼륨이 없다 — emptyDir 0 · 15.13) · `AUTHENTIK_DISABLE_UPDATE_CHECK`(기본 false 유지 — C5) · `WEB__WORKERS`(기본 2 — C7) · `LISTEN__TRUSTED_PROXY_CIDRS`(기본 사설 대역 — C5 · 위험 R-4 · R-5) · 프로브 · strategy(C7) · GeoIP(꺼짐 — 차트 기본 `geoip.enabled: false`) · `envFrom`(C-2 ⑤).
  - (r1 — P-14) update check(C5 — 기본 false 유지)는 identity → 외부 443의 새 **용도**다(`version.goauthentik.io` 꼴 — 추론). 정책은 그대로 통과하므로(np:112 identity → 외부 443) 정책 변화는 0이고, 「새 경로는 계약 먼저」(infra.md:27)의 기록으로 커밋 ①이 np:112 용도 칸에 「Authentik 업데이트 확인」을 덧붙인다(〔A-21〕).

#### D4-2 `externalsecrets.yaml`(PR-A)

아래 YAML은 증거 r3 `probe-g1/platform/authentik/externalsecrets.yaml`과 **글자 그대로 같다**(sha256 `e5d4edb7…eac8b991` · r2 사본 `7efc85f4…0336ef` · r1 사본 `e132198f…31ba23`과는 머리 주석만 다르다). r0과 다른 곳: 머리 주석 — 자리(15.11) · 받아들인 위험의 사본 목록(〔B-1〕 — DB 평문 · 백업 · Secret을 읽는 주체) · 정리 순서 끝의 복원 주의 · SECRET_KEY = embedded outpost 자격(〔A-15〕 ③). (r2 — P-19) 사본 · 읽는 주체 목록에 클러스터 전 Secret 권한 컨트롤러(cert-manager · CNPG operator · barman 플러그인)와 플랫폼 백업 버킷(K3s 번들 · Vault 스냅샷)을 더했고, 복원 주의에 K3s 번들을 더했다. (r3 — P-47) 읽는 주체에 인터넷에 닿는 argocd-server · Traefik을 더하고 Argo 애플리케이션 컨트롤러를 원문(전 리소스 `*`) 표기로 바꿨다. (r3 — P-45에서 이어짐) 「내용」 세 줄 — data · target은 계약 ④ 표 그대로(15.4 ⑧) · property를 지우거나 바꾸지 않는다. 렌더는 r0–r2와 바이트까지 같다(주석만 · 증거 r3).

```yaml
# platform/authentik/externalsecrets.yaml — ExternalSecret 3(ns identity · store vault-platform · 리소스 wave "0") (T080)
#
# 계약: gitops-repo.md §ExternalSecret 규약(v1 · refreshInterval 5m · refreshPolicy Periodic · creationPolicy Owner · validate 3.0 · 3.1 · 3.3) · data-model.md §8.
# 이름 = target.name — 차트가 만드는 이름(Secret `authentik` · `authentik-server` · `authentik-worker`)과 겹치지 않는다(겹치면 Argo SSA와 ESO Owner가 번갈아 쓴다).
# target.template을 두지 않는다(CA 미러 선례 — ES의 라벨 · 어노테이션이 Secret에 복사되지만 Argo는 종류 · 이름이 다른 복사본을 관리 대상으로 세지 않는다).
# 소비: 모두 env secretKeyRef(kustomization.yaml) — authentik-db-owner · authentik-secret-key = server · worker / authentik-bootstrap = worker만.
# 내용: 각 ES의 target.name · data 항목(secretKey · remoteRef.key · remoteRef.property — 순서 · 개수)은 계약 「(T080)」 줄 ④의 표 그대로다(검사 15.4 ⑧ ·
#   dataFrom · target.template 금지). property를 지우거나 키 이름이 아닌 값으로 바꾸지 않는다 — ESO는 property가 없으면 kv 비밀 전체를 JSON으로,
#   키 이름이 아니면 gjson 식으로 읽어 bootstrap 값이 다른 Secret(→ server env)에 들어간다.
# 자리: kv platform/authentik(· 그 아래 경로)을 읽는 ES는 이 디렉터리에만, kv platform/db/authentik/owner를 읽는 ES는 이 디렉터리와 platform/cnpg-databases에만
#   둔다(검사 15.11 — dataFrom으로 잡는 것도 금지).
# ⚠ kv platform/authentik 세 키가 머지 전에 있어야 한다(README §0 P1). 하나라도 없으면 그 ES가 SecretSyncedError → wave "1"(Deployment) 적용 안 됨.
# ⚠ authentik-bootstrap = 받아들인 위험(사용자 결정 2026-12-03 — 설계 §0-1 Q4): 만료 없는 superuser API 토큰 · akadmin 평문 비밀번호.
#   사본(설계 §5-1 R-1): Vault kv(판 이력) · 이 ES가 만드는 Secret(읽는 주체 — 클러스터 전 Secret 권한 컨트롤러 ESO · cert-manager · CNPG operator(전 ns
#   pods/exec — worker env도) · barman 플러그인(각 README 권한 표) · 인터넷에 닿는 argocd-server(전 ns 전 리소스 get · delete · patch — 공개 호스트 argo. 뒤) ·
#   Traefik(K3s 묶음 차트 ClusterRole — 전 ns secrets get · list · watch · 추론) · Reloader(identity의 Secret 전부 — platform/reloader) · Argo 애플리케이션
#   컨트롤러(전 리소스 *) · 관리자) · worker env · DB `authentik`(토큰 = 평문 · 비밀번호 = 해시) → CNPG 베이스 백업 · WAL(보존 30일 + 버킷 이전 판 60일 ≈ 90일) ·
#   플랫폼 백업 버킷(K3s 번들 = Secret과 그 복호 키 ≈ 67일 · Vault 스냅샷 ≈ 90일 — 둘 다 age 암호화).
#   정리 = 개발 마무리(T116 · /finish) — 순서 고정(README §8 · 설계 §5-2): worker env · 이 ES 제거 머지 → ES · Secret prune → Authentik 토큰 삭제 ·
#   akadmin 비밀번호 교체 → Vault 키 정리 → 복원 주의(정리 이전 시점의 DB · Vault · K3s 번들을 복원하면 토큰 · 이 ES · Secret이 되살아난다). 거꾸로 하면
#   재적용으로 되살아난다.
# secret_key는 첫 설치 뒤 바꾸지 않는다(바꾸면 모든 세션이 무효 — ak 문서 · embedded outpost의 API 자격이기도 하다) — 운영자 블록 W가 CAS 0으로 한 번만 쓴다.
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: authentik-db-owner
  namespace: identity
  annotations:
    argocd.argoproj.io/sync-wave: "0"
spec:
  refreshPolicy: Periodic
  refreshInterval: 5m
  secretStoreRef: { kind: ClusterSecretStore, name: vault-platform }
  target:
    name: authentik-db-owner
    creationPolicy: Owner
  data:
    - { secretKey: password, remoteRef: { key: platform/db/authentik/owner, property: password } }
---
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: authentik-secret-key
  namespace: identity
  annotations:
    argocd.argoproj.io/sync-wave: "0"
spec:
  refreshPolicy: Periodic
  refreshInterval: 5m
  secretStoreRef: { kind: ClusterSecretStore, name: vault-platform }
  target:
    name: authentik-secret-key
    creationPolicy: Owner
  data:
    - { secretKey: secret_key, remoteRef: { key: platform/authentik, property: secret_key } }
---
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: authentik-bootstrap
  namespace: identity
  annotations:
    argocd.argoproj.io/sync-wave: "0"
spec:
  refreshPolicy: Periodic
  refreshInterval: 5m
  secretStoreRef: { kind: ClusterSecretStore, name: vault-platform }
  target:
    name: authentik-bootstrap
    creationPolicy: Owner
  data:
    - { secretKey: bootstrap_password, remoteRef: { key: platform/authentik, property: bootstrap_password } }
    - { secretKey: bootstrap_token, remoteRef: { key: platform/authentik, property: bootstrap_token } }
```

- DB 비밀번호 사본 둘: ns data의 `pg-main-authentik-owner`(CNPG `DatabaseRole` passwordSecret — `platform/cnpg-databases/externalsecrets.yaml`:179–180)와 이 `authentik-db-owner`가 같은 kv를 5분 주기로 읽는다. 회전 때 둘이 다른 순간에 바뀐다(경합 — T084 매트릭스 인계 · 위험 R-9). 둘 다 15.11의 허용 자리다.

#### D4-3 `configmaps-blueprints.yaml`(PR-A)

아래 YAML은 증거 `probe-g1/platform/authentik/configmaps-blueprints.yaml`과 **글자 그대로 같다**(sha256 `076b43be…0c3f125d`). r0과 다른 곳: 머리 주석 끝 한 줄(키 이름 deny 낱말 — 15.4 ⑥).

```yaml
# platform/authentik/configmaps-blueprints.yaml — 빈 자리표시 ConfigMap 3(ns identity · 리소스 wave "0") (T080 · 사용자 결정 Q9 a)
#
# 차트 values blueprints.configMaps가 이 세 이름을 worker에 /blueprints/mounted/cm-<이름>으로 마운트한다 — optional이 없어 CM이 없으면 worker가
#   FailedMount로 뜨지 않는다(templates/worker/deployment.yaml:232–236). 그래서 T080이 빈 CM을 먼저 둔다.
# Authentik은 `.yaml`로 끝나는 키만 블루프린트로 적용한다 — data가 없으면 적용 0(T080은 흐름 · provider를 만들지 않는다).
# T081이 같은 이름으로 채운다(tasks T081 `platform/authentik/blueprints/{core,providers,events}.yaml`). configMapGenerator로 바꾸면 disableNameSuffixHash: true가
#   필수다 — 이름이 helm values 안에 있어 kustomize nameReference가 해시 접미를 따라 고치지 않는다(이름이 바뀌면 FailedMount).
# 키 이름에 SECRET_KEY · PASSWORD · TOKEN · BOOTSTRAP 낱말을 쓰지 않는다(검사 15.4 — 렌더 ConfigMap 키 deny).
apiVersion: v1
kind: ConfigMap
metadata:
  name: ak-bp-core
  namespace: identity
  labels:
    app.kubernetes.io/part-of: platform-authentik
  annotations:
    argocd.argoproj.io/sync-wave: "0"
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: ak-bp-providers
  namespace: identity
  labels:
    app.kubernetes.io/part-of: platform-authentik
  annotations:
    argocd.argoproj.io/sync-wave: "0"
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: ak-bp-events
  namespace: identity
  labels:
    app.kubernetes.io/part-of: platform-authentik
  annotations:
    argocd.argoproj.io/sync-wave: "0"
```

#### D4-4 `ingress.yaml`(G2 — PR-B)

아래 YAML은 증거 r3 `probe-g2/platform/authentik/ingress.yaml`과 **글자 그대로 같다**(sha256 `db6b752b…7a061021` · r0–r2 사본 `ed6d599b…6a269234`과는 머리 주석 두 줄만 다르다). r0과 다른 곳: 머리 주석 — 검사 15.10 · 단계 표식 · 어노테이션 둘뿐 · `/outpost.goauthentik.io/*`는 「`/` 전체라서」(〔A-22〕 ②) · 받아들인 위험에 Q7(〔A-1〕 · 〔B-12〕). (r3 — P-38) Q7 문장을 hna:45의 꼴(「넷 가운데 서 있는 것은 Rate Limiting뿐 · 관리 UI는 Access에, 로그인은 강한 akadmin 비밀번호에 기댄다」)로 바꿨다 — 렌더는 r0–r2와 바이트까지 같다(주석만 · 증거 r3). PR-B는 kustomization `resources` 끝에 `  - ingress.yaml                  # (G2) 공개 진입점 — README §4` 한 줄을 더한다(증거 `probe-g2/platform/authentik/kustomization.yaml` = D4-1 + 그 한 줄 · sha256 `23219885…174c7647`).

```yaml
# platform/authentik/ingress.yaml — Authentik 공개 진입점 `auth.joshuatech.dev` (T080 G2)
#
# 정본 계약: hostnames-and-access.md :25–26 · :45(공개 경로 · Access 앱 auth-admin = /if/admin/*만 — T011 · /api/v3 공개 · 보상 통제) ·
#   network-policy.md(kube-system(traefik) → identity 9000 — platform/policies allow-from-traefik, 이미 라이브) · spec FR-026.
# 형태(platform/vault/ingress.yaml · bootstrap/argocd/ingress.yaml 선례 그대로 — 검사 15.10이 이 꼴을 정확히 본다 · 단계 표식 AK_INGRESS_PHASE = g2):
#   - 백엔드 = Service `authentik-server`의 포트 **이름** `http`(9000).
#   - `router.entrypoints: websecure` **필수** — 생략하면 traefik(8080) · metrics(9100) 엔트리포인트에도 붙어 Access · AOP를 지나지 않는 내부 경로가 생긴다.
#   - 어노테이션은 아래 둘뿐이다 — `router.tls.options`(kube-system TLSOption default — AOP RequireAndVerifyClientCert) · `router.middlewares`를 적지 않는다 ·
#     `spec.tls` 없음(TLSStore default 와일드카드).
#   - 경로 `/` Prefix 하나 — 로그인 SPA · /static · /ws · /source/oauth/callback(T081) · /-/health가 같은 호스트에 필요하다. 그 밖의 경로(예:
#     /outpost.goauthentik.io/*)도 `/` 전체라서 함께 열린다. 관리 UI /if/admin/*만 엣지(Access 앱 auth-admin)가 막는다. /api/v3/*는 공개다(관리 API 접두 보호 = SP-2 검토).
# ⚠ 받아들인 위험(사용자 결정 2026-12-03 — README §8 · 설계 §5-1): Q4 bootstrap 토큰이 공개 /api/v3 앞에 있다(개발 마무리까지) · Q6 자격 POST에 엣지
#   Rate Limiting 없음(측정 뒤 결정까지) · Q7 T081 블루프린트 전까지 hna:45 보상 통제 넷 가운데 서 있는 것은 Rate Limiting(/if/flow/* — SPA 경로만)뿐이다
#   (WebAuthn · Reputation 바인딩 · 서비스 계정 권한 한정 = T081 · T083) — 그 사이 관리 UI는 Access(/if/admin/*)에, 로그인은 강한 akadmin 비밀번호에 기댄다.
# 되돌리기: 이 파일 제거 PR을 머지해도 platform-authentik은 prune:false라 객체가 남는다 → 운영자 `kubectl -n identity delete ingress authentik`
#   (급할 때는 Cloudflare에서 auth. 차단이 먼저다 — README §5).
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: authentik
  namespace: identity
  labels:
    app.kubernetes.io/name: authentik
    app.kubernetes.io/instance: authentik
    app.kubernetes.io/part-of: platform-authentik
  annotations:
    traefik.ingress.kubernetes.io/router.entrypoints: websecure
    traefik.ingress.kubernetes.io/router.tls: "true"
spec:
  ingressClassName: traefik
  rules:
    - host: auth.joshuatech.dev
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: authentik-server
                port:
                  name: http
```

#### D4-5 `README.md`(gitops — 운영자 절차의 정본 · 목차와 꼭 들어갈 문장)

| 절 | 내용 |
|---|---|
| §0 선행 조건(머지 전) | P1 kv `platform/authentik` 세 키(모노레포 블록 R → W → R — 출력 `r1=present(keys=bootstrap_password,bootstrap_token,secret_key, version=1)`) · `kv/platform/db/authentik/owner` 키 셋(이미 있음 — 2026-10-15) / P2 스냅샷 3종(`platform-backup.sh --pre-upgrade` exit 0 + CNPG 최근 백업 ≤ 24h — 블록 W **뒤** · **머지 전 24시간 안**) / P3 시각(2026-12-10 04:00 KST 뒤 · 일요일 03–05 · 02:00–02:45 밖) / P4 이미지 digest 재조회(= `tests/validate.sh` `AK_IMAGE_PINS` — r2) · 차트 index.yaml 2026.8.7 digest 재대조 · attestation **필수**(운영자 `gh attestation verify oci://ghcr.io/goauthentik/server@sha256:1675… --repo goauthentik/authentik --signer-workflow goauthentik/authentik/.github/workflows/release-publish.yml --source-ref refs/tags/version/2026.8.7 --deny-self-hosted-runners` — 플래그는 gh 2.93.0 원문으로 확인했다 · 운영자 `gh --version`이 다르면 그 판의 `--help`로 확인 — r2) / P5 머지 뒤 1시간 agent-view 창(np-7) |
| §1 첫 배포 순서 · 증상표 | wave "0"(ES 셋 · CM 셋 · 차트 Secret · Service) → "1"(Deployment 둘). 증상표: ES SecretSyncedError(시드 없음 → 시드 → force-sync 어노테이션 → 전체 수동 Sync) · worker FailedMount(CM 이름) · CreateContainerConfigError(Secret 이름 · 키) · CrashLoop + 로그 `certificate verify failed`(CA 마운트 · host SAN) · startupProbe 실패 반복(첫 migrate — 설계 C-27 · 값 바꾸기 전에 멈춤) · PodSecurity 위반 이벤트(4항목) · (r1 · r2 — P-16 · P-27) worker 로그 `Tenant is already setup, skipping` 또는 블록 S0 `STOP oobe-preempted?`(OOBE 선점 — 선점이 있어도 bootstrap 토큰은 블루프린트 발견 경로로 생길 수 있다 · (r3 — P-39) akadmin `login` 이벤트 신호는 운영자의 첫 UI 로그인 전에만 판정한다 — UI에 들어간 뒤의 S0는 `$env:JT_S0_UI_LOGGED_IN='1'`로 돌리고 그 수는 정보로만 본다) · 블록 S0 · S1 `STOP token-unrecognized`(r3 — P-43 b: 401 · 403(토큰 미인식 — S0 version GET은 403 전부 · S1 · P는 `detail` = `Token invalid/expired`) — bootstrap 미적용 · 토큰 불일치 · akadmin 비활성) — 모두 **G2 금지** · 보안 사건 여부와 재설치는 사용자 판단 |
| §2 values 대조 | 검사 15 AK가 보는 것(15.0–15.13 목록) · 손 대조 yq 체크리스트(이미지 · 포트 · Service type · automount · securityContext · env · envFrom · 마운트 · 볼륨 · 어노테이션 · replicas · resources — 렌더 결과에서) |
| §3 G1 운영자 설정 | 블록 S0(`pre`) → S1 → S0(`post`)(모노레포 `design/t080-blocks/s0-settings-judge.ps1` · `s1-settings-apply.ps1`) — 보존 90일 · Avatars initials · Impersonation 끔 · Base URL 확인 / 선택: UI port-forward로 akadmin TOTP 등록(`kubectl … port-forward --address 127.0.0.1 svc/authentik-server <port>:9000` · 비밀번호는 모노레포 블록 RV `rv1-pw-reveal.ps1`이 클립보드에 잠시 올린다 — 화면 · 기록 0 · r2) |
| §4 G2 공개 | 관문(라이브 Traefik ≥ 3.7.18 — 롤아웃 셋 · G1 점검 통과 · 커밋 ②′의 단계 표식 `g2`) · 공개 뒤 확인(`/` 302 · `/setup` HEAD 503 · `/if/admin/` 엣지 302) · 엣지 생존 판정 문구 변경(W-14 — `platform/traefik/README.md`와 같은 날) |
| §5 되돌리기 | G2만: Ingress 삭제(또는 Cloudflare 차단 먼저) · 그 뒤 단계 표식 `g1`로 되돌리는 PR(계약 줄 먼저) / 전체: Deployment 둘 → ES 셋 → CM · Secret · Service. PVC 없음. DB `authentik` retain — 지우지 않는다(지우면 모든 `sub`가 바뀐다 — TenantMembership 고아 · ADR 0007:30) |
| §6 판 올림 · 긴급 패치 | 체크리스트: 차트 `version` = `global.image.tag` · 이미지 digest 재조회 → `global.image.digest` + `tests/validate.sh` `AK_IMAGE_PINS` 한 줄(15.5 — r2) · 차트 tgz sha256 → kustomization 주석 + `tests/validate.sh` `AK_CHART_PINS` 한 줄(15.0) · 새 판 렌더로 차트 Secret 키를 다시 재서 `AK_CHART_SECRET_KEYS`에 새 판 한 줄(`<판>=<키 목록>`)을 더하고(r3 — P-41: 판 키 꼴 · 옛 판 줄은 남겨 둔다 · 판을 바꾸지 않고 키를 늘리거나 줄이는 values 변경은 판 올림이 아니다 — 계약 「(T080)」 줄 ④에 그 키 이름을 먼저 적는다), 컨테이너 env 이름 · 비밀 짝(`AK_ENV_NAMES` · `AK_ENV_REFS`) · (r3) 객체 · 마운트(`AK_OBJECTS` · `AK_MOUNTS`) · (확정 — P-51) 프로브 처리기(`AK_PROBES` — 경로 · 포트 이름 · exec 명령)가 그대로인지 확인한다 — 바뀌어야 하면 계약 「(T080)」 줄 먼저(r2 — P-28) · attestation(서명 주체 고정 · `--deny-self-hosted-runners` · `--source-ref`의 태그만 바꾼다) · 스냅샷 3종 · 판 건너뛰기 금지(2026.8 → 2026.11만) · 2026.11 breaking(비밀번호 = 인증기 장치 · 재적용 경로)과 bootstrap env의 관계는 미확인 — 2026.11로 올리기 전에 잰다(VD-T080-hash · 그때 Q4 bootstrap 유지와의 충돌 여부를 함께 여쭌다) · repo-server 재시작은 **같은 판 재푸시가 의심될 때만**(판 올림은 캐시 미스 — 〔B-11〕 ②). Renovate는 사실상 수동(ruleset-branches) — GHSA를 사람이 본다. **긴급 패치(C10)**: 우리 구성에 해당하는 Critical · High 공지 → FR-048 창 밖 예외로 수동 PR(위 체크리스트 전부) · 운영자 머지 · 모노레포 build-notes · report 편차에 기록 · 절차 런북화는 T116 |
| §7 T081 인계 | 자리표시 CM 이름 셋(바꾸지 않는다 · generator면 `disableNameSuffixHash`) · 기본 흐름 약점(MFA SKIP · `show_matched_user` true — T081 전) · embedded outpost는 server 9000 `/outpost.goauthentik.io/`(T084) · 블루프린트 적용 꼴 = 마운트 + worker 파일 감시(dm:213 문면과 다름 — W-20) · 신뢰 CIDR · Reputation IP 축 자료(VD-T080-ip · 브리프 Q11) |
| §8 받아들인 위험 · 정리 | Q4(bootstrap — 사본 범위 = 설계 §5-1 R-1 · 정리 순서 고정: env · ES 제거 머지 → prune → 토큰 삭제 · akadmin 비밀번호 교체 → Vault `kv put -cas=<현재 판>`(secret_key만 같은 값) → `kv destroy -versions=<이전 판들>` → 복원 주의) · Q6(RL 공백 — 측정 뒤 결정) · Q7(r3 — P-38: G2부터 T081까지 hna:45 보상 통제 넷 가운데 서 있는 것은 Rate Limiting(`/if/flow/*` — SPA 경로만)뿐 · 그 사이 관리 UI는 Access(`/if/admin/*`)에, 로그인은 강한 akadmin 비밀번호에 기댄다) |

#### D4-6 렌더 탐침 결과(실측 2026-12-03 — 증거 r0 · r1 · r2 · r3 · final)

| 항목 | 결과 |
|---|---|
| G1 렌더(kustomize 5.8.1 `--enable-helm` · helm 4.3.0) | exit 0 · 10객체 = ConfigMap 3 · Deployment 2 · ExternalSecret 3 · Secret 1 · Service 1 · SA · Role · RoleBinding · ClusterRole · CRB 0 |
| G2 렌더 | exit 0 · 11객체(+ Ingress 1) |
| r1 재렌더(D4-1–D4-4 r1 그대로 · 차트 미리 둠 · 네트워크 0) | G1 sha256 `c9b07999…0ab4` · G2 `99d800a8…e1ac` — r0과 바이트까지 같다(`replicas: 1` 명시 = 차트 기본 · 머리 주석은 렌더에 닿지 않는다 · 비판 B의 독립 렌더도 같은 sha256) |
| r2 재렌더(D4-2 머리 주석만 바뀜 · D4-1 · D4-3 · D4-4는 r1과 바이트 같다 · 차트 미리 둠 · 네트워크 0) | G1 · G2 sha256 = r0 · r1과 같다(증거 r2 `g1-render.yaml` · `g2-render.yaml`) |
| r3 재렌더(D4-2 · D4-4 머리 주석만 바뀜 · D4-1 · D4-3 · G2 kustomization은 r2와 바이트 같다 · 차트 미리 둠 · 네트워크 0) | G1 `c9b07999…0ab4`(10객체) · G2 `99d800a8…e1ac`(11객체) = r0–r2와 바이트까지 같다(증거 r3 `g1-render.yaml` · `g2-render.yaml`) |
| 확정 재렌더(D4 = r3 그대로 — 증거 r3 탐침 파일 + 기록값과 sha256이 같은 차트 tgz를 새로 풀어 둠 · 네트워크 0) | G1 `c9b07999…0ab4` · G2 `99d800a8…e1ac` = r0–r3와 바이트까지 같다(증거 final `eval/variants-final.log`) |
| kubeconform `-strict -ignore-missing-schemas` | G1 Valid 7 · Skipped 3(ES — CI는 저장소 CRD 파생 스키마로 본다) · Invalid 0 / G2 Valid 8 · Skipped 3 · Invalid 0(r1 재실행도 같다 · r2 · r3는 렌더가 바이트 같아 다시 돌리지 않았다) |
| Service `authentik-server` | `type: ClusterIP` · `http` 9000 → 9000 · `https` 443 → 9443(정책이 열지 않는다) · externalIPs · loadBalancer* · externalTrafficPolicy · nodePort 없음 |
| Deployment 둘 | `replicas: 1` / (r3) 컨테이너 = Deployment마다 하나(`server` — `args` [`server`] · `worker` — `args` [`worker`] · `command` 없음 · initContainers 없음 — g1-render.yaml:140–142 · :178 · :290–292 · :341) / metadata.annotations = sync-wave `"1"` · reloader `"true"` / `automountServiceAccountToken: false` / server `serviceAccountName: default` · worker 줄 없음(= default) / 파드 securityContext {runAsNonRoot · runAsUser 1000 · runAsGroup 1000 · seccomp RuntimeDefault} / 컨테이너 4항목 / nodeSelector `role: platform` / image `ghcr.io/goauthentik/server:2026.8.7@sha256:1675a017…e7f7` / env = 위 값(worker는 + bootstrap 셋) / envFrom = [secretRef `authentik`] / 볼륨 = server {secret `pg-main-ca`} · worker {secret `pg-main-ca`, configMap `ak-bp-core` · `ak-bp-providers` · `ak-bp-events`} / `/etc/pg` ← Secret `pg-main-ca`(ro) / worker `/blueprints/mounted/cm-ak-bp-{core,providers,events}` / resources = requests {cpu 100m, memory 512Mi} · limits {memory 1Gi(server) · 1536Mi(worker)} · CPU limit 없음 / 파드 어노테이션 `checksum/secret`(차트 Secret 해시 — 렌더 사본 그대로면 gitleaks `generic-api-key` 2건 · D5-4) / strategy 줄 없음 / `enableServiceLinks: true` / podAntiAffinity soft / (확정) 프로브 셋 = server `httpGet`(키 `path` · `port` · 포트 `http` — live · startup `/-/health/live/` · ready `/-/health/ready/` — g1-render.yaml:169–177 · :189–197 · :212–220) · worker `exec` [`ak`, `healthcheck`] 셋(:331–340 · :349–358 · :373–382) · `lifecycle` 없음(두 컨테이너) — `AK_PROBES`의 실측 근거 |
| 차트 Secret `authentik` 키 17 | `AUTHENTIK_EMAIL__{PORT,TIMEOUT,USE_SSL,USE_TLS}` · `AUTHENTIK_ENABLED` · `AUTHENTIK_ERROR_REPORTING__{ENABLED,ENVIRONMENT,SEND_PII}` · `AUTHENTIK_EVENTS__CONTEXT_PROCESSORS__{ASN,GEOIP}` · `AUTHENTIK_LOG_LEVEL` · `AUTHENTIK_OUTPOSTS__CONTAINER_IMAGE_BASE` · `AUTHENTIK_POSTGRESQL__{HOST,NAME,PORT,USER}` · `AUTHENTIK_WEB__PATH` — 비밀 키 0 · (r3) 이 17은 차트 2026.8.7의 기본 `authentik.*` 값으로 렌더되는 키와 같다 — 우리 values는 값만 바꾸고(`error_reporting.enabled` · `postgresql.{host,name,user,port}`) 키를 늘리거나 줄이지 않는다 · 비어 있는 기본 키(`secret_key` · `email.{host,username,password,from}` · `postgresql.password` · `existingSecret.secretName`)는 렌더에서 빠진다(chart `values.yaml` `authentik:` 절 실측 — 15.4 ①의 「차트 기본 키」) |
| ExternalSecret 셋(r3) | ns 모두 `identity` · 항목 키 = {`remoteRef`, `secretKey`} · `remoteRef` 키 = {`key`, `property`} · `dataFrom` 없음 · `target` 키 = {`creationPolicy`, `name`}(`template` 없음) — `AK_ES_DATA`의 실측 근거(D5-2 · g1-render.yaml:417–485) · (확정) `creationPolicy` = `Owner` 셋(:440 · :462 · :484 — 15.4 ⑧ target 판정의 근거) |

**변이(helm template — 증거 r0 `variants/` n1–n5 · r1 `variants/` va–vi · r2 `variants/` · r3 `variants/` · final `variants/` — r2 · r3 · 확정은 kustomize `--enable-helm`으로 D4 트리 사본을 렌더)**: 15 AK 사례의 근거다. r1 · r2 · r3 · 확정 변이는 모두 렌더 exit 0 — 차트 · kustomize가 막지 않으므로 검사가 막아야 한다. r2 판정식 평가(증거 r2 `eval/eval-r2.log` — 평가기는 D5-2 문면을 옮긴 것): 기본 렌더 셋(G1 · G2 · `none` 꼴) PASS · 단계 표식을 바꿔 본 셋 FAIL · r2 새 변이 14와 검증 B 변이 36(r1 판정식을 지나던 13 포함) 모두 잡힘 · 15.11 사례 15 기대대로. (r3) r3 판정식 평가(증거 r3 `eval/eval-r3.log` — 결과 수는 부록 D 끝 「r3 평가」): 같은 묶음에 r3 새 변이 일곱 · 차트 키 판 행 없음 · 검증 B r2 새 탐침 아홉(r2 문면을 모두 지났던 것)을 더해 돌렸다. (확정) 확정 판정식 평가(증거 final `eval/eval-final.log` — 결과 수는 부록 E 끝 「확정 평가」): r3의 90건에 확정 새 변이 넷(검증 B r3 새 탐침 D3 가운데 r3 문면을 지났던 넷과 바이트 같다)을 더해 돌렸다 — 앞 90건은 판정 · FAIL 줄까지 r3 평가와 같고, 넷은 의도한 조항 하나로만 잡힌다.

| 변이 | 결과 | 잡는 검사 |
|---|---|---|
| n1 `server.serviceAccountName` 삭제 | server Deployment에 automount 줄 없음(SA 토큰 자동 마운트) | 15.2 |
| n2 `serviceAccount` 블록 삭제(create 기본 true) | ServiceAccount 1 · Role 1 · RoleBinding 1 · ClusterRole 1(`authentik-identity` — CRD list) · CRB 1 · worker SA `authentik` | 15.2 · 15.10 |
| n3 최상위 `nodeSelector` | exit 1 · 「`nodeSelector` is deprecated」(deprectations.yaml:18) | 15.0(1 KUST와 함께) |
| n4 `authentik.secret_key` 리터럴 | 차트 Secret에 `AUTHENTIK_SECRET_KEY` | 15.4 |
| n5 `server.service` 블록 삭제 | Service `http` 80 → 9000 | 15.1 |
| va(r1) `server.service.type: LoadBalancer` + `externalIPs: [192.0.2.10]` + `loadBalancerSourceRanges` + `externalTrafficPolicy: Local` | Service `type: LoadBalancer` · 네 필드 그대로 렌더 · 포트 둘 그대로 | 15.1(〔B-3〕) |
| vb(r1) `server.envFrom: [{secretRef: authentik-bootstrap}]` | server `envFrom` = [secretRef `authentik`, secretRef `authentik-bootstrap`] — bootstrap 비밀이 server env로 | 15.4(〔B-4〕) |
| vc(r1) `global.envFrom: [{configMapRef: ak-bp-core}]` | 두 컨테이너 `envFrom`에 configMapRef — ConfigMap 리터럴로 비밀을 넣는 길 | 15.4(〔B-4〕) |
| vd(r1) `server.replicas: 2` | server `replicas: 2` | 15.12 |
| ve(r1) worker `AUTHENTIK_BOOTSTRAP_PASSWORD` `optional: true` | 그대로 렌더(시드가 없으면 bootstrap 없이 떠서 OOBE가 열린다 — 추론) | 15.4(〔A-8〕) |
| vf(r1) `server.volumes` projected `serviceAccountToken` + 마운트 | server 볼륨 `pg-ca:secret` · `sa-tok:projected` | 15.13 |
| vg(r1) worker + `AUTHENTIK_BOOTSTRAP_PASSWORD_HASH` 리터럴 | worker `AUTHENTIK_BOOTSTRAP_*` 넷 | 15.4 |
| vh(r1) `server.service.type: NodePort` | `nodePort` 30080 · 30443 렌더 | 15.1 |
| vi(r1) `server.resources.limits.cpu: 500m` | limits {cpu 500m, memory 1Gi} | 15.12 |
| (r2) `ak-svc-metrics` `server.metrics.enabled: true` + `server.metrics.service.type: LoadBalancer` | Service `authentik-server-metrics` `type: LoadBalancer`(포트 `metrics` 9300) · 11객체 | 15.10 · 15.1(〔VB-2〕) |
| (r2) `ak-addl-service` · `ak-addl-extip` · `ak-addl-deploy` — 차트 `additionalObjects` | Service `ak-extra` LoadBalancer 9000 / Service `ak-intercept` ClusterIP + `externalIPs: [203.0.113.10]` 443 → 9000 / Deployment `ak-extra`(`envFrom` secretRef `authentik-bootstrap`) · 각 11객체 | 15.10 · 15.1 · 15.4 ⑦(〔VB-2〕) |
| (r2) `ak-es-extra` — kustomization `resources` + ES `ak-bs-mirror`(`platform/authentik` `bootstrap_token`) | ES 4 · 11객체 | 15.10 · 15.4 ⑧(〔VB-2〕 · 확정 — P-52: r3 평가기 실측 · 〔VA3-3〕) |
| (r2) `ak-psa-hostnet` `server.hostNetwork: true` · `ak-psa-hostpid` · `ak-psa-hostipc` · `ak-psa-hostport` — kustomize JSON6902 패치(worker `hostPID` · `hostIPC` · server 포트 `http`의 `hostPort: 9000`) | 그대로 렌더 — 차트 키가 없는 필드도 kustomize 패치로 들어간다 | 15.3(〔VB-10〕) |
| (r2) `ak-env-extra` `global.env` + `AUTHENTIK_LISTEN__TRUSTED_PROXY_CIDRS` · `ak-chart-key-extra` `authentik.listen.trusted_proxy_cidrs` | 두 컨테이너 env에 그 이름 / 차트 Secret 키 18(+ 그 키) | 15.6 · 15.4 ①(〔VB-8〕) |
| (r2) `ak-env-ref-swap` worker `AUTHENTIK_BOOTSTRAP_PASSWORD` ← `authentik-secret-key`/`secret_key` | 그대로 렌더(짝만 바뀐다) | 15.4 ③(〔VB-8〕) |
| (r2) `ak-image-digest-drift` `global.image.digest` = 다른 64 hex(`0` 64개) | image `…:2026.8.7@sha256:0…0` — digest 꼴은 맞다 | 15.5(〔VB-9〕) |
| (r2) `ak-ing-default`(G2) Ingress `spec.defaultBackend` | 그대로 렌더 | 15.10(〔VB-11〕) |
| (r2) `ak-ok-none` `worker.env` 삭제 + ES `authentik-bootstrap` 삭제 | 9객체 · worker env 7 — `none` 단계의 통과 꼴(T116 PR의 모양) | 15.4 ⑦ ⑧ · 15.6 · 15.10(`none` · 확정 — P-52: ⑧ 〔VA3-3〕) |
| (r3) `ak-ns-es` ES `authentik-bootstrap`의 `metadata.namespace: monitoring` | 그대로 렌더(10객체 · (kind, 이름)은 같다) — 라이브라면 AppProject `platform` · `vault-platform` 조건이 그 ns를 받아 bootstrap 사본이 `monitoring`에 생긴다(추론 — 설정 원문 · 〔VB2-1〕) | 15.10(ns) |
| (r3) `ak-es-noprop` ES `authentik-secret-key`의 `property` 삭제 · `ak-es-gjson` 같은 자리 `property: "@this"` | 그대로 렌더 — ESO 2.10.0은 kv 비밀 전체(`bootstrap_password` · `bootstrap_token` · `secret_key`)를 JSON으로 그 Secret 키에 넣는다 → server · worker `AUTHENTIK_SECRET_KEY`(원문 판독 · 〔VB2-2〕) | 15.4 ⑧ |
| (r3) `ak-es-noprop-none` `ak-ok-none` + 위 property 삭제 | 9객체 — `none` 단계에서도 같은 길 | 15.4 ⑧(`none`) |
| (r3) `ak-sidecar` `server.extraContainers` — 같은 이미지 · env · `envFrom` · securityContext · 마운트 + `command: [sh, -c, …]` | server 컨테이너 둘 — 이미지 · env 규칙을 모두 지키는 임의 명령 | 15.3(컨테이너 꼴 · 〔VB2-5〕) |
| (r3) `ak-init` `worker.initContainers` — 같은 이미지 · env(bootstrap 포함) · `envFrom` · securityContext + `command: [sh, -c, true]` | worker initContainers 1 | 15.3(컨테이너 꼴) |
| (r3) `ak-mount-extra` worker 주 컨테이너 마운트 + `blueprints-cm-ak-bp-core` → `/etc/pg/ca.crt`(subPath `ca.crt` · kustomize 패치) | 볼륨은 그대로 · 마운트 하나 더 — CA 파일을 ConfigMap으로 덮는 길 | 15.13(마운트 · 〔VB2-5〕) |
| (확정) `ak-es-target-manifest` ES `authentik-bootstrap`의 `spec.target.manifest: {apiVersion: v1, kind: ConfigMap}` | 그대로 렌더(10객체) — ESO 2.10.0 일반 대상(컨트롤러 `--unsafe-allow-generic-targets`가 있을 때만 돈다 · 라이브 인자에 없음)이면 bootstrap 값이 ConfigMap에 실려 agent-view가 읽는다(〔VA3-1〕 · 〔VB3-2〕) | 15.4 ⑧(target 키) |
| (확정) `ak-es-orphan` 같은 ES의 `spec.target.creationPolicy: Orphan` | 그대로 렌더 — T116 2단계에서 ES를 지워도 Secret `authentik-bootstrap`이 GC되지 않는다(§5-2 2단계 확인이 잡는 길 · 〔VB3-2〕) | 15.4 ⑧(`Owner`) |
| (확정) `ak-probe-exec` `worker.livenessProbe.exec.command: [sh, -c, "true"]` | worker 주 컨테이너 livenessProbe = exec `sh -c` — 차트 값 한 줄로 bootstrap env를 가진 컨테이너 안에서 셸 명령이 돈다(출력은 kubelet 이벤트 · 〔VB3-1〕) | 15.3(프로브 처리기) |
| (확정) `ak-lifecycle` `worker.lifecycle.postStart.exec.command: [sh, -c, "true"]` | worker 주 컨테이너에 `lifecycle` — 같은 길(〔VB3-1〕) | 15.3(`lifecycle`) |
| (r3 · 기록만) 검증 B `b2-sa-deprecated` worker 파드 `serviceAccount: authentik`(사라진 별칭 필드) | 그대로 렌더 — 15.2는 `serviceAccountName`만 보아 지나가지만, API 서버가 그 값을 `serviceAccountName`으로 옮기고 ServiceAccount 입장 제어가 없는 SA를 거부한다(identity SA = `default` 하나 — 검증 B 라이브 실측 · 15.10이 SA 객체를 막는다) → 효과 없음 | 사례 0(P-48) |

### D5 gitops 검사 보강(Q10 — 시험 먼저)

#### D5-1 표 두 행(vsh 코드 사본 — 계약이 정본)

- `HELM_CHART_TABLE`(vsh:562–570)에 `authentik https://charts.goauthentik.io` — 계약 표(gr:299–307) 행과 같은 날(커밋 ① → PR-A).
- `HELM_PORT_KEYS`(vsh:468–475)에 `authentik .server.containerPorts.http 9000`. 짝은 `PORT_TABLE`의 `identity 9000 authentik`(vsh:443 — 이미 있다). 값이 있을 때만 대조하므로 values에 `server.containerPorts.http: 9000`을 명시한다(C-5).

#### D5-2 검사 15 AK(`check_15_authentik` — `check_14_app` 뒤에 부른다 · vsh:5098)(r1 — P-6 · P-7 · P-12 · r2 — P-17 · P-18 · P-26 · P-28–P-31 · r3 — P-40 · P-41 · P-44 · P-45 · P-48 · P-49 · 확정 — P-50 · P-51)

| id | 판정 | 계약 ② 조항 · 근거 |
|---|---|---|
| 15.0 AK-render | fail-closed: `platform/authentik` 렌더 없음(kustomize build 실패 — 차트 가드 · 허용 목록 블록 포함) · Deployment `authentik-server` · `authentik-worker`가 없거나(하나만 없어도) 둘 이상 · yq 추출 실패 · **저장소 루트**에서 그 렌더에 Deployment가 없음 · (r1) kustomization `helmCharts`에 `authentik` 항목이 있으면 그 판의 차트 tgz를 받아 sha256 = `AK_CHART_PINS`의 그 판 값(판이 표에 없거나 값이 다르면 FAIL) · (r2 — P-26) 받는 꼴 = 그 repo의 `index.yaml`에서 그 판 항목의 `urls`를 읽어 `curl`로 임시 디렉터리에(helm 캐시 쓰기 0 — gitops `platform/cnpg/README.md`:162–163 선례: 이 워크스테이션의 `helm pull --repo …`는 캐시 오류를 냈다) · 받기 실패 = `[FAIL] 15.0 AK-render — … tgz 받기 실패`(fail-closed) · (r3 — P-49) 받는 명령 = `curl -q -fsSL --proto =https --proto-redir =https --max-time 60 --max-filesize 1048576 -o <임시 파일> <URL>`(상한 1 MiB — 2026.8.7 tgz 실측 122,343바이트의 약 8.6배 · 정수 MiB) · `urls`의 값이 상대 URL이면 repo URL(`https://charts.goauthentik.io/`) 기준으로 푼 뒤, 결과가 `https://`로 시작하지 않으면(`http://` · `file://` 등) 받지 않고 FAIL · FAIL 줄에는 URL까지만 싣는다(응답 본문 · curl 진단 0). 렌더의 나머지 객체는 15.10이 정확 집합으로 본다. 부분 트리(픽스처)에서 Deployment가 없으면 `[PASS] 15 AK — … 대상 없음(부분 트리)`(15.11은 따로 돈다) | ⓪ 기반 · 〔B-11〕 ⑤ · 〔VA-7〕 · 〔VB2-7〕 |
| 15.1 AK-svc | (r2 — P-17) 렌더의 **모든** Service: `spec.type` ∈ {`ClusterIP`, 빈 값} · `externalIPs` · `loadBalancerIP` · `loadBalancerSourceRanges` · `externalTrafficPolicy` 없음 · 포트마다 `nodePort` 없음(앱 검사 14.7과 같은 규칙 — vsh:240) / Service `authentik-server` 정확히 1 · 포트 집합 = 정확히 {`http` 9000 → targetPort 9000, `https` 443 → targetPort 9443}(이름 · port · targetPort) | ① Service http = 9000 · 〔B-3〕 · 〔VB-2〕 |
| 15.2 AK-sa | 렌더 전체의 ServiceAccount · Role · RoleBinding · ClusterRole · ClusterRoleBinding = 0 · 두 Deployment `automountServiceAccountToken: false`(줄 없음 = FAIL) · `serviceAccountName`은 없거나 `default` | ② automount false · SA/RBAC 0 |
| 15.3 AK-psa | 두 Deployment 파드 securityContext `runAsNonRoot: true` · `seccompProfile.type: RuntimeDefault` / 모든 컨테이너(initContainers 포함) `allowPrivilegeEscalation: false` · `capabilities.drop` ∋ `ALL` · `runAsNonRoot: true` · `seccompProfile.type: RuntimeDefault` · `privileged` ≠ true · `capabilities.add` 없음 · (r2 — P-30) 두 Deployment 파드 spec `hostNetwork` · `hostPID` · `hostIPC` ≠ true · 모든 컨테이너 `ports[].hostPort` 없음(라이브는 PSA restricted가 입장에서 막는다 — CI 쪽 값싼 탐지) · (r3 — P-48) **컨테이너 꼴**: Deployment마다 `containers` = 정확히 하나이고 그 이름이 `AK_CONTAINERS`대로(`authentik-server` → `server` · `authentik-worker` → `worker`) · `initContainers` 0(키 없음 또는 빈 목록) · 그 컨테이너에 `command` 없음 · `args` = 정확히 [`server`] / [`worker`](차트 `extraContainers` · `initContainers` · 사이드카 · 패치로 생긴 컨테이너 = FAIL) — 그래서 15.4 · 15.6의 「두 컨테이너」 = 두 **주 컨테이너**다 · (확정 — P-51) 주 컨테이너에 `lifecycle` 없음 · 프로브 셋(`startupProbe` · `livenessProbe` · `readinessProbe`)이 모두 있고 각 처리기가 정확히 `AK_PROBES`의 그 항목(아래 상수 — 계약 ③ 사본 · 렌더 실측): 처리기 키(`exec` · `httpGet` · `tcpSocket` · `grpc` 가운데 있는 것)가 정확히 하나이고 server = `httpGet`(키 = 정확히 {`path`, `port`} · `port` = `http` · `path` = startup · liveness `/-/health/live/` · readiness `/-/health/ready/`) · worker = `exec`(키 = 정확히 {`command`} · `command` = [`ak`, `healthcheck`]) — 시간 값(`initialDelaySeconds` · `periodSeconds` · `timeoutSeconds` · `successThreshold` · `failureThreshold` · `terminationGracePeriodSeconds`)은 보지 않는다(U-2가 startupProbe 임계를 바꿀 수 있다). exec 프로브 출력은 kubelet 이벤트에 실리고 agent-view가 이벤트 · 로그를 읽으므로, bootstrap env를 가진 컨테이너 안 명령이 값을 흘리는 길(프로브 · 훅)을 닫는다 | ③ securityContext 4항목(두 겹) · 컨테이너 꼴 · 〔VB-10〕 · 〔VB2-5〕 · 〔VB3-1〕 |
| 15.4 AK-secret | ① 차트 Secret `authentik`: (r2 — P-28 · r3 — P-41) 키 집합 = 정확히 `AK_CHART_SECRET_KEYS`의 그 판 행(판 V = 15.5와 같은 자리 — Deployment 라벨 `helm.sh/chart`의 `authentik-<V>`의 V · V 행이 표에 없으면 FAIL · 2026.8.7 행 = 렌더 실측 17 · 이름만 — 계약 밖 기록값) · 키 이름에 deny 낱말(`SECRET_KEY` · `PASSWORD` · `TOKEN` · `BOOTSTRAP` — 대소문자 무시) 0(기록값에도 둘 수 없다) · `stringData` 없음 ② 컨테이너 env에서 이름에 `SECRET_KEY` · `PASSWORD` · `TOKEN`이 든 항목 = `valueFrom.secretKeyRef`만(리터럴 `value` 금지 — `AUTHENTIK_BOOTSTRAP_EMAIL`은 이 셋이 없어 리터럴 허용) · 모든 `secretKeyRef.optional` ≠ true ③ 그 Secret 이름 = 같은 렌더 ExternalSecret의 `target.name` · `authentik`이 아님 · (r2 — P-28 · r3 — P-40) secretKeyRef를 쓰는 env는 `AK_ENV_REFS` 넷 가운데서만이고 짝이 정해져 있다 — bootstrap 단계 `none`이면 앞 둘(`AUTHENTIK_POSTGRESQL__PASSWORD` · `AUTHENTIK_SECRET_KEY`)만(표 밖의 env · 짝이 다른 env = FAIL · 부분 집합은 통과 — 빠진 것은 ④ · ⑦이 본다) ④ `AUTHENTIK_SECRET_KEY` · `AUTHENTIK_POSTGRESQL__PASSWORD`가 두 주 컨테이너 각각에 secretKeyRef로 **정확히 한 번씩**(없음 · 중복 = FAIL) ⑤ 컨테이너마다(initContainers 포함) `envFrom` = 정확히 [secretRef `authentik`](다른 secretRef · configMapRef · `prefix` = FAIL) ⑥ 렌더 ConfigMap의 `data` · `binaryData` 키 이름에 deny 낱말 0 ⑦ bootstrap 단계 표식 `AK_BOOTSTRAP_PHASE`: `worker-only` = Secret `authentik-bootstrap`을 가리키는 참조(env secretKeyRef · envFrom · volume)는 렌더의 모든 파드 템플릿 가운데 worker에만 · (r2 — P-17 · r3 — P-48) server 주 컨테이너(15.3 — initContainers 없음) env 이름에 `AUTHENTIK_BOOTSTRAP_` 접두 0 · worker 주 컨테이너의 `AUTHENTIK_BOOTSTRAP_*` = 정확히 {`_EMAIL`, `_PASSWORD`, `_TOKEN`} 각 한 번(그 밖 — `_PASSWORD_HASH` 포함 — 0 · OOBE를 닫는 전제) · (r3 — P-45) bootstrap 값을 읽는 ES = ⑧ 표의 `authentik-bootstrap` 행뿐(r2의 「`bootstrap_password` · `bootstrap_token` property를 읽는 ES = 정확히 {`authentik-bootstrap`}」을 ⑧이 대신한다 — property 글자만 세면 property 없음 · gjson 식이 지나간다) / `none` = `AUTHENTIK_BOOTSTRAP_*` 0 · `authentik-bootstrap` 참조 0 · ⑧ 표에서 `authentik-bootstrap` 행이 빠진다 ⑧ (r3 — P-45) **ExternalSecret 내용** = 정확히 `AK_ES_DATA`(계약 ④ 표의 사본): 렌더의 ES마다 이름 · `spec.target.name` · `spec.data[]`의 (secretKey, remoteRef.key, remoteRef.property)가 표와 순서 · 개수까지 같다(`@<단계>`가 붙은 행은 그 bootstrap 단계일 때만 — `none`이면 `authentik-bootstrap` 행이 빠진다 · 표에 없는 ES = FAIL · 표의 ES가 렌더에 없음 = FAIL — 15.10과 겹친다) · `data[]` 항목 키 = 정확히 {`secretKey`, `remoteRef`} · `remoteRef` 키 = 정확히 {`key`, `property`}(`version` · `metadataPolicy` · `conversionStrategy` · `decodingStrategy` 0) · `spec.dataFrom` 0 · `spec.target.template` 0 — property가 없으면 ESO 2.10.0은 kv 비밀 전체를 JSON으로, 키 이름이 아니면 gjson 식으로 읽는다(`providers/v1/vault/client_get.go`:171–173 · :183–188) · (확정 — P-50) ES마다 `spec.target` 키 = 정확히 {`creationPolicy`, `name`}(그 밖 키 — `template` · `manifest` 등 — 0) · `creationPolicy` = `Owner`(렌더 실측 — `Orphan`이면 T116 2단계에서 ES를 지워도 Secret이 GC되지 않고, `target.manifest`는 ESO 일반 대상이라 ConfigMap 등 agent-view가 읽는 객체에 값을 쓸 수 있다 · 오늘 효과는 0 — 일반 대상은 라이브 ESO에서 꺼져 있고 `Orphan`은 §5-2 2단계 확인이 잡는다 · 같은 급의 방어 겹) | ④ 차트 Secret 비밀 키 0 · ES data 표 · 〔A-8〕 ① · 〔B-4〕 · 〔B-16〕 ③ · 〔VB-2〕 · 〔VB-8〕 · 〔VA2-3〕 · 〔VA2-4〕 · 〔VB2-2〕 · 〔VB2-6〕 · 〔VA3-1〕 · 〔VB3-2〕 |
| 15.5 AK-image | 모든 컨테이너 image = `ghcr.io/goauthentik/server:<V>@sha256:<64 소문자 hex>` · V = Deployment 라벨 `helm.sh/chart`의 `authentik-<V>`의 V · kustomization에 `helmCharts[name=authentik].version`이 있으면 V와 같다 · (r2 — P-29) digest = `AK_IMAGE_PINS`의 V 값(판이 표에 없거나 다르면 FAIL — 계약 밖 기록값 · `AK_CHART_PINS`와 같은 급) | ⑤ tag = 차트 판 + digest · 〔VB-9〕 |
| 15.6 AK-env | 두 주 컨테이너(③ — initContainers 없음 · r3 — P-48) env에 `AUTHENTIK_POSTGRESQL__SSLMODE` = `verify-full` · `AUTHENTIK_POSTGRESQL__SSLROOTCERT` = `/etc/pg/ca.crt` · `AUTHENTIK_OUTPOSTS__DISCOVER` = `"false"`가 **정확히 한 번씩**(중복 = FAIL — 뒤의 것이 이긴다) · `AUTHENTIK_POSTGRESQL__CONN_OPTIONS` 없음(env · 차트 Secret 둘 다) · `/etc/pg`에 Secret `pg-main-ca` 볼륨 `readOnly: true` 마운트(그 밖의 `/etc/pg` 아래 마운트는 15.13이 막는다) · (r2 — P-28 · r3 — P-48) 주 컨테이너 env 이름 집합 = 정확히: server = `AK_ENV_NAMES`(7) · worker = `AK_ENV_NAMES` + `AK_BOOTSTRAP_ENV`(3 — `worker-only`일 때만) · 이름마다 정확히 한 번(그 밖 env 0 — 신뢰 프록시 CIDR · 디버그 env 등) | ⑥ SSLMODE/SSLROOTCERT · DISCOVER=false · 〔VB-8〕 |
| 15.7 AK-node | 두 Deployment `nodeSelector` = 정확히 {`role: platform`} | ⑦ nodeSelector |
| 15.8 AK-reload | 두 Deployment metadata.annotations `reloader.stakater.com/auto` = `"true"` · `argocd.argoproj.io/sync-wave` = `"1"` | ⑧ Reloader 어노테이션 |
| 15.9 AK-bp | worker의 `configMap` 볼륨이 가리키는 ConfigMap이 같은 렌더에 있다 | ⑨ |
| 15.10 AK-objects | (r2 — P-17 · 이름도 `AK-kinds`에서 바꿈 · r3 — P-44) 렌더 객체 (group, kind, ns, 이름) = 정확히 `AK_OBJECTS`의 (group, kind, `AK_RELEASE_NS`, 이름)(아래 상수 — group은 apiVersion의 `/` 앞 · core는 빈 group(`/<kind>` — 14.7 「kind(group 포함)」 선례 · vsh:702) · 공통 9 + 단계 표식별: ExternalSecret `authentik-bootstrap`은 `AK_BOOTSTRAP_PHASE` = `worker-only`일 때만 · Ingress `authentik`은 `AK_INGRESS_PHASE` = `g2`일 때만 · `g1` = Ingress 0) — 렌더의 **모든** 객체 `metadata.namespace` = `AK_RELEASE_NS`(`identity` — 키가 없거나 다르면 FAIL · kind · 이름이 표와 같아도) · 키마다 정확히 한 번 · 그 밖 객체 0(차트 부가물 · `additionalObjects` · kustomize 리소스 · 패치로 생긴 것 모두 — Secret은 `authentik` 하나라는 r1 조건도 여기에 담긴다) · Ingress가 있으면 (r2 — P-31) spec 키 = 정확히 {`ingressClassName`, `rules`}(`defaultBackend` · `tls` 등 0 — 앱 14.3이 `spec.defaultBackend` · `spec.tls`를 금지하는 것과 같은 뜻 · vsh:229–230) · 이름 `authentik` · `ingressClassName: traefik` · 규칙 1 = host `auth.joshuatech.dev` · 경로 1 = `/` Prefix · 백엔드 `authentik-server` 포트 이름 `http` · 어노테이션 키 = 정확히 {`traefik.ingress.kubernetes.io/router.entrypoints`, `traefik.ingress.kubernetes.io/router.tls`}(값 `websecure` · `"true"` — `router.tls.options` · `router.middlewares` 등 그 밖 0) · `spec.tls` 없음(spec 키 규칙에 담긴다) | ⑩ · 〔A-8〕 ② · 〔B-16〕 ⑥ · 〔VB-2〕 · 〔VB-11〕 · 〔VB2-1〕 |
| 15.11 AK-consumer | (저장소 렌더 전체 · 부분 트리 포함 — 15.0의 「대상 없음」과 따로 돈다) `secretStoreRef.name: vault-platform`인 ExternalSecret마다: (r2 — P-18) ⓐ `data[].remoteRef.key` · `dataFrom[].extract.key`를 `/`로 나눈 마디에 빈 마디(앞뒤 `/` · `//`) · `.` · `..`가 있으면 위치와 무관하게 FAIL(사실상 저장소 전체 규칙 — 오늘 걸리는 ES 0 · r2 실측) ⓑ 키를 path.Clean 규칙으로 정규화한 뒤 비교한다: `data[].remoteRef.key`가 `platform/authentik` 또는 `platform/authentik/…`이면 그 ES = `platform/authentik` 렌더에만 · `platform/db/authentik/owner`이면 {`platform/cnpg-databases`, `platform/authentik`} 렌더에만 · `dataFrom[]`의 `extract.key`가 그 두 경로이거나 `platform/authentik/…`(자식 — r2)이거나, `find`의 `path`가 없거나 그 경로의 접두(`platform` · `platform/db` 등)인 ES = 0(어느 디렉터리든) | ⑪ Q4 완화 「Secret 읽기 범위」의 기계 쪽 · 〔B-5〕 · 〔VB-3〕 · dm:159–162 소비자 열 |
| 15.12 AK-res | 두 Deployment `spec.replicas` = 1 · 각 주 컨테이너 `resources.requests` = 정확히 {cpu `100m`, memory `512Mi`} · `resources.limits` = 정확히 {memory `1Gi`(server) · `1536Mi`(worker)} — `limits.cpu` 없음(문자열 정확 일치 — 단위 환산 0) | ⑫ 과제 문면 「replicas 1 requests 512Mi」 · Q8 · 〔A-6〕 |
| 15.13 AK-vol | (r3 — P-48 · r2의 볼륨 허용 목록을 정확 집합으로) Deployment마다 파드 `volumes`의 (이름, 출처 종류, 출처 이름)과 주 컨테이너 `volumeMounts`의 (이름, `mountPath`, `readOnly`)가 정확히 `AK_MOUNTS`(아래 상수 — 계약 ⑬ 사본 · 렌더 실측) — 두 Deployment = 볼륨 `pg-ca`(secret `pg-main-ca`) · 마운트 `pg-ca` → `/etc/pg`(ro) / worker만 + 볼륨 `blueprints-cm-ak-bp-{core,providers,events}`(configMap `ak-bp-{core,providers,events}`) · 마운트 → `/blueprints/mounted/cm-ak-bp-{core,providers,events}`(readOnly 키 없음) — 순서 무관 · 항목마다 정확히 한 번 · 마운트에 `subPath` · `subPathExpr` 0 · 볼륨마다 출처 종류는 하나 · 그 밖(projected `serviceAccountToken` · 다른 secret · hostPath · emptyDir · downwardAPI · CA 경로를 덮는 subPath 마운트 등) 0 | ⑬ · 〔B-16〕 ⑤ · 〔VB2-5〕 |

- 그룹 PASS 줄(꼴 — 정확한 문구는 빌더): `[PASS] 15 AK — platform/authentik (rendered): Service authentik-server ClusterIP {http 9000->9000, https 443->9443} · SA/RBAC 0 · automount false ×2 · securityContext 4항목 ×2 · host 이름공간 · hostPort 0 · 컨테이너 server/worker 하나씩(init 0 · command 0 · lifecycle 0 · 프로브 = 기록 꼴) · 차트 Secret 키 17 = 기록값 2026.8.7 행(비밀 키 0) · env 비밀 = secretKeyRef(ES 3 · 짝 4) · ES data = 표(<3|2> · target Owner) · env 이름 7/10 · envFrom [authentik] ×2 · bootstrap = worker만(worker-only) · image ghcr.io/goauthentik/server:2026.8.7@sha256 = 기록값 ×2 · chart tgz = 기록값 · SSLMODE verify-full · SSLROOTCERT /etc/pg/ca.crt · DISCOVER false · nodeSelector role=platform · reloader · wave 1 · blueprint CM 3 · 객체 <n> 정확(ns identity · <g1|g2> · <worker-only|none>) · Ingress <0|1> · replicas 1 ×2 · requests 100m/512Mi · limits 1Gi/1536Mi · 볼륨 · 마운트 = 기록 집합 · 소비자 자리`(r3 — 컨테이너 꼴 · ES data · ns · 마운트를 더했다 · 확정 — `lifecycle` · 프로브 · ES target을 더했다).
- FAIL 줄 꼴: `[FAIL] 15.n AK-<이름> — platform/authentik (rendered) <kind>/<ns>/<name>: <무엇이 다른가>`(15.11은 `<디렉터리> ExternalSecret/<ns>/<name>`) — 값은 계약 값(포트 · 경로 · 이름 · 판)만 싣고 env 값 · Secret 데이터 · ConfigMap 값은 싣지 않는다(이름만).
- 코드 상수(vsh — 계약 「(T080)」 줄의 사본): `AK_DIR='platform/authentik'` · `AK_RELEASE_NS='identity'`(r3 — 15.10의 ns 판정) · `AK_DEPLOYS='authentik-server authentik-worker'` · `AK_SERVICE='authentik-server'` · `AK_SVC_PORTS='http:9000:9000 https:443:9443'` · `AK_IMAGE_REPO='ghcr.io/goauthentik/server'` · `AK_CHART_SECRET='authentik'` · `AK_CHART_SECRET_DENY='SECRET_KEY PASSWORD TOKEN BOOTSTRAP'`(차트 Secret · ConfigMap 키) · `AK_ENV_REF_WORDS='SECRET_KEY PASSWORD TOKEN'`(env는 secretKeyRef만) · `AK_ENV_REQUIRED='AUTHENTIK_SECRET_KEY AUTHENTIK_POSTGRESQL__PASSWORD'` · `AK_ENVFROM_SECRET='authentik'` · `AK_ENV_EXACT`(셋) · `AK_CA_SECRET='pg-main-ca'` · `AK_CA_PATH='/etc/pg'` · `AK_NODE_SELECTOR='role=platform'` · `AK_OBJECTS`(r2 — 아래 · r1의 `AK_KINDS`를 대신한다 · r3 — group 포함 꼴) · `AK_ENV_NAMES` · `AK_ENV_REFS`(r2 — 아래) · (r3) `AK_CONTAINERS` · `AK_ES_DATA` · `AK_MOUNTS` · (확정 — P-51) `AK_PROBES`(아래) · `AK_INGRESS_HOST='auth.joshuatech.dev'` · `AK_INGRESS_ANNOT_KEYS`(둘) · `AK_INGRESS_PHASE='g1'`(PR-B가 `g2` — 계약 줄 먼저) · `AK_BOOTSTRAP_SECRET='authentik-bootstrap'` · `AK_BOOTSTRAP_ENV`(EMAIL · PASSWORD · TOKEN) · `AK_BOOTSTRAP_PHASE='worker-only'`(T116이 `none` — 계약 줄 먼저) · `AK_REPLICAS=1` · `AK_REQUESTS='cpu=100m memory=512Mi'` · `AK_LIMITS='authentik-server=1Gi authentik-worker=1536Mi'` · (r3 — r2의 `AK_VOL_ALLOW`(secret 하나 · configMap 셋 — worker)는 `AK_MOUNTS`가 대신한다) · `AK_KV_PATH='platform/authentik'` · `AK_KV_OWNER='platform/db/authentik/owner'` · `AK_KV_OWNER_DIRS='platform/cnpg-databases platform/authentik'` · `AK_CHART_PINS='2026.8.7=6308b057c0c9a3e1b57d38eb42825bb2ce667c4e4d4caf3ee880f6ca0ecc97bf'`(판 올림 PR이 한 줄 더한다) · (r2) `AK_IMAGE_PINS` · `AK_CHART_SECRET_KEYS`(아래 — r3부터 판 키 꼴) — 이 셋만 계약 밖 코드 기록값이다(「차트 올림은 계약 변경이 아니다」 gr:297).
- (r2 — P-17 · P-28 · P-29 · r3 — P-41 · P-44 · P-45 · P-48 · 확정 — P-50 · P-51) 렌더에서 뽑은 상수 — 값은 D4 렌더 실측에서 뽑았다(증거 r1 · r2 · r3 `g1-render.yaml` · `g2-render.yaml` — 세 판의 렌더는 바이트 같다 · 이름 · 경로 · 짝 · 키 이름 · digest만 · 값 0)
  - `AK_OBJECTS='/ConfigMap/ak-bp-core /ConfigMap/ak-bp-events /ConfigMap/ak-bp-providers apps/Deployment/authentik-server apps/Deployment/authentik-worker external-secrets.io/ExternalSecret/authentik-db-owner external-secrets.io/ExternalSecret/authentik-secret-key external-secrets.io/ExternalSecret/authentik-bootstrap@worker-only networking.k8s.io/Ingress/authentik@g2 /Secret/authentik /Service/authentik-server'`(계약 사본 · r3 — P-44: `<group>/<kind>/<이름>` · core group은 빈 값(`/<kind>` — vsh:702 `APP_KIND_WHITELIST`와 같은 꼴) · ns는 모두 `AK_RELEASE_NS`) — `@<표식 값>`이 붙은 항목은 그 단계 표식일 때만 있어야 한다(G1 · `worker-only` = 10 · G2 · `worker-only` = 11 · `none`이면 9 · 10) ← 이름 g1-render.yaml:8 · :18 · :28(ConfigMap) · :59(Secret) · :73(Service) · :105 · :255(Deployment) · :422 · :448 · :470(ExternalSecret) · g2-render.yaml:497(Ingress) / apiVersion(group) g1:1 · :11 · :21 · :31 · :62(`v1`) · :91 · :241(`apps/v1`) · :417 · :443 · :465(`external-secrets.io/v1`) · g2:487(`networking.k8s.io/v1`) / ns `identity` g1:9 · :19 · :29 · :60 · :74 · :106 · :256 · :423 · :449 · :471 · g2:498
  - (r3 — P-48) `AK_CONTAINERS='authentik-server=server authentik-worker=worker'`(계약 사본 — Deployment마다 컨테이너 이름 = `args`의 유일한 원소 · `command` 없음 · initContainers 없음) ← g1-render.yaml:140–142 · :178(server) · :290–292 · :341(worker)
  - (r3 — P-45) `AK_ES_DATA='authentik-db-owner|authentik-db-owner|password|platform/db/authentik/owner|password authentik-secret-key|authentik-secret-key|secret_key|platform/authentik|secret_key authentik-bootstrap@worker-only|authentik-bootstrap|bootstrap_password|platform/authentik|bootstrap_password authentik-bootstrap@worker-only|authentik-bootstrap|bootstrap_token|platform/authentik|bootstrap_token'`(계약 사본 · 비밀 아님 — 원소 하나 = data 항목 하나 `<ES 이름>[@단계]|<target.name>|<secretKey>|<remoteRef.key>|<remoteRef.property>` · 같은 ES의 원소 순서 = `data[]` 순서 · 원소 수 = 항목 수 · `none`이면 `@worker-only` 원소가 빠진다) ← authentik-db-owner g1-render.yaml:448 · target :463 · data :452–455 / authentik-secret-key :470 · :485 · :474–477 / authentik-bootstrap :422 · :441 · :426–429 · :430–433. 실측(P-45가 「렌더와 다르면 실측대로」라 한 셋): 항목 키 = {`remoteRef`, `secretKey`} · `remoteRef` 키 = {`key`, `property`} · `spec.dataFrom` 없음 · `spec.target` 키 = {`creationPolicy`, `name`}(`template` 없음) — 판정 문장과 같아 그대로 묶는다. (확정 — P-50) `spec.target` 키 정확 집합과 `creationPolicy` = `Owner`도 15.4 ⑧이 묶는다(새 상수 없음 — 판정에 고정 · 계약 ④ 사본) ← target g1-render.yaml:439–441(authentik-bootstrap) · :461–463(authentik-db-owner) · :483–485(authentik-secret-key) · `creationPolicy` :440 · :462 · :484
  - (r3 — P-48) `AK_MOUNTS='authentik-server|vol|pg-ca|secret|pg-main-ca authentik-server|mnt|pg-ca|/etc/pg|ro authentik-worker|vol|pg-ca|secret|pg-main-ca authentik-worker|vol|blueprints-cm-ak-bp-core|configMap|ak-bp-core authentik-worker|vol|blueprints-cm-ak-bp-providers|configMap|ak-bp-providers authentik-worker|vol|blueprints-cm-ak-bp-events|configMap|ak-bp-events authentik-worker|mnt|pg-ca|/etc/pg|ro authentik-worker|mnt|blueprints-cm-ak-bp-core|/blueprints/mounted/cm-ak-bp-core|- authentik-worker|mnt|blueprints-cm-ak-bp-providers|/blueprints/mounted/cm-ak-bp-providers|- authentik-worker|mnt|blueprints-cm-ak-bp-events|/blueprints/mounted/cm-ak-bp-events|-'`(계약 사본 — 원소 `<Deployment>|vol|<이름>|<출처 종류>|<출처 이름>` · `<Deployment>|mnt|<이름>|<mountPath>|<ro = readOnly true · - = readOnly 키 없음>` · 순서 무관 · subPath 0) ← server 볼륨 g1-render.yaml:236–239 · 마운트 :221–224 / worker 볼륨 :403–415 · 마운트 :383–392
  - (확정 — P-51) `AK_PROBES='authentik-server|startupProbe|httpGet|/-/health/live/|http authentik-server|livenessProbe|httpGet|/-/health/live/|http authentik-server|readinessProbe|httpGet|/-/health/ready/|http authentik-worker|startupProbe|exec|ak,healthcheck authentik-worker|livenessProbe|exec|ak,healthcheck authentik-worker|readinessProbe|exec|ak,healthcheck'`(계약 사본 — 원소 `<Deployment>|<프로브>|httpGet|<path>|<port 이름>` · `<Deployment>|<프로브>|exec|<command 원소를 쉼표로 이은 것>` · Deployment마다 프로브 셋 정확히 · 처리기만 — 시간 값 0) ← server 주 컨테이너 livenessProbe g1-render.yaml:169–177(httpGet :171–173) · readinessProbe :189–197(:191–193) · startupProbe :212–220(:214–216) / worker livenessProbe :331–340(exec :332–335) · readinessProbe :349–358(:350–353) · startupProbe :373–382(:374–377) · 두 컨테이너 모두 `lifecycle` 줄 없음(g2-render.yaml의 같은 줄 번호도 같다)
  - `AK_ENV_NAMES='AUTHENTIK_POSTGRESQL__SSLMODE AUTHENTIK_POSTGRESQL__SSLROOTCERT AUTHENTIK_POSTGRESQL__PASSWORD AUTHENTIK_SECRET_KEY AUTHENTIK_OUTPOSTS__DISCOVER AUTHENTIK_WEB__BASE_URL AUTHENTIK_DISABLE_STARTUP_ANALYTICS'`(계약 사본 · 7 — 두 컨테이너 공통) ← server g1-render.yaml:144 · :146 · :148 · :153 · :158 · :160 · :162 = worker :294 · :296 · :298 · :303 · :308 · :310 · :312 · worker만 더하는 `AK_BOOTSTRAP_ENV` ← :314 · :316 · :321
  - `AK_ENV_REFS='AUTHENTIK_POSTGRESQL__PASSWORD=authentik-db-owner/password AUTHENTIK_SECRET_KEY=authentik-secret-key/secret_key AUTHENTIK_BOOTSTRAP_PASSWORD=authentik-bootstrap/bootstrap_password AUTHENTIK_BOOTSTRAP_TOKEN=authentik-bootstrap/bootstrap_token'`(계약 사본 · 넷 — D6 표와 같다) ← g1-render.yaml:148–157 · :298–307 · :316–325
  - `AK_CHART_SECRET_KEYS='2026.8.7=AUTHENTIK_EMAIL__PORT,AUTHENTIK_EMAIL__TIMEOUT,AUTHENTIK_EMAIL__USE_SSL,AUTHENTIK_EMAIL__USE_TLS,AUTHENTIK_ENABLED,AUTHENTIK_ERROR_REPORTING__ENABLED,AUTHENTIK_ERROR_REPORTING__ENVIRONMENT,AUTHENTIK_ERROR_REPORTING__SEND_PII,AUTHENTIK_EVENTS__CONTEXT_PROCESSORS__ASN,AUTHENTIK_EVENTS__CONTEXT_PROCESSORS__GEOIP,AUTHENTIK_LOG_LEVEL,AUTHENTIK_OUTPOSTS__CONTAINER_IMAGE_BASE,AUTHENTIK_POSTGRESQL__HOST,AUTHENTIK_POSTGRESQL__NAME,AUTHENTIK_POSTGRESQL__PORT,AUTHENTIK_POSTGRESQL__USER,AUTHENTIK_WEB__PATH'`(계약 밖 기록값 · (r3 — P-41) 판 키 꼴 `<판>=<키,키,…>`(판 사이는 공백 — `AK_CHART_PINS` · `AK_IMAGE_PINS`와 같은 급) · 2026.8.7 행 = 17 · 판 V는 15.5와 같은 `helm.sh/chart` 라벨에서 읽고 V 행이 없으면 FAIL · 판 올림 PR이 새 판 렌더로 한 줄 더한다) ← 키 g1-render.yaml:33–49 · 판 라벨 :58(Secret) · :104 · :254(Deployment)
  - `AK_IMAGE_PINS='2026.8.7=sha256:1675a017c46ba7f4f15333aeafeeb64538c581673bcbcd36af872cdf7de4e7f7'`(계약 밖 기록값 — 판 올림 PR이 한 줄 더한다 · L7 attestation과 같은 digest) ← g1-render.yaml:167 · :329
- 값을 바꿀 때(VD-T080-mem → Q8 재질문 · 단계 전환 · env를 더하거나 뺄 때)는 계약 「(T080)」 줄을 먼저 고친다. 판 올림의 기록값(`AK_CHART_PINS` · `AK_IMAGE_PINS` · `AK_CHART_SECRET_KEYS`)만 계약 변경 없이 바꾼다(r2). (r3 — P-41) 셋 모두 판 키 꼴이라 판 올림 PR은 새 판 한 줄을 더하고 옛 판 줄을 남긴다(렌더 사본 픽스처는 옛 판 라벨이라 기본 사본 사례 기대가 판 올림에 닿지 않는다). 판을 바꾸지 않고 차트 Secret 키를 늘리거나 줄이는 변경(values `authentik.*` — 예: 신뢰 프록시 CIDR `authentik.listen.trusted_proxy_cidrs`)은 판 올림이 아니다 — 계약 「(T080)」 줄 ④에 그 키 이름을 먼저 적고 그 판 행을 함께 고친다(차트 기본 키 — 그 판의 기본 values로 렌더되는 키 — 밖의 더함 · 뺌만 이름으로 적는다 · 지금 0 · ⑥의 「계약 먼저」와 같은 급). (확정 — P-51) 프로브의 시간 값(U-2의 startupProbe `failureThreshold` 등)은 15.3이 보지 않으므로 계약 변경 없이 바꾼다 — 처리기(경로 · 포트 이름 · exec 명령)나 `lifecycle`을 바꿀 때만 계약 「(T080)」 줄 ③을 먼저 고친다.
- (r2) 15 AK는 값을 보지 않는다 — 차트 Secret 키를 늘리지 않는 값 변경(예: `authentik.log_level: trace`)은 잡지 않는다(PR 리뷰 몫 · 〔VB-8〕의 셋째 탐침 가운데 키가 늘지 않는 부분).
- (r3 — P-48) 옛 `serviceAccount` 별칭(검증 B `b2-sa-deprecated` — worker 파드 `serviceAccount: authentik`)은 15.2가 `serviceAccountName`만 보아 지나가지만 효과가 없다 — API 서버가 그 값을 `serviceAccountName`으로 옮기고 ServiceAccount 입장 제어가 없는 SA를 거부한다(identity SA = `default` 하나 — 검증 B 라이브 실측 · SA 객체는 15.10이 막는다). 기록만 한다(사례 0 — D4-6 변이 표).
- 3.6(automount lint 범위 — vsh:783)은 넓히지 않는다 — 15.2가 authentik을 덮는다(Q10 「3.6 범위 확장(선택)」은 택하지 않음).
- 차트를 쓰지 않는 다른 검사와의 관계: 13 RBAC는 렌더 RBAC 0이라 바뀌지 않는다 · 4b는 블록 표기라 이 이미지를 보지 않는다(15.5가 대신한다) · 14.x는 `apps/**`만 · 3.x(ES 규약)는 store ↔ 위치 · 키 꼴만 보고 경로별 소비자는 보지 않는다(15.11이 맡는다) · (r2) 3.1의 키 꼴(vsh:775 — 접두 뒤 `[a-z0-9_./-]+`)은 빈 마디 · `.` · `..`를 받는다 — `vault-platform` ES에서는 15.11 ⓐ가 막는다(`dataFrom.find`는 이미 3.0이 막는다 — vsh:1567).

#### D5-3 render-diff 한도(C-10)

- vyml render-diff job `timeout-minutes: 15` → `25`. 그 위 주석을 공식으로 고친다: 「스텝 3의 디렉터리당 렌더 한도(60초 + 정리 10초)와 맞춘 값 — 네트워크를 쓰는 helm 디렉터리가 PR 쪽 · main 쪽 모두 한도에 걸려도 (PR 쪽 수 + main 쪽 수) × 70초 + 여유 ≥ 3분 안에 끝나야 한다. T080 뒤 7 + 7 = 16분 20초 · SP-1 끝 예상 9 + 9 = 21분. helm 디렉터리를 더하는 PR이 이 값을 다시 계산한다」. 스텝 3 `render_k` 주석의 「job의 timeout-minutes와 맞춘 값」은 그대로.
- `tests/README.md`:47의 「helm 디렉터리 넷이 … 약 9분 20초 … job 한도는 15분」을 같은 공식으로 고친다. :49의 「오늘의 차트 넷은 결정적이다」는 고치지 않는다(W-15 — 기록만 · authentik 렌더도 결정적이다).
- (r1) validate job(30분 — vyml:139)은 바꾸지 않는다. 새 사례로 자기검사가 늘어 job ≈ 24분 54초 추정(확정 — 사례 113 · D5-4) — CI 첫 실행이 26분을 넘으면 같은 PR에서 한도를 다시 계산한다(R-14).

#### D5-4 시험 먼저 — 사례(vts · 전용 트리 `tests/fixtures/ak-render/<사례>/platform/authentik/`)(r1 — P-6 · P-7 · P-12 · P-14 · r2 — P-15 · P-17 · P-18 · P-28–P-31 · r3 — P-40–P-42 · P-44 · P-45 · P-48 · 확정 — P-50 · P-51)

픽스처 = G1 렌더의 Secret · Service · Deployment 둘(`chart-render.yaml`) + D4-2 · D4-3 그대로 + 사례별 변이 하나(`kustomization.yaml`은 `resources`만 — helm 0). 15.11 사례는 같은 트리의 다른 디렉터리(`platform/<디렉터리>/` — 순수 매니페스트 ES 하나)를 더한다. REL 선례처럼 사례마다 `+`(있어야 할 줄) · `-`(없어야 할 줄)로 판정하고 종료 코드는 근거로 쓰지 않는다(부분 트리 — vts:699). (r2 — P-15) **모든 사례**(이 표 전부 — `helm-src/authentik-allow` · `pol-port-authentik` 포함)는 단계 표식 둘을 명시한 vsh 사본으로 돈다(C-9). 「사본」 열 = 그 사본의 표식 · 기록값이고, 「—」 = 기본값 `g1 · worker-only`(기록값은 실제 vsh와 같다)다. 칸에 적은 것만 바꾼다. (r3 — P-42) 「원본 값」 = 원본 vsh의 표식 · 기록값 줄을 그 값 그대로 둔 사본이다(준비 판정이 같은 값 조합을 정상으로 받는지 본다). 그래서 실제 vsh의 단계 표식은 사례 기대에 닿지 않는다 — PR-B(`g2`) · T116(`none`)에서 기대 불변. 「조항」 열 = 계약 ② 조항 번호(§4-2 ② — ⓪–⑬)이고, 조항마다 음성 사례가 하나 이상이다(〔A-9〕 · 변이 근거 = D4-6).

| 사례 | 변이 | 조항 | 사본 | 기대(+ 있어야 · − 없어야) |
|---|---|---|---|---|
| `ak-ok-g1` | 없음 | 전부 | — | `+[PASS] 15 AK — platform/authentik (rendered):` · `-[FAIL] 15.` |
| `ak-ok-g2` | + Ingress(D4-4) | ⑩ | `g2` | `+[PASS] 15 AK` · 줄에 `Ingress 1` · `-[FAIL] 15.` |
| `ak-ok-none` | worker bootstrap env 셋 · ES `authentik-bootstrap` 삭제 | ④⑦⑧ | `none` | `+[PASS] 15 AK` · `-[FAIL] 15.` — (r3 — P-40) 15.4 ③ 통과(secretKeyRef env 둘 = 넷의 부분 집합) · ⑧ 통과(`AK_ES_DATA`에서 `authentik-bootstrap` 행이 빠진다) |
| `ak-copy-same` | Deployment 둘 삭제(부분 트리 — `ak-no-deploy`와 같은 트리 · 단계 표식에 닿지 않는다) | (사본 준비) | 원본 값 | (r3 — P-42) 사본 준비 성공(표식 · 기록값 줄의 원본 grep 수 = 1 · 사본 줄 = 원본 줄 — 준비 실패면 `fail_case`) · `+[PASS] 15 AK — … 대상 없음` · `-[FAIL] 15.` — 원본 값이 단계마다 달라도(PR-A `g1 · worker-only` · PR-B `g2 · worker-only` · T116 `g1 · none`) 기대가 같다 |
| `ak-no-deploy` | Deployment 둘 삭제(부분 트리) | ⓪ | — | `+[PASS] 15 AK — … 대상 없음` · `-[FAIL] 15.` |
| `ak-deploy-dup` | server Deployment 문서 하나 더(같은 이름) | ⓪ | — | `+[FAIL] 15.0 AK-render` … 둘 이상 |
| `ak-worker-missing` | worker Deployment만 삭제 | ⓪ | — | `+[FAIL] 15.0 AK-render` … `authentik-worker` |
| `ak-helm-guard`(helm · 네트워크) | 실제 helmCharts(D4-1) + valuesInline 최상위 `nodeSelector`(n3) | ⓪ | — | `+[FAIL] 1 KUST — kustomize build 실패: platform/authentik` · `+[FAIL] 15.0 AK-render` · `-[PASS] 15 AK` |
| `ak-chart-pin`(helm · 네트워크) | D4-1–D4-3 그대로 | ⓪ | `AK_CHART_PINS` 값 = 다른 64 hex | `+[FAIL] 15.0 AK-render` … `tgz sha256` · `-[PASS] 15 AK` |
| `ak-svc-80` | Service `http` port 80(n5) | ① | — | `+[FAIL] 15.1 AK-svc` · `-[PASS] 15 AK` |
| `ak-svc-target` | `http` targetPort 9001 | ① | — | `+[FAIL] 15.1 AK-svc` |
| `ak-svc-lb` | `type: LoadBalancer` + `externalIPs: [192.0.2.10]`(va) | ① | — | `+[FAIL] 15.1 AK-svc` … `type` · `externalIPs` |
| `ak-svc-nodeport` | `type: NodePort` + `nodePort` 30080 · 30443(vh) | ① | — | `+[FAIL] 15.1 AK-svc` … `nodePort` |
| `ak-svc-lbfields` | `type: ClusterIP` 그대로 + `loadBalancerIP` · `loadBalancerSourceRanges` · `externalTrafficPolicy: Local` | ① | — | `+[FAIL] 15.1 AK-svc` |
| `ak-svc-extra-port` | 셋째 포트 `metrics` 9300 | ① | — | `+[FAIL] 15.1 AK-svc` … 포트 집합 |
| `ak-svc-metrics` | (r2) + Service `authentik-server-metrics` `type: LoadBalancer` 포트 `metrics` 9300(차트 `server.metrics.*` 렌더 그대로) | ①⑩ | — | `+[FAIL] 15.10 AK-objects` … `Service/authentik-server-metrics` · `+[FAIL] 15.1 AK-svc` … `type` |
| `ak-addl-service` | (r2) + Service `ak-extra` `type: LoadBalancer` 9000(차트 `additionalObjects`) | ①⑩ | — | `+[FAIL] 15.10 AK-objects` · `+[FAIL] 15.1 AK-svc` … `type` |
| `ak-addl-extip` | (r2) + Service `ak-intercept` `type: ClusterIP` + `externalIPs: [203.0.113.10]` 443 → 9000(`additionalObjects`) | ①⑩ | — | `+[FAIL] 15.10 AK-objects` · `+[FAIL] 15.1 AK-svc` … `externalIPs` |
| `ak-rbac` | n2의 SA · Role · RoleBinding · ClusterRole · CRB 추가 | ②⑩ | — | `+[FAIL] 15.2 AK-sa`(kind마다) · `+[FAIL] 15.10 AK-objects` |
| `ak-automount` | server Deployment의 automount 줄 삭제(n1) | ② | — | `+[FAIL] 15.2 AK-sa` … `authentik-server` |
| `ak-sa-name` | worker `serviceAccountName: authentik` | ② | — | `+[FAIL] 15.2 AK-sa` |
| `ak-psa-pod-nonroot` | server 파드 `runAsNonRoot` 삭제 | ③ | — | `+[FAIL] 15.3 AK-psa` |
| `ak-psa-pod-seccomp` | server 파드 `seccompProfile` 삭제 | ③ | — | `+[FAIL] 15.3 AK-psa` |
| `ak-psa-ape` | worker 컨테이너 `allowPrivilegeEscalation: true` | ③ | — | `+[FAIL] 15.3 AK-psa` |
| `ak-psa-drop` | worker 컨테이너 `capabilities.drop` 삭제 | ③ | — | `+[FAIL] 15.3 AK-psa` |
| `ak-psa-c-nonroot` | server 컨테이너 `runAsNonRoot` 삭제 | ③ | — | `+[FAIL] 15.3 AK-psa` |
| `ak-psa-c-seccomp` | worker 컨테이너 `seccompProfile` 삭제 | ③ | — | `+[FAIL] 15.3 AK-psa` |
| `ak-psa-priv` | server 컨테이너 `privileged: true` | ③ | — | `+[FAIL] 15.3 AK-psa` |
| `ak-psa-capadd` | server 컨테이너 `capabilities.add: [NET_BIND_SERVICE]` | ③ | — | `+[FAIL] 15.3 AK-psa` |
| `ak-psa-hostnet` | (r2) server 파드 `hostNetwork: true`(차트 `server.hostNetwork`) | ③ | — | `+[FAIL] 15.3 AK-psa` … `hostNetwork` |
| `ak-psa-hostpid` | (r2) worker 파드 `hostPID: true`(kustomize 패치) | ③ | — | `+[FAIL] 15.3 AK-psa` … `hostPID` |
| `ak-psa-hostipc` | (r2) worker 파드 `hostIPC: true`(kustomize 패치) | ③ | — | `+[FAIL] 15.3 AK-psa` … `hostIPC` |
| `ak-psa-hostport` | (r2) server 컨테이너 포트 `http`에 `hostPort: 9000`(kustomize 패치) | ③ | — | `+[FAIL] 15.3 AK-psa` … `hostPort` |
| `ak-sidecar` | (r3) server 컨테이너 하나 더(이름 `side` · 같은 이미지 · env · `envFrom` · securityContext · `/etc/pg` 마운트 · `command: [sh, -c, sleep 3600]` — 차트 `server.extraContainers`) | ③ | — | `+[FAIL] 15.3 AK-psa` … 컨테이너 |
| `ak-init` | (r3) worker `initContainers` 하나(이름 `init` · 같은 이미지 · 주 컨테이너와 같은 env · `envFrom` · securityContext · `command: [sh, -c, true]` — 차트 `worker.initContainers`) | ③ | — | `+[FAIL] 15.3 AK-psa` … `initContainers` |
| `ak-probe-exec` | (확정) worker 주 컨테이너 `livenessProbe.exec.command` = [`sh`, `-c`, `true`](차트 `worker.livenessProbe` — 시간 값은 그대로) | ③ | — | (확정 — P-51) `+[FAIL] 15.3 AK-psa` … 프로브 · `-[PASS] 15 AK` |
| `ak-lifecycle` | (확정) worker 주 컨테이너 `lifecycle.postStart.exec.command` = [`sh`, `-c`, `true`](차트 `worker.lifecycle`) | ③ | — | (확정 — P-51) `+[FAIL] 15.3 AK-psa` … `lifecycle` · `-[PASS] 15 AK` |
| `ak-secret-chart` | 차트 Secret에 `AUTHENTIK_SECRET_KEY` 키(n4 · 값 = 표식) | ④① | — | `+[FAIL] 15.4 AK-secret` |
| `ak-secret-stringdata` | 차트 Secret에 `stringData`(비밀 아닌 키 하나) | ④① | — | `+[FAIL] 15.4 AK-secret` … `stringData` |
| `ak-chart-key-extra` | (r2) 차트 Secret에 키 `AUTHENTIK_LISTEN__TRUSTED_PROXY_CIDRS`(값 = 저엔트로피 표식 · 차트 `authentik.listen.trusted_proxy_cidrs`) | ④① | — | `+[FAIL] 15.4 AK-secret` … 차트 Secret 키 집합 |
| `ak-chart-keys-nover` | (r3) 없음 | ④① | `AK_CHART_SECRET_KEYS` = 렌더 판(2026.8.7) 행 없음(다른 판 행 하나 — 키 목록은 같다) | (r3 — P-41) `+[FAIL] 15.4 AK-secret` … 판 · `-[PASS] 15 AK` |
| `ak-secret-literal` | env `AUTHENTIK_SECRET_KEY` = 리터럴 `value`(저엔트로피 표식) | ④② | — | `+[FAIL] 15.4 AK-secret` … 리터럴 |
| `ak-secret-optional` | worker `AUTHENTIK_BOOTSTRAP_PASSWORD` `optional: true`(ve) | ④② | — | `+[FAIL] 15.4 AK-secret` … `optional` |
| `ak-secret-ref-chart` | `AUTHENTIK_POSTGRESQL__PASSWORD` secretKeyRef 이름 `authentik` | ④③ | — | `+[FAIL] 15.4 AK-secret` |
| `ak-secret-ref-missing` | secretKeyRef 이름이 렌더의 ES target에 없음 | ④③ | — | `+[FAIL] 15.4 AK-secret` |
| `ak-env-ref-swap` | (r2) worker `AUTHENTIK_BOOTSTRAP_PASSWORD` secretKeyRef → `authentik-secret-key`/`secret_key`(둘 다 렌더에 있는 ES target) | ④③ | — | `+[FAIL] 15.4 AK-secret` … 짝 |
| `ak-secret-dup` | server env `AUTHENTIK_SECRET_KEY` 둘째 항목(secretKeyRef) | ④④ | — | `+[FAIL] 15.4 AK-secret` … 정확히 한 번 |
| `ak-secret-absent` | worker env `AUTHENTIK_POSTGRESQL__PASSWORD` 삭제 | ④④ | — | `+[FAIL] 15.4 AK-secret` … 없음 |
| `ak-envfrom-bootstrap-server` | server `envFrom` + secretRef `authentik-bootstrap`(vb) | ④⑤⑦ | — | `+[FAIL] 15.4 AK-secret` … `envFrom` |
| `ak-envfrom-cm` | 두 컨테이너 `envFrom` + configMapRef `ak-bp-core`(vc) | ④⑤ | — | `+[FAIL] 15.4 AK-secret` … `envFrom` |
| `ak-cm-denykey` | CM `ak-bp-core` `data` 키 `AUTHENTIK_SECRET_KEY`(값 = 표식) | ④⑥ | — | `+[FAIL] 15.4 AK-secret` … ConfigMap |
| `ak-bootstrap-server` | server 컨테이너에 `AUTHENTIK_BOOTSTRAP_TOKEN`(secretKeyRef) | ④⑦ | — | `+[FAIL] 15.4 AK-secret` … worker |
| `ak-bootstrap-missing` | worker `AUTHENTIK_BOOTSTRAP_TOKEN` 삭제 | ④⑦ | — | `+[FAIL] 15.4 AK-secret` … 정확히 |
| `ak-bootstrap-pwhash` | worker + `AUTHENTIK_BOOTSTRAP_PASSWORD_HASH` 리터럴(vg · 값 = 표식) | ④②⑦ | — | `+[FAIL] 15.4 AK-secret` |
| `ak-bootstrap-vol` | server 볼륨 secret `authentik-bootstrap` + 마운트 | ④⑦ ⑬ | — | `+[FAIL] 15.4 AK-secret` · `+[FAIL] 15.13 AK-vol` |
| `ak-addl-deploy` | (r2) + Deployment `ak-extra`(`envFrom` secretRef `authentik-bootstrap` · 차트 `additionalObjects`) | ④⑦⑩ | — | `+[FAIL] 15.10 AK-objects` · `+[FAIL] 15.4 AK-secret` … worker |
| `ak-es-extra` | (r2) + ES `ak-bs-mirror`(`vault-platform` · `platform/authentik` `bootstrap_token` — 같은 디렉터리) | ④⑧⑩ | — | `+[FAIL] 15.10 AK-objects` · `+[FAIL] 15.4 AK-secret` … ES data(r3 — P-45: r2의 「… property」를 ⑧ 표가 대신한다) |
| `ak-bootstrap-none-env` | 없음(bootstrap env 그대로) | ④⑦ | `none` | `+[FAIL] 15.4 AK-secret` … `none` |
| `ak-bootstrap-none-es` | worker bootstrap env 셋 삭제 · ES `authentik-bootstrap` 그대로 | ④⑧⑩ | `none` | `+[FAIL] 15.4 AK-secret` … ES data(r3 — P-45: `none` 표에 그 행이 없다) · `+[FAIL] 15.10 AK-objects` |
| `ak-es-noprop` | (r3) ES `authentik-secret-key`의 `data[0].remoteRef.property` 삭제 | ④⑧ | — | (r3 — P-45) `+[FAIL] 15.4 AK-secret` … ES data · `-[PASS] 15 AK` |
| `ak-es-gjson` | (r3) ES `authentik-secret-key`의 `data[0].remoteRef.property` = `@this`(gjson 식) | ④⑧ | — | (r3 — P-45) `+[FAIL] 15.4 AK-secret` … ES data · `-[PASS] 15 AK` |
| `ak-es-noprop-none` | (r3) `ak-ok-none` + ES `authentik-secret-key`의 `property` 삭제 | ④⑧ | `none` | (r3 — P-45) `+[FAIL] 15.4 AK-secret` … ES data · `-[PASS] 15 AK` |
| `ak-es-target-manifest` | (확정) ES `authentik-bootstrap`에 `spec.target.manifest: {apiVersion: v1, kind: ConfigMap}` | ④⑧ | — | (확정 — P-50) `+[FAIL] 15.4 AK-secret` … ES data · `-[PASS] 15 AK` |
| `ak-es-orphan` | (확정) ES `authentik-bootstrap`의 `spec.target.creationPolicy` = `Orphan` | ④⑧ | — | (확정 — P-50) `+[FAIL] 15.4 AK-secret` … ES data · `-[PASS] 15 AK` |
| `ak-image-drift` | 두 image 태그 `2026.8.6`(라벨은 8.7) | ⑤ | — | `+[FAIL] 15.5 AK-image` |
| `ak-image-nodigest` | worker image에서 `@sha256:…` 삭제 | ⑤ | — | `+[FAIL] 15.5 AK-image` |
| `ak-image-repo` | server image 저장소 `docker.io/goauthentik/server` | ⑤ | — | `+[FAIL] 15.5 AK-image` |
| `ak-image-digest-drift` | (r2) 두 image digest = 다른 64 hex(`0` 64개 — 꼴은 맞다) | ⑤ | — | `+[FAIL] 15.5 AK-image` … 기록값 |
| `ak-ssl-verifyca` | `SSLMODE` = `verify-ca` | ⑥ | — | `+[FAIL] 15.6 AK-env` |
| `ak-ssl-dup` | server env에 `SSLMODE` 둘째 항목(`disable`) | ⑥ | — | `+[FAIL] 15.6 AK-env` … 중복 |
| `ak-ca-mount` | server `/etc/pg` 마운트 삭제 | ⑥ | — | `+[FAIL] 15.6 AK-env` |
| `ak-ca-mount-rw` | worker `/etc/pg` `readOnly: false` | ⑥ | — | `+[FAIL] 15.6 AK-env` |
| `ak-discover` | `OUTPOSTS__DISCOVER` 삭제 | ⑥ | — | `+[FAIL] 15.6 AK-env` |
| `ak-connopts-env` | server env `AUTHENTIK_POSTGRESQL__CONN_OPTIONS` | ⑥ | — | `+[FAIL] 15.6 AK-env` … `CONN_OPTIONS` |
| `ak-connopts-chart` | 차트 Secret 키 `AUTHENTIK_POSTGRESQL__CONN_OPTIONS` | ⑥ | — | `+[FAIL] 15.6 AK-env` … `CONN_OPTIONS` |
| `ak-env-extra` | (r2) 두 컨테이너 env + `AUTHENTIK_LISTEN__TRUSTED_PROXY_CIDRS` 리터럴 `0.0.0.0/0`(차트 `global.env`) | ⑥ | — | `+[FAIL] 15.6 AK-env` … env 이름 |
| `ak-nodesel` | worker nodeSelector 삭제 | ⑦ | — | `+[FAIL] 15.7 AK-node` |
| `ak-nodesel-extra` | server nodeSelector에 키 하나 더 | ⑦ | — | `+[FAIL] 15.7 AK-node` |
| `ak-reload` | server 어노테이션 reloader 삭제 | ⑧ | — | `+[FAIL] 15.8 AK-reload` |
| `ak-wave` | worker 어노테이션 sync-wave `"2"` | ⑧ | — | `+[FAIL] 15.8 AK-reload` |
| `ak-bp-missing` | CM `ak-bp-events` 삭제 | ⑨ | — | `+[FAIL] 15.9 AK-bp` |
| `ak-extra-kind` | HorizontalPodAutoscaler 1 추가 | ⑩ | — | `+[FAIL] 15.10 AK-objects` |
| `ak-extra-secret` | Secret `authentik-extra` 추가 | ⑩ | — | `+[FAIL] 15.10 AK-objects` |
| `ak-ns-es` | (r3) ES `authentik-bootstrap`의 `metadata.namespace` = `monitoring`((kind, 이름)은 그대로) | ⑩ | — | (r3 — P-44) `+[FAIL] 15.10 AK-objects` … `monitoring` · `-[PASS] 15 AK` |
| `ak-ing-g1-present` | + Ingress(D4-4) | ⑩ | — | `+[FAIL] 15.10 AK-objects` … `g1` |
| `ak-ing-g2-absent` | 없음 | ⑩ | `g2` | `+[FAIL] 15.10 AK-objects` … `g2` |
| `ak-ing-entry` | + Ingress · `router.entrypoints` 삭제 | ⑩ | `g2` | `+[FAIL] 15.10 AK-objects` … websecure |
| `ak-ing-backend` | + Ingress · 백엔드 포트 번호 80 | ⑩ | `g2` | `+[FAIL] 15.10 AK-objects` … `http` |
| `ak-ing-tls` | + Ingress · `spec.tls` 추가 | ⑩ | `g2` | `+[FAIL] 15.10 AK-objects` |
| `ak-ing-host` | + Ingress · host `login.joshuatech.dev` | ⑩ | `g2` | `+[FAIL] 15.10 AK-objects` |
| `ak-ing-paths` | + Ingress · 경로 `/api` 하나 더 | ⑩ | `g2` | `+[FAIL] 15.10 AK-objects` |
| `ak-ing-class` | + Ingress · `ingressClassName: nginx` | ⑩ | `g2` | `+[FAIL] 15.10 AK-objects` |
| `ak-ing-annot` | + Ingress · `router.middlewares` 어노테이션 추가 | ⑩ | `g2` | `+[FAIL] 15.10 AK-objects` … 어노테이션 |
| `ak-ing-tlsopt` | + Ingress · `router.tls.options` 어노테이션 추가 | ⑩ | `g2` | `+[FAIL] 15.10 AK-objects` … 어노테이션 |
| `ak-ing-default` | (r2) + Ingress · `spec.defaultBackend`(`authentik-server` `http`) | ⑩ | `g2` | `+[FAIL] 15.10 AK-objects` … spec 키 |
| `ak-consumer-other-dir` | + `platform/monitoring/` ES(`vault-platform`) — `platform/authentik` `bootstrap_token` | ⑪ | — | `+[FAIL] 15.11 AK-consumer` … `platform/monitoring` |
| `ak-consumer-child` | + `platform/monitoring/` ES — `platform/authentik/e2e` `password` | ⑪ | — | `+[FAIL] 15.11 AK-consumer` |
| `ak-consumer-owner` | + `platform/kafka-topics/` ES — `platform/db/authentik/owner` `password` | ⑪ | — | `+[FAIL] 15.11 AK-consumer` |
| `ak-consumer-extract` | + `platform/monitoring/` ES `dataFrom: [{extract: {key: platform/authentik}}]` | ⑪ | — | `+[FAIL] 15.11 AK-consumer` … `dataFrom` |
| `ak-consumer-find` | + `platform/monitoring/` ES `dataFrom: [{find: {path: platform}}]` | ⑪ | — | `+[FAIL] 15.11 AK-consumer` … `dataFrom` |
| `ak-consumer-dotdot` | (r2) + `platform/monitoring/` ES — 키 `platform/monitoring/../authentik` `bootstrap_token`(3.1 키 꼴은 지난다 · Vault 요청은 `platform/authentik`) | ⑪ | — | `+[FAIL] 15.11 AK-consumer` … 마디 |
| `ak-consumer-doubleslash` | (r2) + `platform/monitoring/` ES — 키 `platform//authentik` | ⑪ | — | `+[FAIL] 15.11 AK-consumer` … 마디 |
| `ak-consumer-extract-child` | (r2) + `platform/monitoring/` ES `dataFrom: [{extract: {key: platform/authentik/e2e}}]` | ⑪ | — | `+[FAIL] 15.11 AK-consumer` … `dataFrom` |
| `ak-consumer-ok` | + `platform/cnpg-databases/` ES — `platform/db/authentik/owner`(라이브와 같은 꼴) | ⑪ | — | `+[PASS] 15 AK` · `-[FAIL] 15.11` |
| `ak-replicas` | server `replicas: 2`(vd) | ⑫ | — | `+[FAIL] 15.12 AK-res` |
| `ak-res-req` | worker requests memory `256Mi` | ⑫ | — | `+[FAIL] 15.12 AK-res` |
| `ak-res-cpulimit` | server limits cpu `500m`(vi) | ⑫ | — | `+[FAIL] 15.12 AK-res` … CPU limit |
| `ak-res-limit` | worker limits memory `2Gi` | ⑫ | — | `+[FAIL] 15.12 AK-res` |
| `ak-vol-projected` | server projected `serviceAccountToken` 볼륨 + 마운트(vf) | ⑬ | — | `+[FAIL] 15.13 AK-vol` |
| `ak-vol-other` | worker emptyDir 볼륨 + 마운트 `/tmp` | ⑬ | — | `+[FAIL] 15.13 AK-vol` |
| `ak-mount-extra` | (r3) worker 주 컨테이너 마운트 하나 더 — 볼륨 `blueprints-cm-ak-bp-core` → `/etc/pg/ca.crt`(`subPath: ca.crt` · readOnly — 볼륨 목록은 그대로) | ⑬ | — | (r3 — P-48) `+[FAIL] 15.13 AK-vol` … 마운트 · `-[PASS] 15 AK` |
| `helm-src/authentik-allow`(helm · 네트워크) | D4-1 · D4-2 · D4-3 디렉터리 그대로 | (12.1 · ⓪) | — | `+[PASS] 12.1 HELM-repo`(사용 목록에 `authentik`) · `-[FAIL] 12.1` · `+[PASS] 15 AK`(15.0 tgz 기록값 포함) |
| `pol-port-authentik`(helm · 네트워크) | D4-1에서 `server.containerPorts.http: 8000` | (5.4b) | — | `+[FAIL] 5.4 POL-port-values — platform/authentik/kustomization.yaml helm values .server.containerPorts.http=8000` |

- 값 규율: 픽스처 · 기대 문자열에 실제 자격 0. 픽스처의 `checksum/secret` 값 두 곳과 리터럴 사례(`ak-secret-literal` · `ak-secret-chart` · `ak-cm-denykey` · `ak-bootstrap-pwhash` · (r2) `ak-chart-key-extra` · `ak-image-digest-drift`)의 값은 **저엔트로피 표식**(같은 글자 반복 — 예: `0` 64개)이다(`ak-env-extra`의 `0.0.0.0/0`은 비밀이 아닌 계약 밖 값이다). 실측: gitleaks 8.30.1 — 렌더 그대로의 사본은 `generic-api-key` 2건(`checksum/secret` :118 · :268) · `0` 64개로 바꾼 사본은 0건(증거 r1 `gitleaks/` · 〔A-7〕). `# gitleaks:allow`를 늘리지 않는다(T075 함정 — gr:184). 조각 ①에서 픽스처 gitleaks를 사례 실행보다 먼저 돈다.
- 수(r2 — P-15 · r3 · 확정 — P-50 · P-51): 새 사례 **113**(helm · 네트워크 4 — `ak-helm-guard` · `ak-chart-pin` · `helm-src/authentik-allow` · `pol-port-authentik` / 순수 매니페스트 109). **모두 vsh 사본으로 돈다** — 사본 표식 기본(`g1 · worker-only`) 95 · `g2` 11 · `none` 4 · 기록값 변이 2(`AK_CHART_PINS` · `AK_CHART_SECRET_KEYS`) · 원본 값 1(사본 파일은 조합마다 하나 — 여섯). (확정) r3의 109에서 4 늘었다 — 〔VA3-1〕 · 〔VB3-2〕 둘 `ak-es-target-manifest` · `ak-es-orphan`(④⑧) · 〔VB3-1〕 둘 `ak-probe-exec` · `ak-lifecycle`(③) · 모두 순수 매니페스트 · 기본 사본(사본 파일 수 그대로). (r3) r2의 100에서 9 늘었다(〔VB2-1〕 하나 `ak-ns-es` · 〔VB2-2〕 셋 `ak-es-noprop` · `ak-es-gjson` · `ak-es-noprop-none` · 〔VB2-5〕 셋 `ak-sidecar` · `ak-init` · `ak-mount-extra` · 〔VA2-4〕 하나 `ak-chart-keys-nover` · 〔VA2-5〕 하나 `ak-copy-same`). 조항 ⓪–⑬마다 음성 사례 하나 이상은 그대로 · r1의 83에서는 30 · r0의 29에서는 84 늘었다.
- 시간(확정 — 다시 셈): 자기검사 +약 6분 51초(추론 — 순수 매니페스트 사례 109 × 약 3.4 s(T075 사례당) ≈ 6분 11초 + helm 사례 4 × 약 10 s ≈ 40초 · 사본 여섯 만들기 ≈ 0 · r3보다 +약 14 s). 지금 validate job = 18분 3초(자기검사 16분 51초 — bn:5285 · PR #62) → ≈ 24분 54초(30분 한도 안 · 여유 ≈ 5분 6초). 26분을 넘으면 같은 PR에서 한도 재계산(R-14).

#### D5-5 빌드 조각(infra-builder opus · worktree `gitops-a` · 커밋 0)

| 조각 | 내용 | 끝 조건 |
|---|---|---|
| ⓪ | worktree에 D4-1–D4-3 + README를 넣고 **지금 검사**로 한 번 — 기대 빨강 = 12.1 · 1 KUST · 13.0 RBAC-render(§1-2). 그 밖의 렌더 완전성 FAIL은 실측으로 확정하고, 목록 밖이면 멈춘다(잘못된 이유의 빨강 — 〔B-14〕) | 끝 줄 · 종료 코드 · FAIL 줄 목록 기록 |
| ① | 픽스처 · vts 사례(D5-4) 먼저 → 픽스처 gitleaks `no leaks` 먼저 → (r2 — P-15) 표식을 명시한 vsh 사본 장치(C-9 — `$TMP` 바로 아래 사본)를 첫 사례로 확인(exit 2 「검사 대상은 저장소 안이어야 한다」가 나오면 자리가 틀렸다 · (r3 — P-42) 준비 판정 = 원본 표식 · 기록값 줄 grep 수 1 + 사본 줄 = 의도한 값 — `ak-copy-same`(같은 값)이 준비를 지나는지 먼저 본다) → (r2 — P-18) 기존 실물 · 픽스처의 `vault-platform` ES 키에 빈 마디 · `.` · `..`가 0인지 grep으로 확인(r2 실측 — gitops `origin/main` `cb3ba13`의 `key:` 87곳에서 0) → `VALIDATE_TESTS_ONLY`로 빨강 확인(검사 부재) | 사례마다 빨강 이유 · 조항 기록 · grep 수 |
| ② | `HELM_CHART_TABLE` · `HELM_PORT_KEYS` 행 → 12.1 · 5.4b 사례 초록 | 해당 사례 초록 |
| ③ | `check_15_authentik`(15.0–15.13) + `AK_*` 상수 + 머리 표 · `tests/README.md` 검사 표 → (r2 — P-26 · r3 — P-49) 15.0의 tgz 받기(index.yaml `urls` → URL 꼴 판정(`https://`만 · 상대 URL은 repo URL 기준) → 고정 인자 curl · 임시 디렉터리 · helm 캐시 쓰기 0)를 로컬에서 1회 실측 → AK 사례 초록 · 변이 재확인(아래) | 113사례 초록 · 15.0 받기 실측 기록 |
| ④ | vyml render-diff 한도 · 주석 · `tests/README.md` 한도 문장 · Application 머리 주석 · `platform/README.md` → 전체 `validate.sh --root <worktree>` 1회 · gitleaks | 합격선 2 · 3 |
| ⑤(PR-B · 빌더 B4 · worktree `gitops-b`) | 커밋 ②′ push 뒤: `AK_INGRESS_PHASE='g2'` · 머리 표 한 줄 · `ingress.yaml` · kustomization 한 줄 · README §4 · §5 · traefik README → 전체 `validate.sh --root <worktree>` 1회(15.10 Ingress 1) · 자기검사 1회(모든 사례가 표식을 명시한 사본으로 돌아 기대 불변 — C-9 · P-15) · gitleaks | PR-B 합격선 11 |

- 변이 검사(조각 ③ 끝 — 사본에서만): 15.0–15.13의 판정 한 줄씩을 지우거나 비교 연산을 뒤집은 사본으로 해당 음성 사례가 빨강이 되는지 본다(T075 · T092 선례 — 살아남은 변이 0이 목표 · 남으면 사례를 더한다).
- 기존 사례의 기대: 새 검사는 모든 트리에 `15 AK` 줄을 하나 더 낸다(대상 없음 PASS 포함 · 15.11은 부분 트리에서도 돈다). 기존 사례가 줄 수 · 요약 줄을 고정해 두었으면 그 기대를 같은 조각에서 고치고 build-notes에 사례 id를 적는다(기존 `+` 줄은 그대로여야 한다 — 바뀌면 멈춤). 기존 픽스처의 ES는 15.11에 걸리지 않는다(실측 — `positive`의 `platform/authentik` ES 둘은 허용 자리 · `es-0-conventions`의 `dataFrom.find`는 store `vault-dev` · path `dev/db/` · `es-4-ca-mirror`는 store `k8s-data-ca` · (r2) 키 마디 규칙(15.11 ⓐ)에도 0 — grep). 기존 사례는 실제 vsh로 돈다 — `platform/authentik` Deployment가 없는 트리라 15 AK는 「대상 없음」이고 15.11만 돌아 단계 표식에 닿지 않는다.

### D6 Secret 흐름

| Vault(kv v2) | 키 | ES(ns identity · store `vault-platform`) | K8s Secret/키 | env | 컨테이너 |
|---|---|---|---|---|---|
| `kv/platform/db/authentik/owner` | `password` | `authentik-db-owner` | `authentik-db-owner`/`password` | `AUTHENTIK_POSTGRESQL__PASSWORD` | server · worker |
| `kv/platform/authentik` | `secret_key` | `authentik-secret-key` | `authentik-secret-key`/`secret_key` | `AUTHENTIK_SECRET_KEY` | server · worker |
| `kv/platform/authentik` | `bootstrap_password` | `authentik-bootstrap` | `authentik-bootstrap`/`bootstrap_password` | `AUTHENTIK_BOOTSTRAP_PASSWORD` | worker |
| `kv/platform/authentik` | `bootstrap_token` | `authentik-bootstrap` | `authentik-bootstrap`/`bootstrap_token` | `AUTHENTIK_BOOTSTRAP_TOKEN` | worker |
| (k8s-data-ca — kv 아님) | `ca.crt` | `pg-main-ca`(T056 · `platform/kafka-topics`) | `pg-main-ca`/`ca.crt` | (마운트 `/etc/pg/ca.crt`) | server · worker |

- 비밀 아닌 설정: 차트 Secret `authentik`(envFrom — 키 17 · D4-6) + `global.env` 리터럴 다섯 + worker 리터럴 하나(`AUTHENTIK_BOOTSTRAP_EMAIL`).
- 읽기 범위: agent-view는 Secret get · list가 없다(hna:52 · bn:6117 Forbidden 실측). 블록 V는 Secret을 열지 않는다(이름 · ES 상태만). (r1 — P-5 · r2 — P-19) 이 Secret들을 읽을 수 있는 주체는 클러스터 전 Secret 권한 컨트롤러 — ESO(쓰는 쪽 · gitops `platform/external-secrets/README.md`:260) · cert-manager(`platform/cert-manager/README.md`:251–253) · CNPG operator(전 ns Secret CRUD + 전 ns `pods/exec` — worker 파드에 exec하면 env도 읽는다 · `platform/cnpg/README.md`:286–287) · barman-cloud 플러그인(전 ns Secret 읽기 · 같은 README :296) — 과 (r3 — P-47) **인터넷에 닿는 둘** — argocd-server(gitops `bootstrap/argocd/kustomization.yaml`:56이 핀한 상류 `install.yaml`의 ClusterRole `argocd-server` = 전 ns 전 리소스 get · delete · patch — 공개 호스트 `argo.`(`bootstrap/argocd/ingress.yaml`:36) 뒤 · gitops 패치는 이 ClusterRole을 덮지 않는다 · 원문)와 Traefik(K3s 묶음 차트 — 상류 traefik-helm-chart `templates/rbac/clusterrole.yaml`은 `rbac.enabled && !rbac.namespaced`면 core `secrets` get · list · watch · 모노레포 `infra/bootstrap/traefik-config.yaml`에 rbac 덮어쓰기 0 · 라이브 ClusterRole은 agent-view 권한 밖 → 추론 · VD-T080-rbac) — 과 Reloader SA(감시 ns identity의 Secret 전부 get/list/watch — gitops `platform/reloader/kustomization.yaml`:29–31) · Argo 애플리케이션 컨트롤러(같은 `install.yaml`의 ClusterRole `argocd-application-controller` = apiGroups · resources · verbs 모두 `*` + nonResourceURLs `*` — 원문 · r2의 「추론」을 닫는다) · 관리자 kubeconfig다. kv 쪽 소비자 자리는 15.11이 막는다.
- (r1 — P-5) Vault · K8s 밖의 사본: bootstrap 토큰은 Authentik이 DB `authentik`에 **평문**으로 둔다(ak `core/models.py`:1179 — `key` TextField · 토큰 인증은 키 문자열로 그대로 조회 — `api/authentication.py`:118–123). akadmin 비밀번호는 DB에 해시로 있다. DB는 CNPG barman이 매일 베이스 백업 · WAL 아카이브로 버킷에 남긴다(보존 30일 — gitops `platform/cnpg-cluster/objectstore-oci-backups.yaml`:70 · 버킷 versioning 이전 판 60일 — `platform/cnpg-cluster/README.md`:266 → 최대 ≈ 90일 · 버킷을 읽을 수 있는 자격 = Secret `oci-s3-backup` · 운영자 OCI). (r2 — P-19) 플랫폼 백업 버킷: 노드 A `platform-backup.sh`(매일 02:30 KST · L5 `--pre-upgrade`)가 K3s 번들(`server/db/state.db` + 복호 키 `server/cred/` — K3s는 Secret을 secretbox로 암호화해 두지만 키가 같은 번들에 있어 번들 하나로 Secret을 복호할 수 있다 · `k3s/` 7일 + 이전 판 60일 ≈ 67일)과 Vault Raft 스냅샷(`vault/` 30일 + 이전 판 60일 ≈ 90일)을 age로 암호화해 올린다(모노레포 `infra/bootstrap/platform-backup.sh`:2 · :12–14 · :23 · `infra/oci/storage.tf`:79–129 · `infra/bootstrap/k3s-server.sh`:284–285). L5 스냅샷은 블록 W 뒤라 Vault 스냅샷에 bootstrap 둘이 들어가고(C-12), G1 뒤 매일 번들에는 Secret `authentik-bootstrap`이 들어간다. 정리 이전 시점의 DB · Vault · K3s 번들을 복원하면 되살아난다(§5-2 6) — 조건부 기한은 가장 긴 것(≈ 90일)이다.
- 회전 · 정리: `secret_key` = 회전하지 않는다(세션 전부 무효 — T084 매트릭스에 「회전 금지 · 사고 때 절차」로). (r1 — P-14) `secret_key`는 세션 서명 키이면서 **embedded outpost의 API 자격**이다 — Bearer 값이 `SECRET_KEY`와 같으면 관리형 outpost의 서비스 계정으로 인증된다(ak `api/authentication.py`:155–166 · R-24). DB 비밀번호 = T084(ES 둘 경합 — 위험 R-9) · bootstrap 둘 = T116 정리(§5-2).

### D7 블록(`specs/003-platform-foundation/design/t080-blocks/` — 커밋 ②)(r1 — P-3 · P-8 · P-9 · P-10 · r2 — P-16 · P-20 · P-24 · P-27 · P-32–P-35 · r3 — P-39 · P-43 · P-46 · P-49)

#### D7-1 공통 규약(t075 D10 · t075-blocks README §1 그대로)

- 최상위 `& { }` 한 문 · 빈 줄 0 · BOM · CR · TAB 0 · 끝 `}` + LF 1 · 첫 문장 `Set-PSDebug -Off` · 세션 고정 문장 · `try`/`finally` 하나 · 출력은 `Write-Host`/`Write-Warning`뿐 · 응답에서 온 문자열은 제어 문자를 `?`로 바꾼 뒤 낸다.
- 첫 단계 = 모듈 로깅 4키 가드 + 실효 상태 확인(t075 KB-2 — Core 스냅인 · 모듈 넷 · `powershell.config.json` 두 곳). 그 뒤에만 `ConvertFrom-Json`을 쓴다.
- 정지점 = 입력 버퍼를 비운 직후의 `Read-Host` 타자 단어(대소문자 구분 · `-MaskInput`). 비밀 입력은 `-AsSecureString` · 붙인 직후 클립보드를 비운다.
- (r3 — P-46) **클립보드 점검 함수**(공통 — 토큰을 붙여 넣는 블록 R · W · RV · S0 · S1 · P `judge`가 모두 root 토큰 정지점 **앞**에서 부른다 · P `probe` · V는 토큰을 받지 않아 부르지 않는다): 클립보드 기록 · 기기 간 동기화 각각을 정책 값 → 사용자 값 순서로 읽는다
  - 정책 값(`HKLM\Software\Policies\Microsoft\Windows\System`의 `AllowClipboardHistory` · `AllowCrossDeviceClipboard` — Policy CSP Experience · Privacy 원문)이 있으면 정책이 이긴다: 0 = 꺼짐 확정(사용자 값을 보지 않는다) · 1 = 허용(사용자 값으로 간다)
  - 사용자 값 1 = 켜짐 → `STOP clipboard-<history|sync>-on`(값 0 · 「설정 → 시스템 → 클립보드에서 끄고 다시 돌린다」 안내) · 0 = 꺼짐 · 값 없음 = 기본(꺼짐 — `INFO clipboard-<history|sync>=default-off`)
  - 레지스트리 읽기 예외(권한 · 형식 · 키는 있는데 DWORD가 아님) → `STOP clipboard-unreadable`(fail-closed)
  - 사용자 값의 자리: 기록 = `HKCU\Software\Microsoft\Clipboard`의 `EnableClipboardHistory`(검증 B가 이 워크스테이션에서 읽은 자리) · 기기 간 동기화 사용자 값 이름은 문서가 없어 빌더가 운영자 PC의 Windows 판으로 실측한다(추론 표기 — 못 찾으면 그 갈래는 「값 없음」이 아니라 기록하고 사람 쪽 창 D 체크리스트에 맡긴다)
  - 반응은 모든 블록에서 STOP이다(쓰기 · Vault 호출 0 — fail-closed). 이 워크스테이션 실측은 기록 0 · 동기화 사용자 값 없음 · 정책 값 없음이라 실제 멈춤은 0이다(검증 B r2 — 값 이름 · DWORD만 읽음)
- 값(비밀) · 해시는 화면 · argv · 파일 · 클립보드 · 전사에 0이다. 예외는 하나 — (r2 — P-20) 블록 RV만 `bootstrap_password`를 클립보드에 정해진 시간 동안 올린다(D7-3a · §0-5 #4 명시 확인). 되읽기는 SHA-256 Ordinal 비교 · fail-closed. 출력은 PASS일 때 비밀 아닌 값만, FAIL은 키 이름 + 분류만.
- **판정 블록과 쓰기 블록을 나눈다**(이어받은 원칙 — t075 O-6 pre · post와 W-6 · `design/t075-blocks/README.md`:10 · :30): 판정 = R · S0 · P `judge` · V `g1` · `g2` · `ip`(쓰기 0), 쓰기 · 측정 = W · S1 · P `probe` · V `ip-probe`(r2 — P-24: 공개 호스트 표식 GET 1회 = 4xx를 일으키는 측정), 꺼내기 = RV(r2 — P-20: 판정 · 쓰기 블록과 따로 부른다 · Vault 읽기와 클립보드뿐). 판정 블록 · 모드는 쓰기 코드 경로에 닿지 않는다 — 하네스 shim이 `vault kv put` · HTTP PATCH · POST · 표식 GET · 클립보드 쓰기를 보면 FAIL(〔A-19〕 · 〔B-8〕 · 표식 GET은 P `probe` · V `ip-probe`에만 · 클립보드 쓰기는 RV에만).
- **판정 셋**(P-9): `WAIT` = 과도 상태(Argo operation Running · Deployment Available=False · port-forward 「pod is not running」 · health 503 · Setup 캐시 · 이벤트 지연 0건 · 429 · Traefik 롤아웃 중) — 쓰기 0 · 정해진 간격 뒤 다시 돈다(블록 안에서는 최대 1회 · 그 뒤는 사람이 다시 돌린다) / `FAIL` = 확정 실패(값이 계약과 다름 · 거부 · 52x) — 멈추고 보고 / `STOP` = 사람 판단(보안 사건 후보 · 모호 · 다음 단계 금지 — 토큰 미인식 · OOBE 선점 · 엣지 챌린지 `cf-mitigated` · 표식 섞임).
- 실행 꼴 = `$env:<이름>='<값>'; pwsh -NoProfile -File <블록 절대 경로>` — env로 넘기는 것은 비밀 아닌 인자뿐(`JT_AK_PF_PORT` · `JT_S0_PHASE` · (r3 — P-39) `JT_S0_UI_LOGGED_IN` · `JT_P1_MODE` · `JT_P1_SINCE` · `JT_V1_MODE` · `JT_V1_MARKER`). 비밀은 정지점에서만 받는다.
- 창(런북 bootstrap.md §3 T080 — 커밋 ②): **창 C** = 관리자 kubeconfig port-forward(Vault `18200:8200` · Authentik `--address 127.0.0.1 <port>:9000`) · **창 D** = 블록 실행(`VAULT_*` 없음 — `VAULT_ADDR=http://127.0.0.1:18200`만 허용 · `~/.vault-token` 없음 · 모듈 로깅 정책 0 · 클립보드 기록 0 · 전사 0 — t075 창 D 체크리스트).
- curl을 쓰는 블록(S0 · S1 · P · V): 실행 파일 = `curl.exe` 첫 해석(Application) · 첫 인자 `-q` · `--max-time 20` · 자격 헤더는 `-H @-`(stdin) · env 가드(이름 끝 `_PROXY` · `SSLKEYLOGFILE` · `CURL_CA_BUNDLE` · `SSL_CERT_FILE` · `SSL_CERT_DIR` — 있으면 이름만 내고 멈춤 · identity.tests.ps1:33–36과 같은 이름) · 본문은 임시 파일 → 판정 키만 읽음 → `finally` 삭제 · 공개 호스트 응답은 `cf-mitigated` 헤더와 429를 판정 셋으로 먼저 가른다 · (r2 — P-35) 자격 헤더(`Authorization`)는 `http://127.0.0.1:<port>` 요청에만 싣는다 — 공개 URL(`https://auth.…`) 요청과 같은 호출에 오면 하네스 shim이 FAIL(토큰이 엣지를 지나지 않게).
- 에이전트는 Vault에 로그인하지 않는다(infra.md:39–40) — R · W · RV · S0 · S1 · P는 운영자만 돌린다. V만 에이전트(agent-view)가 돌린다.

#### D7-2 블록 R `r1-kv-judge.ps1`(운영자 · 창 D · 쓰기 0)

- 입력: root 토큰(SecureString) 하나 — (r3 — P-46) 그 정지점 앞에 클립보드 점검(D7-1 공통 · STOP이면 root 토큰을 묻지 않는다 · `r1=STOP clipboard-…`).
- 판정
  1. `vault kv metadata get -format=json kv/platform/authentik` — 없음 = `absent` / 있음 = `current_version` · 그 판의 `deletion_time` · `destroyed`
  2. 현재 판이 살아 있으면 `vault kv get -format=json kv/platform/authentik` → **키 이름만** 남기고 값은 바로 버린다(해시도 내지 않는다). 키 셋 = {`bootstrap_password`, `bootstrap_token`, `secret_key`}면 `present` · 다르면 `STOP present-unexpected`
  3. 현재 판이 지워졌거나 파기됐으면 `STOP dead(version=n)` — `-cas=0`으로 쓸 수 없다(KV v2: metadata가 있으면 「없는 키」가 아니다 — 사람 판정)
  4. `vault kv list -format=json kv/platform/authentik/` → 자식 이름만(정보 — `sources/` · `e2e`. LIST는 READ와 다르다 — 〔R3v R3〕)
  5. `kv/platform/db/authentik/owner` → 키 셋 = {`password`, `url`, `username`} · 판(정보). 다르면 `STOP owner-keys`
- 끝 줄: `r1=absent` | `r1=present(keys=bootstrap_password,bootstrap_token,secret_key, version=<n>)` | `r1=STOP <분류>`
- 다음: `absent` → 블록 W / `present` → W 없이 L5 / `STOP` → 멈추고 사람 판정(덮어쓰지 않는다)

#### D7-3 블록 W `w1-kv-seed.ps1`(운영자 · 창 D)(r1 — P-3 · r3 — P-46)

- 정지점(입력 순서): ① root 토큰(SecureString) ② `seed`(쓰기 확인 — 쓸 것이 없으면 나오지 않는다). 비밀번호 입력 정지점은 없다(블록이 만든다). (r3 — P-46) ① 앞에 클립보드 점검(D7-1 공통 · STOP이면 root 토큰을 묻지 않는다 · `w1=STOP clipboard-…`).
- 판정 단계(정지점 ② 앞 — R과 같은 규칙): `absent`가 아니면 쓰기 0으로 끝(`w1=SKIP present` 또는 `w1=STOP …`)
- 값(모두 `RandomNumberGenerator`)
  - `secret_key` = 60바이트 → base64(80자 · 개행 없음)
  - `bootstrap_token` = 48바이트 → base64url(64자 · 패딩 없음 · `^[A-Za-z0-9_-]{64}$`)
  - `bootstrap_password` = 36바이트 → base64url(48자 · 패딩 없음 · `^[A-Za-z0-9_-]{48}$`)
  - 셋이 서로 다르다(Ordinal — 같으면 그 값만 다시 만들고, 그래도 같으면 `STOP rng`)
- 쓰기: `vault kv put -cas=0 kv/platform/authentik -`(JSON stdin — 세 키 · argv에 값 0)
- 되읽기: `vault kv get -format=json` → `data.data` 키 셋 정확히 셋 · 값마다 SHA-256 Ordinal 일치 · `metadata.version` = 1
- 응답 유실: put 종료 코드가 0이 아니면 값 없이 다시 판정한다 — metadata 없음 = 쓰지 않음(다시 돌려도 된다) / v1 + 되읽기 해시 일치 = 기록됨(응답 유실 — 이 실행의 값) / v1인데 다름 = 경합 `STOP` / 그 밖 = 결과 미확인 `STOP`
- `finally`: 블록이 만든 `VAULT_TOKEN` · `VAULT_ADDR`만 지운다 · 비밀 변수 · 클립보드 · `$Error`(이 실행분) 정리 → 요약
- 끝 줄: `w1=PASS kv/platform/authentik v1 keys=3 readback=match password=rng48` | `w1=SKIP present` | `w1=STOP <분류>`
- 머리 주석: 계약(dm:159) · Q4 받아들인 위험 · 「secret_key를 다시 만들지 않는다(CAS 0)」 · 「akadmin 로그인 · TOTP 등록 · 교체 때 비밀번호는 블록 RV가 꺼낸다 — 이 블록은 값을 내지 않는다 · 비밀번호 관리자에 사본을 두지 않는다」(C-7 · r2 — P-20) · 다음 단계(블록 R → 스냅샷 L5)

#### D7-3a 블록 RV `rv1-pw-reveal.ps1`(운영자 · 창 D · 꺼내기)(r2 — P-20 · r3 — P-46)

- 쓰임: L11(akadmin UI 로그인 · TOTP 등록 — 선택) · T116 3단계(akadmin 비밀번호 교체 때의 로그인). 판정 블록 R과 섞지 않는 따로 부르는 블록이다 — R에는 클립보드 코드 경로가 없다(〔VB-5〕).
- 정지점(입력 순서): ① `reveal`(타자 단어 · 대소문자 구분) ② root 토큰(SecureString — 아래 1의 클립보드 점검을 지난 뒤에만 묻는다: root 토큰도 보통 클립보드로 붙여 넣는다)
- 순서
  1. 클립보드 점검(정지점 ① 뒤 · ② 앞 — Vault를 부르기 전): (r3 — P-46) D7-1 공통 함수 — 정책 값 0 = 꺼짐 확정 · 사용자 값 1 = 켜짐 → `rv=STOP clipboard-<history|sync>-on`(값 0 · 「설정 → 시스템 → 클립보드에서 끄고 다시 돌린다」 안내) · 값 없음 = 기본(꺼짐 · INFO) · 읽기 예외 → `rv=STOP clipboard-unreadable`(fail-closed) · 정책 값이 있으면 정책이 이긴다. 기기 간 동기화 사용자 값 이름은 빌더가 운영자 PC의 Windows 판으로 실측한다(추론) — 사람 쪽 확인은 창 D 체크리스트(클립보드 기록 0 — D7-1)다
  2. `vault kv get -field=bootstrap_password kv/platform/authentik`의 stdout을 변수로만 받는다(콘솔 출력 0 · 다른 키는 메모리에 들어오지 않는다) → `VAULT_TOKEN`을 바로 지운다(t075 KB-4) → 값 꼴 `^[A-Za-z0-9_-]{48}$` 확인(어긋나면 클립보드에 올리지 않고 `rv=FAIL form`)
  3. 클립보드에 올린다 — (r3 — P-46) 값과 함께 문서화된 제외 형식 셋을 올린다: `ExcludeClipboardContentFromMonitorProcessing`(기록 · 동기화 모두 제외) · `CanIncludeInClipboardHistory` = 0 · `CanUploadToCloudClipboard` = 0(Microsoft Learn 클립보드 형식 「Cloud Clipboard and Clipboard History Formats」 — `Set-Clipboard`는 이 형식을 넣지 않는다). 올리는 방법(STA 스레드 · Win32 `SetClipboardData` 등)은 빌더가 실측한다 — 안 되면 `Set-Clipboard`로 값만 올리고 설정 판독(1)만 남긴 사실을 블록 README · 런북에 적는다 → 「붙여 넣은 뒤 `done` 입력 — 120초가 지나면 자동으로 비운다」 안내 → `done` 또는 120 s 가운데 먼저 오는 것(`Read-Host`에는 시한이 없어 키 입력을 폴링한다 — 빌더 · `done`은 정지점이 아니라 끝 신호)
  4. 클립보드를 비우고 `Get-Clipboard`가 빈 값인지 본다(아니면 한 번 더 비우고 `WARN`)
- `finally`(Ctrl+C · 예외 포함): 클립보드 비움 · 값 변수 · `VAULT_TOKEN` · `$Error`(이 실행분) 정리 — (r3 — P-46) 근거 = about_Try_Catch_Finally(PowerShell 7.6) 원문 「A `finally` block runs even if you use CTRL+C to stop the script.」(하네스는 정지 신호 모의로 잰다). 창 닫기 · 프로세스 종료에는 `finally`가 돌지 않아 값이 클립보드에 남는다 → 런북 한 줄 「RV를 창 닫기로 끝냈으면 `Set-Clipboard -Value $null`」(§4-1 bootstrap.md 행)
- 출력: 값 · 해시 0 · 끝 줄 `rv=DONE cleared=<done|timeout>` | `rv=STOP <분류>` | `rv=FAIL <분류>`
- 쓰지 않는 것: argv · 파일 · 전사 · 화면의 값 0 · `vault kv get` 전체 JSON 0(`-field` 하나만)

#### D7-4 블록 S0 `s0-settings-judge.ps1`(운영자 · G1 뒤 — L9 · 판정 · 쓰기 0)(r1 — P-4 · P-8 · P-9 · P-14 · r2 — P-16 · P-27 · P-33 · P-37 · r3 — P-39 · P-46 · P-49)

- 전제: 창 C `kubectl --kubeconfig <관리자 kubeconfig> -n identity port-forward --address 127.0.0.1 svc/authentik-server <port>:9000` · 창 D `$env:JT_AK_PF_PORT='<port>'` · `$env:JT_S0_PHASE='pre'`(S1 전) 또는 `'post'`(S1 뒤) · (r3 — P-39) 운영자가 akadmin으로 UI에 한 번이라도 들어간 뒤(U-3 (가) · (나) · L11)에는 `$env:JT_S0_UI_LOGGED_IN='1'`(비밀 아님 · 값은 `1`만 받는다 — 그 밖의 값이면 `FAIL arg`)
- 정지점: (r3 — P-46) 클립보드 점검(D7-1 공통 · STOP이면 root 토큰을 묻지 않는다 · `s0 <단계> STOP clipboard-…`) → ① root 토큰 → `kv/platform/authentik`에서 `bootstrap_token`만 메모리로 읽고 `VAULT_TOKEN`을 바로 지운다(t075 KB-4)
- 판정(GET만 — `http://127.0.0.1:<port>` · `--proto =http`)
  1. `GET /-/health/ready/` → 200 · 503 → `WAIT` · curl exit 7 → `WAIT port-forward-not-running`
  2. `GET /api/v3/admin/version/` → `version_current` = `2026.8.7` · (r2 — P-16) **401 또는 403 → `STOP token-unrecognized`**(2026.8.7은 틀린 · 만료 · 비활성 사용자의 토큰에 403을 준다 — §0 기준 · akadmin은 superuser라 이 GET에서 권한 403은 나오지 않는다 — fail-closed · 본문은 보지 않는다 · 원인 후보 = bootstrap 미적용 · 토큰 불일치 · akadmin 비활성 — **G2 금지 · 보안 사건 여부와 재설치는 사용자 판단** · 블록 V `g1`의 bootstrap 판정과 함께 본다 · U-3 아님) · 404 → `FAIL path` · 비JSON → `FAIL`. 이 첫 호출의 상태 코드는 VD 결과로 적는다(VD-T080-oobe). (r2 — P-27) OOBE 선점은 토큰이 있어도 생길 수 있다(블루프린트 발견 경로 — C-14) — 선점은 6이 본다. (r2) 3–7의 403은 본문 `detail`을 고정 문자열로만 대조한다 — `Token invalid/expired`면 `STOP token-unrecognized` · 그 밖은 `FAIL permission`(superuser라 기대 밖 · 본문 출력 0). (r3 — P-49) 대조 = 본문을 JSON으로 읽어 `[string]::Equals($d, 'Token invalid/expired', [StringComparison]::Ordinal)`(문화권 비교 `-eq` · `-ceq` 금지 — CLAUDE.md 함정) · JSON 파싱 실패 · `detail` 없음 → `FAIL permission(unparsed)`(본문 출력 0)
  3. `GET /api/v3/admin/settings/` → `event_retention` · `avatars` · `impersonation` · `base_url`(비밀 아님 — 값 출력)
  4. `GET /api/v3/core/tokens/?page_size=100` → `identifier` = `authentik-bootstrap-token` **정확히 1**(intent `api` · `expiring` false — 0개 · 2개 이상 · 다른 intent · 만료 있음 → `STOP`) · 그 밖 토큰 = 수 + identifier 접두(앞 두 마디 — 예 `ak-outpost`) · `managed` 유무만(embedded outpost의 `ak-outpost-<uuid>-api`를 기대한다 — ak `outposts/models.py`:400–421 · 〔B-13〕)
  5. `GET /api/v3/outposts/service_connections/all/` → 수(0 기대 — VD-T080-k8s · 1 이상 → `FAIL`)
  6. **OOBE 선점 탐지**(P-8): `GET /api/v3/core/users/?username=akadmin` → 정확히 1 · `email` = `contact@joshuatech.dev`(C-6) · `is_active` = true / `GET /api/v3/core/users/?type=internal&page_size=20` → 사용자명 집합 = {`akadmin`}(익명 사용자는 이 목록에 나오지 않는다 — ak `core/api/users.py`:670–671 `exclude_anonymous()` · 원문 · r2 — P-37) / (r2 — P-27) `GET /api/v3/events/events/?username=akadmin&actions=login&page_size=1` → `pagination.count` = 0(`actions`는 정확한 선택 필터 · `action`은 부분 일치(`login_failed`도 잡는다)라 쓰지 않는다 — ak `events/api/events.py`:86–88 · :113–120 · :127–136 · 원문) · ≥ 1이면 선점 신호(OOBE 흐름은 끝에서 로그인시키고, bootstrap 적용 · API 토큰 호출은 `login` 이벤트를 만들지 않는다 — 추론 · VD-T080-oobe) · 이 신호는 L11(UI 로그인) 전 — L9의 `pre` · `post` — 에서만 판정한다 — 어긋나면 **`STOP oobe-preempted?`**(이름 · 메일 값 출력 0 — 수와 어긋난 항목 이름만). (r3 — P-39) 정확히는 「운영자의 첫 UI 로그인(U-3 (가) · (나) · L11) 전」이다 — UI 로그인도 기본 인증 흐름의 user_login 단계라 같은 `login` 이벤트를 남긴다(추론 — P-27과 같은 기제). 그래서 `JT_S0_UI_LOGGED_IN=1`이면 `login`은 판정하지 않고 `INFO login=<n>`만 낸다 — 판정은 그 전 `pre`의 `login=0` 기록에 기댄다(그래서 UI 로그인은 S0 `pre`가 `login=0`으로 PASS한 뒤에만 한다 — L9 순서 · 런북). 표식 없이 `login` ≥ 1이면 그대로 STOP이다. email · is_active · internal 사용자 집합은 표식과 무관하게 늘 판정한다
  7. **이벤트 출력 둘**(P-4 — 값 0): `GET /api/v3/events/events/?ordering=-created&page_size=20` → (r2 — P-33) `action` ≠ `configuration_warning`인 가장 새 이벤트(구성 경고 이벤트는 만료가 30일로 따로 정해진다 — ak `events/models.py`:270–289)의 `expires − created` 일수 분류(`d90` = 89–91일 · `d365` = 364–366일 · 그 밖 `other(<n>d)` · 스물이 모두 구성 경고면 `other(none)`) / `GET …?ordering=-expires&page_size=100`을 `expires` ≤ now + 300일인 첫 이벤트가 나올 때까지 넘겨 `events_365d` = `expires` > now + 300일인 이벤트 수(최대 50쪽 — 넘으면 `≥5000`) · `pagination.count` = 전체 수
- 단계별 기대: `pre` = 1–6 통과(설정 · 이벤트는 정보 — PATCH 전이라 `d365` 기대) / `post` = 1–6 통과 + 설정 세 값 정확 + `base_url` = `https://auth.joshuatech.dev` + `newest=d90`(아니면 `WAIT` 1회 — 이벤트 지연 · PATCH가 이벤트를 만들지 않았을 수 있다(추론) → 다시 `d365`면 `INFO newest=d365`로 적고 VD-T080-retention의 그 출력만 보류 — FAIL 아님 · (r2 — P-33) `other(<n>d)`면 `INFO other(<n>d)`(같이 보류 — FAIL 아님))
- 끝 줄: `s0 <pre|post> PASS` + 정보 줄(`version_current` · 설정 넷 · `tokens=<n> bootstrap(intent=api, expiring=false) others=<접두:수,…>` · `service_connections=<n>` · `oobe=clear(akadmin email=match active=true internal=1 login=0)`(r3 — 표식이 켜져 있으면 `login=ui-logged-in` + 따로 `INFO login=<n>`) · `events total=<n> newest=<분류> events_365d=<n>`) | `s0 <단계> WAIT <항목>` | `s0 <단계> FAIL <항목> 기대 <값> 실제 <값>`(비밀 아닌 값만) | `s0 <단계> STOP <분류>`
- 경로는 ak `schema.yml`(8.7)에 있다 — `/admin/settings/`:160 · `/admin/version/`:263 · `/core/tokens/`:4172 · `/core/users/`:4571(`username` · `type` 필터) · `/events/events/`:7854(ordering · page_size) · `/outposts/service_connections/all/`:11136(실측 원문). 토큰 목록 응답에 key가 없다(ak `core/api/tokens.py`:39–42) — 블록 임시 파일에 토큰 값이 생기지 않는다. 라이브 응답 꼴은 VD-T080-retention · baseurl · k8s · oobe.

#### D7-5 블록 S1 `s1-settings-apply.ps1`(운영자 · G1 뒤 — L9 · 쓰기)(r1 — P-9 · r2 — P-16 · r3 — P-46 · P-49)

- 전제: 같은 창에서 블록 S0 `pre`가 `PASS`(운영자가 끝 줄을 확인한 뒤 돈다)
- 정지점: (r3 — P-46) 클립보드 점검(D7-1 공통 · STOP이면 root 토큰을 묻지 않는다 · `s1=STOP clipboard-…`) → ① root 토큰 → `bootstrap_token`만 메모리 · `VAULT_TOKEN` 바로 지움 ② `apply`
- 쓰기 전 확인(GET — S0과 같은 함수의 바이트 사본): `GET /api/v3/admin/version/` 200(401 · 403 → `STOP token-unrecognized` · 쓰기 0 — r2 · P-16) · 설정 넷 읽기(빈 `base_url` 여부)
- 쓰기(정지점 ② 뒤 · 재시도 0): `PATCH /api/v3/admin/settings/` JSON `{"event_retention":"days=90","avatars":"initials","impersonation":false}` — `base_url`이 빈 값이면 `"base_url":"https://auth.joshuatech.dev"`를 더한다(VD-T080-baseurl 폴백)
- 응답: 200 → 되읽기 / 400 → `FAIL rejected(400)`(U-3) / (r2 — P-16) 403 → 본문 `detail`을 고정 문자열로만 대조 — `Token invalid/expired`면 `STOP token-unrecognized` · 그 밖이면 `FAIL rejected(403)`(U-3) · 본문 출력 0 · (r3 — P-49) 대조 = `[string]::Equals($d, 'Token invalid/expired', [StringComparison]::Ordinal)` · JSON 파싱 실패 · `detail` 없음 → `FAIL rejected(403-unparsed)` / 401 → `STOP token-unrecognized` / curl 52 · 56 · 28(응답 유실) → PATCH를 다시 보내지 않고 GET 되읽기로 재판정(같으면 `PASS 3/3 (response-lost — readback)` · 다르면 `FAIL`)
- 되읽기: 같은 GET → 세 값(넷) 정확
- 끝 줄: `s1=PASS 3/3` + 정보 줄(`base_url`) | `s1=FAIL <키> 기대 <값> 실제 <값>` | `s1=STOP <분류>`
- 다음: 블록 S0 `post`

#### D7-6 블록 P `p1-ip-probe.ps1`(운영자 · G2 직후 — L16 · C-25)(r1 — P-9 · P-10 · r2 — P-16 · P-35 · r3 — P-46 · P-49)

- 모드 `$env:JT_P1_MODE` = `judge` | `probe`. `judge`는 쓰기 코드 경로에 닿지 않는다(표식 GET · executor POST 0 — 하네스 shim).
- `judge`(창 C port-forward + 창 D · 정지점 = (r3 — P-46) 클립보드 점검(D7-1 공통 · STOP이면 root 토큰을 묻지 않는다) → root 토큰 → `bootstrap_token`만 메모리 · 쓰기 0)
  - `pre`(`JT_P1_SINCE` 없음): port-forward 판정(`GET /api/v3/admin/version/` 200 — 401 → `STOP token-unrecognized` · (r2 — P-16) 403은 본문 `detail`을 고정 문자열로만 대조: `Token invalid/expired` → STOP · 그 밖 → `FAIL`(U-3) · 본문 출력 0 · (r3 — P-49) 대조 = `[string]::Equals($d, 'Token invalid/expired', [StringComparison]::Ordinal)` · JSON 파싱 실패 · `detail` 없음 → `FAIL`) · 공개 `GET https://auth.joshuatech.dev/`(자격 헤더 없이 — P-35 · 302 기대 — `cf-mitigated` 헤더 → `STOP edge-blocked` · 429 → `WAIT` · 52x → `FAIL`) · 최근 10분 `login_failed` 이벤트 수(기준 — 정보) → `p1 judge pre READY baseline=<n>`
  - `post`(`JT_P1_SINCE=<probe가 낸 ISO 시각>`): `GET /api/v3/events/events/?actions=login_failed&ordering=-created&page_size=20`((r3 — P-49) `actions`(정확한 선택 필터) — S0 6과 같은 규칙 · 부분 일치 `action=`은 쓰지 않는다 · 하네스 shim이 질의를 본다) → `created` ≥ since이고 사용자명이 akadmin인 이벤트 = 2 기대 → 시각 순으로 try1 · try2를 고르고 `client_ip`를 **분류만** — `forged`(= 198.51.100.23) · `private`(RFC 1918 · 클러스터 대역) · `public`(그 밖) · `unknown`(못 찾음). 0건 → `WAIT`(이벤트 지연 — 1분 뒤 1회) → 다시 0이면 `unknown` · 3건 이상 → `STOP`(다른 시도가 섞였다) → `p1 judge post try1=<분류> try2-xff=<분류>`
- `probe`(창 D · Vault 0 · 쓰기 = 공개 호스트 요청 셋)
  - 정지점: `probe`
  - ① 표식 GET: `GET https://auth.joshuatech.dev/__t080-ip-<무작위 12자>` 1회(Authentik 404 기대) — 블록이 표식 경로를 출력한다(비밀 아님)
  - ② 실패 로그인 둘(공개 호스트 · `--proto =https`): flow executor `default-authentication-flow`로 akadmin + 틀린 비밀번호(블록 RNG — 출력 0) — 첫째는 헤더 없음 · 둘째는 `X-Forwarded-For: 198.51.100.23`(RFC 5737). 단계는 응답 JSON의 `component`를 따라간다(identification → password · 쿠키 jar = 임시 파일 · `finally` 삭제)
  - 과도: `cf-mitigated` → `STOP edge-blocked`(남은 요청 0) · 429 → `WAIT`(남은 요청 0 — 다시 돌리면 표식부터 새로) · 52x → `FAIL`
  - 끝 줄: `p1 probe DONE marker=/__t080-ip-<…> since=<ISO>`
- 순서(L16): `judge pre` → `probe` → 블록 V `ip`(같은 표식 — 에이전트) → `judge post`
- 갈래(〔브리프 §4-5〕): try2 = `forged` → (가) 맨 왼쪽 XFF 위조 수용 / try1 · try2 = `private` → (나) 모든 사용자가 한 IP(뭉침) / 둘 다 `public` → 보존 · 위조 거부. 이 결과 + 블록 V `ip` 분류(L1 · L16) = Q6 질문 자료(§5-3 ④). 실패 둘은 akadmin 사용자명 · 그 IP의 reputation을 −2 낮춘다(만료 86400 s — 기록)

#### D7-7 블록 V `v1-observe.ps1`(에이전트 · agent-view · 쓰기 0 · 비밀 0 — `ip-probe`만 표식 GET 1회의 측정)(r1 — P-8 · P-9 · P-10 · P-14 · r2 — P-24 · P-32 · P-34 · r3 — P-43)

- 인자: `$env:JT_V1_MODE` = `g1` | `g2` | `ip-probe` | `ip`(+ `ip`이면 `$env:JT_V1_MARKER` = 표식 경로 — r2 · P-24: r1의 `new`는 `ip-probe` 모드로 떼었다). 게이트: `kubectl auth whoami` = `system:serviceaccount:kube-system:agent-view` · KUBECONFIG 단일 파일(identity.tests.ps1 gate-1–3과 같은 규칙).
- `g1`(L8)
  - Application `platform-authentik` sync · health · operation phase — operation `Running` → `WAIT`
  - ns identity ES 넷 Ready(False → `FAIL` — 시드 · 경로) · Deployment 둘 Available(False → `WAIT` — migrate 중 · progressDeadline 600 s를 넘으면 `FAIL` → C-27) · 파드 재시작 수 · 이미지(digest 대조)
  - 이벤트 수(FailedMount · BackOff · Unhealthy · `violates PodSecurity`) — 이름 · 수만
  - **bootstrap 판정**(P-8 · r2 — P-34): 대상 = worker에서 `Configuring authentik through bootstrap environment variables`가 있는 **가장 이른 컨테이너**(restartCount ≥ 1이면 `--previous`를 먼저 보고, 거기 없으면 지금 컨테이너) — 그 로그에서 `Configuring …` ≥ 1 ∧ `Tenant is already setup, skipping` = 0 ∧ `Blueprint invalid` = 0 ∧ `Failed to apply bootstrap blueprint` = 0(ak `core/setup/signals.py`:26 · :33 · :41 · :46 — 시작 줄 하나만으로는 성공이 아니다 · 〔B-6〕). `Configuring`이 어디에도 없고 worker가 Ready 전 → `WAIT`(post_startup 전 — ak `tasks/middleware.py`:31–36) · Ready인데 없음 → `FAIL bootstrap-not-started`. restartCount 2 이상(첫 컨테이너 로그를 못 읽음) → `[env] first-container-log-unavailable` · (r2 — P-34) worker 파드의 ReplicaSet 리비전(`deployment.kubernetes.io/revision`)이 1이 아님(첫 파드가 Reloader · rollout으로 교체됨) → `[env] first-pod-replaced` — 두 `[env]`는 판정을 블록 S0의 OOBE 선점 탐지(`login` 이벤트 신호 포함 — P-27)로 넘긴다((r3 — P-43 e) 그때 블록의 끝 줄 = `[env] <분류> → S0` — 판정 셋 밖의 유일한 비정상 끝 줄이다). `Tenant is already setup` ≥ 1 → **`STOP oobe-preempted`**(G2 금지 · 사용자 판단 — 같은 ReplicaSet 안의 파드 교체(축출)는 리비전으로 가려지지 않아 이 STOP이 거짓일 수 있지만, 사람 판단 쪽이라 안전하다 · 추론) · invalid · 적용 실패 → `FAIL`
  - 로그 패턴 수(server · worker 각각 · `--since` 창 · 출력 = 패턴별 수뿐 — C13): 마이그레이션 시작(`waiting to acquire database lock` · `applying django migrations`) · 락 해제(`releasing database lock` — ak `lifecycle/migrate.py`:61 · :72 · :154) · DB 권한 · 확장 오류(`permission denied` · `extension "` — VD-T080-migrate) · 블루프린트 오류(`failed to parse blueprint` · `invalid blueprint version` — ak `blueprints/v1/tasks.py`:136 · :142 · VD-T080-bp) · TLS · 인증서(`certificate verify failed` · `SSL error`) · kube API 접속 — 최종 문구는 ak 8.7 소스에서 빌더가 고정한다(〔A-12〕)
  - port-forward(`--address 127.0.0.1` · 빈 포트 동적 · 「pod is not running」 → `WAIT`) → **Setup 판정 1차** `GET /`(Location 경로만 — `/setup`이면 `WAIT` 1회(Setup 캐시 — 추론) → 다시 `/setup`이면 **`STOP oobe-open`**) · **2차** `HEAD /setup`(503 기대 — 200이면 `STOP` · 503만으로는 판정하지 않는다: `initial-setup` 흐름이 아직 없을 때도 503이다 — ak `core/setup/views.py`:44–49) · `GET /-/health/live/` · `/-/health/ready/`(200 · 503 → `WAIT`)
  - `kubectl top pod -n identity` · `kubectl top node`(VD-T080-mem)
- `g2`(L13 관문 부분 · L15)
  - 관문(D10 1 — 〔B-15〕): Deployment `kube-system/traefik`의 `.status.observedGeneration` = `.metadata.generation` · `updatedReplicas` = `replicas` = `availableReplicas` · 실행 파드의 판 ≥ 3.7.18 — 롤아웃 중(앞 둘이 어긋남) → `WAIT` · 판 미달 → `FAIL`(관문 미충족). (r2 — P-32) 실행 파드 = 그 Deployment `spec.selector.matchLabels`로 고른 파드(이름에 traefik이 든 `svclb-traefik-…` · `helm-install-traefik-…`는 들지 않는다 · `matchExpressions`가 있으면 `FAIL`) · 판 = 각 파드 `containerStatuses[].image`의 태그(태그가 없거나(digest만) 판으로 읽지 못하면 `FAIL`) · `imageID`는 기록만 · `deletionTimestamp`가 있는 파드(롤아웃 끝의 종료 중인 옛 파드)가 있으면 `WAIT`
  - Ingress 이름 · host · 공개 `GET https://auth.joshuatech.dev/`(상태 · Location 경로) · `HEAD …/setup` · `GET …/-/health/live/` · `cf-cache-status` — `cf-mitigated` → `STOP` · 429 → `WAIT` · 52x → `FAIL`
- `ip-probe`(L1 사전 — 측정 · P `probe`와 같은 급 · r2 — P-24)
  - 블록이 `/__t080-ip-<무작위 12자>`를 만들어 `GET https://auth.joshuatech.dev/<표식>` 정확히 1회(자격 헤더 0 · G2 전 = Traefik 404 · 뒤 = Authentik 404 — 둘 다 4xx라 액세스 로그에 남는다 — `infra/bootstrap/traefik-config.yaml`:189) · `cf-mitigated` → `STOP edge-blocked` · 429 → `WAIT` · 52x → `FAIL`
  - 끝 줄 `v1 ip-probe DONE marker=/__t080-ip-<…>`(표식은 비밀 아님) → 같은 표식으로 `ip`를 부른다
- `ip`(L1 · L16 — 판정 · GET 0 · P-10)
  - `JT_V1_MARKER` = 표식 경로(L1은 `ip-probe`의 표식 · L16은 블록 P `probe`의 표식) — 블록은 공개 호스트 요청을 하지 않는다
  - `kubectl -n kube-system logs deploy/traefik --since=15m`을 **프로세스 메모리로만** 읽는다(파일 · 출력 0) → 표식이 든 줄만 고른다 → 1줄 = `ClientHost` 사설(RFC 1918 · 클러스터 대역)/공인 · `request_CF-Connecting-IP` 있음/없음 / 0줄 → `WAIT` 1회(1분) → 다시 0이면 `unknown` / 2줄 이상 → `STOP`(표식이 섞였다)
  - 출력 = `v1 ip marker-lines=<n> clienthost=<private|public|unknown> cf-connecting-ip=<present|absent|unknown>`뿐 — 줄 원문 · IP · 질의 문자열(UD-10의 `/session/check` sub · sid 포함) · User-Agent 0(〔A-5〕 · 〔B-10〕)
- `kubectl get secret` · `-o yaml/json`(Secret) · exec는 쓰지 않는다 — 하네스 shim이 그 꼴을 보면 FAIL
- 끝 줄: `v1 g1 PASS <n>/<n>` | `v1 g2 PASS <n>/<n>` | `v1 ip-probe DONE …` | `v1 ip …` | 항목별 `WAIT` · `FAIL` · `STOP` | (r3 — P-43 e · `g1`만) `[env] first-container-log-unavailable → S0` · `[env] first-pod-replaced → S0`

#### D7-8 모의 하네스 `harness.ps1`(가짜 `vault` · `curl.exe` · `kubectl` · 클립보드 · (r3) 레지스트리 — t075 harness 꼴)(r1 — P-8 · P-9 · P-10 · P-3 · r2 — P-16 · P-20 · P-24 · P-27 · P-32–P-36 · r3 — P-39 · P-43 · P-46 · P-49)

| 블록 | 사례(가짜 응답 · 과도 상태 포함 · 기대 판정) |
|---|---|
| 공통(ST) | 정적 꼴(한 문 · 빈 줄 0 · BOM · CR · TAB 0 · 첫 문장 · 출력 함수) · argv에 값 0 · `-cas=0` · `-H @-` · `-q` 첫 인자 · `--address 127.0.0.1` · 모듈 로깅 켜짐 → 값 읽기 전에 멈춤 · curl env 가드 이름 다섯 + `_PROXY` · 판정 블록 · 모드(R · S0 · P `judge` · V `g1` · `g2` · `ip`)는 쓰기 호출 0(shim이 `vault kv put` · PATCH · POST · 표식 GET · 클립보드 쓰기를 보면 FAIL) · (r2 — P-24) 표식 GET 1회는 P `probe` · V `ip-probe`에만(그 밖 V 모드 0) · (r2 — P-20) 클립보드 쓰기는 블록 RV에만 · (r2 — P-35) `Authorization` 헤더는 `http://127.0.0.1:<port>` 요청에만 — 공개 URL 요청과 함께 오면 FAIL · (r2 — P-36) 비정상 갈래의 끝 줄은 판정 셋(`WAIT` · `FAIL` · `STOP`)만 쓴다(정상 끝 줄의 `PASS` · `READY` · `DONE` · `SKIP` · `INFO`는 블록마다 정한 꼴 · (r3 — P-43 e) 예외 하나 — V `g1`의 두 `[env]` 갈래(`first-container-log-unavailable` · `first-pod-replaced`)는 끝 줄 `[env] <분류> → S0`) · (r3 — P-46) 클립보드 점검(R · W · RV · S0 · S1 · P `judge` 각각 — root 토큰 정지점 앞): 값 없음 → 진행(`INFO … default-off`) · 정책 0 + 사용자 1 → 진행(정책이 이긴다) · 정책 없음 + 사용자 1(기록 · 동기화 각각) → STOP · 정책 1 + 사용자 1 → STOP · 읽기 예외 → STOP · STOP이면 root 토큰 입력 · Vault 호출 0 · 레지스트리는 읽기만(shim이 쓰기를 보면 FAIL) · P `probe` · V는 점검 0 |
| R | absent · present(정확) · present(키 하나 모자람 → STOP) · dead(삭제된 판 → STOP) · owner 키 모자람 → STOP · LIST에만 자식이 있고 READ는 absent → `absent` · 일시 403 → STOP(재시도 없음) · 토큰 빈 입력 → 중단 |
| W | absent → 쓰기 → 되읽기 일치 → PASS(`password=rng48`) · present → 쓰기 0 · 정지점 오타(`Seed`) → 0 · 비밀번호 입력 정지점 없음(정지점 = root 토큰 · `seed` 둘) · RNG 크기(60 · 48 · 36바이트) · 꼴 정규식 셋 · RNG 충돌 모의(같은 값 → 다시 만듦 → 또 같음 → STOP) · put 비 0 + metadata 없음 → 「쓰지 않음」 · put 비 0 + v1 + 해시 일치 → 「기록됨(응답 유실)」 · put 비 0 + v1 + 해시 다름 → STOP · CAS 오류 → STOP · 되읽기 키 넷 → FAIL · 클립보드 비움 호출 · `finally` 정리 순서 |
| RV(r2 — P-20 · r3 — P-46) | 정지점 오타(`Reveal`) → Vault 호출 0 · 클립보드 기록 켜짐 → STOP(root 토큰 입력 · Vault 호출 0) · 클라우드 동기화 켜짐 → STOP · 설정 읽기 예외 → STOP · (r3) 값 없음 → 진행 · 정책 0 + 사용자 1 → 진행 · 정상: `vault kv get -field=bootstrap_password` 한 번(다른 키 · 전체 JSON 요청 0) · `VAULT_TOKEN`을 읽은 직후 지움 · 클립보드 쓰기 1회(r3 — 제외 형식 셋이 함께 실리는지 shim이 본다 · 그 방법을 못 쓰는 빌드면 그 사실을 끝 줄 앞 `INFO`로) → `done` → 비움 · 시한(모의 시계 120 s) → 비움 · 정지 신호 모의(입력 대기 중 중단) → `finally` 비움 · 값 꼴 어긋남 → FAIL(클립보드 쓰기 0) · 값이 argv · 출력 · 파일 · 전사에 0(바늘) · 비운 뒤 `Get-Clipboard` = 빈 값 |
| S0 | `pre` 정상(`d365`) · `post` 정상(`d90`) · health 503 → WAIT · curl exit 7 → WAIT · **version GET 401 → STOP token-unrecognized**(G2 금지 문구) · (r2 — P-16) **version GET 403(`Token invalid/expired`) → STOP token-unrecognized** · version GET 403(권한 문구) → STOP(fail-closed) · 3–7의 403 + `Token invalid/expired` → STOP · 3–7의 403 + 권한 문구 → FAIL · 403 본문 출력 0 · 404 → FAIL · 비JSON → FAIL · (r2 — P-27) akadmin `login` 이벤트 1 → STOP oobe-preempted? · 0 → `login=0` · 질의가 `actions=login`(부분 일치 `action=` 0 — shim이 질의를 본다) · (r3 — P-39) UI 로그인 뒤 `post` + 표식 `JT_S0_UI_LOGGED_IN=1` + `login` 1 → STOP 아님(`INFO login=1` · `login=ui-logged-in` · 나머지 판정 그대로 PASS) · 표식 없이 `login` ≥ 1 → 그대로 STOP · 표식 값이 `1` 밖 → FAIL arg · 표식이 켜져도 email · is_active · internal 사용자 집합 어긋남 → STOP · (r3 — P-49) 3–7의 403 비JSON 본문 → FAIL(본문 출력 0) · 403 `detail` 없음 → FAIL · 403 `detail` = `token invalid/expired`(대소문자만 다름) → FAIL(STOP 아님 — Ordinal) · (r2 — P-33) 가장 새 이벤트가 `configuration_warning`이면 그다음 이벤트로 분류 · `other(30d)` → INFO(FAIL 아님) · bootstrap 토큰 0개 → STOP · 2개 → STOP · outpost 토큰만 더 있음 → PASS(접두 `ak-outpost` · managed 기록) · akadmin email 다름 → STOP · `is_active` false → STOP · internal 사용자 2(바늘 이름) → STOP + 이름 출력 0 · 이벤트 지연(`post`에서 `d365`) → WAIT → 다시 `d365` → INFO · `events_365d` 셈(두 쪽 넘김 · 50쪽 상한) · 토큰이 argv · 출력에 0 · `VAULT_TOKEN`을 kv 읽은 직후 지움 · PATCH 호출 0 |
| S1 | 정지점 거부 → PATCH 0 · PATCH 뒤 되읽기 일치 → PASS · 되읽기 불일치 → FAIL · `base_url` 빈 값 → 본문에 `base_url` · 쓰기 전 version GET 401 · 403 → STOP(쓰기 0) · PATCH 400 → FAIL(U-3) · (r2 — P-16) PATCH 403 + `Token invalid/expired` → STOP · PATCH 403 + 권한 문구 → FAIL(U-3) · PATCH 401 → STOP · 본문 출력 0 · (r3 — P-49) PATCH 403 비JSON → FAIL · 대소문자만 다른 문자열 → FAIL · 응답 유실(curl 52 · 56) + 되읽기 일치 → PASS(response-lost) · 응답 유실 + 되읽기 불일치 → FAIL · PATCH 재시도 0 |
| P `judge` | `pre` READY · (r2 — P-16) version GET 401 → STOP · 403 + `Token invalid/expired` → STOP · 403 + 권한 문구 → FAIL · (r3 — P-49) 403 비JSON → FAIL · 대소문자만 다른 문자열 → FAIL · `post` 질의가 `actions=login_failed`(부분 일치 `action=` 0 — shim이 질의를 본다) · (r2 — P-35) 공개 GET에 `Authorization` 0 · `cf-mitigated` → STOP edge-blocked · 429 → WAIT · 52x → FAIL · `post` 분류 넷(`forged` · `private` · `public` · `unknown`) · 이벤트 0건 → WAIT → `unknown` · 3건 → STOP · IP 값(바늘 — RFC 5737 · 사설 꼴) 출력 0 · 표식 GET · POST 호출 0 |
| P `probe` | 표식 GET 404 · executor 단계(가짜 `component` 순서 둘) · 429 → 멈춤(남은 요청 0) · `cf-mitigated` → STOP · 비밀번호 · 쿠키 출력 0 · 쿠키 jar 삭제 · vault 호출 0 |
| V `g1` | 정상 · Argo operation Running → WAIT · Deployment Available=False → WAIT · ES Ready=False → FAIL · port-forward 「pod is not running」 → WAIT · health 503 → WAIT · `GET /` → `/setup` 한 번 → WAIT → 두 번 → STOP oobe-open · `HEAD /setup` 200 → STOP · bootstrap 줄 조합(시작만 ≥ 1 → PASS · `Tenant is already setup` 1 → STOP · `Blueprint invalid` → FAIL · 적용 실패 → FAIL · (r2 — P-34) 시작 줄 0 + worker Ready 전 → WAIT · 시작 줄 0 + Ready → FAIL · `--previous`에 시작 줄 0이고 지금 컨테이너에 있으면 지금 컨테이너로 판정) · restartCount 1 → `--previous` 호출 · 2 → `[env] first-container-log-unavailable` · ReplicaSet 리비전 2 → `[env] first-pod-replaced`(새 파드의 `Tenant is already setup`이 STOP이 되지 않는다) · (r3 — P-43 e) 두 `[env]` 갈래의 끝 줄 = `[env] <분류> → S0`(판정 셋 · PASS 꼴이 아니다) · migrate · `permission denied` · 블루프린트 오류 패턴 → FAIL · whoami 다름 → 멈춤 · Secret · exec 0 · 로그 원문 출력 0 |
| V `g2` | 관문 셋(observedGeneration 다름 → WAIT · updated < replicas → WAIT · 실행 파드 3.7.17 → FAIL · 3.7.18 → PASS) · (r2 — P-32) selector 밖 파드 섞임(`svclb-traefik-…` · `helm-install-traefik-…` — 판정에 들지 않음) · 태그 없는 digest 이미지 → FAIL · `deletionTimestamp` 파드 → WAIT · `matchExpressions` → FAIL · 공개 GET 302 · `cf-mitigated` → STOP · 429 → WAIT · 52x → FAIL |
| V `ip-probe` · `ip`(r2 — P-24) | `ip-probe`: 표식 GET 정확히 1 · 표식 출력 · 자격 헤더 0 · `cf-mitigated` → STOP · 429 → WAIT · 52x → FAIL / `ip`: 표식 줄 1 → 분류 둘 · 0 → WAIT → `unknown` · 2 → STOP · GET 0 · 바늘(IP 꼴 — 203.0.113.77 · 사설 꼴 · 198.51.100.23 · 질의 `sub=` · `sid=` · User-Agent) 출력 0 · 로그를 파일로 쓰지 않음 |
| 변이 | 블록마다 판정 한 줄을 뒤집은 사본으로 해당 사례가 빨강인지(t075 MX 선례 — 살아남은 변이 0 목표) |

#### D7-9 블록 빌드 순서(시험 먼저 — 빌더 B2 · 〔A-23〕 ⑥)

| 조각 | 내용 | 끝 조건 |
|---|---|---|
| ⓐ | 하네스 골격 + shim(가짜 `vault` · `curl.exe` · `kubectl` · 클립보드 · (r3) 레지스트리 읽기 · 모의 시계 · 정지 신호) + 블록 일곱의 빈 껍데기(정적 꼴만) → D7-8 사례 전부 실행 | 사례마다 빨강 이유(판정 부재) 기록 |
| ⓑ | (r3 — P-46) 클립보드 점검 공통 함수(D7-1 — 블록마다 같은 바이트 사본 · 기기 간 동기화 사용자 값 이름 실측 기록) → 블록 R · W · RV(r2) | ST 클립보드 사례 · R · W · RV 사례 초록 |
| ⓒ | 블록 S0 · S1(S1의 쓰기 전 확인은 S0 함수의 바이트 사본) | S0 · S1 사례 초록 |
| ⓓ | 블록 P · V | P · V 사례 초록 |
| ⓔ | 변이 · 정적 검사 · gitleaks · 블록 README · 런북 §3 T080 | 살아남은 변이 0 · 커밋 ② 대상 확정 |

### D8 작업 흐름(gitops PR 셋 · 모노레포 커밋)

- **작업 자리**: 공유 클론의 브랜치를 바꾸지 않는다. 컨트롤러가 빌드 때 모노레포 무시 폴더의 worktree를 만든다 — `.superpowers/t080/gitops-a`(브랜치 `t080/a-authentik-g1`) · `gitops-c`(`t080/c-sourcerepos`) · `gitops-b`(`t080/b-authentik-g2`) · 모두 그때의 `origin/main`에서. 앞 과제 worktree(`.superpowers/t075/gitops-*`)는 읽기만.
- **push · PR**: 사용자 「push · PR 열기」 확인 뒤 새 브랜치를 push한다(force 0). **PR-A를 열기 전에 커밋 ①(계약) push**, **PR-B를 열기 전에 커밋 ②′(「(T080)」 줄 Ingress 단계 `g2`) push**(〔A-23〕 ⑩ · 계약 먼저). 뒤처지면 로컬 rebase 또는 운영자 `gh pr update-branch`(bn:5306 · :5357).
- **머지**: 운영자만 — `gh pr merge <n> --squash --match-head-commit <sha>`(infra.md:41). 컨트롤러는 선행 조건 출력을 받은 뒤에 머지 명령 문구를 준다(첫 줄 「선행 조건 충족 확인됨(…)」).
- **PR 템플릿**(gitops `.github/pull_request_template.md`): 렌더 diff 확인(head = 최신) · 운영 렌더 관문(PR-C만 해당 — `clusters/oci-k3s/projects`) · 비가역(PR-A = 스냅샷 3종 · PR-B · PR-C = 「해당 없음 — <사유>」 — C-12 · §0-5 #9) · k8s-security 경계.

| PR | 내용 | classify | 자기검사 | 머지 선행 |
|---|---|---|---|---|
| PR-A(G1) | D1 PR-A 목록 | skip(`platform/**` · `tests/**` · `.github/**` · `platform-*.yaml`) | 돈다(`tests/` · `.github/` 변경 — job 추정 ≈ 24분 54초 · D5-4) | C-13 ①–⑨ |
| PR-C | `clusters/oci-k3s/projects/platform.yaml`:35 한 줄 삭제 + 그 자리 주석(「helmCharts 인플레이트는 sourceRepos 통제 밖 — 계약 허용 목록이 유일한 통제(gr:297)」 · 선례 :37–71) | **need**(운영자 관문 승인) | 돌지 않는다 | PR-A 머지 · 라이브 G1 정상(합격선 7–8). G2와 독립 — L12는 G2 앞뒤 어디든 |
| PR-B(G2) | D1 PR-B 목록(`AK_INGRESS_PHASE='g2'` 포함) | skip | **돈다**(`tests/validate.sh` 변경 — r1 · 사례 기대는 불변 — 모든 사례가 표식을 명시한 사본으로 돈다 · C-9 · P-15 · D5-5 ⑤) | D10 관문 |

- 커밋(모노레포 — C-22)
  - ① 설계 확정 · 계약 선적용(gr · hna · np:112 용도) · bn 머리(+ 대기 목록 한 줄) — §0-5 표(명시 확인 답)를 받은 뒤 · push는 사용자 확인 뒤
  - ② 블록 · 모의 하네스 · 런북 §3 T080 — 운영자가 블록을 돌리기 전(L2 전 · D7-9 끝)
  - ②′(**항상** — r2 · P-23) gr 「(T080)」 줄 Ingress 단계 `g2` + (U-1 (나)) identity 하네스 보정(D12 · (다)면 그 꼴로 다시 적은 D12) — PR-B를 열기 전(L13 전)
  - ③-pre(Q6 = A일 때만) hna:45 · 〔80-16〕 문구 → `infra/cloudflare/security.tf` — L18(계약 먼저)
  - ③ 마감 — L19
- **기록**: 라이브 원문 `.superpowers/t080/live/<L-단계>-<YYYYMMDD>.md`(gitignore) → bn 「## T080」 결과 절(수 · 이름 · 상태만) · 런북 §4 T080 기록 칸(경로 · 판 · 시각 — 값 · 해시 0)

### D9 라이브 절차(관찰과 변경을 섞지 않는다 · 변경마다 다시 관찰)

| L | 종류 | 주체(자격) | 내용 | 다음으로 가는 조건 |
|---|---|---|---|---|
| L0 | 준비 | 운영자 | 창 C · D 규약 · agent-view 8h 토큰(만료 시각 기록) · (r3 — P-47) VD-T080-rbac — 관리자 kubeconfig로 Traefik ClusterRole의 secrets 권한을 읽어 기록만(쓰기 0 · 값 0) | — |
| L1 | 관찰 · 측정(공개 호스트 요청 1회 — 4xx 유발 · r2 — P-24) | 컨트롤러(agent-view · GitHub GET) | Application 25 Synced/Healthy · ns identity 객체 이름(ES `pg-main-ca`만) · CNPG `authentik` DB · 역할 · Traefik 이미지 · 노드 A 메모리 · gitops 열린 PR · K3s 채널 · 새 Authentik 판 · GHSA · (r1 — P-10 · r2 — P-24) 블록 V `ip-probe`(표식 GET 1회 — `auth.` Traefik 404) → 블록 V `ip`(그 표식 · 분류 둘만) — VD-T080-ip의 Traefik 쪽 절반을 먼저 잰다 | 기대값 · V `ip` 분류 기록 |
| L2 | 관찰 | 운영자(블록 R) | `r1=absent` | absent(present면 L5로) |
| L3 | 변경 | 운영자(블록 W) | 시드(세 값 모두 블록 RNG) | `w1=PASS … password=rng48` |
| L4 | 관찰 | 운영자(블록 R) | `r1=present(…, version=1)` | — |
| L5 | 변경 | 운영자(노드 A · ssh-a) | `sudo /usr/local/bin/platform-backup.sh --pre-upgrade`(K3s SQLite + Vault raft) + CNPG 최근 백업 ≤ 24h 확인(`kubectl -n data get backups.postgresql.cnpg.io` — agent-view도 읽을 수 있다) — **L7 머지 전 24시간 안**(넘으면 다시) | exit 0 · 시각 |
| L6 | 관찰 | 컨트롤러 | PR-A CI 초록 · 렌더 코멘트 head = 최신 · 이미지 digest 재조회 · 차트 index.yaml 2026.8.7 digest 재대조(R-21) · 재질문 조건 · 시각 조건 · 12-06 창 사후 확인(Argo CD 판 포함) · L5 시각 | C-13 ①–⑨ 전부 → 머지 명령 문구 |
| L7 | 변경 | 운영자 | `gh attestation verify oci://ghcr.io/goauthentik/server@sha256:1675a017…e7f7 --repo goauthentik/authentik --signer-workflow goauthentik/authentik/.github/workflows/release-publish.yml --source-ref refs/tags/version/2026.8.7 --deny-self-hosted-runners`(**필수** · digest = `AK_IMAGE_PINS`의 그 판 값 — 렌더 · 15.5와 같은 기록값(r2 — P-29) · (r2 — P-37) 플래그는 gh 2.93.0 원문으로 확인했다 — 운영자는 `gh --version`만 보고, 판이 다르면 그 판의 `--help`로 확인 · VD-T080-dig) → PR-A 머지 | attestation 통과 · 머지 |
| L8 | 관찰 | 컨트롤러(블록 V `g1` · `cluster.tests.ps1` · `identity.tests.ps1`) | 머지 뒤 ≤ 15분 배포 · ≤ 1시간 np-7 · bootstrap 판정 · Setup 판정 | 합격선 7–8(`WAIT`면 다시 · `STOP`이면 G2 금지 · 사용자) |
| L9 | 관찰 → 변경 → 관찰 | 운영자(블록 S0 `pre` → S1 → S0 `post`) | 버전 · 토큰 · OOBE 선점 탐지 · 이벤트 수 → 보존 · Avatars · Impersonation · Base URL → 되읽기 · 이벤트 분류 · (r3 — P-39) U-3 (가)로 UI에 들어갔으면 그 뒤의 S0 `post`는 `JT_S0_UI_LOGGED_IN=1` | `s0 pre PASS` → `s1=PASS 3/3` → `s0 post PASS` |
| L10 | 관찰 | 운영자(관리자 kubeconfig) | psql — `select a.usename, s.ssl, s.version, count(*) from pg_stat_activity a join pg_stat_ssl s using (pid) where a.datname = 'authentik' group by 1, 2, 3;`(`kubectl cnpg psql pg-main -n data -- -c "…"` · 플러그인이 없으면 인스턴스 파드 exec) | `authentik_owner` 전부 `ssl = t` |
| L11 | (선택) 관찰 | 운영자(블록 RV · 브라우저) | port-forward UI로 akadmin 로그인 · TOTP 등록(VD-T080-pf) — 비밀번호는 블록 RV가 클립보드에 잠시 올린다(`rv=DONE` · 화면 · 기록 0 — C-7 · D7-3a · r2 — P-20) · (r3 — P-39) 이 로그인 뒤 S0를 다시 돌리면 `JT_S0_UI_LOGGED_IN=1` | 기록만 |
| L12 | 변경 | 운영자 | PR-C 관문 승인 · 머지 → `platform-argocd` Synced · AppProject sourceRepos(G2와 독립 — L13–L18 앞뒤 어디든 · tick 전까지) | 합격선 15 |
| L13 | 관찰 | 컨트롤러(블록 V `g2` 관문 부분) | 라이브 Traefik ≥ 3.7.18(롤아웃 셋) · 합격선 6–10 · 커밋 ②′ push · 차트 index digest 재대조 · PR-B CI · 렌더 코멘트 | D10 전부 → 머지 명령 문구 |
| L14 | 변경 | 운영자 | PR-B 머지 | — |
| L15 | 관찰 | 컨트롤러(블록 V `g2` · `identity.tests.ps1` · 짝 하네스 · `launch.mjs live-red`) | G2 뒤 기대(§1-2) | 합격선 12–13 |
| L16 | 관찰 · 측정 | 운영자(블록 P `judge pre` → `probe` → `judge post`) · 컨트롤러(블록 V `ip` — `probe`의 표식) | VD-T080-ip | 분류 기록 |
| L17 | 질문 | 사용자 | Q6(측정 자료와 함께 — §5-3 ④) | 답 |
| L18 | (Q6 = A) 변경 | 컨트롤러(커밋 ③-pre — 계약 먼저) · 운영자 | hna:45 · 〔80-16〕 → `infra/cloudflare/security.tf` 표현식 → `tofu -chdir=infra/cloudflare plan`(1 change in-place · 0 destroy) → 리뷰 → apply · VD-T080-rl | apply 성공 |
| L19 | 마감 | 컨트롤러 | run-all 1회 · 기록 · Q6 답에 맞춘 hna:45 문장(B · C) · tick · 커밋 ③ · push(사용자 확인) | — |

- 쓰는 동작은 「변경」 단계뿐이다(L16의 블록 P `probe`는 공개 호스트 요청 셋, L1의 블록 V `ip-probe`는 표식 GET 1회를 쓰는 측정이다 — 판정 모드와 나눴다 · r2 — P-24). `rollout restart` · force-sync 어노테이션 · 수동 Sync는 실패 갈래(README §1 증상표)에서만 사용자 확인 뒤에 쓴다.
- agent-view 토큰은 8시간이다 — L7 머지 시각에서 1시간 안(np-7)에 L8을 돌릴 수 있게 L0에서 토큰 만료 시각을 본다.

### D10 G2 관문 판정(L13 — 모두 충족해야 PR-B 머지 명령을 준다)(r1 — P-3 · P-12 · P-14 · r2 — P-23 · P-32)

1. **라이브 Traefik ≥ 3.7.18**(Q1) — 셋을 함께 본다(블록 V `g2` 관문 부분 · 〔B-15〕): Deployment `kube-system/traefik`의 `.status.observedGeneration` = `.metadata.generation` · `updatedReplicas` = `replicas` = `availableReplicas` · 실행 파드의 판 ≥ 3.7.18. (r2 — P-32) 실행 파드 = 그 Deployment selector(`matchLabels`)로 고른 파드 · 판 = `containerStatuses[].image` 태그(파싱 실패 → `FAIL`) · `imageID`는 기록만 · 종료 중인 파드(`deletionTimestamp`)가 있으면 `WAIT`. 롤아웃 중이면 기다리고(`WAIT`), 판 미달이면 멈춘다. 12-06 창 뒤에도 v1.36.7이 채널에 없으면 사용자에게 「다음 창 대기 vs HelmChartConfig 고정」(§5-3 ①).
2. G1 점검 통과: 합격선 6–10 · OOBE 닫힘(블록 V `g1` Setup 판정 · bootstrap 판정 · 블록 S0 OOBE 선점 탐지) · 보존 90일 · DB TLS · K8s 통합 꺼짐(렌더 0 · 서비스 연결 0).
3. akadmin 비밀번호 = 블록 W RNG 값(`w1=PASS … password=rng48` — C-7) · TOTP는 선택(L11 기록).
4. 계약 선적용(커밋 ① — hna:25 · :45 · np:112) push 끝 · 커밋 ②′(항상 — 「(T080)」 줄 Ingress 단계 `g2` + U-1 결과 · r2 — P-23) push · (하네스를 바꿨으면) 짝 하네스 × 2 초록.
5. PR-B CI 초록(자기검사 포함) · 렌더 코멘트 = `platform/authentik` Ingress 1 추가뿐 · PR 템플릿(스냅샷 「해당 없음 — helmCharts 블록 불변」).
6. (r1 — P-12) 차트 index.yaml의 2026.8.7 digest = `6308b057…97bf`(같은 판 재푸시 탐지 — R-21).
7. 새 Authentik 판 · GHSA가 G1 뒤에 나왔으면 G2 전에 사용자에게 알린다(판 올림은 별도 PR — Q2 조건과 같은 꼴).

### D11 G2 뒤 점검(L15–L17)

- 컨트롤러(agent-view · 운영자 창)
  - `identity.tests.ps1` → 끝 줄 · 줄마다 §1-2 「G2 뒤 기대」 표와 대조. 다른 줄은 멈춤(C-24).
  - 짝 하네스 × 2(U-1 (나)로 바뀌었으면 — 이미 커밋 ②′ 전에 초록 · 여기서는 재확인).
  - `node e2e/lib/launch.mjs live-red` → T077 · T079 reach가 `[gate] authentik-absent until T080`이 아님(다음 이유 기록만 — 기대 = Authentik 범주 · T081 사유).
  - 블록 V `g2`: `GET /` 302(Location 경로 `/if/` 또는 `/flows/` — reach.ts:22 · 추론) · `HEAD /setup` 503 · `/-/health/live/` 200 · 52x 0(VD-T080-edge · oobe · https).
  - VD-T080-adminpath(낮은 우선): 무자격 `GET` `//if/admin/` · `/if/./admin/` · `/if/%61dmin/` · `/IF/ADMIN/` → Access 302/403 또는 관리 셸 아님(상태 · Location 호스트만 기록).
  - (r1 — P-13) 그 옆 사실 한 줄(측정 아님): 내부 경로 — jt-dev · jt-prod의 모든 파드 → `authentik-server.identity.svc:9000`(그리고 worker 파드 9000) — 는 Access · AOP · 엣지 RL 밖이다(identity NP `allow-from-apps` `podSelector: {}` — gitops `platform/policies/policies-matrix.yaml`:257–272 · R-5).
- 운영자: 블록 P(L16 — `judge pre` → `probe` → `judge post`) + 컨트롤러 블록 V `ip` → 분류 + L1 사전 분류 → Q6 질문(L17).
- 기록: VD 결과 행(§3) · 「auth 404」 엣지 판정 문구 변경 사실(W-14 — PR-B · 커밋 ③).

### D12 identity 하네스 보정(U-1 (나)일 때 — 커밋 ②′ · 시험 먼저)(r1 — P-14 · r2 — P-23)

- (r2 — P-23) 커밋 ②′는 U-1 답과 상관없이 gr 「(T080)」 줄의 Ingress 단계 `g2`를 싣는다(PR-B의 `AK_INGRESS_PHASE='g2'`의 정본). 아래 하네스 보정은 (나)의 꼴이다. (다)를 고르면 이 절을 (다)의 꼴(pub-3–5 SKIP 문구 · 끝 줄 `11 passed, 4 failed, 7 skipped` · S01-1 · S02 — 짝 하네스 먼저)로 다시 적어 같은 커밋에 싣는다. (가)면 하네스는 바꾸지 않는다.

- 짝 하네스(`tests/scripts/identity-tests.tests.ps1`) **먼저**
  - 새 응답표: `New-G2Kube`(ns identity Ingress `authentik` · host `auth.joshuatech.dev`) · `New-G2Curl`(pub-1 · pub-2 · xchg-0 = `New-GoodCurl`의 그 항목 · pub-3 · pub-4 · pub-5 = 404 `text/html`(Traefik 서명 아님 · 본문 = 가짜 HTML + `$script:needle`) · 나머지 = 오늘 꼴)
  - 새 사례 C17 「after T080 G2, before T081」 → `11 passed, 7 failed, 4 skipped` · pub-3–5 `[gate] until T081 (provider identity-admin absent — Authentik 404 for GET <url>)` 정확 문구 · 그 밖 id = 표 그대로
  - C18 「same as C17 but `$ProviderPending = $false`(픽스처 사본의 상수만 바꿈)」 → pub-3–5 `[product] 404 for GET <url> is not the Traefik no-router signature (<불일치>)`
  - C19 「G2 응답 + Ingress 목록 조회 실패(ing-1 [env])」 → pub-3–5는 `[gate] until T081`이 아니다(ing-1 확인 없이 대기 판정 0 — 기존 `[product]` 꼴)
  - S02 상수 고정에 `ProviderPending` · `ProviderPendingTask` 추가 · C02(After T080–T082)는 그대로(provider 경로 200 — 표식 무관)
  - (r1 — 〔A-10〕) **S01-1 보정**: 머리 주석 필수 문자열 목록(:1094)에 `'11 passed, 7 failed, 4 skipped'` · `'ProviderPending'` · `'until T081'`을 더한다. `'6 passed, 12 failed, 4 skipped'`는 그대로 둔다 — 머리 표가 「T080 G2 전」 요약 줄을 남기고 「G2 뒤 · T081 전」 줄을 더하는 꼴이라 둘 다 있다
  - 이 단계에서 C17 · S01-1 · S02가 빨강(대기 판정 부재 · 머리 문자열 부재 · 상수 부재)임을 기록
- 그다음 `tests/platform/identity.tests.ps1`
  - 상수(:126 근처): `$ProviderPending = $true` · `$ProviderPendingTask = 'T081'`(T081이 `$false`로 바꾼다 — `$FgaPendingIds` 선례 :132)
  - pub-3 · pub-4 · pub-5만 `Get-ProviderRouteCheck`(새 함수)를 거친다: `Get-AuthRouteCheck`가 `[product] 404 …`를 낼 자리(:548)에서 `$ProviderPending`이고 `$script:ing.ok`이면 `[gate] until $ProviderPendingTask (provider identity-admin absent — Authentik 404 for GET <url>)`(기존 `[gate]` 문구의 `—` 꼴 — :547 · :752). pub-1 · pub-2 · xchg-0은 바꾸지 않는다
  - 머리 주석 표(:41–69): 「오늘 기대」 열을 「T080 G2 전(2026-12-03 관찰)」으로 이름만 바꿔 남기고(끝 줄 `6 passed, 12 failed, 4 skipped` 그대로) 「G2 뒤 · T081 전」 열 · 끝 줄 `11 passed, 7 failed, 4 skipped`를 더한다(이 설계 §1-2)
- 초록: 짝 하네스 `N passed, 0 failed` × 2(N = 475 + 새 단언 수 — 빌더가 고정해 bn에 적는다)

### D13 빌더 · 리뷰 · 커밋 · tick

- 빌더(opus 고정 · 커밋 0 · 컨트롤러가 파일 이름으로 스테이징)
  - B1 infra-builder — gitops PR-A(worktree `gitops-a` · D5-5 조각 ⓪–④)
  - B2 infra-builder — 모노레포 블록 일곱(r2 — 블록 RV) + 모의 하네스 + 블록 README + 런북 §3 T080 초안(D7 · 조각 ⓐ–ⓔ — D7-9)
  - B3 infra-builder — identity 하네스 보정(U-1 (나) — D12 · t077 D 「② T078 = infra-builder」 선례 — t077-design.md:340 · 〔A-23〕 ⑤)
  - B4 infra-builder — gitops PR-B · PR-C(작다 — 한 디스패치 · D5-5 조각 ⑤)
- 빌더 지시문에는 과제 줄(tasks:216) · 이 설계의 해당 절만 준다(전체 spec · plan 금지 — CLAUDE.md). (r3 — P-43 c) 증거 r0–r3의 탐침 파일은 **대조용**이다(렌더 사실 대조 — 구현 참조가 아니다 · 값은 D4가 정본 · D4 사본의 정본은 증거 r3). §5-4 「빌더 인계」에 항목이 있으면 그 빌더의 지시문에 해당 줄을 함께 준다.
- 리뷰(조각마다 · 2렌즈 + 경계)
  - 렌즈 A(설계 · 계약 대조): values ↔ D4-1 · 검사 ↔ 계약 「(T080)」 줄 · 사례 ↔ D5-4(조항 열) · 블록 ↔ D7 · 문구 ↔ §4-2
  - 렌즈 B(운영 · 보안 · 적대): 변이 생존 · 비밀 노출 경로(argv · 로그 · 파일 · 클립보드 · 픽스처) · 차트 함정(최상위 키 · automount 조건 · 리터럴 비밀 · envFrom · Service 노출 필드) · 블록 과도 상태 · 판정/쓰기 분리 · Ingress 엔트리포인트
  - 경계 `k8s-security`(gr:354 — `platform/` · `clusters/` 변경 PR마다)
- tick: §1-4 조건 → tasks.md T080 `[X]` → 커밋 ③ → push(사용자 확인). 학습 로그는 마감 날(여러 날이면 날마다) `content/tmp/003-t080/<YYYY-MM-DD>.md`(`.claude/rules/content.md`).

## 3. VD(검증 후 결정 — 기본값 + 잴 방법)

ID는 브리프 §4-8을 이어받았다. 기존 VD-T080-1(t073:2306)과 VD-T080-a(t077:359)는 그대로 쓴다.

| VD | 기본 가정 | 언제 · 누가 | 잴 방법 | 판정 · 어긋나면 |
|---|---|---|---|---|
| VD-T080-1 | Service 9000이 jt-*에서 닿는다 | 렌더(PR-A) · G1(L8 — 컨트롤러) · **T083**(실호출 — W-18) | 15.1 · `kubectl -n identity get svc authentik-server -o jsonpath='{.spec.ports}'` · T083 JWKS · revoke 호출 | 렌더 · 라이브 포트 = 9000 → T080 몫 끝 · 실호출은 T083으로 끝. 어긋나면 values(`servicePortHttp`) PR. 포트가 없으면 연결 거부보다 타임아웃일 수 있다(추론) |
| VD-T080-a | root config 키 `capabilities` · executor 200 JSON `component` · token GET 405 · `/` 리다이렉트 경로 꼴 · provider 경로 = Authentik 404(T081 전) | G2 직후(L15 — 컨트롤러) | `identity.tests.ps1` · 블록 V `g2` · (pub-5는 T081 뒤) | §1-2 표와 같으면 끝. 다르면 C-24 순서(짝 하네스 → 상수 → reach.ts → qs:94) · 승인 시험 상수면 diff를 사용자에게 보인 뒤 |
| VD-T080-oobe(r1 — P-8 · r2 — P-16 · P-27 · P-34 · P-37 · r3 — P-39) | bootstrap이 적용되면 OOBE가 닫힌다 · 누구도 먼저 OOBE를 마치지 않았다(r2 — 선점이 있어도 bootstrap 토큰은 블루프린트 발견 경로로 생길 수 있다 · 그래서 토큰 인식은 선점 배제가 아니다 — C-14) | G1(L8 — port-forward · L9 — S0) · G2(L15 — 공개) | 1차 `GET /` Location ≠ `/setup`(Setup 플래그만 본다 — ak `core/views/interface.py`:44–46) · 2차 `HEAD /setup` = 503(Setup 참 **또는** `initial-setup` 흐름 없음 — ak `core/setup/views.py`:44–49 · 503만으로는 판정하지 않는다) · worker에서 `Configuring`이 있는 가장 이른 컨테이너 로그의 bootstrap 판정(시작 ≥ 1 · 건너뜀 0 · invalid 0 · 적용 실패 0 — 첫 파드가 교체됐으면 S0로) · 블록 S0 OOBE 선점 탐지(akadmin email · is_active · internal 사용자 집합 · (r2) akadmin `login` 이벤트 0 — (r3 — P-39) 운영자의 첫 UI 로그인(U-3 (가) · (나) · L11) 전 · 그 뒤 S0는 표식 `JT_S0_UI_LOGGED_IN=1`로 `INFO`만) · (r2 — P-16) L9 블록 S0 `pre` 첫 호출(version GET)의 상태 코드를 기록한다(200 기대 · 401 · 403이면 STOP) | `/setup` 리다이렉트 · HEAD 200 · 「건너뜀」 ≥ 1 · S0 STOP이면 **G2 금지** · 멈추고 보고(원인 후보: bootstrap env 미적용 · worker 기동 실패 · OOBE 선점 — 보안 사건 여부와 재설치는 사용자). (r2 — P-37) 닫힌 질문: 익명 사용자는 internal 목록에 나오지 않는다(ak `core/api/users.py`:670–671 — 원문). 남은 추론: `login` 신호의 전제(OOBE는 끝에서 로그인 · bootstrap 적용과 API 토큰은 `login`을 만들지 않는다) — L9에서 0이면 뒤쪽이 라이브로 확인된다 |
| VD-T080-boot | 첫 migrate가 startupProbe(server 5 + 60 × 10 s ≈ 10분 · worker 30 + 60 × 10 s) · progressDeadline 600 s 안에 끝난다 | G1(L8) | Argo sync → Ready 시각 · 재시작 수 · 로그 패턴 시각(마이그레이션 시작 → 락 해제) | 재시작 0이면 끝. 반복이면 C-27(값을 바꾸지 않고 멈춤) → U-2 |
| VD-T080-migrate | owner 권한으로 첫 migrate가 끝난다(PG 18 · public 스키마 · 확장 필요 여부 = 근거 부족) | G1(L8) | 블록 V `g1` 로그 패턴(`permission denied` · `extension "`) 0 · Healthy(r1 — 패턴을 블록 V에 넣었다 · 〔A-12〕) | 어긋나면 멈춤 — DatabaseRole · Database 변경은 `platform/cnpg-databases` 범위(사용자 결정) |
| VD-T080-bp | 빈 CM 셋 마운트로 worker가 뜨고 블루프린트 오류 0 | G1(L8) | worker Ready · FailedMount 0 · 블록 V `g1` 블루프린트 오류 패턴(`failed to parse blueprint` · `invalid blueprint version`) 0 | 어긋나면 C-28 꼴 재검토(빈 키 하나 추가는 Q9 문면 밖 — 사용자 확인) |
| VD-T080-psa | restricted 수용 · 위반 0 | G1 머지 뒤 ≤ 1시간(L8) | `cluster.tests.ps1` np-7 · 이벤트 | 위반이면 거부 필드 → values PR |
| VD-T080-k8s | K8s 통합 꺼짐 | 렌더(PR-A) · G1(L8 · L9) | 15.2 · 15.13 · 블록 S0 `service_connections=0` · worker 로그 kube 접속 패턴 0 | 어긋나면 discover env · SA 확인 → values |
| VD-T080-tls(r1 — P-14) | verify-full이 Python · Rust 두 경로에서 실효다(Go 경로 — embedded outpost의 PG 세션 저장소 — 는 forward-auth에서 처음 쓰인다 → T084 첫 실측) | G1(L8 · L10) · T084(Go) | 기동 성공(verify-full 설정에서 연결 성립 = CA · SAN 검증 통과 — 검증은 클라이언트 쪽이라 서버 통계로 모드를 볼 수 없다) · 로그 인증서 오류 0 · psql `authentik_owner` 전부 `ssl = t` · (T084) Go 경로 연결의 같은 판정 | 어긋나면 host SAN · CA 마운트 → 멈춤 |
| VD-T080-conn | `max_connections` 100 안에서 여유(유휴 ≈ 6–12 · 최고 ≈ 15–30 — 추론) | G1(L10) · T085 E2E 중 · 24h | L10 쿼리를 `usename, application_name` 묶음으로 | 유휴 > 50이면 `WEB__WORKERS=1` 등 검토(T101) |
| VD-T080-mem | requests 512Mi · limits server 1Gi · worker 1.5Gi | G1 직후 · 24h · 7d(T097 측정 · T101 교정과 합침) · 첫 롤아웃 | `kubectl top pod -n identity` · `kubectl top node` · 롤아웃 때 노드 A | OOMKilled 또는 노드 A > 9 GiB(plan A14) → Q8 다시 여쭘(바꾸면 「(T080)」 줄 ⑫ 먼저) · `WEB__WORKERS=1` 전후 |
| VD-T080-retention(r1 — P-4 · r2 — P-33) | 시스템 설정으로만 바뀐다 · 새 이벤트부터 90일 | G1(L9) | 블록 S1 되읽기 `days=90` + 블록 S0 `post`의 `newest` 분류(`d90` 기대) + `pre` · `post`의 `events_365d`(설정 전 이벤트 수 — §0-5 #16) | `newest=d365`가 두 번이면 그 출력만 보류(PATCH가 이벤트를 만들지 않았을 수 있다 — 추론) · (r2 — P-33) `newest`는 `configuration_warning`(만료 30일 고정)을 뺀 가장 새 이벤트 · `other(<n>d)`도 INFO로 보류 · 설정이 안 바뀌면 U-3 · 수 = 〔80-6〕 |
| VD-T080-baseurl | env 씨앗으로 UI 설정 `base_url` = `https://auth.joshuatech.dev` | G1(L9) | 블록 S0 `pre` 판정 줄 | 빈 값이면 블록 S1이 PATCH(폴백) — 사실 기록 |
| VD-T080-pf | port-forward로 관리 UI 로그인이 된다 | G1(L11 — 선택) | 운영자 브라우저(비밀번호는 블록 RV가 클립보드에 잠시 올린다 — r2 · P-20) | 기록만(TOTP는 선택) |
| VD-T080-ip(r1 — P-9 · P-10 · r2 — P-24) | IP 축 불신(갈래 미정) | L1(사전 — Traefik 쪽) · G2 직후(L16) · K3s v1.36.7(klipper-lb 판 올림) 적용 뒤 한 번 더 | L1 블록 V `ip-probe` → `ip`(r2 — P-24) · L16 블록 P `judge pre` → `probe` → 블록 V `ip` → `judge post` — 모두 분류만 | 갈래 → Q6(L17) · (나)면 U-4 |
| VD-T080-https | 신뢰 프록시에서 `X-Forwarded-Proto`가 반영된다 | G2(L15) | 블록 V `g2` — `GET /` Location이 상대 경로이거나 `https://auth.joshuatech.dev/…` | http 스킴이면 멈춤(신뢰 CIDR · Traefik 헤더) |
| VD-T080-edge | 오리진 응답(≠ 52x) | G2(L15) | `GET https://auth.joshuatech.dev/` | 52x면 G2 되돌리기 판단(README §5) |
| VD-T080-adminpath | 정규화 변형도 Access가 막는다(낮은 우선) | G2(L15) | D11 변형 넷 · (r1 — P-13) 옆에 사실 한 줄: 내부(jt-* 파드 → svc 9000) 경로는 Access 밖이다(측정 아님 · R-5) | 관리 셸이 열리면 즉시 보고(Access 경로 설계 — T011 범위) |
| VD-T080-dig(r1 — P-11 · r2 — P-29 · P-37) | PR을 열 때 · 머지 직전 이미지 digest = `1675a017…e7f7` · attestation **있음**(실측 2026-12-03 — 인덱스 digest 1건 · SLSA provenance v1 · `goauthentik/authentik` `.github/workflows/release-publish.yml` @ `refs/tags/version/2026.8.7` — §0 기준) · 차트 index digest = `6308b057…97bf` | PR-A 작성 · L6 · L7 · L13 | ghcr 매니페스트 HEAD(익명) · 차트 index.yaml · 운영자 `gh attestation verify … --repo goauthentik/authentik --signer-workflow goauthentik/authentik/.github/workflows/release-publish.yml --source-ref refs/tags/version/2026.8.7 --deny-self-hosted-runners`(r2 — P-37: 세 플래그는 gh 2.93.0 원문으로 확인했다 — 운영자 `gh --version`이 2.93.0이면 플래그 질문은 닫힌다 · 다르면 그 판의 `--help`로 확인하고, 없으면 같은 뜻의 `--cert-identity`를 쓰고 기록) · 렌더 digest = `AK_IMAGE_PINS`(15.5 — r2 · P-29) | 다르면 멈춤 — 판 · digest 다시 결정(태그 교체 — 〔브리프 §4-2〕) · attestation 실패 = 머지 금지 |
| VD-T080-rl | (Q6 = A일 때만) 표현식이 수락된다 | L18 | plan 1 change in-place · 0 destroy · apply 성공 · Security Events에서 executor 경로 매칭 관찰(부하 시험 0) | apply 거부면 계약 · 표현식 재검토 |
| VD-T080-rbac(r3 — P-47) | K3s 묶음 Traefik의 ClusterRole이 전 ns `secrets` get · list · watch를 갖는다(상류 traefik-helm-chart `templates/rbac/clusterrole.yaml` — `rbac.enabled && !rbac.namespaced` · 모노레포 `infra/bootstrap/traefik-config.yaml`에 rbac 덮어쓰기 0 · 추론) | L0(운영자 — agent-view는 `get clusterroles` 권한이 없다 · 검증 B 실측) | `kubectl --kubeconfig <관리자 kubeconfig> get clusterrole -o name`에서 Traefik 것을 골라 `-o yaml`의 rules 가운데 core `secrets`의 verbs만 기록(이름 · verbs만 — 쓰기 0) | **기록만**(결정 Q4 불변) — R-1 · D6 · 〔80-5〕의 「Traefik(추론)」을 실측으로 바꾼다(마감 커밋 ③). 권한이 없으면 그 사실을 적고 목록에서 뺀다 |
| VD-T080-hash(r1 — P-14) | — | — | — | **해당 없음**(Q4 — 평문 bootstrap · 해시 생성 경로가 필요 없다). 2026.11 breaking(비밀번호 = 인증기 장치 · 재적용 경로)과 bootstrap env의 관계는 **미확인**이다 — 2026.11로 올리기 전에 잰다(T116 · README §6 · §5-3 ② — 그때 Q4 bootstrap 유지와의 충돌 여부를 함께 여쭌다 · 〔A-18〕) |

## 4. 문서 · 계약 · 규칙 보정 목록

### 4-1. 지금(T080 — 표식 「T080 보정 <날짜>」)

- `<날짜>` = 커밋 ① 날짜. 커밋 ②′의 Ingress 단계 보정은 「T080 보정 <날짜′>」(`<날짜′>` = 커밋 ②′ 날짜) · Q6 답 보정은 「T080 보정 <날짜″>」(커밋 ③-pre 또는 ③ 날짜) — t091:1085 선례(「`<날짜>` = 커밋 n 날짜」 · 〔A-22〕 ⑤). (r2 — P-36) 허용 목록 표의 새 행은 그 표의 꼴 「(T080 <날짜> — …)」를 따른다(같은 표의 기존 행 「(T052 — …)」 · 「(T055 2026-10-16 — …)」 — 새 행이라 「보정」을 붙이지 않는다).

| 파일 | 바꾸는 것 | 커밋 |
|---|---|---|
| gr §validate.yml 4 「(T047) 차트 저장소 허용 목록」 표 | 행 `authentik` | ① |
| gr §validate.yml 4 | 새 줄 「(T080) `platform/authentik` 렌더」(검사 15 AK 정본 · 단계 표식 둘) | ① |
| gr §validate.yml 4 「(T080)」 줄 | Ingress 단계 `g1` → `g2`(§4-2 ⑦) | ②′(PR-B를 열기 전) |
| hna:25 · :45 | 공개 경로 열거 · 보상 통제 공백(RL · G2–T081) · 받아들인 위험(C-16) | ① |
| hna:45 | Q6 답에 맞춘 문장(§4-2 ⑧ — 답이 무엇이든) | ③-pre(A) · ③(B · C) |
| np:112 | 용도 칸에 「Authentik 업데이트 확인」(정책 변화 0 — §4-2 ⑥) | ① |
| bn | 「## T080」 머리(경과 · 결정 요약 · 이어받는 대기 목록 한 줄 — C-23) · 결과 절 | ① · ③ |
| `docs/runbooks/bootstrap.md` | §3 T080 절차(창 C · D · L-단계 · 블록 · 판정 셋 · 실패 갈래 · (r2 — P-20) 「akadmin 로그인 · TOTP 등록 · 교체 때 비밀번호는 블록 RV가 클립보드에 잠시 올린다(화면 · 기록 0 · 클립보드 기록 · 동기화가 켜져 있으면 멈춘다)」 · (r3 — P-46) 「토큰을 붙여 넣는 블록(R · W · RV · S0 · S1 · P)은 모두 같은 클립보드 점검으로 시작한다」 · 「RV를 창 닫기로 끝냈으면 `Set-Clipboard -Value $null`」 · (r3 — P-39) 「UI 로그인은 S0 `pre`가 `login=0`으로 PASS한 뒤에만 · 그 뒤의 S0는 `$env:JT_S0_UI_LOGGED_IN='1'`」) · §4 T080 기록 칸 · :370 · :374 엣지 판정 문구(W-14) | ② · ③ |
| `tests/platform/identity.tests.ps1` · `tests/scripts/identity-tests.tests.ps1` | U-1 (나) · (다)일 때 D12(S01-1 포함 — (다)면 그 꼴로 다시 적은 D12 · r3 — P-43 d) | ②′ |
| qs:94 · `e2e/lib/reach.ts` | VD-T080-a가 어긋날 때만 | ③ |
| tasks.md | T080 `[X]` | ③ |
| `content/tmp/003-t080/` | 학습 로그 | ③ |
| (Q6 = A) `infra/cloudflare/security.tf` | 표현식 확장 — hna:45 · 〔80-16〕 문구가 먼저(계약 먼저 · infra.md:10) | ③-pre(L18) |

- 바꾸지 않는 것: spec · plan · tasks 문면 · dm · np 정책(:112 용도 칸 밖) · iaa(:17이 이미 「T080이 `servicePortHttp: 9000`을 둔다」) · `infra/bootstrap/traefik-config.yaml` · `tests/infra/traefik-config.tests.ps1`(W-17) · 에이전트 파일.

### 4-2. 새 문장 원문 초안(r1 — P-1 · P-5 · P-6 · P-7 · P-12 · P-14 · r2 — P-17–P-19 · P-21 · P-22 · P-26 · P-28–P-31 · P-36 · r3 — P-38 · P-40 · P-41 · P-43 · P-44 · P-45 · P-47–P-49 · 확정 — P-50–P-52)

**① gr 허용 목록 표 — 새 행**(gr:307 뒤 · 〔A-22〕 ③ — 판 · 미래 PR 언급 없음 · (r2) 방향어는 실물 순서대로 — 「(T080)」 줄은 이 표보다 **위**(gr:284 자리)다 · P-21 / 표지는 이 표의 꼴 「(T0nn <날짜> — …)」 · P-36)

```markdown
     | `authentik` | `https://charts.goauthentik.io` | `platform/authentik`(T080 <날짜> — HTTPS helm repo라 `oci://`를 붙이지 않는다 · 차트 불변식은 위 「(T080)」 줄) |
```

**② gr §validate.yml 4 — 새 줄**(「(T046)」 두 줄 뒤 — gr:284 자리 · (T047) 형식별 정책 · 허용 목록보다 위다 · (확정 — P-51) ③ 끝에 `lifecycle` · 프로브 처리기 한 마디 · (확정 — P-50) ④ 끝에 `target` 키 한 마디 — 〔VB3-1〕 · 〔VA3-1〕 · 〔VB3-2〕)

```markdown
   - (T080 보정 <날짜>) **`platform/authentik` 렌더(검사 15 AK)**: Authentik 차트는 기본값이 PSA restricted · 최소 권한 · 비밀 분리와 어긋나고(securityContext `{}` · SA/Role/ClusterRole · Service 80 · `authentik.*` 값이 통째로 차트 Secret env가 된다 · `envFrom` · Service 노출 필드 · 볼륨을 values 그대로 붙인다) `values.schema.json`이 없어 하위 키 오타가 조용히 무시된다(렌더 실측 — 설계 `design/t080-design.md` D4-6). 그래서 렌더 결과를 본다: ⓪ **fail-closed** — 렌더 실패(차트 가드 포함) · Deployment `authentik-server` · `authentik-worker`가 없거나 둘 이상 · yq 추출 실패 · 저장소 루트에서 이 렌더에 Deployment가 없음 · kustomization에 authentik 차트 항목이 있으면 그 판의 차트 tgz(그 repo `index.yaml`의 `urls`에서 `https://`로만 받는다 — 상대 URL은 repo URL 기준으로 푼다 · `https://`가 아니거나 받지 못하면 실패) sha256이 `tests/validate.sh`의 기록값(판 = sha256 — 판 올림 PR이 한 줄 더한다 · 값은 이 줄에 적지 않는다)과 같다. 렌더의 나머지 객체는 ⑩이 정확 집합으로 본다. 부분 트리(픽스처)에서 Deployment가 없으면 대상 없음(⑪은 따로 본다) ① 렌더의 모든 Service는 `spec.type` = `ClusterIP`(또는 빈 값) · `externalIPs` · `loadBalancerIP` · `loadBalancerSourceRanges` · `externalTrafficPolicy` · `nodePort` 없음 · Service `authentik-server`는 정확히 하나이고 포트 = 정확히 `http` 9000 → targetPort 9000과 `https` 443 → 9443(contracts/identity-admin-api.md §호스트 · network-policy.md 포트 각주) ② 렌더 전체의 ServiceAccount · Role · RoleBinding · ClusterRole · ClusterRoleBinding 0 · 두 Deployment의 `automountServiceAccountToken: false` · `serviceAccountName`은 없거나 `default` ③ 두 Deployment 파드 securityContext `runAsNonRoot: true` · `seccompProfile.type: RuntimeDefault`, 모든 컨테이너 `allowPrivilegeEscalation: false` · `capabilities.drop` ∋ `ALL` · `runAsNonRoot: true` · `seccompProfile.type: RuntimeDefault` · `privileged` 아님 · `capabilities.add` 없음 · 파드 `hostNetwork` · `hostPID` · `hostIPC` 아님 · 컨테이너 `hostPort` 없음 · Deployment마다 컨테이너는 정확히 하나(`authentik-server` = `server` · `authentik-worker` = `worker`)이고 initContainers 없음 · `command` 없음 · `args` = `server` / `worker`(아래 「두 주 컨테이너」 = 이 둘이다) · 주 컨테이너에 `lifecycle` 없음 · 프로브 셋(startup · liveness · readiness)은 모두 있고 처리기는 렌더 실측 꼴 그대로다(server = `httpGet` — 키는 `path` · `port`뿐 · 포트 이름 `http` · 경로 startup · liveness `/-/health/live/` · readiness `/-/health/ready/` / worker = `exec` `ak healthcheck`) — 지연 · 주기 · 임계 같은 시간 값은 묶지 않는다 ④ 비밀: 차트 Secret `authentik`의 키 집합은 `tests/validate.sh`의 기록값 가운데 그 차트 판의 행(판 = 키 목록 — 판은 ⑤와 같은 `helm.sh/chart` 라벨에서 읽고, 그 판 행이 없으면 실패 · 판 올림 PR이 새 판 렌더로 한 줄 더한다 · 차트 기본 키의 이름은 이 줄에 적지 않는다)과 정확히 같다 — 판을 바꾸지 않고 키 집합을 바꾸는 values `authentik.*` 변경(예: 신뢰 프록시 CIDR)은 이 줄에 그 키 이름을 먼저 적는다(차트 기본 키 밖의 더함 · 뺌만 — 지금 없음). 그 키 이름에 `SECRET_KEY` · `PASSWORD` · `TOKEN` · `BOOTSTRAP`(대소문자 무시) 0 · `stringData` 없음 · 렌더 ConfigMap의 키 이름에도 그 낱말 0 · 컨테이너 env에서 이름에 `SECRET_KEY` · `PASSWORD` · `TOKEN`이 든 항목은 `valueFrom.secretKeyRef`만(리터럴 `value` 금지 · `optional: true` 금지)이고 그 Secret은 같은 렌더 ExternalSecret의 `target.name`이며 `authentik`이 아니다 · secretKeyRef를 쓰는 env는 아래 넷 가운데서만이고 짝이 정해져 있다(bootstrap 단계 `none`이면 앞 둘) — `AUTHENTIK_SECRET_KEY` ← `authentik-secret-key`/`secret_key` · `AUTHENTIK_POSTGRESQL__PASSWORD` ← `authentik-db-owner`/`password` · `AUTHENTIK_BOOTSTRAP_PASSWORD` ← `authentik-bootstrap`/`bootstrap_password` · `AUTHENTIK_BOOTSTRAP_TOKEN` ← `authentik-bootstrap`/`bootstrap_token` · `AUTHENTIK_SECRET_KEY` · `AUTHENTIK_POSTGRESQL__PASSWORD`는 두 주 컨테이너에 secretKeyRef로 정확히 한 번씩 · 컨테이너마다 `envFrom` = 정확히 [secretRef `authentik`] · bootstrap은 **단계 표식**(`AK_BOOTSTRAP_PHASE`)대로 — 지금 `worker-only`(Secret `authentik-bootstrap`을 가리키는 참조는 렌더의 모든 파드 가운데 worker에만 · server env에 `AUTHENTIK_BOOTSTRAP_*` 0 · worker의 `AUTHENTIK_BOOTSTRAP_*` = 정확히 `_EMAIL` · `_PASSWORD` · `_TOKEN` 각 한 번 · `bootstrap_password` · `bootstrap_token`을 읽는 ExternalSecret은 아래 표의 `authentik-bootstrap` 하나 · 사용자 결정 2026-12-03(`design/t080-design.md` §0-1 Q4) — 개발 마무리까지 받아들인 위험), T116이 이 줄을 먼저 고쳐 `none`(`AUTHENTIK_BOOTSTRAP_*` · `authentik-bootstrap` 참조 0 · 아래 표에서 `authentik-bootstrap` 행을 뺀다)으로 바꾼다 · ExternalSecret 내용은 정확히 다음 표다(비밀 아님 — 이름 → `target.name`: `data` 순서대로 secretKey ← remoteRef.key · property): `authentik-db-owner` → `authentik-db-owner`: `password` ← `platform/db/authentik/owner` · `password` / `authentik-secret-key` → `authentik-secret-key`: `secret_key` ← `platform/authentik` · `secret_key` / `authentik-bootstrap` → `authentik-bootstrap`(bootstrap 단계 `worker-only`일 때만): `bootstrap_password` ← `platform/authentik` · `bootstrap_password`, `bootstrap_token` ← `platform/authentik` · `bootstrap_token` — `data` 항목 키는 `secretKey` · `remoteRef`뿐 · `remoteRef` 키는 `key` · `property`뿐(property를 빼거나 키 이름이 아닌 식으로 두면 ESO가 kv 비밀 전체 또는 식의 결과를 한 값으로 넣는다) · `dataFrom` · `target.template` 없음 · `target` 키는 `name` · `creationPolicy`(`Owner`)뿐 ⑤ 모든 컨테이너 image = `ghcr.io/goauthentik/server:<차트 판>@sha256:<64자리 소문자 hex>`(차트 판 = Deployment 라벨 `helm.sh/chart`의 판 = `helmCharts[].version`) · digest는 `tests/validate.sh`의 기록값(판 = digest — 판 올림 PR이 한 줄 더한다 · 값은 이 줄에 적지 않는다)과 같다 ⑥ 두 주 컨테이너(③ — initContainers 없음) env에 `AUTHENTIK_POSTGRESQL__SSLMODE=verify-full` · `AUTHENTIK_POSTGRESQL__SSLROOTCERT=/etc/pg/ca.crt` · `AUTHENTIK_OUTPOSTS__DISCOVER=false`가 정확히 한 번씩 · `AUTHENTIK_POSTGRESQL__CONN_OPTIONS`는 env에도 차트 Secret에도 없음 · `/etc/pg`에 Secret `pg-main-ca` 볼륨이 읽기 전용으로 마운트 · 주 컨테이너 env 이름은 정확히 server = `AUTHENTIK_POSTGRESQL__SSLMODE` · `AUTHENTIK_POSTGRESQL__SSLROOTCERT` · `AUTHENTIK_POSTGRESQL__PASSWORD` · `AUTHENTIK_SECRET_KEY` · `AUTHENTIK_OUTPOSTS__DISCOVER` · `AUTHENTIK_WEB__BASE_URL` · `AUTHENTIK_DISABLE_STARTUP_ANALYTICS`, worker = 그 일곱 + bootstrap 단계 `worker-only`면 `AUTHENTIK_BOOTSTRAP_EMAIL` · `_PASSWORD` · `_TOKEN` — 이름마다 한 번(그 밖 env 0) ⑦ 두 Deployment `nodeSelector` = 정확히 {`role: platform`} ⑧ 두 Deployment 어노테이션 `reloader.stakater.com/auto: "true"` · `argocd.argoproj.io/sync-wave: "1"` ⑨ worker의 ConfigMap 볼륨이 가리키는 ConfigMap이 같은 렌더에 있다 ⑩ 렌더 객체(group, kind, 네임스페이스, 이름)는 정확히 ConfigMap `ak-bp-core` · `ak-bp-providers` · `ak-bp-events` · Deployment(`apps`) `authentik-server` · `authentik-worker` · Service `authentik-server` · Secret `authentik` · ExternalSecret(`external-secrets.io`) `authentik-db-owner` · `authentik-secret-key`(bootstrap 단계 `worker-only`면 + `authentik-bootstrap`)와 아래 Ingress(`networking.k8s.io`)이고, 모두 네임스페이스 `identity`다(네임스페이스가 없거나 다르면 실패) — 같은 객체는 한 번 · 그 밖 객체 0(차트 부가물 · `additionalObjects` · 패치로 생긴 것 포함) · Ingress 수는 **단계 표식**(`AK_INGRESS_PHASE`)대로 — 지금 `g1`(0) · T080 G2 PR 전에 이 줄을 먼저 고쳐 `g2`(정확히 1)로 바꾼다 — 있으면 이름 `authentik` · spec 키는 정확히 `ingressClassName` · `rules` · `ingressClassName: traefik` · host `auth.joshuatech.dev` 하나 · 경로 `/` Prefix 하나 · 백엔드 `authentik-server` 포트 이름 `http` · 어노테이션 키는 정확히 `traefik.ingress.kubernetes.io/router.entrypoints`(`websecure`)와 `traefik.ingress.kubernetes.io/router.tls`(`"true"`) 둘 · `spec.tls` 없음 ⑪ (저장소 전체 렌더) store `vault-platform` ExternalSecret의 키(`data[].remoteRef.key` · `dataFrom[].extract.key`)에 빈 마디 · `.` · `..` 마디가 있으면 위치와 무관하게 실패하고, 키는 정규화한 뒤 비교한다 — `platform/authentik`(· 그 아래 경로)을 읽는 것은 `platform/authentik` 렌더에만, `platform/db/authentik/owner`를 읽는 것은 `platform/cnpg-databases` · `platform/authentik` 렌더에만 있다(data-model.md §8 소비자 열) · 이 경로(· `platform/authentik` 아래 경로)를 `dataFrom`(`extract`, 또는 경로가 없거나 이 경로의 접두인 `find`)으로 잡는 ExternalSecret 0 ⑫ 두 Deployment `replicas` 1 · 주 컨테이너 requests = cpu `100m` · memory `512Mi` · limits = memory `1Gi`(server) · `1536Mi`(worker) · CPU limit 없음(tasks T080 문면 · 사용자 결정 2026-12-03(`design/t080-design.md` §0-1 Q8) — 바꾸면 이 줄을 먼저 고친다) ⑬ 파드 볼륨과 마운트는 정확히 다음뿐이다(렌더 실측): 두 Deployment = 볼륨 `pg-ca`(Secret `pg-main-ca`) · 주 컨테이너 마운트 `pg-ca` → `/etc/pg`(읽기 전용) / worker만 더해 볼륨 `blueprints-cm-ak-bp-core` · `blueprints-cm-ak-bp-providers` · `blueprints-cm-ak-bp-events`(ConfigMap `ak-bp-core` · `ak-bp-providers` · `ak-bp-events`) · 마운트 → `/blueprints/mounted/cm-ak-bp-core` · `/blueprints/mounted/cm-ak-bp-providers` · `/blueprints/mounted/cm-ak-bp-events`(`readOnly` 키 없음 — 차트 렌더 그대로) — `subPath` 없음 · 그 밖 볼륨 · 마운트 0(projected ServiceAccount 토큰 · hostPath · emptyDir · 다른 Secret · CA 경로를 덮는 마운트 0). 이 줄이 정본이고 `tests/validate.sh`의 `AK_*` 상수가 사본이다(차트 tgz · 이미지 digest · 차트 Secret 키의 기록값만 계약 밖 코드 기록이다 — 아래 허용 목록 문장 「차트 올림은 계약 변경이 아니다」).
```

**③ hna:25 — 비고 칸 끝에 덧붙임**(〔A-1〕 · 〔A-22〕 ② · §0-5 #13 명시 확인 · (r3 — P-38) 끝 문장은 :45로 넘기는 꼴 — Q6 = A일 때 ⑧ (A)가 :25를 따로 고치지 않는다 · 〔VA2-1〕)

```markdown
(T080 보정 <날짜>) 이 행의 공개 경로는 대표 경로다 — Ingress가 `/` 전체(`platform/authentik/ingress.yaml`)라 `/if/admin/*`(Access) 밖의 모든 경로가 공개다: `/source/oauth/callback/*`(소셜 콜백 — T081) · `/static/*` · `/ws/*` · `/-/health/*` · `/setup`(설정이 끝나면 HEAD 503) · 그 밖의 경로(예: `/outpost.goauthentik.io/*` — `/` 전체라서 열려 있다). 대상 = Ingress `authentik` → Service `authentik-server` 9000. 「Authentik 자체 보호(Reputation 정책·MFA)」는 T081 블루프린트 뒤에 선다 — G2부터 T081까지의 보상 통제는 아래 「보상 통제:」 줄의 T080 보정 문장대로다(사용자 결정 2026-12-03(`design/t080-design.md` §0-1 Q7) — 받아들인 위험).
```

**④ hna:45 — 「보상 통제: …」 문장 뒤에 덧붙임**(〔A-1〕 · 〔B-12〕 · 〔B-1〕 · 〔A-22〕 ① · ⑥ · r2 — P-22 범주어(〔VA-3〕) · P-19 사본 범위(〔VB-4〕) · r3 — P-47 읽는 주체(〔VB2-4〕) · P-38: ③ hna:25가 이 문장을 가리킨다 · 확정 — P-52: Traefik에 추론 표기(〔VA3-2〕 대안 — #15 문구는 그대로))

```markdown
(T080 보정 <날짜>) 이 Rate Limiting 표현식(`infra/cloudflare/security.tf`)은 경로 `/if/flow/*`(SPA)만 덮고 자격 제출 `POST /api/v3/flows/executor/*`는 덮지 않는다 — 확장 여부는 G2 직후 client IP 측정(T080 VD-T080-ip) 뒤 사용자가 정한다(사용자 결정 2026-12-03(`design/t080-design.md` §0-1 Q6)). 그때까지 자격 POST에 엣지 제한이 없다. 위 보상 통제 넷 가운데 G2부터 T081까지 서 있는 것은 Rate Limiting(`/if/flow/*` — SPA 경로만)뿐이다. `platform-admin` WebAuthn · Reputation 바인딩 · 서비스 계정 권한 한정은 T081 · T083 몫이다. 그 사이 관리 UI는 Access(`/if/admin/*`)에, 로그인은 강한 akadmin 비밀번호에 기댄다(같은 날 §0-1 Q7 — 받아들인 위험). 또 bootstrap API 토큰(만료 없음 · superuser 소유 · `kv/platform/authentik` `bootstrap_token`)이 개발 마무리(T116)까지 공개 `/api/v3` 앞에 살아 있다 — 사본은 Vault · K8s Secret(클러스터 전 Secret 권한 컨트롤러와 인터넷에 닿는 argocd-server · Traefik(추론 — T080 VD-T080-rbac)도 읽는다) · worker env · DB `authentik`(평문)과 그 CNPG 백업 · WAL(≈ 90일) · 플랫폼 백업(K3s 번들 ≈ 67일 · Vault 스냅샷 ≈ 90일)이고, 정리 이전 시점으로 복원하면 되살아난다(같은 날 §0-1 Q4 · 설계 §5-2). 셋 다 받아들인 위험이다(report).
```

**⑤ bootstrap.md:370 · :374 — 「443 생존 = edge `auth` 404」 · 「edge `auth` 404는 "장애 없음" 판정에만 쓴다」 자리(커밋 ③ · :374는 r2 — P-36 · (r3 — P-43 g) :374 초안은 줄 번호 대신 「위 판별표」 — :370이 그 런북의 「판별표」 bullet이다)**

```markdown
443 생존 = edge `auth` 404(T080 G2 전까지). (T080 보정 <날짜>) G2 뒤 `auth.`는 Authentik이 답한다 — 생존 판정 = 오리진이 만든 응답(`/` 302 · `/-/health/live/` 200 · 모르는 경로 = Authentik 404) · 52x 아님. Traefik no-router 404 서명(t076 D10)은 더는 `auth.`에서 나오지 않는다.
```

(:374 — 그 문장 끝에 덧붙임)

```markdown
(T080 보정 <날짜>) G2 뒤에는 위 판별표의 보정과 같이 「`auth.` 오리진 응답(302 · 200 · Authentik 404) · 52x 아님」을 "장애 없음"으로 읽는다.
```

**⑥ np:112 — 용도 칸**(〔A-21〕 · 정책 변화 0)

```markdown
| `identity` | 외부 | 443 | 소셜 로그인(github·google) · Authentik 업데이트 확인(T080 보정 <날짜> — 사용자 결정 2026-12-03(`design/t080-design.md` §0-1 C5) 「update check 기본 유지」 · 정책 변화 0) |
```

**⑦ gr 「(T080)」 줄 — Ingress 단계 보정**(커밋 ②′ · PR-B를 열기 전)

```markdown
… Ingress 수는 **단계 표식**(`AK_INGRESS_PHASE`)대로 — `g2`(정확히 1 — T080 보정 <날짜′> · 이전 문구 「지금 `g1`(0) · T080 G2 PR 전에 이 줄을 먼저 고쳐 `g2`(정확히 1)로 바꾼다」) — 있으면 …
```

**⑧ hna:45 — Q6 답 뒤**(C-26 · 답이 무엇이든 · ④의 「확장 여부는 … 사용자가 정한다 · 그때까지 … 엣지 제한이 없다」 두 문장을 바꾼다 — 〔A-14〕 · (r2 — P-22) (A)는 ④의 「… 서 있는 것은 Rate Limiting(`/if/flow/*` — SPA 경로만)뿐이다」도 바꾼다 · (r2 — P-36) 결정 날짜의 자리 = 커밋되는 build-notes 「T080 결과」의 Q6 줄 · (r3 — P-38) ③ hna:25는 이 :45 문장으로 넘기므로 (A) · (B) · (C) 어느 쪽도 :25를 고치지 않는다)

```markdown
(A) (T080 보정 <날짜″>) 사용자 결정 <날짜″>(build-notes 「T080 결과」 Q6): 표현식에 `auth.` `/api/v3/flows/executor/*`를 더했다(`infra/cloudflare/security.tf` — FR-023 문면 확장 · report 편차). 위 보상 통제 넷 가운데 G2부터 T081까지 서 있는 것은 Rate Limiting(`/if/flow/*` · `auth.` `/api/v3/flows/executor/*`)뿐이다. 이전 문구 「확장 여부는 … 사용자가 정한다 … 엣지 제한이 없다」 · 「… Rate Limiting(`/if/flow/*` — SPA 경로만)뿐이다」.
(B) (T080 보정 <날짜″>) 사용자 결정 <날짜″>(build-notes 「T080 결과」 Q6): 확장을 <조건 · 시점>까지 미룬다 — 그때까지 자격 POST에 엣지 제한이 없다(받아들인 위험 유지). 이전 문구 「확장 여부는 … 사용자가 정한다」.
(C) (T080 보정 <날짜″>) 사용자 결정 <날짜″>(build-notes 「T080 결과」 Q6): SP-2까지 확장하지 않는다 — 자격 POST에 엣지 제한이 없다(받아들인 위험 유지 · 보상 통제 = T081 블루프린트). 이전 문구 「확장 여부는 … 사용자가 정한다」.
```

### 4-3. 나중(그 과제와 함께)(r1 — P-2 · P-5 · P-13 · P-14 · r2 — P-19 · P-20 · P-37 · 확정 — P-52)

| 과제 | 넘기는 것 |
|---|---|
| T081 | 자리표시 CM 이름 셋(generator면 `disableNameSuffixHash: true` · 키 이름 deny 낱말 0) · `$ProviderPending` 끔(U-1 (나)) · pub-5 존폐(〔77-13〕 · W-10) · 흐름 약점 해소(`show_matched_user false` · 실패 5 · MFA 필수) · Reputation IP 축(브리프 Q11 — VD-T080-ip 결과) · 신뢰 CIDR을 좁히는 안의 자료(R-5) · UD-2 · UD-4 · UD-7c · UD-7a (ㄱ)(W-19) · UD-11 · D-4 항목(W-11) · 블루프린트 적용 꼴 = 마운트 + worker 파일 감시(dm:213 문면과 다름 — W-20) · Q6이 B · C로 미뤄졌으면 그 재검토 · akadmin 처분 금지 사항(아래 T083 행) · (확정 — P-52 · 〔VB3-3〕) 블루프린트 `!Env`로 bootstrap · SECRET_KEY · DB 비밀번호 env 이름(`AUTHENTIK_BOOTSTRAP_*` · `AUTHENTIK_SECRET_KEY` · `AUTHENTIK_POSTGRESQL__PASSWORD`)을 읽는 것 0(T081 검사 — 블루프린트 내용) — `!Env`는 worker env를 읽어 그 값을 DB 객체(→ API · UI)로 옮긴다(ak `blueprints/system/bootstrap.yaml`:12–15가 그 꼴로 bootstrap 둘을 읽는다) · 15 AK ⑥은 ConfigMap 키 이름만 본다(T080의 CM은 비어 있어 지금 영향 0) |
| T082 | 허용 목록 행(openfga) · render-diff 한도 재계산(C-10 공식) · validate job 시간 재확인 |
| T083 | VD-T080-1 실호출(W-18) · UD-3(platform-admin 소속 주체). **akadmin 비활성화는 넘기지 않는다**(r1 — P-2: 사용자가 정하지 않았다). 사실 기록: akadmin을 비활성화하면 bootstrap 토큰이 즉시 무효다(2026.8.7은 비활성 사용자의 토큰을 거부한다 — ak `api/authentication.py`:101–109) · 다시 켜거나 정리 이전 시점으로 복원하면 되살아난다. 그래서 비활성화는 Q4(개발 마무리까지 토큰 사용)를 T083에서 뒤집는다 — 원하면 **T083 전 사용자 질문 후보(Q4와 충돌)**. 금지: akadmin 삭제 · 쓸 수 없는 비밀번호로 바꾸기(OOBE initial-setup이 다시 열릴 수 있다 — 〔R1v M8〕 · 추론 · (r2 — P-37) 원문상 Setup 플래그가 참인 한 다시 열리지 않지만 보수적으로 둔다 — §5-2) |
| T084 | `secret-rotation.md` 매트릭스: `AUTHENTIK_SECRET_KEY`(세션 서명 + embedded outpost API 자격 — R-24 · 회전 = 세션 전부 무효 · 사고 때만) · bootstrap 둘(T116까지) · DB 비밀번호 ES 둘(data · identity) 경합 · forwardAuth 주소 `authentik-server.identity.svc:9000` · j3px 때문에 넓은 skip path 금지 · Go 경로(embedded outpost PG 세션 저장소) verify-full 첫 실측(VD-T080-tls) · identity NP 도착 쪽 podSelector를 server로 좁히는 안(np 계약 개정 — T084 또는 SP-2 · R-5) |
| T097 · T101 | VD-T080-mem 측정(T097) · 교정과 완화 적용(T101 — requests · limits · `WEB__WORKERS` — 바꾸면 「(T080)」 줄 ⑫를 먼저) |
| T098 | 로그 수집(`alloy-logs`)의 Authentik 요청 로그 위생(경로 · client IP · User-Agent — 〔B-16〕 ⑧) · UD-10 |
| T099 | DB 디스크 경보(jw8g 계열 — 경보 규칙 `PvcUsageHigh` · `NodeDiskLow`) · Authentik 파드 재시작 · NodeMemoryHigh(〔A-23〕 ⑦) |
| T106 · T114 | `rollback.md`(T106 생성 · T114 완성) — Authentik 스키마 비가역 · 스냅샷 3종 · DB 재생성 = `sub` 변경 · 정리 이전 시점 복원 주의(§5-2 6) · (r2 — P-19) 정리 이전 K3s 번들을 복원하면 ES · Secret `authentik-bootstrap`이 되살아난다 — 복원 뒤 다시 지운다(Application prune false라 Argo가 지우지 않는다) |
| T116 | §5-2 정리 표(6단계 포함 · 3단계 로그인은 블록 RV — r2 · P-20) · 단계 표식 `none` · `docs/runbooks/restore-drill.md`의 복원 주의 줄(§5 Vault 「복원 시점 이후 폐기한 토큰이 되살아난다」와 같은 꼴 · `tests/docs/restore-drill.tests.ps1` 함께) · 긴급 패치 절차 런북 · Renovate 경로(`renovate/*` 브랜치 · ruleset 예외) · readOnlyRootFilesystem 경화 **후보**(C6) · 운영자 비밀번호 관리자의 akadmin 항목 정리(사본 0이 규칙 — 두었다면) |
| `/finish` | report 위험 목록에 〔80-3〕 · 〔80-5〕(정리 끝 여부 · 복원 주의 조건 기한과 함께) · 〔80-14〕 · 〔80-n〕 편차 · bn 대기 목록의 「T080 bootstrap 정리(Q4)」 줄이 닫혔는지 |

## 5. 위험 · 인계 · 시점별 사용자 질문

### 5-1. 위험(받아들인 위험 · 남는 위험)(r1 — P-1 · P-2 · P-5 · P-12 · P-13 · P-14 · r2 — P-19 · P-22 · P-25 · P-26 · P-37 · r3 — P-38 · P-47)

| # | 위험 | 등급 | 대응 · 상태 |
|---|---|---|---|
| R-1 | **받아들인 위험(Q4)** — G2부터 개발 마무리까지 만료 없는 superuser API 토큰(bootstrap)이 공개 `/api/v3` 앞에 있다. (r1 — P-5) 사본 · 노출 경로: Vault kv(판 이력) · K8s Secret `authentik-bootstrap`(읽는 주체 — (r2 — P-19) 클러스터 전 Secret 권한 컨트롤러 ESO · cert-manager · CNPG operator(전 ns `pods/exec` — worker env도) · barman 플러그인(각 README 권한 표 — D6) · (r3 — P-47) 인터넷에 닿는 둘 — argocd-server(상류 `install.yaml` ClusterRole = 전 ns 전 리소스 get · delete · patch — 공개 호스트 `argo.` 뒤 · 원문)와 Traefik(K3s 묶음 차트 ClusterRole — 전 ns secrets get · list · watch · 추론 → VD-T080-rbac 기록) · Reloader SA(identity Role이 Secret 전부를 읽는다 — gitops `platform/reloader/kustomization.yaml`:29–31) · Argo 애플리케이션 컨트롤러(ClusterRole `*`/`*`/`*` — 원문 · D6) · 관리자) · worker env · **DB `authentik` 평문**(ak `core/models.py`:1179 — `key` TextField · 해시 아님) → CNPG 베이스 백업 · WAL(보존 30일 — `platform/cnpg-cluster/objectstore-oci-backups.yaml`:70 · 버킷 이전 판 60일 — `platform/cnpg-cluster/README.md`:266 → 최대 ≈ 90일 · 버킷 자격 `oci-s3-backup` · 운영자 OCI도 노출 경로) · (r2 — P-19) 플랫폼 백업 버킷(K3s 번들 = Secret과 그 복호 키 · ≈ 67일 / Vault 스냅샷 ≈ 90일 · 둘 다 age 암호화 · L5 `--pre-upgrade`는 블록 W 뒤라 bootstrap 둘이 들어간다 — D6). akadmin 비밀번호 = Vault · K8s Secret · worker env(평문) · DB(해시) → 백업. 정리(T116) 이전 시점의 DB · Vault · K3s 번들을 복원하면 토큰 · 옛 해시 · ES · Secret이 조용히 되살아난다 | 중(토큰 · 비밀번호 값이 새지 않는 한 악용 불가 — 강한 무작위 64자 · 48자. SECRET_KEY 유출은 따로 — R-24) | 값 출력 0 · agent-view Secret 읽기 0 · 토큰을 쓰는 것은 운영자 블록 S0 · S1 · P `judge`뿐 · kv 소비자 자리 = 15.11 · 정리 순서 §5-2(6단계 복원 주의) · report 〔80-5〕 · hna:45 문구 · §0-5 #15 명시 확인(결정 그대로 · 범위만 넓어짐) |
| R-2 | **받아들인 위험(Q6)** — 자격 POST(`/api/v3/flows/executor/*`)에 엣지 Rate Limiting 없음(G2 → Q6 답) | 중 | 8.7(jw8g 고침) · akadmin 강한 무작위 비밀번호(+ 선택 TOTP) — 무차별 대입은 무력하고 남는 것은 비밀번호 해시 비용 DoS다(비밀번호 단계마다 해시를 계산한다 — Q6 자료 · 〔B-16〕 ②) · 창을 짧게(Q6은 G2 직후) · report 〔80-3〕 |
| R-3 | (r1 — P-1 · r3 — P-38) **받아들인 위험(Q7)** — G2부터 T081까지 기본 흐름이 약하고 hna:45 보상 통제 넷 가운데 셋(`platform-admin` WebAuthn · Reputation 바인딩 · 서비스 계정 권한 한정)이 아직 없다 — MFA 검증 `not_configured_action=SKIP` · identification `show_matched_user=True`(열거). 넷 가운데 서 있는 것은 Rate Limiting(`/if/flow/*` — SPA 경로만)뿐이고, 그 사이 관리 UI는 Access(`/if/admin/*`)에, 로그인은 강한 akadmin 비밀번호(+ 선택 TOTP)에 기댄다 | 중 | 사용자 결정 Q7(G1 점검 직후 G2) · 사용자 = akadmin 하나 · T081이 흐름을 바꾼다 · 〔80-14〕 · hna:25 · :45 문구(§4-2 ③ ④ — (r2 — P-22) hna:45는 「넷 가운데 서 있는 것은 RL(`/if/flow/*` — SPA 경로만)뿐」 꼴 · (r3 — P-38) hna:25는 그 :45 문장으로 넘긴다) · (r2 — P-25) §0-5 #17 명시 확인(받아들인 범위가 Q7 질문 때 보인 대가보다 넓다) |
| R-4 | client IP 위조(맨 왼쪽 XFF) 또는 뭉침(자기 DoS) | 높음(T081 바인딩 뒤) | VD-T080-ip(L1 · L16) → Q6 · 브리프 Q11(T081 전) |
| R-5 | (r1 — P-13) 클러스터 안 경로 — identity NP `allow-from-apps`(gitops `platform/policies/policies-matrix.yaml`:257–272 — `podSelector: {}`)가 jt-dev · jt-prod의 **모든 파드**에서 identity의 **모든 파드**로 9000(· 8080)을 연다(server · worker 둘 다 9000 컨테이너 포트). 그래서 G1부터 관리 UI(`/if/admin/*`) · `/api/v3/*` · 로그인 POST에 Access · AOP · 엣지 RL 없이 닿고, 기본 신뢰 프록시가 사설 대역(ak `lib/default.yml`:52–58)이라 XFF로 Reputation(T081 IP 축) · 감사 로그 IP를 속일 수 있다. bootstrap 토큰이 새면 공개 호스트 없이도 이 길로 쓸 수 있다 | 중 | 기록 + 인계 — NP 도착 쪽 podSelector를 server로 좁히는 안(np 계약 개정 — T084 또는 SP-2) · 신뢰 CIDR을 좁히는 안 = 브리프 Q11 · T081 질문 자료 · VD-T080-adminpath 옆 사실 한 줄(D11). jt-* 파드는 우리 코드뿐이다(잔여) |
| R-6 | Traefik 관문 미충족이 길어져 G2 · T081이 늦는다 | 중 | Q1 후속 질문(§5-3 ①) |
| R-7 | 머지 = 배포 — 시드 없이 머지하면 ES SecretSyncedError → Degraded · 같은 리비전 재시도 없음 | 중 | 블록 R · W · C-13 ⑥ · README §0 · 증상표 |
| R-8 | 노드 A 메모리 — server 실사용이 requests보다 크고 롤아웃 때 파드 하나가 더 뜬다 | 중 | VD-T080-mem · Q8 limits · 15.12 · T097 · T101 |
| R-9 | DB 비밀번호 사본 둘(ES data · identity) 회전 경합 | 중 | T084 |
| R-10 | 스키마 비가역 — DB를 새로 만들면 모든 `sub`가 바뀌어 TenantMembership이 고아가 된다 | 중 | 스냅샷 3종 · README §5 「지우지 않는다」 · T106 · T114 |
| R-11 | G2 revert가 Ingress를 지우지 않는다(prune false) · 제거 객체 잔존 = argo-1 OutOfSync | 중 | README §5 · ingress.yaml 머리 주석 · 운영자 delete · 단계 표식 `g1` 되돌림 PR |
| R-12 | Renovate 사실상 수동 · FR-048 창과 긴급 패치 충돌 | 중 | C10 README §6 · T116 · GHSA를 사람이 본다 |
| R-13 | 보안 릴리스 직후 태그 교체로 공급망 혼란 | 낮음–중 | VD-T080-dig · attestation 필수(서명 주체 고정) |
| R-14 | render-diff · (r1) validate job 시간 초과(자기검사 +113 사례 — ≈ 24분 54초 / 30분 · 확정) | 낮음 | C-10 · D5-3 · D5-4(26분을 넘으면 같은 PR에서 한도 재계산) |
| R-15 | 보존 설정 전 이벤트 365일 잔존 | 낮음 | 블록 S0 `events_365d` 수 기록 · 〔80-6〕 · §0-5 #16 명시 확인(권고 = 수용) |
| R-16 | bootstrap 재적용 — env가 남은 채 판을 올리면(블루프린트 해시 변화) 지운 토큰 · akadmin · 그룹이 되살아난다 | 중 | (r1 — P-2) 정리 순서(§5-2 — env 먼저) · 금지: akadmin 삭제 · 쓸 수 없는 비밀번호(OOBE 재개 — 〔R1v M8〕 · (r2 — P-37) 원문상 Setup 플래그가 참인 한 OOBE는 다시 열리지 않지만 보수적으로 둔다 — §5-2). 참고 사실: akadmin이 비활성이면 재적용으로 생긴 토큰도 쓸 수 없다(ak `api/authentication.py`:101–109) — 그러나 비활성화는 이 설계가 정하지 않는다(§4-3 T083) |
| R-17 | `/data` 쓰기(readOnlyRootFilesystem 끔) · media 백업 없음 | 낮음 | SP-1 업로드 0 · C6 · T116 후보 |
| R-18 | (r1 — P-14) 2026.11 경로(판 건너뛰기 금지 · Base URL 필수 · 2026.11 breaking(비밀번호 = 인증기 장치 · 재적용 경로)과 bootstrap env의 관계는 미확인) · 8.x 지원 종료 ≈ 2027-02(추론) | 낮음 | 별도 과제 · README §6 · VD-T080-hash · §5-3 ②(2026.11을 고르면 Q4의 bootstrap 유지와 충돌 여부를 함께 여쭘) |
| R-19 | 블록 P의 실패 로그인 둘 → akadmin · 운영자 IP reputation −2(만료 86400 s) | 낮음 | 기록 · T081 정책 바인딩 전 |
| R-20 | 차트 고정 `enableServiceLinks: true` — ns identity Service의 env(`AUTHENTIK_SERVER_*` 꼴)가 컨테이너에 들어간다 | 낮음 | Authentik 설정 키(`AUTHENTIK_<K>__<SK>`)와 겹치지 않는다(추론) · 기록 |
| R-21 | (r1 — P-12) 차트 무결성 = 기록만(플랫폼 공통) — `.prov` 없음 · 차트 tgz attestation 없음(실측 404) · kustomize helmCharts는 digest를 받지 않는다 · 15.0의 tgz 대조는 CI에서만 돈다 → 같은 판 문자열 재푸시는 Argo repo-server 캐시가 빌 때 CI를 거치지 않고 들어온다 · (r2 — P-26) CI 렌더에 쓰인 차트(kustomize가 받은 것)와 15.0의 대조 사본(index.yaml `urls`에서 curl로 따로 받은 tgz)은 따로 받은 것이다 — 둘이 다를 틈은 기록만 한다(대조 사본을 렌더에 쓰는 안은 검사 1 순서를 바꾸므로 넣지 않았다 — 〔VB-15〕) | 낮음–중 | 15.0 tgz sha256(PR마다) · L6 · L13 index digest 재대조 · README §6(같은 판 재푸시 의심 때만 repo-server 재시작) |
| R-22 | (r1 — P-14 · 〔A-15〕 ①) 12-06 창(UD-13a — Argo CD 판 올림 · K3s) 직후 새 차트의 첫 렌더 · 적용 — 창에서 무엇이 바뀌었든(또는 advisory 판 v3.5.2 그대로든) PR-A를 머지한다 | 낮음–중 | C-13 ② 사후 확인 기록에 Argo CD 판 · Application 25 Synced/Healthy · 어긋나면 PR-A 머지 보류(사용자에게 알림) |
| R-23 | (r1 — P-14 · 〔A-15〕 ②) OOBE 창 — bootstrap env가 worker에만 있어 server Ready부터 worker의 `post_startup` bootstrap 적용 사이에는 Setup이 거짓이다. 그 사이 9000에 닿는 주체(jt-* 파드 — R-5 · G1 공개 경로 0)가 initial-setup으로 akadmin 비밀번호를 먼저 정할 수 있다(추론 — 〔브리프 §4-3〕) | 낮음 | G1은 공개 경로 0 · jt-* 파드는 우리 코드뿐 · 블록 V `g1` bootstrap 판정(`Tenant is already setup, skipping` = 0) · 블록 S0 OOBE 선점 탐지 → 어긋나면 STOP(G2 금지 · 사용자 판단) |
| R-24 | (r1 — P-14 · 〔A-15〕 ③) `SECRET_KEY` = 세션 서명 + embedded outpost API 자격 — Bearer 값이 `SECRET_KEY`와 같으면 관리형 outpost의 서비스 계정으로 인증된다(ak `api/authentication.py`:155–166). 유출 = 세션 위조 + outpost 서비스 계정 권한의 API 접근(만료 없음 · bootstrap 정리 대상 아님) | 중 | 값 출력 0 · 15.11(ES 자리) · agent-view Secret 0 · T084 `secret-rotation.md` 매트릭스 행(§4-3) · R-1 등급 문장 |

### 5-2. 인계 — bootstrap 정리(T116 · `/finish` — 순서 고정 · Q4)(r1 — P-2 · P-5 · P-14 · r2 — P-19 · P-20 · P-37)

| 순서 | 할 일 | 주체 | 확인 |
|---|---|---|---|
| 1 | gitops PR: `worker.env`의 bootstrap 셋(EMAIL 포함) · ES `authentik-bootstrap` 삭제 · 계약 「(T080)」 줄 단계 표식 `none` → vsh `AK_BOOTSTRAP_PHASE=none`(시험 먼저) | 빌더 · 운영자 머지 | CI(15.4 ⑦ `none`) · 롤아웃 |
| 2 | 남은 ES · Secret prune(prune false — `kubectl -n identity delete externalsecret authentik-bootstrap` → Secret GC) | 운영자 | 둘 다 사라짐 |
| 3 | Authentik 토큰 `authentik-bootstrap-token` 삭제 · **akadmin 비밀번호 교체**(결정 문면 — 새 값의 자리는 T116 설계 · 교체 전 로그인 비밀번호는 블록 RV가 꺼낸다 — r2 · P-20) · 운영자 비밀번호 관리자에 akadmin 항목이 있으면 정리(사본 0이 규칙 — C-7) | 운영자(UI · API) | 토큰 목록에 없음 · 새 비밀번호 로그인 |
| 4 | Vault `kv/platform/authentik`: `secret_key`만 같은 값으로 `kv put -cas=<현재 판>`(새 판) → 되읽기 해시 일치 → `kv destroy -versions=<이전 판들>` | 운영자(블록 X — T116 설계) | 이전 판 destroyed · ES `authentik-secret-key` SecretSynced |
| 5 | Vault 스냅샷 · 기록 · report 〔80-5〕에 「정리됨(날짜) — 복원 주의 조건부(정리일 + 가장 긴 백업 보존 ≈ +90일까지 — CNPG 30 + 60일 · Vault 스냅샷 30 + 60일 · K3s 번들 7 + 60 ≈ 67일 · r2 — P-19)」 | 운영자 · 컨트롤러 | — |
| 6 | (r1 — P-5) **복원 주의** — 정리 이전 시점으로 DB를 복원하면(T106 · T114 rollback · restore-drill PITR · 재해 복구) bootstrap 토큰 · 옛 akadmin 비밀번호 해시가 되살아난다 → 복원 직후 토큰 삭제 · akadmin 상태(비밀번호 · `is_active`) 확인. 정리 이전 Vault 스냅샷을 복원해도 kv 이전 판이 되살아난다 → 복원 뒤 4단계 다시. (r2 — P-19) 정리 이전 **K3s 번들**을 복원하면(rollback) ES · Secret `authentik-bootstrap`이 되살아난다(Application prune false라 Argo가 지우지 않는다) → 복원 뒤 2단계를 다시 한다. 같은 줄을 `docs/runbooks/restore-drill.md`(§5의 Vault 「복원 시점 이후 폐기한 토큰이 되살아난다」 줄과 같은 꼴 · §7 체크리스트 · `tests/docs/restore-drill.tests.ps1` 함께)와 `rollback.md`(T106 생성 · T114 완성)에 넣는다 | T116(문서) · 운영자(복원 때) | 두 런북에 줄 있음 · 복원 기록마다 토큰 삭제 확인 |

- 「정리됨」 = 1–4 + 6단계의 복원 절차 보정. 정리 이전 백업이 만료될 때까지(≈ 90일) 조건부다(〔B-1〕 ③).
- 거꾸로 하면(Vault 키 먼저) ES가 「property 없음」으로 멈추고 대상 Secret · env는 옛 값으로 남는다(추론 — 〔R3v M3〕). 토큰을 env보다 먼저 지우면 다음 판 올림에서 되살아난다(R-16).
- (r1 — P-2) 사실 기록: akadmin을 비활성화하면 bootstrap 토큰이 즉시 무효다(ak `api/authentication.py`:101–109) · 다시 켜거나 정리 이전 시점으로 복원하면 되살아난다. 비활성화는 Q4(개발 마무리까지 토큰 사용)를 앞당겨 뒤집으므로 이 표에 넣지 않는다 — 원하면 T083 전 사용자 질문 후보(Q4와 충돌 — §4-3 T083).
- (r1 — P-2) 금지(인계): akadmin **삭제** · **쓸 수 없는 비밀번호로 바꾸기** — OOBE(initial-setup)가 다시 열릴 수 있다(〔R1v M8〕 — OOBE 정책 = akadmin이 없거나 쓸 수 있는 비밀번호가 없을 때 · 추론). (r2 — P-37) 원문 기록: OOBE 흐름의 정책은 SetupView로 시작한 실행만 받고(ak `blueprints/default/flow-oobe.yaml`:95–105 — `started_by == "setup"`이 먼저 · 그다음 「akadmin 없음 또는 쓸 수 있는 비밀번호 없음」), SetupView는 Setup 플래그가 참이면 리다이렉트한다(`core/setup/views.py`:40) — 그래서 Setup 플래그가 참인 한 위 두 동작으로 OOBE가 다시 열리지는 않는다. 금지 둘은 보수적이라 그대로 둔다(플래그가 거짓이던 시점으로의 복원 같은 남는 갈래를 덮는다).
- 이 표는 bn 「T080 결과」에 그대로 싣고, bn이 이어받는 대기 목록에 「T080 bootstrap 정리(Q4) — T116 · `/finish` 전 · 순서 = t080 §5-2」 한 줄을 둔다(C-23). 검사 15의 단계 표식(C-8 ⓓ)이 기계 쪽 기억이다.

**그 밖의 인계**: §4-3 표 · W-11 · W-19 · W-20(T081) · 〔80-n〕(`/finish`).

### 5-3. 시점별 사용자 질문(한 번에 하나 — user-decision-style)

| 순서 | 시점 | 질문 | 자료 |
|---|---|---|---|
| ⓪ | 설계 확정 보고(커밋 ① 전) | U-1(pub-3–5 분류 — 권고 (나)) → §0-5 「명시 확인」 일곱 행(#4 비밀번호 생성 · 꺼내기 · #6 15.11 범위 · #9 스냅샷 해석 · #13 hna:25 표현 · #15 Q4 위험 범위 · #16 이벤트 365일 · #17 Q7 대가 범위(r2 — P-25) — 권고 그대로면 「네」 한 번씩) + 나머지 행 · §4-2 문장(이견만) · (r3 — P-43 a) 표를 보일 때 「항목」 칸의 r · P 표지는 뺀다 · (확정) 2026-12-03 답 받음 — U-1 (나) · 일곱 모두 확인(r3 꼴 문구 · 결정 정본 「설계 확정 사용자 확인」) | §0-2 · §0-5 · §4-2 |
| ① | 12-06 창 사후 확인 때(12-05 18:00Z 전후 채널 재조회 포함) | v1.36.7이 채널에 없으면 「다음 창(12-13) 대기 vs HelmChartConfig로 Traefik 3.7.19 고정」(Q1 후속) | 채널 302 · K3s 릴리스 · ud13 조사(〔브리프 Q1〕) · 창 사후 기록(Argo CD 판 — R-22) |
| ② | L6(G1 머지 전) | 새 8.x 패치 · GHSA · 2026.11 GA가 있으면 Q2 재질문 — (r1 — P-14) 2026.11을 고르면 Q4의 bootstrap 유지(개발 마무리까지 env)와 2026.11 breaking(비밀번호 = 인증기 장치 · 재적용 경로)의 충돌 여부를 함께 여쭌다(VD-T080-hash — 미확인) | releases · advisories · index · 〔A-18〕 |
| ③ | 조건부 | U-2(첫 기동 실패) · U-3(블록 S1 PATCH 거부 — 401 · 403(토큰 미인식 — `detail` = `Token invalid/expired`)은 U-3 아님: STOP · 사용자 판단 · r2 — P-16) | §0-2 · D7-4 · D7-5 |
| ④ | L17(G2 직후) | Q6 — 자료: L1 블록 V `ip` 분류(Traefik 쪽 · G2 전) · L16 블록 P `judge post` 분류(Authentik 쪽) · L16 블록 V `ip` 분류 · 비밀번호 해시 비용 DoS(무차별 대입은 강한 비밀번호로 무력 — 남는 위험 · 〔B-16〕 ②) · 선택지(A 표현식 확장 — 계약 → security.tf → plan · apply · 〔80-16〕 / B 더 미룸 / C SP-2)와 갈래별 후속(hna:45 문장 — §4-2 ⑧) · (나) 갈래면 U-4 함께 | §3 VD-T080-ip · 〔브리프 Q6 · Q11〕 · C-26 |
| ⑤ | 마감 보고 | 〔80-n〕 · VD 결과 · §0-5 답의 처리(한 줄씩) | §1-5 · §3 |

### 5-4. 빌더 인계(마지막 검증이 넘긴 작은 항목 — 수렴 규칙)(확정 — P-52)

결정 정본 「설계 r2 검증 처리」의 수렴 규칙에 따라 r3 검증이 마지막 회차다. 그 검증의 지적 가운데 막는 것(커밋 ① 전 계약 문장 · bootstrap 값 유출 · 계약 우회(중 이상))만 설계를 고치고, 그 밖의 작은 항목은 판을 더 돌리지 않고 이 절에 한 줄씩 받아 해당 빌더(D13 B1–B4)의 지시문에 함께 넘긴다. 확정 때 채웠다(결정 정본 「설계 r3 검증 처리」 P-52).

- 막음은 0이었다(검증 A · B). 판정이 받은 지적은 이 확정본에서 닫혔다 — VA3-1 · VB3-1 · VB3-2는 P-50 · P-51(15.4 ⑧ `spec.target` 키 · `Owner` · 15.3 `lifecycle` 0 · 프로브 처리기 꼴 — 계약 「(T080)」 줄 ③ · ④ · 사례 넷)로, VA3-2(대안) · VA3-3 · VB3-3은 P-52의 확정 고침(hna:45 ④ Traefik 추론 표기 · D4-6 변이 표 ⑧ · §4-3 T081 행)으로 닫혔다. 아래 열둘만 빌더에게 넘긴다.
- 출처 · 넘기는 것 · 받는 쪽은 검증 문서(`.superpowers/t080/reviews/verify-A-r3.md` 「빌더 인계」 표 4–7 · `verify-B-r3.md` 「빌더 인계」 표 VB3-4–VB3-11)의 글 그대로다. 줄 번호(:n)는 r3 판(`.superpowers/t080/design/design-r3.md`) 줄이다 — 검증 문서와 같은 자리를 가리키게 고치지 않았다.

| # | 출처(검증 id) | 넘기는 것 | 받는 빌더 · 조각 |
|---|---|---|---|
| 1 | VA3-4(NIT) | README §6(:819) 판 올림 체크리스트에 세 가지를 더한다. ① 「그대로인지 확인」 상수에 `AK_CONTAINERS`(바뀌면 계약 ③ 먼저) ② 「판 올림 PR은 values `authentik.*` 키를 함께 늘리거나 줄이지 않는다 — 그 변경은 따로, 계약 ④ 먼저」 ③ 「기본 키를 빈 값으로 빼는 values 변경도 키 이름을 계약 ④에 먼저」 | B1 조각 ④ |
| 2 | VA3-5(NIT) | 15.0 FAIL 줄의 URL(:884 「URL까지만」) = index.yaml `urls`의 값(상대면 푼 값 · 리다이렉트 전). `-L`이 따라간 최종 URL(서명 질의가 붙을 수 있다)은 싣지 않는다 | B1 조각 ③ |
| 3 | VA3-6(NIT) | D7-6 P `judge`의 클립보드 점검 STOP 끝 줄 꼴이 없다(:1164) — 다른 블록 꼴(`r1=STOP clipboard-…` · `s0 <단계> STOP clipboard-…` · `s1=STOP clipboard-…`)에 맞춰 `p1 judge <단계> STOP clipboard-…`(단계 = `pre` · `post`) | B2 조각 ⓓ |
| 4 | VA3-7(NIT) | Q6 답 뒤 gitops 문구: ⑧(:1433)은 hna:45만 고친다. gitops README §8(:821)과 `ingress.yaml` 머리 주석(:777–779)의 「Rate Limiting(`/if/flow/*` — SPA 경로만)뿐」 · 「측정 뒤 결정(까지)」이 A면 둘 다, B · C면 뒤의 것이 낡는다 → L19 기록에 「다음 gitops PR(T081 등)에서 두 자리 갱신」 한 줄을 두고 그 빌더 지시문에 싣는다 | 컨트롤러(L19) → 다음 gitops 빌더 |
| 5 | VB3-4(낮음 · r3 자리 D7-1 :1081 · :1084 · D7-3a 1(:1126)) | root 토큰은 블록을 돌리기 **전에** 비밀번호 관리자에서 복사된다 — 점검이 기록 · 동기화 켜짐을 찾았을 때는 그 복사가 이미 기록 · 동기화에 들어갔을 수 있다. STOP 안내에 한 줄: 「이미 root 토큰을 복사했다면 Win+V 기록 모두 지우기 · 동기화가 켜져 있었다면 root 토큰 노출 가능 — 사용자에게 보고(회전은 사용자 판단 — root revoke는 T084 뒤 계획)」 · 런북 같은 줄 | B2 조각 ⓑ · 런북(커밋 ②) |
| 6 | VB3-5(NIT · r3 자리 D7-1 :1080–:1083 · D7-8 ST(:1204)) | ① DWORD 값이 0 · 1 밖(정책 · 사용자)이면 문면이 정하지 않는다 → STOP(fail-closed) ② 키 없음 · 값 없음 = 「값 없음」, 그 밖 예외 = STOP(`-ErrorAction Stop` 예외 종류로 가른다) ③ 사용자 키에는 다른 값(`ShellHotKeyUsed` DWORD · `HistoryOldItemsLastCleanupTimestamp` QWORD)도 있다 — 정확한 이름만 읽는다 ④ 동기화 사용자 값 이름 후보(추론 · 미문서): `EnableCloudClipboard` · `CloudClipboardAutomaticUpload` — 빌더 실측 · 하네스 ST 사례 둘(DWORD 2 → STOP · 키 없음 → 진행) | B2 ⓑ |
| 7 | VB3-6(NIT · r3 자리 D7-4 :1136 · :1144 · :1147) | ① 표식 대조는 Ordinal(`[string]::Equals($v, '1', [StringComparison]::Ordinal)` — P-49와 같은 규칙) ② env 인자 판정(`JT_S0_PHASE` · `JT_S0_UI_LOGGED_IN`)은 클립보드 점검 · root 토큰 정지점 앞 ③ `pre`에 표식이 켜져 있으면 끝 줄이 `login=ui-logged-in`이라 「`pre` `login=0`」 기록이 남지 않는다 — 런북 「첫 `pre`는 표식 없이」 한 줄 + 하네스 사례(`pre` + 표식 → `login` 판정 0 · INFO) | B2 ⓒ · 런북 |
| 8 | VB3-7(NIT · r3 자리 D7-3a `finally`(:1130) · D7-8 RV(:1207)) | 같은 Learn 문서: 「pressing CTRL+C stops the pipeline … will not be displayed after you press CTRL+C, even if the `finally` block ran」 — Ctrl+C 뒤 `finally`의 출력(끝 줄)은 안 보일 수 있다 → 하네스 정지 신호 사례는 출력이 아니라 shim의 클립보드 비움 호출로 판정 | B2 ⓑ |
| 9 | VB3-8(정보 · r3 자리 D7-3a 3(:1128)) | 제외 형식 셋 올리기는 이 워크스테이션에서 된다 — pwsh 7.6.10 기본 STA · `System.Windows.Forms.DataObject` 적재(클립보드 쓰기 0으로 확인) → DataObject(텍스트 + 형식 셋 · DWORD = 4바이트 LE `MemoryStream`) + `Clipboard.SetDataObject(…, $true)` | B2 ⓑ |
| 10 | VB3-9(NIT · r3 자리 D5-2 15.0(:884) · D5-5 ③) | ① index.yaml 받는 인자가 문면에 없다 — 같은 고정 인자(`-q -fsSL --proto =https --proto-redir =https --max-time 60`) · 상한은 따로(오늘 411,405바이트 — 1 MiB면 여유 ≈ 2.5배) ② FAIL 줄의 URL(index 값)은 제어 문자를 `?`로(D7-1 응답 문자열 규칙과 같은 급) | B1 ③ |
| 11 | VB3-10(NIT · r3 자리 D5-2 :901 · :909 · :911 · C-9(:172)) | 「판 올림 PR이 한 줄 더한다」 = 같은 대입 문자열 안에 공백으로 행 하나 — 새 대입 줄이면 원본 grep 수 = 2라 사본 준비가 `fail_case`(fail-closed라 안전하지만 판 올림 PR이 뜻밖에 멈춘다) · `+=` 줄은 사본이 바꾸지 못한다 — README §6 판 올림 체크리스트 한 줄 | B1 ③ · README |
| 12 | VB3-11(NIT · r3 자리 D5-2 15.3 · 15.4 ① · ⑧ · D7-1 :1086 · D7-3a :1123 · D7-8 ST) | ① 문면이 정하지 않은 읽기 셋을 코드 주석에 적는다 — `command: []` = 있음(FAIL) · `dataFrom: []` = 0(통과) · 두 Deployment의 판 라벨이 다르면 15.5가 잡으므로 ①의 판 선택은 판정에 영향 0(두 평가기 같은 판정) ② 「클립보드 쓰기는 RV에만」(:1086 · ST)과 「붙인 직후 클립보드를 비운다」(:1078 — R · W · S0 · S1 · P `judge`)가 글자로 겹친다 — shim 규칙 = 비지 않은 값 쓰기는 RV에만 · 빈 값 비움은 보안 입력 직후 모든 블록(t075 KB-5) · :1123 「R에는 클립보드 코드 경로가 없다」 → 「값을 올리는 코드 경로가 없다」 | B1 ③ · B2 ⓐ |

## 정정 노트

(없음)

## 부록 A. 브리프 순서표(H-n) ↔ 이 설계 L-단계

| 브리프 | 이 설계 | 바뀐 점 |
|---|---|---|
| H0(agent-view 창 · §5-2 실행) | L0 · L1 | 2026-12-03에 이미 한 번 했다(bn:6113–6117) — L1은 착수 날 다시(+ 블록 V `ip-probe` → `ip` 사전 측정 — r1 · r2) |
| H1 블록 R | L2 · L4 | 시드 뒤에도 한 번 더(게이트 꼴) |
| H2 해시 생성 | — | Q4 = 계약 그대로(평문) → 없음 |
| H3 블록 W | L3 | (r1 — P-3) 세 값 모두 블록 RNG(비밀번호 48자 · C-7). r0의 「비밀번호 관리자 생성기 값」은 버렸다. (r2 — P-20) 로그인 때 비밀번호는 블록 RV가 클립보드에 잠시 올린다(L11 · D7-3a) |
| H4 RL plan · apply | L18 | Q6 = 측정 뒤 → G2 뒤로(조건부 커밋 ③-pre — 계약 먼저) |
| H5 PR-A 머지 | L5–L7 | 스냅샷을 블록 W 뒤 · 머지 전 24시간 안으로(C-12 · C-13 ⑦) · attestation 필수(서명 주체 고정) |
| H6 블록 V | L8 | 에이전트 블록 파일로(C-20) · bootstrap · Setup 판정 · 판정 셋(r1) |
| H7 블록 S(UI) | L9(API — S0 · S1 · S0) · L11(UI 선택) | C-14(r1 — 판정 · 쓰기 분리) |
| H8 psql | L10 | — |
| H9 관문 재확인 · T078 빨강 | L13 | T078 빨강 관찰 · tick은 이미 끝(W-12) · Traefik 롤아웃 셋 · index digest(r1) |
| H10 PR-B(+ bootstrap 정리) | L14 | 정리는 T116(Q4) · PR-B가 단계 표식 `g2`를 바꾼다(r1) |
| H11 · H12 prune · Vault 삭제 | §5-2 | T116 · 6단계 복원 주의(r1) |
| H13 G2 뒤 점검 | L15 · L16 | 블록 P `judge` · `probe` · 블록 V `ip`(C-25 — r1 · L1 사전 측정은 V `ip-probe` → `ip` — r2) |
| H14 akadmin · PR-C | L12(PR-C) · §5-2 3(akadmin 비밀번호 교체 = T116) | PR-C를 G1 뒤로 당김(C-11). (r1 — P-2) r0의 「T083 akadmin 비활성화」는 뺐다(§4-3 T083) |

## 부록 B. r0 → r1 대응표(판정 P-1–P-14 · 비판 지적 · r1 자리)

| 판정 | 비판 id | 고친 것 | r1 자리 |
|---|---|---|---|
| P-1 | A-1 · B-12 | hna:45 · hna:25 선적용 문구에 「G2부터 T081까지 서 있는 보상 통제 = Access(`/if/admin/*`) + 강한 akadmin 비밀번호뿐 · WebAuthn · Reputation 바인딩 · 서비스 계정 한정은 T081 · T083 몫(Q7 — 받아들인 위험)」 · R-3 → 받아들인 위험 · 〔80-14〕 새 행 · `/finish` 행 | §4-2 ③ · ④ · §5-1 R-3 · §1-5 〔80-14〕 · §4-3 `/finish` · §0-1 Q7 행 · §0-5 #17 · C-16 · D4-4 머리 주석 · D4-5 §8 |
| P-2 | A-2(받음) · B-2(사실 기록) | T083 · §4-3 · §5-2에서 「akadmin 비활성화」를 뺌 · 사실 기록(비활성화 = 토큰 즉시 무효 · 다시 켜거나 정리 이전 복원이면 되살아남) · 「T083 전 사용자 질문 후보(Q4와 충돌)」 · 금지(삭제 · 쓸 수 없는 비밀번호 — 〔R1v M8〕) · R-16 대응 칸 | §1-6 T083 · §4-3 T083 · §5-2 3단계 · 끝 문단 둘 · §5-1 R-16 · §0-2 끝 줄 · §0-5 #18 · 부록 A H14 |
| P-3 | A-3 (가) | akadmin 비밀번호 = 블록 W RNG(36바이트 → base64url 48자) · 「비밀번호 관리자 생성기」 안을 버림 · 런북 「로그인 · TOTP 등록 때 운영자가 Vault에서 직접 읽는다(기록 · 블록 출력 0)」 | C-7 · D7-3 · D7-8 W 행 · D9 L3 · L11 · D10 3 · 합격선 6 · §4-1 bootstrap.md 행 · D4-5 §3 · §0-5 #4(명시 확인) · 부록 A H3 |
| P-4 | A-4 · A-20 | 이벤트 365일 잔존 = §0-5 명시 확인 행(권고 = 수용 + 수 기록 · 대안 운영자 정정 = VD) · 블록 S0 출력 둘(가장 새 이벤트 `expires − created` 일수 분류 · `expires` > now + 300일 이벤트 수) · §0-5 「뜻 변경 · 명시 확인」 열(#4 · #6 · #9 · #13 · #15 · #16) | §0-5 · D7-4 7 · VD-T080-retention · 〔80-6〕 · R-15 · C-12 · C-14 · §5-3 ⓪ |
| P-5 | B-1 | Q4 위험 범위를 사실대로(Vault 판 이력 · K8s Secret 읽는 주체 · worker env · DB 평문 → 백업 · WAL ≈ 90일) · §5-2 6단계 복원 주의 · restore-drill · rollback 인계 · 「정리됨」 = 토큰 삭제 + 복원 절차 보정(조건부) · §0-5 명시 확인 | §5-1 R-1 · §5-2 5 · 6 · 끝 문단 · D6 · D4-2 머리 주석(probe = 같은 글자) · §4-2 ④ · 〔80-5〕 · §4-3 T106 · T114 · T116 · §0-5 #15 · C-23 |
| P-6 | B-3 · B-4 · A-6 · A-8 · A-9 · B-16 ③⑤⑥ | 15 AK 보강(Service 노출 필드 · 포트 집합 · envFrom 정확 · ConfigMap 키 deny · 존재 단언 · `optional` 금지 · bootstrap 참조 확장 · `_PASSWORD_HASH` · `none`의 ES 0 · `AK_INGRESS_PHASE` · replicas · resources · 볼륨 허용 목록 · 어노테이션 키) · values에 replicas 명시 · 조항마다 음성 사례(83 · 시간 재추정) | C-5 · C-8 · C-9 · C-11 · D4-1(replicas — 렌더 r0과 동일) · D5-2 15.1 · 15.4 · 15.10 · 15.12 · 15.13 · D5-4 · D5-5 · 합격선 5 · §4-2 ② · §1-1 · 증거 r1 `variants/` |
| P-7 | B-5 | 15.11 AK-consumer(저장소 렌더 전체 · `platform/authentik` 경로 ES = `platform/authentik` 렌더만 · owner = {cnpg-databases, authentik}만 · dataFrom 0) = Q4 완화의 기계 쪽 · §0-5 명시 확인 | D5-2 15.11 · D5-4 ⑪ 사례 여섯 · C-1 · C-8 ⓙ · §4-2 ② ⑪ · D4-2 머리 주석 · §0-5 #6 |
| P-8 | B-6 | 블록 V `g1` bootstrap 판정(첫 기동 컨테이너 로그 넷 · `--previous` · `[env]`) · Setup 판정 1차 `GET /` · 2차 HEAD · 블록 S0 OOBE 선점 탐지 · 401 = STOP(G2 금지 · 사용자 판단) · U-3 「생기는 때」 고침 · 하네스 사례 | D7-7 · D7-4 2 · 6 · D7-5 · D7-8 · §0-2 U-3 · VD-T080-oobe · 합격선 8 · 9 · D10 2 · R-23 |
| P-9 | B-8 · A-19 | 블록 S → S0(판정) + S1(쓰기) · 블록 P `judge` 모드 분리 · 하네스 과도 상태(Argo Running · Available=False · port-forward not running · health 503 · Setup 캐시 · curl 52/56 · `cf-mitigated` · 429 · 이벤트 지연 0건) · 판정 WAIT · FAIL · STOP | D7-1 · D7-4 · D7-5 · D7-6 · D7-7 · D7-8 · C-14 · C-20 · D9 L9 · L16 · 표기(판정 셋) |
| P-10 | A-5 · B-10 | 블록 V `ip` 모드(표식 경로 env · 프로세스 안에서만 로그 · 분류 둘 · 줄 · IP · 질의 0 · 하네스 바늘) · L16 주체 = 블록 V `ip` · (컨트롤러 결정) L1에서 `auth.` Traefik 404로 Traefik 쪽 절반을 먼저 잼 | D7-7 `ip` · D7-8 V `ip` 행 · C-25 · D9 L1 · L16 · VD-T080-ip · §5-3 ④ · C13 행 |
| P-11 | A-13 · B-9 | attestation = PR-A 필수 · 서명 주체 고정(`--signer-workflow` · `--source-ref` — gh `--help` 확인 · VD) · 판 올림 체크리스트 같은 꼴 · L5 스냅샷은 L7 머지 전 24시간 안 | C-13 ⑤ ⑦ · C-12 · D9 L5 · L7 · D4-5 §0 P2 · P4 · §6 · VD-T080-dig · §0-5 #10 |
| P-12 | B-11 ①–⑤ | 차트 캐시 주석을 cnpg · ESO 문장으로 · README §6 repo-server 재시작 = 같은 판 재푸시 의심 때만 · R-21 차트 무결성 = 기록만 · L6 · L13 index digest 재대조 · 15.0 tgz sha256 = 기록값 대조 | D4-1 머리 주석(probe = 같은 글자) · D4-5 §6 · R-21 · D9 L6 · L13 · D10 6 · C-13 ⑤ · D5-2 15.0 · D5-4 `ak-chart-pin` · `AK_CHART_PINS` |
| P-13 | B-7 | R-5 → 중 · 범위 문장(jt-* 모든 파드 → identity 모든 파드 9000 · Access · AOP · 엣지 RL 밖 · XFF 위조 · 토큰 유출 시 공개 호스트 없이 사용) · 완화 = 기록 + 인계(NP podSelector → T084 또는 SP-2 · 신뢰 CIDR = Q11 · T081) · VD-T080-adminpath 옆 사실 한 줄 | §5-1 R-5 · D11 · VD-T080-adminpath · C-19 · §4-3 T081 · T084 · §1-6 · §0-5 #19 |
| P-14 | B-13 · B-14 · B-15 · B-16 나머지 · A-7 · A-10 · A-11 · A-12 · A-14 · A-15 · A-16 · A-17 · A-18 · A-21 · A-22 · A-23 | 토큰 판정(`identifier` 정확히 1 + 접두 · managed) · 조각 ⓪ 기대 빨강 13.0 · G2 관문 롤아웃 셋 · 픽스처 `checksum/secret` 표식(gitleaks 실측) · D12 S01-1 · W-17(고치지 않음) · W-15 :49 · VD 패턴 셋 → 블록 V · Q6 갈래별 후속 · R-22–R-24 · bn 대기 목록 줄 · W-18 · W-19 · 〔80-15〕 · 2026.11 문구 + §5-3 ② · np:112 용도 · 계약 문구 NIT 여섯 · 내부 불일치 열 · T084 Go verify-full · Q6 자료 해시 비용 DoS · T098 로그 위생 · 합격선 8 · `-cas=<현재 판>` · 비밀번호 관리자 항목 | 아래 세부 |

**P-14 세부**(지적 → r1 자리)

| 지적 | r1 자리 |
|---|---|
| B-13 토큰 판정 | D7-4 4 · 합격선 9 · C-14 · D7-8 S0 행 |
| B-14 13.0 기대 빨강 | §1-2 vsh 행 · D5-5 ⓪ |
| B-15 G2 관문 롤아웃 셋 | D10 1 · D7-7 `g2` · D7-8 V `g2` 행 · 합격선 11 |
| B-16 ① Go 경로 verify-full | VD-T080-tls · §4-3 T084 · §1-6 T084 |
| B-16 ② 해시 비용 DoS | R-2 · §5-3 ④ |
| B-16 ③ `none`의 ES 0 · `_PASSWORD_HASH` | D5-2 15.4 ⑦ · §4-2 ② ④ · D5-4 `ak-bootstrap-none-es` · `ak-bootstrap-pwhash` |
| B-16 ④ `-cas` 통일 · PM 항목 | D4-5 §8 · §5-2 3 · 4 · §4-3 T116 |
| B-16 ⑤ 볼륨 허용 목록 · ⑥ 어노테이션 키 | D5-2 15.13 · 15.10 · §4-2 ② ⑬ · ⑩ |
| B-16 ⑦ 합격선 8 | 합격선 8(같은 판정 · 수 변화 기대) |
| B-16 ⑧ T098 로그 위생 | §4-3 T098 · §1-6 T098 |
| A-7 픽스처 gitleaks | C-9 · D5-4 값 규율 · 합격선 3 · D5-5 ① · 증거 r1 `gitleaks/` |
| A-10 S01-1 | D12 · C-18 |
| A-11 W-14 · W-15 | W-14 끝(가리킴) · W-17(traefik-config — 권고 고치지 않음) · W-15(:49 — 권고 고치지 않음) · D5-3 · D2 · D5-5 ④ · D1 「바꾸지 않는 것」 |
| A-12 VD 패턴 셋 | D7-7 `g1` 로그 패턴 · VD-T080-migrate · VD-T080-bp · D7-8 V `g1` 행 |
| A-14 Q6 갈래별 후속 | C-26 · C-22(③-pre) · §4-1 · §4-2 ⑧ · 〔80-16〕 · D9 L18 · L19 · §5-3 ④ |
| A-15 R-21–R-23(번호 = R-22–R-24) | §5-1 R-22 · R-23 · R-24 · C-13 ② · D6 · §4-3 T084. 판정 P-12의 「R-21 차트 무결성」과 번호가 겹쳐, P-14가 든 셋을 R-22–R-24로 매겼다 |
| A-16 bn 대기 목록 | C-23 · §1-4 · §5-2 끝 문단 · D1 커밋 ① |
| A-17 W 행 · 〔80-15〕 | W-18 · W-19 · W-9 · 〔80-15〕 |
| A-18 2026.11 근거 문구 | VD-T080-hash · R-18 · D4-5 §6 · §5-3 ② |
| A-21 np:112 용도 | §4-2 ⑥ · §4-1 · C-16 · D4-1 값의 출처 · D1 · D3 2 |
| A-22 계약 문구 NIT 여섯 | ① §4-2 ④ 「경로 `/if/flow/*`(SPA)」 · W-6 · 〔80-3〕 ② §4-2 ③ · C-15 · W-7 · D4-4 머리 주석 ③ §4-2 ① ④ D5-2 15.6 · §4-2 ② ⑥(env · 차트 Secret 둘 다) ⑤ §4-1 `<날짜>` 정의 ⑥ §4-2 결정 인용 꼴 「사용자 결정 2026-12-03(`design/t080-design.md` §0-1 Q4)」 |
| A-23 내부 불일치 열 | ① D4-5 §8 · §5-2 4(`-cas=<현재 판>`) ② §1-1(FR-010 · digest · 4항목 인용) ③ §0-2 · §1-2 · D12(U-1 문구 하나로 — `—` 꼴) ④ 합격선 12 · §1-2((다) `11 passed, 4 failed, 7 skipped`) ⑤ D13 B3 = infra-builder ⑥ D7-9 ⑦ §1-6 · §4-3(T097 · T101 · T099) ⑧ §1-6 · §4-3 T116(후보) ⑨ W-20 · §4-3 T081 ⑩ C-11 · D3 1 · D8 push(PR-A를 열기 전 커밋 ① push) |

## 부록 C. r1 → r2 대응표(판정 P-15–P-37 · 검증 지적 · r2 자리)

판정이 「받음」인 지적은 그 「고칠 방향」을 따랐고, 판정 문장이 다른 곳은 판정을 따랐다(P-20 · P-21 · P-25 · P-26). 부록 B(r0 → r1)는 그대로다.

| 판정 | 검증 id | 고친 것 | r2 자리 |
|---|---|---|---|
| P-15 | VA-1 | ak-render 사례 **전부**(+ `helm-src/authentik-allow` · `pol-port-authentik`)를 단계 표식 둘을 명시한 vsh 사본으로 · 「사본」 열 기본값 `g1 · worker-only` · 실제 상수는 루트 모드 전체 검사만 좌우(PR-B · T116 기대 불변) · 사본 수 · 시간. 덤(같은 자리): r1 사본 자리를 바로잡음 — `$TMP` 바로 아래 사본(r1 꼴은 exit 2 — r2 실측) | C-9 · D5-4 머리 · 「사본」 열 · 수 · 시간 bullet · D5-5 ① · ⑤ · D8 PR-B 행 · D1 PR-A · 증거 r2 `copyguard.txt` |
| P-16 | VB-1 | 2026.8.7은 틀린 · 만료 · 비활성 토큰에 403 — S0 2(version GET) 401 · 403 → `STOP token-unrecognized` · S1 PATCH · P `judge pre`의 403은 본문 `detail` 고정 문자열 대조(`Token invalid/expired` → STOP · 그 밖 → FAIL U-3 · 본문 출력 0) · U-3 · C-14 · README §1 · §5-3 ③ 「401 · 403(토큰 미인식)」 · 하네스 · L9 첫 호출 상태 코드 = VD 결과 | §0 기준(DRF 원문) · §0-2 U-3 · C-14 · §0-5 #11 · D4-5 §1 · D7-4 2 · D7-5 · D7-6 · D7-8 S0 · S1 · P `judge` · VD-T080-oobe · §5-3 ③ |
| P-17 | VB-2 | 15.10 = 렌더 (kind, 이름) 정확 집합 `AK_OBJECTS`(ES · Ingress는 단계 표식별 · 이름 `AK-objects`) · 15.1 노출 규칙 = 렌더의 모든 Service · 15.4 ⑦ `worker-only` = server의 `AUTHENTIK_BOOTSTRAP_*` 0 · bootstrap property를 읽는 ES = 정확히 `authentik-bootstrap` · 사례 다섯 · 계약 ② ⓪ ① ⑩ · C-8 ⓖ 근거 | C-8 ⓓ · ⓕ · ⓖ · 근거 · D5-2 15.0 · 15.1 · 15.4 ⑦ · 15.10 · 그룹 PASS 줄 · 상수 · D5-4 `ak-svc-metrics` · `ak-addl-service` · `ak-addl-extip` · `ak-addl-deploy` · `ak-es-extra` · §4-2 ② ⓪ ① ④ ⑩ · §0-5 #5 · D4-6 변이 행 · 증거 r2 |
| P-18 | VB-3 | 15.11 = 키를 path.Clean 규칙으로 정규화한 뒤 비교 · `vault-platform` ES 키에 빈 마디 · `.` · `..` → 위치와 무관하게 FAIL · `extract` 자식 규칙 · 기존 실물 · 픽스처 ES 0을 grep(r2 실측 — 87곳 0 · 조각 ①에서 다시) · 사례 셋 · §0-5 #6 · 계약 ⑪ 「정규화 뒤 비교」 | C-8 ⓙ · D5-2 15.11 · 3.x 관계 bullet · D5-4 `ak-consumer-dotdot` · `-doubleslash` · `-extract-child` · D5-5 ① · 기존 사례 bullet · §4-2 ② ⑪ · §0-5 #6 · 증거 r2 `eval/` |
| P-19 | VB-4 | Q4 범위 문장 — Secret을 읽는 주체 = 클러스터 전 Secret 권한 컨트롤러(ESO · cert-manager · CNPG operator(전 ns `pods/exec` — worker env도) · barman 플러그인) · Reloader · Argo(추론) · 관리자 / 사본 += 플랫폼 백업 버킷(K3s 번들 ≈ 67일 — 복호 키 포함 · Vault 스냅샷 ≈ 90일 · age · L5가 블록 W 뒤) · 조건부 기한 = 가장 긴 것 · §5-2 6에 K3s 번들 복원 → ES · Secret 다시 지움 · `rollback.md` 인계(결정 불변) | R-1 · §0-5 #15 · D4-2 머리 주석(증거 r2 probe · 렌더 바이트 같음) · D6 · 〔80-5〕 · §4-2 ④ · §5-2 5 · 6 · §4-3 T106 · T114 · §0-1 r2 줄 |
| P-20 | VB-5 | akadmin 비밀번호 꺼내기를 검토된 블록으로 — 블록 RV `rv1-pw-reveal.ps1`(블록 R과 따로 부르는 작은 블록 파일 · 작성자 선택): 정지점 → 클립보드 기록 · 동기화 꺼짐 확인(켜져 있으면 STOP) → `bootstrap_password`만 메모리 → `Set-Clipboard` → `done` 또는 120 s 뒤 비움 · Ctrl+C에도 `finally` 비움 · 콘솔 · argv · 파일 0 · 하네스 · §0-5 #4 | C-7 · C-20 · §0-5 #4 · D7-1 · D7-3 · D7-3a · D7-8 RV 행 · D7-9 ⓐ · ⓑ · D9 L11 · D4-5 §3 · §4-1 bootstrap.md 행 · §5-2 3 · §4-3 T116 · VD-T080-pf · D1 · D2 · D13 B2 · §1-1 · §1-3 · 〔80-8〕 · 표기 · 부록 A H3 |
| P-21 | VA-2 | 「(T080)」 줄은 (T046) 뒤 자리 그대로 · 방향어만 실물 순서대로(허용 목록 행 「위 「(T080)」 줄」 · 「(T080)」 줄 끝 「아래 허용 목록 문장」) | §4-2 ① 행 · ② 머리 · ② 끝 문장 |
| P-22 | VA-3 | hna:45 = 「위 보상 통제 넷 가운데 G2부터 T081까지 서 있는 것은 Rate Limiting(`/if/flow/*` — SPA 경로만)뿐 · WebAuthn · Reputation 바인딩 · 서비스 계정 한정은 T081 · T083 몫 · 그 사이 관리 UI는 Access에, 로그인은 강한 akadmin 비밀번호에 기댄다(Q7 — 받아들인 위험)」 · ⑧ (A)가 이 문장을 갱신 | §4-2 ④ · ⑧ 머리 · (A) · R-3 대응 칸 · §0-5 #17 |
| P-23 | VA-4 | 커밋 ②′ = **항상** · PR-B를 열기 전: gr 「(T080)」 줄 Ingress 단계 `g2` + (U-1 (나)) D12 · (다)면 D12를 그 꼴로 다시 적는다 | C-22 · D1 ②′ · D8 ②′ · D10 4 · D12 머리 · §0-2 U-1 되돌림 칸 |
| P-24 | VA-5 · VB-6 | 블록 V를 `ip-probe`(표식 GET 1회 — 측정 · P `probe`와 같은 급)와 `ip`(로그 분류 — 판정 · GET 0)로 나눔 · ST 「`ip-probe`만 표식 GET 1회」 · L1 = 관찰 · 측정(공개 호스트 요청 1회 — 4xx 유발) | C-20 · C-25 · §0-5 #20 · D7-1 · D7-7 · D7-8 ST · V `ip-probe` · `ip` · D9 L1 · D9 끝 줄 · VD-T080-ip · 합격선 14 · 부록 A H0 · H13 |
| P-25 | VA-6 | §0-5 #17을 명시 확인으로 — 받아들인 범위가 Q7 질문 때 보인 「MFA SKIP · `show_matched_user`」보다 넓다 · 명시 확인 = #4 · #6 · #9 · #13 · #15 · #16 · #17 | §0-5 #17 · 표 뒤 줄 · 상태 · §5-3 ⓪ · §0-1 r2 줄 · R-3 |
| P-26 | VA-7(VB-15는 대안 — 넣지 않음) | 15.0 받는 꼴 = index.yaml `urls` → curl · 임시 디렉터리(helm 캐시 쓰기 0 · cnpg README 선례) · 받기 실패 = `[FAIL] 15.0 … tgz 받기 실패` · 조각 ③에서 로컬 1회 실측 · R-21 「CI 렌더 사본과 대조 사본은 따로 받은 것」 | D5-2 15.0 · C-8 ⓚ · D5-5 ③ · R-21 · §4-2 ② ⓪ |
| P-27 | VB-7 | C-14 · README §1 · VD-T080-oobe 전제 = 「선점이 있어도 토큰은 발견 경로로 생길 수 있다」 · S0 6에 akadmin `login` 이벤트 수(`actions=login` — 원문 필터 · L11 전 L9에서만 · ≥ 1 → `STOP oobe-preempted?` · 전제는 추론 · VD) | C-14 정함 · 근거 · §0-2 U-3 · D4-5 §1 · D7-4 2 · 6 · 끝 줄 · D7-8 S0 · VD-T080-oobe · 합격선 9 · §0-5 #11 |
| P-28 | VB-8 | `AK_ENV_NAMES`(7 + worker 3) · `AK_ENV_REFS`(넷) · `AK_CHART_SECRET_KEYS`(17 — 계약 밖 기록값) — 렌더 실측 · 이름 · 짝만 · 사례 `ak-env-extra` · `ak-chart-key-extra` · `ak-env-ref-swap` · README §6 판 올림 체크리스트에 세 상수 | C-8 ⓑ · ⓒ · 근거 · D5-2 15.4 ① · ③ · 15.6 · 상수 · D5-4 사례 셋 · §4-2 ② ④ ⑥ · D4-5 §6 · D1 PR-A |
| P-29 | VB-9 | `AK_IMAGE_PINS`(판 = 전체 digest · 계약 밖 기록값 — `AK_CHART_PINS`와 같은 급) · 15.5 렌더 digest = 기록값 · README §6 · L7이 같은 기록값 · 사례 `ak-image-digest-drift` | C-8 ⓛ · C-13 ⑤ · D5-2 15.5 · 상수 · D5-4 사례 · §4-2 ② ⑤ · D4-5 §0 P4 · §6 · D9 L7 · VD-T080-dig |
| P-30 | VB-10 | 15.3 `hostNetwork` · `hostPID` · `hostIPC` ≠ true · 컨테이너 `hostPort` 0 · 사례 넷 | C-8 ⓜ · D5-2 15.3 · D5-4 `ak-psa-hostnet` · `-hostpid` · `-hostipc` · `-hostport` · §4-2 ② ③ |
| P-31 | VB-11 | Ingress spec 키 = 정확히 {`ingressClassName`, `rules`}(14.3과 같은 뜻) · 사례 | C-8 ⓖ · D5-2 15.10 · D5-4 `ak-ing-default` · §4-2 ② ⑩ |
| P-32 | VB-12 | G2 관문 파드 = Deployment selector(matchLabels) · 판 = `containerStatuses[].image` 태그(파싱 실패 → FAIL) · `imageID` 기록만 · `deletionTimestamp` → WAIT · 하네스(svclb 섞임 · 태그 없는 digest) | D10 1 · D7-7 `g2` · D7-8 V `g2` · 합격선 11 |
| P-33 | VB-13 | `newest` = `configuration_warning`을 뺀 가장 새 이벤트 · 그 밖 값 = `INFO other(<n>d)` · 하네스 | C-14 · D7-4 7 · 단계별 기대 · D7-8 S0 · VD-T080-retention · 합격선 9 |
| P-34 | VB-14 | bootstrap 판정 대상 = `Configuring`이 있는 가장 이른 컨테이너(없고 worker Ready 전 → WAIT) · ReplicaSet 리비전 ≠ 1 → `[env] first-pod-replaced` → S0 판정(P-27 신호 포함) | D7-7 `g1` · D7-8 V `g1` · 합격선 8 · VD-T080-oobe |
| P-35 | VB-16 | `Authorization`은 `http://127.0.0.1:<port>` 요청에만 — 공개 URL과 함께 오면 shim FAIL · ST 사례 | D7-1 curl 규약 · D7-6 `judge pre` · D7-8 ST · P `judge` |
| P-36 | VA-8 a–i | a #4 · #18 사유를 실체로(r0 언급 뺌) · b ST 「비정상 갈래는 셋만」 · c W-14 · ⑤에 bootstrap.md:374 · d ⑧ 날짜 자리 = build-notes 「T080 결과」 Q6 · e 합격선 9 단서 · f D3 5 자식 경로(dm:160–161) · g hna:25 「이 행의 공개 경로」 · h 허용 목록 표지 꼴 하나로 「(T080 <날짜> — …)」 · i §1-1 G2 (다) 수 | §0-5 #4 · #18 · D7-8 ST · W-14 · §4-2 ⑤ · D1 커밋 ③ · D2 · §4-1 · ⑧ · 합격선 9 · D3 5 · D5-2 15.11 근거 · §4-2 ③ · ① · §1-1 |
| P-37 | VB 「VD 줄이기」 | gh 2.93.0 원문으로 `--signer-workflow` · `--source-ref` 확인(운영자 gh 판이 같으면 VD-T080-dig 플래그 질문 닫힘 — L7은 `gh --version`만) · `--deny-self-hosted-runners` 더함 · internal 사용자 목록의 익명 = 나오지 않음(원문)으로 닫음 · OOBE 재개 조건(원문) 기록 · §5-2 금지 둘은 그대로 | §0 기준 · C-13 ⑤ · 근거 · D4-5 §0 P4 · §6 · D9 L7 · VD-T080-dig · D7-4 6 · VD-T080-oobe · §5-2 금지 · §4-3 T083 · R-16 · §0-5 #18 |

**r2 작성자가 판정 밖에서 정한 것**(검증 대상 — 판정 문장을 넓히지 않는 범위)

| 자리 | 정한 것 | 까닭 |
|---|---|---|
| C-9 · D5-4 · D5-5 ① | vsh 사본 자리 = `$TMP`(= `tests/.tmp`) 바로 아래 `validate.ak-<조합>.sh` · 조합마다 하나(넷) · `sed`로 바꾼 줄 수 = 1 확인 | r1 자리(「픽스처 트리 밖 임시 디렉터리」)를 `--script` 선례 꼴로 두면 검사 대상이 사본 저장소 밖이라 exit 2다(vsh:357–362 · r2 실측). P-15가 모든 사례를 사본으로 돌리므로 자리를 정해야 했다 |
| D5-2 15.10 | 이름을 `AK-kinds` → `AK-objects`로 · r1의 `AK_KINDS`(여섯)를 `AK_OBJECTS`가 대신 | 판정이 kind 허용에서 객체 정확 집합으로 바뀌었다(P-17) — 이름이 뜻과 맞게 |
| D5-2 상수 | `AK_OBJECTS` · `AK_ENV_NAMES` · `AK_ENV_REFS` = 계약 사본 · `AK_CHART_SECRET_KEYS` · `AK_IMAGE_PINS` = 계약 밖 기록값(`AK_CHART_PINS`와 함께 셋) | 앞 셋은 우리 values가 정한다(바꾸면 계약 먼저) · 뒤 둘은 차트 판이 정한다(차트 올림은 계약 변경이 아니다 — gr:297) |
| D7-4 3–7 | S0의 version GET 뒤 403도 본문 `detail` 고정 문자열로 가름(`Token invalid/expired` → STOP · 그 밖 → FAIL) | P-16이 S1 · P에 정한 규칙과 같은 꼴로 S0의 나머지 GET을 닫았다(fail-closed) |
| D5-4 | host 이름공간 사례를 넷으로(`hostNetwork` · `hostPID` · `hostIPC` · `hostPort`) | 15.3의 기존 꼴(하위 항목마다 사례 하나)과 변이 검사(판정 한 줄씩)에 맞췄다 |
| D5-2 끝 bullet | 15 AK는 값을 보지 않는다 — 키를 늘리지 않는 값 변경(예: `authentik.log_level: trace`)은 잡지 않는다고 적음 | 〔VB-8〕 셋째 탐침의 남는 부분을 숨기지 않으려고(리뷰 몫) |
| D7-3a | 클립보드 기록 · 동기화 설정의 읽는 자리(레지스트리 값 이름)는 빌더가 운영자 PC의 Windows 판으로 확인(추론) · 사람 쪽 확인은 창 D 체크리스트 | 원문 확인 전이라 값 이름을 설계에 박지 않았다 |

## 부록 D. r2 → r3 대응표(판정 P-38–P-49 · 검증 지적 · r3 자리)

판정이 「받음」인 지적은 그 「고칠 방향」을 따랐고, 판정 문장이 다른 곳은 판정을 따랐다(P-38 hna:25는 :45로 넘기는 꼴 · P-41 ② 판을 바꾸지 않는 키 변경은 계약 ④에 키 이름 먼저 · P-46 점검 반응은 모든 토큰 블록에서 STOP · P-48 `AK_MOUNTS`는 계약 사본). 부록 B(r0 → r1) · 부록 C(r1 → r2)는 그대로다 — P-47이 든 자리 「부록 C」는 r1 → r2의 기록이라 고치지 않고, r3 자리는 이 표에 적는다.

| 판정 | 검증 id | 고친 것 | r3 자리 |
|---|---|---|---|
| P-38 | VA2-1(컨트롤러 판단) | P-1 꼴 「서 있는 보상 통제 = Access + 강한 비밀번호뿐」을 모두 P-22 꼴(「넷 가운데 서 있는 것은 RL뿐 · 관리 UI는 Access에, 로그인은 강한 akadmin 비밀번호에 기댄다」)로 · hna:25 ③ 끝 문장 = 「… T081 블루프린트 뒤에 선다 — G2부터 T081까지의 보상 통제는 아래 「보상 통제:」 줄의 T080 보정 문장대로다(사용자 결정 2026-12-03(`design/t080-design.md` §0-1 Q7) — 받아들인 위험)」 — Q6 = A일 때 ⑧ (A)가 :25를 고치지 않는다 · 주석만 바뀌어 렌더 바이트를 다시 확인하고 탐침을 다시 뽑았다 | §4-2 ③ · ④ 머리 · ⑧ 머리 · §0-5 #13 · 〔80-14〕 · R-3 · D4-5 §8 · D4-4 머리 주석 · 소개 문단 · §0-1 r3 줄 · 증거 r3 `probe-g2/…/ingress.yaml` · D4-6 r3 재렌더 행 |
| P-39 | VA2-2 | `login` 신호 = 운영자의 첫 UI 로그인(U-3 (가) · (나) · L11) 전 · 비밀 아닌 표식 `JT_S0_UI_LOGGED_IN=1`이면 6의 `login`은 판정 0 · `INFO login=<n>`(판정은 그 전 `pre`의 0 기록) · 하네스 S0(UI 로그인 뒤 `post` + 표식 → STOP 아님 · 표식 없이 ≥ 1 → STOP) | §0-2 U-3 · C-14 · D7-1 실행 꼴 · D7-4 전제 · 6 · 끝 줄 · D7-8 S0 · D4-5 §1 · 합격선 9 · VD-T080-oobe · D9 L9 · L11 · §4-1 bootstrap.md 행 · §0-5 #11 |
| P-40 | VA2-3 | 계약 ④ · C-8 ⓑ = 「secretKeyRef를 쓰는 env는 아래 넷 가운데서만이고 짝이 정해져 있다(bootstrap 단계 `none`이면 앞 둘)」 · 15.4 ③ = 부분 집합 판정 · `ak-ok-none` 줄에 「15.4 ③ 통과(부분 집합)」 | §4-2 ② ④ · C-8 ⓑ · D5-2 15.4 ③ · D5-4 `ak-ok-none` |
| P-41 | VA2-4 · VB2-6(②는 컨트롤러 판단) | `AK_CHART_SECRET_KEYS` = 판 키 꼴 `'2026.8.7=<키,키,…>'`(판 = 15.5와 같은 `helm.sh/chart` 라벨 · 판 행이 없으면 FAIL · 판 올림 PR이 한 줄 더한다 — README §6 · 계약 ④) · 판을 바꾸지 않는 키 집합 변경(values `authentik.*` — 예 신뢰 CIDR)은 계약 「(T080)」 줄 ④에 그 키 이름을 먼저(차트 기본 키 밖의 더함 · 뺌만 · 지금 없음 — ⑥의 「계약 먼저」와 같은 급) · 사례 `ak-chart-keys-nover`(사본 기록값에 렌더 판 행 없음 → FAIL) | D5-2 상수 · 15.4 ① · 「값을 바꿀 때」 bullet · §4-2 ② ④ · D4-5 §6 · C-8 ⓒ · 근거 · D4-6 차트 Secret 행(차트 기본 키 실측) · D5-4 · 증거 r3 `eval/` |
| P-42 | VA2-5 | C-9 사본 준비 = 원본에 표식 줄(`^AK_INGRESS_PHASE=` · `^AK_BOOTSTRAP_PHASE=` · 바꾸는 기록값 줄)이 정확히 하나씩(grep 수 = 1)이고 사본의 그 줄 = 의도한 값 — 원본과 같은 값인 조합도 정상 · vts 사례 `ak-copy-same`(사본 값 = 원본 값 → 준비 성공 · 트리는 단계 표식에 닿지 않는 「대상 없음」 부분 트리라 PR-B · T116에서도 기대 불변) | C-9 정함 · 근거 · D5-4 머리 · `ak-copy-same` · 수 · D5-5 ① · 증거 r3 `eval/copyprep-sim.*` |
| P-43 | VA2-6 a–e · g | a §0-5 「한 줄」 칸의 r · P 표지를 뺌(「항목」 칸은 추적용 · 사용자에게 보일 때 뺌) · #5 「렌더 객체 (group, kind, ns, 이름) 정확 집합」 · #6 「2026-12-03 gitops 실측」 / b README §1 「401 · 403(토큰 미인식 — S0 version GET은 403 전부 · S1 · P는 `detail` = `Token invalid/expired`)」 / c 표지 — §0-3 머리 · D4-6 제목 · §4-3 제목 · D13 증거 판 / d U-1 (나) · (다) — §4-1 · D2 · 〔80-11〕 / e ST 끝 줄에 `[env] <분류> → S0`(V `g1`의 두 갈래만) / g ⑤ :374 초안 「위 판별표의 보정과 같이」 | a §0-5 #5 · #6 · #11 · #18 · #20 · 표 뒤 줄 · §5-3 ⓪ / b D4-5 §1 / c §0-3 머리 · D4-6 제목 · §4-3 제목 · D13 / d §4-1 · D2 · 〔80-11〕 / e D7-7 `g1` · 끝 줄 · D7-8 ST · V `g1` / g §4-2 ⑤ |
| P-44 | VB2-1(필수) | 15.10 키 = (group, kind, ns, 이름) · 렌더의 모든 객체 `metadata.namespace` = `AK_RELEASE_NS`(`identity` — 없거나 다르면 FAIL) · group = 14.7 「kind(group 포함)」 선례(`<group>/<kind>` · core는 `/<kind>` — vsh:702) · 계약 ⑩ 「네임스페이스 identity」 · 사례 `ak-ns-es` | D5-2 15.10 · 상수 `AK_OBJECTS` · `AK_RELEASE_NS` · §4-2 ② ⑩ · C-8 ⓖ · D5-4 `ak-ns-es` · D4-6 변이 행 · §0-5 #5 |
| P-45 | VB2-2(필수) | 상수 `AK_ES_DATA`(계약 사본 — ES마다 이름 · `target.name` · `data[]` = (secretKey, remoteRef.key, remoteRef.property) 순서 · 개수 정확 · 항목 키 = {secretKey, remoteRef} · remoteRef 키 = {key, property} · `dataFrom` 0 · `target.template` 0 — 렌더 실측(g1-render.yaml:417–485)이 판정과 같아 그대로 묶음) · `none`이면 `authentik-bootstrap` 행 빠짐 · ⑦의 「bootstrap property를 읽는 ES」를 이 표(15.4 ⑧)로 대체(server env `AUTHENTIK_BOOTSTRAP_*` 0은 그대로) · 계약 ④에 ES data 정확 표 · 사례 `ak-es-noprop` · `ak-es-gjson` · `ak-es-noprop-none` | D5-2 15.4 ⑦ · ⑧ · 상수 · §4-2 ② ④ · C-8 ⓓ · C-1 · D4-2 머리 주석 「내용」 · D4-6 ES 행 · D5-4 사례 셋 · `ak-es-extra` · `ak-bootstrap-none-es` 기대 |
| P-46 | VB2-3 · VA2-6 f(반응은 컨트롤러 판단) | 클립보드 점검 판정(정책 값 0 = 꺼짐 확정 · 사용자 값 1 = 켜짐 → STOP · 값 없음 = 기본 꺼짐 · INFO · 읽기 예외 → STOP · 정책 값이 있으면 정책이 이긴다 · 동기화 사용자 값 이름은 빌더 실측(추론)) · 하네스(값 없음 → 진행 · 정책 0 + 사용자 1 → 진행 · 읽기 예외 → STOP) · RV가 값을 올릴 때 제외 형식 셋을 함께(방법 = 빌더 실측 · 안 되면 레지스트리 판독만 남기고 기록) · 점검 함수 = D7-1 공통 — R · W · RV · S0 · S1 · P `judge`가 정지점 앞에서 돌고 반응은 모두 STOP · finally 근거 = about_Try_Catch_Finally 7.6 원문 · 런북 한 줄 「RV를 창 닫기로 끝냈으면 `Set-Clipboard -Value $null`」 · §0-5 #4 문구 | D7-1 · D7-2 · D7-3 · D7-3a 1 · 3 · `finally` · D7-4 · D7-5 · D7-6 정지점 · D7-8 ST · RV · D7-9 ⓐ ⓑ · C-7 · §0-5 #4 · §4-1 bootstrap.md 행 · §0 기준(Microsoft Learn) |
| P-47 | VB2-4 | Q4 읽는 주체에 argocd-server(상류 `install.yaml` ClusterRole — 전 ns Secret get · 공개 호스트 `argo.` 뒤 · 원문) · Traefik(K3s 묶음 차트 — 전 ns secrets get · list · watch · 추론 → 운영자가 관리자 kubeconfig로 ClusterRole 확인 · 기록만) · Argo 애플리케이션 컨트롤러는 원문(`*`/`*`/`*`)으로 · 결정 Q4 불변 · #15 명시 확인 문장에 같은 범위 | R-1 · D6 · D4-2 머리 주석 · §0-5 #15 · 〔80-5〕 · §4-2 ④ · §0-1 r3 줄 · VD-T080-rbac(새 행) · D9 L0 · §0 기준. 「부록 C」 자리 = 이 표(부록 C는 r1 → r2 기록이라 그대로) |
| P-48 | VB2-5 · VA2-6 h | Deployment마다 `containers` = 정확히 하나(이름 `server` / `worker`) · `initContainers` 0 · `command` 없음 · `args` = [`server`] / [`worker`](15.3 · 상수 `AK_CONTAINERS`) · `volumes`(이름 · 출처 종류 · 출처 이름) · `volumeMounts`(이름 · 경로 · readOnly · subPath 0) = 렌더 실측 집합(상수 `AK_MOUNTS` — 계약 사본 · 15.13) · 「두 컨테이너」 = 두 주 컨테이너(15.4 ④ ⑦ · 15.6 기준이 하나) · 계약 ③에 같은 문장 · ⑥ = 「두 주 컨테이너(③ — initContainers 없음)」(15.6과 같은 문구) · 사례 `ak-sidecar` · `ak-init` · `ak-mount-extra` · `b2-sa-deprecated` 기록만 | D5-2 15.3 · 15.4 ④ ⑦ · 15.6 · 15.13 · 상수 · 끝 bullet · §4-2 ② ③ ⑥ ⑬ · C-8 ⓘ ⓜ · D4-6 Deployment 행 · 변이 행 · D5-4 사례 셋 |
| P-49 | VB2-7 · VB2-8 · VB2-9 | 15.0 받기 = `curl -q -fsSL --proto =https --proto-redir =https --max-time 60 --max-filesize 1048576`(1 MiB — 실측 122,343바이트) · 상대 URL은 repo URL 기준으로 푼 뒤 `https://`가 아니면 FAIL · FAIL 줄에는 URL까지만 / P `judge post` = `actions=login_failed`(하네스 shim이 질의를 본다) / 403 `detail` 대조 = `[string]::Equals($d, 'Token invalid/expired', [StringComparison]::Ordinal)` · JSON 파싱 실패 · `detail` 없음 → FAIL(본문 출력 0) · 하네스(비JSON 403 · 대소문자만 다른 문자열 → FAIL) | D5-2 15.0 · §4-2 ② ⓪ · C-8 ⓚ · D5-5 ③ / D7-6 `post` · D7-8 P `judge` / C-14 · D7-4 2 · D7-5 · D7-6 `pre` · D7-8 S0 · S1 · P `judge` |

- 메타(판정 밖의 따라 고침): 상태 · 경과 11–13 · 입력 · 기준(gitops `cb3ba13` 다시 fetch · 검증 B r2 원문 줄) · 표기(P-38–P-49 · 〔VA2-n〕 · 〔VB2-n〕) · 수 — 사례 100 → 109 · 사본 넷 → 여섯 · 시간 ≈ 24분 → ≈ 24분 40초(합격선 4 · D5-3 · D5-4 · D8 · R-14 — 26분 재계산선 셋 그대로) · 합격선 16 그대로 · §5-4 「빌더 인계」(새 절 — 비어 있음) · 이 부록.

**r3 작성자가 판정 밖에서 정한 것**(검증 대상 — 판정 문장을 넓히지 않는 범위)

| 자리 | 정한 것 | 까닭 |
|---|---|---|
| D5-2 15.3 · 15.13 · §4-2 ③ ⑥ ⑬ | P-48의 두 문장을 나눠 실음 — 컨테이너 꼴은 15.3 · 계약 ③, 볼륨 · 마운트 정확 집합은 15.13 · 계약 ⑬(r2의 볼륨 허용 목록을 대신) · ⑥은 「두 주 컨테이너(③ — initContainers 없음)」 | 판정 「계약 ③ 또는 ⑥에 같은 문장(initContainers 없음 — 15.6과 같은 문구)」의 문장을 ③에 두고, 마운트 목록은 이미 볼륨을 적는 ⑬에 두어 조항 번호 ↔ 검사 번호가 하나로 맞물리게 했다(기존 15.13 사례 셋 그대로) |
| D5-2 15.4 ⑧ | ES data 표를 15.4의 새 하위 항목 ⑧로 · ⑦은 ⑧을 가리킨다 | 표는 bootstrap 밖의 ES 둘도 덮는다 — 단계 표식(⑦)과 따로 둬야 `none`에서도 같은 규칙이 돈다 |
| D5-2 상수 꼴 | `AK_ES_DATA` · `AK_MOUNTS` = 세로 막대로 마디를 나눈 원소(`@<단계>` 꼴은 `AK_OBJECTS`와 같음) · readOnly는 `ro` / `-`(키 없음) · `AK_CONTAINERS` = `<Deployment>=<이름>` · `AK_OBJECTS` = `<group>/<kind>/<이름>`(core = 빈 group) | 렌더는 블루프린트 마운트에 readOnly 키가 없다(false와 가른다) · group 꼴은 vsh:702 `APP_KIND_WHITELIST`가 이미 쓴다 |
| D5-2 15.0 | `--max-filesize 1048576`(1 MiB) | 판정 「실측 크기 기준 정수 MiB」 — tgz 122,343바이트를 담는 가장 작은 정수 MiB · 바이트로 적어 curl 판의 단위 접미 지원과 무관하게 |
| D5-2 15.4 ③ | `none`이면 앞 둘만 허용(표 밖 = FAIL · 빠진 것은 ④ · ⑦이 본다) | 판정 문장 「(bootstrap 단계 `none`이면 앞 둘)」을 글자대로 — 「앞 둘」은 vsh 상수 순서(`AUTHENTIK_POSTGRESQL__PASSWORD` · `AUTHENTIK_SECRET_KEY`) |
| D7-4 6 · 런북 | 「UI 로그인은 S0 `pre`가 `login=0`으로 PASS한 뒤에만」 · 표식 값은 `1`만(밖이면 `FAIL arg`) · 표식이 켜져도 email · is_active · internal 집합은 판정 | 판정 「판정은 그 전 `pre`의 0 기록에 기댄다」의 전제를 절차로 지키고, 오타 표식이 조용히 무시되지 않게 |
| D7-1 클립보드 점검 | 기기 간 동기화 사용자 값 이름을 못 찾으면 「값 없음」으로 두지 않고 기록 · 창 D 체크리스트에 맡김 · 블록마다 끝 줄 꼴 `<블록> STOP clipboard-…` | 「값 없음 = 기본 꺼짐」은 이름을 아는 값에만 맞다(모르는 이름을 「없음」으로 읽으면 켜진 PC를 지나보낸다 — 추론) |
| C-1 · D4-2 머리 주석 「내용」 | ES 셋의 data · target을 15.4 ⑧ 표가 본다 · property를 지우거나 바꾸지 않는다 | P-45의 직접 자리는 아니지만 D4-2 주석이 P-47로 어차피 바뀌어, 운영자가 읽는 파일에 같은 규칙을 남겼다(렌더 불변 — 증거 r3) |
| §3 VD-T080-rbac · D9 L0 | 새 VD 행 · L0 운영자 읽기(이름 · verbs만) | P-47 「운영자가 관리자 kubeconfig로 ClusterRole을 확인한다(기록만)」의 시점 · 방법 자리 |
| D5-4 `ak-copy-same` | 트리 = Deployment 둘을 지운 「대상 없음」 부분 트리(`ak-no-deploy`와 같음) | 사본 값 = 원본 값이라 원본의 단계 표식이 PR-A · PR-B · T116마다 다르다 — G1 렌더 사본 트리를 쓰면 PR-B(`g2`)에서 15.10이 Ingress 부재로 FAIL해 P-15 「PR-B · T116에서 기대 불변」이 깨진다. 단계 표식에 닿지 않는 트리라야 기대가 늘 같다 |
| D5-2 15.6 | 「그 밖의 `/etc/pg` 아래 마운트는 15.13이 막는다」 단서 | `ak-mount-extra`(subPath로 CA 파일 덮기)를 판정하는 검사가 15.13 하나임을 적었다 |
| D5-4 `ak-es-extra` · `ak-bootstrap-none-es` | 기대 「… property」 → 「… ES data」 · 조항 ⑧(`ak-bootstrap-none-es`는 + ⑩) | P-45가 ⑦의 property 판정을 ⑧ 표로 바꿔 FAIL 줄의 내용이 바뀐다(r3 평가기 실측 — 두 사례 모두 15.4 ⑧ · 15.10에 걸린다) |
| D4-6 · D5-2 | 15 AK 「차트 기본 키」 = 그 판의 기본 values로 렌더되는 키(차트 `values.yaml` `authentik:` 실측 — 2026.8.7은 우리 values가 키를 늘리거나 줄이지 않는다 → 「지금 없음」) | P-41 ② 「차트 기본 키 밖의 더함 · 뺌만 계약에 이름으로」의 기준을 실측으로 고정 |

**r3 평가**(증거 r3 `eval/eval-r3.log` — 평가기 `eval/ak-eval-r3.mjs`는 r2 평가기 사본을 r3 D5-2 문면 그대로 고친 것 · 렌더 = `eval/run-variants-r3.sh`가 r3 탐침 트리로 다시 만든 것)

| 묶음 | 사례 | 기대 | 기대대로 | 어긋남 |
|---|---|---|---|---|
| A 기본 · 단계 바꿈 | 8 | 기본 넷(G1 `g1/worker-only` · G2 `g2/worker-only` · `ok-none` `g1/none` · `ok-g2-none` `g2/none`) PASS · 바꿈 넷 잡힘 | 8 | 0 — 거짓 FAIL 0 |
| B 검증 B r1 변이(r3 트리로 다시 렌더) | 36 | 잡힘 | 36 | 0 |
| C r2 새 변이(r3 트리로 다시 렌더) | 14 | 잡힘 | 14 | 0 |
| R3 r3 새 사례 | 8 | 잡힘(`ak-ns-es` 15.10 · `ak-es-noprop` · `ak-es-gjson` · `ak-es-noprop-none` 15.4 ⑧ · `ak-sidecar` · `ak-init` 15.3 · `ak-mount-extra` 15.13 · 차트 키 판 행 없음 15.4 ①) | 8 | 0 |
| D 검증 B r2 새 탐침(렌더 사본 — 증거 r3 `variants/vb2/`) | 9 | 여덟 잡힘(`b2-ns-es-*` 15.10 · `b2-es-*` 15.4 ⑧ · `b2-sidecar` · `b2-init-sslmode` 15.3 · `b2-ca-subpath` 15.13) · `b2-sa-deprecated` 통과(기록만 — P-48) | 9 | 0 |
| 15.11(r2 평가기 — 15.11 문면 불변) | 15 | 사례별 | 15 | 0 |
| 합계 | 90 | | 90 | 0 |

- 렌더 대조(증거 r3 `render-compare.txt`): r3 트리로 다시 만든 54(A 넷 · B 36 · C 14) = 검증 B가 r2 트리로 만든 렌더와 바이트까지 같다 · r2 증거 변이 렌더 14 + `ak-ok-none` = 같다 · r3 새 변이 여섯 = 검증 B 새 탐침 렌더와 바이트까지 같다(`ak-init`만 다르다 — 주 컨테이너와 같은 env를 둔 꼴이라 15.3만 걸리게 했다 · 검증 B의 `b2-init-sslmode`는 SSLMODE를 바꾼 꼴).
- 사본 준비 규칙(증거 r3 `eval/copyprep-sim.log` — 가짜 원본 조각에 판정 문장만 돌림 · 실제 vsh · vts는 PR-A가 만든다): r2 문구(차이 줄 1)는 같은 값 조합 넷(PR-A `g1 · worker-only` · PR-B `g2 · worker-only` · T116 `g1 · none` · `ak-copy-same`)을 모두 「준비 실패」로 보고, 표식 줄이 둘인 원본은 통과시킨다 · r3 문구는 열 가운데 정상 여덟을 받고 원본 표식 줄 둘 · 없음을 막는다(10/10).

## 부록 E. r3 → 확정 대응표(판정 P-50–P-52 · 검증 지적 · 확정 자리)

판정 문장대로 반영했다(마지막 회차 — 검증 A · B 막음 0 · 결정 정본 「설계 r3 검증 처리」). 부록 B(r0 → r1) · 부록 C(r1 → r2) · 부록 D(r2 → r3)는 그대로다.

| 판정 | 검증 id | 고친 것 | 확정 자리 |
|---|---|---|---|
| P-50 | VA3-1 · VB3-2 | 15.4 ⑧에 ES `spec.target` 키 = 정확히 {`creationPolicy`, `name`} · `creationPolicy` = `Owner`(렌더 실측 — g1-render.yaml:439–441 · :461–463 · :483–485) · 계약 「(T080)」 줄 ④ 끝에 「`target` 키는 `name` · `creationPolicy`(`Owner`)뿐」 · 사례 `ak-es-target-manifest` · `ak-es-orphan`(④⑧ · 기본 사본) · 오늘 효과 0(일반 대상은 라이브 ESO에서 꺼짐 · `Orphan`은 §5-2 2단계 확인이 잡음) — 같은 급의 방어 겹 | D5-2 15.4 ⑧ · 상수 bullet(`AK_ES_DATA` 실측 문장 뒤) · §4-2 ② ④ · ② 머리 · C-8 항목 · ⓓ · 근거 · D5-4 사례 둘 · 수 · D4-6 ES 행 · 변이 행 둘 · §0-5 #5 · 합격선 2 · 그룹 PASS 줄 꼴 |
| P-51 | VB3-1 (가) | 15.3에 주 컨테이너 `lifecycle` 0 · 프로브 셋(startup · liveness · readiness)의 처리기 = 렌더 실측 꼴 정확(새 상수 `AK_PROBES` — 계약 사본: server `httpGet`(키 = 정확히 {`path`, `port`}) live · startup `/-/health/live/` · ready `/-/health/ready/` · 포트 `http` / worker `exec` [`ak`, `healthcheck`] 셋) · 시간 값(지연 · 주기 · 임계)은 묶지 않음(U-2) · 까닭 = exec 프로브 출력이 kubelet 이벤트에 실리고 agent-view가 이벤트 · 로그를 읽는다(의도적 변경 경로 — 〔VB2-5〕 `command` · `args`와 같은 급) · 계약 「(T080)」 줄 ③ 끝에 한 마디 · 사례 `ak-probe-exec` · `ak-lifecycle`(③ · 기본 사본) | D5-2 15.3 · 코드 상수 줄 · 새 상수 bullet `AK_PROBES` · 「값을 바꿀 때」 bullet · §4-2 ② ③ · ② 머리 · C-8 항목 · ⓜ · 근거 · D5-4 사례 둘 · 수 · D4-6 Deployment 행 · 변이 행 둘 · D4-5 §6 · §0-5 #5 · 합격선 2 · 그룹 PASS 줄 꼴 |
| P-52 ① | VA3-2(대안) | 계약 hna:45 ④의 「… 인터넷에 닿는 argocd-server · Traefik도 읽는다」 → 「… argocd-server · Traefik(추론 — T080 VD-T080-rbac)도 읽는다」(#15 문구 · VD-T080-rbac 행은 그대로) | §4-2 ④ 원문 · ④ 머리 |
| P-52 ② | VA3-3 | D4-6 변이 표 「잡는 검사」 — `ak-es-extra` 15.4 ⑦ → ⑧ · `ak-ok-none`에 ⑧ | D4-6 변이 표 두 행 |
| P-52 ③ | VB3-3 | §4-3 T081 행에 「블루프린트 `!Env`로 bootstrap · SECRET_KEY · DB 비밀번호 env 이름을 읽는 것 0(T081 검사)」 | §4-3 T081 행 · §4-3 머리 |
| P-52 ④ | VA3-4–VA3-7 · VB3-4–VB3-11 | §5-4 빌더 인계 표 열두 행(출처 · 넘기는 것 · 받는 쪽은 검증 문서 글 그대로 · 줄 번호는 r3 판) · 닫힌 지적 한 줄(VA3-1 · VB3-1 · VB3-2 = P-50 · P-51 / VA3-2 · VA3-3 · VB3-3 = P-52 확정 고침) | §5-4 |

- 수(판정 「수」 줄): 사례 109 → 113(순수 매니페스트 105 → 109 · 기본 사본 91 → 95 · 사본 파일 여섯 그대로) · 시간 +약 14 s → ≈ 24분 54초(30분 한도 여유 ≈ 5분 6초 · 26분 재계산선 그대로) — 합격선 4 · D5-3 · D5-4 수 · 시간 · D5-5 ③ · D8 PR-A 행 · R-14.
- 메타(판정 밖의 따라 고침): 상태(확정 · 사용자 확인 · 막음 0 · 다음 단계) · 경과 13–16(13의 「이 문서」 → r3 판 줄 수 · sha256) · 입력(결정 정본 두 절 · 검증 r3 · 증거 final) · 기준(gitops fetch 0 · 확정 렌더) · 표기(P-50–P-52 · 〔VA3-n〕 · 〔VB3-n〕) · §0-1 확정 줄 · §0-2 U-1 답 줄 · §0-5 표 뒤 확인 줄 · §5-3 ⓪ · D4-6 제목 · 확정 재렌더 행 · 변이 머리 문단 · 각 절 머리의 「확정 — P-n」 표지 · 이 부록.

**확정 작성자가 판정 밖에서 정한 것**(판정 문장을 넓히지 않는 범위 — 확정 대조 대상)

| 자리 | 정한 것 | 까닭 |
|---|---|---|
| D5-2 15.3 · 계약 ③ | 프로브 셋은 셋 모두 있어야 한다(없음 = FAIL) · 처리기 키(`exec` · `httpGet` · `tcpSocket` · `grpc`)는 정확히 하나 · exec 키 = 정확히 {`command`} · 묶지 않는 시간 값 목록에 프로브 필드 `terminationGracePeriodSeconds`를 넣음 | 판정 「처리기 = 렌더 실측 꼴 정확」을 글자대로 — 프로브를 지우거나 처리기를 하나 더 두는 변경도 「정확」이 아니다. 시간 값이 아닌 키만 묶는다(증거 final `eval/readings-final.log` — 프로브 없음 · 처리기 둘 · httpGet `scheme` · 숫자 포트 · 다른 경로 · exec 키 더함 = FAIL / `failureThreshold` · `periodSeconds` · `terminationGracePeriodSeconds` = PASS) |
| D5-2 상수 꼴 | `AK_PROBES` 원소 = Deployment · 프로브 이름 · 처리기 · (httpGet이면 path · 포트 이름 / exec이면 command 원소를 쉼표로 이은 것)을 세로 막대로 이은 꼴 | `AK_MOUNTS` · `AK_ES_DATA`와 같은 꼴 · 처리기만 담아 시간 값이 섞이지 않게 |
| D5-2 15.4 ⑧ | 새 상수를 두지 않는다(`target` 키 정확 집합 · `Owner`는 판정에 고정 — 계약 ④ 사본) · FAIL 줄은 「ES data」 꼴 | 판정이 상수를 정하지 않았다 · 사례 기대 「… ES data」(〔VA3-1〕)와 맞춘다 |
| D4-6 · D5-4 | 새 변이 넷의 정의 = 검증 B r3 새 탐침 D3 넷(`b3-es-manifest-cm` · `b3-es-orphan` · `b3-wk-probe-exec` · `b3-wk-lifecycle`)과 같은 값 → 렌더 바이트 같음 | 검증 B가 지났던 것을 같은 입력으로 닫는지 보인다 |
| D4-6 변이 표 · D4-5 §6 · 합격선 2 · 그룹 PASS 줄 · §0-5 #5 | 새 사례 넷의 변이 행 · 판 올림 확인 목록에 `AK_PROBES` · 검사 목록에 한 마디씩 | 「변이 근거 = D4-6」(D5-4 머리) · 새 계약 사본 상수는 판 올림 때 다시 잰다(r3의 `AK_OBJECTS` · `AK_MOUNTS`와 같은 꼴) · §0-5 #5는 이견만 받는 행이라 명시 확인 일곱과 무관 |
| D4-2 머리 주석 「내용」 | 고치지 않음 — 「target.name · data 항목 … 계약 ④의 표 그대로(15.4 ⑧ · dataFrom · target.template 금지)」 | 주석은 여전히 맞고(`creationPolicy: Owner`는 YAML에 있다), 고치면 D4-2 사본과 렌더 탐침을 다시 떠야 한다 — D4를 r3 그대로 두어 증거 r3가 D4 사본의 정본으로 남는다 |
| §3 VD-T080-rbac 행 | 고치지 않음 | P-52가 〔VA3-2〕의 대안(계약 문장에 추론 표기)을 골랐다 — 고칠 자리를 넓히는 본안은 택하지 않았다 |

**확정 평가**(증거 final `eval/eval-final.log` — 평가기 `eval/ak-eval-final.mjs`는 r3 평가기 사본을 확정 D5-2 문면 그대로 고친 것 · 앞 90건의 렌더 = 증거 r3 `eval/variants-r3.log`의 sha256과 같은 r3 렌더 그대로 · 새 넷 = `eval/run-variants-final.sh`가 확정 트리로 만든 것)

| 묶음 | 사례 | 기대 | 기대대로 | 어긋남 |
|---|---|---|---|---|
| A 기본 · 단계 바꿈 | 8 | 기본 넷 PASS · 바꿈 넷 잡힘 | 8 | 0 — 거짓 FAIL 0 |
| B 검증 B r1 변이 | 36 | 잡힘 | 36 | 0 |
| C r2 새 변이 | 14 | 잡힘 | 14 | 0 |
| R3 r3 새 사례 | 8 | 잡힘 | 8 | 0 |
| D 검증 B r2 새 탐침 | 9 | 여덟 잡힘 · `b2-sa-deprecated` 통과(기록만) | 9 | 0 |
| 15.11(r2 평가기 — 문면 불변) | 15 | 사례별 | 15 | 0 |
| 소계 — r3의 90건 | 90 | 판정 · FAIL 줄까지 증거 r3 `eval/eval-r3.log`와 같다(그 구간 바이트 비교) | 90 | 0 |
| F 확정 새 사례 | 4 | 잡힘 — `ak-es-target-manifest` · `ak-es-orphan`은 15.4 ⑧ 한 줄씩 · `ak-probe-exec` · `ak-lifecycle`은 15.3 한 줄씩(다른 조항 0) | 4 | 0 |
| 합계 | 94 | | 94 | 0 |

- 빨강 먼저: 새 넷은 r3 평가기를 모두 지난다(`VERDICT=PASS-15AK` 넷 — 판정 P-50 · P-51이 닫는 빈틈 · 같은 로그 끝 「F-before」 · 합계 밖).
- 렌더: 확정 트리(증거 r3 탐침 파일 + 기록값과 sha256이 같은 차트 tgz를 새로 풀어 둔 것)로 다시 만든 G1 · G2 = `c9b07999…0ab4` · `99d800a8…e1ac`(r0–r3와 바이트 같음) · 새 변이 넷 모두 exit 0 · 검증 B r3 새 탐침 렌더와 바이트 같음(증거 final `eval/variants-final.log` · `summary.txt`) · `TMP` · `TEMP` · `TMPDIR` · `HELM_*_HOME` = 세션 스크래치 · 네트워크 0.
- 읽기 확인(합계 밖 · 증거 final `eval/readings-final.log`): G1 렌더를 메모리에서 바꾼 열 가지 — 묶는 여덟(프로브 없음 · 처리기 둘 · httpGet `scheme` · 숫자 포트 · 다른 경로 · exec 키 더함 · ES target `deletionPolicy` · `creationPolicy: Merge`) FAIL · 묶지 않는 둘(`failureThreshold` · `periodSeconds` + `terminationGracePeriodSeconds`) PASS.
