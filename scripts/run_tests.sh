#!/bin/sh
# ==============================================================================
# scripts/run_tests.sh: Offline Terraform Unit & Integration Test Runner
#
# Discovers all *.tftest.hcl test files across bootstrap, modules, and deploy,
# initializes providers with -backend=false (zero GCP credentials required),
# and runs `terraform test` in each module directory.
# ==============================================================================

set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

BOLD="\033[1m"
GREEN="\033[0;32m"
RED="\033[0;31m"
CYAN="\033[0;36m"
RESET="\033[0m"

echo "================================================================================"
printf "%b\n" "${BOLD} Discovering and running all Terraform tests (*.tftest.hcl)...${RESET}"
echo "================================================================================"

cd "${ROOT_DIR}"
TEST_DIRS=$(find . \( -name ".terraform" -o -name ".git" -o -name ".terraform-plugin-cache" \) -prune -o -name "*.tftest.hcl" -print | sed -e 's|/[^/]*$||' -e 's|/tests$||' | sort -u)

if [ -z "${TEST_DIRS}" ]; then
  printf "%b\n" "${RED}${BOLD}Error: No tests (*.tftest.hcl) found in repository!${RESET}" >&2
  exit 1
fi

PASSED_COUNT=0
FAILED_COUNT=0
FAILED_DIRS=""

for dir in ${TEST_DIRS}; do
  echo ""
  echo "--------------------------------------------------------------------------------"
  printf "%b\n" "${CYAN}>>> [${dir}] Initializing and running tests...${RESET}"
  echo "--------------------------------------------------------------------------------"

  test_rc=0
  (
    cd "${ROOT_DIR}/${dir}"
    if [ -f ".terraform.lock.hcl" ]; then
      terraform init -backend=false -input=false -lockfile=readonly >/dev/null
    else
      terraform init -backend=false -input=false >/dev/null
    fi
    terraform test
  ) || test_rc=$?

  if [ "${test_rc}" -eq 0 ]; then
    printf "%b\n" "${GREEN}>>> [${dir}] PASSED${RESET}"
    PASSED_COUNT=$((PASSED_COUNT + 1))
  else
    printf "%b\n" "${RED}>>> [${dir}] FAILED (Exit Code: ${test_rc})${RESET}" >&2
    FAILED_COUNT=$((FAILED_COUNT + 1))
    FAILED_DIRS="${FAILED_DIRS} ${dir}"
  fi
done

echo ""
echo "================================================================================"
printf "%b\n" "${BOLD} TEST SUMMARY${RESET}"
echo "================================================================================"
printf "%b\n" " Passed: ${GREEN}${PASSED_COUNT}${RESET}"
printf "%b\n" " Failed: ${RED}${FAILED_COUNT}${RESET}"

if [ "${FAILED_COUNT}" -ne 0 ]; then
  echo ""
  printf "%b\n" "${RED}${BOLD}Failed directories:${RESET}" >&2
  for failed_dir in ${FAILED_DIRS}; do
    printf "%b\n" "  - ${RED}${failed_dir}${RESET}" >&2
  done
  echo "================================================================================"
  exit 1
fi

echo "================================================================================"
printf "%b\n" "${GREEN}${BOLD} ALL TESTS PASSED!${RESET}"
echo "================================================================================"
