mock_provider "google" {}
mock_provider "google-beta" {}

variables {
  project_id = "example-project-id"
}

run "verify_generic_firebase_defaults" {
  command = plan

  assert {
    condition     = google_firebase_android_app.default[0].package_name == "com.example.app"
    error_message = "Template Android app must default to com.example.app."
  }

  assert {
    condition     = google_firebase_apple_app.default[0].bundle_id == "com.example.app"
    error_message = "Template Apple app must default to com.example.app."
  }

  assert {
    condition     = length(google_firebaserules_ruleset.firestore) == 0
    error_message = "Firestore rules deployment should be opt-in (disabled by default)."
  }
}

run "verify_test_lab_bucket_and_firestore_rules" {
  command = plan

  variables {
    enable_test_lab        = true
    enable_firestore_rules = true
  }

  assert {
    condition     = google_storage_bucket.test_lab[0].public_access_prevention == "enforced"
    error_message = "Test Lab bucket must enforce public_access_prevention."
  }

  assert {
    condition     = google_firebaserules_release.firestore[0].name == "cloud.firestore"
    error_message = "Default Firestore database release name must be 'cloud.firestore'."
  }
}

run "verify_named_firestore_database_release" {
  command = plan

  variables {
    enable_firestore_rules  = true
    firestore_database_name = "example-app-db"
  }

  assert {
    condition     = google_firebaserules_release.firestore[0].name == "cloud.firestore/example-app-db"
    error_message = "Named Firestore database release must follow 'cloud.firestore/<db>' format."
  }
}
