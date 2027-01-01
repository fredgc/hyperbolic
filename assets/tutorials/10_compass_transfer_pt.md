# 10. Copiar Segmento (Transferência de Compasso)

Transfira uma distância `d(A, B)` para um novo ponto central `P`. Concluir
este tutorial desbloqueia a ferramenta **Compasso**.

## 1. Configurar o Segmento AB e o Ponto Alvo P

Começamos com o segmento `AB` e um ponto central alvo `P`. Clique em
Continuar.

> reset
> setup: point(name="A", x=-0.4, y=0.2), point(name="B", x=-0.1, y=0.2), line(name="AB", p1="A", p2="B", style="segment"), point(name="P", x=0.25, y=-0.2)
> ok

## 2. Medir a Distância AB

Selecione a ferramenta **Distância** e clique em `A` e depois em `B` para
medir `d(A, B)`.

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. Desenhar Círculo em P com Raio AB

Selecione a ferramenta **Círculo (Raio)**, clique no centro `P` e selecione a
medição de distância `A-B` que você acabou de criar.

> tool = circleRadius
> add = circle(center="P", radius="A-B")

## 4. Posicionar um Ponto no Círculo

Selecione a ferramenta **Ponto no Objeto** e clique em qualquer lugar do
círculo `C1` para posicionar um ponto restrito `p1` à distância `d(A, B)` de
`P`.

> tool = pointOnLine
> add = point(on="C1")
> output

## 5. Construir o Segmento Copiado

Selecione a ferramenta **Segmento** e conecte `P` a `p1` para completar o
segmento copiado de comprimento `d(A, B)`.

> tool = segment
> add = segment(p1="P", p2="p1")
> output

## 6. Tutorial Concluído

A ferramenta **Compasso** agora está desbloqueada no menu Construir da barra
de ferramentas. Você pode arrastar `p1` ao redor do círculo `C1` e o
comprimento do segmento permanece igual a `d(A, B)`.

> ok
