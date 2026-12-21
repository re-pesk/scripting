#!/usr/bin/env -S sh
# shellcheck shell=sh

DEBUG=1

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

assert_equal() {
  test_name="$1"
  expected="$2"
  actual="$3"
  TESTS_TOTAL=$((TESTS_TOTAL + 1))

  if [ "${expected}" != "${actual}" ]; then
    TESTS_FAILED=$((TESTS_FAILED + 1))
    printf '[FAIL] %s\n' "${test_name}" >&2
    printf '       %s: [%s]\n' "$(_lang_msg "Laukta" "Expected")" "${expected}" >&2
    printf '       %s: [%s]\n' "$(_lang_msg "Gauta " "Actual  ")" "${actual}" >&2
    return 0
  fi

  TESTS_PASSED=$((TESTS_PASSED + 1))
  printf '[PASS] %s\n' "${test_name}"
}

assert_status() {
  test_name="$1"
  expected_code="$2"
  actual_code="$3"
  TESTS_TOTAL=$((TESTS_TOTAL + 1))

  if [ "${expected_code}" -ne "${actual_code}" ]; then
    TESTS_FAILED=$((TESTS_FAILED + 1))
    printf '[FAIL] %s\n  %s:\n  (%s: %s, %s: %s)\n' \
      "${test_name}" \
      "$(_lang_msg "išėjimo kodas" "exit code")" \
      "$(_lang_msg "lauktas" "expected")" "${expected_code}" \
      "$(_lang_msg "gautas " "actual  ")" "${actual_code}" >&2
    return 0
  fi

  TESTS_PASSED=$((TESTS_PASSED + 1))
  printf '[PASS] %s\n' "${test_name}"
}

printf '\n=== %s ===\n\n' \
  "$(_lang_msg "1. Tiesioginio vykdymo saugiklio testai" "1. Direct Execution Guard Tests")"

out=$(LANG="lt_LT.UTF-8" sh "${TESTED_LIB}" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "Tiesioginis vykdymas (lt_LT) grąžina kodą 1" \
    "Direct execution (lt_LT) returns exit code 1")" \
  1 "${exit_code}"
case "${out}" in
  (*"neleidžiama vykdyti tiesiogiai"*)
    assert_equal \
      "$(_lang_msg "Tiesioginio vykdymo klaidos pranešimas (lt_LT)" \
        "Direct execution error message (lt_LT)")" \
      "ok" "ok" ;;
  (*)
    assert_equal "$(_lang_msg "Tiesioginio vykdymo klaidos pranešimas (lt_LT)" \
        "Direct execution error message (lt_LT)")" \
      "KLAIDA! Šis failas..." "${out}" ;;
esac

out=$(LANG="en_US.UTF-8" sh "${TESTED_LIB}" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "Tiesioginis vykdymas (en_US) grąžina kodą 1" 
    "Direct execution (en_US) returns exit code 1")" \
  1 "${exit_code}"
case "${out}" in
  (*"cannot be executed directly"*)
    assert_equal \
      "$(_lang_msg "Tiesioginio vykdymo klaidos pranešimas (en_US)" \
        "Direct execution error message (en_US)")" \
      "ok" "ok" ;;
  (*)
    assert_equal \
      "$(_lang_msg "Tiesioginio vykdymo klaidos pranešimas (en_US)" \
        "Direct execution error message (en_US)")" \
      "Error: This file..." "${out}" ;;
esac

printf '\n=== %s ===\n\n' \
  "$(_lang_msg "2. Bibliotekos įkėlimo ir saugiklio (SH_HELPERS) testai" "2. Library Sourcing & Guard (SH_HELPERS) Tests")"

SH_HELPERS=""
assert_equal \
  "$(_lang_msg "SH_HELPERS kintamasis nelygus 'true'" \
    "SH_HELPERS variable is not set to 'true'")" \
  "" "${SH_HELPERS}"

. "${TESTED_LIB}"

