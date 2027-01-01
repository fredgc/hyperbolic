# 14. Quadrilátero de Saccheri

Construa um quadrilátero de Saccheri com ângulos retos na base e lados iguais,
meça ambos os ângulos do topo em graus e some-os. Os ângulos do topo dependem
de qual geometria você está usando: estritamente menores que $90^\circ$ (soma
$< 180^\circ$) na hiperbólica, iguais a $90^\circ$ (soma $= 180^\circ$) na
euclidiana e estritamente maiores que $90^\circ$ (soma $> 180^\circ$) na
esférica.

## 1. Configurar o Segmento Base AB

Começamos com o segmento base `AB`. Clique em Continuar.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Levantar Perpendiculares em A e B

Selecione a ferramenta **Perpendicular** e construa retas perpendiculares a
`AB` em `A` (`L1`) e em `B` (`L2`).

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Posicionar um Ponto do Topo na Primeira Perpendicular

Selecione a ferramenta **Ponto no Objeto** e clique na perpendicular `L1`
acima de `A` para posicionar um ponto restrito `p1`.

> tool = pointOnLine
> add = point(on="L1")

## 4. Medir o Comprimento do Lado A a p1

Selecione a ferramenta **Distância** e clique em `A` e depois em `p1` para
medir o comprimento do lado `A-p1 = d(A, p1)`.

> tool = measureDistance
> add = distance(p1="A", p2="p1")

## 5. Transferir o Comprimento do Lado para B

Selecione a ferramenta **Círculo (Raio)**, clique em `B` e selecione `A-p1` no
painel Parâmetros para desenhar o círculo `C1` com raio `d(A, p1)`.

> tool = circleRadius
> add = circle(center="B", radius="A-p1")

## 6. Marcar o Segundo Ponto do Topo

Selecione a ferramenta **Interseção** e intersecte o círculo `C1` com a
perpendicular `L2` para marcar os dois pontos de interseção (`x1` e `x2`) à
mesma distância de `B`. No próximo passo, você usará aquele **acima** de `AB`
(mesmo lado que `p1`).

> tool = intersection
> construct = intersection(obj1="C1", obj2="L2")

## 7. Conectar o Segmento do Topo

Selecione a ferramenta **Segmento** e conecte `p1` ao ponto de interseção
(`x1` ou `x2`) no mesmo lado de `AB` que `p1` para formar o topo do
quadrilátero de Saccheri.

> tool = segment
> add = segment(p1="p1", p2="x1|x2")
> output

## 8. Medir Ambos os Ângulos do Topo em Graus

Selecione a ferramenta **Ângulo** para medir ambos os ângulos do topo:

1. Clique em `A`, depois em `p1` e depois no segundo ponto do topo (`x1` ou
   `x2`) para medir `α 1`.

2. Clique em `p1`, depois nesse mesmo ponto do topo (`x1` ou `x2`) e depois em
   `B` para medir `α 2`.

Em seguida, clique no emblema de unidade `rad` ao lado de `α 1` e `α 2` no
painel Parâmetros para exibir ambos em graus (`°`). Observe que os dois
ângulos do topo são iguais.

> tool = measureAngle
> add = angle(p1="A", vertex="p1", p2="x1|x2")
> add = angle(p1="p1", vertex="x1|x2", p2="B")
> unit = "α 1" -> deg
> unit = "α 2" -> deg

## 9. Somar os Ângulos do Topo

Selecione **Somar Números** no menu Medir, clique em `α 1` e `α 2` no painel
Parâmetros e clique em **Concluir**. Como ambos os ângulos do topo estão em
graus, `sum1` é exibido em graus. O valor de `sum1` depende de qual geometria
você está usando:

- Na geometria **hiperbólica**, `sum1` é estritamente menor que $180^\circ$.

- Na geometria **euclidiana**, `sum1` é igual a $180^\circ$.

- Na geometria **esférica**, `sum1` é estritamente maior que $180^\circ$.

> tool = sumNumbers
> add = sum(numbers="α 1,α 2")
> output

## 10. Tutorial Concluído

Você construiu um quadrilátero de Saccheri e mediu seus ângulos iguais do topo
em graus. Tente arrastar `p1` ao longo de `L1` e observe `α 1`, `α 2` e `sum1`
se atualizarem: na geometria hiperbólica os ângulos do topo permanecem agudos
($< 90^\circ$, soma $< 180^\circ$), na euclidiana permanecem retos ($=
90^\circ$, soma $= 180^\circ$) e na esférica são obtusos ($> 90^\circ$, soma
$> 180^\circ$) para lados pequenos.

> ok
