#!/usr/bin/env -S sh

DEBUG=0

if [ "${DEBUG}" -eq 1 ]; then
  echo "REAL_PATH: ${REAL_PATH}" >&2
  echo "REAL_PATH_LIST: ${REAL_PATH_LIST}" >&2
fi

# ==============================================================================
# Failas: real-path-test.sh
# Aprašymas: Automatizuotas bibliotekos 'real-path.sh' testų rinkinys.
#            Tikrina vieno failo ir masinio apdorojimo funkcijas, klaidų kodus (1, 2)
#            bei RS (\036) skyriklių formatą.
#
# File: real-path-test.sh
# Description: Automated test suite for the 'real-path.sh' library.
#              Tests single-file and batch functions, exit codes (1, 2),
#              and RS (\036) delimiter formatting.
# ==============================================================================

# 1. Įterpiama 'sh-init.sh' biblioteka
# 1. Include 'sh-init.sh' library
# shellcheck source=SCRIPTDIR/../sh-init/lib/sh-init.sh
. "${APPS_LIB}/sh-init.sh"

# 1a. Tikrinama, ar įterpta 'sh-init.sh' biblioteka
# 1a. Check if the 'sh-init.sh' library is included
if [ "${SH_INIT}" != "true" ]; then
  _lang_msg "Klaida! 'real-path.sh' veikimui reikalinga biblioteka 'sh-init.sh'!\n" \
            "Error! The library 'sh-init.sh' is required for 'real-path.sh'!\n" >&2
  return 0 2>/dev/null || exit 1
fi

