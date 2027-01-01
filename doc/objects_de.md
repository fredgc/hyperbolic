---
title: Objekte & Objektliste
---

Jede Konstruktion besteht aus vier Objekttypen: **Punkte**, **Geraden**
(vollständige Geraden, Strahlen und Strecken), **Kreise** und **Zahlen**.

## Bedeutung der Objekte in jeder Geometrie

| Objekt      | Euklidisch                   | Sphärisch                          | Hyperbolisch                        |
| ----------- | ---------------------------- | ---------------------------------- | ----------------------------------- |
| **Punkt**   | $(x, y)$ in der Ebene        | Einheitsvektor $(x, y, z)$         | Punkt in der Scheibe $|z|<1$        |
| **Gerade**  | Unendliche gerade Linie      | Vollständiger Großkreis            | Orthogonaler Bogen / Durchmesser    |
| **Strahl**  | Halbgerade ab Startpunkt     | Halber Großkreis ab Startpunkt     | Bogen / Durchmesser zu idealem Ende |
| **Strecke** | Endliche gerade Strecke      | Kürzerer Großkreisbogen            | Endlicher Geodätenbogen             |
| **Kreis**   | Euklidischer Kreis           | Ort konstanter Bogenlänge          | Eukl. Kreis, verschobenes Zentrum   |
| **Winkel**  | Standardwinkel in der Ebene  | Winkel zw. Großkreistangenten      | Konformer Winkel zw. Tangenten      |
| **Abstand** | $2\times$ euklidische Länge  | Großkreisbogenlänge (max. $\pi$)   | Hyperbolische Metrik (unbeschränkt) |

## Der Dialog Objektliste

Öffne die Schaltfläche **Objekte** oben rechts, um jedes Objekt der aktuellen
Zeichnung zu prüfen und zu bearbeiten. Jede Zeile enthält:

* **Farbsymbol (links)**: Klicke auf das Symbol des Objekts, um ein Popup-Menü
  zu öffnen und seine Palettenfarbe zu ändern (unterstützt
  Rückgängig/Wiederholen).

* **Bearbeitbarer Name**: Klicke auf den Namen, um das Objekt direkt
  umzubenennen.

* **Kurzinfo beim Überfahren**: Fahre mit dem Mauszeiger über eine Zeile, um zu
  sehen, wie das Objekt erstellt wurde (z. B. *„Schnittpunkt von L1 und L2“*,
  *„Strecke durch P und Q“* oder *„Kreis um A durch B“*).

* **Undefiniert-Anzeige (`link_off`)**: Erscheint neben einem Schnittpunkt,
  wenn sich seine definierenden Objekte in der aktuellen Geometrie nicht mehr
  schneiden (z. B. nach einem Geometriewechsel).

* **Ein- / Ausblenden (Augensymbol)**: Schalte die Sichtbarkeit um, ohne
  abhängige Objekte zu löschen. Ausgeblendete Hilfsobjekte bleiben als
  Constraints aktiv.

* **Sperren / Entsperren (Schloss-Symbol)**: Fixiere Position oder Wert eines
  Objekts. Der Constraint-Solver respektiert gesperrte Objekte beim Ziehen
  anderer Teile der Konstruktion.

## Auswählen & Durchschalten

Klicke mit dem Werkzeug **Auswählen** (`Esc`) auf ein Objekt auf der
Zeichenfläche, um es auszuwählen. Überlappen sich mehrere Objekte an derselben
Stelle, schaltet wiederholtes Klicken von vorn nach hinten durch sie hindurch.
