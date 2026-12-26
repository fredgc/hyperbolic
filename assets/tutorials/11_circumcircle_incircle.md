# 11. Circumcircle & Incircle

Construct the circumcircle and incircle of a hyperbolic triangle `ABC`, hiding
intermediate construction lines as you go to keep the diagram clear.

## 1. Setup Triangle ABC

We start with triangle `ABC` and its three sides. Click Continue.

> reset
> setup: point(name="A", x=-0.35, y=-0.2), point(name="B", x=0.35, y=-0.2), point(name="C", x=0.12, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Construct Perpendicular Bisectors

Select the **Perp. Bisector** tool and construct the perpendicular bisectors of
`AB` and `BC` (`l1` and `l2`). Their intersection is the circumcenter.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="A", p2="B")
> construct = perpendicular_bisector(p1="B", p2="C")

## 3. Find the Circumcenter

Use the **Intersection** tool to mark the circumcenter `x1` where the two
perpendicular bisectors (`l1` and `l2`) meet.

> tool = intersection
> construct = intersection(obj1="l1", obj2="l2")

## 4. Draw the Circumcircle

Select the **Circle** tool and draw a circle centered at the circumcenter `x1`
passing through `A` (it also passes through `B` and `C`).

> tool = circle
> add = circle(center="x1", point="A")

## 5. Hide the Perpendicular Bisectors

To keep the canvas uncluttered before constructing the incircle, hide the two
perpendicular bisectors (`l1` and `l2`) using the **Objects** list button in
the top-right bar (or by selecting each line and clicking **Hide** in the
toolbar).

> hide_intermediates(l1)
> hide_intermediates(l2)

## 6. Construct Angle Bisectors

Select the **Angle Bisector** tool and construct the angle bisectors of `ABC`
and `BCA` (`r1` and `r2`) to locate the incenter.

> tool = angle_bisector
> construct = angle_bisector(p1="A", vertex="B", p2="C")
> construct = angle_bisector(p1="B", vertex="C", p2="A")

## 7. Find the Incenter

Select the **Intersection** tool and intersect the two angle bisectors (`r1`
and `r2`) to mark the incenter `x2`.

> tool = intersection
> construct = intersection(obj1="r1", obj2="r2")

## 8. Drop a Perpendicular to Side AB

Select the **Perpendicular** tool and drop a perpendicular (`l3`) from the
incenter `x2` to side `AB` to find the tangent direction.

> tool = perpendicular
> construct = perpendicular(line="AB", point="x2")

## 9. Mark the Tangent Point on AB

Select the **Intersection** tool and intersect the new perpendicular (`l3`)
with side `AB` to mark the tangent point `x3`.

> tool = intersection
> construct = intersection(obj1="l3", obj2="AB")

## 10. Draw the Incircle

Select the **Circle** tool and draw the incircle centered at the incenter `x2`
passing through the tangent point `x3`. Notice it is tangent to all three
sides of triangle `ABC`.

> tool = circle
> add = circle(center="x2", point="x3")

## 11. Hide the Remaining Construction Lines

Hide the angle bisectors (`r1`, `r2`) and the dropped perpendicular (`l3`) so
only triangle `ABC`, its circumcircle, and its incircle remain visible.

> hide_intermediates(r1)
> hide_intermediates(r2)
> hide_intermediates(l3)

## 12. Tutorial Complete

Unlike Euclidean triangles, a hyperbolic triangle's perpendicular bisectors
may fail to intersect if the vertices are spread too far apart, so not every
hyperbolic triangle has a circumcircle, whereas every triangle has an incircle.

> ok