# 2. Randamas vykdomo failo kelias ir aplankas su bibliotekos failais
# 2. Find executable file path and the directory with libraty files.
RUNNING_SCRIPT="$0"
case "$0" in
  (*/*) REAL_PATH_TEST_DIR="$(cd -P -- "${0%/*}" && pwd -P)" ;;
  (*)   REAL_PATH_TEST_DIR="$(pwd -P)" ;;
esac
REAL_PATH_LIB_DIR="$(cd -P -- "${REAL_PATH_TEST_DIR}/../lib" && pwd -P)"

# 3. Apsauginė bibliotekos egzistavimo patikra
# 3. Safeguard check for library file existence
if [ ! -r "${REAL_PATH_LIB_DIR}/real-path.sh" ]; then
  lang_msg  "lt_LT=Klaida: Biblioteka '%s/%s' nerasta arba neperskaitoma!" \
            "en_US=Error: Library '%s/%s' not found or not readable!" \
            -- "${REAL_PATH_LIB_DIR}" "real-path.sh" >&2
  exit 1
fi


# 4. Apsauginė bibliotekos egzistavimo patikra
# 4. Safeguard check for library file existence
if [ ! -r "${REAL_PATH_LIB_DIR}/real-path-list.sh" ]; then
  lang_msg  "lt_LT=Klaida: Biblioteka '%s/%s' nerasta arba neperskaitoma!" \
            "en_US=Error: Library '%s/%s' not found or not readable!" \
            -- "${REAL_PATH_LIB_DIR}" "real-path-list.sh" >&2
  exit 1
fi

# 4. Įkeliama biblioteka REAL_PATH_LIB_DIR
# 4. Load the library via REAL_PATH_LIB_DIR
# shellcheck source-path=SCRIPTDIR/lib
{
  REAL_PATH="" . "${REAL_PATH_LIB_DIR}/real-path.sh"
  REAL_PATH_LIST="" . "${REAL_PATH_LIB_DIR}/real-path-list.sh"
}

# 5. Funkcija laikinai testavimo aplinkai su failais ir simbolinėmis nuorodomis kurti
# 5. Function to set up a temporary test environment with files and symbolic links
setup_test_env() {
  TEST_TEMP_DIR="${REAL_PATH_TEST_DIR}/laikinas_test_dir_"
  mkdir -p "${TEST_TEMP_DIR}/katalogas"
  cd "${TEST_TEMP_DIR}" || exit 1

  printf '%s\n' "Turinys" > "tikras_failas.txt"
  printf '%s\n' "Programa" > "katalogas/programa.sh"
  chmod +x "katalogas/programa.sh"

  ln -s "tikras_failas.txt" "nuoroda_1.txt"
  ln -s "nuoroda_1.txt" "nuoroda_grandine.txt"
  ln -s "nuoroda_1.txt" "bjaurus_ -> _pavadinimas.txt"
  ln -s "neegzistuojantis_tikslas.txt" "sugadinta_nuoroda.txt"
}

# 6. Funkcija laikinai testavimo aplinkai pašalinti
# 6. Function to clean up the temporary test environment
cleanup_test_env() {
  cd "${REAL_PATH_TEST_DIR}" || exit 1
  rm -rf "${TEST_TEMP_DIR}"
}

# 7. Bibliotekos, naudojamos testavimo scenarijuje
# 7. Test dependencies
# . "${APPS_LIB}/test-helpers.sh"

# ==============================================================================
# Patikros variklis (Assertion engine)
# ==============================================================================
TESTS_TOTAL=0
TESTS_PASSED=0
TESTS_FAILED=0

# Funkcija: assert_test
# Aprašymas: Palygina gautą ir lauktą reikšmes ir išėjimo kodus.
# Argumentai: $1 - Testo pavadinimas
#             $2 - Lauktas išėjimo kodas (expected_code)
#             $3 - Laukta reikšmė (expected_out)
#             $4 - Gautas kodas (actual_code)
#             $5 - Gauta reikšmė (actual_out)
# Function: assert_test
# Description: Compares the actual and expected values and exit codes.
# Arguments:  $1 - Test name
#             $2 - Expected exit code (expected_code)
#             $3 - Expected value (expected_out)
#             $4 - Actual exit code (actual_code)
#             $5 - Actual value (actual_out)
assert_test() {
  test_name="$1"
  expected_code="$2"
  expected_out="$3"
  actual_code="$4"
  actual_out="$5"

  TESTS_TOTAL=$((TESTS_TOTAL + 1))

  if [ "${actual_out}" = "${expected_out}" ] && [ "${actual_code}" -eq "${expected_code}" ]; then
    TESTS_PASSED=$((TESTS_PASSED + 1))
    printf '[PASS] %s\n' "${test_name}"
  else
    TESTS_FAILED=$((TESTS_FAILED + 1))
    # Pakeičiame RS (\036) į '|' kad klaidos pranešimas būtų įskaitomas
    vis_expected="$(printf '%s' "${expected_out}" | tr '\036' '|')"
    vis_actual="$(printf '%s' "${actual_out}" | tr '\036' '|')"
    printf '[FAIL] %s\n' "${test_name}" >&2
    printf '       %s: out="%s", code=%s\n' "$(lang_msg "lt_LT=Laukta" "en_US=Expected")" "${vis_expected}" "${expected_code}" >&2
    printf '       %s: out="%s", code=%s\n' "$(lang_msg "lt_LT=Gauta " "en_US=Actual  ")" "${vis_actual}" "${actual_code}" >&2
  fi
}

# Funkcija: print_summary
# Aprašymas: Išveda bendrą testų suvestinę ir grąžina kodą 0 (jei visi praėjo) arba 1.
# Function: print_summary
# Description: Prints the overall test summary and returns code 0 (if all passed) or 1.
print_summary() {
  printf -- '\n--------------------------------------------------------\n\n'
  lang_msg "lt_LT=Iš viso: %s | Sėkmingų: %s | Nesėkmingų: %s" "en_US=Total: %s | Passed: %s | Failed: %s" \
    -- "${TESTS_TOTAL}" "${TESTS_PASSED}" "${TESTS_FAILED}"

  if [ "${TESTS_FAILED}" -gt 0 ]; then
    lang_msg "lt_LT=REZULTATAS: %s" "en_US=RESULT: %s" -- "FAIL"
    echo ""
    return 1
  fi

  lang_msg "lt_LT=REZULTATAS: %s" "en_US=RESULT: %s" -- "PASS"
  echo
}

test_safeguards() {
  # 1. Tiesioginio paleidimo blokavimas (tikimasi kodo 1)
  # 1. Blocking direct execution (exit code 1 expected)
  ENV="${APPS_LIB}/sh-init.sh" sh -i "${REAL_PATH_LIB_DIR}/real-path.sh" >/dev/null 2>&1
  code=$?
  description="$(lang_msg "lt_LT=Saugiklis real-path.sh faile: tiesioginis paleidimas" "en_US=Safeguard in real-path.sh: direct execution")"
  assert_test "${description}" 1 "" "${code}" ""

  # 1. Tiesioginio paleidimo blokavimas (tikimasi kodo 1)
  # 1. Blocking direct execution (exit code 1 expected)
  ENV="${APPS_LIB}/sh-init.sh" sh -i "${REAL_PATH_LIB_DIR}/real-path-list.sh" >/dev/null 2>&1
  code=$?
  description="$(lang_msg "lt_LT=Saugiklis real-path-list.sh faile: tiesioginis paleidimas" "en_US=Safeguard in real-path-list.sh: direct execution")"
  assert_test "${description}" 1 "" "${code}" ""

  # 1a. Vykdymas įterpiant (tikimasi kodo 1)
  # 1a. Blocking direct execution (exit code 1 expected)
  sh -c '. "$1" && . "$2"' _ "${APPS_LIB}/sh-init.sh" "${REAL_PATH_LIB_DIR}/real-path.sh"
  code=$?
  description="$(lang_msg "lt_LT=Saugiklis: įterpimas" "en_US=Safeguard: including")"
  assert_test "${description}" 0 "" "${code}" ""

  # 2. Pakartotinio įkėlimo sustabdymas su DEBUG=1 (tikimasi kodo 0 ir pranešimo į stderr)
  # 2. Terminating duplicate sourcing with DEBUG=1 (exit code 0 and stderr message expected)
  # shellcheck source-path=SCRIPTDIR/lib
  err_out="$(DEBUG=1 . "${REAL_PATH_LIB_DIR}/real-path.sh" 2>&1)"
  code=$?
  # Tikriname tik tai, ar pranešimas nėra tuščias (pritaikyta lt_LT ir en_US)
  # Check only whether the message is non-empty (adapted for lt_LT and en_US)
  [ -n "${err_out}" ] && has_msg="yes" || has_msg="no"
  description="$(lang_msg "lt_LT=Saugiklis: pakartotinis įkėlimas (DEBUG=1)" "en_US=Safeguard: duplicate sourcing (DEBUG=1)")"
  assert_test "${description}" 0 "yes" "${code}" "${has_msg}"
}

test_real_path() {
  expected_file="${TEST_TEMP_DIR}/tikras_failas.txt"

  # 1. Sėkmingas nuorodos išrišimas su specialiais simboliais
  # 1. Successful symlink resolution with special characters
  out="$(real_path "bjaurus_ -> _pavadinimas.txt")"
  code=$?
  description="$(lang_msg "lt_LT=real_path: nuoroda su specialiais simboliais" "en_US=real_path: symlink with special characters")"
  assert_test "${description}" 0 "${expected_file}" "${code}" "${out}"

  # 2. Sugadinta nuoroda (tikimasi tuščios išvesties ir kodo 1)
  # 2. Broken symlink (empty output and exit code 1 expected)
  out="$(real_path "sugadinta_nuoroda.txt" 2>/dev/null)"
  code=$?
  description="$(lang_msg "lt_LT=real_path: sugadinta nuoroda" "en_US=real_path: broken symlink")"
  assert_test "${description}" 1 "" "${code}" "${out}"

  # 3. Trūkstamas argumentas (tikimasi kodo 2)
  # 3. Missing argument (exit code 2 expected)
  out="$(real_path 2>/dev/null)"
  code=$?
  description="$(lang_msg "lt_LT=real_path: be argumentų" "en_US=real_path: without arguments")"
  assert_test "${description}" 2 "" "${code}" "${out}"
}

test_real_dir() {
  # 1. Sėkmingas katalogo kelio išgavimas
  # 1. Successful directory path extraction
  out="$(real_dir "nuoroda_grandine.txt")"
  code=$?
  description="$(lang_msg "lt_LT=real_dir: nuorodų grandinė" "en_US=real_dir: symlink chain")"
  assert_test "${description}" 0 "${TEST_TEMP_DIR}" "${code}" "${out}"

  # 2. Nerastas failas (tikimasi kodo 1)
  # 2. Missing file (exit code 1 expected)
  out="$(real_dir "nerastas.txt" 2>/dev/null)"
  code=$?
  description="$(lang_msg "lt_LT=real_dir: nerastas failas" "en_US=real_dir: missing file")"
  assert_test "${description}" 1 "" "${code}" "${out}"
}

test_batch_functions() {
  expected_file="${TEST_TEMP_DIR}/tikras_failas.txt"

  # 1. real_path_map: pirmas nerastas, antras rastas, trečias sugadintas
  # 1. real_path_map: first missing, second found, third broken
  out="$(real_path_map "nerastas1.txt" "tikras_failas.txt" "sugadinta_nuoroda.txt" 2>/dev/null)"
  code=$?
  expected="nerastas1.txt:${RS}tikras_failas.txt:${expected_file}${RS}sugadinta_nuoroda.txt:"
  description="$(lang_msg "lt_LT=real_path_map: dalinė sėkmė ir RS skyrikliai" "en_US=real_path_map: partial success and RS delimiters")"
  assert_test "${description}" 1 "${expected}" "${code}" "${out}"

  # 2. real_path_list_by_key: esamas raktas + nerastas raktas pabaigoje
  # 2. real_path_list_by_key: existing key + missing key at the end
  map_data="$(real_path_map "tikras_failas.txt" "nuoroda_1.txt")"
  out="$(real_path_list_by_key "${map_data}" "tikras_failas.txt" "neegzistuojantis.txt" 2>/dev/null)"
  code=$?
  expected="${expected_file}${RS}"
  description="$(lang_msg "lt_LT=real_path_list_by_key: tuščia reikšmė pabaigoje" "en_US=real_path_list_by_key: empty value at the end")"
  assert_test "${description}" 1 "${expected}" "${code}" "${out}"

  # 3. real_path_list: nerasti failai pradžioje ir pabaigoje
  # 3. real_path_list: missing files at the start and end
  out="$(real_path_list "nerastas_pradzioje.txt" "tikras_failas.txt" "nerastas_gale.txt" 2>/dev/null)"
  code=$?
  expected="${RS}${expected_file}${RS}"
  description="$(lang_msg "lt_LT=real_path_list: tušti įrašai kraštuose" "en_US=real_path_list: empty records at the edges")"
  assert_test "${description}" 1 "${expected}" "${code}" "${out}"

  # 4. real_dir_list: keli failai su tuščiu įrašu viduryje
  # 4. real_dir_list: multiple files with an empty record in the middle
  out="$(real_dir_list "tikras_failas.txt" "nerastas.txt" "bjaurus_ -> _pavadinimas.txt" 2>/dev/null)"
  code=$?
  expected="${TEST_TEMP_DIR}${RS}${RS}${TEST_TEMP_DIR}"
  description="$(lang_msg "lt_LT=real_dir_list: katalogų sąrašas su klaida viduryje" "en_US=real_dir_list: directory list with an error in the middle")"
  assert_test "${description}" 1 "${expected}" "${code}" "${out}"
}

# ==============================================================================
# Testas: test_fallback_modes
# Aprašymas: Tikrina kelio išrišimą imituojant aplinką be 'realpath' ir/arba
#            'readlink' įrankių (per REAL_PATH_HAS_REALPATH ir REAL_PATH_HAS_READLINK).
#
# Test: test_fallback_modes
# Description: Tests path resolution simulating an environment without 'realpath'
#              and/or 'readlink' tools (via REAL_PATH_HAS_REALPATH and REAL_PATH_HAS_READLINK).
# ==============================================================================
test_fallback_modes() {
  expected_file="${TEST_TEMP_DIR}/tikras_failas.txt"

  # 0. Režimas su 'realpath' (tikrina real_path su nuorodų grandine)
  # Mode with 'realpath' (tests real_path with symlink chain)
  out="$(REAL_PATH_HAS_REALPATH=0 REAL_PATH_HAS_READLINK=0 real_path "bjaurus_ -> _pavadinimas.txt")"
  code=$?
  assert_test "Fallback (realpath): $(lang_msg "lt_LT=nuoroda su ' -> ' pavadinime" "en_US=symlink with ' -> ' in name")" 0 "${expected_file}" "${code}" "${out}"

  # 1. Režimas be 'realpath', bet su 'readlink' (tikrina real_path su nuorodų grandine)
  # Mode without 'realpath', but with 'readlink' (tests real_path with symlink chain)
  out="$(REAL_PATH_HAS_REALPATH=1 REAL_PATH_HAS_READLINK=0 real_path "bjaurus_ -> _pavadinimas.txt")"
  code=$?
  assert_test "Fallback (readlink): $(lang_msg "lt_LT=nuoroda su ' -> ' pavadinime" "en_US=symlink with ' -> ' in name")" 0 "${expected_file}" "${code}" "${out}"

  # 2. Režimas be 'realpath' ir be 'readlink' (tikrina gryną 'ls -ld' su specialiais simboliais)
  # Mode without 'realpath' and without 'readlink' (tests pure 'ls -ld' with special chars)
  out="$(REAL_PATH_HAS_REALPATH=1 REAL_PATH_HAS_READLINK=1 real_path "bjaurus_ -> _pavadinimas.txt")"
  code=$?
  assert_test "Fallback (ls -ld): $(lang_msg "lt_LT=nuoroda su ' -> ' pavadinime" "en_US=symlink with ' -> ' in name")"  0 "${expected_file}" "${code}" "${out}"

  # 3. Masinis apdorojimas (real_path_list) be 'realpath' ir be 'readlink'
  # Batch processing (real_path_list) without 'realpath' and without 'readlink'
  out="$(REAL_PATH_HAS_REALPATH=1 REAL_PATH_HAS_READLINK=1 real_path_list "bjaurus_ -> _pavadinimas.txt" "sugadinta_nuoroda.txt" 2>/dev/null)"
  code=$?
  expected="${expected_file}${RS}"
  assert_test "Fallback (ls -ld): $(lang_msg "lt_LT=masinis sąrašas ir sugadinta nuoroda" "en_US=batch list and broken symlink")" 1 "${expected}" "${code}" "${out}"
}


# ==============================================================================
# Testų vykdymas / Execution of tests
# ==============================================================================
run_all_tests() {
  printf '\n=== %s ===\n\n' "$(lang_msg "lt_LT=PRADEDAMI TESTAI" "en_US=STARTING TESTS")"
  setup_test_env

  test_safeguards
  test_real_path
  test_real_dir
  test_batch_functions
  test_fallback_modes

  cleanup_test_env
  print_summary
}

run_all_tests
