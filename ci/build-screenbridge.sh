#!/usr/bin/env bash
# $1 = TWTranslate checkout (build/screenbridge-release), $2 = output dir
set -euo pipefail
src="$(realpath "$1")"; out="$(realpath "$2")"
d="$src/experiments/PocketDesktop"
# Package version comes from the branch (VERSION file); 1.0.0 for older branches.
ver="$(tr -d ' \n' < "$d/VERSION" 2>/dev/null || true)"; ver="${ver:-1.0.0}"
# Apple ld replaces the WSL ld64.lld path; same argument syntax.
sed -i '' 's#^LINKER=/usr/lib/llvm-22/bin/ld64.lld#LINKER=$(xcrun --sdk iphoneos -f ld)#' "$d/build_link_probe.sh"
tmp="$(mktemp -d)"
# build the signed app/appex bundles into a (research-labelled) deb
PD_OUTPUT_DEB="$tmp/probe.deb" bash "$d/build_link_probe.sh"
# repack the same signed bundle with a clean RELEASE control for Havoc / Sileo
stage="$tmp/stage"; mkdir -p "$stage/DEBIAN"
dpkg-deb -x "$tmp/probe.deb" "$stage"
cat > "$stage/DEBIAN/control" <<CTRL
Package: com.apviewer.screenbridge
Name: ScreenBridge
Version: $ver
Architecture: iphoneos-arm64
Maintainer: APviEwer
Author: APviEwer
Description: Mirror your iPhone screen to any PC browser over Wi-Fi. No cable, and nothing to install on the PC.
Section: Tweaks
Depends: firmware (>= 16.0)
CTRL
deb="$out/com.apviewer.screenbridge_${ver}_iphoneos-arm64.deb"
dpkg-deb --build --root-owner-group "$stage" "$deb"
echo "== built =="; dpkg-deb -f "$deb" Package Name Version Section Architecture
