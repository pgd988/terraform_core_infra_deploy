locals {
  all_sa_roles = merge(
    var.service_account_roles,
    { for k, v in var.service_accounts_with_roles : k => v.roles if length(try(v.roles, [])) > 0 }
  )

  sa_role_bindings = flatten([
    for sa_id, roles in local.all_sa_roles : [
      for role in roles : {
        sa_id = sa_id
        role  = role
      }
    ]
  ])

  sa_workload_identity_bindings = flatten([
    for sa_id, config in var.service_accounts_with_roles : [
      for wi_user in coalesce(config.workload_identity_users, []) : {
        sa_id   = sa_id
        wi_user = wi_user
      }
    ]
  ])
}

resource "google_project_iam_member" "service_account_roles" {
  for_each = {
    for binding in local.sa_role_bindings :
    "${binding.sa_id}_${binding.role}" => binding
  }

  project = var.project_id
  role    = each.value.role
  member  = "serviceAccount:${google_service_account.service_accounts[each.value.sa_id].email}"
}

resource "google_service_account_iam_member" "workload_identity" {
  for_each = {
    for binding in local.sa_workload_identity_bindings :
    "${binding.sa_id}_${binding.wi_user}" => binding
  }

  service_account_id = google_service_account.service_accounts[each.value.sa_id].name
  role               = "roles/iam.workloadIdentityUser"
  member             = each.value.wi_user
}
