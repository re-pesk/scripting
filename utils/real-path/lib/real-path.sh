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

# Naudojamos funkcijos 'is_script_sourced' ir 'lang_msg' iš bibliotekos 'sh-init.sh'.
# Biblioteką įterpia 'apps-lib-loader'.
# The functions 'is_script_sourced' and 'lang_msg' from the 'sh-init.sh' library are used.
# The library is typically sourced by 'apps-lib-loader'.
 
# shellcheck source=../../sh-init/lib/sh-init.sh
. "${APPS_LIB}/sh-init.sh"

# Tikrinama, ar įterpta 'sh-init.sh' biblioteka
# Check if the 'sh-init.sh' library is included
if [ "${SH_INIT}" != "true" ]; then
  _lang_msg "Klaida! 'real-path.sh' veikimui reikalinga biblioteka 'sh-init.sh'!\n" \
            "Error! The library 'sh-init.sh' is required for 'real-path.sh'!\n" >&2
  return 0 2>/dev/null || exit 1
fi

# Saugiklis, užtikrinantis kad šis failas bus naudojamas tik kaip įteptoji biblioteka
# Vykdant tiesiogiai, $0 saugomas failo pavadinimas atitinka šį saugiklį.
# Guard clause to ensure this file is ONLY used as a sourced library.
# If executed directly, $0 will contain the script name, matching this guard.
is_script_sourced "$0" 'real-path.sh' || return "$?" 2>/dev/null || exit "$?"

# Jeigu REAL_PATH kintamasis sukurtas ir lygus "true", failo įterpimas nutraukiamas
# If variable REAL_PATH exists and is equal to "true", sourcing of file is terminated.
if [ "${REAL_PATH}" = "true" ]; then
  if [ "${DEBUG}" = 1 ]; then
    # shellcheck disable=SC2016
    lang_msg  "lt_LT=Saugiklis! Failas '%s' jau įkeltas. Įkėlimas nutrauktas." \
              "*=Safeguard! File '%s' has already been loaded. The loading was terminated." \
              -- 'real-path.sh' >&2
  fi
  return 0 2>/dev/null || exit 1
fi

# Vieną kartą bibliotekos įkėlimo metu patikriname įrankių prieinamumą (0 - yra, 1 - nėra)
# Check tool availability once when loading the library (0 - exists, 1 - missing)
command -v realpath >/dev/null 2>&1
: "${REAL_PATH_HAS_REALPATH:=$?}"

command -v readlink >/dev/null 2>&1
: "${REAL_PATH_HAS_READLINK:=$?}"

