output "firewall_rules" {
  description = "Map of custom firewall rules created by this module."
  value       = google_compute_firewall.custom_rules
}
