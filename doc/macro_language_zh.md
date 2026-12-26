---
title: 宏语言
---

宏脚本是纯 Markdown 文件 (`.hyperbolic.md`)。普通标题和段落用于描述宏（在教程
模式下作为步骤说明），以 `>` 开头的引用行包含可执行指令。

## 1. 脚本结构

1.  **标题** (`# 宏名称`)：第一个一级标题设定显示名称。

2.  **描述**：第一个 `##` 之前的文本作为描述。

3.  **章节** (`## 步骤标题`)：作为教程模式下的独立步骤页面。

4.  **指令** (`> ...`)：输入声明、作图步骤和输出声明。

## 2. 声明输入

```text
> input $A: point
> input $B: point "第二个端点"
```

支持的类型：`point` (`pt`)、`line` (`segment`, `ray`)、`circle`、`number` (`num`)。

## 3. 作图步骤与变量

```text
> $c1 = circle(center=$A, point=$B)
> $x1, $x2 = intersection($c1, $c2)
```

函数支持命名参数和位置参数。

## 4. 复用现有对象 (`?=`)

```text
> $ab ?= line(p1=$A, p2=$B, style=any)
> $ab = find_or_create line(p1=$A, p2=$B)
> $ab = find_or_create(line(p1=$A, p2=$B))
```

## 5. 声明输出

```text
> output $center, $circ
```

未列在 `output` 中的对象会自动隐藏。

## 6. 完整示例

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

参见[宏函数参考](macro_functions.html)或返回[宏与脚本](macros.html)。
