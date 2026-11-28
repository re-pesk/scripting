[\[&nbsp;&uarr;&nbsp;\]](../readme.en.md "Go toward the start page")

*[Lithuanian](readme.lt.md)*

# app-launcher

Helper scripts that locate application executables when their installation directories are not in the `PATH` variable and they do not have symbolic links in directories included in `PATH`.

# Preparation

If the `${HOME}/.apps/bin` directory does not exist, create it and add the instruction to include it in the `PATH` variable to the `${HOME}/.profile` file.

## Installation

```bash
NL='
'

# ==============
# Installation
# ==============

# Create directory tree
: "${APPS_HOME:="${HOME}/.apps"}"
: "${APPS_STORE:="${APPS_HOME}/store"}"
: "${APPS_BIN:="${APPS_HOME}/bin"}"
: "${APPS_LIB:="${APPS_HOME}/lib"}"
[ -d "${APPS_HOME}" ] || mkdir -p "${APPS_HOME}"
[ -d "${APPS_STORE}" ] || mkdir -p "${APPS_STORE}"
[ -d "${APPS_BIN}" ] || mkdir -p "${APPS_BIN}"
[ -d "${APPS_LIB}" ] || mkdir -p "${APPS_LIB}"

# Add the ${APPS_BIN} directory to PATH
case ":${PATH}:" in
  ( *":${HOME}/.apps/bin:"* );;
  ( * ) export PATH="${APPS_BIN}${PATH:+:${PATH}}";;
esac

# Download project files from repository, extract them to ${APPS_STORE} directory and
# create symlink to readme files
if [ ! -d "${APPS_STORE}/app-launcher" ]; then
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/app-launcher

  mkdir -p "${APPS_STORE}/app-launcher/share/doc" && \
    ln -frs "${APPS_STORE}/app-launcher/"readme*.md "${APPS_STORE}/app-launcher/share/doc/"
fi

# Give execution rights to executables
chmod +x ~/.apps/store/app_launcher/bin/*

# Create symlinks to executables
"${APPS_STORE}/app-launcher/bin/config-manager.sh" --mode=config-link "${APPS_STORE}/app-launcher/bin/config-manager.sh" "${APPS_BIN}" config-link
config-link "${APPS_STORE}/app-launcher/bin/config-manager.sh" "${APPS_BIN}" config-app-links config-insert config-remove config-sort
config-link "${APPS_STORE}/app-launcher/bin/app-launcher.sh" "${APPS_BIN}" app-launcher
config-link "${APPS_STORE}/app-launcher/bin/app-docs.sh" "${APPS_BIN}" app-docs app-man app-md
config-link "${APPS_STORE}/app-launcher/lib/app-lib.sh" "${APPS_LIB}" app-lib.sh

# Create configuration file
[ -f "${HOME}/.apps/.app_paths.conf" ] || printf '%s\n' "# Configuration template for app-launcher
# Format: command=directory_path:actual_executable (colon and executable are optional)
# ----" > "${HOME}/.apps/.app_paths.conf"

# Check if the configuration is already in the file `.profile` to avoid duplicates
file_content="$(cat "${HOME}/.profile")"
case "${file_content}" in
  ( *'PATH="${APPS_BIN}${PATH:+:${PATH}}"'* )
    echo "Configuration already exists in ${HOME}/.profile"
    exit 1
    ;;
esac

# Check, if file `.profile` ends with newlines (\n)
insert=""
case "${file_content}" in
  ( *"$'\n\n'" ) ;;
  ( *"$'\n'" ) insert="${NL}" ;;
  ( * ) insert="${NL}${NL}" ;;
esac

# Create a multi-line string to insert into ${HOME}/.profile
TO_PROFILE="$(cat << 'STR'
# begin init app-launcher

# Define the root app-launcher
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

# end init app-launcher
STR
)"
    
# Create a timestamped backup
cp -T "${HOME}/.profile" "${HOME}/.profile.$(date "+%Y%m%d-%H%M%S-%3N").app-launcher"

# Append blank lines followed by the multi-line text
printf "${insert}${TO_PROFILE}" >> "${HOME}/.profile"
echo "Multi-line text with a leading blank line added to ${HOME}/.profile"

# ========================
# Including of library
# ========================

# Check if the configuration is already in the file `.bashrc` to avoid duplicates
file_content="$(cat "${HOME}/.bashrc")"
case "${file_content}" in
  ( *'. "${APPS_LIB}/app-lib.sh"'* )
    echo "Configuration already exists in ${HOME}/.bashrc"
    exit 1
    ;;
esac

# Check, if file .bashrc ends with newlines (\n)
insert=""
case "${file_content}" in
  ( *"$'\n\n'" ) ;;
  ( *"$'\n'" ) insert="${NL}" ;;
  ( * ) insert="${NL}${NL}" ;;
esac

# Create a multi-line string to insert into ${HOME}/.bashrc
TO_BASHRC="$(cat << 'STR'
# begin include app-lib.sh

if [ -r "${APPS_LIB}/app-lib.sh" ] ; then
  . "${APPS_LIB}/app-lib.sh"
fi

# end include app-lib.sh
STR
)"

# Create a timestamped backup
cp -T "${HOME}/.bashrc" "${HOME}/.bashrc.$(date "+%Y%m%d-%H%M%S-%3N").app-launcher"

# Append blank lines followed by the multi-line text
printf "${insert}${TO_BASHRC}" >> "${HOME}/.bashrc"
echo "Multi-line text with a leading blank line added to ${HOME}/.bashrc"

# Source ${APPS_LIB}/app-lib.sh library
. "${APPS_LIB}/app-lib.sh"
```

