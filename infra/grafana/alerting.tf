# 알림 규칙 13개 · contact point · mute timing · 알림 정책(T099 · FR-040 · FR-048).
#
# 식 · 임계 · 지속시간의 정본은 plan §Observability & Rollback 알림 표 한 곳이다. 규칙 데이터는 alert-rules.json에 두고
# tests/scripts/grafana-config.tests.ps1이 규칙마다 그 표의 행(조건 칸 원문 · 백틱 조각 · 지속시간)에 고정한다 — 표가 바뀌면 시험이 먼저 빨개진다.
# 표에 지속시간이 없는 행은 for = 0s(첫 평가에서 발화)다.
#
# 평가 방식(Grafana가 Prometheus 규칙을 들여올 때 쓰는 꼴과 같다): 질의 A = 조건이 들어 있는 PromQL(instant) — 조건을 만족하는
# 시리즈만 돌려준다. 식 B = math is_number/is_nan/is_inf가 A의 모든 시리즈에 1을 내므로 "A에 시리즈가 있으면 발화"가 된다
# (vault_core_unsealed == 0처럼 값이 0인 시리즈도 발화한다). A가 비면 NoData = 정상(OK)이다 — 지표가 끊겨 비는 경우는
# MetricsAbsent(absent() 6개 · 각 30m)가 잡는다.

locals {
  alert_rules = jsondecode(file("${path.module}/alert-rules.json")).rules
}

resource "grafana_rule_group" "platform" {
  name             = "jt-platform"
  folder_uid       = grafana_folder.platform.uid
  interval_seconds = 60

  dynamic "rule" {
    for_each = local.alert_rules

    content {
      name           = rule.value.name
      uid            = "jt-${split("#", rule.value.runbook_url)[1]}"
      condition      = "B"
      for            = rule.value.for
      no_data_state  = "OK"
      exec_err_state = "Error"
      is_paused      = false

      # 알림 정책의 하위 정책(업그레이드 창 mute)이 이 라벨로 고른다.
      labels = {
        team = "platform"
      }

      annotations = {
        summary     = rule.value.summary
        runbook_url = "${var.runbook_base_url}${rule.value.runbook_url}"
      }

      data {
        ref_id         = "A"
        datasource_uid = data.grafana_data_source.prometheus.uid

        relative_time_range {
          from = 600
          to   = 0
        }

        model = jsonencode({
          refId   = "A"
          expr    = rule.value.expr
          instant = true
          range   = false
        })
      }

      data {
        ref_id         = "B"
        datasource_uid = "__expr__"

        relative_time_range {
          from = 0
          to   = 0
        }

        model = jsonencode({
          refId      = "B"
          type       = "math"
          expression = "is_number($A) || is_nan($A) || is_inf($A)"
        })
      }
    }
  }
}

# 수신처 하나에 통합 둘: 이메일(var.alert_email) + Discord(webhook은 Vault — data.tf).
resource "grafana_contact_point" "platform" {
  name = "jt-platform"

  email {
    addresses    = [var.alert_email]
    single_email = true
  }

  discord {
    url                  = data.vault_kv_secret_v2.alerting.data["discord_webhook_url"]
    use_discord_username = false
  }
}

# K3s 업그레이드 창(FR-048 · T037 system-upgrade-controller Plan 창과 같다): 일요일 03:00–05:00 KST.
# 창 안에서는 알림 전송만 멈춘다(규칙 평가는 계속) — 창이 끝난 뒤에도 발화 중이면 다음 group_interval에 전송된다.
resource "grafana_mute_timing" "upgrade_window" {
  name = "k3s-upgrade-window"

  intervals {
    weekdays = ["sunday"]
    location = "Asia/Seoul"

    times {
      start = "03:00"
      end   = "05:00"
    }
  }
}

# 알림 정책 트리 전체(조직 단일 자원 — apply하면 기존 트리를 대체한다). Grafana는 루트 정책에 mute timing을 걸 수 없으므로
# 규칙 라벨 team = platform을 고르는 하위 정책에 건다. 데이터 소스 오류(DatasourceError) 알림도 규칙 라벨을 물려받아 같은 길로 간다.
resource "grafana_notification_policy" "platform" {
  contact_point   = grafana_contact_point.platform.name
  group_by        = ["grafana_folder", "alertname"]
  group_wait      = "30s"
  group_interval  = "5m"
  repeat_interval = "4h"

  policy {
    contact_point = grafana_contact_point.platform.name
    group_by      = ["grafana_folder", "alertname"]
    mute_timings  = [grafana_mute_timing.upgrade_window.name]

    matcher {
      label = "team"
      match = "="
      value = "platform"
    }
  }
}
