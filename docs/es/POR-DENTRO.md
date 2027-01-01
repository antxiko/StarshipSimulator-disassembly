# Por dentro

| | |
|---|---|
| Bytes explicados | 16.384, el 100 % |
| Código | 11.622 bytes |
| Datos | 4.762 bytes |
| Instrucciones | 5.936 |
| Comentadas | 2.393, el 40,3 % |
| Rutinas y etiquetas | 599 |
| sha1 del volcado | `0e5062bb18b4a6fb93a89318772928874dd4d6ea` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 346 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato o qué rutina es cada cosa.

## Tres dimensiones sin multiplicar

El procesador del MSX no sabe multiplicar ni dividir, y aquí hay que hacerlo sin parar. Así que el juego lleva las suyas: multiplicar, dividir, con signo y sin él, y una **raíz cuadrada** que prueba un número, lo compara con lo que sale de dividir y se queda con la media (`raiz_cuadrada`, 0xA182).

Una vuelta se parte en **256 grados**, para que quepa en un byte. Del seno solo hay un cuarto de vuelta en el cartucho; los otros tres se sacan al empezar, del revés y con el signo cambiado (`monta_las_tablas_de_senos`, 0xBD52).

## Dónde está el enemigo

Cada nave tiene su sitio en un cubo de 65.536 puntos de lado. Con la diferencia entre la tuya y la suya se sacan dos ángulos y la distancia (`direccion_y_distancia`, 0xA052), y con eso todo lo demás: dónde se ve, qué dibujo toca, qué lado te enseña, qué escudo tuyo está expuesto y el punto del radar.

## Cómo piensa

En cada vuelta, el enemigo mira (`decide`, 0x9EBD). **Si estáis cara a cara y a media distancia**, cambia de velocidad y aguanta ahí, que es desde donde puede disparar. Si no, maniobra: a veces va a por ti y a veces busca un punto a tu lado, delante o detrás.

## Las estrellas

Hay 63 lejanas, que solo se mueven cuando giras, y ocho cercanas, que pasan a tu lado según corras. Para que salgan del centro hacia fuera hay **dos tablas con el seno y el coseno de cada punto de la ventana**: 6 KB que se calculan al empezar (`prepara_las_tablas_de_la_ventana`, 0xAE3B). Por eso tarda tanto en arrancar.

## La interrupción se queda con todo

Ni siquiera vuelve a la BIOS (`interrupcion`, 0xA43F): lleva el reloj, lee el teclado, toca el sonido y manda los sprites. Cada cuadro en un orden distinto, para que cuando hay más de cuatro en una línea parpadeen en vez de desaparecer.

## Qué se ha comprobado

- Las escenas se han montado poniendo al enemigo en su sitio, o la nave sin escudo, y dejando luego correr el juego en nuestro emulador. El morro se ha mantenido apuntándole.
- Los mandos de la segunda palanca los hemos leído, no probado.
- No hemos jugado una misión entera.
- No está probado en un MSX de verdad.
