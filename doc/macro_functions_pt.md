---
title: Funções de Macros
---

Esta página lista todas as 20 funções integradas disponíveis na linguagem de
macros.

## 1. Retas, segmentos e semirretas

| Função    | Parâmetros (apelidos)         | Retorna | Descrição                          |
| --------- | ----------------------------- | ------- | ---------------------------------- |
| `line`    | `p1` (`from`), `p2` (`to`)    | 1 reta  | Reta geodésica por p1 e p2         |
| `segment` | `p1` (`from`), `p2` (`to`)    | 1 reta  | Segmento geodésico entre p1 e p2   |
| `ray`     | `p1` (`from`), `p2` (`to`)    | 1 reta  | Semirreta de p1 por p2             |

## 2. Círculos e compasso

| Função          | Parâmetros (apelidos)              | Retorna   | Descrição                               |
| --------------- | ---------------------------------- | --------- | --------------------------------------- |
| `circle`        | `center` (`c`), `point` (`p`)      | 1 círculo | Círculo em `center` por `point`         |
| `circle_radius` | `center` (`c`), `radius` (`r`)     | 1 círculo | Círculo em `center` com raio `radius`   |
| `compass`       | `center` (`c`), `p1`, `p2`         | 1 círculo | Círculo com raio `d(p1,p2)`             |

## 3. Interseções e objetos livres

| Função         | Parâmetros (apelidos)                           | Retorna      | Descrição                          |
| -------------- | ----------------------------------------------- | ------------ | ---------------------------------- |
| `intersection` | `obj1` (`curve1`, `c1`), `obj2` (`curve2`, `c2`)| 1–2 pontos   | Interseção(ões) de duas curvas     |
| `point`        | `x`, `y`, opcional `name`                       | 1 ponto      | Ponto livre em `(x, y)`            |
| `number`       | `value`, opcional `name`                        | 1 número     | Parâmetro escalar livre (`1.0`)    |

## 4. Construções compostas

| Função                   | Parâmetros (apelidos)                  | Retorna      | Descrição                          |
| ------------------------ | -------------------------------------- | ------------ | ---------------------------------- |
| `midpoint`               | `p1`, `p2`                             | 1 ponto      | Ponto médio hiperbólico            |
| `perpendicular`          | `line` (`base`), `point` (`p1`, `p`)   | 1 reta       | Perpendicular a `line` por `point` |
| `perpendicular_bisector` | `p1`, `p2`                             | 1 reta       | Mediatriz de `p1` e `p2`           |
| `angle_bisector`         | `p1`, `vertex` (`v`), `p2`             | 1 semirreta  | Bissetriz do ângulo                |
| `equilateral_triangle`   | `p1`, `p2`                             | 1 ponto      | 3º vértice do triângulo equilátero |
| `limiting_parallel`      | `line` (`base`), `point` (`p`)         | 1–2 retas    | Paralela(s) limite                 |
| `common_perpendicular`   | `line1` (`l1`), `line2` (`l2`)         | 1 reta       | Perpendicular comum                |
| `saccheri_summit`        | `p1` (`a`), `p2` (`b`), `height` (`h`) | 1–2 pontos   | Vértices superiores do quadrilátero|

## 5. Medidas e aritmética

| Função     | Parâmetros (apelidos)         | Retorna  | Descrição                    |
| ---------- | ----------------------------- | -------- | ---------------------------- |
| `distance` | `p1`, `p2`                    | 1 número | Distância hiperbólica        |
| `angle`    | `p1`, `vertex` (`v`), `p2`    | 1 número | Ângulo conforme em graus     |
| `sum`      | `$n1, $n2, ...`               | 1 número | Soma de dois ou mais números |

## 6. Chamar outras macros

| Função  | Parâmetros                            | Retorna          | Descrição                    |
| ------- | ------------------------------------- | ---------------- | ---------------------------- |
| `macro` | `"Macro Name"`, `$arg1`, `$arg2`, ... | Saídas da macro  | Executa uma macro carregada  |

Voltar para [Macros e Scripts](macros.html) ou [Linguagem de Macros](macro_language.html).
