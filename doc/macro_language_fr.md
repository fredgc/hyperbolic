---
title: Langage de macros
---

Les scripts de macros sont des fichiers Markdown (`.hyperbolic.md`). Les
titres et paragraphes décrivent la macro, tandis que les lignes de citation
commençant par `>` contiennent les directives exécutables.

## 1. Structure du script

1.  **Titre** (`# Nom`) : Définit le nom affiché de la macro.

2.  **Description** : Le texte avant le premier `##` devient la description.

3.  **Sections** (`## Étape`) : Organisent les pages en mode tutoriel.

4.  **Directives** (`> ...`) : Entrées, étapes de construction et sorties.

## 2. Déclarer les entrées

```text
> input $A: point
> input $B: point "Deuxième extrémité"
```

-   Les noms de variables commencent par `$`.

-   Types acceptés : `point` (`pt`), `line` (`segment`, `ray`), `circle`,
    `number` (`num`).

## 3. Étapes de construction et variables

```text
> $c1 = circle(center=$A, point=$B)
> $x1, $x2 = intersection($c1, $c2)
```

-   Arguments nommés ou positionnels acceptés.

-   Les commandes à deux résultats (`intersection`, `limiting_parallel`,
    `saccheri_summit`) acceptent une ou deux variables de sortie.

## 4. Réutiliser des objets existants (`?=`)

```text
> $ab ?= line(p1=$A, p2=$B, style=any)
> $ab = find_or_create line(p1=$A, p2=$B)
> $ab = find_or_create(line(p1=$A, p2=$B))
```

Avec `style=any`, tout style de ligne (droite, segment, demi-droite) peut
correspondre.

## 5. Déclarer les sorties

```text
> output $center, $circ
```

Tout objet non listé dans `output` est automatiquement masqué.

## 6. Exemple complet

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

Voir [Fonctions de macros](macro_functions.html) ou revenir à
[Macros et scripts](macros.html).