assert_equal \
  "$(_lang_msg "SH_HELPERS kintamasis nustatytas į 'true'" \
    "SH_HELPERS variable is set to 'true'")" \
  "true" "${SH_HELPERS}"

out=$(DEBUG=1 LANG="lt_LT.UTF-8" . "${TESTED_LIB}" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "Pakartotinis įkėlimas (lt_LT) grąžina kodą 0" \
    "Re-sourcing (lt_LT) returns exit code 0")" \
  0 "${exit_code}"
assert_equal \
  "$(_lang_msg "Pakartotinio įkėlimo DEBUG pranešimas (lt_LT)" \
    "Re-sourcing DEBUG message (lt_LT)")" \
  "Saugiklis! Failas 'sh-helpers.sh' jau įkeltas. Įkėlimas nutrauktas." "${out}"

out=$(DEBUG=1 LANG="en_US.UTF-8" . "${TESTED_LIB}" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "Pakartotinis įkėlimas (en_US) grąžina kodą 0" \
    "Re-sourcing (en_US) returns exit code 0")" \
  0 "${exit_code}"
assert_equal \
  "$(_lang_msg "Pakartotinio įkėlimo DEBUG pranešimas (en_US)" \
    "Re-sourcing DEBUG message (en_US)")" \
  "Safeguard! File 'sh-helpers.sh' has already been loaded. The loading was terminated." "${out}"

printf '\n=== %s ===\n\n' \
  "$(_lang_msg "3. Funkcijos 'lang_msg' testai" "3. 'lang_msg' Function Tests")"

# 3.1 Aplinkos kintamojo $LANG naudojimas su atskirais argumentais
# 3.1 Using environment $LANG with separate message arguments
out=$(LANG="lt_LT.UTF-8" lang_msg "lt_LT=Labas rytas" "en_US=Good morning" "de_DE=Guten Morgen")
assert_equal \
  "$(_lang_msg "lang_msg: parenka lt_LT pagal aplinkos LANG" 
    "lang_msg: selects lt_LT from environment LANG")" \
  "Labas rytas" "${out}"

out=$(LANG="de_DE.UTF-8" lang_msg "lt_LT=Labas rytas" "en_US=Good morning" "de_DE=Guten Morgen")
assert_equal \
  "$(_lang_msg "lang_msg: parenka de_DE pagal aplinkos LANG" \
    "lang_msg: selects de_DE from environment LANG")" \
  "Guten Morgen" "${out}"

# 3.2 Tiesioginis kalbos perdavimas per --lang=, -lang= ir -l=
# 3.2 Explicit locale via --lang=, -lang=, and -l=
out=$(LANG="en_US.UTF-8" lang_msg --lang=lt_LT.UTF-8 "lt_LT=Labas" "en_US=Hello")
assert_equal \
  "$(_lang_msg "lang_msg: --lang=lt_LT.UTF-8 perrašo aplinkos LANG" \
    "lang_msg: --lang=lt_LT.UTF-8 overrides environment LANG")" \
  "Labas" "${out}"

out=$(LANG="en_US.UTF-8" lang_msg -lang=lt_LT "lt_LT=Labas" "en_US=Hello")
assert_equal \
  "$(_lang_msg "lang_msg: -lang=lt_LT perrašo aplinkos LANG" \
    "lang_msg: -lang=lt_LT overrides environment LANG")" \
  "Labas" "${out}"

out=$(LANG="en_US.UTF-8" lang_msg -l=de_DE "lt_LT=Labas" "de_DE=Hallo" "en_US=Hello")
assert_equal \
  "$(_lang_msg "lang_msg: -l=de_DE perrašo aplinkos LANG" \
    "lang_msg: -l=de_DE overrides environment LANG")" \
  "Hallo" "${out}"

# 3.3 Atsarginių variantų (fallback) grandinė: <kalba>= -> en_US= -> *=
# 3.3 Fallback resolution chain: <locale>= -> en_US= -> *=
out=$(lang_msg -l=fr_FR "lt_LT=Labas" "en_US=Good morning" "*=Default greeting")
assert_equal \
  "$(_lang_msg "lang_msg: nežinoma kalba pirmiausia patampa į en_US=" \
    "lang_msg: unknown locale falls back to en_US= first")" \
  "Good morning" "${out}"

