#!/usr/bin/env -S sh
# shellcheck shell=sh

CURRENT_SCRIPT="$0"

# 1. Įterpiama 'sh-helpers.sh' biblioteka
# 1. Include 'sh-helpers.sh' library
# shellcheck source=SCRIPTDIR/../sh-helpers/lib/sh-helpers.sh
. "${APPS_LIB}/sh-helpers.sh"

# 1a. Tikrinama, ar įterpta 'sh-helpers.sh' biblioteka
# 1a. Check if the 'sh-helpers.sh' library is included
if [ "${SH_HELPERS}" != "true" ]; then
  case "${LANG%%.*}" in
    (lt_LT) printf "Klaida! '%s' veikimui reikalinga biblioteka 'sh-helpers.sh'!\n" "${CURRENT_SCRIPT}" >&2 ;;
    (*)     printf "Error! The library 'sh-helpers.sh' is required for '%s'!\n" "${CURRENT_SCRIPT}'!\n" "${CURRENT_SCRIPT}" >&2 ;;
  esac
  return 1 2>/dev/null || exit 1
fi

# 2. Randamas vykdomo failo kelias ir aplankas su bibliotekos failais
# 2. Find executable file path and the directory with library files
case "$0" in
  (*/*) PATH_NAMES_TEST_DIR="$(cd -P -- "${0%/*}" && pwd -P)" ;;
  (*)   PATH_NAMES_TEST_DIR="$(pwd -P)" ;;
esac
PATH_NAMES_LIB_DIR="$(cd -P -- "${PATH_NAMES_TEST_DIR}/../lib" && pwd -P)"

# 3. Apsauginė bibliotekos 'path-names.sh' egzistavimo patikra
# 3. Safeguard check for 'path-names.sh' library existence
if [ ! -r "${PATH_NAMES_LIB_DIR}/path-names.sh" ]; then
  lang_msg "lt_LT=Klaida: Biblioteka '%s/%s' nerasta arba neperskaitoma!" \
           "*=Error: Library '%s/%s' not found or not readable!" \
           -- "${PATH_NAMES_LIB_DIR}" "path-names.sh" >&2
  exit 1
fi

# 4. Apsauginė bibliotekos 'path-names-list.sh' egzistavimo patikra
# 4. Safeguard check for 'path-names-list.sh' library existence
if [ ! -r "${PATH_NAMES_LIB_DIR}/path-names-list.sh" ]; then
  lang_msg "lt_LT=Klaida: Biblioteka '%s/%s' nerasta arba neperskaitoma!" \
           "*=Error: Library '%s/%s' not found or not readable!" \
           -- "${PATH_NAMES_LIB_DIR}" "path-names-list.sh" >&2
  exit 1
fi

# 5. Įkeliamos bibliotekos iš PATH_NAMES_LIB_DIR
# 5. Load libraries from PATH_NAMES_LIB_DIR
# shellcheck source-path=SCRIPTDIR/lib
{
  PATH_NAMES="" . "${PATH_NAMES_LIB_DIR}/path-names.sh"
  PATH_NAMES_LIST="" . "${PATH_NAMES_LIB_DIR}/path-names-list.sh"
}

unset CURRENT_SCRIPT PATH_NAMES_LIB_DIR PATH_NAMES_TEST_DIR

#=====================================================================================
# Funkcija:    _assert_ok
# Aprašymas:   Tikrina, ar komanda baigiasi kodu 0 ir išveda tikslią laukiamą eilutę.
# Naudojimas:  _assert_ok <aprašymas> <laukiama_išvestis> <komanda> [<arg>...]
#
# Function:    _assert_ok
# Description: Asserts exit code 0 and exact stdout match.
# Usage:       _assert_ok <description> <expected_stdout> <command> [<arg>...]
#=====================================================================================
_assert_ok() {
  if [ "$#" -lt 4 ]; then
    failed=$((failed + 1))
    lang_msg  "lt_LT=KLAIDA! '_assert_ok' trūksta argumentų!" \
              "*=ERROR! '_assert_ok' is missing arguments!" >&2
    return 2
  fi
  
  desc="$1: $(lang_msg "lt_LT=$2" "*=$3")"
  expected_message="$4"
  shift 4

  if [ "$#" -lt 1 ]; then
    failed=$((failed + 1))
    lang_msg  "lt_LT=KLAIDA! '_assert_ok' trūksta argumentų!" \
              "*=ERROR! '_assert_ok' is missing arguments!" >&2
    return 2
  fi

  actual_message="$("$@" 2>/dev/null)"
  exit_code=$?

  if [ "${exit_code}" -ne 0 ] || [ "${actual_message}" != "${expected_message}" ]; then
    failed=$((failed + 1))
    lang_msg "lt_LT=[FAIL] %s:\n  tikėtasi exit_code=0 ir msg=[%s],\n  gauta exit_code=%d, msg=[%s]" \
             "*=[FAIL] %s:\n  expected exit_code=0 and msg=[%s],\n  got exit_code=%d, msg=[%s]" \
             -- "${desc}" "${expected_message}" "${exit_code}" "${actual_message}" >&2
    return 0
  fi

  passed=$((passed + 1))
  lang_msg "lt_LT=[PASS] %s" \
           "*=[PASS] %s" \
           -- "${desc}" >&2
}

#=====================================================================================
# Funkcija:    _assert_fail
# Aprašymas:   Tikrina, ar komanda baigiasi laukiamu klaidos kodu ir parašo pranešimą
#              į stderr tiek lietuvių (LANG=lt_LT.UTF-8), tiek anglų (LANG=C) kalba.
# Naudojimas:  _assert_fail <aprašymas> <kodas> <lt_pranešimas> <en_pranešimas> <komanda> [<arg>...]
#
# Function:    _assert_fail
# Description: Asserts expected non-zero exit code and exact error messages on stderr
#              for both Lithuanian (LANG=lt_LT.UTF-8) and English (LANG=C).
# Usage:       _assert_fail <description> <code> <lt_stderr> <en_stderr> <command> [<arg>...]
#=====================================================================================
_assert_fail() {
  if [ "$#" -lt 6 ]; then
    failed=$((failed + 1))
    lang_msg  "lt_LT=KLAIDA! '_assert_fail' trūksta argumentų!" \
              "*=ERROR! '_assert_fail' is missing arguments!" >&2
    return 2
  fi

  desc="$1: $(lang_msg "lt_LT=$2" "*=$3")"
  expected_code="$4"
  expected_msg_lt="$5"
  expected_msg_en="$6"
  shift 6

  if [ "$#" -lt 1 ]; then
    failed=$((failed + 1))
    lang_msg  "lt_LT=KLAIDA! '_assert_fail' trūksta argumentų!" \
              "*=ERROR! '_assert_fail' is missing arguments!" >&2
    return 2
  fi

  actual_message="$(LANG="lt_LT.UTF-8" "$@" 2>&1 >/dev/null)"
  exit_code=$?

  if [ "${exit_code}" -ne "${expected_code}" ] || [ "${actual_message}" != "${expected_msg_lt}" ]; then
    failed=$((failed + 1))
    lang_msg "lt_LT=[FAIL] %s (lt_LT):\n  tikėtasi exit_code=%d ir err=[%s],\n  gauta exit_code=%d, err=[%s]" \
             "*=[FAIL] %s (lt_LT):\n  expected exit_code=%d and err=[%s],\n  got exit_code=%d, err=[%s]" \
             -- "${desc}" "${expected_code}" "${expected_msg_lt}" "${exit_code}" "${actual_message}" >&2
    return 0
  fi

  actual_message="$(LANG="C" "$@" 2>&1 >/dev/null)"
  exit_code=$?

  if [ "${exit_code}" -ne "${expected_code}" ] || [ "${actual_message}" != "${expected_msg_en}" ]; then
    failed=$((failed + 1))
    lang_msg "lt_LT=[FAIL] %s (en):\n  tikėtasi exit_code=%d ir err=[%s],\n  gauta exit_code=%d, err=[%s]" \
             "*=[FAIL] %s (en):\n  expected exit_code=%d and err=[%s],\n  got exit_code=%d, err=[%s]" \
             -- "${desc}" "${expected_code}" "${expected_msg_en}" "${exit_code}" "${actual_message}" >&2
    return 0
  fi

  passed=$((passed + 1))
  lang_msg "lt_LT=[PASS] %s" \
           "*=[PASS] %s" \
           -- "${desc}" >&2
}

#=====================================================================================
# Funkcija:    _test_single_path_ok
# Aprašymas:   Tikrina sėkmingus vieno kelio funkcijų (parent_name, base_name)
#              scenarijus.
#
# Function:    _test_single_path_ok
# Description: Tests successful scenarios for single-path functions (parent_name,
#              base_name).
#=====================================================================================
_test_single_path_ok() {

  _assert_ok "parent" "įprastas kelias" "normal path" \
    "/usr/local/bin" \
    parent_name "/usr/local/bin/script.sh"

  _assert_ok "parent" "katalogas su '/' gale" "directory with trailing '/'" \
    "/abc" \
    parent_name "/abc/bcd/"

  _assert_ok "parent" "failas šaknyje" "file in root" \
    "/" \
    parent_name "/failas.txt"

  _assert_ok "parent" "tik failo vardas" "bare filename" \
    "." \
    parent_name "failas.txt"

  _assert_ok "parent" "pasikartojantys '/'" "repeated '/'" \
    "///kelias" \
    parent_name "///kelias///failas///"

  _assert_ok "parent" "šaknis '/'" "root '/'" \
    "/" \
    parent_name "/"

  _assert_ok "parent" "keli '///'" "multiple '///'" \
    "/" \
    parent_name "///"

  _assert_ok "parent" "vienišas '-'" "standalone '-'" \
    "." \
    parent_name "-"

  _assert_ok "parent" "kelias po '--'" "path after '--'" \
    "." \
    parent_name -- "--keistas"

  _assert_ok "base" "įprastas kelias" "normal path" \
    "script.sh" \
    base_name "/usr/local/bin/script.sh"

  _assert_ok "base" "katalogas su '/' gale" "directory with trailing '/'" \
    "bcd" \
    base_name "/abc/bcd/"

  _assert_ok "base" "pasikartojantys '/'" "repeated '/'" \
    "failas" \
    base_name "///kelias///failas///"

  _assert_ok "base" "paslėptas failas" "dotfile" \
    ".sh" \
    base_name ".sh"

  _assert_ok "base" "vienišas '-'" "standalone '-'" \
    "-" \
    base_name "-"

  _assert_ok "base" "'-s=' po '--'" "'-s=' after '--'" \
    "-s=.txt" \
    base_name -- "-s=.txt"

  _assert_ok "base" "'-x' po '--'" "'-x' after '--'" \
    "-x" \
    base_name -- "-x"
}

#=====================================================================================
# Funkcija:    _test_list_path_ok
# Aprašymas:   Tikrina sėkmingus kelių sąrašo funkcijų (parent_name_list,
#              base_name_list) scenarijus.
#
# Function:    _test_list_path_ok
# Description: Tests successful scenarios for list functions (parent_name_list,
#              base_name_list).
#=====================================================================================
_test_list_path_ok() {

  _assert_ok "parent_list" "keli argumentai su numatytuoju ':'" "multiple args with default ':'" \
    "/abc:/var/log" \
    parent_name_list "/abc/bcd/" "/var/log/syslog"

  _assert_ok "parent_list" "keli argumentai ir '-d'" "multiple args and '-d'" \
    "/abc|/var/log" \
    parent_name_list -d="|" "/abc/bcd/" "/var/log/syslog"

  _assert_ok "parent_list" "'--delim' su '='" "'--delim' with '='" \
    "/a;/b" \
    parent_name_list --delim=";" "/a/1" "/b/2"

  _assert_ok "parent_list" "'-delim' su '='" "'-delim' with '='" \
    "/a,/b" \
    parent_name_list -delim="," "/a/1" "/b/2"

  _assert_ok "parent_list" "kelias po '--'" "path after '--'" \
    ".:/a" \
    parent_name_list -- "--keistas" "/a/b"

  _assert_ok "base_list" "keli keliai su numatytuoju ':'" "multiple paths with default ':'" \
    "script.sh:.sh" \
    base_name_list "/usr/local/bin/script.sh" ".sh"

  _assert_ok "base_list" "'-delim' su tarpu" "'-delim' with space" \
    "a.txt, b.txt" \
    base_name_list -delim=", " "/tmp/a.txt" "/tmp/b.txt"

  _assert_ok "base_list" "kelias su glob simboliais" "path with glob characters" \
    "a*.txt:b*.txt" \
    base_name_list "/tmp/a*.txt" "/tmp/b*.txt"
}

#=====================================================================================
# Funkcija:    _test_path_errors
# Aprašymas:   Tikrina netinkamų kelio operandų atvejus (grąžinimo kodas 1).
#
# Function:    _test_path_errors
# Description: Tests invalid path operand cases (exit status 1).
#=====================================================================================
_test_path_errors() {

  _assert_fail "parent" "tuščia eilutė grąžina 1" "empty string returns 1" \
    1 \
    "KLAIDA! Veiksena parent: tuščias kelias" \
    "ERROR! Mode parent: empty path" \
    parent_name ""

  _assert_fail "base" "tuščia eilutė grąžina 1" "empty string returns 1" \
    1 \
    "KLAIDA! Veiksena base: tuščias kelias" \
    "ERROR! Mode base: empty path" \
    base_name ""

  _assert_fail "base" "šaknis '/' grąžina 1" "root '/' returns 1" \
    1 \
    'KLAIDA! Veiksena base: kelias "/" neturi segmento pavadinimo' \
    'ERROR! Mode base: path "/" has no component name' \
    base_name "/"

  _assert_fail "base" "keli '///' grąžina 1" "multiple '///' returns 1" \
    1 \
    'KLAIDA! Veiksena base: kelias "///" neturi segmento pavadinimo' \
    'ERROR! Mode base: path "///" has no component name' \
    base_name "///"

  _assert_fail "parent_list" "mišrūs geri ir tušti keliai nutraukia darbą" "mixed valid and empty paths abort" \
    1 \
    "KLAIDA! Veiksena parent: tuščias kelias" \
    "ERROR! Mode parent: empty path" \
    parent_name_list -d=":" "/abc/bcd/" "" "/var/log/syslog"

  _assert_fail "base_list" "mišrūs geri ir netinkami keliai nutraukia darbą" "mixed valid and invalid paths abort" \
    1 \
    'KLAIDA! Veiksena base: kelias "/" neturi segmento pavadinimo' \
    'ERROR! Mode base: path "/" has no component name' \
    base_name_list -d=", " "/tmp/a" "/" "/tmp/b"
}

#=====================================================================================
# Funkcija:    _test_invocation_errors
# Aprašymas:   Tikrina neteisingo funkcijų iškvietimo atvejus (grąžinimo kodas 2).
#
# Function:    _test_invocation_errors
# Description: Tests invalid function invocation cases (exit status 2).
#=====================================================================================
_test_invocation_errors() {

  _assert_fail "parent" "be kelių argumentų grąžina 2" "missing path returns 2" \
    2 \
    "KLAIDA! Veiksena parent: nenurodytas kelias" \
    "ERROR! Mode parent: missing path operand" \
    parent_name

  _assert_fail "parent" "daugiau nei vienas kelias grąžina 2" "more than one path returns 2" \
    2 \
    "KLAIDA! Veiksena parent: galima nurodyti tik vieną kelią" \
    "ERROR! Mode parent: only one path operand is allowed" \
    parent_name "/a/b" "/c/d"

  _assert_fail "parent" "'--delim' nepriimamas" "'--delim' rejected" \
    2 \
    "KLAIDA! Veiksena parent: nežinoma parinktis -d=:" \
    "ERROR! Mode parent: unknown option -d=:" \
    parent_name -d=":" "/a/b"

  _assert_fail "base" "be kelių argumentų grąžina 2" "missing path returns 2" \
    2 \
    "KLAIDA! Veiksena base: nenurodytas kelias" \
    "ERROR! Mode base: missing path operand" \
    base_name --

  _assert_fail "base" "daugiau nei vienas kelias grąžina 2" "more than one path returns 2" \
    2 \
    "KLAIDA! Veiksena base: galima nurodyti tik vieną kelią" \
    "ERROR! Mode base: only one path operand is allowed" \
    base_name "/a/b" "/c/d"

  _assert_fail "base" "'--delim' nepriimamas" "'--delim' rejected" \
    2 \
    "KLAIDA! Veiksena base: nežinoma parinktis --delim=:" \
    "ERROR! Mode base: unknown option --delim=:" \
    base_name --delim=":" "/a/b"

  _assert_fail "base" "'--suffix' nepriimamas" "'--suffix' rejected" \
    2 \
    "KLAIDA! Veiksena base: nežinoma parinktis --suffix=.sh" \
    "ERROR! Mode base: unknown option --suffix=.sh" \
    base_name --suffix=".sh" "/a/b.sh"

  _assert_fail "base" "'--compat' nepriimamas" "'--compat' rejected" \
    2 \
    "KLAIDA! Veiksena base: nežinoma parinktis --compat=gnu" \
    "ERROR! Mode base: unknown option --compat=gnu" \
    base_name --compat=gnu "/a/b"

  _assert_fail "parent_list" "be kelių argumentų grąžina 2" "missing paths returns 2" \
    2 \
    "KLAIDA! Veiksena parent_list: nenurodytas nė vienas kelias" \
    "ERROR! Mode parent_list: missing path operands" \
    parent_name_list -d=":"

  _assert_fail "base_list" "be kelių argumentų grąžina 2" "missing paths returns 2" \
    2 \
    "KLAIDA! Veiksena base_list: nenurodytas nė vienas kelias" \
    "ERROR! Mode base_list: missing path operands" \
    base_name_list --

  _assert_fail "parent" "nežinoma ilgoji parinktis" "unknown long option" \
    2 \
    "KLAIDA! Veiksena parent: nežinoma parinktis --unknown" \
    "ERROR! Mode parent: unknown option --unknown" \
    parent_name --unknown "/a/b"

  _assert_fail "base" "nežinoma ilgoji parinktis" "unknown long option" \
    2 \
    "KLAIDA! Veiksena base: nežinoma parinktis --unknown" \
    "ERROR! Mode base: unknown option --unknown" \
    base_name --unknown "/a/b"

  _assert_fail "parent_list" "nežinoma parinktis" "unknown option" \
    2 \
    "KLAIDA! Veiksena parent_list: nežinoma parinktis -x" \
    "ERROR! Mode parent_list: unknown option -x" \
    parent_name_list -x "/a/b"

  _assert_fail "base_list" "nežinoma parinktis" "unknown option" \
    2 \
    "KLAIDA! Veiksena base_list: nežinoma parinktis -x=1" \
    "ERROR! Mode base_list: unknown option -x=1" \
    base_name_list -x=1 "/a/b"

  _assert_fail "base_list" "'--suffix' neleidžiama" "'--suffix' not allowed" \
    2 \
    "KLAIDA! Veiksena base_list: nežinoma parinktis --suffix=.sh" \
    "ERROR! Mode base_list: unknown option --suffix=.sh" \
    base_name_list --suffix=".sh" "/a/b.sh"

  _assert_fail "base_list" "'--compat' neleidžiama" "'--compat' not allowed" \
    2 \
    "KLAIDA! Veiksena base_list: nežinoma parinktis --compat=gnu" \
    "ERROR! Mode base_list: unknown option --compat=gnu" \
    base_name_list --compat=gnu "/a/b"

  _assert_fail "parent_list" "'--delim' be '='" "'--delim' missing '='" \
    2 \
    "KLAIDA! Parinkčiai --delim trūksta reikšmės (=...)" \
    "ERROR! Option --delim requires a value (=...)" \
    parent_name_list --delim "/a/b"

  _assert_fail "parent_list" "'-delim' be '='" "'-delim' missing '='" \
    2 \
    "KLAIDA! Parinkčiai -delim trūksta reikšmės (=...)" \
    "ERROR! Option -delim requires a value (=...)" \
    parent_name_list -delim "/a/b"

  _assert_fail "parent_list" "'-d' be '='" "'-d' missing '='" \
    2 \
    "KLAIDA! Parinkčiai -d trūksta reikšmės (=...)" \
    "ERROR! Option -d requires a value (=...)" \
    parent_name_list -d "/a/b"

  _assert_fail "base_list" "'--delim' be '='" "'--delim' missing '='" \
    2 \
    "KLAIDA! Parinkčiai --delim trūksta reikšmės (=...)" \
    "ERROR! Option --delim requires a value (=...)" \
    base_name_list --delim "/a/b"

  _assert_fail "base_list" "'-d' be '='" "'-d' missing '='" \
    2 \
    "KLAIDA! Parinkčiai -d trūksta reikšmės (=...)" \
    "ERROR! Option -d requires a value (=...)" \
    base_name_list -d "/a/b"
}

#=====================================================================================
# Funkcija:    run_path_tests
# Aprašymas:   Paleidžia visus testų rinkinius ir išveda suvestinę. Grąžina 0, jei
#              visi testai sėkmingi, kitaip 1.
#
# Function:    run_path_tests
# Description: Executes all test suites and prints a summary. Returns 0 when all
#              tests pass, otherwise 1.
#=====================================================================================
run_path_tests() (
  passed=0
  failed=0

  _test_single_path_ok
  _test_list_path_ok
  _test_path_errors
  _test_invocation_errors

  lang_msg "lt_LT=\nIš viso: %d sėkmingų, %d nepavykusių\n" \
           "*=\nTotal: %d passed, %d failed\n" \
           -- "${passed}" "${failed}"
  [ "${failed}" -eq 0 ]
)

run_path_tests
