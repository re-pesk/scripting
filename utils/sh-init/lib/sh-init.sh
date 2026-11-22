# shellcheck shell=sh
# shellcheck disable=2016

# Saugiklis, užtikrinantis kad šis failas bus naudojamas tik kaip įterptoji biblioteka.
# Vykdant tiesiogiai, $0 saugomas failo pavadinimas atitinka šį saugiklį.
# Guard clause to ensure this file is ONLY used as a sourced library.
# If executed directly, $0 will contain the script name, matching this guard.
script_name="${0##*/}"
case "${script_name}" in
  (sh-init.sh)
    case "${LANG%.*}" in
      (lt_LT) printf 'Klaida: Šis failas - tai biblioteka, tad negali būti vykdomas tiesiogiai.\nĮterpkite jį kaip šaltinį: . %s\n' "${script_name}" >&2 ;;
      (*)     printf 'Error: This file is a library and cannot be executed directly.\nPlease source it instead: . %s\n' "${script_name}" >&2 ;;
    esac
    exit 1
    ;;
esac
unset script_name

# Jeigu SH_INIT_LOADED kintamasis sukurtas ir lygus "true", failo įterpimas nutraukiamas.
# If variable SH_INIT_LOADED exists and is equal to "true", sourcing of file is terminated.
if [ -n "${SH_INIT_LOADED}" ] && [ "${SH_INIT_LOADED}" = "true" ]; then
  if [ "${DEBUG}" = 1 ]; then
    case "${LANG%.*}" in
      (lt_LT) printf 'Saugiklis: failas `%s` jau buvo įkeltas. Ciklas nutrauktas.\n' 'sh-init.sh' >&2 ;;
      (*)     printf 'Safeguard: file `%s` has already been loaded. The cycle was terminated.\n' 'sh-init.sh' >&2 ;;
    esac
  fi
  # shellcheck disable=SC2317
  return 0 2>/dev/null || exit 1
fi

SH_INIT_LOADED="true"

NL="
"

# ==========================================================================================
# Funkcija: lang_msg
# Aprašymas: Išrenka pranešimą pagal --lang=*, -lang=*, -l=* arba $LANG reikšmę.
#            Atsarginiai variantai (jei kalba nerasta): 'en_US=' arba '*='.
#            Argumentai po skirtuko '--' naudojami printf šablonui užpildyti.
#
# Function: lang_msg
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
    return 1
  fi

  # 2. Surenkame pranešimų argumentus iki skirtuko '--'
  # 2. Collect message arguments until the '--' delimiter
  msg_text="${NL}$(printf '%s\n' "$@")${NL}"
  has_values="false"
  values=""

  case "${msg_text}" in
    (*"${NL}--${NL}"*)
      has_values="true"
      values="${msg_text#*"${NL}--${NL}"}"
      msg_text="${msg_text%%"${NL}--${NL}"*}${NL}"
      ;;
  esac

  # 3. Atsarginių kalbų paieška: <lang_code>= -> en_US= -> *=
  # 3. Fallback resolution: <lang_code>= -> en_US= -> *=
  case "${msg_text}" in
    ( *"${NL}${lang_code}="* )
      ;;
    ( *"${NL}en_US="* )
      lang_code="en_US"
      ;;
    ( *"${NL}*="* )
      lang_code="*"
      ;;
    ( * )
      return 1
      ;;
  esac

  msg_text="${msg_text#*"${NL}${lang_code}="}"
  fmt="${msg_text%%"${NL}"*}"

  # 4. Jei buvo skirtukas '--', išvalome argumentus ir įkeliame reikšmes po '--'
  # 4. If '--' delimiter was present, clear args and load values after '--'
  if [ "${has_values}" = "true" ]; then
    set --
    if [ -n "${values}" ]; then
      values="${values%"${NL}"}"
      set -f
      IFS="${NL}"
      # shellcheck disable=SC2086
      set -- ${values}
      unset IFS
      set +f
    fi
  else
    set --
  fi

  # 5. Jei liko argumentų po '--', užpildome printf šabloną
  # 5. If arguments remain after '--', format the printf template
  if [ $# -gt 0 ]; then
    # shellcheck disable=SC2059
    printf "${fmt}\n" "$@" | {
      IFS= read -r pirma_eilute
      printf "%s\n" "${pirma_eilute}"
    }
    return 0
  fi

  printf '%s\n' "${fmt}"
)

# ===============================================================================
# Patikrina, ar nurodyta apvalkalo (shell) funkcija jau yra deklaruota.
# Jei funkcija egzistuoja, į standartinį klaidų srautą (stderr) išvedamas
# įspėjimas ir grąžinamas klaidos kodas 1.
#
# Parametrai:
#   $1 - Bibliotekos ar failo, kuris mėgina perrašyti funkciją, pavadinimas
#   $2 - Tikrinamos funkcijos pavadinimas
#
# Grąžinamos reikšmės:
#   0 - Funkcija neegzistuoja (saugu deklaruoti)
#   1 - Funkcija jau egzistuoja (įvyks perrašymas)
#
# ===============================================================================
#
# Checks if a given shell function is already defined in the current environment.
# If the function exists, prints a warning to standard error (stderr) and
# returns an exit status of 1.
#
# Arguments:
#   $1 - Name of the library or source file attempting to define the function
#   $2 - Name of the function to check
#
# Returns:
#   0 - Function does not exist (safe to define)
#   1 - Function already exists (will be overwritten)
# ===============================================================================

function_exists() {
  case "$(LC_ALL=C type "$2" 2>/dev/null)" in
    ( *"shell function"* )
      lang_msg \
        "lt_LT=ĮSPĖJIMAS: biblioteka '%s' mėgina perrašyti funkciją '%s'" \
        "en_US=WARNING: library '%s' attempts to overwrite function '%s'" \
        -- "$1" "$2" >&2
      return 1
      ;;
  esac
}
