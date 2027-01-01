# 13. Perpendiculaire commune de deux ultraparallèles

:::euclidean
Ce tutoriel fonctionne uniquement en géométrie hyperbolique (les droites
euclidiennes ne sont jamais ultraparallèles).
:::
:::spherical
Ce tutoriel fonctionne uniquement en géométrie hyperbolique (deux grands
cercles distincts se coupent toujours).
:::
:::hyperbolic
Construisez l'unique géodésique orthogonale à deux droites hyperboliques
ultraparallèles arbitraires (non symétriques) à l'aide de la construction
générale à la règle et au compas de Hilbert.

## 1. Deux droites ultraparallèles asymétriques

Nous commençons avec deux droites ultraparallèles : `L1` (passant par `A` et
`B`) et `L2` (passant par `P` et `Q`). Remarquez que `A` est plus proche de
`L2` que ne l'est `B`, de sorte que les deux droites ne sont pas
symétriques. Cliquez sur Continuer.

> reset
> setup: point(name="A", x=-0.45, y=0.25), point(name="B", x=0.45, y=0.45), line(name="L1", p1="A", p2="B"), point(name="P", x=-0.5, y=0.0, hidden=true), point(name="Q", x=0.5, y=0.0, hidden=true), line(name="L2", p1="P", p2="Q")
> ok

## 2. Abaisser les perpendiculaires de A et B à L2

Sélectionnez l'outil **Perpendiculaire** et abaissez les perpendiculaires de
`A` (`L3`) et de `B` (`L4`) sur `L2`.

> tool = perpendicular
> construct = perpendicular(line="L2", point="A")
> construct = perpendicular(line="L2", point="B")

## 3. Marquer les pieds des perpendiculaires

Sélectionnez l'outil **Intersection** et intersectez `L3` avec `L2` (pied
`x1`) et `L4` avec `L2` (pied `x2`).

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> construct = intersection(obj1="L4", obj2="L2")

## 4. Mesurer la distance de A à x1

Sélectionnez l'outil **Distance** et cliquez sur `A`, puis sur `x1` pour
mesurer `A-x1 = d(A, x1)`.

> tool = measureDistance
> add = distance(p1="A", p2="x1")

## 5. Reporter la distance A-x1 sur L4

Sélectionnez **Cercle (Rayon)**, cliquez sur `x2`, et choisissez `A-x1` pour
tracer le cercle `C1` de rayon `d(A, x1)`.

> tool = circleRadius
> add = circle(center="x2", radius="A-x1")

## 6. Marquer le point C à égale hauteur sur L4

Sélectionnez l'outil **Intersection** et intersectez `C1` avec `L4` pour
marquer `x3` et `x4`. Le point situé du même côté de `L2` que `B` est à la
même distance de `L2` que `A`.

> tool = intersection
> construct = intersection(obj1="C1", obj2="L4")

## 7. Masquer C1 et l'intersection inutilisée (Optionnel)

Vous n'avez plus besoin du cercle `C1` ni de l'intersection inférieure sur
`L4` (celle située du côté opposé à `B` par rapport à `L2`). Vous pouvez les
masquer via la liste **Objets** (icône œil), cliquer sur **Le faire pour
moi** pour les masquer, ou cliquer sur **Continuer** pour les laisser
visibles.

> optional_hide = C1, other_side(x3|x4, L2, B)

## 8. Tracer le cercle de référence en A

Pour translater `L1` le long de `L2` de `x1` vers `x2`, sélectionnez l'outil
**Cercle** et tracez le cercle `C2` centré en `A` passant par `x1`.

> tool = circle
> add = circle(center="A", point="x1")

## 9. Intersecter C2 avec L1

Sélectionnez l'outil **Intersection** et intersectez `C2` avec `L1` pour
marquer `x5` et `x6`.

> tool = intersection
> construct = intersection(obj1="C2", obj2="L1")

## 10. Tracer le premier triangle de référence

