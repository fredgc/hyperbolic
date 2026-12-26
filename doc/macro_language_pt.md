---
title: Linguagem de Macros
---

Scripts de macros são arquivos Markdown simples (`.hyperbolic.md`). Títulos e
parágrafos descrevem a macro, enquanto linhas iniciadas por `>` contêm as
diretivas executáveis.

## 1. Estrutura do script

1.  **Título** (`# Nome`): define o nome exibido.

2.  **Descrição**: texto antes do primeiro `##`.

3.  **Seções** (`## Passo`): definem as páginas no modo tutorial.

4.  **Diretivas** (`> ...`): entradas, passos de construção e saídas.

## 2. Declarar entradas

```text
> input $A: point
> input $B: point "Segunda extremidade"
```

Tipos aceitos: `point` (`pt`), `line` (`segment`, `ray`), `circle`, `number`
(`num`).

## 3. Passos e variáveis

```text
> $c1 = circle(center=$A, point=$B)
> $x1, $x2 = intersection($c1, $c2)
```

Funções aceitam argumentos nomeados ou posicionais.

## 4. Reutilizar objetos existentes (`?=`)

```text
> $ab ?= line(p1=$A, p2=$B, style=any)
> $ab = find_or_create line(p1=$A, p2=$B)
> $ab = find_or_create(line(p1=$A, p2=$B))
```

## 5. Declarar saídas

```text
> output $center, $circ
```

Objetos fora de `output` são ocultados automaticamente.

## 6. Exemplo completo

```markdown
# Midpoint

Constructs the hyperbolic midpoint between two points.

## 1. Pick Inputs

Select two points A and B.

> input $A: point
> input $B: point

## 2. Construct Midpoint

> $ab ?= line(p1=$A, p2=$B, style=any)
> $c1 = circle(center=$A, point=$B)
> $c2 = circle(center=$B, point=$A)
> $x1, $x2 = intersection($c1, $c2)
> $bisector = line(p1=$x1, p2=$x2)
> $mid = intersection($ab, $bisector)
> output $mid
```

Veja [Funções de Macros](macro_functions.html) ou volte para
[Macros e Scripts](macros.html).
