# 6. Bissetriz de Ângulo

Divida um ângulo ao meio usando régua e compasso. Concluir este tutorial
desbloqueia a ferramenta **Bissetriz**.

## 1. Configurar Duas Semirretas Compartilhando o Ponto A

Começamos com duas semirretas compartilhando o vértice `A`, desenhadas em
cores fortes. Clique em Continuar.

> reset
> setup: point(name="A", x=0.0, y=0.0, color="red"), point(name="P", x=0.5, y=0.0, color="red"), point(name="Q", x=0.22, y=0.45, color="red"), line(name="AP", p1="A", p2="P", style="ray"), line(name="AQ", p1="A", p2="Q", style="ray")
> ok

## 2. Construir um Círculo Auxiliar

Opcionalmente mude para uma cor mais clara usando o botão de cor na barra de
ferramentas, selecione a ferramenta **Círculo** e desenhe um círculo centrado
em `A` (por exemplo passando por `P`).

> tool = circle
> add = circle(center="A")

## 3. Intersectar o Círculo com Ambas as Semirretas

Selecione a ferramenta **Interseção** e clique no círculo e em cada semirreta
para marcar dois pontos de interseção equidistantes (`x1` e `x2`) nas
semirretas.

> tool = intersection
> construct = intersection(obj1="circle", obj2="AP")
> construct = intersection(obj1="circle", obj2="AQ")

## 4. Desenhar Dois Círculos de Mesmo Raio Centrados em x1 e x2

Para garantir que dois círculos tenham exatamente o mesmo raio com um compasso,
use a distância entre `x1` e `x2` para ambos (já que $d(x_1, x_2) = d(x_2,
x_1)$):

1. Selecione a ferramenta **Círculo**.

2. Clique em `x1` (centro) e depois em `x2` (ponto sobre o círculo).

3. Clique em `x2` (centro) e depois em `x1` (ponto sobre o círculo).

> tool = circle
> add = circle(center="x1", point="x2")
> add = circle(center="x2", point="x1")

## 5. Intersectar os Dois Novos Círculos

Selecione a ferramenta **Interseção** e clique nos dois novos círculos para
encontrar seu(s) ponto(s) de interseção.

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 6. Desenhar a Bissetriz

Opcionalmente mude para uma cor forte (como verde ou roxo) usando o botão de
cor na barra de ferramentas, selecione a ferramenta **Reta** e desenhe a reta
passando por `A` e pelo ponto de interseção. Você também pode renomear a
bissetriz na barra de ferramentas.

> tool = line
> construct = angle_bisector(p1="P", vertex="A", p2="Q")
> output

## 7. Tutorial Concluído

A ferramenta **Bissetriz** agora está desbloqueada no menu Construir da barra
de ferramentas. Clique em **Concluir** para finalizar o tutorial.

> ok
