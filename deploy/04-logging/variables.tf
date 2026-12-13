variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "Default GCP region."
  type        = string
  default     = "europe-west1"
}

variable "log_bucket_location" {
  description = "Location of the _Default Cloud Logging bucket."
  type        = string
  default     = "global"
}

variable "log_bucket_retention_days" {
  description = "Retention period in days for the _Default logging bucket."
  type        = number
  default     = 30
}

variable "log_exclusions" {
  description = "Additional custom log exclusions merged with built-in defaults."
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
  description = "Optional custom GCS bucket name for archived audit logs."
  type        = string
  default     = null
}

variable "audit_archive_bucket_location" {
  description = "GCS location for the cold audit archive bucket."
  type        = string
  default     = "EU"
}

variable "audit_archive_storage_class" {
  description = "GCS storage class for archived audit logs (NEARLINE, COLDLINE, or ARCHIVE)."
  type        = string
  default     = "ARCHIVE"
}

variable "audit_archive_retention_days" {
  description = "Retention period in days for archived audit logs in GCS."
  type        = number
  default     = 365
}

variable "exclude_archived_data_access_from_default" {
  description = "Exclude Data Access audit logs from _Default Cloud Logging ingestion when audit archive sink is enabled."
  type        = bool
  default     = false
}
