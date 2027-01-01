# 11. Circumcircle & Incircle

Construct the circumcircle and incircle of a triangle `ABC`, hiding
intermediate construction lines as you go to keep the diagram clear.

## 1. Setup Triangle ABC

We start with triangle `ABC` and its three sides. Click Continue.

> reset
> setup: point(name="A", x=-0.35, y=-0.2), point(name="B", x=0.35, y=-0.2), point(name="C", x=0.12, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Construct Perpendicular Bisectors

Select the **Perp. Bisector** tool and construct the perpendicular bisectors of
`AB` and `BC` (`L1` and `L2`). Their intersection is the circumcenter.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="A", p2="B")
> construct = perpendicular_bisector(p1="B", p2="C")

## 3. Find the Circumcenter

Use the **Intersection** tool to mark the circumcenter `x1` where the two
perpendicular bisectors (`L1` and `L2`) meet.

> tool = intersection
> construct = intersection(obj1="L1", obj2="L2")
> output

## 4. Draw the Circumcircle

Select the **Circle** tool and draw a circle centered at the circumcenter `x1`
passing through `A` (it also passes through `B` and `C`).

> tool = circle
> add = circle(center="x1", point="A")
> output

## 5. Hide the Perpendicular Bisectors

To keep the canvas uncluttered before constructing the incircle, hide the two
perpendicular bisectors (`L1` and `L2`) using the **Objects** list button in
the top-right bar (or by selecting each line and clicking **Hide** in the
toolbar).

> hide_intermediates(L1)
> hide_intermediates(L2)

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
> output

## 8. Drop a Perpendicular to Side AB

Select the **Perpendicular** tool and drop a perpendicular (`L3`) from the
incenter `x2` to side `AB` to find the tangent direction.

> tool = perpendicular
> construct = perpendicular(line="AB", point="x2")

## 9. Mark the Tangent Point on AB

Select the **Intersection** tool and intersect the new perpendicular (`L3`)
with side `AB` to mark the tangent point `x3`.

> tool = intersection
> construct = intersection(obj1="L3", obj2="AB")

## 10. Draw the Incircle

Select the **Circle** tool and draw the incircle centered at the incenter `x2`
passing through the tangent point `x3`. Notice it is tangent to all three
sides of triangle `ABC`.

> tool = circle
> add = circle(center="x2", point="x3")
> output

## 11. Hide the Remaining Construction Lines

Hide the angle bisectors (`r1`, `r2`) and the dropped perpendicular (`L3`) so
only triangle `ABC`, its circumcircle, and its incircle remain visible.

> hide_intermediates(r1)
> hide_intermediates(r2)
> hide_intermediates(L3)

## 12. Tutorial Complete

Every triangle has an incircle. Whether it has a circumcircle depends on the
geometry: in Euclidean geometry, every triangle's perpendicular bisectors meet
at a circumcenter; in Hyperbolic geometry, they may fail to intersect if the
vertices are spread too far apart; in Spherical geometry, great circles always
meet in antipodal pairs, so every spherical triangle has a circumcircle.

> ok
