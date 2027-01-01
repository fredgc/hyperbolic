# 1. Introdução: Usando a Ferramenta de Geometria

:::hyperbolic
Aprenda a construir pontos, retas geodésicas e círculos no disco de Poincaré,
e a navegar pelo espaço hiperbólico usando translações de Möbius.
:::
:::euclidean
Aprenda a construir pontos, retas e círculos no plano euclidiano, e a
arrastar e inspecionar construções.
:::
:::spherical
Aprenda a construir pontos, retas (círculos máximos) e círculos na esfera
unitária, e a girar o globo para inspecionar construções.
:::

:::hyperbolic
## 1. Bem-vindo ao Disco de Poincaré

O disco de Poincaré representa todo o plano hiperbólico infinito dentro do
círculo unitário. Retas (geodésicas) aparecem como arcos de circunferência
ortogonais à fronteira ou diâmetros que passam pelo centro.
:::
:::euclidean
## 1. Bem-vindo ao Plano Euclidiano

Você está trabalhando no plano euclidiano plano. As retas se estendem
infinitamente e os círculos têm raio euclidiano constante comum.
:::
:::spherical
## 1. Bem-vindo à Esfera Unitária

Você está trabalhando na superfície de uma esfera unitária. Retas (geodésicas)
são círculos máximos, e a metade traseira da esfera é desenhada de forma
mais suave.
:::

Clique em Continuar para começar.

> reset
> ok

## 2. Selecione a Ferramenta Ponto

Selecione a ferramenta **Ponto** na barra de ferramentas.

> tool = point

## 3. Posicione Dois Pontos

Clique perto de `(-0.35, -0.25)` para posicionar seu primeiro ponto (fora do
centro, para que as retas entre os dois pontos mostrem claramente a curvatura
em geometrias não euclidianas).

> add = point(x=-0.35, y=-0.25)

## 4. Posicione um Segundo Ponto

Clique perto de `(0.4, 0.2)` para posicionar um segundo ponto.

> add = point(x=0.4, y=0.2)

## 5. Desenhe uma Reta Geodésica

Mude para a ferramenta **Reta** e clique em ambos os pontos para traçar a
única reta que passa por eles.

> tool = line
> add = line

## 6. Desenhe um Círculo

Mude para a ferramenta **Círculo**. Clique no primeiro ponto como centro e
depois no segundo ponto sobre o círculo.

> tool = circle
> add = circle

## 7. Selecionar e Arrastar

Mude para a ferramenta **Selecionar** e arraste `p2` em direção a
`(0.2, 0.45)` para ver a reta e o círculo se atualizarem. Se dois objetos
estiverem muito próximos, clicar várias vezes no mesmo local alterna entre os
objetos vizinhos.

> tool = select
> drag = p2(x=0.2, y=0.45, tol=0.25)

## 8. Transladar o Disco (Mover Möbius)

Mude para **Mover Möbius** e arraste em qualquer lugar da tela. Isso aplica
uma isometria hiperbólica, movendo outra região do disco para o centro
enquanto preserva todas as distâncias e ângulos hiperbólicos.

> tool = moveDisk
> move_disk

## 9. Tutorial Concluído

:::hyperbolic
Agora você conhece as ferramentas principais para desenhar e navegar no disco
de Poincaré.
:::
:::euclidean
Agora você conhece as ferramentas principais para desenhar no plano
euclidiano.
:::
:::spherical
Agora você conhece as ferramentas principais para desenhar na esfera unitária.
Use **Girar 3D e Zoom** para girar a esfera e inspecionar o hemisfério
traseiro.
:::

> ok
