# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `superbilliards.rom` (8,192 bytes, sha1 `05d7016f39e94bf9fc33d0e8482ff3038d6e01bd`):

    make comprueba    # the dump's sha256
    make              # tracing, listing, byte-for-byte reassembly and checks
    make test         # the tests (the game ones need an MSX1 BIOS with its BASIC)
    make imagenes     # the pictures on this site (needs PIL and the BIOS)
    make gif          # the GIFs (the same)
    make musica       # the MP3s (needs lameenc and the BIOS)
    make web          # the pages, with Jekyll
    python3 tools/basic.py    # the BASIC program, as text

`make verify` reassembles `src/superbilliards.asm` with pasmo and compares it with the ROM. `make sanity` checks what the reassembly cannot see: that no data is read as code and that not one byte is left unassigned. The BASIC program is in the listing line by line, each with its text.

## The figures

| | |
|---|---|
| bytes of machine code | 4,207 |
| bytes of data, named | 3,985 |
| of those, the BASIC program | 2,736 |
| bytes unidentified | 0 |
| instructions | 2,197 |
| instructions commented | 1,190 (54.2%) |
| routines and labels | 276 |

## The header

| | |
|---|---|
| 0x8000 | `AB` |
| 0x8002 | INIT: 0. There is nothing to start |
| 0x8004 | STATEMENT: 0x8010, the routine for the CALLs |
| 0x8008 | TEXT: 0x954A, the BASIC program |

An ordinary cartridge lives at 0x4000; the ones with BASIC, at 0x8000, because 0x4000 is taken by BASIC itself.

## The screen

SCREEN 1. The table is 30 tiles and takes 315 bytes compressed: how many times and which tile (`mesa`, 0x8A05).

![the table](imagenes/mesa.png)

*The empty table, drawn from the ROM. The tests compare it with the one the cartridge paints.*

![the tiles](imagenes/casillas.png)

*The 30 tiles.*

![the sprites](imagenes/sprites.png)

*The six sprites: the sight, the ball, the tip and the handle of the cue, and the hand pointing down and up.*

## Instructions inside instructions

Several times the program jumps **into the middle of an instruction**. At 0x9051 there is an `ld de,0406h` that loads nothing useful: its last two bytes are `ld b,4`. Whoever comes in at 0x9051 does the sum with two numbers, and whoever comes in one byte later, with four. The same at 0x829C, where a `dec de` is hidden in the second byte of a jump that never jumps.

## The memory

| address | what is there |
|---|---|
| 0xE800 | the command's parameters |
| 0xE820 | how many balls are moving |
| 0xE821, 0xE822 | whether it is the demo, and which controller is in use |
| 0xE825 | there is a trackball in port 2 |
| 0xE829, 0xE839 | the x and the y of each ball |
| 0xE849, 0xE851 | its speed |
| 0xE859 | how it is: 255 on the table, or the pocket |
| 0xE866, 0xE867 | the friction, and how long until it slows down |
| 0xE868 to 0xE872 | the three pairs of numbers for the sums |
| 0xE876 | the squares |
| 0xEA76 | the angles |
| 0xEC00, 0xEC80 | the balls' sprites, and the ones that go to the VDP |
| 0xED20 | how long each one has been seen for |

## The tools

- `tools/z80trace.py` follows the program from the entry points in `src/superbilliards.entries`; `tools/mkasm.py` writes the listing with the notes in `src/superbilliards.notes`.
- `tools/basic.py` turns the BASIC program into text, and `tools/programa.py` holds what each line does.
- `tools/cartucho_run.py` switches on an MSX: it runs the whole BIOS and BASIC on a Z80 written in Python, and they find the cartridge.
- `tools/fisica.py` does the same sums as `fisica`; `tools/pantallas.py` draws the table. Neither runs the cartridge; `tests/test_juego.py` compares them with it.
- `tools/partida.py` plays: it tries hundreds of shots in `tools/fisica.py` and makes the best one. `tools/escenas.py` records the GIFs.
