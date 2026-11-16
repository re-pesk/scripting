[\[&nbsp;&uarr;&nbsp;\]](./readme.lt.md "Go toward the start page")

*[Lithuanian](coding_rules.lt.md)*

# Shell Coding Rules

## 1. Syntax, Formatting & Code Style

- **Symmetrical `case` Pattern Parentheses:**
  - All `case` patterns MUST be wrapped in symmetrical parentheses: `(pattern)` instead of the asymmetric `pattern)`.
  - Allowed code:

    ```sh
    case "$1" in
      (--file=*|-file=*|-f=*)
        FILE_PATH="${1#*=}"
        ;;
      (--help|-help|-h)
        show_help
        ;;
    esac
    ```

  - Disallowed code:

    ```sh
    case "${1}" in
      --file=*|-file=*|-f=*)
        FILE_PATH="${1#*=}"
        ;;
    esac
    ```

- **Indentation:**
  - Use strictly **2 spaces** per indentation level. Tabs are disallowed.
  - Inside `case` statements, indent the `(pattern)` by 2 spaces, and indent the body commands and `;;` terminator by 4 spaces.

- **Variable Expansion Bracing:**
  - All standard and user-defined variables MUST be wrapped in curly braces `${variable_name}` (e.g., `${FILE_PATH}`, `${i}`).
  - **Exception:** Special positional and shell parameters (`$0`, `$1`–`$9`, `$@`, `$*`, `$#`, `$?`, `$$`, `$!`) do NOT require braces unless followed immediately by alphanumeric characters or underscores (e.g., `${10}`, `${1}_suffix`).
  - (Inside `[[ ... ]]`, `${len}` MUST still be used instead of `$len`)

- **Variable Pattern Trimming Rule:**
  - When performing variable substring deletion or trimming (`${var#pattern}` or `${var%pattern}`), if the right-hand side is a variable, it MUST be strictly wrapped in double quotes to prevent the shell from interpreting its content as a glob pattern (e.g., `*`, `?`, `[...]`), unless this behavior is intentional.
  - Allowed code:

    ```sh
    clean_val="${raw_val#"${prefix}"}"
    ```

  - Disallowed code:

    ```sh
    clean_val="${raw_val#${prefix}}"
    ```

- **Early Return (Guard Clauses) Rule:**
  - Functions, loops, and scripts MUST favor the **Early Return** pattern (guard clauses) over deeply nested `if-else` blocks to minimize indentation depth and keep the primary logic at the top indentation level.
  - Evaluate invalid states, missing prerequisites, or edge cases first and exit immediately using `return` (inside functions), `continue`/`break` (inside loops), or `exit` (at the script level).
  - Allowed code:

    ```sh
    if [ ! -e "${file_path}" ]; then
      echo "File not found" >&2
      return 1
    fi

    process_file "${file_path}"
    ```

  - Disallowed code:

    ```sh
    if [ -e "${file_path}" ]; then
      process_file "${file_path}"
    else
      echo "File not found" >&2
      return 1
    fi
    ```

- **`case` Pattern Specificity & Ordering Rule:**
  - Because `case` statements evaluate patterns sequentially and execute the first match found, more specific patterns MUST always precede more general or wildcard patterns (both across separate branches and within pipe-separated `|` pattern lists).
  - For flag variants within a single `case` branch, patterns MUST be ordered from longest to shortest (double-dash long flag, single-dash long flag, short flag).
  - Allowed code:

    ```sh
    case "${arg}" in
      (--data=*|-data=*|-d=*)
        DATA="${arg#*=}"
        ;;
      (--*)
        echo "Unknown long option: ${arg}" >&2
        return 1
        ;;
      (-*)
        echo "Unknown short option: ${arg}" >&2
        return 1
        ;;
      (*)
        POSITIONAL_ARG="${arg}"
        ;;
    esac
    ```

  - Disallowed code:

    ```sh
    case "${arg}" in
      # This wildcard catches "--data=foo" and "-d=foo" before they reach specific branches
      (--*|-*)
        echo "Unknown option: ${arg}" >&2
        return 1
        ;;
      # Patterns aren't ordered from longest to shortest
      (-d=*|-data=*|--data=*)
        DATA="${arg#*=}"
        ;;
    esac
    ```

