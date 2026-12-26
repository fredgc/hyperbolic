---
title: Makrokomandų kalba
---

Makrokomandų scenarijai yra paprasti Markdown failai (`.hyperbolic.md`).
Įprastos antraštės ir pastraipos aprašo makrokomandą, o eilutės, prasidedančios
`>`, nurodo vykdomas instrukcijas.

## 1. Scenarijaus struktūra

1.  **Pavadinimas** (`# Pavadinimas`): pirmoji 1 lygio antraštė nustato
    rodomą pavadinimą.

2.  **Aprašymas**: tekstas prieš pirmą `##`.

3.  **Skyriai** (`## Žingsnis`): atskiri pamokos puslapiai.

4.  **Direktyvos** (`> ...`): įvestys, konstrukcijos žingsniai ir išvestys.

## 2. Įvesčių deklaravimas

```text
> input $A: point
> input $B: point "Antrasis galas"
```

Palaikomi tipai: `point` (`pt`), `line` (`segment`, `ray`), `circle`,
`number` (`num`).

## 3. Konstrukcijos žingsniai ir kintamieji

```text
> $c1 = circle(center=$A, point=$B)
> $x1, $x2 = intersection($c1, $c2)
```

Funkcijos priima vardinius arba pozicinius argumentus.

## 4. Esamų objektų panaudojimas (`?=`)

```text
> $ab ?= line(p1=$A, p2=$B, style=any)
> $ab = find_or_create line(p1=$A, p2=$B)
> $ab = find_or_create(line(p1=$A, p2=$B))
```

## 5. Išvesčių deklaravimas

```text
> output $center, $circ
```

Objektai, nenurodyti `output`, automatiškai paslepiami.

## 6. Pavyzdys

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

Žr. [Makrokomandų funkcijos](macro_functions.html) arba
[Makrokomandos ir scenarijai](macros.html).
