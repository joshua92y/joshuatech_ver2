# 출력에는 비밀을 두지 않는다(폴더 uid · 대시보드 URL · 규칙 이름뿐 — T096 검사 대조용).
output "folder_uid" {
  description = "알림 규칙 · 대시보드 폴더 uid"
  value       = grafana_folder.platform.uid
}

output "dashboard_urls" {
  description = "대시보드 3개의 URL(이름 → URL)"
  value       = { for name, d in grafana_dashboard.platform : name => d.url }
}

output "alert_rule_names" {
  description = "알림 규칙 이름 13개(alert-rules.json 순서)"
  value       = [for r in local.alert_rules : r.name]
}
