[\[&nbsp;&uarr;&nbsp;\]](./readme.lt.md "Eiti link pradinio puslapio")

*[Angliškai](./install.en.md)*

*Skaityti aprašymą: [lietuviškai](./readme.lt.md), [angliškai](./readme.en.md).*

# `split-string` diegimas

Šiame dokumente aprašoma, kaip įdiegti ir sukonfigūruoti `split-string` biblioteką.

---

## Diegimas su `app-launcher`

Jeigu sistemoje įdiegtas paketas `app-launcher`, `APPS_LIB` turi būti jau sukurtas. Tokiu atveju atsisiųskite ir išskleiskite bibliotekos failus į katalogą, nurodytą kintamajame `APPS_STORE`:

```sh
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/split-string
  config-link "${APPS_STORE}/split-string/lib/split-string.sh" "${APPS_LIB}" "split-string.sh"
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
      cd /katalogas/kuriame/bus/išskleistas/biblioteka
      curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
      | tar -xz --strip-components=2 -C . scripting-main/utils/split-string
    ```

2. Pereikite į `split-string` bibliotekos šakninį katalogą:

    ```sh
       cd split-string
    ```

3. Sukurkite simbolinę nuorodą su santykiniu keliu:

    ```sh
       ln -frs "$(pwd -P)/lib/split-string.sh" "${APPS_LIB}/"
    ```

## Diegimo patikrinimas

1. Patikrinkite, ar nuoroda sukurta teisingai ir nėra sugadinta:

    ```sh
      ls -l "${APPS_LIB}/split-string.sh"
    ```

2. Paleiskite automatizuotus testus, kad įsitikintumėte, jog visi moduliai užsikrauna korektiškai:

    * jeigu naudojamas `app-launcher`:

    ```sh
      "${APPS_STORE}/split-string/test/split-string-test.sh"
    ```

    * be `app-launcher`

    ```sh
      /kelias/iki/split-string/test/split-string-test.sh
    ```

## Išdiegimas

Norėdami pašalinti biblioteką iš sistemos

1. ištrinkite simbolinę nuorodą iš `$APPS_LIB` katalogo

    ```sh
      rm -f "${APPS_LIB}/split-string.sh"
    ```

2. pašalinkite bibliotekos katalogą:

    * jeigu naudojamas `app-launcher`:

    ```sh
      rm -rf -- "${APPS_STORE}/split-string/"
    ```

    * be `app-launcher`

    ```sh
      rm -rf -- /kelias/iki/split-string
    ```
