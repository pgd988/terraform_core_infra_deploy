mock_provider "google" {}

variables {
  project_id                    = "example-project-id"
  region                        = "europe-west1"
  zone                          = "europe-west1-b"
  cluster_name                  = "example-cluster"
  network_id                    = "projects/example-project-id/global/networks/core-vpc"
  subnetwork_id                 = "projects/example-project-id/regions/europe-west1/subnetworks/core-subnet"
  cluster_secondary_range_name  = "gke-pods"
  services_secondary_range_name = "gke-services"
  main_domain                   = "example.com"
  node_service_account          = "gke-node-sa@example-project-id.iam.gserviceaccount.com"
}

run "verify_gke_enterprise_defaults" {
  command = plan

  assert {
    condition     = google_container_cluster.primary[0].cost_management_config[0].enabled == true
    error_message = "GKE cost allocation must be enabled by default."
  }

  assert {
    condition     = google_container_cluster.primary[0].secret_manager_config[0].enabled == true
    error_message = "Secret Manager CSI driver must be enabled by default."
  }

  assert {
    condition     = google_container_cluster.primary[0].datapath_provider == "ADVANCED_DATAPATH"
    error_message = "Dataplane V2 must be enabled."
  }

  assert {
    condition     = google_container_node_pool.default_pool[0].node_config[0].service_account == "gke-node-sa@example-project-id.iam.gserviceaccount.com"
    error_message = "Dedicated GKE node Service Account must be configured on default_pool."
  }

  assert {
    condition     = !contains(google_container_node_pool.default_pool[0].node_config[0].oauth_scopes, "https://www.googleapis.com/auth/cloud-platform")
    error_message = "Default GKE node OAuth scopes must be least-privilege (not cloud-platform)."
  }
}

run "verify_multizone_and_spot_default_pool" {
  command = plan

  variables {
    node_locations    = ["europe-west1-b", "europe-west1-c", "europe-west1-d"]
    default_pool_spot = true
    enable_apps_pool  = false
  }

  assert {
    condition     = google_container_node_pool.default_pool[0].node_config[0].spot == true
    error_message = "default_pool_spot toggle should enable Spot VMs on default-pool."
  }

  assert {
    condition     = length(google_container_node_pool.apps_pool) == 0
    error_message = "apps_pool must be skipped when enable_apps_pool is false."
  }
}

run "reject_empty_node_service_account" {
  command = plan

  variables {
    node_service_account = ""
  }

  expect_failures = [
    var.node_service_account,
  ]
}

run "reject_default_compute_node_service_account" {
  command = plan

  variables {
    node_service_account = "123456789012-compute@developer.gserviceaccount.com"
  }

  expect_failures = [
    var.node_service_account,
  ]
}
