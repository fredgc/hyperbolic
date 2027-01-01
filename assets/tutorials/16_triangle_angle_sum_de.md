# 16. Winkelsumme im Dreieck

Erkunde, wie sich die Summe der Innenwinkel eines Dreiecks in der
hyperbolischen ($< \pi$), euklidischen ($= \pi$) und sphärischen ($> \pi$)
Geometrie verhält und wie sie sich mit der Größe des Dreiecks ändert.

## 1. Ein Dreieck einrichten

Wir beginnen mit dem Dreieck `ABC`. Klicke auf Weiter, um seine Innenwinkel zu
messen und ihre Summe in den verschiedenen Geometrien zu vergleichen.

> reset
> setup: point(name="A", x=-0.35, y=-0.25), point(name="B", x=0.35, y=-0.25), point(name="C", x=0.0, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Den Winkel bei A messen

Wähle das Werkzeug **Winkel** aus dem Menü Messen und klicke auf `B`, `A` und
`C`, um den Innenwinkel am Eckpunkt `A` zu messen.

> tool = measureAngle
> add = angle(p1="B", vertex="A", p2="C")

## 3. Den Winkel bei B messen

Klicke auf `A`, `B` und `C`, um den Innenwinkel am Eckpunkt `B` zu messen.

> add = angle(p1="A", vertex="B", p2="C")

## 4. Den Winkel bei C messen

Klicke auf `A`, `C` und `B`, um den Innenwinkel am Eckpunkt `C` zu messen.

> add = angle(p1="A", vertex="C", p2="B")

## 5. Die drei Winkel summieren

Wähle **Zahlen summieren** aus dem Menü Messen, klicke alle drei Winkel
(`α 1`, `α 2` und `α 3`) im Bereich Parameter an und klicke auf **Fertig**. Die
Summe `sum1` hängt von der verwendeten Geometrie ab: echt kleiner als
$\pi \approx 3.142\text{ rad}$ ($180^\circ$) in der hyperbolischen, gleich
$\pi$ in der euklidischen und echt größer als $\pi$ in der sphärischen
Geometrie.

> tool = sumNumbers
> add = sum(numbers="α 1,α 2,α 3")

## 6. Größe des Dreiecks ändern

:::hyperbolic
Wechsle zu **Auswählen** und ziehe den Eckpunkt `C` in Richtung `(0.0, 0.85)`
nahe an den Rand, um das Dreieck zu vergrößern. Beobachte, wie `sum1` abnimmt,
während das Dreieck wächst — in der hyperbolischen Geometrie ist der
Winkeldefekt $\pi - (\alpha + \beta + \gamma)$ gleich der hyperbolischen Fläche
des Dreiecks.
:::
:::euclidean
Wechsle zu **Auswählen** und ziehe den Eckpunkt `C` in Richtung `(0.0, 0.85)`,
um das Dreieck zu vergrößern. Beachte, dass `sum1` unabhängig von der Größe
des Dreiecks konstant bei $\pi \approx 3.142\text{ rad}$ ($180^\circ$) bleibt.
:::
:::spherical
Wechsle zu **Auswählen** und ziehe den Eckpunkt `C` in Richtung `(0.0, 0.85)`,
um das Dreieck zu vergrößern. Beobachte, wie `sum1` zunimmt, während das
Dreieck wächst — in der sphärischen Geometrie ist der Winkelüberschuss
$(\alpha + \beta + \gamma) - \pi$ gleich der Fläche des Dreiecks auf der
Einheitskugel.
:::

> tool = select
> drag = C(x=0.0, y=0.85, tol=0.2)

## 7. Eine Möbius-Transformation anwenden

Wechsle zu **Möbius-Verschiebung** und ziehe irgendwo auf der Scheibe, um das
Dreieck im hyperbolischen Raum zu verschieben. Obwohl sich die euklidische Form
und Größe des Dreiecks auf dem Bildschirm ändern, bleibt `sum1` vollkommen
konstant, weil Möbius-Transformationen hyperbolische Isometrien sind.

> tool = moveDisk
> move_disk

## 8. Tutorial abgeschlossen

Die Winkelsumme im Dreieck unterscheidet die drei Geometrien:

- In der **hyperbolischen** Geometrie ist die Summe echt kleiner als $\pi$
  Radiant ($180^\circ$); beim Verkleinern nähert sie sich $\pi$, beim
  Vergrößern geht sie gegen $0$.

- In der **euklidischen** Geometrie beträgt die Summe unabhängig von der Größe
  immer genau $\pi$ Radiant ($180^\circ$).

- In der **sphärischen** Geometrie ist die Summe echt größer als $\pi$ Radiant
  ($180^\circ$); beim Vergrößern des Dreiecks steigt die Winkelsumme.

> ok
