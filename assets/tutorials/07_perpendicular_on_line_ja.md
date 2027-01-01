# 7. 直線上の点を通る垂線

直線 `L` 上の点 `P` を通り、`L` に垂直な測地線を作図します。このチュートリアルを完了すると、**垂線** ツールが解放されます。

## 1. 直線 L と点 P を準備する

直線 `L` とその上の点 `P` から始めます。**続ける**をクリックしてください。

> reset
> setup: point(name="P", x=0.0, y=0.0), point(name="A", x=0.35, y=0.0, hidden=true), line(name="L", p1="A", p2="P")
> ok

## 2. P を中心とする円を描く

**円** ツールを選択し、`P` を中心とする円を描きます。

> tool = circle
> add = circle(center="P")

## 3. 円と直線 L の交点を求める

**交点** ツールを選択し、新しい円と直線 `L` を交差させて、`P` から等距離の2点（`x1` と `x2`）を作成します。

> tool = intersection
> construct = intersection(obj1="circle", obj2="L")

## 4. 垂線を作図する

**垂直二等分線** ツールを選択し、新しい2つの交点（`x1` と `x2`）をクリックして垂直二等分線を作図します。これは `P` を通り、`L` に直角に交わります。

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="x1", p2="x2")
> output

## 5. チュートリアル完了

作図ツールバーメニューで **垂線** ツールが解放されました。

> ok
