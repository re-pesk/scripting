# shellcheck shell=bash

. "${APPS_LIB}/strict-mode.bash"
. "$(dirname "${BASH_SOURCE[0]}")/dt-format.bash"

DEBUG=0

dt_get_by_index() (
  local input_data=""
  input_data="$(dt_trim "$1")"
  shift
  ((DEBUG > 0)) && printf '\n\x1B[32m%s\x1B[39m' '----------------------' >&2
  ((DEBUG > 0)) && printf "\n\x1B[32minput_data:\n%s\x1B[39m\n" "${input_data}" >&2
  # declare -p input_data >&2

  # Loop through all the index lines, given as arguments
  while read -r index_line || [[ -n "${index_line}" ]]; do

    ((DEBUG > 0)) && printf '\n\x1B[32m%s\x1B[39m' '----------------------' >&2
    ((DEBUG > 0)) && printf "\n\x1B[32mindex_line \"%s\"\x1B[39m" "${index_line}" >&2

    local result=""
    IFS=';' read -ra indices <<< "${index_line}"
    # Loop through all the indices in the index line
    for index in "${indices[@]}"; do

      ((DEBUG > 0)) && printf "\n\x1B[32mindex \"%s\"\x1B[39m\n" "${index}" >&2

      local -a idx_arr=()
      local line_no=0
      local matched_lines=()

      # Flag to track if at least one matching text has been found (0 - no, 1 - yes)
      local found_any_match=0

      # Loop through all the lines in the input text
      while read -r input_line || [[ -n "${input_line}" ]]; do
        ((line_no += 1))
        # shellcheck disable=SC2254
        case "${input_line}" in
          (*"(")
            idx_arr+=("${line_no}")
            line_no=0
            ;;
          (")"*)
            line_no="${idx_arr[-1]}"
            idx_arr=("${idx_arr[@]:0:${#idx_arr[@]}-1}")
            ;;
        esac

        # Check if the text DOES NOT match the regex
        if [[ ! "$(printf '/%s' "${idx_arr[@]}" "${line_no}")" =~ ^"${index}"(/[0-9]+)*$ ]]; then

          # IF we have already found a valid match before, abort the search
          if (( found_any_match > 0)); then
            break
          fi

          # IF it doesn't match (but no prior matches were found), simply skip to the next text
          continue
        fi

        # IF the text matches the regex
        matched_lines+=("${input_line}")
        found_any_match=1  # Record that a successful match has been found

      done <<< "${input_data}"

      if (( ${#matched_lines[@]} > 0 )); then
        result="$(printf '%s\n' "${matched_lines[@]}")"
      fi

    done <<< "${index_line}"

    printf '%s\n' "${result}"

  done <<< "$( printf "%s\n" "$@")"
)
