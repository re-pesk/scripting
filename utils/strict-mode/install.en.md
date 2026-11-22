[\[&nbsp;&uarr;&nbsp;\]](./readme.md "Go to the home page")

*[Lietuviškai](./install.lt.md)*

*Read the description in: [Lithuanian](./readme.lt.md), [English](./readme.en.md).*

# Installing `strict-mode`

This document describes how to install and configure the `strict-mode` project.

---

## Installation with `app-launcher`

If the `app-launcher` package is installed on your system, `APPS_LIB` should already be created. In that case, download and extract the library files into the directory specified by the `APPS_STORE` variable:

```sh
  curl -sSLo - "[https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz](https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz)" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/strict-mode
  config-link "${APPS_STORE}/strict-mode/lib/strict-mode.bash" "${APPS_LIB}" "strict-mode.bash"
```

Installation is complete.

## Installation without `app-launcher`

### 1. Environment Preparation

If `app-launcher` is not installed, follow these steps:

1. Create a shared library directory (if you don't already have one), for example:

    ```sh
       mkdir -p "${HOME}/.apps/lib"
    ```

2. Add the `APPS_LIB` export to your shell configuration file (`~/.profile`, `~/.bashrc`, or `~/.zshrc`):

    ```sh
       export APPS_LIB="${HOME}/.apps/lib"
    ```

3. Apply the changes to the current session:

    ```sh
       . ~/.profile
    ```

### 2. Extracting Files and Creating a Symbolic Link

1. Navigate to the directory where the project directories and files will be extracted. Download and extract the project:

    ```sh
      cd /directory/where/project/will/be/extracted
      curl -sSLo - "[https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz](https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz)" \
      | tar -xz --strip-components=2 -C . scripting-main/utils/strict-mode
    ```

2. Navigate to the `strict-mode` project root directory:

    ```sh
       cd strict-mode
    ```

3. Create a symbolic link with a relative path:

    ```sh
       ln -frs "$(pwd -P)/lib/strict-mode.bash" "${APPS_LIB}/"
    ```

## Verifying the Installation

1. Check that the link was created properly and is not broken:

    ```sh
      ls -l "${APPS_LIB}/strict-mode.bash"
    ```

2. Run the automated tests to make sure all modules load correctly:

    * if using `app-launcher`:

    ```sh
      "${APPS_STORE}/strict-mode/test/strict-mode-test.bash"
    ```

    * without `app-launcher`:

    ```sh
      /path/to/strict-mode/test/strict-mode-test.bash
    ```

## Uninstallation

To remove the library from your system:

1. Delete the symbolic link from the `$APPS_LIB` directory:

    ```sh
      rm -f "${APPS_LIB}/strict-mode.bash"
    ```

2. Remove the library directory:

    * if using `app-launcher`:

    ```sh
      rm -rf -- "${APPS_STORE}/strict-mode/"
    ```

    * without `app-launcher`:

    ```sh
      rm -rf -- /path/to/strict-mode
    ```