out=$(lang_msg -l=fr_FR "lt_LT=Labas" "*=Default greeting")
assert_equal \
  "$(_lang_msg "lang_msg: nesant en_US=, ieškoma *=" \
    "lang_msg: falls back to *= when en_US= is absent")" \
  "Default greeting" "${out}"

out=$(LANG="" lang_msg "lt_LT=Labas" "en_US=Good morning")
assert_equal \
  "$(_lang_msg "lang_msg: tuščias LANG patampa į en_US=" \
    "lang_msg: empty LANG falls back to en_US=")" \
  "Good morning" "${out}"

# 3.4 Formatavimas su printf šablonu ir skirtuku '--'
# 3.4 Formatting with printf template and '--' delimiter
out=$(lang_msg -l=lt_LT "lt_LT=Failas '%s' turi %d eilučių" "en_US=File '%s' has %d lines" -- "duomenys.txt" 42)
assert_equal \
  "$(_lang_msg "lang_msg: printf formatavimas su keliais parametrais po '--' (lt_LT)" \
    "lang_msg: printf formatting with multiple args after '--' (lt_LT)")" \
  "Failas 'duomenys.txt' turi 42 eilučių" "${out}"

out=$(lang_msg -l=en_US "lt_LT=Failas '%s' turi %d eilučių" "en_US=File '%s' has %d lines" -- "data.txt" 42)
assert_equal \
  "$(_lang_msg "lang_msg: printf formatavimas su keliais parametrais po '--' (en_US)" \
    "lang_msg: printf formatting with multiple args after '--' (en_US)")" \
  "File 'data.txt' has 42 lines" "${out}"

out=$(lang_msg -l=lt_LT "lt_LT=Sveiki, %s!" "en_US=Hello, %s!" -- "Jonai" "Perteklinis1" "Perteklinis2")
assert_equal \
  "$(_lang_msg "lang_msg: pertekliniai argumentai po '--' nesukuria dublikatų" \
    "lang_msg: extra arguments after '--' do not produce duplicate lines")" \
  "Sveiki, Jonai!" "${out}"

# 3.5 Specialiųjų simbolių (%) apsauga, kai nėra '--' argumentų
# 3.5 Protection of special characters (%) when no '--' arguments are provided
out=$(lang_msg -l=lt_LT "lt_LT=Progresas: 100%" "en_US=Progress: 100%")
assert_equal \
  "$(_lang_msg "lang_msg: teisingai apdoroja % simbolį be '--' argumentų" \
    "lang_msg: handles % character properly without '--' arguments")" \
  "Progresas: 100%" "${out}"

# 3.6 Klaidos kodai
# 3.6 Error codes
out=$(lang_msg 2>/dev/null)
exit_code=$?
assert_status \
  "$(_lang_msg "lang_msg: be argumentų grąžina kodą 2" \
    "lang_msg: returns exit code 2 when called with no arguments")" \
  2 "${exit_code}"

out=$(lang_msg -l=fr_FR "lt_LT=Labas" "de_DE=Hallo" 2>/dev/null)
exit_code=$?
assert_status \
  "$(_lang_msg "lang_msg: neradus kalbos, en_US= arba *=, grąžinamas kodas 2" \
    "lang_msg: returns exit code 2 when locale, en_US=, and *= are all missing")" \
  2 "${exit_code}"

printf '\n=== %s ===\n\n' \
  "$(_lang_msg "4. Funkcijos 'function_exist' testai" "4. 'function_exist' Function Tests")"

# Atvejis 1: Funkcija neegzistuoja
# Case 1: Function does not exist
out=$(function_exist "test-lib.sh" "neegzistuojanti_funkcija_xyz" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "function_exist: neegzistuojanti funkcija grąžina 0" \
    "function_exist: non-existent function returns 0")" \
  0 "${exit_code}"
