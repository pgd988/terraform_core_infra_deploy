variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "Default GCP region."
  type        = string
  default     = "europe-west1"
}

variable "enabled_apis" {
  description = "Optional override list of GCP APIs to enable (uses module defaults when null)."
  type        = list(string)
  default     = null
}
