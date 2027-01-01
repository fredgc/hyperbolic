# 12. Parallelen (Euklids fünftes Postulat)

Erkunde Euklids Parallelenpostulat in allen drei Geometrien, indem du ein Lot
auf eine Gerade `L` fällst, eine zweite Senkrechte `L2` durch `P` errichtest
und eine zweite Gerade `PQ` durch `P` drehst.

## 1. Gerade L und äußeren Punkt P einrichten

Wir beginnen mit der Geraden `L` (durch `A` und `B`), einem äußeren Punkt `P`
und einem Steuerpunkt `Q`. Klicke auf Weiter.

> reset
> setup: point(name="A", x=-0.4, y=-0.2), point(name="B", x=0.4, y=-0.2), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35), point(name="Q", x=0.45, y=0.15)
> ok

## 2. Lot von P auf L fällen

Wähle das Werkzeug **Senkrechte** und konstruiere die Gerade `L1` durch `P`
senkrecht zu `L`.

> tool = perpendicular
> construct = perpendicular(line="L", point="P")

## 3. Senkrechte zu L1 in P errichten

Konstruiere weiterhin mit dem Werkzeug **Senkrechte** die Gerade `L2` senkrecht
zu `L1` in `P`. Vergleiche, wie `L2` zu `L` liegt:

- In der **euklidischen** Geometrie ist `L2` die eindeutige Parallele zu `L`
  durch `P`.

- In der **hyperbolischen** Geometrie schneidet `L2` die Gerade `L` nicht (sie
  ist überparallel zu `L`).

- In der **sphärischen** Geometrie schneidet `L2` die Gerade `L` weiterhin in
  zwei Antipodenpunkten (zoome heraus oder drehe die Kugel, um sie zu sehen).

> tool = perpendicular
> construct = perpendicular(line="L1", point="P")
> output

## 4. Eine geneigte Gerade durch P zeichnen

Wähle das Werkzeug **Gerade** und zeichne die Gerade `PQ` durch `P` und `Q`.

> tool = line
> add = line(p1="P", p2="Q")
> output

## 5. PQ durch Ziehen von Q drehen

Wechsle zum Werkzeug **Auswählen** und ziehe `Q` in Richtung `(0.45, 0.3)`
(näher an `L2`), um den Winkel zwischen `PQ` und `L2` zu ändern. Beobachte, ob
`PQ` die Gerade `L` schneidet:

- In der **euklidischen** Geometrie schneidet `PQ` die Gerade `L` bei jedem
  Winkel außer genau bei `L2`.

- In der **hyperbolischen** Geometrie schneidet `PQ` die Gerade `L` in einem
  ganzen Winkelbereich um `L2` nicht — unendlich viele Geraden durch `P`
  verfehlen `L`.

- In der **sphärischen** Geometrie schneidet jeder Großkreis durch `P` die
  Gerade `L`, daher gibt es keine parallelen Geraden.

> tool = select
> drag = Q(x=0.45, y=0.3, tol=0.15)

## 6. Tutorial abgeschlossen

Die Anzahl der Parallelen zu `L` durch `P` unterscheidet die drei Geometrien:

- **Euklidisch:** Genau **eine** Parallele (`L2`).

- **Hyperbolisch:** **Unendlich viele** Parallelen in einem Winkelbereich um
  `L2` (begrenzt durch die beiden Grenzparallelen).

- **Sphärisch:** **Null** Parallelen — jedes Paar verschiedener Großkreise
  schneidet sich.

> ok
