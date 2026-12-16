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
# Biblioteką paprastai įterpia 'apps-lib-loader'.
# The functions 'is_script_sourced' and 'lang_msg' from the 'sh-init.sh' library are used.
# The library is typically sourced by 'apps-lib-loader'.
 
# shellcheck source=../../sh-init/lib/sh-init.sh
. "${APPS_LIB}/sh-init.sh"

# Tikrinama, ar įterpta 'sh-init.sh' biblioteka
# Check if the 'sh-init.sh' library is included
if [ "${SH_INIT}" != "true" ]; then
  _lang_msg "Klaida! 'real-path-list.sh' veikimui reikalinga biblioteka 'sh-init.sh'!\n" \
            "Error! The library 'sh-init.sh' is required for 'real-path-list.sh'!\n" >&2
  return 0 2>/dev/null || exit 1
fi

# Saugiklis, užtikrinantis kad šis failas bus naudojamas tik kaip įteptoji biblioteka
# Vykdant tiesiogiai, $0 saugomas failo pavadinimas atitinka šį saugiklį.
# Guard clause to ensure this file is ONLY used as a sourced library.
# If executed directly, $0 will contain the script name, matching this guard.
is_script_sourced "$0" 'real-path-list.sh' || return "$?" 2>/dev/null || exit "$?"

# Jeigu REAL_PATH kintamasis sukurtas ir lygus "true", failo įterpimas nutraukiamas
# If variable REAL_PATH exists and is equal to "true", sourcing of file is terminated.
if [ "${REAL_PATH_LIST}" = "true" ]; then
  if [ "${DEBUG}" = 1 ]; then
    lang_msg  "lt_LT=Saugiklis! Failas '%s' jau įkeltas. Įkėlimas nutrauktas." \
              "*=Safeguard! File '%s' has already been loaded. The loading was terminated." \
              -- 'real-path-list.sh' >&2
  fi
  return 0 2>/dev/null || exit 1
fi

# Vieną kartą bibliotekos įkėlimo metu patikriname įrankių prieinamumą (0 - yra, 1 - nėra)
# Check tool availability once when loading the library (0 - exists, 1 - missing)
command -v realpath >/dev/null 2>&1
: "${REAL_PATH_HAS_REALPATH:=$?}"

command -v readlink >/dev/null 2>&1
: "${REAL_PATH_HAS_READLINK:=$?}"

# Apibrėžiame RS (Record Separator - ASCII 30 / aštuntainis 036) įrašų skyriklį
# Define RS (Record Separator - ASCII 30 / octal 036) record delimiter
RS="$(printf '\036')"

