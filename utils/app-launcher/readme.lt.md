[\[&nbsp;&uarr;&nbsp;\]](../readme.lt.md "Eiti link pradinio puslapio")

*[Angliškai](readme.en.md)*

# app-launcher

Pagalbiniai scenarijai, leidžiantis surasti programų failus, kai tos programų diegimo katalogų nėra PATH kintamajame ir jos neturi simbolinių nuorodų aplankuose, įtrauktuose į PATH kintamąjį.

# Parengimas

Jeigu nėra sukurtas aplankas `${HOME}/.apps/bin`, sukurti ir įrašyti įtraukimo į `PATH` kintamąjį instrukciją į `${HOME}/.profile` failą.

## Diegimas

```bash
NL='
'

# ==============
# Diegimas
# ==============

# Sukuriamas katalogų medis
: "${APPS_HOME:="${HOME}/.apps"}"
: "${APPS_STORE:="${APPS_HOME}/store"}"
: "${APPS_BIN:="${APPS_HOME}/bin"}"
: "${APPS_LIB:="${APPS_HOME}/lib"}"
[ -d "${APPS_HOME}" ] || mkdir -p "${APPS_HOME}"
[ -d "${APPS_STORE}" ] || mkdir -p "${APPS_STORE}"
[ -d "${APPS_BIN}" ] || mkdir -p "${APPS_BIN}"
[ -d "${APPS_LIB}" ] || mkdir -p "${APPS_LIB}"

# ${APPS_BIN} katalogas įtraukiamas į PATH 
case ":${PATH}:" in
  ( *":${HOME}/.apps/bin:"* );;
  ( * ) export PATH="${APPS_BIN}${PATH:+:${PATH}}";;
esac

# Projekto failai atsiunčiami iš repozitorijos, išskleidžiami ${APPS_STORE} kataloge,
# sukuriamos nuorodos į readme failus
if [ ! -d "${APPS_STORE}/app-launcher" ]; then
  curl -sSLo - "https://github.com/re-pesk/scripting/archive/refs/heads/main.tar.gz" \
  | tar -xz --strip-components=2 -C "${APPS_STORE}" scripting-main/utils/app-launcher

  mkdir -p "${APPS_STORE}/app-launcher/share/doc" && \
    ln -frs "${APPS_STORE}/app-launcher/"readme*.md "${APPS_STORE}/app-launcher/share/doc/"
fi

# Suteikiamos vykdymo teisės vykdomiesiems failams
chmod +x ~/.apps/store/app_launcher/bin/*

# Sukurti simbolines nuorodas į vykdomuosius failus
"${APPS_STORE}/app-launcher/bin/config-manager.sh" --mode=config-link "${APPS_STORE}/app-launcher/bin/config-manager.sh" "${APPS_BIN}" config-link
config-link "${APPS_STORE}/app-launcher/bin/config-manager.sh" "${APPS_BIN}" config-app-links config-insert config-remove config-sort
config-link "${APPS_STORE}/app-launcher/bin/app-launcher.sh" "${APPS_BIN}" app-launcher
config-link "${APPS_STORE}/app-launcher/bin/app-docs.sh" "${APPS_BIN}" app-docs app-man app-md
config-link "${APPS_STORE}/app-launcher/lib/app-lib.sh" "${APPS_LIB}" app-lib.sh

# Sukuriamas konfiguravimo failas
[ -f "${HOME}/.apps/.app_paths.conf" ] || printf '%s\n' "# Configuration template for app-launcher
# Format: command=directory_path:actual_executable (colon and executable are optional)
# ----" > "${HOME}/.apps/.app_paths.conf"

# Kad būtų išvengta pasikartojimų, tikrinama, ar konfigūavimo nuostatos jau yra faile `.profile`
file_content="$(cat "${HOME}/.profile")"
case "${file_content}" in
  ( *'PATH="${APPS_BIN}${PATH:+:${PATH}}"'* )
    echo "Configuration already exists in ${HOME}/.profile"
    exit 1
    ;;
esac

# Tikrinama, ar failas `.profile` baigiasi naujomis eilutėmis (\n)
insert=""
case "${file_content}" in
  ( *"$'\n\n'" ) ;;
  ( *"$'\n'" ) insert="${NL}" ;;
  ( * ) insert="${NL}${NL}" ;;
esac

# Sukuriamas daugiaeilis tekstas įterpti į ${HOME}/.profile
TO_PROFILE="$(cat << 'STR'
# begin init app-launcher

# Define the root app-launcher
export APPS_HOME="${HOME}/.apps"

# Define the paths for internal structure
export APPS_BIN="${APPS_HOME}/bin"
export APPS_LIB="${APPS_HOME}/lib"
export APPS_STORE="${APPS_HOME}/store"

# Safely add the custom bin directory to PATH
case ":$PATH:" in
  ( *":${APPS_BIN}:"* ) ;;
  ( * ) export PATH="${APPS_BIN}${PATH:+:${PATH}}" ;;
esac

# end init app-launcher
STR
)"
    
# Išsaugomas atsarginis failas su pavadinime nurodyta sukūrimo data
cp -T "${HOME}/.profile" "${HOME}/.profile.$(date "+%Y%m%d-%H%M%S-%3N").app-launcher"

# Pridedamos tuščios eilutės su daugiaeiliu tekstu
printf "${insert}${TO_PROFILE}" >> "${HOME}/.profile"
echo "Multi-line text with a leading blank line added to ${HOME}/.profile"

# ========================
# Bibliotekos įtraukimas
# ========================

# Kad būtų išvengta pasikartojimų, tikrinama, ar konfigūavimo nuostatos jau yra faile `.bashrc`
file_content="$(cat "${HOME}/.bashrc")"
case "${file_content}" in
  ( *'. "${APPS_LIB}/app-lib.sh"'* )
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
# begin include app-lib.sh

if [ -r "${APPS_LIB}/app-lib.sh" ] ; then
  . "${APPS_LIB}/app-lib.sh"
fi

# end include app-lib.sh
STR
)"

# Išsaugomas atsarginis failas su pavadinime nurodyta sukūrimo data
cp -T "${HOME}/.bashrc" "${HOME}/.bashrc.$(date "+%Y%m%d-%H%M%S-%3N").app-launcher"

# Pridedamos tuščios eilutės su daugiaeiliu tekstu
printf "${insert}${TO_BASHRC}" >> "${HOME}/.bashrc"
echo "Multi-line text with a leading blank line added to ${HOME}/.bashrc"

# Įkeliamas bibliotekos ${APPS_LIB}/app-lib.sh failas
. "${APPS_LIB}/app-lib.sh"
```

