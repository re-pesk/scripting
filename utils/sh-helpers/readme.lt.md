[\[&nbsp;&uarr;&nbsp;\]](../readme.lt.md "Eiti link pradinio puslapio")

*[Angliškai](./readme.en.md)*

*Diegimo instrukcijos: [lietuviškai](./install.lt.md), [angliškai](./install.en.md).*

# sh-helpers.sh

POSIX `sh` suderinama pagalbinė apvalkalo (shell) biblioteka, skirta daugiakalbių pranešimų atvaizdavimui bei formatavimui, funkcijų vardų konfliktų prevencijai ir būtinų bibliotekos failų tikrinimui.

## Projekto struktūra

```text
.
├── lib/
│   └── sh-helpers.sh         # Pagrindinis bibliotekos failas
├── tests/
│   └── sh-helpers-test.sh    # Automatinių testų rinkinys
├── install.en.md          # Diegimo instrukcijos anglų kalba
├── install.lt.md          # Diegimo instrukcijos lietuvių kalba
├── readme.en.md           # Dokumentacija anglų kalba
└── readme.lt.md           # Dokumentacija lietuvių kalba
```

## Savybės

* **Pakartotinio įkėlimo ir tiesioginio vykdymo apsauga:** Naudoja aplinkos kintamąjį `SH_HELPERS`, kad biblioteka nebūtų įterpta kelis kartus, ir blokuoja tiesioginį failo paleidimą.
* **Lokalizuoti pranešimai (`lang_msg`):** Automatiškai parenka tekstą pagal `--lang=`, `-lang=`, `-l=` parametrą arba sistemos `$LANG` kintamąjį su atsargine paieškos grandine (`<kalba>=` -> `en_US=` -> `*=`) ir `printf` šablonų palaikymu.
* **Funkcijų perrašymo kontrolė (`function_exist`):** Patikrina, ar funkcija jau deklaruota dabartinėje aplinkoje, ir įspėja apie galimą konfliktą.
* **Failų prieinamumo patikra (`file_exist`):** Patikrina, ar vienas ar keli nurodyti failai egzistuoja ir yra nuskaitomi, palaikant neprivalomą bazinio katalogo parametrą.
* **Tiesioginio vykdymo kontrolė (`is_script_sourced`):** Saugiklio funkcija, patikrinanti, ar scenarijus buvo įterptas kaip biblioteka, ir blokuojanti tiesioginį jo paleidimą.

## Diegimas ir įterpimas

Išsamias diegimo ir konfigūravimo instrukcijas rasite dokumente [install.lt.md](./install.lt.md).

Šis failas yra **biblioteka** ir neturi būti vykdomas tiesiogiai. Įterpkite jį į savo scenarijų naudodami `.` (dot) komandą:

```sh
#!/bin/sh

. ./lib/sh-helpers.sh
```

Jei norite matyti derinimui skirtus pranešimus apie pakartotinį failo įkėlimą, prieš įterpdami nustatykite `DEBUG=1`:

```sh
DEBUG=1 . ./lib/sh-helpers.sh
```

## Funkcijų aprašymas

### `lang_msg [--lang=<kalba>|-lang=<kalba>|-l=<kalba>] <pranešimai...> [-- <printf_reikšmės...>]`

Išrenka pranešimo tekstą arba `printf` šabloną pagal nurodytą kalbos parametrą arba aplinkos kintamąjį `$LANG`.

* **Kalbos nustatymas:** Jei pirmasis argumentas atitinka `--lang=*`, `-lang=*` arba `-l=*`, naudojama jame nurodyta kalba. Priešingu atveju naudojamas `$LANG` (jei nenustatytas – `en_US`).
* **Atsarginių variantų eiliškumas:** Jei nurodyta kalba nerasta, pirmiausia ieškoma `en_US=`, o jei ir jo nėra – universalaus šablono `*=`. Jei nerastas nė vienas atitikmuo, funkcija grąžina kodą `1`.
* **Šablonų formatavimas:** Visi argumentai po skirtuko `--` perduodami komandai `printf` šablonui užpildyti. Išvedama tik pirmoji suformatuota eilutė, todėl pertekliniai argumentai nesukuria šablono dublikatų.

