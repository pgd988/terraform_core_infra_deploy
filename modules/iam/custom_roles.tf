# Example Custom IAM Role Template
#
# Uncomment and customize when a workload needs fine-grained permissions not covered
# by built-in predefined roles. Reference the role `.id` directly in the binding to
# enforce Terraform dependency ordering.
#
# resource "google_project_iam_custom_role" "example_custom_role" {
#   project     = var.project_id
#   role_id     = "exampleCustomRole"
#   title       = "Example Custom Role"
#   description = "Minimal custom permissions for an example workload."
#   permissions = [
#     "storage.objects.get",
#     "storage.objects.list"
#   ]
# }
#
# resource "google_project_iam_member" "example_custom_role_member" {
#   project = var.project_id
#   role    = google_project_iam_custom_role.example_custom_role.id
#   member  = "serviceAccount:example-app-sa@${var.project_id}.iam.gserviceaccount.com"
# }
