# 11. Circunferencia circunscrita e inscrita

Construye la circunferencia circunscrita y la circunferencia inscrita de un
triángulo `ABC`, ocultando las rectas auxiliares de construcción sobre la
marcha para mantener claro el diagrama.

## 1. Triángulo ABC inicial

Comenzamos con el triángulo `ABC` y sus tres lados. Haz clic en Continuar.

> reset
> setup: point(name="A", x=-0.35, y=-0.2), point(name="B", x=0.35, y=-0.2), point(name="C", x=0.12, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Construir las mediatrices

Selecciona la herramienta **Mediatriz** y construye las mediatrices de `AB` y
`BC` (`L1` y `L2`). Su intersección es el circuncentro.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="A", p2="B")
> construct = perpendicular_bisector(p1="B", p2="C")

## 3. Encontrar el circuncentro

Usa la herramienta **Intersección** para marcar el circuncentro `x1` donde se
cruzan las dos mediatrices (`L1` y `L2`).

> tool = intersection
> construct = intersection(obj1="L1", obj2="L2")
> output

## 4. Trazar la circunferencia circunscrita

Selecciona la herramienta **Circunferencia** y traza una circunferencia
centrada en el circuncentro `x1` que pase por `A` (también pasa por `B` y `C`).

> tool = circle
> add = circle(center="x1", point="A")
> output

## 5. Ocultar las mediatrices

Para mantener despejado el lienzo antes de construir la circunferencia
inscrita, oculta las dos mediatrices (`L1` y `L2`) usando el botón de lista
**Objetos** en la barra superior derecha (o seleccionando cada recta y
haciendo clic en **Ocultar** en la barra de herramientas).

> hide_intermediates(L1)
> hide_intermediates(L2)

## 6. Construir las bisectrices

Selecciona la herramienta **Bisectriz** y construye las bisectrices de `ABC` y
`BCA` (`r1` y `r2`) para localizar el incentro.

> tool = angle_bisector
> construct = angle_bisector(p1="A", vertex="B", p2="C")
> construct = angle_bisector(p1="B", vertex="C", p2="A")

## 7. Encontrar el incentro

Selecciona la herramienta **Intersección** e interseca las dos bisectrices
(`r1` y `r2`) para marcar el incentro `x2`.

> tool = intersection
> construct = intersection(obj1="r1", obj2="r2")
> output

## 8. Trazar una perpendicular al lado AB

Selecciona la herramienta **Perpendicular** y traza una perpendicular (`L3`)
desde el incentro `x2` hasta el lado `AB` para encontrar la dirección de
tangencia.

> tool = perpendicular
> construct = perpendicular(line="AB", point="x2")

## 9. Marcar el punto de tangencia en AB

Selecciona la herramienta **Intersección** e interseca la nueva perpendicular
(`L3`) con el lado `AB` para marcar el punto de tangencia `x3`.

> tool = intersection
> construct = intersection(obj1="L3", obj2="AB")

## 10. Trazar la circunferencia inscrita

Selecciona la herramienta **Circunferencia** y traza la circunferencia inscrita
centrada en el incentro `x2` que pase por el punto de tangencia `x3`. Observa
que es tangente a los tres lados del triángulo `ABC`.

> tool = circle
> add = circle(center="x2", point="x3")
> output

## 11. Ocultar las rectas de construcción restantes

Oculta las bisectrices (`r1`, `r2`) y la perpendicular trazada (`L3`) para que
solo queden visibles el triángulo `ABC`, su circunferencia circunscrita y su
circunferencia inscrita.

> hide_intermediates(r1)
> hide_intermediates(r2)
> hide_intermediates(L3)

## 12. Tutorial completado

Todo triángulo tiene una circunferencia inscrita. Que tenga una circunferencia
circunscrita depende de la geometría: en geometría euclidiana, las mediatrices
de todo triángulo se encuentran en un circuncentro; en geometría hiperbólica,
pueden no intersecarse si los vértices están demasiado separados; en geometría
esférica, los círculos máximos siempre se encuentran en pares antípodas, así
que todo triángulo esférico tiene una circunferencia circunscrita.

> ok
