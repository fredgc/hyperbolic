# 6. Angle Bisector

Bisect a hyperbolic angle using straightedge and compass. Completing this
tutorial unlocks the **Angle Bisector** tool.

## 1. Setup Two Rays Sharing Point A

We start with two rays sharing vertex `A`, drawn in strong colors. Click
Continue.

> reset
> setup: point(name="A", x=0.0, y=0.0, color="red"), point(name="P", x=0.5, y=0.0, color="red"), point(name="Q", x=0.22, y=0.45, color="red"), line(name="AP", p1="A", p2="P", style="ray", color="blue"), line(name="AQ", p1="A", p2="Q", style="ray", color="blue")
> ok

## 2. Construct an Auxiliary Circle

Optionally switch to a lighter color using the color button in the toolbar,
select the **Circle** tool, and draw a circle centered at `A` (for example
passing through `P`).

> tool = circle
> add = circle(center="A")

## 3. Intersect the Circle with Both Rays

Select the **Intersection** tool and click the circle and each ray to mark two
equidistant intersection points (`x1` and `x2`) on the rays.

> tool = intersection
> construct = intersection(obj1="circle", obj2="AP")
> construct = intersection(obj1="circle", obj2="AQ")

## 4. Draw Two Equal-Radius Circles Centered at x1 and x2

To guarantee two circles have the exact same radius with a compass, use the
distance between `x1` and `x2` for both (since $d(x_1, x_2) = d(x_2, x_1)$):

1. Select the **Circle** tool.

2. Click `x1` (center), then click `x2` (point on the circle).

3. Click `x2` (center), then click `x1` (point on the circle).

> tool = circle
> add = circle(center="x1", point="x2")
> add = circle(center="x2", point="x1")

## 5. Intersect the Two New Circles

Select the **Intersection** tool and click the two new circles to find their
intersection point(s).

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 6. Draw the Angle Bisector

Optionally switch to a bold color (such as green or purple) using the color
button in the toolbar, select the **Line** tool, and draw the line through
`A` and the intersection point. You can also rename the bisector line in the
toolbar.

> tool = line
> construct = angle_bisector(p1="P", vertex="A", p2="Q")

## 7. Tutorial Complete

The **Angle Bisector** tool is now unlocked in the Construct toolbar menu.
Click **Finish** to complete the tutorial.

> ok
