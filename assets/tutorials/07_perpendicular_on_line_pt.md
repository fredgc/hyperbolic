# 7. Perpendicular por um Ponto na Reta

Construa uma geodésica perpendicular à reta `L` passando por um ponto `P` em
`L`. Concluir este tutorial desbloqueia a ferramenta **Perpendicular**.

## 1. Configurar a Reta L e o Ponto P

Começamos com a reta `L` e um ponto `P` sobre `L`. Clique em Continuar.

> reset
> setup: point(name="P", x=0.0, y=0.0), point(name="A", x=0.35, y=0.0, hidden=true), line(name="L", p1="A", p2="P")
> ok

## 2. Desenhar um Círculo Centrado em P

Selecione a ferramenta **Círculo** e desenhe um círculo centrado em `P`.

> tool = circle
> add = circle(center="P")

## 3. Intersectar o Círculo com a Reta L

Selecione a ferramenta **Interseção** e intersecte o novo círculo com a reta
`L` para criar dois pontos (`x1` e `x2`) equidistantes de `P`.

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. Construir a Reta Perpendicular

Selecione a ferramenta **Mediatriz** e clique nos dois novos pontos de
interseção (`x1` e `x2`) para construir a mediatriz — que passa por `P` em
ângulo reto com `L`.

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. Tutorial Concluído

A ferramenta **Perpendicular** agora está desbloqueada no menu Construir da
barra de ferramentas.

> ok
