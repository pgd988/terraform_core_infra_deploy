#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# deploy/init.sh: Central Backend & Variables Initialization
#
# 1. Optionally copies missing deploy/<layer>/terraform.tfvars.example files to
#    terraform.tfvars (--bootstrap-examples).
# 2. Reads deploy/common.tfvars and synchronizes matching variables into every
#    layer's terraform.tfvars (project_id, region, zone, state_bucket, etc.).
# 3. Initializes the Terraform GCS backend with dynamic prefix:
#    terraform/state/deploy/<layer_name>
#
# Usage:
#   ./init.sh                         # Sync all tfvars & init all layers
#   ./init.sh --bootstrap-examples    # Also copy *.tfvars.example -> terraform.tfvars
#   ./init.sh --sync-only             # Sync tfvars without running terraform init
#   ../init.sh                        # Run from inside a single layer directory
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEPLOY_DIR="${SCRIPT_DIR}"
COMMON_TFVARS="${DEPLOY_DIR}/common.tfvars"

SYNC_ONLY=false
BOOTSTRAP_EXAMPLES=false
TERRAFORM_ARGS=()

for arg in "$@"; do
  case "$arg" in
    --sync-only|-s)
      SYNC_ONLY=true
      ;;
    --bootstrap-examples|-b)
      BOOTSTRAP_EXAMPLES=true
      ;;
    -upgrade|--upgrade)
      echo "Error: Automatic provider upgrades (-upgrade) are blocked by deploy/init.sh." >&2
      echo "To upgrade providers deliberately, run inside the target layer:" >&2
      echo "  terraform init -upgrade && terraform providers lock -platform=linux_amd64 -platform=darwin_arm64 -platform=darwin_amd64" >&2
      echo "Then review and commit the updated .terraform.lock.hcl via Pull Request." >&2
      exit 1
      ;;
    *)
      TERRAFORM_ARGS+=("$arg")
      ;;
  esac
done

if [ ! -f "${COMMON_TFVARS}" ]; then
  echo "Error: Common variables file not found at ${COMMON_TFVARS}" >&2
  echo "Copy the template first: cp ${DEPLOY_DIR}/common.tfvars.example ${COMMON_TFVARS}" >&2
  exit 1
fi

if [ "${BOOTSTRAP_EXAMPLES}" = true ]; then
  for mod_dir in "${DEPLOY_DIR}"/[0-9][0-9]-*; do
    if [ -d "${mod_dir}" ] && [ -f "${mod_dir}/terraform.tfvars.example" ] && [ ! -f "${mod_dir}/terraform.tfvars" ]; then
      cp "${mod_dir}/terraform.tfvars.example" "${mod_dir}/terraform.tfvars"
      echo "  [CREATED] $(basename "${mod_dir}")/terraform.tfvars from example"
    fi
  done
fi

STATE_BUCKET="${STATE_BUCKET:-$(grep -E "^[[:space:]]*state_bucket[[:space:]]*=" "${COMMON_TFVARS}" | head -n 1 | awk -F'=' '{print $2}' | sed -e 's/#.*//' | tr -d ' "[:space:]')}"

if [ -z "${STATE_BUCKET}" ]; then
  echo "Error: 'state_bucket' is not defined in ${COMMON_TFVARS} or STATE_BUCKET env var" >&2
  exit 1
fi

echo "=============================================================================="
echo " Syncing variables from deploy/common.tfvars into layer terraform.tfvars..."
echo " State Bucket: ${STATE_BUCKET}"
echo "=============================================================================="

python3 - "${DEPLOY_DIR}" "${COMMON_TFVARS}" <<'PYEOF'
import glob
import os
import re
import sys

deploy_dir = sys.argv[1]
common_tfvars_path = sys.argv[2]

