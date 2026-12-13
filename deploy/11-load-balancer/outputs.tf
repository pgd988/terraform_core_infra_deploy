output "lb_ip" {
  description = "Static Global External IP of the HTTPS Load Balancer."
  value       = module.load_balancer.lb_ip
}

output "tcp_health_check_id" {
  description = "Shared USE_SERVING_PORT TCP health check ID."
  value       = module.load_balancer.tcp_health_check_id
}

output "ssl_certificate_name" {
  description = "Deterministic domain-hashed Google-managed SSL certificate name."
  value       = module.load_balancer.ssl_certificate_name
}

output "ssl_policy_id" {
  description = "TLS 1.2+ SSL policy ID attached to the HTTPS proxy."
  value       = module.load_balancer.ssl_policy_id
}
