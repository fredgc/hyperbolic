# 2. Distancia y el borde del universo

Explora cómo funciona la distancia en esta geometría.

## 1. Puntos iniciales

Comenzamos con el punto `A` en el centro `(0, 0)` y el punto `B` en `(0.4, 0)`.
Haz clic en Continuar.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.4, y=0.0)
> ok

## 2. Medir distancia

Selecciona la herramienta **Distancia** y haz clic en `A` y luego en `B` para
medir la distancia `A-B` entre ellos.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. Renombrar A-B a R

Selecciona `A-B` en el panel Parámetros y renómbralo a `R` usando el campo de
nombre en la barra de herramientas.

> rename = A-B -> R

## 4. Mover el punto B

Cambia a **Seleccionar** y arrastra `B` hacia `(0.85, 0.0)`. Observa cómo
cambia `R`.

> tool = select
> drag = B(x=0.85, y=0.0, tol=0.2)

## 5. Ajustar el deslizador de distancia

Selecciona `R` en el panel Parámetros y ajusta su deslizador a `2.0`. Observa
cómo se mueven los puntos para que su distancia coincida con `R`.

> select = R
> slider = R(val=2.0, tol=0.2)

## 6. Aumentar el límite máximo

Haz clic derecho o doble toque en el extremo derecho del deslizador (o clic
derecho en `R` en el panel Parámetros) y fija **Máx** en al menos `15.0`.
Luego intenta deslizar `R` hacia el nuevo máximo. (En la esfera, `R` seguirá
limitada a $\pi$.)

> limit = R(max >= 15.0)

## 7. Tutorial completado

:::hyperbolic
En el disco de Poincaré, la circunferencia límite está infinitamente lejos en
distancia hiperbólica, aunque tenga radio euclidiano 1. En esta simulación, sin
embargo, no puedes mover un punto hasta el borde: los puntos quedan limitados
ligeramente dentro de la circunferencia unitaria, lo que acota la distancia
máxima simulada.
:::
:::euclidean
En geometría euclidiana no hay límite. Puedes hacer la distancia tan grande
como quieras dentro de los límites numéricos de la computadora. En esta
simulación usamos números de punto flotante que sí tienen un valor máximo.
:::
:::spherical
En la esfera unitaria no hay borde, pero sí existe una distancia máxima. Lo
más lejos que `A` puede moverse de `B` es el punto antípoda, que está a una
distancia de $\pi$.
:::

> ok
