---
title: Objets et liste des objets
---

Chaque construction est bâtie à partir de quatre types d'objets : **points**,
**droites** (droites complètes, demi-droites et segments), **cercles** et
**nombres**.

## Signification des objets selon la géométrie

| Objet        | Euclidienne                   | Sphérique                           | Hyperbolique                         |
| ------------ | ----------------------------- | ----------------------------------- | ------------------------------------ |
| **Point**    | $(x, y)$ dans le plan plat    | Vecteur unitaire $(x, y, z)$        | Point dans le disque unité $|z|<1$   |
| **Droite**   | Droite infinie                | Grand cercle complet                | Arc orthogonal ou diamètre du disque |
| **Demi-dr.** | Demi-droite depuis l'origine  | Demi-grand cercle depuis l'origine  | Arc/diamètre vers un point idéal     |
| **Segment**  | Segment droit fini            | Plus court arc de grand cercle      | Arc géodésique fini entre deux pts   |
| **Cercle**   | Cercle euclidien ordinaire    | Lieu à longueur d'arc constante     | Cercle euclidien à centre décalé     |
| **Angle**    | Angle planaire standard       | Angle entre tangentes des cercles   | Angle conforme entre les tangentes   |
| **Distance** | $2\times$ longueur euclid.    | Longueur d'arc (max $\pi$)          | Métrique hyperbolique (non bornée)   |

## La boîte de dialogue Liste des objets

Ouvrez le bouton de la liste **Objets** en haut à droite pour inspecter et
modifier chaque objet de la figure actuelle. Chaque ligne comprend :

* **Icône de couleur (à gauche)** : cliquez sur l'icône de l'objet pour
  ouvrir un menu contextuel et modifier sa couleur de palette (prend en
  charge Annuler/Rétablir).

* **Nom modifiable** : cliquez sur le nom pour renommer l'objet directement.

* **Infobulle au survol** : survolez une ligne pour voir comment l'objet a
  été créé (par exemple, *« Intersection de L1 et L2 »*, *« Segment passant
  par P et Q »*, ou *« Cercle centré en A passant par B »*).

* **Indicateur non défini (`link_off`)** : apparaît à côté d'un point
  d'intersection lorsque ses objets générateurs ne se coupent plus dans la
  géométrie actuelle (par exemple, après un changement de géométrie).

* **Afficher / Masquer (icône œil)** : bascule la visibilité sans supprimer
  les objets dépendants. Les objets intermédiaires masqués restent des
  contraintes actives.

* **Verrouiller / Déverrouiller (icône cadenas)** : fige la position ou la
  valeur d'un objet. Le solveur de contraintes respecte les objets
  verrouillés lors du déplacement d'autres parties de la construction.

## Sélection et parcours des objets

Avec l'outil **Sélectionner** (`Esc`), cliquez sur un objet sur le canevas
pour le sélectionner. Si plusieurs objets se superposent au même endroit,
cliquer plusieurs fois les parcourt du plus proche au plus éloigné.
