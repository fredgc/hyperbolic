# 14. Saccheri-Viereck

Konstruiere ein Saccheri-Viereck mit rechten Basiswinkeln und gleich langen
Schenkeln, miss beide Gipfelwinkel in Grad und bilde ihre Summe. Die
Gipfelwinkel hängen von der verwendeten Geometrie ab: echt kleiner als
$90^\circ$ (Summe $< 180^\circ$) in der hyperbolischen, gleich $90^\circ$
(Summe $= 180^\circ$) in der euklidischen und echt größer als $90^\circ$
(Summe $> 180^\circ$) in der sphärischen Geometrie.

## 1. Grundstrecke AB einrichten

Wir beginnen mit der Grundstrecke `AB`. Klicke auf Weiter.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Senkrechten in A und B errichten

Wähle das Werkzeug **Senkrechte** und konstruiere Senkrechten zu `AB` in `A`
(`L1`) und in `B` (`L2`).

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Einen Gipfelpunkt auf der ersten Senkrechten setzen

Wähle das Werkzeug **Punkt auf Objekt** und klicke auf die Senkrechte `L1`
oberhalb von `A`, um einen gebundenen Punkt `p1` zu setzen.

> tool = pointOnLine
> add = point(on="L1")

## 4. Schenkellänge A bis p1 messen

Wähle das Werkzeug **Abstand** und klicke zuerst auf `A`, dann auf `p1`, um die
Schenkellänge `A-p1 = d(A, p1)` zu messen.

> tool = measureDistance
> add = distance(p1="A", p2="p1")

## 5. Schenkellänge nach B übertragen

Wähle das Werkzeug **Kreis (Radius)**, klicke auf `B` und wähle `A-p1` im
Bereich Parameter aus, um den Kreis `C1` mit Radius `d(A, p1)` zu zeichnen.

> tool = circleRadius
> add = circle(center="B", radius="A-p1")

## 6. Den zweiten Gipfelpunkt markieren

Wähle das Werkzeug **Schnittpunkt** und schneide den Kreis `C1` mit der
Senkrechten `L2`, um die beiden Schnittpunkte (`x1` und `x2`) im gleichen
Abstand zu `B` zu markieren. Im nächsten Schritt verwendest du den Punkt
**oberhalb** von `AB` (auf derselben Seite wie `p1`).

> tool = intersection
> construct = intersection(obj1="C1", obj2="L2")

## 7. Die Gipfelstrecke verbinden

Wähle das Werkzeug **Strecke** und verbinde `p1` mit dem Schnittpunkt (`x1`
oder `x2`) auf derselben Seite von `AB` wie `p1`, um den Gipfel des
Saccheri-Vierecks zu bilden.

> tool = segment
> add = segment(p1="p1", p2="x1|x2")
> output

## 8. Beide Gipfelwinkel in Grad messen

Wähle das Werkzeug **Winkel**, um beide Gipfelwinkel zu messen:

1. Klicke auf `A`, dann auf `p1`, dann auf den zweiten Gipfelpunkt (`x1` oder
   `x2`), um `α 1` zu messen.

2. Klicke auf `p1`, dann auf denselben Gipfelpunkt (`x1` oder `x2`), dann auf
   `B`, um `α 2` zu messen.

Klicke anschließend auf die Einheit `rad` neben `α 1` und `α 2` im Bereich
Parameter, um beide in Grad (`°`) anzuzeigen. Beachte, dass die beiden
Gipfelwinkel gleich groß sind.

> tool = measureAngle
> add = angle(p1="A", vertex="p1", p2="x1|x2")
> add = angle(p1="p1", vertex="x1|x2", p2="B")
> unit = "α 1" -> deg
> unit = "α 2" -> deg

## 9. Die Gipfelwinkel summieren

Wähle **Zahlen summieren** aus dem Menü Messen, klicke sowohl `α 1` als auch
`α 2` im Bereich Parameter an und klicke auf **Fertig**. Da beide Gipfelwinkel
in Grad angegeben sind, wird `sum1` in Grad angezeigt. Der Wert von `sum1`
hängt von der verwendeten Geometrie ab:

- In der **hyperbolischen** Geometrie ist `sum1` echt kleiner als $180^\circ$.

- In der **euklidischen** Geometrie ist `sum1` gleich $180^\circ$.

- In der **sphärischen** Geometrie ist `sum1` echt größer als $180^\circ$.

> tool = sumNumbers
> add = sum(numbers="α 1,α 2")
> output

## 10. Tutorial abgeschlossen

Du hast ein Saccheri-Viereck konstruiert und seine gleichen Gipfelwinkel in
Grad gemessen. Ziehe `p1` entlang `L1` und beobachte, wie sich `α 1`, `α 2`
und `sum1` aktualisieren: In der hyperbolischen Geometrie bleiben die
Gipfelwinkel spitz ($< 90^\circ$, Summe $< 180^\circ$), in der euklidischen
bleiben sie recht ($= 90^\circ$, Summe $= 180^\circ$) und in der sphärischen
sind sie bei kleinen Schenkeln stumpf ($> 90^\circ$, Summe $> 180^\circ$).

> ok
