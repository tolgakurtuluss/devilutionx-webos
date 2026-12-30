# DevilutionX for LG webOS TVs (unofficial)

![Tristram on an LG webOS TV](docs/screenshots/tristram.png)

An unofficial port of [DevilutionX](https://github.com/diasurgical/DevilutionX)
(Diablo and Hellfire) to LG webOS TVs. This is an early test build. Tried on
an LG 50UN73006LA (webOS 5, 32-bit ARM) with test build 0.0.2: it starts from
the TV menu, and the character screen, town, inventory, shops, the remote and
the on-screen keyboard work.

The package holds only the program. It contains no Diablo game data: you
bring your own.

## Install

Download the `.ipk` from [Releases](../../releases) and install it like any
other homebrew app (Homebrew Channel, Developer Mode or `ares-install`).

## Game data

- Full game: `DIABDAT.MPQ` from your Diablo CD or the GOG version (about 518 MB).
- Hellfire (optional): `hellfire.mpq`, `hfmonk.mpq`, `hfmusic.mpq`, `hfvoice.mpq`.
- Free demo: `spawn.mpq` from the shareware version (about 25 MB), available
  from DevilutionX's own devilutionx-assets releases.

Put the files on a USB stick, in the top folder or in a folder named
`diablo`, and start the app. Files under 100 MB are copied to the TV, so the
stick can be removed afterwards. `DIABDAT.MPQ` is read straight from the
stick, so keep it plugged in for the full game.

## Controls

- Gamepad: the best way to play. The package carries the community gamepad
  list ([SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB)),
  so DualSense, DualShock, Xbox, Switch Pro, Logitech and hundreds of other
  USB and Bluetooth pads are recognised. A pad that isn't in the list gets a
  common generic layout. To add your own mappings, put a `gamecontrollerdb.txt`
  in the save folder. The TV remote is not taken as a gamepad, and the log
  names every pad, how it was recognised and the first 40 buttons pressed.
- Magic Remote: point and press OK to walk and attack. Red casts a spell,
  Green opens the inventory, Yellow the character screen, Blue the map,
  Back the game menu, Play/Pause pauses.
- A USB keyboard and mouse work like on a PC.

## Saves and logs

Saves, `diablo.ini` and the log `devilutionx-webos.log` go to the first
writable folder of `/media/internal/devilutionx`, `.devilutionx` in the
app's home folder, then a few fallbacks ending with `/tmp/devilutionx`.
Started from the TV menu the app does not run as root, so a folder created
by a root start over SSH is skipped. The log's first lines say which folder
was used. If the game crashes, the log ends with a crash report.

## Screenshots

| Main menu | Blacksmith |
|---|---|
| ![Main menu](docs/screenshots/main-menu.png) | ![Blacksmith](docs/screenshots/blacksmith.png) |

## Building

See [BUILD.md](BUILD.md). `scripts/build.sh` downloads the webOS SDK and
SDL-webOS, applies `patches/devilutionx-webos.patch` to DevilutionX and packs
the .ipk.

## License

DevilutionX is under the Sustainable Use License 1.0 (see `LICENSE.md`):
free, non-commercial use and sharing only. This repository is shared under
the same terms. This is a modified version of DevilutionX; the changes
are listed in `webos/NOTICE-webOS.txt` and in the patch. Diablo and Hellfire
are trademarks of Blizzard Entertainment. This port is not made or endorsed
by Blizzard or by the DevilutionX team.
