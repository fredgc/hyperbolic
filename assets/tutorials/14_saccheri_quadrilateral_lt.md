# 14. Sakerio keturkampis

Nubrėžkite Sakerio keturkampį su stačiais pagrindo kampais ir lygiomis
šoninėmis kraštinėmis, išmatuokite abu viršūnės kampus laipsniais ir juos
sudėkite. Viršūnės kampai priklauso nuo naudojamos geometrijos: griežtai
mažesni nei $90^\circ$ (suma $< 180^\circ$) hiperbolinėje, lygūs
$90^\circ$ (suma $= 180^\circ$) Euklido ir griežtai didesni nei $90^\circ$
(suma $> 180^\circ$) sferinėje.

## 1. Pradinė pagrindo atkarpa AB

Pradedame su pagrindo atkarpa `AB`. Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Pastatykite statmenis taškuose A ir B

Pasirinkite įrankį **Statmuo** ir nubrėžkite tieses, statmenas `AB` taške
`A` (`L1`) ir taške `B` (`L2`).

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Padėkite viršūnės tašką ant pirmojo statmens

Pasirinkite įrankį **Taškas ant objekto** ir spustelėkite ant statmens `L1`
virš `A`, kad padėtumėte susietą tašką `p1`.

> tool = pointOnLine
> add = point(on="L1")

## 4. Išmatuokite šoninės kraštinės ilgį nuo A iki p1

Pasirinkite įrankį **Atstumas** ir spustelėkite `A`, tada `p1`, kad
išmatuotumėte kraštinės ilgį `A-p1 = d(A, p1)`.

> tool = measureDistance
> add = distance(p1="A", p2="p1")

## 5. Perkelkite kraštinės ilgį į B

Pasirinkite įrankį **Apskritimas (spindulys)**, spustelėkite `B` ir
Parametrų skydelyje pasirinkite `A-p1`, kad nubrėžtumėte apskritimą `C1` su
spinduliu `d(A, p1)`.

> tool = circleRadius
> add = circle(center="B", radius="A-p1")

## 6. Pažymėkite antrąjį viršūnės tašką

Pasirinkite įrankį **Sankirta** ir raskite apskritimo `C1` su statmeniu `L2`
sankirtą, kad pažymėtumėte du sankirtos taškus (`x1` ir `x2`) vienodu
atstumu nuo `B`. Kitame žingsnyje naudosite tą, kuris yra **virš** `AB`
(toje pačioje pusėje kaip `p1`).

> tool = intersection
> construct = intersection(obj1="C1", obj2="L2")

## 7. Sujunkite viršutinę atkarpą

Pasirinkite įrankį **Atkarpa** ir sujunkite `p1` su sankirtos tašku (`x1`
arba `x2`) toje pačioje `AB` pusėje kaip `p1`, kad sudarytumėte Sakerio
keturkampio viršų.

> tool = segment
> add = segment(p1="p1", p2="x1|x2")
> output

## 8. Išmatuokite abu viršūnės kampus laipsniais

Pasirinkite įrankį **Kampas**, kad išmatuotumėte abu viršūnės kampus:

1. Spustelėkite `A`, tada `p1`, tada antrąjį viršūnės tašką (`x1` arba
   `x2`), kad išmatuotumėte `α 1`.

2. Spustelėkite `p1`, tada tą patį viršūnės tašką (`x1` arba `x2`), tada
   `B`, kad išmatuotumėte `α 2`.

Tada Parametrų skydelyje spustelėkite vieneto žymę `rad` šalia `α 1` ir
`α 2`, kad abu būtų rodomi laipsniais (`°`). Atkreipkite dėmesį, kad abu
viršūnės kampai yra lygūs.

> tool = measureAngle
> add = angle(p1="A", vertex="p1", p2="x1|x2")
> add = angle(p1="p1", vertex="x1|x2", p2="B")
> unit = "α 1" -> deg
> unit = "α 2" -> deg

## 9. Sudėkite viršūnės kampus

Meniu **Matavimas** pasirinkite **Skaičių suma**, Parametrų skydelyje
spustelėkite abu `α 1` ir `α 2`, ir spustelėkite **Atlikta**. Kadangi abu
viršūnės kampai yra laipsniais, `sum1` rodoma laipsniais. `sum1` reikšmė
priklauso nuo naudojamos geometrijos:

- **Hiperbolinėje** geometrijoje `sum1` yra griežtai mažesnė nei $180^\circ$.

- **Euklido** geometrijoje `sum1` yra lygi $180^\circ$.

- **Sferinėje** geometrijoje `sum1` yra griežtai didesnė nei $180^\circ$.

> tool = sumNumbers
> add = sum(numbers="α 1,α 2")
> output

## 10. Pamoka baigta

Nubrėžėte Sakerio keturkampį ir išmatavote jo lygius viršūnės kampus
laipsniais. Pabandykite tempti `p1` išilgai `L1` ir stebėkite, kaip
atsinaujina `α 1`, `α 2` ir `sum1`: hiperbolinėje geometrijoje viršūnės
kampai išlieka smailūs ($< 90^\circ$, suma $< 180^\circ$), Euklido
geometrijoje jie išlieka statūs ($= 90^\circ$, suma $= 180^\circ$), o
sferinėje geometrijoje esant mažoms kraštinėms jie yra buki ($> 90^\circ$,
suma $> 180^\circ$).

> ok
