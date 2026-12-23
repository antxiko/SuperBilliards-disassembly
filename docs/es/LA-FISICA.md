# La física

Cada cuadro, 60 veces por segundo, el juego mueve las siete bolas, las frena y mira si chocan (`fisica`, 0x8B71). Todo con números enteros: el Z80 no sabe multiplicar ni tiene decimales.

`tools/fisica.py` hace las mismas cuentas en otro lenguaje. Los tests comparan tres tiros enteros con los del cartucho: las siete bolas, en cada cuadro, en el mismo sitio y a la misma velocidad.

## Las medidas

La posición se guarda en 128 partes de punto. La velocidad, en un byte con signo por cada eje, y en cada cuadro se suma multiplicada por cuatro: 32 de velocidad es un punto por cuadro. Lo más fuerte que se puede tirar es 127, casi cuatro puntos.

## Las tablas

| | |
|---|---|
| los cuadrados de 0 a 255 | se calculan al arrancar (`sysi_cuadrado`, 0x8711) |
| el ángulo de cada pendiente | 256 valores, comprimidos en 67 bytes (`angulos_comprimidos`, 0x92E9) |
| el seno | un cuarto de vuelta en 65 bytes (`t_senos`, 0x932C) |

La vuelta entera son 256, no 360, para que quepa en un byte. La raíz cuadrada se busca en la tabla de los cuadrados, partiendo por la mitad (`raiz`, 0x90EC).

## El rozamiento

No frena más a la que va más deprisa: quita siempre lo mismo, unas tres unidades, en la dirección en que va (`fisica_frena`, 0x8BC6). Lo que cambia es cada cuánto. Son 130 menos el número del menú: con 120, cada diez cuadros. Por debajo de 6 de velocidad, la bola se para del todo.

Con **0** no frena nunca. No es un caso aparte: la cuenta empieza en 129, que en un byte con signo es negativo, y no llega jamás a cero.

![sin rozamiento](../imagenes/sin_rozamiento.gif)

*Friction a 0. Quince segundos después siguen moviéndose cuatro; aquí se sale con CTRL+STOP.*

## Los choques

**Entre dos bolas**: se tocan si sus centros están a menos de 12 puntos. Se cambian la parte de la velocidad que va en la línea que une los centros, y la otra se la queda cada una (`rebote`, 0x8C63). Es lo que hacen dos bolas iguales de verdad si no se pierde nada. Si ya se están separando, no hace nada.

**Con las bandas**: la velocidad cambia de signo en ese eje, y no pierde nada.

**Con los picos de las troneras**: el programa se inventa una octava bola al otro lado del pico, como en un espejo, que viene de frente a la mitad de velocidad, y las hace chocar con la misma rutina (`picos`, 0x8E6A).

**Las troneras**: la bola cae al pasar de una línea, seis puntos más allá de la banda. Cuál es depende de lo cerca que esté de cada columna y de si está en la mitad de arriba o en la de abajo (`dentro`, 0x8E0F).

## Ocho sprites donde caben cuatro

El MSX no pinta más de cuatro sprites en la misma línea; el quinto desaparece. Con siete bolas y la mira, pasa a menudo.

La interrupción las ordena por altura y busca grupos de más de cuatro que compartan línea. En cada grupo pinta cuatro, **las que menos rato llevan viéndose**, y esconde las demás (`elige`, 0x948D). En el cuadro siguiente les toca a otras. Por eso parpadean, pero no desaparece ninguna. En los GIF de esta web, que llevan uno de cada tres cuadros, a veces falta alguna. La mira va siempre encima de todo.
