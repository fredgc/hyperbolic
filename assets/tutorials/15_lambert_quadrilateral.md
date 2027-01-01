# 15. Lambert Quadrilateral

Construct a Lambert quadrilateral (a quadrilateral with three right angles)
and measure its fourth angle in degrees. The fourth angle depends on the
geometry: strictly acute ($< 90^\circ$) in Hyperbolic, exactly $90^\circ$ in
Euclidean, and strictly obtuse ($> 90^\circ$) in Spherical.

## 1. Setup Base Segment AB

We start with base segment `AB`. Click Continue.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Erect Perpendiculars at A and B

Select the **Perpendicular** tool and construct lines perpendicular to `AB` at
`A` (`L1`) and at `B` (`L2`). These form the first two right angles at `A`
and `B`.

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Place a Point on the First Perpendicular

Select the **Point on Object** tool and click on perpendicular `L1` slightly
above `A` (near `(-0.25, 0.0)`) to place a constrained point `p1`.

> tool = pointOnLine
> add = point(on="L1")

## 4. Erect the Third Right Angle at p1

Select the **Perpendicular** tool and construct line `L3` perpendicular to
`L1` passing through `p1`. This creates the third right angle of the Lambert
quadrilateral.

> tool = perpendicular
> construct = perpendicular(line="L1", point="p1")

## 5. Mark the Fourth Vertex

Select the **Intersection** tool and intersect `L3` with `L2` to mark the
fourth vertex `x1`. (In Hyperbolic geometry, if `p1` is dragged too far from
`AB`, `L3` and `L2` become ultraparallel and no longer intersect.)

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> output

## 6. Measure the Fourth Angle in Degrees

Select the **Angle** tool and click `p1`, then `x1`, then `B` to measure the
fourth angle `α 1`. Then click the `rad` unit badge next to `α 1` in the
Parameters panel to switch it to degrees (`°`). Notice how the fourth angle
depends on the geometry: strictly less than $90^\circ$ in Hyperbolic, equal
to $90^\circ$ in Euclidean (a rectangle), and strictly greater than $90^\circ$
in Spherical.

> tool = measureAngle
> add = angle(p1="p1", vertex="x1", p2="B")
> unit = "α 1" -> deg
> output

## 7. Tutorial Complete

A quadrilateral with three right angles (a Lambert quadrilateral) reveals the
geometry of the space:

- In **Hyperbolic** geometry, no rectangles exist—the fourth angle is always
  acute ($< 90^\circ$).

- In **Euclidean** geometry, the fourth angle is always $90^\circ$ (a
  rectangle).

- In **Spherical** geometry, no rectangles exist—the fourth angle is obtuse
  ($> 90^\circ$) for small quadrilaterals.

Splitting any Saccheri quadrilateral along the perpendicular bisector of its
base produces two congruent Lambert quadrilaterals.

> ok
