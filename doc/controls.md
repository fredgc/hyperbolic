---
title: Toolbar Guide
---

The toolbar is organized into six tool groups matching the layout from left to
right. Click a tool button to activate it, or click the small dropdown arrow
next to the active group to switch tools inside that group.

For details on numeric parameters and sliders, see **Numbers & Sliders**. For
object properties and hiding/locking, see **Objects & Object List**.

## 1. Navigate (Select & View)

* **Select (`Esc`)**: Click objects to select, drag free or constrained points,
  or drag derived objects using the constraint solver. Clicking the same spot
  repeatedly cycles through overlapping objects.

* **Möbius Move** *(Hyperbolic only)*: Drag anywhere on the disk to apply a
  hyperbolic translation (isometry) that moves another region to the center
  while preserving all hyperbolic distances and angles.

* **Pan & Zoom / 3D Rotate & Zoom (`Z`)**:
  * In **Euclidean** and **Hyperbolic**, drag to pan and scroll/pinch to zoom.
  * In **Spherical**, drag to rotate the 3D globe and scroll/pinch to zoom.

* **Reset View (`Home`)**: Available in the **Navigate** menu to return to the
  default center and zoom.

## 2. Points

* **Point (`P`)**: Place a free point on the canvas.

* **Point on Object**: Place a point constrained to slide along an existing
  line, ray, segment, or circle.

* **Midpoint**: Construct the midpoint between two points *(unlocked by
  Tutorial 4)*.

* **Intersection (`I`)**: Click two lines or circles to mark their intersection
  point(s).

## 3. Lines

* **Line (`L`)**: Draw a full line (geodesic / great circle) through two points.

* **Segment**: Draw a finite segment between two points.

* **Ray**: Draw a ray starting at the first point and extending through the
  second.

* **Extend Line**: Extend an existing segment or ray into a full line.

## 4. Circles

* **Circle (`C`)**: Click a center point, then a second point on the circle.

* **Circle (Radius)**: Click a center point, then select an existing number
  object in the Parameters panel as the radius.

## 5. Construct

Higher-level construction tools unlock as you complete the corresponding
tutorials (or unlock all immediately via **Settings -> Show All Tools**):

* **Equilateral Triangle**: Construct an equilateral triangle on a base pair
  of points *(Tutorial 9)*.

* **Perp. Bisector**: Construct the perpendicular bisector of two points
  *(Tutorial 4)*.

* **Angle Bisector**: Bisect the angle formed by three points *(Tutorial 6)*.

* **Perpendicular**: Construct a line perpendicular to a given line through a
  point *(Tutorials 7 & 8)*.

* **Compass**: Transfer a distance between two points to a new center
  *(Tutorial 10)*.

## 6. Measure

The **Measure** menu lives on the Parameters / Numbers panel:

* **Free Number**: Show the **+** button to add a free parameter.

* **Distance**: Measure distance between two points.

* **Angle**: Measure the angle formed by three points (first, vertex, second).

* **Coord X / Coord Y**: Measure coordinates (longitude/latitude on the
  sphere).

* **Sum Numbers**: Create a number equal to the sum of two or more selected
  numbers.

* **Reorder Numbers**: Toggle drag handles to reorder numbers in the panel.

## Selected Object Bar & Shortcuts

When an object is selected, the toolbar displays its name (click to rename),
**Color** picker, **Hide/Show**, **Lock/Unlock**, and **Delete** controls.
Standard shortcuts (`Ctrl+Z` Undo, `Ctrl+Y` Redo, `Ctrl+C`/`V`/`X`, `Ctrl+N`,
`Ctrl+O`) are supported on desktop/web.
