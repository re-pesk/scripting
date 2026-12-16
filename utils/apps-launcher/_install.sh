#!/usr/bin/env -S bash
# shellcheck disable=SC1091,SC2016,SC2059

NL='
'

# ============
# Diegimas
# Installation
# ============

# Sukuriamas katalogų medis
# Create directory tree
: "${APPS_HOME:="${HOME}/.apps"}"
: "${APPS_STORE:="${APPS_HOME}/store"}"
: "${APPS_BIN:="${APPS_HOME}/bin"}"
: "${APPS_LIB:="${APPS_HOME}/lib"}"
[ -d "${APPS_HOME}" ] || mkdir -p "${APPS_HOME}"
[ -d "${APPS_STORE}" ] || mkdir -p "${APPS_STORE}"
[ -d "${APPS_BIN}" ] || mkdir -p "${APPS_BIN}"
[ -d "${APPS_LIB}" ] || mkdir -p "${APPS_LIB}"

# ${APPS_BIN} katalogas įtraukiamas į PATH 
# Add the ${APPS_BIN} directory to PATH
case ":${PATH}:" in
  ( *":${HOME}/.apps/bin:"* );;
  ( * ) export PATH="${APPS_BIN}${PATH:+:${PATH}}";;
esac

# Projekto failai atsiunčiami iš repozitorijos, išskleidžiami ${APPS_STORE} kataloge,
# sukuriamos nuorodos į readme failus
# Download project files from repository, extract them to ${APPS_STORE} directory and
# create symlink to readme files
if [ ! -d "${APPS_STORE}/apps-launcher" ]; then
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/apps-launcher

  mkdir -p "${APPS_STORE}/apps-launcher/share/doc" && \
    ln -frs "${APPS_STORE}/apps-launcher/"readme*.md "${APPS_STORE}/apps-launcher/share/doc/"
fi

