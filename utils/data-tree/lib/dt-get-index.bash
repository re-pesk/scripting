# shellcheck shell=bash

. "${APPS_LIB}/strict-mode.bash"

DEBUG=0

dt_get_index() (
  local input_data=""
  input_data="$1"
  shift

  local -a queries=()
  queries=("$@")
  # echo "queries: ${queries[*]}" >&2

  result=""
  for query in "${queries[@]}"; do
    local count_elements=0
    ((DEBUG > 0)) && printf '\n\x1B[32m%s\x1B[39m' '----------------------' >&2
    ((DEBUG > 0)) && printf "\n\x1B[32mquery \"%s\"\x1B[39m:" "${query}" >&2
    local i=0
    while read -r line || [[ -n "${line}" ]]; do
      ((i += 1))
      # shellcheck disable=SC2254
      case "${line}" in
        (${query})
          ((count_elements += 1))
          ((DEBUG > 0)) && printf "\x1B[32m %s\x1B[39m" "${i}" >&2
          ;;
      esac
    done <<< "${input_data}"
    ((DEBUG > 0)) && printf '\n\x1B[32mcount: %s\x1B[39m\n' "${count_elements}" >&2

    local -a idx_arr=()
    local line_no=0
    local found_elements=0
    local query_results=""
    local i=0
    ((DEBUG > 0)) && echo "" >&2
    while read -r line || [[ -n "${line}" ]]; do
      ((i += 1))
      ((DEBUG > 0)) && printf "\x1B[32m%s \"%s\"\x1B[39m\n" "${i}" "${line}" >&2
      ((line_no += 1))
      ((DEBUG > 0)) && printf 'idx_arr: %s\nitem_no: %s\n' "${idx_arr[*]}" "${line_no}" >&2
      # shellcheck disable=SC2254
      case "${line}" in
        (${query})
          ((found_elements += 1))
          query_results="${query_results:+"${query_results}";}$(printf '/%s' "${idx_arr[@]}" "${line_no}")"
          case "${line}" in
            (*"(")
              idx_arr+=("${line_no}")
              line_no=0
              ;;
            (")")
              line_no="${idx_arr[-1]}"
              idx_arr=("${idx_arr[@]:0:${#idx_arr[@]}-1}")
              ;;
          esac
          ;;
        (*"(")
          idx_arr+=("${line_no}")
          line_no=0
          ;;
        (")")
          line_no="${idx_arr[-1]}"
          idx_arr=("${idx_arr[@]:0:${#idx_arr[@]}-1}")
          ;;
      esac
      ((DEBUG > 0)) && printf 'found: %s from %s\n' "${found_elements}" "${count_elements}" >&2
      ((DEBUG > 0)) && printf 'query_results: %s\n\n' "${query_results}" >&2
      if (( found_elements == count_elements )); then
        break
      fi
    done <<< "${input_data}"
    result="${result:+"${result}"$'\n'}${query_results}"
  done

  echo "${result}"
)
