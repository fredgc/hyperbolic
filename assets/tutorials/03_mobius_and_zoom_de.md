# 3. Transformationen, Schwenken & Zoomen

:::hyperbolic
Vergleiche hyperbolische Möbius-Verschiebungen (Isometrien, die Längen und
Winkel erhalten) mit euklidischem Schwenken und Zoomen.
:::
:::euclidean
Erkunde Schwenken und Zoomen in der euklidischen Ebene und vergleiche
Winkelmessungen zwischen den Geometrien.
:::
:::spherical
Vergleiche 3D-Kugelrotationen (Isometrien, die Längen und Winkel erhalten) mit
dem Zoomen auf der Einheitskugel.
:::

## 1. Ein Dreieck

Wir beginnen mit einem Dreieck `ABC` aus drei geodätischen Strecken. Klicke
auf Weiter.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.55, y=0.0), point(name="C", x=0.25, y=0.45), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Einen Innenwinkel messen

Wähle das Werkzeug **Winkel** und klicke auf `A`, dann auf `B` und dann auf
`C`, um den Winkel `ABC` zu messen. Beachte, dass dasselbe Dreieck in jeder
Geometrie **unterschiedliche Winkelmaße** liefert: am größten in der
sphärischen, mittelgroß in der euklidischen und am kleinsten in der
hyperbolischen Geometrie.

> tool = measureAngle
> add = angle(p1="A", vertex="B", p2="C")

## 3. Eckpunkt B mit Möbius-Verschiebung zentrieren

Wechsle zu **Möbius-Verschiebung** und ziehe `B` in Richtung des Zentrums der
Scheibe. Beachte, dass sich das Winkelmaß **nicht** ändert, wenn wir eine
Möbius-Transformation anwenden — sie verändert nur das Erscheinungsbild des
Dreiecks in der Poincaré-Scheibe, weil Möbius-Transformationen hyperbolische
Isometrien sind.

> tool = moveDisk
> move_disk(target="B", tol=0.2)

## 4. Mit Schwenken & Zoomen heranzoomen

:::hyperbolic
Wechsle zu **Schwenken & Zoomen** und zoome auf mindestens `2.0x` heran. Aus
der Nähe erscheinen kleine hyperbolische Bereiche fast euklidisch — während
die Kanten des Dreiecks in größerem Maßstab (herausgezoomt) deutlich gekrümmt
aussehen.
:::
:::euclidean
Wechsle zu **Schwenken & Zoomen** und zoome auf mindestens `2.0x` heran. In der
euklidischen Geometrie bleiben gerade Linien bei jeder Zoomstufe gerade.
:::
:::spherical
Wechsle zu **3D Drehen & Zoomen** und zoome auf mindestens `2.0x` heran. Aus
der Nähe sehen kleine sphärische Bereiche fast flach aus — während sich die
Großkreiskanten beim Herauszoomen oder Drehen nach außen krümmen. Das Drehen
der Kugel erhält alle Abstände und Winkel.
:::

> tool = panZoom
> zoom >= 2.0

## 5. Ansicht zurücksetzen

Öffne das Menü **Navigieren** in der Symbolleiste und wähle **Ansicht
zurücksetzen** (oder drücke **Pos1**), um zur Standardansicht zurückzukehren.

> reset_view

## 6. Tutorial abgeschlossen

:::hyperbolic
Du hast Möbius-Verschiebungen (hyperbolische Isometrien, die Winkel und Längen
erhalten und nur das Bildschirmbild verändern) mit euklidischem Schwenken und
Zoomen verglichen. Klicke auf **Fertig**, um das Tutorial abzuschließen.
:::
:::euclidean
Du hast Schwenken, Zoomen und Winkelmessung in der euklidischen Ebene
erkundet. Versuche, die Geometrie unter **Menü -> Geometrie** zu wechseln, um
dasselbe Dreieck zu vergleichen! Klicke auf **Fertig**, um das Tutorial
abzuschließen.
:::
:::spherical
Du hast 3D-Rotation, Zoom und Winkelmessung auf der Einheitskugel erkundet.
Wie die Möbius-Verschiebung in der hyperbolischen Geometrie erhält das Drehen
der Kugel alle Längen und Winkel. Klicke auf **Fertig**, um das Tutorial
abzuschließen.
:::

> ok
