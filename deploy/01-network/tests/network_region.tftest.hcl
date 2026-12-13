mock_provider "google" {}

variables {
  project_id = "example-project-id"
  region     = "us-central1"
}

run "verify_dynamic_region_derived_subnet" {
  command = plan

  assert {
    condition     = contains(keys(module.vpc.subnets), "us-central1/core-subnet-us-central1")
    error_message = "Default primary subnet must be derived dynamically from var.region (us-central1/core-subnet-us-central1)."
  }

  assert {
    condition     = !contains(keys(module.vpc.subnets), "europe-west1/core-subnet-europe-west1")
    error_message = "Default subnet must not stay hardcoded to europe-west1 when var.region changes."
  }
}

run "verify_dynamic_region_derived_sandbox_subnet" {
  command = plan

  variables {
    enable_sandbox_vpc = true
  }

  assert {
    condition     = contains(keys(module.sandbox_vpc[0].subnets), "us-central1/sandbox-subnet-us-central1")
    error_message = "Default sandbox subnet must be derived dynamically from var.region."
  }
}
