output "redis_host" {
  description = "Private IP address of the Redis instance."
  value       = module.redis.host
}

output "redis_port" {
  description = "TCP port of the Redis instance."
  value       = module.redis.port
}

output "redis_auth_secret_id" {
  description = "Secret Manager secret ID for Redis AUTH (if enabled)."
  value       = module.redis.secret_id
}
