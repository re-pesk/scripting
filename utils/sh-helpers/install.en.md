[\[&nbsp;&uarr;&nbsp;\]](../readme.en.md "Go toward the start page")

*[In Lithuanian](./install.lt.md)*

*Read description: [in Lithuanian](./readme.lt.md), [in English](./readme.en.md).*

# Installing `sh-helpers`

This document describes how to install and configure the `sh-helpers` project.

---

## Installation with `app-launcher`

If the `app-launcher` package is installed on your system, `APPS_LIB` should already be created. In that case, download and extract the library files into the directory specified by the `APPS_STORE` variable:

```sh
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/sh-helpers
  
  mkdir -p "${APPS_STORE}/sh-helpers/share/doc" && \
    ln -frs "${APPS_STORE}/sh-helpers/"readme*.md "${APPS_STORE}/sh-helpers/share/doc/"
  
  config-link "${APPS_STORE}/sh-helpers/lib/sh-helpers.sh" "${APPS_LIB}" "sh-helpers.sh"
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

1. Navigate to the directory where the project directories and files will be extracted. Download and extract the project:

    ```sh
      cd /directory/where/project/will/be/extracted 
      curl -sSLo - "https://github.com" \
      | tar -xz --strip-components=2 -C . scripting-main/utils/sh-helpers
    ```

2. Navigate to the `sh-helpers` project root directory:

    ```sh
       cd sh-helpers
    ```

3. Create a symbolic link using a relative path:

    ```sh
       ln -frs "$(pwd -P)/lib/sh-helpers.sh" "${APPS_LIB}/"
    ```

## Verifying the Installation

1. Check if the link was created properly and is not broken:

    ```sh
      ls -l "${APPS_LIB}/sh-helpers.sh"
    ```

2. Run the automated tests to ensure all modules load correctly:

    * if using `app-launcher`:

    ```sh
      "${APPS_STORE}/sh-helpers/test/sh-helpers-test.sh"
    ```

    * without `app-launcher`:

    ```sh
      /path/to/sh-helpers/test/sh-helpers-test.sh
    ```

## Uninstallation

To remove the library from your system:

1. Delete the symbolic link from the `$APPS_LIB` directory:

    ```sh
      rm -f "${APPS_LIB}/sh-helpers.sh"
    ```

2. Remove the library directory:

    * if using `app-launcher`:

    ```sh
      rm -rf -- "${APPS_STORE}/sh-helpers/"
    ```

    * without `app-launcher`:

    ```sh
      rm -rf -- /path/to/sh-helpers
    ```
