[\[&nbsp;&uarr;&nbsp;\]](../readme.lt.md "Eiti link pradinio puslapio")

*[Programinio kodo taisyklės](coding_rules.lt.md)*

# data-tree - Duomenų medis

data-tree - tai duomenų medžio struktūra, skirta saugoti hierarchiniams duomenims. Ji naudojama ten, kur negali būti panaudoti paprasti ir asocijuoti masyvai.

Šią struktūrą sudaro elementai, kurie gali būti arba galutiniai, arba sudėtiniai. Galutinis elementas - tai paprastas reikšmė: skaičius, loginė arba tekstinė reikšmė. Sudėtinį elementą sadaro kiti elementai.

Šakninis elementas - tai elementas, kuris nėra sudėtinio elemento narys. Medis gali turėti vieną ar keletą šakninių elementų.

## Vidinė forma

data-tree - struktūra saugoma specialiu teksto formatu, kuriame kiekviena reikšminė teksto dalis turi savo eilutę.

Reikšminės teksto dalys:

* Elemento pradžia `(`. Prieš šį simbolį gali būti tekstas.
* Elemento pabaiga `)`. Negali būti jokio teksto nei prieš šį simbolį, nei po jo.
* Vidinės teksto dalys, kiekviena atskiroje eilutėje. Jeigu eilutėje yra `(` simbolis, jis žymi gilesnio elemento pradžią, jeigu `)` simbolis, jis žymi elemento pabaigą, kitais atvejais tekstas yra elemento narys.

Tuščia eilutė neleidžiama.

## Operacijos

### Kūrimo operacijos

Duomenų Medis paprastai sukuriamas, konvertuojant kitas reikšmes. Tam yra skirtos funkcijos:

* dt_parse_to_tree - kuria struktūrą iš teksto
* dt_args_to_tree - kuria struktūrą iš argumentų
* dt_trim - struktūrą, pateiktą patogią suvokti pavidalu, paverčia į pavidalą, tinkamą apdorojimui

### Išvedimo ir eksporto operacijos

* dt_beautify - gražina esamą struktūrą patogaus suvokti teksto pavidalu

### Reikšmių gavimas

* dt_get_index - randa reikšminių teskto dalių indeksus
* dt_get_by_index - randa reikšmines teksto dalis pagal duotus indeksus

### ???

* dt_set_by_index
* dt_set_index

* dt_remove_by_index
* dt_remove_index
