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

# Optional Secret Manager container storing the generated Redis AUTH string when auth_enabled is true
resource "google_secret_manager_secret" "redis_auth" {
  count     = var.create_redis && var.auth_enabled && var.store_auth_in_secret_manager ? 1 : 0
  secret_id = "${var.name}-auth"
  project   = var.project_id
  labels    = var.labels

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "redis_auth_data" {
  count       = var.create_redis && var.auth_enabled && var.store_auth_in_secret_manager ? 1 : 0
  secret      = google_secret_manager_secret.redis_auth[0].id
  secret_data = google_redis_instance.default[0].auth_string
}
