# 3. Möbius Translations vs. Pan & Zoom

Compare hyperbolic Möbius translations (isometries that preserve lengths and
angles) with Euclidean pan and zoom.

## 1. A Hyperbolic Triangle

We start with a triangle `ABC` formed by three geodesic segments. Click
Continue.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.55, y=0.0), point(name="C", x=0.25, y=0.45), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Measure an Interior Angle

Select the **Angle** tool and click `A`, then `B`, then `C` to measure angle
`ABC`.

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

Switch to **Pan & Zoom** and zoom in to at least `2.0x`. Up close, small
hyperbolic regions appear nearly Euclidean—whereas at a larger scale (zoomed
out), the triangle's edges look noticeably curved.

> tool = panZoom
> zoom >= 2.0

## 5. Reset the View

Open the **Navigate** menu in the toolbar and choose **Reset View** (or press
**Home**) to return to the default zoom and center.

> reset_view

## 6. Tutorial Complete

You have compared Möbius translations (hyperbolic isometries that preserve
angles and lengths while changing screen appearance) with Euclidean pan and
zoom. Click **Finish** to complete the tutorial.

> ok
