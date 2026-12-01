#!/usr/bin/env -S bash
# shellcheck disable=SC1091,SC2016,SC2059

NL='
'

# ==============
# Diegimas
# Installation
# ==============

if [ -z "${APPS_HOME}" ] || [ ! -d "${APPS_HOME}" ]; then
  case "${LANG%%.*}" in
    ( lt_LT ) echo 'Klaida! Pirmiau įdiekite `apps-laucher`!';;
    ( * )     echo 'Error! Install `apps-launcher` first!';;
  esac
fi

if [ ! -d "${APPS_STORE}/apps-lib" ]; then
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/apps-lib

  mkdir -p "${APPS_STORE}/apps-lib/share/doc" && \
    ln -frs "${APPS_STORE}/apps-lib/"readme*.md "${APPS_STORE}/apps-lib/share/doc/"
fi

# Sukurti simbolines nuorodas į bibliotekų failus
# Create symlinks to libraries' files
config-link "${APPS_STORE}/apps-lib/lib/apps-lib.sh" "${APPS_LIB}" apps-lib.sh

# Kad būtų išvengta pasikartojimų, tikrinama, ar konfigūavimo nuostatos jau yra faile `.bashrc`
# Check if the configuration is already in the file `.bashrc` to avoid duplicates
file_content="$(cat "${HOME}/.bashrc")"
case "${file_content}" in
  ( *'. "${APPS_LIB}/apps-lib.sh"'* )
    echo "Configuration already exists in ${HOME}/.bashrc"
    exit 1
    ;;
esac

# Tikrinama, ar failas .bashrc baigiasi naujomis eilutėmis (\n)
# Check, if file .bashrc ends with newlines (\n)
insert=""
case "${file_content}" in
  ( *"$'\n\n'" ) ;;
  ( *"$'\n'" ) insert="${NL}" ;;
  ( * ) insert="${NL}${NL}" ;;
esac

# Sukuriamas daugiaeilis tekstas įterpti į ${HOME}/.bashrc
# Create a multi-line string to insert into ${HOME}/.bashrc
TO_BASHRC="$(cat << 'STR'
# begin include apps-lib.sh

if [ -r "${APPS_LIB}/apps-lib.sh" ] ; then
  . "${APPS_LIB}/apps-lib.sh"
fi

# end include apps-lib.sh
STR
)"

# Išsaugomas atsarginis failas su pavadinime nurodyta sukūrimo data
# Create a timestamped backup
cp -T "${HOME}/.bashrc" "${HOME}/.bashrc.$(date "+%Y%m%d-%H%M%S-%3N").apps-lib"

# Pridedamos tuščios eilutės su daugiaeiliu tekstu
# Append blank lines followed by the multi-line text
printf "${insert}${TO_BASHRC}" >> "${HOME}/.bashrc"
echo "Multi-line text with a leading blank line added to ${HOME}/.bashrc"

# Įkeliamas bibliotekos ${APPS_LIB}/apps-lib.sh failas
# Source ${APPS_LIB}/apps-lib.sh library
. "${APPS_LIB}/apps-lib.sh"
