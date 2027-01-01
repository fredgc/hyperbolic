# 4. Mediatriz y punto medio

Construye la mediatriz y el punto medio del segmento `AB` usando regla y
compás. Completar este tutorial desbloquea las herramientas **Punto medio** y
**Mediatriz**.

## 1. Segmento AB inicial

Comenzamos con el segmento `AB` trazado en un color intenso. Haz clic en
Continuar.

> reset
> setup: point(name="A", x=-0.35, y=0.0, color="red"), point(name="B", x=0.35, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Trazar circunferencias auxiliares

Opcionalmente cambia a un color más claro usando el botón de color en la barra
de herramientas, luego selecciona la herramienta **Circunferencia** y traza una
circunferencia centrada en `A` que pase por `B` y una segunda circunferencia
centrada en `B` que pase por `A`.

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. Intersecar las dos circunferencias

Selecciona la herramienta **Intersección** y haz clic en ambas circunferencias
para marcar sus dos puntos de intersección (`x1` y `x2`).

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 4. Trazar y renombrar la mediatriz

Opcionalmente cambia a un color intenso (como morado o verde) usando el botón
de color en la barra de herramientas, selecciona la herramienta **Recta** y
traza la recta (geodésica) que pasa por `x1` y `x2`. También puedes renombrarla
(por ejemplo a `bisector`) en la barra de herramientas.

> tool = line
> add = line(p1="x1", p2="x2")
> output

## 5. Marcar el punto medio

Selecciona la herramienta **Intersección** y encuentra la intersección entre
la recta de `A` a `B` y la recta de `x1` a `x2`: este es el punto medio entre
`A` y `B`.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection between the line from A to B and the line from x1 to x2 — this is the midpoint between A and B.")
> output

## 6. Ocultar las dos circunferencias

Oculta las dos circunferencias auxiliares sin eliminarlas (ya que `x1` y `x2`
dependen de ellas). Puedes ocultar objetos de dos maneras:

* Haz clic en el botón de lista **Objetos** en la barra superior derecha para
  abrir la lista de objetos, luego haz clic en el icono **Ocultar** (ojo)
  junto a cada circunferencia.

* O cambia a la herramienta **Seleccionar**, selecciona cada circunferencia en
  el lienzo y haz clic en el botón **Ocultar** (ojo) en la barra de
  herramientas.

> hide_intermediates

## 7. Tutorial completado

Las herramientas **Punto medio** y **Mediatriz** ya están desbloqueadas. Haz
clic en **Finalizar (mantener escena)** para completar el tutorial.

> ok
