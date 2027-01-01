# 2. Distance & The Edge of the Universe

Explore how distance works in this geometry.

## 1. Setup Points

We start with point `A` at the center `(0, 0)` and point `B` at `(0.4, 0)`.
Click Continue.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.4, y=0.0)
> ok

## 2. Measure Distance

Select the **Distance** tool and click `A` then `B` to measure the distance
`A-B` between them.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. Rename A-B to R

Select `A-B` in the Parameters panel and rename it to `R` using the name field
in the toolbar.

> rename = A-B -> R

## 4. Move Point B

Switch to **Select** and drag `B` toward `(0.85, 0.0)`. Watch `R` change.

> tool = select
> drag = B(x=0.85, y=0.0, tol=0.2)

## 5. Adjust the Distance Slider

Select `R` in the Parameters panel and adjust its slider to `2.0`. Notice how
the points move so their distance matches `R`.

> select = R
> slider = R(val=2.0, tol=0.2)

## 6. Raise the Maximum Limit

Right-click or double-tap the right end of the slider (or right-click `R` in
the Parameters panel) and set **Max** to at least `15.0`. Then try sliding `R`
toward the new maximum. (On the sphere, `R` will still cap at $\pi$.)

> limit = R(max >= 15.0)

## 7. Tutorial Complete

:::hyperbolic
In the Poincaré disk, the boundary circle is infinitely far away in hyperbolic
distance, even though it has Euclidean radius 1. In this simulation, however,
you cannot move a point all the way to the boundary—points are clamped
slightly inside the unit circle, which caps the maximum simulated distance.
:::
:::euclidean
In Euclidean geometry, there is no boundary. You can make the distance as
large as you want within the bounds of the computer's numerics.
In this simulation, we use floating point numbers that do have a maximum value.
:::
:::spherical
On the unit sphere, there isn't a boundary, but there is a maximum distance.
The farthest A can move from B is the antipodal point, which is $\pi$ away.
:::

> ok
