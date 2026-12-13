output "gke_cluster_name" {
  value = module.gke_cluster.name
}

output "gke_cluster_endpoint" {
  value = module.gke_cluster.endpoint
}

output "gke_dns_endpoint" {
  value = module.gke_cluster.dns_endpoint
}

output "node_locations" {
  value = var.node_locations
}
