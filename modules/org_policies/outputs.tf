output "org_id" {
  description = "The organization ID used."
  value       = var.org_id
}

output "project_id" {
  description = "The project ID used."
  value       = var.project_id
}

output "access_context_manager_policy_id" {
  description = "The Access Context Manager Access Policy resource name, if created."
  value       = length(google_access_context_manager_access_policy.access_policy) > 0 ? google_access_context_manager_access_policy.access_policy[0].name : null
}
