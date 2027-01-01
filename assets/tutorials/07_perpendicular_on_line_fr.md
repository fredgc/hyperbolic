# 7. Perpendiculaire passant par un point d'une droite

Construisez une géodésique perpendiculaire à la droite `L` passant par un
point `P` situé sur `L`. Terminer ce tutoriel débloque l'outil
**Perpendiculaire**.

## 1. Droite L et point P de départ

Nous commençons avec la droite `L` et un point `P` situé sur `L`. Cliquez sur
Continuer.

> reset
> setup: point(name="P", x=0.0, y=0.0), point(name="A", x=0.35, y=0.0, hidden=true), line(name="L", p1="A", p2="P")
> ok

## 2. Tracer un cercle centré en P

Sélectionnez l'outil **Cercle** et tracez un cercle centré en `P`.

> tool = circle
> add = circle(center="P")

## 3. Intersecter le cercle avec la droite L

Sélectionnez l'outil **Intersection** et intersectez le nouveau cercle avec
la droite `L` pour créer deux points (`x1` et `x2`) équidistants de `P`.

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. Construire la droite perpendiculaire

Sélectionnez l'outil **Médiatrice** et cliquez sur les deux nouveaux points
d'intersection (`x1` et `x2`) pour construire leur médiatrice, qui passe par
`P` à angle droit de `L`.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. Tutoriel terminé

L'outil **Perpendiculaire** est maintenant débloqué dans le menu Construire
de la barre d'outils.

> ok
