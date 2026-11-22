[\[&nbsp;&uarr;&nbsp;\]](./readme.md "Eiti link pradinio puslapio")

*[Angliškai](./install.en.md)*

*Skaityti aprašymą: [lietuviškai](./readme.lt.md), [angliškai](./readme.en.md).*

# `strict-mode` diegimas

Šiame dokumente aprašoma, kaip įdiegti ir sukonfigūruoti `strict-mode` projekta.

---

## Diegimas su `app-launcher`

Jeigu sistemoje įdiegtas paketas `app-launcher`, `APPS_LIB` turi būti jau sukurtas. Tokiu atveju atsisiųskite ir išskleiskite bibliotekos failus į katalogą, nurodytą kintamajame `APPS_STORE`:

```sh
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/strict-mode
  config-link "${APPS_STORE}/strict-mode/lib/strict-mode.bash" "${APPS_LIB}" "strict-mode.bash"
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
      | tar -xz --strip-components=2 -C . scripting-main/utils/strict-mode
    ```

2. Pereikite į `strict-mode` projekto šakninį katalogą:

    ```sh
       cd strict-mode
    ```

3. Sukurkite simbolinę nuorodą su santykiniu keliu:

    ```sh
       ln -frs "$(pwd -P)/lib/strict-mode.bash" "${APPS_LIB}/"
    ```

## Diegimo patikrinimas

1. Patikrinkite, ar nuoroda sukurta teisingai ir nėra sugadinta:

    ```sh
      ls -l "${APPS_LIB}/strict-mode.bash"
    ```

2. Paleiskite automatizuotus testus, kad įsitikintumėte, jog visi moduliai užsikrauna korektiškai:

    * jeigu naudojamas `app-launcher`:

    ```sh
      "${APPS_STORE}/strict-mode/test/strict-mode.bash-test.bash"
    ```

    * be `app-launcher`

    ```sh
      /kelias/iki/strict-mode/test/strict-mode-test.bash
    ```

## Išdiegimas

Norėdami pašalinti biblioteką iš sistemos

1. ištrinkite simbolinę nuorodą iš `$APPS_LIB` katalogo

    ```sh
      rm -f "${APPS_LIB}/strict-mode.bash"
    ```

2. pašalinkite bibliotekos katalogą:

    * jeigu naudojamas `app-launcher`:

    ```sh
      rm -rf -- "${APPS_STORE}/strict-mode/"
    ```

    * be `app-launcher`

    ```sh
      rm -rf -- /kelias/iki/strict-mode
    ```
