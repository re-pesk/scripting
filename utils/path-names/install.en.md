[\[&nbsp;&uarr;&nbsp;\]](../readme.en.md "Go toward the start page")

*[Lithuanian](./install.lt.md)*

*Read description: [in Lithuanian](./readme.lt.md), [in English](./readme.en.md).*

# Installing `path-names`

This document describes how to install and configure the `path-names` library.

---

## Requirements

- A POSIX-compliant shell (`sh`, such as `dash`, `ash`, or `bash`).
- The `APPS_LIB` environment variable pointing to the shared libraries directory.
- The `sh-helpers.sh` dependency installed at `${APPS_LIB}/sh-helpers.sh` (providing `is_script_sourced` and `lang_msg`).

## Installation with `app-launcher`

If the `app-launcher` package is installed on your system, `APPS_LIB` should already be created. In that case, download and extract the library files into the directory specified by the `APPS_STORE` variable:

```sh
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/path-names
  
  mkdir -p "${APPS_STORE}/path-names/share/doc" && \
    ln -frs "${APPS_STORE}/path-names/"readme*.md "${APPS_STORE}/path-names/share/doc/"
  
  config-link "${APPS_STORE}/path-names/lib/path-names.sh" "${APPS_LIB}" "path-names.sh"
  config-link "${APPS_STORE}/path-names/lib/path-names-list.sh" "${APPS_LIB}" "path-names-list.sh"
```

Installation is complete.

## Installation without `app-launcher`

### 1. Environment Preparation

If `app-launcher` is not installed, follow these steps:

1. Create a shared libraries directory (if you don't have one yet), for example:

    ```sh
       mkdir -p "${HOME}/.apps/lib"
    ```

2. Add the `APPS_LIB` export to your shell configuration file (`~/.profile`, `~/.bashrc`, or `~/.zshrc`):

    ```sh
       export APPS_LIB="${HOME}/.apps/lib"
    ```

3. Apply the changes to your current session:

    ```sh
       . ~/.profile
    ```

### 2. Extracting Files and Creating a Symbolic Link

1. Navigate to the directory where the library directories and files will be extracted. Download and extract the library:

    ```sh
      cd /directory/where/library/will/be/extracted 
      curl -sSLo - "https://github.com" \
      | tar -xz --strip-components=2 -C . scripting-main/utils/path-names
    ```

2. Navigate to the `path-names` library root directory:

    ```sh
       cd path-names
    ```

3. Create a symbolic link using a relative path:

    ```sh
       ln -frs "$(pwd -P)/lib/path-names"*.sh "${APPS_LIB}/"
    ```

## Verifying the Installation

1. Check if the link was created properly and is not broken:

    ```sh
      ls -l "${APPS_LIB}/path-names"*.sh
    ```

2. Run the automated tests to ensure all modules load correctly:

    - if using `app-launcher`:

    ```sh
      "${APPS_STORE}/path-names/test/path-names-test.sh"
    ```

    - without `app-launcher`:

    ```sh
      /path/to/path-names/test/path-names-test.sh
    ```

## Uninstallation

To remove the library from your system:

1. Delete symbolic links from the `$APPS_LIB` directory:

    ```sh
      rm -f "${APPS_LIB}/path-names"*.sh
    ```

2. Remove the library directory:

    - if using `app-launcher`:

    ```sh
      rm -rf -- "${APPS_STORE}/path-names/"
    ```

    - without `app-launcher`:

    ```sh
      rm -rf -- /path/to/path-names
    ```
