---
title: Geometría hiperbólica
---

Esta aplicación modela la **geometría hiperbólica** dentro del **modelo del
disco de Poincaré** ($\mathbb{D} = \{z \in \mathbb{C} : |z| < 1\}$).

En el disco de Poincaré se cumple toda la geometría neutra (los postulados de
Euclides sin el postulado de las paralelas), mientras que falla el postulado
de las paralelas: dada una recta $L$ y un punto externo $P \notin L$, existen
**infinitas** rectas distintas por $P$ que nunca cortan a $L$.

## 1. El modelo del disco de Poincaré

* **Puntos**: Todo punto en el espacio hiperbólico se encuentra dentro del
  disco unitario abierto $|z| < 1$. Los puntos en la circunferencia límite
  $|z| = 1$ son puntos en el infinito (puntos ideales del borde $\partial
  \mathbb{D}$).

* **Rectas (geodésicas)**: Las líneas rectas hiperbólicas son arcos de
  circunferencia euclidianos que cortan la circunferencia unitaria en ángulo
  recto ($90^\circ$), o diámetros euclidianos que pasan por el origen.

* **Ángulos conformes**: El disco de Poincaré es conforme: el ángulo entre dos
  rectas hiperbólicas es igual al ángulo euclidiano entre sus vectores
  tangentes en su intersección.

* **Triángulos y cuadriláteros**: Los ángulos interiores de un triángulo suman
  **menos de** $\pi$ radianes ($180^\circ$). Los ángulos de la cima de Saccheri
  y el cuarto ángulo de un cuadrilátero de Lambert son estrictamente agudos
  ($< 90^\circ$).

## 2. Distancia y métrica hiperbólica

A medida que los puntos se acercan al borde del disco unitario ($|z| \to 1$),
las distancias hiperbólicas crecen exponencialmente hacia el infinito. Para
$u, v \in \mathbb{D}$:

$$d(u, v) = \operatorname{arcosh}\left(1 + \frac{2|u - v|^2}{(1 - |u|^2)(1 - |v|^2)}\right) = 2 \operatorname{artanh}\left|\frac{u - v}{1 - \bar{u}v}\right|$$

Para un punto a radio euclidiano $r = |z|$ del origen:

$$\rho = \ln\left(\frac{1+r}{1-r}\right) = 2\operatorname{artanh}(r) \iff r = \tanh(\rho / 2)$$

## 3. Circunferencias hiperbólicas

Una circunferencia hiperbólica de radio $\rho$ centrada en $P \in \mathbb{D}$ es
una circunferencia euclidiana ordinaria contenida estrictamente dentro del
disco unitario. Su centro euclidiano está desplazado hacia el origen respecto
al verdadero centro hiperbólico $P$. Con $p = |P|$ y $t = \tanh(\rho / 2)$:

* **Centro euclidiano**:

  $$C_E = \frac{1 - t^2}{1 - p^2 t^2} P$$

* **Radio euclidiano**:

  $$R_E = \frac{(1 - p^2) t}{1 - p^2 t^2}$$

## 4. Construcciones en el disco

* **Regla hiperbólica**: Por dos puntos distintos cualesquiera $P, Q \in
  \mathbb{D}$, invierte $P$ respecto a la circunferencia unitaria para obtener
  $P' = P / |P|^2$. La única circunferencia euclidiana por $P, Q, P'$ corta la
  circunferencia unitaria ortogonalmente (o es un diámetro si $P, Q, 0$ son
  colineales).

* **Compás hiperbólico**: Dado un centro $P$ y un punto $Q$ o radio numérico
  $\rho$, traza la circunferencia euclidiana usando $C_E$ y $R_E$ anteriores.

## 5. Isometrías y transformaciones de Möbius

Las traslaciones y rotaciones hiperbólicas son automorfismos del disco
(transformaciones de Möbius):

$$z \mapsto e^{i\theta} \frac{z - a}{1 - \bar{a} z}, \quad |a| < 1, \; \theta \in \mathbb{R}$$

Usa **Mover Möbius** para arrastrar suavemente cualquier punto al centro del
disco conservando todas las distancias hiperbólicas, circunferencias y ángulos
conformes.

## 6. Lecturas adicionales

* [Wikipedia: Modelo del disco de Poincaré](https://es.wikipedia.org/wiki/Modelo_del_disco_de_Poincar%C3%A9)

* [Wikipedia: Geometría hiperbólica](https://es.wikipedia.org/wiki/Geometr%C3%ADa_hiperb%C3%B3lica)

* [Wikipedia: Inversión circular](https://en.wikipedia.org/wiki/Inversive_geometry#Circle_inversion)

* [NonEuclid Interactive Poincaré Disk Info](https://www.cs.unm.edu/~joel/NonEuclid/)
