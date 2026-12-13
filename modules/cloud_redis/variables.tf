variable "create_redis" {
  description = "Toggle creation of the Memorystore Redis instance."
  type        = bool
  default     = true
}

variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "name" {
  description = "Memorystore Redis instance name."
  type        = string
}

variable "region" {
  description = "GCP region."
  type        = string
}

variable "zone" {
  description = "GCP zone for the Redis primary node."
  type        = string
}

variable "network_id" {
  description = "Authorized VPC network ID/self-link."
  type        = string
}

variable "tier" {
  description = "Service tier: BASIC or STANDARD_HA."
  type        = string
  default     = "BASIC"

  validation {
    condition     = contains(["BASIC", "STANDARD_HA"], var.tier)
    error_message = "tier must be BASIC or STANDARD_HA."
  }
}

variable "memory_size_gb" {
  description = "Memory size in GiB."
  type        = number
  default     = 1
}

variable "redis_version" {
  description = "Memorystore Redis engine version."
  type        = string
  default     = "REDIS_7_2"
}

variable "auth_enabled" {
  description = "Enable Redis AUTH authentication."
  type        = bool
  default     = true
}

variable "transit_encryption_mode" {
  description = "In-transit TLS mode: SERVER_AUTHENTICATION or DISABLED."
  type        = string
  default     = "SERVER_AUTHENTICATION"

  validation {
    condition     = contains(["SERVER_AUTHENTICATION", "DISABLED"], var.transit_encryption_mode)
    error_message = "transit_encryption_mode must be SERVER_AUTHENTICATION or DISABLED."
  }
}

variable "store_auth_in_secret_manager" {
  description = "Store the generated Redis auth string in Secret Manager (note: value is present in Terraform state when true)."
  type        = bool
  default     = false
}

variable "labels" {
  description = "GCP resource labels."
  type        = map(string)
  default     = {}
}
