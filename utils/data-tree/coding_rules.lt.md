[\[&nbsp;&uarr;&nbsp;\]](./readme.lt.md "Eiti link pradinio puslapio")

*[Angliškai](coding_rules.en.md)*

# Apvalkalo (Shell) programavimo taisyklės

## 1. Sintaksė, formatavimas ir kodo stilius

- **Simetriški `case` šablonų skliaustai:**
  - Visi `case` šablonai PRIVALO būti apgaubti simetriškais skliaustais: `(šablonas)` vietoj asimetriško `šablonas)`.
  - Leidžiamas kodas:

    ```sh
    case "$1" in
      (--file=*|-file=*|-f=*)
        FILE_PATH="${1#*=}"
        ;;
      (--help|-help|-h)
        show_help
        ;;
    esac
    ```

  - Neleidžiamas kodas:

    ```sh
    case "${1}" in
      --file=*|-file=*|-f=*)
        FILE_PATH="${1#*=}"
        ;;
    esac
    ```

- **Atitraukimas (Indentation):**
  - Kiekvienam atitraukimo lygmeniui naudojami griežtai **2 tarpai**. Tabuliacijos simboliai (Tabs) yra neleidžiami.
  - `case` sakinių viduje `(šablonas)` atitraukiamas 2 tarpais, o šakos komandos ir `;;` pabaigos žymeklis – 4 tarpais.

- **Kintamųjų išskleidimo skliaustai:**
  - Visi standartiniai ir vartotojo apibrėžti kintamieji PRIVALO būti apgaubti riestiniais skliaustais `${kintamojo_pavadinimas}` (pvz., `${FILE_PATH}`, `${i}`).
  - **Išimtis:** Specialiesiems poziciniams ir apvalkalo parametrams (`$0`, `$1`–`$9`, `$@`, `$*`, `$#`, `$?`, `$$`, `$!`) riestiniai skliaustai NĖRA būtini, nebent iškart po jų eina raidiniai-skaitmeniniai simboliai arba pabraukimo brūkšnys (pvz., `${10}`, `${1}_priesaga`).
  - (`[[ ... ]]` viduje vis tiek PRIVALOMA naudoti `${len}` vietoj `$len`)

- **Kintamųjų šablonų karpymo taisyklė:**
  - Atliekant kintamojo poeilutės šalinimą ar karpymą (`${var#šablonas}` arba `${var%šablonas}`), jei dešinėje pusėje yra kintamasis, jis PRIVALO būti griežtai apgaubtas dvigubomis kabutėmis, kad apvalkalas neinterpretuotų jo turinio kaip *glob* šablono (pvz., `*`, `?`, `[...]`), nebent toks elgesys yra numatytas.
  - Leidžiamas kodas:

    ```sh
    clean_val="${raw_val#"${prefix}"}"
    ```

  - Neleidžiamas kodas:

    ```sh
    clean_val="${raw_val#${prefix}}"
    ```

- **Ankstyvojo grįžimo (Early Return / Guard Clauses) taisyklė:**
  - Funkcijose, cikluose ir scenarijuose PRIVALOMA teikti pirmenybę **ankstyvojo grįžimo** šablonui (saugikliams), o ne giliai įdėtiems `if-else` blokams, kad būtų sumažintas atitraukimo gylis ir pagrindinė logika liktų aukščiausiame lygyje.
  - Pirmiausia patikrinamos neteisingos būsenos, trūkstamos būtinos sąlygos ar kraštiniai atvejai ir nedelsiant išeinama naudojant `return` (funkcijose), `continue`/`break` (cikluose) arba `exit` (scenarijaus lygiu).
  - Leidžiamas kodas:

    ```sh
    if [ ! -e "${file_path}" ]; then
      echo "File not found" >&2
      return 1
    fi

    process_file "${file_path}"
    ```

  - Neleidžiamas kodas:

    ```sh
    if [ -e "${file_path}" ]; then
      process_file "${file_path}"
    else
      echo "File not found" >&2
      return 1
    fi
    ```

- **`case` šablonų specifiškumo ir eiliškumo taisyklė:**
  - Kadangi `case` sakiniai tikrina šablonus nuosekliai ir įvykdo pirmąjį rastą atitikmenį, tikslesni šablonai PRIVALO visada eiti anksčiau už bendresnius ar pakaitos (*wildcard*) šablonus (tiek atskirose šakose, tiek vertikaliu brūkšniu `|` atskirtuose šablonų sąrašuose).
  - Vienos `case` šakos vėliavėlės variantams šablonai PRIVALO būti išrikiuoti nuo ilgiausio iki trumpiausio (ilgoji vėliavėlė su dviem brūkšneliais, ilgoji vėliavėlė su vienu brūkšneliu, trumpoji vėliavėlė).
  - Leidžiamas kodas:

    ```sh
    case "${arg}" in
      (--data=*|-data=*|-d=*)
        DATA="${arg#*=}"
        ;;
      (--*)
        echo "Unknown long option: ${arg}" >&2
        return 1
        ;;
      (-*)
        echo "Unknown short option: ${arg}" >&2
        return 1
        ;;
      (*)
        POSITIONAL_ARG="${arg}"
        ;;
    esac
    ```

  - Neleidžiamas kodas:

    ```sh
    case "${arg}" in
      (--*|-*)
        # Šis pakaitos šablonas pagauna "--data=foo" ir "-d=foo" anksčiau nei jie pasiekia tikslias šakas
        echo "Unknown option: ${arg}" >&2
        return 1
        ;;
      # Šablonai nėra išrikiuoti nuo ilgiausio iki trumpiausio
      (-d=*|-data=*|--data=*)
        DATA="${arg#*=}"
        ;;
    esac
    ```

