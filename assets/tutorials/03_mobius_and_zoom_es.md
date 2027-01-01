# 3. Transformaciones, desplazamiento y zoom

:::hyperbolic
Compara las traslaciones hiperbólicas de Möbius (isometrías que conservan
longitudes y ángulos) con el desplazamiento y el zoom euclidianos.
:::
:::euclidean
Explora el desplazamiento y el zoom en el plano euclidiano y compara medidas de
ángulos entre geometrías.
:::
:::spherical
Compara las rotaciones 3D de la esfera (isometrías que conservan longitudes y
ángulos) con el zoom sobre la esfera unitaria.
:::

## 1. Un triángulo

Comenzamos con un triángulo `ABC` formado por tres segmentos geodésicos. Haz
clic en Continuar.

> reset
> setup: point(name="A", x=0.0, y=0.0), point(name="B", x=0.55, y=0.0), point(name="C", x=0.25, y=0.45), line(name="AB", p1="A", p2="B", style="segment"), line(name="BC", p1="B", p2="C", style="segment"), line(name="CA", p1="C", p2="A", style="segment")
> ok

## 2. Medir un ángulo interior

Selecciona la herramienta **Ángulo** y haz clic en `A`, luego en `B` y luego en
`C` para medir el ángulo `ABC`. Observa que el mismo triángulo da **distintas
medidas de ángulo** en cada geometría: mayor en la esférica, intermedia en la
euclidiana y menor en la hiperbólica.

> tool = measureAngle
> add = angle(p1="A", vertex="B", p2="C")

## 3. Centrar el vértice B con Mover Möbius

Cambia a **Mover Möbius** y arrastra `B` hacia el centro del disco. Observa que
la medida del ángulo **no** cambia al aplicar una transformación de Möbius:
solo cambia la apariencia del triángulo en el disco de Poincaré, porque las
transformaciones de Möbius son isometrías hiperbólicas.

> tool = moveDisk
> move_disk(target="B", tol=0.2)

## 4. Acercar con Desplazar y Zoom

:::hyperbolic
Cambia a **Desplazar y Zoom** y acerca al menos hasta `2.0x`. De cerca, las
regiones hiperbólicas pequeñas parecen casi euclidianas, mientras que a mayor
escala (alejado), los lados del triángulo se ven notablemente curvos.
:::
:::euclidean
Cambia a **Desplazar y Zoom** y acerca al menos hasta `2.0x`. En la geometría
euclidiana, las líneas rectas permanecen rectas en todos los niveles de zoom.
:::
:::spherical
Cambia a **Rotar 3D y Zoom** y acerca al menos hasta `2.0x`. De cerca, las
regiones esféricas pequeñas parecen casi planas, mientras que al alejar o rotar
los arcos de círculo máximo se curvan hacia afuera. Rotar la esfera conserva
todas las distancias y ángulos.
:::

> tool = panZoom
> zoom >= 2.0

## 5. Restablecer la vista

Abre el menú **Navegar** en la barra de herramientas y elige **Restablecer
vista** (o pulsa **Inicio**) para volver al zoom y centro predeterminados.

> reset_view

## 6. Tutorial completado

:::hyperbolic
Has comparado las traslaciones de Möbius (isometrías hiperbólicas que conservan
ángulos y longitudes mientras cambian la apariencia en pantalla) con el
desplazamiento y zoom euclidianos. Haz clic en **Finalizar** para completar el
tutorial.
:::
:::euclidean
Has explorado el desplazamiento, el zoom y la medición de ángulos en el plano
euclidiano. Prueba a cambiar de geometría en **Menú -> Geometría** para
comparar el mismo triángulo. Haz clic en **Finalizar** para completar el
tutorial.
:::
:::spherical
Has explorado la rotación 3D, el zoom y la medición de ángulos en la esfera
unitaria. Al igual que Mover Möbius en geometría hiperbólica, rotar la esfera
conserva todas las longitudes y ángulos. Haz clic en **Finalizar** para
completar el tutorial.
:::

> ok
