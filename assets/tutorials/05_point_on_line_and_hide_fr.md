# 5. Point sur une droite

Construisez un point contraint à rester sur une droite existante en prenant
son intersection avec une seconde droite.

## 1. Droite AB de départ

Notre objectif est de construire un point sur la droite `AB` à l'aide d'une
droite de construction sécante. Nous commençons avec la droite `AB` passant
par les points `A` et `B`. Cliquez sur Continuer.

> reset
> setup: point(name="A", x=-0.4, y=0.0, color="red"), point(name="B", x=0.4, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="line")
> ok

## 2. Placer deux points de part et d'autre de AB

Pour construire une seconde droite qui coupe `AB`, sélectionnez l'outil
**Point** et placez deux points de part et d'autre de `AB` : un au-dessus
(`p1`) et un en dessous (`p2`).

> tool = point
> add = point(x=0.0, y=0.35)
> add = point(x=0.0, y=-0.35)

## 3. Tracer la seconde droite

Sélectionnez l'outil **Droite** et tracez une droite (`L1`) passant par `p1`
et `p2` de manière à couper la droite `AB`.

> tool = line
> add = line(p1="p1", p2="p2")

## 4. Trouver l'intersection des deux droites

Sélectionnez l'outil **Intersection** et cliquez sur la droite `AB` et la
droite `L1` pour créer leur point d'intersection (`x1`) sur la droite `AB`.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection of line AB and line L1.")
> output

## 5. Tutoriel terminé

La droite `AB` et le nouveau point d'intersection `x1` sur `AB` sont prêts.
Si vous souhaitez une figure plus épurée, vous pouvez masquer les points
intermédiaires `p1`, `p2` et la droite `L1` à l'aide du bouton de la liste
**Objets** ou de l'icône **Masquer** (œil) dans la barre d'outils. Cliquez
sur **Terminer (garder la figure)** pour achever le tutoriel.

> ok
