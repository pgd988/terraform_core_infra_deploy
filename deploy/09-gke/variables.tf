variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "europe-west1"
}

variable "zone" {
  type    = string
  default = "europe-west1-b"
}

variable "node_locations" {
  description = "Zones for multi-zonal GKE node pools and standalone NEGs."
  type        = list(string)
  default     = ["europe-west1-b", "europe-west1-c", "europe-west1-d"]
}

variable "state_bucket" {
  type = string
}

variable "main_domain" {
  type    = string
  default = "example.com"
}

variable "enable_gke" {
  type    = bool
  default = false
}

variable "gke_deletion_protection" {
  type    = bool
  default = true
}

variable "enable_gke_internals" {
  type    = bool
  default = false
}

variable "enable_helm" {
  type    = bool
  default = false
}

variable "enable_argocd" {
  type    = bool
  default = false
}

variable "enable_kyverno" {
  type    = bool
  default = false
}

variable "kyverno_mode" {
  type    = string
  default = "audit"
}

variable "enable_soc2_compliance" {
  type    = bool
  default = false
}

variable "enable_confidential_nodes" {
  type    = bool
  default = false
}

variable "enable_google_groups_for_rbac" {
  type    = bool
  default = true
}

variable "enable_workload_identity" {
  type    = bool
  default = true
}

variable "enable_secret_manager_csi" {
  type    = bool
  default = true
}

variable "enable_secret_manager_rotation" {
  type    = bool
  default = true
}

variable "secret_manager_rotation_interval" {
  type    = string
  default = "3600s"
}

variable "enable_dns_control_plane" {
  type    = bool
  default = true
}

variable "enable_k8s_tokens_via_dns" {
  type    = bool
  default = true
}

variable "enable_cost_allocation" {
  type    = bool
  default = true
}

variable "gke_cluster_name" {
  type    = string
  default = "primary-cluster"
}

variable "gke_node_service_account_name" {
  description = "Service Account ID created in 05-iam for GKE nodes."
  type        = string
  default     = "gke-node-sa"
}

variable "node_service_account" {
  description = "Optional explicit Service Account email override for GKE nodes."
  type        = string
  default     = ""
}

variable "node_oauth_scopes" {
  type = list(string)
  default = [
    "https://www.googleapis.com/auth/cloud-platform"
  ]
}

variable "gke_default_pool_min_count" {
  type    = number
  default = 1
}

variable "gke_default_pool_max_count" {
  type    = number
  default = 3
}

variable "gke_default_pool_machine_type" {
  type    = string
  default = "e2-standard-2"
}

variable "gke_default_pool_disk_size" {
  type    = number
  default = 50
}

variable "gke_default_pool_env_label" {
  type    = string
  default = "default"
}

variable "gke_default_pool_location_policy" {
  type    = string
  default = "ANY"
}

variable "gke_default_pool_spot" {
  type    = bool
  default = false
}

variable "enable_gke_apps_pool" {
  type    = bool
  default = true
}

variable "gke_apps_pool_min_count" {
  type    = number
  default = 0
}

variable "gke_apps_pool_max_count" {
  type    = number
  default = 5
}

variable "gke_apps_pool_machine_type" {
  type    = string
  default = "e2-standard-4"
}

variable "gke_apps_pool_disk_size" {
  type    = number
  default = 50
}

variable "gke_apps_pool_env_label" {
  type    = string
  default = "app"
}

variable "gke_apps_pool_location_policy" {
  type    = string
  default = "ANY"
}

variable "app_namespace" {
  type    = string
  default = "app-namespace"
}

variable "cluster_infra_mgmt_namespace" {
  type    = string
  default = "default"
}

variable "developers_group" {
  type    = string
  default = "developers"
}

variable "devops_group" {
  type    = string
  default = "devops"
}

variable "argocd_domain" {
  type    = string
  default = "acd.example.com"
}

variable "argocd_git_repo_url" {
  type    = string
  default = "git@github.com:your-org/your-gitops-repo.git"
}

variable "argocd_ssh_key_ready" {
  type    = bool
  default = false
}

variable "enable_argocd_oauth" {
  type    = bool
  default = false
}

variable "argocd_oauth_ready" {
  type    = bool
  default = false
}

variable "argocd_oauth_client_id" {
  type      = string
  default   = ""
  sensitive = true
}

variable "argocd_admin_emails" {
  type    = list(string)
  default = []
}

variable "argocd_viewers_emails" {
  type    = list(string)
  default = []
}

variable "enable_argocd_ci_account" {
  type    = bool
  default = true
}

variable "argocd_ci_account_name" {
  type    = string
  default = "github-actions"
}

variable "enable_otel_collector" {
  type    = bool
  default = false
}

variable "otel_sampling_percentage" {
  type    = number
  default = 10
}

variable "trace_latency_threshold_ms" {
  type    = number
  default = 100
}

variable "enable_randomized_sampling" {
  type    = bool
  default = false
}
