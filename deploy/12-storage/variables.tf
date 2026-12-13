variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "Default GCS bucket location."
  type        = string
  default     = "europe-west1"
}

variable "state_bucket" {
  description = "GCS bucket storing Terraform remote states."
  type        = string
}

variable "enable_soc2_compliance" {
  description = "Encrypt storage buckets with CMEK from 02-security when true."
  type        = bool
  default     = false
}

variable "buckets" {
  description = "Map of logical key => bucket configuration."
  type = map(object({
    name                     = string
    location                 = optional(string, null)
    storage_class            = optional(string, "STANDARD")
    versioning               = optional(bool, true)
    public_access_prevention = optional(string, "enforced")
    force_destroy            = optional(bool, false)
    labels                   = optional(map(string), {})
    iam_bindings             = optional(map(list(string)), {})
  }))
  default = {}
}
