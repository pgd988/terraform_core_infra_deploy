mock_provider "google" {}

variables {
  project_id = "example-project-id"
  region     = "europe-west1"
}

run "verify_secure_defaults" {
  command = plan

  assert {
    condition     = google_artifact_registry_repository.repo.docker_config[0].immutable_tags == true
    error_message = "Docker tags must be immutable by default."
  }

  assert {
    condition     = google_artifact_registry_repository.repo.vulnerability_scanning_config[0].enablement_config == "INHERITED"
    error_message = "Vulnerability scanning should default to INHERITED."
  }

  assert {
    condition     = length(google_artifact_registry_repository.repo.cleanup_policies) == 2
    error_message = "Cleanup retention policies should be enabled by default."
  }
}
