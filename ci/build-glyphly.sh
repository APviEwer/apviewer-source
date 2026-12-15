#!/usr/bin/env bash
# Glyphly store build (Havoc). $1 = TWTranslate checkout (release/glyphly-* branch), $2 = output dir
# No table bundled; Havoc purchase check on. Never set GLYPHLY_BUILTIN here.
set -euo pipefail
src="$(realpath "$1")"; out="$(realpath "$2")"
unset GLYPHLY_BUILTIN
bash "$src/scripts/ci-build.sh"
cp "$src"/packages/*.deb "$out/"
