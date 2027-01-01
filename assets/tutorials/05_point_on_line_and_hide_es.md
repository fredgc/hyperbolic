# 5. Punto en recta

Construye un punto restringido a permanecer sobre una recta existente
intersecándola con una segunda recta.

## 1. Recta AB inicial

Nuestro objetivo es construir un punto sobre la recta `AB` usando una recta de
construcción secante. Comenzamos con la recta `AB` que pasa por los puntos `A`
y `B`. Haz clic en Continuar.

> reset
> setup: point(name="A", x=-0.4, y=0.0, color="red"), point(name="B", x=0.4, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="line")
> ok

## 2. Colocar dos puntos en lados opuestos de AB

Para construir una segunda recta que cruce `AB`, selecciona la herramienta
**Punto** y coloca dos puntos en lados opuestos de `AB`: uno arriba (`p1`) y
otro abajo (`p2`).

> tool = point
> add = point(x=0.0, y=0.35)
> add = point(x=0.0, y=-0.35)

## 3. Trazar la segunda recta

Selecciona la herramienta **Recta** y traza una recta (`L1`) que pase por `p1`
y `p2` de modo que cruce la recta `AB`.

> tool = line
> add = line(p1="p1", p2="p2")

## 4. Intersecar las dos rectas

Selecciona la herramienta **Intersección** y haz clic en la recta `AB` y la
recta `L1` para crear su punto de intersección (`x1`) sobre la recta `AB`.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection of line AB and line L1.")
> output

## 5. Tutorial completado

La recta `AB` y el nuevo punto de intersección `x1` sobre `AB` están listos.
Si deseas un diagrama más limpio, puedes ocultar los puntos auxiliares `p1`,
`p2` y la recta `L1` usando el botón de lista **Objetos** o el icono
**Ocultar** (ojo) en la barra de herramientas. Haz clic en **Finalizar
(mantener escena)** para completar el tutorial.

> ok
