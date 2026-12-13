variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region for Cloud KMS."
  type        = string
  default     = "europe-west1"
}

variable "enable_soc2_compliance" {
  description = "Top-level SOC2 compliance switch (enables scoped audit logs and CMEK unless individually overridden)."
  type        = bool
  default     = false
}

variable "enable_project_audit_logs" {
  description = "Optional per-layer override for Cloud Audit Logs (defaults to enable_soc2_compliance when null)."
  type        = bool
  default     = null
}

variable "enable_cmek" {
  description = "Optional per-layer override for Cloud KMS CMEK keyring/key (defaults to enable_soc2_compliance when null)."
  type        = bool
  default     = null
}

variable "audit_log_services" {
  description = "GCP services to audit when project audit logs are enabled (set [\"allServices\"] if required by your auditor)."
  type        = list(string)
  default = [
    "storage.googleapis.com",
    "cloudsql.googleapis.com",
    "secretmanager.googleapis.com",
    "kms.googleapis.com",
    "iam.googleapis.com",
    "container.googleapis.com"
  ]
}

variable "enable_data_read_audit_logs" {
  description = "Include DATA_READ audit logs alongside ADMIN_READ and DATA_WRITE."
  type        = bool
  default     = true
}

variable "data_read_exempted_members" {
  description = "Optional IAM identities exempted from high-volume DATA_READ audit logs (e.g., telemetry SAs)."
  type        = list(string)
  default     = []
}

variable "enable_vpc_service_controls" {
  description = "Enable project-bound VPC Service Controls perimeter."
  type        = bool
  default     = false
}

variable "access_context_manager_policy_id" {
  description = "Numeric Access Context Manager Access Policy ID (required if enable_vpc_service_controls is true)."
  type        = string
  default     = null
}

variable "vpc_sc_restricted_services" {
  description = "GCP APIs protected inside the VPC-SC perimeter."
  type        = list(string)
  default = [
    "storage.googleapis.com",
    "bigquery.googleapis.com",
    "sqladmin.googleapis.com"
  ]
}

variable "vpc_sc_developer_ip_ranges" {
  description = "Optional developer CIDR ranges allowed through VPC-SC Access Level."
  type        = list(string)
  default     = []
}

variable "vpc_sc_developer_iam_members" {
  description = "Optional IAM identities allowed via VPC-SC Ingress Policy."
  type        = list(string)
  default     = []
}

variable "secrets" {
  description = "List of Secret Manager secret IDs to provision as empty containers."
  type        = list(string)
  default     = []
}

variable "secrets_map" {
  description = "Detailed map of Secret Manager secret container configurations."
  type = map(object({
    labels              = optional(map(string), {})
    kms_key_name        = optional(string, null)
    secret_accessors    = optional(list(string), [])
    version_destroy_ttl = optional(string, null)
  }))
  default = {}
}
