# 6. Winkelhalbierende

Halbiere einen Winkel mit Zirkel und Lineal. Der Abschluss dieses Tutorials
schaltet das Werkzeug **Winkelhalbierende** frei.

## 1. Zwei Strahlen mit gemeinsamem Punkt A einrichten

Wir beginnen mit zwei Strahlen mit dem gemeinsamen Scheitelpunkt `A` in
kräftigen Farben. Klicke auf Weiter.

> reset
> setup: point(name="A", x=0.0, y=0.0, color="red"), point(name="P", x=0.5, y=0.0, color="red"), point(name="Q", x=0.22, y=0.45, color="red"), line(name="AP", p1="A", p2="P", style="ray"), line(name="AQ", p1="A", p2="Q", style="ray")
> ok

## 2. Einen Hilfskreis konstruieren

Wechsle optional zu einer helleren Farbe in der Symbolleiste, wähle das
Werkzeug **Kreis** und zeichne einen Kreis um `A` (zum Beispiel durch `P`).

> tool = circle
> add = circle(center="A")

## 3. Den Kreis mit beiden Strahlen schneiden

Wähle das Werkzeug **Schnittpunkt** und klicke den Kreis sowie jeden Strahl
an, um zwei gleich weit entfernte Schnittpunkte (`x1` und `x2`) auf den
Strahlen zu markieren.

> tool = intersection
> construct = intersection(obj1="circle", obj2="AP")
> construct = intersection(obj1="circle", obj2="AQ")

## 4. Zwei Kreise mit gleichem Radius um x1 und x2 zeichnen

Um mit dem Zirkel sicherzustellen, dass zwei Kreise exakt denselben Radius
haben, verwende für beide den Abstand zwischen `x1` und `x2` (da
$d(x_1, x_2) = d(x_2, x_1)$):

1. Wähle das Werkzeug **Kreis**.

2. Klicke auf `x1` (Mittelpunkt) und dann auf `x2` (Punkt auf dem Kreis).

3. Klicke auf `x2` (Mittelpunkt) und dann auf `x1` (Punkt auf dem Kreis).

> tool = circle
> add = circle(center="x1", point="x2")
> add = circle(center="x2", point="x1")

## 5. Die beiden neuen Kreise schneiden

Wähle das Werkzeug **Schnittpunkt** und klicke die beiden neuen Kreise an, um
ihren Schnittpunkt (bzw. ihre Schnittpunkte) zu finden.

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 6. Die Winkelhalbierende zeichnen

Wechsle optional zu einer kräftigen Farbe (z. B. Grün oder Lila) in der
Symbolleiste, wähle das Werkzeug **Gerade** und zeichne die Gerade durch `A`
und den Schnittpunkt. Du kannst die Winkelhalbierende in der Symbolleiste auch
umbenennen.

> tool = line
> construct = angle_bisector(p1="P", vertex="A", p2="Q")
> output

## 7. Tutorial abgeschlossen

Das Werkzeug **Winkelhalbierende** ist nun im Konstruktionsmenü der
Symbolleiste freigeschaltet. Klicke auf **Fertig**, um das Tutorial
abzuschließen.

> ok
