# 1. Introduction: Using the Geometry Tool

:::hyperbolic
Learn how to construct points, geodesic lines, and circles in the Poincaré
disk, and how to navigate hyperbolic space using Möbius translations.
:::
:::euclidean
Learn how to construct points, straight lines, and circles in the Euclidean
plane, and how to drag and inspect constructions.
:::
:::spherical
Learn how to construct points, great-circle lines, and circles on the unit
sphere, and how to rotate the globe to inspect constructions.
:::

:::hyperbolic
## 1. Welcome to the Poincaré Disk

The Poincaré disk represents the entire infinite hyperbolic plane inside the
unit circle. Straight lines (geodesics) appear as circular arcs orthogonal to
the boundary, or diameters through the center.
:::
:::euclidean
## 1. Welcome to the Euclidean Plane

You are working in the flat Euclidean plane. Straight lines extend infinitely
and circles have ordinary constant Euclidean radius.
:::
:::spherical
## 1. Welcome to the Unit Sphere

You are working on the surface of a unit sphere. Straight lines (geodesics)
are great circles, and the back half of the sphere is drawn faintly.
:::

Click Continue to begin.

> reset
> ok

## 2. Select the Point Tool

Select the **Point** tool from the toolbar.

> tool = point

## 3. Place Two Points

Click near `(-0.35, -0.25)` to place your first point (off-center so lines
between the two points clearly show curvature in non-Euclidean geometries).

> add = point(x=-0.35, y=-0.25)

## 4. Place a Second Point

Click near `(0.4, 0.2)` to place a second point.

> add = point(x=0.4, y=0.2)

## 5. Draw a Geodesic Line

Switch to the **Line** tool and click both points to draw the unique line
through them.

> tool = line
> add = line

## 6. Draw a Circle

Switch to the **Circle** tool. Click your first point as the center, then
click your second point on the circle.

> tool = circle
> add = circle

## 7. Select and Drag

Switch to the **Select** tool and drag `p2` toward `(0.2, 0.45)` to see the
line and circle update. If two objects are very close to each other, clicking
the same spot several times will cycle through the nearby objects.

> tool = select
> drag = p2(x=0.2, y=0.45, tol=0.25)

## 8. Translate the Disk (Möbius Move)

Switch to **Möbius Move** and drag anywhere on the canvas. This applies a
hyperbolic isometry, moving another region of the disk to the center while
preserving all hyperbolic distances and angles.

> tool = moveDisk
> move_disk

## 9. Tutorial Complete

:::hyperbolic
You now know the core tools for drawing and navigating in the Poincaré disk.
:::
:::euclidean
You now know the core tools for drawing in the Euclidean plane.
:::
:::spherical
You now know the core tools for drawing on the unit sphere. Use **3D Rotate
& Zoom** to spin the sphere and inspect the back hemisphere.
:::

> ok
