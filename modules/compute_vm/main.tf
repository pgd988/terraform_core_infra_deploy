resource "google_compute_address" "static_ip_external" {
  count   = var.create_vm && var.ip_type == "EXTERNAL_STATIC" ? 1 : 0
  project = var.project_id
  name    = "${var.name}-static-ip"
  region  = var.region
}

resource "google_compute_address" "static_ip_internal" {
  count        = var.create_vm && var.ip_type == "INTERNAL_STATIC" ? 1 : 0
  project      = var.project_id
  name         = "${var.name}-static-ip"
  region       = var.region
  subnetwork   = var.subnetwork_id
  address_type = "INTERNAL"
}

resource "google_compute_instance" "vm" {
  count               = var.create_vm ? 1 : 0
  project             = var.project_id
  name                = var.name
  machine_type        = var.machine_type
  zone                = var.zone
  deletion_protection = var.deletion_protection

  tags     = var.tags
  labels   = var.labels
  metadata = merge(var.metadata, { "enable-oslogin" = var.enable_oslogin ? "TRUE" : "FALSE" })

  dynamic "confidential_instance_config" {
    for_each = var.enable_confidential_compute ? [1] : []
    content {
      enable_confidential_compute = true
    }
  }

  dynamic "scheduling" {
    for_each = var.enable_confidential_compute ? [1] : []
    content {
      on_host_maintenance = "TERMINATE"
    }
  }

  boot_disk {
    auto_delete = var.boot_disk_auto_delete
    initialize_params {
      image = var.boot_disk_image
      size  = var.boot_disk_size
      type  = var.boot_disk_type
    }
    kms_key_self_link = var.kms_key_name != "" ? var.kms_key_name : null
  }

  network_interface {
    subnetwork = var.subnetwork_id

    network_ip = var.ip_type == "INTERNAL_STATIC" ? google_compute_address.static_ip_internal[0].address : null

    dynamic "access_config" {
      for_each = contains(["EXTERNAL_STATIC", "EXTERNAL_EPHEMERAL"], var.ip_type) ? [1] : []
      content {
        nat_ip = var.ip_type == "EXTERNAL_STATIC" ? google_compute_address.static_ip_external[0].address : null
      }
    }
  }

  dynamic "service_account" {
    for_each = var.service_account_email != null && var.service_account_email != "" ? [1] : []
    content {
      email  = var.service_account_email
      scopes = var.service_account_scopes
    }
  }
}

resource "google_compute_instance_group" "unmanaged" {
  count       = var.create_vm && var.create_instance_group ? 1 : 0
  project     = var.project_id
  name        = "${var.name}-ig"
  description = "Unmanaged instance group for ${var.name}"
  zone        = var.zone

  instances = [
    google_compute_instance.vm[0].self_link
  ]

  dynamic "named_port" {
    for_each = var.instance_group_named_ports
    content {
      name = named_port.value.name
      port = named_port.value.port
    }
  }
}

resource "google_compute_disk_resource_policy_attachment" "attachment" {
  for_each = var.create_vm ? toset(var.resource_policies) : toset([])
  project  = var.project_id
  name     = each.value
  disk     = google_compute_instance.vm[0].name
  zone     = var.zone
}
