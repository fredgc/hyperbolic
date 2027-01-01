# 4. Mediatriz e Ponto Médio

Construa a mediatriz e o ponto médio do segmento `AB` usando régua e compasso.
Concluir este tutorial desbloqueia as ferramentas **Ponto Médio** e
**Mediatriz**.

## 1. Configurar o Segmento AB

Começamos com o segmento `AB` desenhado em uma cor forte. Clique em
Continuar.

> reset
> setup: point(name="A", x=-0.35, y=0.0, color="red"), point(name="B", x=0.35, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Desenhar Círculos Intermediários

Opcionalmente mude para uma cor mais clara usando o botão de cor na barra de
ferramentas, depois selecione a ferramenta **Círculo** e desenhe um círculo
centrado em `A` passando por `B` e um segundo círculo centrado em `B` passando
por `A`.

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. Intersectar os Dois Círculos

Selecione a ferramenta **Interseção** e clique em ambos os círculos para
marcar seus dois pontos de interseção (`x1` e `x2`).

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 4. Desenhar e Renomear a Mediatriz

Opcionalmente mude para uma cor forte (como roxo ou verde) usando o botão de
cor na barra de ferramentas, selecione a ferramenta **Reta** e desenhe a reta
(geodésica) passando por `x1` e `x2`. Você também pode renomeá-la (por exemplo
para `bisector`) na barra de ferramentas.

> tool = line
> add = line(p1="x1", p2="x2")
> output

## 5. Marcar o Ponto Médio

Selecione a ferramenta **Interseção** e encontre a interseção entre a reta de
`A` até `B` e a reta de `x1` até `x2` — este é o ponto médio entre `A` e `B`.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection between the line from A to B and the line from x1 to x2 — this is the midpoint between A and B.")
> output

## 6. Ocultar os Dois Círculos

Oculte os dois círculos intermediários de construção sem excluí-los (já que
`x1` e `x2` dependem deles). Você pode ocultar objetos de duas maneiras:

* Clique no botão da lista de **Objetos** na barra superior direita para abrir
  a lista de objetos e, em seguida, clique no ícone **Ocultar** (olho) ao lado
  de cada círculo.

* Ou mude para a ferramenta **Selecionar**, selecione cada círculo na tela e
  clique no botão **Ocultar** (olho) na barra de ferramentas.

> hide_intermediates

## 7. Tutorial Concluído

As ferramentas **Ponto Médio** e **Mediatriz** agora estão desbloqueadas.
Clique em **Concluir (manter cena)** para finalizar o tutorial.

> ok
