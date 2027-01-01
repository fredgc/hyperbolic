# 5. Ponto na Reta

Construa um ponto restrito a uma reta existente intersectando-a com uma
segunda reta.

## 1. Configurar a Reta AB

Nosso objetivo é construir um ponto sobre a reta `AB` usando uma reta de
construção secante. Começamos com a reta `AB` passando pelos pontos `A` e `B`.
Clique em Continuar.

> reset
> setup: point(name="A", x=-0.4, y=0.0, color="red"), point(name="B", x=0.4, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="line")
> ok

## 2. Posicionar Dois Pontos em Lados Opostos de AB

Para construir uma segunda reta que cruze `AB`, selecione a ferramenta
**Ponto** e posicione dois pontos em lados opostos de `AB`: um acima (`p1`) e
um abaixo (`p2`).

> tool = point
> add = point(x=0.0, y=0.35)
> add = point(x=0.0, y=-0.35)

## 3. Desenhar a Segunda Reta

Selecione a ferramenta **Reta** e desenhe uma reta (`L1`) passando por `p1` e
`p2` de modo que cruze a reta `AB`.

> tool = line
> add = line(p1="p1", p2="p2")

## 4. Intersectar as Duas Retas

Selecione a ferramenta **Interseção** e clique na reta `AB` e na reta `L1`
para criar seu ponto de interseção (`x1`) sobre a reta `AB`.

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection of line AB and line L1.")
> output

## 5. Tutorial Concluído

A reta `AB` e o novo ponto de interseção `x1` sobre `AB` estão prontos. Se
quiser um diagrama mais limpo, você pode ocultar os pontos intermediários `p1`,
`p2` e a reta `L1` usando o botão da lista de **Objetos** ou o ícone
**Ocultar** (olho) na barra de ferramentas. Clique em **Concluir (manter
cena)** para finalizar o tutorial.

> ok