Prieš naudodami įdiekite [glow](../../install/misc/glow/glow_install.md).

## Naudojimas

```bash
# Install Ballerina to ${APPS_STORE}/ballerina and then execute commands
# Įdiekite Balleriną į ${APPS_STORE}/store/ballerina ir įvykdykite komandas
config-link "${APPS_BIN}/app-launcher" "${APPS_BIN}" bal
config-insert "${APPS_HOME}/.app_paths.conf" "bal=${APPS_STORE}/ballerina/bin"
bal --version

# Install hyperfine to ${APPS_STORE}/hyperfine and then execute commands
# Įdiekite hyperfine į ${APPS_STORE}/hyperfine ir įvykdykite komandas
config-link "${APPS_BIN}/app-launcher" "${APPS_BIN}" hyperfine
config-insert "${APPS_HOME}/.app_paths.conf" "hyperfine=${APPS_STORE}/hyperfine/bin"
hyperfine --version

app-docs hyperfine
app-man hyperfine
app-md hyperfine
```

## Biblioteka `lib/app-lib.sh`

* **Bibliotekų katalogo kontrolė (`check_apps_lib_dir`):** Patikrina, ar nustatytas aplinkos kintamasis `APPS_LIB` ir ar jame nurodytas katalogas egzistuoja sistemoje. Jei kintamasis nenustatytas arba katalogas nerastas, išveda klaidos pranešimą į `stderr` (lietuvių arba anglų kalba pagal `LANG`) ir nutraukia scenarijaus vykdymą su klaidos kodu `1`.
* **Bibliotekos failų kontrolė (`check_lib`):** Patikrina, ar vienas ar keli argumentais nurodyti bibliotekos failai egzistuoja `APPS_LIB` kataloge. Jei nepateiktas nė vienas failo pavadinimas arba bent vienas iš nurodytų failų nerastas, išveda klaidos pranešimą į `stderr` ir nutraukia scenarijaus vykdymą su klaidos kodu `1`.

### Naudojimas

Įdiegus `app-launcher`, `APPS_LIB` nustatomas ir biblioteka įkeliama automatiškai. Jeigu norite naudoti biblioteką be app-launcher, prieš naudodami bibliotekos funkcijas, turite nustatyti `APPS_LIB` aplinkos kintamąjį ir įkelti pačią biblioteką:

```sh
#!/usr/bin/env -S sh

# Įkeliama biblioteka
. "/kelias/iki/lib/app-lib.sh"

# 1. Patikrinama, ar APPS_LIB kintamasis ir katalogas yra tinkami
check_apps_lib_dir

# 2. Nustatomas katalogas, kuriame saugomos bibliotekos
export APPS_LIB="/kelias/iki/lib"

# 3. Patikrinama, ar APPS_LIB kintamasis ir katalogas yra tinkami
check_apps_lib_dir

# 4. Patikrinama, ar egzistuoja reikiami bibliotekų failai
check_lib "utils.sh" "logger.sh"

# Jei visi patikrinimai sėkmingi, įkeliamos kitos bibliotekos
. "${APPS_LIB}/kita.sh"
. "${APPS_LIB}/dar_viena.sh"
```

### Testavimas

Norėdami paleisti automatinius bibliotekos funkcijų testus, vykdykite testų scenarijų iš projekto šakninio katalogo:

```sh
chmod +x test/app-lib-test.sh
./test/app-lib-test.sh
```

Testų pranešimų kalba automatiškai parenkama pagal sistemos `LANG` nustatymus. Norėdami priverstinai paleisti testus konkrečia kalba:

```sh
# Lietuvių kalba
LANG=lt_LT.UTF-8 ./test/app-lib-test.sh

# Anglų kalba
LANG=C ./test/app-lib-test.sh
```
