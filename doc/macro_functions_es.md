---
title: Funciones de macros
---

Esta página enumera las 20 funciones integradas disponibles en el lenguaje de
macros. Los nombres no distinguen entre mayúsculas y minúsculas.

## 1. Rectas, segmentos y semirrectas

| Función   | Parámetros (alias)            | Devuelve | Descripción                        |
| --------- | ----------------------------- | -------- | ---------------------------------- |
| `line`    | `p1` (`from`), `p2` (`to`)    | 1 recta  | Recta geodésica por p1 y p2        |
| `segment` | `p1` (`from`), `p2` (`to`)    | 1 recta  | Segmento geodésico entre p1 y p2   |
| `ray`     | `p1` (`from`), `p2` (`to`)    | 1 recta  | Semirrecta desde p1 por p2         |

## 2. Círculos y compás

| Función         | Parámetros (alias)                 | Devuelve  | Descripción                             |
| --------------- | ---------------------------------- | --------- | --------------------------------------- |
| `circle`        | `center` (`c`), `point` (`p`)      | 1 círculo | Círculo en `center` que pasa por `point`|
| `circle_radius` | `center` (`c`), `radius` (`r`)     | 1 círculo | Círculo en `center` con radio `radius`  |
| `compass`       | `center` (`c`), `p1`, `p2`         | 1 círculo | Círculo en `center` con radio `d(p1,p2)`|

## 3. Intersecciones y objetos libres

| Función        | Parámetros (alias)                              | Devuelve     | Descripción                              |
| -------------- | ----------------------------------------------- | ------------ | ---------------------------------------- |
| `intersection` | `obj1` (`curve1`, `c1`), `obj2` (`curve2`, `c2`)| 1 o 2 puntos | Punto(s) de intersección de dos curvas   |
| `point`        | `x`, `y`, opcional `name`                       | 1 punto      | Punto libre en coordenadas `(x, y)`      |
| `number`       | `value`, opcional `name`                        | 1 número     | Parámetro escalar libre (por defecto 1.0)|

## 4. Construcciones compuestas

| Función                  | Parámetros (alias)                     | Devuelve     | Descripción                                |
| ------------------------ | -------------------------------------- | ------------ | ------------------------------------------ |
| `midpoint`               | `p1`, `p2`                             | 1 punto      | Punto medio hiperbólico de `p1` y `p2`     |
| `perpendicular`          | `line` (`base`), `point` (`p1`, `p`)   | 1 recta      | Perpendicular a `line` por `point`         |
| `perpendicular_bisector` | `p1`, `p2`                             | 1 recta      | Mediatriz de `p1` y `p2`                   |
| `angle_bisector`         | `p1`, `vertex` (`v`), `p2`             | 1 semirrecta | Bisectriz del ángulo `p1-vertex-p2`        |
| `equilateral_triangle`   | `p1`, `p2`                             | 1 punto      | Tercer vértice del triángulo equilátero    |
| `limiting_parallel`      | `line` (`base`), `point` (`p`)         | 1 o 2 rectas | Paralela(s) límite a `line` por `point`    |
| `common_perpendicular`   | `line1` (`l1`), `line2` (`l2`)         | 1 recta      | Perpendicular común de dos ultraparalelas  |
| `saccheri_summit`        | `p1` (`a`), `p2` (`b`), `height` (`h`) | 1 o 2 puntos | Vértices superiores del cuadrilátero       |

## 5. Mediciones y aritmética

| Función    | Parámetros (alias)             | Devuelve | Descripción                              |
| ---------- | ------------------------------ | -------- | ---------------------------------------- |
| `distance` | `p1`, `p2`                     | 1 número | Distancia hiperbólica `d(p1, p2)`        |
| `angle`    | `p1`, `vertex` (`v`), `p2`     | 1 número | Ángulo conforme en grados                |
| `sum`      | `$n1, $n2, ...` (posicionales) | 1 número | Suma de dos o más números                |

## 6. Llamar a otras macros

| Función | Parámetros                            | Devuelve         | Descripción                      |
| -------- | ------------------------------------ | ---------------- | -------------------------------- |
| `macro`  | `"Macro Name"`, `$arg1`, `$arg2`, ...| Salidas de macro | Ejecuta una macro cargada        |

Volver a [Macros y scripts](macros.html) o [Lenguaje de macros](macro_language.html).
