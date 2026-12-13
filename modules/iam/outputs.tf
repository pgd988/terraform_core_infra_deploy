output "service_accounts" {
  description = "Map of Service Account ID => Service Account email."
  value = {
    for sa in google_service_account.service_accounts :
    sa.account_id => sa.email
  }
}

output "service_account_emails" {
  description = "Alias map of Service Account ID => Service Account email."
  value = {
    for sa in google_service_account.service_accounts :
    sa.account_id => sa.email
  }
}
