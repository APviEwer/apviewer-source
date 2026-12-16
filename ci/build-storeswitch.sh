#!/usr/bin/env bash
# $1 = TWTranslate checkout (dev/storeswitch-* branch), $2 = output dir
set -euo pipefail
src="$(realpath "$1")"; out="$(realpath "$2")"
cd "$src"
bash scripts/ci-build.sh
cp packages/*.deb "$out/"
