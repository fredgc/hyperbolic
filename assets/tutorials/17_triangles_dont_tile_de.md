# 17. Parkettieren Dreiecke die Ebene?

Konstruiere einen Ring aus sechs gleichseitigen Dreiecken um einen gemeinsamen
Eckpunkt, um zu sehen, ob sie in jeder Geometrie volle $360^\circ$ schließen —
und was passiert, wenn man sie verkleinert.

## 1. Zentrum A und Radiuspunkt B einrichten

Wir beginnen mit einem zentralen Eckpunkt `A` im Ursprung und einem zweiten
Eckpunkt `B` in der Nähe von `(0.65, 0.0)`, verbunden durch die Strecke `AB`.
Klicke auf Weiter.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.65, y=0.0), line(name="", p1="A", p2="B", style="segment")
> ok

## 2. Das erste gleichseitige Dreieck konstruieren

Wähle das Werkzeug **Gleichseitiges △** aus dem Menü Konstruieren und klicke
zuerst auf `A`, dann auf `B`, um das erste gleichseitige Dreieck (`ABp1`) zu
konstruieren.

> tool = equilateralTriangle
> construct = equilateral_triangle(p1="A", p2="B")

## 3. Fünf weitere Dreiecke um A anlegen

Verwende weiterhin das Werkzeug **Gleichseitiges △**, um fünf weitere
gleichseitige Dreiecke um den gemeinsamen Eckpunkt `A` anzufügen, die jeweils
eine Kante mit dem vorherigen Dreieck teilen:

1. Klicke auf `A`, dann auf `p1` (erzeugt `p2`).

2. Klicke auf `A`, dann auf `p2` (erzeugt `p3`).

3. Klicke auf `A`, dann auf `p3` (erzeugt `p4`).

4. Klicke auf `A`, dann auf `p4` (erzeugt `p5`).

5. Klicke auf `A`, dann auf `p5` (erzeugt `p6`).

Beobachte, ob zwischen dem sechsten Dreieck und der Strecke `AB` eine Lücke
entsteht, ob es genau passt oder ob es sich überlappt!

> construct = equilateral_triangle(p1="A", p2="p1")
> construct = equilateral_triangle(p1="A", p2="p2")
> construct = equilateral_triangle(p1="A", p2="p3")
> construct = equilateral_triangle(p1="A", p2="p4")
> construct = equilateral_triangle(p1="A", p2="p5")

## 4. Einen Scheitelwinkel in Grad messen

Wähle das Werkzeug **Winkel** und klicke auf `p1`, `A`, `p2`, um den
Scheitelwinkel `α 1` eines gleichseitigen Dreiecks zu messen. Klicke dann auf
die Einheit `rad` neben `α 1` im Bereich Parameter, um ihn in Grad (`°`)
anzuzeigen. Beachte, wie `α 1` in deiner aktuellen Geometrie im Vergleich zu
$60^\circ$ liegt: kleiner als $60^\circ$ in der hyperbolischen, gleich
$60^\circ$ in der euklidischen und größer als $60^\circ$ in der sphärischen
Geometrie.

> tool = measureAngle
> add = angle(p1="p1", vertex="A", p2="p2")
> unit = "α 1" -> deg

## 5. Die Dreiecke verkleinern

Wechsle zum Werkzeug **Auswählen** und ziehe `B` näher an `A` (in die Nähe von
`(0.15, 0.0)`). Da alle sechs Dreiecke von `AB` abhängen, schrumpfen sie alle
zusammen. Beobachte, wie sich `α 1` an $60^\circ$ annähert und die Lücke oder
Überlappung fast verschwindet — in allen drei Geometrien verhalten sich kleine
Dreiecke fast wie euklidische!

> tool = select
> drag = B(x=0.15, y=0.0, tol=0.12)

## 6. Tutorial abgeschlossen

Ob sechs gleichseitige Dreiecke um einen Eckpunkt parkettieren, hängt von der
Geometrie ab:

- In der **hyperbolischen** Geometrie ist jeder Winkel echt kleiner als
  $60^\circ$, sodass sechs Dreiecke eine Lücke lassen. Wenn du sie groß genug
  machst, sodass der Winkel $360^\circ / 7 \approx 51.43^\circ$ erreicht,
  passen **sieben** um einen einzigen Eckpunkt.

- In der **euklidischen** Geometrie beträgt jeder Winkel genau $60^\circ$,
  sodass sechs Dreiecke lückenlos um einen Eckpunkt passen
  ($6 \times 60^\circ = 360^\circ$).

- In der **sphärischen** Geometrie ist jeder Winkel echt größer als $60^\circ$,
  sodass sich sechs überlappen. Nur weniger als sechs passen um einen Eckpunkt
  (wodurch Tetraeder, Oktaeder und Ikosaeder entstehen).

> ok
