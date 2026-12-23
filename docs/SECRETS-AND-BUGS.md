# Secrets and bugs

## A big number ends it all

In the menu, choose a value and type `99999`. **The computer restarts.**

The program keeps what is typed in V, which is an integer variable and goes no higher than 32,767. Anything more is an error, and line 720 says what to do with any error: `_RES`. That command has no routine. Its address is 0, which is where the MSX starts when switched on. Checked by typing it.

## The bonus that falls short

When a ball goes into the lucky pocket on level 2, `+400` comes up below. But only **200** go to the score. Line 490 shows the bonus multiplied by the level, and line 500 adds it without multiplying:

    490 ... IF BO THEN PRINT "+"FNV$(BO*LV)
    500 ... ZC(PL)=ZC(PL)+S*LV+BO

Checked on level 2, with 1,310 points and ball 2 in the pocket pointed at: `20x1x2+400` comes up on screen, and the score goes to 1,550. That is 40 for the ball and 200 for the bonus.

On level 1 it does not show.

## You can aim with a trackball

![with the trackball](imagenes/bola.gif)

*With a trackball in port 2, imitated in our emulator from what the program expects of it. It has not been tried with a real one.*

The cartridge does not say so anywhere. At start-up it checks whether port 2 answers with an 8, which is what a trackball at rest gives (`busca_bola`, 0x8797). If it is there, it is controller number 3: just start the game with its button. It moves the sight and the cue ball much faster than the arrow keys. In the menu, its second button moves the cursor down (`rumbo_mando`, 0x85F2).

## The ball that will not stop

With `Friction` at 0 the balls do not slow down, and the shot only ends when all the moving ones have fallen, or are left almost still by a collision. It can take minutes. Otherwise, CTRL+STOP. See [THE PHYSICS](THE-PHYSICS.html).

## The demo does not cheat, or hardly

It always aims at the ball with the lowest number, straight at the centre and at full strength (`apunta_solo`, 0x8264, and `elige_fuerza_boton`, 0x8399). It does not look at the pockets: if it pots something, it is by chance. After 100 shots it gets tired and the menu comes up (line 540).

## What was left unused

The routines that fetch and store a ball's position and speed come in pairs: of the first or the second, and in one place or another. Three combinations are used by nobody: `guarda_pos2_j` (0x8F5B), `vel2_de_j` (0x8FDF) and `guarda_vel2_j` (0x8FF3). Nor are `signo_2` (0x9048) and `se_tocan_i` (0x923B).
