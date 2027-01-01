# 2. Abstand & der Rand des Universums

Erkunde, wie Abstände in dieser Geometrie funktionieren.

## 1. Punkte einrichten

Wir beginnen mit Punkt `A` im Zentrum `(0, 0)` und Punkt `B` bei `(0.4, 0)`.
Klicke auf Weiter.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.4, y=0.0)
> ok

## 2. Abstand messen

Wähle das Werkzeug **Abstand** und klicke zuerst auf `A`, dann auf `B`, um den
Abstand `A-B` zwischen ihnen zu messen.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. A-B in R umbenennen

Wähle `A-B` im Bereich Parameter aus und benenne es mithilfe des Namensfelds in
der Symbolleiste in `R` um.

> rename = A-B -> R

## 4. Punkt B verschieben

Wechsle zu **Auswählen** und ziehe `B` in Richtung `(0.85, 0.0)`. Beobachte,
wie sich `R` ändert.

> tool = select
> drag = B(x=0.85, y=0.0, tol=0.2)

## 5. Abstandsregler anpassen

Wähle `R` im Bereich Parameter aus und stelle den Schieberegler auf `2.0` ein.
Beachte, wie sich die Punkte bewegen, damit ihr Abstand `R` entspricht.

> select = R
> slider = R(val=2.0, tol=0.2)

## 6. Maximalwert erhöhen

Klicke mit der rechten Maustaste oder tippe doppelt auf das rechte Ende des
Schiebereglers (oder rechtsklicke auf `R` im Bereich Parameter) und setze
**Max** auf mindestens `15.0`. Versuche dann, `R` in Richtung des neuen
Maximums zu schieben. (Auf der Kugel bleibt `R` weiterhin bei $\pi$ begrenzt.)

> limit = R(max >= 15.0)

## 7. Tutorial abgeschlossen

:::hyperbolic
In der Poincaré-Scheibe ist der Randkreis im hyperbolischen Abstand unendlich
weit entfernt, obwohl er den euklidischen Radius 1 hat. In dieser Simulation
kannst du einen Punkt jedoch nicht ganz bis zum Rand bewegen — Punkte werden
knapp innerhalb des Einheitskreises begrenzt, was den maximal simulierten
Abstand beschränkt.
:::
:::euclidean
In der euklidischen Geometrie gibt es keinen Rand. Du kannst den Abstand so
groß machen, wie es die Numerik des Computers zulässt. In dieser Simulation
verwenden wir Gleitkommazahlen, die einen Maximalwert haben.
:::
:::spherical
Auf der Einheitskugel gibt es keinen Rand, aber es gibt einen maximalen
Abstand. Am weitesten von B entfernt ist der Antipodenpunkt, der $\pi$
entfernt ist.
:::

> ok
