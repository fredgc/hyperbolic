---
title: Makrokomandų funkcijos
---

Šiame puslapyje pateikiamos visos 20 integruotų makrokomandų kalbos funkcijų.

## 1. Tiesės, atkarpos ir spinduliai

| Funkcija  | Parametrai (sinonimai)        | Grąžina  | Aprašymas                         |
| --------- | ----------------------------- | -------- | --------------------------------- |
| `line`    | `p1` (`from`), `p2` (`to`)    | 1 tiesė  | Geodezinė tiesė per p1 ir p2      |
| `segment` | `p1` (`from`), `p2` (`to`)    | 1 tiesė  | Geodezinė atkarpa tarp p1 ir p2   |
| `ray`     | `p1` (`from`), `p2` (`to`)    | 1 tiesė  | Geodezinis spindulys iš p1 per p2 |

## 2. Apskritimai ir skriestuvas

| Funkcija        | Parametrai (sinonimai)             | Grąžina      | Aprašymas                              |
| --------------- | ---------------------------------- | ------------ | -------------------------------------- |
| `circle`        | `center` (`c`), `point` (`p`)      | 1 apskritimas| Apskritimas centru `center` per `point`|
| `circle_radius` | `center` (`c`), `radius` (`r`)     | 1 apskritimas| Apskritimas su spinduliu `radius`      |
| `compass`       | `center` (`c`), `p1`, `p2`         | 1 apskritimas| Apskritimas su spinduliu `d(p1,p2)`    |

## 3. Sankirtos ir laisvi objektai

| Funkcija       | Parametrai (sinonimai)                          | Grąžina      | Aprašymas                     |
| -------------- | ----------------------------------------------- | ------------ | ----------------------------- |
| `intersection` | `obj1` (`curve1`, `c1`), `obj2` (`curve2`, `c2`)| 1–2 taškai   | Dviejų kreivių sankirta       |
| `point`        | `x`, `y`, nebūtinas `name`                      | 1 taškas     | Laisvas taškas `(x, y)`       |
| `number`       | `value`, nebūtinas `name`                       | 1 skaičius   | Laisvas parametras (`1.0`)    |

## 4. Sudėtinės konstrukcijos

| Funkcija                 | Parametrai (sinonimai)                 | Grąžina     | Aprašymas                        |
| ------------------------ | -------------------------------------- | ----------- | -------------------------------- |
| `midpoint`               | `p1`, `p2`                             | 1 taškas    | Hiperbolinis vidurio taškas      |
| `perpendicular`          | `line` (`base`), `point` (`p1`, `p`)   | 1 tiesė     | Statmuo per `point`              |
| `perpendicular_bisector` | `p1`, `p2`                             | 1 tiesė     | Statmenoji vidurio linija        |
| `angle_bisector`         | `p1`, `vertex` (`v`), `p2`             | 1 spindulys | Kampo pusiaukampinė              |
| `equilateral_triangle`   | `p1`, `p2`                             | 1 taškas    | Lygiakraščio trikampio viršūnė   |
| `limiting_parallel`      | `line` (`base`), `point` (`p`)         | 1–2 tiesės  | Ribinė(s) lygiagretė(s)          |
| `common_perpendicular`   | `line1` (`l1`), `line2` (`l2`)         | 1 tiesė     | Bendras statmuo                  |
| `saccheri_summit`        | `p1` (`a`), `p2` (`b`), `height` (`h`) | 1–2 taškai  | Sakerio keturkampio viršūnės     |

## 5. Matavimai ir aritmetika

| Funkcija   | Parametrai (sinonimai)        | Grąžina    | Aprašymas                     |
| ---------- | ----------------------------- | ---------- | ----------------------------- |
| `distance` | `p1`, `p2`                    | 1 skaičius | Hiperbolinis atstumas         |
| `angle`    | `p1`, `vertex` (`v`), `p2`    | 1 skaičius | Kampas laipsniais             |
| `sum`      | `$n1, $n2, ...`               | 1 skaičius | Skaičių suma                  |

## 6. Kitų makrokomandų iškvietimas

| Funkcija | Parametrai                            | Grąžina  | Aprašymas                       |
| -------- | ------------------------------------- | -------- | ------------------------------- |
| `macro`  | `"Macro Name"`, `$arg1`, `$arg2`, ... | Išvestys | Vykdo įkeltą makrokomandą       |

Grįžti į [Makrokomandos ir scenarijai](macros.html) arba
[Makrokomandų kalba](macro_language.html).
