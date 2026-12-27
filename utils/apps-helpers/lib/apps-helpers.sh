# shellcheck shell=sh
# shellcheck disable=SC2016,SC2317

# Vidinė pagalbinė funkcija testų pranešimų lokalizavimui
# Internal helper function for test runner localization
case "$(command -v "_lang_msg")" in
  ("") 
    _lang_msg() {
      case "${LANG%.*}" in
        (lt_LT) printf '%b' "$1" ;;
        (*)     printf '%b' "$2" ;;
      esac
    }
    ;;
  (*)
    ;;
esac

CURRENT_FILE='apps-helpers.sh'

# Saugiklis, užtikrinantis kad šis failas bus naudojamas tik kaip įterptoji biblioteka.
# Vykdant tiesiogiai, $0 saugomas failo pavadinimas atitinka šį saugiklį.
# Guard clause to ensure this file is ONLY used as a sourced library.
# If executed directly, $0 will contain the script name, matching this guard.
RUNNING_SCRIPT="$0"
case "${RUNNING_SCRIPT##*/}" in
  ("${CURRENT_FILE}")
    _lang_msg "\nKLAIDA! Failas '${RUNNING_SCRIPT}' - tai biblioteka, neleidžiama vykdyti tiesiogiai.\nĮterpkite ją kaip šaltinį:\n\n  '. ${RUNNING_SCRIPT}'\n\n" \
              "\nERROR! File '${RUNNING_SCRIPT}' is a library and cannot be executed directly.\nPlease source it instead:\n\n  '. ${RUNNING_SCRIPT}'\n\n" >&2
    exit 1
    ;;
esac

# Jeigu APPS_HELPERS kintamasis sukurtas ir lygus "true", failo įterpimas nutraukiamas.
# If variable APPS_HELPERS exists and is equal to "true", sourcing of file is terminated.
if [ "${APPS_HELPERS}" = "true" ]; then
  if [ "${DEBUG}" = 1 ]; then
    _lang_msg "\nPRANEŠIMAS! Failas '${CURRENT_FILE}' jau įterptas. Pakartotinis įterpimas nutrauktas.\n\n" \
              "\nINFO! File '${CURRENT_FILE}' has already been sourced. Re-sourcing was terminated.\n\n"  >&2
  fi
  return 0 2>/dev/null || exit 1
fi
unset -v CURRENT_FILE RUNNING_SCRIPT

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
    _lang_msg "\nKLAIDA! Aplinkos kintamasis APPS_LIB nenustatytas!\n\n" \
              "\nERROR! Environment variable APPS_LIB is not set!\n\n" >&2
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
    _lang_msg "\nKLAIDA! Aplinkos kintamajame APPS_LIB įrašytas katalogas '${APPS_LIB}' neegzistuoja!\n\n" \
              "\nERROR! The directory '${APPS_LIB}' specified in the environment variable APPS_LIB does not exist!\n\n" >&2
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
    _lang_msg "\nKLAIDA! Nepateiktas nė vienas bibliotekos pavadinimas!\n\n" \
              "\nERROR! No library name was provided!\n\n" >&2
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
      _lang_msg "\nKLAIDA! Kataloge '${APPS_LIB}' bibliotekos '${file_name}' nėra!\n" \
                "\nERROR! Library '${file_name}' was not found in directory '${APPS_LIB}'!\n" >&2
      # Padidinamas nerastų failų skaitiklis.
      # Increment the missing files counter.
      errors="$((errors + 1))"
    fi
  done

  # Jeigu buvo nerastų failų, išeinama su klaidos kodu 1.
  # If any files were not found, the program exits with error code 1.
  if [ "${errors}" -gt 0 ]; then
    echo "" >&2
    return 1
  fi
}
