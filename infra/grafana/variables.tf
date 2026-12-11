# 입력 변수. 비밀은 변수로 받지 않는다(토큰 · webhook은 Vault에서만 — providers.tf · data.tf).
# 기본값이 있는 변수는 공개 사실값(스택 URL · 데이터 소스 이름 · 저장소 URL)뿐이다.
# 이 디렉터리는 heredoc · 블록 주석을 쓰지 않는다(tests/scripts/grafana-config.tests.ps1의 중괄호 파서 전제 — 사례 hcl-1).

variable "grafana_url" {
  description = "Grafana Cloud 스택 URL(spec 가정 — 스택 joshuatech)."
  type        = string
  default     = "https://joshuatech.grafana.net/"

  validation {
    condition     = can(regex("^https://[a-z0-9-]+\\.grafana\\.net/$", var.grafana_url))
    error_message = "grafana_url must be a Grafana Cloud stack URL such as https://<stack>.grafana.net/."
  }
}

variable "prometheus_datasource_name" {
  description = "알림 규칙이 질의할 Grafana Cloud 기본 Prometheus 데이터 소스 이름(grafanacloud-<stack>-prom — research OBSERVABILITY-D7)."
  type        = string
  default     = "grafanacloud-joshuatech-prom"

  validation {
    condition     = can(regex("^grafanacloud-[a-z0-9-]+-prom$", var.prometheus_datasource_name))
    error_message = "prometheus_datasource_name must look like grafanacloud-<stack>-prom."
  }
}

# 기본값 없음 — infra/cloudflare operator_email 사고(2026-09-07: 기본값이 있던 변수를 환경 변수 없는 셸의 apply가 조용히 바꿈)와
# 같은 이유로 매번 TF_VAR_alert_email로 명시한다. 값은 대표 메일 정책(contact@joshuatech.dev — 수신 경로가 생긴 뒤)을 따른다.
variable "alert_email" {
  description = "contact point 이메일 수신 주소(TF_VAR_alert_email · 기본값 없음)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email))
    error_message = "alert_email must be a single e-mail address."
  }
}

# 규칙 데이터(alert-rules.json)는 spec · plan 문면 그대로 저장소 상대 경로 docs/runbooks/incident-response.md#<slug>를 들고,
# 알림 메일 · Discord · Grafana UI에서 열리도록 이 값을 앞에 붙인다(공개 저장소 main의 blob 루트 — 끝은 /).
# 절대 URL은 승인 문면(상대 경로)과의 편차로, 2026-12-11 사용자 결정으로 유지한다(build-notes 기록). 링크는 main에
# incident-response.md가 있어야 살므로 첫 apply는 그 뒤에만 한다(README.md 「운영자 절차」 판정 블록 · 시험 readme-pre-2 · runbook-url-abs).
variable "runbook_base_url" {
  description = "알림 annotation runbook_url의 앞부분(저장소 blob 루트 URL · 끝은 /)."
  type        = string
  default     = "https://github.com/joshua92y/joshuatech_ver2/blob/main/"

  validation {
    condition     = can(regex("^https://[^\\s]+/$", var.runbook_base_url))
    error_message = "runbook_base_url must be an https URL ending with a slash."
  }
}
