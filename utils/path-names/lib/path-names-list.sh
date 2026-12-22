# shellcheck shell=sh

CURRENT_FILE="path-names-list.sh"

# Naudojamos funkcijos 'is_script_sourced' ir 'lang_msg' iš bibliotekos 'sh-helpers.sh'
# bei 'parent_name' ir 'base_name' iš 'path-names.sh'.
# Uses 'is_script_sourced' and 'lang_msg' from 'sh-helpers.sh',
# and 'parent_name' and 'base_name' from 'path-names.sh'.

if [ "${SH_HELPERS}" != "true" ] && [ -n "${APPS_LIB}" ] && [ -f "${APPS_LIB}/sh-helpers.sh" ]; then
  # shellcheck source=../../sh-helpers/lib/sh-helpers.sh
  . "${APPS_LIB}/sh-helpers.sh"
fi

if [ "${SH_HELPERS}" != "true" ]; then
  case "${LANG%%.*}" in
    (lt_LT) printf "Klaida! '%s' veikimui reikalinga biblioteka 'sh-helpers.sh'!\n" "${CURRENT_FILE}" >&2 ;;
    (*)     printf "Error! The library 'sh-helpers.sh' is required for '%s'!\n" "${CURRENT_FILE}" >&2 ;;
  esac
  return 1 2>/dev/null || exit 1
fi

is_script_sourced "$0" "${CURRENT_FILE}" || return "$?" 2>/dev/null || exit "$?"

if [ "${PATH_NAMES_LIST}" = "true" ]; then
  if [ "${DEBUG}" = 1 ]; then
    lang_msg "lt_LT=Saugiklis! Failas '%s' jau įterptas. Įterpimas nutrauktas." \
             "*=Safeguard! File '%s' has already been sourced. The sourcing was terminated." \
             -- "${CURRENT_FILE}" >&2
  fi
  return 0 2>/dev/null || exit 0
fi

if [ "${PATH_NAMES}" != "true" ] && [ -n "${APPS_LIB}" ] && [ -f "${APPS_LIB}/path-names.sh" ]; then
  # shellcheck source=./path-names.sh
  . "${APPS_LIB}/path-names.sh"
fi

if [ "${PATH_NAMES}" != "true" ]; then
  lang_msg "lt_LT=Klaida! '%s' veikimui reikalinga biblioteka 'path-names.sh'!" \
           "*=Error! The library 'path-names.sh' is required for '%s'!" \
           -- "${CURRENT_FILE}" >&2
  return 1 2>/dev/null || exit 1
fi

PATH_NAMES_LIST="true"
unset CURRENT_FILE

#=====================================================================================
# Funkcija:    _run_name_list
# Aprašymas:   Vidinė pagalbinė funkcija, apdorojanti kelių sąrašą naudojant
#              nurodytą vieno kelio funkciją (parent_name arba base_name).
# Parinktys:
#       (--delim|-delim|-d)=<tekstas>           išvesties skirtukas (numatytasis: :)
#       --                                      baigia parinkčių nuskaitymą
# Naudojimas:  _run_name_list <funkcija> [--delim=<skirtukas>] [--] <kelias>...
# Grąžina:     0                                sėkmės atveju,
#              1                                jei netinkamas bent vienas kelias,
#              2                                neteisingai iškvietus funkciją.
#
# Function:    _run_name_list
# Description: Internal helper that processes a list of paths using the specified
#              single-path function (parent_name or base_name).
# Options:
#       (--delim|-delim|-d)=<text>              output delimiter (default: :)
#       --                                      ends option parsing
# Usage:       _run_name_list <function> [--delim=<delimiter>] [--] <path>...
# Returns:     0                                on success,
#              1                                if any path operand is invalid,
#              2                                on invalid invocation.
#=====================================================================================
_run_name_list() (
  fn="$1"
  shift

  delim=":"
  res=""
  has_res=0

  for arg in "$@"; do
    case "${arg}" in
      (--)
        shift
        break
        ;;
      (-)
        break
        ;;
      (--delim|-delim|-d)
        lang_msg "lt_LT=KLAIDA! Parinkčiai %s trūksta reikšmės (=...)" \
                 "*=ERROR! Option %s requires a value (=...)" \
                 -- "${arg}" >&2
        exit 2
        ;;
      (--delim=*|-delim=*|-d=*)
        delim="${arg#*=}"
        ;;
      (--*|-*)
        lang_msg "lt_LT=KLAIDA! Veiksena %s_list: nežinoma parinktis %s" \
                 "*=ERROR! Mode %s_list: unknown option %s" \
                 -- "${fn%_name}" "${arg}" >&2
        exit 2
        ;;
      (*)
        break
        ;;
    esac
    shift
  done

  if [ "$#" -eq 0 ]; then
    lang_msg "lt_LT=KLAIDA! Veiksena %s_list: nenurodytas nė vienas kelias" \
             "*=ERROR! Mode %s_list: missing path operands" \
             -- "${fn%_name}" >&2
    exit 2
  fi

  for path_arg in "$@"; do
    out="$("${fn}" -- "${path_arg}")" || exit "$?"

    if [ "${has_res}" -eq 0 ]; then
      res="${out}"
      has_res=1
      continue
    fi

    res="${res}${delim}${out}"
  done

  printf '%s\n' "${res}"
)

#=====================================================================================
# Funkcija:    parent_name_list
# Aprašymas:   Išveda kiekvieno pateikto kelio tėvinį katalogą, atskirtą skirtuku.
#              Viduje kviečia funkciją parent_name.
# Parinktys:
#       (--delim|-delim|-d)=<tekstas>           išvesties skirtukas (numatytasis: :)
#       --                                      baigia parinkčių nuskaitymą
# Naudojimas:  parent_name_list [--delim=<skirtukas>] [--] <kelias>...
# Grąžina:     0                                sėkmės atveju,
#              1                                jei netinkamas bent vienas kelias,
#              2                                neteisingai iškvietus funkciją.
#
# Function:    parent_name_list
# Description: Prints the parent directory for each given path, separated by a
#              delimiter. Internally delegates to parent_name.
# Options:
#       (--delim|-delim|-d)=<text>              output delimiter (default: :)
#       --                                      ends option parsing
# Usage:       parent_name_list [--delim=<delimiter>] [--] <path>...
# Returns:     0                                on success,
#              1                                if any path operand is invalid,
#              2                                on invalid invocation.
#=====================================================================================
parent_name_list() {
  _run_name_list parent_name "$@"
}

#=====================================================================================
# Funkcija:    base_name_list
# Aprašymas:   Išveda paskutinį kiekvieno kelio segmentą, atskirtą skirtuku.
#              Viduje kviečia funkciją base_name.
# Parinktys:
#       (--delim|-delim|-d)=<tekstas>           išvesties skirtukas (numatytasis: :)
#       --                                      baigia parinkčių nuskaitymą
# Naudojimas:  base_name_list [--delim=<skirtukas>] [--] <kelias>...
# Grąžina:     0                                sėkmės atveju,
#              1                                jei netinkamas bent vienas kelias,
#              2                                neteisingai iškvietus funkciją.
#
# Function:    base_name_list
# Description: Prints the final component for each given path, separated by a
#              delimiter. Internally delegates to base_name.
# Options:
#       (--delim|-delim|-d)=<text>              output delimiter (default: :)
#       --                                      ends option parsing
# Usage:       base_name_list [--delim=<delimiter>] [--] <path>...
# Returns:     0                                on success,
#              1                                if any path operand is invalid,
#              2                                on invalid invocation.
#=====================================================================================
base_name_list() {
  _run_name_list base_name "$@"
}
