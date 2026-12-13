variable "create_cluster" {
  description = "Whether to create the GKE cluster and node pools."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Prevent accidental deletion of the GKE cluster."
  type        = bool
  default     = true
}

variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region."
  type        = string
}

variable "zone" {
  description = "Primary GCP zone for the GKE control plane."
  type        = string
}

variable "node_locations" {
  description = "Optional list of zones for multi-zonal node pool distribution with total autoscaling."
  type        = list(string)
  default     = []
}

variable "cluster_name" {
  description = "Name of the GKE cluster."
  type        = string
}

variable "network_id" {
  description = "VPC network ID."
  type        = string
}

variable "subnetwork_id" {
  description = "Subnetwork ID."
  type        = string
}

variable "cluster_secondary_range_name" {
  description = "Secondary IP range name for GKE pods."
  type        = string
}

variable "services_secondary_range_name" {
  description = "Secondary IP range name for GKE services."
  type        = string
}

variable "main_domain" {
  description = "Organization domain for Google Groups RBAC (gke-security-groups@<main_domain>)."
  type        = string
  default     = ""
}

variable "enable_google_groups_for_rbac" {
  description = "Enable Google Groups RBAC on the cluster."
  type        = bool
  default     = true
}

variable "enable_cost_allocation" {
  description = "Enable GKE Cost Allocation for workload-level billing attribution."
  type        = bool
  default     = true
}

variable "enable_workload_identity" {
  description = "Enable GKE Workload Identity Federation."
  type        = bool
  default     = true
}

variable "enable_secret_manager_csi" {
  description = "Enable the GCP Secret Manager CSI Driver add-on."
  type        = bool
  default     = true
}

variable "enable_secret_manager_rotation" {
  description = "Enable automatic rotation for mounted Secret Manager secrets."
  type        = bool
  default     = true
}

variable "secret_manager_rotation_interval" {
  description = "Secret Manager CSI rotation interval (e.g., '3600s')."
  type        = string
  default     = "3600s"
}

variable "enable_dns_control_plane" {
  description = "Enable DNS-based control plane access."
  type        = bool
  default     = true
}

variable "enable_k8s_tokens_via_dns" {
  description = "Allow Kubernetes bearer tokens over the DNS control plane endpoint."
  type        = bool
  default     = true
}

variable "dns_endpoint_allow_external_traffic" {
  description = "Allow external traffic to the DNS control plane endpoint."
  type        = bool
  default     = true
}

variable "default_pool_min_count" {
  type    = number
  default = 1
}

variable "default_pool_max_count" {
  type    = number
  default = 3
}

variable "default_pool_machine_type" {
  type    = string
  default = "e2-standard-2"
}

variable "default_pool_disk_size" {
  type    = number
  default = 50
}

variable "default_pool_env_label" {
  type    = string
  default = "default"
}

variable "default_pool_location_policy" {
  description = "Autoscaler location policy for default-pool (BALANCED or ANY)."
  type        = string
  default     = "ANY"
}

variable "default_pool_spot" {
  description = "Run default-pool on Spot VMs."
  type        = bool
  default     = false
}

variable "enable_apps_pool" {
  description = "Create the secondary Spot apps-pool."
  type        = bool
  default     = true
}

variable "apps_pool_min_count" {
  type    = number
  default = 0
}

variable "apps_pool_max_count" {
  type    = number
  default = 5
}

variable "apps_pool_machine_type" {
  type    = string
  default = "e2-standard-4"
}

variable "apps_pool_disk_size" {
  type    = number
  default = 50
}

variable "apps_pool_env_label" {
  type    = string
  default = "app"
}

variable "apps_pool_location_policy" {
  description = "Autoscaler location policy for apps-pool (BALANCED or ANY)."
  type        = string
  default     = "ANY"
}

variable "resource_labels" {
  description = "GCP labels applied to the cluster and node pools."
  type        = map(string)
  default     = {}
}

variable "kms_key_name" {
  description = "Optional Cloud KMS CryptoKey ID for etcd secret encryption and node boot disks."
  type        = string
  default     = ""
}

variable "enable_confidential_nodes" {
  description = "Enable Confidential GKE Nodes."
  type        = bool
  default     = false
}

variable "node_service_account" {
  description = "Least-privilege Service Account email assigned to GKE node VMs."
  type        = string
  default     = ""
}

variable "node_oauth_scopes" {
  description = "OAuth scopes assigned to GKE node VMs."
  type        = list(string)
  default = [
    "https://www.googleapis.com/auth/cloud-platform"
  ]
}
