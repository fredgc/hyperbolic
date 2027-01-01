# 13. Bendrasis ultralygiagrečių tiesių statmuo

:::euclidean
Ši pamoka veikia tik hiperbolinėje geometrijoje (Euklido tiesės niekada nėra
ultralygiagrečios).
:::
:::spherical
Ši pamoka veikia tik hiperbolinėje geometrijoje (skirtingi didieji apskritimai
visada susikerta).
:::
:::hyperbolic
Nubrėžkite vienintelę geodezinę, statmeną dviem laisvai parinktoms
(nesimetrinėms) ultralygiagrečioms hiperbolinėms tiesėms, naudodami bendrąją
Hilberto brėžimo liniuote ir skriestuvu konstrukciją.

## 1. Dvi nesimetrinės ultralygiagrečios tiesės

Pradedame su dviem ultralygiagrečiomis tiesėmis: `L1` (per `A` ir `B`) ir
`L2` (per `P` ir `Q`). Atkreipkite dėmesį, kad `A` yra arčiau `L2` nei `B`,
todėl tiesės nėra simetriškos. Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=-0.45, y=0.25), point(name="B", x=0.45, y=0.45), line(name="L1", p1="A", p2="B"), point(name="P", x=-0.5, y=0.0, hidden=true), point(name="Q", x=0.5, y=0.0, hidden=true), line(name="L2", p1="P", p2="Q")
> ok

## 2. Nuleiskite statmenis iš A ir B į L2

Pasirinkite įrankį **Statmuo** ir nuleiskite statmenis iš `A` (`L3`) bei `B`
(`L4`) į `L2`.

> tool = perpendicular
> construct = perpendicular(line="L2", point="A")
> construct = perpendicular(line="L2", point="B")

## 3. Pažymėkite statmenų pagrindus

Pasirinkite įrankį **Sankirta** ir raskite `L3` su `L2` sankirtą (pagrindas
`x1`) bei `L4` su `L2` sankirtą (pagrindas `x2`).

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> construct = intersection(obj1="L4", obj2="L2")

## 4. Išmatuokite atstumą nuo A iki x1

Pasirinkite įrankį **Atstumas** ir spustelėkite `A`, tada `x1`, kad
išmatuotumėte `A-x1 = d(A, x1)`.

> tool = measureDistance
> add = distance(p1="A", p2="x1")

## 5. Perkelkite atstumą A-x1 ant L4

Pasirinkite **Apskritimas (spindulys)**, spustelėkite `x2` ir pasirinkite
`A-x1`, kad nubrėžtumėte apskritimą `C1`, kurio spindulys `d(A, x1)`.

> tool = circleRadius
> add = circle(center="x2", radius="A-x1")

## 6. Pažymėkite tašką C tokiame pačiame aukštyje ant L4

Pasirinkite įrankį **Sankirta** ir raskite `C1` su `L4` sankirtą, kad
pažymėtumėte `x3` ir `x4`. Taškas toje pačioje `L2` pusėje kaip `B` yra
tokiu pačiu atstumu nuo `L2` kaip ir `A`.

> tool = intersection
> construct = intersection(obj1="C1", obj2="L4")

## 7. Paslėpkite C1 ir nenaudojamą sankirtą (nebūtina)

Apskritimas `C1` ir apatinė sankirta ant `L4` (ta, kuri yra priešingoje `L2`
pusėje nei `B`) jums nebereikalingi. Galite juos paslėpti sąraše
**Objektai** (akies piktograma), spustelėti **Padaryk už mane** arba
spustelėti **Tęsti**, kad paliktumėte juos matomus.

> optional_hide = C1, other_side(x3|x4, L2, B)

## 8. Nubrėžkite atraminį apskritimą taške A

Norėdami paslinkti `L1` išilgai `L2` nuo `x1` iki `x2`, pasirinkite įrankį
**Apskritimas** ir nubrėžkite apskritimą `C2` su centru `A`, einantį per
`x1`.

> tool = circle
> add = circle(center="A", point="x1")

## 9. Raskite C2 ir L1 sankirtą

Pasirinkite įrankį **Sankirta** ir raskite `C2` su `L1` sankirtą, kad
pažymėtumėte `x5` ir `x6`.

> tool = intersection
> construct = intersection(obj1="C2", obj2="L1")

## 10. Nubrėžkite pirmąjį atraminį trikampį

