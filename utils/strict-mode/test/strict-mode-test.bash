#!/usr/bin/env -S bash

# ==========================================
# Strict Mode Testavimo Skriptas (strict-mode-test.bash)
# Strict Mode Test Script (strict-mode-test.bash)
# ==========================================

case "$0" in
  (*/*) PROJECT_TEST_DIR="$(cd -P -- "${0%/*}" && pwd -P)" ;;
  (*)   PROJECT_TEST_DIR="$(pwd -P)" ;;
esac
PROJECT_LIB_DIR="$(cd -P -- "${PROJECT_TEST_DIR}/../lib" && pwd -P)"

. "${APPS_LIB}/sh-init.sh"

FAILED=0
PASSED=0

# Pagalbinė funkcija sėkmingoms komandoms tikrinti (su ankstyvuoju grįžimu ir atidėta išvestimi)
# Helper function to verify successful commands (with early return and deferred output)
assert_success() {
  local test_name="$1"
  local test_cmd="$2"
  local output=""
  local exit_code=0

  output="$(
    . "${PROJECT_LIB_DIR}/strict-mode.bash"
    eval "${test_cmd}" 2>&1
  )"
  exit_code=$?

  if [ "${exit_code}" -ne 0 ]; then
    echo "  [FAIL] ${test_name}"
    if [ -n "${output}" ]; then
      echo "    $(lang_msg "lt_LT=Išvestis" "*=Output"): ${output}"
    fi
    FAILED=$((FAILED + 1))
    return 1
  fi

  echo "  [OK] ${test_name}"
  if [ -n "${output}" ]; then
    echo "    $(lang_msg "lt_LT=Išvestis" "*=Output"): ${output}"
  fi
  PASSED=$((PASSED + 1))
}

# Pagalbinė funkcija nesėkmėms / klaidoms tikrinti (su ankstyvuoju grįžimu ir atidėta išvestimi)
# Helper function to verify failures / errors (with early return and deferred output)
assert_failure() {
  local test_name="$1"
  local test_cmd="$2"
  local output=""
  local exit_code=0

  output="$(
    . "${PROJECT_LIB_DIR}/strict-mode.bash"
    eval "${test_cmd}" 2>&1
  )"
  exit_code=$?

  if [ "${exit_code}" -eq 0 ]; then
    echo "  [FAIL] ${test_name} ($(lang_msg "lt_LT=tikėtasi klaidos, bet jos nebuvo" "*=expected error, but none occurred"))"
    if [ -n "${output}" ]; then
      echo "    $(lang_msg "lt_LT=Išvestis" "*=Output"): ${output}"
    fi
    FAILED=$((FAILED + 1))
    return 1
  fi

  echo "  [OK] ${test_name} ($(lang_msg "lt_LT=sėkmingai sugauta klaida" "*=error caught successfully"))"
  if [ -n "${output}" ]; then
    echo "    $(lang_msg "lt_LT=Išvestis" "*=Output"): ${output}"
  fi
  PASSED=$((PASSED + 1))
}

# Spausdinama testų pradžios antraštė
# Print the test suite start header
echo ""
echo "=========================================="
echo " $(lang_msg "lt_LT=Pradedami Bash Strict Mode testai" "*=Starting Bash Strict Mode tests")"
echo "=========================================="
echo ""

# 1. Testuojama -u (nounset) nuostata
# 1. Test the -u (nounset) option
message=$(lang_msg "lt_LT=Nenustatyto kintamojo tikrinimas (-u)" "*=Unset variable check (-u)")
assert_failure "1. ${message}" \
  'echo "${NEEGZISTUOJANTIS_KINTAMASIS}"; lang_msg "lt_LT=Ši eilutė turėjo būti nepasiekiama" "*=This line was supposed to be unreachable."'

# 2. Testuojama -e (errexit) nuostata
# 2. Test the -e (errexit) option
message="$(lang_msg "lt_LT=Automatinis išėjimas esant klaidai (-e)" "*=Automatic exit on error (-e)")"
assert_failure "2. ${message}" 'reached=0; false; reached=1; [ "${reached}" -eq 0 ]'

# 3. Testuojama pipefail nuostata
# 3. Test the pipefail option
message="$(lang_msg "lt_LT=Konvejerio klaidų plitimas (pipefail)" "*=Pipeline error propagation (pipefail)")"
assert_failure "3. ${message}" 'false | true'

# 4. Testuojama extglob nuostata
# 4. Test the extglob option
message="$(lang_msg "lt_LT=Išplėstinių glob šablonų palaikymas (extglob)" "*=Extended glob pattern support (extglob)")"
assert_success "4. ${message}" 'test_str="b"; [[ "${test_str}" == @(a|b|c) ]]'

# 5. Testuojama inherit_errexit nuostata
# 5. Test the inherit_errexit option
message="$(lang_msg "lt_LT=Išėjimas įvykus klaidai subshell'e. Nenustatyto kintamojo tikrinimas (-u)" "*=Exit on error in subshell. Unset variable check (-u)")"
assert_failure "5. ${message}" '(echo "${NEEGZISTUOJANTIS_KINTAMASIS}"; echo "Ši eilutė turėjo būti nepasiekiama")'

# 6. Testuojama IFS=$'\n\t' (tarpas neskaido į atskirus elementus)
# 6. Test IFS=$'\n\t' (space does not split into separate elements)
message="$(lang_msg "lt_LT=IFS tikrinimas: reikšmė su tarpu lieka vienu elementu" "*=IFS check: value with space stays one element")"
assert_success "6. ${message}" 'val="vienas du"; set -- ${val}; [ "$#" -eq 1 ] && [ "$1" = "vienas du" ]'

# 7. Testuojama IFS=$'\n\t' (tabuliacija vis dar skaido elementus)
# 7. Test IFS=$'\n\t' (tab still splits elements)
message="$(lang_msg "lt_LT=IFS tikrinimas: tabuliacija skaido į atskirus elementus" "*=IFS check: tab splits into separate elements")"
assert_success "7. ${message}" $'val="vienas\tdu"; set -- ${val}; [ "$#" -eq 2 ] && [ "$1" = "vienas" ] && [ "$2" = "du" ]'

# Spausdinama testų rezultatų suvestinė
# Print the test results summary
echo ""
echo "=========================================="
echo " $(lang_msg "lt_LT=Testų suvestinė" "*=Test summary"):"
echo " $(lang_msg "lt_LT=Iš viso praėjo" "*=Total passed"): ${PASSED}"
echo " $(lang_msg "lt_LT=Iš viso nepraėjo" "*=Total failed"): ${FAILED}"
echo "=========================================="
echo ""

# Grąžinamas nenulinis išeigos kodas, jei bent vienas testas nepraėjo
# Exit with non-zero status if any test failed
if [ "${FAILED}" -gt 0 ]; then
  exit 1
fi