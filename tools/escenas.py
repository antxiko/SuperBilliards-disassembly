#!/usr/bin/env python3
"""Los GIF: el cartucho ejecutado y jugado con las teclas, o con la bola (tools/partida.py). No se cambia nada en la memoria:
donde la partida empieza con otros valores, se han escrito en el menu del juego.

Uso: escenas.py <carpeta> [escena ...]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from partida import Partida  # noqa: E402
from vdp import Gif  # noqa: E402

CADA = 3


class Camara:
    """Un fotograma cuando cambia lo que se ve, como mucho uno cada tres cuadros."""
    def __init__(self):
        self.v, self.clave, self.n, self.graba = [], None, 0, True

    def __call__(self, g):
        if not self.graba:
            return
        self.n += 1
        if self.n % CADA:
            return
        r = g.vdp.vram
        c = bytes(r[0x1800:0x1B40])
        if c == self.clave:
            self.v[-1][1] += CADA
        else:
            self.clave = c
            self.v.append([g.foto(1), CADA])

    def guarda(self, ruta):
        gf = Gif()
        for im, n in self.v:
            gf.pon(im, n)
        gf.guarda(ruta)
        print(os.path.basename(ruta), len(gf), "fotogramas, %.1f s" % (sum(gf.durs) / 1000), flush=True)


def lista(cam, **valores):
    """En el menu, con esos valores escritos: opcion (2 a 6) = numero."""
    g = Partida()
    g.al_menu()
    for k, v in valores.items():
        g.cambia(int(k[1:]), v)
    g.cada = cam
    return g


def demostracion(d):
    cam = Camara()
    g = Partida()
    g.hasta(lambda: g.mem[0xFD9F] == 0xC3)
    g.cada = cam
    for _ in range(3):
        g.hasta_pc(0x81F3)
        g.hasta_pc(0x8228)
    g.cuadros(30)
    cam.guarda(d + "demostracion.gif")


def menu(d):
    cam = Camara()
    g = lista(cam)
    g.cuadros(30)
    g.cambia(4, 500)
    g.cuadros(30)
    g.pulsa_y_suelta("espacio")
    g.cuadros(40)
    g.pulsa_y_suelta("der")
    g.cuadros(60)
    cam.guarda(d + "menu.gif")


def nivel(g, tope=30, ve=None):
    """Tira hasta vaciar la mesa."""
    for n in range(tope):
        g.hasta(lambda: g.pone("Set target") or g.pone("Bonus"))
        if g.pone("Bonus"):
            return n
        if ve:
            ve(n)
        x, y, s, _ = g.busca_tiro(300)
        g.tira(x, y, s)
        g.hasta(lambda: not g.pone("Shoot!") and not g.pone("Set strength"))
    raise RuntimeError("no se vacia")


def partida(d):
    """Los tres primeros tiros de una partida."""
    cam = Camara()
    g = lista(cam)
    g.empieza()
    for _ in range(3):
        g.hasta(lambda: g.pone("Set target"))
        x, y, s, _q = g.busca_tiro(600)
        g.tira(x, y, s)
    g.hasta(lambda: g.pone("Set target"))
    g.cuadros(30)
    cam.guarda(d + "partida.gif")


def premio(d):
    """El ultimo tiro del nivel, el premio y la mesa del nivel 2, con una mano en el nivel 2 para la tronera de la suerte."""
    cam = Camara()
    g = lista(cam, v5=100)
    cam.graba = False
    g.empieza()

    def ve(n):
        vivas = sum(1 for v in g.mem[0xE85A:0xE860] if v == 255)
        if vivas <= 1 and not cam.graba:
            cam.graba = True
    print("tiros", nivel(g, ve=ve))
    g.hasta(lambda: g.pone("Set target"), 4000)
    g.cuadros(60)
    cam.guarda(d + "premio.gif")


def colada(d):
    """Un tiro que mete la blanca y otra: la otra vuelve."""
    cam = Camara()
    g = lista(cam)
    cam.graba = False
    g.empieza()
    for _ in range(12):
        g.hasta(lambda: g.pone("Set target"))
        x, y, s, q = g.busca_tiro(1500, colada=True)
        if q.estado[0] != 255 and sum(v not in (0, 255) for v in q.estado[1:]):
            cam.graba = True
            g.tira(x, y, s)
            g.hasta(lambda: g.pone("Scratch"))
            g.hasta(lambda: g.pone("Set target"))
            g.cuadros(60)
            cam.guarda(d + "colada.gif")
            return
        x, y, s, q = g.busca_tiro(200)
        g.tira(x, y, s)
        g.hasta(lambda: not g.pone("Shoot!"))
    raise RuntimeError("no sale")


def dos(d):
    """Dos jugadores: uno mete, el otro no, y la blanca puesta a mano."""
    cam = Camara()
    g = lista(cam, v6=1)
    cam.graba = False
    g.empieza(2)
    g.hasta(lambda: g.pone("Player2"))
    cam.graba = True
    g.cuadros(20)
    g.pulsa("espacio")
    g.cuadros(20)
    g.pulsa()
    g.hasta(lambda: g.pone("Place cueball"))
    g.cuadros(30)
    g.pulsa("arriba", "izq")
    g.cuadros(60)
    g.pulsa_y_suelta("espacio")
    for k in range(3):
        g.hasta(lambda: g.pone("Set target"))
        if k == 1:                                                     # uno que no mete nada
            m = g.mem
            g.tira(m[0xE829] >> 7 | (m[0xE82A] << 1 & 255), 100 if m[0xE83A] < 0x36 else 80, 31)
        else:
            x, y, s, _q = g.busca_tiro(600)
            g.tira(x, y, s)
        g.hasta(lambda: not g.pone("Shoot!"))
    g.hasta(lambda: g.pone("Set target"))
    g.cuadros(30)
    cam.guarda(d + "dos.gif")


def sin_rozamiento(d):
    """Friction a 0: las bolas no se paran, y CTRL+STOP."""
    cam = Camara()
    g = lista(cam, v2=0)
    cam.graba = False
    g.empieza()
    g.hasta(lambda: g.pone("Set target"))
    cam.graba = True
    g.apunta(75, 118)
    g.fuerza(127)
    g.hasta_pc(0x81F3)
    c = g.cuadro
    g.cuadros(900)
    print("sigue a los", g.cuadro - c, "cuadros:", g.mem[0xE820])
    g.pulsa("ctrl", "stop")
    g.cuadros(20)
    g.pulsa()
    g.hasta(lambda: g.pone("PLAY GAME"), 600)
    g.cuadros(60)
    cam.guarda(d + "sin_rozamiento.gif")


def final(d):
    """Se acaban los tiros: 9 en el menu, y tiros flojos."""
    cam = Camara()
    g = lista(cam, v3=9)
    cam.graba = False
    g.empieza()
    for k in range(9):
        g.hasta(lambda: g.pone("Set target"))
        if k == 8:
            cam.graba = True
        m = g.mem
        x = (m[0xE829] | m[0xE82A] << 8) >> 7
        g.tira(x, 100 if (m[0xE839] | m[0xE83A] << 8) >> 7 < 110 else 80, 19)
        g.hasta(lambda: not g.pone("Shoot!"))
    g.hasta(lambda: g.pone("GAME OVER"))
    g.cuadros(120)
    cam.guarda(d + "final.gif")


def bola(d):
    """La mira, con la bola del puerto 2: el jugador 1 empieza con su boton."""
    cam = Camara()
    g = Partida(bola=True)
    g.hasta(lambda: g.pone("[trigger]"))
    g.hasta_pc(0x81F3)
    g.boton_bola = True
    g.hasta(lambda: g.pone("PLAY GAME"))
    g.boton_bola = False
    g.hasta(lambda: g.pone(">"))
    g.cuadros(30)
    for _ in range(2):
        g.boton_bola = True
        g.cuadros(14)
        g.boton_bola = False
        g.cuadros(30)
    g.hasta(lambda: g.pone("Set target"))
    g.cada = cam
    m = g.mem
    print("mando", m[0xE822], "hay bola", m[0xE825])
    for _ in range(2):
        x, y, s, _q = g.busca_tiro(500)
        g.hasta_pc(0x83C6)
        c = g.cuadro
        while True:
            ax, ay = m[0xE868] | m[0xE869] << 8, m[0xE86A] | m[0xE86B] << 8
            if (ax, ay) == (x, y):
                break
            g.rueda = [max(-5, min(5, x - ax - g.eje)), max(-5, min(5, ay - y))]     # lo de lado llega un cuadro tarde
            g.paso()
            g.hasta_pc(0x83C6)
        print("a la mira en", g.cuadro - c, "cuadros")
        g.boton_bola = True
        g.hasta_pc(0x82D9)
        g.boton_bola = False
        g.hasta_pc(0x839A)
        g.paso()
        g.hasta_pc(0x839A, lambda: g.c == s)
        g.boton_bola = True
        g.hasta_pc(0x83A1)
        g.boton_bola = False
        g.hasta_pc(0x8228)
        g.hasta(lambda: not g.pone("Shoot!"))
        g.hasta(lambda: g.pone("Set target"))
    g.cuadros(30)
    cam.guarda(d + "bola.gif")


ESCENAS = dict(demostracion=demostracion, menu=menu, partida=partida, premio=premio, colada=colada, dos=dos,
               sin_rozamiento=sin_rozamiento, final=final, bola=bola)

if __name__ == "__main__":
    c = sys.argv[1].rstrip("/") + "/"
    os.makedirs(c, exist_ok=True)
    for e in sys.argv[2:] or ESCENAS:
        try:
            ESCENAS[e](c)
        except Exception as x:
            print("FALLA", e, repr(x), flush=True)
            raise
