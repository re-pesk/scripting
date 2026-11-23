#!/usr/bin/env -S sh
# shellcheck disable=1090,1091,2016,2059

# Apsauginė APPS_LIB kintamojo egzistavimo patikra
# Safeguard check for the APPS_LIB variable
if [ -z "${APPS_LIB}" ]; then
  printf '%s\n' "$(case "${LANG%.*}" in
    (lt_LT) echo 'Klaida: Aplinkos kintamasis APPS_LIB nėra nustatytas!';;
    (*)     echo 'Error: Environment variable APPS_LIB is not set!';;
  esac)" >&2
  exit 1
fi

if [ ! -f "${APPS_LIB}/sh-init.sh" ]; then
  printf "$(case "${LANG%.*}" in
    (lt_LT) echo 'KLAIDA: Failas %s nerastas';;
    (*)     echo "ERROR: File %s not found";;
  esac)" "${APPS_LIB}/sh-init.sh" >&2
  exit 1
fi

. "${APPS_LIB}/sh-init.sh"

# Nustatome testų ir bibliotekos katalogus
# Determine test and library directories
case "$0" in
  (*/*) PROJECT_TEST_DIR="$(cd -P -- "${0%/*}" && pwd -P)" ;;
  (*)   PROJECT_TEST_DIR="$(pwd -P)" ;;
esac
PROJECT_LIB_DIR="$(cd -P -- "${PROJECT_TEST_DIR}/../lib" && pwd -P)"

TESTED_LIB="${PROJECT_LIB_DIR}/split-string.sh"

if [ ! -f "${TESTED_LIB}" ]; then
  lang_msg "lt_LT=KLAIDA: Failas %s nerastas" "*=ERROR: File %s not found" -- "${TESTED_LIB}" >&2
  exit 1
fi

. "${TESTED_LIB}"

# ==============================================================================
# AUTOMATINIS TESTAVIMO VARIKLIS (ATITINKANTIS POSIX)
# AUTOMATED TESTING ENGINE (POSIX COMPLIANT)
# ==============================================================================

# Tekstai išvedimui, atitinkantys sistemos LANG nuostatas
# Texts for output, corresponding to the system's LANG settings
test_str="$(lang_msg "lt_LT=Testas" "*=Test")"
call_str="$(lang_msg "lt_LT=Iškvietimas" "*=Call")"
output_str="$(lang_msg "lt_LT=Išvestis" "*=Output")"
edge_str="$(lang_msg "lt_LT=Kraštutinis atvejis" "*=Edge case")"
test_result_str="$(lang_msg "lt_LT=Testo rezultatas" "*=Test result")"
expected_str="$(lang_msg "lt_LT=Laukta" "*=Expected")"

# Globalieji testų skaitikliai
# Global test counters
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# Pagalbinės funkcijos testų rezultatams programiškai vertinti
# Argumentai: $1 = laukta, $2 = gauta
# Helper function to evaluate test results programmatically
# Arguments: $1 = Expected, $2 = Actual
assert_equals() {
  TOTAL_TESTS=$((TOTAL_TESTS + 1))
  expected="$1"
  actual="$2"

  if [ "${actual}" != "${expected}" ]; then
    printf '%s: %s\n' "${test_result_str}" '[ FAILED ]'
    printf '  %s (od -c):\n' "${expected_str}"
    printf '%s' "${expected}" | od -c | sed 's/^/    /'
    FAILED_TESTS=$((FAILED_TESTS + 1))
    return 0
  fi

  printf '%s: %s\n' "${test_result_str}" '[ OK ]'
  PASSED_TESTS=$((PASSED_TESTS + 1))
}

# --- TEST SUITES ---

ss_split_string_test_1() {
  printf '\n%s: %s\n' "${test_str}" 'ss_split_string_test_1\'
  # shellcheck disable=SC2016
  printf '%s: %s\n' "${call_str}" 'ss_split_string -j="${RS}" "POSIX"'
  actual=$(ss_split_string -j="${RS}" "POSIX")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected="P${RS}O${RS}S${RS}I${RS}X"
  assert_equals "${expected}" "${actual}"
}

ss_split_string_test_2() {
  printf '\n%s: %s\n' "${test_str}" 'ss_split_string_test_2'
  printf '%s: %s\n' "${call_str}" 'ss_split_string -delim="[IR]" -j="${RS}" "Vienas[IR]Du[IR]Trys"'
  actual=$(ss_split_string -delim="[IR]" -j="${RS}" "Vienas[IR]Du[IR]Trys")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected="Vienas${RS}Du${RS}Trys"
  assert_equals "${expected}" "${actual}"
}

ss_split_string_test_3() {
  printf '\n%s: %s\n' "${test_str}" 'ss_split_string_test_3'
  printf '%s: %s\n' "${call_str}" 'ss_split_string --delim="," -j="${RS}" "A,B,C"'
  actual=$(ss_split_string --delim="," -j="${RS}" "A,B,C")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected="A${RS}B${RS}C"
  assert_equals "${expected}" "${actual}"
}

ss_split_string_test_4() {
  printf '\n%s: %s (%s: %s)\n' "${test_str}" 'ss_split_string_test_4' "${edge_str}" \
    "$(lang_msg "lt_LT=tuščia pradinė eilutė" "*=Empty input string")"
  printf '%s: %s\n' "${call_str}" 'ss_split_string -j="${RS}" ""'
  actual=$(ss_split_string -j="${RS}" "")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected=""
  assert_equals "${expected}" "${actual}"
}

ss_split_string_test_5() {
  printf '\n%s: %s (%s: %s)\n' "${test_str}" 'ss_split_string_test_5' "${edge_str}" \
    "$(lang_msg "lt_LT=dalinimas po vieną raidę su pasirinktu jungimo simboliu" "*=Character split with custom text join")"
  printf '%s: %s\n' "${call_str}" 'ss_split_string -j="-" "SH"'
  actual=$(ss_split_string -j="-" "SH")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected="S-H"
  assert_equals "${expected}" "${actual}"
}

ss_normalize_indexes_test_1() {
  printf '\n%s: %s\n' "${test_str}" 'ss_normalize_indexes_test_1'
  printf '%s: %s\n' "${call_str}" 'ss_normalize_indexes -max=3 -j="${RS}" "1,-2,3"\n'
  actual=$(ss_normalize_indexes -max=3 -j="${RS}" "1,-2,3")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected="1${RS}2${RS}3"
  assert_equals "${expected}" "${actual}"
}

ss_normalize_indexes_test_2() {
  printf '\n%s: %s\n' "${test_str}" 'ss_normalize_indexes_test_2'
  printf '%s: %s\n' "${call_str}" 'ss_normalize_indexes --max=5 -j="${RS}" "1,-1"\n'
  actual=$(ss_normalize_indexes --max=5 -j="${RS}" "1,-1")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected="1${RS}5"
  assert_equals "${expected}" "${actual}"
}

ss_normalize_indexes_test_3() {
  printf '\n%s: %s\n' "${test_str}" 'ss_normalize_indexes_test_3'
  printf '%s: %s\n' "${call_str}" 'ss_normalize_indexes -m=4 -j="${RS}" "2,9,3"\n'
  actual=$(ss_normalize_indexes -m=4 -j="${RS}" "2,9,3")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected="2${RS}3"
  assert_equals "${expected}" "${actual}"
}

ss_normalize_indexes_test_4() {
  printf '\n%s: %s (%s: %s)\n' "${test_str}" 'ss_normalize_indexes_test_4' "${edge_str}" \
    "$(lang_msg "lt_LT=indeksas už ribos - per daug neigiamas" "*=Index out of bounds - too negative")"
  printf '%s: %s\n' "${call_str}" 'ss_normalize_indexes -max=3 -j="${RS}" "1,-5,3"\n'
  actual=$(ss_normalize_indexes -max=3 -j="${RS}" "1,-5,3")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected="1${RS}3"
  assert_equals "${expected}" "${actual}"
}

ss_normalize_indexes_test_5() {
  printf '\n%s: %s (%s: %s)\n' "${test_str}" 'ss_normalize_indexes_test_5' "${edge_str}" \
    "$(lang_msg "lt_LT=tuščia indeksų eilutė" "*=Empty index input string")"
  printf '%s: %s\n' "${call_str}" 'ss_normalize_indexes -max=3 -j="${RS}" ""\n'
  actual=$(ss_normalize_indexes -max=3 -j="${RS}" "")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected=""
  assert_equals "${expected}" "${actual}"
}

ss_filter_text_test_1() {
  printf '\n%s: %s\n' "${test_str}" 'ss_filter_text_test_1'
  printf '%s: %s\n' "${call_str}" 'ss_filter_text -delim="[IR]" -incl="1,3" -j="${RS}" "Vienas[IR]Du[IR]Trys[IR]Keturi"\n'
  actual=$(ss_filter_text -delim="[IR]" -incl="1,3" -j="${RS}" "Vienas[IR]Du[IR]Trys[IR]Keturi")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected="Vienas${RS}Trys"
  assert_equals "${expected}" "${actual}"
}

ss_filter_text_test_2() {
  printf '\n%s: %s\n' "${test_str}" 'ss_filter_text_test_2'
  printf '%s: %s\n' "${call_str}" 'ss_filter_text -delim="," -excl="-1" -j="${RS}" "A,B,C,D"\n'
  actual=$(ss_filter_text -delim="," -excl="-1" -j="${RS}" "A,B,C,D")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected="A${RS}B${RS}C"
  assert_equals "${expected}" "${actual}"
}

ss_filter_text_test_3() {
  printf '\n%s: %s\n' "${test_str}" 'ss_filter_text_test_3'
  printf '%s: %s\n' "${call_str}" 'ss_filter_text --incl="1,-1" -j="${RS}" "POSIX"\n'
  actual=$(ss_filter_text --incl="1,-1" -j="${RS}" "POSIX")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected="P${RS}X"
  assert_equals "${expected}" "${actual}"
}

ss_filter_text_test_4() {
  printf '\n%s: %s\n' "${test_str}" 'ss_filter_text_test_4'
  printf '%s: %s\n' "${call_str}" 'ss_filter_text -d="," -incl="1,2,3" -excl="2" -j="${RS}" "Jonas,Petras,Antanas,Linas"\n'
  actual=$(ss_filter_text -d="," -incl="1,2,3" -excl="2" -j="${RS}" "Jonas,Petras,Antanas,Linas")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected="Jonas${RS}Antanas"
  assert_equals "${expected}" "${actual}"
}

ss_filter_text_test_5() {
  printf '\n%s: %s (%s: %s)\n' "${test_str}" 'ss_filter_text_test_5' "${edge_str}" \
    "$(lang_msg "lt_LT=visi elementai išskirti" "*=All elements are excluded")"
  printf '%s: %s\n' "${call_str}" 'ss_filter_text -d="," -excl="1,2,3" -j="${RS}" "A,B,C"\n'
  actual=$(ss_filter_text -d="," -excl="1,2,3" -j="${RS}" "A,B,C")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected=""
  assert_equals "${expected}" "${actual}"
}

ss_filter_text_test_6() {
  printf '\n%s: %s (%s: %s)\n' "${test_str}" 'ss_filter_text_test_6' "${edge_str}" \
    "$(lang_msg  "lt_LT=pradinį tekstą sudaro tik skirtukas" "*=Input text contains only the delimiter")"
  printf '%s: %s\n' "${call_str}" 'ss_filter_text -d="[IR]" -incl="1,2" -j="${RS}" "[IR]"\n'
  actual=$(ss_filter_text -d="[IR]" -incl="1,2" -j="${RS}" "[IR]")
  printf '%s:\n' "${output_str}"; printf '%s' "${actual}" | od -c
  expected=""
  assert_equals "${expected}" "${actual}"
}


# ==============================================================================
# EXECUTE ALL TESTS
# ==============================================================================

title_pattern="%d. $(lang_msg 'lt_LT=FUNKCIJOS "%s" TESTAI' '*=TESTS FOR FUNCTION "%s"')"

printf '\n======================================================================\n'
printf "${title_pattern}" 1 "ss_split_string"
printf '\n======================================================================\n'
ss_split_string_test_1
ss_split_string_test_2
ss_split_string_test_3
ss_split_string_test_4
ss_split_string_test_5

printf '\n======================================================================\n'
printf "${title_pattern}" 2 "ss_normalize_indexes"
printf '\n======================================================================\n'
ss_normalize_indexes_test_1
ss_normalize_indexes_test_2
ss_normalize_indexes_test_3
ss_normalize_indexes_test_4
ss_normalize_indexes_test_5

printf '\n======================================================================\n'
printf "${title_pattern}" 3 "ss_filter_text"
printf '\n======================================================================\n'
ss_filter_text_test_1
ss_filter_text_test_2
ss_filter_text_test_3
ss_filter_text_test_4
ss_filter_text_test_5
ss_filter_text_test_6

# --- FINAL SUMMARY REPORT ---
 
result_pattern="$(lang_msg \
  'lt_LT=Iš viso įvykdyta: %d\nSėkmingai:        %d\nNesėkmingai:      %d' \
      '*=Total Executed: %d\nPassed:         %d\nFailed:         %d'
)"

printf '\n======================================================================\n'
printf  "$(lang_msg 'lt_LT=GALUTINĖ TESTŲ SUVESTINĖ' '*=FINAL TEST SUMMARY')"
printf '\n======================================================================\n'
printf "$result_pattern" "${TOTAL_TESTS}" "${PASSED_TESTS}" "${FAILED_TESTS}"
printf '\n======================================================================\n'

# Return standard POSIX exit status to the environment (CI/CD pipelines friendly)
if [ "${FAILED_TESTS}" -gt 0 ]; then
  printf '\nSome tests failed. Check the log above. Exit status: 1\n\n'
  exit 1
fi

printf '\nAll tests completed successfully. Exit status: 0\n\n'
exit 0
