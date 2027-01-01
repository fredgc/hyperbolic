# 5. Point on Line

Construct a point constrained to lie on an existing line by intersecting it
with a second line.

## 1. Setup Line AB

Our goal is to construct a point on line `AB` using an intersecting
construction line. We start with line `AB` passing through points `A` and
`B`. Click Continue.

> reset
> setup: point(name="A", x=-0.4, y=0.0, color="red"), point(name="B", x=0.4, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="line")
> ok

## 2. Place Two Points on Opposite Sides of AB

To build a second line that crosses `AB`, select the **Point** tool and
place two points on opposite sides of `AB`: one above (`p1`) and one below
(`p2`).

> tool = point
> add = point(x=0.0, y=0.35)
> add = point(x=0.0, y=-0.35)

## 3. Draw the Second Line

Select the **Line** tool and draw a line (`L1`) through `p1` and `p2` so
that it crosses line `AB`.

> tool = line
> add = line(p1="p1", p2="p2")

## 4. Intersect the Two Lines

Select the **Intersection** tool and click line `AB` and line `L1` to
create their intersection point (`x1`) on line `AB`.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection of line AB and line L1.")
> output

## 5. Tutorial Complete

Line `AB` and the new intersection point `x1` on `AB` are ready. If you want
a cleaner diagram, you can hide the intermediate points `p1`, `p2` and line
`L1` using the **Objects** list button or the **Hide** (eye) icon in the
toolbar. Click **Finish (keep scene)** to complete the tutorial.

> ok