assert_equal \
  "$(_lang_msg "function_exist: neegzistuojanti funkcija nieko neišveda į stderr" \
    "function_exist: non-existent function outputs nothing to stderr")" \
  "" "${out}"

# Atvejis 2: Funkcija jau egzistuoja (en_US ir lt_LT)
# Case 2: Function already exists (en_US and lt_LT)
dummy_test_fn() { :; }
dummy_test_fn2() { :; }

out=$(LANG="en_US.UTF-8" function_exist "dummy_test_fn" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "function_exist: egzistuojanti funkcija grąžina 1 (en_US)" \
    "function_exist: existing function returns 1 (en_US)")" \
  1 "${exit_code}"
assert_equal \
  "$(_lang_msg "function_exist: egzistuojanti funkcija išveda įspėjimą (en_US)" \
    "function_exist: existing function prints warning (en_US)")" \
  "WARNING! The existing functions: 'dummy_test_fn'!" "${out}"

out=$(LANG="lt_LT.UTF-8" function_exist "dummy_test_fn" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "function_exist: egzistuojanti funkcija grąžina 1 (lt_LT)" \
    "function_exist: existing function returns 1 (lt_LT)")" \
  1 "${exit_code}"
assert_equal \
  "$(_lang_msg "function_exist: egzistuojanti funkcija išveda įspėjimą (lt_LT)" \
    "function_exist: existing function prints warning (lt_LT)")" \
  "ĮSPĖJIMAS! Egzistuojančios funkcijos: 'dummy_test_fn'!" "${out}"

out=$(LANG="en_US.UTF-8" function_exist -lib="my-lib.sh" "dummy_test_fn" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "function_exist: egzistuojanti funkcija grąžina 1 (en_US)" \
    "function_exist: existing function returns 1 (en_US)")" \
  1 "${exit_code}"
assert_equal \
  "$(_lang_msg "function_exist: egzistuojanti funkcija išveda įspėjimą (en_US)" \
    "function_exist: existing function prints warning (en_US)")" \
  "WARNING! Library 'my-lib.sh' attempts to overwrite this functions: 'dummy_test_fn'" "${out}"

out=$(LANG="lt_LT.UTF-8" function_exist --lib="mano-lib.sh" "dummy_test_fn" "dummy_test_fn2" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "function_exist: egzistuojanti funkcija grąžina 1 (lt_LT)" \
    "function_exist: existing function returns 1 (lt_LT)")" \
  1 "${exit_code}"
assert_equal \
  "$(_lang_msg "function_exist: egzistuojanti funkcija išveda įspėjimą (lt_LT)" \
    "function_exist: existing function prints warning (lt_LT)")" \
  "ĮSPĖJIMAS! Biblioteka 'mano-lib.sh' mėgina perrašyti šias funkcijas: 'dummy_test_fn', 'dummy_test_fn2'" "${out}"

# Atvejis 3: Patikrinimas, ar veikia su pačia lang_msg funkcija
# Case 3: Check if it detects the already loaded lang_msg function
out=$(LANG="en_US.UTF-8" function_exist "sh-helpers.sh" "lang_msg" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "function_exist: aptinka jau įkeltą 'lang_msg' funkciją (kodas 1)" \
    "function_exist: detects already loaded 'lang_msg' function (code 1)")" \
  1 "${exit_code}"

# Pašaliname pagalbinę testavimo funkciją
# Unset the temporary test helper function
unset -f dummy_test_fn

printf '\n=== %s ===\n\n' \
  "$(_lang_msg "5. Funkcijos 'file_exist' testai" "5. 'file_exist' Function Tests")"


# 5.1 Trūkstama argumentų
# 5.1 Missing arguments
 
out=$(LANG="lt_LT" file_exist 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "file_exist: trūkstami argumentai gražina kodą 2 (LANG=lt_LT)" \
    "file_exist: missing arguments return exit code 2 (LANG=lt_LT)")" \
  2 "${exit_code}"
