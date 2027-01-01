# 3. Transformacijos, slinkimas ir mastelis

:::hyperbolic
Palyginkite hiperbolinius Mėbijaus poslinkius (izometrijas, išsaugančias
ilgius ir kampus) su Euklido slinkimu ir mastelio keitimu.
:::
:::euclidean
Patyrinėkite slinkimą ir mastelio keitimą Euklido plokštumoje bei palyginkite
kampų matavimus skirtingose geometrijose.
:::
:::spherical
Palyginkite 3D sferos sukimą (izometrijas, išsaugančias ilgius ir kampus) su
mastelio keitimu vienetinėje sferoje.
:::

## 1. Trikampis

Pradedame su trikampiu `ABC`, sudarytu iš trijų geodezinių atkarpų.
Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.55, y=0.0), point(name="C", x=0.25, y=0.45), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Išmatuokite vidinį kampą

Pasirinkite įrankį **Kampas** ir spustelėkite `A`, tada `B`, tada `C`, kad
išmatuotumėte kampą `ABC`. Atkreipkite dėmesį, kad tas pats trikampis
skirtingose geometrijose duoda **skirtingus kampų dydžius**: didžiausią
sferinėje, vidutinį Euklido ir mažiausią hiperbolinėje.

> tool = measureAngle
> add = angle(p1="A", vertex="B", p2="C")

## 3. Centruokite viršūnę B su Mėbijaus poslinkiu

Perjunkite į **Mėbijaus poslinkis** ir tempkite `B` link disko centro.
Atkreipkite dėmesį, kad kampo dydis **nesikeičia** pritaikius Mėbijaus
transformaciją – ji tik pakeičia trikampio vaizdą Puankarė diske, nes Mėbijaus
transformacijos yra hiperbolinės izometrijos.

> tool = moveDisk
> move_disk(target="B", tol=0.2)

## 4. Priartinkite naudodami slinkimą ir mastelį

:::hyperbolic
Perjunkite į **Slinkimas ir mastelis** ir priartinkite bent iki `2.0x`. Iš
arti mažos hiperbolinės sritys atrodo beveik euklidinės, o didesniu mastu
(atitolus) trikampio kraštinės matomai išlenktos.
:::
:::euclidean
Perjunkite į **Slinkimas ir mastelis** ir priartinkite bent iki `2.0x`.
Euklido geometrijoje tiesės išlieka tiesios esant bet kokiam masteliui.
:::
:::spherical
Perjunkite į **3D sukimas ir mastelis** ir priartinkite bent iki `2.0x`. Iš
arti mažos sferinės sritys atrodo beveik plokščios, o atitolus arba pasukus
didžiųjų apskritimų kraštinės išlinksta į išorę. Sukant sferą išsaugomi visi
atstumai ir kampai.
:::

> tool = panZoom
> zoom >= 2.0

## 5. Atstatykite rodinį

Įrankių juostoje atidarykite meniu **Naršymas** ir pasirinkite **Atstatyti
rodinį** (arba paspauskite **Home**), kad grįžtumėte į numatytąjį mastelį ir
centrą.

> reset_view

## 6. Pamoka baigta

:::hyperbolic
Palyginote Mėbijaus poslinkius (hiperbolines izometrijas, išsaugančias kampus
ir ilgius, tačiau keičiančias vaizdą ekrane) su Euklido slinkimu ir masteliu.
Spustelėkite **Baigti**, kad užbaigtumėte pamoką.
:::
:::euclidean
Patyrinėjote slinkimą, mastelio keitimą ir kampų matavimą Euklido
plokštumoje. Pabandykite perjungti geometrijas per **Meniu -> Geometrija**,
kad palygintumėte tą patį trikampį! Spustelėkite **Baigti**, kad užbaigtumėte
pamoką.
:::
:::spherical
Patyrinėjote 3D sukimą, mastelio keitimą ir kampų matavimą vienetinėje
sferoje. Kaip ir Mėbijaus poslinkis hiperbolinėje geometrijoje, sferos sukimas
išsaugo visus ilgius ir kampus. Spustelėkite **Baigti**, kad užbaigtumėte
pamoką.
:::

> ok
