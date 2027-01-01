# 16. Somme des angles d'un triangle

Explorez le comportement de la somme des angles intérieurs d'un triangle en
géométrie hyperbolique ($< \pi$), euclidienne ($= \pi$) et sphérique
($> \pi$), ainsi que son évolution selon la taille du triangle.

## 1. Triangle de départ

Nous commençons avec le triangle `ABC`. Cliquez sur Continuer pour mesurer
ses angles intérieurs et comparer leur somme selon les géométries.

> reset
> setup: point(name="A", x=-0.35, y=-0.25), point(name="B", x=0.35, y=-0.25), point(name="C", x=0.0, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Mesurer l'angle en A

Sélectionnez l'outil **Angle** dans le menu Mesurer, puis cliquez sur `B`,
`A` et `C` pour mesurer l'angle intérieur au sommet `A`.

> tool = measureAngle
> add = angle(p1="B", vertex="A", p2="C")

## 3. Mesurer l'angle en B

Cliquez sur `A`, `B` et `C` pour mesurer l'angle intérieur au sommet `B`.

> add = angle(p1="A", vertex="B", p2="C")

## 4. Mesurer l'angle en C

Cliquez sur `A`, `C` et `B` pour mesurer l'angle intérieur au sommet `C`.

> add = angle(p1="A", vertex="C", p2="B")

## 5. Additionner les trois angles

Sélectionnez **Sommer les nombres** dans le menu Mesurer, cliquez sur les
trois angles (`α 1`, `α 2` et `α 3`) dans le panneau Paramètres, puis cliquez
sur **Terminé**. La somme `sum1` dépend de la géométrie utilisée :
strictement inférieure à $\pi \approx 3.142\text{ rad}$ ($180^\circ$) en
hyperbolique, égale à $\pi$ en euclidienne, et strictement supérieure à $\pi$
en sphérique.

> tool = sumNumbers
> add = sum(numbers="α 1,α 2,α 3")

## 6. Redimensionner le triangle

:::hyperbolic
Passez à **Sélectionner** et faites glisser le sommet `C` vers `(0.0, 0.85)`
près du bord pour agrandir le triangle. Observez `sum1` diminuer à mesure que
le triangle grandit : en géométrie hyperbolique, le défaut angulaire
$\pi - (\alpha + \beta + \gamma)$ est égal à l'aire hyperbolique du triangle.
:::
:::euclidean
Passez à **Sélectionner** et faites glisser le sommet `C` vers `(0.0, 0.85)`
pour agrandir le triangle. Remarquez que `sum1` reste constant à
$\pi \approx 3.142\text{ rad}$ ($180^\circ$), quelle que soit la taille du
triangle.
:::
:::spherical
Passez à **Sélectionner** et faites glisser le sommet `C` vers `(0.0, 0.85)`
pour agrandir le triangle. Observez `sum1` augmenter à mesure que le
triangle grandit : en géométrie sphérique, l'excès angulaire
$(\alpha + \beta + \gamma) - \pi$ est égal à l'aire du triangle sur la sphère
unité.
:::

> tool = select
> drag = C(x=0.0, y=0.85, tol=0.2)

## 7. Appliquer une transformation de Möbius

Passez à **Déplacement de Möbius** et faites glisser n'importe où sur le
disque pour translater le triangle dans l'espace hyperbolique. Même si la
forme et la taille euclidiennes du triangle changent à l'écran, observez que
`sum1` reste strictement constant car les transformations de Möbius sont des
isométries hyperboliques.

> tool = moveDisk
> move_disk

## 8. Tutoriel terminé

La somme des angles d'un triangle distingue les trois géométries :

- En géométrie **hyperbolique**, la somme est strictement inférieure à $\pi$
  radians ($180^\circ$) ; rétrécir le triangle la rapproche de $\pi$, et
  l'agrandir la pousse vers $0$.

- En géométrie **euclidienne**, la somme vaut toujours exactement $\pi$
  radians ($180^\circ$), quelle que soit la taille.

- En géométrie **sphérique**, la somme est strictement supérieure à $\pi$
  radians ($180^\circ$) ; agrandir le triangle augmente la somme des angles.

> ok
