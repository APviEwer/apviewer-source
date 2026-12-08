#!/usr/bin/env bash
# $1 = TWTranslate checkout, $2 = output dir
set -euo pipefail
src="$(realpath "$1")"; out="$(realpath "$2")"
cd "$src"
if [ -f scripts/ci-build.sh ]; then
  # 3.0+: branch provides its own cloud build entry point.
  bash scripts/ci-build.sh
else
  # 2.0 dev7: build the offline engine first.
  w=scripts/build-wsl.sh
  sed -i '' "s#^SDK=.*#SDK=\"$IOS_SDK\"#; s#^TC=.*#TC=\"$LLVM_BIN\"#" "$w"
  JOBS="$(sysctl -n hw.ncpu)" bash "$w"
  bash scripts/build.sh
fi
cp packages/*.deb "$out/"
