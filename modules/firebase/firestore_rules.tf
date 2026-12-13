# ==============================================================================
# Cloud Firestore Security Rules (Ruleset & Release)
# ==============================================================================

resource "google_firebaserules_ruleset" "firestore" {
  provider = google-beta
  count    = var.enable_firestore_rules ? 1 : 0
  project  = var.project_id

  source {
    files {
      name    = "firestore.rules"
      content = var.firestore_rules_content != null ? var.firestore_rules_content : file("${path.module}/rules/firestore.rules")
    }
  }

  depends_on = [
    google_firebase_project.default,
    google_project_service.additional_services,
  ]
}

resource "google_firebaserules_release" "firestore" {
  provider = google-beta
  count    = var.enable_firestore_rules ? 1 : 0
  project  = var.project_id

  name         = var.firestore_database_name == "(default)" ? "cloud.firestore" : "cloud.firestore/${var.firestore_database_name}"
  ruleset_name = startswith(google_firebaserules_ruleset.firestore[0].name, "projects/") ? google_firebaserules_ruleset.firestore[0].name : "projects/${var.project_id}/rulesets/${google_firebaserules_ruleset.firestore[0].name}"

  lifecycle {
    replace_triggered_by = [
      google_firebaserules_ruleset.firestore[0]
    ]
  }

  depends_on = [
    google_firebaserules_ruleset.firestore,
  ]
}
