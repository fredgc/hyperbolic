# 13. Gemeinsame Senkrechte von Überparallelen

:::euclidean
Dieses Tutorial funktioniert nur in der hyperbolischen Geometrie (euklidische
Geraden sind niemals überparallel).
:::
:::spherical
Dieses Tutorial funktioniert nur in der hyperbolischen Geometrie (verschiedene
Großkreise schneiden sich immer).
:::
:::hyperbolic
Konstruiere die eindeutige Geodäte, die senkrecht auf zwei beliebigen (nicht
symmetrischen) überparallelen hyperbolischen Geraden steht, mithilfe von
Hilberts allgemeiner Zirkel-und-Lineal-Konstruktion.

## 1. Zwei asymmetrische überparallele Geraden einrichten

Wir beginnen mit zwei überparallelen Geraden: `L1` (durch `A` und `B`) und `L2`
(durch `P` und `Q`). Beachte, dass `A` näher an `L2` liegt als `B`, sodass die
beiden Geraden nicht symmetrisch sind. Klicke auf Weiter.

> reset
> setup: point(name="A", x=-0.45, y=0.25), point(name="B", x=0.45, y=0.45), line(name="L1", p1="A", p2="B"), point(name="P", x=-0.5, y=0.0, hidden=true), point(name="Q", x=0.5, y=0.0, hidden=true), line(name="L2", p1="P", p2="Q")
> ok

## 2. Lote von A und B auf L2 fällen

Wähle das Werkzeug **Senkrechte** und fälle Lote von `A` (`L3`) und `B` (`L4`)
auf `L2`.

> tool = perpendicular
> construct = perpendicular(line="L2", point="A")
> construct = perpendicular(line="L2", point="B")

## 3. Die Lotfußpunkte markieren

Wähle das Werkzeug **Schnittpunkt** und schneide `L3` mit `L2` (Fußpunkt `x1`)
und `L4` mit `L2` (Fußpunkt `x2`).

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> construct = intersection(obj1="L4", obj2="L2")

## 4. Abstand von A nach x1 messen

Wähle das Werkzeug **Abstand** und klicke zuerst auf `A`, dann auf `x1`, um
`A-x1 = d(A, x1)` zu messen.

> tool = measureDistance
> add = distance(p1="A", p2="x1")

## 5. Abstand A-x1 auf L4 übertragen

Wähle **Kreis (Radius)**, klicke auf `x2` und wähle `A-x1`, um den Kreis `C1`
mit Radius `d(A, x1)` zu zeichnen.

> tool = circleRadius
> add = circle(center="x2", radius="A-x1")

## 6. Punkt C in gleicher Höhe auf L4 markieren

Wähle das Werkzeug **Schnittpunkt** und schneide `C1` mit `L4`, um `x3` und
`x4` zu markieren. Der Punkt auf derselben Seite von `L2` wie `B` hat denselben
Abstand zu `L2` wie `A`.

> tool = intersection
> construct = intersection(obj1="C1", obj2="L4")

## 7. C1 und den ungenutzten Schnittpunkt ausblenden (optional)

Du benötigst weder den Kreis `C1` noch den unteren Schnittpunkt auf `L4` (den
auf der gegenüberliegenden Seite von `L2` zu `B`). Du kannst sie über die
Liste **Objekte** (Augensymbol) ausblenden, auf **Für mich erledigen** klicken
oder auf **Weiter** klicken, um sie sichtbar zu lassen.

> optional_hide = C1, other_side(x3|x4, L2, B)

## 8. Referenzkreis um A zeichnen

Um `L1` entlang `L2` von `x1` nach `x2` zu verschieben, wähle das Werkzeug
**Kreis** und zeichne den Kreis `C2` um `A` durch `x1`.

> tool = circle
> add = circle(center="A", point="x1")

## 9. C2 mit L1 schneiden

Wähle das Werkzeug **Schnittpunkt** und schneide `C2` mit `L1`, um `x5` und
`x6` zu markieren.

> tool = intersection
> construct = intersection(obj1="C2", obj2="L1")

## 10. Das erste Referenzdreieck zeichnen

Um den Winkel zwischen `L3` und `L1` zu `x4` auf `L4` zu kopieren, bauen wir
ein kongruentes Dreieck nach **SSS** (Seite-Seite-Seite): Das Kopieren aller
drei Seitenlängen garantiert, dass auch die Winkel übereinstimmen.

