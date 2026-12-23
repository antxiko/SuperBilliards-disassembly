# The sound

There is no music. The table makes five noises in machine code, and BASIC makes three with its own commands. The former come from calling their routine; the latter, from having the MSX BASIC run the very bytes in the ROM (`tools/sonidos.py`). What they write to the PSG is synthesised: they are not recordings of an MSX.

| The table | |
|---|---|
| The cue (0x8B49) | <audio controls src="audio/taco.mp3"></audio> |
| Two balls (0x8B51) | <audio controls src="audio/bolas.mp3"></audio> |
| The cushion (0x8B69) | <audio controls src="audio/banda.mp3"></audio> |
| A ball falling (0x8B59) | <audio controls src="audio/tronera.mp3"></audio> |
| The cue ball falling (0x8B61) | <audio controls src="audio/colada.mp3"></audio> |

| BASIC | |
|---|---|
| Every ten points (line 500) | <audio controls src="audio/punto.mp3"></audio> |
| Every shot to spare (line 580) | <audio controls src="audio/premio.mp3"></audio> |
| That is not valid (line 710) | <audio controls src="audio/no_vale.mp3"></audio> |

A value out of range in the menu sounds with the MSX BEEP.

## Who is in charge

The five noises share a single voice. Each one has its bit, and one that is sounding does not let in those below it: the cue ball falling silences them all, and the cushion silences none (`suena_colada`, 0x87ED, and `suena_banda`, 0x87FF).
