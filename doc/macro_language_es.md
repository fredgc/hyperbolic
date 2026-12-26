---
title: Lenguaje de macros
---

Los scripts de macros son archivos Markdown (`.hyperbolic.md`). Los
encabezados y párrafos describen la macro (y aparecen como instrucciones en
el modo tutorial), mientras que las líneas de cita que empiezan con `>`
contienen las directivas ejecutables.

## 1. Estructura del script

1.  **Título** (`# Nombre`): El primer encabezado de nivel 1 define el nombre
    visible.

2.  **Descripción**: El texto antes del primer `##` forma la descripción.

3.  **Secciones** (`## Paso`): Encabezados de nivel 2 opcionales que definen
    las páginas del tutorial.

4.  **Directivas** (`> ...`): Declaraciones de entrada, pasos de construcción
    y declaraciones de salida.

## 2. Declarar entradas

```text
> input $A: point
> input $B: point "Segundo extremo"
```

-   Los nombres empiezan con `$` seguido de letra o `_`.

-   Tipos admitidos: `point` (`pt`), `line` (`segment`, `ray`), `circle`,
    `number` (`num`).

## 3. Pasos y variables

```text
> $c1 = circle(center=$A, point=$B)
> $x1, $x2 = intersection($c1, $c2)
```

-   Las funciones aceptan argumentos nombrados o posicionales.

-   Las funciones con dos posibles salidas (`intersection`,
    `limiting_parallel`, `saccheri_summit`) aceptan una o dos variables.

-   Toda variable referenciada debe haber sido declarada o asignada antes.

## 4. Reutilizar objetos existentes (`?=`)

```text
> $ab ?= line(p1=$A, p2=$B, style=any)
> $ab = find_or_create line(p1=$A, p2=$B)
> $ab = find_or_create(line(p1=$A, p2=$B))
```

Las tres formas son equivalentes. Con `style=any` se admite cualquier estilo
de línea (recta, segmento o semirrecta).

## 5. Declarar salidas

```text
> output $center, $circ
```

Todo objeto no incluido en `output` se oculta automáticamente. Si se omite
`output`, quedan visibles las variables del último paso.

## 6. Ejemplo completo

```markdown
# Midpoint

Constructs the hyperbolic midpoint between two points.

## 1. Pick Inputs

Select two points A and B.

> input $A: point
> input $B: point

## 2. Construct Midpoint

> $ab ?= line(p1=$A, p2=$B, style=any)
> $c1 = circle(center=$A, point=$B)
> $c2 = circle(center=$B, point=$A)
> $x1, $x2 = intersection($c1, $c2)
> $bisector = line(p1=$x1, p2=$x2)
> $mid = intersection($ab, $bisector)
> output $mid
```

Consulte [Funciones de macros](macro_functions.html) o vuelva a
[Macros y scripts](macros.html).
