#!/usr/bin/env -S bash

# Vidinė pagalbinė funkcija testų pranešimų lokalizavimui
# Internal helper function for test runner localization
if ! declare -f _lang_msg > /dev/null; then
  _lang_msg() {
    case "${LANG%.*}" in
      (lt_LT) printf '%b' "$1" ;;
      (*)     printf '%b' "$2" ;;
    esac
  }
fi

# Nustatoma MD failų peržiūros programa
# Set MD viewer

# md_viewer="glow"
# md_viewer_args="-p"
md_viewer="inlyne"
md_viewer_args="view"

HELP_MESSAGE="$(_lang_msg \
"Naudojimas:

  apps-docs --help|-help|-h,
  apps-man  --help|-help|-h,
  apps-md   --help|-help|-h      - rodomas šis pranešimas ir išeinama

  apps-docs --man <pavadinimas>,
  apps-man <pavadinimas>         - išvedamas man puslapis

  apps-docs --md <pavadinimas>,
  apps-md <pavadinimas>          - išvedamas Markdown failas

  apps-docs <pavadinimas>        - rodoma rasta dokumentacija" \
"Usage:

  apps-docs --help|-help|-h,
  apps-man  --help|-help|-h,
  apps-md   --help|-help|-h  - show this message and exit

  apps-docs --man <name>,
  apps-man <name>            - open man page

  apps-docs --md <name>,
  apps-md <name>             - open Markdown file

  apps-docs <name>           - show found documentation"
)"

CONFIG_FILE="${APPS_HOME}/.apps_paths.conf"
CALLED_AS=$(basename "$0")
MODE=""
TARGET=""

# Ieškoma --help|-help|-h argumento
# Check all parameters to catch a help argument anywhere in the line
if [[ "$#" -lt 1 ]] || [[ " $1 " =~ [[:space:]]-(-?help|h)[[:space:]] ]]; then
  echo -e "\n${HELP_MESSAGE}\n"
  exit 1
fi

# Nustatomas MODE ir TARGET
# Set MODE and TARGET
case "${CALLED_AS}" in
  (apps-man)
    MODE="man"
    TARGET="$1"
    ;;
  (apps-md)
    MODE="md"
    TARGET="$1"
    ;;
  (apps-docs.sh|apps-docs)
    case "$1" in
      (--man)
        MODE="man"
        shift
        ;;
      (--md)
        MODE="md"
        shift
        ;;
      (*) ;;
    esac
    TARGET="$1"
    ;;
esac

# Pagalba, jei nėra nurodyto pavadinimo
# Show help, if target is not provided
if [ -z "${TARGET}" ]; then
  echo -e "\n${HELP_MESSAGE}\n"
  exit 1
fi

# Konfigūracinio failo patikra (.apps_paths.conf)
# Check configuration file (.apps_paths.conf)
TARGET_DIRS=()
if [ -f "${CONFIG_FILE}" ]; then
  APP_DIR=$(grep "^${TARGET}=" "${APPS_HOME}/.apps_paths.conf" | cut -d'=' -f2 | cut -d':' -f1)
  if [ -n "${APP_DIR}" ]; then
    TARGET_DIRS=("${APP_DIR}")
    [[ "${APP_DIR}" == *"/bin" ]] && TARGET_DIRS+=("$(dirname "${APP_DIR}")")
  fi
fi
if (( ${#TARGET_DIRS[@]} == 0 )); then
  if [ -d "${APPS_STORE}/${TARGET}" ]; then
    TARGET_DIRS=("${APPS_STORE}/${TARGET}")
  fi
fi

# Man failų paieška
# Seaching man files
MAN_FILE=""
MAN_DIRS=("share/man" "man")
for TARGET_DIR in "${TARGET_DIRS[@]}"; do
  for MAN_DIR in "${MAN_DIRS[@]}"; do
    if [ -d "${TARGET_DIR}/${MAN_DIR}" ]; then
      MAN_FILE="$(find "${TARGET_DIR}/${MAN_DIR}" -type f -name "*.[1-8]*" 2>/dev/null | head -n 1)"
      [ -n "${MAN_FILE}" ] && break
    fi
  done
done

# Markdown failų paieška
# Searching markdown files
MD_FILE=""
DOC_DIRS=("share/doc/${TARGET}" "share/docs/${TARGET}" "share/doc" "share/docs" "doc" "docs")
for TARGET_DIR in "${TARGET_DIRS[@]}"; do
  for DOC_DIR in "${DOC_DIRS[@]}"; do
    if [ -d "${TARGET_DIR}/${DOC_DIR}" ]; then
      MD_FILE=$(find "${TARGET_DIR}/${DOC_DIR}" -maxdepth 2 -iname "README.md" -o -iname "*.md" 2>/dev/null | head -n 1)
      [ -n "${MD_FILE}" ] && break
    fi
  done
done

# VYKDYMO LOGIKA
# EXECUTION LOGIC
case "${MODE}" in
  (man)
    # man režimas
    # man mode
    if [ -f "${MAN_FILE}" ]; then
      exec /usr/bin/man "${MAN_FILE}"
    elif [ -n "$(/usr/bin/man -w "${TARGET}")" ]; then
      exec /usr/bin/man "${TARGET}"
    else
      _lang_msg "\nKLAIDA: 'man' dokumentacijos paketui '${TARGET}' rasti nepavyko.\n" \
                "\nERROR: 'man' documentation for package '${TARGET}' was not found.\n" >&2
      echo ""
      exit 1
    fi
    ;;
  (md)
    # markdown režimas
    # markdown mode
    if [ -z "${MD_FILE}" ]; then
      _lang_msg "\nKLAIDA: 'markdown' dokumentacijos paketui '${TARGET}' rasti nepavyko.\n" \
                "\nERROR: 'markdown' documentation for package '${TARGET}' was not found.\n" >&2
      echo ""
      exit 1
    fi
    if ! command -v "${md_viewer}" >/dev/null 2>&1; then 
      exec less "${MD_FILE}"
      exit $?
    fi
    exec "${md_viewer}" ${md_viewer_args} "${MD_FILE}"
    exit $?
    ;;
  (*)
    # Informacinis režimas (kai MODE tuščias)
    # Info mode (when MODE is empty)
    _lang_msg "\nDokumentacija paketui \e[1m${TARGET}\e[22m:\n\n" \
              "\nDocumentation for package \e[1m${TARGET}\e[22m:\n\n" >&2
    if [ -n "${MAN_FILE}" ]; then
      echo -e "  \e[32m[man]\e[39m - $(_lang_msg "rasta" "found") (${MAN_FILE})" >&2
    else
      echo -e "  \e[31m[man]\e[39m - $(_lang_msg "nėra" "not found")" >&2
    fi
    if [ -n "${MD_FILE}" ]; then
      echo -e "  \e[32m[md]\e[39m  - $(_lang_msg "rasta" "found") (${MD_FILE})" >&2
    else
      echo -e "  \e[31m[md]\e[39m  - $(_lang_msg "nėra" "not found")" >&2
    fi
    echo ""
    ;;
esac
