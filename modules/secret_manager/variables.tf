variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "secrets" {
  description = "List of secret IDs to provision as empty containers in GCP Secret Manager."
  type        = list(string)
  default     = []

  validation {
    condition = alltrue([
      for s in var.secrets : can(regex("^[a-zA-Z0-9-_]{1,255}$", s))
    ])
    error_message = "Secret IDs in var.secrets must be 1-255 characters containing only letters, digits, hyphens (-), and underscores (_)."
  }
}

variable "secrets_map" {
  description = "Map of secret ID => configuration (labels, CMEK key, secret_accessors, version_destroy_ttl)."
  type = map(object({
    labels              = optional(map(string), {})
    kms_key_name        = optional(string, null)
    secret_accessors    = optional(list(string), [])
    version_destroy_ttl = optional(string, null)
  }))
  default = {}

  validation {
    condition = alltrue([
      for id, _ in var.secrets_map : can(regex("^[a-zA-Z0-9-_]{1,255}$", id))
    ])
    error_message = "Secret IDs (keys) in var.secrets_map must be 1-255 characters containing only letters, digits, hyphens (-), and underscores (_)."
  }
}

variable "labels" {
  description = "Default GCP labels applied to all provisioned secrets."
  type        = map(string)
  default     = {}
}
