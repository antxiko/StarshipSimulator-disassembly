# Starship Simulator - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Starship Simulator** (ASCII, 1984) for the MSX, a 16 KB cartridge.

- **100 %** of the binary explained: 11,622 bytes of code and 4,762 of named data; not one byte unassigned.
- **40.3 %** of the instructions commented, 599 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- How three dimensions are worked out without multiplying: [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).
- The weapons, the breakdowns and the scoring: [THE BATTLE](docs/THE-BATTLE.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/StarshipSimulator-disassembly/>
(in Spanish: <https://antxiko.github.io/StarshipSimulator-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `starshipsim.rom` (sha1 `0e5062bb...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
