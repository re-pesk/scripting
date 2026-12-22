[\[&nbsp;&uarr;&nbsp;\]](../readme.en.md "Go toward the start page")

*[In Lithuanian](./readme.lt.md)*

*Installation instructions: [in Lithuanian](./install.lt.md), [in English](./install.en.md).*

# sh-helpers.sh

A POSIX `sh`-compatible helper library for localized message formatting, function namespace collision prevention, and required library file validation.

## Project Structure

```text
.
├── lib/
│   └── sh-helpers.sh         # Main library file
├── tests/
│   └── sh-helpers-test.sh    # Automated test suite
├── install.en.md          # Installation instructions in English
├── install.lt.md          # Installation instructions in Lithuanian
├── readme.en.md           # Documentation in English
└── readme.lt.md           # Documentation in Lithuanian
```

## Features

* **Include & Direct Execution Guards:** Uses the `SH_HELPERS` environment variable to prevent duplicate sourcing and blocks direct execution of the library file.
* **Localized Messages (`lang_msg`):** Automatically selects strings matching `--lang=`, `-lang=`, `-l=`, or the system `$LANG` variable with a fallback chain (`<locale>=` -> `en_US=` -> `*=`) and `printf` template support.
* **Function Overwrite Control (`function_exist`):** Checks whether a function is already defined in the current environment and warns about potential conflicts.
* **File Availability Check (`file_exist`):** Verifies that one or more specified files exist and are readable, supporting an optional base directory flag.
* **Direct Execution Guard (`is_script_sourced`):** A guard function that verifies whether a script has been sourced as a library and blocks direct execution.

## Installation & Sourcing

For detailed installation and configuration steps, see [install.en.md](./install.en.md).

This file is a **library** and must not be executed directly. Source it into your script using the `.` (dot) command:

```sh
#!/bin/sh

. ./lib/sh-helpers.sh
```

To see debug messages when duplicate sourcing is prevented, set `DEBUG=1` before sourcing:

```sh
DEBUG=1 . ./lib/sh-helpers.sh
```

## API Reference

### `lang_msg [--lang=<locale>|-lang=<locale>|-l=<locale>] <messages...> [-- <printf_values...>]`

Selects a message string or `printf` template matching the specified locale option or the `$LANG` environment variable.

* **Locale Resolution:** If the first argument matches `--lang=*`, `-lang=*`, or `-l=*`, the specified locale is used. Otherwise, `$LANG` is used (defaulting to `en_US` if unset).
* **Fallback Order:** If the target locale is not found, `lang_msg` looks for `en_US=` first, and if that is absent, falls back to the wildcard template `*=`. Returns exit code `1` if no match is found.
* **Template Formatting:** All arguments after the `--` delimiter are passed to `printf` to populate the template. Only the first formatted line is output, preventing excess arguments from producing duplicate template lines.

**Examples:**

```sh
# 1. Using the \$LANG environment variable
LANG="en_US.UTF-8" lang_msg "lt_LT=Operacija sėkminga" "en_US=Operation successful"

# 2. Explicitly specifying locale and a wildcard fallback (*=)
lang_msg -l=fr_FR "lt_LT=Klaida" "*=Default error"

# 3. Using a printf template with arguments after '--'
lang_msg --lang=en_US.UTF-8 \
  "lt_LT=Failas '%s' turi %d eilučių" \
  "en_US=File '%s' has %d lines" \
  -- "report.txt" 42
```

### `function_exist [--lib=<library_name>|-lib=<library_name>|-l=<library_name>] <function_name> [<function_name2>...]`

Checks whether the specified shell function is already defined in the current session.

* **Returns `0`:** Function does not exist (safe to declare).
* **Returns `1`:** Function already exists; prints a localized warning to `stderr` about attempting to overwrite the function.

**Example:**

```sh
if function_exist --lib="my-library.sh" "my_function"; then
  my_function() {
    echo "Function successfully defined"
  }
fi
```

### `file_exist [--dir=<directory>|-dir=<directory>|-d=<directory>] <file1> [file2...]`

Checks whether all specified files exist and are readable (`[ -r ]`).

* **Base Directory Flag:** If the first argument matches `--dir=*`, `-dir=*`, or `-d=*`, the specified path is prepended to each file name being checked.
* **Error Handling:** If any file is missing or not readable, a localized error message is printed to `stderr` and **the entire script terminates** with exit code `1` (`exit 1`).

**Examples:**

```sh
# 1. Checking files by full or relative path
file_exist "./lib/utils.sh" "./lib/config.sh"

# 2. Checking multiple files inside a specified base directory
file_exist -d="/usr/local/lib/myapp" "core.sh" "network.sh" "logger.sh"
```

### `is_script_sourced <invoked_script_path> <library_name>`

A guard function ensuring that the script file is only used as a sourced library rather than executed directly.

* **Returns `0`:** The script is sourced as a library (the basename of `$1` does not match `$2`).
* **Returns `1`:** Fewer than 2 arguments were provided; prints an error message to `stderr`.
* **Returns `2`:** The file was executed directly (the basename of `$1` matches `$2`); prints instructions to `stderr` to source the file instead.

**Example:**

```sh
# At the top of your library file:
is_script_sourced "$0" 'mano-biblioteka.sh' || return $? 2>/dev/null || exit $?
```

## Testing

The test suite automatically adapts to the active `$LANG` locale (`lt_LT` or `en_US`). To run the tests:

```sh
chmod +x ./tests/sh-helpers-test.sh
./tests/sh-helpers-test.sh

# Or specify a particular language:
LANG="lt_LT.UTF-8" ./tests/sh-helpers-test.sh
```
