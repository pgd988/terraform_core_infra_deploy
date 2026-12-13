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
