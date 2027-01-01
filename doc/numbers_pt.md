---
title: Números e Controles Deslizantes
---

Números representam parâmetros livres, distâncias medidas, ângulos, coordenadas
e somas. Eles aparecem no painel **Parâmetros / Números** ao lado ou abaixo da
tela.

## Criando Números

* **Número Livre**: Selecione a ferramenta **Número Livre** no menu Medir e
  clique no botão **+** na parte inferior do painel Parâmetros para adicionar
  um parâmetro escalar editável.

* **Distância**: Selecione a ferramenta **Distância** e clique em dois pontos.

* **Ângulo**: Selecione a ferramenta **Ângulo** e clique em três pontos
  (primeiro ponto, vértice, segundo ponto).

* **Coordenadas (X / Y)**: Selecione **Coord X** ou **Coord Y** e clique em um
  ponto. Na geometria esférica, estes exibem longitude e latitude.

* **Somar Números**: Selecione **Somar Números**, escolha dois ou mais números
  no painel Parâmetros e clique em **Concluir**.

## Editando Nomes, Valores e Unidades

* **Renomear**: Selecione um número e edite seu nome no campo de nome da barra
  de ferramentas (por exemplo, renomeando `d1` para `R`).

* **Alternar Unidades (Ângulos)**: Clique no emblema de unidade `rad` / `°` ao
  lado de um número de ângulo (ou soma de ângulos) para alternar entre
  radianos e graus.

* **Bloquear / Desbloquear**: Clique no ícone de cadeado para bloquear uma
  distância ou ângulo medido. Quando bloqueado, arrastar pontos conectados
  ajusta ancestrais desbloqueados para preservar o valor bloqueado.

## Usando o Controle Deslizante e Limites

Clique em qualquer número no painel Parâmetros para vinculá-lo ao controle
deslizante interativo abaixo da tela.

* **Ajustar**: Arraste a alça do controle deslizante para alterar parâmetros
  livres ou resolver distâncias e ângulos derivados em tempo real.

* **Animação**: Use os botões de reproduzir/velocidade no controle deslizante
  para animar suavemente um número entre seus limites. A animação para
  automaticamente na extremidade ou se o solucionador atingir um limite
  geométrico (como a distância $\pi$ em uma esfera).

* **Alterar Limites Mín / Máx**: Clique com o botão direito ou dê um toque
  duplo em qualquer extremidade do controle deslizante (ou clique com o botão
  direito no número no painel Parâmetros) para abrir a caixa de diálogo
  Limites e definir valores personalizados de **Mín** e **Máx**.

## Reordenando Números

Selecione **Reordenar Números** no menu Medir para mostrar alças de arrasto no
painel Parâmetros e reordenar a lista.
