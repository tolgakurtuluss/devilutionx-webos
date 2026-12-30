# DevilutionX for LG webOS TVs - build notes (test build 0.0.5)

Upstream: https://github.com/diasurgical/DevilutionX at fa5123e (1.6.0-dev),
plus patches/devilutionx-webos.patch.

Run `scripts/build.sh` on x86_64 Linux (needs git, cmake, make, curl,
python3, node/npm). It downloads the openlgtv buildroot-nc4 SDK
(2026.11-webos, GCC 16) and webosbrew SDL-webOS 2.30.12, applies the patch,
cross-compiles with `-DTARGET_PLATFORM=webos`, and packs the .ipk with
ares-package into dist/. The packer refuses to include any Diablo MPQ.

Binary: 32-bit ARM, needs GLIBC 2.9 or older, libstdc++ linked statically;
libSDL2-2.0.so.0 (SDL-webOS) and libpng16.so.16 ship in lib/ ($ORIGIN/lib rpath).
Rendering is DevilutionX's software renderer through the SDL renderer.

Checked off the TV only: under qemu-arm with Ubuntu's armel glibc and the
SDK's SDL dummy driver, the shareware spawn.mpq is found on a fake USB stick,
copied, the menus draw and a new hero loads into Tristram.

0.0.2 fixes (from a diagnosis on the TV): the webOS launch-parameter JSON
argument is dropped before option parsing; the base path always ends with '/'
(SDL-webOS returns it without one, so assets were looked up in
".../com.tk.devilutionxassets/"); an error dialog that can't load its own
graphics no longer reopens itself until the stack overflows. Under qemu with a
slashless SDL_GetBasePath shim: 0.0.1 reproduces both failures (unrecognized
option; 6,253 nested errors and a segfault), 0.0.2 reaches Tristram.

0.0.3 fix: started from the TV menu the app is not root. If the save folder
was made by a root start (SSH) it is read-only for the app, the game's
write test fails ("Unable to write to location") and it stops; 0.0.2 also
lost its log then (freopen closed stderr). 0.0.3 tries
/media/internal/devilutionx, /media/internal/devilutionx-uid<euid>, $HOME,
/media/developer/temp, <app>/userdata, /tmp/devilutionx and logs why each
one failed; the log is opened with open()+dup2 (falls back to /tmp); a crash
handler writes signal, backtrace (built with -funwind-tables) and
/proc/self/maps to the log. devilutionx-0.0.3-unstripped matches the
shipped binary for addr2line.

0.0.4: the TV showed 0.0.2 already works from the menu (the earlier start
crash was 0.0.1 still installed); with /media/internal/devilutionx root-owned
it saved to $HOME/.devilutionx. The folder order now keeps $HOME/.devilutionx
second so those saves are found. An unrecognized option exits with 64.

0.0.5: gamepads. SDL-webOS calls its platform "webOS", so the community
controller list (SDL_GameControllerDB), whose lines are marked for Linux,
never loaded on the TV; only SDL's built-in pads such as the DualSense were
recognised. The package now carries the list (pinned commit ad97771, sha256
checked, zlib license in licenses/) and Source/platform/webos/webos_pads.c
loads its Linux lines, then the player's own gamecontrollerdb.txt from the
save folder. A joystick with no mapping gets a common DirectInput-style
layout before SDL looks at it (from the event filter), so the game opens it
as a controller. The TV's remotes and virtual pads are left alone. The log
names every pad, how it was recognised and the first 40 gamepad buttons.
Not tried on the TV with real pads yet.
