# 노드 재이미지 공용 변수 (T013 노드 B → T014 노드 A가 같은 변수를 재사용한다). 절차·스키마 근거는 instances.tf 머리 주석.
# 이 파일에 비밀은 없다(이미지 OCID·크기뿐). 운영자 SSH 공개 키(실명 joshuatech-ops; 설계 표기 jt-ops)는 tofu 변수가 아니다 —
# OCI API 가 인스턴스 metadata 의 ssh_authorized_keys·user_data 를 launch 뒤 불변으로 취급해 tofu 가 키를 배선할 곳이 없으므로,
# 키 교체는 호스트의 ~ubuntu/.ssh/authorized_keys 에서 한다(T013 은 instances.tf 6단계 수동, T014 는 host-prep.sh).
# 부트스트랩 창(T013/T014 · T035–T039)의 임시 SSH 규칙 CIDR 은 변수로 두지 않았다 — 그 규칙은 tofu 밖(OCI CLI)에서 넣고 뺐다(instances.tf 머리 주석
# "스키마·API 근거"의 임시 SSH 22 항목 — 부트스트랩 창 한정 서술 · .claude/rules/infra.md 부트스트랩 예외). 그 뒤의 비상 22 는 이 파일 끝
# break_glass_ssh_cidr 변수 + network.tf break_glass_ssh 다(T114 보정 2026-12-14 — count 게이트 · tofu.tests.ps1 nsg-3/nsg-4 예외 · break-glass.md).
# provider 별 접속 변수(oci_auth·oci_config_profile·compartment_ocid)는 providers.tf, 예산 변수는 budget.tf 에 그대로 둔다.

# Canonical-Ubuntu-24.04-aarch64-2026.07.17-0 (ap-chuncheon-1, VM.Standard.A1.Flex = aarch64). tasks.md T013 문면으로 고정.
# 이미지를 올릴 때는 이 기본값 하나만 바꾼다 — 두 노드가 같은 이미지에서 떠야 한다(T014 가 노드 A에 같은 변수를 배선한다).
variable "ubuntu_2404_image_ocid" {
  type        = string
  description = "노드 부트 이미지 OCID: Canonical-Ubuntu-24.04-aarch64-2026.07.17-0 (ap-chuncheon-1). T013(노드 B)·T014(노드 A) 재이미지 공용."
  default     = "ocid1.image.oc1.ap-chuncheon-1.aaaaaaaalxokbvhkaibe6ieaosyvzxih2xyglm3ypyiedbg3x4rpifmauw5a"

  validation {
    condition     = startswith(var.ubuntu_2404_image_ocid, "ocid1.image.oc1.ap-chuncheon-1.")
    error_message = "ubuntu_2404_image_ocid must be an image OCID of region ap-chuncheon-1 (prefix ocid1.image.oc1.ap-chuncheon-1.)."
  }
}

# 부트 볼륨 크기(GB): 47 → 100 (T013/T014). OCI 최소 50.
# Always Free 블록 스토리지 총량은 200 GB 다 — is_preserve_boot_volume_enabled = true 로 교체하면 창 동안 구·신 볼륨이 공존하므로
# 노드 B 교체 창 = 47(A) + 47(B 구) + 100(B 신) = 194, 노드 A(T014) 창 = 100(B) + 47(A 구) + 100(A 신) = 247.
# T014 전에 테넌시 한도(oci limits resource-availability get --service-name block-storage --limit-name total-storage-gb)를 확인할 것.
variable "node_boot_volume_size_gb" {
  type        = number
  description = "노드 부트 볼륨 크기(GB). 기본 100 (T013/T014). 정수, 50 이상."
  default     = 100

  validation {
    condition     = var.node_boot_volume_size_gb >= 50 && floor(var.node_boot_volume_size_gb) == var.node_boot_volume_size_gb
    error_message = "node_boot_volume_size_gb must be an integer >= 50 (OCI minimum boot volume size)."
  }
}

# break-glass 22(FR-015 · T114 보정 2026-12-14): 운영자 공인 IPv4 하나를 <ip>/32 로 받으면 network.tf 의 break_glass_ssh 가
# nsg-cluster 에 22/tcp ingress 규칙 하나를 연다. 기본값 null = 규칙 0 — 정기 plan · apply 는 이 변수를 주지 않는다.
# 정본 = specs/003-platform-foundation/contracts/hostnames-and-access.md §오리진 보호 3중, 열고 닫는 절차 = docs/runbooks/break-glass.md 「22 임시 개방」.
# 값은 그 런북 블록의 -var 로만 준다 — TF_VAR_break_glass_ssh_cidr · tfvars 에 남기면 다음 정기 plan 이 창을 닫지 못한다(런북 블록이 둘 다 거부한다).
# validation 1: IPv4 주소 하나 + /32 만 받는다 — 0.0.0.0/0 · 다른 접두 길이(대역) · IPv6 · 접두 없음 · 255 초과 옥텟 · 앞자리 0 은 거부.
# validation 2(fix-r1 F4): 비공인 /32 거부 — 0/8 · 10/8 · 100.64/10 · 127/8 · 169.254/16 · 172.16/12 · 192.168/16 · 224/4 · 240/4(255.255.255.255 포함).
#   문서용 RFC 5737 대역(192.0.2.0/24 · 198.51.100.0/24 · 203.0.113.0/24)은 받는다(런북 예시 · 하네스 픽스처가 쓴다). 런북 O1 의 입력 검사가 같은 목록이다.
# HCL 은 || 양쪽을 평가하므로 null · 꼴이 틀린 값에서 오류가 나는 regex() · cidrcontains() 는 can() · try() 로 감싼다(== null 쪽이 참이면 통과).
# 시험: tests/infra/tofu.tests.ps1 nsg-bg-1(모양) · nsg-bg-7(이 블록만 담은 임시 디렉터리에서 받음 · 거부 값 실측).
variable "break_glass_ssh_cidr" {
  type        = string
  default     = null
  nullable    = true
  description = "break-glass 22/tcp 임시 규칙의 운영자 공인 IPv4 <ip>/32 (기본 null = 규칙 없음). docs/runbooks/break-glass.md 절차의 -var 로만 준다."

  validation {
    condition     = var.break_glass_ssh_cidr == null || can(regex("^((25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])\\.){3}(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])/32$", var.break_glass_ssh_cidr))
    error_message = "break_glass_ssh_cidr 는 null 이거나 IPv4 주소 하나의 /32 여야 한다(예: 203.0.113.7/32) — 0.0.0.0/0 · 다른 접두 길이(대역) · IPv6 · 접두 없음 · 255 초과 옥텟 · 앞자리 0 은 거부한다."
  }

  validation {
    condition     = var.break_glass_ssh_cidr == null || try(alltrue([for r in ["0.0.0.0/8", "10.0.0.0/8", "100.64.0.0/10", "127.0.0.0/8", "169.254.0.0/16", "172.16.0.0/12", "192.168.0.0/16", "224.0.0.0/4", "240.0.0.0/4"] : !cidrcontains(r, var.break_glass_ssh_cidr)]), false)
    error_message = "break_glass_ssh_cidr 는 공인 IPv4 /32 여야 한다 — 0.0.0.0/8 · 10.0.0.0/8 · 100.64.0.0/10 · 127.0.0.0/8 · 169.254.0.0/16 · 172.16.0.0/12 · 192.168.0.0/16 · 224.0.0.0/4 · 240.0.0.0/4(255.255.255.255 포함) 안의 주소는 거부한다."
  }
}
