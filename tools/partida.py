#!/usr/bin/env python3
"""Un jugador para grabar partidas de verdad con las teclas. Las direcciones, del listado:

  0x83C6   la mira: el boton la deja donde este; se mueve un punto por cuadro, tras una espera de 30
  0x839A   la fuerza: C va de 19 a 127 de cuatro en cuatro y vuelve; el boton la deja en la que este
  0x81F3   el tiro: un paso de la fisica por cuadro
Para elegir el tiro prueba muchos en tools/fisica.py, que hace las mismas cuentas que el cartucho.
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cartucho_run import Cartucho  # noqa: E402
import formatos as F  # noqa: E402
from fisica import MESA, Mesa, signo  # noqa: E402


class Partida(Cartucho):
    def __init__(self, bola=False, cada=None):
        super().__init__(bola=bola)
        self.cada = cada
        self.az = random.Random(1983)

    def un_cuadro(self):
        super().un_cuadro()
        if self.cada:
            self.cada(self)

    def hasta(self, cond, tope=20000):
        while not cond():
            self.un_cuadro()
            tope -= 1
            assert tope, "no llega: pc %04X" % self.pc

    def hasta_pc(self, pc, cond=None, tope=20000):
        """Hasta que el programa pasa por esa direccion; se queda ahi, a mitad de cuadro."""
        n = self.cuadro
        while True:
            if self.pc == pc and (cond is None or cond()):
                return
            if self.ciclos >= 59736:
                self.ciclos -= 59736
                self.cuadro += 1
                self.pend = True
                if self.cada:
                    self.cada(self)
                self.psg_escr = []
            if self.pend and self.puede():
                self.pend = False
                self.interrumpe()
            self.paso()
            assert self.cuadro - n < tope, "no pasa por %04X: pc %04X" % (pc, self.pc)

    def pantalla(self):
        """Las 24 filas, en letras."""
        v = self.vdp.vram[0x1800:0x1B00]
        return ["".join(chr(c) if 32 <= c < 127 else " " for c in v[32 * f:32 * f + 32]) for f in range(24)]

    def pone(self, texto):
        return any(texto in f for f in self.pantalla())

    def pulsa_y_suelta(self, *t):
        """Una pulsacion que el BASIC tenga tiempo de ver."""
        self.pulsa(*t)
        self.cuadros(14)
        self.pulsa()
        self.cuadros(14)

    def al_menu(self):
        self.hasta(lambda: self.pone("[trigger]"))
        self.hasta_pc(0x81F3)
        self.pulsa("espacio")
        self.hasta(lambda: self.pone("PLAY GAME"))
        self.pulsa()
        self.hasta(lambda: self.pone(">"))
        self.cuadros(30)

    def cambia(self, opcion, valor):
        """En el menu: baja a esa opcion (2 a 6), pulsa y escribe el valor."""
        for _ in range(opcion - 1):
            self.pulsa_y_suelta("abajo")
        self.pulsa_y_suelta("espacio")
        self.hasta(lambda: self.pone("Set value_"))
        self.cuadros(20)
        for c in str(valor):
            self.pulsa_y_suelta(c)
        self.pulsa_y_suelta("return")
        self.hasta(lambda: self.pone("PLAY GAME") and self.pone(">"))
        self.cuadros(20)

    def empieza(self, jugadores=1):
        """Desde el menu, con el cursor en PLAY GAME."""
        self.pulsa_y_suelta("espacio")
        self.cuadros(10)
        if jugadores == 2:
            self.pulsa_y_suelta("der")
            self.cuadros(20)
        self.pulsa("espacio")
        self.cuadros(10)
        self.pulsa()

    def apunta(self, x, y):
        """Lleva la mira a x, y y pulsa."""
        m = self.mem
        self.hasta_pc(0x83C6)
        while True:
            ax, ay = m[0xE868] | m[0xE869] << 8, m[0xE86A] | m[0xE86B] << 8
            t = (("der",) if ax < x else ("izq",) if ax > x else ()) + (("arriba",) if ay < y else ("abajo",) if ay > y else ())
            if not t:
                break
            self.pulsa(*t)
            self.paso()
            self.hasta_pc(0x83C6)
        self.pulsa("espacio")
        self.hasta_pc(0x82D9)
        self.pulsa()

    def fuerza(self, s):
        self.hasta_pc(0x839A)                                          # la primera vez tiene que ver el boton suelto
        self.paso()
        self.hasta_pc(0x839A, lambda: self.c == s)
        self.pulsa("espacio")
        self.hasta_pc(0x83A1)
        self.pulsa()

    def busca_tiro(self, intentos=400, colada=False):
        """(x, y, fuerza, como queda) del mejor tiro que encuentra. colada: el que meta la blanca y alguna mas."""
        m = Mesa.de_memoria(self.mem)
        bx, by = m.punto(0)
        vivas = [i for i in range(1, 7) if m.estado[i] == MESA]
        mejor = None
        for _ in range(intentos):
            i = self.az.choice(vivas)
            px, py = m.punto(i)
            x, y = px + self.az.randint(-11, 11), py + self.az.randint(-11, 11)
            if not (23 <= x <= 232 and 55 <= y <= 176) or (x, y) == (bx, by):
                continue
            s = self.az.choice(range(63, 128, 4))
            z = math.hypot(x - bx, y - by)
            s2 = m.copia()
            n = s2.tira(int((x - bx) / z * s), int((y - by) / z * s))
            if n is None:
                continue
            caen = [k for k in vivas if s2.estado[k] != MESA]
            blanca = s2.estado[0] != MESA
            if colada:
                nota = (10 if blanca else 0) + len(caen) - n / 1000
            else:
                nota = -50 if blanca else len(caen) * sum(caen) - n / 1000
            if mejor is None or nota > mejor[0]:
                mejor = (nota, x, y, s, s2)
        return mejor[1:]

    def tira(self, x, y, s):
        """Apunta, elige la fuerza y espera a que se paren."""
        self.apunta(x, y)
        self.fuerza(s)
        self.hasta_pc(0x81F3)
        self.hasta_pc(0x8228)
