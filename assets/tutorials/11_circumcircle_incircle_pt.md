# 11. Circuncírculo e Incírculo

Construa o circuncírculo e o incírculo de um triângulo `ABC`, ocultando as
retas de construção intermediárias conforme avança para manter o diagrama
claro.

## 1. Configurar o Triângulo ABC

Começamos com o triângulo `ABC` e seus três lados. Clique em Continuar.

> reset
> setup: point(name="A", x=-0.35, y=-0.2), point(name="B", x=0.35, y=-0.2), point(name="C", x=0.12, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Construir Mediatrizes

Selecione a ferramenta **Mediatriz** e construa as mediatrizes de `AB` e `BC`
(`L1` e `L2`). A interseção delas é o circuncentro.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="A", p2="B")
> construct = perpendicular_bisector(p1="B", p2="C")

## 3. Encontrar o Circuncentro

Use a ferramenta **Interseção** para marcar o circuncentro `x1` onde as duas
mediatrizes (`L1` e `L2`) se encontram.

> tool = intersection
> construct = intersection(obj1="L1", obj2="L2")
> output

## 4. Desenhar o Circuncírculo

Selecione a ferramenta **Círculo** e desenhe um círculo centrado no
circuncentro `x1` passando por `A` (ele também passa por `B` e `C`).

> tool = circle
> add = circle(center="x1", point="A")
> output

## 5. Ocultar as Mediatrizes

Para manter a tela desimpedida antes de construir o incírculo, oculte as duas
mediatrizes (`L1` e `L2`) usando o botão da lista de **Objetos** na barra
superior direita (ou selecionando cada reta e clicando em **Ocultar** na barra
de ferramentas).

> hide_intermediates(L1)
> hide_intermediates(L2)

## 6. Construir Bissetrizes

Selecione a ferramenta **Bissetriz** e construa as bissetrizes de `ABC` e
`BCA` (`r1` e `r2`) para localizar o incentro.

> tool = angle_bisector
> construct = angle_bisector(p1="A", vertex="B", p2="C")
> construct = angle_bisector(p1="B", vertex="C", p2="A")

## 7. Encontrar o Incentro

Selecione a ferramenta **Interseção** e intersecte as duas bissetrizes (`r1` e
`r2`) para marcar o incentro `x2`.

> tool = intersection
> construct = intersection(obj1="r1", obj2="r2")
> output

## 8. Baixar uma Perpendicular ao Lado AB

Selecione a ferramenta **Perpendicular** e baixe uma perpendicular (`L3`) do
incentro `x2` ao lado `AB` para encontrar a direção tangente.

> tool = perpendicular
> construct = perpendicular(line="AB", point="x2")

## 9. Marcar o Ponto de Tangência em AB

Selecione a ferramenta **Interseção** e intersecte a nova perpendicular (`L3`)
com o lado `AB` para marcar o ponto de tangência `x3`.

> tool = intersection
> construct = intersection(obj1="L3", obj2="AB")

## 10. Desenhar o Incírculo

Selecione a ferramenta **Círculo** e desenhe o incírculo centrado no incentro
`x2` passando pelo ponto de tangência `x3`. Observe que ele é tangente aos
três lados do triângulo `ABC`.

> tool = circle
> add = circle(center="x2", point="x3")
> output

## 11. Ocultar as Retas de Construção Restantes

Oculte as bissetrizes (`r1`, `r2`) e a perpendicular baixada (`L3`) para que
apenas o triângulo `ABC`, seu circuncírculo e seu incírculo permaneçam
visíveis.

> hide_intermediates(r1)
> hide_intermediates(r2)
> hide_intermediates(L3)

## 12. Tutorial Concluído

Todo triângulo tem um incírculo. Se ele tem um circuncírculo depende da
geometria: na geometria euclidiana, as mediatrizes de todo triângulo se
encontram em um circuncentro; na geometria hiperbólica, elas podem não se
intersectar se os vértices estiverem muito afastados; na geometria esférica,
os círculos máximos sempre se encontram em pares antipodais, portanto todo
triângulo esférico tem um circuncírculo.

> ok
