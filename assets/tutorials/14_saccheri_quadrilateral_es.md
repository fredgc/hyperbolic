# 14. Cuadrilátero de Saccheri

Construye un cuadrilátero de Saccheri con ángulos basales rectos y lados
iguales, mide ambos ángulos de la cima en grados y súmalos. Los ángulos de la
cima dependen de la geometría que uses: estrictamente menores que $90^\circ$
(suma $< 180^\circ$) en hiperbólica, iguales a $90^\circ$ (suma $= 180^\circ$)
en euclidiana y estrictamente mayores que $90^\circ$ (suma $> 180^\circ$) en
esférica.

## 1. Segmento base AB inicial

Comenzamos con el segmento base `AB`. Haz clic en Continuar.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Levantar perpendiculares en A y B

Selecciona la herramienta **Perpendicular** y construye rectas perpendiculares
a `AB` en `A` (`L1`) y en `B` (`L2`).

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Colocar un punto de la cima en la primera perpendicular

Selecciona la herramienta **Punto en objeto** y haz clic en la perpendicular
`L1` arriba de `A` para colocar un punto restringido `p1`.

> tool = pointOnLine
> add = point(on="L1")

## 4. Medir la longitud del lado A a p1

Selecciona la herramienta **Distancia** y haz clic en `A` y luego en `p1` para
medir la longitud del lado `A-p1 = d(A, p1)`.

> tool = measureDistance
> add = distance(p1="A", p2="p1")

## 5. Trasladar la longitud del lado a B

Selecciona la herramienta **Circunferencia (Radio)**, haz clic en `B` y
selecciona `A-p1` en el panel Parámetros para trazar la circunferencia `C1` con
radio `d(A, p1)`.

> tool = circleRadius
> add = circle(center="B", radius="A-p1")

## 6. Marcar el segundo punto de la cima

Selecciona la herramienta **Intersección** e interseca la circunferencia `C1`
con la perpendicular `L2` para marcar los dos puntos de intersección (`x1` y
`x2`) a igual distancia de `B`. En el siguiente paso usarás el que está
**arriba** de `AB` (mismo lado que `p1`).

> tool = intersection
> construct = intersection(obj1="C1", obj2="L2")

## 7. Conectar el segmento de la cima

Selecciona la herramienta **Segmento** y conecta `p1` con el punto de
intersección (`x1` o `x2`) en el mismo lado de `AB` que `p1` para formar la
cima del cuadrilátero de Saccheri.

> tool = segment
> add = segment(p1="p1", p2="x1|x2")
> output

## 8. Medir ambos ángulos de la cima en grados

Selecciona la herramienta **Ángulo** para medir ambos ángulos de la cima:

1. Haz clic en `A`, luego en `p1` y luego en el segundo punto de la cima (`x1`
   o `x2`) para medir `α 1`.

2. Haz clic en `p1`, luego en ese mismo punto de la cima (`x1` o `x2`) y luego
   en `B` para medir `α 2`.

Luego haz clic en la etiqueta de unidad `rad` junto a `α 1` y `α 2` en el panel
Parámetros para mostrar ambos en grados (`°`). Observa que los dos ángulos de
la cima son iguales.

> tool = measureAngle
> add = angle(p1="A", vertex="p1", p2="x1|x2")
> add = angle(p1="p1", vertex="x1|x2", p2="B")
> unit = "α 1" -> deg
> unit = "α 2" -> deg

## 9. Sumar los ángulos de la cima

Selecciona **Sumar números** en el menú Medir, haz clic en `α 1` y `α 2` en el
panel Parámetros y haz clic en **Listo**. Como ambos ángulos están en grados,
`sum1` se muestra en grados. El valor de `sum1` depende de la geometría que
uses:

- En geometría **hiperbólica**, `sum1` es estrictamente menor que $180^\circ$.

- En geometría **euclidiana**, `sum1` es igual a $180^\circ$.

- En geometría **esférica**, `sum1` es estrictamente mayor que $180^\circ$.

> tool = sumNumbers
> add = sum(numbers="α 1,α 2")
> output

## 10. Tutorial completado

Has construido un cuadrilátero de Saccheri y medido sus ángulos iguales de la
cima en grados. Prueba a arrastrar `p1` a lo largo de `L1` y observa cómo se
actualizan `α 1`, `α 2` y `sum1`: en geometría hiperbólica los ángulos de la
cima siguen siendo agudos ($< 90^\circ$, suma $< 180^\circ$), en euclidiana
siguen siendo rectos ($= 90^\circ$, suma $= 180^\circ$) y en esférica son
obtusos ($> 90^\circ$, suma $> 180^\circ$) para lados pequeños.

> ok
