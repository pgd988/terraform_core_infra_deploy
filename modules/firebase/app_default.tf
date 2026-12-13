# ==============================================================================
# Generic Mobile App Registration Template
# Copy this file to app_<your_app>.tf and update identifiers for additional apps.
# ==============================================================================

resource "google_firebase_android_app" "default" {
  provider     = google-beta
  count        = var.create_default_android_app ? 1 : 0
  project      = var.project_id
  display_name = var.default_android_app_display_name
  package_name = var.default_android_app_package_name

  depends_on = [
    google_firebase_project.default
  ]
}

resource "google_firebase_apple_app" "default" {
  provider     = google-beta
  count        = var.create_default_apple_app ? 1 : 0
  project      = var.project_id
  display_name = var.default_apple_app_display_name
  bundle_id    = var.default_apple_app_bundle_id

  depends_on = [
    google_firebase_project.default
  ]
}

resource "google_firebase_app_check_play_integrity_config" "default" {
  provider  = google-beta
  count     = var.create_default_android_app && var.enable_app_check && var.enable_app_check_play_integrity ? 1 : 0
  project   = var.project_id
  app_id    = google_firebase_android_app.default[0].app_id
  token_ttl = var.app_check_token_ttl

  depends_on = [
    google_project_service.additional_services,
    google_firebase_android_app.default,
  ]
}

resource "google_firebase_app_check_app_attest_config" "default" {
  provider  = google-beta
  count     = var.create_default_apple_app && var.enable_app_check && var.enable_app_check_app_attest ? 1 : 0
  project   = var.project_id
  app_id    = google_firebase_apple_app.default[0].app_id
  token_ttl = var.app_check_token_ttl

  depends_on = [
    google_project_service.additional_services,
    google_firebase_apple_app.default,
  ]
}
