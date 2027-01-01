# 9. Triângulo Equilátero

Construa um triângulo equilátero com base `AB`. Concluir este tutorial
desbloqueia a ferramenta **Triângulo Equilátero**.

## 1. Configurar o Segmento Base AB

Começamos com o segmento `AB`. Clique em Continuar.

> reset
> setup: point(name="A", x=-0.25, y=-0.1), point(name="B", x=0.25, y=-0.1), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Desenhar Círculos de Mesmo Raio

Selecione a ferramenta **Círculo**. Desenhe um círculo centrado em `A`
passando por `B`, e um círculo centrado em `B` passando por `A`.

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. Intersectar os Dois Círculos

Selecione a ferramenta **Interseção** e clique em ambos os círculos para
marcar seus pontos de interseção (`x1` e `x2`). Qualquer um dos pontos de
interseção é equidistante de `A` e `B`.

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")
> output

## 4. Construir os Lados Restantes

Selecione a ferramenta **Segmento** e construa um segmento de `A` até `x1` e
um segmento de `B` até `x1` para completar o triângulo equilátero.

> tool = segment
> add = segment(p1="A", p2="x1")
> add = segment(p1="B", p2="x1")
> output

## 5. Ocultar os Círculos de Construção

Você pode ocultar os objetos intermediários de construção sem excluí-los (já
que `x1` ainda depende dos círculos). Mude para a ferramenta **Selecionar**,
selecione cada círculo e clique no ícone **Ocultar** (olho) na barra de
ferramentas — ou use o botão da lista **Objetos** na barra superior direita —
para ocultar ambos os círculos.

> hide_intermediates

## 6. Tutorial Concluído

A ferramenta **Triângulo Equilátero** agora está desbloqueada no menu
Construir da barra de ferramentas.

> ok
