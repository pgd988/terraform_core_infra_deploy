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

variable "enable_dns_control_plane" {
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
  description = "Optional explicit dedicated Service Account email override for GKE nodes (must not be the Default Compute Engine SA)."
  type        = string
  default     = ""

  validation {
    condition     = var.node_service_account == "" || !endswith(lower(trimspace(var.node_service_account)), "-compute@developer.gserviceaccount.com")
    error_message = "node_service_account must not use the Default Compute Engine Service Account (*-compute@developer.gserviceaccount.com)."
  }
}

variable "node_oauth_scopes" {
  description = "Least-privilege OAuth scopes assigned to GKE node VMs."
  type        = list(string)
  default = [
    "https://www.googleapis.com/auth/devstorage.read_only",
    "https://www.googleapis.com/auth/logging.write",
    "https://www.googleapis.com/auth/monitoring",
    "https://www.googleapis.com/auth/servicecontrol",
    "https://www.googleapis.com/auth/service.management.readonly",
    "https://www.googleapis.com/auth/trace.append"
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
