---
title: Makros & Skripte
---

Ein **Makro** ist eine wiederverwendbare hyperbolische Konstruktion, die als
einzelnes Werkzeug verpackt ist. Anstatt eine mehrstufige
Lineal-und-Zirkel-Abfolge jedes Mal zu wiederholen, wählen Sie ein Makro,
klicken auf seine Eingabeobjekte auf der Zeichenfläche, und das Werkzeug
erstellt die gesamte Konstruktion auf einmal.

Makros und interaktive Tutorials teilen dasselbe Markdown-Skriptformat
(`.hyperbolic.md`). Sie können ein Skript entweder als **Makro**
(sofortiges Konstruktionswerkzeug) oder als **Tutorial** (geführte
Schritt-für-Schritt-Lektion) ausführen.

## 1. Wie Makros funktionieren

Wenn Sie ein Makro aus dem Werkzeugmenü **Konstruieren** ausführen:

-   **Eingabeaufforderungen:** Das Werkzeug fragt nacheinander jedes
    deklarierte Eingabeobjekt ab (Punkte, Geraden, Kreise oder Zahlen).

-   **Reaktive Konstruktion:** Jeder Schritt fügt echte Objekte und
    Constraints zum Graphen der Szene hinzu. Das spätere Verschieben eines
    Eingabeobjekts aktualisiert die Ausgaben automatisch.

-   **Versteckte Zwischenobjekte:** Nur die in `> output ...` aufgeführten
    Variablen (bzw. die Variablen des letzten Schritts, falls keine
    `output`-Zeile angegeben ist) bleiben sichtbar. Alle Hilfskreise,
    -geraden und -punkte bleiben im Graphen, werden jedoch ausgeblendet.

-   **Einzelner Rückgängig-Schritt:** Das Ausführen eines Makros wird als
    eine einzige Aktion aufgezeichnet. **Rückgängig** entfernt alle vom
    Makro erstellten Objekte auf einmal.

## 2. Aktive Makros verwalten

Öffnen Sie **Makros & Skripte verwalten** im Menü **Konstruieren**, um:

-   **Makros zu aktivieren oder deaktivieren:** Schalten Sie das
    Kontrollkästchen neben jedem integrierten oder benutzerdefinierten Makro
    um, um es im Untermenü **Konstruieren** ein- oder auszublenden.

-   **Zu erstellen & bearbeiten:** Klicken Sie auf **+** für eine Vorlage,
    wählen Sie ein Makro zum Bearbeiten oder nutzen Sie **Aufzeichnen...**.

-   **Zu laden, speichern und teilen:** Verwenden Sie **Laden...**,
    **Speichern**, **Speichern unter...** und **Link teilen** für lokalen
    Speicher, Google Drive, Datei-Upload/-Download, Zwischenablage oder
    teilbare URLs.

-   **Werkzeug speichern / Speichern & ausführen:** Prüft das Skript, fügt es
    zur Liste der aktiven Makros hinzu und aktiviert es optional sofort.

Das Bearbeiten eines integrierten Makros überschreibt niemals das Original;
beim Speichern entsteht eine eigene Kopie unter **Geladen &
Benutzerdefiniert**.

## 3. Als Makro vs. als Tutorial ausführen

| Aspekt           | Als Makro ausführen                  | Als Tutorial ausführen                   |
| ---------------- | ------------------------------------ | ---------------------------------------- |
| Ausführung       | Führt alle Schritte auf einmal aus   | Schreitet einen `##`-Abschnitt weiter    |
| Eingaben         | Klick auf vorhandene Szenenobjekte   | Erstellt Beispieleingaben auf der Fläche |
| Zwischenobjekte  | Automatisch ausgeblendet             | Schrittweise während des Aufbaus gezeigt |
| Führung          | Nur Hinweiszeile für Eingaben        | Schwebende Karte, Hinweise, Auto-Aktion  |
| Rückgängig       | Eine einzelne Transaktion            | Jede interaktive Aktion einzeln          |

## 4. Weitere Seiten

-   [Makrosprache](macro_language.html) — Skriptsyntax, Eingaben, Variablen,
    `find_or_create` und Ausgaben.

-   [Makrofunktionen](macro_functions.html) — Vollständige Liste aller 20
    integrierten Makrofunktionen und ihrer Argumente.
