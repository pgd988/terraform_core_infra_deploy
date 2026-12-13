variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region."
  type        = string
  default     = "europe-west1"
}

variable "state_bucket" {
  description = "GCS bucket storing Terraform remote states."
  type        = string
}

variable "repository_id" {
  description = "Docker repository ID."
  type        = string
  default     = "gke-docker-repo"
}

variable "enable_soc2_compliance" {
  description = "Encrypt repository with CMEK from 02-security when true."
  type        = bool
  default     = false
}

variable "vulnerability_scanning_config" {
  description = "INHERITED or DISABLED."
  type        = string
  default     = "INHERITED"
}

variable "immutable_tags" {
  description = "Prevent modifying or deleting existing Docker tags."
  type        = bool
  default     = true
}

variable "enable_cleanup_policy" {
  description = "Retain only the latest N image versions."
  type        = bool
  default     = true
}

variable "cleanup_keep_count" {
  description = "Number of recent image versions to retain."
  type        = number
  default     = 3
}
