variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "service_accounts" {
  description = "Simple list of Service Account IDs to create (e.g., ['app-sa', 'worker-sa'])."
  type        = list(string)
  default     = []
}

variable "service_account_roles" {
  description = "Map of Service Account ID => list of project-level IAM roles."
  type        = map(list(string))
  default     = {}
}

variable "service_accounts_with_roles" {
  description = "Detailed Service Account definitions with display_name, description, project roles, and GKE Workload Identity bindings."
  type = map(object({
    display_name            = optional(string)
    description             = optional(string)
    roles                   = optional(list(string), [])
    workload_identity_users = optional(list(string), [])
  }))
  default = {}
}
