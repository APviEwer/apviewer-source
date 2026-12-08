#!/usr/bin/env bash
# $1 = TWTranslate checkout (research/pocketdesktop-v1-capture-transport), $2 = output dir
set -euo pipefail
src="$(realpath "$1")"; out="$(realpath "$2")"
d="$src/experiments/PocketDesktop"
# Apple ld replaces the WSL ld64.lld path; same argument syntax.
sed -i '' 's#^LINKER=/usr/lib/llvm-22/bin/ld64.lld#LINKER=$(xcrun --sdk iphoneos -f ld)#' "$d/build_link_probe.sh"
PD_OUTPUT_DEB="$out/pocketdesktop.deb" bash "$d/build_link_probe.sh"
