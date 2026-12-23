# Super Billiards - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Super Billiards** (HAL Laboratory, 1983) para MSX, un cartucho de 8 KB: un programa en BASIC con catorce órdenes nuevas en código máquina.

- **100 %** del binario explicado: 4.207 bytes de código y 3.985 de datos con nombre; ni un byte sin asignar.
- **54,2 %** de las instrucciones comentadas, 276 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- El programa entero, línea a línea y comentado: [EL PROGRAMA EN BASIC](docs/es/EL-PROGRAMA.md). Sus órdenes: [LAS ÓRDENES NUEVAS](docs/es/LAS-ORDENES.md). Las cuentas de las bolas: [LA FÍSICA](docs/es/LA-FISICA.md).
- El número que reinicia el ordenador, el premio que se queda a medias y otros hallazgos están en [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un Z80 escrito en Python.

La web: <https://antxiko.github.io/SuperBilliards-disassembly/es/>
(en inglés: <https://antxiko.github.io/SuperBilliards-disassembly/>).

## Rehacerlo

La imagen de la ROM no se distribuye. Pon la tuya en la raíz como `superbilliards.rom` (sha1 `05d7016f...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de HAL Laboratory y de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
