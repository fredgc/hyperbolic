# 5. 直线上的点

通过将现有直线与第二条直线相交，构造一个被约束在现有直线上的点。

## 1. 设置直线 AB

我们的目标是使用一条相交的辅助线在直线 `AB` 上构造一个点。我们从经过点 `A` 和 `B` 的直线 `AB` 开始。点击“继续”。

> reset
> setup: point(name="A", x=-0.4, y=0.0, color="red"), point(name="B", x=0.4, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="line")
> ok

## 2. 在 AB 两侧放置两个点

要构建与 `AB` 相交的第二条直线，请选择**点**工具并在 `AB` 的两侧放置两个点：一个在上方（`p1`），一个在下方（`p2`）。

> tool = point
> add = point(x=0.0, y=0.35)
> add = point(x=0.0, y=-0.35)

## 3. 绘制第二条直线

选择**直线**工具，绘制经过 `p1` 和 `p2` 的直线（`L1`），使其与直线 `AB` 相交。

> tool = line
> add = line(p1="p1", p2="p2")

## 4. 求两条直线的交点

选择**交点**工具，点击直线 `AB` 和直线 `L1`，在直线 `AB` 上创建它们的交点（`x1`）。

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection of line AB and line L1.")
> output

## 5. 教程完成

直线 `AB` 和其上的新交点 `x1` 已准备就绪。如果希望图形更整洁，可以使用**对象**列表按钮或工具栏中的**隐藏**（眼睛）图标隐藏辅助点 `p1`、`p2` 和直线 `L1`。点击**完成（保留场景）**以结束本教程。

> ok