Die Punkte `A`, `x1` und `x5` haben bereits zwei Seiten auf `L3` und `L1`.
Wähle das Werkzeug **Strecke** und verbinde `x1` mit `x5`, um das Dreieck
`△A x1 x5` zu schließen.

> tool = segment
> add = segment(p1="x1", p2="x5")

## 11. Die Winkelsehne messen

Wähle das Werkzeug **Abstand** und klicke zuerst auf `x1`, dann auf `x5`, um
die dritte Seite `x1-x5 = d(x1, x5)` zu messen.

> tool = measureDistance
> add = distance(p1="x1", p2="x5")

## 12. Passenden Kreis um x4 zeichnen

Nun konstruieren wir das kongruente Dreieck `△x4 x2 x7` bei `x4`. Die erste
Seite `x4-x2` stimmt bereits mit `A-x1` überein (aus dem Kreis `C1`).

Wähle das Werkzeug **Kreis** und zeichne den Kreis `C3` um `x4` (den
Schnittpunkt auf derselben Seite von `L2` wie `B`) durch `x2` (mit passendem
Radius `A-x1 = A-x5`).

> tool = circle
> add = circle(center="x4", point="x2")

## 13. Die Winkelsehne auf x2 übertragen

Wähle **Kreis (Radius)**, klicke auf `x2` und wähle `x1-x5`, um den Kreis `C4`
zu zeichnen. Dies überträgt die dritte Seite (Sehnenlänge `x1-x5`) auf `x2`.

> tool = circleRadius
> add = circle(center="x2", radius="x1-x5")

## 14. C3 und C4 schneiden

Wähle das Werkzeug **Schnittpunkt** und schneide `C3` mit `C4` (`x7` und `x8`).
Der Schnittpunkt auf der rechten Seite von `L4` (`x7`) ist der dritte Eckpunkt
unseres kopierten Dreiecks.

> tool = intersection
> construct = intersection(obj1="C3", obj2="C4")

## 15. Das zweite Dreieck zeichnen

Wähle das Werkzeug **Strecke** und verbinde `x2` mit `x7`, um das Dreieck
`△x4 x2 x7` zu schließen (wobei `x4-x2` auf `L4` liegt und `x4-x7` als
Nächstes ergänzt wird).

Alle drei Seitenpaare sind gleich lang:

- `d(x4, x2) = d(A, x1)` (aus `C1`).

- `d(x4, x7) = d(A, x5)` (aus `C3` und `C2`, beide haben den Radius `A-x1`).

- `d(x2, x7) = d(x1, x5)` (aus `C4`).

Somit gilt `△x4 x2 x7 ≅ △A x1 x5` nach **SSS**. Weil entsprechende Stücke
kongruenter Dreiecke gleich sind, stimmen auch die Winkel überein —
insbesondere `∠x2 x4 x7 = ∠x1 A x5`.

> tool = segment
> add = segment(p1="x2", p2="x7")

## 16. Die verschobene Gerade zeichnen

Wähle das Werkzeug **Gerade** und zeichne die Gerade `L5` durch `x4` und `x7`
(den Schnittpunkt auf der rechten Seite von `L4`, entsprechend `x5`). Achte
darauf, `x7` auf der **rechten** Seite von `L4` zu wählen — `x8` auf der linken
Seite spiegelt `L1`, statt es zu verschieben.

Weil `x4` denselben Abstand zu `L2` hat wie `A` und `∠x2 x4 x7 = ∠x1 A x5` aus
unseren kongruenten Dreiecken gilt, ist `L5` die entlang `L2` starr
verschobene Gerade `L1`.

> tool = line
> add = line(p1="x4", p2="x7")

## 17. Ungenutzte Kreise und Punkte ausblenden (optional)

Du benötigst die Kreise `C2`, `C3` und `C4` sowie die beiden ungenutzten
Schnittpunkte (`x6` und `x8`) nicht mehr. Du kannst sie über die Liste
**Objekte** ausblenden, auf **Für mich erledigen** klicken oder auf **Weiter**
klicken, um sie sichtbar zu lassen.

> optional_hide = C2, C3, C4, farthest(x5|x6, B), closest(x7|x8, A)

