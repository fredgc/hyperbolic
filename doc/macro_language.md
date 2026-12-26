---
title: Macro Language
---

Macro scripts are plain Markdown files (`.hyperbolic.md`). Normal Markdown
headings and paragraphs describe the macro (and appear as step instructions
when run as a tutorial), while blockquote lines starting with `>` contain the
executable directives.

## 1. Script Structure

A macro script has four parts:

1. **Title** (`# Macro Name`): First level-1 heading sets the macro's display
   name.

2. **Description**: Any plain text before the first `##` heading becomes the
   macro's description.

3. **Sections** (`## Step Title`): Optional level-2 headings organize steps
   and define the individual pages when the script is run as a tutorial.

4. **Directives** (`> ...`): Input declarations, construction steps, and
   output declarations.

## 2. Declaring Inputs

Declare each input object with `input`:

```text
> input $A: point
> input $B: point "Second endpoint"
```

* Variable names start with `$` followed by a letter or underscore, then
  letters, digits, or underscores (for example `$A`, `$p1`, `$base_line`).

* An optional quoted label at the end provides a custom prompt description.

* Supported input types (case-insensitive):

| Type     | Aliases               | Matches                            |
| -------- | --------------------- | ---------------------------------- |
| `point`  | `pt`                  | Any hyperbolic point               |
| `line`   | `segment`, `ray`      | Any geodesic line, segment, or ray |
| `circle` | —                     | Any hyperbolic circle              |
| `number` | `num`                 | Any numeric parameter              |

## 3. Construction Steps & Variables

Each construction step assigns one or two variables to a built-in function:

```text
> $c1 = circle(center=$A, point=$B)
> $x1, $x2 = intersection($c1, $c2)
```

* **Named vs. Positional Arguments**: Functions accept either named arguments
  (`center=$A, point=$B`) or positional arguments (`$A, $B`). Named arguments
  may appear in any order.

* **Variable References**: Pass previously declared inputs or step outputs
  using `$var`. If an argument does not start with `$`, the runner falls back
  to looking up an existing object in the scene by name or ID.

* **Multiple Outputs**: Commands that can produce two objects
  (`intersection`, `limiting_parallel`, `saccheri_summit`) accept either one
  output variable (`$x1 = ...`) or two (`$x1, $x2 = ...`).

* **Validation**: Every variable referenced in a step must be declared earlier
  as an `input` or assigned by an earlier step.

## 4. Reusing Existing Objects (`?=`)

By default, `=` always creates a new object. If a helper object might already
exist in the scene (for example, the line connecting two input points), use
`?=` (or `find_or_create`) to reuse a matching object if one exists and create
it otherwise:

```text
> $ab ?= line(p1=$A, p2=$B, style=any)
> $ab = find_or_create line(p1=$A, p2=$B)
> $ab = find_or_create(line(p1=$A, p2=$B))
```

All three forms are equivalent. For `line`, `segment`, and `ray`, adding
`style=any` allows matching any line style (full line, segment, or ray)
connecting the two points.

## 5. Declaring Outputs

List the variables that should remain visible after the macro finishes:

```text
> output $center, $circ
```

* Any created object **not** listed in `output` is automatically hidden
  (though it stays active in the constraint graph).

* If a reused object was previously hidden and is listed in `output`, the
  macro makes it visible again.

* If a script omits `output`, the variables created by the **last step**
  remain visible by default.

## 6. Complete Example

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

See [Macro Functions Reference](macro_functions.html) for the complete list of
supported functions, or return to [Macros & Scripts](macros.html).
