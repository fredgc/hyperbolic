# 7. Perpendicular Through a Point on a Line

Construct a geodesic perpendicular to line `L` passing through a point `P` on
`L`. Completing this tutorial unlocks the **Perpendicular** tool.

## 1. Setup Line L and Point P

We start with line `L` and a point `P` lying on `L`. Click Continue.

> reset
> setup: point(name="P", x=0.0, y=0.0), point(name="A", x=0.35, y=0.0, hidden=true), line(name="L", p1="A", p2="P")
> ok

## 2. Draw a Circle Centered at P

Select the **Circle** tool and draw a circle centered at `P`.

> tool = circle
> add = circle(center="P")

## 3. Intersect the Circle with Line L

Select the **Intersection** tool and intersect the new circle with line `L` to
create two points (`x1` and `x2`) equidistant from `P`.

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. Construct the Perpendicular Line

Select the **Perp. Bisector** tool and click the two new intersection points
(`x1` and `x2`) to construct the perpendicular bisector — which passes through
`P` at a right angle to `L`.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. Tutorial Complete

The **Perpendicular** tool is now unlocked in the Construct toolbar menu.

> ok
