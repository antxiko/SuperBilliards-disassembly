# El sonido

No hay música. La mesa hace cinco ruidos en código máquina, y el BASIC, tres con sus propias órdenes. Los primeros salen de llamar a su rutina; los segundos, de hacer que el BASIC del MSX ejecute los mismos bytes de la ROM (`tools/sonidos.py`). Lo que escriben en el PSG se sintetiza: no están grabados de un MSX.

| La mesa | |
|---|---|
| El taco (0x8B49) | <audio controls src="../audio/taco.mp3"></audio> |
| Dos bolas (0x8B51) | <audio controls src="../audio/bolas.mp3"></audio> |
| La banda (0x8B69) | <audio controls src="../audio/banda.mp3"></audio> |
| Una bola que cae (0x8B59) | <audio controls src="../audio/tronera.mp3"></audio> |
| Cae la blanca (0x8B61) | <audio controls src="../audio/colada.mp3"></audio> |

| El BASIC | |
|---|---|
| Cada diez puntos (línea 500) | <audio controls src="../audio/punto.mp3"></audio> |
| Cada tiro que sobra (línea 580) | <audio controls src="../audio/premio.mp3"></audio> |
| Eso no vale (línea 710) | <audio controls src="../audio/no_vale.mp3"></audio> |

Un valor fuera de su sitio en el menú suena con el BEEP del MSX.

## Quién manda

Los cinco ruidos comparten una sola voz. Cada uno tiene su bit, y uno que suena no deja entrar a los que mandan menos: la blanca que cae los calla a todos, y la banda no calla a nadie (`suena_colada`, 0x87ED, y `suena_banda`, 0x87FF).
