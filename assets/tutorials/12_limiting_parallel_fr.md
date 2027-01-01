# 12. Parallèles (Cinquième postulat d'Euclide)

Explorez le postulat des parallèles d'Euclide dans les trois géométries en
abaissant une perpendiculaire à une droite `L`, en élevant une seconde
perpendiculaire `L2` passant par `P`, et en inclinant une droite `PQ` passant
par `P`.

## 1. Droite L et point extérieur P

Nous commençons avec la droite `L` (passant par `A` et `B`), un point
extérieur `P`, et un point de contrôle `Q`. Cliquez sur Continuer.

> reset
> setup: point(name="A", x=-0.4, y=-0.2), point(name="B", x=0.4, y=-0.2), line(name="L", p1="A", p2="B"), point(name="P", x=0.0, y=0.35), point(name="Q", x=0.45, y=0.15)
> ok

## 2. Abaisser une perpendiculaire de P à L

Sélectionnez l'outil **Perpendiculaire** et construisez la droite `L1`
passant par `P` et perpendiculaire à `L`.

> tool = perpendicular
> construct = perpendicular(line="L", point="P")

## 3. Élever une perpendiculaire à L1 en P

Toujours avec l'outil **Perpendiculaire**, construisez la droite `L2`
perpendiculaire à `L1` en `P`. Comparez la position de `L2` par rapport à
`L` :

- En géométrie **euclidienne**, `L2` est l'unique droite passant par `P`
  parallèle à `L`.

- En géométrie **hyperbolique**, `L2` ne coupe pas `L` (elle est
  ultraparallèle à `L`).

- En géométrie **sphérique**, `L2` coupe tout de même `L` en deux points
  antipodaux (dézoomez ou faites tourner la sphère pour les voir).

> tool = perpendicular
> construct = perpendicular(line="L1", point="P")
> output

## 4. Tracer une droite inclinée passant par P

Sélectionnez l'outil **Droite** et tracez la droite `PQ` passant par `P` et
`Q`.

> tool = line
> add = line(p1="P", p2="Q")
> output

## 5. Incliner PQ en déplaçant Q

Passez à l'outil **Sélectionner** et faites glisser `Q` vers `(0.45, 0.3)`
(plus près de `L2`) pour modifier l'angle entre `PQ` et `L2`. Observez si
`PQ` coupe `L` :

- En géométrie **euclidienne**, `PQ` coupe `L` pour tout angle sauf
  lorsqu'elle coïncide exactement avec `L2`.

- En géométrie **hyperbolique**, `PQ` cesse de couper `L` sur toute une plage
  d'angles autour de `L2` : une infinité de droites passant par `P` évitent
  `L`.

- En géométrie **sphérique**, tout grand cercle passant par `P` coupe `L`,
  donc aucune parallèle n'existe.

> tool = select
> drag = Q(x=0.45, y=0.3, tol=0.15)

## 6. Tutoriel terminé

Le nombre de droites passant par `P` parallèles à `L` distingue les trois
géométries :

- **Euclidienne :** Exactement **une** parallèle (`L2`).

- **Hyperbolique :** **Une infinité** de parallèles dans un secteur autour de
  `L2` (délimité par les deux parallèles asymptotes).

- **Sphérique :** **Zéro** parallèle : toute paire de grands cercles
  distincts se coupe.

> ok
