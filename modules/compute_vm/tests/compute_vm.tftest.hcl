mock_provider "google" {}

variables {
  project_id            = "example-project-id"
  name                  = "example-vm"
  machine_type          = "e2-medium"
  zone                  = "europe-west1-b"
  region                = "europe-west1"
  boot_disk_image       = "ubuntu-os-cloud/ubuntu-2204-lts"
  boot_disk_size        = 30
  subnetwork_id         = "projects/example-project-id/regions/europe-west1/subnetworks/core-subnet"
  service_account_email = "vm-workload-sa@example-project-id.iam.gserviceaccount.com"
}

run "verify_vm_hardening_defaults" {
  command = plan

  assert {
    condition     = google_compute_instance.vm[0].deletion_protection == true
    error_message = "VM deletion_protection must default to true."
  }

  assert {
    condition     = google_compute_instance.vm[0].boot_disk[0].auto_delete == false
    error_message = "VM boot_disk auto_delete must default to false."
  }

  assert {
    condition     = google_compute_instance.vm[0].metadata["enable-oslogin"] == "TRUE"
    error_message = "OS Login must default to enabled."
  }

  assert {
    condition     = google_compute_instance.vm[0].service_account[0].email == "vm-workload-sa@example-project-id.iam.gserviceaccount.com"
    error_message = "Dedicated least-privilege Service Account must always be attached."
  }

  assert {
    condition     = !contains(google_compute_instance.vm[0].service_account[0].scopes, "https://www.googleapis.com/auth/cloud-platform")
    error_message = "Default VM OAuth scopes must be least-privilege (not cloud-platform)."
  }
}

run "verify_service_account_and_snapshot_policy" {
  command = plan

  variables {
    ip_type               = "EXTERNAL_EPHEMERAL"
    service_account_email = "vm-sa@example-project-id.iam.gserviceaccount.com"
    resource_policies     = ["default-daily-snapshots"]
  }

  assert {
    condition     = google_compute_instance.vm[0].service_account[0].email == "vm-sa@example-project-id.iam.gserviceaccount.com"
    error_message = "Dedicated service account must be attached when provided."
  }

  assert {
    condition     = length(google_compute_disk_resource_policy_attachment.attachment) == 1
    error_message = "Snapshot resource policy should attach to the VM disk."
  }
}

run "reject_empty_service_account" {
  command = plan

  variables {
    service_account_email = ""
  }

  expect_failures = [
    var.service_account_email,
  ]
}

run "reject_default_compute_service_account" {
  command = plan

  variables {
    service_account_email = "123456789012-compute@developer.gserviceaccount.com"
  }

  expect_failures = [
    var.service_account_email,
  ]
}
