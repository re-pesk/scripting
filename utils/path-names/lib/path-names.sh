# shellcheck shell=sh

CURRENT_FILE="path-names.sh"

# Naudojamos funkcijos 'is_script_sourced' ir 'lang_msg' iš bibliotekos 'sh-helpers.sh'.
# Biblioteką įterpia 'apps-lib-loader'. Jeigu ne, ji įtraukiama tiesiogiai.
# The functions 'is_script_sourced' and 'lang_msg' from the 'sh-helpers.sh' library are used.
# The library is usually sourced by 'apps-lib-loader'. Otherwise, it is sourced directly.

if [ "${SH_HELPERS}" != "true" ] && [ -n "${APPS_LIB}" ] && [ -f "${APPS_LIB}/sh-helpers.sh" ]; then
  # shellcheck source=../../sh-helpers/lib/sh-helpers.sh
  . "${APPS_LIB}/sh-helpers.sh"
fi

# Tikrinama, ar įterpta 'sh-helpers.sh' biblioteka
# Check if the 'sh-helpers.sh' library is sourced
if [ "${SH_HELPERS}" != "true" ]; then
  case "${LANG%%.*}" in
    (lt_LT) printf "Klaida! '%s' veikimui reikalinga biblioteka 'sh-helpers.sh'!\n" "${CURRENT_FILE}" >&2 ;;
    (*)     printf "Error! The library 'sh-helpers.sh' is required for '%s'!\n" "${CURRENT_FILE}" >&2 ;;
  esac
  return 1 2>/dev/null || exit 1
fi

# Saugiklis, užtikrinantis, kad šis failas bus naudojamas tik kaip įterptoji biblioteka.
# Vykdant tiesiogiai, $0 saugomas failo pavadinimas atitinka šį saugiklį.
# Guard clause to ensure this file is ONLY used as a sourced library.
# If executed directly, $0 will contain the script name, matching this guard.
is_script_sourced "$0" "${CURRENT_FILE}" || return "$?" 2>/dev/null || exit "$?"

# Jeigu PATH_NAMES kintamasis sukurtas ir lygus "true", failo įterpimas nutraukiamas.
# If variable PATH_NAMES exists and is equal to "true", sourcing of file is terminated.
if [ "${PATH_NAMES}" = "true" ]; then
  if [ "${DEBUG}" = 1 ]; then
    lang_msg "lt_LT=Saugiklis! Failas '%s' jau įterptas. Įterpimas nutrauktas." \
             "*=Safeguard! File '%s' has already been sourced. The sourcing was terminated." \
             -- "${CURRENT_FILE}" >&2
  fi
  return 0 2>/dev/null || exit 0
fi

PATH_NAMES="true"
unset CURRENT_FILE

