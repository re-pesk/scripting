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
CONFIG_FILE="${APPS_HOME}/.apps_paths.conf"

# Check if the configuration file exists
if [ ! -f "${CONFIG_FILE}" ]; then
  _lang_msg "KLAIDA! Konfiguracijos failo ${CONFIG_FILE} rasti nepavyko.\n" \
            "ERROR! Configuration file ${CONFIG_FILE} not found.\n" >&2
  exit 1
fi

# Išskiriama konfigūracijos failo eilutė, atitinkanti komandos pavadinimą
# Extract the configuration line corresponding to the command name
CONF_LINE=$(grep "^${CALLED_AS}=" "${CONFIG_FILE}" | cut -d'=' -f2)

# Check if the command mapping exists in the configuration file
if [ -z "${CONF_LINE}" ]; then
  _lang_msg "KLAIDA! Komandos '${CALLED_AS}' įrašo ${CONFIG_FILE} faile nėra.\n" \
            "ERROR! Command '${CALLED_AS}' record is not exist in ${CONFIG_FILE}.\n" >&2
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
  _lang_msg "KLAIDA! Failas ${REAL_EXE} neegzistuoja arba nėra vykdomasis.\n" \
            "ERROR! File ${REAL_EXE} does not exist or is not executable.\n" >&2
  exit 1
fi

# Programos katalogas įtraukiamas į bibliotekų paieškos kelius, kad ji rastų savo '.so' failus.
# Inject the program's directory into library search paths so it finds its '.so' files
export LD_LIBRARY_PATH="${APP_DIR}:${APP_DIR}/lib:${LD_LIBRARY_PATH}"

# Execute the binary using its absolute path without changing the user's current directory
# This guarantees that all relative paths passed by the user are resolved perfectly
exec "${REAL_EXE}" "$@"
