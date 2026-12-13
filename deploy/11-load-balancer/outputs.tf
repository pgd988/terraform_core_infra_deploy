output "lb_ip" {
  description = "Static Global External IP of the HTTPS Load Balancer."
  value       = module.load_balancer.lb_ip
}

output "tcp_health_check_id" {
  description = "Shared USE_SERVING_PORT TCP health check ID."
  value       = module.load_balancer.tcp_health_check_id
}
