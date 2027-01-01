# 1. Introduction : Utiliser l'outil de géométrie

:::hyperbolic
Apprenez à construire des points, des droites géodésiques et des cercles dans
le disque de Poincaré, et à naviguer dans l'espace hyperbolique à l'aide des
translations de Möbius.
:::
:::euclidean
Apprenez à construire des points, des droites et des cercles dans le plan
euclidien, et à déplacer et inspecter vos constructions.
:::
:::spherical
Apprenez à construire des points, des grands cercles et des cercles sur la
sphère unité, et à faire tourner le globe pour inspecter vos constructions.
:::

:::hyperbolic
## 1. Bienvenue dans le disque de Poincaré

Le disque de Poincaré représente l'intégralité du plan hyperbolique infini à
l'intérieur du cercle unité. Les droites (géodésiques) apparaissent comme
des arcs de cercle orthogonaux au bord, ou comme des diamètres passant par le
centre.
:::
:::euclidean
## 1. Bienvenue dans le plan euclidien

Vous travaillez dans le plan euclidien plat. Les droites s'étendent à
l'infini et les cercles ont un rayon euclidien constant ordinaire.
:::
:::spherical
## 1. Bienvenue sur la sphère unité

Vous travaillez à la surface d'une sphère unité. Les droites (géodésiques)
sont des grands cercles, et la moitié arrière de la sphère est dessinée en
traits pâles.
:::

Cliquez sur Continuer pour commencer.

> reset
> ok

## 2. Sélectionner l'outil Point

Sélectionnez l'outil **Point** dans la barre d'outils.

> tool = point

## 3. Placer deux points

Cliquez près de `(-0.35, -0.25)` pour placer votre premier point (décentré
afin que les droites entre les deux points montrent clairement leur courbure
dans les géométries non euclidiennes).

> add = point(x=-0.35, y=-0.25)

## 4. Placer un deuxième point

Cliquez près de `(0.4, 0.2)` pour placer un deuxième point.

> add = point(x=0.4, y=0.2)

## 5. Tracer une droite géodésique

Passez à l'outil **Droite** et cliquez sur les deux points pour tracer
l'unique droite passant par ceux-ci.

> tool = line
> add = line

## 6. Tracer un cercle

Passez à l'outil **Cercle**. Cliquez sur votre premier point comme centre,
puis sur votre deuxième point sur le cercle.

> tool = circle
> add = circle

## 7. Sélectionner et déplacer

Passez à l'outil **Sélectionner** et faites glisser `p2` vers `(0.2, 0.45)`
pour voir la droite et le cercle se mettre à jour. Si deux objets sont très
proches l'un de l'autre, cliquer plusieurs fois au même endroit permet de
parcourir les objets à proximité.

> tool = select
> drag = p2(x=0.2, y=0.45, tol=0.25)

## 8. Translater le disque (Déplacement de Möbius)

Passez à **Déplacement de Möbius** et faites glisser n'importe où sur la
zone de dessin. Cela applique une isométrie hyperbolique qui ramène une autre
région du disque au centre tout en préservant toutes les distances et tous
les angles hyperboliques.

> tool = moveDisk
> move_disk

## 9. Tutoriel terminé

:::hyperbolic
Vous connaissez maintenant les outils essentiels pour dessiner et naviguer
dans le disque de Poincaré.
:::
:::euclidean
Vous connaissez maintenant les outils essentiels pour dessiner dans le plan
euclidien.
:::
:::spherical
Vous connaissez maintenant les outils essentiels pour dessiner sur la sphère
unité. Utilisez **Rotation 3D et zoom** pour faire tourner la sphère et
inspecter l'hémisphère arrière.
:::

> ok
