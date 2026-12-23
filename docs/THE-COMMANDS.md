# The new commands

An MSX cartridge can add commands to BASIC. They are used with CALL, or with `_` in front, which is the same. When BASIC sees one, it asks the cartridge whether it is one of its own (`llamada`, 0x8010).

What comes before the semicolon are values; what comes after it, the variables where the result is left (`recoge_parametros`, 0x804C).

| Command | Values | Results | Address | |
|---|---|---|---|---|
| `_SYSI` |  |  | 0x867B | Prepares the screen, the drawings and the tables for the sums |
| `_SCRI` |  |  | 0x877A | Draws the empty table |
| `_FIELDI` |  |  | 0x873B | The table and the balls in their places, and starts the interrupt |
| `_PLACEQ` | x, y | valid | 0x8176 | Places the cue ball. With x = 0 the player places it, with controller y. Returns 0 if something is in the way |
| `_TARGET` | controller, demo | dx, dy | 0x8152 | The sight. Returns how far it is from the cue ball to the sight |
| `_STRSET` | controller, demo | strength | 0x8104 | The cue going back and forth. From 19 to 127 |
| `_SHOT` | vx, vy, friction, demo | B(0), controller | 0x811B | The whole shot. Leaves in B(0) to B(6) how each ball has ended up |
| `_SCRTCH` |  |  | 0x84B5 | Puts back on the table the ones that fell in this shot |
| `_CLRBL` |  | left | 0x81A9 | Forgets the ones that fell. Returns 0 if none are left |
| `_POCKET` | pocket |  | 0x80FE | The pointing hand: from 1 to 6, or 0 to remove it |
| `_JOY` | controller | direction | 0x8188 | From 0 to 8, only when it changes |
| `_TRIG` | controller | pressed | 0x8199 | -1 if it has just been pressed |
| `_SOFF` |  |  | 0x866F | Removes the sprites and the interrupt |
| `_RES` |  |  | 0x0000 | Restarts the computer: its address is 0 |

`_SHOT` is the one that works hardest: it does not return until all the balls have stopped.

## How the two parts fit together

BASIC sets memory aside with `CLEAR 300,&HE7FF`, and from there up it belongs to the machine code. The commands call two routines in the BASIC ROM, one to work out the values (0x542F) and another to find the variables (0x5EA4). The MSX standard does not guarantee those addresses: they are inside that ROM. Here it has been tried with only one, that of a Sony HB-201P.

While BASIC is writing letters, the interrupt is copying the sprites, and both use the same VDP port. So that they do not tread on each other, the cartridge slips into the routine that writes each letter and holds the interrupt off while it lasts (`letra`, 0x859E).
