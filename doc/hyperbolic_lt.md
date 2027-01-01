---
title: Hiperbolinė geometrija
---

Ši programėlė modeliuoja **hiperbolinę geometriją** **Puankarė disko
modelyje** ($\mathbb{D} = \{z \in \mathbb{C} : |z| < 1\}$).

Puankarė diske galioja visa neutralioji geometrija (Euklido postulatai be
lygiagrečiųjų postulato), o lygiagrečiųjų postulatas negalioja: duotai tiesei
$L$ ir išoriniam taškui $P \notin L$ egzistuoja **be galo daug** skirtingų
tiesių per $P$, kurios niekada nekerta $L$.

## 1. Puankarė disko modelis

* **Taškai**: kiekvienas hiperbolinės erdvės taškas yra atviro vienetinio
  disko $|z| < 1$ viduje. Taškai ribiniame apskritime $|z| = 1$ yra
  begalybės taškai (idealūs ribiniai taškai $\partial \mathbb{D}$).

* **Tiesės (geodezinės)**: hiperbolinės tiesės yra Euklido apskritimų lankai,
  kertantys vienetinį apskritimą stačiu kampu ($90^\circ$), arba Euklido
  skersmenys, einantys per koordinačių pradžią.

* **Konforminiai kampai**: Puankarė diskas yra konforminis — kampas tarp
  dviejų hiperbolinių tiesių lygus Euklido kampui tarp jų liestinių vektorių
  sankirtos taške.

* **Trikampiai ir keturkampiai**: trikampio vidinių kampų suma yra **mažesnė
  nei** $\pi$ radianų ($180^\circ$). Sakerio keturkampio viršūnės kampai ir
  Lamberto keturkampio ketvirtasis kampas yra griežtai smailūs ($< 90^\circ$).

## 2. Hiperbolinis atstumas ir metrika

Taškams artėjant prie vienetinio disko ribos ($|z| \to 1$), hiperboliniai
atstumai eksponentiškai auga begalybės link. Taškams $u, v \in \mathbb{D}$:

$$d(u, v) = \operatorname{arcosh}\left(1 + \frac{2|u - v|^2}{(1 - |u|^2)(1 - |v|^2)}\right) = 2 \operatorname{artanh}\left|\frac{u - v}{1 - \bar{u}v}\right|$$

Taškui, esančiam Euklido spinduliu $r = |z|$ nuo koordinačių pradžios:

$$\rho = \ln\left(\frac{1+r}{1-r}\right) = 2\operatorname{artanh}(r) \iff r = \tanh(\rho / 2)$$

## 3. Hiperboliniai apskritimai

Hiperbolinis apskritimas, kurio spindulys $\rho$, o centras $P \in
\mathbb{D}$, yra įprastas Euklido apskritimas, esantis griežtai vienetinio
disko viduje. Jo Euklido centras pasislinkęs koordinačių pradžios link
tikrojo hiperbolinio centro $P$ atžvilgiu. Kai $p = |P|$ ir $t = \tanh(\rho
/ 2)$:

* **Euklido centras**:

  $$C_E = \frac{1 - t^2}{1 - p^2 t^2} P$$

* **Euklido spindulys**:

  $$R_E = \frac{(1 - p^2) t}{1 - p^2 t^2}$$

## 4. Konstrukcijos diske

* **Hiperbolinė liniuotė**: per bet kuriuos du skirtingus taškus $P, Q \in
  \mathbb{D}$ atlikite taško $P$ inversiją vienetiniame apskritime, kad
  gautumėte $P' = P / |P|^2$. Vienintelis Euklido apskritimas per $P, Q, P'$
  kerta vienetinį apskritimą statmenai (arba yra skersmuo, jei $P, Q, 0$
  yra vienoje tiesėje).

* **Hiperbolinis skriestuvas**: turint centrą $P$ ir tašką $Q$ arba skaitinį
  spindulį $\rho$, nubrėžiamas Euklido apskritimas naudojant aukščiau
  pateiktus $C_E$ ir $R_E$.

## 5. Izometrijos ir Mėbijaus transformacijos

Hiperboliniai postūmiai ir posūkiai yra disko automorfizmai (Mėbijaus
transformacijos):

$$z \mapsto e^{i\theta} \frac{z - a}{1 - \bar{a} z}, \quad |a| < 1, \; \theta \in \mathbb{R}$$

Naudokite **Mėbijaus postūmį**, kad sklandžiai temptumėte bet kurį tašką į
disko centrą išsaugodami visus hiperbolinius atstumus, apskritimus ir
konforminius kampus.

## 6. Papildoma literatūra

* [Vikipedija: Puankarė disko modelis](https://en.wikipedia.org/wiki/Poincar%C3%A9_disk_model)

* [Vikipedija: Konstrukcijos hiperbolinėje geometrijoje](https://en.wikipedia.org/wiki/Constructions_in_hyperbolic_geometry)

* [Vikipedija: Apskritimo inversija](https://en.wikipedia.org/wiki/Inversive_geometry#Circle_inversion)

* [NonEuclid interaktyvi Puankarė disko informacija](https://www.cs.unm.edu/~joel/NonEuclid/)
