#!/usr/bin/env python3
"""Los sonidos de Super Billiards. Los cinco ruidos de la mesa, llamando a su rutina en codigo maquina; los tres del
programa en BASIC, haciendo que el BASIC del MSX ejecute esas mismas ordenes (los mismos bytes de la ROM). Lo que se escribe
en el PSG va a tools/psg_sintesis.py.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402

RUTINAS = {"taco": 0x87B1, "bolas": 0x87C3, "tronera": 0x87D8, "colada": 0x87ED, "banda": 0x87FF}


def orden(linea, desde, hasta):
    """Los tokens de una linea del programa, entre dos trozos de texto (sin el segundo)."""
    import basic
    a, sig = next((a, s) for a, s, n, _ in basic.lineas(F.B) if n == linea)
    d = F.B(a + 4, sig - a - 5)
    i = d.index(desde)
    return d[i:d.index(hasta, i) if hasta else len(d)]


# el volumen de la linea 100, y cada orden
BASIC = {"punto": lambda: orden(500, b'\xC1"', b":\x83"), "premio": lambda: orden(580, b'\xC1"', b":\xD8"),
         "no_vale": lambda: orden(710, b"\xC4", b":\x8E")}


def captura_ruido(k):
    from cartucho_run import Cartucho
    g = Cartucho()
    while g.mem[0xFD9F] != 0xC3:
        g.un_cuadro()
    g.iff = False
    g.mem[0xE826] = 0
    g.sp = 0xE700
    g._push(0xFFF0)
    g.pc = RUTINAS[k]
    g.psg_escr = []
    while g.pc != 0xFFF0:
        g.paso()
    assert g.psg_escr == F.ruido(k), k
    return [g.psg_escr] + [[]] * 75


def captura_basic(k):
    from cartucho_run import Cartucho
    g = Cartucho()
    tok = orden(100, b'\xC1"', b":\xA0") + b":" + BASIC[k]()
    a = 0x954A                                                         # una sola linea, la 10, en vez del programa
    fin = a + 1 + 4 + len(tok) + 1
    prog = b"\0" + bytes([fin & 255, fin >> 8, 10, 0]) + tok + b"\0\0\0"
    g.mem[a:a + len(prog)] = prog
    n, out, visto = 0, [], False
    while n < 90:
        g.un_cuadro()
        q = g.psg_escr
        if any(r == 8 and v & 31 for r, v in q):
            visto = True
        if visto:
            out.append(q)
            n += 1
        assert g.cuadro < 1500, k
    return out


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for k in list(RUTINAS) + list(BASIC):
        c = captura_ruido(k) if k in RUTINAS else captura_basic(k)
        assert not ps.sonido_mudo(c), k
        while k in BASIC and not c[-1] and len(c) > 30:
            c.pop()
        ps.a_mp3(ps.sintetiza(c + [[]] * 6, 60, {7: 0xB8}), os.path.join(carpeta, k + ".mp3"))
        print(k, len(c), "cuadros", c[0][:12])


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "docs/audio")
