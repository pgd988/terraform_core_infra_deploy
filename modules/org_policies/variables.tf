variable "org_id" {
  description = "GCP Organization ID (optional; omit to target folder or project)."
  type        = string
  default     = null
}

variable "project_id" {
  description = "GCP Project ID (used when org_id and folder_id are null)."
  type        = string
  default     = null
}

variable "folder_id" {
  description = "GCP Folder ID (used when org_id is null)."
  type        = string
  default     = null
}

variable "boolean_policies" {
  description = "Map of constraint => { enforce = bool }."
  type = map(object({
    enforce = bool
  }))
  default = {}
}

variable "list_policies" {
  description = "Map of constraint => list policy rules."
  type = map(object({
    status              = optional(bool)
    suggested_value     = optional(string)
    inherit_from_parent = optional(bool)
    allow = optional(object({
      values = optional(list(string))
      all    = optional(bool)
    }))
    deny = optional(object({
      values = optional(list(string))
      all    = optional(bool)
    }))
  }))
  default = {}
}

variable "create_access_context_manager_policy" {
  description = "Create an organization-level Access Context Manager Access Policy for VPC Service Controls."
  type        = bool
  default     = false
}

variable "access_context_manager_policy_title" {
  description = "Title of the Access Context Manager Access Policy."
  type        = string
  default     = "default"
}
