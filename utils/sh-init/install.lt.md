[\[&nbsp;&uarr;&nbsp;\]](../readme.lt.md "Eiti link pradinio puslapio")

*[Angliškai](./install.en.md)*

*Skaityti aprašymą: [lietuviškai](./readme.lt.md), [angliškai](./readme.en.md).*

# `sh-init` diegimas

Šiame dokumente aprašoma, kaip įdiegti ir sukonfigūruoti `sh-init` projektą.

---

## Diegimas su `app-launcher`

Jeigu sistemoje įdiegtas paketas `app-launcher`, `APPS_LIB` turi būti jau sukurtas. Tokiu atveju atsisiųskite ir išskleiskite bibliotekos failus į katalogą, nurodytą kintamajame `APPS_STORE`:

```sh
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/sh-init

  mkdir -p "${APPS_STORE}/sh-init/share/doc" && \
    ln -frs "${APPS_STORE}/sh-init/"readme*.md "${APPS_STORE}/sh-init/share/doc/"

  config-link "${APPS_STORE}/sh-init/lib/sh-init.sh" "${APPS_LIB}" "sh-init.sh"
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

1. Pereikite į katalogą, kuriame bus išskleisti projekto katalogai su failais. Atsisiųskite ir išskleiskite projektą:

    ```sh
      cd /katalogas/kuriame/bus/išskleistas/projektas 
      curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
      | tar -xz --strip-components=2 -C . scripting-main/utils/sh-init
    ```

2. Pereikite į `sh-init` projekto šakninį katalogą:

    ```sh
       cd sh-init
    ```

3. Sukurkite simbolinę nuorodą su santykiniu keliu:

    ```sh
       ln -frs "$(pwd -P)/lib/sh-init.sh" "${APPS_LIB}/"
    ```

## Diegimo patikrinimas

1. Patikrinkite, ar nuoroda sukurta teisingai ir nėra sugadinta:

    ```sh
      ls -l "${APPS_LIB}/sh-init.sh"
    ```

2. Paleiskite automatizuotus testus, kad įsitikintumėte, jog visi moduliai užsikrauna korektiškai:

    * jeigu naudojamas `app-launcher`:

    ```sh
      "${APPS_STORE}/sh-init/test/sh-init-test.sh"
    ```

    * be `app-launcher`

    ```sh
      /kelias/iki/sh-init/test/sh-init-test.sh
    ```

## Išdiegimas

Norėdami pašalinti biblioteką iš sistemos

1. ištrinkite simbolinę nuorodą iš `$APPS_LIB` katalogo

    ```sh
      rm -f "${APPS_LIB}/sh-init.sh"
    ```

2. pašalinkite bibliotekos katalogą:

    * jeigu naudojamas `app-launcher`:

    ```sh
      rm -rf -- "${APPS_STORE}/sh-init/"
    ```

    * be `app-launcher`

    ```sh
      rm -rf -- /kelias/iki/sh-init
    ```
