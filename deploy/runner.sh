#!/usr/bin/env bash
# ==============================================================================
# deploy/runner.sh: Multi-State Terraform Orchestrator
#
# Provides unified sequential execution across layers 00 through 15 in
# topological dependency order:
#   ./runner.sh plan   # Runs `terraform plan` (no persistent binary tfplan files)
#   ./runner.sh apply  # Generates an ephemeral per-layer plan, applies, and deletes it
#   ./runner.sh sync   # Synchronizes deploy/common.tfvars into layer tfvars
# ==============================================================================

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEPLOY_DIR="${SCRIPT_DIR}"
ROOT_DIR="$(cd "${DEPLOY_DIR}/.." && pwd)"
COMMON_TFVARS="${DEPLOY_DIR}/common.tfvars"
RAW_PLAN_LOG="${ROOT_DIR}/raw_plan.log"

# Topological execution order across all 16 platform layers
ORDERED_MODULES=(
  "00-project-services"
  "01-network"
  "02-security"
  "03-artifact-registry"
  "04-logging"
  "05-iam"
  "06-cloud-sql"
  "07-redis"
  "08-vms"
  "09-gke"
  "10-gke-addons"
  "11-load-balancer"
  "12-firebase"
  "13-storage"
  "14-monitoring"
  "15-budget"
)

if [ -n "${TF_PLUGIN_CACHE_DIR:-}" ]; then
  mkdir -p "${TF_PLUGIN_CACHE_DIR}"
fi

BOLD="\033[1m"
GREEN="\033[0;32m"
YELLOW="\033[0;33m"
RED="\033[0;31m"
CYAN="\033[0;36m"
RESET="\033[0m"

resolve_state_bucket() {
  if [ -n "${STATE_BUCKET:-}" ]; then
    echo "${STATE_BUCKET}"
    return
  fi

  if [ -f "${COMMON_TFVARS}" ]; then
    local bucket
    bucket=$(grep -E "^[[:space:]]*state_bucket[[:space:]]*=" "${COMMON_TFVARS}" | head -n 1 | awk -F'=' '{print $2}' | sed -e 's/#.*//' | tr -d ' "[:space:]' || true)
    if [ -n "${bucket}" ]; then
      echo "${bucket}"
      return
    fi
  fi

  echo ""
}

is_module_enabled() {
  local mod_name="$1"
  local var_name=""

  case "${mod_name}" in
    00-project-services)  var_name="enable_project_services" ;;
    01-network)           var_name="enable_network" ;;
    02-security)          var_name="enable_security" ;;
    03-artifact-registry) var_name="enable_artifact_registry" ;;
    04-logging)           var_name="enable_logging" ;;
    05-iam)               var_name="enable_iam" ;;
    06-cloud-sql)         var_name="enable_cloud_sql" ;;
    07-redis)             var_name="enable_redis" ;;
    08-vms)               var_name="enable_vms" ;;
    09-gke)               var_name="enable_gke" ;;
    10-gke-addons)        var_name="enable_gke_addons" ;;
    11-load-balancer)     var_name="enable_lb" ;;
    12-firebase)          var_name="enable_firebase" ;;
    13-storage)           var_name="enable_storage" ;;
    14-monitoring)        var_name="enable_monitoring" ;;
    15-budget)            var_name="enable_budget" ;;
    *)                    return 0 ;;
  esac

  if [ -f "${COMMON_TFVARS}" ]; then
    local val
    val=$(grep -E "^[[:space:]]*${var_name}[[:space:]]*=" "${COMMON_TFVARS}" | head -n 1 | awk -F'=' '{print $2}' | sed -e 's/#.*//' | tr -d ' "[:space:]' || true)
    if [ "${val}" = "false" ]; then
      return 1
    fi
  fi

  return 0
}

sync_variables() {
  echo -e "${CYAN}>>> Synchronizing variables from deploy/common.tfvars...${RESET}"
  "${DEPLOY_DIR}/init.sh" --bootstrap-examples --sync-only
}

