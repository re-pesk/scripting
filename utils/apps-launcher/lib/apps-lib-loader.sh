# shellcheck shell=bash
# shellcheck source=/dev/null
# shellcheck disable=SC2016,SC2317

# Saugiklis, užtikrinantis kad šis failas bus naudojamas tik kaip įterptoji biblioteka.
# Vykdant tiesiogiai, $0 saugomas failo pavadinimas atitinka šį saugiklį.
# Guard clause to ensure this file is ONLY used as a sourced library.
# If executed directly, $0 will contain the script name, matching this guard.
running_script="$0"
this_file_name='apps-lib-loader.sh'
case "${running_script##*/}" in
  ("${this_file_name}")
    case "${LANG%.*}" in
      (lt_LT) printf 'Klaida: Šis failas - tai biblioteka, tad negali būti vykdomas tiesiogiai.\nĮterpkite jį kaip šaltinį: . %s\n' "${running_script}" >&2 ;;
      (*)     printf 'Error: This file is a library and cannot be executed directly.\nPlease source it instead: . %s\n' "${running_script}" >&2 ;;
    esac
    exit 1
    ;;
esac

# Jeigu APPS_LIB_LOADER kintamasis sukurtas ir lygus "true", failo įterpimas nutraukiamas.
# If variable APPS_LIB_LOADER exists and is equal to "true", sourcing of file is terminated.
if [ "${APPS_LIB_LOADER}" = "true" ]; then
  if [ "${DEBUG}" = 1 ]; then
    case "${LANG%.*}" in
      (lt_LT) printf 'Saugiklis: failas `%s` jau buvo įkeltas. Ciklas nutrauktas.\n' "${this_file_name}" >&2 ;;
      (*)     printf 'Safeguard: file `%s` has already been loaded. The cycle was terminated.\n' "${this_file_name}" >&2 ;;
    esac
  fi
  # shellcheck disable=SC2317
  return 0 2>/dev/null || exit 1
fi
unset -v this_file_name running_script

APPS_LIB_LOADER="true"

if [ ! -r "${APPS_PRELOAD_CONF}" ]; then
  case "${LANG%.*}" in
    ( lt_LT ) echo "Klaida! Failo '${APPS_PRELOAD_CONF}' nėra arba jis neperskaitomas!";;
    ( * )     echo "Error! File '${APPS_PRELOAD_CONF}' does not exist or is not readable!"
  esac
  return 0 2>/dev/null || exit 1
fi

while IFS= read -r line || [ -n "${line}" ]; do
  case "$line" in
    ( "" | "#"* ) continue ;;
    (*) ;;
  esac
  lib_path="${APPS_LIB}/${line}"
  
  if [ ! -r "${lib_path}" ]; then
    case "${LANG%.*}" in
      ( lt_LT ) echo "Klaida! Failo '${lib_path}' nėra arba jis neperskaitomas!";;
      ( * )     echo "Error! File '${lib_path}' does not exist or is not readable!"
    esac
  fi
  . "${lib_path}"
done < "${APPS_PRELOAD_CONF}"
