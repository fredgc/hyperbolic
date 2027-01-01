# 6. Bissectrice d'un angle

Tracez la bissectrice d'un angle à la règle et au compas. Terminer ce
tutoriel débloque l'outil **Bissectrice**.

## 1. Deux demi-droites de sommet A

Nous commençons avec deux demi-droites partageant le sommet `A`, dessinées
dans des couleurs vives. Cliquez sur Continuer.

> reset
> setup: point(name="A", x=0.0, y=0.0, color="red"), point(name="P", x=0.5, y=0.0, color="red"), point(name="Q", x=0.22, y=0.45, color="red"), line(name="AP", p1="A", p2="P", style="ray"), line(name="AQ", p1="A", p2="Q", style="ray")
> ok

## 2. Construire un cercle auxiliaire

Vous pouvez choisir une couleur plus claire avec le bouton de couleur dans la
barre d'outils, sélectionnez l'outil **Cercle**, et tracez un cercle centré
en `A` (par exemple passant par `P`).

> tool = circle
> add = circle(center="A")

## 3. Intersecter le cercle avec les deux demi-droites

Sélectionnez l'outil **Intersection** et cliquez sur le cercle et sur chaque
demi-droite pour marquer deux points d'intersection équidistants (`x1` et
`x2`) sur les demi-droites.

> tool = intersection
> construct = intersection(obj1="circle", obj2="AP")
> construct = intersection(obj1="circle", obj2="AQ")

## 4. Tracer deux cercles de même rayon centrés en x1 et x2

Pour garantir que deux cercles ont exactement le même rayon au compas,
utilisez la distance entre `x1` et `x2` pour les deux (puisque
$d(x_1, x_2) = d(x_2, x_1)$) :

1. Sélectionnez l'outil **Cercle**.

2. Cliquez sur `x1` (centre), puis sur `x2` (point du cercle).

3. Cliquez sur `x2` (centre), puis sur `x1` (point du cercle).

> tool = circle
> add = circle(center="x1", point="x2")
> add = circle(center="x2", point="x1")

## 5. Intersecter les deux nouveaux cercles

Sélectionnez l'outil **Intersection** et cliquez sur les deux nouveaux
cercles pour trouver leur(s) point(s) d'intersection.

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 6. Tracer la bissectrice

Vous pouvez choisir une couleur vive (comme le vert ou le violet) avec le
bouton de couleur dans la barre d'outils, sélectionnez l'outil **Droite**, et
tracez la droite passant par `A` et le point d'intersection. Vous pouvez
aussi renommer la bissectrice dans la barre d'outils.

> tool = line
> construct = angle_bisector(p1="P", vertex="A", p2="Q")
> output

## 7. Tutoriel terminé

L'outil **Bissectrice** est maintenant débloqué dans le menu Construire de la
barre d'outils. Cliquez sur **Terminer** pour achever le tutoriel.

> ok
