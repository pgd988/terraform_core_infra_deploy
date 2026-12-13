output "name" {
  description = "Name of the GKE cluster."
  value       = var.create_cluster ? google_container_cluster.primary[0].name : null
}

output "endpoint" {
  description = "Control plane IP endpoint of the GKE cluster."
  value       = var.create_cluster ? google_container_cluster.primary[0].endpoint : null
}

output "cluster_ca_certificate" {
  description = "Base64-encoded cluster CA certificate."
  value       = var.create_cluster ? try(google_container_cluster.primary[0].master_auth[0].cluster_ca_certificate, null) : null
}

output "dns_endpoint" {
  description = "DNS-based control plane endpoint (if enabled)."
  value       = var.create_cluster && var.enable_dns_control_plane ? try(google_container_cluster.primary[0].control_plane_endpoints_config[0].dns_endpoint_config[0].endpoint, null) : null
}

output "node_service_account_email" {
  description = "Service Account email configured on GKE node pools."
  value       = var.node_service_account
}
