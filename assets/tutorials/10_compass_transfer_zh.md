# 10. 复制线段（圆规转移）

将距离 `d(A, B)` 转移到新的圆心 `P`。完成本教程将解锁**圆规**工具。

## 1. 设置线段 AB 和目标点 P

我们从线段 `AB` 和目标圆心 `P` 开始。点击“继续”。

> reset
> setup: point(name="A", x=-0.4, y=0.2), point(name="B", x=-0.1, y=0.2), line(name="AB", p1="A", p2="B", style="segment"), point(name="P", x=0.25, y=-0.2)
> ok

## 2. 测量距离 AB

选择**距离**工具，先点击 `A` 再点击 `B` 以测量 `d(A, B)`。

> tool = measureDistance
> add = distance(p1="A", p2="B")

## 3. 以 P 为圆心、AB 为半径画圆

选择**圆（半径）**工具，点击圆心 `P`，然后选择刚刚创建的距离测量值 `A-B`。

> tool = circleRadius
> add = circle(center="P", radius="A-B")

## 4. 在圆上放置一个点

选择**对象上的点**工具，点击圆 `C1` 上的任意位置，放置一个约束点 `p1`，它到 `P` 的距离等于 `d(A, B)`。

> tool = pointOnLine
> add = point(on="C1")
> output

## 5. 构造复制的线段

选择**线段**工具，连接 `P` 和 `p1`，完成长度为 `d(A, B)` 的复制线段。

> tool = segment
> add = segment(p1="P", p2="p1")
> output

## 6. 教程完成

**圆规**工具现已在“构造”工具栏菜单中解锁。你可以沿圆 `C1` 拖动 `p1`，线段长度始终等于 `d(A, B)`。

> ok
