# 7. Perpendicular por un punto en una recta

Construye una geodésica perpendicular a la recta `L` que pase por un punto `P`
sobre `L`. Completar este tutorial desbloquea la herramienta **Perpendicular**.

## 1. Recta L y punto P iniciales

Comenzamos con la recta `L` y un punto `P` sobre `L`. Haz clic en Continuar.

> reset
> setup: point(name="P", x=0.0, y=0.0), point(name="A", x=0.35, y=0.0, hidden=true), line(name="L", p1="A", p2="P")
> ok

## 2. Trazar una circunferencia centrada en P

Selecciona la herramienta **Circunferencia** y traza una circunferencia
centrada en `P`.

> tool = circle
> add = circle(center="P")

## 3. Intersecar la circunferencia con la recta L

Selecciona la herramienta **Intersección** e interseca la nueva circunferencia
con la recta `L` para crear dos puntos (`x1` y `x2`) equidistantes de `P`.

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. Construir la recta perpendicular

Selecciona la herramienta **Mediatriz** y haz clic en los dos nuevos puntos de
intersección (`x1` y `x2`) para construir la mediatriz, que pasa por `P`
formando un ángulo recto con `L`.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. Tutorial completado

La herramienta **Perpendicular** ya está desbloqueada en el menú Construir de
la barra de herramientas.

> ok
