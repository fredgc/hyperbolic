# 8. Perpendicular desde un punto exterior

Construye una geodésica perpendicular a la recta `L` desde un punto exterior
`P`. Completar este tutorial también desbloquea la herramienta
**Perpendicular**.

## 1. Recta L y punto exterior P iniciales

Comenzamos con la recta `L` y un punto exterior `P` por encima de `L`. Haz clic
en Continuar.

> reset
> setup: point(name="A", x=-0.4, y=0.0, hidden=true), point(name="B", x=0.4, y=0.0, hidden=true), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35)
> ok

## 2. Trazar una circunferencia que cruce la recta L

Selecciona la herramienta **Circunferencia**, haz clic en `P` como centro y haz
clic más allá de la recta `L` para que la circunferencia sea **lo bastante
grande como para intersecar la recta `L` en dos puntos**.

> tool = circle
> add = circle(center="P", intersects="L")

## 3. Intersecar la circunferencia con la recta L

Selecciona la herramienta **Intersección** e interseca la nueva circunferencia
con la recta `L` para marcar dos puntos equidistantes (`x1` y `x2`).

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. Construir la recta perpendicular

Selecciona la herramienta **Mediatriz** y haz clic en los dos nuevos puntos de
intersección (`x1` y `x2`) para construir su mediatriz, que pasa por `P` y
corta a `L` en ángulo recto.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. Tutorial completado

La herramienta **Perpendicular** ya está desbloqueada en el menú Construir de
la barra de herramientas.

> ok
