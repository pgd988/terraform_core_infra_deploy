variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "The GCP region for the KMS keyring."
  type        = string
}

variable "enable_cmek" {
  description = "Provision Customer-Managed Encryption Keys (CMEK) for SOC2/encryption-at-rest compliance."
  type        = bool
  default     = false
}

variable "keyring_name_prefix" {
  description = "Prefix for the Cloud KMS keyring name (a random suffix is appended because KMS keyrings cannot be deleted)."
  type        = string
  default     = "platform-cmek-keyring"
}

variable "key_name" {
  description = "Name of the Cloud KMS CryptoKey."
  type        = string
  default     = "platform-cmek-key"
}

variable "rotation_period" {
  description = "Automatic key rotation period in seconds (default: 90 days)."
  type        = string
  default     = "7776000s"
}