**Pavyzdžiai:**

```sh
# 1. Naudojant aplinkos kintamąjį \$LANG
LANG="lt_LT.UTF-8" lang_msg "lt_LT=Operacija sėkminga" "en_US=Operation successful"

# 2. Tiesiogiai nurodant kalbą ir universalų atsarginį pranešimą (*=)
lang_msg -l=fr_FR "lt_LT=Klaida" "*=Default error"

# 3. Naudojant printf šabloną su parametrais po skirtuko '--'
lang_msg --lang=lt_LT.UTF-8 \
  "lt_LT=Failas '%s' turi %d eilučių" \
  "en_US=File '%s' has %d lines" \
  -- "ataskaita.txt" 42
```

### `function_exist [--lib=<bibliotekos_pavadinimas>|-lib=<bibliotekos_pavadinimas>|-l=<bibliotekos_pavadinimas>] <funkcijos_pavadinimas> [<funkcijos_pavadinimas2>...]`

Patikrina, ar nurodyta apvalkalo funkcija jau egzistuoja dabartinėje sesijoje.

* **Grąžina `0`:** Funkcija neegzistuoja (saugu deklaruoti).
* **Grąžina `1`:** Funkcija jau egzistuoja; į `stderr` išvedamas lokalizuotas įspėjimas apie mėginimą perrašyti funkciją.

**Pavyzdys:**

```sh
if function_exist --lib="mano-biblioteka.sh" "mano_funkcija"; then
  mano_funkcija() {
    echo "Funkcija sėkmingai apibrėžta"
  }
fi
```

### `file_exist [--dir=<katalogas>|-dir=<katalogas>|-d=<katalogas>] <failas1> [failas2...]`

Patikrina, ar visi nurodyti failai egzistuoja ir yra nuskaitomi (`[ -r ]`).

* **Bazinio katalogo parametras:** Jei pirmasis argumentas atitinka `--dir=*`, `-dir=*` arba `-d=*`, nurodytas kelias pridedamas prieš kiekvieną tikrinamą failo pavadinimą.
* **Klaidų valdymas:** Jei bent vienas failas nerastas arba neperskaitomas, į `stderr` išvedamas lokalizuotas klaidos pranešimas ir **visas scenarijus nutraukiamas** su išėjimo kodu `1` (`exit 1`).

**Pavyzdžiai:**

```sh
# 1. Tikrinant failus pagal pilną arba santykinį kelią
file_exist "./lib/utils.sh" "./lib/config.sh"

# 2. Tikrinant kelis failus nurodytame baziniame kataloge
file_exist -d="/usr/local/lib/myapp" "core.sh" "network.sh" "logger.sh"
```

### `is_script_sourced <vykdomo_scenarijaus_kelias> <bibliotekos_pavadinimas>`

Saugiklio funkcija, užtikrinanti, kad scenarijaus failas būtų naudojamas tik kaip įterptoji biblioteka, o ne vykdomas tiesiogiai.

* **Grąžina `0`:** Scenarijus įterptas kaip biblioteka (`$1` failo pavadinimas nesutampa su `$2`).
* **Grąžina `1`:** Perduota mažiau nei 2 argumentai; į `stderr` išvedamas klaidos pranešimas.
* **Grąžina `2`:** Failas paleistas tiesiogiai (`$1` failo pavadinimas sutampa su `$2`); į `stderr` išvedamas nurodymas failą įterpti.

**Pavyzdys:**

```sh
# Pagrindinio bibliotekos failo pradžioje:
is_script_sourced "$0" 'mano-biblioteka.sh' || return $? 2>/dev/null || exit $?
```

## Testavimas

Testų rinkinys automatiškai prisitaiko prie aktyvios `$LANG` lokalės (`lt_LT` arba `en_US`). Norėdami paleisti testus:

```sh
chmod +x ./tests/sh-helpers-test.sh
./tests/sh-helpers-test.sh

# Arba nurodant konkrečią kalbą:
LANG="en_US.UTF-8" ./tests/sh-helpers-test.sh
```
