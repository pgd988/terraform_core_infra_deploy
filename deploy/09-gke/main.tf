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

  create_cluster                   = var.enable_gke
  deletion_protection              = var.gke_deletion_protection
  project_id                       = var.project_id
  region                           = var.region
  zone                             = var.zone
  node_locations                   = var.node_locations
  cluster_name                     = var.gke_cluster_name
  network_id                       = local.network_id
  subnetwork_id                    = local.subnetwork_id
  cluster_secondary_range_name     = "gke-pods"
  services_secondary_range_name    = "gke-services"
  main_domain                      = var.main_domain
  enable_google_groups_for_rbac    = var.enable_google_groups_for_rbac
  enable_workload_identity         = var.enable_workload_identity
  enable_secret_manager_csi        = var.enable_secret_manager_csi
  enable_secret_manager_rotation   = var.enable_secret_manager_rotation
  secret_manager_rotation_interval = var.secret_manager_rotation_interval
  enable_dns_control_plane         = var.enable_dns_control_plane
  enable_k8s_tokens_via_dns        = var.enable_k8s_tokens_via_dns
  enable_cost_allocation           = var.enable_cost_allocation
  resource_labels                  = local.common_labels
  kms_key_name                     = var.enable_soc2_compliance ? try(data.terraform_remote_state.security[0].outputs.kms_key_id, "") : ""
  enable_confidential_nodes        = local.use_confidential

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

module "gke_internals" {
  source = "../../modules/gke/internals"

  enable_internals     = var.enable_gke && var.enable_gke_internals
  enable_argocd        = var.enable_argocd
  app_namespace        = var.app_namespace
  argocd_ssh_key_ready = var.argocd_ssh_key_ready
  argocd_git_repo_url  = var.argocd_git_repo_url
  enable_argocd_oauth  = var.enable_argocd_oauth
  argocd_oauth_ready   = var.argocd_oauth_ready
  node_locations       = var.node_locations
  labels               = local.common_labels

  depends_on = [module.gke_cluster]
}

module "gke_helm" {
  source = "../../modules/gke/helm"

  project_id                   = var.project_id
  enable_helm                  = var.enable_gke && var.enable_helm
  enable_argocd                = var.enable_argocd && var.enable_gke_internals
  app_namespace                = var.app_namespace
  argocd_git_repo_url          = var.argocd_git_repo_url
  argocd_ssh_key_ready         = var.argocd_ssh_key_ready
  argocd_domain                = var.argocd_domain
  enable_argocd_oauth          = var.enable_argocd_oauth
  argocd_oauth_client_id       = var.argocd_oauth_client_id
  argocd_admin_emails          = var.argocd_admin_emails
  argocd_viewers_emails        = var.argocd_viewers_emails
  enable_argocd_ci_account     = var.enable_argocd_ci_account
  argocd_ci_account_name       = var.argocd_ci_account_name
  main_domain                  = var.main_domain
  developers_group             = var.developers_group
  devops_group                 = var.devops_group
  cluster_infra_mgmt_namespace = var.cluster_infra_mgmt_namespace
  node_locations               = var.node_locations
  node_selector_env            = var.gke_default_pool_env_label

  enable_otel_collector      = var.enable_otel_collector
  otel_sampling_percentage   = var.otel_sampling_percentage
  trace_latency_threshold_ms = var.trace_latency_threshold_ms
  enable_randomized_sampling = var.enable_randomized_sampling

  depends_on = [module.gke_internals]
}

module "kyverno" {
  source = "../../modules/gke/kyverno"

  enable_kyverno    = var.enable_gke && var.enable_kyverno
  kyverno_mode      = var.kyverno_mode
  node_selector_env = var.gke_default_pool_env_label

  depends_on = [module.gke_cluster]
}
