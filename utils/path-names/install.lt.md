[\[&nbsp;&uarr;&nbsp;\]](../readme.lt.md "Eiti link pradinio puslapio")

*[Angliškai](./install.en.md)*

*Skaityti aprašymą: [lietuviškai](./readme.lt.md), [angliškai](./readme.en.md).*

# `path-names` diegimas

Šiame dokumente aprašoma, kaip įdiegti ir sukonfigūruoti `path-names` biblioteką.

---

## Reikalavimai

- POSIX suderinamas apvalkalas (`sh`, pvz., `dash`, `ash`, `bash`).
- Aplinkos kintamasis `APPS_LIB`, nurodantis bendrų bibliotekų aplanką.
- Įdiegta priklausomybė `sh-helpers.sh` aplanke `${APPS_LIB}/sh-helpers.sh` (suteikianti funkcijas `is_script_sourced` ir `lang_msg`).

## Diegimas su `app-launcher`

Jeigu sistemoje įdiegtas paketas `app-launcher`, `APPS_LIB` turi būti jau sukurtas. Tokiu atveju atsisiųskite ir išskleiskite bibliotekos failus į katalogą, nurodytą kintamajame `APPS_STORE`:

```sh
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/path-names

  mkdir -p "${APPS_STORE}/path-names/share/doc" && \
    ln -frs "${APPS_STORE}/path-names/"readme*.md "${APPS_STORE}/path-names/share/doc/"

  config-link "${APPS_STORE}/path-names/lib/path-names.sh" "${APPS_LIB}" "path-names.sh"
  config-link "${APPS_STORE}/path-names/lib/path-names-list.sh" "${APPS_LIB}" "path-names-list.sh"
```

Diegimas baigtas.

## Diegimas be `app-launcher`

### 1. Aplinkos parengimas

Jeigu `app-launcher` neįdiegtas, atlikite šiuos žingsnius:

1. Sukurkite bendrą bibliotekų katalogą (jei jo dar neturite), pavyzdžiui:

    ```sh
       mkdir -p "${HOME}/.apps/lib"
    ```

2. Pridėkite `APPS_LIB` eksportavimą į savo apvalkalo konfigūracijos failą (`~/.profile`, `~/.bashrc` arba `~/.zshrc`):

    ```sh
       export APPS_LIB="${HOME}/.apps/lib"
    ```

3. Pritaikykite pakeitimus dabartinei sesijai:

    ```sh
       . ~/.profile
    ```

### 2. Failų išskleidimas ir simbolinės nuorodos kūrimas

1. Pereikite į katalogą, kuriame bus išskleisti bibliotekos katalogai su failais. Atsisiųskite ir išskleiskite biblioteką:

    ```sh
      cd /katalogas/kuriame/bus/išskleista/biblioteka 
      curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
      | tar -xz --strip-components=2 -C . scripting-main/utils/path-names
    ```

2. Pereikite į `path-names` bibliotekos šakninį katalogą:

    ```sh
       cd path-names
    ```

3. Sukurkite simbolinę nuorodą su santykiniu keliu:

    ```sh
       ln -frs "$(pwd -P)/lib/path-names*.sh" "${APPS_LIB}/"
    ```

## Diegimo patikrinimas

1. Patikrinkite, ar nuoroda sukurta teisingai ir nėra sugadinta:

    ```sh
      ls -l "${APPS_LIB}/path-names*.sh"
    ```

2. Paleiskite automatizuotus testus, kad įsitikintumėte, jog visi moduliai užsikrauna korektiškai:

    - jeigu naudojamas `app-launcher`:

    ```sh
      "${APPS_STORE}/path-names/test/path-names-test.sh"
    ```

    - be `app-launcher`

    ```sh
      /kelias/iki/path-names/test/path-names-test.sh
    ```

## Išdiegimas

Norėdami pašalinti biblioteką iš sistemos

1. ištrinkite simbolinę nuorodą iš `$APPS_LIB` katalogo

    ```sh
      rm -f "${APPS_LIB}/path-names*.sh"
    ```

2. pašalinkite bibliotekos katalogą:

    - jeigu naudojamas `app-launcher`:

    ```sh
      rm -rf -- "${APPS_STORE}/path-names/"
    ```

    - be `app-launcher`

    ```sh
      rm -rf -- /kelias/iki/path-names
    ```
