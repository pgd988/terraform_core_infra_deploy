output "kms_key_id" {
  description = "Cloud KMS CryptoKey ID for CMEK encryption (null when disabled)."
  value       = module.kms.kms_key_id
}

output "secret_manager_secret_ids" {
  description = "List of created Secret Manager container IDs."
  value       = module.secret_manager.secret_ids
}

output "secret_manager_secrets" {
  description = "Map of Secret Manager secret resources."
  value       = module.secret_manager.secrets
}

output "vpc_sc_perimeter_name" {
  description = "VPC Service Perimeter name, if enabled."
  value       = var.enable_vpc_service_controls ? module.vpc_service_controls[0].perimeter_name : null
}
