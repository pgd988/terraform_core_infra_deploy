variable "project_id" {
  type        = string
  description = "The GCP project ID where Firebase resources will be provisioned."
}

variable "create_default_android_app" {
  type        = bool
  description = "Register a template Android Firebase app."
  default     = true
}

variable "default_android_app_package_name" {
  type        = string
  description = "Android application package name."
  default     = "com.example.app"
}

variable "default_android_app_display_name" {
  type        = string
  description = "Display name of the template Android app."
  default     = "Example Android App"
}

variable "create_default_apple_app" {
  type        = bool
  description = "Register a template Apple (iOS) Firebase app."
  default     = true
}

variable "default_apple_app_bundle_id" {
  type        = string
  description = "Apple application bundle ID."
  default     = "com.example.app"
}

variable "default_apple_app_display_name" {
  type        = string
  description = "Display name of the template Apple app."
  default     = "Example Apple App"
}

variable "enable_test_lab" {
  type        = bool
  description = "Enable Firebase Test Lab APIs and results GCS bucket."
  default     = false
}

variable "enable_crashlytics" {
  type        = bool
  description = "Enable Firebase Crashlytics API."
  default     = true
}

variable "enable_analytics" {
  type        = bool
  description = "Enable Google Analytics for Firebase API."
  default     = true
}

variable "enable_performance" {
  type        = bool
  description = "Enable Firebase Performance Monitoring API."
  default     = true
}

variable "enable_fcm" {
  type        = bool
  description = "Enable Firebase Cloud Messaging (FCM) API."
  default     = true
}

variable "enable_app_check" {
  type        = bool
  description = "Enable Firebase App Check API."
  default     = true
}

variable "enable_remote_config" {
  type        = bool
  description = "Enable Firebase Remote Config API."
  default     = false
}

variable "enable_app_check_play_integrity" {
  type        = bool
  description = "Enable App Check Play Integrity attestation for the template Android app."
  default     = false
}

variable "enable_app_check_app_attest" {
  type        = bool
  description = "Enable App Check App Attest provider for the template Apple app."
  default     = false
}

variable "app_check_enforcement_services" {
  type        = map(string)
  description = "Map of backend service IDs to App Check enforcement mode (e.g., { 'firestore.googleapis.com' = 'UNENFORCED' })."
  default     = {}
}

variable "app_check_token_ttl" {
  type        = string
  description = "Token TTL for App Check attestation providers (e.g., '3600s')."
  default     = "3600s"
}

variable "location" {
  type        = string
  description = "Location for Firebase Test Lab GCS results bucket."
  default     = "europe-west1"
}

variable "test_lab_bucket_name" {
  type        = string
  description = "Optional custom bucket name for Firebase Test Lab results (defaults to cloud-test-<project_id>)."
  default     = null
}

variable "test_lab_bucket_members" {
  type        = list(string)
  description = "IAM members granted roles/storage.objectAdmin on the Test Lab results bucket."
  default     = []
}

variable "enable_firestore_rules" {
  type        = bool
  description = "Enable declarative management of Cloud Firestore security rules."
  default     = false
}

variable "firestore_database_name" {
  type        = string
  description = "Firestore database ID to bind security rules to (e.g., '(default)' or a named database)."
  default     = "(default)"
}

variable "firestore_rules_content" {
  type        = string
  description = "Optional custom Firestore rules string. Defaults to modules/firebase/rules/firestore.rules."
  default     = null
}
