# 15. Lambert Quadrilateral

Construct a Lambert quadrilateral (a quadrilateral with three right angles)
and measure its fourth angle in degrees to verify that it is strictly acute
($< 90^\circ$).

## 1. Setup Base Segment AB

We start with base segment `AB`. Click Continue.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Erect Perpendiculars at A and B

Select the **Perpendicular** tool and construct lines perpendicular to `AB` at
`A` (`l1`) and at `B` (`l2`). These form the first two right angles at `A`
and `B`.

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Place a Point on the First Perpendicular

Select the **Point on Object** tool and click on perpendicular `l1` slightly
above `A` (near `(-0.25, 0.0)`) to place a constrained point `p1`.

> tool = pointOnLine
> add = point(on="l1")

## 4. Erect the Third Right Angle at p1

Select the **Perpendicular** tool and construct line `l3` perpendicular to
`l1` passing through `p1`. This creates the third right angle of the Lambert
quadrilateral.

> tool = perpendicular
> construct = perpendicular(line="l1", point="p1")

## 5. Mark the Fourth Vertex

Select the **Intersection** tool and intersect `l3` with `l2` to mark the
fourth vertex `x1`. (If `p1` is dragged too far from `AB`, `l3` and `l2`
become ultraparallel and no longer intersect!)

> tool = intersection
> construct = intersection(obj1="l3", obj2="l2")

## 6. Measure the Fourth Angle in Degrees

Select the **Angle** tool and click `p1`, then `x1`, then `B` to measure the
fourth angle `α 1`. Then click the `rad` unit badge next to `α 1` in the
Parameters panel to switch it to degrees (`°`). Notice that unlike a
Euclidean rectangle, the fourth angle is strictly less than $90^\circ$.

> tool = measureAngle
> add = angle(p1="p1", vertex="x1", p2="B")
> unit = "α 1" -> deg

## 7. Tutorial Complete

In hyperbolic geometry, no rectangles exist: any quadrilateral with three
right angles (a Lambert quadrilateral) always has an acute fourth angle.
Splitting any Saccheri quadrilateral along the perpendicular bisector of its
base produces two congruent Lambert quadrilaterals.

> ok
