# 9. 等边三角形

构造以 `AB` 为底边的等边三角形。完成本教程将解锁**等边三角形**工具。

## 1. 设置底边线段 AB

我们从线段 `AB` 开始。点击“继续”。

> reset
> setup: point(name="A", x=-0.25, y=-0.1), point(name="B", x=0.25, y=-0.1), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. 绘制等半径圆

选择**圆**工具。绘制一个以 `A` 为圆心、经过 `B` 的圆，以及一个以 `B` 为圆心、经过 `A` 的圆。

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. 求两圆的交点

选择**交点**工具，点击两个圆以标记它们的交点（`x1` 和 `x2`）。任意一个交点到 `A` 和 `B` 的距离都相等。

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")
> output

## 4. 构造其余两条边

选择**线段**工具，构造从 `A` 到 `x1` 的线段和从 `B` 到 `x1` 的线段，完成等边三角形。

> tool = segment
> add = segment(p1="A", p2="x1")
> add = segment(p1="B", p2="x1")
> output

## 5. 隐藏构造圆

你可以隐藏中间构造对象而无需删除它们（因为 `x1` 仍然依赖于这两个圆）。切换到**选择**工具，选择每个圆并点击工具栏中的**隐藏**（眼睛）图标——或者使用右上栏的**对象**列表按钮——来隐藏两个圆。

> hide_intermediates

## 6. 教程完成

**等边三角形**工具现已在工具栏的“构造”菜单中解锁。

> ok