Norėdami perkelti kampą tarp `L3` ir `L1` į tašką `x4` ant `L4`, nubrėšime
kongruentų trikampį pagal **KKK** (kraštinė-kraštinė-kraštinė): nukopijavus
visus tris kraštinių ilgius, kampai taip pat sutampa.

Taškai `A`, `x1` ir `x5` jau turi dvi kraštines tiesėse `L3` ir `L1`.
Pasirinkite įrankį **Atkarpa** ir sujunkite `x1` su `x5`, kad uždarytumėte
trikampį `△A x1 x5`.

> tool = segment
> add = segment(p1="x1", p2="x5")

## 11. Išmatuokite kampo stygą

Pasirinkite įrankį **Atstumas** ir spustelėkite `x1`, tada `x5`, kad
išmatuotumėte trečiąją kraštinę `x1-x5 = d(x1, x5)`.

> tool = measureDistance
> add = distance(p1="x1", p2="x5")

## 12. Nubrėžkite atitinkamą apskritimą taške x4

Dabar brėžiame kongruentų trikampį `△x4 x2 x7` taške `x4`. Pirmoji kraštinė
`x4-x2` jau atitinka `A-x1` (iš apskritimo `C1`).

Pasirinkite įrankį **Apskritimas** ir nubrėžkite apskritimą `C3` su centru
`x4` (sankirtos taškas toje pačioje `L2` pusėje kaip `B`), einantį per `x2`
(atitinkantis spindulį `A-x1 = A-x5`).

> tool = circle
> add = circle(center="x4", point="x2")

## 13. Perkelkite kampo stygą į x2

Pasirinkite **Apskritimas (spindulys)**, spustelėkite `x2` ir pasirinkite
`x1-x5`, kad nubrėžtumėte apskritimą `C4`. Tai perkelia trečiąją kraštinę
(stygos ilgį `x1-x5`) į `x2`.

> tool = circleRadius
> add = circle(center="x2", radius="x1-x5")

## 14. Raskite C3 ir C4 sankirtą

Pasirinkite įrankį **Sankirta** ir raskite `C3` su `C4` sankirtą (`x7` ir
`x8`). Sankirtos taškas dešinėje `L4` pusėje (`x7`) yra trečioji mūsų
nukopijuoto trikampio viršūnė.

> tool = intersection
> construct = intersection(obj1="C3", obj2="C4")

## 15. Nubrėžkite antrąjį trikampį

Pasirinkite įrankį **Atkarpa** ir sujunkite `x2` su `x7`, kad uždarytumėte
trikampį `△x4 x2 x7` (su `x4-x2` ant `L4`, o `x4-x7` užbaigiama toliau).

Visos trys kraštinių poros yra lygios:

- `d(x4, x2) = d(A, x1)` (iš `C1`).

- `d(x4, x7) = d(A, x5)` (iš `C3` ir `C2`, abiejų spindulys `A-x1`).

- `d(x2, x7) = d(x1, x5)` (iš `C4`).

Taigi `△x4 x2 x7 ≅ △A x1 x5` pagal **KKK**. Kadangi atitinkamos kongruenčių
trikampių dalys yra kongruenčios, sutampa ir jų kampai — ypač
`∠x2 x4 x7 = ∠x1 A x5`.

> tool = segment
> add = segment(p1="x2", p2="x7")

## 16. Nubrėžkite paslinktą tiesę

Pasirinkite įrankį **Tiesė** ir nubrėžkite tiesę `L5` per `x4` ir `x7`
(sankirtą dešinėje `L4` pusėje, atitinkančią `x5`). Būtinai pasirinkite `x7`
**dešinėje** `L4` pusėje — pasirinkus `x8` kairėje, `L1` atspindima, o ne
paslenkama.

Kadangi `x4` yra tokiu pačiu atstumu nuo `L2` kaip ir `A`, o
`∠x2 x4 x7 = ∠x1 A x5` iš mūsų kongruenčių trikampių, `L5` yra `L1`, kietai
paslinkta išilgai `L2`.

> tool = line
> add = line(p1="x4", p2="x7")

## 17. Paslėpkite nenaudojamus apskritimus ir taškus (nebūtina)

Apskritimai `C2`, `C3` ir `C4` bei dvi nenaudojamos sankirtos (`x6` ir `x8`)
jums nebereikalingi. Galite juos paslėpti sąraše **Objektai**, spustelėti
**Padaryk už mane** arba spustelėti **Tęsti**, kad paliktumėte juos matomus.

