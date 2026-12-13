locals {
  common_labels = {
    managed-by = "terraform"
    config     = "platform-deploy-storage"
    project    = var.project_id
  }
}

data "terraform_remote_state" "security" {
  count   = var.enable_soc2_compliance ? 1 : 0
  backend = "gcs"
  config = {
    bucket = var.state_bucket
    prefix = "terraform/state/deploy/security"
  }
}

module "buckets" {
  source   = "../../modules/cloud_storage"
  for_each = var.buckets

  project_id               = var.project_id
  name                     = each.value.name
  location                 = coalesce(each.value.location, var.region)
  storage_class            = each.value.storage_class
  versioning               = each.value.versioning
  public_access_prevention = each.value.public_access_prevention
  force_destroy            = each.value.force_destroy
  kms_key_name             = var.enable_soc2_compliance ? try(data.terraform_remote_state.security[0].outputs.kms_key_id, null) : null
  labels                   = merge(local.common_labels, each.value.labels)
  iam_bindings             = each.value.iam_bindings
}
