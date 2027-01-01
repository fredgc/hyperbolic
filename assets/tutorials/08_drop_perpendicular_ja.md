# 8. 直線外の点から垂線を下ろす

直線 `L` の外にある点 `P` から `L` に垂直な測地線を作図します。このチュートリアルを完了すると、**垂線** ツールが解放されます。

## 1. 直線 L と外部の点 P を準備する

直線 `L` と、`L` の上にある外部の点 `P` から始めます。**続ける**をクリックしてください。

> reset
> setup: point(name="A", x=-0.4, y=0.0, hidden=true), point(name="B", x=0.4, y=0.0, hidden=true), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35)
> ok

## 2. 直線 L と交わる円を描く

**円** ツールを選択し、`P` を中心としてクリックした後、円が **直線 `L` と2点で交わる十分な大きさ** になるように `L` の向こう側をクリックします。

> tool = circle
> add = circle(center="P", intersects="L")

## 3. 円と直線 L の交点を求める

**交点** ツールを選択し、新しい円と直線 `L` を交差させて、等距離の2点（`x1` と `x2`）を作成します。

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
