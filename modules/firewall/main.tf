locals {
  health_check_ranges = [
    "130.211.0.0/22",
    "35.191.0.0/16",
    "209.85.152.0/22",
    "209.85.204.0/22"
  ]
}

# Restrict SSH ingress strictly to Google Cloud Identity-Aware Proxy (IAP)
resource "google_compute_firewall" "allow_iap_ssh" {
  name      = "${var.network_name}-allow-iap-ssh"
  project   = var.project_id
  network   = var.network_name
  direction = "INGRESS"
  priority  = 1000

  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["ssh-allow"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

# Allow Google Cloud Load Balancer and managed health-check probes
resource "google_compute_firewall" "allow_gcp_health_checks" {
  name      = "${var.network_name}-allow-gcp-health-checks"
  project   = var.project_id
  network   = var.network_name
  direction = "INGRESS"
  priority  = 1000

  source_ranges = local.health_check_ranges

  allow {
    protocol = "tcp"
  }
}

# Allow internal RFC 1918 traffic within VPC
resource "google_compute_firewall" "allow_internal" {
  name      = "${var.network_name}-allow-internal"
  project   = var.project_id
  network   = var.network_name
  direction = "INGRESS"
  priority  = 1000

  source_ranges = var.internal_ranges

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }
  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }
  allow {
    protocol = "icmp"
  }
}

# Allow internal database traffic to instances tagged 'db'
resource "google_compute_firewall" "allow_db_ingress" {
  name      = "${var.network_name}-allow-db-ingress"
  project   = var.project_id
  network   = var.network_name
  direction = "INGRESS"
  priority  = 1000

  source_ranges = var.internal_ranges
  target_tags   = ["db"]

  allow {
    protocol = "tcp"
    ports    = ["5432", "3306", "27017"]
  }
}

# Optional declarative custom firewall rules
resource "google_compute_firewall" "custom_rules" {
  for_each                = { for r in var.custom_rules : r.name => r }
  name                    = each.value.name
  description             = each.value.description
  direction               = each.value.direction
  network                 = var.network_name
  project                 = var.project_id
  source_ranges           = each.value.direction == "INGRESS" ? each.value.ranges : null
  destination_ranges      = each.value.direction == "EGRESS" ? each.value.ranges : null
  source_tags             = each.value.source_tags
  source_service_accounts = each.value.source_service_accounts
  target_tags             = each.value.target_tags
  target_service_accounts = each.value.target_service_accounts
  priority                = each.value.priority

  dynamic "allow" {
    for_each = each.value.allow
    content {
      protocol = allow.value.protocol
      ports    = allow.value.ports
    }
  }

  dynamic "deny" {
    for_each = each.value.deny
    content {
      protocol = deny.value.protocol
      ports    = deny.value.ports
    }
  }

  dynamic "log_config" {
    for_each = each.value.log_config != null ? [each.value.log_config] : []
    content {
      metadata = log_config.value.metadata
    }
  }
}
