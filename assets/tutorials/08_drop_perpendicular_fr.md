# 8. Abaisser une perpendiculaire depuis un point extérieur

Construisez une géodésique perpendiculaire à la droite `L` depuis un point
extérieur `P`. Terminer ce tutoriel débloque également l'outil
**Perpendiculaire**.

## 1. Droite L et point extérieur P

Nous commençons avec la droite `L` et un point extérieur `P` au-dessus de
`L`. Cliquez sur Continuer.

> reset
> setup: point(name="A", x=-0.4, y=0.0, hidden=true), point(name="B", x=0.4, y=0.0, hidden=true), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35)
> ok

## 2. Tracer un cercle coupant la droite L

Sélectionnez l'outil **Cercle**, cliquez sur `P` comme centre, et cliquez
au-delà de la droite `L` afin que le cercle soit **assez grand pour couper la
droite `L` en deux points**.

> tool = circle
> add = circle(center="P", intersects="L")

## 3. Intersecter le cercle avec la droite L

Sélectionnez l'outil **Intersection** et intersectez le nouveau cercle avec
la droite `L` pour marquer deux points équidistants (`x1` et `x2`).

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. Construire la droite perpendiculaire

Sélectionnez l'outil **Médiatrice** et cliquez sur les deux nouveaux points
d'intersection (`x1` et `x2`) pour construire leur médiatrice, qui passe par
`P` et coupe `L` à angle droit.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. Tutoriel terminé

L'outil **Perpendiculaire** est maintenant débloqué dans le menu Construire
de la barre d'outils.

> ok
