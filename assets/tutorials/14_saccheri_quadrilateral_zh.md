# 14. 萨凯里四边形

构造一个具有两个直角底角和两条等长腰的萨凯里四边形，以度为单位测量两个顶角并求和。顶角的大小取决于你所处的几何：在双曲几何中严格小于 $90^\circ$（和 $< 180^\circ$），在欧几里得几何中等于 $90^\circ$（和 $= 180^\circ$），在球面几何中严格大于 $90^\circ$（和 $> 180^\circ$）。

## 1. 设置底边线段 AB

我们从底边线段 `AB` 开始。点击“继续”。

> reset
> setup: point(name="A", x=-0.25, y=-0.2), point(name="B", x=0.25, y=-0.2), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. 在 A 和 B 处作垂线

选择**垂线**工具，在 `A`（`L1`）和 `B`（`L2`）处分别构造垂直于 `AB` 的直线。

> tool = perpendicular
> construct = perpendicular(line="AB", point="A")
> construct = perpendicular(line="AB", point="B")

## 3. 在第一条垂线上放置顶边点

选择**对象上的点**工具，点击 `A` 上方的垂线 `L1`，放置一个约束点 `p1`。

> tool = pointOnLine
> add = point(on="L1")

## 4. 测量腰长 A 到 p1

选择**距离**工具，先点击 `A` 再点击 `p1`，测量腰长 `A-p1 = d(A, p1)`。

> tool = measureDistance
> add = distance(p1="A", p2="p1")

## 5. 将腰长转移到 B

选择**圆（半径）**工具，点击 `B`，在参数面板中选择 `A-p1`，绘制半径为 `d(A, p1)` 的圆 `C1`。

> tool = circleRadius
> add = circle(center="B", radius="A-p1")

## 6. 标记第二个顶边点

选择**交点**工具，求圆 `C1` 与垂线 `L2` 的交点，标记距 `B` 等距离的两个交点（`x1` 和 `x2`）。在下一步中，你将使用位于 `AB` **上方**（与 `p1` 同侧）的那个点。

> tool = intersection
> construct = intersection(obj1="C1", obj2="L2")

## 7. 连接顶边线段

选择**线段**工具，连接 `p1` 和位于 `AB` 上与 `p1` 同侧的交点（`x1` 或 `x2`），构成萨凯里四边形的顶边。

> tool = segment
> add = segment(p1="p1", p2="x1|x2")
> output

## 8. 以度为单位测量两个顶角

选择**角度**工具以测量两个顶角：

1. 依次点击 `A`、`p1`、第二个顶边点（`x1` 或 `x2`），测量 `α 1`。

2. 依次点击 `p1`、同一顶边点（`x1` 或 `x2`）、`B`，测量 `α 2`。

然后点击参数面板中 `α 1` 和 `α 2` 旁边的 `rad` 单位徽章，将两者都以度（`°`）显示。注意两个顶角相等。

> tool = measureAngle
> add = angle(p1="A", vertex="p1", p2="x1|x2")
> add = angle(p1="p1", vertex="x1|x2", p2="B")
> unit = "α 1" -> deg
> unit = "α 2" -> deg

## 9. 对顶角求和

从“测量”菜单中选择**数值求和**，在参数面板中点击 `α 1` 和 `α 2`，然后点击**完成**。因为两个顶角均以度为单位，`sum1` 也以度显示。`sum1` 的值取决于你所处的几何：

- 在**双曲**几何中，`sum1` 严格小于 $180^\circ$。

- 在**欧几里得**几何中，`sum1` 等于 $180^\circ$。

- 在**球面**几何中，`sum1` 严格大于 $180^\circ$。

> tool = sumNumbers
> add = sum(numbers="α 1,α 2")
> output

## 10. 教程完成

你已构造了一个萨凯里四边形，并以度为单位测量了它相等的两个顶角。试着沿 `L1` 拖动 `p1`，观察 `α 1`、`α 2` 和 `sum1` 的更新：在双曲几何中顶角保持为锐角（$< 90^\circ$，和 $< 180^\circ$），在欧几里得几何中保持为直角（$= 90^\circ$，和 $= 180^\circ$），而在球面几何中（对于较短的腰）顶角为钝角（$> 90^\circ$，和 $> 180^\circ$）。

> ok
