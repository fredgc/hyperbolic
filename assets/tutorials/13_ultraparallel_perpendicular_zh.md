# 13. 超平行线的公垂线

:::euclidean
本教程仅适用于双曲几何（欧几里得直线永远不会超平行）。
:::
:::spherical
本教程仅适用于双曲几何（不同的大圆总是相交）。
:::
:::hyperbolic
使用希尔伯特的通用尺规作图法，构造垂直于任意两条（非对称）超平行双曲直线的唯一测地线。

## 1. 设置两条非对称超平行线

我们从两条超平行线开始：`L1`（经过 `A` 和 `B`）和 `L2`（经过 `P` 和 `Q`）。注意 `A` 比 `B` 更靠近 `L2`，因此两条直线并不对称。点击“继续”。

> reset
> setup: point(name="A", x=-0.45, y=0.25), point(name="B", x=0.45, y=0.45), line(name="L1", p1="A", p2="B"), point(name="P", x=-0.5, y=0.0, hidden=true), point(name="Q", x=0.5, y=0.0, hidden=true), line(name="L2", p1="P", p2="Q")
> ok

## 2. 从 A 和 B 向 L2 作垂线

选择**垂线**工具，分别从 `A`（`L3`）和 `B`（`L4`）向 `L2` 作垂线。

> tool = perpendicular
> construct = perpendicular(line="L2", point="A")
> construct = perpendicular(line="L2", point="B")

## 3. 标记垂足

选择**交点**工具，求 `L3` 与 `L2` 的交点（垂足 `x1`）以及 `L4` 与 `L2` 的交点（垂足 `x2`）。

> tool = intersection
> construct = intersection(obj1="L3", obj2="L2")
> construct = intersection(obj1="L4", obj2="L2")

## 4. 测量从 A 到 x1 的距离

选择**距离**工具，先点击 `A` 再点击 `x1`，测量 `A-x1 = d(A, x1)`。

> tool = measureDistance
> add = distance(p1="A", p2="x1")

## 5. 将距离 A-x1 转移到 L4 上

选择**圆（半径）**工具，点击 `x2`，选择 `A-x1`，绘制半径为 `d(A, x1)` 的圆 `C1`。

> tool = circleRadius
> add = circle(center="x2", radius="A-x1")

## 6. 在 L4 上标记等高点 C

选择**交点**工具，求 `C1` 与 `L4` 的交点以标记 `x3` 和 `x4`。与 `B` 位于 `L2` 同一侧的那个点到 `L2` 的距离与 `A` 到 `L2` 的距离相等。

> tool = intersection
> construct = intersection(obj1="C1", obj2="L4")

## 7. 隐藏 C1 和未使用的交点（可选）

你不再需要圆 `C1` 或 `L4` 上较低的那个交点（位于 `L2` 上与 `B` 相反的一侧）。你可以通过**对象**列表（眼睛图标）隐藏它们，点击**帮我完成**来隐藏它们，或点击**继续**保留它们可见。

> optional_hide = C1, other_side(x3|x4, L2, B)

## 8. 在 A 处绘制参考圆

为了将 `L1` 沿 `L2` 从 `x1` 平移到 `x2`，选择**圆**工具，绘制以 `A` 为圆心、经过 `x1` 的圆 `C2`。

> tool = circle
> add = circle(center="A", point="x1")

## 9. 求 C2 与 L1 的交点

选择**交点**工具，求 `C2` 与 `L1` 的交点以标记 `x5` 和 `x6`。

> tool = intersection
> construct = intersection(obj1="C2", obj2="L1")

## 10. 绘制第一个参考三角形

为了将 `L3` 与 `L1` 之间的夹角复制到 `L4` 上的 `x4` 处，我们将使用 **SSS**（边-边-边）构建一个全等三角形：复制所有三条边长可保证角度也相等。

点 `A`、`x1` 和 `x5` 在 `L3` 和 `L1` 上已经有两条边。选择**线段**工具，连接 `x1` 和 `x5` 以闭合三角形 `△A x1 x5`。

> tool = segment
> add = segment(p1="x1", p2="x5")

## 11. 测量夹角弦长

选择**距离**工具，先点击 `x1` 再点击 `x5`，测量第三条边 `x1-x5 = d(x1, x5)`。

> tool = measureDistance
> add = distance(p1="x1", p2="x5")

## 12. 在 x4 处绘制匹配的圆

现在我们在 `x4` 处构建全等三角形 `△x4 x2 x7`。第一条边 `x4-x2` 已经与 `A-x1` 相等（来自圆 `C1`）。

选择**圆**工具，绘制以 `x4`（位于 `L2` 上与 `B` 同一侧的交点）为圆心、经过 `x2`（半径等于 `A-x1 = A-x5`）的圆 `C3`。

> tool = circle
> add = circle(center="x4", point="x2")

## 13. 将夹角弦长转移到 x2

选择**圆（半径）**工具，点击 `x2`，选择 `x1-x5` 以绘制圆 `C4`。这将第三条边（弦长 `x1-x5`）转移到了 `x2`。

> tool = circleRadius
> add = circle(center="x2", radius="x1-x5")

