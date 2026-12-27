#!/usr/bin/env -S sh
# shellcheck shell=sh
# shellcheck disable=SC2034,SC2317

DEBUG=0

NL='
'

# ==============================================================================
# Failas:      test/apps-lib-test.sh
# Aprašymas:   Automatiniai testai funkcijoms check_apps_lib_var ir check_lib.
# File:        test/apps-lib-test.sh
# Description: Automated tests for check_apps_lib_var and check_lib functions.
# ==============================================================================

# ==============================================================================
# Pagalbinė funkcija lokalizuotiems pranešimams (LT / EN)
# Helper function for localized messages (LT / EN)
# ==============================================================================
# Vidinė pagalbinė funkcija testų pranešimų lokalizavimui
# Internal helper function for test runner localization
case "$(command -v "_lang_msg")" in
  ("") 
    _lang_msg() {
      case "${LANG%.*}" in
        (lt_LT) printf '%b' "$1" ;;
        (*)     printf '%b' "$2" ;;
      esac
    }
    ;;
  (*) ;;
esac

# Nustatomas fizinis testų katalogas ir bibliotekos katalogas
# Determine the physical test directory and the library directory
case "$0" in
  (*/*) PROJECT_TEST_DIR="$(CDPATH='' cd -P -- "$(dirname -- "$0")" && pwd -P)" ;;
  (*)   PROJECT_TEST_DIR="$(pwd -P)" ;;
esac

PROJECT_LIB_DIR="$(CDPATH='' cd -P -- "${PROJECT_TEST_DIR}/../lib" && pwd -P)" || exit 1
export TESTED_LIB="${PROJECT_LIB_DIR}/apps-helpers.sh"

if [ ! -f "${TESTED_LIB}" ]; then
  # shellcheck disable=SC2059
  _lang_msg "\nKLAIDA! Testuojamas failas '${TESTED_LIB}' nerastas!\n" \
            "\nERROR! Test file '${TESTED_LIB}' not found!\n" >&2
  exit 1
fi

# shellcheck source=../lib/apps-helpers.sh
. "${TESTED_LIB}"

# Testų skaitikliai / Test counters
TESTS_PASSED=0
TESTS_FAILED=0

# Sukuriamas laikinas katalogas PROJECT_TEST_DIR viduje pagal šabloną
# Create a temporary directory inside PROJECT_TEST_DIR matching the template
TMP_TEST_DIR="$(mktemp -d "${PROJECT_TEST_DIR}/tmp.apps-lib-test_.XXXXXX")" || exit 1

# Užtikrinamas laikino katalogo išvalymas baigus darbą / Ensure cleanup on exit
trap '[ -n "${TMP_TEST_DIR}" ] && rm -rf "${TMP_TEST_DIR}"' EXIT INT TERM

# ==============================================================================
# Pagalbinė funkcija testo vykdymui ir rezultatų tikrinimui
# Helper function to run a test and verify its exit status and output
# ==============================================================================
run_test() {
  test_desc="$1"
  expected_exit="$2"
  expected_msg="[$3]"
  cmd="$4"
  shift 4
  

  # Vykdoma sub-procese, kad 'exit 1' nenutrauktų pagrindinio testų scenarijaus
  # Run in a subshell so 'exit 1' does not terminate the main test script
  actual_msg="$(
      printf '['
      printf '. "%s"\n%s\n' "${TESTED_LIB}" "${cmd}" | sh -s -- "$@" 2>&1
      exit_code=$?
      printf ']'
      exit "${exit_code}"
  )"
  actual_exit="$?"

  if [ "${DEBUG}" = 1 ];then
    cat <<STR
expected_msg: ${expected_msg}
actual_msg:   ${actual_msg}
STR
  fi

  if [ "${actual_exit}" -ne "${expected_exit}" ]; then
    # shellcheck disable=SC2059
    _lang_msg "[NEPRAĖJO] ${test_desc}\n" "[FAIL] ${test_desc}\n" >&2

    printf '  %s: %s, %s: %s\n' \
      "$(_lang_msg "Tikėtasi kodo" "Expected exit")" "${expected_exit}" \
      "$(_lang_msg "gautas kodas" "actual exit")" "${actual_exit}" >&2
    printf "  %s: %s\n" \
      "$(_lang_msg "Gautas tekstas" "Actual text")" "${actual_msg}" >&2
    TESTS_FAILED=$((TESTS_FAILED + 1))
    return 0
  fi

  if [ "${actual_msg}" != "${expected_msg}" ]; then
    # shellcheck disable=SC2059
    _lang_msg "[NEPRAĖJO] ${test_desc}\n" "[FAIL] ${test_desc}\n" >&2
    # shellcheck disable=SC2059
    printf "  %s: %s\n" \
      "$(_lang_msg "Tikėtasi teksto" "Expected text")" "${expected_msg}" >&2
    printf "  %s: %s\n" \
      "$(_lang_msg "Gautas tekstas" "Actual text")" "${actual_msg}" >&2
    TESTS_FAILED=$((TESTS_FAILED + 1))
    return 0
  fi

  # shellcheck disable=SC2059
  _lang_msg "[PRAĖJO]   ${test_desc}\n" "[PASS] ${test_desc}\n" >&2
  TESTS_PASSED=$((TESTS_PASSED + 1))
}

printf '\n%s\n' "==================================================" >&2
printf '%s' "$(_lang_msg \
  "Pradedami lib/apps-lib.sh funkcijų testai..." \
  "Starting lib/apps-lib.sh function tests...")" >&2
printf '\n%s\n\n' "==================================================" >&2

# Paruošiami testiniai failai laikiname kataloge
# Prepare dummy library files in the temporary directory
touch "${TMP_TEST_DIR}/lib1.sh"
touch "${TMP_TEST_DIR}/lib2.sh"

# ------------------------------------------------------------------------------
# 1. check_apps_lib_var testai / Tests for check_apps_lib_var
# ------------------------------------------------------------------------------

# Testas 1.1: APPS_LIB nenustatytas (anglų k.)
run_test "$(_lang_msg \
  "check_apps_lib_var: APPS_LIB nenustatytas (EN)\n\n" \
  "check_apps_lib_var: APPS_LIB unset (EN)\n\n")" \
  1 "${NL}ERROR! Environment variable APPS_LIB is not set!${NL}${NL}" \
  "unset APPS_LIB; LANG=C check_apps_lib_var"

# Testas 1.2: APPS_LIB nenustatytas (lietuvių k.)
run_test "$(_lang_msg \
  "check_apps_lib_var: APPS_LIB tuščias (LT)" \
  "check_apps_lib_var: APPS_LIB empty (LT)")" \
  1 "${NL}KLAIDA! Aplinkos kintamasis APPS_LIB nenustatytas!${NL}${NL}" \
  "APPS_LIB=''; LANG=lt_LT.UTF-8 check_apps_lib_var"

# Testas 1.3: APPS_LIB nurodo neegzistuojantį katalogą (anglų k.)
run_test "$(_lang_msg \
  "check_apps_lib_var: Katalogas neegzistuoja (EN)" \
  "check_apps_lib_var: Directory does not exist (EN)")" \
  1 "${NL}ERROR! The directory '${TMP_TEST_DIR}/neegzistuojantis_katalogas' specified in the environment variable APPS_LIB does not exist!${NL}${NL}" \
  "APPS_LIB=${TMP_TEST_DIR}/neegzistuojantis_katalogas; LANG=C check_apps_lib_var"

# Testas 1.4: APPS_LIB nurodo neegzistuojantį katalogą (lietuvių k.)
run_test "$(_lang_msg \
  "check_apps_lib_var: Katalogas neegzistuoja (LT)" \
  "check_apps_lib_var: Directory does not exist (LT)")" \
  1 "${NL}KLAIDA! Aplinkos kintamajame APPS_LIB įrašytas katalogas '${TMP_TEST_DIR}/neegzistuojantis_katalogas' neegzistuoja!${NL}${NL}" \
  "APPS_LIB=${TMP_TEST_DIR}/neegzistuojantis_katalogas; LANG=lt_LT.UTF-8 check_apps_lib_var"

# Testas 1.5: APPS_LIB teisingai nustatytas ir katalogas egzistuoja
run_test "$(_lang_msg \
  "check_apps_lib_var: Teisingas katalogas (Sėkmė)" \
  "check_apps_lib_var: Valid directory (Success)")" \
  0 "" \
  "APPS_LIB=${TMP_TEST_DIR}; check_apps_lib_var"

# ------------------------------------------------------------------------------
# 2. check_lib testai / Tests for check_lib
# ------------------------------------------------------------------------------

# Testas 2.1: Nepateiktas nė vienas argumentas (anglų k.)
run_test "$(_lang_msg \
  "check_lib: Nepateikti argumentai (EN)" \
  "check_lib: No arguments provided (EN)")" \
  2 "${NL}ERROR! No library name was provided!${NL}${NL}" \
  "APPS_LIB=${TMP_TEST_DIR}; LANG=C check_lib"

# Testas 2.2: Nepateiktas nė vienas argumentas (lietuvių k.)
run_test "$(_lang_msg \
  "check_lib: Nepateikti argumentai (LT)" \
  "check_lib: No arguments provided (LT)")" \
  2 "${NL}KLAIDA! Nepateiktas nė vienas bibliotekos pavadinimas!${NL}${NL}" \
  "APPS_LIB=${TMP_TEST_DIR}; LANG=lt_LT.UTF-8 check_lib"

# Testas 2.3: Vienas failas egzistuoja
run_test "$(_lang_msg \
  "check_lib: Vienas egzistuojantis failas (Sėkmė)" \
  "check_lib: Single existing file (Success)")" \
  0 "" \
  "APPS_LIB=${TMP_TEST_DIR}; check_lib lib1.sh"

# Testas 2.4: Keli failai egzistuoja
run_test "$(_lang_msg \
  "check_lib: Keli egzistuojantys failai (Sėkmė)" \
  "check_lib: Multiple existing files (Success)")" \
  0 "" \
  "APPS_LIB=${TMP_TEST_DIR}; check_lib lib1.sh lib2.sh"

# Testas 2.5: Vienas iš failų neegzistuoja (lietuvių k.)
run_test "$(_lang_msg \
  "check_lib: Trūksta vieno iš failų (LT)" \
  "check_lib: One file missing (LT)")" \
  1 "${NL}KLAIDA! Kataloge '${TMP_TEST_DIR}' bibliotekos 'missing_lib.sh' nėra!${NL}${NL}" \
  "APPS_LIB=${TMP_TEST_DIR}; LANG=lt_LT.UTF-8 check_lib lib1.sh missing_lib.sh"

# Testas 2.6: Keli failai neegzistuoja (tikrinama, ar išvedamos kelios klaidos)
run_test "$(_lang_msg \
  "check_lib: Trūksta kelių failų (LT)" \
  "check_lib: Multiple files missing (LT)")" \
  1 "${NL}KLAIDA! Kataloge '${TMP_TEST_DIR}' bibliotekos 'missing1.sh' nėra!${NL}
KLAIDA! Kataloge '${TMP_TEST_DIR}' bibliotekos 'missing2.sh' nėra!${NL}${NL}" \
  "APPS_LIB=${TMP_TEST_DIR}; LANG=lt_LT.UTF-8 check_lib missing1.sh missing2.sh"

# ==============================================================================
# Testų suvestinė / Test Summary
# ==============================================================================
printf '\n%s\n' "=================================================="
printf '%s' \
  "$(_lang_msg "Rezultatai: Praėjo: ${TESTS_PASSED}, Nepraėjo: ${TESTS_FAILED}" \
               "Results: Passed: ${TESTS_PASSED}, Failed: ${TESTS_FAILED}")" >&2
printf '\n%s\n\n' "=================================================="

if [ "${TESTS_FAILED}" -gt 0 ]; then
  exit 1
fi