## 18. Die verschobene Gerade mit L1 schneiden

Wähle das Werkzeug **Schnittpunkt** und schneide `L5` mit `L1`, um den Punkt
`x9` zu finden.

> tool = intersection
> construct = intersection(obj1="L5", obj2="L1")

## 19. Abstand von x4 nach x9 messen

Wähle das Werkzeug **Abstand** und klicke zuerst auf `x4`, dann auf `x9`, um
`x4-x9` zu messen.

> tool = measureDistance
> add = distance(p1="x4", p2="x9")

## 20. x4-x9 entlang L1 von A aus übertragen

Wähle **Kreis (Radius)**, klicke auf `A` und wähle `x4-x9`, um den Kreis `C5`
zu zeichnen.

> tool = circleRadius
> add = circle(center="A", radius="x4-x9")

## 21. Den gleich weit entfernten Partnerpunkt auf L1 markieren

Wähle das Werkzeug **Schnittpunkt** und schneide `C5` mit `L1`, um `x10` und
`x11` zu markieren. Da `L5` die entlang `L2` starr verschobene Gerade `L1` ist,
ist der Schnittpunkt auf der **linken** Seite von `A` (entsprechend der Seite
von `x4`, auf der `x9` liegt) ein anderer Punkt in exakt demselben
hyperbolischen Abstand zu `L2` wie `x9`.

> tool = intersection
> construct = intersection(obj1="C5", obj2="L1")

## 22. C5 und den ungenutzten Schnittpunkt ausblenden (optional)

Du benötigst weder den Kreis `C5` noch den Schnittpunkt auf `L1`, der näher an
`x9` liegt. (Nur der weiter entfernte Schnittpunkt auf der **linken** Seite von
`A` wird für den letzten Schritt benötigt.) Du kannst sie über die Liste
**Objekte** ausblenden, auf **Für mich erledigen** klicken oder auf **Weiter**
klicken, um sie sichtbar zu lassen.

> optional_hide = C5, closest(x10|x11, x9)

## 23. Die gemeinsame Senkrechte konstruieren

Wähle das Werkzeug **Mittelsenkrechte** und klicke `x9` sowie seinen gleich
weit entfernten Partnerpunkt auf der linken Seite von `A` (`x10` oder `x11`)
an. Weil diese beiden Punkte denselben hyperbolischen Abstand zu `L2` haben,
trifft ihre Mittelsenkrechte sowohl `L1` als auch `L2` im rechten Winkel — sie
ist die eindeutige gemeinsame Senkrechte.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x9", p2="farthest(x10|x11, x9)")
> output

## 24. Tutorial abgeschlossen

Selbst für zwei beliebige, asymmetrische überparallele Geraden erzeugt das
Verschieben einer Geraden entlang der anderen ein Punktepaar auf `L1` mit
gleichem Abstand zu `L2`, und ihre Mittelsenkrechte ist die eindeutige
gemeinsame Senkrechte.

> ok
:::

:::euclidean
Dieses Tutorial funktioniert nur in der hyperbolischen Geometrie.

In der euklidischen Geometrie schneiden sich zwei Geraden entweder oder sind
überall parallel (niemals überparallel), daher ist Hilberts Konstruktion nicht
anwendbar. Wechsle unter **Menü -> Geometrie** zu **Hyperbolisch**, um dieses
Tutorial auszuführen.

## 1. Nur hyperbolische Geometrie

Dieses Tutorial funktioniert nur in der hyperbolischen Geometrie. Wechsle unter
**Menü -> Geometrie** zu **Hyperbolisch** oder klicke auf **Fertig**, um das
Tutorial zu beenden.

> ok
:::

:::spherical
Dieses Tutorial funktioniert nur in der hyperbolischen Geometrie.

In der sphärischen Geometrie schneiden sich je zwei verschiedene Großkreise
immer, daher existieren keine überparallelen Geraden. Wechsle unter
**Menü -> Geometrie** zu **Hyperbolisch**, um dieses Tutorial auszuführen.

## 1. Nur hyperbolische Geometrie

Dieses Tutorial funktioniert nur in der hyperbolischen Geometrie. Wechsle unter
**Menü -> Geometrie** zu **Hyperbolisch** oder klicke auf **Fertig**, um das
Tutorial zu beenden.

> ok
:::
