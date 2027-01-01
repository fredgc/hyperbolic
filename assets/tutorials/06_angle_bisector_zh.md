# 6. 角平分线

使用尺规平分一个角。完成本教程将解锁**角平分线**工具。

## 1. 设置共享点 A 的两条射线

我们从两条共享顶点 `A` 的射线开始，以醒目颜色绘制。点击“继续”。

> reset
> setup: point(name="A", x=0.0, y=0.0, color="red"), point(name="P", x=0.5, y=0.0, color="red"), point(name="Q", x=0.22, y=0.45, color="red"), line(name="AP", p1="A", p2="P", style="ray"), line(name="AQ", p1="A", p2="Q", style="ray")
> ok

## 2. 构造辅助圆

你可以选择使用工具栏中的颜色按钮切换到较浅的颜色，选择**圆**工具，绘制一个以 `A` 为圆心的圆（例如经过 `P`）。

> tool = circle
> add = circle(center="A")

## 3. 求圆与两条射线的交点

选择**交点**工具，分别点击圆和每条射线，在射线上标记两个等距交点（`x1` 和 `x2`）。

> tool = intersection
> construct = intersection(obj1="circle", obj2="AP")
> construct = intersection(obj1="circle", obj2="AQ")

## 4. 以 x1 和 x2 为圆心绘制两个等半径圆

为了使用圆规确保两个圆具有完全相同的半径，两个圆都使用 `x1` 与 `x2` 之间的距离（因为 $d(x_1, x_2) = d(x_2, x_1)$）：

1. 选择**圆**工具。

2. 点击 `x1`（圆心），然后点击 `x2`（圆上的点）。

3. 点击 `x2`（圆心），然后点击 `x1`（圆上的点）。

> tool = circle
> add = circle(center="x1", point="x2")
> add = circle(center="x2", point="x1")

## 5. 求两个新圆的交点

选择**交点**工具，点击两个新圆以找到它们的交点。

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 6. 绘制角平分线

你可以选择使用工具栏中的颜色按钮切换到醒目的颜色（如绿色或紫色），选择**直线**工具，绘制通过 `A` 和交点的直线。你也可以在工具栏中重命名这条平分线。

> tool = line
> construct = angle_bisector(p1="P", vertex="A", p2="Q")
> output

## 7. 教程完成

**角平分线**工具现已在工具栏的“构造”菜单中解锁。点击**完成**以结束本教程。

> ok
