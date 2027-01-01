---
title: Objetos y lista de objetos
---

Toda construcción se forma con cuatro tipos de objetos: **puntos**, **rectas**
(rectas completas, rayos y segmentos), **circunferencias** y **números**.

## Qué significan los objetos en cada geometría

| Objeto             | Euclidiana                  | Esférica                            | Hiperbólica                         |
| ------------------ | --------------------------- | ----------------------------------- | ----------------------------------- |
| **Punto**          | $(x, y)$ en el plano        | Vector unitario $(x, y, z)$         | Punto en el disco abierto $|z|<1$   |
| **Recta**          | Recta infinita              | Círculo máximo completo             | Arco ortogonal o diámetro del disco |
| **Rayo**           | Semirrecta desde el origen  | Medio círculo máximo desde inicio   | Arco/diámetro hacia un punto ideal  |
| **Segmento**       | Segmento recto finito       | Arco de círculo máximo más corto    | Arco geodésico finito entre puntos  |
| **Circunferencia** | Circunferencia euclidiana   | Lugar a distancia de arco constante | Circunferencia con centro movido    |
| **Ángulo**         | Ángulo plano estándar       | Ángulo entre tangentes esféricas    | Ángulo conforme entre tangentes     |
| **Distancia**      | $2\times$ long. euclidiana  | Long. de arco máximo (máx $\pi$)    | Métrica hiperbólica (sin cota)      |

## El diálogo Lista de objetos

Abre el botón de lista **Objetos** en la barra superior derecha para
inspeccionar y editar cada objeto del dibujo actual. Cada fila incluye:

* **Icono de color (izquierda)**: Haz clic en el icono del objeto para abrir un
  menú emergente y cambiar su color de paleta (admite Deshacer/Rehacer).

* **Nombre editable**: Haz clic en el nombre para renombrar el objeto en línea.

* **Información emergente**: Pasa el cursor sobre una fila para ver cómo se creó
  el objeto (por ejemplo, *"Intersección de L1 y L2"*, *"Segmento por P y Q"* o
  *"Circunferencia centrada en A por B"*).

* **Indicador de indefinido (`link_off`)**: Aparece junto a un punto de
  intersección cuando los objetos que lo definen ya no se intersecan en la
  geometría actual (por ejemplo, después de cambiar de geometría).

* **Mostrar / Ocultar (icono de ojo)**: Alterna la visibilidad sin eliminar los
  objetos dependientes. Los objetos auxiliares ocultos siguen siendo
  restricciones activas.

* **Bloquear / Desbloquear (icono de candado)**: Fija la posición o el valor de
  un objeto. El solucionador de restricciones respeta los objetos bloqueados al
  arrastrar otras partes de la construcción.

## Seleccionar y alternar

Con la herramienta **Seleccionar** (`Esc`), haz clic en un objeto en el lienzo
para seleccionarlo. Si varios objetos se superponen en el mismo punto, hacer
clic repetidamente alterna entre ellos desde el más cercano al más lejano.
