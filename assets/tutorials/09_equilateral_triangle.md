# 9. Equilateral Triangle

Construct an equilateral triangle with base `AB`. Completing this tutorial
unlocks the **Equilateral Triangle** tool.

## 1. Setup Base Segment AB

We start with segment `AB`. Click Continue.

> reset
> setup: point(name="A", x=-0.25, y=-0.1), point(name="B", x=0.25, y=-0.1), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Draw Equal-Radius Circles

Select the **Circle** tool. Draw a circle centered at `A` passing through `B`,
and a circle centered at `B` passing through `A`.

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. Intersect the Two Circles

Select the **Intersection** tool and click both circles to mark their
intersection points (`x1` and `x2`). Either intersection point is equidistant
from `A` and `B`.

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")
> output

## 4. Construct the Remaining Sides

Select the **Segment** tool and construct a segment from `A` to `x1` and a
segment from `B` to `x1` to complete the equilateral triangle.

> tool = segment
> add = segment(p1="A", p2="x1")
> add = segment(p1="B", p2="x1")
> output

## 5. Hide the Construction Circles

You can hide intermediate construction objects without deleting them (since
`x1` still depends on the circles). Switch to the **Select** tool, select each
circle, and click the **Hide** (eye) icon in the toolbar — or use the
**Objects** list button in the top-right bar — to hide both circles.

> hide_intermediates

## 6. Tutorial Complete

The **Equilateral Triangle** tool is now unlocked in the Construct toolbar
menu.

> ok
