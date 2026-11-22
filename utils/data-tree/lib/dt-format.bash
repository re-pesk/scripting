# shellcheck shell=bash

. "${APPS_LIB}/strict-mode.bash"

dt_beautify() (
  local input_data=""
  input_data="$1"
  shift

  local space_no=2
  if (( $# > 0 )) && [[ -n "$1" ]] && [[ "$1" =~ ^-?[0-9]+$ ]] && (( $1 > 0 )); then
    space_no="$2"
  fi

  local spaces=""
  if (( space_no > 0 )); then
    spaces="$(printf "%.0s " $(seq 1 "${space_no}"))"
  fi

  local indent=0
  while read -r line || [[ -n "${line}" ]]; do
    case "${line}" in
      (*"(")
        if ((indent > 0)); then
          printf "%.0s${spaces}" $(seq 1 ${indent})
        fi
        echo "${line}"
        indent=$((++indent))
        ;;
      (")"*)
        indent=$((--indent))
        if ((indent > 0)); then
          printf "%.0s${spaces}" $(seq 1 ${indent})
        fi
        echo "${line}"
        ;;
      (*)
        if ((indent > 0));then
          printf "%.0s${spaces}" $(seq 1 ${indent})
        fi
        echo "${line}"
        ;;
    esac
  done <<< "${input_data}"
)

dt_trim() (
  local input_data=""
  if [[ ! -t 0 ]]; then
    input_data="$(cat)"
  else
    input_data="$1"
    shift
  fi

  while read -r line || [[ -n "${line}" ]]; do
    echo "${line}"
  done <<< "${input_data}"
)
