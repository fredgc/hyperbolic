# 1. Introducción: Uso de la herramienta de geometría

:::hyperbolic
Aprende a construir puntos, rectas geodésicas y circunferencias en el disco de
Poincaré, y a navegar por el espacio hiperbólico usando traslaciones de Möbius.
:::
:::euclidean
Aprende a construir puntos, rectas y circunferencias en el plano euclidiano,
y a arrastrar e inspeccionar las construcciones.
:::
:::spherical
Aprende a construir puntos, círculos máximos y circunferencias en la esfera
unitaria, y a rotar el globo para inspeccionar las construcciones.
:::

:::hyperbolic
## 1. Bienvenido al disco de Poincaré

El disco de Poincaré representa todo el plano hiperbólico infinito dentro de la
circunferencia unitaria. Las líneas rectas (geodésicas) aparecen como arcos de
circunferencia ortogonales al borde, o diámetros que pasan por el centro.
:::
:::euclidean
## 1. Bienvenido al plano euclidiano

Estás trabajando en el plano euclidiano plano. Las líneas rectas se extienden
hasta el infinito y las circunferencias tienen un radio euclidiano constante.
:::
:::spherical
## 1. Bienvenido a la esfera unitaria

Estás trabajando en la superficie de una esfera unitaria. Las líneas rectas
(geodésicas) son círculos máximos, y la mitad trasera de la esfera se dibuja
de forma tenue.
:::

Haz clic en Continuar para comenzar.

> reset
> ok

## 2. Selecciona la herramienta Punto

Selecciona la herramienta **Punto** en la barra de herramientas.

> tool = point

## 3. Coloca dos puntos

Haz clic cerca de `(-0.35, -0.25)` para colocar tu primer punto (descentrado,
para que las líneas entre los dos puntos muestren claramente la curvatura en
geometrías no euclidianas).

> add = point(x=-0.35, y=-0.25)

## 4. Coloca un segundo punto

Haz clic cerca de `(0.4, 0.2)` para colocar un segundo punto.

> add = point(x=0.4, y=0.2)

## 5. Traza una recta geodésica

Cambia a la herramienta **Recta** y haz clic en ambos puntos para trazar la
única línea que pasa por ellos.

> tool = line
> add = line

## 6. Traza una circunferencia

Cambia a la herramienta **Circunferencia**. Haz clic en tu primer punto como
centro y luego en el segundo punto sobre la circunferencia.

> tool = circle
> add = circle

## 7. Seleccionar y arrastrar

Cambia a la herramienta **Seleccionar** y arrastra `p2` hacia `(0.2, 0.45)`
para ver cómo se actualizan la recta y la circunferencia. Si dos objetos están
muy cerca entre sí, hacer clic varias veces en el mismo punto alternará entre
los objetos cercanos.

> tool = select
> drag = p2(x=0.2, y=0.45, tol=0.25)

## 8. Traslada el disco (Mover Möbius)

Cambia a **Mover Möbius** y arrastra en cualquier parte del lienzo. Esto aplica
una isometría hiperbólica que lleva otra región del disco al centro mientras
conserva todas las distancias y ángulos hiperbólicos.

> tool = moveDisk
> move_disk

## 9. Tutorial completado

:::hyperbolic
Ahora conoces las herramientas básicas para dibujar y navegar en el disco de
Poincaré.
:::
:::euclidean
Ahora conoces las herramientas básicas para dibujar en el plano euclidiano.
:::
:::spherical
Ahora conoces las herramientas básicas para dibujar en la esfera unitaria. Usa
**Rotar 3D y Zoom** para girar la esfera e inspeccionar el hemisferio
trasero.
:::

> ok
