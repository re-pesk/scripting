#!/usr/bin/env bash
#shellcheck shell=bash

. "${APPS_LIB}/strict-mode.bash"
. ../lib/dt-format.bash
. ../lib/dt-get-by-index.bash

dt_assert() (
  test_no="$1"
  data_string="$2"
  result="$3"
  expected="$4"
  if (( $# > 4 )) &&  (( $5 > 0 )); then
    printf "data_string:\n%s\n\n" "${data_string}" >&2
    printf "result:\n%s\n\n" "${result}" >&2
    printf "expected:\n%s\n\n"  "${expected}" >&2
  fi
  if [[ "${result}" != "${expected}" ]]; then
    printf '\n%s %s\n' 'FAILED' "${test_no}" >&2
    return 1
  fi
)

data_string_1=$(cat <<STR
body(
  div(
    .id='main'
    .class='content'
    p(
      'Sveiki!'
    )
    img(
      .src='logo.png'
    )
    p(
      'Atsisveikinimas.'
    )
    'Tekstas'
  )
  (
    .id='anon_with_id'
    'Anonimas su id.'
  )
  (
    .class='anon_with_class'
    'Anonimas su klase.'
  )
  (
    'Anonimas.'
  )
  vardinis_elementas=p(
    'Paaiškinimas.'
  )
)
STR
)

result_1="$(dt_get_by_index "${data_string_1}" \
"/1/1
/1/1/1
/1/1/1;/1/2/1
/1/1/3;/1/1/5
/1/5
/1/2;/1/3;/1/4" )"
expected_1="div(
.id='main'
.class='content'
p(
'Sveiki!'
)
img(
.src='logo.png'
)
p(
'Atsisveikinimas.'
)
'Tekstas'
)
.id='main'
.id='anon_with_id'
p(
'Atsisveikinimas.'
)
vardinis_elementas=p(
'Paaiškinimas.'
)
(
'Anonimas.'
)"

result_2="$(dt_get_by_index "${data_string_1}" "/1/2;/1/3;/1/4" )"
expected_2="(
'Anonimas.'
)"

data_string_2="$(cat <<STR
a=true
ab=true
abc=true
b=5
bc='labas'
bcd='rytas'
vienas
2
'trys'
"4"
STR
)"

result_3="$(dt_get_by_index "${data_string_2}" "/2
/3
/4" "/7" "/8" "/10" "/7;/9")"
expected_3="ab=true
abc=true
b=5
vienas
2
\"4\"
'trys'"

script_filename="${BASH_SOURCE[0]}"
sepline="$(printf '%.0s-' $(seq 1 ${#script_filename}))"
printf '\n%s\n%s\n%s\n' "${sepline}" "${script_filename}" "${sepline}" >&2


if dt_assert 1 "${data_string_1}" "${result_1}" "${expected_1}" &&
   dt_assert 2 "${data_string_1}" "${result_2}" "${expected_2}" &&
   dt_assert 3 "${data_string_2}" "${result_3}" "${expected_3}"; then
  printf '\n%s\n' 'PASSED ALL' >&2
fi
