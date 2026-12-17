# 읽기 전용 조회 두 가지.

# Grafana Cloud 기본 Prometheus 데이터 소스(알림 규칙 질의 A의 대상). 대시보드는 uid를 고정하지 않고 템플릿 변수로 고른다.
data "grafana_data_source" "prometheus" {
  name = var.prometheus_datasource_name
}

# contact point의 Discord webhook URL. contact point 속성(discord.url)이 상태에 저장되므로 ephemeral로 읽어도 이득이 없다
# (ephemeral 값은 write-only가 아닌 자원 속성에 넣을 수 없다) — data 소스로 읽고, 상태 버킷의 비공개 · 버저닝에 기댄다(backend.tf).
# `tofu validate`가 이 data 소스에 "Deprecated … use new Ephemeral KVV2 Secret resource" 경고 2건을 낸다(vault provider 5.11.0).
# 그 대체(ephemeral)는 grafana 4.45.x의 discord.url(write-only 변형 없음)에 넣을 수 없어 지금은 이 꼴이 유일하다.
# provider가 discord.url의 write-only 변형을 내면 ephemeral로 옮긴다(그때 상태에서 webhook URL이 빠진다).
data "vault_kv_secret_v2" "alerting" {
  mount = local.vault_kv_mount
  name  = local.vault_alerting_name
}