# ========================================================================================
# Funkcija:    real_path_map
# Aprašymas:   Suranda pilną tikrąjį failų kelią ir grąžina raktų-reikšmių žemėlapį (map).
#              Jei failo neranda tiesiogiai, ieško per $PATH ir $APPS_LIB. 
#              Rezultatus kaupia atskirtus RS (\036) skyrikliu be skyriklio pabaigoje.
#              Trūkstant argumentų, grąžina kodą 2. Neradusi failo, išveda 'raktas:' ir 
#              kodą 1.
#
# Function:    real_path_map
# Description: Resolves the full real path of files and returns a key-value map. 
#              If a file is not found directly, searches through $PATH and $APPS_LIB.
#              Accumulates results separated by RS (\036) with no trailing delimiter.
#              Returns exit code 2 if arguments are missing. prints 'key:' and code 1 
#              on missing files.
# ========================================================================================
real_path_map() (
  # Tikrinama, ar pateiktas bent vienas argumentas
  # Check if at least one argument is provided
  if [ $# -eq 0 ]; then
    lang_msg  'lt_LT=Klaida: Trūksta argumentų! Naudojimas: real_path_map <failas1> <failasN>...' \
              '*=Error: Missing arguments! Usage: real_path_map <file1> <fileN>...' >&2
    return 2
  fi

  exit_status=0

  # Išvalome kintamąjį, kad jis būtų neapibrėžtas prieš pirmąją iteraciją
  # Unset the variable so it remains undefined before the first iteration
  unset result

  # Apdorojamas kiekvienas funkcijai perduotas argumentas
  # Process each argument provided to the function
  for file_name in "$@"; do
    rp_result="$(real_path "${file_name}")"
    rp_status=$?
    case "${rp_status}" in
    ( 0 )
      # shellcheck disable=SC2030
      result="${result}${result+${RS}}${file_name}:${rp_result}"
      ;;
    ( 1 )
      result="${result}${result+${RS}}${file_name}:"
      exit_status=1
      ;;
    ( * )
      exit_status=2
      break
    esac
  done

  # Išvedame sukauptą rezultatų žemėlapį į stdout
  # Output the accumulated result map to stdout
  printf '%s' "${result}"
  return "${exit_status}"
)

# =====================================================================================
# Funkcija:    real_path_list_by_key
# Aprašymas:   Suranda reikšmes RS (\036) atskirtame duomenų žemėlapyje pagal raktus.
#              Rezultatus kaupia atskirtus RS (\036) skyrikliu be skyriklio pabaigoje.
#              Trūkstant argumentų grąžina kodą 2 ir išeina. Neradus rakto – išveda
#              tuščią reikšmę, tęsia darbą ir pabaigoje grąžina kodą 1.
#
# Function:    real_path_list_by_key
# Description: Finds values in an RS (\036) separated data map by keys.
#              Accumulates results separated by RS (\036) with no trailing delimiter.
#              Returns exit code 2 and exits if arguments are missing. On missing keys,
#              outputs an empty value, continues processing, and returns code 1.
# =====================================================================================
real_path_list_by_key() (
  real_path_map="$1"
  shift

  # Tikriname, ar pateikti duomenys ir bent vienas ieškomas raktas
  # Check if the data and at least one target key are provided
  if [ -z "${real_path_map}" ] || [ $# -eq 0 ]; then
    lang_msg  'Klaida: Trūksta argumentų! Naudojimas: real_path_list_by_key <duomenys> <raktas1> <raktasN>...' \
              'Error: Missing arguments! Usage: real_path_list_by_key <data> <key1> <keyN>...' >&2
    return 2
  fi

  exit_status=0
  unset result

  # Ieškome kiekvieno perduoto rakto duomenų žemėlapyje iki pat pabaigos
  # Search for each provided key in the data map until the end
  for target_key in "$@"; do
    key_found=0
    remaining_map="${real_path_map}"
    has_more=1

    # Skaidome duomenų žemėlapį pagal RS skyriklį
    # Split the data map using the RS delimiter
    while [ "${has_more}" -eq 1 ]; do
      case "${remaining_map}" in
        ( *"${RS}"* )
          record="${remaining_map%%"${RS}"*}"
          remaining_map="${remaining_map#*"${RS}"}"
          ;;
        ( * )
          record="${remaining_map}"
          has_more=0
          ;;
      esac

      [ -z "${record}" ] && continue

      current_key="${record%%:*}"
      if [ "${current_key}" = "${target_key}" ]; then
        current_value="${record#*:}"
        # shellcheck disable=SC2030,SC2031
        result="${result}${result+${RS}}${current_value}"
        key_found=1
        break
      fi
    done

    # Jei raktas nerastas, prijungiame tuščią reikšmę, fiksuojame kodą 2 ir tęsiame
    # If the key is not found, append an empty value, set code 2, and continue
    if [ "${key_found}" -eq 0 ]; then
      lang_msg  "lt_LT=Klaida: Raktas '%s' duomenyse nerastas." \
                "*=Error: Key '%s' not found in the data map." \
                -- "${target_key}" >&2
      result="${result}${result+${RS}}"
      exit_status=1
    fi
  done

  # Išvedame visus sukauptus rezultatus ir grąžiname galutinį kodą (0 arba 2)
  # Output all accumulated results and return the final code (0 or 2)
  printf '%s' "${result}"
  return "${exit_status}"
)

# ==============================================================================
# Funkcija:    real_path_list
# Aprašymas:   Suranda ir išveda tikruosius failų kelius, atskirtus RS (\036).
#              Trūkstant argumentų grąžina kodą 2. Neradus bent vieno failo – 
#              kodą 1.
#
# Function:    real_path_list
# Description: Resolves and outputs the real file paths separated by RS (\036).
#              Returns exit code 2 if arguments are missing, and code 1 
#              on missing files.
# ==============================================================================
real_path_list() (
  # Tikriname, ar pateiktas bent vienas argumentas
  # Check if at least one argument is provided
  if [ $# -lt 1 ]; then
    lang_msg  'Klaida: Trūksta argumentų! Naudojimas: real_path_list <failas1> <failasN>...' \
              'Error: Missing arguments! Usage: real_path_list <file1> <fileN>...' >&2
    return 2
  fi

  # Sugeneruojame visų failų kelių žemėlapį ir išgauname galutines reikšmes
  # Generate the path map for all files and extract the final values
  real_path_map="$(real_path_map "$@")"
  exit_status=$?

  real_path_list_by_key "${real_path_map}" "$@"
  by_key_status=$?

  if [ "${by_key_status}" -eq 1 ]; then
    exit_status=1
  fi

  return "${exit_status}"
)

# ===============================================================================
# Funkcija:    real_dir_list
# Aprašymas:   Suranda ir išveda tikruosius katalogų kelius, atskirtus RS (\036).
#              Naudoja 'real_path_list' ir nukerpa failų pavadinimus atmintyje.
#              Neradus failo, išveda tuščią reikšmę tarp skyriklių ir grąžina 
#              kodą 1. Trūkstant argumentų grąžina kodą 2.
#
# Function:    real_dir_list
# Description: Finds and outputs the real directory paths separated by RS (\036).
#              Calls 'real_path_list' and strips filenames in memory.
#              If a file is missing, outputs an empty value between delimiters
#              and returns code 1. Returns code 2 if arguments are missing.
# ===============================================================================
real_dir_list() (
  # Tikriname, ar pateiktas bent vienas argumentas
  # Check if at least one argument is provided
  if [ $# -eq 0 ]; then
    lang_msg  'lt_LT=Klaida: Trūksta argumentų! Naudojimas: real_dir_list <failas1> <failasN>...' \
              '*=Error: Missing arguments! Usage: real_dir_list <file1> <fileN>...' >&2
    return 2
  fi

  # Iškviečiame real_path_list ir perimame jos sugeneruotą sąrašą bei išeities kodą
  # Call real_path_list and capture its generated list and exit status
  remaining_paths="$(real_path_list "$@")"
  exit_status=$?

  unset result
  has_more=1

  # Skaidome RS atskirtus kelius ir nukerpame failų pavadinimus
  # Parse RS-separated paths and strip the filenames
  while [ "${has_more}" -eq 1 ]; do
    case "${remaining_paths}" in
      ( *"${RS}"* )
        resolved_path="${remaining_paths%%"${RS}"*}"
        remaining_paths="${remaining_paths#*"${RS}"}"
        ;;
      ( * )
        resolved_path="${remaining_paths}"
        has_more=0
        ;;
    esac

    # Jei kelias tuščias (failas nebuvo rastas), išlaikome tuščią įrašą tarp RS skyriklių
    # If the path is empty (file was not found), preserve the empty record between RS delimiters
    if [ -z "${resolved_path}" ]; then
      # shellcheck disable=SC2030,SC2031
      result="${result}${result+${RS}}"
      continue
    fi

    # Greitas katalogo kelio išgavimas integruotu parametrų karpymu (be 'dirname')
    # Fast directory path extraction via built-in parameter expansion (without 'dirname')
    dir_path="${resolved_path%/*}"
    : "${dir_path:=/}"

    result="${result}${result+${RS}}${dir_path}"
  done

  # Išvedame sukauptus katalogų kelius į stdout
  # Output the accumulated directory paths to stdout
  printf '%s' "${result}"
  return "${exit_status}"
)

# Patvirtinama, kad biblioteka įkelta
# Confirm that the library is loaded
REAL_PATH_LIST="true"
