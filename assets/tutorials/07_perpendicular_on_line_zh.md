# 7. 过线上一点的垂线

构造一条垂直于直线 `L` 并经过 `L` 上一点 `P` 的测地线。完成本教程将解锁**垂线**工具。

## 1. 设置直线 L 和点 P

我们从直线 `L` 以及位于 `L` 上的点 `P` 开始。点击“继续”。

> reset
> setup: point(name="P", x=0.0, y=0.0), point(name="A", x=0.35, y=0.0, hidden=true), line(name="L", p1="A", p2="P")
> ok

## 2. 以 P 为圆心画圆

选择**圆**工具，绘制一个以 `P` 为圆心的圆。

> tool = circle
> add = circle(center="P")

## 3. 求圆与直线 L 的交点

选择**交点**工具，求新圆与直线 `L` 的交点，创建两个距 `P` 等距的点（`x1` 和 `x2`）。

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. 构造垂线

选择**垂直平分线**工具，点击两个新交点（`x1` 和 `x2`）以构造垂直平分线——它经过 `P` 并与 `L` 成直角。

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. 教程完成

**垂线**工具现已在工具栏的“构造”菜单中解锁。

> ok
