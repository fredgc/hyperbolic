# 1. Introduction: Using the Hyperbolic Geometry Tool

Learn how to construct points, geodesic lines, and circles in the Poincaré
disk, and how to navigate hyperbolic space using Möbius translations.

## 1. Welcome to the Poincaré Disk

The Poincaré disk represents the entire infinite hyperbolic plane inside the
unit circle. Straight lines (geodesics) appear as circular arcs orthogonal to
the boundary, or diameters through the center.

Click Continue to begin.

> reset
> ok

## 2. Select the Point Tool

Select the **Point** tool from the toolbar.

> tool = point

## 3. Place Two Points

Click inside the disk near `(0.0, 0.0)` to place your first point.

> add = point(x=0.0, y=0.0)

## 4. Place a Second Point

Click near `(0.4, 0.2)` to place a second point.

> add = point(x=0.4, y=0.2)

## 5. Draw a Geodesic Line

Switch to the **Line** tool and click both points to draw the unique
hyperbolic line through them.

> tool = line
> add = line

## 6. Draw a Hyperbolic Circle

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

You now know the core tools for drawing and navigating in the Poincaré disk.

> ok
