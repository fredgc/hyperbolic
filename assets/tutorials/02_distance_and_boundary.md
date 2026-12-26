# 2. Distance & The Edge of the Universe

Explore how hyperbolic distance expands exponentially as you approach the
boundary circle of the Poincaré disk.

## 1. Setup Points

We start with point `A` at the center `(0, 0)` and point `B` at `(0.4, 0)`.
Click Continue.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.4, y=0.0)
> ok

## 2. Measure Hyperbolic Distance

Select the **Distance** tool and click `A` then `B` to measure the hyperbolic
distance `d1` between them.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. Rename d1 to R

Select `d1` in the Parameters panel and rename it to `R` using the name field
in the toolbar.

> rename = d1 -> R

## 4. Approach the Boundary

Switch to **Select** and drag `B` toward `(0.85, 0.0)` near the boundary
circle. Watch `R` grow rapidly as `B` nears the edge.

> tool = select
> drag = B(x=0.85, y=0.0, tol=0.2)

## 5. Adjust the Distance Slider

Select `R` in the Parameters panel and adjust its slider to `2.0`. Notice how
the points move so their hyperbolic distance matches `R`.

> select = R
> slider = R(val=2.0, tol=0.2)

## 6. Raise the Maximum Limit

Right-click or double-tap the right end of the slider (or right-click `R` in
the Parameters panel) and set **Max** to at least `15.0`. Then try sliding `R`
toward the new maximum.

> limit = R(max >= 15.0)

## 7. Tutorial Complete

In the Poincaré disk, the boundary circle is infinitely far away in hyperbolic
distance, even though it has Euclidean radius 1. In this simulation, however,
you cannot move a point all the way to the boundary—points are clamped
slightly inside the unit circle, which caps the maximum simulated distance.

> ok
