# Cloud Monitoring Dashboards Template
# Uncomment and customize to provision declarative JSON dashboards.
#
# resource "google_monitoring_dashboard" "infrastructure_overview" {
#   project        = var.project_id
#   dashboard_json = jsonencode({
#     displayName = "Infrastructure Overview (Template)"
#     gridLayout = {
#       columns = 2
#       widgets = [
#         {
#           title = "GCE CPU Utilization"
#           xyChart = {
#             dataSets = [{
#               timeSeriesQuery = {
#                 timeSeriesFilter = {
#                   filter = "metric.type=\"compute.googleapis.com/instance/cpu/utilization\" resource.type=\"gce_instance\""
#                   aggregation = {
#                     perSeriesAligner = "ALIGN_MEAN"
#                   }
#                 }
#               }
#             }]
#           }
#         }
#       ]
#     }
#   })
# }
