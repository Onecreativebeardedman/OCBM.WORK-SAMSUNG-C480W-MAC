#!/bin/bash
# Builds a self-contained scanimage (SANE, backend xerox_mfp only, libusb and libjpeg linked statically).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=scripts/versions.sh
. "$ROOT/scripts/versions.sh"
SRC="$ROOT/build/sources"
# The SANE and libusb build systems cannot handle spaces in paths.
WORK="$(mktemp -d /tmp/c480w-build.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$SRC" "$ROOT/build/sane"
fetch() {
  local file
  file="$SRC/$(basename "$1")"
  [ -f "$file" ] || curl -fsSL --retry 3 -o "$file" "$1"
  echo "$2  $file" | shasum -a 256 -c -
  tar -xf "$file" -C "$WORK"
}
fetch "$LIBUSB_URL" "$LIBUSB_SHA"
fetch "$JPEG_URL" "$JPEG_SHA"
fetch "$SANE_URL" "$SANE_SHA"
export MACOSX_DEPLOYMENT_TARGET="$MACOS_MIN"
# SANE 1.4.0 relies on a function pointer conversion that newer clang versions reject.
export CFLAGS="-O2 -arch arm64 -mmacosx-version-min=$MACOS_MIN -Wno-incompatible-function-pointer-types"
export LDFLAGS="-arch arm64 -mmacosx-version-min=$MACOS_MIN"
JOBS="$(sysctl -n hw.ncpu)"
(cd "$WORK"/libusb-*/ && ./configure --prefix="$WORK/usb" --disable-shared --enable-static >/dev/null \
  && make -j"$JOBS" >/dev/null && make install >/dev/null)
(cd "$WORK"/jpeg-*/ && ./configure --prefix="$WORK/jpeg" --disable-shared --enable-static >/dev/null \
  && make -j"$JOBS" >/dev/null && make install >/dev/null)
export CPPFLAGS="-I$WORK/jpeg/include"
export LDFLAGS="$LDFLAGS -L$WORK/jpeg/lib"
cd "$WORK"/sane-backends-*/
BACKENDS="xerox_mfp" PRELOADABLE_BACKENDS="xerox_mfp" \
  USB_CFLAGS="-I$WORK/usb/include/libusb-1.0" \
  USB_LIBS="-L$WORK/usb/lib -lusb-1.0 -framework IOKit -framework CoreFoundation -framework Security" \
  ./configure --prefix=/usr/local/c480w --disable-shared --enable-static --enable-preload \
  --disable-nls --disable-locking --without-snmp --without-avahi --without-libcurl \
  --without-gphoto2 --without-v4l --without-usb-record-replay >configure.out
# Without JPEG transfer, colour scans crash the firmware of the C480W and the printer restarts.
grep -q '^#define HAVE_LIBJPEG 1' include/sane/config.h || { echo "libjpeg was not found"; exit 1; }
make -j"$JOBS" -C include >/dev/null
for part in lib sanei backend frontend; do make -j"$JOBS" -C "$part" >"$part.out" 2>&1 || { tail -30 "$part.out"; exit 1; }; done
cp frontend/scanimage "$ROOT/build/sane/scanimage"
cp backend/xerox_mfp.conf "$ROOT/build/sane/xerox_mfp.conf"
cp COPYING "$ROOT/build/sane/COPYING.SANE.txt"
cp LICENSE "$ROOT/build/sane/LICENSE.SANE.txt"
cp "$WORK"/libusb-*/COPYING "$ROOT/build/sane/COPYING.libusb.txt"
cp "$WORK"/jpeg-*/README "$ROOT/build/sane/README.libjpeg.txt"
strip "$ROOT/build/sane/scanimage"
