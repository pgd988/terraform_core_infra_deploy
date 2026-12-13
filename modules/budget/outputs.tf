output "general_budget_name" {
  description = "Resource name of the general project billing budget."
  value       = google_billing_budget.general_budget.name
}

output "service_budget_names" {
  description = "Map of service budget keys to their GCP resource names."
  value       = { for k, b in google_billing_budget.service_budgets : k => b.name }
}
