# 3. Transformations, Pan & Zoom

:::hyperbolic
Compare hyperbolic Möbius translations (isometries that preserve lengths and
angles) with Euclidean pan and zoom.
:::
:::euclidean
Explore pan and zoom in the Euclidean plane and compare angle measurements
across geometries.
:::
:::spherical
Compare 3D sphere rotations (isometries that preserve lengths and angles) with
zooming in on the unit sphere.
:::

## 1. A Triangle

We start with a triangle `ABC` formed by three geodesic segments. Click
Continue.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.55, y=0.0), point(name="C", x=0.25, y=0.45), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Measure an Interior Angle

Select the **Angle** tool and click `A`, then `B`, then `C` to measure angle
`ABC`. Notice that the same triangle gives **different angle measures** in
each geometry: largest in Spherical, middle in Euclidean, and smallest in
Hyperbolic.

> tool = measureAngle
> add = angle(p1="A", vertex="B", p2="C")

## 3. Center Vertex B with Möbius Move

Switch to **Möbius Move** and drag `B` toward the center of the disk. Notice
that the angle measure does **not** change when we apply a Möbius
transformation—it only changes the appearance of the triangle in the Poincaré
disk, because Möbius transformations are hyperbolic isometries.

> tool = moveDisk
> move_disk(target="B", tol=0.2)

## 4. Zoom In with Pan & Zoom

:::hyperbolic
Switch to **Pan & Zoom** and zoom in to at least `2.0x`. Up close, small
hyperbolic regions appear nearly Euclidean—whereas at a larger scale (zoomed
out), the triangle's edges look noticeably curved.
:::
:::euclidean
Switch to **Pan & Zoom** and zoom in to at least `2.0x`. In Euclidean
geometry, straight lines stay straight at every zoom level.
:::
:::spherical
Switch to **3D Rotate & Zoom** and zoom in to at least `2.0x`. Up close,
small spherical regions look nearly flat—whereas zoomed out or rotated,
the great-circle edges curve outward. Rotating the sphere preserves all
distances and angles.
:::

> tool = panZoom
> zoom >= 2.0

## 5. Reset the View

Open the **Navigate** menu in the toolbar and choose **Reset View** (or press
**Home**) to return to the default zoom and center.

> reset_view

## 6. Tutorial Complete

:::hyperbolic
You have compared Möbius translations (hyperbolic isometries that preserve
angles and lengths while changing screen appearance) with Euclidean pan and
zoom. Click **Finish** to complete the tutorial.
:::
:::euclidean
You have explored pan, zoom, and angle measurement in the Euclidean plane.
Try switching geometries in **Menu -> Geometry** to compare the same triangle!
Click **Finish** to complete the tutorial.
:::
:::spherical
You have explored 3D rotation, zoom, and angle measurement on the unit sphere.
Like Möbius Move in hyperbolic geometry, rotating the sphere preserves all
lengths and angles. Click **Finish** to complete the tutorial.
:::

> ok