# ==============================================================================
# Funkcija: real_path
# Aprašymas: Suranda ir išveda tikrąjį fizinį kelią iki vieno nurodyto failo.
#            Trūkstant argumentų grąžina kodą 1. Neradus failo ar esant sugadintai
#            nuorodai – išveda klaidą į stderr ir grąžina kodą 2.
#
# Function: real_path
# Description: Resolves and outputs the real physical path for a single file.
#              Returns exit code 2 if arguments are missing, and code 1 if the file
#              is missing or a symlink is broken.
# ==============================================================================
real_path() (
  # Tikrinama, ar pateiktas argumentas
  # Check if the file argument is provided
  if [ $# -eq 0 ]; then
    lang_msg  'lt_LT=Klaida: Trūksta argumento! Naudojimas: real_path <failas>' \
              '*=Error: Missing argument! Usage: real_path <file>' >&2
    return 2
  fi

  # Išsaugome pradinį katalogą, kad galėtume jį atstatyti po kiekvienos iteracijos
  # Save the initial working directory to restore it after each iteration
  orig_pwd="$(pwd)"

  file_name="$1"
  target="${file_name}"

  # Paverčiame kelią į absoliutų, jei įvestas santykinis
  # Convert input path to absolute if it is relative
  case "${target}" in
    ( /* ) ;;
    ( * )  target="${orig_pwd}/${target}" ;;
  esac

  # Tikriname, ar failas arba nuoroda egzistuoja nurodytame kelyje
  # Check if the file or symlink exists at the specified path
  if [ ! -e "${target}" ] && [ ! -L "${target}" ]; then
    # Ieškome vykdomojo failo sistemos $PATH keliuose
    # Search for the executable in system $PATH directories
    target="$(command -v "${file_name}")"

    case "${target}" in
      ( /* ) ;;
      ( * )
        # Tikriname, ar failas egzistuoja $APPS_LIB kataloge
        # Check if the file exists inside the $APPS_LIB directory
        if [ -z "${APPS_LIB}" ] || [ ! -e "${APPS_LIB}/${file_name}" ]; then
          lang_msg  "lt_LT=Klaida: Failas '%s' neegzistuoja." \
                    "*=Error: File '%s' does not exist." \
                    -- "${file_name}" >&2
          return 1
        fi
        target="${APPS_LIB}/${file_name}"
        ;;
    esac
  fi

  # --------------------------------------------------------------------------
  # 1. VARIANTAS: Tiesioginis kelio išrišimas naudojant 'realpath'
  # 1. VARIANT:   Direct path resolution using 'realpath'
  # --------------------------------------------------------------------------
  if [ "${REAL_PATH_HAS_REALPATH:-1}" -eq 0 ]; then
    full_path="$(realpath -- "${target}" 2>/dev/null)"
    if [ -z "${full_path}" ] || [ ! -e "${full_path}" ]; then
      lang_msg  "lt_LT=Klaida: Nuoroda '%s' yra sugadinta arba failas neegzistuoja." \
                "*=Error: Symlink '%s' is broken or file does not exist." \
                -- "${file_name}" >&2
      return 1
    fi

    printf '%s\n' "${full_path}"
    return 0
  fi

  # --------------------------------------------------------------------------
  # 2 ir 3 VARIANTAS: Nuorodų išrišimo ciklas ('readlink' arba 'ls -ld')
  # VARIANTS 2 & 3: Symlink resolution loop ('readlink' or 'ls -ld')
  # --------------------------------------------------------------------------
  full_path="${target}"
  broken_link=0

  # Sekame simbolines nuorodas, kol pasiekiame tikrąjį failą
  # Follow symbolic links iteratively until reaching the target file
  if [ "${REAL_PATH_HAS_READLINK:-1}" -eq 0 ]; then
    # 2. VARIANTAS: Išgauname nuorodos tikslą per 'readlink'
    # 2. VARIANT  : Retrieve link target via 'readlink'
    command_alias='readlink --'
  else
    command_alias='ls -ld --'
  fi
  
  while [ -L "${full_path}" ]; do
    link_target="$(${command_alias} "${full_path}")"
    if [ "${command_alias}" = 'ls -ld --' ]; then
      case "${link_target}" in
        ( *"->"* ) link_target="${link_target##* -> }" ;;
      esac
    fi

    # Greitas katalogo kelio išgavimas integruotu parametrų karpymu
    # Fast directory path extraction via built-in parameter expansion
    dir_name="${full_path%/*}"
    : "${dir_name:=/}"

    # Pereiname į nuorodos katalogą, kad teisingai išrištume santykinius kelius
    # Change to the link's directory to properly resolve relative targets
    if ! cd -- "${dir_name}" 2>/dev/null; then
      broken_link=1
      break
    fi

    # Pridedame visą kelią, jeigu nuorodos kelias santykinis
    # Add full path if target of symlink ir relative
    case "${link_target}" in
      ( /* ) full_path="${link_target}" ;;
      ( * )  full_path="${dir_name}/${link_target}" ;;
    esac
  done

  # Tikriname, ar nuoroda nenutrūkusi ir galutinis failas tikrai egzistuoja
  # Verify the symlink is not broken and the final target file exists
  if [ "${broken_link}" -eq 1 ] || [ ! -e "${full_path}" ]; then
    lang_msg  "lt_LT=Klaida: Nuoroda '%s' yra sugadinta." \
              "*=Error: Symlink '%s' is broken." \
              -- "${file_name}" >&2
    return 1
  fi

  # Išvalome galutinį fizinį katalogo kelią naudojant POSIX 'cd -P'
  # Resolve the final physical directory path using POSIX 'cd -P'
  dir_name="${full_path%/*}"
  : "${dir_name:=/}"
  final_dir="$(cd -P -- "${dir_name}" && pwd -P)"
  final_base="${full_path##*/}"

  # Apsauga nuo šakninio katalogo trigubo brūkšnio
  # Safeguard against root directory triple slash
  if [ "${final_dir}" = "/" ] && [ -z "${final_base}" ]; then
    printf '%s\n' "/"
  elif [ "${final_dir}" = "/" ]; then
    printf '%s\n' "/${final_base}"
  else
    printf '%s\n' "${final_dir}/${final_base}"
  fi

  return 0
)

# ==============================================================================
# Funkcija: real_dir
# Aprašymas: Suranda ir išveda tikrąjį fizinį kelią iki vieno nurodyto failo katalogo.
#            Naudoja 'real_path' ir nukerpa failo pavadinimą atmintyje.
#            Trūkstant argumentų grąžina kodą 2, neradus failo – kodą 1.
#
# Function: real_dir
# Description: Resolves and outputs the real physical directory path for a single file.
#              Calls 'real_path' and strips the filename in memory.
#              Returns exit code 2 if arguments are missing, and code 1 on error.
# ==============================================================================
real_dir() (
  # Tikrinama, ar pateiktas argumentas (savo pagalbos pranešimui išvesti)
  # Check if the file argument is provided (to output its own usage message)
  if [ $# -eq 0 ]; then
    lang_msg  'Klaida: Trūksta argumento! Naudojimas: real_dir <failas>' \
              'Error: Missing argument! Usage: real_dir <file>' >&2
    return 2
  fi

  # Iškviečiame real_path ir išsaugome jos išeities kodą
  # Call real_path and capture its exit status
  resolved_path="$(real_path "$1")"
  exit_status=$?

  # Jei real_path nepavyko, ji jau išvedė klaidą į stderr; tiesiog grąžiname jos kodą
  # If real_path failed, it already printed the error to stderr; simply return its code
  if [ "${exit_status}" -ne 0 ]; then
    return "${exit_status}"
  fi

  # Greitas katalogo kelio išgavimas integruotu parametrų karpymu (be 'dirname')
  # Fast directory path extraction via built-in parameter expansion (without 'dirname')
  dir_path="${resolved_path%/*}"
  : "${dir_path:=/}"

  printf '%s\n' "${dir_path}"
  return 0
)

# Patvirtinama, kad biblioteka įkelta
# Confirm that the library is loaded
REAL_PATH="true"
