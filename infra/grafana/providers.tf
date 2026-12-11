# provider 자격은 .tf · tfvars · 명령줄에 쓰지 않는다.
#   - vault: 운영자 셸의 VAULT_ADDR · VAULT_TOKEN(port-forward 경유 — README.md 「운영자 절차」). provider는 그 토큰으로 child 토큰
#     (TTL 20분)을 만들어 쓰므로 호출 토큰에 auth/token/create가 필요하다(infra/vault/providers.tf와 같은 설정).
#   - grafana: 스택 서비스 계정(Admin) 토큰을 Vault에서 ephemeral로 읽어 auth에 넘긴다 — ephemeral 값은 plan · 상태 파일에 남지 않는다.
#     data 소스로 읽으면 토큰이 상태 파일에 평문(sensitive 표시)으로 남으므로 쓰지 않는다(시험 prov-4가 고정).
#
# Vault 경로(kv v2 마운트 kv) — data-model §8 행(T099 보정 2026-12-11): 「ESO 밖」, infra/grafana OpenTofu만 읽는다.
#   kv/platform/grafana-cloud/iac       {token}                — 스택 Grafana 서비스 계정 토큰(이 스택 전용)
#   kv/platform/grafana-cloud/alerting  {discord_webhook_url}  — contact point의 Discord webhook
# 「ESO 밖」은 infra/vault/policies.tf eso-platform의 grafana-cloud 하위 경로 glob deny 두 줄(data · metadata)이 강제한다
# (시험 grafana-config vault-deny-1). 운영자는 그 deny를 apply · 되읽은 뒤에 두 값을 쓴다(README.md 「운영자 준비물」 3).
locals {
  vault_kv_mount         = "kv"
  vault_grafana_iac_name = "platform/grafana-cloud/iac"
  vault_alerting_name    = "platform/grafana-cloud/alerting"
}

provider "vault" {
  max_lease_ttl_seconds = 1200
}

ephemeral "vault_kv_secret_v2" "grafana_iac" {
  mount = local.vault_kv_mount
  name  = local.vault_grafana_iac_name
}

provider "grafana" {
  url  = var.grafana_url
  auth = ephemeral.vault_kv_secret_v2.grafana_iac.data["token"]
}
