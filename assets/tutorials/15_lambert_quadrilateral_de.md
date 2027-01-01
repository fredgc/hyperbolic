# 15. Lambert-Viereck

Konstruiere ein Lambert-Viereck (ein Viereck mit drei rechten Winkeln) und miss
seinen vierten Winkel in Grad. Der vierte Winkel hängt von der Geometrie ab:
echt spitz ($< 90^\circ$) in der hyperbolischen, genau $90^\circ$ in der
euklidischen und echt stumpf ($> 90^\circ$) in der sphärischen Geometrie.

## 1. Grundstrecke AB einrichten

Wir beginnen mit der Grundstrecke `AB`. Klicke auf Weiter.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Senkrechten in A und B errichten

Wähle das Werkzeug **Senkrechte** und konstruiere Senkrechten zu `AB` in `A`
(`L1`) und in `B` (`L2`). Diese bilden die ersten beiden rechten Winkel bei `A`
und `B`.

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Einen Punkt auf der ersten Senkrechten setzen

Wähle das Werkzeug **Punkt auf Objekt** und klicke auf die Senkrechte `L1`
etwas oberhalb von `A` (in der Nähe von `(-0.25, 0.0)`), um einen gebundenen
Punkt `p1` zu setzen.

> tool = pointOnLine
> add = point(on="L1")

## 4. Den dritten rechten Winkel in p1 errichten

Wähle das Werkzeug **Senkrechte** und konstruiere die Gerade `L3` senkrecht zu
`L1` durch `p1`. Dies erzeugt den dritten rechten Winkel des Lambert-Vierecks.

> tool = perpendicular
> construct = perpendicular(line="L1", point="p1")

## 5. Den vierten Eckpunkt markieren

Wähle das Werkzeug **Schnittpunkt** und schneide `L3` mit `L2`, um den vierten
Eckpunkt `x1` zu markieren. (In der hyperbolischen Geometrie werden `L3` und
`L2` überparallel und schneiden sich nicht mehr, wenn `p1` zu weit von `AB`
weggezogen wird.)

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> output

## 6. Den vierten Winkel in Grad messen

Wähle das Werkzeug **Winkel** und klicke auf `p1`, dann auf `x1` und dann auf
`B`, um den vierten Winkel `α 1` zu messen. Klicke anschließend auf die Einheit
`rad` neben `α 1` im Bereich Parameter, um sie auf Grad (`°`) umzustellen.
Beachte, wie der vierte Winkel von der Geometrie abhängt: echt kleiner als
$90^\circ$ in der hyperbolischen, gleich $90^\circ$ in der euklidischen (ein
Rechteck) und echt größer als $90^\circ$ in der sphärischen Geometrie.

> tool = measureAngle
> add = angle(p1="p1", vertex="x1", p2="B")
> unit = "α 1" -> deg
> output

## 7. Tutorial abgeschlossen

Ein Viereck mit drei rechten Winkeln (ein Lambert-Viereck) offenbart die
Geometrie des Raumes:

- In der **hyperbolischen** Geometrie existieren keine Rechtecke — der vierte
  Winkel ist immer spitz ($< 90^\circ$).

- In der **euklidischen** Geometrie beträgt der vierte Winkel immer $90^\circ$
  (ein Rechteck).

- In der **sphärischen** Geometrie existieren keine Rechtecke — der vierte
  Winkel ist bei kleinen Vierecken stumpf ($> 90^\circ$).

Teilt man ein beliebiges Saccheri-Viereck entlang der Mittelsenkrechten seiner
Grundseite, entstehen zwei kongruente Lambert-Vierecke.

> ok