Before using, install [glow](../../install/misc/glow/glow_install.md).

## Usage

```bash
# Install Ballerina to ${APPS_STORE}/ballerina and then execute commands
config-link "${APPS_BIN}/app-launcher" "${APPS_BIN}" bal
config-insert "${HOME}/.app_paths.conf" "bal=${APPS_STORE}/ballerina/bin"
bal --version

# Install hyperfine to ${APPS_STORE}/hyperfine and then execute commands
config-link "${APPS_BIN}/app-launcher" "${APPS_BIN}" hyperfine
config-insert "${HOME}/.app_paths.conf" "hyperfine=${APPS_STORE}/hyperfine/bin"
hyperfine --version

app-docs hyperfine
app-man hyperfine
app-md hyperfine
```

## Library `lib/app-lib.sh`

* **Library directory check (`check_apps_lib_dir`):** Checks whether the `APPS_LIB` environment variable is set and verifies that the specified directory exists on the system. If the variable is unset or the directory is missing, it outputs an error message to `stderr` (in Lithuanian or English based on `LANG`) and terminates the script execution with exit code `1`.
* **Library file check (`check_lib`):** Checks whether one or more library files provided as arguments exist in the `APPS_LIB` directory. If no filename is provided or at least one of the specified files is missing, it outputs an error message to `stderr` and terminates the script execution with exit code `1`.

### Usage

When `app-launcher` is installed, `APPS_LIB` is set and the library is sourced automatically. If you want to use the library without `app-launcher`, before using the library functions, you must set the `APPS_LIB` environment variable and source the library itself:

```sh
#!/usr/bin/env -S sh

# Source the library
. "/path/to/lib/app-lib.sh"

# 1. Verify that the APPS_LIB variable and directory are valid
check_apps_lib_dir

# 2. Set the directory where libraries are stored
export APPS_LIB="/path/to/lib"

# 3. Verify that the APPS_LIB variable and directory are valid
check_apps_lib_dir

# 4. Verify that the required library files exist
check_lib "utils.sh" "logger.sh"

# If all checks pass, source the other libraries
. "${APPS_LIB}/other.sh"
. "${APPS_LIB}/another.sh"
```

### Testing

To run the automated unit tests for the library functions, execute the test script from the project root directory:

```sh
chmod +x test/app-lib-test.sh
./test/app-lib-test.sh
```

The test message language is automatically selected based on the system's `LANG` settings. To explicitly run the tests in a specific language:

```sh
# Lithuanian
LANG=lt_LT.UTF-8 ./test/app-lib-test.sh

# English
LANG=C ./test/app-lib-test.sh
```
