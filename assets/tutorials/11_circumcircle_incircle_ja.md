# 11. 外接円と内接円

図を見やすく保つため途中で作図線を非表示にしながら、三角形 `ABC` の外接円と内接円を作図します。

## 1. 三角形 ABC を準備する

三角形 `ABC` とその3辺から始めます。**続ける**をクリックしてください。

> reset
> setup: point(name="A", x=-0.35, y=-0.2), point(name="B", x=0.35, y=-0.2), point(name="C", x=0.12, y=0.35), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. 垂直二等分線を作図する

**垂直二等分線** ツールを選択し、`AB` と `BC` の垂直二等分線（`L1` と `L2`）を作図します。その交点が外心です。

> tool = perpendicular_bisector
> construct = perpendicular_bisector(p1="A", p2="B")
> construct = perpendicular_bisector(p1="B", p2="C")

## 3. 外心を求める

**交点** ツールを使って、2本の垂直二等分線（`L1` と `L2`）が交わる外心 `x1` を作成します。

> tool = intersection
> construct = intersection(obj1="L1", obj2="L2")
> output

## 4. 外接円を描く

**円** ツールを選択し、外心 `x1` を中心として `A` を通る円を描きます（この円は `B` と `C` も通ります）。

> tool = circle
> add = circle(center="x1", point="A")
> output

## 5. 垂直二等分線を非表示にする

内接円を作図する前にキャンバスをすっきりさせるため、右上のバーの **オブジェクト** リストボタンを使って（または各直線を選択してツールバーの **非表示** をクリックして）、2本の垂直二等分線（`L1` と `L2`）を非表示にします。

> hide_intermediates(L1)
> hide_intermediates(L2)

## 6. 角の二等分線を作図する

**角の二等分線** ツールを選択し、角 `ABC` と角 `BCA` の二等分線（`r1` と `r2`）を作図して内心を探します。

> tool = angle_bisector
> construct = angle_bisector(p1="A", vertex="B", p2="C")
> construct = angle_bisector(p1="B", vertex="C", p2="A")

## 7. 内心を求める

**交点** ツールを選択し、2本の角の二等分線（`r1` と `r2`）を交差させて内心 `x2` を作成します。

> tool = intersection
> construct = intersection(obj1="r1", obj2="r2")
> output

## 8. 辺 AB に垂線を下ろす

**垂線** ツールを選択し、内心 `x2` から辺 `AB` に垂線（`L3`）を下ろして接点の方向を求めます。

> tool = perpendicular
> construct = perpendicular(line="AB", point="x2")

## 9. AB 上の接点を求める

**交点** ツールを選択し、新しい垂線（`L3`）と辺 `AB` を交差させて接点 `x3` を作成します。

> tool = intersection
> construct = intersection(obj1="L3", obj2="AB")

## 10. 内接円を描く

**円** ツールを選択し、内心 `x2` を中心として接点 `x3` を通る内接円を描きます。この円は三角形 `ABC` の3辺すべてに接しています。

> tool = circle
> add = circle(center="x2", point="x3")
> output

## 11. 残りの作図線を非表示にする

角の二等分線（`r1`、`r2`）と下ろした垂線（`L3`）を非表示にして、三角形 `ABC`、外接円、内接円だけが見えるようにします。

> hide_intermediates(r1)
> hide_intermediates(r2)
> hide_intermediates(L3)

## 12. チュートリアル完了

どの三角形にも内接円は存在します。外接円が存在するかどうかは幾何学によって異なります。ユークリッド幾何学では、すべての三角形の垂直二等分線が外心で交わります。双曲幾何学では、頂点同士が離れすぎると交わらない場合があります。球面幾何学では、大円は必ず対蹠点のペアで交わるため、すべての球面三角形に外接円が存在します。

> ok
