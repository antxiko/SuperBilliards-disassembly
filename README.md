# Super Billiards - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Super Billiards** (HAL Laboratory, 1983) for the MSX, an 8 KB cartridge: a BASIC program with fourteen new commands in machine code.

- **100 %** of the binary explained: 4,207 bytes of code and 3,985 of named data; not one byte unassigned.
- **54.2 %** of the instructions commented, 276 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The whole program, line by line and commented: [THE BASIC PROGRAM](docs/THE-PROGRAM.md). Its new commands: [THE NEW COMMANDS](docs/THE-COMMANDS.md). The sums behind the balls: [THE PHYSICS](docs/THE-PHYSICS.md).
- The number that restarts the computer, the bonus that falls short and other finds are in [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on a Z80 written in Python.

The site: <https://antxiko.github.io/SuperBilliards-disassembly/>
(in Spanish: <https://antxiko.github.io/SuperBilliards-disassembly/es/>).

## Rebuilding it

The ROM image is not distributed. Put yours in the root as `superbilliards.rom` (sha1 `05d7016f...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to HAL Laboratory and its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