> optional_hide = C2, C3, C4, farthest(x5|x6, B), closest(x7|x8, A)

## 18. Raskite paslinktos tiesės ir L1 sankirtą

Pasirinkite įrankį **Sankirta** ir raskite `L5` su `L1` sankirtą, kad
rastumėte tašką `x9`.

> tool = intersection
> construct = intersection(obj1="L5", obj2="L1")

## 19. Išmatuokite atstumą nuo x4 iki x9

Pasirinkite įrankį **Atstumas** ir spustelėkite `x4`, tada `x9`, kad
išmatuotumėte `x4-x9`.

> tool = measureDistance
> add = distance(p1="x4", p2="x9")

## 20. Perkelkite x4-x9 išilgai L1 iš A

Pasirinkite **Apskritimas (spindulys)**, spustelėkite `A` ir pasirinkite
`x4-x9`, kad nubrėžtumėte apskritimą `C5`.

> tool = circleRadius
> add = circle(center="A", radius="x4-x9")

## 21. Pažymėkite vienodai nutolusį porininką ant L1

Pasirinkite įrankį **Sankirta** ir raskite `C5` su `L1` sankirtą, kad
pažymėtumėte `x10` ir `x11`. Kadangi `L5` yra `L1`, kietai paslinkta išilgai
`L2`, sankirta **kairėje** `A` pusėje (atitinkanti pusę, kurioje `x9` yra
`x4` atžvilgiu) yra kitas taškas, esantis lygiai tokiu pačiu hiperboliniu
atstumu nuo `L2` kaip ir `x9`.

> tool = intersection
> construct = intersection(obj1="C5", obj2="L1")

## 22. Paslėpkite C5 ir nenaudojamą sankirtą (nebūtina)

Apskritimas `C5` ir sankirta ant `L1`, esanti arčiau `x9`, jums
nebereikalingi. (Paskutiniam žingsniui reikalinga tik tolimesnė sankirta
**kairėje** `A` pusėje.) Galite juos paslėpti sąraše **Objektai**,
spustelėti **Padaryk už mane** arba spustelėti **Tęsti**, kad paliktumėte
juos matomus.

> optional_hide = C5, closest(x10|x11, x9)

## 23. Nubrėžkite bendrąjį statmenį

Pasirinkite įrankį **Vidurio statmuo** ir spustelėkite `x9` bei jo vienodai
nutolusį porininką kairėje `A` pusėje (`x10` arba `x11`). Kadangi šie du
taškai turi vienodą hiperbolinį atstumą iki `L2`, jų vidurio statmuo kerta
tiek `L1`, tiek `L2` stačiu kampu — tai yra vienintelis bendrasis statmuo.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x9", p2="farthest(x10|x11, x9)")
> output

## 24. Pamoka baigta

Net dviem laisvai parinktoms, nesimetrinėms ultralygiagrečioms tiesėms
vienos tiesės paslinkimas išilgai kitos sukuria taškų porą ant `L1`,
vienodu atstumu nutolusią nuo `L2`, o jų vidurio statmuo yra vienintelis
bendrasis statmuo.

> ok
:::

:::euclidean
Ši pamoka veikia tik hiperbolinėje geometrijoje.

Euklido geometrijoje dvi tiesės arba susikerta, arba yra visur lygiagrečios
(niekada ultralygiagrečios), todėl Hilberto konstrukcija netaikoma.
Norėdami paleisti šią pamoką, perjunkite į **Hiperbolinė** per
**Meniu -> Geometrija**.

## 1. Tik hiperbolinei geometrijai

Ši pamoka veikia tik hiperbolinėje geometrijoje. Perjunkite į
**Hiperbolinė** per **Meniu -> Geometrija**, arba spustelėkite **Baigti**,
kad išeitumėte.

> ok
:::

:::spherical
Ši pamoka veikia tik hiperbolinėje geometrijoje.

Sferinėje geometrijoje bet kurie du skirtingi didieji apskritimai visada
susikerta, todėl ultralygiagrečių tiesių nėra. Norėdami paleisti šią
pamoką, perjunkite į **Hiperbolinė** per **Meniu -> Geometrija**.

## 1. Tik hiperbolinei geometrijai

Ši pamoka veikia tik hiperbolinėje geometrijoje. Perjunkite į
**Hiperbolinė** per **Meniu -> Geometrija**, arba spustelėkite **Baigti**,
kad išeitumėte.

> ok
:::
