# 원격 상태: OCI Object Storage S3 호환 API (버킷 joshuatech-tfstate) — infra/oci · infra/cloudflare · infra/vault와 같은 버킷, 키만 다르다.
#
# 운영자 전용 — 에이전트는 init -backend=false · validate · fmt까지만 실행한다(plan · apply 금지). 절차는 README.md 「운영자 절차」.
#
# 상태 파일에 들어가는 비밀(버킷은 비공개 · 버저닝 유지, plan 파일은 로컬에 남기지 않는다):
#   - Discord webhook URL — contact point의 discord.url과 data.vault_kv_secret_v2.alerting이 상태에 남는다(둘 다 sensitive 표시).
#     provider 4.45.x의 contact point에는 write-only 속성이 없어 피할 수 없다.
#   - 서비스 계정 토큰은 남지 않는다 — ephemeral 자원으로만 읽어 provider 설정에 넘긴다(providers.tf).
#
# profile "joshuatech-tfstate": 운영자가 svc-tfstate 사용자의 Customer Secret Key를 로컬 ~/.aws/credentials에 보관한다.
terraform {
  backend "s3" {
    bucket  = "joshuatech-tfstate"
    key     = "grafana/terraform.tfstate"
    region  = "ap-chuncheon-1"
    profile = "joshuatech-tfstate"

    # 테넌시 Object Storage 네임스페이스 엔드포인트 — infra/vault/backend.tf와 같은 값이다.
    endpoints = {
      s3 = "https://axvjykgvo2m1.compat.objectstorage.ap-chuncheon-1.oraclecloud.com"
    }

    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true
    use_path_style              = true

    # OCI S3 호환 API는 조건부 쓰기 기반 lockfile을 지원하지 않는다.
    use_lockfile = false
  }
}
