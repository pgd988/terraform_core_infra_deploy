output "lb_ip" {
  description = "Static Global External IP address of the HTTPS Load Balancer."
  value       = var.create_lb ? google_compute_global_address.lb_ip[0].address : null
}

output "tcp_health_check_id" {
  description = "ID of the shared USE_SERVING_PORT TCP health check."
  value       = var.create_lb ? google_compute_health_check.tcp_health_check[0].id : null
}
