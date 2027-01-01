# 9. Triangle équilatéral

Construisez un triangle équilatéral de base `AB`. Terminer ce tutoriel
débloque l'outil **Triangle équilatéral**.

## 1. Segment de base AB

Nous commençons avec le segment `AB`. Cliquez sur Continuer.

> reset
> setup: point(name="A", x=-0.25, y=-0.1), point(name="B", x=0.25, y=-0.1), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Tracer deux cercles de même rayon

Sélectionnez l'outil **Cercle**. Tracez un cercle centré en `A` passant par
`B`, et un cercle centré en `B` passant par `A`.

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. Intersecter les deux cercles

Sélectionnez l'outil **Intersection** et cliquez sur les deux cercles pour
marquer leurs points d'intersection (`x1` et `x2`). Chacun de ces deux points
est équidistant de `A` et de `B`.

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")
> output

## 4. Construire les côtés restants

Sélectionnez l'outil **Segment** et construisez un segment de `A` à `x1` et
un segment de `B` à `x1` pour terminer le triangle équilatéral.

> tool = segment
> add = segment(p1="A", p2="x1")
> add = segment(p1="B", p2="x1")
> output

## 5. Masquer les cercles de construction

Vous pouvez masquer les objets de construction intermédiaires sans les
supprimer (car `x1` dépend toujours des cercles). Passez à l'outil
**Sélectionner**, sélectionnez chaque cercle, et cliquez sur l'icône
**Masquer** (œil) dans la barre d'outils — ou utilisez le bouton de la
liste **Objets** en haut à droite — pour masquer les deux cercles.

> hide_intermediates

## 6. Tutoriel terminé

L'outil **Triangle équilatéral** est maintenant débloqué dans le menu
Construire de la barre d'outils.

> ok
