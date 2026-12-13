mock_provider "google" {}

variables {
  project_id = "example-project-id"
}

run "verify_archive_sink_disabled_by_default" {
  command = plan

  assert {
    condition     = length(google_storage_bucket.audit_archive) == 0
    error_message = "Cold GCS audit archive bucket must be opt-in."
  }

  assert {
    condition     = length(google_logging_project_sink.audit_archive) == 0
    error_message = "Audit archive sink must be opt-in."
  }
}

run "verify_cold_gcs_audit_archive_sink" {
  command = plan

  variables {
    enable_audit_archive_sink                 = true
    audit_archive_storage_class               = "ARCHIVE"
    audit_archive_retention_days              = 365
    exclude_archived_data_access_from_default = true
  }

  assert {
    condition     = google_storage_bucket.audit_archive[0].storage_class == "ARCHIVE"
    error_message = "Audit archive bucket must use ARCHIVE storage class."
  }

  assert {
    condition     = google_storage_bucket.audit_archive[0].uniform_bucket_level_access == true
    error_message = "Audit archive bucket must enforce UBLA."
  }

  assert {
    condition     = google_storage_bucket.audit_archive[0].public_access_prevention == "enforced"
    error_message = "Audit archive bucket must enforce Public Access Prevention."
  }

  assert {
    condition     = google_storage_bucket.audit_archive[0].retention_policy[0].retention_period == 31536000
    error_message = "365-day retention policy must equal 31,536,000 seconds."
  }

  assert {
    condition     = google_logging_project_sink.audit_archive[0].unique_writer_identity == true
    error_message = "Archive sink must use a unique writer identity."
  }

  assert {
    condition     = contains(keys(google_logging_project_exclusion.exclusions), "exclude-archived-data-access-audit")
    error_message = "Data Access audit exclusion should be added when exclude_archived_data_access_from_default is true."
  }
}
