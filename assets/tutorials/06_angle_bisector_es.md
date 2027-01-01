# 6. Bisectriz de un ángulo

Biseca un ángulo usando regla y compás. Completar este tutorial desbloquea la
herramienta **Bisectriz**.

## 1. Dos semirrectas con vértice A

Comenzamos con dos semirrectas que comparten el vértice `A`, dibujadas en
colores fuertes. Haz clic en Continuar.

> reset
> setup: point(name="A", x=0.0, y=0.0, color="red"), point(name="P", x=0.5, y=0.0, color="red"), point(name="Q", x=0.22, y=0.45, color="red"), line(name="AP", p1="A", p2="P", style="ray"), line(name="AQ", p1="A", p2="Q", style="ray")
> ok

## 2. Construir una circunferencia auxiliar

Opcionalmente cambia a un color más claro con el botón de color en la barra de
herramientas, selecciona la herramienta **Circunferencia** y traza una
circunferencia centrada en `A` (por ejemplo pasando por `P`).

> tool = circle
> add = circle(center="A")

## 3. Intersecar la circunferencia con ambas semirrectas

Selecciona la herramienta **Intersección** y haz clic en la circunferencia y en
cada semirrecta para marcar dos puntos equidistantes (`x1` y `x2`) sobre las
semirrectas.

> tool = intersection
> construct = intersection(obj1="circle", obj2="AP")
> construct = intersection(obj1="circle", obj2="AQ")

## 4. Trazar dos circunferencias de igual radio en x1 y x2

Para garantizar que dos circunferencias tengan exactamente el mismo radio con
un compás, usa la distancia entre `x1` y `x2` para ambas (ya que
$d(x_1, x_2) = d(x_2, x_1)$):

1. Selecciona la herramienta **Circunferencia**.

2. Haz clic en `x1` (centro) y luego en `x2` (punto sobre la circunferencia).

3. Haz clic en `x2` (centro) y luego en `x1` (punto sobre la circunferencia).

> tool = circle
> add = circle(center="x1", point="x2")
> add = circle(center="x2", point="x1")

## 5. Intersecar las dos nuevas circunferencias

Selecciona la herramienta **Intersección** y haz clic en las dos nuevas
circunferencias para encontrar sus puntos de intersección.

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 6. Trazar la bisectriz

Opcionalmente cambia a un color intenso (como verde o morado) con el botón de
color en la barra de herramientas, selecciona la herramienta **Recta** y traza
la línea que pasa por `A` y el punto de intersección. También puedes renombrar
la bisectriz en la barra de herramientas.

> tool = line
> construct = angle_bisector(p1="P", vertex="A", p2="Q")
> output

## 7. Tutorial completado

La herramienta **Bisectriz** ya está desbloqueada en el menú Construir de la
barra de herramientas. Haz clic en **Finalizar** para completar el tutorial.

> ok
