# 6. 角の二等分線

定規とコンパスを使って角を二等分します。このチュートリアルを完了すると、**角の二等分線** ツールが解放されます。

## 1. 点 A を共有する2つの半直線を準備する

頂点 `A` を共有する、はっきりした色の2つの半直線から始めます。**続ける**をクリックしてください。

> reset
> setup: point(name="A", x=0.0, y=0.0, color="red"), point(name="P", x=0.5, y=0.0, color="red"), point(name="Q", x=0.22, y=0.45, color="red"), line(name="AP", p1="A", p2="P", style="ray"), line(name="AQ", p1="A", p2="Q", style="ray")
> ok

## 2. 補助円を作図する

必要に応じてツールバーの色ボタンで薄い色に変更し、**円** ツールを選択して、`A` を中心とする円（たとえば `P` を通る円）を描きます。

> tool = circle
> add = circle(center="A")

## 3. 円と両方の半直線の交点を求める

**交点** ツールを選択し、円と各半直線をクリックして、半直線上に等距離の2つの交点（`x1` と `x2`）を作成します。

> tool = intersection
> construct = intersection(obj1="circle", obj2="AP")
> construct = intersection(obj1="circle", obj2="AQ")

## 4. x1 と x2 を中心とする等半径の2つの円を描く

コンパスで2つの円の半径を完全に等しくするため、両方に `x1` と `x2` の距離を使います（$d(x_1, x_2) = d(x_2, x_1)$）。

1. **円** ツールを選択します。

2. `x1`（中心）をクリックし、次に `x2`（円周上の点）をクリックします。

3. `x2`（中心）をクリックし、次に `x1`（円周上の点）をクリックします。

> tool = circle
> add = circle(center="x1", point="x2")
> add = circle(center="x2", point="x1")

## 5. 新しい2つの円の交点を求める

**交点** ツールを選択し、新しい2つの円をクリックして交点を求めます。

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 6. 角の二等分線を引く

必要に応じてツールバーの色ボタンで目立つ色（緑や紫など）に変更し、**直線** ツールを選択して、`A` と交点を通る直線を引きます。ツールバーで二等分線の名前を変更することもできます。

> tool = line
> construct = angle_bisector(p1="P", vertex="A", p2="Q")
> output

## 7. チュートリアル完了

作図ツールバーメニューで **角の二等分線** ツールが解放されました。**完了**をクリックしてチュートリアルを終了します。

> ok