## 14. 求 C3 和 C4 的交点

选择**交点**工具，求 `C3` 与 `C4` 的交点（`x7` 和 `x8`）。`L4` **右侧**的交点（`x7`）是我们复制的三角形的第三个顶点。

> tool = intersection
> construct = intersection(obj1="C3", obj2="C4")

## 15. 绘制第二个三角形

选择**线段**工具，连接 `x2` 和 `x7` 以闭合三角形 `△x4 x2 x7`（`x4-x2` 在 `L4` 上，`x4-x7` 在下一步完成）。

所有三对边都相等：

- `d(x4, x2) = d(A, x1)`（来自 `C1`）。

- `d(x4, x7) = d(A, x5)`（来自 `C3` 和 `C2`，半径均为 `A-x1`）。

- `d(x2, x7) = d(x1, x5)`（来自 `C4`）。

因此由 **SSS** 可得 `△x4 x2 x7 ≅ △A x1 x5`。由于全等三角形的对应部分相等，它们的角度也相等——特别是 `∠x2 x4 x7 = ∠x1 A x5`。

> tool = segment
> add = segment(p1="x2", p2="x7")

## 16. 绘制平移后的直线

选择**直线**工具，绘制经过 `x4` 和 `x7`（`L4` 右侧的交点，与 `x5` 对应）的直线 `L5`。请务必选择 `L4` **右侧**的 `x7`——选择左侧的 `x8` 会反射 `L1` 而不是平移它。

因为 `x4` 到 `L2` 的距离与 `A` 相同，且由全等三角形得 `∠x2 x4 x7 = ∠x1 A x5`，所以 `L5` 就是 `L1` 沿 `L2` 刚体平移后的直线。

> tool = line
> add = line(p1="x4", p2="x7")

## 17. 隐藏未使用的圆和点（可选）

你不再需要圆 `C2`、`C3`、`C4`，也不再需要两个未使用的交点（`x6` 和 `x8`）。你可以通过**对象**列表隐藏它们，点击**帮我完成**来隐藏它们，或点击**继续**保留它们可见。

> optional_hide = C2, C3, C4, farthest(x5|x6, B), closest(x7|x8, A)

## 18. 求平移直线与 L1 的交点

选择**交点**工具，求 `L5` 与 `L1` 的交点以找到点 `x9`。

> tool = intersection
> construct = intersection(obj1="L5", obj2="L1")

## 19. 测量从 x4 到 x9 的距离

选择**距离**工具，先点击 `x4` 再点击 `x9`，测量 `x4-x9`。

> tool = measureDistance
> add = distance(p1="x4", p2="x9")

## 20. 将 x4-x9 从 A 沿 L1 转移

选择**圆（半径）**工具，点击 `A`，选择 `x4-x9` 以绘制圆 `C5`。

> tool = circleRadius
> add = circle(center="A", radius="x4-x9")

## 21. 在 L1 上标记等距对应点

选择**交点**工具，求 `C5` 与 `L1` 的交点以标记 `x10` 和 `x11`。因为 `L5` 是 `L1` 沿 `L2` 刚体平移的结果，所以位于 `A` **左侧**的交点（与 `x9` 在 `x4` 的哪一侧相对应）是一个与 `x9` 到 `L2` 的双曲距离完全相等的不同点。

> tool = intersection
> construct = intersection(obj1="C5", obj2="L1")

## 22. 隐藏 C5 和未使用的交点（可选）

你不再需要圆 `C5` 或 `L1` 上更靠近 `x9` 的那个交点。（最后一步只需要 `A` **左侧**较远的那个交点。）你可以通过**对象**列表隐藏它们，点击**帮我完成**来隐藏它们，或点击**继续**保留它们可见。

> optional_hide = C5, closest(x10|x11, x9)

## 23. 构造公垂线

选择**垂直平分线**工具，点击 `x9` 及其在 `A` 左侧的等距对应点（`x10` 或 `x11`）。因为这两点到 `L2` 的双曲距离相等，所以它们的垂直平分线同时垂直于 `L1` 和 `L2`——它就是唯一的公垂线。

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x9", p2="farthest(x10|x11, x9)")
> output

## 24. 教程完成

即使对于任意两条非对称的超平行线，将一条直线沿另一条直线平移也会在 `L1` 上产生一对到 `L2` 等距的点，它们的垂直平分线就是唯一的公垂线。

> ok
:::

:::euclidean
本教程仅适用于双曲几何。

在欧几里得几何中，两条直线要么相交，要么处处平行（永不超平行），因此希尔伯特的构造不适用。请在**菜单 -> 几何**中切换到**双曲**以运行本教程。

## 1. 仅限双曲几何

本教程仅适用于双曲几何。请在**菜单 -> 几何**中切换到**双曲**，或点击**完成**退出。

> ok
:::

:::spherical
本教程仅适用于双曲几何。

在球面几何中，任意两条不同的大圆总是相交，因此不存在超平行线。请在**菜单 -> 几何**中切换到**双曲**以运行本教程。

## 1. 仅限双曲几何

本教程仅适用于双曲几何。请在**菜单 -> 几何**中切换到**双曲**，或点击**完成**退出。

> ok
:::