Pour copier l'angle entre `L3` et `L1` vers `x4` sur `L4`, nous allons
construire un triangle isométrique par **CCC** (côté-côté-côté) : reporter
les trois longueurs de côtés garantit que les angles correspondent aussi.

Les points `A`, `x1` et `x5` ont déjà deux côtés sur `L3` et `L1`.
Sélectionnez l'outil **Segment** et reliez `x1` à `x5` pour fermer le
triangle `△A x1 x5`.

> tool = segment
> add = segment(p1="x1", p2="x5")

## 11. Mesurer la corde d'angle

Sélectionnez l'outil **Distance** et cliquez sur `x1`, puis sur `x5` pour
mesurer le troisième côté `x1-x5 = d(x1, x5)`.

> tool = measureDistance
> add = distance(p1="x1", p2="x5")

## 12. Tracer le cercle correspondant en x4

Construisons maintenant le triangle isométrique `△x4 x2 x7` en `x4`. Le
premier côté `x4-x2` correspond déjà à `A-x1` (grâce au cercle `C1`).

Sélectionnez l'outil **Cercle** et tracez le cercle `C3` centré en `x4` (le
point d'intersection du même côté de `L2` que `B`) passant par `x2` (de même
rayon `A-x1 = A-x5`).

> tool = circle
> add = circle(center="x4", point="x2")

## 13. Reporter la corde d'angle en x2

Sélectionnez **Cercle (Rayon)**, cliquez sur `x2`, et choisissez `x1-x5`
pour tracer le cercle `C4`. Cela reporte le troisième côté (longueur de
corde `x1-x5`) en `x2`.

> tool = circleRadius
> add = circle(center="x2", radius="x1-x5")

## 14. Intersecter C3 et C4

Sélectionnez l'outil **Intersection** et intersectez `C3` avec `C4` (`x7` et
`x8`). Le point d'intersection du côté droit de `L4` (`x7`) est le troisième
sommet de notre triangle copié.

> tool = intersection
> construct = intersection(obj1="C3", obj2="C4")

## 15. Tracer le second triangle

Sélectionnez l'outil **Segment** et reliez `x2` à `x7` pour fermer le
triangle `△x4 x2 x7` (avec `x4-x2` sur `L4` et `x4-x7` terminé ensuite).

Les trois paires de côtés sont égales :

- `d(x4, x2) = d(A, x1)` (par `C1`).

- `d(x4, x7) = d(A, x5)` (par `C3` et `C2`, qui ont tous deux pour rayon
  `A-x1`).

- `d(x2, x7) = d(x1, x5)` (par `C4`).

Donc `△x4 x2 x7 ≅ △A x1 x5` par **CCC**. Comme les éléments correspondants
de triangles isométriques sont isométriques, leurs angles correspondent aussi
— en particulier, `∠x2 x4 x7 = ∠x1 A x5`.

> tool = segment
> add = segment(p1="x2", p2="x7")

## 16. Tracer la droite translatée

