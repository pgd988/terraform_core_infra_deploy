# Bootstrap Terraform Backend Migration Template
#
# STEP 1: Keep the backend block below commented out and run `terraform init`
#         and `terraform apply` using local state to create the GCS state bucket.
# STEP 2: Uncomment the `backend "gcs"` block below.
# STEP 3: Migrate local state to GCS:
#           terraform init -migrate-state -backend-config="bucket=YOUR_STATE_BUCKET_NAME"

# terraform {
#   backend "gcs" {
#     prefix = "terraform/state/bootstrap"
#   }
# }
