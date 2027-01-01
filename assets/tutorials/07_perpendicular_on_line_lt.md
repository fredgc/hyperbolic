# 7. Statmuo per tašką tiesėje

Nubrėžkite geodezinę, statmeną tiesei `L` ir einančią per tašką `P` tiesėje
`L`. Baigus šią pamoką atrakinamas įrankis **Statmuo**.

## 1. Pradinė tiesė L ir taškas P

Pradedame su tiese `L` ir tašku `P`, esančiu tiesėje `L`. Spustelėkite
„Tęsti“.

> reset
> setup: point(name="P", x=0.0, y=0.0), point(name="A", x=0.35, y=0.0, hidden=true), line(name="L", p1="A", p2="P")
> ok

## 2. Nubrėžkite apskritimą su centru P

Pasirinkite įrankį **Apskritimas** ir nubrėžkite apskritimą su centru `P`.

> tool = circle
> add = circle(center="P")

## 3. Raskite apskritimo ir tiesės L sankirtą

Pasirinkite įrankį **Sankirta** ir raskite naujo apskritimo bei tiesės `L`
sankirtą, kad sukurtumėte du taškus (`x1` ir `x2`), vienodu atstumu nuo `P`.

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. Nubrėžkite statmeną tiesę

Pasirinkite įrankį **Vidurio statmuo** ir spustelėkite du naujus sankirtos
taškus (`x1` ir `x2`), kad nubrėžtumėte vidurio statmenį — jis eina per `P`
stačiu kampu į `L`.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. Pamoka baigta

Įrankis **Statmuo** dabar atrakintas įrankių juostos meniu **Brėžimas**.

> ok
