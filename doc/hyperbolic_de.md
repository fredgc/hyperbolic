---
title: Hyperbolische Geometrie
---

Diese Anwendung modelliert **hyperbolische Geometrie** im
**Poincaré-Scheibenmodell** ($\mathbb{D} = \{z \in \mathbb{C} : |z| < 1\}$).

In der Poincaré-Scheibe gilt die gesamte neutrale Geometrie (Euklids Postulate
ohne das Parallelenpostulat), während das Parallelenpostulat verletzt ist: Zu
einer Geraden $L$ und einem äußeren Punkt $P \notin L$ gibt es **unendlich
viele** verschiedene Geraden durch $P$, die $L$ niemals schneiden.

## 1. Das Poincaré-Scheibenmodell

* **Punkte**: Jeder Punkt im hyperbolischen Raum liegt im Inneren der offenen
  Einheitsscheibe $|z| < 1$. Punkte auf dem Randkreis $|z| = 1$ sind
  unendlich ferne Punkte (ideale Randpunkte $\partial \mathbb{D}$).

* **Geraden (Geodäten)**: Hyperbolische Geraden sind euklidische Kreisbögen,
  die den Einheitskreis im rechten Winkel ($90^\circ$) schneiden, oder
  euklidische Durchmesser durch den Ursprung.

* **Konforme Winkel**: Die Poincaré-Scheibe ist konform — der Winkel zwischen
  zwei hyperbolischen Geraden entspricht dem euklidischen Winkel zwischen ihren
  Tangentenvektoren im Schnittpunkt.

* **Dreiecke & Vierecke**: Die Innenwinkel eines Dreiecks summieren sich auf
  **weniger als** $\pi$ Radiant ($180^\circ$). Die Gipfelwinkel eines
  Saccheri-Vierecks und der vierte Winkel eines Lambert-Vierecks sind echt
  spitz ($< 90^\circ$).

## 2. Hyperbolischer Abstand & Metrik

Nähern sich Punkte dem Rand der Einheitsscheibe ($|z| \to 1$), wachsen
hyperbolische Abstände exponentiell gegen unendlich. Für $u, v \in \mathbb{D}$:

$$d(u, v) = \operatorname{arcosh}\left(1 + \frac{2|u - v|^2}{(1 - |u|^2)(1 - |v|^2)}\right) = 2 \operatorname{artanh}\left|\frac{u - v}{1 - \bar{u}v}\right|$$

Für einen Punkt im euklidischen Radius $r = |z|$ vom Ursprung:

$$\rho = \ln\left(\frac{1+r}{1-r}\right) = 2\operatorname{artanh}(r) \iff r = \tanh(\rho / 2)$$

## 3. Hyperbolische Kreise

Ein hyperbolischer Kreis mit Radius $\rho$ um $P \in \mathbb{D}$ ist ein
gewöhnlicher euklidischer Kreis, der vollständig innerhalb der Einheitsscheibe
liegt. Sein euklidischer Mittelpunkt ist gegenüber dem echten hyperbolischen
Mittelpunkt $P$ zum Ursprung hin verschoben. Mit $p = |P|$ und
$t = \tanh(\rho / 2)$:

* **Euklidischer Mittelpunkt**:

  $$C_E = \frac{1 - t^2}{1 - p^2 t^2} P$$

* **Euklidischer Radius**:

  $$R_E = \frac{(1 - p^2) t}{1 - p^2 t^2}$$

## 4. Konstruktionen in der Scheibe

* **Hyperbolisches Lineal**: Invertiere für zwei verschiedene Punkte
  $P, Q \in \mathbb{D}$ den Punkt $P$ am Einheitskreis: $P' = P / |P|^2$. Der
  eindeutige euklidische Kreis durch $P, Q, P'$ schneidet den Einheitskreis
  orthogonal (oder ist ein Durchmesser, falls $P, Q, 0$ kollinear sind).

* **Hyperbolischer Zirkel**: Zeichne für den Mittelpunkt $P$ und entweder einen
  Punkt $Q$ oder einen numerischen Radius $\rho$ den euklidischen Kreis mit
  $C_E$ und $R_E$ von oben.

## 5. Isometrien & Möbius-Transformationen

Hyperbolische Verschiebungen und Drehungen sind Automorphismen der
Einheitsscheibe (Möbius-Transformationen):

$$z \mapsto e^{i\theta} \frac{z - a}{1 - \bar{a} z}, \quad |a| < 1, \; \theta \in \mathbb{R}$$

Verwende **Möbius-Bewegung**, um einen beliebigen Punkt flüssig ins Zentrum
der Scheibe zu ziehen, wobei alle hyperbolischen Abstände, Kreise und konformen
Winkel erhalten bleiben.

## 6. Weiterführende Links

* [Wikipedia: Poincaré-Scheibenmodell](https://de.wikipedia.org/wiki/Poincar%C3%A9-Scheibenmodell)

* [Wikipedia: Hyperbolische Geometrie](https://de.wikipedia.org/wiki/Hyperbolische_Geometrie)

* [Wikipedia: Kreisspiegelung](https://de.wikipedia.org/wiki/Kreisspiegelung)

* [NonEuclid Interactive Poincaré Disk Info](https://www.cs.unm.edu/~joel/NonEuclid/)
