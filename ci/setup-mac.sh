#!/usr/bin/env bash
# Prepare a macOS runner: Theos + Xcode iOS SDK + shims for the LLVM-22 names the WSL scripts expect.
set -euo pipefail
brew install ldid dpkg llvm cmake ninja >/dev/null
git clone -q --recursive --depth 1 https://github.com/theos/theos.git "$HOME/theos"
sdk="$(xcrun --sdk iphoneos --show-sdk-path)"
ver="$(xcrun --sdk iphoneos --show-sdk-version)"
mkdir -p "$HOME/theos/sdks"
ln -sfn "$sdk" "$HOME/theos/sdks/iPhoneOS${ver}.sdk"
shim="$HOME/shims"; mkdir -p "$shim"
printf '#!/bin/sh\nexec xcrun --sdk iphoneos clang "$@"\n' > "$shim/clang-22"
printf '#!/bin/sh\nexec xcrun --sdk iphoneos clang++ "$@"\n' > "$shim/clang++-22"
llvm="$(brew --prefix llvm)/bin"
for t in ar nm ranlib lipo; do ln -sfn "$llvm/llvm-$t" "$shim/llvm-$t-22"; done
chmod +x "$shim"/*
echo "THEOS=$HOME/theos" >> "$GITHUB_ENV"
echo "$shim" >> "$GITHUB_PATH"
echo "LLVM_BIN=$llvm" >> "$GITHUB_ENV"
echo "IOS_SDK=$sdk" >> "$GITHUB_ENV"
echo "[OK] Theos + iPhoneOS${ver} SDK ready"
