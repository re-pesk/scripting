[\[&nbsp;&uarr;&nbsp;\]](../readme.lt.md "Eiti link pradinio puslapio")

*[Angliškai](readme.en.md)*

*Diegimo vadovas: [lietuviškas](install.lt.md), [angliškas](install.en.md).*

# Bash Strict Mode

Šis projektas pateikia pakartotinai naudojamą Bash griežtojo režimo
(*strict mode*) nustatymų failą (`lib/strict-mode.bash`) ir automatizuotą
testų rinkinį (`test/strict-mode-test.bash`), kuris patikrina, ar šios nuostatos
veikia taip, kaip tikimasi.

## Projekto struktūra

```text
.
├── lib/
│   └── strict-mode.bash       # Griežtojo režimo konfigūracija
├── test/
│   └── strict-mode-test.bash  # Testų skriptas
├── install.en.md              # Diegimo aprašymas anglų kalba
├── install.lt.md              # Diegimo aprašymas lietuvių kalba
├── readme.en.md               # Aprašymas anglų kalba
└── readme.lt.md               # Aprašymas lietuvių kalba
```

## Ką daro `lib/strict-mode.bash`?

* **`set -euo pipefail`**:
  * `-e` (`errexit`) – nutraukia vykdymą, kai komanda grąžina nenulinį išeigos kodą.
  * `-u` (`nounset`) – laiko klaidą bandymą pasiekti nenustatytą kintamąjį.
  * `-o pipefail` – užtikrina, kad konvejerio (`|`) klaida neliktų nepastebėta.
* **`IFS=$'\n\t'`**: pašalina tarpą iš laukų skyriklių, palikdamas naują eilutę
(`\n`) ir tabuliaciją (`\t`). Tai padeda išvengti netikėto žodžių skaidymo ties
tarpais failų varduose ar tekstuose.
* **`shopt -s inherit_errexit 2>/dev/null || true`**: įjungia `inherit_errexit`
(kai palaikoma Bash versijoje), kad klaidų režimas persiduotų subapvalkalo
komandų pakeitimams.
* **`shopt -s extglob`**: įjungia išplėstinius šablonų atitikmenis (*extended
globbing*), pavyzdžiui, `@(a|b|c)`.

## Kaip naudoti savo skriptuose

Įtraukite `lib/strict-mode.bash` savo Bash skripto pradžioje:

```bash
#!/usr/bin/env bash

. "${APPS_LIB}/strict-mode.bash"
```

## Testų paleidimas

Suteikite vykdymo teises ir paleiskite testų skriptą:

```bash
cd <projekto katalogas>
chmod +x test/strict-mode-test.bash
test/strict-mode-test.bash
```

Jei visi testai praeina sėkmingai, skriptas išveda `[OK]` kiekvienam patikrinimui
ir baigia darbą su išeigos kodu `0`.
