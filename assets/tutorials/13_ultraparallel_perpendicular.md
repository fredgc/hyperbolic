# 13. Common Perpendicular of Ultraparallels

:::euclidean
This tutorial only works in Hyperbolic geometry (Euclidean lines are never
ultraparallel).
:::
:::spherical
This tutorial only works in Hyperbolic geometry (distinct great circles always
intersect).
:::
:::hyperbolic
Construct the unique geodesic orthogonal to two arbitrary (non-symmetric)
ultraparallel hyperbolic lines using Hilbert's general straightedge-and-compass
construction.

## 1. Setup Two Asymmetric Ultraparallel Lines

We start with two ultraparallel lines: `L1` (through `A` and `B`) and `L2`
(through `P` and `Q`). Notice that `A` is closer to `L2` than `B` is, so the
two lines are not symmetric. Click Continue.

> reset
> setup: point(name="A", x=-0.45, y=0.25), point(name="B", x=0.45, y=0.45), line(name="L1", p1="A", p2="B"), point(name="P", x=-0.5, y=0.0, hidden=true), point(name="Q", x=0.5, y=0.0, hidden=true), line(name="L2", p1="P", p2="Q")
> ok

## 2. Drop Perpendiculars from A and B to L2

Select the **Perpendicular** tool and drop perpendiculars from `A` (`L3`) and
`B` (`L4`) to `L2`.

> tool = perpendicular
> construct = perpendicular(line="L2", point="A")
> construct = perpendicular(line="L2", point="B")

## 3. Mark the Feet of the Perpendiculars

Select the **Intersection** tool and intersect `L3` with `L2` (foot `x1`) and
`L4` with `L2` (foot `x2`).

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> construct = intersection(obj1="L4", obj2="L2")

## 4. Measure Distance from A to x1

Select the **Distance** tool and click `A`, then `x1` to measure `A-x1 = d(A, x1)`.

> tool = measureDistance
> add = distance(p1="A", p2="x1")

## 5. Transfer Distance A-x1 onto L4

Select **Circle (Radius)**, click `x2`, and choose `A-x1` to draw circle `C1`
of radius `d(A, x1)`.

> tool = circleRadius
> add = circle(center="x2", radius="A-x1")

## 6. Mark Point C at Equal Height on L4

Select the **Intersection** tool and intersect `C1` with `L4` to mark `x3`
and `x4`. The point on the same side of `L2` as `B` has the same distance to
`L2` as `A` does.

> tool = intersection
> construct = intersection(obj1="C1", obj2="L4")

## 7. Hide C1 and the Unused Intersection (Optional)

You no longer need circle `C1` or the lower intersection on `L4` (the one on
the opposite side of `L2` from `B`). You can hide them via the **Objects** list
(eye icon), click **Do it for me** to hide them, or click **Continue** to leave
them visible.

> optional_hide = C1, other_side(x3|x4, L2, B)

## 8. Draw Reference Circle at A

To translate `L1` along `L2` from `x1` to `x2`, select the **Circle** tool
and draw circle `C2` centered at `A` passing through `x1`.

> tool = circle
> add = circle(center="A", point="x1")

## 9. Intersect C2 with L1

Select the **Intersection** tool and intersect `C2` with `L1` to mark `x5`
and `x6`.

> tool = intersection
> construct = intersection(obj1="C2", obj2="L1")

## 10. Draw the First Reference Triangle

To copy the angle between `L3` and `L1` over to `x4` on `L4`, we will build a
congruent triangle using **SSS** (Side-Side-Side): copying all three side
lengths guarantees the angles match too.

The points `A`, `x1`, and `x5` already have two sides on `L3` and `L1`.
Select the **Segment** tool and connect `x1` to `x5` to close triangle
`△A x1 x5`.

> tool = segment
> add = segment(p1="x1", p2="x5")

## 11. Measure the Angle Chord

Select the **Distance** tool and click `x1`, then `x5` to measure the third
side `x1-x5 = d(x1, x5)`.

> tool = measureDistance
> add = distance(p1="x1", p2="x5")

## 12. Draw Matching Circle at x4

Now we build the congruent triangle `△x4 x2 x7` at `x4`. The first side
`x4-x2` already matches `A-x1` (from circle `C1`).

Select the **Circle** tool and draw circle `C3` centered at `x4` (the
intersection point on the same side of `L2` as `B`) passing through `x2`
(matching radius `A-x1 = A-x5`).

> tool = circle
> add = circle(center="x4", point="x2")

## 13. Transfer the Angle Chord to x2

Select **Circle (Radius)**, click `x2`, and choose `x1-x5` to draw circle `C4`.
This transfers the third side (chord length `x1-x5`) to `x2`.

> tool = circleRadius
> add = circle(center="x2", radius="x1-x5")

## 14. Intersect C3 and C4

