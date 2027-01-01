# 13. Perpendicular común de ultraparalelas

:::euclidean
Este tutorial solo funciona en geometría hiperbólica (las rectas euclidianas
nunca son ultraparalelas).
:::
:::spherical
Este tutorial solo funciona en geometría hiperbólica (los círculos máximos
distintos siempre se intersecan).
:::
:::hyperbolic
Construye la única geodésica ortogonal a dos rectas hiperbólicas
ultraparalelas arbitrarias (no simétricas) usando la construcción general con
regla y compás de Hilbert.

## 1. Dos rectas ultraparalelas asimétricas iniciales

Comenzamos con dos rectas ultraparalelas: `L1` (por `A` y `B`) y `L2` (por `P`
y `Q`). Observa que `A` está más cerca de `L2` que `B`, así que las dos rectas
no son simétricas. Haz clic en Continuar.

> reset
> setup: point(name="A", x=-0.45, y=0.25), point(name="B", x=0.45, y=0.45), line(name="L1", p1="A", p2="B"), point(name="P", x=-0.5, y=0.0, hidden=true), point(name="Q", x=0.5, y=0.0, hidden=true), line(name="L2", p1="P", p2="Q")
> ok

## 2. Trazar perpendiculares desde A y B hacia L2

Selecciona la herramienta **Perpendicular** y traza perpendiculares desde `A`
(`L3`) y `B` (`L4`) hacia `L2`.

> tool = perpendicular
> construct = perpendicular(line="L2", point="A")
> construct = perpendicular(line="L2", point="B")

## 3. Marcar los pies de las perpendiculares

Selecciona la herramienta **Intersección** e interseca `L3` con `L2` (pie `x1`)
y `L4` con `L2` (pie `x2`).

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> construct = intersection(obj1="L4", obj2="L2")

## 4. Medir la distancia de A a x1

Selecciona la herramienta **Distancia** y haz clic en `A` y luego en `x1` para
medir `A-x1 = d(A, x1)`.

> tool = measureDistance
> add = distance(p1="A", p2="x1")

## 5. Trasladar la distancia A-x1 sobre L4

Selecciona **Circunferencia (Radio)**, haz clic en `x2` y elige `A-x1` para
trazar la circunferencia `C1` de radio `d(A, x1)`.

> tool = circleRadius
> add = circle(center="x2", radius="A-x1")

## 6. Marcar el punto C a igual altura en L4

Selecciona la herramienta **Intersección** e interseca `C1` con `L4` para
marcar `x3` y `x4`. El punto en el mismo lado de `L2` que `B` tiene la misma
distancia a `L2` que `A`.

> tool = intersection
> construct = intersection(obj1="C1", obj2="L4")

## 7. Ocultar C1 y la intersección sin usar (opcional)

Ya no necesitas la circunferencia `C1` ni la intersección inferior en `L4` (la
del lado opuesto de `L2` respecto a `B`). Puedes ocultarlas mediante la lista
**Objetos** (icono de ojo), hacer clic en **Hacerlo por mí** para ocultarlas o
hacer clic en **Continuar** para dejarlas visibles.

> optional_hide = C1, other_side(x3|x4, L2, B)

## 8. Trazar circunferencia de referencia en A

Para trasladar `L1` a lo largo de `L2` desde `x1` hasta `x2`, selecciona la
herramienta **Circunferencia** y traza la circunferencia `C2` centrada en `A`
que pase por `x1`.

> tool = circle
> add = circle(center="A", point="x1")

## 9. Intersecar C2 con L1

Selecciona la herramienta **Intersección** e interseca `C2` con `L1` para
marcar `x5` y `x6`.

> tool = intersection
> construct = intersection(obj1="C2", obj2="L1")

## 10. Trazar el primer triángulo de referencia

Para copiar el ángulo entre `L3` y `L1` hacia `x4` en `L4`, construiremos un
triángulo congruente usando **LLL** (Lado-Lado-Lado): copiar las tres
longitudes de los lados garantiza que los ángulos también coincidan.

Los puntos `A`, `x1` y `x5` ya tienen dos lados en `L3` y `L1`. Selecciona la
herramienta **Segmento** y conecta `x1` con `x5` para cerrar el triángulo
`△A x1 x5`.

> tool = segment
> add = segment(p1="x1", p2="x5")

## 11. Medir la cuerda del ángulo

Selecciona la herramienta **Distancia** y haz clic en `x1` y luego en `x5` para
medir el tercer lado `x1-x5 = d(x1, x5)`.

> tool = measureDistance
> add = distance(p1="x1", p2="x5")

## 12. Trazar circunferencia equivalente en x4

Ahora construimos el triángulo congruente `△x4 x2 x7` en `x4`. El primer lado
`x4-x2` ya coincide con `A-x1` (de la circunferencia `C1`).

Selecciona la herramienta **Circunferencia** y traza la circunferencia `C3`
centrada en `x4` (el punto de intersección del mismo lado de `L2` que `B`) que
pase por `x2` (con radio igual a `A-x1 = A-x5`).

> tool = circle
> add = circle(center="x4", point="x2")

## 13. Trasladar la cuerda del ángulo a x2

Selecciona **Circunferencia (Radio)**, haz clic en `x2` y elige `x1-x5` para
trazar la circunferencia `C4`. Esto traslada el tercer lado (longitud de cuerda
`x1-x5`) a `x2`.

> tool = circleRadius
> add = circle(center="x2", radius="x1-x5")

## 14. Intersecar C3 y C4

Selecciona la herramienta **Intersección** e interseca `C3` con `C4` (`x7` y
`x8`). El punto de intersección en el lado derecho de `L4` (`x7`) es el tercer
vértice de nuestro triángulo copiado.

