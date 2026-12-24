#!/usr/bin/env -S bash

# Vidinė pagalbinė funkcija testų pranešimų lokalizavimui
# Internal helper function for test runner localization
if ! declare -f _lang_msg > /dev/null; then
  _lang_msg() {
    case "${LANG%.*}" in
      (lt_LT) printf '%b' "$1" ;;
      (*)     printf '%b' "$2" ;;
    esac
  }
fi

# Gauti simbolinės nuorodos, naudotos šiam scenarijui iškviesti, pavadinimą
# Get the symlink name used to invoke this script
CALLED_AS=$(basename "$0")

# ==============================================================================
# INTERNAL HELPER FUNCTIONS
# ==============================================================================

# Funkcija pagalbos tekstui išvesti
# Function for displaying help text
_execute_help() {
  case "${CALLED_AS}" in
    (config-apps-links)
    _lang_msg "
  Komanda:
    ${CALLED_AS} <konfigūracinis_failas> <vykdomasis_failas-taikinys> <paskirties_katalogas>

  Parinktys:
    --help|-help|-h            - Išvedamas pagalbos pranešimas ir išeinama

  Aprašas:
    Visoms konfigūracijos faile esančioms aktyvioms komandoms paskirties kataloge sukuria absoliučiąsias simbolines nuorodas
    (saugias santykinių kelių atžvilgiu), nukreipiančias į pateiktą pagrindinį paleidiklį arba vykdomąjį failą.

  Pavyzdys:
    ${CALLED_AS} \"\${APPS_PATHS_CONF}\" \"\${APPS_BIN}/apps-launcher\" \"\${APPS_BIN}\"

" "
  Command:
    ${CALLED_AS} <config_file> <target_executable> <dest_dir>

  Options:
    --help|-help|-h            - Show this help message and exit

  Description:
    Creates absolute, relative-safe symlinks inside the destination directory
    pointing to the given core launcher or binary executable for all active commands from the configuration file.

  Example:
    ${CALLED_AS} \"\${APPS_PATHS_CONF}\" \"\${APPS_BIN}/apps-launcher\" \"\${APPS_BIN}\"

" >&2
      ;;
    (config-insert)
    _lang_msg "
  Komanda:
    ${CALLED_AS} <konfigūracinis failas> <komanda=kelias[:vykdomasis_failas]> [komanda2=kelias2...]

  Parinktys:
    --help|-help|-h            - Išvedamas pagalbos pranešimas ir išeinama

  Aprašas:
    Įterpia arba atnaujina aktyvius kelius ar užkomentuotus konfigūracijos įrašus faile.
    Po sėkmingo įterpimo automatiškai atlieka kodo struktūrai pritaikytą (code-aware) rikiavimą.
    Prieš atliekant bet kokią operaciją, sukuria atsarginę kopiją su laiko žyma.

  Pavyzdys:
    ${CALLED_AS} \"\${APPS_PATHS_CONF}\" \"apps-launcher=\${APPS_STORE}/apps-launcher/bin/:apps-launcher.sh\"

" "
  Command:
    ${CALLED_AS} <path_to_config_file> <command=path[:executable]> [command2=path2 ...]

  Options:
    --help|-help|-h            - Show this help message and exit

  Description:
    Inserts or updates active paths or commented configuration entries into the file.
    Automatically performs a code-aware sort after a successful insertion.
    Creates a timestamped backup before any operation takes place.

  Example:
    ${CALLED_AS} \"\${APPS_PATHS_CONF}\" \"apps-launcher=\${APPS_STORE}/apps-launcher/bin/:apps-launcher.sh\"

" >&2
      ;;
    (config-link)
    _lang_msg "
  Komanda:
    ${CALLED_AS} <vykdomasis_failas-taikinys> <paskirties_katalogas> <nuorodos_pavadinimas> [<nuorodos_pavadinimas2>...]

  Parinktys:
    --help|-help|-h            - Išvedamas pagalbos pranešimas ir išeinama

  Aprašas:
    Paskirties kataloge sukuria absoliučiąsias simbolines nuorodas (saugias santykinių kelių atžvilgiu), 
    nurodančias į pateiktą pagrindinį paleidiklį arba vykdomąjį failą.

  Pavyzdys:
    ${CALLED_AS} \"\${APPS_STORE}/apps-launcher/bin/apps-launcher.sh\" \"\${APPS_BIN}\" apps-launcher.sh apps-launcher

" "
  Command:
    ${CALLED_AS} <target_executable> <destination_directory> <link_name> [link_name2 ...]

  Options:
    --help|-help|-h            - Show this help message and exit

  Description:
    Creates absolute, relative-safe symlinks inside the destination directory
    pointing to the given core launcher or binary executable.

  Example:
    ${CALLED_AS} \"\${APPS_STORE}/apps-launcher/bin/apps-launcher.sh\" \"\${APPS_BIN}\" apps-launcher.sh apps-launcher

" >&2
      ;;
    (config-manager.sh|config-manager)
    _lang_msg "
  Komanda:
    ${CALLED_AS} <parinktys>
    ${CALLED_AS} <parinktys> <argumentai ...>
  
  Parinktys:
     --help|-help|-h              - Išvedamas pagalbos pranešimas ir išeinama
    (--mode|-mode|-m)=<command>   - Nurodoma vykdytina komanda 
  
  Galimos komandos:
    config-apps-links
    config-insert
    config-link
    config-remove
    config-sort
  
  Argumentai:
    žiūrėkite atskirų komandų pagalbos pranešimus
  
  Aprašas:
    Vykdo nurodytą komandą su likusiais argumentais

" "
  Usage:
    ${CALLED_AS} <options>
    ${CALLED_AS} <options> <arguments ...>
  
  Options:
     --help|-help|-h             - Show this help message and exit
    (--mode|-mode|-m)=<command>  - Specify the command to execute
  
  Available commands:
    config-apps-links
    config-insert
    config-link
    config-remove
    config-sort
  
  Arguments:
    for arguments see the command-specific help messages
  
  Description:
    Executes the specified command with the remaining arguments

" >&2
      ;;
    (config-remove)
      _lang_msg "
  Komanda: 
    ${CALLED_AS} <path_to_config_file> <command_name> [command_name2 ...]

  Parinktys:
    --help|-help|-h            - Išvedamas pagalbos pranešimas ir išeinama

  Aprašas:
    Pašalinamas vienas ar daugiau konfigūracijos įrašų arba komandų eilučių iš failo.
    Kiekvienam pateiktam komandos pavadinimui prašoma rankinio patvirtinimo (y/N).
    Prieš užbaigiant šalinimą, sukuriama konfigūracijos failo kopija su laiko žyma.

  Pavyzdys: 
    ${CALLED_AS} \"\${APPS_PATHS_CONF}\" \"apps_launcher\"

" "
  Command:
    ${CALLED_AS} <path_to_config_file> <command_name> [command_name2 ...]

  Options:
    --help|-help|-h            - Show this help message and exit

  Description:
    Removes one or more configuration entries or command lines from the file.
    Prompts for a manual confirmation (y/N) for each targeted command name.
    Creates a timestamped backup before completing the removal.

  Example: 
    ${CALLED_AS} \"\${APPS_PATHS_CONF}\" \"apps_launcher\"

" >&2
      ;;
    (config-sort)
    _lang_msg "
  Komanda:
    ${CALLED_AS} <path_to_config_file>

  Parinktys:
    --help|-help|-h            - Išvedamas pagalbos pranešimas ir išeinama

  Apprašas:
    Surikiuoja logiška tvarka visas failo eilutes, esančias žemiau viršutinės antraštės zonos (pažymėtos # ----).
    Išdėsto įrašus abėcėlės tvarka pagal komandos pavadinimą, užtikrinant, 
    kad užkomentuotos komandos natūraliai atsidurtų tiesiai virš savo aktyvių dublikatų.
    Jei funkcija iškviečiama savarankiškai, sukuria atsarginę failo kopiją su laiko žyma.

  Pavyzdys:
    ${CALLED_AS} \"\${APPS_PATHS_CONF}\"

" "
  Command:
    ${CALLED_AS} <path_to_config_file>
  
  Options:
    --help|-help|-h            - Show this help message and exit
  
  Description:
    Sorts all lines logically below the top header zone (marked by # ----).
    Orders records alphabetically by command name, ensuring commented targets
    naturally rank directly above their active duplicates.
    Creates a timestamped backup if called independently.

  Example:
    ${CALLED_AS} \"\${APPS_PATHS_CONF}\"

" >&2
      ;;
    (*)
    _lang_msg "KLAIDA! Neteisingas scenarijaus iškvietimas!\n" \
              "ERROR! Invalid script invocation!\n" >&2
      ;;
  esac
}

# Funkcija konfigūracijos failo eilutėms rikiuoti
# Function for sorting lines in a configuration file
_execute_sort() {
  TARGET_CONFIG="$1"
  TMP_FILE="${TARGET_CONFIG}.tmp"

  # Nepavykus sukurti laikino failo, išvedamas klaidos pranešimas ir nutraukiamas vykdymas
  # If creating a temporary file fails, output an error message and terminate execution.
  if ! : > "${TMP_FILE}"; then
    _lang_msg "KLAIDA! Nepavyko įrašyti į laikinąjį failą\n" \
              "ERROR! Failed to initialize temporary file.\n" >&2
    exit 1
  fi

  HEADER_LINES=0

  # Ieškomas tikslus antraštės skirtuko (# ----) eilutės numeris
  # Find the exact line number of the header separator (# ----)
  if grep -q "^# ----" "${TARGET_CONFIG}"; then
    HEADER_LINES=$(grep -n "^# ----" "${TARGET_CONFIG}" | head -n 1 | cut -d':' -f1)
  fi

  # Failo antraštės komentarai kopijuojami į laikinąjį failą
  # Copy the top header documentation comments entirely to the temporary file
  if [ "${HEADER_LINES}" -gt 0 ]; then
    head -n "${HEADER_LINES}" "${TARGET_CONFIG}" >> "${TMP_FILE}"
  fi

  # Apdoroti ir surikiuoti įrašai žemiau antraštės įrašomi į laikiną failą
  # Process and sort all entries below the header section, and write them to temporary file
  tail -n +"$((HEADER_LINES + 1))" "${TARGET_CONFIG}" | awk '/^[[:space:]]*$/ { next } { print }' | \
    sed -E 's/^([^#= ]+)=(.*)/\1=\t\0/ ; s/^# ([^= ]+)(.)(.*)/\1#\2\t\0/' | \
    sort -t$'\t' -k1,1 | \
    sed -E 's/^[^\t]*\t//' >> "${TMP_FILE}"

  # Laikino konfigūracijos failo pavadinimas keičiamas į įprastinį
  # The name of the temporary configuration file is changed to the standard one.
  if ! mv "${TMP_FILE}" "${TARGET_CONFIG}"; then
    _lang_msg "KLAIDA! Nepavyko atnaujinti originalaus konfigūracijos failo.\n" \
              "ERROR! Failed to update the original configuration file.\n" >&2
    exit 1
  fi
}

# ==============================================================================
# GLOBAL HELP INTERCEPTOR
# ==============================================================================

# Apdorojami scenarijaus argumentai
# Process script arguments
if [[ " $* " =~ [[:space:]]-(-?mode|m)=.*[[:space:]] ]]; then
  NEW_ARGS=()
  for arg in "$@"; do
    case "${arg}" in
      (-m=*|-mode=*|--mode=*)
        # Remove prefix and get value
        CALLED_AS="${arg#*=}"
        ;;
      (*)
        # Other arguments go to the new list
        NEW_ARGS+=("${arg}")
        ;;
    esac
  done
  # Naujasis masyvas verčiamas argumentais ($1, $2, ...)
  # The new array is translated into arguments ($1, $2, ...)
  set -- "${NEW_ARGS[@]}"
fi

# Tikrinami argumentai, ieškant pagalbos parinkties
# Check all arguments to catch a help flag
if [[ " $* " =~ [[:space:]]-(-?help|h)[[:space:]] ]]; then
  _execute_help
  exit 0
fi

# ==============================================================================
# FUNCTIONS FOR EACH UTILITY
# ==============================================================================

# Funkcija simbolinėms nuorodoms pagal konfigūracijos failos duomenis generuoti
# Function for generating symbolic links based on configuration file data
config_apps_links() {
  if [ "$#" -ne 3 ]; then
    _execute_help
    exit 1
  fi

  # Set values
  CONFIG_FILE="$1"
  TARGET_EXE="$2"
  DEST_DIR="$3"

  # Tikrinama, ar kongūracijos faials egzistuoja
  # Verify that the configuration file exists
  if [ ! -f "${CONFIG_FILE}" ]; then
    _lang_msg "KLAIDA! Konfigūracijos failo ${CONFIG_FILE} nėra.\n" \
              "ERROR! Configuration file ${CONFIG_FILE} not found.\n" >&2
    exit 1
  fi

  # Tikrinama, ar pagrindinis vykdomasis apps-launcher failas egzistuoja
  # Verify that the main apps-launcher executable exists
  if [ ! -f "${TARGET_EXE}" ]; then
    _lang_msg "KLAIDA! Paleidiklio vykdomojo failo ${TARGET_EXE} nėra.\n" \
              "ERROR! Target launcher executable ${TARGET_EXE} not found.\n" >&2
    exit 1
  fi

  # Tikrinama, ar paskirties katalogas egzistuoja
  # Verify that the destination directory exists
  if [ ! -d "${DEST_DIR}" ]; then
    _lang_msg "KLAIDA! Paskirties katalogo ${DEST_DIR} nėra.\n" \
              "ERROR! Destination directory ${DEST_DIR} does not exist.\n" >&2
    exit 1
  fi

  # Iš konfigūracijos failo išgaunami visų aktyvių komandų pavadinimai
  # Extract all active command names from the configuration file
  COMMAND_NAMES=$(grep -v "^#" "${CONFIG_FILE}" | grep "=" | cut -d'=' -f1 | tr '\n' ' ')

  # Neradus aktyvių komandų, išeinama iš scenarijaus
  # If no active commands are found, exit early
  if [ -z "${COMMAND_NAMES}" ]; then
    _lang_msg "PASTABA: Faile ${FILE} aktyvių komandų nėra.\n" \
              "NOTICE! No active commands found in ${FILE}.\n" >&2
    exit 0
  fi

  _lang_msg "Generuojamos simbolinės nuorodos: ${COMMAND_NAMES}\n" \
            "Generating symlinks for: ${COMMAND_NAMES}\n" >&2

  # Vykdomas „config-link“, nurodant paleidiklį, paskirties aplanką ir gautų komandų pavadinimus.
  # Execute config-link with the target launcher, destination folder, and all extracted command names
  # shellcheck disable=SC2086
  config_link "${TARGET_EXE}" "${DEST_DIR}" ${COMMAND_NAMES}
}

# Funkcija įrašui į konfiguracijos failą įterpti
# Function to insert an entry into the configuration file
config_insert() {
  if [ $# -lt 2 ]; then
    _execute_help
    exit 1
  fi

  TARGET_CONFIG="$1"
  shift

  # Jeigu nurodyto konfigūracijos failo nėra, išvedamas klaidos pranešimas ir baigiamas scenarijaus vykdymas
  # If the specified configuration file does not exist, an error message is displayed and script execution is terminated.
  if [ ! -f "${TARGET_CONFIG}" ]; then
    _lang_msg "KLAIDA! Konfigūracijos failo ${TARGET_CONFIG} nėra.\n" \
              "ERROR! Configuration file ${TARGET_CONFIG} not found.\n" >&2
    exit 1
  fi

  # Prieš atliekant įterpimą ar rūšiavimą, sukuriama atsarginė konfigūracijos failo kopija su laiko žyma.
  # Create a single timestamped backup copy of configuration file BEFORE any insertion and sorting takes place
  if ! cp -T "${TARGET_CONFIG}" "${TARGET_CONFIG}.$(date "+%Y%m%d-%H%M%S-%3N").${FUNCNAME[0]}"; then
    _lang_msg "KLAIDA! Nepavyko sukurti pradinio konfigūracijos failo atsarginės koijos.\n" \
              "ERROR! Failed to create initial configuration backup.\n" >&2
    exit 1
  fi

  ORIGINAL_PWD="${PWD}"
  CONFIG_DIR=$(dirname "${TARGET_CONFIG}")

  if ! cd "${CONFIG_DIR}"; then
    _lang_msg "KLAIDA! Nepavyko pereiti į ${CONFIG_DIR} katalogą.\n" \
              "ERROR! Could not change directory to ${CONFIG_DIR}.\n" >&2
    exit 1
  fi

  TMP_FILE=$(mktemp --tmpdir=. tmp_.XXXXXX)
  if [ -z "${TMP_FILE}" ]; then
    _lang_msg "KLAIDA! Nepavyko sukurti laikino failo.\n" \
              "ERROR! Failed to create temporary file.\n" >&2
    cd "${ORIGINAL_PWD}" || exit 1
    exit 1
  fi

  cat "$(basename "${TARGET_CONFIG}")" > "${TMP_FILE}"

  for NEW_LINE in "$@"; do
    if [[ "${NEW_LINE}" != *"="* ]]; then
      _lang_msg "KLAIDA! Neteisingas '${NEW_LINE}' formatas. Įvestis privalo turėti '='.\n" \
                "ERROR! Invalid format for '${NEW_LINE}'. Input must contain '='.\n" >&2
      continue
    fi

    NEW_CMD=$(echo "${NEW_LINE}" | cut -d'=' -f1)

    if grep -Fxq "${NEW_LINE}" "${TMP_FILE}"; then
      _lang_msg "PASTABA! Įrašas '${NEW_LINE}' jau yra ir jis identiškas. Praleidžiama.\n" \
                "NOTICE! Record '${NEW_LINE}' already exists and is identical. Skipping.\n" >&2
      continue
    fi

    EXISTING_LINE=$(grep "^${NEW_CMD}=" "${TMP_FILE}")

    if [ -n "${EXISTING_LINE}" ]; then
      _lang_msg "Komandos '${NEW_CMD}' įrašas jau yra, bet su skirtinga reikšme:
  Current: ${EXISTING_LINE}
  New:     ${NEW_LINE}" "Record for command '${NEW_CMD}' already exists with a different value:
  Current: ${EXISTING_LINE}
  New:     ${NEW_LINE}\n" >&2
      echo -n "$(
        _lang_msg "Ar norite jį perrašyti? (y/N): " \
                  "Do you want to overwrite it? (y/N): "
      )" >&2
      read -r RESPONSE < /dev/tty

      if [[ ! "${RESPONSE}" =~ ^[Yy]$ ]]; then
        _lang_msg "'${NEW_CMD}' atnaujinimas praleidžiamas.\n" \
                  "Skipping update for '${NEW_CMD}'.\n" >&2
        continue
      fi

      NESTED_TMP=$(mktemp --tmpdir=. tmp.XXXXXX)
      grep -v "^${NEW_CMD}=" "${TMP_FILE}" > "${NESTED_TMP}"
      mv "${NESTED_TMP}" "${TMP_FILE}"
    fi

    echo "${NEW_LINE}" >> "${TMP_FILE}"
    _lang_msg "'${NEW_CMD}' įrašas sėkmingai paruoštas.\n" \
              "Record for '${NEW_CMD}' successfully staged.\n" >&2
  done

  if ! mv "${TMP_FILE}" "$(basename "${TARGET_CONFIG}")"; then
    _lang_msg "KLAIDA! Nepavyko atnaujinti konfigūracijos failo.\n" \
              "ERROR! Failed to update the configuration file.\n" >&2
    rm -f "${TMP_FILE}"
    cd "${ORIGINAL_PWD}" || exit 1
    exit 1
  fi

  cd "${ORIGINAL_PWD}" || exit 1
  _lang_msg "Nauji įrašai sėkmingai įterpti. Pradedamas automatinis rūšiavimas...\n" \
            "New entries successfully inserted. Starting automatic sorting...\n" >&2

  # Perform sorting automatically without creating a second backup file
  _execute_sort "${TARGET_CONFIG}"
  _lang_msg "Konfigūracijos failo atnaujinimas ir rūšiavimas sėkmingai baigtas.\n" \
            "Configuration update and sorting completed successfully.\n" >&2
}

config_link() {
  if [ $# -lt 3 ]; then
    _execute_help
    exit 1
  fi

  TARGET_EXE="$1"
  DEST_DIR="$2"
  shift 2

  # Verify that the target binary or script exists
  if [ ! -f "${TARGET_EXE}" ]; then
    _lang_msg "KLAIDA! Vykdomojo failo '${TARGET_EXE}' rasti nepavyko.\n" \
              "ERROR! Target executable '${TARGET_EXE}' not found.\n" >&2
    exit 1
  fi

  # Verify that the destination folder exists
  if [ ! -d "${DEST_DIR}" ]; then
    _lang_msg "KLAIDA! Paskirties katalogas '${DEST_DIR}' neegzistuoja.\n" \
              "ERROR! Destination directory '${DEST_DIR}' does not exist.\n" >&2
    exit 1
  fi

  # Loop through all provided link names and create relative symlinks
  for LINK_NAME in "$@"; do
    if ! ln -frs "${TARGET_EXE}" -T "${DEST_DIR}/${LINK_NAME}"; then
      _lang_msg "KLAIDA! Nepavyko sukurti simbolinės nuorodos '${LINK_NAME}'.\n" \
                "ERROR! Failed to create symlink for '${LINK_NAME}'.\n" >&2
      continue
    fi
    _lang_msg "Simbolinė nuoroda sėkmingai sukurta: ${DEST_DIR}/${LINK_NAME} -> ${TARGET_EXE}\n" \
              "Symlink successfully created: ${DEST_DIR}/${LINK_NAME} -> ${TARGET_EXE}\n" >&2
  done
}

config_remove() {
  if [ $# -lt 2 ]; then
    _execute_help
    exit 1
  fi

  TARGET_CONFIG="$1"
  shift

  if [ ! -f "${TARGET_CONFIG}" ]; then
    _lang_msg "KLAIDA! Konfigūracijos failo ${TARGET_CONFIG} nėra.\n" \
              "ERROR! Configuration file ${TARGET_CONFIG} not found.\n" >&2
    exit 1
  fi

  ORIGINAL_PWD="${PWD}"
  CONFIG_DIR=$(dirname "${TARGET_CONFIG}")

  if ! cd "${CONFIG_DIR}"; then
    _lang_msg "KLAIDA! Nepavyko pereiti į katalogą ${CONFIG_DIR}.\n" \
              "ERROR! Could not change directory to ${CONFIG_DIR}.\n" >&2
    exit 1
  fi

  TMP_FILE=$(mktemp --tmpdir=. tmp.XXXXXX)
  if [ -z "${TMP_FILE}" ]; then
    _lang_msg "KLAIDA! Nepavyko sukurti laikino failo.\n" \
              "ERROR! Failed to create temporary file.\n" >&2
    cd "${ORIGINAL_PWD}" || exit 1
    exit 1
  fi

  cat "$(basename "${TARGET_CONFIG}")" > "${TMP_FILE}"

  for REMOVE_CMD in "$@"; do
    EXISTING_LINE=$(grep "^${REMOVE_CMD}=" "${TMP_FILE}")

    if [ -z "${EXISTING_LINE}" ]; then
      _lang_msg "PASTABA! Komandos '${REMOVE_CMD}' įrašo nėra. Praleidžiama.\n" \
                "NOTICE! Record for command '${REMOVE_CMD}' not found. Skipping.\n" >&2
      continue
    fi

    _lang_msg "Rastas komandos '${REMOVE_CMD}' įrašas:" \
              "Found record for command '${REMOVE_CMD}':" >&2
    echo "  ${EXISTING_LINE}" >&2
    echo -n "$(
      _lang_msg "Ar jūs tikrai norite jį pašalinti? (y/N): " \
                "Do you really want to remove it? (y/N): "
    )" >&2
    read -r RESPONSE < /dev/tty

    if [[ ! "${RESPONSE}" =~ ^[Yy]$ ]]; then
      _lang_msg "Praleidžiamas '${REMOVE_CMD}' šalinimas.\n" \
                "Skipping removal for '${REMOVE_CMD}'.\n" >&2
      continue
    fi

    NESTED_TMP=$(mktemp --tmpdir=. tmp.XXXXXX)
    if ! grep -v "^${REMOVE_CMD}=" "${TMP_FILE}" > "${NESTED_TMP}"; then
      if [ -s "${TMP_FILE}" ] && [ ! -s "${NESTED_TMP}" ] && [ "$(grep -vc "^${REMOVE_CMD}=" "${TMP_FILE}")" -ne 0 ]; then
        _lang_msg "KLAIDA! Nepavyko išfiltruoti komandos '${REMOVE_CMD}'.\n" \
                  "ERROR! Failed to filter the command '${REMOVE_CMD}'.\n" >&2
        rm -f "${NESTED_TMP}" "${TMP_FILE}"
        cd "${ORIGINAL_PWD}" || exit 1
        exit 1
      fi
    fi
    mv "${NESTED_TMP}" "${TMP_FILE}"
    _lang_msg "Komandos '${REMOVE_CMD}' įrašas sėkmingai paruoštas šalinti.\n" \
              "Record for '${REMOVE_CMD}' successfully staged for removal.\n" >&2
  done

  # Create a timestamped backup copy just before replacing the original configuration file
  if ! cp -T "$(basename "${TARGET_CONFIG}")" "$(basename "${TARGET_CONFIG}").$(date "+%Y%m%d-%H%M%S-%3N").${FUNCNAME[0]}"; then
    _lang_msg "KLAIDA! Nepavyko sukurti atsarginės konfigūracijos failo kopijos.\n" \
              "ERROR! Failed to create configuration backup.\n" >&2
    rm -f "${TMP_FILE}"
    cd "${ORIGINAL_PWD}" || exit 1
    exit 1
  fi

  if ! mv "${TMP_FILE}" "$(basename "${TARGET_CONFIG}")"; then
    _lang_msg "KLAIDA! Nepavyko atnaujinti konfigūracijos failo.\n" \
              "ERROR! Failed to update the configuration file.\n" >&2
    rm -f "${TMP_FILE}"
    cd "${ORIGINAL_PWD}" || exit 1
    exit 1
  fi

  cd "${ORIGINAL_PWD}" || exit 1
  _lang_msg "Konfigūraijos failo įrašų šalinimas baigtas.\n" \
            "Configuration removal process completed.\n" >&2
}

config_sort() {
  if [ $# -ne 1 ]; then
    _execute_help
    exit 1
  fi

  TARGET_CONFIG="$1"

  if [ ! -f "${TARGET_CONFIG}" ]; then
    _lang_msg "KLAIDA! Failas ${TARGET_CONFIG} neratas arba nėra įprastas failas.\n" \
              "ERROR! File ${TARGET_CONFIG} not found or is not a regular file.\n" >&2
    exit 1
  fi

  # Create a timestamped backup copy ONLY when config_sort is executed independently
  if ! cp -T "${TARGET_CONFIG}" "${TARGET_CONFIG}.$(date "+%Y%m%d-%H%M%S-%3N").${FUNCNAME[0]}"; then
    _lang_msg "KLAIDA! Nepavyko sukurti atsarginės konfigūracijos failo kopijos.\n" \
              "ERROR! Failed to create configuration backup.\n" >&2
    exit 1
  fi

  # Call the internal shared sorting routine
  _execute_sort "${TARGET_CONFIG}"
  
  _lang_msg "Sėkmingai išrūšiuotas: ${TARGET_CONFIG}\n" \
            "Successfully sorted: ${TARGET_CONFIG}\n" >&2
}

# ==============================================================================
# MAIN EXECUTION DISPATCHER
# ==============================================================================

case "${CALLED_AS}" in
  (config-apps-links)
    config_apps_links "$@"
    ;;
  (config-insert)
    config_insert "$@"
    ;;
  (config-link)
    config_link "$@"
    ;;
  (config-remove)
    config_remove "$@"
    ;;
  (config-sort)
    config_sort "$@"
    ;;
  (*)
    _lang_msg "\n  KLAIDA! Netinkamas skripto paleidimas.
  Paleiskite šį skriptą naudodami atitinkamas simbolines nuorodas (symlinks).\n" \
  "\n  ERROR! Invalid script invocation.
  Please call this script via appropriate symlinks.\n" >&2
    _execute_help
    exit 1
    ;;
esac
