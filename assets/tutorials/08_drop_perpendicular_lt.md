# 8. Statmuo iš išorinio taško

Nubrėžkite geodezinę, statmeną tiesei `L` iš išorinio taško `P`. Baigus šią
pamoką taip pat atrakinamas įrankis **Statmuo**.

## 1. Pradinė tiesė L ir išorinis taškas P

Pradedame su tiese `L` ir išoriniu tašku `P` virš `L`. Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=-0.4, y=0.0, hidden=true), point(name="B", x=0.4, y=0.0, hidden=true), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35)
> ok

## 2. Nubrėžkite apskritimą, kertantį tiesę L

Pasirinkite įrankį **Apskritimas**, spustelėkite `P` kaip centrą ir
spustelėkite už tiesės `L`, kad apskritimas būtų **pakankamai didelis ir
kirstų tiesę `L` dviejuose taškuose**.

> tool = circle
> add = circle(center="P", intersects="L")

## 3. Raskite apskritimo ir tiesės L sankirtą

Pasirinkite įrankį **Sankirta** ir raskite naujo apskritimo bei tiesės `L`
sankirtą, kad pažymėtumėte du vienodu atstumu esančius taškus (`x1` ir `x2`).

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. Nubrėžkite statmeną tiesę

Pasirinkite įrankį **Vidurio statmuo** ir spustelėkite du naujus sankirtos
taškus (`x1` ir `x2`), kad nubrėžtumėte jų vidurio statmenį — jis eina per
`P` ir kerta `L` stačiu kampu.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. Pamoka baigta

Įrankis **Statmuo** dabar atrakintas įrankių juostos meniu **Brėžimas**.

> ok
