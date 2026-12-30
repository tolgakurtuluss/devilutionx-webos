#!/bin/bash
# Builds the DevilutionX webOS test .ipk from scratch.
# Needs: git, cmake, make, curl, python3, node/npm (for ares-package), on x86_64 Linux.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=${WORK:-$ROOT/work}
JOBS=${JOBS:-$(nproc)}
DVX_REPO=https://github.com/diasurgical/DevilutionX
DVX_REF=fa5123e2561f65ab6318999c371041b47a041ee9
SDK_TAG=2026.11-webos
SDK_URL=https://github.com/openlgtv/buildroot-nc4/releases/download/$SDK_TAG/arm-webos-linux-gnueabi_sdk-buildroot-x86_64.tar.gz
SDL_WEBOS_URL=https://github.com/webosbrew/SDL-webOS/releases/download/release-2.30.12-webos.6/SDL2-2.30.12-webos.tar.gz
SDL_WEBOS_SHA256=63dc9ea268bdf64801fce5e0c19585ee6aaf79f0b08486c853c47f922385c698
# Community gamepad list (mdqinc/SDL_GameControllerDB), packed next to the program
GCDB_REV=ad9777100860e892d4970b7061e0efddd08f9f8a
GCDB_SHA256=c1f20cc2d80da42dcd056aaa95b4f1f1faa40eee7bb1bc8584b9633919b913b8
GCDB_LICENSE_SHA256=97f35b302b361680ec1e891e95d2d52097bb95abff361434916d99dc1305f127
mkdir -p "$WORK"

GCDB=$WORK/gamecontrollerdb; mkdir -p "$GCDB"
for f in gamecontrollerdb.txt:$GCDB_SHA256 LICENSE:$GCDB_LICENSE_SHA256; do
  name=${f%%:*}; sum=${f##*:}
  if ! echo "$sum  $GCDB/$name" | sha256sum -c --status - 2>/dev/null; then
    curl -fsSL -o "$GCDB/$name" "https://raw.githubusercontent.com/mdqinc/SDL_GameControllerDB/$GCDB_REV/$name"
    echo "$sum  $GCDB/$name" | sha256sum -c -
  fi
done

SDK=$WORK/sdk/arm-webos-linux-gnueabi_sdk-buildroot
if [ ! -x "$SDK/bin/arm-webos-linux-gnueabi-gcc" ]; then
  mkdir -p "$WORK/sdk"
  curl -fL -o "$WORK/sdk.tar.gz" "$SDK_URL"
  tar xzf "$WORK/sdk.tar.gz" -C "$WORK/sdk"; rm -f "$WORK/sdk.tar.gz"
  "$SDK/relocate-sdk.sh"
fi
SYSROOT=$SDK/arm-webos-linux-gnueabi/sysroot

SDL_WEBOS=$WORK/sdl-webos
if [ ! -f "$SDL_WEBOS/lib/libSDL2-2.0.so.0" ]; then
  curl -fL -o "$WORK/sdl-webos.tar.gz" "$SDL_WEBOS_URL"
  echo "$SDL_WEBOS_SHA256  $WORK/sdl-webos.tar.gz" | sha256sum -c -
  rm -rf "$SDL_WEBOS"; mkdir -p "$SDL_WEBOS"
  tar xzf "$WORK/sdl-webos.tar.gz" -C "$SDL_WEBOS"; rm -f "$WORK/sdl-webos.tar.gz"
fi

SRC=$WORK/DevilutionX
if [ ! -d "$SRC/.git" ]; then
  git init -q "$SRC"; git -C "$SRC" remote add origin "$DVX_REPO"
  git -C "$SRC" fetch -q --depth 1 origin "$DVX_REF"; git -C "$SRC" checkout -q FETCH_HEAD
  git -C "$SRC" apply "$ROOT/patches/devilutionx-webos.patch"
fi

cmake -S "$SRC" -B "$WORK/build" -G "Unix Makefiles" \
  -DCMAKE_TOOLCHAIN_FILE="$SDK/share/buildroot/toolchainfile.cmake" \
  -DCMAKE_BUILD_TYPE=Release -DTARGET_PLATFORM=webos \
  -DDEVILUTIONX_SYSTEM_LIBSODIUM=OFF -DDEVILUTIONX_SYSTEM_BZIP2=OFF \
  -DDEVILUTIONX_SYSTEM_ZLIB=OFF -DDEVILUTIONX_SYSTEM_SDL_IMAGE=OFF -DDEVILUTIONX_SYSTEM_SDL2=ON \
  -DCMAKE_FIND_ROOT_PATH="$SDL_WEBOS;$SYSROOT" -DSDL2_DIR="$SDL_WEBOS/lib/cmake/SDL2" \
  -DCMAKE_PREFIX_PATH="$SDL_WEBOS"
cmake --build "$WORK/build" -j"$JOBS"

if [ ! -x "$WORK/ares/node_modules/.bin/ares-package" ]; then
  mkdir -p "$WORK/ares"; (cd "$WORK/ares" && npm init -y >/dev/null && npm install --silent @webos-tools/cli@3.2.6)
fi
GCDB="$GCDB" "$ROOT/scripts/make-ipk.sh" "$WORK/build" "$SRC" "$SDK" "$SDL_WEBOS" "$WORK/ares" "$ROOT/webos" "${DIST:-$ROOT/dist}"
