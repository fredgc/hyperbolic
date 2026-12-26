---
title: Macros y scripts
---

Una **macro** es una construcción hiperbólica reutilizable empaquetada como
una sola herramienta. En lugar de repetir una secuencia de varios pasos con
regla y compás cada vez, seleccione una macro, haga clic en sus objetos de
entrada en el lienzo y la herramienta construirá toda la figura de una vez.

Las macros y los tutoriales interactivos comparten el mismo formato de script
Markdown (`.hyperbolic.md`). Puede ejecutar un script como **Macro** o como
**Tutorial** guiado paso a paso.

## 1. Cómo funcionan las macros

Al ejecutar una macro desde el menú **Construir**:

-   **Solicitudes de entrada:** La herramienta solicita en orden cada entrada
    declarada (puntos, rectas, círculos o números).

-   **Construcción reactiva:** Cada paso agrega objetos y restricciones reales
    al grafo de la escena. Mover cualquier entrada después actualiza
    automáticamente las salidas.

-   **Objetos intermedios ocultos:** Solo las variables indicadas en
    `> output ...` (o las del último paso si se omite `output`) permanecen
    visibles. Los objetos auxiliares siguen en el grafo pero ocultos.

-   **Un solo paso de deshacer:** Ejecutar una macro se registra como una
    sola acción reversible.

## 2. Administrar macros activas

Abra **Administrar macros y scripts** desde el menú **Construir** para:

-   **Activar o desactivar macros:** Use la casilla junto a cada macro
    integrada o personalizada para mostrarla u ocultarla en **Construir**.

-   **Crear y editar:** Haga clic en **+** para una plantilla, seleccione una
    macro para editarla o use **Grabar...**.

-   **Cargar, guardar y compartir:** Use **Cargar...**, **Guardar**,
    **Guardar como...** y **Compartir enlace** con almacenamiento local,
    Google Drive, archivos, portapapeles o URL compartibles.

-   **Guardar herramienta / Guardar y ejecutar:** Valida el script, lo añade a
    la lista activa y opcionalmente lo selecciona como herramienta actual.

Editar una macro integrada nunca sobrescribe la original; al guardar se crea
una copia en **Cargadas y personalizadas**.

## 3. Ejecutar como macro vs. como tutorial

| Aspecto         | Ejecutar como macro                  | Ejecutar como tutorial                  |
| --------------- | ------------------------------------ | --------------------------------------- |
| Ejecución       | Ejecuta todos los pasos a la vez     | Avanza una sección `##` por vez         |
| Entradas        | Clic en objetos existentes           | Crea objetos de ejemplo en el lienzo    |
| Intermedios     | Ocultados automáticamente            | Mostrados paso a paso                   |
| Guía            | Solo barra de solicitud de entradas  | Tarjeta flotante, resaltado y ayuda     |
| Deshacer        | Una sola transacción                 | Cada acción interactiva por separado    |

## 4. Páginas siguientes

-   [Lenguaje de macros](macro_language.html) — Sintaxis, entradas, variables,
    `find_or_create` y salidas.

-   [Funciones de macros](macro_functions.html) — Lista completa de las 20
    funciones integradas y sus argumentos.
