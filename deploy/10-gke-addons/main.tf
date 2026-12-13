locals {
  common_labels = {
    managed-by = "terraform"
    config     = "platform-deploy-gke-addons"
    project    = var.project_id
  }

  remote_node_locations = try(data.terraform_remote_state.gke.outputs.node_locations, null)
  node_locations        = length(var.node_locations) > 0 ? var.node_locations : (local.remote_node_locations != null ? local.remote_node_locations : [])

  remote_env_label = try(data.terraform_remote_state.gke.outputs.gke_default_pool_env_label, null)
  node_selector_env = var.node_selector_env != "" ? var.node_selector_env : (
    local.remote_env_label != null && local.remote_env_label != "" ? local.remote_env_label : "default"
  )

  remote_cluster_name     = try(data.terraform_remote_state.gke.outputs.gke_cluster_name, null)
  gke_cluster_name        = local.remote_cluster_name != null ? local.remote_cluster_name : ""
  remote_cluster_location = try(data.terraform_remote_state.gke.outputs.gke_cluster_location, null)
  gke_cluster_location    = local.remote_cluster_location != null ? local.remote_cluster_location : var.region
}

module "gke_internals" {
  source = "../../modules/gke/internals"

  project_id          = var.project_id
  enable_internals    = var.enable_gke_addons && var.enable_gke_internals
  enable_argocd       = var.enable_gke_addons && var.enable_argocd
  app_namespace       = var.app_namespace
  enable_argocd_oauth = var.enable_argocd_oauth
  node_locations      = local.node_locations
  labels              = local.common_labels
}

module "gke_helm" {
  source = "../../modules/gke/helm"

  project_id                       = var.project_id
  enable_helm                      = var.enable_gke_addons && var.enable_helm
  enable_argocd                    = var.enable_gke_addons && var.enable_argocd && var.enable_gke_internals
  enable_external_secrets          = var.enable_gke_addons && var.enable_external_secrets
  external_secrets_chart_version   = var.external_secrets_chart_version
  gke_cluster_name                 = local.gke_cluster_name
  gke_cluster_location             = local.gke_cluster_location
  app_namespace                    = var.app_namespace
  argocd_chart_version             = var.argocd_chart_version
  argo_rollouts_chart_version      = var.argo_rollouts_chart_version
  otel_collector_chart_version     = var.otel_collector_chart_version
  argocd_git_repo_url              = var.argocd_git_repo_url
  argocd_ssh_key_ready             = var.argocd_ssh_key_ready
  argocd_external_secrets_ksa_name = coalesce(module.gke_internals.argocd_external_secrets_ksa_name, "argocd-external-secrets")
  argocd_ssh_secret_id             = coalesce(module.gke_internals.argocd_ssh_secret_id, "argocd-git-ssh-key")
  argocd_oauth_secret_id           = coalesce(module.gke_internals.argocd_oauth_secret_id, "argocd-oauth-client-secret")
  argocd_domain                    = var.argocd_domain
  enable_argocd_oauth              = var.enable_argocd_oauth
  argocd_oauth_ready               = var.argocd_oauth_ready
  argocd_oauth_client_id           = var.argocd_oauth_client_id
  argocd_admin_emails              = var.argocd_admin_emails
  argocd_viewers_emails            = var.argocd_viewers_emails
  enable_argocd_ci_account         = var.enable_argocd_ci_account
  argocd_ci_account_name           = var.argocd_ci_account_name
  main_domain                      = var.main_domain
  developers_group                 = var.developers_group
  devops_group                     = var.devops_group
  cluster_infra_mgmt_namespace     = var.cluster_infra_mgmt_namespace
  node_locations                   = local.node_locations
  node_selector_env                = local.node_selector_env

  enable_otel_collector      = var.enable_otel_collector
  otel_sampling_percentage   = var.otel_sampling_percentage
  trace_latency_threshold_ms = var.trace_latency_threshold_ms
  enable_randomized_sampling = var.enable_randomized_sampling

  depends_on = [module.gke_internals]
}

module "kyverno" {
  source = "../../modules/gke/kyverno"

  enable_kyverno        = var.enable_gke_addons && var.enable_kyverno
  kyverno_chart_version = var.kyverno_chart_version
  kyverno_mode          = var.kyverno_mode
  node_selector_env     = local.node_selector_env
}
