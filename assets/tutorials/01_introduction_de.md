# 1. Einführung: Verwendung des Geometriewerkzeugs

:::hyperbolic
Lerne, wie man Punkte, geodätische Geraden und Kreise in der Poincaré-Scheibe
konstruiert und wie man sich mithilfe von Möbius-Transformationen im
hyperbolischen Raum bewegt.
:::
:::euclidean
Lerne, wie man Punkte, Geraden und Kreise in der euklidischen Ebene
konstruiert und wie man Konstruktionen zieht und untersucht.
:::
:::spherical
Lerne, wie man Punkte, Großkreisgeraden und Kreise auf der Einheitskugel
konstruiert und wie man die Kugel dreht, um Konstruktionen zu untersuchen.
:::

:::hyperbolic
## 1. Willkommen in der Poincaré-Scheibe

Die Poincaré-Scheibe stellt die gesamte unendliche hyperbolische Ebene im
Inneren des Einheitskreises dar. Gerade Linien (Geodäten) erscheinen als
Kreisbögen, die den Rand senkrecht schneiden, oder als Durchmesser durch den
Mittelpunkt.
:::
:::euclidean
## 1. Willkommen in der euklidischen Ebene

Du arbeitest in der flachen euklidischen Ebene. Gerade Linien erstrecken sich
unendlich weit und Kreise haben einen gewöhnlichen konstanten euklidischen
Radius.
:::
:::spherical
## 1. Willkommen auf der Einheitskugel

Du arbeitest auf der Oberfläche einer Einheitskugel. Gerade Linien (Geodäten)
sind Großkreise, und die hintere Hälfte der Kugel wird blass gezeichnet.
:::

Klicke auf Weiter, um zu beginnen.

> reset
> ok

## 2. Punktwerkzeug auswählen

Wähle das Werkzeug **Punkt** aus der Symbolleiste.

> tool = point

## 3. Zwei Punkte setzen

Klicke in die Nähe von `(-0.35, -0.25)`, um deinen ersten Punkt zu setzen
(außerhalb des Zentrums, damit Geraden zwischen beiden Punkten in
nichteuklidischen Geometrien deutlich gekrümmt erscheinen).

> add = point(x=-0.35, y=-0.25)

## 4. Einen zweiten Punkt setzen

Klicke in die Nähe von `(0.4, 0.2)`, um einen zweiten Punkt zu setzen.

> add = point(x=0.4, y=0.2)

## 5. Eine geodätische Gerade zeichnen

Wechsle zum Werkzeug **Gerade** und klicke beide Punkte an, um die eindeutige
Gerade durch sie zu zeichnen.

> tool = line
> add = line

## 6. Einen Kreis zeichnen

Wechsle zum Werkzeug **Kreis**. Klicke zuerst auf deinen ersten Punkt als
Mittelpunkt und dann auf deinen zweiten Punkt auf dem Kreis.

> tool = circle
> add = circle

## 7. Auswählen und ziehen

Wechsle zum Werkzeug **Auswählen** und ziehe `p2` in Richtung `(0.2, 0.45)`,
um zu sehen, wie sich Gerade und Kreis aktualisieren. Wenn zwei Objekte sehr
nah beieinander liegen, wechselt mehrmaliges Klicken an derselben Stelle
zwischen den nahegelegenen Objekten.

> tool = select
> drag = p2(x=0.2, y=0.45, tol=0.25)

## 8. Die Scheibe verschieben (Möbius-Verschiebung)

Wechsle zu **Möbius-Verschiebung** und ziehe irgendwo auf der Zeichenfläche.
Dies wendet eine hyperbolische Isometrie an, die einen anderen Bereich der
Scheibe in die Mitte bewegt und dabei alle hyperbolischen Abstände und Winkel
erhält.

> tool = moveDisk
> move_disk

## 9. Tutorial abgeschlossen

:::hyperbolic
Du kennst nun die wichtigsten Werkzeuge zum Zeichnen und Navigieren in der
Poincaré-Scheibe.
:::
:::euclidean
Du kennst nun die wichtigsten Werkzeuge zum Zeichnen in der euklidischen
Ebene.
:::
:::spherical
Du kennst nun die wichtigsten Werkzeuge zum Zeichnen auf der Einheitskugel.
Verwende **3D Drehen & Zoomen**, um die Kugel zu drehen und die Rückseite zu
betrachten.
:::

> ok
