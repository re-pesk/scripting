# shellcheck shell=sh
# shellcheck disable=SC2016,SC2317

# Vidinė pagalbinė funkcija testų pranešimų lokalizavimui
# Internal helper function for test runner localization
case "$(LC_ALL=C type _lang_msg 2>/dev/null)" in
  (*function*) ;;
  (*)
    _lang_msg() {
      case "${LANG%.*}" in
        (lt_LT) printf '%b' "$1" ;;
        (*)     printf '%b' "$2" ;;
      esac
    }
    ;;
esac

# Saugiklis, užtikrinantis kad šis failas bus naudojamas tik kaip įterptoji biblioteka.
# Vykdant tiesiogiai, $0 saugomas failo pavadinimas atitinka šį saugiklį.
# Guard clause to ensure this file is ONLY used as a sourced library.
# If executed directly, $0 will contain the script name, matching this guard.
running_script="$0"
this_file_name='apps-helpers.sh'
case "${running_script##*/}" in
  ("${this_file_name}")
    _lang_msg "KLAIDA! Šis failas - tai biblioteka, tad negali būti vykdomas tiesiogiai.\nĮterpkite jį kaip šaltinį: . ${running_script}" \
              "ERROR! This file is a library and cannot be executed directly.\nPlease source it instead: . ${running_script}" >&2
    exit 1
    ;;
esac

# Jeigu APPS_HELPERS kintamasis sukurtas ir lygus "true", failo įterpimas nutraukiamas.
# If variable APPS_HELPERS exists and is equal to "true", sourcing of file is terminated.
if [ "${APPS_HELPERS}" = "true" ]; then
  if [ "${DEBUG}" = 1 ]; then
    _lang_msg "Saugiklis: failas '${this_file_name}' jau buvo įkeltas. Ciklas nutrauktas." \
              "Safeguard: file '${this_file_name}' has already been loaded. The cycle was terminated."  >&2
  fi
  return 0 2>/dev/null || exit 1
fi
unset -v this_file_name running_script

APPS_HELPERS="true"

# ==============================================================================
# Funkcija / Function:
#              check_apps_lib_var
# Aprašymas:   Patikrina, ar nustatytas aplinkos kintamasis APPS_LIB ir ar
#              jame nurodytas katalogas egzistuoja sistemoje.
# Description: Checks if the APPS_LIB environment variable is set and
#              verifies that the specified directory exists on the system.
# Grąžinami išėjimo kodai:
#              0 - rezultatas teigiamas
#              1 - rezultatas neigiamas
# Returns exit codes:
#              0 - result is positive
#              1 - result ir negative
# ==============================================================================
check_apps_lib_var(){
  # Tikrinama, ar aplinkos kintamasis APPS_LIB yra tuščias arba nenustatytas.
  # Check if the APPS_LIB environment variable is empty or unset.
  if [ -z "${APPS_LIB}" ]; then
    # Išvedamas klaidos pranešimas į stderr (lietuvių arba anglų k. pagal LANG).
    # Output error message to stderr (in Lithuanian or English based on LANG).
    _lang_msg "KLAIDA! Aplinkos kintamasis APPS_LIB nėra nustatytas!" \
              "ERROR! Environment variable APPS_LIB is not set!" >&2
    # Grįžtama iš funkcijos su klaidos kodu 1.
    # Return from the function with exit code 1.
    return 1
  fi

  # Tikrinama, ar kintamajame APPS_LIB nurodytas kelias nėra neegzistuojantis katalogas.
  # Jei nėra, išveda klaidos pranešimą ir gražina kodą
  # Check if the path specified in APPS_LIB is not an existing directory.
  if [ ! -d "${APPS_LIB}" ]; then
    # Išvedamas klaidos pranešimas su neegzistuojančio katalogo keliu.
    # Output error message with the missing directory path.
    _lang_msg "KLAIDA! Aplinkos kintamajame APPS_LIB įrašytas katalogas '${APPS_LIB}' neegzistuoja!" \
              "ERROR! The directory '${APPS_LIB}' specified in the environment variable APPS_LIB does not exist!" >&2
    # Grįžtama iš funkcijos su klaidos kodu 1.
    # Return from the function with exit code 1.
    return 1
  fi
}

# ==============================================================================
# Funkcija / Function:
#              check_lib
# Aprašymas:   Patikrina, ar nurodyti failai yra APPS_LIB kataloge.
# Description: Checks if the provided files exist in the APPS_LIB directory.
# Grąžinami išėjimo kodai:
#              0 - visos nurodytos bibliotekos rastos
#              1 - yra nerastų bibliotekų
#              2 - trūksta argumentų
# Returns exit codes:
#              0 - all specified libraries are found 
#              1 - some libraries are not found
#              2 - missing arguments
# ==============================================================================
check_lib() {
  # Tikrinama, ar pateiktas bent vienas bibliotekos pavadinimas.
  # Check if at least one library name is provided.
  if [ "$#" -lt 1 ]; then
    # Išvedamas klaidos pranešimas į stderr (lietuvių arba anglų k. pagal LANG).
    # Output error message to stderr (in Lithuanian or English based on LANG).
    _lang_msg "KLAIDA! Nepateiktas nė vienas bibliotekos pavadinimas!" \
              "ERROR! No library name was provided!" >&2
    # Nutraukiamas scenarijaus darbas su klaidos kodu 2.
    # Exit the script with error code 2.
    return 2
  fi

  # Tikrinama, ar failai, kurių pavadinimai pateikti, yra kataloge ${APPS_LIB}.
  # Check if files with the provided names exist in the directory ${APPS_LIB}.
  errors=0
  for file_name in "$@"; do
    if [ ! -f "${APPS_LIB}/${file_name}" ]; then
      # Išvedamas klaidos pranešimas į stderr (lietuvių arba anglų k. pagal LANG).
      # Output error message to stderr (in Lithuanian or English based on LANG).
      _lang_msg "KLAIDA! Kataloge '${APPS_LIB}' failo '${file_name}' nėra!" \
                "ERROR! File '${file_name}' was not found in directory '${APPS_LIB}'!" >&2
      # Padidinamas nerastų failų skaitiklis.
      # Increment the missing files counter.
      errors="$((errors + 1))"
    fi
  done

  # Jeigu buvo nerastų failų, išeinama su klaidos kodu 1.
  # If any files were not found, the program exits with error code 1.
  if [ "${errors}" -gt 0 ]; then
    return 1
  fi
}
