# Starship Simulator - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Starship Simulator** (ASCII, 1984) para MSX, un cartucho de 16 KB.

- **100 %** del binario explicado: 11.622 bytes de código y 4.762 de datos con nombre; ni un byte sin asignar.
- **40,3 %** de las instrucciones comentadas, 599 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Cómo se calculan tres dimensiones sin saber multiplicar: [POR DENTRO](docs/es/POR-DENTRO.md).
- Las armas, las averías y cómo se puntúa: [LA BATALLA](docs/es/LA-BATALLA.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/StarshipSimulator-disassembly/es/>
(en inglés: <https://antxiko.github.io/StarshipSimulator-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `starshipsim.rom` (sha1 `0e5062bb...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
