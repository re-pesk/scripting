[\[&nbsp;&uarr;&nbsp;\]](../readme.en.md "Go toward the start page")

*[Lithuanian](readme.lt.md)*

# `path-names`

Pure POSIX `sh` libraries `lib/path-names.sh` and `lib/path-names-list.sh` providing `parent_name`, `base_name`, `parent_name_list`, and `base_name_list` to replace `dirname` and `basename` without invoking any external commands.

## Project Layout

- `lib/path-names.sh` — single-path functions (`parent_name`, `base_name`).
- `lib/path-names-list.sh` — list functions (`parent_name_list`, `base_name_list`).
- `test/path-names-test.sh` — automated test suite.
- `readme.lt.md` / `readme.en.md` — Lithuanian and English documentation.

## Requirements

- A POSIX-compliant shell (`sh`, such as `dash`, `ash`, or `bash`).
- The `APPS_LIB` environment variable pointing to the shared libraries directory.
- The `sh-helpers.sh` dependency installed at `${APPS_LIB}/sh-helpers.sh` (providing `is_script_sourced` and `lang_msg`).

## Functions

- `parent_name [--] <path>` — prints the parent directory of a single path.
- `base_name [--] <path>` — prints the final component of a single path.
- `parent_name_list [--delim=<delimiter>] [--] <path>...` — prints the parent directories of multiple paths separated by a delimiter (delegates to `parent_name`).
- `base_name_list [--delim=<delimiter>] [--] <path>...` — prints the final components of multiple paths separated by a delimiter (delegates to `base_name`).
- `_run_name_list <function> [--delim=<delimiter>] [--] <path>...` — internal helper that consumes `--delim` and delegates to the target single-path function.

## Options

- `--delim=<value>`, `-delim=<value>`, `-d=<value>` — delimiter between multiple outputs (valid only in `parent_name_list` and `base_name_list`; must use `=` within a single argument; defaults to `:`).
- `--` — ends option parsing so subsequent arguments (even those starting with `-` or `--`) are treated as paths.

A standalone `-` is treated as a positional path argument.

## Exit Statuses

- `0` — all provided path operands were processed successfully.
- `1` — a provided path operand is invalid (an error message is written to `stderr` via `lang_msg` and execution aborts immediately).
- `2` — invalid function invocation (unknown option, missing `=`, no path provided, or more than one path passed to a single-path function).

## Behavior Notes

- Trailing `/` characters and extra `/` characters before the final component are removed, while leading `/` characters are preserved per POSIX rules (for example, `///kelias///failas///` yields `///kelias` and `failas`).
- `parent_name` and `parent_name_list` return `/` for slash-only paths (such as `/` or `///`), and fail with exit status `1` on an empty path `""`.
- `base_name` and `base_name_list` fail with exit status `1` on both an empty path `""` and slash-only paths (`"/"`, `"///"`).
- For suffix removal, use standard POSIX parameter expansion: `name="$(base_name "/a/b.sh")"; name="${name%.sh}"`.

## Usage

```sh
. "\${APPS_LIB}/path-names.sh"
. "\${APPS_LIB}/path-names-list.sh"

parent_name "/abc/bcd/"
# /abc

parent_name_list "/abc/bcd/" "/var/log/syslog"
# /abc:/var/log

base_name "/usr/local/bin/script.sh"
# script.sh

base_name_list -d=", " "/tmp/a.txt" "/tmp/b.txt"
# a.txt, b.txt
```

## Tests

```sh
sh test/path-names-test.sh
```
