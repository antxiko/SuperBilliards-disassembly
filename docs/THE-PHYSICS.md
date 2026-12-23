# The physics

Every frame, 60 times a second, the game moves the seven balls, slows them down and checks whether they collide (`fisica`, 0x8B71). All with whole numbers: the Z80 cannot multiply and has no decimals.

`tools/fisica.py` does the same sums in another language. The tests compare three whole shots with the cartridge's: all seven balls, in every frame, in the same place and at the same speed.

## The units

The position is kept in 128ths of a pixel. The speed, in one signed byte per axis, and every frame it is added multiplied by four: a speed of 32 is one pixel per frame. The strongest shot is 127, almost four pixels.

## The tables

| | |
|---|---|
| the squares from 0 to 255 | worked out at start-up (`sysi_cuadrado`, 0x8711) |
| the angle of each slope | 256 values, compressed into 67 bytes (`angulos_comprimidos`, 0x92E9) |
| the sine | a quarter turn in 65 bytes (`t_senos`, 0x932C) |

A full turn is 256, not 360, so that it fits in a byte. The square root is looked up in the table of squares, halving each time (`raiz`, 0x90EC).

## Friction

It does not slow the faster ones more: it always takes off the same, about three units, in the direction of travel (`fisica_frena`, 0x8BC6). What changes is how often. It is 130 minus the number in the menu: with 120, every ten frames. Below a speed of 6 the ball stops altogether.

With **0** it never slows down. It is not a special case: the count starts at 129, which in a signed byte is negative, and it never gets to zero.

![no friction](imagenes/sin_rozamiento.gif)

*Friction set to 0. Fifteen seconds later four are still moving; here CTRL+STOP ends it.*

## The collisions

**Between two balls**: they touch if their centres are less than 12 pixels apart. They swap the part of the speed that lies along the line joining the centres, and each keeps the rest (`rebote`, 0x8C63). It is what two equal balls really do if nothing is lost. If they are already moving apart, nothing happens.

**With the cushions**: the speed changes sign on that axis, and nothing is lost.

**With the corners of the pockets**: the program makes up an eighth ball on the other side of the corner, as in a mirror, coming head-on at half the speed, and makes them collide with the same routine (`picos`, 0x8E6A).

**The pockets**: the ball falls when it goes past a line, six pixels beyond the cushion. Which one it is depends on how close it is to each column and on whether it is in the top or the bottom half (`dentro`, 0x8E0F).

## Eight sprites where four fit

The MSX draws no more than four sprites on the same line; the fifth disappears. With seven balls and the sight, it happens often.

The interrupt sorts them by height and looks for groups of more than four sharing a line. From each group it draws four, **the ones that have been seen for the shortest time**, and hides the rest (`elige`, 0x948D). In the next frame it is the turn of others. That is why they flicker, but none disappears. In the GIFs on this site, which hold one frame in three, one is sometimes missing. The sight is always on top of everything.
