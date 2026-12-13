output "gke_cluster_name" {
  description = "Name of the provisioned GKE cluster."
  value       = module.gke_cluster.name
}

output "gke_cluster_location" {
  description = "Primary control-plane zone/location of the GKE cluster."
  value       = var.zone
}

output "gke_cluster_endpoint" {
  description = "GKE control-plane endpoint consumed by 10-gke-addons."
  value       = module.gke_cluster.endpoint
}

output "gke_cluster_ca_certificate" {
  description = "Base64-encoded cluster CA certificate consumed by 10-gke-addons."
  value       = module.gke_cluster.cluster_ca_certificate
  sensitive   = true
}

output "gke_dns_endpoint" {
  description = "DNS-based control-plane endpoint (if enabled)."
  value       = module.gke_cluster.dns_endpoint
}

output "node_locations" {
  description = "Multi-zone node locations for standalone NEGs."
  value       = var.node_locations
}

output "gke_default_pool_env_label" {
  description = "Node selector env label on default-pool (consumed by 10-gke-addons)."
  value       = var.gke_default_pool_env_label
}
