locals {
  all_secrets = merge(
    { for s in var.secrets : s => {
      labels              = {}
      kms_key_name        = null
      secret_accessors    = []
      version_destroy_ttl = null
    } },
    var.secrets_map
  )

  secret_accessor_pairs = distinct(flatten([
    for secret_id, config in local.all_secrets : [
      for member in coalesce(config.secret_accessors, []) : {
        secret_id = secret_id
        member    = member
      }
    ]
  ]))
}

# Provisions empty Secret Manager containers only — secret payloads are populated out-of-band
# so sensitive values never enter Terraform state.
resource "google_secret_manager_secret" "secret" {
  for_each  = local.all_secrets
  project   = var.project_id
  secret_id = each.key

  labels              = merge(var.labels, each.value.labels)
  version_destroy_ttl = try(each.value.version_destroy_ttl, null)

  replication {
    auto {
      dynamic "customer_managed_encryption" {
        for_each = each.value.kms_key_name != null ? [each.value.kms_key_name] : []
        content {
          kms_key_name = customer_managed_encryption.value
        }
      }
    }
  }
}

resource "google_secret_manager_secret_iam_member" "accessor" {
  for_each = {
    for pair in local.secret_accessor_pairs : "${pair.secret_id}:${pair.member}" => pair
  }

  project   = var.project_id
  secret_id = google_secret_manager_secret.secret[each.value.secret_id].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value.member
}
