output "network_id" {
  description = "Primary VPC network ID."
  value       = module.vpc.network_id
}

output "network_name" {
  description = "Primary VPC network name."
  value       = module.vpc.network_name
}

output "subnets" {
  description = "Primary VPC subnetwork map keyed by '<region>/<subnet_name>'."
  value       = module.vpc.subnets
}

output "sandbox_network_id" {
  description = "Optional sandbox VPC network ID."
  value       = var.enable_sandbox_vpc ? module.sandbox_vpc[0].network_id : null
}

output "sandbox_subnets" {
  description = "Optional sandbox VPC subnetwork map."
  value       = var.enable_sandbox_vpc ? module.sandbox_vpc[0].subnets : {}
}
