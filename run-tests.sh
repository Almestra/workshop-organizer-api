#!/usr/bin/env bash
#
# Runs the unit tests of the project and collects the JUnit XML reports in
# test-results/, whatever the project type. The same file sits, unchanged, at
# the root of both repositories:
#   - Angular (angular.json): "npm test", Karma writes its reports to reports/
#   - Spring Boot with Gradle (gradlew): "./gradlew clean test", Gradle writes
#     its reports to build/test-results/test/
#
# Exit codes: 0 = tests passed
#             1 = tests failed, or no JUnit report was produced
#             2 = unknown project type
#             3 = missing dependency

set -euo pipefail

readonly RESULTS_DIR="test-results"

log()  { echo "[run-tests] $*"; }
fail() { echo "[run-tests] error: $1" >&2; exit "$2"; }

# Work from the project root, where this script lives, wherever it is called from
cd "$(dirname "$0")"

# ---- 1. Detect the project type ---------------------------------------------
if [[ -f angular.json ]]; then
  project_type="angular"
  reports_dir="reports"
elif [[ -f gradlew ]]; then
  project_type="gradle"
  reports_dir="build/test-results/test"
else
  fail "unknown project type: no angular.json nor gradlew in $(pwd)" 2
fi
log "project type: ${project_type}"

# ---- 2. Check the dependencies ----------------------------------------------
case "${project_type}" in
  angular)
    command -v npm > /dev/null || fail "npm not found" 3
    if [[ ! -d node_modules ]]; then
      log "no node_modules: installing the dependencies with npm ci"
      npm ci || fail "npm ci failed" 3
    fi
    ;;
  gradle)
    # The wrapper downloads Gradle and the libraries itself, but needs a JDK
    if [[ -z "${JAVA_HOME:-}" ]] && ! command -v java > /dev/null; then
      fail "no JDK found: set JAVA_HOME or put java on the PATH" 3
    fi
    ;;
esac

# ---- 3. Clean the artefacts of previous runs --------------------------------
# (for Gradle, the clean task of the test command empties build/ as well)
rm -rf "${RESULTS_DIR}" "${reports_dir}"
mkdir -p "${RESULTS_DIR}"

# ---- 4. The test commands documented in the READMEs -------------------------
run_tests() {
  case "${project_type}" in
    angular) npm test ;;
    gradle)  ./gradlew clean test ;;
  esac
}

# ---- 5. Run the tests, collect the reports, exit with the right code --------
status=0
run_tests || status=1

if compgen -G "${reports_dir}/*.xml" > /dev/null; then
  cp "${reports_dir}"/*.xml "${RESULTS_DIR}/"
  log "JUnit reports copied to ${RESULTS_DIR}/"
else
  fail "no JUnit XML report produced in ${reports_dir}" 1
fi

exit "${status}"