assert_equal \
  "$(_lang_msg "file_exist: trūkstami argumentai gražina klaidos pranešimą (LANG=lt_LT)" \
    "file_exist: missing arguments produce error message (LANG=lt_LT)")" \
  "KLAIDA! Funkcija file_exist reikalauja bent 1 pozicinio argumento, pateikta: 0" "${out}"

out=$(LANG=C file_exist 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "file_exist: trūkstami argumentai gražina kodą 2 (LANG=C)" \
    "file_exist: missing arguments return exit code 2 (LANG=C)")" \
  2 "${exit_code}"
assert_equal \
  "$(_lang_msg "file_exist: trūkstami argumentai gražina klaidos pranešimą (LANG=C)" \
    "file_exist: missing arguments produce error message (LANG=C)")" \
  "ERROR! The function file_exist requires at least 1 positional argument, provided: 0" "${out}"

# 5.2 Egzistuojantys failai (pilnas kelias ir su --dir=, -dir=, -d=)
# 5.2 Existing files (full path and with --dir=, -dir=, -d=)
out=$(file_exist "${TESTED_LIB}" "$0" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "file_exist: esami failai grąžina kodą 0" \
    "file_exist: existing files return exit code 0")" \
  0 "${exit_code}"
assert_equal \
  "$(_lang_msg "file_exist: esami failai nieko neišveda" \
    "file_exist: existing files produce no output")" \
  "" "${out}"

out=$(file_exist --dir="${PROJECT_LIB_DIR}" "sh-helpers.sh" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "file_exist: --dir= su esamu failu grąžina kodą 0" \
    "file_exist: --dir= with existing file returns exit code 0")" \
  0 "${exit_code}"

out=$(file_exist -dir="${PROJECT_LIB_DIR}" "sh-helpers.sh" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "file_exist: -dir= su esamu failu grąžina kodą 0" \
    "file_exist: -dir= with existing file returns exit code 0")" \
  0 "${exit_code}"

out=$(file_exist -d="${PROJECT_LIB_DIR}" "sh-helpers.sh" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "file_exist: -d= su esamu failu grąžina kodą 0" \
    "file_exist: -d= with existing file returns exit code 0")" \
  0 "${exit_code}"

# 5.3 Neegzistuojantys failai (vykdoma subshell'e, nes file_exist iškviečia exit 1)
# 5.3 Non-existent files (executed in subshell because file_exist calls exit 1)
out=$(LANG="lt_LT.UTF-8" file_exist "/neegzistuojantis/failas.sh" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "file_exist: nerastas failas (lt_LT) grąžina kodą 1" \
    "file_exist: missing file (lt_LT) returns exit code 1")" \
  1 "${exit_code}"
assert_equal \
  "$(_lang_msg "file_exist: nerasto failo klaidos pranešimas (lt_LT)" \
    "file_exist: missing file error message (lt_LT)")" \
  "KLAIDA! Failas '/neegzistuojantis/failas.sh' nerastas arba neperskaitomas!" "${out}"

out=$(LANG="en_US.UTF-8" file_exist -d="${PROJECT_LIB_DIR}" "sh-helpers.sh" "nerastas.sh" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "file_exist: vienas iš kelių failų nerastas (en_US) grąžina kodą 1" \
    "file_exist: one of multiple files missing (en_US) returns exit code 1")" \
  1 "${exit_code}"
assert_equal \
  "$(_lang_msg "file_exist: nerasto failo su -d= klaidos pranešimas (en_US)" \
    "file_exist: missing file with -d= error message (en_US)")" \
  "ERROR! File '${PROJECT_LIB_DIR}/nerastas.sh' not found or not readable!" "${out}"

printf '\n=== %s ===\n\n' \
  "$(_lang_msg "6. Funkcijos is_script_sourced testai" "6. is_script_sourced Function Tests")"

