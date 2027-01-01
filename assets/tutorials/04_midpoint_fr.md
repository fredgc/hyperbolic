# 4. Médiatrice et milieu

Construisez la médiatrice et le milieu du segment `AB` à la règle et au
compas. Terminer ce tutoriel débloque les outils **Milieu** et **Médiatrice**.

## 1. Segment AB de départ

Nous commençons avec le segment `AB` dessiné dans une couleur vive. Cliquez
sur Continuer.

> reset
> setup: point(name="A", x=-0.35, y=0.0, color="red"), point(name="B", x=0.35, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Tracer les cercles intermédiaires

Vous pouvez choisir une couleur plus claire avec le bouton de couleur dans la
barre d'outils, puis sélectionnez l'outil **Cercle** et tracez un cercle
centré en `A` passant par `B`, puis un second cercle centré en `B` passant
par `A`.

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. Trouver l'intersection des deux cercles

Sélectionnez l'outil **Intersection** et cliquez sur les deux cercles pour
marquer leurs deux points d'intersection (`x1` et `x2`).

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 4. Tracer et renommer la médiatrice

Vous pouvez choisir une couleur vive (comme le violet ou le vert) avec le
bouton de couleur dans la barre d'outils, sélectionnez l'outil **Droite**, et
tracez la droite (géodésique) passant par `x1` et `x2`. Vous pouvez aussi la
renommer (par exemple en `mediatrice`) dans la barre d'outils.

> tool = line
> add = line(p1="x1", p2="x2")
> output

## 5. Marquer le milieu

Sélectionnez l'outil **Intersection** et trouvez l'intersection entre la
droite de `A` à `B` et la droite de `x1` à `x2` : c'est le milieu entre `A`
et `B`.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection between the line from A to B and the line from x1 to x2 — this is the midpoint between A and B.")
> output

## 6. Masquer les deux cercles

Masquez les deux cercles de construction intermédiaires sans les supprimer
(car `x1` et `x2` dépendent d'eux). Vous pouvez masquer des objets de deux
façons :

* Cliquez sur le bouton de la liste **Objets** en haut à droite pour ouvrir
  la liste des objets, puis cliquez sur l'icône **Masquer** (œil) à côté de
  chaque cercle.

* Ou passez à l'outil **Sélectionner**, sélectionnez chaque cercle sur la
  zone de dessin, et cliquez sur le bouton **Masquer** (œil) dans la barre
  d'outils.

> hide_intermediates

## 7. Tutoriel terminé

Les outils **Milieu** et **Médiatrice** sont maintenant débloqués. Cliquez
sur **Terminer (garder la figure)** pour achever le tutoriel.

> ok
