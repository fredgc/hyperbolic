# 17. Triangles Don't Tile

In Euclidean geometry, six equilateral triangles meet neatly around a single
vertex ($6 \times 60^\circ = 360^\circ$). Construct a ring of six hyperbolic
equilateral triangles around a shared vertex to see why they leave a gap—and
how they get closer to tiling when you shrink them.

## 1. Setup Center A and Radius Point B

We start with a center vertex `A` at the origin and a second vertex `B` near
`(0.65, 0.0)`, connected by segment `AB`. Click Continue.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.65, y=0.0), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Construct the First Equilateral Triangle

Select the **Equilateral △** tool from the Construct menu and click `A`, then
`B` to construct the first equilateral triangle (`ABp1`).

> tool = equilateralTriangle
> construct = equilateral_triangle(p1="A", p2="B")

## 3. Build Five More Triangles Around A

Keep using the **Equilateral △** tool to attach five more equilateral
triangles around the common vertex `A`, each sharing an edge with the
previous triangle:

1. Click `A`, then `p1` (creates `p2`).

2. Click `A`, then `p2` (creates `p3`).

3. Click `A`, then `p3` (creates `p4`).

4. Click `A`, then `p4` (creates `p5`).

5. Click `A`, then `p5` (creates `p6`).

Notice the wide gap left between the sixth triangle and segment `AB`!

> construct = equilateral_triangle(p1="A", p2="p1")
> construct = equilateral_triangle(p1="A", p2="p2")
> construct = equilateral_triangle(p1="A", p2="p3")
> construct = equilateral_triangle(p1="A", p2="p4")
> construct = equilateral_triangle(p1="A", p2="p5")

## 4. Measure One Vertex Angle in Degrees

Select the **Angle** tool and click `B`, `A`, `p1` to measure the vertex
angle `α 1` of one equilateral triangle. Then click the `rad` unit badge next
to `α 1` in the Parameters panel to display it in degrees (`°`). Notice it is
strictly less than $60^\circ$.

> tool = measureAngle
> add = angle(p1="B", vertex="A", p2="p1")
> unit = "α 1" -> deg

## 5. Shrink the Triangles

Switch to the **Select** tool and drag `B` closer to `A` (near `(0.15, 0.0)`).
Because all six triangles depend on `AB`, they all shrink together. Watch
`α 1` approach $60^\circ$ and the gap between the sixth triangle and `AB`
nearly close—small hyperbolic triangles behave almost like Euclidean ones!

> tool = select
> drag = B(x=0.15, y=0.0, tol=0.12)

## 6. Tutorial Complete

In hyperbolic geometry, equilateral triangles have angles strictly less than
$60^\circ$, so six of them never close a full $360^\circ$ around a vertex.
If you shrink them, the gap approaches zero; if you make them large enough
for each angle to reach $360^\circ / 7 \approx 51.43^\circ$, you can fit
**seven** equilateral triangles around a single vertex instead of six!

> ok
