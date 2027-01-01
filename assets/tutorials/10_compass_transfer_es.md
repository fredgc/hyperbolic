# 10. Copiar segmento (traslado con compás)

Traslada una distancia `d(A, B)` a un nuevo punto central `P`. Completar este
tutorial desbloquea la herramienta **Compás**.

## 1. Segmento AB y punto objetivo P iniciales

Comenzamos con el segmento `AB` y un punto central objetivo `P`. Haz clic en
Continuar.

> reset
> setup: point(name="A", x=-0.4, y=0.2), point(name="B", x=-0.1, y=0.2), line(name="AB", p1="A", p2="B", style="segment"), point(name="P", x=0.25, y=-0.2)
> ok

## 2. Medir la distancia AB

Selecciona la herramienta **Distancia** y haz clic en `A` y luego en `B` para
medir `d(A, B)`.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. Trazar circunferencia en P con radio AB

Selecciona la herramienta **Circunferencia (Radio)**, haz clic en el centro
`P` y selecciona la medición de distancia `A-B` que acabas de crear.

> tool = circleRadius
> add = circle(center="P", radius="A-B")

## 4. Colocar un punto en la circunferencia

Selecciona la herramienta **Punto en objeto** y haz clic en cualquier lugar de
la circunferencia `C1` para colocar un punto restringido `p1` a distancia
`d(A, B)` de `P`.

> tool = pointOnLine
> add = point(on="C1")
> output

## 5. Construir el segmento copiado

Selecciona la herramienta **Segmento** y conecta `P` con `p1` para completar
el segmento copiado de longitud `d(A, B)`.

> tool = segment
> add = segment(p1="P", p2="p1")
> output

## 6. Tutorial completado

La herramienta **Compás** ya está desbloqueada en el menú Construir de la barra
de herramientas. Puedes arrastrar `p1` alrededor de la circunferencia `C1` y la
longitud del segmento se mantiene igual a `d(A, B)`.

> ok
