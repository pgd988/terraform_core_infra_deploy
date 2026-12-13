output "instance_id" {
  description = "Resource ID of the Compute Engine instance."
  value       = var.create_vm ? google_compute_instance.vm[0].id : null
}

output "internal_ip" {
  description = "Internal IP address of the instance."
  value       = var.create_vm ? google_compute_instance.vm[0].network_interface[0].network_ip : null
}

output "external_ip" {
  description = "External IP address (if allocated)."
  value       = var.create_vm && contains(["EXTERNAL_STATIC", "EXTERNAL_EPHEMERAL"], var.ip_type) ? try(google_compute_instance.vm[0].network_interface[0].access_config[0].nat_ip, null) : null
}

output "self_link" {
  description = "Self-link of the instance."
  value       = var.create_vm ? google_compute_instance.vm[0].self_link : null
}

output "instance_group_id" {
  description = "ID of the unmanaged instance group, if created."
  value       = var.create_vm && var.create_instance_group ? google_compute_instance_group.unmanaged[0].id : null
}

output "service_account_email" {
  description = "Service account attached to the VM."
  value       = var.create_vm && var.service_account_email != null ? var.service_account_email : null
}

output "metadata" {
  description = "Metadata map configured on the VM."
  value       = var.create_vm ? google_compute_instance.vm[0].metadata : {}
}

output "resource_policies" {
  description = "Snapshot schedule resource policies attached to the VM boot disk."
  value       = var.resource_policies
}
