locals {
  common_labels = {
    managed-by = "terraform"
    config     = "platform-deploy-artifact-registry"
    project    = var.project_id
  }
}

data "terraform_remote_state" "security" {
  count   = var.enable_soc2_compliance ? 1 : 0
  backend = "gcs"
  config = {
    bucket = var.state_bucket
    prefix = "terraform/state/deploy/security"
  }
}

module "artifact_registry" {
  source = "../../modules/artifact_registry"

  project_id                    = var.project_id
  region                        = var.region
  repository_id                 = var.repository_id
  labels                        = local.common_labels
  kms_key_name                  = var.enable_soc2_compliance ? try(data.terraform_remote_state.security[0].outputs.kms_key_id, null) : null
  vulnerability_scanning_config = var.vulnerability_scanning_config
  immutable_tags                = var.immutable_tags
  enable_cleanup_policy         = var.enable_cleanup_policy
  cleanup_keep_count            = var.cleanup_keep_count
}
