[\[&nbsp;&uarr;&nbsp;\]](../readme.lt.md "Eiti link pradinio puslapio")

*[Angliškai](readme.en.md)*

*Diegimo vadovas: [lietuviškas](install.lt.md), [angliškas](install.en.md).*

# sh-init.sh

POSIX `sh` suderinama pagalbinė apvalkalo (shell) biblioteka, skirta daugiakalbių
pranešimų atvaizdavimui bei formatavimui ir funkcijų vardų konfliktų prevencijai.

## Projekto struktūra

```text
.
├── lib/
│   └── sh-init.sh         # Pagrindinis bibliotekos failas
├── tests/
│   └── sh-init-test.sh    # Automatinių testų rinkinys
├── install.en.md          # Diegimo aprašymas anglų kalba
├── install.lt.md          # Diegimo aprašymas lietuvių kalba
├── readme.en.md           # Dokumentacija anglų kalba
└── readme.lt.md           # Dokumentacija lietuvių kalba
```

## Savybės

* **Pakartotinio įkėlimo ir tiesioginio vykdymo apsauga:** Naudoja aplinkos
kintamąjį `SH_INIT_LOADED`, kad biblioteka nebūtų įterpta kelis kartus, ir
blokuoja tiesioginį failo paleidimą.
* **Lokalizuoti pranešimai (`lang_msg`):** Automatiškai parenka tekstą
pagal `--lang=`, `-lang=`, `-l=` parametrą arba sistemos `$LANG` kintamąjį
su atsargine paieškos grandine (`<kalba>=` -> `en_US=` -> `*=`) ir `printf`
šablonų palaikymu.
* **Funkcijų perrašymo kontrolė (`function_exists`):** Patikrina, ar funkcija
jau deklaruota dabartinėje aplinkoje, ir įspėja apie galimą konfliktą.

## Diegimas ir įterpimas

Šis failas yra **biblioteka** ir neturi būti vykdomas tiesiogiai. Įterpkite jį
į savo scenarijų naudojant `.` (dot) komandą:

```sh
#!/bin/sh

. ./lib/sh-init.sh
```

Jei norite matyti derinimui skirtus pranešimus apie pakartotinį failo įkėlimą,
prieš įterpdami nustatykite `DEBUG=1`:

```sh
DEBUG=1 . ./lib/sh-init.sh
```

## Funkcijų aprašymas

### `lang_msg [--lang=<kalba>|-lang=<kalba>|-l=<kalba>] <pranešimai...> [-- <printf_reikšmės...>]`

Išrenka pranešimo tekstą arba `printf` šabloną pagal nurodytą kalbos parametrą
arba aplinkos kintamąjį `$LANG`.

* **Kalbos nustatymas:** Jei pirmasis argumentas atitinka `--lang=*`, `-lang=*`
arba `-l=*`, naudojama jame nurodyta kalba. Priešingu atveju naudojamas `$LANG`
(jei nenustatytas – `en_US`).
* **Atsarginių variantų eiliškumas:** Jei nurodyta kalba nerasta, pirmiausia
ieškoma `en_US=`, o jei ir jo nėra – universalaus šablono `*=`. Jei nerastas
nė vienas atitikmuo, funkcija grąžina kodą `1`.
* **Šablonų formatavimas:** Visi argumentai po skirtuko `--` perduodami komandai
`printf` šablonui užpildyti. Išvedama tik pirmoji suformatuota eilutė,
todėl pertekliniai argumentai nesukuria šablono dublikatų.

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

### `function_exists <bibliotekos_pavadinimas> <funkcijos_pavadinimas>`

Patikrina, ar nurodyta apvalkalo funkcija jau egzistuoja dabartinėje sesijoje.

* **Grąžina `0`:** Funkcija neegzistuoja (saugu deklaruoti).
* **Grąžina `1`:** Funkcija jau egzistuoja; į `stderr` išvedamas lokalizuotas įspėjimas.

**Pavyzdys:**

```sh
if function_exists "mano-biblioteka.sh" "mano_funkcija"; then
  mano_funkcija() {
    echo "Funkcija sėkmingai apibrėžta"
  }
fi
```

## Testavimas

Testų rinkinys automatiškai prisitaiko prie aktyvios `$LANG` lokalės
(`lt_LT` arba `en_US`). Norėdami paleisti testus:

```sh
chmod +x ./tests/sh-init-test.sh
./tests/sh-init-test.sh

# Arba nurodant konkrečią kalbą:
LANG="en_US.UTF-8" ./tests/sh-init-test.sh
```
