# 7. Senkrechte durch einen Punkt auf einer Geraden

Konstruiere eine geodätische Senkrechte zur Geraden `L` durch einen Punkt `P`
auf `L`. Der Abschluss dieses Tutorials schaltet das Werkzeug **Senkrechte**
frei.

## 1. Gerade L und Punkt P einrichten

Wir beginnen mit der Geraden `L` und einem Punkt `P` auf `L`. Klicke auf
Weiter.

> reset
> setup: point(name="P", x=0.0, y=0.0), point(name="A", x=0.35, y=0.0, hidden=true), line(name="L", p1="A", p2="P")
> ok

## 2. Einen Kreis um P zeichnen

Wähle das Werkzeug **Kreis** und zeichne einen Kreis mit Mittelpunkt `P`.

> tool = circle
> add = circle(center="P")

## 3. Den Kreis mit der Geraden L schneiden

Wähle das Werkzeug **Schnittpunkt** und schneide den neuen Kreis mit der
Geraden `L`, um zwei Punkte (`x1` und `x2`) mit gleichem Abstand zu `P` zu
erzeugen.

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. Die Senkrechte konstruieren

Wähle das Werkzeug **Mittelsenkrechte** und klicke die beiden neuen
Schnittpunkte (`x1` und `x2`) an, um ihre Mittelsenkrechte zu konstruieren —
sie verläuft durch `P` im rechten Winkel zu `L`.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. Tutorial abgeschlossen

Das Werkzeug **Senkrechte** ist nun im Konstruktionsmenü der Symbolleiste
freigeschaltet.

> ok
