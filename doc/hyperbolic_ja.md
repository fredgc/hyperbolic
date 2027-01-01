---
title: 双曲幾何学
---

このアプリケーションは、**ポアンカレ円盤モデル**（$\mathbb{D} = \{z \in \mathbb{C} : |z| < 1\}$）を用いて **双曲幾何学** をモデル化しています。

ポアンカレ円盤では、中立幾何学（平行線公準を除くユークリッドの公準）のすべてが成り立つ一方、平行線公準は成り立ちません。直線 $L$ と外部の点 $P \notin L$ が与えられたとき、$P$ を通り $L$ と交わらない異なる直線が **無限に多く** 存在します。

## 1. ポアンカレ円盤モデル

* **点**: 双曲空間のすべての点は、開単位円盤 $|z| < 1$ の内部にあります。境界円 $|z| = 1$ 上の点は無限遠点（理想境界点 $\partial \mathbb{D}$）です。

* **直線（測地線）**: 双曲直線は、単位円と直角（$90^\circ$）に交わるユークリッド円弧、または原点を通るユークリッド直径です。

* **共形性（角度の保存）**: ポアンカレ円盤は共形です。2本の双曲直線のなす角は、交点における接線ベクトルのユークリッド角と一致します。

* **三角形と四角形**: 三角形の内角の和は $\pi$ ラジアン（$180^\circ$）**より小さく** なります。サッケリ四角形の頂角やランベルト四角形の4つ目の角は厳密に鋭角（$< 90^\circ$）です。

## 2. 双曲距離と計量

点が単位円盤の境界（$|z| \to 1$）に近づくにつれて、双曲距離は無限大に向かって指数関数的に増大します。$u, v \in \mathbb{D}$ に対して、次の通りです。

$$d(u, v) = \operatorname{arcosh}\left(1 + \frac{2|u - v|^2}{(1 - |u|^2)(1 - |v|^2)}\right) = 2 \operatorname{artanh}\left|\frac{u - v}{1 - \bar{u}v}\right|$$

原点からユークリッド半径 $r = |z|$ にある点については、次の通りです。

$$\rho = \ln\left(\frac{1+r}{1-r}\right) = 2\operatorname{artanh}(r) \iff r = \tanh(\rho / 2)$$

## 3. 双曲円

$P \in \mathbb{D}$ を中心とする半径 $\rho$ の双曲円は、単位円盤の内部に完全に収まる通常のユークリッド円です。そのユークリッド中心は、真の双曲中心 $P$ に対して原点側へずれています。$p = |P|$、$t = \tanh(\rho / 2)$ とすると、次の通りです。

* **ユークリッド中心**:

  $$C_E = \frac{1 - t^2}{1 - p^2 t^2} P$$

* **ユークリッド半径**:

  $$R_E = \frac{(1 - p^2) t}{1 - p^2 t^2}$$

## 4. 円盤内の作図

* **双曲定規**: 任意の異なる2点 $P, Q \in \mathbb{D}$ に対し、$P$ を単位円について反転して $P' = P / |P|^2$ を得ます。$P, Q, P'$ を通るただ一つのユークリッド円は単位円と直交します（$P, Q, 0$ が同一直線上にある場合は直径になります）。

* **双曲コンパス**: 中心 $P$ と、点 $Q$ または数値半径 $\rho$ が与えられたとき、上記の $C_E$ と $R_E$ を使ってユークリッド円を描画します。

## 5. 等長変換とメビウス変換

双曲平行移動と回転は、円盤の自己同型写像（メビウス変換）です。

$$z \mapsto e^{i\theta} \frac{z - a}{1 - \bar{a} z}, \quad |a| < 1, \; \theta \in \mathbb{R}$$

**メビウス移動** を使うと、すべての双曲距離、円、共形角を保ったまま、任意の点を円盤の中心へ滑らかにドラッグできます。

## 6. 参考文献

* [Wikipedia: Poincaré disk model](https://en.wikipedia.org/wiki/Poincar%C3%A9_disk_model)

* [Wikipedia: Constructions in hyperbolic geometry](https://en.wikipedia.org/wiki/Constructions_in_hyperbolic_geometry)

* [Wikipedia: Circle inversion](https://en.wikipedia.org/wiki/Inversive_geometry#Circle_inversion)

* [NonEuclid Interactive Poincaré Disk Info](https://www.cs.unm.edu/~joel/NonEuclid/)
