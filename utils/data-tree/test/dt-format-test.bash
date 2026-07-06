#!/usr/bin/env bash

# shellcheck shell=bash

. "${APPS_LIB}/strict-mode.bash"
. ../lib/dt-format.bash

dt_assert() {
  test_no="$1"
  result="$2"
  expected="$3"
  if (( $# > 3 )) && [[ "$4" =~ ^-?[0-9]+$ ]] && (( $4 > 0 )); then
    printf "result:\n%s\n\n" "${result}" >&2
    printf "expected:\n%s\n\n"  "${expected}" >&2
  fi
  if [[ "${result}" != "${expected}" ]]; then
    printf '%s %s\n\n' 'FAILED' "${test_no}" >&2
    return 1
  fi
}

unformatted=$(cat <<STR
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

formatted="$(cat <<STR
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
)"

script_filename="${BASH_SOURCE[0]}"
sepline="$(printf '%.0s-' $(seq 1 ${#script_filename}))"
printf '\n%s\n%s\n%s\n' "${sepline}" "${script_filename}" "${sepline}" >&2

if dt_assert 1 "$(dt_beautify "${unformatted}")" "${formatted}" &&
   dt_assert 2 "$(dt_trim "${formatted}")" "${unformatted}"; then
  printf '\n%s\n' 'PASSED ALL' >&2
fi
