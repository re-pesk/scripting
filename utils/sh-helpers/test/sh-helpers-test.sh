#!/usr/bin/env -S sh
# shellcheck shell=sh

DEBUG=0

NL='
'

# Vidinė pagalbinė funkcija testų pranešimų lokalizavimui (veikia dar prieš įkeliant 'sh-helpers.sh')
# Internal helper function for test runner localization (works before 'sh-helpers.sh' is sourced)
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

# Nustatome testų ir bibliotekų katalogus
# Determine test and library directories
case "$0" in
  (*/*) PROJECT_TEST_DIR="$(CDPATH='' cd -P -- "$(dirname -- "$0")" && pwd -P)" ;;
  (*)   PROJECT_TEST_DIR="$(pwd -P)" ;;
esac
PROJECT_LIB_DIR="$(cd -P -- "${PROJECT_TEST_DIR}/../lib" && pwd -P)"

TESTED_LIB="${PROJECT_LIB_DIR}/sh-helpers.sh"

if [ ! -f "${TESTED_LIB}" ]; then
  printf '%s: %s\n' \
    "$(_lang_msg "KLAIDA: Nerastas failas" "ERROR: File not found")" \
    "${TESTED_LIB}" >&2
  exit 1
fi

# Pagalbiniai testų skaitikliai
# Helper test counters
TESTS_TOTAL=0
TESTS_PASSED=0
TESTS_FAILED=0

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
      printf '. "%s"; %s\n' "${TESTED_LIB}" "${cmd}" | sh -s -- "$@" 2>&1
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

printf '\n=== 1. %s ===\n\n' \
  "$(_lang_msg "Tiesioginio vykdymo saugiklio testai" "Direct Execution Guard Tests")"

run_test "$(_lang_msg "Tiesioginis vykdymas (lt_LT)" \
                      "Direct execution (lt_LT)")" \
          1 "${NL}KLAIDA! Failas '${TESTED_LIB}' - tai biblioteka, neleidžiama vykdyti tiesiogiai.
Įterpkite ją kaip šaltinį:${NL}${NL}  '. ${TESTED_LIB}'${NL}${NL}" \
          "LANG='lt_LT.UTF-8' sh '${TESTED_LIB}'"

run_test "$(_lang_msg "Tiesioginis vykdymas (en)" \
                      "Direct execution (en)")" \
          1 "${NL}ERROR! File '${TESTED_LIB}' is a library and cannot be executed directly.
Please source it instead:${NL}${NL}  '. ${TESTED_LIB}'${NL}${NL}" \
          "LANG=C sh '${TESTED_LIB}'"

printf '\n=== 2. %s ===\n\n' \
  "$(_lang_msg "Bibliotekos įkėlimo ir saugiklio (SH_HELPERS) testai" "Library Sourcing & Guard (SH_HELPERS) Tests")"

SH_HELPERS=""

run_test "$(_lang_msg "SH_HELPERS kintamasis nelygus 'true'" \
                      "SH_HELPERS variable is not set to 'true'")" \
          1 "" \
          'SH_HELPERS=""; [ "${SH_HELPERS}" = "true" ] && true || false'

run_test "$(_lang_msg "SH_HELPERS kintamasis nustatytas 'true'" \
                      "SH_HELPERS variable is set to 'true'")" \
          0 "" \
          '[ "${SH_HELPERS}" = "true" ] && true || false'

. "${TESTED_LIB}"

run_test "$(_lang_msg "Pakartotinis įterpimas (lt_LT)" \
                      "Re-sourcing (lt_LT)")" \
          0 "${NL}PRANEŠIMAS! Failas 'sh-helpers.sh' jau įterptas. Pakartotinis įterpimas nutrauktas.${NL}${NL}" \
          "DEBUG=1 LANG='lt_LT.UTF-8' . '${TESTED_LIB}'"

run_test "$(_lang_msg "Pakartotinis įterpimas (en)" \
                      "Re-sourcing (en)")" \
          0 "${NL}INFO! File 'sh-helpers.sh' has already been sourced. Re-sourcing was terminated.${NL}${NL}" \
          "DEBUG=1 LANG=C . '${TESTED_LIB}'"

printf '\n=== %s ===\n\n' \
  "$(_lang_msg "3. Funkcijos 'lang_msg' testai" "3. 'lang_msg' Function Tests")"

# 3.1 Aplinkos kintamojo $LANG naudojimas su atskirais argumentais
# 3.1 Using environment $LANG with separate message arguments
run_test "$(_lang_msg "lang_msg: parenka lt_LT pagal aplinkos LANG" \
                      "lang_msg: selects lt_LT from environment LANG")" \
          0 "Labas rytas" \
          "LANG='lt_LT.UTF-8'; lang_msg 'lt_LT=Labas rytas' 'en_US=Good morning' 'de_DE=Guten Morgen' '*=Default message'"

run_test "$(_lang_msg "lang_msg: parenka de_DE pagal aplinkos LANG" \
                      "lang_msg: selects de_DE from environment LANG")" \
          0 "Guten Morgen" \
          'LANG="de_DE.UTF-8" lang_msg "lt_LT=Labas rytas" "en_US=Good morning" "de_DE=Guten Morgen"'

# 3.2 Tiesioginis kalbos perdavimas per --lang=, -lang= ir -l=
# 3.2 Explicit locale via --lang=, -lang=, and -l=
run_test "$(_lang_msg "lang_msg: --lang=lt_LT.UTF-8 perrašo aplinkos LANG" \
                      "lang_msg: --lang=lt_LT.UTF-8 overrides environment LANG")" \
          0 "Labas" \
          'LANG="en_US.UTF-8" lang_msg --lang=lt_LT.UTF-8 "lt_LT=Labas" "en_US=Hello"'

run_test "$(_lang_msg "lang_msg: -lang=lt_LT perrašo aplinkos LANG" \
                      "lang_msg: -lang=lt_LT overrides environment LANG")" \
          0 "Labas" \
          'LANG="en_US.UTF-8" lang_msg --lang=lt_LT.UTF-8 "lt_LT=Labas" "en_US=Hello"'

run_test "$(_lang_msg "lang_msg: -l=de_DE perrašo aplinkos LANG" \
                      "lang_msg: -l=de_DE overrides environment LANG")" \
          0 "Hallo" \
          'LANG="en_US.UTF-8" lang_msg -l=de_DE "lt_LT=Labas" "de_DE=Hallo" "en_US=Hello"'

# 3.3 Atsarginis variantas (fallback): <kalba>= -> *=
# 3.3 Fallback : <locale>= -> *=
run_test "$(_lang_msg "lang_msg: nesant fr_FR=, ieškoma *=" \
            "lang_msg: falls back to *= when fr_FR= is absent")" \
          0 "Default greeting" \
          'lang_msg -l=fr_FR "lt_LT=Labas" "*=Default greeting"'

run_test "$(_lang_msg "lang_msg: tuščias LANG patampa '*='" \
                      "lang_msg: empty LANG falls back to '*='")" \
          0 "Good morning" \
          'LANG="" lang_msg "lt_LT=Labas" "*=Good morning"'

# 3.4 Formatavimas su printf šablonu ir skirtuku '--'
# 3.4 Formatting with printf template and '--' delimiter
run_test "$(_lang_msg "lang_msg: printf formatavimas su keliais parametrais po '--' (lt_LT)" \
                      "lang_msg: printf formatting with multiple args after '--' (lt_LT)")" \
          0 "Failas \"duomenys.txt\" turi 42 eilutes" \
          'lang_msg -l=lt_LT "lt_LT=Failas \"%s\" turi %d eilutes" "*=File \"%s\" has %d lines" -- "duomenys.txt" 42'

run_test "$(_lang_msg "lang_msg: printf formatavimas su keliais parametrais po '--' (en_US)" \
                      "lang_msg: printf formatting with multiple args after '--' (en_US)")" \
          0 "File 'data.txt' has 42 lines" \
          "lang_msg -l=en_US \"lt_LT=Failas '%s' turi %d eilutes\" \"*=File '%s' has %d lines\" -- 'data.txt' 42"

run_test "$(_lang_msg "lang_msg: pertekliniai argumentai po '--' nesukuria dublikatų" \
                      "lang_msg: extra arguments after '--' do not produce duplicate lines")" \
          0 "Sveiki, Jonai!" \
          'lang_msg -l=lt_LT "lt_LT=Sveiki, %s!" "*=Hello, %s!" -- "Jonai" "Perteklinis1" "Perteklinis2"'

# 3.5 Specialiųjų simbolių (%) apsauga, kai nėra '--' argumentų
# 3.5 Protection of special characters (%) when no '--' arguments are provided
run_test "$(_lang_msg "lang_msg: teisingai apdoroja % simbolį be '--' argumentų" \
                      "lang_msg: handles % character properly without '--' arguments")" \
          0 "Progresas: 100%" \
          'lang_msg -l=lt_LT "lt_LT=Progresas: 100%" "*=Progress: 100%"'

# 3.6 Klaidos kodai
# 3.6 Error codes
run_test "$(_lang_msg "lang_msg: be argumentų grąžina kodą 2" \
                      "lang_msg: returns exit code 2 when called with no arguments")" \
          2 "" \
          'lang_msg 2>/dev/null'

run_test "$(_lang_msg "lang_msg: neradus kalbos arba *=, grąžinamas kodas 2" \
                      "lang_msg: returns exit code 2 when locale and *= are both missing")" \
          2 "" \
          'lang_msg -l=fr_FR "lt_LT=Labas" "de_DE=Hallo" 2>/dev/null'

printf '\n=== %s ===\n\n' \
  "$(_lang_msg "4. Funkcijos 'function_not_exist' testai" "4. 'function_not_exist' Function Tests")"

# Atvejis 4.1: Funkcija neegzistuoja
# Case 4.1: Function does not exist
run_test "$(_lang_msg "function_not_exist: neegzistuojanti funkcija nieko neišveda į stderr ir gražina kodą 0" \
                      "function_not_exist: non-existent function outputs nothing to stderr and returns 0")" \
          0 "" \
          'function_not_exist --lib="test-lib.sh" "neegzistuojanti_funkcija_xyz"'

# Atvejis 4.2: Funkcija jau egzistuoja (en_US ir lt_LT)
# Case 4.2: Function already exists (en_US and lt_LT)
run_test "$(_lang_msg "function_not_exist: egzistuojanti funkcija grąžina 1 ir įspėjimą (en_US)" \
                      "function_not_exist: existing function returns 1 and warning (en_US)")" \
          1 "WARNING! The existing functions: 'dummy_test_fn1'!" \
          'LANG="en_US.UTF-8"; dummy_test_fn1() { :; }; function_not_exist "dummy_test_fn1"'

run_test "$(_lang_msg "function_not_exist: egzistuojanti funkcija grąžina 1 ir įspėjimą (lt_LT)" \
                      "function_not_exist: existing function returns 1 and warning (lt_LT)")" \
          1 "ĮSPĖJIMAS! Egzistuojančios funkcijos: 'dummy_test_fn1'!" \
          'LANG="lt_LT.UTF-8"; dummy_test_fn1() { :; }; function_not_exist "dummy_test_fn1"'

run_test "$(_lang_msg "function_not_exist su biblioteka: egzistuojanti funkcija grąžina 1 ir įspėjimą (en_US)" \
                      "function_not_exist with library: existing function returns 1 and warning (en_US)")" \
          1 "WARNING! Library 'my-lib.sh' attempts to overwrite this functions: 'dummy_test_fn1'" \
          'LANG="en_US.UTF-8"; dummy_test_fn1() { :; }; function_not_exist -lib="my-lib.sh" "dummy_test_fn1"'

run_test "$(_lang_msg "function_not_exist su biblioteka: egzistuojanti funkcija grąžina 1 ir įspėjimą (lt_LT)" \
                      "function_not_exist with library: existing function returns 1 and warning (lt_LT)")" \
          1 "ĮSPĖJIMAS! Biblioteka 'mano-lib.sh' mėgina perrašyti šias funkcijas: 'dummy_test_fn1', 'dummy_test_fn2'" \
          'LANG="lt_LT.UTF-8"; dummy_test_fn1() { :; }; dummy_test_fn2() { :; }; function_not_exist -lib="mano-lib.sh"  "dummy_test_fn1" "dummy_test_fn2"'

# Atvejis 4.3: Patikrinimas, ar veikia su pačia lang_msg funkcija
# Case 4.3: Check if it detects the already loaded lang_msg function
run_test "$(_lang_msg "function_not_exist: aptinka jau įkeltą 'lang_msg' funkciją (kodas 1)" \
                      "function_not_exist: detects already loaded 'lang_msg' function (code 1)")" \
          1 "WARNING! The existing functions: 'lang_msg'!" \
          'LANG="en_US.UTF-8" function_not_exist "sh-helpers.sh" "lang_msg"'

printf '\n=== %s ===\n\n' \
  "$(_lang_msg "5. Funkcijos 'file_exist' testai" "5. 'file_exist' Function Tests")"


# 5.1 Trūkstama argumentų
# 5.1 Missing arguments
run_test \
  "$(_lang_msg "file_exist: trūkstami argumentai gražina kodą 2 ir klaidos pranešimą (LANG=lt_LT)" \
               "file_exist: missing arguments return exit code 2 and error message (LANG=lt_LT)")" \
  2 "KLAIDA! Funkcija file_exist reikalauja bent 1 pozicinio argumento, pateikta: 0" \
  'LANG="lt_LT"; file_exist'

run_test \
  "$(_lang_msg "file_exist: trūkstami argumentai gražina kodą 2 ir klaidos pranešimą (LANG=C)" \
               "file_exist: missing arguments return exit code 2 and error message (LANG=C)")" \
  2 "ERROR! The function file_exist requires at least 1 positional argument, provided: 0" \
  'LANG=C; file_exist'

# 5.2 Egzistuojantys failai (pilnas kelias ir su --dir=, -dir=, -d=)
# 5.2 Existing files (full path and with --dir=, -dir=, -d=)
run_test \
  "$(_lang_msg  "file_exist: esami failai grąžina kodą 0 ir nieko neišveda" \
                "file_exist: existing files return exit code 0 and produce no output")" \
  0 "" \
  "file_exist \"${TESTED_LIB}\" \"$0\""

run_test \
  "$(_lang_msg  "file_exist: --dir= su esamu failu grąžina kodą 0" \
                "file_exist: --dir= with existing file returns exit code 0")" \
  0 "" \
  "file_exist --dir=\"${PROJECT_LIB_DIR}\" 'sh-helpers.sh'"

run_test \
  "$(_lang_msg  "file_exist: -dir= su esamu failu grąžina kodą 0" \
                "file_exist: -dir= with existing file returns exit code 0")" \
  0 "" \
  "file_exist -dir=\"${PROJECT_LIB_DIR}\" 'sh-helpers.sh'"

run_test \
  "$(_lang_msg  "file_exist: -d= su esamu failu grąžina kodą 0" \
                "file_exist: -d= with existing file returns exit code 0")" \
  0 "" \
  "file_exist -d=\"${PROJECT_LIB_DIR}\" 'sh-helpers.sh'"

# 5.3 Neegzistuojantys failai (vykdoma subshell'e, nes file_exist iškviečia exit 1)
# 5.3 Non-existent files (executed in subshell because file_exist calls exit 1)
run_test \
  "$(_lang_msg "file_exist: nerastas failas grąžina kodą 1 ir klaidos pranešimą (lt_LT)" \
    "file_exist: missing file returns exit code 1 error message (lt_LT)")" \
  1 "KLAIDA! Failas '/neegzistuojantis/failas.sh' nerastas arba neperskaitomas!" \
  'LANG="lt_LT.UTF-8" file_exist "/neegzistuojantis/failas.sh"'

run_test \
  "$(_lang_msg "file_exist: nerastas failas grąžina kodą 1 ir klaidos pranešimą (en_US)" \
    "file_exist: missing file returns exit code 1 error message (en_US)")" \
  1 "ERROR! File '${PROJECT_LIB_DIR}/nerastas.sh' not found or not readable!" \
  "LANG='en_US.UTF-8' file_exist -d='${PROJECT_LIB_DIR}' 'sh-helpers.sh' 'nerastas.sh'"

printf '\n=== %s ===\n\n' \
  "$(_lang_msg "6. Funkcijos is_script_sourced testai" "6. is_script_sourced Function Tests")"

# 6.1 Scenarijus įterptas kaip biblioteka ($0 nesutampa su bibliotekos pavadinimu)
# 6.1 Script is sourced as a library ($0 does not match library name)
run_test \
  "$(_lang_msg  "is_script_sourced: įterptas failas grąžina kodą 0" \
                "is_script_sourced: sourced file returns exit code 0")" \
  0 "" \
  'is_script_sourced "/usr/local/bin/main-app.sh" "sh-helpers.sh"'

# 6.2 Nepakanka argumentų (grąžina kodą 1)
# 6.2 Insufficient arguments (returns exit code 1)
run_test \
  "$(_lang_msg  "is_script_sourced: per mažai argumentų (lt_LT)" \
                "is_script_sourced: too few arguments (lt_LT)")" \
  2 "${NL}KLAIDA! Funkcija 'is_script_sourced' reikalauja 2 argumentų, pateikta: 1${NL}" \
  'LANG="lt_LT.UTF-8" is_script_sourced "sh-helpers.sh"'

run_test \
  "$(_lang_msg  "is_script_sourced: be argumentų (en_US)" \
                "is_script_sourced: no arguments (en_US)")" \
  2 "${NL}ERROR! Function 'is_script_sourced' requires 2 arguments, provided: 0${NL}" \
  'LANG="en_US.UTF-8" is_script_sourced'

# 6.3 Tiesioginis vykdymas ($0 sutampa su bibliotekos pavadinimu, grąžina kodą 2)
# 6.3 Direct execution ($0 matches library name, returns exit code 2)
run_test \
  "$(_lang_msg "is_script_sourced: tiesioginis vykdymas (lt_LT)" \
    "is_script_sourced: direct execution (lt_LT)")" \
  1 "${NL}KLAIDA! Failas './lib/sh-helpers.sh' - tai biblioteka, neleidžiama vykdyti tiesiogiai.${NL}Įterpkite ją kaip šaltinį:${NL}${NL}  '. ./lib/sh-helpers.sh'" \
  'LANG="lt_LT.UTF-8"; is_script_sourced "./lib/sh-helpers.sh" "sh-helpers.sh"'

run_test \
  "$(_lang_msg "is_script_sourced: tiesioginis vykdymas (en_US)" \
    "is_script_sourced: direct execution (en_US)")" \
  1 "${NL}ERROR! File 'sh-helpers.sh' is a library and cannot be executed directly.${NL}Please source it instead:${NL}${NL}  '. sh-helpers.sh'" \
  'LANG="en_US.UTF-8"; is_script_sourced "sh-helpers.sh" "sh-helpers.sh"'

# out=$(LANG="en_US.UTF-8" is_script_sourced "sh-helpers.sh" "sh-helpers.sh" 2>&1)
# exit_code=$?
# assert_status \
#   "$(_lang_msg "is_script_sourced: tiesioginis vykdymas (en_US) grąžina kodą 1" \
#     "is_script_sourced: direct execution (en_US) returns exit code 1")" \
#   1 "${exit_code}"
# message="$(_lang_msg "is_script_sourced: tiesioginio vykdymo pranešimas (lt_LT)" \
#   "is_script_sourced: direct execution message (lt_LT)")"
# case "${out}" in
#   (*"cannot be executed directly"*)
#     assert_equal "${message}" "ok" "ok"
#     ;;
#   (*)
#     assert_equal "${message}" "Error: This file..." "${out}"
#     ;;
# esac

printf '\n=== %s ===\n\n' "$(_lang_msg "Rezultatai" "Results")"
printf "$(_lang_msg "Iš viso testų: %d | Pavyko: %d | Nepavyko: %d" "Total tests: %d | Passed: %d | Failed: %d")\n\n" \
  "${TESTS_TOTAL}" "${TESTS_PASSED}" "${TESTS_FAILED}"

if [ "${TESTS_FAILED}" -gt 0 ]; then
  exit 1
fi
exit 0
