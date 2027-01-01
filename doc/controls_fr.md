---
title: Guide de la barre d'outils
---

La barre d'outils est organisée en six groupes d'outils disposés de gauche à
droite. Cliquez sur un bouton pour activer un outil, ou cliquez sur la petite
flèche déroulante à côté du groupe actif pour changer d'outil dans ce groupe.

Pour plus de détails sur les paramètres numériques et les curseurs, voir
**Nombres et curseurs**. Pour les propriétés des objets et le
masquage/verrouillage, voir **Objets et liste des objets**.

## 1. Naviguer (Sélection et vue)

* **Sélectionner (`Esc`)** : cliquez sur des objets pour les sélectionner,
  faites glisser des points libres ou contraints, ou faites glisser des objets
  dérivés à l'aide du solveur de contraintes. Cliquer plusieurs fois au même
  endroit permet de parcourir les objets superposés.

* **Déplacement de Möbius** *(Hyperbolique uniquement)* : faites glisser
  n'importe où sur le disque pour appliquer une translation hyperbolique
  (isométrie) qui amène une autre région au centre tout en préservant toutes
  les distances et tous les angles hyperboliques.

* **Panoramique et zoom / Rotation 3D et zoom (`Z`)** :

  * En **euclidienne** et **hyperbolique**, faites glisser pour déplacer la
    vue et utilisez la molette ou le pincement pour zoomer.

  * En **sphérique**, faites glisser pour faire tourner le globe 3D et
    utilisez la molette ou le pincement pour zoomer.

* **Réinitialiser la vue (`Home`)** : disponible dans le menu **Naviguer**
  pour revenir au centre et au zoom par défaut.

## 2. Points

* **Point (`P`)** : place un point libre sur le canevas.

* **Point sur un objet** : place un point contraint à glisser le long d'une
  droite, d'une demi-droite, d'un segment ou d'un cercle existant.

* **Milieu** : construit le milieu entre deux points *(débloqué par le
  tutoriel 4)*.

* **Intersection (`I`)** : cliquez sur deux droites ou cercles pour marquer
  leur(s) point(s) d'intersection.

## 3. Droites

* **Droite (`L`)** : trace une droite complète (géodésique / grand cercle)
  passant par deux points.

* **Segment** : trace un segment fini entre deux points.

* **Demi-droite** : trace une demi-droite partant du premier point et passant
  par le second.

* **Prolonger la droite** : prolonge un segment ou une demi-droite existant
  en une droite complète.

## 4. Cercles

* **Cercle (`C`)** : cliquez sur un point centre, puis sur un second point du
  cercle.

* **Cercle (Rayon)** : cliquez sur un point centre, puis sélectionnez un
  nombre existant dans le panneau Paramètres comme rayon.

## 5. Construire

Les outils de construction avancés se débloquent au fur et à mesure des
tutoriels correspondants (ou tous immédiatement via **Paramètres -> Afficher
tous les outils**) :

* **Triangle équilatéral** : construit un triangle équilatéral à partir d'une
  paire de points de base *(tutoriel 9)*.

* **Médiatrice** : construit la médiatrice de deux points *(tutoriel 4)*.

* **Bissectrice** : construit la bissectrice de l'angle formé par trois
  points *(tutoriel 6)*.

* **Perpendiculaire** : construit une droite perpendiculaire à une droite
  donnée passant par un point *(tutoriels 7 et 8)*.

* **Compas** : reporte la distance entre deux points vers un nouveau centre
  *(tutoriel 10)*.

## 6. Mesurer

Le menu **Mesurer** se trouve dans le panneau Paramètres / Nombres :

* **Nombre libre** : affiche le bouton **+** pour ajouter un paramètre libre.

* **Distance** : mesure la distance entre deux points.

* **Angle** : mesure l'angle formé par trois points (premier, sommet,
  second).

* **Coord X / Coord Y** : mesure les coordonnées (longitude/latitude sur la
  sphère).

* **Sommer les nombres** : crée un nombre égal à la somme de deux nombres
  sélectionnés ou plus.

* **Réorganiser les nombres** : affiche des poignées de glisser-déposer pour
  réorganiser les nombres dans le panneau.

## Barre d'objet sélectionné et raccourcis

Lorsqu'un objet est sélectionné, la barre d'outils affiche son nom (cliquer
pour renommer), le sélecteur de **couleur**, **Masquer/Afficher**,
**Verrouiller/Déverrouiller** et **Supprimer**. Les raccourcis standard
(`Ctrl+Z` Annuler, `Ctrl+Y` Rétablir, `Ctrl+C`/`V`/`X`, `Ctrl+N`, `Ctrl+O`)
sont pris en charge sur ordinateur/web.
