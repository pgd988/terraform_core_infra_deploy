# Cloud Monitoring Alert Policies Template
# Uncomment and adapt to enable baseline infrastructure alerting.
#
# resource "google_monitoring_alert_policy" "vm_cpu_alert" {
#   project      = var.project_id
#   display_name = "High CPU Utilization - VMs"
#   combiner     = "OR"
#
#   conditions {
#     display_name = "VM CPU Utilization > 80%"
#     condition_threshold {
#       filter          = "metric.type=\"compute.googleapis.com/instance/cpu/utilization\" AND resource.type=\"gce_instance\""
#       duration        = "300s"
#       comparison      = "COMPARISON_GT"
#       threshold_value = 0.8
#
#       aggregations {
#         alignment_period     = "60s"
#         per_series_aligner   = "ALIGN_MEAN"
#         cross_series_reducer = "REDUCE_NONE"
#       }
#     }
#   }
#
#   notification_channels = local.notification_channels
#
#   documentation {
#     content   = "Investigate sustained high CPU usage on the affected GCE VM."
#     mime_type = "text/markdown"
#   }
# }
