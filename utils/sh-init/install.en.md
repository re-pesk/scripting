[\[&nbsp;&uarr;&nbsp;\]](../readme.en.md "Go toward the start page")

*[In Lithuanian](./install.lt.md)*

*Read description: [in Lithuanian](./readme.lt.md), [in English](./readme.en.md).*

# Installing `sh-init`

This document describes how to install and configure the `sh-init` project.

---

## Installation with `app-launcher`

If the `app-launcher` package is installed on your system, `APPS_LIB` should already be created. In that case, download and extract the library files into the directory specified by the `APPS_STORE` variable:

```sh
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/sh-init
  
  mkdir -p "${APPS_STORE}/sh-init/share/doc" && \
    ln -frs "${APPS_STORE}/sh-init/"readme*.md "${APPS_STORE}/sh-init/share/doc/"
  
  config-link "${APPS_STORE}/sh-init/lib/sh-init.sh" "${APPS_LIB}" "sh-init.sh"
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
      | tar -xz --strip-components=2 -C . scripting-main/utils/sh-init
    ```

2. Navigate to the `sh-init` project root directory:

    ```sh
       cd sh-init
    ```

3. Create a symbolic link using a relative path:

    ```sh
       ln -frs "$(pwd -P)/lib/sh-init.sh" "${APPS_LIB}/"
    ```

## Verifying the Installation

1. Check if the link was created properly and is not broken:

    ```sh
      ls -l "${APPS_LIB}/sh-init.sh"
    ```

2. Run the automated tests to ensure all modules load correctly:

    * if using `app-launcher`:

    ```sh
      "${APPS_STORE}/sh-init/test/sh-init-test.sh"
    ```

    * without `app-launcher`:

    ```sh
      /path/to/sh-init/test/sh-init-test.sh
    ```

## Uninstallation

To remove the library from your system:

1. Delete the symbolic link from the `$APPS_LIB` directory:

    ```sh
      rm -f "${APPS_LIB}/sh-init.sh"
    ```

2. Remove the library directory:

    * if using `app-launcher`:

    ```sh
      rm -rf -- "${APPS_STORE}/sh-init/"
    ```

    * without `app-launcher`:

    ```sh
      rm -rf -- /path/to/sh-init
    ```
