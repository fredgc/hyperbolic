# 15. Quadrilátero de Lambert

Construa um quadrilátero de Lambert (um quadrilátero com três ângulos retos) e
meça seu quarto ângulo em graus. O quarto ângulo depende da geometria:
estritamente agudo ($< 90^\circ$) na hiperbólica, exatamente $90^\circ$ na
euclidiana e estritamente obtuso ($> 90^\circ$) na esférica.

## 1. Configurar o Segmento Base AB

Começamos com o segmento base `AB`. Clique em Continuar.

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. Levantar Perpendiculares em A e B

Selecione a ferramenta **Perpendicular** e construa retas perpendiculares a
`AB` em `A` (`L1`) e em `B` (`L2`). Estas formam os dois primeiros ângulos
retos em `A` e `B`.

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. Posicionar um Ponto na Primeira Perpendicular

Selecione a ferramenta **Ponto no Objeto** e clique na perpendicular `L1`
ligeiramente acima de `A` (perto de `(-0.25, 0.0)`) para posicionar um ponto
restrito `p1`.

> tool = pointOnLine
> add = point(on="L1")

## 4. Levantar o Terceiro Ângulo Reto em p1

Selecione a ferramenta **Perpendicular** e construa a reta `L3` perpendicular
a `L1` passando por `p1`. Isso cria o terceiro ângulo reto do quadrilátero de
Lambert.

> tool = perpendicular
> construct = perpendicular(line="L1", point="p1")

## 5. Marcar o Quarto Vértice

Selecione a ferramenta **Interseção** e intersecte `L3` com `L2` para marcar o
quarto vértice `x1`. (Na geometria hiperbólica, se `p1` for arrastado muito
longe de `AB`, `L3` e `L2` se tornam ultraparalelas e não se intersectam
mais.)

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> output

## 6. Medir o Quarto Ângulo em Graus

Selecione a ferramenta **Ângulo** e clique em `p1`, depois em `x1` e depois em
`B` para medir o quarto ângulo `α 1`. Em seguida, clique no emblema de unidade
`rad` ao lado de `α 1` no painel Parâmetros para alterná-lo para graus (`°`).
Observe como o quarto ângulo depende da geometria: estritamente menor que
$90^\circ$ na hiperbólica, igual a $90^\circ$ na euclidiana (um retângulo) e
estritamente maior que $90^\circ$ na esférica.

> tool = measureAngle
> add = angle(p1="p1", vertex="x1", p2="B")
> unit = "α 1" -> deg
> output

## 7. Tutorial Concluído

Um quadrilátero com três ângulos retos (um quadrilátero de Lambert) revela a
geometria do espaço:

- Na geometria **hiperbólica**, não existem retângulos — o quarto ângulo é
  sempre agudo ($< 90^\circ$).

- Na geometria **euclidiana**, o quarto ângulo é sempre $90^\circ$ (um
  retângulo).

- Na geometria **esférica**, não existem retângulos — o quarto ângulo é
  obtuso ($> 90^\circ$) para quadriláteros pequenos.

Dividir qualquer quadrilátero de Saccheri ao longo da mediatriz de sua base
produz dois quadriláteros de Lambert congruentes.

> ok
