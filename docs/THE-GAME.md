# The game

A billiard table with six coloured balls and six pockets. You aim, choose the strength and shoot.

![a game](imagenes/partida.gif)

*The first three shots of a game. It is played by a program (`tools/partida.py`) that does the same sums as the cartridge to choose the shot and then presses the keys. Nothing changed in memory.*

## How to shoot

1. **Set target**: move the sight with the arrow keys or the joystick. The shot leaves the cue ball towards it. How far away it is makes no difference: only the direction counts.
2. **Set strength**: below, the cue goes back and forth. The button or the space bar stops it. The further back, the stronger: from 19 to 127.
3. **Shoot!**

![the sight](imagenes/mira.png) ![the cue](imagenes/taco.png)

## The balls

| | | |
|---|---|---|
| ![cue ball](imagenes/bola_0.png) | the cue ball, which is grey | |
| ![1](imagenes/bola_1.png) | 1 | 10 points |
| ![2](imagenes/bola_2.png) | 2 | 20 |
| ![3](imagenes/bola_3.png) | 3 | 30 |
| ![4](imagenes/bola_4.png) | 4 | 40 |
| ![5](imagenes/bola_5.png) | 5 | 50 |
| ![6](imagenes/bola_6.png) | 6 | 60 |

If several fall in the same shot, they are added up and multiplied by how many there were. With one player, by the level too. Balls 5 and 6 together on level 2 make (50 + 60) × 2 × 2: 440 points (line 490 of the program).

The numbers are not shown on screen: you have to learn the colours.

## One player

There are 20 shots to clear the table. If it is cleared, every shot to spare is worth 50 points and you go up a level, with the table full again. If the shots run out, the game is over.

![the bonus](imagenes/premio.gif)

*The last shot of a level, the bonus and the start of the next one. Lucky Pocket has been set to 100 in the menu.*

Each level has one shot fewer: 20, 19, 18... down to 10. After that it goes back to 15 (line 590).

![the end](imagenes/final.gif)

*Out of shots. Nine were set in the menu, and they were weak on purpose.*

## The lucky pocket

![the pockets](imagenes/troneras.png)

*All six, with the hand that points at them and the number the program gives them. In the game only one comes up, with no number.*

Before each shot, three times out of ten, a hand appears. Putting a ball in there gives 200 more points.

## Potting the cue ball

![potting the cue ball](imagenes/colada.gif)

*The cue ball and another one at once.*

It is costly: you lose two shots instead of one, there are no points, and the balls that had fallen in that same shot **come back to the table** (`c_scrtch`, 0x84B5). The earlier ones do not. The cue ball appears at a random spot in its area, on the right.

## Two players

They take turns, and whoever pots plays again. The first to reach the score set in the menu wins: 1,000 unless it is changed. There is no limit of shots and there are no levels.

![two players](imagenes/dos.gif)

*With Place cueball set to 1: each player places the cue ball.*

The second player chooses a controller by pressing it when `Player2,Hit trigger` comes up. It can be the keyboard, if the first one plays with a joystick.

## The menu

![the menu](imagenes/menu.gif)

| | Factory value | |
|---|---|---|
| PLAY GAME | | one or two players |
| Friction | 120 | from 0 to 128. With 0 there is none |
| No. of shots | 20 | from 9 to 99 |
| Score to win | 1,000 | with two players, from 10 to 9,999 |
| Lucky Pocket | 30 | how often the hand comes up, from 0 to 100 |
| Place cueball | 0 | with 1, the player places the cue ball |

Choose with up and down. The values are typed on the keyboard, with RETURN. CTRL+STOP goes back to the menu from anywhere.
