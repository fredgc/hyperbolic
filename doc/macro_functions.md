---
title: Macro Functions Reference
---

This page lists all 20 built-in functions available in the macro language.
Function names and named parameter keys are case-insensitive. Parameters are
listed in positional order along with any accepted named-key aliases.

## 1. Lines, Segments & Rays

| Function  | Parameters (aliases)          | Returns | Description                        |
| --------- | ----------------------------- | ------- | ---------------------------------- |
| `line`    | `p1` (`from`), `p2` (`to`)    | 1 line  | Full geodesic line through p1, p2  |
| `segment` | `p1` (`from`), `p2` (`to`)    | 1 line  | Geodesic segment between p1 and p2 |
| `ray`     | `p1` (`from`), `p2` (`to`)    | 1 line  | Geodesic ray from p1 through p2    |

All three accept an optional `style=any` named argument when used with `?=`
(`find_or_create`) to match an existing line, segment, or ray through the same
points regardless of style.

## 2. Circles & Compass

| Function        | Parameters (aliases)                                 | Returns  | Description                               |
| --------------- | ---------------------------------------------------- | -------- | ----------------------------------------- |
| `circle`        | `center` (`c`), `point` (`p`, `rim`)                 | 1 circle | Circle centered at `center` through `point` |
| `circle_radius` | `center` (`c`), `radius` (`r`)                       | 1 circle | Circle at `center` with number `radius`   |
| `compass`       | `center` (`c`), `p1`, `p2`                           | 1 circle | Circle at `center` with radius `d(p1,p2)` |

## 3. Intersections & Free Objects

| Function       | Parameters (aliases)                                 | Returns       | Description                             |
| -------------- | ---------------------------------------------------- | ------------- | --------------------------------------- |
| `intersection` | `obj1` (`curve1`, `c1`), `obj2` (`curve2`, `c2`)     | 1 or 2 points | Intersection point(s) of two curves     |
| `point`        | `x`, `y`, optional `name`                            | 1 point       | Free point at disk coordinates `(x, y)` |
| `number`       | `value`, optional `name`                             | 1 number      | Free scalar parameter (default `1.0`)   |

* `point` and `number` use named arguments (`x=0.2, y=-0.1, name="P"`,
  `value=1.5, name="r"`). Defaults are `x=0.0`, `y=0.0`, and `value=1.0`.

* `intersection` binds the first intersection point to the first output
  variable and, if a second output variable is provided, binds the second
  intersection point to it.

## 4. Compound Constructions

These built-in functions create single-constraint compound constructions
directly (useful as building blocks since macros cannot call other user
macros):

| Function                 | Parameters (aliases)                                | Returns       | Description                                    |
| ------------------------ | --------------------------------------------------- | ------------- | ---------------------------------------------- |
| `midpoint`               | `p1`, `p2`                                          | 1 point       | Hyperbolic midpoint of `p1` and `p2`           |
| `perpendicular`          | `line` (`base`), `point` (`p1`, `p`)                | 1 line        | Line perpendicular to `line` through `point`   |
| `perpendicular_bisector` | `p1`, `p2`                                          | 1 line        | Perpendicular bisector of `p1` and `p2`        |
| `angle_bisector`         | `p1`, `vertex` (`v`), `p2`                          | 1 ray         | Ray bisecting angle `p1-vertex-p2`             |
| `equilateral_triangle`   | `p1`, `p2`                                          | 1 point       | Third vertex of equilateral triangle on `p1,p2`|
| `limiting_parallel`      | `line` (`base`), `point` (`p`)                      | 1 or 2 lines  | Limiting parallel(s) to `line` through `point` |
| `common_perpendicular`   | `line1` (`l1`), `line2` (`l2`)                      | 1 line        | Common perpendicular of two ultraparallel lines|
| `saccheri_summit`        | `p1` (`a`), `p2` (`b`), `height` (`h`)              | 1 or 2 points | Summit vertices `D`, `C` of Saccheri quad      |

* `limiting_parallel` produces up to two lines (one toward each ideal endpoint
  of `line`). Provide two variables (`$par1, $par2 = ...`) to capture both.

* `saccheri_summit` computes summit vertices `D` (above `p1`) and `C` (above
  `p2`) with leg length `d(p1, height)` on the side of `height`. Provide two
  variables (`$D, $C = ...`) to capture both.

## 5. Measurements & Arithmetic

| Function   | Parameters (aliases)          | Returns  | Description                                  |
| ---------- | ----------------------------- | -------- | -------------------------------------------- |
| `distance` | `p1`, `p2`                    | 1 number | Hyperbolic distance `d(p1, p2)`              |
| `angle`    | `p1`, `vertex` (`v`), `p2`    | 1 number | Conformal angle `p1-vertex-p2` in degrees    |
| `sum`      | `$n1, $n2, ...` (positional)  | 1 number | Sum of two or more number objects            |

* `sum` takes two or more positional number arguments (for example
  `> $total = sum($a1, $a2, $a3)`).

## 6. Calling Other Macros

Macros and tutorials can reference other loaded macros instead of duplicating
their construction steps:

| Function | Parameters                                | Returns           | Description                            |
| -------- | ----------------------------------------- | ----------------- | -------------------------------------- |
| `macro`  | `"Macro Name"`, `$arg1`, `$arg2`, ...     | Macro's output(s) | Runs a loaded macro by name or ID      |

* Declare required macros with `> requires "Macro Name"` (multiple names may
  be comma-separated).

* Missing required macros show a warning when loading a script for editing,
  and an error if you attempt to run the macro or tutorial before loading
  them.

Return to [Macros & Scripts](macros.html) or [Macro Language](macro_language.html).
