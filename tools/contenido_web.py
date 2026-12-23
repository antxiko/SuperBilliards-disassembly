#!/usr/bin/env python3
"""EL CONTENIDO de la web de este cartucho: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de ningun juego: lo leen de aqui.
CODIGO y DATOS los imprime tools/presupuesto.py (make sanity); INSTRUCCIONES, COMENTARIOS y RUTINAS, tools/densidad.py.
"""

NOMBRE = "Super Billiards"
EDITOR = "HAL Laboratory"
ANIO = 1983
REPOSITORIO = "https://github.com/antxiko/SuperBilliards-disassembly"
SHA1 = "05d7016f39e94bf9fc33d0e8482ff3038d6e01bd"          # superbilliards.rom

CODIGO = 4207
DATOS = 3985
RUTINAS = 276
INSTRUCCIONES = 2197
COMENTARIOS = 1190


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {
    "es": "<em>Super Billiards</em> es un juego de HAL Laboratory de 1983 para MSX. Todos los derechos sobre el juego siguen "
          "siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen de la "
          "ROM no se distribuye.",
    "en": "<em>Super Billiards</em> is a 1983 HAL Laboratory game for the MSX. All rights in the game remain with their "
          "holders. This is preservation, study and documentation work, and the ROM image is not distributed.",
}

PORTADA = {
    "es": dict(
        titulo="Super Billiards - desensamblado comentado",
        claim="Un cartucho que no lleva un juego, sino <b>un programa en BASIC</b> con catorce &oacute;rdenes nuevas en c&oacute;digo "
              "m&aacute;quina. Aqu&iacute; est&aacute; entero, l&iacute;nea a l&iacute;nea y comentado, con la f&iacute;sica de las "
              "bolas reproducida cuadro a cuadro. Y sus secretos: <b>un n&uacute;mero que reinicia el ordenador</b>, un premio que "
              "se queda a medias y tres nombres, uno de ellos S.Iwata.",
        ficha=["HAL Laboratory - <b>(c) 1983</b>", "por <b>S.Matsuoka, M.Kanai y S.Iwata</b>", "<b>8 KB</b>", "<b>MSX</b>",
               "Volcado <b>05d7016f...</b>"],
        aviso="<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de "
              "<b>ejecutarla</b> en un Z80 escrito en Python, y los GIF est&aacute;n jugados con las teclas o con un trackball.",
    ),
    "en": dict(
        titulo="Super Billiards - commented disassembly",
        claim="A cartridge that holds not a game but <b>a BASIC program</b> with fourteen new commands in machine code. Here it is "
              "whole, line by line and commented, with the physics of the balls reproduced frame by frame. And its secrets: <b>a "
              "number that restarts the computer</b>, a bonus that falls short and three names, one of them S.Iwata.",
        ficha=["HAL Laboratory - <b>(c) 1983</b>", "by <b>S.Matsuoka, M.Kanai and S.Iwata</b>", "<b>8 KB</b>", "<b>MSX</b>",
               "Dump <b>05d7016f...</b>"],
        aviso="<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or "
              "<b>running it</b> on a Z80 written in Python, and the GIFs are played with the keys or the trackball.",
    ),
}

PAGINAS = [
    [("THE-GAME.html", "EL-JUEGO.html", "The game", "El juego",
      "how to shoot, the points, the lucky pocket and the menu", "c&oacute;mo se tira, los puntos, la tronera de la suerte y el men&uacute;"),
     ("THE-TEXTS.html", "LOS-TEXTOS.html", "The texts", "Los textos",
      "everything it writes, and the names", "todo lo que escribe, traducido, y los nombres"),
     ("THE-SOUND.html", "EL-SONIDO.html", "The sound", "El sonido",
      "the eight sounds, in MP3", "los ocho sonidos, en MP3")],
    [("SECRETS-AND-BUGS.html", "SECRETOS-Y-FALLOS.html", "Secrets and bugs", "Secretos y fallos",
      "the number that restarts the computer, the bonus that falls short and the trackball",
      "el n&uacute;mero que reinicia el ordenador, el premio a medias y el trackball")],
    [("THE-PROGRAM.html", "EL-PROGRAMA.html", "The BASIC program", "El programa en BASIC",
      "all 63 lines, with what each one does", "las 63 l&iacute;neas, con lo que hace cada una"),
     ("THE-COMMANDS.html", "LAS-ORDENES.html", "The new commands", "Las &oacute;rdenes nuevas",
      "the fourteen CALLs and their parameters", "los catorce CALL y sus par&aacute;metros"),
     ("THE-PHYSICS.html", "LA-FISICA.html", "The physics", "La f&iacute;sica",
      "friction, collisions, pockets and eight sprites where four fit", "rozamiento, choques, troneras y ocho sprites donde caben cuatro"),
     ("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "rebuilding the ROM, the header, the memory and the tools", "rehacer la ROM, la cabecera, la memoria y las herramientas")],
]

VIEJAS = {}

LOGOTIPO = "titulo.png"
