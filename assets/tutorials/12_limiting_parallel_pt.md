# 12. Paralelas (Quinto Postulado de Euclides)

Explore o postulado das paralelas de Euclides nas três geometrias baixando uma
perpendicular a uma reta `L`, levantando uma segunda perpendicular `L2` por
`P` e inclinando uma segunda reta `PQ` por `P`.

## 1. Configurar a Reta L e o Ponto Externo P

Começamos com a reta `L` (por `A` e `B`), um ponto externo `P` e um ponto de
controle `Q`. Clique em Continuar.

> reset
> setup: point(name="A", x=-0.4, y=-0.2), point(name="B", x=0.4, y=-0.2), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35), point(name="Q", x=0.45, y=0.15)
> ok

## 2. Baixar uma Perpendicular de P a L

Selecione a ferramenta **Perpendicular** e construa a reta `L1` passando por
`P`, perpendicular a `L`.

> tool = perpendicular
> construct = perpendicular(line="L", point="P")

## 3. Levantar uma Perpendicular a L1 em P

Ainda usando a ferramenta **Perpendicular**, construa a reta `L2`
perpendicular a `L1` em `P`. Compare como `L2` se relaciona com `L`:

- Na geometria **euclidiana**, `L2` é a única reta por `P` paralela a `L`.

- Na geometria **hiperbólica**, `L2` não intersecta `L` (ela é ultraparalela a
  `L`).

- Na geometria **esférica**, `L2` ainda intersecta `L` em dois pontos
  antipodais (afaste o zoom ou gire a esfera para vê-los).

> tool = perpendicular
> construct = perpendicular(line="L1", point="P")
> output

## 4. Desenhar uma Reta Inclinada por P

Selecione a ferramenta **Reta** e desenhe a reta `PQ` passando por `P` e `Q`.

> tool = line
> add = line(p1="P", p2="Q")
> output

## 5. Inclinar PQ Arrastando Q

Mude para a ferramenta **Selecionar** e arraste `Q` em direção a `(0.45, 0.3)`
(mais perto de `L2`) para alterar o ângulo entre `PQ` e `L2`. Observe se `PQ`
intersecta `L`:

- Na geometria **euclidiana**, `PQ` intersecta `L` para todo ângulo, exceto
  quando coincide exatamente com `L2`.

- Na geometria **hiperbólica**, `PQ` deixa de intersectar `L` em toda uma
  faixa de ângulos ao redor de `L2` — infinitas retas por `P` não encontram
  `L`.

- Na geometria **esférica**, todo círculo máximo por `P` intersecta `L`,
  portanto não existem retas paralelas.

> tool = select
> drag = Q(x=0.45, y=0.3, tol=0.15)

## 6. Tutorial Concluído

O número de retas por `P` paralelas a `L` distingue as três geometrias:

- **Euclidiana:** Exatamente **uma** paralela (`L2`).

- **Hiperbólica:** **Infinitas** paralelas em uma cunha ao redor de `L2`
  (delimitada pelas duas paralelas limites).

- **Esférica:** **Zero** paralelas — todo par de círculos máximos distintos
  se intersecta.

> ok
