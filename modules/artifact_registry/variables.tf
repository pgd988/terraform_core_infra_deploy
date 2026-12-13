variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "The GCP region for the Artifact Registry repository."
  type        = string
}

variable "repository_id" {
  description = "Repository ID for Docker images."
  type        = string
  default     = "gke-docker-repo"
}

variable "description" {
  description = "Repository description."
  type        = string
  default     = "Docker repository for container workloads"
}

variable "labels" {
  description = "Resource labels."
  type        = map(string)
  default     = {}
}

variable "kms_key_name" {
  description = "Optional CMEK Cloud KMS CryptoKey ID."
  type        = string
  default     = null
}

variable "vulnerability_scanning_config" {
  description = "Vulnerability scanning setting: INHERITED or DISABLED."
  type        = string
  default     = "INHERITED"

  validation {
    condition     = contains(["INHERITED", "DISABLED"], var.vulnerability_scanning_config)
    error_message = "vulnerability_scanning_config must be 'INHERITED' or 'DISABLED'."
  }
}

variable "enable_cleanup_policy" {
  description = "Enable automated image cleanup keeping only the most recent versions."
  type        = bool
  default     = true
}

variable "cleanup_keep_count" {
  description = "Number of most recent versions per image package to retain when cleanup is enabled."
  type        = number
  default     = 3
}

variable "immutable_tags" {
  description = "Prevent existing image tags from being overwritten or deleted."
  type        = bool
  default     = true
}
