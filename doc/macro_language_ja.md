---
title: マクロ言語
---

マクロスクリプトはプレーンな Markdown ファイル (`.hyperbolic.md`) です。
通常の見出しや段落はマクロの説明（およびチュートリアル実行時の手順文）になり、
`>` で始まる引用行に実行可能なディレクティブを記述します。

## 1. スクリプト構造

1.  **タイトル** (`# Macro Name`): 最初のレベル 1 見出しが表示名になります。

2.  **説明**: 最初の `##` 見出しより前のテキストが説明になります。

3.  **セクション** (`## Step Title`): チュートリアル実行時の各ページになります。

4.  **ディレクティブ** (`> ...`): 入力宣言、作図ステップ、出力宣言。

## 2. 入力の宣言

```text
> input $A: point
> input $B: point "2 つ目の端点"
```

-   変数名は `$` で始まります。

-   対応する型: `point` (`pt`)、`line` (`segment`, `ray`)、`circle`、`number` (`num`)。

## 3. 作図ステップと変数

```text
> $c1 = circle(center=$A, point=$B)
> $x1, $x2 = intersection($c1, $c2)
```

-   名前付き引数と位置引数の両方が使えます。

-   2 つのオブジェクトを返すコマンド（`intersection`、`limiting_parallel`、
    `saccheri_summit`）は 1 つまたは 2 つの出力変数を受け取ります。

## 4. 既存オブジェクトの再利用 (`?=`)

```text
> $ab ?= line(p1=$A, p2=$B, style=any)
> $ab = find_or_create line(p1=$A, p2=$B)
> $ab = find_or_create(line(p1=$A, p2=$B))
```

3 つの形式はすべて等価です。`style=any` を付けると直線・線分・半直線のいずれにも
一致します。

## 5. 出力の宣言

```text
> output $center, $circ
```

`output` に含まれない作成オブジェクトは自動的に非表示になります。

## 6. 完全な例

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

[マクロ関数リファレンス](macro_functions.html) または [マクロとスクリプト](macros.html)
を参照してください。
