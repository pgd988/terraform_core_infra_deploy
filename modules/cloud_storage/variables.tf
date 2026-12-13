variable "name" {
  description = "Globally unique GCS bucket name."
  type        = string
}

variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "location" {
  description = "GCS location (region, dual-region, or multi-region)."
  type        = string
  default     = "europe-west1"
}

variable "storage_class" {
  description = "Storage class: STANDARD, NEARLINE, COLDLINE, or ARCHIVE."
  type        = string
  default     = "STANDARD"
}

variable "uniform_bucket_level_access" {
  description = "Enable Uniform Bucket-Level Access (IAM-only access control)."
  type        = bool
  default     = true
}

variable "public_access_prevention" {
  description = "Public access prevention mode: enforced or inherited."
  type        = string
  default     = "enforced"
}

variable "force_destroy" {
  description = "Allow destroying non-empty buckets (default: false)."
  type        = bool
  default     = false
}

variable "versioning" {
  description = "Enable object versioning."
  type        = bool
  default     = true
}

variable "kms_key_name" {
  description = "Optional Cloud KMS CryptoKey ID for CMEK encryption."
  type        = string
  default     = null
}

variable "retention_policy" {
  description = "Optional object retention policy."
  type = object({
    retention_period = number
    is_locked        = optional(bool, false)
  })
  default = null
}

variable "soft_delete_retention_duration_seconds" {
  description = "Soft-delete retention duration in seconds (default: 604800 = 7 days)."
  type        = number
  default     = 604800
}

variable "lifecycle_rules" {
  description = "List of GCS object lifecycle rules."
  type = list(object({
    action = object({
      type          = string
      storage_class = optional(string)
    })
    condition = object({
      age                        = optional(number)
      created_before             = optional(string)
      with_state                 = optional(string)
      matches_storage_class      = optional(list(string))
      matches_prefix             = optional(list(string))
      matches_suffix             = optional(list(string))
      num_newer_versions         = optional(number)
      custom_time_before         = optional(string)
      days_since_custom_time     = optional(number)
      days_since_noncurrent_time = optional(number)
      noncurrent_time_before     = optional(string)
    })
  }))
  default = []
}

variable "cors" {
  description = "Optional CORS rules."
  type = list(object({
    origin          = optional(list(string))
    method          = optional(list(string))
    response_header = optional(list(string))
    max_age_seconds = optional(number)
  }))
  default = []
}

variable "logging" {
  description = "Optional bucket access logging configuration."
  type = object({
    log_bucket        = string
    log_object_prefix = optional(string)
  })
  default = null
}

variable "website" {
  description = "Optional static website configuration."
  type = object({
    main_page_suffix = optional(string)
    not_found_page   = optional(string)
  })
  default = null
}

variable "autoclass" {
  description = "Optional GCS Autoclass configuration."
  type = object({
    enabled                = bool
    terminal_storage_class = optional(string)
  })
  default = null
}

variable "custom_placement_config" {
  description = "Optional dual-region custom placement locations."
  type = object({
    data_locations = list(string)
  })
  default = null
}

variable "labels" {
  description = "GCP resource labels."
  type        = map(string)
  default     = {}
}

variable "iam_members" {
  description = "List of additive IAM role/member pairs."
  type = list(object({
    role   = string
    member = string
  }))
  default = []
}

variable "iam_bindings" {
  description = "Map of role => list(members) for additive IAM bindings."
  type        = map(list(string))
  default     = {}
}
