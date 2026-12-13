output "id" {
  description = "Resource ID of the Memorystore Redis instance."
  value       = length(google_redis_instance.default) > 0 ? google_redis_instance.default[0].id : null
}

output "host" {
  description = "Private IP address of the Redis instance."
  value       = length(google_redis_instance.default) > 0 ? google_redis_instance.default[0].host : null
}

output "port" {
  description = "TCP port of the Redis instance."
  value       = length(google_redis_instance.default) > 0 ? google_redis_instance.default[0].port : null
}

output "secret_id" {
  description = "Secret Manager secret ID storing the Redis AUTH string, if enabled."
  value       = length(google_secret_manager_secret.redis_auth) > 0 ? google_secret_manager_secret.redis_auth[0].secret_id : null
}
