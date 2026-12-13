variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "europe-west1"
}

variable "state_bucket" {
  type = string
}

variable "main_domain" {
  type    = string
  default = "example.com"
}

variable "node_locations" {
  description = "Optional override for multi-zonal NEG locations (defaults to 09-gke remote state output)."
  type        = list(string)
  default     = []
}

variable "node_selector_env" {
  description = "Optional override for platform pod nodeSelector env label (defaults to 09-gke default-pool env label)."
  type        = string
  default     = ""
}

variable "enable_gke_addons" {
  description = "Master toggle for in-cluster GKE add-ons in this layer."
  type        = bool
  default     = false
}

variable "enable_gke_internals" {
  type    = bool
  default = true
}

variable "enable_helm" {
  type    = bool
  default = true
}

variable "enable_argocd" {
  type    = bool
  default = false
}

variable "enable_external_secrets" {
  description = "Install External Secrets Operator (also auto-enabled when enable_argocd = true)."
  type        = bool
  default     = false
}

variable "external_secrets_chart_version" {
  description = "Pinned Helm chart version for external-secrets."
  type        = string
  default     = "2.14.0"
}

variable "enable_kyverno" {
  type    = bool
  default = false
}

variable "kyverno_mode" {
  description = "Kyverno policy validationFailureAction: Audit (default) or Enforce."
  type        = string
  default     = "Audit"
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

variable "argocd_chart_version" {
  description = "Pinned Helm chart version for argo-cd."
  type        = string
  default     = "7.9.1"
}

variable "argo_rollouts_chart_version" {
  description = "Pinned Helm chart version for argo-rollouts."
  type        = string
  default     = "2.43.12"
}

variable "otel_collector_chart_version" {
  description = "Pinned Helm chart version for opentelemetry-collector."
  type        = string
  default     = "0.93.1"
}

variable "kyverno_chart_version" {
  description = "Pinned Helm chart version for kyverno."
  type        = string
  default     = "3.9.2"
}
