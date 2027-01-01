# 12. Lygiagretės (Euklido penktasis postulatas)

Patyrinėkite Euklido lygiagrečiųjų postulatą visose trijose geometrijose:
nuleiskite statmenį tiesei `L`, pastatykite antrąjį statmenį `L2` per `P` ir
pasukite antrąją tiesę `PQ` per `P`.

## 1. Pradinė tiesė L ir išorinis taškas P

Pradedame su tiese `L` (per `A` ir `B`), išoriniu tašku `P` ir valdymo tašku
`Q`. Spustelėkite „Tęsti“.

> reset
> setup: point(name="A", x=-0.4, y=-0.2), point(name="B", x=0.4, y=-0.2), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35), point(name="Q", x=0.45, y=0.15)
> ok

## 2. Nuleiskite statmenį iš P į L

Pasirinkite įrankį **Statmuo** ir nubrėžkite tiesę `L1` per `P`, statmeną
`L`.

> tool = perpendicular
> construct = perpendicular(line="L", point="P")

## 3. Pastatykite statmenį tiesei L1 taške P

Vis dar naudodami įrankį **Statmuo**, nubrėžkite tiesę `L2`, statmeną `L1`
taške `P`. Palyginkite, kaip `L2` susijusi su `L`:

- **Euklido** geometrijoje `L2` yra vienintelė tiesė per `P`, lygiagreti `L`.

- **Hiperbolinėje** geometrijoje `L2` nekerta `L` (ji yra ultralygiagreti
  `L`).

- **Sferinėje** geometrijoje `L2` vis tiek kerta `L` dviejuose antipodiniuose
  taškuose (atitolinkite arba pasukite sferą, kad juos pamatytumėte).

> tool = perpendicular
> construct = perpendicular(line="L1", point="P")
> output

## 4. Nubrėžkite pasvirusią tiesę per P

Pasirinkite įrankį **Tiesė** ir nubrėžkite tiesę `PQ` per `P` ir `Q`.

> tool = line
> add = line(p1="P", p2="Q")
> output

## 5. Pasukite PQ tempdami Q

Perjunkite į įrankį **Žymėti** ir tempkite `Q` link `(0.45, 0.3)` (arčiau
`L2`), kad pakeistumėte kampą tarp `PQ` ir `L2`. Stebėkite, ar `PQ` kerta
`L`:

- **Euklido** geometrijoje `PQ` kerta `L` esant kiekvienam kampui, išskyrus
  tiksliai sutampantį su `L2`.

- **Hiperbolinėje** geometrijoje `PQ` nustoja kirsti `L` visame kampų
  intervale aplink `L2` — be galo daug tiesių per `P` nekerta `L`.

- **Sferinėje** geometrijoje kiekvienas didysis apskritimas per `P` kerta `L`,
  todėl lygiagrečių tiesių nėra.

> tool = select
> drag = Q(x=0.45, y=0.3, tol=0.15)

## 6. Pamoka baigta

Tiesių per `P`, lygiagrečių `L`, skaičius skiria tris geometrijas:

- **Euklido:** Lygiai **viena** lygiagreti (`L2`).

- **Hiperbolinė:** **Be galo daug** lygiagrečių kampiniame sektoriuje aplink
  `L2` (ribojamame dviejų ribinių lygiagrečių).

- **Sferinė:** **Nulis** lygiagrečių — kiekviena skirtingų didžiųjų
  apskritimų pora susikerta.

> ok
