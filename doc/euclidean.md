---
title: Euclidean Geometry
---

In **Euclidean geometry**, you work in the familiar flat plane where all five
of Euclid's postulates hold.

## Model & Properties

* **Points**: Ordinary points $(x, y)$ in the infinite plane. There is no
  boundary edge—you can pan and zoom out as far as floating-point precision
  allows.

* **Lines, Rays & Segments**: Straight lines extending infinitely in both
  directions, half-lines starting at a point, and finite straight segments.

* **Parallel Postulate**: Given a line $L$ and a point $P$ not on $L$, there is
  **exactly one** line through $P$ parallel to $L$.

* **Angles & Triangles**: The interior angles of every triangle sum to exactly
  $\pi$ radians ($180^\circ$). Six equilateral triangles tile neatly around a
  single vertex ($6 \times 60^\circ = 360^\circ$).

* **Rectangles & Quadrilaterals**: Saccheri quadrilateral summit angles and
  the fourth angle of a Lambert quadrilateral are both exactly $90^\circ$.

## Scale & Conversion

To match the local tangent-plane scale of the Hyperbolic and Spherical models
near the origin, measured Euclidean distances are scaled so small drawings
convert smoothly between all three geometries:

$$d(A, B) = 2 \sqrt{(B_x - A_x)^2 + (B_y - A_y)^2}$$

## Navigation

Use **Pan & Zoom** (`Z`) to move around the plane and zoom in or out. Use
**Navigate -> Reset View** (or press **Home**) to return to the origin.

## Further Reading

* [Wikipedia: Euclidean geometry](https://en.wikipedia.org/wiki/Euclidean_geometry)

* [Wikipedia: Parallel postulate](https://en.wikipedia.org/wiki/Parallel_postulate)
