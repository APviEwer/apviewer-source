#!/usr/bin/env bash
# $1 = TWBoshiamy checkout, $2 = output dir
# Dictionary files are not tracked in engine/ (gitignored); CI takes them from private-assets/<tag>/.
set -euo pipefail
src="$(realpath "$1")"; out="$(realpath "$2")"
asset="${BOSHIAMY_ASSETS:-private-assets/alpha21}"
test -s "$src/$asset/table.inc" && test -s "$src/$asset/expected.json" || { echo "[BLOCKED] $asset dictionary files missing in private repo" >&2; exit 4; }
install -m 600 "$src/$asset/table.inc" "$src/engine/table.inc"
install -m 600 "$src/$asset/expected.json" "$src/tests/expected.json"
b="$src/independent/build.sh"
ld="$(xcrun --sdk iphoneos -f ld)"
sed -i '' "s#/usr/lib/llvm-22/bin/ld64.lld#$ld#g" "$b"
# Host test library: Linux gcc -> macOS clang dylib (loaded by ctypes).
sed -i '' 's#^env -u COMPILER_PATH.*#clang -shared -fPIC -O2 engine/bs.c -o .host-test/libbs.so#' "$b"
bash "$b"
cp "$src"/packages/*.deb "$out/"