#=====================================================================================
# Funkcija:    parent_name
# Aprašymas:   Išveda vieno pateikto kelio tėvinį katalogą (dirname atitikmuo).
#              Nenaudoja jokių išorinių komandų.
# Parinktys:
#       --                                      baigia parinkčių nuskaitymą
# Naudojimas:  parent_name [--] <kelias>
# Grąžina:     0                                sėkmės atveju,
#              1                                jei kelias tuščias,
#              2                                neteisingai iškvietus funkciją (nežinoma
#                                               parinktis, nenurodytas arba nurodyta
#                                               daugiau nei vienas kelias).
#
# Function:    parent_name
# Description: Prints the parent directory for a single given path (dirname equivalent).
#              Uses no external commands.
# Options:
#       --                                      ends option parsing
# Usage:       parent_name [--] <path>
# Returns:     0                                on success,
#              1                                if the path is empty,
#              2                                on invalid invocation (unknown option,
#                                               missing path, or more than one path).
#=====================================================================================
parent_name() (
  for arg in "$@"; do
    case "${arg}" in
      (--)
        shift
        break
        ;;
      (-)
        break
        ;;
      (--*|-*)
        lang_msg "lt_LT=KLAIDA! Veiksena parent: nežinoma parinktis %s" \
                 "*=ERROR! Mode parent: unknown option %s" \
                 -- "${arg}" >&2
        exit 2
        ;;
      (*)
        break
        ;;
    esac
    shift
  done

  if [ "$#" -eq 0 ]; then
    lang_msg "lt_LT=KLAIDA! Veiksena parent: nenurodytas kelias" \
             "*=ERROR! Mode parent: missing path operand" >&2
    exit 2
  fi

  if [ "$#" -gt 1 ]; then
    lang_msg "lt_LT=KLAIDA! Veiksena parent: galima nurodyti tik vieną kelią" \
             "*=ERROR! Mode parent: only one path operand is allowed" >&2
    exit 2
  fi

  if [ -z "$1" ]; then
    lang_msg "lt_LT=KLAIDA! Veiksena parent: tuščias kelias" \
             "*=ERROR! Mode parent: empty path" >&2
    exit 1
  fi

  case "$1" in
    (/*|*/*)
      # Nukerpame '/' iš galo, paskutinį segmentą ir tarpinius '/' prieš jį.
      # Strip trailing '/', the final segment, and any '/' left before it.
      dir="${1%"${1##*[!/]}"}"
      dir="${dir%/*}"
      dir="${dir%"${dir##*[!/]}"}"
      printf '%s\n' "${dir:-/}"
      ;;
    (*)
      printf '.\n'
      ;;
  esac
)

#=====================================================================================
# Funkcija:    base_name
# Aprašymas:   Išveda vieno pateikto kelio paskutinį segmentą (basename atitikmuo).
#              Nenaudoja jokių išorinių komandų.
# Parinktys:
#       --                                      baigia parinkčių nuskaitymą
# Naudojimas:  base_name [--] <kelias>
# Grąžina:     0                                sėkmės atveju,
#              1                                jei kelias tuščias arba neturi segmento,
#              2                                neteisingai iškvietus funkciją.
#
# Function:    base_name
# Description: Prints the final component for a single given path (basename equivalent).
#              Uses no external commands.
# Options:
#       --                                      ends option parsing
# Usage:       base_name [--] <path>
# Returns:     0                                on success,
#              1                                if path is empty or has no component,
#              2                                on invalid invocation.
#=====================================================================================
base_name() (
  for arg in "$@"; do
    case "${arg}" in
      (--)
        shift
        break
        ;;
      (-)
        break
        ;;
      (--*|-*)
        lang_msg "lt_LT=KLAIDA! Veiksena base: nežinoma parinktis %s" \
                 "*=ERROR! Mode base: unknown option %s" \
                 -- "${arg}" >&2
        exit 2
        ;;
      (*)
        break
        ;;
    esac
    shift
  done

  if [ "$#" -eq 0 ]; then
    lang_msg "lt_LT=KLAIDA! Veiksena base: nenurodytas kelias" \
             "*=ERROR! Mode base: missing path operand" >&2
    exit 2
  fi

  if [ "$#" -gt 1 ]; then
    lang_msg "lt_LT=KLAIDA! Veiksena base: galima nurodyti tik vieną kelią" \
             "*=ERROR! Mode base: only one path operand is allowed" >&2
    exit 2
  fi

  if [ -z "$1" ]; then
    lang_msg "lt_LT=KLAIDA! Veiksena base: tuščias kelias" \
             "*=ERROR! Mode base: empty path" >&2
    exit 1
  fi

  out="${1%"${1##*[!/]}"}"
  if [ -z "${out}" ]; then
    lang_msg 'lt_LT=KLAIDA! Veiksena base: kelias "%s" neturi segmento pavadinimo' \
             '*=ERROR! Mode base: path "%s" has no component name' \
             -- "$1" >&2
    exit 1
  fi

  printf '%s\n' "${out##*/}"
)
