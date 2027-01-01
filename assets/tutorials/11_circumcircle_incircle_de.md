# 11. Umkreis & Inkreis

Konstruiere den Umkreis und den Inkreis eines Dreiecks `ABC` und blende
Hilfslinien unterwegs aus, um die Zeichnung übersichtlich zu halten.

## 1. Dreieck ABC einrichten

Wir beginnen mit dem Dreieck `ABC` und seinen drei Seiten. Klicke auf Weiter.

> reset
> setup: point(name="A", x=-0.35, y=-0.2), point(name="B", x=0.35, y=-0.2), point(name="C", x=0.12, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Mittelsenkrechten konstruieren

Wähle das Werkzeug **Mittelsenkrechte** und konstruiere die Mittelsenkrechten
von `AB` und `BC` (`L1` und `L2`). Ihr Schnittpunkt ist der
Umkreismittelpunkt.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="A", p2="B")
> construct = perpendicular_bisector(p1="B", p2="C")

## 3. Umkreismittelpunkt bestimmen

Verwende das Werkzeug **Schnittpunkt**, um den Umkreismittelpunkt `x1` zu
markieren, an dem sich die beiden Mittelsenkrechten (`L1` und `L2`) schneiden.

> tool = intersection
> construct = intersection(obj1="L1", obj2="L2")
> output

## 4. Umkreis zeichnen

Wähle das Werkzeug **Kreis** und zeichne einen Kreis um den
Umkreismittelpunkt `x1` durch `A` (er verläuft auch durch `B` und `C`).

> tool = circle
> add = circle(center="x1", point="A")
> output

## 5. Mittelsenkrechten ausblenden

Um die Zeichenfläche vor der Konstruktion des Inkreises übersichtlich zu
halten, blende die beiden Mittelsenkrechten (`L1` und `L2`) über die
Schaltfläche **Objekte** oben rechts aus (oder wähle jede Gerade aus und
klicke in der Symbolleiste auf **Ausblenden**).

> hide_intermediates(L1)
> hide_intermediates(L2)

## 6. Winkelhalbierende konstruieren

Wähle das Werkzeug **Winkelhalbierende** und konstruiere die Winkelhalbierenden
von `ABC` und `BCA` (`r1` und `r2`), um den Inkreismittelpunkt zu bestimmen.

> tool = angle_bisector
> construct = angle_bisector(p1="A", vertex="B", p2="C")
> construct = angle_bisector(p1="B", vertex="C", p2="A")

## 7. Inkreismittelpunkt bestimmen

Wähle das Werkzeug **Schnittpunkt** und schneide die beiden Winkelhalbierenden
(`r1` und `r2`), um den Inkreismittelpunkt `x2` zu markieren.

> tool = intersection
> construct = intersection(obj1="r1", obj2="r2")
> output

## 8. Lot auf Seite AB fällen

Wähle das Werkzeug **Senkrechte** und fälle ein Lot (`L3`) vom
Inkreismittelpunkt `x2` auf die Seite `AB`, um den Berührpunkt zu finden.

> tool = perpendicular
> construct = perpendicular(line="AB", point="x2")

## 9. Berührpunkt auf AB markieren

Wähle das Werkzeug **Schnittpunkt** und schneide die neue Senkrechte (`L3`)
mit der Seite `AB`, um den Berührpunkt `x3` zu markieren.

> tool = intersection
> construct = intersection(obj1="L3", obj2="AB")

## 10. Inkreis zeichnen

Wähle das Werkzeug **Kreis** und zeichne den Inkreis um den Inkreismittelpunkt
`x2` durch den Berührpunkt `x3`. Beachte, dass er alle drei Seiten des
Dreiecks `ABC` berührt.

> tool = circle
> add = circle(center="x2", point="x3")
> output

## 11. Verbleibende Hilfslinien ausblenden

Blende die Winkelhalbierenden (`r1`, `r2`) und das gefällte Lot (`L3`) aus,
sodass nur das Dreieck `ABC`, sein Umkreis und sein Inkreis sichtbar bleiben.

> hide_intermediates(r1)
> hide_intermediates(r2)
> hide_intermediates(L3)

## 12. Tutorial abgeschlossen

Jedes Dreieck hat einen Inkreis. Ob es einen Umkreis hat, hängt von der
Geometrie ab: In der euklidischen Geometrie schneiden sich die
Mittelsenkrechten jedes Dreiecks in einem Umkreismittelpunkt; in der
hyperbolischen Geometrie schneiden sie sich möglicherweise nicht, wenn die
Eckpunkte zu weit auseinander liegen; in der sphärischen Geometrie schneiden
sich Großkreise immer in Antipodenpaaren, sodass jedes sphärische Dreieck
einen Umkreis hat.

> ok
