# 3. Transformations, panoramique et zoom

:::hyperbolic
Comparez les translations hyperboliques de Möbius (isométries qui préservent
les longueurs et les angles) avec le panoramique et le zoom euclidiens.
:::
:::euclidean
Explorez le panoramique et le zoom dans le plan euclidien et comparez les
mesures d'angles d'une géométrie à l'autre.
:::
:::spherical
Comparez les rotations 3D de la sphère (isométries qui préservent les
longueurs et les angles) avec le zoom sur la sphère unité.
:::

## 1. Un triangle

Nous commençons avec un triangle `ABC` formé de trois segments géodésiques.
Cliquez sur Continuer.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.55, y=0.0), point(name="C", x=0.25, y=0.45), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Mesurer un angle intérieur

Sélectionnez l'outil **Angle** et cliquez sur `A`, puis `B`, puis `C` pour
mesurer l'angle `ABC`. Remarquez que le même triangle donne des **mesures
d'angles différentes** dans chaque géométrie : la plus grande en sphérique,
intermédiaire en euclidienne et la plus petite en hyperbolique.

> tool = measureAngle
> add = angle(p1="A", vertex="B", p2="C")

## 3. Centrer le sommet B avec le déplacement de Möbius

Passez à **Déplacement de Möbius** et faites glisser `B` vers le centre du
disque. Remarquez que la mesure de l'angle ne change **pas** lorsque nous
appliquons une transformation de Möbius : cela change uniquement l'apparence
du triangle dans le disque de Poincaré, car les transformations de Möbius sont
des isométries hyperboliques.

> tool = moveDisk
> move_disk(target="B", tol=0.2)

## 4. Zoomer avec Panoramique et zoom

:::hyperbolic
Passez à **Panoramique et zoom** et zoomez à au moins `2.0x`. De près, les
petites régions hyperboliques paraissent presque euclidiennes, alors qu'à
plus grande échelle (dézoomées), les côtés du triangle semblent nettement
courbés.
:::
:::euclidean
Passez à **Panoramique et zoom** et zoomez à au moins `2.0x`. En géométrie
euclidienne, les droites restent droites à tous les niveaux de zoom.
:::
:::spherical
Passez à **Rotation 3D et zoom** et zoomez à au moins `2.0x`. De près, les
petites régions sphériques paraissent presque plates, alors que dézoomées ou
tournées, les arêtes de grands cercles se courbent vers l'extérieur. Faire
tourner la sphère préserve toutes les distances et tous les angles.
:::

> tool = panZoom
> zoom >= 2.0

## 5. Réinitialiser la vue

Ouvrez le menu **Naviguer** dans la barre d'outils et choisissez
**Réinitialiser la vue** (ou appuyez sur **Origine**) pour revenir au zoom
et au centrage par défaut.

> reset_view

## 6. Tutoriel terminé

:::hyperbolic
Vous avez comparé les translations de Möbius (isométries hyperboliques qui
préservent les angles et les longueurs tout en modifiant l'affichage à
l'écran) avec le panoramique et le zoom euclidiens. Cliquez sur **Terminer**
pour achever le tutoriel.
:::
:::euclidean
Vous avez exploré le panoramique, le zoom et la mesure d'angles dans le plan
euclidien. Essayez de changer de géométrie dans **Menu -> Géométrie** pour
comparer le même triangle ! Cliquez sur **Terminer** pour achever le
tutoriel.
:::
:::spherical
Vous avez exploré la rotation 3D, le zoom et la mesure d'angles sur la sphère
unité. Comme le déplacement de Möbius en géométrie hyperbolique, faire
tourner la sphère préserve toutes les longueurs et tous les angles. Cliquez
sur **Terminer** pour achever le tutoriel.
:::

> ok
