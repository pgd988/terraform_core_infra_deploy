variable "project_id" {
  description = "The GCP project ID where the Workload Identity Pool and Provider will be created."
  type        = string
}

variable "pool_id" {
  description = "ID of the Workload Identity Pool."
  type        = string
  default     = "github-actions-pool"
}

variable "provider_id" {
  description = "ID of the Workload Identity Pool Provider."
  type        = string
  default     = "github-provider"
}

variable "oidc_issuer_uri" {
  description = "GitHub Actions OIDC issuer URI."
  type        = string
  default     = "https://token.actions.githubusercontent.com"
}

variable "allowed_audiences" {
  description = "Optional list of allowed JWT audiences. Leave null to use the default GCP Workload Identity Provider URI."
  type        = list(string)
  default     = null
}

variable "github_owner" {
  description = "GitHub organization or user login (e.g., 'your-org') trusted by this OIDC provider."
  type        = string
}

variable "github_owner_id" {
  description = "Optional immutable numeric GitHub organization/user ID to prevent org-rename spoofing."
  type        = string
  default     = null
}

variable "github_repositories" {
  description = "Optional list of 'owner/repo' identifiers used when restrict_provider_to_repositories is true."
  type        = list(string)
  default     = []
}

variable "restrict_provider_to_repositories" {
  description = "When true, restricts the OIDC provider CEL attribute condition strictly to github_repositories in addition to github_owner."
  type        = bool
  default     = false
}

variable "attribute_condition" {
  description = "Optional custom CEL attribute condition overriding the default owner/repository guard."
  type        = string
  default     = null
}
