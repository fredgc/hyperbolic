---
title: Geometria Hiperbólica
---

Este aplicativo modela a **geometria hiperbólica** dentro do **modelo do disco
de Poincaré** ($\mathbb{D} = \{z \in \mathbb{C} : |z| < 1\}$).

No disco de Poincaré, toda a geometria neutra (os postulados de Euclides sem o
postulado das paralelas) é válida, enquanto o postulado das paralelas falha:
dada uma reta $L$ e um ponto externo $P \notin L$, existem **infinitas** retas
distintas passando por $P$ que nunca encontram $L$.

## 1. O Modelo do Disco de Poincaré

* **Pontos**: Todo ponto no espaço hiperbólico está dentro do disco unitário
  aberto $|z| < 1$. Pontos no círculo limite $|z| = 1$ são pontos no infinito
  (pontos ideais da fronteira $\partial \mathbb{D}$).

* **Retas (Geodésicas)**: Retas hiperbólicas são arcos de circunferência
  euclidianos que encontram o círculo unitário em ângulos retos ($90^\circ$),
  ou diâmetros euclidianos passando pela origem.

* **Ângulos Conformes**: O disco de Poincaré é conforme — o ângulo entre duas
  retas hiperbólicas é igual ao ângulo euclidiano entre seus vetores tangentes
  em sua interseção.

* **Triângulos e Quadriláteros**: Os ângulos internos de um triângulo somam
  **menos que** $\pi$ radianos ($180^\circ$). Os ângulos do topo de um
  quadrilátero de Saccheri e o quarto ângulo de um quadrilátero de Lambert
  são estritamente agudos ($< 90^\circ$).

## 2. Distância e Métrica Hiperbólicas

À medida que os pontos se aproximam da fronteira do disco unitário ($|z| \to
1$), as distâncias hiperbólicas crescem exponencialmente em direção ao
infinito. Para $u, v \in \mathbb{D}$:

$$d(u, v) = \operatorname{arcosh}\left(1 + \frac{2|u - v|^2}{(1 - |u|^2)(1 - |v|^2)}\right) = 2 \operatorname{artanh}\left|\frac{u - v}{1 - \bar{u}v}\right|$$

Para um ponto a um raio euclidiano $r = |z|$ da origem:

$$\rho = \ln\left(\frac{1+r}{1-r}\right) = 2\operatorname{artanh}(r) \iff r = \tanh(\rho / 2)$$

## 3. Círculos Hiperbólicos

Um círculo hiperbólico de raio $\rho$ centrado em $P \in \mathbb{D}$ é um
círculo euclidiano comum contido estritamente dentro do disco unitário. Seu
centro euclidiano é deslocado em direção à origem em relação ao verdadeiro
centro hiperbólico $P$. Com $p = |P|$ e $t = \tanh(\rho / 2)$:

* **Centro euclidiano**:

  $$C_E = \frac{1 - t^2}{1 - p^2 t^2} P$$

* **Raio euclidiano**:

  $$R_E = \frac{(1 - p^2) t}{1 - p^2 t^2}$$

## 4. Construções no Disco

* **Régua Hiperbólica**: Dados quaisquer dois pontos distintos $P, Q \in
  \mathbb{D}$, inverta $P$ em relação ao círculo unitário para obter $P' = P /
  |P|^2$. O único círculo euclidiano passando por $P, Q, P'$ encontra o
  círculo unitário ortogonalmente (ou é um diâmetro se $P, Q, 0$ forem
  colineares).

* **Compasso Hiperbólico**: Dado o centro $P$ e um ponto $Q$ ou raio numérico
  $\rho$, desenhe o círculo euclidiano usando $C_E$ e $R_E$ acima.

## 5. Isometrias e Transformações de Möbius

Translações e rotações hiperbólicas são automorfismos de disco (transformações
de Möbius):

$$z \mapsto e^{i\theta} \frac{z - a}{1 - \bar{a} z}, \quad |a| < 1, \; \theta \in \mathbb{R}$$

Use **Mover Möbius** para arrastar suavemente qualquer ponto até o centro do
disco preservando todas as distâncias hiperbólicas, círculos e ângulos
conformes.

## 6. Leitura Complementar

* [Wikipedia: Modelo do disco de Poincaré](https://en.wikipedia.org/wiki/Poincar%C3%A9_disk_model)

* [Wikipedia: Construções em geometria hiperbólica](https://en.wikipedia.org/wiki/Constructions_in_hyperbolic_geometry)

* [Wikipedia: Inversão no círculo](https://en.wikipedia.org/wiki/Inversive_geometry#Circle_inversion)

* [NonEuclid Interactive Poincaré Disk Info](https://www.cs.unm.edu/~joel/NonEuclid/)
