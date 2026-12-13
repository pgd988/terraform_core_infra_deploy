output "firebase_project" {
  description = "The Firebase project ID."
  value       = google_firebase_project.default.project
}

output "default_android_app_id" {
  description = "Firebase App ID of the template Android app (if created)."
  value       = try(google_firebase_android_app.default[0].app_id, null)
}

output "default_apple_app_id" {
  description = "Firebase App ID of the template Apple app (if created)."
  value       = try(google_firebase_apple_app.default[0].app_id, null)
}

output "enabled_additional_services" {
  description = "Sorted list of additional Firebase APIs enabled."
  value       = sort(keys(google_project_service.additional_services))
}

output "app_check_play_integrity_id" {
  description = "App Check Play Integrity config ID (if enabled)."
  value       = try(google_firebase_app_check_play_integrity_config.default[0].id, null)
}

output "app_check_app_attest_id" {
  description = "App Check App Attest config ID (if enabled)."
  value       = try(google_firebase_app_check_app_attest_config.default[0].id, null)
}

output "test_lab_bucket_name" {
  description = "Name of the Firebase Test Lab results bucket (if enabled)."
  value       = var.enable_test_lab ? google_storage_bucket.test_lab[0].name : null
}

output "test_lab_bucket_url" {
  description = "gs:// URL of the Firebase Test Lab results bucket (if enabled)."
  value       = var.enable_test_lab ? google_storage_bucket.test_lab[0].url : null
}

output "firestore_ruleset_name" {
  description = "Name of the deployed Firestore ruleset (if enabled)."
  value       = try(google_firebaserules_ruleset.firestore[0].name, null)
}

output "firestore_release_name" {
  description = "Name of the deployed Firestore release (if enabled)."
  value       = try(google_firebaserules_release.firestore[0].name, null)
}
