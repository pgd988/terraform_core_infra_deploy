output "service_accounts" {
  description = "Map of Service Account ID => email."
  value       = module.iam.service_accounts
}
