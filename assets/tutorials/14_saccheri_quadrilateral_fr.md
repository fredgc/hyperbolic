# 14. Quadrilatère de Saccheri

Construisez un quadrilatère de Saccheri avec deux angles droits à la base et
deux côtés égaux, mesurez les deux angles au sommet en degrés et faites leur
somme. Les angles au sommet dépendent de la géométrie utilisée : strictement
inférieurs à $90^\circ$ (somme $< 180^\circ$) en hyperbolique, égaux à
$90^\circ$ (somme $= 180^\circ$) en euclidienne, et strictement supérieurs à
$90^\circ$ (somme $> 180^\circ$) en sphérique.

## 1. Segment de base AB

Nous commençons avec le segment de base `AB`. Cliquez sur Continuer.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Élever les perpendiculaires en A et B

Sélectionnez l'outil **Perpendiculaire** et construisez les droites
perpendiculaires à `AB` en `A` (`L1`) et en `B` (`L2`).

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Placer un point au sommet sur la première perpendiculaire

Sélectionnez l'outil **Point sur un objet** et cliquez sur la perpendiculaire
`L1` au-dessus de `A` pour placer un point contraint `p1`.

> tool = pointOnLine
> add = point(on="L1")

## 4. Mesurer la longueur du côté de A à p1

Sélectionnez l'outil **Distance** et cliquez sur `A` puis sur `p1` pour
mesurer la longueur du côté `A-p1 = d(A, p1)`.

> tool = measureDistance
> add = distance(p1="A", p2="p1")

## 5. Reporter la longueur du côté en B

Sélectionnez l'outil **Cercle (Rayon)**, cliquez sur `B`, et sélectionnez
`A-p1` dans le panneau Paramètres pour tracer le cercle `C1` de rayon
`d(A, p1)`.

> tool = circleRadius
> add = circle(center="B", radius="A-p1")

## 6. Marquer le second point au sommet

Sélectionnez l'outil **Intersection** et intersectez le cercle `C1` avec la
perpendiculaire `L2` pour marquer les deux points d'intersection (`x1` et
`x2`) à égale distance de `B`. À l'étape suivante, vous utiliserez celui
situé **au-dessus** de `AB` (du même côté que `p1`).

> tool = intersection
> construct = intersection(obj1="C1", obj2="L2")

## 7. Relier le segment du sommet

Sélectionnez l'outil **Segment** et reliez `p1` au point d'intersection (`x1`
ou `x2`) situé du même côté de `AB` que `p1` pour former le sommet du
quadrilatère de Saccheri.

> tool = segment
> add = segment(p1="p1", p2="x1|x2")
> output

## 8. Mesurer les deux angles au sommet en degrés

Sélectionnez l'outil **Angle** pour mesurer les deux angles au sommet :

1. Cliquez sur `A`, puis `p1`, puis le second point au sommet (`x1` ou `x2`)
   pour mesurer `α 1`.

2. Cliquez sur `p1`, puis ce même point au sommet (`x1` ou `x2`), puis `B`
   pour mesurer `α 2`.

Cliquez ensuite sur le badge d'unité `rad` à côté de `α 1` et `α 2` dans le
panneau Paramètres pour afficher les deux en degrés (`°`). Remarquez que les
deux angles au sommet sont égaux.

> tool = measureAngle
> add = angle(p1="A", vertex="p1", p2="x1|x2")
> add = angle(p1="p1", vertex="x1|x2", p2="B")
> unit = "α 1" -> deg
> unit = "α 2" -> deg

## 9. Additionner les angles au sommet

Sélectionnez **Sommer les nombres** dans le menu Mesurer, cliquez sur `α 1`
et `α 2` dans le panneau Paramètres, puis cliquez sur **Terminé**. Comme les
deux angles au sommet sont en degrés, `sum1` est affiché en degrés. La valeur
de `sum1` dépend de la géométrie utilisée :

- En géométrie **hyperbolique**, `sum1` est strictement inférieur à
  $180^\circ$.

- En géométrie **euclidienne**, `sum1` est égal à $180^\circ$.

- En géométrie **sphérique**, `sum1` est strictement supérieur à $180^\circ$.

> tool = sumNumbers
> add = sum(numbers="α 1,α 2")
> output

## 10. Tutoriel terminé

Vous avez construit un quadrilatère de Saccheri et mesuré ses angles au
sommet égaux en degrés. Essayez de faire glisser `p1` le long de `L1` et
observez la mise à jour de `α 1`, `α 2` et `sum1` : en géométrie hyperbolique
les angles au sommet restent aigus ($< 90^\circ$, somme $< 180^\circ$), en
géométrie euclidienne ils restent droits ($= 90^\circ$, somme $= 180^\circ$),
et en géométrie sphérique ils sont obtus ($> 90^\circ$, somme $> 180^\circ$)
pour de petits côtés.

> ok
