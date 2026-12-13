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
  description = "GCP zone."
  type        = string
  default     = "europe-west1-b"
}

variable "state_bucket" {
  description = "GCS bucket storing Terraform remote states."
  type        = string
}

variable "enable_redis" {
  description = "Toggle creation of Memorystore Redis."
  type        = bool
  default     = false
}

variable "redis_name" {
  type    = string
  default = "core-redis"
}

variable "tier" {
  type    = string
  default = "BASIC"
}

variable "memory_size_gb" {
  type    = number
  default = 1
}

variable "redis_version" {
  type    = string
  default = "REDIS_7_2"
}

variable "transit_encryption_mode" {
  type    = string
  default = "SERVER_AUTHENTICATION"
}

variable "auth_enabled" {
  description = "Enable Memorystore Redis AUTH (defaults to false to avoid storing auth_string in Terraform state; relies on private VPC + TLS)."
  type        = bool
  default     = false
}
