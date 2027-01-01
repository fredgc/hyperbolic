---
title: Géométrie hyperbolique
---

Cette application modélise la **géométrie hyperbolique** dans le **disque de
Poincaré** ($\mathbb{D} = \{z \in \mathbb{C} : |z| < 1\}$).

Dans le disque de Poincaré, toute la géométrie neutre (les postulats
d'Euclide sans le postulat des parallèles) est vérifiée, tandis que le
postulat des parallèles est faux : étant donné une droite $L$ et un point
extérieur $P \notin L$, il existe **une infinité** de droites distinctes
passant par $P$ qui ne coupent jamais $L$.

## 1. Le modèle du disque de Poincaré

* **Points** : chaque point de l'espace hyperbolique se trouve à l'intérieur
  du disque unité ouvert $|z| < 1$. Les points sur le cercle bord $|z| = 1$
  sont des points à l'infini (points idéaux $\partial \mathbb{D}$).

* **Droites (géodésiques)** : les droites hyperboliques sont des arcs de
  cercle euclidiens qui coupent le cercle unité à angle droit ($90^\circ$),
  ou des diamètres euclidiens passant par l'origine.

* **Angles conformes** : le disque de Poincaré est conforme : l'angle entre
  deux droites hyperboliques est égal à l'angle euclidien entre leurs
  vecteurs tangents à leur point d'intersection.

* **Triangles et quadrilatères** : la somme des angles intérieurs d'un
  triangle est **inférieure à** $\pi$ radians ($180^\circ$). Les angles au
  sommet de Saccheri et le quatrième angle d'un quadrilatère de Lambert sont
  strictement aigus ($< 90^\circ$).

## 2. Distance et métrique hyperboliques

À mesure que les points s'approchent du bord du disque unité ($|z| \to 1$),
les distances hyperboliques croissent exponentiellement vers l'infini. Pour
$u, v \in \mathbb{D}$ :

$$d(u, v) = \operatorname{arcosh}\left(1 + \frac{2|u - v|^2}{(1 - |u|^2)(1 - |v|^2)}\right) = 2 \operatorname{artanh}\left|\frac{u - v}{1 - \bar{u}v}\right|$$

Pour un point à un rayon euclidien $r = |z|$ de l'origine :

$$\rho = \ln\left(\frac{1+r}{1-r}\right) = 2\operatorname{artanh}(r) \iff r = \tanh(\rho / 2)$$

## 3. Cercles hyperboliques

Un cercle hyperbolique de rayon $\rho$ centré en $P \in \mathbb{D}$ est un
cercle euclidien ordinaire contenu strictement à l'intérieur du disque unité.
Son centre euclidien est décalé vers l'origine par rapport au vrai centre
hyperbolique $P$. Avec $p = |P|$ et $t = \tanh(\rho / 2)$ :

* **Centre euclidien** :

  $$C_E = \frac{1 - t^2}{1 - p^2 t^2} P$$

* **Rayon euclidien** :

  $$R_E = \frac{(1 - p^2) t}{1 - p^2 t^2}$$

## 4. Constructions dans le disque

* **Règle hyperbolique** : par deux points distincts $P, Q \in \mathbb{D}$,
  on inverse $P$ par rapport au cercle unité pour obtenir $P' = P / |P|^2$.
  L'unique cercle euclidien passant par $P, Q, P'$ coupe le cercle unité
  orthogonalement (ou est un diamètre si $P, Q, 0$ sont alignés).

* **Compas hyperbolique** : étant donné un centre $P$ et soit un point $Q$,
  soit un rayon numérique $\rho$, le cercle euclidien est tracé à l'aide de
  $C_E$ et $R_E$ ci-dessus.

## 5. Isométries et transformations de Möbius

Les translations et rotations hyperboliques sont des automorphismes du disque
(transformations de Möbius) :

$$z \mapsto e^{i\theta} \frac{z - a}{1 - \bar{a} z}, \quad |a| < 1, \; \theta \in \mathbb{R}$$

Utilisez **Déplacement de Möbius** pour amener fluidement n'importe quel
point au centre du disque tout en préservant toutes les distances
hyperboliques, les cercles et les angles conformes.

## 6. Pour aller plus loin

* [Wikipedia : Disque de Poincaré](https://fr.wikipedia.org/wiki/Disque_de_Poincar%C3%A9)

* [Wikipedia : Géométrie hyperbolique](https://fr.wikipedia.org/wiki/G%C3%A9om%C3%A9trie_hyperbolique)

* [Wikipedia : Inversion (géométrie)](https://fr.wikipedia.org/wiki/Inversion_(g%C3%A9om%C3%A9trie))

* [NonEuclid Interactive Poincaré Disk Info](https://www.cs.unm.edu/~joel/NonEuclid/)
