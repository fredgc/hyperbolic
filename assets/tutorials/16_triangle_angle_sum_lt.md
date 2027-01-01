# 16. Trikampio kampų suma

Patyrinėkite, kaip elgiasi trikampio vidinių kampų suma hiperbolinėje
($< \pi$), Euklido ($= \pi$) ir sferinėje ($> \pi$) geometrijoje bei kaip
ji keičiasi keičiant trikampio dydį.

## 1. Pradinis trikampis

Pradedame su trikampiu `ABC`. Spustelėkite „Tęsti“, kad išmatuotumėte jo
vidinius kampus ir palygintumėte jų sumą skirtingose geometrijose.

> reset
> setup: point(name="A", x=-0.35, y=-0.25), point(name="B", x=0.35, y=-0.25), point(name="C", x=0.0, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Išmatuokite kampą taške A

Meniu **Matavimas** pasirinkite įrankį **Kampas**, tada spustelėkite `B`,
`A` ir `C`, kad išmatuotumėte vidinį kampą ties viršūne `A`.

> tool = measureAngle
> add = angle(p1="B", vertex="A", p2="C")

## 3. Išmatuokite kampą taške B

Spustelėkite `A`, `B` ir `C`, kad išmatuotumėte vidinį kampą ties viršūne
`B`.

> add = angle(p1="A", vertex="B", p2="C")

## 4. Išmatuokite kampą taške C

Spustelėkite `A`, `C` ir `B`, kad išmatuotumėte vidinį kampą ties viršūne
`C`.

> add = angle(p1="A", vertex="C", p2="B")

## 5. Sudėkite tris kampus

Meniu **Matavimas** pasirinkite **Skaičių suma**, Parametrų skydelyje
spustelėkite visus tris kampus (`α 1`, `α 2` ir `α 3`) ir spustelėkite
**Atlikta**. Suma `sum1` priklauso nuo naudojamos geometrijos: griežtai
mažesnė nei $\pi \approx 3.142\text{ rad}$ ($180^\circ$) hiperbolinėje,
lygi $\pi$ Euklido ir griežtai didesnė nei $\pi$ sferinėje.

> tool = sumNumbers
> add = sum(numbers="α 1,α 2,α 3")

## 6. Pakeiskite trikampio dydį

:::hyperbolic
Perjunkite į **Žymėti** ir tempkite viršūnę `C` link `(0.0, 0.85)` arti
ribos, kad padidintumėte trikampį. Stebėkite, kaip `sum1` mažėja trikampiui
augant — hiperbolinėje geometrijoje kampo defektas
$\pi - (\alpha + \beta + \gamma)$ yra lygus hiperboliniam trikampio plotui.
:::
:::euclidean
Perjunkite į **Žymėti** ir tempkite viršūnę `C` link `(0.0, 0.85)`, kad
padidintumėte trikampį. Atkreipkite dėmesį, kad `sum1` išlieka pastovi ties
$\pi \approx 3.142\text{ rad}$ ($180^\circ$), nesvarbu, koks didelis ar
mažas trikampis.
:::
:::spherical
Perjunkite į **Žymėti** ir tempkite viršūnę `C` link `(0.0, 0.85)`, kad
padidintumėte trikampį. Stebėkite, kaip `sum1` didėja trikampiui augant —
sferinėje geometrijoje kampo perteklius $(\alpha + \beta + \gamma) - \pi$
yra lygus trikampio plotui vienetinėje sferoje.
:::

> tool = select
> drag = C(x=0.0, y=0.85, tol=0.2)

## 7. Pritaikykite Mėbijaus transformaciją

Perjunkite į **Mėbijaus poslinkis** ir tempkite bet kur diske, kad
paslinktumėte trikampį hiperbolinėje erdvėje. Nors trikampio Euklido forma
ir dydis ekrane keičiasi, stebėkite, kaip `sum1` išlieka visiškai pastovi,
nes Mėbijaus transformacijos yra hiperbolinės izometrijos.

> tool = moveDisk
> move_disk

## 8. Pamoka baigta

Trikampio kampų suma skiria tris geometrijas:

- **Hiperbolinėje** geometrijoje suma yra griežtai mažesnė nei $\pi$ radianų
  ($180^\circ$); mažinant trikampį ji artėja prie $\pi$, o didinant — prie
  $0$.

- **Euklido** geometrijoje suma visada yra lygiai $\pi$ radianų ($180^\circ$),
  nepriklausomai nuo dydžio.

- **Sferinėje** geometrijoje suma yra griežtai didesnė nei $\pi$ radianų
  ($180^\circ$); didinant trikampį kampų suma didėja.

> ok
