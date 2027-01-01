# 13. Perpendicular Comum de Ultraparalelas

:::euclidean
Este tutorial só funciona na geometria hiperbólica (retas euclidianas nunca
são ultraparalelas).
:::
:::spherical
Este tutorial só funciona na geometria hiperbólica (círculos máximos distintos
sempre se intersectam).
:::
:::hyperbolic
Construa a única geodésica ortogonal a duas retas hiperbólicas ultraparalelas
arbitrárias (não simétricas) usando a construção geral de régua e compasso de
Hilbert.

## 1. Configurar Duas Retas Ultraparalelas Assimétricas

Começamos com duas retas ultraparalelas: `L1` (por `A` e `B`) e `L2` (por `P`
e `Q`). Observe que `A` está mais perto de `L2` do que `B`, portanto as duas
retas não são simétricas. Clique em Continuar.

> reset
> setup: point(name="A", x=-0.45, y=0.25), point(name="B", x=0.45, y=0.45), line(name="L1", p1="A", p2="B"), point(name="P", x=-0.5, y=0.0, hidden=true), point(name="Q", x=0.5, y=0.0, hidden=true), line(name="L2", p1="P", p2="Q")
> ok

## 2. Baixar Perpendiculares de A e B a L2

Selecione a ferramenta **Perpendicular** e baixe perpendiculares de `A` (`L3`)
e `B` (`L4`) para `L2`.

> tool = perpendicular
> construct = perpendicular(line="L2", point="A")
> construct = perpendicular(line="L2", point="B")

## 3. Marcar os Pés das Perpendiculares

Selecione a ferramenta **Interseção** e intersecte `L3` com `L2` (pé `x1`) e
`L4` com `L2` (pé `x2`).

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> construct = intersection(obj1="L4", obj2="L2")

## 4. Medir a Distância de A a x1

Selecione a ferramenta **Distância** e clique em `A` e depois em `x1` para
medir `A-x1 = d(A, x1)`.

> tool = measureDistance
> add = distance(p1="A", p2="x1")

## 5. Transferir a Distância A-x1 para L4

Selecione **Círculo (Raio)**, clique em `x2` e escolha `A-x1` para desenhar o
círculo `C1` de raio `d(A, x1)`.

> tool = circleRadius
> add = circle(center="x2", radius="A-x1")

## 6. Marcar o Ponto C na Mesma Altura em L4

Selecione a ferramenta **Interseção** e intersecte `C1` com `L4` para marcar
`x3` e `x4`. O ponto do mesmo lado de `L2` que `B` tem a mesma distância até
`L2` que `A`.

> tool = intersection
> construct = intersection(obj1="C1", obj2="L4")

## 7. Ocultar C1 e a Interseção Não Utilizada (Opcional)

Você não precisa mais do círculo `C1` nem da interseção inferior em `L4`
(aquela do lado oposto de `L2` em relação a `B`). Você pode ocultá-los pela
lista de **Objetos** (ícone de olho), clicar em **Faça por mim** para
ocultá-los ou clicar em **Continuar** para deixá-los visíveis.

> optional_hide = C1, other_side(x3|x4, L2, B)

## 8. Desenhar o Círculo de Referência em A

Para transladar `L1` ao longo de `L2` de `x1` para `x2`, selecione a
ferramenta **Círculo** e desenhe o círculo `C2` centrado em `A` passando por
`x1`.

> tool = circle
> add = circle(center="A", point="x1")

## 9. Intersectar C2 com L1

Selecione a ferramenta **Interseção** e intersecte `C2` com `L1` para marcar
`x5` e `x6`.

> tool = intersection
> construct = intersection(obj1="C2", obj2="L1")

## 10. Desenhar o Primeiro Triângulo de Referência

Para copiar o ângulo entre `L3` e `L1` para `x4` em `L4`, construiremos um
triângulo congruente usando **LLL** (Lado-Lado-Lado): copiar os três
comprimentos de lado garante que os ângulos também coincidam.

Os pontos `A`, `x1` e `x5` já têm dois lados em `L3` e `L1`. Selecione a
ferramenta **Segmento** e conecte `x1` a `x5` para fechar o triângulo
`△A x1 x5`.

> tool = segment
> add = segment(p1="x1", p2="x5")

## 11. Medir a Corda do Ângulo

Selecione a ferramenta **Distância** e clique em `x1` e depois em `x5` para
medir o terceiro lado `x1-x5 = d(x1, x5)`.

> tool = measureDistance
> add = distance(p1="x1", p2="x5")

## 12. Desenhar o Círculo Correspondente em x4

Agora construímos o triângulo congruente `△x4 x2 x7` em `x4`. O primeiro lado
`x4-x2` já corresponde a `A-x1` (do círculo `C1`).

Selecione a ferramenta **Círculo** e desenhe o círculo `C3` centrado em `x4`
(o ponto de interseção do mesmo lado de `L2` que `B`) passando por `x2`
(correspondendo ao raio `A-x1 = A-x5`).

> tool = circle
> add = circle(center="x4", point="x2")

## 13. Transferir a Corda do Ângulo para x2

Selecione **Círculo (Raio)**, clique em `x2` e escolha `x1-x5` para desenhar o
círculo `C4`. Isso transfere o terceiro lado (comprimento da corda `x1-x5`)
para `x2`.

> tool = circleRadius
> add = circle(center="x2", radius="x1-x5")

## 14. Intersectar C3 e C4

Selecione a ferramenta **Interseção** e intersecte `C3` com `C4` (`x7` e
`x8`). O ponto de interseção do lado direito de `L4` (`x7`) é o terceiro
vértice do nosso triângulo copiado.

