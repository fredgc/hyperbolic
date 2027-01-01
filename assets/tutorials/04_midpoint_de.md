# 4. Mittelsenkrechte und Mittelpunkt

Konstruiere die Mittelsenkrechte und den Mittelpunkt der Strecke `AB` mit
Zirkel und Lineal. Der Abschluss dieses Tutorials schaltet sowohl das Werkzeug
**Mittelpunkt** als auch **Mittelsenkrechte** frei.

## 1. Strecke AB einrichten

Wir beginnen mit der Strecke `AB` in einer kräftigen Farbe. Klicke auf Weiter.

> reset
> setup: point(name="A", x=-0.35, y=0.0, color="red"), point(name="B", x=0.35, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Hilfskreise zeichnen

Wechsle optional über die Farbschaltfläche in der Symbolleiste zu einer
helleren Farbe, wähle dann das Werkzeug **Kreis** und zeichne einen Kreis um
`A` durch `B` sowie einen zweiten Kreis um `B` durch `A`.

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. Die beiden Kreise schneiden

Wähle das Werkzeug **Schnittpunkt** und klicke beide Kreise an, um ihre zwei
Schnittpunkte (`x1` und `x2`) zu markieren.

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 4. Mittelsenkrechte zeichnen und umbenennen

Wechsle optional zu einer kräftigen Farbe (z. B. Lila oder Grün), wähle das
Werkzeug **Gerade** und zeichne die Gerade (Geodäte) durch `x1` und `x2`. Du
kannst sie in der Symbolleiste auch umbenennen (z. B. in `bisector`).

> tool = line
> add = line(p1="x1", p2="x2")
> output

## 5. Mittelpunkt markieren

Wähle das Werkzeug **Schnittpunkt** und bestimme den Schnittpunkt zwischen der
Geraden durch `A` und `B` und der Geraden durch `x1` und `x2` — das ist der
Mittelpunkt zwischen `A` und `B`.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection between the line from A to B and the line from x1 to x2 — this is the midpoint between A and B.")
> output

## 6. Die beiden Kreise ausblenden

Blende die beiden Hilfskreise aus, ohne sie zu löschen (da `x1` und `x2` von
ihnen abhängen). Du kannst Objekte auf zwei Arten ausblenden:

* Klicke oben rechts auf die Schaltfläche **Objekte**, um die Objektliste zu
  öffnen, und klicke dann auf das Symbol **Ausblenden** (Auge) neben jedem
  Kreis.

* Oder wechsle zum Werkzeug **Auswählen**, wähle jeden Kreis auf der
  Zeichenfläche aus und klicke in der Symbolleiste auf **Ausblenden** (Auge).

> hide_intermediates

## 7. Tutorial abgeschlossen

Die Werkzeuge **Mittelpunkt** und **Mittelsenkrechte** sind nun
freigeschaltet. Klicke auf **Fertig (Szene behalten)**, um das Tutorial
abzuschließen.

> ok