plan_all() {
  local bucket
  bucket="$(resolve_state_bucket)"

  if [ -z "${bucket}" ]; then
    echo -e "${RED}Error: STATE_BUCKET is not set and could not be found in ${COMMON_TFVARS}${RESET}" >&2
    exit 1
  fi

  if ! sync_variables; then
    echo -e "${RED}Error: Failed to synchronize variables from ${COMMON_TFVARS}${RESET}" >&2
    exit 1
  fi

  rm -f "${RAW_PLAN_LOG}"
  touch "${RAW_PLAN_LOG}"

  echo ""
  echo "================================================================================"
  echo -e "${BOLD} Starting Sequential Terraform Plan across ${#ORDERED_MODULES[@]} platform layers${RESET}"
  echo " State Bucket: ${bucket}"
  echo "================================================================================"

  local has_errors=0

  for mod_name in "${ORDERED_MODULES[@]}"; do
    local mod_dir="${DEPLOY_DIR}/${mod_name}"
    if [ ! -d "${mod_dir}" ] || [ ! -f "${mod_dir}/main.tf" ]; then
      continue
    fi

    local clean_name
    clean_name="$(echo "${mod_name}" | sed -e 's/^[0-9][0-9]-//')"

    if ! is_module_enabled "${mod_name}"; then
      echo -e "${YELLOW}>>> [${mod_name}] Skipping plan: disabled in common.tfvars.${RESET}"
      continue
    fi

    echo ""
    echo "================================================================================"
    echo -e "${CYAN}>>> [${mod_name}] Initializing backend (prefix: terraform/state/deploy/${clean_name})...${RESET}"
    echo "================================================================================"

    local init_code=0
    (
      cd "${mod_dir}"
      terraform init \
        -input=false \
        -lockfile=readonly \
        -backend-config="bucket=${bucket}" \
        -backend-config="prefix=terraform/state/deploy/${clean_name}" \
        -reconfigure
    ) || init_code=$?

    if [ ${init_code} -ne 0 ]; then
      echo -e "${RED}>>> [${mod_name}] terraform init FAILED (Exit Code: ${init_code})${RESET}" >&2
      has_errors=1
      continue
    fi

    echo -e "${BOLD}>>> [${mod_name}] terraform plan${RESET}"
    {
      echo "================================================================================"
      echo ">>> [${mod_name}] RAW TERRAFORM PLAN"
      echo "================================================================================"
    } >> "${RAW_PLAN_LOG}"

    # Capture subshell exit code without toggling global `set -e` (script runs with `set -uo pipefail`)
    local exit_code=0
    (
      cd "${mod_dir}"
      set -o pipefail
      # Never write persistent binary tfplan files (they embed serialized OAuth2 tokens & sensitive values)
      terraform plan -input=false -detailed-exitcode 2>&1 | tee -a "${RAW_PLAN_LOG}"
      exit "${PIPESTATUS[0]}"
    )
    exit_code=$?
    rm -f "${mod_dir}/tfplan"
    echo "" >> "${RAW_PLAN_LOG}"

    if [ ${exit_code} -eq 0 ]; then
      echo -e "${GREEN}>>> [${mod_name}] Plan complete: No changes.${RESET}"
    elif [ ${exit_code} -eq 2 ]; then
      echo -e "${YELLOW}>>> [${mod_name}] Plan complete: Changes pending.${RESET}"
    else
      echo -e "${RED}>>> [${mod_name}] Plan FAILED (Exit Code: ${exit_code})${RESET}" >&2
      has_errors=1
    fi
  done

  echo ""
  echo "================================================================================"
  if [ ${has_errors} -ne 0 ]; then
    echo -e "${RED}${BOLD} Plan FAILED: One or more layers encountered errors.${RESET}" >&2
    exit 1
  else
    echo -e "${GREEN}${BOLD} Sequential Plan completed across all enabled layers.${RESET}"
  fi
}

