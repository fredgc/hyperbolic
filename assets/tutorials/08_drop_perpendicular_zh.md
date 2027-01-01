# 8. 从线外一点作垂线

从线外一点 `P` 构造一条垂直于直线 `L` 的测地线。完成本教程同样会解锁**垂线**工具。

## 1. 设置直线 L 和外部点 P

我们从直线 `L` 以及位于 `L` 上方的外部点 `P` 开始。点击“继续”。

> reset
> setup: point(name="A", x=-0.4, y=0.0, hidden=true), point(name="B", x=0.4, y=0.0, hidden=true), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35)
> ok

## 2. 绘制穿过直线 L 的圆

选择**圆**工具，点击 `P` 作为圆心，然后在直线 `L` 的另一侧点击，使圆**足够大以与直线 `L` 相交于两点**。

> tool = circle
> add = circle(center="P", intersects="L")

## 3. 求圆与直线 L 的交点

选择**交点**工具，求新圆与直线 `L` 的交点，标记两个等距点（`x1` 和 `x2`）。

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. 构造垂线

选择**垂直平分线**工具，点击两个新交点（`x1` 和 `x2`）以构造它们的垂直平分线——它经过 `P` 并与 `L` 成直角。

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. 教程完成

**垂线**工具现已在工具栏的“构造”菜单中解锁。

> ok
