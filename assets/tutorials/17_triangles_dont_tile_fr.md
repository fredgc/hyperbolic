# 17. Les triangles pavent-ils le plan ?

Construisez un anneau de six triangles équilatéraux autour d'un sommet commun
pour voir s'ils ferment un tour complet de $360^\circ$ dans chaque géométrie,
et ce qui se passe lorsque vous les rétrécissez.

## 1. Centre A et point de rayon B de départ

Nous commençons avec un sommet central `A` à l'origine et un second sommet
`B` près de `(0.65, 0.0)`, reliés par le segment `AB`. Cliquez sur Continuer.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.65, y=0.0), line(name="", p1="A", p2="B", style="segment")
> ok

## 2. Construire le premier triangle équilatéral

Sélectionnez l'outil **△ équilatéral** dans le menu Construire et cliquez
sur `A`, puis sur `B` pour construire le premier triangle équilatéral
(`ABp1`).

> tool = equilateralTriangle
> construct = equilateral_triangle(p1="A", p2="B")

## 3. Construire cinq autres triangles autour de A

Continuez à utiliser l'outil **△ équilatéral** pour ajouter cinq autres
triangles équilatéraux autour du sommet commun `A`, chacun partageant une
arête avec le précédent :

1. Cliquez sur `A`, puis sur `p1` (crée `p2`).

2. Cliquez sur `A`, puis sur `p2` (crée `p3`).

3. Cliquez sur `A`, puis sur `p3` (crée `p4`).

4. Cliquez sur `A`, puis sur `p4` (crée `p5`).

5. Cliquez sur `A`, puis sur `p5` (crée `p6`).

Observez s'il y a un écart, un ajustement exact ou un chevauchement entre le
sixième triangle et le segment `AB` !

> construct = equilateral_triangle(p1="A", p2="p1")
> construct = equilateral_triangle(p1="A", p2="p2")
> construct = equilateral_triangle(p1="A", p2="p3")
> construct = equilateral_triangle(p1="A", p2="p4")
> construct = equilateral_triangle(p1="A", p2="p5")

## 4. Mesurer un angle au sommet en degrés

Sélectionnez l'outil **Angle** et cliquez sur `p1`, `A`, `p2` pour mesurer
l'angle au sommet `α 1` d'un triangle équilatéral. Cliquez ensuite sur le
badge d'unité `rad` à côté de `α 1` dans le panneau Paramètres pour
l'afficher en degrés (`°`). Remarquez comment `α 1` se compare à $60^\circ$
dans votre géométrie actuelle : inférieur à $60^\circ$ en hyperbolique, égal
à $60^\circ$ en euclidienne, et supérieur à $60^\circ$ en sphérique.

> tool = measureAngle
> add = angle(p1="p1", vertex="A", p2="p2")
> unit = "α 1" -> deg

## 5. Rétrécir les triangles

Passez à l'outil **Sélectionner** et faites glisser `B` plus près de `A`
(vers `(0.15, 0.0)`). Comme les six triangles dépendent de `AB`, ils
rétrécissent tous ensemble. Observez `α 1` se rapprocher de $60^\circ$ et
l'écart ou le chevauchement presque disparaître : dans les trois géométries,
les petits triangles se comportent presque comme des triangles euclidiens !

> tool = select
> drag = B(x=0.15, y=0.0, tol=0.12)

## 6. Tutoriel terminé

La possibilité de paver autour d'un sommet avec six triangles équilatéraux
dépend de la géométrie :

- En géométrie **hyperbolique**, chaque angle est strictement inférieur à
  $60^\circ$, donc six laissent un écart. Si vous les rendez assez grands pour
  atteindre $360^\circ / 7 \approx 51.43^\circ$, vous pouvez en placer **sept**
  autour d'un même sommet.

- En géométrie **euclidienne**, chaque angle vaut exactement $60^\circ$, donc
  six s'ajustent exactement autour d'un sommet ($6 \times 60^\circ =
  360^\circ$).

- En géométrie **sphérique**, chaque angle est strictement supérieur à
  $60^\circ$, donc six se chevauchent. Seul un nombre inférieur à six tient
  autour d'un sommet (formant le tétraèdre, l'octaèdre et l'icosaèdre).

> ok
