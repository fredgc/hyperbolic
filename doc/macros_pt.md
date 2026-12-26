---
title: Macros e Scripts
---

Uma **macro** é uma construção hiperbólica reutilizável empacotada como uma
única ferramenta. Em vez de repetir uma sequência de vários passos com régua
e compasso toda vez, você seleciona uma macro, clica nos objetos de entrada e
a ferramenta cria toda a construção de uma só vez.

Macros e tutoriais interativos compartilham o mesmo formato Markdown
(`.hyperbolic.md`).

## 1. Como as macros funcionam

Ao executar uma macro pelo menu **Construir**:

-   **Solicitações de entrada:** A ferramenta pede em ordem cada entrada
    declarada (pontos, retas, círculos ou números).

-   **Construção reativa:** Cada passo adiciona objetos e restrições reais ao
    grafo da cena. Mover uma entrada depois atualiza automaticamente as
    saídas.

-   **Objetos intermediários ocultos:** Apenas as variáveis listadas em
    `> output ...` (ou as do último passo se `output` for omitido) permanecem
    visíveis.

-   **Desfazer único:** A execução de uma macro é registrada como uma única
    transação reversível.

## 2. Gerenciar macros ativas

Abra **Gerenciar macros e scripts** pelo menu **Construir** para:

-   **Ativar ou desativar macros** com a caixa de seleção.

-   **Criar e editar:** clique em **+**, selecione uma macro para editar ou
    use **Gravar...**.

-   **Carregar, salvar e compartilhar:** use **Carregar...**, **Salvar**,
    **Salvar como...** e **Compartilhar link**.

-   **Salvar ferramenta / Salvar e executar.**

Editar uma macro integrada nunca sobrescreve a original; salvar cria uma cópia
em **Carregadas e personalizadas**.

## 3. Macro vs. Tutorial

| Aspecto         | Executar como macro                  | Executar como tutorial                  |
| --------------- | ------------------------------------ | --------------------------------------- |
| Execução        | Todos os passos de uma vez           | Uma seção `##` por vez                  |
| Entradas        | Clique em objetos existentes         | Cria objetos de exemplo na tela         |
| Intermediários  | Ocultados automaticamente            | Exibidos passo a passo                  |
| Orientação      | Barra de prompt apenas               | Cartão flutuante e destaques            |
| Desfazer        | Uma única transação                  | Cada ação separadamente                 |

## 4. Próximas páginas

-   [Linguagem de Macros](macro_language.html) — Sintaxe, entradas, variáveis,
    `find_or_create` e saídas.

-   [Funções de Macros](macro_functions.html) — Lista completa das 20 funções
    integradas e seus argumentos.
