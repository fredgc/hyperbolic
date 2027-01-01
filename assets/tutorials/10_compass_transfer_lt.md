# 10. Atkarpos kopijavimas (skriestuvo perkėlimas)

Perkelkite atstumą `d(A, B)` į naują centro tašką `P`. Baigus šią pamoką
atrakinamas įrankis **Skriestuvas**.

## 1. Pradinė atkarpa AB ir tikslo taškas P

Pradedame su atkarpa `AB` ir tikslo centro tašku `P`. Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=-0.4, y=0.2), point(name="B", x=-0.1, y=0.2), line(name="AB", p1="A", p2="B", style="segment"), point(name="P", x=0.25, y=-0.2)
> ok

## 2. Išmatuokite atstumą AB

Pasirinkite įrankį **Atstumas** ir spustelėkite `A`, tada `B`, kad
išmatuotumėte `d(A, B)`.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. Nubrėžkite apskritimą su centru P ir spinduliu AB

Pasirinkite įrankį **Apskritimas (spindulys)**, spustelėkite centrą `P` ir
pasirinkite ką tik sukurtą atstumo matavimą `A-B`.

> tool = circleRadius
> add = circle(center="P", radius="A-B")

## 4. Padėkite tašką ant apskritimo

Pasirinkite įrankį **Taškas ant objekto** ir spustelėkite bet kur ant
apskritimo `C1`, kad padėtumėte susietą tašką `p1` atstumu `d(A, B)` nuo `P`.

> tool = pointOnLine
> add = point(on="C1")
> output

## 5. Nubrėžkite nukopijuotą atkarpą

Pasirinkite įrankį **Atkarpa** ir sujunkite `P` su `p1`, kad užbaigtumėte
nukopijuotą atkarpą, kurios ilgis `d(A, B)`.

> tool = segment
> add = segment(p1="P", p2="p1")
> output

## 6. Pamoka baigta

Įrankis **Skriestuvas** dabar atrakintas įrankių juostos meniu **Brėžimas**.
Galite tempti `p1` palei apskritimą `C1`, o atkarpos ilgis išliks lygus
`d(A, B)`.

> ok
