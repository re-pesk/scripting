# shellcheck shell=sh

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
this_file_name='sh-helpers.sh'
case "${running_script##*/}" in
  ("${this_file_name}")
    _lang_msg "KLAIDA! Šis failas - tai biblioteka, neleidžiama vykdyti tiesiogiai.\nĮterpkite jį kaip šaltinį: . ${running_script}\n" \
              "ERROR! This file is a library and cannot be executed directly.\nPlease source it instead: . ${running_script}\n" >&2
    exit 1
    ;;
esac

# Jeigu SH_HELPERS kintamasis sukurtas ir lygus "true", failo įterpimas nutraukiamas.
# If variable SH_HELPERS exists and is equal to "true", sourcing of file is terminated.
if [ "${SH_HELPERS}" = "true" ]; then
  if [ "${DEBUG}" = 1 ]; then
    _lang_msg "Saugiklis! Failas '${this_file_name}' jau įkeltas. Įkėlimas nutrauktas.\n" \
              "Safeguard! File '${this_file_name}' has already been loaded. The loading was terminated.\n" >&2
  fi
  return 0 2>/dev/null || exit 1
fi
unset -v this_file_name running_script

SH_HELPERS="true"

NL="
"

# ==========================================================================================
# Funkcija / Function: lang_msg
# Aprašymas:   Išrenka pranešimą pagal --lang=*, -lang=*, -l=* arba $LANG reikšmę.
#              Atsarginiai variantai (jei kalba nerasta): 'en_US=' arba '*='.
#              Argumentai po skirtuko '--' naudojami printf šablonui užpildyti.
#
# Description: Selects a message matching --lang=*, -lang=*, -l=*, or $LANG.
#              Fallback order if locale is not found: 'en_US=' then '*='.
#              Arguments after the '--' delimiter populate the printf template.
#
# Naudojimas / Usage:
#  lang_msg -l=lt_LT "lt_LT=Sveiki, %s!" "en_US=Hello, %s!" -- "Jonai"
#  lang_msg "lt_LT=Klaida" "*=Default error"
# ==========================================================================================
lang_msg() (
  # 1. Nustatome kalbos kodą iš pirmojo argumento arba $LANG
  # 1. Determine locale code from the first argument or $LANG
  case "$1" in
    (--lang=*|-lang=*|-l=*)
      raw_lang="${1#*=}"
      lang_code="${raw_lang%.*}"
      shift
      ;;
    (*)
      lang_code="${LANG%.*}"
      ;;
  esac
  : "${lang_code:=en_US}"

  if [ $# -lt 1 ]; then
    _lang_msg \
    "KLAIDA! Funkcijai 'lang_msg' trūksta argumentų!
Naudojimas: lang_msg (--lang=|-lang=|-l=)=<kalbos kodas> <pranešimas> [pranešimas2...] [-- kintamasis [kintamasis2...]]\n\n" \
    "ERROR! Function 'lang_msg' is missing arguments!
Usage: lang_msg (--lang=|-lang=|-l=)=<language code> <message> [message2...] [-- variable [variable2...]]\n\n" >&2
    return 2
  fi

  # 2. Surenkame pranešimų argumentus iki skirtuko '--'
  # 2. Collect message arguments until the '--' delimiter
  messages="${NL}$(printf '%s\n' "$@")${NL}"
  has_values="false"
  values=""

  case "${messages}" in
    (*"${NL}--${NL}"*)
      has_values="true"
      values="${messages#*"${NL}--${NL}"}"
      messages="${messages%%"${NL}--${NL}"*}${NL}"
      ;;
  esac

  # 3. Atsarginių kalbų paieška: <lang_code>= -> en_US= -> *=
  # 3. Fallback resolution: <lang_code>= -> en_US= -> *=
  case "${messages}" in
    ( *"${NL}${lang_code}="* )
      ;;
    ( *"${NL}en_US="* )
      lang_code="en_US"
      ;;
    ( *"${NL}*="* )
      lang_code="*"
      ;;
    ( * )
      return 2
      ;;
  esac

  messages="${messages#*"${NL}${lang_code}="}"
  pattern="${messages%%"${NL}"*}"

  # 4. Jei buvo skirtukas '--', išvalome argumentus ir įkeliame reikšmes po '--'
  # 4. If '--' delimiter was present, clear args and load values after '--'
  set --
  if [ "${has_values}" = "true" ] && [ -n "${values}" ]; then
    values="${values%"${NL}"}"
    set -f
    IFS="${NL}"
    set -- ${values}
    unset IFS
    set +f
  fi

  # 5. Jei liko argumentų po '--', užpildome printf šabloną
  # 5. If arguments remain after '--', format the printf template
  if [ $# -gt 0 ]; then
    # shellcheck disable=SC2059
    printf "${pattern}\n" "$@" | {
      IFS= read -r pirma_eilute
      printf "%s\n" "${pirma_eilute}"
    }
    return 0
  fi

  printf '%s\n' "${pattern}"
)

# ===============================================================================
# Funkcija / Function: function_exist
# Aprašymas:   Patikrina, ar nurodyta apvalkalo (shell) funkcija jau yra deklaruota.
#              Jei funkcija egzistuoja, į standartinį klaidų srautą (stderr) išvedamas
#              įspėjimas ir grąžinamas klaidos kodas 1.
#
# Parametrai:
#              $1 - Bibliotekos ar failo, kuris mėgina perrašyti funkciją, pavadinimas
#              $2 - Tikrinamos funkcijos pavadinimas
#
# Grąžinamas išėjimo kodas:
#              0 - Funkcija neegzistuoja (saugu deklaruoti)
#              1 - Funkcija jau egzistuoja (įvyks perrašymas)
#
# Description: Checks if a given shell function is already defined in the current environment.
#              If the function exists, prints a warning to standard error (stderr) and
#              returns an exit status of 1.
#
# Arguments:
#              $1 - Name of the library or source file attempting to define the function
#              $2 - Name of the function to check
#
# Returns exit code:
#              0 - Function does not exist (safe to define)
#              1 - Function already exists (will be overwritten)
# ===============================================================================
function_exist() {
  lib_file_path=""
  # Tikrinama, ar pirmasis argumentas nurodo biblioteką.
  # Check if the first argument specifies a library.
  case "$1" in
    ( "--lib="* | "-lib="* | "-l="* )
      # Išskiriamas kelias po '=' ženklo.
      # Extract the path after the '=' character.
      lib_file_path="${1#*=}"
      pattern="$(lang_msg \
        "lt_LT=ĮSPĖJIMAS! Biblioteka '%s' mėgina perrašyti šias funkcijas: %s" \
        "en_US=WARNING! Library '%s' attempts to overwrite this functions: %s" \
        -- "${lib_file_path}" "%s")"
      # Pirmasis argumentas pašalinamas iš parametrų sąrašo.
      # Remove the first argument from the positional parameters list.
      shift
      ;;
    ( * )
      pattern="$(lang_msg \
        "lt_LT=ĮSPĖJIMAS! Egzistuojančios funkcijos: %s!" \
        "en_US=WARNING! The existing functions: %s!" )"
      ;;
  esac

  failed=0
  func_list=""

  for func_name in "$@"; do
    IFS= read -r first_line <<STR
$(LC_ALL=C type "${func_name}" 2>/dev/null)
STR
    case "${first_line}" in
      ( "${func_name}"*"function" )
        func_list="${func_list}${func_list:+", "}'${func_name}'"
        failed=$((failed + 1))
        ;;
    esac
  done

  if [ "${failed}" -gt 0 ] && [ -n "${func_list}" ]; then
    printf "${pattern}\n" "${func_list}" >&2
    return 1
  fi
}

# ==============================================================================
# Funkcija/Function: file_exist
# Aprašymas:         Tikrina, ar nurodyti failai egzistuoja ir yra
#                    nuskaitomi. Palaiko neprivalomą bazinio katalogo parametrą
#                    (--dir=, -dir=, -d=).
# Description:       Checks if the specified files exist and are
#                    readable. Supports an optional base directory flag
#                    (--dir=, -dir=, -d=).
# ==============================================================================
file_exist() {
  # Inicijuojamas tuščias bazinio katalogo kintamasis.
  # Initialize an empty base directory variable.
  base_dir=""

  # Tikrinama, ar pirmasis argumentas nurodo bazinį katalogą.
  # Check if the first argument specifies a base directory.
  case "$1" in
    ( "--dir="* | "-dir="* | "-d="* )
      # Išskiriamas kelias po '=' ženklo ir pridedamas pasvirasis brūkšnys.
      # Extract the path after the '=' sign and append a trailing slash.
      base_dir="${1#*=}/"
      # Pašalinamas pirmasis argumentas iš parametrų sąrašo.
      # Remove the first argument from the positional parameters list.
      shift
      ;;
    ( * ) ;;
  esac

  if [ "$#" -lt 1 ]; then
    lang_msg  'lt_LT=KLAIDA! Funkcija '%s' reikalauja bent 1 pozicinio argumento, pateikta: %s' \
              '*=ERROR! The function '%s' requires at least 1 positional argument, provided: %s' \
              -- 'file_exist' "$#" >&2
    return 2
  fi

  # Ciklas per visus likusius argumentus (failų pavadinimus).
  # Loop through all remaining arguments (filenames).
  for file in "$@"; do
    # Tikrinama, ar failas neegzistuoja arba nėra nuskaitomas (-r).
    # Check if the file does not exist or is not readable (-r).
    if [ ! -r "${base_dir}${file}" ]; then
      # Išvedamas lokalizuotas klaidos pranešimas į stderr.
      # Output a localized error message to stderr.
      lang_msg  "lt_LT=KLAIDA! Failas '%s' nerastas arba neperskaitomas!" \
                "*=ERROR! File '%s' not found or not readable!" \
                -- "${base_dir}${file}" >&2
      # Nutraukiamas scenarijaus darbas su klaidos kodu 1.
      # Exit the script with error code 1.
      return 1
    fi
  done
}

# =====================================================================================
# Funkcija / Function:
#               is_script_sourced
# Aprašymas:    
#               Saugiklio funkcija, skirta užtikrinti, kad scenarijaus failas 
#               bus naudojamas tik kaip biblioteka. Jeigu failas vykdomas tiesiogiai,
#               $0 saugomas scenarijaus pavadinimas atitiks pateiktą pavadinimą.
# Grąžinamas išėjimo kodas:
#               0 - failas įterptas per `.` arba `source` komandas
#               1 - failas vykdomas tiesiogiai
#               2 - klaida funkcijoje - nepakankamas argumentų skaičius
# Description:  
#               Guard function to ensure the script file is ONLY used as 
#               a sourced library. If executed directly,
#               $0 will contain the script name, matching guard.
# Return exit code:
#               0 - file included with `.` or `source` command
#               1 - file executed directly
#               2 - function error - missing arguments
# Naudojimas / Usage:  
#               is_script_sourced "$0" 'sh-helpers.sh' || return $? 2>/dev/null || exit $?
# =====================================================================================
is_script_sourced()(
  if [ "$#" -lt 2 ]; then
    lang_msg  'lt_LT=KLAIDA! Funkcija `is_script_sourced` reikalauja 2 argumentų, pateikta: %s' \
              '*=ERROR! Function `is_script_sourced` requires 2 arguments, provided: %s' \
              -- "$#" >&2
    return 2
  fi

  script_name="$1"
  name_to_check="$2"
  if [ "${script_name##*/}" = "${name_to_check}" ]; then
    lang_msg  'lt_LT=KLAIDA! Šis failas - tai biblioteka, neleidžiama vykdyti tiesiogiai.\nĮterpkite jį kaip šaltinį: . %s' \
              '*=ERROR! This file is a library and cannot be executed directly.\nPlease source it instead: . %s' \
              -- "${script_name}" >&2
    return 1
  fi
)
