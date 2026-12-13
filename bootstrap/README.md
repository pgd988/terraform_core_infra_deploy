# Day-0 Bootstrap: Remote State & GitHub Actions Workload Identity Federation

This configuration solves the Terraform remote-state chicken-and-egg problem and sets up **keyless** authentication for GitHub Actions via GCP Workload Identity Federation (WIF).

## What It Creates

- **GCS Remote State Bucket**: Uniform bucket-level access, enforced public access prevention, object versioning (retains last 10 archived versions), 7-day soft delete, and `prevent_destroy = true`.
- **Two-Tier IAM Service Accounts**:
  - `github-actions-tf`: Assumed directly by GitHub Actions OIDC (strictly scoped to `github_infra_repo`). Holds remote state bucket access and `roles/iam.serviceAccountTokenCreator` on `terraform-admin`.
  - `terraform-admin`: Impersonated during Terraform runs (`GOOGLE_IMPERSONATE_SERVICE_ACCOUNT`) to provision project infrastructure.
- **Application CI/CD Service Accounts**:
  - `github-ar-builder`: Pushes Docker images to Artifact Registry and reads vulnerability scan results.
  - `github-firebase-deploy` *(optional)*: Manages Firebase App Distribution and Test Lab.

## Bootstrapping Workflow

1. Copy the example variables file and fill in your GCP project and GitHub org/repo values:
   ```bash
   cd bootstrap
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Ensure the `backend "gcs"` block in `backend.tf` is commented out, then apply with local state (enforcing the committed `.terraform.lock.hcl` with `-lockfile=readonly` and no automatic upgrades):
   ```bash
   terraform init -lockfile=readonly
   terraform apply
   ```
3. Record the Terraform outputs and configure them as **GitHub Repository / Environment Variables** (no static JSON keys needed):
   - `GCP_WIF_PROVIDER` ← `workload_identity_provider`
   - `GITHUB_ACTIONS_WIF_SA` ← `github_actions_tf_sa_email`
   - `TERRAFORM_ADMIN_SA` ← `terraform_admin_sa_email`
   - `TF_STATE_BUCKET` ← `state_bucket_name`
4. Uncomment `backend "gcs"` in `backend.tf` and migrate local state into GCS:
   ```bash
   terraform init -lockfile=readonly -migrate-state -backend-config="bucket=YOUR_STATE_BUCKET_NAME"
   ```
