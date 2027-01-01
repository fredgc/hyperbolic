# 6. Kampo pusiaukampinė

Padalykite kampą pusiau naudodami liniuotę ir skriestuvą. Baigus šią pamoką
atrakinamas įrankis **Kampo pusiaukampinė**.

## 1. Du spinduliai su bendru tašku A

Pradedame su dviem spinduliais, turinčiais bendrą viršūnę `A`, nubrėžtais
ryškiomis spalvomis. Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=0.0, y=0.0, color="red"), point(name="P", x=0.5, y=0.0, color="red"), point(name="Q", x=0.22, y=0.45, color="red"), line(name="AP", p1="A", p2="P", style="ray"), line(name="AQ", p1="A", p2="Q", style="ray")
> ok

## 2. Nubrėžkite pagalbinį apskritimą

Jei norite, įrankių juostos spalvos mygtuku pasirinkite šviesesnę spalvą,
pasirinkite įrankį **Apskritimas** ir nubrėžkite apskritimą su centru `A`
(pavyzdžiui, einantį per `P`).

> tool = circle
> add = circle(center="A")

## 3. Raskite apskritimo ir abiejų spindulių sankirtą

Pasirinkite įrankį **Sankirta** ir spustelėkite apskritimą bei kiekvieną
spindulį, kad pažymėtumėte du vienodu atstumu esančius sankirtos taškus (`x1`
ir `x2`) ant spindulių.

> tool = intersection
> construct = intersection(obj1="circle", obj2="AP")
> construct = intersection(obj1="circle", obj2="AQ")

## 4. Nubrėžkite du vienodo spindulio apskritimus su centrais x1 ir x2

Norėdami garantuoti, kad du apskritimai su skriestuvu turi lygiai tokį patį
spindulį, abiem naudokite atstumą tarp `x1` ir `x2` (nes
$d(x_1, x_2) = d(x_2, x_1)$):

1. Pasirinkite įrankį **Apskritimas**.

2. Spustelėkite `x1` (centras), tada spustelėkite `x2` (taškas ant
   apskritimo).

3. Spustelėkite `x2` (centras), tada spustelėkite `x1` (taškas ant
   apskritimo).

> tool = circle
> add = circle(center="x1", point="x2")
> add = circle(center="x2", point="x1")

## 5. Raskite abiejų naujų apskritimų sankirtą

Pasirinkite įrankį **Sankirta** ir spustelėkite du naujus apskritimus, kad
rastumėte jų sankirtos tašką (-us).

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 6. Nubrėžkite kampo pusiaukampinę

Jei norite, įrankių juostos spalvos mygtuku pasirinkite ryškią spalvą
(pavyzdžiui, žalią arba violetinę), pasirinkite įrankį **Tiesė** ir
nubrėžkite tiesę per `A` ir sankirtos tašką. Taip pat pusiaukampinę tiesę
galite pervadinti įrankių juostoje.

> tool = line
> construct = angle_bisector(p1="P", vertex="A", p2="Q")
> output

## 7. Pamoka baigta

Įrankis **Kampo pusiaukampinė** dabar atrakintas įrankių juostos meniu
**Brėžimas**. Spustelėkite **Baigti**, kad užbaigtumėte pamoką.

> ok
