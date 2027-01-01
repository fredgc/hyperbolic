# 4. 垂直平分线与中点

使用尺规构造线段 `AB` 的垂直平分线和中点。完成本教程将同时解锁**中点**和**垂直平分线**工具。

## 1. 设置线段 AB

我们从用醒目颜色绘制的线段 `AB` 开始。点击“继续”。

> reset
> setup: point(name="A", x=-0.35, y=0.0, color="red"), point(name="B", x=0.35, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. 绘制辅助圆

可选：使用工具栏中的颜色按钮切换到较浅的颜色，然后选择**圆**工具，绘制一个以 `A` 为圆心、经过 `B` 的圆，以及第二个以 `B` 为圆心、经过 `A` 的圆。

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. 求两圆交点

选择**交点**工具，点击两个圆以标记它们的两个交点（`x1` 和 `x2`）。

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 4. 绘制并重命名垂直平分线

可选：使用工具栏中的颜色按钮切换到醒目的颜色（如紫色或绿色），选择**直线**工具，绘制经过 `x1` 和 `x2` 的直线（测地线）。你也可以在工具栏中将其重命名（例如重命名为 `bisector`）。

> tool = line
> add = line(p1="x1", p2="x2")
> output

## 5. 标记中点

选择**交点**工具，求从 `A` 到 `B` 的线段与从 `x1` 到 `x2` 的直线的交点——这就是 `A` 与 `B` 之间的中点。

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection between the line from A to B and the line from x1 to x2 — this is the midpoint between A and B.")
> output

## 6. 隐藏两个圆

隐藏两个辅助作图圆，不要删除它们（因为 `x1` 和 `x2` 依赖于它们）。你可以通过以下任意一种方式隐藏对象：

* 点击右上角栏中的**对象**列表按钮打开对象列表，然后点击每个圆旁边的**隐藏**（眼睛）图标。

* 或者切换到**选择**工具，在画布上选中每个圆，然后点击工具栏中的**隐藏**（眼睛）按钮。

> hide_intermediates

## 7. 教程完成

**中点**和**垂直平分线**工具现已解锁。点击**完成（保留场景）**以结束本教程。

> ok