- **End of File (EOF) Newline Rule:**
  - Every file (both shell scripts and Markdown documents) MUST end with strictly a single trailing newline character (`\n`), ensuring no missing newlines and no extra trailing blank lines (`\n\n`).

- **Markdown Blank Line Rule:**
  - Always leave a blank line immediately before and immediately after every Markdown heading and fenced code block (delimited by `` ``` ``).
  - **Exceptions:**
    - Do not insert a leading blank line if the heading or fenced code block is at the very first line of the file.
    - Do not insert a trailing blank line (`\n\n`) if a fenced code block is at the very end of the file; a single trailing newline (`\n`) is sufficient.

## 2. Argument Parsing Rules

- **Flag Evaluation Before Positional Arguments:**
  - When parsing CLI or function arguments in a loop, flag options (starting with `-` or `--`) MUST be evaluated in the `case` statement **before** positional arguments.
  - Avoid unreachable code or "dead" branches caused by placing catch-all patterns (`*`) ahead of specific option flags.
  - Allowed code:

    ```sh
    while [ $# -gt 0 ]; do
      case "$1" in
        (--verbose|-verbose|-v)
          VERBOSE=true
          shift
          ;;
        (--*)
          echo "Unknown option: $1" >&2
          return 1
          ;;
        (*)
          POSITIONAL_ARGS="${POSITIONAL_ARGS} $1"
          shift
          ;;
      esac
    done
    ```

  - Disallowed code:

    ```sh
    while [ $# -gt 0 ]; do
      case "$1" in
        # (*) matches everything first
        (*)
          POSITIONAL_ARGS="${POSITIONAL_ARGS} $1"
          shift
          ;;
        # This code is dead
        (--verbose|-verbose|-v)
          VERBOSE=true
          shift
          ;;
      esac
    done
    ```

- **Flag Naming & Value Assignment Rule:**
  - Scripts and functions MUST strictly accept only the following flag formats:
    - **Long flags:** prefixed with either a single dash (`-flag`) or double dash (`--flag`).
    - **Short flags:** prefixed with a single dash followed by a single character (`-f`).
  - **Boolean flags:** Any flag passed without an equals sign (`=`) MUST be treated strictly as a single boolean toggle (e.g., `--verbose`, `-verbose`, `-v`). Multi-character flags with a single dash (e.g., `-vd`) are NOT split into bundled short flags; they are evaluated strictly as a single long boolean flag.
  - **Value-bearing flags:** Any flag that accepts a value MUST use the equals sign (`=`) to separate the flag name from its value in a single argument (e.g., `--dir=/path`, `-dir=/path`, `-d=/path`). Space-separated values (e.g., `-d /path` or `--dir /path`) are DISALLOWED.
  - Allowed code:

    ```sh
    case "$1" in
      (--verbose|-verbose|-v)
        VERBOSE=true
        ;;
      (--dir=*|-dir=*|-d=*)
        TARGET_DIR="${1#*=}"
        ;;
    esac
    ```

  - Disallowed code:

    ```sh
    # Space-separated values
    case "$1" in
      (--verbose|-verbose|-v)
        case "$2" in
          (--*|-*)
            VERBOSE=true
            shift
            ;;
          (*)
            VERBOSE_VAL="$2"
            shift 2
            ;;
        esac
        ;;
      (--dir|-dir|-d)
        case "$2" in
          (--*|-*)
            HAS_DIR=true
            shift 1
            ;;
          (*)
            TARGET_DIR="$2"
            shift 2
            ;;
        esac
        ;;
      (*)
        ...
        ;;
    esac
    ```

## 3. CLI and Function Flags across the Library

- Standardized flags across the library:
  - `--data=* | -data=* | -d=*` -> Input data stream.
  - `--sep=*  | -sep=*  | -s=*` -> Element separator character.
  - `--ksep=* | -ksep=* | -k=*` -> Key-value separator character.
  - `--mode=* | -mode=* | -m=*` -> Search context mode (default is "raw").
