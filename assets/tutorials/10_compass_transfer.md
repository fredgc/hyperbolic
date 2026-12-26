# 10. Copy Segment (Compass Transfer)

Transfer a hyperbolic distance `d(A, B)` to a new center point `P`. Completing
this tutorial unlocks the **Compass** tool.

## 1. Setup Segment AB and Target Point P

We start with segment `AB` and a target center point `P`. Click Continue.

> reset
> setup: point(name="A", x=-0.4, y=0.2), point(name="B", x=-0.1, y=0.2), line(name="AB", p1="A", p2="B", style="segment"), point(name="P", x=0.25, y=-0.2)
> ok

## 2. Measure Distance AB

Select the **Distance** tool and click `A` then `B` to measure `d(A, B)`.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. Draw Circle at P with Radius AB

Select the **Circle (Radius)** tool, click center `P`, and select the distance
measurement `d1` you just created.

> tool = circleRadius
> add = circle(center="P", radius="d1")

## 4. Place a Point on the Circle

Select the **Point on Object** tool and click anywhere on circle `c1` to place
a constrained point `p1` at distance `d(A, B)` from `P`.

> tool = pointOnLine
> add = point(on="c1")

## 5. Construct the Copied Segment

Select the **Segment** tool and connect `P` to `p1` to complete the copied
segment of length `d(A, B)`.

> tool = segment
> add = segment(p1="P", p2="p1")

## 6. Tutorial Complete

The **Compass** tool is now unlocked in the Construct toolbar menu. You can
drag `p1` around circle `c1` and the segment length remains equal to `d(A, B)`.

> ok
