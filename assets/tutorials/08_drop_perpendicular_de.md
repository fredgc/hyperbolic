# 8. Lot von einem äußeren Punkt fällen

Konstruiere eine geodätische Senkrechte zur Geraden `L` von einem äußeren Punkt
`P`. Der Abschluss dieses Tutorials schaltet ebenfalls das Werkzeug
**Senkrechte** frei.

## 1. Gerade L und äußeren Punkt P einrichten

Wir beginnen mit der Geraden `L` und einem äußeren Punkt `P` oberhalb von `L`.
Klicke auf Weiter.

> reset
> setup: point(name="A", x=-0.4, y=0.0, hidden=true), point(name="B", x=0.4, y=0.0, hidden=true), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35)
> ok

## 2. Einen Kreis zeichnen, der die Gerade L schneidet

Wähle das Werkzeug **Kreis**, klicke auf `P` als Mittelpunkt und klicke über
die Gerade `L` hinaus, sodass der Kreis **groß genug ist, um die Gerade `L` in
zwei Punkten zu schneiden**.

> tool = circle
> add = circle(center="P", intersects="L")

## 3. Den Kreis mit der Geraden L schneiden

Wähle das Werkzeug **Schnittpunkt** und schneide den neuen Kreis mit der
Geraden `L`, um zwei gleich weit entfernte Punkte (`x1` und `x2`) zu
markieren.

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. Die Senkrechte konstruieren

Wähle das Werkzeug **Mittelsenkrechte** und klicke die beiden neuen
Schnittpunkte (`x1` und `x2`) an, um ihre Mittelsenkrechte zu konstruieren —
sie verläuft durch `P` und trifft `L` im rechten Winkel.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. Tutorial abgeschlossen

Das Werkzeug **Senkrechte** ist nun im Konstruktionsmenü der Symbolleiste
freigeschaltet.

> ok
