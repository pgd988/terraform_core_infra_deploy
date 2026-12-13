locals {
  all_service_account_ids = toset(concat(
    var.service_accounts,
    keys(var.service_account_roles),
    keys(var.service_accounts_with_roles)
  ))
}

resource "google_service_account" "service_accounts" {
  for_each     = local.all_service_account_ids
  account_id   = each.value
  display_name = try(var.service_accounts_with_roles[each.value].display_name, "Service Account ${each.value}")
  description  = try(var.service_accounts_with_roles[each.value].description, null)
  project      = var.project_id
}