Sélectionnez l'outil **Droite** et tracez la droite `L5` passant par `x4` et
`x7` (l'intersection du côté droit de `L4`, correspondant à `x5`). Veillez à
choisir `x7` du côté **droit** de `L4` : choisir `x8` à gauche reflète `L1`
au lieu de la translater.

Comme `x4` est à la même distance de `L2` que `A` et que `∠x2 x4 x7 =
∠x1 A x5` d'après nos triangles isométriques, `L5` est l'image de `L1` par
translation rigide le long de `L2`.

> tool = line
> add = line(p1="x4", p2="x7")

## 17. Masquer les cercles et points inutilisés (Optionnel)

Vous n'avez plus besoin des cercles `C2`, `C3` ou `C4`, ni des deux
intersections inutilisées (`x6` et `x8`). Vous pouvez les masquer via la
liste **Objets**, cliquer sur **Le faire pour moi** pour les masquer, ou
cliquer sur **Continuer** pour les laisser visibles.

> optional_hide = C2, C3, C4, farthest(x5|x6, B), closest(x7|x8, A)

## 18. Intersecter la droite translatée avec L1

Sélectionnez l'outil **Intersection** et intersectez `L5` avec `L1` pour
trouver le point `x9`.

> tool = intersection
> construct = intersection(obj1="L5", obj2="L1")

## 19. Mesurer la distance de x4 à x9

Sélectionnez l'outil **Distance** et cliquez sur `x4`, puis sur `x9` pour
mesurer `x4-x9`.

> tool = measureDistance
> add = distance(p1="x4", p2="x9")

## 20. Reporter x4-x9 le long de L1 depuis A

Sélectionnez **Cercle (Rayon)**, cliquez sur `A`, et choisissez `x4-x9`
pour tracer le cercle `C5`.

> tool = circleRadius
> add = circle(center="A", radius="x4-x9")

## 21. Marquer le partenaire équidistant sur L1

Sélectionnez l'outil **Intersection** et intersectez `C5` avec `L1` pour
marquer `x10` et `x11`. Comme `L5` est `L1` translatée rigidement le long de
`L2`, l'intersection du côté **gauche** de `A` (correspondant au côté de
`x4` où se trouve `x9`) est un point distinct situé exactement à la même
distance hyperbolique de `L2` que `x9`.

> tool = intersection
> construct = intersection(obj1="C5", obj2="L1")

## 22. Masquer C5 et l'intersection inutilisée (Optionnel)

Vous n'avez plus besoin du cercle `C5` ni de l'intersection sur `L1` plus
proche de `x9`. (Seule l'intersection la plus éloignée du côté **gauche** de
`A` est nécessaire pour l'étape finale.) Vous pouvez les masquer via la
liste **Objets**, cliquer sur **Le faire pour moi** pour les masquer, ou
cliquer sur **Continuer** pour les laisser visibles.

> optional_hide = C5, closest(x10|x11, x9)

## 23. Construire la perpendiculaire commune

Sélectionnez l'outil **Médiatrice** et cliquez sur `x9` et son partenaire
équidistant du côté gauche de `A` (`x10` ou `x11`). Puisque ces deux points
sont à la même distance hyperbolique de `L2`, leur médiatrice coupe `L1` et
`L2` à angles droits : c'est l'unique perpendiculaire commune.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x9", p2="farthest(x10|x11, x9)")
> output

## 24. Tutoriel terminé

Même pour deux droites ultraparallèles arbitraires et asymétriques,
translater une droite le long de l'autre produit une paire de points sur `L1`
équidistants de `L2`, et leur médiatrice est l'unique perpendiculaire
commune.

> ok
:::

:::euclidean
Ce tutoriel fonctionne uniquement en géométrie hyperbolique.

En géométrie euclidienne, deux droites sont soit sécantes, soit parallèles
partout (jamais ultraparallèles), donc la construction de Hilbert ne
s'applique pas. Passez en **Hyperbolique** dans **Menu -> Géométrie** pour
lancer ce tutoriel.

## 1. Géométrie hyperbolique uniquement

Ce tutoriel fonctionne uniquement en géométrie hyperbolique. Passez en
**Hyperbolique** dans **Menu -> Géométrie**, ou cliquez sur **Terminer** pour
quitter.

> ok
:::

:::spherical
Ce tutoriel fonctionne uniquement en géométrie hyperbolique.

En géométrie sphérique, deux grands cercles distincts se coupent toujours,
donc les droites ultraparallèles n'existent pas. Passez en **Hyperbolique**
dans **Menu -> Géométrie** pour lancer ce tutoriel.

## 1. Géométrie hyperbolique uniquement

Ce tutoriel fonctionne uniquement en géométrie hyperbolique. Passez en
**Hyperbolique** dans **Menu -> Géométrie**, ou cliquez sur **Terminer** pour
quitter.

> ok
:::
