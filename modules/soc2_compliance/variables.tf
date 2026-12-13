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
  description = "Enable Cloud Audit Logging on the project."
  type        = bool
  default     = false
}

variable "audit_log_services" {
  description = "GCP services to audit (defaults to high-value SOC2 data-plane services to avoid unbounded allServices ingestion costs; set [\"allServices\"] if mandated by your auditor)."
  type        = list(string)
  default = [
    "storage.googleapis.com",
    "cloudsql.googleapis.com",
    "secretmanager.googleapis.com",
    "kms.googleapis.com",
    "iam.googleapis.com",
    "container.googleapis.com"
  ]

  validation {
    condition     = length(var.audit_log_services) > 0
    error_message = "audit_log_services must contain at least one GCP service name or \"allServices\"."
  }
}

variable "enable_data_read_audit_logs" {
  description = "Include DATA_READ audit logs alongside ADMIN_READ and DATA_WRITE (highest-volume log type; disable in small/dev environments to reduce Cloud Logging spend)."
  type        = bool
  default     = true
}

variable "admin_read_exempted_members" {
  description = "Optional IAM members exempted from ADMIN_READ audit logging (e.g., \"serviceAccount:...\")."
  type        = list(string)
  default     = []
}

variable "data_read_exempted_members" {
  description = "Optional IAM members exempted from high-volume DATA_READ audit logging (e.g., telemetry or read-only backup SAs)."
  type        = list(string)
  default     = []
}

variable "data_write_exempted_members" {
  description = "Optional IAM members exempted from DATA_WRITE audit logging."
  type        = list(string)
  default     = []
}
