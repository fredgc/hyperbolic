# 4. 垂直二等分線と中点

定規とコンパスを使って線分 `AB` の垂直二等分線と中点を作図します。このチュートリアルを完了すると、**中点** ツールと **垂直二等分線** ツールの両方が解放されます。

## 1. 線分 AB を準備する

はっきりした色で描かれた線分 `AB` から始めます。**続ける**をクリックしてください。

> reset
> setup: point(name="A", x=-0.35, y=0.0, color="red"), point(name="B", x=0.35, y=0.0, color="red"), line(name="AB", p1="A", p2="B", style="segment")
> ok

## 2. 補助円を描く

必要に応じてツールバーの色ボタンで薄い色に変更し、**円** ツールを選択して、`A` を中心とし `B` を通る円と、`B` を中心とし `A` を通る2つ目の円を描きます。

> tool = circle
> add = circle(center="A", point="B")
> add = circle(center="B", point="A")

## 3. 2つの円の交点を求める

**交点** ツールを選択し、両方の円をクリックして2つの交点（`x1` と `x2`）を作成します。

> tool = intersection
> construct = intersection(obj1="circle", obj2="circle")

## 4. 垂直二等分線を引いて名前を付ける

必要に応じてツールバーの色ボタンで目立つ色（紫や緑など）に変更し、**直線** ツールを選択して `x1` と `x2` を通る直線（測地線）を引きます。ツールバーで名前（たとえば `bisector`）を変更することもできます。

> tool = line
> add = line(p1="x1", p2="x2")
> output

## 5. 中点を求める

**交点** ツールを選択し、`A` と `B` を結ぶ線と `x1` と `x2` を結ぶ線の交点を求めます。これが `A` と `B` の中点です。

> tool = intersection
> construct = intersection(obj1="AB", obj2="line", text="Find the intersection between the line from A to B and the line from x1 to x2 — this is the midpoint between A and B.")
> output

## 6. 2つの円を非表示にする

`x1` と `x2` が依存しているため、2つの補助円を削除せずに非表示にします。オブジェクトを非表示にする方法は2通りあります。

* 右上のバーにある **オブジェクト** リストボタンをクリックして一覧を開き、各円の横にある **非表示**（目）アイコンをクリックします。

* または **選択** ツールに切り替え、キャンバス上で各円を選択し、ツールバーの **非表示**（目）ボタンをクリックします。

> hide_intermediates

## 7. チュートリアル完了

**中点** ツールと **垂直二等分線** ツールが解放されました。**完了（シーンを保持）** をクリックしてチュートリアルを終了します。

> ok
