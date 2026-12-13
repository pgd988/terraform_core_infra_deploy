locals {
  common_labels = {
    managed-by = "terraform"
    config     = "platform-deploy-redis"
    project    = var.project_id
  }

  network_id = try(data.terraform_remote_state.network.outputs.network_id, "projects/${var.project_id}/global/networks/core-vpc")
}

data "terraform_remote_state" "network" {
  backend = "gcs"
  config = {
    bucket = var.state_bucket
    prefix = "terraform/state/deploy/network"
  }
}

module "redis" {
  source = "../../modules/cloud_redis"

  create_redis                 = var.enable_redis
  project_id                   = var.project_id
  name                         = var.redis_name
  region                       = var.region
  zone                         = var.zone
  network_id                   = local.network_id
  tier                         = var.tier
  memory_size_gb               = var.memory_size_gb
  redis_version                = var.redis_version
  transit_encryption_mode      = var.transit_encryption_mode
  store_auth_in_secret_manager = var.store_auth_in_secret_manager
  labels                       = local.common_labels
}
