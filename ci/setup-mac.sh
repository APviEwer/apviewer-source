#!/usr/bin/env bash
# Prepare a macOS runner: Theos + Xcode iOS SDK + shims for the LLVM-22 names the WSL scripts expect.
set -euo pipefail
if [ "$(uname -m)" = arm64 ]; then
  brew install ldid dpkg llvm cmake ninja >/dev/null
else
  # Intel runners: Homebrew builds LLVM from source there (hours), so use Xcode's tools instead.
  # Homebrew on Intel is Tier 3: a failed "brew link" is common, so force the links and verify.
  brew install ldid dpkg >/dev/null || true
  brew link --overwrite --force ldid dpkg >/dev/null 2>&1 || true
  command -v ldid >/dev/null && command -v dpkg-deb >/dev/null || { echo "ldid/dpkg missing" >&2; exit 1; }
fi
git clone -q --recursive --depth 1 https://github.com/theos/theos.git "$HOME/theos"
sdk="$(xcrun --sdk iphoneos --show-sdk-path)"
ver="$(xcrun --sdk iphoneos --show-sdk-version)"
mkdir -p "$HOME/theos/sdks"
ln -sfn "$sdk" "$HOME/theos/sdks/iPhoneOS${ver}.sdk"
shim="$HOME/shims"; mkdir -p "$shim"
printf '#!/bin/sh\nexec xcrun --sdk iphoneos clang "$@"\n' > "$shim/clang-22"
printf '#!/bin/sh\nexec xcrun --sdk iphoneos clang++ "$@"\n' > "$shim/clang++-22"
if [ -x "$(brew --prefix llvm 2>/dev/null)/bin/llvm-ar" ]; then
  llvm="$(brew --prefix llvm)/bin"
  for t in ar nm ranlib lipo; do ln -sfn "$llvm/llvm-$t" "$shim/llvm-$t-22"; done
else
  llvm="$(dirname "$(xcrun -f clang)")"
  for t in ar nm ranlib lipo; do ln -sfn "$(xcrun -f $t)" "$shim/llvm-$t-22"; done
fi
chmod +x "$shim"/*
echo "THEOS=$HOME/theos" >> "$GITHUB_ENV"
echo "$shim" >> "$GITHUB_PATH"
echo "LLVM_BIN=$llvm" >> "$GITHUB_ENV"
echo "IOS_SDK=$sdk" >> "$GITHUB_ENV"
echo "[OK] Theos + iPhoneOS${ver} SDK ready"
