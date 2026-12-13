locals {
  common_labels = {
    managed-by = "terraform"
    config     = "platform-deploy-gke"
    project    = var.project_id
  }

  network_id    = try(data.terraform_remote_state.network.outputs.network_id, "projects/${var.project_id}/global/networks/core-vpc")
  subnet_name   = "core-subnet-${var.region}"
  subnetwork_id = try(data.terraform_remote_state.network.outputs.subnets["${var.region}/${local.subnet_name}"].id, "projects/${var.project_id}/regions/${var.region}/subnetworks/${local.subnet_name}")

  node_service_account = var.node_service_account != "" ? var.node_service_account : try(
    data.terraform_remote_state.iam.outputs.service_accounts[var.gke_node_service_account_name],
    "${var.gke_node_service_account_name}@${var.project_id}.iam.gserviceaccount.com"
  )

  use_confidential = var.enable_confidential_nodes || var.enable_soc2_compliance
  default_pool_machine = local.use_confidential ? (
    startswith(var.gke_default_pool_machine_type, "n2d") || startswith(var.gke_default_pool_machine_type, "c2d") || startswith(var.gke_default_pool_machine_type, "c3d") ? var.gke_default_pool_machine_type : "n2d-standard-2"
  ) : var.gke_default_pool_machine_type
  apps_pool_machine = local.use_confidential ? (
    startswith(var.gke_apps_pool_machine_type, "n2d") || startswith(var.gke_apps_pool_machine_type, "c2d") || startswith(var.gke_apps_pool_machine_type, "c3d") ? var.gke_apps_pool_machine_type : "n2d-standard-4"
  ) : var.gke_apps_pool_machine_type
}

data "terraform_remote_state" "network" {
  backend = "gcs"
  config = {
    bucket = var.state_bucket
    prefix = "terraform/state/deploy/network"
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

data "terraform_remote_state" "iam" {
  backend = "gcs"
  config = {
    bucket = var.state_bucket
    prefix = "terraform/state/deploy/iam"
  }
}

module "gke_cluster" {
  source = "../../modules/gke/cluster"

  create_cluster                = var.enable_gke
  deletion_protection           = var.gke_deletion_protection
  project_id                    = var.project_id
  region                        = var.region
  zone                          = var.zone
  node_locations                = var.node_locations
  cluster_name                  = var.gke_cluster_name
  network_id                    = local.network_id
  subnetwork_id                 = local.subnetwork_id
  cluster_secondary_range_name  = "gke-pods"
  services_secondary_range_name = "gke-services"
  main_domain                   = var.main_domain
  enable_google_groups_for_rbac = var.enable_google_groups_for_rbac
  enable_workload_identity      = var.enable_workload_identity
  enable_secret_manager_csi     = var.enable_secret_manager_csi
  enable_dns_control_plane      = var.enable_dns_control_plane
  enable_cost_allocation        = var.enable_cost_allocation
  resource_labels               = local.common_labels
  kms_key_name                  = var.enable_soc2_compliance ? try(data.terraform_remote_state.security[0].outputs.kms_key_id, "") : ""
  enable_confidential_nodes     = local.use_confidential

  default_pool_min_count       = var.gke_default_pool_min_count
  default_pool_max_count       = var.gke_default_pool_max_count
  default_pool_machine_type    = local.default_pool_machine
  default_pool_disk_size       = var.gke_default_pool_disk_size
  default_pool_env_label       = var.gke_default_pool_env_label
  default_pool_location_policy = var.gke_default_pool_location_policy
  default_pool_spot            = var.gke_default_pool_spot

  enable_apps_pool          = var.enable_gke_apps_pool
  apps_pool_min_count       = var.gke_apps_pool_min_count
  apps_pool_max_count       = var.gke_apps_pool_max_count
  apps_pool_machine_type    = local.apps_pool_machine
  apps_pool_disk_size       = var.gke_apps_pool_disk_size
  apps_pool_env_label       = var.gke_apps_pool_env_label
  apps_pool_location_policy = var.gke_apps_pool_location_policy

  node_service_account = local.node_service_account
  node_oauth_scopes    = var.node_oauth_scopes
}
