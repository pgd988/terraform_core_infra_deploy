resource "google_container_cluster" "primary" {
  count               = var.create_cluster ? 1 : 0
  project             = var.project_id
  name                = var.cluster_name
  location            = var.zone
  deletion_protection = var.deletion_protection

  remove_default_node_pool = true
  initial_node_count       = 1

  network    = var.network_id
  subnetwork = var.subnetwork_id

  ip_allocation_policy {
    cluster_secondary_range_name  = var.cluster_secondary_range_name
    services_secondary_range_name = var.services_secondary_range_name
  }

  resource_labels = var.resource_labels

  dynamic "database_encryption" {
    for_each = var.kms_key_name != "" ? [1] : []
    content {
      state    = "ENCRYPTED"
      key_name = var.kms_key_name
    }
  }

  dynamic "confidential_nodes" {
    for_each = var.enable_confidential_nodes ? [1] : []
    content {
      enabled = true
    }
  }

  node_config {
    service_account = var.node_service_account != "" ? var.node_service_account : null
    machine_type    = var.enable_confidential_nodes ? "n2d-standard-2" : var.default_pool_machine_type
    disk_size_gb    = var.default_pool_disk_size
    tags            = ["gke-node"]
    resource_labels = var.resource_labels
  }

  lifecycle {
    ignore_changes = [
      node_config,
    ]
  }

  dynamic "authenticator_groups_config" {
    for_each = var.enable_google_groups_for_rbac && var.main_domain != "" ? [1] : []
    content {
      security_group = "gke-security-groups@${var.main_domain}"
    }
  }

  dynamic "workload_identity_config" {
    for_each = var.enable_workload_identity ? [1] : []
    content {
      workload_pool = "${var.project_id}.svc.id.goog"
    }
  }

  dynamic "secret_manager_config" {
    for_each = var.enable_secret_manager_csi ? [1] : []
    content {
      enabled = true

      dynamic "rotation_config" {
        for_each = var.enable_secret_manager_rotation ? [1] : []
        content {
          enabled           = true
          rotation_interval = var.secret_manager_rotation_interval
        }
      }
    }
  }

  dynamic "control_plane_endpoints_config" {
    for_each = var.enable_dns_control_plane ? [1] : []
    content {
      dns_endpoint_config {
        allow_external_traffic    = var.dns_endpoint_allow_external_traffic
        enable_k8s_tokens_via_dns = var.enable_k8s_tokens_via_dns
      }
    }
  }

  datapath_provider = "ADVANCED_DATAPATH"

  monitoring_config {
    advanced_datapath_observability_config {
      enable_metrics = true
      enable_relay   = true
    }
  }

  cost_management_config {
    enabled = var.enable_cost_allocation
  }
}

resource "google_container_node_pool" "default_pool" {
  count          = var.create_cluster ? 1 : 0
  project        = var.project_id
  name           = "default-pool"
  location       = var.zone
  node_locations = length(var.node_locations) > 0 ? var.node_locations : null
  cluster        = google_container_cluster.primary[0].name

  autoscaling {
    min_node_count       = length(var.node_locations) > 0 ? null : var.default_pool_min_count
    max_node_count       = length(var.node_locations) > 0 ? null : var.default_pool_max_count
    total_min_node_count = length(var.node_locations) > 0 ? var.default_pool_min_count : null
    total_max_node_count = length(var.node_locations) > 0 ? var.default_pool_max_count : null
    location_policy      = var.default_pool_location_policy
  }

  node_config {
    service_account   = var.node_service_account != "" ? var.node_service_account : null
    spot              = var.default_pool_spot
    machine_type      = var.default_pool_machine_type
    disk_size_gb      = var.default_pool_disk_size
    boot_disk_kms_key = var.kms_key_name != "" ? var.kms_key_name : null

    labels = {
      env = var.default_pool_env_label
    }

    resource_labels = var.resource_labels
    oauth_scopes    = var.node_oauth_scopes
    tags            = ["gke-node"]

    dynamic "confidential_nodes" {
      for_each = var.enable_confidential_nodes ? [1] : []
      content {
        enabled = true
      }
    }

    dynamic "workload_metadata_config" {
      for_each = var.enable_workload_identity ? [1] : []
      content {
        mode = "GKE_METADATA"
      }
    }
  }

  lifecycle {
    ignore_changes = [
      node_config[0].resource_labels,
    ]
  }
}

resource "google_container_node_pool" "apps_pool" {
  count          = var.create_cluster && var.enable_apps_pool ? 1 : 0
  project        = var.project_id
  name           = "apps-pool"
  location       = var.zone
  node_locations = length(var.node_locations) > 0 ? var.node_locations : null
  cluster        = google_container_cluster.primary[0].name

  autoscaling {
    min_node_count       = length(var.node_locations) > 0 ? null : var.apps_pool_min_count
    max_node_count       = length(var.node_locations) > 0 ? null : var.apps_pool_max_count
    total_min_node_count = length(var.node_locations) > 0 ? var.apps_pool_min_count : null
    total_max_node_count = length(var.node_locations) > 0 ? var.apps_pool_max_count : null
    location_policy      = var.apps_pool_location_policy
  }

  node_config {
    service_account   = var.node_service_account != "" ? var.node_service_account : null
    spot              = true
    machine_type      = var.apps_pool_machine_type
    disk_size_gb      = var.apps_pool_disk_size
    boot_disk_kms_key = var.kms_key_name != "" ? var.kms_key_name : null

    labels = {
      env = var.apps_pool_env_label
    }

    resource_labels = var.resource_labels
    oauth_scopes    = var.node_oauth_scopes
    tags            = ["gke-node", "app"]

    dynamic "confidential_nodes" {
      for_each = var.enable_confidential_nodes ? [1] : []
      content {
        enabled = true
      }
    }

    dynamic "workload_metadata_config" {
      for_each = var.enable_workload_identity ? [1] : []
      content {
        mode = "GKE_METADATA"
      }
    }
  }

  lifecycle {
    ignore_changes = [
      node_config[0].resource_labels,
    ]
  }
}
