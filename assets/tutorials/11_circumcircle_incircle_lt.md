# 11. Apibrėžtinis ir įbrėžtinis apskritimai

Nubrėžkite trikampio `ABC` apibrėžtinį ir įbrėžtinį apskritimus, pakeliui
slėpdami tarpines pagalbines tieses, kad brėžinys išliktų aiškus.

## 1. Pradinis trikampis ABC

Pradedame su trikampiu `ABC` ir trimis jo kraštinėmis. Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=-0.35, y=-0.2), point(name="B", x=0.35, y=-0.2), point(name="C", x=0.12, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Nubrėžkite vidurio statmenis

Pasirinkite įrankį **Vidurio statmuo** ir nubrėžkite `AB` ir `BC` vidurio
statmenis (`L1` ir `L2`). Jų sankirta yra apibrėžtinio apskritimo centras.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="A", p2="B")
> construct = perpendicular_bisector(p1="B", p2="C")

## 3. Raskite apibrėžtinio apskritimo centrą

Naudokite įrankį **Sankirta**, kad pažymėtumėte apibrėžtinio apskritimo
centrą `x1`, kur susikerta du vidurio statmenys (`L1` ir `L2`).

> tool = intersection
> construct = intersection(obj1="L1", obj2="L2")
> output

## 4. Nubrėžkite apibrėžtinį apskritimą

Pasirinkite įrankį **Apskritimas** ir nubrėžkite apskritimą su centru `x1`,
einantį per `A` (jis taip pat eina per `B` ir `C`).

> tool = circle
> add = circle(center="x1", point="A")
> output

## 5. Paslėpkite vidurio statmenis

Kad drobė nebūtų perkrauta prieš brėžiant įbrėžtinį apskritimą, paslėpkite
abu vidurio statmenis (`L1` ir `L2`) naudodami **Objektai** sąrašo mygtuką
viršutinėje dešinėje juostoje (arba pasirinkdami kiekvieną tiesę ir įrankių
juostoje spustelėdami **Slėpti**).

> hide_intermediates(L1)
> hide_intermediates(L2)

## 6. Nubrėžkite kampų pusiaukampines

Pasirinkite įrankį **Kampo pusiaukampinė** ir nubrėžkite kampų `ABC` ir `BCA`
pusiaukampines (`r1` ir `r2`), kad rastumėte įbrėžtinio apskritimo centrą.

> tool = angle_bisector
> construct = angle_bisector(p1="A", vertex="B", p2="C")
> construct = angle_bisector(p1="B", vertex="C", p2="A")

## 7. Raskite įbrėžtinio apskritimo centrą

Pasirinkite įrankį **Sankirta** ir raskite dviejų kampų pusiaukampinių (`r1`
ir `r2`) sankirtą, kad pažymėtumėte įbrėžtinio apskritimo centrą `x2`.

> tool = intersection
> construct = intersection(obj1="r1", obj2="r2")
> output

## 8. Nuleiskite statmenį į kraštinę AB

Pasirinkite įrankį **Statmuo** ir nuleiskite statmenį (`L3`) iš įbrėžtinio
apskritimo centro `x2` į kraštinę `AB`, kad rastumėte lietimosi kryptį.

> tool = perpendicular
> construct = perpendicular(line="AB", point="x2")

## 9. Pažymėkite lietimosi tašką ant AB

Pasirinkite įrankį **Sankirta** ir raskite naujo statmens (`L3`) ir kraštinės
`AB` sankirtą, kad pažymėtumėte lietimosi tašką `x3`.

> tool = intersection
> construct = intersection(obj1="L3", obj2="AB")

## 10. Nubrėžkite įbrėžtinį apskritimą

Pasirinkite įrankį **Apskritimas** ir nubrėžkite įbrėžtinį apskritimą su
centru `x2`, einantį per lietimosi tašką `x3`. Atkreipkite dėmesį, kad jis
liečia visas tris trikampio `ABC` kraštines.

> tool = circle
> add = circle(center="x2", point="x3")
> output

## 11. Paslėpkite likusias pagalbines tieses

Paslėpkite kampų pusiaukampines (`r1`, `r2`) ir nuleistą statmenį (`L3`), kad
liktų matomi tik trikampis `ABC`, jo apibrėžtinis ir įbrėžtinis apskritimai.

> hide_intermediates(r1)
> hide_intermediates(r2)
> hide_intermediates(L3)

## 12. Pamoka baigta

Kiekvienas trikampis turi įbrėžtinį apskritimą. Ar jis turi apibrėžtinį
apskritimą, priklauso nuo geometrijos: Euklido geometrijoje kiekvieno
trikampio vidurio statmenys susikerta apibrėžtinio apskritimo centre;
hiperbolinėje geometrijoje jie gali nesusikirsti, jei viršūnės yra per toli
viena nuo kitos; sferinėje geometrijoje didieji apskritimai visada susikerta
antipodinėse porose, todėl kiekvienas sferinis trikampis turi apibrėžtinį
apskritimą.

> ok
