resource "google_sql_database_instance" "primary" {
  name             = var.instance_name
  database_version = var.database_version
  region           = var.region
  project          = var.project_id

  encryption_key_name = var.kms_key_name

  settings {
    tier                         = var.tier
    edition                      = var.edition
    availability_type            = var.enable_ha ? "REGIONAL" : "ZONAL"
    disk_size                    = var.disk_size
    disk_type                    = var.disk_type
    disk_autoresize              = var.disk_autoresize
    enable_google_ml_integration = var.enable_google_ml_integration

    ip_configuration {
      ipv4_enabled                                  = false
      private_network                               = var.network_id
      enable_private_path_for_google_cloud_services = var.enable_private_path_for_google_cloud_services
    }

    backup_configuration {
      enabled                        = true
      start_time                     = "02:00"
      point_in_time_recovery_enabled = var.enable_pitr

      backup_retention_settings {
        retained_backups = var.backup_retention_count
        retention_unit   = "COUNT"
      }

      transaction_log_retention_days = var.enable_pitr ? var.pitr_retention_days : null
    }

    dynamic "database_flags" {
      for_each = var.database_flags
      content {
        name  = database_flags.value.name
        value = database_flags.value.value
      }
    }

    dynamic "location_preference" {
      for_each = var.zone != null ? [var.zone] : []
      content {
        zone = location_preference.value
      }
    }

    insights_config {
      query_insights_enabled  = var.enable_query_insights
      query_plans_per_minute  = var.enable_query_insights ? var.query_insights_plans_per_minute : null
      query_string_length     = var.enable_query_insights ? var.query_insights_string_length : null
      record_application_tags = var.enable_query_insights ? var.query_insights_record_application_tags : false
      record_client_address   = var.enable_query_insights ? var.query_insights_record_client_address : false
    }

    deletion_protection_enabled = var.deletion_protection
    user_labels                 = var.labels
  }

  deletion_protection = var.deletion_protection
}

resource "google_sql_database_instance" "replica" {
  count                = var.enable_replica ? 1 : 0
  name                 = "${var.instance_name}-replica"
  master_instance_name = google_sql_database_instance.primary.name
  database_version     = var.database_version
  region               = var.region
  project              = var.project_id

  encryption_key_name = var.kms_key_name

  settings {
    tier                         = var.tier
    edition                      = var.edition
    availability_type            = "ZONAL"
    disk_size                    = var.disk_size
    disk_type                    = var.disk_type
    disk_autoresize              = var.disk_autoresize
    enable_google_ml_integration = var.enable_google_ml_integration

    ip_configuration {
      ipv4_enabled                                  = false
      private_network                               = var.network_id
      enable_private_path_for_google_cloud_services = var.enable_private_path_for_google_cloud_services
    }

    dynamic "database_flags" {
      for_each = var.database_flags
      content {
        name  = database_flags.value.name
        value = database_flags.value.value
      }
    }

    dynamic "location_preference" {
      for_each = var.zone != null ? [var.zone] : []
      content {
        zone = location_preference.value
      }
    }

    insights_config {
      query_insights_enabled  = var.enable_query_insights
      query_plans_per_minute  = var.enable_query_insights ? var.query_insights_plans_per_minute : null
      query_string_length     = var.enable_query_insights ? var.query_insights_string_length : null
      record_application_tags = var.enable_query_insights ? var.query_insights_record_application_tags : false
      record_client_address   = var.enable_query_insights ? var.query_insights_record_client_address : false
    }

    deletion_protection_enabled = var.deletion_protection
    user_labels                 = var.labels
  }

  deletion_protection = var.deletion_protection
}

locals {
  cloudsql_group_role_pairs = distinct(flatten([
    var.iam_group_ro != null && var.iam_group_ro != "" ? [
      for role in var.iam_roles_ro : {
        group = var.iam_group_ro
        role  = role
      }
    ] : [],
    var.iam_group_rw != null && var.iam_group_rw != "" ? [
      for role in var.iam_roles_rw : {
        group = var.iam_group_rw
        role  = role
      }
    ] : []
  ]))
}

# Passwordless IAM Group database users
resource "google_sql_user" "iam_group_users" {
  for_each = toset([
    for g in [var.iam_group_ro, var.iam_group_rw] : g if g != null && g != ""
  ])

  project  = var.project_id
  name     = each.value
  instance = google_sql_database_instance.primary.name
  type     = "CLOUD_IAM_GROUP"
}

resource "google_project_iam_member" "cloudsql_groups" {
  for_each = {
    for item in local.cloudsql_group_role_pairs : "${item.group}:${item.role}" => item
  }

  project = var.project_id
  role    = each.value.role
  member  = "group:${each.value.group}"
}

# Passwordless IAM Service Account database users (for GKE Workload Identity workloads)
resource "google_sql_user" "iam_sa_users" {
  for_each = toset(var.iam_service_account_users)

  project  = var.project_id
  name     = trimsuffix(each.value, ".gserviceaccount.com")
  instance = google_sql_database_instance.primary.name
  type     = "CLOUD_IAM_SERVICE_ACCOUNT"
}
