variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region."
  type        = string
  default     = "europe-west1"
}

variable "zone" {
  description = "Optional preferred GCP zone."
  type        = string
  default     = "europe-west1-b"
}

variable "state_bucket" {
  description = "GCS bucket storing Terraform remote states."
  type        = string
}

variable "enable_postgres" {
  description = "Toggle provisioning of Cloud SQL PostgreSQL."
  type        = bool
  default     = false
}

variable "enable_soc2_compliance" {
  description = "Encrypt Cloud SQL with CMEK from 02-security."
  type        = bool
  default     = false
}

variable "instance_name" {
  description = "Cloud SQL instance name."
  type        = string
  default     = "core-postgres"
}

variable "database_version" {
  type    = string
  default = "POSTGRES_16"
}

variable "tier" {
  type    = string
  default = "db-custom-1-3840"
}

variable "edition" {
  type    = string
  default = "ENTERPRISE"
}

variable "disk_size" {
  type    = number
  default = 10
}

variable "enable_ha" {
  type    = bool
  default = false
}

variable "enable_replica" {
  type    = bool
  default = false
}

variable "enable_pitr" {
  type    = bool
  default = false
}

variable "backup_retention_count" {
  type    = number
  default = 7
}

variable "pitr_retention_days" {
  type    = number
  default = 7
}

variable "deletion_protection" {
  type    = bool
  default = true
}

variable "database_flags" {
  type = list(object({
    name  = string
    value = string
  }))
  default = [
    {
      name  = "cloudsql.iam_authentication"
      value = "on"
    }
  ]
}

variable "iam_group_ro" {
  description = "Optional Google Group email for Read-Only IAM DB access."
  type        = string
  default     = null
}

variable "iam_group_rw" {
  description = "Optional Google Group email for Read-Write IAM DB access."
  type        = string
  default     = null
}

variable "iam_service_account_users" {
  description = "List of GCP Service Account emails for passwordless IAM DB authentication."
  type        = list(string)
  default     = []
}
