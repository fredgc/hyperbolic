---
title: Hyperbolic Geometry
---

This application models **hyperbolic geometry** within the **Poincaré Disk
model** ($\mathbb{D} = \{z \in \mathbb{C} : |z| < 1\}$).

In the Poincaré disk, all of neutral geometry (Euclid's postulates without the
parallel postulate) holds, while the parallel postulate fails: given a line
$L$ and an external point $P \notin L$, there are **infinitely many** distinct
lines through $P$ that never meet $L$.

## 1. The Poincaré Disk Model

* **Points**: Every point in hyperbolic space lies inside the open unit disk
  $|z| < 1$. Points on the boundary circle $|z| = 1$ are points at infinity
  (ideal boundary points $\partial \mathbb{D}$).

* **Lines (Geodesics)**: Hyperbolic straight lines are Euclidean circular arcs
  that meet the unit circle at right angles ($90^\circ$), or Euclidean
  diameters passing through the origin.

* **Conformal Angles**: The Poincaré disk is conformal—the angle between two
  hyperbolic lines equals the Euclidean angle between their tangent vectors at
  their intersection.

* **Triangles & Quadrilaterals**: Triangle interior angles sum to **less than**
  $\pi$ radians ($180^\circ$). Saccheri summit angles and the fourth angle of
  a Lambert quadrilateral are strictly acute ($< 90^\circ$).

## 2. Hyperbolic Distance & Metric

As points approach the boundary of the unit disk ($|z| \to 1$), hyperbolic
distances grow exponentially toward infinity. For $u, v \in \mathbb{D}$:

$$d(u, v) = \operatorname{arcosh}\left(1 + \frac{2|u - v|^2}{(1 - |u|^2)(1 - |v|^2)}\right) = 2 \operatorname{artanh}\left|\frac{u - v}{1 - \bar{u}v}\right|$$

For a point at Euclidean radius $r = |z|$ from the origin:

$$\rho = \ln\left(\frac{1+r}{1-r}\right) = 2\operatorname{artanh}(r) \iff r = \tanh(\rho / 2)$$

## 3. Hyperbolic Circles

A hyperbolic circle of radius $\rho$ centered at $P \in \mathbb{D}$ is an
ordinary Euclidean circle contained strictly inside the unit disk. Its
Euclidean center is shifted toward the origin relative to the true hyperbolic
center $P$. With $p = |P|$ and $t = \tanh(\rho / 2)$:

* **Euclidean center**:

  $$C_E = \frac{1 - t^2}{1 - p^2 t^2} P$$

* **Euclidean radius**:

  $$R_E = \frac{(1 - p^2) t}{1 - p^2 t^2}$$

## 4. Constructions in the Disk

* **Hyperbolic Straightedge**: Through any two distinct points $P, Q \in
  \mathbb{D}$, invert $P$ across the unit circle to get $P' = P / |P|^2$. The
  unique Euclidean circle through $P, Q, P'$ meets the unit circle orthogonally
  (or is a diameter if $P, Q, 0$ are collinear).

* **Hyperbolic Compass**: Given center $P$ and either a point $Q$ or numeric
  radius $\rho$, render the Euclidean circle using $C_E$ and $R_E$ above.

## 5. Isometries & Möbius Transformations

Hyperbolic translations and rotations are disk automorphisms (Möbius
transformations):

$$z \mapsto e^{i\theta} \frac{z - a}{1 - \bar{a} z}, \quad |a| < 1, \; \theta \in \mathbb{R}$$

Use **Möbius Move** to smoothly drag any point to the center of the disk while
preserving all hyperbolic distances, circles, and conformal angles.

## 6. Further Reading

* [Wikipedia: Poincaré disk model](https://en.wikipedia.org/wiki/Poincar%C3%A9_disk_model)

* [Wikipedia: Constructions in hyperbolic geometry](https://en.wikipedia.org/wiki/Constructions_in_hyperbolic_geometry)

* [Wikipedia: Circle inversion](https://en.wikipedia.org/wiki/Inversive_geometry#Circle_inversion)

* [NonEuclid Interactive Poincaré Disk Info](https://www.cs.unm.edu/~joel/NonEuclid/)
