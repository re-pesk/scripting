#!/usr/bin/env bash
# shellcheck shell=bash
# shellcheck disable=SC2120

. "${APPS_LIB}/strict-mode.bash"
. ../lib/dt-parse-to-tree.bash

dt_assert() {
  test_no="$1"
  result="$2"
  expected="$3"
  if (( $# > 3 )) &&  (( $4 > 0 )); then
    printf "result:\n%s\n\n" "${result}" >&2
    printf "expected:\n%s\n\n"  "${expected}" >&2
  fi
  if [[ "${result}" != "${expected}" ]]; then
    printf '%s %s\n\n' 'FAILED' "${test_no}" >&2
    return 1
  fi
}

expected=$(cat <<STR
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

string_to_parse_1="$(cat <<STR
body( div#main@content( p( 'Sveiki!' ); img( .src = 'logo.png' ); p( 'Atsisveikinimas.' ); 'Tekstas' ); #anon_with_id( 'Anonimas su id.' ); @anon_with_class( 'Anonimas su klase.' ); ( 'Anonimas.' ); vardinis_elementas = p( 'Paaiškinimas.' ) )
STR
)"

string_to_parse_2="$(cat <<STR
body(
  div#main@content(
    p(
      'Sveiki!'
    )
    img(
      .src = 'logo.png'
    )
    p(
      'Atsisveikinimas.'
    )
    'Tekstas'
  )
  #anon_with_id(
    'Anonimas su id.'
  )
  @anon_with_class(
    'Anonimas su klase.'
  )
  (
    'Anonimas.'
  )
  vardinis_elementas = p(
    'Paaiškinimas.'
  )
)
STR
)"

string_to_parse_3="$(cat <<STR
body(
  div(
    #main
    @content
    p(
      'Sveiki!'
    )
    img(
      .src = 'logo.png'
    )
    p(
      'Atsisveikinimas.'
    )
    'Tekstas'
  )
  #anon_with_id(
    'Anonimas su id.'
  )
  @anon_with_class(
    'Anonimas su klase.'
  )
  (
    'Anonimas.'
  )
  vardinis_elementas = p(
    'Paaiškinimas.'
  )
)
STR
)"

string_to_parse_4="$(cat <<STR
body(
  div(
    .id = 'main'
    .class = 'content'
    p(
      'Sveiki!'
    )
    img(
      .src = 'logo.png'
    )
    p(
      'Atsisveikinimas.'
    )
    'Tekstas'
  )
  (
    .id = 'anon_with_id'
    'Anonimas su id.'
  )
  (
    .class = 'anon_with_class'
    'Anonimas su klase.'
  )
  (
    'Anonimas.'
  )
  vardinis_elementas = p(
    'Paaiškinimas.'
  )
)
STR
)"

string_to_parse_6=$(cat <<STR
  -a -ab --abc -b=5 -bc='labas' --bcd='rytas' vienas 2 'trys' "4"
STR
)

expected_2="$(cat <<STR
-a
-ab
--abc
-b=5
-bc='labas'
--bcd='rytas'
vienas
2
'trys'
"4"
STR
)"

expected_3="$(cat <<STR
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

script_filename="${BASH_SOURCE[0]}"
sepline="$(printf '%.0s-' $(seq 1 ${#script_filename}))"
printf '\n%s\n%s\n%s\n' "${sepline}" "${script_filename}" "${sepline}" >&2

# shellcheck disable=SC2046,SC2086
if dt_assert 1 "$(dt_parse_to_tree "${string_to_parse_1}")" "${expected}" &&
   dt_assert 2 "$(dt_parse_to_tree "${string_to_parse_2}")" "${expected}" &&
   dt_assert 3 "$(dt_parse_to_tree "${string_to_parse_3}")" "${expected}" &&
   dt_assert 4 "$(dt_parse_to_tree "${string_to_parse_4}")" "${expected}" &&
   dt_assert 5 "$(dt_parse_to_tree "${expected}")" "${expected}" &&
   dt_assert 6 "$(dt_parse_to_tree "${string_to_parse_6}")" "${expected_2}" &&
   dt_assert 7 "$(dt_args_to_tree -a -ab --abc -b=5 -bc="'labas'" --bcd="'rytas'" vienas 2 "'trys'" '"4"')" "${expected_3}" &&
   dt_assert 8 "$(dt_args_to_tree ${string_to_parse_6})" "${expected_3}" &&
   dt_assert 9 "$(dt_args_to_tree ${expected_2})" "${expected_3}"; then
  printf '\n%s\n' 'PASSED ALL' >&2
fi
