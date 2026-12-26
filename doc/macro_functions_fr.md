---
title: Fonctions de macros
---

Cette page liste les 20 fonctions intégrées du langage de macros.

## 1. Droites, segments et demi-droites

| Fonction  | Paramètres (alias)            | Retourne | Description                        |
| --------- | ----------------------------- | -------- | ---------------------------------- |
| `line`    | `p1` (`from`), `p2` (`to`)    | 1 droite | Droite géodésique par p1 et p2     |
| `segment` | `p1` (`from`), `p2` (`to`)    | 1 droite | Segment géodésique entre p1 et p2  |
| `ray`     | `p1` (`from`), `p2` (`to`)    | 1 droite | Demi-droite de p1 par p2           |

## 2. Cercles et compas

| Fonction        | Paramètres (alias)                 | Retourne | Description                             |
| --------------- | ---------------------------------- | -------- | --------------------------------------- |
| `circle`        | `center` (`c`), `point` (`p`)      | 1 cercle | Cercle centré en `center` par `point`   |
| `circle_radius` | `center` (`c`), `radius` (`r`)     | 1 cercle | Cercle centré en `center` de rayon `r`  |
| `compass`       | `center` (`c`), `p1`, `p2`         | 1 cercle | Cercle de rayon `d(p1,p2)`              |

## 3. Intersections et objets libres

| Fonction       | Paramètres (alias)                              | Retourne      | Description                           |
| -------------- | ----------------------------------------------- | ------------- | ------------------------------------- |
| `intersection` | `obj1` (`curve1`, `c1`), `obj2` (`curve2`, `c2`)| 1 ou 2 points | Intersection(s) de deux courbes       |
| `point`        | `x`, `y`, optionnel `name`                      | 1 point       | Point libre aux coordonnées `(x, y)`  |
| `number`       | `value`, optionnel `name`                       | 1 nombre      | Paramètre scalaire libre (`1.0`)      |

## 4. Constructions composées

| Fonction                 | Paramètres (alias)                     | Retourne       | Description                            |
| ------------------------ | -------------------------------------- | -------------- | -------------------------------------- |
| `midpoint`               | `p1`, `p2`                             | 1 point        | Milieu hyperbolique de `p1` et `p2`    |
| `perpendicular`          | `line` (`base`), `point` (`p1`, `p`)   | 1 droite       | Perpendiculaire à `line` par `point`   |
| `perpendicular_bisector` | `p1`, `p2`                             | 1 droite       | Médiatrice de `p1` et `p2`             |
| `angle_bisector`         | `p1`, `vertex` (`v`), `p2`             | 1 demi-droite  | Bissectrice de `p1-vertex-p2`          |
| `equilateral_triangle`   | `p1`, `p2`                             | 1 point        | 3e sommet du triangle équilatéral      |
| `limiting_parallel`      | `line` (`base`), `point` (`p`)         | 1 ou 2 droites | Parallèle(s) limite(s)                 |
| `common_perpendicular`   | `line1` (`l1`), `line2` (`l2`)         | 1 droite       | Perpendiculaire commune                |
| `saccheri_summit`        | `p1` (`a`), `p2` (`b`), `height` (`h`) | 1 ou 2 points  | Sommets du quadrilatère de Saccheri    |

## 5. Mesures et arithmétique

| Fonction   | Paramètres (alias)             | Retourne | Description                        |
| ---------- | ------------------------------ | -------- | ---------------------------------- |
| `distance` | `p1`, `p2`                     | 1 nombre | Distance hyperbolique `d(p1, p2)`  |
| `angle`    | `p1`, `vertex` (`v`), `p2`     | 1 nombre | Angle conforme en degrés           |
| `sum`      | `$n1, $n2, ...` (positionnels) | 1 nombre | Somme de deux nombres ou plus      |

## 6. Appel d'autres macros

| Fonction | Paramètres                            | Retourne          | Description                      |
| -------- | ------------------------------------- | ----------------- | -------------------------------- |
| `macro`  | `"Macro Name"`, `$arg1`, `$arg2`, ... | Sorties de macro  | Exécute une macro chargée        |

Retour à [Macros et scripts](macros.html) ou [Langage de macros](macro_language.html).
