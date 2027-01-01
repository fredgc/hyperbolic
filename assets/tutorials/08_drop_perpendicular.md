# 8. Drop Perpendicular from External Point

Construct a geodesic perpendicular to line `L` from an external point `P`.
Completing this tutorial also unlocks the **Perpendicular** tool.

## 1. Setup Line L and External Point P

We start with line `L` and an external point `P` above `L`. Click Continue.

> reset
> setup: point(name="A", x=-0.4, y=0.0, hidden=true), point(name="B", x=0.4, y=0.0, hidden=true), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35)
> ok

## 2. Draw a Circle Crossing Line L

Select the **Circle** tool, click `P` as the center, and click past line `L`
so the circle is **big enough to intersect line `L` in two points**.

> tool = circle
> add = circle(center="P", intersects="L")

## 3. Intersect the Circle with Line L

Select the **Intersection** tool and intersect the new circle with line `L` to
mark two equidistant points (`x1` and `x2`).

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. Construct the Perpendicular Line

Select the **Perp. Bisector** tool and click the two new intersection points
(`x1` and `x2`) to construct their perpendicular bisector — which passes
through `P` and meets `L` at a right angle.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. Tutorial Complete

The **Perpendicular** tool is now unlocked in the Construct toolbar menu.

> ok
