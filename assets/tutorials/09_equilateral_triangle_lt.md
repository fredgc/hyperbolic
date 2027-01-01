# 9. Lygiakraštis trikampis

Nubrėžkite lygiakraštį trikampį su pagrindu `AB`. Baigus šią pamoką
atrakinamas įrankis **Lygiakraštis trikampis**.

## 1. Pradinė pagrindo atkarpa AB

Pradedame su atkarpa `AB`. Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=-0.25, y=-0.1), point(name="B", x=0.25, y=-0.1), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Nubrėžkite vienodo spindulio apskritimus

Pasirinkite įrankį **Apskritimas**. Nubrėžkite apskritimą su centru `A`,
einantį per `B`, ir apskritimą su centru `B`, einantį per `A`.

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. Raskite abiejų apskritimų sankirtą

Pasirinkite įrankį **Sankirta** ir spustelėkite abu apskritimus, kad
pažymėtumėte jų sankirtos taškus (`x1` ir `x2`). Bet kuris sankirtos taškas
yra vienodu atstumu nuo `A` ir `B`.

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")
> output

## 4. Nubrėžkite likusias kraštines

Pasirinkite įrankį **Atkarpa** ir nubrėžkite atkarpą nuo `A` iki `x1` bei
atkarpą nuo `B` iki `x1`, kad užbaigtumėte lygiakraštį trikampį.

> tool = segment
> add = segment(p1="A", p2="x1")
> add = segment(p1="B", p2="x1")
> output

## 5. Paslėpkite pagalbinius apskritimus

Tarpinius brėžinio objektus galite paslėpti jų neištrindami (nes `x1` vis
dar priklauso nuo apskritimų). Perjunkite į įrankį **Žymėti**, pasirinkite
kiekvieną apskritimą ir spustelėkite **Slėpti** (akies) piktogramą įrankių
juostoje — arba naudokite **Objektai** sąrašo mygtuką viršutinėje dešinėje
juostoje — kad paslėptumėte abu apskritimus.

> hide_intermediates

## 6. Pamoka baigta

Įrankis **Lygiakraštis trikampis** dabar atrakintas įrankių juostos meniu
**Brėžimas**.

> ok
