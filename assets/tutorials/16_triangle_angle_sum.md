# 16. Triangle Angle Sum

Explore how the sum of the interior angles of a triangle behaves in Hyperbolic
($< \pi$), Euclidean ($= \pi$), and Spherical ($> \pi$) geometry, and how it
changes with triangle size.

## 1. Setup a Triangle

We start with triangle `ABC`. Click Continue to measure its interior angles
and compare their sum across geometries.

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
`α 2`, and `α 3`) in the Parameters panel, and click **Done**. The sum `sum1`
depends on which geometry you are using: strictly less than
$\pi \approx 3.142\text{ rad}$ ($180^\circ$) in Hyperbolic, equal to $\pi$ in
Euclidean, and strictly greater than $\pi$ in Spherical.

> tool = sumNumbers
> add = sum(numbers="α 1,α 2,α 3")

## 6. Resize the Triangle

:::hyperbolic
Switch to **Select** and drag vertex `C` toward `(0.0, 0.85)` near the boundary
to make the triangle larger. Watch `sum1` decrease as the triangle grows—in
hyperbolic geometry, the angle defect $\pi - (\alpha + \beta + \gamma)$ equals
the hyperbolic area of the triangle.
:::
:::euclidean
Switch to **Select** and drag vertex `C` toward `(0.0, 0.85)` to make the
triangle larger. Notice that `sum1` stays constant at
$\pi \approx 3.142\text{ rad}$ ($180^\circ$) no matter how big or small the
triangle is.
:::
:::spherical
Switch to **Select** and drag vertex `C` toward `(0.0, 0.85)` to make the
triangle larger. Watch `sum1` increase as the triangle grows—in spherical
geometry, the angle excess $(\alpha + \beta + \gamma) - \pi$ equals the area
of the triangle on the unit sphere.
:::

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

The triangle angle sum distinguishes the three geometries:

- In **Hyperbolic** geometry, the sum is strictly less than $\pi$ radians
  ($180^\circ$); shrinking the triangle brings it closer to $\pi$, and growing
  it pushes the sum toward $0$.

- In **Euclidean** geometry, the sum is always exactly $\pi$ radians
  ($180^\circ$), regardless of size.

- In **Spherical** geometry, the sum is strictly greater than $\pi$ radians
  ($180^\circ$); growing the triangle increases the angle sum.

> ok
