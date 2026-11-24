[\[&nbsp;&uarr;&nbsp;\]](../readme.lt.md "Eiti link pradinio puslapio")

*[Angliškai](readme.en.md)*

# app-launcher

Pagalbiniai scenarijai, leidžiantis surasti programų failus, kai tos programų diegimo katalogų nėra PATH kintamajame ir jos neturi simbolinių nuorodų aplankuose, įtrauktuose į PATH kintamąjį.

# Parengimas

Jeigu nėra sukurtas aplankas `${HOME}/.apps/bin`, sukurti ir įrašyti įtraukimo į `PATH` kintamąjį instrukciją į `${HOME}/.profile` failą.

## Diegimas

```bash
mkdir -p "${HOME}/.apps/store/app_launcher/bin"
mkdir -p "${HOME}/.apps/store/app_launcher/share/doc"
cp -t "${HOME}/.apps/store/app_launcher" _install.sh
cp -t "${HOME}/.apps/store/app_launcher/bin" bin/*
cp -t "${HOME}/.apps/store/app_launcher/share/doc" readme.md

chmod +x ~/.apps/store/app_launcher/bin/*

[ -f "${HOME}/.app_paths.conf" ] || printf '%s\n' "# Configuration template for app-launcher
# Format: command=directory_path:actual_executable (colon and executable are optional)
# ----" > "${HOME}/.app_paths.conf"

# Create a multi-line string using a Heredoc
read -r -d '' NEW_PATH << 'STR'
# begin init of custom ecosystem

# Define the root of custom ecosystem
export APPS_HOME="${HOME}/.apps"

# Define the paths for internal structure
export APPS_BIN="${APPS_HOME}/bin"
export APPS_LIB="${APPS_HOME}/lib"
export APPS_STORE="${APPS_HOME}/store"

# Safely add the custom bin directory to PATH
case ":$PATH:" in
  ( *":$APPS_BIN:"* ) ;;
  ( * ) export PATH="${APPS_BIN}${PATH:+:${PATH}}" ;;
esac

# end init of custom ecosystem
STR

# Check if the configuration is already there to avoid duplicates
# shellcheck disable=SC2016
if grep -q 'PATH="${APPS_BIN}${PATH:+:${PATH}}"' "${HOME}/.profile"; then
  echo "Configuration already exists in ${HOME}/.profile"
else
  eval "${NEW_PATH}"
  [ -d "${APPS_BIN}" ] || mkdir -p "${APPS_BIN}"
  # Create a timestamped backup
  cp -T "${HOME}/.profile" "${HOME}/.profile.$(date "+%Y%m%d-%H%M%S-%3N")"
  # Append a blank line ($'\n') followed by the multi-line text
  # shellcheck disable=SC1003,SC2016
  awk -v new_code="${NEW_PATH}" '{ print }
  /PATH="\$HOME\/\.local\/bin:\$PATH"/ { found=1; next }
  found && /fi/ { print ""; print new_code; found=0 }' \
  "${HOME}/.profile" > "${HOME}/.profile.tmp" && mv "${HOME}/.profile.tmp" "${HOME}/.profile"
  echo "Multi-line text with a leading blank line added to ${HOME}/.profile"
fi

"${APPS_STORE}/app-launcher/bin/config-manager.sh" --mode=config-link "${APPS_STORE}/app-launcher/bin/config-manager.sh" "${APPS_BIN}" config-link
config-link "${APPS_STORE}/app-launcher/bin/config-manager.sh" "${APPS_BIN}" config-app-links config-insert config-remove config-sort
config-link "${APPS_STORE}/app-launcher/bin/app-launcher.sh" "${APPS_BIN}" app-launcher
config-link "${APPS_STORE}/app-launcher/bin/app-docs.sh" "${APPS_BIN}" app-docs app-man app-md
config-link "${APPS_STORE}/app-launcher/lib/app-lib.sh" "${APPS_LIB}" app-lib.sh
```

Prieš naudodami įdiekite [glow](../../install/misc/glow/glow_install.md).

## Naudojimas

```bash
# Install Ballerina to ${APPS_STORE}/ballerina and then execute commands
# Įdiekite Balleriną į ${APPS_STORE}/store/ballerina ir įvykdykite komandas
config-link "${APPS_BIN}/app-launcher" "${APPS_BIN}" bal
config-insert "${HOME}/.app_paths.conf" "bal=${APPS_STORE}/ballerina/bin"
bal --version

# Install hyperfine to ${APPS_STORE}/hyperfine and then execute commands
# Įdiekite hyperfine į ${APPS_STORE}/hyperfine ir įvykdykite komandas
config-link "${APPS_BIN}/app-launcher" "${APPS_BIN}" hyperfine
config-insert "${HOME}/.app_paths.conf" "hyperfine=${APPS_STORE}/hyperfine/bin"
hyperfine --version

app-docs hyperfine
app-man hyperfine
app-md hyperfine
```
