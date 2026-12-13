variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region for the Cloud SQL instance."
  type        = string
}

variable "zone" {
  description = "Optional preferred compute zone (e.g., europe-west1-b)."
  type        = string
  default     = null
}

variable "instance_name" {
  description = "Cloud SQL PostgreSQL instance name."
  type        = string
}

variable "database_version" {
  description = "PostgreSQL major version."
  type        = string
  default     = "POSTGRES_16"
}

variable "tier" {
  description = "Cloud SQL machine tier."
  type        = string
  default     = "db-custom-1-3840"
}

variable "edition" {
  description = "Cloud SQL edition: ENTERPRISE or ENTERPRISE_PLUS."
  type        = string
  default     = "ENTERPRISE"
}

variable "disk_size" {
  description = "Initial data disk size in GB (minimum 10)."
  type        = number
  default     = 10
}

variable "disk_type" {
  description = "Disk type: PD_SSD or PD_HDD."
  type        = string
  default     = "PD_SSD"
}

variable "disk_autoresize" {
  description = "Automatically resize disk as storage grows."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Protect the instance against accidental deletion in GCP and Terraform."
  type        = bool
  default     = true
}

variable "network_id" {
  description = "VPC network self-link/ID for private IP networking."
  type        = string
}

variable "enable_ha" {
  description = "Enable Regional High Availability."
  type        = bool
  default     = false
}

variable "enable_replica" {
  description = "Provision a managed read replica."
  type        = bool
  default     = false
}

variable "enable_pitr" {
  description = "Enable Point-in-Time Recovery (PITR)."
  type        = bool
  default     = false
}

variable "backup_retention_count" {
  description = "Number of daily automated backups to retain."
  type        = number
  default     = 7
}

variable "pitr_retention_days" {
  description = "Number of days to retain PITR transaction logs."
  type        = number
  default     = 7
}

variable "kms_key_name" {
  description = "Optional Cloud KMS CryptoKey ID for CMEK encryption."
  type        = string
  default     = null
}

variable "database_flags" {
  description = "Optional list of PostgreSQL database flags."
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "enable_google_ml_integration" {
  description = "Enable Google Cloud ML integration."
  type        = bool
  default     = false
}

variable "enable_query_insights" {
  description = "Toggle Cloud SQL Query Insights on the primary and read replica instances."
  type        = bool
  default     = false
}

variable "query_insights_plans_per_minute" {
  description = "Number of query execution plans captured per minute when Query Insights is enabled (0 to 20)."
  type        = number
  default     = 5

  validation {
    condition     = var.query_insights_plans_per_minute >= 0 && var.query_insights_plans_per_minute <= 20
    error_message = "query_insights_plans_per_minute must be between 0 and 20."
  }
}

variable "query_insights_string_length" {
  description = "Maximum SQL query length stored in bytes by Query Insights (256 to 4500; changing requires restart)."
  type        = number
  default     = 1024

  validation {
    condition     = var.query_insights_string_length >= 256 && var.query_insights_string_length <= 4500
    error_message = "query_insights_string_length must be between 256 and 4500 bytes."
  }
}

variable "query_insights_record_application_tags" {
  description = "Record application tags (SQLCommenter) in Query Insights when enabled."
  type        = bool
  default     = true
}

variable "query_insights_record_client_address" {
  description = "Record client IP addresses in Query Insights when enabled."
  type        = bool
  default     = true
}

variable "enable_private_path_for_google_cloud_services" {
  description = "Allow Google Cloud services to connect over Private Services Access."
  type        = bool
  default     = true
}

variable "labels" {
  description = "User labels applied to the Cloud SQL instance."
  type        = map(string)
  default     = {}
}

variable "iam_group_ro" {
  description = "Optional Google Group email for Read-Only IAM DB authentication (e.g., db-ro@example.com)."
  type        = string
  default     = null
}

variable "iam_group_rw" {
  description = "Optional Google Group email for Read-Write IAM DB authentication (e.g., db-rw@example.com)."
  type        = string
  default     = null
}

variable "iam_roles_ro" {
  description = "Project IAM roles granted to iam_group_ro."
  type        = list(string)
  default = [
    "roles/cloudsql.viewer",
    "roles/cloudsql.client",
    "roles/cloudsql.instanceUser",
    "roles/cloudsql.studioUser"
  ]
}

variable "iam_roles_rw" {
  description = "Project IAM roles granted to iam_group_rw."
  type        = list(string)
  default = [
    "roles/cloudsql.editor",
    "roles/cloudsql.client",
    "roles/cloudsql.instanceUser",
    "roles/cloudsql.studioUser"
  ]
}

variable "iam_service_account_users" {
  description = "List of GCP Service Account emails to register as CLOUD_IAM_SERVICE_ACCOUNT DB users."
  type        = list(string)
  default     = []
}
