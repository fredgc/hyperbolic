# 10. Reporter un segment (Report au compas)

Reportez une distance `d(A, B)` vers un nouveau centre `P`. Terminer ce
tutoriel débloque l'outil **Compas**.

## 1. Segment AB et point cible P de départ

Nous commençons avec le segment `AB` et un point centre cible `P`. Cliquez
sur Continuer.

> reset
> setup: point(name="A", x=-0.4, y=0.2), point(name="B", x=-0.1, y=0.2), line(name="AB", p1="A", p2="B", style="segment"), point(name="P", x=0.25, y=-0.2)
> ok

## 2. Mesurer la distance AB

Sélectionnez l'outil **Distance** et cliquez sur `A` puis sur `B` pour
mesurer `d(A, B)`.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. Tracer un cercle en P de rayon AB

Sélectionnez l'outil **Cercle (Rayon)**, cliquez sur le centre `P`, et
sélectionnez la mesure de distance `A-B` que vous venez de créer.

> tool = circleRadius
> add = circle(center="P", radius="A-B")

## 4. Placer un point sur le cercle

Sélectionnez l'outil **Point sur un objet** et cliquez n'importe où sur le
cercle `C1` pour placer un point contraint `p1` à la distance `d(A, B)` de
`P`.

> tool = pointOnLine
> add = point(on="C1")
> output

## 5. Construire le segment reporté

Sélectionnez l'outil **Segment** et reliez `P` à `p1` pour terminer le
segment reporté de longueur `d(A, B)`.

> tool = segment
> add = segment(p1="P", p2="p1")
> output

## 6. Tutoriel terminé

L'outil **Compas** est maintenant débloqué dans le menu Construire de la
barre d'outils. Vous pouvez faire glisser `p1` autour du cercle `C1` et la
longueur du segment reste égale à `d(A, B)`.

> ok
