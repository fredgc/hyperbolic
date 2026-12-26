# 12. Limiting Parallels (Euclid's Fifth Postulate)

Explore how hyperbolic geometry violates Euclid's parallel postulate by
constructing a limiting parallel through an external point `P` using Bolyai's
straightedge-and-compass construction.

## 1. Setup Line L and External Point P

We start with line `L` and an external point `P`. Notice that `L` meets the
boundary circle at two ideal endpoints. Click Continue.

> reset
> setup: point(name="A", x=-0.4, y=-0.2), point(name="B", x=0.4, y=-0.2), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35)
> ok

## 2. Drop a Perpendicular from P to L

Select the **Perpendicular** tool and construct line `l1` through `P`
perpendicular to `L`.

> tool = perpendicular
> construct = perpendicular(line="L", point="P")

## 3. Mark the Foot of the Perpendicular

Select the **Intersection** tool and intersect `L` with `l1` to mark the foot
point `x1`.

> tool = intersection
> construct = intersection(obj1="L", obj2="l1")

## 4. Erect a Perpendicular at P

Select the **Perpendicular** tool and construct line `l2` perpendicular to `l1`
at `P`.

> tool = perpendicular
> construct = perpendicular(line="l1", point="P")

## 5. Drop a Perpendicular from B to l2

Still using the **Perpendicular** tool, construct line `l3` through `B`
perpendicular to `l2`.

> tool = perpendicular
> construct = perpendicular(line="l2", point="B")

## 6. Measure Distance from x1 to B

Select the **Distance** tool and click `x1` then `B` to measure `d1 = d(x1, B)`.

> tool = measureDistance
> add = distance(p1="x1", p2="B")

## 7. Draw Circle at P with Radius d1

Select the **Circle (Radius)** tool, click `P`, and choose `d1`. Because the
quadrilateral formed by `x1`, `P`, `l2`, and `l3` has three right angles (a
Lambert quadrilateral), its fourth angle at `B` is acute—so the perpendicular
distance from `P` to `l3` is less than `d1` and this circle crosses `l3`.

> tool = circleRadius
> add = circle(center="P", radius="d1")

## 8. Intersect the Circle with l3

Select the **Intersection** tool and intersect the new circle with `l3` to mark
the intersection points.

> tool = intersection
> construct = intersection(obj1="circle", obj2="l3")

## 9. Draw the Limiting Parallel

Select the **Line** tool and draw the line through `P` and the intersection
point on `l3` closer to `L`. This line approaches `L` asymptotically at its
ideal endpoint on the boundary circle.

> tool = line
> construct = limiting_parallel(line="L", point="P")

## 10. Tutorial Complete

Between the two limiting parallels through `P`, infinitely many lines through
`P` neither intersect `L` nor share an ideal endpoint with `L`.

> ok
