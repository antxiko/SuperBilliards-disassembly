# El juego

Una mesa de billar con seis bolas de colores y seis troneras. Se apunta, se elige la fuerza y se tira.

![una partida](../imagenes/partida.gif)

*Los tres primeros tiros de una partida. La juega un programa (`tools/partida.py`) que hace las mismas cuentas que el cartucho para elegir el tiro y luego pulsa las teclas. Nada tocado en la memoria.*

## Cómo se tira

1. **Set target**: se lleva la mira con las flechas o el mando. El tiro sale de la blanca hacia ahí. Da igual lo lejos que esté: solo cuenta la dirección.
2. **Set strength**: abajo, el taco va y viene. El botón o la barra espaciadora lo paran. Cuanto más atrás, más fuerza: de 19 a 127.
3. **Shoot!**

![la mira](../imagenes/mira.png) ![el taco](../imagenes/taco.png)

## Las bolas

| | | |
|---|---|---|
| ![blanca](../imagenes/bola_0.png) | la blanca, que es gris | |
| ![1](../imagenes/bola_1.png) | 1 | 10 puntos |
| ![2](../imagenes/bola_2.png) | 2 | 20 |
| ![3](../imagenes/bola_3.png) | 3 | 30 |
| ![4](../imagenes/bola_4.png) | 4 | 40 |
| ![5](../imagenes/bola_5.png) | 5 | 50 |
| ![6](../imagenes/bola_6.png) | 6 | 60 |

Si caen varias en el mismo tiro, se suman y se multiplica por cuántas han sido. Con un jugador, también por el nivel. La 5 y la 6 juntas en el nivel 2 son (50 + 60) × 2 × 2: 440 puntos (línea 490 del programa).

Los números no se ven en pantalla: hay que aprenderse los colores.

## Un jugador

Hay 20 tiros para vaciar la mesa. Si se vacía, cada tiro que sobre son 50 puntos y se pasa de nivel, con la mesa otra vez llena. Si se acaban los tiros, se acaba la partida.

![el premio](../imagenes/premio.gif)

*El último tiro de un nivel, el premio y el principio del siguiente. En el menú se ha puesto Lucky Pocket a 100.*

En cada nivel hay un tiro menos: 20, 19, 18... hasta 10. Después vuelven a ser 15 (línea 590).

![el final](../imagenes/final.gif)

*Sin tiros. En el menú se han puesto nueve, y se han tirado flojos a propósito.*

## La tronera de la suerte

![las troneras](../imagenes/troneras.png)

*Las seis, con la mano que las señala y el número que les da el programa. En la partida solo sale una, y sin número.*

Antes de cada tiro, tres veces de cada diez aparece una mano. Meter una bola ahí da 200 puntos más.

## Colar la blanca

![colar la blanca](../imagenes/colada.gif)

*La blanca y otra bola a la vez.*

Cuesta caro: se pierden dos tiros en vez de uno, no hay puntos, y las bolas que habían caído en ese mismo tiro **vuelven a la mesa** (`c_scrtch`, 0x84B5). Las de antes, no. La blanca aparece en un sitio al azar de su zona, a la derecha.

## Dos jugadores

Se turnan, y el que mete repite. Gana el primero que llega a los puntos que diga el menú, 1.000 si no se cambia. No hay límite de tiros ni niveles.

![dos jugadores](../imagenes/dos.gif)

*Con Place cueball a 1: la blanca la pone cada jugador.*

El segundo jugador elige su mando pulsándolo cuando sale `Player2,Hit trigger`. Puede ser el teclado, si el primero juega con un mando.

## El menú

![el menú](../imagenes/menu.gif)

| | De fábrica | |
|---|---|---|
| PLAY GAME | | uno o dos jugadores |
| Friction | 120 | el rozamiento, de 0 a 128. Con 0 no hay |
| No. of shots | 20 | los tiros, de 9 a 99 |
| Score to win | 1.000 | con dos jugadores, de 10 a 9.999 |
| Lucky Pocket | 30 | cada cuánto sale la mano, de 0 a 100 |
| Place cueball | 0 | con 1, la blanca la pone el jugador |

Se elige con arriba y abajo. Los valores se escriben con el teclado y RETURN. CTRL+STOP vuelve al menú desde cualquier sitio.
