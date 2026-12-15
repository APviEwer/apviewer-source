#!/usr/bin/env bash
# $1 = TWBoshiamy checkout (native-kbd branch), $2 = output dir
set -euo pipefail
src="$(realpath "$1")"; out="$(realpath "$2")"
bash "$src/native-kbd/scripts/ci-build.sh"
cp "$src"/native-kbd/packages/*.deb "$out/"
