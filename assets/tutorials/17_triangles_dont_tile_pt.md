# 17. Os Triângulos Cobrem o Plano?

Construa um anel de seis triângulos equiláteros ao redor de um vértice
compartilhado para ver se eles fecham $360^\circ$ completos em cada geometria
— e o que acontece quando você os encolhe.

## 1. Configurar o Centro A e o Ponto de Raio B

Começamos com um vértice central `A` na origem e um segundo vértice `B` perto
de `(0.65, 0.0)`, conectados pelo segmento `AB`. Clique em Continuar.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.65, y=0.0), line(name="", p1="A", p2="B", style="segment")
> ok

## 2. Construir o Primeiro Triângulo Equilátero

Selecione a ferramenta **Triângulo Equilátero △** no menu Construir e clique
em `A` e depois em `B` para construir o primeiro triângulo equilátero
(`ABp1`).

> tool = equilateralTriangle
> construct = equilateral_triangle(p1="A", p2="B")

## 3. Construir Mais Cinco Triângulos ao Redor de A

Continue usando a ferramenta **Triângulo Equilátero △** para anexar mais cinco
triângulos equiláteros ao redor do vértice comum `A`, cada um compartilhando
uma aresta com o triângulo anterior:

1. Clique em `A` e depois em `p1` (cria `p2`).

2. Clique em `A` e depois em `p2` (cria `p3`).

3. Clique em `A` e depois em `p3` (cria `p4`).

4. Clique em `A` e depois em `p4` (cria `p5`).

5. Clique em `A` e depois em `p5` (cria `p6`).

Observe se há uma lacuna, um encaixe exato ou uma sobreposição entre o sexto
triângulo e o segmento `AB`!

> construct = equilateral_triangle(p1="A", p2="p1")
> construct = equilateral_triangle(p1="A", p2="p2")
> construct = equilateral_triangle(p1="A", p2="p3")
> construct = equilateral_triangle(p1="A", p2="p4")
> construct = equilateral_triangle(p1="A", p2="p5")

## 4. Medir um Ângulo de Vértice em Graus

Selecione a ferramenta **Ângulo** e clique em `p1`, `A` e `p2` para medir o
ângulo de vértice `α 1` de um dos triângulos equiláteros. Em seguida, clique
no emblema de unidade `rad` ao lado de `α 1` no painel Parâmetros para
exibi-lo em graus (`°`). Observe como `α 1` se compara a $60^\circ$ na sua
geometria atual: menor que $60^\circ$ na hiperbólica, igual a $60^\circ$ na
euclidiana e maior que $60^\circ$ na esférica.

> tool = measureAngle
> add = angle(p1="p1", vertex="A", p2="p2")
> unit = "α 1" -> deg

## 5. Encolher os Triângulos

Mude para a ferramenta **Selecionar** e arraste `B` mais perto de `A` (perto
de `(0.15, 0.0)`). Como todos os seis triângulos dependem de `AB`, todos
encolhem juntos. Observe `α 1` se aproximar de $60^\circ$ e a lacuna ou
sobreposição quase desaparecer — nas três geometrias, triângulos pequenos se
comportam quase como triângulos euclidianos!

> tool = select
> drag = B(x=0.15, y=0.0, tol=0.12)

## 6. Tutorial Concluído

Se seis triângulos equiláteros cobrem o espaço ao redor de um vértice depende
da geometria:

- Na geometria **hiperbólica**, cada ângulo é estritamente menor que
  $60^\circ$, então seis deixam uma lacuna. Se você os tornar grandes o
  suficiente para atingir $360^\circ / 7 \approx 51.43^\circ$, é possível
  encaixar **sete** ao redor de um único vértice.

- Na geometria **euclidiana**, cada ângulo é exatamente $60^\circ$, então seis
  se encaixam perfeitamente ao redor de um vértice ($6 \times 60^\circ =
  360^\circ$).

- Na geometria **esférica**, cada ângulo é estritamente maior que $60^\circ$,
  então seis se sobrepõem. Apenas menos de seis cabem ao redor de um vértice
  (formando o tetraedro, o octaedro e o icosaedro).

> ok
