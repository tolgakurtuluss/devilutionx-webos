DevilutionX for LG webOS TVs - unofficial test build 0.0.5

DevilutionX runs Diablo (1996) and the Hellfire expansion. This package holds
only the program and DevilutionX's own files. It holds no Diablo game data:
you bring that yourself.

Game data
- Full game: DIABDAT.MPQ from your Diablo CD or the GOG version (about 518 MB).
- Hellfire (optional): hellfire.mpq, hfmonk.mpq, hfmusic.mpq, hfvoice.mpq.
- Free demo: spawn.mpq from the shareware version (about 25 MB). It is
  available from DevilutionX's own devilutionx-assets releases on GitHub.

How to load it
1. Put the MPQ files on a USB stick, in the top folder or in a folder named
   "diablo" (a "hellfire" folder inside it works too).
2. Plug the stick into the TV and start the app.
3. Files under 100 MB are copied to the TV on start, so the stick can be
   removed afterwards. DIABDAT.MPQ is too big to copy and is read straight
   from the stick, so keep the stick plugged in when you play the full game.
You can also copy the MPQ files into /media/internal/devilutionx yourself.

Controls
- A gamepad is the best way to play. DualSense, DualShock, Xbox, Switch Pro,
  Logitech and hundreds of other USB and Bluetooth pads are recognised from
  the community list packed with the app (gamecontrollerdb.txt). A pad that
  isn't in the list gets a generic layout. Your own gamecontrollerdb.txt in
  the save folder is loaded too. The log names each pad and how it was
  recognised.
- Magic Remote: point and press OK to walk and attack (left click).
  Red = cast spell (right click), Green = inventory, Yellow = character,
  Blue = map, Back = game menu, Play/Pause = pause.
- A USB keyboard and mouse work like on a PC.

Files on the TV
Saves, diablo.ini, copied game data and the log (devilutionx-webos.log; the
run before is kept as devilutionx-webos.previous.log) go to the first
writable folder of:
  /media/internal/devilutionx
  .devilutionx in the app's home folder (used when the TV menu starts the
    app and the folder above was made by a root start, e.g. over SSH)
  /media/internal/devilutionx-uidN, /media/developer/temp/devilutionx,
  the app's userdata folder, and last /tmp/devilutionx (emptied on restart).
The log's first lines say which folder was chosen and why. If no log could
be written there, it is in /tmp/devilutionx-webos.log. If the game crashes,
the log ends with a crash report. Please send the logs with any report.

License
DevilutionX is under the Sustainable Use License 1.0 (licenses/LICENSE.md):
free, non-commercial use and sharing only. This is a modified version of
DevilutionX: see licenses/NOTICE-webOS.txt. Diablo and Hellfire are
trademarks of Blizzard Entertainment; this app is not made or endorsed by
Blizzard or by the DevilutionX team.
