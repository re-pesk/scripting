[\[&nbsp;&uarr;&nbsp;\]](../readme.en.md "Go toward the start page")

*[Lithuanian](readme.lt.md)*

# apps-helpers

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

# Check if `apps-launcher` is installed
if [ -z "${APPS_HOME}" ] || [ ! -d "${APPS_HOME}" ]; then
  echo 'Error! Install `apps-launcher` first!'
  exit 1
fi

# Check if `apps-helpers` is installed
if [ ! -d "${APPS_STORE}/apps-helpers" ]; then
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/apps-helpers

  mkdir -p "${APPS_STORE}/apps-helpers/share/doc" && \
    ln -frs "${APPS_STORE}/apps-helpers/"readme*.md "${APPS_STORE}/apps-helpers/share/doc/"
fi

# Create symlink to library file
config-link "${APPS_STORE}/apps-helpers/lib/apps-helpers.sh" "${APPS_LIB}" apps-helpers.sh

# Check if the record is already in the file `.apps_preload.conf` to avoid duplicates
file_content="$(cat "${APPS_PRELOAD_CONF}")"
case "${file_content}" in
  ( *'apps-helpers.sh'* )
    echo "Record already exists in ${APPS_PRELOAD_CONF}."
    exit 1
    ;;
  ( * ) ;;
esac

# Check, if file .apps_preload.conf ends with newlines (\n)
insert=""
case "${file_content}" in
  ( *"$'\n'" ) ;;
  ( * ) insert="${NL}" ;;
esac

# Create a timestamped backup
cp -T "${APPS_PRELOAD_CONF}" "${APPS_PRELOAD_CONF}.$(date "+%Y%m%d-%H%M%S-%3N").apps-helpers"

# Append blank lines followed by the multi-line text
printf "${insert}apps-helpers.sh\n" >> "${APPS_PRELOAD_CONF}"
echo "Name of the library is added to ${APPS_PRELOAD_CONF}.";;

# Source ${APPS_LIB}/apps-helpers.sh library to current session
. "${APPS_LIB}/apps-helpers.sh"
```

## Functions in the library

* **Library directory check (`check_apps_lib_dir`):** Checks whether the `APPS_LIB` environment variable is set and verifies that the specified directory exists on the system. If the variable is unset or the directory is missing, it outputs an error message to `stderr` (in Lithuanian or English based on `LANG`) and terminates the script execution with exit code `1`.
* **Library file check (`check_lib`):** Checks whether one or more library files provided as arguments exist in the `APPS_LIB` directory. If no filename is provided or at least one of the specified files is missing, it outputs an error message to `stderr` and terminates the script execution with exit code `1`.

### Usage

When `apps-launcher` is installed, `APPS_LIB` is set and the library is sourced automatically. If you want to use the library without `apps-launcher`, before using the library functions, you must set the `APPS_LIB` environment variable and source the library itself:

```sh
#!/usr/bin/env -S sh

# Source the library
. "/path/to/lib/apps-helpers.sh"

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
chmod +x test/apps-helpers-test.sh
./test/apps-helpers-test.sh
```

The test message language is automatically selected based on the system's `LANG` settings. To explicitly run the tests in a specific language:

```sh
# Lithuanian
LANG=lt_LT.UTF-8 ./test/apps-helpers-test.sh

# System default language
LANG=C ./test/apps-helpers-test.sh
```
