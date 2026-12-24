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

# Gaunamas simbolinės nuorodos, naudotos šiam scenarijui iškviesti, pavadinimas
# (pašalinaams kelias, paliekamas tik failo pavadinimas)
# Get the symlink name used to invoke this script 
# (removes path, leaves only filename)
CALLED_AS=$(basename "$0")

# Jeigu 'APPS_STORE' kataloge yra pakatalogis su tokiu pavadinimu kaip simbolinės nuorodos
# pavadinimas, o jo pakatalogyje 'bin' yra vykdomasis failas su tokiu pavadinimu,
# failas paleidžiamas ir scenarijaus vykdymas baigiamas
# If the 'APPS_STORE' directory contains a subdirectory with the same name as the name
# of the symbolic link, and its subdirectory 'bin' contains an executable file with the same name,
# run that file and exit this script 
if [ -x "${APPS_STORE}/${CALLED_AS}/bin/${CALLED_AS}" ]; then
  REAL_EXE="${APPS_STORE}/${CALLED_AS}/bin/${CALLED_AS}"
  if [ -d "${APPS_STORE}/${CALLED_AS}/lib" ]; then
    export LD_LIBRARY_PATH="${APPS_STORE}/${CALLED_AS}:${APPS_STORE}/${CALLED_AS}/lib:${LD_LIBRARY_PATH}"
  fi
  exec "${REAL_EXE}" "$@"
  exit 0
fi

: "${APPS_PATHS_CONF:="${APPS_HOME}/.apps_paths.conf"}"

# Check if the configuration file exists
if [ ! -f "${APPS_PATHS_CONF}" ]; then
  _lang_msg "\nKLAIDA! Konfiguracijos failo ${APPS_PATHS_CONF} rasti nepavyko.\n\n" \
            "\nERROR! Configuration file ${APPS_PATHS_CONF} not found.\n\n" >&2
  exit 1
fi

# Išskiriama konfigūracijos failo eilutė, atitinkanti komandos pavadinimą
# Extract the configuration line corresponding to the command name
CONF_LINE=$(grep "^${CALLED_AS}=" "${APPS_PATHS_CONF}" | cut -d'=' -f2)

# Check if the command mapping exists in the configuration file
if [ -z "${CONF_LINE}" ]; then
  _lang_msg "\nKLAIDA! Komandos '${CALLED_AS}' įrašo '${APPS_PATHS_CONF}' faile nėra.\n\n" \
            "\nERROR! Command '${CALLED_AS}' record is not exist in '${APPS_PATHS_CONF}'.\n\n" >&2
  exit 1
fi

# Išnagrinėjamas katalogo kelias ir pats vykdomojo failo pavadinimas
# Parse the directory path and the actual executable name
APP_DIR="${CONF_LINE}"
EXE_NAME=""

# Jei yra dvitaškis, konfigūracijos eilutė dalinama į kelią ir failo pavadinimą
# If a colon is present, split the configuration line into path and filename
if [[ "${CONF_LINE}" == *":"* ]]; then
  APP_DIR=$(echo "${CONF_LINE}" | cut -d':' -f1)
  EXE_NAME=$(echo "${CONF_LINE}" | cut -d':' -f2)
fi

# Jei vykdomojo failo pavadinimas tuščias (nėra dvitaškio arba dvitaškis yra pabaigoje),
# naudojamas simbolinės nuorodos komandos pavadinimas.
# If the executable name is empty (either no colon, or trailing colon),
# fallback to using the symlink's command name
if [ -z "${EXE_NAME}" ]; then
  EXE_NAME="${CALLED_AS}"
fi

# Įsitikinama, kad tikslinis vykdomasis failas egzistuoja ir turi vykdymo teises.
# Verify that the target executable exists and has execution permissions
REAL_EXE="${APP_DIR}/${EXE_NAME}"
if [ ! -x "${REAL_EXE}" ]; then
  _lang_msg "\nKLAIDA! Failas ${REAL_EXE} neegzistuoja arba nėra vykdomasis.\n\n" \
            "\nERROR! File ${REAL_EXE} does not exist or is not executable.\n\n" >&2
  exit 1
fi

# Programos katalogas įtraukiamas į bibliotekų paieškos kelius, kad ji rastų savo '.so' failus.
# Inject the program's directory into library search paths so it finds its '.so' files
export LD_LIBRARY_PATH="${APP_DIR}:${APP_DIR}/lib:${LD_LIBRARY_PATH}"

# Execute the binary using its absolute path without changing the user's current directory
# This guarantees that all relative paths passed by the user are resolved perfectly
exec "${REAL_EXE}" "$@"
