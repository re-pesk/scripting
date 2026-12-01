[\[&nbsp;&uarr;&nbsp;\]](../readme.lt.md "Eiti link pradinio puslapio")

*[Angliškai](readme.en.md)*

# apps-lib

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

if [ -z "${APPS_HOME}" ] || [ ! -d "${APPS_HOME}" ]; then
  case "${LANG%%.*}" in
    ( lt_LT ) echo 'Klaida! Pirmiau įdiekite `apps-laucher`!';;
    ( * )     echo 'Error! Install `apps-launcher` first!';;
  esac
fi

if [ ! -d "${APPS_STORE}/apps-lib" ]; then
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/apps-lib

  mkdir -p "${APPS_STORE}/apps-lib/share/doc" && \
    ln -frs "${APPS_STORE}/apps-lib/"readme*.md "${APPS_STORE}/apps-lib/share/doc/"
fi

# Sukurti simbolines nuorodas į bibliotekų failus
config-link "${APPS_STORE}/apps-lib/lib/apps-lib.sh" "${APPS_LIB}" apps-lib.sh

# Kad būtų išvengta pasikartojimų, tikrinama, ar konfigūavimo nuostatos jau yra faile `.bashrc`
file_content="$(cat "${HOME}/.bashrc")"
case "${file_content}" in
  ( *'. "${APPS_LIB}/apps-lib.sh"'* )
    echo "Configuration already exists in ${HOME}/.bashrc"
    exit 1
    ;;
esac

# Tikrinama, ar failas .bashrc baigiasi naujomis eilutėmis (\n)
insert=""
case "${file_content}" in
  ( *"$'\n\n'" ) ;;
  ( *"$'\n'" ) insert="${NL}" ;;
  ( * ) insert="${NL}${NL}" ;;
esac

# Sukuriamas daugiaeilis tekstas įterpti į ${HOME}/.bashrc
TO_BASHRC="$(cat << 'STR'
# begin include apps-lib.sh

if [ -r "${APPS_LIB}/apps-lib.sh" ] ; then
  . "${APPS_LIB}/apps-lib.sh"
fi

# end include apps-lib.sh
STR
)"

# Išsaugomas atsarginis failas su pavadinime nurodyta sukūrimo data
cp -T "${HOME}/.bashrc" "${HOME}/.bashrc.$(date "+%Y%m%d-%H%M%S-%3N").apps-lib"

# Pridedamos tuščios eilutės su daugiaeiliu tekstu
printf "${insert}${TO_BASHRC}" >> "${HOME}/.bashrc"
echo "Multi-line text with a leading blank line added to ${HOME}/.bashrc"

# Įkeliamas bibliotekos ${APPS_LIB}/apps-lib.sh failas
. "${APPS_LIB}/apps-lib.sh"
```

## Bibliotekos funkcijos

* **Bibliotekų katalogo kontrolė (`check_apps_lib_dir`):** Patikrina, ar nustatytas aplinkos kintamasis `APPS_LIB` ir ar jame nurodytas katalogas egzistuoja sistemoje. Jei kintamasis nenustatytas arba katalogas nerastas, išveda klaidos pranešimą į `stderr` (lietuvių arba anglų kalba pagal `LANG`) ir nutraukia scenarijaus vykdymą su klaidos kodu `1`.
* **Bibliotekos failų kontrolė (`check_lib`):** Patikrina, ar vienas ar keli argumentais nurodyti bibliotekos failai egzistuoja `APPS_LIB` kataloge. Jei nepateiktas nė vienas failo pavadinimas arba bent vienas iš nurodytų failų nerastas, išveda klaidos pranešimą į `stderr` ir nutraukia scenarijaus vykdymą su klaidos kodu `1`.

### Naudojimas

Įdiegus `apps-launcher`, `APPS_LIB` nustatomas automatiškai. Jeigu norite naudoti biblioteką be `apps-launcher`, prieš naudodami bibliotekos funkcijas, turite nustatyti `APPS_LIB` aplinkos kintamąjį ir įkelti pačią biblioteką:

```sh
#!/usr/bin/env -S sh

# Įkeliama biblioteka
. "/kelias/iki/lib/apps-lib.sh"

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
chmod +x test/apps-lib-test.sh
./test/apps-lib-test.sh
```

Testų pranešimų kalba automatiškai parenkama pagal sistemos `LANG` nustatymus. Norėdami priverstinai paleisti testus konkrečia kalba:

```sh
# Lietuvių kalba
LANG=lt_LT.UTF-8 ./test/apps-lib-test.sh

# Numatytąja sistemos kalba
LANG=C ./test/apps-lib-test.sh
```
