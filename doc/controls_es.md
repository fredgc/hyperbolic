---
title: Guía de la barra de herramientas
---

La barra de herramientas está organizada en seis grupos de herramientas que
coinciden con el diseño de izquierda a derecha. Haz clic en un botón de
herramienta para activarlo, o haz clic en la pequeña flecha desplegable junto
al grupo activo para cambiar de herramienta dentro de ese grupo.

Para detalles sobre parámetros numéricos y deslizadores, consulta **Números y
deslizadores**. Para propiedades de objetos y ocultar/bloquear, consulta
**Objetos y lista de objetos**.

## 1. Navegar (Seleccionar y ver)

* **Seleccionar (`Esc`)**: Haz clic en los objetos para seleccionarlos,
  arrastra puntos libres o restringidos, o arrastra objetos derivados usando
  el solucionador de restricciones. Hacer clic repetidamente en el mismo punto
  alterna entre los objetos superpuestos.

* **Mover Möbius** *(solo hiperbólica)*: Arrastra en cualquier parte del
  disco para aplicar una traslación hiperbólica (isometría) que lleva otra
  región al centro mientras conserva todas las distancias y ángulos
  hiperbólicos.

* **Desplazar y Zoom / Rotar 3D y Zoom (`Z`)**:

  * En **euclidiana** e **hiperbólica**, arrastra para desplazar y haz
    scroll/pellizca para hacer zoom.

  * En **esférica**, arrastra para rotar el globo 3D y haz scroll/pellizca
    para hacer zoom.

* **Restablecer vista (`Home`)**: Disponible en el menú **Navegar** para
  volver al centro y zoom predeterminados.

## 2. Puntos

* **Punto (`P`)**: Coloca un punto libre en el lienzo.

* **Punto en objeto**: Coloca un punto restringido a deslizarse a lo largo de
  una recta, rayo, segmento o circunferencia existente.

* **Punto medio**: Construye el punto medio entre dos puntos *(desbloqueado
  por el Tutorial 4)*.

* **Intersección (`I`)**: Haz clic en dos rectas o circunferencias para marcar
  su(s) punto(s) de intersección.

## 3. Rectas

* **Recta (`L`)**: Traza una recta completa (geodésica / círculo máximo) que
  pasa por dos puntos.

* **Segmento**: Traza un segmento finito entre dos puntos.

* **Rayo**: Traza un rayo que comienza en el primer punto y se extiende por el
  segundo.

* **Extender recta**: Extiende un segmento o rayo existente a una recta
  completa.

## 4. Circunferencias

* **Circunferencia (`C`)**: Haz clic en un punto central y luego en un segundo
  punto sobre la circunferencia.

* **Circunferencia (Radio)**: Haz clic en un punto central y luego selecciona
  un objeto numérico existente en el panel Parámetros como radio.

## 5. Construir

Las herramientas de construcción de mayor nivel se desbloquean al completar los
tutoriales correspondientes (o todas de inmediato mediante **Configuración ->
Mostrar todas las herramientas**):

* **Triángulo equilátero**: Construye un triángulo equilátero sobre un par
  base de puntos *(Tutorial 9)*.

* **Mediatriz**: Construye la mediatriz de dos puntos *(Tutorial 4)*.

* **Bisectriz**: Biseca el ángulo formado por tres puntos *(Tutorial 6)*.

* **Perpendicular**: Construye una recta perpendicular a una recta dada que
  pasa por un punto *(Tutoriales 7 y 8)*.

* **Compás**: Traslada una distancia entre dos puntos a un nuevo centro
  *(Tutorial 10)*.

## 6. Medir

El menú **Medir** se encuentra en el panel Parámetros / Números:

* **Número libre**: Muestra el botón **+** para añadir un parámetro libre.

* **Distancia**: Mide la distancia entre dos puntos.

* **Ángulo**: Mide el ángulo formado por tres puntos (primero, vértice,
  segundo).

* **Coord X / Coord Y**: Mide coordenadas (longitud/latitud en la esfera).

* **Sumar números**: Crea un número igual a la suma de dos o más números
  seleccionados.

* **Reordenar números**: Muestra asas de arrastre para reordenar los números en
  el panel.

## Barra de objeto seleccionado y atajos

Cuando se selecciona un objeto, la barra de herramientas muestra su nombre (haz
clic para renombrar), selector de **Color**, **Ocultar/Mostrar**,
**Bloquear/Desbloquear** y **Eliminar**. En escritorio/web se admiten los
atajos estándar (`Ctrl+Z` Deshacer, `Ctrl+Y` Rehacer, `Ctrl+C`/`V`/`X`,
`Ctrl+N`, `Ctrl+O`).