# Suteikiamos vykdymo teisės vykdomiesiems failams
# Give execution rights to executables
chmod +x ~/.apps/store/apps-launcher/bin/*

# Sukurti simbolines nuorodas į vykdomuosius failus
# Create symlinks to executables
"${APPS_STORE}/apps-launcher/bin/config-manager.sh" --mode=config-link "${APPS_STORE}/apps-launcher/bin/config-manager.sh" "${APPS_BIN}" config-link
config-link "${APPS_STORE}/apps-launcher/bin/config-manager.sh" "${APPS_BIN}" config-apps-links config-insert config-remove config-sort
config-link "${APPS_STORE}/apps-launcher/bin/apps-launcher.sh" "${APPS_BIN}" apps-launcher
config-link "${APPS_STORE}/apps-launcher/bin/apps-docs.sh" "${APPS_BIN}" apps-docs apps-man apps-md
config-link "${APPS_STORE}/apps-launcher/lib/apps-lib-loader.sh" "${APPS_LIB}" apps-lib-loader.sh

# ===============================

# Sukuriamas konfiguravimo failas
# Create configuration file
[ -f "${HOME}/.apps/.apps_paths.conf" ] || printf '%s\n' "# Configuration template for apps-launcher
# Format: command=directory_path:actual_executable (colon and executable are optional)
# ----" > "${HOME}/.apps/.apps_paths.conf"

# Kad būtų išvengta pasikartojimų, tikrinama, ar konfigūavimo nuostatos jau yra faile `.profile`
# Check if the configuration is already in the file `.profile` to avoid duplicates
file_content="$(cat "${HOME}/.profile")"
case "${file_content}" in
  ( *'PATH="${APPS_BIN}${PATH:+:${PATH}}"'* )
    echo "Configuration already exists in ${HOME}/.profile"
    exit 1
    ;;
esac

# Tikrinama, ar failas `.profile` baigiasi naujomis eilutėmis (\n)
# Check, if file `.profile` ends with newlines (\n)
insert=""
case "${file_content}" in
  ( *"$'\n\n'" ) ;;
  ( *"$'\n'" ) insert="${NL}" ;;
  ( * ) insert="${NL}${NL}" ;;
esac

# Sukuriamas daugiaeilis tekstas įterpti į ${HOME}/.profile
# Create a multi-line string to insert into ${HOME}/.profile
TO_PROFILE="$(cat << 'STR'
# begin init apps-launcher

# Define the root apps-launcher
export APPS_HOME="${HOME}/.apps"

# Define the paths for internal structure
export APPS_BIN="${APPS_HOME}/bin"
export APPS_LIB="${APPS_HOME}/lib"
export APPS_STORE="${APPS_HOME}/store"

# Safely add the custom bin directory to PATH
case ":$PATH:" in
  ( *":${APPS_BIN}:"* ) ;;
  ( * ) export PATH="${APPS_BIN}${PATH:+:${PATH}}" ;;
esac

if [ -r "${APPS_HOME}/.apps_paths.conf" ] ; then
  export APPS_PATHS_CONF="${APPS_HOME}/.apps_paths.conf"
fi

if [ -r "${APPS_HOME}/.apps_paths.conf" ] ; then
  export APPS_PRELOAD_CONF="${APPS_HOME}/.apps_preload.conf"
fi

# end init apps-launcher
STR
)"
    
# Išsaugomas atsarginis failas su pavadinime nurodyta sukūrimo data
# Create a timestamped backup
cp -T "${HOME}/.profile" "${HOME}/.profile.$(date "+%Y%m%d-%H%M%S-%3N").apps-launcher"

# Pridedamos tuščios eilutės su daugiaeiliu tekstu
# Append blank lines followed by the multi-line text
printf "${insert}${TO_PROFILE}" >> "${HOME}/.profile"
echo "Multi-line text with a leading blank line added to ${HOME}/.profile"

# =============================
# Sukuriamas .apps_preload.conf
# Creating .apps_preload.conf
# =============================

# Sukuriamas konfiguravimo failas
# Create configuration file
[ -f "${HOME}/.apps/.apps_preload.conf" ] || printf '%s\n' "# Preloaded libraries" > "${HOME}/.apps/.apps_preload.conf"

# Kad būtų išvengta pasikartojimų, tikrinama, ar konfigūavimo nuostatos jau yra faile `.bashrc`
# Check if the configuration is already in the file `.bashrc` to avoid duplicates
file_content="$(cat "${HOME}/.bashrc")"
case "${file_content}" in
  ( *'# begin include apps-launcher'* )
    echo "Configuration already exists in ${HOME}/.bashrc"
    exit 1
    ;;
esac

# Tikrinama, ar failas `.bashrc` baigiasi naujomis eilutėmis (\n)
# Check, if file `.bashrc` ends with newlines (\n)
insert=""
case "${file_content}" in
  ( *"$'\n\n'" ) ;;
  ( *"$'\n'" ) insert="${NL}" ;;
  ( * ) insert="${NL}${NL}" ;;
esac

# Sukuriamas daugiaeilis tekstas įterpti į ${HOME}/.bashrc
# Create a multi-line string to insert into ${HOME}/.bashrc
TO_BASHRC="$(cat << 'STR'
# begin include apps-launcher

if [ -r "${APPS_LIB}/apps-lib-loader.sh" ] ; then
  . "${APPS_LIB}/apps-lib-loader.sh"
fi

# end include apps-launcher
STR
)"
    
# Išsaugomas atsarginis failas su pavadinime nurodyta sukūrimo data
# Create a timestamped backup
cp -T "${HOME}/.bashrc" "${HOME}/.bashrc.$(date "+%Y%m%d-%H%M%S-%3N").apps-launcher"

# Pridedamos tuščios eilutės su daugiaeiliu tekstu
# Append blank lines followed by the multi-line text
printf "${insert}${TO_BASHRC}" >> "${HOME}/.bashrc"
echo "Multi-line text with a leading blank line added to ${HOME}/.bashrc"
