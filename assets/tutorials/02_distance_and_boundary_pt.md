# 2. Distância e o Limite do Universo

Explore como a distância funciona nesta geometria.

## 1. Configurar Pontos

Começamos com o ponto `A` no centro `(0, 0)` e o ponto `B` em `(0.4, 0)`.
Clique em Continuar.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.4, y=0.0)
> ok

## 2. Medir Distância

Selecione a ferramenta **Distância** e clique em `A` e depois em `B` para
medir a distância `A-B` entre eles.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. Renomear A-B para R

Selecione `A-B` no painel Parâmetros e renomeie-o para `R` usando o campo de
nome na barra de ferramentas.

> rename = A-B -> R

## 4. Mover o Ponto B

Mude para **Selecionar** e arraste `B` em direção a `(0.85, 0.0)`. Observe `R`
mudar.

> tool = select
> drag = B(x=0.85, y=0.0, tol=0.2)

## 5. Ajustar o Controle Deslizante de Distância

Selecione `R` no painel Parâmetros e ajuste seu controle deslizante para
`2.0`. Observe como os pontos se movem para que sua distância corresponda a
`R`.

> select = R
> slider = R(val=2.0, tol=0.2)

## 6. Aumentar o Limite Máximo

Clique com o botão direito ou dê um toque duplo na extremidade direita do
controle deslizante (ou clique com o botão direito em `R` no painel Parâmetros)
e defina **Máx** para pelo menos `15.0`. Em seguida, tente deslizar `R` em
direção ao novo máximo. (Na esfera, `R` ainda será limitado a $\pi$.)

> limit = R(max >= 15.0)

## 7. Tutorial Concluído

:::hyperbolic
No disco de Poincaré, o círculo limite está infinitamente distante em
distância hiperbólica, mesmo tendo raio euclidiano 1. Nesta simulação, porém,
você não pode mover um ponto até a fronteira — os pontos são limitados
ligeiramente dentro do círculo unitário, o que impõe um teto à distância
máxima simulada.
:::
:::euclidean
Na geometria euclidiana, não há fronteira. Você pode tornar a distância tão
grande quanto desejar dentro dos limites numéricos do computador. Nesta
simulação, usamos números de ponto flutuante que possuem um valor máximo.
:::
:::spherical
Na esfera unitária, não há fronteira, mas existe uma distância máxima. O mais
longe que `A` pode se afastar de `B` é o ponto antipodal, que está a uma
distância de $\pi$.
:::

> ok
