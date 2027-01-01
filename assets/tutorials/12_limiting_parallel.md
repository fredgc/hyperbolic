# 12. Parallels (Euclid's Fifth Postulate)

Explore Euclid's parallel postulate across all three geometries by dropping a
perpendicular to a line `L`, erecting a second perpendicular `L2` through `P`,
and tilting a second line `PQ` through `P`.

## 1. Setup Line L and External Point P

We start with line `L` (through `A` and `B`), an external point `P`, and a
control point `Q`. Click Continue.

> reset
> setup: point(name="A", x=-0.4, y=-0.2), point(name="B", x=0.4, y=-0.2), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35), point(name="Q", x=0.45, y=0.15)
> ok

## 2. Drop a Perpendicular from P to L

Select the **Perpendicular** tool and construct line `L1` through `P`
perpendicular to `L`.

> tool = perpendicular
> construct = perpendicular(line="L", point="P")

## 3. Erect a Perpendicular to L1 at P

Still using the **Perpendicular** tool, construct line `L2` perpendicular to
`L1` at `P`. Compare how `L2` relates to `L`:

- In **Euclidean** geometry, `L2` is the unique line through `P` parallel to
  `L`.

- In **Hyperbolic** geometry, `L2` does not intersect `L` (it is ultraparallel
  to `L`).

- In **Spherical** geometry, `L2` still intersects `L` at two antipodal points
  (zoom out or rotate the sphere to see them).

> tool = perpendicular
> construct = perpendicular(line="L1", point="P")
> output

## 4. Draw a Tilted Line Through P

Select the **Line** tool and draw line `PQ` through `P` and `Q`.

> tool = line
> add = line(p1="P", p2="Q")
> output

## 5. Tilt PQ by Dragging Q

Switch to the **Select** tool and drag `Q` toward `(0.45, 0.3)` (closer to
`L2`) to change the angle between `PQ` and `L2`. Watch whether `PQ` intersects
`L`:

- In **Euclidean** geometry, `PQ` intersects `L` for every angle except
  exactly matching `L2`.

- In **Hyperbolic** geometry, `PQ` stops intersecting `L` across an entire
  range of angles around `L2`—infinitely many lines through `P` miss `L`.

- In **Spherical** geometry, every great circle through `P` intersects `L`, so
  no parallel lines exist.

> tool = select
> drag = Q(x=0.45, y=0.3, tol=0.15)

## 6. Tutorial Complete

The number of lines through `P` parallel to `L` distinguishes the three
geometries:

- **Euclidean:** Exactly **one** parallel (`L2`).

- **Hyperbolic:** **Infinitely many** parallels in a wedge around `L2` (bounded
  by the two limiting parallels).

- **Spherical:** **Zero** parallels—every pair of distinct great circles
  intersects.

> ok
