# 15. Cuadrilátero de Lambert

Construye un cuadrilátero de Lambert (un cuadrilátero con tres ángulos rectos)
y mide su cuarto ángulo en grados. El cuarto ángulo depende de la geometría:
estrictamente agudo ($< 90^\circ$) en hiperbólica, exactamente $90^\circ$ en
euclidiana y estrictamente obtuso ($> 90^\circ$) en esférica.

## 1. Segmento base AB inicial

Comenzamos con el segmento base `AB`. Haz clic en Continuar.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Levantar perpendiculares en A y B

Selecciona la herramienta **Perpendicular** y construye rectas perpendiculares
a `AB` en `A` (`L1`) y en `B` (`L2`). Estas forman los dos primeros ángulos
rectos en `A` y `B`.

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Colocar un punto en la primera perpendicular

Selecciona la herramienta **Punto en objeto** y haz clic en la perpendicular
`L1` ligeramente arriba de `A` (cerca de `(-0.25, 0.0)`) para colocar un punto
restringido `p1`.

> tool = pointOnLine
> add = point(on="L1")

## 4. Levantar el tercer ángulo recto en p1

Selecciona la herramienta **Perpendicular** y construye la recta `L3`
perpendicular a `L1` que pase por `p1`. Esto crea el tercer ángulo recto del
cuadrilátero de Lambert.

> tool = perpendicular
> construct = perpendicular(line="L1", point="p1")

## 5. Marcar el cuarto vértice

Selecciona la herramienta **Intersección** e interseca `L3` con `L2` para
marcar el cuarto vértice `x1`. (En geometría hiperbólica, si se arrastra `p1`
demasiado lejos de `AB`, `L3` y `L2` se vuelven ultraparalelas y dejan de
intersecarse.)

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> output

## 6. Medir el cuarto ángulo en grados

Selecciona la herramienta **Ángulo** y haz clic en `p1`, luego en `x1` y luego
en `B` para medir el cuarto ángulo `α 1`. Luego haz clic en la etiqueta de
unidad `rad` junto a `α 1` en el panel Parámetros para cambiarla a grados (`°`).
Observa cómo el cuarto ángulo depende de la geometría: estrictamente menor que
$90^\circ$ en hiperbólica, igual a $90^\circ$ en euclidiana (un rectángulo) y
estrictamente mayor que $90^\circ$ en esférica.

> tool = measureAngle
> add = angle(p1="p1", vertex="x1", p2="B")
> unit = "α 1" -> deg
> output

## 7. Tutorial completado

Un cuadrilátero con tres ángulos rectos (un cuadrilátero de Lambert) revela la
geometría del espacio:

- En geometría **hiperbólica**, no existen rectángulos: el cuarto ángulo es
  siempre agudo ($< 90^\circ$).

- En geometría **euclidiana**, el cuarto ángulo es siempre $90^\circ$ (un
  rectángulo).

- En geometría **esférica**, no existen rectángulos: el cuarto ángulo es obtuso
  ($> 90^\circ$) para cuadriláteros pequeños.

Dividir cualquier cuadrilátero de Saccheri por la mediatriz de su base produce
dos cuadriláteros de Lambert congruentes.

> ok
