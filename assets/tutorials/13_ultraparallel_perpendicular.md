# 13. Common Perpendicular of Ultraparallels

Construct the unique geodesic orthogonal to two arbitrary (non-symmetric)
ultraparallel hyperbolic lines using Hilbert's general straightedge-and-compass
construction.

## 1. Setup Two Asymmetric Ultraparallel Lines

We start with two ultraparallel lines: `L1` (through `A` and `B`) and `L2`
(through `P` and `Q`). Notice that `A` is closer to `L2` than `B` is, so the
two lines are not symmetric. Click Continue.

> reset
> setup: point(name="A", x=-0.15, y=0.30), point(name="B", x=0.35, y=0.45), line(name="L1", p1="A", p2="B"), point(name="P", x=-0.5, y=0.0, hidden=true), point(name="Q", x=0.5, y=0.0, hidden=true), line(name="L2", p1="P", p2="Q")
> ok

## 2. Drop Perpendiculars from A and B to L2

Select the **Perpendicular** tool and drop perpendiculars from `A` (`l1`) and
`B` (`l2`) to `L2`.

> tool = perpendicular
> construct = perpendicular(line="L2", point="A")
> construct = perpendicular(line="L2", point="B")

## 3. Mark the Feet of the Perpendiculars

Select the **Intersection** tool and intersect `l1` with `L2` (foot `x1`) and
`l2` with `L2` (foot `x2`).

> tool = intersection
> construct = intersection(obj1="l1", obj2="L2")
> construct = intersection(obj1="l2", obj2="L2")

## 4. Measure Distance from A to x1

Select the **Distance** tool and click `A`, then `x1` to measure `d1 = d(A, x1)`.

> tool = measureDistance
> add = distance(p1="A", p2="x1")

## 5. Transfer Distance d1 onto l2

Select **Circle (Radius)**, click `x2`, and choose `d1` to draw circle `c1`
of radius `d(A, x1)`.

> tool = circleRadius
> add = circle(center="x2", radius="d1")

## 6. Mark Point C at Equal Height on l2

Select the **Intersection** tool and intersect `c1` with `l2` to mark `x3`
and `x4`. The point on the same side of `L2` as `B` has the same distance to
`L2` as `A` does.

> tool = intersection
> construct = intersection(obj1="c1", obj2="l2")

## 7. Draw Reference Circle at A

To translate `L1` along `L2` from `x1` to `x2`, select the **Circle** tool
and draw circle `c2` centered at `A` passing through `x1`.

> tool = circle
> add = circle(center="A", point="x1")

## 8. Intersect c2 with L1

Select the **Intersection** tool and intersect `c2` with `L1` to mark `x5`
and `x6`.

> tool = intersection
> construct = intersection(obj1="c2", obj2="L1")

## 9. Measure the Angle Chord

Select the **Distance** tool and click `x1`, then `x5` to measure chord
`d2 = d(x1, x5)`.

> tool = measureDistance
> add = distance(p1="x1", p2="x5")

## 10. Draw Matching Circle at x4

Select the **Circle** tool and draw circle `c3` centered at `x4` (the
intersection point on the same side of `L2` as `B`) passing through `x2`
(matching radius `d1`).

> tool = circle
> add = circle(center="x4", point="x2")

## 11. Transfer the Angle Chord to x2

Select **Circle (Radius)**, click `x2`, and choose `d2` to draw circle `c4`.

> tool = circleRadius
> add = circle(center="x2", radius="d2")

## 12. Intersect c3 and c4

Select the **Intersection** tool and intersect `c3` with `c4` (`x7` and `x8`).

> tool = intersection
> construct = intersection(obj1="c3", obj2="c4")

## 13. Draw the Translated Line

Select the **Line** tool and draw line `l3` through `x4` and `x8` (the
intersection on the right side of `l2`, matching `x5`). This line is `L1`
translated along `L2`.

> tool = line
> add = line(p1="x4", p2="x8")

## 14. Intersect the Translated Line with L1

Select the **Intersection** tool and intersect `l3` with `L1` to find point
`x9`.

> tool = intersection
> construct = intersection(obj1="l3", obj2="L1")

## 15. Measure Distance from x4 to x9

Select the **Distance** tool and click `x4`, then `x9` to measure `d3`.

> tool = measureDistance
> add = distance(p1="x4", p2="x9")

## 16. Transfer d3 along L1 from A

Select **Circle (Radius)**, click `A`, and choose `d3` to draw circle `c5`.

> tool = circleRadius
> add = circle(center="A", radius="d3")

## 17. Mark the Equidistant Partner on L1

Select the **Intersection** tool and intersect `c5` with `L1` to mark the
partner point (`x10` or `x11`) that has the exact same hyperbolic distance to
`L2` as `x9`.

> tool = intersection
> construct = intersection(obj1="c5", obj2="L1")

## 18. Construct the Common Perpendicular

Select the **Perp. Bisector** tool and click `x9` and its equidistant partner
on `L1` (`x10` or `x11`). Because those two points have equal hyperbolic
distance to `L2`, their perpendicular bisector meets both `L1` and `L2` at
right angles—it is the unique common perpendicular.

> tool = perpendicular_bisector
> construct = common_perpendicular(line1="L1", line2="L2")

## 19. Tutorial Complete

Even for two arbitrary, asymmetric ultraparallel lines, translating one line
along the other produces a pair of points on `L1` equidistant from `L2`, and
their perpendicular bisector is the unique common perpendicular.

> ok
