variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "enable_helm" {
  description = "Enable deployment of core Helm charts."
  type        = bool
  default     = true
}

variable "enable_argocd" {
  description = "Enable ArgoCD and Argo Rollouts Helm releases."
  type        = bool
  default     = false
}

variable "enable_external_secrets" {
  description = "Install External Secrets Operator (also auto-enabled when enable_argocd = true to sync GSM credentials into K8s Secrets without storing secrets in TF state)."
  type        = bool
  default     = false
}

variable "external_secrets_chart_version" {
  description = "Pinned Helm chart version for external-secrets."
  type        = string
  default     = "2.14.0"
}

variable "gke_cluster_name" {
  description = "GKE cluster name used by External Secrets Operator Workload Identity SecretStore."
  type        = string
  default     = ""
}

variable "gke_cluster_location" {
  description = "GKE cluster zone/region used by External Secrets Operator Workload Identity SecretStore."
  type        = string
  default     = ""
}

variable "app_namespace" {
  description = "Application Kubernetes namespace."
  type        = string
}

variable "argocd_namespace" {
  description = "ArgoCD Kubernetes namespace."
  type        = string
  default     = "argocd"
}

variable "argo_rollouts_namespace" {
  description = "Argo Rollouts Kubernetes namespace."
  type        = string
  default     = "argo-rollouts"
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

variable "argocd_git_repo_url" {
  description = "Git repository URL for ArgoCD root App-of-Apps bootstrap."
  type        = string
  default     = "git@github.com:your-org/your-gitops-repo.git"
}

variable "argocd_ssh_key_ready" {
  description = "Set true once the SSH private key version has been added out-of-band to Secret Manager (reconciled to argocd-repo-creds Secret by External Secrets Operator)."
  type        = bool
  default     = false
}

variable "argocd_external_secrets_ksa_name" {
  description = "Annotated Kubernetes Service Account in argocd namespace used by ESO SecretStore."
  type        = string
  default     = "argocd-external-secrets"
}

variable "argocd_ssh_secret_id" {
  description = "Secret Manager secret ID storing the ArgoCD Git SSH private key."
  type        = string
  default     = "argocd-git-ssh-key"
}

variable "argocd_oauth_secret_id" {
  description = "Secret Manager secret ID storing the ArgoCD OAuth client secret."
  type        = string
  default     = "argocd-oauth-client-secret"
}

variable "main_domain" {
  description = "Organization primary domain for Google Groups RBAC and SSO."
  type        = string
  default     = "example.com"
}

variable "argocd_domain" {
  description = "External hostname for ArgoCD."
  type        = string
  default     = "acd.example.com"
}

variable "enable_argocd_oauth" {
  description = "Enable Google OIDC authentication via Dex on ArgoCD."
  type        = bool
  default     = false
}

variable "argocd_oauth_ready" {
  description = "Set true once the OAuth client secret version has been added out-of-band to Secret Manager (reconciled to argocd-oauth-secret by External Secrets Operator)."
  type        = bool
  default     = false
}

variable "argocd_oauth_client_id" {
  description = "Google OAuth 2.0 Web Client ID for ArgoCD Dex SSO."
  type        = string
  default     = ""
  sensitive   = true
}

variable "argocd_admin_emails" {
  description = "List of user emails granted ArgoCD role:admin."
  type        = list(string)
  default     = []
}

variable "argocd_viewers_emails" {
  description = "List of user emails granted ArgoCD role:readonly."
  type        = list(string)
  default     = []
}

variable "enable_argocd_ci_account" {
  description = "Enable dedicated local ArgoCD machine account (apiKey) for GitHub Actions CI syncs."
  type        = bool
  default     = true
}

variable "argocd_ci_account_name" {
  description = "Name of the local ArgoCD CI machine account."
  type        = string
  default     = "github-actions"
}

variable "developers_group" {
  description = "Google Group name or email for developer RBAC access."
  type        = string
  default     = "developers"
}

variable "devops_group" {
  description = "Google Group name or email for DevOps/Admin RBAC access."
  type        = string
  default     = "devops"
}

variable "cluster_infra_mgmt_namespace" {
  description = "Namespace for cluster-infra-mgmt Helm release metadata."
  type        = string
  default     = "default"
}

variable "node_locations" {
  description = "GKE node zones for multi-zone standalone NEG annotations."
  type        = list(string)
  default     = []
}

variable "node_selector_env" {
  description = "Node selector env label for platform workloads."
  type        = string
  default     = "default"
}

variable "enable_otel_collector" {
  description = "Deploy OpenTelemetry Collector with tail sampling to Google Cloud Trace."
  type        = bool
  default     = false
}

variable "otel_sampling_percentage" {
  description = "Probabilistic sampling percentage when enable_randomized_sampling is true."
  type        = number
  default     = 10
}

variable "trace_latency_threshold_ms" {
  description = "Tail-sampling latency threshold in milliseconds."
  type        = number
  default     = 100
}

variable "enable_randomized_sampling" {
  description = "Enable probabilistic trace sampling in addition to error and high-latency policies."
  type        = bool
  default     = false
}

variable "otel_resources_requests_cpu" {
  type    = string
  default = "100m"
}

variable "otel_resources_requests_memory" {
  type    = string
  default = "128Mi"
}

variable "otel_resources_limits_cpu" {
  type    = string
  default = "250m"
}

variable "otel_resources_limits_memory" {
  type    = string
  default = "512Mi"
}
