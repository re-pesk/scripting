#!/usr/bin/env -S bash
# shellcheck disable=SC1091,SC2016,SC2059

NL='
'

# ==============
# Diegimas
# Installation
# ==============

# Tikrinama, ar `apps-launcher` įdiegtas
# Check if `apps-launcher` is installed
if [ -z "${APPS_HOME}" ] || [ ! -d "${APPS_HOME}" ]; then
  case "${LANG%%.*}" in
    ( lt_LT ) echo 'Klaida! Pirmiau įdiekite `apps-laucher`!';;
    ( * )     echo 'Error! Install `apps-launcher` first!';;
  esac
  exit 1
fi

# Tikrinama, ar yra `apps-helpers` failai
# Check if `apps-helpers` is installed
if [ ! -d "${APPS_STORE}/apps-helpers" ]; then
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/apps-helpers

  mkdir -p "${APPS_STORE}/apps-helpers/share/doc" && \
    ln -frs "${APPS_STORE}/apps-helpers/"readme*.md "${APPS_STORE}/apps-helpers/share/doc/"
fi

# Sukurti simbolinę nuorodą į bibliotekos failą
# Create symlink to library file
config-link "${APPS_STORE}/apps-helpers/lib/apps-helpers.sh" "${APPS_LIB}" apps-helpers.sh

# Kad būtų išvengta pasikartojimų, tikrinama, ar įrašas jau yra faile `.apps_preload.conf`
# Check if the record is already in the file `.apps_preload.conf` to avoid duplicates
file_content="$(cat "${APPS_PRELOAD_CONF}")"
case "${file_content}" in
  ( *'apps-helpers.sh'* )
    case "${LANG%%.*}" in
      ( lt_LT ) echo "Įrašas faile '${APPS_PRELOAD_CONF}' jau yra.";;
      ( * )     echo "Record already exists in ${APPS_PRELOAD_CONF}.";;
    esac
    exit 1
    ;;
  ( * ) ;;
esac

# Tikrinama, ar failas .apps_preload.conf baigiasi naujomis eilutėmis (\n)
# Check, if file .apps_preload.conf ends with newlines (\n)
insert=""
case "${file_content}" in
  ( *"$'\n'" ) ;;
  ( * ) insert="${NL}" ;;
esac

# Išsaugomas atsarginis failas su pavadinime nurodyta sukūrimo data
# Create a timestamped backup
cp -T "${APPS_PRELOAD_CONF}" "${APPS_PRELOAD_CONF}.$(date "+%Y%m%d-%H%M%S-%3N").apps-helpers"

# Pridedamos tuščios eilutės su daugiaeiliu tekstu
# Append blank lines followed by the multi-line text
printf "${insert}apps-helpers.sh\n" >> "${APPS_PRELOAD_CONF}"
case "${LANG%%.*}" in
  ( lt_LT ) echo "Bibliotekos pavadinimas pridėtas į '${APPS_PRELOAD_CONF}'.";;
  ( * )     echo "Name of the library is added to ${APPS_PRELOAD_CONF}.";;
esac

# Bibliotekos ${APPS_LIB}/apps-helpers.sh failas į dabartinę sesiją
# Source ${APPS_LIB}/apps-helpers.sh library to current session
. "${APPS_LIB}/apps-helpers.sh"
