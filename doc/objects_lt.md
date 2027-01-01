---
title: Objektai ir objektų sąrašas
---

Kiekviena konstrukcija sudaroma iš keturių tipų objektų: **taškų**,
**tiesių** (pilnų tiesių, spindulių ir atkarpų), **apskritimų** ir
**skaičių**.

## Ką objektai reiškia kiekvienoje geometrijoje

| Objektas     | Euklido                          | Sferinė                               | Hiperbolinė                          |
| ------------ | -------------------------------- | ------------------------------------- | ------------------------------------ |
| **Taškas**   | $(x, y)$ plokštumoje             | Vienetinis vektorius $(x, y, z)$      | Taškas atvirame diske $|z|<1$        |
| **Tiesė**    | Begalinė tiesė                   | Pilnas didysis apskritimas            | Statmenas lankas arba skersmuo diske |
| **Spindulys**| Pustiesė nuo pradžios taško      | Pusė didžiojo apskritimo              | Lankas/skersmuo iki idealaus galo    |
| **Atkarpa**  | Baigtinė tiesi atkarpa           | Trumpesnis didžiojo apskritimo lankas | Baigtinis geodezinės lankas          |
| **Apskrit.** | Įprastas Euklido apskritimas     | Vienodo lanko ilgio taškų aibė        | Euklido apskritimas su paslinktu c.  |
| **Kampas**   | Standartinis plokštumos kampas   | Kampas tarp didžiojo apskr. liestinių | Konforminis kampas tarp liestinių    |
| **Atstumas** | $2\times$ Euklido ilgis          | Didžiojo apskritimo lankas (maks $\pi$)| Hiperbolinė metrika (neribota)      |

## Objektų sąrašo dialogas

Atverkite mygtuką **Objektai** viršutinėje dešinėje juostoje, kad
peržiūrėtumėte ir redaguotumėte kiekvieną dabartinio brėžinio objektą.
Kiekvienoje eilutėje yra:

* **Spalvos piktograma (kairėje)**: spustelėkite objekto piktogramą, kad
  atvertumėte iškylantįjį meniu ir pakeistumėte paletės spalvą (palaiko
  atšaukimą ir pakartojimą).

* **Redaguojamas pavadinimas**: spustelėkite pavadinimą, kad pervadintumėte
  objektą tiesiogiai sąraše.

* **Užvedimo patarimas**: užveskite pelę ant eilutės, kad pamatytumėte, kaip
  objektas buvo sukurtas (pavyzdžiui, *„L1 ir L2 sankirta“*, *„Atkarpa per P
  ir Q“* arba *„Apskritimas su centru A per B“*).

* **Neapibrėžtumo indikatorius (`link_off`)**: atsiranda šalia sankirtos
  taško, kai jo apibrėžiantys objektai dabartinėje geometrijoje nebesusikerta
  (pavyzdžiui, perjungus geometriją).

* **Rodyti / slėpti (akies piktograma)**: perjunkite matomumą neištrindami
  priklausomų objektų. Paslėpti tarpiniai objektai lieka aktyvūs
  apribojimai.

* **Užrakinti / atrakinti (spynos piktograma)**: užfiksuokite objekto padėtį
  arba reikšmę. Apribojimų sprendiklis atsižvelgia į užrakintus objektus
  tempiant kitas konstrukcijos dalis.

## Žymėjimas ir perėjimas per objektus

Su įrankiu **Žymėti** (`Esc`) spustelėkite objektą drobėje, kad jį
pažymėtumėte. Jei toje pačioje vietoje persidengia keli objektai,
pakartotiniai paspaudimai pereina per juos nuo artimiausio iki tolimiausio.
