# 16. Hyperbolic Triangle Angle Sum

Discover why the interior angles of a hyperbolic triangle sum to less than $\pi$
radians ($180^\circ$), how the angle sum changes with triangle size, and why
Möbius transformations leave it invariant.

## 1. Setup a Hyperbolic Triangle

In Euclidean geometry, the three interior angles of any triangle always sum to
$\pi \approx 3.142\text{ rad}$ ($180^\circ$). Here we start with hyperbolic
triangle `ABC` in the Poincaré disk. Click Continue to measure its angles.

> reset
> setup: point(name="A", x=-0.35, y=-0.25), point(name="B", x=0.35, y=-0.25), point(name="C", x=0.0, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Measure the Angle at A

Select the **Angle** tool from the Measure menu, then click `B`, `A`, and `C`
to measure the interior angle at vertex `A`.

> tool = measureAngle
> add = angle(p1="B", vertex="A", p2="C")

## 3. Measure the Angle at B

Click `A`, `B`, and `C` to measure the interior angle at vertex `B`.

> add = angle(p1="A", vertex="B", p2="C")

## 4. Measure the Angle at C

Click `A`, `C`, and `B` to measure the interior angle at vertex `C`.

> add = angle(p1="A", vertex="C", p2="B")

## 5. Sum the Three Angles

Select **Sum Numbers** from the Measure menu, click all three angles (`α 1`,
`α 2`, and `α 3`) in the Parameters panel, and click **Done**. Notice that the
sum `sum1` is strictly less than $\pi \approx 3.142\text{ rad}$!

> tool = sumNumbers
> add = sum(numbers="α 1,α 2,α 3")

## 6. Resize the Triangle

Switch to **Select** and drag vertex `C` toward `(0.0, 0.85)` near the boundary
to make the triangle larger. Watch `sum1` decrease as the triangle grows—in
hyperbolic geometry, the angle defect $\pi - (\alpha + \beta + \gamma)$ equals
the hyperbolic area of the triangle.

> tool = select
> drag = C(x=0.0, y=0.85, tol=0.2)

## 7. Apply a Möbius Transform

Switch to **Möbius Move** and drag anywhere on the disk to translate the
triangle across hyperbolic space. Even though the triangle's Euclidean shape
and size change on screen, watch `sum1` stay completely constant because Möbius
transformations are hyperbolic isometries.

> tool = moveDisk
> move_disk

## 8. Tutorial Complete

Unlike Euclidean geometry, hyperbolic triangles always have angle sum less than
$\pi$ radians. Shrinking a triangle brings its angle sum closer to $\pi$,
growing it pushes the sum toward $0$, and moving it with a Möbius isometry
preserves both its angles and its area.

> ok
