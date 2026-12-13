# SRE Services & SLOs Template
# Uncomment and customize for service-level availability/latency objectives.
#
# resource "google_monitoring_custom_service" "example_service" {
#   project      = var.project_id
#   service_id   = "example-app-service"
#   display_name = "Example Application Service"
# }
#
# resource "google_monitoring_slo" "example_availability_slo" {
#   project             = var.project_id
#   service             = google_monitoring_custom_service.example_service.service_id
#   slo_id              = "example-app-availability"
#   display_name        = "99.9% Availability - Rolling 28 Days"
#   goal                = 0.999
#   rolling_period_days = 28
#
#   basic_sli {
#     availability {}
#   }
# }
