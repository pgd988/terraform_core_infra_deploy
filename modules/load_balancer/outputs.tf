output "lb_ip" {
  description = "Static Global External IP address of the HTTPS Load Balancer."
  value       = length(google_compute_global_address.lb_ip) > 0 ? google_compute_global_address.lb_ip[0].address : null
}

output "tcp_health_check_id" {
  description = "ID of the shared USE_SERVING_PORT TCP health check."
  value       = length(google_compute_health_check.tcp_health_check) > 0 ? google_compute_health_check.tcp_health_check[0].id : null
}

output "ssl_certificate_name" {
  description = "Deterministic domain-hashed name of the Google-managed SSL certificate."
  value       = length(google_compute_managed_ssl_certificate.default) > 0 ? google_compute_managed_ssl_certificate.default[0].name : null
}

output "ssl_policy_id" {
  description = "ID of the TLS 1.2+ SSL policy attached to the HTTPS proxy."
  value       = length(google_compute_ssl_policy.default) > 0 ? google_compute_ssl_policy.default[0].id : null
}
