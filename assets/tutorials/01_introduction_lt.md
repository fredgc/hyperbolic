# 1. Įvadas: geometrijos įrankio naudojimas

:::hyperbolic
Išmokite brėžti taškus, geodezines tieses ir apskritimus Puankarė diske bei
naviguoti hiperbolinėje erdvėje naudojant Mėbijaus poslinkius.
:::
:::euclidean
Išmokite brėžti taškus, tieses ir apskritimus Euklido plokštumoje bei tempti
ir tyrinėti brėžinius.
:::
:::spherical
Išmokite brėžti taškus, didžiųjų apskritimų tieses ir apskritimus vienetinėje
sferoje bei sukti gaublį, kad apžiūrėtumėte brėžinius.
:::

:::hyperbolic
## 1. Sveiki atvykę į Puankarė diską

Puankarė diskas vaizduoja visą begalinę hiperbolinę plokštumą vienetinio
apskritimo viduje. Tiesės (geodezinės) atrodo kaip apskritimų lankai, statmeni
kraštui, arba skersmenys, einantys per centrą.
:::
:::euclidean
## 1. Sveiki atvykę į Euklido plokštumą

Jūs dirbate plokščioje Euklido plokštumoje. Tiesės tęsiasi be galo, o
apskritimai turi įprastą pastovų Euklido spindulį.
:::
:::spherical
## 1. Sveiki atvykę į vienetinę sferą

Jūs dirbate vienetinės sferos paviršiuje. Tiesės (geodezinės) yra didieji
apskritimai, o užpakalinė sferos pusė brėžiama blankiau.
:::

Norėdami pradėti, spustelėkite „Tęsti“.

> reset
> ok

## 2. Pasirinkite taško įrankį

Įrankių juostoje pasirinkite įrankį **Taškas**.

> tool = point

## 3. Padėkite du taškus

Spustelėkite netoli `(-0.35, -0.25)`, kad padėtumėte pirmąjį tašką (ne centre,
kad tiesė tarp dviejų taškų aiškiai parodytų kreivumą neeuklidinėse
geometrijose).

> add = point(x=-0.35, y=-0.25)

## 4. Padėkite antrąjį tašką

Spustelėkite netoli `(0.4, 0.2)`, kad padėtumėte antrąjį tašką.

> add = point(x=0.4, y=0.2)

## 5. Nubrėžkite geodezinę tiesę

Perjunkite į įrankį **Tiesė** ir spustelėkite abu taškus, kad nubrėžtumėte
vienintelę per juos einančią tiesę.

> tool = line
> add = line

## 6. Nubrėžkite apskritimą

Perjunkite į įrankį **Apskritimas**. Pirmiausia spustelėkite pirmąjį tašką
kaip centrą, tada spustelėkite antrąjį tašką ant apskritimo.

> tool = circle
> add = circle

## 7. Pasirinkite ir tempkite

Perjunkite į įrankį **Žymėti** ir tempkite `p2` link `(0.2, 0.45)`, kad
pamatytumėte, kaip atsinaujina tiesė ir apskritimas. Jei du objektai yra labai
arti vienas kito, keli paspaudimai toje pačioje vietoje perjungs artimus
objektus.

> tool = select
> drag = p2(x=0.2, y=0.45, tol=0.25)

## 8. Paslinkite diską (Mėbijaus poslinkis)

Perjunkite į įrankį **Mėbijaus poslinkis** ir tempkite bet kur drobėje. Tai
pritaiko hiperbolinę izometriją, perkeliančią kitą disko sritį į centrą,
kartu išsaugant visus hiperbolinius atstumus ir kampus.

> tool = moveDisk
> move_disk

## 9. Pamoka baigta

:::hyperbolic
Dabar mokate naudoti pagrindinius įrankius brėžimui ir navigacijai Puankarė
diske.
:::
:::euclidean
Dabar mokate naudoti pagrindinius įrankius brėžimui Euklido plokštumoje.
:::
:::spherical
Dabar mokate naudoti pagrindinius įrankius brėžimui vienetinėje sferoje.
Naudokite **3D sukimas ir mastelis**, kad pasuktumėte sferą ir apžiūrėtumėte
užpakalinį pusrutulį.
:::

> ok
