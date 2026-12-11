# 대시보드 3개(T099 · spec US7 AC1): 노드 RAM 예산 · pod 오류율(+ ESO ExternalSecret Ready 아님 — plan §Observability 알림 없는 지표) ·
# outbox/Kafka(outbox pending · oldest age · 브로커 under-replicated).
# 컨슈머 lag은 SP-2(kafkaExporter)라 넣지 않는다. JSON 원문은 dashboards/<이름>.json이고 uid는 jt-<이름>이다.
# 패널 데이터 소스는 템플릿 변수 datasource(Prometheus 유형)로 고른다 — 스택마다 다른 데이터 소스 uid를 JSON에 고정하지 않는다.

locals {
  dashboard_names = ["node-ram-budget", "pod-error-rate", "outbox-kafka"]
}

# 알림 규칙과 대시보드가 함께 사는 폴더. 비어 있지 않으면 지우지 않는다(손으로 둔 대시보드 보호).
resource "grafana_folder" "platform" {
  uid                          = "jt-platform"
  title                        = "JoshuaTech Platform"
  prevent_destroy_if_not_empty = true
}

resource "grafana_dashboard" "platform" {
  for_each = toset(local.dashboard_names)

  folder      = grafana_folder.platform.uid
  config_json = file("${path.module}/dashboards/${each.key}.json")
}
