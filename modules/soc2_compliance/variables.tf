variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "org_id" {
  description = "Optional GCP organization ID for organization-wide audit logging."
  type        = string
  default     = null
}

variable "enable_project_audit_logs" {
  description = "Enable ADMIN_READ, DATA_READ, and DATA_WRITE audit logs across all services on the project."
  type        = bool
  default     = false
}
