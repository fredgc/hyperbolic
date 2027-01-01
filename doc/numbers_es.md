---
title: Números y deslizadores
---

Los números representan parámetros libres, distancias medidas, ángulos,
coordenadas y sumas. Aparecen en el panel **Parámetros / Números** junto al
lienzo o debajo de él.

## Crear números

* **Número libre**: Selecciona la herramienta **Número libre** en el menú Medir
  y luego haz clic en el botón **+** en la parte inferior del panel Parámetros
  para añadir un parámetro escalar editable.

* **Distancia**: Selecciona la herramienta **Distancia** y haz clic en dos
  puntos.

* **Ángulo**: Selecciona la herramienta **Ángulo** y haz clic en tres puntos
  (primer punto, vértice, segundo punto).

* **Coordenadas (X / Y)**: Selecciona **Coord X** o **Coord Y** y haz clic en
  un punto. En geometría esférica informan longitud y latitud.

* **Sumar números**: Selecciona **Sumar números**, elige dos o más números en
  el panel Parámetros y haz clic en **Listo**.

## Editar nombres, valores y unidades

* **Renombrar**: Selecciona un número y edita su nombre en el campo de nombre
  de la barra de herramientas (por ejemplo, renombrando `d1` a `R`).

* **Cambiar unidades (ángulos)**: Haz clic en la etiqueta de unidad `rad` / `°`
  junto a un ángulo (o a una suma de ángulos) para alternar entre radianes y
  grados.

* **Bloquear / Desbloquear**: Haz clic en el icono de candado para bloquear una
  distancia o ángulo medido. Al bloquearlo, arrastrar los puntos conectados
  ajusta los ancestros desbloqueados para conservar el valor bloqueado.

## Usar el deslizador y los límites

Haz clic en cualquier número en el panel Parámetros para vincularlo al
deslizador interactivo debajo del lienzo.

* **Ajustar**: Arrastra el control del deslizador para cambiar parámetros
  libres o resolver distancias y ángulos derivados en tiempo real.

* **Animación**: Usa los botones de reproducción/velocidad del deslizador para
  animar suavemente un número entre sus límites. La animación se detiene
  automáticamente en el extremo o si el solucionador alcanza un límite
  geométrico (como la distancia $\pi$ en una esfera).

* **Cambiar límites Mín / Máx**: Haz clic derecho o doble toque en cualquiera
  de los extremos del deslizador (o clic derecho en el número en el panel
  Parámetros) para abrir el diálogo Límites y fijar valores personalizados de
  **Mín** y **Máx**.

## Reordenar números

Selecciona **Reordenar números** en el menú Medir para mostrar asas de arrastre
en el panel Parámetros y reordenar la lista.
