# Under the hood

| | |
|---|---|
| Bytes explained | 16,384, 100% |
| Code | 11,622 bytes |
| Data | 4,762 bytes |
| Instructions | 5,936 |
| Commented | 2,393, 40.3% |
| Routines and labels | 599 |
| sha1 of the dump | `0e5062bb18b4a6fb93a89318772928874dd4d6ea` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 346 are written by hand, besides the names of the routines; the rest say which variable, which data or which routine each thing is. Names and comments in the listing are in Spanish.

## Three dimensions without multiplying

The MSX processor cannot multiply or divide, and here it has to be done all the time. So the game brings its own: multiplying, dividing, with and without sign, and a **square root** that tries a number, compares it with the result of dividing by it, and keeps the average (`raiz_cuadrada`, 0xA182).

A full turn is split into **256 degrees**, so that it fits in one byte. The cartridge holds only a quarter turn of the sine; the other three are made on starting, backwards and with the sign changed (`monta_las_tablas_de_senos`, 0xBD52).

## Where the enemy is

Each ship has its place in a cube 65,536 dots across. From the difference between yours and theirs come two angles and the distance (`direccion_y_distancia`, 0xA052), and from that everything else: where it is seen, which picture to use, which side it shows you, which of your shields is exposed, and the dot on the radar.

## How it thinks

On every turn the enemy takes a look (`decide`, 0x9EBD). **If you are face to face and at middle distance**, it changes speed and stays there, which is where it can fire from. If not, it manoeuvres: sometimes it comes for you, and sometimes it looks for a point beside you, ahead or behind.

## The stars

There are 63 distant ones, which only move when you turn, and eight near ones, which go past according to your speed. To make them come out from the centre there are **two tables with the sine and cosine of every point of the window**: 6 KB worked out on starting (`prepara_las_tablas_de_la_ventana`, 0xAE3B). That is why it takes so long to begin.

## The interrupt keeps everything

It does not even go back to the BIOS (`interrupcion`, 0xA43F): it runs the clock, reads the keyboard, plays the sound and sends the sprites. In a different order each frame, so that when there are more than four on a line they flicker instead of disappearing.

## What has been checked

- The scenes were set up by putting the enemy in its place, or the ship without shields, and then letting the game run on our emulator. The nose was kept pointing at it.
- The controls on the second joystick we have read, not tried.
- We have not played a whole mission.
- It has not been tried on a real MSX.
