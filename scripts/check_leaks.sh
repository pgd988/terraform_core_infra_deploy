#!/usr/bin/env bash
# ==============================================================================
# scripts/check_leaks.sh: Template Data-Leak & Secret Prevention Guardrail
#
# Ensures this template repository stays 100% free of:
#   - Non-example *.tfvars / *.tfvars.json files
#   - Terraform state (*.tfstate*) or saved plan (*tfplan*) files
#   - Private keys, GCP Service Account JSON keys, and high-risk API tokens
#   - Real billing account IDs (anything other than 000000-000000-000000)
#   - macOS .DS_Store artifacts
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

ERRORS=0

report_error() {
  echo "[LEAK CHECK FAILED] $1" >&2
  ERRORS=$((ERRORS + 1))
}

cd "${ROOT_DIR}"

echo "================================================================================"
echo " Running Data-Leak Prevention Checks..."
echo "================================================================================"

# 1. Disallow non-example *.tfvars and *.tfvars.json files (unless explicitly opted in for a private downstream fork)
ALLOW_COMMITTED_TFVARS="${ALLOW_COMMITTED_TFVARS:-false}"
if [ "${ALLOW_COMMITTED_TFVARS}" = "true" ]; then
  echo "[INFO] ALLOW_COMMITTED_TFVARS=true: allowing committed *.tfvars (still scanning all files for secrets, keys, tokens, state, and billing IDs)."
else
  FORBIDDEN_TFVARS=$(find . \( -name ".git" -o -name ".terraform" -o -name ".terraform-plugin-cache" \) -prune -o \
    \( -name "*.tfvars" -o -name "*.tfvars.json" \) -print)
  if [ -n "${FORBIDDEN_TFVARS}" ]; then
    report_error "Found forbidden non-example tfvars file(s) (commit only *.tfvars.example, or set ALLOW_COMMITTED_TFVARS=true in a private downstream fork):"
    echo "${FORBIDDEN_TFVARS}" >&2
  fi
fi

# 2. Disallow *.tfstate*, *tfplan*, and .DS_Store files
FORBIDDEN_ARTIFACTS=$(find . \( -name ".git" -o -name ".terraform" -o -name ".terraform-plugin-cache" \) -prune -o \
  \( -name "*.tfstate" -o -name "*.tfstate.*" -o -name "*tfplan*" -o -name ".DS_Store" \) -print)
if [ -n "${FORBIDDEN_ARTIFACTS}" ]; then
  report_error "Found forbidden state, plan, or OS artifact file(s):"
  echo "${FORBIDDEN_ARTIFACTS}" >&2
fi

# 3. Scan repository files for private keys, GCP SA JSON keys, and real tokens
# Exclude this script itself and .git/.terraform caches
SCAN_FILES=$(find . \( -name ".git" -o -name ".terraform" -o -name ".terraform-plugin-cache" \) -prune -o \
  -type f ! -path "./scripts/check_leaks.sh" -print)

check_pattern() {
  local label="$1"
  local regex="$2"
  local filter_comments="${3:-false}"
  local matches
  matches=$(echo "${SCAN_FILES}" | xargs grep -nE "${regex}" 2>/dev/null || true)
  if [ "${filter_comments}" = "true" ] && [ -n "${matches}" ]; then
    matches=$(echo "${matches}" | grep -vE '^[^:]+:[0-9]+:[[:space:]]*#' || true)
  fi
  if [ -n "${matches}" ]; then
    report_error "Detected potential ${label}:"
    echo "${matches}" >&2
  fi
}

check_pattern "private key material" "BEGIN (RSA |EC |DSA |OPENSSH )?PRIVATE KEY" "true"
check_pattern "GCP service account JSON key" '"type"[[:space:]]*:[[:space:]]*"service_account"'
check_pattern "GitHub personal/OAuth/fine-grained token" "(ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{22,}"
check_pattern "GitLab token" "(glpat|glrt)-[A-Za-z0-9_-]{20,}"
check_pattern "Slack token" "xox[baprs]-[0-9A-Za-z-]{10,}"
check_pattern "Google API key" "AIza[0-9A-Za-z_-]{35}"
check_pattern "AWS access key ID" "AKIA[0-9A-Z]{16}"

# 4. Check for real GCP billing account IDs (allow only 000000-000000-000000 / XXXXXX-XXXXXX-XXXXXX)
BILLING_MATCHES=$(echo "${SCAN_FILES}" | xargs grep -nE '[0-9A-F]{6}-[0-9A-F]{6}-[0-9A-F]{6}' 2>/dev/null | grep -v '000000-000000-000000' || true)
if [ -n "${BILLING_MATCHES}" ]; then
  report_error "Detected non-placeholder GCP billing account ID pattern:"
  echo "${BILLING_MATCHES}" >&2
fi

if [ "${ERRORS}" -ne 0 ]; then
  echo "================================================================================"
  echo " Data-leak prevention check FAILED with ${ERRORS} issue(s)." >&2
  echo "================================================================================"
  exit 1
fi

echo "================================================================================"
echo " [OK] Data-leak prevention checks PASSED (0 leaks found)."
echo "================================================================================"
