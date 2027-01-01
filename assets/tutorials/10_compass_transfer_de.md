# 10. Strecke übertragen (Zirkelübertrag)

Übertrage einen Abstand `d(A, B)` auf einen neuen Mittelpunkt `P`. Der
Abschluss dieses Tutorials schaltet das Werkzeug **Zirkel** frei.

## 1. Strecke AB und Zielpunkt P einrichten

Wir beginnen mit der Strecke `AB` und einem Zielmittelpunkt `P`. Klicke auf
Weiter.

> reset
> setup: point(name="A", x=-0.4, y=0.2), point(name="B", x=-0.1, y=0.2), line(name="AB", p1="A", p2="B", style="segment"), point(name="P", x=0.25, y=-0.2)
> ok

## 2. Abstand AB messen

Wähle das Werkzeug **Abstand** und klicke zuerst auf `A`, dann auf `B`, um
`d(A, B)` zu messen.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. Kreis um P mit Radius AB zeichnen

Wähle das Werkzeug **Kreis (Radius)**, klicke auf den Mittelpunkt `P` und wähle
die gerade erstellte Abstandsmessung `A-B` aus.

> tool = circleRadius
> add = circle(center="P", radius="A-B")

## 4. Einen Punkt auf den Kreis setzen

Wähle das Werkzeug **Punkt auf Objekt** und klicke irgendwo auf den Kreis `C1`,
um einen gebundenen Punkt `p1` im Abstand `d(A, B)` von `P` zu setzen.

> tool = pointOnLine
> add = point(on="C1")
> output

## 5. Die übertragene Strecke konstruieren

Wähle das Werkzeug **Strecke** und verbinde `P` mit `p1`, um die übertragene
Strecke der Länge `d(A, B)` zu vervollständigen.

> tool = segment
> add = segment(p1="P", p2="p1")
> output

## 6. Tutorial abgeschlossen

Das Werkzeug **Zirkel** ist nun im Konstruktionsmenü der Symbolleiste
freigeschaltet. Du kannst `p1` entlang des Kreises `C1` ziehen, und die Länge
der Strecke bleibt gleich `d(A, B)`.

> ok
