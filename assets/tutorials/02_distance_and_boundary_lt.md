# 2. Atstumas ir visatos kraštas

Patyrinėkite, kaip atstumas veikia šioje geometrijoje.

## 1. Pradiniai taškai

Pradedame su tašku `A` centre `(0, 0)` ir tašku `B` vietoje `(0.4, 0)`.
Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.4, y=0.0)
> ok

## 2. Išmatuokite atstumą

Pasirinkite įrankį **Atstumas** ir spustelėkite `A`, tada `B`, kad
išmatuotumėte atstumą `A-B` tarp jų.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. Pervadinkite A-B į R

Parametrų skydelyje pasirinkite `A-B` ir pervadinkite jį į `R` naudodami
pavadinimo lauką įrankių juostoje.

> rename = A-B -> R

## 4. Perkelkite tašką B

Perjunkite į **Žymėti** ir tempkite `B` link `(0.85, 0.0)`. Stebėkite, kaip
keičiasi `R`.

> tool = select
> drag = B(x=0.85, y=0.0, tol=0.2)

## 5. Sureguliuokite atstumo slankiklį

Parametrų skydelyje pasirinkite `R` ir nustatykite jo slankiklį į `2.0`.
Atkreipkite dėmesį, kaip taškai juda, kad jų atstumas atitiktų `R`.

> select = R
> slider = R(val=2.0, tol=0.2)

## 6. Padidinkite didžiausią ribą

Spustelėkite dešiniuoju pelės mygtuku arba du kartus bakstelėkite dešinįjį
slankiklio galą (arba spustelėkite dešiniuoju mygtuku `R` Parametrų
skydelyje) ir nustatykite **Max** bent į `15.0`. Tada pabandykite slinkti `R`
link naujos didžiausios reikšmės. (Sferoje `R` vis tiek sustos ties $\pi$.)

> limit = R(max >= 15.0)

## 7. Pamoka baigta

:::hyperbolic
Puankarė diske ribinis apskritimas yra be galo toli pagal hiperbolinį
atstumą, nors jo Euklido spindulys yra 1. Tačiau šioje simuliacijoje negalite
perkelti taško iki pat ribos – taškai ribojami šiek tiek vienetinio apskritimo
viduje, todėl didžiausias simuliuojamas atstumas yra apribotas.
:::
:::euclidean
Euklido geometrijoje ribos nėra. Atstumą galite didinti kiek norite, kiek
leidžia kompiuterio skaičiavimų tikslumas. Šioje simuliacijoje naudojame
slankiojo kablelio skaičius, kurie turi didžiausią reikšmę.
:::
:::spherical
Vienetinėje sferoje ribos nėra, tačiau yra didžiausias atstumas. Tolimiausia
vieta, į kurią `A` gali nutolti nuo `B`, yra antipodinis taškas, esantis
$\pi$ atstumu.
:::

> ok
