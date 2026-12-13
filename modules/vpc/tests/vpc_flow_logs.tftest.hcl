mock_provider "google" {}

variables {
  project_id   = "example-project-id"
  network_name = "core-vpc"
  region       = "europe-west1"
  subnets = [
    {
      subnet_name   = "core-subnet-europe-west1"
      subnet_ip     = "10.0.0.0/24"
      subnet_region = "europe-west1"
    }
  ]
}

run "verify_finops_flow_log_defaults" {
  command = plan

  variables {
    enable_flow_logs      = true
    flow_logs_filter_expr = "!inIpRange(dest_ip, '169.254.169.254/32')"
  }

  assert {
    condition     = google_compute_subnetwork.subnetwork["europe-west1/core-subnet-europe-west1"].log_config[0].aggregation_interval == "INTERVAL_5_MIN"
    error_message = "Flow Logs aggregation_interval must default to INTERVAL_5_MIN."
  }

  assert {
    condition     = google_compute_subnetwork.subnetwork["europe-west1/core-subnet-europe-west1"].log_config[0].flow_sampling == 0.1
    error_message = "Flow Logs sampling must default to 0.1 (10%)."
  }

  assert {
    condition     = google_compute_subnetwork.subnetwork["europe-west1/core-subnet-europe-west1"].log_config[0].filter_expr == "!inIpRange(dest_ip, '169.254.169.254/32')"
    error_message = "Flow Logs filter_expr must propagate when provided."
  }
}

run "verify_flow_logs_disabled_by_default" {
  command = plan

  assert {
    condition     = length(google_compute_subnetwork.subnetwork["europe-west1/core-subnet-europe-west1"].log_config) == 0
    error_message = "Flow Logs should be disabled when enable_flow_logs is false."
  }
}

run "reject_invalid_flow_sampling" {
  command = plan

  variables {
    enable_flow_logs   = true
    flow_logs_sampling = 1.5
  }

  expect_failures = [
    var.flow_logs_sampling,
  ]
}
