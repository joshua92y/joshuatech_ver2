# infra/grafana — Grafana Cloud 스택(joshuatech.grafana.net) 관측 자원 스택(T099):
#   대시보드 3 · 알림 규칙 13(규칙 그룹 1) · mute timing 1 · contact point 1 · 알림 정책(루트 + 하위 1) · 폴더 1.
# provider 핀은 grafana(관측 자원)와 vault(서비스 계정 토큰 · Discord webhook을 읽는 쪽 — infra/vault와 같은 핀) 둘이다.
# `.terraform.lock.hcl`을 커밋한다(registry.opentofu.org/grafana/grafana 4.45.x · hashicorp/vault 5.11.0).
#
# required_version: ephemeral 자원(OpenTofu 1.11+)을 provider 설정에 쓰므로 1.11 미만은 받지 않는다. 다른 스택과 같은 하한을 둔다.
#
# 이 스택이 소유하지 "않는" 것:
#   - Alloy · k8s-monitoring 차트 · 스크레이프 선언 → platform-gitops `platform/monitoring/`(T098)
#   - Grafana Cloud access policy 토큰(Alloy 전송용) → Vault `kv/platform/grafana-cloud`(data-model §8 · T098)
#   - 서비스 계정 · 토큰 발급, Vault 값 쓰기 → 운영자(README.md 「운영자 준비물」)
terraform {
  required_version = ">= 1.12.6"

  required_providers {
    grafana = {
      source  = "grafana/grafana"
      version = "~> 4.45.0"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.11.0"
    }
  }
}
