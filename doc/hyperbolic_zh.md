---
title: 双曲几何
---

本应用在**庞加莱圆盘模型**（$\mathbb{D} = \{z \in \mathbb{C} : |z| < 1\}$）中模拟**双曲几何**。

在庞加莱圆盘中，所有中立几何（不含平行公设的欧几里得公设）均成立，而平行公设不成立：给定一条直线 $L$ 和线外一点 $P \notin L$，经过 $P$ 有**无穷多条**不同的直线永不与 $L$ 相交。

## 1. 庞加莱圆盘模型

* **点**：双曲空间中的每个点都位于开单位圆盘 $|z| < 1$ 内。边界圆 $|z| = 1$ 上的点是无穷远点（理想边界点 $\partial \mathbb{D}$）。

* **直线（测地线）**：双曲直线是与单位圆以直角（$90^\circ$）相交的欧几里得圆弧，或通过原点的欧几里得直径。

* **保角性**：庞加莱圆盘是保角的——两条双曲直线之间的夹角等于它们在交点处切向量之间的欧几里得夹角。

* **三角形与四边形**：三角形内角和**小于** $\pi$ 弧度（$180^\circ$）。萨凯里四边形的顶角和兰伯特四边形的第四个角都严格为锐角（$< 90^\circ$）。

## 2. 双曲距离与度量

随着点靠近单位圆盘的边界（$|z| \to 1$），双曲距离呈指数级增长至无穷大。对于 $u, v \in \mathbb{D}$：

$$d(u, v) = \operatorname{arcosh}\left(1 + \frac{2|u - v|^2}{(1 - |u|^2)(1 - |v|^2)}\right) = 2 \operatorname{artanh}\left|\frac{u - v}{1 - \bar{u}v}\right|$$

对于距原点欧几里得半径为 $r = |z|$ 的点：

$$\rho = \ln\left(\frac{1+r}{1-r}\right) = 2\operatorname{artanh}(r) \iff r = \tanh(\rho / 2)$$

## 3. 双曲圆

以 $P \in \mathbb{D}$ 为圆心、半径为 $\rho$ 的双曲圆是严格包含在单位圆盘内部的普通欧几里得圆。相对于真实的双曲圆心 $P$，其欧几里得圆心向原点方向偏移。设 $p = |P|$ 且 $t = \tanh(\rho / 2)$：

* **欧几里得圆心**：

  $$C_E = \frac{1 - t^2}{1 - p^2 t^2} P$$

* **欧几里得半径**：

  $$R_E = \frac{(1 - p^2) t}{1 - p^2 t^2}$$

## 4. 圆盘中的作图

* **双曲直尺**：对于任意两个不同的点 $P, Q \in \mathbb{D}$，将 $P$ 关于单位圆反演得到 $P' = P / |P|^2$。经过 $P, Q, P'$ 的唯一欧几里得圆与单位圆正交（若 $P, Q, 0$ 共线，则为直径）。

* **双曲圆规**：给定圆心 $P$ 以及点 $Q$ 或数值半径 $\rho$，使用上述 $C_E$ 和 $R_E$ 绘制欧几里得圆。

## 5. 等距变换与莫比乌斯变换

双曲平移和旋转是圆盘自同构（莫比乌斯变换）：

$$z \mapsto e^{i\theta} \frac{z - a}{1 - \bar{a} z}, \quad |a| < 1, \; \theta \in \mathbb{R}$$

使用**莫比乌斯移动**可平滑地将任意点拖至圆盘中心，同时保持所有双曲距离、圆和保角性不变。

## 6. 延伸阅读

* [维基百科：庞加莱圆盘模型](https://zh.wikipedia.org/wiki/%E5%BA%9E%E5%8A%A0%E8%8E%B1%E5%9C%86%E7%9B%98%E6%A8%A1%E5%9E%8B)

* [Wikipedia: Constructions in hyperbolic geometry](https://en.wikipedia.org/wiki/Constructions_in_hyperbolic_geometry)

* [Wikipedia: Circle inversion](https://en.wikipedia.org/wiki/Inversive_geometry#Circle_inversion)

* [NonEuclid Interactive Poincaré Disk Info](https://www.cs.unm.edu/~joel/NonEuclid/)