> tool = intersection
> construct = intersection(obj1="C3", obj2="C4")

## 15. Desenhar o Segundo Triângulo

Selecione a ferramenta **Segmento** e conecte `x2` a `x7` para fechar o
triângulo `△x4 x2 x7` (com `x4-x2` em `L4` e `x4-x7` concluído em seguida).

Todos os três pares de lados são iguais:

- `d(x4, x2) = d(A, x1)` (de `C1`).

- `d(x4, x7) = d(A, x5)` (de `C3` e `C2`, ambos têm raio `A-x1`).

- `d(x2, x7) = d(x1, x5)` (de `C4`).

Portanto, `△x4 x2 x7 ≅ △A x1 x5` por **LLL**. Como partes correspondentes de
triângulos congruentes são congruentes, seus ângulos também coincidem — em
particular, `∠x2 x4 x7 = ∠x1 A x5`.

> tool = segment
> add = segment(p1="x2", p2="x7")

## 16. Desenhar a Reta Transladada

Selecione a ferramenta **Reta** e desenhe a reta `L5` passando por `x4` e `x7`
(a interseção do lado direito de `L4`, correspondendo a `x5`). Certifique-se
de escolher `x7` no lado **direito** de `L4` — escolher `x8` à esquerda
reflete `L1` em vez de transladá-la.

Como `x4` está à mesma distância de `L2` que `A` e `∠x2 x4 x7 = ∠x1 A x5`
pelos nossos triângulos congruentes, `L5` é `L1` transladada rigidamente ao
longo de `L2`.

> tool = line
> add = line(p1="x4", p2="x7")

## 17. Ocultar Círculos e Pontos Não Utilizados (Opcional)

Você não precisa mais dos círculos `C2`, `C3` ou `C4`, nem das duas
interseções não utilizadas (`x6` e `x8`). Você pode ocultá-los pela lista de
**Objetos**, clicar em **Faça por mim** para ocultá-los ou clicar em
**Continuar** para deixá-los visíveis.

> optional_hide = C2, C3, C4, farthest(x5|x6, B), closest(x7|x8, A)

## 18. Intersectar a Reta Transladada com L1

Selecione a ferramenta **Interseção** e intersecte `L5` com `L1` para
encontrar o ponto `x9`.

> tool = intersection
> construct = intersection(obj1="L5", obj2="L1")

## 19. Medir a Distância de x4 a x9

Selecione a ferramenta **Distância** e clique em `x4` e depois em `x9` para
medir `x4-x9`.

> tool = measureDistance
> add = distance(p1="x4", p2="x9")

## 20. Transferir x4-x9 ao Longo de L1 a Partir de A

Selecione **Círculo (Raio)**, clique em `A` e escolha `x4-x9` para desenhar o
círculo `C5`.

> tool = circleRadius
> add = circle(center="A", radius="x4-x9")

## 21. Marcar o Parceiro Equidistante em L1

Selecione a ferramenta **Interseção** e intersecte `C5` com `L1` para marcar
`x10` e `x11`. Como `L5` é `L1` transladada rigidamente ao longo de `L2`, a
interseção no lado **esquerdo** de `A` (correspondendo ao lado de `x4` em que
o ponto `x9` se encontra) é um ponto distinto exatamente à mesma distância
hiperbólica de `L2` que `x9`.

> tool = intersection
> construct = intersection(obj1="C5", obj2="L1")

## 22. Ocultar C5 e a Interseção Não Utilizada (Opcional)

Você não precisa mais do círculo `C5` nem da interseção em `L1` mais próxima
de `x9`. (Apenas a interseção mais distante no lado **esquerdo** de `A` é
necessária para o passo final.) Você pode ocultá-los pela lista de
**Objetos**, clicar em **Faça por mim** para ocultá-los ou clicar em
**Continuar** para deixá-los visíveis.

> optional_hide = C5, closest(x10|x11, x9)

## 23. Construir a Perpendicular Comum

Selecione a ferramenta **Mediatriz** e clique em `x9` e em seu parceiro
equidistante no lado esquerdo de `A` (`x10` ou `x11`). Como esses dois pontos
têm a mesma distância hiperbólica até `L2`, sua mediatriz encontra tanto `L1`
quanto `L2` em ângulos retos — ela é a única perpendicular comum.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x9", p2="farthest(x10|x11, x9)")
> output

## 24. Tutorial Concluído

Mesmo para duas retas ultraparalelas arbitrárias e assimétricas, transladar
uma reta ao longo da outra produz um par de pontos em `L1` equidistantes de
`L2`, e sua mediatriz é a única perpendicular comum.

> ok
:::

:::euclidean
Este tutorial só funciona na geometria hiperbólica.

Na geometria euclidiana, duas retas ou se intersectam ou são paralelas em
todos os lugares (nunca ultraparalelas), portanto a construção de Hilbert não
se aplica. Mude para **Hiperbólica** em **Menu -> Geometria** para executar
este tutorial.

## 1. Apenas Geometria Hiperbólica

Este tutorial só funciona na geometria hiperbólica. Mude para **Hiperbólica**
em **Menu -> Geometria**, ou clique em **Concluir** para sair.

> ok
:::

:::spherical
Este tutorial só funciona na geometria hiperbólica.

Na geometria esférica, quaisquer dois círculos máximos distintos sempre se
intersectam, portanto não existem retas ultraparalelas. Mude para
**Hiperbólica** em **Menu -> Geometria** para executar este tutorial.

## 1. Apenas Geometria Hiperbólica

Este tutorial só funciona na geometria hiperbólica. Mude para **Hiperbólica**
em **Menu -> Geometria**, ou clique em **Concluir** para sair.

> ok
:::
