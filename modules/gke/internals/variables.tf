variable "project_id" {
  description = "The GCP project ID (used for Secret Manager containers and Workload Identity bindings)."
  type        = string
}

variable "enable_internals" {
  description = "Enable internal Kubernetes namespaces and services."
  type        = bool
  default     = true
}

variable "enable_argocd" {
  description = "Enable ArgoCD namespace, NEG service, and empty GSM secret containers."
  type        = bool
  default     = false
}

variable "app_namespace" {
  description = "Kubernetes namespace for application workloads."
  type        = string
  default     = "app-namespace"
}

variable "enable_argocd_oauth" {
  description = "Provision empty GSM container and IAM binding for ArgoCD OAuth client secret."
  type        = bool
  default     = false
}

variable "labels" {
  description = "GCP resource labels."
  type        = map(string)
  default     = {}
}

variable "node_locations" {
  description = "Zones where GKE nodes run (used to pre-provision multi-zone standalone NEGs)."
  type        = list(string)
  default     = ["europe-west1-b", "europe-west1-c", "europe-west1-d"]
}
