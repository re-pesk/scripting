[\[&nbsp;&uarr;&nbsp;\]](../readme.en.md "Go toward the start page")

*[Lithuanian](readme.lt.md).*

*Installation guide: [English](install.en.md), [Lithuanian](install.lt.md).*

# Bash Strict Mode

This project provides a reusable Bash strict mode configuration file (`lib/strict-mode.bash`) and a test suite (`test/strict-mode-test.bash`) to verify its behavior.

## Project Structure

```text
.
├── lib/
│   └── strict-mode.bash       # Strict mode configuration
├── test/
│   └── strict-mode-test.bash  # Test runner script
├── install.en.md              # Installation description in English
├── install.lt.md              # Installation description in Lithuanian
├── readme.en.md               # English documentation
└── readme.lt.md               # Lithuanian documentation
```

## What `lib/strict-mode.bash` Configures

* **`set -euo pipefail`**:
  * `-e` (`errexit`) – exits immediately when a command returns a non-zero status.
  * `-u` (`nounset`) – treats references to unset variables as an error.
  * `-o pipefail` – ensures pipeline (`|`) failures are not masked by later commands.
* **`IFS=$'\n\t'`**: removes space from `IFS`, keeping newline (`\n`) and tab (`\t`) as field separators to reduce accidental word splitting on spaces.
* **`shopt -s inherit_errexit 2>/dev/null || true`**: enables `inherit_errexit` (when supported by the Bash version) so `errexit` carries over into command substitution subshells.
* **`shopt -s extglob`**: enables extended globbing patterns such as `@(a|b|c)`.

## Usage in Your Scripts

Source `lib/strict-mode.bash` near the top of your Bash script:

```bash
#!/usr/bin/env bash

. "${${APPS_LIB}}/lib/strict-mode.bash"
```

## Running Tests

Make the test script executable and run it:

```bash
cd <project directory>
chmod +x test/strict-mode-test.bash
test/strict-mode-test.bash
```

When all tests pass, each check prints `[OK]` and the script exits with status `0`.
