#!/usr/bin/env python3
"""Lo que se cuenta del juego, contra el cartucho ejecutado en tools/cartucho_run.py. Hace falta una BIOS de MSX1 con su
BASIC (32 KB)."""
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "tools"))
import basic  # noqa: E402
import formatos as F  # noqa: E402
from cartucho_run import Cartucho, bios  # noqa: E402
from fisica import Mesa, signo  # noqa: E402
from pantallas import Pantalla  # noqa: E402
from partida import Partida  # noqa: E402

if not bios():
    raise RuntimeError("hace falta la ROM de una BIOS de MSX1 con su BASIC: ponla en la variable MSX_BIOS")


class Arranque(unittest.TestCase):
    def test_la_mesa(self):
        """El BASIC del MSX encuentra el programa; dibujos, colores y sprites, iguales, y la mesa menos los letreros."""
        g = Cartucho()
        while g.mem[0xFD9F] != 0xC3:
            g.un_cuadro()
            self.assertLess(g.cuadro, 900)
        p = Pantalla()
        p.mesa()
        v = g.vdp.vram
        for a, b in ((0, 0x800), (0x2000, 0x2020), (0x3800, 0x38C0)):
            self.assertEqual(p.v[a:b], v[a:b])
        letreros = {(5, c) for c in range(7, 22)} | {(22, c) for c in range(32)} | {(23, c) for c in range(32)}
        otros = [(i // 32, i % 32) for i in range(768) if p.v[0x1800 + i] != v[0x1800 + i]]
        self.assertLessEqual(set(otros), letreros)
        self.assertEqual([p.v[0x1800 + i] for i in range(608) if (i // 32, i % 32) not in letreros],
                         [v[0x1800 + i] for i in range(608) if (i // 32, i % 32) not in letreros])


class Juego(unittest.TestCase):
    def test_un_tiro_igual_que_en_fisica(self):
        """Las siete bolas, cuadro a cuadro, en tres tiros: posicion, velocidad y donde caen."""
        g = Partida()
        m = g.mem
        g.al_menu()
        g.empieza()
        for _ in range(3):
            g.hasta(lambda: g.pone("Set target"))
            x, y, s, q = g.busca_tiro(150)
            g.apunta(x, y)
            g.fuerza(s)
            g.hasta_pc(0x81F3)
            a = Mesa.de_memoria(m)
            a.vx[0], a.vy[0] = signo(m[0xE849]), signo(m[0xE851])
            n = 0
            while True:
                g.hasta_pc(0x81FA)
                r, b = a.paso(), Mesa.de_memoria(m)
                n += 1
                self.assertEqual((a.x[:7], a.y[:7], a.vx[:7], a.vy[:7], a.estado), (b.x[:7], b.y[:7], b.vx[:7], b.vy[:7], b.estado))
                if not r:
                    break
                g.paso()
            self.assertGreater(n, 20)
            self.assertEqual(a.estado, q.estado)
            g.hasta(lambda: not g.pone("Shoot!"))

    def test_un_valor_grande_reinicia_el_ordenador(self):
        g = Partida()
        g.al_menu()
        g.pulsa_y_suelta("abajo")
        g.pulsa_y_suelta("espacio")
        g.hasta(lambda: g.pone("Set value_"))
        g.cuadros(20)
        for c in "99999":
            g.pulsa_y_suelta(c)
        g.pulsa("return")
        g.hasta_pc(0x0000, None, 200)

    def test_sin_rozamiento_no_se_paran(self):
        """Con Friction a 0, la blanca sola va y viene 3.000 cuadros a la misma velocidad; con 120, se para."""
        for roza, para in ((0, False), (120, True)):
            a = Mesa(roza)
            a.estado[1:] = [0] * 6
            a.x[0], a.y[0] = 180 << 7, 114 << 7
            self.assertEqual(a.tira(-120, 0, 3000) is not None, para)
            self.assertEqual(abs(a.vx[0]), 0 if para else 120)


if __name__ == "__main__":
    unittest.main()
