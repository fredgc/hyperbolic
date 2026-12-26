---
title: Makrosprache
---

Makroskripte sind einfache Markdown-Dateien (`.hyperbolic.md`). Normale
Markdown-Überschriften und -Absätze beschreiben das Makro (und erscheinen als
Schrittanweisungen im Tutorial-Modus), während Blockzitat-Zeilen mit `>` die
ausführbaren Anweisungen enthalten.

## 1. Skriptstruktur

1.  **Titel** (`# Makroname`): Die erste Überschrift der Ebene 1 legt den
    Anzeigenamen fest.

2.  **Beschreibung**: Text vor der ersten `##`-Überschrift bildet die
    Beschreibung.

3.  **Abschnitte** (`## Schritttitel`): Optionale Ebene-2-Überschriften
    gliedern die Tutorial-Schritte.

4.  **Anweisungen** (`> ...`): Eingabedeklarationen, Konstruktionsschritte
    und Ausgabedeklarationen.

## 2. Eingaben deklarieren

```text
> input $A: point
> input $B: point "Zweiter Endpunkt"
```

-   Variablennamen beginnen mit `$`, gefolgt von einem Buchstaben oder `_`.

-   Unterstützte Typen: `point` (`pt`), `line` (`segment`, `ray`), `circle`,
    `number` (`num`).

## 3. Konstruktionsschritte & Variablen

```text
> $c1 = circle(center=$A, point=$B)
> $x1, $x2 = intersection($c1, $c2)
```

-   Funktionen akzeptieren benannte oder positionale Argumente.

-   Befehle mit bis zu zwei Ergebnissen (`intersection`, `limiting_parallel`,
    `saccheri_summit`) akzeptieren eine oder zwei Ausgabevariablen.

-   Jede referenzierte Variable muss vorher deklariert oder zugewiesen worden
    sein.

## 4. Vorhandene Objekte wiederverwenden (`?=`)

```text
> $ab ?= line(p1=$A, p2=$B, style=any)
> $ab = find_or_create line(p1=$A, p2=$B)
> $ab = find_or_create(line(p1=$A, p2=$B))
```

Alle drei Formen sind gleichwertig. Mit `style=any` wird jeder Linienstil
(Gerade, Strecke oder Strahl) abgeglichen.

## 5. Ausgaben deklarieren

```text
> output $center, $circ
```

Alle nicht in `output` genannten Objekte werden automatisch ausgeblendet.
Fehlt `output`, bleiben die Variablen des letzten Schritts sichtbar.

## 6. Vollständiges Beispiel

```markdown
# Midpoint

Constructs the hyperbolic midpoint between two points.

## 1. Pick Inputs

Select two points A and B.

> input $A: point
> input $B: point

## 2. Construct Midpoint

> $ab ?= line(p1=$A, p2=$B, style=any)
> $c1 = circle(center=$A, point=$B)
> $c2 = circle(center=$B, point=$A)
> $x1, $x2 = intersection($c1, $c2)
> $bisector = line(p1=$x1, p2=$x2)
> $mid = intersection($ab, $bisector)
> output $mid
```

Siehe [Makrofunktionen](macro_functions.html) oder zurück zu
[Makros & Skripte](macros.html).
