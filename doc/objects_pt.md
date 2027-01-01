---
title: Objetos e Lista de Objetos
---

Toda construção é feita a partir de quatro tipos de objetos: **pontos**,
**retas** (retas completas, semirretas e segmentos), **círculos** e
**números**.

## O Que os Objetos Significam em Cada Geometria

| Objeto        | Euclidiana                   | Esférica                                | Hiperbólica                         |
| ------------- | ---------------------------- | --------------------------------------- | ----------------------------------- |
| **Ponto**     | $(x, y)$ no plano plano      | Vetor unitário $(x, y, z)$ na esfera    | Ponto no disco aberto $|z|<1$       |
| **Reta**      | Reta infinita                | Círculo máximo completo                 | Arco ortogonal ou diâmetro no disco |
| **Semirreta** | Semirreta a partir do início | Meio círculo máximo a partir do início  | Arco/diâmetro até um ponto ideal    |
| **Segmento**  | Segmento reto finito         | Menor arco de círculo máximo            | Arco geodésico finito entre pontos  |
| **Círculo**   | Círculo euclidiano comum     | Lugar de comprimento de arco constante  | Círculo euclidiano deslocado        |
| **Ângulo**    | Ângulo planar padrão         | Ângulo entre tangentes do círculo máx.  | Ângulo conforme entre tangentes     |
| **Distância** | $2\times$ comprimento eucl.  | Comprimento de arco (máx $\pi$)         | Métrica hiperbólica (ilimitada)     |

## A Caixa de Diálogo Lista de Objetos

Abra o botão da lista de **Objetos** na barra superior direita para
inspecionar e editar todos os objetos do desenho atual. Cada linha inclui:

* **Ícone de Cor (esquerda)**: Clique no ícone do objeto para abrir um menu
  suspenso e alterar sua cor na paleta (com suporte a Desfazer/Refazer).

* **Nome Editável**: Clique no nome para renomear o objeto diretamente.

* **Dica ao Passar o Mouse**: Passe o mouse sobre uma linha para ver como o
  objeto foi criado (por exemplo, *"Interseção de L1 e L2"*, *"Segmento por P
  e Q"* ou *"Círculo centrado em A passando por B"*).

* **Indicador Indefinido (`link_off`)**: Aparece ao lado de um ponto de
  interseção quando seus objetos definidores não se intersectam mais na
  geometria atual (por exemplo, após alternar geometrias).

* **Mostrar / Ocultar (ícone de olho)**: Alterna a visibilidade sem excluir
  objetos dependentes. Objetos intermediários ocultos continuam sendo
  restrições ativas.

* **Bloquear / Desbloquear (ícone de cadeado)**: Fixa a posição ou o valor de
  um objeto. O solucionador de restrições respeita objetos bloqueados ao
  arrastar outras partes da construção.

## Selecionando e Alternando

Com a ferramenta **Selecionar** (`Esc`), clique em um objeto na tela para
selecioná-lo. Se vários objetos se sobrepuserem no mesmo local, clicar
repetidamente alterna entre eles do mais próximo ao mais distante.
