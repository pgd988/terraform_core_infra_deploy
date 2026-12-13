mock_provider "google" {}

variables {
  project_id = "example-project-id"
  name       = "example-project-id-app-assets"
}

run "verify_storage_security_defaults" {
  command = plan

  assert {
    condition     = google_storage_bucket.bucket.uniform_bucket_level_access == true
    error_message = "UBLA must be enabled by default."
  }

  assert {
    condition     = google_storage_bucket.bucket.public_access_prevention == "enforced"
    error_message = "public_access_prevention must default to enforced."
  }

  assert {
    condition     = google_storage_bucket.bucket.versioning[0].enabled == true
    error_message = "Object versioning must be enabled by default."
  }

  assert {
    condition     = google_storage_bucket.bucket.soft_delete_policy[0].retention_duration_seconds == 604800
    error_message = "Soft-delete retention should default to 7 days (604800s)."
  }
}
