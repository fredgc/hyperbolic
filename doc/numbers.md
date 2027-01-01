---
title: Numbers & Sliders
---

Numbers represent free parameters, measured distances, angles, coordinates,
and sums. They appear in the **Parameters / Numbers** panel beside or below
the canvas.

## Creating Numbers

* **Free Number**: Select the **Free Number** tool from the Measure menu,
  then click the **+** button at the bottom of the Parameters panel to add an
  editable scalar parameter.

* **Distance**: Select the **Distance** tool and click two points.

* **Angle**: Select the **Angle** tool and click three points (first point,
  vertex, second point).

* **Coordinates (X / Y)**: Select **Coord X** or **Coord Y** and click a
  point. In Spherical geometry these report longitude and latitude.

* **Sum Numbers**: Select **Sum Numbers**, pick two or more numbers in the
  Parameters panel, and click **Done**.

## Editing Names, Values & Units

* **Rename**: Select a number and edit its name in the toolbar name field (for
  example, renaming `d1` to `R`).

* **Toggle Units (Angles)**: Click the `rad` / `°` unit badge next to an angle
  number (or a sum of angles) to switch between radians and degrees.

* **Lock / Unlock**: Click the padlock icon to lock a measured distance or
  angle. When locked, dragging connected points adjusts unlocked ancestors to
  preserve the locked value.

## Using the Slider & Limits

Click any number in the Parameters panel to attach it to the interactive
slider beneath the canvas.

* **Adjusting**: Drag the slider handle to change free parameters or solve
  for derived distances and angles in real time.

* **Animation**: Use the play/speed buttons on the slider to smoothly animate
  a number between its limits. Animation stops automatically at the endpoint
  or if the solver hits a geometric limit (such as distance $\pi$ on a
  sphere).

* **Changing Min / Max Limits**: Right-click or double-tap either end of the
  slider (or right-click the number in the Parameters panel) to open the
  Limits dialog and set custom **Min** and **Max** values.

## Reordering Numbers

Select **Reorder Numbers** from the Measure menu to show drag handles in the
Parameters panel and reorder the list.
