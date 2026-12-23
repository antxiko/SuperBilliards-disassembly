#!/usr/bin/env python3
"""La fisica de Super Billiards en Python: la rutina de 0x8B71 y las que llama, con las mismas tablas, los mismos enteros y
los mismos redondeos. No ejecuta el cartucho; tests/test_juego.py compara un tiro entero de aqui con el del cartucho,
cuadro a cuadro."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

MESA = 0xFF


def _angulos():
    a, r = 0x92E9, []
    while F.B(a)[0] != 0xFF:
        v, n = F.B(a, 2)
        r += [v] * n
        a += 2
    return r


ANG = _angulos()                             # 0x92E9: 256 arcotangentes, de 0 a 32
SENO = list(F.B(0x932C, 65))                 # un cuarto de vuelta
PICOS = {0: [(232, 67), (232, 164)], 10: [(23, 67), (23, 164)], 20: [(35, 176), (119, 176), (136, 176), (220, 176)],
         38: [(35, 55), (119, 55), (136, 55), (220, 55)]}


def signo(v):
    v &= 0xFF
    return v - 256 if v > 127 else v


def seno(a):
    """0x925B."""
    n = a & 0x7F
    if n >= 0x40:
        n = 0x80 - n
    return -SENO[n] if a & 0x80 else SENO[n]


def coseno(a):
    return seno(a + 0x40)


def angulo(x, y):
    """0x9123."""
    b = (2 if x < 0 else 0) | (1 if y < 0 else 0)
    x, y = abs(x), abs(y)
    cambia = x >= y
    p, g = (y, x) if cambia else (x, y)
    if g > 255:
        p, g = p >> 1, g >> 1
    if g == p and g:
        a = 32
    else:
        c, r = 0, p
        if g:
            for _ in range(8):
                r *= 2
                c <<= 1
                if r > 255 or r >= g:
                    r = (r - g) & 0xFF
                    c |= 1
        a = ANG[c & 0xFF]
        if not cambia:
            a = 64 - a
    return (a, -a, 128 - a, a + 128)[b] & 0xFF


def por(a, e):
    """0x9224: A por DE, entre 256; DE puede ser negativo."""
    a, de, h, cy = a & 0xFF, e & 0xFFFF, 0, 0
    for _ in range(8):
        cy2, a = a & 1, a >> 1 | cy << 7
        cy = 0
        if cy2:
            h += de
            cy, h = h >> 16, h & 0xFFFF
        h, cy = h >> 1 | cy << 15, h & 1
    return h


def raiz(v):
    """0x90EC: busca en la tabla de cuadrados."""
    d, a = 128, 128
    while True:
        a, cy = a >> 1, 0
        r = d * d - v
        if r == 0:
            return d
        if r < 0:
            if a == 0:
                return d
            d += a
        else:
            if a == 0:
                return d - 1
            d -= a


class Mesa:
    """Siete bolas: la 0 es la blanca. Posiciones en 128 partes de punto; velocidades, un byte con signo."""
    def __init__(self, rozamiento=120):
        self.x = [F.W(0x8820 + 2 * i) for i in range(8)]
        self.y = [F.W(0x8830 + 2 * i) for i in range(8)]
        self.vx, self.vy = [0] * 8, [0] * 8
        self.estado = [MESA] * 7
        self.roza, self.cuenta = rozamiento, (129 - rozamiento) & 0xFF
        self.ruidos = []

    @classmethod
    def de_memoria(cls, m):
        s = cls(m[0xE866])
        s.x = [m[0xE829 + 2 * i] | m[0xE82A + 2 * i] << 8 for i in range(8)]
        s.y = [m[0xE839 + 2 * i] | m[0xE83A + 2 * i] << 8 for i in range(8)]
        s.vx = [signo(v) for v in m[0xE849:0xE851]]
        s.vy = [signo(v) for v in m[0xE851:0xE859]]
        s.estado = list(m[0xE859:0xE860])
        s.cuenta = m[0xE867]
        return s

    def copia(self):
        s = Mesa.__new__(Mesa)
        s.x, s.y, s.vx, s.vy, s.estado = self.x[:], self.y[:], self.vx[:], self.vy[:], self.estado[:]
        s.roza, s.cuenta, s.ruidos = self.roza, self.cuenta, []
        return s

    def punto(self, i):
        return self.x[i] >> 7, self.y[i] >> 7

    def rebote(self, j, i, pj, pi):
        """0x8C63: la bola j y la i. True si han chocado."""
        n = angulo(pj[0] - pi[0], pj[1] - pi[1])
        dx, dy = self.vx[j] - self.vx[i], self.vy[j] - self.vy[i]
        v = angulo(dx, dy)
        if (v - n - 0x40) & 0xFF >= 0x80:
            return False
        s = dx * dx + dy * dy
        m = 255 if s > 0xFFFF or abs(dx) > 255 or abs(dy) > 255 else raiz(s)
        p = por(m, abs(coseno(n - v)))
        ix, iy = por(p, coseno(n + 0x80)), por(p, seno(n + 0x80))
        self.vx[i], self.vy[i] = signo(self.vx[i] + ix), signo(self.vy[i] + iy)
        self.vx[j], self.vy[j] = signo(self.vx[j] - ix), signo(self.vy[j] - iy)
        if self.vx[i] or self.vy[i] or self.vx[j] or self.vy[j]:
            self.ruidos.append("banda" if j == 7 else "bolas")
        return True

    def picos(self, i, cual):
        """0x8E6A: los picos de la tronera, como espejos."""
        bx, by = self.punto(i)
        for x, y in PICOS[cual]:
            dx, dy = abs(bx - x), abs(by - y)
            if dx < 6 and dy < 6 and dx * dx + dy * dy < 26:
                self.vx[7], self.vy[7] = signo(-self.vx[i]) >> 1, signo(-self.vy[i]) >> 1
                self.rebote(7, i, (2 * x - bx, 2 * y - by), (bx, by))

    def cae(self, i, x, y):
        self.estado[i] = (1 if x <= 75 else 2 if x <= 179 else 3) + (0 if y >= 0x73 else 3)
        self.x[i] = self.y[i] = self.vx[i] = self.vy[i] = 0
        self.ruidos.append("tronera" if i else "colada")

    def bandas(self, i):
        """0x8CFB."""
        x, y = self.punto(i)
        for lado, fuera, dentro, cual in ((x >= 226, x >= 232, 1, 0), (x < 29, x < 23, -1, 10)):
            if lado:
                if 67 <= y < 164:
                    if (self.vx[i] >= 0) == (dentro > 0):
                        self.vx[i] = signo(-self.vx[i])
                        if self.vx[i]:
                            self.ruidos.append("banda")
                elif fuera:
                    return self.cae(i, x, y)
                else:
                    self.picos(i, cual)
        for lado, fuera, dentro, cual in ((y >= 170, y >= 176, 1, 20), (y < 61, y < 55, -1, 38)):
            if lado:
                if 35 <= x < 119 or 136 <= x < 220:
                    if (self.vy[i] >= 0) == (dentro > 0):
                        self.vy[i] = signo(-self.vy[i])
                        if self.vy[i]:
                            self.ruidos.append("banda")
                elif fuera:
                    return self.cae(i, x, y)
                else:
                    self.picos(i, cual)

    def paso(self):
        """0x8B71. Devuelve cuantas se mueven."""
        self.cuenta = (self.cuenta - 1) & 0xFF
        if self.cuenta & 0x80:
            self.cuenta = (129 - self.roza) & 0xFF
        n = 0
        for i in range(6, -1, -1):
            vx, vy = self.vx[i], self.vy[i]
            if not vx and not vy:
                continue
            n += 1
            self.x[i] = (self.x[i] + 4 * vx) & 0xFFFF
            self.y[i] = (self.y[i] + 4 * vy) & 0xFFFF
            if vx * vx + vy * vy < 36:
                self.vx[i] = self.vy[i] = 0
            elif self.cuenta == 0:
                a = angulo(vx, vy)
                self.vx[i] = signo(vx - (coseno(a) >> 6))
                self.vy[i] = signo(vy - (seno(a) >> 6))
        for i in range(6, -1, -1):
            if self.estado[i] != MESA:
                continue
            if i:
                pi = self.punto(i)
                for j in range(i - 1, -1, -1):
                    if self.estado[j] == MESA:
                        pj = self.punto(j)
                        dx, dy = abs(pi[0] - pj[0]), abs(pi[1] - pj[1])
                        if dx < 11 and dy < 11 and dx * dx + dy * dy < 144:
                            self.rebote(j, i, pj, pi)
            self.bandas(i)
        return n

    def tira(self, vx, vy, tope=6000):
        """El tiro entero, hasta que se paran. Devuelve los cuadros que ha durado."""
        self.vx[0], self.vy[0] = vx, vy
        n = 0
        while self.paso():
            n += 1
            if n > tope:
                return None
        return n + 1
