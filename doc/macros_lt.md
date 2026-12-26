---
title: Makrokomandos ir scenarijai
---

**Makrokomanda** yra pakartotinai naudojama hiperbolinė konstrukcija,
supakuota kaip vienas įrankis. Užuot kaskart kartojus kelių žingsnių
konstrukciją liniuote ir skriestuvu, pasirenkate makrokomandą, spustelite jos
įvesties objektus drobėje ir įrankis sukuria visą konstrukciją iš karto.

Makrokomandos ir interaktyvios pamokos naudoja tą patį Markdown scenarijų
formatą (`.hyperbolic.md`).

## 1. Kaip veikia makrokomandos

Vykdant makrokomandą iš meniu **Konstruoti**:

-   **Įvesties raginimai:** Įrankis iš eilės prašo pasirinkti kiekvieną
    įvestį (taškus, tieses, apskritimus ar skaičius).

-   **Reaktyvi konstrukcija:** Kiekvienas žingsnis prideda tikrus objektus ir
    apribojimus į scenos grafą. Vėliau perkėlus įvestį, išvestys automatiškai
    atnaujinamos.

-   **Paslėpti tarpiniai objektai:** Matomi lieka tik kintamieji, nurodyti
    `> output ...` (arba paskutinio žingsnio kintamieji, jei `output`
    nenurodyta).

-   **Vienas atšaukimo žingsnis:** Visos makrokomandos sukurtos figūros
    atšaukiamos vienu veiksmu.

## 2. Aktyvių makrokomandų tvarkymas

Atidarykite **Tvarkyti makrokomandas ir scenarijus** iš meniu **Konstruoti**,
kad galėtumėte:

-   **Įjungti arba išjungti makrokomandas** žymimuoju langeliu.

-   **Kurti ir redaguoti:** spustelėkite **+**, pasirinkite makrokomandą arba
    naudokite **Įrašyti...**.

-   **Įkelti, išsaugoti ir bendrinti:** naudokite **Įkelti...**, **Išsaugoti**,
    **Išsaugoti kaip...** ir **Bendrinti nuorodą**.

-   **Išsaugoti įrankį / Išsaugoti ir vykdyti.**

Integruotos makrokomandos niekada neperrašomos; išsaugojus sukuriama
pasirinktinė kopija.

## 3. Makrokomanda ir pamoka

| Aspektas          | Vykdyti kaip makrokomandą       | Vykdyti kaip pamoką                   |
| ----------------- | ------------------------------- | ------------------------------------- |
| Vykdymas          | Visi žingsniai iš karto         | Po vieną `##` skyrių                  |
| Įvestys           | Esami scenos objektai           | Sukuriami pavyzdiniai objektai        |
| Tarpiniai         | Automatiškai paslepiami         | Rodomi žingsnis po žingsnio           |
| Pagalba           | Tik įvesties raginimas          | Kortelė, paryškinimas ir automatika   |
| Atšaukimas        | Viena transakcija               | Kiekvienas veiksmas atskirai          |

## 4. Kiti puslapiai

-   [Makrokomandų kalba](macro_language.html) — sintaksė, įvestys,
    kintamieji, `find_or_create` ir išvestys.

-   [Makrokomandų funkcijos](macro_functions.html) — visų 20 integruotų
    funkcijų sąrašas.
