# `./deploy` — Multi-State Deployment Layers

Each numbered directory under `./deploy/` is an **independent Terraform root configuration** with its own remote GCS state file (`terraform/state/deploy/<layer-name>`).

Instead of declaring raw GCP resources directly, each `./deploy/<NN-layer>/main.tf` **instantiates reusable modules from `../../modules/`** and wires cross-layer dependencies via `data "terraform_remote_state"`.

---

## How Configuration Flows Into `./deploy/`

1. **`deploy/common.tfvars`** *(copied from `common.tfvars.example`, gitignored)* holds environment-wide values (`project_id`, `region`, `zone`, `state_bucket`, `main_domain`, `enable_soc2_compliance`) and top-level layer toggles (`enable_network`, `enable_gke`, `enable_cloud_sql`, etc.).
2. **`deploy/<NN-layer>/terraform.tfvars`** *(copied from each layer's `terraform.tfvars.example`, gitignored)* holds layer-specific settings and sub-feature flags (such as `enable_argocd`, `enable_kyverno`, `enable_otel_collector`, `enable_helm` inside `10-gke-addons`).
3. **`./deploy/init.sh`** copies shared keys from `common.tfvars` into every matching key in `deploy/*/terraform.tfvars` and runs `terraform init -lockfile=readonly` with the layer's dynamic GCS state prefix (automatic `-upgrade` is blocked; provider upgrades must be performed intentionally via `terraform init -upgrade && terraform providers lock -platform=linux_amd64 -platform=darwin_arm64 -platform=darwin_amd64` and committed via PR).

```text
deploy/common.tfvars
    │
    ├── (synced by init.sh) ──► deploy/01-network/terraform.tfvars ──────► modules/vpc + modules/firewall
    ├── (synced by init.sh) ──► deploy/02-security/terraform.tfvars ─────► modules/kms + modules/secret_manager + ...
    ├── (synced by init.sh) ──► deploy/09-gke/terraform.tfvars ──────────► modules/gke/cluster (GCP provider only)
    ├── (synced by init.sh) ──► deploy/10-gke-addons/terraform.tfvars ───► modules/gke/{internals,helm,kyverno}
    └── (synced by init.sh) ──► deploy/11-load-balancer/terraform.tfvars ► modules/load_balancer
```

---

## Common Workflows

### 1. First-Time Setup from Templates
```bash
cd deploy
cp common.tfvars.example common.tfvars
# Edit common.tfvars with your GCP project_id, state_bucket, region, zone, and enabled layers

# Generate all gitignored layer terraform.tfvars from *.tfvars.example, sync common.tfvars, and init backends:
./init.sh --bootstrap-examples
```

### 2. Enabling a Layer and Its Sub-Features (Example: GKE + ArgoCD + Kyverno + OTel + NGINX)
1. Enable the layers in `deploy/common.tfvars`:
   ```hcl
   enable_gke        = true
   enable_gke_addons = true
   enable_lb         = true
   ```
2. Apply the GKE cluster & node pools first in `deploy/09-gke/` (uses only the GCP provider):
   ```bash
   cd deploy/09-gke
   ../init.sh
   terraform plan
   terraform apply
   ```
3. Toggle the in-cluster add-ons in `deploy/10-gke-addons/terraform.tfvars`:
   ```hcl
   enable_gke_addons     = true
   enable_gke_internals  = true
   enable_helm           = true   # Installs default-ingress-nginx & cluster-infra-mgmt
   enable_argocd         = true   # Installs pinned ArgoCD & Argo Rollouts
   enable_kyverno        = true   # Installs pinned Kyverno + PSS policies (Audit default)
   enable_otel_collector = true   # Installs pinned OpenTelemetry Collector -> Cloud Trace
   ```
4. Apply the in-cluster add-ons in `deploy/10-gke-addons/` (reads cluster endpoint & CA from `09-gke` remote state):
   ```bash
   cd ../10-gke-addons
   ../init.sh
   terraform plan
   terraform apply
   ```
5. *(Two-step zero-state-secret ArgoCD bootstrap)*: `10-gke-addons` installs pinned **External Secrets Operator (`2.14.0`)** and creates only empty Secret Manager containers (`argocd-git-ssh-key`, and optionally `argocd-oauth-client-secret`) plus the Workload Identity binding (`argocd/argocd-external-secrets` → `argocd-secrets-sa`). Add secret versions out-of-band in GCP Secret Manager, set `argocd_ssh_key_ready = true` (and `argocd_oauth_ready = true` if using SSO) in `deploy/10-gke-addons/terraform.tfvars`, and re-apply `10-gke-addons` to reconcile the native `argocd-repo-creds` and `argocd-oauth-secret` Kubernetes Secrets directly via ESO (`external-secrets.io/v1`, zero plaintext credentials in Terraform state).
6. Expose NGINX and ArgoCD via the Global HTTPS Load Balancer in `deploy/11-load-balancer/`:
   ```bash
   cd ../11-load-balancer
   ../init.sh
   terraform plan
   terraform apply
   ```

### 3. Running All Enabled Layers Sequentially
```bash
cd deploy
./runner.sh sync    # Sync common.tfvars -> all layer terraform.tfvars
./runner.sh plan    # Plan enabled layers 00..15 in topological order (writes raw_plan.log only; no binary tfplan files)
./runner.sh apply   # Syncs vars, generates an ephemeral plan per layer, applies it, and immediately deletes tfplan
```

### 4. Working on a Single Layer Only
```bash
cd deploy/06-cloud-sql
../init.sh          # Syncs common.tfvars and initializes terraform/state/deploy/cloud-sql
terraform plan
terraform apply
```

---

## Cross-Layer Remote State Dependencies

Layers automatically resolve upstream outputs using `data "terraform_remote_state"` against `var.state_bucket`:

- `03-artifact-registry` → reads `kms_key_id` from `02-security` *(when `enable_soc2_compliance = true`)*
- `06-cloud-sql` → reads `network_id` from `01-network`, `kms_key_id` from `02-security`
- `07-redis` → reads `network_id` from `01-network`
- `08-vms` → reads `subnets` from `01-network`, `kms_key_id` from `02-security`, `vm-workload-sa` from `05-iam`
- `09-gke` → reads `network_id` / `subnets` from `01-network`, `kms_key_id` from `02-security`, `gke-node-sa` from `05-iam`
- `10-gke-addons` → reads `gke_cluster_endpoint`, `gke_cluster_ca_certificate`, `node_locations`, and `gke_default_pool_env_label` from `09-gke`
- `11-load-balancer` → reads `rmq_instance_group_id` from `08-vms` *(when `enable_rmq_vm = true`)*
- `13-storage` → reads `kms_key_id` from `02-security` *(when `enable_soc2_compliance = true`)*
- `15-budget` → reads `notification_channel_ids` from `14-monitoring` *(when `use_monitoring_notification_channels = true`)*

Because of these dependencies, always apply upstream layers before downstream layers (which `deploy/runner.sh` enforces automatically from `00` to `15`).
