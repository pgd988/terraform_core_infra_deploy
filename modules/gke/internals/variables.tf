variable "enable_internals" {
  description = "Enable internal Kubernetes namespaces and services."
  type        = bool
  default     = true
}

variable "enable_argocd" {
  description = "Enable ArgoCD namespace, NEG service, and secret resources."
  type        = bool
  default     = false
}

variable "app_namespace" {
  description = "Kubernetes namespace for application workloads."
  type        = string
  default     = "app-namespace"
}

variable "argocd_ssh_key_ready" {
  description = "Set true only after manually adding the SSH private key version to Secret Manager."
  type        = bool
  default     = false
}

variable "enable_argocd_oauth" {
  description = "Enable ArgoCD OAuth secret sync."
  type        = bool
  default     = false
}

variable "argocd_oauth_ready" {
  description = "Set true only after manually adding the OAuth client secret version to Secret Manager."
  type        = bool
  default     = false
}

variable "argocd_git_repo_url" {
  description = "Git repository URL for ArgoCD bootstrap."
  type        = string
  default     = "git@github.com:your-org/your-gitops-repo.git"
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
