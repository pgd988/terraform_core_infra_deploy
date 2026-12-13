mock_provider "google" {}

variables {
  project_id = "example-project-id"
  name       = "core-redis"
  region     = "europe-west1"
  zone       = "europe-west1-b"
  network_id = "projects/example-project-id/global/networks/core-vpc"
}

run "verify_secure_defaults_without_state_secrets" {
  command = plan

  assert {
    condition     = google_redis_instance.default[0].auth_enabled == false
    error_message = "Redis auth_enabled must default to false to avoid storing auth_string in Terraform state."
  }

  assert {
    condition     = google_redis_instance.default[0].transit_encryption_mode == "SERVER_AUTHENTICATION"
    error_message = "Redis transit_encryption_mode must default to SERVER_AUTHENTICATION."
  }

  assert {
    condition     = length(google_secret_manager_secret.redis_auth) == 0
    error_message = "No Redis AUTH Secret Manager container should be created when auth_enabled is false."
  }
}

run "verify_empty_secret_container_when_auth_enabled" {
  command = plan

  variables {
    auth_enabled = true
  }

  assert {
    condition     = google_redis_instance.default[0].auth_enabled == true
    error_message = "Redis AUTH should enable when auth_enabled is true."
  }

  assert {
    condition     = length(google_secret_manager_secret.redis_auth) == 1
    error_message = "An empty Secret Manager container should be created when auth_enabled is true."
  }

  assert {
    condition     = google_secret_manager_secret.redis_auth[0].secret_id == "core-redis-auth"
    error_message = "Secret Manager container ID must follow <name>-auth naming."
  }
}