# 6.1 Scenarijus įterptas kaip biblioteka ($0 nesutampa su bibliotekos pavadinimu)
# 6.1 Script is sourced as a library ($0 does not match library name)
out=$(is_script_sourced "/usr/local/bin/main-app.sh" "sh-helpers.sh" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "is_script_sourced: įterptas failas grąžina kodą 0" \
    "is_script_sourced: sourced file returns exit code 0")" \
  0 "${exit_code}"
assert_equal \
  "$(_lang_msg "is_script_sourced: įterptas failas nieko neišveda" \
    "is_script_sourced: sourced file produces no output")" \
  "" "${out}"

# 6.2 Nepakanka argumentų (grąžina kodą 1)
# 6.2 Insufficient arguments (returns exit code 1)
out=$(LANG="lt_LT.UTF-8" is_script_sourced "sh-helpers.sh" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "is_script_sourced: per mažai argumentų (lt_LT) grąžina kodą 2" \
    "is_script_sourced: too few arguments (lt_LT) returns exit code 2")" \
  2 "${exit_code}"
assert_equal \
  "$(_lang_msg "is_script_sourced: klaidos pranešimas trūkstant argumentų (lt_LT)" \
    "is_script_sourced: missing arguments error message (lt_LT)")" \
  "KLAIDA! Funkcija \`is_script_sourced\` reikalauja 2 argumentų, pateikta: 1" "${out}"

out=$(LANG="en_US.UTF-8" is_script_sourced 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "is_script_sourced: be argumentų (en_US) grąžina kodą 2" \
    "is_script_sourced: no arguments (en_US) returns exit code 2")" \
  2 "${exit_code}"
assert_equal \
  "$(_lang_msg "is_script_sourced: klaidos pranešimas be argumentų (en_US)" \
    "is_script_sourced: no arguments error message (en_US)")" \
  "ERROR! Function \`is_script_sourced\` requires 2 arguments, provided: 0" "${out}"

# 6.3 Tiesioginis vykdymas ($0 sutampa su bibliotekos pavadinimu, grąžina kodą 2)
# 6.3 Direct execution ($0 matches library name, returns exit code 2)
out=$(LANG="lt_LT.UTF-8" is_script_sourced "./lib/sh-helpers.sh" "sh-helpers.sh" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "is_script_sourced: tiesioginis vykdymas (lt_LT) grąžina kodą 1" \
    "is_script_sourced: direct execution (lt_LT) returns exit code 1")" \
  1 "${exit_code}"
message="$(_lang_msg "is_script_sourced: tiesioginio vykdymo pranešimas (lt_LT)" \
  "is_script_sourced: direct execution message (lt_LT)")"
case "${out}" in
  ( *"neleidžiama vykdyti tiesiogiai"* )
    assert_equal "${message}" "ok" "ok"
    ;;
  (*)
    assert_equal "${message}" "KLAIDA! Šis failas..." "${out}"
    ;;
esac

out=$(LANG="en_US.UTF-8" is_script_sourced "sh-helpers.sh" "sh-helpers.sh" 2>&1)
exit_code=$?
assert_status \
  "$(_lang_msg "is_script_sourced: tiesioginis vykdymas (en_US) grąžina kodą 1" \
    "is_script_sourced: direct execution (en_US) returns exit code 1")" \
  1 "${exit_code}"
message="$(_lang_msg "is_script_sourced: tiesioginio vykdymo pranešimas (lt_LT)" \
  "is_script_sourced: direct execution message (lt_LT)")"
case "${out}" in
  (*"cannot be executed directly"*)
    assert_equal "${message}" "ok" "ok"
    ;;
  (*)
    assert_equal "${message}" "Error: This file..." "${out}"
    ;;
esac

printf '\n=== %s ===\n\n' "$(_lang_msg "Rezultatai" "Results")"
printf "$(_lang_msg "Iš viso testų: %d | Pavyko: %d | Nepavyko: %d" "Total tests: %d | Passed: %d | Failed: %d")\n\n" \
  "${TESTS_TOTAL}" "${TESTS_PASSED}" "${TESTS_FAILED}"

if [ "${TESTS_FAILED}" -gt 0 ]; then
  exit 1
fi
exit 0
