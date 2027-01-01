# 11. 外接圆与内切圆

构造三角形 `ABC` 的外接圆和内切圆，在过程中隐藏辅助作图线以保持图形清晰。

## 1. 设置三角形 ABC

我们从三角形 `ABC` 及其三条边开始。点击“继续”。

> reset
> setup: point(name="A", x=-0.35, y=-0.2), point(name="B", x=0.35, y=-0.2), point(name="C", x=0.12, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. 构造垂直平分线

选择**垂直平分线**工具，构造 `AB` 和 `BC` 的垂直平分线（`L1` 和 `L2`）。它们的交点就是外心。

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="A", p2="B")
> construct = perpendicular_bisector(p1="B", p2="C")

## 3. 查找外心

使用**交点**工具标记两条垂直平分线（`L1` 和 `L2`）的交点，即外心 `x1`。

> tool = intersection
> construct = intersection(obj1="L1", obj2="L2")
> output

## 4. 绘制外接圆

选择**圆**工具，绘制以外心 `x1` 为圆心、经过 `A` 的圆（它也会经过 `B` 和 `C`）。

> tool = circle
> add = circle(center="x1", point="A")
> output

## 5. 隐藏垂直平分线

为了在构造内切圆前保持画布整洁，使用右上角栏中的**对象**列表按钮（或选中每条直线后点击工具栏中的**隐藏**按钮）隐藏两条垂直平分线（`L1` 和 `L2`）。

> hide_intermediates(L1)
> hide_intermediates(L2)

## 6. 构造角平分线

选择**角平分线**工具，构造角 `ABC` 和角 `BCA` 的角平分线（`r1` 和 `r2`）以定位内心。

> tool = angle_bisector
> construct = angle_bisector(p1="A", vertex="B", p2="C")
> construct = angle_bisector(p1="B", vertex="C", p2="A")

## 7. 查找内心

选择**交点**工具，求两条角平分线（`r1` 和 `r2`）的交点以标记内心 `x2`。

> tool = intersection
> construct = intersection(obj1="r1", obj2="r2")
> output

## 8. 向边 AB 作垂线

选择**垂线**工具，从内心 `x2` 向边 `AB` 作垂线（`L3`）以确定切点方向。

> tool = perpendicular
> construct = perpendicular(line="AB", point="x2")

## 9. 标记 AB 上的切点

选择**交点**工具，求新垂线（`L3`）与边 `AB` 的交点以标记切点 `x3`。

> tool = intersection
> construct = intersection(obj1="L3", obj2="AB")

## 10. 绘制内切圆

选择**圆**工具，绘制以内心 `x2` 为圆心、经过切点 `x3` 的内切圆。注意它与三角形 `ABC` 的三条边都相切。

> tool = circle
> add = circle(center="x2", point="x3")
> output

## 11. 隐藏其余作图线

隐藏角平分线（`r1`、`r2`）和垂线（`L3`），只保留三角形 `ABC`、其外接圆和内切圆可见。

> hide_intermediates(r1)
> hide_intermediates(r2)
> hide_intermediates(L3)

## 12. 教程完成

每个三角形都有内切圆。它是否有外接圆则取决于所处的几何：在欧几里得几何中，每个三角形的垂直平分线都相交于外心；在双曲几何中，如果顶点相距太远，它们可能不相交；在球面几何中，大圆总是成对相交于对跖点，因此每个球面三角形都有外接圆。

> ok
