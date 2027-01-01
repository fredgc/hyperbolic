# 3. Transformações, Panorâmica e Zoom

:::hyperbolic
Compare translações hiperbólicas de Möbius (isometrias que preservam
comprimentos e ângulos) com panorâmica e zoom euclidianos.
:::
:::euclidean
Explore panorâmica e zoom no plano euclidiano e compare medidas de ângulos
entre geometrias.
:::
:::spherical
Compare rotações 3D da esfera (isometrias que preservam comprimentos e
ângulos) com o zoom na esfera unitária.
:::

## 1. Um Triângulo

Começamos com um triângulo `ABC` formado por três segmentos geodésicos. Clique
em Continuar.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.55, y=0.0), point(name="C", x=0.25, y=0.45), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Medir um Ângulo Interno

Selecione a ferramenta **Ângulo** e clique em `A`, depois em `B` e depois em
`C` para medir o ângulo `ABC`. Observe que o mesmo triângulo gera **medidas
de ângulo diferentes** em cada geometria: maior na Esférica, intermediária na
Euclidiana e menor na Hiperbólica.

> tool = measureAngle
> add = angle(p1="A", vertex="B", p2="C")

## 3. Centralizar o Vértice B com Mover Möbius

Mude para **Mover Möbius** e arraste `B` em direção ao centro do disco.
Observe que a medida do ângulo **não** muda quando aplicamos uma transformação
de Möbius — ela apenas muda a aparência do triângulo no disco de Poincaré,
pois transformações de Möbius são isometrias hiperbólicas.

> tool = moveDisk
> move_disk(target="B", tol=0.2)

## 4. Aproximar com Panorâmica e Zoom

:::hyperbolic
Mude para **Panorâmica e Zoom** e aproxime para pelo menos `2.0x`. De perto,
pequenas regiões hiperbólicas parecem quase euclidianas — enquanto em uma
escala maior (afastado), os lados do triângulo parecem visivelmente curvos.
:::
:::euclidean
Mude para **Panorâmica e Zoom** e aproxime para pelo menos `2.0x`. Na
geometria euclidiana, retas permanecem retas em todos os níveis de zoom.
:::
:::spherical
Mude para **Girar 3D e Zoom** e aproxime para pelo menos `2.0x`. De perto,
pequenas regiões esféricas parecem quase planas — enquanto afastado ou
girado, os lados de círculo máximo se curvam para fora. Girar a esfera
preserva todas as distâncias e ângulos.
:::

> tool = panZoom
> zoom >= 2.0

## 5. Redefinir a Visualização

Abra o menu **Navegar** na barra de ferramentas e escolha **Redefinir
Visualização** (ou pressione **Home**) para voltar ao zoom e ao centro padrão.

> reset_view

## 6. Tutorial Concluído

:::hyperbolic
Você comparou translações de Möbius (isometrias hiperbólicas que preservam
ângulos e comprimentos enquanto mudam a aparência na tela) com panorâmica e
zoom euclidianos. Clique em **Concluir** para finalizar o tutorial.
:::
:::euclidean
Você explorou panorâmica, zoom e medição de ângulos no plano euclidiano.
Experimente trocar de geometria em **Menu -> Geometria** para comparar o
mesmo triângulo! Clique em **Concluir** para finalizar o tutorial.
:::
:::spherical
Você explorou rotação 3D, zoom e medição de ângulos na esfera unitária. Assim
como Mover Möbius na geometria hiperbólica, girar a esfera preserva todos os
comprimentos e ângulos. Clique em **Concluir** para finalizar o tutorial.
:::

> ok
