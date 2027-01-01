# 4. Perpendicular Bisector and Midpoint

Construct the perpendicular bisector and midpoint of segment `AB` using
straightedge and compass. Completing this tutorial unlocks both the
**Midpoint** and **Perp. Bisector** tools.

## 1. Setup Segment AB

We begin with segment `AB` drawn in a strong color. Click Continue.

> reset
> setup: point(name="A", x=-0.35, y=0.0, color="red"), point(name="B", x=0.35, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Draw Intermediate Circles

Optionally switch to a lighter color using the color button in the toolbar,
then select the **Circle** tool and draw a circle centered at `A` through `B`
and a second circle centered at `B` through `A`.

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. Intersect the Two Circles

Select the **Intersection** tool and click both circles to mark their two
intersection points (`x1` and `x2`).

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 4. Draw and Rename the Perpendicular Bisector

Optionally switch to a bold color (such as purple or green) using the color
button in the toolbar, select the **Line** tool, and draw the line (geodesic)
through `x1` and `x2`. You can also rename it (for example to `bisector`) in
the toolbar.

> tool = line
> add = line(p1="x1", p2="x2")
> output

## 5. Mark the Midpoint

Select the **Intersection** tool and find the intersection between the line
from `A` to `B` and the line from `x1` to `x2` — this is the midpoint between
`A` and `B`.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection between the line from A to B and the line from x1 to x2 — this is the midpoint between A and B.")
> output

## 6. Hide the Two Circles

Hide the two intermediate construction circles without deleting them (since
`x1` and `x2` depend on them). You can hide objects in either of two ways:

* Click the **Objects** list button in the top-right bar to open the object
  list, then click the **Hide** (eye) icon next to each circle.

* Or switch to the **Select** tool, select each circle on the canvas, and
  click the **Hide** (eye) button in the toolbar.

> hide_intermediates

## 7. Tutorial Complete

The **Midpoint** and **Perp. Bisector** tools are now unlocked. Click
**Finish (keep scene)** to complete the tutorial.

> ok
