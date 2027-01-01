# 16. Suma de los ángulos de un triángulo

Explora cómo se comporta la suma de los ángulos interiores de un triángulo en
geometría hiperbólica ($< \pi$), euclidiana ($= \pi$) y esférica ($> \pi$), y
cómo cambia con el tamaño del triángulo.

## 1. Triángulo inicial

Comenzamos con el triángulo `ABC`. Haz clic en Continuar para medir sus ángulos
interiores y comparar su suma entre geometrías.

> reset
> setup: point(name="A", x=-0.35, y=-0.25), point(name="B", x=0.35, y=-0.25), point(name="C", x=0.0, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Medir el ángulo en A

Selecciona la herramienta **Ángulo** en el menú Medir y haz clic en `B`, `A` y
`C` para medir el ángulo interior en el vértice `A`.

> tool = measureAngle
> add = angle(p1="B", vertex="A", p2="C")

## 3. Medir el ángulo en B

Haz clic en `A`, `B` y `C` para medir el ángulo interior en el vértice `B`.

> add = angle(p1="A", vertex="B", p2="C")

## 4. Medir el ángulo en C

Haz clic en `A`, `C` y `B` para medir el ángulo interior en el vértice `C`.

> add = angle(p1="A", vertex="C", p2="B")

## 5. Sumar los tres ángulos

Selecciona **Sumar números** en el menú Medir, haz clic en los tres ángulos
(`α 1`, `α 2` y `α 3`) en el panel Parámetros y haz clic en **Listo**. La suma
`sum1` depende de la geometría que uses: estrictamente menor que $\pi \approx
3.142\text{ rad}$ ($180^\circ$) en hiperbólica, igual a $\pi$ en euclidiana y
estrictamente mayor que $\pi$ en esférica.

> tool = sumNumbers
> add = sum(numbers="α 1,α 2,α 3")

## 6. Cambiar el tamaño del triángulo

:::hyperbolic
Cambia a **Seleccionar** y arrastra el vértice `C` hacia `(0.0, 0.85)` cerca
del borde para hacer el triángulo más grande. Observa cómo disminuye `sum1` al
crecer el triángulo: en geometría hiperbólica, el defecto angular
$\pi - (\alpha + \beta + \gamma)$ es igual al área hiperbólica del triángulo.
:::
:::euclidean
Cambia a **Seleccionar** y arrastra el vértice `C` hacia `(0.0, 0.85)` para
hacer el triángulo más grande. Observa que `sum1` permanece constante en $\pi
\approx 3.142\text{ rad}$ ($180^\circ$) sin importar cuán grande o pequeño sea
el triángulo.
:::
:::spherical
Cambia a **Seleccionar** y arrastra el vértice `C` hacia `(0.0, 0.85)` para
hacer el triángulo más grande. Observa cómo aumenta `sum1` al crecer el
triángulo: en geometría esférica, el exceso angular $(\alpha + \beta + \gamma)
- \pi$ es igual al área del triángulo en la esfera unitaria.
:::

> tool = select
> drag = C(x=0.0, y=0.85, tol=0.2)

## 7. Aplicar una transformación de Möbius

Cambia a **Mover Möbius** y arrastra en cualquier parte del disco para
trasladar el triángulo por el espacio hiperbólico. Aunque la forma y el tamaño
euclidianos del triángulo cambien en pantalla, observa que `sum1` permanece
totalmente constante porque las transformaciones de Möbius son isometrías
hiperbólicas.

> tool = moveDisk
> move_disk

## 8. Tutorial completado

La suma de los ángulos del triángulo distingue las tres geometrías:

- En geometría **hiperbólica**, la suma es estrictamente menor que $\pi$
  radianes ($180^\circ$); encoger el triángulo la acerca a $\pi$ y agrandarlo
  la empuja hacia $0$.

- En geometría **euclidiana**, la suma es siempre exactamente $\pi$ radianes
  ($180^\circ$), sin importar el tamaño.

- En geometría **esférica**, la suma es estrictamente mayor que $\pi$ radianes
  ($180^\circ$); agrandar el triángulo aumenta la suma angular.

> ok
