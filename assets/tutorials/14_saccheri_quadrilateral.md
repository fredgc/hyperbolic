# 14. Saccheri Quadrilateral

Construct a Saccheri quadrilateral with right base angles and equal legs,
measure both summit angles in degrees, and sum them. The summit angles depend
on which geometry you are using: strictly less than $90^\circ$ (sum
$< 180^\circ$) in Hyperbolic, equal to $90^\circ$ (sum $= 180^\circ$) in
Euclidean, and strictly greater than $90^\circ$ (sum $> 180^\circ$) in
Spherical.

## 1. Setup Base Segment AB

We start with base segment `AB`. Click Continue.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Erect Perpendiculars at A and B

Select the **Perpendicular** tool and construct lines perpendicular to `AB` at
`A` (`L1`) and at `B` (`L2`).

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Place a Summit Point on the First Perpendicular

Select the **Point on Object** tool and click on perpendicular `L1` above `A`
to place a constrained point `p1`.

> tool = pointOnLine
> add = point(on="L1")

## 4. Measure Leg Length A to p1

Select the **Distance** tool and click `A` then `p1` to measure the leg length
`A-p1 = d(A, p1)`.

> tool = measureDistance
> add = distance(p1="A", p2="p1")

## 5. Transfer Leg Length to B

Select the **Circle (Radius)** tool, click `B`, and select `A-p1` in the
Parameters panel to draw circle `C1` with radius `d(A, p1)`.

> tool = circleRadius
> add = circle(center="B", radius="A-p1")

## 6. Mark the Second Summit Point

Select the **Intersection** tool and intersect circle `C1` with perpendicular
`L2` to mark the two intersection points (`x1` and `x2`) at equal distance from
`B`. In the next step, you will use the one **above** `AB` (same side as `p1`).

> tool = intersection
> construct = intersection(obj1="C1", obj2="L2")

## 7. Connect the Summit Segment

Select the **Segment** tool and connect `p1` to the intersection point (`x1`
or `x2`) on the same side of `AB` as `p1` to form the summit of the Saccheri
quadrilateral.

> tool = segment
> add = segment(p1="p1", p2="x1|x2")
> output

## 8. Measure Both Summit Angles in Degrees

Select the **Angle** tool to measure both summit angles:

1. Click `A`, then `p1`, then the second summit point (`x1` or `x2`) to
   measure `α 1`.

2. Click `p1`, then that same summit point (`x1` or `x2`), then `B` to
   measure `α 2`.

Then click the `rad` unit badge next to `α 1` and `α 2` in the Parameters
panel to display both in degrees (`°`). Notice the two summit angles are equal.

> tool = measureAngle
> add = angle(p1="A", vertex="p1", p2="x1|x2")
> add = angle(p1="p1", vertex="x1|x2", p2="B")
> unit = "α 1" -> deg
> unit = "α 2" -> deg

## 9. Sum the Summit Angles

Select **Sum Numbers** from the Measure menu, click both `α 1` and `α 2` in
the Parameters panel, and click **Done**. Because both summit angles are in
degrees, `sum1` is displayed in degrees. The value of `sum1` depends on which
geometry you are using:

- In **Hyperbolic** geometry, `sum1` is strictly less than $180^\circ$.

- In **Euclidean** geometry, `sum1` is equal to $180^\circ$.

- In **Spherical** geometry, `sum1` is strictly greater than $180^\circ$.

> tool = sumNumbers
> add = sum(numbers="α 1,α 2")
> output

## 10. Tutorial Complete

You have constructed a Saccheri quadrilateral and measured its equal summit
angles in degrees. Try dragging `p1` along `L1` and watch `α 1`, `α 2`, and
`sum1` update: in Hyperbolic geometry the summit angles stay acute
($< 90^\circ$, sum $< 180^\circ$), in Euclidean geometry they stay right
($= 90^\circ$, sum $= 180^\circ$), and in Spherical geometry they are obtuse
($> 90^\circ$, sum $> 180^\circ$) for small legs.

> ok
