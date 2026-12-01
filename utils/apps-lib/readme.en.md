[\[&nbsp;&uarr;&nbsp;\]](../readme.en.md "Go toward the start page")

*[Lithuanian](readme.lt.md)*

# apps-lib

Helper functions to use with `apps-launcher`.

## Preparation

If `apps-launcher` is not present on the system, install it.

## Installation

```bash
NL='
'

# ==============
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

# Create symlinks to libraries' files
config-link "${APPS_STORE}/apps-lib/lib/apps-lib.sh" "${APPS_LIB}" apps-lib.sh

# Check if the configuration is already in the file `.bashrc` to avoid duplicates
file_content="$(cat "${HOME}/.bashrc")"
case "${file_content}" in
  ( *'. "${APPS_LIB}/apps-lib.sh"'* )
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
# begin include apps-lib.sh

if [ -r "${APPS_LIB}/apps-lib.sh" ] ; then
  . "${APPS_LIB}/apps-lib.sh"
fi

# end include apps-lib.sh
STR
)"

# Create a timestamped backup
cp -T "${HOME}/.bashrc" "${HOME}/.bashrc.$(date "+%Y%m%d-%H%M%S-%3N").apps-lib"

# Append blank lines followed by the multi-line text
printf "${insert}${TO_BASHRC}" >> "${HOME}/.bashrc"
echo "Multi-line text with a leading blank line added to ${HOME}/.bashrc"

# Source ${APPS_LIB}/apps-lib.sh library
. "${APPS_LIB}/apps-lib.sh"
```

## Functions in the library

* **Library directory check (`check_apps_lib_dir`):** Checks whether the `APPS_LIB` environment variable is set and verifies that the specified directory exists on the system. If the variable is unset or the directory is missing, it outputs an error message to `stderr` (in Lithuanian or English based on `LANG`) and terminates the script execution with exit code `1`.
* **Library file check (`check_lib`):** Checks whether one or more library files provided as arguments exist in the `APPS_LIB` directory. If no filename is provided or at least one of the specified files is missing, it outputs an error message to `stderr` and terminates the script execution with exit code `1`.

### Usage

When `apps-launcher` is installed, `APPS_LIB` is set and the library is sourced automatically. If you want to use the library without `apps-launcher`, before using the library functions, you must set the `APPS_LIB` environment variable and source the library itself:

```sh
#!/usr/bin/env -S sh

# Source the library
. "/path/to/lib/apps-lib.sh"

# 1. Verify that the APPS_LIB variable and directory are valid
check_apps_lib_dir

# 2. Set the directory where libraries are stored
export APPS_LIB="/path/to/lib"

# 3. Verify that the APPS_LIB variable and directory are valid
check_apps_lib_dir

# 4. Verify that the required library files exist
check_lib "other.sh" "another.sh"

# If all checks pass, source the other libraries
. "${APPS_LIB}/other.sh"
. "${APPS_LIB}/another.sh"
```

### Testing

To run the automated unit tests for the library functions, execute the test script from the project root directory:

```sh
chmod +x test/apps-lib-test.sh
./test/apps-lib-test.sh
```

The test message language is automatically selected based on the system's `LANG` settings. To explicitly run the tests in a specific language:

```sh
# Lithuanian
LANG=lt_LT.UTF-8 ./test/apps-lib-test.sh

# System default language
LANG=C ./test/apps-lib-test.sh
```
