# shellcheck shell=sh
# shellcheck source=/dev/null
# shellcheck disable=SC2016,SC2317

CURRENT_FILE='apps-lib-loader.sh'

# Vidinė pagalbinė funkcija testų pranešimų lokalizavimui
# Internal helper function for test runner localization
_lang_msg() {
  case "${LANG%.*}" in
    (lt_LT) printf '%b' "$1" ;;
    (*)     printf '%b' "$2" ;;
  esac
}

# Saugiklis, užtikrinantis kad šis failas bus naudojamas tik kaip įterptoji biblioteka.
# Vykdant tiesiogiai, $0 saugomas failo pavadinimas atitinka šį saugiklį.
# Guard clause to ensure this file is ONLY used as a sourced library.
# If executed directly, $0 will contain the script name, matching this guard.
RUNNING_SCRIPT="$0"
case "${RUNNING_SCRIPT##*/}" in
  ("${CURRENT_FILE}")
    _lang_msg "KLAIDA! Šis failas - tai biblioteka, neleidžiama vykdyti tiesiogiai.\nĮterpkite jį kaip šaltinį: . ${RUNNING_SCRIPT}\n" \
              "ERROR! This file is a library and cannot be executed directly.\nPlease source it instead: . ${RUNNING_SCRIPT}\n" >&2
    exit 1
    ;;
esac

# Jeigu APPS_LIB_LOADER kintamasis sukurtas ir lygus "true", failo įterpimas nutraukiamas.
# If variable APPS_LIB_LOADER exists and is equal to "true", sourcing of file is terminated.
if [ "${APPS_LIB_LOADER}" = "true" ]; then
  if [ "${DEBUG}" = 1 ]; then
    _lang_msg "PRANEŠIMAS! Failas '${CURRENT_FILE}' jau įterptas. Pakartotinis įterpimas nutrauktas.\n" \
              "INFO! File '${CURRENT_FILE}' has already been sourced. Re-sourcing was terminated.\n" >&2
  fi
  # shellcheck disable=SC2317
  return 0 2>/dev/null || exit 1
fi

unset -v CURRENT_FILE RUNNING_SCRIPT

APPS_LIB_LOADER="true"

if [ ! -r "${APPS_PRELOAD_CONF}" ]; then
  _lang_msg "KLAIDA! Failo '${APPS_PRELOAD_CONF}' nėra arba jis neperskaitomas!\n" \
            "ERROR! File '${APPS_PRELOAD_CONF}' does not exist or is not readable!\n" >&2
  return 0 2>/dev/null || exit 1
fi

while IFS= read -r line || [ -n "${line}" ]; do
  case "$line" in
    ( "" | "#"* ) continue ;;
    (*) ;;
  esac
  lib_path="${APPS_LIB}/${line}"
  
  if [ ! -r "${lib_path}" ]; then
    _lang_msg "KLAIDA! Failo '${lib_path}' nėra arba jis neperskaitomas!\n" \
              "ERROR! File '${lib_path}' does not exist or is not readable!\n" >&2
  fi
  . "${lib_path}"
done < "${APPS_PRELOAD_CONF}"
