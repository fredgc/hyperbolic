# 12. Paralelas (quinto postulado de Euclides)

Explora el postulado de las paralelas de Euclides en las tres geometrías
trazando una perpendicular a una recta `L`, levantando una segunda
perpendicular `L2` por `P` e inclinando una segunda recta `PQ` por `P`.

## 1. Recta L y punto externo P iniciales

Comenzamos con la recta `L` (que pasa por `A` y `B`), un punto externo `P` y un
punto de control `Q`. Haz clic en Continuar.

> reset
> setup: point(name="A", x=-0.4, y=-0.2), point(name="B", x=0.4, y=-0.2), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35), point(name="Q", x=0.45, y=0.15)
> ok

## 2. Trazar una perpendicular de P a L

Selecciona la herramienta **Perpendicular** y construye la recta `L1` que pasa
por `P` y es perpendicular a `L`.

> tool = perpendicular
> construct = perpendicular(line="L", point="P")

## 3. Levantar una perpendicular a L1 en P

Con la herramienta **Perpendicular**, construye la recta `L2` perpendicular a
`L1` en `P`. Compara cómo se relaciona `L2` con `L`:

- En geometría **euclidiana**, `L2` es la única recta que pasa por `P` paralela
  a `L`.

- En geometría **hiperbólica**, `L2` no interseca a `L` (es ultraparalela a
  `L`).

- En geometría **esférica**, `L2` sigue intersecando a `L` en dos puntos
  antípodas (aleja el zoom o rota la esfera para verlos).

> tool = perpendicular
> construct = perpendicular(line="L1", point="P")
> output

## 4. Trazar una recta inclinada por P

Selecciona la herramienta **Recta** y traza la recta `PQ` que pasa por `P` y
`Q`.

> tool = line
> add = line(p1="P", p2="Q")
> output

## 5. Inclinar PQ arrastrando Q

Cambia a la herramienta **Seleccionar** y arrastra `Q` hacia `(0.45, 0.3)` (más
cerca de `L2`) para cambiar el ángulo entre `PQ` y `L2`. Observa si `PQ`
interseca a `L`:

- En geometría **euclidiana**, `PQ` interseca a `L` para todo ángulo excepto
  cuando coincide exactamente con `L2`.

- En geometría **hiperbólica**, `PQ` deja de intersecar a `L` en todo un rango
  de ángulos alrededor de `L2`: infinitas rectas por `P` no cortan a `L`.

- En geometría **esférica**, todo círculo máximo por `P` interseca a `L`, así
  que no existen rectas paralelas.

> tool = select
> drag = Q(x=0.45, y=0.3, tol=0.15)

## 6. Tutorial completado

El número de rectas por `P` paralelas a `L` distingue las tres geometrías:

- **Euclidiana:** Exactamente **una** paralela (`L2`).

- **Hiperbólica:** **Infinitas** paralelas en un abanico alrededor de `L2`
  (delimitado por las dos paralelas límite).

- **Esférica:** **Cero** paralelas: todo par de círculos máximos distintos se
  interseca.

> ok
