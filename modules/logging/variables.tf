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