- **Failo pabaigos (EOF) naujos eilutės taisyklė:**
  - Kiekvienas failas (tiek apvalkalo scenarijai, tiek Markdown dokumentai) PRIVALO baigtis tiksliai vienu naujos eilutės simboliu (`\n`), užtikrinant, kad failo gale netrūktų naujos eilutės ir neliktų papildomų tuščių eilučių (`\n\n`).

- **Markdown tuščių eilučių taisyklė:**
  - Prieš kiekvieną Markdown antraštę bei kodo bloką (įrėmintą `` ``` ``) ir iškart po jų visada paliekama viena tuščia eilutė.
  - **Išimtys:**
    - Pradinė tuščia eilutė neįterpiama, jei antraštė arba kodo blokas yra pačioje pirmoje failo eilutėje.
    - Baigiamoji tuščia eilutė (`\n\n`) neįterpiama, jei kodo blokas yra pačiame failo gale – pakanka vieno naujos eilutės simbolio (`\n`).

## 2. Argumentų apdorojimo taisyklės

- **Vėliavėlių tikrinimas pirmiau už pozicinius argumentus:**
  - Apdorojant komandinės eilutės ar funkcijos argumentus cikluose, vėliavėlės (argumentai, prasidedantys `-` arba `--`) `case` sakinyje PRIVALO būti tikrinamos **pirmiau** už pozicinius argumentus.
  - Vengiama nepasiekiamo ar „mirusio“ kodo šakų, atsirandančių tada, kai bendrieji šablonai (`*`) įrašomi prieš konkrečias parinkčių vėliavėles.
  - Leidžiamas kodas:

    ```sh
    while [ $# -gt 0 ]; do
      case "$1" in
        (--verbose|-verbose|-v)
          VERBOSE=true
          shift
          ;;
        (--*)
          echo "Unknown option: $1" >&2
          return 1
          ;;
        (*)
          POSITIONAL_ARGS="${POSITIONAL_ARGS} $1"
          shift
          ;;
      esac
    done
    ```

  - Neleidžiamas kodas:

    ```sh
    while [ $# -gt 0 ]; do
      case "$1" in
        # (*) pirmiausia atitinka viską
        (*)
          POSITIONAL_ARGS="${POSITIONAL_ARGS} $1"
          shift
          ;;
        # Šis kodas yra nepasiekiamas
        (--verbose|-verbose|-v)
          VERBOSE=true
          shift
          ;;
      esac
    done
    ```

- **Vėliavėlių pavadinimų ir reikšmių priskyrimo taisyklė:**
  - Scenarijai ir funkcijos PRIVALO griežtai priimti tik šių formatų vėliavėles:
    - **Ilgosios vėliavėlės:** prasidedančios vienu brūkšneliu (`-flag`) arba dviem brūkšneliais (`--flag`).
    - **Trumposios vėliavėlės:** prasidedančios vienu brūkšneliu, po kurio eina vienas simbolis (`-f`).
  - **Loginio tipo (*boolean*) vėliavėlės:** Bet kuri vėliavėlė, perduota be lygybės ženklo (`=`), PRIVALO būti traktuojama griežtai kaip vienas loginis jungiklis (pvz., `--verbose`, `-verbose`, `-v`). Kelių simbolių vėliavėlės su vienu brūkšneliu (pvz., `-vd`) NĖRA skaidomos į sujungtas trumpąsias vėliavėles; jos vertinamos griežtai kaip viena ilgoji loginio tipo vėliavėlė.
  - **Reikšmę priimančios vėliavėlės:** Bet kuri vėliavėlė, priimanti reikšmę, PRIVALO naudoti lygybės ženklą (`=`), skiriantį vėliavėlės pavadinimą nuo jos reikšmės viename argumente (pvz., `--dir=/kelias`, `-dir=/kelias`, `-d=/kelias`). Tarpu atskirtos reikšmės (pvz., `-d /kelias` arba `--dir /kelias`) yra NELEIDŽIAMOS.
  - Leidžiamas kodas:

    ```sh
    case "$1" in
      (--verbose|-verbose|-v)
        VERBOSE=true
        ;;
      (--dir=*|-dir=*|-d=*)
        TARGET_DIR="${1#*=}"
        ;;
    esac
    ```

  - Neleidžiamas kodas:

    ```sh
    # Reikšmės atskirtos tarpais
    case "$1" in
      (--verbose|-verbose|-v)
        case "$2" in
          (--*|-*)
            VERBOSE=true
            shift
            ;;
          (*)
            VERBOSE_VAL="$2"
            shift 2
            ;;
        esac
        ;;
      (--dir|-dir|-d)
        case "$2" in
          (--*|-*)
            HAS_DIR=true
            shift 1
            ;;
          (*)
            TARGET_DIR="$2"
            shift 2
            ;;
        esac
        ;;
      (*)
        ...
        ;;
    esac
    ```

## 3. Bibliotekos funkcijų vėliavėlės

- Standartinės vėliavėlės, naudojamos bibliotekoje:
  - `--data=* | -data=* | -d=*` -> Duomenys.
  - `--sep=*  | -sep=*  | -s=*` -> Elementų atskyrimo simbolis.
  - `--ksep=* | -ksep=* | -k=*` -> Rakto-reikšmės atskyrimo simbolis.
  - `--mode=* | -mode=* | -m=*` -> Paieškos konteksto būsena ("raw" - numatytoji).
