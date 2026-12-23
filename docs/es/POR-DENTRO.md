# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `superbilliards.rom` (8.192 bytes, sha1 `05d7016f39e94bf9fc33d0e8482ff3038d6e01bd`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listado, reensamblado byte a byte y comprobaciones
    make test         # las pruebas (las del juego necesitan una BIOS de MSX1 con su BASIC)
    make imagenes     # las imágenes de la web (necesita PIL y la BIOS)
    make gif          # los GIF (lo mismo)
    make musica       # los MP3 (necesita lameenc y la BIOS)
    make web          # las páginas, con Jekyll
    python3 tools/basic.py    # el programa en BASIC, en texto

`make verify` reensambla `src/superbilliards.asm` con pasmo y lo compara con la ROM. `make sanity` comprueba lo que el reensamblado no ve: que ningún dato se lee como código y que no queda un byte sin asignar. El programa en BASIC está en el listado línea a línea, cada una con su texto.

## Las cifras

| | |
|---|---|
| bytes de código máquina | 4.207 |
| bytes de datos, con nombre | 3.985 |
| de ellos, el programa en BASIC | 2.736 |
| bytes sin identificar | 0 |
| instrucciones | 2.197 |
| instrucciones comentadas | 1.190 (54,2 %) |
| rutinas y etiquetas | 276 |

## La cabecera

| | |
|---|---|
| 0x8000 | `AB` |
| 0x8002 | INIT: 0. No hay nada que arrancar |
| 0x8004 | STATEMENT: 0x8010, la rutina de los CALL |
| 0x8008 | TEXT: 0x954A, el programa en BASIC |

Un cartucho normal vive en 0x4000; los que llevan BASIC, en 0x8000, porque 0x4000 lo ocupa el propio BASIC.

## La pantalla

SCREEN 1. La mesa son 30 casillas y ocupa 315 bytes comprimidos: cuántas veces y qué casilla (`mesa`, 0x8A05).

![la mesa](../imagenes/mesa.png)

*La mesa vacía, dibujada desde la ROM. Los tests la comparan con la que pinta el cartucho.*

![las casillas](../imagenes/casillas.png)

*Las 30 casillas.*

![los sprites](../imagenes/sprites.png)

*Los seis sprites: la mira, la bola, la punta y el mango del taco, y la mano hacia abajo y hacia arriba.*

## Instrucciones dentro de instrucciones

El programa salta varias veces **al medio de una instrucción**. En 0x9051 hay un `ld de,0406h` que no carga nada útil: sus dos últimos bytes son `ld b,4`. Quien entra por 0x9051 hace la cuenta con dos números, y quien entra un byte después, con cuatro. Lo mismo en 0x829C, donde un `dec de` va escondido en el segundo byte de un salto que nunca salta.

## La memoria

| dirección | qué hay |
|---|---|
| 0xE800 | los parámetros de la orden |
| 0xE820 | cuántas bolas se mueven |
| 0xE821, 0xE822 | es la demostración, y con qué mando se juega |
| 0xE825 | hay un trackball en el puerto 2 |
| 0xE829, 0xE839 | la x y la y de cada bola |
| 0xE849, 0xE851 | su velocidad |
| 0xE859 | cómo está: 255 en la mesa, o la tronera |
| 0xE866, 0xE867 | el rozamiento, y cuánto falta para frenar |
| 0xE868 a 0xE872 | las tres parejas de números de las cuentas |
| 0xE876 | los cuadrados |
| 0xEA76 | los ángulos |
| 0xEC00, 0xEC80 | los sprites de las bolas, y los que van al VDP |
| 0xED20 | lo que lleva viéndose cada una |

## Las herramientas

- `tools/z80trace.py` sigue el programa desde las entradas de `src/superbilliards.entries`; `tools/mkasm.py` escribe el listado con las notas de `src/superbilliards.notes`.
- `tools/basic.py` pasa el programa en BASIC a texto, y `tools/programa.py` tiene lo que hace cada línea.
- `tools/cartucho_run.py` enciende un MSX: ejecuta la BIOS y el BASIC enteros en un Z80 escrito en Python, y ellos encuentran el cartucho.
- `tools/fisica.py` hace las mismas cuentas que `fisica`; `tools/pantallas.py` dibuja la mesa. Ninguna ejecuta el cartucho; `tests/test_juego.py` las compara con él.
- `tools/partida.py` juega: prueba cientos de tiros en `tools/fisica.py` y hace el mejor. `tools/escenas.py` graba los GIF.