> tool = intersection
> construct = intersection(obj1="C3", obj2="C4")

## 15. Trazar el segundo triángulo

Selecciona la herramienta **Segmento** y conecta `x2` con `x7` para cerrar el
triángulo `△x4 x2 x7` (con `x4-x2` en `L4` y `x4-x7` completado después).

Los tres pares de lados son iguales:

- `d(x4, x2) = d(A, x1)` (por `C1`).

- `d(x4, x7) = d(A, x5)` (por `C3` y `C2`, ambas tienen radio `A-x1`).

- `d(x2, x7) = d(x1, x5)` (por `C4`).

Así que `△x4 x2 x7 ≅ △A x1 x5` por **LLL**. Como las partes correspondientes de
triángulos congruentes son congruentes, sus ángulos también coinciden; en
particular, `∠x2 x4 x7 = ∠x1 A x5`.

> tool = segment
> add = segment(p1="x2", p2="x7")

## 16. Trazar la recta trasladada

Selecciona la herramienta **Recta** y traza la recta `L5` por `x4` y `x7` (la
intersección del lado derecho de `L4`, correspondiente a `x5`). Asegúrate de
elegir `x7` en el lado **derecho** de `L4`: elegir `x8` a la izquierda refleja
`L1` en lugar de trasladarla.

Como `x4` está a la misma distancia de `L2` que `A` y `∠x2 x4 x7 = ∠x1 A x5`
por nuestros triángulos congruentes, `L5` es `L1` trasladada rígidamente a lo
largo de `L2`.

> tool = line
> add = line(p1="x4", p2="x7")

## 17. Ocultar circunferencias y puntos sin usar (opcional)

Ya no necesitas las circunferencias `C2`, `C3` ni `C4`, ni las dos
intersecciones sin usar (`x6` y `x8`). Puedes ocultarlas mediante la lista
**Objetos**, hacer clic en **Hacerlo por mí** para ocultarlas o hacer clic en
**Continuar** para dejarlas visibles.

> optional_hide = C2, C3, C4, farthest(x5|x6, B), closest(x7|x8, A)

## 18. Intersecar la recta trasladada con L1

Selecciona la herramienta **Intersección** e interseca `L5` con `L1` para
encontrar el punto `x9`.

> tool = intersection
> construct = intersection(obj1="L5", obj2="L1")

## 19. Medir la distancia de x4 a x9

Selecciona la herramienta **Distancia** y haz clic en `x4` y luego en `x9` para
medir `x4-x9`.

> tool = measureDistance
> add = distance(p1="x4", p2="x9")

## 20. Trasladar x4-x9 sobre L1 desde A

Selecciona **Circunferencia (Radio)**, haz clic en `A` y elige `x4-x9` para
trazar la circunferencia `C5`.

> tool = circleRadius
> add = circle(center="A", radius="x4-x9")

## 21. Marcar el compañero equidistante en L1

Selecciona la herramienta **Intersección** e interseca `C5` con `L1` para
marcar `x10` y `x11`. Como `L5` es `L1` trasladada rígidamente a lo largo de
`L2`, la intersección en el lado **izquierdo** de `A` (correspondiente al lado
de `x4` donde se encuentra `x9`) es un punto distinto exactamente a la misma
distancia hiperbólica de `L2` que `x9`.

> tool = intersection
> construct = intersection(obj1="C5", obj2="L1")

## 22. Ocultar C5 y la intersección sin usar (opcional)

Ya no necesitas la circunferencia `C5` ni la intersección en `L1` más cercana a
`x9`. (Solo la intersección más lejana en el lado **izquierdo** de `A` es
necesaria para el paso final.) Puedes ocultarlas mediante la lista **Objetos**,
hacer clic en **Hacerlo por mí** para ocultarlas o hacer clic en **Continuar**
para dejarlas visibles.

> optional_hide = C5, closest(x10|x11, x9)

## 23. Construir la perpendicular común

Selecciona la herramienta **Mediatriz** y haz clic en `x9` y su compañero
equidistante en el lado izquierdo de `A` (`x10` o `x11`). Como esos dos puntos
tienen igual distancia hiperbólica a `L2`, su mediatriz corta tanto a `L1` como
a `L2` en ángulos rectos: es la única perpendicular común.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x9", p2="farthest(x10|x11, x9)")
> output

## 24. Tutorial completado

Incluso para dos rectas ultraparalelas arbitrarias y asimétricas, trasladar una
recta a lo largo de la otra produce un par de puntos en `L1` equidistantes de
`L2`, y su mediatriz es la única perpendicular común.

> ok
:::

:::euclidean
Este tutorial solo funciona en geometría hiperbólica.

En geometría euclidiana, dos rectas se intersecan o son paralelas en todas
partes (nunca son ultraparalelas), así que la construcción de Hilbert no aplica.
Cambia a **Hiperbólica** en **Menú -> Geometría** para ejecutar este tutorial.

## 1. Solo geometría hiperbólica

Este tutorial solo funciona en geometría hiperbólica. Cambia a **Hiperbólica**
en **Menú -> Geometría**, o haz clic en **Finalizar** para salir.

> ok
:::

:::spherical
Este tutorial solo funciona en geometría hiperbólica.

En geometría esférica, dos círculos máximos distintos siempre se intersecan,
así que no existen rectas ultraparalelas. Cambia a **Hiperbólica** en
**Menú -> Geometría** para ejecutar este tutorial.

## 1. Solo geometría hiperbólica

Este tutorial solo funciona en geometría hiperbólica. Cambia a **Hiperbólica**
en **Menú -> Geometría**, o haz clic en **Finalizar** para salir.

> ok
:::
