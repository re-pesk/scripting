#!/usr/bin/env -S bash

set -euo pipefail
trap 's=$?; echo >&2 "$0: Error on line "${LINENO}": ${BASH_COMMAND}"; exit ${s}' ERR
IFS=$'\n\t'
shopt -s inherit_errexit 2>/dev/null || true
shopt -s extglob
