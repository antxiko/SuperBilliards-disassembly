#!/usr/bin/env python3
"""La mesa y los sprites de Super Billiards dibujados desde la ROM: cada metodo repite lo que hace la rutina que nombra. Las
letras son las de la BIOS del MSX (variable MSX_BIOS). No se ejecuta el cartucho: tests/test_juego.py compara estas pantallas
con las que pinta el."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from vdp import imagen  # noqa: E402

REGS = bytes([0x00, 0xE2, 0x06, 0x80, 0x00, 0x36, 0x07, 0x01])          # SCREEN 1 con sprites de 16x16
OCULTO = 192
LETRAS = None


def letras():
    global LETRAS
    if LETRAS is None:
        from cartucho_run import bios
        b = bios()
        assert b, "hace falta la ROM de una BIOS de MSX1 (variable MSX_BIOS)"
        a = b[4] | b[5] << 8                                            # CGTABL
        LETRAS = b[a:a + 0x800]
    return LETRAS


class Pantalla:
    def __init__(self):                                                 # 0x867B
        self.v = v = bytearray(0x4000)
        v[0:0x800] = letras()
        for n, d in F.casillas()[0].items():
            v[8 * n:8 * n + 8] = d
        v[0x2000:0x2020] = b"\xF1" * 32
        v[0x2010:0x2016] = F.COLOR_CASILLA
        v[0x3800:0x3800 + len(F.SPRITES)] = F.SPRITES
        v[0x1800:0x1B00] = b" " * 768
        for k in range(32):
            v[0x1B00 + 4 * k] = 209

    def mesa(self):                                                     # 0x877A
        d = F.mesa()[0]
        self.v[0x1800:0x1800 + len(d)] = d

    def texto(self, c, f, s):
        self.v[0x1800 + 32 * f + c:0x1800 + 32 * f + c + len(s)] = s.encode("ascii")

    def bola(self, k, x, y, plano=None):                                # 0x864C: k = 0 la mira, 1 la blanca, 2 a 7 las bolas
        p = k if plano is None else plano
        self.v[0x1B00 + 4 * p:0x1B04 + 4 * p] = bytes([(0xB9 - y) & 255, (x - 5) & 255, 0 if k == 0 else 4, F.COLOR_SPRITE[k]])

    def bolas(self):                                                    # 0x873B
        for i, (x, y) in enumerate(F.BOLAS):
            if i:
                self.bola(i + 1, x, y)

    def marca(self, k):                                                 # 0x8532
        self.v[0x1B30:0x1B34] = F.MARCAS[k]

    def taco(self, fuerza=None):                                        # 0x8352
        for i, s in enumerate(F.TACO):
            self.v[0x1B24 + 4 * i:0x1B28 + 4 * i] = s
        if fuerza is not None:
            self.v[0x1B25] = 0x35 + fuerza // 4
            self.v[0x1B29] = 0x45 + fuerza // 4

    def imagen(self, escala=1):
        return imagen(bytes(self.v), REGS, escala)
