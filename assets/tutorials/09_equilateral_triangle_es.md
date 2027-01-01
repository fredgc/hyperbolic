# 9. Triángulo equilátero

Construye un triángulo equilátero con base `AB`. Completar este tutorial
desbloquea la herramienta **Triángulo equilátero**.

## 1. Segmento base AB inicial

Comenzamos con el segmento `AB`. Haz clic en Continuar.

> reset
> setup: point(name="A", x=-0.25, y=-0.1), point(name="B", x=0.25, y=-0.1), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Trazar circunferencias de igual radio

Selecciona la herramienta **Circunferencia**. Traza una circunferencia centrada
en `A` que pase por `B` y otra centrada en `B` que pase por `A`.

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. Intersecar las dos circunferencias

Selecciona la herramienta **Intersección** y haz clic en ambas circunferencias
para marcar sus puntos de intersección (`x1` y `x2`). Cualquiera de los dos es
equidistante de `A` y `B`.

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")
> output

## 4. Construir los lados restantes

Selecciona la herramienta **Segmento** y construye un segmento de `A` a `x1` y
otro de `B` a `x1` para completar el triángulo equilátero.

> tool = segment
> add = segment(p1="A", p2="x1")
> add = segment(p1="B", p2="x1")
> output

## 5. Ocultar las circunferencias auxiliares

Puedes ocultar objetos auxiliares sin eliminarlos (ya que `x1` sigue
dependiendo de las circunferencias). Cambia a la herramienta **Seleccionar**,
selecciona cada circunferencia y haz clic en el icono **Ocultar** (ojo) en la
barra de herramientas, o usa el botón de lista **Objetos** en la barra superior
derecha, para ocultar ambas circunferencias.

> hide_intermediates

## 6. Tutorial completado

La herramienta **Triángulo equilátero** ya está desbloqueada en el menú
Construir de la barra de herramientas.

> ok
