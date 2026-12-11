#!/usr/bin/env bash
# $1 = TWTranslate checkout (build/transly), $2 = output dir
set -euo pipefail
src="$(realpath "$1")"; out="$(realpath "$2")"
cd "$src"
LICENSED="${TRANSLY_LICENSED:-0}" bash scripts/ci-build.sh
cp packages/*.deb "$out/"
