#!/usr/bin/env python3
"""Las imagenes fijas y las figuras, dibujadas desde la ROM con tools/formatos.py y tools/pantallas.py.

Uso: imagenes.py <carpeta>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from pantallas import Pantalla  # noqa: E402
from vdp import PALETA  # noqa: E402
from PIL import Image  # noqa: E402

ZOOM = 3


def sprite(im, x, y, p, color, zoom=ZOOM):
    for q in range(4):
        for f in range(8):
            v = F.SPRITES[8 * (p + q) + f]
            for b in range(8):
                if v & (0x80 >> b):
                    a, c = x + zoom * (8 * (q // 2) + b), y + zoom * (8 * (q % 2) + f)
                    im.paste(PALETA[color], (a, c, a + zoom, c + zoom))


def solo(ruta, p, color):
    im = Image.new("RGB", (16 * ZOOM, 16 * ZOOM), PALETA[1])
    sprite(im, 0, 0, p, color)
    im.save(ruta)


def main(d):
    d = d.rstrip("/") + "/"
    os.makedirs(d, exist_ok=True)
    p = Pantalla()
    p.mesa()
    p.bolas()
    p.bola(1, 180, 115)
    p.bola(0, 135, 115, 8)
    p.texto(7, 5, "SUPER BILLIARDS")
    p.texto(8, 13, "by S.Matsuoka")
    p.texto(11, 14, "M.Kanai")
    p.texto(11, 15, "S.Iwata")
    p.texto(1, 22, "Hit [space] or [trigger]")
    p.texto(13, 23, "(C)1983 HAL Japan")
    p.imagen(1).save(d + "titulo.png")
    p = Pantalla()
    p.mesa()
    p.imagen(2).save(d + "mesa.png")
    # las seis troneras, con su marca y su numero
    p = Pantalla()
    p.mesa()
    for k in range(1, 7):
        p.v[0x1B00 + 4 * k:0x1B04 + 4 * k] = F.MARCAS[k]
    for k, (c, f) in enumerate([(5, 4), (15, 4), (26, 4), (5, 14), (15, 14), (26, 14)], 1):
        p.texto(c, f, str(k))
    p.imagen(2).save(d + "troneras.png")
    for k in range(1, 8):
        solo(d + "bola_%d.png" % (k - 1), 4, F.COLOR_SPRITE[k])
    solo(d + "mira.png", 0, F.COLOR_SPRITE[0])
    solo(d + "marca_arriba.png", F.MARCAS[1][2], F.MARCAS[1][3])
    solo(d + "marca_abajo.png", F.MARCAS[4][2], F.MARCAS[4][3])
    im = Image.new("RGB", (48 * ZOOM, 16 * ZOOM), PALETA[1])
    for i, (y, x, q, c) in enumerate(F.TACO):
        sprite(im, ZOOM * (x - F.TACO[2][1]), 0, q, c)
    im.save(d + "taco.png")
    # todo lo que trae
    im = Image.new("RGB", (6 * 52, 52), (40, 40, 40))
    for i in range(6):
        im.paste(PALETA[1], (2 + 52 * i, 2, 50 + 52 * i, 50))
        sprite(im, 2 + 52 * i, 2, 4 * i, 15)
    im.save(d + "sprites.png")
    cas = F.casillas()[0]
    im = Image.new("RGB", (15 * 28, 2 * 28), (40, 40, 40))
    for i, (n, dib) in enumerate(sorted(cas.items())):
        c = F.COLOR_CASILLA[(n - 0x80) >> 3]
        x0, y0 = 2 + 28 * (i % 15), 2 + 28 * (i // 15)
        for f in range(8):
            for b in range(8):
                z = c >> 4 if dib[f] & (0x80 >> b) else c & 15
                im.paste(PALETA[z or 1], (x0 + 3 * b, y0 + 3 * f, x0 + 3 * b + 3, y0 + 3 * f + 3))
    im.save(d + "casillas.png")
    print("imagenes:", len(os.listdir(d)))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "docs/imagenes")
