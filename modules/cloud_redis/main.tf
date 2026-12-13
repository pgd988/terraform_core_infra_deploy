resource "google_redis_instance" "default" {
  count                   = var.create_redis ? 1 : 0
  name                    = var.name
  project                 = var.project_id
  tier                    = var.tier
  memory_size_gb          = var.memory_size_gb
  region                  = var.region
  location_id             = var.zone
  authorized_network      = var.network_id
  redis_version           = var.redis_version
  auth_enabled            = var.auth_enabled
  transit_encryption_mode = var.transit_encryption_mode
  labels                  = var.labels
}

# Empty Secret Manager container only (never write auth_string via secret_version in Terraform state).
# If auth_enabled = true, retrieve the generated AUTH string out-of-band via `gcloud redis instances get-auth-string`
# and populate a Secret Manager version outside Terraform.
resource "google_secret_manager_secret" "redis_auth" {
  count     = var.create_redis && var.auth_enabled ? 1 : 0
  secret_id = "${var.name}-auth"
  project   = var.project_id
  labels    = var.labels

  replication {
    auto {}
  }
}
