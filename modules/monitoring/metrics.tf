# Custom Metric Descriptors Template
# Uncomment and adapt for application-specific GCP Monitoring metrics.
#
# resource "google_monitoring_metric_descriptor" "example_custom_metric" {
#   project      = var.project_id
#   description  = "Example custom metric tracking active sessions"
#   display_name = "Active Sessions"
#   type         = "custom.googleapis.com/example/active_sessions"
#   metric_kind  = "GAUGE"
#   value_type   = "INT64"
# }
