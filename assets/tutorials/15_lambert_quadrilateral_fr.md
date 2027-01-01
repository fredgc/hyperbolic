# 15. Quadrilatère de Lambert

Construisez un quadrilatère de Lambert (un quadrilatère ayant trois angles
droits) et mesurez son quatrième angle en degrés. Ce quatrième angle dépend
de la géométrie : strictement aigu ($< 90^\circ$) en hyperbolique,
exactement $90^\circ$ en euclidienne, et strictement obtus ($> 90^\circ$) en
sphérique.

## 1. Segment de base AB

Nous commençons avec le segment de base `AB`. Cliquez sur Continuer.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Élever les perpendiculaires en A et B

Sélectionnez l'outil **Perpendiculaire** et construisez les droites
perpendiculaires à `AB` en `A` (`L1`) et en `B` (`L2`). Elles forment les
deux premiers angles droits en `A` et en `B`.

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Placer un point sur la première perpendiculaire

Sélectionnez l'outil **Point sur un objet** et cliquez sur la perpendiculaire
`L1` légèrement au-dessus de `A` (près de `(-0.25, 0.0)`) pour placer un
point contraint `p1`.

> tool = pointOnLine
> add = point(on="L1")

## 4. Élever le troisième angle droit en p1

Sélectionnez l'outil **Perpendiculaire** et construisez la droite `L3`
perpendiculaire à `L1` passant par `p1`. Cela crée le troisième angle droit
du quadrilatère de Lambert.

> tool = perpendicular
> construct = perpendicular(line="L1", point="p1")

## 5. Marquer le quatrième sommet

Sélectionnez l'outil **Intersection** et intersectez `L3` avec `L2` pour
marquer le quatrième sommet `x1`. (En géométrie hyperbolique, si `p1` est
trop éloigné de `AB`, `L3` et `L2` deviennent ultraparallèles et ne se
coupent plus.)

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> output

## 6. Mesurer le quatrième angle en degrés

Sélectionnez l'outil **Angle** et cliquez sur `p1`, puis `x1`, puis `B` pour
mesurer le quatrième angle `α 1`. Cliquez ensuite sur le badge d'unité `rad`
à côté de `α 1` dans le panneau Paramètres pour passer en degrés (`°`).
Remarquez comment le quatrième angle dépend de la géométrie : strictement
inférieur à $90^\circ$ en hyperbolique, égal à $90^\circ$ en euclidienne (un
rectangle), et strictement supérieur à $90^\circ$ en sphérique.

> tool = measureAngle
> add = angle(p1="p1", vertex="x1", p2="B")
> unit = "α 1" -> deg
> output

## 7. Tutoriel terminé

Un quadrilatère ayant trois angles droits (un quadrilatère de Lambert)
révèle la géométrie de l'espace :

- En géométrie **hyperbolique**, aucun rectangle n'existe : le quatrième
  angle est toujours aigu ($< 90^\circ$).

- En géométrie **euclidienne**, le quatrième angle vaut toujours $90^\circ$
  (un rectangle).

- En géométrie **sphérique**, aucun rectangle n'existe : le quatrième angle
  est obtus ($> 90^\circ$) pour de petits quadrilatères.

Couper n'importe quel quadrilatère de Saccheri le long de la médiatrice de
sa base produit deux quadrilatères de Lambert isométriques.

> ok