apply_all() {
  local bucket
  bucket="$(resolve_state_bucket)"

  if [ -z "${bucket}" ]; then
    echo -e "${RED}Error: STATE_BUCKET is not set and could not be found in ${COMMON_TFVARS}${RESET}" >&2
    exit 1
  fi

  if ! sync_variables; then
    echo -e "${RED}Error: Failed to synchronize variables from ${COMMON_TFVARS}${RESET}" >&2
    exit 1
  fi

  echo ""
  echo "================================================================================"
  echo -e "${BOLD} Starting Sequential Terraform Apply across ${#ORDERED_MODULES[@]} platform layers${RESET}"
  echo " State Bucket: ${bucket}"
  echo "================================================================================"

  local applied_count=0
  local has_errors=0

  for mod_name in "${ORDERED_MODULES[@]}"; do
    local mod_dir="${DEPLOY_DIR}/${mod_name}"
    if [ ! -d "${mod_dir}" ] || [ ! -f "${mod_dir}/main.tf" ]; then
      continue
    fi

    local clean_name
    clean_name="$(echo "${mod_name}" | sed -e 's/^[0-9][0-9]-//')"
    local plan_file="${mod_dir}/tfplan"

    if ! is_module_enabled "${mod_name}"; then
      echo -e "${YELLOW}>>> [${mod_name}] Skipping apply: disabled in common.tfvars.${RESET}"
      continue
    fi

    echo ""
    echo -e "${CYAN}>>> [${mod_name}] Initializing backend (prefix: terraform/state/deploy/${clean_name})...${RESET}"

    local init_rc=0
    (
      cd "${mod_dir}"
      terraform init \
        -input=false \
        -lockfile=readonly \
        -backend-config="bucket=${bucket}" \
        -backend-config="prefix=terraform/state/deploy/${clean_name}" \
        -reconfigure
    ) || init_rc=$?

    if [ ${init_rc} -ne 0 ]; then
      echo -e "${RED}>>> [${mod_name}] terraform init FAILED (Exit Code: ${init_rc})${RESET}" >&2
      has_errors=1
      break
    fi

    # Always generate a fresh ephemeral plan right before apply and immediately delete it
    # afterwards so binary plan files (containing OAuth2 tokens & sensitive values) never persist.
    rm -f "${plan_file}"
    echo -e "${YELLOW}>>> [${mod_name}] Generating ephemeral plan...${RESET}"
    local plan_rc=0
    (
      cd "${mod_dir}"
      terraform plan -input=false -out=tfplan
    ) || plan_rc=$?
    if [ ${plan_rc} -ne 0 ]; then
      rm -f "${plan_file}"
      echo -e "${RED}>>> [${mod_name}] terraform plan FAILED (Exit Code: ${plan_rc})${RESET}" >&2
      has_errors=1
      break
    fi

    echo -e "${BOLD}>>> [${mod_name}] terraform apply tfplan...${RESET}"

    local apply_rc=0
    (
      cd "${mod_dir}"
      terraform apply -input=false tfplan
    ) || apply_rc=$?

    rm -f "${plan_file}"

    if [ ${apply_rc} -ne 0 ]; then
      echo -e "${RED}>>> [${mod_name}] terraform apply FAILED (Exit Code: ${apply_rc})${RESET}" >&2
      has_errors=1
      break
    fi

    echo -e "${GREEN}>>> [${mod_name}] Successfully applied.${RESET}"
    applied_count=$((applied_count + 1))
  done

  echo ""
  echo "================================================================================"
  if [ ${has_errors} -ne 0 ]; then
    echo -e "${RED}${BOLD} APPLY FAILED: Pipeline stopped due to an error.${RESET}" >&2
    exit 1
  else
    echo -e "${GREEN}${BOLD} ALL ${applied_count} ENABLED LAYER(S) APPLIED SUCCESSFULLY!${RESET}"
  fi
}

case "${1:-}" in
  plan)
    plan_all
    ;;
  apply)
    apply_all
    ;;
  sync)
    if ! sync_variables; then
    echo -e "${RED}Error: Failed to synchronize variables from ${COMMON_TFVARS}${RESET}" >&2
    exit 1
  fi
    ;;
  *)
    echo "Usage: $0 {plan|apply|sync}"
    exit 1
    ;;
esac
