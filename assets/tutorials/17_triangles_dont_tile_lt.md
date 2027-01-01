# 17. Ar trikampiai iškloja plokštumą?

Sudarykite šešių lygiakraščių trikampių žiedą aplink bendrą viršūnę, kad
pamatytumėte, ar jie uždaro pilną $360^\circ$ kampą kiekvienoje
geometrijoje — ir kas nutinka juos sumažinus.

## 1. Pradinis centras A ir spindulio taškas B

Pradedame su centro viršūne `A` koordinačių pradžioje ir antrąja viršūne `B`
netoli `(0.65, 0.0)`, sujungtomis atkarpa `AB`. Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.65, y=0.0), line(name="", p1="A", p2="B", style="segment")
> ok

## 2. Nubrėžkite pirmąjį lygiakraštį trikampį

Meniu **Brėžimas** pasirinkite įrankį **Lygiakraštis △** ir spustelėkite
`A`, tada `B`, kad nubrėžtumėte pirmąjį lygiakraštį trikampį (`ABp1`).

> tool = equilateralTriangle
> construct = equilateral_triangle(p1="A", p2="B")

## 3. Sudėkite dar penkis trikampius aplink A

Toliau naudodami įrankį **Lygiakraštis △** prijunkite dar penkis
lygiakraščius trikampius aplink bendrą viršūnę `A`, kiekvieną sujungdami su
ankstesnio trikampio kraštine:

1. Spustelėkite `A`, tada `p1` (sukuria `p2`).

2. Spustelėkite `A`, tada `p2` (sukuria `p3`).

3. Spustelėkite `A`, tada `p3` (sukuria `p4`).

4. Spustelėkite `A`, tada `p4` (sukuria `p5`).

5. Spustelėkite `A`, tada `p5` (sukuria `p6`).

Atkreipkite dėmesį, ar tarp šeštojo trikampio ir atkarpos `AB` lieka tarpas,
tikslus sutapimas, ar persidengimas!

> construct = equilateral_triangle(p1="A", p2="p1")
> construct = equilateral_triangle(p1="A", p2="p2")
> construct = equilateral_triangle(p1="A", p2="p3")
> construct = equilateral_triangle(p1="A", p2="p4")
> construct = equilateral_triangle(p1="A", p2="p5")

## 4. Išmatuokite vieną viršūnės kampą laipsniais

Pasirinkite įrankį **Kampas** ir spustelėkite `p1`, `A`, `p2`, kad
išmatuotumėte vieno lygiakraščio trikampio viršūnės kampą `α 1`. Tada
Parametrų skydelyje spustelėkite vieneto žymę `rad` šalia `α 1`, kad
matytumėte jį laipsniais (`°`). Atkreipkite dėmesį, kaip `α 1` atrodo
palyginti su $60^\circ$ jūsų dabartinėje geometrijoje: mažesnis nei
$60^\circ$ hiperbolinėje, lygus $60^\circ$ Euklido ir didesnis nei
$60^\circ$ sferinėje.

> tool = measureAngle
> add = angle(p1="p1", vertex="A", p2="p2")
> unit = "α 1" -> deg

## 5. Sumažinkite trikampius

Perjunkite į įrankį **Žymėti** ir tempkite `B` arčiau `A` (netoli
`(0.15, 0.0)`). Kadangi visi šeši trikampiai priklauso nuo `AB`, jie visi
mažėja kartu. Stebėkite, kaip `α 1` artėja prie $60^\circ$, o tarpas arba
persidengimas beveik išnyksta — visose trijose geometrijose maži trikampiai
elgiasi beveik kaip euklidiniai!

> tool = select
> drag = B(x=0.15, y=0.0, tol=0.12)

## 6. Pamoka baigta

Ar šeši lygiakraščiai trikampiai iškloja vietą aplink viršūnę, priklauso nuo
geometrijos:

- **Hiperbolinėje** geometrijoje kiekvienas kampas yra griežtai mažesnis nei
  $60^\circ$, todėl šeši palieka tarpą. Jei padarysite juos pakankamai
  didelius, kad pasiektų $360^\circ / 7 \approx 51.43^\circ$, aplink vieną
  viršūnę galėsite sutalpinti **septynis**.

- **Euklido** geometrijoje kiekvienas kampas yra lygiai $60^\circ$, todėl
  šeši tiksliai iškloja vietą aplink viršūnę ($6 \times 60^\circ =
  360^\circ$).

- **Sferinėje** geometrijoje kiekvienas kampas yra griežtai didesnis nei
  $60^\circ$, todėl šeši persidengia. Aplink viršūnę telpa tik mažiau nei
  šeši (sudarydami tetraedrą, oktaedrą ir ikosaedrą).

> ok
