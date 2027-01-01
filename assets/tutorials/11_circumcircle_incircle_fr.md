# 11. Cercle circonscrit et cercle inscrit

Construisez le cercle circonscrit et le cercle inscrit d'un triangle `ABC`, en
masquant au fur et à mesure les droites de construction intermédiaires pour
garder la figure lisible.

## 1. Triangle ABC de départ

Nous commençons avec le triangle `ABC` et ses trois côtés. Cliquez sur
Continuer.

> reset
> setup: point(name="A", x=-0.35, y=-0.2), point(name="B", x=0.35, y=-0.2), point(name="C", x=0.12, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Construire les médiatrices

Sélectionnez l'outil **Médiatrice** et construisez les médiatrices de `AB` et
de `BC` (`L1` et `L2`). Leur intersection est le centre du cercle
circonscrit.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="A", p2="B")
> construct = perpendicular_bisector(p1="B", p2="C")

## 3. Trouver le centre du cercle circonscrit

Utilisez l'outil **Intersection** pour marquer le centre du cercle
circonscrit `x1`, là où les deux médiatrices (`L1` et `L2`) se coupent.

> tool = intersection
> construct = intersection(obj1="L1", obj2="L2")
> output

## 4. Tracer le cercle circonscrit

Sélectionnez l'outil **Cercle** et tracez un cercle centré en `x1` passant
par `A` (il passe aussi par `B` et `C`).

> tool = circle
> add = circle(center="x1", point="A")
> output

## 5. Masquer les médiatrices

Pour garder la figure lisible avant de construire le cercle inscrit, masquez
les deux médiatrices (`L1` et `L2`) à l'aide du bouton de la liste **Objets**
en haut à droite (ou en sélectionnant chaque droite et en cliquant sur
**Masquer** dans la barre d'outils).

> hide_intermediates(L1)
> hide_intermediates(L2)

## 6. Construire les bissectrices

Sélectionnez l'outil **Bissectrice** et construisez les bissectrices de `ABC`
et de `BCA` (`r1` et `r2`) pour localiser le centre du cercle inscrit.

> tool = angle_bisector
> construct = angle_bisector(p1="A", vertex="B", p2="C")
> construct = angle_bisector(p1="B", vertex="C", p2="A")

## 7. Trouver le centre du cercle inscrit

Sélectionnez l'outil **Intersection** et intersectez les deux bissectrices
(`r1` et `r2`) pour marquer le centre du cercle inscrit `x2`.

> tool = intersection
> construct = intersection(obj1="r1", obj2="r2")
> output

## 8. Abaisser une perpendiculaire sur le côté AB

Sélectionnez l'outil **Perpendiculaire** et abaissez une perpendiculaire
(`L3`) depuis le centre du cercle inscrit `x2` sur le côté `AB` pour trouver
la direction de tangence.

> tool = perpendicular
> construct = perpendicular(line="AB", point="x2")

## 9. Marquer le point de tangence sur AB

Sélectionnez l'outil **Intersection** et intersectez la nouvelle
perpendiculaire (`L3`) avec le côté `AB` pour marquer le point de tangence
`x3`.

> tool = intersection
> construct = intersection(obj1="L3", obj2="AB")

## 10. Tracer le cercle inscrit

Sélectionnez l'outil **Cercle** et tracez le cercle inscrit centré en `x2`
passant par le point de tangence `x3`. Remarquez qu'il est tangent aux trois
côtés du triangle `ABC`.

> tool = circle
> add = circle(center="x2", point="x3")
> output

## 11. Masquer les droites de construction restantes

Masquez les bissectrices (`r1`, `r2`) et la perpendiculaire abaissée (`L3`)
afin que seuls le triangle `ABC`, son cercle circonscrit et son cercle
inscrit restent visibles.

> hide_intermediates(r1)
> hide_intermediates(r2)
> hide_intermediates(L3)

## 12. Tutoriel terminé

Tout triangle possède un cercle inscrit. L'existence d'un cercle circonscrit
dépend de la géométrie : en géométrie euclidienne, les médiatrices de tout
triangle se coupent en un centre circonscrit ; en géométrie hyperbolique,
elles peuvent ne pas se couper si les sommets sont trop éloignés ; en
géométrie sphérique, les grands cercles se coupent toujours en paires
antipodales, donc tout triangle sphérique possède un cercle circonscrit.

> ok
