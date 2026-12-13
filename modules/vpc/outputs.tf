output "network" {
  description = "The created VPC network resource."
  value       = google_compute_network.network
}

output "network_name" {
  description = "The name of the VPC network."
  value       = google_compute_network.network.name
}

output "network_id" {
  description = "The ID of the VPC network."
  value       = google_compute_network.network.id
}

output "subnets" {
  description = "Map of created subnetwork resources keyed by '<region>/<subnet_name>'."
  value       = google_compute_subnetwork.subnetwork
}

output "private_vpc_connection_id" {
  description = "The Private Services Access peering connection ID (if enabled)."
  value       = var.enable_private_services_access ? google_service_networking_connection.private_vpc_connection[0].id : null
}

output "nat_ip_address" {
  description = "The static external IP allocated to Cloud NAT (if enabled)."
  value       = var.enable_cloud_nat ? google_compute_address.nat_ip[0].address : null
}
