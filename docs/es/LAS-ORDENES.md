# Las órdenes nuevas

Un cartucho de MSX puede añadir órdenes al BASIC. Se llaman con CALL, o con `_` delante, que es lo mismo. Cuando el BASIC ve una, le pregunta al cartucho si es suya (`llamada`, 0x8010).

Lo que va antes del punto y coma son valores; lo que va detrás, las variables donde deja el resultado (`recoge_parametros`, 0x804C).

| Orden | Valores | Resultados | Dirección | |
|---|---|---|---|---|
| `_SYSI` |  |  | 0x867B | Prepara la pantalla, los dibujos y las tablas de cuentas |
| `_SCRI` |  |  | 0x877A | Dibuja la mesa vacía |
| `_FIELDI` |  |  | 0x873B | La mesa y las bolas en su sitio, y pone en marcha la interrupción |
| `_PLACEQ` | x, y | vale | 0x8176 | Pone la blanca. Con x = 0 la pone el jugador, con el mando y. Devuelve 0 si estorba |
| `_TARGET` | mando, demo | dx, dy | 0x8152 | La mira. Devuelve cuánto hay de la blanca a la mira |
| `_STRSET` | mando, demo | fuerza | 0x8104 | El taco que va y viene. De 19 a 127 |
| `_SHOT` | vx, vy, rozamiento, demo | B(0), mando | 0x811B | El tiro entero. Deja en B(0) a B(6) cómo ha quedado cada bola |
| `_SCRTCH` |  |  | 0x84B5 | Devuelve a la mesa las que han caído en este tiro |
| `_CLRBL` |  | quedan | 0x81A9 | Olvida las que han caído. Devuelve 0 si ya no queda ninguna |
| `_POCKET` | tronera |  | 0x80FE | La mano que señala: de 1 a 6, o 0 para quitarla |
| `_JOY` | mando | dirección | 0x8188 | De 0 a 8, solo cuando cambia |
| `_TRIG` | mando | pulsado | 0x8199 | -1 si se acaba de pulsar |
| `_SOFF` |  |  | 0x866F | Quita los sprites y la interrupción |
| `_RES` |  |  | 0x0000 | Reinicia el ordenador: su dirección es la 0 |

`_SHOT` es la que más trabaja: no vuelve hasta que se han parado todas las bolas.

## Cómo encajan las dos partes

El BASIC reserva la memoria con `CLEAR 300,&HE7FF`, y de ahí para arriba es del código máquina. Las órdenes llaman a dos rutinas de la ROM del BASIC, una para calcular los valores (0x542F) y otra para encontrar las variables (0x5EA4). No son direcciones que el MSX garantice: son direcciones de dentro de esa ROM. Aquí está probado con una sola, la de un Sony HB-201P.

Mientras el BASIC escribe letras, la interrupción está copiando los sprites, y las dos cosas usan el mismo puerto del VDP. Para que no se pisen, el cartucho se cuela en la rutina que escribe cada letra y corta la interrupción mientras dura (`letra`, 0x859E).
