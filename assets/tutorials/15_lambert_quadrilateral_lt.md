# 15. Lamberto keturkampis

Nubrėžkite Lamberto keturkampį (keturkampį su trimis stačiais kampais) ir
išmatuokite jo ketvirtąjį kampą laipsniais. Ketvirtasis kampas priklauso nuo
geometrijos: griežtai smailus ($< 90^\circ$) hiperbolinėje, lygiai
$90^\circ$ Euklido ir griežtai bukas ($> 90^\circ$) sferinėje.

## 1. Pradinė pagrindo atkarpa AB

Pradedame su pagrindo atkarpa `AB`. Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Pastatykite statmenis taškuose A ir B

Pasirinkite įrankį **Statmuo** ir nubrėžkite tieses, statmenas `AB` taške
`A` (`L1`) ir taške `B` (`L2`). Tai sudaro pirmuosius du stačius kampus
taškuose `A` ir `B`.

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Padėkite tašką ant pirmojo statmens

Pasirinkite įrankį **Taškas ant objekto** ir spustelėkite ant statmens `L1`
šiek tiek virš `A` (netoli `(-0.25, 0.0)`), kad padėtumėte susietą tašką
`p1`.

> tool = pointOnLine
> add = point(on="L1")

## 4. Pastatykite trečiąjį statų kampą taške p1

Pasirinkite įrankį **Statmuo** ir nubrėžkite tiesę `L3`, statmeną `L1` ir
einančią per `p1`. Tai sukuria trečiąjį statų Lamberto keturkampio kampą.

> tool = perpendicular
> construct = perpendicular(line="L1", point="p1")

## 5. Pažymėkite ketvirtąją viršūnę

Pasirinkite įrankį **Sankirta** ir raskite `L3` su `L2` sankirtą, kad
pažymėtumėte ketvirtąją viršūnę `x1`. (Hiperbolinėje geometrijoje, jei `p1`
nutempiamas per toli nuo `AB`, `L3` ir `L2` tampa ultralygiagrečios ir
nebesusikerta.)

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> output

## 6. Išmatuokite ketvirtąjį kampą laipsniais

Pasirinkite įrankį **Kampas** ir spustelėkite `p1`, tada `x1`, tada `B`, kad
išmatuotumėte ketvirtąjį kampą `α 1`. Tada Parametrų skydelyje spustelėkite
vieneto žymę `rad` šalia `α 1`, kad perjungtumėte į laipsnius (`°`).
Atkreipkite dėmesį, kaip ketvirtasis kampas priklauso nuo geometrijos:
griežtai mažesnis nei $90^\circ$ hiperbolinėje, lygus $90^\circ$ Euklido
(stačiakampis) ir griežtai didesnis nei $90^\circ$ sferinėje.

> tool = measureAngle
> add = angle(p1="p1", vertex="x1", p2="B")
> unit = "α 1" -> deg
> output

## 7. Pamoka baigta

Keturkampis su trimis stačiais kampais (Lamberto keturkampis) atskleidžia
erdvės geometriją:

- **Hiperbolinėje** geometrijoje stačiakampių nėra — ketvirtasis kampas
  visada yra smailus ($< 90^\circ$).

- **Euklido** geometrijoje ketvirtasis kampas visada yra $90^\circ$
  (stačiakampis).

- **Sferinėje** geometrijoje stačiakampių nėra — mažiems keturkampiams
  ketvirtasis kampas yra bukas ($> 90^\circ$).

Padalijus bet kurį Sakerio keturkampį išilgai jo pagrindo vidurio statmens,
gaunami du kongruentūs Lamberto keturkampiai.

> ok
