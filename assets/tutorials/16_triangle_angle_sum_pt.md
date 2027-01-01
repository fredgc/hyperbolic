# 16. Soma dos Ângulos de um Triângulo

Explore como a soma dos ângulos internos de um triângulo se comporta na
geometria Hiperbólica ($< \pi$), Euclidiana ($= \pi$) e Esférica ($> \pi$), e
como ela muda com o tamanho do triângulo.

## 1. Configurar um Triângulo

Começamos com o triângulo `ABC`. Clique em Continuar para medir seus ângulos
internos e comparar sua soma entre geometrias.

> reset
> setup: point(name="A", x=-0.35, y=-0.25), point(name="B", x=0.35, y=-0.25), point(name="C", x=0.0, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Medir o Ângulo em A

Selecione a ferramenta **Ângulo** no menu Medir e clique em `B`, `A` e `C`
para medir o ângulo interno no vértice `A`.

> tool = measureAngle
> add = angle(p1="B", vertex="A", p2="C")

## 3. Medir o Ângulo em B

Clique em `A`, `B` e `C` para medir o ângulo interno no vértice `B`.

> add = angle(p1="A", vertex="B", p2="C")

## 4. Medir o Ângulo em C

Clique em `A`, `C` e `B` para medir o ângulo interno no vértice `C`.

> add = angle(p1="A", vertex="C", p2="B")

## 5. Somar os Três Ângulos

Selecione **Somar Números** no menu Medir, clique nos três ângulos (`α 1`,
`α 2` e `α 3`) no painel de Parâmetros e clique em **Concluir**. A soma `sum1`
depende da geometria em uso: estritamente menor que
$\pi \approx 3.142\text{ rad}$ ($180^\circ$) na Hiperbólica, igual a $\pi$ na
Euclidiana e estritamente maior que $\pi$ na Esférica.

> tool = sumNumbers
> add = sum(numbers="α 1,α 2,α 3")

## 6. Redimensionar o Triângulo

:::hyperbolic
Mude para **Selecionar** e arraste o vértice `C` em direção a `(0.0, 0.85)`
perto da fronteira para aumentar o triângulo. Observe `sum1` diminuir à medida
que o triângulo cresce — na geometria hiperbólica, o defeito angular
$\pi - (\alpha + \beta + \gamma)$ é igual à área hiperbólica do triângulo.
:::
:::euclidean
Mude para **Selecionar** e arraste o vértice `C` em direção a `(0.0, 0.85)`
para aumentar o triângulo. Observe que `sum1` permanece constante em
$\pi \approx 3.142\text{ rad}$ ($180^\circ$), não importa quão grande ou
pequeno o triângulo seja.
:::
:::spherical
Mude para **Selecionar** e arraste o vértice `C` em direção a `(0.0, 0.85)`
para aumentar o triângulo. Observe `sum1` aumentar à medida que o triângulo
cresce — na geometria esférica, o excesso angular
$(\alpha + \beta + \gamma) - \pi$ é igual à área do triângulo na esfera
unitária.
:::

> tool = select
> drag = C(x=0.0, y=0.85, tol=0.2)

## 7. Aplicar uma Transformação de Möbius

Mude para **Mover Möbius** e arraste em qualquer lugar do disco para transladar
o triângulo pelo espaço hiperbólico. Embora a forma e o tamanho euclidianos do
triângulo mudem na tela, observe `sum1` permanecer completamente constante
porque transformações de Möbius são isometrias hiperbólicas.

> tool = moveDisk
> move_disk

## 8. Tutorial Concluído

A soma dos ângulos de um triângulo distingue as três geometrias:

- Na geometria **Hiperbólica**, a soma é estritamente menor que $\pi$ radianos
  ($180^\circ$); diminuir o triângulo a aproxima de $\pi$, e aumentá-lo
  empurra a soma em direção a $0$.

- Na geometria **Euclidiana**, a soma é sempre exatamente $\pi$ radianos
  ($180^\circ$), independentemente do tamanho.

- Na geometria **Esférica**, a soma é estritamente maior que $\pi$ radianos
  ($180^\circ$); aumentar o triângulo aumenta a soma dos ângulos.

> ok
