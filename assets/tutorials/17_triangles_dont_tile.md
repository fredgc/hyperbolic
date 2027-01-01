# 17. Do Triangles Tile?

Construct a ring of six equilateral triangles around a shared vertex to see
whether they close a full $360^\circ$ in each geometry—and what happens when
you shrink them.

## 1. Setup Center A and Radius Point B

We start with a center vertex `A` at the origin and a second vertex `B` near
`(0.65, 0.0)`, connected by segment `AB`. Click Continue.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.65, y=0.0), line(name="", p1="A", p2="B", style="segment")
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

Notice whether there is a gap, an exact fit, or an overlap between the sixth
triangle and segment `AB`!

> construct = equilateral_triangle(p1="A", p2="p1")
> construct = equilateral_triangle(p1="A", p2="p2")
> construct = equilateral_triangle(p1="A", p2="p3")
> construct = equilateral_triangle(p1="A", p2="p4")
> construct = equilateral_triangle(p1="A", p2="p5")

## 4. Measure One Vertex Angle in Degrees

Select the **Angle** tool and click `p1`, `A`, `p2` to measure the vertex
angle `α 1` of one of the equilateral triangles. Then click the `rad` unit badge
next to `α 1` in the Parameters panel to display it in degrees (`°`). Notice how
`α 1` compares to $60^\circ$ in your current geometry: less than $60^\circ$ in
Hyperbolic, equal to $60^\circ$ in Euclidean, and greater than $60^\circ$ in
Spherical.

> tool = measureAngle
> add = angle(p1="p1", vertex="A", p2="p2")
> unit = "α 1" -> deg

## 5. Shrink the Triangles

Switch to the **Select** tool and drag `B` closer to `A` (near `(0.15, 0.0)`).
Because all six triangles depend on `AB`, they all shrink together. Watch
`α 1` approach $60^\circ$ and the gap or overlap nearly vanish—in all three
geometries, small triangles behave almost like Euclidean ones!

> tool = select
> drag = B(x=0.15, y=0.0, tol=0.12)

## 6. Tutorial Complete

Whether six equilateral triangles tile around a vertex depends on the geometry:

- In **Hyperbolic** geometry, each angle is strictly less than $60^\circ$, so
  six leave a gap. If you make them large enough to reach
  $360^\circ / 7 \approx 51.43^\circ$, you can fit **seven** around a single
  vertex.

- In **Euclidean** geometry, each angle is exactly $60^\circ$, so six tile
  neatly around a vertex ($6 \times 60^\circ = 360^\circ$).

- In **Spherical** geometry, each angle is strictly greater than $60^\circ$,
  so six overlap. Only fewer than six fit around a vertex (forming the
  tetrahedron, octahedron, and icosahedron).

> ok
