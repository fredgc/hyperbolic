---
title: Macros et scripts
---

Une **macro** est une construction hyperbolique réutilisable regroupée en un
seul outil. Au lieu de répéter une séquence à la règle et au compas à chaque
fois, vous sélectionnez une macro, cliquez sur ses objets d'entrée sur le
canevas, et l'outil crée toute la construction en une fois.

Les macros et les tutoriels interactifs partagent le même format de script
Markdown (`.hyperbolic.md`). Vous pouvez exécuter un script comme **Macro**
ou comme **Tutoriel** guidé.

## 1. Fonctionnement des macros

Lorsque vous exécutez une macro depuis le menu **Construire** :

-   **Invites d'entrée :** L'outil vous demande dans l'ordre chaque entrée
    déclarée (points, droites, cercles ou nombres).

-   **Construction réactive :** Chaque étape ajoute de vrais objets et
    contraintes au graphe. Déplacer une entrée met automatiquement à jour
    les sorties.

-   **Intermédiaires masqués :** Seules les variables listées dans
    `> output ...` (ou celles de la dernière étape si `output` est absent)
    restent visibles.

-   **Annulation unique :** L'exécution d'une macro compte comme une seule
    action annulable.

## 2. Gérer les macros actives

Ouvrez **Gérer les macros et scripts** depuis le menu **Construire** pour :

-   **Activer ou désactiver des macros :** Cochez/décochez les macros
    intégrées ou personnalisées pour le menu **Construire**.

-   **Créer et modifier :** Cliquez sur **+** pour un modèle, sélectionnez
    une macro pour l'éditer ou cliquez sur **Enregistrer...**.

-   **Charger, enregistrer et partager :** Utilisez **Charger...**,
    **Enregistrer**, **Enregistrer sous...** et **Partager le lien**.

-   **Enregistrer l'outil / Enregistrer et exécuter :** Valide le script et
    l'ajoute aux macros actives.

La modification d'une macro intégrée crée toujours une copie personnalisée
dans **Chargées et personnalisées**.

## 3. Macro vs. Tutoriel

| Aspect         | Exécuter comme macro                 | Exécuter comme tutoriel                 |
| -------------- | ------------------------------------ | --------------------------------------- |
| Exécution      | Toutes les étapes en une fois        | Une section `##` à la fois              |
| Entrées        | Clic sur des objets existants        | Crée des entrées d'exemple              |
| Intermédiaires | Masqués automatiquement              | Affichés étape par étape                |
| Guidage        | Invite de sélection uniquement       | Carte flottante et surbrillance         |
| Annulation     | Une seule transaction                | Chaque action séparément                |

## 4. Pages suivantes

-   [Langage de macros](macro_language.html) — Syntaxe, entrées, variables,
    `find_or_create` et sorties.

-   [Fonctions de macros](macro_functions.html) — Liste complète des 20
    fonctions intégrées et de leurs arguments.
