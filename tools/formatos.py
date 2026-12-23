#!/usr/bin/env python3
"""Los formatos de los datos de Super Billiards, leidos de la ROM con las mismas reglas que el juego."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORG = 0x8000


class ROM:
    b = open(os.path.join(RAIZ, "superbilliards.rom"), "rb").read()


def B(a, n=1):
    return ROM.b[a - ORG:a - ORG + n]


def W(a):
    return ROM.b[a - ORG] | ROM.b[a - ORG + 1] << 8


def ordenes():
    """Las catorce ordenes CALL: los nombres desde 0x8091, acabados en 0, y sus direcciones desde 0x80E2."""
    a, r = 0x8091, []
    for i in range(14):
        n = B(a, 16).split(b"\0")[0]
        r.append((n.decode("ascii"), W(0x80E2 + 2 * i)))
        a += len(n) + 1
    assert a == 0x80E2
    return r


def casillas():
    """0x890E: grupos de cuantas, la primera y sus dibujos, hasta un 0."""
    a, r = 0x890E, {}
    while B(a)[0]:
        n, p = B(a, 2)
        for i in range(n):
            r[p + i] = B(a + 2 + 8 * i, 8)
        a += 2 + 8 * n
    return r, a


def mesa():
    """0x8A05: la pantalla, comprimida en cuantas veces y que casilla."""
    a, s = 0x8A05, b""
    while B(a)[0]:
        n, c = B(a, 2)
        s += bytes([c]) * n
        a += 2
    return s, a


SPRITES = B(0x884E, 0xC0)
COLOR_SPRITE = B(0x8840, 8)                  # la mira, la blanca y las bolas 1 a 6
COLOR_CASILLA = B(0x8848, 6)                 # de la casilla 80 en adelante, uno por cada ocho
BOLAS = [(W(0x8820 + 2 * i) >> 7, W(0x8830 + 2 * i) >> 7) for i in range(7)]
MARCAS = [B(0x854C + 4 * i, 4) for i in range(7)]
TACO = [B(0x83A3 + 4 * i, 4) for i in range(3)]

RUIDOS = {"taco": 0x8B49, "bolas": 0x8B51, "tronera": 0x8B59, "colada": 0x8B61, "banda": 0x8B69}


def ruido(k):
    """(registro, valor) de cada uno."""
    return list(zip(B(0x8B40, 8), B(RUIDOS[k], 8)))


# linea del BASIC, el texto tal cual, en castellano, en ingles
TEXTOS = [
    (100, "SUPER BILLIARDS", "SÚPER BILLAR", "SUPER BILLIARDS"), (100, "(C)1983 HAL Japan", "(C)1983 HAL Japan", "(C)1983 HAL Japan"),
    (110, "Hit [space] or [trigger]", "Pulsa la barra espaciadora o el botón", "Hit [space] or [trigger]"),
    (130, "PLAY GAME", "JUGAR", "PLAY GAME"), (130, "Friction", "Rozamiento", "Friction"),
    (130, "No. of shots", "Número de tiros", "No. of shots"), (140, "Score to win", "Puntos para ganar", "Score to win"),
    (140, "Lucky Pocket", "Tronera de la suerte", "Lucky Pocket"), (140, "Place cueball", "Colocar la blanca", "Place cueball"),
    (210, "Player2,Hit trigger", "Jugador 2, pulsa tu botón", "Player 2, hit your trigger"),
    (240, "Set value_", "Escribe el valor", "Set value"),
    (310, "by S.Matsuoka", "por S.Matsuoka", "by S.Matsuoka"), (310, "M.Kanai", "M.Kanai", "M.Kanai"), (310, "S.Iwata", "S.Iwata", "S.Iwata"),
    (330, "Place cueball", "Coloca la blanca", "Place cueball"), (360, "Set target", "Apunta", "Set target"),
    (380, "Set strength", "Elige la fuerza", "Set strength"), (400, "Shoot!", "¡Tira!", "Shoot!"),
    (440, "Scratch", "Has colado la blanca", "Scratch"), (490, "score", "puntos", "score"),
    (580, "Bonus ", "Premio", "Bonus"), (630, "*GAME OVER*", "*FIN DE LA PARTIDA*", "*GAME OVER*"),
    (650, " SCORE =", "PUNTOS =", "SCORE ="), (650, " LEVEL", "NIVEL", "LEVEL"),
    (650, " PLAYER1=", "JUGADOR 1=", "PLAYER1="), (650, " PLAYER2=", "JUGADOR 2=", "PLAYER2="),
    (690, "TO WIN:", "PARA GANAR:", "TO WIN:"), (690, " SHOT =", "TIROS =", "SHOTS ="),
]
