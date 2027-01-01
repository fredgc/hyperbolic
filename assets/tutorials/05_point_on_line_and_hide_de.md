# 5. Punkt auf Gerade

Konstruiere einen Punkt, der an eine vorhandene Gerade gebunden ist, indem du
sie mit einer zweiten Geraden schneidest.

## 1. Gerade AB einrichten

Unser Ziel ist es, einen Punkt auf der Geraden `AB` mithilfe einer schneidenden
Hilfsgeraden zu konstruieren. Wir beginnen mit der Geraden `AB` durch die
Punkte `A` und `B`. Klicke auf Weiter.

> reset
> setup: point(name="A", x=-0.4, y=0.0, color="red"), point(name="B", x=0.4, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="line")
> ok

## 2. Zwei Punkte auf gegenüberliegenden Seiten von AB setzen

Um eine zweite Gerade zu zeichnen, die `AB` schneidet, wähle das Werkzeug
**Punkt** und setze zwei Punkte auf gegenüberliegenden Seiten von `AB`: einen
darüber (`p1`) und einen darunter (`p2`).

> tool = point
> add = point(x=0.0, y=0.35)
> add = point(x=0.0, y=-0.35)

## 3. Die zweite Gerade zeichnen

Wähle das Werkzeug **Gerade** und zeichne eine Gerade (`L1`) durch `p1` und
`p2`, sodass sie die Gerade `AB` schneidet.

> tool = line
> add = line(p1="p1", p2="p2")

## 4. Die beiden Geraden schneiden

Wähle das Werkzeug **Schnittpunkt** und klicke die Gerade `AB` und die Gerade
`L1` an, um ihren Schnittpunkt (`x1`) auf der Geraden `AB` zu erzeugen.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection of line AB and line L1.")
> output

## 5. Tutorial abgeschlossen

Die Gerade `AB` und der neue Schnittpunkt `x1` auf `AB` sind bereit. Für eine
übersichtlichere Zeichnung kannst du die Hilfspunkte `p1`, `p2` und die Gerade
`L1` über die Schaltfläche **Objekte** oder das Symbol **Ausblenden** (Auge)
in der Symbolleiste ausblenden. Klicke auf **Fertig (Szene behalten)**, um das
Tutorial abzuschließen.

> ok
