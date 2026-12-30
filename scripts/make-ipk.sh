#!/bin/bash
# Packs the DevilutionX webOS test build as an .ipk. No Diablo game data goes in.
# Usage: make-ipk.sh BUILD SRC SDK SDL_WEBOS ARES WEBOS_DIR DIST
set -euo pipefail
B=$1; SRC=$2; SDK=$3; SDLW=$4; ARES=$5; WEB=$6; DIST=$7
SYSROOT=$SDK/arm-webos-linux-gnueabi/sysroot
APPID=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["id"])' "$WEB/appinfo.json")
VER=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["version"])' "$WEB/appinfo.json")
STAGE=$(mktemp -d); trap 'rm -rf "$STAGE"' EXIT
A=$STAGE/$APPID; mkdir -p "$A/lib" "$A/licenses"
"$SDK/bin/arm-webos-linux-gnueabi-strip" -o "$A/devilutionx" "$B/devilutionx"; chmod 755 "$A/devilutionx"
cp -r "$B/assets" "$A/assets"
cp -r "$B/mods" "$A/mods"
cp -L "$SDLW/lib/libSDL2-2.0.so.0" "$A/lib/"
cp -L "$SYSROOT/usr/lib/libpng16.so.16" "$A/lib/"
chmod 755 "$A/lib/"*
# Community gamepad list (SDL_GameControllerDB), loaded by the game on the TV
cp "${GCDB:?}/gamecontrollerdb.txt" "$A/gamecontrollerdb.txt"
cp "$WEB/appinfo.json" "$WEB/icon.png" "$WEB/largeIcon.png" "$WEB/README-TV.txt" "$A/"
L=$A/licenses
cp "$SRC/LICENSE.md" "$L/LICENSE.md"
cp "$WEB/NOTICE-webOS.txt" "$L/NOTICE-webOS.txt"
for f in LICENSE.CC-BY.txt LICENSE.OFL.txt LICENSE.zlib.txt; do cp "$SRC/Packaging/resources/$f" "$L/$f"; done
cp "$SDLW/share/licenses/SDL2/LICENSE.txt" "$L/LICENSE-SDL2.txt"
cp "$WEB/LICENSE-libpng.txt" "$L/LICENSE-libpng.txt"
cp "$GCDB/LICENSE" "$L/LICENSE-SDL_GameControllerDB.txt"
cp "$B/_deps/asio-src/asio/LICENSE_1_0.txt" "$L/LICENSE-asio.txt"
# Lua keeps its license at the end of lua.h
LUAH=$(find "$B/_deps/lua-src" -path "*lua-5*" -name lua.h | grep -v tests | head -1)
N=$(grep -n "Copyright (C) 1994" "$LUAH" | tail -1 | cut -d: -f1)
sed -n "$((N-1)),\$p" "$LUAH" > "$L/LICENSE-lua.txt"
cp "$B/_deps/sdl_audiolib-src/COPYING.LESSER" "$L/LICENSE-sdl_audiolib-LESSER.txt"
for d in bzip2 libsmackerdec libsodium lua magic_enum mpqfs sdl_audiolib sdl_image sheenbidi sol2 unordered_dense zlib; do
  dir=$B/_deps/$d-src; [ -d "$dir" ] || continue
  f=$(ls "$dir" | grep -iE '^(license|copying|licence)' | head -1 || true)
  if [ -n "$f" ]; then cp "$dir/$f" "$L/LICENSE-$d.txt"; else echo "note: no license file found in $d" >&2; fi
done
[ -s "$L/LICENSE-libpng.txt" ] || { echo "missing libpng license" >&2; exit 1; }
for f in "$L"/*; do [ -s "$f" ] || { echo "empty $f" >&2; exit 1; }; done
# Refuse to pack any Diablo game data.
if find "$A" -iname 'diabdat.mpq' -o -iname 'spawn.mpq' -o -iname 'hellfire.mpq' -o -iname 'hf*.mpq' | grep -q .; then
  echo "ERROR: game data in package" >&2; exit 1; fi
mkdir -p "$DIST"; rm -f "$DIST/${APPID}_${VER}_arm.ipk"
"$ARES/node_modules/.bin/ares-package" --no-minify -o "$DIST" "$A"
(cd "$DIST" && sha256sum "${APPID}_${VER}_arm.ipk" > "${APPID}_${VER}_arm.ipk.sha256")
ls -la "$DIST"