Select the **Intersection** tool and intersect `C3` with `C4` (`x7` and `x8`).
The intersection point on the right side of `L4` (`x7`) is the third vertex
of our copied triangle.

> tool = intersection
> construct = intersection(obj1="C3", obj2="C4")

## 15. Draw the Second Triangle

Select the **Segment** tool and connect `x2` to `x7` to close triangle
`△x4 x2 x7` (with `x4-x2` on `L4` and `x4-x7` completed next).

All three pairs of sides are equal:

- `d(x4, x2) = d(A, x1)` (from `C1`).

- `d(x4, x7) = d(A, x5)` (from `C3` and `C2`, both have radius `A-x1`).

- `d(x2, x7) = d(x1, x5)` (from `C4`).

So `△x4 x2 x7 ≅ △A x1 x5` by **SSS**. Because corresponding parts of congruent
triangles are congruent, their angles match too—in particular,
`∠x2 x4 x7 = ∠x1 A x5`.

> tool = segment
> add = segment(p1="x2", p2="x7")

## 16. Draw the Translated Line

Select the **Line** tool and draw line `L5` through `x4` and `x7` (the
intersection on the right side of `L4`, matching `x5`). Be sure to pick `x7`
on the **right** side of `L4`—picking `x8` on the left reflects `L1` instead
of translating it.

Because `x4` is at the same distance from `L2` as `A` and `∠x2 x4 x7 = ∠x1 A x5`
from our congruent triangles, `L5` is `L1` rigidly translated along `L2`.

> tool = line
> add = line(p1="x4", p2="x7")

## 17. Hide Unused Circles and Points (Optional)

You no longer need circles `C2`, `C3`, or `C4`, nor the two unused
intersections (`x6` and `x8`). You can hide them via the **Objects** list,
click **Do it for me** to hide them, or click **Continue** to leave them
visible.

> optional_hide = C2, C3, C4, farthest(x5|x6, B), closest(x7|x8, A)

## 18. Intersect the Translated Line with L1

Select the **Intersection** tool and intersect `L5` with `L1` to find point
`x9`.

> tool = intersection
> construct = intersection(obj1="L5", obj2="L1")

## 19. Measure Distance from x4 to x9

Select the **Distance** tool and click `x4`, then `x9` to measure `x4-x9`.

> tool = measureDistance
> add = distance(p1="x4", p2="x9")

## 20. Transfer x4-x9 along L1 from A

Select **Circle (Radius)**, click `A`, and choose `x4-x9` to draw circle `C5`.

> tool = circleRadius
> add = circle(center="A", radius="x4-x9")

## 21. Mark the Equidistant Partner on L1

Select the **Intersection** tool and intersect `C5` with `L1` to mark `x10` and
`x11`. Because `L5` is `L1` rigidly translated along `L2`, the intersection on
the **left** side of `A` (matching which side of `x4` point `x9` lies on) is a
distinct point at the exact same hyperbolic distance from `L2` as `x9`.

> tool = intersection
> construct = intersection(obj1="C5", obj2="L1")

## 22. Hide C5 and the Unused Intersection (Optional)

You no longer need circle `C5` or the intersection on `L1` closer to `x9`.
(Only the farther intersection on the **left** side of `A` is needed for the
final step.) You can hide them via the **Objects** list, click **Do it for
me** to hide them, or click **Continue** to leave them visible.

> optional_hide = C5, closest(x10|x11, x9)

## 23. Construct the Common Perpendicular

Select the **Perp. Bisector** tool and click `x9` and its equidistant partner
on the left side of `A` (`x10` or `x11`). Because those two points have equal
hyperbolic distance to `L2`, their perpendicular bisector meets both `L1` and
`L2` at right angles—it is the unique common perpendicular.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x9", p2="farthest(x10|x11, x9)")
> output

## 24. Tutorial Complete

Even for two arbitrary, asymmetric ultraparallel lines, translating one line
along the other produces a pair of points on `L1` equidistant from `L2`, and
their perpendicular bisector is the unique common perpendicular.

> ok
:::

:::euclidean
This tutorial only works in Hyperbolic geometry.

In Euclidean geometry, two lines are either intersecting or parallel
everywhere (never ultraparallel), so Hilbert's construction does not apply.
Switch to **Hyperbolic** in **Menu -> Geometry** to run this tutorial.

## 1. Hyperbolic Geometry Only

This tutorial only works in Hyperbolic geometry. Switch to **Hyperbolic** in
**Menu -> Geometry**, or click **Finish** to exit.

> ok
:::

:::spherical
This tutorial only works in Hyperbolic geometry.

In Spherical geometry, any two distinct great circles always intersect, so
ultraparallel lines do not exist. Switch to **Hyperbolic** in
**Menu -> Geometry** to run this tutorial.

## 1. Hyperbolic Geometry Only

This tutorial only works in Hyperbolic geometry. Switch to **Hyperbolic** in
**Menu -> Geometry**, or click **Finish** to exit.

> ok
:::
