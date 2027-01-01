# 5. Taškas tiesėje

Sukurkite tašką, privalantį būti esamoje tiesėje, sukirtę ją su antrąja
tiese.

## 1. Pradinė tiesė AB

Mūsų tikslas yra sukurti tašką tiesėje `AB` naudojant susikertančią pagalbinę
tiesę. Pradedame su tiese `AB`, einančia per taškus `A` ir `B`. Spustelėkite
„Tęsti“.

> reset
> setup: point(name="A", x=-0.4, y=0.0, color="red"), point(name="B", x=0.4, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="line")
> ok

## 2. Padėkite du taškus priešingose AB pusėse

Norėdami nubrėžti antrąją tiesę, kertančią `AB`, pasirinkite įrankį
**Taškas** ir padėkite du taškus priešingose `AB` pusėse: vieną viršuje
(`p1`), kitą apačioje (`p2`).

> tool = point
> add = point(x=0.0, y=0.35)
> add = point(x=0.0, y=-0.35)

## 3. Nubrėžkite antrąją tiesę

Pasirinkite įrankį **Tiesė** ir nubrėžkite tiesę (`L1`) per `p1` ir `p2`, kad
ji kirstų tiesę `AB`.

> tool = line
> add = line(p1="p1", p2="p2")

## 4. Raskite abiejų tiesių sankirtą

Pasirinkite įrankį **Sankirta** ir spustelėkite tiesę `AB` ir tiesę `L1`, kad
sukurtumėte jų sankirtos tašką (`x1`) tiesėje `AB`.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection of line AB and line L1.")
> output

## 5. Pamoka baigta

Tiesė `AB` ir naujas sankirtos taškas `x1` tiesėje `AB` yra paruošti. Jei
norite švaresnio brėžinio, galite paslėpti tarpinius taškus `p1`, `p2` ir
tiesę `L1` naudodami **Objektai** sąrašo mygtuką arba **Slėpti** (akies)
piktogramą įrankių juostoje. Spustelėkite **Baigti (palikti sceną)**, kad
užbaigtumėte pamoką.

> ok
