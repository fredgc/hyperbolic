---
title: Objects & Object List
---

Every construction is built from four object types: **points**, **lines**
(full lines, rays, and segments), **circles**, and **numbers**.

## What Objects Mean in Each Geometry

| Object      | Euclidean                  | Spherical                          | Hyperbolic                           |
| ----------- | -------------------------- | ---------------------------------- | ------------------------------------ |
| **Point**   | $(x, y)$ in the flat plane | Unit vector $(x, y, z)$ on sphere  | Point inside open unit disk $|z|<1$  |
| **Line**    | Infinite straight line     | Full great circle                  | Orthogonal arc or diameter in disk   |
| **Ray**     | Half-line from start point | Half great circle from start point | Arc/diameter to one ideal endpoint   |
| **Segment** | Finite straight segment    | Shorter great-circle arc           | Finite geodesic arc between points   |
| **Circle**  | Ordinary Euclidean circle  | Locus at constant arc length       | Euclidean circle with shifted center |
| **Angle**   | Standard planar angle      | Angle between great-circle tangent | Conformal angle between tangents     |
| **Distance**| $2\times$ Euclidean length | Great-circle arc length (max $\pi$)| Hyperbolic metric (unbounded)        |

## The Object List Dialog

Open the **Objects** list button in the top-right bar to inspect and edit
every object in the current drawing. Each row includes:

* **Color Icon (left)**: Click the object's icon to open a popup menu and
  change its palette color (supports Undo/Redo).

* **Editable Name**: Click the name to rename the object inline.

* **Hover Tooltip**: Hover over a row to see how the object was created (for
  example, *"Intersection of L1 and L2"*, *"Segment through P and Q"*, or
  *"Circle centered at A through B"*).

* **Undefined Indicator (`link_off`)**: Appears next to an intersection point
  when its defining objects no longer intersect in the current geometry (for
  example, after switching geometries).

* **Show / Hide (eye icon)**: Toggle visibility without deleting dependent
  objects. Hidden intermediate objects remain active constraints.

* **Lock / Unlock (padlock icon)**: Fix an object's position or value. The
  constraint solver respects locked objects when dragging other parts of the
  construction.

## Selecting & Cycling

With the **Select** tool (`Esc`), click an object on the canvas to select it.
If multiple objects overlap at the same spot, clicking repeatedly cycles
through them from closest to farthest.
