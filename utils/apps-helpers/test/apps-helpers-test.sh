#!/usr/bin/env -S sh
# shellcheck shell=sh
# shellcheck disable=SC2034,SC2317

DEBUG=0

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
case "$(LC_ALL=C type _lang_msg 2>/dev/null)" in
  (*function*) ;;
  (*)
    _lang_msg() {
      case "${LANG%.*}" in
        (lt_LT) printf '%b' "$1" ;;
        (*)     printf '%b' "$2" ;;
      esac
    }
    ;;
esac

# Nustatomas fizinis testų katalogas ir bibliotekos katalogas
# Determine the physical test directory and the library directory
case "$0" in
  (*/*) PROJECT_TEST_DIR="$(CDPATH='' cd -P -- "$(dirname -- "$0")" && pwd -P)" ;;
  (*)   PROJECT_TEST_DIR="$(pwd -P)" ;;
esac

PROJECT_LIB_DIR="$(CDPATH='' cd -P -- "${PROJECT_TEST_DIR}/../lib" && pwd -P)" || exit 1
TESTED_LIB="${PROJECT_LIB_DIR}/apps-helpers.sh"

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
  test_name="$1"
  expected_exit="$2"
  expected_msg="$3"
  shift 3

  # Vykdoma sub-procese, kad 'exit 1' nenutrauktų pagrindinio testų scenarijaus
  # Run in a subshell so 'exit 1' does not terminate the main test script
  output="$("$@" 2>&1)"
  actual_exit="$?"

  if [ "${actual_exit}" -ne "${expected_exit}" ]; then
    # shellcheck disable=SC2059
    _lang_msg "[NEPAVYKO] ${test_name}\n" "[FAILED] ${test_name}\n" >&2
    # shellcheck disable=SC2059
    _lang_msg "  Tikėtasi kodo: ${expected_exit}, Gauta: ${actual_exit}\n" \
              "  Expected exit: ${expected_exit}, Actual: ${actual_exit}\n" >&2 
    # shellcheck disable=SC2059
    _lang_msg "  Išvestis: ${output}\n" \
              "  Output: ${output}\n" >&2
    TESTS_FAILED=$((TESTS_FAILED + 1))
    return
  fi

  if [ -n "${expected_msg}" ]; then
    case "${output}" in
      (*"${expected_msg}"*) ;;
      (*)
        # shellcheck disable=SC2059
        _lang_msg "[NEPAVYKO] ${test_name}\n" "[FAILED] ${test_name}\n" >&2
        # shellcheck disable=SC2059
        _lang_msg "  Tikėtasi teksto: '${expected_msg}'\n" \
                  "  Expected substring: '${expected_msg}'\n" >&2
        # shellcheck disable=SC2059
        _lang_msg "  Gauta išvestis: '${output}'\n" \
                  "  Actual output: '${output}'\n" >&2
        TESTS_FAILED=$((TESTS_FAILED + 1))
        return
        ;;
    esac
  fi

  # shellcheck disable=SC2059
  _lang_msg "[PAVYKO]   ${test_name}\n" "[PASSED]   ${test_name}\n" >&2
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
test_1_1() {
  unset APPS_LIB
  LANG=C check_apps_lib_var
}
run_test "$(_lang_msg \
  "check_apps_lib_var: APPS_LIB nenustatytas (EN)\n\n" \
  "check_apps_lib_var: APPS_LIB unset (EN)\n\n")" \
  1 "ERROR! Environment variable APPS_LIB is not set!" test_1_1

# Testas 1.2: APPS_LIB nenustatytas (lietuvių k.)
test_1_2() {
  APPS_LIB=""
  LANG=lt_LT.UTF-8 check_apps_lib_var
}
run_test "$(_lang_msg \
  "check_apps_lib_var: APPS_LIB tuščias (LT)" \
  "check_apps_lib_var: APPS_LIB empty (LT)")" \
  1 "KLAIDA! Aplinkos kintamasis APPS_LIB nėra nustatytas!" test_1_2

# Testas 1.3: APPS_LIB nurodo neegzistuojantį katalogą (anglų k.)
test_1_3() {
  APPS_LIB="${TMP_TEST_DIR}/neegzistuojantis_katalogas"
  LANG=C check_apps_lib_var
}
run_test "$(_lang_msg \
  "check_apps_lib_var: Katalogas neegzistuoja (EN)" \
  "check_apps_lib_var: Directory does not exist (EN)")" \
  1 "does not exist!" test_1_3

# Testas 1.4: APPS_LIB nurodo neegzistuojantį katalogą (lietuvių k.)
test_1_4() {
  APPS_LIB="${TMP_TEST_DIR}/neegzistuojantis_katalogas"
  LANG=lt_LT.UTF-8 check_apps_lib_var
}
run_test "$(_lang_msg \
  "check_apps_lib_var: Katalogas neegzistuoja (LT)" \
  "check_apps_lib_var: Directory does not exist (LT)")" \
  1 "neegzistuoja!" test_1_4

# Testas 1.5: APPS_LIB teisingai nustatytas ir katalogas egzistuoja
test_1_5() {
  APPS_LIB="${TMP_TEST_DIR}"
  check_apps_lib_var
}
run_test "$(_lang_msg \
  "check_apps_lib_var: Teisingas katalogas (Sėkmė)" \
  "check_apps_lib_var: Valid directory (Success)")" \
  0 "" test_1_5

# ------------------------------------------------------------------------------
# 2. check_lib testai / Tests for check_lib
# ------------------------------------------------------------------------------

# Testas 2.1: Nepateiktas nė vienas argumentas (anglų k.)
test_2_1() {
  APPS_LIB="${TMP_TEST_DIR}"
  LANG=C check_lib
}
run_test "$(_lang_msg \
  "check_lib: Nepateikti argumentai (EN)" \
  "check_lib: No arguments provided (EN)")" \
  2 "ERROR!" test_2_1

# Testas 2.2: Nepateiktas nė vienas argumentas (lietuvių k.)
test_2_2() {
  APPS_LIB="${TMP_TEST_DIR}"
  LANG=lt_LT.UTF-8 check_lib
}
run_test "$(_lang_msg \
  "check_lib: Nepateikti argumentai (LT)" \
  "check_lib: No arguments provided (LT)")" \
  2 "KLAIDA! Nepateiktas nė vienas bibliotekos pavadinimas!" test_2_2

# Testas 2.3: Vienas failas egzistuoja
test_2_3() {
  APPS_LIB="${TMP_TEST_DIR}"
  check_lib "lib1.sh"
}
run_test "$(_lang_msg \
  "check_lib: Vienas egzistuojantis failas (Sėkmė)" \
  "check_lib: Single existing file (Success)")" \
  0 "" test_2_3

# Testas 2.4: Keli failai egzistuoja
test_2_4() {
  APPS_LIB="${TMP_TEST_DIR}"
  check_lib "lib1.sh" "lib2.sh"
}
run_test "$(_lang_msg \
  "check_lib: Keli egzistuojantys failai (Sėkmė)" \
  "check_lib: Multiple existing files (Success)")" \
  0 "" test_2_4

# Testas 2.5: Vienas iš failų neegzistuoja (lietuvių k.)
test_2_5() {
  APPS_LIB="${TMP_TEST_DIR}"
  LANG=lt_LT.UTF-8 check_lib "lib1.sh" "missing_lib.sh"
}
run_test "$(_lang_msg \
  "check_lib: Trūksta vieno iš failų (LT)" \
  "check_lib: One file missing (LT)")" \
  1 "failo 'missing_lib.sh' nėra!" test_2_5

# Testas 2.6: Keli failai neegzistuoja (tikrinama, ar išvedamos kelios klaidos)
test_2_6() {
  APPS_LIB="${TMP_TEST_DIR}"
  LANG=lt_LT.UTF-8 check_lib "missing1.sh" "missing2.sh"
}
run_test "$(_lang_msg \
  "check_lib: Trūksta kelių failų (LT)" \
  "check_lib: Multiple files missing (LT)")" \
  1 "failo 'missing2.sh' nėra!" test_2_6

# ==============================================================================
# Testų suvestinė / Test Summary
# ==============================================================================
printf '\n%s\n' "=================================================="
printf '%s' \
  "$(_lang_msg "Rezultatai: Pavyko: ${TESTS_PASSED}, Nepavyko: ${TESTS_FAILED}" \
               "Results: Passed: ${TESTS_PASSED}, Failed: ${TESTS_FAILED}")" >&2
printf '\n%s\n\n' "=================================================="

if [ "${TESTS_FAILED}" -gt 0 ]; then
  exit 1
fi
