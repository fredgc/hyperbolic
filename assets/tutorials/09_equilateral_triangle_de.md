# 9. Gleichseitiges Dreieck

Konstruiere ein gleichseitiges Dreieck mit der Grundseite `AB`. Der Abschluss
dieses Tutorials schaltet das Werkzeug **Gleichseitiges Dreieck** frei.

## 1. Grundstrecke AB einrichten

Wir beginnen mit der Strecke `AB`. Klicke auf Weiter.

> reset
> setup: point(name="A", x=-0.25, y=-0.1), point(name="B", x=0.25, y=-0.1), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Kreise mit gleichem Radius zeichnen

Wähle das Werkzeug **Kreis**. Zeichne einen Kreis mit Mittelpunkt `A` durch `B`
und einen Kreis mit Mittelpunkt `B` durch `A`.

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. Die beiden Kreise schneiden

Wähle das Werkzeug **Schnittpunkt** und klicke beide Kreise an, um ihre
Schnittpunkte (`x1` und `x2`) zu markieren. Jeder der beiden Schnittpunkte hat
denselben Abstand zu `A` und `B`.

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")
> output

## 4. Die übrigen Seiten konstruieren

Wähle das Werkzeug **Strecke** und konstruiere eine Strecke von `A` nach `x1`
sowie eine Strecke von `B` nach `x1`, um das gleichseitige Dreieck zu
vervollständigen.

> tool = segment
> add = segment(p1="A", p2="x1")
> add = segment(p1="B", p2="x1")
> output

## 5. Die Hilfskreise ausblenden

Du kannst Hilfsobjekte ausblenden, ohne sie zu löschen (da `x1` weiterhin von
den Kreisen abhängt). Wechsle zum Werkzeug **Auswählen**, wähle jeden Kreis aus
und klicke in der Symbolleiste auf **Ausblenden** (Auge) — oder verwende die
Schaltfläche **Objekte** oben rechts —, um beide Kreise auszublenden.

> hide_intermediates

## 6. Tutorial abgeschlossen

Das Werkzeug **Gleichseitiges Dreieck** ist nun im Konstruktionsmenü der
Symbolleiste freigeschaltet.

> ok
