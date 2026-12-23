# Secretos y fallos

## Un número grande apaga la partida

En el menú, elige un valor y escribe `99999`. **El ordenador se reinicia.**

El programa guarda lo que se escribe en V, que es una variable entera y no pasa de 32.767. Más es un error, y la línea 720 dice qué hacer con cualquier error: `_RES`. Esa orden no tiene rutina. Su dirección es la 0, que es donde empieza el MSX al encender. Comprobado escribiéndolo.

## El premio que se queda a medias

Al meter una bola en la tronera de la suerte en el nivel 2, abajo pone `+400`. Pero al marcador solo van **200**. La línea 490 enseña el premio multiplicado por el nivel, y la 500 lo suma sin multiplicar:

    490 ... IF BO THEN PRINT "+"FNV$(BO*LV)
    500 ... ZC(PL)=ZC(PL)+S*LV+BO

Comprobado en el nivel 2, con 1.310 puntos y la bola 2 en la tronera señalada: en pantalla sale `20x1x2+400`, y el marcador pasa a 1.550. Son 40 de la bola y 200 del premio.

En el nivel 1 no se nota.

## Se puede apuntar con un trackball

![con el trackball](../imagenes/bola.gif)

*Con un trackball en el puerto 2, imitado en nuestro emulador con lo que el programa espera de él. No se ha probado con uno de verdad.*

El cartucho no lo dice en ninguna parte. Al arrancar mira si el puerto 2 contesta un 8, que es lo que da un trackball quieto (`busca_bola`, 0x8797). Si está, es el mando número 3: basta con empezar la partida con su botón. Mueve la mira y la blanca mucho más deprisa que las flechas. En el menú, su segundo botón baja el cursor (`rumbo_mando`, 0x85F2).

## La bola que no para

Con `Friction` a 0 las bolas no frenan, y el tiro solo acaba cuando todas las que se mueven caen, o se quedan casi quietas en un choque. Puede durar minutos. Si no, CTRL+STOP. Está en [LA FÍSICA](LA-FISICA.html).

## La demostración no hace trampas, pero casi

Apunta siempre a la bola de número más bajo, directa al centro y con toda la fuerza (`apunta_solo`, 0x8264, y `elige_fuerza_boton`, 0x8399). No mira las troneras: si mete algo es de casualidad. A los 100 tiros se cansa y sale el menú (línea 540).

## Lo que se quedó sin usar

Las rutinas que cogen y guardan la posición y la velocidad de una bola van por parejas: de la primera o la segunda, y en un sitio o en otro. Tres combinaciones no las usa nadie: `guarda_pos2_j` (0x8F5B), `vel2_de_j` (0x8FDF) y `guarda_vel2_j` (0x8FF3). Tampoco `signo_2` (0x9048) ni `se_tocan_i` (0x923B).
