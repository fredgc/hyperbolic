# 8. Baixar Perpendicular de um Ponto Externo

Construa uma geodésica perpendicular à reta `L` a partir de um ponto externo
`P`. Concluir este tutorial também desbloqueia a ferramenta **Perpendicular**.

## 1. Configurar a Reta L e o Ponto Externo P

Começamos com a reta `L` e um ponto externo `P` acima de `L`. Clique em
Continuar.

> reset
> setup: point(name="A", x=-0.4, y=0.0, hidden=true), point(name="B", x=0.4, y=0.0, hidden=true), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35)
> ok

## 2. Desenhar um Círculo Cruzando a Reta L

Selecione a ferramenta **Círculo**, clique em `P` como centro e clique além
da reta `L` para que o círculo seja **grande o suficiente para intersectar a
reta `L` em dois pontos**.

> tool = circle
> add = circle(center="P", intersects="L")

## 3. Intersectar o Círculo com a Reta L

Selecione a ferramenta **Interseção** e intersecte o novo círculo com a reta
`L` para marcar dois pontos equidistantes (`x1` e `x2`).

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. Construir a Reta Perpendicular

Selecione a ferramenta **Mediatriz** e clique nos dois novos pontos de
interseção (`x1` e `x2`) para construir sua mediatriz — que passa por `P` e
encontra `L` em ângulo reto.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. Tutorial Concluído

A ferramenta **Perpendicular** agora está desbloqueada no menu Construir da
barra de ferramentas.

> ok
