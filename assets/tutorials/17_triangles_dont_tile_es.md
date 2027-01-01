# 17. ¿Los triángulos cubren el plano?

Construye un anillo de seis triángulos equiláteros alrededor de un vértice
compartido para ver si completan $360^\circ$ en cada geometría, y qué ocurre
cuando los encoges.

## 1. Centro A y punto de radio B iniciales

Comenzamos con un vértice central `A` en el origen y un segundo vértice `B`
cerca de `(0.65, 0.0)`, conectados por el segmento `AB`. Haz clic en
Continuar.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.65, y=0.0), line(name="", p1="A", p2="B", style="segment")
> ok

## 2. Construir el primer triángulo equilátero

Selecciona la herramienta **Triángulo equilátero** en el menú Construir y haz
clic en `A` y luego en `B` para construir el primer triángulo equilátero
(`ABp1`).

> tool = equilateralTriangle
> construct = equilateral_triangle(p1="A", p2="B")

## 3. Construir cinco triángulos más alrededor de A

Sigue usando la herramienta **Triángulo equilátero** para añadir cinco
triángulos equiláteros más alrededor del vértice común `A`, cada uno
compartiendo un lado con el triángulo anterior:

1. Haz clic en `A` y luego en `p1` (crea `p2`).

2. Haz clic en `A` y luego en `p2` (crea `p3`).

3. Haz clic en `A` y luego en `p3` (crea `p4`).

4. Haz clic en `A` y luego en `p4` (crea `p5`).

5. Haz clic en `A` y luego en `p5` (crea `p6`).

Observa si hay un hueco, un ajuste exacto o un solapamiento entre el sexto
triángulo y el segmento `AB`.

> construct = equilateral_triangle(p1="A", p2="p1")
> construct = equilateral_triangle(p1="A", p2="p2")
> construct = equilateral_triangle(p1="A", p2="p3")
> construct = equilateral_triangle(p1="A", p2="p4")
> construct = equilateral_triangle(p1="A", p2="p5")

## 4. Medir el ángulo en un vértice en grados

Selecciona la herramienta **Ángulo** y haz clic en `p1`, `A`, `p2` para medir
el ángulo de vértice `α 1` de uno de los triángulos equiláteros. Luego haz
clic en la etiqueta de unidad `rad` junto a `α 1` en el panel Parámetros para
mostrarlo en grados (`°`). Observa cómo se compara `α 1` con $60^\circ$ en tu
geometría actual: menor que $60^\circ$ en hiperbólica, igual a $60^\circ$ en
euclidiana y mayor que $60^\circ$ en esférica.

> tool = measureAngle
> add = angle(p1="p1", vertex="A", p2="p2")
> unit = "α 1" -> deg

## 5. Encoger los triángulos

Cambia a la herramienta **Seleccionar** y arrastra `B` más cerca de `A` (cerca
de `(0.15, 0.0)`). Como los seis triángulos dependen de `AB`, todos se encogen
juntos. Observa cómo `α 1` se acerca a $60^\circ$ y el hueco o solapamiento
casi desaparece: en las tres geometrías, los triángulos pequeños se comportan
casi como triángulos euclidianos.

> tool = select
> drag = B(x=0.15, y=0.0, tol=0.12)

## 6. Tutorial completado

Que seis triángulos equiláteros cubran un vértice depende de la geometría:

- En geometría **hiperbólica**, cada ángulo es estrictamente menor que
  $60^\circ$, así que seis dejan un hueco. Si los haces suficientemente grandes
  para alcanzar $360^\circ / 7 \approx 51.43^\circ$, puedes encajar **siete**
  alrededor de un solo vértice.

- En geometría **euclidiana**, cada ángulo es exactamente $60^\circ$, así que
  seis encajan exactamente alrededor de un vértice ($6 \times 60^\circ =
  360^\circ$).

- En geometría **esférica**, cada ángulo es estrictamente mayor que
  $60^\circ$, así que seis se solapan. Solo caben menos de seis alrededor de un
  vértice (formando el tetraedro, el octaedro y el icosaedro).

> ok
