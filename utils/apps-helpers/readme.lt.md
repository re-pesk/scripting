[\[&nbsp;&uarr;&nbsp;\]](../readme.lt.md "Eiti link pradinio puslapio")

*[Angliškai](readme.en.md)*

# apps-helpers

Pagalbinės funkcijos, padedančios naudotis `apps-launcher` sistema.

## Parengimas

Jeigu sistemoje nėra `apps-launcher`, jį įdiegti.

## Diegimas

```bash
NL='
'

# ==============
# Diegimas
# ==============

# Tikrinama, ar `apps-launcher` įdiegtas
if [ -z "${APPS_HOME}" ] || [ ! -d "${APPS_HOME}" ]; then
  echo 'Klaida! Pirmiau įdiekite `apps-laucher`!'
fi

# Tikrinama, ar yra `apps-helpers` failai
if [ ! -d "${APPS_STORE}/apps-helpers" ]; then
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/apps-helpers

  mkdir -p "${APPS_STORE}/apps-helpers/share/doc" && \
    ln -frs "${APPS_STORE}/apps-helpers/"readme*.md "${APPS_STORE}/apps-helpers/share/doc/"
fi

# Sukurti simbolinę nuorodą į bibliotekos failą
config-link "${APPS_STORE}/apps-helpers/lib/apps-helpers.sh" "${APPS_LIB}" apps-helpers.sh

# Kad būtų išvengta pasikartojimų, tikrinama, ar įrašas jau yra faile `.apps_preload.conf`
file_content="$(cat "${APPS_PRELOAD_CONF}")"
case "${file_content}" in
  ( *'apps-helpers.sh'* )
    echo "Įrašas faile '${APPS_PRELOAD_CONF}' jau yra.";;
    exit 1
    ;;
  ( * ) ;;
esac

# Tikrinama, ar failas .apps_preload.conf baigiasi naujomis eilutėmis (\n)
insert=""
case "${file_content}" in
  ( *"$'\n'" ) ;;
  ( * ) insert="${NL}" ;;
esac

# Išsaugomas atsarginis failas su pavadinime nurodyta sukūrimo data
cp -T "${APPS_PRELOAD_CONF}" "${APPS_PRELOAD_CONF}.$(date "+%Y%m%d-%H%M%S-%3N").apps-helpers"

# Pridedamos tuščios eilutės su daugiaeiliu tekstu
printf "${insert}apps-helpers.sh\n" >> "${APPS_PRELOAD_CONF}"
echo "Bibliotekos pavadinimas pridėtas į '${APPS_PRELOAD_CONF}'."

# Bibliotekos ${APPS_LIB}/apps-helpers.sh failas į dabartinę sesiją
. "${APPS_LIB}/apps-helpers.sh"
```

## Bibliotekos funkcijos

* **Bibliotekų katalogo kontrolė (`check_apps_lib_dir`):** Patikrina, ar nustatytas aplinkos kintamasis `APPS_LIB` ir ar jame nurodytas katalogas egzistuoja sistemoje. Jei kintamasis nenustatytas arba katalogas nerastas, išveda klaidos pranešimą į `stderr` (lietuvių arba anglų kalba pagal `LANG`) ir nutraukia scenarijaus vykdymą su klaidos kodu `1`.
* **Bibliotekos failų kontrolė (`check_lib`):** Patikrina, ar vienas ar keli argumentais nurodyti bibliotekos failai egzistuoja `APPS_LIB` kataloge. Jei nepateiktas nė vienas failo pavadinimas arba bent vienas iš nurodytų failų nerastas, išveda klaidos pranešimą į `stderr` ir nutraukia scenarijaus vykdymą su klaidos kodu `1`.

### Naudojimas

Įdiegus `apps-launcher`, `APPS_LIB` nustatomas automatiškai. Jeigu norite naudoti biblioteką be `apps-launcher`, prieš naudodami bibliotekos funkcijas, turite nustatyti `APPS_LIB` aplinkos kintamąjį ir įkelti pačią biblioteką:

```sh
#!/usr/bin/env -S sh

# Įkeliama biblioteka
. "/kelias/iki/lib/apps-helpers.sh"

# 1. Patikrinama, ar APPS_LIB kintamasis ir katalogas yra tinkami
check_apps_lib_dir

# 2. Nustatomas katalogas, kuriame saugomos bibliotekos
export APPS_LIB="/kelias/iki/lib"

# 3. Patikrinama, ar APPS_LIB kintamasis ir katalogas yra tinkami
check_apps_lib_dir

# 4. Patikrinama, ar egzistuoja reikiami bibliotekų failai
check_lib "kita.sh" "dar_viena.sh"

# Jei visi patikrinimai sėkmingi, įkeliamos kitos bibliotekos
. "${APPS_LIB}/kita.sh"
. "${APPS_LIB}/dar_viena.sh"
```

### Testavimas

Norėdami paleisti automatinius bibliotekos funkcijų testus, vykdykite testų scenarijų iš projekto šakninio katalogo:

```sh
chmod +x test/apps-helpers-test.sh
./test/apps-helpers-test.sh
```

Testų pranešimų kalba automatiškai parenkama pagal sistemos `LANG` nustatymus. Norėdami priverstinai paleisti testus konkrečia kalba:

```sh
# Lietuvių kalba
LANG=lt_LT.UTF-8 ./test/apps-helpers-test.sh

# Numatytąja sistemos kalba
LANG=C ./test/apps-helpers-test.sh
```
