variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region for Firebase Storage/Test Lab buckets."
  type        = string
  default     = "europe-west1"
}

variable "create_default_android_app" {
  type    = bool
  default = true
}

variable "default_android_app_package_name" {
  type    = string
  default = "com.example.app"
}

variable "default_android_app_display_name" {
  type    = string
  default = "Example Android App"
}

variable "create_default_apple_app" {
  type    = bool
  default = true
}

variable "default_apple_app_bundle_id" {
  type    = string
  default = "com.example.app"
}

variable "default_apple_app_display_name" {
  type    = string
  default = "Example Apple App"
}

variable "enable_test_lab" {
  type    = bool
  default = false
}

variable "enable_crashlytics" {
  type    = bool
  default = true
}

variable "enable_analytics" {
  type    = bool
  default = true
}

variable "enable_performance" {
  type    = bool
  default = true
}

variable "enable_fcm" {
  type    = bool
  default = true
}

variable "enable_app_check" {
  type    = bool
  default = true
}

variable "enable_remote_config" {
  type    = bool
  default = false
}

variable "enable_app_check_play_integrity" {
  type    = bool
  default = false
}

variable "enable_app_check_app_attest" {
  type    = bool
  default = false
}

variable "app_check_enforcement_services" {
  type    = map(string)
  default = {}
}

variable "enable_firestore_rules" {
  type    = bool
  default = false
}

variable "firestore_database_name" {
  type    = string
  default = "(default)"
}
