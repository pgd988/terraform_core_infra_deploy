variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "log_bucket_location" {
  description = "Location of the _Default Cloud Logging bucket (e.g., global, europe-west1)."
  type        = string
  default     = "global"
}

variable "log_bucket_retention_days" {
  description = "Retention period in days for the _Default log bucket (1 to 3650)."
  type        = number
  default     = 30
}

variable "log_exclusions" {
  description = "Custom log exclusion filters merged with the built-in cost-saving defaults."
  type = map(object({
    description = optional(string)
    filter      = string
    disabled    = optional(bool, false)
  }))
  default = {}
}

variable "enable_audit_archive_sink" {
  description = "Provision a cold GCS archive bucket and Cloud Logging sink for low-cost long-term SOC2 audit log retention."
  type        = bool
  default     = false
}

variable "audit_archive_bucket_name" {
  description = "Optional globally unique GCS bucket name for archived audit logs (defaults to <project_id>-audit-log-archive)."
  type        = string
  default     = null
}

variable "audit_archive_bucket_location" {
  description = "GCS location for the cold audit archive bucket (e.g., europe-west1 or EU)."
  type        = string
  default     = "EU"
}

variable "audit_archive_storage_class" {
  description = "GCS storage class for archived audit logs: NEARLINE, COLDLINE, or ARCHIVE."
  type        = string
  default     = "ARCHIVE"

  validation {
    condition     = contains(["NEARLINE", "COLDLINE", "ARCHIVE"], var.audit_archive_storage_class)
    error_message = "audit_archive_storage_class must be NEARLINE, COLDLINE, or ARCHIVE."
  }
}

variable "audit_archive_retention_days" {
  description = "Number of days to retain archived audit logs in GCS (365 days = standard SOC2 baseline)."
  type        = number
  default     = 365

  validation {
    condition     = var.audit_archive_retention_days >= 1 && var.audit_archive_retention_days <= 3650
    error_message = "audit_archive_retention_days must be between 1 and 3650 days."
  }
}

variable "audit_archive_filter" {
  description = "Cloud Logging filter routed to the cold GCS archive sink."
  type        = string
  default     = "logName:\"cloudaudit.googleapis.com\""
}

variable "exclude_archived_data_access_from_default" {
  description = "When enable_audit_archive_sink = true, exclude Data Access audit logs from _Default Cloud Logging ingestion to avoid paying $0.50/GiB ingestion on top of cold GCS archival."
  type        = bool
  default     = false
}
