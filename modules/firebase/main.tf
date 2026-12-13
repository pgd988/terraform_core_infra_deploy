locals {
  additional_services = toset(concat(
    var.enable_crashlytics ? [
      "firebasecrashlytics.googleapis.com",
      "firebaseinstallations.googleapis.com",
    ] : [],
    var.enable_analytics ? [
      "firebaseanalytics.googleapis.com",
    ] : [],
    var.enable_performance ? [
      "firebaseperformance.googleapis.com",
      "firebaseinstallations.googleapis.com",
    ] : [],
    var.enable_fcm ? [
      "fcm.googleapis.com",
      "fcmregistrations.googleapis.com",
      "firebaseinstallations.googleapis.com",
    ] : [],
    var.enable_app_check ? [
      "firebaseappcheck.googleapis.com",
    ] : [],
    var.enable_remote_config ? [
      "firebaseremoteconfig.googleapis.com",
    ] : [],
    var.enable_firestore_rules ? [
      "firebaserules.googleapis.com",
      "firestore.googleapis.com",
    ] : [],
  ))
}

resource "google_project_service" "firebase" {
  provider = google-beta
  project  = var.project_id
  for_each = toset([
    "firebase.googleapis.com",
    "firebaseappdistribution.googleapis.com",
  ])
  service            = each.key
  disable_on_destroy = false
}

resource "google_project_service" "additional_services" {
  provider           = google-beta
  project            = var.project_id
  for_each           = local.additional_services
  service            = each.key
  disable_on_destroy = false
}

resource "google_firebase_project" "default" {
  provider = google-beta
  project  = var.project_id

  depends_on = [
    google_project_service.firebase,
    google_project_service.additional_services,
  ]
}

resource "google_project_service" "test_lab" {
  provider = google-beta
  project  = var.project_id
  for_each = var.enable_test_lab ? toset([
    "testing.googleapis.com",
    "toolresults.googleapis.com",
    "devicerun.googleapis.com",
    "devicestreaming.googleapis.com",
  ]) : toset([])
  service            = each.key
  disable_on_destroy = false
}

resource "google_storage_bucket" "test_lab" {
  provider                    = google-beta
  count                       = var.enable_test_lab ? 1 : 0
  name                        = coalesce(var.test_lab_bucket_name, "cloud-test-${var.project_id}")
  project                     = var.project_id
  location                    = var.location
  uniform_bucket_level_access = true
  force_destroy               = false
  public_access_prevention    = "enforced"

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age = 30
    }
  }

  depends_on = [
    google_project_service.test_lab,
  ]
}

resource "google_storage_bucket_iam_member" "test_lab_members" {
  for_each = var.enable_test_lab ? toset(var.test_lab_bucket_members) : toset([])

  bucket = google_storage_bucket.test_lab[0].name
  role   = "roles/storage.objectAdmin"
  member = each.value
}

resource "google_firebase_app_check_service_config" "services" {
  provider = google-beta
  for_each = var.enable_app_check ? var.app_check_enforcement_services : {}

  project          = var.project_id
  service_id       = each.key
  enforcement_mode = each.value

  depends_on = [
    google_project_service.additional_services,
  ]
}
