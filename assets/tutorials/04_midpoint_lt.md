# 4. Vidurio statmuo ir vidurio taškas

Nubrėžkite atkarpos `AB` vidurio statmenį ir vidurio tašką naudodami liniuotę
ir skriestuvą. Baigus šią pamoką atrakinami įrankiai **Vidurio taškas** ir
**Vidurio statmuo**.

## 1. Pradinė atkarpa AB

Pradedame su atkarpa `AB`, nubrėžta ryškia spalva. Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=-0.35, y=0.0, color="red"), point(name="B", x=0.35, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Nubrėžkite pagalbinius apskritimus

Jei norite, įrankių juostos spalvos mygtuku pasirinkite šviesesnę spalvą,
tada pasirinkite įrankį **Apskritimas** ir nubrėžkite apskritimą su centru `A`
per `B` bei antrąjį apskritimą su centru `B` per `A`.

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. Raskite abiejų apskritimų sankirtą

Pasirinkite įrankį **Sankirta** ir spustelėkite abu apskritimus, kad
pažymėtumėte du jų sankirtos taškus (`x1` ir `x2`).

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 4. Nubrėžkite ir pervadinkite vidurio statmenį

Jei norite, pasirinkite ryškią spalvą (pavyzdžiui, violetinę arba žalią)
įrankių juostos spalvos mygtuku, pasirinkite įrankį **Tiesė** ir nubrėžkite
tiesę (geodezinę) per `x1` ir `x2`. Taip pat galite ją pervadinti
(pavyzdžiui, į `bisector`) įrankių juostoje.

> tool = line
> add = line(p1="x1", p2="x2")
> output

## 5. Pažymėkite vidurio tašką

Pasirinkite įrankį **Sankirta** ir raskite sankirtą tarp tiesės nuo `A` iki
`B` ir tiesės nuo `x1` iki `x2` — tai yra vidurio taškas tarp `A` ir `B`.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection between the line from A to B and the line from x1 to x2 — this is the midpoint between A and B.")
> output

## 6. Paslėpkite abu apskritimus

Paslėpkite du tarpinius brėžinio apskritimus jų neištrindami (nes `x1` ir
`x2` nuo jų priklauso). Objektus galite paslėpti vienu iš dviejų būdų:

* Viršutinėje dešinėje juostoje spustelėkite **Objektai** sąrašo mygtuką, kad
  atidarytumėte objektų sąrašą, tada spustelėkite **Slėpti** (akies) piktogramą
  šalia kiekvieno apskritimo.

* Arba perjunkite į įrankį **Žymėti**, drobėje pasirinkite kiekvieną
  apskritimą ir įrankių juostoje spustelėkite mygtuką **Slėpti** (akis).

> hide_intermediates

## 7. Pamoka baigta

Įrankiai **Vidurio taškas** ir **Vidurio statmuo** dabar atrakinti.
Spustelėkite **Baigti (palikti sceną)**, kad užbaigtumėte pamoką.

> ok
