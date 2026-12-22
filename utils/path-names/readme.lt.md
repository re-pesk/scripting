[\[&nbsp;&uarr;&nbsp;\]](../readme.lt.md "Eiti link pradinio puslapio")

*[Angliškai](readme.en.md)*

# `path-names`

Gryno POSIX `sh` bibliotekos `lib/path-names.sh` ir `lib/path-names-list.sh` su funkcijomis `parent_name`, `base_name`, `parent_name_list` ir `base_name_list`, atstojančiomis `dirname` ir `basename` komandas ir nenaudojančiomis jokių išorinių įrankių.

## Projekto struktūra

- `lib/path-names.sh` — vieno kelio funkcijos (`parent_name`, `base_name`).
- `lib/path-names-list.sh` — kelių sąrašo funkcijos (`parent_name_list`, `base_name_list`).
- `test/path-names-test.sh` — automatinių testų rinkinys.
- `readme.lt.md` / `readme.en.md` — dokumentacija lietuvių ir anglų kalbomis.

## Reikalavimai

- POSIX suderinamas apvalkalas (`sh`, pvz., `dash`, `ash`, `bash`).
- Aplinkos kintamasis `APPS_LIB`, nurodantis bendrų bibliotekų aplanką.
- Įdiegta priklausomybė `sh-helpers.sh` aplanke `${APPS_LIB}/sh-helpers.sh` (suteikianti funkcijas `is_script_sourced` ir `lang_msg`).

## Funkcijos

- `parent_name [--] <kelias>` — išveda vieno kelio tėvinį katalogą.
- `base_name [--] <kelias>` — išveda paskutinį vieno kelio segmentą.
- `parent_name_list [--delim=<skirtukas>] [--] <kelias>...` — išveda kelių tėvinius katalogus, atskirtus skirtuku (viduje kviečia `parent_name`).
- `base_name_list [--delim=<skirtukas>] [--] <kelias>...` — išveda paskutinius kelių segmentus, atskirtus skirtuku (viduje kviečia `base_name`).
- `_run_name_list <funkcija> [--delim=<skirtukas>] [--] <kelias>...` — vidinė pagalbinė funkcija, apdorojanti `--delim` ir kviečianti tikslinę vieno kelio funkciją.

## Parinktys

- `--delim=<reikšmė>`, `-delim=<reikšmė>`, `-d=<reikšmė>` — skirtukas tarp kelių išvesties reikšmių (galioja tik `parent_name_list` ir `base_name_list`; privalo būti pateikiamas su `=` viename argumente; numatytasis: `:`).
- `--` — baigia parinkčių nuskaitymą, todėl tolesni argumentai (net prasidedantys `-` arba `--`) laikomi keliais.

Vienišas `-` laikomas poziciniu kelio argumentu.

## Grąžinimo kodai

- `0` — visi pateikti kelio operandai apdoroti sėkmingai.
- `1` — pateiktas kelio operandas yra netinkamas (į `stderr` išvedamas klaidos pranešimas per `lang_msg` ir funkcijos darbas iškart nutraukiamas).
- `2` — funkcija neteisingai iškviesta (neatpažinta parinktis, trūksta `=`, nenurodytas nė vienas kelias arba vieno kelio funkcijai perduotas daugiau nei vienas kelias).

## Elgesio ypatumai

- Pasikartojantys `/` kelio gale ir prieš paskutinį segmentą pašalinami, o pradžioje esantys `/` išsaugomi pagal POSIX taisykles (pvz., `///kelias///failas///` virsta `///kelias` ir `failas`).
- `parent_name` ir `parent_name_list` keliams, sudarytiems tik iš `/` (pvz., `/` arba `///`), grąžina `/`, o tuščiam keliui `""` grąžina klaidą (kodas `1`).
- `base_name` ir `base_name_list` tiek tuščiam keliui `""`, tiek tik iš `/` sudarytiems keliams (`"/"`, `"///"`) grąžina klaidą (kodas `1`).
- Plėtinio nuėmimui naudokite standartinį POSIX parametrų plėtimą: `vardas="$(base_name "/a/b.sh")"; vardas="${vardas%.sh}"`.

## Naudojimas

```sh
. "\${APPS_LIB}/path-names.sh"
. "\${APPS_LIB}/path-names-list.sh"

parent_name "/abc/bcd/"
# /abc

parent_name_list "/abc/bcd/" "/var/log/syslog"
# /abc:/var/log

base_name "/usr/local/bin/script.sh"
# script.sh

base_name_list -d=", " "/tmp/a.txt" "/tmp/b.txt"
# a.txt, b.txt
```

## Testai

```sh
sh test/path-names-test.sh
```
