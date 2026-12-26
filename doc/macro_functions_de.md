---
title: Makrofunktionen
---

Diese Seite listet alle 20 integrierten Funktionen der Makrosprache auf.
Funktionsnamen und benannte Parameter unterscheiden nicht zwischen Groß- und
Kleinschreibung.

## 1. Geraden, Strecken & Strahlen

| Funktion  | Parameter (Aliase)            | Rückgabe | Beschreibung                         |
| --------- | ----------------------------- | -------- | ------------------------------------ |
| `line`    | `p1` (`from`), `p2` (`to`)    | 1 Gerade | Geodätische Gerade durch p1, p2      |
| `segment` | `p1` (`from`), `p2` (`to`)    | 1 Gerade | Geodätische Strecke zwischen p1, p2  |
| `ray`     | `p1` (`from`), `p2` (`to`)    | 1 Gerade | Geodätischer Strahl von p1 durch p2  |

Mit `?=` (`find_or_create`) akzeptieren alle drei optional `style=any`.

## 2. Kreise & Zirkel

| Funktion        | Parameter (Aliase)                 | Rückgabe | Beschreibung                             |
| --------------- | ---------------------------------- | -------- | ---------------------------------------- |
| `circle`        | `center` (`c`), `point` (`p`)      | 1 Kreis  | Kreis um `center` durch `point`          |
| `circle_radius` | `center` (`c`), `radius` (`r`)     | 1 Kreis  | Kreis um `center` mit Radius `radius`    |
| `compass`       | `center` (`c`), `p1`, `p2`         | 1 Kreis  | Kreis um `center` mit Radius `d(p1,p2)`  |

## 3. Schnittpunkte & freie Objekte

| Funktion       | Parameter (Aliase)                              | Rückgabe       | Beschreibung                           |
| -------------- | ----------------------------------------------- | -------------- | -------------------------------------- |
| `intersection` | `obj1` (`curve1`, `c1`), `obj2` (`curve2`, `c2`)| 1 oder 2 Punkte| Schnittpunkt(e) zweier Kurven          |
| `point`        | `x`, `y`, optional `name`                       | 1 Punkt        | Freier Punkt bei `(x, y)`              |
| `number`       | `value`, optional `name`                        | 1 Zahl         | Freier Skalarparameter (Standard `1.0`)|

## 4. Zusammengesetzte Konstruktionen

| Funktion                 | Parameter (Aliase)                     | Rückgabe        | Beschreibung                              |
| ------------------------ | -------------------------------------- | --------------- | ----------------------------------------- |
| `midpoint`               | `p1`, `p2`                             | 1 Punkt         | Hyperbolischer Mittelpunkt                |
| `perpendicular`          | `line` (`base`), `point` (`p1`, `p`)   | 1 Gerade        | Senkrechte zu `line` durch `point`        |
| `perpendicular_bisector` | `p1`, `p2`                             | 1 Gerade        | Mittelsenkrechte von `p1` und `p2`        |
| `angle_bisector`         | `p1`, `vertex` (`v`), `p2`             | 1 Strahl        | Winkelhalbierende von `p1-vertex-p2`      |
| `equilateral_triangle`   | `p1`, `p2`                             | 1 Punkt         | Dritter Eckpunkt des gleichseitigen △     |
| `limiting_parallel`      | `line` (`base`), `point` (`p`)         | 1 oder 2 Geraden| Grenzparallele(n) zu `line` durch `point` |
| `common_perpendicular`   | `line1` (`l1`), `line2` (`l2`)         | 1 Gerade        | Gemeinsame Senkrechte zweier Ultraparallelen |
| `saccheri_summit`        | `p1` (`a`), `p2` (`b`), `height` (`h`) | 1 oder 2 Punkte | Scheitelpunkte `D`, `C` eines Saccheri-Vierecks |

## 5. Messungen & Arithmetik

| Funktion   | Parameter (Aliase)             | Rückgabe | Beschreibung                             |
| ---------- | ------------------------------ | -------- | ---------------------------------------- |
| `distance` | `p1`, `p2`                     | 1 Zahl   | Hyperbolischer Abstand `d(p1, p2)`       |
| `angle`    | `p1`, `vertex` (`v`), `p2`     | 1 Zahl   | Konformer Winkel in Grad                 |
| `sum`      | `$n1, $n2, ...` (positional)   | 1 Zahl   | Summe von zwei oder mehr Zahlen          |

## 6. Andere Makros aufrufen

| Funktion | Parameter                             | Rückgabe        | Beschreibung                         |
| -------- | ------------------------------------- | --------------- | ------------------------------------ |
| `macro`  | `"Macro Name"`, `$arg1`, `$arg2`, ... | Makro-Ausgaben  | Führt ein geladenes Makro aus        |

Erforderliche Makros werden mit `> requires "Macro Name"` deklariert.

Zurück zu [Makros & Skripte](macros.html) oder [Makrosprache](macro_language.html).
