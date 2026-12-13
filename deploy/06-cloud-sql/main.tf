locals {
  common_labels = {
    managed-by = "terraform"
    config     = "platform-deploy-cloud-sql"
    project    = var.project_id
  }

  network_id = try(data.terraform_remote_state.network.outputs.network_id, "projects/${var.project_id}/global/networks/core-vpc")
}

data "terraform_remote_state" "network" {
  backend = "gcs"
  config = {
    bucket = var.state_bucket
    prefix = "terraform/state/deploy/network"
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

module "postgres" {
  source = "../../modules/cloud_sql_postgresql"
  count  = var.enable_postgres ? 1 : 0

  project_id                             = var.project_id
  region                                 = var.region
  zone                                   = var.zone
  instance_name                          = var.instance_name
  database_version                       = var.database_version
  tier                                   = var.tier
  edition                                = var.edition
  disk_size                              = var.disk_size
  network_id                             = local.network_id
  enable_ha                              = var.enable_ha
  enable_replica                         = var.enable_replica
  enable_pitr                            = var.enable_pitr
  backup_retention_count                 = var.backup_retention_count
  pitr_retention_days                    = var.pitr_retention_days
  deletion_protection                    = var.deletion_protection
  enable_query_insights                  = var.enable_query_insights
  query_insights_plans_per_minute        = var.query_insights_plans_per_minute
  query_insights_string_length           = var.query_insights_string_length
  query_insights_record_application_tags = var.query_insights_record_application_tags
  query_insights_record_client_address   = var.query_insights_record_client_address
  database_flags                         = var.database_flags
  kms_key_name                           = var.enable_soc2_compliance ? try(data.terraform_remote_state.security[0].outputs.kms_key_id, null) : null
  iam_group_ro                           = var.iam_group_ro
  iam_group_rw                           = var.iam_group_rw
  iam_service_account_users              = var.iam_service_account_users
  labels                                 = local.common_labels
}