common_vars = {}
with open(common_tfvars_path, "r", encoding="utf-8") as f:
    for line in f:
        line_clean = line.strip()
        if not line_clean or line_clean.startswith("#"):
            continue
        m = re.match(r"^([a-zA-Z0-9_]+)\s*=\s*(.+)$", line_clean)
        if m:
            key = m.group(1).strip()
            val = m.group(2).strip()
            if "#" in val and not (val.startswith('"') and val.endswith('"')):
                val = val.split("#")[0].strip()
            common_vars[key] = val

module_dirs = sorted(
    d for d in glob.glob(os.path.join(deploy_dir, "[0-9][0-9]-*"))
    if os.path.isdir(d)
)

updated_total = 0
pattern = re.compile(r"^([ \t]*)([a-zA-Z0-9_]+)([ \t]*=[ \t]*)([^#\n]+)(.*)$")

for mod_path in module_dirs:
    mod_name = os.path.basename(mod_path)
    tfvars_path = os.path.join(mod_path, "terraform.tfvars")
    if not os.path.exists(tfvars_path):
        continue

    with open(tfvars_path, "r", encoding="utf-8") as f:
        lines = f.readlines()

    new_lines = []
    mod_updates = []
    for line in lines:
        m = pattern.match(line)
        if m:
            indent, key, eq, old_val, comment = m.groups()
            old_val = old_val.strip()
            if key in common_vars and common_vars[key] != old_val:
                new_lines.append(f"{indent}{key}{eq}{common_vars[key]}{comment}\n")
                mod_updates.append(key)
                continue
        new_lines.append(line)

    if mod_updates:
        with open(tfvars_path, "w", encoding="utf-8") as f:
            f.writelines(new_lines)
        print(f"  [UPDATED] {mod_name}/terraform.tfvars -> {', '.join(mod_updates)}")
        updated_total += len(mod_updates)

if updated_total == 0:
    print("  [OK] All layer terraform.tfvars files are already synchronized with common.tfvars.")
else:
    print(f"  [OK] Synchronized {updated_total} variable(s) across layers.")
PYEOF

if [ "${SYNC_ONLY}" = true ]; then
  echo "Sync complete (--sync-only specified; skipping terraform init)."
  exit 0
fi

CURRENT_DIR="$(basename "$PWD")"

if [ -f "main.tf" ] && [ -f "providers.tf" ]; then
  clean_current="$(echo "${CURRENT_DIR}" | sed -e 's/^[0-9][0-9]-//')"
  echo ""
  echo "=============================================================================="
  echo " Initializing single layer: ${CURRENT_DIR} (prefix: terraform/state/deploy/${clean_current})"
  echo "=============================================================================="
  terraform init \
    -lockfile=readonly \
    -backend-config="bucket=${STATE_BUCKET}" \
    -backend-config="prefix=terraform/state/deploy/${clean_current}" \
    -reconfigure \
    "${TERRAFORM_ARGS[@]}"
else
  echo ""
  echo "=============================================================================="
  echo " Initializing Terraform backends for all deploy layers..."
  echo "=============================================================================="
  for mod_dir in "${DEPLOY_DIR}"/[0-9][0-9]-*; do
    if [ -d "${mod_dir}" ] && [ -f "${mod_dir}/main.tf" ]; then
      mod_name="$(basename "${mod_dir}")"
      clean_name="$(echo "${mod_name}" | sed -e 's/^[0-9][0-9]-//')"
      echo ""
      echo ">>> Initializing backend for ${mod_name} (prefix: terraform/state/deploy/${clean_name})..."
      (
        cd "${mod_dir}"
        terraform init \
          -lockfile=readonly \
          -backend-config="bucket=${STATE_BUCKET}" \
          -backend-config="prefix=terraform/state/deploy/${clean_name}" \
          -reconfigure \
          "${TERRAFORM_ARGS[@]}"
      )
    fi
  done
  echo ""
  echo "=============================================================================="
  echo " All layers initialized successfully."
  echo "=============================================================================="
fi
