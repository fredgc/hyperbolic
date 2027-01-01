# 2. Distance et bord de l'univers

Explorez le fonctionnement de la distance dans cette géométrie.

## 1. Points de départ

Nous commençons avec le point `A` au centre `(0, 0)` et le point `B` en
`(0.4, 0)`. Cliquez sur Continuer.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.4, y=0.0)
> ok

## 2. Mesurer la distance

Sélectionnez l'outil **Distance** et cliquez sur `A` puis sur `B` pour
mesurer la distance `A-B` qui les sépare.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. Renommer A-B en R

Sélectionnez `A-B` dans le panneau Paramètres et renommez-le `R` à l'aide du
champ de nom dans la barre d'outils.

> rename = A-B -> R

## 4. Déplacer le point B

Passez à **Sélectionner** et faites glisser `B` vers `(0.85, 0.0)`. Observez
l'évolution de `R`.

> tool = select
> drag = B(x=0.85, y=0.0, tol=0.2)

## 5. Ajuster le curseur de distance

Sélectionnez `R` dans le panneau Paramètres et réglez son curseur sur `2.0`.
Remarquez comment les points se déplacent pour que leur distance corresponde
à `R`.

> select = R
> slider = R(val=2.0, tol=0.2)

## 6. Augmenter la limite maximale

Faites un clic droit ou un double tap sur l'extrémité droite du curseur (ou
un clic droit sur `R` dans le panneau Paramètres) et réglez **Max** sur au
moins `15.0`. Essayez ensuite de faire glisser `R` vers le nouveau maximum.
(Sur la sphère, `R` restera plafonné à $\pi$.)

> limit = R(max >= 15.0)

## 7. Tutoriel terminé

:::hyperbolic
Dans le disque de Poincaré, le cercle bord se trouve à une distance
hyperbolique infinie, bien que son rayon euclidien soit égal à 1. Dans cette
simulation, cependant, vous ne pouvez pas déplacer un point tout à fait
jusqu'au bord : les points sont contraints légèrement à l'intérieur du cercle
unité, ce qui plafonne la distance maximale simulée.
:::
:::euclidean
En géométrie euclidienne, il n'y a pas de bord. Vous pouvez rendre la
distance aussi grande que vous le souhaitez dans les limites numériques de
l'ordinateur. Dans cette simulation, nous utilisons des nombres à virgule
flottante qui ont une valeur maximale.
:::
:::spherical
Sur la sphère unité, il n'y a pas de bord, mais il existe une distance
maximale. Le point le plus éloigné de A est son point antipodal, situé à une
distance de $\pi$.
:::

> ok
