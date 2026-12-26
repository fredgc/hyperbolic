# 5. Point on Line & Hiding Intermediate Objects

Construct a point constrained to lie on an existing line by intersecting it
with a second line, then hide the intermediate construction objects so only
the original line and the new point remain visible.

## 1. Setup Line AB

Our goal is to construct a point on line `AB` using an intersecting
construction line, then hide the intermediate objects. We start with line
`AB` passing through points `A` and `B`. Click Continue.

> reset
> setup: point(name="A", x=-0.4, y=0.0, color="red"), point(name="B", x=0.4, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="line", color="blue")
> ok

## 2. Place Two Points on Opposite Sides of AB

To build a second line that crosses `AB`, select the **Point** tool and
place two points on opposite sides of `AB`: one above (`p1`) and one below
(`p2`).

> tool = point
> add = point(x=0.0, y=0.35)
> add = point(x=0.0, y=-0.35)

## 3. Draw the Second Line

Select the **Line** tool and draw a line (`l1`) through `p1` and `p2` so
that it crosses line `AB`.

> tool = line
> add = line(p1="p1", p2="p2")

## 4. Intersect the Two Lines

Select the **Intersection** tool and click line `AB` and line `l1` to
create their intersection point (`x1`) on line `AB`.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection of line AB and line l1.")

## 5. Hide the Intermediate Objects

Hide the three intermediate construction objects without deleting them
(since `x1` depends on them):

* Point `p1`

* Point `p2`

* Line `l1`

You can hide objects in either of two ways:

* Click the **Objects** list button in the top-right bar to open the
  object list, then click the **Hide** (eye) icon next to `p1`, `p2`, and
  `l1`.

* Or switch to the **Select** tool, select each object (`p1`, `p2`, and
  `l1`) on the canvas, and click the **Hide** (eye) button in the toolbar.

> hide_intermediates(p1)
> hide_intermediates(p2)
> hide_intermediates(l1)

## 6. Tutorial Complete

Line `AB` and the new intersection point `x1` on `AB` remain visible, while
the intermediate points `p1`, `p2` and line `l1` are hidden. Click
**Finish** to complete the tutorial.

> ok
